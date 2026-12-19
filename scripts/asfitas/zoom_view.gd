class_name AsFitasZoom
extends CanvasLayer
## Tela 05 — Inspeção GUI v5 "a TV na sala escura" (mockup 05-inspecao):
## fundo escuro + vinheta; imagem/design grande no centro com o brilho frio da
## TV atrás (halo `#9DB4E8`); nome em Cinzel 34 e legenda em itálico 28 a 36 %
## centralizados sob a imagem; dicas mono 15 no rodapé (`MOUSE girar`,
## `RODA aproximar`, `ESC soltar`); `● REC` VCR OSD 22 sangue no topo direito.
## Mouse: arrastar gira (rotação ±0,6 rad), roda aproxima (0,75×–1,8×) — vale
## também para os designs 2D de papel enquanto o `ItemDef` 3D do plano R0 não
## existe. API/QA preservados: `open(texture_path, title, meta)`, `close()`,
## `closed`, `is_active()`, `_image` (TextureRect), `_title`, `_meta`, `_hint`,
## `_osd` (vazio na v5), `_margin`, `_zoom`, `_rot`.

signal closed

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
var _zoom := 1.0
var _rot := 0.0
var _dragging := false
var _t := 0.0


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

	# palco central (imagem/design): margens 260 / 120 / 330 (× osd_scale)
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
	_holder.add_child(_image)

	# textos centralizados sob a imagem (top 820/1080 → anchors 0.70..0.90)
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
	_hint = HorrorUI.key_hints(["MOUSE", "girar", "RODA", "aproximar", "ESC", "soltar"])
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


func _apply_margins() -> void:
	if _margin == null:
		return
	var s := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	_margin.add_theme_constant_override("margin_left", int(260.0 * s))
	_margin.add_theme_constant_override("margin_right", int(260.0 * s))
	_margin.add_theme_constant_override("margin_top", int(120.0 * s))
	_margin.add_theme_constant_override("margin_bottom", int(330.0 * s))


func _relayout() -> void:
	if _holder != null:
		_holder.pivot_offset = _holder.size * 0.5
	_apply_pose()


func _apply_pose() -> void:
	if _holder == null:
		return
	_holder.pivot_offset = _holder.size * 0.5
	_holder.rotation = _rot
	_holder.scale = Vector2(_zoom, _zoom)


func open(texture_path: String, title := "", meta := "") -> void:
	if not _tex_cache.has(texture_path) and ResourceLoader.exists(texture_path):
		_tex_cache[texture_path] = load(texture_path)
	_image.texture = _tex_cache.get(texture_path, null)
	_title.text = title.to_lower()
	_meta.text = meta
	_zoom = 1.0
	_rot = 0.0
	_dragging = false
	call_deferred("_relayout")
	visible = true
	_active = true
	Audio.play_sfx("paper", -10.0)


func close() -> void:
	if not _active:
		return
	_active = false
	_dragging = false
	visible = false
	closed.emit()
	Audio.play_sfx("paper", -14.0)


func is_active() -> bool:
	return _active


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	if _rec != null:
		_rec.modulate.a = 1.0 if fmod(_t, 1.0) < 0.5 else 0.35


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
			_dragging = mb.pressed
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom = clampf(_zoom * 1.08, 0.75, 1.8)
			_apply_pose()
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom = clampf(_zoom / 1.08, 0.75, 1.8)
			_apply_pose()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		_rot = clampf(_rot + mm.relative.x * 0.004, -0.6, 0.6)
		_apply_pose()
		get_viewport().set_input_as_handled()


class _TvGlow extends Control:
	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.42)
		var r0 := minf(size.x * 0.20, size.y * 0.32)
		for i in 7:
			var k := 1.0 - float(i) / 7.0
			draw_circle(c, r0 * k, Color(HorrorUI.TV, 0.03 * k))
