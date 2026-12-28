class_name AsFitasZoom
extends CanvasLayer
## Tela 05 — Inspeção GUI v5 "a TV na sala escura" (mockup 05-inspecao):
## fundo escuro + vinheta; o documento é um OBJETO 3D no palco (SubViewport):
## folha com espessura real (~2 mm, borda visível de perfil), FRENTE = o design
## do papel e VERSO = tinta da frente atravessando espelhada (como no papel de
## verdade) + dobras/manchas + carimbo/anotação próprios de `AsFitasDocs.BACKS`
## (campo opcional; sem ele o verso é só o procedural). Nome em Cinzel 34 e
## legenda em itálico 28 a 36 % sob o palco; dicas mono 15 no rodapé
## (`MOUSE girar`, `RODA aproximar`, `ARRASTAR mover`, `ESC soltar`);
## `● REC` VCR OSD 22 sangue no topo direito.
## Mouse: SEM botão = gira em volta do eixo vertical (360°) e inclina um pouco
## (±20°); botão esquerdo = arrasta o papel (pan vertical com inércia leve,
## lateral pequeno, limitado às bordas do palco); roda aproxima por lente
## (0,75×–3×) — com zoom o papel fica maior que o palco e o arrasto mostra o
## topo e a base do documento. API/QA preservados: `open(texture_path, title,
## meta)`, `close()`, `closed`, `is_active()`, `_image` (TextureRect com o
## design: fonte da textura e compatibilidade), `_title`, `_meta`, `_hint`,
## `_osd` (vazio na v5), `_margin`, `_zoom`, `_rot` (yaw em rad), `_holder`
## (palco), `_apply_pose()`.

signal closed

const PAPER_H := 0.297          # folha A4 retrato: 210 × 297 mm (m)
const PAPER_T := 0.0018         # espessura do papel (m): ~2 mm, visível de lado
const FOV_BASE := 30.0          # lente base (graus)
const ZOOM_MIN := 0.75
const ZOOM_MAX := 3.0
const WHEEL_STEP := 1.08
const ROT_SPEED := 0.0055       # rad por px de mouse (sem botão)
const PITCH_SPEED := 0.0032
const PITCH_MAX := 0.34         # ±19,5° de inclinação
const PAN_MAX_VEL := 1500.0     # px/s (inércia do arrasto)
const PAN_FRICTION := 14.0
const FIT_FILL := 0.965         # fração do palco ocupada pelo papel no zoom 1.0

static var _fonts := {}

var _active := false
var _root: Control
var _margin: MarginContainer
var _holder: Control
var _image: TextureRect
var _title: Label
var _meta: Label
var _hint: HBoxContainer
var _rec: Label
var _glow: _TvGlow
var _osd: Dictionary = {}
var _tex_cache := {}
var _prep_cache := {}
var _zoom := 1.0
var _rot := 0.0
var _pitch := 0.0
var _pan := Vector2.ZERO
var _pan_vel := Vector2.ZERO
var _panning := false
var _t := 0.0
var _title_raw := ""

# palco 3D do papel
var _stage_vpc: SubViewportContainer
var _stage_vp: SubViewport
var _cam: Camera3D
var _rig: Node3D
var _front: MeshInstance3D
var _back: MeshInstance3D
var _body: MeshInstance3D
var _front_mesh: QuadMesh
var _back_mesh: QuadMesh
var _body_mesh: BoxMesh
var _front_mat: StandardMaterial3D
var _back_mat: ShaderMaterial
var _edge_mat: StandardMaterial3D
var _back_nodes: Array[Node3D] = []
var _paper_w := 0.21
var _base_dist := 0.6
var _fit_h := 1.0


func _ready() -> void:
	layer = 132
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	get_viewport().size_changed.connect(_relayout)
	if not Game.settings_changed.is_connected(_apply_margins):
		Game.settings_changed.connect(_apply_margins)


func _ign(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.012, 0.011, 0.010, 0.93)
	_ign(dim)
	_root.add_child(dim)
	var vig := HorrorUI.vignette(Vector2(0.60, 0.50))
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(vig)

	_glow = _TvGlow.new()
	_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ign(_glow)
	_root.add_child(_glow)

	# palco central (folha 3D): margens 260 / 120 / 330 (× osd_scale)
	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ign(_margin)
	_root.add_child(_margin)
	_apply_margins()

	_holder = Control.new()
	_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin.add_child(_holder)
	_image = TextureRect.new()
	_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# o design agora aparece no papel 3D; o TextureRect segue guardando a
	# textura original (fonte do QA e fallback)
	_image.visible = false
	_holder.add_child(_image)
	_build_stage()
	if not _holder.resized.is_connected(_update_fit):
		_holder.resized.connect(_update_fit)

	# textos centralizados sob o palco (top 820/1080 → anchors 0.70..0.90)
	var tbox := VBoxContainer.new()
	tbox.anchor_left = 0.0
	tbox.anchor_right = 1.0
	tbox.anchor_top = 0.70
	tbox.anchor_bottom = 0.90
	tbox.add_theme_constant_override("separation", 8)
	tbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(tbox)
	_title = HorrorUI.title("", 34)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tbox.add_child(_title)
	_meta = HorrorUI.italic("", 28, HorrorUI.DIM)
	_meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tbox.add_child(_meta)

	# dicas centralizadas no rodapé (bottom 70)
	var hm := MarginContainer.new()
	hm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hm.add_theme_constant_override("margin_bottom", 70)
	_ign(hm)
	_root.add_child(hm)
	var hwrap := HBoxContainer.new()
	hwrap.alignment = BoxContainer.ALIGNMENT_CENTER
	hwrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hm.add_child(hwrap)
	_hint = HorrorUI.key_hints(["MOUSE", "girar", "RODA", "aproximar", "ARRASTAR", "mover", "ESC", "soltar"])
	_hint.size_flags_vertical = Control.SIZE_SHRINK_END
	hwrap.add_child(_hint)

	# ● REC no topo direito (62 / 96)
	var tm := MarginContainer.new()
	tm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tm.add_theme_constant_override("margin_right", 96)
	tm.add_theme_constant_override("margin_top", 62)
	_ign(tm)
	_root.add_child(tm)
	var tro := HBoxContainer.new()
	_ign(tro)
	tm.add_child(tro)
	var tsp := Control.new()
	tsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ign(tsp)
	tro.add_child(tsp)
	_rec = HorrorUI.rec("● REC")
	_rec.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	tro.add_child(_rec)
	_osd = {}


## Palco 3D: SubViewport com mundo próprio (luz suave de cima + ambiente frio
## da TV), câmera de lente 30° parada e o papel (frente, verso e corpo) no rig.
func _build_stage() -> void:
	_stage_vpc = SubViewportContainer.new()
	_stage_vpc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage_vpc.stretch = true
	_stage_vpc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_holder.add_child(_stage_vpc)
	_stage_vp = SubViewport.new()
	_stage_vp.own_world_3d = true
	_stage_vp.transparent_bg = true
	_stage_vp.gui_disable_input = true
	_stage_vp.size = Vector2i(1400, 630)
	_stage_vp.msaa_3d = Viewport.MSAA_4X
	_stage_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_stage_vpc.add_child(_stage_vp)

	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.88, 0.885, 0.94)
	env.ambient_light_energy = 0.20
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	_stage_vp.add_child(we)

	# luz principal de cima (frente) e contraluz de cima (verso): o papel é
	# sombreado dos dois lados; a face de trás tem a mesma leitura da frente
	var key := DirectionalLight3D.new()
	key.light_color = Color(1.0, 0.995, 0.985)
	key.light_energy = 0.958
	key.light_specular = 0.0
	key.shadow_enabled = false
	_stage_vp.add_child(key)
	key.look_at_from_position(Vector3(-0.42, 0.78, 1.5), Vector3.ZERO, Vector3.UP)

	var rim := DirectionalLight3D.new()
	rim.light_color = Color(0.97, 0.975, 1.0)
	rim.light_energy = 0.936
	rim.light_specular = 0.0
	rim.shadow_enabled = false
	_stage_vp.add_child(rim)
	rim.look_at_from_position(Vector3(0.38, 0.72, -1.5), Vector3.ZERO, Vector3.UP)

	_cam = Camera3D.new()
	_cam.fov = FOV_BASE
	_cam.near = 0.02
	_cam.far = 8.0
	_cam.current = true
	_cam.position = Vector3(0.0, 0.0, 0.6)
	_stage_vp.add_child(_cam)

	_rig = Node3D.new()
	_stage_vp.add_child(_rig)

	_front_mat = StandardMaterial3D.new()
	_front_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	_front_mat.roughness = 0.94
	_front_mat.metallic = 0.0
	_front_mat.metallic_specular = 0.0
	_front_mat.cull_mode = BaseMaterial3D.CULL_BACK
	_front_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

	_edge_mat = StandardMaterial3D.new()
	_edge_mat.roughness = 1.0
	_edge_mat.metallic_specular = 0.0
	_edge_mat.albedo_color = Color(0.72, 0.66, 0.54)

	_back_mat = ShaderMaterial.new()
	_back_mat.shader = load("res://shaders/paper_back.gdshader")

	_front_mesh = QuadMesh.new()
	_front = MeshInstance3D.new()
	_front.mesh = _front_mesh
	_front.material_override = _front_mat
	_front.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rig.add_child(_front)

	_back_mesh = QuadMesh.new()
	_back_mesh.flip_faces = true
	_back = MeshInstance3D.new()
	_back.mesh = _back_mesh
	_back.material_override = _back_mat
	_back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rig.add_child(_back)

	_body_mesh = BoxMesh.new()
	_body = MeshInstance3D.new()
	_body.mesh = _body_mesh
	_body.material_override = _edge_mat
	_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rig.add_child(_body)
	_layout_sheet()


func _layout_sheet() -> void:
	if _front_mesh == null:
		return
	_front_mesh.size = Vector2(_paper_w, PAPER_H)
	_back_mesh.size = Vector2(_paper_w, PAPER_H)
	_body_mesh.size = Vector3(_paper_w, PAPER_H, PAPER_T)
	# as faces ficam um fio acima/abaixo do corpo: nunca coplanares (sem z-fight)
	_front.position = Vector3(0.0, 0.0, PAPER_T * 0.5 + 0.00004)
	_back.position = Vector3(0.0, 0.0, -PAPER_T * 0.5 - 0.00004)


func _apply_margins() -> void:
	if _margin == null:
		return
	var s := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	_margin.add_theme_constant_override("margin_left", int(260.0 * s))
	_margin.add_theme_constant_override("margin_right", int(260.0 * s))
	_margin.add_theme_constant_override("margin_top", int(120.0 * s))
	# o nome da folha começa a 70 % da altura (tbox): em 16:10 e 4:3 a tela é mais alta e, com 330 fixos, ele caía por cima do pé do papel
	_margin.add_theme_constant_override("margin_bottom", int(maxf(330.0 * s, get_viewport().get_visible_rect().size.y * 0.30 + 6.0)))


func _relayout() -> void:
	if _holder == null:
		return
	_apply_margins()
	_holder.pivot_offset = _holder.size * 0.5
	_update_fit()


## Encaixa a folha no palco: no zoom 1.0 ela ocupa FIT_FILL da altura (ou da
## largura, se for deitada) e a câmera fica a `_base_dist`; o zoom é feito por
## lente (fov), então a perspectiva não estoura no zoom máximo.
func _update_fit() -> void:
	if _holder == null or _cam == null:
		return
	var st := _holder.size
	if st.x < 4.0 or st.y < 4.0:
		return
	var aspect := _paper_w / PAPER_H
	var fit_h := st.y * FIT_FILL
	if fit_h * aspect > st.x * FIT_FILL:
		fit_h = st.x * FIT_FILL / aspect
	_fit_h = fit_h
	var need_vh := PAPER_H * st.y / fit_h
	_base_dist = need_vh / (2.0 * tan(deg_to_rad(FOV_BASE) * 0.5))
	_apply_pose()


func _apply_pose() -> void:
	if _rig == null:
		return
	_zoom = clampf(_zoom, ZOOM_MIN, ZOOM_MAX)
	_rig.rotation = Vector3(_pitch, _rot, 0.0)
	var f := 2.0 * atan(tan(deg_to_rad(FOV_BASE) * 0.5) / _zoom)
	_cam.fov = rad_to_deg(f)
	_cam.position = Vector3(0.0, 0.0, _base_dist)
	_clamp_pan()
	var vh := 2.0 * _base_dist * tan(f * 0.5)
	var vp_h := maxf(1.0, float(_stage_vp.size.y))
	var wpp := vh / vp_h
	_cam.h_offset = -_pan.x * wpp
	_cam.v_offset = _pan.y * wpp


## Tamanho do papel na tela, em px do palco, no zoom atual.
func _paper_screen_size() -> Vector2:
	var aspect := _paper_w / PAPER_H
	return Vector2(_fit_h * aspect * _zoom, _fit_h * _zoom)


## Limites do arrasto (px): o papel nunca sai do palco. Vertical: se a folha é
## maior que o palco, o arrasto vai até a borda (topo/base do papel na borda do
## palco); se cabe, ela pode deslizar dentro do palco. Lateral: só um pouco
## (quando é mais larga que o palco, até a borda).
func _pan_limits() -> Vector2:
	if _holder == null:
		return Vector2.ZERO
	var st := _holder.size
	if st.x < 4.0 or st.y < 4.0:
		return Vector2.ZERO
	var ps := _paper_screen_size()
	var lx := 0.0
	if ps.x >= st.x:
		lx = (ps.x - st.x) * 0.5
	else:
		lx = minf((st.x - ps.x) * 0.5, ps.x * 0.6)
	var ly := 0.0
	if ps.y >= st.y:
		ly = (ps.y - st.y) * 0.5
	else:
		ly = (st.y - ps.y) * 0.5
	return Vector2(maxf(lx, 0.0), maxf(ly, 0.0))


func _clamp_pan() -> void:
	var lim := _pan_limits()
	var nx := clampf(_pan.x, -lim.x, lim.x)
	var ny := clampf(_pan.y, -lim.y, lim.y)
	if not is_equal_approx(nx, _pan.x):
		_pan_vel.x = 0.0
	if not is_equal_approx(ny, _pan.y):
		_pan_vel.y = 0.0
	_pan = Vector2(nx, ny)


## Qual face do papel está voltada para a câmera: "front", "back" ou "edge"
## (de perfil). Usado pelo QA.
func visible_face() -> String:
	if _front == null or _back == null or _cam == null:
		return ""
	var to_cam := (_cam.global_position - _front.global_position).normalized()
	var fn := _front.global_transform.basis.z.normalized()
	var bn := -_back.global_transform.basis.z.normalized()
	if fn.dot(to_cam) > 0.25:
		return "front"
	if bn.dot(to_cam) > 0.25:
		return "back"
	return "edge"


func open(texture_path: String, title := "", meta := "") -> void:
	_title_raw = title
	if not _tex_cache.has(texture_path) and ResourceLoader.exists(texture_path):
		_tex_cache[texture_path] = load(texture_path)
	var tex: Texture2D = _tex_cache.get(texture_path, null)
	_image.texture = tex
	_title.text = title.to_lower()
	_meta.text = meta
	_zoom = 1.0
	_rot = 0.0
	_pitch = 0.0
	_pan = Vector2.ZERO
	_pan_vel = Vector2.ZERO
	_panning = false
	_set_paper(tex)
	visible = true
	_active = true
	if _stage_vp != null:
		_stage_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	call_deferred("_relayout")
	Audio.play_sfx("paper", -10.0)


func close() -> void:
	if not _active:
		return
	_active = false
	_panning = false
	_pan_vel = Vector2.ZERO
	if _stage_vp != null:
		_stage_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	visible = false
	closed.emit()
	Audio.play_sfx("paper", -14.0)


func is_active() -> bool:
	return _active


# ------------------------------------------------------------------ papel 3D

func _font(path: String) -> Font:
	if not _fonts.has(path):
		_fonts[path] = load(path) if ResourceLoader.exists(path) else ThemeDB.fallback_font
	return _fonts[path]


## Textura do design com mipmaps (para girar sem serrilhar) + cor do papel
## (média da borda do design → verso e espessura). Cache curto por textura; a
## textura original (sem mip) continua em `_image.texture`.
func _prep_tex(tex: Texture2D) -> Dictionary:
	if tex == null:
		return {"tex": null, "tint": Color(0.80, 0.76, 0.66)}
	var key := tex.resource_path if tex.resource_path != "" else str(tex.get_instance_id())
	if _prep_cache.has(key):
		var hit: Dictionary = _prep_cache[key]
		_prep_cache.erase(key)
		_prep_cache[key] = hit
		return hit
	var tint := Color(0.80, 0.76, 0.66)
	var mt: Texture2D = tex
	var img: Image = tex.get_image()
	if img != null and not img.is_empty():
		var small: Image = img.duplicate()
		small.resize(24, 24, Image.INTERPOLATE_BILINEAR)
		var acc := Color(0, 0, 0, 0)
		var n := 0
		for y in 24:
			for x in 24:
				if x >= 3 and x < 21 and y >= 3 and y < 21:
					continue
				acc += small.get_pixel(x, y)
				n += 1
		if n > 0:
			tint = Color(acc.r / n, acc.g / n, acc.b / n, 1.0)
		if img.is_compressed():
			img.decompress()
		if img.get_format() != Image.FORMAT_RGB8 and img.get_format() != Image.FORMAT_RGBA8:
			img.convert(Image.FORMAT_RGBA8)
		img.generate_mipmaps()
		var it := ImageTexture.create_from_image(img)
		if it != null:
			mt = it
	var out := {"tex": mt, "tint": tint}
	_prep_cache[key] = out
	while _prep_cache.size() > 3:
		_prep_cache.erase(_prep_cache.keys()[0])
	return out


func _set_paper(tex: Texture2D) -> void:
	var size := Vector2(1000.0, 1414.0)
	if tex != null:
		size = tex.get_size()
	var aspect := clampf(size.x / maxf(1.0, size.y), 0.32, 2.4)
	_paper_w = PAPER_H * aspect
	_layout_sheet()
	var prep := _prep_tex(tex)
	var mt: Texture2D = prep.get("tex", null)
	var tint: Color = prep.get("tint", Color(0.80, 0.76, 0.66))
	_front_mat.albedo_texture = mt
	_back_mat.set_shader_parameter("front_tex", mt)
	_back_mat.set_shader_parameter("paper_tint", tint)
	_back_mat.set_shader_parameter("seed", float(abs(hash(_title_raw)) % 997) * 0.013)
	_edge_mat.albedo_color = tint.darkened(0.10)
	_clear_back_nodes()
	_build_back(AsFitasDocs.back_for_title(_title_raw))
	_update_fit()


## Posição na folha VISTA DE COSTAS (fx/fy em fração: 0,0 = canto superior
## esquerdo do verso; +x do mundo vira esquerda quando se olha o verso).
func _back_pos(fx: float, fy: float) -> Vector3:
	return Vector3((0.5 - fx) * _paper_w, (0.5 - fy) * PAPER_H, -PAPER_T * 0.5 - 0.0007)


func _clear_back_nodes() -> void:
	for n in _back_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_back_nodes.clear()


## Verso próprio (carimbo e anotação) quando `AsFitasDocs.BACKS` tem entrada
## para o título; o texto fica em Label3D virado para trás (lê-se normal ao
## virar o papel; nunca espelhado) e escondido por trás da folha quando se olha
## a frente. O tamanho e a posição são encaixados por `_place_back_nodes`.
func _build_back(bk: Dictionary) -> void:
	if _rig == null or bk.is_empty():
		return
	if bk.has("stamp"):
		var st := Label3D.new()
		st.text = str(bk["stamp"])
		st.font = _font("res://assets/fonts/IBMPlexMono-Medium.ttf")
		st.font_size = 48
		st.pixel_size = 0.00030
		st.modulate = Color(0.50, 0.15, 0.11, 0.74)
		st.outline_size = 0
		st.shaded = false
		st.double_sided = false
		st.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		st.rotation = Vector3(0.0, PI, deg_to_rad(float(bk.get("stamp_angle", 7.0))))
		st.set_meta("anchor", bk.get("stamp_pos", [0.68, 0.17]))
		st.set_meta("max_w", float(bk.get("stamp_w", 0.42)))
		st.set_meta("max_h", 0.20)
		_rig.add_child(st)
		_back_nodes.append(st)
	if bk.has("note"):
		var nt := Label3D.new()
		nt.text = str(bk["note"])
		nt.font = _font("res://assets/fonts/CormorantGaramond-Italic.ttf")
		nt.font_size = 58
		nt.pixel_size = 0.00042
		nt.modulate = Color(0.20, 0.18, 0.16, 0.86)
		nt.outline_size = 0
		nt.shaded = false
		nt.double_sided = false
		nt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		nt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nt.width = int(_paper_w * 0.72 / nt.pixel_size)
		nt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nt.rotation = Vector3(0.0, PI, deg_to_rad(float(bk.get("note_angle", -3.5))))
		nt.set_meta("anchor", bk.get("note_pos", [0.5, 0.72]))
		nt.set_meta("max_w", 0.72)
		nt.set_meta("max_h", 0.28)
		_rig.add_child(nt)
		_back_nodes.append(nt)
	call_deferred("_place_back_nodes")


## Encaixa cada rótulo do verso: reduz o `pixel_size` até caber na largura e na
## altura pedidas (fração da folha) e põe o CENTRO da caixa de texto no ponto
## do `anchor` (fração do verso visto de costas) — o AABB do Label3D não fica
## centrado no nó quando o texto quebra em várias linhas. Idempotente: rodar de
## novo (até o Label3D gerar a malha) não encolhe duas vezes.
func _place_back_nodes() -> void:
	for _try in 4:
		await get_tree().process_frame
		if not _active or _back_nodes.is_empty():
			return
		var pending := 0
		for n in _back_nodes:
			var l := n as Label3D
			if l == null or not is_instance_valid(l):
				continue
			var bb := l.get_aabb()
			if bb.size.x < 0.0001 or bb.size.y < 0.0001:
				pending += 1
				continue
			var max_w: float = float(l.get_meta("max_w", 0.5)) * _paper_w
			var max_h: float = float(l.get_meta("max_h", 0.2)) * PAPER_H
			var k := minf(max_w / bb.size.x, max_h / bb.size.y)
			if k < 0.995:
				l.pixel_size *= maxf(k, 0.05)
				bb = l.get_aabb()
			var ap: Array = l.get_meta("anchor", [0.5, 0.5])
			var target := _back_pos(float(ap[0]), float(ap[1]))
			l.position = target - l.transform.basis * bb.get_center()
		if pending == 0:
			return


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	if _rec != null:
		_rec.modulate.a = 1.0 if fmod(_t, 1.0) < 0.5 else 0.35
	if not _active:
		return
	# inércia leve do arrasto: depois de soltar o botão o papel desliza e para
	if not _panning and _pan_vel.length_squared() > 4.0:
		_pan += _pan_vel * delta
		_pan_vel *= exp(-PAN_FRICTION * delta)
		_apply_pose()
		if _pan_vel.length_squared() <= 4.0:
			_pan_vel = Vector2.ZERO


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_ESCAPE or k == KEY_E or k == KEY_ENTER or k == KEY_SPACE:
			close()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_pan_vel = Vector2.ZERO
			_panning = mb.pressed
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom = clampf(_zoom * WHEEL_STEP, ZOOM_MIN, ZOOM_MAX)
			_apply_pose()
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom = clampf(_zoom / WHEEL_STEP, ZOOM_MIN, ZOOM_MAX)
			_apply_pose()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _panning:
			# botão esquerdo segurado: arrasta o papel (subir/descer + lateral
			# pequeno) — enquanto arrasta, NÃO gira
			_pan += mm.relative
			_pan_vel = (_pan_vel * 0.45 + mm.relative * 60.0 * 0.55).limit_length(PAN_MAX_VEL)
			_apply_pose()
			get_viewport().set_input_as_handled()
		else:
			# sem botão: gira em volta do eixo vertical (360°) e inclina um pouco
			_rot = wrapf(_rot + mm.relative.x * ROT_SPEED, -PI, PI)
			_pitch = clampf(_pitch - mm.relative.y * PITCH_SPEED, -PITCH_MAX, PITCH_MAX)
			_apply_pose()
			get_viewport().set_input_as_handled()


class _TvGlow extends Control:
	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.42)
		var r0 := minf(size.x * 0.20, size.y * 0.32)
		for i in 7:
			var k := 1.0 - float(i) / 7.0
			draw_circle(c, r0 * k, Color(HorrorUI.TV, 0.03 * k))
