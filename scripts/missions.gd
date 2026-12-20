extends RefCounted
## Missões do Capítulo 1 — FONTE ÚNICA (reforma de 20/12/2026, Fase 3).
##
## Antes havia duas listas que podiam divergir (`STORY_OBJECTIVES` e a cadeia de
## `if`s em `Game.current_objective`) e nenhuma delas cobria o Poço de Carga, a
## Lavanderia/calha nem a Câmara Escura: o objetivo ficava em "ENTRE NO ELEVADOR
## DE CARGA" durante o trecho inteiro. Aqui cada missão é um registro e o estado
## sai do que o mundo já grava (flags): nada de estado paralelo no save.
##
## Regras
## - `done` é uma lista de fichas, TODAS verdadeiras: `"flag"` (booleano) ou
##   `"ge:flag:N"` (inteiro >= N).
## - Uma missão também conta como feita quando uma missão POSTERIOR de outro
##   grupo já foi cumprida (saves antigos, testes que ligam flags direto e
##   jogadores que resolvem fora de ordem não ficam presos num passo velho).
## - `group`: missões em paralelo (as três pistas do Quarto?). Todas as que ainda
##   faltam ficam "ativas" ao mesmo tempo; o HUD mostra a primeira e o "+N".
## - `optional`: aparece no Diário, nunca vira o objetivo do HUD.
## - Os títulos seguem o estilo "LUGAR: AÇÃO" porque o QA e o --mission-test
##   procuram essas palavras (MAPA, ELEVADOR, ESCRITÓRIO, ACHADOS, ARQUIVO,
##   ARMÁRIO, ENFERMARIA, CAPELA, CABO, MÁQUINAS, VÁLVULA, CARGA, CRISÁLIDA).
## - Sem seta e sem marcação de caminho: o mapa só aponta o ANDAR (decisão D7).
##
## Uso: `const Missions := preload("res://scripts/missions.gd")`.

## Locais cuja visita vira flag `seen_<local>` (gravada por `Game.set_location`).
const SEEN_LOCATIONS: Array = ["poco_carga", "lavanderia", "corredor_calha", "camara_escura", "quarto", "crisalida"]

const CHAIN: Array = [
	# ------------------------------------------------------------- corredor
	{
		"id": "mapa", "section": "CORREDOR", "title": "RETIRE O MAPA DA PAREDE",
		"floor": 0, "room": "corredor", "done": ["map_taken"],
		"hints": [
			"Olhe as paredes do corredor.",
			"Há uma planta do prédio presa na parede, perto do elevador.",
			"Chegue perto da planta e aperte E para retirá-la.",
		],
	},
	{
		"id": "elevador", "section": "CORREDOR", "title": "ENTRE NO ELEVADOR E APERTE O PAINEL",
		"floor": 0, "room": "corredor", "done": ["elevator_used"],
		"hints": [
			"O painel interno do elevador só acorda com o mapa em mãos.",
			"O elevador fica no fim do corredor, com as portas abertas.",
			"Entre na cabine, aperte E no painel e escolha o andar 1.",
		],
	},
	# ---------------------------------------------------- escritório/achados
	{
		"id": "bilhete", "section": "ESCRITÓRIO E ACHADOS", "title": "ESCRITÓRIO: LEIA O BILHETE DE GLADOS",
		"floor": 1, "room": "escritorio", "done": ["office_note_read"],
		"hints": [
			"A planta marca o Escritório de Lynnus, no andar 1.",
			"O bilhete está sobre a mesa, perto do laptop.",
			"Aperte E no bilhete de Glados. O que está escrito nele diz que a chave do armário foi para os Achados e Perdidos.",
		],
	},
	{
		"id": "gaveta", "section": "ESCRITÓRIO E ACHADOS", "title": "ACHADOS E PERDIDOS: ABRA A GAVETA",
		"floor": 2, "room": "achados", "done": ["drawer_open"],
		"hints": [
			"O calendário do Escritório está marcado em uma data.",
			"A gaveta dos Achados e Perdidos, no andar 2, pede quatro dígitos: dia e mês.",
			"A data do calendário é 12/07: a gaveta abre com 0712.",
		],
	},
	# ------------------------------------------------------------- arquivo
	{
		"id": "arquivo_acesso", "section": "ARQUIVO MORTO", "title": "ARQUIVO MORTO: ABRA A PORTA DO ARQUIVO",
		"floor": 3, "room": "arquivo", "done": ["archive_open"],
		"hints": [
			"O elevador não para no andar 3 (SOBRECARGA).",
			"A escada de emergência dos Achados desce até o labirinto do andar 3.",
			"A porta do Arquivo abre com a terceira palavra da oração de Agaleon: PERDICAO.",
		],
	},
	{
		"id": "caixa13", "section": "ARQUIVO MORTO", "title": "ARQUIVO MORTO: ABRA A CAIXA 13",
		"floor": 3, "room": "arquivo", "done": ["archive_box_open"],
		"hints": [
			"O caderno de transferências fala da caixa 13, nas estantes do Arquivo.",
			"O selo de Agaleon não cede com as mãos.",
			"Use a chave de fenda da gaveta dos Achados na caixa 13.",
		],
	},
	{
		"id": "armario", "section": "ARQUIVO MORTO", "title": "VOLTE AO ESCRITÓRIO E ABRA O ARMÁRIO",
		"floor": 1, "room": "escritorio", "done": ["cabinet_open"],
		"hints": [
			"A caixa 13 guardava a chave do armário do Dr. Linus.",
			"O armário fica no Escritório, no andar 1.",
			"Com a chave no inventário, aperte E no armário.",
		],
	},
	# --------------------------------------------------- enfermaria e capela
	{
		"id": "caixa_musica", "section": "ENFERMARIA E CAPELA", "title": "ENFERMARIA: ABRA A CAIXA DE MÚSICA",
		"floor": 4, "room": "enfermaria", "done": ["music_box_open"],
		"hints": [
			"O cartão do hino que estava no armário tem uma melodia.",
			"A caixa de música está na Enfermaria, no andar 4.",
			"São cinco teclas. A melodia é 3-1-4-2-5.",
		],
	},
	{
		"id": "velas", "section": "ENFERMARIA E CAPELA", "title": "CAPELA: ACENDA AS VELAS NA ORDEM",
		"floor": 5, "room": "capela", "done": ["candles_done"],
		"hints": [
			"A ordem das velas vem da oração de Agaleon.",
			"AGALEON, depois PIEDADE, depois PERDIÇÃO.",
			"Acenda as velas do altar da Capela nessa ordem.",
		],
	},
	{
		"id": "cabo", "section": "ENFERMARIA E CAPELA", "title": "CAPELA: PEGUE O CABO DA VÁLVULA",
		"floor": 5, "room": "capela", "done": ["cabo_taken"],
		"hints": [
			"Algo ficou escondido perto do altar.",
			"O cabo da válvula estava atrás do altar da Capela.",
			"Aperte E atrás do altar para pegar o cabo.",
		],
	},
	# ------------------------------------------------------ sala de máquinas
	{
		"id": "fusiveis", "section": "SALA DE MÁQUINAS", "title": "SALA DE MÁQUINAS: REÚNA OS TRÊS FUSÍVEIS",
		"floor": 6, "room": "maquinas", "done": ["fuses_inserted"],
		"steps": [
			{"label": "fusível 1", "tok": "maze_fuse_1_taken"},
			{"label": "fusível 2", "tok": "maze_fuse_2_taken"},
			{"label": "fusível 3", "tok": "maze_fuse_3_taken"},
			{"label": "painel das máquinas", "tok": "fuses_inserted"},
		],
		"hints": [
			"Lynnus escondeu os três fusíveis pelo labirinto do andar 6.",
			"O primeiro está numa caixa parafusada; o segundo, num cano escuro; o terceiro, num nicho da rota do Drifter.",
			"A chave de fenda abre a caixa, a visão noturna (F) mostra o cano e esconder-se por um segundo revela o nicho.",
		],
	},
	{
		"id": "valvulas", "section": "SALA DE MÁQUINAS", "title": "FECHE A VÁLVULA: C → A → B",
		"floor": 6, "room": "maquinas", "done": ["valves_done"],
		"hints": [
			"O diagrama das válvulas está no laptop de Lynnus.",
			"A ordem de fechamento tem três letras.",
			"Feche as válvulas na ordem C, A, B.",
		],
	},
	{
		"id": "carga", "section": "SALA DE MÁQUINAS", "title": "ENTRE NO ELEVADOR DE CARGA",
		"floor": 6, "room": "maquinas", "done": ["seen_poco_carga"],
		"hints": [
			"O gerador ligou e o elevador principal caiu.",
			"O elevador de carga fica na própria Sala de Máquinas.",
			"As portas do elevador de carga abriram: aperte E dentro dele.",
		],
	},
	# ---------------------------------------------------------- poço de carga
	{
		"id": "poco", "section": "POÇO DE CARGA", "title": "POÇO DE CARGA: ACENDA AS TRÊS LUZES",
		"floor": 6, "room": "poco_carga", "done": ["poco_carga_done"],
		"steps": [
			{"label": "disjuntor", "tok": "poco_breaker_done"},
			{"label": "grade pantográfica", "tok": "poco_gate_done"},
			{"label": "manivela (três voltas)", "tok": "ge:poco_crank_steps:3"},
		],
		"hints": [
			"A plataforma está morta: três luzes precisam acender.",
			"Disjuntor, grade pantográfica e manivela (três voltas). Ao abaixar o disjuntor, uma figura começa a andar.",
			"Não demore: a figura anda devagar, mas não para.",
		],
	},
	{
		"id": "descer", "section": "POÇO DE CARGA", "title": "POÇO DE CARGA: DESÇA PELA PLATAFORMA",
		"floor": 6, "room": "poco_carga", "done": ["cs11_seen"],
		"hints": [
			"As três luzes estão acesas.",
			"A plataforma fica no meio do poço.",
			"Aperte E na plataforma para descer até o andar 8.",
		],
	},
	# ---------------------------------------------------------- lavanderia
	{
		"id": "tambor", "section": "LAVANDERIA", "title": "LAVANDERIA: ABRA O TAMBOR 02", "optional": true,
		"floor": 8, "room": "lavanderia", "done": ["washer_done"],
		"hints": [
			"A Lavanderia cheira a sabão barato e a algo escuro.",
			"As máquinas de lavar ficam ao longo da parede.",
			"Aperte E no tambor 02 da máquina de lavar.",
		],
	},
	{
		"id": "calha", "section": "LAVANDERIA", "title": "LAVANDERIA: ABRA A CALHA DE ROUPA",
		"floor": 8, "room": "lavanderia", "done": ["calha_open"],
		"hints": [
			"Uma grade na parede leva a um duto de roupa.",
			"O cadeado pede dois dígitos: o número do lençol que falta no varal.",
			"O lençol que falta é o 04.",
		],
	},
	{
		"id": "corredor_calha", "section": "LAVANDERIA", "title": "CALHA: CHEGUE À PORTA \"QUARTO?\"",
		"floor": 9, "room": "corredor_calha", "done": ["cs13_seen"],
		"hints": [
			"A calha desce por um corredor estreito de metal.",
			"No fim do corredor há uma porta de madeira com uma placa torta.",
			"Abra a porta marcada \"QUARTO?\" a giz.",
		],
	},
	# -------------------------------------------------------------- quarto?
	{
		"id": "camara", "section": "QUARTO?", "group": "quarto", "title": "QUARTO?: REVELE A POLAROID NA CÂMARA ESCURA",
		"floor": 9, "room": "camara_escura", "done": ["camara_revelada"],
		"steps": [
			{"label": "revelador", "tok": "ge:camara_step:1"},
			{"label": "interruptor", "tok": "ge:camara_step:2"},
			{"label": "fixador", "tok": "camara_revelada"},
		],
		"hints": [
			"O Quarto? tem uma porta para a Câmara Escura.",
			"São três bandejas: revelador, interruptor e fixador. Fora de ordem, a imagem vela.",
			"Revelador (bandeja da esquerda), depois o interruptor, depois o fixador.",
		],
	},
	{
		"id": "maquete", "section": "QUARTO?", "group": "quarto", "title": "QUARTO?: MEÇA A MAQUETE CONTRA A PLANTA",
		"floor": 9, "room": "quarto", "done": ["eo04_solved"],
		"steps": [
			{"label": "planta da casa", "tok": "eo04_plan"},
			{"label": "maquete medida", "tok": "eo04_solved"},
		],
		"hints": [
			"A mesa de apoio tem uma planta e uma maquete.",
			"Leia a planta da casa antes de medir a maquete: ela está em escala 1:50.",
			"A planta tem quatro janelas e a maquete, três. A parede sul é falsa.",
		],
	},
	{
		"id": "vitrola", "section": "QUARTO?", "group": "quarto", "title": "QUARTO?: TOQUE A VITROLA AO CONTRÁRIO",
		"floor": 9, "room": "quarto", "done": ["vitrola_played"],
		"steps": [
			{"label": "agulha", "tok": "agulha_vitrola"},
			{"label": "disco ao contrário", "tok": "vitrola_played"},
		],
		"hints": [
			"A vitrola está sem agulha.",
			"O cassete de Oribela, que estava na caixa de música, guarda uma agulha.",
			"Use a vitrola duas vezes: primeiro para pôr a agulha, depois para tocar o disco.",
		],
	},
	{
		"id": "bancada", "section": "QUARTO?", "title": "QUARTO?: REVELE A MEMÓRIA NA BANCADA",
		"floor": 9, "room": "quarto", "done": ["memory_done"],
		"hints": [
			"A bancada tem três encaixes: MEU, DELES, O QUE NÃO É MEU.",
			"A foto Polaroid, o recibo de Jericó e o grampo de Oribela ocupam os encaixes.",
			"A bancada só fecha depois da polaroid revelada, da maquete medida e da vitrola tocada.",
		],
	},
	# -------------------------------------------------------------- crisálida
	{
		"id": "atravesse", "section": "CRISÁLIDA", "title": "ATRAVESSE A PAREDE ATÉ A CRISÁLIDA",
		"floor": 10, "room": "crisalida", "done": ["seen_crisalida"],
		"hints": [
			"A parede atrás da bancada se abriu.",
			"Um corredor de metal e ouro espera do outro lado.",
			"Atravesse a parede: a Crisálida está no fim do corredor.",
		],
	},
	{
		"id": "crisalida", "section": "CRISÁLIDA", "title": "CRISÁLIDA: ENCARE O QUE RESTA",
		"floor": 10, "room": "crisalida", "done": ["tape01_done"],
		"hints": [
			"Não há mais para onde ir.",
			"A Crisálida está no centro da sala.",
			"Aperte E na Crisálida e escolha o que ser.",
		],
	},
]

const MAX_HINT := 3


# ------------------------------------------------------------------ fichas

## Flags a consultar: as da run atual ou um dicionário avulso (ex.: o JSON do
## save lido pelo menu do título, sem carregar a run).
static func _fl(flags: Variant = null) -> Dictionary:
	if flags is Dictionary:
		return flags
	var f: Variant = Game.run.get("flags", {})
	return f if f is Dictionary else {}


static func _tok(t: String, fl: Dictionary) -> bool:
	if t.begins_with("ge:"):
		var p := t.split(":")
		return p.size() >= 3 and int(fl.get(p[1], 0)) >= int(p[2])
	return bool(fl.get(t, false))


static func own_done(m: Dictionary, flags: Variant = null) -> bool:
	var fl := _fl(flags)
	var toks: Array = m.get("done", [])
	if toks.is_empty():
		return false
	for t in toks:
		if not _tok(str(t), fl):
			return false
	return true


static func _grp(m: Dictionary) -> String:
	return str(m.get("group", ""))


## Estado de cada missão: "done" | "active" | "future" | "open" (opcional já
## disponível). Mesma ordem de CHAIN.
static func states(flags: Variant = null) -> Array:
	var n := CHAIN.size()
	var own: Array = []
	for i in n:
		own.append(own_done(CHAIN[i], flags))
	var out: Array = []
	out.resize(n)
	var active_group := ""
	var found_active := false
	for i in n:
		var m: Dictionary = CHAIN[i]
		var optional := bool(m.get("optional", false))
		if bool(own[i]):
			out[i] = "done"
			continue
		var implied := false
		if not optional:
			for k in range(i + 1, n):
				var mk: Dictionary = CHAIN[k]
				if bool(own[k]) and not bool(mk.get("optional", false)) and (_grp(m) == "" or _grp(mk) != _grp(m)):
					implied = true
					break
		if implied:
			out[i] = "done"
			continue
		if optional:
			out[i] = "future"
			continue
		if not found_active:
			found_active = true
			active_group = _grp(m)
			out[i] = "active"
		elif active_group != "" and _grp(m) == active_group:
			out[i] = "active"
		else:
			out[i] = "future"
	# opcionais ficam "open" quando a missão principal anterior já foi cumprida
	for i in n:
		if bool((CHAIN[i] as Dictionary).get("optional", false)) and str(out[i]) == "future":
			var j := i - 1
			while j >= 0 and bool((CHAIN[j] as Dictionary).get("optional", false)):
				j -= 1
			if j >= 0 and str(out[j]) == "done":
				out[i] = "open"
	return out


static func index_of(id: String) -> int:
	for i in CHAIN.size():
		if str((CHAIN[i] as Dictionary).get("id", "")) == id:
			return i
	return -1


static func mission(id: String) -> Dictionary:
	var i := index_of(id)
	return CHAIN[i] if i >= 0 else {}


## Primeira missão ativa ({} se a cadeia terminou).
static func active(flags: Variant = null) -> Dictionary:
	var st := states(flags)
	for i in CHAIN.size():
		if str(st[i]) == "active":
			return CHAIN[i]
	return {}


## Quantas OUTRAS missões em paralelo estão abertas junto com a ativa.
static func extra_active() -> int:
	var n := 0
	for s in states():
		if str(s) == "active":
			n += 1
	return maxi(0, n - 1)


## Título do objetivo atual ("" se a cadeia terminou). É o que
## `Game.current_objective()` devolve.
static func current_title(flags: Variant = null) -> String:
	return str(active(flags).get("title", ""))


## Andar de destino da missão ativa (-99 = sem destino).
static func active_floor() -> int:
	var a := active()
	if a.is_empty():
		return -99
	return int(a.get("floor", -99))


static func total_main() -> int:
	var n := 0
	for m in CHAIN:
		if not bool((m as Dictionary).get("optional", false)):
			n += 1
	return n


static func done_main() -> int:
	var st := states()
	var n := 0
	for i in CHAIN.size():
		if not bool((CHAIN[i] as Dictionary).get("optional", false)) and str(st[i]) == "done":
			n += 1
	return n


## "ANDAR 03  ·  ARQUIVO MORTO". Com `compact`, omite o nome da sala quando o
## título já o cita ("ARQUIVO MORTO: ABRA A CAIXA 13" → "ANDAR 03").
static func where_text(m: Dictionary, compact := false) -> String:
	var f := int(m.get("floor", -99))
	if f == -99:
		return ""
	var room := str(m.get("room", ""))
	var name := str(Game.ROOM_NAMES.get(room, room.to_upper()))
	if compact and str(m.get("title", "")).contains(name):
		return "ANDAR %s" % Game.floor_label(f)
	return "ANDAR %s  ·  %s" % [Game.floor_label(f), name]


## "2/3" para missões com `steps`; "" nas demais.
static func progress_text(m: Dictionary) -> String:
	var steps: Array = m.get("steps", [])
	if steps.is_empty():
		return ""
	var k := 0
	var fl := _fl()
	for s in steps:
		if _tok(str((s as Dictionary).get("tok", "")), fl):
			k += 1
	return "%d/%d" % [k, steps.size()]


## Visão completa para o Diário e para o HUD. Não revela missões futuras além
## de quantas faltam.
static func view() -> Dictionary:
	var st := states()
	var rows: Array = []
	var upcoming := 0
	for i in CHAIN.size():
		var m: Dictionary = CHAIN[i]
		var s := str(st[i])
		if s == "future" and not bool(m.get("optional", false)):
			upcoming += 1
			continue
		if s == "future":
			continue
		var steps_out: Array = []
		var fl_now := _fl()
		for sp in m.get("steps", []):
			steps_out.append({"label": str((sp as Dictionary).get("label", "")), "done": _tok(str((sp as Dictionary).get("tok", "")), fl_now)})
		var lvl := hint_level(str(m.get("id", "")))
		var revealed: Array = []
		for h in range(mini(lvl, MAX_HINT)):
			revealed.append(str((m.get("hints", []) as Array)[h]))
		rows.append({
			"id": str(m.get("id", "")),
			"section": str(m.get("section", "")),
			"title": str(m.get("title", "")),
			"state": s,
			"optional": bool(m.get("optional", false)),
			"floor": int(m.get("floor", -99)),
			"where": where_text(m),
			"steps": steps_out,
			"progress": progress_text(m),
			"hint_level": lvl,
			"hints": revealed,
		})
	return {"rows": rows, "upcoming": upcoming, "done": done_main(), "total": total_main()}


# ------------------------------------------------------------------ dicas

static func hint_level(id: String) -> int:
	var d: Variant = Game.run.get("mission_hints", {})
	if d is Dictionary:
		return clampi(int((d as Dictionary).get(id, 0)), 0, MAX_HINT)
	return 0


## Revela a próxima dica da missão (no máximo 3). Devolve o texto novo ou "".
static func reveal_hint(id: String) -> String:
	var m := mission(id)
	if m.is_empty():
		return ""
	var lvl := hint_level(id)
	if lvl >= MAX_HINT:
		return ""
	var d: Dictionary = {}
	var cur: Variant = Game.run.get("mission_hints", {})
	if cur is Dictionary:
		d = cur
	d[id] = lvl + 1
	Game.run["mission_hints"] = d
	return str((m.get("hints", []) as Array)[lvl])


# ------------------------------------------------------------------ HUD

## Dados do rastreador do HUD: {title, where, extra, id}. Vazio = sem objetivo.
static func hud() -> Dictionary:
	var a := active()
	if a.is_empty():
		return {}
	return {
		"id": str(a.get("id", "")),
		"title": str(a.get("title", "")),
		"floor": int(a.get("floor", -99)),
		"where": where_text(a, true),
		"extra": extra_active(),
	}
