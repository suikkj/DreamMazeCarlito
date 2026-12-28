extends Node3D
## Fita 02, Oribela Narciso. Cena própria (scenes/fita02.tscn): usa jogador, HUD, VHS, áudio e opções da
## Fita 01, mas tem save, andares e estado separados. Manual para quem escreve andar: docs/fita02/KIT.md
##   jogar:   godot --path . scenes/fita02.tscn
##   direto:  ... -- --andar=c --ponto=E2 [--tudo] [--sem-ameacas]
##   testes:  ... -- --robo=c   |   --vistas=c --saida=C:/pasta

signal ganhou(item: String)
signal marcou(id: String)
signal entrou_na_sala(id: String)
signal andar_pronto

const ANDARES := {
	"a": ["a_patio", "", "Pátio coberto"],
	"b": ["b_vila", "Andar 1", "Vila de tijolo preto"],
	"c": ["c_piscinas", "Andar 4", "Piscinas"],
	"d": ["d_fliperama", "Andar 3", "Fliperama da PGPM"],
	"e": ["e_escola", "Andar 7", "Escola noturna"],
	"f": ["f_shopping", "Andar 6", "Shopping"],
	"g": ["g_praia", "Andar 10", "Praia sem mar"],
	"h": ["h_hotel", "Andar 9", "Hotel"],
	"i": ["i_conjunto", "Andar 13", "Conjunto habitacional"],
	"j": ["j_ginasio", "Andar 12", "Ginásio"],
	"k": ["k_jardim", "", "Jardim"],
	"l": ["l_campo", "", ""],
}
const FOTOS := {
	"foto_patio": "o parquinho", "foto_vila": "a vila parada", "foto_piscinas": "a cadeira vazia", "foto_fliperama": "o carrossel",
	"foto_escola": "a rua às 07h13", "foto_shopping": "alguém com rosto", "foto_praia": "a praia sem farol", "foto_hotel": "o letreiro por trás",
	"foto_conjunto": "alguém acenando", "foto_ginasio": "os quatro sentados",
}
## O que ela diz ao usar cada escada pela primeira vez.
const FRASES := {
	"E1": ["Um, dois, três... doze degraus.", "Doze degraus e eu desci dez andares. Formou onde, esse arquiteto?"],
	"E2": ["Subi pro sótão e saí num chuveiro.", "Desisto de entender. Eu só conto degrau."],
	"E3": ["Caracol dentro de ralo. Quarenta e um degraus.", "Tô tonta. E seca. Obrigada, universo."],
	"E4": ["Tinha escada atrás dos pinos.", "STRIKE."],
	"E5": ["Saí de um carrossel num ponto de ônibus.", "Terça-feira normal."],
	"E6": ["Todo palco tem alçapão. É lei.", "Esse tem dezenove degraus e cheiro de caminhão."],
	"E7": ["A escada rolante não parou no telhado. Ela continuou.", "Isso é cheiro de mar?"],
	"E8": ["Escada de pedra embaixo da areia. Vinte e sete degraus.", "Os últimos já têm tapete."],
	"E9": ["Lençol amarrado. Igual filme.", "Se rasgar eu processo o hotel."],
	"E10": ["Escada de incêndio, do lado de fora de um prédio que não tem lado de fora.", "Tem cheiro de pão."],
	"E11": ["A escadinha da varanda sai no céu da praia.", "No CÉU da praia."],
	"E12": ["Escada dentro da caixa-d'água. Vazia, ainda bem."],
	"E13": ["A arquibancada não acaba. Subi, subi, subi.", "Agora tem terra no degrau."],
	"E14": ["Tronco oco, escada, hotel.", "Pronto. Já faço isso de olho fechado."],
}
const FRASES_BARRACA := [
	"Quinze minutinhos. Não me acorda, monstro.", "Filme novo, bateria nova, Oribela nova. Mentira, a mesma.",
	"Saco de dormir: melhor invenção da humanidade depois da câmera.", "Sonhei com pão. De novo.",
	"Tá. Levantou, amarrou o cadarço, bora.", "Contei até cem. Ninguém entrou. Bom sinal.",
]

var save := Fita02Save.new()
var player: PlayerCharacter
var hud: Hud
var foto: Fita02Foto
var andar: Fita02Andar
var vhs: AsFitasVHSOverlay
var env_node: WorldEnvironment
var ambiente: Environment
var janelas: Fita02Janelas
var caderno: Fita02Caderno
var pausa: Fita02Pausa
var jogando: Fita02Gabinete
var trocando := false
var capturando := false
const BOTE := 0.70               # segundos do rosto dele na tela, antes do preto
var sala := ""
var _zona := {}                     # zona de agora: a mesma sala pode ter pisos diferentes (seco e alagado)
var robo := false
var calmo := false                  # Opções > fotossensibilidade: nada pisca mais de três vezes por segundo
var pressa := false                 # robô no ritmo dele: as esperas encolhem. Com --sem-pressa ele joga no tempo real (duração, clarões)
var sem_ameacas := false
var respostas := []              # fila do robô para digitar()/escolher()
var historico := []              # o que apareceu na tela (o diagnóstico lê)

var _veu: ColorRect
var _veu_txt: Label
var _veu_sub: Label
var _cam_jogo: Camera3D
var _giro := 0.0
var _amb_base := 0.12
var _exp_base := 1.0
var _nevoa := false
var _gi := false
var _t_sala := 0.0
var _amb: Array[AudioStreamPlayer] = []
var _amb_nome := ""
var _amb_vez := 0
var trilha: Fita02Trilha
var _dica: Control
var _fala_id := 0
var _tw_veu: Tween
var _ameaca := 0.0
var _fill: DirectionalLight3D
var relogio := 0.0               # segundos desde que a fita abriu (os shaders usam o mesmo)


# ------------------------------------------------------------------ o que outra fita troca (scripts/fita01/fita01_main.gd herda daqui)
func _fita() -> String:
	return "fita02"


func _andares() -> Dictionary:
	return ANDARES


func _pasta_andares() -> String:
	return "res://scripts/fita02/andares/"


func _criar_foto() -> Fita02Foto:
	return Fita02Foto.new()


func _criar_caderno() -> Fita02Caderno:
	return Fita02Caderno.new()


func _criar_pausa() -> Fita02Pausa:
	return Fita02Pausa.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Fita02Dados.fita = _fita()
	add_to_group("fita02_main")
	for a: Array in [["foto", MOUSE_BUTTON_LEFT]]:
		if not InputMap.has_action(a[0]):
			InputMap.add_action(a[0])
			var ev := InputEventMouseButton.new()
			ev.button_index = a[1]
			InputMap.action_add_event(a[0], ev)
	if not InputMap.has_action("acionar"):
		InputMap.add_action("acionar")
		var k := InputEventKey.new()
		k.physical_keycode = KEY_SPACE
		InputMap.action_add_event("acionar", k)
	env_node = WorldEnvironment.new()
	add_child(env_node)
	ambiente = _ambiente_padrao()
	env_node.environment = ambiente
	# luz de preenchimento (sem sombra): cada andar diz a força em _ajustar_luz()
	_fill = DirectionalLight3D.new()
	_fill.rotation_degrees = Vector3(-42.0, 148.0, 0.0)
	_fill.light_color = Color(0.62, 0.68, 0.76)
	_fill.shadow_enabled = false
	_fill.light_energy = 0.22
	add_child(_fill)
	player = PlayerCharacter.new()
	player.foco_exato = true
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(player)
	player.collision_mask |= Fita02Andar.CAMADA_VIDRO
	player.floor_snap_length = 0.35
	player.camera.cull_mask &= ~(Fita02Andar.CAMADA_FOTO | Fita02Espelhos.CAMADA_ESPELHO)
	player.camera.far = 220.0
	player.zoom_max = 5.0
	for q: Array in [["grass", "mato", 4], ["sand", "areia", 4], ["gravel", "brita", 4], ["rubber", "borracha", 3], ["water", "raso", 4]]:
		var banco: Array[AudioStream] = []
		for i in int(q[2]):
			banco.append(load("res://assets/fita02/som/passo_%s_%d.ogg" % [q[1], i + 1]))
		player.step_extra[q[0]] = banco
	player.night_vision_changed.connect(func(on: bool) -> void: hud.set_night_vision(on))
	_cam_jogo = Camera3D.new()
	_cam_jogo.fov = 50.0
	_cam_jogo.near = 0.03
	_cam_jogo.far = 120.0
	_cam_jogo.cull_mask &= ~(Fita02Andar.CAMADA_FOTO | Fita02Espelhos.CAMADA_ESPELHO)
	add_child(_cam_jogo)
	player.camera.make_current()
	get_viewport().use_occlusion_culling = true
	vhs = AsFitasVHSOverlay.new()
	add_child(vhs)
	hud = Hud.new()
	add_child(hud)
	foto = _criar_foto()
	foto.main = self
	add_child(foto)
	_montar_veu()
	_montar_pilares()
	janelas = Fita02Janelas.new()
	janelas.main = self
	add_child(janelas)
	caderno = _criar_caderno()
	caderno.main = self
	add_child(caderno)
	pausa = _criar_pausa()
	pausa.main = self
	add_child(pausa)
	pausa.resumed.connect(func() -> void: _soltar_pausa())
	pausa.quit_to_desktop.connect(sair)
	pausa.rewind_requested.connect(_voltar_ao_ponto)
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = &"Ambience"
		p.volume_db = -80.0
		add_child(p)
		_amb.append(p)
	trilha = Fita02Trilha.new()
	trilha.main = self
	add_child(trilha)
	Music.stop(0.4)                                  # a trilha da Fita 01 e da área de trabalho fica do lado de fora
	SettingsApply.register_main(self)
	Game.settings_changed.connect(_graficos)
	_comecar.call_deferred()


func _comecar() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	for par: String in str(args.get("opc", "")).split(",", false):      # teste: --opc=osd_scale:1.5,quality_preset:0 (vale só nesta rodada)
		var q := par.split(":")
		Game.set_setting(q[0], str_to_var(q[1]), false)
	sem_ameacas = args.has("sem-ameacas")
	var volta := get_tree().root.get_node_or_null("Fita02Robo")      # o robô saiu para a área de trabalho e abriu a fita de novo
	if volta != null:
		robo = true
		pressa = not args.has("sem-pressa")
		Game.qa_no_capture = true
		sem_ameacas = not args.has("com-ameacas")
		volta.set("main", self)
	for modo: Array in [["robo", "res://scripts/test/fita02_robo.gd"], ["vistas", "res://scripts/test/fita02_vistas.gd"], ["planta", "res://scripts/test/fita02_planta.gd"], ["telas", "res://scripts/test/fita02_telas.gd"], ["clarao", "res://scripts/test/fita02_clarao.gd"],
			["opcoes", "res://scripts/test/fita02_opcoes.gd"], ["desempenho", "res://scripts/test/fita02_desempenho.gd"], ["trilha", "res://scripts/test/fita02_trilha.gd"], ["estatua", "res://scripts/test/fita02_estatua.gd"], ["assento", "res://scripts/test/fita02_assento.gd"]]:
		if args.has(modo[0]) and volta == null:
			robo = not modo[0] in ["telas", "opcoes"]      # estes jogam as janelas como gente: nada se fecha sozinho
			pressa = robo and not args.has("sem-pressa")
			Game.qa_no_capture = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			var t: Node = load(modo[1]).new()
			t.set("main", self)
			t.set("args", args)
			add_child(t)
			return
	save.carregar()
	if args.has("andar"):
		save.d["aviso"] = true
		save.d["abertura"] = true
		if args.has("tudo"):
			dar_tudo_antes_de(args["andar"])
		await trocar_andar(args["andar"], args.get("ponto", ""))
		_veu.color.a = 0.0
		return
	_veu.color.a = 1.0
	if not save.d["aviso"]:
		_veu.color.a = 0.0                           # o véu fica por cima das janelas: com ele fechado o aviso era uma tela preta
		if not await janelas.aviso():
			return                                   # "Voltar": a cena já está saindo, e o aviso continua por ler
		_veu.color.a = 1.0
		save.d["aviso"] = true
		gravar()
	await trocar_andar(save.d["andar"], save.d["ponto"])
	hud.set_objective(save.d["objetivo"], true)
	if not save.d["abertura"] and andar.has_method("abertura"):
		save.d["abertura"] = true
		await andar.call("abertura")
	else:
		await escurecer(0.0, 1.2)


# ================================================================= ambiente e gráficos
func _ambiente_padrao() -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color.BLACK
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	# mesma base de luz da Fita 01 (ACES, ambiente neutro, preenchimento direcional): funciona
	e.ambient_light_color = Color(0.50, 0.54, 0.46)
	e.ambient_light_energy = 0.42
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.tonemap_exposure = 1.06
	e.glow_enabled = true
	e.glow_intensity = 0.22
	e.glow_bloom = 0.14
	e.glow_hdr_threshold = 1.1
	e.ssao_enabled = true
	e.ssao_radius = 1.6
	e.ssao_intensity = 2.0
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.08
	e.adjustment_saturation = 0.92
	e.volumetric_fog_enabled = false
	e.volumetric_fog_density = 0.01
	e.volumetric_fog_ambient_inject = 0.0
	e.sdfgi_enabled = false
	e.sdfgi_use_occlusion = true
	e.sdfgi_read_sky_light = false
	e.sdfgi_cascades = 4
	e.sdfgi_min_cell_size = 0.2
	e.sdfgi_bounce_feedback = 0.4
	return e


## O andar pede névoa volumétrica e luz indireta; as Opções do jogo podem negar.
func _graficos() -> void:
	calmo = bool(Game.get_setting("fotossensibilidade", false))
	if ambiente == null:
		return
	ambiente.volumetric_fog_enabled = _nevoa and int(Game.get_setting("volumetric_fog", 2)) > 0
	var forte := int(Game.get_setting("quality_preset", 2)) >= 2 or (int(Game.get_setting("quality_preset", 2)) < 0 and int(Game.get_setting("shadow_quality", 1)) >= 1)
	ambiente.sdfgi_enabled = _gi and forte
	_amb_base = float(ambiente.get_meta("amb", 0.12)) * (andar.sem_gi if andar != null and _gi and not ambiente.sdfgi_enabled else 1.0)


func _trocar_ambiente() -> void:
	ambiente = _ambiente_padrao()
	andar.ambiente(ambiente)
	_nevoa = ambiente.volumetric_fog_enabled
	_gi = ambiente.sdfgi_enabled
	ambiente.set_meta("amb", ambiente.ambient_light_energy)
	_exp_base = ambiente.tonemap_exposure
	env_node.environment = ambiente
	SettingsApply.register_main(self)
	_graficos()
	if ambiente.volumetric_fog_enabled:
		_nevoa_depois(ambiente)


## O motor guarda, ao criar a névoa, o que existe de sombra naquele instante. No primeiro andar que o jogo carrega ainda não
## há nenhuma: quem continuava a fita na Vila ou nas Piscinas via o sol atravessar as paredes e tudo leitoso, até a névoa ser
## refeita por acaso (mudar o tamanho da janela, por exemplo). Aqui ela só nasce com o andar já desenhado.
func _nevoa_depois(deste: Environment) -> void:
	deste.volumetric_fog_enabled = false
	for i in 6:
		await get_tree().process_frame
	if ambiente == deste:
		deste.volumetric_fog_enabled = _nevoa and int(Game.get_setting("volumetric_fog", 2)) > 0


# ================================================================= andares e escadas
func trocar_andar(bloco: String, ponto := "") -> void:
	trocando = true
	player.set_travel_lock(true)
	player.set_night_vision(false)
	hud.set_prompt("")
	hud.set_threat(0.0)
	_ameaca = 0.0
	if andar != null:
		remove_child(andar)
		andar.free()
		andar = null
		Fita02Andar.virar()
	sala = ""
	_zona = {}
	if not robo:
		await get_tree().process_frame
		await get_tree().process_frame
	var script: GDScript = load("%s%s.gd" % [_pasta_andares(), _andares()[bloco][0]])
	andar = script.new()
	andar.main = self
	andar.bloco = bloco
	andar.name = "Andar_" + bloco
	andar.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(andar)
	andar.construir()
	andar.fechar_lotes()
	Fita02Andar.soltar()
	_trocar_ambiente()
	if ponto == "" or not andar.pontos.has(ponto):
		ponto = "inicio" if andar.pontos.has("inicio") else str(andar.pontos.keys()[0])
	var p: Array = andar.pontos[ponto]
	player.teleport(p[0], p[1])
	player.camera.make_current()
	trilha.chegou(not save.d["salas"].any(func(s: String) -> bool: return s.begins_with(bloco)))
	save.d["andar"] = bloco
	save.d["ponto"] = ponto
	foto.mostrar_poses(save.d["poses"])
	foto.aquecer()
	player.battery = float(save.d["bateria"])
	vinheta()
	andar.ao_entrar()
	await get_tree().physics_frame
	await get_tree().physics_frame
	player.set_travel_lock(false)
	trocando = false
	_t_sala = 0.0
	if andar.has_method("_atualizar_objetivo"):      # sem isto a tela mostrava o objetivo do andar anterior
		andar.call("_atualizar_objetivo")
	andar_pronto.emit()


func destino_de(codigo: String) -> String:
	var e := Fita02Dados.escada(codigo)
	return str(e["para"])[0] if andar.bloco == str(e["de"])[0] else str(e["de"])[0]


## Escada que não abre pela foto do andar: o motivo, na voz dela.
const TRAVAS := {"E9": "Lençol amarrado em lençol, sumindo no escuro. Descer para buscar o quê? Ainda não sei."}


## O que ainda impede a escada: "" = livre.
func trava_da_escada(codigo: String) -> String:
	var e := Fita02Dados.escada(codigo)
	if andar.bloco != str(e["de"])[0]:
		return "" if codigo in save.d["escadas"] else "Só abre do outro lado."
	for x: String in e["exige"]:
		if not feito(x):
			if TRAVAS.has(codigo):
				return TRAVAS[codigo]
			return "Falta a foto daqui para o álbum. Uma por andar, foi o combinado." if x.begins_with("foto_") else "Ainda não. Deixei alguma coisa sem terminar aqui."
	return ""


func usar_passagem(codigo: String) -> void:
	if trocando or capturando:
		return
	var t := trava_da_escada(codigo)
	if t != "":
		tocar("trancado", -10.0)
		legenda(t)
		return
	var destino := destino_de(codigo)
	var nova: bool = not codigo in save.d["escadas"]
	trocando = true
	player.set_travel_lock(true)
	await escurecer(1.0, 0.6)
	tocar("escada_desce", -8.0)
	_letreiro(_andares()[destino][1], _andares()[destino][2])
	await esperar(1.0 if pressa else 2.4)
	if nova:
		save.d["escadas"].append(codigo)
	await trocar_andar(destino, codigo)
	gravar()
	_letreiro("", "")
	await escurecer(0.0, 0.9)
	if nova and FRASES.has(codigo):
		falas(FRASES[codigo])


## Outro andar por um caminho que não é escada numerada (portão do jardim, alçapão no céu).
## some/espera em segundos; texto aparece na tela escura.
func descer_para(destino: String, ponto := "inicio", some := 0.8, espera := 2.0, texto := "") -> void:
	if trocando or capturando:
		return
	trocando = true
	player.set_travel_lock(true)
	await escurecer(1.0, some)
	_letreiro(_andares()[destino][1], texto if texto != "" else str(_andares()[destino][2]))
	await esperar(0.1 if pressa else espera)
	await trocar_andar(destino, ponto)
	gravar()
	_letreiro("", "")
	await escurecer(0.0, 1.4)


func _voltar_ao_ponto() -> void:
	await escurecer(1.0, 0.3)
	_soltar_pausa()
	if jogando != null:
		levantar()
	await trocar_andar(save.d["andar"], save.d["ponto"])
	await escurecer(0.0, 0.6)


## A fita fecha: nada dela fica na placa enquanto o jogador está na área de trabalho ou na outra fita.
func _exit_tree() -> void:
	Fita02Andar.virar()
	Fita02Andar.soltar()


func sair() -> void:
	save.d["bateria"] = player.battery
	gravar()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Engine.set_meta("dm_volta_fita02", str(save.d["final"]) if andar != null and andar.bloco == "l" else "")
	get_tree().change_scene_to_file("res://scenes/asfitas.tscn")


# ================================================================= progresso
func tem(item: String) -> bool:
	return item in save.d["itens"]


## Já teve o item, já marcou ou já fotografou.
func feito(id: String) -> bool:
	return save.d["marcas"].has(id) or save.d["album"].has(id)


func marcado(id: String) -> bool:
	var v: Variant = save.d["marcas"].get(id, false)
	match typeof(v):
		TYPE_NIL: return false
		TYPE_BOOL, TYPE_INT, TYPE_FLOAT: return bool(v)
		TYPE_STRING: return v != ""
	return true                                   # lista ou dicionário guardado conta como marcado


func valor(id: String, padrao: Variant = null) -> Variant:
	return save.d["marcas"].get(id, padrao)


func marcar(id: String, v: Variant = true) -> void:
	var novo: bool = save.d["marcas"].get(id) != v
	save.d["marcas"][id] = v
	if novo:
		gravar()
		marcou.emit(id)


func ganhar(item: String, silencioso := false) -> void:
	if item in save.d["itens"]:
		return
	save.d["itens"].append(item)
	save.d["marcas"][item] = true
	gravar()
	var it := Fita02Dados.item(item)
	if not silencioso:
		tocar("item_pega", -9.0)
		hud.toast("+ %s   ·   %s" % [str(it.get("nome", item)), Game.key_label("inventory", "TAB")])
	ganhou.emit(item)
	marcou.emit(item)


func gastar(item: String) -> void:
	save.d["itens"].erase(item)
	gravar()


func gravar() -> void:
	if robo and save.d.get("_sem_disco", false):
		return
	save.d["bateria"] = player.battery
	save.gravar()


## Para testes e para --tudo: dá tudo o que o caminho da história entrega antes deste andar.
func dar_tudo_antes_de(bloco: String) -> void:
	var ordem := "abcdefghijkl"
	var vem := {}                                     # item -> de que andar ele sai
	for s: Dictionary in Fita02Dados.salas()["salas"]:
		for g: String in s["da"]:
			vem[g] = ordem.find(s["bloco"])
	for s: Dictionary in Fita02Dados.salas()["salas"]:
		if ordem.find(s["bloco"]) >= ordem.find(bloco):
			continue
		for g: String in s["da"]:
			if (s["da"][g] as Array).any(func(x: String) -> bool: return int(vem.get(x, -1)) >= ordem.find(bloco)):
				continue                                  # o cabo azul das Piscinas só sai com a lista do Hotel
			if g.begins_with("foto_") and FOTOS.has(g):
				save.d["album"][g] = ""
			elif not Fita02Dados.item(g).is_empty() and not g in save.d["itens"]:
				save.d["itens"].append(g)
			save.d["marcas"][g] = true
	for e: Dictionary in Fita02Dados.salas()["escadas"]:
		if ordem.find(str(e["para"])[0]) <= ordem.find(bloco) and ordem.find(str(e["de"])[0]) < ordem.find(bloco) and not e["codigo"] in save.d["escadas"]:
			save.d["escadas"].append(e["codigo"])


## Nomes das dez fotos do álbum (a ordem do dicionário FOTOS).
func fotos_do_album() -> Array:
	return FOTOS.keys()


# ================================================================= texto na tela
func objetivo(t: String) -> void:
	if save.d["objetivo"] == t:
		return
	save.d["objetivo"] = t
	hud.set_objective(t, true)
	gravar()


## Fala/pensamento curto. quem = "" é a Oribela.
func legenda(t: String, seg := 0.0, quem := "") -> void:
	_fala_id += 1
	_mostrar_fala(t, seg, quem)


func _mostrar_fala(t: String, seg: float, quem: String) -> float:
	var s := seg if seg > 0.0 else clampf(1.5 + t.length() * 0.058, 2.4, 9.0)
	historico.append(t)
	hud.subtitle(t, s)
	var n: Label = hud.get("_sub_note")
	if n != null:
		n.text = quem
		n.visible = quem != ""
		n.add_theme_color_override("font_color", Color("d9b36a"))      # quem fala: o cinza do OSD sumia no escuro
	return s


## Várias falas em sequência; uma fala nova cancela a sequência antiga. Cada item: "texto" ou [texto, segundos, quem].
func falas(linhas: Array) -> void:
	_fala_id += 1
	var eu := _fala_id
	for l: Variant in linhas:
		var a: Array = l if l is Array else [l]
		var s := _mostrar_fala(str(a[0]), float(a[1]) if a.size() > 1 else 0.0, str(a[2]) if a.size() > 2 else "")
		await esperar(0.05 if pressa else s + 0.25)
		if eu != _fala_id:
			return


## Dica de tecla no rodapé. pares: ["CTRL", "agachar", ...]. Some sozinha.
func dica(pares: Array, seg := 7.0) -> void:
	if _dica != null and is_instance_valid(_dica):
		_dica.queue_free()
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	c.offset_top = -272                              # acima das duas linhas da legenda, que nascem no mesmo canto
	c.offset_bottom = -222
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var placa := PanelContainer.new()                # fundo escuro: a letra fina sumia em chão claro
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.015, 0.014, 0.013, 0.70)
	sb.set_content_margin_all(9)
	sb.content_margin_left = 16
	sb.content_margin_right = 8
	placa.add_theme_stylebox_override("panel", sb)
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var linha := HorrorUI.key_hints(pares)
	for l: Node in linha.get_children():
		if l is Label:
			l.add_theme_color_override("font_color", HorrorUI.INK)
	placa.add_child(linha)
	c.add_child(placa)
	hud.add_child(c)
	_dica = c
	c.modulate.a = 0.0
	var tw := c.create_tween()
	tw.tween_property(c, "modulate:a", 1.0, 0.35)
	tw.tween_interval(seg)
	tw.tween_property(c, "modulate:a", 0.0, 0.6)
	tw.tween_callback(c.queue_free)


## A dica de teclas sobe junto com a legenda: três linhas em letra grande chegam aonde ela mora. E cresce com a escala do OSD.
func _ajeitar_dica() -> void:
	if _dica == null or not is_instance_valid(_dica):
		return
	var e := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	var topo := -272.0
	for k: String in ["_sub_note", "_subtitle"]:
		var l := hud.get(k) as Label
		if l != null and l.is_visible_in_tree() and l.text != "":
			topo = minf(topo, l.get_global_rect().position.y - get_viewport().get_visible_rect().size.y - 12.0 - 25.0 * (e + 1.0))
	_dica.offset_top = topo
	_dica.offset_bottom = topo + 50.0
	_dica.pivot_offset = _dica.size * 0.5
	_dica.scale = Vector2.ONE * e


## Pista que vai para o diário, uma vez só.
func anotar(chave: String, texto: String) -> void:
	for n: Array in save.d["notas"]:
		if n[0] == chave:
			return
	save.d["notas"].append([chave, texto, andar.bloco if andar != null else ""])
	gravar()
	tocar("lapis", -14.0)
	hud.toast("anotado no diário   ·   %s" % Game.key_label("journal", "J"))


## Anota a pista do fluxograma que sai da sala `de` e serve na sala `para`.
func pista(de: String, para: String) -> void:
	for p: Dictionary in Fita02Dados.salas()["pistas"]:
		if p["de"] == de and p["para"] == para:
			anotar(de + "_" + para, p["texto"] + ".")


## Libera a página do diário do Setor 05 ("501".."512").
func diario(pacote: String) -> void:
	if pacote in save.d["diario"]:
		return
	save.d["diario"].append(pacote)
	gravar()
	tocar("caderno_vira", -12.0)
	hud.toast("nova página no diário   ·   %s" % Game.key_label("journal", "J"))


# ================================================================= janelas (todas com await)
func ler(titulo: String, texto := "", imagens := [], o := {}) -> void:
	historico.append(titulo + "\n" + texto)
	await janelas.leitura(titulo, texto, imagens, o)


func digitar(titulo: String, dica_ := "", o := {}) -> String:
	if robo:
		await get_tree().process_frame
		return str(respostas.pop_front()) if not respostas.is_empty() else ""
	return await janelas.digitar(titulo, dica_, o)


func escolher(titulo: String, opcoes: Array, o := {}) -> int:
	historico.append(titulo)
	if robo:
		await get_tree().process_frame
		var r: Variant = respostas.pop_front() if not respostas.is_empty() else -1
		if r is String:
			for i in opcoes.size():
				if str(opcoes[i]).containsn(r):
					return i
			return -1
		return int(r)
	return await janelas.escolher(titulo, opcoes, o)


## Telefonema ou conversa parada. linhas: [quem, texto] (quem "" = Oribela). som: prefixo das vozes ("voz" usa voz_1..8).
func ligacao(linhas: Array, som := "voz") -> void:
	for l: Array in linhas:
		historico.append(str(l[1]))
	if robo:
		await get_tree().process_frame
		return
	await janelas.ligacao(linhas, som)


## Janela feita pelo andar (um Control que emite `fechar`). Pausa o mundo enquanto está aberta.
func janela(c: Control) -> Variant:
	return await janelas.abrir(c)


# ================================================================= captura e descanso
func ameaca(v: float) -> void:
	_ameaca = maxf(_ameaca, v)


## A criatura chama a cada quadro enquanto estiver indo atrás dela: é o que acende a música de perseguição.
func caca() -> void:
	trilha.caca()


## bicho = quem pegou: ele aparece meio segundo em cima da lente antes de a fita cortar.
func capturar(frase := "", quem := "", bicho: Node3D = null) -> void:
	if capturando or trocando or sem_ameacas:
		return
	capturando = true
	if jogando != null:
		levantar()
	janelas.fechar_tudo()
	caderno.fechar()
	player.set_travel_lock(true)
	player.set_night_vision(false)
	vhs.pulse("burst")
	vhs.pulse("roll")
	trilha.corta()
	tocar("captura", -5.0)
	save.d["capturas"] = int(save.d["capturas"]) + 1
	Controle.vibra(0.5, 1.0, 0.6)
	if calmo or bool(Game.get_setting("reduce_motion", false)):
		await escurecer(1.0, 0.45)                    # sem o bote: a imagem só apaga
	elif bicho != null and not robo and DisplayServer.get_name() != "headless":
		await _bote(bicho)
	else:
		await escurecer(1.0, 0.14)
	_letreiro("", frase)
	await esperar(0.2 if pressa else 2.6)
	var p: Array = andar.volta_da_captura(bicho) if andar.has_method("volta_da_captura") else []
	if p.is_empty():
		p = ponto_volta()
	player.teleport(p[0], p[1])
	andar.ao_renascer()
	if andar.has_method("cena_da_volta") and not pressa and not robo and DisplayServer.get_name() != "headless":
		_letreiro("", "")
		await andar.cena_da_volta(bicho)
	hud.set_threat(0.0)
	_ameaca = 0.0
	gravar()
	_letreiro("", "")
	await escurecer(0.0, 0.8)
	player.set_travel_lock(false)
	capturando = false
	if quem != "":
		legenda(quem)


## Quem não se mexe quando olham para ele: a câmera vira, e a fita pula de uma imagem parada para outra mais perto.
func _bote_parado(b: Node3D) -> void:
	var olho: Transform3D = player.camera.global_transform
	var para := b.global_position - player.global_position
	para.y = 0.0
	para = para.normalized() if para.length() > 0.2 else -player.global_basis.z
	var era := b.global_transform
	var cam := Camera3D.new()
	cam.fov = player.camera.fov
	cam.near = 0.03
	cam.far = player.camera.far
	cam.cull_mask = player.camera.cull_mask
	add_child(cam)
	cam.global_transform = olho
	cam.make_current()
	var l := OmniLight3D.new()
	l.light_color = Color("fff1de")
	l.light_energy = 0.55
	l.omni_range = 2.8
	l.light_specular = 0.2
	add_child(l)
	var chao := Vector3(olho.origin.x, player.global_position.y, olho.origin.z)
	var q0 := olho.basis.get_rotation_quaternion()
	for q: Array in b.quadros_do_bote():
		b.pose(q[0])
		b.global_position = chao + para * (float(q[1]) + 0.16)
		b.global_rotation = Vector3(0, atan2(-para.x, -para.z), 0)
		vhs.pulse("tracking")
		tocar("maneq_trava", -6.0, 0.9)
		var alvo: Vector3 = b.rosto()
		var q1 := (Basis.looking_at(alvo - olho.origin) * Basis(Vector3.BACK, float(q[3]))).get_rotation_quaternion()
		var t := 0.0
		while t < float(q[2]):
			await get_tree().process_frame
			t += minf(get_process_delta_time(), 0.05)
			cam.global_basis = Basis(q0.slerp(q1, smoothstep(0.0, 0.12, t)))
			l.global_position = olho.origin + Vector3(0, 0.12, 0) - para * 0.10
		q0 = q1
	_veu.color.a = 1.0
	cam.queue_free()
	l.queue_free()
	player.camera.make_current()
	b.global_transform = era


## A câmera vira para o rosto de quem pegou, as mãos passam da lente, e a imagem apaga. Põe tudo de volta no preto.
func _bote(b: Node3D) -> void:
	if b.has_method("quadros_do_bote"):
		await _bote_parado(b)
		return
	var es: Skeleton3D = null
	for n: Skeleton3D in b.find_children("*", "Skeleton3D", true, false):
		es = n
	var osso := es.find_bone("cabeca") if es != null else -1
	if osso < 0:
		await escurecer(1.0, 0.14)
		return
	var olho: Transform3D = player.camera.global_transform
	var para := b.global_position - player.global_position
	para.y = 0.0
	if para.length() < 0.3:
		para = -player.global_basis.z
	para = para.normalized()
	var era := b.global_transform
	var esc := es.global_basis.get_scale().y
	b.visible = true
	var perto: float = float(b.get("bote_perto")) if "bote_perto" in b else 0.50      # até onde o rosto chega
	var chao := Vector3(olho.origin.x, player.global_position.y, olho.origin.z)
	b.global_position = chao + para * (perto + 0.55) * esc
	b.global_rotation = Vector3(0, atan2(-para.x, -para.z), 0)
	var camadas := {}
	for v: VisualInstance3D in b.find_children("*", "VisualInstance3D", true, false):      # quem só existe no espelho aparece aqui
		camadas[v] = v.layers
		v.layers |= 1
	var ap := b.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var gesto := ""
	for a: String in ["abraco", "pega"]:
		if ap != null and ap.has_animation(a):
			gesto = a
	var cam := Camera3D.new()
	cam.fov = player.camera.fov
	cam.near = 0.03
	cam.far = player.camera.far
	cam.cull_mask = player.camera.cull_mask
	add_child(cam)
	cam.global_transform = olho
	cam.make_current()
	var luz_dele := OmniLight3D.new()      # a lanterna dela batendo no rosto dele
	luz_dele.light_color = Color("fff1de")
	luz_dele.light_energy = 0.0
	luz_dele.omni_range = 2.6
	luz_dele.light_specular = 0.25
	add_child(luz_dele)
	var t := 0.0
	while t < BOTE:
		await get_tree().process_frame
		t += minf(get_process_delta_time(), 0.05)
		if gesto != "" and ap.current_animation != gesto:      # quem chamou pode mandar o bicho embora; até o preto ele fica
			ap.play(gesto, 0.10)
			ap.speed_scale = 1.5
		b.visible = true
		b.global_position = chao + para * (perto + 0.55 * (1.0 - ease(clampf(t / 0.42, 0.0, 1.0), 2.2))) * esc
		var rosto := (es.global_transform * es.get_bone_global_pose(osso)).origin + Vector3(0, 0.075 * esc, 0)
		var k := smoothstep(0.0, 0.16, t)
		cam.global_position = olho.origin - para * 0.06 * smoothstep(0.05, BOTE, t) + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * 0.006 * k
		cam.global_basis = Basis(olho.basis.get_rotation_quaternion().slerp(Basis.looking_at(rosto - cam.global_position, Vector3.UP).get_rotation_quaternion(), k))
		cam.rotate_object_local(Vector3.FORWARD, 0.10 * k)
		cam.fov = lerpf(player.camera.fov, 58.0, k)
		luz_dele.global_position = cam.global_position + Vector3(0, 0.10, 0) - para * 0.12
		var dist := cam.global_position.distance_to(rosto)
		luz_dele.light_energy = 0.80 * k * minf(1.0, dist * dist)      # perto demais, estouraria o rosto
	vhs.pulse("burst")
	await escurecer(1.0, 0.09)
	player.camera.make_current()
	cam.queue_free()
	luz_dele.queue_free()
	for v: VisualInstance3D in camadas:
		if is_instance_valid(v):
			v.layers = camadas[v]
	if is_instance_valid(b):
		b.global_transform = era
		if ap != null:
			ap.speed_scale = 1.0


## Onde ela acorda depois de capturada: a barraca do andar, se houver; senão, onde entrou.
func ponto_volta() -> Array:
	if andar.pontos.has("barraca"):
		return andar.pontos["barraca"]
	return andar.pontos.get(save.d["ponto"], andar.pontos.values()[0])


## Escurecido dos cantos do HUD. 0 = nada; 1 = o da Fita 01. Cada andar pode pedir o seu em ao_entrar().
func vinheta(v := 0.60) -> void:
	var n := hud.find_child("VinhetaV5", true, false) as CanvasItem
	if n != null:
		n.modulate.a = v


## Luz direcional de preenchimento (dá volume às paredes sem lanterna). 0 = sem ela.
func fill_luz(v: float) -> void:
	if _fill != null:
		_fill.light_energy = v
		_fill.visible = v > 0.001


func cor_ambiente(c: Color) -> void:
	ambiente.ambient_light_color = c


## Um andar pode mudar a luz de base (lâmpada acesa, dia). Isto vence a opção de gráficos.
func base_ambiente(energia: float, exp := -1.0) -> void:
	_amb_base = energia
	ambiente.set_meta("amb", energia)
	if exp > 0.0:
		_exp_base = exp
		ambiente.tonemap_exposure = exp


func descansar(ponto := "barraca") -> void:
	if trocando or capturando:
		return
	trocando = true
	player.set_travel_lock(true)
	tocar("barraca_ziper", -10.0)
	await escurecer(1.0, 0.5)
	tocar("descansar", -12.0)
	save.d["poses"] = Fita02Foto.POSES
	player.battery = 100.0
	save.d["ponto"] = ponto
	foto.mostrar_poses(save.d["poses"])
	gravar()
	await esperar(0.1 if pressa else 2.2)
	player.set_travel_lock(false)
	trocando = false
	await escurecer(0.0, 0.8)
	hud.flash_saved("● SALVO")
	legenda(FRASES_BARRACA[randi() % FRASES_BARRACA.size()])


# ================================================================= som
func tocar(nome: String, db := -8.0, tom := 1.0) -> AudioStreamPlayer:
	return Fita02Som.tocar(nome, db, tom)


## Ambiência do lugar (troca suave). "" = silêncio.
## O db que cada sala pede vale pela metade: assim a cama de som fica na altura da Fita 01 (perto de -37 dB)
## e a diferença entre uma sala abafada e uma viva continua, sem sala muda.
func ambiencia(nome: String, db := -14.0) -> void:
	if nome == _amb_nome:
		return
	db = db * 0.5 - 0.5
	_amb_nome = nome
	var velho := _amb[_amb_vez]
	_amb_vez = 1 - _amb_vez
	var novo := _amb[_amb_vez]
	var tw := create_tween().set_parallel()
	tw.tween_property(velho, "volume_db", -60.0, 1.6)
	tw.chain().tween_callback(velho.stop)
	if nome == "":
		return
	novo.stream = Fita02Som.fluxo(nome, true)
	if novo.stream != null:
		novo.volume_db = -50.0
		novo.play(randf() * maxf(0.0, novo.stream.get_length() - 1.0))
		create_tween().tween_property(novo, "volume_db", db, 1.6)


## O nome da ambiência que está tocando (a barraca toca a canção: lá a trilha não entra por cima).
func ambiencia_de_agora() -> String:
	return _amb_nome


func _eco(v: Array) -> void:
	Audio.call("_ensure_room_reverb")
	for f: Variant in Audio.get("_room_reverb_fx"):
		if f is AudioEffectReverb:
			var rv := f as AudioEffectReverb
			rv.room_size = float(v[0])
			rv.damping = float(v[1])
			rv.wet = float(v[2])
			rv.spread = float(v[3]) if v.size() > 3 else 0.7


# ================================================================= tela
## Opções > moldura 4:3: pilares pretos dos lados, por cima do vídeo e por baixo do HUD (igual à Fita 01).
func _montar_pilares() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 65
	add_child(cl)
	for k in 2:
		var c := ColorRect.new()
		c.color = Color.BLACK
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cl.add_child(c)
	var ajeita := func() -> void:
		cl.visible = bool(Game.get_setting("moldura_43", false))
		var t := get_viewport().get_visible_rect().size
		var larg := maxf(0.0, (t.x - t.y * 4.0 / 3.0) * 0.5)
		for k in 2:
			var c := cl.get_child(k) as ColorRect
			c.position = Vector2(0.0 if k == 0 else t.x - larg, 0.0)
			c.size = Vector2(larg, t.y)
	Game.settings_changed.connect(ajeita)
	get_viewport().size_changed.connect(ajeita)
	ajeita.call()


func _montar_veu() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 110
	add_child(cl)
	_veu = ColorRect.new()
	_veu.color = Color(0, 0, 0, 0)
	_veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cl.add_child(_veu)
	var cx := VBoxContainer.new()
	cx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cx.offset_left = 150
	cx.offset_right = -150
	cx.offset_bottom = -150
	cx.alignment = BoxContainer.ALIGNMENT_END
	cx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(cx)
	_veu_txt = HorrorUI.mono("", 24, HorrorUI.INK)
	_veu_txt.add_theme_font_override("font", HorrorUI.font_osd())
	cx.add_child(_veu_txt)
	_veu_sub = HorrorUI.italic("", 46, HorrorUI.INK)
	_veu_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cx.add_child(_veu_sub)


func _letreiro(cima: String, baixo: String) -> void:
	_veu_txt.text = cima.to_upper()
	_veu_sub.text = baixo


func escurecer(a: float, t: float) -> void:
	if _tw_veu != null:
		_tw_veu.kill()
	if pressa:
		t = minf(t, 0.05)
	_tw_veu = create_tween()
	_tw_veu.tween_property(_veu, "color:a", a, t)
	await esperar(t + 0.02)
	_veu.color.a = a


func esperar(seg: float) -> Signal:
	return get_tree().create_timer(maxf(seg, 0.01), true, false, false).timeout


func tremer(forca := 1.0, seg := 0.8) -> void:
	player.set("_scare_strength", clampf(forca, 0.0, 2.0))
	player.set("_scare_duration", seg)
	player.set("_scare_time", seg)
	Controle.vibra(forca * 0.5, forca * 0.35, minf(seg, 0.6))


# ================================================================= fliperama
func sentar(g: Fita02Gabinete) -> void:
	if jogando != null or trocando:
		return
	jogando = g
	player.cinematic = true
	hud.set_prompt("")
	_giro = 0.0
	_cam_jogo.global_transform = player.camera.global_transform
	_cam_jogo.fov = player.camera.fov
	_cam_jogo.make_current()
	var tw := create_tween().set_parallel()
	tw.tween_property(_cam_jogo, "global_transform", g.olhar(), 0.45).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_cam_jogo, "fov", 50.0, 0.45)
	Audio.play_sfx("switch", -12.0)
	dica([Game.key_label("interact", "E"), "jogar", Game.key_label("focus", "Z"), "olhar para trás", "ESC", "largar"], 6.0)


func levantar() -> void:
	if jogando == null:
		return
	jogando.jogo.direcao = Vector2i.ZERO
	save.d["jogos"][jogando.nome] = jogando.jogo.dados()
	gravar()
	jogando = null
	player.cinematic = false
	player.camera.make_current()


## 0 = olhando a tela, 1 = olhando para trás.
func olhando_para_tras() -> float:
	return _giro if jogando != null else 0.0


# ================================================================= quadro a quadro
func _process(delta: float) -> void:
	_ameaca = move_toward(_ameaca, 0.0, delta * 0.8)
	relogio += delta
	RenderingServer.global_shader_parameter_set("f02_tempo", relogio)
	var pe := player.global_position
	RenderingServer.global_shader_parameter_set("f02_pisada", Vector4(pe.x, pe.y, pe.z, 0.55))
	hud.visible = not (pausa.visible or caderno.visible or janelas.ocupada())
	foto.visible = hud.visible
	if get_tree().paused:
		return
	if andar != null and not trocando:
		save.d["tempo"] = float(save.d["tempo"]) + delta
	var seg := int(save.d["tempo"])
	hud.set_time("%d:%02d:%02d" % [seg / 3600, (seg / 60) % 60, seg % 60])
	hud.set_battery(player.battery_ratio())
	hud.set_threat(_ameaca)
	vhs.set_nv(player.nv_blend)
	ambiente.ambient_light_energy = lerpf(_amb_base, maxf(_amb_base * 1.5, 0.85), player.nv_blend)
	ambiente.tonemap_exposure = lerpf(_exp_base, _exp_base * 1.35, player.nv_blend)
	_t_sala -= delta
	if _t_sala <= 0.0 and andar != null and not trocando:
		_t_sala = 0.2
		_ver_sala()
	_ajeitar_dica()
	if jogando == null:
		hud.set_prompt("" if trocando or capturando else player.current_prompt)
		return
	var v := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	jogando.jogo.direcao = Vector2i.ZERO
	if v.length() > 0.3:
		jogando.jogo.direcao = Vector2i(int(signf(v.x)), 0) if absf(v.x) > absf(v.y) else Vector2i(0, int(signf(v.y)))
	# virar o rosto não pausa o jogo: é o preço de conferir quem está atrás
	var antes := _giro
	_giro = move_toward(_giro, 1.0 if Input.is_action_pressed("focus") else 0.0, delta * 4.5)
	if _giro > 0.0 or antes > 0.0:
		var b := jogando.olhar()
		var atras := b.rotated_local(Vector3.UP, PI).translated(jogando.global_basis.z * 0.25 + Vector3.UP * 0.25)
		_cam_jogo.global_transform = b.interpolate_with(atras, smoothstep(0.0, 1.0, _giro))
		_cam_jogo.fov = lerpf(50.0, 72.0, _giro)


func _input(ev: InputEvent) -> void:
	# A Fita 02 não tem visão noturna nem rebobinamento na tecla: quem cuida é a pausa. Numa janela, F, R e Q são letras.
	if em_janela():
		return
	for a: String in ["night_vision", "rewind", "mic"]:
		if ev.is_action_pressed(a):
			get_viewport().set_input_as_handled()
			return


func _ver_sala() -> void:
	var p := player.global_position + Vector3.UP
	var melhor := {}
	var vol := INF
	for z: Dictionary in andar.zonas:
		var cx: AABB = z["caixa"]
		if cx.has_point(p) and cx.get_volume() < vol:
			vol = cx.get_volume()
			melhor = z
	if melhor.is_empty() or is_same(melhor, _zona):
		return
	_zona = melhor
	var o: Dictionary = melhor["o"]
	if o.has("piso"):
		player.set_surface(o["piso"])
	if o.has("eco"):
		_eco(o["eco"])
	if o.has("amb"):
		ambiencia(o["amb"], float(o.get("amb_db", -14.0)))
	if melhor["id"] == sala:
		return
	sala = melhor["id"]
	if not sala in save.d["salas"]:
		save.d["salas"].append(sala)
		if o.get("nome", true):
			hud.set_room(str(Fita02Dados.sala(sala).get("nome", "")))
	entrou_na_sala.emit(sala)


func _soltar_pausa() -> void:
	get_tree().paused = false
	Input.mouse_mode = Game.capture_mode()


## Há janela, caderno ou pausa na frente do jogo? (o controle troca de papel: cursor e setas em vez de andar e olhar)
func em_janela() -> bool:
	return janelas.ocupada() or caderno.visible or pausa.visible


func livre() -> bool:
	return not (trocando or capturando or janelas.ocupada() or caderno.visible or pausa.visible)


func _unhandled_input(ev: InputEvent) -> void:
	if janelas.ocupada() or caderno.visible:
		return
	if Game.quer_sair(ev):
		if jogando != null:
			levantar()
		elif pausa.visible:
			if pausa.options_open():
				pausa.close_options()
			else:
				pausa.resume()
		elif not trocando and not capturando:
			get_tree().paused = true
			pausa.open()
		get_viewport().set_input_as_handled()
		return
	if get_tree().paused or trocando or capturando:
		return
	if jogando != null:
		var j := jogando.jogo
		if (ev.is_action_pressed("interact") or ev.is_action_pressed("acionar")) and not ev.is_echo():
			if j.estado == Fita02Minijogo.JOGANDO:
				j.acionar()
			else:
				j.iniciar()
		for a: Array in [["move_left", Vector2i.LEFT], ["move_right", Vector2i.RIGHT], ["move_forward", Vector2i.UP], ["move_back", Vector2i.DOWN]]:
			if ev.is_action_pressed(a[0]) and not ev.is_echo():
				j.apertar(a[1])
		return
	if player.cinematic or player.travel_lock:
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and feito("camera"):
		player.mudar_zoom(1 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
	elif ev.is_action_pressed("foto") and feito("camera"):
		foto.tirar()
	elif ev.is_action_pressed("inventory"):
		caderno.abrir("mochila")
	elif ev.is_action_pressed("journal"):
		caderno.abrir("diario")
	elif ev.is_action_pressed("map"):
		caderno.abrir("mapa")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and andar != null:
		gravar()
