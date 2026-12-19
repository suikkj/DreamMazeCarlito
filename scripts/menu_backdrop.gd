class_name MenuBackdrop
extends Node3D
## Fundo do menu v6 — "a TV na sala escura".
## Uma sala quase preta. No chão, uma TV de tubo ligada no chiado é a única luz.
## Uma cadeira vazia de frente para ela. Atrás da TV, no escuro, alguém de pé.
## Regra: menu parado -> a figura vem até a luz da TV; qualquer input -> ela some no escuro.

var cam: Camera3D
var _t := 0.0
var _figure: Node3D
var _tv_light: OmniLight3D
var _screen_mat: ShaderMaterial
var _red: OmniLight3D

const FIG_FAR := -6.2
const FIG_NEAR := -2.35
const IDLE_GRACE := 9.0
var idle_t := 0.0
var fig_z := FIG_FAR

# Drifter subliminar: aparece por exatamente 1 quadro em um lugar da sala e some.
var _flash: Node3D
var _flash_next := 6.0
var _flash_frames := 0
var _flash_drawn_at := -1
var flash_count := 0
const FLASH_SPOTS := [
	[Vector3(0.35, 0.0, -0.75), 200.0],  # entre nós e a TV, recortado contra a luz
	[Vector3(1.05, 0.0, -0.9), 215.0],   # de pé ao lado da cadeira
	[Vector3(0.6, 0.0, -2.6), 180.0],    # logo atrás da TV
	[Vector3(-0.2, 0.0, 0.9), 190.0],    # quase na cara da câmera
]

const TV_POS := Vector3(0.55, 0.0, -1.6)

const STATIC_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float t = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 uv = UV;
	float n = h(floor(uv * vec2(220.0, 160.0)) + floor(t * 30.0));
	float scan = 0.75 + 0.25 * sin(uv.y * 520.0);
	float roll = smoothstep(0.0, 0.08, fract(uv.y - t * 0.23)) * 0.35 + 0.65;
	float vign = 1.0 - smoothstep(0.35, 0.75, length(uv - 0.5));
	vec3 c = vec3(n) * scan * roll * vign * vec3(0.78, 0.84, 0.95);
	ALBEDO = c * 1.6;
}
"""


func _ready() -> void:
	_build_room()
	_build_tv()
	_build_figure()
	_build_camera()
	_build_flash()


func _build_flash() -> void:
	var glb := "res://assets/models/ele.glb"
	if not ResourceLoader.exists(glb):
		return
	_flash = Node3D.new()
	_flash.name = "DrifterFlash"
	add_child(_flash)
	var model: Node = (load(glb) as PackedScene).instantiate()
	_flash.add_child(model)
	var saved := _figure
	_figure = _flash  # os olhos vão para o nó do flash
	_silhouette(model)
	_figure = saved
	_flash.visible = false


func _mat(path: String, tint: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
	m.albedo_color = tint
	m.roughness = rough
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(0.6, 0.6, 0.6)
	return m


func _box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi


func _build_room() -> void:
	var floor_m := _mat("res://assets/textures/floor_wood.png", Color(0.30, 0.25, 0.20), 0.85)
	var wall_m := _mat("res://assets/textures/wall_wallpaper_b.png", Color(0.30, 0.30, 0.27), 0.95)
	_box(Vector3(9, 0.2, 12), Vector3(0, -0.1, -3), floor_m)
	_box(Vector3(9, 0.2, 12), Vector3(0, 2.7, -3), _mat("res://assets/textures/ceiling.png", Color(0.2, 0.2, 0.19), 1.0))
	_box(Vector3(9, 2.8, 0.2), Vector3(0, 1.4, -8.6), wall_m)
	_box(Vector3(0.2, 2.8, 12), Vector3(-3.6, 1.4, -3), wall_m)
	_box(Vector3(0.2, 2.8, 12), Vector3(3.6, 1.4, -3), wall_m)
	# porta aberta no fundo: retângulo mais escuro que a parede (para onde ela volta)
	var black := StandardMaterial3D.new()
	black.albedo_color = Color(0, 0, 0)
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_box(Vector3(1.0, 2.1, 0.05), Vector3(-0.9, 1.05, -8.48), black)
	# cadeira vazia de frente para a TV, de costas para nós
	AssetLibrary.place(self, "wooden_chair", Vector3(1.35, 0, -0.55), deg_to_rad(215.0), {"fit": "height", "size": 0.95})
	# fitas jogadas no chão perto da TV
	for k in 3:
		AssetLibrary.place(self, "oxygen_VHS_Tape", TV_POS + Vector3(-0.55 + k * 0.22, 0, 0.55 + k * 0.1), 0.4 + k * 0.9, {"fit": "height", "size": 0.03})


func _build_tv() -> void:
	var tv := AssetLibrary.place(self, "lb_crt_tv", TV_POS, deg_to_rad(205.0), {"fit": "height", "size": 0.55})
	if tv == null:
		_box(Vector3(0.6, 0.5, 0.5), TV_POS + Vector3(0, 0.25, 0), _mat("", Color(0.1, 0.1, 0.1), 0.6))
	# tela: quad de chiado na frente do tubo, virado para a câmera
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.4, 0.3)
	q.mesh = qm
	var sh := Shader.new()
	sh.code = STATIC_SHADER
	_screen_mat = ShaderMaterial.new()
	_screen_mat.shader = sh
	q.material_override = _screen_mat
	q.rotation.y = deg_to_rad(25.0)
	q.position = TV_POS + Vector3(0, 0.28, 0).rotated(Vector3.UP, 0.0) + Vector3(0.0, 0.0, 0.0)
	add_child(q)
	q.position += Vector3(sin(deg_to_rad(25.0)), 0, cos(deg_to_rad(25.0))) * 0.285
	_tv_light = OmniLight3D.new()
	_tv_light.light_color = Color(0.62, 0.72, 0.95)
	_tv_light.light_energy = 2.2
	_tv_light.omni_range = 5.5
	_tv_light.omni_attenuation = 1.4
	_tv_light.shadow_enabled = true
	_tv_light.position = q.position + Vector3(sin(deg_to_rad(25.0)), 0.05, cos(deg_to_rad(25.0))) * 0.25
	add_child(_tv_light)
	# luz de preenchimento quase nula, só para o quarto não virar preto absoluto
	var fill := OmniLight3D.new()
	fill.light_color = Color(0.3, 0.35, 0.45)
	fill.light_energy = 0.12
	fill.omni_range = 9.0
	fill.position = Vector3(-1.5, 2.2, 1.0)
	add_child(fill)


func _build_figure() -> void:
	_figure = Node3D.new()
	_figure.name = "EleMenu"
	_figure.position = Vector3(TV_POS.x + 0.15, 0, FIG_FAR)
	_figure.rotation.y = deg_to_rad(15.0)
	_figure.scale = Vector3.ONE * 0.72
	add_child(_figure)
	var glb := "res://assets/models/ele.glb"
	if ResourceLoader.exists(glb):
		var model: Node = (load(glb) as PackedScene).instantiate()
		_figure.add_child(model)
		_silhouette(model)
		var ap := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap != null and ap.has_animation("idle"):
			ap.play("idle")
	_red = OmniLight3D.new()
	_red.light_color = Color(0.7, 0.04, 0.03)
	_red.light_energy = 0.3
	_red.omni_range = 1.6
	_red.position = Vector3(0, 1.9, 0.4)
	_figure.add_child(_red)


func _build_camera() -> void:
	cam = Camera3D.new()
	cam.current = true
	cam.fov = 50.0
	cam.near = 0.04
	cam.far = 40.0
	cam.position = Vector3(-0.35, 1.25, 1.9)
	cam.rotation = Vector3(deg_to_rad(-9.0), deg_to_rad(-8.0), 0)
	add_child(cam)


func _process(delta: float) -> void:
	_t += delta
	if cam != null:  # câmera na mão, respirando
		cam.position = Vector3(-0.35 + sin(_t * 0.31) * 0.03, 1.25 + sin(_t * 0.9) * 0.008, 1.9 + sin(_t * 0.13) * 0.05)
		cam.rotation.z = sin(_t * 0.23) * 0.006
	if _screen_mat != null:
		_screen_mat.set_shader_parameter("t", _t)
	if _tv_light != null:
		var cut := fmod(_t, 7.9) > 7.6  # a TV perde o sinal por um instante
		_tv_light.light_energy = 0.05 if cut else 1.9 + randf() * 0.6
	_tick_flash(delta)
	if _figure == null:
		return
	if is_visible_in_tree():
		idle_t += delta
	if idle_t > IDLE_GRACE:
		fig_z = minf(fig_z + delta * 0.22, FIG_NEAR)
	else:
		fig_z = maxf(fig_z - delta * 4.0, FIG_FAR)
	_figure.position.z = fig_z
	_figure.visible = fig_z > FIG_FAR + 0.05 or fmod(_t, 11.0) > 9.5  # de longe, ele só aparece às vezes
	if _red != null:
		_red.light_energy = lerpf(0.3, 1.6, (fig_z - FIG_FAR) / (FIG_NEAR - FIG_FAR))


func _tick_flash(delta: float) -> void:
	if _flash == null:
		return
	if _flash_frames > 0:
		# some no primeiro processo depois que o quadro com ele foi desenhado: exatamente 1 quadro
		if Engine.get_frames_drawn() > _flash_drawn_at:
			_flash_frames = 0
			_flash.visible = false
		return
	if not is_visible_in_tree():
		return
	_flash_next -= delta
	if _flash_next <= 0.0:
		flash_now()
		_flash_next = randf_range(7.0, 15.0)


## Mostra o Drifter por 1 quadro num dos pontos da sala.
func flash_now(idx := -1) -> void:
	if _flash == null:
		return
	var spot: Array = FLASH_SPOTS[idx if idx >= 0 else randi() % FLASH_SPOTS.size()]
	_flash_drawn_at = Engine.get_frames_drawn()
	_flash.position = spot[0]
	_flash.rotation.y = deg_to_rad(float(spot[1]))
	_flash.visible = true
	_flash_frames = 1
	flash_count += 1


func _input(event: InputEvent) -> void:
	if (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed) or event is InputEventJoypadButton:
		idle_t = 0.0


## Contrato do vilão: silhueta preta chapada, só os olhos vermelhos acesos.
func _silhouette(model: Node) -> void:
	var black := StandardMaterial3D.new()
	black.albedo_color = Color(0.0, 0.0, 0.0)
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var top := 0.0
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.material_override = black
		top = maxf(top, mi.get_aabb().end.y)
	if top <= 0.0:
		top = 2.1
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.08, 0.05)
	eye_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for sx: float in [-0.055, 0.055]:
		var e := MeshInstance3D.new()
		e.name = "EleEye"
		var sm := SphereMesh.new()
		sm.radius = 0.02
		sm.height = 0.04
		e.mesh = sm
		e.material_override = eye_mat
		e.position = Vector3(sx, top * 0.80, 0.2)
		_figure.add_child(e)
