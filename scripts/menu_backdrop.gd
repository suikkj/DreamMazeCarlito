class_name MenuBackdrop
extends Node3D
## Fundo do menu v8 — "a TV na sala escura" (reforma de 20/12/2026).
## Uma sala quase preta. No chão, uma TV de tubo ligada no chiado é a única luz,
## com a tela virada para a sala. Uma cadeira vazia de frente para ela.
## Ele NÃO fica à vista: aparece por exatamente 1 quadro renderizado, num ponto
## da sala, e some (pedido do autor). Sem som. Desligado com `fotossensibilidade`.

var cam: Camera3D
var _t := 0.0
var _tv: Node3D
var _tv_light: OmniLight3D
var _screen_mat: ShaderMaterial

# TV: yaw da frente do modelo (a frente do crt_tv.glb é +Z; place() não corrige yaw).
const TV_POS := Vector3(0.55, 0.0, -1.6)
const TV_YAW_DEG := 12.0
const TV_HEIGHT := 0.68

# Drifter subliminar: 1 quadro, num dos pontos abaixo. [posição, yaw°, peso, escala]
# O yaw faz o rosto (olhos em +Z do modelo) ficar para a câmera/cadeira.
const FLASH_SPOTS := [
	[Vector3(0.62, 0.0, -2.25), 22.0, 3, 0.72],   # atrás da TV, encarando a cadeira
	[Vector3(1.85, 0.0, -1.30), -33.0, 2, 0.72],  # de pé junto da cadeira, virado para a câmera
	[Vector3(0.25, 0.0, -0.40), -15.0, 1, 0.72],  # perto da câmera, recortado contra a luz da TV
]
const FLASH_FIRST_MIN := 4.0
const FLASH_FIRST_MAX := 8.0
const FLASH_GAP_MIN := 7.0
const FLASH_GAP_MAX := 15.0

var _flash: Node3D
var _flash_next := FLASH_FIRST_MIN
var _flash_active := false
var flash_count := 0         # vezes em que o flash foi disparado
var flash_frames_seen := 0   # quadros em que ele esteve desenhado (invariante: == flash_count)
var last_flash_spot := -1

const STATIC_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float t = 0.0;
varying vec2 suv;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() {
	// superfície M_tv_screen do crt_tv.glb: plano z=+0.202, x -0.25..0.25, y 0.10..0.48 (espaço do mesh)
	suv = vec2((VERTEX.x + 0.25) / 0.5, 1.0 - (VERTEX.y - 0.10) / 0.38);
}
void fragment() {
	vec2 uv = suv;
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
	_build_camera()
	_build_flash()
	_flash_next = randf_range(FLASH_FIRST_MIN, FLASH_FIRST_MAX)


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
	var sh := Shader.new()
	sh.code = STATIC_SHADER
	_screen_mat = ShaderMaterial.new()
	_screen_mat.shader = sh
	var yaw := deg_to_rad(TV_YAW_DEG)
	_tv = AssetLibrary.place(self, "lb_crt_tv", TV_POS, yaw, {"fit": "height", "size": TV_HEIGHT})
	var screen_world := TV_POS + Vector3(0, 0.26, 0)
	var normal := Vector3(sin(yaw), 0.0, cos(yaw))
	if _tv != null:
		_tv.name = "MenuTV"
		if not _apply_static_to_screen(_tv):
			push_warning("[MENU] crt_tv sem superfície M_tv_screen; TV ficará sem chiado")
		var inst := _tv.get_child(0) as Node3D
		if inst != null:
			screen_world = inst.to_global(Vector3(0.0, 0.29, 0.202))
			normal = (_tv.global_transform.basis * Vector3(0, 0, 1)).normalized()
	else:
		# sem o modelo: caixa + quad de chiado na frente, virados para a sala
		_box(Vector3(0.6, 0.5, 0.5), TV_POS + Vector3(0, 0.25, 0), _mat("", Color(0.1, 0.1, 0.1), 0.6))
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.4, 0.3)
		q.mesh = qm
		var qsh := Shader.new()
		qsh.code = STATIC_SHADER.replace("suv = vec2((VERTEX.x + 0.25) / 0.5, 1.0 - (VERTEX.y - 0.10) / 0.38);", "suv = UV;")
		var qmat := ShaderMaterial.new()
		qmat.shader = qsh
		q.material_override = qmat
		q.rotation.y = yaw
		q.position = TV_POS + Vector3(0, 0.28, 0) + normal * 0.26
		add_child(q)
		screen_world = q.position
	_tv_light = OmniLight3D.new()
	_tv_light.name = "TVLight"
	_tv_light.light_color = Color(0.62, 0.72, 0.95)
	_tv_light.light_energy = 2.2
	_tv_light.omni_range = 5.5
	_tv_light.omni_attenuation = 1.4
	_tv_light.shadow_enabled = true
	_tv_light.position = screen_world + normal * 0.30
	add_child(_tv_light)
	# recorte frio e baixo por trás/cima: o corpo e as antenas leem contra o escuro
	var rim := OmniLight3D.new()
	rim.name = "TVRim"
	rim.light_color = Color(0.38, 0.48, 0.78)
	rim.light_energy = 0.55
	rim.omni_range = 2.4
	rim.position = TV_POS + Vector3(-0.25, 0.95, -0.55)
	add_child(rim)
	# luz de preenchimento quase nula, só para o quarto não virar preto absoluto
	var fill := OmniLight3D.new()
	fill.light_color = Color(0.3, 0.35, 0.45)
	fill.light_energy = 0.12
	fill.omni_range = 9.0
	fill.position = Vector3(-1.5, 2.2, 1.0)
	add_child(fill)


## Troca o material da tela emissiva do modelo pelo shader de chiado.
func _apply_static_to_screen(root: Node) -> bool:
	var applied := false
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var m: Material = mi.get_active_material(s)
			if m != null and m.resource_name == "M_tv_screen":
				mi.set_surface_override_material(s, _screen_mat)
				applied = true
	return applied


## Normal da tela da TV em coordenadas de mundo (QA: deve apontar para a câmera).
func tv_screen_normal() -> Vector3:
	if _tv == null:
		return Vector3.ZERO
	return (_tv.global_transform.basis * Vector3(0, 0, 1)).normalized()


func tv_screen_center() -> Vector3:
	if _tv == null:
		return Vector3.ZERO
	var inst := _tv.get_child(0) as Node3D
	return inst.to_global(Vector3(0.0, 0.29, 0.202)) if inst != null else _tv.global_position


func _build_camera() -> void:
	cam = Camera3D.new()
	cam.current = true
	cam.fov = 50.0
	cam.near = 0.04
	cam.far = 40.0
	cam.position = Vector3(-0.35, 1.25, 1.9)
	cam.rotation = Vector3(deg_to_rad(-9.0), deg_to_rad(-8.0), 0)
	add_child(cam)


func _build_flash() -> void:
	var glb := "res://assets/models/ele.glb"
	if not ResourceLoader.exists(glb):
		return
	_flash = Node3D.new()
	_flash.name = "DrifterFlash"
	_flash.visible = false
	add_child(_flash)
	var model: Node = (load(glb) as PackedScene).instantiate()
	_flash.add_child(model)
	_silhouette(model, _flash)
	# brilho vermelho dos olhos: só existe no quadro do flash
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.9, 0.05, 0.03)
	glow.light_energy = 1.4
	glow.omni_range = 2.4
	glow.position = Vector3(0, 1.7, 0.5)
	_flash.add_child(glow)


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


func _tick_flash(delta: float) -> void:
	if _flash == null or _flash_active or not is_visible_in_tree():
		return
	_flash_next -= delta
	if _flash_next <= 0.0:
		flash_now()
		_flash_next = randf_range(FLASH_GAP_MIN, FLASH_GAP_MAX)


func _pick_spot() -> int:
	var total := 0
	for s in FLASH_SPOTS:
		total += int(s[2])
	var r := randi() % total
	for i in FLASH_SPOTS.size():
		r -= int(FLASH_SPOTS[i][2])
		if r < 0:
			return i
	return 0


## Mostra o Drifter por exatamente 1 quadro renderizado: o nó fica visível até o
## fim do próximo desenho (`frame_post_draw`) e some. Retorna false se não disparou.
func flash_now(idx := -1) -> bool:
	if _flash == null or _flash_active:
		return false
	if bool(Game.get_setting("fotossensibilidade", false)):
		return false
	var i := idx if idx >= 0 else _pick_spot()
	var spot: Array = FLASH_SPOTS[clampi(i, 0, FLASH_SPOTS.size() - 1)]
	last_flash_spot = clampi(i, 0, FLASH_SPOTS.size() - 1)
	_flash.position = spot[0]
	_flash.rotation.y = deg_to_rad(float(spot[1]))
	_flash.scale = Vector3.ONE * float(spot[3])
	_flash.visible = true
	_flash_active = true
	flash_count += 1
	RenderingServer.frame_post_draw.connect(_end_flash, CONNECT_ONE_SHOT)
	return true


func _end_flash() -> void:
	flash_frames_seen += 1
	_flash_active = false
	if _flash != null:
		_flash.visible = false


## Contrato do vilão: silhueta preta chapada, só os olhos vermelhos acesos.
func _silhouette(model: Node, eye_parent: Node3D) -> void:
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
		eye_parent.add_child(e)
