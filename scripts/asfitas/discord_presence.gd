class_name DiscordPresence
extends Node
## Discord Rich Presence do DreamMaze.
##
## App ID: constante APP_ID (identificador público do portal do Discord, não é segredo). A variável
## de ambiente DISCORD_APP_ID sobrepõe, só para teste.
## Liga/desliga: Opções > "presença no discord" (Game.settings["discord_presence"], padrão ligado).
## DREAMMAZE_DISCORD=0/1 e os argumentos --no-discord / --discord valem mais que a opção.
## Nunca roda em teste: headless, editor ou qualquer argumento "--algo" na linha de comando (QA,
## --flow, --mission-test...). Assim a bateria automática não acende presença no Discord de ninguém.
##
## Transporte (o Godot não fala com o Discord sozinho):
##  1. singleton GDExtension (DiscordRPC/DiscordSDK/discord_rpc/Discord), se alguém instalar um;
##  2. Windows: ponte fina em PowerShell (OS.execute_with_pipe) até o named pipe do Discord. Só é
##     iniciada quando a listagem de pipes (barata, sem abrir nada) mostra um discord-ipc-N. O
##     FileAccess do Godot não serve: nos testes ele falhou 40 de 40 vezes em abrir o pipe do
##     Discord (ERR_FILE_CANT_OPEN) enquanto PowerShell, Python e CreateFileW abriam na mesma hora;
##     um pipe próprio abria normalmente. A causa exata não foi isolada;
##  3. Linux/macOS: socket unix direto (StreamPeerUDS), sem processo auxiliar.
## Tudo falha em silêncio: sem Discord aberto, sem PowerShell ou com o ID errado, o jogo segue igual.
## O PowerShell só é iniciado com a opção ligada, e é encerrado junto com o jogo.

signal status_changed(status: String)

const APP_ID := "1584244495875178600"
const APP_ID_ENV := "DISCORD_APP_ID"
const TOGGLE_ENV := "DREAMMAZE_DISCORD"
const SETTING_KEY := "discord_presence"
const LARGE_IMAGE := "dreammaze"                  # chave da arte enviada ao portal (docs/discord/)
const SINGLETON_NAMES := ["DiscordRPC", "DiscordSDK", "discord_rpc", "Discord"]
const PIPE_DIR := "//?/pipe/"                     # só esta grafia lista os pipes no Godot/Windows
const OP_HANDSHAKE := 0
const OP_FRAME := 1
const OP_CLOSE := 2
const OP_PING := 3
const OP_PONG := 4
const MAX_FRAME_BYTES := 1 << 20
const MAX_ATTEMPTS := 5
const TEXT_LIMIT := 100
const CLOSE_INVALID_CLIENT := 4000
const SMALL_WORDS := ["de", "do", "da", "dos", "das", "e", "em", "no", "na"]

## Ponte PowerShell. Protocolo de linhas (sempre ASCII): o jogo escreve "SET <base64 do comando>" e
## "QUIT"; a ponte responde READY, "OK <base64 do nome do app>", "ERR ...", NOCLIENT, "HANDSHAKE ..."
## ou "DISCONNECTED ...". Sem -EncodedCommand e sem rede: só abre o pipe local e repassa quadros.
const BRIDGE_PS1 := """$ErrorActionPreference = 'Stop'
$appId = $args[0]
$prefix = $args[1]
if (-not $prefix) { $prefix = 'discord-ipc-' }
function Say([string]$s) { [Console]::Out.WriteLine($s); [Console]::Out.Flush() }
function Send-Frame($p, [int]$op, [string]$json) {
  $b = [Text.Encoding]::UTF8.GetBytes($json)
  $m = New-Object byte[] (8 + $b.Length)
  [BitConverter]::GetBytes($op).CopyTo($m, 0)
  [BitConverter]::GetBytes($b.Length).CopyTo($m, 4)
  $b.CopyTo($m, 8)
  $p.Write($m, 0, $m.Length); $p.Flush()
}
function Read-Exact($p, [int]$n) {
  $buf = New-Object byte[] $n; $got = 0
  while ($got -lt $n) { $r = $p.Read($buf, $got, $n - $got); if ($r -le 0) { throw 'eof' }; $got += $r }
  return ,$buf
}
function Read-Frame($p) {
  while ($true) {
    $h = Read-Exact $p 8
    $op = [BitConverter]::ToInt32($h, 0); $len = [BitConverter]::ToInt32($h, 4)
    $body = New-Object byte[] 0
    if ($len -gt 0) { $body = Read-Exact $p $len }
    if ($op -eq 3) { Send-Frame $p 4 ([Text.Encoding]::UTF8.GetString($body)); continue }
    if ($op -eq 2) { throw ('closed ' + [Text.Encoding]::UTF8.GetString($body)) }
    return [Text.Encoding]::UTF8.GetString($body)
  }
}
$sep = [string][System.IO.Path]::DirectorySeparatorChar
$root = $sep + $sep + '.' + $sep + 'pipe' + $sep
$names = @()
try {
  $names = @([System.IO.Directory]::GetFiles($root) | ForEach-Object { $_.Substring($root.Length) } | Where-Object { $_.StartsWith($prefix) } | Sort-Object)
} catch { $names = @(0..9 | ForEach-Object { $prefix + $_ }) }
$pipe = $null
foreach ($n in $names) {
  if ($pipe -ne $null) { break }
  $c = New-Object System.IO.Pipes.NamedPipeClientStream('.', $n, [System.IO.Pipes.PipeDirection]::InOut)
  try { $c.Connect(1500); $pipe = $c } catch { $c.Dispose() }
}
if ($pipe -eq $null) { Say 'NOCLIENT'; exit 3 }
try {
  Send-Frame $pipe 0 ('{"v":1,"client_id":"' + $appId + '"}')
  $r = Read-Frame $pipe
  if ($r -match '"evt":"READY"') { Say 'READY' } else { Say ('HANDSHAKE ' + $r.Substring(0, [Math]::Min(120, $r.Length))); exit 4 }
  while (($line = [Console]::In.ReadLine()) -ne $null) {
    if ($line.StartsWith('SET ')) {
      $json = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($line.Substring(4)))
      Send-Frame $pipe 1 $json
      $r = Read-Frame $pipe
      if ($r -match '"evt":"ERROR"') { Say ('ERR ' + $r.Substring(0, [Math]::Min(160, $r.Length))) }
      else {
        $nm = ''
        try { $nm = [string](($r | ConvertFrom-Json).data.name) } catch { }
        Say ('OK ' + [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($nm)))
      }
    } elseif ($line -eq 'QUIT') { break }
  }
} catch { Say ('DISCONNECTED ' + $_.Exception.Message); exit 5 }
"""

## Só o QA mexe nestes.
var allow_in_tests := false
var force_transport := ""        # "" automático | "powershell" | "uds"
var test_prefix := ""            # sobrepõe o prefixo "discord-ipc-"
var test_uds_dirs := PackedStringArray()
var min_interval_ms := 6000      # o Discord aceita cerca de 5 envios por 20 s
var poll_interval_ms := 20000    # Discord fechado: olha de novo a cada 20 s (listagem, sem processo)
var retry_delay_ms := 30000      # falha de verdade: 30 s × nº da tentativa

var enabled := false
var status := "disabled"
var app_id := ""
var app_name := ""               # nome do app que o próprio Discord devolveu (conferência do ID)
var transport := ""              # "", "singleton:<nome>", "powershell", "uds"
var last_error := ""

var _started_unix := 0
var _test_run := true
var _wanted_activity: Variant = null
var _dirty := false
var _ready_rpc := false
var _last_send_ms := -1000000
var _attempts := 0               # falhas de verdade seguidas (Discord fechado não conta)
var _retry_at_ms := 0
var _nonce := 0
var _rpc: Object = null
var _alive_check_ms := 0
var _handshake_deadline_ms := 0
var _warned_rejected := false
var _warned_no_client := false
var _prefix_in_use := ""
# ponte PowerShell
var _bridge_pid := -1
var _bridge_io: FileAccess = null
var _reader: Thread = null
var _orphans: Array[Thread] = []
var _lines: Array[String] = []
var _lines_mutex := Mutex.new()
var _quit_reader := false
# socket unix
var _uds: StreamPeerUDS = null
var _uds_rx := PackedByteArray()
var _uds_candidates := PackedStringArray()
var _uds_index := 0
var _uds_since_ms := 0
var _uds_handshaken := false


# ------------------------------------------------------------------ funções puras (testáveis)

static func encode_frame(op: int, payload: Variant) -> PackedByteArray:
	var text: String = payload if payload is String else JSON.stringify(payload)
	var body := text.to_utf8_buffer()
	var out := PackedByteArray()
	out.resize(8)
	out.encode_u32(0, op)
	out.encode_u32(4, body.size())
	out.append_array(body)
	return out


## Lê quantos quadros inteiros houver no buffer; o que sobrar (quadro pela metade) volta em "rest".
static func decode_frames(buf: PackedByteArray) -> Dictionary:
	var frames: Array = []
	var pos := 0
	while buf.size() - pos >= 8:
		var op := buf.decode_u32(pos)
		var ln := buf.decode_u32(pos + 4)
		if ln > MAX_FRAME_BYTES:
			return {"frames": frames, "rest": PackedByteArray(), "error": "quadro grande demais (%d bytes)" % ln}
		if buf.size() - pos - 8 < int(ln):
			break
		var text := buf.slice(pos + 8, pos + 8 + int(ln)).get_string_from_utf8()
		var parsed: Variant = JSON.parse_string(text)
		frames.append({"op": int(op), "data": parsed if parsed is Dictionary else {}})
		pos += 8 + int(ln)
	return {"frames": frames, "rest": buf.slice(pos), "error": ""}


## O Discord rejeita texto com menos de 2 caracteres e corta o que passa de 128.
static func clip_text(t: String) -> String:
	var s := t.replace("\r", " ").replace("\n", " ").strip_edges()
	if s.length() > TEXT_LIMIT:
		s = s.substr(0, TEXT_LIMIT - 1).strip_edges() + "…"
	return s


static func build_activity(details: String, state: String, large_text: String, start_unix: int) -> Dictionary:
	var a := {
		"timestamps": {"start": start_unix},
		"assets": {"large_image": LARGE_IMAGE, "large_text": clip_text(large_text)},
	}
	var d := clip_text(details)
	var s := clip_text(state)
	if d.length() >= 2:
		a["details"] = d
	if s.length() >= 2:
		a["state"] = s
	return a


## activity == null (ou vazio) limpa a presença: o Discord quer o comando SEM a chave "activity".
static func activity_command(activity: Variant, pid: int, nonce: String) -> Dictionary:
	var args := {"pid": pid}
	if activity is Dictionary and not (activity as Dictionary).is_empty():
		args["activity"] = activity
	return {"cmd": "SET_ACTIVITY", "args": args, "nonce": nonce}


static func valid_app_id(s: String) -> bool:
	if s.length() < 15 or s.length() > 25:
		return false
	for i in s.length():
		var c := s.unicode_at(i)
		if c < 48 or c > 57:
			return false
	return true


## "ESCRITÓRIO DO DR. LINUS" -> "Escritório do Dr. Linus" (nomes de sala vêm em caixa alta).
static func pretty_place(raw: String) -> String:
	var words := raw.strip_edges().to_lower().split(" ", false)
	var out := PackedStringArray()
	for i in words.size():
		var w: String = words[i]
		if i > 0 and SMALL_WORDS.has(w):
			out.append(w)
		else:
			out.append(w.substr(0, 1).to_upper() + w.substr(1))
	return " ".join(out)


## Caminhos do socket do Discord em Linux/macOS (inclui as variantes Snap e Flatpak).
static func uds_candidates(bases: PackedStringArray, prefix: String) -> PackedStringArray:
	var out := PackedStringArray()
	var subs := ["", "snap.discord/", "app/com.discordapp.Discord/", "app/com.discordapp.DiscordCanary/", "snap.discord-canary/"]
	for b in bases:
		if b == "":
			continue
		var base := b.rstrip("/")
		for sub in subs:
			for i in 10:
				out.append("%s/%s%s%d" % [base, sub, prefix, i])
	return out


# ------------------------------------------------------------------ ciclo de vida

func _ready() -> void:
	_started_unix = int(Time.get_unix_time_from_system())
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	var game := get_node_or_null("/root/Game")
	if game != null and game.has_signal("settings_changed") and not game.is_connected("settings_changed", _on_settings_changed):
		game.connect("settings_changed", _on_settings_changed)
	refresh()
	# se refresh()/set_enabled() rodou antes de entrar na árvore, o set_process(true) pode não ter valido:
	# garante que o poll/recuo volta a rodar agora que o nó está na árvore.
	if transport != "" or _retry_at_ms > 0:
		set_process(true)


func _exit_tree() -> void:
	shutdown()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_stop_transport()


func _on_settings_changed() -> void:
	if _user_wants() != enabled:
		_attempts = 0
		refresh()


func _user_wants() -> bool:
	var args := OS.get_cmdline_user_args()
	if args.has("--no-discord"):
		return false
	if args.has("--discord"):
		return true
	var env := OS.get_environment(TOGGLE_ENV).strip_edges().to_lower()
	if env in ["0", "false", "off", "no"]:
		return false
	if env in ["1", "true", "on", "yes"]:
		return true
	if not is_inside_tree():
		return true
	var game := get_node_or_null("/root/Game")
	if game != null and game.has_method("get_setting"):
		return bool(game.call("get_setting", SETTING_KEY, true))
	return true


func _compute_test_run() -> bool:
	if DisplayServer.get_name() == "headless":
		return true
	var forced := false
	var other_flag := false
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--qa"):
			return true
		if s == "--discord":
			forced = true
		elif s != "--no-discord" and s.begins_with("--"):
			other_flag = true
	if forced:
		return false
	return other_flag or OS.has_feature("editor")


func set_enabled(on: bool) -> void:
	var game := get_node_or_null("/root/Game")
	if game != null and game.has_method("set_setting"):
		game.call("set_setting", SETTING_KEY, on)   # dispara settings_changed -> refresh()
	else:
		enabled = on
		refresh()


func refresh() -> String:
	enabled = _user_wants()
	_test_run = _compute_test_run() and not allow_in_tests
	app_id = OS.get_environment(APP_ID_ENV).strip_edges()
	if app_id == "":
		app_id = APP_ID
	if _test_run:
		_stop_transport()
		return _set_status("test_run")
	if not enabled:
		_stop_transport()
		_attempts = 0
		return _set_status("disabled")
	if not valid_app_id(app_id):
		_stop_transport()
		return _set_status("no_app_id")
	if transport == "":
		_start_transport()
	return status


func _set_status(s: String) -> String:
	if s != status:
		status = s
		status_changed.emit(status)
	return status


func shutdown() -> void:
	_stop_transport()


func snapshot() -> Dictionary:
	return {
		"enabled": enabled,
		"status": status,
		"app_id_present": app_id != "",
		"transport": transport,
		"app_name": app_name,
		"pending": _dirty,
		"attempts": _attempts,
	}


# ------------------------------------------------------------------ API usada pelo jogo

func set_activity(details: String, state: String, large_text := "DreamMaze") -> bool:
	_wanted_activity = build_activity(details, state, large_text, _started_unix)
	_dirty = true
	if status in ["disabled", "test_run", "no_app_id", "no_transport", "bad_app_id"]:
		return false
	set_process(true)
	_flush()
	return true


func clear_activity() -> void:
	_wanted_activity = null
	_dirty = true
	if status in ["disabled", "test_run", "no_app_id", "no_transport", "bad_app_id"]:
		return
	set_process(true)
	_flush()


func _flush() -> void:
	if not _dirty or not _ready_rpc:
		return
	var now := Time.get_ticks_msec()
	if now - _last_send_ms < min_interval_ms:
		return
	if _send_activity(_wanted_activity):
		_dirty = false
		_last_send_ms = now


func _next_nonce() -> String:
	_nonce += 1
	return "dm-%d-%d" % [_started_unix, _nonce]


func _send_activity(activity: Variant) -> bool:
	if _rpc != null:
		if activity is Dictionary:
			_rpc.call("set_activity", activity)
		elif _rpc.has_method("clear_activity"):
			_rpc.call("clear_activity")
		_set_status("active")
		return true
	var cmd := activity_command(activity, OS.get_process_id(), _next_nonce())
	match transport:
		"powershell":
			if _bridge_io == null:
				return false
			_bridge_io.store_line("SET " + Marshalls.raw_to_base64(JSON.stringify(cmd).to_utf8_buffer()))
			_bridge_io.flush()
			return true
		"uds":
			if _uds == null or _uds.get_status() != StreamPeerSocket.STATUS_CONNECTED:
				return false
			return _uds.put_data(encode_frame(OP_FRAME, cmd)) == OK
	return false


# ------------------------------------------------------------------ transporte

func _start_transport() -> void:
	_ready_rpc = false
	_warned_rejected = false
	_handshake_deadline_ms = Time.get_ticks_msec() + 5000      # ponte + handshake têm de ficar 'ready' em 5 s
	_prefix_in_use = test_prefix if test_prefix != "" else "discord-ipc-"
	if force_transport == "" and _start_singleton():
		set_process(true)
		return
	var kind := force_transport
	if kind == "":
		match OS.get_name():
			"Windows":
				kind = "powershell"
			"Linux", "macOS", "FreeBSD", "NetBSD", "OpenBSD":
				kind = "uds"
	match kind:
		"powershell":
			_bridge_start()
		"uds":
			_uds_start()
		_:
			_set_status("no_transport")
	set_process(transport != "" or _retry_at_ms > 0)


func _start_singleton() -> bool:
	for n in SINGLETON_NAMES:
		if Engine.has_singleton(n):
			var obj := Engine.get_singleton(n)
			if obj != null and obj.has_method("set_activity"):
				_rpc = obj
				transport = "singleton:" + String(n)
				if obj.has_method("initialize"):
					obj.call("initialize", app_id)
				_on_ready()
				return true
	return false


func _stop_transport() -> void:
	_ready_rpc = false
	_retry_at_ms = 0
	if _rpc != null and _rpc.has_method("clear_activity"):
		_rpc.call("clear_activity")
	_rpc = null
	_bridge_stop()
	_uds_stop()
	transport = ""


## new_status: "no_client" (Discord fechado: volta a olhar a cada poll_interval_ms, sem limite),
## "bad_app_id" (o Discord recusou o ID: não insiste) ou "error" (falha de verdade: recuo e limite).
func _on_transport_lost(reason: String, new_status := "error") -> void:
	var was := status
	_bridge_stop()
	_uds_stop()
	_ready_rpc = false
	_handshake_deadline_ms = 0
	transport = ""
	last_error = reason
	_set_status(new_status)
	var now := Time.get_ticks_msec()
	match new_status:
		"no_client":
			_attempts = 0
			_retry_at_ms = now + poll_interval_ms
			if was != "no_client" and not _warned_no_client:
				_warned_no_client = true
				print("[DISCORD] Discord fechado; olho de novo a cada %s s." % str(snappedf(poll_interval_ms / 1000.0, 0.1)))
		"bad_app_id":
			_retry_at_ms = 0
			print("[DISCORD] o Discord recusou o Application ID %s (%s)." % [app_id, reason])
		_:
			_attempts += 1
			print("[DISCORD] %s (falha %d de %d)." % [reason, _attempts, MAX_ATTEMPTS])
			_retry_at_ms = now + retry_delay_ms * _attempts if _attempts < MAX_ATTEMPTS else 0
	if _retry_at_ms > 0 and enabled and not _test_run:
		set_process(true)
	else:
		_retry_at_ms = 0


func _on_ready() -> void:
	_ready_rpc = true
	_attempts = 0
	_warned_no_client = false
	if _wanted_activity != null:
		_dirty = true          # religou (opção ou Discord reaberto): reenvia a última presença
	_set_status("ready")
	_flush()


func _on_activity_ok(nm: String) -> void:
	if nm != "":
		app_name = nm
	_set_status("active")


func _on_rejected(text: String) -> void:
	last_error = text.substr(0, 160)
	if not _warned_rejected:
		_warned_rejected = true
		print("[DISCORD] atividade recusada: %s" % last_error)


func _close_reason_is_bad_id(text: String) -> bool:
	return text.replace(" ", "").contains("\"code\":%d" % CLOSE_INVALID_CLIENT)


func _process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	_drain_bridge_lines()
	_poll_uds()
	if transport == "powershell" and _bridge_pid > 0 and now - _alive_check_ms > 1000:
		_alive_check_ms = now
		if not OS.is_process_running(_bridge_pid):
			_drain_bridge_lines()
			if transport == "powershell":
				_on_transport_lost("a ponte do Discord terminou", "no_client" if _ready_rpc else "error")
	if status == "starting" and _handshake_deadline_ms > 0 and now >= _handshake_deadline_ms:
		_handshake_deadline_ms = 0
		_on_transport_lost("a ponte do Discord não completou o handshake em 5 s")   # não fica preso em 'starting'
	if _retry_at_ms > 0 and now >= _retry_at_ms:
		_retry_at_ms = 0
		if enabled and not _test_run:
			_start_transport()
	_flush()
	if transport == "" and _retry_at_ms == 0:
		set_process(false)


# ------------------------------------------------------------------ Windows: ponte PowerShell

func _powershell_path() -> String:
	var root := OS.get_environment("SystemRoot")
	if root == "":
		root = "C:\\Windows"
	var p := root + "\\System32\\WindowsPowerShell\\v1.0\\powershell.exe"
	return p if FileAccess.file_exists(p) else ""


## Pipes do Discord que existem agora. A listagem não abre nem consome nenhum pipe.
func list_pipes(prefix: String) -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(PIPE_DIR):
		if String(f).begins_with(prefix):
			out.append(String(f))
	out.sort()
	return out


func _write_bridge_script() -> String:
	const USER_PATH := "user://discord_bridge.ps1"
	var current := ""
	if FileAccess.file_exists(USER_PATH):
		current = FileAccess.get_file_as_string(USER_PATH)
	if current != BRIDGE_PS1:
		var f := FileAccess.open(USER_PATH, FileAccess.WRITE)
		if f == null:
			return ""
		f.store_string(BRIDGE_PS1)
		f.close()
	return ProjectSettings.globalize_path(USER_PATH)


func _bridge_start() -> void:
	if list_pipes(_prefix_in_use).is_empty():
		_on_transport_lost("Discord não está aberto", "no_client")
		return
	var ps := _powershell_path()
	var script := _write_bridge_script() if ps != "" else ""
	if ps == "" or script == "":
		_set_status("no_transport")
		return
	var info := OS.execute_with_pipe(ps, ["-NoLogo", "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File", script, app_id, _prefix_in_use])
	if not info.has("stdio") or int(info.get("pid", -1)) <= 0:
		_on_transport_lost("não consegui iniciar a ponte do Discord")
		return
	_bridge_io = info["stdio"]
	_bridge_pid = int(info["pid"])
	_quit_reader = false
	_alive_check_ms = Time.get_ticks_msec()
	_reader = Thread.new()
	_reader.start(_reader_loop.bind(_bridge_io))
	transport = "powershell"
	_set_status("starting")


func _reader_loop(io: FileAccess) -> void:
	while not _quit_reader:
		var line := io.get_line()
		if io.get_error() != OK and line == "":
			break
		if line != "":
			_lines_mutex.lock()
			_lines.append(line.strip_edges())
			_lines_mutex.unlock()
	_lines_mutex.lock()
	_lines.append("EOF")
	_lines_mutex.unlock()


func _drain_bridge_lines() -> void:
	_lines_mutex.lock()
	var batch: Array[String] = _lines.duplicate()
	_lines.clear()
	_lines_mutex.unlock()
	for l in batch:
		if transport != "powershell":
			return
		if l == "READY":
			_on_ready()
		elif l.begins_with("OK"):
			var nm := ""
			var parts := l.split(" ", false, 1)
			if parts.size() == 2:
				nm = Marshalls.base64_to_raw(parts[1]).get_string_from_utf8()
			_on_activity_ok(nm)
		elif l.begins_with("ERR"):
			_on_rejected(l)
		elif l == "NOCLIENT":
			_on_transport_lost("não consegui conectar ao pipe do Discord")
		elif l.begins_with("DISCONNECTED") or l.begins_with("HANDSHAKE"):
			if _close_reason_is_bad_id(l):
				_on_transport_lost(l.substr(0, 100), "bad_app_id")
			else:
				_on_transport_lost("a conexão com o Discord caiu (%s)" % l.substr(0, 100), "no_client" if _ready_rpc else "error")
		elif l == "EOF":
			_on_transport_lost("a ponte do Discord encerrou", "no_client" if _ready_rpc else "error")


func _bridge_stop() -> void:
	if _bridge_pid > 0:
		if _bridge_io != null and OS.is_process_running(_bridge_pid):
			_bridge_io.store_line("QUIT")
			_bridge_io.flush()
		_quit_reader = true
		OS.kill(_bridge_pid)
	if _reader != null:
		var t0 := Time.get_ticks_msec()
		while _reader.is_alive() and Time.get_ticks_msec() - t0 < 1500:
			OS.delay_msec(10)
		if _reader.is_alive():
			_orphans.append(_reader)   # nunca derruba o jogo por causa da ponte
		else:
			_reader.wait_to_finish()
		_reader = null
	_bridge_io = null
	_bridge_pid = -1
	_lines_mutex.lock()
	_lines.clear()
	_lines_mutex.unlock()


# ------------------------------------------------------------------ Linux/macOS: socket unix

func _env_dirs() -> PackedStringArray:
	if not test_uds_dirs.is_empty():
		return test_uds_dirs
	var out := PackedStringArray()
	for k in ["XDG_RUNTIME_DIR", "TMPDIR", "TMP", "TEMP"]:
		var v := OS.get_environment(k).strip_edges()
		if v != "" and not out.has(v):
			out.append(v)
	if not out.has("/tmp"):
		out.append("/tmp")
	return out


## Sockets do prefixo que existem agora (lista as pastas; não tenta conectar em caminho inexistente — cada
## connect falho imprime um ERROR no Godot). Snap e Flatpak incluídos.
func list_uds(bases: PackedStringArray, prefix: String) -> PackedStringArray:
	var out := PackedStringArray()
	for b in bases:
		if b == "":
			continue
		var base := b.rstrip("/")
		for sub in ["", "/snap.discord", "/app/com.discordapp.Discord", "/app/com.discordapp.DiscordCanary", "/snap.discord-canary"]:
			var dir: String = base + sub
			var d := DirAccess.open(dir)
			if d == null:
				continue
			for f in d.get_files():
				if f.begins_with(prefix):
					out.append(dir + "/" + f)
	out.sort()
	return out


## Só os caminhos que existem (stat). É o que evita os ERROR "Connection to remote host failed!" de tentar
## conectar em caminho que não existe (o DirAccess não lista sockets unix em todo sistema).
static func uds_existing(bases: PackedStringArray, prefix: String) -> PackedStringArray:
	var out := PackedStringArray()
	for c in uds_candidates(bases, prefix):
		if FileAccess.file_exists(c):
			out.append(c)
	return out


func _uds_start() -> void:
	if not ClassDB.class_exists("StreamPeerUDS"):
		_set_status("no_transport")
		return
	_uds_candidates = list_uds(_env_dirs(), _prefix_in_use)
	if _uds_candidates.is_empty():
		_uds_candidates = uds_existing(_env_dirs(), _prefix_in_use)
	_uds_index = 0
	transport = "uds"
	_set_status("starting")
	if not _uds_try_next():
		_on_transport_lost("Discord não está aberto", "no_client")


func _uds_try_next() -> bool:
	_uds_rx.clear()
	_uds_handshaken = false
	_uds = null
	while _uds_index < _uds_candidates.size():
		var path := _uds_candidates[_uds_index]
		_uds_index += 1
		var peer := StreamPeerUDS.new()
		if peer.connect_to_host(path) == OK:
			_uds = peer
			_uds_since_ms = Time.get_ticks_msec()
			return true
	return false


func _uds_stop() -> void:
	if _uds != null:
		_uds.disconnect_from_host()
	_uds = null
	_uds_rx.clear()
	_uds_handshaken = false


func _poll_uds() -> void:
	if transport != "uds" or _uds == null:
		return
	_uds.poll()
	var st := _uds.get_status()
	if st == StreamPeerSocket.STATUS_CONNECTING:
		if Time.get_ticks_msec() - _uds_since_ms > 2000 and not _uds_try_next():
			_on_transport_lost("Discord não respondeu", "no_client")
		return
	if st != StreamPeerSocket.STATUS_CONNECTED:
		if _uds_handshaken:
			_on_transport_lost("a conexão com o Discord caiu", "no_client" if _ready_rpc else "error")
		elif not _uds_try_next():
			_on_transport_lost("Discord não está aberto", "no_client")
		return
	if not _uds_handshaken:
		_uds_handshaken = true
		_uds.put_data(encode_frame(OP_HANDSHAKE, {"v": 1, "client_id": app_id}))
	var n := _uds.get_available_bytes()
	if n > 0:
		var r := _uds.get_data(n)
		if int(r[0]) == OK:
			_uds_rx.append_array(r[1])
			_handle_uds_frames()


func _handle_uds_frames() -> void:
	var res := decode_frames(_uds_rx)
	_uds_rx = res["rest"]
	if str(res["error"]) != "":
		_on_transport_lost("resposta inválida do Discord: %s" % str(res["error"]))
		return
	for fr in res["frames"]:
		var op := int(fr["op"])
		var data: Dictionary = fr["data"]
		if op == OP_PING:
			_uds.put_data(encode_frame(OP_PONG, data))
		elif op == OP_CLOSE:
			var txt := JSON.stringify(data)
			if _close_reason_is_bad_id(txt):
				_on_transport_lost(txt.substr(0, 100), "bad_app_id")
			else:
				_on_transport_lost("o Discord fechou a conexão: %s" % txt.substr(0, 100), "no_client" if _ready_rpc else "error")
			return
		elif op == OP_FRAME:
			var evt := str(data.get("evt", ""))
			if evt == "READY":
				_on_ready()
			elif evt == "ERROR":
				_on_rejected(JSON.stringify(data))
			elif str(data.get("cmd", "")) == "SET_ACTIVITY":
				var d: Variant = data.get("data", {})
				_on_activity_ok(str((d as Dictionary).get("name", "")) if d is Dictionary else "")
