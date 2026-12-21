extends Node3D
## Armário de aço do Escritório do Dr. Linus (pedido a15_armario).
##
## Substitui a cristaleira (`vintage_cabinet`, Poly Haven) que estava no canto
## do Escritório: aqui é um armário alto de aço de escritório institucional,
## com duas portas de dobradiça que ABREM ao ser destrancado (0 → −70°/+70°,
## tween de 0,75 s). O corpo é oco: as prateleiras e o que está guardado
## (caixas de arquivo, fichários, maços de papel) aparecem com as portas abertas.
##
## Contrato com `world_builder._metal_cabinet` (instancia este nó como
## "OfficeCabinet", na posição do móvel antigo):
##  - ocupa x ±0,58 · z −0,27..+0,31 · y 0..2,02 (frente = +Z, como o resto);
##  - `DoorHingeL` / `DoorHingeR` são os pivôs das portas — a fechadura
##    (socket do `armario_key`) é filha de `DoorHingeR` e gira junto;
##  - a placa "ARMÁRIO" fica no painel fixo acima das portas (não gira);
##  - `open_doors()` é chamado por `main.open_cabinet_unlocked()` através de
##    `world.open_cabinet_doors()`; ao recarregar a sala com a flag
##    `cabinet_open` ligada, o armário já nasce aberto (sem animação, sem som).
##
## Sem `class_name` de propósito: o `world_builder` carrega por `load()` e
## assim o cache global de classes (disputado pelos outros agentes) não muda.

const HALF_W := 0.58
const BODY_H := 2.02
const BACK_Z := -0.26
const FRONT_Z := 0.24
const BASE_H := 0.085
const SIDE_T := 0.028
const PANEL_T := 0.028
const CARCASS_TOP := 1.985
## Face interna das laterais: é o vão que as portas fecham (±0,552).
const INNER_HALF := 0.552
const DOOR_W := 0.546
const DOOR_T := 0.022
const DOOR_Y0 := 0.14
const DOOR_Y1 := 1.72
const DOOR_ZC := 0.251
const SHELVES := [0.60, 1.08, 1.55]
## Abertura das portas: 70° em radianos. As duas folhas ficam abertas em V para
## a frente; a 102° ficavam quase de perfil e, vistas de frente, pareciam as
## laterais do móvel.
const OPEN_ANGLE := 1.221730
const OPEN_TIME := 0.75
## Altura/posição do puxador e do miolo da fechadura (coords do móvel).
const HANDLE_Y := 1.10
const HANDLE_BAR_H := 0.24
const HANDLE_STANDOFF := 0.037
const LOCK_X := 0.185
const LOCK_Y := 0.88
## Meia-funda da placa da fechadura (socket): a placa encosta na frente da porta.
const LOCK_Z := 0.02

var _built := false
var _open := false
var _tween: Tween
var _hinge_l: Node3D
var _hinge_r: Node3D
var _mat_body: StandardMaterial3D
var _mat_inner: StandardMaterial3D
var _mat_dark: StandardMaterial3D
var _mat_handle: StandardMaterial3D
var _mat_card: StandardMaterial3D
var _mat_paper: StandardMaterial3D
var _mat_binders: Array[StandardMaterial3D] = []


func _ready() -> void:
	build()


func build() -> void:
	if _built:
		return
	_built = true
	_mat_body = _steel(Color(0.295, 0.315, 0.290), 0.64, 0.10, 0.55)
	_mat_inner = _steel(Color(0.335, 0.352, 0.322), 0.70, 0.06, 0.65)
	_mat_dark = _steel(Color(0.105, 0.115, 0.105), 0.58, 0.30, 0.60)
	_mat_handle = _flat(Color(0.55, 0.56, 0.53), 0.32)
	_mat_handle.metallic = 0.78
	_mat_card = _flat(Color(0.40, 0.31, 0.20), 0.95)
	_mat_paper = _flat(Color(0.66, 0.62, 0.52), 0.96)
	for c in [Color(0.15, 0.19, 0.16), Color(0.14, 0.16, 0.22), Color(0.28, 0.15, 0.11), Color(0.21, 0.19, 0.14)]:
		_mat_binders.append(_flat(c as Color, 0.86))
	_carcass()
	_doors()
	_hinge_barrels()
	_contents()
	_collider()
	# Estado salvo: o armário já foi aberto noutra visita → nasce aberto.
	var g := get_node_or_null("/root/Game")
	if g != null and bool(g.call("get_flag", "cabinet_open", false)):
		_open = true
		_apply_angle(OPEN_ANGLE)


# ------------------------------------------------------------------ geometria

func _carcass() -> void:
	var yc := (BASE_H + CARCASS_TOP) * 0.5
	var hc := CARCASS_TOP - BASE_H
	var zc := (FRONT_Z + BACK_Z) * 0.5
	var depth := FRONT_Z - BACK_Z
	var open_w := INNER_HALF * 2.0
	# rodapé recuado (toe kick)
	_box(Vector3(HALF_W * 2.0 - 0.09, BASE_H, depth - 0.07), Vector3(0, BASE_H * 0.5, zc), _mat_dark, self, "Plinth")
	# laterais
	_box(Vector3(SIDE_T, hc, depth), Vector3(-(HALF_W - SIDE_T * 0.5), yc, zc), _mat_body, self, "SideL")
	_box(Vector3(SIDE_T, hc, depth), Vector3(HALF_W - SIDE_T * 0.5, yc, zc), _mat_body, self, "SideR")
	# fundo, piso e teto do corpo
	_box(Vector3(open_w, hc - PANEL_T * 2.0, 0.012), Vector3(0, yc, BACK_Z + 0.006), _mat_inner, self, "Back")
	_box(Vector3(open_w, PANEL_T, depth), Vector3(0, BASE_H + PANEL_T * 0.5, zc), _mat_inner, self, "Floor")
	_box(Vector3(open_w, PANEL_T, depth), Vector3(0, CARCASS_TOP - PANEL_T * 0.5, zc), _mat_inner, self, "Ceil")
	# painel fixo acima das portas (onde vai a placa "ARMÁRIO")
	var rail_top := CARCASS_TOP - PANEL_T
	_box(Vector3(open_w, rail_top - DOOR_Y1, DOOR_T), Vector3(0, (DOOR_Y1 + rail_top) * 0.5, DOOR_ZC), _mat_body, self, "Header")
	# prateleiras
	for y in SHELVES:
		_box(Vector3(open_w - 0.004, 0.022, depth - 0.03), Vector3(0, float(y), zc - 0.005), _mat_inner, self, "Shelf")
	# coroamento: tampa que avança 2 cm sobre as portas
	_box(Vector3(HALF_W * 2.0 + 0.012, BODY_H - CARCASS_TOP, depth + 0.03), Vector3(0, (CARCASS_TOP + BODY_H) * 0.5, zc + 0.005), _mat_body, self, "TopCap")


func _doors() -> void:
	_hinge_l = Node3D.new()
	_hinge_l.name = "DoorHingeL"
	_hinge_l.position = Vector3(-INNER_HALF, DOOR_Y0, DOOR_ZC)
	add_child(_hinge_l)
	_hinge_r = Node3D.new()
	_hinge_r.name = "DoorHingeR"
	_hinge_r.position = Vector3(INNER_HALF, DOOR_Y0, DOOR_ZC)
	add_child(_hinge_r)
	_door(_hinge_l, 1.0)
	_door(_hinge_r, -1.0)


func _door(h: Node3D, side: float) -> void:
	var dh := DOOR_Y1 - DOOR_Y0
	var cx := side * DOOR_W * 0.5
	_box(Vector3(DOOR_W, dh, DOOR_T), Vector3(cx, dh * 0.5, 0.0), _mat_body, h, "DoorPanel")
	# puxador de barra vertical, junto à borda de encontro das portas
	var hx := side * (DOOR_W - 0.075)
	_cyl(0.012, HANDLE_BAR_H, Vector3(hx, HANDLE_Y, HANDLE_STANDOFF + 0.004), _mat_handle, h, Vector3.ZERO, "Handle", 12)
	for dy in [-HANDLE_BAR_H * 0.5 + 0.025, HANDLE_BAR_H * 0.5 - 0.025]:
		_cyl(0.008, HANDLE_STANDOFF, Vector3(hx, HANDLE_Y + float(dy), DOOR_T * 0.5 + HANDLE_STANDOFF * 0.5), _mat_handle, h, Vector3(PI * 0.5, 0.0, 0.0), "HandleMount", 10)
	# chapa da fechadura (o socket do armario_key encaixa aqui, na porta direita)
	if side < 0.0:
		var lx := LOCK_X - INNER_HALF
		var ly := LOCK_Y - DOOR_Y0
		_box(Vector3(0.14, 0.175, 0.008), Vector3(lx, ly, DOOR_T * 0.5 + 0.004), _mat_dark, h, "LockEscutcheon")


func _hinge_barrels() -> void:
	for sx in [-1.0, 1.0]:
		for y in [0.34, 0.97, 1.60]:
			_cyl(0.0125, 0.10, Vector3(sx * INNER_HALF, float(y), DOOR_ZC + 0.014), _mat_dark, self, Vector3.ZERO, "HingeBarrel", 12)


## Prateleiras com o que está guardado. Tudo em caixas simples, tons de papel,
## papelão e fichário — o interior é visto de relance, sob a luz da sala.
func _contents() -> void:
	# prateleira 1 (topo em 0,611): caixa de arquivo, dois fichários, maço
	var s1 := 0.611
	_box(Vector3(0.34, 0.25, 0.27), Vector3(-0.30, s1 + 0.125, -0.02), _mat_card, self, "ArchiveBox")
	_box(Vector3(0.13, 0.05, 0.004), Vector3(-0.30, s1 + 0.17, 0.117), _mat_paper, self, "ArchiveLabel")
	_binder(0.12, s1, -0.045, 0)
	_binder(0.185, s1, -0.045, 1)
	_box(Vector3(0.24, 0.045, 0.30), Vector3(0.38, s1 + 0.0225, -0.01), _mat_paper, self, "PaperStack")
	# prateleira 2 (topo em 1,091): maço, três fichários, caixa pequena
	var s2 := 1.091
	_box(Vector3(0.26, 0.04, 0.32), Vector3(-0.33, s2 + 0.02, -0.01), _mat_paper, self, "PaperStack")
	_binder(0.05, s2, -0.045, 2)
	_binder(0.115, s2, -0.045, 1)
	_binder(0.18, s2, -0.045, 0)
	_box(Vector3(0.24, 0.16, 0.24), Vector3(0.38, s2 + 0.08, -0.01), _mat_card, self, "SmallBox")
	# prateleira 3 (topo em 1,561): quatro fichários e uma caixa de arquivo
	var s3 := 1.561
	for i in 4:
		_binder(-0.40 + float(i) * 0.064, s3, -0.045, i % 4)
	_box(Vector3(0.32, 0.24, 0.26), Vector3(0.26, s3 + 0.12, -0.02), _mat_card, self, "ArchiveBox")
	_box(Vector3(0.12, 0.045, 0.004), Vector3(0.26, s3 + 0.16, 0.112), _mat_paper, self, "ArchiveLabel")


func _binder(x: float, shelf_y: float, z: float, color_i: int) -> void:
	var mat: StandardMaterial3D = _mat_binders[color_i % _mat_binders.size()]
	_box(Vector3(0.052, 0.30, 0.23), Vector3(x, shelf_y + 0.15, z), mat, self, "Binder")


func _collider() -> void:
	var body := StaticBody3D.new()
	body.name = "CabinetBody"
	body.collision_layer = 1
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(HALF_W * 2.0, BODY_H, 0.53)
	cs.shape = sh
	cs.position = Vector3(0.0, BODY_H * 0.5, 0.005)
	body.add_child(cs)
	add_child(body)


# ------------------------------------------------------------------ abertura

func is_open() -> bool:
	return _open


## Ponto onde o socket da fechadura (`armario_key`) se apoia, em coords
## locais de `DoorHingeR` — assim a fechadura gira junto com a porta.
func lock_mount() -> Vector3:
	return Vector3(LOCK_X - INNER_HALF, LOCK_Y - DOOR_Y0, DOOR_T * 0.5 + LOCK_Z)


## Abre as duas portas (tween de 0,75 s). `instant` pula a animação — usado ao
## reconstruir a sala com a flag `cabinet_open`.
func open_doors(instant := false) -> void:
	if _open or _hinge_l == null or _hinge_r == null:
		if _hinge_l != null and _hinge_r != null:
			_apply_angle(OPEN_ANGLE)
		return
	_open = true
	if instant:
		_apply_angle(OPEN_ANGLE)
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	# TWEEN_PAUSE_PROCESS: a nota que abre junto (modal) pausa a árvore; as portas
	# têm de terminar de abrir por trás dela mesmo assim.
	_tween = create_tween().set_parallel(true).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_property(_hinge_l, "rotation:y", -OPEN_ANGLE, OPEN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(_hinge_r, "rotation:y", OPEN_ANGLE, OPEN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func close_doors(instant := false) -> void:
	_open = false
	if _hinge_l == null or _hinge_r == null:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if instant:
		_apply_angle(0.0)
		return
	_tween = create_tween().set_parallel(true).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_property(_hinge_l, "rotation:y", 0.0, OPEN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(_hinge_r, "rotation:y", 0.0, OPEN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Ângulos atuais das portas em radianos (esquerda, direita) — leitura de QA.
func door_angles() -> Vector2:
	var l := absf(_hinge_l.rotation.y) if _hinge_l != null else 0.0
	var r := absf(_hinge_r.rotation.y) if _hinge_r != null else 0.0
	return Vector2(l, r)


func _apply_angle(a: float) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_hinge_l.rotation.y = -a
	_hinge_r.rotation.y = a


# ------------------------------------------------------------------ peças

func _box(size: Vector3, pos: Vector3, mat: Material, parent: Node3D = null, nm := "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	if nm != "":
		mi.name = nm
	var host: Node3D = parent if parent != null else self
	host.add_child(mi)
	return mi


func _cyl(radius: float, height: float, pos: Vector3, mat: Material, parent: Node3D = null, rot := Vector3.ZERO, nm := "", sides := 14) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = sides
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	if nm != "":
		mi.name = nm
	var host: Node3D = parent if parent != null else self
	host.add_child(mi)
	return mi


func _flat(col: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = 0.0
	return m


## Aço pintado do armário. Sem `metal_detail.png`: aquela textura tem ~30
## manchas escuras redondas por tile que, num painel liso de 1,16×1,9 m, viram
## "pinta-pólvora" (só serve em peça pequena como lixeira/teclado). Aqui a
## variação de pintura é um ruído procedural bem discreto (valores 0,74..1,0
## em triplanar), multiplicado pela cor final `tint`. A imagem é gerada por
## código — sem `Gradient`/`NoiseTexture2D`: o `static_checks` bane gradiente
## decorativo em `scripts/asfitas/`.
func _steel(tint: Color, rough: float, metal: float, scale: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.roughness = rough
	m.metallic = metal
	m.albedo_texture = ImageTexture.create_from_image(_paint_noise_image())
	m.albedo_color = tint / 0.87
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(scale, scale, scale)
	m.uv1_triplanar_sharpness = 2.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static var _paint_img: Image

## Ruído de pintura 128×128 tileável: mistura periódica de 4 amostras do
## FastNoiseLite (f(x,y) em x/n, y/n entre N(x,y), N(x−n,y), N(x,y−n) e
## N(x−n,y−n)), então a emenda do tile fecha em valor. Uma geração por carga
## da sala; as 3 variações de aço compartilham a mesma imagem.
static func _paint_noise_image() -> Image:
	if _paint_img != null:
		return _paint_img
	var n := 128
	var fn := FastNoiseLite.new()
	fn.seed = 1993
	fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fn.frequency = 0.018
	fn.fractal_octaves = 4
	fn.fractal_gain = 0.5
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	for y in n:
		var b := float(y) / float(n)
		for x in n:
			var a := float(x) / float(n)
			var v00 := fn.get_noise_2d(float(x), float(y))
			var v10 := fn.get_noise_2d(float(x - n), float(y))
			var v01 := fn.get_noise_2d(float(x), float(y - n))
			var v11 := fn.get_noise_2d(float(x - n), float(y - n))
			var raw := (1.0 - a) * (1.0 - b) * v00 + a * (1.0 - b) * v10 + (1.0 - a) * b * v01 + a * b * v11
			var t := 0.74 + 0.26 * clampf(raw * 0.5 + 0.5, 0.0, 1.0)
			img.set_pixel(x, y, Color(t, t, t * 0.985))
	_paint_img = img
	return img
