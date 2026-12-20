extends Interactable3D
## Laptop físico do Escritório (a14) — base, teclado e tampa com dobradiça de verdade.
## Interagir (E) abre a tampa em animação (0,78 s, ease-out com leve peso), a tela
## acende em azul-esverdeado (emissivo + luz fraca no teclado) e SÓ ENTÃO chama
## `on_activate` (main.open_laptop). E segurado + mouse continua abrindo à mão; um
## toque curto (ou um E com o mouse tremido) nunca é engolido: abre até o fim.
## Estado persistente: flag "laptop_aberto" em Game.run.flags (força aberto ao voltar
## à sala ou carregar save) + WorldState `state_key` {angle, aberto}; antes da
## primeira interação, fechado. Prompt: "LAPTOP — abrir" fechado, "LAPTOP — usar"
## aberto (o HUD v5 divide no " — " e mostra "laptop" na primeira linha e "E abrir"
## na segunda; o formato antigo "· E abrir" caía no "E examinar" padrão).

signal open_finished

@export var max_angle: float = deg_to_rad(105.0)
@export var open_time: float = 0.78
@export var drag_gain: float = 0.010
## Até este ângulo, soltar o E conta como toque curto (abre de verdade + interface).
@export var tap_angle: float = deg_to_rad(35.0)

# Medidas do laptop em metros (origem no tampo da mesa, +Z para o jogador).
const BASE_W := 0.40
const BASE_T := 0.019
const BASE_D := 0.285
const LID_W := 0.40
const LID_H := 0.265
const LID_T := 0.011
const HINGE_Z := -0.1405
const HINGE_Y := 0.0295
const SCREEN_ON_FROM := 12.0   # graus: abaixo disso a tela está apagada
const GLOW_FULL_AT := 48.0     # graus: brilho total
const GLOW_ENERGY := 0.85

var angle: float = 0.0
var pivot: Node3D
var _screen: MeshInstance3D
var _screen_mat: StandardMaterial3D
var _glow_light: OmniLight3D
var _led_mat: StandardMaterial3D
var _opening := false
var _open_t := 0.0
var _from_angle := 0.0
var _woke := false
var _by: Node = null


func _ready() -> void:
	_build()
	super._ready()
	set_process(false)
	if _flag_open():
		angle = max_angle
	_apply_pose()


func _flag_open() -> bool:
	return bool(Game.get_flag("laptop_aberto", false)) or bool(Game.get_flag("laptop_open", false))


## Tampa totalmente aberta (fisicamente ou pela flag persistente).
func is_open() -> bool:
	return angle >= max_angle - deg_to_rad(0.75) or _flag_open()


func prompt_text() -> String:
	var act := "usar" if is_open() else "abrir"
	if display_name.strip_edges() == "":
		return act
	return "%s — %s" % [display_name, act]


## Curva da abertura: solta do ímã (arranque curto), sobe em ease-out e assenta
## com um leve peso (passa ~2% do fim por volta de 85% do tempo e volta ao fim).
static func _ease_open(p: float) -> float:
	var t := clampf(p, 0.0, 1.0)
	var q := clampf((t - 0.06) / 0.94, 0.0, 1.0)
	var e := 1.0 - pow(1.0 - q, 2.2)
	return e + 0.05 * sin(PI * smoothstep(0.55, 1.0, t))


static func _glow_for(a: float) -> float:
	return clampf((rad_to_deg(a) - SCREEN_ON_FROM) / (GLOW_FULL_AT - SCREEN_ON_FROM), 0.0, 1.0)


func _apply_pose() -> void:
	if pivot != null:
		# fechada: deitada para a frente (+Z) sobre o teclado; aberta: 105° (15° atrás)
		pivot.rotation.x = PI * 0.5 - angle
	var g := _glow_for(angle)
	if _screen != null:
		_screen.visible = g > 0.0
	if _screen_mat != null:
		var k := lerpf(0.32, 1.0, g)
		_screen_mat.albedo_color = Color(k, k, k)
	if _glow_light != null:
		_glow_light.visible = g > 0.01
		_glow_light.light_energy = GLOW_ENERGY * g
	if _led_mat != null:
		_led_mat.emission_energy_multiplier = 2.4 * g
		_led_mat.albedo_color = Color(0.03, 0.07, 0.08).lerp(Color(0.35, 0.85, 0.88), g)


func _process(delta: float) -> void:
	if not _opening:
		return
	_open_t += delta
	var p := clampf(_open_t / maxf(open_time, 0.05), 0.0, 1.0)
	angle = lerpf(_from_angle, max_angle, _ease_open(p))
	_apply_pose()
	if not _woke and _glow_for(angle) > 0.0:
		_woke = true
		Audio.play_sfx("ui_tick", -14.0, 0.85)
	if p >= 1.0:
		_finish_open()


func _begin_open(by: Node = null) -> void:
	_opening = true
	_by = by
	_open_t = 0.0
	_from_angle = angle
	_woke = _glow_for(angle) > 0.0
	set_process(true)
	Audio.play_sfx("gesture_door", -23.0, 1.34)


func _finish_open() -> void:
	_opening = false
	set_process(false)
	angle = max_angle
	_apply_pose()
	_save_state()
	if not bool(Game.get_flag("laptop_aberto", false)):
		Game.set_flag("laptop_aberto", true)
	open_finished.emit()
	if on_activate.is_valid():
		on_activate.call()
	interacted.emit(_by)
	_by = null


func begin_drag(by: Node = null) -> void:
	_by = by


func drag(rel: Vector2, _by: Node = null) -> void:
	if not enabled or _opening or is_open():
		return
	angle = clampf(angle - rel.y * drag_gain, 0.0, max_angle)
	_apply_pose()


func end_drag() -> void:
	if _opening or is_open():
		return
	if angle >= max_angle * 0.97:
		# arrastou até o fim: completa e abre a interface
		_finish_open()
		return
	if angle <= tap_angle:
		# E com o mouse tremido não engole o toque: abre como toque curto
		angle = maxf(angle, 0.0)
		_begin_open(_by)
		return
	_save_state()


func activate(by: Node = null) -> bool:
	if not enabled:
		return false
	if _opening:
		return true
	if angle >= max_angle - deg_to_rad(0.5):
		# tampa já aberta: a interface abre na hora, sem animação
		if not bool(Game.get_flag("laptop_aberto", false)):
			_save_state()
			Game.set_flag("laptop_aberto", true)
		if on_activate.is_valid():
			on_activate.call()
		interacted.emit(by)
		return true
	_begin_open(by)
	return true


func get_state() -> Dictionary:
	return {"angle": angle, "aberto": is_open(), "enabled": enabled}


func apply_state(state: Dictionary) -> void:
	super.apply_state(state)
	angle = clampf(float(state.get("angle", 0.0)), 0.0, max_angle)
	_opening = false
	set_process(false)
	_apply_pose()


## QA: completa a abertura (sem animação) e devolve o estado.
func qa_complete() -> Dictionary:
	if enabled and angle < max_angle - deg_to_rad(0.5):
		_finish_open()
	return get_state()


## QA: posiciona a tampa no ponto p (0..1) da MESMA curva da animação — as
## capturas de 0/33/66/100 % saem como o jogador vê. Não toca em flags/save.
func qa_set_progress(p: float) -> float:
	_opening = false
	set_process(false)
	angle = max_angle * _ease_open(clampf(p, 0.0, 1.0))
	_apply_pose()
	return angle


func _build() -> void:
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.115, 0.115, 0.122)
	metal.metallic = 0.45
	metal.roughness = 0.48
	var hinge_mat := StandardMaterial3D.new()
	hinge_mat.albedo_color = Color(0.085, 0.085, 0.092)
	hinge_mat.metallic = 0.8
	hinge_mat.roughness = 0.32
	var bezel_mat := StandardMaterial3D.new()
	bezel_mat.albedo_color = Color(0.032, 0.032, 0.038)
	bezel_mat.metallic = 0.25
	bezel_mat.roughness = 0.26
	var well_mat := StandardMaterial3D.new()
	well_mat.albedo_color = Color(0.02, 0.02, 0.024)
	well_mat.roughness = 0.86
	var key_mat := StandardMaterial3D.new()
	key_mat.albedo_color = Color(0.048, 0.048, 0.055)
	key_mat.metallic = 0.1
	key_mat.roughness = 0.58
	var pad_mat := StandardMaterial3D.new()
	pad_mat.albedo_color = Color(0.062, 0.062, 0.068)
	pad_mat.metallic = 0.25
	pad_mat.roughness = 0.42

	# base (tampo de baixo): repousa no tampo da mesa (origem = y 0)
	var base := MeshInstance3D.new()
	base.name = "Base"
	var bb := BoxMesh.new()
	bb.size = Vector3(BASE_W, BASE_T, BASE_D)
	base.mesh = bb
	base.material_override = metal
	base.position = Vector3(0.0, BASE_T * 0.5, 0.0)
	add_child(base)

	# teclado: berço escuro + teclas de verdade (malha única, 5×14)
	var well := MeshInstance3D.new()
	well.name = "KeyboardWell"
	var wb := BoxMesh.new()
	wb.size = Vector3(0.342, 0.0012, 0.108)
	well.mesh = wb
	well.material_override = well_mat
	well.position = Vector3(0.0, BASE_T + 0.0006, -0.052)
	add_child(well)
	var keys := MeshInstance3D.new()
	keys.name = "Keys"
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kb := BoxMesh.new()
	kb.size = Vector3(0.0205, 0.0026, 0.018)
	for row in 5:
		for col in 14:
			var kx := (float(col) - 6.5) * 0.0238
			var kz := -0.052 + (float(row) - 2.0) * 0.0208
			st.append_from(kb, 0, Transform3D(Basis.IDENTITY, Vector3(kx, BASE_T + 0.0024, kz)))
	keys.mesh = st.commit()
	keys.material_override = key_mat
	add_child(keys)

	# touchpad (mais liso e um pouco mais claro que a base), na frente do teclado
	var pad := MeshInstance3D.new()
	pad.name = "Trackpad"
	var pb := BoxMesh.new()
	pb.size = Vector3(0.095, 0.0008, 0.058)
	pad.mesh = pb
	pad.material_override = pad_mat
	pad.position = Vector3(0.0, BASE_T + 0.0004, 0.082)
	add_child(pad)

	# LED de energia na frente da base: só acende junto com a tela
	var led := MeshInstance3D.new()
	led.name = "PowerLed"
	var lb := BoxMesh.new()
	lb.size = Vector3(0.008, 0.0022, 0.001)
	led.mesh = lb
	_led_mat = StandardMaterial3D.new()
	_led_mat.albedo_color = Color(0.03, 0.07, 0.08)
	_led_mat.emission_enabled = true
	_led_mat.emission = Color(0.35, 0.88, 0.92)
	_led_mat.emission_energy_multiplier = 0.0
	_led_mat.roughness = 0.4
	led.material_override = _led_mat
	led.position = Vector3(0.12, BASE_T * 0.5, BASE_D * 0.5 + 0.0004)
	add_child(led)

	# dobradiça: pivô na borda de trás, canhão cilíndrico no eixo X
	pivot = Node3D.new()
	pivot.name = "LidPivot"
	pivot.position = Vector3(0.0, HINGE_Y, HINGE_Z)
	add_child(pivot)
	var hinge := MeshInstance3D.new()
	hinge.name = "Hinge"
	var hc := CylinderMesh.new()
	hc.top_radius = 0.0075
	hc.bottom_radius = 0.0075
	hc.height = LID_W * 0.85
	hc.radial_segments = 12
	hc.rings = 1
	hinge.mesh = hc
	hinge.material_override = hinge_mat
	hinge.rotation.z = PI * 0.5
	pivot.add_child(hinge)

	# tampa: estende +Y no pivô; fechada cai em +Z sobre o teclado (sem tocar)
	var lid := MeshInstance3D.new()
	lid.name = "Lid"
	var lidb := BoxMesh.new()
	lidb.size = Vector3(LID_W, LID_H, LID_T)
	lid.mesh = lidb
	lid.material_override = metal
	lid.position = Vector3(0.0, LID_H * 0.5, 0.0)
	pivot.add_child(lid)

	# moldura preta da tela na face interna (+Z)
	var bezel := MeshInstance3D.new()
	bezel.name = "Bezel"
	var zb := BoxMesh.new()
	zb.size = Vector3(LID_W - 0.014, LID_H - 0.015, 0.0014)
	bezel.mesh = zb
	bezel.material_override = bezel_mat
	bezel.position = Vector3(0.0, LID_H * 0.5 + 0.001, LID_T * 0.5 + 0.0007)
	pivot.add_child(bezel)
	var cam_dot := MeshInstance3D.new()
	cam_dot.name = "Webcam"
	var cb := BoxMesh.new()
	cb.size = Vector3(0.007, 0.0026, 0.0012)
	cam_dot.mesh = cb
	cam_dot.material_override = well_mat
	cam_dot.position = Vector3(0.0, LID_H - 0.0085, LID_T * 0.5 + 0.0014)
	pivot.add_child(cam_dot)

	# tela: quad emissivo (unshaded) com a "área de trabalho" gerada em código
	_screen = MeshInstance3D.new()
	_screen.name = "Screen"
	var qm := QuadMesh.new()
	qm.size = Vector2(0.345, 0.195)
	_screen.mesh = qm
	_screen_mat = StandardMaterial3D.new()
	_screen_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_screen_mat.albedo_texture = _make_screen_texture()
	_screen_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_screen_mat.albedo_color = Color(1, 1, 1)
	_screen.material_override = _screen_mat
	_screen.position = Vector3(0.0, LID_H * 0.5 + 0.008, LID_T * 0.5 + 0.0021)
	pivot.add_child(_screen)

	# luz fraca da tela no teclado e em quem está na frente (só com a tampa aberta)
	_glow_light = OmniLight3D.new()
	_glow_light.name = "ScreenGlow"
	_glow_light.position = Vector3(0.0, 0.17, 0.02)
	_glow_light.light_color = Color(0.52, 0.80, 0.86)
	_glow_light.light_energy = 0.0
	_glow_light.omni_range = 1.45
	_glow_light.omni_attenuation = 1.35
	_glow_light.light_specular = 0.22
	_glow_light.shadow_enabled = false
	_glow_light.visible = false
	add_child(_glow_light)

	_apply_pose()


## "Área de trabalho" do KALI-OS em 160×96: fundo azul-petróleo, barra de título,
## linhas de texto, cursor e uma janela — o suficiente para ler como tela ligada.
func _make_screen_texture() -> ImageTexture:
	var w := 160
	var h := 96
	var img := Image.create(w, h, false, Image.FORMAT_RGB8)
	for y in h:
		var t := float(y) / float(h - 1)
		var bg := Color(0.060, 0.145, 0.165).lerp(Color(0.028, 0.078, 0.098), t)
		for x in w:
			img.set_pixel(x, y, bg)
	for y in range(0, 9):
		for x in w:
			img.set_pixel(x, y, Color(0.085, 0.215, 0.245))
	for x in range(5, 48):
		img.set_pixel(x, 4, Color(0.62, 0.86, 0.90))
		img.set_pixel(x, 5, Color(0.62, 0.86, 0.90))
	var line_col := Color(0.64, 0.90, 0.92)
	var dim_col := Color(0.26, 0.50, 0.55)
	var rows := [14, 20, 26, 32, 38, 44, 50, 56, 62, 68, 74, 80, 86]
	var lens := [38, 66, 52, 74, 30, 58, 70, 44, 62, 36, 68, 50, 24]
	for i in rows.size():
		var ry: int = rows[i]
		var ln: int = lens[i]
		var col := line_col if i % 3 != 2 else dim_col
		var x1 := mini(6 + ln, 98)
		for x in range(6, x1):
			img.set_pixel(x, ry, col)
			img.set_pixel(x, ry + 1, col.darkened(0.28))
	# cursor cheio no fim da última linha
	for y in range(84, 89):
		for x in range(32, 36):
			img.set_pixel(x, y, Color(0.76, 0.95, 0.96))
	# janela à direita: só o contorno + barra de título
	for x in range(102, 154):
		img.set_pixel(x, 15, dim_col)
		img.set_pixel(x, 46, dim_col)
	for y in range(15, 47):
		img.set_pixel(102, y, dim_col)
		img.set_pixel(153, y, dim_col)
	for y in range(16, 21):
		for x in range(103, 153):
			img.set_pixel(x, y, Color(0.075, 0.19, 0.22))
	for x in range(105, 128):
		img.set_pixel(x, 18, line_col)
	# scanlines suaves
	for y in range(0, h, 2):
		for x in w:
			img.set_pixel(x, y, img.get_pixel(x, y).darkened(0.14))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
