class_name Fita01Ventilador
extends Node3D
## Ventilador do tamanho de uma casa, no meio de uma parede de 8 x 4,1 m. Três dividem um relógio: as pás param uma de cada vez,
## sempre com um vão embaixo. Quem está no duto segura o relógio, então as pás nunca voltam a girar em cima dele.
## O ângulo é função do tempo: a fita mostra as pás onde elas estavam.

const CICLO := 16.5                     # volta inteira do revezamento
const VEZ := 5.5                        # quanto dura a vez de cada um
const FREIA := 0.9
const SOLTA := 4.7                      # quando começa a girar de novo
const W := 3.8175                       # rad/s: em cada ciclo dá 36 passos de pá exatos, e a parada cai sempre no mesmo lugar
const BAIXO := Vector2(0.80, 1.36)      # meia largura e altura do vão por onde se passa agachado

var andar: Fita02Andar
var vez := 0
var morto := false                      # sem fusível: parado de vez
var _pas: Node3D
var _base: Transform3D
var _tampa: CollisionShape3D
var _som: AudioStreamPlayer3D
var _girando := true
var _resto := 0.0                       # quanto falta andar para parar, depois de morto


static func criar(dono: Fita02Andar, em: Vector3, yaw: float, vez_dele: int) -> Fita01Ventilador:
	var v := Fita01Ventilador.new()
	v.andar = dono
	v.vez = vez_dele
	v.position = em
	v.rotation.y = yaw
	dono.add_child(v)
	var m := dono.modelo("f01_ventilador", em, yaw, {"bruto": true, "colide": ""})
	v._pas = m.find_child("pas*", true, false) as Node3D
	v._base = v._pas.transform
	var b := Basis(Vector3.UP, yaw)
	# parede com o vão, soleira com rampa dos dois lados e a verga: só agachado
	for s: float in [-1.0, 1.0]:
		dono.bloqueio(Vector3(4.0 - BAIXO.x, 4.1, 1.2), em + b * Vector3(s * (4.0 + BAIXO.x) * 0.5, 2.05, 0), Vector3(0, yaw, 0))
		dono.bloqueio(Vector3(BAIXO.x * 2.0, 0.10, 0.62), em + b * Vector3(0, 0.075, s * 0.90), Vector3(s * 0.30, yaw, 0))
	dono.bloqueio(Vector3(BAIXO.x * 2.0, 0.17, 1.26), em + b * Vector3(0, 0.085, 0), Vector3(0, yaw, 0))
	dono.bloqueio(Vector3(BAIXO.x * 2.0, 4.1 - 0.17 - BAIXO.y, 1.2), em + b * Vector3(0, (4.1 + 0.17 + BAIXO.y) * 0.5, 0), Vector3(0, yaw, 0))
	v._tampa = dono.bloqueio(Vector3(BAIXO.x * 2.0, BAIXO.y, 0.30), em + b * Vector3(0, 0.17 + BAIXO.y * 0.5, -0.20), Vector3(0, yaw, 0))
	v._som = dono.som3d("ventilador_gira", em + Vector3(0, 2.0, 0), -3.0, 30.0, true, true)
	return v


## Segundos dentro da vez deste ventilador (0 = começa a frear).
func _u(t: float) -> float:
	return fposmod(t - vez * VEZ, CICLO)


## 0 parado, 1 no ritmo.
func ritmo(t: float) -> float:
	if morto:
		return 0.0
	var u := _u(t)
	if u < FREIA:
		return 1.0 - u / FREIA
	if u < SOLTA:
		return 0.0
	if u < VEZ:
		return (u - SOLTA) / (VEZ - SOLTA)
	return 1.0


func angulo(t: float) -> float:
	var u := _u(t)
	var a := 0.45 * W                    # o quanto anda freando
	if u < FREIA:
		a = W * (u - u * u / (2.0 * FREIA))
	elif u >= VEZ:
		a += W * (0.5 * (VEZ - SOLTA) + u - VEZ)
	elif u > SOLTA:
		a += W * (u - SOLTA) * (u - SOLTA) / (2.0 * (VEZ - SOLTA))
	return a - 0.45 * W                  # parado = 0: um vão bem embaixo


func pose(t: float) -> void:
	if _pas == null:
		return
	_pas.transform = _base * Transform3D(Basis(Vector3.BACK, _resto if morto else angulo(t)), Vector3.ZERO)
	var r := ritmo(t)
	var gira := r > 0.02
	if gira != _girando:
		_girando = gira
		_tampa.set_deferred("disabled", not gira)
	_som.pitch_scale = maxf(0.05, 0.35 + 0.65 * r)
	_som.volume_db = lerpf(-46.0, -4.0, sqrt(r))


## Cortaram a força: roda no embalo até parar com o vão embaixo, e não volta.
func morrer(com_embalo: bool) -> void:
	if morto:
		return
	var passo := TAU / 5.0
	var agora_: float = angulo(andar.main.fita.agora) if andar.main.fita != null else 0.0
	morto = true
	if com_embalo:
		_resto = fposmod(agora_, passo) - passo * 4.0
		create_tween().tween_property(self, "_resto", 0.0, 3.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func parado(t: float) -> bool:
	return ritmo(t) <= 0.02


## Alguém no caminho das pás (de uma boca à outra do duto)?
func no_duto(p: Vector3) -> bool:
	var l := global_transform.affine_inverse() * p
	return absf(l.x) < 1.3 and absf(l.z) < 1.15 and l.y < 2.5
