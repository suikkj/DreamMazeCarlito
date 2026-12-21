extends RefCounted
## Teclas do tutorial — lidas do InputMap em TEMPO DE EXECUÇÃO.
##
## Nada de letra fixa para mapa/inventário (outro agente troca os padrões para
## M/TAB e o jogador pode remapear): a legenda de cada tecla sai de
## `InputMap.action_get_events(acao)` → `physical_keycode` →
## `OS.get_keycode_string()`. O cartaz do corredor e as dicas do HUD leem
## sempre este arquivo, então os dois acompanham o mapeamento.
##
## Aqui também ficam as definições (fonte única) das linhas do cartaz e dos
## passos do HUD, na mesma ordem de `tools/gen_tutorial_poster.py` (que desenha
## as tampas de tecla vazias no papel e grava as posições em
## `data/tutorial_poster_layout.json`).

const POSTER_LAYOUT_PATH := "res://data/tutorial_poster_layout.json"
const POSTER_TEX_PATH := "res://assets/textures/tutorial_poster.png"
## Tamanho do cartaz no mundo (m); a textura é 1600×1200 (4:3). Grande de
## propósito: com FOV 74° vertical, é o mínimo para ler a ~2 m (fonte de 55 px
## na textura ≈ texto do rastreador do HUD a 2 m).
const POSTER_M := Vector2(1.80, 1.35)

## Linhas do cartaz: `id` (= chave em tutorial_poster_layout.json) e, para cada
## tampa desenhada, a ação do InputMap cuja tecla primária vai nela. Um texto
## começado por "@" é literal (não é tecla: "@MOUSE" = o mouse).
const POSTER_ROWS := [
	{"id": "move", "caps": ["move_forward", "move_left", "move_back", "move_right"]},
	{"id": "look", "caps": ["@MOUSE"]},
	{"id": "sprint", "caps": ["sprint"]},
	{"id": "crouch", "caps": ["crouch"]},
	{"id": "interact", "caps": ["interact"]},
	{"id": "night_vision", "caps": ["night_vision"]},
	{"id": "mic", "caps": ["mic"]},
	{"id": "map", "caps": ["map"]},
	{"id": "inventory", "caps": ["inventory"]},
	{"id": "journal", "caps": ["journal"]},
	{"id": "focus", "caps": ["focus"]},
	{"id": "rebobinar", "caps": ["rewind"]},
	{"id": "hold_breath", "caps": ["hold_breath"]},
	{"id": "pause", "caps": ["pause"]},
]

## Passos do HUD, em sequência curta: mover → olhar → correr → agachar →
## interagir → visão noturna → mapa → inventário → diário → pausar.
## `targets` são ações do InputMap; `fixed` é texto sem tecla (mouse);
## `auto` = segundos até o passo andar sozinho se o jogador não fizer a ação.
const STEPS := [
	{"id": "move", "targets": ["move_forward", "move_left", "move_back", "move_right"], "text": "andar", "auto": 11.0},
	{"id": "look", "targets": [], "fixed": "MOUSE", "text": "olhar em volta", "auto": 11.0},
	{"id": "sprint", "targets": ["sprint"], "text": "correr", "auto": 12.0},
	{"id": "crouch", "targets": ["crouch"], "text": "agachar", "auto": 12.0},
	{"id": "interact", "targets": ["interact"], "text": "interagir", "auto": 12.0},
	{"id": "night_vision", "targets": ["night_vision"], "text": "visão noturna", "auto": 12.0},
	{"id": "map", "targets": ["map"], "text": "mapa", "auto": 13.0},
	{"id": "inventory", "targets": ["inventory"], "text": "inventário", "auto": 13.0},
	{"id": "journal", "targets": ["journal"], "text": "diário", "auto": 13.0},
	{"id": "pause", "targets": ["pause"], "text": "pausa", "auto": 13.0},
]


## Tecla física primária da ação (0 se a ação não existe ou não tem tecla).
static func primary_keycode(action: String) -> int:
	if not InputMap.has_action(action):
		return 0
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			var k := ev as InputEventKey
			var code := int(k.physical_keycode)
			if code == 0:
				code = int(k.keycode)
			if code != 0:
				return code
	return 0


## Legenda curta da tecla, em maiúsculas: "W", "SHIFT", "CTRL", "ESC", "TAB", "M".
static func key_label(action: String) -> String:
	var code := primary_keycode(action)
	if code == 0:
		return "?"
	return normalize_key_name(OS.get_keycode_string(code))


static func normalize_key_name(raw: String) -> String:
	var t := raw.strip_edges().to_upper()
	match t:
		"ESCAPE":
			return "ESC"
		"BACKSPACE":
			return "BKSP"
		"CAPSLOCK":
			return "CAPS"
		"PAGEUP":
			return "PGUP"
		"PAGEDOWN":
			return "PGDN"
		"PRINT":
			return "PRTSC"
		"KP ENTER":
			return "ENTER"
		"SPACE":
			return "ESPAÇO"
	return t


## Legenda de cada tampa de uma linha do cartaz.
static func poster_row_texts(row_def: Dictionary) -> Array:
	var out: Array = []
	for item in row_def.get("caps", []):
		var a := str(item)
		if a.begins_with("@"):
			out.append(a.substr(1))
		else:
			out.append(key_label(a))
	return out


## Legendas de um passo do HUD (keycaps desenhados na dica).
static func step_keys(step: Dictionary) -> Array:
	var out: Array = []
	if step.has("fixed"):
		out.append(str(step["fixed"]))
		return out
	for a in step.get("targets", []):
		out.append(key_label(str(a)))
	return out


## `data/tutorial_poster_layout.json` (geometria das tampas em px da imagem).
static func load_layout() -> Dictionary:
	if not FileAccess.file_exists(POSTER_LAYOUT_PATH):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(POSTER_LAYOUT_PATH))
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


## O tutorial só começa sozinho num jogo novo no corredor, nunca em modo de QA
## silenciado e nunca duas vezes na mesma run.
static func should_start(loc: String, silent: bool, done: bool) -> bool:
	return loc == "corredor" and not silent and not done
