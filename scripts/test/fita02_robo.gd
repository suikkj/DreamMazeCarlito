extends Node
## Robô que joga um andar inteiro com as próprias pernas: anda pela malha de navegação com as teclas, mira, aperta E,
## fotografa e usa a escada. Prova que dá para terminar e que o save guarda o estado.
##   bash C:/dm-work/f02/g.sh 600 --headless scenes/fita02.tscn -- --robo=c            (um andar, com tudo o que vem antes)
##   ... --robo=tudo     a fita inteira, do começo ao fim, um save só
##   --coletas=<pasta> (com janela): fotografa cada objeto antes e depois de ela pegar; coletas.sh monta a folha
##   --ritmo (com janela): tempo de cada quadro enquanto joga; lista os lentos com sala e lugar
##   opções: --ponto=E2  --com-ameacas  --fotos=C:/pasta (precisa de janela)  --vel=8
##
## Passos que o andar devolve em roteiro():
##   ["ir", Vector3 ou "ponto"]          anda até lá
##   ["usar", "trecho do texto"]         acha a interação ligada mais próxima, chega, mira e aperta E
##   ["usar", "trecho", Vector3]         idem, a mais perto daquele ponto
##   ["foto", "id"]  ou ["foto", "id", Vector3 de onde tirar]
##   ["responder", valor, ...]           enche a fila de digitar()/escolher() (texto parcial da opção ou índice)
##   ["fazer", Callable]                 atalho para o que só um humano faz (minijogo). Use pouco
##   ["esperar", Callable, segundos]     espera virar true
##   ["conferir", "texto", Callable]     PASS/FAIL
##   ["item", "id"]                      PASS se feito(id)
##   ["agachar", true/false]
##   ["emenda", Vector3 | Callable]      anda até a emenda do corredor que se repete levá-la embora (null = nada a fazer)
##   ["reto", Array | Callable -> Array] linha reta pelos pontos
##   ["recarregar"]                      sai e volta pelo save, no mesmo andar
##   ["abrir", "NOME"]                   abre a porta se ela estiver fechada
##   ["passagem", "E3"]                  usa a escada; o robô confere que trocou de andar
##   ["visita", "E9", "roteiro_visita"]  desce, faz os passos que o outro andar devolve (o último é a volta) e continua daqui

var main: Node
var args := {}
var falhas := 0
var passos := 0
var _dir := ""
var _col := ""                    # --coletas: pasta dos pares antes/depois
var _n := 0
var _vel := 8.0
var capturas := 0
var regras: RefCounted           # com --com-ameacas: joga pela regra de cada criatura (fita02_regras.gd)
var _em_gesto := false
var _ritmo := false              # --ritmo: mede cada quadro enquanto joga
var _rit := {}
var _rit_lentos := []
var _rit_t := 0
var _rit_pula := 20
var _rit_gesto := ""


## Cada captura fica no log: em que sala foi, onde ela acordou e o que sobrou do save.
func _process(_delta: float) -> void:
	if not is_instance_valid(main) or main.is_queued_for_deletion():
		return
	if _ritmo:
		_mede_ritmo()
	var n := int(main.save.d["capturas"])
	if n > capturas:
		capturas = n
		var j: PlayerCharacter = main.player
		print("[ROBO] CAPTURA %d no andar %s, sala %s, em %s | %s" % [n, main.andar.bloco, main.sala, j.global_position.snappedf(0.1), _bichos()])
	elif n < capturas:
		capturas = n


## --ritmo (com janela): o tempo de cada quadro enquanto o robô joga. Média esconde engasgo; aqui cada quadro lento
## sai com a sala e o lugar. Troca de andar fica de fora: a tela está preta e o jogo carrega.
func _mede_ritmo() -> void:
	var ag := Time.get_ticks_usec()
	var ms := (ag - _rit_t) / 1000.0
	_rit_t = ag
	if main.trocando or main.andar == null or main.player == null:
		_rit_pula = 20
		return
	if _rit_pula > 0:
		_rit_pula -= 1
		return
	var b: String = main.andar.bloco
	if not _rit.has(b):
		_rit[b] = []
	(_rit[b] as Array).append(ms)
	if ms > 16.7:
		_rit_lentos.append([ms, b, str(main.sala), main.player.global_position.snappedf(0.1), str(main.save.d["tempo"]).pad_decimals(0), int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW)) + int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE)) + int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_MESH)), _rit_gesto])


func _diz_ritmo() -> void:
	for b: String in _rit:
		var v: Array = (_rit[b] as Array).duplicate()
		v.sort()
		var n := v.size()
		print("[RITMO] %s quadros=%d mediano=%.1f p99=%.1f p99,9=%.1f pior=%.1f acima_de_16,7ms=%d acima_de_33ms=%d" % [b, n, v[n / 2], v[int(n * 0.99)], v[int(n * 0.999)], v[-1],
			v.filter(func(x: float) -> bool: return x > 16.7).size(), v.filter(func(x: float) -> bool: return x > 33.4).size()])
	_rit_lentos.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	for x: Array in _rit_lentos.slice(0, 40):
		print("[RITMO]   %.1f ms  andar %s sala %s em %s  aos %s s  pipelines=%d  depois de: %s" % x)


func _bichos() -> String:
	var s := ""
	for b: Node in get_tree().get_nodes_in_group("fita02_ameaca"):
		if (b as Node3D).visible:
			var nome: String = str(b.get("quem")) if b.get("quem") != null else (b.get_script() as Script).resource_path.get_file()
			s += "%s %s %.1f m  " % [nome, str(b.get("estado")) if "estado" in b else "", (b as Node3D).global_position.distance_to(main.player.global_position)]
	return s


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_dir = str(args.get("fotos", ""))
	_col = str(args.get("coletas", ""))
	if _col != "":
		DirAccess.make_dir_recursive_absolute(_col)
	_vel = float(args.get("vel", 8))
	if _dir != "":
		DirAccess.make_dir_recursive_absolute(_dir)
		_vel = minf(_vel, 3.0)
		main.janelas.mostrou.connect(func(n: String) -> void: _captura("janela_" + n))
	main.sem_ameacas = not args.has("com-ameacas")
	if not main.sem_ameacas and not args.has("sem-regra"):
		regras = preload("res://scripts/test/fita02_regras.gd").new()
		regras.main = main
	_ritmo = args.has("ritmo")
	if _ritmo:
		_vel = float(args.get("vel", 4))
		Game.set_setting("vsync", 0, false)
		Game.set_setting("max_fps", 0, false)
		Engine.max_fps = 0
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.time_scale = _vel
	Engine.physics_ticks_per_second = int(60 * _vel)
	Engine.max_physics_steps_per_frame = 64
	if main._fita() == "fita01":
		Fita01Save.limpar()
	else:
		Fita02Save.apagar()
	_rodar()


func _ok(nome: String, v: bool, info := "") -> bool:
	if _refaz_gesto and not v and nome.begins_with("usar"):
		print("[ROBO] AVISO gesto já estava feito: %s" % nome)
		return true
	print("[ROBO] %s %s %s" % ["PASS" if v else "FAIL", nome, info])
	_rit_gesto = nome
	passos += 1
	falhas += int(not v)
	return v


func _rodar() -> void:
	await get_tree().process_frame
	var qual := str(args["robo"])
	if qual == "escadas":
		await _escadas()
		print("[ROBO] FIM passos=%d falhas=%d" % [passos, falhas])
		get_tree().quit(1 if falhas > 0 else 0)
		return
	if qual in ["revisita", "faltas", "corda", "quina"]:
		await call("_" + qual, str(args.get("save", "")))
		print("[ROBO] FIM passos=%d falhas=%d" % [passos, falhas])
		get_tree().quit(1 if falhas > 0 else 0)
		return
	var fila := "abcdefghijkl" if qual == "tudo" else qual
	main.save.d["aviso"] = true
	main.save.d["abertura"] = true
	if qual != "tudo":
		main.dar_tudo_antes_de(qual[0])
	await main.trocar_andar(fila[0], str(args.get("ponto", "")))
	main.gravar()
	if args.has("prova"):                             # --prova=x,y,z:x,y,z:...;x,y,z:...  larga ela no primeiro ponto de cada trilha e anda pelos outros
		await _espera_nav()
		await _fis(480)
		for c: String in str(args.get("corpo", "")).split(",", false):      # --corpo=floor_block_on_wall:false,safe_margin:0.01  experimenta uma propriedade
			main.player.set(c.get_slice(":", 0), str_to_var(c.get_slice(":", 1)))
			print("[PROVA] corpo.", c.get_slice(":", 0), " = ", main.player.get(c.get_slice(":", 0)))
		var res := {}
		for t: String in str(args["prova"]).split(";", false):
			var ps := Array(t.split(":")).map(func(q: String) -> Vector3:
				var c := q.split_floats(",")
				return Vector3(c[0], c[1], c[2]))
			main.player.teleport(ps[0], 0.0)
			await _fis(20)
			var f: String = await _trilha(ps.slice(1), float(args.get("folga", "0.35")))
			res[f] = int(res.get(f, 0)) + 1
			print("[PROVA] de %s: '%s' em %s" % [(ps[0] as Vector3).snappedf(0.01), f, main.player.global_position.snappedf(0.01)])
		print("[PROVA] soma: ", res)
		get_tree().quit(0)
		return
	if args.has("empurra"):
		await _empurra()
		print("[ROBO] FIM passos=%d falhas=%d" % [passos, falhas])
		get_tree().quit(1 if falhas > 0 else 0)
		return
	if args.has("portas"):
		await _portas()
		print("[ROBO] FIM passos=%d falhas=%d" % [passos, falhas])
		get_tree().quit(1 if falhas > 0 else 0)
		return
	if args.has("areas"):
		await _espera_nav()
		await _fis(480)                               # o servidor de navegação publica a malha alguns quadros depois
		_varre_areas()
		get_tree().quit(0)
		return
	if args.has("quebra"):
		await _quebrar()
		print("[ROBO] FIM passos=%d falhas=%d capturas=%d tempo_de_jogo=%.0fs" % [passos, falhas, capturas, float(main.save.d["tempo"]) * 1.0])
		get_tree().quit(1 if falhas > 0 else 0)
		return
	for b in fila:
		if not _ok("chegou ao andar " + b, main.andar != null and main.andar.bloco == b, "está em %s | objetivo: %s" % [main.andar.bloco, main.save.d["objetivo"]]):
			if qual == "tudo":
				break
		await _andar(b)
	if not Fita02Som.faltando.is_empty():
		print("[ROBO] sons faltando: ", Fita02Som.faltando.keys())
	if _ritmo:
		_diz_ritmo()
	print("[ROBO] FIM passos=%d falhas=%d capturas=%d tempo_de_jogo=%.0fs" % [passos, falhas, capturas, float(main.save.d["tempo"]) * 1.0])
	get_tree().quit(1 if falhas > 0 else 0)


# ================================================================= portas (--robo=<andar> --portas)
## Livre: a cápsula dela não encosta em nada sólido ali.
func _livre_em(p: Vector3, raio := 0.24) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = raio
	cap.height = 1.3
	q.shape = cap
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, 1.0, 0))
	q.collision_mask = 1 | 128
	q.exclude = [main.player.get_rid()]
	return main.player.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## Cada porta do andar: a malha passa por ela? E abrir e fechar com ela na frente, atrás e no vão a deixa presa?
func _portas() -> void:
	await _espera_nav()
	await _fis(480)
	var j: PlayerCharacter = main.player
	for n: Node in main.andar.find_children("*", "Fita02Porta", true, false):
		var p := n as Fita02Porta
		if not p.is_visible_in_tree():
			continue
		var nome := "%s %s em %s" % [str(p.o.get("nome", "PORTA")), str(p.o.get("id", "")), p.global_position.snappedf(0.1)]
		var frente := p.to_global(Vector3(0, 0.05, 1.0))
		var atras := p.to_global(Vector3(0, 0.05, -1.0))
		if main.andar.nav != null and _livre_em(frente) and _livre_em(atras):
			for aberta: bool in [false, true]:
				if p.aberta != aberta:
					p.mover(aberta)
				await _fis(70)
				var rota: PackedVector3Array = main.andar.caminho(frente, atras)
				var total := 0.0
				for i in range(1, rota.size()):
					total += rota[i].distance_to(rota[i - 1])
				var fim := Vector2(rota[-1].x - atras.x, rota[-1].z - atras.z).length() if not rota.is_empty() else 99.0
				var passa := fim < 0.8 and total < 5.0
				_ok("%s: malha com ela %s" % [nome, "aberta" if aberta else "fechada"], passa == aberta, "sobra %.1f m, rota %.1f m" % [fim, total])
			p.mover(false)
			await _fis(60)
		if p.o.has("id"):
			main.save.d["marcas"][str(p.o["id"])] = true
		for onde: Array in [["frente", 0.75], ["atrás", -0.75], ["vão", 0.0], ["frente, encostada", 0.40], ["atrás, encostada", -0.40]]:
			if p.aberta != (onde[0] == "vão"):               # no vão ela já está aberta: o gesto é fechar em cima dela
				j.teleport(p.to_global(Vector3(0, 0.05, 2.5)), 0.0)
				await _fis(4)
				p.usar()
				await _fis(60)
			var de := p.to_global(Vector3(0, 0.05, float(onde[1])))
			if not _livre_em(de + Vector3(0, 0.02, 0)):
				continue
			j.teleport(de, p.global_rotation.y)
			await _fis(6)
			p.usar()
			await _fis(70)
			var foi := Vector2(j.global_position.x - de.x, j.global_position.z - de.z).length()
			var solta := _livre_em(j.global_position, 0.18)
			if foi > 0.9 or not solta or absf(j.global_position.y - de.y) > 0.4:
				_ok("%s: usar com ela %s" % [nome, onde[0]], false, "foi parar a %.2f m, %s" % [foi, "solta" if solta else "PRESA em sólido"])
			else:
				passos += 1


# ================================================================= as 14 escadas, ida e volta (--robo=escadas)
func _escadas() -> void:
	main.save.d["aviso"] = true
	main.save.d["abertura"] = true
	for e: Dictionary in Fita02Dados.salas()["escadas"]:
		var cod: String = e["codigo"]
		var de := str(e["de"])[0]
		var para := str(e["para"])[0]
		main.save.d["escadas"] = []
		main.save.d["marcas"] = {}
		main.save.d["itens"] = []
		main.save.d["album"] = {}
		# antes de abrir: do lado de lá ela não sai; do lado de cá, só com o que a escada pede
		await main.trocar_andar(para, cod)
		_ok("%s trancada pelo lado %s" % [cod, para], main.trava_da_escada(cod) != "", main.trava_da_escada(cod))
		if not (e["exige"] as Array).is_empty():
			await main.trocar_andar(de, cod)
			_ok("%s pede %s" % [cod, e["exige"]], main.trava_da_escada(cod) != "", main.trava_da_escada(cod))
		# com a fita inteira resolvida: vai e volta
		main.dar_tudo_antes_de("l")
		main.save.d["marcas"]["tampa_e1"] = true      # quem já desceu a E1 puxou o piso de borracha
		await main.trocar_andar(de, cod)
		await _espera_nav()
		await _fis(30)
		await _chegou(cod, de)
		if await _passagem(cod):
			_ok("%s leva a %s" % [cod, para], main.andar.bloco == para)
			await _espera_nav()
			await _chegou(cod, para)
			if await _passagem(cod):
				_ok("%s volta a %s" % [cod, de], main.andar.bloco == de)
				await _espera_nav()
				await _chegou(cod, de)
	# andar resolvido: o que o objetivo diz para quem volta
	for b in "abcdefghijk":
		await main.trocar_andar(b, "")
		await _espera_nav()
		await _fis(60)
		print("[ROBO] volta ao andar %s resolvido: objetivo \"%s\" bichos: %s" % [b, main.save.d["objetivo"], _bichos()])


## O que o objetivo de cada andar resolvido tem que dizer: por onde se sai.
const SAIDA := {"a": "alçapão", "b": "(E2)", "c": "(E3)", "d": "carrossel", "e": "(E6)", "f": "(E7)", "g": "degraus", "h": "(E10)", "i": "telhado", "j": "arquibancada", "k": "portão"}


## Volta a cada andar com o save de uma partida inteira de verdade (--robo=revisita --save=<json>), aberto pelo próprio jogo.
## Nada pode trancar de novo, sumir da mochila, pedir o que já foi feito nem estar lá para pegar outra vez.
func _revisita(arq: String) -> void:
	DirAccess.copy_absolute(arq, ProjectSettings.globalize_path(Fita02Save.CAMINHO))
	if not _ok("o jogo abre o save da partida inteira", main.save.carregar(), arq):
		return
	var antes: Dictionary = (main.save.d as Dictionary).duplicate(true)
	for b in "abcdefghijk":
		await main.trocar_andar(b, "")
		await _espera_nav()
		await _fis(240)
		_ok("andar %s: chega e fica com o controle" % b, main.andar.bloco == b and main.livre(), "objetivo \"%s\" | bichos: %s" % [main.save.d["objetivo"], _bichos()])
		for e: Dictionary in Fita02Dados.salas()["escadas"]:
			if e["codigo"] in antes["escadas"] and b in [str(e["de"])[0], str(e["para"])[0]]:
				_ok("andar %s: %s continua aberta" % [b, e["codigo"]], main.trava_da_escada(e["codigo"]) == "", main.trava_da_escada(e["codigo"]))
		_ok("andar %s: o objetivo só manda sair" % b, str(SAIDA[b]) in str(main.save.d["objetivo"]), main.save.d["objetivo"])
		var de_novo := []
		for n: Node in main.andar.find_children("*", "Area3D", true, false):
			if n.has_meta("interaction") and not n.is_queued_for_deletion():
				var it: Dictionary = n.get_meta("interaction")
				if it["enabled"] and (str(it["prompt"]).ends_with("— PEGAR") or str(it["prompt"]).ends_with("— COLHER")) and it["prompt"] != "FICHAS — PEGAR":      # a pilha de fichas é piada: ela nunca leva
					de_novo.append(it["prompt"])
		_ok("andar %s: o que ela já pegou não está lá de novo" % b, de_novo.is_empty(), str(de_novo))
		var perdeu := []
		for k: String in ["itens", "escadas", "salas", "notas", "diario"]:
			for x: Variant in antes[k]:
				if not x in main.save.d[k]:
					perdeu.append("%s:%s" % [k, str(x).left(30)])
		for k: String in ["marcas", "album", "jogos"]:
			for x: String in antes[k]:
				if not (main.save.d[k] as Dictionary).has(x):
					perdeu.append("%s:%s" % [k, x])
		_ok("andar %s: nada sumiu do save" % b, perdeu.is_empty(), str(perdeu).left(200))


## Quem deixou um objeto para trás e chegou na trava dele (--robo=faltas --save=<json de uma partida inteira>).
## [caso, andar, o que tirar do save, o que o objetivo tem que dizer]
const FALTAS := [
	["sem a corda", "c", ["corda", "placa1"], "varal da Vila"],
	["sem a chave da raia, ainda nas Piscinas", "c", ["chave_raia"], "na raia 5"],
	["sem a chave da raia, no Fliperama", "d", ["chave_raia", "ficha", "cartoes_a", "rota"], "fundo do tanque"],
	["com o crachá e sem o aviso, no Shopping", "f", ["aviso", "placa_nome"], "Escola"],
	["com o crachá e sem o aviso, na Escola", "e", ["aviso", "placa_nome"], "Secretaria"],
	["com o aviso na mão, na Escola", "e", ["placa_nome"], "Levar o aviso"],
	["sem a lente", "h", ["lente", "rota_xyz"], "lente do farol"],
	["sem o cabo azul, no Hotel", "h", ["cabo_z", "rota_xyz"], "orelhão das Piscinas"],
	["sem o cabo azul, nas Piscinas", "c", ["cabo_z", "rota_xyz"], "ramal 100"],
	["sem a chave de casa, no Hotel", "h", ["chave_casa"], "criado-mudo"],
	["sem a chave de casa, no Conjunto", "i", ["chave_casa", "falou_mae", "fornada", "foto_de_casa", "recusa"], "criado-mudo"],
	["sem a estaca", "k", ["estaca", "enxada", "jardim", "relevo", "melodia"], "estaca da barraca"],
	["sem a muda das Piscinas", "k", ["muda_1", "jardim", "relevo", "melodia"], "Piscinas"],
	["sem a muda da Praia", "k", ["muda_2", "jardim", "relevo", "melodia"], "Praia"],
	["sem a muda do Hotel", "k", ["muda_3", "jardim", "relevo", "melodia"], "Hotel"],
	["sem a muda da mãe", "k", ["muda_4", "jardim", "relevo", "melodia"], "Conjunto"],
	["sem o carbono", "k", ["carbono", "relevo", "melodia"], "varal da Vila"],
]


func _faltas(arq: String) -> void:
	for c: Array in FALTAS:
		DirAccess.copy_absolute(arq, ProjectSettings.globalize_path(Fita02Save.CAMINHO))
		main.save = Fita02Save.new()
		if not _ok("%s: abre o save" % c[0], main.save.carregar()):
			return
		for x: String in c[2]:
			(main.save.d["itens"] as Array).erase(x)
			(main.save.d["marcas"] as Dictionary).erase(x)
			(main.save.d["album"] as Dictionary).erase(x)
		main.gravar()
		await main.trocar_andar(c[1], "")
		await _espera_nav()
		await _fis(90)
		var diz := str(main.save.d["objetivo"])
		_ok("%s: o objetivo diz onde está" % c[0], str(c[3]) in diz, "%s (%d letras)" % [diz, diz.length()])


## De pé no chão, fora de parede, e consegue andar.
func _chegou(cod: String, b: String) -> void:
	var j: PlayerCharacter = main.player
	await _livre()
	await _fis(20)
	var ch: Vector3 = main.andar.pontos[cod][0]
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.22
	cap.height = 1.2
	q.shape = cap
	q.transform = Transform3D(Basis.IDENTITY, j.global_position + Vector3(0, 0.95, 0))
	q.collision_mask = 1 | 128
	q.exclude = [j.get_rid()]
	var preso := not j.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
	var andou := 0.0
	var de := j.global_position
	for i in 4:
		j.set("_target_yaw", i * PI * 0.5)
		j.rotation.y = i * PI * 0.5
		var p0 := j.global_position
		Input.action_press("move_forward")
		await _fis(30)
		Input.action_release("move_forward")
		await _fis(8)
		andou = maxf(andou, p0.distance_to(j.global_position))
	_ok("%s chegada no andar %s" % [cod, b], not preso and absf(de.y - ch.y) < 0.6 and andou > 0.6, "chão %.2f (ponto %.2f) preso=%s andou %.1f m" % [de.y, ch.y, preso, andou])
	j.teleport(ch, main.andar.pontos[cod][1])
	await _fis(10)


# ================================================================= varredura das interações (--robo=<andar> --areas)
## Para cada interação, testa todo ponto em volta onde a jogadora cabe em pé: dá para focar? a câmera cai dentro da área
## (o aviso some)? dá para usar através de parede?
func _varre_areas() -> void:
	var a: Node = main.andar
	var esp: PhysicsDirectSpaceState3D = main.player.get_world_3d().direct_space_state
	var mapa: RID = main.player.get_world_3d().navigation_map
	var cap := CapsuleShape3D.new()
	cap.radius = 0.24
	cap.height = 1.3
	var n := 0
	for ar: Node in a.find_children("*", "Area3D", true, false):
		if not ar.has_meta("interaction"):
			continue
		var cs: CollisionShape3D
		for f: Node in ar.find_children("*", "CollisionShape3D", true, false):
			cs = f
		if cs == null or not cs.shape is BoxShape3D:
			continue
		n += 1
		var info: Dictionary = ar.get_meta("interaction")
		var tam: Vector3 = (cs.shape as BoxShape3D).size
		var inv := cs.global_transform.affine_inverse()
		var c := cs.global_position
		var cont := {"bom": 0, "dentro": 0, "parede": 0}
		var ex := {}
		var alc := 2.6 + maxf(tam.x, tam.z) * 0.5
		var gx := -alc
		while gx <= alc:
			var gz := -alc
			while gz <= alc:
				var topo := Vector3(c.x + gx, c.y + 0.35, c.z + gz)
				gz += 0.3
				var ch := esp.intersect_ray(PhysicsRayQueryParameters3D.create(topo, topo - Vector3(0, 3.4, 0), 1))
				if ch.is_empty() or (ch["normal"] as Vector3).y < 0.7:
					continue
				var pe: Vector3 = ch["position"]
				if a.nav != null and NavigationServer3D.map_get_closest_point(mapa, pe).distance_to(pe) > 0.55:
					continue
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = cap
				q.transform = Transform3D(Basis.IDENTITY, pe + Vector3(0, 1.05, 0))
				q.collision_mask = 1 | 128
				if not esp.intersect_shape(q, 1).is_empty():
					continue
				var olho := pe + Vector3(0, 1.58, 0)
				if AABB(-tam * 0.5, tam).has_point(inv * olho):
					cont["dentro"] += 1
					ex["dentro"] = pe
					continue
				var dir := (c - olho).normalized()
				var ra := PhysicsRayQueryParameters3D.create(olho, olho + dir * 2.6, 4)
				ra.collide_with_areas = true
				ra.collide_with_bodies = false
				ra.exclude = _outras(ar)
				var h := esp.intersect_ray(ra)
				if h.is_empty() or h["collider"] != ar:
					continue
				var pr := esp.intersect_ray(PhysicsRayQueryParameters3D.create(olho, h["position"], 1))
				if not pr.is_empty() and olho.distance_to(h["position"]) - olho.distance_to(pr["position"]) > 0.15:
					cont["parede"] += 1
					ex["parede"] = pe
				else:
					cont["bom"] += 1
			gx += 0.3
		if cont["dentro"] > 0 or cont["parede"] > 0 or cont["bom"] == 0:
			print("[AREA] %s | %-46s | %s | bom=%d dentro=%d parede=%d | tam %s em %s | %s" % [a.bloco, str(info["prompt"]).left(46), "on " if info["enabled"] else "off", cont["bom"], cont["dentro"], cont["parede"], tam.snappedf(0.1), c.snappedf(0.1), ex])
	print("[AREAS] %s: %d interações" % [a.bloco, n])


func _outras(_ar: Node) -> Array[RID]:
	return []


# ================================================================= quebrar a regra (--robo=<andar> --com-ameacas --quebra)
## [nome, preparar(), por onde ela corre sem parar ([] = parada), segundos até ser pega]
func _cenarios() -> Array:
	var a: Node = main.andar
	var j: PlayerCharacter = main.player
	match str(a.bloco):
		"c":
			var casa := Vector2i.ZERO                  # a célula do labirinto onde ele fica
			for x in 14:
				for z in 10:
					if (a.call("_c2c", Vector2i(x, z)) as Vector3).distance_to(a.CASA) < (a.call("_c2c", casa) as Vector3).distance_to(a.CASA):
						casa = Vector2i(x, z)
			var perto: Array = (a.call("_rota", casa, Vector2i(0, 9), [], []) as Array).slice(0, 4)
			var volta := perto.duplicate()
			volta.reverse()
			return [["correr na água", func() -> void: j.teleport(perto[-1] + Vector3(0, 0.1, 0), 0.0), volta + perto, 90.0]]
		"d":
			return [
				["parada no labirinto, olhando para o chão", func() -> void:
					j.teleport(a.call("celula", 11, 9) + Vector3(0, 0.05, 0), 0.0)
					j.set_pitch(-1.4)
					a.mascote.paz = 0.2, [], 150.0],
				["joga sem olhar para trás", func() -> void:
					var gs := a.find_children("*", "Fita02Gabinete", true, false)
					j.teleport((gs[0] as Node3D).global_position + (gs[0] as Node3D).global_basis.z * 1.3, 0.0)
					await _fis(6)
					main.sentar(gs[0])
					await _fis(30)
					main.jogando.jogo.iniciar(), [], 120.0]]
		"e":
			return [["anda com a Professora de frente", func() -> void: j.teleport(Vector3(28.2, 0.20, 79.6), 0.0), [Vector3(36.4, 0, 79.6), Vector3(28.2, 0, 79.6)], 40.0]]
		"f":
			return [["para no corredor do Rasurado", func() -> void: j.teleport(Vector3(41.6, 12.05, -14.0), 0.0), [], 90.0]]
		"g":
			return [
				["dorme no facho", func() -> void: j.teleport(a.call("no_chao", -30.0, 27.0, 0.05), 0.0), [], 420.0],
				["fica na galeria", func() -> void: j.teleport(a.F0 + Vector3(3.35, 17.45, 0.0), 0.0), [], 40.0],
				["cruza o lampião", func() -> void:
					main.marcar("marco")
					await main.trocar_andar("g", "")
					await _espera_nav()
					main.player.teleport(Vector3(4.0, 0.35, 12.0), 0.0), [], 60.0]]
		"h":
			return [["fica no corredor com o telefone tocando", func() -> void:
				j.teleport(a.call("frente_do_fone", 1), 0.0)
				a.call("tocar_fone", 1), [], 90.0]]
		"j":
			return [["corre entre os Ausentes", func() -> void:
				var s: Node3D = a._vultos["sunny"]
				j.teleport(a.call("_centro", 0, 9), 0.0)
				a.call("_teste_vulto"), func() -> Array: return [(main.andar._vultos["sunny"] as Node3D).global_position, main.andar.call("_centro", 0, 9)], 60.0]]
		"k":
			return [["encara a Bailarina", func() -> void:
				var f: Vector3 = (a._bail as Node3D).global_basis.z          # a três metros dela, olhando para ela: quem nunca a viu não é caçado
				var yaw := atan2(f.x, f.z)
				j.teleport(a._bail.global_position + Vector3(0, 0.05, 0) + f * 3.0, yaw)
				j.set("_target_yaw", yaw), [], 60.0]]
	return []


## Passar pela Bailarina parada, como a dica manda, e ela acordar bem nessa hora (--robo=corda): quem corre assim que ouve
## tem de escapar; quem fica ali é pega, mas nunca no mesmo instante.
func _corda(_arq := "") -> void:
	main.save.d["aviso"] = true
	main.save.d["abertura"] = true
	main.dar_tudo_antes_de("k")
	main.sem_ameacas = false
	var j: PlayerCharacter = main.player
	for caso: String in ["sem_corda", "danca"]:
		for foge: bool in [true, false]:
			await main.trocar_andar("k", "")
			await _espera_nav()
			main.save.d["marcas"]["viu_bailarina"] = true
			var b: Node3D = main.andar.get("_bail")
			var c: Vector3 = main.andar.call("_centro", 0, 3)
			var rumo := Vector3(-c.z, 0, c.x).normalized()        # ao longo do corredor da sebe
			var yaw := atan2(-rumo.x, -rumo.z)
			b.set("_avisou", true)
			b.call("mudar", "sem_corda", 99.0)
			b.global_position = c + Vector3(0, 0.03, 0)
			j.teleport(Vector3(c.x, 0.05, c.z) + rumo * 0.9, yaw)
			j.set("_target_yaw", yaw)
			await _fis(30)
			var n := capturas
			var perto: float = b.call("distancia")
			b.call("mudar", caso, 0.5)
			var desde := -1.0
			while capturas == n and desde < (1.8 if foge else 6.0):
				await get_tree().physics_frame
				if desde >= 0.0:
					desde += get_physics_process_delta_time()
				elif str(b.get("estado")) != caso:
					desde = 0.0
				if foge and desde >= 0.28:
					Input.action_press("move_forward")
					Input.action_press("sprint")
			Input.action_release("move_forward")
			Input.action_release("sprint")
			var info := "a %.2f m; %.2f s depois de acordar está a %.1f m, estado %s, sala %s" % [perto, desde, b.call("distancia"), b.get("estado"), main.sala]
			if foge:
				_ok("%s, ela acorda ao lado: dá tempo de correr" % caso, perto < 1.15 and capturas == n, info)
			else:
				_ok("%s, ela acorda ao lado: quem fica é pega, mas não na hora" % caso, perto < 1.15 and capturas > n and desde > 0.9, info)
			await _livre()
	# perseguida sem ser alcançada nem sair da vista: a corda acaba, ela para, e dá para passar rente
	for c: Array in [[3.0, true, 7.5, 9.5], [56.0, true, 22.0, 24.5], [6.0, false, 2.0, 3.2]]:      # corda, primeira corrida?, de quanto a quanto ela corre
		await main.trocar_andar("k", "")
		await _espera_nav()
		main.save.d["marcas"]["viu_bailarina"] = true
		var b: Node3D = main.andar.get("_bail")
		b.set("_avisou", true)
		b.global_position = (main.andar.call("_centro", 0, 3) as Vector3) + Vector3(0, 0.03, 0)
		j.teleport((main.andar.call("_centro", 0, 5) as Vector3) + Vector3(0, 0.05, 0), 0.0)
		await _fis(30)
		var n := capturas
		b.set("corda", c[0])
		b.set("folego", c[1])
		b.call("_achou")
		var durou := 0.0
		var s := 5
		while str(b.get("estado")) == "persegue" and durou < 40.0:
			b.set("t", 3.4)
			b.set("visto", j.global_position)
			if b.call("distancia") < 3.0:
				s = (s + 5) % 12
				j.teleport((main.andar.call("_centro", 0, s) as Vector3) + Vector3(0, 0.05, 0), 0.0)
			await get_tree().physics_frame
			durou += get_physics_process_delta_time()
		_ok("perseguição com %d s de corda%s: ela para" % [c[0], "" if c[1] else ", já tendo corrido"], str(b.get("estado")) == "sem_corda" and capturas == n and durou > float(c[2]) and durou < float(c[3]), "correu %.1f s, estado %s" % [durou, b.get("estado")])
		var parou := b.global_position
		var rumo := Vector3(-parou.z, 0, parou.x).normalized()
		j.teleport(Vector3(parou.x, 0.05, parou.z) + rumo * 0.9, 0.0)
		await _fis(int(5.0 * 60))
		_ok("parada, ela deixa passar rente", capturas == n and str(b.get("estado")) == "sem_corda" and b.global_position.distance_to(parou) < 0.3, "a %.2f m, ela andou %.2f m, estado %s" % [b.call("distancia"), b.global_position.distance_to(parou), b.get("estado")])
		await _livre()


func _quebrar() -> void:
	await _espera_nav()
	for c: Array in _cenarios():
		var j: PlayerCharacter = main.player
		await _livre()
		await c[1].call()
		var marcas: Dictionary = main.save.d["marcas"].duplicate(true)
		var itens: Array = main.save.d["itens"].duplicate()
		var n := capturas
		var i := 0
		var t := 0.0
		while capturas == n and t < float(c[3]):
			var pts: Array = c[2].call() if c[2] is Callable else c[2]
			if not pts.is_empty() and main.livre():
				var v: Vector3 = pts[i % pts.size()] - j.global_position
				v.y = 0.0
				if v.length() < 0.6:
					i += 1
				j.set("_target_yaw", atan2(-v.x, -v.z))
				j.rotation.y = atan2(-v.x, -v.z)
				Input.action_press("move_forward")
				Input.action_press("sprint")
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			if int(t / 10.0) != int((t - get_physics_process_delta_time()) / 10.0):
				print("[ROBO]   %.0f s: ela em %s, bichos: %s agua=%s" % [t, j.global_position.snappedf(0.1), _bichos(), main.andar.get("_agua_agita")])
		Input.action_release("move_forward")
		Input.action_release("sprint")
		if not _ok(c[0] + ": foi pega", capturas > n, "%.1f s de jogo" % t):
			continue
		await _fis(10)
		await _livre()
		var p: Array = main.ponto_volta()
		_ok(c[0] + ": acorda no lugar certo", not main.capturando and j.global_position.distance_to(p[0]) < 1.6, "%s, sala %s" % [j.global_position.snappedf(0.1), main.sala])
		print("[ROBO] RENASCE %s %s: %s" % [main.andar.bloco, j.global_position.snappedf(0.1), _bichos()])
		var sumiu := ""
		for k: String in marcas:
			if not main.save.d["marcas"].has(k):
				sumiu += k + " "
		for k: String in itens:
			if not k in main.save.d["itens"]:
				sumiu += k + " "
		_ok(c[0] + ": não perdeu nada", sumiu == "", sumiu)
		n = capturas
		await _fis(60 * 10)
		_ok(c[0] + ": dez segundos parada onde acordou, ninguém a pega", capturas == n, _bichos())
		var andou := 0.0
		for q in 4:
			var de := j.global_position
			j.set("_target_yaw", q * PI * 0.5)
			j.rotation.y = q * PI * 0.5
			Input.action_press("move_forward")
			await _fis(36)
			Input.action_release("move_forward")
			await _fis(12)
			andou = maxf(andou, de.distance_to(j.global_position))
		_ok(c[0] + ": volta a andar", andou > 0.7 and main.livre() and main.hud.visible, "%.1f m" % andou)


var voltas := 0
var copias := []                  # o save no instante de cada marca do passo
var _quadro := -1
var _refaz_gesto := false         # refazendo um gesto interrompido: não achar mais o que apertar não é falha, a conta é do passo seguinte
var ultimas := []                 # as marcas do passo: dizem o que ela tinha acabado de fazer

func _liga_marcas() -> void:
	if args.has("recarrega"):
		main.marcou.connect(func(id: String) -> void:
			ultimas.append(id)
			if _quadro != Engine.get_physics_frames():       # o save do fim do quadro: ninguém fecha o jogo entre duas linhas
				_quadro = Engine.get_physics_frames()
				(func() -> void: copias.append((main.save.d as Dictionary).duplicate(true))).call_deferred())


# ---- pegadas: por onde ela passou em cada andar. Sobem escada de mão, corda e rampa, coisa que a malha não sabe.
var _peg := {}                    # andar -> AStar3D
var _peg_ult := {}                # andar -> último ponto
var _agachada := {}               # "andar:ponto" -> true
var _saltos := {}                 # "andar:de:para" -> [trecho, onde] (interação que leva) ou [] (emenda)
var _uso := []                    # [trecho, onde, quando]
var _sem_rastro := false

func _physics_process(_d: float) -> void:
	if not args.has("recarrega") or _sem_rastro or not is_instance_valid(main) or main.andar == null or main.trocando or main.capturando:
		return
	var j: PlayerCharacter = main.player
	if j.hidden or j.travel_lock or j.cinematic or j.get("_transitioning") or not main.livre():      # o jogo está levando: a pegada seguinte vira um salto
		return
	var b: String = main.andar.bloco
	var p: Vector3 = j.global_position
	if not _peg.has(b):
		_peg[b] = AStar3D.new()
		_peg_ult[b] = -1
	var g: AStar3D = _peg[b]
	var u: int = _peg_ult[b]
	var d := g.get_point_position(u).distance_to(p) if u >= 0 else 0.0
	if u >= 0 and d < 0.28:
		return
	var id := g.get_available_point_id()
	g.add_point(id, p)
	_peg_ult[b] = id
	if Input.is_action_pressed("crouch"):
		_agachada["%s:%d" % [b, id]] = true
	if u >= 0 and d < 1.6:
		g.connect_points(u, id, false)
		# de volta só se dá para subir: quem desce cortando a quina de uma rampa caiu meio metro
		if not j.test_move(Transform3D(j.global_basis, p + Vector3(0, 0.12, 0)), g.get_point_position(u) - p):
			g.connect_points(id, u, false)
	elif u >= 0:                                      # pulou: foi uma interação (corda, escada de mão) ou a emenda de um corredor
		var foi: Array = _uso.slice(0, 2) if not _uso.is_empty() and Time.get_ticks_msec() - int(_uso[2]) < 2500 and g.get_point_position(u).distance_to(_uso[3]) < 1.6 else []      # só se ela ainda está onde apertou
		_saltos["%s:%d:%d" % [b, u, id]] = foi
		g.connect_points(u, id, false)
	for q: int in g.get_point_ids():                  # atalho entre passadas vizinhas, se não há parede no meio
		if q == id or q == u:
			continue
		var o := g.get_point_position(q)
		if absf(o.y - p.y) < 0.12 and o.distance_to(p) < 0.8:      # no plano, e só se o corpo dela passa (de lado, um degrau já barra)
			if not j.test_move(Transform3D(j.global_basis, p + Vector3(0, 0.05, 0)), o - p) and not j.test_move(Transform3D(j.global_basis, o + Vector3(0, 0.05, 0)), p - o):
				g.connect_points(id, q)


## Do ponto de volta até onde ela estava, pelas pegadas dela. "" = chegou; senão, o que impediu.
## Salto que a história mudou (a emenda leva a outro lugar, a interação sumiu) sai do mapa e ela procura outro caminho.
func _refaz(onde: Vector3) -> String:
	var b: String = main.andar.bloco
	var g: AStar3D = _peg.get(b)
	if g == null or g.get_point_count() < 2:
		return ""
	var porque := ""
	var livres: Array = []                              # ligações que esta volta desfez: valem de novo na próxima
	for tent in 6:
		var rota := g.get_id_path(g.get_closest_point(main.player.global_position), g.get_closest_point(onde))
		if rota.is_empty():                               # dentro do mesmo cômodo as pegadas podem não se tocar: a malha resolve
			if main.andar.nav != null and absf(main.player.global_position.y - onde.y) < 1.0 and await _ir(onde, 0.9):
				porque = ""
				break
			porque = "sem caminho de %s a %s (%s)" % [main.player.global_position.snappedf(0.1), onde.snappedf(0.1), porque]
			break
		var r: Array = await _segue(g, b, rota)
		porque = r[0]
		if porque == "" or r.size() < 3:
			break
		if r[1] < 0:
			continue
		g.disconnect_points(r[1], r[2], false)
		livres.append([r[1], r[2]])
	for q: Array in livres:
		g.connect_points(q[0], q[1], false)
	return porque


## Anda uma rota das pegadas. [""] chegou | [motivo] parou | [motivo, de, para] a ligação não vale mais (-1 = só recalcular)
func _segue(g: AStar3D, b: String, rota: PackedInt64Array) -> Array:
	var trecho: Array = []
	var agacha := false
	var i := 0
	while i < rota.size():
		var k := "%s:%d:%d" % [b, rota[i - 1] if i > 0 else -1, rota[i]]
		var ag := _agachada.has("%s:%d" % [b, rota[i]])
		if _saltos.has(k) or ag != agacha:
			var foi := await _trilha(trecho, 0.14)
			if foi == "preso":
				return ["parou em %s, a caminho de %s" % [main.player.global_position.snappedf(0.1), (trecho[-1] as Vector3).snappedf(0.1)]]
			if foi == "saltou":                           # a emenda a levou um passo antes: se é para onde ia, segue de lá
				if _saltos.has(k) and main.player.global_position.distance_to(g.get_point_position(rota[i])) < 3.0:
					trecho = []
					i += 1
					continue
				return ["a emenda levou a %s" % main.player.global_position.snappedf(0.1), -1, -1]
			trecho = []
			agacha = ag
			if ag:
				Input.action_press("crouch")
			else:
				Input.action_release("crouch")
			await _fis(12)
		if _saltos.has(k):
			var para := g.get_point_position(rota[i])
			var s: Array = _saltos[k]
			if s.is_empty():                              # emenda: segue em frente até ela levar
				var de := g.get_point_position(rota[i - 1])
				var ant := g.get_point_position(rota[i - 2]) if i > 1 else de
				await _trilha([de + (de - ant).normalized() * 3.0], 0.14)
			else:
				if _areas(s[0], s[1]) == null:
					return ["'%s' não está mais ligada" % s[0], rota[i - 1], rota[i]]
				await _usar(s[0], s[1])
				await _fis(90)
				await _livre()
			if main.player.global_position.distance_to(para) > 3.0:
				return ["'%s' levou a %s, e não a %s" % [s[0] if not s.is_empty() else "emenda", main.player.global_position.snappedf(0.1), para.snappedf(0.1)], rota[i - 1], rota[i]]
			i += 1
			continue
		trecho.append(g.get_point_position(rota[i]))
		i += 1
	var foi := await _trilha(trecho, 0.25)
	if agacha:
		Input.action_release("crouch")
	if foi == "saltou":
		return ["a emenda levou a %s" % main.player.global_position.snappedf(0.1), -1, -1]
	return ["" if foi == "" else "parou em %s, a caminho de %s" % [main.player.global_position.snappedf(0.1), (trecho[-1] as Vector3).snappedf(0.1)]]


## Tem uma folha de porta barrando o caminho? Abre ou fecha essa porta, como qualquer um faria.
## Pergunta ao corpo dela (test_move): parada contra a folha, as colisões do último passo só trazem o chão.
func _mexe_na_folha() -> bool:
	var j: PlayerCharacter = main.player
	var frente := -j.global_basis.z
	for g: float in [0.0, 0.6, -0.6]:
		var kc := KinematicCollision3D.new()
		if not j.test_move(j.global_transform.translated(Vector3(0, 0.02, 0)), frente.rotated(Vector3.UP, g) * 0.14, kc):
			continue
		var n := kc.get_collider() as Node
		while n != null and not n is Fita02Porta:
			n = n.get_parent()
		if n != null and not (n as Fita02Porta).trancada():
			(n as Fita02Porta).usar()
			await _fis(60)
			return true
	return false


## Em que ela está batendo? (para o log)
func _diz_batida() -> void:
	var j: PlayerCharacter = main.player
	var info := ""
	for ci in j.get_slide_collision_count():
		var cc := j.get_slide_collision(ci)
		var obj: Object = cc.get_collider()
		var nd: Node = obj as Node
		var extra := ""
		while nd != null and nd.get_parent() != null and nd.get_parent().get_parent() != null and not (nd.get_parent() is Fita02Andar):
			nd = nd.get_parent()
		if nd is Node3D:
			extra = " pos=%s yaw=%.0f°" % [(nd as Node3D).global_position.snappedf(0.01), rad_to_deg((nd as Node3D).rotation.y)]
		info += " [%s '%s' n=%s%s]" % [obj.get_class() if obj != null else "?", str(obj.get("name")) if obj != null else "?", str(cc.get_normal().snappedf(0.01)), extra]
	var sq := PhysicsShapeQueryParameters3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.8, 1.4, 0.7)
	sq.shape = bs
	sq.transform = Transform3D(Basis(Vector3.UP, j.rotation.y), j.global_position + Vector3(0, 0.8, 0) + Basis(Vector3.UP, j.rotation.y) * Vector3(0, 0, -0.55))
	sq.collision_mask = 1 | 128
	sq.exclude = [j.get_rid()]
	for h: Dictionary in j.get_world_3d().direct_space_state.intersect_shape(sq, 8):
		var oc: Object = h["collider"]
		var tf := PhysicsServer3D.body_get_shape_transform(h["rid"], h["shape"])
		var fd: Variant = PhysicsServer3D.shape_get_data(PhysicsServer3D.body_get_shape(h["rid"], h["shape"]))
		info += " {FRENTE em %s tam %s}" % [tf.origin.snappedf(0.01), (fd * 2.0).snappedf(0.01) if fd is Vector3 else str(fd).left(40)]
	var livres := ""
	for a in 8:                                       # para onde o corpo dela consegue ir, e o que barra
		var d := Vector3(sin(a * PI / 4.0), 0, cos(a * PI / 4.0)) * 0.12
		var kc := KinematicCollision3D.new()
		if not j.test_move(j.global_transform.translated(Vector3(0, 0.02, 0)), d, kc):
			livres += " %d°:livre" % (a * 45)
		else:
			var tf := PhysicsServer3D.body_get_shape_transform(kc.get_collider_rid(), kc.get_collider_shape_index())
			var fd: Variant = PhysicsServer3D.shape_get_data(PhysicsServer3D.body_get_shape(kc.get_collider_rid(), kc.get_collider_shape_index()))
			livres += " %d°:[n=%s em %s tam %s]" % [a * 45, kc.get_normal().snappedf(0.01), tf.origin.snappedf(0.01), (fd * 2.0).snappedf(0.01) if fd is Vector3 else str(fd).left(40)]
	print("[ROBO-DBG] saídas (0° = +z):", livres, " | corpo=", j.find_children("*", "CollisionShape3D", false, false).map(func(c: Node) -> String: return "%.2f×%.2f em %s" % [(c as CollisionShape3D).shape.get("radius"), (c as CollisionShape3D).shape.get("height"), (c as CollisionShape3D).position]), " mascara=", j.collision_mask)
	print("[ROBO-DBG] colisões:", info, " vel=", j.velocity.snappedf(0.01), " chao=", j.is_on_floor(), " hidden=", j.hidden, " trava=", j.travel_lock, " cin=", j.cinematic,
		" trans=", j.get("_transitioning"), " livre=", main.livre(), " press=", Input.is_action_pressed("move_forward"), " trocando=", main.trocando, " pausa=", get_tree().paused, " alive=", j.get("alive"))


## Segue pontos em fila, abrindo as portas. "" chegou | "saltou" (o corredor a levou para outro lugar) | "preso"
func _trilha(pontos: Array, folga: float) -> String:
	if pontos.is_empty():
		return ""
	var j: PlayerCharacter = main.player
	await _livre()
	var ant := j.global_position
	var parado := 0
	var tent := 0
	var fim := ""
	Input.action_press("move_forward")
	for n in pontos.size():
		var alvo: Vector3 = pontos[n]
		var quadros := 0
		tent = 0                                           # por ponto: num caminho de quinhentos, cada porta gasta uma tentativa
		var f := folga                                     # folga pequena: cortar a quina dá na lateral da rampa ou no pilar da escada
		while Vector2(j.global_position.x - alvo.x, j.global_position.z - alvo.z).length() > f:
			quadros += 1
			if quadros > 60 * 12:                          # as pegadas estão a um palmo uma da outra: doze segundos é preso
				fim = "preso"
				break
			var v := alvo - j.global_position
			j.set("_target_yaw", atan2(-v.x, -v.z))
			j.rotation.y = atan2(-v.x, -v.z)
			await get_tree().physics_frame
			if not main.livre() or j.travel_lock:
				Input.action_release("move_forward")
				await _livre()
				Input.action_press("move_forward")
			var andou := j.global_position.distance_to(ant)
			ant = j.global_position
			if andou > 1.4:
				fim = "saltou"
				break
			parado = parado + 1 if andou < 0.006 else 0      # agachada ela faz 0,0175 por quadro
			if parado > 40:
				parado = 0
				tent += 1
				if tent > 5:
					fim = "preso"
					break
				Input.action_release("move_forward")
				if not await _mexe_na_folha() and not await _abrir_porta():
					Input.action_press("move_left" if tent % 2 == 0 else "move_right")
					await _fis(14)
					Input.action_release("move_left")
					Input.action_release("move_right")
				Input.action_press("move_forward")
		if fim == "preso":
			print("[ROBO-DBG] trilha: em %s, ponto %d de %d: %s" % [j.global_position.snappedf(0.01), n, pontos.size(), pontos.slice(maxi(0, n - 3), n + 4).map(func(p: Vector3) -> Vector3: return p.snappedf(0.01))])
			_diz_batida()
		if fim != "":
			break
	Input.action_release("move_forward")
	await _fis(2)
	return fim


## O que só existe enquanto ela anda (em que prédio do corredor está): refazer o caminho devolve.
const DE_CABECA := {
	"i": [["predio", "anom", "_volta", "_entrou", "_lado", "_lado_em"], ["_aplicar"], "casa_achada"],
	"k": [["_pinos", "_corda", "_posicao"], ["_mostra_pinos", "_toca_palco"], "melodia"],      # quem volta dá corda de novo
}

## Sai para a área de trabalho com este save, abre a fita de novo (a cena inteira é outra) e volta a pé para onde ela estava.
## Fechar no meio daria no mesmo que fechar no fim? (tempo, bateria e objetivo não contam)
func _mesmo_save(a: Dictionary, b: Dictionary) -> bool:
	for k: String in a:
		if not k in ["tempo", "bateria", "objetivo", "salas"] and JSON.stringify(a[k]) != JSON.stringify(b.get(k)):
			return false
	return true


## O que só existe na cabeça dela neste andar, copiado agora.
func _de_cabeca() -> Dictionary:
	var c := {}
	if DE_CABECA.has(main.andar.bloco):
		for k: String in DE_CABECA[main.andar.bloco][0]:
			var v: Variant = main.andar.get(k)
			c[k] = v.duplicate(true) if v is Array else v
	return c


## Teste mudou ela de lugar: a próxima pegada continua da passada mais perto, e não vira um salto.
func _pegada_aqui() -> void:
	var b: String = main.andar.bloco
	if _peg.has(b) and (_peg[b] as AStar3D).get_point_count() > 0:
		_peg_ult[b] = (_peg[b] as AStar3D).get_closest_point(main.player.global_position)


## A foto ainda conta para alguma coisa? (alvo do andar cuja condição vale agora)
func _alvo_vale(id: String) -> bool:
	for a: Dictionary in main.andar.alvos:
		if a["id"] == id and (not a["quando"].is_valid() or a["quando"].call()):
			return not main.feito(id)
	return false


func _sai_e_volta(d: Dictionary, onde := Vector3.INF, yaw := 0.0, cab := {}) -> void:
	voltas += 1
	if onde == Vector3.INF:
		onde = main.player.global_position
		yaw = main.player.rotation.y
	var b: String = main.andar.bloco
	var agachada := Input.is_action_pressed("crouch")
	var cabeca: Dictionary = cab if not cab.is_empty() else _de_cabeca()
	for a: String in ["move_forward", "move_back", "move_left", "move_right", "sprint", "crouch"]:
		Input.action_release(a)
	if name != "Fita02Robo":
		name = "Fita02Robo"
		reparent(get_tree().root)
	_sem_rastro = true
	var velha: Node = main
	var fecha := func() -> void:                       # depois do sinal do quadro: no meio dele, uma janela pendente acordaria fora da árvore
		main.save.d = d.duplicate(true)
		main.save.gravar()
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/fita02.tscn")
	fecha.call_deferred()
	while main == velha or not is_instance_valid(main) or main.andar == null or main.trocando:
		await get_tree().process_frame
	await _espera_nav()
	await _fis(20)
	await _livre()
	if regras != null:
		regras.main = main
	_liga_marcas()
	var de: Vector3 = main.player.global_position
	if de.distance_to(onde) > 1.0:
		var nao := await _refaz(onde)
		if nao != "":
			_ok("volta a pé do ponto '%s' até onde estava" % main.save.d["ponto"], false, "de %s a %s: %s | marcas %s" % [de.snappedf(0.1), onde.snappedf(0.1), nao, ultimas])
			await _captura("falha")
	if not cabeca.is_empty() and not main.marcado(DE_CABECA[b][2]):
		for k: String in cabeca:
			main.andar.set(k, cabeca[k])
		for f: String in DE_CABECA[b][1]:
			if f != "_toca_palco" or float(cabeca["_corda"]) > 0.0:
				main.andar.call(f)
	main.player.teleport(onde, yaw)
	if agachada:
		Input.action_press("crouch")
	await _fis(12)
	await _livre()
	_pegada_aqui()
	_sem_rastro = false


## Espera a cena do passo terminar: nenhuma marca nova por um segundo de jogo.
func _assenta() -> void:
	var n := -1
	while n != copias.size():
		n = copias.size()
		await _fis(70)
		await _livre()


func _andar(b: String) -> void:
	var t0 := Time.get_ticks_msec()
	while main.andar.nav != null and not main.andar.nav_pronta() and Time.get_ticks_msec() - t0 < 60000:
		await get_tree().physics_frame
	await _fis(4)
	_ok("malha de navegação do andar " + b, main.andar.nav == null or main.andar.nav_pronta(), "%d ms" % (Time.get_ticks_msec() - t0))
	var dono: Node = main.andar
	var lista: Array = dono.roteiro()
	var i := 0
	# --recarrega=fim: sai e volta depois de todo passo que mudou o save. --recarrega=meio: volta com o save do instante da
	# primeira marca do passo (quem fecha o jogo no meio da cena) e refaz o gesto, se ele ainda estiver lá.
	var modo := str(args.get("recarrega", ""))
	var refeito := -1
	_liga_marcas()
	while i < lista.size():
		if main.andar != dono:                      # voltou de uma visita ou recarregou: o andar é outro objeto
			dono = main.andar
			lista = dono.roteiro()
			if i >= lista.size():
				break
		var p: Array = lista[i]
		i += 1
		var aqui: Array = [main.player.global_position, main.player.rotation.y, _de_cabeca()]
		_refaz_gesto = modo == "meio" and refeito == i and p[0] == "usar"
		if not await _passo(p):
			await _captura("falha")
		_refaz_gesto = false
		if modo != "":
			await get_tree().process_frame
		if main.andar.bloco != b:
			if modo != "":
				print("[ROBO] andar %s: saiu e voltou %d vezes" % [b, voltas])
			_ok("andar %s: roteiro inteiro" % b, i >= lista.size(), "saiu no passo %d de %d, em %s" % [i, lista.size(), p.slice(0, 2)])
			return
		if p[0] in ["visita", "recarregar"]:                   # as cópias feitas no outro andar levariam a fita de volta para lá
			copias.clear()
			ultimas.clear()
		if modo != "" and main.andar == dono and not p[0] in ["passagem", "portao", "visita", "recarregar"]:
			if modo == "fim":
				# no meio de um passo que o seguinte ainda completa (cena, minigame) não: isso é o "meio"
				if not copias.is_empty() and main.jogando == null and (i >= lista.size() or not lista[i][0] in ["esperar", "fazer", "responder"]):
					await _assenta()
					await _sai_e_volta(main.save.d)
					copias.clear()
					ultimas.clear()
			elif refeito == i or not copias.is_empty() and _mesmo_save(copias[0], main.save.d):      # já fechou uma vez aqui, ou não há nada a perder
				copias.clear()
				ultimas.clear()
			elif not copias.is_empty():
				var foi_i := i
				print("[ROBO] meio: fechou em '%s', com %s" % [str(p[1]).left(60) if p.size() > 1 and not p[1] is Callable else p[0], ultimas[0] if not ultimas.is_empty() else "?"])
				var fim: Array = [main.player.global_position, main.player.rotation.y]
				await _sai_e_volta(copias[0], aqui[0], aqui[1], aqui[2])
				copias.clear()
				ultimas.clear()
				if refeito != foi_i and (p[0] in ["ir", "reto", "emenda"] or p[0] == "foto" and _alvo_vale(p[1]) or p[0] == "usar" and _areas(p[1], main.player.global_position) != null):
					refeito = foi_i
					i -= 1
					main.respostas.clear()
					while i > 0 and lista[i - 1][0] in ["responder", "fazer"]:      # o que ela digita ou prepara antes do gesto, de novo
						i -= 1
				else:                                                               # o gesto já valeu: ela segue de onde ele acaba
					if (fim[0] as Vector3).distance_to(main.player.global_position) > 1.0 and await _refaz(fim[0]) != "":
						_sem_rastro = true
						main.player.teleport(fim[0], fim[1])
						await _fis(8)
						_pegada_aqui()
						_sem_rastro = false
	if modo != "":
		print("[ROBO] andar %s: saiu e voltou %d vezes" % [b, voltas])
	if main.andar.has_method("roteiro_saida"):
		for p: Array in main.andar.roteiro_saida():
			if not await _passo(p):
				await _captura("falha")
			if main.andar.bloco != b:
				break
	# do jardim volta-se ao pátio, e é de lá que se sobe para o campo
	if b == "k" and main.andar.bloco == "a" and main.andar.has_method("roteiro_final"):
		await _espera_nav()
		for p: Array in main.andar.roteiro_final():
			if not await _passo(p):
				await _captura("falha")
			if main.andar.bloco != "a":
				return


func _fis(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


## O miolo da tela de agora: o que ela vê ao mirar no objeto.
func _miolo() -> Image:
	for i in 3:
		await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	var t := im.get_size()
	return im.get_region(Rect2i(t.x / 4, t.y / 6, t.x / 2, t.y * 2 / 3))


func _captura(nome: String) -> void:
	if _dir == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	_n += 1
	get_viewport().get_texture().get_image().save_jpg("%s/%03d_%s.jpg" % [_dir, _n, nome.validate_filename().left(40)], 0.85)


func _passo(p: Array) -> bool:
	match p[0]:
		"ir":
			var a: Vector3 = main.andar.pontos[p[1]][0] if p[1] is String else p[1]
			return _ok("ir %s" % [p[1]], await _ir(a, 0.7), "parou em %s" % main.player.global_position.snappedf(0.1))
		"usar":
			return await _usar(p[1], p[2] if p.size() > 2 else Vector3.INF)
		"emenda":
			return await _emenda(p[1].call() if p[1] is Callable else p[1])
		"foto":
			return await _foto(p[1], p[2] if p.size() > 2 else Vector3.INF)
		"responder":
			main.respostas.append_array(p.slice(1))
			return true
		"fazer":
			await p[1].call()
			return true
		"esperar":
			var resta := int((float(p[2]) + 4.0 * _vel) * 60.0)      # quadros de jogo, não relógio de parede
			while not p[1].call() and resta > 0:
				resta -= 1
				await get_tree().physics_frame
			return _ok("esperar", p[1].call(), str(p[3]) if p.size() > 3 else "")
		"conferir":
			return _ok(p[1], p[2].call())
		"item":
			return _ok("tem " + p[1], main.feito(p[1]))
		"agachar":
			if p[1]:
				Input.action_press("crouch")
			else:
				Input.action_release("crouch")
			await _fis(12)
			return true
		"recarregar":
			var antes := JSON.stringify(main.save.d["marcas"])
			main.gravar()
			main.save = (main.save.get_script() as GDScript).new()
			var leu: bool = main.save.carregar()
			await main.trocar_andar(main.save.d["andar"], main.save.d["ponto"])
			await _espera_nav()
			var difere := ""
			var a0: Dictionary = JSON.parse_string(antes)
			var a1: Dictionary = JSON.parse_string(JSON.stringify(main.save.d["marcas"]))
			for k: String in a0:
				if not a1.has(k) or JSON.stringify(a1[k]) != JSON.stringify(a0[k]):
					difere += " -%s=%s" % [k, a0[k]]
			for k: String in a1:
				if not a0.has(k):
					print("[ROBO] marca nova ao recarregar: %s=%s" % [k, a1[k]])
			return _ok("save guarda e devolve o andar", leu and difere == "", difere)
		"abrir":                                   # ["abrir", "NOME DA PORTA"]: só mexe se ela estiver fechada
			var alvo: Fita02Porta
			for n: Node in main.andar.find_children("*", "Fita02Porta", true, false):
				var q := n as Fita02Porta
				if str(q.o.get("nome", "PORTA")).containsn(p[1]) and (alvo == null or q.global_position.distance_to(main.player.global_position) < alvo.global_position.distance_to(main.player.global_position)):
					alvo = q
			if alvo == null:
				return _ok("abrir " + p[1], false, "nenhuma porta com esse nome")
			if not alvo.aberta:
				await _usar(p[1], alvo.global_position + Vector3(0, 1.1, 0))
				await _fis(54)
			return _ok("abrir " + p[1], alvo.aberta)
		"passagem":
			return await _passagem(p[1])
		"visita":                                  # ["visita", "E9", "roteiro_visita"]: vai ao outro andar, faz o que tem lá e volta pela mesma escada
			if not await _passagem(p[1]):
				return false
			await _espera_nav()
			for i in (main.andar.call(p[2]) as Array).size():      # lido de novo a cada passo: "recarregar" refaz o andar, e as funções do roteiro velho morrem com ele
				await _passo((main.andar.call(p[2]) as Array)[i])
			await _espera_nav()
			return true
		"portao":                                  # troca de andar sem escada numerada: ["portao", "TEXTO", "a"]
			await _usar(p[1], Vector3.INF)
			var t1 := Time.get_ticks_msec()
			while (main.andar == null or main.andar.bloco != p[2] or main.trocando) and Time.get_ticks_msec() - t1 < 20000:
				await get_tree().physics_frame
			return _ok("portão para " + p[2], main.andar != null and main.andar.bloco == p[2])
		"reto":
			var pts: Array = p[1].call() if p[1] is Callable else p[1]
			if pts.is_empty():
				return true
			var fo: float = p[2] if p.size() > 2 else 0.7
			var n1 := capturas
			var foi := await _reto(pts, fo)
			if not foi and capturas > n1:              # foi pega no meio: volta a pé e tenta de novo, como qualquer um
				await _livre()
				await _ir(pts[0], 0.9)
				foi = await _reto(pts, fo)
			return _ok("reto até %s" % [pts[-1]], foi)
	return _ok("passo desconhecido " + str(p[0]), false)


func _espera_nav() -> void:
	var t0 := Time.get_ticks_msec()
	while main.andar.nav != null and not main.andar.nav_pronta() and Time.get_ticks_msec() - t0 < 60000:
		await get_tree().physics_frame
	await _fis(4)


## Anda até `alvo` com as teclas. Abre porta no caminho.
func _ir(alvo: Vector3, folga: float, por_vista := false) -> bool:
	var j: PlayerCharacter = main.player
	await _livre()
	var rota: PackedVector3Array = main.andar.caminho(j.global_position, alvo) if main.andar.nav != null else PackedVector3Array([j.global_position, alvo])
	if rota.size() < 2:
		rota = PackedVector3Array([j.global_position, alvo])
	var i := 1
	var melhor := INF
	var parado := 0
	var tent := 0
	if regras != null:
		regras.alvo = alvo
	_anda(true)
	var chegou := false
	for q in 60 * 60 * 4:
		var d := Vector2(j.global_position.x - alvo.x, j.global_position.z - alvo.z).length()
		var outro_piso := absf(j.global_position.y - alvo.y) >= 2.2          # passar embaixo do alvo não é chegar
		if (d < folga and not outro_piso) or (por_vista and d < 1.7 and i >= rota.size() - 1):
			chegou = true
			break
		while i < rota.size() - 1 and Vector2(rota[i].x - j.global_position.x, rota[i].z - j.global_position.z).length() < 0.3:
			i += 1
		if await _cuida():
			parado = 0
			melhor = INF
			rota = main.andar.caminho(j.global_position, alvo) if main.andar.nav != null else PackedVector3Array([j.global_position, alvo])
			if rota.size() < 2:
				rota = PackedVector3Array([j.global_position, alvo])
			i = 1
		var v := rota[i] - j.global_position
		if i == rota.size() - 1 and Vector2(v.x, v.z).length() < 0.25 and (d >= folga or outro_piso):
			break
		if regras != null:
			v = regras.desvia(v)
		j.set("_target_yaw", atan2(-v.x, -v.z))
		j.rotation.y = atan2(-v.x, -v.z)
		var resto := Vector2(v.x, v.z).length() + (rota.size() - i) * 100.0
		if resto < melhor - 0.05:
			melhor = resto
			parado = 0
		else:
			parado += 1
		if parado > 50:
			parado = 0
			melhor = INF
			tent += 1
			if tent > 7:
				var info := ""
				for ci in j.get_slide_collision_count():
					var cc := j.get_slide_collision(ci)
					var fm := PhysicsServer3D.body_get_shape_transform(cc.get_collider_rid(), cc.get_collider_shape_index())
					var fd: Variant = PhysicsServer3D.shape_get_data(PhysicsServer3D.body_get_shape(cc.get_collider_rid(), cc.get_collider_shape_index()))
					info += " [n=%s forma em %s %s]" % [cc.get_normal().snappedf(0.01), fm.origin.snappedf(0.01), str(fd * 2.0) if fd is Vector3 else str(typeof(fd))]
				print("[ROBO-DBG] preso em %s indo a %s; rota %s; colisões%s" % [j.global_position.snappedf(0.01), alvo, rota.slice(maxi(0, i - 1), i + 3), info])
				break
			if not await _abrir_porta():
				Input.action_press("move_left" if tent % 2 == 0 else "move_right")
				await _fis(18)
				Input.action_release("move_left")
				Input.action_release("move_right")
			if main.andar.nav != null:
				rota = main.andar.caminho(j.global_position, alvo)
				i = 1
				if rota.size() < 2:
					rota = PackedVector3Array([j.global_position, alvo])
		if not main.livre():
			await _livre()
		await get_tree().physics_frame
	if regras != null:
		regras.alvo = Vector3.INF
	Input.action_release("move_forward")
	Input.action_release("sprint")
	await _fis(3)
	return chegou


## Anda em linha reta de ponto a ponto, sem malha de navegação (tubos, escadas, vãos apertados).
## Anda na direção do ponto até a emenda (corredor que se repete) levá-la para outro lugar.
func _emenda(alvo: Variant) -> bool:
	if alvo == null:
		return true
	var j: PlayerCharacter = main.player
	await _livre()
	var ant := j.global_position
	var foi := false
	Input.action_press("move_forward")
	for i in 260:
		var v: Vector3 = (alvo as Vector3) - j.global_position
		j.set("_target_yaw", atan2(-v.x, -v.z))
		j.rotation.y = atan2(-v.x, -v.z)
		await get_tree().physics_frame
		if j.global_position.distance_to(ant) > 2.0:
			foi = true
			break
		ant = j.global_position
	Input.action_release("move_forward")
	await _fis(2)
	return foi if foi else _ok("emenda em %s" % alvo, false, "parou em %s" % j.global_position.snappedf(0.01))


func _reto(pontos: Array, folga := 0.7) -> bool:
	var j: PlayerCharacter = main.player
	var caiu := false
	for alvo: Vector3 in pontos:
		await _livre()
		Input.action_press("move_forward")
		var resta := int((20.0 + 4.0 * _vel) * 60.0)              # em quadros de jogo: com a máquina cheia, o relógio de parede estourava no meio de uma porta
		var n0 := capturas
		var parado := 0
		var de_onde := j.global_position
		while Vector2(j.global_position.x - alvo.x, j.global_position.z - alvo.z).length() > folga:
			resta -= 1
			if resta < 0:
				caiu = true
				_diz_batida()
				break
			await _cuida()
			if args.has("recarrega"):
				parado = parado + 1 if j.global_position.distance_to(de_onde) < 0.10 else 0
				if parado == 0:
					de_onde = j.global_position
				if parado > 40:
					parado = 0
					Input.action_release("move_forward")
					await _abrir_porta()
					Input.action_press("move_forward")
			var v: Vector3 = alvo - j.global_position
			if regras != null:
				v = regras.desvia(v)
			j.set("_target_yaw", atan2(-v.x, -v.z))
			j.rotation.y = atan2(-v.x, -v.z)
			if capturas > n0:
				caiu = true
				break
			if not main.livre():
				print("[ROBO] reto interrompido (janela aberta) indo para %s; parou em %s" % [alvo, j.global_position.snappedf(0.01)])
				break
			await get_tree().physics_frame
		Input.action_release("move_forward")
		await _fis(2)
		if caiu:
			print("[ROBO] reto travou indo para %s; parou em %s (%.2f m), y=%.2f chão=%s" % [alvo, j.global_position.snappedf(0.01), Vector2(j.global_position.x - alvo.x, j.global_position.z - alvo.z).length(), j.global_position.y, str(j.is_on_floor())])
			break
	return not caiu and Vector2(j.global_position.x - (pontos[-1] as Vector3).x, j.global_position.z - (pontos[-1] as Vector3).z).length() < folga + 1.0


func _anda(on: bool) -> void:
	if not on:
		Input.action_release("move_forward")
		Input.action_release("sprint")
		return
	Input.action_press("move_forward")
	if not Input.is_action_pressed("crouch") and (regras == null or regras.corre()):
		Input.action_press("sprint")
	else:
		Input.action_release("sprint")


## Um quadro de atenção à criatura do andar. Devolve true quando precisou parar ou fazer alguma coisa.
func _cuida() -> bool:
	if regras == null or _em_gesto or not main.livre():
		return false
	var correndo := Input.is_action_pressed("sprint")
	if correndo and not regras.corre():
		Input.action_release("sprint")
	var g: Array = regras.gesto()
	if not g.is_empty() and g[0] == "volta":            # sem parar para pensar: vira e vai por outro corredor
		_em_gesto = true
		var ia: Vector3 = regras.alvo
		print("[ROBO] dá a volta: %s, ela em %s vai por %s" % [_bichos().strip_edges(), main.player.global_position.snappedf(0.1), (g[1] as Vector3).snappedf(0.1)])
		await _ir(g[1], 1.4)
		for i in 12:
			var c: Vector3 = regras.foge_ainda()
			if c == Vector3.INF:
				break
			print("[ROBO] segue fugindo: %s, ela em %s vai por %s" % [_bichos().strip_edges(), main.player.global_position.snappedf(0.1), c.snappedf(0.1)])
			await _ir(c, 1.4)
		_anda(false)
		for i in 600:
			if not regras.escondida():
				break
			await get_tree().physics_frame
		regras.alvo = ia
		_em_gesto = false
		_anda(true)
		return true
	if not g.is_empty() and g[0] == "espia":           # vira a cabeça e continua
		_anda(false)
		await _fis(6)
		_mirar(g[1])
		await _fis(14)
		_anda(true)
		if not correndo:
			Input.action_release("sprint")
		return true
	if not g.is_empty():
		_em_gesto = true
		_anda(false)
		await _fis(16)
		if g[0] == "foto":
			await _foto(g[1], Vector3.INF)
		elif g[0] == "flash":                          # sem alvo marcado: só o clarão, para onde veio o som
			if int(main.save.d["poses"]) < 2:
				main.save.d["poses"] = 24
			_mirar(g[1])
			await _fis(4)
			if not main.foto.ocupada:
				main.foto.tirar()
			while main.foto.ocupada:
				await get_tree().process_frame
			print("[ROBO] foto no escuro: %s" % _bichos().strip_edges())
		elif g[0] == "pedra":
			var volta: Vector3 = main.player.global_position
			await _usar("PEDRA — PASSAR A MÃO", g[1])
			await _livre()
			await _reto([volta], 0.8)
		_em_gesto = false
		_anda(true)
		if not correndo:
			Input.action_release("sprint")
		return true
	if not regras.segura(get_physics_process_delta_time()):
		return false
	_anda(false)
	while main.livre() and regras.segura(get_physics_process_delta_time()):
		await get_tree().physics_frame
	_anda(true)
	if not correndo:
		Input.action_release("sprint")
	return true


func _livre() -> void:
	var resta := int(20.0 * 60.0 * _vel)
	while not main.livre() and resta > 0:
		resta -= 1
		await get_tree().physics_frame


func _abrir_porta() -> bool:
	var perto: Fita02Porta
	for n: Node in main.andar.find_children("*", "Fita02Porta", true, false):
		var p := n as Fita02Porta
		if not p.aberta and p.global_position.distance_to(main.player.global_position) < 2.2:
			if perto == null or p.global_position.distance_to(main.player.global_position) < perto.global_position.distance_to(main.player.global_position):
				perto = p
	if perto == null:
		return false
	perto.usar()
	await _fis(50)
	return perto.aberta


func _areas(trecho: String, perto: Vector3) -> Area3D:
	var melhor: Area3D
	var dm := INF
	for a: Node in main.andar.find_children("*", "Area3D", true, false):
		if not a.has_meta("interaction") or (a as Area3D).collision_layer & 4 == 0:
			continue
		var d: Dictionary = a.get_meta("interaction")
		if not d["enabled"] or not str(d["prompt"]).containsn(trecho) or not (a as Node3D).is_visible_in_tree():
			continue
		var k := (a as Area3D).global_position.distance_to(perto)
		if k < dm:
			dm = k
			melhor = a
	return melhor


func _mirar(p: Vector3) -> void:
	var j: PlayerCharacter = main.player
	var v := p - j.camera.global_position
	j.set("_target_yaw", atan2(-v.x, -v.z))
	j.rotation.y = atan2(-v.x, -v.z)
	j.set_pitch(atan2(v.y, Vector2(v.x, v.z).length()))


func _usar(trecho: String, perto: Vector3) -> bool:
	await _livre()
	var a := _areas(trecho, main.player.global_position if perto == Vector3.INF else perto)
	if a == null:
		return _ok("usar '%s'" % trecho, false, "nenhuma interação ligada com esse texto")
	var alvo := a.global_position
	if main.player.camera.global_position.distance_to(alvo) > 1.9:
		await _ir(alvo - Vector3(0, 1.2, 0), 0.9, true)
	for tent in 26:
		if not is_instance_valid(a):
			break
		var f := Vector3((tent % 3 - 1) * 0.12, ((tent / 3) % 3 - 1) * 0.12, 0.0) if tent > 1 else Vector3.ZERO
		_mirar(a.global_position + main.player.global_basis * f)
		await _fis(3)
		if main.player.get("_focus_area") == a:
			var ev := InputEventAction.new()
			ev.action = "interact"
			ev.pressed = true
			var antes: String = main.player.current_prompt
			await _captura("usar_" + trecho)
			var tinha: Array = (main.save.d["itens"] as Array).duplicate()
			var im: Image = await _miolo() if _col != "" else null
			for q in 12:                                  # o corpo ainda deslizava quando mirou: a espera da foto tira a mira do lugar
				if not is_instance_valid(a) or main.player.get("_focus_area") == a:
					break
				_mirar(a.global_position)
				await _fis(3)
			if not is_instance_valid(a) or main.player.get("_focus_area") != a:
				return _ok("usar '%s'" % trecho, false, "perdeu a mira antes de apertar: agora '%s'" % main.player.current_prompt)
			var ali: Vector3 = a.global_position
			var pose: Array = [main.player.global_position, main.player.rotation.y]
			_uso = [trecho, a.global_position, Time.get_ticks_msec(), main.player.global_position]
			main.player.call("_try_interact")
			await _fis(6)
			for q in 10:                      # perguntas e falas gastam quadros de tela, não de física
				await get_tree().process_frame
			await _livre()
			if im != null:
				for it: String in main.save.d["itens"]:
					if not it in tinha:
						if main.player.global_position.distance_to(pose[0]) > 0.3:
							main.player.teleport(pose[0], pose[1])
						_mirar(ali)
						await _fis(40)
						im.save_jpg("%s/%s_%s_1.jpg" % [_col, main.andar.bloco, it], 0.9)
						(await _miolo()).save_jpg("%s/%s_%s_2.jpg" % [_col, main.andar.bloco, it], 0.9)
			return _ok("usar '%s'" % trecho, true, antes)
	var foco: Variant = main.player.get("_focus_area")
	var ry: RayCast3D = main.player.ray
	if ry.is_colliding():
		var de: Vector3 = main.player.camera.global_position
		var tp: Dictionary = main.player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, ry.get_collision_point(), 1, [main.player.get_rid()]))
		if not tp.is_empty():
			var fm := PhysicsServer3D.body_get_shape_transform(tp["rid"], tp["shape"])
			var fd: Variant = PhysicsServer3D.shape_get_data(PhysicsServer3D.body_get_shape(tp["rid"], tp["shape"]))
			print("[ROBO-DBG] tapado em %s por forma em %s tam %s" % [(tp["position"] as Vector3).snappedf(0.01), fm.origin.snappedf(0.01), (fd * 2.0).snappedf(0.01) if fd is Vector3 else str(fd).left(60)])
	return _ok("usar '%s'" % trecho, false, "não alcança: jogador %s, alvo %s, distância %.1f, na mira: %s | cam=%s pitch=%.2f yaw=%.2f ray_col=%s ponto=%s" % [main.player.global_position.snappedf(0.1), alvo.snappedf(0.1), main.player.camera.global_position.distance_to(alvo), str(foco.get_meta("interaction")["prompt"]) if foco != null else "nada", main.player.camera.global_position.snappedf(0.01), float(main.player.get("_pitch")), main.player.rotation.y, str(ry.get_collider()), str(ry.get_collision_point().snappedf(0.01)) if ry.is_colliding() else "-"])


func _foto(id: String, de: Vector3) -> bool:
	await _livre()
	var alvo := {}
	for a: Dictionary in main.andar.alvos:
		if a["id"] == id:
			alvo = a
	if alvo.is_empty():
		return _ok("foto " + id, false, "alvo não registrado")
	if de != Vector3.INF:
		if not await _reto([de], 0.6):
			await _ir(de, 0.7)
	if int(main.save.d["poses"]) < 2:
		main.save.d["poses"] = 24
	for q in 2:                                   # o alvo pode ter acabado de andar: espera a posição nova
		await get_tree().process_frame
	_mirar(alvo["pos"])
	await _fis(4)
	while main.foto.ocupada:
		await get_tree().process_frame
	main.foto.tirar()
	while main.foto.ocupada:
		await get_tree().process_frame
	await _fis(4)
	await _captura("foto_" + id)
	return _ok("foto " + id, id in main.foto.ultimos, "de %s" % main.player.global_position.snappedf(0.1))


func _passagem(codigo: String) -> bool:
	var de: String = main.andar.bloco
	var trava: String = main.trava_da_escada(codigo)
	if trava != "":
		return _ok("escada " + codigo, false, trava)
	var p: Dictionary = {}
	for a: Node in main.andar.find_children("*", "Area3D", true, false):
		if a.has_meta("passagem") and a.get_meta("passagem") == codigo:
			var d: Dictionary = a.get_meta("interaction")
			p = d
			var alvo := (a as Area3D).global_position
			if main.player.camera.global_position.distance_to(alvo) > 1.9:
				await _ir(alvo - Vector3(0, 1.2, 0), 0.9, true)
			for tent in 20:
				_mirar(alvo + Vector3(randf_range(-0.2, 0.2), randf_range(-0.3, 0.3), randf_range(-0.2, 0.2)) * float(tent > 1))
				await _fis(3)
				if main.player.get("_focus_area") == a:
					break
			if main.player.get("_focus_area") != a:
				return _ok("escada " + codigo, false, "não alcança a passagem de %s" % main.player.global_position.snappedf(0.1))
			main.player.call("_try_interact")
			break
	if p.is_empty():
		return _ok("escada " + codigo, false, "o andar não chamou passagem(\"%s\")" % codigo)
	var t0 := Time.get_ticks_msec()
	while (main.andar == null or main.andar.bloco == de or not main.livre()) and Time.get_ticks_msec() - t0 < 60000:
		await get_tree().process_frame
	await _fis(10)
	return _ok("escada " + codigo, main.andar.bloco != de, "%s -> %s" % [de, main.andar.bloco])


## A personagem encostada na face de um pilar da sebe, com espaço para deslizar: o motor zerava a velocidade e ela não saía mais
## (player.gd, solta_da_quina). Varre 1 mm em volta dos dois lugares onde isso aconteceu numa perseguição.
func _quina(_save := "") -> void:
	main.save.d["aviso"] = true
	main.save.d["abertura"] = true
	main.dar_tudo_antes_de("k")
	main.sem_ameacas = true
	await main.trocar_andar("k", "")
	await _espera_nav()
	var j: PlayerCharacter = main.player
	var n := Vector3(0.5, 0, 0.8660254)
	var t := Vector3(0.8660254, 0, -0.5)
	for onde: Vector3 in [Vector3(-11.7938, 0, -18.0327), Vector3(-11.8409, 0, -18.0058)]:
		var presas := 0
		var total := 0
		for g in range(-10, 16):
			for lado: float in [-0.004, 0.0, 0.004]:
				for y: float in [0.0001, 0.0008]:
					for mira: Vector3 in [Vector3(-11.7, 0, -19.1), Vector3(-11.6, 0, -19.1)]:
						j.teleport(onde + n * (g * 0.0001) + t * lado + Vector3(0, y, 0), 0.0)
						var de := j.global_position
						var v := mira - de
						j.set("_target_yaw", atan2(-v.x, -v.z))
						j.rotation.y = atan2(-v.x, -v.z)
						Input.action_press("move_forward")
						Input.action_press("sprint")
						await _fis(18)
						total += 1
						presas += int(j.global_position.distance_to(de) < 0.05)
						Input.action_release("move_forward")
						Input.action_release("sprint")
						j.velocity = Vector3.ZERO
		_ok("encostada no pilar em (%.2f, %.2f) sai andando" % [onde.x, onde.z], presas == 0, "%d presas de %d" % [presas, total])


# ================================================================= empurrar parede (--robo=<andar> --empurra [--lugares=90])
## Larga ela em cada canto do andar e empurra a parede em nove rumos. O corpo pode deslizar ou parar, mas não pode ir e voltar: a câmera
## sacudiria. O motor sozinho oscila até uns 2 mm por quadro em alguns cantos, e isso some no balanço da mão.
func _empurra() -> void:
	main.sem_ameacas = true
	await _espera_nav()
	await _fis(480)
	var j: PlayerCharacter = main.player
	var lugares := _beiras_raio() if main.andar.nav == null else _beiras_malha()
	var salto := maxi(1, ceili(float(lugares.size()) / int(args.get("lugares", "90"))))
	var total := 0
	var treme := []                                            # [mm por quadro, lugar, rumo]
	for i in range(0, lugares.size(), salto):
		for r in 9:
			var rumo := r * TAU / 9.0
			j.teleport(lugares[i] + Vector3(0, 0.06, 0), rumo)
			await _fis(3)
			if not main.livre():
				main.janelas.fechar_tudo()
				await _livre()
			Input.action_press("move_forward")
			var ps: PackedVector2Array = []
			for f in 60:
				await get_tree().physics_frame
				ps.append(Vector2(j.global_position.x, j.global_position.z))
			Input.action_release("move_forward")
			total += 1
			var vai := -ps[59].distance_to(ps[29])
			var voltas := 0                                     # chegar e parar não é tremer: conta quantas vezes trocou de sentido
			for f in range(30, 60):
				var d := ps[f] - ps[f - 1]
				var e := ps[f - 1] - ps[f - 2]
				vai += d.length()
				voltas += int(d.length() > 0.0004 and e.length() > 0.0004 and d.dot(e) < 0.0)
			if voltas >= 6:
				treme.append([vai * 1000.0 / 30.0, j.global_position.snappedf(0.01), rad_to_deg(rumo)])
	treme.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	_ok("empurrar parede não sacode (%s, %d empurrões)" % [main.andar.bloco, total], total > 0 and (treme.is_empty() or treme[0][0] < 3.0), "treme em %d; pior: %s" % [treme.size(), "nenhum" if treme.is_empty() else "%.1f mm por quadro em %s, rumo %.0f" % treme[0]])


## Cantos da malha de navegação: ponta de aresta que só um polígono usa.
func _beiras_malha() -> Array[Vector3]:
	var m: NavigationMesh = main.andar.nav.navigation_mesh
	var vs := m.get_vertices()
	var conta := {}
	for k in m.get_polygon_count():
		var pl := m.get_polygon(k)
		for i in pl.size():
			var a := pl[i]
			var b := pl[(i + 1) % pl.size()]
			var e := Vector2i(mini(a, b), maxi(a, b))
			conta[e] = int(conta.get(e, 0)) + 1
	var r: Array[Vector3] = []
	for e: Vector2i in conta:
		if conta[e] > 1:
			continue
		for i: int in [e.x, e.y]:
			var q: Vector3 = main.andar.nav.global_transform * vs[i]
			if r.all(func(o: Vector3) -> bool: return o.distance_to(q) > 1.2):
				r.append(q)
	return r


## Andar sem malha: chão livre a menos de 1,1 m de uma parede, por raio, numa grade de 1,5 m.
func _beiras_raio() -> Array[Vector3]:
	var sp: PhysicsDirectSpaceState3D = main.player.get_world_3d().direct_space_state
	var cx := AABB(main.player.global_position, Vector3.ZERO)
	for n: Node in main.andar.find_children("*", "CollisionShape3D", true, false):
		cx = cx.expand((n as Node3D).global_position)
	var r: Array[Vector3] = []
	for ix in int(cx.size.x / 1.5) + 1:
		for iz in int(cx.size.z / 1.5) + 1:
			var x := cx.position.x + ix * 1.5
			var z := cx.position.z + iz * 1.5
			var y := cx.end.y + 3.0
			for nivel in 7:
				var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, y, z), Vector3(x, cx.position.y - 3.0, z), 1))
				if h.is_empty():
					break
				var pe: Vector3 = h["position"]
				y = pe.y - 0.4
				if (h["normal"] as Vector3).y < 0.8 or not _livre_em(pe + Vector3(0, 0.05, 0), 0.32):
					continue
				var olho := pe + Vector3(0, 1, 0)
				if range(12).any(func(k: int) -> bool: return not sp.intersect_ray(PhysicsRayQueryParameters3D.create(olho, olho + Vector3(cos(k * TAU / 12.0), 0, sin(k * TAU / 12.0)) * 1.1, 1)).is_empty()):
					r.append(pe)
	return r
