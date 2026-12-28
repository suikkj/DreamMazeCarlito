extends Node
## DreamMaze
## Capítulo 1, Fita 01: Carlito Pascoal.
##
## O jogo começa no laptop do Kali. A fita 01 é uma cena linear de salas
## pequenas: corredor, labirinto, escritório, achados, capela, arquivo,
## enfermaria, máquinas, "Quarto?" e crisálida. Esta classe troca as salas e
## guarda apenas o estado de apresentação; flags/itens ficam no autoload Game.

const WORLD := preload("res://scripts/asfitas/world_builder.gd")
const PLAYER := preload("res://scripts/player.gd")
const HUD_SCENE := preload("res://scripts/hud.gd")
const INTRO_SCENE := preload("res://scripts/chapter_intro.gd")
const TITLE_SCENE := preload("res://scenes/ui/title.tscn")
const BOOT_SCRIPT := preload("res://scripts/asfitas/boot_sequence.gd")
const THREAT_SCRIPT := preload("res://scripts/asfitas/threat_director.gd")
const ELE_SCRIPT := preload("res://scripts/asfitas/ele_presence.gd")
const HIDE_SCRIPT := preload("res://scripts/asfitas/hide_spot.gd")
const MIC_SCRIPT := preload("res://scripts/asfitas/mic_monitor.gd")
const STORY_SCRIPT := preload("res://scripts/asfitas/story_events.gd")
const DISCORD_SCRIPT := preload("res://scripts/asfitas/discord_presence.gd")
const INVENTORY_SCRIPT := preload("res://scripts/asfitas/inventory_ui.gd")
const JOURNAL_SCRIPT := preload("res://scripts/asfitas/journal_ui.gd")
const TAPE_PLAYER_SCRIPT := preload("res://scripts/asfitas/tape_player_ui.gd")
const PHOTO_REVEAL_SCRIPT := preload("res://scripts/asfitas/photo_reveal_ui.gd")
const WALL_CUTSCENE_SCRIPT := preload("res://scripts/asfitas/wall_cutscene_ui.gd")
const TABLET_SCRIPT := preload("res://scripts/asfitas/tablet_ui.gd")
const FLOOR_PANEL_SCRIPT := preload("res://scripts/asfitas/floor_panel.gd")
const REWIND_SCRIPT := preload("res://scripts/asfitas/rewind_buffer.gd")
const QA_AUTOPLAY := preload("res://scripts/qa_autoplay.gd")
const QA_PLAYTEST := preload("res://scripts/qa_playtest.gd")
const MISSIONS := preload("res://scripts/missions.gd")
const TUTORIAL_SCRIPT := preload("res://scripts/asfitas/tutorial_hud.gd")
const TUTORIAL_KEYS := preload("res://scripts/asfitas/tutorial_keys.gd")
const TUTORIAL_POSTER := preload("res://scripts/asfitas/tutorial_poster.gd")

var world: AsFitasWorld
var player: PlayerCharacter
var hud: Hud
## Tutorial das teclas no HUD (corredor inicial; tutorial_hud.gd).
var tutorial: CanvasLayer = null
var desktop: AsFitasDesktop
var intro: ChapterIntro
var note: NoteReader
var zoom: AsFitasZoom
var lock: AsFitasLock
var pause: AsFitasPause
var map: AsFitasMap
var inventory: AsFitasInventory
var journal: Variant = null
var tape_player: Variant = null
var photo_cutscene: Variant = null
var wall_cutscene: Variant = null
var tablet: AsFitasTablet
var floor_panel: AsFitasFloorPanel
var choice: AsFitasChoice
var fade: ColorRect
var vhs: ColorRect
var vhs_mat: ShaderMaterial
var vhs_overlay: AsFitasVHSOverlay
var _frame43_layer: CanvasLayer
var _frame43_l: ColorRect
var _frame43_r: ColorRect
var env_node: WorldEnvironment
var _ambient_base := 1.0
var _nv_env_applied := false
const BASE_EXPOSURE := 1.08
var backdrop: MenuBackdrop
var title: AsFitasTitle
var boot: AsFitasBoot
var threat: ThreatDirector
var ele: ElePresence
var hide_spot: HideSpot
var mic: MicMonitor
var story: StoryEvents
var discord: DiscordPresence
var _discord_clock := 0.0
var _discord_key := ""
var rewind: RewindBuffer
var _rewind_layer: CanvasLayer
var _rewind_view: TextureRect
var _rewind_active := false
var _rewind_index := 0
var _rewind_clock := 0.0
var _rewind_cooldown := 0.0

var mode := "frame"
var current_location := ""
var visited: Array[String] = []
var lock_context := ""
var _modal := false
var _c2_hide_timer := 0.0
var _death_choice_open := false
var ending_cutscene: AsFitasEndingCutscene
var _ending_cutscene_on := false
var _cine_tw: Tween
var _nursery_event_running := false
var _ev_music: AudioStreamPlayer
var _ev_cry: AudioStreamPlayer
var _ev_saved_lights: Array = []
var _ev_saved_amb_color := Color(0.50, 0.54, 0.46)
var _ev_saved_amb_energy := 1.0
var _elevator_attempts := 0
var _esc_down := false
var _esc_block_until := 0
var _traveling := false
var _pad_active := false
var _elevator_calling := false
var _pad_fov := 74.0
## --- viagem do elevador (b03_sequencia): tempos da sequência e música própria ---
const RIDE_DESCENT_SECONDS := 5.0
const RIDE_ARRIVAL_MUSIC_SECONDS := 5.0
const RIDE_FADE_OUT_SECONDS := 0.5
const RIDE_BLACK_HOLD_SECONDS := 0.25
const RIDE_FADE_IN_SECONDS := 0.75
const RIDE_DOORS_OPEN_SECONDS := 0.95
const RIDE_MUSIC_DB := -5.8       # no canal Music, que no padrão já desce 8,2 dB (soa como os -14 de antes)
var _lift_music: AudioStreamPlayer
var _ride_music_tween: Tween
var _ride_fx_tween: Tween
var _ride_phase := ""
var _ride_floor_from := 0
var _ride_floor_to := 0
var _ride_ev_yaw_from := 0.0
var _ride_floor_steps_cache: Array[int] = []
var _ride_light_spot: SpotLight3D
var _ride_light_fill: OmniLight3D
var _ride_light_spot_base := 1.0
var _ride_light_fill_base := 1.0
var _ride_floor_label: Label3D
var _ride_label_base_text := ""
## QA (fase viagem_elevador): tempos/eventos medidos na última viagem.
var ride_log: Dictionary = {}
var _cine_camera: Camera3D
var _candle_input: Array[String] = []
var _machine_order: Array[String] = []
var machine_valves: Dictionary = {}
var machine_sockets: Array = []
var machine_steam_bursts := 0
var machine_gen_light: OmniLight3D
var freight_doors: Array = []
var freight_door_open := false
var _occlusion_clock: float = 0.0
var memory_sockets: Array = []
var chapel_candle_flames: Dictionary = {}
var chapel_candle_lights: Dictionary = {}
var _music_state := ""
var _has_started := false
var _devlight := false
var _topdown := false
var debug_noprops := false
var debug_audit := false
var debug_noai := false
var _maze_test := false
var _debug_ui_mode := ""
var _inventory_test := false
var _tablet_test := false
var _floor_test := false
var _floor_open_test := false
var _box_test := false
var _travel_test := false
var _eo_test := false
var _elevator_test := false
var _save_check_clock := 0.0
var _elevator_vanish_armed := false
var _elevator_vanish_entry_ok := false
var _elevator_sync_clock := 0.0
var _pause_test := false
var _pad_test := false
var _map_test := false
var _camera_test := false
var _doors_test := false
var _doors_rot_test := false
var _call_test := false
var _map_open_test := false
var _debug_look := ""
var _debug_nv := false
var _debug_open_lift := false
var _smoke := false
var _flow := false
var _chain := false
var _noise_test := false
var _mission_test := false
var _qa_autoplay := false
var _qa_playtest := false
var _qa_offscreen := false
var _qa_phase := "story"
var _qa_started := false
var _qa_out := ""
var _threat_music_clock := 0.0
var _threat_calm_time := 0.0
var _shot_path := ""
var _shot_delay := 1.25
var _entry_from := ""
var _maze_respawn_from := ""


## QA em segundo plano: a janela vai para FORA da tela, sem foco e sem bordas,
## e o jogo nunca captura/esconde o mouse (Game.qa_no_capture → VISIBLE). Os
## testes rodam e tiram prints normalmente pelo viewport sem atrapalhar o PC.
func _apply_offscreen_qa() -> void:
	Game.qa_no_capture = true
	# QA nunca mexe em janela/monitor/resolução (SettingsApply.apply_window)
	Game.qa_lock_window = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var scr := DisplayServer.window_get_current_screen()
	var sz := DisplayServer.screen_get_size(scr)
	DisplayServer.window_set_position(Vector2i(sz.x + 3200, sz.y + 2000))
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)


static var _qa_cena_usada := false


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--qa-cena=") and not _qa_cena_usada:          # o executável recusa cena pela linha de comando: é por aqui que os testes da Fita 02 entram na build. Só na primeira vez: há teste que volta para esta cena
			_qa_cena_usada = true
			process_mode = Node.PROCESS_MODE_DISABLED
			get_tree().change_scene_to_file.call_deferred(a.trim_prefix("--qa-cena="))
			return
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_environment()
	_build_vhs()
	_build_frame43()
	_build_fade()
	hud = HUD_SCENE.new()
	add_child(hud)
	hud.visible = false
	hud.set_tape("FITA 01")
	hud.set_date("17/12/5912  03:13")
	hud.set_archive("FITA 01  ·  ARQUIVO  ·  " + Game.key_label("map", "M") + " MAPA")
	tutorial = TUTORIAL_SCRIPT.new()
	add_child(tutorial)
	tutorial.setup(self)
	if not Game.settings_changed.is_connected(_tutorial_refresh_poster):
		Game.settings_changed.connect(_tutorial_refresh_poster)
	note = NoteReader.new()
	add_child(note)
	zoom = AsFitasZoom.new()
	add_child(zoom)
	lock = AsFitasLock.new()
	add_child(lock)
	lock.accepted.connect(_on_lock_accepted)
	lock.rejected.connect(_on_lock_rejected)
	lock.cancelled.connect(_on_lock_cancelled)
	lock.lockout_started.connect(func() -> void: notify("A fechadura travou. Algo se aproxima do corredor."))
	pause = AsFitasPause.new()
	add_child(pause)
	pause.resumed.connect(_on_pause_resumed)
	pause.quit_to_desktop.connect(_to_desktop)
	pause.rewind_requested.connect(_on_pause_rewind)
	map = AsFitasMap.new()
	add_child(map)
	map.closed.connect(_on_map_closed)
	inventory = INVENTORY_SCRIPT.new()
	add_child(inventory)
	inventory.closed.connect(_on_map_closed)
	journal = JOURNAL_SCRIPT.new()
	add_child(journal)
	journal.closed.connect(_on_map_closed)
	tape_player = TAPE_PLAYER_SCRIPT.new()
	add_child(tape_player)
	tape_player.closed.connect(_on_map_closed)
	photo_cutscene = PHOTO_REVEAL_SCRIPT.new()
	add_child(photo_cutscene)
	photo_cutscene.finished.connect(_on_photo_cutscene_finished)
	wall_cutscene = WALL_CUTSCENE_SCRIPT.new()
	add_child(wall_cutscene)
	if inventory.has_signal("item_used"):
		inventory.connect("item_used", _on_inventory_item_used)
	tablet = TABLET_SCRIPT.new()
	add_child(tablet)
	tablet.closed.connect(_on_map_closed)
	tablet.stored.connect(_on_tablet_stored)
	floor_panel = FLOOR_PANEL_SCRIPT.new()
	add_child(floor_panel)
	floor_panel.closed.connect(_on_map_closed)
	floor_panel.closed.connect(_on_pad_closed)
	floor_panel.floor_selected.connect(_on_floor_selected)
	choice = AsFitasChoice.new()
	add_child(choice)
	intro = INTRO_SCENE.new()
	add_child(intro)
	intro.visible = false
	intro.finished.connect(_start_corridor)
	desktop = AsFitasDesktop.new()
	add_child(desktop)
	desktop.tape_selected.connect(_on_tape_selected)
	desktop.quit_requested.connect(func() -> void: get_tree().quit())
	desktop.close_requested.connect(_on_desktop_close)
	if desktop.has_signal("run_rewound"):
		desktop.connect("run_rewound", _on_run_rewound)
	backdrop = MenuBackdrop.new()
	add_child(backdrop)
	backdrop.visible = false
	title = TITLE_SCENE.instantiate()
	add_child(title)
	title.visible = false
	title.new_game_requested.connect(_on_title_new_game)
	title.continue_requested.connect(_on_title_continue)
	boot = BOOT_SCRIPT.new()
	add_child(boot)
	boot.visible = false
	boot.finished.connect(_on_boot_finished)
	threat = THREAT_SCRIPT.new()
	threat.name = "ThreatDirector"
	add_child(threat)
	mic = MIC_SCRIPT.new()
	mic.name = "MicMonitor"
	add_child(mic)
	mic.state_changed.connect(_on_mic_state)
	story = STORY_SCRIPT.new()
	story.name = "StoryEvents"
	add_child(story)
	story.event_fired.connect(_on_story_event)
	Game.progress_changed.connect(_on_progress_changed)
	discord = DISCORD_SCRIPT.new()
	discord.name = "DiscordPresence"
	add_child(discord)
	rewind = REWIND_SCRIPT.new()
	rewind.name = "RewindBuffer"
	add_child(rewind)
	_build_rewind_overlay()
	for arg in OS.get_cmdline_user_args():
		if arg == "--devlight":
			_devlight = true
		if arg == "--topdown":
			_topdown = true
		if arg == "--noprops":
			debug_noprops = true
		if arg == "--audit":
			debug_audit = true
		if arg == "--noai":
			debug_noai = true
		if arg == "--maze-test":
			_maze_test = true
		if arg.begins_with("--ui="):
			_debug_ui_mode = arg.split("=", true, 1)[1]
		if arg == "--inventory-test":
			_inventory_test = true
			_debug_ui_mode = "inventory"
		if arg == "--tablet-test":
			_tablet_test = true
			_debug_ui_mode = "tablet"
		if arg == "--floor-test":
			_floor_test = true
			_debug_ui_mode = "floor"
		if arg == "--floor-open":
			_floor_open_test = true
			_debug_ui_mode = "floor"
		if arg == "--box-test":
			_box_test = true
			_debug_ui_mode = "box"
		if arg == "--travel-test":
			_travel_test = true
		if arg == "--eo-test":
			_eo_test = true
		if arg == "--elevator-test":
			_elevator_test = true
		if arg == "--pause-test":
			_pause_test = true
		if arg == "--noise-test":
			_noise_test = true
		if arg == "--mission-test":
			_mission_test = true
		if arg == "--qa-autoplay":
			_qa_autoplay = true
		if arg == "--qa-playtest":
			_qa_playtest = true
		if arg == "--qa-offscreen":
			_qa_offscreen = true
		if arg.begins_with("--qa-phase="):
			_qa_phase = arg.split("=", true, 1)[1]
		if arg.begins_with("--qa-out="):
			_qa_out = arg.split("=", true, 1)[1]
		if arg.begins_with("--shot="):
			_shot_path = arg.split("=", true, 1)[1]
		if arg.begins_with("--shot-delay="):
			_shot_delay = maxf(0.1, float(arg.split("=", true, 1)[1]))
		if arg.begins_with("--entry-from="):
			_entry_from = arg.split("=", true, 1)[1]
		if arg == "--pad-test":
			_pad_test = true
		if arg == "--map-test":
			_map_test = true
		if arg == "--camera-test":
			_camera_test = true
		if arg == "--doors-test":
			_doors_test = true
		if arg == "--doors-rot-test":
			_doors_rot_test = true
		if arg == "--call-test" or arg == "--elevator-call-test":
			_call_test = true
		if arg == "--map-open":
			_map_open_test = true
		if arg.begins_with("--look="):
			_debug_look = arg.split("=", true, 1)[1]
		if arg == "--nv":
			_debug_nv = true
		if arg == "--smoke":
			_smoke = true
		if arg == "--flow":
			_flow = true
		if arg == "--chain":
			_chain = true
		if arg == "--openlift":
			_debug_open_lift = true
	# QA de fluxo visita salas fora da ordem narrativa; só esses modos ligam o
	# bypass. O jogo normal mantém os gates de história.
	if _qa_offscreen:
		_apply_offscreen_qa()
	# Opções: o ambiente (WorldEnvironment) e o jogador já existem — reaplica
	# renderização/câmera/teclas (a janela só é tocada fora do QA).
	SettingsApply.register_main(self)
	if _smoke or _chain or _travel_test or _doors_test or _doors_rot_test or _map_test or _floor_test or _floor_open_test or _call_test or _map_open_test or _eo_test or _pad_test:
		Game.story_bypass = true
	# Os modos de inicialização são resolvidos só depois de ler TODOS os
	# argumentos; antes, um --loc= fazia return e ignorava --look/--devlight.
	var start_loc := ""
	var start_tape := false
	var start_skip := false
	var start_desktop := false
	var start_ui := ""
	for arg in OS.get_cmdline_user_args():
		if arg == "--tape01":
			start_tape = true
		elif arg.begins_with("--loc="):
			start_loc = arg.split("=", true, 1)[1]
		elif arg == "--skip-intro":
			start_skip = true
		elif arg == "--desktop":
			start_desktop = true
		if arg.begins_with("--ui="):
			start_ui = arg.split("=", true, 1)[1]
	if _flow:
		_run_flow()
		return
	if _qa_autoplay and start_loc == "":
		start_loc = "corredor"
	if _qa_playtest and start_loc == "" and _qa_phase != "continue":
		start_loc = "corredor"
	if _qa_playtest and _qa_phase == "continue":
		# CONTINUAR parte do título; a fase chama _on_title_continue().
		call_deferred("_start_qa_playtest")
	if start_tape:
		_start_chapter()
		return
	if start_ui == "title":
		_show_title()
		return
	if start_ui == "boot":
		_show_boot(false, true, false)
		return
	if start_ui == "boot_seen":
		_show_boot(false, false, false)
		return
	if start_ui == "boot_persist":
		_show_boot(false, true, true)
		return
	if start_ui == "login":
		_show_boot(true, true, false)
		return
	if start_ui in ["desktop_leia", "desktop_fitas", "desktop_settings"]:
		_show_desktop()
		desktop.debug_open(start_ui.trim_prefix("desktop_"))
		return
	if start_loc != "":
		_start_immediate(start_loc)
		return
	if start_skip:
		_start_immediate("corredor")
		return
	if start_desktop:
		_show_desktop()
		return
	if Engine.has_meta("dm_volta_fita02"):
		var fim2 := str(Engine.get_meta("dm_volta_fita02"))
		Engine.remove_meta("dm_volta_fita02")
		if Game.has_save and (Game.run.get("flags", {}) as Dictionary).is_empty():
			Game.load_run()
		_show_desktop()
		desktop.volta_da_fita02(fim2)
		return
	if Engine.has_meta("dm_volta_fita01"):
		var fim1 := str(Engine.get_meta("dm_volta_fita01"))
		Engine.remove_meta("dm_volta_fita01")
		if Game.has_save and (Game.run.get("flags", {}) as Dictionary).is_empty():
			Game.load_run()
		_show_desktop()
		desktop.volta_da_tomada40(fim1)
		return
	_show_title()


# ---------------------------------------------------------------- ambiente

func _setup_environment() -> void:
	env_node = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.005, 0.007, 0.006)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.50, 0.54, 0.46)
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.08
	env.glow_enabled = true
	env.glow_intensity = 0.12
	env.glow_bloom = 0.16
	env.ssao_enabled = true
	env.ssil_enabled = true
	env.sdfgi_enabled = false
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.018
	env.fog_light_color = Color(0.08, 0.10, 0.09)
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.78
	env.adjustment_contrast = 1.08
	env_node.environment = env
	add_child(env_node)
	# luz de preenchimento global muito baixa: dá volume às paredes sem lanterna
	var fill := DirectionalLight3D.new()
	fill.name = "GlobalFill"
	fill.light_color = Color(0.56, 0.62, 0.55)
	fill.light_energy = 0.18
	fill.shadow_enabled = false
	fill.rotation_degrees = Vector3(-38, 142, 0)
	add_child(fill)


func _apply_location_lighting(loc: String) -> void:
	if env_node == null or env_node.environment == null:
		return
	var env := env_node.environment
	var fill := get_node_or_null("GlobalFill") as DirectionalLight3D
	if loc == "labirinto":
		env.ambient_light_energy = 0.55
		env.volumetric_fog_density = 0.035
		env.fog_light_color = Color(0.012, 0.018, 0.015)
		if fill != null:
			fill.light_energy = 0.08
	else:
		env.ambient_light_energy = 1.0
		env.volumetric_fog_density = 0.018
		env.fog_light_color = Color(0.08, 0.10, 0.09)
		if fill != null:
			fill.light_energy = 0.18
	_ambient_base = env.ambient_light_energy
	env.tonemap_exposure = BASE_EXPOSURE


func _build_vhs() -> void:
	# U1: camada de vídeo VHS v3 (layer 60, abaixo do HUD 70). `vhs`/`vhs_mat`
	# continuam apontando para o ColorRect e o ShaderMaterial do overlay para os
	# toggles por modo e para o `nv` (visor noturno) que já existiam.
	vhs_overlay = AsFitasVHSOverlay.new()
	add_child(vhs_overlay)
	vhs = vhs_overlay.rect
	vhs_mat = vhs_overlay.mat
	_apply_vhs_settings()


func _apply_vhs_settings() -> void:
	if vhs_overlay != null:
		vhs_overlay.apply_settings(Game.settings)


## Efeitos de tensão da camada VHS (ver vhs_overlay.gd): "tracking"/"roll"/"burst".
func vhs_pulse(kind := "tracking") -> void:
	if vhs_overlay != null:
		vhs_overlay.pulse(kind)


## Moldura 4:3 original (opção `moldura_43`): pilares pretos nas laterais, acima
## do vídeo VHS (layer 60) e abaixo do HUD (70) — o OSD fica sobre os pilares
## ("OSD deslocado"), sem SubViewport no MVP (plano U6).
func _build_frame43() -> void:
	_frame43_layer = CanvasLayer.new()
	_frame43_layer.layer = 65
	add_child(_frame43_layer)
	_frame43_l = ColorRect.new()
	_frame43_l.color = Color(0, 0, 0, 1)
	_frame43_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame43_layer.add_child(_frame43_l)
	_frame43_r = ColorRect.new()
	_frame43_r.color = Color(0, 0, 0, 1)
	_frame43_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame43_layer.add_child(_frame43_r)
	if not Game.settings_changed.is_connected(_apply_frame43):
		Game.settings_changed.connect(_apply_frame43)
	get_viewport().size_changed.connect(_apply_frame43)
	_apply_frame43()


func _apply_frame43() -> void:
	if _frame43_layer == null:
		return
	var on := bool(Game.get_setting("moldura_43", false))
	_frame43_layer.visible = on
	if not on:
		return
	var sz := get_viewport().get_visible_rect().size
	var w43 := sz.y * 4.0 / 3.0
	var bar := maxf(0.0, (sz.x - w43) * 0.5)
	_frame43_l.position = Vector2(0, 0)
	_frame43_l.size = Vector2(bar, sz.y)
	_frame43_r.position = Vector2(sz.x - bar, 0)
	_frame43_r.size = Vector2(bar, sz.y)


func _build_fade() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	fade = ColorRect.new()
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.color = Color(0, 0, 0, 1)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fade)


func _build_rewind_overlay() -> void:
	_rewind_layer = CanvasLayer.new()
	_rewind_layer.layer = 160
	add_child(_rewind_layer)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.0, 0.88)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_rewind_layer.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rewind_layer.add_child(center)
	_rewind_view = TextureRect.new()
	_rewind_view.custom_minimum_size = Vector2(960, 540)
	_rewind_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rewind_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_rewind_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rewind_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_rewind_view)

	var top_margin := MarginContainer.new()
	top_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top_margin.add_theme_constant_override("margin_left", 40)
	top_margin.add_theme_constant_override("margin_right", 40)
	top_margin.add_theme_constant_override("margin_top", 32)
	top_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rewind_layer.add_child(top_margin)

	var label := Label.new()
	label.text = "◀◀  REWIND"
	label.add_theme_font_override("font", UiFonts.mono())
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_margin.add_child(label)

	var bottom_margin := MarginContainer.new()
	bottom_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bottom_margin.add_theme_constant_override("margin_left", 40)
	bottom_margin.add_theme_constant_override("margin_right", 40)
	bottom_margin.add_theme_constant_override("margin_bottom", 54)
	bottom_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rewind_layer.add_child(bottom_margin)

	var hint := Label.new()
	hint.text = "R SOLTA  ·  O MUNDO CONTINUA  ·  8 s"
	hint.add_theme_font_override("font", UiFonts.mono())
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", ArchiveTokens.BONE)
	hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	hint.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_margin.add_child(hint)
	_rewind_layer.visible = false


func _start_rewind() -> void:
	if _rewind_active or _rewind_cooldown > 0.0:
		return
	if rewind == null or not rewind.has_frames():
		notify("A fita ainda não tem imagem suficiente para rebobinar.")
		return
	_rewind_active = true
	_rewind_index = rewind.newest_index()
	_rewind_clock = 0.0
	_rewind_view.texture = rewind.texture_at(_rewind_index)
	_rewind_layer.visible = true
	vhs_pulse("tracking")
	player.set_cinematic(true)
	hud.visible = false
	threat.emit_noise(player.global_position, 0.65)
	Audio.play_sfx("vhs_rewind", -10.0)


func _stop_rewind() -> void:
	if not _rewind_active:
		return
	_rewind_active = false
	_rewind_layer.visible = false
	_rewind_cooldown = 12.0
	if player != null and is_instance_valid(player):
		player.set_cinematic(false)
		player.battery = maxf(0.0, player.battery - 2.0)
		hud.set_battery(player.battery_ratio())
	if mode == "game":
		hud.visible = true
		Input.mouse_mode = Game.capture_mode()
	notify("REBOBINADO...")


# ---------------------------------------------------------------- moldura

func _show_title() -> void:
	_clear_game()
	Game.in_game = false
	_has_started = false
	mode = "title"
	if desktop != null:
		desktop.visible = false
		desktop.set_process(false)
	if hud != null:
		hud.visible = false
	if backdrop != null:
		backdrop.visible = true
		backdrop.set_process(true)
	if title != null:
		title.visible = true
		title.open(Game.has_save)
	if boot != null:
		boot.cancel()
	if vhs != null:
		vhs.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# a faixa "menu" (music_menu.ogg) toca já no título, com fade-in suave de ~1,5 s
	# (pedido do autor 20/12/2026: o menu precisa ter música). Boot/desktop mantêm
	# "menu"; ao entrar no jogo, Music.play("explore") troca a faixa.
	Music.play("menu", 1.5)
	_fade_to(0.0, 0.7)


func _on_title_new_game() -> void:
	Game.delete_save()
	if title != null:
		title.visible = false
	if backdrop != null:
		backdrop.visible = false
	_show_boot(false)


func _show_boot(start_at_login := false, force_full := false, persist := true) -> void:
	_clear_game()
	Game.in_game = false
	_has_started = false
	mode = "boot"
	if title != null:
		title.visible = false
	if desktop != null:
		desktop.visible = false
		desktop.set_process(false)
	if hud != null:
		hud.visible = false
	if backdrop != null:
		backdrop.visible = false
	if vhs != null:
		vhs.visible = false
	if boot != null:
		boot.open(start_at_login, force_full, persist)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Music.play("menu", 0.8)


func _on_boot_finished() -> void:
	if mode != "boot":
		return
	_show_desktop()


func _on_title_continue() -> void:
	if not Game.has_save:
		return
	if not Game.load_run():
		if title != null:
			title.open(false)
		return
	if title != null:
		title.visible = false
	if backdrop != null:
		backdrop.visible = false
	var loc := str(Game.get_flag("location", ""))
	if bool(Game.get_flag("tape01_done", false)):      # FITA_01 vista: a história continua na área de trabalho, não dentro da Crisálida
		_show_desktop()
		desktop.debug_open("fitas")
	elif loc != "":
		_start_immediate(loc, false)
	else:
		_show_desktop()


func _show_desktop() -> void:
	_clear_game()
	Game.in_game = false
	_has_started = false
	mode = "frame"
	if title != null:
		title.visible = false
	if boot != null:
		boot.cancel()
	desktop.visible = true
	desktop.set_process(true)
	backdrop.visible = false
	hud.visible = false
	if vhs != null:
		vhs.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Music.play("menu", 1.2)
	_fade_to(0.0, 0.7)


func _on_tape_selected(index: int) -> void:
	if index == 2:
		_abrir_fita02()
		return
	if index == 40:
		_abrir_fita02("res://scenes/fita01.tscn")
		return
	if index != 1:
		return
	desktop.visible = false
	_start_chapter()


## A FITA_02 e a TOMADA_40 são outras cenas, cada uma com save próprio. Ao sair, elas voltam para a área de trabalho
## (metas dm_volta_fita02 e dm_volta_fita01).
func _abrir_fita02(cena := "res://scenes/fita02.tscn") -> void:
	if _qa_playtest:
		return
	Music.stop(0.8)
	_fade_to(1.0, 0.8)
	await get_tree().create_timer(0.95).timeout
	get_tree().change_scene_to_file(cena)


## Rebobinar para um save do objetivo (menu FITAS): Game já restaurou a run.
func _on_run_rewound(_index: int) -> void:
	if mode != "frame":
		return
	var loc := str(Game.get_flag("location", ""))
	if loc == "":
		loc = "corredor"
	_has_started = true
	_start_immediate(loc, false)


func _start_chapter() -> void:
	if _has_started:
		return
	_has_started = true
	desktop.visible = false
	if title != null:
		title.visible = false
	if backdrop != null:
		backdrop.visible = false
	if vhs != null:
		vhs.visible = false
	# "Abrir a fita" com um jogo em andamento RETOMA o save (lugar salvo, mesmas
	# flags) — nunca chama new_run(). Só começa do zero quando não há progresso
	# (o NOVO JOGO no título já apagou o save antes).
	if Game.has_save and not (Game.run.get("flags", {}) as Dictionary).is_empty():
		var resume_loc := str(Game.get_flag("location", ""))
		if resume_loc == "":
			resume_loc = "corredor"
		_start_immediate(resume_loc, false)
		return
	Game.new_run()
	_clear_game()
	mode = "intro"
	Music.stop(0.6)
	intro.visible = true
	intro.start()


func _start_immediate(loc: String, fresh := true) -> void:
	_has_started = true
	if fresh:
		Game.new_run()
	_clear_game()
	if intro != null:
		intro.visible = false
		intro.set("_running", false)
	Game.in_game = true
	if title != null:
		title.visible = false
	if backdrop != null:
		backdrop.visible = false
	desktop.visible = false
	mode = "game"
	_ensure_player()
	player.set_viewmodel_visible(true)
	_load_location(loc, _entry_from)
	_fade_to(0.0, 0.3)
	_hud_on()
	if fresh:
		_tutorial_maybe_start()
	if vhs != null:
		vhs.visible = true
	Music.play("explore", 0.5)
	if _debug_ui_mode != "":
		call_deferred("_debug_open_ui")
	if _smoke:
		call_deferred("_run_smoke")
	if _chain:
		call_deferred("_run_chain_smoke")
	if _travel_test:
		call_deferred("_run_travel_test")
	if _camera_test:
		call_deferred("_run_camera_test")
	if _doors_test:
		call_deferred("_run_doors_test")
	if _doors_rot_test:
		call_deferred("_run_doors_rot_test")
	if _call_test:
		call_deferred("_run_call_test")
	if _map_open_test:
		call_deferred("_run_map_open_test")
	if _eo_test:
		call_deferred("_run_eo_test")
	if _elevator_test:
		call_deferred("_run_elevator_test")
	if _pause_test:
		call_deferred("_run_pause_test")
	if _noise_test:
		call_deferred("_run_noise_test")
	if _pad_test:
		call_deferred("_run_pad_test")
	if _map_test:
		call_deferred("_run_map_test")
	if _mission_test:
		call_deferred("_run_mission_test")
	if _qa_autoplay:
		call_deferred("_start_qa_autoplay")
	if _qa_playtest:
		call_deferred("_start_qa_playtest")
	if _shot_path != "":
		call_deferred("_run_screenshot")


func _run_smoke() -> void:
	await get_tree().create_timer(0.5).timeout
	for loc in ["corredor", "labirinto", "escritorio", "achados", "capela", "arquivo", "enfermaria", "maquinas", "quarto", "crisalida"]:
		_load_location(loc)
		await get_tree().create_timer(0.15).timeout
	print("[SMOKE] locations ok")
	await _run_ai_smoke()
	if rewind != null:
		rewind.debug_fill()
		Input.action_press("rewind")
		_start_rewind()
		await get_tree().create_timer(0.12).timeout
		var rewind_ok := _rewind_active and _rewind_view.texture != null
		Input.action_release("rewind")
		_stop_rewind()
		print("[SMOKE] rewind ok" if rewind_ok else "[SMOKE] rewind FAIL")
	Game.add_item("mapa")
	map.open("labirinto", ["labirinto", "escritorio"], "TESTE")
	await get_tree().create_timer(0.1).timeout
	map.close()
	_show_note("TESTE", "Uma nota de fumaça.", "SMOKE")
	await get_tree().create_timer(0.1).timeout
	note.close()
	lock.open_keypad("TESTE", "0000", "0000")
	await get_tree().create_timer(0.1).timeout
	lock.cancel()
	pause.open()
	await get_tree().create_timer(0.1).timeout
	pause.resume()
	choice.open("TESTE", "Escolha de fumaça.", ["A", "B"])
	await get_tree().create_timer(0.1).timeout
	choice.chosen.emit(0)
	print("[SMOKE] UI ok")
	get_tree().quit(0)


func _run_elevator_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var point: Vector3 = world.elevator_probe_point()
	var back: Vector3 = world.elevator_back_point()
	var side: Vector3 = world.elevator_side_point()
	var center: Vector3 = world.elevator_center_point()
	var closed_hit := _elevator_probe(point)
	var no_map := not Game.has_item("mapa")
	var bind: Array = Game.ACTIONS.get("interact", [])
	var only_e := bind.size() == 1 and int(bind[0]) == KEY_E
	var im_only_e := true
	for ev in InputMap.action_get_events("interact"):
		if ev is InputEventKey and int((ev as InputEventKey).physical_keycode) == KEY_ENTER:
			im_only_e = false
	world.open_elevator()
	await get_tree().create_timer(1.35).timeout
	var open_hit := _elevator_probe(point)
	var back_hit := _elevator_probe(back)
	var side_hit := _elevator_probe(side)
	var center_hit := _elevator_probe(center)
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.70
	var capsule_hit := _elevator_probe_shape(center + Vector3(0, -0.28, 0), cap)
	var threshold: Vector3 = world.elevator_threshold_point()
	var threshold_cap_hit := _elevator_probe_shape(threshold + Vector3(0, -0.28, 0), cap)
	var wall_hits: Array[bool] = []
	for wp in world.elevator_wall_points():
		wall_hits.append(_elevator_probe(wp))
	var wall_ok := wall_hits.size() == 3 and not wall_hits.has(false)
	print("ELEVATOR_TEST point=%s closed_hit=%s open_hit=%s back_hit=%s side_hit=%s center_hit=%s capsule_hit=%s threshold_cap_hit=%s wall_hits=%s no_map=%s interact_only_e=%s inputmap_only_e=%s" % [point, closed_hit, open_hit, back_hit, side_hit, center_hit, capsule_hit, threshold_cap_hit, wall_hits, no_map, only_e, im_only_e])
	get_tree().quit(0 if closed_hit and not open_hit and back_hit and side_hit and not center_hit and not capsule_hit and not threshold_cap_hit and wall_ok and no_map and only_e and im_only_e else 1)


func _elevator_probe(point: Vector3) -> bool:
	var shape := SphereShape3D.new()
	shape.radius = 0.16
	return _elevator_probe_shape(point, shape)


func _elevator_probe_shape(point: Vector3, shape: Shape3D) -> bool:
	if world == null:
		return false
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform = Transform3D(Basis(), point)
	q.collision_mask = 1
	q.collide_with_areas = false
	if player != null:
		q.exclude = [player.get_rid()]
	return not world.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _run_pause_test() -> void:
	await get_tree().create_timer(0.5, true).timeout
	var before := pause != null and pause.visible
	_handle_escape()
	await get_tree().create_timer(0.2, true).timeout
	var opened := pause != null and pause.visible
	var opened_modal := _modal
	var opened_paused := get_tree().paused
	print("PAUSE_TEST before=%s opened=%s mode=%s modal=%s paused=%s" % [before, opened, mode, opened_modal, opened_paused])
	_handle_escape()
	await get_tree().create_timer(0.2, true).timeout
	var closed := pause == null or not pause.visible
	var closed_modal := _modal
	var closed_paused := get_tree().paused
	print("PAUSE_TEST closed=%s modal=%s paused=%s" % [closed, closed_modal, closed_paused])
	get_tree().quit(0 if not before and opened and opened_modal and opened_paused and closed and not closed_modal and not closed_paused else 1)


func _run_noise_test() -> void:
	await get_tree().create_timer(0.5, true).timeout
	if player == null:
		get_tree().quit(1)
		return
	Input.action_press("move_forward")
	await get_tree().create_timer(0.9, true).timeout
	var walking := player.noise_level
	Input.action_press("crouch")
	await get_tree().create_timer(0.9, true).timeout
	var crouched := player.noise_level
	Input.action_release("crouch")
	Input.action_release("move_forward")
	print("NOISE_TEST walk=%.2f crouch=%.2f" % [walking, crouched])
	await get_tree().create_timer(0.2, true).timeout
	get_tree().quit(0 if walking > 0.0 and crouched == 0.0 else 1)


func _run_map_test() -> void:
	await get_tree().create_timer(0.5, true).timeout
	var before := world._map_board_nodes.size() if world != null else 0
	var paper := ResourceLoader.exists("res://assets/audio/map_paper.ogg")
	if world != null:
		world.hide_map_board()
	await get_tree().create_timer(0.5, true).timeout
	var after := world._map_board_nodes.size() if world != null else -1
	print("MAP_TEST before=%d after=%d paper=%s" % [before, after, paper])
	get_tree().quit(0 if before > 0 and after == 0 and paper else 1)


func _run_pad_test() -> void:
	await get_tree().create_timer(0.5, true).timeout
	if not Game.has_item("mapa"):
		Game.add_item("mapa")
	Game.run["elevator_unlocked"] = true
	if world != null:
		world.open_elevator()
		world.set_prompt("elevator_pad", "USAR O PAINEL INTERNO", true)
	var pad_area := world.find_child("hit_elevator_pad", true, false) as Area3D if world != null else null
	var center: Vector3 = world.elevator_center_point() if world != null else Vector3.ZERO
	if player != null and pad_area != null:
		var stand := Vector3(center.x, 0.05, center.z)
		var eye := Vector3(stand.x, 1.58, stand.z)
		var dir := pad_area.global_position - eye
		var yaw := atan2(-dir.x, -dir.z)
		var pitch := atan2(dir.y, Vector2(dir.x, dir.z).length())
		player.teleport(stand, yaw)
		player.set_pitch(pitch)
	await get_tree().create_timer(0.35, true).timeout
	var reach := player != null and player.current_prompt == "USAR O PAINEL INTERNO"
	print("PAD_TEST loc=%s reach=%s prompt=%s" % [current_location, reach, player.current_prompt if player != null else ""])
	var fov_before := player.camera.fov if player != null else 74.0
	elevator_pad_use()
	await get_tree().create_timer(0.55, true).timeout
	var opened := floor_panel != null and floor_panel.is_active()
	var zoomed := player != null and absf(player.camera.fov - 46.0) < 2.0
	var opened_modal := _modal and get_tree().paused
	print("PAD_TEST opened=%s zoomed=%s fov=%.2f modal=%s paused=%s" % [opened, zoomed, player.camera.fov if player != null else -1.0, opened_modal, get_tree().paused])
	if floor_panel != null:
		floor_panel.close()
	await get_tree().create_timer(0.2, true).timeout
	var closed := floor_panel == null or not floor_panel.is_active()
	var restored := player != null and absf(player.camera.fov - fov_before) < 2.0
	var cinematic := player != null and player.cinematic
	print("PAD_TEST closed=%s fov_restored=%s fov=%.2f cinematic=%s modal=%s paused=%s" % [closed, restored, player.camera.fov if player != null else -1.0, cinematic, _modal, get_tree().paused])
	get_tree().quit(0 if reach and opened and zoomed and opened_modal and closed and restored and not cinematic and not _modal and not get_tree().paused else 1)


func _has_visible_modal() -> bool:
	if pause != null and pause.visible:
		return true
	if floor_panel != null and floor_panel.visible:
		return true
	if note != null and note.visible:
		return true
	if lock != null and lock.visible:
		return true
	if map != null and map.visible:
		return true
	if inventory != null and inventory.visible:
		return true
	if journal != null and journal.visible:
		return true
	if tablet != null and tablet.visible:
		return true
	if choice != null and choice.visible:
		return true
	return false


func _handle_escape() -> bool:
	if Time.get_ticks_msec() < _esc_block_until:
		return false
	if _traveling:
		# a viagem do elevador não pode ser congelada pela pausa no meio
		return false
	if _modal:
		if pause != null and pause.visible:
			if pause.options_open():
				pause.close_options()
				return true
			pause.resume()
			return true
		if _pad_active:
			if floor_panel != null and floor_panel.is_active():
				floor_panel.close()
			else:
				_cancel_pad()
			return true
		if floor_panel != null and floor_panel.is_active():
			floor_panel.close()
			return true
		if _has_visible_modal():
			return false
		# uma flag modal presa não pode bloquear o menu para sempre
		_modal = false
		get_tree().paused = false
	if mode == "game":
		toggle_pause()
		return true
	return false


func _send_escape(_pressed: bool) -> void:
	pass


func _run_ai_smoke() -> void:
	# Regra da build privada: Ele só existe no labirinto, depois de sair da sala.
	_load_location("labirinto")
	await get_tree().create_timer(0.2).timeout
	if ele == null:
		print("[SMOKE] AI FAIL (nodes missing)")
		return
	print("[SMOKE] drifter=%s" % str(ele.get("asset_source")))
	var hidden_ok := true
	var breath_ok := true
	if hide_spot != null:
		player.enter_hide(hide_spot.global_position, 0.0, hide_spot.exit_pos, 0.0)
		await get_tree().create_timer(0.12).timeout
		hidden_ok = player.hidden and player.hearing_multiplier <= 0.31
		Input.action_press("hold_breath")
		await get_tree().create_timer(0.1).timeout
		breath_ok = player.hearing_multiplier <= 0.09
		Input.action_release("hold_breath")
		player.exit_hide()
	# O evento do labirinto nasce em CHASE; para o smoke de audição,
	# passa por PATROL (DORMANT não acorda por ruído) e verifica o
	# sinal de ruído -> STALK.
	ele.set_dormant()
	ele.activate("patrol")
	# ruído no próprio Drifter: no labirinto ele nasce no ponto mais longe
	# (o smoke não pode depender de ele cair colado no jogador)
	threat.emit_noise(ele.global_position, 1.0)
	# O sinal é síncrono; verificar antes do próximo _physics_process,
	# que pode legitimamente trocar STALK por CHASE ao ver o player.
	var stalk_ok := ele.state == ElePresence.State.STALK
	await get_tree().create_timer(0.12).timeout
	if hidden_ok and breath_ok and stalk_ok:
		print("[SMOKE] AI ok")
	else:
		print("[SMOKE] AI FAIL hidden=%s breath=%s stalk=%s state=%s mult=%.2f dist=%.2f" % [hidden_ok, breath_ok, stalk_ok, ele.state, player.hearing_multiplier, player.global_position.distance_to(ele.global_position)])


func _start_qa_playtest() -> void:
	if _qa_started:
		return
	_qa_started = true
	# Dá tempo ao título/boot de montar antes de a fase assumir o jogo.
	await get_tree().create_timer(1.0).timeout
	var qa := QA_PLAYTEST.new()
	qa.main = self
	qa.phase = _qa_phase
	qa.out_dir = _qa_out if _qa_out != "" else "user://qa_playtest"
	add_child(qa)
	var ok: bool = await qa.run()
	get_tree().quit(0 if ok else 1)


func _start_qa_autoplay() -> void:
	var qa := QA_AUTOPLAY.new()
	qa.main = self
	qa.out_dir = _qa_out if _qa_out != "" else "user://qa_autoplay"
	add_child(qa)
	var ok: bool = await qa.run()
	get_tree().quit(0 if ok else 1)


func _run_screenshot() -> void:
	await get_tree().create_timer(_shot_delay).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png(_shot_path)
	print("SHOT path=%s err=%d size=%dx%d" % [_shot_path, err, img.get_width(), img.get_height()])
	get_tree().quit(0 if err == OK else 1)


func _mission_check(checks: Array, label: String, cond: bool) -> void:
	checks.append({"label": label, "ok": cond})
	if not cond:
		print("[MISSION] FAIL ", label)


func _run_mission_test() -> void:
	Game.story_bypass = false
	Game.new_run(20261208)
	var checks: Array = []
	_mission_check(checks, "start step 0", Game.story_step() == 0)
	_mission_check(checks, "start objective map", Game.current_objective().contains("MAPA"))
	_mission_check(checks, "start escritorio locked", Game.room_gate_reason("escritorio") != "")
	Game.set_flag("map_taken", true)
	_mission_check(checks, "map step still 0", Game.story_step() == 0)
	_mission_check(checks, "map objective elevator", Game.current_objective().contains("ELEVADOR"))
	_mission_check(checks, "map still escritorio locked", Game.room_gate_reason("escritorio") != "")
	Game.set_flag("elevator_used", true)
	_mission_check(checks, "elevator step 1", Game.story_step() == 1)
	_mission_check(checks, "elevator objective office", Game.current_objective().contains("ESCRITÓRIO"))
	_mission_check(checks, "office unlocked", Game.room_gate_reason("escritorio") == "")
	Game.set_flag("office_note_read", true)
	_mission_check(checks, "office step 2", Game.story_step() == 2)
	_mission_check(checks, "office objective achados", Game.current_objective().contains("ACHADOS"))
	Game.set_flag("drawer_open", true)
	_mission_check(checks, "achados step 3", Game.story_step() == 3)
	_mission_check(checks, "achados objective arquivo", Game.current_objective().contains("ARQUIVO"))
	Game.set_flag("archive_box_open", true)
	_mission_check(checks, "archive step still 3", Game.story_step() == 3)
	_mission_check(checks, "archive objective cabinet", Game.current_objective().contains("ARMÁRIO"))
	_mission_check(checks, "enfermaria still locked", Game.room_gate_reason("enfermaria") != "")
	Game.set_flag("cabinet_open", true)
	_mission_check(checks, "cabinet step 4", Game.story_step() == 4)
	_mission_check(checks, "cabinet objective enfermaria", Game.current_objective().contains("ENFERMARIA"))
	_mission_check(checks, "maquinas still locked", Game.room_gate_reason("maquinas") != "")
	Game.set_flag("music_box_open", true)
	_mission_check(checks, "enfermaria step 5", Game.story_step() == 5)
	_mission_check(checks, "enfermaria objective capela", Game.current_objective().contains("CAPELA"))
	_mission_check(checks, "capela unlocked", Game.room_gate_reason("capela") == "")
	_mission_check(checks, "maquinas after enfermaria locked", Game.room_gate_reason("maquinas") != "")
	Game.set_flag("candles_done", true)
	_mission_check(checks, "capela still step 5", Game.story_step() == 5)
	_mission_check(checks, "capela objective cable", Game.current_objective().contains("CABO"))
	_mission_check(checks, "maquinas after candles locked", Game.room_gate_reason("maquinas") != "")
	Game.set_flag("cabo_taken", true)
	_mission_check(checks, "cable step 6", Game.story_step() == 6)
	_mission_check(checks, "cable objective machines", Game.current_objective().contains("MÁQUINAS"))
	_mission_check(checks, "maquinas unlocked", Game.room_gate_reason("maquinas") == "")
	Game.set_flag("fuses_inserted", true)
	_mission_check(checks, "fuses objective valve", Game.current_objective().contains("VÁLVULA"))
	Game.set_flag("valves_done", true)
	_mission_check(checks, "valves step 7", Game.story_step() == 7)
	_mission_check(checks, "valves objective freight", Game.current_objective().contains("ELEVADOR"))
	Game.set_flag("memory_done", true)
	_mission_check(checks, "memory step 8", Game.story_step() == 8)
	_mission_check(checks, "memory objective chrysalis", Game.current_objective().contains("CRISÁLIDA"))
	Game.set_flag("tape01_done", true)
	_mission_check(checks, "tape step 9", Game.story_step() == 9)
	# Compatibilidade com save antigo: sem elevator_used/cabinet_open, mas
	# com flags posteriores, a história não pode voltar para o começo.
	Game.new_run(20261209)
	for legacy_flag in ["map_taken", "office_note_read", "drawer_open", "archive_box_open", "music_box_open"]:
		Game.set_flag(legacy_flag, true)
	_mission_check(checks, "legacy step 5", Game.story_step() == 5)
	_mission_check(checks, "legacy objective capela", Game.current_objective().contains("CAPELA"))
	Game.set_flag("candles_done", true)
	Game.set_flag("valves_done", true)
	_mission_check(checks, "legacy capela fallback", Game.story_step() == 7)
	var old_save: Dictionary = Game.migrate_run({"version": 2, "flags": {"location": "enfermaria", "map_taken": true}, "inventory": ["mapa"]})
	var old_flags: Dictionary = old_save.get("flags", {})
	var old_inv: Array = old_save.get("inventory", [])
	_mission_check(checks, "migrate legacy flags", bool(old_flags.get("office_note_read", false)) and bool(old_flags.get("cabinet_open", false)) and bool(old_flags.get("music_box_open", false)) == false)
	_mission_check(checks, "migrate legacy items", old_inv.has("fusivel_1") and old_inv.has("fusivel_3") and old_inv.has("chave_fenda"))
	var failed := 0
	for row in checks:
		if not bool(row["ok"]):
			failed += 1
	print("[MISSION] ok=%s checks=%d failed=%d step=%d objective=%s" % [failed == 0, checks.size(), failed, Game.story_step(), Game.current_objective()])
	get_tree().quit(0 if failed == 0 else 1)


func _run_flow() -> void:
	# O fluxo de QA usa boot curto (boot_seen em memória), sem gravar settings.
	Game.settings["boot_seen"] = true
	_show_title()
	await get_tree().create_timer(0.2).timeout
	if mode != "title":
		_flow_fail("title")
		return
	print("[FLOW] title")
	_show_boot(false, false, false)
	await get_tree().create_timer(0.05).timeout
	await boot.finished
	await get_tree().create_timer(0.2).timeout
	if mode != "frame":
		_flow_fail("boot")
		return
	print("[FLOW] boot")
	_show_desktop()
	await get_tree().create_timer(0.2).timeout
	if mode != "frame" or not desktop.visible:
		_flow_fail("desktop")
		return
	print("[FLOW] desktop")
	_on_tape_selected(1)
	await get_tree().create_timer(0.05).timeout
	intro.visible = false
	_start_immediate("corredor", false)
	await get_tree().create_timer(0.2).timeout
	if mode != "game" or player == null:
		_flow_fail("game")
		return
	print("[FLOW] game")
	toggle_pause()
	await get_tree().create_timer(0.2).timeout
	if not pause.visible:
		_flow_fail("pause")
		return
	print("[FLOW] pause")
	pause.resume()
	await get_tree().create_timer(0.2).timeout
	print("[FLOW] ok")
	get_tree().quit(0)


func _flow_fail(step: String) -> void:
	print("[FLOW] FAIL at ", step, " mode=", mode)
	get_tree().quit(1)


func _chain_check(ok: bool, step: String) -> bool:
	if ok:
		print("[CHAIN] ok ", step)
		return true
	print("[CHAIN] FAIL at ", step)
	get_tree().quit(1)
	return false


func _chain_sleep(seconds: float) -> void:
	# process_always=true: as notas didgéticas pausam a árvore.
	await get_tree().create_timer(seconds, true).timeout


func _chain_close_note() -> void:
	if note != null and note.visible:
		note.close()
	if zoom != null and zoom.visible:
		zoom.close()
	await _chain_sleep(0.08)


func _run_chain_smoke() -> void:
	await _chain_sleep(0.25)
	if not _chain_check(mode == "game", "start"):
		return

	# Bloqueio de 3 erros: o keypad não pode aceitar a sequência errada.
	lock.open_keypad("TESTE", "", "0000", 3)
	for i in range(3):
		lock._input_text = "9999"
		lock._submit()
		await _chain_sleep(0.03)
	var lockout_ok := lock._locked_until > Time.get_ticks_msec() / 1000.0
	lock.cancel()
	await _chain_sleep(0.08)
	if not _chain_check(lockout_ok, "lockout"):
		return

	read_calendar()
	await _chain_close_note()
	if not _chain_check(bool(Game.get_flag("saw_calendar", false)), "calendar"):
		return
	read_glados_note()
	await _chain_close_note()
	if not _chain_check(bool(Game.get_flag("office_note_read", false)), "glados note"):
		return

	# O armário deve recusar antes da chave.
	open_cabinet()
	if not _chain_check(not bool(Game.get_flag("cabinet_open", false)), "cabinet gate"):
		return

	lock_context = "drawer"
	lock.open_keypad("GAVETA — VOLTORN, G.", "", "0712", 3)
	lock._input_text = "0712"
	lock._submit()
	await _chain_sleep(0.08)
	if not _chain_check(bool(Game.get_flag("drawer_open", false)), "drawer 0712"):
		return
	await _chain_close_note()

	lock_context = "laptop"
	lock.open_login()
	lock._user_field.text = "linus"
	lock._pass_field.text = "PIEDADE2004"
	lock._submit()
	await _chain_sleep(0.08)
	if not _chain_check(bool(Game.get_flag("laptop_open", false)), "login"):
		return
	await _chain_close_note()

	read_missal()
	await _chain_close_note()
	if not _chain_check(bool(Game.get_flag("knows_perdicao", false)), "missal"):
		return

	lock_context = "archive"
	lock.open_text("PORTA DO ARQUIVO", "", "PERDICAO", 3)
	lock._input_text = "PERDICAO"
	lock._submit()
	await _chain_sleep(0.08)
	if not _chain_check(bool(Game.get_flag("archive_open", false)), "archive PERDICAO"):
		return
	await _chain_close_note()

	# Ordem errada primeiro, depois a ordem canônica.
	candle_step("piedade")
	await _chain_sleep(0.04)
	if not _chain_check(not bool(Game.get_flag("candles_done", false)), "candles reject"):
		return
	candle_step("agaleon")
	candle_step("piedade")
	candle_step("perdicao")
	await _chain_sleep(0.05)
	if not _chain_check(bool(Game.get_flag("candles_done", false)), "candles order"):
		return
	await _chain_close_note()

	open_archive_box()
	await _chain_close_note()
	if not _chain_check(Game.has_item("armario_key"), "archive box"):
		return

	open_cabinet()
	await _chain_close_note()
	if not _chain_check(bool(Game.get_flag("cabinet_open", false)), "cabinet"):
		return

	lock_context = "musicbox"
	lock.open_text("CAIXA DE MÚSICA", "", "31425", 3)
	lock._input_text = "31425"
	lock._submit()
	await _chain_sleep(0.08)
	if not _chain_check(bool(Game.get_flag("music_box_open", false)), "music box"):
		return
	await _chain_close_note()
	# C2: os fusíveis vêm do labirinto do 6; no teste de lógica entram direto.
	for fi in range(1, 4):
		Game.add_item("fusivel_%d" % fi)

	# O elevador de carga deve recusar antes das válvulas.
	var loc_before := current_location
	freight_elevator()
	await _chain_sleep(0.1)
	if not _chain_check(current_location == loc_before and not bool(Game.get_flag("valves_done", false)), "freight gate"):
		return

	machine_panel()
	if not _chain_check(bool(Game.get_flag("fuses_inserted", false)), "fuses"):
		return

	take_valve_handle()
	await _chain_close_note()
	if not _chain_check(Game.has_item("cabo_valvula"), "valve handle"):
		return

	valve_step("A")
	await _chain_sleep(0.04)
	if not _chain_check(not bool(Game.get_flag("valves_done", false)), "valve reject"):
		return
	valve_step("C")
	valve_step("A")
	valve_step("B")
	await _chain_sleep(0.06)
	if not _chain_check(bool(Game.get_flag("valves_done", false)), "valves C-A-B"):
		return

	freight_elevator()
	await _chain_sleep(1.2)
	if not _chain_check(current_location == "quarto", "freight to quarto"):
		return

	open_quarto_memory()
	await _chain_close_note()
	if not _chain_check(bool(Game.get_flag("memory_done", false)), "quarto memory"):
		return

	enter_chrysalis()
	await _chain_sleep(1.2)
	if not _chain_check(current_location == "crisalida", "chrysalis"):
		return

	start_final()
	await _chain_sleep(0.12)
	if not _chain_check(choice.visible, "ending choice"):
		return
	choice.chosen.emit(1)
	await _chain_sleep(0.2)
	if not _chain_check(bool(Game.get_flag("tape01_done", false)), "tape01 done"):
		return
	await _chain_close_note()
	print("[CHAIN] ok")
	get_tree().quit(0)


func _debug_open_ui() -> void:
	await get_tree().create_timer(0.4).timeout
	match _debug_ui_mode:
		"note":
			_show_note("BILHETE — TESTE", """Uma nota de teste.

O papel não é um painel de website. Ele ocupa a tela, tem dobra e a letra é de máquina.""", "TESTE  ·  UI")
		"keypad":
			lock_context = "drawer"
			_set_modal(true)
			hud.visible = false
			lock.open_keypad("GAVETA — TESTE", "Quatro dígitos. A etiqueta pede MMDD.", "0712", 3)
		"text":
			lock_context = "archive"
			_set_modal(true)
			hud.visible = false
			lock.open_text("PORTA — TESTE", "Oito discos. A terceira palavra da oração.", "PERDICAO", 3)
		"login":
			lock_context = "laptop"
			_set_modal(true)
			hud.visible = false
			lock.open_login()
		"login_lock":
			lock_context = "laptop"
			_set_modal(true)
			hud.visible = false
			lock.open_login()
		"map":
			_set_modal(true)
			hud.visible = false
			map.open(current_location, visited, Game.current_objective())
		"pause":
			_set_modal(true)
			hud.visible = false
			pause.open()
		"inventory":
			_set_modal(true)
			hud.visible = false
			var sample_items := ["mapa", "tablet", "armario_key", "fita_02"]
			inventory.open(sample_items)
			if _inventory_test:
				_inventory_test_close()
		"tablet":
			_set_modal(true)
			hud.visible = false
			tablet.open()
			if _tablet_test:
				_tablet_test_close()
		"floor":
			Game.add_item("mapa")
			open_elevator_panel()
			if _floor_test:
				_floor_test_close()
			if _floor_open_test:
				_floor_open_hold()
		"box":
			open_box_034()
			if _box_test:
				_box_test_close()
		"pause":
			_set_modal(true)
			hud.visible = false
			pause.set_time("00:13")
			pause.open()
		"pause_settings":
			_set_modal(true)
			hud.visible = false
			pause.set_time("00:13")
			pause.open_settings()
		"choice":
			start_final()
		"choice_test":
			_set_modal(true)
			hud.visible = false
			choice.open("A CRISÁLIDA", """O rosto do “Ele” é o seu, mais velho, com os olhos fechados. A pergunta não é sobre ele. É sobre o que você aceita carregar daqui para fora.""", ["MEU", "DELES"])


func _inventory_test_close() -> void:
	await get_tree().create_timer(0.35, true).timeout
	var first := InputEventKey.new()
	first.keycode = KEY_TAB
	first.physical_keycode = KEY_TAB
	first.pressed = true
	Input.parse_input_event(first)
	await get_tree().process_frame
	await get_tree().create_timer(0.25, true).timeout
	var closed_once := not inventory.visible
	var hud_once := hud.visible
	var second := InputEventKey.new()
	second.keycode = KEY_TAB
	second.physical_keycode = KEY_TAB
	second.pressed = true
	Input.parse_input_event(second)
	await get_tree().process_frame
	await get_tree().create_timer(0.25, true).timeout
	var opened_again := inventory.visible
	var third := InputEventKey.new()
	third.keycode = KEY_TAB
	third.physical_keycode = KEY_TAB
	third.pressed = true
	Input.parse_input_event(third)
	await get_tree().process_frame
	await get_tree().create_timer(0.25, true).timeout
	var closed_twice := not inventory.visible
	print("INVENTORY_TEST close1=%s open2=%s close2=%s hud=%s" % [closed_once, opened_again, closed_twice, hud_once])
	get_tree().quit(0 if closed_once and opened_again and closed_twice else 1)


func _tablet_test_close() -> void:
	await get_tree().create_timer(1.2, true).timeout
	var player := tablet.get("_player") as VideoStreamPlayer
	var video_pos := player.get_stream_position() if player != null else -1.0
	print("TABLET_TEST open=%s active=%s video_pos=%s" % [tablet.visible, tablet.get("_active"), video_pos])
	# O ESC sintético não foi entregue pelo Viewport pausado; o botão FECHAR
	# e o close() da UI são o caminho verificado. O ESC real fica "untested".
	tablet.close()
	await get_tree().process_frame
	var direct_closed := not tablet.visible
	print("TABLET_TEST direct_closed=%s esc_synthetic=untested" % direct_closed)
	get_tree().quit(0 if direct_closed else 1)


func _floor_test_close() -> void:
	await get_tree().create_timer(0.45, true).timeout
	var buttons: Array = floor_panel.get("_buttons")
	var open_ok := floor_panel.visible and floor_panel.is_active()
	print("FLOOR_TEST open=%s active=%s buttons=%d" % [floor_panel.visible, floor_panel.is_active(), buttons.size()])
	floor_panel.close()
	await get_tree().process_frame
	print("FLOOR_TEST closed=%s" % (not floor_panel.visible))
	get_tree().quit(0 if open_ok and not floor_panel.visible and buttons.size() == Game.FLOOR_ORDER.size() else 1)


func _floor_open_hold() -> void:
	await get_tree().create_timer(0.7, true).timeout
	var buttons: Array = floor_panel.get("_buttons")
	print("FLOOR_OPEN active=%s buttons=%d" % [floor_panel.is_active(), buttons.size()])


func _box_test_close() -> void:
	await get_tree().create_timer(0.35, true).timeout
	lock._input_text = "034"
	lock._submit()
	await get_tree().create_timer(0.35, true).timeout
	var tablet_open := tablet.visible
	print("BOX_TEST box=%s tablet=%s code_len=%d" % [bool(Game.get_flag("box034_open", false)), tablet_open, int(lock.get("_code_length"))])
	if tablet.visible:
		tablet.close()
	get_tree().quit(0 if bool(Game.get_flag("box034_open", false)) and tablet_open else 1)


func _run_travel_test() -> void:
	await get_tree().create_timer(0.4, true).timeout
	elevator_use()
	await get_tree().process_frame
	var gate_no_map := not floor_panel.visible
	Game.add_item("mapa")
	open_elevator_panel()
	await get_tree().create_timer(0.25, true).timeout
	var panel_map := floor_panel.visible
	var buttons: Array = floor_panel.get("_buttons")
	var dead_8 := bool(buttons[Game.FLOOR_ORDER.find(8)].disabled)
	var eleven_enabled := not bool(buttons[Game.FLOOR_ORDER.find(11)].disabled)
	var before_refuse := current_location
	_on_floor_selected(11)
	await get_tree().create_timer(0.12, true).timeout
	var refused_11 := current_location == before_refuse and int(Game.run.get("floor", 0)) == 0
	floor_panel.close()
	await get_tree().create_timer(0.2, true).timeout
	await _travel_to_floor(-2)
	await get_tree().create_timer(0.9, true).timeout
	var at_lab := current_location == "labirinto" and int(Game.run.get("floor", 0)) == -2
	print("TRAVEL_TEST gate_no_map=%s panel_with_map=%s dead8=%s eleven_enabled=%s refused11=%s lab=%s loc=%s floor=%s pos=%s" % [
		gate_no_map, panel_map, dead_8, eleven_enabled, refused_11, at_lab, current_location,
		int(Game.run.get("floor", 0)), player.global_position,
	])
	await _travel_to_floor(7)
	await get_tree().create_timer(0.9, true).timeout
	var at_7 := current_location == "floor_7" and int(Game.run.get("floor", 0)) == 7
	print("TRAVEL_TEST at7=%s loc=%s floor=%s visited=%s" % [
		at_7, current_location, int(Game.run.get("floor", 0)),
		bool(Game.run.get("floor7_visited", false)),
	])
	await _travel_to_floor(0)
	await get_tree().create_timer(0.9, true).timeout
	var back := current_location == "corredor" and int(Game.run.get("floor", 0)) == 0
	var all_ok := true
	var visits: Array[String] = []
	for f in [1, 2, 3, 4, 5, 6, 9, 10]:
		await _travel_to_floor(f)
		await get_tree().create_timer(0.9, true).timeout
		var expected: String = Game.location_for_floor(f)
		var ok: bool = current_location == expected and int(Game.run.get("floor", 0)) == f and player != null and world != null and player.global_position.length() > 0.1
		if not ok:
			all_ok = false
		visits.append("%d:%s" % [f, "ok" if ok else "FAIL"])
	await _travel_to_floor(0)
	await get_tree().create_timer(0.9, true).timeout
	var back2 := current_location == "corredor" and int(Game.run.get("floor", 0)) == 0
	print("TRAVEL_ALL_TEST ok=%s back=%s visits=%s" % [all_ok, back2, ",".join(visits)])
	print("FLOOR_GATE_TEST blocked3=%s blocked6=%s blocked9=%s blocked10=%s" % [
		_floor_gate_reason(3) != "",
		_floor_gate_reason(6) != "",
		_floor_gate_reason(9) != "",
		_floor_gate_reason(10) != "",
	])
	var gate_ok := _floor_gate_reason(3) != "" and _floor_gate_reason(6) != "" and _floor_gate_reason(9) != "" and _floor_gate_reason(10) != ""
	var gate_flags := {3: "archive_open", 6: "music_box_open", 9: "valves_done", 10: "memory_done"}
	var old_gate_flags := {}
	for gf in gate_flags:
		old_gate_flags[gate_flags[gf]] = Game.get_flag(gate_flags[gf], false)
	var unlock_ok := true
	for gf in gate_flags:
		var gf_int: int = int(gf)
		Game.set_flag(gate_flags[gf], true)
		if _floor_gate_reason(gf_int) != "":
			unlock_ok = false
		Game.set_flag(gate_flags[gf], old_gate_flags[gate_flags[gf]])
		if _floor_gate_reason(gf_int) == "":
			unlock_ok = false
	print("FLOOR_UNLOCK_TEST ok=%s" % unlock_ok)
	var layers_ok := Game.rooms_for(1).has("ESCRITÓRIO") and Game.rooms_for(2).has("ACHADOS E PERDIDOS") and Game.rooms_for(3).has("ARQUIVO MORTO") and Game.rooms_for(4).has("ENFERMARIA") and Game.rooms_for(5).has("CAPELA") and Game.rooms_for(6).has("SALA DE MÁQUINAS") and Game.rooms_for(9).has("QUARTO?") and Game.rooms_for(10).has("CRISÁLIDA")
	print("ROOM_LAYER_TEST ok=%s" % layers_ok)
	var mapping_ok := true
	for f in Game.FLOOR_ORDER:
		if f in [-3, -1, 8, 11]:
			continue
		var loc: String = Game.location_for_floor(f)
		if loc == "" or Game.floor_for_location(loc) != f:
			mapping_ok = false
	print("FLOOR_MAP_TEST ok=%s floors=%d" % [mapping_ok, Game.FLOOR_ORDER.size()])
	print("TRAVEL_TEST back=%s loc=%s floor=%s" % [back, current_location, int(Game.run.get("floor", 0))])
	get_tree().quit(0 if gate_no_map and panel_map and dead_8 and eleven_enabled and refused_11 and at_lab and at_7 and back and mapping_ok and all_ok and back2 and layers_ok and gate_ok and unlock_ok else 1)


func _run_eo_test() -> void:
	await get_tree().create_timer(0.35, true).timeout
	read_ledger()
	await get_tree().create_timer(0.08, true).timeout
	note.close()
	use_ticket_lamp()
	read_ledger()
	await get_tree().create_timer(0.08, true).timeout
	note.close()
	var eo02 := bool(Game.get_flag("eo02_clue", false))
	read_hymn_card()
	await get_tree().create_timer(0.08, true).timeout
	note.close()
	var eo05 := bool(Game.get_flag("eo05_clue", false))
	read_crypto_table()
	await get_tree().create_timer(0.08, true).timeout
	note.close()
	open_crypto_drawer()
	await get_tree().create_timer(0.08, true).timeout
	lock._input_text = "MINERVA"
	lock._submit()
	await get_tree().create_timer(0.10, true).timeout
	note.close()
	var eo06 := bool(Game.get_flag("eo06_solved", false))
	read_house_plan()
	await get_tree().create_timer(0.08, true).timeout
	note.close()
	examine_maquette()
	await get_tree().create_timer(0.08, true).timeout
	note.close()
	play_reverse_tape()
	await get_tree().create_timer(0.08, true).timeout
	note.close()
	var eo04 := bool(Game.get_flag("eo04_solved", false)) and bool(Game.get_flag("eo04_tape", false))
	print("EO_TEST eo02=%s eo04=%s eo05=%s eo06=%s" % [eo02, eo04, eo05, eo06])
	get_tree().quit(0 if eo02 and eo04 and eo05 and eo06 else 1)


func _start_corridor() -> void:
	intro.visible = false
	mode = "game"
	_ensure_player()
	player.set_viewmodel_visible(false)
	_load_location("corredor")
	player.set_cinematic(true)
	if vhs != null:
		vhs.visible = true
	player.set_wake_pose(0.45, -0.62)
	hud.visible = false
	_fade_to(0.0, 0.6)
	Music.play("explore", 2.0)
	await get_tree().create_timer(0.9).timeout
	if player == null:
		return
	var wake := create_tween().set_parallel(true)
	wake.tween_property(player.head, "position:y", 1.58, 3.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	wake.tween_property(player.head, "rotation:x", 0.0, 3.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await wake.finished
	player.set_wake_pose(1.58, 0.0)
	player.set_cinematic(false)
	player.set_viewmodel_visible(true)
	_hud_on()
	_tutorial_maybe_start()
	hud.subtitle("Ainda funciona, velha.", 3.0)
	await get_tree().create_timer(3.2).timeout
	if mode == "game":
		hud.subtitle("...Ótimo.", 2.2)


func _ensure_player() -> void:
	if player != null:
		return
	player = PLAYER.new()
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(player)
	player.night_vision_changed.connect(_on_nv_changed)
	if OS.get_cmdline_user_args().has("--nv"):
		player.set_night_vision(true)
	player.caught.connect(_on_caught)
	player.battery_empty.connect(func() -> void: notify("A bateria da câmera morreu."))
	if mic != null:
		mic.setup(player, threat)
	player.hide_changed.connect(_on_hide_changed)
	player.mic_changed.connect(_on_mic_changed)
	player.scared.connect(_on_player_scared)
	player.focus_changed.connect(_on_focus_changed)
	hud.set_battery(player.battery_ratio())


func _on_hide_changed(is_hidden: bool) -> void:
	if is_hidden:
		notify("ESCONDIDO. C PRENDE A RESPIRAÇÃO. E SAI.")
	else:
		notify("FORA DO ESCONDERIJO.")


func _on_mic_changed(on: bool) -> void:
	if on and mic != null and not mic.enabled:
		# O MicMonitor vai emitir state_changed(no_device); ele decide a
		# mensagem correta e não inventa "MICROFONE LIGADO".
		return
	notify("MICROFONE LIGADO." if on else "MICROFONE DESLIGADO.")
	if hud != null:
		hud.set_mic(on)


func _on_focus_changed(on: bool) -> void:
	notify("FOCO." if on else "FOCO LIBERADO.")
	if hud != null:
		hud.set_focus(on)


## Tutorial das teclas: silenciado em QA/roteiro (story, autoplay, keys,
## hud_objective, light_audit... não podem ver a dica em cima da cena).
func _tutorial_silenced() -> bool:
	if Game.story_bypass or _qa_playtest or _qa_autoplay:
		return true
	if _smoke or _chain or _flow or debug_audit:
		return true
	if _travel_test or _elevator_test or _pause_test or _mission_test or _maze_test:
		return true
	if _debug_ui_mode != "" or _topdown or _devlight:
		return true
	return false


## Remapear teclas em Opções reconstrói o InputMap (SettingsApply.
## apply_keybinds). O cartaz do corredor refaz as letras das tampas para
## continuar mostrando o mapeamento atual; as dicas do HUD leem o InputMap
## a cada passo e acompanham sozinhas.
func _tutorial_refresh_poster() -> void:
	if world == null or not is_instance_valid(world):
		return
	var poster: Node3D = world.find_child("TutorialPoster", true, false) as Node3D
	if poster != null:
		TUTORIAL_POSTER.refresh(poster)


## Começa o tutorial só no corredor inicial, uma vez por jogo novo (flag
## `tutorial_keys_done` na run). O cartaz da parede é a outra metade do tutorial.
func _tutorial_maybe_start() -> void:
	if tutorial == null or current_location != "corredor":
		return
	var done := bool(Game.get_flag("tutorial_keys_done", false))
	if not TUTORIAL_KEYS.should_start(current_location, _tutorial_silenced(), done):
		return
	tutorial.start()


func _hud_on() -> void:
	hud.visible = true
	hud.set_tape("FITA 01")
	hud.set_date("17/12/5912  03:13")
	hud.set_archive("FITA 01  ·  " + Game.key_label("map", "M") + " MAPA  ·  MIC  ·  R REBOBINAR")
	hud.set_mic(false)
	hud.set_floor(Game.current_floor())


# ---------------------------------------------------------------- salas

func _surface_for_location(loc: String) -> String:
	match loc:
		"capela", "escritorio", "quarto":
			return "wood"
		"corredor":
			return "carpet"
		"maquinas", "crisalida":
			return "metal"
		"enfermaria", "achados":
			return "tile"
	return "concrete"


func _load_location(loc: String, entry_from := "", keep_black := false) -> void:
	_clear_ai()
	_threat_calm_time = 4.0   # mundo novo: a trilha reavalia na hora (sem herdar 'chase')
	if player == null:
		_ensure_player()
	if world != null:
		world.queue_free()
		world = null
	world = WORLD.new()
	world.name = "World"
	# main é PROCESS_MODE_ALWAYS (UI/input); o mundo tem de ser PAUSABLE para
	# ESC/pausa e modais congelarem o Drifter e a física de verdade.
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	world.build(loc, self)
	_apply_location_lighting(loc)
	# R8: reverb do ambiente por sala (a superfície dos passos é definida no fim do load)
	Audio.set_room_reverb(loc)
	Audio.set_room_ambience(loc)
	if debug_audit:
		world.audit_report()
		get_tree().quit()
		return
	if _devlight:
		var dl := OmniLight3D.new()
		dl.name = "DevLight"
		dl.light_color = Color(0.90, 0.88, 0.78)
		dl.light_energy = 5.0
		dl.omni_range = 30.0
		dl.omni_attenuation = 1.0
		dl.position = Vector3(43.0, 3.0, 32.0) if loc == "labirinto" else Vector3(0, 2.8, 0)
		world.add_child(dl)
	if _topdown:
		var cam := Camera3D.new()
		cam.position = Vector3(43.0, 24.0, 32.0)
		cam.rotation_degrees = Vector3(-90, 0, 0)
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 56.0
		cam.near = 0.05
		cam.far = 80.0
		cam.current = true
		world.add_child(cam)
	current_location = loc
	# A porta atrás de você some só na chegada pelo elevador (vindo do corredor
	# ou por load direto no labirinto). Ao sair da sala para o labirinto, o
	# elevador fica (é por ele que se troca de andar).
	# Regra do autor (20/12): além disso, o elevador só some se o labirinto em
	# que o jogador está é o andar da missão ativa; em qualquer outro andar
	# (ou sem missão ativa / missão daquele andar já cumprida) ele permanece.
	_elevator_vanish_entry_ok = loc == "labirinto" and (entry_from == "" or entry_from == "corredor")
	_elevator_vanish_armed = _elevator_vanish_entry_ok and _elevator_vanish_allowed()
	# mundo novo: o elevador está de volta (a flag descreve o mundo atual;
	# ao renascer por save/respawn ela pode vir verdadeira de um mundo antigo).
	if bool(Game.get_flag("elevator_disappeared", false)):
		Game.set_flag("elevator_disappeared", false)
	if not visited.has(loc):
		visited.append(loc)
	var mapped_floor: int = Game.set_location(loc)
	if mapped_floor == -99:
		mapped_floor = Game.sync_floor(loc)
	hud.set_floor(mapped_floor)
	_save_if_objective_done()
	var pos: Vector3 = world.spawn_position
	var yaw: float = world.spawn_yaw
	if loc == "labirinto":
		_maze_respawn_from = entry_from
	if loc == "labirinto" and entry_from != "":
		var pose: Dictionary = world.maze_entry_pose(entry_from)
		pos = pose.get("pos", pos)
		yaw = float(pose.get("yaw", 0.0))
	player.teleport(pos, yaw)
	if _debug_nv and player != null:
		player.set_night_vision(true)
	if not keep_black:
		player.set_cinematic(false)
	if _maze_test:
		_run_maze_test()
		return
	if _debug_look != "":
		_apply_debug_look()
	if _debug_open_lift and loc == "corredor" and world != null:
		world.open_elevator()
	# R8: superfície dos passos por sala (madeira/metal/tile/pedra)
	player.set_surface(_surface_for_location(loc))
	_spawn_ai(loc, world.objective, entry_from)
	hud.set_room("ANDAR %s · %s" % [Game.floor_label(mapped_floor), world.title])
	var objective_text := Game.current_objective()
	if objective_text == "" or Game.story_bypass:
		objective_text = world.objective
	hud.set_objective(objective_text, true)
	_save_if_objective_done()
	_discord_sync()
	Music.set_room(loc)
	Music.play("safe" if loc in ["escritorio", "capela"] else ("office" if loc == "arquivo" else "explore"), 1.8)
	if loc == "maquinas":
		Music.play("tension", 1.8)
	if loc == "quarto" or loc == "crisalida":
		Music.play("tension", 1.8)
	if not keep_black:
		_fade_to(0.0, 0.45)


func _run_maze_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var text := FileAccess.get_file_as_string("res://data/labyrinth_layout.json")
	if text == "":
		print("MAZE_TEST no_layout")
		get_tree().quit(2)
		return
	var layout: Dictionary = JSON.parse_string(text)
	var grid: Dictionary = layout["grid"]
	var origin: Array = grid["origin"]
	var cell := float(grid["cell"])
	var routes: Dictionary = layout.get("room_routes", {})
	var state := world.get_world_3d().direct_space_state
	var player_rid := player.get_rid()
	var hits: Array[String] = []
	var rays := 0
	var shape := CapsuleShape3D.new()
	shape.radius = 0.30
	shape.height = 1.70
	for room_id in routes.keys():
		var route: Array = routes[room_id]
		for i in range(route.size() - 1):
			var a: Array = route[i]
			var b: Array = route[i + 1]
			var from := Vector3(float(origin[0]) + float(a[0]) * cell + cell * 0.5, 1.0,
				float(origin[1]) + float(a[1]) * cell + cell * 0.5)
			var to := Vector3(float(origin[0]) + float(b[0]) * cell + cell * 0.5, 1.0,
				float(origin[1]) + float(b[1]) * cell + cell * 0.5)
			var ray := PhysicsRayQueryParameters3D.create(from, to)
			ray.collide_with_areas = false
			ray.exclude = [player_rid]
			var hit := state.intersect_ray(ray)
			rays += 1
			if not hit.is_empty():
				hits.append("%s ray %s->%s" % [room_id, a, b])
			var cap := PhysicsShapeQueryParameters3D.new()
			cap.shape = shape
			cap.transform = Transform3D(Basis(), (from + to) * 0.5)
			cap.collide_with_areas = false
			cap.exclude = [player_rid]
			if not state.intersect_shape(cap, 1).is_empty():
				hits.append("%s capsule %s->%s" % [room_id, a, b])
	var spawn_checks := 0
	for spawn_id in ["corredor", "escritorio", "achados", "capela", "arquivo", "enfermaria", "maquinas"]:
		var spawn_pose: Dictionary = world.maze_entry_pose(spawn_id)
		var spawn_pos: Vector3 = spawn_pose.get("pos", Vector3.ZERO)
		spawn_pos.y = 0.95
		var spawn_query := PhysicsShapeQueryParameters3D.new()
		spawn_query.shape = shape
		spawn_query.transform = Transform3D(Basis(), spawn_pos)
		spawn_query.collide_with_areas = false
		spawn_query.exclude = [player_rid]
		spawn_checks += 1
		if not state.intersect_shape(spawn_query, 1).is_empty():
			hits.append("spawn %s at %s" % [spawn_id, spawn_pos])
	print("MAZE_TEST rays=%d hits=%d spawns=%d" % [rays, hits.size(), spawn_checks])
	for line in hits.slice(0, 24):
		print("MAZE_HIT ", line)
	get_tree().quit(1 if not hits.is_empty() else 0)


func _apply_debug_look() -> void:
	if _debug_look.begins_with("door:"):
		var key := _debug_look.substr(5)
		if world != null:
			for node in world.find_children("hit_door_*", "Area3D", true, false):
				if String(node.name).contains(key):
					var area := node as Area3D
					if area != null:
						var rot := area.global_rotation.y
						var offset := Vector3(0, 0, 2.2).rotated(Vector3.UP, rot)
						player.teleport(Vector3(area.global_position.x + offset.x, 0.05, area.global_position.z + offset.z), rot)
						player.set_pitch(0.10)
						return
		return
	match _debug_look:
		"entry":
			# QA: volta ao ponto de entrada da sala, sem alterar a pose normal do jogador.
			player.teleport(world.spawn_position, world.spawn_yaw)
		"left":
			player.teleport(world.spawn_position, world.spawn_yaw + PI / 2.0)
		"right":
			player.teleport(world.spawn_position, world.spawn_yaw - PI / 2.0)
		"desk":
			if current_location == "escritorio":
				player.teleport(Vector3(0.0, 0.05, 1.55), 0.0)
				player.set_pitch(-0.12)
		"pad":
			if world != null:
				var pad_area := world.find_child("hit_elevator_pad", true, false) as Area3D
				var center: Vector3 = world.elevator_center_point()
				if pad_area != null and center != Vector3.ZERO:
					var stand := Vector3(center.x, 0.05, center.z + 0.28)
					var eye := Vector3(stand.x, 1.55, stand.z)
					var dir := pad_area.global_position - eye
					player.teleport(stand, atan2(-dir.x, -dir.z))
					player.set_pitch(atan2(dir.y, Vector2(dir.x, dir.z).length()))
		"shadow":
			player.teleport(Vector3(67.0, 0.05, 38.2), PI)
			player.set_pitch(-0.02)
		"machines_door":
			if current_location == "enfermaria":
				player.teleport(Vector3(8.15, 0.05, -1.80), -PI / 2.0)
				player.set_pitch(0.0)
		"hide":
			if current_location == "escritorio" and hide_spot != null:
				var hp := hide_spot.global_position
				player.teleport(Vector3(hp.x + 0.15, 0.05, hp.z - 1.35), 0.0)
				player.set_pitch(0.02)
		"phone":
			if current_location == "escritorio":
				player.teleport(Vector3(0.90, 0.05, 1.90), -0.96)
				player.set_pitch(-0.62)
		"door":
			if current_location == "escritorio":
				player.teleport(Vector3(0.0, 0.05, 1.85), PI)
				player.set_pitch(-0.04)
		"cabinet":
			if current_location == "escritorio":
				player.teleport(Vector3(-3.45, 0.05, -0.10), 0.0)
				player.set_pitch(-0.08)
		"door_plate":
			if current_location == "escritorio":
				player.teleport(Vector3(0.0, 0.05, 2.55), PI)
				player.set_pitch(0.62)
		"floor_sign":
			if current_location == "floor_7":
				player.teleport(Vector3(0.0, 0.05, -2.60), 0.0)
				player.set_pitch(0.38)
		"exit":
			player.teleport(Vector3(0.0, 0.05, 2.20), PI)
			player.set_pitch(-0.04)
		"valves":
			if current_location == "maquinas":
				player.teleport(Vector3(-3.80, 0.05, 1.40), 0.0)
				player.set_pitch(0.16)
		"valves_b":
			if current_location == "maquinas":
				player.teleport(Vector3(-1.10, 0.05, 1.20), 0.0)
				player.set_pitch(0.16)
		"valves_wide":
			if current_location == "maquinas":
				player.teleport(Vector3(-3.80, 0.05, 2.40), 0.0)
				player.set_pitch(0.12)
		"boiler1":
			if current_location == "maquinas":
				player.teleport(Vector3(-6.00, 0.05, 0.20), 0.0)
				player.set_pitch(0.10)
		"boiler3":
			if current_location == "maquinas":
				player.teleport(Vector3(5.40, 0.05, 0.20), 0.0)
				player.set_pitch(0.10)
		"boiler_side":
			if current_location == "maquinas":
				player.teleport(Vector3(-8.30, 0.05, -3.80), -PI / 2.0)
				player.set_pitch(0.10)
		"freight":
			if current_location == "maquinas":
				player.teleport(Vector3(0.0, 0.05, -4.20), 0.0)
				player.set_pitch(0.0)
		"panel":
			if current_location == "maquinas":
				player.teleport(Vector3(7.50, 0.05, -1.15), 0.0)
				player.set_pitch(0.16)
		"boiler":
			if current_location == "maquinas":
				player.teleport(Vector3(-2.80, 0.05, 0.20), 0.0)
				player.set_pitch(0.12)
		"catwalk":
			if current_location == "maquinas":
				player.teleport(Vector3(-1.0, 0.05, 4.50), 0.0)
				player.set_pitch(0.18)
		"box13":
			if current_location == "arquivo":
				player.teleport(Vector3(-4.0, 0.05, -1.0), 0.69)
				player.set_pitch(-0.15)
		"map":
			player.teleport(Vector3(-0.3, 0.05, -7.0), PI / 2.0)
		"map_board":
			player.teleport(Vector3(-0.25, 0.05, -7.0), PI / 2.0)
			player.set_pitch(0.0)
		"office_door":
			player.teleport(Vector3(10.5, 0.05, 21.0), PI / 2.0)
			player.set_pitch(0.02)
		"arquivo_door":
			player.teleport(Vector3(75.5, 0.05, 39.0), -PI / 2.0)
			player.set_pitch(0.02)
		"enfermaria_door":
			player.teleport(Vector3(75.5, 0.05, 17.0), -PI / 2.0)
			player.set_pitch(0.02)
		"maquinas_door":
			player.teleport(Vector3(31.0, 0.05, 8.5), 0.0)
			player.set_pitch(0.02)
		"lab_elevator":
			if current_location == "labirinto":
				player.teleport(Vector3(43.0, 0.05, 56.3), PI)
				player.set_pitch(0.02)
		"maint":
			player.teleport(Vector3(-0.8, 0.05, -5.8), -PI / 2.0)
		"maintenance":
			player.teleport(Vector3(0.85, 0.05, -5.8), -PI / 2.0)
			player.set_pitch(0.0)
		"maintenance2":
			player.teleport(Vector3(-0.85, 0.05, -5.8), PI / 2.0)
			player.set_pitch(0.0)
		"ext":
			player.teleport(Vector3(-0.20, 0.05, 4.3), -PI / 2.0)
			player.set_pitch(-0.04)
		"elevator":
			player.teleport(Vector3(0, 0.05, -8.7), 0.0)
		"elevator_near":
			player.teleport(Vector3(0, 0.05, -10.45), 0.0)
		"elevator_oblique":
			if current_location == "corredor":
				player.teleport(Vector3(1.45, 0.05, -9.55), 0.52)
				player.set_pitch(0.02)
		"elevator_pad":
			if current_location == "corredor":
				player.teleport(Vector3(0.0, 0.05, -11.35), 0.0)
				player.set_pitch(-0.02)
		"elevator_cabin":
			if current_location == "corredor":
				player.teleport(Vector3(0.0, 0.05, -11.20), 0.0)
				player.set_pitch(-0.02)
		"elevator_sign":
			player.teleport(Vector3(0, 0.05, -10.20), 0.0)
			player.set_pitch(0.58)
		"hands":
			player.teleport(Vector3(0, 0.05, 4.0), 0.0)
			player.set_pitch(-0.28)
		"table":
			if current_location == "quarto":
				player.teleport(Vector3(0.25, 0.05, 2.75), -0.86)
				player.set_pitch(-0.18)
		"drawer":
			if current_location == "arquivo":
				player.teleport(Vector3(6.0, 0.05, 1.1), -0.83)
				player.set_pitch(-0.25)
		"tape":
			if current_location == "quarto":
				player.teleport(Vector3(1.2, 0.05, 2.2), -0.80)
				player.set_pitch(-0.25)
		"plan":
			if current_location == "quarto":
				player.teleport(Vector3(1.75, 0.05, 2.65), 0.0)
				player.set_pitch(-0.55)
		"box":
			if current_location == "floor_7":
				player.teleport(Vector3(-2.4, 0.05, -0.10), 0.0)
				player.set_pitch(-0.30)


func goto_location(target: String) -> void:
	if target == "":
		return
	var gate := Game.room_gate_reason(target)
	if gate != "":
		notify(gate)
		Audio.play_sfx("door_locked", -10.0)
		return
	_set_modal(false)
	var from := current_location
	# [PROPOSTA] Lote 2: a porta da sala muda de lugar ao SAIR dela. A rotação
	# é determinística (door_seed + sala + nº de saídas) e persiste no save.
	if from != "" and from != target:
		Game.rotate_room_door(from)
	mode = "game"
	_fade_to(1.0, 0.25)
	await get_tree().create_timer(0.27).timeout
	_load_location(target, from)
	if target == "labirinto":
		Music.play("explore", 1.5)


func _clear_game() -> void:
	if _rewind_active:
		_stop_rewind()
	_clear_ai()
	if world != null:
		world.queue_free()
		world = null
	if player != null:
		player.queue_free()
		player = null
	current_location = ""
	visited.clear()
	hud.visible = false
	_set_modal(false)


func _update_creature_occlusion() -> void:
	# R8: parede (layer 1) entre o jogador e o Drifter → sons do Ele abafados
	if ele == null or not is_instance_valid(ele) or player == null:
		Audio.set_occlusion(false)
		return
	var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state if player.is_inside_tree() else null
	if space == null:
		Audio.set_occlusion(false)
		return
	var from: Vector3 = player.global_position + Vector3(0.0, 1.45, 0.0)
	var to: Vector3 = (ele as Node3D).global_position + Vector3(0.0, 1.2, 0.0)
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.collision_mask = 1
	if player is CollisionObject3D:
		q.exclude = [(player as CollisionObject3D).get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	Audio.set_occlusion(not hit.is_empty())


func _clear_ai() -> void:
	Audio.set_occlusion(false)
	if player != null and is_instance_valid(player) and player.hidden:
		player.exit_hide()
	if hide_spot != null and is_instance_valid(hide_spot):
		hide_spot.queue_free()
	hide_spot = null
	if ele != null and is_instance_valid(ele):
		ele.queue_free()
	ele = null


func _spawn_ai(loc: String, objective := "", entry_from := "") -> void:
	if debug_noai or debug_audit or debug_noprops or _debug_look == "desk":
		return
	if world == null or player == null or story == null:
		return
	# Regra da build privada: Ele só existe no labirinto, nunca nas salas.
	if loc != "labirinto":
		return
	# Quem decide o quê/onde é a tabela de roteiro; nenhum sorteio aqui.
	story.notify_location(loc, objective)
	# Regra do jogo: no labirinto de um andar ele NÃO caça assim que o jogador
	# chega pelo elevador — só depois de o jogador entrar na sala do andar e
	# sair dela (entry_from = id da sala). O B2 (andar -2, sem sala) caça como antes.
	if ele != null and is_instance_valid(ele):
		var from_room := entry_from != "" and entry_from != "corredor"
		if not from_room and int(Game.run.get("maze_floor", -2)) != -2:
			ele.set_dormant()


func _on_progress_changed() -> void:
	if hud == null:
		return
	var text := Game.current_objective()
	if text == "" and world != null and is_instance_valid(world) and mode == "game":
		text = str(world.objective)   # andar 7 / fim da cadeia: o objetivo é o da sala
	hud.set_objective(text)


func _drifter_unlocked() -> bool:
	return Game.story_bypass or bool(Game.get_flag("office_note_read", false))


func chrysalis_door_use() -> void:
	Audio.play_sfx("door_locked", -12.0)
	notify("A porta está trancada. Ela fechou atrás de você.")


func _on_story_event(event: Dictionary) -> void:
	var action := str(event.get("action", ""))
	var payload: Dictionary = event.get("payload", {})
	# C3 — a Capela é ABRIGO REAL: o Ele não entra, não é teleportado nem ativado aqui.
	if current_location == "capela" and action in ["enemy_spawn", "enemy_activate", "enemy_teleport"]:
		return
	match action:
		"enemy_spawn":
			# Primeira aparição: só depois de o jogador entrar no Escritório e
			# concluir o objetivo de lá (office_note_read). Antes disso, não existe.
			if not _drifter_unlocked():
				return
			_spawn_ele(payload)
		"enemy_activate":
			if not _drifter_unlocked():
				return
			if ele != null and is_instance_valid(ele):
				ele.activate(str(payload.get("mode", "patrol")))
		"enemy_dormant":
			if ele != null and is_instance_valid(ele):
				ele.set_dormant()
		"enemy_teleport":
			if ele != null and is_instance_valid(ele) and world != null:
				ele.teleport(world.spawn_position + _payload_vec(payload, "position", Vector3.ZERO), float(payload.get("yaw", 0.0)))
		"noise":
			if world != null:
				threat.emit_noise(world.spawn_position + _payload_vec(payload, "position", Vector3.ZERO), float(payload.get("loudness", 0.7)))
		"subtitle":
			notify(str(payload.get("text", "")))
		"flag":
			Game.set_flag(str(payload.get("key", event.get("id", "story"))), true)
		"clear_enemy":
			_clear_ai()


func _spawn_ele(payload: Dictionary) -> void:
	if ele != null or hide_spot != null or world == null or player == null:
		return
	var base: Vector3 = world.spawn_position
	var off := _payload_vec(payload, "offset", Vector3(1.7, 0.0, -2.2))
	var hide_off := _payload_vec(payload, "hide_offset", Vector3(-1.7, 0.0, 0.4))
	var exit_off := _payload_vec(payload, "hide_exit_offset", Vector3(-1.0, 0.0, -0.9))
	var spawn_hide := bool(payload.get("spawn_hide", true))
	if spawn_hide:
		hide_spot = HIDE_SCRIPT.new()
		hide_spot.name = "HideSpot"
		hide_spot.position = base + hide_off
		world.add_child(hide_spot)
		hide_spot.setup(player, hide_spot.global_position, base + exit_off, float(payload.get("hide_exit_yaw", 0.0)))
	ele = ELE_SCRIPT.new()
	ele.name = "ElePresence"
	ele.position = base + off
	ele.rotation.y = 0.0
	ele.visible = false  # só aparece quando sai de DORMANT
	world.add_child(ele)
	ele.setup(player, threat)
	var cfg: Variant = payload.get("config", {})
	if cfg is Dictionary and not (cfg as Dictionary).is_empty():
		ele.configure(cfg)


func _payload_vec(payload: Dictionary, key: String, fallback: Vector3) -> Vector3:
	var raw: Variant = payload.get(key, [])
	if raw is Array and (raw as Array).size() == 3:
		var arr: Array = raw
		return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))
	return fallback


func _on_mic_state(available: bool, _is_enabled: bool, reason: String) -> void:
	if available:
		return
	if player != null and is_instance_valid(player):
		player.mic_on = false
	if hud != null:
		hud.set_mic(false)
	if reason == "no_device":
		notify("MICROFONE INDISPONÍVEL — SEM DISPOSITIVO/PERMISSÃO.")


func _on_player_scared(_strength: float) -> void:
	notify("ELE SENTIU VOCÊ.")


# ---------------------------------------------------------------- modais

func _set_modal(on: bool) -> void:
	_modal = on
	get_tree().paused = on
	if player != null and is_instance_valid(player):
		player.set_cinematic(on and player.visible)


func _on_modal_closed() -> void:
	if note.visible:
		return
	_set_modal(false)
	hud.visible = mode == "game"
	Input.mouse_mode = Game.capture_mode() if mode == "game" else Input.MOUSE_MODE_VISIBLE
	_esc_block_until = Time.get_ticks_msec() + 160


func _enter_archive_after_note() -> void:
	if current_location == "labirinto":
		goto_location("arquivo")


func _show_note(note_title: String, body: String, meta := "ARQUIVO CONFIDENCIAL  ·  T.U.R.") -> void:
	# Papel com design próprio: mostra O PAPEL (zoom na imagem do documento), no
	# lugar de uma folha de texto explicando o objeto. Só cai no leitor de notas
	# o que não tem design (ex.: a tela do desktop; coisas que não são papel).
	var design := AsFitasDocs.design_for_title(note_title)
	if design != "" and ResourceLoader.exists(design):
		_set_modal(true)
		hud.visible = false
		zoom.closed.connect(_on_modal_closed, CONNECT_ONE_SHOT)
		zoom.open(design, note_title, meta)
		return
	_set_modal(true)
	hud.visible = false
	note.closed.connect(_on_modal_closed, CONNECT_ONE_SHOT)
	note.open(note_title, body, meta)


## Decisão 1-A: "voltar ao último ponto" na pausa usa o rebobinar existente
## (mesmo caminho e mesmo destino da morte: _rebobinar_fita recarrega a sala
## do último save — a22). A pausa já se fechou antes do sinal.
func _on_pause_rewind() -> void:
	if mode != "game":
		return
	_esc_block_until = Time.get_ticks_msec() + 250
	_rebobinar_fita()


func _on_pause_resumed() -> void:
	_set_modal(false)
	if mode == "game":
		hud.visible = true
		Input.mouse_mode = Game.capture_mode()
	_esc_block_until = Time.get_ticks_msec() + 160


func _on_map_closed() -> void:
	_set_modal(false)
	if mode == "game":
		hud.visible = true
		Input.mouse_mode = Game.capture_mode()
	_esc_block_until = Time.get_ticks_msec() + 160


func toggle_pause() -> void:
	if mode != "game" or _modal:
		return
	_set_modal(true)
	hud.visible = false
	pause.set_time(Game.playtime_text())
	pause.open()


func toggle_map() -> void:
	if mode != "game" or _modal:
		return
	if not Game.has_item("mapa"):
		notify("Você ainda não tem um mapa.")
		return
	_set_modal(true)
	hud.visible = false
	map.open(current_location, visited, Game.current_objective())


## O jogador pode abrir o inventário SEMPRE (durante o jogo, mesmo com um
## modal aberto: ele fecha o modal e abre o inventário). Bloqueado só na
## cutscene do final, na morte e na escolha da Crisálida.
func toggle_inventory() -> void:
	if mode != "game" or _ending_cutscene_on or _death_choice_open:
		return
	if choice != null and choice.visible:
		return
	if inventory != null and inventory.visible:
		inventory.close()
		return
	if _modal:
		_close_gameplay_modals()
	_set_modal(true)
	hud.visible = false
	inventory.open(Game.run.get("inventory", []))


## C6/CS15 — overlay found-footage do slide da parede do Quarto? (não bloqueia
## input; fecha sozinho em 4,2 s). Chamado por world_builder._open_secret_wall.
func play_cs15_overlay() -> void:
	if wall_cutscene == null or not is_instance_valid(wall_cutscene):
		return
	wall_cutscene.open()


## C6/CS14 — overlay da polaroid revelada (8 s, pula com qualquer tecla).
func play_photo_cutscene() -> void:
	if mode != "game" or _ending_cutscene_on or _death_choice_open:
		return
	if not bool(Game.get_flag("camara_revelada", false)):
		notify("A bandeja ainda está vazia. A imagem precisa ser revelada primeiro.")
		return
	if photo_cutscene == null or photo_cutscene.is_active():
		return
	if _modal:
		_close_gameplay_modals()
	_set_modal(true)
	hud.visible = false
	photo_cutscene.open()


func _on_photo_cutscene_finished() -> void:
	_set_modal(false)
	if mode == "game":
		hud.visible = true
		Input.mouse_mode = Game.capture_mode()
	_esc_block_until = Time.get_ticks_msec() + 160


## C7 — VCR do Arquivo: abre o player da FITA 01 picotada (7 trechos).
func open_fita01_player() -> void:
	if mode != "game" or _ending_cutscene_on or _death_choice_open:
		return
	if choice != null and choice.visible:
		return
	if tape_player != null and tape_player.is_active():
		tape_player.close()
		return
	if inventory != null and inventory.visible:
		inventory.close()
	if map != null and map.is_active():
		map.close()
	if tablet != null and tablet.visible:
		tablet.close()
	if journal != null and journal.is_active():
		journal.close()
	if _modal:
		_close_gameplay_modals()
	_set_modal(true)
	hud.visible = false
	tape_player.open()


## C1 — Diário de missões (J): pergunta, pistas e suspeitas por descoberta.
## Pode abrir durante o jogo e de dentro de outro modal (fecha o modal antes).
func toggle_journal() -> void:
	if mode != "game" or _ending_cutscene_on or _death_choice_open:
		return
	if choice != null and choice.visible:
		return
	if journal != null and journal.visible:
		journal.close()
		return
	if inventory != null and inventory.visible:
		inventory.close()
	if map != null and map.is_active():
		map.close()
	if tablet != null and tablet.visible:
		tablet.close()
	if _modal:
		_close_gameplay_modals()
	_set_modal(true)
	hud.visible = false
	journal.open()


## Item usado dentro do inventário ([E]/botão): cada item interagível resolve
## aqui. Papéis recolhidos abrem o design via zoom; planta/tabete/etc. abrem a
## própria tela.
func _on_inventory_item_used(item_id: String) -> void:
	var id := str(item_id)
	if id == "":
		return
	if not Game.has_item(id):
		return
	if id.begins_with("doc_"):
		var doc_id := id.trim_prefix("doc_")
		inventory.close()
		read_doc(doc_id)
		return
	match id:
		"mapa":
			inventory.close()
			toggle_map()
		"tablet":
			inventory.close()
			open_tablet()
		"cartao_hino":
			inventory.close()
			_show_note("CARTÃO DE HINO — FRENTE E VERSO", "AGALEON → PIEDADE → PERDIÇÃO.\n\nAcender nesta ordem. A terceira palavra abre a boca do Arquivo.\n\nNo verso, o selo de Agaleon com quatro símbolos:\n\nTriângulo = Agaleon.\nOlho fechado = Piedade.\nBoca aberta = Perdição.\nMão virada = o que fica.", "ARQUIVO MORTO  ·  ARMÁRIO")
		"missal":
			inventory.close()
			read_missal()
		"diagrama_valvulas":
			inventory.close()
			_show_note("DIAGRAMA DAS VÁLVULAS", "Um desenho técnico do painel das máquinas.\n\nAs três válvulas estão numeradas, mas a ordem escrita a lápis por cima é: FECHE A VÁLVULA: C → A → B.", "MÁQUINAS  ·  PAINEL")
		"cifra_arquivista":
			inventory.close()
			_show_note("CIFRA — MINERVA", "A cifra decifrada na gaveta do arquivo: PERDICAO.\n\nA terceira palavra da oração.", "ARQUIVO MORTO  ·  GAVETA")
		"recibo_jerico":
			inventory.close()
			read_doc("recibo_jerico")
		"caderno_achados":
			inventory.close()
			_show_note("CADERNO DE TRANSFERÊNCIAS", "Chave do armário do Dr. Linus — recebida em 12/07; transferida para o Arquivo Morto, caixa 13.\n\nA porta do Arquivo abre com a terceira palavra da oração de Agaleon.", "ARQUIVO MORTO  ·  GAVETA")
		"foto_polaroid":
			inventory.close()
			_show_note("POLAROID — A ÚLTIMA", "Cinco pessoas diante da estação. Oribela no canto, sorrindo. No verso, a caneta: “A ÚLTIMA — ANTES”.", "ESCRITÓRIO  ·  ARMÁRIO")
		_:
			notify("Não há onde usar isso agora.")


## Papel recolhido: soma ao inventário e some do mundo (mesa/parede).
func _take_paper(doc_id: String) -> void:
	var item := "doc_" + doc_id
	if Game.has_item(item):
		return
	Game.add_item(item)
	if world != null and world.has_method("take_doc"):
		world.call("take_doc", doc_id)


func open_tablet() -> void:
	if mode != "game" or _modal:
		return
	_set_modal(true)
	hud.visible = false
	tablet.open()


func _on_tablet_stored() -> void:
	Game.add_item("tablet")
	Game.set_flag("tablet_taken", true)
	notify("O tablet foi guardado. A tela ainda está quente.")


func notify(text: String) -> void:
	if hud != null:
		hud.subtitle(text, 4.5)
	print("[ASFITAS] ", text)


func has_item(id: String) -> bool:
	return Game.has_item(id)


func read_ledger() -> void:
	if bool(Game.get_flag("eo02_front", false)):
		if not bool(Game.get_flag("eo02_lamp", false)):
			notify("A lanterna de mesa está apagada. Acenda antes de tentar ler o verso.")
			return
		Game.set_flag("eo02_clue", true)
		_show_note("TÍQUETE A-0417 — VERSO", """Você vira o tíquete e encosta o papel no vidro da lanterna de mesa. A luz atravessa a fibra.

A grafite aparece no avesso, ainda invertida:

SAMOHT

A dobra esconde o começo do nome. O resto do balcão está vazio. A lanterna continua quente.""", "ACHADOS E PERDIDOS  ·  BALCÃO")
		return
	Game.set_flag("seen_ticket_a0417", true)
	Game.set_flag("eo02_front", true)
	_show_note("CADERNO DE REGISTRO", """Tíquetes de Achados e Perdidos. As datas estão borradas, mas as séries não.

A-0417 — 17/04/5863. Nome coberto pela dobra.
B-1123 — data ilegível; o nome foi apagado.
C-0091 — etiqueta rasgada; não dá para ler o nome.

O verso do A-0417 está escrito ao contrário. Há uma lanterna de mesa no balcão, ao lado do caderno. A luz pode revelar a grafite.

A gaveta ao lado tem um cadeado de quatro dígitos. O adesivo diz MMDD.""", "ACHADOS E PERDIDOS  ·  BALCÃO")


func use_ticket_lamp() -> void:
	Game.set_flag("eo02_lamp", true)
	Audio.play_sfx("switch", -12.0)
	notify("A lanterna de mesa acende.")


func read_hymn_card() -> void:
	Game.set_flag("eo05_clue", true)
	_show_note("CARTÃO DE HINO — FRENTE E VERSO", """FRENTE:
AGALEON → PIEDADE → PERDIÇÃO.
Acender nesta ordem. A terceira palavra abre a boca do Arquivo.

VERSO:
O selo de Agaleon tem quatro símbolos.
Triângulo = Agaleon.
Olho fechado = Piedade.
Boca aberta = Perdição.
Mão virada = o que fica.

A carta do confessionário usa a mesma legenda. Compare os símbolos antes de concluir.""", "CAPELA  ·  ALTAR")


func read_crypto_table() -> void:
	Game.set_flag("saw_crypto_table", true)
	_show_note("MANUAL DE CRIPTOGRAFIA", """Tabela de Vigenère — exemplo de campo.

Chave: AGALEON.
Texto: POEOERR.

A nota amarela do Escritório está cifrada assim: as sete letras POEOERR, letra por letra, contra a chave AGALEON.

A tabela não resolve a nota por você: a primeira palavra da oração é a chave e a foto do peixe dá o ano.""", "ARQUIVO MORTO  ·  MESA DE LEITURA")


func open_crypto_drawer() -> void:
	if bool(Game.get_flag("eo06_solved", false)):
		notify("A gaveta está aberta.")
		return
	lock_context = "crypto"
	_set_modal(true)
	hud.visible = false
	lock.open_text("GAVETA DO ARQUIVISTA", "A palavra decifrada. O manual e as quatro conclusões são a chave.", "MINERVA", 3)


func crypto_wheels_unlocked() -> void:
	# R5: discos físicos formaram MINERVA — mesma via do teclado de texto
	if bool(Game.get_flag("eo06_solved", false)):
		return
	lock_context = "crypto"
	_on_lock_accepted("MINERVA")


func read_house_plan() -> void:
	Game.set_flag("eo04_plan", true)
	_show_note("PLANTA DA CASA", """A casa de madeira mede 9,2 m por 5,6 m. Quatro janelas: duas na sala, uma na cozinha, uma no quarto.

A cozinha e a sala não têm porta entre si; o quarto tem. Na parede sul, há uma porta que a maquete não mostra.

A maquete sobre a mesa está na escala 1:50. O papel está úmido e cheira a serragem.""", "QUARTO?  ·  MESA DE APOIO")


func examine_maquette() -> void:
	if not bool(Game.get_flag("eo04_plan", false)):
		notify("A maquete tem uma parede a menos que a planta.")
		return
	Game.set_flag("eo04_solved", true)
	# a parede falsa se abre: a fita reversa (que estava escondida dentro da
	# maquete) passa a aceitar "OUVIR A FITA REVERSA" e a maquete sai da frente
	# (as duas áreas ficam uma sobre a outra; só uma pode responder ao E)
	if world != null and is_instance_valid(world):
		world.set_prompt("maquete", "MEDIR A MAQUETE", false)
		world.set_prompt("reverse_tape", "OUVIR A FITA REVERSA", true)
		if world.has_method("show_maquette_ruler"):
			world.call("show_maquette_ruler")
	_show_note("MAQUETE — ESCALA 1:50", """Você mede a maquete com a régua de papel.

18,4 cm × 11,2 cm. Em 1:50, isso dá 9,2 m × 5,6 m — a mesma casa da planta.

A maquete tem três janelas visíveis; a planta tem quatro. A quarta está atrás da parede sul, que tem uma junta fina e não combina com as outras. A parede é falsa.

Atrás dela, uma fita cassete gira ao contrário. O áudio, invertido, diz: “Eu construí isso.”""", "QUARTO?  ·  MAQUETE")


func play_reverse_tape() -> void:
	if not bool(Game.get_flag("eo04_solved", false)):
		notify("A fita está presa atrás da parede falsa.")
		return
	Game.set_flag("eo04_tape", true)
	_show_note("FITA REVERSA", """A fita gira ao contrário. A voz do Carlito, gravada de dentro da casa, se desenrola:

“Eu construí isso. Eu construí isso. Eu construí isso.”

A última repetição é mais nova. A fita continua girando depois que você solta o botão.""", "QUARTO?  ·  PAREDE FALSA")



func read_archive_docs() -> void:
	_show_note("ARQUIVO MORTO — DOCUMENTOS", """FICHA C-13: “Nome: Carlito Pascoal. Idade: 34. Função: guia. Estado: cooperativo. Memória recente: 87% intacta. Observação: ele não se lembra de Oribela nem de Jericó. Manter assim.”

FICHA C-12: “Nome: Oribela Narciso. Idade: 24. Entrada: 5874. Função: Estudante. Estado: estável. Observação: ela ainda chama por Carlito. Não deixar os dois no mesmo corredor.”

LOG DO LINUS: “[CRIPTOGRAFADO]”

MEMORANDO T.U.R.: “EXPEDIÇÃO DE RECUPERAÇÃO. Objetivo: reconhecimento do Nível -3. Pagamento: 45 dias.”""", "ARQUIVO MORTO  ·  MESA DE LEITURA")


func read_subject_file(code: String) -> void:
	if code == "C-13":
		_show_note("FICHA C-13", """PASCOAL, CARLITO.
Idade: 34. Função: guia. Estado: cooperativo.
Memória recente: 87% intacta.
Remorso: sim.
Observação: Clama por Desi às vezes.""", "ARQUIVO MORTO  ·  FICHA")
	else:
		_show_note("FICHA C-12", """NARCISO, ORIBELA.
Idade: 24. Entrada: 5874. Função: Estudante. Estado: estável.
Observação: ela ainda chama por Carlito. Não deixar os dois no mesmo corredor.""", "ARQUIVO MORTO  ·  FICHA")


func play_archive_tape() -> void:
	Audio.play_sfx("vhs_insert", -10.0)
	if Game.has_item("fita_cassete_oribela"):
		_show_note("TOCADOR DE FITAS", """A fita da Oribela gira.

“POR FAVOR, VOLTA. POR FAVOR. NÃO ME DEIXA SOZINHA.”""", "ARQUIVO MORTO  ·  VHS")
	elif Game.has_item("fita_02"):
		_show_note("TOCADOR DE FITAS", """A fita FITA 02 — O. NARCISO não deve ser reproduzida.

Você insere mesmo assim. A tela mostra a Oribela de costas, parada embaixo de um céu pintado.

“Carlito, eu confiei nos seus vídeos.”""", "ARQUIVO MORTO  ·  VHS")
	elif Game.has_item("fita_vhs_sem_etiqueta"):
		_show_note("TOCADOR DE FITAS", """A fita sem etiqueta gira. A imagem treme, sem foco: a casa de madeira, de dia, e ninguém na porta.

A voz de fora do quadro é a do Dr. Linus: “Antes da última. Esta não vai para o Arquivo.”

A câmera dá a volta no quintal e para em Carlito, de frente para a parede sul. O Dr. Linus pergunta: “Está vendo a porta?” Carlito responde que não. A fita acaba aí.""", "ARQUIVO MORTO  ·  VHS")
	else:
		notify("O tocador está vazio.")


# ---------------------------------------------------------------- interações do mundo

func take_map() -> void:
	if Game.has_item("mapa"):
		toggle_map()
		return
	Game.add_item("mapa")
	Game.run["elevator_unlocked"] = true
	_save_if_objective_done()
	Game.set_flag("map_taken", true)
	if world != null:
		world.hide_map_board()
		world.set_prompt("elevator", "CHAMAR ELEVADOR", true)
		world.set_prompt("elevator_panel", "APERTAR O PAINEL", true)
		world.set_prompt("elevator_pad", "USAR O PAINEL INTERNO", true)
	Audio.play_sfx("map_paper", -6.0)
	notify("Mapa de arquivo. Escala de merda, mas dá pra ler.")
	Music.play("tension", 1.4)
	player.set_cinematic(true)
	hud.visible = false
	# Corte de câmera para o elevador: o jogador fica onde está; a câmera
	# temporária mostra as portas abrindo e depois devolve a câmera do player.
	_start_cinematic_camera(Vector3(1.30, 1.82, -9.20), Vector3(0, 1.25, -12.0), 58.0)
	await get_tree().create_timer(0.35).timeout
	if world != null:
		world.open_elevator()
	await get_tree().create_timer(1.85).timeout
	_end_cinematic_camera()
	player.set_cinematic(false)
	hud.visible = true
	Input.mouse_mode = Game.capture_mode()
	notify("As portas abriram.")


func _start_cinematic_camera(pos: Vector3, target: Vector3, fov := 58.0) -> Camera3D:
	_end_cinematic_camera()
	_cine_camera = Camera3D.new()
	_cine_camera.name = "CinematicCamera"
	_cine_camera.fov = fov
	_cine_camera.near = 0.05
	_cine_camera.far = 90.0
	if world != null:
		world.add_child(_cine_camera)
	else:
		add_child(_cine_camera)
	_cine_camera.global_position = pos
	_cine_camera.look_at(target, Vector3.UP)
	_cine_camera.make_current()
	return _cine_camera


func show_camera(pos: Vector3, target: Vector3, duration := 2.0, fov := 58.0) -> void:
	# Corte de câmara reutilizável: mostra outro ponto do mapa sem mover
	# o jogador. A posição/yaw do jogador é guardada e restaurada no fim.
	if player == null:
		return
	var saved_pos := player.global_position
	var saved_yaw := player.rotation.y
	var was_cinematic := player.cinematic
	player.set_cinematic(true)
	_start_cinematic_camera(pos, target, fov)
	await get_tree().create_timer(maxf(0.1, duration)).timeout
	_end_cinematic_camera()
	player.teleport(saved_pos, saved_yaw)
	player.set_cinematic(was_cinematic)


func _run_camera_test() -> void:
	await get_tree().create_timer(0.5, true).timeout
	var before_pos := player.global_position
	var before_yaw := player.rotation.y
	var before_cine := player.cinematic
	await show_camera(Vector3(1.5, 1.8, -9.2), Vector3(0, 1.2, -12.0), 0.55, 58.0)
	await get_tree().create_timer(0.1, true).timeout
	var after_pos := player.global_position
	var after_yaw := player.rotation.y
	var restored := player.cinematic == before_cine
	var pos_ok := before_pos.distance_to(after_pos) < 0.001
	var yaw_ok := absf(wrapf(before_yaw - after_yaw, -PI, PI)) < 0.001
	var camera_ok := _cine_camera == null
	print("CAMERA_TEST pos_saved=%s yaw_saved=%s cinematic_restored=%s cine_null=%s" % [pos_ok, yaw_ok, restored, camera_ok])
	get_tree().quit(0 if pos_ok and yaw_ok and restored and camera_ok else 1)


func _run_doors_test() -> void:
	await get_tree().create_timer(0.5, true).timeout
	var doors := world.find_children("hit_door_*", "Area3D", true, false)
	var passed := 0
	for node in doors:
		var area := node as Area3D
		if area == null:
			continue
		var data: Dictionary = area.get_meta("interaction", {})
		var prompt := str(data.get("prompt", ""))
		var rot := area.global_rotation.y
		var live := ""
		var used_side := 0.0
		# A porta de entrada pode ter a área virada para o lado do corredor;
		# testar as duas faces evita classificar como falha um problema de pose.
		for side in [1.0, -1.0]:
			var offset := Vector3(0, 0, 1.2 * side).rotated(Vector3.UP, rot)
			player.current_prompt = ""
			player.teleport(Vector3(area.global_position.x + offset.x, 0.05, area.global_position.z + offset.z), rot if side > 0.0 else rot + PI)
			player.set_pitch(0.0)
			await get_tree().physics_frame
			await get_tree().physics_frame
			live = player.current_prompt
			if live != "" and (prompt == "" or live.contains(prompt)):
				used_side = side
				break
		var ok := live != "" and (prompt == "" or live.contains(prompt))
		if ok:
			passed += 1
		print("DOOR_TEST name=%s ok=%s side=%s prompt=%s live=%s" % [area.name, ok, used_side, prompt, live])
	print("DOORS_TEST total=%d passed=%d" % [doors.size(), passed])
	# O labirinto tem 6 portas de sala; a Enfermaria passou a ter 2 saídas
	# (labirinto + máquinas). O contrato é todas as portas da sala responderem.
	var expected := 2 if current_location == "enfermaria" else 6
	get_tree().quit(0 if passed == doors.size() and doors.size() == expected else 1)


func _run_doors_rot_test() -> void:
	await get_tree().create_timer(0.4, true).timeout
	var rooms := ["escritorio", "achados", "capela", "arquivo", "enfermaria", "maquinas"]
	var before := {}
	for rid in rooms:
		before[rid] = Game.door_slot(rid)
	var rotated := 0
	for rid in rooms:
		var old_idx := Game.door_slot_index(rid)
		var new_idx := Game.rotate_room_door(rid)
		if new_idx != old_idx:
			rotated += 1
	_save_if_objective_done()
	var saved := {}
	for rid in rooms:
		saved[rid] = Game.door_slot_index(rid)
	var loaded := Game.load_run()
	var persisted := loaded
	for rid in rooms:
		if Game.door_slot_index(rid) != int(saved[rid]):
			persisted = false
	Game.story_bypass = true
	_load_location("labirinto")
	await get_tree().create_timer(0.4, true).timeout
	var moved := 0
	var at_slot := 0
	for rid in rooms:
		var area := world.find_child("hit_door_%s_*" % rid, true, false) as Area3D
		if area == null:
			continue
		var slot := Game.door_slot(rid)
		if slot != before[rid]:
			moved += 1
		if absf(area.global_position.x - slot.x) < 0.6 and absf(area.global_position.z - slot.y) < 0.6:
			at_slot += 1
	var doors := world.find_children("hit_door_*", "Area3D", true, false)
	var passed := 0
	for node in doors:
		var area2 := node as Area3D
		if area2 == null:
			continue
		var data: Dictionary = area2.get_meta("interaction", {})
		var prompt := str(data.get("prompt", ""))
		var rot := area2.global_rotation.y
		var live := ""
		for side in [1.0, -1.0]:
			var offset := Vector3(0, 0, 1.2 * side).rotated(Vector3.UP, rot)
			player.current_prompt = ""
			player.teleport(Vector3(area2.global_position.x + offset.x, 0.05, area2.global_position.z + offset.z), rot if side > 0.0 else rot + PI)
			player.set_pitch(0.0)
			await get_tree().physics_frame
			await get_tree().physics_frame
			live = player.current_prompt
			if live != "" and live.contains(prompt):
				break
		if live != "" and live.contains(prompt):
			passed += 1
	var ok := rotated == rooms.size() and moved == rooms.size() and at_slot == rooms.size() and persisted and passed == doors.size() and doors.size() == 6
	print("DOORS_ROT_TEST rotated=%d/%d moved=%d/%d at_slot=%d/%d persisted=%s prompts=%d/%d" % [
		rotated, rooms.size(), moved, rooms.size(), at_slot, rooms.size(), persisted, passed, doors.size(),
	])
	get_tree().quit(0 if ok else 1)


func _run_call_test() -> void:
	await get_tree().create_timer(0.5, true).timeout
	Game.add_item("mapa")
	Game.run["floor"] = 0
	Game.run["elevator_floor"] = -2
	var before_panel := floor_panel.visible
	await elevator_use()
	await get_tree().create_timer(2.0, true).timeout
	var lift_floor := int(Game.run.get("elevator_floor", -99))
	var lift_open := bool(world.get("_elevator_open"))
	var area := world.find_child("hit_elevator", true, false) as Area3D
	var prompt := ""
	var prompt_enabled := true
	if area != null:
		var data: Dictionary = area.get_meta("interaction", {})
		prompt = str(data.get("prompt", ""))
		prompt_enabled = bool(data.get("enabled", true))
	var after_panel := floor_panel.visible
	# Chamar de novo no mesmo andar não pode abrir o seletor de andar.
	elevator_use()
	await get_tree().create_timer(0.2, true).timeout
	var again_panel := floor_panel.visible
	var pad_area := world.find_child("hit_elevator_pad", true, false) as Area3D
	var pad_enabled := false
	if pad_area != null:
		pad_enabled = bool((pad_area.get_meta("interaction", {}) as Dictionary).get("enabled", false))
	print("CALL_TEST lift_floor=%d open=%s prompt=%s prompt_enabled=%s panel_before=%s panel_after=%s panel_again=%s pad_enabled=%s" % [
		lift_floor, lift_open, prompt, prompt_enabled, before_panel, after_panel, again_panel, pad_enabled])
	get_tree().quit(0 if lift_floor == 0 and lift_open and not prompt_enabled and not before_panel and not after_panel and not again_panel and pad_enabled else 1)


func _run_map_open_test() -> void:
	await get_tree().create_timer(0.5, true).timeout
	Game.add_item("mapa")
	toggle_map()
	await get_tree().create_timer(0.3, true).timeout
	print("MAP_OPEN active=%s layer=%s player_floor=%s" % [
		map.is_active(), int(map.get("_layer_floor")), int(map.get("_player_floor"))])


func _kill_cine_tween() -> void:
	if _cine_tw != null and _cine_tw.is_valid():
		_cine_tw.kill()
	_cine_tw = null


func _end_cinematic_camera() -> void:
	_kill_cine_tween()
	if _cine_camera != null and is_instance_valid(_cine_camera):
		_cine_camera.queue_free()
	_cine_camera = null
	if player != null and player.camera != null:
		player.camera.make_current()


func open_box_034() -> void:
	if Game.has_item("tablet") or bool(Game.get_flag("box034_open", false)):
		notify("A caixa já foi aberta. O tablet não está mais aqui.")
		return
	lock_context = "box034"
	_set_modal(true)
	hud.visible = false
	lock.open_keypad(
		"CAIXA 034 — DEPÓSITO 7",
		"Três dígitos. O áudio do arquivo separou o andar do fecho; aqui só o fecho importa.",
		"034",
		3,
		3
	)


func elevator_use() -> void:
	if mode != "game" or _modal:
		return
	if not Game.has_item("mapa"):
		elevator_dead()
		return
	var here := Game.current_floor()
	var default_lift := -2 if here == 0 else here
	var lift_floor := int(Game.run.get("elevator_floor", default_lift))
	if lift_floor == here:
		if world != null:
			world.open_elevator()
			world.set_prompt("elevator", "ELEVADOR JÁ ESTÁ AQUI", false)
			world.set_prompt("elevator_panel", "ELEVADOR JÁ ESTÁ AQUI", false)
			world.set_prompt("elevator_pad", "USAR O PAINEL INTERNO", true)
		notify("O elevador já está neste andar. Entre e use o painel interno.")
		return
	if _elevator_calling:
		return
	_elevator_calling = true
	if player != null:
		player.set_cinematic(true)
	hud.visible = false
	Audio.play_sfx("elevator_arrive", -14.0)
	notify("O elevador está vindo. Aguarde as portas.")
	await get_tree().create_timer(1.65).timeout
	Game.run["elevator_floor"] = here
	_save_if_objective_done()
	if world != null:
		world.open_elevator()
		world.set_prompt("elevator", "ELEVADOR JÁ ESTÁ AQUI", false)
		world.set_prompt("elevator_panel", "ELEVADOR JÁ ESTÁ AQUI", false)
		world.set_prompt("elevator_pad", "USAR O PAINEL INTERNO", true)
	if player != null:
		player.set_cinematic(false)
	if mode == "game":
		hud.visible = true
		Input.mouse_mode = Game.capture_mode()
	notify("As portas abriram.")
	_elevator_calling = false


func elevator_pad_use() -> void:
	if mode != "game" or _modal:
		return
	if not Game.has_item("mapa"):
		notify("O painel interno está sem energia. O mapa na parede é a única coisa que resta.")
		return
	if _pad_active:
		return
	_pad_active = true
	if player != null:
		_pad_fov = player.camera.fov
		player.set_cinematic(true)
	hud.visible = false
	_set_modal(true)
	if player != null:
		var tw := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(player.camera, "fov", 46.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await tw.finished
	if _pad_active:
		floor_panel.open(Game.current_floor(), true)


func _cancel_pad() -> void:
	_pad_active = false
	if player != null:
		player.camera.fov = _pad_fov
		player.set_cinematic(false)
	_modal = false
	get_tree().paused = false
	if mode == "game":
		hud.visible = true
		Input.mouse_mode = Game.capture_mode()


func _on_pad_closed() -> void:
	if not _pad_active:
		return
	_pad_active = false
	if player != null:
		player.camera.fov = _pad_fov
		player.set_cinematic(false)
	if mode == "game":
		hud.visible = true
		Input.mouse_mode = Game.capture_mode()


func open_elevator_panel() -> void:
	if mode != "game" or _modal:
		return
	if not Game.has_item("mapa"):
		notify("O painel está morto. O mapa na parede é a única coisa que resta.")
		return
	_set_modal(true)
	hud.visible = false
	floor_panel.open(Game.current_floor(), true)


func _floor_gate_reason(floor_num: int) -> String:
	if floor_num in [4, 5] and not bool(Game.get_flag("archive_box_open", false)):
		return "SOBRECARGA — religue o painel no Arquivo Morto primeiro."
	if floor_num == 8 and not bool(Game.get_flag("valves_done", false)):
		return "SEM CARGA — o andar 8 só acende com a energia religada."
	match floor_num:
		3:
			if not bool(Game.get_flag("archive_open", false)):
				return "SOBRECARGA — o elevador não para no andar 3. Use a escada de emergência dos Achados."
		6:
			if not bool(Game.get_flag("music_box_open", false)):
				return "A Sala de Máquinas está isolada. A caixa de música ainda não foi aberta."
		9:
			if not bool(Game.get_flag("valves_done", false)):
				return "CARGA — o Quarto? só sobe pelo elevador de carga depois de fechar a válvula principal."
		10:
			if not bool(Game.get_flag("memory_done", false)):
				return "A Crisálida está selada. A bancada de memória espera uma resposta."
	var loc := Game.location_for_floor(floor_num)
	if loc != "":
		var story_gate := Game.room_gate_reason(loc)
		if story_gate != "":
			return story_gate
	return ""


func _on_floor_selected(floor_num: int) -> void:
	floor_panel.close()
	if floor_num == Game.current_floor():
		return
	if floor_num == 11:
		notify("O 11 está sem carga. O elevador recusa o destino.")
		return
	if bool(Game.get_flag("elevator_fallen", false)):
		notify("QUEDA — o elevador principal está fora de serviço. O caminho é o elevador de carga na Sala de Máquinas.")
		Audio.play_sfx("door_locked", -10.0)
		return
	if current_location == "corredor" and bool(Game.get_flag("map_taken", false)):
		# O primeiro uso do painel no corredor conta como entrar no elevador;
		# sem isto o andar 1 ficaria bloqueado pelo próprio portão da história.
		Game.set_flag("elevator_used", true)
	if floor_num == 3 and not bool(Game.get_flag("archive_open", false)):
		# C3: o elevador corta energia entre o 2 e o 3 (SOBRECARGA). O caminho
		# para o Arquivo é a escada de emergência dos Achados → labirinto do 3.
		notify("SOBRECARGA — o elevador não para no andar 3. A escada de emergência dos Achados desce pelo labirinto.")
		Audio.play_sfx("door_locked", -10.0)
		return
	var gate := _floor_gate_reason(floor_num)
	if gate != "":
		notify(gate)
		Audio.play_sfx("door_locked", -10.0)
		return
	_travel_to_floor(floor_num)


func _travel_to_floor(floor_num: int) -> void:
	var loc := _location_for_floor(floor_num)
	if loc == "":
		notify("Este andar não tem parada.")
		return
	if _traveling:
		return
	_traveling = true
	mode = "game"
	_set_modal(false)
	hud.visible = false
	_ride_begin_log(floor_num, loc)
	# A viagem dura ~13 s com o jogador sem controle: o Drifter não pode caçá-lo
	# nem atravessá-lo nesse tempo. Ele fica parado (DORMANT) durante a viagem e
	# volta ao estado em que estava quando o controle é devolvido.
	_ride_hold_threat()
	# 1) Portas fecham com a visão LIVRE (pedido b03): o jogador vai ao centro
	# da cabine mantendo o yaw/pitch em que já estava olhando — nada de
	# set_cinematic nem de girar para a porta. Só o movimento fica travado.
	if player != null:
		player.set_cinematic(false)
		var keep_yaw: float = player.rotation.y
		var keep_pitch: float = player.head.rotation.x
		ride_log["yaw_before"] = keep_yaw
		ride_log["pitch_before"] = keep_pitch
		if world != null:
			var board_center: Vector3 = world.elevator_center_point()
			if board_center != Vector3.ZERO:
				player.teleport(Vector3(board_center.x, 0.05, board_center.z), keep_yaw)
				player.set_pitch(keep_pitch)
		player.set_travel_lock(true)
		ride_log["yaw_after_center"] = player.rotation.y
		ride_log["pitch_after_center"] = player.head.rotation.x
	_ride_phase = "portas"
	_ride_play_optional("elevator_door_close", -12.0, "door_close_sfx")
	if world != null:
		await world.close_elevator()
	# 2) Descida (~5 s): efeito de descida + música de elevador em loop + a
	# cabine mexendo (luz piscando, visor trocando de andar, câmera vibrando).
	_ride_phase = "descida"
	ride_log["doors_closed_ms"] = Time.get_ticks_msec()
	Music.stop(0.6)
	_ride_start_descent(floor_num)
	await get_tree().create_timer(RIDE_DESCENT_SECONDS).timeout
	_ride_stop_descent_fx()
	ride_log["descend_end_ms"] = Time.get_ticks_msec()
	# 3) Fade out até o preto.
	_ride_phase = "fade_out"
	await _fade_to(1.0, RIDE_FADE_OUT_SECONDS)
	ride_log["fade_out_done_ms"] = Time.get_ticks_msec()
	# 4) Com a tela preta: troca o andar e carrega o labirinto do destino.
	_ride_clear_world_refs()
	var ride_yaw := 0.0
	var ride_pitch := 0.0
	if player != null:
		ride_yaw = player.rotation.y
		ride_pitch = player.head.rotation.x
		ride_log["yaw_at_teleport"] = ride_yaw
		ride_log["pitch_at_teleport"] = ride_pitch
	Game.run["floor"] = floor_num
	Game.run["elevator_floor"] = floor_num
	# Cada andar = labirinto + sala: o elevador leva ao labirinto do andar
	# (procedural; o B2 é o layout fixo) e a porta dentro dele é a da sala.
	var dest_loc := loc if floor_num == 0 else "labirinto"
	Game.run["maze_floor"] = -2 if floor_num == 0 else floor_num
	_save_if_objective_done()
	Game.set_flag("elevator_used", true)
	_load_location(dest_loc, "", true)
	if floor_num == 7:
		Game.run["floor7_visited"] = true
		_save_if_objective_done()
	# O Drifter do mundo novo espera as portas abrirem. Se ele já nasceu ativo
	# (B2 / roteiro), volta a ficar ativo quando o controle é devolvido; se
	# nasceu adormecido (chegada por elevador nos andares com sala), continua
	# adormecido — a regra "não caça ao chegar pelo elevador" segue valendo.
	# Qualquer ativação no meio da viagem é segurada por _ride_hold_threat_tick.
	ride_log["threat_release"] = ele != null and is_instance_valid(ele) and int(ele.state) != int(ElePresence.State.DORMANT)
	if ele != null and is_instance_valid(ele):
		ele.set_dormant()
	# A trilha da sala nova espera as portas abrirem; na cabine só a música do elevador.
	var loc_music := Music.state
	if loc_music != "":
		Music.stop(0.2)
	ride_log["dest_loc"] = dest_loc
	ride_log["teleport_ms"] = Time.get_ticks_msec()
	# O teleporte acontece com a tela preta e ela fica preta por um instante
	# (respiro) antes de clarear: o jogador nunca vê a troca do mundo.
	hud.visible = false
	if player != null:
		player.set_cinematic(false)
		if world != null:
			var center: Vector3 = world.elevator_center_point()
			if center != Vector3.ZERO:
				# A cabine é a mesma: a direção do olhar é preservada em relação
				# a ela (quem olhava para as portas continua olhando para elas,
				# quem olhava para o painel continua no painel).
				var ev_new := world.find_child("Elevator", true, false) as Node3D
				var ev_yaw_to := 0.0 if ev_new == null else ev_new.global_rotation.y
				ride_log["ev_yaw_to"] = ev_yaw_to
				ride_yaw += ev_yaw_to - _ride_ev_yaw_from
				player.teleport(Vector3(center.x, 0.05, center.z), ride_yaw)
				player.set_pitch(ride_pitch)
				ride_log["yaw_after_arrival"] = ride_yaw
		player.set_travel_lock(true)
	await get_tree().create_timer(RIDE_BLACK_HOLD_SECONDS).timeout
	# 5) Fade in: o jogador continua na cabine (portas fechadas), olhando para
	# onde estava olhando, com a mesma música de elevador em loop.
	_ride_phase = "fade_in"
	await _fade_to(0.0, RIDE_FADE_IN_SECONDS)
	ride_log["fade_in_done_ms"] = Time.get_ticks_msec()
	# 6) ~5 s de música com a cabine à mostra; o volume some suave antes da chegada.
	var arrive_ms: int = Time.get_ticks_msec() + int(round(RIDE_ARRIVAL_MUSIC_SECONDS * 1000.0))
	# o fade termina exatamente na chegada; em arrive_ms a música é desligada
	_ride_fade_out_music(arrive_ms - 1000)
	var remain := float(arrive_ms - Time.get_ticks_msec()) / 1000.0
	if remain > 0.0:
		await get_tree().create_timer(remain).timeout
	# 7) Chegada: som confirma o andar e as portas abrem.
	_ride_phase = "chegada"
	_ride_hide_music()
	Audio.play_sfx("elevator_arrive", -14.0)
	_ride_play_optional("elevator_door_open", -14.0, "door_open_sfx")
	ride_log["arrive_ms"] = Time.get_ticks_msec()
	if world != null:
		world.open_elevator()
		world.set_prompt("elevator", "ELEVADOR JÁ ESTÁ AQUI", true)
		world.set_prompt("elevator_panel", "APERTAR O PAINEL", true)
		world.set_prompt("elevator_pad", "USAR O PAINEL INTERNO", true)
	await get_tree().create_timer(RIDE_DOORS_OPEN_SECONDS).timeout
	# 8) Devolve o controle (câmera livre), o HUD, os prompts e a trilha da sala.
	_ride_phase = ""
	if ele != null and is_instance_valid(ele) and bool(ride_log.get("threat_release", false)):
		# B2/roteiro: o mundo novo nasceu ativo e retoma a caçada. Só
		# activated = true deixava o _hunt_wait expirar durante o fade e ele
		# ficava em PATROL, sem caçar na chegada do B2 (elevator_lab).
		ele.activate("chase")
	if player != null:
		player.set_travel_lock(false)
	if loc_music != "":
		Music.play(loc_music, 1.8)
	if mode == "game":
		hud.visible = true
		Input.mouse_mode = Game.capture_mode()
	ride_log["control_ms"] = Time.get_ticks_msec()
	_traveling = false


## ---- Viagem do elevador (pedido b03_sequencia): apoio da sequência ----

func _ride_begin_log(floor_num: int, loc: String) -> void:
	ride_log = {
		"from_floor": Game.current_floor(),
		"to_floor": floor_num,
		"from_location": current_location,
		"loc": loc,
		"t0_ms": Time.get_ticks_msec(),
		"music_missing": false,
		"music_ok": false,
		"music_path": "",
		"music_len": 0.0,
		"descend_sfx": "",
		"door_close_sfx": "",
		"door_open_sfx": "",
		"fx_frames": 0,
		"shake_max": 0.0,
		"light_min": 99.0,
		"light_max": -99.0,
		"label_bound": false,
		"label_texts": [],
	}


## Segura o Drifter do mundo atual enquanto a viagem corre (ver _travel_to_floor).
func _ride_hold_threat() -> void:
	if ele == null or not is_instance_valid(ele):
		return
	ride_log["threat_held"] = true
	ride_log["threat_was_active"] = bool(ele.get("activated"))
	_ride_hold_threat_tick()


## Chamado a cada quadro da viagem: enquanto o jogador está sem controle
## (~13 s), o Drifter fica em DORMANT (não caça, não encosta, não atravessa).
func _ride_hold_threat_tick() -> void:
	if ele == null or not is_instance_valid(ele):
		return
	if int(ele.state) != int(ElePresence.State.DORMANT):
		ele.set_dormant()


## Toca um som opcional (nomes que o b04_sons_elevador pode entregar); sem o
## arquivo simplesmente não toca e a viagem segue. Devolve true se tocou.
func _ride_play_optional(sfx_name: String, volume_db: float, log_key: String) -> bool:
	if not ResourceLoader.exists("res://assets/audio/%s.ogg" % sfx_name) and not ResourceLoader.exists("res://assets/audio/%s.wav" % sfx_name):
		return false
	Audio.play_sfx(sfx_name, volume_db)
	ride_log[log_key] = sfx_name
	return true


## Início da descida: som de descida (fallback no motor), música de elevador em
## loop num player próprio (sobrevive à troca de mundo) e as pistas visuais.
func _ride_start_descent(floor_num: int) -> void:
	ride_log["descend_start_ms"] = Time.get_ticks_msec()
	_ride_floor_from = Game.current_floor()
	_ride_floor_to = floor_num
	_ride_floor_steps_cache.clear()
	# Som da descida: elevator_descend (b04) com fallback no motor do elevador.
	var descend := "elevator_descend"
	if ResourceLoader.exists("res://assets/audio/elevator_descend.ogg") or ResourceLoader.exists("res://assets/audio/elevator_descend.wav"):
		Audio.play_sfx("elevator_descend", -11.0)
	else:
		descend = "elevator_motor"
		Audio.play_sfx("elevator_motor", -12.0)
	ride_log["descend_sfx"] = descend
	_ride_music_start()
	_ride_bind_world_lights()
	_ride_ev_yaw_from = 0.0
	if world != null:
		var ev0 := world.find_child("Elevator", true, false) as Node3D
		if ev0 != null:
			_ride_ev_yaw_from = ev0.global_rotation.y
	ride_log["ev_yaw_from"] = _ride_ev_yaw_from
	if player != null:
		player.travel_shake = 1.0
	_ride_fx_tween = create_tween()
	_ride_fx_tween.tween_method(_ride_descent_fx, 0.0, RIDE_DESCENT_SECONDS, RIDE_DESCENT_SECONDS)


## Música de elevador: player próprio (bus Music), em loop, que
## atravessa a troca de mundo porque mora na cena principal, não no `world`.
func _ride_music_start() -> void:
	_ride_music_stop()
	var path := "res://assets/audio/elevator_music.ogg"
	if not ResourceLoader.exists(path):
		path = "res://assets/audio/elevator_music.wav"
		if not ResourceLoader.exists(path):
			ride_log["music_missing"] = true
			return
	var st: AudioStream = load(path)
	if st == null:
		ride_log["music_missing"] = true
		return
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	elif st is AudioStreamWAV:
		var w := st as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * w.mix_rate)
	if _lift_music == null:
		_lift_music = AudioStreamPlayer.new()
		_lift_music.name = "LiftMusic"
		_lift_music.bus = &"Music"
		_lift_music.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_lift_music)
	_lift_music.stream = st
	_lift_music.volume_db = RIDE_MUSIC_DB
	_lift_music.play()
	ride_log["music_missing"] = false
	ride_log["music_ok"] = true
	ride_log["music_path"] = path
	ride_log["music_len"] = st.get_length()


func _ride_music_stop() -> void:
	if _ride_music_tween != null and _ride_music_tween.is_valid():
		_ride_music_tween.kill()
	_ride_music_tween = null
	if _lift_music != null:
		_lift_music.stop()
		_lift_music.volume_db = RIDE_MUSIC_DB


## Fade suave da música de elevador (mesmo loop, sem corte abrupto).
func _ride_fade_out_music(at_ms: int) -> void:
	if _lift_music == null or not _lift_music.playing:
		return
	if _ride_music_tween != null and _ride_music_tween.is_valid():
		_ride_music_tween.kill()
	var delay := maxf(0.0, float(at_ms - Time.get_ticks_msec()) / 1000.0)
	_ride_music_tween = create_tween()
	_ride_music_tween.tween_interval(delay)
	_ride_music_tween.tween_property(_lift_music, "volume_db", -60.0, 1.0).set_trans(Tween.TRANS_SINE)
	_ride_music_tween.tween_callback(_ride_music_fade_done)


func _ride_music_fade_done() -> void:
	_ride_music_tween = null
	_ride_hide_music()


func _ride_hide_music() -> void:
	if _ride_music_tween != null and _ride_music_tween.is_valid():
		_ride_music_tween.kill()
	_ride_music_tween = null
	if _lift_music != null:
		_lift_music.stop()
		_lift_music.volume_db = RIDE_MUSIC_DB
	ride_log["music_stopped_ms"] = Time.get_ticks_msec()


## Pega as luzes e o visor da cabine do mundo atual para a descida (sem
## depender de nomes internos do modelo: acha por tipo e maior energia).
func _ride_bind_world_lights() -> void:
	_ride_clear_world_refs()
	_ride_label_base_text = ""
	_ride_light_spot_base = 1.0
	_ride_light_fill_base = 1.0
	if world == null:
		return
	var ev := world.find_child("Elevator", true, false) as Node3D
	if ev == null:
		return
	for n in ev.find_children("*", "SpotLight3D", true, false):
		if n is SpotLight3D:
			_ride_light_spot = n as SpotLight3D
			_ride_light_spot_base = _ride_light_spot.light_energy
			break
	var best := -1.0
	for n in ev.find_children("*", "OmniLight3D", true, false):
		if n is OmniLight3D and (n as OmniLight3D).light_energy > best:
			best = (n as OmniLight3D).light_energy
			_ride_light_fill = n as OmniLight3D
	if _ride_light_fill != null:
		_ride_light_fill_base = _ride_light_fill.light_energy
	# Visor do andar: o Label3D do painel interno (fonte 30) mostra a parada.
	for n in ev.find_children("*", "Label3D", true, false):
		var l := n as Label3D
		if l != null and l.font_size == 30:
			_ride_floor_label = l
			_ride_label_base_text = l.text
			ride_log["label_bound"] = true
			var seen: Array = ride_log.get("label_texts", [])
			seen.append(l.text)
			ride_log["label_texts"] = seen
			break


func _ride_clear_world_refs() -> void:
	_ride_light_spot = null
	_ride_light_fill = null
	_ride_floor_label = null


## Sequência de andares (rótulos do visor) entre a origem e o destino.
func _ride_floor_steps() -> Array[int]:
	if not _ride_floor_steps_cache.is_empty():
		return _ride_floor_steps_cache
	var a := Game.FLOOR_ORDER.find(_ride_floor_from)
	var b := Game.FLOOR_ORDER.find(_ride_floor_to)
	if a < 0 or b < 0 or a == b:
		return _ride_floor_steps_cache
	var step := 1 if b > a else -1
	var cur := a
	while true:
		_ride_floor_steps_cache.append(int(Game.FLOOR_ORDER[cur]))
		if cur == b:
			break
		cur += step
	return _ride_floor_steps_cache


func _ride_label_at(t: float) -> String:
	var seq := _ride_floor_steps()
	if seq.is_empty():
		return _ride_label_base_text
	var step_time := RIDE_DESCENT_SECONDS / float(seq.size())
	var k := clampi(int(floor(t / maxf(0.1, step_time))), 0, seq.size() - 1)
	return Game.floor_label(seq[k])


## A cada quadro da descida: luz da cabine pisca de leve, visor troca de andar
## e o balanço da câmera (player.travel_shake) fica registrado para o QA.
func _ride_descent_fx(t: float) -> void:
	ride_log["fx_frames"] = int(ride_log.get("fx_frames", 0)) + 1
	if player != null and is_instance_valid(player):
		var off := absf(player.camera.position.y) + absf(player.camera.position.x)
		ride_log["shake_max"] = maxf(float(ride_log.get("shake_max", 0.0)), off)
	if _ride_light_spot != null and is_instance_valid(_ride_light_spot):
		var f := 1.0 + sin(t * 13.0) * 0.07 + sin(t * 29.0) * 0.035 + sin(t * 3.1) * 0.03
		_ride_light_spot.light_energy = _ride_light_spot_base * f
		ride_log["light_min"] = minf(float(ride_log.get("light_min", 99.0)), _ride_light_spot.light_energy)
		ride_log["light_max"] = maxf(float(ride_log.get("light_max", -99.0)), _ride_light_spot.light_energy)
	if _ride_light_fill != null and is_instance_valid(_ride_light_fill):
		_ride_light_fill.light_energy = _ride_light_fill_base * (1.0 + sin(t * 10.3 + 1.2) * 0.10)
	if _ride_floor_label != null and is_instance_valid(_ride_floor_label):
		var txt := _ride_label_at(t)
		if _ride_floor_label.text != txt:
			_ride_floor_label.text = txt
			var seen: Array = ride_log.get("label_texts", [])
			if not seen.has(txt):
				seen.append(txt)
				ride_log["label_texts"] = seen


func _ride_stop_descent_fx() -> void:
	if _ride_fx_tween != null and _ride_fx_tween.is_valid():
		_ride_fx_tween.kill()
	_ride_fx_tween = null
	if player != null and is_instance_valid(player):
		player.travel_shake = 0.0
	if _ride_light_spot != null and is_instance_valid(_ride_light_spot):
		_ride_light_spot.light_energy = _ride_light_spot_base
	if _ride_light_fill != null and is_instance_valid(_ride_light_fill):
		_ride_light_fill.light_energy = _ride_light_fill_base


func _location_for_floor(floor_num: int) -> String:
	return Game.location_for_floor(floor_num)


func elevator_dead() -> void:
	_elevator_attempts += 1
	if _elevator_attempts == 1:
		notify("Não responde.")
	else:
		notify("O painel está morto. O mapa na parede é a única coisa que resta.")
	Audio.play_sfx("door_locked", -10.0)


func read_partitura() -> void:
	# A partitura é só imagem: dá um zoom na folha (sem caixa de texto por cima).
	Game.set_flag("partitura_read", true)
	Game.add_note("partitura")
	_set_modal(true)
	hud.visible = false
	zoom.closed.connect(_on_modal_closed, CONNECT_ONE_SHOT)
	zoom.open("res://assets/props/partitura.png", "PARTITURA", "ESCRITÓRIO  ·  ESTANTE")


## Evento de terror da Enfermaria (móbile). Linha do tempo:
##  0 s  música de bebê (caixinha) começa;
## 12 s  choro de bebê entra, baixo, e sobe até o volume cheio;
## 20 s  (8 s de choro subindo) sala inteira vermelha, porta trancada pra
##       sempre — sem interato — e "É sua culpa Carlito." na tela;
## 25 s  tudo para, a porta destranca. Depois disso o móbile volta a ser só
##       a pista ("2 — 5") via examine_mobile().
func inspect_mobile() -> void:
	if _nursery_event_running:
		return
	if bool(Game.get_flag("mobile_event_done", false)):
		examine_mobile()
		return
	_nursery_event_running = true
	Game.set_flag("mobile_event_done", true)
	_ensure_event_audio()
	Music.stop(0.8)
	if _ev_music.stream != null:
		_ev_music.volume_db = -4.0
		_ev_music.play()
	await get_tree().create_timer(12.0).timeout
	if _ev_cry.stream != null:
		_ev_cry.volume_db = -32.0
		_ev_cry.play()
	var t := 0.0
	while t < 8.0:
		await get_tree().process_frame
		t += get_process_delta_time()
		if _ev_cry.stream != null:
			_ev_cry.volume_db = lerpf(-32.0, 0.0, clampf(t / 8.0, 0.0, 1.0))
	_set_nursery_red(true)
	_set_nursery_door_locked(true)
	hud.subtitle("É sua culpa Carlito.", 5.6)
	print("[EVENTO] enfermaria: luz vermelha, porta trancada, texto")
	await get_tree().create_timer(5.0).timeout
	if _ev_music.stream != null:
		_ev_music.stop()
	if _ev_cry.stream != null:
		_ev_cry.stop()
	_set_nursery_red(false)
	_set_nursery_door_locked(false)
	_nursery_event_running = false
	Music.play("explore", 1.5)
	print("[EVENTO] enfermaria: tudo para, porta destranca")


func _ensure_event_audio() -> void:
	if _ev_music == null:
		_ev_music = AudioStreamPlayer.new()
		_ev_music.name = "EventBabyMusic"
		_ev_music.bus = &"SFX"
		add_child(_ev_music)
		if ResourceLoader.exists("res://assets/audio/baby_music.ogg"):
			_ev_music.stream = load("res://assets/audio/baby_music.ogg")
			if _ev_music.stream is AudioStreamOggVorbis:
				(_ev_music.stream as AudioStreamOggVorbis).loop = true
	if _ev_cry == null:
		_ev_cry = AudioStreamPlayer.new()
		_ev_cry.name = "EventBabyCry"
		_ev_cry.bus = &"SFX"
		add_child(_ev_cry)
		if ResourceLoader.exists("res://assets/audio/baby_cry.ogg"):
			_ev_cry.stream = load("res://assets/audio/baby_cry.ogg")
			if _ev_cry.stream is AudioStreamOggVorbis:
				(_ev_cry.stream as AudioStreamOggVorbis).loop = true


## Sala inteira vermelha: ambiente + todas as luzes 3D do mundo em vermelho.
func _set_nursery_red(on: bool) -> void:
	if env_node == null or env_node.environment == null:
		return
	var env := env_node.environment
	if on:
		_ev_saved_amb_color = env.ambient_light_color
		_ev_saved_amb_energy = env.ambient_light_energy
		env.ambient_light_color = Color(1.0, 0.10, 0.08)
		env.ambient_light_energy = maxf(env.ambient_light_energy, 1.0) * 1.5
		_ev_saved_lights.clear()
		if world != null:
			for n in world.find_children("*", "Light3D", true, false):
				var l := n as Light3D
				if l == null:
					continue
				_ev_saved_lights.append([l, l.light_color, l.light_energy])
				l.light_color = Color(1.0, 0.10, 0.08)
				l.light_energy = l.light_energy * 1.6 + 0.5
	else:
		env.ambient_light_color = _ev_saved_amb_color
		env.ambient_light_energy = _ev_saved_amb_energy
		for e in _ev_saved_lights:
			var lv: Variant = e[0]
			if lv != null and is_instance_valid(lv):
				(lv as Light3D).light_color = e[1]
				(lv as Light3D).light_energy = e[2]
		_ev_saved_lights.clear()


## Tranca/destranca a(s) porta(s) da sala (interato some enquanto trancada).
func _set_nursery_door_locked(lock: bool) -> void:
	if world == null:
		return
	for n in world.find_children("hit_door_*", "Area3D", true, false):
		var a := n as Area3D
		if a.has_meta("interaction"):
			var d: Dictionary = a.get_meta("interaction")
			d["enabled"] = not lock
			a.set_meta("interaction", d)
		# R3: hit areas das portas são filhas do componente door_hinge; o lock
		# do evento precisa desligar o componente (enabled) também
		var p: Node = a.get_parent()
		if p != null:
			var ev: Variant = p.get("enabled")
			if ev is bool:
				p.set("enabled", not lock)


func examine_mobile() -> void:
	Game.set_flag("mobile_seen", true)
	Game.add_note("mobile")
	_show_note("MÓBILE", """Móbile de papel sobre o berço. As notas giram devagar, cada uma com um número:

2 — 5

As duas últimas.""", "ENFERMARIA  ·  BERÇÁRIO")


## Lê um documento do acervo (textos em AsFitasDocs.DOCS; fonte:
## docs/TEXTOS-PAPEIS-E-DOCUMENTOS-NOVOS.md). Chave = id do interato "doc_<id>".
func read_doc(id: String) -> void:
	var d: Dictionary = AsFitasDocs.get_doc(id)
	if d.is_empty():
		push_warning("[ASFITAS] documento desconhecido: " + id)
		return
	_show_note(str(d["title"]), str(d["body"]), str(d["meta"]))
	_take_paper(id)


## Ficha da mochila (Achados e Perdidos): depois de ler a etiqueta, o E passa a
## abrir o diário da Oribela que está dentro da mochila.
func read_mochila_tag() -> void:
	_take_paper("mochila_tag")
	read_doc("mochila_tag")
	Game.set_flag("mochila_tag_read", true)
	if world != null:
		world.set_prompt("doc_mochila_tag", "FICHA DA MOCHILA (LIDA)", false)
		world.set_prompt("doc_mochila_diario", "ABRIR A MOCHILA — LER O DIÁRIO", true)


func read_med_chart() -> void:
	_take_paper("medicacao")
	read_doc("medicacao")


func read_glados_note() -> void:
	Game.add_note("glados_note")
	Game.set_flag("office_note_read", true)
	_show_note("BILHETE — G. VOLTORN", str(AsFitasDocs.get_doc("desk_carta_glados")["body"]), "PAPEL AMASSADO  ·  MESA DO ESCRITÓRIO")

func read_corkboard() -> void:
	_show_note("QUADRO DE CORTIÇA", """Fotos da equipe. Um mapa da estação com o nível -3 riscado. Um recorte de jornal: “DESAPARECIMENTOS NO SUBTERRÂNEO”.

No canto, a foto de Linus com um peixe dourado. No verso, a caneta: “Piedade — 1998–2004”.""", "ESCRITÓRIO  ·  PAREDE NORTE")


func read_poeoerr() -> void:
	_show_note("NOTA AMARELA", """POEOERR

Sete letras que não são palavra nenhuma. A letra é miúda e apressada: a única coisa na mesa que não parece burocracia.

No canto, a lápis, alguém anotou: “chave — a primeira palavra da oração”.""", "ESCRITÓRIO  ·  MESA DO LINUS")


func read_calendar() -> void:
	Game.set_flag("saw_calendar", true)
	_show_note("CALENDÁRIO", """Um calendário de 5913, preso com fita.

Dia 12 de julho circulado a caneta. Ao lado, a anotação: “ENTREGA”.

O resto dos dias está borrado. A única data legível é 12/07.""", "ESCRITÓRIO  ·  PAREDE SUL")


func read_fish_photo() -> void:
	Game.set_flag("saw_photo_year", true)
	_show_note("FOTO DO PEIXE", """Linus e um peixe dourado, num aquário pequeno demais.

No verso, em tinta azul: “Piedade — 1998–2004”.

O peixe é a única coisa na foto que parece feliz.""", "ESCRITÓRIO  ·  QUADRO DE CORTIÇA")


func drawer_wheels_unlocked() -> void:
	# R4: o cadeado físico de 4 rodas formou 0712 — abre pela mesma via do
	# teclado legado (mesmos itens, mesma nota e mesmos flags).
	if bool(Game.get_flag("drawer_open", false)):
		return
	lock_context = "drawer"
	_on_lock_accepted("0712")


func use_phone() -> void:
	notify("Não há linha externa. A voz do outro lado é a sua.")
	Audio.play_sfx("phone_dead", -16.0)


func open_laptop() -> void:
	if bool(Game.get_flag("laptop_open", false)):
		_show_note("DESKTOP DO DR. LINUS", AsFitasDocs.desktop_text() + "\n\nO diagrama das válvulas está aberto no canto da tela.", "L. LINUS  ·  SESSÃO ATIVA")
		return
	lock_context = "laptop"
	_set_modal(true)
	hud.visible = false
	lock.open_login()

func open_cabinet() -> void:
	if not Game.has_item("armario_key"):
		notify("Trancado. Merda. A chave não tá aqui.")
		return
	open_cabinet_unlocked()


func open_cabinet_unlocked() -> void:
	Audio.play_sfx("cabinet_open", -10.0)
	# a15: as duas portas do armário (office_cabinet.gd) abrem de verdade
	if world != null and world.has_method("open_cabinet_doors"):
		world.call("open_cabinet_doors")
	# R4: chamado pelo socket físico da fechadura (a chave já foi consumida)
	Game.add_item("foto_polaroid")
	Game.add_item("cartao_hino")
	Game.add_item("fita_vhs_sem_etiqueta")
	Game.set_flag("cabinet_open", true)
	WorldState.set_state("escritorio/cabinet_lock", {"item": "armario_key", "aberto": true})
	_show_note("DIÁRIO DE LINUS — ARMÁRIO DO DR. LINUS", """O armário está aberto. Sem fusível nenhum: alguém esvaziou o painel da caldeira antes.

No fundo, o diário de Linus, com a letra apressada:
“Tirei os três fusíveis antes que ele ligasse a caldeira de novo. Escondi pelo andar 6. Marquei na planta, na parede da Sala de Máquinas.”

Uma Polaroid de cinco pessoas. Oribela está no canto, sorrindo. Atrás: “A ÚLTIMA — ANTES”.
Uma fita VHS sem etiqueta.
Um cartão de oração: AGALEON → PIEDADE → PERDIÇÃO.""", "ARMÁRIO  ·  ESCRITÓRIO  ·  ANDAR 1")


func open_drawer() -> void:
	if bool(Game.get_flag("drawer_open", false)):
		notify("A gaveta tá vazia. Só o cheiro de metal.")
		return
	lock_context = "drawer"
	_set_modal(true)
	hud.visible = false
	lock.open_keypad("GAVETA — VOLTORN, G.", "A etiqueta pede MMDD: mês e dia. O calendário da parede do Escritório marca a data.", "0712", 3)


func open_archive_lock() -> void:
	if bool(Game.get_flag("archive_open", false)):
		goto_location("arquivo")
		return
	lock_context = "archive"
	_set_modal(true)
	hud.visible = false
	lock.open_text("PORTA DO ARQUIVO", "Oito discos. A terceira palavra da oração abre a boca.", "PERDICAO", 3)


func read_missal() -> void:
	Game.set_flag("knows_perdicao", true)
	Game.add_note("missal")
	_show_note("MISSAL DE AGALEON", """Agaleon, que sela o ninho;
Piedade, que fecha os olhos;
Perdição, que abre a boca.

Que o que está dentro não saia; que o que está fora não entre; que a crisálida se lembre de nós.

A terceira palavra está sublinhada a lápis: PERDICAO.""", "CAPELA  ·  ALTAR")


func take_valve_handle() -> void:
	if Game.has_item("cabo_valvula"):
		notify("O confessionário está vazio.")
		return
	if not bool(Game.get_flag("candles_done", false)):
		notify("O confessionário está trancado.")
		return
	Game.add_item("cabo_valvula")
	Game.set_flag("cabo_taken", true)
	Game.set_flag("eo05_letter", true)
	Game.set_flag("chapel_safe_room", true)
	_show_note("CONFESSIONÁRIO", """Um cabo de válvula, ainda com graxa.

Uma nota do Linus, presa na madeira: “Eu não sou religioso. Mas essa capela é o único lugar onde ele não entra.”

Sob a nota, uma carta antiga: “A salvação era um acordo, não uma promessa.” Os quatro símbolos do selo estão no rodapé.""", "CAPELA  ·  CONFESSIONÁRIO")


func candle_step(name: String) -> void:
	if bool(Game.get_flag("candles_done", false)):
		_chapel_set_all_candles(true)
		notify("As velas já estão acesas.")
		return
	_candle_input.append(name)
	var order := ["agaleon", "piedade", "perdicao"]
	var ok := true
	for i in range(_candle_input.size()):
		if i >= order.size() or _candle_input[i] != order[i]:
			ok = false
			break
	if not ok:
		_candle_input.clear()
		_chapel_set_all_candles(false)
		WorldState.set_state("capela/velas", {"ordem": [], "done": false})
		notify("As velas apagam.")
		Audio.play_sfx("candle_out", -12.0)
		Game.set_flag("shadow_near", true)
		return
	_chapel_light_candle(name)
	Audio.play_sfx("candle_light", -10.0)
	WorldState.set_state("capela/velas", {"ordem": _candle_input.duplicate(), "done": _candle_input.size() >= 3})
	if _candle_input.size() == 3:
		_candle_input.clear()
		Game.set_flag("candles_done", true)
		_chapel_set_all_candles(true)
		WorldState.set_state("capela/velas", {"ordem": order, "done": true})
		_show_note("ALTAR DE AGALEON", """As três velas acendem na ordem.

O compartimento sob o altar abre com um clique seco. Dentro, uma chave de fenda, ainda fria.

Atrás de você, a porta da capela range. Ninguém entra.""", "CAPELA  ·  ALTAR")
	else:
		notify("A vela de " + name.capitalize() + " acende. A ordem continua.")


func _chapel_light_candle(candle_name: String) -> void:
	var fm: Variant = chapel_candle_flames.get(candle_name, null)
	if fm != null and is_instance_valid(fm):
		(fm as Node3D).visible = true
	var lt: Variant = chapel_candle_lights.get(candle_name, null)
	if lt != null and is_instance_valid(lt):
		var tw := create_tween()
		tw.tween_property(lt as OmniLight3D, "light_energy", 1.3, 0.25)


func _chapel_set_all_candles(on: bool) -> void:
	for nm: String in chapel_candle_lights.keys():
		var lt: Variant = chapel_candle_lights[nm]
		if lt != null and is_instance_valid(lt):
			(lt as OmniLight3D).light_energy = 1.3 if on else 0.0
	for nm2: String in chapel_candle_flames.keys():
		var fm: Variant = chapel_candle_flames[nm2]
		if fm != null and is_instance_valid(fm):
			(fm as Node3D).visible = on


## C2 — parede riscada do labirinto do andar 3: a oração AGALEON · PIEDADE ·
## PERDICAO aparece antes do Arquivo. Registra a pista (knows_perdicao) para
## o Diário/C1; a gaveta do arquivista continua aceitando quem não leu (legado).
func read_maze_perdicao() -> void:
	Game.set_flag("knows_perdicao", true)
	_show_note("PAREDE RISCADA — LABIRINTO DO ANDAR 3", """Três palavras arranhadas na parede, com alguma coisa que parece unha:

AGALEON · PIEDADE · PERDICAO

A última está circulada, funda, repetida embaixo como uma senha. Alguém queria que ninguém esquecesse — ou que quem passasse depois soubesse o caminho.""", "LABIRINTO  ·  ANDAR 3")


## C2 — pega um fusível do labirinto do andar 6 (F1 caixa de passagem com chave
## de fenda, F2 cano escuro só com NV, F3 nicho depois de esconder-se e esperar).
func take_maze_fuse(index: int) -> void:
	var id := "fusivel_%d" % index
	if Game.has_item(id) or bool(Game.get_flag("maze_fuse_%d_taken" % index, false)):
		notify("O compartimento está vazio.")
		return
	match index:
		1:
			if not Game.has_item("chave_fenda"):
				notify("A caixa de passagem está fechada por quatro parafusos. Preciso de uma chave de fenda.")
				return
		2:
			if player == null or not bool(player.night_vision):
				notify("O cano está escuro demais. Use a visão noturna (F).")
				return
		3:
			if not bool(Game.get_flag("maze6_waited_hidden", false)):
				notify("Algo pesado anda no corredor. Esconda-se e espere passar.")
				return
	Game.add_item(id)
	Game.set_flag("maze_fuse_%d_taken" % index, true)
	Audio.play_sfx("pickup", -10.0)
	var labels := ["", "FUSÍVEL 1 — caixa de passagem aberta.", "FUSÍVEL 2 — cano escuro.", "FUSÍVEL 3 — nicho liberado."]
	notify(labels[clampi(index, 1, 3)])
	if world != null and world.has_method("mark_fuse_taken"):
		world.call("mark_fuse_taken", index)


## C2/E1 — planta do andar 6 na parede da Sala de Máquinas: lista as 3 marcas
## a lápis nas mesmas células salvas em Game.run.fuse_cells (F1/F2/F3).
func _c2_cell_hint(cell_arr: Variant) -> String:
	if not (cell_arr is Array) or (cell_arr as Array).size() < 2:
		return "marca apagada"
	var r := int((cell_arr as Array)[0])
	var c := int((cell_arr as Array)[1])
	var ns := "norte" if r < 9 else ("sul (perto do elevador)" if r > 17 else "centro")
	var wo := "oeste" if c < 12 else ("leste" if c > 23 else "meio")
	return "%s, %s" % [ns, wo]


func read_machine_blueprint() -> void:
	Game.set_flag("saw_machine_blueprint", true)
	var cells: Variant = Game.run.get("fuse_cells", [])
	var lines: Array = []
	if cells is Array and (cells as Array).size() == 3:
		lines.append("F1 (caixa de passagem parafusada): " + _c2_cell_hint((cells as Array)[0]))
		lines.append("F2 (cano escuro — usar a visão noturna): " + _c2_cell_hint((cells as Array)[1]))
		lines.append("F3 (nicho perto da rota dele — espere escondido): " + _c2_cell_hint((cells as Array)[2]))
	else:
		lines.append("As marcas a lápis estão borradas.")
	_show_note("PLANTA DO ANDAR 6 — SALA DE MÁQUINAS", """Um papel amarelado preso com fita ao lado do painel, com a planta do andar 6 e três marcas a lápis apontando para os corredores:

%s

No canto, a letra apressada de Linus: “Tirei os três fusíveis antes que ele ligasse a caldeira de novo. Escondi pelo andar. Marquei na planta.”""" % "\n".join(lines), "SALA DE MÁQUINAS  ·  ANDAR 6")


## C3 — porta acorrentada do poço de serviço da Enfermaria: sem o cabo de
## válvula ela nem mexe; com o cabo, vira alavanca (flag service_shaft_open) e
## a escada de serviço desce até o labirinto do andar 6.
func service_shaft_use() -> void:
	if not Game.has_item("cabo_valvula"):
		Audio.play_sfx("door_locked", -12.0)
		notify("A corrente é grossa demais para a mão. Algo de ferro, comprido, serviria de alavanca.")
		return
	if not bool(Game.get_flag("service_shaft_open", false)):
		Game.set_flag("service_shaft_open", true)
		Audio.play_sfx("door_creak", -10.0)
		notify("Você enfia o cabo na corrente e força. Os elos cedem com um estalo.")
		await get_tree().create_timer(0.7).timeout
	_service_shaft_descend()


func _service_shaft_descend() -> void:
	if _traveling or mode != "game":
		return
	_traveling = true
	_set_modal(false)
	if hud != null:
		hud.visible = false
	if player != null:
		player.set_cinematic(true)
	_fade_to(1.0, 0.35)
	await get_tree().create_timer(0.55).timeout
	Game.run["floor"] = 6
	Game.run["elevator_floor"] = 6
	Game.run["maze_floor"] = 6
	_load_location("labirinto", "", true)
	if player != null:
		player.set_cinematic(true)
	await get_tree().create_timer(0.65).timeout
	_fade_to(0.0, 0.45)
	if player != null:
		player.set_cinematic(false)
	if hud != null:
		hud.visible = mode == "game"
	Input.mouse_mode = Game.capture_mode() if mode == "game" else Input.MOUSE_MODE_VISIBLE
	_traveling = false


## C3 — escada de emergência dos Achados: desce ao labirinto do andar 3
## (o elevador está em SOBRECARGA entre o 2 e o 3 até o Arquivo ser aberto).
func emergency_stairs_use() -> void:
	if _traveling or mode != "game":
		return
	_traveling = true
	_set_modal(false)
	if hud != null:
		hud.visible = false
	if player != null:
		player.set_cinematic(true)
	_fade_to(1.0, 0.32)
	await get_tree().create_timer(0.50).timeout
	Game.run["floor"] = 3
	Game.run["elevator_floor"] = 3
	Game.run["maze_floor"] = 3
	_load_location("labirinto", "", true)
	if player != null:
		player.set_cinematic(true)
	await get_tree().create_timer(0.65).timeout
	_fade_to(0.0, 0.45)
	if player != null:
		player.set_cinematic(false)
	if hud != null:
		hud.visible = mode == "game"
	Input.mouse_mode = Game.capture_mode() if mode == "game" else Input.MOUSE_MODE_VISIBLE
	_traveling = false


## C4 — Poço de Carga (antessala da Sala de Máquinas): entrada/saída diretas
## e as 3 etapas (disjuntor → grade pantográfica → manivela de 3 voltas).
func enter_poco_carga() -> void:
	if mode != "game" or _traveling:
		return
	Audio.play_sfx("door_creak", -14.0)
	_load_location("poco_carga", "", false)


func exit_poco_carga() -> void:
	if mode != "game" or _traveling:
		return
	Audio.play_sfx("door_creak", -14.0)
	_load_location("maquinas", "", false)


func poco_step(step: int) -> void:
	if mode != "game":
		return
	match step:
		1:
			if bool(Game.get_flag("poco_breaker_done", false)):
				notify("O disjuntor já está abaixado.")
				return
			Game.set_flag("poco_breaker_done", true)
			Audio.play_sfx("switch", -12.0)
			notify("O disjuntor pesa, range... e abaixa. Primeira luz acesa.")
			_poco_start_chase()
		2:
			if bool(Game.get_flag("poco_gate_done", false)):
				notify("A grade pantográfica já está fechada.")
				return
			Game.set_flag("poco_gate_done", true)
			Audio.play_sfx("door_creak", -14.0)
			notify("A grade pantográfica desce e trava. Segunda luz acesa.")
		3:
			var st := int(Game.get_flag("poco_crank_steps", 0))
			if st >= 3:
				notify("A manivela já deu as três voltas.")
				return
			st += 1
			Game.set_flag("poco_crank_steps", st)
			Audio.play_sfx("valve_turn", -14.0)
			if st >= 3:
				notify("Três voltas. A terceira luz acende.")
			else:
				notify("Manivela: volta %d de 3." % st)
	if not bool(Game.get_flag("poco_carga_done", false)):
		if bool(Game.get_flag("poco_breaker_done", false)) and bool(Game.get_flag("poco_gate_done", false)) and int(Game.get_flag("poco_crank_steps", 0)) >= 3:
			Game.set_flag("poco_carga_done", true)
			Audio.play_sfx("elevator_motor", -10.0)
			notify("A plataforma despenca 1 m, segura — e começa a descer pelo poço.")
			if world != null and world.has_method("poco_stop_chase"):
				world.call("poco_stop_chase")
	if world != null and world.has_method("poco_apply_state"):
		world.call("poco_apply_state")


## C5 — máquina de lavar da Lavanderia (andar 8): abre o tambor 02 e entrega a
## FITA 02 — O. NARCISO (se ainda não estiver no inventário).
## C5/CS12 — encarar o Drifter dobrando roupa por tempo demais: ele para, a
## cabeça vira um pouco e as luzes piscam (não mata; fica a pista/aviso).
func drifter_fold_look() -> void:
	Game.set_flag("drifter_fold_seen", true)
	Audio.play_sfx("glitch", -10.0)
	notify("Ele para de dobrar o lençol. A cabeça vira um pouco... Não olhe por muito tempo.")


## C6/P2 — Câmara Escura do Quarto?: entrada/saída e o puzzle das bandejas
## (revelador → interruptor → fixador). Certo: camara_step 1→2→3, luz branca
## no passo 2, foto "A ÚLTIMA — ANTES" revelada no passo 3 (camara_revelada).
func enter_camara_escura() -> void:
	if mode != "game" or _traveling:
		return
	Audio.play_sfx("door_creak", -14.0)
	_load_location("camara_escura", "", false)


func exit_camara_escura() -> void:
	if mode != "game" or _traveling:
		return
	Audio.play_sfx("door_creak", -14.0)
	_load_location("quarto", "", false)


func camara_action(what: String) -> void:
	if mode != "game":
		return
	if bool(Game.get_flag("camara_revelada", false)):
		notify("A foto já está revelada na bandeja.")
		return
	var seq := ["rev", "switch", "fix"]
	var idx := int(Game.get_flag("camara_step", 0))
	if idx >= seq.size():
		return
	if str(seq[idx]) != what:
		Game.set_flag("camara_step", 0)
		Audio.play_sfx("glitch", -18.0)
		notify("Fora de ordem. A imagem vela — comece pelo revelador (bandeja da esquerda).")
		if world != null and world.has_method("camara_apply_state"):
			world.call("camara_apply_state")
		return
	idx += 1
	Game.set_flag("camara_step", idx)
	Audio.play_sfx("switch" if what == "switch" else "valve_turn", -14.0)
	if idx == 1:
		notify("Revelador: a polaroid mergulha. A imagem começa a aparecer devagar.")
	elif idx == 2:
		notify("Interruptor: a luz branca acende num estalo. A imagem fixa.")
	elif idx == 3:
		Game.set_flag("camara_revelada", true)
		Audio.play_sfx("box_open", -12.0)
		_show_note("A ÚLTIMA — ANTES", """Na bandeja, sob a luz vermelha, a imagem aparece aos poucos: a parede do Quarto aberta e uma criança apontando para a bancada.

No verso, a caneta fraca: "A ÚLTIMA — ANTES".""", "CÂMARA ESCURA  ·  QUARTO?")
		notify("A polaroid revelou: A ÚLTIMA — ANTES.")
	if world != null and world.has_method("camara_apply_state"):
		world.call("camara_apply_state")


func open_washer() -> void:
	if bool(Game.get_flag("washer_done", false)):
		notify("O tambor 02 já está vazio.")
		return
	Game.set_flag("washer_done", true)
	Audio.play_sfx("box_open", -10.0)
	var got := ""
	if not Game.has_item("fita_02"):
		Game.add_item("fita_02")
		got = "\n\nDentro do tambor: uma fita VHS com a etiqueta ORIGINAL — O. NARCISO. NÃO REPRODUZIR."
	_show_note("MÁQUINA DE LAVAR — TAMBOR 02", """O tambor pinga água escura. Um lençol enrolado, manchado, ainda morno.

Na borda do tambor, um fio de cabelo comprido e o cheiro de sabão barato.%s""" % got, "LAVANDERIA  ·  ANDAR 8")


## C4/CS10 — início da perseguição roteirizada no poço (ao tocar no disjuntor):
## música de caça, anúncio e figura que passa a andar devagar até a plataforma.
func _poco_start_chase() -> void:
	if bool(Game.get_flag("poco_chase_started", false)):
		return
	Game.set_flag("poco_chase_started", true)
	Audio.play_sfx("glitch", -16.0)
	Music.play("chase", 1.0)
	notify("No fim do corredor, uma figura começa a andar — devagar, mas sem parar.")
	if world != null and world.has_method("poco_start_chase"):
		world.call("poco_start_chase")


## C4/CS10 — a figura chegou à plataforma antes de as 3 etapas serem cumpridas:
## susto sem morte injusta (a luz pisca, o som corta, aviso).
func poco_chase_close() -> void:
	Audio.play_sfx("glitch", -6.0)
	notify("A figura está perto demais. Ela para — por enquanto — mas o tempo acabou.")


## C4→C5 — desce na plataforma do Poço de Carga até a Lavanderia (andar 8).
func poco_descend_use() -> void:
	if not bool(Game.get_flag("poco_carga_done", false)):
		notify("A plataforma ainda está morta. As três etapas do poço precisam ser cumpridas.")
		Audio.play_sfx("door_locked", -12.0)
		return
	if _traveling or mode != "game":
		return
	_traveling = true
	_set_modal(false)
	if hud != null:
		hud.visible = false
	if player != null:
		player.set_cinematic(true)
	# CS11 (parcial): plataforma despenca 1 m, segura; no 6, uma mão escura
	# agarra a grade (mão procedural no world) e as luzes piscam até a descida.
	Audio.play_sfx("freight_elevator", -10.0)
	Audio.play_sfx("elevator_motor", -12.0)
	notify("A plataforma despenca 1 m, segura — e começa a descer pelo poço.")
	if world != null and world.has_method("poco_stop_chase"):
		world.call("poco_stop_chase")
	if world != null and world.has_method("cs11_show_hand"):
		world.call("cs11_show_hand")
	await get_tree().create_timer(0.75).timeout
	Audio.play_sfx("glitch", -17.0)
	notify("No andar 6, uma mão escura agarra a grade do elevador.")
	await get_tree().create_timer(1.15).timeout
	if world != null and world.has_method("cs11_hide_hand"):
		world.call("cs11_hide_hand")
	Game.set_flag("cs11_seen", true)
	_fade_to(1.0, 0.45)
	await get_tree().create_timer(0.60).timeout
	Game.run["floor"] = 8
	Game.run["elevator_floor"] = 8
	Game.run["maze_floor"] = 8
	_load_location("lavanderia", "", true)
	if player != null:
		player.set_cinematic(true)
	await get_tree().create_timer(0.65).timeout
	_fade_to(0.0, 0.45)
	if player != null:
		player.set_cinematic(false)
	if hud != null:
		hud.visible = mode == "game"
	Input.mouse_mode = Game.capture_mode() if mode == "game" else Input.MOUSE_MODE_VISIBLE
	_traveling = false


## C5 — calha de roupa: grade com cadeado de 2 dígitos (04); aberta, o corredor
## estreito leva ao Quarto? (andar 9).
func open_calha_lock() -> void:
	if bool(Game.get_flag("calha_open", false)):
		notify("A calha já está aberta.")
		return
	lock_context = "calha"
	_set_modal(true)
	hud.visible = false
	lock.open_text("CALHA DE ROUPA — 2 DÍGITOS", "O número do lençol que falta no varal abre a grade.", "04", 2)


func _enter_quarto_from_calha() -> void:
	if current_location != "lavanderia" and current_location != "labirinto":
		return
	Game.run["floor"] = 9
	Game.run["elevator_floor"] = 9
	Game.run["maze_floor"] = 9
	goto_location("corredor_calha")


## C5/CS13 — ao chegar perto da porta do corredor, a maçaneta que girava por
## dentro para (chamado pelo world_builder).
func cs13_knob_stop() -> void:
	Audio.play_sfx("door_locked", -15.0)
	notify("A maçaneta para de girar. Do outro lado, alguém solta o puxador.")


## C5/CS13 — abre a porta "QUARTO?" a giz no fim do corredor e entra no Quarto?.
func cs13_door_use() -> void:
	if current_location != "corredor_calha":
		return
	Game.set_flag("cs13_seen", true)
	Audio.play_sfx("door_creak", -10.0)
	notify("A porta com \"QUARTO?\" a giz cede. Cheiro de papel de parede velho.")
	await get_tree().create_timer(0.45).timeout
	if current_location != "corredor_calha":
		return
	Game.run["floor"] = 9
	Game.run["elevator_floor"] = 9
	Game.run["maze_floor"] = 9
	goto_location("quarto")


func open_archive_box() -> void:
	if bool(Game.get_flag("archive_box_open", false)):
		notify("A caixa 13 está vazia.")
		return
	if not Game.has_item("chave_fenda"):
		notify("O selo de Agaleon está intacto.")
		return
	Game.set_flag("archive_box_open", true)
	Game.set_flag("elevator_restored", true)
	Audio.play_sfx("box_open", -10.0)
	Game.add_item("armario_key")
	Game.add_item("recibo_jerico")
	_show_note("CAIXA 13", """O selo racha e a caixa abre.

Dentro:
— a chave do armário do Dr. Linus;
— um recibo de Jericó, com a data da última entrega.

No fundo, uma etiqueta: C-13 — PASCOAL, CARLITO.""", "ARQUIVO MORTO  ·  FUNDO")


func music_box_keys_unlocked() -> void:
	# R6: as 5 teclas físicas tocaram 3-1-4-2-5 — mesma via do teclado de texto
	if bool(Game.get_flag("music_box_open", false)):
		return
	lock_context = "musicbox"
	_on_lock_accepted("31425")


func nursery_music_box() -> void:
	if bool(Game.get_flag("music_box_open", false)):
		notify("A caixa de música está aberta. O fusível já foi levado.")
		return
	lock_context = "musicbox"
	_set_modal(true)
	hud.visible = false
	lock.open_text("CAIXA DE MÚSICA", "Cinco teclas. As três primeiras notas vieram da partitura; as duas últimas, do móbile. Digite os números na ordem.", "31425", 3)


func machine_panel() -> void:
	var fuses := 0
	for i in [1, 2, 3]:
		if Game.has_item("fusivel_%d" % i):
			fuses += 1
	if fuses < 3:
		notify("Faltam fusíveis. O painel tem três slots; você tem %d." % fuses)
		return
	Game.set_flag("fuses_inserted", true)
	notify("Os três fusíveis entram. O painel ainda está apagado.")


func valve_step(name: String) -> void:
	# compatibilidade (QA antigo/bypass): entra pelo mesmo caminho físico novo
	valve_real_submit(name, null)


func machine_socket_filled(_slot: int) -> void:
	if bool(Game.get_flag("fuses_inserted", false)):
		return
	var n := 0
	for sk: Variant in machine_sockets:
		if sk != null and is_instance_valid(sk) and str(sk.get("occupied_item")) != "":
			n += 1
	if n >= 3:
		machine_fuses_real()


func machine_fuses_real() -> void:
	Game.set_flag("fuses_inserted", true)
	WorldState.set_state("maquinas/fuse_panel", {"fuses": 3, "energizado": true})
	notify("Os três fusíveis entram. O painel ainda está apagado.")


func machine_lever_toggled(on: bool) -> void:
	notify("A alavanca geral sobe." if on else "A alavanca geral desce.")


func valve_real_submit(name: String, comp: Variant = null) -> void:
	if bool(Game.get_flag("valves_done", false)):
		WorldState.set_state("maquinas/valve_%s" % name, {"angle": _valve_turns(name, comp), "done": true})
		return
	if not Game.has_item("cabo_valvula"):
		notify("A válvula não gira. Falta o cabo do confessionário.")
		_valve_reset_one(name, comp)
		return
	if not bool(Game.get_flag("fuses_inserted", false)):
		notify("O painel está morto. Três fusíveis primeiro.")
		_valve_reset_one(name, comp)
		return
	_machine_order.append(name)
	Audio.play_sfx("valve_turn", -14.0)
	var order := ["C", "A", "B"]
	for i in range(_machine_order.size()):
		if i >= order.size() or _machine_order[i] != order[i]:
			_machine_order.clear()
			_machine_steam_and_reset()
			return
	WorldState.set_state("maquinas/valve_%s" % name, {"angle": _valve_turns(name, comp), "done": _machine_order.size() >= 3})
	if _machine_order.size() == 3:
		_machine_order.clear()
		Game.set_flag("valves_done", true)
		WorldState.set_state("maquinas/valves", {"ordem": ["C", "A", "B"], "done": true})
		notify("O vapor para. O gerador liga. O elevador de carga abre.")
		Music.play("chase", 1.0)
		_machine_generator_on()


func _valve_turns(name: String, comp: Variant) -> float:
	if comp != null and is_instance_valid(comp):
		return float(comp.get("turns"))
	var c2: Variant = machine_valves.get(name, null)
	if c2 != null and is_instance_valid(c2):
		return float(c2.get("turns"))
	return 0.0


func _valve_reset_one(name: String, comp: Variant) -> void:
	if comp != null and is_instance_valid(comp):
		comp.set("turns", 0.0)
		if comp.has_method("_apply_pose"):
			comp.call("_apply_pose")
	WorldState.set_state("maquinas/valve_%s" % name, {"angle": 0.0, "done": false})


func _machine_steam_and_reset() -> void:
	notify("Vapor. A ordem está errada.")
	Audio.play_sfx("stinger_low", -10.0)
	_machine_steam_burst()
	for nm: String in ["C", "A", "B"]:
		_valve_reset_one(nm, machine_valves.get(nm, null))


func _machine_steam_burst() -> void:
	machine_steam_bursts += 1
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.74, 0.76, 0.76, 0.38)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var qm := QuadMesh.new()
	qm.size = Vector2(0.42, 0.42)
	qm.material = mat
	for nm: String in ["C", "A", "B"]:
		var c: Variant = machine_valves.get(nm, null)
		if c == null or not is_instance_valid(c):
			continue
		var c3: Node3D = c as Node3D
		var p := CPUParticles3D.new()
		p.one_shot = true
		p.amount = 36
		p.lifetime = 2.4
		p.explosiveness = 0.72
		p.direction = Vector3(0.0, 1.0, 0.5)
		p.spread = 38.0
		p.gravity = Vector3(0.0, 0.15, 0.0)
		p.initial_velocity_min = 0.8
		p.initial_velocity_max = 2.0
		p.scale_amount_min = 0.45
		p.scale_amount_max = 1.25
		p.mesh = qm
		c3.get_parent().add_child(p)
		p.global_position = c3.global_position + Vector3(0.0, 0.35, 0.25)
		p.emitting = true
		var timer := get_tree().create_timer(3.2)
		timer.timeout.connect(func() -> void:
			if is_instance_valid(p):
				p.queue_free())


func _machine_generator_on() -> void:
	for nm: String in ["C", "A", "B"]:
		WorldState.set_state("maquinas/valve_%s" % nm, {"angle": _valve_turns(nm, machine_valves.get(nm, null)), "done": true})
	# C4 — quando o gerador liga, o elevador principal tenta subir com carga: o
	# cabo arrebenta e a cabine fica presa (flag elevator_fallen + pista no C1).
	if not bool(Game.get_flag("elevator_fallen", false)):
		Game.set_flag("elevator_fallen", true)
		Audio.play_sfx("elevator_motor", -10.0)
		Audio.play_sfx("glitch", -16.0)
		notify("O gerador liga. Lá fora, o elevador principal range, o cabo arrebenta — a cabine fica presa entre os andares.")
	if machine_gen_light != null and is_instance_valid(machine_gen_light):
		var tw := create_tween()
		tw.tween_property(machine_gen_light, "light_energy", 1.45, 0.8)
	open_freight_doors()


func open_freight_doors(instant := false) -> void:
	if freight_door_open:
		return
	if freight_doors.is_empty():
		return
	freight_door_open = true
	for i in range(freight_doors.size()):
		var leaf: Variant = freight_doors[i]
		if leaf == null or not is_instance_valid(leaf):
			continue
		var l3: Node3D = leaf as Node3D
		var closed_x := float(l3.get_meta("closed_x", l3.position.x))
		var target_x := closed_x + (-1.28 if i == 0 else 1.28)
		if instant:
			l3.position.x = target_x
		else:
			var tw := create_tween()
			tw.tween_property(l3, "position:x", target_x, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func memory_socket_filled(_slot: int) -> void:
	# R6: os 3 sockets físicos no tampo da bancada (foto / recibo / grampo)
	if bool(Game.get_flag("memory_done", false)):
		return
	var pend := _quarto_missing_requirements()
	if not pend.is_empty():
		_quarto_bench_error(pend)
		return
	for sk: Variant in memory_sockets:
		if sk == null or not is_instance_valid(sk) or str(sk.get("occupied_item")) == "":
			return
	Game.set_flag("memory_done", true)
	WorldState.set_state("quarto/memory", {"slots": ["foto_polaroid", "recibo_jerico", "grampo_oribela"], "done": true})
	_show_note("BANCADA DE REVELAÇÃO", """Três slots gravados na madeira: MEU, DELES, O QUE NÃO É MEU.

A câmera pertence a Carlito.
A foto pertence a Jericó e Oribela.
O recibo e o grampo não pertencem a ele.

Quando a combinação se encaixa, a parede atrás da bancada se abre.""", "QUARTO?  ·  ESTÚDIO")
	notify("A parede se abre. O corredor de metal e ouro espera.")


func _quarto_missing_requirements() -> Array[String]:
	var req: Array[String] = []
	if not bool(Game.get_flag("camara_revelada", false)):
		req.append("a polaroid revelada na Câmara Escura")
	if not bool(Game.get_flag("eo04_solved", false)):
		req.append("a maquete medida contra a planta")
	if not bool(Game.get_flag("vitrola_played", false)):
		req.append("a vitrola tocada ao contrário")
	return req


func vitrola_use() -> void:
	if mode != "game":
		return
	if bool(Game.get_flag("vitrola_played", false)):
		notify("O disco gira ao contrário em silêncio. A agulha já disse o que tinha para dizer.")
		return
	if not bool(Game.get_flag("agulha_vitrola", false)):
		if not Game.has_item("fita_cassete_oribela"):
			Audio.play_sfx("door_locked", -12.0)
			notify("A vitrola está sem agulha. O cassete de Oribela, na mochila, guarda uma.")
			return
		Game.set_flag("agulha_vitrola", true)
		Audio.play_sfx("box_open", -12.0)
		notify("Você desmonta o cassete de Oribela com cuidado. Presa no carretel: uma agulha de vitrola.")
		return
	Game.set_flag("vitrola_played", true)
	Audio.play_sfx("box_open", -14.0)
	Audio.play_sfx("glitch", -20.0)
	_show_note("VITROLA — LADO B", """A agulha desce no disco. O prato gira ao contrário, lento demais.

A voz de Carlito, rouca, sai do sulco: “o meu... o deles... o que não é meu.”

O disco para. A agulha continua lá.""", "QUARTO?  ·  VITROLA")
	notify("A vitrola disse a ordem: o meu... o deles... o que não é meu.")


## C6 — erro na bancada: os objetos caem; o Drifter bate na porta do Quarto?
## (1ª e 2ª vez: batidas; 3ª vez: tenta abrir — tensão sem morte injusta).
func _quarto_bench_error(pend: Array[String]) -> void:
	var n := int(Game.get_flag("quarto_bench_errors", 0)) + 1
	Game.set_flag("quarto_bench_errors", n)
	notify("A bancada não fecha: faltam " + ", ".join(pend) + ".")
	if n == 1:
		Audio.play_sfx("door_creak", -14.0)
		notify("Os objetos escorregam da bancada e caem no chão. Três batidas secas na porta do Quarto?.")
	elif n == 2:
		Audio.play_sfx("door_locked", -12.0)
		notify("As batidas voltam, mais perto. A porta range — mas não abre.")
	else:
		if not bool(Game.get_flag("drifter_door_try", false)):
			Game.set_flag("drifter_door_try", true)
			Audio.play_sfx("glitch", -12.0)
		notify("A maçaneta gira por dentro e para. Ele está do outro lado — e não entra.")


func open_quarto_memory() -> void:
	var pend := _quarto_missing_requirements()
	if not pend.is_empty():
		_quarto_bench_error(pend)
		return
	var missing: Array[String] = []
	for required in ["foto_polaroid", "recibo_jerico", "grampo_oribela"]:
		if not Game.has_item(required):
			missing.append(required)
	if not missing.is_empty():
		notify("Faltam na bancada: " + ", ".join(missing) + ". A memória não fecha.")
		return
	_show_note("BANCADA DE REVELAÇÃO", """Três slots gravados na madeira: MEU, DELES, O QUE NÃO É MEU.

A câmera pertence a Carlito.
A foto pertence a Jericó e Oribela.
O recibo e o grampo não pertencem a ele.

Quando a combinação se encaixa, a parede atrás da bancada se abre.""", "QUARTO?  ·  ESTÚDIO")
	Game.set_flag("memory_done", true)
	WorldState.set_state("quarto/memory", {"slots": ["foto_polaroid", "recibo_jerico", "grampo_oribela"], "done": true})
	notify("A parede se abre. O corredor de metal e ouro espera.")


func freight_elevator() -> void:
	if not bool(Game.get_flag("valves_done", false)):
		notify("O elevador de carga está morto. A válvula principal ainda não foi fechada.")
		return
	var was_open := freight_door_open
	open_freight_doors()
	Audio.play_sfx("freight_elevator", -12.0)
	if not was_open:
		await get_tree().create_timer(0.35).timeout
	# C4/C5: o elevador de carga entra primeiro no Poço de Carga; a descida até a
	# Lavanderia acontece na plataforma depois das 3 etapas.
	goto_location("poco_carga")


func enter_chrysalis() -> void:
	if not bool(Game.get_flag("memory_done", false)):
		notify("A parede ainda está fechada. A bancada espera uma resposta.")
		return
	goto_location("crisalida")


func start_final() -> void:
	if mode != "game" or _modal or _ending_cutscene_on:
		return
	hud.visible = false
	if player != null:
		player.set_cinematic(true)
	_play_ending_cutscene_auto()


## Cutscene do final (fluxo novo): interagir com a Crisálida começa a cutscene,
## que MOSTRA primeiro o texto do documento da Crisálida (o AVISO NA ENTRADA),
## segue com as falas e só então as opções aparecem, no meio da cutscene:
##   1) Se tornar uma mácula — abre a Crisálida e entra dentro dela;
##   2) Negar seu destino — dá meia volta e sai pela porta.
func _play_ending_cutscene_auto() -> void:
	if _ending_cutscene_on:
		return
	var cs: AsFitasEndingCutscene = await _ending_setup()
	await _ending_common_scene(cs)
	# opções dentro da cutscene (mundo não pausa: o jogador está em cinemática)
	# A cutscene para de capturar teclas/cliques: quem responde é a escolha.
	cs.input_blocked = true
	choice.open("A CRISÁLIDA", "O que você gostaria de se tornar agora, Carlito?", [
		"Se tornar uma mácula — abrir a Crisálida e entrar",
		"Negar seu destino — dar meia volta",
	], false, 300)
	var picked: Variant = await choice.chosen
	cs.input_blocked = false
	await _ending_branch(cs, int(picked) == 1)


## Entrada direta (QA/atalho): grava o ramo pedido e roda a cutscene inteira.
func chrysalis_choice(look: bool) -> void:
	Game.set_flag("ending_look", look)
	Game.set_flag("tape01_done", true)
	if player != null:
		player.set_cinematic(true)
	if _ending_cutscene_on:
		return
	_play_ending_cutscene_direct(look)


func _play_ending_cutscene_direct(look: bool) -> void:
	if _ending_cutscene_on:
		return
	var cs: AsFitasEndingCutscene = await _ending_setup()
	await _ending_common_scene(cs)
	await _ending_branch(cs, look)


## Adianta a cutscene inteira (usado pelo QA; o jogador adianta fala por fala).
func skip_ending_cutscene() -> void:
	if ending_cutscene != null and is_instance_valid(ending_cutscene):
		ending_cutscene.fast_forward()


## Câmera de cinema com travelling lento: posição from→to e mira
## target_from→target_to ao longo de `seconds`.
func _cine_move(from: Vector3, to: Vector3, target_from: Vector3, target_to: Vector3, fov: float, seconds: float) -> void:
	# o _start_cinematic_camera já encerra o plano anterior (e mata o tween da
	# câmera antiga antes de liberá-la, senão o lambda capturava nó liberado)
	var cam := _start_cinematic_camera(from, target_from, fov)
	var dur := 0.05 if _cs_ff() else maxf(0.1, seconds)
	var tw := create_tween()
	_cine_tw = tw
	tw.tween_method(
		func(t: float) -> void:
			if cam == null or not is_instance_valid(cam):
				return
			cam.global_position = from.lerp(to, t)
			cam.look_at(target_from.lerp(target_to, t), Vector3.UP),
		0.0, 1.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _cs_ff() -> bool:
	return _ending_cutscene_on and ending_cutscene != null and is_instance_valid(ending_cutscene) and ending_cutscene.is_fast_forward()


func _cs_fade(alpha: float, seconds: float) -> void:
	await _fade_to(alpha, 0.05 if _cs_ff() else seconds)


## Nome antigo da entrada direta (mantido para testes/atalhos).
func _play_ending_cutscene(look: bool) -> void:
	_play_ending_cutscene_direct(look)


func _ending_setup() -> AsFitasEndingCutscene:
	_ending_cutscene_on = true
	hud.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if ending_cutscene == null:
		ending_cutscene = AsFitasEndingCutscene.new()
		ending_cutscene.name = "EndingCutscene"
		add_child(ending_cutscene)
	var cs_node: AsFitasEndingCutscene = ending_cutscene
	Music.play("tension", 2.0)
	await _cs_fade(1.0, 0.65)
	await cs_node.enter(0.9)
	return cs_node


## Parte comum: documento da Crisálida → caixão → três nomes → a pergunta.
func _ending_common_scene(cs: AsFitasEndingCutscene) -> void:
	# ---- o TEXTO DO DOCUMENTO da Crisálida (AVISO NA ENTRADA) na parede
	_cine_move(Vector3(0.30, 1.78, 4.55), Vector3(0.45, 1.72, 4.7), Vector3(1.6, 1.55, 5.86), Vector3(1.6, 1.55, 5.86), 46.0, 6.0)
	await _cs_fade(0.0, 1.0)
	await cs.narrator("Antes de entrar, deixe a câmera.", 2.4)
	await cs.narrator("O que fica não precisa dela.", 2.4)
	# ---- plano 1: a crisálida no centro do anel (aproximação lenta)
	_cine_move(Vector3(0.35, 2.5, 5.3), Vector3(0.0, 2.05, 4.5), Vector3(0.0, 1.45, 0.0), Vector3(0.0, 1.4, 0.0), 52.0, 7.0)
	await cs.narrator("O caixão preto está no centro do anel. Sem marcas. Sem nome.", 3.2)
	await cs.narrator("Algo é forçado em você, como se pedisse uma escolha. Você entende, como um pensamento intrusivo, o que aquilo significa: este é o fim da jornada de um sacrificante.", 4.2)
	# ---- plano 2: três quartos, médio
	_cine_move(Vector3(1.62, 1.68, 2.85), Vector3(1.18, 1.52, 2.3), Vector3(0.0, 1.32, 0.2), Vector3(0.0, 1.30, 0.1), 46.0, 6.5)
	await cs.say("Carlito", "Três placas. Três nomes.", 2.2)
	await cs.say("Carlito", "Carlito. Oribela. Kali.", 2.6)
	await cs.narrator("A sua mente conecta com eles, involuntariamente. Você possui conhecimento sobre eles. E eles, sobre você.", 3.8)
	# ---- plano 3: o anel de cápsulas visto do alto/lado
	_cine_move(Vector3(-3.25, 3.55, 3.1), Vector3(-2.45, 2.65, 2.35), Vector3(0.0, 1.05, 0.0), Vector3(0.0, 1.15, 0.0), 55.0, 6.0)
	await cs.say("Voz Misteriosa", "O que você gostaria de se tornar agora, Carlito?", 3.4)


## Ramo final: close no caixão + desfecho escolhido + volta ao desktop.
func _ending_branch(cs: AsFitasEndingCutscene, look: bool) -> void:
	# ---- plano 4: close frontal no caixão
	_cine_move(Vector3(0.0, 1.55, 2.25), Vector3(0.0, 1.4, 1.62), Vector3(0.0, 1.3, 0.6), Vector3(0.0, 1.26, 0.55), 44.0, 5.5)
	if look:
		# ---------------- FINAL — SOZINHO (opção 2: dá meia volta)
		Game.set_flag("ending_look", true)
		await cs.say("Carlito", "Não.", 1.5)
		await cs.say("Carlito", "Eu não vou entrar. Que seja o fim, então — mas não do jeito que eles querem.", 3.2)
		# meia volta: a câmera gira do caixão para a porta atrás dele, que abre
		_cine_move(Vector3(0.55, 1.62, 2.5), Vector3(0.35, 1.6, 3.6), Vector3(0.0, 1.32, 0.2), Vector3(0.0, 1.25, 5.86), 48.0, 4.6)
		if world != null and world.has_method("open_chrysalis_door"):
			world.call("open_chrysalis_door")
		await cs.narrator("Você se afasta do caixão e deixa aquela sala para trás. Você entende que irá morrer — mas prefere não fazer parte daquilo.", 4.0)
		await cs.narrator("Você deixa um espaço em branco, que futuramente será preenchido por outro sacrificante.", 3.6)
		await cs.say("Voz Misteriosa", "Não será necessário. Eu possuo outros planos sobre isso.", 2.8)
		await cs.say("Voz Misteriosa", "Logo logo, um novo personagem entrará em cena.", 2.8)
		await _cs_fade(1.0, 1.5)
		await cs.title_card("FINAL — SOZINHO", "FITA 01  ·  FIM DO ARQUIVO", "O lugar fica vazio.", 3.4)
	else:
		# ---------------- FINAL — MACULADO (opção 1: abre a Crisálida e entra)
		Game.set_flag("ending_look", false)
		await cs.say("Carlito", "Eu entendo o que isso significa. Eu entendo o que eu devo fazer.", 3.0)
		if world != null and world.has_method("open_chrysalis"):
			world.call("open_chrysalis")
		await cs.narrator("A tampa da Crisálida se abre. Você deixa a sua câmera para trás e entra.", 3.2)
		# câmera mergulha na abertura da crisálida e a tela fecha em preto
		_cine_move(Vector3(0.0, 1.42, 1.75), Vector3(0.0, 1.32, 0.66), Vector3(0.0, 1.25, 0.55), Vector3(0.0, 1.25, 0.3), 42.0, 4.2)
		await cs.say("Voz Misteriosa", "Obrigado por cumprir seu propósito, Carlito.", 3.2)
		Audio.play_sfx("stinger_low", -6.0)
		await _cs_fade(1.0, 1.6)
		await cs.title_card("FINAL — MACULADO", "FITA 01  ·  FIM DO ARQUIVO", "Mácula para o Sacrifício Final.", 3.4)

	await cs.leave()
	_end_cinematic_camera()
	_ending_cutscene_on = false
	if player != null and is_instance_valid(player):
		player.set_cinematic(false)
	_finish_chapter()


func _finish_chapter() -> void:
	_set_modal(false)
	_fade_to(1.0, 1.6)
	await get_tree().create_timer(1.7).timeout
	_to_desktop_with_progress()


func _to_desktop_with_progress() -> void:
	Game.set_flag("tape01_done", true)
	_clear_game()
	_has_started = false
	mode = "frame"
	desktop.visible = true
	desktop.set_process(true)
	hud.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Music.play("menu", 1.6)
	_fade_to(0.0, 1.2)
	await get_tree().create_timer(1.5).timeout
	if desktop.has_method("show_epilogue"):
		desktop.call("show_epilogue")


func _to_desktop() -> void:
	if mode == "frame":
		return
	_clear_game()
	_show_desktop()


## "Desligar > Voltar ao título" do KALI-OS (reforma 20/12/2026). Vindo do jogo
## o sinal continua levando ao desktop; no desktop leva ao menu principal.
func _on_desktop_close() -> void:
	if mode == "frame":
		_show_title()
	else:
		_to_desktop()


# ---------------------------------------------------------------- locks

func _on_lock_accepted(value: String) -> void:
	var ctx := lock_context
	lock_context = ""
	_set_modal(false)
	hud.visible = mode == "game"
	if ctx == "laptop":
		Game.set_flag("laptop_open", true)
		Game.add_item("diagrama_valvulas")
		_show_note("DESKTOP DO DR. LINUS", AsFitasDocs.desktop_text() + "\n\nO diagrama das válvulas está aberto no canto da tela.\n\nC-13 — PASCOAL, CARLITO.\nC-12 — NARCISO, ORIBELA. Entrada: 5874.", "L. LINUS  ·  SESSÃO ATIVA")
	elif ctx == "box034":
		Game.set_flag("box034_open", true)
		notify("O que? O meu video? Por que ele ta aqui?")
		open_tablet()
	elif ctx == "crypto":
		Game.set_flag("eo06_solved", true)
		WorldState.set_state("arquivo/crypto_drawer", {"open": true})
		Game.add_item("cifra_arquivista")
		_show_note("GAVETA DO ARQUIVISTA", """A palavra MINERVA entra nos discos. A gaveta abre.

Dentro, uma ficha sem número e uma fotografia de Oribela com a ficha C-12. No verso: “A última”.

O Doutor não assina. O nome está carimbado na madeira, como se alguém o tivesse arrancado.""", "ARQUIVO MORTO  ·  GAVETA")
	elif ctx == "drawer":
		Game.set_flag("drawer_open", true)
		WorldState.set_state("achados/drawer_lock", {"open": true})
		Game.add_item("caderno_achados")
		Game.add_item("grampo_oribela")
		# A [PROPOSTA] do Lote 2 visita o Arquivo antes da Capela. A chave de
		# fenda e a palavra da oração vão para os Achados para a caixa 13 e a
		# porta do Arquivo serem abríveis nessa ordem; o missal da Capela
		# continua como confirmação e a rota do labirinto continua válida.
		Game.add_item("chave_fenda")
		Game.set_flag("knows_perdicao", true)
		_show_note("GAVETA — VOLTORN, G.", """Dentro não está a chave. Está um caderno de transferências:

“Chave do armário do Dr. Linus — recebida em 12/07; transferida para o Arquivo Morto, caixa 13. A porta do Arquivo abre com a terceira palavra da oração de Agaleon.”

No fim do caderno, a oração está copiada à mão; a terceira palavra, PERDICAO, está sublinhada.

Também: uma chave de fenda pequena, ainda com graxa; e um grampo de cabelo da Oribela.""", "ACHADOS E PERDIDOS  ·  GAVETA")
	elif ctx == "archive_floor":
		# Painel do andar 3 (cada sala é um andar): só libera o andar, sem
		# teleportar — a viagem é pelo elevador.
		Game.set_flag("archive_open", true)
		_show_note("PAINEL — ARQUIVO MORTO", """Os oito discos giram. A palavra PERDICAO abre a boca.

O painel acende o 3. O Arquivo Morto espera no labirinto do andar 3.""", "PAINEL  ·  ANDAR 3")
	elif ctx == "archive":
		Game.set_flag("archive_open", true)
		_show_note("PORTA DO ARQUIVO", """Os oito discos giram. A palavra PERDICAO abre a boca.

A porta cede com um clique hidráulico. O corredor de estantes se abre no escuro.""", "ARQUIVO MORTO  ·  PORTA")
		# Destrancou na porta do labirinto: ao fechar a nota, entra (antes o
		# jogador ficava parado na porta e precisava apertar E de novo).
		if current_location == "labirinto" and not _chain and not _mission_test and not _qa_autoplay:
			note.closed.connect(_enter_archive_after_note, CONNECT_ONE_SHOT)
	elif ctx == "calha":
		Game.set_flag("calha_open", true)
		_show_note("CALHA DE ROUPA", """A grade de 2 dígitos cede no 04 — o número do lençol que faltava.

Lá dentro, um corredor estreito de metal desce até o andar 9. No fim, uma porta de madeira com uma placa torta: "QUARTO?".""", "LAVANDERIA  ·  ANDAR 8  ·  CALHA")
		if current_location == "lavanderia" and not _chain and not _mission_test and not _qa_autoplay:
			note.closed.connect(_enter_quarto_from_calha, CONNECT_ONE_SHOT)
	elif ctx == "musicbox":
		Game.set_flag("music_box_open", true)
		WorldState.set_state("enfermaria/music_box", {"seq": [3, 1, 4, 2, 5], "open": true})
		Game.add_item("fita_cassete_oribela")
		_show_note("CAIXA DE MÚSICA", """A melodia 3-1-4-2-5 toca uma última vez.

A caixa abre: uma fita cassete. Nada de fusível — o compartimento está vazio.

A voz da Oribela, baixa: “Eles não são crianças. Eles são o que sobra depois que a crisálida termina.”""", "ENFERMARIA  ·  BERÇÁRIO")


func _on_lock_rejected(attempts: int) -> void:
	notify("A fechadura recusa. Tentativa %d. O corredor parece mais perto." % attempts)


func _on_lock_cancelled() -> void:
	lock_context = ""
	_set_modal(false)
	hud.visible = mode == "game"
	Input.mouse_mode = Game.capture_mode()


# ---------------------------------------------------------------- loop

func _on_nv_changed(on: bool) -> void:
	hud.set_night_vision(on)


## Fecha o que estiver por cima do jogo (teclado, painel do elevador, mapa,
## inventário, nota, zoom, tablet) — a morte não pode esperar o jogador sair.
func _close_gameplay_modals() -> void:
	if lock != null and is_instance_valid(lock) and lock.visible:
		lock.cancel()
	for ui in [floor_panel, map, inventory, journal, tape_player, photo_cutscene, tablet, note, zoom]:
		if ui == null or not is_instance_valid(ui) or not ui.visible:
			continue
		if ui.has_method("close"):
			ui.call("close")
		elif ui.has_method("cancel"):
			ui.call("cancel")
	lock_context = ""


func _on_caught() -> void:
	Audio.play_sfx("caught", -6.0)
	if mode != "game" or _death_choice_open:
		return
	_death_choice_open = true
	vhs_pulse("burst")
	vhs_pulse("roll")
	# Morrer com um modal aberto (painel do elevador, teclado, mapa): fecha
	# tudo e mostra a morte NA HORA — antes ela só aparecia ao sair do modal.
	_close_gameplay_modals()
	# Congela mundo, Drifter e jogador: nada acontece depois da morte.
	_set_modal(true)
	if hud != null:
		hud.visible = true
		hud.death_flash()
	player.set_cinematic(true)
	# Fade out: a tela fica preta e só então as opções aparecem sobre o preto.
	await get_tree().create_timer(0.45).timeout
	await _fade_to(1.0, 0.55)
	if mode != "game" or not _death_choice_open:
		return
	if hud != null:
		hud.visible = false
	# Guarda de 450 ms: o susto do botão apertado não pula a escolha.
	choice.open("SINAL PERDIDO", """A fita corrompeu. Ele chegou perto demais.

O que você faz com a gravação?""", ["Rebobinar a fita", "Sair da gravação"], true, 450)
	choice.chosen.connect(_on_death_choice, CONNECT_ONE_SHOT)


func _on_death_choice(index: int) -> void:
	_death_choice_open = false
	_set_modal(false)
	# a22: o HUD foi escondido para a tela de morte; o preto de death_flash() é
	# filho do HUD e tem de sair junto — senão cobre a cena depois de renascer
	# (a cena só aparecia ao pausar, que esconde o HUD).
	if hud != null:
		hud.clear_death_flash()
	if index == 1:
		# Sair da gravação: volta para o menu da tela do laptop (desktop).
		player.heal()
		player.set_cinematic(false)
		_to_desktop()
		return
	_rebobinar_fita()


## a22 — para onde o jogador renasce: a sala do último save (onde o último
## objetivo foi concluído). Sem save, ou com um save sem sala válida, volta ao
## início do jogo: o corredor.
func _respawn_location() -> String:
	var room := Game.last_save_room()
	if room != "" and room != "labirinto" and Game.floor_for_location(room) != -99:
		return room
	return "corredor"


## Rebobinar a fita / "voltar ao último ponto": renasce na SALA do último save
## com o estado (objetivos, itens, mundo) como estava nesse save. Sem save,
## volta ao corredor (início). O mundo é recarregado, então o Drifter volta ao
## lugar de origem; ao sair da sala para o labirinto a caçada recomeça com a
## carência de chegada (a regra de quando ele caça é a de _spawn_ai).
func _rebobinar_fita() -> void:
	Game.restore_last_save()
	var loc := _respawn_location()
	_load_location(loc, "", false)
	player.heal()
	player.set_cinematic(false)
	hud.clear_death_flash()
	hud.visible = true
	if world == null:
		return


## Trilha do labirinto segue a ameaça real: perseguição quando o Drifter está
## em cima ou à vista, tensão quando ele ronda perto, exploração quando some.
## Antes a trilha "chase" só tocava como evento das válvulas.
func _update_threat_music() -> void:
	var lvl: int = ele.threat_level()
	if lvl >= 2:
		_threat_calm_time = 0.0
		Music.play("chase", 0.8)
		return
	_threat_calm_time += 0.25
	if Music.state == "chase" and _threat_calm_time < 4.0:
		return
	Music.play("tension" if lvl == 1 else "explore", 2.0)


## O jogo só salva quando o jogador conclui um objetivo (Game.check_objective_save
## compara o passo/objetivo atual com o último salvo e grava um ponto de rebobinar).
func _save_if_objective_done() -> void:
	if mode != "game" or Game.story_bypass:
		return
	if Game.check_objective_save():
		_on_objective_saved()


func _on_objective_saved() -> void:
	if hud != null:
		hud.flash_saved()
	Audio.play_sfx("switch", -14.0)
	print("[SAVE] objetivo concluído — jogo salvo (%d pontos de rebobinar)" % Game.run_saves.size())


## Regra do autor (20/12): o elevador do labirinto só desaparece atrás do
## jogador quando o andar do labirinto em que ele está é o andar da missão
## ativa. Em qualquer outro andar — ou sem missão ativa, ou com a missão
## daquele andar já cumprida — o elevador permanece. Sem isso, quem viaja
## para um andar que não é o do objetivo fica sem a saída (soft block).
func _elevator_vanish_allowed() -> bool:
	if current_location != "labirinto":
		return false
	var here := int(Game.run.get("maze_floor", -2))
	var mission_floor: int = MISSIONS.active_floor()
	return mission_floor != -99 and mission_floor == here


## Mantém a regra viva enquanto o jogador está no labirinto: arma o sumiço
## quando o andar é o da missão e — se o elevador já tinha sumido e a missão
## mudou de andar (ou foi cumprida) — devolve o elevador ao vão, sem som e sem
## efeito, para o caminho de volta existir sempre. Só arma quando o jogador
## chegou pelo elevador (_elevator_vanish_entry_ok): saindo da sala para o
## labirinto o elevador fica (é por ele que se troca de andar).
func _sync_elevator_vanish_rule() -> void:
	if current_location != "labirinto" or world == null:
		_elevator_vanish_armed = false
		return
	if not _elevator_vanish_allowed():
		_elevator_vanish_armed = false
		if world.has_method("is_elevator_sealed") and bool(world.call("is_elevator_sealed")):
			if world.has_method("unseal_elevator"):
				world.call("unseal_elevator")
			if bool(Game.get_flag("elevator_disappeared", false)):
				Game.set_flag("elevator_disappeared", false)
		return
	if _elevator_vanish_entry_ok and not _elevator_vanish_armed:
		var sealed := world.has_method("is_elevator_sealed") and bool(world.call("is_elevator_sealed"))
		if not sealed and world.find_child("Elevator", true, false) != null:
			_elevator_vanish_armed = true
	if _elevator_vanish_armed:
		_update_elevator_vanish()


## A porta atrás de você não está mais lá (de verdade): quando o jogador já
## andou para longe do elevador do labirinto e a câmera não está virada para
## ele, o elevador inteiro é escondido e o vão vira parede — sem som, sem efeito.
func _update_elevator_vanish() -> void:
	if world == null or player == null:
		_elevator_vanish_armed = false
		return
	var ev := world.find_child("Elevator", true, false) as Node3D
	if ev == null or not _elevator_vanish_allowed():
		_elevator_vanish_armed = false
		return
	var door_pos := ev.global_position + Vector3(0.0, 1.2, 0.0)
	var eye := player.global_position + Vector3(0.0, 1.6, 0.0)
	var dist := Vector2(eye.x - door_pos.x, eye.z - door_pos.z).length()
	if dist < 3.6:
		return
	var look := -player.global_transform.basis.z
	var to_door := Vector3(door_pos.x - eye.x, 0.0, door_pos.z - eye.z).normalized()
	if look.dot(to_door) > 0.35:
		return
	_elevator_vanish_armed = false
	if world.has_method("seal_elevator"):
		world.call("seal_elevator")
	Game.set_flag("elevator_disappeared", true)
	if hud != null:
		hud.subtitle("A porta atrás de você não está mais lá.", 4.2)


func _fade_to(alpha: float, seconds: float) -> void:
	if fade == null:
		return
	var tw := create_tween()
	tw.tween_property(fade, "color:a", alpha, seconds)
	await tw.finished


## Presença no Discord: o texto vem do estado atual (modo + sala + andar). Roda a cada 1,5 s e na
## troca de sala; o módulo junta as mudanças e envia no máximo uma a cada 6 s. Sem spoiler: só o
## nome da sala e o andar, nada de objetivo, senha ou criatura.
func _discord_sync() -> void:
	if discord == null:
		return
	var details := ""
	var state := ""
	match mode:
		"title":
			details = "No menu principal"
		"boot":
			details = "Ligando o KALI-OS"
		"frame":
			details = "No KALI-OS"
			state = "Escolhendo uma fita"
		"intro":
			details = "Começando a fita"
			state = "Fita 01"
		"game":
			if world == null:
				return
			details = "Explorando: " + DiscordPresence.pretty_place(world.title)
			state = "Fita 01 · Andar " + Game.floor_label(int(Game.run.get("floor", 0)))
		_:
			return
	var key := details + "|" + state
	if key == _discord_key:
		return
	_discord_key = key
	discord.set_activity(details, state)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		# O jogo só grava save quando o jogador conclui um objetivo.
		pass


func _process(delta: float) -> void:
	var esc_now := Input.is_key_pressed(KEY_ESCAPE)
	if esc_now and not _esc_down:
		_handle_escape()
	_esc_down = esc_now
	if _traveling:
		_ride_hold_threat_tick()
	if _devlight:
		env_node.environment.ambient_light_energy = 2.5
		env_node.environment.volumetric_fog_enabled = false
		if vhs != null:
			vhs.visible = false
	if _rewind_active and not Input.is_action_pressed("rewind"):
		_stop_rewind()
	_rewind_cooldown = maxf(0.0, _rewind_cooldown - delta)
	_discord_clock -= delta
	if _discord_clock <= 0.0:
		_discord_clock = 1.5
		_discord_sync()
	if mode == "game":
		Game.add_playtime(delta)
		_save_check_clock -= delta
		if _save_check_clock <= 0.0:
			_save_check_clock = 0.4
			if not _ending_cutscene_on:
				_save_if_objective_done()
	# C2 — F3 (nicho): esconder-se por 1 s no labirinto do andar 6 libera o nicho.
	if mode == "game" and current_location == "labirinto" and int(Game.run.get("maze_floor", -2)) == 6 and player != null and is_instance_valid(player) and bool(player.hidden):
		if not bool(Game.get_flag("maze6_waited_hidden", false)):
			_c2_hide_timer += delta
			if _c2_hide_timer >= 1.0:
				Game.set_flag("maze6_waited_hidden", true)
				notify("Os passos passam lá fora... e somem. O nicho está livre.")
	else:
		_c2_hide_timer = 0.0
	if mode == "game" and current_location == "labirinto" and ele != null and is_instance_valid(ele) and not _modal:
		_threat_music_clock -= delta
		if _threat_music_clock <= 0.0:
			_threat_music_clock = 0.25
			_update_threat_music()
		_occlusion_clock -= delta
		if _occlusion_clock <= 0.0:
			_occlusion_clock = 0.2
			_update_creature_occlusion()
	if mode == "game" and not _modal and not _rewind_active and rewind != null:
		rewind.capture(delta)
	if mode == "game" and not _modal and not _ending_cutscene_on:
		# regra do elevador (só some no andar da missão) avaliada a 6,7 Hz:
		# não custa nada por quadro e reage em < 0,2 s à troca de missão.
		_elevator_sync_clock -= delta
		if _elevator_sync_clock <= 0.0:
			_elevator_sync_clock = 0.15
			_sync_elevator_vanish_rule()
	if _rewind_active:
		_rewind_clock += delta
		if _rewind_clock >= 0.1:
			_rewind_clock = 0.0
			_rewind_index = maxi(0, _rewind_index - 1)
			_rewind_view.texture = rewind.texture_at(_rewind_index)
			if _rewind_index == 0:
				_stop_rewind()
	if hud != null and player != null and mode == "game":
		hud.set_time(Game.playtime_text())
		hud.set_battery(player.battery_ratio())
		hud.set_breath(player.hidden and player.holding_breath)
		if not _modal and not player.cinematic:
			hud.set_prompt(player.current_prompt)
		else:
			hud.set_prompt("")
	if vhs_mat != null:
		var nv := 0.0
		if player != null:
			nv = player.nv_blend
		vhs_mat.set_shader_parameter("nv", nv)
	# A NV não é uma lanterna presa à câmera: sobe a exposição/ambiente
	# global enquanto o intensificador está ativo e volta ao normal ao desligar.
	if env_node != null and env_node.environment != null and not _devlight:
		var nv_env := 0.0
		if player != null:
			nv_env = clampf(player.nv_blend, 0.0, 1.0)
		if nv_env > 0.001:
			env_node.environment.ambient_light_energy = _ambient_base + nv_env * 0.35
			env_node.environment.tonemap_exposure = BASE_EXPOSURE + nv_env * 0.08
			_nv_env_applied = true
		elif _nv_env_applied:
			# Restaura uma vez, sem reescrever o ambiente em todos os frames.
			env_node.environment.ambient_light_energy = _ambient_base
			env_node.environment.tonemap_exposure = BASE_EXPOSURE
			_nv_env_applied = false
	if mode == "frame" or mode == "title":
		if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _input(event: InputEvent) -> void:
	# cutscene do final: quem trata as teclas (E/Espaço/Enter/Esc) é a própria
	# cutscene; o jogo não pode abrir pausa, mapa, rebobinar nem interagir.
	if _ending_cutscene_on:
		return
	# viagem do elevador em curso: nenhuma tecla abre mapa/acervo/diário/rebobinar
	if _traveling:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var early_key := (event as InputEventKey).keycode
		if early_key == KEY_ESCAPE and tablet != null and tablet.visible:
			tablet.close()
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("rewind") and mode == "game" and not _modal:
		_start_rewind()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_released("rewind") and _rewind_active:
		_stop_rewind()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		# Teclas lidas do InputMap (Game.ACTIONS): mapa = M, inventário/Acervo =
		# TAB, diário = J. O remapeamento em Opções acompanha sozinho.
		if event.is_action_pressed("map"):
			if mode == "game" and not _ending_cutscene_on and not _death_choice_open and not (choice != null and choice.visible):
				if map != null and map.is_active():
					map.close()
				elif not _modal:
					toggle_map()
				get_viewport().set_input_as_handled()
		elif event.is_action_pressed("inventory"):
			# Consome SEMPRE no jogo (antes do foco da UI): Tab não navega
			# controles, nem quando outro modal está aberto. Com o mapa aberto,
			# TAB não faz nada (o mapa fecha só com a tecla dele).
			if mode == "game" and not _ending_cutscene_on and not _death_choice_open and not (choice != null and choice.visible):
				if not (map != null and map.is_active()):
					toggle_inventory()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("journal"):
			if mode == "game" and not _ending_cutscene_on and not _death_choice_open and not (choice != null and choice.visible):
				toggle_journal()
				get_viewport().set_input_as_handled()
		elif (event as InputEventKey).keycode == KEY_TAB:
			# Tab não navega controles da UI enquanto o jogo está em cena.
			if mode == "game":
				get_viewport().set_input_as_handled()
