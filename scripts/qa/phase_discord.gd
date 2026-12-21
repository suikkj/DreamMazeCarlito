extends RefCounted
## Fase de QA `discord` — Discord Rich Presence. Nunca toca no Discord de verdade:
##   Windows: servidor de named pipe falso num PowerShell separado (exercita a ponte real).
##            O prefixo do pipe é exclusivo do teste (`dmqa-ipc-`), então é impossível conectar no seu Discord.
##   Linux/macOS: UDSServer em processo num socket unix falso em /tmp.
## OBS: o Godot 4.7 não implementa socket unix no Windows (ERR_UNAVAILABLE), por isso cada sistema
## roda o transporte que de fato usa.

const Fakes := preload("res://scripts/qa/discord_fake.gd")
const PREFIX := "dmqa-ipc-"


static func _discord_wait(fake, q, cond: Callable, seconds: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(seconds * 1000.0):
		if fake != null:
			fake.poll()
		await q.get_tree().process_frame
		if bool(cond.call()):
			return true
		await q._w(0.05)
	if fake != null:
		fake.poll()
	return bool(cond.call())


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	q.main._show_title()
	await q._w(0.5)

	# ---------------- 1) funções puras
	var enc := DiscordPresence.encode_frame(0, {"v": 1, "client_id": DiscordPresence.APP_ID})
	q._check("quadro: op (4 bytes LE) + tamanho (4 bytes LE) + JSON UTF-8", enc.decode_u32(0) == 0 and int(enc.decode_u32(4)) == enc.size() - 8, "tam=%d" % enc.size())
	var dec := DiscordPresence.decode_frames(enc)
	q._check("quadro: ida e volta preserva op e client_id", (dec["frames"] as Array).size() == 1 and int(dec["frames"][0]["op"]) == 0 and str(dec["frames"][0]["data"].get("client_id", "")) == DiscordPresence.APP_ID and (dec["rest"] as PackedByteArray).is_empty(), str(dec["frames"]))
	var cut := enc.slice(0, enc.size() - 3)
	var dec2 := DiscordPresence.decode_frames(cut)
	var dec3 := DiscordPresence.decode_frames((dec2["rest"] as PackedByteArray) + enc.slice(enc.size() - 3))
	q._check("quadro cortado ao meio: espera o resto e completa depois", (dec2["frames"] as Array).is_empty() and (dec3["frames"] as Array).size() == 1, "")
	var two := enc + DiscordPresence.encode_frame(3, {"nonce": "x"})
	var dec4 := DiscordPresence.decode_frames(two)
	q._check("dois quadros colados no mesmo buffer: saem os dois, na ordem", (dec4["frames"] as Array).size() == 2 and int(dec4["frames"][1]["op"]) == 3, "")
	var huge := PackedByteArray()
	huge.resize(8)
	huge.encode_u32(0, 1)
	huge.encode_u32(4, 5 * 1024 * 1024)
	q._check("quadro com tamanho absurdo é recusado com erro (não aloca)", str(DiscordPresence.decode_frames(huge)["error"]) != "", "")
	var long_txt := DiscordPresence.clip_text("x".repeat(300))
	q._check("texto > 100 caracteres é cortado e termina em reticências", long_txt.length() <= 100 and long_txt.ends_with("…"), "len=%d" % long_txt.length())
	var act := DiscordPresence.build_activity("a", "Fita 01 · Andar 02", "DreamMaze", 1700000000)
	q._check("texto de 1 caractere é omitido (< 2 o Discord rejeita); o outro segue", not act.has("details") and str(act.get("state", "")) == "Fita 01 · Andar 02", str(act))
	q._check("atividade leva timestamps.start e a arte 'dreammaze'", int(act["timestamps"]["start"]) == 1700000000 and str(act["assets"]["large_image"]) == "dreammaze", "")
	q._check("limpar = SET_ACTIVITY sem a chave 'activity'", not (DiscordPresence.activity_command(null, 7, "n")["args"] as Dictionary).has("activity") and not (DiscordPresence.activity_command({}, 7, "n")["args"] as Dictionary).has("activity") and (DiscordPresence.activity_command({"details": "xx"}, 7, "n")["args"] as Dictionary).has("activity"), "")
	q._check("Application ID: o do Lucas (19 dígitos) vale; vazio/letras/tamanho errado não", DiscordPresence.APP_ID == "1584244495875178600" and DiscordPresence.valid_app_id(DiscordPresence.APP_ID) and not DiscordPresence.valid_app_id("") and not DiscordPresence.valid_app_id("abc") and not DiscordPresence.valid_app_id("1584244495875178a00") and not DiscordPresence.valid_app_id("1".repeat(40)), "")
	q._check("nome de sala em caixa alta vira texto normal ('Escritório do Dr. Linus')", DiscordPresence.pretty_place("ESCRITÓRIO DO DR. LINUS") == "Escritório do Dr. Linus" and DiscordPresence.pretty_place("ACHADOS E PERDIDOS") == "Achados e Perdidos" and DiscordPresence.pretty_place("CAPELA DE AGALEON") == "Capela de Agaleon" and DiscordPresence.pretty_place("ANDAR 3") == "Andar 3", DiscordPresence.pretty_place("ESCRITÓRIO DO DR. LINUS"))
	var ps_src: String = DiscordPresence.BRIDGE_PS1
	var ps_bad := false
	for w in ["EncodedCommand", "Invoke-Expression", "DownloadString", "WebClient", "Start-Process", "Invoke-WebRequest", "Invoke-RestMethod", "iex "]:
		if ps_src.contains(w):
			ps_bad = true
	q._check("ponte PowerShell é só local: sem rede, sem -EncodedCommand, sem iex, sem Start-Process", not ps_bad and ps_src.contains("NamedPipeClientStream"), "")
	var has_flag := false
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--qa"):
			has_flag = true
	q._check("este QA roda com --qa* (marcador de execução de teste)", has_flag, str(OS.get_cmdline_user_args()))

	# ---------------- 2) padrões e opções
	var g0 = load("res://scripts/game.gd").new()
	q._check("padrão de fábrica: presença no Discord LIGADA", bool(g0.settings.get("discord_presence", false)), str(g0.settings.get("discord_presence")))
	g0.free()
	var rows_opt := false
	var rows_os := false
	q.main.title._show_options()
	await q._w(0.5)
	for d in q.main.title._options._descs:
		if str(d["key"]) == "discord_presence" and str(d["kind"]) == "toggle":
			rows_opt = true
	if q.main.title._options._rows.size() >= 1:
		var found_row := false
		for b in q.main.title._options._rows:
			if (b as Button).text.to_lower().contains("discord"):   # UiKit.pretty deixa 'Discord' maiúsculo
				found_row = true
		rows_opt = rows_opt and found_row
		if q.main.title._options.has_method("close"):
			q.main.title._options.close()
		else:
			q.main.title._options.visible = false
		await q._w(0.2)
	# Configurações do KALI-OS (a02_opcoes) leem SettingsApply.desktop_rows(); o antigo
	# const ROWS de os_app_settings.gd saiu na reforma das Opções (a fase quebrava em 14/41).
	for r: Dictionary in SettingsApply.desktop_rows():
		if str(r.get("key", "")) == "discord_presence":
			rows_os = true
	q._check("Opções do jogo e Configurações do KALI-OS têm a chave 'presença no discord'", rows_opt and rows_os, "opções=%s desktop=%s" % [str(rows_opt), str(rows_os)])
	q._check("em execução de teste a instância do jogo NÃO liga a presença ('test_run', sem transporte)", q.main.discord != null and q.main.discord.status == "test_run" and q.main.discord.transport == "", str(q.main.discord.snapshot()))

	var dn := DiscordPresence.new()
	dn.allow_in_tests = true
	dn.test_prefix = PREFIX + "offline-"
	dn.poll_interval_ms = 500
	dn.min_interval_ms = 250
	q.main.add_child(dn)
	await q._w(0.4)
	q._check("sem Discord aberto o módulo fica quieto: 'no_client', sem transporte e sem processo", dn.status == "no_client" and dn.transport == "", dn.status)
	var sent_offline: bool = dn.set_activity("x", "y")
	q._check("set_activity sem Discord guarda a intenção (pendente=true) e é reenviada quando conectar (status 'no_client')", dn._dirty and dn._wanted_activity != null and dn.status == "no_client", str(dn.snapshot()))
	OS.set_environment("DISCORD_APP_ID", "abc")
	dn.refresh()
	await q._w(0.1)
	q._check("Application ID inválido (env) vira 'no_app_id' e nada é aberto", dn.status == "no_app_id" and dn.transport == "", dn.status)
	OS.unset_environment("DISCORD_APP_ID")
	dn.refresh()
	await q._w(0.1)
	Game.set_setting("discord_presence", false, false)
	await q._w(0.1)
	q._check("opção desligada => 'disabled'", dn.status == "disabled", dn.status)
	Game.set_setting("discord_presence", true, false)
	await q._w(0.3)
	q._check("opção religada => volta a procurar o Discord", dn.status == "no_client" or dn.status == "starting", dn.status)
	dn.queue_free()
	await q._w(0.1)

	# ---------------- 3) transporte de ponta a ponta contra o servidor falso
	var is_win := OS.get_name() == "Windows"
	var fake = null
	# Linux/macOS: socket unix tem limite de ~100 caracteres no caminho → /tmp curto; Windows: pasta do agente
	var tmpdir := "C:/dm-work/agents/scratch/discord_qa_tmp" if is_win else "/tmp/dmqa_discord_%d" % OS.get_process_id()
	if is_win:
		DirAccess.make_dir_recursive_absolute(tmpdir)
		var script_path := tmpdir + "/fake_discord.ps1"
		var f := FileAccess.open(script_path, FileAccess.WRITE)
		f.store_string(Fakes.FAKE_PS1)
		f.close()
		fake = Fakes.DiscordFakePs.new(tmpdir, script_path, PREFIX + "e2e-", DiscordPresence.APP_ID)
	elif ClassDB.class_exists("UDSServer"):
		fake = Fakes.DiscordFakeUds.new(tmpdir, PREFIX + "e2e-", DiscordPresence.APP_ID)
	if fake == null:
		q._check("transporte de mentira disponível neste sistema", false, "sistema=%s" % OS.get_name())
		return
	fake.app_name = "DreamMaze"

	var dp := DiscordPresence.new()
	dp.allow_in_tests = true
	dp.test_prefix = PREFIX + "e2e-"
	dp.poll_interval_ms = 600
	dp.min_interval_ms = 400
	dp.retry_delay_ms = 600
	if not is_win:
		dp.force_transport = "uds"
		dp.test_uds_dirs = PackedStringArray([tmpdir])
	q.main.add_child(dp)
	await q._w(0.4)
	q._check("nenhum servidor de mentira aberto ainda: 'no_client' (não existe pipe do Discord com esse prefixo)", dp.status == "no_client" and dp.transport == "", dp.status)
	fake.open()
	var up := await _discord_wait(fake, q, func() -> bool: return dp.status == "ready", 15.0)
	q._check("%s: handshake de ponta a ponta chega em READY (o servidor respondeu ao client_id)" % ("ponte PowerShell" if is_win else "socket unix"), up and dp.status == "ready", "status=%s transporte=%s erro=%s" % [dp.status, dp.transport, dp.last_error])
	var hs: Array = []
	for fr in fake.frames:
		if int(fr["op"]) == 0:
			hs.append(fr["data"])
	q._check("handshake enviado = opcode 0 {v:1, client_id:1584244495875178600}", hs.size() == 1 and int((hs[0] as Dictionary).get("v", 0)) == 1 and str((hs[0] as Dictionary).get("client_id", "")) == DiscordPresence.APP_ID, str(hs))
	dp.set_activity("Explorando: Escritório do Dr. Linus", "Fita 01 · Andar 00")
	var act_ok := await _discord_wait(fake, q, func() -> bool: return fake.activity_frames().size() >= 1, 8.0)
	var last: Variant = fake.last_activity()
	var last_d: Dictionary = last if last is Dictionary else {}
	var args: Dictionary = (fake.activity_frames()[-1] as Dictionary).get("args", {}) if fake.activity_frames().size() >= 1 else {}
	q._check("SET_ACTIVITY enviado: details/state em PT-BR com acento, activity.assets.large_image='dreammaze'", act_ok and str(last_d.get("details", "")) == "Explorando: Escritório do Dr. Linus" and str(last_d.get("state", "")) == "Fita 01 · Andar 00" and str(last_d.get("assets", {}).get("large_image", "")) == "dreammaze", str(last_d))
	q._check("o comando é SET_ACTIVITY com pid do jogo e nãoce próprio", str((fake.activity_frames()[-1] as Dictionary).get("cmd", "")) == "SET_ACTIVITY" and int(args.get("pid", 0)) == OS.get_process_id() and str((fake.activity_frames()[-1] as Dictionary).get("nonce", "")) != "", str((fake.activity_frames()[-1] as Dictionary).get("cmd", "")))
	var got_name := await _discord_wait(fake, q, func() -> bool: return dp.app_name == "DreamMaze", 3.0)
	q._check("o nome que o Discord devolveu foi lido (app_name='DreamMaze')", got_name and dp.app_name == "DreamMaze", dp.app_name)
	q._check("status 'active' depois do SET_ACTIVITY aceito", dp.status == "active" and not dp._dirty, dp.status)

	# ---- agrupamento: rajada de trocas de sala só manda a última (1 envio a cada min_interval_ms)
	var before: int = int(fake.activity_frames().size())
	for i in 7:
		dp.set_activity("rajada %d" % i, "estado %d" % i)
		await q._w(0.02)
	var burst_ok := await _discord_wait(fake, q, func() -> bool: return str((fake.last_activity() as Dictionary).get("details", "") if fake.last_activity() is Dictionary else "") == "rajada 6", 3.0)
	await q._w(0.6)
	var after: int = int(fake.activity_frames().size())
	q._check("rajada de 7 trocas de sala vira no máximo 1 envio, e o último é o mais recente ('rajada 6')", burst_ok and after - before <= 1, "envios=%d último=%s" % [after - before, str((fake.last_activity() as Dictionary).get("details", "") if fake.last_activity() is Dictionary else "")])

	# ---- limpar a presença
	dp.clear_activity()
	var cleared := await _discord_wait(fake, q, func() -> bool: return fake.last_activity() == null and fake.activity_frames().size() > after, 3.0)
	q._check("clear_activity manda SET_ACTIVITY sem a chave activity (presença some)", cleared, "envios=%d" % fake.activity_frames().size())

	# ---- texto longo é recortado
	dp.set_activity("d".repeat(160), "e".repeat(160))
	await q._w(0.9)
	fake.poll()
	var acts_long: Array = fake.activity_frames()
	var long_wrap: Dictionary = (acts_long[-1] as Dictionary).get("args", {}) if acts_long.size() > after else {}
	var long_act: Variant = long_wrap.get("activity", null)
	var ok_long := long_act is Dictionary and str((long_act as Dictionary).get("details", "")).length() <= 100 and str((long_act as Dictionary).get("details", "")).length() >= 90 and str((long_act as Dictionary).get("state", "")).length() <= 100
	q._check("details/state com 160 caracteres chegam ao Discord com no máximo 100", ok_long, "details=%d state=%d" % [str((long_act as Dictionary).get("details", "")).length() if long_act is Dictionary else -1, str((long_act as Dictionary).get("state", "")).length() if long_act is Dictionary else -1])

	# ---- opção desligada tira a presença (limpa e encerra o transporte)
	Game.set_setting("discord_presence", false, false)
	await q._w(0.4)
	q._check("desligar a opção => 'disabled' e transporte encerrado (sem processo pendurado)", dp.status == "disabled" and dp.transport == "", "%s / %s" % [dp.status, dp.transport])
	Game.set_setting("discord_presence", true, false)
	await q._w(0.4)
	q._check("religar a opção => volta a procurar o Discord ('no_client' ou 'starting'/'ready')", dp.status in ["no_client", "starting", "ready"], dp.status)

	# ---- servidor cai (Discord fechou): volta a olhar sozinho
	fake.close()
	var lost := await _discord_wait(fake, q, func() -> bool: return dp.status == "no_client" and dp.transport == "", 10.0)
	q._check("o Discord fechou => 'no_client' (volta a procurar a cada poll_interval_ms, sem tentar de novo até lá)", lost, "status=%s erro=%s" % [dp.status, dp.last_error])
	fake.open()
	var back := await _discord_wait(fake, q, func() -> bool: return dp.status in ["ready", "active"], 20.0)
	q._check("o Discord voltou => reconecta sozinho e reenvia a última presença", back, "status=%s transporte=%s erro=%s" % [dp.status, dp.transport, dp.last_error])
	if back:
		var resend := await _discord_wait(fake, q, func() -> bool: return fake.activity_frames().size() >= 1, 5.0)
		q._check("a última presença conhecida foi reenviada ao reconectar", resend, str(fake.last_activity()))

	# ---- ID errado: o Discord manda CLOSE 4000 -> "bad_app_id", não insiste sem parar
	# (o Discord real aceita só uma conexão por pipe: encerra o dp antes, como o SO faria)
	dp.shutdown()
	await q._w(0.5)
	fake.open()          # o servidor falso volta a escutar (é o único cliente por pipe, como no Discord) e segue esperando o ID real; quem manda o ID errado é o jogo
	await q._w(0.2)
	var dp2 := DiscordPresence.new()
	dp2.allow_in_tests = true
	dp2.test_prefix = PREFIX + "e2e-"
	dp2.poll_interval_ms = 400
	dp2.retry_delay_ms = 400
	OS.set_environment("DISCORD_APP_ID", "111111111111111111")
	if not is_win:
		dp2.force_transport = "uds"
		dp2.test_uds_dirs = PackedStringArray([tmpdir])
	q.main.add_child(dp2)      # _ready() chama refresh() já dentro da árvore (set_process não vale fora dela)
	await q._w(0.1)
	var bad := await _discord_wait(fake, q, func() -> bool: return dp2.status == "bad_app_id", 15.0)
	q._check("ID recusado pelo Discord (CLOSE 4000) => 'bad_app_id' e para de tentar", bad and dp2._retry_at_ms == 0 and dp2.transport == "", "status=%s erro=%s" % [dp2.status, dp2.last_error])
	if not bad:
		print("[QA discord] dp2 det: ", dp2.snapshot(), " erro=", dp2.last_error, " cand=", dp2._uds_candidates, " idx=", dp2._uds_index, " uds=", dp2._uds != null, " proc=", dp2.is_processing())
	OS.unset_environment("DISCORD_APP_ID")
	dp2.queue_free()
	await q._w(0.6)
	q._check("shutdown encerra o transporte e não deixa processo", dp.transport == "" and (not is_win or dp._bridge_pid <= 0), "status=%s transporte=%s" % [dp.status, dp.transport])
	if is_win:
		var out: Array = []
		OS.execute("powershell.exe", ["-NoProfile", "-Command", "(Get-Process -Id %d -ErrorAction SilentlyContinue | Measure-Object).Count" % fake.pid], out)
		q._check("servidor falso encerrado", fake.pid <= 0 or not OS.is_process_running(fake.pid), str(out))
	fake.close()
	dp.queue_free()

	# ---------------- 4) o jogo de verdade monta o texto por estado
	var main = q.main
	var orig = main.discord
	var probe := DiscordPresence.new()
	probe.allow_in_tests = true
	probe.test_prefix = PREFIX + "probe-"
	probe.status = "ready"
	probe._ready_rpc = true
	if main.discord != null:
		main.discord.queue_free()
		main.discord = null
		await q._w(0.1)
	main.discord = probe
	main.add_child(probe)
	main._discord_key = ""
	Game.new_run(20261220)
	main.mode = "game"
	main._load_location("escritorio", "", false)
	await q._w(1.2)
	main._discord_sync()
	await q._w(0.1)
	var act_esc: Variant = probe._wanted_activity
	var want_floor := "Fita 01 · Andar " + Game.floor_label(int(Game.run.get("floor", 0)))
	q._check("no escritório: details='Explorando: Escritório do Dr. Linus' e state='Fita 01 · Andar <andar do run>'", act_esc is Dictionary and str((act_esc as Dictionary).get("details", "")) == "Explorando: Escritório do Dr. Linus" and str((act_esc as Dictionary).get("state", "")) == want_floor, "quer=%s veio=%s" % [want_floor, str(act_esc)])
	main.mode = "title"
	main._discord_sync()
	await q._w(0.1)
	q._check("no título: details='No menu principal', sem state", probe._wanted_activity is Dictionary and str((probe._wanted_activity as Dictionary).get("details", "")) == "No menu principal" and not (probe._wanted_activity as Dictionary).has("state"), str(probe._wanted_activity))
	if orig != null:
		probe.queue_free()
		main.discord = orig
	main._discord_sync()
