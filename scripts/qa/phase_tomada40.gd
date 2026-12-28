extends RefCounted
## TOMADA_40 na área de trabalho: arquivo, estados, diálogo de continuar e rebobinar, sem confundir com a FITA_02.


static func run(q) -> void:
	Game.story_bypass = true
	q.main.debug_noai = true
	Fita01Save.limpar()
	Fita02Save.apagar()
	Game.new_run(20261227)
	q.main._load_location("corredor", "", false)
	await q._w(1.0)
	q._connect_player()
	q.main._to_desktop()
	await q._w(0.8)
	var dk: AsFitasDesktop = q.main.desktop
	dk.open_app("files")
	var files: Control = dk.app_node("files")
	files.call("_go", "fitas")
	await q._w(0.3)
	q._check("a pasta Fitas tem cinco itens, e a TOMADA_40 está pronta para abrir", int(files.call("tile_count")) == 5 and str(files.call("tile_sub", "tomada40")).contains("abrir"), str(files.call("tile_sub", "tomada40")))
	await q._shot("fitas")
	# saiu no meio, com uma cena do quintal perdida
	var sv := Fita01Save.new()
	sv.d["abertura"] = true
	sv.d["andar"] = "a"
	sv.d["tempo"] = 1500.0
	sv.d["quintal"] = [4]
	sv.d["marcas"]["camera"] = true
	sv.gravar()
	dk.volta_da_tomada40("")
	await q._w(0.4)
	q._check("saiu no meio: volta em Fitas, em curso", str(files.get("location")) == "fitas" and str(files.call("tile_sub", "tomada40")).contains("em curso") and dk.toast_text().contains("pausada"), dk.toast_text())
	files.call("activate", "tomada40")
	await q._w(0.3)
	var msg := str((dk.get("_t2_msg") as Label).text)
	q._check("o diálogo diz onde parou e quantas cenas sobram", dk.tape2_dialog_open() and msg.contains("Túnel viário") and msg.contains("14 de 15") and str((dk.get("_t2_titulo") as Label).text).contains("TOMADA_40"), msg)
	await q._shot("dialogo")
	dk.call("_rebobinar_fita02")
	await q._w(0.2)
	q._check("rebobinar pergunta antes de apagar", Fita01Save.gravado() and str((dk.get("_t2_msg") as Label).text).contains("confirmar"), str((dk.get("_t2_msg") as Label).text))
	dk.close_tape2_dialog()
	# fim do que está gravado
	sv.d["marcas"]["fim_do_trecho"] = true
	sv.gravar()
	dk.volta_da_tomada40("trecho")
	await q._w(0.3)
	q._check("fim do trecho: parou aqui", str(files.call("tile_sub", "tomada40")).contains("parou aqui") and dk.toast_text().contains("não foi gravado"), dk.toast_text())
	# o diálogo da FITA_02 continua sendo o dela
	Game.set_flag("tape01_done", true)
	Game.set_flag("tape_oribela_unlocked", true)
	var s2 := Fita02Save.new()
	s2.d["abertura"] = true
	s2.d["andar"] = "f"
	s2.gravar()
	dk.volta_da_fita02("")
	await q._w(0.3)
	dk.call("_on_tape_pressed", 1)
	await q._w(0.3)
	q._check("a FITA_02 mostra o diálogo dela", str((dk.get("_t2_titulo") as Label).text).contains("ORIBELA") and str((dk.get("_t2_msg") as Label).text).contains("fotos"), str((dk.get("_t2_msg") as Label).text))
	dk.close_tape2_dialog()
	Fita01Save.limpar()
	Fita02Save.apagar()
	q._check("limpar apaga só o save dela", not Fita01Save.gravado(), "")
