class_name Fita02Foto
extends CanvasLayer
## A câmera do Carlito nas mãos da Oribela. Clique tira a foto: o flash ilumina o mundo por
## um instante e a cópia mostra também a camada que o olho não vê (Fita02Andar.CAMADA_FOTO).

signal tirada(ids: Array)

const LADO := Vector2i(960, 720)
const POSES := 24
const VER := 2.8
const RECARGA := 0.7             # segundos entre duas fotos: o flash carregando. Também não deixa gastar duas poses num clique duplo

var main: Node
var ocupada := false
var ultima: Image
var ultimos := []                 # ids acertados na última foto
var _sv: SubViewport
var _cam: Camera3D
var _flash: SpotLight3D
var _flash_olho: SpotLight3D      # com fotossensibilidade: o que o olho vê do flash, fraco e sem estalo (a cópia sai igual)
var _pronta := 0.0
var _papel: PanelContainer
var _img: TextureRect
var _cap: Label
var _cont: Label
var _tw: Tween


func _ready() -> void:
	layer = 72
	_sv = SubViewport.new()
	_sv.size = LADO
	_sv.own_world_3d = false
	_sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_sv.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA
	add_child(_sv)
	_cam = Camera3D.new()
	_cam.near = 0.05
	_cam.far = 260.0
	_cam.cull_mask &= ~(Fita02Espelhos.CAMADA_ESPELHO | Fita02Andar.CAMADA_SO_OLHO)      # o corpo dela só existe no espelho
	_sv.add_child(_cam)
	_cam.current = true

	_papel = PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color("ece6d6")
	st.set_content_margin_all(16)
	st.content_margin_bottom = 12
	st.shadow_color = Color(0, 0, 0, 0.55)
	st.shadow_size = 22
	st.set_corner_radius_all(3)
	_papel.add_theme_stylebox_override("panel", st)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	_papel.add_child(v)
	_img = TextureRect.new()
	_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_img.stretch_mode = TextureRect.STRETCH_SCALE
	_img.custom_minimum_size = Vector2(600, 450)
	v.add_child(_img)
	_cap = Fita02Janelas.manuscrito("", 34)
	_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cap.custom_minimum_size.y = 44
	v.add_child(_cap)
	_papel.visible = false
	_papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_papel)

	_cont = Label.new()
	_cont.add_theme_font_override("font", load("res://assets/fonts/VCR_OSD_MONO_1.001.ttf"))
	_cont.add_theme_font_size_override("font_size", 22)
	_cont.add_theme_color_override("font_color", Color("f2ead6"))
	_cont.add_theme_color_override("font_outline_color", Color.BLACK)
	_cont.add_theme_constant_override("outline_size", 4)
	_cont.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_cont)


var _zoom_visto := 1.0


func _process(_delta: float) -> void:
	if main == null or main.player == null:
		return
	if not is_equal_approx(main.player.zoom, _zoom_visto):
		mostrar_poses(int(main.save.d["poses"]))
	# mora em cima da bateria, encostado à direita, e cresce com ela (Opções > escala de osd)
	var bat := main.hud.get("_battery") as Control
	if bat != null and bat.is_visible_in_tree():
		_cont.add_theme_font_size_override("font_size", int(round(22.0 * clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0))))
		_cont.reset_size()
		var r := bat.get_global_rect()
		_cont.position = Vector2(r.end.x - _cont.size.x, r.position.y - _cont.size.y - 10.0)


func mostrar_poses(n: int) -> void:
	_zoom_visto = main.player.zoom if main.player != null else 1.0
	_cont.text = "FOTO %02d" % n if _zoom_visto <= 1.0 else "FOTO %02d\nZOOM %.1fx" % [n, _zoom_visto]
	_cont.visible = main.feito("camera")
	_cont.modulate = Color(1, 0.45, 0.35) if n <= 3 else Color.WHITE


func tirar() -> void:
	if ocupada or main.relogio < _pronta or (main.andar.has_method("pode_foto") and not main.andar.pode_foto()):
		return
	if int(main.save.d["poses"]) <= 0:
		main.tocar("foto_vazia", -10.0)
		main.legenda("Acabou o filme. Tem mais na barraca.")
		return
	ocupada = true
	_pronta = main.relogio + RECARGA
	main.save.d["poses"] = int(main.save.d["poses"]) - 1
	mostrar_poses(main.save.d["poses"])
	var olho: Camera3D = main.player.camera
	if _flash == null or not is_instance_valid(_flash):
		_flash = SpotLight3D.new()
		_flash.spot_range = 26.0
		_flash.spot_angle = 50.0
		_flash.spot_angle_attenuation = 0.6
		_flash.light_energy = 11.0
		_flash.light_color = Color(1.0, 0.97, 0.9)
		_flash.shadow_enabled = true
		_flash.position = Vector3(0.09, 0.07, 0)
		olho.add_child(_flash)
	# flash automático: a luz se ajusta ao que está na frente (parede branca a dois metros não estoura) e, longe, nem tenta
	var o3 := olho.global_position
	var bate := main.player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o3, o3 - olho.global_basis.z * 26.0, 1)) as Dictionary
	var longe := 26.0 if bate.is_empty() else o3.distance_to(bate["position"])
	_flash.light_energy = (clampf(0.62 * longe, 1.1, 8.0) if longe < 14.0 else 3.0) * main.andar.flash
	_flash.layers = Fita02Andar.CAMADA_FOTO if main.calmo else 1      # só a câmera da cópia vê esta camada
	_flash.visible = true
	if main.calmo:
		_clarao_manso()
	_cam.global_transform = olho.global_transform
	_cam.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(26.0)) / main.player.zoom))
	main.tocar("foto_obturador", -5.0)
	ultimos = []
	var quase := false
	for a: Dictionary in main.andar.alvos:
		if not _enquadra(a):
			continue
		if a["quando"].is_valid() and not a["quando"].call():
			quase = quase or a["album"]
			continue
		ultimos.append(a["id"])
	get_tree().call_group("fita02_flash", "ao_flash", _cam.global_position, -_cam.global_basis.z)
	if DisplayServer.get_name() == "headless":
		ultima = Image.create(8, 6, false, Image.FORMAT_RGB8)
		await get_tree().process_frame
	else:
		await _bater_chapa()
	await get_tree().create_timer(0.06, true, false, true).timeout
	if is_instance_valid(_flash):
		_flash.visible = false
	var nova := ""
	for id: String in ultimos:
		if main.FOTOS.has(id) and not main.save.d["album"].has(id):
			_guardar(id)
			nova = id
	_revelar(str(main.FOTOS.get(nova, "")))
	if nova != "":
		main.tocar("foto_album", -8.0)
		main.legenda("Essa vai pro álbum.")
	elif quase:
		main.legenda("Quase. Ainda falta alguma coisa nesta foto.")
	var chamar := main.andar.alvos.filter(func(a: Dictionary) -> bool: return a["id"] in ultimos and a["ao"].is_valid()) as Array
	main.gravar()
	ocupada = false
	tirada.emit(ultimos)
	for a: Dictionary in chamar:
		a["ao"].call()


## Uma chapa jogada fora enquanto a tela está preta: a câmera monta os próprios buffers antes da primeira foto de verdade.
func aquecer() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_cam.global_transform = main.player.camera.global_transform
	_sv.msaa_3d = get_viewport().msaa_3d
	_sv.render_target_update_mode = SubViewport.UPDATE_ONCE


## A cópia tem de usar o mesmo MSAA da tela: com outro, a placa recompila cada material que a foto vê,
## e a primeira foto de cada andar parava o jogo (de 50 a 600 ms). O serrilhado sai no SMAA.
func _bater_chapa() -> void:
	_sv.msaa_3d = get_viewport().msaa_3d
	_sv.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	ultima = _sv.get_texture().get_image()


## O flash para quem não pode ver piscar: um quinto da força, subindo e descendo devagar.
func _clarao_manso() -> void:
	if _flash_olho == null or not is_instance_valid(_flash_olho):
		_flash_olho = _flash.duplicate() as SpotLight3D
		_flash_olho.layers = 1
		_flash_olho.shadow_enabled = false
		_flash.get_parent().add_child(_flash_olho)
	_flash_olho.light_energy = 0.0
	_flash_olho.visible = true
	var tw := _flash_olho.create_tween()
	tw.tween_property(_flash_olho, "light_energy", _flash.light_energy * 0.2, 0.22).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_flash_olho, "light_energy", 0.0, 0.40).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(_flash_olho.hide)


## Autorretrato: a câmera virada para ela. A foto sai de outra câmera do mundo, não do olho.
func retrato(cam: Camera3D, legenda := "") -> void:
	ocupada = true
	main.save.d["poses"] = 0
	mostrar_poses(0)
	main.tocar("foto_obturador", -5.0)
	var l := SpotLight3D.new()
	l.spot_range = 6.0
	l.spot_angle = 50.0
	l.light_energy = 0.22
	l.light_color = Color(1.0, 0.97, 0.9)
	cam.add_child(l)
	_cam.global_transform = cam.global_transform
	_cam.fov = cam.fov * 0.92
	_cam.far = 1500.0
	if DisplayServer.get_name() == "headless":
		ultima = Image.create(8, 6, false, Image.FORMAT_RGB8)
		await get_tree().process_frame
	else:
		await _bater_chapa()
	await get_tree().create_timer(0.07, true, false, true).timeout
	l.queue_free()
	_guardar("foto_campo")
	_revelar(legenda)
	ocupada = false


func _guardar(id: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://fita02_fotos"))
	var arq := "user://fita02_fotos/%s.jpg" % id
	ultima.save_jpg(arq, 0.92)
	main.save.d["album"][id] = arq
	main.marcou.emit(id)


## Alvo na foto: perto, enquadrado e sem parede na frente.
func _enquadra(a: Dictionary) -> bool:
	var o := _cam.global_position
	var v: Vector3 = a["pos"] - o
	if v.length() > float(a["ate"]) or (-_cam.global_basis.z).angle_to(v) > deg_to_rad(float(a.get("folga", 17.0)) * _cam.fov / 52.0):
		return false
	var esp: PhysicsDirectSpaceState3D = main.player.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(o, o + v * 0.97, 1)
	return esp.intersect_ray(q).is_empty()


func _revelar(legenda: String) -> void:
	_img.texture = ImageTexture.create_from_image(ultima)
	_cap.text = legenda
	_papel.reset_size()
	var tela := get_viewport().get_visible_rect().size
	_papel.pivot_offset = _papel.size * 0.5
	var fim := Vector2(tela.x - _papel.size.x - 90.0, tela.y - _papel.size.y - 190.0)
	_papel.position = fim + Vector2(0, 260)
	_papel.rotation = randf_range(-0.06, -0.02)
	_papel.modulate.a = 0.0
	_papel.visible = true
	if _tw != null:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_property(_papel, "position", fim, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tw.parallel().tween_property(_papel, "modulate:a", 1.0, 0.12)
	_tw.tween_interval(VER)
	_tw.tween_property(_papel, "modulate:a", 0.0, 0.35)
	_tw.tween_callback(func() -> void: _papel.visible = false)
