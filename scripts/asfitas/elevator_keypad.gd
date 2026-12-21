extends Node3D
## Painel interno do elevador (COP): carcaça em aço escovado com chanfro e
## parafusos, chapa técnica escura, visor LCD verde de 7 segmentos (textura
## gerada em código, emissiva e contida) numa janela de verdade com vidro,
## teclado 3×4 com teclas em relevo e números, botões decorativos ALARME/PORTA,
## LED de estado e sombra de contato.
##
## Substitui o bloco de caixas que vivia em `world_builder._elevator()`.
## A origem local é o centro da chapa antiga `(pad_x, 1.28, pad_z)` — a frente
## olha +Z, como o resto do mundo local do elevador. A área de interação
## `hit_elevator_pad` continua no world_builder, no mesmo retângulo e prompt.
## O visor mostra o andar do lugar (initial_text) e acompanha
## `Game.current_floor()` (labirinto usa `maze_floor`), atualizando sozinho.

const HOUSING_SIZE := Vector3(0.56, 0.82, 0.052)
const HOUSING_Z := -0.004
const FACE_SIZE := Vector3(0.44, 0.63, 0.016)
const FACE_Z := 0.030
const FACE_FRONT := 0.038

const SCREEN_CY := 0.206
const SCREEN_OUTER := Vector2(0.286, 0.112)
const SCREEN_HOLE := Vector2(0.256, 0.082)
const SCREEN_QUAD := Vector2(0.260, 0.086)
const BEZEL_FRONT := 0.051
const SCREEN_TEX := Vector2i(224, 74)
const LED_X := 0.168

const KEY_PITCH_X := 0.092
const KEY_PITCH_Y := 0.066
const KEY_TOP_Y := 0.096
const KEY_CAP := Vector3(0.066, 0.054, 0.013)
const KEY_WELL := Vector3(0.072, 0.060, 0.0035)
const KEY_Z := 0.0430
const KEY_IDS: Array[String] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "back", "0", "hash"]
const KEY_TEXTS := {"back": "<", "hash": "#"}

const BTN_X := 0.098
const BTN_Y := -0.196
const BTN_CAP := Vector3(0.164, 0.048, 0.012)
const BTN_WELL := Vector3(0.170, 0.054, 0.0035)
const BTN_Z := 0.0425

const FONT_LEGEND := "res://assets/fonts/BarlowCondensed-SemiBold.ttf"
const FONT_MONO := "res://assets/fonts/IBMPlexMono-Regular.ttf"
const TEX_STEEL := "res://assets/textures/keypad/steel_albedo.png"
const TEX_STEEL_ROUGH := "res://assets/textures/keypad/steel_rough.png"
const TEX_PLASTIC := "res://assets/textures/keypad/plastic_albedo.png"
const TEX_PLASTIC_ROUGH := "res://assets/textures/keypad/plastic_rough.png"
const TEX_SHADOW := "res://assets/textures/keypad/shadow_soft.png"

const SEG_ORDER: Array[String] = ["a", "b", "c", "d", "e", "f", "g"]
const SEG_CHARS := {
	"0": "abcdef", "1": "bc", "2": "abged", "3": "abgcd", "4": "fgbc",
	"5": "afgcd", "6": "afgedc", "7": "abc", "8": "abcdefg", "9": "abfgcd",
	"B": "cdefg", "b": "cdefg", "T": "defg", "E": "adefg", "F": "aefg",
	"A": "abcefg", "C": "adef", "d": "bcdeg", "H": "bcefg", "L": "def",
	"-": "g",
}

static var _mesh_cache: Dictionary = {}
static var _display_cache: Dictionary = {}
static var _fonts: Dictionary = {}
static var _textures: Dictionary = {}

## Texto inicial do visor (o world_builder passa o andar do lugar; depois o
## painel acompanha Game.current_floor() sozinho).
var initial_text := ""

var _visor_text := ""
var _screen_mat: StandardMaterial3D
var _refresh_t := 0.0


func _ready() -> void:
	_build()
	var start := initial_text
	if start == "":
		start = Game.floor_label(Game.current_floor())
	_visor_text = ""
	_set_visor(start)
	set_process(true)


func _process(delta: float) -> void:
	_refresh_t += delta
	if _refresh_t < 0.25:
		return
	_refresh_t = 0.0
	refresh_floor()


## Texto que o visor está mostrando agora ("B2", "00", ...).
func visor_text() -> String:
	return _visor_text


## Relê o andar atual do jogo e redesenha o visor se mudou.
func refresh_floor() -> void:
	_set_visor(Game.floor_label(Game.current_floor()))


func _set_visor(txt: String) -> void:
	var t := txt if txt != "" else "--"
	if t == _visor_text:
		return
	_visor_text = t
	var tex := _display_texture(t)
	if _screen_mat != null:
		_screen_mat.albedo_texture = tex
		_screen_mat.emission_texture = tex


# ------------------------------------------------------------------ construção

func _build() -> void:
	var mat_steel := _mat_steel(Color(0.62, 0.64, 0.62), 0.54, 0.45)
	var mat_face := _mat_plastic(Color(0.21, 0.225, 0.215), 0.58, 0.22)
	var mat_key := _mat_plastic(Color(0.40, 0.43, 0.41), 0.46, 0.06)
	var mat_well := _mat_flat(Color(0.030, 0.033, 0.032), 0.74, 0.0, 0.30)
	var mat_bezel := _mat_plastic(Color(0.19, 0.20, 0.195), 0.58, 0.22)
	var mat_alarm := _mat_plastic(Color(0.55, 0.095, 0.06), 0.50, 0.05)
	var mat_door := _mat_plastic(Color(0.38, 0.42, 0.44), 0.46, 0.06)
	var mat_screw := _mat_flat(Color(0.80, 0.82, 0.80), 0.30, 0.25, 0.55)
	var mat_screw_dark := _mat_flat(Color(0.05, 0.053, 0.052), 0.52, 0.45, 0.45)
	var mat_div := _mat_flat(Color(0.02, 0.022, 0.021), 0.70, 0.0, 0.30)

	# --- sombra de contato na parede (por trás da carcaça, 1,2 mm à frente)
	var sh_mat := StandardMaterial3D.new()
	sh_mat.albedo_color = Color(0.0, 0.0, 0.0, 1.0)
	sh_mat.albedo_texture = _tex(TEX_SHADOW)
	sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sh_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sh_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	sh_mat.resource_name = "kp_contact_shadow"
	var shadow := _quad_node("ContactShadow", Vector2(0.78, 1.04), sh_mat)
	shadow.position = Vector3(0.0, 0.0, -0.0288)
	add_child(shadow)

	# --- carcaça em aço escovado (chanfro de 8 mm, cantos de 3 cm)
	var housing := _mesh_node("Housing", _plate_mesh(HOUSING_SIZE, 0.030, 0.008), mat_steel)
	housing.position = Vector3(0.0, 0.0, HOUSING_Z)
	add_child(housing)

	# --- chapa frontal em plástico técnico escuro
	var face := _mesh_node("Face", _plate_mesh(FACE_SIZE, 0.022, 0.005), mat_face)
	face.position = Vector3(0.0, 0.0, FACE_Z)
	add_child(face)

	# --- título gravado no topo da chapa
	var header := _label("Header", "ANDARES", _tracked_font(FONT_LEGEND, 4), 32, 0.00068, Color(0.82, 0.86, 0.83), 3, Color(0.02, 0.024, 0.02, 0.85))
	header.position = Vector3(0.0, 0.292, FACE_FRONT + 0.0012)
	add_child(header)

	# --- moldura do visor: uma peça só, com janela e chanfro interno; tela
	#     rebaixada atrás dela e vidro fino por cima
	var bezel := _mesh_node("ScreenBezel", _frame_mesh(SCREEN_OUTER, SCREEN_HOLE, BEZEL_FRONT - FACE_FRONT, 0.010, 0.005, 0.0028, 0.0035), mat_bezel)
	bezel.position = Vector3(0.0, SCREEN_CY, (FACE_FRONT + BEZEL_FRONT) * 0.5)
	add_child(bezel)

	var backing := MeshInstance3D.new()
	backing.name = "ScreenBacking"
	var bmesh := BoxMesh.new()
	bmesh.size = Vector3(0.272, 0.096, 0.004)
	backing.mesh = bmesh
	backing.material_override = mat_well
	backing.position = Vector3(0.0, SCREEN_CY, FACE_FRONT + 0.0016)
	add_child(backing)

	var screen := MeshInstance3D.new()
	screen.name = "Screen"
	var sq := QuadMesh.new()
	sq.size = SCREEN_QUAD
	screen.mesh = sq
	var sm := StandardMaterial3D.new()
	sm.resource_name = "kp_visor"
	sm.albedo_color = Color(0.02, 0.03, 0.025)
	sm.roughness = 0.70
	sm.metallic = 0.0
	sm.metallic_specular = 0.12
	sm.emission_enabled = true
	sm.emission = Color(1.0, 1.0, 1.0)
	sm.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	sm.emission_energy_multiplier = 0.62
	sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	screen.material_override = sm
	screen.position = Vector3(0.0, SCREEN_CY, FACE_FRONT + 0.0042)
	add_child(screen)
	_screen_mat = sm

	var glass := _quad_node("ScreenGlass", SCREEN_QUAD, _mat_glass())
	glass.position = Vector3(0.0, SCREEN_CY, FACE_FRONT + 0.0090)
	add_child(glass)

	# --- LED de estado (anel metálico + lente verde)
	var led_ring := _cyl_node("LedRing", _cyl_mesh(0.0125, 0.0125, 0.0032), mat_screw_dark)
	led_ring.position = Vector3(LED_X, SCREEN_CY, FACE_FRONT + 0.0010)
	led_ring.rotation_degrees = Vector3(90, 0, 0)
	add_child(led_ring)
	var led := _cyl_node("Led", _cyl_mesh(0.0060, 0.0084, 0.0052), _mat_led())
	led.position = Vector3(LED_X, SCREEN_CY, FACE_FRONT + 0.0016)
	led.rotation_degrees = Vector3(90, 0, 0)
	add_child(led)

	# --- teclado 3×4: poço escuro + tecla em relevo + número com contorno
	var keys_root := Node3D.new()
	keys_root.name = "Keys"
	add_child(keys_root)
	var well_mesh := _plate_mesh(KEY_WELL, 0.011, 0.0)
	var cap_mesh := _plate_mesh(KEY_CAP, 0.010, 0.0045)
	var f_legend := _font(FONT_LEGEND)
	var legend_col := Color(0.86, 0.88, 0.82)
	var legend_out := Color(0.02, 0.022, 0.02, 0.92)
	var idx := 0
	for row in 4:
		for col in 3:
			var id: String = KEY_IDS[idx]
			var bx: float = (float(col) - 1.0) * KEY_PITCH_X
			var by: float = KEY_TOP_Y - float(row) * KEY_PITCH_Y
			var well := _mesh_node("KeyWell_" + id, well_mesh, mat_well)
			well.position = Vector3(bx, by, FACE_FRONT + 0.0012)
			keys_root.add_child(well)
			var cap := _mesh_node("KeyCap_" + id, cap_mesh, mat_key)
			cap.position = Vector3(bx, by, KEY_Z)
			keys_root.add_child(cap)
			var txt: String = str(KEY_TEXTS.get(id, id))
			var leg := _label("KeyLegend_" + id, txt, f_legend, 47, 0.00074, legend_col, 4, legend_out)
			leg.position = Vector3(bx, by, KEY_Z + KEY_CAP.z * 0.5 + 0.0013)
			keys_root.add_child(leg)
			idx += 1

	# --- filete separando o teclado dos botões de serviço
	var divider := MeshInstance3D.new()
	divider.name = "Divider"
	var dm := BoxMesh.new()
	dm.size = Vector3(0.37, 0.0026, 0.0014)
	divider.mesh = dm
	divider.material_override = mat_div
	divider.position = Vector3(0.0, -0.148, FACE_FRONT + 0.0004)
	add_child(divider)

	# --- botões decorativos: ALARME (vermelho) e PORTA (cinza-azulado)
	var buttons := Node3D.new()
	buttons.name = "Buttons"
	add_child(buttons)
	var bw_mesh := _plate_mesh(BTN_WELL, 0.016, 0.0)
	var bc_mesh := _plate_mesh(BTN_CAP, 0.014, 0.0038)
	var btn_specs := [
		["alarme", -BTN_X, "ALARME", mat_alarm],
		["porta", BTN_X, "PORTA", mat_door],
	]
	for spec in btn_specs:
		var bid: String = str(spec[0])
		var bxp: float = float(spec[1])
		var btxt: String = str(spec[2])
		var bmat: StandardMaterial3D = spec[3]
		var bwell := _mesh_node("ButtonWell_" + bid, bw_mesh, mat_well)
		bwell.position = Vector3(bxp, BTN_Y, FACE_FRONT + 0.0012)
		buttons.add_child(bwell)
		var bcap := _mesh_node("ButtonCap_" + bid, bc_mesh, bmat)
		bcap.position = Vector3(bxp, BTN_Y, BTN_Z)
		buttons.add_child(bcap)
		var blbl := _label("ButtonLegend_" + bid, btxt, f_legend, 34, 0.00074, Color(0.92, 0.93, 0.87), 4, legend_out)
		blbl.position = Vector3(bxp, BTN_Y, BTN_Z + BTN_CAP.z * 0.5 + 0.0013)
		buttons.add_child(blbl)

	# --- placa gravada no rodapé da chapa
	var note := _label("PlateNote", "CAPACIDADE 6 PESSOAS · 450 kg", _font(FONT_MONO), 30, 0.00067, Color(0.72, 0.76, 0.73), 2, Color(0.02, 0.02, 0.02, 0.7))
	note.position = Vector3(0.0, -0.270, FACE_FRONT + 0.0012)
	add_child(note)

	# --- parafusos allen: 4 cantos + 2 no meio das laterais
	var screws := Node3D.new()
	screws.name = "Screws"
	add_child(screws)
	var screw_pos: Array[Vector2] = [
		Vector2(-0.250, -0.380), Vector2(0.250, -0.380),
		Vector2(-0.250, 0.380), Vector2(0.250, 0.380),
		Vector2(-0.250, 0.0), Vector2(0.250, 0.0),
	]
	var ring_mesh := _cyl_mesh(0.0145, 0.0145, 0.0016)
	var head_mesh := _cyl_mesh(0.0110, 0.0110, 0.0034)
	var sock_mesh := _cyl_mesh(0.0062, 0.0062, 0.0014, 6)
	var h_front: float = HOUSING_Z + HOUSING_SIZE.z * 0.5
	for k in screw_pos.size():
		var sp: Vector2 = screw_pos[k]
		var sring := _mesh_node("ScrewRing_%d" % k, ring_mesh, mat_screw_dark)
		sring.position = Vector3(sp.x, sp.y, h_front + 0.0004)
		sring.rotation_degrees = Vector3(90, 0, 0)
		screws.add_child(sring)
		var shead := _mesh_node("ScrewHead_%d" % k, head_mesh, mat_screw)
		shead.position = Vector3(sp.x, sp.y, h_front + 0.0020)
		shead.rotation_degrees = Vector3(90, 0, 0)
		screws.add_child(shead)
		var ssock := _mesh_node("ScrewSocket_%d" % k, sock_mesh, mat_well)
		ssock.position = Vector3(sp.x, sp.y, h_front + 0.0040)
		ssock.rotation_degrees = Vector3(90, 0, 0)
		screws.add_child(ssock)

	# --- luz curta de leitura do teclado (mesmo ponto/energia do bloco antigo)
	var light := OmniLight3D.new()
	light.name = "KeypadLight"
	light.position = Vector3(0.0, 0.22, 0.26)
	light.light_color = Color(0.62, 0.78, 0.62)
	light.light_energy = 0.38
	light.omni_range = 0.95
	light.omni_attenuation = 1.6
	light.shadow_enabled = false
	add_child(light)


# ------------------------------------------------------------------- materiais

static func _tex(path: String) -> Texture2D:
	if not _textures.has(path):
		_textures[path] = load(path)
	return _textures[path] as Texture2D


static func _font(path: String) -> Font:
	if not _fonts.has(path):
		_fonts[path] = load(path)
	return _fonts[path] as Font


## Fonte com espaçamento entre letras (título gravado).
static func _tracked_font(path: String, spacing: int) -> Font:
	var key := "%s#%d" % [path, spacing]
	if not _fonts.has(key):
		var fv := FontVariation.new()
		fv.base_font = _font(path)
		fv.spacing_glyph = spacing
		_fonts[key] = fv
	return _fonts[key] as Font


static func _mat_steel(tint: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = "kp_steel"
	m.albedo_color = tint
	m.albedo_texture = _tex(TEX_STEEL)
	m.roughness_texture = _tex(TEX_STEEL_ROUGH)
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = rough
	m.metallic = metal
	m.metallic_specular = 0.5
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


static func _mat_plastic(tint: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = "kp_plastic"
	m.albedo_color = tint
	m.albedo_texture = _tex(TEX_PLASTIC)
	m.roughness_texture = _tex(TEX_PLASTIC_ROUGH)
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = rough
	m.metallic = metal
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


static func _mat_flat(col: Color, rough: float, metal: float, spec: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = "kp_flat"
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	m.metallic_specular = spec
	return m


static func _mat_glass() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = "kp_glass"
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.62, 0.78, 0.68, 0.03)
	m.roughness = 0.72
	m.metallic = 0.0
	m.metallic_specular = 0.06
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func _mat_led() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = "kp_led"
	m.albedo_color = Color(0.10, 0.28, 0.14)
	m.roughness = 0.20
	m.metallic = 0.0
	m.metallic_specular = 0.6
	m.emission_enabled = true
	m.emission = Color(0.30, 0.95, 0.45)
	m.emission_energy_multiplier = 0.65
	return m


# ---------------------------------------------------------------------- nós

static func _mesh_node(node_name: String, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	return mi


static func _quad_node(node_name: String, size: Vector2, mat: Material) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = size
	return _mesh_node(node_name, q, mat)


static func _cyl_node(node_name: String, mesh: Mesh, mat: Material) -> MeshInstance3D:
	return _mesh_node(node_name, mesh, mat)


static func _label(node_name: String, text: String, font: Font, font_size: int, pixel_size: float, col: Color, outline: int, outline_col: Color) -> Label3D:
	var l := Label3D.new()
	l.name = node_name
	l.text = text
	l.font = font
	l.font_size = font_size
	l.pixel_size = pixel_size
	l.modulate = col
	l.outline_size = outline
	l.outline_modulate = outline_col
	l.shaded = false
	l.double_sided = false
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return l


# ------------------------------------------------------------------- malhas

static func _cyl_mesh(top_r: float, bottom_r: float, height: float, segs: int = 18) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top_r
	c.bottom_radius = bottom_r
	c.height = height
	c.radial_segments = segs
	c.rings = 1
	return c


## Contorno de retângulo arredondado em sentido anti-horário visto de +Z.
## Devolve [PackedVector2Array pontos, PackedVector2Array normais 2D].
static func _round_outline(hw: float, hh: float, r: float, seg: int) -> Array:
	var rr: float = clampf(r, 0.0008, minf(hw, hh) - 0.0008)
	var pts := PackedVector2Array()
	var nrm := PackedVector2Array()
	var cxs: Array[float] = [hw - rr, hw - rr, -hw + rr, -hw + rr]
	var cys: Array[float] = [-hh + rr, hh - rr, hh - rr, -hh + rr]
	var a0: Array[float] = [-PI * 0.5, 0.0, PI * 0.5, PI]
	var a1: Array[float] = [0.0, PI * 0.5, PI, PI * 1.5]
	for c in 4:
		for i in range(seg + 1):
			var a: float = lerpf(a0[c], a1[c], float(i) / float(seg))
			var n := Vector2(cos(a), sin(a))
			nrm.append(n)
			pts.append(Vector2(cxs[c], cys[c]) + n * rr)
	return [pts, nrm]


static func _uv_plane(p: Vector2, hw: float, hh: float, sx: float, sy: float) -> Vector2:
	return Vector2((p.x + hw) / sx, (hh - p.y) / sy)


## Placa retangular de cantos arredondados com chanfro na frente.
## Frente olha +Z; origem no centro; `bevel` recua a frente 45° no contorno.
## Triângulos em ordem horária vista da frente (frente do Godot).
static func _plate_mesh(size: Vector3, radius: float, bevel: float, seg: int = 4) -> ArrayMesh:
	var key := "P%s" % str([size, radius, bevel, seg])
	if _mesh_cache.has(key):
		return _mesh_cache[key] as ArrayMesh
	var hw := size.x * 0.5
	var hh := size.y * 0.5
	var hd := size.z * 0.5
	var r: float = clampf(radius, 0.0012, minf(hw, hh) - 0.0012)
	var b: float = clampf(bevel, 0.0, minf(hd * 0.85, r * 0.85))
	var ol: Array = _round_outline(hw, hh, r, seg)
	var pts: PackedVector2Array = ol[0]
	var nrm: PackedVector2Array = ol[1]
	var n_pts := pts.size()
	var zf := hd
	var zb := hd - b
	var zk := -hd
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pf := PackedVector2Array()
	for i in n_pts:
		pf.append(pts[i] - nrm[i] * b)
	var nz := Vector3(0, 0, 1)
	var uv_c := Vector2(hw / size.x, hh / size.y)
	# frente recuada pelo chanfro (leque no centro)
	for i in n_pts:
		var j := (i + 1) % n_pts
		st.set_normal(nz)
		st.set_uv(uv_c)
		st.add_vertex(Vector3(0.0, 0.0, zf))
		st.set_normal(nz)
		st.set_uv(_uv_plane(pf[j], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pf[j].x, pf[j].y, zf))
		st.set_normal(nz)
		st.set_uv(_uv_plane(pf[i], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pf[i].x, pf[i].y, zf))
	# chanfro (normal a 45° entre a frente e a lateral)
	for i in n_pts:
		var j := (i + 1) % n_pts
		var ni := Vector3(nrm[i].x, nrm[i].y, 1.0).normalized()
		var nj := Vector3(nrm[j].x, nrm[j].y, 1.0).normalized()
		st.set_normal(ni)
		st.set_uv(_uv_plane(pf[i], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pf[i].x, pf[i].y, zf))
		st.set_normal(nj)
		st.set_uv(_uv_plane(pf[j], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pf[j].x, pf[j].y, zf))
		st.set_normal(nj)
		st.set_uv(_uv_plane(pts[j], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pts[j].x, pts[j].y, zb))
		st.set_normal(ni)
		st.set_uv(_uv_plane(pf[i], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pf[i].x, pf[i].y, zf))
		st.set_normal(nj)
		st.set_uv(_uv_plane(pts[j], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pts[j].x, pts[j].y, zb))
		st.set_normal(ni)
		st.set_uv(_uv_plane(pts[i], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pts[i].x, pts[i].y, zb))
	# lateral até o fundo (encostado na parede)
	for i in n_pts:
		var j := (i + 1) % n_pts
		var ni := Vector3(nrm[i].x, nrm[i].y, 0.0)
		var nj := Vector3(nrm[j].x, nrm[j].y, 0.0)
		st.set_normal(ni)
		st.set_uv(_uv_plane(pts[i], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pts[i].x, pts[i].y, zb))
		st.set_normal(nj)
		st.set_uv(_uv_plane(pts[j], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pts[j].x, pts[j].y, zb))
		st.set_normal(nj)
		st.set_uv(_uv_plane(pts[j], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pts[j].x, pts[j].y, zk))
		st.set_normal(ni)
		st.set_uv(_uv_plane(pts[i], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pts[i].x, pts[i].y, zb))
		st.set_normal(nj)
		st.set_uv(_uv_plane(pts[j], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pts[j].x, pts[j].y, zk))
		st.set_normal(ni)
		st.set_uv(_uv_plane(pts[i], hw, hh, size.x, size.y))
		st.add_vertex(Vector3(pts[i].x, pts[i].y, zk))
	var mesh := st.commit() as ArrayMesh
	_mesh_cache[key] = mesh
	return mesh


## Moldura com janela de verdade (uma peça só): frente em anel, chanfro
## externo, lateral, chanfro interno em direção ao vidro e parede interna.
## `outer` e `hole` são as dimensões externas e da janela (no fundo).
static func _frame_mesh(outer: Vector2, hole: Vector2, depth: float, r_out: float, r_in: float, bevel: float, chamfer: float, seg: int = 4) -> ArrayMesh:
	var key := "F%s" % str([outer, hole, depth, r_out, r_in, bevel, chamfer, seg])
	if _mesh_cache.has(key):
		return _mesh_cache[key] as ArrayMesh
	var hw := outer.x * 0.5
	var hh := outer.y * 0.5
	var hd := depth * 0.5
	var ho: Array = _round_outline(hw, hh, r_out, seg)
	var hi: Array = _round_outline(hole.x * 0.5, hole.y * 0.5, r_in, seg)
	var op: PackedVector2Array = ho[0]
	var on: PackedVector2Array = ho[1]
	var ip: PackedVector2Array = hi[0]
	var inn: PackedVector2Array = hi[1]
	var n_pts := op.size()
	var zf := hd
	var zb := hd - bevel
	var zc := hd - chamfer
	var zk := -hd
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var of := PackedVector2Array()
	var ifr := PackedVector2Array()
	for i in n_pts:
		of.append(op[i] - on[i] * bevel)
		ifr.append(ip[i] + inn[i] * chamfer)
	var nz := Vector3(0, 0, 1)
	# anel da frente
	for i in n_pts:
		var j := (i + 1) % n_pts
		st.set_normal(nz)
		st.set_uv(_uv_plane(of[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(of[i].x, of[i].y, zf))
		st.set_normal(nz)
		st.set_uv(_uv_plane(ifr[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ifr[j].x, ifr[j].y, zf))
		st.set_normal(nz)
		st.set_uv(_uv_plane(of[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(of[j].x, of[j].y, zf))
		st.set_normal(nz)
		st.set_uv(_uv_plane(of[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(of[i].x, of[i].y, zf))
		st.set_normal(nz)
		st.set_uv(_uv_plane(ifr[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ifr[i].x, ifr[i].y, zf))
		st.set_normal(nz)
		st.set_uv(_uv_plane(ifr[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ifr[j].x, ifr[j].y, zf))
	# chanfro externo
	for i in n_pts:
		var j := (i + 1) % n_pts
		var ni := Vector3(on[i].x, on[i].y, 1.0).normalized()
		var nj := Vector3(on[j].x, on[j].y, 1.0).normalized()
		st.set_normal(ni)
		st.set_uv(_uv_plane(of[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(of[i].x, of[i].y, zf))
		st.set_normal(nj)
		st.set_uv(_uv_plane(of[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(of[j].x, of[j].y, zf))
		st.set_normal(nj)
		st.set_uv(_uv_plane(op[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(op[j].x, op[j].y, zb))
		st.set_normal(ni)
		st.set_uv(_uv_plane(of[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(of[i].x, of[i].y, zf))
		st.set_normal(nj)
		st.set_uv(_uv_plane(op[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(op[j].x, op[j].y, zb))
		st.set_normal(ni)
		st.set_uv(_uv_plane(op[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(op[i].x, op[i].y, zb))
	# lateral externa
	for i in n_pts:
		var j := (i + 1) % n_pts
		var ni := Vector3(on[i].x, on[i].y, 0.0)
		var nj := Vector3(on[j].x, on[j].y, 0.0)
		st.set_normal(ni)
		st.set_uv(_uv_plane(op[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(op[i].x, op[i].y, zb))
		st.set_normal(nj)
		st.set_uv(_uv_plane(op[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(op[j].x, op[j].y, zb))
		st.set_normal(nj)
		st.set_uv(_uv_plane(op[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(op[j].x, op[j].y, zk))
		st.set_normal(ni)
		st.set_uv(_uv_plane(op[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(op[i].x, op[i].y, zb))
		st.set_normal(nj)
		st.set_uv(_uv_plane(op[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(op[j].x, op[j].y, zk))
		st.set_normal(ni)
		st.set_uv(_uv_plane(op[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(op[i].x, op[i].y, zk))
	# chanfro interno (da boca da janela até a parede interna)
	for i in n_pts:
		var j := (i + 1) % n_pts
		var ni := Vector3(-inn[i].x, -inn[i].y, 1.0).normalized()
		var nj := Vector3(-inn[j].x, -inn[j].y, 1.0).normalized()
		st.set_normal(ni)
		st.set_uv(_uv_plane(ifr[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ifr[i].x, ifr[i].y, zf))
		st.set_normal(nj)
		st.set_uv(_uv_plane(ifr[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ifr[j].x, ifr[j].y, zf))
		st.set_normal(nj)
		st.set_uv(_uv_plane(ip[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ip[j].x, ip[j].y, zc))
		st.set_normal(ni)
		st.set_uv(_uv_plane(ifr[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ifr[i].x, ifr[i].y, zf))
		st.set_normal(nj)
		st.set_uv(_uv_plane(ip[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ip[j].x, ip[j].y, zc))
		st.set_normal(ni)
		st.set_uv(_uv_plane(ip[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ip[i].x, ip[i].y, zc))
	# parede interna da janela (até o fundo, atrás da tela)
	for i in n_pts:
		var j := (i + 1) % n_pts
		var ni := Vector3(-inn[i].x, -inn[i].y, 0.0)
		var nj := Vector3(-inn[j].x, -inn[j].y, 0.0)
		st.set_normal(ni)
		st.set_uv(_uv_plane(ip[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ip[i].x, ip[i].y, zc))
		st.set_normal(nj)
		st.set_uv(_uv_plane(ip[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ip[j].x, ip[j].y, zc))
		st.set_normal(nj)
		st.set_uv(_uv_plane(ip[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ip[j].x, ip[j].y, zk))
		st.set_normal(ni)
		st.set_uv(_uv_plane(ip[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ip[i].x, ip[i].y, zc))
		st.set_normal(nj)
		st.set_uv(_uv_plane(ip[j], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ip[j].x, ip[j].y, zk))
		st.set_normal(ni)
		st.set_uv(_uv_plane(ip[i], hw, hh, outer.x, outer.y))
		st.add_vertex(Vector3(ip[i].x, ip[i].y, zk))
	var mesh := st.commit() as ArrayMesh
	_mesh_cache[key] = mesh
	return mesh


# -------------------------------------------------------------------- visor

static func _fill_h(img: Image, xc: float, yc: float, half: float, t: float, taper: float, col: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var y0 := int(floor(yc - t * 0.5))
	var y1 := int(ceil(yc + t * 0.5))
	for y in range(maxi(0, y0), mini(h - 1, y1) + 1):
		var dy: float = absf(float(y) + 0.5 - yc) / (t * 0.5)
		if dy > 1.0:
			continue
		var hx: float = half - taper * dy
		if hx <= 0.0:
			continue
		var xa := clampi(int(round(xc - hx)), 0, w)
		var xb := clampi(int(round(xc + hx)), 0, w)
		if xb > xa:
			img.fill_rect(Rect2i(xa, y, xb - xa, 1), col)


static func _fill_v(img: Image, xc: float, yc: float, half: float, t: float, taper: float, col: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var x0 := int(floor(xc - t * 0.5))
	var x1 := int(ceil(xc + t * 0.5))
	for x in range(maxi(0, x0), mini(w - 1, x1) + 1):
		var dx: float = absf(float(x) + 0.5 - xc) / (t * 0.5)
		if dx > 1.0:
			continue
		var hy: float = half - taper * dx
		if hy <= 0.0:
			continue
		var ya := clampi(int(round(yc - hy)), 0, h)
		var yb := clampi(int(round(yc + hy)), 0, h)
		if yb > ya:
			img.fill_rect(Rect2i(x, ya, 1, yb - ya), col)


## Um segmento do dígito (a=topo, b=sup. dir., c=inf. dir., d=base, e=inf. esq.,
## f=sup. esq., g=meio) com pontas em cunha, como 7 segmentos de verdade.
static func _draw_seg(img: Image, ox: float, oy: float, dw: float, dh: float, t: float, seg: String, col: Color) -> void:
	var taper := t * 0.42
	var ml := t * 0.88
	var half_h := (dw - 2.0 * ml) * 0.5
	var gap := t * 0.36
	var top0 := ml
	var top1 := dh * 0.5 - gap
	var bot0 := dh * 0.5 + gap
	var bot1 := dh - ml
	var half_v := (top1 - top0) * 0.5
	var cy_top := (top0 + top1) * 0.5
	var cy_bot := (bot0 + bot1) * 0.5
	match seg:
		"a":
			_fill_h(img, ox + dw * 0.5, oy + t * 0.5, half_h, t, taper, col)
		"g":
			_fill_h(img, ox + dw * 0.5, oy + dh * 0.5, half_h, t, taper, col)
		"d":
			_fill_h(img, ox + dw * 0.5, oy + dh - t * 0.5, half_h, t, taper, col)
		"f":
			_fill_v(img, ox + t * 0.5, oy + cy_top, half_v, t, taper, col)
		"b":
			_fill_v(img, ox + dw - t * 0.5, oy + cy_top, half_v, t, taper, col)
		"e":
			_fill_v(img, ox + t * 0.5, oy + cy_bot, half_v, t, taper, col)
		"c":
			_fill_v(img, ox + dw - t * 0.5, oy + cy_bot, half_v, t, taper, col)


## Visor: dois dígitos de 7 segmentos (fundo verde-escuro, segmentos apagados
## visíveis de leve, acesos em verde-claro). Gerado em 2× e reduzido (antialias).
static func _display_texture(txt: String) -> ImageTexture:
	if _display_cache.has(txt):
		return _display_cache[txt] as ImageTexture
	var ss := 2
	var w: int = SCREEN_TEX.x * ss
	var h: int = SCREEN_TEX.y * ss
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.013, 0.031, 0.018, 1.0))
	var dw := 84.0
	var dh := 96.0
	var gap := 32.0
	var t := 15.0
	var total: float = 2.0 * dw + gap
	var x0: float = (float(w) - total) * 0.5
	var y0: float = (float(h) - dh) * 0.5
	var ghost := Color(0.048, 0.100, 0.060, 1.0)
	var lit := Color(0.42, 0.90, 0.49, 1.0)
	for k in 2:
		var ch: String = txt.substr(k, 1) if k < txt.length() else " "
		var on := str(SEG_CHARS.get(ch, ""))
		var ox: float = x0 + float(k) * (dw + gap)
		for seg in SEG_ORDER:
			_draw_seg(img, ox, y0, dw, dh, t, seg, ghost)
		for seg in SEG_ORDER:
			if on.contains(seg):
				_draw_seg(img, ox, y0, dw, dh, t, seg, lit)
	img.resize(SCREEN_TEX.x, SCREEN_TEX.y, Image.INTERPOLATE_BILINEAR)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_display_cache[txt] = tex
	return tex
