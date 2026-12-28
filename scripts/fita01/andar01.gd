class_name Fita01Andar
extends Fita02Andar
## Base de um andar da Fita 01 nova: o kit da Fita 02 mais o que esta fita tem de próprio.
##   cortejo()      quem só aparece ao rever a gravação (R)
##   mecanismos(t)  tudo o que se mexe sozinho, posto no segundo t: vale para o agora e para a fita
##   sentar()       ele preso a um banco: só o olhar anda, e E usa o que está na mira
##   a_marca()      o X de fita crepe e o refletor
## Os três passageiros são sempre os mesmos corpos, na mesma ordem: Teodora, Ivo, Nara.

const QUEM := [["professora", 0.885], ["jerico", 0.965], ["exp3", 0.915]]
const FALA := "Confiem em mim, gente. Hoje vai dar tudo certo."

var cortejos: Array[Dictionary] = []
var em_cena: Array = []               # [[id, ponto do peito], ...] do último na_fita()
var sentado := false
var dirigindo := false                # cena em curso: a tecla R não vale
var prompt_cena := ""                 # texto de tecla que uma cena pede
var _na_mira: Area3D
var _assento := Vector3.ZERO           # onde os pés ficariam
var _frente := 0.0                    # yaw do banco
var _inclina := Vector3.ZERO          # para onde a cabeça vai quando ele olha para trás
var _marca := {}
signal apertou


# ------------------------------------------------------------------ o que cada andar escreve
## Põe no segundo t o que se mexe sozinho (pás, esteiras, trens).
func mecanismos(_t: float) -> void:
	pass


## A câmera já grava antes de ele a pegar? (só no colo, no começo da fita)
func gravando_no_colo() -> bool:
	return false


func pode_rever() -> bool:
	return not dirigindo


# ------------------------------------------------------------------ a fita
## Três pessoas que só a gravação mostra. rota = por onde andam (vazia = ficam); relogio(t) devolve há quantos segundos o
## primeiro saiu (negativo = ninguém). o: {passo: segundos entre um e outro, para: metros, seg, encara: qual deles olha a lente,
##   fica: "sentado"|"parado", lugares: [Transform3D x3], vel}
func cortejo(id: String, rota: PackedVector3Array, relogio: Callable, o := {}) -> void:
	var gente: Array[Fita01Passageiro] = []
	for i in QUEM.size():
		var p := Fita01Passageiro.criar(self, QUEM[i][0], QUEM[i][1])
		_vestir_passageiro(p, i)
		if o.has("fica"):
			p.fica = str(o["fica"])
			p.encara = int(o.get("encara", -1)) == i
			p.transform = o["lugares"][i]
		else:
			var desvio: float = [0.0, 0.16, -0.14][i]          # ninguém pisa no rastro do outro
			var r := PackedVector3Array()
			for k in rota.size():
				var d := (rota[mini(k + 1, rota.size() - 1)] - rota[maxi(k - 1, 0)]).normalized()
				r.append(rota[k] + Vector3(-d.z, 0, d.x) * desvio)
			p.andar_por(r)
			p.vel = float(o.get("vel", 1.25))
			if int(o.get("encara", -1)) == i:
				p.encara = true
				p.para_em = float(o["para"])
				p.para_seg = float(o["seg"])
		gente.append(p)
	cortejos.append({"id": id, "gente": gente, "relogio": relogio, "passo": float(o.get("passo", 0.85))})


## O que os distingue de costas, em silhueta: o coque dela, o fone dele, a mochilinha dela.
func _vestir_passageiro(p: Fita01Passageiro, i: int) -> void:
	match i:
		0:
			var c := SphereMesh.new()
			c.radius = 0.075
			c.height = 0.13
			p.vestir("cabeca", c, Transform3D(Basis.IDENTITY, Vector3(0, 0.20, -0.075)))
		1:
			var arco := TorusMesh.new()
			arco.inner_radius = 0.088
			arco.outer_radius = 0.104
			p.vestir("cabeca", arco, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.115, 0.0)))
			for s: float in [-1.0, 1.0]:
				var f := CylinderMesh.new()
				f.top_radius = 0.046
				f.bottom_radius = 0.046
				f.height = 0.04
				p.vestir("cabeca", f, Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(s * 0.098, 0.095, 0.0)))
		2:
			var m := BoxMesh.new()
			m.size = Vector3(0.25, 0.31, 0.12)
			p.vestir("peito", m, Transform3D(Basis.IDENTITY, Vector3(0, 0.03, -0.155)))


## Chamado pela fita a cada quadro da reprodução.
func na_fita(t: float, olho: Vector3) -> void:
	em_cena.clear()
	for c in cortejos:
		var u: float = c["relogio"].call(t)
		var g: Array = c["gente"]
		for i in g.size():
			var p: Fita01Passageiro = g[i]
			if p.fica != "" and u < 0.0:
				p.visible = false
			elif p.em(u - (0.0 if p.fica != "" else i * float(c["passo"])), olho):
				em_cena.append([c["id"], p.peito()])
	mecanismos(t)


func volta_da_fita() -> void:
	for c in cortejos:
		for p: Fita01Passageiro in c["gente"]:
			p.visible = false
	em_cena.clear()
	mecanismos(main.fita.agora)


## O ponto está no quadro que ele filma agora, perto e sem parede na frente?
func filmando(ponto: Vector3, longe := 12.0, meio_angulo := 24.0) -> bool:
	var c: Camera3D = main.player.camera
	var v := ponto - c.global_position
	if v.length() > longe or (-c.global_basis.z).angle_to(v) > deg_to_rad(meio_angulo):
		return false
	var q := PhysicsRayQueryParameters3D.create(c.global_position, ponto, 1)
	q.exclude = [main.player.get_rid()]
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	return r.is_empty() or (r["position"] as Vector3).distance_to(ponto) < 0.5


# ------------------------------------------------------------------ sentado
## Ele fica preso onde os olhos dizem: só a cabeça vira. inclina: quanto ela se desloca quando ele olha para trás (o encosto
## tapa a vista). O corpo não colide enquanto está no banco: ele está dentro da caixa do veículo.
func sentar(olhos: Vector3, yaw: float, inclina := Vector3.ZERO, frente := 0.0) -> void:
	sentado = true
	var j: PlayerCharacter = main.player
	_assento = olhos - Vector3(0, PlayerCharacter.CAM_HEIGHT, 0)
	_inclina = inclina
	_frente = frente
	j.collision_layer = 0
	j.collision_mask = 0
	j.teleport(_assento, yaw)
	j.head.position.y = PlayerCharacter.CAM_HEIGHT
	j.set_travel_lock(true)


## Devolve o corpo dele: volta a colidir.
func soltar_corpo() -> void:
	sentado = false
	_na_mira = null
	main.player.collision_layer = 2
	main.player.collision_mask = 1


func levantar_do_banco(pes: Vector3, yaw: float) -> void:
	soltar_corpo()
	main.player.teleport(pes, yaw)
	main.player.set_travel_lock(false)


func _mirar() -> Area3D:
	var c: Camera3D = main.player.camera
	var q := PhysicsRayQueryParameters3D.create(c.global_position, c.global_position - c.global_basis.z * 2.6, 4)
	q.collide_with_areas = true
	q.collide_with_bodies = false
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	return r.get("collider") as Area3D


func _process(_delta: float) -> void:
	if main == null or main.andar != self:
		return
	if sentado and not main.trocando:
		var j: PlayerCharacter = main.player
		if not j.travel_lock and not dirigindo:
			j.set_travel_lock(true)
		var tras := smoothstep(1.75, 2.5, absf(angle_difference(_frente, j.rotation.y)))
		j.global_position = _assento + _inclina * tras
		_na_mira = _mirar() if main.livre() and not dirigindo else null
		main.hud.set_prompt(str((_na_mira.get_meta("interaction") as Dictionary)["prompt"]) if _na_mira != null else "")
	if prompt_cena != "":
		main.hud.set_prompt(prompt_cena)


func _exit_tree() -> void:
	if sentado and is_instance_valid(main) and is_instance_valid(main.player):
		soltar_corpo()


func _unhandled_input(ev: InputEvent) -> void:
	if not ev.is_action_pressed("interact") or ev.is_echo() or main.em_janela():
		return
	if prompt_cena != "":
		get_viewport().set_input_as_handled()
		apertou.emit()
	elif sentado and _na_mira != null and not dirigindo:
		get_viewport().set_input_as_handled()
		((_na_mira.get_meta("interaction") as Dictionary)["on_use"] as Callable).call()


## Numa cena: mostra a tecla e espera ela ser apertada (o robô aperta sozinho).
func pedir_tecla(texto: String) -> void:
	prompt_cena = texto
	if main.robo:
		await main.esperar(0.1)
	else:
		await apertou
	prompt_cena = ""
	main.hud.set_prompt("")


# ------------------------------------------------------------------ a marca
## O X de fita crepe e o refletor que olha para ele. do_refletor = de onde a luz vem. ao_completar: Callable (cena do andar),
## chamada quando ele fica parado no X olhando para a luz.
func a_marca(em: Vector3, do_refletor: Vector3, ao_completar: Callable, remendo := Vector2.ZERO) -> void:
	if remendo != Vector2.ZERO:                              # recapeado: a fita não disputa com o que já estava pintado no chão
		caixa(Vector3(remendo.x, 0.008, remendo.y), em + Vector3(0, 0.002, 0), pbr("worn_asphalt", 2.2, Color("a19d99")), false)          # escuro: asfalto novo, para a fita crepe se ler
	var crepe := liso(Color("e6dab6"), 0.9)
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(1.50, 0.004, 0.085), em + Vector3(0, 0.010 + 0.002 * s, 0), crepe, false, Vector3(0, s * PI * 0.25, 0))
	var d := em - do_refletor
	var r := modelo("f01_refletor", do_refletor, atan2(d.x, d.z), {"bruto": true, "colide": ""})
	bloqueio(Vector3(0.5, 2.0, 0.5), do_refletor + Vector3(0, 1.0, 0))
	var l := foco(do_refletor + Vector3(0, 2.42, 0) + d.normalized() * 0.25, em + Vector3(0, 0.75, 0), Color("fff0d2"), 0.0, 34.0, 15.0, true)
	l.light_volumetric_fog_energy = 2.0
	l.spot_angle_attenuation = 1.6
	l.shadow_blur = 0.7
	l.light_size = 0.03
	l.distance_fade_enabled = false
	_marca = {"em": em, "luz": l, "lente": r.find_child("lente*", true, false), "acesa": false, "ao": ao_completar, "t": 0.0}


func acender_marca(sim: bool, estalo := true) -> void:
	if _marca.is_empty() or _marca["acesa"] == sim:
		return
	_marca["acesa"] = sim
	(_marca["luz"] as SpotLight3D).light_energy = 26.0 if sim else 0.0
	var lente := _marca["lente"] as MeshInstance3D
	if lente != null:
		lente.material_override = liso(Color("fff3da"), 0.2, 0.0, 9.0) if sim else null
	if estalo and is_inside_tree():
		var p := som3d("refletor_liga", (_marca["luz"] as Node3D).position, 2.0, 70.0, false, true)
		p.finished.connect(p.queue_free)


## Parado em cima do X, com a luz no meio do quadro? O andar chama a cada quadro de física.
func ver_marca(delta: float) -> void:
	if _marca.is_empty() or not _marca["acesa"] or dirigindo or not main.livre():
		return
	var j: PlayerCharacter = main.player
	var em: Vector3 = _marca["em"]
	var fora := Vector2(j.global_position.x - em.x, j.global_position.z - em.z).length()
	var v: Vector3 = (_marca["luz"] as Node3D).global_position - j.camera.global_position
	var olha := (-j.camera.global_basis.z).angle_to(v) < deg_to_rad(20.0)
	if fora < 0.62 and olha and Vector2(j.velocity.x, j.velocity.z).length() < 0.3:
		_marca["t"] = float(_marca["t"]) + delta
	else:
		_marca["t"] = maxf(0.0, float(_marca["t"]) - delta * 2.0)
	if float(_marca["t"]) > 0.9:
		_marca["t"] = 0.0
		(_marca["ao"] as Callable).call()


# ------------------------------------------------------------------ peças desta fita
## Material aceso ou apagado numa parte do modelo (farol, lanterna, luz de teto).
static func parte(raiz: Node, nome: String) -> MeshInstance3D:
	var exato := raiz.find_child(nome, true, false) as MeshInstance3D        # "andar_2" não é "andar_28"
	return exato if exato != null else raiz.find_child(nome + "*", true, false) as MeshInstance3D


static func acende(mi: MeshInstance3D, cor: Color, brilho: float) -> void:
	if mi != null:
		mi.material_override = liso(cor, 0.2, 0.0, brilho) if brilho > 0.0 else null


## Todos os bonecos têm o mesmo esqueleto: um gesto de um serve em outro.
static func _emprestar(ap: AnimationPlayer, de: String, gesto: String, como := "") -> void:
	if como == "":
		como = gesto
	if ap == null or ap.has_animation(como):
		return
	var n := cena("cri_" + de).instantiate() as Node3D
	var dono := n.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if dono != null and dono.has_animation(gesto):
		var a := dono.get_animation(gesto).duplicate() as Animation
		a.loop_mode = Animation.LOOP_LINEAR
		ap.get_animation_library(&"").add_animation(como, a)
	n.free()
