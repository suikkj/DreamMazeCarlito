extends Node3D
## (b02_elevador) Elevador procedural do DreamMaze — cabine, portas, batente,
## indicador de andar, botão de chamar e luzes. Chamado por
## world_builder._elevator() (que segue dono do painel/keypad interno do b01 e
## dos interatos). Nada aqui depende de asset licenciado: só StandardMaterial3D
## com as texturas 2k do projeto + ruído gerado em código.
##
## Contrato congelado (o resto do jogo depende — ver --elevator-test e as fases
## elevator_lab / elevador_visual / elevador_softblock):
##  - Nomes `Door_L` / `Door_R` (Node3D): open_elevator/close_elevator animam
##    `position:x` em ∓0,54 m (1,15 s / 1,05 s). As folhas (0,57 × 2,096 × 0,04)
##    correm para trás dos painéis do batente, dentro de |x| ≤ 1,14 — nunca
##    atravessam o batente (que vai até |x| = 1,30 e z = 0,23..0,25).
##  - `LiftDoorBlocker`: StaticBody3D no layer 1, caixa 2,24 × 2,36 × 0,12 em
##    (0, 1,18, 0,13); fechado bloqueia, aberto é desativado pelo world_builder.
##  - Medidas da cabine (inalteradas — o keypad do b01 monta em pad_z = -1,49):
##    parede do fundo em z = -1,52, laterais em x = ±1,05, chão em y = 0, teto
##    em y = 2,43, frente interna em z = -0,16, vão da porta x ±0,57 até
##    y = 2,14. Os pontos elevator_*_point() continuam medindo o mesmo vão.
##  - Luz: a cabine acende com SpotLight3D + OmniLight3D sem sombra,
##    como antes; a luz fria `LeakLight` fica em 0 e o world_builder sobe a
##    energia quando as portas abrem (luz que vaza pela fresta). A política da
##    `light_audit` (sem estouro, sem mancha > 5 %, legível) é preservada.

const TEX := "res://assets/textures/2k/"

const OPEN_TOP := 2.14          # topo do vão (x ±0,57; parede do fundo em z = -1,52; teto em 2,43)
const LEAF_W := 0.57
const LEAF_H := 2.096
const LEAF_Y := 1.082
const LEAF_Z := 0.005
const FRAME_X := 1.30           # meia-largura externa do batente (face em z = 0,23..0,25)
const FRAME_TOP := 2.72

var door_left: Node3D
var door_right: Node3D
var blocker_shape: CollisionShape3D
var leak_light: OmniLight3D

var _host: Variant
var _where := "corredor"

var _m_steel: StandardMaterial3D
var _m_steel_dark: StandardMaterial3D
var _m_steel_bright: StandardMaterial3D
var _m_door: StandardMaterial3D
var _m_door_inset: StandardMaterial3D
var _m_door_inner: StandardMaterial3D
var _m_chrome: StandardMaterial3D
var _m_chrome_dull: StandardMaterial3D
var _m_wood: StandardMaterial3D
var _m_recess: StandardMaterial3D
var _m_rubber: StandardMaterial3D
var _m_sill: StandardMaterial3D
var _m_floor: StandardMaterial3D
var _m_mirror: StandardMaterial3D
var _m_paint: StandardMaterial3D
var _m_ceiling: StandardMaterial3D
var _m_diffuser: StandardMaterial3D
var _m_led_on: StandardMaterial3D
var _m_led_dim: StandardMaterial3D
var _m_btn_up: StandardMaterial3D
var _m_btn_down: StandardMaterial3D
var _m_glass: StandardMaterial3D
var _m_grime: StandardMaterial3D


## `host` = world_builder (dá box() com colisão/planta e os materiais da sala);
## `loc` = sala atual (decide o andar mostrado no indicador).
func build(host, loc: String) -> void:
	_host = host
	_where = loc
	_make_materials()
	_build_blocker()
	_build_structure()
	_build_cabin()
	_build_doors()
	_build_frame()
	_build_lights()


# ---------------------------------------------------------------- materiais

func _pbr(base: String, tint: Color, rough: float, metal: float, scale: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = rough
	m.metallic = metal
	var c := TEX + base + "_color.jpg"
	if ResourceLoader.exists(c):
		m.albedo_texture = load(c)
	var n := TEX + base + "_normal.jpg"
	if ResourceLoader.exists(n):
		m.normal_enabled = true
		m.normal_texture = load(n)
		m.normal_scale = 0.6
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(scale, scale, scale)
	m.uv1_triplanar_sharpness = 2.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Ruído 64×64 determinístico (cinza: `lo`..`hi`) — desgaste/sujeira sem imagem
## externa. Gerado uma vez, síncrono (não depende de thread do NoiseTexture2D).
func _wear_image(sz: int, freq: float, seed_v: int, lo: float, hi: float) -> Image:
	var n := FastNoiseLite.new()
	n.seed = seed_v
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	n.fractal_octaves = 3
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	for y in sz:
		for x in sz:
			var v := clampf(n.get_noise_2d(float(x), float(y)) * 0.5 + 0.5, 0.0, 1.0)
			var g := lerpf(lo, hi, v)
			img.set_pixel(x, y, Color(g, g, g, 1.0))
	return img


## Mancha de sujeira com alfa vindo do ruído (para decalques baratos no piso).
func _grime_image(sz: int, freq: float, seed_v: int, tint: Color) -> Image:
	var n := FastNoiseLite.new()
	n.seed = seed_v
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	n.fractal_octaves = 3
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	for y in sz:
		for x in sz:
			var v := clampf(n.get_noise_2d(float(x), float(y)) * 0.5 + 0.5, 0.0, 1.0)
			var a := smoothstep(0.46, 0.84, v)
			img.set_pixel(x, y, Color(tint.r, tint.g, tint.b, a))
	return img


func _plain(color: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	return m


func _make_materials() -> void:
	# Aço do batente e das portas: material LISO (sem textura de metal). A
	# textura metal_* do projeto em escala alta vira "salpicado" (aliasing sob o
	# filtro VHS) e em escala baixa vira manchas; o aço aqui é pintado/anodizado
	# e a leitura vem da geometria (frisos, painel rebaixado, jambas cromadas).
	_m_steel = _plain(Color(0.205, 0.22, 0.21), 0.46, 0.50)
	_m_steel_dark = _plain(Color(0.125, 0.135, 0.128), 0.58, 0.38)
	_m_steel_bright = _plain(Color(0.33, 0.34, 0.32), 0.26, 0.66)
	_m_door = _plain(Color(0.27, 0.285, 0.275), 0.46, 0.46)
	_m_door_inset = _plain(Color(0.225, 0.24, 0.23), 0.54, 0.40)
	_m_door_inner = _plain(Color(0.19, 0.20, 0.195), 0.50, 0.42)
	_m_sill = _plain(Color(0.15, 0.16, 0.15), 0.50, 0.44)
	# cromados lisos (corrimão/botões)
	_m_chrome = _plain(Color(0.70, 0.72, 0.70), 0.22, 0.88)
	_m_chrome_dull = _plain(Color(0.40, 0.42, 0.40), 0.38, 0.70)
	# madeira escura do lambri
	_m_wood = _pbr("wood", Color(0.64, 0.48, 0.32), 0.56, 0.0, 1.6)
	# plásticos/borrachas/sombras
	_m_recess = _plain(Color(0.016, 0.015, 0.013), 0.86, 0.08)
	_m_rubber = _plain(Color(0.030, 0.030, 0.028), 0.92, 0.0)
	# piso vinil/borracha com desgaste (ruído no albedo)
	_m_floor = _plain(Color(0.26, 0.265, 0.255), 0.55, 0.05)
	_m_floor.albedo_texture = ImageTexture.create_from_image(_wear_image(64, 0.085, 7, 0.42, 1.0))
	_m_floor.uv1_triplanar = true
	_m_floor.uv1_world_triplanar = true
	_m_floor.uv1_scale = Vector3(0.85, 0.85, 0.85)
	# espelho: metálico escuro refletivo "falso" (sem SSR/ReflectionProbe caro)
	_m_mirror = _plain(Color(0.34, 0.39, 0.37), 0.045, 0.92)
	# aço esmaltado verde-acinzentado das paredes altas da cabine (gesso liso:
	# o normal do metal em escala baixa virava um padrão de losangos)
	_m_paint = _pbr("plaster", Color(0.42, 0.52, 0.45), 0.70, 0.08, 0.45)
	_m_paint.normal_scale = 0.25
	_m_ceiling = _plain(Color(0.31, 0.33, 0.31), 0.72, 0.14)
	# difusor da luz de teto (emissivo quente, tonemapped)
	_m_diffuser = StandardMaterial3D.new()
	_m_diffuser.albedo_color = Color(0.82, 0.74, 0.56)
	_m_diffuser.roughness = 0.55
	_m_diffuser.metallic = 0.0
	_m_diffuser.emission_enabled = true
	_m_diffuser.emission = Color(1.0, 0.84, 0.58)
	_m_diffuser.emission_energy_multiplier = 1.45
	# LEDs do indicador/botões (âmbar de display de elevador antigo)
	_m_led_on = _plain(Color(0.14, 0.055, 0.012), 0.45, 0.0)
	_m_led_on.emission_enabled = true
	_m_led_on.emission = Color(1.0, 0.44, 0.11)
	_m_led_on.emission_energy_multiplier = 2.3
	_m_led_dim = _plain(Color(0.10, 0.05, 0.022), 0.55, 0.0)
	_m_led_dim.emission_enabled = true
	_m_led_dim.emission = Color(0.90, 0.40, 0.10)
	_m_led_dim.emission_energy_multiplier = 0.55
	_m_btn_up = _plain(Color(0.11, 0.08, 0.045), 0.34, 0.25)
	_m_btn_up.emission_enabled = true
	_m_btn_up.emission = Color(1.0, 0.50, 0.16)
	_m_btn_up.emission_energy_multiplier = 0.95
	_m_btn_down = _plain(Color(0.09, 0.07, 0.045), 0.42, 0.25)
	_m_btn_down.emission_enabled = true
	_m_btn_down.emission = Color(0.85, 0.42, 0.14)
	_m_btn_down.emission_energy_multiplier = 0.22
	_m_glass = _plain(Color(0.012, 0.014, 0.012), 0.09, 0.30)
	# sujeira (alfa por ruído) para o piso/parede
	_m_grime = StandardMaterial3D.new()
	_m_grime.albedo_texture = ImageTexture.create_from_image(_grime_image(64, 0.105, 23, Color(0.085, 0.078, 0.062)))
	_m_grime.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_m_grime.roughness = 0.95
	_m_grime.metallic = 0.0
	_m_grime.cull_mode = BaseMaterial3D.CULL_DISABLED


# ---------------------------------------------------------------- helpers

func _box(size: Vector3, pos: Vector3, mat: Material, parent: Node = null, rot_y := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = rot_y
	(parent if parent != null else self).add_child(mi)
	return mi


func _cyl(radius: float, height: float, pos: Vector3, mat: Material, nm := "", segments := 16, rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = segments
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	if nm != "":
		mi.name = nm
	(parent if parent != null else self).add_child(mi)
	return mi


func _arrow(pos: Vector3, size: Vector3, mat: Material, nm: String, down := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = size
	pm.left_to_right = 0.5
	mi.mesh = pm
	mi.material_override = mat
	mi.position = pos
	if down:
		mi.rotation.z = PI
	mi.name = nm
	add_child(mi)
	return mi


func _stain_floor(pos: Vector3, rot: float, size: Vector2, nm: String) -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size
	mi.mesh = pm
	mi.material_override = _m_grime
	mi.position = pos
	mi.rotation.y = rot
	mi.name = nm
	add_child(mi)


# ---------------------------------------------------------------- colisão

func _build_blocker() -> void:
	# A porta fechada é um corpo sólido até o mapa/painel abrir as folhas.
	var blocker := StaticBody3D.new()
	blocker.name = "LiftDoorBlocker"
	blocker.collision_layer = 1
	blocker.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(2.24, 2.36, 0.12)
	cs.shape = bx
	cs.position = Vector3(0, 1.18, 0.13)
	blocker.add_child(cs)
	add_child(blocker)
	blocker_shape = cs


# ---------------------------------------------------------------- cabine

func _build_structure() -> void:
	var host = _host
	# Caixa da cabine (mesmas medidas de antes; o keypad do b01 encosta em -1,52)
	host.box(Vector3(2.28, 2.46, 0.12), Vector3(0, 1.23, -1.58), _m_steel_dark, true, self)
	host.box(Vector3(0.10, 2.46, 1.52), Vector3(-1.10, 1.23, -0.80), _m_steel_dark, true, self)
	host.box(Vector3(0.10, 2.46, 1.52), Vector3(1.10, 1.23, -0.80), _m_steel_dark, true, self)
	host.box(Vector3(2.28, 0.10, 1.52), Vector3(0, 2.48, -0.80), _m_steel_dark, true, self)
	host.box(Vector3(2.10, 0.04, 1.52), Vector3(0, -0.02, -0.80), _m_sill, true, self)
	# Parede da frente (alvenaria interna do vão): fecha a cabine dos lados e acima
	host.box(Vector3(0.58, 2.46, 0.14), Vector3(-0.86, 1.23, -0.09), _m_steel_dark, true, self)
	host.box(Vector3(0.58, 2.46, 0.14), Vector3(0.86, 1.23, -0.09), _m_steel_dark, true, self)
	host.box(Vector3(1.14, 0.32, 0.14), Vector3(0, 2.30, -0.09), _m_steel_dark, true, self)
	# Batente estrutural: colunas (0,57..1,30) e cabeceira (2,14..2,72). É a
	# colisão que segura os pontos de parede do --elevator-test nos dois eixos.
	var col_l: MeshInstance3D = host.box(Vector3(0.73, OPEN_TOP, 0.20), Vector3(-0.935, OPEN_TOP * 0.5, 0.13), _m_steel, true, self)
	col_l.name = "FrameColumnL"
	var col_r: MeshInstance3D = host.box(Vector3(0.73, OPEN_TOP, 0.20), Vector3(0.935, OPEN_TOP * 0.5, 0.13), _m_steel, true, self)
	col_r.name = "FrameColumnR"
	var head: MeshInstance3D = host.box(Vector3(FRAME_X * 2.0, FRAME_TOP - OPEN_TOP, 0.20), Vector3(0, (FRAME_TOP + OPEN_TOP) * 0.5, 0.13), _m_steel, true, self)
	head.name = "FrameHeader"
	# soleira ÚNICA e contínua (topo em 0,03, do fundo do vão até 10 cm à frente do
	# batente): piso sólido na linha da porta — o grid de navegação do QA precisa
	# de piso sem fresta ali (uma fresta de 1 cm bloqueava a cabine no A*).
	host.box(Vector3(FRAME_X * 2.0, 0.03, 0.50), Vector3(0, 0.015, 0.10), _m_sill, true, self)


func _build_cabin() -> void:
	# --- piso de vinil/borracha com desgaste (topo em 0,012)
	var fl := _box(Vector3(2.08, 0.012, 1.44), Vector3(0, 0.006, -0.86), _m_floor)
	fl.name = "CabinFloor"
	# perfil de aço na soleira interna (assentado SOBRE o vinil, topo 0,023:
	# antes ia de 0,001 a 0,016, enterrado no piso de 0,012 — fase diag)
	_box(Vector3(1.14, 0.011, 0.034), Vector3(0, 0.0175, -0.136), _m_steel_bright)
	# trilho escuro sob as folhas (visual, sem colisão)
	_box(Vector3(1.14, 0.004, 0.028), Vector3(0, 0.0315, 0.0), _m_recess)
	# sujeira leve no piso (manchas com alfa de ruído)
	# manchas 1,6 mm acima do vinil (a 0,8 mm o phase_planes lia como coplanar)
	_stain_floor(Vector3(-0.47, 0.0136, -1.16), 0.0, Vector2(0.88, 0.56), "CabinFloorStainA")
	_stain_floor(Vector3(0.44, 0.0136, -0.44), 1.3, Vector2(0.72, 0.48), "CabinFloorStainB")
	_stain_floor(Vector3(-0.2, 0.0136, -0.34), 2.4, Vector2(0.46, 0.34), "CabinFloorStainC")

	# --- lambri de madeira escura (fundo, laterais e retornos da frente)
	var wains_h := 0.92
	var wains_y := 0.09 + wains_h * 0.5
	var wains := _box(Vector3(2.06, wains_h, 0.020), Vector3(0, wains_y, -1.510), _m_wood)
	wains.name = "CabinWainscotBack"
	_box(Vector3(0.020, wains_h, 1.36), Vector3(-1.040, wains_y, -0.84), _m_wood)
	_box(Vector3(0.020, wains_h, 1.36), Vector3(1.040, wains_y, -0.84), _m_wood)
	# retornos da frente MONTADOS sobre a face interna da parede (z = -0,16): face visível
	# 2 cm à frente dela. Antes ficavam centrados em -0,150/-0,151 e a face de dentro
	# caía EXATAMENTE no plano z = -0,16 da parede de aço (z-fighting: a parede piscava).
	var wr_l := _box(Vector3(0.48, wains_h, 0.020), Vector3(-0.81, wains_y, -0.170), _m_wood)
	wr_l.name = "CabinWainscotFrontL"
	var wr_r := _box(Vector3(0.48, wains_h, 0.020), Vector3(0.81, wains_y, -0.170), _m_wood)
	wr_r.name = "CabinWainscotFrontR"
	# frisos verticais do lambri (taliscas escuras entre as tábuas)
	for gx in [-0.86, -0.645, -0.43, -0.215, 0.0, 0.215, 0.43, 0.645, 0.86]:
		_box(Vector3(0.008, wains_h - 0.02, 0.006), Vector3(gx, wains_y, -1.4985), _m_recess)
	for side in [-1.0, 1.0]:
		for gz in [-1.38, -1.12, -0.86, -0.60, -0.34]:
			_box(Vector3(0.006, wains_h - 0.02, 0.008), Vector3(side * 1.0285, wains_y, gz), _m_recess)
		for gx in [0.70, 0.94]:
			_box(Vector3(0.008, wains_h - 0.02, 0.006), Vector3(side * gx, wains_y, -0.181), _m_recess)
	# travessa (chair rail) em aço escuro no topo do lambri
	_box(Vector3(2.06, 0.035, 0.040), Vector3(0, 1.02, -1.490), _m_steel_dark)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.040, 0.035, 1.36), Vector3(side * 1.020, 1.02, -0.84), _m_steel_dark)
		_box(Vector3(0.48, 0.035, 0.040), Vector3(side * 0.81, 1.02, -0.190), _m_steel_dark)
	# rodapé (baseboard) em aço escuro
	_box(Vector3(2.06, 0.09, 0.026), Vector3(0, 0.045, -1.507), _m_steel_dark)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.026, 0.09, 1.36), Vector3(side * 1.037, 0.045, -0.84), _m_steel_dark)
		_box(Vector3(0.48, 0.09, 0.026), Vector3(side * 0.81, 0.045, -0.173), _m_steel_dark)

	# --- painéis superiores (aço esmaltado verde-acinzentado) com frisos
	var up_h := 1.40
	var up_y := 1.035 + up_h * 0.5
	var up_back := _box(Vector3(2.06, up_h, 0.018), Vector3(0, up_y, -1.511), _m_paint)
	up_back.name = "CabinWallBack"
	for side in [-1.0, 1.0]:
		_box(Vector3(0.018, up_h, 1.36), Vector3(side * 1.041, up_y, -0.84), _m_paint)
		var pf := _box(Vector3(0.48, 1.09, 0.018), Vector3(side * 0.81, 1.585, -0.169), _m_paint)
		pf.name = "CabinWallFrontL" if side < 0.0 else "CabinWallFrontR"
		for gz in [-1.16, -0.52]:
			_box(Vector3(0.006, up_h - 0.03, 0.010), Vector3(side * 1.0315, up_y, gz), _m_recess)
	var tp := _box(Vector3(1.14, 0.31, 0.018), Vector3(0, 2.295, -0.169), _m_paint)
	tp.name = "CabinWallFrontTop"

	# --- espelho (metálico escuro refletivo, sem SSR) com moldura fina de aço
	var mf := _box(Vector3(1.02, 0.98, 0.020), Vector3(-0.44, 1.60, -1.503), _m_steel_dark)
	mf.name = "CabinMirrorFrame"
	var glass := _box(Vector3(0.96, 0.92, 0.010), Vector3(-0.44, 1.60, -1.4925), _m_mirror)
	glass.name = "CabinMirror"

	# --- corrimão cilíndrico cromado nas duas laterais, com suportes
	for side in [-1.0, 1.0]:
		var rail := _cyl(0.028, 1.22, Vector3(side * 1.004, 0.93, -0.82), _m_chrome, "CabinHandrailL" if side < 0.0 else "CabinHandrailR", 16, Vector3(PI * 0.5, 0.0, 0.0))
		rail.name = "CabinHandrailL" if side < 0.0 else "CabinHandrailR"
		# braçadeiras: abraçam o tubo (aro cromado) e um tirante até a parede
		for bz in [-1.34, -0.82, -0.30]:
			_cyl(0.034, 0.034, Vector3(side * 1.004, 0.93, bz), _m_steel_dark, "", 14, Vector3(PI * 0.5, 0.0, 0.0))
			_box(Vector3(0.072, 0.044, 0.050), Vector3(side * 1.030, 0.93, bz), _m_steel_dark)

	# --- cantoneiras (perfis de canto) nos quatro cantos da cabine
	for side in [-1.0, 1.0]:
		var cb := _box(Vector3(0.062, 2.30, 0.062), Vector3(side * 1.021, 1.21, -1.490), _m_steel_bright)
		cb.name = "CabinCornerBackL" if side < 0.0 else "CabinCornerBackR"
		var cf := _box(Vector3(0.062, 2.30, 0.062), Vector3(side * 1.021, 1.21, -0.190), _m_steel_bright)
		cf.name = "CabinCornerFrontL" if side < 0.0 else "CabinCornerFrontR"

	# --- forro: painel + luminária embutida (difusor emissivo)
	var cp := _box(Vector3(2.06, 0.012, 1.34), Vector3(0, 2.424, -0.83), _m_ceiling)
	cp.name = "CabinCeilingPanel"
	_box(Vector3(2.06, 0.008, 0.012), Vector3(0, 2.417, -0.83), _m_steel_dark)
	var bezel := _box(Vector3(0.88, 0.028, 0.58), Vector3(0, 2.410, -0.76), _m_steel_bright)
	bezel.name = "CabinLightBezel"
	var diff := _box(Vector3(0.78, 0.016, 0.48), Vector3(0, 2.392, -0.76), _m_diffuser)
	diff.name = "CabinCeilingDiffuser"

	# --- acabamento do vão interno (ombreiras e verga em aço escovado)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.012, 2.13, 0.135), Vector3(side * 0.563, 1.065, -0.087), _m_steel_bright)
	_box(Vector3(1.126, 0.012, 0.135), Vector3(0, 2.137, -0.087), _m_steel_bright)


func _build_doors() -> void:
	door_left = _make_leaf("Door_L", -1.0)
	door_right = _make_leaf("Door_R", 1.0)


func _make_leaf(nm: String, side: float) -> Node3D:
	var leaf := Node3D.new()
	leaf.name = nm
	leaf.position = Vector3(side * LEAF_W * 0.5, LEAF_Y, LEAF_Z)
	add_child(leaf)
	# chapa de aço escovado (0,57 × 2,096 × 0,04)
	var panel := _box(Vector3(LEAF_W, LEAF_H, 0.04), Vector3.ZERO, _m_door, leaf)
	panel.name = "LeafPanel"
	# painel rebaixado nas duas faces (friso de 8 mm, aço mais claro fora / fosco dentro)
	var ins_o := _box(Vector3(0.41, 1.62, 0.008), Vector3(0.0, 0.05, 0.022), _m_door_inset, leaf)
	ins_o.name = "LeafInsetOuter"
	var ins_i := _box(Vector3(0.41, 1.62, 0.008), Vector3(0.0, 0.05, -0.022), _m_door_inner, leaf)
	ins_i.name = "LeafInsetInner"
	# faixas de bordo (inferior e superior) em aço escuro
	_box(Vector3(LEAF_W + 0.002, 0.11, 0.046), Vector3(0.0, -LEAF_H * 0.5 + 0.055, 0.0), _m_steel_dark, leaf)
	_box(Vector3(LEAF_W + 0.002, 0.05, 0.046), Vector3(0.0, LEAF_H * 0.5 - 0.025, 0.0), _m_steel_dark, leaf)
	# gaxeta de borracha na borda de encontro (fecha a fresta central)
	_box(Vector3(0.012, LEAF_H - 0.10, 0.042), Vector3(-side * (LEAF_W * 0.5 - 0.006), 0.0, 0.0), _m_rubber, leaf)
	# rasgo vertical escuro (puxador rebaixado) na face externa, junto à borda
	_box(Vector3(0.016, 0.86, 0.006), Vector3(-side * (LEAF_W * 0.5 - 0.058), 0.12, 0.0245), _m_recess, leaf)
	return leaf


# ---------------------------------------------------------------- batente/frente

func _build_frame() -> void:
	# painéis de aço escovado sobre as colunas (deixa 5 cm de borda escura)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.66, 2.04, 0.020), Vector3(side * 0.955, 1.08, 0.240), _m_door)
		_box(Vector3(0.018, 2.04, 0.008), Vector3(side * 1.15, 1.08, 0.251), _m_recess)
		_box(Vector3(0.010, 2.04, 0.010), Vector3(side * 1.125, 1.08, 0.252), _m_steel_bright)
		_box(Vector3(0.66, 0.008, 0.006), Vector3(side * 0.955, 1.62, 0.251), _m_recess)
		# jamba cromada junto ao vão
		_box(Vector3(0.022, OPEN_TOP, 0.030), Vector3(side * 0.575, OPEN_TOP * 0.5, 0.245), _m_steel_bright)
	# cabeceira: faixa escura inferior, painel escovado, faixa escura superior
	_box(Vector3(FRAME_X * 2.0, 0.07, 0.026), Vector3(0, 2.175, 0.243), _m_steel_dark)
	_box(Vector3(FRAME_X * 2.0, 0.44, 0.020), Vector3(0, 2.43, 0.240), _m_door)
	_box(Vector3(FRAME_X * 2.0, 0.07, 0.026), Vector3(0, 2.685, 0.243), _m_steel_dark)
	# guia superior das folhas (trilho aparente em aço escuro)
	var track := _box(Vector3(1.20, 0.040, 0.050), Vector3(0, 2.126, 0.051), _m_steel_dark)
	track.name = "DoorTopTrack"

	# --- indicador de andar: display âmbar com setas ▲▼ acima da porta
	var bezel := _box(Vector3(0.68, 0.32, 0.024), Vector3(0, 2.43, 0.262), _m_steel_dark)
	bezel.name = "FloorDisplay"
	var glass := _box(Vector3(0.60, 0.24, 0.008), Vector3(0, 2.43, 0.278), _m_glass)
	glass.name = "FloorDisplayGlass"
	var txt := Game.floor_label(Game.floor_for_location(_where))
	var lbl := Label3D.new()
	lbl.name = "FloorDisplayLabel"
	lbl.text = txt
	lbl.font_size = 64
	lbl.pixel_size = 0.0026
	lbl.outline_size = 0
	lbl.shaded = false
	lbl.double_sided = false
	lbl.modulate = Color(1.0, 0.54, 0.18)
	lbl.position = Vector3(0.0, 2.43, 0.2828)
	add_child(lbl)
	# setas: a que aponta para onde a cabine está acesa; a outra fica discreta
	var here_floor := int(Game.run.get("floor", 0))
	var default_lift := -2 if here_floor == 0 else here_floor
	var lift_floor := int(Game.run.get("elevator_floor", default_lift))
	var up_on := lift_floor > here_floor
	var down_on := lift_floor < here_floor
	_arrow(Vector3(-0.215, 2.43, 0.2815), Vector3(0.075, 0.060, 0.004), _m_led_on if up_on else _m_led_dim, "FloorDisplayArrowUp")
	_arrow(Vector3(0.215, 2.43, 0.2815), Vector3(0.075, 0.060, 0.004), _m_led_on if down_on else _m_led_dim, "FloorDisplayArrowDown", true)

	# --- botão de chamar decorativo (dois botões redondos no painel direito)
	var cp := _box(Vector3(0.20, 0.42, 0.022), Vector3(0.89, 1.14, 0.261), _m_door)
	cp.name = "CallPanel"
	_box(Vector3(0.15, 0.36, 0.008), Vector3(0.89, 1.14, 0.275), _m_recess)
	_round_button(Vector3(0.89, 1.235, 0.286), _m_btn_up, "CallButtonUp", false)
	_round_button(Vector3(0.89, 1.055, 0.286), _m_btn_down, "CallButtonDown", true)


func _round_button(pos: Vector3, mat: Material, nm: String, down: bool) -> void:
	# anel cromado atrás da tecla
	_cyl(0.044, 0.007, pos + Vector3(0.0, 0.0, -0.008), _m_chrome_dull, nm + "Ring", 20, Vector3(PI * 0.5, 0.0, 0.0))
	var b := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.031
	cm.bottom_radius = 0.035
	cm.height = 0.020
	cm.radial_segments = 20
	cm.rings = 1
	b.mesh = cm
	b.material_override = mat
	b.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	b.position = pos
	b.name = nm
	add_child(b)
	# seta gravada na tecla
	_arrow(pos + Vector3(0.0, 0.0, 0.0106), Vector3(0.021, 0.018, 0.002), _m_recess, nm + "Mark", down)


# ---------------------------------------------------------------- luzes

func _build_lights() -> void:
	# luz de teto da cabine: spot para baixo, sem sombra (quando fechado o
	# vazamento quente pela fresta é o mesmo de antes; o frio é o LeakLight)
	var spot := SpotLight3D.new()
	spot.name = "CabinCeilingLight"
	spot.position = Vector3(0, 2.385, -0.76)
	spot.rotation_degrees = Vector3(-90, 0, 0)
	spot.light_color = Color(1.0, 0.86, 0.64)
	spot.light_energy = 1.90
	spot.spot_range = 3.05
	spot.spot_angle = 62.0
	spot.spot_angle_attenuation = 1.1
	spot.spot_attenuation = 1.1
	spot.light_specular = 0.8
	spot.shadow_enabled = false
	add_child(spot)
	# preenchimento curto no fundo (leitura do painel/espelho, sem vazar pela fresta)
	var fill := OmniLight3D.new()
	fill.name = "CabinFillLight"
	fill.position = Vector3(0, 1.72, -1.12)
	fill.light_color = Color(0.96, 0.82, 0.62)
	fill.light_energy = 0.95
	fill.omni_range = 1.35
	fill.omni_attenuation = 1.5
	fill.light_specular = 0.5
	fill.shadow_enabled = false
	add_child(fill)
	# luz fria da fresta: nasce apagada; world_builder.open_elevator sobe a energia
	leak_light = OmniLight3D.new()
	leak_light.name = "LeakLight"
	leak_light.position = Vector3(0, 2.02, 0.36)
	leak_light.light_color = Color(0.64, 0.80, 0.70)
	leak_light.light_energy = 0.0
	leak_light.omni_range = 1.15
	leak_light.omni_attenuation = 1.5
	leak_light.light_specular = 0.4
	leak_light.shadow_enabled = false
	add_child(leak_light)
