class_name Fita02Ameaca
extends CharacterBody3D
## Base das criaturas da Fita 02. O andar cria, chama montar() e sobrescreve agir(delta), que só roda quando
## o jogo está valendo (sem janela aberta, sem troca de andar, sem --sem-ameacas). O modelo olha para +Z.
##
##   var g := MinhaCriatura.new();  g.montar(self, "cri_salvavidas", Vector3(0, 0, -8));
## Ajudantes: ir_ate(), olhar_para(), ve_jogador(), sendo_vista(), distancia(), pegar_se_perto(), animar().

const GESTOS := ["pega", "abraco", "aponta", "vira", "encara", "apita", "grava", "montado"]     # tocam uma vez só

var andar: Fita02Andar
var main: Node
var corpo: Node3D
var anim: AnimationPlayer
var casa := Vector3.ZERO
var ativa := true
var frase := ""                 # aparece na tela preta quando captura
var depois := ""                # fala da Oribela ao voltar
var alcance := 1.15
var bote_perto := 0.50         # na captura, a que distância da lente o rosto para
var raio := 0.3
var altura := 1.8
var flutua := false             # true = ignora gravidade (o andar cuida do y)
var som_passo := ""             # prefixo: "mascote_passo" toca mascote_passo_1..3
var passo_m := 1.1              # metros por passo
var _rota := PackedVector3Array()
var _i := 0
var _recalc := 0.0
var _alvo := Vector3.INF
var _andou := 0.0
var _voz: AudioStreamPlayer3D
var _preso := 0.0


func montar(dono: Fita02Andar, modelo: String, onde: Vector3, yaw := 0.0, alt := 0.0) -> void:
	andar = dono
	main = dono.main
	casa = onde
	collision_layer = 16
	collision_mask = 1
	var s := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = raio
	c.height = altura
	s.shape = c
	s.position.y = altura * 0.5
	add_child(s)
	corpo = Node3D.new()
	add_child(corpo)
	var pc := Fita02Andar.cena(modelo)
	if pc != null:
		var n := pc.instantiate() as Node3D
		corpo.add_child(n)
		if alt > 0.0:
			n.scale *= alt / maxf(Fita02Andar.caixa_de(n).size.y, 0.01)
		anim = n.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if anim != null:
			for a: String in anim.get_animation_list():
				if not a in GESTOS:
					anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	_voz = AudioStreamPlayer3D.new()
	_voz.bus = &"Creature"
	_voz.unit_size = 4.0
	_voz.max_distance = 34.0
	_voz.position.y = altura * 0.8
	add_child(_voz)
	position = onde
	rotation.y = yaw
	dono.add_child(self)
	add_to_group("fita02_ameaca")
	animar("parado")


## Sobrescreva. Regra da criatura, um quadro de física.
func agir(_delta: float) -> void:
	pass


func _physics_process(delta: float) -> void:
	if not ativa or not visible or main.sem_ameacas or not main.livre():
		return
	agir(delta)


## Anda pela malha de navegação. Devolve true quando chegou.
func ir_ate(para: Vector3, vel: float, delta: float, folga := 0.5) -> bool:
	var falta := para - global_position
	falta.y = 0.0
	if falta.length() <= folga:
		velocity = Vector3.ZERO
		return true
	_recalc -= delta
	if _recalc <= 0.0 or _alvo.distance_to(para) > 1.0:
		_recalc = 0.35
		_alvo = para
		_rota = andar.caminho(global_position, para)
		_i = 1
	var ponto := para
	if _rota.size() > 1:
		while _i < _rota.size() - 1 and Vector2(_rota[_i].x - global_position.x, _rota[_i].z - global_position.z).length() < 0.35:
			_i += 1
		ponto = _rota[mini(_i, _rota.size() - 1)]
	var v := ponto - global_position
	v.y = 0.0
	if v.length() < 0.05:
		return false
	v = v.normalized()
	olhar_para(global_position + v, delta, 7.0)
	velocity.x = v.x * vel
	velocity.z = v.z * vel
	if not flutua:
		velocity.y = -0.3 if is_on_floor() else velocity.y - 19.0 * delta
	var antes := global_position
	move_and_slide()
	PlayerCharacter.solta_da_quina(self, antes, v * vel, delta)
	var m := Vector2(global_position.x - antes.x, global_position.z - antes.z).length()
	_andou += m
	_preso = _preso + delta if m < vel * delta * 0.2 else 0.0
	if _preso > 1.2 and _rota.size() > 1:      # enroscou: pula para a rota
		_preso = 0.0
		global_position = _rota[mini(_i, _rota.size() - 1)] + Vector3(0, 0.05, 0)
	if som_passo != "" and _andou > passo_m:
		_andou = 0.0
		falar("%s_%d" % [som_passo, 1 + randi() % 3], -4.0, randf_range(0.93, 1.07))
	return false


func parar(delta: float) -> void:
	velocity = Vector3(0, -0.3 if is_on_floor() or flutua else velocity.y - 19.0 * delta, 0)
	if not flutua:
		move_and_slide()


func olhar_para(p: Vector3, delta := 1.0, rapidez := 1000.0) -> void:
	var v := p - global_position
	if Vector2(v.x, v.z).length() < 0.01:
		return
	rotation.y = lerp_angle(rotation.y, atan2(v.x, v.z), minf(1.0, rapidez * delta))


func animar(nome: String, vel := 1.0, mistura := 0.25) -> void:
	if anim == null or not anim.has_animation(nome):
		return
	if anim.current_animation != nome:
		anim.play(nome, mistura)
	anim.speed_scale = vel


func falar(som: String, db := -4.0, tom := 1.0) -> void:
	var s := Fita02Som.fluxo(som)
	if s == null:
		return
	_voz.stream = s
	_voz.volume_db = db
	_voz.pitch_scale = tom
	_voz.play()


func distancia() -> float:
	return global_position.distance_to(main.player.global_position)


func _livre_entre(a: Vector3, b: Vector3) -> bool:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1)).is_empty()


## A criatura enxerga o jogador? (cone à frente + parede)
func ve_jogador(ate: float, meio_angulo := 60.0) -> bool:
	var olho := global_position + Vector3(0, altura * 0.88, 0)
	var cab: Vector3 = main.player.camera.global_position
	var v := cab - olho
	if v.length() > ate:
		return false
	var frente := global_basis.z
	if rad_to_deg(Vector3(frente.x, 0, frente.z).angle_to(Vector3(v.x, 0, v.z))) > meio_angulo:
		return false
	return _livre_entre(olho, cab)


## O jogador está vendo a criatura agora? (câmera + parede)
func sendo_vista(ate := 60.0) -> bool:
	var cam := get_viewport().get_camera_3d()
	if cam == null or distancia() > ate:
		return false
	for h: float in [0.92, 0.5, 0.1]:
		var p := global_position + Vector3(0, altura * h, 0)
		if cam.is_position_in_frustum(p) and _livre_entre(cam.global_position, p):
			return true
	return false


## Aperta o coração do HUD e captura se encostar. Devolve true se pegou.
func pegar_se_perto(medo_de := 9.0) -> bool:
	var d := distancia()
	if d < medo_de:
		main.ameaca(1.0 - d / medo_de)
	var dy := absf(global_position.y - main.player.global_position.y)
	if d < alcance and dy < 1.6 and _livre_entre(global_position + Vector3(0, 1.0, 0), main.player.global_position + Vector3(0, 1.0, 0)):
		main.capturar(frase, depois, self)
		return true
	return false


func voltar_para_casa() -> void:
	global_position = casa
	velocity = Vector3.ZERO
	_rota = PackedVector3Array()
	_recalc = 0.0
