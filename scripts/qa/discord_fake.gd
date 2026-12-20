extends RefCounted
## Servidores falsos do Discord para a fase de QA `discord` (scripts/qa/phase_discord.gd).
## Nenhum teste toca no Discord de verdade: o módulo é apontado para um prefixo de pipe/socket só do teste.
##
## - DiscordFakePs (Windows): inicia um PowerShell separado com um named pipe de verdade
##   (System.IO.Pipes.NamedPipeServerStream) — exercita a ponte real de ponta a ponta.
## - DiscordFakeUds (Linux/macOS): UDSServer em processo no socket unix de mentira.
## Os dois registram os quadros que o jogo mandou em `frames` ({"op", "data"}) e respondem
## ao handshake com READY (ou CLOSE 4000 se o client_id não bater).

const FAKE_PS1 := """param([string]$name, [string]$log, [string]$appId, [string]$appName)
$ErrorActionPreference = 'Stop'
function Log([string]$s) { [IO.File]::AppendAllText($log, $s + [Environment]::NewLine) }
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
$srv = New-Object System.IO.Pipes.NamedPipeServerStream($name, [System.IO.Pipes.PipeDirection]::InOut, 1, [System.IO.Pipes.PipeTransmissionMode]::Byte, [System.IO.Pipes.PipeOptions]::None)
Log 'LISTEN'
$srv.WaitForConnection()
Log 'CONNECTED'
try {
  while ($true) {
    $h = Read-Exact $srv 8
    $op = [BitConverter]::ToInt32($h, 0); $len = [BitConverter]::ToInt32($h, 4)
    $body = New-Object byte[] 0
    if ($len -gt 0) { $body = Read-Exact $srv $len }
    $txt = [Text.Encoding]::UTF8.GetString($body)
    Log ('FRAME ' + $op + ' ' + [Convert]::ToBase64String($body))
    if ($op -eq 0) {
      if ($txt -match ('"client_id"\\s*:\\s*"' + $appId + '"')) { Send-Frame $srv 1 '{"cmd":"DISPATCH","evt":"READY","data":{"v":1,"user":{"id":"1","username":"fake"}}}' }
      else { Send-Frame $srv 2 '{"code":4000,"message":"Invalid Client ID"}'; break }
    } elseif ($op -eq 1) {
      $nonce = ''
      if ($txt -match '"nonce"\\s*:\\s*"([^"]*)"') { $nonce = $Matches[1] }
      if ($txt -match '"activity"') { $data = '{"name":"' + $appName + '","application_id":"' + $appId + '"}' } else { $data = 'null' }
      Send-Frame $srv 1 ('{"cmd":"SET_ACTIVITY","data":' + $data + ',"evt":null,"nonce":"' + $nonce + '"}')
    }
  }
} catch { Log ('END ' + $_.Exception.Message) }
"""


class DiscordFake extends RefCounted:
	var frames: Array = []          # {"op": int, "data": Dictionary} em ordem
	var app_id := ""
	var app_name := "DreamMaze"
	var prefix := ""
	var rise := 0
	func open() -> void:
		pass
	func close() -> void:
		pass
	func poll() -> void:
		pass
	func is_open() -> bool:
		return false
	func activity_frames() -> Array:
		var out: Array = []
		for f in frames:
			if int(f["op"]) == 1:
				out.append(f["data"])
		return out
	func last_activity() -> Variant:
		var acts := activity_frames()
		for i in range(acts.size() - 1, -1, -1):
			var a: Variant = (acts[i] as Dictionary).get("args", {}).get("activity", null)
			if a is Dictionary:
				return a
			return null            # esse último quadro foi "limpar"
		return null


class DiscordFakeUds extends DiscordFake:
	var dir := ""
	var server: UDSServer = null
	var peer: StreamPeerUDS = null
	var rx := PackedByteArray()
	func _init(p_dir: String, p_prefix: String, p_app_id: String) -> void:
		dir = p_dir
		prefix = p_prefix
		app_id = p_app_id
	func _path() -> String:
		return "%s/%s0" % [dir, prefix]
	func open() -> void:
		rise += 1
		frames.clear()
		rx.clear()
		if peer != null:
			peer.disconnect_from_host()
			peer = null
		if server != null:
			server.stop()
			server = null
		DirAccess.make_dir_recursive_absolute(dir)
		if FileAccess.file_exists(_path()):
			DirAccess.remove_absolute(_path())
		server = UDSServer.new()
		server.listen(_path())
	func close() -> void:
		if peer != null:
			peer.disconnect_from_host()
			peer = null
		if server != null:
			server.stop()
			server = null
		if FileAccess.file_exists(_path()):
			DirAccess.remove_absolute(_path())
	func is_open() -> bool:
		return server != null and server.is_listening()
	func poll() -> void:
		if server == null:
			return
		if peer == null:
			if server.is_connection_available():
				peer = server.take_connection()
			else:
				return
		if peer != null and peer.get_status() != StreamPeerSocket.STATUS_CONNECTED:
			peer = null
			return
		var n := peer.get_available_bytes()
		if n > 0:
			var r := peer.get_data(n)
			if int(r[0]) == OK:
				rx.append_array(r[1])
		var res := DiscordPresence.decode_frames(rx)
		rx = res["rest"]
		for fr in res["frames"]:
			frames.append(fr)
			_answer(fr)
	func _answer(fr: Dictionary) -> void:
		var data: Dictionary = fr["data"]
		match int(fr["op"]):
			0:
				if str(data.get("client_id", "")) == app_id:
					_send(1, {"cmd": "DISPATCH", "evt": "READY", "data": {"v": 1, "user": {"id": "1", "username": "fake"}}})
				else:
					_send(2, {"code": 4000, "message": "Invalid Client ID"})
			1:
				var args: Dictionary = data.get("args", {})
				var body: Variant = {"name": app_name, "application_id": app_id} if args.has("activity") else null
				_send(1, {"cmd": "SET_ACTIVITY", "data": body, "evt": null, "nonce": data.get("nonce", "")})
	func _send(op: int, payload: Dictionary) -> void:
		if peer != null:
			peer.put_data(DiscordPresence.encode_frame(op, payload))


class DiscordFakePs extends DiscordFake:
	var ps := ""
	var ps1_path := ""
	var dir := ""
	var pid := -1
	var log_path := ""
	func _init(p_dir: String, p_script: String, p_prefix: String, p_app_id: String) -> void:
		dir = p_dir
		ps1_path = p_script
		prefix = p_prefix
		app_id = p_app_id
		ps = OS.get_environment("SystemRoot") + "\\System32\\WindowsPowerShell\\v1.0\\powershell.exe"
	func open() -> void:
		rise += 1
		frames.clear()
		log_path = "%s/fake_%d.log" % [dir, rise]
		if FileAccess.file_exists(log_path):
			DirAccess.remove_absolute(log_path)
		pid = OS.create_process(ps, ["-NoLogo", "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File", ps1_path, prefix + "0", log_path, app_id, app_name])
	func close() -> void:
		if pid > 0:
			OS.kill(pid)
			pid = -1
	func is_open() -> bool:
		return pid > 0 and OS.is_process_running(pid)
	func poll() -> void:
		if log_path == "" or not FileAccess.file_exists(log_path):
			return
		frames.clear()
		for line in FileAccess.get_file_as_string(log_path).split("\n", false):
			var l := String(line).strip_edges()
			if l.begins_with("FRAME "):
				var parts := l.split(" ", false, 2)
				if parts.size() == 3:
					var txt := Marshalls.base64_to_raw(parts[2]).get_string_from_utf8()
					var parsed: Variant = JSON.parse_string(txt)
					frames.append({"op": int(parts[1]), "data": parsed if parsed is Dictionary else {}})
