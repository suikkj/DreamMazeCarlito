class_name Fita02Porta
extends Node3D
## Porta de dobradiça. A folha gira em torno da borda esquerda (vista de frente, +Z).

var andar: Fita02Andar
var o := {}
var aberta := false
var area: Area3D
var _folha: AnimatableBody3D
var _tw: Tween
var _lado := 1.0
var elo: NavigationLink3D      # a malha para na folha (ela é sólida); o elo liga os dois lados só enquanto a porta está aberta


func _ready() -> void:
	var l := float(o.get("larg", 0.95))
	var h := float(o.get("alt", 2.1))
	var m: Material = o.get("mat", Fita02Andar.pbr("old_wood_floor", 1.6, Color("8a6a4e")))
	_folha = AnimatableBody3D.new()
	_folha.collision_layer = 1
	_folha.position = Vector3(-l * 0.5, 0, 0)
	add_child(_folha)
	var painel := func(tam: Vector3, em: Vector3, mat: Material) -> void:
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = tam
		mi.mesh = b
		mi.material_override = mat
		mi.position = em
		_folha.add_child(mi)
	if o.has("folha"):          # folha modelada no Blender (origem no meio da base), esticada para o vão
		var n := Fita02Andar.cena(str(o["folha"])).instantiate() as Node3D
		var t := Fita02Andar.caixa_de(n).size
		n.position = Vector3(l * 0.5, 0, 0)
		n.scale = Vector3(l / t.x, h / t.y, minf(1.0, l / t.x * 1.2))
		_folha.add_child(n)
	else:
		painel.call(Vector3(l, h, 0.045), Vector3(l * 0.5, h * 0.5, 0), m)
		if not o.get("lisa", false):
			for y: float in [h * 0.27, h * 0.73]:
				for z: float in [-1.0, 1.0]:
					painel.call(Vector3(l * 0.66, h * 0.36, 0.012), Vector3(l * 0.5, y, z * 0.026), m)
		var met := Fita02Andar.liso(Color("a89a78"), 0.35, 0.9)
		for z: float in [-1.0, 1.0]:
			painel.call(Vector3(0.12, 0.025, 0.025), Vector3(l - 0.11, 1.02, z * 0.065), met)
			painel.call(Vector3(0.045, 0.16, 0.012), Vector3(l - 0.07, 1.0, z * 0.03), met)
	var s := CollisionShape3D.new()
	var f := BoxShape3D.new()
	f.size = Vector3(l, h, 0.06)
	s.shape = f
	s.position = Vector3(l * 0.5, h * 0.5, 0)
	_folha.add_child(s)
	area = Area3D.new()
	area.collision_layer = 4
	area.collision_mask = 0
	area.monitoring = false
	area.position = Vector3(l * 0.5, h * 0.5, 0)
	var s2 := CollisionShape3D.new()
	var f2 := BoxShape3D.new()
	f2.size = Vector3(l, h * 0.9, 0.22)
	s2.shape = f2
	area.add_child(s2)
	area.set_meta("interaction", {"prompt": "", "on_use": usar, "enabled": true})
	_folha.add_child(area)
	elo = NavigationLink3D.new()
	elo.start_position = Vector3(0, 0.1, 0.8)
	elo.end_position = Vector3(0, 0.1, -0.8)
	elo.enabled = o.get("aberta", false)
	add_child(elo)
	_lado = float(o.get("abre", 1.0))
	if o.get("aberta", false):
		aberta = true
		_folha.rotation.y = _alvo()
	_texto()


func _alvo() -> float:
	return deg_to_rad(96.0) * _lado if aberta else 0.0


func trancada() -> bool:
	if o.has("id") and andar.main.marcado(str(o["id"])):
		return false
	## "tranca" é String (id de item que abre) ou Callable que devolve true quando PODE abrir.
	var t: Variant = o.get("tranca")
	if t is Callable:
		return not t.call()
	return t is String and not andar.main.tem(t)


func _texto() -> void:
	Fita02Andar.prompt(area, "%s — %s" % [str(o.get("nome", "PORTA")), "FECHAR" if aberta else "ABRIR"])


func usar() -> void:
	if not aberta and trancada():
		Audio.play_sfx("door_locked", -12.0)
		var av: Variant = o.get("aviso", "Trancada.")
		andar.main.legenda(str(av.call()) if av is Callable else str(av), 3.0)
		return
	if o.has("id") and not andar.main.marcado(str(o["id"])):
		andar.main.marcar(str(o["id"]))
	if not aberta:
		# abre para longe de quem usa: a folha nunca empurra o jogador nem o prende atrás dela
		var p := to_local(andar.main.player.global_position)
		_lado = 1.0 if p.z > 0.0 else -1.0
		# "abre" é o lado preferido; se ela está no caminho da folha, a porta cede para o outro
		if o.has("abre"):
			var l := float(o.get("larg", 0.95))
			var varre := signf(p.z) == -signf(float(o["abre"])) and Vector2(p.x + l * 0.5, p.z).length() < l + 0.4
			if not varre:
				_lado = float(o["abre"])
	mover(not aberta)


func mover(abrir: bool) -> void:
	aberta = abrir
	elo.enabled = abrir
	Audio.play_sfx("gesture_door" if abrir else "door", -14.0, randf_range(0.94, 1.06))
	if _tw != null:
		_tw.kill()
	_tw = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tw.tween_property(_folha, "rotation:y", _alvo(), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_texto()
	if abrir and o.get("ao_abrir") is Callable:
		o["ao_abrir"].call()
