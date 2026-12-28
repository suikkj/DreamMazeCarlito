class_name SettingsApply
extends RefCounted
## Aplica as opções de jogo ao motor: som (buses), tela (modo de janela, tamanho,
## monitor, vsync, limite de fps, brilho), renderização (viewport + ambiente),
## câmera (jogador) e teclas (InputMap). Também é a FONTE ÚNICA da lista de
## opções (`option_descs()`), usada pela tela de Opções (`options_ui.gd`) e pelo
## app Configurações do KALI-OS (`os/os_app_settings.gd`).
##
## `Game.apply_settings()` chama `SettingsApply.apply(self)`; `Game.set_setting()`
## chama `after_set()` (espelha `fullscreen`, expande a predefinição de qualidade
## e marca "personalizado") e `Game.load_settings()` chama `migrate()`.
##
## QA / `--qa-offscreen`: `Game.qa_lock_window` bloqueia qualquer mudança de
## janela, monitor ou resolução (só a fase de teste força, desligando a trava ou
## usando `force=true`). `Game._notification()` ignora foco enquanto
## `Game.qa_no_capture` estiver ligado.

## 3º campo = recorte fixo em dB somado ao volume escolhido pelo jogador (vale
## também para quem já tem opções salvas). 21/12: o autor pediu para baixar o
## volume geral e, em especial, o da criatura e o da música de caçada.
const BUS_MAP := [
	["master", "Master", -2.0],
	["music", "Music", -3.0],
	["sfx", "SFX", -2.0],
	["ambience", "Ambience", -1.5],
	["creature", "Creature", -4.0],
	["ui", "UI", -6.0],
	["voice", "Voice", -8.0],
]
const RESOLUTIONS := ["1280x720", "1600x900", "1920x1080", "2560x1440"]
const HEAVY_KEYS := ["window_mode", "resolution", "monitor"]
const GFX_KEYS := ["render_scale", "render_scale_mode", "msaa_3d", "anti_aliasing", "shadow_quality", "ssao", "ssr", "glow", "volumetric_fog", "anisotropic", "mesh_lod"]
const PRESET_NAMES := ["BAIXO", "MÉDIO", "ALTO", "CINEMATOGRÁFICO", "PERSONALIZADO"]
## Predefinições de renderização. ALTO (índice 2) é exatamente o padrão atual do
## projeto (project.godot: scaling_3d 0.62, atlas 2048, ssao/glow/névoa ligados).
const PRESETS := [
	{"render_scale": 0.5, "render_scale_mode": 0, "msaa_3d": 0, "anti_aliasing": 0, "shadow_quality": 0, "ssao": false, "ssr": false, "glow": false, "volumetric_fog": 0, "anisotropic": 0, "mesh_lod": 2.0},
	{"render_scale": 0.56, "render_scale_mode": 1, "msaa_3d": 0, "anti_aliasing": 1, "shadow_quality": 1, "ssao": true, "ssr": false, "glow": true, "volumetric_fog": 1, "anisotropic": 1, "mesh_lod": 1.5},
	{"render_scale": 0.62, "render_scale_mode": 0, "msaa_3d": 0, "anti_aliasing": 0, "shadow_quality": 1, "ssao": true, "ssr": false, "glow": true, "volumetric_fog": 2, "anisotropic": 2, "mesh_lod": 1.0},
	{"render_scale": 1.0, "render_scale_mode": 0, "msaa_3d": 2, "anti_aliasing": 0, "shadow_quality": 3, "ssao": true, "ssr": true, "glow": true, "volumetric_fog": 2, "anisotropic": 4, "mesh_lod": 0.5},
]
## Ações remapeáveis (ação do InputMap → rótulo em PT-BR). As teclas padrão NUNCA
## são fixadas aqui: vêm do InputMap montado por `Game._setup_input()`.
const KEYBINDS := [
	["move_forward", "avançar"],
	["move_back", "voltar"],
	["move_left", "esquerda"],
	["move_right", "direita"],
	["sprint", "correr"],
	["crouch", "agachar"],
	["interact", "interagir"],
	["focus", "focar (zoom)"],
	["night_vision", "visão noturna"],
	["hold_breath", "prender a respiração"],
	["mic", "microfone"],
	["rewind", "rebobinar"],
	["inventory", "acervo (inventário)"],
	["journal", "diário"],
	["map", "mapa"],
	["pause", "pausa"],
]
const RESERVED_KEYS := [KEY_ESCAPE]

static var _main: Node = null
static var _gfx_sig := ""
static var _win_sig := ""
static var _key_sig := ""
static var _defaults: Dictionary = {}


## A cena principal avisa que existe (WorldEnvironment pronto) e as opções de
## renderização/câmera são reaplicadas com o ambiente real.
static func register_main(m: Node) -> void:
	_main = m
	_gfx_sig = ""
	_win_sig = ""
	_key_sig = ""
	var g := m.get_node_or_null("/root/Game")
	if g != null:
		apply(g, false)


static func main_of(game: Node) -> Node:
	if _main != null and is_instance_valid(_main):
		return _main
	var tree := game.get_tree() if game != null else null
	if tree != null and tree.current_scene != null:
		return tree.current_scene
	return null


static func env_of(game: Node) -> Environment:
	var m := main_of(game)
	if m == null:
		return null
	var wn: Variant = m.get("env_node")
	if wn is WorldEnvironment and (wn as WorldEnvironment).environment != null:
		return (wn as WorldEnvironment).environment
	return null


# ------------------------------------------------------------------ aplicar

static func apply(game: Node, force := false) -> void:
	apply_audio(game)
	apply_ui_scale(game)
	apply_display(game)
	apply_window(game, force)
	apply_graphics(game, force)
	apply_keybinds(game, force)


## VSync (desligado/ligado/adaptativo) e limite de FPS (0 = ilimitado).
static func apply_display(game: Node) -> void:
	var s: Dictionary = game.settings
	if DisplayServer.get_name() != "headless":
		match clampi(int(s.get("vsync", 1)), 0, 2):
			0:
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			2:
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ADAPTIVE)
			_:
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	Engine.max_fps = maxi(0, int(s.get("max_fps", 0)))


## Foco da janela: "silenciar ao perder o foco" (só o bus Master; QA ignora).
static func apply_focus_mute(game: Node, focused: bool, force := false) -> void:
	if not force and (bool(game.get("qa_no_capture")) or bool(game.get("qa_lock_window"))):
		return
	var s: Dictionary = game.settings
	var mute := bool(s.get("mute_unfocused", true)) and not focused
	var idx := AudioServer.get_bus_index(&"Master")
	if idx >= 0:
		AudioServer.set_bus_mute(idx, mute)


static func bus_db_for(key: String, linear: float) -> float:
	var v := clampf(linear, 0.0, 1.0)
	for b in BUS_MAP:
		if str(b[0]) == key:
			if v <= 0.0001:
				return -80.0 + float(b[2])
			return linear_to_db(v) + float(b[2])
	return -80.0


static func bus_index_for(key: String) -> int:
	for b in BUS_MAP:
		if str(b[0]) == key:
			return AudioServer.get_bus_index(StringName(str(b[1])))
	return -1


static func apply_audio(game: Node) -> void:
	var s: Dictionary = game.settings
	var duck := 14.0 if bool(game.get("_ducked")) else 0.0
	for b in BUS_MAP:
		var idx := AudioServer.get_bus_index(StringName(str(b[1])))
		if idx < 0:
			continue
		var v := clampf(float(s.get(str(b[0]), 1.0)), 0.0, 1.0)
		var db := bus_db_for(str(b[0]), v)
		if str(b[1]) == "Master":
			db -= duck
		AudioServer.set_bus_volume_db(idx, db)
	var m := AudioServer.get_bus_index(&"Master")
	if m >= 0 and not bool(s.get("mute_unfocused", true)):
		AudioServer.set_bus_mute(m, false)
	# saída de áudio: índice → nome do dispositivo (se o Godot expuser a lista)
	var devs := AudioServer.get_output_device_list()
	if devs.size() > 0:
		var want := str(devs[clampi(int(s.get("audio_device_index", 0)), 0, devs.size() - 1)])
		if AudioServer.output_device != want:
			AudioServer.set_output_device(want)


static func apply_ui_scale(game: Node) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var s: Dictionary = game.settings
	var sc := clampf(float(s.get("ui_scale", 1.0)), 0.75, 2.0)
	var root := game.get_tree().root
	if root != null:
		root.content_scale_factor = sc


# ------------------------------------------------------------------ tela

static func screen_size_of(scr: int) -> Vector2i:
	if DisplayServer.get_screen_count() <= 0:
		return Vector2i(1280, 720)
	return DisplayServer.screen_get_size(clampi(scr, 0, DisplayServer.get_screen_count() - 1))


static func current_screen() -> int:
	if DisplayServer.get_screen_count() <= 0:
		return 0
	var cur := DisplayServer.window_get_current_screen()
	return clampi(cur, 0, DisplayServer.get_screen_count() - 1)


static func res_px(r: String, scr := 0) -> Vector2i:
	if r == "auto":
		if DisplayServer.get_screen_count() > 0:
			return DisplayServer.screen_get_usable_rect(clampi(scr, 0, DisplayServer.get_screen_count() - 1)).size
		return Vector2i(1280, 720)
	var parts := r.split("x")
	if parts.size() == 2 and parts[0].is_valid_int() and parts[1].is_valid_int():
		return Vector2i(int(parts[0]), int(parts[1]))
	return Vector2i(1280, 720)


static func res_fits(r: String, scr: int) -> bool:
	var sz := res_px(r, scr)
	var screen := screen_size_of(scr)
	return sz.x <= screen.x and sz.y <= screen.y


static func res_label(r: String) -> String:
	if r == "auto":
		return "AJUSTAR AO MONITOR"
	return r.replace("x", "×")


## Valores disponíveis de resolução: "auto" + presets que cabem no monitor.
static func res_values(scr := -1) -> Array:
	var s := current_screen() if scr < 0 else scr
	var out: Array = ["auto"]
	for r in RESOLUTIONS:
		if res_fits(r, s):
			out.append(r)
	return out


static func res_names(scr := -1) -> Array:
	var out: Array = []
	for r in res_values(scr):
		out.append(res_label(r))
	return out


## Aplica modo de janela / resolução / monitor. Em QA (qa_lock_window) não faz
## nada; `force` pula a trava (usado só pela fase opcoes). Reaplicar os mesmos
## valores é inofensivo (assinatura) para não piscar a janela a cada ajuste.
static func apply_window(game: Node, force := false) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if bool(game.get("qa_lock_window")) and not force:
		return
	var s: Dictionary = game.settings
	var mode := clampi(int(s.get("window_mode", 0)), 0, 2)
	var res := str(s.get("resolution", "1280x720"))
	var scr_n := DisplayServer.get_screen_count()
	var mon := clampi(int(s.get("monitor", 0)), 0, maxi(0, scr_n - 1))
	var sig := "%d|%s|%d" % [mode, res, mon]
	if not force and sig == _win_sig:
		return
	_win_sig = sig
	if mode == 1:
		if scr_n > 0:
			DisplayServer.window_set_current_screen(mon)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	if mode == 2:
		# sem borda = janela do tamanho do monitor, sem moldura. A ordem importa
		# no Windows: posição ANTES do tamanho (senão o backend tira o borderless
		# ao esticar a janela; com posição+sem borda o estado vira "borderless
		# fullscreen", que o Godot reporta como WINDOW_MODE_EXCLUSIVE_FULLSCREEN).
		if scr_n > 0:
			DisplayServer.window_set_current_screen(mon)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
			DisplayServer.window_set_position(DisplayServer.screen_get_position(mon))
			DisplayServer.window_set_size(DisplayServer.screen_get_size(mon))
		return
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
	if scr_n > 0:
		DisplayServer.window_set_current_screen(mon)
		var sz := res_px(res, mon)
		if res == "auto":
			# "ajustar ao monitor": nunca maior que a área útil (barra de tarefas)
			var usable := DisplayServer.screen_get_usable_rect(mon)
			sz = usable.size
			DisplayServer.window_set_size(sz)
			DisplayServer.window_set_position(usable.position)
		else:
			DisplayServer.window_set_size(sz)
			var spos := DisplayServer.screen_get_position(mon)
			DisplayServer.window_set_position(spos + (DisplayServer.screen_get_size(mon) - sz) / 2)
	else:
		DisplayServer.window_set_size(res_px(res, 0))


# ------------------------------------------------------------------ renderização

static func match_preset(s: Dictionary) -> float:
	for i in PRESETS.size():
		var p: Dictionary = PRESETS[i]
		var ok := true
		for k in p.keys():
			var a: Variant = s.get(k, null)
			var b: Variant = p[k]
			if b is bool:
				if bool(a) != bool(b):
					ok = false
					break
			elif absf(float(a if a != null else -999.0) - float(b)) > 0.001:
				ok = false
				break
		if ok:
			return float(i)
	return -1.0


## Chamado por `Game.set_setting()` antes de gravar: espelha `fullscreen` ↔
## `window_mode`, expande `quality_preset` e marca "personalizado" (-1) quando
## um item de renderização é mudado à mão.
static func after_set(game: Node, key: String) -> void:
	var s: Dictionary = game.settings
	if key in GFX_KEYS:
		s["quality_preset"] = match_preset(s)
	elif key == "quality_preset":
		var p := int(float(s.get("quality_preset", 2)))
		if p >= 0 and p < PRESETS.size():
			for k in PRESETS[p].keys():
				s[k] = PRESETS[p][k]
	elif key == "window_mode":
		s["fullscreen"] = int(s.get("window_mode", 0)) == 1
	elif key == "fullscreen":
		s["window_mode"] = 1 if bool(s.get("fullscreen", false)) else 0


## Config antiga (só `fullscreen`, sem as chaves novas): completa o que falta.
static func migrate(s: Dictionary) -> void:
	if not s.has("window_mode"):
		s["window_mode"] = 1 if bool(s.get("fullscreen", false)) else 0
	s["fullscreen"] = int(s.get("window_mode", 0)) == 1
	if not s.has("keys") or not (s.get("keys") is Dictionary):
		s["keys"] = {}


static func apply_graphics(game: Node, force := false) -> void:
	var s: Dictionary = game.settings
	var sig := ""
	for k in GFX_KEYS:
		sig += str(s.get(k, "")) + "|"
	sig += str(s.get("brightness", 1.0))
	if not force and sig == _gfx_sig:
		return
	_gfx_sig = sig
	if DisplayServer.get_name() == "headless":
		return
	var vp: Viewport = game.get_viewport()
	if vp == null:
		return
	# escala de renderização 3D + algoritmo de reconstrução
	var sc := clampf(float(s.get("render_scale", 0.62)), 0.5, 1.0)
	vp.scaling_3d_scale = sc
	var rsm := clampi(int(s.get("render_scale_mode", 0)), 0, 2)
	if rsm == 2 and sc >= 0.999:
		rsm = 1  # FSR2 só existe com escala < 100%
	match rsm:
		1:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
		2:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2
		_:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	# MSAA 3D
	match clampi(int(s.get("msaa_3d", 0)), 0, 3):
		1:
			vp.msaa_3d = Viewport.MSAA_2X
		2:
			vp.msaa_3d = Viewport.MSAA_4X
		3:
			vp.msaa_3d = Viewport.MSAA_8X
		_:
			vp.msaa_3d = Viewport.MSAA_DISABLED
	# anti-serrilhado de tela (FXAA ou TAA)
	match clampi(int(s.get("anti_aliasing", 0)), 0, 2):
		1:
			vp.use_taa = false
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		2:
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
			vp.use_taa = true
		_:
			vp.use_taa = false
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	# sombras: atlas posicional + filtro suave (0 baixa · 1 média = padrão · 2 alta · 3 ultra)
	var sq := clampi(int(s.get("shadow_quality", 1)), 0, 3)
	var atlas: int = [1024, 2048, 2048, 4096][sq]
	vp.positional_shadow_atlas_size = atlas
	match sq:
		0:
			RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_HARD)
			RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_HARD)
		1:
			RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)
			RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)
		2:
			RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
			RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
		3:
			RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
			RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	# anisotropia e LOD
	match clampi(int(s.get("anisotropic", 2)), 0, 4):
		0:
			vp.anisotropic_filtering_level = Viewport.ANISOTROPY_DISABLED
		1:
			vp.anisotropic_filtering_level = Viewport.ANISOTROPY_2X
		3:
			vp.anisotropic_filtering_level = Viewport.ANISOTROPY_8X
		4:
			vp.anisotropic_filtering_level = Viewport.ANISOTROPY_16X
		_:
			vp.anisotropic_filtering_level = Viewport.ANISOTROPY_4X
	vp.mesh_lod_threshold = clampf(float(s.get("mesh_lod", 1.0)), 0.25, 4.0)
	# ambiente: SSAO, SSR, glow, névoa volumétrica, brilho
	var env := env_of(game)
	if env == null:
		return
	env.ssao_enabled = bool(s.get("ssao", true))
	env.ssr_enabled = bool(s.get("ssr", false))
	env.glow_enabled = bool(s.get("glow", true))
	env.adjustment_brightness = clampf(float(s.get("brightness", 1.0)), 0.7, 1.4)
	var vf := clampi(int(s.get("volumetric_fog", 2)), 0, 2)
	env.volumetric_fog_enabled = vf > 0
	if vf == 1:
		env.volumetric_fog_length = 40.0
		env.volumetric_fog_detail_spread = 3.0
	else:
		env.volumetric_fog_length = 64.0
		env.volumetric_fog_detail_spread = 2.0


# ------------------------------------------------------------------ teclas

static func _capture_defaults() -> void:
	if not _defaults.is_empty():
		return
	for kb in KEYBINDS:
		var a := str(kb[0])
		if not InputMap.has_action(a):
			continue
		var arr: Array = []
		for ev in InputMap.action_get_events(a):
			if ev is InputEventKey and int((ev as InputEventKey).physical_keycode) > 0:
				arr.append(int((ev as InputEventKey).physical_keycode))
		_defaults[a] = arr


## Reconstroi os eventos das ações remapeáveis a partir das teclas padrão do
## InputMap + `Game.settings["keys"]` (ação → keycode físico). Só roda quando as
## substituições mudam (assinatura).
static func apply_keybinds(game: Node, force := false) -> void:
	if not InputMap.has_action("interact"):
		return
	_capture_defaults()
	var s: Dictionary = game.settings
	var over: Dictionary = s.get("keys", {}) if s.get("keys", {}) is Dictionary else {}
	var sig := str(over)
	if not force and sig == _key_sig:
		return
	_key_sig = sig
	for kb in KEYBINDS:
		var a := str(kb[0])
		if not InputMap.has_action(a):
			continue
		InputMap.action_erase_events(a)
		if over.has(a):
			var ev := InputEventKey.new()
			ev.physical_keycode = int(over[a]) as Key
			InputMap.action_add_event(a, ev)
		else:
			for kc in _defaults.get(a, []):
				var ev2 := InputEventKey.new()
				ev2.physical_keycode = int(kc) as Key
				InputMap.action_add_event(a, ev2)


## Rótulo da(s) tecla(s) atual(is) da ação, lido do InputMap em tempo de execução.
static func key_label(action: String) -> String:
	if not InputMap.has_action(action):
		return "—"
	var parts: Array = []
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			var kc := int((ev as InputEventKey).physical_keycode)
			if kc <= 0:
				kc = int((ev as InputEventKey).keycode)
			if kc > 0:
				parts.append(OS.get_keycode_string(kc))
	if parts.is_empty():
		return "—"
	return " / ".join(parts)


static func key_raw(action: String) -> int:
	if not InputMap.has_action(action):
		return 0
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			var kc := int((ev as InputEventKey).physical_keycode)
			if kc <= 0:
				kc = int((ev as InputEventKey).keycode)
			return kc
	return 0


## Rótulo da ação que já usa esta tecla ("" se livre). "sem conflito duplicado".
static func key_conflict(action: String, keycode: int) -> String:
	for kb in KEYBINDS:
		var a := str(kb[0])
		if a == action or not InputMap.has_action(a):
			continue
		for ev in InputMap.action_get_events(a):
			if ev is InputEventKey:
				var kc := int((ev as InputEventKey).physical_keycode)
				if kc <= 0:
					kc = int((ev as InputEventKey).keycode)
				if kc == keycode:
					return str(kb[1])
	return ""


# ------------------------------------------------------------------ lista de opções

## Lista única de opções (mesma ordem e mesmos textos na pausa/título e no
## desktop KALI-OS). Tipos: section, bar, range, choice, choice_str, toggle,
## keybind, action. `heavy: true` = só vale depois de "aplicar alterações de tela".
static func option_descs() -> Array[Dictionary]:
	var d: Array[Dictionary] = []
	# ---------------------------------------------------------------- TELA
	d.append({"kind": "section", "key": "", "label": "tela"})
	d.append({"key": "window_mode", "kind": "choice", "label": "modo de janela", "choices": [0.0, 1.0, 2.0], "names": ["JANELA", "TELA CHEIA", "SEM BORDA"], "heavy": true,
		"help": "janela: tamanho livre. tela cheia: ocupa o monitor. sem borda: tela cheia em janela, troca rápida com alt+tab."})
	d.append({"key": "resolution", "kind": "choice_str", "label": "tamanho da janela", "values": res_values(), "names": res_names(), "heavy": true,
		"help": "tamanho da janela no modo janela. 'ajustar ao monitor' ocupa a área útil da tela. só aparecem os tamanhos que cabem no monitor."})
	if DisplayServer.get_screen_count() > 1:
		var mc: Array = []
		var mn: Array = []
		for i in DisplayServer.get_screen_count():
			mc.append(float(i))
			mn.append("MONITOR %d" % (i + 1))
		d.append({"key": "monitor", "kind": "choice", "label": "monitor", "choices": mc, "names": mn, "heavy": true,
			"help": "monitor em que o jogo abre (tela cheia, sem borda ou janela centralizada)."})
	d.append({"key": "act:apply_video", "kind": "action", "id": "apply_video", "label": "aplicar alterações de tela",
		"help": "confirma modo de janela, monitor e tamanho. você tem 10 s para escolher 'manter'; senão a tela volta como estava."})
	d.append({"key": "vsync", "kind": "choice", "label": "sincronização vertical (vsync)", "choices": [0.0, 1.0, 2.0], "names": ["DESLIGADO", "LIGADO", "ADAPTATIVO"],
		"help": "sem vsync a imagem pode rasgar; ligado espera o monitor e gasta um pouco mais de placa; adaptativo só espera quando o quadro chega a tempo."})
	d.append({"key": "max_fps", "kind": "choice", "label": "limite de fps", "choices": [30.0, 60.0, 120.0, 144.0, 0.0], "names": ["30", "60", "120", "144", "ILIMITADO"],
		"help": "teto de quadros por segundo. valores baixos esquentam menos a placa; 'ilimitado' deixa o vsync no comando."})
	d.append({"key": "brightness", "kind": "range", "label": "brilho da imagem", "min": 0.75, "max": 1.35, "step": 0.05, "fmt": "pct",
		"help": "brilho da cena 3d (exposição). não altera o HUD nem os menus; 100% é o brilho original."})
	# ---------------------------------------------------------------- RENDERIZAÇÃO
	d.append({"kind": "section", "key": "", "label": "renderização"})
	d.append({"key": "quality_preset", "kind": "choice", "label": "qualidade gráfica", "choices": [0.0, 1.0, 2.0, 3.0, -1.0], "names": PRESET_NAMES,
		"help": "define todas as opções de renderização de uma vez. 'personalizado' aparece sozinho quando você muda um item individual."})
	d.append({"key": "render_scale", "kind": "range", "label": "escala de renderização 3d", "min": 0.5, "max": 1.0, "step": 0.05, "fmt": "pct",
		"help": "resolução interna do 3d antes de esticar para a tela. 50–60% rende muito mais; acima de 75% o custo sobe rápido."})
	d.append({"key": "render_scale_mode", "kind": "choice", "label": "algoritmo de escala", "choices": [0.0, 1.0, 2.0], "names": ["BILINEAR", "FSR 1", "FSR 2"],
		"help": "bilinear: leve e sem reconstrução. fsr 1: reconstrói com nitidez (custo baixo). fsr 2: melhor imagem em movimento (custo médio, só com escala abaixo de 100%)."})
	d.append({"key": "msaa_3d", "kind": "choice", "label": "msaa 3d (bordas)", "choices": [0.0, 1.0, 2.0, 3.0], "names": ["DESLIGADO", "2×", "4×", "8×"],
		"help": "suaviza bordas na origem. 4× e 8× custam bastante em cenas com muitas luzes; combine com escala menor se precisar."})
	d.append({"key": "anti_aliasing", "kind": "choice", "label": "anti-serrilhado", "choices": [0.0, 1.0, 2.0], "names": ["DESLIGADO", "FXAA", "TAA"],
		"help": "fxaa: suaviza barato, pode borrar um pouco. taa: limpa o serrilhado em movimento (custo baixo, pode deixar rastro)."})
	d.append({"key": "shadow_quality", "kind": "choice", "label": "qualidade das sombras", "choices": [0.0, 1.0, 2.0, 3.0], "names": ["BAIXA", "MÉDIA", "ALTA", "ULTRA"],
		"help": "tamanho do atlas e suavidade das sombras. ultra usa 4096 e mais memória de vídeo; custo sobe com o número de luzes."})
	d.append({"key": "ssao", "kind": "toggle", "label": "oclusão de ambiente (ssao)", "help": "sombras de contato em cantos e quinas. custo médio de placa."})
	d.append({"key": "ssr", "kind": "toggle", "label": "reflexos (ssr)", "help": "reflexos em piso e metal. custo alto; desligado deixa o piso fosco."})
	d.append({"key": "glow", "kind": "toggle", "label": "brilho (glow)", "help": "halo nas luzes fortes (lanterna, lâmpadas). custo baixo."})
	d.append({"key": "volumetric_fog", "kind": "choice", "label": "névoa volumétrica", "choices": [0.0, 1.0, 2.0], "names": ["DESLIGADA", "BAIXA", "ALTA"],
		"help": "névoa que recebe luz (feixes da lanterna). custo médio na baixa e alto na alta; desligada deixa a cena mais chapada."})
	d.append({"key": "anisotropic", "kind": "choice", "label": "filtro anisotrópico", "choices": [0.0, 1.0, 2.0, 3.0, 4.0], "names": ["DESLIGADO", "2×", "4×", "8×", "16×"],
		"help": "nitidez de texturas vistas em ângulo (chão, paredes). 4× é o padrão; 8×/16× custam um pouco de placa."})
	d.append({"key": "mesh_lod", "kind": "range", "label": "detalhe de lod", "min": 0.5, "max": 2.0, "step": 0.25, "fmt": "lod",
		"help": "quando o jogo troca um modelo pela versão simplificada. menor = mais detalhe e mais custo; 2.0 = mais leve."})
	# ---------------------------------------------------------------- SOM
	d.append({"kind": "section", "key": "", "label": "som"})
	d.append({"key": "master", "kind": "bar", "label": "volume geral", "help": "volume de tudo o que o jogo toca."})
	d.append({"key": "music", "kind": "bar", "label": "música", "help": "trilha sonora (faixas por sala)."})
	d.append({"key": "sfx", "kind": "bar", "label": "efeitos sonoros (sfx)", "help": "passos, portas, objetos e sustos."})
	d.append({"key": "ambience", "kind": "bar", "label": "ambiência", "help": "zumbido, vento e cama sonora de cada sala."})
	d.append({"key": "creature", "kind": "bar", "label": "criatura", "help": "passos, respiração e voz da criatura."})
	d.append({"key": "ui", "kind": "bar", "label": "interface (ui)", "help": "botões, menus, terminal e sons do KALI-OS."})
	d.append({"key": "voice", "kind": "bar", "label": "voz", "help": "vozes gravadas (abertura e chamados)."})
	d.append({"key": "mute_unfocused", "kind": "toggle", "label": "silenciar ao perder o foco", "help": "zera o som quando outra janela recebe o foco e volta ao retomar."})
	if AudioServer.get_output_device_list().size() > 1:
		var dc: Array = []
		var dn: Array = []
		var devs := AudioServer.get_output_device_list()
		for i in devs.size():
			dc.append(float(i))
			dn.append(str(devs[i]).to_upper())
		d.append({"key": "audio_device_index", "kind": "choice", "label": "saída de áudio", "choices": dc, "names": dn,
			"help": "dispositivo de som por onde o jogo toca. 'default' segue o padrão do sistema."})
	# ---------------------------------------------------------------- CONTROLES
	d.append({"kind": "section", "key": "", "label": "controles e câmera"})
	d.append({"key": "sensitivity", "kind": "range", "label": "sensibilidade do mouse", "min": 0.2, "max": 2.5, "step": 0.1,
		"help": "velocidade de giro da câmera com o mouse."})
	d.append({"key": "invert_y", "kind": "toggle", "label": "inverter eixo y", "help": "inverte o eixo vertical do mouse (câmera sobe quando o mouse desce)."})
	d.append({"key": "fov", "kind": "range", "label": "campo de visão (fov)", "min": 70.0, "max": 100.0, "step": 1.0, "fmt": "deg",
		"help": "abertura da câmera. 74° é o padrão; acima de 90° mostra mais e pesa um pouco o 3d."})
	d.append({"key": "head_bob", "kind": "range", "label": "balanço da câmera", "min": 0.0, "max": 1.5, "step": 0.1,
		"help": "quanto a câmera sobe e desce ao andar. 0 desliga; alto pode dar enjoo."})
	d.append({"key": "hand_shake", "kind": "range", "label": "tremor de mão da câmera", "min": 0.0, "max": 2.0, "step": 0.1,
		"help": "tremor de filmadora na mão. 0 desliga; alto dá o clima de fita gravada em pânico."})
	# ---------------------------------------------------------------- TECLAS
	d.append({"kind": "section", "key": "", "label": "teclas"})
	for kb in KEYBINDS:
		d.append({"key": "bind:" + str(kb[0]), "kind": "keybind", "action": str(kb[0]), "label": str(kb[1]),
			"help": "enter: pressione a tecla nova (esc cancela). tecla já usada por outra ação é recusada."})
	d.append({"key": "act:reset_keys", "kind": "action", "id": "reset_keys", "label": "restaurar teclas padrão",
		"help": "volta todas as teclas para o padrão do jogo."})
	# ---------------------------------------------------------------- ACESSIBILIDADE
	d.append({"kind": "section", "key": "", "label": "acessibilidade"})
	d.append({"key": "legendas", "kind": "toggle", "label": "legendas", "help": "mostra as anotações e falas na tela."})
	d.append({"key": "subtitle_size", "kind": "range", "label": "tamanho da legenda", "min": 0.8, "max": 1.6, "step": 0.1, "fmt": "pct",
		"help": "tamanho do texto das legendas (100% é o padrão)."})
	d.append({"key": "reduce_motion", "kind": "toggle", "label": "reduzir movimento", "help": "desliga balanço, tremor e pulos de câmera; o campo de visão fica fixo."})
	d.append({"key": "fotossensibilidade", "kind": "toggle", "label": "fotossensibilidade", "help": "nada pisca mais de três vezes por segundo: flash fraco, luz que falha fica acesa, chiado raro. ser pego só apaga a imagem."})
	d.append({"key": "reduzir_vhs", "kind": "toggle", "label": "reduzir vhs", "help": "menos ruído animado e movimento de fita."})
	d.append({"key": "osd_legivel", "kind": "toggle", "label": "osd legível", "help": "grão, chiado e distorção bem menores; leitura mais fácil."})
	d.append({"key": "vhs_intensity", "kind": "bar", "label": "intensidade do vhs", "help": "força do grão, das scanlines e do chiado de fita."})
	d.append({"key": "osd_scale", "kind": "choice", "label": "escala de osd", "choices": [1.0, 1.25, 1.5], "names": ["100%", "125%", "150%"],
		"help": "tamanho das margens e do texto do HUD e dos menus."})
	d.append({"key": "objetivo_hud", "kind": "choice", "label": "objetivo na tela", "choices": [0.0, 1.0, 2.0], "names": ["SEMPRE", "AO MUDAR", "NUNCA"],
		"help": "quando o objetivo aparece no canto do HUD."})
	d.append({"key": "moldura_43", "kind": "toggle", "label": "moldura 4:3 original", "help": "barras pretas laterais para a proporção 4:3 de fita."})
	# ---------------------------------------------------------------- SISTEMA
	d.append({"kind": "section", "key": "", "label": "sistema"})
	d.append({"key": "discord_presence", "kind": "toggle", "label": "presença no discord", "help": "mostra a sala atual no seu perfil do discord."})
	d.append({"key": "act:reset", "kind": "action", "id": "reset", "label": "restaurar padrões",
		"help": "volta todas as opções para o padrão de fábrica (pede confirmação)."})
	return d


## Rótulo com inicial maiúscula (estilo das linhas do app Configurações).
static func cap_label(t: String) -> String:
	if t.is_empty():
		return t
	return t.substr(0, 1).to_upper() + t.substr(1)


## Lista enxuta do app Configurações do KALI-OS (mesma fonte das Opções):
## seções + controles (bar/range/toggle/choice/choice_str). Teclas e ações
## (aplicar/restaurar) ficam só nas Opções, onde há captura de tecla e
## confirmação; aqui os itens de tela valem na hora.
static func desktop_rows() -> Array:
	var out: Array = []
	var sec := ""
	for d in option_descs():
		var kind := str(d["kind"])
		if kind == "section":
			sec = str(d["label"]).to_upper()
			continue
		if kind == "keybind" or kind == "action":
			continue
		# seção só entra quando tem pelo menos um controle (a seção "teclas" fica
		# de fora: remapeamento e ações só existem na tela de Opções)
		if sec != "":
			out.append({"sec": sec})
			sec = ""
		var r := d.duplicate()
		r["label"] = cap_label(str(d["label"]))
		out.append(r)
	return out
