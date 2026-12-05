class_name RoomBuilder
extends Node3D
## Interior de sala: um cômodo fechado, seguro, com terminal de registro.
##
## Cada sala é uma cena separada do labirinto. Ao sair, o Main libera esta
## árvore e reconstrói o Maze — é o teleporte pedido para economizar render.

signal answered(question_id: String, answer: String)
signal exit_requested
signal escaped
signal notice(text: String)

const W := 15.0
const D := 11.0
const H := 3.15

var room_id := 0
var title := "Sala"
var door_id := ""
var player_spawn := Vector3(0, 0.05, 3.6)
var player_yaw := 0.0

var _question: Dictionary = {}
var _ui: CanvasLayer
var _form: VBoxContainer
var _feedback: Label
var _reward: Label
var _fields: Array[LineEdit] = []
var _open := false
var _solved := false
var _kind := "arquivo"
var _safe_open := false
var _exit_locked := false
var _exit_key := ""
var _safe_pivot: Node3D
var _safe_pivot2: Node3D
var _safe_key: Node3D
var _safe_doc: Node3D

var _wall_mat: StandardMaterial3D
var _floor_mat: StandardMaterial3D
var _ceil_mat: StandardMaterial3D
var _wood_mat: StandardMaterial3D
var _metal_mat: StandardMaterial3D
var _paper_mat: StandardMaterial3D
var _door_mat: StandardMaterial3D
var _accent := Color(0.72, 0.68, 0.52)


func build() -> void:
	_kind = _kind_for_title(title)
	if _kind == "saida":
		_exit_locked = true
		_exit_key = "chave_saida"
		player_spawn = Vector3(0, 0.05, -3.7)
		player_yaw = PI
	_pick_question()
	_build_materials()
	_build_shell()
	_build_lights()
	_build_props()
	_build_exit()
	if _kind != "saida":
		_build_terminal()
		_build_ui()


func _kind_for_title(t: String) -> String:
	match t:
		"Escritório":
			return "escritorio"
		"Sala dos Arquivos":
			return "arquivos"
		"Saída":
			return "saida"
		"Arquivo Morto":
			return "arquivo"
		"Enfermaria":
			return "enfermaria"
		"Livraria":
			return "livraria"
		"Capela":
			return "capela"
		"Caldeira":
			return "caldeira"
		"Quarto de Carlito":
			return "quarto"
		"Manutenção":
			return "manutencao"
		_:
			return "deposito"


func _pick_question() -> void:
	var path := "res://data/questions.json"
	if ResourceLoader.exists(path):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if typeof(data) == TYPE_ARRAY:
			for qv: Variant in data:
				if typeof(qv) != TYPE_DICTIONARY:
					continue
				var qd: Dictionary = qv
				if int(qd.get("room", -1)) == room_id:
					_question = qd
					break
	if _question.is_empty():
		_question = {
			"id": "RAM-99%d" % room_id,
			"title": title,
			"brief": "O registro desta sala não foi encontrado no arquivo.",
			"fields": [{"label": "CÓDIGO", "answers": ["0000"]}],
			"reward": "Nada. A sala estava vazia.",
		}


func _build_materials() -> void:
	var wall_tex := "res://assets/textures/wall_concrete.png"
	var floor_tex := "res://assets/textures/floor_concrete.png"
	var ceil_tex := "res://assets/textures/ceiling.png"
	var wall_kind := "wall"
	var floor_kind := "concrete"
	var wall_tint := Color(0.58, 0.60, 0.53)
	var floor_tint := Color(0.52, 0.53, 0.48)
	match _kind:
		"enfermaria":
			wall_tex = "res://assets/textures/wall_tile.png"
			floor_tex = "res://assets/textures/floor_tile.png"
			_accent = Color(0.55, 0.72, 0.60)
			wall_tint = Color(0.70, 0.78, 0.70)
		"livraria":
			wall_tex = "res://assets/textures/wall_wood.png"
			floor_tex = "res://assets/textures/floor_wood.png"
			_accent = Color(0.78, 0.60, 0.34)
			wall_kind = "wood"
			floor_kind = "wood"
			wall_tint = Color(0.68, 0.53, 0.38)
			floor_tint = Color(0.62, 0.48, 0.32)
		"arquivo":
			wall_tex = "res://assets/textures/wall_archive.png"
			floor_tex = "res://assets/textures/floor_tile.png"
			_accent = Color(0.62, 0.72, 0.52)
		"escritorio":
			wall_tex = "res://assets/textures/wall_wallpaper.png"
			floor_tex = "res://assets/textures/floor_wood.png"
			_accent = Color(0.66, 0.78, 0.82)
			floor_kind = "wood"
			wall_tint = Color(0.46, 0.54, 0.58)
			floor_tint = Color(0.44, 0.39, 0.33)
		"arquivos":
			wall_tex = "res://assets/textures/wall_archive.png"
			floor_tex = "res://assets/textures/floor_tile.png"
			_accent = Color(0.52, 0.62, 0.58)
			wall_tint = Color(0.62, 0.70, 0.64)
		"saida":
			wall_tex = "res://assets/textures/wall_concrete.png"
			floor_tex = "res://assets/textures/floor_concrete.png"
			_accent = Color(0.56, 0.68, 0.52)
		"capela":
			wall_tex = "res://assets/textures/wall_plaster.png"
			floor_tex = "res://assets/textures/floor_stone.png"
			_accent = Color(0.82, 0.72, 0.45)
			wall_tint = Color(0.64, 0.60, 0.50)
		"caldeira":
			wall_tex = "res://assets/textures/metal.png"
			floor_tex = "res://assets/textures/metal_floor.png"
			_accent = Color(0.80, 0.46, 0.24)
			wall_kind = "metal"
			floor_kind = "metal"
			wall_tint = Color(0.55, 0.58, 0.52)
			floor_tint = Color(0.48, 0.50, 0.46)
		"quarto":
			wall_tex = "res://assets/textures/wall_wood.png"
			floor_tex = "res://assets/textures/floor_wood.png"
			_accent = Color(0.62, 0.56, 0.44)
			wall_kind = "wood"
			floor_kind = "wood"
			wall_tint = Color(0.58, 0.46, 0.34)
			floor_tint = Color(0.56, 0.43, 0.30)
		"manutencao":
			_accent = Color(0.58, 0.62, 0.54)
		_:
			_accent = Color(0.60, 0.58, 0.50)

	_wall_mat = AssetLibrary.pbr_material(wall_kind, wall_tint, 0.42, 0.94, 0.0, 0.65, true)
	_floor_mat = AssetLibrary.pbr_material(floor_kind, floor_tint, 0.50, 0.98, 0.0, 0.8, true)
	_floor_mat.roughness = 0.93
	_ceil_mat = AssetLibrary.pbr_material("wall", Color(0.30, 0.32, 0.28), 0.58, 0.98, 0.0, 0.55, true)
	_wood_mat = _mat("res://assets/textures/wood_detail.png", 0.82, Color(0.72, 0.56, 0.38))
	_metal_mat = _mat("res://assets/textures/metal_detail.png", 0.46, Color(0.58, 0.61, 0.57))
	_metal_mat.metallic = 0.72
	_door_mat = _mat("res://assets/textures/door_wood.png", 0.78, Color(0.80, 0.70, 0.54))
	_door_mat.normal_enabled = true
	_door_mat.normal_texture = load("res://assets/textures/door_wood_normal.png")
	_door_mat.normal_scale = 0.8
	_paper_mat = _mat("res://assets/textures/paper_detail.png", 1.0, Color(0.88, 0.83, 0.68))


func _mat(path: String, rough: float, tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
	m.albedo_color = tint
	m.roughness = rough
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var normal_path := path.replace(".png", "_normal.png")
	if ResourceLoader.exists(normal_path):
		m.normal_enabled = true
		m.normal_texture = load(normal_path)
		m.normal_scale = 0.65
	return m


func _build_shell() -> void:
	_box(Vector3(W, 0.2, D), Vector3(0, -0.1, 0), _floor_mat, true)
	_box(Vector3(W, 0.2, D), Vector3(0, H + 0.1, 0), _ceil_mat, false)
	# paredes com vão para a porta de saída (z = +D/2)
	_box(Vector3(W, H, 0.3), Vector3(0, H / 2, -D / 2), _wall_mat, true)
	_box(Vector3(0.3, H, D), Vector3(-W / 2, H / 2, 0), _wall_mat, true)
	_box(Vector3(0.3, H, D), Vector3(W / 2, H / 2, 0), _wall_mat, true)
	var gap := 2.2
	var side := (W - gap) / 2.0
	_box(Vector3(side, H, 0.3), Vector3(-(gap / 2.0 + side / 2.0), H / 2, D / 2), _wall_mat, true)
	_box(Vector3(side, H, 0.3), Vector3(gap / 2.0 + side / 2.0, H / 2, D / 2), _wall_mat, true)
	_box(Vector3(gap, H - 2.6, 0.3), Vector3(0, H - (H - 2.6) / 2.0, D / 2), _wall_mat, true)
	# rodapé
	_box(Vector3(W, 0.18, 0.06), Vector3(0, 0.09, -D / 2 + 0.18), _metal_mat, false)


func _box(size: Vector3, pos: Vector3, mat: Material, collide: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	if collide:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		body.add_child(cs)
		body.position = pos
		add_child(body)
	return mi


func _build_lights() -> void:
	var office := _kind == "escritorio"
	var positions: Array[Vector3] = [Vector3(-3.6, H - 0.25, -2.0), Vector3(3.6, H - 0.25, 0.8), Vector3(0, H - 0.25, 3.0)]
	if office:
		positions = [Vector3(-4.2, H - 0.25, -2.6), Vector3(4.2, H - 0.25, -2.6), Vector3(-4.2, H - 0.25, 1.8), Vector3(4.2, H - 0.25, 1.8)]
	for i in positions.size():
		var l := OmniLight3D.new()
		l.position = positions[i]
		l.light_color = _accent
		l.light_energy = 2.85 if office else (2.1 if i < 2 else 1.6)
		l.omni_range = 7.6 if office else 7.6
		l.omni_attenuation = 1.45 if office else 1.35
		l.shadow_enabled = i == 0
		l.set_meta("base_energy", l.light_energy)
		l.set_meta("flicker", i == 1)
		add_child(l)
		var fixture := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.15, 0.045, 0.32) if office else Vector3(1.3, 0.07, 0.28)
		fixture.mesh = bm
		var fm := StandardMaterial3D.new()
		fm.albedo_color = _accent.lightened(0.25)
		fm.emission_enabled = true
		fm.emission = _accent
		fm.emission_energy_multiplier = 0.65 if office else 0.85
		fixture.material_override = fm
		fixture.position = positions[i] + Vector3(0, 0.08, 0)
		add_child(fixture)

	# preenchimento suave para o escritório não virar silhueta preta
	var fill := OmniLight3D.new()
	fill.position = Vector3(0, 2.25, 0)
	fill.light_color = _accent.lightened(0.18)
	fill.light_energy = 4.4 if office else 4.5
	fill.omni_range = 19.0 if office else 18.0
	fill.omni_attenuation = 1.15 if office else 0.9
	fill.shadow_enabled = false
	add_child(fill)

	# luz direcional fraca de preenchimento: o cômodo precisa ser lido
	var soft := DirectionalLight3D.new()
	soft.rotation_degrees = Vector3(-72, -28, 0)
	soft.light_color = _accent.lightened(0.30)
	soft.light_energy = 0.80 if office else 1.1
	soft.shadow_enabled = false
	add_child(soft)
	if _kind == "arquivos":
		fill.light_energy = 6.2
		soft.light_energy = 1.4


func _build_props() -> void:
	match _kind:
		"arquivo":
			_shelf(-5.4, -3.4, 0)
			_shelf(-5.4, -1.4, 0)
			_shelf(5.4, -3.4, PI)
			_desk(2.8, -2.2)
			_cabinet(-2.9, 0.8)
		"escritorio":
			_shelf(-4.3, -4.9, 0)
			_shelf(4.3, -4.9, 0)
			_desk(-2.9, -2.6)
			_desk(2.9, -2.6)
			_cabinet(-6.7, -4.0, 0.0)
			_safe(6.35, -4.65, 0.0)
			_chair(-2.9, -1.15, PI)
			_chair(2.9, -1.15, PI)
			_chair(0.0, -3.80, PI)
			_desk_lamp(-3.55, -2.85)
			_desk_lamp(3.55, -2.85)
			_office_cubicle(-2.9, -3.55)
			_office_cubicle(2.9, -3.55)
			AssetLibrary.place_prop(self, "crt", Vector3(-2.9, 0.88, -2.72), 0.0, 0.50, false, "DeskCRT_L")
			AssetLibrary.place_prop(self, "crt", Vector3(2.9, 0.88, -2.72), 0.0, 0.50, false, "DeskCRT_R")
			_desk_screen(-2.9, -2.55)
			_desk_screen(2.9, -2.55)
			_desk_keyboard(-2.9, -2.25)
			_desk_keyboard(2.9, -2.25)
			_trash_bin(-4.7, -1.2)
			_trash_bin(4.7, -1.2)
			_water_cooler(6.25, 2.4)
			_extinguisher(-6.82, 2.1)
		"arquivos":
			_shelf(-5.5, -3.6, 0)
			_shelf(-5.5, -1.4, 0)
			_shelf(-5.5, 0.8, 0)
			_shelf(5.5, -3.6, PI)
			_shelf(5.5, -1.4, PI)
			_cabinet(-1.9, 0.6)
			_crates(2.8, 1.2)
			_desk(3.2, -2.8)
		"saida":
			_crates(-4.2, -2.0)
			_crates(4.0, -1.4)
			_cabinet(4.7, 1.8)
		"enfermaria":
			_bed(-4.4, -2.0)
			_bed(-4.4, 0.6)
			_bed(4.4, -2.0)
			_cabinet(0.0, -4.7)
			_desk(-2.0, 2.6)
		"livraria":
			_shelf(-5.4, -3.2, 0)
			_shelf(-5.4, -1.0, 0)
			_shelf(5.4, -3.2, PI)
			_shelf(5.4, -1.0, PI)
			_desk(0.0, -1.0)
		"capela":
			_pew(-2.4, -2.0)
			_pew(-2.4, 0.4)
			_pew(2.4, -2.0)
			_pew(2.4, 0.4)
			_altar(0.0, -4.2)
		"caldeira":
			_boiler(-3.6, -3.0)
			_boiler(3.6, -3.0)
			_pipes()
			_desk(0.0, 1.6)
		"quarto":
			_bed(-4.2, -1.4)
			_desk(3.4, -3.0)
			_cabinet(4.6, 1.2)
			_wardrobe(-5.2, 1.6)
		"manutencao":
			_shelf(-5.4, -3.0, 0)
			_crates(-3.0, 0.6)
			_desk(3.6, -1.0)
		_:
			_crates(-4.0, -2.0)
			_crates(4.0, -2.0)
			_crates(-3.6, 1.0)
	# marca de sala no chão
	var mark := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.2, 0.012, 1.2)
	mark.mesh = bm
	var mm := StandardMaterial3D.new()
	mm.albedo_color = Color(0.22, 0.24, 0.20)
	mark.material_override = mm
	mark.position = Vector3(0, 0.01, 1.8)
	mark.visible = false
	add_child(mark)
	_decor()


func _decor() -> void:
	match _kind:
		"escritorio":
			AssetLibrary.place_fit(self, "wall_clock", Vector3(3.9, 2.0, -D / 2 + 0.04), 0.0, 0.36, false, "WallClock")
			AssetLibrary.place_prop(self, "radio", Vector3(3.35, 0.80, -2.4), -0.35, 0.62, false, "Radio")
			AssetLibrary.place_fit(self, "plant", Vector3(-5.35, 0, -3.35), 0.0, 1.15, false, "Plant")
			AssetLibrary.place_prop(self, "box", Vector3(-5.5, 0, -3.9), 0.4, 0.9, false, "Box")
		"arquivo":
			AssetLibrary.place_fit(self, "wall_clock", Vector3(-4.5, 2.1, -D / 2 + 0.04), 0.0, 0.36, false, "WallClock")
			_papers(Vector3(-1.4, 0.02, 0.2))
			AssetLibrary.place_prop(self, "box", Vector3(4.9, 0, 3.2), -0.5, 0.8, false, "Box")
		"arquivos":
			AssetLibrary.place_prop(self, "box", Vector3(-4.0, 0, 2.5), 0.2, 0.8, false, "Box")
			AssetLibrary.place_prop(self, "box", Vector3(-3.4, 0, 3.0), -0.7, 0.55, false, "Box")
			_papers(Vector3(1.2, 0.02, 2.0))
		"enfermaria":
			AssetLibrary.place_fit(self, "wall_clock", Vector3(0.0, 2.1, -D / 2 + 0.04), 0.0, 0.36, false, "WallClock")
			AssetLibrary.place_fit(self, "plant", Vector3(5.7, 0, 3.2), 0.0, 1.0, false, "Plant")
		"livraria":
			AssetLibrary.place_fit(self, "wall_clock", Vector3(0.0, 2.1, -D / 2 + 0.04), 0.0, 0.36, false, "WallClock")
			AssetLibrary.place_prop(self, "books", Vector3(-1.6, 0.02, 2.1), 0.4, 0.85, false, "Books")
		"quarto":
			AssetLibrary.place_fit(self, "wall_clock", Vector3(3.7, 2.1, -D / 2 + 0.04), 0.0, 0.36, false, "WallClock")
			AssetLibrary.place_fit(self, "plant", Vector3(-5.5, 0, 2.8), 0.0, 1.0, false, "Plant")
		"caldeira":
			AssetLibrary.place_fit(self, "security_camera", Vector3(-5.8, 2.7, -3.8), PI * 0.5, 0.28, false, "SecurityCamera")
			AssetLibrary.place_fit(self, "barrel", Vector3(4.7, 0, 2.8), 0.0, 0.95, false, "Barrel")
		"manutencao":
			AssetLibrary.place_fit(self, "barrel", Vector3(3.6, 0, 2.8), 0.0, 0.95, false, "Barrel")
			AssetLibrary.place_prop(self, "box", Vector3(-1.8, 0, 2.6), 0.5, 0.7, false, "Box")
		"saida":
			AssetLibrary.place_fit(self, "plant", Vector3(-5.6, 0, 3.0), 0.0, 1.0, false, "Plant")
		_:
			_papers(Vector3(0.0, 0.02, 1.8))


func _papers(pos: Vector3) -> void:
	for i in 2:
		AssetLibrary.place_prop(self, "notepads", pos + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3)), randf_range(-PI, PI), randf_range(0.55, 0.8), false, "FloorPapers")


func _shelf(x: float, z: float, yaw: float) -> void:
	var key := "bookshelf"
	if _kind == "arquivos" or _kind == "manutencao" or _kind == "caldeira":
		key = "steel_shelves"
	var holder := AssetLibrary.place_fit(self, key, Vector3(x, 0, z), yaw, 2.2, true, "Shelf")
	if holder == null:
		return
	# livros e fichários sobre as prateleiras
	for i in 2:
		var y := 0.48 + i * 0.62
		AssetLibrary.place_prop(holder, "books", Vector3(-0.34 + i * 0.52, y, 0.12), randf_range(-0.2, 0.2), 1.0, false, "ShelfBooks")
		if i == 1:
			AssetLibrary.place_prop(holder, "binder", Vector3(0.32, y + 0.02, 0.05), randf_range(-0.3, 0.3), 1.0, false, "Binder")


func _box_at(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, collide: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	if collide:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		body.add_child(cs)
		body.position = pos
		parent.add_child(body)
	return mi


func _desk(x: float, z: float) -> void:
	var holder := AssetLibrary.place_fit(self, "desk", Vector3(x, 0, z), 0.0, 0.78, true, "OfficeDesk")
	if holder == null:
		return
	AssetLibrary.place_prop(holder, "notepads", Vector3(0.25, 0.80, 0.10), randf_range(-0.2, 0.2), 0.45, false, "DeskPapers")
	AssetLibrary.place_prop(holder, "clipboard", Vector3(-0.48, 0.80, 0.12), randf_range(-0.3, 0.3), 0.42, false, "Clipboard")
	AssetLibrary.place_prop(holder, "stationery", Vector3(0.62, 0.80, -0.12), randf_range(-0.3, 0.3), 0.38, false, "Stationery")
	AssetLibrary.place_prop(holder, "binder", Vector3(-0.55, 0.80, 0.18), 0.15, 0.8, false, "DeskBinder")


func _bed(x: float, z: float) -> void:
	AssetLibrary.place_fit(self, "old_bed", Vector3(x, 0, z), 0.0, 0.92, true, "Bed")


func _cabinet(x: float, z: float, yaw := 0.0) -> void:
	var key := "vintage_cabinet" if _kind != "arquivos" else "cabinet"
	var holder := AssetLibrary.place_fit(self, key, Vector3(x, 0, z), yaw, 1.55, true, "Cabinet")
	if holder != null:
		AssetLibrary.place_prop(holder, "box", Vector3(0.0, 1.57, 0.0), randf_range(-0.2, 0.2), 0.55, false, "CabinetBox")


func _safe(x: float, z: float, yaw: float) -> void:
	var holder := AssetLibrary.place_prop(self, "office_safe", Vector3(x, 0, z), yaw, 1.0, true, "OfficeSafe")
	if holder == null:
		return
	var safe_mat := AssetLibrary.pbr_material("metal", Color(0.54, 0.58, 0.52), 0.8, 0.50, 0.45, 0.8)
	AssetLibrary.apply_material(holder, safe_mat)
	var left := AssetLibrary.find_node(holder, "safe_door_left") as Node3D
	var right := AssetLibrary.find_node(holder, "safe_door_right") as Node3D
	if left != null:
		left.rotation.y = 0.0
		left.set_meta("open_y", -1.22)
	if right != null:
		right.rotation.y = 0.0
		right.set_meta("open_y", 1.22)
	_safe_pivot = left
	_safe_pivot2 = right

	# documento e chave dentro do cofre, visíveis quando abre
	_safe_doc = AssetLibrary.place_prop(holder, "notepads", Vector3(0.0, 0.16, 0.18), 0.3, 0.62, false, "SafeDocument")
	if _safe_doc != null:
		_safe_doc.visible = false
	var key_root := Node3D.new()
	key_root.position = Vector3(0.0, 0.32, 0.30)
	key_root.visible = false
	holder.add_child(key_root)
	_safe_key = key_root
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.66, 0.48, 0.18)
	brass.metallic = 0.85
	brass.roughness = 0.3
	_box_at(key_root, Vector3(0.34, 0.035, 0.035), Vector3(0, 0, 0), brass, false)
	var bow := MeshInstance3D.new()
	var bow_mesh := CylinderMesh.new()
	bow_mesh.top_radius = 0.1
	bow_mesh.bottom_radius = 0.1
	bow_mesh.height = 0.04
	bow_mesh.radial_segments = 14
	bow.mesh = bow_mesh
	bow.material_override = brass
	bow.rotation.x = PI / 2.0
	bow.position = Vector3(-0.18, 0, 0)
	key_root.add_child(bow)
	_box_at(key_root, Vector3(0.05, 0.13, 0.035), Vector3(0.15, -0.05, 0), brass, false)
	_box_at(key_root, Vector3(0.09, 0.05, 0.035), Vector3(0.19, -0.11, 0), brass, false)

	var label_plate := _box_at(holder, Vector3(0.62, 0.18, 0.025), Vector3(0, 0.76, 0.48), _metal_mat, false)
	label_plate.rotation = Vector3.ZERO
	var label := Label3D.new()
	label.text = "COFRE 04"
	label.font = UiFonts.mono()
	label.font_size = 30
	label.pixel_size = 0.0037
	label.modulate = Color(0.96, 0.78, 0.40)
	label.outline_modulate = Color(0, 0, 0, 1)
	label.outline_size = 4
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	label.position = Vector3(0, 0.76, 0.50)
	holder.add_child(label)
	# mostrador e maçaneta, para ler como cofre e não como armário
	var dial := MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = 0.095
	dm.bottom_radius = 0.095
	dm.height = 0.035
	dm.radial_segments = 20
	dial.mesh = dm
	dial.material_override = brass
	dial.rotation.x = PI / 2.0
	dial.position = Vector3(-0.12, 0.56, 0.51)
	holder.add_child(dial)
	var handle := _box_at(holder, Vector3(0.28, 0.035, 0.035), Vector3(0.20, 0.56, 0.53), brass, false)
	handle.rotation.z = 0.18

	var area := Area3D.new()
	area.collision_layer = 4
	area.monitoring = false
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.5, 1.9, 1.0)
	cs.shape = sh
	cs.position = Vector3(0, 0.8, 0.5)
	area.add_child(cs)
	area.set_meta("interaction", {
		"prompt": "ABRIR COFRE",
		"on_use": func() -> void: _open_safe(_safe_pivot, _safe_key),
	})
	holder.add_child(area)

	var light := OmniLight3D.new()
	light.light_color = Color(0.95, 0.72, 0.44)
	light.light_energy = 3.2
	light.omni_range = 5.2
	light.position = Vector3(0.2, 1.9, 0.70)
	holder.add_child(light)
	var fill := OmniLight3D.new()
	fill.light_color = Color(1.0, 0.80, 0.52)
	fill.light_energy = 1.4
	fill.omni_range = 3.2
	fill.position = Vector3(0.0, 1.15, 0.80)
	holder.add_child(fill)


func _open_safe(pivot: Node3D, key_root: Node3D) -> void:
	if _safe_open:
		return
	_safe_open = true
	_play_sfx("safe_open", -8.0)
	key_root.visible = true
	if _safe_doc != null:
		_safe_doc.visible = true
	var tw := create_tween()
	if pivot != null:
		tw.tween_property(pivot, "rotation:y", float(pivot.get_meta("open_y", -1.22)), 0.45)
	if _safe_pivot2 != null:
		tw.parallel().tween_property(_safe_pivot2, "rotation:y", float(_safe_pivot2.get_meta("open_y", 1.22)), 0.45)
	if Game.add_item("chave_arquivo"):
		notice.emit("CHAVE DO ARQUIVO obtida. Ela abre a Sala dos Arquivos.")
	else:
		notice.emit("O cofre está aberto. A chave do Arquivo já está com você.")


func _chair(x: float, z: float, yaw: float) -> void:
	var key := "armchair" if _kind == "escritorio" else "wooden_chair"
	AssetLibrary.place_fit(self, key, Vector3(x, 0, z), yaw, 0.95, true, "Chair")


func _desk_lamp(x: float, z: float) -> void:
	var holder := AssetLibrary.place_fit(self, "desk_lamp", Vector3(x, 0.78, z), 0.0, 0.55, false, "DeskLamp")
	if holder == null:
		return
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.78, 0.48)
	light.light_energy = 1.8
	light.omni_range = 4.2
	light.omni_attenuation = 1.4
	light.position = Vector3(0, 0.55, 0.18)
	holder.add_child(light)


func _rug(x: float, z: float) -> void:
	var root := Node3D.new()
	root.position = Vector3(x, 0, z)
	add_child(root)
	var m := _mat("res://assets/textures/fabric_detail.png", 1.0, Color(0.30, 0.26, 0.20))
	_box_at(root, Vector3(3.4, 0.016, 2.3), Vector3(0, 0.015, 0), m, false)
	var border := _mat("res://assets/textures/paper_detail.png", 1.0, Color(0.48, 0.38, 0.24))
	for sx: float in [-1.0, 1.0]:
		_box_at(root, Vector3(0.06, 0.018, 2.3), Vector3(sx * 1.66, 0.018, 0), border, false)
	for sz: float in [-1.0, 1.0]:
		_box_at(root, Vector3(3.4, 0.018, 0.06), Vector3(0, 0.018, sz * 1.12), border, false)


func _pew(x: float, z: float) -> void:
	var root := Node3D.new()
	root.position = Vector3(x, 0, z)
	add_child(root)
	_box_at(root, Vector3(2.2, 0.12, 0.55), Vector3(0, 0.5, 0), _wood_mat, true)
	_box_at(root, Vector3(2.2, 0.7, 0.08), Vector3(0, 0.85, -0.24), _wood_mat, true)


func _altar(x: float, z: float) -> void:
	var root := Node3D.new()
	root.position = Vector3(x, 0, z)
	add_child(root)
	_box_at(root, Vector3(2.6, 1.0, 0.9), Vector3(0, 0.5, 0), _wood_mat, true)
	_box_at(root, Vector3(2.8, 0.06, 1.0), Vector3(0, 1.03, 0), _paper_mat, false)
	for i in 3:
		_candle(root, Vector3(-0.8 + i * 0.8, 1.1, 0.0))


func _candle(parent: Node3D, pos: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.05
	cyl.bottom_radius = 0.06
	cyl.height = 0.28
	mi.mesh = cyl
	mi.material_override = _paper_mat
	mi.position = pos
	parent.add_child(mi)
	var flame := MeshInstance3D.new()
	var fm := SphereMesh.new()
	fm.radius = 0.035
	fm.height = 0.09
	flame.mesh = fm
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(1.0, 0.7, 0.3)
	fmat.emission_enabled = true
	fmat.emission = Color(1.0, 0.55, 0.18)
	fmat.emission_energy_multiplier = 2.2
	flame.material_override = fmat
	flame.position = pos + Vector3(0, 0.18, 0)
	parent.add_child(flame)
	var l := OmniLight3D.new()
	l.position = pos + Vector3(0, 0.3, 0)
	l.light_color = Color(1.0, 0.62, 0.28)
	l.light_energy = 0.7
	l.omni_range = 2.6
	parent.add_child(l)


func _boiler(x: float, z: float) -> void:
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.0
	cyl.bottom_radius = 1.0
	cyl.height = 3.0
	cyl.radial_segments = 14
	mi.mesh = cyl
	mi.material_override = _metal_mat
	mi.position = Vector3(x, 1.5, z)
	add_child(mi)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = 1.0
	sh.height = 3.0
	cs.shape = sh
	body.add_child(cs)
	body.position = Vector3(x, 1.5, z)
	add_child(body)


func _pipes() -> void:
	for i in 3:
		var mi := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.1
		cyl.bottom_radius = 0.1
		cyl.height = D
		cyl.radial_segments = 8
		mi.mesh = cyl
		mi.material_override = _metal_mat
		mi.rotation.x = PI / 2.0
		mi.position = Vector3(-6.6 + i * 0.35, 2.55 - i * 0.12, 0)
		add_child(mi)


func _wardrobe(x: float, z: float) -> void:
	AssetLibrary.place_fit(self, "vintage_cabinet", Vector3(x, 0, z), 0.0, 2.2, true, "Wardrobe")


func _crates(x: float, z: float) -> void:
	for i in 3:
		var s := 0.7 + i * 0.15
		var key := "wooden_crate" if i % 2 == 0 else "box"
		AssetLibrary.place_fit(self, key, Vector3(x + i * 0.5, 0, z + i * 0.3), i * 0.4, s, true, "Crate")


func _office_partition(x: float, z: float, width: float, yaw: float) -> void:
	var root := Node3D.new()
	root.position = Vector3(x, 0, z)
	root.rotation.y = yaw
	add_child(root)
	var fabric := _mat("res://assets/textures/fabric_detail.png", 0.96, Color(0.42, 0.48, 0.50))
	_box_at(root, Vector3(width, 1.32, 0.07), Vector3(0, 0.76, 0), fabric, true)
	_box_at(root, Vector3(width + 0.06, 0.045, 0.10), Vector3(0, 1.44, 0), _metal_mat, false)
	_box_at(root, Vector3(width + 0.06, 0.045, 0.10), Vector3(0, 0.10, 0), _metal_mat, false)
	for sx: float in [-1.0, 1.0]:
		_box_at(root, Vector3(0.045, 1.40, 0.10), Vector3(sx * (width * 0.5 - 0.02), 0.76, 0), _metal_mat, false)


func _office_cubicle(x: float, z: float) -> void:
	_office_partition(x, z, 2.4, 0.0)
	_office_partition(x - 1.25, z + 0.52, 1.05, PI * 0.5)
	_office_partition(x + 1.25, z + 0.52, 1.05, PI * 0.5)


func _trash_bin(x: float, z: float) -> void:
	var bin := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.20
	cyl.bottom_radius = 0.17
	cyl.height = 0.56
	cyl.radial_segments = 16
	bin.mesh = cyl
	var m := _mat("res://assets/textures/metal_detail.png", 0.75, Color(0.17, 0.19, 0.17))
	m.metallic = 0.25
	bin.material_override = m
	bin.position = Vector3(x, 0.28, z)
	add_child(bin)


func _water_cooler(x: float, z: float) -> void:
	var root := Node3D.new()
	root.position = Vector3(x, 0, z)
	add_child(root)
	var body := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.25
	bm.bottom_radius = 0.27
	bm.height = 1.0
	bm.radial_segments = 16
	body.mesh = bm
	body.material_override = _metal_mat
	body.position = Vector3(0, 0.52, 0)
	root.add_child(body)
	var bottle := MeshInstance3D.new()
	var bm2 := CylinderMesh.new()
	bm2.top_radius = 0.16
	bm2.bottom_radius = 0.21
	bm2.height = 0.52
	bm2.radial_segments = 16
	bottle.mesh = bm2
	var blue := StandardMaterial3D.new()
	blue.albedo_color = Color(0.22, 0.42, 0.58, 0.72)
	blue.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blue.roughness = 0.26
	bottle.material_override = blue
	bottle.position = Vector3(0, 1.28, 0)
	root.add_child(bottle)
	var tap := _box_at(root, Vector3(0.08, 0.05, 0.22), Vector3(0.0, 0.86, 0.30), _metal_mat, false)
	tap.rotation.x = -0.35


func _extinguisher(x: float, z: float) -> void:
	var root := Node3D.new()
	root.position = Vector3(x, 0.55, z)
	add_child(root)
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.55, 0.055, 0.045)
	red.roughness = 0.34
	var tank := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.085
	tm.bottom_radius = 0.085
	tm.height = 0.52
	tm.radial_segments = 14
	tank.mesh = tm
	tank.material_override = red
	root.add_child(tank)
	var neck := MeshInstance3D.new()
	var nm := CylinderMesh.new()
	nm.top_radius = 0.035
	nm.bottom_radius = 0.045
	nm.height = 0.10
	nm.radial_segments = 10
	neck.mesh = nm
	neck.material_override = _metal_mat
	neck.position = Vector3(0, 0.29, 0)
	root.add_child(neck)
	_box_at(root, Vector3(0.30, 0.035, 0.035), Vector3(0.02, 0.34, 0.04), _metal_mat, false)


func _desk_keyboard(x: float, z: float) -> void:
	var root := Node3D.new()
	root.position = Vector3(x, 0, z)
	add_child(root)
	var dark := _mat("res://assets/textures/metal_detail.png", 0.7, Color(0.12, 0.13, 0.12))
	_box_at(root, Vector3(0.54, 0.035, 0.17), Vector3(0, 0.835, 0), dark, false)
	for row: int in 3:
		for col: int in 8:
			_box_at(root, Vector3(0.045, 0.012, 0.028), Vector3(-0.23 + col * 0.065, 0.858, -0.04 + row * 0.04), _paper_mat, false)
	var mouse := MeshInstance3D.new()
	var mm := CapsuleMesh.new()
	mm.radius = 0.032
	mm.height = 0.075
	mm.radial_segments = 8
	mm.rings = 3
	mouse.mesh = mm
	mouse.material_override = dark
	mouse.rotation_degrees = Vector3(0, 0, 90)
	mouse.position = Vector3(0.34, 0.84, 0.0)
	root.add_child(mouse)
	var mug := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.038
	cm.bottom_radius = 0.034
	cm.height = 0.095
	cm.radial_segments = 12
	mug.mesh = cm
	mug.material_override = _paper_mat
	mug.position = Vector3(-0.36, 0.88, 0.02)
	root.add_child(mug)


func _desk_screen(x: float, z: float) -> void:
	var root := Node3D.new()
	root.position = Vector3(x, 0, z)
	add_child(root)
	_box_at(root, Vector3(0.46, 0.34, 0.035), Vector3(0, 1.12, -0.01), _metal_mat, false)
	var screen := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.38, 0.25)
	screen.mesh = qm
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.12, 0.52, 0.30)
	sm.emission_enabled = true
	sm.emission = Color(0.28, 1.0, 0.52)
	sm.emission_energy_multiplier = 0.9
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	screen.material_override = sm
	screen.position = Vector3(0, 1.12, 0.012)
	root.add_child(screen)
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.30, 0.92, 0.52)
	glow.light_energy = 0.34
	glow.omni_range = 1.55
	glow.omni_attenuation = 1.6
	glow.position = Vector3(0, 1.02, 0.24)
	glow.shadow_enabled = false
	root.add_child(glow)
	for i: int in 3:
		var line := MeshInstance3D.new()
		var lm := BoxMesh.new()
		lm.size = Vector3(0.22 - i * 0.035, 0.012, 0.002)
		line.mesh = lm
		var lmat := StandardMaterial3D.new()
		lmat.albedo_color = Color(0.62, 0.95, 0.68)
		lmat.emission_enabled = true
		lmat.emission = Color(0.36, 0.92, 0.50)
		lmat.emission_energy_multiplier = 1.4
		lmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		line.material_override = lmat
		line.position = Vector3(-0.06, 1.16 - i * 0.045, 0.016)
		root.add_child(line)


func _build_exit() -> void:
	var root := Node3D.new()
	root.position = Vector3(0, 0, D / 2 - 0.12)
	add_child(root)
	# porta de emergência CC BY do Vinish (folhas duplas e barra antipânico)
	var fire := AssetLibrary.place_raw(root, "fire_exit", Vector3(0, 0, 0.02), 0.0, 1.0, "FireExit")
	if fire == null:
		for sx: float in [-1.0, 1.0]:
			_box_at(root, Vector3(0.14, 2.7, 0.24), Vector3(sx * 1.25, 1.35, 0), _metal_mat, false)
	# placa de saída iluminada, acima da porta
	var sign_mat := StandardMaterial3D.new()
	sign_mat.albedo_color = Color(0.08, 0.22, 0.12)
	sign_mat.emission_enabled = true
	sign_mat.emission = Color(0.28, 0.92, 0.42)
	sign_mat.emission_energy_multiplier = 2.0
	var sign := MeshInstance3D.new()
	var sg := BoxMesh.new()
	sg.size = Vector3(2.05, 0.34, 0.07)
	sign.mesh = sg
	sign.material_override = sign_mat
	sign.position = Vector3(0, 2.98, 0.16)
	root.add_child(sign)
	var sign_label := Label3D.new()
	sign_label.text = "SAÍDA"
	sign_label.font = UiFonts.mono()
	sign_label.font_size = 48
	sign_label.pixel_size = 0.004
	sign_label.modulate = Color(0.76, 1.0, 0.72)
	sign_label.outline_size = 4
	sign_label.outline_modulate = Color(0.01, 0.08, 0.03, 1.0)
	sign_label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	sign_label.rotation.y = PI
	sign_label.position = Vector3(0, 2.98, 0.205)
	root.add_child(sign_label)
	var sign_light := OmniLight3D.new()
	sign_light.light_color = Color(0.32, 1.0, 0.46)
	sign_light.light_energy = 0.8
	sign_light.omni_range = 3.0
	sign_light.position = Vector3(0, 2.8, 0.5)
	root.add_child(sign_light)
	var area := Area3D.new()
	area.collision_layer = 4
	area.monitoring = false
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(2.6, 2.8, 0.9)
	cs.shape = sh
	cs.position = Vector3(0, 1.4, 0)
	area.add_child(cs)
	area.set_meta("interaction", {
		"prompt": "SAÍDA — TRANCADA" if _exit_locked else "VOLTAR AO CORREDOR",
		"on_use": func() -> void:
			_play_sfx("door_creak", -10.0)
			if _exit_locked and not Game.has_item(_exit_key):
				notice.emit("A SAÍDA ESTÁ TRANCADA. A chave de latão está na Sala dos Arquivos.")
				return
			if _kind == "saida":
				escaped.emit()
			else:
				exit_requested.emit(),
	})
	root.add_child(area)


func _build_terminal() -> void:
	var root := Node3D.new()
	root.position = Vector3(0, 0, -D / 2 + 1.0)
	add_child(root)
	# mesa e monitor de tubo CC0 do Poly Haven
	var desk := AssetLibrary.place_fit(root, "desk", Vector3(0, 0, 0), 0.0, 0.88, true, "TerminalDesk")
	var crt := AssetLibrary.place_fit(root, "crt", Vector3(0, 0.89, 0.0), 0.0, 0.68, false, "TerminalCRT")
	if desk == null:
		_box_at(root, Vector3(2.1, 0.08, 0.95), Vector3(0, 0.88, 0), _wood_mat, true)
		for sx: float in [-0.92, 0.92]:
			_box_at(root, Vector3(0.09, 0.84, 0.84), Vector3(sx, 0.44, 0), _metal_mat, true)
	if crt == null:
		_box_at(root, Vector3(1.34, 0.82, 0.32), Vector3(0, 1.36, -0.02), _metal_mat, true)
		_box_at(root, Vector3(0.28, 0.12, 0.22), Vector3(0, 1.00, -0.02), _metal_mat, false)
	# teclado sobre a mesa
	_box_at(root, Vector3(0.82, 0.035, 0.28), Vector3(0, 0.90, 0.36), _paper_mat, false)
	var screen := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.58, 0.42, 0.02)
	screen.mesh = bm
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.03, 0.06, 0.04)
	sm.emission_enabled = true
	sm.emission = Color(0.26, 0.52, 0.28)
	sm.emission_energy_multiplier = 0.42
	screen.material_override = sm
	screen.position = Vector3(0, 1.02, 0.31)
	root.add_child(screen)
	var label := Label3D.new()
	label.text = "REGISTRO\n%s" % str(_question.get("id", "RAM"))
	label.font = UiFonts.mono()
	label.font_size = 22
	label.pixel_size = 0.0028
	label.modulate = Color(0.60, 0.92, 0.58)
	label.position = Vector3(0, 1.02, 0.325)
	root.add_child(label)
	var area := Area3D.new()
	area.collision_layer = 4
	area.monitoring = false
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(2.0, 1.8, 1.2)
	cs.shape = sh
	cs.position = Vector3(0, 0.9, 0)
	area.add_child(cs)
	area.set_meta("interaction", {
		"prompt": "CONSULTAR REGISTRO",
		"on_use": _open_terminal,
	})
	root.add_child(area)


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 80
	_ui.visible = false
	add_child(_ui)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.72)
	_ui.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.custom_minimum_size = Vector2(660, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.015, 0.020, 0.016, 0.97)
	style.border_color = Color(0.30, 0.42, 0.30)
	style.set_border_width_all(1)
	style.border_width_top = 2
	style.set_content_margin_all(24)
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	_ui.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 9)
	panel.add_child(v)

	var header := HBoxContainer.new()
	v.add_child(header)
	var term_icon := TextureRect.new()
	term_icon.texture = load("res://assets/ui/icons/files.png")
	term_icon.custom_minimum_size = Vector2(16, 16)
	term_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	term_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	term_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	term_icon.modulate = Color(0.56, 0.72, 0.52)
	header.add_child(term_icon)
	var tag := Label.new()
	tag.text = "ARQUIVO // TERMINAL 04"
	tag.add_theme_font_override("font", UiFonts.mono())
	tag.add_theme_font_size_override("font_size", 11)
	tag.add_theme_color_override("font_color", Color(0.56, 0.72, 0.52))
	header.add_child(tag)
	var hsp := Control.new()
	hsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(hsp)
	var online := Label.new()
	online.text = "[ ON-LINE ]"
	online.add_theme_font_override("font", UiFonts.mono())
	online.add_theme_font_size_override("font_size", 11)
	online.add_theme_color_override("font_color", Color(0.44, 0.62, 0.42))
	header.add_child(online)

	var boot := Label.new()
	boot.text = "> ABRINDO REGISTRO... OK"
	boot.add_theme_font_override("font", UiFonts.mono())
	boot.add_theme_font_size_override("font_size", 10)
	boot.add_theme_color_override("font_color", Color(0.34, 0.46, 0.32))
	v.add_child(boot)

	var rule_top := ColorRect.new()
	rule_top.custom_minimum_size.y = 1
	rule_top.color = Color(0.24, 0.34, 0.24)
	v.add_child(rule_top)

	var qtitle := Label.new()
	qtitle.text = str(_question.get("title", title))
	qtitle.add_theme_font_override("font", UiFonts.mono())
	qtitle.add_theme_font_size_override("font_size", 21)
	qtitle.add_theme_color_override("font_color", Color(0.92, 0.88, 0.75))
	v.add_child(qtitle)

	var brief := Label.new()
	brief.text = str(_question.get("brief", ""))
	brief.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	brief.custom_minimum_size.x = 600
	brief.add_theme_font_override("font", UiFonts.mono())
	brief.add_theme_font_size_override("font_size", 13)
	brief.add_theme_color_override("font_color", Color(0.64, 0.66, 0.56))
	v.add_child(brief)

	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = Color(0.20, 0.28, 0.20)
	v.add_child(rule)

	_form = VBoxContainer.new()
	_form.add_theme_constant_override("separation", 8)
	v.add_child(_form)
	_fields.clear()
	var fields: Array = _question.get("fields", [])
	for f: Variant in fields:
		var fd: Dictionary = f
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 10)
		var lab := Label.new()
		lab.text = str(fd.get("label", "RESPOSTA")).to_upper()
		lab.custom_minimum_size.x = 105
		lab.add_theme_font_override("font", UiFonts.mono())
		lab.add_theme_font_size_override("font_size", 11)
		lab.add_theme_color_override("font_color", Color(0.58, 0.64, 0.52))
		line.add_child(lab)
		var edit := LineEdit.new()
		edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		edit.placeholder_text = "…"
		edit.add_theme_font_override("font", UiFonts.mono())
		edit.add_theme_font_size_override("font_size", 15)
		edit.add_theme_color_override("font_color", Color(0.86, 0.86, 0.72))
		edit.add_theme_color_override("caret_color", Color(0.56, 0.82, 0.52))
		edit.add_theme_color_override("selection_color", Color(0.30, 0.48, 0.30, 0.55))
		edit.add_theme_stylebox_override("normal", _underline(Color(0.26, 0.38, 0.26)))
		edit.add_theme_stylebox_override("focus", _underline(Color(0.56, 0.82, 0.52)))
		line.add_child(edit)
		_fields.append(edit)
		_form.add_child(line)

	_feedback = Label.new()
	_feedback.text = ""
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback.custom_minimum_size.x = 600
	_feedback.add_theme_font_override("font", UiFonts.mono())
	_feedback.add_theme_font_size_override("font_size", 11)
	_feedback.add_theme_color_override("font_color", Color(0.82, 0.36, 0.26))
	_feedback.visible = false
	v.add_child(_feedback)

	_reward = Label.new()
	_reward.text = ""
	_reward.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reward.custom_minimum_size.x = 600
	_reward.add_theme_font_override("font", UiFonts.serif())
	_reward.add_theme_font_size_override("font_size", 15)
	_reward.add_theme_color_override("font_color", Color(0.82, 0.78, 0.60))
	_reward.visible = false
	v.add_child(_reward)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 18)
	v.add_child(buttons)
	var send := _text_button("ENVIAR", _submit)
	buttons.add_child(send)
	var close := _text_button("FECHAR", _close_terminal)
	buttons.add_child(close)

	var footer := Label.new()
	footer.text = "ENTER ENVIA  ·  ESC FECHA  ·  CAMPO 01/%02d" % maxi(1, fields.size())
	footer.add_theme_font_override("font", UiFonts.mono())
	footer.add_theme_font_size_override("font_size", 9)
	footer.add_theme_color_override("font_color", Color(0.30, 0.38, 0.28))
	v.add_child(footer)


func _underline(col: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.01, 0.014, 0.01, 0.55)
	s.border_color = col
	s.border_width_bottom = 1
	s.set_content_margin_all(6)
	s.content_margin_left = 8
	s.content_margin_right = 8
	return s


func _text_button(label: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = "[ %s ]" % label
	b.flat = true
	b.custom_minimum_size = Vector2(130, 30)
	b.add_theme_font_override("font", UiFonts.mono())
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", Color(0.58, 0.74, 0.54))
	b.add_theme_color_override("font_hover_color", Color(0.94, 0.90, 0.72))
	b.add_theme_color_override("font_pressed_color", Color(0.82, 0.28, 0.22))
	b.add_theme_color_override("font_focus_color", Color(0.94, 0.90, 0.72))
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", _underline(Color(0.42, 0.60, 0.40)))
	b.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("focus", _underline(Color(0.42, 0.60, 0.40)))
	b.pressed.connect(cb)
	return b


func _unhandled_input(event: InputEvent) -> void:
	if _open and event.is_action_pressed("pause"):
		_close_terminal()
		get_viewport().set_input_as_handled()


func _open_terminal() -> void:
	if _open:
		return
	_play_sfx("switch", -9.0)
	_open = true
	_ui.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not _fields.is_empty():
		_fields[0].grab_focus()


func _close_terminal() -> void:
	_open = false
	_ui.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _submit() -> void:
	if _solved:
		_close_terminal()
		return
	var fields: Array = _question.get("fields", [])
	if _fields.size() != fields.size():
		return
	for i in _fields.size():
		var fd: Dictionary = fields[i]
		var given := _norm(_fields[i].text)
		var accepted: Array = fd.get("answers", [])
		var ok := false
		for a: Variant in accepted:
			if _norm(str(a)) == given and given != "":
				ok = true
				break
		if not ok:
			_feedback.text = "ERRO 0x04 // REGISTRO REJEITADO — CAMPO %s" % str(fd.get("label", "")).to_upper()
			_feedback.visible = true
			_shake()
			return
	_solved = true
	_feedback.text = "OK // REGISTRO GRAVADO"
	_feedback.visible = true
	_reward.text = str(_question.get("reward", "O arquivo registrou sua resposta."))
	_reward.visible = true
	var parts: Array[String] = []
	for e: LineEdit in _fields:
		parts.append(e.text.strip_edges())
	var joined := " · ".join(parts)
	answered.emit(str(_question.get("id", "RAM")), joined)
	Game.add_item("registro:%s" % str(_question.get("id", "RAM")))
	if _kind == "arquivos" and Game.add_item("chave_saida"):
		notice.emit("CHAVE DA SAÍDA obtida. A placa verde está no fim do corredor.")


func _shake() -> void:
	var tw := create_tween()
	for i in 4:
		tw.tween_property(_ui.get_child(1), "position:x", 4 if i % 2 == 0 else -4, 0.03)
	tw.tween_property(_ui.get_child(1), "position:x", 0, 0.03)


func _norm(s: String) -> String:
	var t := s.strip_edges().to_lower()
	for pair: Array in [["á", "a"], ["à", "a"], ["â", "a"], ["ã", "a"], ["é", "e"], ["ê", "e"], ["í", "i"], ["ó", "o"], ["ô", "o"], ["õ", "o"], ["ú", "u"], ["ç", "c"]]:
		t = t.replace(pair[0], pair[1])
	return t


func show_reward(question_id: String) -> void:
	if _reward != null:
		_reward.text = "Registro %s anexado ao seu arquivo." % question_id


func _play_sfx(name: String, db := -8.0) -> void:
	var path := "res://assets/audio/%s.ogg" % name
	if not ResourceLoader.exists(path):
		path = "res://assets/audio/%s.wav" % name
	if not ResourceLoader.exists(path):
		return
	var p := AudioStreamPlayer.new()
	p.bus = &"SFX"
	p.stream = load(path)
	p.volume_db = db
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func _process(_delta: float) -> void:
	if _open and Input.is_action_just_pressed("ui_cancel"):
		_close_terminal()
	for child: Node in get_children():
		if child is OmniLight3D and child.has_meta("flicker") and bool(child.get_meta("flicker")):
			var base := float(child.get_meta("base_energy", 1.0))
			var t := Time.get_ticks_msec() / 1000.0
			(child as OmniLight3D).light_energy = base * (0.75 + 0.25 * sin(t * 9.0) * sin(t * 2.3))
