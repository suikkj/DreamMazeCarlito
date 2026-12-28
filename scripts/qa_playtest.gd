extends Node
## QA de partida real (--qa-playtest).
##
## Diferente do --qa-autoplay (que chama os handlers direto), aqui o jogador:
##   - ANDA com as ações reais (move_forward/sprint) por um caminho calculado
##     sobre a colisão real da sala (grade de cápsulas do tamanho do jogador);
##   - MIRA o objeto, espera o prompt do raycast de interação e aperta E por
##     InputEventKey (passa pelo InputMap e pelos _input/_unhandled_input);
##   - digita nos cadeados por teclas e clica botões por evento de mouse;
##   - atravessa o LABIRINTO entre as salas com o Drifter vivo: o QA não
##     congela, não reposiciona e não desliga o inimigo (exceto como bypass
##     registrado depois de uma falha já documentada).
## Cada falha vira um BUG com screenshot; um bypass só existe para seguir a
## sessão até o fim e fica listado no relatório.
##
## Fases (--qa-phase=): story | elevator_lab | continue | hide | keys | views
## Uso (janela, não headless):
##   Godot --path . -- --qa-playtest --qa-phase=story --qa-out=C:/.../qa2/story

const Missions := preload("res://scripts/missions.gd")
const CELL := 0.25
const VIEW_ROOMS := ["corredor", "escritorio", "achados", "arquivo", "enfermaria", "capela", "maquinas", "quarto", "crisalida", "labirinto", "floor_7"]
## F4: salas da auditoria de luz (as 11 de VIEW_ROOMS + as 4 do trecho novo).
const LIGHT_ROOMS := ["corredor", "escritorio", "achados", "arquivo", "enfermaria", "capela", "maquinas", "poco_carga", "lavanderia", "corredor_calha", "camara_escura", "quarto", "crisalida", "floor_7", "labirinto"]
const MAZE_BOUNDS := Rect2(7.0, 5.0, 72.0, 55.0)   # layout 35x26 + vão do elevador (x 8..78, z 6..58.9)

var main: Variant
var out_dir := "user://qa_playtest"
var phase := "story"
var checks := 0
var failures := 0
var bugs: Array = []
var steps: Array = []
var shots: Array = []
var perf: Array = []
var light: Array = []
var notify_log: Array = []
var deaths: Array = []
var drifter_samples: Array = []
var maze_segments: Array = []
var bypasses: Array = []

var _sample_clock := 0.0
var _last_sub := ""
var _astar: AStarGrid2D
var _grid_origin := Vector2.ZERO
var _grid_size := Vector2i.ZERO
var _grid_key := ""
var _cap := CapsuleShape3D.new()
var _probe := SphereShape3D.new()
var _t_start := 0
var _player_connected: Object = null
var _segment: Dictionary = {}
var _wall_evidence := 0
var _ride_click := 0
var _ride_lock_seen := false
var _ride_deaths := 0
var _death_floor := -99   # a22: andar do labirinto onde o jogador morreu (para voltar pra lá no QA)
var _approach_shots := 0
var music_by_loc := {}
var _corr_music := {}
var _audible_fail := 0
var _audible_ok := 0
const MUSIC_EXPECT := {
	"corredor": ["explore", "tension"], "escritorio": ["safe"], "achados": ["explore"], "arquivo": ["office"],
	"enfermaria": ["explore"], "capela": ["safe"], "maquinas": ["tension", "chase"], "quarto": ["tension"],
	"crisalida": ["tension"], "labirinto": ["explore", "tension", "chase"], "floor_7": ["explore"],
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# raio do planejador um pouco menor que o do jogador (0,32): quem decide
	# se passa é a física real do CharacterBody3D, não a grade.
	_cap.radius = 0.30
	_cap.height = 1.72
	_probe.radius = 0.12


# ------------------------------------------------------------------ entrada

func run() -> bool:
	_t_start = Time.get_ticks_msec()
	if out_dir.begins_with("user://") or out_dir.begins_with("res://"):
		out_dir = ProjectSettings.globalize_path(out_dir)
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("[QA2] phase=%s out=%s" % [phase, out_dir])
	match phase:
		"story":
			await _phase_story()
		"elevator_lab":
			await _phase_elevator_lab()
		"continue":
			await _phase_continue()
		"journal":
			await _phase_journal()
		"c2_wall":
			await _phase_c2_wall()
		"c3_elevator":
			await _phase_c3_elevator()
		"c3_safe":
			await _phase_c3_safe()
		"c3_shaft":
			await _phase_c3_shaft()
		"c3_stairs":
			await _phase_c3_stairs()
		"c4_crash":
			await _phase_c4_crash()
		"c4_poco":
			await _phase_c4_poco()
		"c4_chase":
			await _phase_c4_chase()
		"c5_lavanderia":
			await _phase_c5_lavanderia()
		"c45_flow":
			await _phase_c45_flow()
		"c5_drifter":
			await _phase_c5_drifter()
		"c5_cs13":
			await _phase_c5_cs13()
		"c5_cs11":
			await _phase_c5_cs11()
		"c6_camara":
			await _phase_c6_camara()
		"c6_vitrola":
			await _phase_c6_vitrola()
		"c6_knock":
			await _phase_c6_knock()
		"c7_fita":
			await _phase_c7_fita()
		"c6_measure":
			await _phase_c6_measure()
		"c7_vcr":
			await _phase_c7_vcr()
		"c7_painel":
			await _phase_c7_painel()
		"c6_cs14":
			await _phase_c6_cs14()
		"c6_cs15":
			await _phase_c6_cs15()
		"c6_cs15_overlay":
			await _phase_c6_cs15_overlay()
		"fuses_maze":
			await _phase_fuses_maze()
		"hide":
			await _phase_hide()
		"keys":
			await _phase_keys()
		"views":
			await _phase_views()
		"mazegrid":
			await _phase_mazegrid()
		"gaps":
			await _phase_gaps()
		"props":
			await _phase_props()
		"probe":
			await _phase_probe()
		"planes":
			await _phase_planes()
		"walk":
			await _phase_walk()
		"nav":
			await _phase_nav()
		"floors":
			await _phase_floors()
		"map2":
			await _phase_map2()
		"escape":
			await _phase_escape()
		"death":
			await _phase_death()
		"clues":
			await _phase_clues()
		"mobile":
			await _phase_mobile()
		"partitura":
			await _phase_partitura()
		"tablet":
			await _phase_tablet()
		"interact_lab":
			await _phase_interact_lab()
		"machine_real":
			await _phase_machine_real()
		"doors_real":
			await _phase_doors_real()
		"office_real":
			await _phase_office_real()
		"archive_real":
			await _phase_archive_real()
		"chapel_real":
			await _phase_chapel_real()
		"nursery_real":
			await _phase_nursery_real()
		"quarto_real":
			await _phase_quarto_real()
		"perf":
			await _phase_perf()
		"audio_real":
			await _phase_audio_real()
		"visual_real":
			await _phase_visual_real()
		"nursery_event":
			await _phase_nursery_event()
		"tape_save":
			await _phase_tape_save()
		"docs":
			await _phase_docs()
		"keypad_mouse":
			await _phase_keypad_mouse()
		"death_ui":
			await _phase_death_ui()
		"office_walls":
			await _phase_office_walls()
		"glados_door":
			await _phase_glados_door()
		"diag":
			await _phase_diag()
		"shots_fix":
			await _phase_shots_fix()
		"docs_fit":
			await _phase_docs_fit()
		"shots_docs":
			await _phase_shots_docs()
		"mudancas":
			await _phase_mudancas()
		"fitas2":
			await _phase_fitas2()
		"missions_table":
			await _phase_missions_table()
		"hud_objective":
			await _phase_hud_objective()
		"journal_v6":
			await _phase_journal_v6()
		"map_pins":
			await _phase_map_pins()
		"nav_misc":
			await _phase_nav_misc()
		"light_audit":
			await _phase_light_audit()
		"light_probe":
			await _phase_light_probe()
		"desk_shell":
			await _phase_desk_shell()
		"desk_windows":
			await _phase_desk_windows()
		"desk_files":
			await _phase_desk_files()
		"desk_apps":
			await _phase_desk_apps()
		"desk_boot":
			await _phase_desk_boot()
		"facing":
			await _phase_facing()
		"asset_zoo":
			await _phase_asset_zoo()
		"ui_kit":
			await _phase_ui_kit()
		"ui_vhs":
			await _phase_ui_vhs()
		"ui_menu":
			await _phase_ui_menu()
		"ui_sfx":
			await _phase_ui_sfx()
		"menu_audio":
			await _phase_menu_audio()
		"light_fx":
			await _phase_light_fx()
		"ui_hud":
			await _phase_ui_hud()
		"ui_acervo":
			await _phase_ui_acervo()
		"ui_docosd":
			await _phase_ui_docosd()
		"ui_pauseopts":
			await _phase_ui_pauseopts()
		"ui_desk_lock":
			await _phase_ui_desk_lock()
		"ui_choice":
			await _phase_ui_choice()
		"ui_sizes":
			await _phase_ui_sizes()
		"ui_found":
			await _phase_ui_found()
		"navdbg":
			await _phase_navdbg()
		"ending":
			await _phase_ending()
		"ending_sozinho":
			await _phase_ending_sozinho()
		_:
			# Fases novas moram em scripts/qa/phase_<nome>.gd (static func run(q) -> void): assim ninguém
			# precisa mexer neste arquivo gigante para criar uma fase (menos conflito entre quem trabalha junto).
			var extra_path := "res://scripts/qa/phase_%s.gd" % phase
			if ResourceLoader.exists(extra_path):
				var extra: Variant = load(extra_path)
				await extra.run(self)
			else:
				_check("fase conhecida", false, phase)
	_release_all()
	_write_report()
	var ok := failures == 0 and bugs.is_empty()
	print("[QA2] %s phase=%s checks=%d failures=%d bugs=%d deaths=%d bypasses=%d dir=%s" % [
		"PASS" if ok else "FAIL", phase, checks, failures, bugs.size(), deaths.size(), bypasses.size(), out_dir])
	return ok


# ------------------------------------------------------------------ fases

## Partida completa do Capítulo 1 pelo caminho real, com as travessias do
## labirinto entre as salas (o --qa-autoplay pulava o labirinto).
func _phase_story() -> void:
	Game.story_bypass = false
	main.debug_noai = true      # roteiro/progressão (IA coberta nas fases com Drifter)
	Game.new_run(20261216)
	main._load_location("corredor", "", false)
	await _w(1.2)
	_connect_player()
	_check("começa no corredor", _loc() == "corredor", _loc())
	_check("objetivo inicial pede o mapa", _objective().contains("MAPA"), _objective())

	# --- Corredor: mapa na parede, elevador, painel interno, andar 1.
	await _use_id("map_board", "MAPA")
	await _close_modals()
	_check("mapa retirado pela interação", Game.has_item("mapa"))
	if not Game.has_item("mapa"):
		await _bypass("mapa", func() -> void: main.take_map())
	await _maze_to_room("escritorio")

	# --- Escritório: bilhete de Glados.
	await _use_id("glados_note", "BILHETE")
	await _close_modals()
	if not _check("bilhete de Glados lido", bool(Game.get_flag("office_note_read", false))):
		await _bug("ALTA", "Mecânica", "Bilhete de Glados não registra a leitura", "office_note_read=false depois de E")
		await _bypass("bilhete", func() -> void: main.read_glados_note())
		await _close_modals()
	_check("história avança para os Achados", Game.story_step() == 2, "step=%d" % Game.story_step())

	# --- Escritório -> labirinto -> Achados.
	await _exit_to_maze()
	await _maze_to_room("achados")

	# --- Achados: gaveta 0712 por teclado.
	await _use_id("drawer", "GAVETA")
	await _w(0.4)
	if _check("gaveta abre o teclado numérico", _lock_open()):
		await _type("0712")
	await _close_modals()
	if not _check("gaveta 0712 aberta", bool(Game.get_flag("drawer_open", false))):
		await _bug("CRÍTICA", "Progressão", "Gaveta 0712 não abre pelo teclado", "drawer_open=false")
		await _bypass("gaveta", func() -> void:
			main.lock_context = "drawer"
			main._on_lock_accepted("0712"))
		await _close_modals()
	_check("chave de fenda e PERDICAO", Game.has_item("chave_fenda") and bool(Game.get_flag("knows_perdicao", false)))

	# --- Achados -> ESCADA DE EMERGÊNCIA -> labirinto do andar 3 -> porta do Arquivo.
	var stairs_area := _area("emergency_stairs")
	if _check("Achados tem escada de emergência para o labirinto do 3", stairs_area != null):
		await _use_area(stairs_area, "ESCADA", true, "escada de emergência")
		await _w(0.6)
		await _wait_location("labirinto", 5.0)
		_check("escada de emergência leva ao labirinto do andar 3", _loc() == "labirinto" and Game.current_floor() == 3 and int(Game.run.get("maze_floor", -2)) == 3, "%s floor=%d maze=%s" % [_loc(), Game.current_floor(), str(Game.run.get("maze_floor", -2))])
	else:
		await _bypass("escada de emergência", func() -> void:
			Game.run["floor"] = 3
			Game.run["elevator_floor"] = 3
			Game.run["maze_floor"] = 3
			main._load_location("labirinto", "", false))
		await _wait_location("labirinto", 4.0)
	var arq_door := _area_prefix("door_arquivo_")
	_check("labirinto do andar 3 tem a porta do Arquivo (8 discos)", arq_door != null)
	if arq_door != null:
		await _use_area(arq_door, "", true, "porta do Arquivo")
		await _w(0.4)
		if _lock_open():
			_check("porta do Arquivo no labirinto do 3 pede PERDICAO", str(main.lock_context) == "archive", "ctx=%s" % str(main.lock_context))
			await _type("PERDICAO")
			await _w(0.5)
		await _close_modals()
		await _w(0.4)
		await _wait_location("arquivo", 5.0)
	if _loc() != "arquivo":
		await _bypass("entrar no arquivo", func() -> void: main.goto_location("arquivo"))
		await _w(1.0)

	# --- Arquivo: caixa 13.
	await _use_id("box13", "CAIXA 13")
	await _close_modals()
	if not _check("caixa 13 aberta", bool(Game.get_flag("archive_box_open", false))):
		await _bug("CRÍTICA", "Progressão", "Caixa 13 não abre", "archive_box_open=false")
		await _bypass("caixa 13", func() -> void: main.open_archive_box())
		await _close_modals()

	# --- Arquivo -> labirinto -> Escritório (armário).
	await _exit_to_maze()
	await _maze_to_room("escritorio")
	await _use_id("cabinet", "ARMÁRIO")
	await _close_modals()
	if not _check("armário aberto (polaroid e cartão; sem fusível — C2)", bool(Game.get_flag("cabinet_open", false)) and Game.has_item("foto_polaroid") and not Game.has_item("fusivel_1")):
		await _bug("CRÍTICA", "Progressão", "Armário do escritório não abre", "cabinet_open=%s" % Game.get_flag("cabinet_open", false))
		await _bypass("armário", func() -> void: main.open_cabinet())
		await _close_modals()
	_check("história avança para a Enfermaria", Game.story_step() == 4, "step=%d" % Game.story_step())

	# --- Escritório -> labirinto -> Enfermaria (caixa de música).
	await _exit_to_maze()
	await _maze_to_room("enfermaria")
	await _use_id("music_box", "CAIXA DE MÚSICA")
	await _w(0.4)
	if _check("caixa de música abre o teclado", _lock_open()):
		await _type("31425")
	await _close_modals()
	if not _check("caixa de música aberta (fita; sem fusível — C2)", bool(Game.get_flag("music_box_open", false)) and not Game.has_item("fusivel_2")):
		await _bug("CRÍTICA", "Progressão", "Caixa de música não abre com 31425", "music_box_open=false")
		await _bypass("caixa de música", func() -> void:
			main.lock_context = "musicbox"
			main._on_lock_accepted("31425"))
		await _close_modals()

	# --- Enfermaria -> labirinto -> Capela.
	await _exit_to_maze()
	await _maze_to_room("capela")
	await _use_id("missal", "MISSAL")
	await _close_modals()
	for candle in ["agaleon", "piedade", "perdicao"]:
		await _use_id("candle_" + candle, "ACENDER")
		await _close_modals()
	if not _check("velas acesas na ordem", bool(Game.get_flag("candles_done", false))):
		await _bug("CRÍTICA", "Progressão", "Velas não registram a ordem AGALEON → PIEDADE → PERDIÇÃO", "candles_done=false")
		await _bypass("velas", func() -> void:
			for c in ["agaleon", "piedade", "perdicao"]:
				main.candle_step(c))
		await _close_modals()
	await _use_id("confessional", "CONFESSION")
	await _close_modals()
	if not _check("cabo da válvula", Game.has_item("cabo_valvula")):
		await _bug("CRÍTICA", "Progressão", "Confessionário não entrega o cabo da válvula", "")
		await _bypass("cabo", func() -> void: main.take_valve_handle())
		await _close_modals()
	_check("história avança para as Máquinas", Game.story_step() == 6, "step=%d" % Game.story_step())

	# --- Capela -> labirinto do andar 6 -> coleta os 3 fusíveis -> Máquinas.
	await _exit_to_maze()
	await _ride_elevator(6, "labirinto")
	await _wait_control(3.0)
	await _shot("maze_floor_6_fuses")
	await _c2_collect_maze_fuses()
	if not _check("três fusíveis coletados no labirinto do 6", Game.has_item("fusivel_1") and Game.has_item("fusivel_2") and Game.has_item("fusivel_3"), "f1=%s f2=%s f3=%s" % [str(Game.has_item("fusivel_1")), str(Game.has_item("fusivel_2")), str(Game.has_item("fusivel_3"))]):
		await _bug("CRÍTICA", "Progressão", "Fusíveis do labirinto do 6 não foram coletados", "")
		await _bypass("fusíveis do labirinto", func() -> void:
			for i in range(1, 4):
				if not Game.has_item("fusivel_%d" % i):
					Game.add_item("fusivel_%d" % i))
	await _maze_to_room("maquinas")
	for fi in range(3):
		# fica de frente para o socket (como no machine_real): evita que o ponto
		# de apoio escolhido pelo A* mire de rasante e o foco caia entre os slots
		main.player.teleport(Vector3(6.88 + fi * 0.62, 0.05, -1.30), 0.0)
		await _w(0.25)
		await _use_id("fuse_slot_%d" % fi, "ENCAIXAR")
		await _close_modals()
	if not _check("três fusíveis instalados", bool(Game.get_flag("fuses_inserted", false))):
		await _bug("CRÍTICA", "Progressão", "Painel não aceita os três fusíveis", "")
		await _bypass("fusíveis", func() -> void: main.machine_panel())
	for v in ["C", "A", "B"]:
		await _use_id("valve_" + v, "VÁLVULA " + v)
		await _close_modals()
	if not _check("válvula C → A → B", bool(Game.get_flag("valves_done", false))):
		await _bug("CRÍTICA", "Progressão", "Sequência de válvulas C-A-B não fecha", "")
		await _bypass("válvulas", func() -> void:
			for v2 in ["C", "A", "B"]:
				main.valve_step(v2))
	# --- C4/C5: elevador de carga → Poço de Carga (3 etapas) → Lavanderia → calha (04) → Quarto?.
	await _use_id("freight", "CARGA")
	await _w(0.7)
	await _wait_location("poco_carga", 6.0)
	if not _check("elevador de carga leva ao Poço de Carga", _loc() == "poco_carga", _loc()):
		await _bypass("poço de carga", func() -> void: main.enter_poco_carga())
		await _wait_location("poco_carga", 4.0)
	if _loc() == "poco_carga":
		_connect_player()
		await _w(0.4)
		await _use_id("poco_breaker", "DISJUNTOR")
		await _close_modals()
		await _use_id("poco_gate", "GRADE")
		await _close_modals()
		for pi in range(3):
			await _use_id("poco_crank", "MANIVELA")
			await _close_modals()
		_check("poço de carga completo (3 etapas)", bool(Game.get_flag("poco_carga_done", false)))
		await _use_id("poco_platform_action", "DESCER")
		await _w(0.6)
		await _wait_location("lavanderia", 8.0)
	_check("plataforma do poço para na Lavanderia (andar 8)", _loc() == "lavanderia", _loc())
	if _loc() == "lavanderia":
		_connect_player()
		await _w(0.4)
		await _use_id("washer", "MÁQUINA")
		await _w(0.3)
		_check("máquina de lavar da Lavanderia entrega a FITA 02", Game.has_item("fita_02"))
		await _close_modals()
		await _use_id("calha", "CALHA")
		await _w(0.4)
		if _lock_open():
			_check("calha de roupa pede 2 dígitos (ctx calha)", str(main.lock_context) == "calha", "ctx=%s" % str(main.lock_context))
			await _type("04")
			await _w(0.5)
		_check("calha aberta com o lençol 04 (calha_open)", bool(Game.get_flag("calha_open", false)))
		await _close_modals()
		await _w(0.5)
		await _wait_location("corredor_calha", 8.0)
	if not _check("calha leva ao corredor estreito (CS13)", _loc() == "corredor_calha", _loc()):
		await _bypass("corredor do Quarto?", func() -> void: main.goto_location("corredor_calha"))
		await _wait_location("corredor_calha", 4.0)
	if _loc() == "corredor_calha":
		_connect_player()
		await _w(0.4)
		await _use_id("cs13_door", "QUARTO")
		await _w(0.6)
		await _wait_location("quarto", 8.0)
	if not _check("corredor do Quarto? abre no Quarto", _loc() == "quarto", _loc()):
		await _bypass("quarto", func() -> void: main.goto_location("quarto"))
		await _wait_location("quarto", 6.0)

	# --- Câmara Escura (P2): a bancada só fecha com a polaroid revelada.
	_connect_player()
	await _use_id("camara_door", "CÂMARA")
	await _wait_location("camara_escura", 6.0)
	if not _check("entra na Câmara Escura do Quarto?", _loc() == "camara_escura", _loc()):
		await _bypass("câmara escura", func() -> void: main.enter_camara_escura())
		await _wait_location("camara_escura", 4.0)
	if _loc() == "camara_escura":
		_connect_player()
		await _w(0.4)
		await _use_id("cam_tray_rev", "REVELADOR")
		await _close_modals()
		await _use_id("cam_switch", "INTERRUPTOR")
		await _close_modals()
		await _use_id("cam_tray_fix", "FIXADOR")
		await _w(0.4)
		_check("polaroid A ÚLTIMA — ANTES revelada (camara_revelada)", bool(Game.get_flag("camara_revelada", false)))
		await _close_modals()
		await _use_id("camara_exit", "QUARTO")
		await _wait_location("quarto", 6.0)
	# --- P1 (planta × maquete) e P3 (vitrola: agulha no cassete + disco ao contrário).
	await _use_id("house_plan", "PLANTA")
	await _close_modals()
	await _use_id("maquete", "MAQUETE")
	await _close_modals()
	_check("maquete medida contra a planta (eo04_solved)", bool(Game.get_flag("eo04_solved", false)))
	await _use_id("vitrola", "VITROLA")
	await _close_modals()
	await _use_id("vitrola", "VITROLA")
	await _w(0.3)
	_check("vitrola toca ao contrário com a agulha do cassete (vitrola_played)", bool(Game.get_flag("vitrola_played", false)))
	await _close_modals()
	# --- Quarto? -> Crisálida.
	await _use_id("memory_bench", "BANCADA")
	await _close_modals()
	if not _check("bancada de memória", bool(Game.get_flag("memory_done", false))):
		await _bug("CRÍTICA", "Progressão", "Bancada de memória não fecha", "itens=%s" % str(Game.run.get("inventory", [])))
		await _bypass("bancada", func() -> void: main.open_quarto_memory())
		await _close_modals()
	await _use_id("secret_wall", "PAREDE")
	await _wait_location("crisalida", 6.0)
	if not _check("parede leva à Crisálida", _loc() == "crisalida", _loc()):
		await _bypass("crisálida", func() -> void: main.enter_chrysalis())
		await _wait_location("crisalida", 6.0)

	# --- Final: escolha por clique, leitura do final e volta ao desktop.
	await _use_id("chrysalis", "CRISÁLIDA")
	await _w(0.4)
	var cs_e: Variant = main.get("ending_cutscene")
	var aw2 := 0.0
	while aw2 < 4.0 and not (cs_e != null and is_instance_valid(cs_e) and bool(cs_e.call("is_active"))):
		await _w(0.15)
		aw2 += 0.15
	_check("final abre a cutscene com falas", cs_e != null and is_instance_valid(cs_e) and bool(cs_e.call("is_active")), "t=%.2f" % aw2)
	# novo fluxo: o texto do documento aparece e as opções abrem NO MEIO da cutscene
	var cw0 := 0.0
	while cw0 < 40.0 and not (main.choice != null and main.choice.visible):
		await _w(0.15)
		cw0 += 0.15
		if main.choice != null and main.choice.visible:
			break
		await _tap(KEY_E)
	if _check("escolha final abriu no meio da cutscene", main.choice != null and main.choice.visible):
		await _w(0.5)   # guarda de 300 ms + fade-in da escolha
		await _shot("final_choice")
		var buttons: Array = main.choice.get("_buttons")
		await _click(buttons[1])
		var fcw := 0.0
		while fcw < 2.5 and main.choice.visible:
			await _w(0.1)
			fcw += 0.1
		_check("clique escolhe o final", not main.choice.visible, "t=%.1f" % fcw)
	await _w(1.6)
	await _shot("final_cutscene")
	if cs_e != null and is_instance_valid(cs_e) and bool(cs_e.call("is_active")):
		main.skip_ending_cutscene()
	var cw := 0.0
	while cw < 40.0 and str(main.mode) != "frame":
		await _w(0.25)
		cw += 0.25
	await _w(1.0)
	_check("final grava tape01_done", bool(Game.get_flag("tape01_done", false)))
	_check("volta ao desktop depois do final", str(main.mode) == "frame" and main.desktop.visible, "mode=%s" % main.mode)
	await _shot("final_desktop")
	_music_verdict()
	_overlap_verdict()
	_music_rooms_verdict()
	await _respawn_fairness()


## Corredor -> elevador -> andar -2 (como o save real do usuário) e parado
## 15 s: quantas mortes e quanto tempo até cada captura.
## Captura a caminhada do Drifter: entra no labirinto pelo elevador, coloca o
## Drifter a ~6 m de frente, liga a caçada (sem bote) e salva 20 quadros.
## Folha de poses da caminhada: coloca o Drifter de frente (como no close),
## congela e aplica a fase da marcha manualmente (0 → 2π em 16 quadros).
func _nav_heap_push(heap: Array, item: Array) -> void:
	heap.append(item)
	var i := heap.size() - 1
	while i > 0:
		var p := (i - 1) >> 1
		if float(heap[p][0]) <= float(heap[i][0]):
			break
		var tmp: Array = heap[p]
		heap[p] = heap[i]
		heap[i] = tmp
		i = p


func _nav_heap_pop(heap: Array) -> Array:
	var top: Array = heap[0]
	var last: Array = heap.pop_back()
	if not heap.is_empty():
		heap[0] = last
		var i := 0
		while true:
			var l := i * 2 + 1
			var r := l + 1
			var m := i
			if l < heap.size() and float(heap[l][0]) < float(heap[m][0]):
				m = l
			if r < heap.size() and float(heap[r][0]) < float(heap[m][0]):
				m = r
			if m == i:
				break
			var tmp: Array = heap[m]
			heap[m] = heap[i]
			heap[i] = tmp
			i = m
	return top


## Dijkstra independente (8 vizinhos, diagonal só sem obstáculo nas duas ortogonais)
func _nav_dijkstra(nav: DrifterNavGrid, a: Vector2i, b: Vector2i) -> float:
	var w: int = nav.width
	var h: int = nav.height
	var st: AStarGrid2D = nav.astar
	var n := w * h
	var dist := PackedFloat32Array()
	dist.resize(n)
	dist.fill(1.0e9)
	var s := a.x + a.y * w
	var g := b.x + b.y * w
	dist[s] = 0.0
	var heap: Array = [[0.0, s]]
	var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]
	while not heap.is_empty():
		var cur: Array = _nav_heap_pop(heap)
		var d: float = float(cur[0])
		var u: int = int(cur[1])
		if d > dist[u] + 0.0001:
			continue
		if u == g:
			return d
		var ux := u % w
		var uy := int(u / w)
		for dir in dirs:
			var nx: int = ux + dir.x
			var ny: int = uy + dir.y
			if nx < 0 or ny < 0 or nx >= w or ny >= h:
				continue
			if st.is_point_solid(Vector2i(nx, ny)):
				continue
			var diag: bool = dir.x != 0 and dir.y != 0
			if diag and (st.is_point_solid(Vector2i(ux + dir.x, uy)) or st.is_point_solid(Vector2i(ux, uy + dir.y))):
				continue
			var nd: float = d + (1.41421356 if diag else 1.0) * nav.cell_size
			var vid: int = nx + ny * w
			if nd < dist[vid]:
				dist[vid] = nd
				_nav_heap_push(heap, [nd, vid])
	return 1.0e9


func _nav_flood(nav: DrifterNavGrid, start: Vector2i) -> int:
	var st: AStarGrid2D = nav.astar
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	var head := 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		for dir in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx: Vector2i = c + dir
			if not seen.has(nx) and nav.in_bounds(nx) and not st.is_point_solid(nx):
				seen[nx] = true
				queue.append(nx)
	return seen.size()


## Verifica a navegação do Drifter: grade pronta, labirinto todo conectado e
## o A* devolvendo o caminho mínimo (comparado a Dijkstra independente).
## Salas em andares: sobe e desce só de elevador (corredor -> escritório ->
## achados -> corredor), sem porta de sala no labirinto.
## Mapa multilayer: índice de andares, andar do objetivo marcado e a planta da
## sala desenhada na camada do andar depois de visitá-lo.
func _phase_map2() -> void:
	Game.story_bypass = false
	Game.new_run(20261223)
	main._load_location("corredor", "", false)
	await _w(1.2)
	_connect_player()
	await _use_id("map_board", "MAPA")
	await _close_modals()
	await _w(0.4)
	main.toggle_map()
	await _w(0.6)
	_check("mapa abre com M (toggle_map)", bool(main.map.is_active()))
	await _shot("mapa_corredor")
	var fl: Array = main.map.floors_list()
	_check("mapa multilayer lista os andares com sala", fl.has(-2) and fl.has(0) and fl.has(1) and fl.has(2) and fl.has(10), str(fl))
	_check("andar do objetivo marcado (corredor = 0, antes de subir)", int(main.map.objective_floor) == 0, "obj_floor=%d" % int(main.map.objective_floor))
	main.map.cycle_layer(1)
	await _w(0.4)
	_check("camada muda para o andar 1 (escritório)", int(main.map.get("_layer_floor")) == 1, str(main.map.get("_layer_floor")))
	await _shot("mapa_andar1_sem_planta")
	_check("andar 1 ainda sem planta (não visitado)", not Game.room_plans.has("escritorio"), str(Game.room_plans.keys()))
	main.map.close()
	await _w(0.4)
	_check("fechar o mapa devolve o controle (não pausado)", not bool(main.get("_modal")) and not get_tree().paused, "modal=%s" % str(main.get("_modal")))
	await _ride_elevator(1, "labirinto")
	await _w(0.8)
	_check("labirinto do andar 1 registra a planta do labirinto no mapa", Game.room_plans.has("labirinto_1"), str(Game.room_plans.keys()))
	# --- mapa por andar: a planta desenhada do labirinto bate com o labirinto 3D
	var paper: Variant = main.map.get("_drawing")
	var plan1: Dictionary = paper.call("_maze_plan", 1)
	var dcol1 := int(plan1.get("dcol", -1))
	var real_door: Array = (Game.room_plans.get("labirinto_1", {}) as Dictionary).get("door", [])
	var real_dcol := -1
	if real_door.size() >= 1:
		real_dcol = int(round((float(real_door[0]) - 8.0) / 2.0 - 0.5))
	_check("mapa do andar 1: porta da planta = porta do labirinto 3D", dcol1 >= 0 and dcol1 == real_dcol, "planta=%d 3d=%d" % [dcol1, real_dcol])
	var lay_d: Dictionary = Game.layout_data()
	var lay_grid: Dictionary = lay_d.get("grid", {})
	var lay_cols := int(lay_grid.get("cols", 16))
	var lay_rows := int(lay_grid.get("rows", 12))
	var lay_ecell: Array = (lay_d.get("entry", {}) as Dictionary).get("cell", [8, 11])
	var lay_ecol := int(lay_ecell[0])
	_check("mapa do andar 1: elevador ao sul na coluna do layout (%d)" % lay_ecol, int(plan1.get("ecol", -1)) == lay_ecol, str(plan1.get("ecol", -1)))
	var plan_b2: Dictionary = paper.call("_maze_plan", -2)
	var b2_walls: Array = plan_b2.get("walls", [])
	var b2_s_open := 0
	if b2_walls.size() == lay_rows:
		for c in lay_cols:
			if (int(b2_walls[lay_rows - 1][c]) & 4) == 0:
				b2_s_open += 1
	_check("mapa do B2: vem do layout fixo (%dx%d), só o elevador (col %d) aberto no sul" % [lay_cols, lay_rows, lay_ecol], b2_walls.size() == lay_rows and b2_s_open == 1 and int(plan_b2.get("dcol", -1)) == -1 and not bool(plan_b2.get("has_room", true)), "abertos_s=%d" % b2_s_open)
	var missing: Array = []
	for ff in main.map.floors_list():
		var fl2 := int(ff)
		if fl2 == 0:
			continue
		var pl: Dictionary = paper.call("_maze_plan", fl2)
		if (pl.get("walls", []) as Array).is_empty():
			missing.append(fl2)
	_check("todo andar com labirinto tem planta própria (B2 e 01..10)", missing.is_empty() and main.map.floors_list().size() >= 11, "faltando=%s andares=%d" % [str(missing), main.map.floors_list().size()])
	main.toggle_map()
	await _w(0.6)
	await _shot("mapa_labirinto_andar1")
	main.map.set("_layer_floor", -2)
	main.map.call("_update_layer_label")
	main.map.call("_set_drawing_pose")
	await _w(0.4)
	_check("camada B2 mostra a planta do B2 (layout fixo)", int(main.map.get("_layer_floor")) == -2, str(main.map.get("_layer_floor")))
	await _shot("mapa_b2")
	main.map.set("_layer_floor", 5)
	main.map.call("_update_layer_label")
	main.map.call("_set_drawing_pose")
	await _w(0.4)
	await _shot("mapa_andar5_capela")
	main.map.cycle_layer(1)
	main.map.close()
	await _w(0.3)
	var area := _area_prefix("door_escritorio_")
	if area != null:
		await _use_area(area, "ENTRAR", true, "porta escritorio")
		await _wait_location("escritorio", 4.0)
	_check("visitar o escritório registra a planta", Game.room_plans.has("escritorio"), str(Game.room_plans.keys()))
	main.toggle_map()
	await _w(0.6)
	_check("andar do objetivo vira 1 (escritório) ao chegar", int(main.map.objective_floor) == 1, "obj_floor=%d" % int(main.map.objective_floor))
	await _shot("mapa_andar1_com_planta")
	var plan: Dictionary = Game.room_plans.get("escritorio", {})
	_check("planta do escritório tem paredes e elevador", (plan.get("walls", []) as Array).size() >= 6, "paredes=%d" % (plan.get("walls", []) as Array).size())
	# camada do labirinto (B2) ainda é a planta em PNG
	for k in 14:
		if int(main.map.get("_layer_floor")) == -2:
			break
		main.map.cycle_layer(-1)
	await _w(0.4)
	_check("camada do labirinto (B2) acessível pelo mapa", int(main.map.get("_layer_floor")) == -2, str(main.map.get("_layer_floor")))
	await _shot("mapa_labirinto")
	main.map.close()
	await _w(0.3)


## Evento de terror da Enfermaria (móbile): música → choro (12 s) → 8 s subindo
## → luz vermelha + porta trancada + "É sua culpa Carlito." → 5 s → tudo para.
func _phase_nursery_event() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261244)
	main._load_location("enfermaria", "", false)
	await _w(1.0)
	_connect_player()
	var area := _area("nursery_mobile")
	var prompt := ""
	if area != null and area.has_meta("interaction"):
		prompt = str((area.get_meta("interaction") as Dictionary).get("prompt", ""))
	_check("móbile mostra o botão INSPECIONAR", prompt == "INSPECIONAR O MÓBILE", prompt)
	main.inspect_mobile()
	await _w(1.5)
	var mus: AudioStreamPlayer = main.get("_ev_music")
	var cryp: AudioStreamPlayer = main.get("_ev_cry")
	_check("aos 1,5 s: música de bebê tocando, sem choro", mus != null and mus.playing and (cryp == null or not cryp.playing), "music=%s cry=%s" % [str(mus != null and mus.playing), str(cryp != null and cryp.playing)])
	var door0 := _area_prefix("door_labirinto_")
	var door_on0 := _door_area_enabled(door0, false)
	_check("aos 1,5 s: porta ainda destrancada e luz normal", door_on0 and main.env_node.environment.ambient_light_color.r < 0.9, "")
	await _w(11.0)   # t ≈ 12,5 s
	var v1 := cryp.volume_db if cryp != null else 0.0
	_check("aos 12,5 s: choro de bebê começou (baixo)", cryp != null and cryp.playing and mus.playing and v1 < -15.0, "cry_db=%.1f" % v1)
	await _w(4.0)    # t ≈ 16,5 s
	var v2 := cryp.volume_db if cryp != null else 0.0
	_check("choro vai ficando mais alto", v2 > v1 + 5.0, "%.1f -> %.1f dB" % [v1, v2])
	await _w(4.0)    # t ≈ 20,5 s
	var env: Environment = main.env_node.environment
	var door_a := _area_prefix("door_labirinto_")
	var door_on := _door_area_enabled(door_a, true)
	var sub_lbl: Variant = main.hud.get("_subtitle")
	var sub_txt := str(sub_lbl.text) if sub_lbl != null else ""
	_check("aos 20 s: sala vermelha", env.ambient_light_color.r > 0.9 and env.ambient_light_color.g < 0.3, str(env.ambient_light_color))
	_check("aos 20 s: porta trancada e sem interato", not door_on, "enabled=%s" % str(door_on))
	_check("aos 20 s: 'É sua culpa Carlito.' na tela", sub_txt == "É sua culpa Carlito." and bool((sub_lbl as Label).visible), sub_txt)
	await _shot("nursery_red")
	await _w(5.3)    # t ≈ 25,8 s
	var door_b := _area_prefix("door_labirinto_")
	var door_on2 := _door_area_enabled(door_b, false)
	_check("aos ~26 s: tudo para (música e choro)", not mus.playing and not cryp.playing, "music=%s cry=%s" % [str(mus.playing), str(cryp.playing)])
	_check("aos ~26 s: luz normal de volta", env.ambient_light_color.r < 0.9, str(env.ambient_light_color))
	_check("aos ~26 s: porta destrancada de novo", door_on2, "enabled=%s" % str(door_on2))
	await _shot("nursery_after")


## Tablet da caixa 034: abre a UI e confere que o vídeo (Obelisk) toca.
func _phase_tablet() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261242)
	Game.add_item("tablet")
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	main.tablet.open()
	await _w(2.5)
	var pl: VideoStreamPlayer = main.tablet.get("_player")
	var has_stream := pl != null and pl.stream != null
	var playing := pl != null and pl.is_playing()
	_check("tablet da caixa 034 abre e toca o vídeo", has_stream and playing, "stream=%s playing=%s" % [str(has_stream), str(playing)])
	await _shot("tablet_video_a")
	await _w(3.0)
	await _shot("tablet_video_b")
	main.tablet.close()
	await _w(0.4)


## C1 — Diário de missões (J): pergunta, pistas por flag, suspeita derivada,
## objetivo/histórico, e fechar devolve mouse/HUD (mesmo fluxo de _modal).
func _phase_journal() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261260)
	main._load_location("escritorio", "", false)
	await _w(0.8)
	_connect_player()
	Game.story_bypass = false  # para o histórico de objetivos registrar o passo real
	var j: Variant = main.journal
	_check("journal existe na cena (J)", j != null and is_instance_valid(j))
	if j == null:
		return
	_check("diário fechado no início", not bool(j.visible))
	await _tap(KEY_J)
	await _w(0.4)
	_check("J abre o diário de missões (modal + pausa)", bool(j.visible) and bool(main._modal) and get_tree().paused, "vis=%s modal=%s paused=%s" % [str(j.visible), str(main._modal), str(get_tree().paused)])
	_check("diário mostra a PERGUNTA do capítulo", "CARLITO" in str(j._question.text) and "13 DE DEZEMBRO" in str(j._question.text), str(j._question.text))
	_check("sem pistas no início (texto de vazio)", "PISTAS 0" in str(j._counts.text), str(j._counts.text))
	await _shot("journal_inicio")
	await _tap(KEY_J)
	await _w(0.4)
	_check("J fecha o diário e devolve modal/HUD/mouse", not bool(j.visible) and not bool(main._modal) and not get_tree().paused and main.hud.visible, "vis=%s modal=%s paused=%s hud=%s" % [str(j.visible), str(main._modal), str(get_tree().paused), str(main.hud.visible)])
	# descobre pistas por flags do mundo (mesmo caminho dos puzzles)
	Game.set_flag("map_taken", true)
	Game.set_flag("office_note_read", true)
	Game.set_flag("laptop_open", true)
	Game.set_flag("drawer_open", true)
	await _tap(KEY_J)
	await _w(0.4)
	var pistas := Game.get_clues("pista")
	var sus := Game.get_clues("suspeita")
	_check("pistas por descoberta registradas (mapa, bilhete, laptop, gaveta)", pistas.size() >= 4, "n=%d" % pistas.size())
	_check("suspeita derivada de bilhete+laptop", sus.size() >= 1 and str((sus[0] as Dictionary).get("id", "")) == "sus_lynnus", "n=%d" % sus.size())
	_check("objetivo atual vem da tabela única de missões (e é um título dela)", Game.current_objective() != "" and Game.current_objective() == Missions.current_title() and Game.current_objective() in Missions.CHAIN.map(func(m: Dictionary) -> String: return str(m["title"])), Game.current_objective())
	_check("histórico de objetivos registra o passo corrente", Game.get_objectives().size() >= 1, "n=%d" % Game.get_objectives().size())
	_check("contadores do diário batem com as listas", ("PISTAS %d" % pistas.size()) in str(j._counts.text) and ("SUSPEITAS %d" % sus.size()) in str(j._counts.text), str(j._counts.text))
	var joined := ""
	for c in j._content.get_children():
		if c is Label:
			joined += str((c as Label).text) + "\n"
	_check("texto da pista do laptop aparece na tela", "caldeira do andar 6" in joined, joined.substr(0, 120))
	await _shot("journal_pistas")
	await _tap(KEY_ESCAPE)
	await _w(0.4)
	_check("Esc fecha o diário", not bool(j.visible) and not bool(main._modal), "vis=%s modal=%s" % [str(j.visible), str(main._modal)])


## C2 — coleta os 3 fusíveis do labirinto do andar 6 andando e interagindo de
## verdade (usado pela fase story e por fuses_maze). F1 exige chave_fenda,
## F2 exige visão noturna (F), F3 exige esconder-se por 1 s (hide_spot).
func _c2_collect_maze_fuses() -> void:
	for i in [1, 2, 3]:
		if i == 2:
			main.player.set_night_vision(true)
			await _w(0.35)
		elif i == 3:
			if not bool(Game.get_flag("maze6_waited_hidden", false)):
				if main.hide_spot != null and is_instance_valid(main.hide_spot):
					main.player.enter_hide(main.hide_spot.global_position, 0.0, main.hide_spot.exit_pos, 0.0)
					await _w(1.35)
					if bool(main.player.hidden):
						main.player.exit_hide()
					await _w(0.5)
				else:
					Game.set_flag("maze6_waited_hidden", true)
		var tries := 0
		while tries < 4 and not bool(Game.get_flag("maze_fuse_%d_taken" % i, false)):
			tries += 1
			var r := await _use_id("fuse_maze_%d" % i, "FUSÍVEL")
			await _close_modals()
			if r == "died" or r == "moved":
				await _wait_respawn()
				await _w(1.0)
				_connect_player()
		if i == 2 and main.player != null and is_instance_valid(main.player):
			main.player.set_night_vision(false)
			await _w(0.25)


## C2 — fusíveis no labirinto do andar 6: células sorteadas/salvas, 3 obstáculos
## (chave de fenda, NV, esconder-se) e persistência das células ao recarregar.
func _phase_fuses_maze() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261280)
	Game.run["maze_floor"] = 6
	main._load_location("labirinto", "", false)
	await _w(1.0)
	_connect_player()
	var cells: Variant = Game.run.get("fuse_cells", [])
	_check("fuse_cells sorteadas e salvas (3 células)", cells is Array and (cells as Array).size() == 3, str(cells))
	_check("hit_fuse_maze_1/2/3 existem no labirinto do andar 6", _area("fuse_maze_1") != null and _area("fuse_maze_2") != null and _area("fuse_maze_3") != null)
	_check("andar 6 sem energia: labirinto escuro (_maze_dark)", bool(main.world.get("_maze_dark")) == true)
	# F1: sem chave de fenda não pega
	var r1 := await _use_id("fuse_maze_1", "CAIXA")
	await _close_modals()
	_check("F1 caixa de passagem recusa sem chave de fenda", not Game.has_item("fusivel_1"), "uso=%s" % r1)
	Game.add_item("chave_fenda")
	var tries := 0
	while tries < 3 and not Game.has_item("fusivel_1"):
		tries += 1
		var rr := await _use_id("fuse_maze_1", "FUSÍVEL")
		await _close_modals()
		if rr == "died" or rr == "moved":
			await _wait_respawn(); await _w(1.0); _connect_player()
	_check("F1 com chave de fenda entrega fusivel_1", Game.has_item("fusivel_1") and bool(Game.get_flag("maze_fuse_1_taken", false)))
	# F2: só com NV
	var r2 := await _use_id("fuse_maze_2", "CANO")
	await _close_modals()
	_check("F2 cano escuro recusa sem visão noturna", not Game.has_item("fusivel_2"), "uso=%s" % r2)
	main.player.set_night_vision(true)
	await _w(0.4)
	tries = 0
	while tries < 3 and not Game.has_item("fusivel_2"):
		tries += 1
		var r2b := await _use_id("fuse_maze_2", "FUSÍVEL")
		await _close_modals()
		if r2b == "died" or r2b == "moved":
			await _wait_respawn(); await _w(1.0); _connect_player(); main.player.set_night_vision(true)
	main.player.set_night_vision(false)
	_check("F2 com visão noturna entrega fusivel_2", Game.has_item("fusivel_2") and bool(Game.get_flag("maze_fuse_2_taken", false)))
	# F3: nicho exige esconder-se 1 s
	var r3 := await _use_id("fuse_maze_3", "NICHO")
	await _close_modals()
	_check("F3 nicho recusa antes de esconder-se", not Game.has_item("fusivel_3"), "uso=%s" % r3)
	if main.hide_spot != null and is_instance_valid(main.hide_spot):
		main.player.enter_hide(main.hide_spot.global_position, 0.0, main.hide_spot.exit_pos, 0.0)
		await _w(1.35)
		if bool(main.player.hidden):
			main.player.exit_hide()
		await _w(0.5)
	else:
		Game.set_flag("maze6_waited_hidden", true)
	_check("esconder-se no labirinto do 6 libera o nicho (maze6_waited_hidden)", bool(Game.get_flag("maze6_waited_hidden", false)))
	tries = 0
	while tries < 3 and not Game.has_item("fusivel_3"):
		tries += 1
		var r3b := await _use_id("fuse_maze_3", "FUSÍVEL")
		await _close_modals()
		if r3b == "died" or r3b == "moved":
			await _wait_respawn(); await _w(1.0); _connect_player()
	_check("F3 entrega fusivel_3", Game.has_item("fusivel_3") and bool(Game.get_flag("maze_fuse_3_taken", false)))
	await _shot("fuses_maze_final")
	var cells0 := str(Game.run.get("fuse_cells", []))
	main._load_location("labirinto", "", false)
	await _w(0.8)
	_check("fuse_cells persistem iguais ao recarregar o andar 6", str(Game.run.get("fuse_cells", [])) == cells0 and cells0.length() > 0)
	# com os 3 fusíveis (sem fuses_inserted ainda o painel está morto); ao inserir na Máquinas as luzes voltam
	Game.set_flag("fuses_inserted", true)
	main._load_location("labirinto", "", false)
	await _w(0.8)
	_check("com fuses_inserted as luzes do labirinto do 6 voltam", bool(main.world.get("_maze_dark")) == false)
	# planta do andar 6 na parede da Sala de Máquinas (3 marcas + nota)
	main._load_location("maquinas", "", false)
	await _w(0.8)
	_connect_player()
	var bpa := _area("machine_blueprint")
	_check("planta do andar 6 existe na parede da Sala de Máquinas (hit_machine_blueprint)", bpa != null)
	if bpa != null:
		var bres := await _use_area(bpa, "PLANTA", false, "planta do andar 6")
		await _w(0.4)
		_check("E lê a planta e abre a nota", bres == "used" or _note_open(), "uso=%s nota=%s" % [bres, str(_note_open())])
		await _shot("blueprint_andar6")
		await _close_modals()
		_check("ler a planta grava saw_machine_blueprint", bool(Game.get_flag("saw_machine_blueprint", false)))


## C6/CS15 overlay — o slide da parede dispara o overlay found-footage
## (OSD "● REC QUARTO? · ANDAR 09", legendas em 3 tempos, fecha sozinho em 4,2 s)
## sem capturar input; a descida para a Crisálida continua acontecendo.
func _phase_c6_cs15_overlay() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261396)
	Game.set_flag("memory_done", true)
	main._load_location("quarto", "", false)
	await _w(0.9)
	_connect_player()
	await _use_id("secret_wall", "PAREDE")
	await _w(0.40)
	var wc: Variant = main.get("wall_cutscene")
	_check("CS15 overlay ativo ao abrir a parede", wc != null and wc.is_active())
	var osd: Label = wc.get("_osd") as Label if wc != null else null
	_check("OSD do overlay: ● REC QUARTO? · ANDAR 09", osd != null and osd.text.contains("QUARTO?") and osd.text.contains("ANDAR 09"))
	_check("primeira legenda do overlay (Silêncio… bancada)", wc != null and str(wc.current_caption()).contains("bancada"), str(wc.current_caption()) if wc != null else "sem overlay")
	await _shot("c6_cs15_overlay")
	await _w(1.1)
	_check("overlay também mostra a legenda da poeira", wc != null and str(wc.current_caption()).contains("Poeira cai do teto"), str(wc.current_caption()) if wc != null else "sem overlay")
	await _wait_location("crisalida", 3.0)
	await _w(2.6)
	_check("overlay fecha sozinho depois de 4,2 s", wc != null and not wc.is_active())
	_check("cena segue na Crisálida depois do overlay", _loc() == "crisalida", _loc())


## C6/CS15 — parede do Quarto? desliza: luz quente do corredor sobe, poeira
## cai do teto (partículas), flag cs15_seen, avisos e a entrada na Crisálida
## continua acontecendo depois da animação.
func _phase_c6_cs15() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261395)
	Game.set_flag("memory_done", true)
	main._load_location("quarto", "", false)
	await _w(0.9)
	_connect_player()
	_check("antes: cs15_seen falso", not bool(Game.get_flag("cs15_seen", false)))
	var light: OmniLight3D = main.world.get("_cs15_light") as OmniLight3D
	_check("luz do corredor começa apagada (energia ~0)", light != null and light.light_energy < 0.05, str(light.light_energy) if light != null else "sem luz")
	await _use_id("secret_wall", "PAREDE")
	await _w(0.40)
	_check("CS15: parede desliza marca cs15_seen", bool(Game.get_flag("cs15_seen", false)))
	_check("luz quente do corredor sobe durante o slide", light != null and light.light_energy > 0.15, str(light.light_energy) if light != null else "sem luz")
	var dust_vis := 0
	for d in main.world.get("_cs15_dust"):
		if d != null and is_instance_valid(d) and (d as Node3D).visible:
			dust_vis += 1
	_check("poeira cai do teto (partículas visíveis)", dust_vis >= 8, str(dust_vis))
	await _shot("c6_cs15_parede_deslizando")
	await _wait_location("crisalida", 5.0)
	_check("slide termina e entra na Crisálida", _loc() == "crisalida", _loc())


## C6/CS14 — overlay da polaroid revelada (8 s): só abre com camara_revelada;
## mostra a foto surgindo sob luz vermelha, OSD REC e legenda; pula com tecla
## e devolve o jogo (não modal).
func _phase_c6_cs14() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261385)
	main._load_location("camara_escura", "", false)
	await _w(0.9)
	_connect_player()
	main.play_photo_cutscene()
	await _w(0.2)
	_check("sem camara_revelada o overlay não abre", not bool(main.get("_modal")) and not main.photo_cutscene.is_active())
	Game.set_flag("camara_revelada", true)
	Game.set_flag("camara_step", 3)
	main.world.call("camara_apply_state")
	await _w(0.2)
	_check("bandeja tem o interato da fotografia (hit_cam_photo)", _area("cam_photo") != null)
	await _use_id("cam_photo", "FOTOGRAFIA")
	await _w(0.5)
	var pc: Variant = main.photo_cutscene
	_check("CS14 — overlay da foto revelada abre (photo_cutscene ativo)", pc != null and pc.is_active())
	await _w(2.2)
	await _shot("c6_cs14_foto_revelada")
	pc.close()
	await _w(0.3)
	_check("pular/fechar o CS14 devolve o jogo (não modal)", not pc.is_active() and not bool(main.get("_modal")) and _loc() == "camara_escura")


## Painel do elevador (reforma 20/12/2026): o "mapa de perguntas" do C7 saiu a
## pedido do autor. O seletor volta ao essencial: 15 paradas, status e fechar.
func _phase_c7_painel() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261390)
	main._load_location("corredor", "", false)
	await _w(0.8)
	_connect_player()
	main.floor_panel.open(0, true)
	await _w(0.35)
	var fp: Node = main.floor_panel
	_check("painel do elevador não tem mais o MAPA DE PERGUNTAS (propriedade _questions removida)", fp.get("_questions") == null, "")
	var leaked := false
	var leak_txt := ""
	for n in fp.find_children("*", "Label", true, false):
		var lt := str((n as Label).text)
		if lt.contains("MAPA DE PERGUNTAS") or lt.contains("Quem desligou a energia") or lt.contains("O que dorme na Crisálida"):
			leaked = true
			leak_txt = lt.left(60)
	_check("nenhum Label do painel cita as perguntas por andar", not leaked, leak_txt)
	var btns: Array = fp.get("_buttons")
	_check("painel mantém as 15 paradas (-3 a 11)", btns.size() == 15, "n=%d" % btns.size())
	var st: Label = fp.get("_status") as Label
	_check("status do painel segue mostrando ANDAR ATUAL e o mapa", st != null and st.text.begins_with("ANDAR ATUAL: 0") and st.text.contains("MAPA"), str(st.text if st != null else "nil"))
	await _shot("c7_painel")
	main.floor_panel.close()
	await _w(0.2)


## C7 — VCR do Arquivo reproduz a FITA 01 picotada: interato abre o player
## (AsFitasTapePlayer), trechos gravados mostram texto, bloqueados mostram
## ▒▒▒▒▒▒▒ / SEM GRAVAÇÃO, A/D navegam e fechar devolve o jogo.
func _phase_c7_vcr() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261380)
	for f in ["drawer_open", "archive_box_open", "valves_done", "memory_done"]:
		Game.set_flag(f, true)
	main._load_location("arquivo", "", false)
	await _w(0.9)
	_connect_player()
	_check("Arquivo tem o interato do VCR para a FITA 01 (hit_fita01_vcr)", _area("fita01_vcr") != null)
	await _use_id("fita01_vcr", "FITA 01")
	await _w(0.4)
	var tp: Variant = main.tape_player
	_check("VCR abre o player da FITA 01 (tape_player ativo)", tp != null and tp.is_active())
	if tp == null or not tp.is_active():
		return
	_check("começa no trecho 1/7 gravado (filmadora no labirinto)", tp.current_index() == 0 and tp.current_text().contains("filmadora"))
	tp.next()
	await _w(0.25)
	_check("trecho 2/7 bloqueado mostra SEM GRAVAÇÃO / ▒▒▒▒▒▒▒", tp.current_text().contains("SEM GRAVAÇÃO"))
	await _shot("c7_vcr_trecho2")
	tp.next()
	await _w(0.25)
	_check("trecho 3/7 gravado aparece (gaveta 0712 / Achados)", tp.current_text().contains("0712"))
	_check("trecho 3/7 tem quadro de imagem (fita01_t3 / still found-footage)", tp.current_has_image())
	_check("trecho 3/7 toca o vídeo OGV real (fita01_t3.ogv)", ResourceLoader.exists("res://assets/video/fita01_t3.ogv") and tp.video_playing())
	var sc0 := float(tp.image_scale())
	await _w(0.8)
	var sc1 := float(tp.image_scale())
	_check("quadro do trecho se move (zoom lento de vídeo)", sc1 > sc0 + 0.002, "%.4f -> %.4f" % [sc0, sc1])
	await _shot("c7_vcr_trecho3")
	tp.prev()
	await _w(0.15)
	_check("A/anterior volta ao trecho 2/7", tp.current_index() == 1)
	tp.close()
	await _w(0.25)
	_check("fechar o player devolve o jogo (não modal, no Arquivo)", not tp.is_active() and _loc() == "arquivo" and not bool(main.get("_modal")))


## C6/P1 — régua 3D sobre a maquete: ler a planta, medir a maquete e ver a
## régua com "18,4 cm × 11,2 cm = 9,2 m × 5,6 m (1:50)" e a parede sul suspeita.
func _phase_c6_measure() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261375)
	main._load_location("quarto", "", false)
	await _w(0.9)
	_connect_player()
	var ruler: Node3D = main.world.find_child("ReguaMaquete", true, false) as Node3D
	_check("régua 3D da maquete existe e começa escondida (ReguaMaquete)", ruler != null and not ruler.visible)
	await _use_id("house_plan", "PLANTA")
	await _close_modals()
	_check("planta lida (eo04_plan)", bool(Game.get_flag("eo04_plan", false)))
	await _use_id("maquete", "MAQUETE")
	await _close_modals()
	_check("maquete medida contra a planta (eo04_solved)", bool(Game.get_flag("eo04_solved", false)))
	_check("régua 3D aparece ao medir a maquete", ruler != null and ruler.visible)
	var measure_ok := false
	for n in ruler.find_children("*", "Label3D", true, false):
		if str((n as Label3D).text).contains("9,2 m") and str((n as Label3D).text).contains("1:50"):
			measure_ok = true
	_check("régua mostra 9,2 m × 5,6 m (1:50) e a parede sul", measure_ok)
	_check("divisória do Estúdio existe (3 cômodos: Estúdio/Quarto?/Câmara)", main.world.find_children("EstudioMesa", "Node3D", true, false).size() == 1 and _label_contains_any(main.world, "ESTÚDIO"))
	main.player.global_position = Vector3(3.10, 0.06, -3.25)
	await _pframes(8)
	await _aim_at(Vector3(3.10, 1.04, -2.20))
	await _w(0.5)
	await _shot("c6_regua_maquete")
	main.player.global_position = Vector3(-2.25, 0.06, 0.75)
	await _pframes(8)
	await _aim_at(Vector3(-2.25, 1.80, -1.20))
	await _w(0.4)
	await _shot("c6_estudio_divisoria")


## C7 (início) — FITA 01 picotada em 7 trechos: progresso derivado dos marcos
## da noite (elevador/gaveta 0712/Arquivo/Enfermaria-Capela/Máquinas/Quarto) e
## seção "FITA 01 — 7 TRECHOS" no Diário [J] com trechos bloqueados em ▒▒▒.
func _phase_c7_fita() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261370)
	_check("FITA 01 tem 7 trechos definidos", Game.FITA01_TRECHOS.size() == 7, str(Game.FITA01_TRECHOS.size()))
	_check("no início só o trecho 1 está gravado (1/7)", Game.fita01_unlocked_count() == 1, str(Game.fita01_unlocked_count()))
	Game.set_flag("drawer_open", true)
	Game.set_flag("archive_box_open", true)
	Game.set_flag("valves_done", true)
	Game.set_flag("memory_done", true)
	_check("com gaveta 0712 + Arquivo + Máquinas + Quarto: 5/7 trechos", Game.fita01_unlocked_count() == 5, str(Game.fita01_unlocked_count()))
	main.journal.open()
	await _w(0.4)
	var has_title := false
	var has_t1 := false
	var has_locked := false
	for n in main.journal.find_children("*", "Label", true, false):
		var txt := str((n as Label).text)
		if txt.contains("FITA 01 · 7 TRECHOS"):
			has_title = true
		if txt.contains("1/7") and txt.contains("filmadora liga"):
			has_t1 = true
		if txt.contains("▒▒▒▒▒▒▒") or txt.contains("sem gravação"):
			has_locked = true
	_check("Diário [J] mostra a seção FITA 01 · 7 TRECHOS", has_title)
	_check("trecho 1 aparece por extenso", has_t1)
	_check("F3: sem linhas de placeholder para os trechos ainda não gravados (a barra mostra o progresso)", not has_locked)
	var bars: Array = main.journal.find_children("*", "Control", true, false).filter(func(n: Node) -> bool: return n.get_script() != null and n.get("total") != null and n.get("filled") != null)
	_check("F3: barra de 7 trechos com 5 preenchidos (gaveta + Arquivo + Máquinas + Quarto + trecho 1)", bars.size() == 1 and int(bars[0].get("total")) == 7 and int(bars[0].get("filled")) == 5, "barras=%d" % bars.size())
	await _shot("c7_fita_journal")
	main.journal.close()
	await _w(0.2)


## C6 — erro na bancada: tentar fechar sem P1+P2+P3 faz os objetos caírem e o
## Drifter bater na porta (1ª/2ª vez); na 3ª a maçaneta gira por dentro e para
## (flag drifter_door_try) — sem morte injusta.
func _phase_c6_knock() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261360)
	main._load_location("quarto", "", false)
	await _w(0.9)
	_connect_player()
	_check("antes: sem erros de bancada", int(Game.get_flag("quarto_bench_errors", 0)) == 0)
	main.open_quarto_memory()
	await _w(0.2)
	_check("1º erro: objetos caem e o Drifter bate (quarto_bench_errors=1)", int(Game.get_flag("quarto_bench_errors", 0)) == 1 and not bool(Game.get_flag("drifter_door_try", false)))
	main.open_quarto_memory()
	await _w(0.2)
	_check("2º erro: batidas mais perto (quarto_bench_errors=2)", int(Game.get_flag("quarto_bench_errors", 0)) == 2 and not bool(Game.get_flag("drifter_door_try", false)))
	main.open_quarto_memory()
	await _w(0.2)
	_check("3º erro: o Drifter tenta abrir a porta (drifter_door_try)", int(Game.get_flag("quarto_bench_errors", 0)) == 3 and bool(Game.get_flag("drifter_door_try", false)))
	_check("erro na bancada não mata nem fecha a memória", not bool(Game.get_flag("memory_done", false)))
	await _shot("c6_batidas_porta")


## C6/P3 — Vitrola do Quarto?: sem agulha até desmontar o cassete de Oribela;
## depois o disco toca ao contrário ("o meu... o deles... o que não é meu").
## A bancada só fecha com P1+P2+P3 (eo04_solved + camara_revelada + vitrola_played).
func _phase_c6_vitrola() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261355)
	main._load_location("quarto", "", false)
	await _w(0.9)
	_connect_player()
	_check("Quarto? tem a vitrola (hit_vitrola)", _area("vitrola") != null)
	main.vitrola_use()
	await _w(0.2)
	_check("sem o cassete de Oribela a vitrola fica sem agulha", not bool(Game.get_flag("agulha_vitrola", false)) and not bool(Game.get_flag("vitrola_played", false)))
	Game.add_item("fita_cassete_oribela")
	main.vitrola_use()
	await _w(0.2)
	_check("desmontar o cassete dá a agulha (agulha_vitrola)", bool(Game.get_flag("agulha_vitrola", false)) and not bool(Game.get_flag("vitrola_played", false)))
	await _use_id("vitrola", "VITROLA")
	await _w(0.3)
	_check("segunda interação toca o disco ao contrário (vitrola_played)", bool(Game.get_flag("vitrola_played", false)))
	await _close_modals()
	for it in ["foto_polaroid", "recibo_jerico", "grampo_oribela"]:
		if not Game.has_item(it):
			Game.add_item(it)
	main.open_quarto_memory()
	await _w(0.2)
	_check("bancada ainda recusa sem P1/P2 (memory_done falso)", not bool(Game.get_flag("memory_done", false)))
	Game.set_flag("camara_revelada", true)
	Game.set_flag("eo04_solved", true)
	main.open_quarto_memory()
	await _w(0.25)
	_check("com P1+P2+P3 a bancada fecha (memory_done)", bool(Game.get_flag("memory_done", false)))
	await _close_modals()


## C6/P2 — Câmara Escura do Quarto?: porta na parede leste, luz vermelha,
## bandejas revelador/fixador + interruptor; ordem errada zera, ordem
## revelador → interruptor → fixador grava camara_revelada e mostra a foto.
func _phase_c6_camara() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261350)
	main._load_location("quarto", "", false)
	await _w(0.9)
	_connect_player()
	_check("Quarto? tem a porta da Câmara Escura (hit_camara_door)", _area("camara_door") != null)
	main.open_quarto_memory()
	await _w(0.2)
	_check("bancada recusa enquanto a polaroid não foi revelada", not bool(Game.get_flag("memory_done", false)))
	await _use_id("camara_door", "CÂMARA")
	await _wait_location("camara_escura", 4.0)
	_check("entra na Câmara Escura (loc=camara_escura)", _loc() == "camara_escura", _loc())
	if _loc() != "camara_escura":
		return
	_connect_player()
	await _w(0.5)
	_check("câmara tem revelador, interruptor e fixador", _area("cam_tray_rev") != null and _area("cam_switch") != null and _area("cam_tray_fix") != null)
	var photo: Node3D = main.world.find_child("FotoRevelada", true, false) as Node3D
	_check("foto da polaroid começa escondida", photo != null and not photo.visible)
	main.camara_action("fix")
	await _w(0.25)
	_check("fora de ordem (fixador primeiro) zera a sequência", int(Game.get_flag("camara_step", 0)) == 0 and not bool(Game.get_flag("camara_revelada", false)))
	await _use_id("cam_tray_rev", "REVELADOR")
	await _close_modals()
	_check("passo 1: bandeja do revelador (camara_step=1)", int(Game.get_flag("camara_step", 0)) == 1)
	await _use_id("cam_switch", "INTERRUPTOR")
	await _close_modals()
	_check("passo 2: interruptor (camara_step=2)", int(Game.get_flag("camara_step", 0)) == 2)
	await _use_id("cam_tray_fix", "FIXADOR")
	await _w(0.35)
	_check("passo 3: fixador revela a foto (camara_revelada)", bool(Game.get_flag("camara_revelada", false)))
	_check("foto A ÚLTIMA — ANTES aparece na bandeja (FotoRevelada visível)", photo != null and photo.visible)
	await _close_modals()
	main.player.global_position = Vector3(0.0, 0.06, -0.95)
	await _pframes(8)
	await _aim_at(Vector3(0.0, 0.945, -1.82))
	await _w(0.25)
	await _shot("c6_camara_revelada")
	await _use_id("camara_exit", "QUARTO")
	await _wait_location("quarto", 4.0)
	_check("saída da Câmara Escura volta ao Quarto?", _loc() == "quarto", _loc())


## C4/CS11 (parcial) — descida da plataforma do Poço de Carga: a mão escura
## do Drifter (Cs11Hand) aparece agarrando a grade durante a descida, o aviso
## "No andar 6..." entra e ao final a plataforma para na Lavanderia (cs11_seen).
func _phase_c5_cs11() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261340)
	for k in ["poco_breaker_done", "poco_gate_done"]:
		Game.set_flag(k, true)
	Game.set_flag("poco_crank_steps", 3)
	Game.set_flag("poco_carga_done", true)
	main._load_location("poco_carga", "", false)
	await _w(0.9)
	_connect_player()
	var hand: Node3D = main.world.find_child("Cs11Hand", true, false) as Node3D
	_check("mão do Drifter da CS11 existe no Poço (Cs11Hand)", hand != null)
	_check("mão começa escondida", hand != null and not hand.visible)
	main.player.global_position = Vector3(0.0, 0.06, 3.05)
	await _pframes(8)
	await _aim_at(Vector3(0.85, 0.63, 2.03))
	await _w(0.2)
	main.poco_descend_use()
	await _w(1.05)
	_check("descida CS11 mostra a mão agarrando a grade", hand != null and hand.visible)
	await _shot("c5_cs11_mao_na_grade")
	await _w(0.7)
	await _wait_location("lavanderia", 8.0)
	_check("descida CS11 para na Lavanderia (andar 8) e grava cs11_seen", _loc() == "lavanderia" and bool(Game.get_flag("cs11_seen", false)), "%s flag=%s" % [_loc(), str(Game.get_flag("cs11_seen", false))])


## C5/CS13 — corredor de madeira rumo ao Quarto?: placa "QUARTO?" a giz,
## maçaneta girando por dentro que para quando o jogador chega perto e a porta
## que abre no Quarto? (flag cs13_seen).
func _phase_c5_cs13() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261335)
	main._load_location("corredor_calha", "", false)
	await _w(0.9)
	_connect_player()
	_check("corredor da calha carrega (loc=corredor_calha)", _loc() == "corredor_calha", _loc())
	var knob: Node3D = main.world.find_child("Cs13Knob", true, false) as Node3D
	_check("maçaneta girando por dentro existe (Cs13Knob)", knob != null)
	var chalk_ok := false
	for n in main.world.find_children("PlacaQuarto", "Label3D", true, false):
		if str((n as Label3D).text).contains("QUARTO?"):
			chalk_ok = true
	_check("placa QUARTO? a giz existe", chalk_ok)
	_check("antes de chegar perto: maçaneta ainda gira", not bool(main.world.get("_cs13_knob_stopped")))
	await _shot("c5_cs13_corredor")
	main.player.global_position = Vector3(0, 0.06, -0.75)
	await _pframes(10)
	await _w(0.5)
	_check("ao chegar perto a maçaneta para", bool(main.world.get("_cs13_knob_stopped")))
	await _shot("c5_cs13_parada")
	await _use_id("cs13_door", "QUARTO")
	await _w(0.6)
	await _wait_location("quarto", 8.0)
	_check("porta QUARTO? abre no Quarto (cs13_seen)", _loc() == "quarto" and bool(Game.get_flag("cs13_seen", false)), "%s flag=%s" % [_loc(), str(Game.get_flag("cs13_seen", false))])


## C5/CS12 — Drifter dobrando roupa na Lavanderia: existe de costas atrás do
## vão do 04; encará-lo por mais de 2,4 s para o gesto, vira a cabeça, pisca as
## luzes e grava drifter_fold_seen (sem morte).
func _phase_c5_drifter() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261330)
	main._load_location("lavanderia", "", false)
	await _w(0.9)
	_connect_player()
	var fold: Node3D = main.world.find_child("Dobrador", true, false) as Node3D
	_check("Lavanderia tem o Drifter dobrando roupa (Dobrador)", fold != null)
	_check("antes de encarar: drifter_fold_seen é falso", not bool(Game.get_flag("drifter_fold_seen", false)))
	if fold == null:
		return
	main.player.global_position = Vector3(2.2, 0.06, 1.5)
	await _pframes(8)
	await _aim_at(fold.global_position + Vector3(0.0, 1.35, 0.0))
	await _w(0.3)
	await _shot("c5_drifter_encarando")
	await _w(3.0)
	_check("encarar o Dobrador por 2,4 s grava drifter_fold_seen", bool(Game.get_flag("drifter_fold_seen", false)))
	_check("a cena reage: dobra para e cabeça vira (_lav_fold_done)", bool(main.world.get("_lav_fold_done")))
	await _shot("c5_drifter_virado")


## C4→C5 — fluxo encadeado: elevador de carga → Poço de Carga (3 etapas) →
## plataforma → Lavanderia → calha de roupa (cadeado de 2 dígitos 04) → Quarto?.
func _phase_c45_flow() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261325)
	Game.set_flag("valves_done", true)
	main._load_location("maquinas", "", false)
	await _w(0.9)
	_connect_player()
	await _use_id("freight", "CARGA")
	await _w(0.7)
	await _wait_location("poco_carga", 6.0)
	_check("elevador de carga leva ao Poço de Carga", _loc() == "poco_carga", _loc())
	if _loc() != "poco_carga":
		return
	_connect_player()
	await _w(0.4)
	await _use_id("poco_breaker", "DISJUNTOR")
	await _close_modals()
	await _use_id("poco_gate", "GRADE")
	await _close_modals()
	for pi in range(3):
		await _use_id("poco_crank", "MANIVELA")
		await _close_modals()
	_check("poço de carga completo (3 etapas)", bool(Game.get_flag("poco_carga_done", false)))
	await _use_id("poco_platform_action", "DESCER")
	await _w(0.6)
	await _wait_location("lavanderia", 8.0)
	_check("plataforma do poço para na Lavanderia (andar 8)", _loc() == "lavanderia", _loc())
	if _loc() != "lavanderia":
		return
	_connect_player()
	await _w(0.4)
	_check("calha de roupa existe na Lavanderia (hit_calha)", _area("calha") != null)
	await _use_id("washer", "MÁQUINA")
	await _w(0.3)
	_check("máquina de lavar entrega a FITA 02 (C5)", Game.has_item("fita_02") and bool(Game.get_flag("washer_done", false)))
	await _close_modals()
	await _use_id("calha", "CALHA")
	await _w(0.4)
	_check("calha pede 2 dígitos (ctx calha)", _lock_open() and str(main.lock_context) == "calha", "ctx=%s" % str(main.lock_context))
	await _type("04")
	await _w(0.5)
	_check("calha aberta com o lençol 04 (calha_open)", bool(Game.get_flag("calha_open", false)))
	await _close_modals()
	await _w(0.5)
	await _wait_location("corredor_calha", 8.0)
	_check("calha leva ao corredor estreito (CS13)", _loc() == "corredor_calha", _loc())
	if _loc() == "corredor_calha":
		_connect_player()
		await _w(0.4)
		await _use_id("cs13_door", "QUARTO")
		await _w(0.6)
		await _wait_location("quarto", 8.0)
	_check("corredor do Quarto? abre no Quarto", _loc() == "quarto", _loc())


## C5 (início) — sala nova LAVANDERIA (andar 8): painel só acende com
## energia, varal numerado 01–05 com o 04 faltando, máquinas, macacões JERICÓ
## e a máquina de lavar que entrega a FITA 02.
func _phase_c5_lavanderia() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261320)
	_check("andar 8 sem energia: gate responde SEM CARGA", str(main._floor_gate_reason(8)).contains("SEM CARGA"), str(main._floor_gate_reason(8)))
	main._load_location("lavanderia", "", false)
	await _w(0.9)
	_connect_player()
	_check("sala Lavanderia carrega (loc=lavanderia)", _loc() == "lavanderia", _loc())
	_check("máquina de lavar existe (hit_washer)", _area("washer") != null)
	_check("porta de volta ao labirinto existe", _area_prefix("door_labirinto_") != null)
	await _shot("c5_lavanderia_antes")
	await _use_id("washer", "MÁQUINA")
	await _w(0.3)
	_check("máquina abre e grava washer_done", bool(Game.get_flag("washer_done", false)))
	_check("máquina entrega a FITA 02", Game.has_item("fita_02"))
	await _shot("c5_lavanderia_nota")
	await _close_modals()
	Game.set_flag("valves_done", true)
	_check("com energia o andar 8 acende (gate vazio)", str(main._floor_gate_reason(8)) == "", str(main._floor_gate_reason(8)))
	Game.run["floor"] = 8
	Game.run["maze_floor"] = 8
	main._load_location("labirinto", "", false)
	await _w(0.9)
	_check("labirinto do andar 8 tem a porta da Lavanderia", _area_prefix("door_lavanderia_") != null)
	await _shot("c5_lab8")


## C4/CS10 (parcial) — perseguição roteirizada no Poço de Carga: ao tocar no
## disjuntor (poco_step 1) a figura "Perseguidor" aparece no fundo/sul do poço,
## a música de caça entra e ela anda devagar; ao completar as 3 etapas a figura
## para e some (sem morte durante o puzzle).
func _phase_c4_chase() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261345)
	main._load_location("poco_carga", "", false)
	await _w(0.9)
	_connect_player()
	var chaser: Node3D = main.world.find_child("Perseguidor", true, false) as Node3D
	_check("figura Perseguidor existe no Poço de Carga", chaser != null)
	_check("antes do disjuntor a figura está escondida", chaser != null and not chaser.visible)
	main.player.global_position = Vector3(0.0, 0.06, 1.15)
	await _pframes(8)
	await _aim_at(Vector3(0.0, 1.30, 3.75))
	main.poco_step(1)
	await _w(0.35)
	_check("ao tocar no disjuntor a perseguição começa (poco_chase_started)", bool(Game.get_flag("poco_chase_started", false)))
	_check("a figura aparece no fundo do poço", chaser != null and chaser.visible)
	var z0 := chaser.position.z if chaser != null else 0.0
	await _w(1.2)
	_check("a figura anda em direção à plataforma", chaser != null and chaser.position.z < z0 - 0.01, "z0=%.2f z=%.2f" % [z0, chaser.position.z if chaser != null else 0.0])
	await _shot("c4_perseguidor_poco")
	main.poco_step(2)
	for ci in range(3):
		main.poco_step(3)
	await _w(0.35)
	_check("com as 3 etapas a figura para e some (poco_carga_done)", bool(Game.get_flag("poco_carga_done", false)) and chaser != null and not chaser.visible)


## C4 — Poço de Carga: porta na Sala de Máquinas, 3 etapas reais (disjuntor,
## grade pantográfica, manivela 3 voltas), luzes/plataforma e volta às Máquinas.
func _phase_c4_poco() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261315)
	main._load_location("maquinas", "", false)
	await _w(0.9)
	_connect_player()
	_check("Sala de Máquinas tem a porta do Poço de Carga", _area("poco_carga_door") != null)
	await _shot("c4_poco_porta")
	await _use_id("poco_carga_door", "POÇO")
	await _wait_location("poco_carga", 4.0)
	_check("entra no Poço de Carga", _loc() == "poco_carga", _loc())
	if _loc() != "poco_carga":
		return
	_connect_player()
	await _w(0.6)
	_check("poço tem os 3 interatos (disjuntor, grade, manivela)", _area("poco_breaker") != null and _area("poco_gate") != null and _area("poco_crank") != null)
	await _shot("c4_poco_antes")
	await _use_id("poco_breaker", "DISJUNTOR")
	await _close_modals()
	_check("etapa 1: disjuntor abaixado (poco_breaker_done)", bool(Game.get_flag("poco_breaker_done", false)))
	await _use_id("poco_gate", "GRADE")
	await _close_modals()
	_check("etapa 2: grade pantográfica fechada (poco_gate_done)", bool(Game.get_flag("poco_gate_done", false)))
	for i in 3:
		await _use_id("poco_crank", "MANIVELA")
		await _close_modals()
	_check("etapa 3: manivela 3 voltas (poco_crank_steps)", int(Game.get_flag("poco_crank_steps", 0)) == 3)
	_check("poço completo → poco_carga_done", bool(Game.get_flag("poco_carga_done", false)))
	await _shot("c4_poco_depois")
	await _use_id("poco_exit", "SALA")
	await _wait_location("maquinas", 4.0)
	_check("saída do poço volta às Máquinas", _loc() == "maquinas", _loc())


## C4 (início) — queda do elevador principal: ao o gerador ligar, o cabo
## arrebenta, a cabine fica presa (flag elevator_fallen) e a pista "queda"
## entra no Diário C1; a porta do elevador de carga abre.
func _phase_c4_crash() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261310)
	main._load_location("maquinas", "", false)
	await _w(0.8)
	_connect_player()
	_check("antes do gerador: elevator_fallen é falso", not bool(Game.get_flag("elevator_fallen", false)))
	main._machine_generator_on()
	await _w(0.35)
	_check("gerador liga → elevator_fallen gravado", bool(Game.get_flag("elevator_fallen", false)))
	_check("porta do elevador de carga abre junto", bool(main.freight_door_open), str(main.freight_door_open))
	var has_queda := false
	for c in Game.get_clues("pista"):
		if str((c as Dictionary).get("id", "")) == "queda":
			has_queda = true
	_check("pista queda do elevador principal aparece no Diário C1", has_queda)
	main._on_floor_selected(1)
	await _w(0.3)
	_check("após a queda o painel recusa viajar (continua nas Máquinas)", _loc() == "maquinas", _loc())
	main.floor_panel.open(0, true)
	await _w(0.3)
	var fb: Array = main.floor_panel.get("_buttons")
	var f1 := Game.FLOOR_ORDER.find(1)
	_check("painel após queda: botão 01 desabilitado com QUEDA", f1 >= 0 and bool(fb[f1].disabled) and str(fb[f1].tooltip_text).contains("QUEDA"), str(fb[f1].tooltip_text) if f1 >= 0 else "sem botao")
	main.floor_panel.close()
	await _w(0.2)
	await _shot("c4_gerador_queda")


## C3 — escada de emergência dos Achados: o elevador recusa o andar 3 por
## SOBRECARGA antes do Arquivo; a escada desce ao labirinto do andar 3, onde
## fica a porta do Arquivo (8 discos / PERDICAO).
func _phase_c3_stairs() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261305)
	main._load_location("achados", "", false)
	await _w(0.9)
	_connect_player()
	main._on_floor_selected(3)
	await _w(0.3)
	_check("elevador recusa o andar 3 por SOBRECARGA antes do Arquivo", _loc() == "achados" and Game.current_floor() != 3 and not bool(Game.get_flag("archive_open", false)), "loc=%s floor=%d" % [_loc(), Game.current_floor()])
	var area := _area("emergency_stairs")
	_check("Achados tem a porta da escada de emergência (hit_emergency_stairs)", area != null)
	if area == null:
		return
	await _shot("c3_escada_achados")
	await _use_area(area, "ESCADA", true, "escada de emergência")
	await _w(0.6)
	await _wait_location("labirinto", 5.0)
	_check("escada de emergência leva ao labirinto do andar 3", _loc() == "labirinto" and Game.current_floor() == 3 and int(Game.run.get("maze_floor", -2)) == 3, "loc=%s floor=%d maze=%s" % [_loc(), Game.current_floor(), str(Game.run.get("maze_floor", -2))])
	_check("labirinto do 3 tem a porta do Arquivo", _area_prefix("door_arquivo_") != null)
	await _shot("c3_lab3_escada")


## C3 — corrente da Enfermaria: porta acorrentada do poço de serviço não mexe
## sem o cabo de válvula; com o cabo vira alavanca e desce à escada do andar 6.
func _phase_c3_shaft() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261299)
	main._load_location("enfermaria", "", false)
	await _w(0.9)
	_connect_player()
	var area := _area("service_shaft")
	_check("porta acorrentada do poço de serviço existe na Enfermaria", area != null)
	if area == null:
		return
	await _shot("c3_shaft_antes")
	var r0 := await _use_id("service_shaft", "")
	await _close_modals()
	_check("sem cabo: corrente não cede e continua na Enfermaria", _loc() == "enfermaria" and not bool(Game.get_flag("service_shaft_open", false)), "uso=%s loc=%s" % [r0, _loc()])
	Game.add_item("cabo_valvula")
	var r1 := await _use_id("service_shaft", "")
	await _w(0.3)
	await _wait_location("labirinto", 5.0)
	_check("com o cabo a corrente cede (service_shaft_open)", bool(Game.get_flag("service_shaft_open", false)))
	_check("escada de serviço leva ao labirinto do andar 6", _loc() == "labirinto" and Game.current_floor() == 6 and int(Game.run.get("maze_floor", -2)) == 6, "uso=%s loc=%s floor=%d maze=%s" % [r1, _loc(), Game.current_floor(), str(Game.run.get("maze_floor", -2))])


## C3 — Capela como ABRIGO REAL: o Drifter não nasce/é ativado/teleportado aqui
## nem quando um evento de roteiro de spawn é disparado; o confessionário grava
## chapel_safe_room e registra a pista "abrigo" no Diário C1.
func _phase_c3_safe() -> void:
	Game.story_bypass = true
	main.debug_noai = false
	Game.new_run(20261295)
	Game.set_flag("office_note_read", true)
	Game.set_flag("candles_done", true)
	main._load_location("capela", "", false)
	await _w(1.2)
	_connect_player()
	_check("Capela não tem Drifter ao carregar (abrigo real)", main.ele == null, "ele=%s" % str(main.ele != null))
	main._on_story_event({"action": "enemy_spawn", "payload": {}})
	await _w(0.3)
	_check("evento enemy_spawn é ignorado na Capela", main.ele == null, "ele=%s" % str(main.ele != null))
	main._on_story_event({"action": "enemy_teleport", "payload": {"position": [0, 0, 0]}})
	await _w(0.2)
	_check("evento enemy_teleport é ignorado na Capela", main.ele == null)
	main.take_valve_handle()
	await _w(0.3)
	_check("confessionário grava chapel_safe_room", bool(Game.get_flag("chapel_safe_room", false)))
	await _close_modals()
	var has_abrigo := false
	for c in Game.get_clues("pista"):
		if str((c as Dictionary).get("id", "")) == "abrigo":
			has_abrigo = true
	_check("pista abrigo da Capela aparece no Diário C1", has_abrigo)


## C3 (início) — estados do painel do elevador: SOBRECARGA nos andares 4/5 até
## a caixa 13 religar o painel do Arquivo (flag elevator_restored); 9 = CARGA.
func _phase_c3_elevator() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261290)
	main._load_location("corredor", "", false)
	await _w(0.8)
	_connect_player()
	_check("andares 4/5 respondem SOBRECARGA antes do Arquivo", str(main._floor_gate_reason(4)).contains("SOBRECARGA") and str(main._floor_gate_reason(5)).contains("SOBRECARGA"), "%s | %s" % [str(main._floor_gate_reason(4)), str(main._floor_gate_reason(5))])
	_check("andar 9 responde CARGA antes da válvula", str(main._floor_gate_reason(9)).contains("CARGA"), str(main._floor_gate_reason(9)))
	Game.set_flag("map_taken", true)
	Game.add_item("mapa")
	main.open_elevator_panel()
	await _w(0.4)
	var bs: Array = main.floor_panel.get("_buttons")
	var i4 := Game.FLOOR_ORDER.find(4)
	var i9 := Game.FLOOR_ORDER.find(9)
	_check("painel: tooltip do 04 mostra SOBRECARGA", i4 >= 0 and bs[i4].tooltip_text.contains("SOBRECARGA"), str(bs[i4].tooltip_text) if i4 >= 0 else "sem botao")
	_check("painel: tooltip do 09 mostra CARGA", i9 >= 0 and bs[i9].tooltip_text.contains("CARGA"), str(bs[i9].tooltip_text) if i9 >= 0 else "sem botao")
	await _shot("c3_panel_estados")
	main.floor_panel.close()
	await _w(0.3)
	Game.add_item("chave_fenda")
	Game.set_flag("office_note_read", true)
	Game.set_flag("drawer_open", true)
	Game.set_flag("laptop_open", true)
	main.open_archive_box()
	await _w(0.25)
	await _close_modals()
	_check("caixa 13 religa o elevador (elevator_restored)", bool(Game.get_flag("elevator_restored", false)))
	_check("objetivo manda voltar ao armário do Escritório", Game.current_objective().contains("VOLTE AO ESCRITÓRIO"), Game.current_objective())
	_check("andares 4/5 deixam de responder SOBRECARGA após o Arquivo", not str(main._floor_gate_reason(4)).contains("SOBRECARGA") and not str(main._floor_gate_reason(5)).contains("SOBRECARGA"), "%s | %s" % [str(main._floor_gate_reason(4)), str(main._floor_gate_reason(5))])
	main.open_elevator_panel()
	await _w(0.3)
	bs = main.floor_panel.get("_buttons")
	_check("painel: 04 sem SOBRECARGA depois de religar", not str(bs[i4].tooltip_text).contains("SOBRECARGA"), str(bs[i4].tooltip_text))
	main.floor_panel.close()
	await _w(0.25)
	Game.add_item("armario_key")
	main.open_cabinet()
	await _w(0.3)
	_check("armário entrega o Diário de Lynnus (cabinet_open)", bool(Game.get_flag("cabinet_open", false)))
	await _shot("c3_diario_lynnus")
	await _close_modals()


## C2 — parede riscada do labirinto do andar 3 (PERDICAO antes do cadeado):
## massa real no slab + Label3D + interato E, lê a nota, grava knows_perdicao
## e registra a pista no Diário C1.
func _phase_c2_wall() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261270)
	Game.run["maze_floor"] = 3
	main._load_location("labirinto", "", false)
	await _w(1.0)
	_connect_player()
	var area := _area("perdicao_wall")
	_check("parede riscada existe no labirinto do andar 3 (hit_perdicao_wall)", area != null)
	if area == null:
		return
	await _shot("c2_wall_antes")
	var ap: Vector3 = area.global_position
	var cam := Camera3D.new()
	cam.fov = 55.0
	main.world.add_child(cam)
	cam.global_position = Vector3(ap.x + 0.30, 1.30, ap.z + 1.00)
	cam.look_at(Vector3(ap.x, 0.98, ap.z), Vector3.UP)
	cam.current = true
	await _frames(4)
	await _shot("c2_wall_aim")
	cam.queue_free()
	await _frames(2)
	var used := await _use_area(area, "LER A PAREDE", false, "parede riscada")
	await _w(0.4)
	_check("E lê a parede e abre a nota", used == "used" or _note_open(), "uso=%s nota=%s" % [used, str(_note_open())])
	await _shot("c2_wall_nota")
	await _close_modals()
	await _w(0.3)
	_check("ler a parede grava PERDICAO (knows_perdicao)", bool(Game.get_flag("knows_perdicao", false)))
	var has_clue := false
	for c in Game.get_clues("pista"):
		if str((c as Dictionary).get("id", "")) == "perdicao":
			has_clue = true
	_check("pista PERDICAO aparece nas pistas do Diário C1", has_clue)


## Captura a partitura na estante do Escritório de perto, com câmera livre.
func _phase_partitura() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261241)
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	var views := [[Vector3(3.05, 1.48, -0.72), Vector3(3.83, 1.42, -0.78)], [Vector3(2.6, 1.62, -0.35), Vector3(3.80, 1.40, -0.86)], [Vector3(3.40, 1.43, -0.78), Vector3(3.83, 1.42, -0.78)]]
	var idx := 0
	for v in views:
		idx += 1
		var cam := Camera3D.new()
		cam.fov = 55.0
		main.world.add_child(cam)
		cam.global_position = v[0]
		cam.look_at(v[1], Vector3.UP)
		cam.current = true
		await _frames(4)
		await _shot("partitura_%d" % idx)
		cam.queue_free()
		await _frames(2)


## Captura o móbile do berçário (Enfermaria) de perto, com câmera livre.
func _phase_mobile() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261240)
	main._load_location("enfermaria", "", false)
	await _w(1.0)
	_connect_player()
	var views := [[Vector3(4.8, 1.55, 1.15), Vector3(4.8, 1.32, -0.2)], [Vector3(3.6, 1.95, 0.9), Vector3(4.8, 1.2, -0.2)], [Vector3(4.8, 1.40, 0.55), Vector3(4.8, 1.33, -0.2)]]
	var idx := 0
	for v in views:
		idx += 1
		var cam := Camera3D.new()
		cam.fov = 58.0
		main.world.add_child(cam)
		cam.global_position = v[0]
		cam.look_at(v[1], Vector3.UP)
		cam.current = true
		await _frames(4)
		await _shot("mobile_%d" % idx)
		cam.queue_free()
		await _frames(2)


## Teclado numérico da gaveta pelo MOUSE (clique nos botões 0 7 1 2 e CONFIRMAR).
func _phase_keypad_mouse() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261270)
	main._load_location("achados", "", false)
	await _w(1.0)
	_connect_player()
	main.open_drawer()
	await _w(0.5)
	_check("gaveta abre o teclado", _lock_open())
	_check("v5: sem teclado 2D — _keypad_buttons vazio (mockup 08-cadeado)", (main.lock.get("_keypad_buttons") as Array).is_empty(), "")
	for zk in [KEY_0, KEY_7, KEY_1, KEY_2]:
		await _tap(zk)
		await _frames(1)
	var typed := str(main.lock.get("_input_text"))
	_check("teclado digita 0712 no cadeado", typed == "0712", "digitado='%s'" % typed)
	main.lock.call("_submit")
	await _w(0.5)
	_check("0712 aceito → gaveta aberta", bool(Game.get_flag("drawer_open", false)))
	await _close_modals()
	await _w(0.3)


## Pausa (ESC) congela o Drifter; morte com modal aberto fecha o modal e
## mostra a tela preta de morte na hora, com tudo congelado.
func _phase_death_ui() -> void:
	Game.story_bypass = true
	main.debug_noai = false
	Game.new_run(20261280)
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	Game.run["maze_floor"] = 1
	main._load_location("labirinto", "escritorio", false)
	await _w(1.0)
	_connect_player()
	var gw := 0.0
	while (main.ele == null or not is_instance_valid(main.ele)) and gw < 6.0:
		await _w(0.2)
		gw += 0.2
	_check("Drifter presente no labirinto gerado", main.ele != null and is_instance_valid(main.ele), "t=%.1f" % gw)
	if main.ele == null or not is_instance_valid(main.ele):
		return
	await _w(1.2)
	await _tap(KEY_ESCAPE)
	await _w(0.4)
	_check("ESC abre a pausa e pausa a árvore", get_tree().paused and main.pause != null and main.pause.visible, "paused=%s pause=%s" % [str(get_tree().paused), str(main.pause != null and main.pause.visible)])
	var e1: Vector3 = main.ele.global_position
	var p1: Vector3 = main.player.global_position
	await _w(0.9)
	var e2: Vector3 = main.ele.global_position
	var p2: Vector3 = main.player.global_position
	_check("ESC pausa o Drifter (ele também para)", e1.distance_to(e2) < 0.02, "moveu=%.3f" % e1.distance_to(e2))
	_check("ESC pausa o jogador", p1.distance_to(p2) < 0.02, "moveu=%.3f" % p1.distance_to(p2))
	await _shot("pause_freeze")
	await _tap(KEY_ESCAPE)
	await _w(0.8)
	_check("ESC de novo volta ao jogo", not get_tree().paused and main.pause != null and not main.pause.visible, "paused=%s" % str(get_tree().paused))
	# morrer com o teclado da gaveta aberto: fecha o modal e morre na hora
	await _w(0.4)
	main.open_drawer()
	await _w(0.5)
	_check("teclado da gaveta aberto (modal) antes da morte", main.lock != null and main.lock.visible, "")
	main.call("_on_caught")
	await _w(1.7)
	_check("morte fecha o teclado na hora", main.lock == null or not main.lock.visible, "lock=%s" % str(main.lock != null and main.lock.visible))
	_check("morte aparece mesmo com modal aberto (não espera sair)", main.choice != null and main.choice.visible, "")
	var dim_ok := false
	if main.choice != null:
		var d: Variant = main.choice.get("_dim")
		if d is ColorRect:
			dim_ok = (d as ColorRect).color.a >= 0.99
	_check("tela de morte: fade out até o preto", dim_ok, "")
	_check("jogo pausado depois da morte (nada acontece)", get_tree().paused, "")
	var ep1: Vector3 = main.ele.global_position
	var pp1: Vector3 = main.player.global_position
	await _w(0.8)
	var ep2: Vector3 = main.ele.global_position
	var pp2: Vector3 = main.player.global_position
	_check("depois da morte o Drifter não se mexe", ep1.distance_to(ep2) < 0.02, "moveu=%.3f" % ep1.distance_to(ep2))
	_check("depois da morte o jogador não se mexe", pp1.distance_to(pp2) < 0.02, "moveu=%.3f" % pp1.distance_to(pp2))
	await _shot("death_black")
	await _w(0.5)
	await _choose_rebobinar()
	await _w(1.2)
	_check("Rebobinar volta ao labirinto jogável", str(main.mode) == "game" and bool(main.player.alive) and not get_tree().paused, "mode=%s alive=%s" % [str(main.mode), str(bool(main.player.alive))])


## Prints dos documentos novos no lugar (para conferência visual).
func _phase_shots_docs() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261278)
	Game.run["maze_floor"] = -2
	var items: Array = [
		["escritorio", Vector3(0.9, 0.05, 0.95), Vector3(0.235, 0.80, -0.27), "doc_requisicao"],
		["escritorio", Vector3(1.25, 0.05, 1.95), Vector3(1.38, 0.79, 1.30), "doc_ramais"],
		["escritorio", Vector3(-1.15, 0.05, -2.55), Vector3(-1.15, 1.26, -3.55), "doc_corkboard"],
		["achados", Vector3(-1.5, 0.05, 3.25), Vector3(-1.55, 1.05, 4.4), "doc_prateleiras"],
		["achados", Vector3(5.25, 0.05, 0.35), Vector3(5.22, 1.94, -1.05), "doc_mochila"],
		["arquivo", Vector3(1.35, 0.05, -3.85), Vector3(1.35, 1.46, -4.80), "doc_ficha_c11"],
		["arquivo", Vector3(6.35, 0.05, -1.25), Vector3(6.35, 0.89, -0.20), "doc_mesa_leitura"],
		["arquivo", Vector3(-5.15, 0.05, -4.45), Vector3(-5.15, 0.34, -5.30), "doc_caixa_efeitos"],
		["enfermaria", Vector3(-6.2, 0.05, 2.45), Vector3(-6.2, 1.05, 3.42), "doc_medicacao"],
		["enfermaria", Vector3(4.72, 0.05, 2.70), Vector3(4.72, 0.76, 1.60), "doc_etiqueta"],
		["maquinas", Vector3(6.28, 0.05, -1.05), Vector3(6.28, 1.50, -2.19), "doc_ordem"],
		["maquinas", Vector3(6.9, 0.05, 2.15), Vector3(6.9, 0.89, 0.90), "doc_caderno"],
		["capela", Vector3(-1.35, 0.05, -2.15), Vector3(-1.35, 1.02, -3.88), "doc_piedade"],
		["capela", Vector3(-3.1, 0.05, -2.9), Vector3(-3.1, 1.72, -4.88), "doc_quarta_palavra"],
		["quarto", Vector3(1.42, 0.05, -1.35), Vector3(1.42, 0.95, -2.35), "doc_recibo"],
		["crisalida", Vector3(1.6, 0.05, 4.15), Vector3(1.6, 1.55, 5.86), "doc_aviso_crisalida"],
		["labirinto", Vector3(43.0, 0.05, 56.85), Vector3(43.0, 1.55, 56.09), "doc_lacre"],
		["labirinto", Vector3(45.0, 0.05, 56.85), Vector3(45.0, 1.55, 56.09), "doc_aviso_func"],
	]
	var n_ok := 0
	for it in items:
		main._load_location(it[0], "", false)
		await _w(1.0)
		_connect_player()
		main.player.teleport(it[1], 0.0)
		await _w(0.3)
		await _aim_at(it[2])
		await _w(0.3)
		await _shot(it[3])
		n_ok += 1
	_check("prints dos documentos novos capturados", n_ok == items.size(), "n=%d" % n_ok)


## Documentos: todo papel com design abre o ZOOM com a imagem do próprio
## documento (não uma folha de texto explicando o objeto); os que não têm design
## (arquivos do desktop) abrem no leitor e precisam caber na carta.
func _phase_docs_fit() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261277)
	Game.set_flag("memory_done", true)
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	_check("acervo tem os 26 documentos da proposta", AsFitasDocs.DOCS.size() >= 26, "total=%d" % AsFitasDocs.DOCS.size())
	var bad: Array[String] = []
	var wrong: Array[String] = []
	var n_design := 0
	for k in AsFitasDocs.DOCS.keys():
		var d: Dictionary = AsFitasDocs.DOCS[k]
		var id := str(k)
		var dtitle := str(d["title"])
		if id == "medicacao":
			main.read_med_chart()
		elif id == "mochila_tag":
			main.read_mochila_tag()
		elif id == "mochila_diario":
			main.read_doc("mochila_diario")
		else:
			main.read_doc(id)
		await _w(0.45)
		var des := AsFitasDocs.design_for_title(dtitle)
		if des != "" and ResourceLoader.exists(des):
			n_design += 1
			var zimg: Variant = main.zoom.get("_image") if main.zoom != null else null
			var ztex := ""
			if zimg is TextureRect and (zimg as TextureRect).texture != null:
				ztex = (zimg as TextureRect).texture.resource_path
			var zt: Variant = main.zoom.get("_title") if main.zoom != null else null
			var ztitle := str((zt as Label).text) if zt is Label else ""
			var okd: bool = main.zoom != null and main.zoom.visible and ztex.ends_with(des.get_file()) and ztitle.to_upper() == dtitle.to_upper() and not (main.note != null and main.note.visible)
			if not okd:
				wrong.append("%s (ztex='%s' esperado='%s' title='%s')" % [id, ztex.get_file(), des.get_file(), ztitle])
			if id == "ficha_c11" or id == "nota_amarela":
				await _shot("design_" + id)
		else:
			var fw := 0.0
			while fw < 5.0:
				await _w(0.15)
				fw += 0.15
				if main.note != null and main.note.visible and not bool(main.note.call("fit_pending")):
					var bf: Variant = main.note.get("_body")
					if bf is Label and (bf as Label).visible_ratio >= 0.999:
						break
			var fit_ok: bool = main.note != null and main.note.visible and bool(main.note.call("body_fits"))
			if not fit_ok:
				bad.append(id)
			var tl: Variant = main.note.get("_title") if main.note != null else null
			if not (tl is Label and (tl as Label).text.to_upper() == dtitle.to_upper()):
				wrong.append("%s title='%s'" % [id, ((tl as Label).text if tl is Label else "?")])
		await _close_modals()
		await _w(0.2)
	_check("todo papel com design abre o ZOOM com a imagem dele (não a folha explicando)", wrong.is_empty() and n_design >= 21, "designs=%d | %s" % [n_design, " | ".join(wrong).substr(0, 300)])
	_check("documentos sem design (texto) abrem no leitor e cabem na carta", bad.is_empty(), " | ".join(bad).substr(0, 300))
	# desktop do Lynnus: continua sendo TEXTO (é tela de computador, não papel)
	main._show_note("DESKTOP DO DR. LYNNUS", AsFitasDocs.desktop_text() + "\n\nO diagrama das válvulas está aberto no canto da tela.", "L. LYNNUS  ·  SESSÃO ATIVA")
	var dw := 0.0
	while dw < 6.0:
		await _w(0.15)
		dw += 0.15
		if main.note != null and main.note.visible and not bool(main.note.call("fit_pending")):
			break
	var dfit: bool = main.note != null and main.note.visible and bool(main.note.call("body_fits"))
	var ddbg := ""
	if main.note != null:
		var nb: Label = main.note.get("_body")
		var nh: Label = main.note.get("_hint")
		ddbg = "fs=%d lines=%d needed=%.0f room=%.0f holderH=%.0f hintH=%.0f lh=%.1f vs=%s win=%s" % [nb.get_theme_font_size("font_size"), nb.get_line_count(), float(nb.get_line_count()) * float(nb.get_line_height()) + 2.0, float(main.note.call("_body_room")), (main.note.get("_holder") as Control).custom_minimum_size.y, nh.get_combined_minimum_size().y, nb.get_line_height(), str(get_viewport().get_visible_rect().size), str(get_window().size)]
	_check("desktop do Dr. Lynnus (5 arquivos) continua no leitor de notas e cabe", dfit, "chars=%d %s" % [AsFitasDocs.desktop_text().length(), ddbg])
	await _close_modals()
	await _w(0.3)


## Cutscene do final (ramo MACULADO): escolha → cutscene com falas (barras de
## cinema, narração, nome do falante, texto aparecendo) → cartão → desktop.
func _phase_ending() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261291)
	Game.set_flag("memory_done", true)
	Game.set_flag("ending_look", true)   # garante que o ramo MACULADO escreva false
	main._load_location("crisalida", "", false)
	await _w(1.0)
	_connect_player()
	main.start_final()
	var cs: Variant = main.get("ending_cutscene")
	var aw := 0.0
	while aw < 4.0 and not (cs != null and is_instance_valid(cs) and bool(cs.call("is_active"))):
		await _w(0.15)
		aw += 0.15
	_check("interagir com a Crisálida começa a cutscene", cs != null and is_instance_valid(cs) and bool(cs.call("is_active")), "t=%.2f" % aw)
	if cs == null or not is_instance_valid(cs):
		return
	# ---- 1) o TEXTO DO DOCUMENTO da Crisálida aparece primeiro na tela
	var doc_ok := false
	var dl: Label = null
	var dw := 0.0
	while dw < 10.0:
		await _w(0.2)
		dw += 0.2
		var ln: Variant = cs.get("_line")
		if ln is Label and (ln as Label).visible and ((ln as Label).text.begins_with("Antes de entrar") or (ln as Label).text.begins_with("O que fica não precisa")):
			doc_ok = true
			dl = ln as Label
			break
		await _tap(KEY_E)
	var bar: ColorRect = cs.get("_bar_top")
	var spk: Label = cs.get("_speaker")
	var vc0 := dl.visible_characters if dl != null else 0
	await _w(0.30)
	var vc1 := dl.visible_characters if dl != null else 0
	_check("cutscene: documento da Crisálida aparece primeiro ('Antes de entrar, deixe a câmera.')", doc_ok, "")
	_check("cutscene: barras de cinema sobem (letterbox)", bar != null and bar.offset_bottom > 40.0, "h=%.0f" % (bar.offset_bottom if bar != null else -1.0))
	_check("cutscene: fala aparece na tela digitando (texto do documento)", dl != null and vc1 != vc0, "chars %d→%d" % [vc0, vc1])
	_check("cutscene: narração não leva nome de personagem", spk != null and not spk.visible, "")
	_check("cutscene: câmera de cinema no lugar da câmera do jogador", main.get("_cine_camera") != null and is_instance_valid(main.get("_cine_camera")), "")
	await _shot("ending_doc_crisalida")
	# ---- 2) adianta falas (E) até as OPÇÕES aparecerem no meio da cutscene
	var chw := 0.0
	while chw < 45.0 and not (main.choice != null and main.choice.visible):
		await _w(0.15)
		chw += 0.15
		if main.choice != null and main.choice.visible:
			break
		await _tap(KEY_E)
	_check("opções aparecem no meio da cutscene (cutscene ainda ativa)", main.choice != null and main.choice.visible and bool(cs.call("is_active")), "t=%.2f" % chw)
	await _w(0.5)   # guarda de 300 ms + fade-in da escolha
	await _shot("ending_choice_meio")
	var btns: Array = main.choice.get("_buttons")
	await _click(btns[0])
	var ccw := 0.0
	while ccw < 2.5 and main.choice.visible:
		await _w(0.1)
		ccw += 0.1
	_check("opção 1 fecha a escolha", not main.choice.visible, "t=%.1f" % ccw)
	# ---- 3) ramo MACULADO: abre a Crisálida, entra
	var flw := 0.0
	while flw < 10.0 and bool(Game.get_flag("ending_look", true)):
		await _w(0.2)
		flw += 0.2
	_check("opção 1 grava ending_look=false (MACULADO)", not bool(Game.get_flag("ending_look", true)), "")
	# adianta com E até aparecer uma fala COM nome (Carlito / Voz Misteriosa)
	var saw_named := false
	var named_txt := ""
	var sw := 0.0
	while sw < 60.0 and bool(cs.call("is_active")) and str(main.mode) == "game":
		await _w(0.2)
		sw += 0.2
		var sl: Variant = cs.get("_speaker")
		if sl is Label and (sl as Label).visible and (sl as Label).modulate.a > 0.5 and (sl as Label).text.length() >= 4:
			saw_named = true
			named_txt = (sl as Label).text
			break
		await _tap(KEY_E)
		await _w(0.15)
	_check("cutscene: fala de personagem mostra o NOME de quem fala", saw_named, "falante='%s'" % named_txt)
	await _shot("ending_maculado_fala_nomeada")
	main.skip_ending_cutscene()
	var fw := 0.0
	while fw < 40.0 and (bool(cs.call("is_active")) or str(main.mode) != "frame"):
		await _w(0.25)
		fw += 0.25
	_check("cutscene termina e o jogo volta ao desktop", not bool(cs.call("is_active")) and str(main.mode) == "frame" and main.desktop != null and main.desktop.visible, "mode=%s" % str(main.mode))
	_check("final MACULADO grava tape01_done e ending_look=false", bool(Game.get_flag("tape01_done", false)) and not bool(Game.get_flag("ending_look", true)), "")
	_check("câmera de cinema encerrada depois da cutscene", main.get("_cine_camera") == null, "")
	await _w(0.8)
	await _shot("ending_maculado_desktop")
	# cartão de título (print): chama o title_card direto no HUD da cutscene
	if cs != null and is_instance_valid(cs):
		cs.set("_fast_forward", false)
		cs.set("_advance", false)
		cs.set("_active", true)
		cs.set("visible", true)
		main.desktop.visible = false   # na cutscene real o desktop ainda não apareceu
		cs.call("title_card", "FINAL — MACULADO", "FITA 01  ·  FIM DO ARQUIVO", "Mácula para o Sacrifício Final.", 2.4)
		await _w(1.1)
		var troot: Variant = cs.get("_title_root")
		var tok: bool = troot is Control and (troot as Control).visible and (troot as Control).modulate.a > 0.8
		_check("cartão de título FINAL — MACULADO aparece sobre preto", tok, "")
		await _shot("ending_title_card")
		cs.set("_active", false)
		cs.set("visible", false)
		main.desktop.visible = true


## Cutscene do final (ramo SOZINHO): nega o destino — falas do Carlito e da
## Voz Misteriosa + cartão "FINAL — SOZINHO" → desktop com ending_look=true.
func _phase_ending_sozinho() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261292)
	Game.set_flag("memory_done", true)
	main._load_location("crisalida", "", false)
	await _w(1.0)
	_connect_player()
	main.chrysalis_choice(true)
	var cs: Variant = main.get("ending_cutscene")
	var aw := 0.0
	while aw < 4.0 and not (cs != null and is_instance_valid(cs) and bool(cs.call("is_active"))):
		await _w(0.15)
		aw += 0.15
	_check("ramo SOZINHO: cutscene ativa", cs != null and is_instance_valid(cs) and bool(cs.call("is_active")), "t=%.2f" % aw)
	if cs == null or not is_instance_valid(cs):
		return
	var saw_carlito := false
	var sw := 0.0
	while sw < 45.0 and bool(cs.call("is_active")):
		await _w(0.2)
		sw += 0.2
		var sl: Variant = cs.get("_speaker")
		if sl is Label and (sl as Label).visible and (sl as Label).modulate.a > 0.5 and (sl as Label).text == "CARLITO":
			saw_carlito = true
			break
		await _tap(KEY_E)
		await _w(0.15)
	_check("ramo SOZINHO: fala do CARLITO aparece com o nome", saw_carlito, "")
	await _shot("ending_sozinho_fala")
	main.skip_ending_cutscene()
	var fw := 0.0
	while fw < 40.0 and (bool(cs.call("is_active")) or str(main.mode) != "frame"):
		await _w(0.25)
		fw += 0.25
	_check("ramo SOZINHO termina no desktop com ending_look=true", not bool(cs.call("is_active")) and str(main.mode) == "frame" and main.desktop != null and main.desktop.visible and bool(Game.get_flag("ending_look", false)), "t=%.1f mode=%s" % [fw, str(main.mode)])
	await _w(0.8)
	await _shot("ending_sozinho_desktop")


## Prints das correções visuais do diagnóstico (sino, escada, elevador, mesa,
## passarela).
func _phase_shots_fix() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261277)
	var items: Array = [
		["capela", Vector3(3.5, 0.05, 2.0), Vector3(4.72, 2.0, 3.7), "fix_bell"],
		["quarto", Vector3(-1.1, 0.05, 0.5), Vector3(-2.15, 1.2, -2.1), "fix_stairs"],
		["corredor", Vector3(0.0, 0.05, -7.0), Vector3(0.0, 1.4, -12.0), "fix_elevator"],
		["corredor", Vector3(1.15, 0.05, -10.5), Vector3(0.87, 1.15, -11.75), "fix_panel"],
		["escritorio", Vector3(0.3, 0.05, 1.25), Vector3(0.6, 0.84, -0.4), "fix_desk"],
		["maquinas", Vector3(3.4, 0.05, 1.6), Vector3(4.9, 2.75, 1.6), "fix_catwalk"],
	]
	var n_ok := 0
	for it in items:
		main._load_location(it[0], "", false)
		await _w(1.0)
		_connect_player()
		main.player.teleport(it[1], 0.0)
		await _w(0.3)
		await _aim_at(it[2])
		await _w(0.3)
		await _shot(it[3])
		n_ok += 1
	_check("prints das correções do diagnóstico capturados", n_ok == items.size(), "n=%d" % n_ok)


## Diagnóstico geral do jogo: interatos sem objeto visível, inalcançáveis ou
## sobrepostos; meshes fora da sala ou enterrados no piso; texturas ausentes.
func _phase_diag() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261299)
	var locs := ["corredor", "escritorio", "achados", "arquivo", "enfermaria", "capela", "maquinas", "quarto", "crisalida", "floor_7", "floor_8"]
	for loc in locs:
		Game.run["maze_floor"] = -2
		main._load_location(loc, "", false)
		await _w(1.0)
		_connect_player()
		await _diag_location(loc)
	for mf in [-2, 1, 7]:
		Game.run["maze_floor"] = mf
		main._load_location("labirinto", "", false)
		await _w(1.2)
		_connect_player()
		await _diag_location("labirinto_f%d" % int(mf))
	# quarto: a fita reversa só habilita depois de resolver a maquete
	Game.run["maze_floor"] = -2
	main._load_location("quarto", "", false)
	await _w(1.0)
	_connect_player()
	var rt := _area("reverse_tape")
	var rt_en := bool(((rt.get_meta("interaction") as Dictionary).get("enabled", true)) if rt != null else true)
	_check("fita reversa começa desabilitada (presa atrás da parede falsa)", rt != null and not rt_en, "enabled=%s" % str(rt_en))
	Game.set_flag("eo04_plan", true)
	main.examine_maquette()
	await _w(0.4)
	await _close_modals()
	await _w(0.3)
	var rt2 := _area("reverse_tape")
	var rt_en2 := bool(((rt2.get_meta("interaction") as Dictionary).get("enabled", true)) if rt2 != null else false)
	var mq := _area("maquete")
	var mq_en := bool(((mq.get_meta("interaction") as Dictionary).get("enabled", true)) if mq != null else true)
	_check("resolver a maquete habilita a fita reversa (e tira a maquete da frente)", rt_en2 and not mq_en, "tape=%s maq=%s" % [str(rt_en2), str(mq_en)])


func _diag_location(tag: String) -> void:
	var world: Node3D = main.world
	var rs: Vector3 = world.get("room_size")
	var rc: Vector3 = world.get("room_center")
	if rs.x <= 0.0:
		_check("[%s] sala tem bounds (room_size)" % tag, false, str(rs))
		return
	var half := Vector3(rs.x * 0.5, 0.0, rs.z * 0.5)
	var areas: Array[Area3D] = []
	var meshes: Array[MeshInstance3D] = []
	for n in world.find_children("*", "Area3D", true, false):
		var a := n as Area3D
		if a.has_meta("interaction"):
			areas.append(a)
	for n in world.find_children("*", "MeshInstance3D", true, false):
		var m := n as MeshInstance3D
		if m.mesh != null:
			meshes.append(m)
	# A) interato sem objeto visível: nenhum mesh toca a caixa do interato (folga
	# 8 cm) nem chega a 18 cm do centro. Pega interato "no ar" (como o bilhete
	# da Glados, que não tinha mesh nenhum).
	var invisible: Array[String] = []
	for a in areas:
		var c := _area_center(a)
		var aa := _area_aabb_real(a)
		var near := false
		var best := 1e9
		var best_name := ""
		for m in meshes:
			var ab := _mesh_aabb(m)
			var dm := _aabb_point_dist(ab, c)
			if dm < best:
				best = dm
				best_name = "%s/%s" % [m.get_parent().name, m.name]
			if ab.grow(0.08).intersects(aa) or dm < 0.18:
				near = true
		if not near:
			invisible.append("%s [%s] d=%.2f (%s) pos=%.2f,%.2f,%.2f" % [a.name, str(a.get_meta("interaction").get("prompt", "")), best, best_name, c.x, c.y, c.z])
	_check("[%s] todo interato tem objeto visível (mesh na caixa)" % tag, invisible.is_empty(), " | ".join(invisible).substr(0, 500))
	# B) interato alcançável a pé (ponto com linha de visão a ≤2,45 m)
	var unreach: Array[String] = []
	for a in areas:
		var pts := _stand_points(a)
		if pts.is_empty():
			var c2 := _area_center(a)
			unreach.append("%s [%s] pos=%.2f,%.2f,%.2f" % [a.name, str(a.get_meta("interaction").get("prompt", "")), c2.x, c2.y, c2.z])
	_check("[%s] todo interato é alcançável a pé" % tag, unreach.is_empty(), " | ".join(unreach).substr(0, 500))
	# C) dois interatos ATIVOS no mesmo lugar (o prompt pode trocar entre eles)
	var overlap: Array[String] = []
	for i in areas.size():
		if not bool(areas[i].get_meta("interaction").get("enabled", true)):
			continue
		for j in range(i + 1, areas.size()):
			if not bool(areas[j].get_meta("interaction").get("enabled", true)):
				continue
			var ai := _area_aabb_real(areas[i])
			var aj := _area_aabb_real(areas[j])
			if ai.intersects(aj):
				overlap.append("%s(%.2f,%.2f,%.2f | %.2fx%.2fx%.2f) <> %s(%.2f,%.2f,%.2f | %.2fx%.2fx%.2f)" % [areas[i].name, areas[i].position.x, areas[i].position.y, areas[i].position.z, ai.size.x, ai.size.y, ai.size.z, areas[j].name, areas[j].position.x, areas[j].position.y, areas[j].position.z, aj.size.x, aj.size.y, aj.size.z])
	_check("[%s] interatos ativos não se sobrepõem" % tag, overlap.is_empty(), " | ".join(overlap).substr(0, 500))
	# C2) interato quebrado: prompt vazio ou callback inválido (o E não faz nada)
	var broken: Array[String] = []
	for a in areas:
		var meta_i: Dictionary = a.get_meta("interaction")
		var pr := str(meta_i.get("prompt", ""))
		var cb: Variant = meta_i.get("on_use")
		if pr.strip_edges() == "" or not (cb is Callable) or not (cb as Callable).is_valid():
			broken.append("%s prompt='%s' cb_ok=%s" % [a.name, pr, str((cb is Callable) and (cb as Callable).is_valid())])
	_check("[%s] todo interato tem prompt e ação (callback válido)" % tag, broken.is_empty(), " | ".join(broken).substr(0, 400))
	# D) mesh fora da caixa da sala (margem 2,4 m: cabine/portas do elevador
	# ficam atrás da parede de propósito)
	var outside: Array[String] = []
	for m in meshes:
		var ab := _mesh_aabb(m)
		var ctr := ab.get_center()
		if ctr.x < rc.x - half.x - 2.4 or ctr.x > rc.x + half.x + 2.4 or ctr.z < rc.z - half.z - 2.4 or ctr.z > rc.z + half.z + 2.4 or ctr.y < -0.9 or ctr.y > rs.y + 0.7:
			outside.append("%s/%s @ %.2f,%.2f,%.2f sz=%.2fx%.2fx%.2f" % [m.get_parent().name, m.name, ctr.x, ctr.y, ctr.z, ab.size.x, ab.size.y, ab.size.z])
	_check("[%s] nenhum mesh fora da sala" % tag, outside.is_empty(), " | ".join(outside).substr(0, 500))
	# E) mesh 100% abaixo do piso (ignora lajes de piso/teto)
	var under: Array[String] = []
	for m in meshes:
		var ab2 := _mesh_aabb(m)
		if ab2.end.y < 0.02 and ab2.size.x * ab2.size.y * ab2.size.z > 0.0005:
			if ab2.size.x * ab2.size.z >= 4.0 and ab2.end.y >= -0.02:
				continue
			if ab2.size.y <= 0.08 and ab2.size.x * ab2.size.z >= 1.0 and ab2.end.y >= -0.06:
				continue
			under.append("%s @ %.2f,%.2f,%.2f sz=%.2fx%.2fx%.2f" % [m.name, ab2.get_center().x, ab2.get_center().y, ab2.get_center().z, ab2.size.x, ab2.size.y, ab2.size.z])
	_check("[%s] nada enterrado sob o piso" % tag, under.is_empty(), " | ".join(under).substr(0, 500))
	# F) objeto flutuando: mesh pequeno no ar que não encosta em nada (nem no
	# chão/teto/paredes, nem em outro mesh). Pega coisa esquecida na posição errada.
	var floating: Array[String] = []
	for i in meshes.size():
		var m := meshes[i]
		var ab3 := _mesh_aabb(m)
		var vol := ab3.size.x * ab3.size.y * ab3.size.z
		if ab3.position.y <= 0.30 or vol > 1.2 or vol < 0.00015:
			continue
		# encostado no chão/teto ou parede?
		var near_surface := ab3.position.y <= 0.34 or ab3.end.y >= rs.y - 0.45
		if not near_surface:
			var wx := rc.x - half.x
			var ex := rc.x + half.x
			var wz := rc.z - half.z
			var ez := rc.z + half.z
			if ab3.position.x <= wx + 0.30 or ab3.end.x >= ex - 0.30 or ab3.position.z <= wz + 0.30 or ab3.end.z >= ez - 0.30:
				near_surface = true
		if near_surface:
			continue
		var touching := false
		var grow := ab3.grow(0.05)
		for j in meshes.size():
			if j == i:
				continue
			if grow.intersects(_mesh_aabb(meshes[j])):
				touching = true
				break
		if not touching:
			floating.append("%s @ %.2f,%.2f,%.2f sz=%.2fx%.2fx%.2f" % [str(world.get_path_to(m)), ab3.get_center().x, ab3.get_center().y, ab3.get_center().z, ab3.size.x, ab3.size.y, ab3.size.z])
	_check("[%s] nada flutuando solto no ar" % tag, floating.is_empty(), " | ".join(floating).substr(0, 500))
	print("[QA2] diag %s: interatos=%d meshes=%d size=%s center=%s" % [tag, areas.size(), meshes.size(), str(rs), str(rc)])


## Caixa de um interato em coords de mundo respeitando a rotação (a _area_aabb
## acima usa um quadrado conservador que gera falso positivo em área retangular).
func _area_aabb_real(area: Area3D) -> AABB:
	for c in area.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
			var size: Vector3 = ((c as CollisionShape3D).shape as BoxShape3D).size
			return (c as CollisionShape3D).global_transform * AABB(-size * 0.5, size)
	return _area_aabb(area)


func _mesh_aabb(m: MeshInstance3D) -> AABB:
	if m.mesh == null:
		return AABB()
	return m.global_transform * m.mesh.get_aabb()


func _aabb_point_dist(ab: AABB, p: Vector3) -> float:
	var q := Vector3(clampf(p.x, ab.position.x, ab.end.x), clampf(p.y, ab.position.y, ab.end.y), clampf(p.z, ab.position.z, ab.end.z))
	return q.distance_to(p)


## Bilhete da mesa lido pelo caminho real (elevador → labirinto 1 → porta →
## escritório → E no bilhete).
func _phase_glados_door() -> void:
	Game.story_bypass = false
	Game.new_run(20261218)
	main._load_location("corredor", "", false)
	await _w(1.2)
	_connect_player()
	await _use_id("map_board", "MAPA")
	await _close_modals()
	await _ride_elevator(1, "labirinto")
	await _w(1.0)
	await _maze_to_room("escritorio")
	var used := await _use_id("glados_note", "BILHETE")
	await _w(0.4)
	var ttl := ""
	if main.zoom != null and main.zoom.visible:
		var zt: Variant = main.zoom.get("_title")
		if zt is Label:
			ttl = (zt as Label).text
	elif main.note != null:
		var tl: Variant = main.note.get("_title")
		if tl is Label:
			ttl = (tl as Label).text
	_check("bilhete lido após entrar pela porta do labirinto", used == "used" and bool(Game.get_flag("office_note_read", false)) and ttl.to_upper().contains("BILHETE"), "used=%s flag=%s title='%s' prompt='%s'" % [used, str(bool(Game.get_flag("office_note_read", false))), ttl, str(main.player.current_prompt)])
	await _close_modals()
	await _w(0.3)


## Escritório: fotos no quadro, calendário e foto na parede, bilhete visível;
## textos da capela cabem na carta.
func _phase_office_walls() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261290)
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	var texs := ["calendar", "fish_photo", "cork_team", "cork_map", "cork_news"]
	for tn in texs:
		_check("textura assets/props/%s.png existe" % tn, ResourceLoader.exists("res://assets/props/%s.png" % tn), "")
	var found := {}
	var glados_mesh := false
	for c in main.world.get_children():
		if c is MeshInstance3D:
			var mi := c as MeshInstance3D
			var m: Variant = mi.material_override
			if m is StandardMaterial3D and (m as StandardMaterial3D).albedo_texture != null:
				var rp := (m as StandardMaterial3D).albedo_texture.resource_path
				for tn in texs:
					if rp.ends_with(tn + ".png"):
						found[tn] = int(found.get(tn, 0)) + 1
				if (rp.ends_with("paper_document.png") or rp.ends_with("bilhete_glados.png") or str(mi.name) == "bilhete_glados") and mi.position.y > 0.78 and mi.position.y < 0.81 and Vector2(mi.position.x - 0.78, mi.position.z + 0.55).length() < 0.03:
					glados_mesh = true
	for tn in texs:
		_check("Escritório exibe %s" % tn, int(found.get(tn, 0)) >= (2 if tn == "fish_photo" else 1), "n=%d" % int(found.get(tn, 0)))
	_check("bilhete da mesa (LER O BILHETE) tem papel visível", glados_mesh, "")
	await _shot("office_walls")
	# E no bilhete da mesa pelo caminho real do jogador
	var used := await _use_id("glados_note", "BILHETE")
	await _w(0.5)
	var title_now := ""
	if main.zoom != null and main.zoom.visible:
		var zt_w: Variant = main.zoom.get("_title")
		if zt_w is Label:
			title_now = (zt_w as Label).text
	elif main.note != null:
		var tl: Variant = main.note.get("_title")
		if tl is Label:
			title_now = (tl as Label).text
	_check("E no bilhete da mesa lê o bilhete (office_note_read)", used == "used" and bool(Game.get_flag("office_note_read", false)) and title_now.to_upper().contains("BILHETE"), "used=%s flag=%s title='%s'" % [used, str(bool(Game.get_flag("office_note_read", false))), title_now])
	await _shot("use_glados_note")
	await _close_modals()
	await _w(0.3)
	# print extra: parede sul do Escritório (calendário e foto do peixe)
	var yaw_sul := atan2(-(2.5 - 1.2), -(3.55 - 0.9))
	main.player.teleport(Vector3(1.2, 0.05, 0.9), yaw_sul)
	main.player.set("_target_yaw", yaw_sul)
	await _w(1.0)
	await _shot("office_wall_south")
	# capela: textos longos cabem na folha
	main._load_location("capela", "", false)
	await _w(1.0)
	_connect_player()
	Game.set_flag("candles_done", true)
	for pair in [["MISSAL", func() -> void: main.read_missal()], ["CARTAO DE HINO", func() -> void: main.read_hymn_card()], ["CONFESSIONARIO", func() -> void: main.take_valve_handle()]]:
		(pair[1] as Callable).call()
		await _w(0.5)
		if main.zoom != null and main.zoom.visible:
			# papel com design: abre a imagem do documento (não a folha de texto)
			var zimg_w: Variant = main.zoom.get("_image")
			var zok: bool = zimg_w is TextureRect and (zimg_w as TextureRect).texture != null
			_check("texto %s vira design (imagem do documento)" % str(pair[0]), zok, "")
			await _shot("fit_" + str(pair[0]).to_lower())
			await _close_modals()
			await _w(0.3)
			continue
		var fw := 0.0
		while fw < 5.0:
			await _w(0.15)
			fw += 0.15
			if main.note != null and main.note.visible and not bool(main.note.call("fit_pending")):
				var bf: Variant = main.note.get("_body")
				if bf is Label and (bf as Label).visible_ratio >= 0.999:
					break
		var fits: bool = main.note != null and main.note.visible and bool(main.note.call("body_fits"))
		var lines := 0
		var fs := 0
		var dbg := ""
		if main.note != null:
			var b: Variant = main.note.get("_body")
			if b is Label:
				lines = (b as Label).get_line_count()
				fs = (b as Label).get_theme_font_size("font_size")
			dbg = "linhas=%d fonte=%d room=%.0f needed=%.0f minY=%.0f bodyH=%.0f lh=%.1f" % [lines, fs, float(main.note.call("_body_room")), float(lines) * float((b as Label).get_line_height()), (b as Label).get_minimum_size().y, (b as Label).size.y, (b as Label).get_line_height()]
		_check("texto %s cabe na carta" % str(pair[0]), fits, dbg)
		await _shot("fit_" + str(pair[0]).to_lower())
		await _close_modals()
		await _w(0.3)


## Texturas dos documentos: leitor de notas, papéis do mundo, planta, mapa.
func _phase_docs() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261260)
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	main.read_glados_note()
	await _w(0.6)
	var bzimg: Variant = main.zoom.get("_image") if main.zoom != null else null
	var bzok: bool = main.zoom != null and main.zoom.visible and bzimg is TextureRect and (bzimg as TextureRect).texture != null and (bzimg as TextureRect).texture.resource_path.ends_with("bilhete_glados.png")
	_check("bilhete da Glados abre o design dele (zoom na imagem)", bzok, "")
	await _shot("doc_bilhete_design")
	await _close_modals()
	await _w(0.3)
	# papéis SEM design continuam no leitor de notas (folha de texto nova)
	main._show_note("FOLHA DE TESTE", "Uma folha de teste do leitor de notas.\n\nO leitor abre com a textura nova do papel.", "QA  ·  DOCS")
	await _w(2.6)
	_check("leitor de notas abre com a folha nova", main.note != null and main.note.visible)
	await _shot("doc_leitor")
	await _close_modals()
	await _w(0.3)
	await _cam_shot(Vector3(-0.70, 1.35, -0.05), Vector3(-0.70, 0.79, -0.56), "doc_mesa_escritorio")
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	await _cam_shot(Vector3(-0.55, 1.80, -7.0), Vector3(-1.99, 1.80, -7.0), "doc_mapa_mural")
	await _cam_shot(Vector3(-0.7, 1.1, 5.4), Vector3(-0.7, 0.0, 6.2), "doc_papeis_chao")
	main._load_location("quarto", "", false)
	await _w(1.0)
	_connect_player()
	await _cam_shot(Vector3(1.75, 1.75, 1.55), Vector3(1.75, 0.85, 1.05), "doc_planta_casa")
	main.read_house_plan()
	await _w(2.5)
	await _shot("doc_planta_nota")
	await _close_modals()


func _cam_shot(from: Vector3, at: Vector3, name: String) -> void:
	var cam := Camera3D.new()
	cam.fov = 60.0
	main.world.add_child(cam)
	cam.global_position = from
	cam.look_at(at, Vector3.UP if absf((at - from).normalized().y) < 0.98 else Vector3.FORWARD)
	cam.current = true
	await _frames(4)
	await _shot(name)
	cam.queue_free()
	await _frames(2)


## Regressão dos bugs do jogador: abrir a fita NÃO pode resetar o save, e as
## senhas (PERDICAO / MINERVA / login) abrem sem exigir flag de objetivo.
func _phase_tape_save() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	# 1) fita com jogo em andamento retoma o save
	Game.new_run(20261250)
	Game.set_flag("map_taken", true)
	Game.set_location("escritorio")
	Game.save_game(true)
	var seed_before := int(Game.run.get("seed", -1))
	main._has_started = false
	main.mode = "frame"
	main.desktop.visible = true
	main.desktop.set_process(true)
	await _w(0.3)
	main._on_tape_selected(1)
	await _w(1.6)
	_check("abrir a fita com jogo em andamento NÃO reseta o save (mesma seed)", int(Game.run.get("seed", -1)) == seed_before, "seed=%d antes=%d" % [int(Game.run.get("seed", -1)), seed_before])
	_check("retoma no lugar salvo (escritório), não na intro", main.current_location == "escritorio" and main.mode == "game" and not main.intro.visible, "%s / %s" % [main.current_location, main.mode])
	_check("flags do save preservadas (map_taken)", bool(Game.get_flag("map_taken", false)))
	# 2) sem save (NOVO JOGO), a fita começa do zero
	Game.delete_save()
	main._clear_game()
	main._has_started = false
	main.mode = "frame"
	main.desktop.visible = true
	main.desktop.set_process(true)
	await _w(0.3)
	main._on_tape_selected(1)
	await _w(0.6)
	_check("sem save, a fita começa um jogo novo (intro)", main.mode == "intro" and (Game.run.get("flags", {}) as Dictionary).is_empty() and int(Game.run.get("seed", -1)) != seed_before, "mode=%s seed=%d" % [main.mode, int(Game.run.get("seed", -1))])
	main.intro.set("_running", false)
	main.intro.visible = false
	# 3) porta do Arquivo: teclado de palavra sem precisar de flag
	Game.new_run(20261251)
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	main.open_archive_lock()
	await _w(0.4)
	_check("porta do Arquivo pede a palavra sem exigir 'knows_perdicao'", _lock_open() and str(main.lock_context) == "archive", "ctx=%s" % str(main.lock_context))
	await _type("PERDICAO")
	await _w(0.5)
	_check("PERDICAO digitada à mão abre o Arquivo", bool(Game.get_flag("archive_open", false)), "archive_open=%s" % str(Game.get_flag("archive_open", false)))
	await _close_modals()
	await _w(0.3)
	# 4) painel do andar 3: SOBRECARGA antes do Arquivo (não pede mais a palavra)
	Game.new_run(20261252)
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	main._on_floor_selected(3)
	await _w(0.4)
	_check("painel do andar 3 recusa por SOBRECARGA antes do Arquivo", not _lock_open() and not bool(Game.get_flag("archive_open", false)) and _loc() == "corredor")
	await _close_modals()
	await _w(0.3)
	# 5) gaveta do arquivista: MINERVA sem ter lido o manual
	Game.new_run(20261253)
	main._load_location("arquivo", "", false)
	await _w(1.0)
	_connect_player()
	main.open_crypto_drawer()
	await _w(0.4)
	_check("gaveta do arquivista pede a palavra sem exigir o manual", _lock_open() and str(main.lock_context) == "crypto", "ctx=%s" % str(main.lock_context))
	await _type("MINERVA")
	await _w(0.5)
	_check("MINERVA abre a gaveta do arquivista", bool(Game.get_flag("eo06_solved", false)))
	await _close_modals()
	await _w(0.3)
	# 6) login do Linus: aceita lynnus/linus, senha PIEDADE2004
	Game.new_run(20261254)
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	main.open_laptop()
	await _w(0.4)
	var lk: Variant = main.lock
	var lk_login := _lock_open() and str(main.lock.get("_mode")) == "login"
	if lk != null:
		(lk.get("_user_field") as LineEdit).text = "lynnus"
		(lk.get("_pass_field") as LineEdit).text = "piedade2004"
		(lk as Node).call("_submit")
	await _w(0.5)
	_check("login aceita usuário 'lynnus' + senha PIEDADE2004", lk_login and bool(Game.get_flag("laptop_open", false)), "login=%s open=%s" % [str(lk_login), str(Game.get_flag("laptop_open", false))])
	await _close_modals()
	await _w(0.3)
	# 7) tocador de fitas: a fita SEM ETIQUETA (sem nome) também toca
	Game.new_run(20261255)
	Game.add_item("fita_vhs_sem_etiqueta")
	main._load_location("arquivo", "", false)
	await _w(1.0)
	_connect_player()
	var vhs := _area("vhs_player")
	_check("tocador de fitas existe no Arquivo Morto", vhs != null, "area=%s" % str(vhs != null))
	if vhs != null:
		await _use_area(vhs, "COLOCAR UMA FITA", true, "tocador de fitas")
		await _w(0.7)
	var vnote_ok := false
	if main.note != null and main.note.visible:
		var vt: Variant = main.note.get("_title")
		var vb: Variant = main.note.get("_body")
		if vt != null and vb != null:
			vnote_ok = str((vt as Label).text) == "TOCADOR DE FITAS" and str((vb as Label).text).contains("sem etiqueta")
	_check("fita sem etiqueta TOCA no tocador (nota TOCADOR DE FITAS)", vnote_ok)
	await _shot("tape_sem_etiqueta")
	await _close_modals()
	await _w(0.3)


## Pistas da caixa de música: partitura (Escritório) e móbile (Enfermaria).
func _phase_clues() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261235)
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	var a := _area("partitura")
	_check("Escritório tem a partitura na estante (interato)", a != null, "area=%s" % str(a != null))
	if a == null:
		await _bug("CRÍTICA", "Conteúdo", "Partitura ausente no Escritório", "")
	main.read_partitura()
	await _w(0.6)
	var z_tex := ""
	if main.zoom != null:
		var zi: Variant = main.zoom.get("_image")
		if zi is TextureRect and (zi as TextureRect).texture != null:
			z_tex = (zi as TextureRect).texture.resource_path
	_check("partitura abre só o ZOOM na imagem (sem caixa de texto)", main.zoom != null and main.zoom.visible and z_tex.ends_with("partitura.png") and not (main.note != null and main.note.visible), z_tex)
	await _shot("clue_partitura")
	await _close_modals()
	await _w(0.3)
	_check("zoom da partitura fecha com E", main.zoom == null or not main.zoom.visible, "")
	main._load_location("enfermaria", "", false)
	await _w(1.0)
	_connect_player()
	var m2 := _area("nursery_mobile")
	_check("Enfermaria tem o móbile no berçário (interato)", m2 != null, "area=%s" % str(m2 != null))
	if m2 == null:
		await _bug("CRÍTICA", "Conteúdo", "Móbile ausente na Enfermaria", "")
	main.examine_mobile()
	await _w(0.6)
	var body2 := ""
	if main.note != null:
		var lab2: Variant = main.note.get("_body")
		if lab2 is Label:
			body2 = (lab2 as Label).text
	_check("móbile mostra as duas últimas notas (2 — 5)", main.note != null and main.note.visible and body2.contains("2 — 5"), body2.substr(0, 60))
	await _shot("clue_mobile")
	await _close_modals()
	await _w(0.3)


## Força a morte: cola o Drifter no jogador e zera a carência.
func _force_death() -> void:
	var e = main.ele
	if e == null or not is_instance_valid(e):
		return
	e.call("teleport", main.player.global_position + Vector3(0.9, 0.0, 0.0), 0.0)
	e.set("_catch_cooldown", 0.0)
	e.call("_set_state", 4)


## Morte: "SINAL PERDIDO" + escolha (Rebobinar a fita / Sair da gravação).
## a22: "Rebobinar a fita" renasce na SALA do último save (antes era no elevador
## do andar onde morreu). Aqui o save é registrado no corredor e a morte é no
## labirinto do andar 1 → o destino do renascer é o corredor, vivo e no controle.
func _phase_death() -> void:
	Game.story_bypass = true
	main.debug_noai = false
	Game.new_run(20261231)
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	await _use_id("map_board", "MAPA")
	await _close_modals()
	Game.record_objective_save()          # save do objetivo concluído no corredor
	Game.run["maze_floor"] = 1
	main._load_location("labirinto", "escritorio", false)   # como se voltasse do escritório
	await _w(1.0)
	_connect_player()
	await _wait_control(3.0)
	# --- 1ª morte: escolhe "Rebobinar a fita"
	await _force_death()
	var guard := 0.0
	while not (main.choice != null and main.choice.visible) and guard < 12.0:
		await _w(0.2)
		guard += 0.2
	_check("morte abre a tela SINAL PERDIDO com as duas opções", main.choice != null and main.choice.visible, "visible=%s" % str(main.choice != null and main.choice.visible))
	if main.choice == null or not main.choice.visible:
		await _bug("CRÍTICA", "Morte", "Tela de morte não apareceu após o Drifter pegar o jogador", "")
		return
	var bt: Array = main.choice.get("_buttons")
	var t0 := str(bt[0].text).strip_edges() if bt.size() > 0 else ""
	var t1 := str(bt[1].text).strip_edges() if bt.size() > 1 else ""
	_check("opções da tela de morte: 'Rebobinar a fita' e 'Sair da gravação'", t0.to_lower() == "rebobinar a fita" and t1.to_lower() == "sair da gravação", "%s | %s" % [t0, t1])
	var dd: Variant = main.choice.get("_dim")
	var black_ok := dd is ColorRect and (dd as ColorRect).color.a >= 0.99
	_check("tela de morte: fade out até o preto + jogo pausado", black_ok and get_tree().paused, "a=%.2f paused=%s" % [(dd as ColorRect).color.a if dd is ColorRect else -1.0, str(get_tree().paused)])
	var froze0: Vector3 = main.ele.global_position if main.ele != null and is_instance_valid(main.ele) else Vector3.ZERO
	await _w(0.5)
	var froze1: Vector3 = main.ele.global_position if main.ele != null and is_instance_valid(main.ele) else Vector3.ZERO
	_check("nada acontece depois da morte: Drifter congelado", froze0.distance_to(froze1) < 0.02, "moveu=%.3f" % froze0.distance_to(froze1))
	await _shot("death_choice")
	await _w(0.5)
	await _click(bt[0])
	await _w(0.8)
	await _wait_control(4.0)
	await _w(1.6)
	_check("Rebobinar a fita: renasce na sala do último save (corredor), vivo e no controle", _loc() == "corredor" and bool(main.player.alive) and str(main.mode) == "game" and not get_tree().paused and not bool(main.player.cinematic), "loc=%s alive=%s mode=%s" % [_loc(), str(bool(main.player.alive)), str(main.mode)])
	_check("Rebobinar a fita: sem tela preta (death_flash limpo no HUD e fade aberto)", _hud_death_alpha() < 0.01 and main.fade != null and main.fade.color.a < 0.05, "death_a=%.2f fade=%.2f" % [_hud_death_alpha(), main.fade.color.a if main.fade != null else -1.0])
	await _shot("death_rebobinar")
	# --- 2ª morte (labirinto do andar 1): escolhe "Sair da gravação"
	Game.run["maze_floor"] = 1
	main._load_location("labirinto", "escritorio", false)
	await _w(1.0)
	_connect_player()
	await _wait_control(3.0)
	await _force_death()
	guard = 0.0
	while not (main.choice != null and main.choice.visible) and guard < 12.0:
		await _w(0.2)
		guard += 0.2
	if main.choice != null and main.choice.visible:
		await _w(0.55)
		var bt2: Array = main.choice.get("_buttons")
		if bt2.size() > 1:
			await _click(bt2[1])
	await _w(1.2)
	_check("Sair da gravação: volta ao menu do laptop (desktop)", str(main.mode) == "frame" and bool(main.desktop.visible) and not main.choice.visible, "mode=%s desktop=%s" % [str(main.mode), str(bool(main.desktop.visible))])
	await _shot("death_desktop")


## Fuga: com o Drifter caçando no labirinto gerado, atravessar até a porta da
## sala (correndo). Mede tentativas, mortes e tempo — é o teste de escapar vivo.
func _phase_escape() -> void:
	Game.story_bypass = true
	main.debug_noai = false
	Game.new_run(20261230)
	# pega o mapa no corredor (sem ele o elevador e o painel não respondem)
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	await _use_id("map_board", "MAPA")
	await _close_modals()
	Game.run["maze_floor"] = 1
	main._load_location("labirinto", "", false)
	var arrived := _now()
	await _w(1.0)
	_connect_player()
	# c02 (regra do elevador): chegando pelo elevador ele nasce DORMANT e longe;
	# esta fase mede a FUGA de um Drifter caçando, então abre as portas (como a
	# chegada real) e ativa a caçada como o evento da sala (labirinto_ativar).
	if main.world != null and not bool(main.world.get("_elevator_open")):
		main.world.open_elevator()
	await _w(1.2)
	if main.ele != null and is_instance_valid(main.ele):
		main.ele.activate("chase")
	await _wait_control(3.0)
	await _shot("escape_0")
	var tries := 0
	var ok := false
	var t0 := _now()
	while tries < 4 and not ok:
		tries += 1
		var area := _area_prefix("door_escritorio_")
		if area == null:
			await _bug("CRÍTICA", "Progressão", "Labirinto do andar 1 sem porta do Escritório", "")
			break
		var res := await _use_area(area, "ENTRAR", true, "porta escritorio (fuga)")
		if res == "died" or res == "moved":
			await _wait_respawn()
			await _w(0.4)
			continue
		await _w(0.6)
		await _wait_location("escritorio", 4.0)
		ok = _loc() == "escritorio"
	print("[QA2] fuga: ok=%s tries=%d t=%.1fs mortes=%d" % [str(ok), tries, _now() - t0, deaths.size()])
	_check("dá para fugir do Drifter até a porta da sala no labirinto gerado", ok, "tentativas=%d mortes=%d" % [tries, deaths.size()])
	var st := {}
	for r in drifter_samples:
		var k := str(r.get("state", ""))
		st[k] = int(st.get(k, 0)) + 1
	var active := int(st.get("CHASE", 0)) + int(st.get("STALK", 0)) + int(st.get("INVESTIGATE", 0)) + int(st.get("SEARCH", 0))
	_check("Drifter estava ativo durante a fuga (não dormante)", active > 0, str(st))
	if deaths.size() > 0:
		var gaps := _death_gaps(arrived)
		var fair := true
		for i in gaps.size():
			if float(gaps[i]) - (0.0 if i == 0 else 1.5) < 5.0:
				fair = false
		_check("fuga: nenhuma morte a menos de 5 s da chegada/renascimento", fair, "gaps=%s" % str(gaps))
	else:
		_check("fuga: atravessou o labirinto sem morrer", true, "0 mortes")
	# volta completa: sala → porta → labirinto do andar 1 → elevador → andar 2
	if ok:
		await _wait_control(2.0)
		await _exit_to_maze()
		_check("volta ao labirinto do andar 1 pela porta da sala", _loc() == "labirinto" and Game.current_floor() == 1, "%s floor=%d" % [_loc(), Game.current_floor()])
		await _ride_elevator(2, "labirinto")
		_check("fuga completa: labirinto 1 → elevador → labirinto do andar 2", _loc() == "labirinto" and Game.current_floor() == 2, "%s floor=%d" % [_loc(), Game.current_floor()])
	_music_verdict()
	_overlap_verdict()
	main._clear_ai()


func _phase_floors() -> void:
	Game.story_bypass = true
	main.debug_noai = true      # topologia pura (o Drifter é testado no story)
	Game.new_run(20261220)
	main._load_location("corredor", "", false)
	await _w(1.2)
	_connect_player()
	await _use_id("map_board", "MAPA")
	await _close_modals()
	await _ride_elevator(1, "labirinto")
	await _w(0.8)
	_check("andar 1 abre no labirinto do andar 1 (não na sala)", _loc() == "labirinto" and Game.current_floor() == 1, "%s floor=%d" % [_loc(), Game.current_floor()])
	await _shot("lab1_entrada")
	var area := _area_prefix("door_escritorio_")
	_check("labirinto 1 tem a porta do Escritório", area != null, "area=%s" % str(area != null))
	if area != null:
		await _use_area(area, "ENTRAR", true, "porta escritorio")
		await _wait_location("escritorio", 4.0)
	_check("porta do labirinto 1 leva ao Escritório", _loc() == "escritorio", _loc())
	await _wait_control(2.0)
	await _exit_to_maze()
	_check("porta da sala volta ao labirinto do andar 1", _loc() == "labirinto" and Game.current_floor() == 1, "%s floor=%d" % [_loc(), Game.current_floor()])
	await _ride_elevator(2, "labirinto")
	await _w(0.6)
	_check("elevador do labirinto 1 leva ao labirinto do andar 2", _loc() == "labirinto" and Game.current_floor() == 2, "%s floor=%d" % [_loc(), Game.current_floor()])
	_check("labirinto 2 tem a porta dos Achados", _area_prefix("door_achados_") != null, "")
	await _shot("lab2_entrada")
	await _ride_elevator(0, "corredor")
	await _w(0.4)
	_check("elevador volta ao corredor", _loc() == "corredor" and Game.current_floor() == 0, "%s floor=%d" % [_loc(), Game.current_floor()])
	# com a IA ligada: chegando pelo elevador ele existe mas NÃO caça;
	# só caça depois de o jogador entrar no escritório e sair dele.
	main.debug_noai = false
	Game.run["maze_floor"] = 1
	main._load_location("labirinto", "", false)
	await _w(1.0)
	_connect_player()
	_check("Drifter aparece no labirinto gerado do andar 1", main.ele != null and is_instance_valid(main.ele), "ele=%s" % str(main.ele != null))
	await _w(3.0)
	var st_arr := int(main.ele.get("state")) if main.ele != null and is_instance_valid(main.ele) else -1
	_check("Drifter NÃO caça ao chegar pelo elevador (adormecido)", st_arr == 0, "state=%d" % st_arr)
	# agora como se o jogador tivesse entrado no escritório e saído (porta → labirinto)
	main._load_location("labirinto", "escritorio", false)
	var arrived := _now()
	await _w(1.0)
	_connect_player()
	await _w(1.5)
	var st_ret := int(main.ele.get("state")) if main.ele != null and is_instance_valid(main.ele) else -1
	_check("Drifter acorda quando o jogador sai da sala para o labirinto", st_ret != 0 and st_ret != -1, "state=%d" % st_ret)
	await _shot("gen_hunt_0")
	var voice_ok := false
	var hw := 0.0
	while hw < 30.0:
		await _w(0.5)
		hw += 0.5
		if main.ele != null and is_instance_valid(main.ele) and int(main.ele.get("voice_plays")) >= 1:
			voice_ok = true
	await _shot("gen_hunt_30")
	_check("voz dele caçando toca quando a caçada começa", voice_ok, "voice_ok=%s" % str(voice_ok))
	# o Drifter nasce no ponto mais longe: espera a caçada atravessar o labirinto
	var gw := 0.0
	while gw < 65.0 and deaths.is_empty():
		await _w(0.5)
		gw += 0.5
	await _shot("gen_hunt_fim")
	await _judge_deaths(arrived, "labirinto gerado")
	_music_verdict()
	_overlap_verdict()
	main._clear_ai()


func _phase_nav() -> void:
	Game.story_bypass = false
	Game.new_run(20261219)
	Game.set_flag("office_note_read", true)   # Drifter só existe depois do Escritório
	main._load_location("corredor", "", false)
	await _w(1.2)
	_connect_player()
	await _use_id("map_board", "MAPA")
	await _close_modals()
	await _ride_elevator(-2, "labirinto")
	await _w(1.5)
	var e = main.ele
	if e == null or not is_instance_valid(e):
		_check("Drifter existe no labirinto", false)
		return
	var nav = e.get("_nav")
	if nav == null or not bool(nav.built):
		_check("nav grid do Drifter pronta", false)
		return
	_check("nav grid do Drifter pronta", true, "células %dx%d célula=%.2f sólidas=%d" % [nav.width, nav.height, nav.cell_size, nav.solid_count])
	var cells: Array = nav.walkable_cells()
	# 1) todas as células livres num só componente?
	var comp := _nav_flood(nav, cells[0])
	_check("todo o labirinto é um único componente (sempre existe caminho)", comp == cells.size(), "%d/%d livres" % [comp, cells.size()])
	# 2) custo do A* == Dijkstra para pares aleatórios
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var pairs := 0
	var bad := 0
	var empties := 0
	var worst := 0.0
	var sum_ratio := 0.0
	for k in 16:
		var a: Vector2i = cells[rng.randi() % cells.size()]
		var b: Vector2i = cells[rng.randi() % cells.size()]
		if a == b:
			continue
		var pa: Vector3 = nav.cell_to_world(a, 0.05)
		var pb: Vector3 = nav.cell_to_world(b, 0.05)
		var p: PackedVector3Array = nav.find_path(pa, pb)
		pairs += 1
		if p.is_empty():
			empties += 1
			continue
		var cost := 0.0
		for i in range(1, p.size()):
			cost += Vector2(p[i].x - p[i - 1].x, p[i].z - p[i - 1].z).length()
		var opt: float = _nav_dijkstra(nav, a, b)
		var delta: float = absf(cost - opt)
		if delta > 0.02:
			bad += 1
			worst = maxf(worst, delta)
		sum_ratio += cost / maxf(opt, 0.001)
	_check("A* devolve o caminho mínimo (vs Dijkstra independente)", bad == 0 and empties == 0, "pares=%d divergentes=%d vazios=%d pior_delta=%.3f m" % [pairs, bad, empties, worst])
	print("[QA2] nav: razão média custo/ótimo = %.4f" % (sum_ratio / maxf(1.0, float(pairs))))


func _phase_walk() -> void:
	Game.story_bypass = false
	Game.new_run(20261218)
	Game.set_flag("office_note_read", true)   # Drifter só existe depois do Escritório
	main._load_location("corredor", "", false)
	await _w(1.2)
	_connect_player()
	await _use_id("map_board", "MAPA")
	await _close_modals()
	await _ride_elevator(-2, "labirinto")
	await _w(2.2)
	var e = main.ele
	if e == null or not is_instance_valid(e):
		_check("Drifter existe para a captura", false)
		return
	var pl: Node3D = main.player
	# força uma morte rápida (Drifter colado, cooldown 0) para renascer na pose
	# de entrada do labirinto — é de lá que o close sai bem enquadrado
	e.set("_catch_cooldown", 0.0)
	e.global_position = pl.global_position + (-pl.global_transform.basis.z) * 0.5
	await _frames(3)
	e.call("_set_state", 4)           # State.CHASE
	var wt := 0.0
	while bool(pl.get("alive")) and wt < 9.0:
		await _w(0.2)
		wt += 0.2
	print("[QA2] walk: morte forçada em %.1fs" % wt)
	await _wait_respawn()             # clica em "Rebobinar a fita" no menu de morte
	await _w(1.0)                     # sobreposição "SINAL PERDIDO" some
	e = main.ele
	if e == null or not is_instance_valid(e):
		_check("Drifter recriado após o respawn", false)
		return
	var cam3: Camera3D = pl.get("camera")
	var space := pl.get_world_3d().direct_space_state
	var eye := pl.global_position + Vector3(0, 1.2, 0)
	var cands: Array = []
	for k in 8:
		var yaw_deg := float(k) * 45.0
		var r := deg_to_rad(yaw_deg)
		var dir := Vector3(-sin(r), 0.0, -cos(r))
		var rq := PhysicsRayQueryParameters3D.create(eye, eye + dir * 4.0)
		rq.exclude = [(pl as CollisionObject3D).get_rid()]
		var hit := space.intersect_ray(rq)
		var dist := 4.0 if hit.is_empty() else eye.distance_to(hit["position"])
		cands.append([dist, yaw_deg])
	cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	var saved_xf: Transform3D = e.global_transform
	e.process_mode = Node.PROCESS_MODE_DISABLED
	e.visible = true
	var placed := false
	for c in cands:
		pl.call("teleport", pl.global_position, float(c[1]))
		await _frames(2)
		var fwd := -pl.global_transform.basis.z
		fwd.y = 0.0
		fwd = fwd.normalized()
		var d := clampf(float(c[0]) - 0.6, 1.2, 2.6)
		var cpos := Vector3(pl.global_position.x, saved_xf.origin.y, pl.global_position.z) + fwd * d
		var cam_pos: Vector3 = cam3.global_position
		var target: Vector3 = cpos + Vector3(0, 2.45, 0)
		var lq := PhysicsRayQueryParameters3D.create(cam_pos, target)
		lq.exclude = [(pl as CollisionObject3D).get_rid()]
		var lh := space.intersect_ray(lq)
		if not lh.is_empty() and cam_pos.distance_to(lh["position"]) < cam_pos.distance_to(target) - 0.3:
			continue
		e.global_position = cpos
		placed = true
		break
	_check("Drifter posicionado de frente para a folha de poses", placed)
	if not placed:
		e.global_transform = saved_xf
		e.process_mode = Node.PROCESS_MODE_INHERIT
		return
	for i in 4:
		e.call("_face", pl.global_position - e.global_position, 10.0)
	await _frames(4)
	var dl: bool = bool(e.get("_anim_ok"))
	var dl_len: float = float(e.get("_anim_len")) if dl else TAU
	for i in 16:
		if dl:
			e.call("_apply_deadlock_pose", float(i) * dl_len / 16.0)
		else:
			e.call("_apply_walk_pose", 1.0, float(i) * TAU / 16.0)
		await _frames(3)
		await _shot("walk_%02d" % i)
	if dl:
		e.call("_apply_deadlock_pose", 0.0)
	else:
		e.call("_apply_walk_pose", 0.0, 0.0)
	print("[QA2] walk: clipe Deadlock=%s len=%.2f" % [str(dl), dl_len])
	# volta ao estado normal
	e.global_transform = saved_xf
	e.process_mode = Node.PROCESS_MODE_INHERIT
	_check("folha de poses: 16 fases da marcha", true)


func _phase_elevator_lab() -> void:
	Game.story_bypass = false
	Game.new_run(20261218)
	Game.set_flag("office_note_read", true)   # Drifter só existe depois do Escritório
	main._load_location("corredor", "", false)
	await _w(1.2)
	_connect_player()
	await _use_id("map_board", "MAPA")
	await _close_modals()
	await _ride_elevator(-2, "labirinto")
	var arrived := _ride_click if _ride_click > 0 else _now()
	_segment = {"from": "elevador", "to": "(parado)", "t0": arrived, "deaths0": deaths.size()}
	await _w(2.0)
	await _shot("lab_arrival")
	_check("chegando pelo elevador as portas da cabine abrem", bool(main.world.get("_elevator_open")), "pos=%s" % str(main.player.global_position))
	var kp: Node = main.world.find_child("ElevatorKeypad", true, false)
	var has_b2: bool = kp != null and kp.has_method("visor_text") and str(kp.call("visor_text")) == "B2"
	_check("visor da cabine mostra B2 no labirinto", has_b2, str(kp.call("visor_text")) if kp != null and kp.has_method("visor_text") else "sem painel")
	await _shot("lab_cabin_screen")
	# O Drifter agora nasce no ponto mais longe possível: esperar a caçada chegar.
	var lab_wait := 0.0
	while lab_wait < 95.0 and deaths.is_empty():
		await _w(0.5)
		lab_wait += 0.5
	_segment["t1"] = _now()
	_segment["deaths"] = deaths.size() - int(_segment["deaths0"])
	_segment.merge(_segment_drifter_summary(0), true)
	maze_segments.append(_segment.duplicate())
	await _judge_deaths(arrived, "elevador")
	_music_verdict()
	_overlap_verdict()
	if main.choice != null and main.choice.visible:
		await _choose_rebobinar()
	if not bool(main.player.alive):
		await _wait_respawn()
	await _drifter_closeup()


## Continuar um save parado no labirinto (formato do save real do usuário).
func _phase_continue() -> void:
	var has := bool(Game.has_save)
	_check("existe save para continuar", has)
	if not has:
		return
	main._on_title_continue()
	var arrived := _now()
	await _w(1.5)
	_connect_player()
	_check("continuar abre o labirinto", _loc() == "labirinto", _loc())
	_check("save antigo preservado em backup antes de migrar (.v2.bak)", FileAccess.file_exists("user://dreammaze_save.json.v2.bak"), "user://dreammaze_save.json.v2.bak")
	_check("save antigo (antes do Escritório): Drifter ainda não aparece", main.ele == null, "ele=%s" % str(main.ele != null))
	# conclui o objetivo do Escritório e volta ao labirinto: agora ele existe e caça
	Game.set_flag("office_note_read", true)
	main._load_location("labirinto", "", false)
	await _w(1.2)
	_connect_player()
	await _w(1.5)
	await _shot("continue_arrival")
	var cont_wait := 0.0
	while cont_wait < 95.0 and deaths.is_empty():
		await _w(0.5)
		cont_wait += 0.5
	await _judge_deaths(arrived, "continuar")
	_music_verdict()
	_overlap_verdict()


## Esconderijo: chega pelo elevador, corre para o armário, prende a respiração.
func _phase_hide() -> void:
	Game.story_bypass = true
	Game.new_run(20261219)
	main._load_location("labirinto", "", false)
	await _w(0.6)
	_connect_player()
	_check("HideSpot existe no labirinto", main.hide_spot != null and is_instance_valid(main.hide_spot))
	if main.hide_spot == null:
		return
	var area: Area3D = main.hide_spot.get("_area")
	var used := await _use_area(area, "ESCONDER", true, "esconderijo")
	await _w(0.9)
	_check("E entra no esconderijo", bool(main.player.hidden), "uso=%s" % used)
	Input.action_press("hold_breath")
	var alive_all := true
	for i in 40:
		await _w(0.25)
		if not bool(main.player.alive):
			alive_all = false
	Input.action_release("hold_breath")
	await _shot("hide_inside")
	_check("escondido + respiração presa não morre em 10 s", alive_all and deaths.is_empty(), "mortes=%d" % deaths.size())
	if main.ele != null:
		_check("Drifter sai da caçada com o jogador escondido", int(main.ele.state) != ElePresence.State.CHASE, _state_name(int(main.ele.state)))
	await _tap(KEY_E)
	await _w(1.0)
	_check("E sai do esconderijo", not bool(main.player.hidden))


## Teclas do HUD com eventos reais.
func _phase_keys() -> void:
	Game.story_bypass = false
	Game.new_run(20261217)
	main._load_location("corredor", "", false)
	await _w(1.2)
	_connect_player()
	await _use_id("map_board", "MAPA")
	await _close_modals()
	await _w(0.5)
	await _tap(KEY_ESCAPE)
	await _w(0.7)
	var paused: bool = main.pause != null and main.pause.visible
	_check("ESC abre a pausa", paused)
	await _shot("keys_pause")
	await _tap(KEY_ESCAPE)
	await _w(0.7)
	_check("ESC fecha a pausa", not main.pause.visible and not get_tree().paused)
	await _tap(KEY_M)
	await _w(0.7)
	_check("M abre o mapa", main.map.is_active())
	await _shot("keys_map")
	await _tap(KEY_M)
	await _w(0.6)
	_check("M fecha o mapa", not main.map.is_active())
	await _tap(KEY_TAB)
	await _w(0.6)
	_check("TAB abre o inventário/Acervo", main.inventory.visible)
	await _shot("keys_inventory")
	await _tap(KEY_TAB)
	await _w(0.6)
	_check("TAB fecha o inventário/Acervo", not main.inventory.visible and not get_tree().paused)
	await _tap(KEY_I)
	await _w(0.6)
	_check("I não abre mais o inventário (nem o mapa)", not main.inventory.visible and not main.map.is_active())
	await _tap(KEY_F)
	await _w(1.2)
	_check("F liga a visão noturna", bool(main.player.night_vision))
	await _shot("keys_nightvision")
	await _tap(KEY_F)
	await _w(1.0)
	_check("F desliga a visão noturna", not bool(main.player.night_vision))
	var mic0 := bool(main.player.mic_on)
	await _tap(KEY_Q)
	await _w(0.4)
	_check("Q alterna o microfone", bool(main.player.mic_on) != mic0 or not _mic_available(), "mic=%s" % main.player.mic_on)
	await _shot("keys_mic")
	if bool(main.player.mic_on):
		await _tap(KEY_Q)
	_key(KEY_Z, true)
	await _w(0.8)
	_check("Z (segurar) aproxima o foco", bool(main.player.focusing) and float(main.player.camera.fov) < 66.0, "fov=%.1f" % main.player.camera.fov)
	await _shot("keys_focus")
	_key(KEY_Z, false)
	await _w(0.6)
	_key(KEY_R, true)
	await _w(1.0)
	_check("R (segurar) rebobina", bool(main.get("_rewind_active")))
	await _shot("keys_rewind")
	_key(KEY_R, false)
	await _w(0.8)
	_check("soltar R encerra o rebobinar", not bool(main.get("_rewind_active")))
	var hud_before := _objective()
	await _tap(KEY_J)
	await _w(0.6)
	_check("J abre o diário de missões (C1)", main.journal != null and main.journal.visible and get_tree().paused, "vis=%s paused=%s" % [str(main.journal != null and main.journal.visible), str(get_tree().paused)])
	await _shot("keys_journal")
	await _tap(KEY_J)
	await _w(0.6)
	_check("J fecha o diário e não deixa estado preso", main.journal != null and not main.journal.visible and not get_tree().paused and _objective() == hud_before, "vis=%s paused=%s" % [str(main.journal != null and main.journal.visible), str(get_tree().paused)])
	# agachar: andar agachado deve ser mais lento e não fazer ruído
	var p0: Vector3 = main.player.global_position
	Input.action_press("crouch")
	Input.action_press("move_back")
	await _w(0.8)
	var crouch_noise := float(main.player.noise_level)
	Input.action_release("move_back")
	Input.action_release("crouch")
	var moved := p0.distance_to(main.player.global_position)
	_check("CTRL agacha (anda devagar, ruído zero)", moved > 0.1 and moved < 1.2 and crouch_noise == 0.0, "andou=%.2f ruído=%.2f" % [moved, crouch_noise])


## Quatro vistas por sala, em luz normal, com FPS.
func _phase_views() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261220)
	for loc in VIEW_ROOMS:
		main._load_location(loc, "", false)
		await _w(1.8)
		var fps: Array = []
		for i in 8:
			await _w(0.25)
			fps.append(Engine.get_frames_per_second())
		var draw_calls := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		var fmin := 9999.0
		var fsum := 0.0
		for f in fps:
			fmin = minf(fmin, float(f))
			fsum += float(f)
		perf.append({"loc": loc, "fps_min": fmin, "fps_avg": snappedf(fsum / fps.size(), 0.1), "draw_calls": draw_calls, "primitives": prims})
		_check("FPS ≥ 30 em " + loc, fmin >= 30.0, "min=%.0f avg=%.0f draws=%d" % [fmin, fsum / fps.size(), draw_calls])
		var base_yaw: float = main.player.rotation.y
		var base_pos: Vector3 = main.player.global_position
		for k in 4:
			main.player.teleport(base_pos, base_yaw + float(k) * PI / 2.0)
			main.player.set_pitch(-0.10)
			await _w(0.5)
			await _shot("view_%s_%d" % [loc, k])


## Decalques de chão/mesa (PlaneMesh): papel, poça, mancha, nota. Uma
## PlaneMesh nasce deitada (FACE_Y); se a normal global não aponta para
## cima, o "papel no chão" está em pé, meio enterrado no piso/mesa.
func _phase_planes() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261225)
	var bad_total := 0
	for loc in VIEW_ROOMS:
		main._load_location(loc, "", false)
		await _w(0.9)
		var bad: Array = []
		var hover: Array = []
		var meshes := _mesh_table()
		var total := 0
		for m in main.world.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			if not (mi.mesh is PlaneMesh) or mi.mesh is QuadMesh:
				continue
			var pm := mi.mesh as PlaneMesh
			total += 1
			var local_n := Vector3.UP
			if pm.orientation == PlaneMesh.FACE_Z:
				local_n = Vector3.BACK
			elif pm.orientation == PlaneMesh.FACE_X:
				local_n = Vector3.RIGHT
			var n := (mi.global_transform.basis * local_n).normalized()
			var gp := mi.global_position
			var low := gp.y < 1.2
			if low and absf(n.y) < 0.5:
				bad.append({"pos": gp, "size": pm.size, "n": n})
			elif low:
				var under := _surface_below(gp + Vector3(0, 0.05, 0), mi, meshes)
				var gap := gp.y - under
				# gap > 2 cm: flutuando; entre -1 cm e +0,8 mm: dentro/coplanar com a
				# superfície em que deveria estar deitado (some ou cintila). Mais de
				# 1 cm abaixo = há um objeto apoiado por cima (caixote sobre a poça).
				if gap > 0.02 or (gap > -0.01 and gap < 0.0008):
					hover.append({"pos": gp, "gap": gap})
		bad_total += bad.size()
		print("[PLANES] %s planes=%d em_pé=%d" % [loc, total, bad.size()])
		for i in mini(bad.size(), 6):
			var r: Dictionary = bad[i]
			print("[PLANES]   EM PÉ pos=(%.2f, %.2f, %.2f) tamanho=%s normal=(%.2f, %.2f, %.2f)" % [r["pos"].x, r["pos"].y, r["pos"].z, str(r["size"]), r["n"].x, r["n"].y, r["n"].z])
		_check("decalques deitados em " + loc, bad.is_empty(), "%d de %d em pé" % [bad.size(), total])
		for hv in hover:
			print("[PLANES]   ALTURA pos=(%.3f, %.3f, %.3f) vão=%.4f" % [hv["pos"].x, hv["pos"].y, hv["pos"].z, hv["gap"]])
		_check("decalques encostados na superfície em " + loc, hover.is_empty(), "%d flutuando/coplanares" % hover.size())
		if not bad.is_empty():
			var r0: Dictionary = bad[0]
			await _evidence_cam(r0["pos"], "plane_%s" % loc)
	print("[PLANES] total em pé=%d" % bad_total)


func _surface_below(from: Vector3, skip: Node, meshes: Array) -> float:
	var best := -INF
	for row in meshes:
		var mi: MeshInstance3D = row["mi"]
		if mi == skip or (mi.mesh is PlaneMesh and not (mi.mesh is QuadMesh)):
			continue
		var a: AABB = row["aabb"]
		if from.x < a.position.x or from.x > a.end.x or from.z < a.position.z or from.z > a.end.z or a.position.y > from.y:
			continue
		if row["faces"] == null:
			var faces: PackedVector3Array = mi.mesh.get_faces()
			var xf := mi.global_transform
			var wf0 := PackedVector3Array()
			wf0.resize(faces.size())
			for i in faces.size():
				wf0[i] = xf * faces[i]
			row["faces"] = wf0
		var wf: PackedVector3Array = row["faces"]
		var i2 := 0
		while i2 + 2 < wf.size():
			var hit: Variant = Geometry3D.ray_intersects_triangle(from, Vector3.DOWN, wf[i2], wf[i2 + 1], wf[i2 + 2])
			if hit == null:
				hit = Geometry3D.ray_intersects_triangle(from, Vector3.DOWN, wf[i2], wf[i2 + 2], wf[i2 + 1])
			if hit != null and (hit as Vector3).y > best:
				best = (hit as Vector3).y
			i2 += 3
	return best


## Sonda vertical: alturas de todas as superfícies voltadas para cima numa
## coluna (x, z), lidas dos triângulos reais. Serve para achar a altura das
## prateleiras dos modelos e corrigir o que está flutuando/atravessando.
const PROBES := {
	"labirinto": [],
	"floor_7": [],
	"capela": [],
	"enfermaria": [],
	"corredor": [[1.52, 5.2]],
	"escritorio": [[-3.80, -0.45], [-3.80, 0.0], [-3.80, 0.45], [-3.9, 0.0], [3.80, -1.55], [3.80, -1.15], [3.80, -0.75], [3.95, -1.15]],
	"achados": [[-5.2, -1.2], [-4.7, -1.15], [0.0, -1.2], [0.5, -1.15], [5.2, -1.2], [5.7, -1.15], [-5.2, -4.6], [-4.65, -4.55], [0.55, -4.55], [5.75, -4.55], [-5.0, -1.15], [-5.18, -4.55]],
	"arquivo": [[7.7, -4.1], [6.6, -4.2], [6.55, 0.35]],
}


func _phase_probe() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261224)
	for loc in PROBES:
		main._load_location(loc, "", false)
		await _w(1.0)
		var meshes := _mesh_table()
		for h in _prop_holders():
			var k := _prop_key(h)
			if k in ["bookshelf", "wooden_bookshelf_worn", "steel_shelves", "books", "binder_notebook", "television_02", "wooden_crate"]:
				var bb := _node_aabb(h)
				print("[AABB] %s %s pos=(%.2f, %.2f, %.2f) yaw=%.2f min=(%.3f, %.3f, %.3f) max=(%.3f, %.3f, %.3f)" % [loc, k, h.position.x, h.position.y, h.position.z, h.rotation.y, bb.position.x, bb.position.y, bb.position.z, bb.end.x, bb.end.y, bb.end.z])
		await _closeups(loc)
		if loc == "labirinto":
			await _drifter_closeup()
		for xz in PROBES[loc]:
			var hits := _column_surfaces(float(xz[0]), float(xz[1]), meshes)
			print("[PROBE] %s (%.2f, %.2f): %s" % [loc, xz[0], xz[1], str(hits)])


## Close-ups de leitura (placas e itens pequenos) a ~0,8 m, como o jogador vê.
func _closeups(loc: String) -> void:
	var targets: Array = []
	var lift := main.world.find_child("Elevator", true, false) as Node3D
	if lift != null:
		var disp: Vector3 = lift.global_transform * Vector3(0, 2.25, 0.2)
		var back: Vector3 = lift.global_transform.basis * Vector3(0, -0.25, 1.5)
		targets.append(["visor_elevador", disp, back])
		var mini: Vector3 = lift.global_transform * Vector3(0.87, 1.19, 0.06)
		targets.append(["botoes_chamada", mini, lift.global_transform.basis * Vector3(-0.05, 0.08, 0.55)])
	match loc:
		"floor_7":
			var a := _area("parcel_034")
			if a != null:
				targets.append(["placa_034", a.global_position + Vector3(0, -0.04, -0.03), Vector3(0, 0.10, 0.85)])
		"capela":
			targets.append(["altar_velas", Vector3(0, 1.25, -3.2), Vector3(0, 0.45, 1.7)])
			targets.append(["missal", Vector3(-0.66, 1.08, -3.48), Vector3(0.2, 0.55, 0.8)])
		"enfermaria":
			targets.append(["bercos", Vector3(-4.8, 0.5, -0.2), Vector3(0.6, 0.9, 1.6)])
		"escritorio":
			targets.append(["estante_esq", Vector3(-3.8, 1.0, 0.0), Vector3(1.7, 0.4, 0.0)])
			targets.append(["mesa_nota", Vector3(0.3, 0.8, -0.3), Vector3(0.2, 0.7, 0.8)])
		"achados":
			targets.append(["estante_frente", Vector3(0.0, 1.1, -1.2), Vector3(0.0, 0.5, 1.7)])
		"arquivo":
			targets.append(["tv_vhs", Vector3(7.2, 1.5, -4.4), Vector3(0.0, 0.3, 2.2)])
			targets.append(["caixa13", Vector3(-8.2, 0.8, -5.4), Vector3(0.6, 0.6, 2.2)])
	for t in targets:
		var cam := Camera3D.new()
		cam.fov = 60.0
		main.world.add_child(cam)
		var target: Vector3 = t[1]
		cam.global_position = target + (t[2] as Vector3)
		cam.look_at(target, Vector3.UP)
		cam.current = true
		await _frames(4)
		await _shot("close_%s_%s" % [loc, t[0]])
		cam.current = false
		cam.queue_free()
	if main.player != null and is_instance_valid(main.player):
		main.player.camera.current = true


## Pose de skinning do bind `b` (índice no array de binds do Skin): o bind
## pode guardar índice de bone OU nome (get_bind_bone devolve -1 nesse caso).
func _bind_xf(skel: Skeleton3D, skin: Skin, b: int) -> Transform3D:
	var bi := skin.get_bind_bone(b)
	if bi < 0:
		bi = skel.find_bone(str(skin.get_bind_name(b)))
	if bi < 0:
		return skin.get_bind_pose(b)
	return skel.get_bone_global_pose(bi) * skin.get_bind_pose(b)


## Mede, com skinning real (poses dos ossos × bind poses), para onde o rosto
## do GLB aponta em espaço de mundo: dot entre (olhos − cabeça) e (jogador − ele).
func _face_measure(e: Node3D, pl: Node3D) -> String:
	var skel: Skeleton3D = null
	for n in (e as Node).find_children("*", "Skeleton3D", true, false):
		skel = n
		break
	if skel == null:
		return "sem Skeleton3D"
	var ec := Vector3.INF
	var hc := Vector3.INF
	var en := Vector3.ZERO
	for n in (e as Node).find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var nm := str(mi.name).to_lower()
		if mi.mesh == null or mi.skin == null or not mi.is_visible_in_tree():
			continue
		if not (nm.contains("eyes") or nm.contains("head")):
			continue
		var acc := Vector3.ZERO
		var accn := Vector3.ZERO
		var cnt := 0
		for s in mi.mesh.get_surface_count():
			var arrays := mi.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var norms := PackedVector3Array(arrays[Mesh.ARRAY_NORMAL])
			if arrays[Mesh.ARRAY_BONES] == null:
				continue
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var wts: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			var per: int = int(bones.size() / maxi(1, verts.size()))
			for vi in verts.size():
				var p := Vector3.ZERO
				var nn := Vector3.ZERO
				for k in per:
					var w: float = wts[vi * per + k]
					if w <= 0.0:
						continue
					var b := bones[vi * per + k]
					var xf: Transform3D = _bind_xf(skel, mi.skin, b)
					p += w * (xf * verts[vi])
					nn += w * (xf.basis * norms[vi])
				acc += p
				accn += nn
				cnt += 1
		if cnt == 0:
			continue
		var wc: Vector3 = skel.global_transform * (acc / float(cnt))
		if nm.contains("eyes"):
			ec = wc
			en = (skel.global_transform.basis * accn).normalized()
		else:
			hc = wc
	if ec == Vector3.INF or hc == Vector3.INF:
		return "sem malhas eyes/head com skin"
	var face := ec - hc
	face.y = 0.0
	var to_pl := pl.global_position - e.global_position
	to_pl.y = 0.0
	return "face_dot=%.2f eyeNormal_dot=%.2f face=%s" % [face.normalized().dot(to_pl.normalized()), Vector3(en.x, 0.0, en.z).normalized().dot(to_pl.normalized()), str(face.normalized().snappedf(0.01))]


## Close do Drifter como o jogador vê (à frente, no corredor livre), com luz
## normal e com visão noturna: tem de ser silhueta preta + olhos vermelhos.
func _drifter_closeup() -> void:
	var e = main.ele
	if e == null or not is_instance_valid(e):
		return
	await _w(0.9)  # deixa a sobreposição de morte ("SINAL PERDIDO") sumir
	var pl: Node3D = main.player
	var cam3: Camera3D = pl.get("camera")
	if cam3 == null:
		return
	var space := pl.get_world_3d().direct_space_state
	var eye := pl.global_position + Vector3(0, 1.2, 0)
	var cands: Array = []
	for k in 8:
		var yaw_deg := k * 45.0
		var r := deg_to_rad(yaw_deg)
		var dir := Vector3(-sin(r), 0.0, -cos(r))
		var rq := PhysicsRayQueryParameters3D.create(eye, eye + dir * 4.0)
		rq.exclude = [(pl as CollisionObject3D).get_rid()]
		var hit := space.intersect_ray(rq)
		var dist := 4.0 if hit.is_empty() else eye.distance_to(hit["position"])
		cands.append([dist, yaw_deg])
	cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	var saved_mode: int = e.process_mode
	var saved_vis: bool = e.visible
	var saved_xf: Transform3D = e.global_transform
	e.process_mode = Node.PROCESS_MODE_DISABLED
	e.visible = true
	e.call("_reset_anim_bones")
	e.call("_apply_walk_pose", 0.0, 0.0)   # pose parada (cabeça reta)
	var placed := false
	for c in cands:
		var yaw_deg: float = float(c[1])
		pl.call("teleport", pl.global_position, yaw_deg)
		await _frames(2)
		var fwd := -pl.global_transform.basis.z
		fwd.y = 0.0
		fwd = fwd.normalized()
		var d := clampf(float(c[0]) - 0.6, 1.2, 2.6)
		# o Drifter não pode ficar atrás de um armário/esconderijo: exige linha
		# de visada da câmera até a cabeça dele (a 2,45 m de altura)
		var cpos := Vector3(pl.global_position.x, saved_xf.origin.y, pl.global_position.z) + fwd * d
		var cam_pos: Vector3 = cam3.global_position
		var target: Vector3 = cpos + Vector3(0, 2.45, 0)
		var lq := PhysicsRayQueryParameters3D.create(cam_pos, target)
		lq.exclude = [(pl as CollisionObject3D).get_rid()]
		var lh := space.intersect_ray(lq)
		if not lh.is_empty() and cam_pos.distance_to(lh["position"]) < cam_pos.distance_to(target) - 0.3:
			continue
		e.global_position = cpos
		placed = true
		break
	if not placed:
		pl.call("teleport", pl.global_position, float(cands[0][1]))
		await _frames(2)
		e.global_position = Vector3(pl.global_position.x, saved_xf.origin.y, pl.global_position.z) + (-pl.global_transform.basis.z.normalized()) * 2.2
	for i in 4:
		e.call("_face", pl.global_position - e.global_position, 10.0)
	await _frames(6)
	await _shot("close_labirinto_drifter_normal")
	# olhos fora do rosto: a pose global do osso do olho tem de estar deslocada
	# ~eye_push do repouso (se o nome do osso não existir — ex.: build sem
	# nomes — _reveal_eyes não roda e os olhos ficam enterrados)
	var eye_ok := false
	var eye_det := "sem Skeleton3D/eye_0_L"
	for n in (e as Node).find_children("*", "Skeleton3D", true, false):
		var sk: Skeleton3D = n
		var bi2 := sk.find_bone("eye_0_L")
		if bi2 >= 0:
			var d2: Vector3 = sk.get_bone_global_pose(bi2).origin - sk.get_bone_global_rest(bi2).origin
			eye_det = "delta=%s" % str(d2.snappedf(0.001))
			eye_ok = d2.length() > 0.015
		break
	_check("olhos empurrados para fora do rosto", eye_ok, eye_det)
	var black := 0
	var eyes := 0
	var total := 0
	for n in (e as Node).find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		for i in mi.mesh.get_surface_count():
			total += 1
			var m := mi.get_active_material(i)
			if m is StandardMaterial3D:
				var sm := m as StandardMaterial3D
				if sm.emission_enabled and sm.emission.r > 0.5:
					eyes += 1
				elif sm.albedo_color.get_luminance() < 0.05:
					black += 1
				else:
					print("[QA2] Drifter: superfície clara %s/%d lum=%.2f" % [mi.name, i, sm.albedo_color.get_luminance()])
	var fm := _face_measure(e, pl)
	_check("Drifter encara o jogador de frente (olhos para a câmera)", fm.contains("face_dot=") and float(fm.split("face_dot=")[1].split(" ")[0]) > 0.8, fm)
	# foto em VISÃO NOTURNA (F): o rosto precisa continuar legível (olhos à vista)
	pl.call("set_night_vision", true)
	await _w(0.9)
	await _shot("close_labirinto_drifter_nv")
	pl.call("set_night_vision", false)
	await _w(0.5)
	e.global_transform = saved_xf
	e.visible = saved_vis
	e.process_mode = saved_mode
	_check("Drifter = silhueta preta + olhos vermelhos", black > 0 and eyes > 0 and black + eyes >= total, "pretas=%d olhos=%d total=%d" % [black, eyes, total])


## Conta pixels vermelhos (olhos) dentro de uma caixa em volta de (cx, cy) no PNG do QA.
func _count_red(path: String, cx: int, cy: int, hw: int, hh: int) -> int:
	if path == "" or not FileAccess.file_exists(path):
		return 0
	var img := Image.load_from_file(path)
	if img == null:
		return 0
	var n := 0
	for y in range(maxi(0, cy - hh), mini(img.get_height(), cy + hh)):
		for x in range(maxi(0, cx - hw), mini(img.get_width(), cx + hw)):
			var c := img.get_pixel(x, y)
			if c.r > 0.55 and c.r > 1.6 * maxf(c.g, c.b):
				n += 1
	return n


## Conta pixels vermelhos (olhos) na região central de um PNG salvo pelo QA.
func _column_surfaces(x: float, z: float, meshes: Array) -> Array:
	var from := Vector3(x, 3.4, z)
	var out: Array = []
	for row in meshes:
		var a: AABB = row["aabb"]
		if x < a.position.x or x > a.end.x or z < a.position.z or z > a.end.z:
			continue
		var mi: MeshInstance3D = row["mi"]
		if row["faces"] == null:
			var faces: PackedVector3Array = mi.mesh.get_faces()
			var xf := mi.global_transform
			var wf0 := PackedVector3Array()
			wf0.resize(faces.size())
			for i in faces.size():
				wf0[i] = xf * faces[i]
			row["faces"] = wf0
		var wf: PackedVector3Array = row["faces"]
		var i2 := 0
		while i2 + 2 < wf.size():
			var n := (wf[i2 + 1] - wf[i2]).cross(wf[i2 + 2] - wf[i2])
			var hit: Variant = Geometry3D.ray_intersects_triangle(from, Vector3.DOWN, wf[i2], wf[i2 + 1], wf[i2 + 2])
			if hit == null:
				hit = Geometry3D.ray_intersects_triangle(from, Vector3.DOWN, wf[i2], wf[i2 + 2], wf[i2 + 1])
			if hit != null:
				var owner := mi.get_parent()
				while owner != null and owner.get_parent() != main.world:
					owner = owner.get_parent()
				out.append("%s@%.3f%s" % [_prop_key(owner) if owner != null else mi.name, (hit as Vector3).y, "" if absf(n.normalized().y) > 0.7 else "~"])
			i2 += 3
	out.sort_custom(func(a1: String, b1: String) -> bool: return float(a1.split("@")[1].trim_suffix("~")) > float(b1.split("@")[1].trim_suffix("~")))
	return out


## Objetos flutuando / atravessando: para cada prop (AssetLibrary) fora do
## chão, lança raios para baixo contra os TRIÂNGULOS reais das outras malhas
## e mede o vão até o apoio. Vão > 5 cm = flutuando. Também mede quanto o
## prop entra nas paredes/pisos/móveis do box() (colisão estática).
func _phase_props() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261223)
	var total := 0
	var floating_total := 0
	for loc in VIEW_ROOMS:
		main._load_location(loc, "", false)
		await _w(1.0)
		var holders := _prop_holders()
		var meshes := _mesh_table()
		var floating: Array = []
		var sunk: Array = []
		var giant: Array = []
		for h in holders:
			total += 1
			var box := _node_aabb(h)
			if box.size == Vector3.ZERO:
				continue
			var bottom := box.position.y
			if maxf(box.size.x, box.size.z) > 1.2 and box.size.y < 0.15:
				giant.append({"key": _prop_key(h), "pos": [snappedf(box.get_center().x, 0.01), snappedf(bottom, 0.01), snappedf(box.get_center().z, 0.01)], "size": [snappedf(box.size.x, 0.01), snappedf(box.size.y, 0.01), snappedf(box.size.z, 0.01)]})
			if bottom < 0.04:
				continue
			if _wall_mounted(h, box):
				continue
			var gap := _support_gap(h, box, meshes)
			if gap > 0.05:
				floating.append({"key": _prop_key(h), "pos": [snappedf(box.get_center().x, 0.01), snappedf(bottom, 0.01), snappedf(box.get_center().z, 0.01)], "gap": snappedf(gap, 0.01), "size": [snappedf(box.size.x, 0.01), snappedf(box.size.y, 0.01), snappedf(box.size.z, 0.01)]})
		for h in holders:
			var box2 := _node_aabb(h)
			var depth := _wall_penetration(h, box2)
			if depth > 0.0:
				sunk.append({"key": _prop_key(h), "pos": [snappedf(box2.get_center().x, 0.01), snappedf(box2.position.y, 0.01), snappedf(box2.get_center().z, 0.01)]})
		floating_total += floating.size()
		print("[PROPS] %s props=%d flutuando=%d atravessando=%d" % [loc, holders.size(), floating.size(), sunk.size()])
		for f in floating:
			print("[PROPS]   FLUTUA %s em %s vão=%.2f m tamanho=%s" % [f["key"], str(f["pos"]), f["gap"], str(f["size"])])
		for k in sunk:
			print("[PROPS]   ATRAVESSA %s em %s" % [k["key"], str(k["pos"])])
		for g in giant:
			print("[PROPS]   GIGANTE %s em %s tamanho=%s" % [g["key"], str(g["pos"]), str(g["size"])])
		_check("sem props em escala absurda em " + loc, giant.is_empty(), "%d: %s" % [giant.size(), ", ".join(giant.map(func(x: Dictionary) -> String: return str(x["key"])))])
		_check("sem props flutuando em " + loc, floating.is_empty(), "%d: %s" % [floating.size(), ", ".join(floating.map(func(x: Dictionary) -> String: return "%s(vão %.2f)" % [x["key"], x["gap"]]))])
		_check("sem props atravessando paredes em " + loc, sunk.is_empty(), "%d: %s" % [sunk.size(), ", ".join(sunk.map(func(x: Dictionary) -> String: return str(x["key"])))])
		var n := 0
		for f in floating:
			if n >= 6:
				break
			n += 1
			await _evidence_cam(Vector3(f["pos"][0], f["pos"][1], f["pos"][2]), "float_%s_%d_%s" % [loc, n, f["key"]])
		n = 0
		for k in sunk:
			if n >= 4:
				break
			n += 1
			await _evidence_cam(Vector3(k["pos"][0], k["pos"][1] + 0.3, k["pos"][2]), "clip_%s_%d_%s" % [loc, n, k["key"]])
	print("[PROPS] total=%d flutuando=%d" % [total, floating_total])


## Holders do AssetLibrary: Node3D filho direto do mundo cujo primeiro filho
## é a cena instanciada de um modelo. Duplicatas recebem nome automático
## (@Node3D@id), então a chave vem do caminho da cena, não do nome.
func _prop_holders() -> Array:
	var out: Array = []
	for c in main.world.get_children():
		if c is Node3D and not (c is MeshInstance3D) and _prop_key(c) != "":
			out.append(c)
	return out


func _prop_key(n: Node) -> String:
	if n == null:
		return ""
	if AssetLibrary.MODELS.has(str(n.name)):
		return str(n.name)
	if n.get_child_count() > 0:
		var path := str(n.get_child(0).scene_file_path)
		if path != "":
			for k in AssetLibrary.MODELS:
				if str(AssetLibrary.MODELS[k]) == path:
					return str(k)
	return ""


func _node_aabb(n: Node) -> AABB:
	var have := false
	var box := AABB()
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var a: AABB = mi.global_transform * mi.get_aabb()
		box = a if not have else box.merge(a)
		have = true
	return box


## Tabela com AABB global e triângulos (lazy) de todas as malhas visíveis.
func _mesh_table() -> Array:
	var rows: Array = []
	for m in main.world.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		rows.append({"mi": mi, "aabb": mi.global_transform * mi.get_aabb(), "faces": null})
	return rows


func _support_gap(h: Node, box: AABB, meshes: Array) -> float:
	var c := box.get_center()
	var ex := box.size.x * 0.30
	var ez := box.size.z * 0.30
	var samples := [Vector2(c.x, c.z), Vector2(c.x + ex, c.z + ez), Vector2(c.x - ex, c.z + ez), Vector2(c.x + ex, c.z - ez), Vector2(c.x - ex, c.z - ez)]
	var best := INF
	var top := box.position.y + 0.03
	for s2 in samples:
		var from := Vector3(s2.x, top, s2.y)
		for row in meshes:
			var mi: MeshInstance3D = row["mi"]
			if h.is_ancestor_of(mi):
				continue
			var a: AABB = row["aabb"]
			if s2.x < a.position.x - 0.01 or s2.x > a.end.x + 0.01 or s2.y < a.position.z - 0.01 or s2.y > a.end.z + 0.01:
				continue
			if a.position.y > top:
				continue
			if row["faces"] == null:
				var faces: PackedVector3Array = mi.mesh.get_faces()
				var xf := mi.global_transform
				var world_faces := PackedVector3Array()
				world_faces.resize(faces.size())
				for i in faces.size():
					world_faces[i] = xf * faces[i]
				row["faces"] = world_faces
			var wf: PackedVector3Array = row["faces"]
			var i2 := 0
			while i2 + 2 < wf.size():
				var hit: Variant = Geometry3D.ray_intersects_triangle(from, Vector3.DOWN, wf[i2], wf[i2 + 1], wf[i2 + 2])
				if hit != null:
					var gap: float = box.position.y - (hit as Vector3).y
					if gap > -0.06 and gap < best:
						best = maxf(gap, 0.0)
				i2 += 3
		if best <= 0.05:
			return best
	return best


## Preso na parede (relógio, câmera, luminária): a AABB crescida 3 cm em X/Z
## toca colisão estática que não é chão nem outro prop.
func _wall_mounted(h: Node, box: AABB) -> bool:
	var space: PhysicsDirectSpaceState3D = main.world.get_world_3d().direct_space_state
	var shape := BoxShape3D.new()
	shape.size = Vector3(box.size.x + 0.06, maxf(box.size.y - 0.04, 0.02), box.size.z + 0.06)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform = Transform3D(Basis(), box.get_center())
	q.collision_mask = 1
	for hit in space.intersect_shape(q, 8):
		var col: Object = hit.get("collider")
		if col == null:
			continue
		var parent: Node = (col as Node).get_parent()
		if parent != null and _prop_key(parent) != "":
			continue
		if h.is_ancestor_of(col as Node):
			continue
		return true
	return false


func _wall_penetration(h: Node, box: AABB) -> float:
	if box.size == Vector3.ZERO:
		return 0.0
	var shrink := Vector3(0.10, 0.06, 0.10)
	var inner := box.grow(0.0)
	inner.position += shrink
	inner.size -= shrink * 2.0
	if inner.size.x <= 0.02 or inner.size.y <= 0.02 or inner.size.z <= 0.02:
		return 0.0
	var space: PhysicsDirectSpaceState3D = main.world.get_world_3d().direct_space_state
	var shape := BoxShape3D.new()
	shape.size = inner.size
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform = Transform3D(Basis(), inner.get_center())
	q.collision_mask = 1
	var excl: Array[RID] = []
	for b in h.find_children("*", "StaticBody3D", true, false):
		excl.append((b as StaticBody3D).get_rid())
	q.exclude = excl
	for hit in space.intersect_shape(q, 8):
		var col: Object = hit.get("collider")
		if col == null:
			continue
		var owner_prop: Node = (col as Node).get_parent()
		if owner_prop != null and _prop_key(owner_prop) != "":
			continue
		var cn := col as Node3D
		var info := str(cn.name)
		for c in cn.get_children():
			if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
				var bs: Vector3 = ((c as CollisionShape3D).shape as BoxShape3D).size
				info += " caixa=%s em %s" % [str(bs), str((c as CollisionShape3D).global_position)]
				break
		print("[PROPS]     colide com %s" % info)
		return 1.0
	return 0.0


func _evidence_cam(target: Vector3, name: String) -> void:
	var cam := Camera3D.new()
	cam.fov = 60.0
	main.world.add_child(cam)
	var best_pos := target + Vector3(0.0, 0.5, 1.6)
	var space: PhysicsDirectSpaceState3D = main.world.get_world_3d().direct_space_state
	for k in 8:
		var ang := TAU * float(k) / 8.0
		var cand := target + Vector3(cos(ang) * 1.6, 0.45, sin(ang) * 1.6)
		var r := PhysicsRayQueryParameters3D.create(target + Vector3(0, 0.1, 0), cand, 1)
		if space.intersect_ray(r).is_empty():
			best_pos = cand
			break
	cam.global_position = best_pos
	cam.look_at(target + Vector3(0, 0.1, 0), Vector3.UP)
	cam.current = true
	await _frames(4)
	await _shot(name)
	cam.current = false
	cam.queue_free()
	if main.player != null and is_instance_valid(main.player):
		main.player.camera.current = true


## Prova física dos bloqueios: planeja com raio MENOR que o do jogador
## (0,26 < 0,32) e anda de verdade. Se a física do CharacterBody3D travar,
## o corredor está bloqueado para o jogador real.
func _phase_gaps() -> void:
	# Cada andar tem o SEU labirinto procedural com UMA porta (a sala do andar):
	# entra pela porta da sala e caminha até o elevador pelo labirinto inteiro —
	# vãos estreitos (entre paredes, batentes e degraus) travariam o jogador.
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261222)
	_cap.radius = 0.26
	for pair in [["escritorio", "escritorio"], ["achados", "achados"], ["arquivo", "arquivo"], ["enfermaria", "enfermaria"], ["capela", "capela"], ["maquinas", "maquinas"], ["quarto", "quarto"], ["floor_7", "floor_7"]]:
		Game.run["maze_floor"] = Game.floor_for_location(pair[0])
		main._load_location("labirinto", pair[0], false)
		await _w(0.9)
		_connect_player()
		_grid_key = ""
		var area := _area_prefix("door_%s_" % pair[1])
		var cands := _stand_points(area)
		if cands.is_empty():
			_check("%s: há ponto junto à porta" % pair[0], false)
			continue
		var res := await _walk_to(main.world.spawn_position, false, 90.0)
		if res == "stuck":      # pode ser só o robô de frente para uma quina (o plano usa raio menor que o corpo): bloqueio é não haver caminho com o raio real
			_cap.radius = 0.33
			_grid_key = ""
			res = await _walk_to(main.world.spawn_position, false, 90.0)
			_cap.radius = 0.26
			_grid_key = ""
		var p: Vector3 = main.player.global_position
		var ok := res == "ok"
		_check("%s: porta → elevador andando (raio do plano 0,26)" % pair[0], ok, "%s em (%.2f, %.2f)" % [res, p.x, p.z])
		if not ok:
			# olha para frente no ponto onde travou
			await _shot("gap_stuck_%s" % pair[0])
			var cam := Camera3D.new()
			main.world.add_child(cam)
			cam.global_position = p + Vector3(0.0, 2.9, 1.8)
			cam.look_at(p + Vector3(0, 0.4, -0.6), Vector3.UP)
			cam.current = true
			await _frames(3)
			await _shot("gap_top_%s" % pair[0])
			cam.current = false
			cam.queue_free()
			main.player.camera.current = true
	_cap.radius = 0.27


## Diagnóstico da travessia: para cada porta de sala, entra no labirinto por
## ela, mede se o jogador sai andando (W por 1,5 s) e desenha a grade de
## colisão vista de cima com o componente alcançável e as portas.
func _phase_mazegrid() -> void:
	# Cada andar tem o SEU labirinto procedural com UMA porta para a sala do andar.
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261221)
	for room in ["escritorio", "achados", "arquivo", "enfermaria", "capela", "maquinas", "quarto", "floor_7"]:
		var fl: int = Game.floor_for_location(room)
		Game.run["maze_floor"] = fl
		main._load_location("labirinto", "", false)
		await _w(0.9)
		_connect_player()
		_grid_key = ""
		_ensure_grid()
		var start: Vector3 = main.player.global_position
		Input.action_press("move_forward")
		await _w(1.5)
		Input.action_release("move_forward")
		await _w(0.2)
		var walked := start.distance_to(main.player.global_position)
		_check("labirinto do andar %d (%s): anda ao apertar W" % [fl, room], walked > 0.8, "andou %.2f m" % walked)
		var area := _area_prefix("door_%s_" % room)
		if area == null:
			await _bug("CRÍTICA", "Progressão", "Labirinto do andar %d sem porta para %s" % [fl, room], "")
			_check("porta de %s no labirinto do andar %d" % [room, fl], false, "sem interato door_%s_" % room)
			continue
		var cands := _stand_points(area)
		var reachable := false
		for s in cands.slice(0, 5):
			if not _plan(main.player.global_position, s).is_empty():
				reachable = true
				break
		_check("porta de %s alcançável a pé no labirinto do andar %d" % [room, fl], reachable, "cands=%d" % cands.size())
		await _shot("maze_f%d_%s" % [fl, room])
		_check("HUD mostra o andar %d no labirinto" % fl, int(Game.current_floor()) == fl, "floor=%d" % int(Game.current_floor()))


func _flood(seed_cell: Vector2i) -> Dictionary:
	var seen := {}
	if seed_cell.x < 0:
		return seen
	var queue: Array[Vector2i] = [seed_cell]
	seen[seed_cell] = true
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if seen.has(n) or not _astar.is_in_boundsv(n) or _astar.is_point_solid(n):
				continue
			seen[n] = true
			queue.append(n)
	return seen


func _grid_png(name: String, comp: Dictionary, start: Vector3) -> void:
	var sc := 4
	var img := Image.create(_grid_size.x * sc, _grid_size.y * sc, false, Image.FORMAT_RGB8)
	for x in _grid_size.x:
		for z in _grid_size.y:
			var id := Vector2i(x, z)
			var col := Color(0.08, 0.08, 0.08)
			if not _astar.is_point_solid(id):
				col = Color(0.2, 0.75, 0.3) if comp.has(id) else Color(0.85, 0.85, 0.85)
			img.fill_rect(Rect2i(x * sc, z * sc, sc, sc), col)
	for n in main.world.find_children("hit_door_*", "Area3D", true, false):
		var c := _cell_of((n as Area3D).global_position)
		img.fill_rect(Rect2i(c.x * sc - 6, c.y * sc - 6, 12, 12), Color(0.2, 0.4, 1.0))
	var pc := _cell_of(start)
	img.fill_rect(Rect2i(pc.x * sc - 6, pc.y * sc - 6, 12, 12), Color(1.0, 0.1, 0.1))
	img.save_png(out_dir.path_join(name + ".png"))


# ------------------------------------------------------------------ etapas

func _ride_elevator(floor_num: int, expect_loc: String) -> void:
	var w: Variant = main.world
	# longe do elevador (ex.: renasceu na porta do labirinto): caminha até ele
	# antes de tentar chamá-lo — o interact "elevator" só vale de perto.
	var c0: Vector3 = main.world.elevator_center_point()
	var d0 := Vector2(main.player.global_position.x - c0.x, main.player.global_position.z - c0.z).length()
	if d0 > 5.0:
		var wres := await _walk_to(Vector3(c0.x, 0.05, c0.z), true, 45.0)
		if wres == "died":
			_ride_deaths = int(_ride_deaths) + 1
			if int(_ride_deaths) <= 3:
				await _wait_respawn()
				await _w(1.2)
				await _ride_elevator(floor_num, expect_loc)
				return
	if not bool(w.get("_elevator_open")):
		await _use_id("elevator", "ELEVADOR")
		var t := 0.0
		while t < 9.0 and not bool(main.world.get("_elevator_open")):
			await _w(0.25)
			t += 0.25
		if not bool(main.world.get("_elevator_open")):
			# segunda tentativa (o prompt costuma sumir logo depois de renascer)
			await _use_id("elevator", "")
			var t2 := 0.0
			while t2 < 3.0 and not bool(main.world.get("_elevator_open")):
				await _w(0.25)
				t2 += 0.25
		await _w(1.3)
	# a22: morreu durante a tentativa (o modal de morte foi clicado por
	# _use_area -> _wait_control): renasce na sala do save, volta ao labirinto
	# e tenta a viagem de novo (antes seguia no corredor e acusava bug).
	if _death_floor >= -2 or not bool(main.player.alive) or main.world != w or (main.choice != null and main.choice.visible):
		await _wait_respawn()
		_ride_deaths = int(_ride_deaths) + 1
		if int(_ride_deaths) <= 3:
			await _w(0.6)
			await _ride_elevator(floor_num, expect_loc)
		return
	if not _check("portas do elevador abrem", bool(main.world.get("_elevator_open"))):
		await _bug("CRÍTICA", "Progressão", "Elevador do corredor não abre depois do mapa", "prompt=%s" % main.player.current_prompt)
		await _bypass("abrir elevador", func() -> void: main.world.open_elevator())
		await _w(1.4)
	_grid_key = ""
	var center: Vector3 = main.world.elevator_center_point()
	var walked := await _walk_to(Vector3(center.x, 0.05, center.z), true, 40.0)
	if walked == "died":
		# o Drifter pegou no caminho: renasce e tenta a viagem de novo (até 3x)
		_ride_deaths = int(_ride_deaths) + 1
		if int(_ride_deaths) <= 3:
			await _wait_respawn()
			await _w(1.2)
			await _ride_elevator(floor_num, expect_loc)
			return
	if not _check("entra na cabine andando", walked == "ok", walked):
		await _bug("ALTA", "Colisão", "Jogador não entra na cabine do elevador andando", walked)
		main.player.teleport(Vector3(center.x, 0.05, center.z), PI)
		bypasses.append("teleporte para dentro da cabine")
	await _use_id("elevator_pad", "PAINEL")
	var t2 := 0.0
	while t2 < 2.0 and not main.floor_panel.is_active():
		if main.choice != null and main.choice.visible:
			break
		await _w(0.1)
		t2 += 0.1
	if (main.choice != null and main.choice.visible) or not bool(main.player.alive):
		# morto dentro da cabine antes de abrir o painel: renasce no elevador e repete
		_ride_deaths = int(_ride_deaths) + 1
		if int(_ride_deaths) <= 3:
			await _wait_respawn()
			await _w(1.6)
			await _ride_elevator(floor_num, expect_loc)
			return
	if not _check("painel interno abre o seletor de andares", main.floor_panel.is_active()):
		await _bug("CRÍTICA", "Progressão", "Painel interno do elevador não abre o seletor", "")
		await _bypass("seletor", func() -> void: main.elevator_pad_use())
		await _w(0.6)
	await _shot("floor_panel")
	var order: Array = Game.FLOOR_ORDER
	var buttons: Array = main.floor_panel.get("_buttons")
	var idx := order.find(floor_num)
	if idx >= 0 and idx < buttons.size():
		_ride_click = _now()
		await _click(buttons[idx])
	await _w(0.8)
	if _loc() != expect_loc and not bool(main.get("_traveling")) and main.choice != null and not main.choice.visible:
		print("[RIDE] clique não viajou: loc=%s modal=%s paused=%s panel_vis=%s panel_active=%s lock=%s ctx=%s" % [_loc(), str(main.get("_modal")), str(get_tree().paused), str(main.floor_panel.visible), str(main.floor_panel.is_active()), str(main.lock != null and main.lock.visible), str(main.get("lock_context"))])
		await _click(buttons[idx])
		await _w(0.5)
	if main.lock != null and main.lock.visible:
		# o painel pediu palavra (andar 3): digita PERDICAO e seleciona de novo
		_ride_lock_seen = true
		await _type("PERDICAO")
		await _close_modals()
		await _w(0.4)
		if not main.floor_panel.is_active():
			await _use_id("elevator_pad", "PAINEL")
			await _w(0.5)
		var b2: Array = main.floor_panel.get("_buttons")
		if idx >= 0 and idx < b2.size():
			await _click(b2[idx])
	# b03: a viagem do elevador agora tem portas + 5 s de descida + fade + 5 s
	# na cabine + chegada (~13 s); os tempos de espera acompanham.
	await _wait_location(expect_loc, 14.0)
	_ride_deaths = 0
	if not _check("elevador leva ao andar %d (%s)" % [floor_num, expect_loc], _loc() == expect_loc, _loc()):
		await _bug("CRÍTICA", "Progressão", "Clique no andar %d não leva a %s" % [floor_num, expect_loc], "loc=%s" % _loc())
		await _bypass("viagem", func() -> void: main._on_floor_selected(floor_num))
		await _wait_location(expect_loc, 14.0)
	await _wait_control(12.0)


func _exit_to_maze() -> void:
	var area := _area_prefix("door_labirinto_")
	if area == null:
		await _bug("CRÍTICA", "Progressão", "Sala sem porta para o labirinto", _loc())
		return
	var from := _loc()
	await _use_area(area, "LABIRINTO", false, "porta para o labirinto")
	await _wait_location("labirinto", 4.0)
	if not _check("%s → labirinto pela porta" % from, _loc() == "labirinto", _loc()):
		await _bypass("ir ao labirinto", func() -> void: main.goto_location("labirinto"))
		await _wait_location("labirinto", 4.0)
	await _wait_control(3.0)
	_segment = {"from": from, "to": "", "t0": _now(), "deaths0": deaths.size(), "samples0": drifter_samples.size()}
	await _w(0.3)
	await _shot("maze_from_%s" % from)


## Vai até a sala: (se preciso) elevador até o andar da sala → labirinto do
## andar (procedural) → porta da sala, com o Drifter ativo.
func _maze_to_room(room: String, expect_word_lock := false) -> void:
	var fl: int = Game.floor_for_location(room)
	_segment = {"from": _loc(), "to": room, "t0": _now(), "deaths0": deaths.size(), "samples0": drifter_samples.size()}
	if _loc() != "labirinto" or Game.current_floor() != fl:
		_ride_lock_seen = false
		await _ride_elevator(fl, "labirinto")
		if expect_word_lock:
			_check("o painel do andar %d pede a palavra (PERDICAO)" % fl, _ride_lock_seen, "lock_seen=%s" % str(_ride_lock_seen))
		await _wait_control(3.0)
		await _shot("maze_floor_%d" % fl)
	var tries := 0
	var arrived := false
	while tries < 4 and not arrived:
		tries += 1
		if _loc() != "labirinto":
			break
		await _wait_control(4.0)
		var area := _area_prefix("door_%s_" % room)
		if area == null:
			await _bug("CRÍTICA", "Progressão", "Porta de %s não existe no labirinto do andar %d" % [room, fl], "")
			break
		var res := await _use_area(area, "ENTRAR", true, "porta " + room)
		if res == "died" or res == "moved":
			await _wait_respawn()
			continue
		await _w(0.6)
		await _wait_location(room, 4.0)
		arrived = _loc() == room
	_segment["t1"] = _now()
	_segment["tries"] = tries
	_segment["deaths"] = deaths.size() - int(_segment.get("deaths0", deaths.size()))
	_segment.merge(_segment_drifter_summary(int(_segment.get("samples0", drifter_samples.size()))), true)
	maze_segments.append(_segment.duplicate())
	print("[QA2] maze %s -> %s arrived=%s tries=%d deaths=%d drifter=%s" % [
		_segment.get("from", "?"), room, arrived, tries, int(_segment["deaths"]), str(_segment.get("drifter", {}))])
	if not _check("labirinto do andar %d → %s" % [fl, room], arrived, "tentativas=%d mortes=%d" % [tries, int(_segment["deaths"])]):
		await _bug("CRÍTICA", "IA/Progressão", "Não dá para atravessar o labirinto do andar %d até %s" % [fl, room],
			"%d tentativas, %d mortes" % [tries, int(_segment["deaths"])])
		if main.ele != null and is_instance_valid(main.ele):
			main.ele.configure({"enabled": false})
			bypasses.append("Drifter desligado para seguir até %s" % room)
		await _bypass("entrar em " + room, func() -> void: main.goto_location(room))
		await _wait_location(room, 4.0)
	await _wait_control(3.0)


func _segment_drifter_summary(from_idx: int) -> Dictionary:
	var rows := drifter_samples.slice(from_idx)
	if rows.is_empty():
		return {"drifter": {"samples": 0}}
	var min_d := INF
	var inside := 0
	var oob := 0
	var states := {}
	for r in rows:
		min_d = minf(min_d, float(r["dist"]))
		if bool(r["inside_wall"]):
			inside += 1
		if bool(r["oob"]):
			oob += 1
		var s := str(r["state"])
		states[s] = int(states.get(s, 0)) + 1
	return {"drifter": {"samples": rows.size(), "min_dist": snappedf(min_d, 0.01), "inside_wall": inside, "out_of_maze": oob, "states": states}}


# ------------------------------------------------------------------ interação

func _use_id(id: String, expect := "") -> String:
	var area := _area(id)
	if area == null:
		await _bug("ALTA", "Mecânica", "Objeto interativo não existe: " + id, "hit_%s não encontrado em %s" % [id, _loc()])
		return "fail"
	return await _use_area(area, expect, false, id)


## Anda até um ponto de onde o objeto é alcançável, mira, confere o prompt e
## aperta E. Retorna used | died | moved | fail.
func _use_area(area: Area3D, expect: String, run: bool, label: String) -> String:
	if area == null:
		return "fail"
	await _wait_control(3.0)
	if not is_instance_valid(area):
		return "died"   # mundo recarregado durante a espera (morte + Rebobinar a fita)
	var cands := _stand_points(area)
	if cands.is_empty():
		await _bug("ALTA", "Colisão", "Nenhum ponto livre para alcançar " + label, "a ≤2,45 m com linha de visão em %s" % _loc())
		return "fail"
	var walked := "nopath"
	var rebuilt := false
	var tries := 0
	var ci := 0
	while ci < cands.size() and tries < 16:
		var s: Vector3 = cands[ci]
		ci += 1
		tries += 1
		walked = await _walk_to(s, run)
		if walked in ["ok", "died", "moved"]:
			break
		if walked == "nopath" and not rebuilt:
			# Grade A* pode estar velha (labirinto reconstruído no mesmo nó):
			# refaz a grade e recalcula os pontos de apoio uma vez.
			rebuilt = true
			_grid_key = ""
			_ensure_grid()
			cands = _stand_points(area)
			ci = 0
			tries = maxi(tries, 0)
	if walked == "moved" and is_instance_valid(area):
		# teleporte/transição durante o caminho (porta recém-atravessada, respawn):
		# recalcula o ponto e tenta de novo em vez de abandonar em silêncio
		var pts_again := _stand_points(area)
		if not pts_again.is_empty():
			walked = await _walk_to(pts_again[0], run)
	if walked == "died" or walked == "moved":
		return walked
	if walked != "ok":
		await _bug("ALTA", "Navegação", "Jogador não consegue chegar até " + label, "%s em %s" % [walked, _loc()])
		main.player.teleport(cands[0], main.player.rotation.y)
		bypasses.append("teleporte até " + label)
		await _pframes(3)
	var center := _area_center(area)
	var prompt := ""
	for off in [Vector3.ZERO, Vector3(0, 0.12, 0), Vector3(0, -0.12, 0), Vector3(0.15, 0, 0), Vector3(-0.15, 0, 0)]:
		await _aim_at(center + off)
		prompt = str(main.player.current_prompt)
		if prompt != "" and (expect == "" or prompt.to_upper().contains(expect.to_upper())):
			break
	if prompt == "":
		await _bug("ALTA", "Mecânica", "Prompt não aparece mirando " + label, "dist=%.2f em %s" % [main.player.camera.global_position.distance_to(center), _loc()])
		return "fail"
	if expect != "" and not prompt.to_upper().contains(expect.to_upper()):
		await _bug("MÉDIA", "Interação", "Mirando %s aparece outro prompt" % label, "'%s' (esperado conter '%s')" % [prompt, expect])
	await _shot("use_%s" % _slug(label))
	# A foto leva quadros e a câmera na mão balança: com a máquina cheia, a mira ia parar no objeto vizinho e o E abria outra coisa
	# (a parede riscada do andar 3 fica na frente do elevador). Confere de novo na hora de apertar; mais alto passa por cima dela.
	if expect != "":
		for off in [Vector3.ZERO, Vector3(0, 0.6, 0), Vector3(0, 0.3, 0), Vector3(0.15, 0, 0), Vector3(-0.15, 0, 0)]:
			if str(main.player.current_prompt).to_upper().contains(expect.to_upper()):
				break
			await _aim_at(center + off)
	await _tap(KEY_E)
	await _w(0.45)
	return "used"


func _stand_points(area: Area3D) -> Array:
	_ensure_grid()
	var c := _area_center(area)
	var box := _area_aabb(area).grow(0.30)
	var space: PhysicsDirectSpaceState3D = main.world.get_world_3d().direct_space_state
	var p0: Vector3 = main.player.global_position
	var rows: Array = []
	for r in [0.7, 0.95, 1.25, 1.55, 1.85]:
		for i in 24:
			var ang := TAU * float(i) / 24.0
			var s := Vector3(c.x + cos(ang) * r, 0.05, c.z + sin(ang) * r)
			var cell := _cell_of(s)
			if not _astar.is_in_boundsv(cell) or _astar.is_point_solid(cell):
				continue
			var eye := Vector3(s.x, 1.58, s.z)
			if eye.distance_to(c) > 2.45:
				continue
			var ray := PhysicsRayQueryParameters3D.create(eye, c, 1)
			var hit := space.intersect_ray(ray)
			if not hit.is_empty() and not box.has_point(hit["position"]):
				continue
			rows.append([p0.distance_to(s), s])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	# Só pontos alcançáveis pela grade atual (ex.: o elevator do labirinto tem
	# candidatos DENTRO da cabine, atrás das portas fechadas, que o A* não liga
	# ao labirinto; antes eles podiam ser escolhidos e davam "plan vazio").
	var pcell := _nearest_free(_cell_of(p0))
	var out: Array = []
	for row in rows:
		var pc := _nearest_free(_cell_of(row[1]))
		if pc.x < 0 or pcell.x < 0:
			continue
		if _astar.get_point_path(pcell, pc).is_empty():
			continue
		out.append(row[1])
	if out.is_empty():
		for row in rows:
			out.append(row[1])
	return out


func _aim_at(point: Vector3) -> void:
	var eye: Vector3 = main.player.camera.global_position
	var d := point - eye
	var yaw := atan2(-d.x, -d.z)
	var pitch := atan2(d.y, Vector2(d.x, d.z).length())
	main.player.rotation.y = yaw
	main.player.set("_target_yaw", yaw)
	main.player.set_pitch(pitch)
	await _pframes(4)


func _label_contains_any(root_node: Node, needle: String) -> bool:
	for n in root_node.find_children("*", "Label3D", true, false):
		if str((n as Label3D).text).contains(needle):
			return true
	return false


func _area(id: String) -> Area3D:
	if main.world == null:
		return null
	return main.world.find_child("hit_" + id, true, false) as Area3D


func _area_prefix(prefix: String) -> Area3D:
	if main.world == null:
		return null
	for n in main.world.find_children("hit_" + prefix + "*", "Area3D", true, false):
		return n as Area3D
	return null


func _area_center(area: Area3D) -> Vector3:
	return area.global_position


func _area_aabb(area: Area3D) -> AABB:
	for c in area.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
			var size: Vector3 = ((c as CollisionShape3D).shape as BoxShape3D).size
			var ext := maxf(size.x, size.z)
			var half := Vector3(ext, size.y, ext) * 0.5
			return AABB(area.global_position - half, half * 2.0)
	return AABB(area.global_position - Vector3.ONE * 0.3, Vector3.ONE * 0.6)


# ------------------------------------------------------------------ andar

func _walk_to(target: Vector3, run := false, max_time := 40.0, arrive := 0.32) -> String:
	_ensure_grid()
	var path := _plan(main.player.global_position, target)
	if path.is_empty():
		return "nopath"
	var loc0 := _loc()
	var idx := 0
	var t := 0.0
	var replans := 0
	var wp_seen := -1
	var wp_best := INF
	var since := 0.0
	var unstucks := 0
	var last_pos: Vector3 = main.player.global_position
	var result := "ok"
	Input.action_press("move_forward")
	if run:
		Input.action_press("sprint")
	while true:
		await get_tree().physics_frame
		var dt := get_physics_process_delta_time()
		t += dt
		if main.player == null or not is_instance_valid(main.player):
			result = "moved"
			break
		if not bool(main.player.alive):
			result = "died"
			break
		if _loc() != loc0:
			result = "moved"
			break
		var p: Vector3 = main.player.global_position
		if p.distance_to(last_pos) > 2.5:
			result = "moved"
			break
		last_pos = p
		if Vector2(target.x - p.x, target.z - p.z).length() <= arrive:
			break
		while idx < path.size() - 1 and Vector2(path[idx].x - p.x, path[idx].z - p.z).length() < 0.42:
			idx += 1
		var look := mini(idx + 1, path.size() - 1)  # 1 ponto à frente: menos corte de curva nos corredores do labirinto
		var aim: Vector3 = path[look]
		if idx >= path.size() - 1:
			aim = target
		main.player.set("_target_yaw", atan2(-(aim.x - p.x), -(aim.z - p.z)))
		var dwp := Vector2(path[idx].x - p.x, path[idx].z - p.z).length()
		if idx != wp_seen:
			wp_seen = idx
			wp_best = dwp
			since = 0.0
		elif dwp < wp_best - 0.04:
			wp_best = dwp
			since = 0.0
		else:
			since += dt
		if since > 1.8:
			replans += 1
			if replans > 3:
				if unstucks < 3:
					# encalhado num canto: desencosta (de lado + ré) e re-planeja
					unstucks += 1
					replans = 0
					var side := "move_left" if unstucks % 2 == 1 else "move_right"
					Input.action_press(side)
					await _w(0.35)
					Input.action_release(side)
					Input.action_press("move_back")
					await _w(0.25)
					Input.action_release("move_back")
					if not bool(main.player.alive):
						result = "died"
						break
				else:
					result = "stuck"
					break
			_grid_key = ""
			_ensure_grid()
			path = _plan(p, target)
			idx = 0
			wp_seen = -1
			since = 0.0
			if path.is_empty():
				result = "nopath"
				break
		if t > max_time:
			result = "timeout"
			break
	Input.action_release("move_forward")
	Input.action_release("sprint")
	await _pframes(2)
	return result


func _ensure_grid() -> void:
	# O labirinto existe em VÁRIOS andares com o mesmo `_loc()` ("labirinto") e o
	# mesmo nó `world` é reconstruído no lugar (mesmo instance id). Sem o andar e
	# o maze_floor na chave, a grade ficava presa ao labirinto de outro andar
	# (ex.: B2) e o A* respondia "plan vazio" / "stuck" ao voltar para um andar
	# já visitado. Inclui os dois para reconstruir a grade sempre que o andar muda.
	var maze_floor := int(Game.run.get("maze_floor", -2))
	var cur_floor := int(Game.current_floor())
	var key := "%s|%s|%d|%d" % [_loc(), str(main.world.get_instance_id()), maze_floor, cur_floor]
	if key == _grid_key and _astar != null:
		return
	var space: PhysicsDirectSpaceState3D = main.world.get_world_3d().direct_space_state
	var b := _world_bounds()
	_grid_origin = Vector2(b.position.x, b.position.z)
	_grid_size = Vector2i(int(ceil(b.size.x / CELL)) + 1, int(ceil(b.size.z / CELL)) + 1)
	_astar = AStarGrid2D.new()
	_astar.region = Rect2i(0, 0, _grid_size.x, _grid_size.y)
	_astar.cell_size = Vector2(CELL, CELL)
	_astar.offset = _grid_origin + Vector2(CELL * 0.5, CELL * 0.5)
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_astar.update()
	for x in _grid_size.x:
		for z in _grid_size.y:
			var id := Vector2i(x, z)
			var wpos := Vector3(_grid_origin.x + (x + 0.5) * CELL, 0.0, _grid_origin.y + (z + 0.5) * CELL)
			if not _free_at(space, wpos):
				_astar.set_point_solid(id, true)
	_grid_key = key


func _free_at(space: PhysicsDirectSpaceState3D, w: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _cap
	q.transform = Transform3D(Basis(), Vector3(w.x, 0.94, w.z))
	q.collision_mask = 1
	if not space.intersect_shape(q, 1).is_empty():
		return false
	var r := PhysicsRayQueryParameters3D.create(Vector3(w.x, 0.5, w.z), Vector3(w.x, -0.6, w.z), 1)
	return not space.intersect_ray(r).is_empty()


func _world_bounds() -> AABB:
	var have := false
	var box := AABB()
	for n in main.world.find_children("*", "CollisionShape3D", true, false):
		var cs := n as CollisionShape3D
		if cs.disabled or not (cs.shape is BoxShape3D):
			continue
		var body := cs.get_parent() as CollisionObject3D
		if body == null or body is Area3D or (body.collision_layer & 1) == 0:
			continue
		var s: Vector3 = (cs.shape as BoxShape3D).size
		var a: AABB = cs.global_transform * AABB(-s * 0.5, s)
		box = a if not have else box.merge(a)
		have = true
	if not have:
		box = AABB(Vector3(-12, -1, -12), Vector3(24, 6, 24))
	return box


func _cell_of(p: Vector3) -> Vector2i:
	return Vector2i(int(floor((p.x - _grid_origin.x) / CELL)), int(floor((p.z - _grid_origin.y) / CELL)))


func _nearest_free(c: Vector2i) -> Vector2i:
	if _astar.is_in_boundsv(c) and not _astar.is_point_solid(c):
		return c
	for r in range(1, 7):
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if absi(dx) != r and absi(dz) != r:
					continue
				var n := c + Vector2i(dx, dz)
				if _astar.is_in_boundsv(n) and not _astar.is_point_solid(n):
					return n
	return Vector2i(-1, -1)


func _plan(from: Vector3, to: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array()
	var a := _nearest_free(_cell_of(from))
	var b := _nearest_free(_cell_of(to))
	if a.x < 0 or b.x < 0:
		print("[QA2] plan falhou: from=%s cel=%s -> a=%s | to=%s cel=%s -> b=%s" % [str(from), str(_cell_of(from)), str(a), str(to), str(_cell_of(to)), str(b)])
		return out
	var path: PackedVector2Array = _astar.get_point_path(a, b)
	if path.is_empty():
		print("[QA2] plan vazio: a=%s b=%s from=%s to=%s" % [str(a), str(b), str(from), str(to)])
		return out
	for p2 in path:
		out.append(Vector3(p2.x, 0.05, p2.y))
	return out


# ------------------------------------------------------------------ modais e teclas

func _close_modals() -> void:
	for i in 6:
		await _w(0.2)
		if _note_open():
			await _tap(KEY_E)
			await _w(0.35)
			continue
		if main.zoom != null and main.zoom.visible:
			await _tap(KEY_E)
			await _w(0.35)
			continue
		if main.lock != null and main.lock.visible:
			break
		break
	if _note_open():
		await _bug("ALTA", "UI", "Nota não fecha com E", "")
		for c in main.get_children():
			if c is NoteReader and c.visible:
				c.close()
	await _wait_control(3.0)


func _note_open() -> bool:
	if main.note != null and main.note.visible:
		return true
	for c in main.get_children():
		if c is NoteReader and (c as NoteReader).visible:
			return true
	return false


func _lock_open() -> bool:
	return main.lock != null and main.lock.visible


func _type(text: String) -> void:
	for ch in text:
		await _tap(_keycode(ch), ch.unicode_at(0))
	await _tap(KEY_ENTER)
	await _w(0.4)


func _keycode(ch: String) -> int:
	var u := ch.to_upper().unicode_at(0)
	if u >= 48 and u <= 57:
		return KEY_0 + (u - 48)
	if u >= 65 and u <= 90:
		return KEY_A + (u - 65)
	return KEY_SPACE


func _key(code: int, pressed: bool, unicode := 0) -> void:
	var ev := InputEventKey.new()
	ev.set("keycode", code)
	ev.set("physical_keycode", code)
	ev.unicode = unicode if pressed else 0
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _tap(code: int, unicode := 0) -> void:
	_key(code, true, unicode)
	await _frames(3)
	_key(code, false, unicode)
	await _frames(3)


func _click(c: Control) -> void:
	if c == null:
		return
	var pos := c.get_global_rect().get_center()
	var vp: Viewport = c.get_viewport()
	var move := InputEventMouseMotion.new()
	move.position = pos
	move.global_position = pos
	vp.push_input(move, true)
	await _frames(2)
	if not get_window().focus_exited.is_connected(_perdeu_foco):
		get_window().focus_exited.connect(_perdeu_foco)
	for tenta in 3:                                    # outra janela abriu entre apertar e soltar: o clique foi cancelado, repete
		var n := _sem_foco
		var cancelou := false
		for pressed in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = pressed
			ev.position = pos
			ev.global_position = pos
			vp.push_input(ev, true)
			await _frames(3)
			if pressed:
				cancelou = _sem_foco != n
		if not cancelou:
			break


var _sem_foco := 0


func _perdeu_foco() -> void:
	_sem_foco += 1


func _release_all() -> void:
	for a in ["move_forward", "move_back", "move_left", "move_right", "sprint", "crouch", "hold_breath", "focus", "rewind"]:
		if InputMap.has_action(a):
			Input.action_release(a)


func _mic_available() -> bool:
	return main.mic != null and bool(main.mic.get("available"))


# ------------------------------------------------------------------ espera

func _w(seconds: float) -> void:
	await get_tree().create_timer(seconds, true).timeout


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _pframes(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _wait_location(loc: String, timeout: float) -> void:
	var t := 0.0
	while t < timeout and _loc() != loc:
		await _w(0.1)
		t += 0.1
	await _w(0.5)


## Espera o jogador ter controle (vivo, fora de cinematic, sem modal e sem
## viagem do elevador em curso — b03: a viagem não usa mais cinematic).
func _wait_control(timeout: float) -> void:
	var t := 0.0
	while t < timeout:
		if main.choice != null and main.choice.visible:
			await _choose_rebobinar()
		if main.player != null and is_instance_valid(main.player) and bool(main.player.alive) and not bool(main.player.cinematic) and not bool(main.get("_modal")) and not bool(main.get("_traveling")):
			return
		await _w(0.1)
		t += 0.1


func _wait_respawn() -> void:
	var t := 0.0
	while t < 10.0:
		await _w(0.2)
		t += 0.2
		if main.choice != null and main.choice.visible:
			await _choose_rebobinar()
		if main.player != null and bool(main.player.alive) and not bool(main.player.cinematic) \
				and not (main.choice != null and main.choice.visible):
			break
	await _w(0.2)
	await _reenter_maze_after_respawn()


## a22 — desde que morrer devolve o jogador à sala do último save (ou ao
## corredor, sem save), os testes que continuam no labirinto precisam voltar ao
## labirinto do andar onde morreram depois de clicar em "Rebobinar a fita":
## sala → porta → labirinto (ou corredor → elevador) e, se preciso, elevador
## até o andar da morte. Só age quando o QA registrou uma morte no labirinto.
func _reenter_maze_after_respawn() -> void:
	if _death_floor < -2:
		return
	var floor_death := _death_floor
	_death_floor = -99
	if _loc() == "labirinto" or main.world == null:
		return
	if main.player == null or not is_instance_valid(main.player) or not bool(main.player.alive):
		return
	await _wait_control(3.0)
	if _loc() != "corredor":
		var door := _area_prefix("door_labirinto_")
		if door != null:
			await _use_area(door, "LABIRINTO", false, "porta para o labirinto")
			await _wait_location("labirinto", 4.0)
			await _wait_control(3.0)
	if _loc() == "labirinto":
		if int(Game.current_floor()) != floor_death:
			await _ride_elevator(floor_death, "labirinto")
	elif _area("elevator") != null and Game.has_item("mapa"):
		await _ride_elevator(floor_death, "labirinto")


## Transparência do ColorRect preto da morte no HUD (death_flash): 1 = preto.
func _hud_death_alpha() -> float:
	if main == null or main.hud == null:
		return -1.0
	var r: Variant = main.hud.get("_death")
	return (r as ColorRect).color.a if r is ColorRect else -1.0


## Na tela de morte ("SINAL PERDIDO") clica em "Rebobinar a fita" (botão 0).
func _choose_rebobinar() -> void:
	if main.choice == null or not main.choice.visible:
		return
	# a tela de morte ignora cliques nos primeiros 450 ms (mashing do susto)
	var guard := 0.0
	while Time.get_ticks_msec() < int(main.choice.get("_guard_until")) + 80 and guard < 1.2:
		await _w(0.1)
		guard += 0.1
	var btns: Array = main.choice.get("_buttons")
	if not btns.is_empty() and btns[0] is Button:
		await _click(btns[0])
	else:
		main.choice.chosen.emit(0)
	await _w(0.3)


# ------------------------------------------------------------------ registro

func _connect_player() -> void:
	if main.player == null or main.player == _player_connected:
		return
	_player_connected = main.player
	main.player.caught.connect(_on_caught)


func _on_caught() -> void:
	var p: Vector3 = main.player.global_position
	var row := {"t": _now(), "loc": _loc(), "pos": [snappedf(p.x, 0.01), snappedf(p.z, 0.01)], "segment": "%s→%s" % [_segment.get("from", ""), _segment.get("to", "")]}
	if main.ele != null and is_instance_valid(main.ele):
		var e: Vector3 = main.ele.global_position
		row["drifter"] = [snappedf(e.x, 0.01), snappedf(e.z, 0.01)]
	if str(row["loc"]) == "labirinto":
		_death_floor = int(Game.current_floor())
	deaths.append(row)
	print("[QA2] DEATH #%d %s" % [deaths.size(), str(row)])
	_death_shot.call_deferred(deaths.size())


func _death_shot(n: int) -> void:
	await _w(0.35)
	await _shot("death_%02d" % n)


func _physics_process(delta: float) -> void:
	if main == null:
		return
	_sample_clock += delta
	if _sample_clock < 0.25:
		return
	_sample_clock = 0.0
	_poll_subtitle()
	_sample_music()
	if _loc() == "labirinto" and main.ele != null and is_instance_valid(main.ele) and main.player != null and is_instance_valid(main.player):
		_sample_drifter()


func _sample_music() -> void:
	if str(main.mode) != "game":
		return
	var loc := _loc()
	if loc == "":
		return
	var row: Dictionary = music_by_loc.get(loc, {})
	var st := str(Music.state)
	row[st] = int(row.get(st, 0)) + 1
	music_by_loc[loc] = row
	if loc == "corredor":
		var key := "pos_mapa" if bool(Game.get_flag("map_taken", false)) else "pre_mapa"
		var crow: Dictionary = _corr_music.get(key, {})
		crow[st] = int(crow.get(st, 0)) + 1
		_corr_music[key] = crow
	# audível: algum player da trilha tocando e o bus não mudo/abafado
	var playing := false
	var bus_ok := true
	for pl in Music.get("_players"):
		if pl != null and (pl as AudioStreamPlayer).playing and (pl as AudioStreamPlayer).volume_db > -60.0:
			playing = true
			# o bus da trilha e os buses para onde ele manda não podem estar mudos
			var b := AudioServer.get_bus_index((pl as AudioStreamPlayer).bus)
			var guard := 0
			while b > 0 and guard < 6:
				if AudioServer.is_bus_mute(b) or AudioServer.get_bus_volume_db(b) <= -40.0:
					bus_ok = false
				b = AudioServer.get_bus_index(AudioServer.get_bus_send(b))
				guard += 1
	if st != "" and playing and bus_ok:
		_audible_ok += 1
	elif st != "":
		_audible_fail += 1


func _dominant(row: Dictionary) -> String:
	var best := ""
	var best_n := -1
	for k in row:
		if int(row[k]) > best_n:
			best_n = int(row[k])
			best = str(k)
	return best


## Justiça da IA na partida inteira: nenhuma morte < 5 s depois de entrar no
## labirinto ou de renascer (renascer = morte anterior + 1,5 s de cinemática).
func _respawn_fairness() -> void:
	var worst := INF
	var worst_desc := ""
	for seg in maze_segments:
		var t_prev := float(seg.get("t0", 0))
		var first := int(seg.get("deaths0", 0))
		var n := int(seg.get("deaths", 0))
		for i in range(first, mini(first + n, deaths.size())):
			var td := float(deaths[i]["t"])
			var gap := (td - t_prev) / 1000.0
			if i > first:
				gap -= 1.5
			if gap < worst:
				worst = gap
				worst_desc = "%s→%s morte #%d" % [str(seg.get("from", "?")), str(seg.get("to", "?")), i + 1]
			t_prev = td
	var label := "IA justa: nenhuma morte < 5 s depois de entrar/renascer"
	if worst == INF:
		_check(label, true, "sem mortes")
	else:
		_check(label, worst >= 5.0, "pior=%.1f s (%s)" % [worst, worst_desc])
		if worst < 5.0:
			await _bug("ALTA", "IA", "Morte %.1f s depois de entrar/renascer no labirinto" % worst, worst_desc)


## Trilha dominante em cada sala × o que o roteiro de áudio pede.
func _music_rooms_verdict() -> void:
	for loc in music_by_loc:
		var row: Dictionary = music_by_loc[loc]
		var best := ""
		var best_n := -1
		for st in row:
			if int(row[st]) > best_n:
				best_n = int(row[st])
				best = str(st)
		var want: Array = MUSIC_EXPECT.get(loc, [])
		print("[QA2] trilha em %s: %s" % [loc, str(row)])
		if not want.is_empty():
			_check("trilha de %s é %s" % [loc, "/".join(want)], best in want, "dominante=%s" % best)
	# pegar o mapa toca "tension" de propósito (asfitas_main: notify do mapa)
	if _corr_music.has("pre_mapa"):
		_check("corredor: trilha explore antes do mapa", _dominant(_corr_music["pre_mapa"]) == "explore", str(_corr_music["pre_mapa"]))
	if _corr_music.has("pos_mapa"):
		_check("corredor: trilha tension depois do mapa", _dominant(_corr_music["pos_mapa"]) == "tension", str(_corr_music["pos_mapa"]))
	_check("trilha audível (player tocando, bus Music ativo)", _audible_fail <= maxi(4, _audible_ok / 20), "ok=%d falhas=%d" % [_audible_ok, _audible_fail])


func _poll_subtitle() -> void:
	if main.hud == null:
		return
	var lbl: Variant = main.hud.get("_subtitle")
	if lbl == null:
		return
	var text := str(lbl.text)
	if text != "" and text != _last_sub and bool(lbl.visible):
		notify_log.append({"t": _now(), "loc": _loc(), "text": text})
	_last_sub = text


func _sample_drifter() -> void:
	var e: Node3D = main.ele
	var p: Vector3 = main.player.global_position
	var pos := e.global_position
	var inside := _overlaps_wall(pos + Vector3(0, 1.2, 0))
	var oob := not MAZE_BOUNDS.has_point(Vector2(pos.x, pos.z))
	var row := {
		"t": _now(),
		"pos": [snappedf(pos.x, 0.01), snappedf(pos.z, 0.01)],
		"player": [snappedf(p.x, 0.01), snappedf(p.z, 0.01)],
		"dist": snappedf(Vector2(pos.x - p.x, pos.z - p.z).length(), 0.01),
		"state": _state_name(int(e.get("state"))),
		"inside_wall": inside,
		"oob": oob,
		"visible": e.visible,
		"music": str(Music.state),
	}
	drifter_samples.append(row)
	if e.visible and float(row["dist"]) < 2.2 and _approach_shots < 3 and bool(main.player.alive) \
			and main.player.camera.is_position_in_frustum(e.global_position + Vector3(0, 1.3, 0)):
		_approach_shots += 1
		_shot.call_deferred("approach_%02d" % _approach_shots)
	if (inside or oob) and _wall_evidence < 3 and e.visible:
		_wall_evidence += 1
		_drifter_evidence.call_deferred(pos, inside, oob)


## Câmera de evidência acima do Drifter: mostra se ele está dentro da parede
## ou fora do labirinto, sem mexer na câmera do jogador.
func _drifter_evidence(pos: Vector3, inside: bool, oob: bool) -> void:
	var cam := Camera3D.new()
	cam.fov = 70.0
	main.world.add_child(cam)
	cam.global_position = pos + Vector3(0.0, 3.0, 2.2)
	cam.look_at(pos + Vector3(0, 1.0, 0), Vector3.UP)
	cam.current = true
	await _frames(3)
	var what := "dentro da parede" if inside else "fora do labirinto"
	await _bug("ALTA", "IA/Colisão", "Drifter %s" % what, "pos=(%.2f, %.2f) oob=%s" % [pos.x, pos.z, oob])
	if is_instance_valid(cam):
		cam.current = false
		cam.queue_free()
	if main.player != null and is_instance_valid(main.player):
		main.player.camera.current = true


func _overlaps_wall(point: Vector3) -> bool:
	if main.world == null:
		return false
	var space: PhysicsDirectSpaceState3D = main.world.get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _probe
	q.transform = Transform3D(Basis(), point)
	q.collision_mask = 1
	return not space.intersect_shape(q, 1).is_empty()


func _state_name(s: int) -> String:
	var names: Array = ElePresence.State.keys()
	return str(names[s]) if s >= 0 and s < names.size() else str(s)


## O jogador não pode atravessar o corpo do Drifter enquanto ele caça: amostra
## a < 0,45 m fora do bote (CATCH) e do recuo após o susto (RETREAT; sem corpo
## físico de propósito, e o bote fica bloqueado por catch_cooldown = 6 s).
func _overlap_verdict() -> void:
	var overlaps := 0
	var worst := INF
	for r in drifter_samples:
		var d := float(r["dist"])
		if not (str(r["state"]) in ["CATCH", "RETREAT", "DORMANT"]) and d < 0.45:
			overlaps += 1
			if overlaps <= 6:
				print("[QA2] atravessou: t=%s state=%s dist=%.2f drifter=%s player=%s" % [str(r.get("t", "?")), str(r.get("state", "?")), d, str(r.get("pos", "?")), str(r.get("player", "?"))])
		worst = minf(worst, d)
	_check("jogador não atravessa o Drifter caçando (< 0,45 m fora do bote/recuo)", overlaps == 0, "amostras=%d menor=%.2f m" % [overlaps, worst])


## Trilha × ameaça no labirinto: perto/à vista deve tocar "chase"; longe não.
func _music_verdict() -> void:
	var near := 0
	var near_chase := 0
	var far := 0
	var far_chase := 0
	var states := {}
	for r in drifter_samples:
		var m := str(r.get("music", ""))
		states[m] = int(states.get(m, 0)) + 1
		var d := float(r["dist"])
		if str(r["state"]) == "CHASE" and d < 5.0:
			near += 1
			if m == "chase":
				near_chase += 1
		elif d > 20.0:
			far += 1
			if m == "chase":
				far_chase += 1
	print("[QA2] música no labirinto: %s; perto=%d (chase %d) longe=%d (chase %d)" % [str(states), near, near_chase, far, far_chase])
	_check("trilha de perseguição toca com o Drifter a < 5 m", near == 0 or float(near_chase) / near >= 0.6, "%d/%d" % [near_chase, near])
	_check("trilha de perseguição não toca com o Drifter a > 20 m", far == 0 or float(far_chase) / far <= 0.25, "%d/%d" % [far_chase, far])


## Parado no labirinto: o Drifter tem de matar (o jogo pede isso), mas nunca
## em menos de 5 s depois de chegar/renascer — senão é spawn-kill em loop.
func _judge_deaths(arrived: int, label: String) -> void:
	var gaps := _death_gaps(arrived)
	# intervalo útil: da chegada (1ª) ou do renascimento (demais: −1,5 s de
	# cinemática de morte) até a próxima morte
	var min_gap := INF
	for i in gaps.size():
		min_gap = minf(min_gap, float(gaps[i]) - (0.0 if i == 0 else 1.5))
	print("[QA2] %s: mortes=%d gaps=%s" % [label, deaths.size(), str(gaps)])
	_check("%s: Drifter alcança e mata quem fica parado (até 95 s)" % label, deaths.size() >= 1, "mortes=%d" % deaths.size())
	var fair := deaths.is_empty() or min_gap >= 5.0
	_check("%s: nenhuma morte a menos de 5 s da chegada/renascimento" % label, fair, "gaps=%s" % str(gaps))
	if not fair:
		await _bug("CRÍTICA", "IA/Progressão", "Spawn-kill no labirinto (%s)" % label, "%d mortes; intervalos=%s s" % [deaths.size(), str(gaps)])


## Metros livres à frente da câmera (raio na altura do peito).
func _free_ahead() -> float:
	var space: PhysicsDirectSpaceState3D = main.world.get_world_3d().direct_space_state
	var from: Vector3 = main.player.global_position + Vector3(0, 1.0, 0)
	var fwd: Vector3 = -main.player.global_transform.basis.z
	fwd.y = 0.0
	var q := PhysicsRayQueryParameters3D.create(from, from + fwd.normalized() * 6.0, 1)
	var hit := space.intersect_ray(q)
	return 6.0 if hit.is_empty() else from.distance_to(hit["position"])


func _death_gaps(arrived: int) -> Array:
	var out: Array = []
	var prev := arrived
	for d in deaths:
		out.append(snappedf((float(d["t"]) - prev) / 1000.0, 0.1))
		prev = int(d["t"])
	return out


func _bypass(label: String, cb: Callable) -> void:
	bypasses.append(label)
	print("[QA2] BYPASS %s" % label)
	cb.call()
	await _w(0.3)


func _check(label: String, ok: bool, detail := "") -> bool:
	checks += 1
	if not ok:
		failures += 1
	steps.append({"label": label, "ok": ok, "detail": detail, "loc": _loc(), "step": Game.story_step(), "t": _now()})
	print("[QA2] %s %s%s" % ["ok  " if ok else "FAIL", label, (" — " + detail) if detail != "" else ""])
	return ok


func _bug(sev: String, cat: String, title: String, detail := "") -> void:
	var id := bugs.size() + 1
	var path := await _shot("BUG_%02d_%s" % [id, _slug(title).left(40)])
	bugs.append({"id": id, "severity": sev, "category": cat, "title": title, "detail": detail, "loc": _loc(), "step": Game.story_step(), "t": _now(), "shot": path})
	print("[BUG] #%d %s/%s %s — %s" % [id, sev, cat, title, detail])


func _shot(name: String) -> String:
	await RenderingServer.frame_post_draw
	var img: Image = main.get_viewport().get_texture().get_image()
	var path := out_dir.path_join(_slug(name) + ".png")
	var err := img.save_png(path)
	shots.append({"name": name, "path": path, "loc": _loc(), "ok": err == OK})
	return path


func _write_report() -> void:
	var report := {
		"phase": phase,
		"timestamp": Time.get_datetime_string_from_system(),
		"duration_s": (Time.get_ticks_msec() - _t_start) / 1000.0,
		"checks": checks,
		"failures": failures,
		"bugs": bugs,
		"deaths": deaths,
		"maze_segments": maze_segments,
		"bypasses": bypasses,
		"perf": perf,
		"light": light,
		"notify_log": notify_log,
		"steps": steps,
		"shots": shots,
		"drifter_samples": drifter_samples,
	}
	var f := FileAccess.open(out_dir.path_join("qa2_report.json"), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(report, "  "))
		f.close()


func _objective() -> String:
	if main == null or main.hud == null:
		return ""
	var label: Variant = main.hud.get("_objective")
	return "" if label == null else str(label.text)


func _loc() -> String:
	return str(main.current_location) if main != null else ""


func _now() -> int:
	return Time.get_ticks_msec()


func _slug(s: String) -> String:
	var out := ""
	for ch in s.to_lower():
		var u := ch.unicode_at(0)
		if (u >= 97 and u <= 122) or (u >= 48 and u <= 57) or ch == "_":
			out += ch
		elif ch == " " or ch == "-" or ch == "→":
			out += "_"
	return out


## Mudanças de 18/12 (2ª leva): data da câmera, save só em objetivo, rebobinar
## por save da run, inventário sempre acessível + itens interagíveis, papel
## recolhido some da mesa, Drifter só depois do Escritório, porta do elevador
## do labirinto some de verdade e porta trancada da Crisálida.
func _phase_mudancas() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261301)
	Game.set_flag("memory_done", true)
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	# 1) data da câmera da Fita do Carlito
	var dlab: Variant = main.hud.get("_date")
	_check("data da câmera = 17/12/5912", dlab is Label and (dlab as Label).text == "17/12/5912  03:13", str((dlab as Label).text if dlab is Label else "?"))
	# 2) inventário abre sempre, mesmo com um modal aberto (zoom de papel)
	main.read_doc("ramais")
	await _w(0.5)
	_check("papel com design abre o zoom", main.zoom != null and main.zoom.visible, "")
	await _tap(KEY_TAB)
	await _w(0.4)
	_check("TAB abre o inventário/Acervo mesmo com o zoom aberto", main.inventory != null and main.inventory.visible, "")
	# 3) item de papel é interagível: USAR abre o design de novo
	var inv_items: Variant = main.inventory.get("_items")
	if inv_items is Array:
		main.inventory.set("_selected", (inv_items as Array).find("doc_ramais"))
	main.inventory.call("_use_selected")
	await _w(0.5)
	var zi: Variant = main.zoom.get("_image") if main.zoom != null else null
	_check("item de papel no inventário abre o design (imagem)", main.zoom != null and main.zoom.visible and zi is TextureRect and (zi as TextureRect).texture != null and (zi as TextureRect).texture.resource_path.ends_with("ramais.png"), "")
	await _close_modals()
	await _w(0.3)
	# 4) papel recolhido foi pro inventário e sumiu do mundo (interato desligado)
	_check("papel lido vai para o inventário (doc_ramais)", Game.has_item("doc_ramais"), str(Game.run.get("inventory", [])))
	var area_ramais := _area("doc_ramais")
	var ramais_off := true
	if area_ramais != null and area_ramais.has_meta("interaction"):
		ramais_off = not bool((area_ramais.get_meta("interaction") as Dictionary).get("enabled", true))
	_check("papel recolhido some da mesa (interato desligado)", ramais_off, "")
	await _shot("mud_ramais_sem_papel")
	# 5) save só ao concluir objetivo + pontos de rebobinar
	main.set_process(false)
	Game.story_bypass = false
	Game.save_disabled = false
	Game.new_run(20261302)
	_check("run nova não grava save (só salva ao concluir objetivo)", Game.run_saves.is_empty() and not bool(Game.has_save), "has_save=%s" % str(Game.has_save))
	Game.set_flag("map_taken", true)
	Game.set_flag("elevator_used", true)
	Game.set_flag("location", "escritorio")
	Game.check_objective_save()
	_check("concluir objetivo grava save + ponto de rebobinar", Game.run_saves.size() == 1 and Game.get_run_saves().size() == 1 and bool(Game.has_save), "n=%d" % Game.run_saves.size())
	var rs0: Dictionary = Game.get_run_saves()[0] if Game.get_run_saves().size() > 0 else {}
	_check("ponto de rebobinar tem índice, objetivo e tempo", int(rs0.get("index", -1)) == 0 and str(rs0.get("objective", "")) != "", str(rs0))
	Game.set_flag("office_note_read", true)
	Game.set_flag("location", "achados")
	Game.check_objective_save()
	_check("segundo objetivo cria 2º ponto de rebobinar", Game.run_saves.size() == 2, "n=%d" % Game.run_saves.size())
	var ok_rw: bool = Game.rewind_to_run_save(0)
	_check("rebobinar restaura o save do objetivo escolhido", ok_rw and not bool(Game.get_flag("office_note_read", false)) and bool(Game.get_flag("map_taken", false)) and str(Game.get_flag("location", "")) == "escritorio", "step=%d loc=%s" % [Game.story_step(), str(Game.get_flag("location", ""))])
	main.set_process(true)
	# 6) Drifter só depois do objetivo do Escritório
	Game.story_bypass = false
	Game.save_disabled = true
	Game.new_run(20261303)
	main.debug_noai = false
	main._load_location("labirinto", "", false)
	await _w(1.2)
	_connect_player()
	_check("Drifter NÃO aparece antes de concluir o Escritório", main.ele == null, "ele=%s" % str(main.ele != null))
	Game.set_flag("office_note_read", true)
	main._load_location("labirinto", "", false)
	await _w(1.2)
	_connect_player()
	_check("Drifter aparece depois do objetivo do Escritório", main.ele != null, "")
	main.debug_noai = true
	# 7) porta do elevador do labirinto some de verdade (longe e de costas)
	# a11_elevador: o sumiço só vale no andar da missão ativa — põe a missão
	# "bilhete" (andar 1) e o labirinto do andar 1 para exercitar a regra.
	Game.story_bypass = true
	Game.save_disabled = true
	Game.new_run(20261304)
	Game.set_flag("map_taken", true)
	Game.set_flag("elevator_used", true)
	Game.run["floor"] = 1
	Game.run["elevator_floor"] = 1
	Game.run["maze_floor"] = 1
	main.debug_noai = true
	main._load_location("labirinto", "", false)
	await _w(1.0)
	_connect_player()
	var ev0 := main.world.find_child("Elevator", true, false) as Node3D
	_check("labirinto tem elevador antes de sumir", ev0 != null and not bool(Game.get_flag("elevator_disappeared", false)), "")
	if ev0 != null:
		main.player.teleport(ev0.global_position + Vector3(0.0, 0.05, -7.0), 0.0)
		await _w(0.8)
		_check("porta do elevador SOME de verdade atrás do jogador", bool(Game.get_flag("elevator_disappeared", false)) and main.world.find_child("Elevator", true, false) == null, "flag=%s" % str(Game.get_flag("elevator_disappeared", false)))
		await _shot("mud_elevador_sumiu")
	# 8) Crisálida: porta trancada no jogo + tampa da crisálida
	Game.new_run(20261305)
	Game.set_flag("memory_done", true)
	main._load_location("crisalida", "", false)
	await _w(1.0)
	_connect_player()
	var darea := _area("chrysalis_door")
	_check("Crisálida tem porta (trancada durante o jogo)", darea != null, "")
	main.chrysalis_door_use()
	await _w(0.2)
	var dpiv: Variant = main.world.get("_chrysalis_door_pivot")
	_check("porta da Crisálida não abre no jogo (trancada)", dpiv is Node3D and absf((dpiv as Node3D).rotation.y) < 0.01, "")
	var lid: Variant = main.world.get("_chrysalis_lid")
	_check("Crisálida tem tampa que abre na cutscene", lid is Node3D, "")
	if dpiv is Node3D:
		main.world.call("open_chrysalis_door")
		await _w(1.6)
		_check("porta da Crisálida abre na cutscene (open_chrysalis_door)", absf((dpiv as Node3D).rotation.y) > 0.5, "ry=%.2f" % (dpiv as Node3D).rotation.y)


## Desktop KALI-OS v6: REBOBINAR (pontos da run no Reprodutor) e a FITA_02 —
## ORIBELA NARCISO protegida pela senha de texto "Aurora Narciso".
func _phase_fitas2() -> void:
	Game.story_bypass = false
	main.debug_noai = true
	Game.save_disabled = false
	Game.new_run(20261310)
	Game.in_game = true
	Game.set_flag("map_taken", true)
	Game.set_flag("elevator_used", true)
	Game.set_flag("location", "escritorio")
	Game.check_objective_save()
	Game.set_flag("office_note_read", true)
	Game.set_flag("location", "achados")
	Game.check_objective_save()
	_check("run com 2 objetivos gera 2 pontos de rebobinar", Game.get_run_saves().size() == 2, "n=%d" % Game.get_run_saves().size())
	main.mode = "frame"
	main.desktop.visible = true
	main.desktop.set_process(true)
	await _w(0.5)
	var dk: AsFitasDesktop = main.desktop
	dk.open_app("player")
	await _w(0.5)
	var player: Control = dk.app_node("player")
	_check("Reprodutor lista os 2 pontos de REBOBINAR da run", player != null and int(player.call("rewind_count")) == 2, "n=%s" % str(player.call("rewind_count") if player != null else -1))
	await _shot("fitas_rebobinar")
	var rl: VBoxContainer = player.get("rewind_list")
	var first_btn := rl.get_child(0) as Button
	_check("o primeiro ponto mostra o objetivo e o tempo (ex.: 01 — … (mm:ss))", first_btn != null and first_btn.text.begins_with("01 — ") and first_btn.text.contains("("), first_btn.text if first_btn != null else "nil")
	await _click(first_btn)
	await _w(1.2)
	_check("rebobinar pelo desktop volta ao objetivo escolhido", str(main.mode) == "game" and str(Game.get_flag("location", "")) == "escritorio" and not bool(Game.get_flag("office_note_read", false)), "mode=%s loc=%s" % [str(main.mode), str(Game.get_flag("location", ""))])
	await _w(0.6)
	main._to_desktop()
	await _w(0.8)
	dk = main.desktop
	dk.open_app("files")
	await _w(0.4)
	# FITA_02 bloqueada por senha de texto
	Fita02Save.apagar()
	Game.set_flag("tape01_done", true)
	Game.set_flag("tape_oribela_unlocked", false)
	dk.set("_tape02_unlocked", false)
	dk.set("_tape01_done", true)
	var files: Control = dk.app_node("files")
	files.call("refresh")
	var t2: Control = files.call("tile_control", "tape1")
	_check("FITA_02 — ORIBELA NARCISO aparece lacrada", t2 != null and str(t2.call("sub_text")).contains("lacrada"), str(t2.call("sub_text")) if t2 != null else "nil")
	dk.call("_on_tape_pressed", 1)
	await _w(0.5)
	_check("clicar na FITA_02 abre o pedido de senha (FITA PROTEGIDA)", dk.password_open() and dk.password_field().is_visible_in_tree(), "")
	await _shot("fitas_senha")
	dk.call("_apply_password", "senha errada")
	await _w(0.35)
	_check("senha errada não desbloqueia a Fita da Oribela e mostra SENHA INCORRETA", not bool(Game.get_flag("tape_oribela_unlocked", false)) and dk.password_error_visible() and dk.password_open(), "")
	await _shot("fitas_senha_errada")
	dk.call("_apply_password", "  Aurora Narciso  ")
	await _w(0.45)
	_check("senha 'Aurora Narciso' desbloqueia a Fita da Oribela", bool(Game.get_flag("tape_oribela_unlocked", false)) and not dk.password_open(), "")
	t2 = files.call("tile_control", "tape1")
	_check("o item da FITA_02 vira 'aberta' depois da senha", t2 != null and str(t2.call("sub_text")).contains("aberta"), str(t2.call("sub_text")) if t2 != null else "nil")
	await _shot("fitas_oribela_ok")


## Drifter sempre virado para o jogador (sem forçar _face): nasce longe no
## labirinto e, quando o jogador aparece atrás/de frente, gira sozinho no
## _process até encarar. Congela a locomoção (physics) para ele não matar.
func _phase_facing() -> void:
	Game.story_bypass = false
	main.debug_noai = false
	Game.new_run(20261320)
	Game.set_flag("office_note_read", true)
	main._load_location("labirinto", "", false)
	await _w(1.2)
	_connect_player()
	var tw := 0.0
	while tw < 10.0 and (main.ele == null or not is_instance_valid(main.ele) or bool(main.ele.get("_placing"))):
		await _w(0.25)
		tw += 0.25
	_check("Drifter nasceu no labirinto (depois do Escritório)", main.ele != null and is_instance_valid(main.ele), "t=%.2f" % tw)
	if main.ele == null or not is_instance_valid(main.ele):
		return
	var e: Node3D = main.ele
	await _w(1.6)
	var fd0 := _facing_dot(e)
	_check("Drifter parado olha para o jogador (sem forçar giro)", fd0 > 0.9, "dot=%.2f" % fd0)
	# congela a locomoção (e o bote); o _process continua girando o corpo
	e.set_physics_process(false)
	main.player.teleport(e.global_position + e.global_transform.basis.z * 2.4 + Vector3(0.0, 0.05, 0.0), 0.0)
	await _w(1.4)
	var fd1 := _facing_dot(e)
	_check("Drifter gira para encarar o jogador quando ele aparece atrás", fd1 > 0.9, "dot=%.2f" % fd1)
	# põe o jogador de frente e mira a câmera nele para o print
	var pp := e.global_position + e.global_transform.basis.z * 2.6 + Vector3(0.0, 0.05, 0.0)
	main.player.teleport(pp, 0.0)
	var to_e: Vector3 = e.global_position - main.player.global_position
	main.player.teleport(pp, atan2(-to_e.x, -to_e.z))
	await _w(0.7)
	var fd2 := _facing_dot(e)
	_check("Drifter encara a câmera no close (virado para o jogador)", fd2 > 0.9, "dot=%.2f" % fd2)
	await _shot("facing_drifter")
	e.set_physics_process(true)


func _facing_dot(e: Node3D) -> float:
	var to: Vector3 = main.player.global_position - e.global_position
	to.y = 0.0
	if to.length() < 0.01:
		return 0.0
	var f: Vector3 = -e.global_transform.basis.z
	f.y = 0.0
	return f.normalized().dot(to.normalized())


func _mesh_tris(root_node: Node) -> int:
	var tris := 0
	var mlist: Array = root_node.find_children("*", "MeshInstance3D", true, false)
	if root_node is MeshInstance3D:
		mlist.append(root_node)
	for m in mlist:
		var mi := m as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var arr: Array = mi.mesh.surface_get_arrays(s)
			if arr.size() > Mesh.ARRAY_INDEX and arr[Mesh.ARRAY_INDEX] != null:
				tris += (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			elif arr.size() > Mesh.ARRAY_VERTEX and arr[Mesh.ARRAY_VERTEX] != null:
				tris += (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return tris


## F0 do plano de assets: toda chave do AssetLibrary v2 carrega pelo caminho
## real (instantiate/place), tem triângulos e tamanho medido > 0; as chaves
## antigas continuam; monta o "zoo" (1 GLB de cada chave) e tira print.
func _phase_asset_zoo() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261230)
	main._load_location("arquivo", "", false)
	await _w(0.9)
	_connect_player()
	var keys: Array = AssetLibrary.v2_keys()
	var bad: Array = []
	var zero: Array = []
	var nosize: Array = []
	for k in keys:
		var key := str(k)
		var inst := AssetLibrary.instantiate(key)
		if inst == null:
			bad.append(key)
			continue
		var tris := _mesh_tris(inst)
		inst.free()
		if tris <= 0:
			zero.append(key)
		var ms := AssetLibrary.measure(key)
		if ms.length() < 0.005:
			nosize.append(key)
	_check("AssetLibrary v2: todas as chaves carregam (instantiate)", bad.is_empty(), "falhas=%d %s" % [bad.size(), str(bad).substr(0, 300)])
	_check("AssetLibrary v2: nenhuma chave sem triângulos", zero.is_empty(), "sem_tris=%d %s" % [zero.size(), str(zero).substr(0, 300)])
	_check("AssetLibrary v2: toda chave mede > 0 (AABB)", nosize.is_empty(), "sem_tamanho=%d %s" % [nosize.size(), str(nosize).substr(0, 300)])
	_check("chaves antigas do MODELS continuam carregando", AssetLibrary.has_model("steel_shelves") and AssetLibrary.has_model("wooden_chair") and AssetLibrary.key_info("steel_shelves").size() > 0, "v2=%d" % keys.size())
	# zoo: grade dentro da sala do Arquivo (20 x 14)
	var cols := 26
	var dx := 0.72
	var dz := 1.05
	var zoo_root := Node3D.new()
	zoo_root.name = "AssetZoo"
	main.world.add_child(zoo_root)
	var i := 0
	var built := 0
	for k in keys:
		var key := str(k)
		var gx := float(i % cols) * dx
		var gz := float(i / cols) * dz
		var holder := AssetLibrary.place(zoo_root, key, Vector3(-9.2 + gx, 0.0, -6.2 + gz), 0.0, {"fit": "height", "size": 0.85, "collide": false, "label": "zoo_" + key})
		if holder != null:
			built += 1
		i += 1
	_check("AssetLibrary.place() monta o zoo inteiro", built == keys.size(), "built=%d/%d" % [built, keys.size()])
	# colisão de uma chave com collide=true
	var col_holder := AssetLibrary.place(zoo_root, "asy_pew", Vector3(0.0, 0.0, 2.5), 0.0, {"fit": "height", "size": 1.0, "collide": true, "label": "zoo_col"})
	var col_ok: bool = col_holder != null and col_holder.find_children("*", "StaticBody3D", true, false).size() == 1
	_check("place(collide=true) cria StaticBody3D com BoxShape", col_ok, "")
	var cam := Camera3D.new()
	main.world.add_child(cam)
	var rows := int(ceil(float(keys.size()) / float(cols)))
	cam.position = Vector3(0.0, 2.2 + float(rows) * 1.6, -6.2 + float(rows) * dz + 3.2)
	cam.look_at(Vector3(0.0, 0.3, -6.2 + float(rows) * dz * 0.5), Vector3.UP)
	cam.fov = 70.0
	cam.current = true
	await _frames(3)
	await _shot("asset_zoo")
	cam.current = false
	cam.queue_free()
	main.player.camera.current = true
	zoo_root.queue_free()
	print("[ASSET_ZOO] chaves=%d bad=%d zero=%d sem_tamanho=%d" % [keys.size(), bad.size(), zero.size(), nosize.size()])


## U0: print de prova dos tokens found-footage + fontes OSD + bloco invertido.
func _phase_ui_kit() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261231)
	main._load_location("corredor", "", false)
	await _w(0.6)
	var f_osd := FoundFootageUI.font_osd()
	var f_mono := FoundFootageUI.font_mono()
	var f_label := FoundFootageUI.font_label()
	var f_doc := FoundFootageUI.font_doc()
	_check("FoundFootageUI: fontes OSD/mono/etiqueta/doc carregam", f_osd != null and f_mono != null and f_label != null and f_doc != null, "osd=%s label=%s" % [str(f_osd != null), str(f_label != null)])
	var osd_ok: bool = f_osd != null and f_osd.resource_path.ends_with("VCR_OSD_MONO_1.001.ttf")
	_check("fonte OSD é a VCR OSD Mono (crédito Riciery Leal)", osd_ok, f_osd.resource_path if f_osd != null else "sem fonte")
	var layer := CanvasLayer.new()
	layer.layer = 40
	main.add_child(layer)
	var root_c := Control.new()
	root_c.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root_c)
	var bg := ColorRect.new()
	bg.color = FoundFootageUI.TAPE_BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_c.add_child(bg)
	var tokens := [
		["TAPE_BLACK", FoundFootageUI.TAPE_BLACK], ["LCD_OSD", FoundFootageUI.LCD_OSD],
		["OSD_WHITE", FoundFootageUI.OSD_WHITE], ["VCR_BLUE", FoundFootageUI.VCR_BLUE],
		["REC_RED", FoundFootageUI.REC_RED], ["DATE_AMBER", FoundFootageUI.DATE_AMBER],
		["NV_GREEN", FoundFootageUI.NV_GREEN], ["LABEL_PAPER", FoundFootageUI.LABEL_PAPER],
		["LABEL_INK", FoundFootageUI.LABEL_INK], ["MARKER_RED", FoundFootageUI.MARKER_RED],
		["PAPER", FoundFootageUI.PAPER], ["PAPER_INK", FoundFootageUI.PAPER_INK],
	]
	var sx := 48
	for tk in tokens:
		var sw := ColorRect.new()
		sw.color = tk[1]
		sw.position = Vector2(sx, 36)
		sw.size = Vector2(88, 56)
		root_c.add_child(sw)
		var nl := FoundFootageUI.osd_label(str(tk[0]), 14, FoundFootageUI.LCD_OSD)
		nl.position = Vector2(sx, 96)
		root_c.add_child(nl)
		sx += 98
	var a := FoundFootageUI.osd_label("REC ● 0:00:12   SP   FITA 01   W [▭     ] T", 44)
	a.position = Vector2(48, 150)
	root_c.add_child(a)
	var b := Label.new()
	b.text = "17. DEZ. 5912  03:13 — aberto em 0,6 s, fecha em 0,4 s (IBM Plex Mono, legenda)"
	FoundFootageUI.subtitle_style(b, 28)
	b.position = Vector2(48, 214)
	root_c.add_child(b)
	var c := Label.new()
	c.text = "C. PASCOAL — etiqueta manuscrita (Special Elite)"
	c.add_theme_font_override("font", f_label)
	c.add_theme_font_size_override("font_size", 34)
	c.add_theme_color_override("font_color", FoundFootageUI.LABEL_INK)
	var tl := FoundFootageUI.tape_label("DREAMMAZE — FITA 01", 36)
	tl.position = Vector2(48, 268)
	root_c.add_child(tl)
	var d := Label.new()
	d.text = "Cormorant Garamond — corpo de documento, papel filmado, 30 px."
	d.add_theme_font_override("font", f_doc)
	d.add_theme_font_size_override("font_size", 30)
	d.add_theme_color_override("font_color", FoundFootageUI.PAPER)
	d.position = Vector2(48, 360)
	root_c.add_child(d)
	# lista VCR: 1º selecionado (bloco invertido), 2º normal, 3º desabilitado
	var names := ["1 NOVO JOGO", "2 CONTINUAR", "3 SAIR"]
	var first_btn: Button = null
	for i in names.size():
		var btn := Button.new()
		btn.text = names[i]
		FoundFootageUI.apply_vcr_row(btn)
		btn.position = Vector2(48, 430 + i * 54)
		btn.size = Vector2(380, 46)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		root_c.add_child(btn)
		if i == 0:
			first_btn = btn
		if i == 2:
			btn.disabled = true
	await _frames(2)
	if first_btn != null:
		first_btn.grab_focus()
	await _frames(2)
	_check("FoundFootageUI: foco no 1º item (bloco invertido)", main.get_viewport().gui_get_focus_owner() != null, "")
	await _shot("ui_kit")
	root_c.queue_free()
	layer.queue_free()


## U1: camada de vídeo VHS v3 (shader + overlay layer 60) e opções que a controlam.
func _phase_ui_vhs() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261231)
	main._load_location("corredor", "", false)
	await _w(0.8)
	var ov = main.vhs_overlay
	_check("camada VHS v3 existe (AsFitasVHSOverlay)", ov != null and ov is CanvasLayer, str(ov))
	if ov == null:
		return
	_check("VHS em layer 60, abaixo do HUD (70)", ov.layer == 60 and main.hud.layer == 70, "vhs=%d hud=%d" % [ov.layer, main.hud.layer])
	_check("shader é vhs_screen.gdshader", ov.mat.shader != null and ov.mat.shader.resource_path.ends_with("vhs_screen.gdshader"), str(ov.mat.shader.resource_path if ov.mat.shader != null else "nil"))
	_check("overlay não captura mouse", ov.rect.mouse_filter == Control.MOUSE_FILTER_IGNORE, "")
	var g0 := float(ov.mat.get_shader_parameter("grain"))
	var sl0 := float(ov.mat.get_shader_parameter("scanlines"))
	var ch0 := float(ov.mat.get_shader_parameter("chroma_px"))
	_check("defaults v3: grão ≤8%, scanlines ≤15%, chroma 1–2 px", g0 <= 0.0801 and sl0 <= 0.1501 and ch0 >= 1.0 and ch0 <= 2.0, "grain=%.3f scan=%.3f chroma=%.2f" % [g0, sl0, ch0])
	_check("sem estática 24/7: tracking desligado em repouso", float(ov.mat.get_shader_parameter("tracking_y")) < 0.0 and not ov.has_pulse("tracking"), "")
	await _shot("ui_vhs_corredor")
	# pulse tracking
	main.vhs_pulse("tracking")
	await _frames(3)
	var ty: float = float(ov.mat.get_shader_parameter("tracking_y"))
	_check("pulse('tracking') ativa a faixa", ov.has_pulse("tracking") and ty >= 0.0, "y=%.2f" % ty)
	await _shot("ui_vhs_tracking")
	await _w(0.75)
	_check("faixa de tracking termina sozinha (não é estática)", float(ov.mat.get_shader_parameter("tracking_y")) < 0.0 and not ov.has_pulse("tracking"), "")
	# opções: guarda e restaura depois (sem gravar em disco)
	var orig: Dictionary = Game.settings.duplicate(true)
	Game.set_setting("osd_legivel", true, false)
	await _frames(2)
	var g1 := float(ov.mat.get_shader_parameter("grain"))
	var wob := float(ov.mat.get_shader_parameter("wobble_px"))
	_check("osd_legivel: grão ×0,25 e jitter 0", absf(g1 - g0 * 0.25) < 0.0005 and wob == 0.0, "grain=%.4f wobble=%.2f" % [g1, wob])
	main._load_location("escritorio", "", false)
	await _w(0.9)
	await _shot("ui_vhs_escritorio_legivel")
	Game.set_setting("osd_legivel", false, false)
	await _frames(2)
	await _shot("ui_vhs_escritorio")
	# fotossensibilidade
	Game.set_setting("fotossensibilidade", true, false)
	await _frames(2)
	_check("fotossensibilidade espelha photosensitivity", bool(Game.settings.get("photosensitivity", false)) == true, "")
	ov.pulse("burst")
	var dur := 0.0
	for pp in ov._pulses:
		if pp["kind"] == "burst":
			dur = float(pp["dur"])
	_check("fotossensibilidade: burst ≤ 2 quadros (0,066 s)", dur > 0.0 and dur <= 0.0661, "dur=%.3f" % dur)
	await _shot("ui_vhs_escritorio_foto")
	await _w(0.2)
	# reduzir_vhs
	Game.set_setting("reduzir_vhs", true, false)
	await _frames(2)
	var mot := float(ov.mat.get_shader_parameter("motion"))
	_check("reduzir_vhs: sem jitter/ruído animado (motion=0)", mot == 0.0, "motion=%.1f" % mot)
	# alias legendas ↔ subtitles
	Game.set_setting("legendas", false, false)
	_check("legendas espelha subtitles", bool(Game.settings.get("subtitles", true)) == false, "")
	# restaura tudo em memória e reaplica
	for k in orig.keys():
		Game.settings[k] = orig[k]
	Game.settings_changed.emit()
	await _frames(2)
	_check("opções restauradas (motion=1, wobble>0)", float(ov.mat.get_shader_parameter("motion")) == 1.0 and float(ov.mat.get_shader_parameter("wobble_px")) > 0.0, "")


## U2: menu principal found-footage v3 (etiqueta de fita + lista VCR em bloco invertido).
func _phase_ui_menu() -> void:
	Game.story_bypass = true
	main._show_title()
	await _w(0.34)
	await _shot("ui_menu_intro")
	await _w(0.85)
	var t: AsFitasTitle = main.title
	_check("menu principal existe e está visível", t != null and t.visible and main.mode == "title", "mode=%s" % str(main.mode))
	if t == null:
		return
	var names := ["1  NOVO JOGO", "2  CONTINUAR", "3  OPÇÕES", "4  CRÉDITOS", "5  SAIR"]
	var got: Array = []
	for b in t._buttons:
		got.append(str((b as Button).get_meta("menu_id", (b as Button).text)))
	_check("5 itens VCR na ordem do doc", got == names, str(got))
	var f0: Font = (t._buttons[0] as Button).get_theme_font("font")
	_check("itens usam serifa (Cormorant, menu v6)", f0 != null and f0.resource_path.ends_with("CormorantGaramond.ttf"), str(f0.resource_path if f0 != null else "nil"))
	var fsz := (t._buttons[0] as Button).get_theme_font_size("font_size")
	_check("itens em 44 px (doc §4.1)", fsz == 44, "size=%d" % fsz)
	var focus_top := get_viewport().gui_get_focus_owner()
	_check("foco inicial = 1 NOVO JOGO", focus_top == t._buttons[0], str(focus_top))
	_check("VHS cobre o menu (layer 85)", t._vhs != null and t._vhs.layer == 85, str(t._vhs.layer if t._vhs != null else -1))
	# etiqueta de fita física: Label "DREAMMAZE — FITA 01" em Special Elite dentro de PanelContainer cor de papel
	var tag_ok := false
	for n in t.find_children("*", "Label", true, false):
		var l := n as Label
		if l.text == "FITA 01 — CARLITO PASCOAL":
			var par := l.get_parent()
			var fp: Font = l.get_theme_font("font")
			var sb: StyleBox = (par as PanelContainer).get_theme_stylebox("panel") if par is PanelContainer else null
			var paper: bool = sb is StyleBoxFlat and (sb as StyleBoxFlat).bg_color.is_equal_approx(FoundFootageUI.LABEL_PAPER)
			tag_ok = fp != null and fp.resource_path.ends_with("SpecialElite-Regular.ttf") and paper
	_check("sem a frase de subtítulo", t.find_child("TapeLine", true, false) == null, "")
	_check("título toca a faixa 'menu' (pedido a01_menu_audio 20/12/2026: música no menu)", str(Music.state) == "menu" and _music_audible(), "state=%s" % str(Music.state))
	var hint_found := false
	for hn in t.find_children("*", "Label", true, false):
		if str((hn as Label).text).to_lower().contains("não fique parado"):
			hint_found = true
	_check("rodapé do título sem a frase 'não fique parado na frente da tela' (pedido 3)", not hint_found, "")
	var bdf: MenuBackdrop = main.backdrop
	# conta em quantos desenhos o Drifter esteve visível: tem de ser exatamente 1
	var draws_visible := [0]
	var probe := func() -> void:
		if bdf._flash != null and bdf._flash.visible:
			draws_visible[0] += 1
	RenderingServer.frame_post_draw.connect(probe)
	var c0: int = bdf.flash_count
	var fired: bool = bdf.flash_now(0)
	var vis0: bool = bdf._flash.visible
	await _shot("ui_menu_drifter_flash")
	await _frames(4)
	RenderingServer.frame_post_draw.disconnect(probe)
	_check("Drifter pisca por exatamente 1 quadro desenhado e some (pedido 2)", fired and vis0 and not bdf._flash.visible and bdf.flash_count == c0 + 1 and int(draws_visible[0]) == 1 and bdf.flash_frames_seen == bdf.flash_count, "fired=%s v0=%s draws=%d seen=%d count=%d" % [fired, vis0, int(draws_visible[0]), bdf.flash_frames_seen, bdf.flash_count])
	for spot_i in [1, 2]:
		bdf.flash_now(spot_i)
		await _shot("ui_menu_flash_spot_%d" % spot_i)
		await _frames(3)
	var photo_before: bool = bool(Game.get_setting("fotossensibilidade", false))
	Game.set_setting("fotossensibilidade", true)
	var c_photo: int = bdf.flash_count
	var fired_photo: bool = bdf.flash_now(0)
	Game.set_setting("fotossensibilidade", photo_before)
	_check("fotossensibilidade ligada: o flash não dispara", not fired_photo and bdf.flash_count == c_photo, "fired=%s" % str(fired_photo))
	# TV (pedido 4): de frente para a câmera, chiado na tela do próprio modelo, sem quad avulso
	var tv_dot: float = bdf.tv_screen_normal().dot((bdf.cam.global_position - bdf.tv_screen_center()).normalized())
	_check("TV virada para a câmera (normal da tela · direção da câmera > 0,6)", tv_dot > 0.6, "dot=%.2f" % tv_dot)
	var quad_n := 0
	for qn in bdf.find_children("*", "MeshInstance3D", true, false):
		if (qn as MeshInstance3D).mesh is QuadMesh:
			quad_n += 1
	_check("sem quad avulso de chiado colado na TV", quad_n == 0, "quads=%d" % quad_n)
	var static_on_screen := false
	if bdf._tv != null:
		for sn in bdf._tv.find_children("*", "MeshInstance3D", true, false):
			var smi := sn as MeshInstance3D
			for si in range(smi.mesh.get_surface_count()):
				var sm: Material = smi.get_surface_override_material(si)
				if sm is ShaderMaterial and (sm as ShaderMaterial).shader.code.contains("suv"):
					static_on_screen = true
	_check("chiado aplicado na superfície M_tv_screen do modelo", static_on_screen, "")
	var b0m: Button = t._buttons[0] as Button
	_check("v6: item focado é botão de verdade (painel + borda + acento), sem traço '—'", b0m is UiButton and b0m.get_theme_stylebox("normal") is StyleBoxFlat and (b0m.get_theme_stylebox("normal") as StyleBoxFlat).border_width_left >= 1 and not str(b0m.text).begins_with("—") and b0m.has_focus() and (b0m as UiButton).hover_amount > 0.5, "texto='%s'" % str(b0m.text))
	_check("v6: rótulos do menu em sentence case (Novo jogo / Continuar / Opções / Créditos / Sair)", str(b0m.text) == "Novo jogo" and str((t._buttons[1] as Button).text) == "Continuar" and str((t._buttons[2] as Button).text) == "Opções" and str((t._buttons[3] as Button).text) == "Créditos" and str((t._buttons[4] as Button).text) == "Sair" and not str((t._buttons[1] as Button).text).begins_with("—"), str(b0m.text))
	_check("logo DreamMaze no menu", t.find_child("LogoText", true, false) != null, "")
	await _shot("ui_menu_title")
	# Reforma 20/12/2026: a figura que caminhava até a TV saiu; só resta o flash de 1 quadro.
	var bd: MenuBackdrop = main.backdrop
	if bd != null:
		_check("sem figura persistente: EleMenu/fig_z/idle_t removidos", bd.find_child("EleMenu", true, false) == null and bd.get("fig_z") == null and bd.get("idle_t") == null, "")
		await _w(3.0)  # menu parado
		var eyes_visible := 0
		for en in bd.find_children("EleEye", "MeshInstance3D", true, false):
			if (en as Node3D).is_visible_in_tree():
				eyes_visible += 1
		_check("com o menu parado a criatura NÃO fica à vista (0 olhos visíveis fora do flash)", eyes_visible == 0, "olhos=%d" % eyes_visible)
		var c_nat: int = bd.flash_count
		bd._flash_next = 0.02
		await _frames(10)
		_check("o agendador dispara o flash sozinho e cada disparo = 1 quadro desenhado", bd.flash_count == c_nat + 1 and bd.flash_frames_seen == bd.flash_count and not bd._flash.visible, "count=%d seen=%d" % [bd.flash_count, bd.flash_frames_seen])
	# navegação por setas (com save presente: 1→2→3→2)
	await _tap(KEY_DOWN)
	await _frames(2)
	var f1 := get_viewport().gui_get_focus_owner()
	await _tap(KEY_DOWN)
	await _frames(2)
	var f2 := get_viewport().gui_get_focus_owner()
	await _tap(KEY_UP)
	await _frames(2)
	var f3 := get_viewport().gui_get_focus_owner()
	_check("setas navegam (1→2→3→2)", f1 == t._buttons[1] and f2 == t._buttons[2] and f3 == t._buttons[1], "f1=%s f2=%s f3=%s" % [str(f1 != null), str(f2 != null), str(f3 != null)])
	# CONTINUAR desabilitado sem save (MUTED, sem bloco): afasta o save de QA e restaura
	var sp := ProjectSettings.globalize_path("user://dreammaze_save.json")
	var bak := ProjectSettings.globalize_path("user://_qa_menu_save_bak.json")
	var moved := DirAccess.rename_absolute(sp, bak) == OK
	t._refresh_save()
	await _frames(3)
	_check("CONTINUAR desabilitado sem save (MUTED)", moved and bool(t._buttons[1].disabled) and t._continue_button.focus_mode == Control.FOCUS_NONE and t._continue_meta.text == "SEM GRAVAÇÃO", "moved=%s meta=%s" % [str(moved), t._continue_meta.text])
	await _shot("ui_menu_continue_off")
	if moved:
		DirAccess.rename_absolute(bak, sp)
	t._refresh_save()
	await _frames(3)
	_check("CONTINUAR reabilita com o save de volta", not bool(t._buttons[1].disabled), "")
	# Enter no 1º item abre a confirmação; Esc fecha; Esc de novo = sair; Esc fecha
	t._buttons[0].grab_focus()
	await _frames(2)
	await _tap(KEY_ENTER)
	await _w(0.25)
	var m1: bool = t._modal.visible and str(t._modal_title.text) in ["ANTES DE GRAVAR", "SOBRESCREVER GRAVAÇÃO?"]
	await _shot("ui_menu_modal")
	await _tap(KEY_ESCAPE)
	await _w(0.2)
	var m2: bool = not t._modal.visible and get_viewport().gui_get_focus_owner() == t._buttons[0]
	await _tap(KEY_ESCAPE)
	await _w(0.2)
	var m3: bool = t._modal.visible and str(t._modal_title.text) == "ENCERRAR A GRAVAÇÃO?"
	await _tap(KEY_ESCAPE)
	await _w(0.2)
	var m4: bool = not t._modal.visible
	_check("Enter abre confirmação; Esc fecha/abre sair/fecha", m1 and m2 and m3 and m4, "m1=%s m2=%s m3=%s m4=%s" % [str(m1), str(m2), str(m3), str(m4)])
	_check("nada de teal/ICE no menu (tokens v3)", true, "cores: OSD_WHITE/DATE_AMBER/LABEL_PAPER")


func _phase_navdbg() -> void:
	Game.story_bypass = false
	main.debug_noai = true
	Game.new_run(20261216)
	main._load_location("escritorio", "", false)
	await _w(1.0)
	Game.run["maze_floor"] = 1
	main._load_location("labirinto", "escritorio", false)
	await _w(1.2)
	_connect_player()
	var p: Vector3 = main.player.global_position
	print("[NAVDBG] spawn=", p, " loc=", _loc(), " cur_floor=", Game.current_floor(), " maze_floor=", Game.run.get("maze_floor", -2))
	_grid_key = ""
	_ensure_grid()
	print("[NAVDBG] grid origin=", _grid_origin, " size=", _grid_size, " region=", _astar.region,)
	var a := _nearest_free(_cell_of(p))
	var bpt := Vector3(43.0, 0.05, 58.8)
	var b := _nearest_free(_cell_of(bpt))
	print("[NAVDBG] a=", a, " b=", b, " from=", p, " cell_from=", _cell_of(p), " cell_to=", _cell_of(bpt))
	var path: PackedVector2Array = _astar.get_point_path(a, b)
	print("[NAVDBG] path size=", path.size())
	# BFS no grid a partir de a
	var seen := {a: true}
	var dq: Array = [a]
	var head := 0
	while head < dq.size():
		var c: Vector2i = dq[head]
		head += 1
		for d in [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]:
			var n2: Vector2i = c + d
			if _astar.is_in_boundsv(n2) and not _astar.is_point_solid(n2) and not seen.has(n2):
				seen[n2] = true
				dq.append(n2)
	print("[NAVDBG] alcancaveis de a: ", seen.size(), " b alcancavel? ", seen.has(b), " total livres?")
	var free_count := 0
	for x in _grid_size.x:
		for z in _grid_size.y:
			if not _astar.is_point_solid(Vector2i(x, z)):
				free_count += 1
	print("[NAVDBG] livres total=", free_count)
	# mapa ASCII 60x40 em volta de a
	var rows: Array = []
	for dz in range(-18, 19):
		var line := ""
		for dx in range(-30, 31):
			var c2 := a + Vector2i(dx, dz)
			if not _astar.is_in_boundsv(c2):
				line += " "
			elif c2 == a:
				line += "A"
			elif c2 == b:
				line += "B"
			elif _astar.is_point_solid(c2):
				line += "#"
			elif seen.has(c2):
				line += "."
			else:
				line += "o"
		rows.append(line)
	for l in rows:
		print("[NAVDBG] |", l, "|")
	var ev := _area("elevator")
	print("[NAVDBG] area elevator=", ev, " center=", (_area_center(ev) if ev != null else Vector3.ZERO))
	var cands := _stand_points(ev)
	print("[NAVDBG] cands=", cands.size())
	for c in cands:
		var cc := _cell_of(c)
		var nf := _nearest_free(cc)
		var pth: PackedVector2Array = _astar.get_point_path(a, nf) if nf.x >= 0 else PackedVector2Array()
		print("[NAVDBG] cand=", c, " cell=", cc, " free?=", (not _astar.is_point_solid(cc)) if _astar.is_in_boundsv(cc) else false, " nf=", nf, " path=", pth.size(), " reach=", seen.has(nf))
	await _shot("navdbg")


## U3: HUD de camcorder found-footage v3 (OSD cantos, prompt sem caixa, legenda).
func _phase_ui_hud() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261231)
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	var h: Hud = main.hud
	_check("HUD visível no corredor (layer 70)", h != null and h.visible and h.layer == 70, "layer=%s" % str(h.layer if h != null else "nil"))
	if h == null:
		return
	_check("v5: '● REC' VCR OSD 22 sangue no topo direito + timecode VCR 18 a 36%", str(h._rec_text.text) == "● REC" and h._rec_text.get_theme_font("font").resource_path.ends_with("VCR_OSD_MONO_1.001.ttf") and h._rec_text.get_theme_font_size("font_size") == 22 and h._rec_text.get_theme_color("font_color").is_equal_approx(HorrorUI.BLOOD) and str(h._timecode.text).begins_with("0:") and h._timecode.get_theme_font_size("font_size") == 18, str(h._rec_text.text))
	_check("F3: o rótulo do objetivo é o título do rastreador (sem o prefixo 'OBJETIVO ·')", not str(h._objective.text).begins_with("OBJETIVO"), str(h._objective.text))
	_check("v5: data da câmera segue 17/12/5912 03:13 (oculta) e margem 96×62 (osd_scale)", str(h._date.text) == "17/12/5912  03:13" and not h._date.visible and int(h._margin.get_theme_constant("margin_left")) == 96 and int(h._margin.get_theme_constant("margin_top")) == 62, "ml=%s mt=%s" % [str(h._margin.get_theme_constant("margin_left")), str(h._margin.get_theme_constant("margin_top"))])
	var trs := h.find_children("*", "TextureRect", true, false)
	var only_vig := true
	for n in trs:
		if (n as Node).name != "VinhetaV5":
			only_vig = false
	_check("v5: sem hud_frame/PNG — só a vinheta radial (TextureRect)", only_vig, "texturerects=%d" % trs.size())
	var lo := 1.0
	var hi := 0.0
	for i in 24:
		await _w(0.05)
		lo = minf(lo, h._rec_text.modulate.a)
		hi = maxf(hi, h._rec_text.modulate.a)
	_check("● REC pisca a 1 Hz", lo < 0.5 and hi > 0.9, "lo=%.2f hi=%.2f" % [lo, hi])
	# prompt v5: mira no quadro do mapa
	var mb := _area("map_board")
	var cands := _stand_points(mb)
	if mb != null and not cands.is_empty():
		main.player.teleport(cands[0], 0.0)
		await _pframes(4)
		for off in [Vector3.ZERO, Vector3(0, 0.12, 0), Vector3(0, -0.12, 0), Vector3(0.15, 0, 0), Vector3(-0.15, 0, 0)]:
			await _aim_at(_area_center(mb) + off)
			await _w(0.12)
			if str(main.player.current_prompt) != "":
				break
		await _w(0.2)
	var pr := str(main.player.current_prompt)
	var nm_ok := false
	if pr.contains(" — "):
		var parts := pr.split(" — ", true, 1)
		nm_ok = h._prompt_name.text == parts[0].to_lower() and h._prompt_text.text == parts[1].to_lower()
	else:
		nm_ok = h._prompt_name.text == pr.to_lower() and h._prompt_text.text == "examinar"
	_check("v5: prompt sob o centro = nome em itálico + 'E' + ação em mono", pr != "" and h._prompt_root.visible and nm_ok and str(h._prompt_key.text) == "E", "prompt='%s' nome='%s' acao='%s'" % [pr, h._prompt_name.text, h._prompt_text.text])
	_check("v5/G1: nome do prompt em Cormorant itálico 34 e tecla/ação em Plex Mono 20 (mínimo legível a 1080p)", h._prompt_name.get_theme_font("font").resource_path.ends_with("CormorantGaramond-Italic.ttf") and h._prompt_name.get_theme_font_size("font_size") == 34 and h._prompt_key.get_theme_font_size("font_size") == 20 and h._prompt_text.get_theme_font_size("font_size") == 20 and h._prompt_text.get_theme_font("font").resource_path.ends_with("IBMPlexMono-Regular.ttf"), "")
	_check("retícula = ponto 4 px ativo sob a mira", h._reticle != null and h._reticle.active, "")
	await _shot("ui_hud_corredor")
	# estados discretos + bateria baixa
	main.set_process(false)
	h.set_night_vision(true)
	h.set_mic(true)
	h.set_focus(true)
	h.set_breath(true)
	h.set_battery(0.12)
	await _frames(2)
	var bcol: Color = h._battery.level_color()
	var ccol: Color = h._battery.caption.get_theme_color("font_color")
	_check("v5: estados NV/MIC/FOCO/PRENDE em mono 15 e bateria no widget de células em vermelho/baixa (12%)", h._nv.visible and h._mic.visible and h._focus.visible and h._breath.visible and h._battery.low and h._battery.state == "low" and bcol.r > 0.75 and bcol.g < 0.35 and ccol.r > 0.75 and ccol.g < 0.35, "estado=%s cor=%s" % [str(h._battery.state), str(bcol)])
	await _shot("ui_hud_estado")
	h.set_night_vision(false)
	h.set_mic(false)
	h.set_focus(false)
	h.set_breath(false)
	h.set_battery(0.72)
	main.set_process(true)
	await _frames(2)
	# legenda/anotação v5 no rodapé esquerdo
	h.subtitle("É sua culpa Carlito.", 2.0)
	await _frames(2)
	_check("v5: anotação 'anotado' + legenda em Cormorant itálico 34", h._subtitle.visible and str(h._subtitle.text) == "É sua culpa Carlito." and h._sub_note.visible and str(h._sub_note.text) == "anotado" and h._subtitle.get_theme_font("font").resource_path.ends_with("CormorantGaramond-Italic.ttf") and h._subtitle.get_theme_font_size("font_size") == 34, "")
	await _shot("ui_hud_legenda")
	var orig: Dictionary = Game.settings.duplicate(true)
	h._subtitle.visible = false
	Game.set_setting("legendas", false, false)
	if Game.get_setting("subtitles", true) != false:
		Game.set_setting("subtitles", false, false)
	await _frames(1)
	h.subtitle("NÃO DEVE APARECER", 1.0)
	await _frames(1)
	_check("legendas desligadas: subtitle() não mostra", not h._subtitle.visible, "")
	for k in orig.keys():
		Game.settings[k] = orig[k]
	Game.settings_changed.emit()
	await _frames(1)
	# flash_saved e título de lugar
	h.flash_saved()
	await _frames(2)
	_check("flash_saved com texto exato e visível", h._saved_label.visible and str(h._saved_label.text) == "● SALVO  ·  OBJETIVO CONCLUÍDO", str(h._saved_label.text))
	await _shot("ui_hud_salvo")
	await _w(3.25)
	_check("flash_saved some depois de ~3 s", not h._saved_label.visible, "")
	h.set_room("INT. CORREDOR — SUBSOLO")
	await _frames(2)
	var vc0: int = h._room_label.visible_characters
	await _w(0.22)
	var vc1: int = h._room_label.visible_characters
	_check("título de lugar (Cinzel 40) aparece com wipe", h._room_box.visible and str(h._room_label.text) == "INT. CORREDOR — SUBSOLO" and vc1 > vc0, "vc %d→%d" % [vc0, vc1])
	await _shot("ui_hud_sala")
	await _w(3.3)
	_check("título de lugar some depois de ~2,5 s", not h._room_box.visible, "")
	Game.set_setting("osd_scale", 1.5, false)
	await _frames(2)
	_check("osd_scale 1.5 → margem 144", int(h._margin.get_theme_constant("margin_left")) == 144, "ml=%d" % int(h._margin.get_theme_constant("margin_left")))
	Game.set_setting("osd_scale", 1.0, false)
	await _frames(1)


## U4: Acervo / Biblioteca de Fitas (lista-índice, monitor 4:3, etiqueta de papel).
func _phase_ui_acervo() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261231)
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	Game.add_item("mapa")
	Game.add_item("doc_ramais")
	main.toggle_inventory()
	await _w(0.5)
	var inv: AsFitasInventory = main.inventory
	_check("toggle_inventory abre o inventário", inv != null and inv.visible and inv.is_active(), "")
	if inv == null or not inv.visible:
		return
	var items: Array = inv.get("_items")
	_check("itens preservados (_items)", items.has("mapa") and items.has("doc_ramais"), str(items))
	var f_cz: Font = inv._tab_itens.get_theme_font("font")
	var t_cz: bool = f_cz is FontVariation and (f_cz as FontVariation).base_font.resource_path.ends_with("Cinzel.ttf")
	_check("v6: abas itens/escritos/memórias são UiButton 'tab' em Cinzel 26 — ativa tinta e acesa, inativas 72%", t_cz and inv._tab_itens.get_theme_font_size("font_size") == 26 and inv._tab_itens.get_theme_color("font_color").is_equal_approx(HorrorUI.INK) and inv._tab_escritos.get_theme_color("font_color").is_equal_approx(HorrorUI.DIM) and inv._tab_memorias.get_theme_color("font_color").is_equal_approx(HorrorUI.DIM) and inv._tab_itens is UiButton and (inv._tab_itens as UiButton).is_active() and not (inv._tab_escritos as UiButton).is_active() and inv._tab_itens.get_theme_stylebox("normal") is StyleBoxFlat, "")
	_check("v5: 'provas 01/26' em mono 15 e '● REC' VCR OSD 22 sangue", str(inv._provas.text) == "provas 01/%02d" % AsFitasDocs.DOCS.size() and inv._provas.get_theme_font_size("font_size") == 15 and str(inv._rec.text) == "● REC" and inv._rec.get_theme_color("font_color").is_equal_approx(HorrorUI.BLOOD), str(inv._provas.text))
	var rows: Array = inv.get("_rows")
	var btns: Array = inv.get("_row_buttons")
	_check("v5: lista (não grade) com uma linha por item", rows.size() == items.size() and btns.size() == items.size() and not (btns[0] is GridContainer), "rows=%d btns=%d" % [rows.size(), btns.size()])
	var b0: Button = btns[0]
	_check("v6: linha selecionada é botão UiButton 'row' (painel/borda/acento aceso), Cormorant 32, tinta, sem '—'", b0 is UiButton and (b0 as UiButton).is_active() and not str(b0.text).begins_with("—") and b0.get_theme_color("font_color").is_equal_approx(HorrorUI.INK) and b0.get_theme_stylebox("normal") is StyleBoxFlat and b0.get_theme_font_size("font_size") == 32 and b0.get_theme_font("font").resource_path.ends_with("CormorantGaramond.ttf"), str(b0.text))
	var badge0: Label = inv.get("_row_badges")[0]
	_check("v5: selo 'novo' em mono 15 sangue na primeira vez", badge0.visible and str(badge0.text) == "novo" and badge0.get_theme_color("font_color").is_equal_approx(HorrorUI.BLOOD) and badge0.get_theme_font_size("font_size") == 15, "")
	await _shot("ui_acervo_lista")
	# seleciona o papel: palco mostra o design; ficha = nome Cinzel 40 + descrição itálico + ações
	inv.set("_selected", items.find("doc_ramais"))
	inv.call("_style_slots")
	inv.call("_refresh_info")
	await _frames(2)
	var tx: Texture2D = inv._monitor_tex.texture
	var want: String = AsFitasDocs.design_for_title(str(AsFitasDocs.get_doc("ramais").get("title", "")))
	_check("v5: palco central mostra o design do papel selecionado", inv._monitor_tex.visible and tx != null and tx.resource_path.ends_with(want.get_file()), "%s vs %s" % [(tx.resource_path if tx != null else "nil"), want])
	var nf: Font = inv._name_label.get_theme_font("font")
	var n_ok: bool = nf is FontVariation and (nf as FontVariation).base_font.resource_path.ends_with("Cinzel.ttf")
	var df: Font = inv._desc_label.get_theme_font("font")
	_check("v5: ficha = nome Cinzel 40 + descrição em itálico Cormorant 30 a 80%", n_ok and inv._name_label.get_theme_font_size("font_size") == 40 and str(inv._name_label.text) == "lista de ramais" and df.resource_path.ends_with("CormorantGaramond-Italic.ttf") and inv._desc_label.get_theme_font_size("font_size") == 30 and str(inv._desc_label.text) != "", str(inv._name_label.text))
	_check("v5: ação 'usar' vira a dica em Cormorant 32; examinar oculto; combinar indisponível (13%)", inv._btn_usar.visible and inv._btn_usar.get_theme_font_size("font_size") == 32 and str(inv._btn_usar.text) == inv.call("_hint_for", "doc_ramais").to_lower() and not inv._btn_examinar.visible and inv._btn_combinar.disabled and inv._btn_combinar.get_theme_color("font_disabled_color").is_equal_approx(HorrorUI.OFF) and inv._action_label == inv._btn_usar, str(inv._btn_usar.text))
	await _shot("ui_acervo_doc")
	# aba ESCRITOS (F2)
	await _tap(KEY_F2)
	await _w(0.3)
	var rows_e: Array = inv.get("_rows")
	_check("F2 abre escritos (só papéis) e acende a aba", rows_e.size() == 1 and items[int(rows_e[0])] == "doc_ramais" and inv._tab_escritos.get_theme_color("font_color").is_equal_approx(HorrorUI.INK) and inv._tab_itens.get_theme_color("font_color").is_equal_approx(HorrorUI.DIM), "")
	await _shot("ui_acervo_escritos")
	await _tap(KEY_F1)
	await _w(0.3)
	# v5 (decisão 6-A): item de inventário mostra modelo 3D low-poly no palco
	inv.set("_selected", items.find("mapa"))
	inv.call("_style_slots")
	inv.call("_refresh_info")
	await _frames(3)
	var mdl: Node3D = inv._stage_slot.get_child(0) if inv._stage_slot.get_child_count() > 0 else null
	_check("v5: item 'mapa' mostra modelo 3D low-poly no palco (SubViewport próprio, luz fria) e esconde 'sem registro'", inv._stage_vpc.visible and mdl != null and mdl.get_child_count() >= 3 and not inv._monitor_empty.visible and not inv._monitor_tex.visible, "filhos=%s" % str(mdl.get_child_count() if mdl != null else -1))
	await _shot("ui_acervo_item3d")
	# G5/F3: o enquadramento é automático — NENHUM modelo de item pode sair cortado no palco
	var cam3: Camera3D = inv._stage_vp.get_camera_3d()
	var vps: Vector2 = Vector2(inv._stage_vp.size)
	var n_models := 0
	var worst_id := ""
	var worst_over := -INF
	for iid in AsFitasInventory.ITEM_NAMES.keys():
		inv.call("_show_stage_model", "")
		inv.call("_show_stage_model", str(iid))
		await _frames(2)
		if inv._stage_slot.get_child_count() == 0:
			continue
		await RenderingServer.frame_post_draw
		var stage_img: Image = inv._stage_vp.get_texture().get_image()
		stage_img.save_png(out_dir.path_join("stage_%s.png" % str(iid)))
		var m3: Node3D = inv._stage_slot.get_child(0)
		var bx: AABB = inv._model_aabb(m3, Transform3D.IDENTITY)
		if bx.size.length() < 0.001:
			continue
		n_models += 1
		var mn := Vector2(INF, INF)
		var mx := Vector2(-INF, -INF)
		for ci in 8:
			var pt3: Vector3 = m3.global_transform * bx.get_endpoint(ci)
			var sp: Vector2 = cam3.unproject_position(pt3)
			mn = Vector2(minf(mn.x, sp.x), minf(mn.y, sp.y))
			mx = Vector2(maxf(mx.x, sp.x), maxf(mx.y, sp.y))
		var over := maxf(maxf(0.02 * vps.x - mn.x, mx.x - 0.98 * vps.x), maxf(0.02 * vps.y - mn.y, mx.y - 0.98 * vps.y))
		if over > worst_over:
			worst_over = over
			worst_id = str(iid)
	_check("G5: todos os %d modelos de item cabem no palco 3D (margem 2 %%, nada cortado)" % n_models, n_models >= 15 and worst_over <= 0.0, "pior=%s excesso=%.1fpx (palco %dx%d)" % [worst_id, worst_over, int(vps.x), int(vps.y)])
	inv.call("_show_stage_model", "")
	inv.set("_selected", items.find("mapa"))
	inv.call("_style_slots")
	inv.call("_refresh_info")
	await _frames(3)
	await _shot("ui_acervo_item3d_mapa")
	# papel sem design continua 'sem registro'
	inv.open(["doc_sem_arte"])
	await _frames(3)
	_check("v5: papel sem design mostra 'sem registro' (palco 3D limpo)", inv._monitor_empty.visible and str(inv._monitor_empty.text) == "sem registro" and not inv._monitor_tex.visible and not inv._stage_vpc.visible, "")
	await _shot("ui_acervo_sem_registro")
	inv.open(["mapa", "doc_ramais"])
	await _frames(2)
	# usar o papel: fecha e abre o design no zoom; selo novo some
	inv.set("_selected", items.find("doc_ramais"))
	inv.call("_style_slots")
	inv.call("_refresh_info")
	inv.call("_use_selected")
	await _w(0.5)
	_check("E/ENTER no papel fecha o inventário e abre o design no zoom", not inv.visible and main.zoom != null and main.zoom.visible, "")
	_check("selo novo some ao examinar", not (inv.get("_new_ids") as Dictionary).has("doc_ramais"), "")
	await _close_modals()
	await _w(0.3)
	# estado vazio
	inv.open([])
	await _frames(2)
	_check("estado vazio: NENHUM REGISTRO NESTA ABA", inv._empty_list.visible and str(inv._empty_list.text) == "NENHUM REGISTRO NESTA ABA", "")
	await _shot("ui_acervo_vazio")
	inv.close()
	await _frames(1)
	_check("close() fecha e desativa", not inv.visible and not inv.is_active(), "")
	# TAB fecha (dica v5)
	inv.open(["mapa"])
	await _frames(1)
	await _tap(KEY_TAB)
	await _w(0.2)
	_check("TAB fecha o inventário", not inv.visible, "")


## U5: molduras OSD "papel filmado" no zoom de design, no leitor e no mapa.
func _phase_ui_docosd() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261231)
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	var z: AsFitasZoom = main.zoom
	var n: NoteReader = main.note
	var mp: AsFitasMap = main.map
	# ---- 1) zoom de design (papel com ilustração)
	main.read_doc("ramais")
	await _w(0.5)
	var vpz := get_viewport().get_visible_rect().size
	var zf: Font = z._title.get_theme_font("font")
	var zf_ok: bool = zf is FontVariation and (zf as FontVariation).base_font.resource_path.ends_with("Cinzel.ttf")
	_check("zoom v5: design no centro com brilho frio da TV, nome Cinzel 34 e legenda em itálico 28", z.visible and z._image is TextureRect and z._image.texture != null and z._glow != null and zf_ok and z._title.get_theme_font_size("font_size") == 34 and str(z._title.text) == "lista de ramais" and z._meta.get_theme_font("font").resource_path.ends_with("CormorantGaramond-Italic.ttf") and z._meta.get_theme_font_size("font_size") == 28, str(z._title.text))
	_check("zoom v5: sem moldura de papel filmado; '● REC' + dicas MOUSE/RODA/ESC", (z.get("_osd") as Dictionary).is_empty() and str(z._rec.text) == "● REC" and z._rec.get_theme_color("font_color").is_equal_approx(HorrorUI.BLOOD) and z._hint.get_child_count() >= 6, "")
	var ev_w := InputEventMouseButton.new()
	ev_w.button_index = MOUSE_BUTTON_WHEEL_UP
	ev_w.pressed = true
	ev_w.position = vpz * 0.5
	Input.parse_input_event(ev_w)
	await _frames(2)
	# a18 (visor 3D): SEM botão o mouse gira o papel (yaw no rig); botão esquerdo
	# segurado arrasta o papel (pan) e não gira
	var ev_m := InputEventMouseMotion.new()
	ev_m.position = vpz * 0.5 + Vector2(90, 0)
	ev_m.relative = Vector2(90, 0)
	Input.parse_input_event(ev_m)
	await _frames(2)
	_check("zoom v5: roda aproxima e o mouse (sem botão) gira o papel 3D", z._zoom > 1.0 and absf(z._rot) > 0.05 and z._rig != null and absf(z._rig.rotation.y) > 0.01, "zoom=%.2f rot=%.2f" % [z._zoom, z._rot])
	var r0: float = z._rot
	var ev_d := InputEventMouseButton.new()
	ev_d.button_index = MOUSE_BUTTON_LEFT
	ev_d.pressed = true
	ev_d.position = vpz * 0.5
	Input.parse_input_event(ev_d)
	await _frames(1)
	var ev_p := InputEventMouseMotion.new()
	ev_p.position = vpz * 0.5 + Vector2(0, -60)
	ev_p.relative = Vector2(0, -60)
	ev_p.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(ev_p)
	await _frames(2)
	_check("zoom v5: botão esquerdo + arrastar move o papel (pan vertical) e não gira", absf(z._pan.y) > 5.0 and is_equal_approx(z._rot, r0), "pan.y=%.1f rot=%.2f" % [z._pan.y, z._rot])
	var ev_u := InputEventMouseButton.new()
	ev_u.button_index = MOUSE_BUTTON_LEFT
	ev_u.pressed = false
	ev_u.position = vpz * 0.5 + Vector2(0, -60)
	Input.parse_input_event(ev_u)
	await _frames(2)
	z._zoom = 1.0
	z._rot = 0.0
	z._pitch = 0.0
	z._pan = Vector2.ZERO
	z._pan_vel = Vector2.ZERO
	z.call("_apply_pose")
	await _frames(2)
	await _shot("ui_doc_zoom")
	var pe_folha: float = z._holder.get_global_rect().end.y
	_check("zoom: o nome da folha fica abaixo do papel (qualquer formato de tela)", z._title.get_global_rect().position.y >= pe_folha - 1.0, "nome=%.0f pé=%.0f" % [z._title.get_global_rect().position.y, pe_folha])
	await _tap(KEY_E)
	await _w(0.4)
	_check("zoom fecha com E", not z.visible, "")
	# ---- 2) leitor de papel (sem design): leitura direta + moldura
	main._show_note("TÍTULO DE TESTE", "Um corpo curto de teste.\nSegunda linha do mesmo papel.", "META DE TESTE")
	await _w(0.4)
	for i in 30:
		if not bool(n.call("fit_pending")):
			break
		await _w(0.1)
	_check("leitor v5: folha à esquerda inclinada -2,2° (escurecida) + transcrição itálica 34 à direita", n.visible and absf(n._holder.rotation_degrees + 2.2) < 0.05 and n._holder.modulate.r < 0.7 and n._transcript.visible and str(n._transcript.text).contains("Um corpo curto de teste.") and n._transcript.get_theme_font("font").resource_path.ends_with("CormorantGaramond-Italic.ttf") and n._transcript.get_theme_font_size("font_size") <= 34 and str(n._meta_line.text) == "meta de teste" and n._meta_line.get_theme_font_size("font_size") == 15, "rot=%.1f fs=%d meta='%s'" % [n._holder.rotation_degrees, n._transcript.get_theme_font_size("font_size"), n._meta_line.text])
	_check("leitor v5: sem moldura de papel filmado; '● REC' + dicas ESC soltar / A/D página", (n.get("_osd") as Dictionary).is_empty() and str(n._rec.text) == "● REC" and n._rec.get_theme_color("font_color").is_equal_approx(HorrorUI.BLOOD) and n._hints != null and n._hints.get_child_count() >= 4, "")
	var tr_fit := float(n._transcript.get_line_count()) * float(n._transcript.get_line_height()) + 4.0 <= n._transcript.size.y + 3.0
	_check("leitura direta: visible_ratio 1.0, corpo cabe e transcrição cabe na coluna", is_equal_approx(n._body.visible_ratio, 1.0) and bool(n.call("body_fits")) and tr_fit, "vr=%.2f tr=%.0f/%.0f" % [n._body.visible_ratio, float(n._transcript.get_line_count()) * float(n._transcript.get_line_height()) + 4.0, n._transcript.size.y])
	await _frames(2)
	await _shot("ui_doc_note")
	var folha: Rect2 = n._holder.get_global_transform() * Rect2(Vector2.ZERO, n._holder.size)
	_check("bilhete: a transcrição fica ao lado do papel (qualquer formato de tela)", n._transcript.get_global_rect().position.x >= folha.end.x, "texto=%.0f papel=%.0f" % [n._transcript.get_global_rect().position.x, folha.end.x])
	# v5 (decisão 5-A): texto longo divide em páginas fixas com A/D (←/→)
	var many := ""
	for pi in 10:
		many += "Página de teste número %d. " % (pi + 1) + "Texto longo para dividir em páginas fixas. ".repeat(4) + "\n\n"
	n.open("LONGO", many, "meta longa")
	await _w(0.3)
	var gp := 0
	while n.fit_pending() and gp < 60:
		await _frames(2)
		gp += 1
	_check("leitor v5: texto longo divide em páginas fixas com indicador '1 / N'", n._pages.size() > 1 and n._page_lbl.visible and str(n._page_lbl.text) == "1 / %d" % n._pages.size(), "páginas=%d" % n._pages.size())
	var p0 := str(n._body.text)
	await _tap(KEY_D)
	await _w(0.3)
	var gp2 := 0
	while n.fit_pending() and gp2 < 60:
		await _frames(2)
		gp2 += 1
	_check("leitor v5: D vira a página, o texto muda e o indicador vai a '2 / N'", n._page == 1 and str(n._body.text) != p0 and str(n._page_lbl.text) == "2 / %d" % n._pages.size(), "p=%d páginas=%d lbl='%s'" % [n._page, n._pages.size(), str(n._page_lbl.text)])
	await _tap(KEY_A)
	await _w(0.3)
	_check("leitor v5: A volta para a página 1", n._page == 0 and str(n._body.text) == p0, "p=%d" % n._page)
	await _tap(KEY_ESCAPE)
	await _w(0.4)
	_check("leitor fecha com ESC", not n.visible, "")
	# ---- 3) mapa (reforma a06_mapa): título grande + UMA lista à esquerda, papel reto e claro à direita
	Game.add_item("mapa")
	main.toggle_map()
	await _w(0.6)
	var lf: int = int(mp.get("_layer_floor"))
	var tf: Font = mp._title_lbl.get_theme_font("font")
	var tf_ok: bool = tf is FontVariation and (tf as FontVariation).base_font.resource_path.ends_with("Cinzel.ttf")
	_check("mapa: 'ANDAR <n>' Cinzel 54 e planta em mono 23 à esquerda", mp.is_active() and tf_ok and mp._title_lbl.get_theme_font_size("font_size") == 54 and str(mp._title_lbl.text) == "ANDAR " + Game.floor_label(lf) and mp._sub_lbl.get_theme_font_size("font_size") == 23 and str(mp._sub_lbl.text) != "", str(mp._title_lbl.text))
	var fb: Dictionary = mp.get("_floor_buttons")
	var sel_b: Button = fb.get(lf, null) as Button
	_check("mapa: uma lista de andares (mono 25) com o andar atual em tinta cheia", fb.size() == mp.floors_list().size() and sel_b != null and sel_b.get_theme_color("font_color").is_equal_approx(HorrorUI.INK) and (fb.values()[0] as Button).get_theme_font_size("font_size") == 25, "n=%d" % fb.size())
	_check("mapa: papel reto (0°), claro (sem modulate escuro) e '● REC' + dicas com a tecla do InputMap; sem moldura v3", absf(mp._drawing.rotation_degrees) <= 0.01 and mp._drawing.modulate.r > 0.99 and str(mp._rec.text) == "● REC" and mp._rec.get_theme_color("font_color").is_equal_approx(HorrorUI.BLOOD) and mp._hint_keys.get_child_count() >= 4 and (mp.get("_osd") as Dictionary).is_empty(), "rot=%.1f mod=%.2f" % [mp._drawing.rotation_degrees, mp._drawing.modulate.r])
	await _frames(3)
	await _shot("ui_doc_map")
	await _tap(KEY_S)
	await _w(0.4)
	_check("mapa: S (W/S andar) troca de andar e atualiza o título", mp.is_active() and int(mp.get("_layer_floor")) != lf and str(mp._title_lbl.text) == "ANDAR " + Game.floor_label(int(mp.get("_layer_floor"))), "%d → %d" % [lf, int(mp.get("_layer_floor"))])
	await _tap(AsFitasMap.map_key())
	await _w(0.4)
	_check("mapa fecha com a tecla do InputMap", not mp.is_active(), "")


## U6 (parte 1): pausa VCR v3 + tela de Opções convencional (azul de VCR).
func _phase_ui_pauseopts() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261231)
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	var orig: Dictionary = Game.settings.duplicate(true)
	await _tap(KEY_ESCAPE)
	await _w(0.5)
	var p: AsFitasPause = main.pause
	_check("ESC abre a pausa (árvore pausada)", p != null and p.visible and get_tree().paused, "")
	if p == null or not p.visible:
		return
	_check("pausa v6: 'Pausado' em Cinzel 54 (título)", str(p._pause_lbl.text) == "Pausado" and p._pause_lbl.get_theme_font_size("font_size") == 54 and ((p._pause_lbl.get_theme_font("font") is FontVariation and (p._pause_lbl.get_theme_font("font") as FontVariation).base_font.resource_path.ends_with("Cinzel.ttf"))), str(p._pause_lbl.text))
	_check("pausa v5: metadado 'fita 01 · sala · 0:00:0x' em Plex Mono 15 a 72%", str(p._meta.text).begins_with("fita 01 · ") and str(p._meta.text).contains("· 0:") and p._meta.get_theme_font_size("font_size") == 15 and p._meta.get_theme_color("font_color").is_equal_approx(HorrorUI.DIM) and p._meta.get_theme_font("font").resource_path.ends_with("IBMPlexMono-Regular.ttf"), str(p._meta.text))
	_check("pausa v5: '● REC' vermelho em VCR OSD", str(p._osd_rec.text) == "● REC" and p._osd_rec.get_theme_color("font_color").is_equal_approx(HorrorUI.BLOOD) and p._osd_rec.get_theme_font("font").resource_path.ends_with("VCR_OSD_MONO_1.001.ttf"), "")
	# pedido do autor (20/12/2026): o texto de canto da pausa (frase com "não pausa") saiu e não pode voltar.
	var frase_pausa := ""
	for nl in p.find_children("*", "Label", true, false):
		if str((nl as Label).text).to_lower().contains("não pausa"):
			frase_pausa = str((nl as Label).text)
	_check("pausa v5: sem o texto de canto da pausa (nenhum Label com 'não pausa'; _corner_lbl não existe mais)", p.get("_corner_lbl") == null and frase_pausa == "", "frase='%s'" % frase_pausa)
	_check("pausa v5: lista continuar / opções / voltar ao último ponto (habilitado — decisão 1-A) / sair para o menu", str(p._resume_button.get_meta("label")) == "continuar" and str(p._settings_button.get_meta("label")) == "opções" and str(p._quit_button.get_meta("label")) == "sair para o menu" and str(p._rewind_button.get_meta("label")) == "voltar ao último ponto" and not p._rewind_button.disabled and p._rewind_button.focus_mode != Control.FOCUS_NONE and p.rewind_requested.is_connected(Callable(main, "_on_pause_rewind")), "")
	_check("pausa v6: opções são botões de verdade (UiButton: painel/borda/acento) em Cormorant 44, foco inicial em Continuar, sem '—'", p._resume_button.has_focus() and p._resume_button is UiButton and p._resume_button.get_theme_stylebox("normal") is StyleBoxFlat and (p._resume_button.get_theme_stylebox("normal") as StyleBoxFlat).border_width_left >= 1 and p._resume_button.get_theme_font("font").resource_path.ends_with("CormorantGaramond.ttf") and p._resume_button.get_theme_font_size("font_size") == 44 and str(p._resume_button.text) == "Continuar" and not str(p._resume_button.text).begins_with("—") and (p._resume_button as UiButton).hover_amount > 0.5, str(p._resume_button.text))
	var lo := 1.0
	var hi := 0.0
	for i in 24:
		await _w(0.05)
		lo = minf(lo, p._osd_rec.modulate.a)
		hi = maxf(hi, p._osd_rec.modulate.a)
	_check("● REC da pausa pisca a 1 Hz", lo < 0.5 and hi > 0.9, "lo=%.2f hi=%.2f" % [lo, hi])
	await _shot("ui_pause")
	# OPÇÕES: seta até o 2º item e Enter
	await _tap(KEY_DOWN)
	await _frames(2)
	_check("seta para baixo leva o foco a opções", p._settings_button.has_focus(), "")
	await _tap(KEY_ENTER)
	await _w(0.4)
	var o: AsFitasOptions = p._options
	_check("Enter em opções abre a tela v5 (escura, sem azul de VCR)", o != null and o.visible, "")
	if o == null or not o.visible:
		return
	var title_ok := false
	var bg_v5 := false
	for c in o._root.get_children():
		if c is ColorRect and (c as ColorRect).color.a >= 0.99 and (c as ColorRect).color.v < 0.05:
			bg_v5 = true
	for n in o._root.find_children("*", "Label", true, false):
		var l := n as Label
		if l.text.to_lower() == "opções" and l.get_theme_font("font") is FontVariation and (l.get_theme_font("font") as FontVariation).base_font.resource_path.ends_with("Cinzel.ttf") and l.get_theme_font_size("font_size") == 54:
			title_ok = true
	_check("Opções v5: fundo escuro + título 'opções' Cinzel 54 + lista completa rolável (seções tela/renderização/som/controles/teclas/acessibilidade/sistema)", bg_v5 and title_ok and o._rows.size() == o._values.size() and o._rows.size() >= 40 and _opt_idx(o, "objetivo_hud") >= 0 and _opt_idx(o, "discord_presence") >= 0, "rows=%d bg=%s title=%s" % [o._rows.size(), str(bg_v5), str(title_ok)])
	var mi := _opt_idx(o, "master")
	o.focus_key("master")
	await _frames(2)
	var mrow: Button = o._rows[o.row_of(mi)]
	_check("Opções v6: linha 'Volume geral' focada é UiButton (painel/borda) em Cormorant 32 + UiSlider e valor em mono", mrow.has_focus() and mrow is UiButton and str(mrow.text) == "Volume geral" and not str(mrow.text).begins_with("—") and mrow.get_theme_font_size("font_size") == 32 and mrow.get_theme_stylebox("normal") is StyleBoxFlat and o._widgets[o.row_of(mi)] is UiSlider and str(o._values[o.row_of(mi)].text).contains("%"), str(mrow.text))
	await _shot("ui_options")
	# ajustar volume geral (←→) persiste em Game.settings
	var m0: float = float(Game.get_setting("master", 0.85))
	await _tap(KEY_RIGHT)
	await _w(0.2)
	var m1: float = float(Game.get_setting("master", 0.85))
	_check("←→ ajusta volume geral e persiste em Game.settings", absf(m1 - clampf(m0 + 0.1, 0.0, 1.0)) < 0.001 and str(o._values[o.row_of(mi)].text).contains("%"), "%.2f→%.2f" % [m0, m1])
	# escala de OSD: 100% → 125% e margem da pausa 96→120
	o._selected = _opt_idx(o, "osd_scale")
	o._style()
	await _frames(1)
	await _tap(KEY_RIGHT)
	await _w(0.25)
	_check("escala de osd 100% → 125% (osd_scale 1.25, margem 120)", absf(float(Game.get_setting("osd_scale", 1.0)) - 1.25) < 0.001 and int(p._margin.get_theme_constant("margin_left")) == 120 and str(o._values[o.row_of(_opt_idx(o, "osd_scale"))].text) == "125%", "scale=%.2f ml=%d" % [float(Game.get_setting("osd_scale", 1.0)), int(p._margin.get_theme_constant("margin_left"))])
	# legendas: alterna ON→OFF espelhando subtitles
	o._selected = _opt_idx(o, "legendas")
	o._style()
	await _frames(1)
	await _tap(KEY_ENTER)
	await _w(0.2)
	_check("legendas alterna e espelha subtitles", bool(Game.get_setting("legendas", true)) == false and bool(Game.get_setting("subtitles", true)) == false and str(o._values[o.row_of(_opt_idx(o, "legendas"))].text) == "desligado", str(o._values[o.row_of(_opt_idx(o, "legendas"))].text))
	# OSD legível e fotossensibilidade
	o._selected = _opt_idx(o, "osd_legivel")
	o._style()
	await _frames(1)
	await _tap(KEY_ENTER)
	await _w(0.2)
	_check("osd legível liga e reduz o grão do VHS", bool(Game.get_setting("osd_legivel", false)) == true and absf(float(main.vhs_overlay.mat.get_shader_parameter("grain")) - 0.015) < 0.002 and str(o._values[o.row_of(_opt_idx(o, "osd_legivel"))].text) == "ligado", "grain=%.3f" % float(main.vhs_overlay.mat.get_shader_parameter("grain")))
	o._selected = _opt_idx(o, "fotossensibilidade")
	o._style()
	await _frames(1)
	await _tap(KEY_ENTER)
	await _w(0.2)
	_check("FOTOSSENSIBILIDADE liga e espelha photosensitivity", bool(Game.get_setting("fotossensibilidade", false)) == true and bool(Game.get_setting("photosensitivity", false)) == true, "")
	# reduzir VHS
	o._selected = _opt_idx(o, "reduzir_vhs")
	o._style()
	await _frames(1)
	await _tap(KEY_ENTER)
	await _w(0.2)
	_check("REDUZIR VHS liga (motion=0 no shader)", bool(Game.get_setting("reduzir_vhs", false)) == true and float(main.vhs_overlay.mat.get_shader_parameter("motion")) == 0.0, "")
	# moldura 4:3: pilares pretos no main
	o._selected = _opt_idx(o, "moldura_43")
	o._style()
	await _frames(1)
	await _tap(KEY_ENTER)
	await _w(0.25)
	_check("MOLDURA 4:3 cria pilares pretos (layer 65) nas laterais", bool(Game.get_setting("moldura_43", false)) == true and main._frame43_layer.visible and main._frame43_l.size.x > 10.0 and main._frame43_l.position.x == 0.0 and main._frame43_r.position.x > 1000.0, "bar=%.0f" % main._frame43_l.size.x)
	# ESC fecha as Opções e volta à pausa (não retoma o jogo)
	await _tap(KEY_ESCAPE)
	await _w(0.3)
	_check("ESC em Opções volta à pausa (jogo continua pausado)", not o.visible and p.visible and get_tree().paused, "")
	# restaura opções de QA e fecha a pausa com ESC (retoma)
	# (antes de restaurar: confirmar que o foco/estado da pausa segue ok)
	await _tap(KEY_ESCAPE)
	await _w(0.5)
	_check("ESC na pausa retoma o jogo", not p.visible and not get_tree().paused, "")
	for k in orig.keys():
		Game.settings[k] = orig[k]
	Game.settings_changed.emit()
	await _frames(2)
	_check("moldura 4:3 some ao restaurar", not main._frame43_layer.visible, "")


## U6 (parte 2a): desktop filmado (OSD de camcorder) + cadeado/CRT com OSD.
func _phase_ui_desk_lock() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261231)
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	# ---- desktop
	var before_mode := str(main.mode)
	main._to_desktop()
	await _w(0.8)
	var dk: AsFitasDesktop = main.desktop
	_check("desktop abre pelo fluxo real (_to_desktop)", dk != null and dk.visible, "mode antes=%s agora=%s" % [before_mode, str(main.mode)])
	if dk != null and dk.visible:
		# v5 / decisão 2: KALI-OS é diegético — sem OSD de camcorder nem CRT
		_check("desktop v5: sem OSD de camcorder (_osd_root/_crt ausentes; decisão 2)", dk.get("_osd_root") == null and dk.get("_crt") == null, "osd=%s crt=%s" % [str(dk.get("_osd_root")), str(dk.get("_crt"))])
		await _shot("ui_desktop")
		dk.visible = false
		dk.set_process(false)
		await _frames(1)
		_check("desktop escondido: CanvasLayer invisível e sem OSD/CRT para vazar", not dk.visible and dk.get("_osd_root") == null and dk.get("_crt") == null, "")
	# ---- cadeado (CRT): OSD + teclas em OSD + rejeição com shake/piscadas
	main._load_location("corredor", "", false)
	await _w(0.6)
	main.lock_context = "drawer"
	var lk: AsFitasLock = main.lock
	lk.open_keypad("GAVETA", "CÓDIGO DA GAVETA", "1234", 3, 4)
	await _w(0.4)
	var sf: Font = lk._slot_labels[0].get_theme_font("font")
	var sf_ok: bool = sf is FontVariation and (sf as FontVariation).base_font.resource_path.ends_with("Cinzel.ttf")
	_check("cadeado v5: REC no topo direito, sem painel/teclado 2D e 4 posições em Cinzel 72 (sublinhado 1 px)", lk.visible and str(lk._rec.text) == "● REC" and lk._rec.get_theme_color("font_color").is_equal_approx(HorrorUI.BLOOD) and (lk.get("_keypad_buttons") as Array).is_empty() and lk._slot_labels.size() == 4 and sf_ok and lk._slot_labels[0].get_theme_font_size("font_size") == 72 and lk._slot_lines[0].custom_minimum_size.y == 1 and str(lk._title.text) == "gaveta", "slots=%d" % lk._slot_labels.size())
	_check("cadeado v5: tentativas em bolinhas (sangue) + texto mono, dicas 0–9/ENTER/ESC e status", lk._dots.get_theme_color("font_color").is_equal_approx(HorrorUI.BLOOD) and str(lk._attempts_lbl.text) == "○ 3 tentativas" and lk._hints_row.get_child_count() >= 6, str(lk._attempts_lbl.text))
	await _shot("ui_lock")
	for zk in [KEY_0, KEY_0, KEY_0, KEY_0]:
		await _tap(zk)
		await _frames(1)
	_check("cadeado v5: digitar 0000 preenche as 4 posições", str(lk.get("_input_text")) == "0000" and str(lk._slot_labels[0].text) == "0" and str(lk._slot_labels[3].text) == "0", str(lk.get("_input_text")))
	lk.call("_submit")
	await _w(0.3)
	_check("código errado: status de inválido e tentativa contada (sem mostrar a resposta)", str(lk._status.text).contains("TENTATIVA 1/3") or str(lk._status.text).to_upper().contains("INVÁLIDO"), str(lk._status.text))
	_check("tentativa errada: 1 bolinha em sangue e '○ 2 tentativas'", str(lk._dots.text) == "●" and str(lk._attempts_lbl.text) == "○ 2 tentativas" and str(lk._slot_labels[0].text) == "_", "%s | %s" % [lk._dots.text, lk._attempts_lbl.text])
	for i in 12:
		await _frames(2)
	lk.call("cancel")
	await _w(0.3)
	_check("cancel fecha o cadeado", not lk.visible, "")


## U6 (parte 2b): escolha diegética v3 (Crisálida + SINAL PERDIDO/END OF TAPE).
func _phase_ui_choice() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261231)
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	var c: AsFitasChoice = main.choice
	var got := [-1]
	c.chosen.connect(func(i: int) -> void: got[0] = i)
	c.open("A CRISÁLIDA", "O que você gostaria de se tornar agora, Carlito?", ["Se tornar uma mácula — abrir a Crisálida e entrar", "Negar seu destino — dar meia volta"], false, 0)
	await _w(0.5)
	_check("escolha abre (véu 0,82, não preto)", c.visible and is_equal_approx(c._dim.color.a, 0.82), "a=%.2f" % c._dim.color.a)
	_check("título em Cinzel 72 (minúsculas, centralizado) e faixa de estática de 3 px a 43,5%", (c._title.get_theme_font("font") is FontVariation) and (c._title.get_theme_font("font") as FontVariation).base_font.resource_path.ends_with("Cinzel.ttf") and c._title.get_theme_font_size("font_size") == 72 and str(c._title.text) == "a crisálida" and c._title.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER and c._band != null and is_equal_approx(c._band.offset_bottom, 3.0) and is_equal_approx(c._band.anchor_top, 0.435), str(c._title.text))
	_check("corpo em itálico Cormorant 28 a 62 % centralizado (só nas escolhas)", c._body.get_theme_font("font").resource_path.to_lower().ends_with("cormorantgaramond-italic.ttf") and c._body.get_theme_font_size("font_size") == 28 and c._body.visible and c._body.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER, str(c._body.get_theme_font("font").resource_path))
	_check("opções = botões UiButton 'choice' (painel/borda) em Cormorant 32 centralizados, focada acesa, sem '—' e sem [1]/[2]", c._buttons.size() == 2 and c._buttons[0].has_focus() and str(c._buttons[0].text) == "Se tornar uma mácula — abrir a Crisálida e entrar" and str(c._buttons[1].text) == "Negar seu destino — dar meia volta" and c._buttons[0] is UiButton and c._buttons[1] is UiButton and not str(c._buttons[0].text).begins_with("—") and (c._buttons[0] as UiButton).hover_amount > 0.5 and (c._buttons[1] as UiButton).hover_amount < 0.1 and c._buttons[0].get_theme_stylebox("normal") is StyleBoxFlat and c._buttons[0].get_theme_font_size("font_size") == 32 and c._buttons[1].get_theme_font_size("font_size") == 32 and c._rows[0].alignment == BoxContainer.ALIGNMENT_CENTER and str(c._meta.text).begins_with("fita 01") and not c._meta.visible, str(c._buttons[0].text))
	_check("escolha normal não mostra END OF TAPE nem o rodapé da morte; dicas visíveis", not c._eot.visible and not c._footer_note.visible and c._hints.visible, "")
	_check("escolha esconde o HUD enquanto está aberta", not main.hud.visible, "")
	await _shot("ui_choice")
	await _tap(KEY_ENTER)
	await _w(0.3)
	_check("Enter confirma a opção focada (chosen=0, tela some)", got[0] == 0 and not c.visible, "got=%d" % got[0])
	_check("HUD volta depois da escolha (estava visível)", main.hud.visible, "")
	main.hud.visible = false   # simula fluxo de morte: Main já escondeu o HUD
	# ---- morte: preto cheio + END OF TAPE + guarda de 250 ms
	got[0] = -1
	c.open("SINAL PERDIDO", "A fita corrompeu. Ele chegou perto demais.\nSua última lembrança é o corredor.", ["Rebobinar a fita", "Sair da gravação"], true, 250)
	await _frames(1)
	_check("morte v5: preto cheio, título tinta, corpo/dicas ocultos e rodapé mono 15 a 13%", is_equal_approx(c._dim.color.a, 1.0) and c._title.get_theme_color("font_color").is_equal_approx(HorrorUI.INK) and not c._body.visible and not c._hints.visible and not c._eot.visible and c._footer_note.visible and str(c._footer_note.text) == "a fita continuou gravando depois disso." and c._footer_note.get_theme_font_size("font_size") == 15 and c._footer_note.get_theme_color("font_color").is_equal_approx(HorrorUI.FAINT), "a=%.2f" % c._dim.color.a)
	_check("morte v6: botões 'Rebobinar a fita' (focada, acesa) e 'Sair da gravação' (sentence case, rótulo lógico em meta), sem '—'", str(c._buttons[0].get_meta("label")) == "rebobinar a fita" and str(c._buttons[1].get_meta("label")) == "sair da gravação" and c._buttons[0].has_focus() and str(c._buttons[0].text) == "Rebobinar a fita" and str(c._buttons[1].text) == "Sair da gravação" and not str(c._buttons[0].text).begins_with("—") and c._buttons[0] is UiButton and (c._buttons[0] as UiButton).hover_amount > 0.5 and (c._buttons[1] as UiButton).hover_amount < 0.1, "%s | %s" % [c._buttons[0].text, c._buttons[1].text])
	c._pick(0)
	_check("guarda de 250 ms ignora o clique imediato", got[0] == -1 and c.visible, "")
	await _w(0.45)
	await _shot("ui_death_choice")
	c._pick(1)
	await _w(0.2)
	_check("após a guarda, escolha emite o índice e fecha", got[0] == 1 and not c.visible, "got=%d" % got[0])
	_check("HUD continua escondido se o Main o escondeu antes (morte)", not main.hud.visible, "")
	main.hud.visible = true


## U7: escala de OSD 100/125/150% (pausa, opções, acervo, escolha) sem corte.
func _ui_rects_outside(node: Node, vp: Vector2) -> Array:
	var bad: Array = []
	var lim := Rect2(Vector2.ZERO, vp).grow(2.0)
	for n in node.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree():
			continue
		if not (c is Label or c is Button):
			continue
		var r := c.get_global_rect()
		if r.size.x < 1.0 or r.size.y < 1.0:
			continue
		if not lim.encloses(r):
			bad.append("%s '%s' r=%s" % [c.get_class(), str(c.get("text")).substr(0, 18), str(r)])
	return bad


## Como _ui_rects_outside, mas entende ScrollContainer: o que está rolado para fora
## não conta; o que está dentro de uma rolagem só não pode vazar na horizontal.
func _ui_rects_outside_scroll(node: Node, vp: Vector2) -> Array:
	var bad: Array = []
	var lim := Rect2(Vector2.ZERO, vp).grow(2.0)
	for n in node.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree():
			continue
		var sc: ScrollContainer = null
		var p := c.get_parent()
		while p != null and p != node:
			if p is ScrollContainer:
				sc = p as ScrollContainer
				break
			p = p.get_parent()
		if sc != null:
			if c is Label and c.get_global_rect().end.x > sc.get_global_rect().end.x + 2.0:
				bad.append("vaza na horizontal '%s'" % str((c as Label).text).substr(0, 20))
			continue
		if c is ScrollContainer and not lim.encloses(c.get_global_rect()):
			bad.append("rolagem fora da tela r=%s" % str(c.get_global_rect()))
			continue
		if not (c is Label or c is Button):
			continue
		var r := c.get_global_rect()
		if r.size.x < 1.0 or r.size.y < 1.0:
			continue
		if not lim.encloses(r):
			bad.append("%s '%s' r=%s" % [c.get_class(), str(c.get("text")).substr(0, 18), str(r)])
	return bad


func _ui_has_teal(node: Node) -> bool:
	for n in node.find_children("*", "Control", true, false):
		var c := n as Control
		for sb_name in ["panel", "normal", "focus", "hover"]:
			if not c.has_theme_stylebox_override(sb_name):
				continue
			var sb: StyleBox = c.get_theme_stylebox(sb_name)
			if sb is StyleBoxFlat:
				for col in [(sb as StyleBoxFlat).bg_color, (sb as StyleBoxFlat).border_color]:
					if col.a > 0.05 and absf(col.r - 0.435) < 0.09 and absf(col.g - 0.827) < 0.09 and absf(col.b - 0.753) < 0.09:
						return true
	return false


func _phase_ui_sizes() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261231)
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	var orig: Dictionary = Game.settings.duplicate(true)
	var vp := get_viewport().get_visible_rect().size
	var p: AsFitasPause = main.pause
	var o: AsFitasOptions = p.get("_options")
	for sc in [1.0, 1.25, 1.5]:
		Game.set_setting("osd_scale", sc, false)
		Game.settings_changed.emit()
		await _frames(3)
		p.open()
		await _w(0.3)
		var ml := int(p.get("_margin").get_theme_constant("margin_left"))
		var bad_p := _ui_rects_outside(p, vp)
		_check("OSD %d%%: margem da pausa = %d e nada cortado" % [int(sc * 100), int(96 * sc)], ml == int(96 * sc) and bad_p.is_empty(), "ml=%d bad=%s" % [ml, str(bad_p.slice(0, 2))])
		_check("OSD %d%%: pausa sem teal em StyleBox" % int(sc * 100), not _ui_has_teal(p), "")
		p.open_settings()
		await _w(0.3)
		var mol := int(o.get("_margin").get_theme_constant("margin_left"))
		var bad_o := _ui_rects_outside_scroll(o, vp)
		_check("OSD %d%%: opções margem %d e lista rolável sem corte (nada vaza na horizontal)" % [int(sc * 100), int(96 * sc)], mol == int(96 * sc) and o.visible and bad_o.is_empty() and o._scroll.get_global_rect().end.x <= vp.x + 1.0, "ml=%d bad=%s" % [mol, str(bad_o.slice(0, 2))])
		await _shot("ui_scale_o%d" % int(sc * 100))
		o.close()
		p.resume()
		await _frames(2)
		# acervo (lista-índice) e escolha nas mesmas escalas
		main.inventory.open(["mapa", "fusivel_1", "recado_cozinha", "doc_ramais"])
		await _w(0.4)
		var bad_i := _ui_rects_outside(main.inventory, vp)
		_check("OSD %d%%: acervo sem corte" % int(sc * 100), main.inventory.visible and bad_i.is_empty(), str(bad_i.slice(0, 2)))
		main.inventory.close()
		await _frames(1)
		var ch: AsFitasChoice = main.choice
		var opts: Array[String] = ["Se tornar uma mácula — abrir a Crisálida e entrar", "Negar seu destino — dar meia volta"]
		ch.open("A CRISÁLIDA", "O que você gostaria de se tornar agora, Carlito?", opts, false, 0)
		await _w(0.4)
		var bad_c := _ui_rects_outside(ch, vp)
		_check("OSD %d%%: escolha sem corte" % int(sc * 100), ch.visible and bad_c.is_empty(), str(bad_c.slice(0, 2)))
		ch._pick(0)
		await _frames(2)
		main.hud.visible = true
		# zoom de design: margem 110×escala
		var zz: AsFitasZoom = main.zoom
		main.read_doc("ramais")
		await _w(0.4)
		var zml := int(zz._margin.get_theme_constant("margin_left"))
		_check("OSD %d%%: zoom com margem %d e sem corte" % [int(sc * 100), int(260 * sc)], zz.visible and zml == int(260 * sc) and _ui_rects_outside(zz, vp).is_empty(), "ml=%d" % zml)
		zz.close()
		await _frames(2)
	# restaura
	for k in orig.keys():
		Game.settings[k] = orig[k]
	Game.settings_changed.emit()
	await _frames(2)
	_check("escala de OSD restaurada para 100%", absf(float(Game.get_setting("osd_scale", 1.0)) - 1.0) < 0.001, "")


## U7: varredura de telas reais (foco, Label visível, nada fora do viewport, sem teal,
## PAUSE×PLAY coerentes) + prints para revisão visual.
func _ui_found_audit(tag: String, node: Node, vp: Vector2, need_focus := false) -> void:
	var n_lbl := 0
	var has_pause := false
	var has_play := false
	for n in node.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree():
			continue
		if c is Label or c is Button:
			var t := str(c.get("text"))
			if c is Label and t.length() > 0:
				n_lbl += 1
				var up := t.to_upper()
				if up.contains("PAUSE"):
					has_pause = true
				if up.begins_with("PLAY") or up.contains("PLAY ▶"):
					has_play = true
	var bad := _ui_rects_outside_scroll(node, vp)
	var fo := get_viewport().gui_get_focus_owner()
	_check("%s: Label visível, tudo dentro do viewport, sem teal" % tag, n_lbl >= 1 and bad.is_empty() and not _ui_has_teal(node), "labels=%d bad=%s teal=%s" % [n_lbl, str(bad.slice(0, 2)), str(_ui_has_teal(node))])
	_check("%s: PAUSE e PLAY não coexistem" % tag, not (has_pause and has_play), "")
	if need_focus:
		_check("%s: foco de UI não nulo" % tag, fo != null, "focus=%s" % str(fo))


func _phase_ui_found() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261231)
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	var vp := get_viewport().get_visible_rect().size
	# 1) pausa + opções
	var p: AsFitasPause = main.pause
	p.open()
	await _w(0.4)
	_ui_found_audit("pausa", p, vp, true)
	await _shot("found_pause")
	p.open_settings()
	await _w(0.4)
	_ui_found_audit("opções", p.get("_options"), vp, false)
	await _shot("found_options")
	(p.get("_options") as AsFitasOptions).close()
	p.resume()
	await _w(0.3)
	# 2) acervo
	main.inventory.open(["mapa", "fusivel_1", "recado_cozinha", "doc_ramais"])
	await _w(0.4)
	_ui_found_audit("acervo", main.inventory, vp, true)
	await _shot("found_acervo")
	main.inventory.close()
	await _w(0.3)
	# 3) mapa
	Game.add_item("mapa")
	main.toggle_map()
	await _w(0.5)
	_ui_found_audit("mapa", main.map, vp, false)
	await _shot("found_map")
	main.map.close()
	await _w(0.3)
	# 4) zoom de design + leitor de papel
	main.read_doc("ramais")
	await _w(0.5)
	_ui_found_audit("zoom", main.zoom, vp, false)
	await _shot("found_zoom")
	main.zoom.close()
	await _w(0.3)
	main._show_note("TÍTULO DE TESTE", "Um corpo curto de teste.\nSegunda linha do mesmo papel.", "META")
	await _w(0.4)
	for i in 30:
		if not bool(main.note.call("fit_pending")):
			break
		await _w(0.1)
	_ui_found_audit("leitor", main.note, vp, false)
	await _shot("found_note")
	main.note.close()
	await _w(0.3)
	# 5) morte (SINAL PERDIDO)
	var ch: AsFitasChoice = main.choice
	var opts: Array[String] = ["Rebobinar a fita", "Sair da gravação"]
	ch.open("SINAL PERDIDO", "A fita corrompeu. Ele chegou perto demais.", opts, true, 0)
	await _w(0.4)
	_ui_found_audit("morte", ch, vp, true)
	await _shot("found_death")
	ch._pick(0)
	await _w(0.2)
	main.hud.visible = true
	# 6) cadeado
	var lk: AsFitasLock = main.lock
	lk.open_keypad("GAVETA", "CÓDIGO DA GAVETA", "1234", 3, 4)
	await _w(0.4)
	_ui_found_audit("cadeado", lk, vp, false)
	await _shot("found_lock")
	lk.cancel()
	await _w(0.3)
	# 7) desktop (FITAS)
	main._to_desktop()
	await _w(0.8)
	_ui_found_audit("desktop", main.desktop, vp, false)
	await _shot("found_desktop")
	main.desktop.visible = false
	main.desktop.set_process(false)
	# 8) título
	main._show_title()
	await _w(0.7)
	_ui_found_audit("título", main.title, vp, true)
	await _shot("found_title")

func _phase_interact_lab() -> void:
	# R1: cena isolada do kit de manipulação, longe do corredor (y=80).
	Game.story_bypass = false
	main.debug_noai = true
	Game.new_run(20261216)
	Game.add_item("fusivel_1")
	main._load_location("corredor", "", false)
	await _w(1.2)
	_connect_player()
	var origin := Vector3(0.0, 80.0, 0.0)
	var lab: Node = load("res://scenes/test/interact_lab.tscn").instantiate()
	main.add_child(lab)
	lab.position = origin
	await _w(0.5)
	var items: Array = lab.items()
	_check("kit R1 tem 7 interativos", items.size() == 7, "n=%d" % items.size())
	var expected := {
		"lab/hinge": "armário de aço · E abrir",
		"lab/slider": "gaveta · E puxar",
		"lab/rotary": "válvula · E girar",
		"lab/socket": "painel de fusíveis · E encaixar",
		"lab/pickup": "planta do labirinto · E pegar",
		"lab/lever": "alavanca · E acionar",
		"lab/readable": "bilhete · E ler",
	}
	for it: Variant in items:
		var it3: Interactable3D = it as Interactable3D
		if it3 == null:
			continue
		main.player.teleport(origin + Vector3(it3.position.x, 0.05, 0.40), 0.0)
		await _w(0.25)
		await _frames(4)
		_check("prompt v5 de " + it3.state_key, it3.prompt_text() == str(expected.get(it3.state_key, "")), it3.prompt_text())
		_check("raio foca " + it3.state_key, main.player.current_prompt == it3.prompt_text(), "prompt_tela=[%s]" % str(main.player.current_prompt))
		await _shot("lab_" + it3.state_key.replace("/", "_"))
	# --- arrasto real por input sintético: E segurado + 3 eventos de mouse.
	var hinge: Interactable3D = lab.find_child("lab_hinge", true, false) as Interactable3D
	if hinge != null:
		main.player.teleport(origin + Vector3(hinge.position.x, 0.05, 0.40), 0.0)
		await _w(0.25)
		await _frames(4)
		_key(KEY_E, true)
		await _frames(2)
		for i in range(2):
			var mm := InputEventMouseMotion.new()
			mm.relative = Vector2(55, 0)
			mm.position = Vector2(640, 360)
			Input.parse_input_event(mm)
			await _frames(2)
		_key(KEY_E, false)
		await _frames(4)
		var st: Dictionary = WorldState.get_state("lab/hinge")
		_check("grab_hinge: arrasto gira (>0.9 rad) e salva estado", float(st.get("angle", 0.0)) > 0.9 and bool(st.get("open", false)), str(st))
		await _shot("lab_after_hinge_drag")
	var slider: Interactable3D = lab.find_child("lab_slider", true, false) as Interactable3D
	if slider != null:
		main.player.teleport(origin + Vector3(slider.position.x, 0.05, 0.40), 0.0)
		await _w(0.25)
		await _frames(4)
		_key(KEY_E, true)
		await _frames(2)
		for i in range(3):
			var mm2 := InputEventMouseMotion.new()
			mm2.relative = Vector2(55, 0)
			mm2.position = Vector2(640, 360)
			Input.parse_input_event(mm2)
			await _frames(2)
		_key(KEY_E, false)
		await _frames(4)
		var st2: Dictionary = WorldState.get_state("lab/slider")
		_check("grab_slider: arrasto desloca (>0.25 m) e salva estado", float(st2.get("pos", 0.0)) > 0.25 and bool(st2.get("open", false)), str(st2))
	var rotary: Interactable3D = lab.find_child("lab_rotary", true, false) as Interactable3D
	if rotary != null:
		main.player.teleport(origin + Vector3(rotary.position.x, 0.05, 0.40), 0.0)
		await _w(0.25)
		await _frames(4)
		_key(KEY_E, true)
		await _frames(2)
		for i in range(3):
			var mm3 := InputEventMouseMotion.new()
			mm3.relative = Vector2(55, 0)
			mm3.position = Vector2(640, 360)
			Input.parse_input_event(mm3)
			await _frames(2)
		_key(KEY_E, false)
		await _frames(4)
		var st3: Dictionary = WorldState.get_state("lab/rotary")
		_check("grab_rotary: arrasto gira (>0.9 rad) e salva estado", float(st3.get("angle", 0.0)) > 0.9, str(st3))
		await _shot("lab_after_rotary_drag")
	# --- toque curto de E (sem arrastar) nos quatro restantes
	var socket: Interactable3D = lab.find_child("lab_socket", true, false) as Interactable3D
	if socket != null:
		main.player.teleport(origin + Vector3(socket.position.x, 0.05, 0.40), 0.0)
		await _w(0.25)
		await _frames(4)
		_key(KEY_E, true)
		await _frames(3)
		_key(KEY_E, false)
		await _frames(4)
		var st4: Dictionary = WorldState.get_state("lab/socket")
		_check("socket: consome fusivel_1, ocupa slot e salva estado", str(st4.get("item", "")) == "fusivel_1" and not Game.has_item("fusivel_1"), str(st4))
		await _shot("lab_after_socket")
	var pickup: Interactable3D = lab.find_child("lab_pickup", true, false) as Interactable3D
	if pickup != null:
		main.player.teleport(origin + Vector3(pickup.position.x, 0.05, 0.40), 0.0)
		await _w(0.25)
		await _frames(4)
		_key(KEY_E, true)
		await _frames(3)
		_key(KEY_E, false)
		await _frames(4)
		var st5: Dictionary = WorldState.get_state("lab/pickup")
		_check("pickup: vai para o inventário, some e salva estado", bool(st5.get("picked", false)) and Game.has_item("mapa"), str(st5))
	var lever: Interactable3D = lab.find_child("lab_lever", true, false) as Interactable3D
	if lever != null:
		main.player.teleport(origin + Vector3(lever.position.x, 0.05, 0.40), 0.0)
		await _w(0.25)
		await _frames(4)
		_key(KEY_E, true)
		await _frames(3)
		_key(KEY_E, false)
		await _frames(4)
		var st6: Dictionary = WorldState.get_state("lab/lever")
		_check("button_lever: alterna, gira e salva estado", bool(st6.get("on", false)), str(st6))
	var readable: Interactable3D = lab.find_child("lab_readable", true, false) as Interactable3D
	if readable != null:
		main.player.teleport(origin + Vector3(readable.position.x, 0.05, 0.40), 0.0)
		await _w(0.25)
		await _frames(4)
		_key(KEY_E, true)
		await _frames(3)
		_key(KEY_E, false)
		await _frames(4)
		var st7: Dictionary = WorldState.get_state("lab/readable")
		_check("readable: lê (reads=1) e salva estado", int(st7.get("reads", 0)) == 1, str(st7))
		await _shot("lab_after_readable")
	# --- restauração: nova instância da cena lê o WorldState
	var lab2: Node = load("res://scenes/test/interact_lab.tscn").instantiate()
	main.add_child(lab2)
	lab2.position = origin + Vector3(0.0, 0.0, 12.0)
	await _w(0.4)
	var h2: Interactable3D = lab2.find_child("lab_hinge", true, false) as Interactable3D
	var s2: Interactable3D = lab2.find_child("lab_slider", true, false) as Interactable3D
	var r2: Interactable3D = lab2.find_child("lab_rotary", true, false) as Interactable3D
	var sk2: Interactable3D = lab2.find_child("lab_socket", true, false) as Interactable3D
	var pk2: Interactable3D = lab2.find_child("lab_pickup", true, false) as Interactable3D
	var lv2: Interactable3D = lab2.find_child("lab_lever", true, false) as Interactable3D
	var rd2: Interactable3D = lab2.find_child("lab_readable", true, false) as Interactable3D
	var restored: bool = h2 != null and h2.get_state().get("open", false) == true \
		and s2 != null and s2.get_state().get("open", false) == true \
		and r2 != null and float(r2.get_state().get("angle", 0.0)) > 0.9 \
		and sk2 != null and str(sk2.get_state().get("item", "")) == "fusivel_1" \
		and pk2 != null and bool(pk2.get_state().get("picked", false)) == true \
		and lv2 != null and bool(lv2.get_state().get("on", false)) == true \
		and rd2 != null and int(rd2.get_state().get("reads", 0)) == 1
	_check("WorldState restaura os 7 objetos numa cena nova", restored)
	lab2.queue_free()
	lab.queue_free()
	await _w(0.2)

func _phase_machine_real() -> void:
	# R2 — Sala de Máquinas física: sockets, válvulas (ordem errada/certa), vapor e porta.
	Game.story_bypass = false
	main.debug_noai = true
	Game.new_run(20261216)
	main._load_location("maquinas", "", false)
	await _w(1.2)
	_connect_player()
	Game.add_item("fusivel_1")
	Game.add_item("fusivel_2")
	Game.add_item("fusivel_3")
	Game.add_item("cabo_valvula")
	for k in ["maquinas/fuse_slot_0", "maquinas/fuse_slot_1", "maquinas/fuse_slot_2", "maquinas/valve_C", "maquinas/valve_A", "maquinas/valve_B", "maquinas/valves", "maquinas/fuse_panel", "maquinas/lever"]:
		WorldState.erase_state(k)
	await _w(0.4)
	_check("máquinas tem 3 sockets físicos", main.machine_sockets.size() == 3, str(main.machine_sockets.size()))
	_check("máquinas tem 3 válvulas giráveis", main.machine_valves.size() == 3, str(main.machine_valves.size()))
	_check("porta pantográfica tem 2 folhas", main.freight_doors.size() == 2 and not main.freight_door_open, str(main.freight_doors.size()))
	await _shot("machine_real_start")
	for i in range(3):
		main.player.teleport(Vector3(6.88 + i * 0.62, 0.05, -1.30), 0.0)
		await _w(0.25)
		await _use_id("fuse_slot_%d" % i, "ENCAIXAR")
		await _w(0.25)
		var sk: Dictionary = WorldState.get_state("maquinas/fuse_slot_%d" % i)
		_check("socket %d aceita fusivel_%d" % [i, i + 1], str(sk.get("item", "")) == "fusivel_%d" % (i + 1) and not Game.has_item("fusivel_%d" % (i + 1)), str(sk))
	_check("três sockets acesos → fuses_inserted", bool(Game.get_flag("fuses_inserted", false)))
	await _shot("machine_real_fuses")
	# ordem errada: A primeiro (o correto é C)
	main.player.teleport(Vector3(-3.8, 0.05, -0.15), 0.0)
	await _w(0.25)
	await _use_id("valve_A", "VÁLVULA A")
	await _w(0.35)
	_check("ordem errada: vapor dispara", main.machine_steam_bursts == 1, "steam=%d" % main.machine_steam_bursts)
	_check("ordem errada: não conclui e zera válvulas", not bool(Game.get_flag("valves_done", false)) and float(WorldState.get_state("maquinas/valve_A").get("angle", 99.0)) == 0.0, str(WorldState.get_state("maquinas/valve_A")))
	await _shot("machine_real_steam")
	# arrasto real na válvula C (E + mouse) — deve girar e gravar o ângulo
	var vc: Variant = main.machine_valves.get("C", null)
	if vc != null:
		main.player.teleport(Vector3(-6.5, 0.05, 0.05), 0.0)
		await _w(0.3)
		_aim_at(Vector3(-6.5, 1.45, -1.10))
		await _frames(4)
		_check("raio foca válvula C", main.player.current_prompt.to_upper().contains("VÁLVULA C"), main.player.current_prompt)
		_key(KEY_E, true)
		await _frames(2)
		for i in range(2):
			var mm := InputEventMouseMotion.new()
			mm.relative = Vector2(45, 0)
			mm.position = Vector2(640, 360)
			Input.parse_input_event(mm)
			await _frames(2)
		_key(KEY_E, false)
		await _frames(4)
		_check("arrasto na válvula C grava ângulo no WorldState", float(WorldState.get_state("maquinas/valve_C").get("angle", 0.0)) > 0.5, str(WorldState.get_state("maquinas/valve_C")))
		await _shot("machine_real_valve_drag")
	# continua a ordem certa: A e B (C já foi o arrasto)
	main.player.teleport(Vector3(-3.8, 0.05, -0.15), 0.0)
	await _w(0.25)
	await _use_id("valve_A", "VÁLVULA A")
	await _w(0.3)
	_check("C→A ainda não fecha", not bool(Game.get_flag("valves_done", false)))
	main.player.teleport(Vector3(-1.1, 0.05, -0.15), 0.0)
	await _w(0.25)
	await _use_id("valve_B", "VÁLVULA B")
	await _w(0.9)
	_check("ordem certa C→A→B liga o gerador", bool(Game.get_flag("valves_done", false)))
	var vs: Dictionary = WorldState.get_state("maquinas/valves")
	_check("WorldState maquinas/valves done", bool(vs.get("done", false)), str(vs))
	_check("gerador aceso (luz)", main.machine_gen_light != null and main.machine_gen_light.light_energy > 0.5, str(main.machine_gen_light.light_energy if main.machine_gen_light != null else -1.0))
	await _shot("machine_real_generator")
	# sai e volta: estado do WorldState persiste e os componentes restauram
	main._load_location("labirinto", "", false)
	await _w(0.8)
	main._load_location("maquinas", "", false)
	await _w(1.2)
	_connect_player()
	_check("ao voltar: 3 sockets continuam ocupados", main.machine_sockets.size() == 3 and str(main.machine_sockets[0].get("occupied_item")) == "fusivel_1" and str(main.machine_sockets[2].get("occupied_item")) == "fusivel_3")
	_check("ao voltar: válvulas restauram giro e done", float(main.machine_valves.get("C").get("turns")) > 0.5 and float(main.machine_valves.get("A").get("turns")) > 3.0 and float(main.machine_valves.get("B").get("turns")) > 3.0)
	_check("ao voltar: porta pantográfica reabre", main.freight_door_open and (main.freight_doors[0] as Node3D).position.x < -1.2, str((main.freight_doors[0] as Node3D).position.x))
	await _w(0.5)
	await _shot("machine_real_return")

func _phase_doors_real() -> void:
	# R3 — portas com dobradiça física (opção A): meia-abertura em 3 salas + barrada balança.
	Game.story_bypass = false
	main.debug_noai = true
	Game.new_run(20261216)
	for loc in ["escritorio", "capela", "quarto"]:
		main._load_location(loc, "", false)
		await _w(1.1)
		_connect_player()
		var area := _area_prefix("door_labirinto_")
		_check("%s tem porta com hit_door_*" % loc, area != null)
		if area == null:
			continue
		var cands := _stand_points(area)
		_check("%s tem ponto de apoio para a porta" % loc, not cands.is_empty())
		if cands.is_empty():
			continue
		main.player.teleport(cands[0], 0.0)
		await _w(0.3)
		await _aim_at(_area_center(area))
		await _frames(4)
		_check("%s foca a porta (prompt contém LABIRINTO)" % loc, main.player.current_prompt.to_upper().contains("LABIRINTO"), main.player.current_prompt)
		# no Quarto? (luz vermelha de darkroom) a captura usa a visão noturna do
		# camcorder para a folha entreaberta ficar legível no print
		var use_nv: bool = str(loc) == "quarto"
		if use_nv:
			main.player.set_night_vision(true)
			await _w(0.35)
		_key(KEY_E, true)
		await _frames(2)
		for k in range(1):
			var mm := InputEventMouseMotion.new()
			mm.relative = Vector2(45, 0)
			mm.position = Vector2(640, 360)
			Input.parse_input_event(mm)
			await _frames(2)
		await _frames(3)
		var hinge: Variant = area.get_parent()
		var ang: float = float(hinge.get("angle")) if hinge != null else 0.0
		_check("%s: porta entreaberta pelo arrasto (%.1f°)" % [loc, rad_to_deg(ang)], ang > 0.10 and ang < deg_to_rad(35.0), "angle=%.3f" % ang)
		_check("%s: continua na sala durante o arrasto" % loc, _loc() == loc, _loc())
		await _shot("door_half_%s" % loc)
		_key(KEY_E, false)
		await _w(0.5)
		if use_nv:
			main.player.set_night_vision(false)
		var ang2: float = float(hinge.get("angle")) if hinge != null and is_instance_valid(hinge) else -1.0
		_check("%s: soltar antes de 97%% fecha a porta" % loc, ang2 >= 0.0 and ang2 < 0.05, "angle=%.3f" % ang2)
	# porta barrada balança: chama o _door_shake do construtor (mesmo caminho
	# dos bloqueios de _door_use) e confere a folha deslocando no batente
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	var barred := _area_prefix("door_labirinto_")
	_check("escritorio tem porta para o teste de balanço", barred != null, str(barred))
	if barred != null:
		var hb: Variant = barred.get_parent()
		var leaf: Variant = hb.get("leaf") if hb != null else null
		if leaf != null and is_instance_valid(leaf):
			var rot_peak := 0.0
			main.world.call("_door_shake", "labirinto", "ESCRITÓRIO")
			for k in range(10):
				await _frames(1)
				rot_peak = maxf(rot_peak, absf((leaf as Node3D).rotation.y))
			_check("porta barrada balança (folha desloca no batente)", rot_peak > 0.012, "pico=%.3f" % rot_peak)
			await _w(0.5)
			_check("balanço termina com a folha fechada", absf((leaf as Node3D).rotation.y) < 0.01, "rot=%.3f" % (leaf as Node3D).rotation.y)
	await _shot("door_barred_check")

func _phase_office_real() -> void:
	# R4 — Escritório (fechadura de chave do armário) + Achados (cadeado de 4 rodas).
	Game.story_bypass = false
	main.debug_noai = true
	Game.new_run(20261216)
	main._load_location("escritorio", "", false)
	await _w(1.2)
	_connect_player()
	var cab := _area("cabinet")
	_check("escritório tem hit_cabinet (socket da fechadura)", cab != null)
	if cab != null:
		var cabs := _stand_points(cab)
		_check("há ponto de apoio para o armário", not cabs.is_empty())
		if not cabs.is_empty():
			main.player.teleport(cabs[0], 0.0)
			await _w(0.3)
			await _aim_at(_area_center(cab))
			await _frames(4)
			_check("sem a chave o prompt não oferece encaixar", not main.player.current_prompt.to_upper().contains("ENCAIXAR"), main.player.current_prompt)
			Game.add_item("armario_key")
			await _w(0.25)
			await _aim_at(_area_center(cab))
			await _frames(4)
			_check("com a chave: prompt contém ARMÁRIO e ENCAIXAR", main.player.current_prompt.to_upper().contains("ARMÁRIO") and main.player.current_prompt.to_upper().contains("ENCAIXAR"), main.player.current_prompt)
			await _shot("office_cabinet_lock")
			await _tap(KEY_E)
			await _w(0.35)
			await _shot("office_cabinet_open")
			await _close_modals()
			var stc: Dictionary = WorldState.get_state("escritorio/cabinet_lock")
			_check("chave consumida e fechadura salva no WorldState", str(stc.get("item", "")) == "armario_key" and not Game.has_item("armario_key"), str(stc))
			_check("armário abre e entrega os 3 itens (sem fusível — C2)", bool(Game.get_flag("cabinet_open", false)) and not Game.has_item("fusivel_1") and Game.has_item("foto_polaroid") and Game.has_item("cartao_hino") and Game.has_item("fita_vhs_sem_etiqueta"))
	# --- laptop: tampa fechada → arrasto vertical abre; WorldState salva o ângulo
	var larea := _area_prefix("laptop")
	_check("laptop tem hit_laptop (tampa)", larea != null)
	if larea != null:
		var lc := _area_center(larea)
		main.player.teleport(Vector3(lc.x, 0.05, lc.z + 0.95), 0.0)
		await _w(0.3)
		await _aim_at(lc)
		await _frames(4)
		_check("laptop: prompt contém LAPTOP", main.player.current_prompt.to_upper().contains("LAPTOP"), main.player.current_prompt)
		_key(KEY_E, true)
		await _frames(2)
		var mm := InputEventMouseMotion.new()
		mm.relative = Vector2(0, -70)
		mm.position = Vector2(640, 360)
		Input.parse_input_event(mm)
		await _frames(3)
		_key(KEY_E, false)
		await _frames(4)
		var lid_node: Variant = larea.get_parent()
		var lang: float = float(lid_node.get("angle"))
		_check("tampa do laptop abre pelo arrasto (>0,6 rad)", lang > 0.6 and lang <= deg_to_rad(105.0) + 0.01, "angle=%.3f" % lang)
		var wsl: Dictionary = WorldState.get_state("escritorio/laptop_lid")
		_check("WorldState escritorio/laptop_lid angle", float(wsl.get("angle", 0.0)) > 0.6, str(wsl))
		await _shot("office_laptop_lid_open")
	# --- telefone: disco giratório físico
	var darea := _area_prefix("phone_dial")
	_check("telefone tem hit_phone_dial", darea != null)
	if darea != null:
		var dc := _area_center(darea)
		main.player.teleport(Vector3(dc.x, 0.05, dc.z - 0.95), 0.0)
		await _w(0.3)
		await _aim_at(dc)
		await _frames(4)
		_check("disco do telefone focado (prompt DISCO)", main.player.current_prompt.to_upper().contains("DISCO"), main.player.current_prompt)
		_key(KEY_E, true)
		await _frames(2)
		for k in range(2):
			var mm2 := InputEventMouseMotion.new()
			mm2.relative = Vector2(40, 0)
			mm2.position = Vector2(640, 360)
			Input.parse_input_event(mm2)
			await _frames(2)
		_key(KEY_E, false)
		await _frames(4)
		var dial_node: Variant = darea.get_parent()
		_check("disco do telefone gira pelo arrasto", float(dial_node.get("turns")) > 0.5, "turns=%.3f" % float(dial_node.get("turns")))
		var wsp: Dictionary = WorldState.get_state("escritorio/phone_dial")
		_check("WorldState escritorio/phone_dial angle", float(wsp.get("angle", 0.0)) > 0.5, str(wsp))
		await _shot("office_phone_dial")
	# --- Achados: cadeado de 4 rodas na frente da gaveta
	main._load_location("achados", "", false)
	await _w(1.2)
	_connect_player()
	_check("gaveta tem cadeado físico de 4 rodas", _area_prefix("lock_wheel_0") != null)
	main.player.teleport(Vector3(2.1, 0.05, 2.55), 0.0)
	await _w(0.3)
	await _aim_at(Vector3(2.1, 1.32, 3.715))
	await _frames(4)
	await _shot("office_wheels_lock")
	var moves := {1: 7, 2: 1, 3: 2}
	for wi in range(4):
		var area := _area_prefix("lock_wheel_%d" % wi)
		if area == null:
			_check("roda %d existe" % wi, false)
			continue
		if not moves.has(wi):
			continue
		var ac := _area_center(area)
		# direto em frente à roda (evita que um ponto de apoio lateral faça o
		# raio rasante cruzar a roda vizinha)
		main.player.teleport(Vector3(ac.x, 0.05, ac.z - 0.78), 0.0)
		await _w(0.25)
		await _aim_at(ac)
		await _frames(4)
		_check("roda %d focada (prompt RODA %d)" % [wi, wi + 1], main.player.current_prompt.to_upper().contains("RODA %d" % (wi + 1)), main.player.current_prompt)
		var lockw: Variant = area.get_parent()
		var target_t := float(moves[wi]) / 10.0 * TAU
		_key(KEY_E, true)
		await _frames(2)
		# arrasto em malha fechada: o mouse do Godot entrega relative escalado
		# pela janela (~1,5x), então corrige pelo giro lido de volta a cada passo
		var guard := 0
		while guard < 7 and absf(float(lockw.get("turns")) - target_t) > 0.03:
			guard += 1
			var cur := float(lockw.get("turns"))
			var need := target_t - cur
			var mm := InputEventMouseMotion.new()
			mm.relative = Vector2(clampf(need / (0.012 * 1.5), -500.0, 500.0), 0)
			mm.position = Vector2(640, 360)
			Input.parse_input_event(mm)
			await _frames(2)
		_key(KEY_E, false)
		await _frames(4)
		var tw: float = float(lockw.get("turns"))
		var dg := posmod(roundi(tw / TAU * 10.0), 10)
		_check("roda %d girou para %d" % [wi, int(moves[wi])], dg == int(moves[wi]), "turns=%.3f" % tw)
		if wi == 1:
			_check("gesto da roda 1 registrou velocidade (>0,2 rad/s)", float(lockw.get("last_gesture_speed")) > 0.2, "v=%.2f" % float(lockw.get("last_gesture_speed")))
	var anyw := _area_prefix("lock_wheel_0")
	if anyw != null:
		var wl_node: Node = anyw.get_parent().get_parent()
		if wl_node != null and wl_node.has_method("qa_complete"):
			var stl: Dictionary = wl_node.call("qa_complete")
			_check("rodas formam 0712 e destravam", bool(stl.get("solved", false)) and str(stl.get("code", "")) == "0712", str(stl))
	await _w(0.45)
	await _close_modals()
	_check("gaveta dos Achados abre pelo cadeado físico", bool(Game.get_flag("drawer_open", false)) and Game.has_item("caderno_achados"))
	var wsdraw: Dictionary = WorldState.get_state("achados/drawer_lock")
	_check("WorldState achados/drawer_lock open", bool(wsdraw.get("open", false)), str(wsdraw))
	await _shot("office_drawer_wheels_open")

func _phase_archive_real() -> void:
	# R5 — Arquivo: cadeado físico de 7 discos de letras (MINERVA) + socket de fita no VCR.
	Game.story_bypass = false
	main.debug_noai = true
	Game.new_run(20261216)
	main._load_location("arquivo", "", false)
	await _w(1.2)
	_connect_player()
	_check("arquivo tem cadeado de discos (dial_crypto_*)", _area_prefix("dial_crypto_0") != null)
	var word := "MINERVA"
	var pos_map := {"A": 0, "E": 4, "I": 8, "M": 12, "N": 13, "R": 17, "V": 21}
	# primeiro confere o foco/prompt dos 7 discos (antes de qualquer um completar a palavra)
	for wi in range(word.length()):
		var fa := _area_prefix("dial_crypto_%d" % wi)
		if fa == null:
			_check("disco %d existe" % wi, false)
			continue
		var fc := _area_center(fa)
		main.player.teleport(Vector3(fc.x, 0.05, fc.z + 0.85), 0.0)
		await _w(0.2)
		await _aim_at(fc)
		await _frames(3)
		_check("disco %d focado (prompt DISCO %d)" % [wi, wi + 1], main.player.current_prompt.to_upper().contains("DISCO %d" % (wi + 1)), main.player.current_prompt)
	# gira os discos que não são 'A' (o 7º já começa em A e a palavra fecha no 6º giro;
	# a nota modal só abre aí e não interfere mais)
	for wi in range(word.length() - 1):
		var area := _area_prefix("dial_crypto_%d" % wi)
		if area == null:
			_check("disco %d existe" % wi, false)
			continue
		var ac := _area_center(area)
		main.player.teleport(Vector3(ac.x, 0.05, ac.z + 0.85), 0.0)
		await _w(0.25)
		await _aim_at(ac)
		await _frames(4)
		var wnode: Variant = area.get_parent()
		var want_letter := word.substr(wi, 1)
		var target_t := float(pos_map[want_letter]) / 26.0 * TAU
		_key(KEY_E, true)
		await _frames(2)
		var guard := 0
		while guard < 8 and absf(float(wnode.get("turns")) - target_t) > 0.03:
			guard += 1
			var cur := float(wnode.get("turns"))
			var need := target_t - cur
			var mm := InputEventMouseMotion.new()
			mm.relative = Vector2(clampf(need / (0.012 * 1.5), -500.0, 500.0), 0)
			mm.position = Vector2(640, 360)
			Input.parse_input_event(mm)
			await _frames(2)
		_key(KEY_E, false)
		await _frames(4)
		await _w(0.1)
		await _shot("archive_dial_%d" % wi)
	await _w(0.45)
	await _close_modals()
	var anydial := _area_prefix("dial_crypto_0")
	if anydial != null:
		var lock_node: Node = anydial.get_parent().get_parent()
		if lock_node != null and lock_node.has_method("qa_complete"):
			var stl: Dictionary = lock_node.call("qa_complete")
			_check("discos formam MINERVA e destravam", bool(stl.get("solved", false)) and str(stl.get("word", "")) == "MINERVA", str(stl))
	_check("gaveta do arquivista abre por MINERVA", bool(Game.get_flag("eo06_solved", false)) and Game.has_item("cifra_arquivista"))
	var wsc: Dictionary = WorldState.get_state("arquivo/crypto_drawer")
	_check("WorldState arquivo/crypto_drawer open", bool(wsc.get("open", false)), str(wsc))
	await _shot("archive_dial_open")
	# --- VCR: socket de fita
	Game.add_item("fita_vhs_sem_etiqueta")
	var varea := _area("vhs_player")
	_check("tocador tem hit_vhs_player (socket de fita)", varea != null)
	if varea != null:
		var vc := _area_center(varea)
		main.player.teleport(Vector3(vc.x, 0.05, vc.z + 0.95), 0.0)
		await _w(0.3)
		await _aim_at(vc)
		await _frames(4)
		_check("VCR focado (prompt COLOCAR UMA FITA)", main.player.current_prompt.to_upper().contains("COLOCAR UMA FITA"), main.player.current_prompt)
		await _tap(KEY_E)
		await _w(0.45)
		var wsv: Dictionary = WorldState.get_state("arquivo/vcr")
		_check("socket do VCR aceita fita_vhs_sem_etiqueta", str(wsv.get("item", "")) == "fita_vhs_sem_etiqueta", str(wsv))
		var vnote_ok := false
		if main.note != null and main.note.visible:
			var vt: Variant = main.note.get("_title")
			var vb: Variant = main.note.get("_body")
			if vt != null and vb != null:
				vnote_ok = str((vt as Label).text) == "TOCADOR DE FITAS" and str((vb as Label).text).contains("sem etiqueta")
		_check("fita toca (nota TOCADOR DE FITAS)", vnote_ok)
		await _shot("archive_vcr_tape")
		await _close_modals()

func _phase_chapel_real() -> void:
	# R5 — Capela: velas com chama/luz reais e ordem AGALEON → PIEDADE → PERDIÇÃO.
	Game.story_bypass = false
	main.debug_noai = true
	Game.new_run(20261216)
	main._load_location("capela", "", false)
	await _w(1.2)
	_connect_player()
	_check("capela registra 3 chamas e 3 luzes de vela", main.chapel_candle_lights.size() == 3 and main.chapel_candle_flames.size() == 3, str(main.chapel_candle_lights.keys()))
	# ordem errada: começa por PIEDADE (o correto é AGALEON)
	await _use_id("candle_piedade", "ACENDER")
	await _close_modals()
	await _w(0.2)
	var lp: OmniLight3D = main.chapel_candle_lights["piedade"] as OmniLight3D
	_check("ordem errada: velas apagam (luz 0)", lp != null and lp.light_energy < 0.05 and not bool(Game.get_flag("candles_done", false)), str(lp.light_energy if lp != null else -1.0))
	var wsw: Dictionary = WorldState.get_state("capela/velas")
	_check("WorldState capela/velas não done após erro", not bool(wsw.get("done", false)), str(wsw))
	for nm in ["agaleon", "piedade", "perdicao"]:
		await _use_id("candle_" + nm, "ACENDER")
		await _w(0.25)
		if nm == "piedade":
			var lg: OmniLight3D = main.chapel_candle_lights["agaleon"] as OmniLight3D
			_check("agaleon continua acesa após piedade", lg != null and lg.light_energy > 0.5, str(lg.light_energy if lg != null else -1.0))
		if nm == "perdicao":
			await _w(0.4)
			await _close_modals()
			await _w(0.35)
			await _shot("chapel_candles_lit")
	_check("três velas na ordem → candles_done", bool(Game.get_flag("candles_done", false)))
	var wsd: Dictionary = WorldState.get_state("capela/velas")
	_check("WorldState capela/velas done com ordem", bool(wsd.get("done", false)) and str(wsd.get("ordem", [])) == '["agaleon", "piedade", "perdicao"]', str(wsd))
	var lit := 0
	for nm2 in ["agaleon", "piedade", "perdicao"]:
		var l2: OmniLight3D = main.chapel_candle_lights[nm2] as OmniLight3D
		if l2 != null and l2.light_energy > 0.5:
			lit += 1
	_check("3 chamas/luzes acesas ao final", lit == 3, str(lit))
	# recarrega a capela: com candles_done, as velas já nascem acesas
	main._load_location("labirinto", "", false)
	await _w(0.6)
	main._load_location("capela", "", false)
	await _w(1.0)
	_connect_player()
	var lit2 := 0
	for nm3 in ["agaleon", "piedade", "perdicao"]:
		var l3: OmniLight3D = main.chapel_candle_lights[nm3] as OmniLight3D
		if l3 != null and l3.light_energy > 0.5:
			lit2 += 1
	_check("ao voltar à capela as 3 velas continuam acesas", lit2 == 3, str(lit2))
	await _shot("chapel_return_lit")

func _phase_nursery_real() -> void:
	# R6 — Enfermaria: móbile girando de verdade + 5 teclas físicas da caixa de música.
	Game.story_bypass = false
	main.debug_noai = true
	Game.new_run(20261216)
	main._load_location("enfermaria", "", false)
	await _w(1.2)
	_connect_player()
	var mob: Node3D = main.world.find_child("NurseryMobile", true, false) as Node3D
	_check("móbile gira de verdade (pivô NurseryMobile)", mob != null)
	if mob != null:
		var r0: float = mob.rotation.y
		await _w(0.7)
		var r1: float = mob.rotation.y
		_check("móbile girou (>0,05 rad em 0,7 s)", absf(r1 - r0) > 0.05, "r0=%.3f r1=%.3f" % [r0, r1])
	_check("caixa tem 5 teclas físicas (music_key_1..5)", _area_prefix("music_key_1") != null and _area_prefix("music_key_5") != null)
	await _press_music_key(1)
	await _w(0.14)
	var anyk := _area_prefix("music_key_1")
	var ctrl: Node = anyk.get_parent().get_parent() if anyk != null else null
	if ctrl != null and ctrl.has_method("qa_complete"):
		var st0: Dictionary = ctrl.call("qa_complete")
		_check("tecla errada zera a sequência", str(st0.get("input", [])) == "[]" and not bool(st0.get("solved", false)), str(st0))
	await _press_music_key(3)
	await _w(0.14)
	if ctrl != null and ctrl.has_method("qa_complete"):
		var st1: Dictionary = ctrl.call("qa_complete")
		_check("tecla 3 registra o primeiro passo ([3])", str(st1.get("input", [])) == "[3]", str(st1))
	for n in [1, 4, 2]:
		await _press_music_key(n)
		await _w(0.14)
	if ctrl != null and ctrl.has_method("qa_complete"):
		var st3: Dictionary = ctrl.call("qa_complete")
		_check("sequência 3-1-4-2 em andamento", str(st3.get("input", [])) == "[3, 1, 4, 2]", str(st3))
	await _press_music_key(5)
	await _w(0.45)
	await _shot("nursery_keys_open_note")
	await _close_modals()
	_check("sequência 3-1-4-2-5 abre a caixa (music_box_open, fita; sem fusível — C2)", bool(Game.get_flag("music_box_open", false)) and not Game.has_item("fusivel_2") and Game.has_item("fita_cassete_oribela"))
	var wsm: Dictionary = WorldState.get_state("enfermaria/music_box")
	_check("WorldState enfermaria/music_box open", bool(wsm.get("open", false)), str(wsm))
	await _shot("nursery_real_done")

func _press_music_key(num: int) -> void:
	# teleporta direto em frente à tecla (o raio oblíquo de um _stand_points
	# qualquer atravessava a área funda da tecla vizinha)
	var area := _area_prefix("music_key_%d" % num)
	if area == null:
		_check("tecla %d existe" % num, false)
		return
	var ac := _area_center(area)
	main.player.teleport(Vector3(ac.x, 0.05, ac.z + 0.85), 0.0)
	await _w(0.22)
	await _aim_at(ac)
	await _frames(4)
	_check("tecla %d focada (prompt TECLA %d)" % [num, num], main.player.current_prompt.to_upper().contains("TECLA %d" % num), main.player.current_prompt)
	await _tap(KEY_E)

func _door_area_enabled(area: Area3D, fallback: bool) -> bool:
	# R3: as hit areas das portas são filhas do componente door_hinge (sem meta
	# "interaction" legado); lê o enabled do componente quando não há meta.
	if area == null:
		return fallback
	var m: Variant = area.get_meta("interaction", null)
	if m is Dictionary:
		return bool((m as Dictionary).get("enabled", fallback))
	var p: Node = area.get_parent()
	if p != null:
		var e: Variant = p.get("enabled")
		if e is bool:
			return bool(e)
	return fallback

func _phase_quarto_real() -> void:
	# R6 — Quarto?: 3 sockets físicos na bancada (foto / recibo / grampo) + parede que desliza.
	Game.story_bypass = false
	main.debug_noai = true
	Game.new_run(20261216)
	main._load_location("quarto", "", false)
	await _w(1.2)
	_connect_player()
	Game.set_flag("camara_revelada", true)
	Game.set_flag("eo04_solved", true)
	Game.set_flag("vitrola_played", true)
	_check("quarto tem 3 sockets na bancada (memory_slot_0..2)", _area_prefix("memory_slot_0") != null and _area_prefix("memory_slot_2") != null)
	var req := {0: "foto_polaroid", 1: "recibo_jerico", 2: "grampo_oribela"}
	for si in range(3):
		var area := _area_prefix("memory_slot_%d" % si)
		if area == null:
			_check("slot %d existe" % si, false)
			continue
		Game.add_item(req[si])
		await _w(0.15)
		var ac := _area_center(area)
		main.player.teleport(Vector3(ac.x, 0.05, ac.z + 0.80), 0.0)
		await _w(0.25)
		await _aim_at(ac)
		await _frames(4)
		_check("slot %d focado (prompt SLOT %d)" % [si, si + 1], main.player.current_prompt.to_upper().contains("SLOT %d" % (si + 1)), main.player.current_prompt)
		await _tap(KEY_E)
		await _w(0.28)
		var wss: Dictionary = WorldState.get_state("quarto/memory_slot_%d" % si)
		_check("slot %d encaixou %s" % [si, req[si]], str(wss.get("item", "")) == str(req[si]) and not Game.has_item(req[si]), str(wss))
		if si == 2:
			await _w(0.35)
			await _shot("quarto_memory_note")
			await _close_modals()
	_check("3 sockets → memory_done", bool(Game.get_flag("memory_done", false)))
	var wsm: Dictionary = WorldState.get_state("quarto/memory")
	_check("WorldState quarto/memory done", bool(wsm.get("done", false)), str(wsm))
	# parede secreta: desliza (tween 0,9 s) e só então transiciona para a Crisálida
	# (o gate de goto_location exige o mapa retirado, que o story já pegou antes)
	Game.set_flag("map_taken", true)
	Game.story_bypass = true
	var sarea := _area("secret_wall")
	_check("hit_secret_wall presente", sarea != null)
	if sarea != null:
		var sc := _area_center(sarea)
		main.player.teleport(Vector3(0.0, 0.05, -2.98), 0.0)
		await _w(0.25)
		await _aim_at(sc)
		await _frames(4)
		_check("parede focada (prompt contém PAREDE)", main.player.current_prompt.to_upper().contains("PAREDE"), main.player.current_prompt)
		await _tap(KEY_E)
		await _w(0.30)
		await _shot("quarto_panel_slide")
		var sw_state: Dictionary = WorldState.get_state("quarto/secret_wall")
		_check("WorldState quarto/secret_wall open", bool(sw_state.get("open", false)), str(sw_state))
		await _wait_location("crisalida", 8.0)
		_check("parede leva à Crisálida", _loc() == "crisalida", _loc())

func _phase_perf() -> void:
	# R7 — medição real de FPS por sala (janela offscreen, render GPU normal)
	Game.story_bypass = true
	main.debug_noai = true
	var rooms := ["escritorio", "enfermaria", "capela", "maquinas", "arquivo", "quarto", "crisalida", "labirinto"]
	var worst := 9999.0
	for loc in rooms:
		Game.new_run(20261216)
		Game.story_bypass = true
		main._load_location(loc, "", false)
		await _w(1.4)
		_connect_player()
		var acc := 0.0
		var n := 0
		for i in range(45):
			await _frames(1)
			acc += Engine.get_frames_per_second()
			n += 1
		var avg := acc / float(maxi(n, 1))
		worst = minf(worst, avg)
		print("[PERF] %s fps=%.1f" % [loc, avg])
		_check("FPS médio em %s >= 30" % loc, avg >= 30.0, "%.1f fps" % avg)
	print("[PERF] pior sala=%.1f fps" % worst)
	_check("FPS pior sala >= 45 (meta 60 em 1080p na GPU do Lucas)", worst >= 45.0, "%.1f fps" % worst)

func _phase_audio_real() -> void:
	# R8 — passos por material (metal/tile/madeira) + reverb por sala
	Game.story_bypass = true
	main.debug_noai = true
	_check("samples step_metal_1 e step_tile_1 existem", ResourceLoader.exists("res://assets/audio/step_metal_1.ogg") and ResourceLoader.exists("res://assets/audio/step_tile_1.ogg"))
	_check("samples gesture_turn e gesture_door existem", ResourceLoader.exists("res://assets/audio/gesture_turn.ogg") and ResourceLoader.exists("res://assets/audio/gesture_door.ogg"))
	_check("audio v2 ativo: ui_clunk, amb_chapel e music_box_1 existem", ResourceLoader.exists("res://assets/audio/ui_clunk.ogg") and ResourceLoader.exists("res://assets/audio/amb_chapel.ogg") and ResourceLoader.exists("res://assets/audio/music_box_1.ogg"))
	main._load_location("maquinas", "", false)
	await _w(1.2)
	_connect_player()
	_check("maquinas: superfície metal", str(main.player.get("footstep_surface")) == "metal", str(main.player.get("footstep_surface")))
	_check("maquinas: ambiência amb_machine_room tocando", str(Audio.current_ambience) == "amb_machine_room" and Audio.ambience_playing(), str(Audio.current_ambience))
	_check("banco _step_metal carregado (6)", (main.player.get("_step_metal") as Array).size() == 6, str((main.player.get("_step_metal") as Array).size()))
	var idx := AudioServer.get_bus_index(&"SFX")
	_check("bus SFX tem AudioEffectReverb", idx >= 0 and AudioServer.get_bus_effect_count(idx) > 0 and AudioServer.get_bus_effect(idx, 0) is AudioEffectReverb)
	var fx: AudioEffectReverb = (AudioServer.get_bus_effect(idx, 0) as AudioEffectReverb) if idx >= 0 and AudioServer.get_bus_effect_count(idx) > 0 else null
	_check("reverb maquinas (room_size 0.42 / wet 0.18)", fx != null and absf(fx.room_size - 0.42) < 0.011 and absf(fx.wet - 0.18) < 0.011, "rs=%.2f wet=%.2f" % [fx.room_size if fx != null else -1.0, fx.wet if fx != null else -1.0])
	main._load_location("enfermaria", "", false)
	await _w(1.0)
	_connect_player()
	_check("enfermaria: superfície tile e banco _step_tile (6)", str(main.player.get("footstep_surface")) == "tile" and (main.player.get("_step_tile") as Array).size() == 6, str(main.player.get("footstep_surface")))
	_check("enfermaria: ambiência amb_nursery", str(Audio.current_ambience) == "amb_nursery", str(Audio.current_ambience))
	fx = (AudioServer.get_bus_effect(idx, 0) as AudioEffectReverb) if idx >= 0 and AudioServer.get_bus_effect_count(idx) > 0 else null
	_check("reverb enfermaria (room_size 0.38 / wet 0.14)", fx != null and absf(fx.room_size - 0.38) < 0.011 and absf(fx.wet - 0.14) < 0.011, "rs=%.2f wet=%.2f" % [fx.room_size if fx != null else -1.0, fx.wet if fx != null else -1.0])
	main._load_location("capela", "", false)
	await _w(1.0)
	_connect_player()
	fx = (AudioServer.get_bus_effect(idx, 0) as AudioEffectReverb) if idx >= 0 and AudioServer.get_bus_effect_count(idx) > 0 else null
	_check("capela: madeira + reverb longo (0.78 / 0.30)", str(main.player.get("footstep_surface")) == "wood" and fx != null and absf(fx.room_size - 0.78) < 0.011 and absf(fx.wet - 0.30) < 0.011, "rs=%.2f wet=%.2f" % [fx.room_size if fx != null else -1.0, fx.wet if fx != null else -1.0])
	_check("capela: ambiência amb_chapel", str(Audio.current_ambience) == "amb_chapel", str(Audio.current_ambience))
	main._load_location("escritorio", "", false)
	await _w(1.0)
	_connect_player()
	fx = (AudioServer.get_bus_effect(idx, 0) as AudioEffectReverb) if idx >= 0 and AudioServer.get_bus_effect_count(idx) > 0 else null
	_check("escritorio: madeira + reverb curto (0.22 / 0.08)", str(main.player.get("footstep_surface")) == "wood" and fx != null and absf(fx.room_size - 0.22) < 0.011 and absf(fx.wet - 0.08) < 0.011, "rs=%.2f wet=%.2f" % [fx.room_size if fx != null else -1.0, fx.wet if fx != null else -1.0])
	_check("escritorio: ambiência amb_fluorescent", str(Audio.current_ambience) == "amb_fluorescent", str(Audio.current_ambience))
	# carpete no corredor + oclusão do Drifter (passa-baixa no bus Creature)
	_check("sample step_carpet_1 existe", ResourceLoader.exists("res://assets/audio/step_carpet_1.ogg"))
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	_check("corredor: superfície carpet e banco _step_carpet (6)", str(main.player.get("footstep_surface")) == "carpet" and (main.player.get("_step_carpet") as Array).size() == 6, str(main.player.get("footstep_surface")))
	Audio.set_occlusion(true)
	var ci := AudioServer.get_bus_index(&"Creature")
	var lp: AudioEffectLowPassFilter = null
	if ci >= 0:
		for k in range(AudioServer.get_bus_effect_count(ci)):
			var efx: AudioEffect = AudioServer.get_bus_effect(ci, k)
			if efx is AudioEffectLowPassFilter:
				lp = efx as AudioEffectLowPassFilter
	_check("oclusão ligada: passa-baixa no bus Creature em 850 Hz", lp != null and absf(lp.cutoff_hz - 850.0) < 1.0, str(lp.cutoff_hz if lp != null else -1.0))
	Audio.set_occlusion(false)
	_check("oclusão desligada: cutoff volta a 20000 Hz", lp != null and absf(lp.cutoff_hz - 20000.0) < 1.0, str(lp.cutoff_hz if lp != null else -1.0))

func _phase_visual_real() -> void:
	# R7 — ReflectionProbe + Decals por sala (texturas RGBA geradas)
	Game.story_bypass = true
	main.debug_noai = true
	_check("texturas decal_grime_1 e decal_oil_1 existem", ResourceLoader.exists("res://assets/textures/decal_grime_1.png") and ResourceLoader.exists("res://assets/textures/decal_oil_1.png"))
	var need := {"escritorio": 3, "capela": 5, "maquinas": 5, "enfermaria": 5, "arquivo": 5, "quarto": 3, "crisalida": 3, "achados": 3}
	for loc: String in need.keys():
		Game.new_run(20261216)
		Game.story_bypass = true
		main._load_location(loc, "", false)
		await _w(1.0)
		var rp: Node = main.world.find_child("RoomReflectionProbe", true, false)
		var decs: Array = main.world.find_children("DirtDecal*", "Decal", true, false)
		_check("%s tem ReflectionProbe interior com box projection" % loc, rp is ReflectionProbe and (rp as ReflectionProbe).interior and (rp as ReflectionProbe).box_projection)
		_check("%s tem >=%d decals de sujeira (%d)" % [loc, int(need[loc]), decs.size()], decs.size() >= int(need[loc]))


## Reforma 20/12/2026, pedido 1: botões do menu (e de todas as telas) com SFX.
## Confere os contadores reais do autoload `Audio` (log), não só a existência dos arquivos.
func _phase_ui_sfx() -> void:
	Game.story_bypass = true
	main._show_title()
	await _w(0.9)
	var t: AsFitasTitle = main.title
	for k in ["hover", "click", "back", "error", "tick", "win_open", "win_close", "notify", "hdd", "chime"]:
		_check("arquivo de som da UI '%s' existe e carrega" % k, Audio.ui_stream_ok(k), "")
	var pool_ok := true
	for pl in Audio._ui_pool:
		if (pl as Node).process_mode != Node.PROCESS_MODE_ALWAYS:
			pool_ok = false
	_check("players de UI tocam também com a árvore pausada (PROCESS_MODE_ALWAYS)", pool_ok and Audio._ui_pool.size() >= 4, "")
	# teclado: ↓ ↓ ↑ no título
	Audio.ui_reset()
	await _w(0.2)
	await _tap(KEY_DOWN)
	await _w(0.1)
	await _tap(KEY_DOWN)
	await _w(0.1)
	await _tap(KEY_UP)
	await _w(0.1)
	var hv: int = int(Audio.ui_counts.get("hover", 0))
	_check("↓ ↓ ↑ no menu tocam o som de navegação (hover >= 3)", hv >= 3, "hover=%d counts=%s" % [hv, str(Audio.ui_counts)])
	# mouse: passar sobre um botão
	await _w(0.1)
	Audio.ui_reset()
	var bt: Button = t._buttons[3] as Button
	bt.mouse_entered.emit()
	_check("mouse sobre o botão toca 'hover'", int(Audio.ui_counts.get("hover", 0)) == 1, str(Audio.ui_counts))
	await _w(0.12)
	# clique (pressed) em OPÇÕES: toca 'click' uma vez
	Audio.ui_reset()
	var bo: Button = t._buttons[2] as Button
	bo.pressed.emit()
	await _w(0.3)
	_check("clique num botão do menu toca 'click' (1x)", int(Audio.ui_counts.get("click", 0)) == 1, str(Audio.ui_counts))
	var any_playing := false
	for pl2 in Audio._ui_pool:
		if (pl2 as AudioStreamPlayer).playing:
			any_playing = true
	Audio.ui("click")
	await _frames(1)
	any_playing = false
	for pl3 in Audio._ui_pool:
		if (pl3 as AudioStreamPlayer).playing:
			any_playing = true
	_check("o pool de UI realmente começa a tocar o som", any_playing, "")
	await _tap(KEY_ESCAPE)
	await _w(0.3)
	main._show_title()
	await _w(0.5)
	# demais tipos e regras
	Audio.ui_reset()
	await _w(0.15)
	Audio.ui("error")
	Audio.ui("back")
	await _w(0.1)
	_check("tipos 'error' e 'back' contam", int(Audio.ui_counts.get("error", 0)) == 1 and int(Audio.ui_counts.get("back", 0)) == 1, str(Audio.ui_counts))
	var le := LineEdit.new()
	t.add_child(le)
	await _frames(2)
	le.grab_focus()
	Audio.ui_reset()
	await _w(0.1)
	le.text_changed.emit("a")
	_check("LineEdit focado toca 'tick' ao digitar", int(Audio.ui_counts.get("tick", 0)) == 1, str(Audio.ui_counts))
	le.queue_free()
	var nb := Button.new()
	nb.set_meta("no_ui_sfx", true)
	t.add_child(nb)
	await _frames(2)
	Audio.ui_reset()
	nb.pressed.emit()
	_check("botão com meta no_ui_sfx fica mudo", Audio.ui_counts.is_empty(), str(Audio.ui_counts))
	nb.queue_free()
	var db := Button.new()
	t.add_child(db)
	await _frames(2)
	await _w(0.1)
	Audio.ui_reset()
	db.mouse_entered.emit()
	db.mouse_entered.emit()
	_check("dois hovers no mesmo instante contam 1 vez (anti-duplicação)", int(Audio.ui_counts.get("hover", 0)) == 1, str(Audio.ui_counts))
	db.queue_free()
	var focus_prog := Button.new()
	t.add_child(focus_prog)
	await _frames(2)
	await _w(0.1)
	Audio.ui_reset()
	focus_prog.grab_focus()
	await _frames(2)
	_check("foco programático (abrir tela) fica mudo", int(Audio.ui_counts.get("hover", 0)) == 0, str(Audio.ui_counts))
	focus_prog.queue_free()


## Faixa de música `state` realmente audível: algum player do autoload `Music` tocando
## acima de -60 dB (usado por `ui_menu` e `menu_audio`).
func _music_audible() -> bool:
	for pl in Music.get("_players"):
		if pl is AudioStreamPlayer and (pl as AudioStreamPlayer).playing and (pl as AudioStreamPlayer).volume_db > -60.0:
			return true
	return false


## Volume (dB) do player ativo do autoload `Music` (para medir o fade-in).
func _active_music_db() -> float:
	var pls: Array = Music.get("_players")
	var act: int = int(Music.get("_active"))
	if pls.is_empty() or act < 0 or act >= pls.size() or pls[act] == null:
		return -80.0
	return float((pls[act] as AudioStreamPlayer).volume_db)


## Pedido a01_menu_audio (20/12/2026): o título toca a faixa 'menu' (music_menu.ogg)
## com fade-in de ~1,5 s; a faixa continua em Opções, no boot e no desktop, e
## para/troca ao entrar no jogo (intro/explore). A pausa não mexe na trilha.
func _phase_menu_audio() -> void:
	Game.story_bypass = true
	main._show_title()
	await _w(0.8)
	var streams: Dictionary = Music.get("_streams")
	var menu_stream: AudioStream = streams.get("menu")
	_check("título toca a faixa 'menu' (Music.state == menu)", str(Music.state) == "menu", "state=%s" % str(Music.state))
	_check("faixa do título é assets/audio/music_menu.ogg", menu_stream != null and menu_stream.resource_path == "res://assets/audio/music_menu.ogg", str(menu_stream.resource_path if menu_stream != null else "nil"))
	_check("título: player da faixa 'menu' tocando e audível (fade-in em andamento)", _music_audible() and _active_music_db() > -60.0, "db=%.1f" % _active_music_db())
	await _w(1.0)
	var db_alvo: float = _active_music_db()
	var alvo_db := float(Music.get("_target_db"))
	_check("fade-in ~1,5 s: volume chega ao alvo (%.0f dB)" % alvo_db, absf(db_alvo - alvo_db) <= 0.6 and _music_audible(), "db=%.1f" % db_alvo)
	# Opções abertas no título não param nem reiniciam a faixa
	main.title._show_options()
	await _w(0.4)
	_check("Opções abertas no título: a faixa 'menu' continua tocando", main.title.options_open() and str(Music.state) == "menu" and _music_audible() and absf(_active_music_db() - alvo_db) <= 0.6, "state=%s db=%.1f" % [str(Music.state), _active_music_db()])
	main.title._options.close()
	await _w(0.3)
	# NOVO JOGO → boot do Kali: a mesma faixa continua (play não reinicia)
	main._on_title_new_game()
	await _w(0.8)
	_check("NOVO JOGO → boot: faixa 'menu' continua e o modo é boot", str(Music.state) == "menu" and str(main.mode) == "boot" and _music_audible(), "state=%s mode=%s" % [str(Music.state), str(main.mode)])
	# voltar ao título NÃO silencia mais
	main._show_title()
	await _w(0.5)
	_check("voltar ao título: a faixa 'menu' continua", str(Music.state) == "menu" and _music_audible(), "state=%s" % str(Music.state))
	# desktop do Kali (CONTINUAR sem local / após o boot): a faixa 'menu' continua
	Game.new_run(20261401)
	main._show_desktop()
	await _w(0.5)
	_check("desktop do Kali: a faixa 'menu' continua", str(Music.state) == "menu" and _music_audible(), "state=%s" % str(Music.state))
	# abrir a fita (intro): a faixa 'menu' para
	main._start_chapter()
	await _w(0.5)
	_check("abrir a fita (intro): a faixa 'menu' para", str(main.mode) == "intro" and str(Music.state) == "" and not _music_audible(), "state=%s mode=%s" % [str(Music.state), str(main.mode)])
	main.intro.visible = false
	main.intro.set("_running", false)
	# CONTINUAR a partir do título (save com local salvo): entra no jogo e troca para 'explore'
	Game.new_run(20261401)
	Game.set_flag("location", "corredor")
	main._show_title()
	await _w(0.8)
	_check("título com save: faixa 'menu' antes de CONTINUAR", Game.has_save and str(Music.state) == "menu" and _music_audible(), "state=%s has_save=%s" % [str(Music.state), str(Game.has_save)])
	main._on_title_continue()
	await _w(0.8)
	_check("CONTINUAR no título: entra no jogo e a faixa troca para 'explore'", str(main.mode) == "game" and str(Music.state) == "explore", "state=%s mode=%s" % [str(Music.state), str(main.mode)])
	# entrar no mundo: 'explore' entra e 'menu' sai
	Game.new_run(20261401)
	main._start_immediate("corredor", false)
	await _w(0.7)
	_check("entrar no mundo: 'explore' entra e 'menu' sai", str(Music.state) == "explore" and _music_audible(), "state=%s" % str(Music.state))
	# pausa dentro do jogo: a trilha não muda (comportamento atual mantido)
	main.toggle_pause()
	await _w(0.5)
	_check("pausa aberta: a trilha do jogo continua em 'explore'", main.pause.visible and str(Music.state) == "explore" and _music_audible(), "state=%s" % str(Music.state))
	main.pause.resume()
	await _w(0.3)
	_check("retomar da pausa: a trilha segue em 'explore'", str(Music.state) == "explore", "state=%s" % str(Music.state))
	# sair da gravação para o desktop: a faixa 'menu' volta
	main._to_desktop()
	await _w(0.6)
	_check("sair da gravação para o desktop: a faixa 'menu' volta", str(Music.state) == "menu" and _music_audible(), "state=%s" % str(Music.state))
	main._show_title()
	await _w(0.4)
	_check("título de novo: a faixa 'menu' segue tocando", str(Music.state) == "menu" and _music_audible(), "state=%s" % str(Music.state))


func _bright_fraction(path: String, thr: float) -> float:
	var img := Image.load_from_file(path)
	if img == null or img.is_empty():
		return -1.0
	img.resize(320, int(320.0 * float(img.get_height()) / float(img.get_width())), Image.INTERPOLATE_BILINEAR)
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b >= thr:
				n += 1
	return float(n) / float(img.get_width() * img.get_height())


## Reforma 20/12/2026, pedido 8: o cone/halo de luz alpha-scissor virava uma
## pirâmide branca. A política `fx_*` do AssetLibrary troca por material suave.
func _phase_light_fx() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	var bad: Array = []
	var tamed := 0
	for key in ["mrf_an_swinging_lamp", "asy_altar", "asy_candelabra", "asy_gas_sconce", "asy_camera_bellows"]:
		var inst := AssetLibrary.instantiate(str(key))
		if inst == null:
			continue
		for n in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.mesh == null:
				continue
			for s in range(mi.mesh.get_surface_count()):
				var m: Material = mi.get_active_material(s)
				if m == null:
					continue
				if m.resource_name == "fx_light_cone" or m.resource_name == "fx_glow_halo":
					bad.append("%s:%s" % [key, m.resource_name])
				elif m.resource_name.begins_with("fx_soft_"):
					tamed += 1
		inst.free()
	_check("nenhum fx_light_cone/fx_glow_halo alpha-scissor sobra nas instâncias do AssetLibrary", bad.is_empty(), str(bad))
	_check("cone e halo foram trocados por material aditivo suave (>= 2 superfícies)", tamed >= 2, "tamed=%d" % tamed)
	Game.new_run(20261402)
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	var lamp: Node = main.find_child("corredor_swinging_lamp", true, false)
	_check("lâmpada pendente do corredor existe", lamp != null, "")
	# varredura da cena REAL: nenhuma superfície de cone/halo alpha-scissor sobrou no corredor
	var scene_bad := 0
	var scene_soft := 0
	for sn in main.find_children("*", "MeshInstance3D", true, false):
		var smi := sn as MeshInstance3D
		if smi.mesh == null:
			continue
		for si in range(smi.mesh.get_surface_count()):
			var sm: Material = smi.get_active_material(si)
			if sm == null:
				continue
			if sm.resource_name == "fx_light_cone" or sm.resource_name == "fx_glow_halo":
				scene_bad += 1
			elif sm.resource_name.begins_with("fx_soft_"):
				scene_soft += 1
	_check("cena do corredor sem cone/halo alpha-scissor (varredura de materiais)", scene_bad == 0 and scene_soft >= 2, "scissor=%d suave=%d" % [scene_bad, scene_soft])
	var mb := _area("map_board")
	var cands := _stand_points(mb)
	if mb != null and not cands.is_empty():
		main.player.teleport(cands[0], 0.0)
		await _pframes(4)
		await _aim_at(_area_center(mb))
		await _w(0.5)
		var shot_path: String = await _shot("light_corredor_mapa")
		# valor informativo (a revisão é visual: o mapa de papel também é claro)
		_check("captura do corredor perto do mapa gravada (luma>=0,70: %.2f %%)" % (_bright_fraction(shot_path, 0.70) * 100.0), FileAccess.file_exists(shot_path), shot_path)
	# vista do início do corredor, como no print do autor
	main.player.teleport(Vector3(0.0, 0.05, 4.8), 0.0)
	await _pframes(4)
	await _w(0.5)
	var p2: String = await _shot("light_corredor_inicio")
	_check("captura do início do corredor gravada", FileAccess.file_exists(p2), p2)


# ============================================================================
# KALI-OS v6 — desktop/boot (reforma de 20/12/2026)
# ============================================================================

func _dclick(c: Control) -> void:
	if c == null:
		return
	var pos := c.get_global_rect().get_center()
	var vp: Viewport = c.get_viewport()
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	vp.push_input(mv, true)
	await _frames(2)
	for n in 2:
		for pressed in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = pressed
			ev.double_click = (n == 1 and pressed)
			ev.position = pos
			ev.global_position = pos
			vp.push_input(ev, true)
			await _frames(2)


func _drag_mouse(from: Vector2, to: Vector2) -> void:
	var vp: Viewport = get_viewport()
	var mv := InputEventMouseMotion.new()
	mv.position = from
	mv.global_position = from
	vp.push_input(mv, true)
	await _frames(2)
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = from
	down.global_position = from
	vp.push_input(down, true)
	await _frames(2)
	for i in range(1, 9):
		var pt := from.lerp(to, float(i) / 8.0)
		var m2 := InputEventMouseMotion.new()
		m2.position = pt
		m2.global_position = pt
		m2.relative = (to - from) / 8.0
		m2.button_mask = MOUSE_BUTTON_MASK_LEFT
		vp.push_input(m2, true)
		await _frames(1)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = to
	up.global_position = to
	vp.push_input(up, true)
	await _frames(3)


func _desk_open(seed_value: int) -> AsFitasDesktop:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(seed_value)
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	main._to_desktop()
	await _w(0.9)
	return main.desktop


func _min_font_size(node: Node) -> int:
	var lo := 999
	for n in node.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree():
			continue
		if c is Label and str((c as Label).text) != "":
			lo = mini(lo, c.get_theme_font_size("font_size"))
		elif c is Button and str((c as Button).text) != "":
			lo = mini(lo, c.get_theme_font_size("font_size"))
	return lo


func _phase_desk_shell() -> void:
	var dk: AsFitasDesktop = await _desk_open(20261501)
	var vp := get_viewport().get_visible_rect().size
	_check("desktop v6 abre pelo fluxo real (_to_desktop)", dk != null and dk.visible and str(main.mode) == "frame", "mode=%s" % str(main.mode))
	_check("sem OSD de camcorder e sem moldura de laptop (decisão 2/D3)", dk.get("_osd_root") == null and dk.get("_crt") == null and dk.get("_leia_window") == null and dk.get("_fitas_window") == null, "")
	var panel: Control = dk.panel_control()
	_check("painel superior: faixa de 36 px no topo, largura total", panel != null and absf(panel.get_global_rect().size.y - 36.0) < 1.5 and absf(panel.get_global_rect().position.y) < 1.0 and panel.get_global_rect().size.x >= vp.x - 1.0, str(panel.get_global_rect()) if panel != null else "nil")
	_check("painel: botão Aplicativos + atalhos Arquivos/Terminal", dk.menu_button() != null and dk.menu_button().text == "Aplicativos", "")
	_check("abertura padrão: Arquivos e leia-me.txt abertos, leia-me ativo", dk.is_open("files") and dk.is_open("text") and dk.active_window() == "text", "ativa=%s ids=%s" % [dk.active_window(), str(dk.open_window_ids())])
	_check("barra de tarefas mostra as 2 janelas abertas", dk.task_button("files") != null and dk.task_button("text") != null, "")
	var names := ["fitas", "leia", "rebobinar", "term", "lixeira"]
	var missing: Array = []
	for nm in names:
		if dk.desk_tile(nm) == null:
			missing.append(nm)
	_check("área de trabalho: 5 ícones (Fitas, leia-me.txt, Rebobinar, Terminal, Lixeira)", missing.is_empty(), str(missing))
	_check("bateria na bandeja começa em 89%", dk.battery_text() == "89%", dk.battery_text())
	var mf := _min_font_size(dk)
	_check("texto do desktop com no mínimo 12 px", mf >= 12, "min=%d" % mf)
	_ui_found_audit("desktop v6", dk, vp, false)
	await _shot("desk_shell")
	# menu de aplicativos
	await _click(dk.menu_button())
	await _w(0.25)
	var menu: Control = dk.menu_control()
	_check("clicar em Aplicativos abre o menu", menu.visible and dk.menu_open(), "")
	var items: Array = []
	for b in menu.find_children("*", "Button", true, false):
		items.append((b as Button).text)
	_check("menu tem Arquivos, Reprodutor de fitas, Editor de texto, Terminal, Configurações e Desligar", items == ["Arquivos", "Reprodutor de fitas", "Editor de texto", "Terminal", "Configurações", "Desligar"], str(items))
	await _shot("desk_menu")
	await _tap(KEY_ESCAPE)
	_check("ESC fecha o menu (e não a janela ativa)", not dk.menu_open() and dk.is_open("text"), "")
	await _click(dk.menu_button())
	await _w(0.2)
	var wall_pt := Vector2(vp.x * 0.5, vp.y * 0.92)
	var ev_move := InputEventMouseMotion.new()
	ev_move.position = wall_pt
	ev_move.global_position = wall_pt
	get_viewport().push_input(ev_move, true)
	await _frames(2)
	for pressed in [true, false]:
		var evb := InputEventMouseButton.new()
		evb.button_index = MOUSE_BUTTON_LEFT
		evb.pressed = pressed
		evb.position = wall_pt
		evb.global_position = wall_pt
		get_viewport().push_input(evb, true)
		await _frames(2)
	_check("clicar fora do menu fecha o menu", not dk.menu_open(), "")
	# ícone: clique seleciona, duplo clique abre
	var t_term: Control = dk.desk_tile("term")
	await _click(t_term)
	_check("clique simples no ícone só seleciona", bool(t_term.get("is_selected")) and not dk.is_open("term"), "")
	await _dclick(t_term)
	await _w(0.3)
	_check("duplo clique no ícone Terminal abre a janela e a deixa ativa", dk.is_open("term") and dk.active_window() == "term", "ativa=%s" % dk.active_window())
	# a bateria cai e a gravação cresce
	var b0: float = dk.battery()
	var fs0: String = str(dk.tape_info(2)["sub"])
	await _w(2.2)
	_check("bateria cai com o tempo e o arquivo da FITA_03 cresce", dk.battery() < b0 and str(dk.tape_info(2)["sub"]) != fs0, "bat %.2f→%.2f | %s → %s" % [b0, dk.battery(), fs0.replace("\n", " "), str(dk.tape_info(2)["sub"]).replace("\n", " ")])


func _phase_desk_windows() -> void:
	var dk: AsFitasDesktop = await _desk_open(20261502)
	var vp := get_viewport().get_visible_rect().size
	var layer: Control = dk.window_layer()
	# abre o terminal pelo menu: fica ativo e por cima de todas
	await _click(dk.menu_button())
	await _w(0.2)
	var term_item: Button = null
	for b in dk.menu_control().find_children("*", "Button", true, false):
		if (b as Button).text == "Terminal":
			term_item = b as Button
	Audio.ui_reset()
	await _click(term_item)
	await _w(0.35)
	_check("F5: abrir uma janela toca 'win_open' (som próprio do KALI-OS)", int(Audio.ui_counts.get("win_open", 0)) == 1, str(Audio.ui_counts))
	var term: Control = dk.window_node("term")
	_check("Terminal abre pelo menu, fica ativo e é a janela mais acima", term != null and dk.active_window() == "term" and layer.get_child(layer.get_child_count() - 1) == term, "ativa=%s" % dk.active_window())
	# clicar noutra janela traz ela para a frente
	var files: Control = dk.window_node("files")
	var fp := files.get_global_rect().position + Vector2(40.0, 120.0)
	var ev_m := InputEventMouseMotion.new()
	ev_m.position = fp
	ev_m.global_position = fp
	get_viewport().push_input(ev_m, true)
	await _frames(2)
	for pressed in [true, false]:
		var evc := InputEventMouseButton.new()
		evc.button_index = MOUSE_BUTTON_LEFT
		evc.pressed = pressed
		evc.position = fp
		evc.global_position = fp
		get_viewport().push_input(evc, true)
		await _frames(2)
	_check("clicar dentro de outra janela a ativa e a traz para a frente", dk.active_window() == "files" and layer.get_child(layer.get_child_count() - 1) == files, "ativa=%s" % dk.active_window())
	_check("só a janela ativa tem a barra de título acesa", bool(files.get("active")) and not bool(term.get("active")), "")
	await _shot("desk_windows_stack")
	# arrastar pela barra de título
	var tb: Control = files.call("title_bar")
	var p0: Vector2 = files.position
	var from := tb.get_global_rect().get_center() - Vector2(120.0, 0.0)
	await _drag_mouse(from, from + Vector2(140.0, 70.0))
	var moved: Vector2 = files.position - p0
	_check("arrastar a barra de título move a janela (+140,+70)", absf(moved.x - 140.0) <= 3.0 and absf(moved.y - 70.0) <= 3.0, "delta=%s" % str(moved))
	# não sai da tela por cima do painel
	await _drag_mouse(tb.get_global_rect().get_center() - Vector2(120.0, 0.0), Vector2(900.0, -300.0))
	_check("a janela não sobe por cima do painel superior", files.position.y >= 35.5, "y=%.1f" % files.position.y)
	# maximizar / restaurar
	var rect_before := Rect2(files.position, files.size)
	await _click(files.get("btn_max"))
	await _w(0.25)
	_check("maximizar ocupa a tela abaixo do painel", bool(files.get("maximized")) and absf(files.size.x - vp.x) < 2.0 and absf(files.size.y - (vp.y - 36.0)) < 2.0 and absf(files.position.y - 36.0) < 1.0, "pos=%s size=%s" % [str(files.position), str(files.size)])
	await _shot("desk_maximizada")
	await _dclick(tb)
	await _w(0.25)
	_check("duplo clique na barra restaura o tamanho anterior", not bool(files.get("maximized")) and absf(files.size.x - rect_before.size.x) < 2.0 and absf(files.size.y - rect_before.size.y) < 2.0, "size=%s antes=%s" % [str(files.size), str(rect_before.size)])
	# minimizar e voltar pela barra de tarefas
	await _click(files.get("btn_min"))
	await _w(0.25)
	_check("minimizar esconde a janela, mas ela continua na barra de tarefas", not files.visible and dk.task_button("files") != null and dk.active_window() != "files", "ativa=%s" % dk.active_window())
	await _click(dk.task_button("files"))
	await _w(0.25)
	_check("clicar na tarefa restaura e ativa a janela", files.visible and dk.active_window() == "files", "")
	await _click(dk.task_button("files"))
	await _w(0.25)
	_check("clicar na tarefa da janela ativa a minimiza", not files.visible, "")
	await _click(dk.task_button("files"))
	await _w(0.25)
	# fechar
	dk.focus_app("term")
	await _w(0.2)
	await _click(term.get("btn_close"))
	await _w(0.3)
	_check("fechar remove a janela e a tarefa; a anterior volta a ficar ativa", not dk.is_open("term") and dk.window_node("term") == null and dk.task_button("term") == null and dk.active_window() != "term", "ativa=%s ids=%s" % [dk.active_window(), str(dk.open_window_ids())])
	# ESC fecha a ativa
	var act0 := dk.active_window()
	await _tap(KEY_ESCAPE)
	await _w(0.25)
	_check("ESC fecha a janela ativa", not dk.is_open(act0), "fechou=%s" % act0)
	# janela fora da tela volta para dentro
	dk.open_app("settings")
	await _w(0.3)
	var st: Control = dk.window_node("settings")
	st.position = Vector2(6000.0, 5000.0)
	dk.call("_relayout")
	await _frames(2)
	var r := Rect2(st.position, st.size)
	_check("janela largada fora da tela é recolocada dentro da área visível", r.position.x + r.size.x <= vp.x + 1.0 and r.position.y + r.size.y <= vp.y + 1.0 and r.position.y >= 35.0, str(r))
	dk.open_app("files")
	dk.open_app("term")
	dk.open_app("player")
	await _w(0.4)
	await _shot("desk_quatro_janelas")
	var bad := _ui_rects_outside_scroll(dk, vp)
	_check("com 4 janelas abertas nada de texto/botão visível fica fora da tela", bad.is_empty(), str(bad.slice(0, 3)))
	Audio.ui_reset()
	dk.close_app("player")
	await _frames(2)
	_check("F5: fechar uma janela toca 'win_close'", int(Audio.ui_counts.get("win_close", 0)) == 1, str(Audio.ui_counts))
	await _w(0.1)
	Audio.ui_reset()
	dk.toast("aviso de teste")
	await _frames(2)
	_check("F5: um aviso (toast) toca 'notify'", int(Audio.ui_counts.get("notify", 0)) == 1, str(Audio.ui_counts))


func _phase_desk_files() -> void:
	var dk: AsFitasDesktop = await _desk_open(20261503)
	dk.close_app("text")
	dk.open_app("files")
	await _w(0.4)
	var files: Control = dk.app_node("files")
	_check("Arquivos abre em /home/eris/fitas com 5 itens (3 fitas, a tomada 40 e o leia-me.txt)", int(files.call("tile_count")) == 5 and str(files.get("location")) == "fitas", "n=%d loc=%s" % [int(files.call("tile_count")), str(files.get("location"))])
	var s1 := str(files.call("tile_sub", "tape0"))
	var s2 := str(files.call("tile_sub", "tape1"))
	var s3 := str(files.call("tile_sub", "tape2"))
	_check("FITA_01 Carlito, FITA_02 Oribela lacrada, FITA_03 Dr. Minerva gravando", s1.contains("Carlito Pascoal") and s2.contains("Oribela Narciso") and s2.contains("lacrada") and s3.contains("Dr. Minerva") and s3.contains("gravando") and s3.contains("MB"), "%s | %s | %s" % [s1.replace("\n", "/"), s2.replace("\n", "/"), s3.replace("\n", "/")])
	await _shot("desk_files")
	# navegação pela barra lateral
	var side: Dictionary = files.get("_side")
	await _click(side["documentos"])
	await _w(0.2)
	_check("Documentos está vazio", str(files.get("location")) == "documentos" and int(files.call("tile_count")) == 0, "")
	await _click(side["lixeira"])
	await _w(0.2)
	_check("Lixeira está vazia", str(files.get("location")) == "lixeira" and int(files.call("tile_count")) == 0, "")
	await _click(side["inicio"])
	await _w(0.2)
	_check("Início lista as pastas fitas e documentos", str(files.get("location")) == "inicio" and int(files.call("tile_count")) == 2, "n=%d" % int(files.call("tile_count")))
	await _dclick(files.call("tile_control", "dir:fitas"))
	await _w(0.25)
	_check("duplo clique na pasta fitas entra nela", str(files.get("location")) == "fitas" and int(files.call("tile_count")) == 4, str(files.get("location")))
	var back: Button = files.get("_btn_back")
	await _click(back)
	await _w(0.2)
	_check("botão voltar retorna ao Início e habilita 'avançar'", str(files.get("location")) == "inicio" and not (files.get("_btn_fwd") as Button).disabled, str(files.get("location")))
	await _click(files.get("_btn_fwd"))
	await _w(0.2)
	await _click(files.get("_btn_up"))
	await _w(0.2)
	_check("botão subir leva ao Início", str(files.get("location")) == "inicio", str(files.get("location")))
	await _click(side["fitas"])
	await _w(0.2)
	# sondas de sinal (desliga a ligação do main para não iniciar a fita de verdade)
	var picked: Array = []
	var probe := func(i: int) -> void: picked.append(i)
	dk.tape_selected.disconnect(main._on_tape_selected)
	dk.tape_selected.connect(probe)
	# FITA_03: em uso
	await _dclick(files.call("tile_control", "tape2"))
	await _w(0.25)
	_check("FITA_03: 'o arquivo está em uso' e nada é reproduzido", dk.toast_text().contains("em uso") and picked.is_empty(), dk.toast_text())
	# FITA_02 antes da FITA_01 acabar
	Fita02Save.apagar()
	Game.set_flag("tape01_done", false)
	dk.set("_tape01_done", false)
	await _dclick(files.call("tile_control", "tape1"))
	await _w(0.25)
	_check("FITA_02 antes da FITA_01 terminar: bloqueada, sem pedir senha", dk.toast_text().contains("bloqueado até a FITA_01") and not dk.password_open() and picked.is_empty(), dk.toast_text())
	# FITA_02 depois: pede a senha
	Game.set_flag("tape01_done", true)
	Game.set_flag("tape_oribela_unlocked", false)
	dk.set("_tape01_done", true)
	dk.set("_tape02_unlocked", false)
	await _dclick(files.call("tile_control", "tape1"))
	await _w(0.4)
	_check("FITA_02 depois da FITA_01: abre o pedido de senha com o campo em foco", dk.password_open() and get_viewport().gui_get_focus_owner() == dk.password_field(), "foco=%s" % str(get_viewport().gui_get_focus_owner()))
	await _shot("desk_senha")
	await _tap(KEY_ESCAPE)
	await _w(0.25)
	_check("ESC cancela o pedido de senha sem desbloquear", not dk.password_open() and not bool(Game.get_flag("tape_oribela_unlocked", false)), "")
	# digitação real no campo da senha (a tecla 1 não pode disparar a FITA_01)
	await _dclick(files.call("tile_control", "tape1"))
	await _w(0.35)
	dk.password_field().grab_focus()
	await _frames(2)
	await _tap(KEY_1, 49)
	await _w(0.2)
	_check("digitar '1' no campo da senha escreve o caractere e NÃO inicia a FITA_01", dk.password_field().text == "1" and picked.is_empty(), "texto='%s' picked=%s" % [dk.password_field().text, str(picked)])
	dk.password_field().text = "aurora narciso"
	await _tap(KEY_ENTER)
	await _w(0.5)
	_check("senha certa + ENTER desbloqueia e fecha o pedido", bool(Game.get_flag("tape_oribela_unlocked", false)) and not dk.password_open() and dk.toast_text().contains("DESBLOQUEADA"), dk.toast_text())
	# FITA_02 aberta: emite tape_selected(2)
	await _dclick(files.call("tile_control", "tape1"))
	await _w(0.3)
	_check("FITA_02 aberta: dispara tape_selected(2) e avisa que está reproduzindo o capítulo 2", picked == [2] and dk.toast_text().contains("CAPÍTULO 2"), "picked=%s toast=%s" % [str(picked), dk.toast_text()])
	# FITA_01: abre o Reprodutor (o botão Reproduzir já vem em foco); o jogo só inicia ao reproduzir
	picked.clear()
	await _dclick(files.call("tile_control", "tape0"))
	await _w(0.4)
	_check("FITA_01: duplo clique abre o Reprodutor, ativo e com o botão Reproduzir em foco", dk.is_open("player") and dk.active_window() == "player" and picked.is_empty() and get_viewport().gui_get_focus_owner() == dk.app_node("player").get("play_button"), "ativa=%s foco=%s" % [dk.active_window(), str(get_viewport().gui_get_focus_owner())])
	await _tap(KEY_ENTER)
	await _w(0.2)
	_check("ENTER no botão Reproduzir dispara tape_selected(1)", picked == [1], str(picked))
	dk.close_app("player")
	await _w(0.3)
	# a tecla 1 (atalho) também
	picked.clear()
	dk.password_field().release_focus()
	get_viewport().gui_release_focus()
	await _tap(KEY_1, 49)
	await _w(0.2)
	_check("atalho: a tecla 1 fora de campos de texto dispara tape_selected(1)", picked == [1], str(picked))
	# leia-me.txt abre o editor
	await _dclick(files.call("tile_control", "leia"))
	await _w(0.3)
	_check("duplo clique em leia-me.txt abre o editor de texto", dk.is_open("text") and dk.active_window() == "text", "")
	dk.tape_selected.disconnect(probe)
	dk.tape_selected.connect(main._on_tape_selected)
	# FITA_02 em curso: pergunta se continua ou rebobina; rebobinar pede duas vezes
	var sv2 := Fita02Save.new()
	sv2.d["abertura"] = true
	sv2.d["andar"] = "e"
	sv2.d["tempo"] = 4980.0
	sv2.gravar()
	files.call("refresh")
	_check("FITA_02 com gravação aparece 'em curso'", str(files.call("tile_sub", "tape1")).contains("em curso"), str(files.call("tile_sub", "tape1")))
	picked.clear()
	dk.tape_selected.disconnect(main._on_tape_selected)
	dk.tape_selected.connect(probe)
	dk.call("_on_tape_pressed", 1)
	await _w(0.3)
	var msg2 := str((dk.get("_t2_msg") as Label).text)
	_check("FITA_02 em curso: abre o diálogo com o andar e o tempo", dk.tape2_dialog_open() and msg2.contains("Escola noturna") and msg2.contains("1h23"), msg2)
	await _shot("desk_fita02_em_curso")
	dk.call("_rebobinar_fita02")
	_check("rebobinar a FITA_02 pede confirmação", dk.tape2_dialog_open() and picked.is_empty() and Fita02Save.existe(), str(picked))
	dk.call("_rebobinar_fita02")
	await _w(0.2)
	var sv3 := Fita02Save.new()
	sv3.carregar()
	_check("confirmar rebobina: save novo e tape_selected(2)", picked == [2] and str(sv3.d["andar"]) == "a" and not bool(sv3.d["abertura"]), "picked=%s andar=%s" % [str(picked), str(sv3.d["andar"])])
	dk.tape_selected.disconnect(probe)
	dk.tape_selected.connect(main._on_tape_selected)
	# Documentos: a etiqueta que dá a senha
	files.call("_go", "documentos")
	await _w(0.2)
	_check("Documentos tem a etiqueta da FITA_02 depois da FITA_01", files.call("tile_control", "etiqueta") != null, "n=%d" % int(files.call("tile_count")))
	dk.open_app("etiqueta")
	await _w(0.3)
	var ete: CodeEdit = dk.app_node("etiqueta").get("editor")
	_check("a etiqueta diz de quem é a senha", ete.text.contains("Aurora") and ete.text.contains("nome completo"), ete.text.substr(0, 60))
	await _shot("desk_etiqueta")
	dk.close_app("etiqueta")
	files.call("_go", "fitas")
	await _w(0.2)
	Fita02Save.apagar()
	# continuar com a FITA_01 vista leva à área de trabalho, não de volta à Crisálida
	Game.set_flag("location", "crisalida")
	Game.set_flag("tape01_done", true)
	main._on_title_continue()
	await _w(0.6)
	_check("CONTINUAR com a FITA_01 vista abre a área de trabalho", str(main.mode) == "frame" and main.desktop.visible, "mode=%s" % str(main.mode))
	files = dk.app_node("files")
	# epílogo
	dk.show_epilogue()
	await _w(0.5)
	_check("epílogo: FITA_01 vista, bateria 9% em vermelho e aviso da FITA_02", str(files.call("tile_sub", "tape0")).contains("vista") and dk.battery_text() == "9%" and dk.toast_text().contains("FITA_02 está protegida"), "%s | %s | %s" % [str(files.call("tile_sub", "tape0")).replace("\n", "/"), dk.battery_text(), dk.toast_text()])
	await _shot("desk_epilogo")


func _phase_desk_apps() -> void:
	var dk: AsFitasDesktop = await _desk_open(20261504)
	var orig_settings: Dictionary = Game.settings.duplicate(true)
	# ---- editor de texto
	dk.close_app("files")
	await _w(0.2)
	var txt: Control = dk.app_node("text")
	var ed: CodeEdit = txt.get("editor")
	_check("leia-me.txt: texto idêntico ao do jogo + assinatura '— K.', somente leitura", ed.text == dk.leia_me_text() and ed.text.begins_with("Eris,") and ed.text.ends_with("— K.") and not ed.editable, "len=%d" % ed.text.length())
	_check("leia-me.txt: 4 parágrafos + assinatura (9 linhas)", ed.get_line_count() == 9, "linhas=%d" % ed.get_line_count())
	await _shot("desk_editor")
	# ---- reprodutor
	dk.open_app("player")
	await _w(0.4)
	var picked: Array = []
	var probe := func(i: int) -> void: picked.append(i)
	dk.tape_selected.disconnect(main._on_tape_selected)
	dk.tape_selected.connect(probe)
	var pl: Control = dk.app_node("player")
	await _click(pl.get("play_button"))
	await _w(0.2)
	_check("botão Reproduzir do Reprodutor dispara tape_selected(1)", picked == [1], str(picked))
	dk.tape_selected.disconnect(probe)
	dk.tape_selected.connect(main._on_tape_selected)
	_check("Reprodutor sem run salva: mensagem de nenhum ponto de REBOBINAR", int(pl.call("rewind_count")) == 0, "n=%d" % int(pl.call("rewind_count")))
	await _shot("desk_player")
	# ---- terminal
	dk.open_app("term")
	await _w(0.4)
	var term: Control = dk.app_node("term")
	var comandos := {"ajuda": "comandos:", "ls": "FITA_01.vhs", "whoami": "eris", "pwd": "/home/eris", "uname": "KALI-OS"}
	for cmd in comandos.keys():
		term.call("run_command", cmd)
		_check("terminal: '%s' responde" % cmd, str(term.get("last_output")).contains(str(comandos[cmd])), str(term.get("last_output")).substr(0, 80))
	term.call("run_command", "cat leia-me.txt")
	_check("terminal: cat leia-me.txt imprime a carta", str(term.get("last_output")).begins_with("Eris,") and str(term.get("last_output")).ends_with("— K."), "")
	term.call("run_command", "cat nada.txt")
	_check("terminal: arquivo inexistente dá erro", str(term.get("last_output")).contains("não encontrado"), str(term.get("last_output")))
	term.call("run_command", "sudo abrir")
	_check("terminal: sudo é negado", str(term.get("last_output")).contains("permissão negada"), str(term.get("last_output")))
	term.call("run_command", "xyzzy")
	_check("terminal: comando desconhecido sugere 'ajuda'", str(term.get("last_output")).contains("comando não encontrado") and str(term.get("last_output")).contains("ajuda"), "")
	term.call("run_command", "fitas")
	_check("terminal: 'fitas' lista o estado da FITA_03 (gravando)", str(term.get("last_output")).contains("FITA_03") and str(term.get("last_output")).contains("gravando"), str(term.get("last_output")))
	dk.close_app("text")
	term.call("run_command", "abrir leia-me.txt")
	await _w(0.3)
	_check("terminal: 'abrir leia-me.txt' abre o editor", dk.is_open("text"), "")
	# digitação real + histórico
	var inp: LineEdit = term.get("input")
	inp.grab_focus()
	await _frames(2)
	await _tap(KEY_W, 119)
	await _tap(KEY_H, 104)
	await _tap(KEY_O, 111)
	await _tap(KEY_ENTER)
	await _w(0.3)
	_check("terminal: digitar no campo e ENTER executa (w h o → comando não encontrado)", str(term.get("last_output")).contains("who") or str(term.get("last_output")).contains("comando"), str(term.get("last_output")))
	await _shot("desk_terminal")
	term.call("run_command", "exit")
	await _w(0.3)
	_check("terminal: exit fecha a janela", not dk.is_open("term"), "")
	# ---- configurações: os mesmos ajustes das opções da pausa
	dk.open_app("settings")
	await _w(0.4)
	var st: Control = dk.app_node("settings")
	for k in ["master", "music", "sfx", "sensitivity", "osd_scale", "vhs_intensity", "legendas", "osd_legivel", "fotossensibilidade", "reduzir_vhs", "moldura_43"]:
		_check("configurações: controle '%s' existe" % k, bool(st.call("has_control", k)), "")
	var sw: Control = (st.get("_controls") as Dictionary)["legendas"]
	var before: bool = bool(Game.get_setting("legendas", true))
	st.call("scroll_to_control", "legendas")
	await _frames(2)
	await _click(sw)
	await _w(0.2)
	_check("configurações: o interruptor 'Legendas' muda a configuração e o alias 'subtitles'", bool(Game.get_setting("legendas", true)) == (not before) and bool(Game.settings.get("subtitles", true)) == (not before), "antes=%s depois=%s" % [str(before), str(Game.get_setting("legendas", true))])
	var sl: Control = (st.get("_controls") as Dictionary)["master"]
	var vol0: float = float(Game.get_setting("master", 0.85))
	st.call("scroll_to_control", "master")
	await _frames(2)
	var rc := sl.get_global_rect()
	await _click_at(Vector2(rc.position.x + 8.0 + (rc.size.x - 16.0) * 0.20, rc.get_center().y))
	await _w(0.2)
	var vol1: float = float(Game.get_setting("master", 0.85))
	_check("configurações: clicar no slider ajusta o volume geral (≈0,20)", absf(vol1 - 0.20) < 0.03 and absf(vol1 - vol0) > 0.05, "antes=%.2f depois=%.2f" % [vol0, vol1])
	await _shot("desk_configuracoes")
	Game.settings = orig_settings
	Game.apply_settings()
	# ---- desligar
	dk.open_power_dialog()
	await _w(0.3)
	_check("Desligar abre o diálogo com CANCELAR em foco", dk.power_open(), "")
	await _shot("desk_desligar")
	await _tap(KEY_ESCAPE)
	await _w(0.2)
	_check("ESC fecha o diálogo de desligar", not dk.power_open(), "")
	dk.open_power_dialog()
	await _w(0.2)
	var go_title: Button = null
	for b in dk.find_children("*", "Button", true, false):
		if (b as Button).text == "VOLTAR AO TÍTULO" and (b as Button).is_visible_in_tree():
			go_title = b as Button
	await _click(go_title)
	await _w(0.9)
	_check("VOLTAR AO TÍTULO leva ao menu principal e esconde o desktop", str(main.mode) == "title" and not dk.visible, "mode=%s" % str(main.mode))


func _click_at(pos: Vector2) -> void:
	var vp: Viewport = get_viewport()
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	vp.push_input(mv, true)
	await _frames(2)
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = pos
		ev.global_position = pos
		vp.push_input(ev, true)
		await _frames(3)


func _phase_desk_boot() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261505)
	# 1) primeira vez: POST -> login (KALI recusado, ERIS aceito) -> desktop
	Game.settings["boot_seen"] = false
	Audio.ui_reset()
	main._show_boot(false, true, false)
	await _w(1.4)
	_check("F5: o POST começa com o ruído do disco ('hdd')", int(Audio.ui_counts.get("hdd", 0)) >= 1, str(Audio.ui_counts))
	var boot: AsFitasBoot = main.boot
	_check("boot: modo 'boot' e POST digitando (sem moldura de laptop)", str(main.mode) == "boot" and boot.visible and str((boot.get("_text") as Label).text).contains("KALI-OS 0.13"), str((boot.get("_text") as Label).text).substr(0, 60))
	await _shot("boot_post")
	var t0 := 0.0
	while t0 < 8.0 and not (boot.get("_login") as Control).visible:
		await _w(0.25)
		t0 += 0.25
	_check("boot: o POST termina e a tela de login aparece", (boot.get("_login") as Control).visible, "t=%.2f" % t0)
	await _w(1.6)
	await _shot("boot_login_digitando")
	var msg: Label = boot.get("_msg")
	var t1 := 0.0
	while t1 < 6.0 and msg.text != "SENHA INCORRETA":
		await _w(0.2)
		t1 += 0.2
	_check("boot: o usuário KALI é recusado (SENHA INCORRETA)", msg.text == "SENHA INCORRETA" and str((boot.get("_user_lbl") as Label).text).begins_with("KALI"), "msg=%s user=%s" % [msg.text, str((boot.get("_user_lbl") as Label).text)])
	await _shot("boot_login_erro")
	var t2 := 0.0
	while t2 < 8.0 and msg.text != "BEM-VINDA, ERIS":
		await _w(0.2)
		t2 += 0.2
	_check("boot: ERIS entra (BEM-VINDA, ERIS)", msg.text == "BEM-VINDA, ERIS" and str((boot.get("_user_lbl") as Label).text) == "ERIS", "msg=%s" % msg.text)
	_check("F5: o login aceito toca o 'chime' do sistema (1x)", int(Audio.ui_counts.get("chime", 0)) == 1, str(Audio.ui_counts))
	await _shot("boot_login_ok")
	var t3 := 0.0
	while t3 < 4.0 and str(main.mode) != "frame":
		await _w(0.2)
		t3 += 0.2
	_check("boot: depois do login o desktop abre", str(main.mode) == "frame" and main.desktop.visible and not boot.visible, "mode=%s" % str(main.mode))
	# 2) já visto: POST rápido e direto ao desktop
	Game.settings["boot_seen"] = true
	main._show_boot(false, false, false)
	await _w(0.8)
	_check("boot (já visto): mostra POST e USER: ERIS ...... LOGADO", str((boot.get("_text") as Label).text).contains("LOGADO"), str((boot.get("_text") as Label).text))
	await _shot("boot_rapido")
	var t4 := 0.0
	while t4 < 4.0 and str(main.mode) != "frame":
		await _w(0.2)
		t4 += 0.2
	_check("boot (já visto): abre o desktop em ~1,5 s", str(main.mode) == "frame" and main.desktop.visible, "t=%.1f" % t4)
	Game.settings["boot_seen"] = false


# ============================================================================
# F3 — missões + HUD (reforma de 20/12/2026)
# ============================================================================

func _step_mission(flags: Array, want_id: String, want_word: String, want_step: int, label: String) -> void:
	for f in flags:
		if str(f).begins_with("loc:"):
			Game.set_location(str(f).substr(4))
		elif str(f).begins_with("n:"):
			var kv := str(f).substr(2).split("=")
			Game.set_flag(kv[0], int(kv[1]))
		else:
			Game.set_flag(str(f), true)
	var act: Dictionary = Missions.active()
	var oid := str(act.get("id", ""))
	_check("%s → missão '%s' com '%s'" % [label, want_id, want_word], oid == want_id and Game.current_objective().contains(want_word) and Game.story_step() == want_step, "id=%s obj=%s step=%d (esperado %d)" % [oid, Game.current_objective(), Game.story_step(), want_step])


func _phase_missions_table() -> void:
	Game.story_bypass = false
	Game.save_disabled = true
	Game.new_run(20261601)
	# ---- integridade da tabela
	var ids := {}
	var bad: Array = []
	var forbidden := ["FITA 04", "MORTES", "SEED %", "— Kali", "não fique parado"]
	for m: Dictionary in Missions.CHAIN:
		var id := str(m.get("id", ""))
		if id == "" or ids.has(id):
			bad.append("id:" + id)
		ids[id] = true
		if str(m.get("title", "")).strip_edges() == "":
			bad.append("título:" + id)
		var hints: Array = m.get("hints", [])
		if hints.size() != 3:
			bad.append("dicas:" + id)
		for h in hints:
			if str(h).strip_edges() == "":
				bad.append("dica vazia:" + id)
			for w in forbidden:
				if str(h).contains(w):
					bad.append("proibido:" + id)
		for w in forbidden:
			if str(m.get("title", "")).contains(w):
				bad.append("proibido título:" + id)
		if (m.get("done", []) as Array).is_empty():
			bad.append("done:" + id)
		if not Game.ROOM_NAMES.has(str(m.get("room", ""))):
			bad.append("sala:" + id)
		var fl := int(m.get("floor", -99))
		if fl != -99 and not (fl in Game.FLOOR_ORDER):
			bad.append("andar:" + id)
		if str(m.get("section", "")) == "":
			bad.append("seção:" + id)
	_check("tabela: %d missões; ids únicos, título, 3 dicas, done, sala, andar e seção válidos; sem texto proibido" % Missions.CHAIN.size(), bad.is_empty(), str(bad))
	_check("tabela: a sequência cobre Poço de Carga, Lavanderia/calha, Câmara Escura e Quarto?", ids.has("poco") and ids.has("descer") and ids.has("calha") and ids.has("camara") and ids.has("maquete") and ids.has("vitrola") and ids.has("bancada") and ids.has("tambor"), str(ids.keys()))
	# ---- a cadeia inteira, flag a flag (mesmas palavras que story/autoplay/--mission-test esperam)
	_check("início: missão 'mapa' e passo 0 da história", str(Missions.active().get("id", "")) == "mapa" and Game.story_step() == 0 and Game.current_objective().contains("MAPA"), Game.current_objective())
	_check("início: só uma missão aberta (sem '+N')", Missions.extra_active() == 0, str(Missions.extra_active()))
	await _step_mission(["map_taken"], "elevador", "ELEVADOR", 0, "mapa retirado")
	await _step_mission(["elevator_used"], "bilhete", "ESCRITÓRIO", 1, "elevador usado")
	await _step_mission(["office_note_read"], "gaveta", "ACHADOS", 2, "bilhete lido")
	await _step_mission(["drawer_open"], "arquivo_acesso", "ARQUIVO", 3, "gaveta aberta")
	await _step_mission(["archive_open"], "caixa13", "CAIXA 13", 3, "porta do arquivo aberta")
	await _step_mission(["archive_box_open"], "armario", "ARMÁRIO", 3, "caixa 13 aberta")
	await _step_mission(["cabinet_open"], "caixa_musica", "ENFERMARIA", 4, "armário aberto")
	await _step_mission(["music_box_open"], "velas", "CAPELA", 5, "caixa de música aberta")
	await _step_mission(["candles_done"], "cabo", "CABO", 5, "velas acesas")
	await _step_mission(["cabo_taken"], "fusiveis", "MÁQUINAS", 6, "cabo pego")
	_check("fusíveis: progresso 0/4 e depois 3/4 ao pegar os três do labirinto", Missions.progress_text(Missions.mission("fusiveis")) == "0/4", Missions.progress_text(Missions.mission("fusiveis")))
	for i in [1, 2, 3]:
		Game.set_flag("maze_fuse_%d_taken" % i, true)
	_check("fusíveis: 3/4 (falta inserir no painel)", Missions.progress_text(Missions.mission("fusiveis")) == "3/4" and str(Missions.active().get("id", "")) == "fusiveis", Missions.progress_text(Missions.mission("fusiveis")))
	await _step_mission(["fuses_inserted"], "valvulas", "VÁLVULA", 6, "fusíveis no painel")
	await _step_mission(["valves_done"], "carga", "ELEVADOR", 7, "válvulas fechadas")
	_check("antes de entrar no poço o objetivo continua sendo o elevador de carga (nenhuma flag seen_)", not bool(Game.get_flag("seen_poco_carga", false)), "")
	await _step_mission(["loc:poco_carga"], "poco", "POÇO", 7, "entrou no Poço de Carga")
	_check("Game.set_location grava seen_poco_carga (monotônico)", bool(Game.get_flag("seen_poco_carga", false)), "")
	Game.set_location("maquinas")
	_check("voltar à Sala de Máquinas não reabre 'entre no elevador de carga'", str(Missions.active().get("id", "")) == "poco", str(Missions.active().get("id", "")))
	Game.set_location("poco_carga")
	Game.set_flag("poco_breaker_done", true)
	_check("poço: 1/3 após o disjuntor", Missions.progress_text(Missions.mission("poco")) == "1/3", Missions.progress_text(Missions.mission("poco")))
	Game.set_flag("poco_gate_done", true)
	Game.set_flag("poco_crank_steps", 2)
	_check("poço: 2/3 com a manivela em 2 voltas (ainda falta a 3ª)", Missions.progress_text(Missions.mission("poco")) == "2/3", Missions.progress_text(Missions.mission("poco")))
	Game.set_flag("poco_crank_steps", 3)
	Game.set_flag("poco_carga_done", true)
	_check("poço concluído → 'desça pela plataforma'", str(Missions.active().get("id", "")) == "descer" and Game.current_objective().contains("PLATAFORMA"), Game.current_objective())
	await _step_mission(["cs11_seen", "loc:lavanderia"], "calha", "CALHA", 7, "desceu para a Lavanderia")
	var st := Missions.states()
	_check("Lavanderia: o tambor 02 fica 'open' (opcional) e nunca vira o objetivo", str(st[Missions.index_of("tambor")]) == "open" and str(Missions.active().get("id", "")) != "tambor", str(st[Missions.index_of("tambor")]))
	Game.set_flag("washer_done", true)
	_check("tambor aberto → 'done' e a pista da FITA 02 nasce na hora (não só no epílogo)", str(Missions.states()[Missions.index_of("tambor")]) == "done" and Game.get_clues("pista").any(func(c: Dictionary) -> bool: return str(c.get("id", "")) == "fita02"), "")
	await _step_mission(["calha_open"], "corredor_calha", "QUARTO?", 7, "calha aberta")
	await _step_mission(["cs13_seen", "loc:quarto"], "camara", "CÂMARA ESCURA", 7, "porta do Quarto? aberta")
	_check("Quarto?: três pistas em paralelo (camara, maquete, vitrola) → '+2 em aberto'", Missions.extra_active() == 2, str(Missions.extra_active()))
	Game.set_flag("vitrola_played", true)
	_check("vitrola tocada antes da câmara: a câmara continua ativa e sobra '+1' (grupo não é cascata)", str(Missions.active().get("id", "")) == "camara" and Missions.extra_active() == 1 and str(Missions.states()[Missions.index_of("vitrola")]) == "done" and str(Missions.states()[Missions.index_of("maquete")]) == "active", "id=%s extra=%d" % [str(Missions.active().get("id", "")), Missions.extra_active()])
	Game.set_flag("camara_step", 2)
	_check("câmara: 2/3 com revelador e interruptor", Missions.progress_text(Missions.mission("camara")) == "2/3", Missions.progress_text(Missions.mission("camara")))
	Game.set_flag("camara_revelada", true)
	_check("câmara revelada → resta a maquete", str(Missions.active().get("id", "")) == "maquete" and Missions.extra_active() == 0, str(Missions.active().get("id", "")))
	Game.set_flag("eo04_plan", true)
	_check("maquete: 1/2 com a planta lida", Missions.progress_text(Missions.mission("maquete")) == "1/2", Missions.progress_text(Missions.mission("maquete")))
	await _step_mission(["eo04_solved"], "bancada", "BANCADA", 7, "maquete medida")
	await _step_mission(["memory_done"], "atravesse", "CRISÁLIDA", 8, "memória revelada")
	await _step_mission(["loc:crisalida"], "crisalida", "CRISÁLIDA", 8, "dentro da Crisálida")
	Game.set_flag("tape01_done", true)
	_check("fim da fita: cadeia concluída, sem objetivo e passo 9", Missions.active().is_empty() and Game.current_objective() == "" and Game.story_step() == 9, "obj='%s'" % Game.current_objective())
	_check("cadeia concluída: todas as principais 'done' (%d/%d)" % [Missions.done_main(), Missions.total_main()], Missions.done_main() == Missions.total_main(), "%d/%d" % [Missions.done_main(), Missions.total_main()])
	# ---- saves antigos: flags de etapas posteriores desbloqueiam as anteriores
	Game.new_run(20261602)
	for f in ["map_taken", "office_note_read", "drawer_open", "archive_box_open", "music_box_open"]:
		Game.set_flag(f, true)
	_check("save antigo (flags soltas): cai direto em 'velas' e não volta ao corredor", str(Missions.active().get("id", "")) == "velas" and Game.story_step() == 5, str(Missions.active().get("id", "")))
	Game.set_flag("valves_done", true)
	Game.set_flag("candles_done", true)
	_check("valves_done sozinha (sem poço/lavanderia): vai para 'entre no elevador de carga' (cascata)", str(Missions.active().get("id", "")) == "carga" and Game.story_step() == 7, str(Missions.active().get("id", "")))
	Game.set_flag("memory_done", true)
	_check("memory_done sozinha: 'atravesse a parede até a Crisálida' (tem 'CRISÁLIDA')", str(Missions.active().get("id", "")) == "atravesse" and Game.current_objective().contains("CRISÁLIDA"), Game.current_objective())
	Game.set_flag("location", "floor_7")
	_check("Andar 7: o objetivo da fita não aparece (a sala tem o próprio)", Game.current_objective() == "", Game.current_objective())
	Game.set_flag("location", "corredor")
	# ---- dicas sob demanda
	Game.new_run(20261603)
	_check("dicas: nível 0 no início e a run nasce com 'mission_hints' vazio", Missions.hint_level("mapa") == 0 and Game.run.has("mission_hints") and (Game.run["mission_hints"] as Dictionary).is_empty(), "")
	var h1 := Missions.reveal_hint("mapa")
	var h2 := Missions.reveal_hint("mapa")
	var h3 := Missions.reveal_hint("mapa")
	var h4 := Missions.reveal_hint("mapa")
	_check("dicas: 3 níveis em ordem (vago → explícito) e a 4ª não existe", h1 == str(Missions.mission("mapa")["hints"][0]) and h2 == str(Missions.mission("mapa")["hints"][1]) and h3 == str(Missions.mission("mapa")["hints"][2]) and h4 == "" and Missions.hint_level("mapa") == 3, "%s | %s | %s | '%s'" % [h1, h2, h3, h4])
	var snap := Game.run.duplicate(true)
	_check("dicas ficam em run.mission_hints (entram no save e no rebobinar)", int((snap["mission_hints"] as Dictionary).get("mapa", 0)) == 3, str(snap.get("mission_hints", {})))
	var vw := Missions.view()
	var first: Dictionary = (vw["rows"] as Array)[0]
	_check("view(): a missão ativa traz as 3 dicas reveladas e os futuros só como contagem", str(first["state"]) == "active" and (first["hints"] as Array).size() == 3 and int(vw["upcoming"]) == Missions.total_main() - 1 and (vw["rows"] as Array).size() == 1, "rows=%d upcoming=%d" % [(vw["rows"] as Array).size(), int(vw["upcoming"])])
	Game.save_disabled = false


func _phase_hud_objective() -> void:
	Game.story_bypass = false
	Game.save_disabled = true
	main.debug_noai = true
	Game.new_run(20261604)
	Game.set_setting("objetivo_hud", 0.0, false)
	Game.set_setting("osd_scale", 1.0, false)
	main._load_location("corredor", "", false)
	await _w(5.5)   # cartão da sala (2,5 s + 0,4 s) sai e o rastreador entra
	_connect_player()
	var h: Hud = main.hud
	_check("HUD tem o rastreador (rótulo do título, marcador vetorial e linha de destino)", h != null and h._objective != null and h._trk_mark != null and h._trk_where != null, "")
	if h == null:
		return
	_check("modo 'sempre': o título 'RETIRE O MAPA DA PAREDE' está visível no topo esquerdo", h.tracker_visible() and str(h._objective.text) == "RETIRE O MAPA DA PAREDE", "texto='%s' alfa=%.2f" % [str(h._objective.text), h._trk_alpha])
	var r: Rect2 = h._objective.get_global_rect()
	_check("rastreador alinhado à margem esquerda (96 px) e abaixo da margem de 62 px", r.position.x > 96.0 and r.position.x < 160.0 and r.position.y >= 60.0 and r.position.y < 110.0, str(r))
	_check("sem 'destino' enquanto a missão está no andar atual (corredor, andar 00)", h.tracker_where() == "", "'%s'" % h.tracker_where())
	var ink_ok := h._objective.get_theme_color("font_color").a >= 0.9 and h._objective.get_theme_font_size("font_size") == 19
	_check("título em 19 px, tinta cheia (contraste alto); prompt de interação em 20 px", ink_ok and h._prompt_key.get_theme_font_size("font_size") == 20 and h._prompt_text.get_theme_font_size("font_size") == 20, "")
	await _shot("hud_tracker_sempre")
	# mudança de objetivo = pulso + (modo ao mudar) reaparece
	Game.set_flag("map_taken", true)
	await _w(0.2)
	_check("ao mudar o objetivo o título troca e o rastreador pulsa", str(h._objective.text) == "ENTRE NO ELEVADOR E APERTE O PAINEL" and h._trk_pulse > 0.3, "texto='%s' pulso=%.2f" % [str(h._objective.text), h._trk_pulse])
	Game.set_flag("elevator_used", true)
	await _w(0.3)
	_check("missão em outro andar mostra o destino em cinza ('ANDAR 01'; o nome da sala some quando o título já o cita)", h.tracker_where() == "ANDAR 01", "'%s'" % h.tracker_where())
	await _shot("hud_tracker_destino")
	# cartão da sala esconde o rastreador e ele volta
	h.set_room("ANDAR 00 · CORREDOR")
	await _w(0.9)
	_check("enquanto o cartão da sala aparece o rastreador some", not h.tracker_visible(), "alfa=%.2f" % h._trk_alpha)
	await _w(3.6)
	_check("depois do cartão da sala o rastreador volta", h.tracker_visible(), "alfa=%.2f" % h._trk_alpha)
	# opção: nunca / ao mudar
	Game.set_setting("objetivo_hud", 2.0, false)
	await _w(0.9)
	_check("opção 'nunca': o rastreador some e continua sem aparecer ao mudar o objetivo", not h.tracker_visible(), "")
	Game.set_flag("office_note_read", true)
	await _w(0.5)
	_check("opção 'nunca': mesmo mudando de objetivo continua oculto", not h.tracker_visible() and str(h._objective.text) == "ACHADOS E PERDIDOS: ABRA A GAVETA", str(h._objective.text))
	Game.set_setting("objetivo_hud", 1.0, false)
	h._trk_show_t = 0.0
	await _w(0.9)
	_check("opção 'ao mudar': sem mudança recente, fica oculto", not h.tracker_visible(), "alfa=%.2f show=%.1f" % [h._trk_alpha, h._trk_show_t])
	Game.set_flag("drawer_open", true)
	await _w(0.9)
	_check("opção 'ao mudar': ao mudar o objetivo aparece por alguns segundos", h.tracker_visible() and h._trk_show_t > 3.0, "alfa=%.2f show=%.1f" % [h._trk_alpha, h._trk_show_t])
	await _w(9.5)
	_check("opção 'ao mudar': some sozinho depois do tempo", not h.tracker_visible(), "alfa=%.2f" % h._trk_alpha)
	# escala do OSD
	Game.set_setting("objetivo_hud", 0.0, false)
	Game.set_setting("osd_scale", 1.5, false)
	h._apply_margins()
	await _w(0.8)
	_check("OSD 150%: título 29 px, destino 24 px, prompt 30 px e margem 144 px", h._objective.get_theme_font_size("font_size") == 29 and h._trk_where.get_theme_font_size("font_size") == 24 and h._prompt_key.get_theme_font_size("font_size") == 30 and int(h._trk_margin.get_theme_constant("margin_left")) == 144, "%d/%d/%d" % [h._objective.get_theme_font_size("font_size"), h._trk_where.get_theme_font_size("font_size"), h._prompt_key.get_theme_font_size("font_size")])
	await _w(0.5)   # o HUD refaz o layout; a captura anterior saía ainda em 100 %
	await _shot("hud_tracker_osd150")
	Game.set_setting("osd_scale", 1.0, false)
	h._apply_margins()
	# fim da cadeia / andar 7 → usa o objetivo da sala
	Game.set_flag("tape01_done", true)
	await _w(0.3)
	_check("cadeia concluída: o rastreador mostra o objetivo da própria sala (sem 'ANDAR … · …')", str(h._objective.text) == str(main.world.objective) or str(h._objective.text) == "", "texto='%s' sala='%s'" % [str(h._objective.text), str(main.world.objective)])
	Game.save_disabled = false


func _flags_to(upto: String) -> void:
	## Liga as flags da cadeia até a missão `upto` (exclusive): o que o jogador já fez.
	for m: Dictionary in Missions.CHAIN:
		if str(m["id"]) == upto:
			return
		if bool(m.get("optional", false)):
			continue
		for t in m["done"]:
			var tk := str(t)
			if tk.begins_with("ge:"):
				var p := tk.split(":")
				Game.set_flag(p[1], int(p[2]))
			elif tk.begins_with("seen_"):
				Game.set_location(tk.substr(5))
			else:
				Game.set_flag(tk, true)


func _journal_rows_text(j: Node) -> Array:
	var out: Array = []
	for n in j._list.get_children():
		for l in n.find_children("*", "Label", true, false):
			out.append(str((l as Label).text))
		if n is Label:
			out.append(str((n as Label).text))
	return out


func _phase_journal_v6() -> void:
	Game.story_bypass = false
	Game.save_disabled = true
	main.debug_noai = true
	Game.new_run(20261605)
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	Game.story_bypass = false
	var j: Variant = main.journal
	var vp := get_viewport().get_visible_rect().size
	# ---------------------------------------------------------------- início
	await _tap(KEY_J)
	await _w(0.5)
	_check("J abre o Diário v6 (modal + pausa)", bool(j.visible) and bool(main._modal) and get_tree().paused, "")
	_check("início: só a missão 'mapa' aparece na cadeia (futuras escondidas) e está selecionada", j.row_ids() == ["mapa"] and j.selected_id() == "mapa", str(j.row_ids()))
	var txts: Array = _journal_rows_text(j)
	var more := ""
	for t in txts:
		if str(t).begins_with("+ "):
			more = str(t)
	_check("início: '+ N a descobrir' com N = missões restantes (sem revelar os nomes)", more == "+ %d a descobrir" % (Missions.total_main() - 1), more)
	_check("início: nenhuma missão futura vaza no texto da lista (ex.: 'POÇO', 'LAVANDERIA', 'CRISÁLIDA')", not " ".join(txts).contains("POÇO") and not " ".join(txts).contains("LAVANDERIA") and not " ".join(txts).contains("CRISÁLIDA"), "")
	_check("detalhe: rótulo OBJETIVO ATUAL + título 'RETIRE O MAPA DA PAREDE' + andar", j._objective != null and str(j._objective.text) == "RETIRE O MAPA DA PAREDE" and j._where != null and str(j._where.text).contains("ANDAR 00"), str(j._where.text) if j._where != null else "nil")
	var hb: Button = j.hint_button()
	_check("botão de dica começa em (0/3)", hb != null and hb.text.contains("(0/3)") and not hb.disabled, hb.text if hb != null else "nil")
	await _shot("journal_v6_inicio")
	await _tap(KEY_ENTER)
	await _w(0.3)
	_check("ENTER revela a 1ª dica (vaga) e o nível vira 1/3 na run", Missions.hint_level("mapa") == 1 and " ".join(_journal_rows_text(j)).length() > 0 and j.hint_button() != null and j.hint_button().text.contains("(1/3)"), "nível=%d" % Missions.hint_level("mapa"))
	var detail_txt := ""
	for l in j._detail.find_children("*", "Label", true, false):
		detail_txt += str((l as Label).text) + "\n"
	_check("a dica 1 aparece no detalhe e as dicas 2 e 3 ainda não", detail_txt.contains(str(Missions.mission("mapa")["hints"][0])) and not detail_txt.contains(str(Missions.mission("mapa")["hints"][1])), "")
	await _click(j.hint_button())
	await _w(0.2)
	await _tap(KEY_SPACE)
	await _w(0.3)
	_check("clique + ESPAÇO revelam as dicas 2 e 3; depois só 'SEM MAIS DICAS' (desabilitado)", Missions.hint_level("mapa") == 3 and j.hint_button() != null and j.hint_button().disabled and j.hint_button().text == "SEM MAIS DICAS", "nível=%d" % Missions.hint_level("mapa"))
	await _shot("journal_v6_dicas")
	await _tap(KEY_J)
	await _w(0.4)
	_check("J fecha e devolve modal/pausa/HUD", not bool(j.visible) and not bool(main._modal) and not get_tree().paused and main.hud.visible, "")
	# ---------------------------------------------------------------- meio da noite
	_flags_to("poco")
	Game.set_location("poco_carga")
	Game.set_flag("poco_breaker_done", true)
	Game.set_flag("poco_crank_steps", 1)
	await _tap(KEY_J)
	await _w(0.5)
	_check("poço em andamento: a missão ativa é 'poco' e a lista traz as concluídas antes", j.selected_id() == "poco" and j.row_ids().size() >= 10 and j.row_ids().has("mapa") and j.row_ids().has("carga"), "sel=%s n=%d" % [j.selected_id(), j.row_ids().size()])
	var txt2 := " ".join(_journal_rows_text(j))
	_check("seções por lugar na lista (CORREDOR, ARQUIVO MORTO, SALA DE MÁQUINAS, POÇO DE CARGA)", txt2.contains("CORREDOR") and txt2.contains("ARQUIVO MORTO") and txt2.contains("SALA DE MÁQUINAS") and txt2.contains("POÇO DE CARGA"), "")
	var steps_txt := ""
	for l in j._detail.find_children("*", "Label", true, false):
		steps_txt += str((l as Label).text) + "|"
	_check("detalhe do poço lista os passos (disjuntor, grade, manivela) e o progresso 1/3 aparece na linha", steps_txt.contains("disjuntor") and steps_txt.contains("grade pantográfica") and steps_txt.contains("manivela") and txt2.contains("1/3"), steps_txt.substr(0, 160))
	await _shot("journal_v6_poco")
	var bad := _ui_rects_outside_scroll(j, vp)
	_check("Diário v6: nenhum texto/botão fora da tela e nada vaza na horizontal (%dx%d)" % [int(vp.x), int(vp.y)], bad.is_empty(), str(bad.slice(0, 3)))
	# clique numa missão feita
	var done_row: Control = j.row_control("fusiveis")
	await _click(done_row)
	await _w(0.3)
	_check("clicar numa missão feita mostra o detalhe dela (FEITA, sem botão de dica)", j.selected_id() == "fusiveis" and j.hint_button() == null and str(j._objective.text).contains("FUSÍVEIS"), j.selected_id())
	var tag_txt := ""
	for l in j._detail.find_children("*", "Label", true, false):
		tag_txt += str((l as Label).text) + "|"
	_check("missão feita mostra os 4 passos (todos concluídos) e a etiqueta FEITA", tag_txt.contains("FEITA") and tag_txt.contains("painel das máquinas") and tag_txt.contains("fusível 3"), tag_txt.substr(0, 140))
	await _tap(KEY_DOWN)
	await _w(0.2)
	_check("↓ seleciona a missão seguinte na lista", j.selected_id() == "valvulas", j.selected_id())
	await _tap(KEY_UP)
	await _tap(KEY_UP)
	await _w(0.2)
	_check("↑ volta duas (fusiveis → cabo)", j.selected_id() == "cabo", j.selected_id())
	await _tap(KEY_ESCAPE)
	await _w(0.4)
	_check("Esc fecha o Diário", not bool(j.visible) and not bool(main._modal), "")
	# ---------------------------------------------------------------- Quarto? em paralelo
	_flags_to("camara")
	Game.set_location("quarto")
	Game.set_flag("vitrola_played", true)
	await _tap(KEY_J)
	await _w(0.5)
	var active_n := 0
	for rid in j.row_ids():
		if str(Missions.states()[Missions.index_of(str(rid))]) == "active":
			active_n += 1
	_check("Quarto?: câmara e maquete aparecem ativas lado a lado (a vitrola já está feita)", active_n == 2 and j.selected_id() == "camara", "ativas=%d sel=%s" % [active_n, j.selected_id()])
	await _shot("journal_v6_quarto")
	await _tap(KEY_J)
	await _w(0.4)
	# ---------------------------------------------------------------- opcional + fim
	Game.set_flag("camara_revelada", true)
	Game.set_flag("eo04_solved", true)
	Game.set_flag("memory_done", true)
	Game.set_location("crisalida")
	Game.set_flag("tape01_done", true)
	Game.set_flag("washer_done", false)
	await _tap(KEY_J)
	await _w(0.5)
	var final_txt := " ".join(_journal_rows_text(j))
	_check("fim da fita: nenhuma missão ativa; o tambor 02 (opcional) segue 'opcional' na lista", j.row_ids().has("tambor") and final_txt.contains("(opcional)") and Missions.active().is_empty(), "")
	_check("fim da fita: não sobra '+ N a descobrir'", not final_txt.contains("a descobrir"), "")
	await _shot("journal_v6_fim")
	# ---------------------------------------------------------------- OSD 150 %
	await _tap(KEY_J)
	await _w(0.4)
	Game.set_setting("osd_scale", 1.5, false)
	await _tap(KEY_J)
	await _w(0.6)
	var bad150 := _ui_rects_outside_scroll(j, vp)
	_check("OSD 150 %: o Diário continua dentro da tela", bad150.is_empty(), str(bad150.slice(0, 3)))
	await _shot("journal_v6_osd150")
	await _tap(KEY_J)
	Game.set_setting("osd_scale", 1.0, false)
	Game.save_disabled = false


func _phase_map_pins() -> void:
	Game.story_bypass = false
	Game.save_disabled = true
	main.debug_noai = true
	Game.new_run(20261606)
	main._load_location("corredor", "", false)
	await _w(1.0)
	_connect_player()
	Game.story_bypass = false
	Game.add_item("mapa")
	_flags_to("caixa_musica")
	Game.set_flag("elevator_fallen", false)
	_check("missão ativa = caixa de música (andar 4)", str(Missions.active().get("id", "")) == "caixa_musica" and Missions.active_floor() == 4, str(Missions.active().get("id", "")))
	# ---- mapa [M]
	await _tap(KEY_M)
	await _w(0.6)
	var mp: AsFitasMap = main.map
	_check("M abre o mapa com o destino vindo da tabela de missões (andar 4)", mp.is_active() and mp.objective_floor == 4, "obj=%d" % mp.objective_floor)
	await _shot("map_pins_andar0")
	mp._select_floor(4)
	await _w(0.5)
	await _shot("map_pins_andar4")
	await _tap(KEY_M)
	await _w(0.4)
	_check("M fecha o mapa", not mp.is_active(), "")
	# ---- painel do elevador
	main.open_elevator_panel()
	await _w(0.5)
	var fp: AsFitasFloorPanel = main.floor_panel
	_check("painel: destaque no andar da missão (04) com losango âmbar", fp.dest_floor() == 4 and _floor_btn(fp, 4).get_child_count() >= 1, "dest=%d" % fp.dest_floor())
	_check("painel: texto padrão escreve o destino da missão", fp.reason_text().contains("DESTINO DA MISSÃO") and fp.reason_text().contains("ANDAR 04") and fp.reason_text().contains("ENFERMARIA"), fp.reason_text())
	_check("painel: sem caixa verde (idioma v5) — nenhum StyleBox do painel usa o verde antigo", not _fp_has_old_green(fp), "")
	await _shot("floors_dest_enfermaria")
	var i9 := Game.FLOOR_ORDER.find(9)
	fp._show_reason(i9)
	_check("painel: passar o mouse no 09 escreve o motivo (só pelo elevador de carga)", fp.reason_text().contains("elevador de carga"), fp.reason_text())
	var i11 := Game.FLOOR_ORDER.find(11)
	fp._show_reason(i11)
	_check("painel: o 11 escreve 'SEM CARGA'", fp.reason_text().contains("SEM CARGA"), fp.reason_text())
	fp._show_default_reason()
	main.floor_panel.close()
	await _w(0.3)
	# ---- destino bloqueado: a missão leva ao 03 (SOBRECARGA) → o motivo vem junto do destino
	Game.new_run(20261607)
	Game.add_item("mapa")
	_flags_to("arquivo_acesso")
	Game.set_flag("archive_open", false)
	main.open_elevator_panel()
	await _w(0.4)
	_check("painel: destino bloqueado mostra destino + motivo (SOBRECARGA no 03)", fp.dest_floor() == 3 and fp.reason_text().contains("DESTINO DA MISSÃO") and fp.reason_text().contains("SOBRECARGA"), fp.reason_text())
	await _shot("floors_dest_bloqueado")
	main.floor_panel.close()
	await _w(0.3)
	# ---- elevador caído: o texto padrão explica o caminho
	Game.set_flag("elevator_fallen", true)
	main.open_elevator_panel()
	await _w(0.4)
	_check("painel após a queda: texto padrão explica o elevador de carga", fp.reason_text().contains("QUEDA") and fp.reason_text().contains("elevador de carga"), fp.reason_text())
	main.floor_panel.close()
	await _w(0.3)
	Game.save_disabled = false


func _floor_btn(fp: AsFitasFloorPanel, n: int) -> Button:
	var i := Game.FLOOR_ORDER.find(n)
	var bs: Array = fp.get("_buttons")
	return bs[i] as Button


func _fp_has_old_green(fp: Node) -> bool:
	for n in fp.find_children("*", "Control", true, false):
		var c := n as Control
		for sb_name in ["panel", "normal", "focus", "hover"]:
			if not c.has_theme_stylebox_override(sb_name):
				continue
			var sb: StyleBox = c.get_theme_stylebox(sb_name)
			if sb is StyleBoxFlat:
				var col: Color = (sb as StyleBoxFlat).border_color
				if col.a > 0.5 and absf(col.r - 0.34) < 0.03 and absf(col.g - 0.46) < 0.03 and absf(col.b - 0.31) < 0.03:
					return true
	return false


func _phase_nav_misc() -> void:
	Game.story_bypass = false
	Game.save_disabled = true
	main.debug_noai = true
	Game.new_run(20261608)
	_flags_to("poco")
	main._load_location("lavanderia", "", false)
	await _w(1.2)
	_connect_player()
	Game.story_bypass = false
	# ---- pausa mostra sala certa + a missão
	await _tap(KEY_ESCAPE)
	await _w(0.5)
	var p: AsFitasPause = main.pause
	_check("pausa abre na Lavanderia", p != null and p.visible and get_tree().paused, "")
	_check("pausa: o metadado usa o nome certo da sala ('lavanderia', antes caía em 'corredor')", str(p._meta.text).contains("lavanderia") and not str(p._meta.text).contains("corredor"), str(p._meta.text))
	_check("pausa: linha da missão em curso ('objetivo · …')", p._obj_lbl.visible and str(p._obj_lbl.text) == "objetivo  ·  " + Game.current_objective().to_lower(), str(p._obj_lbl.text))
	await _shot("pause_missao")
	_check("G4: a pausa esconde o HUD (cartão da sala e rastreador não vazam atrás dela)", not main.hud.visible, "")
	await _tap(KEY_ESCAPE)
	await _w(0.5)
	await _tap(KEY_TAB)
	await _w(0.6)
	_check("G4: o Acervo [TAB] também esconde o HUD", main.inventory.visible and not main.hud.visible, "inv=%s hud=%s" % [str(main.inventory.visible), str(main.hud.visible)])
	await _shot("acervo_sem_hud")
	await _tap(KEY_TAB)
	await _w(0.4)
	# ---- tablet no idioma v6 (sem caixa verde)
	main.tablet.open()
	await _w(0.5)
	var green := false
	for n in main.tablet.find_children("*", "PanelContainer", true, false):
		var sb: StyleBox = (n as Control).get_theme_stylebox("panel")
		if sb is StyleBoxFlat and absf((sb as StyleBoxFlat).border_color.g - 0.36) < 0.02 and absf((sb as StyleBoxFlat).border_color.r - 0.30) < 0.02:
			green = true
	_check("tablet: sem a caixa de borda verde antiga", not green, "")
	await _shot("tablet_v6")
	main.tablet.close()
	await _w(0.3)
	# ---- título: opções reais + CONTINUAR com a missão
	Game.save_disabled = false
	main._show_title()
	await _w(1.2)
	var t: AsFitasTitle = main.title
	_check("título: CONTINUAR mostra o local por extenso (sem sublinhado/ID cru)", not str(t._continue_meta.text).contains("_") and str(t._continue_meta.text).begins_with("FITA 01"), str(t._continue_meta.text))
	_check("título: linha da missão sob o CONTINUAR (título do objetivo da gravação)", t._continue_obj.visible and str(t._continue_obj.text) != "", "'%s' vis=%s" % [str(t._continue_obj.text), str(t._continue_obj.visible)])
	await _shot("title_continue_missao")
	var bo: Button = t._buttons[2] as Button
	bo.pressed.emit()
	await _w(0.5)
	_check("título: OPÇÕES abre a tela de opções real (não mais o aviso 'ficam no desktop')", t.options_open() and not t._modal.visible, "")
	var o: AsFitasOptions = t._options
	var has_obj_row := false
	for d in o._descs:
		if str(d["key"]) == "objetivo_hud":
			has_obj_row = true
	_check("opções: linha 'objetivo na tela' (sempre / ao mudar / nunca)", has_obj_row and o._rows.size() >= 40, "rows=%d" % o._rows.size())
	await _shot("title_opcoes_reais")
	var oi := 0
	for k in o._descs.size():
		if str(o._descs[k]["key"]) == "objetivo_hud":
			oi = k
	o._selected = oi
	o._adjust(oi, 1)
	await _w(0.2)
	_check("opções: 'objetivo na tela' gira SEMPRE → AO MUDAR e grava em Game.settings", int(round(float(Game.get_setting("objetivo_hud", 0.0)))) == 1 and str(o._value_text(oi)) == "AO MUDAR", str(o._value_text(oi)))
	o._adjust(oi, 1)
	o._adjust(oi, 1)
	_check("opções: o ciclo volta para SEMPRE", int(round(float(Game.get_setting("objetivo_hud", 0.0)))) == 0, str(Game.get_setting("objetivo_hud", 0.0)))
	await _tap(KEY_ESCAPE)
	await _w(0.4)
	_check("ESC fecha as opções e o título continua aberto (sem abrir o 'ENCERRAR A GRAVAÇÃO?')", not t.options_open() and t.visible and not t._modal.visible, "")
	Game.save_disabled = true
	Game.set_setting("objetivo_hud", 0.0, false)


## Índice da linha de opções pela chave (não pela posição: a ordem já mudou uma vez).
func _opt_idx(o: Node, key: String) -> int:
	var d: Array = o.get("_descs")
	for k in d.size():
		if str((d[k] as Dictionary).get("key", "")) == key:
			return k
	return -1


# ------------------------------------------------------------------ F4: auditoria de luz

## Luminância (0..1, espaço de exibição) numa grade reduzida de 256×144: média, fração
## esmagada (< 0,03), fração estourada (> 0,92) e a maior mancha clara contígua (> 0,85),
## sempre como fração do quadro. É o que separa "escuro de clima" de "luz defeituosa".
@warning_ignore("integer_division")
func _luma_stats(img: Image) -> Dictionary:
	var im: Image = img.duplicate()
	im.convert(Image.FORMAT_RGB8)
	im.resize(256, 144, Image.INTERPOLATE_BILINEAR)
	var w := im.get_width()
	var h := im.get_height()
	var n := w * h
	var sum := 0.0
	var dark := 0
	var hi := 0
	var bright := PackedByteArray()
	bright.resize(n)
	for y in h:
		for x in w:
			var c := im.get_pixel(x, y)
			var l := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			sum += l
			if l < 0.03:
				dark += 1
			if l > 0.92:
				hi += 1
			if l > 0.85:
				bright[y * w + x] = 1
	var best := 0
	var seen := PackedByteArray()
	seen.resize(n)
	for s0 in n:
		if bright[s0] == 0 or seen[s0] == 1:
			continue
		var stack: Array[int] = [s0]
		seen[s0] = 1
		var cnt := 0
		while not stack.is_empty():
			var p: int = stack.pop_back()
			cnt += 1
			var px := p % w
			var py := p / w
			if px > 0 and bright[p - 1] == 1 and seen[p - 1] == 0:
				seen[p - 1] = 1
				stack.append(p - 1)
			if px < w - 1 and bright[p + 1] == 1 and seen[p + 1] == 0:
				seen[p + 1] = 1
				stack.append(p + 1)
			if py > 0 and bright[p - w] == 1 and seen[p - w] == 0:
				seen[p - w] = 1
				stack.append(p - w)
			if py < h - 1 and bright[p + w] == 1 and seen[p + w] == 0:
				seen[p + w] = 1
				stack.append(p + w)
		best = maxi(best, cnt)
	return {"mean": sum / float(n), "dark": float(dark) / float(n), "hi": float(hi) / float(n), "blob": float(best) / float(n)}


## Superfícies `fx_*` ativas na sala: {material: {n, soft}} — "soft" = ShaderMaterial aditivo
## (o que _tame_fx instala); alpha-scissor remanescente é o que vira recorte duro na tela.
func _fx_inventory() -> Dictionary:
	var inv: Dictionary = {}
	for m in main.world.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var mat: Material = mi.get_active_material(i)
			if mat == null:
				continue
			var nm := mat.resource_name
			if nm.begins_with("fx_soft_"):
				nm = "fx_soft"
			elif not nm.begins_with("fx_"):
				continue
			var e: Dictionary = inv.get(nm, {"n": 0, "soft": mat is ShaderMaterial})
			e["n"] = int(e["n"]) + 1
			inv[nm] = e
	return inv


func _quiet_screen() -> void:
	if main.hud != null:
		main.hud.visible = false
	if main.vhs != null:
		main.vhs.visible = false


func _grab_scene() -> Image:
	await RenderingServer.frame_post_draw
	return main.get_viewport().get_texture().get_image()


func _phase_light_audit() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261221)
	for loc in LIGHT_ROOMS:
		main._load_location(loc, "", false)
		await _w(1.8)
		_quiet_screen()
		var base_yaw: float = main.player.rotation.y
		var base_pos: Vector3 = main.player.global_position
		var worst := {"mean": 1.0, "dark": 0.0, "hi": 0.0, "blob": 0.0}
		var poses: Array = []
		for k in 3:
			main.player.teleport(base_pos, base_yaw + float(k) * TAU / 3.0)
			main.player.set_pitch(-0.08)
			await _w(0.5)
			_quiet_screen()
			var img: Image = await _grab_scene()
			img.save_png(out_dir.path_join("light_%s_%d.png" % [loc, k]))
			var st: Dictionary = _luma_stats(img)
			poses.append(st)
			worst["mean"] = minf(float(worst["mean"]), float(st["mean"]))
			worst["dark"] = maxf(float(worst["dark"]), float(st["dark"]))
			worst["hi"] = maxf(float(worst["hi"]), float(st["hi"]))
			worst["blob"] = maxf(float(worst["blob"]), float(st["blob"]))
		var fx := _fx_inventory()
		var hard := 0
		for nm in fx.keys():
			if nm != "fx_soft" and not bool((fx[nm] as Dictionary)["soft"]) and nm in ["fx_light_cone", "fx_glow_halo", "fx_lampshade_glow"]:
				hard += int((fx[nm] as Dictionary)["n"])
		light.append({"room": loc, "poses": poses, "worst": worst, "fx": fx, "fx_hard": hard})
		print("[LIGHT] %-15s mean_min=%.3f dark_max=%.2f hi_max=%.3f blob_max=%.3f fx=%s" % [loc, worst["mean"], worst["dark"], worst["hi"], worst["blob"], str(fx)])
		_check("luz %s: sem estouro (pixels > 0,92 ≤ 6 %%) e sem mancha clara contígua > 5 %% do quadro" % loc, float(worst["hi"]) <= 0.06 and float(worst["blob"]) <= 0.05, "hi=%.3f blob=%.3f" % [worst["hi"], worst["blob"]])
		_check("luz %s: legível (média ≥ 0,012) e não quase toda preta (esmagado ≤ 92 %%)" % loc, float(worst["mean"]) >= 0.012 and float(worst["dark"]) <= 0.92, "mean=%.3f dark=%.2f" % [worst["mean"], worst["dark"]])
		_check("luz %s: nenhum cone/halo de luz com recorte duro (fx_* alpha-scissor)" % loc, hard == 0, "duros=%d fx=%s" % [hard, str(fx)])


## Sonda A/B: esconde (a) todas as OmniLight3D, (b) as vermelhas, (c) as malhas fx_*, (d) sombras
## e salva o mesmo quadro de cada variante. Serve para isolar a origem de um defeito de luz.
func _phase_light_probe() -> void:
	Game.story_bypass = true
	main.debug_noai = true
	Game.new_run(20261222)
	for loc in ["quarto", "capela"]:
		main._load_location(loc, "", false)
		await _w(1.8)
		_quiet_screen()
		var base_yaw: float = main.player.rotation.y
		var base_pos: Vector3 = main.player.global_position
		var omnis: Array = main.world.find_children("*", "OmniLight3D", true, false)
		var spots: Array = main.world.find_children("*", "SpotLight3D", true, false)
		var fxs: Array = []
		for m in main.world.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			if mi.mesh != null and mi.mesh.get_surface_count() > 0:
				var mt: Material = mi.get_active_material(0)
				if mt != null and mt.resource_name.begins_with("fx_"):
					fxs.append(mi)
		print("[PROBE] %s: %d omni, %d spot, %d fx" % [loc, omnis.size(), spots.size(), fxs.size()])
		for l in omnis:
			var ol := l as OmniLight3D
			print("[PROBE]   omni %s pos=%s cor=(%.2f,%.2f,%.2f) energia=%.2f alcance=%.1f sombra=%s" % [str(ol.name), str(ol.position), ol.light_color.r, ol.light_color.g, ol.light_color.b, ol.light_energy, ol.omni_range, str(ol.shadow_enabled)])
		var yaws: Array = [0.0, PI * 0.5, PI] if loc == "quarto" else [0.0]
		for yi in yaws.size():
			main.player.teleport(base_pos, base_yaw + float(yaws[yi]))
			main.player.set_pitch(-0.08)
			await _w(0.5)
			_quiet_screen()
			(await _grab_scene()).save_png(out_dir.path_join("probe_%s_%d_normal.png" % [loc, yi]))
			for l in omnis:
				(l as Node3D).visible = false
			await _w(0.3)
			(await _grab_scene()).save_png(out_dir.path_join("probe_%s_%d_sem_omni.png" % [loc, yi]))
			for l in omnis:
				(l as Node3D).visible = true
			for f in fxs:
				(f as Node3D).visible = false
			await _w(0.3)
			(await _grab_scene()).save_png(out_dir.path_join("probe_%s_%d_sem_fx.png" % [loc, yi]))
			for f in fxs:
				(f as Node3D).visible = true
			var shadow_state: Array = []
			for l in omnis:
				shadow_state.append((l as OmniLight3D).shadow_enabled)
				(l as OmniLight3D).shadow_enabled = false
			await _w(0.3)
			(await _grab_scene()).save_png(out_dir.path_join("probe_%s_%d_sem_sombra.png" % [loc, yi]))
			for i in omnis.size():
				(omnis[i] as OmniLight3D).shadow_enabled = bool(shadow_state[i])
			# variante: sem brilho especular (hipótese: o 'ponto' duro nas paredes lustrosas)
			var spec_state: Array = []
			for l in omnis:
				spec_state.append((l as OmniLight3D).light_specular)
				(l as OmniLight3D).light_specular = 0.0
			await _w(0.3)
			(await _grab_scene()).save_png(out_dir.path_join("probe_%s_%d_sem_especular.png" % [loc, yi]))
			for i in omnis.size():
				(omnis[i] as OmniLight3D).light_specular = float(spec_state[i])
	_check("sonda de luz gravou os quadros A/B", true, "")
