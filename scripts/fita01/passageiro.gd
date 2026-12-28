class_name Fita01Passageiro
extends Node3D
## Alguém que o olho não vê e a fita vê. O corpo é uma função do tempo: em(u) o põe onde ele estava u segundos depois de sair.
## Na imagem é um vulto: escuro, com as linhas da gravação falhando. Nenhum rosto aparece.

var rota := PackedVector3Array()
var vel := 1.25
var para_em := -1.0                   # metros da rota em que ele para...
var para_seg := 0.0                   # ...por quanto tempo...
var encara := false                   # ...olhando para a lente
var fica := ""                        # não anda: só faz este gesto (parado), ou fica sentado num "banco" (o nó é o meio do assento)
var total := 0.0
var _acum := PackedFloat32Array()
var _ap: AnimationPlayer
var _es: Skeleton3D
var _cab := -1
var _corpo: Node3D
var _acertou := false
var _malhas: Array[MeshInstance3D] = []


static func criar(dono: Node3D, boneco: String, esc := 1.0) -> Fita01Passageiro:
	var p := Fita01Passageiro.new()
	dono.add_child(p)
	var n := Fita02Andar.cena("cri_" + boneco).instantiate() as Node3D
	n.scale = Vector3.ONE * esc
	p.add_child(n)
	p._corpo = n
	var m := Fita02Andar.com_shader("res://shaders/fita01/vulto.gdshader")
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = m
		mi.layers = Fita01Fita.CAMADA
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p._malhas.append(mi)
	p._ap = n.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if p._ap != null:
		p._ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for e: Skeleton3D in n.find_children("*", "Skeleton3D", true, false):
		p._es = e
	p._cab = p._es.find_bone("cabeca") if p._es != null else -1
	p.visible = false
	return p


## Acessório preso a um osso (fone, bolsa): continua só na fita.
func vestir(osso: String, malha: Mesh, onde: Transform3D) -> void:
	if _es == null or _es.find_bone(osso) < 0:
		return
	var b := BoneAttachment3D.new()
	b.bone_name = osso
	_es.add_child(b)
	var mi := MeshInstance3D.new()
	mi.mesh = malha
	mi.transform = onde
	mi.material_override = _malhas[0].material_override
	mi.layers = Fita01Fita.CAMADA
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.add_child(mi)
	_malhas.append(mi)


func andar_por(pontos: PackedVector3Array) -> void:
	rota = pontos
	_acum = PackedFloat32Array([0.0])
	for i in range(1, pontos.size()):
		_acum.append(_acum[-1] + pontos[i].distance_to(pontos[i - 1]))
	total = _acum[-1]


## Segundos que ele leva do começo ao fim da rota.
func dura() -> float:
	return total / vel + para_seg


## Põe no segundo u. Devolve se está em cena.
func em(u: float, olho: Vector3) -> bool:
	if fica != "":
		visible = true
		if fica == "banco":
			_no_banco(u, olho)
		else:
			_gesto(fica, u)
			if encara:
				_cabeca(olho, 1.0)
		_vida(1.0)
		return true
	visible = u >= 0.0 and u <= dura()
	if not visible:
		return false
	var parado := false
	var s := u * vel
	if para_em >= 0.0 and s > para_em:
		if u < para_em / vel + para_seg:
			parado = true
			s = para_em
		else:
			s -= para_seg * vel
	var i := 1
	while i < _acum.size() - 1 and _acum[i] < s:
		i += 1
	var k := clampf((s - _acum[i - 1]) / maxf(0.001, _acum[i] - _acum[i - 1]), 0.0, 1.0)
	position = rota[i - 1].lerp(rota[i], k)
	# a virada começa antes da quina: ninguém dobra o corpo num quadro só
	var d := (rota[i] - rota[i - 1]).normalized()
	if i < rota.size() - 1:
		var falta := _acum[i] - s
		if falta < 0.6:
			d = d.slerp((rota[i + 1] - rota[i]).normalized(), 0.5 * (1.0 - falta / 0.6))
	if i > 1 and s - _acum[i - 1] < 0.6:
		d = (rota[i - 1] - rota[i - 2]).normalized().slerp(d, 0.5 + 0.5 * (s - _acum[i - 1]) / 0.6)
	var yaw := atan2(d.x, d.z)
	if parado:
		var q := u - para_em / vel
		_gesto("parado", u)
		if encara:
			var l := olho - global_position
			var falta_yaw := wrapf(atan2(l.x, l.z) - yaw, -PI, PI)
			var volta := smoothstep(0.35, 1.3, q) * (1.0 - smoothstep(para_seg - 0.45, para_seg, q))
			yaw += clampf(falta_yaw, -1.1, 1.1) * volta * 0.55          # o tronco vai metade; a cabeça faz o resto
			rotation.y = yaw
			_cabeca(olho, volta)
			_vida(minf(u, dura() - u) * 3.0)
			return true
	else:
		_gesto("andar", s / 1.30 * _ap.get_animation("andar").length if _ap != null and _ap.has_animation("andar") else 0.0)
	rotation.y = yaw
	_vida(minf(u, dura() - u) * 3.0)
	return true


func _gesto(nome: String, t: float) -> void:
	if _ap == null or not _ap.has_animation(nome):
		return
	if _ap.current_animation != nome:
		_ap.play(nome, 0.0)
	_ap.seek(fposmod(t, _ap.get_animation(nome).length), true)


## Sentado de verdade: o quadril encosta no assento, as pernas dobram, as mãos ficam no colo.
func _no_banco(u: float, olho: Vector3) -> void:
	_es.reset_bone_poses()
	_gesto("parado", u * 0.35)
	if not _acertou:
		_acertou = true
		var q := _es.global_transform * _es.get_bone_global_pose(_es.find_bone("quadril"))
		_corpo.position += Vector3(0, 0.10, 0) - to_local(q.origin)
	for l: Array in [["E", 1.0], ["D", -1.0]]:
		var s: float = l[1]
		_gira("coxa_" + l[0], Vector3(1, 0, 0), -82.0)
		_gira("coxa_" + l[0], Vector3(0, 1, 0), 5.0 * s)
		_gira("canela_" + l[0], Vector3(1, 0, 0), 80.0)
		_gira("braco_" + l[0], Vector3(0, 0, 1), -13.0 * s)
		_gira("braco_" + l[0], Vector3(1, 0, 0), -26.0)
		_gira("antebraco_" + l[0], Vector3(1, 0, 0), -44.0)
		_gira("antebraco_" + l[0], Vector3(0, 1, 0), -30.0 * s)
	if encara:
		_cabeca(olho, 1.0)


## Gira um osso em torno dele mesmo, num eixo do corpo (graus).
func _gira(osso: String, eixo: Vector3, graus: float) -> void:
	var i := _es.find_bone(osso)
	if i < 0:
		return
	var g := _es.global_transform * _es.get_bone_global_pose(i)
	var giro := Basis((global_basis * eixo).normalized(), deg_to_rad(graus))
	_es.set_bone_global_pose(i, _es.global_transform.affine_inverse() * Transform3D(giro * g.basis, g.origin))


## O rosto acha a lente (o osso da cabeça gira por cima do gesto).
func _cabeca(olho: Vector3, quanto: float) -> void:
	if _cab < 0 or quanto <= 0.0:
		return
	var g := _es.global_transform * _es.get_bone_global_pose(_cab)
	var frente := global_basis.z.normalized()
	var para := (olho - g.origin).normalized()
	var eixo := frente.cross(para)
	if eixo.length() < 0.001:
		return
	var ang := clampf(frente.angle_to(para), 0.0, 1.35) * quanto
	var giro := Basis(eixo.normalized(), ang)
	var novo := Transform3D(giro * g.basis, g.origin)
	_es.set_bone_global_pose(_cab, _es.global_transform.affine_inverse() * novo)


func _vida(v: float) -> void:
	for mi in _malhas:
		mi.set_instance_shader_parameter("vida", clampf(v, 0.0, 1.0))


func peito() -> Vector3:
	return global_position + Vector3(0, 0.42 if fica == "banco" else 1.15, 0)
