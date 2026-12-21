extends RefCounted
## Fase "viagem_elevador" (b03_sequencia) — sequência de viagem do elevador.
## Rode com:  bash C:/dm-work/agents/tools/qa_slot.sh t1 viagem_elevador
##
## Instrumenta a viagem REAL (painel → _on_floor_selected → _travel_to_floor) e
## mede a sequência inteira. Cada check falharia se o comportamento antigo
## voltasse:
##  (a) as portas fecham SEM prender a visão do jogador (sem cinematic, yaw/pitch
##      preservados ao ir para o centro, mouse ainda gira a câmera);
##  (b) descida ~5 s com som (elevator_descend; fallback elevator_motor) e a
##      música de elevador em loop (~-14 dB) + cabine se mexendo (luz, visor, câmera);
##  (c) tela PRETA (fade alpha = 1) no instante do teleporte para o labirinto;
##  (d) fade in com o jogador ainda na cabine (portas fechadas), mesma direção de
##      olhar, e a música seguindo por ~5 s (mesmo loop, sumindo suave no fim);
##  (e) elevator_arrive + portas abrindo;
##  (f) controle/HUD/prompts/trilha de volta, sem cinematic, floor/maze_floor certos;
##  (g) recusas (queda, SOBRECARGA, mesmo andar, 11) não deixam _traveling preso;
##  (h) 2ª/3ª viagens (labirinto 2 → 1 → corredor), pedido no meio da viagem é
##      ignorado e só existe um player de música.
## Sem elevator_descend.ogg / elevator_music.ogg (b04), a fase valida o fallback
## declarado e diz isso no detalhe — com os arquivos presentes ela cobra o som real.


const DESCEND_FILE := "res://assets/audio/elevator_descend.ogg"
const MUSIC_FILE := "res://assets/audio/elevator_music.ogg"


static func _luma(img_path: String) -> float:
	var img := Image.load_from_file(img_path)
	if img == null:
		return -1.0
	img.resize(64, 36, Image.INTERPOLATE_BILINEAR)
	var total := 0.0
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			total += (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b) * 255.0
			n += 1
	return total / maxf(1.0, float(n))


static func _ang_diff(a: float, b: float) -> float:
	return absf(wrapf(a - b, -PI, PI))


static func _lift_players(main) -> int:
	var n := 0
	for c in main.get_children():
		if str(c.name) == "LiftMusic":
			n += 1
	return n


## Espera a condição virar verdadeira (ou estourar o tempo). Devolve o tempo.
static func _wait_until(q, cond: Callable, timeout: float, step := 0.05) -> float:
	var t := 0.0
	while t < timeout and not bool(cond.call()):
		await q._w(step)
		t += step
	return t


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261260)
	Game.add_item("mapa")
	Game.set_flag("map_taken", true)
	var main = q.main
	main._load_location("corredor", "", false)
	await q._w(1.2)
	q._connect_player()
	var player = main.player
	q._check("ponto de partida: corredor com o jogador no controle", str(main.current_location) == "corredor" and player != null and not bool(player.cinematic), "loc=%s" % str(main.current_location))
	if player == null:
		return

	var ev := main.world.find_child("Elevator", true, false) as Node3D
	var center: Vector3 = main.world.elevator_center_point()
	q._check("corredor tem elevador com centro de cabine", ev != null and center != Vector3.ZERO, "ev=%s center=%s" % [str(ev != null), str(center)])
	if ev == null or center == Vector3.ZERO:
		return
	var bx: Vector3 = ev.global_transform.basis.x
	var out_dir: Vector3 = ev.global_transform.basis.z
	var door_yaw := atan2(-out_dir.x, -out_dir.z)
	# Pose de partida: dentro da cabine, encostado no lado, olhando para a PAREDE
	# LATERAL (de propósito não para a porta), com pitch inclinado.
	var yaw_start := atan2(-bx.x, -bx.z) + 0.22
	var pitch_start := 0.16
	# como no jogo: o elevador já está aberto (chamado) quando o jogador entra
	# e usa o painel interno — as portas têm de fechar de verdade na viagem.
	main.world.open_elevator()
	await q._w(1.3)
	q._check("portas do elevador abertas antes de usar o painel (como no jogo)", bool(main.world.get("_elevator_open")), "open=%s" % str(main.world.get("_elevator_open")))
	var spot: Vector3 = center + bx * 0.32 - out_dir * 0.04
	player.teleport(Vector3(spot.x, 0.05, spot.z), yaw_start)
	player.set_pitch(pitch_start)
	await q._w(0.35)
	q._check("pose de teste olha para o lado (yaw inicial longe do yaw da porta)", _ang_diff(player.rotation.y, door_yaw) > 0.5, "yaw=%.3f porta=%.3f" % [player.rotation.y, door_yaw])

	# ------------- 1ª viagem: corredor (0) → labirinto do andar 2 -------------
	Audio.sfx_reset()
	main.open_elevator_panel()
	await q._w(0.45)
	q._check("painel de andares abre pelo caminho real (modal + pausa)", main.floor_panel.is_active() and bool(main.get("_modal")), "panel=%s modal=%s" % [str(main.floor_panel.is_active()), str(main.get("_modal"))])
	var order: Array = Game.FLOOR_ORDER
	var buttons: Array = main.floor_panel.get("_buttons")
	var idx := order.find(2)
	if idx < 0 or idx >= buttons.size():
		q._check("botão do andar 2 existe no painel", false, "idx=%d botoes=%d" % [idx, buttons.size()])
		return
	await q._click(buttons[idx])

	# --- (a) portas fecham com a visão livre ---------------------------------
	await q._w(0.10)
	var log: Dictionary = main.ride_log
	q._check("viagem começa pelo clique no andar 2 (_traveling, log)", bool(main.get("_traveling")) and int(log.get("to_floor", -1)) == 2 and int(log.get("from_floor", -1)) == 0, "traveling=%s from=%s to=%s" % [str(main.get("_traveling")), str(log.get("from_floor", "?")), str(log.get("to_floor", "?"))])
	q._check("(a) portas fecham SEM cinematic: só o andar fica bloqueado, a câmera não", not bool(player.cinematic) and bool(player.travel_lock), "cinematic=%s travel_lock=%s" % [str(bool(player.cinematic)), str(bool(player.travel_lock))])
	q._check("(a) sem modal/pausa e com o HUD fora durante a viagem", not bool(main.get("_modal")) and not (Engine.get_main_loop() as SceneTree).paused and not bool(main.hud.visible), "modal=%s paused=%s hud=%s" % [str(main.get("_modal")), str((Engine.get_main_loop() as SceneTree).paused), str(bool(main.hud.visible))])
	var d_center := Vector2(player.global_position.x - center.x, player.global_position.z - center.z).length()
	q._check("(a) jogador vai ao centro da cabine mantendo yaw/pitch (não vira para a porta)", _ang_diff(player.rotation.y, yaw_start) < 0.02 and absf(player.head.rotation.x - pitch_start) < 0.02 and d_center < 0.08, "yaw=%.3f (era %.3f) pitch=%.3f (era %.3f) d_centro=%.3f" % [player.rotation.y, yaw_start, player.head.rotation.x, pitch_start, d_center])
	q._check("(a) portas em fechamento (world._elevator_open = false)", main.world != null and not bool(main.world.get("_elevator_open")), str(main.world.get("_elevator_open") if main.world != null else "sem mundo"))
	# o jogador gira a câmera com o mouse PARA a porta durante o fechamento:
	# se o yaw segue, é o olhar dele (antes o cinematic travava isso).
	var need := wrapf(door_yaw - player.rotation.y, -PI, PI)
	player._apply_mouse_look(Vector2(-need / player.mouse_sens, 0.0))
	await q._w(0.30)
	var yaw_look: float = player.rotation.y
	q._check("(a) olhar com mouse funciona durante o fechamento (yaw seguiu o mouse)", _ang_diff(yaw_look, door_yaw) < 0.12 and _ang_diff(yaw_start, door_yaw) > 0.5, "yaw=%.3f alvo_porta=%.3f" % [yaw_look, door_yaw])
	var phase_shot := str(main.get("_ride_phase"))
	var shot_closing: String = await q._shot("01_portas_fechando")
	var luma_closing := _luma(shot_closing)
	q._check("captura 'portas fechando' ainda na fase portas e não preta", phase_shot == "portas" and luma_closing > 4.0, "fase=%s luma=%.2f" % [phase_shot, luma_closing])

	# --- (b) descida ~5 s: som + música em loop + cabine se mexendo ----------
	await _wait_until(q, func() -> bool: return str(main.get("_ride_phase")) == "descida", 3.0, 0.04)
	await q._w(0.12)
	log = main.ride_log
	var has_descend_file := ResourceLoader.exists(DESCEND_FILE)
	var has_music_file := ResourceLoader.exists(MUSIC_FILE)
	var desc_name := str(log.get("descend_sfx", ""))
	var desc_count := int(Audio.sfx_counts.get(desc_name, 0))
	q._check("(b) descida começa depois das portas fecharem", str(main.get("_ride_phase")) == "descida" and bool(log.has("descend_start_ms")), "fase=%s" % str(main.get("_ride_phase")))
	if has_descend_file:
		q._check("(b) elevator_descend.ogg tocou na descida", desc_name == "elevator_descend" and desc_count >= 1, "sfx=%s count=%d last=%s" % [desc_name, desc_count, Audio.sfx_last])
	else:
		q._check("(b) [fallback sem elevator_descend.ogg] elevator_motor tocou no lugar", desc_name == "elevator_motor" and desc_count >= 1, "sfx=%s count=%d last=%s" % [desc_name, desc_count, Audio.sfx_last])
	var music_player: AudioStreamPlayer = main._lift_music
	if has_music_file:
		var loop_ok := music_player != null and music_player.stream is AudioStreamOggVorbis and bool((music_player.stream as AudioStreamOggVorbis).loop)
		q._check("(b) música de elevador toca em LOOP na descida (player próprio, bus MusicDuck, -14 dB)", music_player != null and music_player.playing and loop_ok and str(music_player.bus) == "MusicDuck" and absf(music_player.volume_db + 14.0) < 0.6, "player=%s playing=%s loop=%s bus=%s db=%.1f" % [str(music_player != null), str(music_player != null and music_player.playing), str(loop_ok), str(music_player.bus) if music_player != null else "-", music_player.volume_db if music_player != null else 0.0])
	else:
		q._check("(b) [fallback sem elevator_music.ogg] viagem segue sem música e declara ausência", bool(log.get("music_missing", false)) and (music_player == null or not music_player.playing), "missing=%s tocando=%s" % [str(log.get("music_missing", false)), str(music_player != null and music_player.playing)])
	q._check("(b) a trilha da sala anterior sai de cena durante a descida (Music.state vazio)", str(Music.state) == "", "music=%s" % str(Music.state))

	# amostra ~1,9 s da descida: câmera vibrando, luz piscando, visor mudando
	var head_y0: float = player.head.position.y
	var head_min := head_y0
	var head_max := head_y0
	var cam_y_min := 0.0
	var cam_y_max := 0.0
	var light_min := 99.0
	var light_max := -99.0
	var labels_seen: Array = []
	for i in 24:
		await q._w(0.08)
		head_min = minf(head_min, player.head.position.y)
		head_max = maxf(head_max, player.head.position.y)
		cam_y_min = minf(cam_y_min, player.camera.position.y)
		cam_y_max = maxf(cam_y_max, player.camera.position.y)
		var sl: Variant = main._ride_light_spot
		if sl != null and is_instance_valid(sl):
			light_min = minf(light_min, (sl as SpotLight3D).light_energy)
			light_max = maxf(light_max, (sl as SpotLight3D).light_energy)
		var lbl: Variant = main._ride_floor_label
		if lbl != null and is_instance_valid(lbl):
			var tx := (lbl as Label3D).text
			if not labels_seen.has(tx):
				labels_seen.append(tx)
	log = main.ride_log
	q._check("(b) a cabine desce visualmente: câmera balança (bob vertical + tremor leves, sem enjoo)", head_max - head_min > 0.004 and head_max - head_min < 0.09 and (cam_y_max - cam_y_min) > 0.003 and float(log.get("shake_max", 0.0)) > 0.003, "head_pp=%.4f cam_y_pp=%.4f shake_max=%.4f quadros=%d" % [head_max - head_min, cam_y_max - cam_y_min, float(log.get("shake_max", 0.0)), int(log.get("fx_frames", 0))])
	if light_max > light_min:
		q._check("(b) luz da cabine pisca de leve na descida", light_min > 0.5 and (light_max - light_min) > 0.04 * light_max, "min=%.3f max=%.3f" % [light_min, light_max])
	else:
		q._check("(b) luz da cabine (SpotLight3D) encontrada para a piscada", false, "spot=%s" % str(main._ride_light_spot != null))
	q._check("(b) visor do andar já mudou durante a descida (amostra)", not bool(log.get("label_bound", false)) or (labels_seen.has("00") and labels_seen.has("01")), "limitado=%s vistos=%s" % [str(log.get("label_bound", false)), str(labels_seen)])
	if has_music_file:
		q._check("(b) música segue tocando no meio da descida", music_player != null and music_player.playing, "playing=%s" % str(music_player != null and music_player.playing))
	var shot_down: String = await q._shot("02_descida")
	q._check("captura 'durante a descida' não está preta", _luma(shot_down) > 4.0, "luma=%.2f" % _luma(shot_down))

	# --- (c) fade out → tela preta → teleporte --------------------------------
	await _wait_until(q, func() -> bool: return float(main.fade.color.a) >= 0.02, 4.0, 0.04)
	await _wait_until(q, func() -> bool: return main.ride_log.has("teleport_ms"), 4.0, 0.02)
	var black_at_teleport := float(main.fade.color.a)
	var loc_at_black := str(main.current_location)
	var shot_black: String = await q._shot("03_tela_preta")
	var luma_black := _luma(shot_black)
	var black_after_shot := float(main.fade.color.a)
	log = main.ride_log
	var descend_ms := int(log.get("descend_end_ms", 0)) - int(log.get("descend_start_ms", 0))
	var doors_ms := int(log.get("doors_closed_ms", 0)) - int(log.get("t0_ms", 0))
	q._check("(b) descida durou ~5 s (medido no relógio)", descend_ms >= 4700 and descend_ms <= 5600, "descida=%.2f s" % (descend_ms / 1000.0))
	q._check("portas fechando duraram ~1 s antes da descida", doors_ms >= 900 and doors_ms <= 1400, "portas=%.2f s" % (doors_ms / 1000.0))
	q._check("(c) tela PRETA no instante do teleporte (fade chegou a 1 e ficou preto)", bool(log.has("fade_out_done_ms")) and int(log.get("teleport_ms", 0)) >= int(log.get("fade_out_done_ms", 0)) and black_at_teleport >= 0.99 and black_after_shot >= 0.99, "alpha=%.2f depois_captura=%.2f fade_out_ms=%s teleporte_ms=%s" % [black_at_teleport, black_after_shot, str(log.get("fade_out_done_ms", "?")), str(log.get("teleport_ms", "?"))])
	q._check("(c) captura da tela preta é preta de fato (luma < 6)", luma_black >= 0.0 and luma_black < 6.0, "luma=%.2f" % luma_black)
	q._check("(c) com a tela preta o teleporte já trocou para o labirinto do andar 2", loc_at_black == "labirinto" and str(main.current_location) == "labirinto" and Game.current_floor() == 2 and int(Game.run.get("maze_floor", -2)) == 2 and int(Game.run.get("floor", -1)) == 2 and int(Game.run.get("elevator_floor", -1)) == 2 and bool(Game.get_flag("elevator_used", false)) and str(log.get("dest_loc", "")) == "labirinto", "loc=%s loc_preto=%s floor=%s maze=%s" % [str(main.current_location), loc_at_black, str(Game.run.get("floor", -1)), str(Game.run.get("maze_floor", -2))])

	# --- (d) fade in com o jogador ainda na cabine; música por ~5 s ----------
	await _wait_until(q, func() -> bool: return float(main.fade.color.a) <= 0.02, 3.0, 0.04)
	log = main.ride_log
	var ev2 := main.world.find_child("Elevator", true, false) as Node3D
	var center2: Vector3 = main.world.elevator_center_point()
	var dist2 := -1.0
	if center2 != Vector3.ZERO:
		dist2 = Vector2(player.global_position.x - center2.x, player.global_position.z - center2.z).length()
	q._check("(d) fade in termina com o jogador AINDA na cabine do novo andar e portas fechadas", str(main.current_location) == "labirinto" and ev2 != null and dist2 >= 0.0 and dist2 < 0.5 and not bool(main.world.get("_elevator_open")) and bool(main.get("_traveling")) and bool(player.travel_lock) and not bool(main.hud.visible) and not bool(player.cinematic), "d_centro=%.2f open=%s traveling=%s lock=%s hud=%s cine=%s" % [dist2, str(main.world.get("_elevator_open")), str(main.get("_traveling")), str(bool(player.travel_lock)), str(bool(main.hud.visible)), str(bool(player.cinematic))])
	var yaw_expect := float(log.get("yaw_at_teleport", 99.0)) + float(log.get("ev_yaw_to", 0.0)) - float(log.get("ev_yaw_from", 0.0))
	var new_door_yaw := 99.0
	if ev2 != null:
		var out2: Vector3 = ev2.global_transform.basis.z
		new_door_yaw = atan2(-out2.x, -out2.z)
	q._check("(d) o olhar atravessa o teleporte em relação à cabine: quem olhava as portas continua nas portas", _ang_diff(player.rotation.y, yaw_expect) < 0.05 and absf(player.head.rotation.x - float(log.get("pitch_at_teleport", 99.0))) < 0.05 and _ang_diff(player.rotation.y, new_door_yaw) < 0.15, "yaw=%.3f esperado=%.3f porta_nova=%.3f porta_velha=%.3f giro_cabine=%.3f pitch=%.3f" % [player.rotation.y, yaw_expect, new_door_yaw, door_yaw, float(log.get("ev_yaw_to", 0.0)) - float(log.get("ev_yaw_from", 0.0)), player.head.rotation.x])
	if has_music_file:
		q._check("(d) a MESMA música de elevador continua no fade in (mesmo player, loop sem cortar)", music_player != null and music_player.playing and bool(main.get("_traveling")), "playing=%s db=%.1f" % [str(music_player != null and music_player.playing), music_player.volume_db if music_player != null else 0.0])
	var shot_cabin: String = await q._shot("04_fade_in_cabine")
	q._check("captura 'fade in na cabine' não está preta", _luma(shot_cabin) > 4.0, "luma=%.2f" % _luma(shot_cabin))

	# acompanha os ~5 s de música na cabine até o som de chegada
	var music_all_playing := true
	var db_fade_seen := false
	var min_db := 0.0
	var arr_wait := 0.0
	while arr_wait < 8.0 and not main.ride_log.has("arrive_ms"):
		await q._w(0.05)
		arr_wait += 0.05
		if main.ride_log.has("arrive_ms"):
			break
		if music_player != null:
			if music_player.playing:
				min_db = minf(min_db, music_player.volume_db)
				if music_player.volume_db <= -20.0:
					db_fade_seen = true
			else:
				# parou antes da chegada: ou o loop falhou ou o fade cortou seco
				music_all_playing = false
	log = main.ride_log
	var post_ms := int(log.get("arrive_ms", 0)) - int(log.get("fade_in_done_ms", 0))
	q._check("(d) a música de elevador tocou ~5 s depois do fade in (medido)", post_ms >= 4600 and post_ms <= 6000, "pos_fade_in=%.2f s" % (post_ms / 1000.0))
	if has_music_file:
		q._check("(d) música sem corte abrupto: tocou até o fim e o volume desceu suave (fade)", music_all_playing and db_fade_seen and min_db <= -20.0, "tocou_ate_o_fim=%s fade_visto=%s min_db=%.1f" % [str(music_all_playing), str(db_fade_seen), min_db])
		q._check("(d) música para na chegada, antes de as portas abrirem", music_player != null and not music_player.playing and absf(music_player.volume_db + 14.0) < 0.6, "playing=%s db=%.1f" % [str(music_player != null and music_player.playing), music_player.volume_db if music_player != null else 0.0])
	else:
		q._check("(d) [fallback sem elevator_music.ogg] nenhum player de música preso tocando", music_player == null or not music_player.playing, "playing=%s" % str(music_player != null and music_player.playing))

	# --- (e) chegada: som confirma + portas abrindo ---------------------------
	var arrive_sfx := int(Audio.sfx_counts.get("elevator_arrive", 0))
	q._check("(e) som de chegada elevator_arrive tocou ao parar no andar", arrive_sfx >= 1, "count=%d last=%s" % [arrive_sfx, Audio.sfx_last])
	q._check("(e) as portas abrem na chegada (world._elevator_open = true)", main.world != null and bool(main.world.get("_elevator_open")), str(main.world.get("_elevator_open") if main.world != null else "sem mundo"))
	await q._w(0.35)
	var shot_open: String = await q._shot("05_chegada_portas_abrindo")
	q._check("captura 'chegada com portas abrindo' não está preta", _luma(shot_open) > 4.0, "luma=%.2f" % _luma(shot_open))
	q._check("na chegada o controle ainda não voltou (portas abrindo, fase chegada)", bool(main.get("_traveling")) and bool(player.travel_lock) and str(main.get("_ride_phase")) == "chegada", "fase=%s traveling=%s lock=%s" % [str(main.get("_ride_phase")), str(main.get("_traveling")), str(bool(player.travel_lock))])

	# --- (f) fim: controle/HUD/trilha de volta --------------------------------
	await _wait_until(q, func() -> bool: return not bool(main.get("_traveling")), 4.0, 0.05)
	await q._w(0.15)
	log = main.ride_log
	var total_ms := int(log.get("control_ms", 0)) - int(log.get("t0_ms", 0))
	var label_texts: Array = log.get("label_texts", [])
	q._check("(f) fim: controle devolvido (sem viagem, sem trava, sem cinematic, sem modal)", not bool(main.get("_traveling")) and not bool(player.travel_lock) and not bool(player.cinematic) and not bool(main.get("_modal")) and not (Engine.get_main_loop() as SceneTree).paused, "traveling=%s lock=%s cine=%s modal=%s" % [str(main.get("_traveling")), str(bool(player.travel_lock)), str(bool(player.cinematic)), str(main.get("_modal"))])
	q._check("(f) HUD de volta e mouse no modo de captura do jogo", bool(main.hud.visible) and Input.mouse_mode == Game.capture_mode(), "hud=%s mouse=%d" % [str(bool(main.hud.visible)), int(Input.mouse_mode)])
	q._check("(f) estado final: labirinto do andar 2 (floor, elevator_floor, maze_floor)", str(main.current_location) == "labirinto" and int(Game.run.get("floor", -1)) == 2 and int(Game.run.get("elevator_floor", -1)) == 2 and int(Game.run.get("maze_floor", -2)) == 2 and Game.current_floor() == 2, "loc=%s floor=%s elevator_floor=%s maze_floor=%s" % [str(main.current_location), str(Game.run.get("floor", -1)), str(Game.run.get("elevator_floor", -1)), str(Game.run.get("maze_floor", -2))])
	q._check("(f) portas abertas e interatos do elevador/painel de volta", bool(main.world.get("_elevator_open")) and q._area("elevator_pad") != null and q._area("elevator") != null, "open=%s pad=%s" % [str(main.world.get("_elevator_open")), str(q._area("elevator_pad") != null)])
	q._check("(f) a trilha da sala nova volta depois da chegada (Music.state não vazio)", str(Music.state) != "", "music=%s" % str(Music.state))
	if bool(log.get("label_bound", false)):
		q._check("(b) visor da cabine troca de andar na descida até o destino (… 01 → 02)", label_texts.has("01") and label_texts.size() >= 3 and str(label_texts[label_texts.size() - 1]) == "02", str(label_texts))
	q._check("tempo total da viagem (~13 s: portas + 5 s descida + fade + 5 s cabine + chegada)", total_ms >= 11500 and total_ms <= 15500, "total=%.2f s" % (total_ms / 1000.0))
	var shot_after: String = await q._shot("06_depois_controle")
	q._check("captura 'depois do controle' não está preta", _luma(shot_after) > 4.0, "luma=%.2f" % _luma(shot_after))
	var p0: Vector3 = player.global_position
	var moved := 0.0
	for act in ["move_forward", "move_back"]:
		Input.action_press(act)
		await q._w(0.5)
		Input.action_release(act)
		await q._w(0.15)
		moved = maxf(moved, p0.distance_to(player.global_position))
		if moved > 0.15:
			break
	q._check("(f) depois da chegada o jogador anda de novo (controle real, sai da cabine)", moved > 0.15, "andou=%.2f m" % moved)

	# --- (h) 2ª viagem: labirinto 2 → labirinto 1; pedido no meio é ignorado --
	Game.story_bypass = true
	Audio.sfx_reset()
	main._on_floor_selected(1)
	await q._w(0.3)
	q._check("(h) 2ª viagem pelo handler do painel (labirinto 2 → 1)", bool(main.get("_traveling")) and int(main.ride_log.get("to_floor", -1)) == 1 and str(main.ride_log.get("from_floor", "")) == "2", "traveling=%s from=%s to=%s" % [str(main.get("_traveling")), str(main.ride_log.get("from_floor", "?")), str(main.ride_log.get("to_floor", "?"))])
	await q._w(1.6)
	main._on_floor_selected(0)
	await q._w(0.25)
	q._check("(h) pedido de outro andar no meio da viagem é ignorado (não troca o destino)", bool(main.get("_traveling")) and str(main.get("_ride_phase")) == "descida" and int(main.ride_log.get("to_floor", -1)) == 1 and int(main.get("_ride_floor_to")) == 1, "fase=%s to=%s" % [str(main.get("_ride_phase")), str(main.ride_log.get("to_floor", "?"))])
	await _wait_until(q, func() -> bool: return not bool(main.get("_traveling")), 24.0, 0.1)
	await q._w(0.2)
	q._check("(h) 2ª viagem termina no labirinto do andar 1 com controle, HUD e câmera livre", str(main.current_location) == "labirinto" and Game.current_floor() == 1 and int(Game.run.get("maze_floor", -2)) == 1 and not bool(main.get("_traveling")) and bool(main.hud.visible) and not bool(player.cinematic) and not bool(player.travel_lock), "loc=%s floor=%d traveling=%s" % [str(main.current_location), Game.current_floor(), str(main.get("_traveling"))])
	var want_lift_players := 1 if has_music_file else 0
	q._check("(h) player de música de elevador não duplica a cada viagem", _lift_players(main) == want_lift_players, "n=%d esperado=%d" % [_lift_players(main), want_lift_players])
	var shot_lab1: String = await q._shot("07_labirinto_andar1_chegada")
	q._check("captura 'chegada no labirinto 1' não está preta", _luma(shot_lab1) > 4.0, "luma=%.2f" % _luma(shot_lab1))

	# --- (h2) 3ª viagem: labirinto 1 → corredor (andar 0, destino = sala) -----
	Audio.sfx_reset()
	main._on_floor_selected(0)
	await q._w(0.3)
	q._check("(h) 3ª viagem pedida (labirinto 1 → corredor/andar 0)", bool(main.get("_traveling")) and int(main.ride_log.get("to_floor", -1)) == 0, "traveling=%s to=%s" % [str(main.get("_traveling")), str(main.ride_log.get("to_floor", "?"))])
	await _wait_until(q, func() -> bool: return not bool(main.get("_traveling")), 24.0, 0.1)
	await q._w(0.2)
	var ev3 := main.world.find_child("Elevator", true, false) as Node3D
	var c3: Vector3 = main.world.elevator_center_point()
	var d3 := -1.0
	if c3 != Vector3.ZERO:
		d3 = Vector2(player.global_position.x - c3.x, player.global_position.z - c3.z).length()
	q._check("(h) andar 0 leva ao corredor (não ao labirinto) com o jogador na cabine e controle de volta", str(main.current_location) == "corredor" and Game.current_floor() == 0 and int(Game.run.get("maze_floor", 0)) == -2 and int(Game.run.get("elevator_floor", -1)) == 0 and ev3 != null and d3 >= 0.0 and d3 < 0.6 and bool(main.hud.visible) and not bool(player.cinematic) and not bool(player.travel_lock), "loc=%s floor=%d maze=%s d_centro=%.2f" % [str(main.current_location), Game.current_floor(), str(Game.run.get("maze_floor", "?")), d3])

	# --- (g) recusas não deixam _traveling/_modal presos ----------------------
	Game.set_flag("elevator_fallen", true)
	main._on_floor_selected(2)
	await q._w(0.25)
	q._check("(g) com elevator_fallen o painel recusa e não inicia viagem", not bool(main.get("_traveling")) and str(main.current_location) == "corredor" and bool(main.hud.visible) and not bool(player.cinematic) and not bool(main.get("_modal")), "traveling=%s loc=%s" % [str(main.get("_traveling")), str(main.current_location)])
	Game.set_flag("elevator_fallen", false)
	Game.set_flag("archive_open", false)
	Game.set_flag("archive_box_open", false)
	main._on_floor_selected(3)
	await q._w(0.25)
	q._check("(g) SOBRECARGA no andar 3 recusa sem travar a viagem", str(main.current_location) == "corredor" and not bool(main.get("_traveling")) and str(main._floor_gate_reason(3)) != "" and bool(main.hud.visible), "loc=%s gate=%s" % [str(main.current_location), str(main._floor_gate_reason(3))])
	main._on_floor_selected(0)
	await q._w(0.25)
	q._check("(g) selecionar o andar atual não inicia viagem", not bool(main.get("_traveling")) and str(main.current_location) == "corredor", "traveling=%s" % str(main.get("_traveling")))
	main._on_floor_selected(11)
	await q._w(0.2)
	q._check("(g) andar 11 continua recusado (sem carga)", not bool(main.get("_traveling")) and int(Game.run.get("floor", -1)) == 0 and str(main.current_location) == "corredor", "floor=%s" % str(Game.run.get("floor", -1)))
	q._check("(g) portas seguem abertas e o jogador no controle depois das recusas", bool(main.world.get("_elevator_open")) and bool(main.hud.visible) and not bool(player.cinematic) and not bool(player.travel_lock) and not bool(main.get("_traveling")), "open=%s traveling=%s" % [str(main.world.get("_elevator_open")), str(main.get("_traveling"))])
