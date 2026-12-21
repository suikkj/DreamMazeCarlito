class_name ElePresence
extends Node3D
## "Ele" — drifter do DreamMaze.
##
## IA configurável para quartos procedurais: patrulha por waypoints, escuta
## ruído pelo ThreatDirector, investiga, persegue com linha de visão (raycast)
## e caminho em grade A* (DrifterNavGrid). Sem navmesh assada: a grade é
## amostrada do espaço físico do quarto.
##
## A silhueta é procedural (sem asset Source 2/Valve). Se um GLB do drifter
## for fornecido em user://enemy/drifter.glb ou res://assets/enemy/drifter.glb,
## ele substitui o placeholder — ver _try_load_drifter().
##
## Captura: padrão "scare" (susto, sem game over); "kill" só por configuração.
## O jogo fechado não ganha combate nem morte silenciosa.

signal state_changed(from_state: int, to_state: int)
signal spotted_player
signal caught_player(mode: String)

enum State { DORMANT, PATROL, INVESTIGATE, STALK, CHASE, SEARCH, RETREAT, CATCH }

const DRIFTER_PATHS := [
	"user://enemy/drifter.glb",
	"res://assets/enemy/drifter.glb",
]

var player: PlayerCharacter
var director: ThreatDirector
var state := State.DORMANT
var state_time := 0.0
var last_noise := Vector3.ZERO
var last_seen := Vector3.ZERO
var home_position := Vector3.ZERO
var activated := false
var asset_source := "procedural"

## Todos os números são ajustáveis por configure({...}) — inclusive em runtime.
var config := {
	"enabled": true,
	"patrol_speed": 1.15,
	"stalk_speed": 1.65,
	"chase_speed": 3.85,
	"vision_range": 18.0,
	"vision_fov_deg": 62.0,
	"hearing_range": 16.0,
	"catch_distance": 0.9,
	"catch_mode": "scare",       # "scare" (default) | "kill"
	"use_navigation": true,
	"grid_cell": 0.45,
	"grid_half_extent": 5.5,
	"patrol_radius": 3.8,
	"patrol_wait": 1.6,
	"investigate_time": 4.0,
	"search_time": 6.0,
	"lose_sight_time": 3.0,
	"retreat_time": 3.0,
	"catch_freeze": 1.1,
	"patrol_points": [],
	"drifter_scale": 1.0,
	"drifter_model": "",
	# grade de navegação: centro/extensão fixos (labirinto inteiro) em vez de
	# ±5,5 m em volta do ponto onde ele nasceu
	"grid_center": [],
	"grid_half_extent_z": -1.0,
	"nav_radius": -1.0,
	"nav_require_floor": false,
	# nascer longe: escolhe o ponto caminhável MAIS DISTANTE do jogador (BFS
	# na grade), com no mínimo spawn_min_euclid em linha reta quando o mapa
	# permite, e fora dos retângulos [x0, z0, x1, z1] de spawn_exclude
	"spawn_min_path": 0.0,
	"spawn_max_path": 0.0,     # compatibilidade: não limita mais o mais distante
	"spawn_min_euclid": 12.0,
	"spawn_exclude": [],
	# giro/s (lerp pelo ângulo mais curto) para ficar de frente p/ o jogador
	"face_turn_speed": 8.0,
	# cabeça e pescoço encaram a câmera do jogador além do corpo (_face_player);
	# limites anatômicos em graus, suavização curta (1/s) e micro-oscilação
	"head_look": true,
	"head_look_speed": 70.0,
	"head_look_yaw_deg": 58.0,
	"head_look_pitch_down_deg": 66.0,
	"head_look_pitch_up_deg": 24.0,
	"head_look_neck_share": 0.42,
	"head_look_sway_deg": 0.5,
	# caçada: sem linha de visão, segue o rastro do jogador a cada hunt_refresh s
	"hunt": false,
	"hunt_refresh": 1.5,
	# chegada justa: nos primeiros hunt_delay s ele só ronda (STALK) rumo ao
	# ponto de chegada; o bote fica bloqueado por arrival_grace s
	"hunt_delay": 0.0,
	"arrival_grace": 0.0,
	# assobio (a20_assobio): pausa irregular entre frases, volume, alcance
	"whistle_enabled": true,
	"whistle_gap_min": 4.0,
	"whistle_gap_max": 12.0,
	"whistle_volume_db": -5.0,
	"whistle_hidden_db": -11.0,   # jogador escondido: continua, mas baixinho
	"whistle_unit_size": 2.6,
	"whistle_max_distance": 28.0,
}

var _visual: Node3D
var _procedural: Node3D
var _eyes: Array[MeshInstance3D] = []
var _arm_l: Node3D
var _arm_r: Node3D
var _head: MeshInstance3D
var _anim_time := 0.0
var _nav: DrifterNavGrid
var _path := PackedVector3Array()
var _path_index := 0
var _repath_timer := 0.0
var _los_timer := 0.0
var _lost_time := 0.0
var _patrol_points: Array[Vector3] = []
var _patrol_index := 0
var _patrol_wait := 0.0
var _search_index := 0
var _search_wait := 0.0
var _catch_cooldown := 0.0
var _hunt_clock := 0.0
var _hunt_wait := 0.0
## Enquanto escolhe onde nascer (grade ainda montando), fica invisível e parado.
var _placing := false


func _ready() -> void:
	home_position = global_position
	_build_visual()
	_build_audio()
	call_deferred("_deferred_build_nav")


# ------------------------------------------------------------------ áudio
# Antes ele era mudo até o bote (só o sting do susto): passos graves e
# respiração posicionais deixam o jogador ouvir de que lado ele vem.

var _step_player: AudioStreamPlayer3D
var _breath_player: AudioStreamPlayer3D
var _voice_player: AudioStreamPlayer3D
var voice_plays := 0
var _whistle_player: AudioStreamPlayer3D
var _whistle_streams: Array[AudioStream] = []
var _whistle_clock := 3.0
var _whistle_index := -1
## Contadores/estado para o QA (fase `assobio`).
var whistle_plays := 0
var whistle_last_state := -1
var whistle_gap_last := 0.0
var whistle_log := true
var _step_streams: Array[AudioStream] = []
var _step_clock := 0.0
var _breath_clock := 2.0
var _last_audio_pos := Vector3.ZERO


func _build_audio() -> void:
	for f in ["step_concrete_1", "step_concrete_2", "step_concrete_3", "step_concrete_4", "step_1", "step_2"]:
		var path := "res://assets/audio/%s.ogg" % f
		if ResourceLoader.exists(path):
			_step_streams.append(load(path))
	_step_player = AudioStreamPlayer3D.new()
	_step_player.name = "DrifterSteps"
	_step_player.bus = &"Creature"
	_step_player.unit_size = 3.2
	_step_player.max_distance = 18.0
	_step_player.volume_db = -6.0
	_step_player.position = Vector3(0, 0.1, 0)
	add_child(_step_player)
	_breath_player = AudioStreamPlayer3D.new()
	_breath_player.name = "DrifterBreath"
	_breath_player.bus = &"Creature"
	_breath_player.unit_size = 2.4
	_breath_player.max_distance = 13.0
	_breath_player.volume_db = -10.0
	_breath_player.position = Vector3(0, 1.75, 0)
	if ResourceLoader.exists("res://assets/audio/creature_breath.ogg"):
		_breath_player.stream = load("res://assets/audio/creature_breath.ogg")
	add_child(_breath_player)
	# Voz dele caçando (áudio do Lucas): toca quando a caçada começa.
	_voice_player = AudioStreamPlayer3D.new()
	_voice_player.name = "DrifterVoice"
	_voice_player.bus = &"Creature"
	_voice_player.unit_size = 4.5
	_voice_player.max_distance = 26.0
	_voice_player.volume_db = -8.0
	_voice_player.position = Vector3(0, 1.85, 0)
	if ResourceLoader.exists("res://assets/audio/ele_chase_voice.ogg"):
		_voice_player.stream = load("res://assets/audio/ele_chase_voice.ogg")
	add_child(_voice_player)
	# Assobio: três frases originais sintetizadas no SoundCraft
	# (receitas em tools/sfx_specs/drifter_whistle_{a,b,c}.json). É o que o
	# jogador ouve antes de ver: posicional, cai com a distância, abafa com
	# parede no meio (bus Creature, o mesmo do Audio.set_occlusion) e cala
	# quando ele parte para cima do jogador.
	_whistle_player = AudioStreamPlayer3D.new()
	_whistle_player.name = "DrifterWhistle"
	_whistle_player.bus = &"Creature"
	_whistle_player.unit_size = float(config.get("whistle_unit_size", 2.6))
	_whistle_player.max_distance = float(config.get("whistle_max_distance", 28.0))
	_whistle_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	# longe ele também escurece um pouco (passa-baixa + -6 dB no alcance máximo),
	# como um assobio real; -18 dB somava à distância e o calava aos 20 m
	_whistle_player.set("attenuation_filter_cutoff_hz", 6500.0)
	_whistle_player.set("attenuation_filter_db", -6.0)
	_whistle_player.volume_db = float(config.get("whistle_volume_db", -5.0))
	_whistle_player.position = Vector3(0, 1.78, 0)
	for w in ["drifter_whistle_a", "drifter_whistle_b", "drifter_whistle_c"]:
		var wpath := "res://assets/audio/%s.ogg" % w
		if ResourceLoader.exists(wpath):
			_whistle_streams.append(load(wpath))
	if not _whistle_streams.is_empty():
		_whistle_player.stream = _whistle_streams[0]
	add_child(_whistle_player)
	_whistle_clock = randf_range(float(config.get("whistle_gap_min", 4.0)), float(config.get("whistle_gap_max", 12.0)))
	_last_audio_pos = global_position


func _tick_audio(delta: float) -> void:
	if _step_player == null or not visible or state == State.DORMANT:
		_last_audio_pos = global_position
		return
	var moved := Vector2(global_position.x - _last_audio_pos.x, global_position.z - _last_audio_pos.z).length()
	_last_audio_pos = global_position
	var speed := moved / maxf(delta, 0.0001)
	if speed > 0.4 and not _step_streams.is_empty():
		_step_clock -= delta
		if _step_clock <= 0.0:
			_step_clock = clampf(1.45 / maxf(speed, 0.5), 0.42, 1.1)
			_step_player.stream = _step_streams[randi() % _step_streams.size()]
			_step_player.pitch_scale = randf_range(0.58, 0.70)
			_step_player.play()
	_breath_clock -= delta
	if _breath_clock <= 0.0 and _breath_player.stream != null:
		_breath_clock = randf_range(3.2, 5.0)
		_breath_player.pitch_scale = randf_range(0.82, 0.95)
		_breath_player.play()
	_tick_whistle(delta)


## Assobio do Drifter: laço de tempo irregular (pausa 4-12 s entre frases de
## 3-4 s). Só em PATROL/INVESTIGATE/STALK/SEARCH — em CHASE/CATCH/RETREAT ele
## cala (a voz da caçada assume). Jogador escondido: continua, mais baixo.
func _tick_whistle(delta: float) -> void:
	if _whistle_player == null or _whistle_streams.is_empty():
		return
	if not bool(config.get("whistle_enabled", true)):
		if _whistle_player.playing:
			_whistle_player.stop()
		return
	if _whistle_player.playing:
		_update_whistle_volume()
		return
	if state in [State.CHASE, State.CATCH, State.RETREAT]:
		# caçando ele não assovia: o relógio não corre, a próxima frase vem
		# 4-12 s depois de ele acalmar
		return
	_whistle_clock -= delta
	if _whistle_clock > 0.0:
		return
	_play_whistle()


func _play_whistle() -> void:
	var n := _whistle_streams.size()
	var idx := randi() % n
	if n > 1 and idx == _whistle_index:
		idx = (idx + 1) % n
	_whistle_index = idx
	var st: AudioStream = _whistle_streams[idx]
	_whistle_player.stream = st
	# cada frase sai um pouco diferente (o assobio nunca repete igual)
	_whistle_player.pitch_scale = randf_range(0.97, 1.03)
	_update_whistle_volume()
	_whistle_player.play()
	whistle_plays += 1
	whistle_last_state = state
	var gap := randf_range(float(config.get("whistle_gap_min", 4.0)), float(config.get("whistle_gap_max", 12.0)))
	whistle_gap_last = gap
	# `_whistle_clock` só corre com o player parado (ver _tick_whistle): é a pausa,
	# de verdade, entre o fim desta frase e o começo da próxima.
	_whistle_clock = gap
	if whistle_log:
		var dist := _flat_distance(player.global_position) if player != null and is_instance_valid(player) else -1.0
		print("[DRIFTER] assobio %s (estado %d, jogador a %.1f m, próxima pausa %.1f s)" % [
			str(st.resource_path).get_file().get_basename(), state, dist, gap])


func _update_whistle_volume() -> void:
	if _whistle_player == null:
		return
	var db := float(config.get("whistle_volume_db", -5.0))
	if player != null and is_instance_valid(player) and bool(player.hidden):
		db = float(config.get("whistle_hidden_db", -11.0))
	_whistle_player.volume_db = db


## 0 = calmo, 1 = por perto, 2 = em cima / à vista (trilha de perseguição).
func threat_level() -> int:
	if not visible or _placing or player == null or not is_instance_valid(player):
		return 0
	if state == State.DORMANT:
		return 0
	var d := _flat_distance(player.global_position)
	if state == State.CHASE or state == State.CATCH:
		# perseguição = colado ou à vista; 9 m em linha reta atravessando
		# paredes deixava a trilha de perseguição tocando 70% do labirinto
		if d < 5.0 or (d < float(config.get("vision_range", 18.0)) and _can_see_player()):
			return 2
	if d < 16.0 and state in [State.CHASE, State.STALK, State.SEARCH, State.INVESTIGATE]:
		return 1
	return 0


func setup(p: PlayerCharacter, d: ThreatDirector) -> void:
	player = p
	director = d
	if director != null:
		if not director.heard_noise.is_connected(_on_heard_noise):
			director.heard_noise.connect(_on_heard_noise)
		if not director.saw_player.is_connected(_on_saw_player):
			director.saw_player.connect(_on_saw_player)


func configure(values: Dictionary) -> void:
	for key: String in values.keys():
		config[key] = values[key]
	if float(config.get("spawn_min_path", 0.0)) > 0.0 and (_nav == null or not _nav.built):
		_placing = true
		visible = false
	if _visual != null:
		_visual.scale = Vector3.ONE * float(config.get("drifter_scale", 1.0))
	_repath_timer = 0.0


# ------------------------------------------------------------------ visual

func _build_visual() -> void:
	_visual = Node3D.new()
	_visual.name = "DrifterVisual"
	add_child(_visual)
	_procedural = Node3D.new()
	_procedural.name = "ProceduralSilhouette"
	_visual.add_child(_procedural)

	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.011, 0.013, 0.011)
	cloth.roughness = 0.97
	cloth.metallic = 0.0
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.026, 0.028, 0.024)
	skin.roughness = 0.93

	# tronco alongado e corcunda
	var torso := MeshInstance3D.new()
	var tc := CylinderMesh.new()
	tc.top_radius = 0.20
	tc.bottom_radius = 0.30
	tc.height = 1.06
	tc.radial_segments = 10
	torso.mesh = tc
	torso.material_override = cloth
	torso.position = Vector3(0, 1.30, 0.02)
	torso.rotation.x = 0.10
	_procedural.add_child(torso)

	# casaco esfarrapado, mais largo na barra
	var coat := MeshInstance3D.new()
	var cc := CylinderMesh.new()
	cc.top_radius = 0.29
	cc.bottom_radius = 0.43
	cc.height = 0.66
	cc.radial_segments = 10
	coat.mesh = cc
	coat.material_override = cloth
	coat.position = Vector3(0, 0.62, 0.03)
	_procedural.add_child(coat)

	# tiras da barra: silhueta irregular, sem textura
	for i in 5:
		var strip := MeshInstance3D.new()
		var sb := BoxMesh.new()
		sb.size = Vector3(0.075, 0.30 + 0.03 * float(i % 3), 0.02)
		strip.mesh = sb
		strip.material_override = cloth
		var ang := TAU * float(i) / 5.0
		strip.position = Vector3(cos(ang) * 0.37, 0.20, sin(ang) * 0.37)
		strip.rotation.y = -ang
		_procedural.add_child(strip)

	# ombros estreitos
	var shoulders := MeshInstance3D.new()
	var sh := BoxMesh.new()
	sh.size = Vector3(0.58, 0.14, 0.24)
	shoulders.mesh = sh
	shoulders.material_override = cloth
	shoulders.position = Vector3(0, 1.82, 0.03)
	_procedural.add_child(shoulders)

	var neck := MeshInstance3D.new()
	var nc := CylinderMesh.new()
	nc.top_radius = 0.055
	nc.bottom_radius = 0.075
	nc.height = 0.16
	nc.radial_segments = 8
	neck.mesh = nc
	neck.material_override = skin
	neck.position = Vector3(0, 1.93, 0.02)
	_procedural.add_child(neck)

	_head = MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.16
	hm.height = 0.40
	_head.mesh = hm
	_head.material_override = skin
	_head.position = Vector3(0.015, 2.10, 0.02)
	_head.scale = Vector3(0.92, 1.18, 0.95)
	_head.rotation.z = 0.10
	_procedural.add_child(_head)

	# braços longos, pendurados, com pivô no ombro
	_arm_l = _make_arm(Vector3(-0.31, 1.80, 0.02), 1.0, skin)
	_arm_r = _make_arm(Vector3(0.31, 1.80, 0.02), -1.0, skin)

	# pernas finas, quase cobertas pelo casaco
	for side in [-1.0, 1.0]:
		var leg := MeshInstance3D.new()
		var lm := CylinderMesh.new()
		lm.top_radius = 0.06
		lm.bottom_radius = 0.045
		lm.height = 0.78
		lm.radial_segments = 7
		leg.mesh = lm
		leg.material_override = cloth
		leg.position = Vector3(0.13 * side, 0.40, 0.02)
		_procedural.add_child(leg)

	# olhos: leitura da silhueta no escuro
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var em := SphereMesh.new()
		em.radius = 0.022
		em.height = 0.044
		eye.mesh = em
		var eye_mat := StandardMaterial3D.new()
		eye_mat.albedo_color = Color(0.55, 0.025, 0.015)
		eye_mat.emission_enabled = true
		eye_mat.emission = Color(0.9, 0.02, 0.01)
		eye_mat.emission_energy_multiplier = 2.4
		eye.material_override = eye_mat
		eye.position = Vector3(0.065 * side, 2.12, -0.135)
		_procedural.add_child(eye)
		_eyes.append(eye)

	# A visibilidade é controlada pelo nó raiz em _set_state(); o filho
	# visual continua ligado para não sumir em PATROL/CHASE.
	_try_load_drifter()


func _make_arm(at: Vector3, side: float, mat: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = at
	pivot.rotation.z = 0.16 * side
	pivot.rotation.x = 0.08
	_procedural.add_child(pivot)
	var upper := MeshInstance3D.new()
	var uc := CylinderMesh.new()
	uc.top_radius = 0.052
	uc.bottom_radius = 0.043
	uc.height = 0.62
	uc.radial_segments = 7
	upper.mesh = uc
	upper.material_override = mat
	upper.position = Vector3(0, -0.31, 0)
	pivot.add_child(upper)
	var fore := MeshInstance3D.new()
	var fc := CylinderMesh.new()
	fc.top_radius = 0.042
	fc.bottom_radius = 0.030
	fc.height = 0.58
	fc.radial_segments = 7
	fore.mesh = fc
	fore.material_override = mat
	fore.position = Vector3(0, -0.59, 0.02)
	fore.rotation.x = -0.10
	pivot.add_child(fore)
	return pivot


func _try_load_drifter() -> void:
	var path := str(config.get("drifter_model", ""))
	if path == "":
		for candidate in DRIFTER_PATHS:
			if FileAccess.file_exists(candidate) or ResourceLoader.exists(candidate):
				path = candidate
				break
	if path == "":
		return
	var root: Node3D = null
	if ResourceLoader.exists(path):
		var packed := load(path) as PackedScene
		if packed != null:
			root = packed.instantiate() as Node3D
	if root == null:
		root = _load_gltf(path)
	if root == null:
		push_warning("Drifter GLB não carregou: %s — usando silhueta procedural." % path)
		return
	root.name = "DrifterModel"
	root.scale = Vector3.ONE * float(config.get("drifter_scale", 1.0))
	# O rosto do drifter.glb aponta para +X (olhos em x>0, separados em Z);
	# o "frente" do ElePresence é −Z (_face). Sem girar, ele andava e encarava
	# de PERFIL e os olhos vermelhos nunca ficavam de frente para o jogador.
	root.rotation.y = deg_to_rad(float(config.get("drifter_yaw_deg", 90.0)))
	_apply_silhouette(root)
	_reveal_eyes(root)
	_setup_walk(root)
	_visual.add_child(root)
	_procedural.visible = false
	asset_source = path


## Os olhos vieram enterrados ~1–2 cm dentro da malha do rosto (no bind, o
## olho vai até x=0,071 e o rosto, na mesma pegada, até 0,095), então nenhum
## pixel vermelho aparecia em yaw nenhum. Empurra os ossos dos olhos (+X do
## modelo) o bastante para a superfície deles furar a do rosto.
func _reveal_eyes(model: Node) -> void:
	var skel: Skeleton3D = null
	for n in model.find_children("*", "Skeleton3D", true, false):
		skel = n
		break
	if skel == null:
		return
	var push := float(config.get("eye_push", 0.03))
	if push <= 0.0:
		return
	for bn in ["eye_0_L", "eye_0_R"]:
		var bi := skel.find_bone(str(bn))
		if bi < 0:
			continue
		# set_bone_pose_position guarda a pose, mas o global pose/skinning desta
		# versão não recalcula; o override global persistente recalcula.
		var gr := skel.get_bone_global_rest(bi)
		var pushed := Transform3D(gr.basis, gr.origin + Vector3(push, 0.0, 0.0))
		_eye_ids.append(bi)
		_eye_base.append(pushed)
		skel.set_bone_global_pose_override(bi, pushed, 1.0, true)


## Reaplica os olhos acompanhando a cabeça: com o clipe do Deadlock a cabeça
## gira/inclina, então o override global fixo deixaria os olhos para trás.
## eye_global = delta_da_cabeca * (rest_do_olho + push)  — delta = atual * rest⁻¹
func _apply_eye_pose(head_global: Transform3D) -> void:
	if _eye_ids.is_empty() or _walk_skel == null:
		return
	var hi := _walk_skel.find_bone("head")
	if hi < 0:
		return
	var hd: Transform3D = head_global * _walk_skel.get_bone_global_rest(hi).affine_inverse()
	for i in _eye_ids.size():
		_walk_skel.set_bone_global_pose_override(int(_eye_ids[i]), hd * (_eye_base[i] as Transform3D), 1.0, true)


## O GLB exportou o material "SilhouetteBlack" sem baseColorFactor, e o padrão
## do glTF é BRANCO: o Drifter aparecia claro, com casaco, bolso e garra à
## mostra. Contrato do vilão: silhueta preta chapada, só os olhos vermelhos
## (material EyeRed, emissivo) brilham.
func _apply_silhouette(model: Node) -> void:
	var black := StandardMaterial3D.new()
	black.resource_name = "DrifterSilhouette"
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color = Color(0.006, 0.006, 0.007)
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i)
			var mname := str(mat.resource_name).to_lower() if mat != null else ""
			if mname.contains("eye"):
				continue
			mi.set_surface_override_material(i, black)


func _load_gltf(path: String) -> Node3D:
	var real := path
	if path.begins_with("user://"):
		real = ProjectSettings.globalize_path(path)
	if not FileAccess.file_exists(real):
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(real, st) != OK:
		return null
	return doc.generate_scene(st) as Node3D


# ------------------------------------------------------------------ caminhada
# O GLB do Drifter não tem animação: ele deslizava em T pose (braços abertos).
# A marcha é procedural, por override de pose global (que propaga para os
# filhos): coxas/joelhos alternados, braços pendurados balançando e bob no
# tronco. Fase avança com a velocidade real no chão.
var _walk_skel: Skeleton3D
var _walk_idx := {}
var _walk_rest := {}
var _walk_ready := false
var _walk_phase := 0.0
var _walk_speed := 0.0
var _walk_last := Vector3.ZERO

# --- animação do Drifter do Deadlock (drifter_anim.json, extraída do VPK) ---
var _anim_ok := false
var _eye_ids: Array = []
var _eye_base: Array = []
var _anim_len := 0.6
var _anim_t := 0.0
var _anim_base := 6.5          # m/s em que o clipe roda em escala 1
var _anim_bones: Array = []
var _anim_rest: Array = []
var _anim_parents: Array = []
var _anim_root := -1                   # osso raiz do esqueleto (root_motion, pai < 0)
var _anim_root_fix := Basis.IDENTITY   # giro do repouso do root no nosso GLB
var _walk_dir := Vector3.ZERO          # direção do último deslocamento (horizontal)
var _look_yaw := 0.0                   # guinada/inclinação aplicadas em pescoço+cabeça
var _look_pitch := 0.0
var _look_eye_local := Vector3.ZERO     # meio dos olhos no espaço local do osso head
var _look_base_h := Transform3D()       # pose do clipe/repouso da cabeça (base do look)
var _look_base_n := Transform3D()       # idem para o pescoço
var _look_base_ok := false


func _setup_walk(model: Node) -> void:
	_walk_skel = null
	_walk_idx.clear()
	_walk_rest.clear()
	_walk_ready = false
	for n in model.find_children("*", "Skeleton3D", true, false):
		_walk_skel = n
		break
	if _walk_skel == null:
		return
	for bn in ["leg_upper_L", "leg_upper_R", "leg_lower_L", "leg_lower_R",
			"arm_upper_L", "arm_upper_R", "arm_lower_L", "arm_lower_R", "spine_1"]:
		var i := _walk_skel.find_bone(str(bn))
		if i >= 0:
			_walk_idx[bn] = i
			_walk_rest[bn] = _walk_skel.get_bone_global_rest(i)
	_walk_last = global_position
	_walk_ready = _walk_idx.size() >= 6
	# de onde a cabeça mira: o meio dos olhos (no espaço local do osso head)
	var hi0 := _walk_skel.find_bone("head")
	var el0 := _walk_skel.find_bone("eye_0_L")
	var er0 := _walk_skel.find_bone("eye_0_R")
	_look_eye_local = Vector3.ZERO
	if hi0 >= 0 and el0 >= 0 and er0 >= 0:
		var mid0: Vector3 = (_walk_skel.get_bone_global_rest(el0).origin + _walk_skel.get_bone_global_rest(er0).origin) * 0.5
		_look_eye_local = _walk_skel.get_bone_global_rest(hi0).affine_inverse() * mid0
	_apply_walk_pose(0.0, 0.0)
	_setup_deadlock_anim()


## Gira a pose global `g` em torno de `pivot` pelo eixo/ângulo (espaço do modelo).
func _piv(g: Transform3D, pivot: Vector3, axis: Vector3, ang: float) -> Transform3D:
	var r := Basis(axis, ang)
	return Transform3D(r * g.basis, pivot + r * (g.origin - pivot))


func _apply_walk_pose(amp: float, phase: float) -> void:
	if not _walk_ready or _walk_skel == null:
		return
	var lat := Vector3(0.0, 0.0, 1.0)   # eixo lateral (frente do modelo = +X)
	var s := sin(phase)
	var leg_l := 0.52 * amp * s
	var leg_r := -0.52 * amp * s
	# coxas (giram no quadril) e joelhos (dobram só quando a perna vai atrás)
	for side in ["L", "R"]:
		var thigh: String = "leg_upper_" + str(side)
		var knee: String = "leg_lower_" + str(side)
		if not _walk_idx.has(thigh):
			continue
		var ang: float = leg_l if side == "L" else leg_r
		var tg: Transform3D = _walk_rest[thigh]
		var hip: Vector3 = tg.origin
		_walk_skel.set_bone_global_pose_override(int(_walk_idx[thigh]), _piv(tg, hip, lat, ang), 1.0, true)
		if _walk_idx.has(knee):
			var kg: Transform3D = _walk_rest[knee]
			var swung := _piv(kg, hip, lat, ang)
			var bend: float = 0.62 * amp * maxf(0.0, (-sin(phase - 0.35)) if side == "L" else sin(phase - 0.35))
			bend += 0.08 * amp
			_walk_skel.set_bone_global_pose_override(int(_walk_idx[knee]), Transform3D(Basis(lat, bend) * swung.basis, swung.origin), 1.0, true)
	# braços: saem da T pose (pendurados ~78°) e balançam opostos às pernas
	for side in ["L", "R"]:
		var arm: String = "arm_upper_" + str(side)
		if not _walk_idx.has(arm):
			continue
		var ag: Transform3D = _walk_rest[arm]
		var sh: Vector3 = ag.origin
		var lower := deg_to_rad(-78.0 if side == "L" else 78.0)
		var g := _piv(ag, sh, Vector3(1.0, 0.0, 0.0), lower)
		var sw := 0.34 * amp * (-s if side == "L" else s)
		g = _piv(g, sh, lat, sw)
		_walk_skel.set_bone_global_pose_override(int(_walk_idx[arm]), g, 1.0, true)
	if _walk_idx.has("spine_1"):
		var sg: Transform3D = _walk_rest["spine_1"]
		# leve inclinação para frente e torção alternada no quadril
		var lean := deg_to_rad(4.0) * amp
		_walk_skel.set_bone_global_pose_override(int(_walk_idx["spine_1"]), _piv(sg, sg.origin, lat, lean) , 1.0, true)


## Carrega os clipes do Drifter do Deadlock (convertedos de drifter.gltf) e
## monta a tabela: por osso do nosso Skeleton3D -> chaves de rotação/posição.
func _setup_deadlock_anim() -> void:
	_anim_ok = false
	_anim_bones.clear()
	_anim_rest.clear()
	_anim_parents.clear()
	_look_base_ok = false
	if _walk_skel == null:
		return
	var path := "res://assets/enemy/drifter_anim.json"
	if not FileAccess.file_exists(path):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var clips: Dictionary = (parsed as Dictionary).get("clips", {})
	var chosen := ""
	for nm in clips.keys():
		if str(nm).ends_with("out_of_combat_run_center"):
			chosen = str(nm)
			break
	if chosen == "":
		return
	var clip: Dictionary = clips[chosen]
	_anim_len = maxf(float(clip.get("length", 0.6)), 0.05)
	var tracks: Dictionary = clip.get("tracks", {})
	var n := _walk_skel.get_bone_count()
	_anim_rest.resize(n)
	_anim_parents.resize(n)
	for i in n:
		_anim_rest[i] = _walk_skel.get_bone_rest(i)
		_anim_parents[i] = _walk_skel.get_bone_parent(i)
	for bn in tracks.keys():
		var bi := _walk_skel.find_bone(str(bn))
		if bi < 0:
			continue
		var tr: Dictionary = tracks[bn]
		_anim_bones.append({"body": bi, "rot": tr.get("rot", []), "pos": tr.get("pos", [])})
	_anim_ok = _anim_bones.size() >= 30
	_anim_base = float(config.get("walk_anim_base_speed", 6.5))
	_anim_t = 0.0
	# O clipe veio do esqueleto do Deadlock, cujo repouso do root_motion é a
	# identidade; o nosso GLB tem o root_motion girado (90° em Y, rosto +X).
	# Como as chaves são locais ABSOLUTAS, sem recompor esse giro o corpo inteiro
	# saía 90° de lado em relação ao nó (o rosto olhava para o lado enquanto o nó
	# encarava o jogador — o QA `facing` media o nó e passava).
	_anim_root = -1
	_anim_root_fix = Basis.IDENTITY
	for i in _anim_parents.size():
		if int(_anim_parents[i]) < 0:
			_anim_root = i
			_anim_root_fix = (_anim_rest[i] as Transform3D).basis.orthonormalized()
			break


func _samp_q(keys: Array, t: float) -> Quaternion:
	var n := keys.size()
	if n == 0:
		return Quaternion.IDENTITY
	if n == 1:
		return Quaternion(float(keys[0][1]), float(keys[0][2]), float(keys[0][3]), float(keys[0][4]))
	var lo := 0
	var hi := n - 1
	while lo < hi - 1:
		var mid := (lo + hi) >> 1
		if float(keys[mid][0]) <= t:
			lo = mid
		else:
			hi = mid
	var k0: Array = keys[lo]
	var k1: Array = keys[lo + 1]
	var t0 := float(k0[0])
	var t1 := float(k1[0])
	var f := 0.0 if t1 <= t0 else clampf((t - t0) / (t1 - t0), 0.0, 1.0)
	return Quaternion(float(k0[1]), float(k0[2]), float(k0[3]), float(k0[4])).slerp(
		Quaternion(float(k1[1]), float(k1[2]), float(k1[3]), float(k1[4])), f)


func _samp_v(keys: Array, t: float) -> Vector3:
	var n := keys.size()
	if n == 0:
		return Vector3.ZERO
	if n == 1:
		return Vector3(float(keys[0][1]), float(keys[0][2]), float(keys[0][3]))
	var lo := 0
	var hi := n - 1
	while lo < hi - 1:
		var mid := (lo + hi) >> 1
		if float(keys[mid][0]) <= t:
			lo = mid
		else:
			hi = mid
	var k0: Array = keys[lo]
	var k1: Array = keys[lo + 1]
	var t0 := float(k0[0])
	var t1 := float(k1[0])
	var f := 0.0 if t1 <= t0 else clampf((t - t0) / (t1 - t0), 0.0, 1.0)
	return Vector3(float(k0[1]), float(k0[2]), float(k0[3])).lerp(
		Vector3(float(k1[1]), float(k1[2]), float(k1[3])), f)


## Aplica o clipe do Deadlock no instante t: pose local por osso -> pose global
## (percorrendo a hierarquia do nosso esqueleto) -> override global.
func _apply_deadlock_pose(t: float) -> void:
	if not _anim_ok or _walk_skel == null:
		return
	var n := _anim_rest.size()
	var glob: Array = []
	glob.resize(n)
	var loc_rot := {}
	var loc_pos := {}
	for e in _anim_bones:
		var bi: int = int(e["body"])
		var rk: Array = e["rot"]
		if rk.size() > 0:
			loc_rot[bi] = _samp_q(rk, t)
		var pk: Array = e["pos"]
		if pk.size() > 0:
			loc_pos[bi] = _samp_v(pk, t)
	for i in n:
		var local: Transform3D = _anim_rest[i]
		if loc_rot.has(i):
			local.basis = Basis(loc_rot[i])
		if loc_pos.has(i):
			local.origin = loc_pos[i]
		var p: int = _anim_parents[i]
		if p >= 0:
			glob[i] = (glob[p] as Transform3D) * local
		else:
			# raiz: recompõe o giro do repouso do nosso GLB (ver _setup_deadlock_anim)
			if i == _anim_root and loc_rot.has(i):
				local.basis = _anim_root_fix * local.basis
			glob[i] = local
	for e in _anim_bones:
		var bi: int = int(e["body"])
		_walk_skel.set_bone_global_pose_override(bi, glob[bi], 1.0, true)
	var hi := _walk_skel.find_bone("head")
	if hi >= 0 and hi < glob.size():
		var ni0 := _walk_skel.find_bone("neck_0")
		_look_base_h = glob[hi]
		_look_base_n = glob[ni0] if ni0 >= 0 and ni0 < glob.size() else _look_base_h
		_look_base_ok = true
		_apply_eye_pose(glob[hi])


## Devolve ao repouso os ossos animados pelo clipe (pescoço, cabeça, dedos…).
func _reset_anim_bones() -> void:
	if not _anim_ok or _walk_skel == null:
		return
	for e in _anim_bones:
		var bi: int = int(e["body"])
		var nm := _walk_skel.get_bone_name(bi)
		if nm.begins_with("eye_"):
			continue   # olhos têm override próprio (_reveal_eyes)
		_walk_skel.set_bone_global_pose_override(bi, _walk_skel.get_bone_global_rest(bi), 1.0, true)
	var hi := _walk_skel.find_bone("head")
	if hi >= 0:
		var ni := _walk_skel.find_bone("neck_0")
		_look_base_h = _walk_skel.get_bone_global_rest(hi)
		_look_base_n = _walk_skel.get_bone_global_rest(ni) if ni >= 0 else _look_base_h
		_look_base_ok = true
		_apply_eye_pose(_walk_skel.get_bone_global_rest(hi))


## Passos diagonais do A* (célula 0,45) passam colados na quina das paredes;
## aqui cada diagonal vira um L pela aresta, mantendo-o fora da parede.
func _ortho_path(src: PackedVector3Array) -> PackedVector3Array:
	if src.size() <= 1 or _nav == null:
		return src
	var out := PackedVector3Array()
	for i in src.size():
		var p: Vector3 = src[i]
		if out.size() > 0:
			var prev: Vector3 = out[out.size() - 1]
			if absf(p.x - prev.x) > 0.05 and absf(p.z - prev.z) > 0.05:
				out.append(Vector3(p.x, prev.y, prev.z))
		out.append(p)
	return out


func _tick_walk(delta: float) -> void:
	if not _walk_ready:
		return
	var step := Vector2(global_position.x - _walk_last.x, global_position.z - _walk_last.z)
	var moved := step.length()
	_walk_last = global_position
	if moved > 0.0005:
		_walk_dir = Vector3(step.x, 0.0, step.y) / moved
	var spd := moved / maxf(delta, 0.0001)
	_walk_speed = lerpf(_walk_speed, minf(spd, 8.0), clampf(delta * 6.0, 0.0, 1.0))
	if _anim_ok:
		if _walk_speed < 0.15:
			# parado: devolve pescoço/cabeça/dedos ao repouso (senão ficam com o
			# último quadro do clipe) e usa a pose com braços caídos
			_reset_anim_bones()
			_apply_walk_pose(0.0, 0.0)
		else:
			var rate := clampf(_walk_speed / maxf(_anim_base, 0.5), 0.22, 1.7)
			# encara o jogador mesmo indo para o outro lado (recuo/patrulha às
			# costas): o único clipe é corrida para frente, então ele roda ao
			# contrário para os passos irem para trás em vez de "correr" de costas.
			if _walk_speed > 0.3 and _backing_away():
				rate = -rate * 0.8
			_anim_t += delta * rate
			if _anim_t >= _anim_len or _anim_t < 0.0:
				_anim_t = fmod(_anim_t, _anim_len)
				if _anim_t < 0.0:
					_anim_t += _anim_len
			_apply_deadlock_pose(_anim_t)
		return
	# fallback procedural (sem o JSON do Deadlock)
	var amp := clampf(_walk_speed / 1.1, 0.0, 1.0)
	_walk_phase += _walk_speed * delta * 3.4
	_apply_walk_pose(amp, _walk_phase)


func _animate(delta: float) -> void:
	_anim_time += delta
	if _visual == null:
		return
	_tick_walk(delta)
	var walk_bob := absf(sin(_walk_phase)) * 0.03 * clampf(_walk_speed / 1.1, 0.0, 1.0)
	_visual.position.y = sin(_anim_time * 1.25) * 0.012 * (1.0 - clampf(_walk_speed / 1.1, 0.0, 1.0)) + walk_bob
	_visual.rotation.z = sin(_anim_time * 0.63) * 0.012 * (1.0 - clampf(_walk_speed / 1.1, 0.0, 1.0))
	if _head != null:
		_head.rotation.z = 0.10 + sin(_anim_time * 0.71) * 0.045
	if _arm_l != null:
		_arm_l.rotation.x = 0.08 + sin(_anim_time * 0.85) * 0.05
	if _arm_r != null:
		_arm_r.rotation.x = 0.08 - sin(_anim_time * 0.85) * 0.05


## Verdadeiro quando ele anda para o lado oposto ao que encara (recuo ou
## ponto de patrulha atrás dele).
func _backing_away() -> bool:
	if _walk_dir.length_squared() < 0.25:
		return false
	var f: Vector3 = -global_transform.basis.z
	f.y = 0.0
	if f.length_squared() < 0.01:
		return false
	return f.normalized().dot(_walk_dir) < -0.25


## Para onde a cabeça olha: a câmera do jogador (o que ele vê); sem câmera,
## na altura dos olhos dele.
func _look_target_world() -> Vector3:
	if player != null and is_instance_valid(player):
		var cam: Variant = player.get("camera")
		if cam is Camera3D and is_instance_valid(cam):
			return (cam as Camera3D).global_position
		return player.global_position + Vector3(0.0, 1.6, 0.0)
	return global_position + Vector3(0.0, 2.2, 0.0)


## Cabeça e pescoço encaram a câmera do jogador. A guinada/inclinação são
## ABSOLUTAS no espaço do modelo (frente do corpo = +X) e giradas em torno do
## pescoço e da cabeça, com limites anatômicos: o rosto fica travado na câmera
## mesmo quando a pose troca (parado ↔ clipe), e a cabeça compensa o atraso do
## corpo (quem encara é o _face_player). Mira pelos OLHOS (itera 3× porque a
## cabeça gira em torno do osso, não do meio dos olhos), suaviza e oscila.
func _apply_look(delta: float) -> void:
	if _walk_skel == null or not bool(config.get("head_look", true)):
		return
	var hi := _walk_skel.find_bone("head")
	if hi < 0:
		return
	var ni := _walk_skel.find_bone("neck_0")
	var sk: Skeleton3D = _walk_skel
	# Base = pose vinda do clipe/repouso (gravada antes do look), não a pose já
	# com o look: senão a origem da cabeça giraria duas vezes quando o look roda
	# de novo antes de a animação repor a pose.
	var hg: Transform3D = _look_base_h if _look_base_ok else sk.get_bone_global_rest(hi)
	var ng: Transform3D = _look_base_n if (_look_base_ok and ni >= 0) else hg
	var tgt: Vector3 = sk.to_local(_look_target_world())
	var up := Vector3.UP
	var lat := Vector3(0.0, 0.0, 1.0)   # eixo lateral do modelo (rosto em +X, cima +Y)
	var rest_h := sk.get_bone_global_rest(hi).basis
	var ylim := deg_to_rad(float(config.get("head_look_yaw_deg", 58.0)))
	var pdown := deg_to_rad(float(config.get("head_look_pitch_down_deg", 66.0)))
	var pup := deg_to_rad(float(config.get("head_look_pitch_up_deg", 24.0)))
	var ns := clampf(float(config.get("head_look_neck_share", 0.42)), 0.0, 1.0)
	var yaw := _look_yaw
	var pit := _look_pitch
	for _it in 3:
		var rn := Basis(up, yaw * ns) * Basis(lat, pit * ns)
		var ho: Vector3 = ng.origin + rn * (hg.origin - ng.origin) if ni >= 0 else hg.origin
		var eye_w: Vector3 = ho + (Basis(up, yaw) * Basis(lat, pit) * rest_h) * _look_eye_local
		var d: Vector3 = tgt - eye_w
		if d.length() < 0.05:
			return
		yaw = clampf(atan2(-d.z, d.x), -ylim, ylim)
		pit = clampf(atan2(d.y, Vector2(d.x, d.z).length()), -pdown, pup)
	var k := 1.0 - exp(-float(config.get("head_look_speed", 24.0)) * maxf(delta, 0.0))
	_look_yaw = lerp_angle(_look_yaw, yaw, k)
	_look_pitch = lerpf(_look_pitch, pit, k)
	var sway := deg_to_rad(float(config.get("head_look_sway_deg", 0.5)))
	var ya := _look_yaw + sin(_anim_time * 0.83 + 0.6) * sway
	var pa := _look_pitch + sin(_anim_time * 1.21) * sway * 0.8
	var rn2 := Basis(up, ya * ns) * Basis(lat, pa * ns)
	var head_o: Vector3 = hg.origin
	if ni >= 0:
		ng.basis = rn2 * sk.get_bone_global_rest(ni).basis
		sk.set_bone_global_pose_override(ni, ng, 1.0, true)
		head_o = ng.origin + rn2 * (hg.origin - ng.origin)
	hg.origin = head_o
	hg.basis = Basis(up, ya) * Basis(lat, pa) * rest_h
	sk.set_bone_global_pose_override(hi, hg, 1.0, true)
	_apply_eye_pose(hg)


# ------------------------------------------------------------------ grade

func _deferred_build_nav() -> void:
	# Os collision shapes do quarto entram no espaço físico depois do build.
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	if not bool(config.get("use_navigation", true)):
		_finish_placing()
		return
	var space := get_world_3d().direct_space_state
	if space == null:
		_finish_placing()
		return
	var nav := DrifterNavGrid.new()
	var ok := _build_nav(nav, space)
	if not ok:
		_finish_placing()
		return
	_nav = nav
	if _placing:
		_relocate_far()
	_make_patrol_points()
	_finish_placing()


func _build_nav(nav: DrifterNavGrid, space: PhysicsDirectSpaceState3D) -> bool:
	var center := global_position
	var raw: Variant = config.get("grid_center", [])
	if raw is Vector3:
		center = raw
	elif raw is Array and (raw as Array).size() == 3:
		center = Vector3(float(raw[0]), float(raw[1]), float(raw[2]))
	return nav.build_from_space(
		space,
		center,
		float(config.get("grid_half_extent", 5.5)),
		float(config.get("grid_cell", 0.45)),
		1,
		float(config.get("nav_radius", -1.0)),
		bool(config.get("nav_require_floor", false)),
		float(config.get("grid_half_extent_z", -1.0))
	)


func _finish_placing() -> void:
	if not _placing:
		return
	_placing = false
	visible = state != State.DORMANT


## Nasce no ponto caminhável VÁLIDO MAIS DISTANTE do jogador: busca exaustiva
## nos centros de célula livres da grade, só entre os alcançáveis pela BFS
## (path_distances garante que existe rota no walk grid até o jogador), fora
## de spawn_exclude (salas/elevador) e, quando o mapa permite, a pelo menos
## spawn_min_euclid em linha reta. Sem isso o evento do labirinto o punha
## 2,5 m atrás do jogador — dentro do elevador — e cada respawn virava outra
## morte em 2 s. Antes havia uma janela spawn_min_path..spawn_max_path e um
## sorteio; se nenhuma célula caía na janela, ele ficava no ponto original
## (colado no elevador) em vez de ir para o ponto mais distante.
func _relocate_far() -> void:
	if _nav == null or not _nav.built or player == null or not is_instance_valid(player):
		return
	var ppos := player.global_position
	var pcell := _nav.world_to_cell(ppos)
	var dist := _nav.path_distances(ppos)
	var has_path := not dist.is_empty()
	var ids: Array[Vector2i] = []
	if has_path:
		for id: Vector2i in dist:
			ids.append(id)
	else:
		# Jogador fora da grade (ou sem célula livre por perto): vale qualquer
		# célula livre, medida em linha reta, a mais distante possível.
		ids = _nav.walkable_cells()
	if ids.is_empty():
		return
	var dmin := maxf(float(config.get("spawn_min_path", 0.0)), 0.0)
	var emin := maxf(float(config.get("spawn_min_euclid", 12.0)), 12.0)
	var excl: Array = config.get("spawn_exclude", [])
	var cand_pos: Array[Vector3] = []
	var cand_path: Array[float] = []
	var cand_euclid: Array[float] = []
	for id: Vector2i in ids:
		# nunca na célula do jogador
		if id == pcell:
			continue
		var p := _nav.cell_to_world(id, global_position.y)
		var euc := Vector2(p.x - ppos.x, p.z - ppos.z).length()
		# nem colado nele (célula igual/adjacente)
		if euc < maxf(_nav.cell_size * 0.75, 0.4):
			continue
		var skip := false
		for r: Variant in excl:
			if r is Array and (r as Array).size() == 4 and p.x >= float(r[0]) and p.x <= float(r[2]) and p.z >= float(r[1]) and p.z <= float(r[3]):
				skip = true
				break
		if skip:
			continue
		cand_pos.append(p)
		cand_path.append(float(dist[id]) if has_path else 0.0)
		cand_euclid.append(euc)
	if cand_pos.is_empty():
		return
	# 1º passe: entre os válidos que respeitam os mínimos (caminho e linha
	# reta), o mais distante em CAMINHO (BFS) e, no empate, em linha reta
	# (e, se ainda empatar, fora da vista do jogador). 2º passe: se o labirinto
	# for curto demais para os mínimos, o mais distante disponível.
	var best := -1
	for strict in [true, false]:
		for i in cand_pos.size():
			if strict and (float(cand_path[i]) < dmin or float(cand_euclid[i]) < emin):
				continue
			var better := false
			if best < 0:
				better = true
			elif float(cand_path[i]) > float(cand_path[best]) + 0.001:
				better = true
			elif absf(float(cand_path[i]) - float(cand_path[best])) <= 0.001:
				if float(cand_euclid[i]) > float(cand_euclid[best]) + 0.001:
					better = true
				elif absf(float(cand_euclid[i]) - float(cand_euclid[best])) <= 0.001:
					better = _visible_from_player(cand_pos[best]) and not _visible_from_player(cand_pos[i])
			if better:
				best = i
		if best >= 0:
			break
	if best < 0:
		return
	var chosen := cand_pos[best]
	global_position = chosen
	home_position = chosen
	last_noise = chosen
	_path.clear()
	_path_index = 0


func _visible_from_player(p: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	if space == null or player == null:
		return false
	var q := PhysicsRayQueryParameters3D.create(player.global_position + Vector3(0, 1.45, 0), p + Vector3(0, 1.6, 0))
	q.collision_mask = 1
	return space.intersect_ray(q).is_empty()


func _make_patrol_points() -> void:
	_patrol_points.clear()
	var configured: Array = config.get("patrol_points", [])
	if not configured.is_empty():
		for p in configured:
			if p is Vector3:
				_patrol_points.append(p)
		return
	if _nav == null or not _nav.built:
		return
	var radius := float(config.get("patrol_radius", 3.8))
	var candidates: Array[Vector3] = []
	for id in _nav.walkable_cells():
		var p := _nav.cell_to_world(id, home_position.y)
		var d := Vector2(p.x - home_position.x, p.z - home_position.z).length()
		if d > 1.1 and d <= radius:
			candidates.append(p)
	if candidates.is_empty():
		return
	candidates.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		return atan2(a.z - home_position.z, a.x - home_position.x) < atan2(b.z - home_position.z, b.x - home_position.x)
	)
	var count := mini(6, candidates.size())
	for i in count:
		_patrol_points.append(candidates[int(float(i) * float(candidates.size()) / float(count))])


## Recalcula a grade (usado depois de um teleporte por evento de roteiro).
func rebuild_navigation() -> void:
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	var space := get_world_3d().direct_space_state
	if space == null:
		return
	var nav := DrifterNavGrid.new()
	if _build_nav(nav, space):
		_nav = nav
		_patrol_points.clear()
		_make_patrol_points()
		# o caminho em curso foi calculado na grade anterior; com a topologia mudada
		# (portas do elevador abrindo/fechando ou o selo do vão) ele passaria por
		# células agora sólidas — "Drifter dentro da parede" na caçada
		_path.clear()
		_path_index = 0
		_repath_timer = 0.0
		# se a topologia mudou e ele ficou num ponto que virou sólido (o selo do
		# vão do elevador pode nascer em cima de quem vinha caçando pela porta),
		# tira para a célula livre mais próxima em vez de ficar preso na parede
		var here := _nav.world_to_cell(global_position)
		if _nav.in_bounds(here) and _nav.astar.is_point_solid(here):
			var dest := _nearest_walkable_cell(here)
			if dest.x > -100000:
				global_position = _nav.cell_to_world(dest, global_position.y)
		# Chegada pelo elevador: a grade nasce com as portas fechadas (cabine
		# isolada), o _relocate_far() do _deferred_build_nav não acha célula e
		# ele fica no fallback colado no elevador, com o jogador. Quando a grade
		# reconecta (open_elevator), o adormecido vai para o ponto mais longe.
		if state == State.DORMANT and not _placing:
			var before := global_position
			_relocate_far()
			if not global_position.is_equal_approx(before):
				_patrol_points.clear()
				_make_patrol_points()


## Célula livre mais próxima por BFS em cruz (para o resgate pós-rebuild da grade).
func _nearest_walkable_cell(from: Vector2i) -> Vector2i:
	var seen := {from: true}
	var queue: Array[Vector2i] = [from]
	var head := 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		if _nav.in_bounds(c) and not _nav.astar.is_point_solid(c):
			return c
		for dir in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx: Vector2i = c + dir
			if not seen.has(nx):
				seen[nx] = true
				queue.append(nx)
	return Vector2i(-100000, -100000)


# ------------------------------------------------------------------ loop

## Sempre de frente para o jogador: parado, patrulhando, investigando ou
## "perdido" (sem linha de visão), o corpo gira pelo ângulo mais curto até
## encarar a posição dele. Só não gira DORMANT, durante _placing (escolhendo
## o ponto de nascimento) ou com a IA desligada. O giro é separado da
## locomoção: _move_to translada por direção própria, então a rotação não
## altera o caminho nem o "não anda enquanto observado" (pausa/modal).
func _process(delta: float) -> void:
	if not bool(config.get("enabled", true)):
		return
	if _placing or state == State.DORMANT:
		return
	if player == null or not is_instance_valid(player):
		return
	_face_player(delta)


func _physics_process(delta: float) -> void:
	if not bool(config.get("enabled", true)):
		return
	if player == null or not is_instance_valid(player) or not is_inside_tree():
		return
	if _placing:
		return
	state_time += delta
	_catch_cooldown = maxf(0.0, _catch_cooldown - delta)
	_animate(delta)
	_tick_audio(delta)
	# Encostar nele (por trás, fora do cone) não pode atravessar o corpo:
	# a um braço de distância ele sente o jogador.
	if activated and not player.hidden and state in [State.PATROL, State.STALK, State.INVESTIGATE, State.SEARCH] \
			and _flat_distance(player.global_position) < float(config.get("catch_distance", 0.9)) + 0.4:
		last_seen = player.global_position
		_set_state(State.CHASE)
	if _hunt_wait > 0.0:
		_hunt_wait -= delta
		if _hunt_wait <= 0.0 and activated and state in [State.STALK, State.INVESTIGATE, State.PATROL, State.SEARCH]:
			last_seen = player.global_position
			_hunt_clock = float(config.get("hunt_refresh", 1.5))
			_set_state(State.CHASE)
	match state:
		State.DORMANT:
			# Adormecido não acorda por visão nem por ruído: só activate() /
			# _set_state() explícitos (evento da sala, QA). O _scan() aqui fazia
			# ele acordar sozinho ao ver o jogador (ex.: colado no elevador).
			if activated:
				_set_state(State.PATROL)
		State.PATROL:
			_do_patrol(delta)
			_scan()
		State.STALK:
			# Não atravessa o corpo do jogador: com o jogador OCULTO (esconderijo,
			# elevador) o gatilho de proximidade acima não roda e ele caminhava até
			# o ponto exato onde o jogador está (QA elevator_lab: STALK a 0,10 m).
			# Também segura a 0,45 m em qualquer caso, por segurança.
			var pd_st := _flat_distance(player.global_position)
			if pd_st < 0.45 or (player.hidden and pd_st < float(config.get("catch_distance", 0.9)) + 0.5):
				_face_player(delta)
			else:
				_move_to(last_noise, float(config.get("stalk_speed", 1.65)), delta)
			if _flat_distance(last_noise) < 0.5 or state_time > 8.0:
				_set_state(State.INVESTIGATE)
			_scan()
		State.INVESTIGATE:
			_look_around(delta)
			if state_time >= float(config.get("investigate_time", 4.0)):
				_set_state(State.PATROL if activated else State.DORMANT)
		State.CHASE:
			_do_chase(delta)
		State.SEARCH:
			_do_search(delta)
		State.RETREAT:
			_do_retreat(delta)
		State.CATCH:
			_face_player(delta)
			if state_time >= float(config.get("catch_freeze", 1.1)):
				_set_state(State.RETREAT)
	# O olhar é aplicado no FIM do passo de física, depois de _move_to/_face_player
	# (e depois do _catch, que pausa a árvore): mirar antes do deslocamento do
	# quadro deixava a cabeça 6–9° fora a queima-roupa (0,36 m dos olhos à câmera).
	_apply_look(delta)


func _do_patrol(delta: float) -> void:
	if _patrol_points.is_empty():
		_look_around(delta)
		return
	if _patrol_wait > 0.0:
		_patrol_wait -= delta
		_look_around(delta)
		return
	var target := _patrol_points[_patrol_index % _patrol_points.size()]
	if _move_to(target, float(config.get("patrol_speed", 1.15)), delta):
		_patrol_index = (_patrol_index + 1) % _patrol_points.size()
		_patrol_wait = float(config.get("patrol_wait", 1.6))


func _do_chase(delta: float) -> void:
	if player.hidden:
		_lost_time += delta
	else:
		_los_timer -= delta
		if _los_timer <= 0.0:
			_los_timer = 0.1
			if _can_see_player():
				last_seen = player.global_position
				_lost_time = 0.0
			elif bool(config.get("hunt", false)):
				# Caçada: sem linha de visão ele segue o rastro (alvo renovado a
				# cada hunt_refresh s, já com a direção do jogador). Só o
				# esconderijo quebra a perseguição.
				_hunt_clock -= 0.1
				if _hunt_clock <= 0.0:
					_hunt_clock = float(config.get("hunt_refresh", 1.5))
					last_seen = _tracked_pos()
				_lost_time = 0.0
			else:
				_lost_time += delta
	if _lost_time >= float(config.get("lose_sight_time", 3.0)):
		_set_state(State.SEARCH)
		return
	var reach := float(config.get("catch_distance", 0.9))
	if _catch_cooldown > 0.0 and not player.hidden and _flat_distance(player.global_position) < reach + 0.5:
		# Bote ainda bloqueado (chegada/renascimento): parado ali o jogador
		# atravessava o corpo dele (QA: 0,27 m). Dá o susto e recua no escuro.
		if player.has_method("scare"):
			player.scare(0.8)
		_set_state(State.RETREAT)
		return
	_move_to(last_seen, float(config.get("chase_speed", 3.85)), delta)
	# Chegou no ponto antigo e não vê ninguém: renova o alvo na hora (antes
	# ficava parado/virava as costas ali até o próximo hunt_refresh).
	if bool(config.get("hunt", false)) and not player.hidden and _flat_distance(last_seen) < 0.5 and not _can_see_player():
		last_seen = _tracked_pos()
	# Corpo encarando quem ele vê enquanto corre atrás (steering/aim separado
	# do caminho: de perto ele não "dá as costas" ao contornar uma esquina).
	if not player.hidden:
		var pd := _flat_distance(player.global_position)
		if pd <= 2.4 or (_can_see_player() and pd <= float(config.get("chase_face_range", 10.0))):
			_face_player(delta)
	if not player.hidden and _catch_cooldown <= 0.0 and _can_see_player() and _flat_distance(player.global_position) <= reach:
		_catch()


func _do_search(delta: float) -> void:
	if state_time >= float(config.get("search_time", 6.0)):
		_set_state(State.PATROL if activated else State.DORMANT)
		return
	if _search_wait > 0.0:
		_search_wait -= delta
		_look_around(delta)
		return
	var offsets := [
		Vector3(1.6, 0, 0.4), Vector3(-0.6, 0, 1.7), Vector3(-1.8, 0, -0.7),
		Vector3(0.4, 0, -1.9), Vector3(0.0, 0, 0.0),
	]
	var off: Vector3 = offsets[_search_index % offsets.size()]
	_search_index += 1
	last_noise = last_seen + off
	if _move_to(last_noise, float(config.get("patrol_speed", 1.15)), delta):
		_search_wait = 1.2


func _do_retreat(delta: float) -> void:
	var away := global_position
	if player != null and not player.hidden:
		var dir := global_position - player.global_position
		dir.y = 0.0
		if dir.length() > 0.01:
			away = global_position + dir.normalized() * 5.0
	else:
		away = home_position
	# recua mais rápido que o sprint do jogador (4,05 m/s): correndo atrás dele
	# o jogador alcançava e atravessava o corpo (QA: 0,06 m em RETREAT)
	_move_to(away, float(config.get("chase_speed", 3.85)) * float(config.get("retreat_speed_mult", 1.12)), delta)
	if state_time >= float(config.get("retreat_time", 3.0)):
		# na caçada ele volta ao rastro pouco depois de recuar
		if activated and bool(config.get("hunt", false)):
			_hunt_wait = maxf(_hunt_wait, float(config.get("hunt_resume", 2.0)))
		_set_state(State.PATROL if activated else State.DORMANT)


## Olhar em volta (investigação/busca) não gira mais o corpo: o giro é o do
## _process, sempre de frente para o jogador; aqui só varre a visão.
func _look_around(_delta: float) -> void:
	_scan()


func _scan() -> void:
	if state == State.DORMANT or player == null or player.hidden:
		return
	if _flat_distance(player.global_position) > float(config.get("vision_range", 18.0)):
		return
	if not is_in_cone(-global_transform.basis.z, player.global_position - global_position, float(config.get("vision_fov_deg", 62.0))):
		return
	if not _can_see_player():
		return
	spotted_player.emit()
	if director != null and is_instance_valid(director):
		director.report_sight()
	last_seen = player.global_position
	activated = true
	_set_state(State.CHASE)


func _can_see_player() -> bool:
	if player == null or player.hidden:
		return false
	var space := get_world_3d().direct_space_state
	if space == null:
		return false
	var from := global_position + Vector3(0, 1.92, 0)
	var to := player.global_position + Vector3(0, 1.45, 0)
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 1
	query.collide_with_bodies = true
	query.collide_with_areas = false
	var hit := space.intersect_ray(query)
	return hit.is_empty()


func _catch() -> void:
	_catch_cooldown = 6.0
	var mode := str(config.get("catch_mode", "scare"))
	caught_player.emit(mode)
	if mode == "kill" and player.has_method("die"):
		if player.has_method("scare"):
			player.scare(1.0)
		player.die()
	elif player.has_method("scare"):
		player.scare(1.0)
	_set_state(State.CATCH)


# ------------------------------------------------------------------ eventos

func activate(mode := "patrol") -> void:
	activated = true
	match mode:
		"chase":
			# Começa a seguir de onde o jogador está — antes, last_seen ficava em
			# (0, 0, 0) e ele cortava o labirinto em linha reta até a origem.
			if player != null and is_instance_valid(player):
				last_seen = player.global_position
				last_noise = player.global_position
			_hunt_clock = float(config.get("hunt_refresh", 1.5))
			# Chegada/renascimento: ele nascia já caçando e, se o jogador corresse
			# na direção dele, matava ~2,5 s depois de renascer (QA story).
			_catch_cooldown = maxf(_catch_cooldown, float(config.get("arrival_grace", 0.0)))
			_hunt_wait = float(config.get("hunt_delay", 0.0))
			_set_state(State.STALK if _hunt_wait > 0.0 else State.CHASE)
		"stalk":
			_set_state(State.STALK)
		_:
			_set_state(State.PATROL)


func set_dormant() -> void:
	activated = false
	_set_state(State.DORMANT)


func teleport(pos: Vector3, yaw := 0.0) -> void:
	global_position = pos
	home_position = pos
	rotation.y = yaw
	_path.clear()
	rebuild_navigation()


func _on_heard_noise(pos: Vector3, loudness: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	# DORMANT só acorda por activate()/_set_state() explícitos: o barulho do
	# jogador ao sair do elevador acordava o Drifter adormecido colado nele.
	if state == State.DORMANT or loudness < 0.15 or state == State.CHASE or state == State.CATCH:
		return
	var range_m := float(config.get("hearing_range", 16.0)) * player.hearing_multiplier
	if global_position.distance_to(pos) > range_m:
		return
	last_noise = pos
	last_seen = pos
	activated = true
	if state == State.STALK:
		# Ruído contínuo (mic) não reinicia o relógio para sempre: o estado
		# ainda expira e vira INVESTIGATE.
		return
	_set_state(State.STALK)


func _on_saw_player() -> void:
	if state == State.DORMANT:
		return
	if player != null and not player.hidden:
		last_seen = player.global_position
		activated = true
		_set_state(State.CHASE)


# ------------------------------------------------------------------ movimento

func _move_to(target: Vector3, speed: float, delta: float) -> bool:
	var flat_target := Vector3(target.x, global_position.y, target.z)
	if _flat_distance(target) < 0.30:
		return true
	var step_target := flat_target
	if bool(config.get("use_navigation", true)):
		# Sem grade pronta ou sem caminho ele espera: andar em linha reta o
		# fazia atravessar as paredes do labirinto.
		if _nav == null or not _nav.built:
			return false
		_repath_timer -= delta
		if _repath_timer <= 0.0 or _path.is_empty():
			_path = _ortho_path(_nav.find_path(global_position, target))
			_path_index = 0
			_repath_timer = 0.45
		if _path.is_empty():
			return false
		while _path_index < _path.size() and _flat_distance(_path[_path_index]) < 0.22:
			_path_index += 1
		if _path_index < _path.size():
			step_target = _path[_path_index]
	var dir := Vector3(step_target.x - global_position.x, 0.0, step_target.z - global_position.z)
	if dir.length() > 0.001:
		# A translação segue o caminho; o giro do corpo é só o do _process
		# (sempre de frente para o jogador), para um não brigar com o outro.
		global_position += dir.normalized() * speed * delta
	return false


func _face(dir: Vector3, delta: float) -> void:
	var look := Vector3(dir.x, 0.0, dir.z)
	if look.length() < 0.001:
		return
	var target_yaw := atan2(-look.x, -look.z)
	var rate := float(config.get("face_turn_speed", 8.0))
	rotation.y = lerp_angle(rotation.y, target_yaw, 1.0 - exp(-rate * delta))


func _face_player(delta: float) -> void:
	if player == null:
		return
	_face(player.global_position - global_position, delta)


func _flat_distance(point: Vector3) -> float:
	return Vector2(point.x - global_position.x, point.z - global_position.z).length()


## Alvo previsto: onde o jogador está indo (posição + velocidade × hunt_lead),
## em vez de onde ele estava quando o rastro foi renovado.
func _tracked_pos() -> Vector3:
	if player == null or not is_instance_valid(player):
		return last_seen
	var pv: Variant = player.get("velocity")
	if not pv is Vector3:
		return player.global_position
	var v := (pv as Vector3)
	v.y = 0.0
	if v.length() > 4.6:
		v = v.normalized() * 4.6
	return player.global_position + v * float(config.get("hunt_lead", 0.45))


func _set_state(next: State) -> void:
	if next == state:
		# Reentrar no mesmo estado (ex.: novo ruído durante STALK) reinicia
		# o relógio e o caminho, mas não reemite o sinal.
		state_time = 0.0
		_path.clear()
		_path_index = 0
		return
	var prev := state
	state = next
	state_time = 0.0
	_path.clear()
	_path_index = 0
	_lost_time = 0.0
	_search_index = 0
	_search_wait = 0.0
	visible = next != State.DORMANT and not _placing
	if next in [State.CHASE, State.CATCH, State.DORMANT] and _whistle_player != null and _whistle_player.playing:
		_whistle_player.stop()
	if next == State.CHASE and prev != State.CHASE and prev != State.CATCH:
		_play_voice()
	state_changed.emit(prev, next)


func _play_voice() -> void:
	if _voice_player == null or _voice_player.stream == null:
		return
	if _voice_player.playing:
		return
	_voice_player.pitch_scale = randf_range(0.93, 1.0)
	_voice_player.play()
	voice_plays += 1


# ------------------------------------------------------------------ testes

static func is_in_cone(forward: Vector3, to_target: Vector3, fov_deg: float) -> bool:
	if to_target.length_squared() < 0.000001:
		return true
	return forward.normalized().dot(to_target.normalized()) >= cos(deg_to_rad(clampf(fov_deg, 1.0, 360.0) * 0.5))


func debug_snapshot() -> Dictionary:
	return {
		"state": state,
		"activated": activated,
		"asset_source": asset_source,
		"patrol_points": _patrol_points.size(),
		"nav_built": _nav != null and _nav.built,
		"catch_mode": str(config.get("catch_mode", "scare")),
		"whistle_plays": whistle_plays,
		"whistle_playing": _whistle_player != null and _whistle_player.playing,
		"whistle_clock": snappedf(_whistle_clock, 0.01),
	}
