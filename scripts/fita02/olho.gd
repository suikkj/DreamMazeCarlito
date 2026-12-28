class_name Fita02Olho
extends Node3D
## Primeira pessoa dirigida: os olhos dela numa cena. Cada medida (lugar, ponto que olha, tombo, foco, pálpebra) persegue o que foi
## pedido com amortecimento, então trocar de ideia no meio do movimento não dá tranco. O fôlego entra por cima.
##   var o := Fita02Olho.criar(main)          começa onde a câmera do jogador está
##   o.olha(ponto, 0.6) · o.vai(lugar, 1.4) · o.tomba(12.0, 0.8) · o.foco(0.6, 1.0) · o.palpebra(0.0, 0.2) · o.pisca()
##   await o.entrega()                        devolve o controle, com o corpo dela já naquele lugar

const VEU := """shader_type canvas_item;
uniform float abre : hint_range(0.0, 1.2) = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float beira = abre * 1.32 * sqrt(max(0.0, 1.0 - p.x * p.x * 0.42));      // a fresta é um olho: larga no meio, fina nos cantos
	float cima = beira - (-p.y), baixo = beira * 0.92 - p.y;
	float a = 1.0 - smoothstep(-0.02, 0.16 + 0.10 * abre, min(cima, baixo));
	COLOR = vec4(vec3(0.004, 0.002, 0.002), a);
}
"""

var main: Node
var cam: Camera3D
var folego := 1.0                        # 0 = prende o ar, 1 = calma, 3 = assustada
var _fecha: ColorRect
var _camada: CanvasLayer
var _q := {}                             # nome -> [agora, velocidade, alvo, segundos]
var _t := 0.0
var _f := 1.0


static func criar(dono: Node) -> Fita02Olho:
	var o := Fita02Olho.new()
	o.main = dono
	dono.add_child(o)
	var c: Camera3D = dono.player.camera
	o.cam = Camera3D.new()
	o.cam.fov = c.fov
	o.cam.near = 0.03
	o.cam.far = c.far
	o.cam.cull_mask = c.cull_mask
	var at := CameraAttributesPractical.new()
	at.dof_blur_far_distance = 0.02
	at.dof_blur_far_transition = 0.4
	o.cam.attributes = at
	o.add_child(o.cam)
	o._camada = CanvasLayer.new()
	o._camada.layer = 1
	o.add_child(o._camada)
	o._fecha = ColorRect.new()
	o._fecha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o._fecha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = VEU
	o._fecha.material = m
	o._camada.add_child(o._fecha)
	var p := c.global_position
	o._q = {"p": [p, Vector3.ZERO, p, 1.0], "o": [p - c.global_basis.z * 2.0, Vector3.ZERO, p - c.global_basis.z * 2.0, 1.0], "r": [0.0, 0.0, 0.0, 1.0], "b": [0.0, 0.0, 0.0, 1.0], "v": [1.0, 0.0, 1.0, 1.0], "z": [c.fov, 0.0, c.fov, 1.0]}
	o._por()
	o.cam.make_current()
	return o


func _pede(k: String, v: Variant, seg: float) -> void:
	_q[k][2] = v
	_q[k][3] = maxf(seg, 0.001)
	if seg <= 0.0:
		_q[k][0] = v
		_q[k][1] = v * 0.0
		_por()


func vai(lugar: Vector3, seg := 1.2) -> void:
	_pede("p", lugar, seg)


func olha(ponto: Vector3, seg := 0.7) -> void:
	_pede("o", ponto, seg)


func tomba(graus: float, seg := 0.9) -> void:
	_pede("r", graus, seg)


## 0 = nítido, 1 = quem acabou de acordar.
func foco(b: float, seg := 1.0) -> void:
	_pede("b", b, seg)


## 1 = aberta, 0 = fechada.
func palpebra(v: float, seg := 0.25) -> void:
	_pede("v", v, seg)


func fov(v: float, seg := 1.0) -> void:
	_pede("z", v, seg)


func pisca(fechada := 0.06) -> void:
	palpebra(0.0, 0.10)
	await espera(0.12 + fechada)
	palpebra(1.05, 0.22)


func espera(seg: float) -> void:
	var fim := _t + seg
	while _t < fim and is_inside_tree():
		await get_tree().process_frame


## Amortecido: chega perto em `seg`, sem passar do ponto e sem tranco quando o alvo muda.
func _persegue(e: Array, dt: float) -> void:
	var om := 5.2 / float(e[3])
	var x := om * dt
	var ex := 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x)
	var falta: Variant = e[0] - e[2]
	var tmp: Variant = (e[1] + falta * om) * dt
	e[1] = (e[1] - tmp * om) * ex
	e[0] = e[2] + (falta + tmp) * ex


func _process(delta: float) -> void:
	_t += delta
	_f = lerpf(_f, folego, 1.0 - exp(-delta * 1.6))
	for k: String in _q:
		_persegue(_q[k], minf(delta, 0.05))
	_por()


func _por() -> void:
	var p: Vector3 = _q["p"][0]
	var o: Vector3 = _q["o"][0]
	var r := 1.15 + 0.55 * _f                                       # quem se assusta respira mais depressa
	p += Vector3(0.0022 * sin(_t * 0.83), 0.0055 * _f * sin(_t * r), 0.0)
	var d := o - p
	if d.length() < 0.01:
		d = Vector3(0, 0, -1)
	var b := Basis.looking_at(d.normalized(), Vector3.UP if absf(d.normalized().y) < 0.985 else Vector3(1, 0, 0))
	var t := Vector3(0.0042 * sin(_t * r + 0.6) + 0.0016 * sin(_t * 2.7), 0.0038 * sin(_t * 0.61) + 0.0014 * sin(_t * 3.3 + 1.0), 0.0045 * sin(_t * 0.47 + 2.0)) * (0.6 + 0.4 * _f)
	cam.global_transform = Transform3D(b * Basis.from_euler(t) * Basis(Vector3.BACK, deg_to_rad(_q["r"][0])), p)
	cam.fov = _q["z"][0]
	var f: float = _q["b"][0]
	var at := cam.attributes as CameraAttributesPractical
	at.dof_blur_far_enabled = f > 0.02
	at.dof_blur_amount = 0.20 * f
	(_fecha.material as ShaderMaterial).set_shader_parameter("abre", maxf(0.0, _q["v"][0]))
	_fecha.visible = float(_q["v"][0]) < 1.0


## Olha para onde a câmera dela vai ficar, põe o corpo ali e devolve o controle.
func entrega(seg := 0.7) -> void:
	var p: Vector3 = _q["p"][2]
	var d: Vector3 = (_q["o"][2] as Vector3) - p
	var j: PlayerCharacter = main.player
	var yaw := atan2(-d.x, -d.z)
	j.teleport(Vector3(p.x, j.global_position.y, p.z), yaw)
	j.set_pitch(clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.2, 1.2))
	await get_tree().physics_frame
	await get_tree().physics_frame
	folego = 0.4
	var c: Transform3D = j.camera.global_transform
	vai(c.origin, seg)
	olha(c.origin - c.basis.z * d.length(), seg)
	tomba(0.0, seg)
	foco(0.0, seg)
	palpebra(1.05, minf(seg, 0.25))
	fov(j.camera.fov, seg)
	await espera(seg * 1.25)
	j.camera.make_current()
	queue_free()
