class_name MicMonitor
extends Node
## Captura real de microfone -> ruído para o ThreatDirector.
##
## Privacidade: a captura só começa quando o player liga o mic (Q). O bus
## "MicCapture" fica a -80 dB para não realimentar as caixas; o
## AudioEffectCapture lê os frames mesmo assim.
##
## Teste sem hardware:
##   --mic-fake=0.8     injeta um nível fixo (0..1.5) e ignora o dispositivo
##   --mic-no-device    força o caminho de fallback (sem dispositivo)
##
## Em headless/dummy driver não existe entrada de áudio: o monitor fica
## indisponível e o jogo segue em silêncio, sem erro e sem pedir permissão.

signal level_changed(level: float)
signal state_changed(available: bool, enabled: bool, reason: String)

const BUS_NAME := "MicCapture"
const FLOOR_DB := -62.0
const CEIL_DB := -12.0
const MIN_EMIT_LOUDNESS := 0.18
const EMIT_INTERVAL := 0.12
const MAX_LOUDNESS := 1.5

var player: PlayerCharacter
var director: ThreatDirector
var enabled := false
var available := true
var reason := "disabled"
var fake_level := -1.0
var emit_position := Vector3.ZERO

var _capture: AudioEffectCapture
var _mic_player: AudioStreamPlayer
var _bus_idx := -1
var _cooldown := 0.0
var _warned := false
var _forced_unavailable := false


func _ready() -> void:
	_parse_args()
	_ensure_bus()
	if fake_level >= 0.0:
		available = true
		enabled = true
		reason = "fake"
	elif _forced_unavailable or not _device_present():
		available = false
		reason = "no_device"
	elif enabled:
		# --mic-on em um dispositivo real: começa a captura já no ready.
		_start_capture()
	state_changed.emit(available, enabled, reason)


func setup(p: PlayerCharacter, d: ThreatDirector) -> void:
	player = p
	director = d
	if player != null and not player.mic_changed.is_connected(set_enabled):
		player.mic_changed.connect(set_enabled)


func _parse_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--mic-fake="):
			fake_level = clampf(float(arg.split("=", true, 1)[1]), 0.0, MAX_LOUDNESS)
		elif arg == "--mic-fake":
			fake_level = 0.6
		elif arg == "--mic-no-device":
			_forced_unavailable = true
		elif arg == "--mic-on":
			enabled = true


func _device_present() -> bool:
	if _forced_unavailable:
		return false
	# O driver dummy do --headless não abre entrada; não tente capturar.
	if DisplayServer.get_name() == "headless":
		return false
	return not AudioServer.get_input_device_list().is_empty()


func _ensure_bus() -> void:
	_bus_idx = AudioServer.get_bus_index(BUS_NAME)
	if _bus_idx == -1:
		AudioServer.add_bus()
		_bus_idx = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(_bus_idx, BUS_NAME)
		AudioServer.set_bus_send(_bus_idx, &"Master")
	AudioServer.set_bus_volume_db(_bus_idx, -80.0)
	# Reaproveita um AudioEffectCapture existente (recarregar cena não deve
	# empilhar efeitos no mesmo bus).
	for i in range(AudioServer.get_bus_effect_count(_bus_idx) - 1, -1, -1):
		if AudioServer.get_bus_effect(_bus_idx, i) is AudioEffectCapture:
			AudioServer.remove_bus_effect(_bus_idx, i)
	_capture = AudioEffectCapture.new()
	_capture.buffer_length = 0.12
	AudioServer.add_bus_effect(_bus_idx, _capture)


func _exit_tree() -> void:
	_stop_capture()
	_bus_idx = AudioServer.get_bus_index(BUS_NAME)
	if _bus_idx != -1:
		for i in range(AudioServer.get_bus_effect_count(_bus_idx) - 1, -1, -1):
			if AudioServer.get_bus_effect(_bus_idx, i) is AudioEffectCapture:
				AudioServer.remove_bus_effect(_bus_idx, i)


func _start_capture() -> void:
	if _mic_player == null:
		_mic_player = AudioStreamPlayer.new()
		_mic_player.name = "MicStream"
		_mic_player.bus = BUS_NAME
		_mic_player.stream = AudioStreamMicrophone.new()
		add_child(_mic_player)
	_mic_player.play()


func _stop_capture() -> void:
	if _mic_player != null:
		_mic_player.stop()
	if _capture != null:
		_capture.clear_buffer()


func set_enabled(on: bool) -> bool:
	if on:
		if fake_level >= 0.0:
			available = true
		elif _forced_unavailable or not _device_present():
			available = false
			enabled = false
			reason = "no_device"
			_stop_capture()
			state_changed.emit(false, false, reason)
			return false
		if fake_level < 0.0:
			_start_capture()
		available = true
		enabled = true
		reason = "fake" if fake_level >= 0.0 else "capturing"
	else:
		enabled = false
		reason = "disabled"
		_stop_capture()
	state_changed.emit(available, enabled, reason)
	return true


func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if not enabled:
		return
	var level := 0.0
	if fake_level >= 0.0:
		level = fake_level
	elif _capture != null:
		var frames := _capture.get_buffer(_capture.get_frames_available())
		level = loudness_from_frames(frames)
	level = clampf(level, 0.0, MAX_LOUDNESS)
	level_changed.emit(level)
	if level < MIN_EMIT_LOUDNESS or _cooldown > 0.0:
		return
	_cooldown = EMIT_INTERVAL
	var pos := emit_position
	if player != null and is_instance_valid(player):
		pos = player.global_position
	if director != null and is_instance_valid(director):
		director.emit_noise(pos, level)
	else:
		get_tree().call_group("threat_director", "emit_noise", pos, level)


func status() -> Dictionary:
	return {
		"available": available,
		"enabled": enabled,
		"reason": reason,
		"fake": fake_level,
		"bus": BUS_NAME,
		"device_count": AudioServer.get_input_device_list().size(),
	}


func simulate_no_device(on: bool) -> void:
	_forced_unavailable = on


func debug_set_level(level: float) -> void:
	fake_level = clampf(level, 0.0, MAX_LOUDNESS)
	available = true
	reason = "fake"


## --- lógica pura, testável sem dispositivo -------------------------------

static func rms_from_frames(frames: PackedVector2Array) -> float:
	if frames.is_empty():
		return 0.0
	var sum := 0.0
	for frame in frames:
		sum += float(frame.x) * float(frame.x) + float(frame.y) * float(frame.y)
	# média por amostra (L+R) -> raiz
	return sqrt(sum / float(frames.size() * 2))


static func loudness_from_rms(rms: float) -> float:
	if rms <= 0.000001:
		return 0.0
	var db := linear_to_db(rms)
	return db_to_loudness(db)


static func db_to_loudness(db: float) -> float:
	if db <= FLOOR_DB:
		return 0.0
	var t := clampf((db - FLOOR_DB) / (CEIL_DB - FLOOR_DB), 0.0, 1.0)
	# curva quadrática: sussurro quase não chega, voz/grito satura
	return clampf(t * t * MAX_LOUDNESS, 0.0, MAX_LOUDNESS)


static func loudness_from_frames(frames: PackedVector2Array) -> float:
	return loudness_from_rms(rms_from_frames(frames))
