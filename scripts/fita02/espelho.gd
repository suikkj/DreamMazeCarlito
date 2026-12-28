class_name Fita02Espelhos
extends Node3D
## Espelhos planos de verdade. Cada espelho tem câmera própria colada no vidro (tronco de visão recortado
## pelo retângulo), mas só os que mais aparecem na tela recebem uma: os outros usam a sonda do lugar.
## O espelho vê duas camadas que o olho não vê: CAMADA_ESPELHO (o Mascote e a própria Oribela).
##
##   var es := Fita02Espelhos.new(); add_child(es)
##   es.por(Vector3(x, y, z) (centro), yaw (0 = de frente para +Z), Vector2(larg, alt))
##   es.oribela()            # corpo da jogadora, só no reflexo

const CAMADA_ESPELHO := 1 << 12
const VAGAS := 5                       ## câmeras ao mesmo tempo
const PX := 620                        ## altura do reflexo em pixels
const LONGE := 18.0                    ## além disso, sonda

class Vidro:
	var mi: MeshInstance3D
	var mat: ShaderMaterial
	var t: Transform3D                 # x = direita de quem olha, y = cima, z = para fora do vidro
	var tam: Vector2
	var vaga := -1

var vidros: Array[Vidro] = []
var _sv: Array[SubViewport] = []
var _cam: Array[Camera3D] = []
var _dono: Array = []                  # vidro em cada vaga
var _corpo: Fita02Atriz
var _t := 0.0
var ativo := true
var boneco: Node3D                     ## quem mais aparece nos reflexos calculados (o Mascote)
var _fig: Image
var _fig_tx: ImageTexture


func _ready() -> void:
	for i in VAGAS:
		var sv := SubViewport.new()
		sv.size = Vector2i(PX, PX)
		sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
		sv.positional_shadow_atlas_size = 0
		sv.msaa_3d = Viewport.MSAA_DISABLED
		add_child(sv)
		var c := Camera3D.new()
		c.cull_mask = 1 | CAMADA_ESPELHO
		c.far = 34.0
		sv.add_child(c)
		c.current = true
		_sv.append(sv)
		_cam.append(c)
		_dono.append(null)


func por(em: Vector3, yaw: float, tam: Vector2, o := {}) -> Vidro:
	var v := Vidro.new()
	v.tam = tam
	v.t = Transform3D(Basis(Vector3.UP, yaw), em)
	v.mi = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = tam
	v.mi.mesh = q
	v.mat = ShaderMaterial.new()
	v.mat.shader = load("res://shaders/fita02/espelho.gdshader")
	v.mat.set_shader_parameter("tam", tam)
	for k: String in o:
		v.mat.set_shader_parameter(k, o[k])
	v.mi.material_override = v.mat
	v.mi.transform = v.t
	v.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	v.mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(v.mi)
	vidros.append(v)
	return v


## Casa dos espelhos: vidro sem câmera calcula o labirinto no próprio shader, com os espelhos se refletindo entre si.
## d = {mapa: Array de linhas ("#" = bloco), canto: Vector2, cel, alt, teto, luzes: Array[OmniLight3D], neon: [3 cores], mais: {parâmetros do shader}}
func labirinto(d: Dictionary) -> void:
	var li: Array = d.mapa
	var n := Vector2i(int(d.colunas), li.size())
	var im := Image.create(n.x, n.y, false, Image.FORMAT_R8)
	for y in n.y:
		for x in n.x:
			im.set_pixel(x, y, Color.WHITE if li[y][x] == "#" else Color.BLACK)
	_fig = Image.create(4, 1, false, Image.FORMAT_RGBAF)
	_fig_tx = ImageTexture.create_from_image(_fig)
	var ps := PackedVector4Array()
	var cs := PackedVector3Array()
	for l: OmniLight3D in d.luzes:
		var c := l.light_color.srgb_to_linear() * l.light_energy
		ps.append(Vector4(l.position.x, l.position.y, l.position.z, l.omni_range))
		cs.append(Vector3(c.r, c.g, c.b))
	var ne := PackedVector3Array()
	for c: Color in d.neon:
		var k := c.srgb_to_linear() * float(d.get("neon_forca", 2.8))
		ne.append(Vector3(k.r, k.g, k.b))
	var p := {"traca": true, "mapa": ImageTexture.create_from_image(im), "figuras": _fig_tx, "grade": Vector4(d.canto.x, d.canto.y, d.cel, d.alt), "n_cel": n, "teto_y": d.teto,
		"n_luz": ps.size(), "luzes": ps, "cores": cs, "neon": ne}
	p.merge(d.get("mais", {}))
	for v in vidros:
		for k: String in p:
			v.mat.set_shader_parameter(k, p[k])


func _por_figuras() -> void:
	var o := Vector3.ZERO
	var vis := boneco != null and boneco.visible
	if vis:
		o = boneco.global_position
	_fig.set_pixel(0, 0, Color(o.x, o.y, o.z, 1.0 if vis else 0.0))
	_fig.set_pixel(1, 0, Color(boneco.global_rotation.y if vis else 0.0, 0, 0, 0))
	vis = _corpo != null and _corpo.visible
	o = _corpo.global_position if vis else Vector3.ZERO
	_fig.set_pixel(2, 0, Color(o.x, o.y, o.z, 1.0 if vis else 0.0))
	_fig.set_pixel(3, 0, Color(_corpo.global_rotation.y if vis else 0.0, 0, 0, 0))
	_fig_tx.update(_fig)


## A Oribela no espelho: a única vez que ela se vê na fita.
func oribela() -> void:
	_corpo = Fita02Atriz.criar("oribela")
	add_child(_corpo)
	so_no_espelho(_corpo)
	_corpo.fazer("filma", 0.0)


static func so_no_espelho(n: Node, tambem_foto := false) -> void:
	for mi: VisualInstance3D in n.find_children("*", "VisualInstance3D", true, false):
		mi.layers = CAMADA_ESPELHO | (Fita02Andar.CAMADA_FOTO if tambem_foto else 0)


func _process(delta: float) -> void:
	_t -= delta
	var vp := get_viewport()
	var cam := vp.get_camera_3d() if vp != null else null
	if cam == null or not ativo or DisplayServer.get_name() == "headless":
		return
	_mexer_corpo(cam)
	if _fig_tx != null:
		_por_figuras()
	if _t <= 0.0:
		_t = 0.12
		_escolher(cam)
	for i in VAGAS:
		if _dono[i] != null:
			_mirar(i, _dono[i], cam)


func _mexer_corpo(cam: Camera3D) -> void:
	if _corpo == null:
		return
	var p := cam.get_parent()
	while p != null and not p is CharacterBody3D:
		p = p.get_parent()
	_corpo.visible = p != null
	if p == null:
		return
	var j := p as CharacterBody3D
	_corpo.global_position = _corpo.get_parent().global_transform * _corpo.get_parent().global_transform.affine_inverse() * j.global_position
	_corpo.global_rotation = Vector3(0, atan2(-cam.global_basis.z.x, -cam.global_basis.z.z), 0)
	var v := Vector2(j.velocity.x, j.velocity.z).length()
	var qual := "filma" if v < 0.35 else ("andar_filma" if v < 2.9 else "correr_filma")
	if _corpo.anim != null:
		if _corpo.anim.current_animation != qual:
			_corpo.fazer(qual, 0.22)
		_corpo.anim.speed_scale = clampf(v / float(Fita02Atriz.ANDA[qual]), 0.5, 1.6) if qual != "filma" else 1.0


func _escolher(cam: Camera3D) -> void:
	var olho := cam.global_position
	var lista := []
	for v in vidros:
		if not v.mi.is_visible_in_tree():
			continue
		var l := (v.mi.global_transform.affine_inverse() * olho)
		if l.z < 0.03:
			continue
		var perto := Vector3(clampf(l.x, -v.tam.x * 0.5, v.tam.x * 0.5), clampf(l.y, -v.tam.y * 0.5, v.tam.y * 0.5), 0.0)
		var d := l.distance_to(perto)
		if d > LONGE:
			continue
		var ve := false
		for a: Vector2 in [Vector2.ZERO, Vector2(-0.45, 0), Vector2(0.45, 0), Vector2(-0.45, 0.4), Vector2(0.45, 0.4), Vector2(-0.45, -0.4), Vector2(0.45, -0.4)]:
			if cam.is_position_in_frustum(v.mi.global_transform * Vector3(a.x * v.tam.x, a.y * v.tam.y, 0)):
				ve = true
				break
		if not ve and not cam.is_position_in_frustum(v.mi.global_transform * perto):
			continue
		var peso := v.tam.x * v.tam.y * (l.z / maxf(d, 0.05)) / (d * d + 0.6)
		if v.vaga >= 0:
			peso *= 1.35               # quem já tem câmera segura a vaga (não pisca)
		lista.append([peso, v])
	lista.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var querem := []
	for k in mini(VAGAS, lista.size()):
		querem.append(lista[k][1])
	for i in VAGAS:
		if _dono[i] != null and not _dono[i] in querem:
			_dono[i].vaga = -1
			_dono[i].mat.set_shader_parameter("vivo", 0.0)
			_dono[i] = null
			_sv[i].render_target_update_mode = SubViewport.UPDATE_DISABLED
	for v: Vidro in querem:
		if v.vaga >= 0:
			continue
		var i := _dono.find(null)
		if i < 0:
			break
		_dono[i] = v
		v.vaga = i
		_sv[i].size = Vector2i(clampi(int(PX * v.tam.x / v.tam.y), 64, 1500), PX)
		v.mat.set_shader_parameter("reflexo", _sv[i].get_texture())
		v.mat.set_shader_parameter("vivo", 1.0)
		_sv[i].render_target_update_mode = SubViewport.UPDATE_ALWAYS


## Câmera atrás do vidro, no lugar do olho refletido, com a janela exatamente no retângulo do espelho.
func _mirar(i: int, v: Vidro, cam: Camera3D) -> void:
	var g := v.mi.global_transform
	var l := g.affine_inverse() * cam.global_position
	var z := maxf(l.z, 0.06)
	var c := _cam[i]
	c.global_transform = Transform3D(Basis(-g.basis.x, g.basis.y, -g.basis.z), g * Vector3(l.x, l.y, -z))
	c.set_frustum(v.tam.y, Vector2(l.x, -l.y), z, c.far + z)


## O jogador está vendo, em algum espelho, este ponto do mundo?
func mostra(p: Vector3, folga := 0.0) -> bool:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return false
	for v in vidros:
		var inv := v.mi.global_transform.affine_inverse()
		var a := inv * cam.global_position
		var b := inv * p
		if a.z < 0.03 or b.z < 0.03 or a.z > LONGE:
			continue
		var r := Vector3(b.x, b.y, -b.z)
		var k := a.z / (a.z + b.z)
		var q := a.lerp(r, k)
		if absf(q.x) > v.tam.x * 0.5 - folga or absf(q.y) > v.tam.y * 0.5 - folga:
			continue
		var no_vidro := v.mi.global_transform * Vector3(q.x, q.y, 0.0)
		if not cam.is_position_in_frustum(no_vidro):
			continue
		var esp := get_world_3d().direct_space_state
		var fora := v.mi.global_basis.z * 0.05
		if esp.intersect_ray(PhysicsRayQueryParameters3D.create(cam.global_position, no_vidro + fora, 1)).is_empty() and esp.intersect_ray(PhysicsRayQueryParameters3D.create(no_vidro + fora, p, 1)).is_empty():
			return true
	return false
