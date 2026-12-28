extends RefCounted
## Volta da FITA_02 para a área de trabalho: pausa no meio, fim da fita, álbum em Documentos, título e "continuar".


static func run(q) -> void:
	Game.story_bypass = true
	q.main.debug_noai = true
	Fita02Save.apagar()
	Game.new_run(20261224)
	q.main._load_location("corredor", "", false)
	await q._w(1.0)
	q._connect_player()
	Game.set_flag("tape01_done", true)
	q.main._to_desktop()
	await q._w(0.8)
	var dk: AsFitasDesktop = q.main.desktop
	# save no meio da fita, com três fotos de mentira
	var sv := Fita02Save.new()
	sv.d["abertura"] = true
	sv.d["andar"] = "f"
	sv.d["tempo"] = 9000.0
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://fita02_fotos"))
	var ids := ["foto_patio", "foto_vila", "foto_piscinas", "foto_fliperama", "foto_escola", "foto_shopping", "foto_praia", "foto_hotel", "foto_conjunto", "foto_ginasio", "foto_campo"]
	for i in 3:
		_foto(sv, ids[i], i)
	sv.gravar()
	dk.volta_da_fita02("")
	await q._w(0.4)
	var files: Control = dk.app_node("files")
	q._check("saiu no meio: volta em Fitas, com a FITA_02 em curso", str(files.get("location")) == "fitas" and str(files.call("tile_sub", "tape1")).contains("em curso") and dk.toast_text().contains("pausada"), dk.toast_text())
	q._check("a FITA_01 aparece vista quando a segunda já foi aberta", str(files.call("tile_sub", "tape0")).contains("vista"), str(files.call("tile_sub", "tape0")))
	q._check("três fotos, na ordem da viagem", str(dk.app_node("files")) != "" and (load("res://scripts/asfitas/os/os_app_album.gd").fotos() as Array).map(func(f: Array) -> String: return f[0]) == ["foto_patio", "foto_vila", "foto_piscinas"], "")
	# fim da fita: onze fotos
	for i in range(3, ids.size()):
		_foto(sv, ids[i], i)
	sv.d["final"] = "sozinha"
	sv.d["andar"] = "l"
	sv.gravar()
	dk.volta_da_fita02("sozinha")
	await q._w(0.6)
	q._check("fim da fita: Documentos com etiqueta e álbum", str(files.get("location")) == "documentos" and files.call("tile_control", "album") != null and files.call("tile_control", "etiqueta") != null, "n=%d" % int(files.call("tile_count")))
	q._check("o álbum abre sozinho com as onze fotos", dk.is_open("album") and int(dk.app_node("album").call("contagem")) == 11 and dk.toast_text().contains("11 fotos"), dk.toast_text())
	await q._shot("album")
	var al: Control = dk.app_node("album")
	al.call("ampliar", ["foto_vila", "user://fita02_fotos/foto_vila.jpg", "a vila parada"])
	await q._w(0.3)
	await q._shot("album_ampliada")
	files.call("_go", "fitas")
	await q._w(0.2)
	q._check("FITA_02 aparece vista depois do final", str(files.call("tile_sub", "tape1")).contains("vista"), str(files.call("tile_sub", "tape1")))
	dk.call("_on_tape_pressed", 1)
	await q._w(0.3)
	q._check("fita vista: o diálogo oferece a última cena", dk.tape2_dialog_open() and str((dk.get("_t2_msg") as Label).text).contains("última cena"), str((dk.get("_t2_msg") as Label).text))
	await q._shot("dialogo_fita_vista")
	dk.close_tape2_dialog()
	q.main._show_title()
	await q._w(1.0)
	var meta := str((q.main.title.get("_continue_meta") as Label).text)
	q._check("título: CONTINUAR mostra a FITA 01 e a FITA 02 vistas", meta.contains("FITA 01 VISTA") and meta.contains("FITA 02 VISTA"), meta)
	await q._shot("titulo")
	Fita02Save.apagar()
	q._check("apagar limpa o save e as fotos", not Fita02Save.existe() and DirAccess.get_files_at("user://fita02_fotos").is_empty(), "")


static func _foto(sv: Fita02Save, id: String, i: int) -> void:
	var im := (load("res://assets/fita02/tex/fli_painel_%d.jpg" % (1 + i % 7)) as Texture2D).get_image()
	if im.is_compressed():
		im.decompress()
	im.convert(Image.FORMAT_RGB8)
	var alt := int(im.get_width() * 0.75)
	im = im.get_region(Rect2i(0, maxi(0, int((im.get_height() - alt) / 2.0)), im.get_width(), mini(alt, im.get_height())))
	im.resize(960, 720)
	var arq := "user://fita02_fotos/%s.jpg" % id
	im.save_jpg(arq, 0.9)
	sv.d["album"][id] = arq
