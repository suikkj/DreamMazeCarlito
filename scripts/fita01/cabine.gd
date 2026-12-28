class_name Fita01Cabine
extends Node3D
## A cabine: por fora cada elevador é um; por dentro é sempre esta. Salva, recarrega a bateria, mostra a lotação e só sobe se ele
## gravar por cima de uma cena do quintal. No espaço dela a porta fica em +Z.

var andar: Fita01Andar
var aberta := false
var lotacao := 3
var destino := "2"
var _e: Node3D
var _d: Node3D
var _e0: Vector3
var _d0: Vector3
var _visor: Label3D
var _luz: OmniLight3D
var _tampa: CollisionShape3D
var _botao: Area3D
var _tecla: MeshInstance3D
var _tw: Tween
var _fresta: MeshInstance3D            # a luz de um andar passando entre as folhas da porta


static func criar(dono: Fita01Andar, em: Vector3, yaw: float, para_onde: String, lot: int) -> Fita01Cabine:
	var c := Fita01Cabine.new()
	c.andar = dono
	c.position = em
	c.rotation.y = yaw
	c.lotacao = lot
	c.destino = para_onde
	dono.add_child(c)
	c._montar(em, yaw)
	return c


func _montar(em: Vector3, yaw: float) -> void:
	var m := andar.modelo("f01_cabine", em, yaw, {"bruto": true, "colide": ""})
	_e = m.find_child("porta_E*", true, false) as Node3D
	_d = m.find_child("porta_D*", true, false) as Node3D
	_e0 = _e.position
	_d0 = _d.position
	var lente := Fita01Andar.parte(m, "luz")
	Fita01Andar.acende(lente, Color("f3ead2"), 0.9)
	_tecla = Fita01Andar.parte(m, "andar_%s" % destino)
	Fita01Andar.acende(_tecla, Color("ffd98a"), 2.2)
	var b := Basis(Vector3.UP, yaw)
	var giro := Vector3(0, yaw, 0)
	andar.bloqueio(Vector3(2.2, 0.3, 2.3), em + b * Vector3(0, -0.15, 0.06), giro)
	andar.bloqueio(Vector3(2.2, 2.5, 0.12), em + b * Vector3(0, 1.25, -1.05), giro)
	for s: float in [-1.0, 1.0]:
		andar.bloqueio(Vector3(0.12, 2.5, 2.2), em + b * Vector3(s * 1.05, 1.25, 0), giro)
		andar.bloqueio(Vector3(0.50, 2.5, 0.14), em + b * Vector3(s * 0.82, 1.25, 1.03), giro)
	_tampa = andar.bloqueio(Vector3(1.2, 2.3, 0.10), em + b * Vector3(0, 1.15, 1.06), giro)
	_luz = andar.luz(em + Vector3(0, 2.05, 0), Color("ffeccb"), 0.70, 4.2, true)
	_luz.light_specular = 0.0                                 # senão a própria lâmpada vira uma bola de luz no aço
	_luz.light_size = 0.0
	_luz.distance_fade_enabled = false                         # acesa de longe: a porta aberta chama
	_fresta = MeshInstance3D.new()
	var bx := BoxMesh.new()
	bx.size = Vector3(0.013, 0.46, 0.004)
	_fresta.mesh = bx
	_fresta.material_override = Fita02Andar.liso(Color("ffe2b0"), 0.3, 0.0, 5.0).duplicate()
	_fresta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fresta.visible = false
	add_child(_fresta)
	_visor = Label3D.new()
	_visor.font = HorrorUI.font_osd()
	_visor.font_size = 96
	_visor.pixel_size = 0.11 / 96.0
	_visor.modulate = Color(2.4, 0.35, 0.22)
	_visor.outline_size = 0
	_visor.shaded = false
	_visor.position = Vector3(0, 2.236, 0.954)
	_visor.rotation.y = PI
	add_child(_visor)
	mostrar(str(lotacao))
	_botao = andar.interagir(em + b * Vector3(0.78, 1.24, 0.93), Vector3(0.34, 1.1, 0.14).rotated(Vector3.UP, 0.0) if absf(sin(yaw)) < 0.5 else Vector3(0.14, 1.1, 0.34), "BOTÃO %s — APERTAR" % destino, func() -> void: viajar(), false)
	andar.interagir(em + b * Vector3(-0.78, 1.72, 0.94), Vector3(0.40, 0.22, 0.10) if absf(sin(yaw)) < 0.5 else Vector3(0.10, 0.22, 0.40), "PLACA — LER", func() -> void: _placa())


func _placa() -> void:
	andar.main.falas(["Lotação: três passageiros.", "E o número aceso já é três. Eu tô sozinho aqui dentro."])


func mostrar(t: String) -> void:
	_visor.text = t


func dentro(p: Vector3) -> bool:
	var l := global_transform.affine_inverse() * p
	return absf(l.x) < 1.0 and l.z > -1.05 and l.z < 0.85 and l.y > -0.5 and l.y < 2.4


## Sem animação: como ela está ao entrar no andar.
func deixar(aberta_: bool) -> void:
	aberta = aberta_
	_por(1.0 if aberta else 0.0)
	_tampa.set_deferred("disabled", aberta)
	Fita02Andar.prompt(_botao, "", aberta)


func _por(k: float) -> void:
	_e.position = _e0 + Vector3(-0.53 * k, 0, 0)
	_d.position = _d0 + Vector3(0.53 * k, 0, 0)


func mover(abrir: bool) -> void:
	aberta = abrir
	var p := andar.som3d("elevator_door_open" if abrir else "elevator_door_close", position + Vector3(0, 1.2, 0), -4.0, 22.0, false, true)
	p.finished.connect(p.queue_free)
	if not abrir:
		_tampa.set_deferred("disabled", false)
	if _tw != null:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_method(_por, 0.0 if abrir else 1.0, 1.0 if abrir else 0.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _tw.finished
	if abrir:
		_tampa.set_deferred("disabled", true)


## A viagem: fecha, a câmera pede fita, ele perde uma cena, e só então o elevador anda.
func viajar() -> void:
	var main: Node = andar.main
	if andar.dirigindo or main.trocando or not dentro(main.player.global_position):
		return
	andar.dirigindo = true
	Fita02Andar.prompt(_botao, "", false)
	main.tocar("keypad_beep", -12.0, 0.8)
	var j: PlayerCharacter = main.player
	j.set_travel_lock(true)
	await main.esperar(0.4)
	await mover(false)
	await main.esperar(0.5)
	main.tocar("battery_low", -8.0)
	main.hud.flash_saved("SEM ESPAÇO NA FITA")
	main.legenda("Sem espaço? Só tem uma fita aqui dentro.", 2.6)
	await main.esperar(0.1 if main.pressa else 2.8)
	main.legenda("…A do quintal.", 2.0)
	await main.esperar(0.1 if main.pressa else 2.0)
	var i: int = await main.gravar_por_cima()
	j.battery = 100.0
	main.marcar("viagem_" + andar.bloco, i)
	main.hud.flash_saved("● SALVO")
	await main.esperar(0.6)
	main.legenda(str(main.QUINTAL[i][2]), 4.2)
	var motor: AudioStreamPlayer = main.tocar("elevator_motor", -9.0)
	main.tocar("elevator_descend", -14.0, 1.1)
	var t := 0.0
	var dura := 0.6 if main.pressa else 9.0
	var subiu := 0.0                                       # metros; um andar a cada 3,4
	while t < dura:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		t += dt
		var k := smoothstep(0.0, 1.6, t) * (1.0 - smoothstep(dura - 1.8, dura, t))
		j.travel_shake = 0.55 * k
		var antes := subiu
		subiu += 3.1 * k * dt
		var y := 2.9 - fposmod(subiu, 3.4) * 1.05            # ele sobe, a luz do andar desce
		_fresta.visible = y > 0.24 and y < 1.90
		_fresta.position = Vector3(0, y, 0.955)
		var cor: Color = [Color("ffc27a"), Color("dff0e6"), Color("ffe2b0"), Color("c9dcff")][int(subiu / 3.4) % 4]      # cada andar tem a sua luz
		(_fresta.material_override as StandardMaterial3D).emission = cor
		var perto := exp(-pow((y - 1.1) / 0.55, 2.0))        # e a lâmpada da cabine cede quando o andar passa
		_luz.light_energy = 0.70 * (1.0 - (0.18 if main.calmo else 0.45) * perto)
		if int(subiu / 3.4) != int(antes / 3.4):
			main.tocar("elevator_rattle" if ResourceLoader.exists("res://assets/audio/elevator_rattle.ogg") else "ui_clunk", -20.0, 0.6)
	_fresta.visible = false
	_luz.light_energy = 0.70
	j.travel_shake = 0.0
	if is_instance_valid(motor):
		motor.stop()
		motor.queue_free()
	mostrar(destino)
	main.tocar("elevator_arrive", -8.0)
	await main.esperar(0.1 if main.pressa else 1.4)
	mostrar(str(lotacao))
	andar.dirigindo = false
	andar.chegou_viagem(i)
