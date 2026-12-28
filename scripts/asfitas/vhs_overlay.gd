class_name AsFitasVHSOverlay
extends CanvasLayer
## U1 (18/12/2026) — camada de vídeo VHS found-footage v3
## (doc DIRECAO-ARTE-UI-FOUND-FOOTAGE §3.3).
##
## Um único ColorRect full-screen com `shaders/vhs_screen.gdshader` (lê
## `hint_screen_texture`; sem BackBufferCopy por elemento), em layer 60 —
## ABAIXO do HUD (layer 70) — e PROCESS_MODE_ALWAYS. O jogo liga/desliga
## `overlay.rect.visible` conforme o modo (gameplay/desktop = ligado; menus
## VCR de tela chapada = desligado).
##
## Efeitos de tensão são disparados por `pulse(kind)`:
##   "tracking" — faixa de tracking atravessa a tela (~0,55 s);
##   "roll"     — roll vertical de 2–4 quadros (0,10 s; 0,066 s se fotossensibilidade);
##   "burst"    — dropout branco (0,12 s; 0,066 s se fotossensibilidade).
## Nunca há estática 24/7 nem escurecimento da cena.

const SHADER_PATH := "res://shaders/vhs_screen.gdshader"
const PHOTO_MAX_TIME := 0.066  # ≤ 2 quadros a 30 fps

## Tela que hospeda o overlay pode pedir outra layer (ex.: o menu principal usa
## 85 para o VHS cobrir a própria UI; no jogo o padrão é 60, abaixo do HUD 70).
var layer_override := -1

var rect: ColorRect
var mat: ShaderMaterial

var _t := 0.0
var _legivel := false
var _reduzir := false
var _foto := false
var _estalo := -9.0      # hora do último roll/burst
var _intensity := 1.0

var _pulses: Array = []  # [{kind, t, dur, ...}]


func _ready() -> void:
	layer = layer_override if layer_override >= 0 else 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	rect = ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.color = Color(1, 1, 1, 1)
	mat = ShaderMaterial.new()
	if ResourceLoader.exists(SHADER_PATH):
		mat.shader = load(SHADER_PATH)
	rect.material = mat
	add_child(rect)
	apply_settings(Game.settings)
	if not Game.settings_changed.is_connected(_on_settings_changed):
		Game.settings_changed.connect(_on_settings_changed)


func _on_settings_changed() -> void:
	apply_settings(Game.settings)


## Lê o dicionário de opções (Game.settings) e aplica os multiplicadores do doc:
## osd_legivel → grão/chroma/tracking ×0,25 e jitter 0; reduzir_vhs → sem ruído
## animado; fotossensibilidade → roll/burst limitados a 2 quadros.
func apply_settings(s: Dictionary) -> void:
	_legivel = bool(s.get("osd_legivel", false))
	_reduzir = bool(s.get("reduzir_vhs", false))
	_foto = bool(s.get("fotossensibilidade", s.get("photosensitivity", false)))
	_intensity = clampf(float(s.get("vhs_intensity", 1.0)), 0.0, 1.5)
	if mat == null:
		return
	var mult := 0.25 if _legivel else 1.0
	mat.set_shader_parameter("grain", 0.06 * _intensity * mult)
	mat.set_shader_parameter("scanlines", 0.12 * minf(_intensity, 1.25))
	mat.set_shader_parameter("chroma_px", 1.5 * mult * minf(_intensity, 1.0))
	mat.set_shader_parameter("vignette", 0.20)
	mat.set_shader_parameter("head_switch_h", 18.0)
	mat.set_shader_parameter("wobble_px", 0.0 if (_legivel or _reduzir) else 0.8 * minf(_intensity, 1.0))
	mat.set_shader_parameter("sujeira", minf(_intensity, 1.0))
	mat.set_shader_parameter("motion", 0.0 if _reduzir else 1.0)
	mat.set_shader_parameter("tracking_strength", mult)


## Liga/desliga o visor noturno (mesmo parâmetro `nv` de antes).
func set_nv(v: float) -> void:
	if mat != null:
		mat.set_shader_parameter("nv", clampf(v, 0.0, 1.0))


## Dispara um efeito de tensão curto. kinds: "tracking", "roll", "burst".
## Sem repetição: cada chamada agenda uma ocorrência (a mais recente do tipo vence).
func pulse(kind := "tracking") -> void:
	if _foto and kind in ["roll", "burst"]:          # fotossensibilidade: no máximo um estalo por segundo
		if _t - _estalo < 1.1:
			return
		_estalo = _t
	var dur := 0.55
	var extra := {}
	match kind:
		"roll":
			dur = 0.066 if _foto else 0.10
			extra = {"dir": 1.0 if randf() > 0.5 else -1.0}
		"burst":
			dur = 0.066 if _foto else 0.12
		"tracking":
			dur = 0.30 if _foto else 0.55
		_:
			dur = 0.30 if _foto else 0.55
	_pulses = _pulses.filter(func(p): return p["kind"] != kind)
	extra["kind"] = kind
	extra["t"] = 0.0
	extra["dur"] = dur
	_pulses.append(extra)


func has_pulse(kind: String) -> bool:
	for p in _pulses:
		if p["kind"] == kind:
			return true
	return false


func _process(delta: float) -> void:
	if mat == null:
		return
	_t += delta
	# 1 Hz global p/ qualquer piscada compartilhada (não usar Timer aqui).
	var tracking_y := -1.0
	var roll_px := 0.0
	var burst := 0.0
	var alive: Array = []
	for p in _pulses:
		p["t"] += delta
		var k: float = p["t"] / maxf(float(p["dur"]), 0.001)
		if k >= 1.0:
			continue
		alive.append(p)
		match p["kind"]:
			"tracking":
				# varre de cima p/ baixo; suaviza entrada/saída
				tracking_y = k
				var edge: float = minf(smoothstep(0.0, 0.15, k), 1.0 - smoothstep(0.85, 1.0, k))
				mat.set_shader_parameter("tracking_strength", edge)
			"roll":
				roll_px = p["dir"] * (1.0 - k) * 140.0
			"burst":
				burst = maxf(burst, 1.0 - absf(k * 2.0 - 1.0))
	_pulses = alive
	mat.set_shader_parameter("tracking_y", tracking_y)
	mat.set_shader_parameter("roll_px", roll_px)
	mat.set_shader_parameter("burst", burst)
	if tracking_y < 0.0 and _pulses.is_empty():
		# volta a força do tracking ao multiplicador de osd_legivel
		mat.set_shader_parameter("tracking_strength", 0.25 if _legivel else 1.0)
