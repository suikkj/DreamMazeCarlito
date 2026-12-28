class_name Fita02Estatua
extends Fita02Ameaca
## Manequim que só anda quando ninguém olha.
## Quem olha é a câmera: o corpo inteiro dele, com folga, contra o quadro. Só parede de verdade tampa (o andar responde em
## tampa(a, b)); vidro, arara e outro manequim não contam. Na dúvida, ele está sendo visto.
## Um passo só vale se ninguém viu antes NEM veria depois: ele nunca entra em cena andando.

signal flagrado(andou: float)              ## foi visto de novo depois de sair do lugar

const LONGE := 3.3            # m/s
const PERTO := 2.3            # a menos de quatro metros: dá para fugir andando, não dá para parar
const ACORDA := 0.35          # segundos sem ninguém olhando antes do primeiro passo
const NA_FOTO := 9.0          # quem sai na foto fica na foto
const PEGA := 0.74

var modo := "vitrine"         ## vitrine | segue (chega até para_em e não pega) | conta | caca | fim
var para_em := 2.4
var limite := Callable()      ## Vector3 -> bool: até onde este vai (a galeria não entra na loja, a loja não sai)
var visto_agora := true
var foto_ate := -1.0
var _sem := 0.0               # há quanto tempo ninguém olha
var _onde_visto := Vector3.ZERO
var _passada := 0.0
var _vez := 0
var _pose := ""
var _solido: AnimatableBody3D
var _esq: Skeleton3D
var _ossos := PackedInt32Array()
var _emp := 0.0               # há quanto tempo ela empurra
var _lado := 0.0
var _range := 0.0


func preparar(dono: Fita02Andar, qual: int, onde: Vector3, yaw := 0.0) -> Fita02Estatua:
	altura = 1.84
	raio = 0.26
	alcance = PEGA
	bote_perto = 0.40
	montar(dono, "cri_estatua_%d" % qual, onde, yaw)
	_vez = qual * 3
	for mi: MeshInstance3D in corpo.find_children("*", "MeshInstance3D", true, false):
		if mi.name.begins_with("cabeca_foto"):               # quem ficou lá dentro: só a câmera da foto vê
			mi.layers = Fita02Andar.CAMADA_FOTO
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif mi.name.begins_with("cabeca_gesso"):
			mi.layers = Fita02Andar.CAMADA_SO_OLHO
	_esq = corpo.find_children("*", "Skeleton3D", true, false)[0]
	for o: String in ["cabeca", "mao_E", "mao_D", "medio3_E", "medio3_D", "antebraco_E", "antebraco_D", "artelhos_E", "artelhos_D"]:
		if _esq.find_bone(o) >= 0:
			_ossos.append(_esq.find_bone(o))
	# para ela, um manequim parado é um móvel; para a foto e para as outras criaturas, não
	_solido = AnimatableBody3D.new()
	_solido.sync_to_physics = false
	_solido.collision_layer = Fita02Andar.CAMADA_VIDRO
	_solido.collision_mask = 0
	var s := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.23
	c.height = 1.8
	s.shape = c
	s.position.y = 0.92
	_solido.add_child(s)
	add_child(_solido)
	add_to_group("fita02_estatua")
	add_to_group("fita02_flash")
	pose("parado")
	return self


## Põe o corpo numa pose. Não há movimento entre uma e outra: ninguém estava olhando.
func pose(nome: String) -> void:
	if nome == _pose or anim == null or not anim.has_animation(nome):
		return
	_pose = nome
	anim.play(nome, 0.0)
	anim.seek(0.0, true)
	anim.pause()


## Muda de lugar de uma vez (só quando ninguém vê: troca de fase, luz apagada, outro cômodo).
func por(onde: Vector3, yaw: float, como: String, novo_modo: String) -> void:
	global_position = onde
	rotation.y = yaw
	velocity = Vector3.ZERO
	_rota = PackedVector3Array()
	_recalc = 0.0
	_sem = 0.0
	foto_ate = -1.0
	_onde_visto = onde
	modo = novo_modo
	pose(como)
	guardar(false)


## Volta para a vitrine: some daqui e deixa de ocupar lugar.
func guardar(sim := true) -> void:
	visible = not sim
	(_solido.get_child(0) as CollisionShape3D).disabled = sim or main.sem_ameacas      # o robô sem criaturas passa reto


func visto() -> bool:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return true
	var o := cam.global_position
	var lado := cam.global_basis.x
	for h: float in [0.06, 0.5, 0.95, 1.4, 1.8]:
		for s: float in [-0.42, 0.0, 0.42]:
			if _a_vista(cam, o, global_position + Vector3(0, h, 0) + lado * s):
				return true
	for b in _ossos:                                          # braço esticado passa do tronco
		if _a_vista(cam, o, _esq.global_transform * _esq.get_bone_global_pose(b).origin):
			return true
	return false


## O quadro aqui é maior que a tela: 6% e mais um palmo. Cobre o dedo que o osso não conta e o balanço da câmera entre dois tiques.
func _a_vista(cam: Camera3D, o: Vector3, p: Vector3) -> bool:
	var q := cam.global_transform.affine_inverse() * p
	if q.z > -0.03:                                           # atrás da lente: a mão no pescoço não aparece
		return false
	var tela := get_viewport().get_visible_rect().size
	var h := tan(deg_to_rad(cam.fov) * 0.5) * -q.z
	var folga := minf(0.20, -q.z * 0.30)
	if absf(q.y) > h * 1.06 + folga or absf(q.x) > h * tela.x / tela.y * 1.06 + folga:
		return false
	return not andar.tampa(o, p)


## É gesso oco, sem pedestal: se ela empurra, ele arrasta. É a única hora em que se mexe com ela olhando, e quem mexe é ela.
func _empurrada(delta: float) -> bool:
	var v := global_position - (main.player.global_position as Vector3)
	if absf(v.y) > 1.2 or Vector2(v.x, v.z).length() > 0.68 or modo in ["vitrine", "fim"]:
		_emp = 0.0
		_solta(false)
		return false
	var i := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var w: Vector3 = main.player.global_basis * Vector3(i.x, 0, i.y)
	w.y = 0.0
	var n := Vector3(v.x, 0, v.z).normalized()
	if w.length() < 0.2 or w.normalized().dot(n) < 0.30:
		_emp = maxf(0.0, _emp - delta)
		return false
	w = w.normalized()
	if _emp <= 0.0:                                           # cede para o lado em que já está, se couber
		_lado = signf(n.dot(Vector3(-w.z, 0, w.x)))
		_lado = 1.0 if _lado == 0.0 else _lado
	_emp += delta
	if _emp < 0.12:
		return true
	var l := Vector3(-w.z, 0, w.x) * _lado
	if test_move(global_transform, l * 0.22) and not test_move(global_transform, -l * 0.5):
		_lado = -_lado
		l = -l
	var antes := global_position
	velocity = (w * 0.75 + l * 0.95) * 1.15 + Vector3(0, -0.3, 0)
	move_and_slide()
	if _emp > 1.6 and global_position.distance_to(antes) < delta * 0.2:      # sem ter para onde ir: ela passa espremida
		_solta(true)
	_range -= delta
	if _range <= 0.0:
		_range = randf_range(0.7, 1.1)
		falar("maneq_range", -10.0, randf_range(0.9, 1.1))
	return true


func _solta(sim: bool) -> void:
	_solido.collision_layer = 0 if sim else Fita02Andar.CAMADA_VIDRO


func agir(delta: float) -> void:
	if _empurrada(delta):
		_onde_visto = global_position
		_sem = 0.0
		return
	visto_agora = visto()
	var j: Vector3 = main.player.global_position
	var d := Vector2(j.x - global_position.x, j.z - global_position.z).length()
	var mesmo_piso := absf(j.y - global_position.y) < 1.6
	if visto_agora:
		if _sem > 0.0:
			var m := global_position.distance_to(_onde_visto)
			_voz.stop()
			if m > 0.4 and d < 14.0:
				falar("maneq_trava", -9.0, randf_range(0.92, 1.08))
			_onde_visto = global_position
			if m > 0.8:
				flagrado.emit(m)
		_sem = 0.0
		if modo == "caca" and mesmo_piso and d < 5.0:
			main.ameaca(0.30)
		return
	_sem += delta
	if not modo in ["segue", "caca"] or not mesmo_piso or _sem < ACORDA:
		return
	if modo == "caca":
		main.ameaca(clampf(1.0 - d / 10.0, 0.0, 0.92))
	if float(main.relogio) < foto_ate:
		return
	if modo == "caca" and d < PEGA and _livre_entre(global_position + Vector3(0, 1, 0), j + Vector3(0, 1, 0)):
		main.capturar(frase, depois, self)
		return
	var era := global_transform
	var era_pose := _pose
	var folga := para_em if modo == "segue" else 0.45
	if d > folga and (not limite.is_valid() or limite.call(j)):
		ir_ate(j, lerpf(PERTO, LONGE, smoothstep(2.5, 5.5, d)), delta, folga)
		if _aperta(era.origin):
			global_position = era.origin
	if d < 7.0:
		olhar_para(j)
	else:
		rotation.y = atan2(global_position.x - era.origin.x, global_position.z - era.origin.z) if global_position.distance_to(era.origin) > 0.002 else rotation.y
	var andou := global_position.distance_to(era.origin)
	_passada += andou
	if _passada > 0.66:
		_passada = 0.0
		_vez += 1
	pose(_que_pose(d))
	if visto():                                               # entraria em cena: fica onde ninguém via
		global_transform = era
		pose(era_pose)
		velocity = Vector3.ZERO
		return
	if _passada == 0.0 and andou > 0.0:
		falar("maneq_passo_%d" % (1 + randi() % 3), -3.0 if d > 3.0 else -7.0, randf_range(0.93, 1.07))


func _que_pose(d: float) -> String:
	if d < 1.5:
		return ["gola", "rosto"][_vez % 2]
	if d < 4.2:
		return ["alcanca_1", "alcanca_2"][_vez % 2]
	return ["passo_1", "passo_2", "passo_3"][_vez % 3]


## Dois no mesmo lugar tampariam o corredor: quem está atrás espera.
func _aperta(antes: Vector3) -> bool:
	for n: Node in get_tree().get_nodes_in_group("fita02_estatua"):
		var o := n as Fita02Estatua
		if o != self and o.visible and o.global_position.distance_to(global_position) < 1.15 and o.global_position.distance_to(global_position) < o.global_position.distance_to(antes):
			return true
	return false


func ao_flash(o: Vector3, dir: Vector3) -> void:
	var p := global_position + Vector3(0, 1.3, 0)
	if not visible or p.distance_to(o) > 16.0 or dir.angle_to(p - o) > deg_to_rad(33.0) or andar.tampa(o, p):
		return
	foto_ate = float(main.relogio) + NA_FOTO
	andar.manequim_na_foto(self, p.distance_to(o))


func rosto() -> Vector3:
	return _esq.global_transform * _esq.get_bone_global_pose(_esq.find_bone("cabeca")).origin + Vector3(0, 0.03, 0)


## O bote dele não tem movimento: três imagens paradas, e a fita pula entre uma e outra. [pose, metros da lente, segundos, inclinação]
func quadros_do_bote() -> Array:
	return [["alcanca_1", 1.25, 0.34, 0.0], ["gola", 0.72, 0.34, 0.05], ["rosto", 0.44, 0.46, -0.12]]
