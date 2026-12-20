extends RefCounted
## Cartaz "OPERAÇÃO DA CÂMERA" — o tutorial de teclas pendurado na parede do
## corredor inicial.
##
## O papel envelhecido (assets/textures/tutorial_poster.png, gerado por
## tools/gen_tutorial_poster.py) já traz cabeçalho T.U.R., título, as ações e as
## TAMPAS DE TECLA desenhadas — mas VAZIAS. As letras são Label3D deste script,
## lidas do InputMap em tempo de execução (tutorial_keys.gd), por isso o cartaz
## acompanha o mapeamento (mapa/inventário podem virar M/TAB e o jogador pode
## remapear). A geometria das tampas vem de data/tutorial_poster_layout.json.
##
## Uso (world_builder, dentro de _build_corridor):
##     TutorialPoster.build(self, Vector3(-2.07, 1.62, 8.6), PI / 2.0)

const TutorialKeys := preload("res://scripts/asfitas/tutorial_keys.gd")

const PLATE_MARGIN := 0.040
const RAIL := 0.030
const RAIL_DEPTH := 0.020
const PAPER_Z := 0.002
const LABEL_Z := 0.0045
const INK_TEXT := Color(0.91, 0.88, 0.78)


static func build(host: Node3D, pos: Vector3, yaw: float) -> Node3D:
	var root := Node3D.new()
	root.name = "TutorialPoster"
	root.position = pos
	root.rotation.y = yaw
	host.add_child(root)

	var w := TutorialKeys.POSTER_M.x
	var h := TutorialKeys.POSTER_M.y
	var pw := w + PLATE_MARGIN * 2.0
	var ph := h + PLATE_MARGIN * 2.0

	var plate_mat := _metal(Color(0.055, 0.060, 0.056), 0.35, 0.62)
	var frame_mat := _metal(Color(0.40, 0.42, 0.378), 0.62, 0.38)
	var dark_mat := _metal(Color(0.10, 0.11, 0.10), 0.55, 0.48)

	# chapa de fundo colada na parede (face de trás em z = -0.030)
	_add_box(root, Vector3(pw, ph, 0.028), Vector3(0.0, 0.0, -0.016), plate_mat)
	# papel
	var paper := MeshInstance3D.new()
	paper.name = "Paper"
	var qm := QuadMesh.new()
	qm.size = Vector2(w, h)
	paper.mesh = qm
	paper.material_override = _paper_material()
	paper.position = Vector3(0.0, 0.0, PAPER_Z)
	root.add_child(paper)
	# moldura em relevo: quatro barras (cobrem 4 mm da borda do papel)
	var rz := 0.008
	_add_box(root, Vector3(pw, RAIL, RAIL_DEPTH), Vector3(0.0, h * 0.5 + RAIL * 0.5, rz), frame_mat)
	_add_box(root, Vector3(pw, RAIL, RAIL_DEPTH), Vector3(0.0, -h * 0.5 - RAIL * 0.5, rz), frame_mat)
	_add_box(root, Vector3(RAIL, ph - RAIL * 2.0, RAIL_DEPTH), Vector3(-w * 0.5 - RAIL * 0.5, 0.0, rz), frame_mat)
	_add_box(root, Vector3(RAIL, ph - RAIL * 2.0, RAIL_DEPTH), Vector3(w * 0.5 + RAIL * 0.5, 0.0, rz), frame_mat)
	# quatro parafusos nos cantos da moldura
	var screw_mesh := CylinderMesh.new()
	screw_mesh.top_radius = 0.0065
	screw_mesh.bottom_radius = 0.0065
	screw_mesh.height = 0.007
	screw_mesh.radial_segments = 8
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var screw := MeshInstance3D.new()
			screw.mesh = screw_mesh
			screw.material_override = dark_mat
			screw.rotation.x = PI / 2.0
			screw.position = Vector3(sx * (w * 0.5 + RAIL * 0.5), sy * (h * 0.5 + RAIL * 0.5), rz + RAIL_DEPTH * 0.5 + 0.001)
			root.add_child(screw)

	# luminária de quadro: braço, barra e lâmina quente acima da moldura
	_add_box(root, Vector3(0.036, 0.018, 0.085), Vector3(0.0, h * 0.5 + 0.052, 0.030), dark_mat)
	_add_box(root, Vector3(0.38, 0.028, 0.060), Vector3(0.0, h * 0.5 + 0.076, 0.072), dark_mat)
	var bulb_mat := StandardMaterial3D.new()
	bulb_mat.albedo_color = Color(0.92, 0.82, 0.60)
	bulb_mat.emission_enabled = true
	bulb_mat.emission = Color(0.92, 0.80, 0.56)
	bulb_mat.emission_energy_multiplier = 0.85
	bulb_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_box(root, Vector3(0.30, 0.007, 0.018), Vector3(0.0, h * 0.5 + 0.061, 0.088), bulb_mat)
	# luz da luminária: lavagem suave e uniforme sobre o papel (longe o bastante
	# para não estourar o título) que some antes de virar lanterna no corredor.
	var lamp := OmniLight3D.new()
	lamp.name = "PosterLamp"
	lamp.position = Vector3(0.0, 0.10, 0.72)
	lamp.light_color = Color(1.0, 0.88, 0.66)
	lamp.light_energy = 0.50
	lamp.omni_range = 3.3
	lamp.omni_attenuation = 0.9
	lamp.shadow_enabled = false
	lamp.light_specular = 0.3
	root.add_child(lamp)

	_add_key_labels(root)
	root.set_meta("poster_w", w)
	root.set_meta("poster_h", h)
	return root


static func _add_key_labels(root: Node3D) -> void:
	var layout: Dictionary = TutorialKeys.load_layout()
	var rows: Variant = layout.get("rows", {})
	if not (rows is Dictionary):
		return
	var layout_w := float(layout.get("width", 1600))
	var layout_h := float(layout.get("height", 1200))
	if layout_w <= 0.0 or layout_h <= 0.0:
		return
	var px := TutorialKeys.POSTER_M.x / layout_w
	var font: Font = UiFonts.mono()
	var texts_by_row := {}
	for row_def in TutorialKeys.POSTER_ROWS:
		var rid := str(row_def["id"])
		var row_layout: Variant = (rows as Dictionary).get(rid)
		if not (row_layout is Dictionary):
			continue
		var caps: Array = (row_layout as Dictionary).get("caps", [])
		var texts: Array = TutorialKeys.poster_row_texts(row_def)
		texts_by_row[rid] = texts
		for i in range(mini(caps.size(), texts.size())):
			var rect: Array = caps[i]
			if rect.size() < 4:
				continue
			var txt := str(texts[i])
			if txt == "" or txt == "?":
				continue
			var cx := float(rect[0]) + float(rect[2]) * 0.5
			var cy := float(rect[1]) + float(rect[3]) * 0.5
			var l := Label3D.new()
			l.name = "Key_%s_%d" % [rid, i]
			l.text = txt
			l.font = font
			l.modulate = INK_TEXT
			l.outline_size = 0
			l.shaded = false
			l.double_sided = false
			l.no_depth_test = false
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			l.autowrap_mode = TextServer.AUTOWRAP_OFF
			l.pixel_size = px
			l.width = int(round(float(rect[2])))
			l.font_size = _fit_font_size(font, txt, float(rect[2]), float(rect[3]))
			l.position = Vector3((cx - layout_w * 0.5) * px, (layout_h * 0.5 - cy) * px, LABEL_Z)
			root.add_child(l)
	root.set_meta("key_texts", texts_by_row)


## Refaz os textos das tampas com o InputMap atual. Chamado quando o jogador
## remapeia teclas em Opções (Game.settings_changed → InputMap novo).
static func refresh(root: Node3D) -> void:
	if root == null or not is_instance_valid(root):
		return
	for c in root.get_children():
		if str(c.name).begins_with("Key_"):
			root.remove_child(c)
			c.queue_free()
	_add_key_labels(root)


static func _fit_font_size(font: Font, txt: String, cap_w: float, cap_h: float) -> int:
	var fs := clampi(int(cap_h * 0.60), 16, 56)
	var max_w := maxf(cap_w - 12.0, 12.0)
	while fs > 14 and font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > max_w:
		fs -= 1
	return fs


static func _paper_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var tex: Texture2D = null
	if ResourceLoader.exists(TutorialKeys.POSTER_TEX_PATH):
		tex = load(TutorialKeys.POSTER_TEX_PATH)
		m.albedo_texture = tex
	m.albedo_color = Color(0.93, 0.90, 0.82)
	m.roughness = 0.86
	m.metallic = 0.0
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if tex != null:
		# emissão multiplicada pela textura: o papel ganha um brilho fraco e a
		# tinta escura continua escura (contraste não some no corredor escuro).
		m.emission_enabled = true
		m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		m.emission_texture = tex
		m.emission = Color(0.95, 0.90, 0.78)
		m.emission_energy_multiplier = 0.20
	return m


static func _metal(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m


static func _add_box(root: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	root.add_child(mi)
	return mi
