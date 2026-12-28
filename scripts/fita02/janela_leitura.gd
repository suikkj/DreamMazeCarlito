class_name Fita02Leitura
extends Control
## Sala de ruído: ler uma folha sem errar. A cada chiado uma palavra da folha troca; achar qual foi. As trocas ficam,
## e a folha acaba dizendo outra coisa. Palavra com "_" é uma peça só ("cada_um").

signal fechar(v: Variant)

const TEXTO := "Toda manhã, às sete e treze, a escola acorda. As crianças entram em fila e leem em voz alta. Quem lê sem errar ganha um prêmio. A professora sorri. Depois da aula, cada_um volta para casa."
const TROCAS := [["manhã,", "noite,"], ["prêmio.", "número."], ["acorda.", "espera."], ["sorri.", "anota."], ["crianças", "cobaias"], ["cada_um", "ninguém"]]
const FALAS := ["Era manhã. Eu li manhã.", "Prêmio virou número.", "A escola espera quem?", "Não sorri em nenhuma das sete fotos mesmo.", "Cobaias.", "Essa eu já sabia."]

var main: Node
var rodada := 0
var _pal: Array[Button] = []
var _alvo: Button
var _folha: Panel
var _fluxo: HFlowContainer
var _chiado: ColorRect
var _msg: Label
var _leds: Array[ColorRect] = []
var _base := Vector2.ZERO
var _ruido := 0.35
var _pico := 0.0
var _t := 0.0
var _na := 0.0
var _pode := false
var _erros := 0
var _fonte: Font


func _ready() -> void:
	name = "treino"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var t := get_viewport_rect().size
	var e := t.y / 1080.0
	_fonte = load("res://assets/fonts/SpecialElite-Regular.ttf")
	_folha = Panel.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color("ebe4d0")
	st.shadow_color = Color(0, 0, 0, 0.6)
	st.shadow_size = int(26 * e)
	_folha.add_theme_stylebox_override("panel", st)
	_folha.size = Vector2(1180, 760) * e
	_base = Vector2((t.x - _folha.size.x) * 0.5, 96 * e)
	_folha.position = _base
	_folha.rotation = -0.006
	add_child(_folha)
	var tit := _rotulo("FOLHA DE TREINO  ·  PACIENTE 009", 34 * e, Color("26262a"))
	tit.position = Vector2(64, 44) * e
	_folha.add_child(tit)
	var li := ColorRect.new()
	li.color = Color("26262a")
	li.position = Vector2(64, 96) * e
	li.size = Vector2(_folha.size.x - 128 * e, 3 * e)
	_folha.add_child(li)
	_fluxo = HFlowContainer.new()
	_fluxo.position = Vector2(64, 132) * e
	_fluxo.size = Vector2(_folha.size.x - 128 * e, 520 * e)
	_fluxo.add_theme_constant_override("h_separation", int(4 * e))
	_fluxo.add_theme_constant_override("v_separation", int(10 * e))
	_folha.add_child(_fluxo)
	for w in TEXTO.split(" "):
		var b := Button.new()
		b.text = w.replace("_", " ")
		b.set_meta("w", w)
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_font_override("font", _fonte)
		b.add_theme_font_size_override("font_size", int(46 * e))
		for k: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0, 0, 0, 0)
			sb.set_content_margin_all(5 * e)
			if k in ["hover", "focus"]:
				sb.border_width_bottom = maxi(2, int(4 * e))
				sb.border_color = Color("a8483a")
			b.add_theme_stylebox_override(k, sb)
		for k: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(k, Color("2b2925"))
		b.pressed.connect(_escolheu.bind(b))
		b.mouse_entered.connect(b.grab_focus)
		_fluxo.add_child(b)
		_pal.append(b)
	for i in TROCAS.size():
		var c := ColorRect.new()
		c.position = Vector2(_folha.size.x - 64 * e - (TROCAS.size() - i) * 34 * e, 52 * e)
		c.size = Vector2(24, 24) * e
		_folha.add_child(c)
		_leds.append(c)
	_chiado = ColorRect.new()
	_chiado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chiado.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var m := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
uniform float forca = 0.3; uniform float s = 0.0;
float h(vec2 p, float k) { uint x = uint(p.x) * 1664525u ^ uint(p.y) * 1013904223u ^ uint(k * 997.0) * 69069u; x ^= x >> 13u; x *= 1274126177u; x ^= x >> 16u; return float(x & 65535u) / 65535.0; }
void fragment() {
	vec2 p = floor(FRAGCOORD.xy / 2.0); float k = floor(TIME * 24.0) + s;
	float g = h(p, k); float faixa = smoothstep(0.80, 1.0, h(vec2(1.0, floor(FRAGCOORD.y / 26.0)), floor(TIME * 9.0)));
	float a = forca * (0.55 + 0.9 * faixa);
	COLOR = vec4(vec3(g), clamp(a * (0.55 + 0.45 * g), 0.0, 1.0));
}"""
	m.shader = sh
	_chiado.material = m
	add_child(_chiado)
	_msg = _rotulo("", 34 * e, Color("e8dcc0"))
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg.position = Vector2(0, 884 * e)
	_msg.size = Vector2(t.x, 50 * e)
	add_child(_msg)
	var r := Controle.frase(HorrorUI.mono("", int(20 * e)), "CLIQUE ou ENTER  marcar a palavra que mudou      ESC  sair", "DIRECIONAL  escolher      A  marcar a palavra que mudou      B  sair")
	r.position = Vector2(90 * e, t.y - 38 * e)
	add_child(r)
	_luzes()
	_msg.text = "Leia. Quando chiar, uma palavra muda."
	_comecar.call_deferred()


func _rotulo(t: String, tam: float, c: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", _fonte)
	l.add_theme_font_size_override("font_size", int(tam))
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _comecar() -> void:
	_pal[0].grab_focus()
	await _esperar(5.0)
	_trocar()


func _esperar(s: float) -> void:
	await get_tree().create_timer(0.02 if main.pressa else s, true, false, true).timeout


func _trocar() -> void:
	if not is_inside_tree() or rodada >= TROCAS.size():
		return
	_pode = false
	_pico = 1.0
	main.tocar("disjuntor", -16.0, 1.4)
	await _esperar(0.42)
	if not is_inside_tree():
		return
	for b in _pal:
		if b.get_meta("w") == TROCAS[rodada][0]:
			_alvo = b
	_alvo.text = str(TROCAS[rodada][1]).replace("_", " ")
	_na = 0.0
	await _esperar(0.25)
	_pode = true
	if main.robo:                                      # o robô joga: erra a primeira de propósito e acerta o resto
		_escolheu.call_deferred(_pal[0] if _erros == 0 else _alvo)


func _escolheu(b: Button) -> void:
	if not _pode:
		return
	if b != _alvo:
		_pode = false
		_erros += 1
		main.tocar("erro", -10.0)
		_msg.text = "Não. Essa já estava aí."
		_ruido = minf(0.60, _ruido + 0.05)
		_alvo.text = str(_alvo.get_meta("w")).replace("_", " ")
		_alvo.rotation = 0.0
		await _esperar(1.5)
		_trocar()
		return
	_pode = false
	for k: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, Color("a02c20"))
	b.rotation = 0.0
	main.tocar("lapis", -8.0)
	_msg.text = FALAS[rodada]
	rodada += 1
	_alvo = null
	_ruido = maxf(0.16, _ruido - 0.02)
	_luzes()
	await _esperar(2.4)
	if not is_inside_tree():
		return
	if rodada >= TROCAS.size():
		_acabar()
	else:
		_msg.text = ""
		_trocar()


func _acabar() -> void:
	main.tocar("acerto", -6.0)
	_ruido = 0.0
	_msg.text = "“Leitura sem erro. Pode ir, paciente.”"
	await _esperar(4.2)
	fechar.emit(true)


func _luzes() -> void:
	for i in _leds.size():
		_leds[i].color = Color("a02c20") if i < rodada else Color("c8c0aa")


func _process(delta: float) -> void:
	_t += delta
	_na += delta
	_pico = maxf(0.0, _pico - delta * 1.9)
	var f := _ruido * (0.75 + 0.25 * sin(_t * 3.1) * sin(_t * 1.3)) + smoothstep(0.0, 0.7, _pico)
	(_chiado.material as ShaderMaterial).set_shader_parameter("forca", f)
	_folha.position = _base + Vector2(sin(_t * 1.7) * 2.0 + randf_range(-1, 1) * _pico * 14.0, cos(_t * 1.3) * 1.6 + randf_range(-1, 1) * _pico * 9.0)
	if _alvo != null and _pode and _na > 12.0:            # demorou: a palavra treme
		_alvo.pivot_offset = _alvo.size * 0.5
		_alvo.rotation = sin(_t * 21.0) * 0.012 * clampf((_na - 12.0) / 10.0, 0.25, 1.0)
