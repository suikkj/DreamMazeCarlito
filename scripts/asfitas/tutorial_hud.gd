extends CanvasLayer
## Tutorial das teclas no HUD — dicas contextuais no corredor inicial.
##
## Sequência curta (tutorial_keys.STEPS): mover → olhar → correr → agachar →
## interagir → visão noturna → mapa → inventário → diário → pausar. Uma dica por
## vez, discreta, no topo central, com keycaps desenhados (Plex Mono + sombra)
## e contorno escuro (lê em fundo claro e escuro). Sem painel/caixa.
##
## Cada passo some quando o jogador FAZ a ação (tecla lida do InputMap em tempo
## de execução — acompanha mapa/inventário remapeados) ou depois de alguns
## segundos. ENTER dispensa; a tecla de pausa também encerra. Ao terminar (ou
## ser dispensado / sair do corredor) grava `tutorial_keys_done` na run SEM
## salvar (o jogo só salva ao concluir objetivo): o save do próximo objetivo
## leva a flag e CONTINUAR depois do corredor não mostra mais o tutorial.
##
## Ligação em asfitas_main.gd: `tutorial = TUTORIAL_SCRIPT.new(); add_child(tutorial); tutorial.setup(self)`
## e `_tutorial_maybe_start()` depois de `_hud_on()`. API p/ QA: start(force),
## finish(reason), is_active(), step_index(), step_id(), current_keys(),
## current_text(), hint_visible(), signal finished(reason).

signal finished(reason: String)

const TutorialKeys := preload("res://scripts/asfitas/tutorial_keys.gd")

const FLAG_DONE := "tutorial_keys_done"
const SKIP_KEYCODES := [KEY_ENTER, KEY_KP_ENTER]
const LOOK_TRAVEL_PX := 42.0
const WALK_MOVE_M := 0.55
const RUN_SPEED_MIN := 2.9          # WALK_SPEED 2.15 / RUN_SPEED 4.05 (player.gd)
const FADE_IN := 3.4
const FADE_OUT := 5.5
const HINT_FONT := 20
const SKIP_FONT := 15
const CAP_FONT := 18
const CAP_H := 28.0

var main: Node = null

var _root: Control
var _row: HBoxContainer
var _caps: HBoxContainer
var _text: Label
var _skip: Label
var _chip: PanelContainer
var _caps_labels: Array = []
var _active := false
var _step := -1
var _step_t := 0.0
var _fade := 0.0
var _look_px := 0.0
var _move_from := Vector3.INF
var _last_reason := ""


func _ready() -> void:
	layer = 71
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()


func setup(main_node: Node) -> void:
	main = main_node


func _ign(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ign(_root)
	_root.visible = false
	add_child(_root)
	visible = false
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ign(margin)
	margin.add_theme_constant_override("margin_left", 96)
	margin.add_theme_constant_override("margin_right", 96)
	margin.add_theme_constant_override("margin_top", 54)
	margin.add_theme_constant_override("margin_bottom", 0)
	_root.add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	_ign(col)
	margin.add_child(col)
	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", 9)
	_row.custom_minimum_size.y = 34.0
	_ign(_row)
	# Cápsula escura discreta atrás da linha inteira (tampas + ação + ENTER
	# dispensa): sobre a porta branca o texto continua legível; no escuro ela
	# se funde ao fundo. Mesmo tom das tampas de tecla.
	_chip = PanelContainer.new()
	_chip.name = "HintChip"
	_chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_ign(_chip)
	var chip_sb := StyleBoxFlat.new()
	chip_sb.bg_color = Color(0.030, 0.029, 0.026, 0.88)
	chip_sb.set_corner_radius_all(6)
	chip_sb.content_margin_left = 10.0
	chip_sb.content_margin_right = 12.0
	chip_sb.content_margin_top = 3.0
	chip_sb.content_margin_bottom = 4.0
	_chip.add_theme_stylebox_override("panel", chip_sb)
	col.add_child(_chip)
	_chip.add_child(_row)
	_caps = HBoxContainer.new()
	_caps.alignment = BoxContainer.ALIGNMENT_CENTER
	_caps.add_theme_constant_override("separation", 5)
	_caps.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_ign(_caps)
	_row.add_child(_caps)
	# texto da ação: receita de legibilidade do HUD (a10) — contorno 2 px opaco +
	# sombra (2,2) 0,95 com contorno 3 px; lê sobre a porta branca e no escuro.
	_text = HorrorUI.mono("", HINT_FONT, HorrorUI.INK)
	_text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_text.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1.0))
	_text.add_theme_constant_override("outline_size", 2)
	_text.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	_text.add_theme_constant_override("shadow_offset_x", 2)
	_text.add_theme_constant_override("shadow_offset_y", 2)
	_text.add_theme_constant_override("shadow_outline_size", 3)
	_row.add_child(_text)
	var gap := Control.new()
	gap.custom_minimum_size.x = 24.0
	_ign(gap)
	_row.add_child(gap)
	# "ENTER dispensa" fica dentro da mesma cápsula (sem caixa própria): contorno
	# curto + sombra reforçam o miolo do texto.
	_skip = HorrorUI.mono("ENTER  dispensa", SKIP_FONT, Color(HorrorUI.INK, 0.95))
	_skip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_skip.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.90))
	_skip.add_theme_constant_override("outline_size", 2)
	_skip.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.90))
	_skip.add_theme_constant_override("shadow_offset_x", 1)
	_skip.add_theme_constant_override("shadow_offset_y", 1)
	_skip.add_theme_constant_override("shadow_outline_size", 3)
	_row.add_child(_skip)


# ---------------------------------------------------------------- API pública

func is_active() -> bool:
	return _active


func step_index() -> int:
	return _step


func step_id() -> String:
	if _step < 0 or _step >= TutorialKeys.STEPS.size():
		return ""
	return str(TutorialKeys.STEPS[_step]["id"])


func step_count() -> int:
	return TutorialKeys.STEPS.size()


## Legendas das teclas da dica atual (ex.: ["W","A","S","D"]), lidas do InputMap.
func current_keys() -> Array:
	var out: Array = []
	for kc in _caps_labels:
		out.append(str(kc.text))
	return out


func current_text() -> String:
	return str(_text.text) if _text != null else ""


## A dica está visível de fato (ativa, com alfa e sem modal por cima)?
func hint_visible() -> bool:
	return _active and _root != null and _root.visible and _fade > 0.5


func last_reason() -> String:
	return _last_reason


## Alfa atual da dica (0..1). A fase de QA espera chegar a 1,0 antes da captura.
func hint_alpha() -> float:
	return _fade


## Controles para medição de contraste na fase de QA (rótulo da ação, rótulo
## do "ENTER dispensa" e a cápsula escura que serve de fundo local aos dois).
func hint_label() -> Label:
	return _text


func skip_label() -> Label:
	return _skip


func hint_chip() -> PanelContainer:
	return _chip


# ---------------------------------------------------------------- fluxo

## Começa do primeiro passo. `force`/`from_step` só para QA (força o início
## ignorando a flag de já-feito e, opcionalmente, começa num passo dado).
func start(force := false, from_step := 0) -> void:
	if _active:
		return
	if not force and bool(Game.get_flag(FLAG_DONE, false)):
		return
	_active = true
	_last_reason = ""
	_fade = 0.0
	_root.modulate.a = 0.0
	_set_shown(true)
	_enter_step(clampi(from_step, 0, TutorialKeys.STEPS.size() - 1))


## Terminou (completou ou dispensou) → grava a flag na run, sem salvar.
func finish(reason := "done") -> void:
	if not _active:
		return
	_active = false
	_last_reason = reason
	_step = -1
	_mark_done()
	_fade = 0.0
	_set_shown(false)
	finished.emit(reason)


## Interrompe sem gravar a flag (não é usado no fluxo normal; ver _process).
func abort() -> void:
	if not _active:
		return
	_active = false
	_step = -1
	_fade = 0.0
	_set_shown(false)


## Só escreve a flag na run (sem save_game): o jogo só grava save ao concluir
## um objetivo, e o save do corredor leva a flag junto.
func _mark_done() -> void:
	if bool(Game.get_flag(FLAG_DONE, false)):
		return
	var flags: Variant = Game.run.get("flags", {})
	if not (flags is Dictionary):
		flags = {}
	(flags as Dictionary)[FLAG_DONE] = true
	Game.run["flags"] = flags


func _set_shown(on: bool) -> void:
	if _root == null:
		return
	if _root.visible == on and visible == on:
		return
	_root.visible = on
	visible = on


func _enter_step(i: int) -> void:
	_step = clampi(i, 0, TutorialKeys.STEPS.size() - 1)
	_step_t = 0.0
	_look_px = 0.0
	_move_from = _player_pos()
	_fade = 0.0
	_root.modulate.a = 0.0
	var step: Dictionary = TutorialKeys.STEPS[_step]
	_set_caps(TutorialKeys.step_keys(step))
	_text.text = str(step["text"])


func _set_caps(texts: Array) -> void:
	for c in _caps.get_children():
		_caps.remove_child(c)
		c.queue_free()
	_caps_labels.clear()
	for t in texts:
		var kc := _KeyCap.new(str(t), CAP_FONT)
		_caps.add_child(kc)
		_caps_labels.append(kc)


func _advance(reason := "action") -> void:
	if not _active:
		return
	if _step + 1 >= TutorialKeys.STEPS.size():
		finish(reason if reason == "skip" else "done")
		return
	_enter_step(_step + 1)


# ---------------------------------------------------------------- leitura do jogo

func _player() -> Variant:
	if main == null or not is_instance_valid(main):
		return null
	var pl: Variant = main.get("player")
	if pl == null or not is_instance_valid(pl):
		return null
	return pl


func _player_pos() -> Vector3:
	var pl: Variant = _player()
	if pl == null:
		return Vector3.INF
	return (pl as Node3D).global_position


## Pode mostrar a dica agora? (jogo em andamento, sem modal/cutscene/rewind,
## HUD visível, jogador vivo e com controle). Enquanto falso a dica some e o
## relógio do passo congela; quando o modal fecha ela volta.
func _can_show() -> bool:
	if main == null or not is_instance_valid(main):
		return false
	if str(main.get("mode")) != "game":
		return false
	if _truthy(main.get("_modal")) or _truthy(main.get("_ending_cutscene_on")) or _truthy(main.get("_rewind_active")) or _truthy(main.get("_death_choice_open")):
		return false
	var h: Variant = main.get("hud")
	if h == null or not is_instance_valid(h) or not bool((h as CanvasLayer).visible):
		return false
	var pl: Variant = _player()
	if pl == null:
		return false
	if bool(pl.get("cinematic")) or not bool(pl.get("alive")):
		return false
	return true


static func _truthy(v: Variant) -> bool:
	return v != null and bool(v)


func _step_auto_done(step: Dictionary) -> bool:
	match str(step["id"]):
		"move":
			var p := _player_pos()
			return p != Vector3.INF and p.distance_to(_move_from) > WALK_MOVE_M
		"look":
			return _look_px >= LOOK_TRAVEL_PX
		"sprint":
			var pl: Variant = _player()
			if pl == null:
				return false
			var v: Variant = pl.get("velocity")
			if v == null or not (v is Vector3):
				return false
			var vv: Vector3 = v
			return Vector2(vv.x, vv.z).length() > RUN_SPEED_MIN
		"crouch":
			return InputMap.has_action("crouch") and Input.is_action_pressed("crouch")
		"night_vision":
			var pl2: Variant = _player()
			return pl2 != null and bool(pl2.get("night_vision"))
	return false


func _process(delta: float) -> void:
	if not _active:
		return
	if main == null or not is_instance_valid(main):
		abort()
		return
	var room := str(main.get("current_location"))
	if str(main.get("mode")) != "game" or room != "corredor":
		# saiu do corredor (elevador/andar) ou voltou ao menu: não volta mais.
		finish("left")
		return
	var show_now := _can_show()
	if show_now and not _root.visible:
		_set_shown(true)
	_fade = move_toward(_fade, 1.0 if show_now else 0.0, delta * (FADE_IN if show_now else FADE_OUT))
	_root.modulate.a = _fade
	if not show_now:
		if _fade <= 0.001:
			_set_shown(false)
		return
	_step_t += delta
	var step: Dictionary = TutorialKeys.STEPS[_step]
	if _step_auto_done(step):
		_advance("action")
		return
	if _step_t >= float(step.get("auto", 12.0)):
		_advance("auto")


func _input(event: InputEvent) -> void:
	if not _active or _step < 0 or not _can_show():
		return
	if event is InputEventMouseMotion:
		if str(TutorialKeys.STEPS[_step]["id"]) == "look":
			_look_px += (event as InputEventMouseMotion).relative.length()
		return
	if not (event is InputEventKey):
		return
	var k := event as InputEventKey
	if not k.pressed or k.echo:
		return
	var code := int(k.keycode) if int(k.keycode) != 0 else int(k.physical_keycode)
	# ENTER dispensa; a tecla de pausa (ESC por padrão) também encerra.
	if code in SKIP_KEYCODES or int(k.physical_keycode) in SKIP_KEYCODES:
		finish("skip")
		return
	var step: Dictionary = TutorialKeys.STEPS[_step]
	var id := str(step["id"])
	if (InputMap.has_action("pause") and event.is_action_pressed("pause")) or code == KEY_ESCAPE:
		# o passo "pausa" fecha o tutorial; antes disso a tecla de pausa dispensa
		finish("done" if id == "pause" else "skip")
		return
	if id == "sprint" or id == "look":
		return   # correr = velocidade real (SHIFT + frente); olhar = mouse
	for target in step.get("targets", []):
		var t := str(target)
		if InputMap.has_action(t) and event.is_action_pressed(t):
			_advance("action")
			return


class _KeyCap extends Control:
	var text := ""
	var font_size := 18

	func _init(t: String = "", fs: int = 18) -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		font_size = fs
		set_text(t)

	func set_text(t: String) -> void:
		text = t
		var f: Font = HorrorUI.font_mono()
		var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		custom_minimum_size = Vector2(maxf(ceil(w) + 16.0, 30.0), 28.0)
		queue_redraw()

	func _draw() -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.045, 0.043, 0.040, 0.86)
		sb.border_color = Color(HorrorUI.INK, 0.80)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(5)
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
		sb.shadow_size = 2
		sb.shadow_offset = Vector2(0, 2)
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
		var f: Font = HorrorUI.font_mono()
		var asc := f.get_ascent(font_size)
		var desc := f.get_descent(font_size)
		var ty := (size.y + asc - desc) * 0.5
		var tw := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		draw_string(f, Vector2(round((size.x - tw) * 0.5), round(ty)), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, HorrorUI.INK)
