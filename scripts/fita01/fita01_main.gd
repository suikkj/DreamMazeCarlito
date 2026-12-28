extends "res://scripts/fita02/fita02_main.gd"
## Fita 01 nova, Carlito Pascoal: Tomada 40 (scenes/fita01.tscn). O motor é o da Fita 02; aqui está só o que muda:
## a câmera que rebobina (REVER), a fita do quintal que se apaga a cada viagem e a cabine.
##   jogar:   godot --path . scenes/fita01.tscn
##   direto:  ... -- --andar=a --ponto=marca [--marcas=camera,rever]
##   testes:  ... -- --robo=a   |   --vistas=a --saida=C:/pasta

const ANDARES01 := {
	"a": ["a_tunel", "", "Túnel viário"],
	"q": ["q_quintal", "", "O quintal"],            # ainda sem jogo: cenário das cenas da fita (e dos andares 20 e 48)
}

## As quinze cenas do quintal: nome, minutos e o que ele diz quando ela se vai.
const QUINTAL := [
	["A câmera caindo na grama", 4, "Eu ria antes de ela bater no chão."],
	["O bolo que não cresceu", 11, "Todo mundo comeu. Ninguém reclamou."],
	["Chuva na lente", 6, "Eu lembro do cheiro. Agora só do cheiro."],
	["O cachorro do vizinho", 9, "Eu nem sei se ele tinha nome."],
	["A cadeira quebrada", 5, "Fui eu que quebrei. Agora não tem prova."],
	["Ensinando a rebobinar", 14, "Aperta aqui e volta. Era isso. Aperta e volta."],
	["O varal com lençóis", 8, "Eu passava por baixo e saía em outro lugar."],
	["A piada que ninguém entendeu", 7, "Era boa. Juro que era boa."],
	["O aniversário sem data", 19, "Eu ia perguntar quantos anos eu fazia."],
	["A janela à noite", 10, "Tinha luz acesa. Alguém estava acordado."],
	["O portão rangendo", 3, "Quem abria aquele portão?"],
	["Alguém chamando ele para jantar", 6, "Já vou, eu dizia. Já vou."],
	["A primeira gravação", 12, "Era a minha voz. Fininha."],
	["A lente suja de tinta laranja", 13, "Limpei com a camiseta. Levei bronca."],
	["Quarenta segundos de céu", 8, "Quarenta segundos. Coube um bairro inteiro."],
]

var fita: Fita01Fita


func _init() -> void:
	save = Fita01Save.new()


func _fita() -> String:
	return "fita01"


func _andares() -> Dictionary:
	return ANDARES01


func _pasta_andares() -> String:
	return "res://scripts/fita01/andares/"


func _criar_foto() -> Fita02Foto:
	return Fita01SemFoto.new()


func _criar_caderno() -> Fita02Caderno:
	return Fita01Menu.new()


func _criar_pausa() -> Fita02Pausa:
	return Fita01Pausa.new()


func _ready() -> void:
	add_to_group("fita01_main")
	super()
	player.camera.cull_mask &= ~Fita01Fita.CAMADA
	_cam_jogo.cull_mask &= ~Fita01Fita.CAMADA
	fita = Fita01Fita.new()
	fita.main = self
	add_child(fita)
	var dt: Label = hud.get("_date")
	if dt != null:                                        # o relógio da câmera dele: a fita toda passa às 20:51
		dt.text = "13 DEZ   20:51"
		dt.visible = true


func _process(delta: float) -> void:
	super(delta)
	foto.visible = false
	if fita != null and fita.rodando:
		hud.visible = false


func livre() -> bool:
	return super() and not fita.rodando


func em_janela() -> bool:
	return super() or fita != null and fita.rodando


func trocar_andar(bloco: String, ponto := "") -> void:
	if fita != null:
		fita.limpar()
	await super(bloco, ponto)


func _input(ev: InputEvent) -> void:
	if fita == null:
		return
	if fita.rodando:
		if ev.is_action_pressed("rewind") or ev.is_action_pressed("interact") or Game.quer_sair(ev):
			fita.parar()
			get_viewport().set_input_as_handled()
		return
	if em_janela():
		return
	if ev.is_action_pressed("mic"):
		get_viewport().set_input_as_handled()
	elif ev.is_action_pressed("night_vision") and not feito("camera"):
		get_viewport().set_input_as_handled()
	elif ev.is_action_pressed("rewind") and not ev.is_echo():
		get_viewport().set_input_as_handled()
		if livre() and feito("camera") and not get_tree().paused and andar != null and andar.pode_rever():
			fita.tocar()


## No banco da van o corpo está preso, as mãos não: o menu da câmera abre (o motor só o abre para quem está de pé).
func _unhandled_input(ev: InputEvent) -> void:
	if andar != null and andar.sentado and not andar.dirigindo and livre() and not get_tree().paused:
		for q: Array in [["inventory", "mochila"], ["journal", "diario"], ["map", "mapa"]]:
			if ev.is_action_pressed(q[0]) and not ev.is_echo():
				caderno.abrir(q[1])
				get_viewport().set_input_as_handled()
				return
	super(ev)


func sair() -> void:
	save.d["bateria"] = player.battery
	gravar()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Engine.set_meta("dm_volta_fita01", "trecho" if feito("fim_do_trecho") else "")
	get_tree().change_scene_to_file("res://scenes/asfitas.tscn")


# ================================================================= a fita do quintal
## Quais cenas ainda existem.
func cenas_vivas() -> Array:
	return range(QUINTAL.size()).filter(func(i: int) -> bool: return not _apagada(i))


func _apagada(i: int) -> bool:
	return (save.d["quintal"] as Array).any(func(x: Variant) -> bool: return int(x) == i)


## A câmera pede fita: ele escolhe qual cena perder. Devolve o número dela (já marcada como perdida).
func gravar_por_cima() -> int:
	var vivas := cenas_vivas()
	var i := -1
	if robo:
		await get_tree().process_frame
		i = int(respostas.pop_front()) if not respostas.is_empty() else int(vivas[0])
		historico.append("gravar por cima: " + str(QUINTAL[i][0]))
	else:
		var c := Fita01Apagar.new()
		c.main = self
		c.name = "apagar"
		i = int(await janelas.abrir(c, false, 1.0))
	(save.d["quintal"] as Array).append(i)
	gravar()
	return i


static func arte_do_quintal(i: int) -> String:
	return "res://assets/fita01/quintal/q_%02d.jpg" % i
