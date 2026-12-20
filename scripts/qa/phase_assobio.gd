extends RefCounted
## Fase de QA `assobio` (a20_assobio) — o Drifter assovia de verdade no labirinto.
##   bash C:/dm-work/agents/tools/qa_slot.sh <tag> assobio
## Mede de verdade, com AudioEffectCapture:
##   · o assobio é um AudioStreamPlayer3D no nó do Drifter, bus Creature, altura da cabeça;
##   · o volume cai com a distância (2,6 m → 26 m) e some além de max_distance;
##   · com parede no meio (Audio.set_occlusion(true) → passa-baixa de 850 Hz no bus
##     Creature) o nível cai e o brilho acima de ~1,5 kHz desaba;
##   · tocando no labirinto: frases em intervalos irregulares, cala em CHASE,
##     volta em PATROL e continua mais baixo com o jogador escondido.

const WHISTLE_FILES := ["drifter_whistle_a", "drifter_whistle_b", "drifter_whistle_c"]
const DISTS := [2.6, 6.0, 13.0, 26.0, 36.0]


## FFT radix-2 no lugar (1024 pontos, Hann): RMS (dBFS), energia acima de
## 1,5 kHz (dB, mesma normalização nos dois casos) e centroide espectral (Hz).
## O "brilho" antigo (diferença entre amostras / total) não servia aqui: o
## assobio é quase senoide em ~0,9-1,2 kHz, então o passa-baixa de 850 Hz baixa
## o nível inteiro e o brilho relativo quase não muda — quem muda é o centroide.
static func _fft(re: PackedFloat32Array, im: PackedFloat32Array) -> void:
	var n := re.size()
	var j := 0
	for i in range(1, n):
		var bit := n >> 1
		while (j & bit) != 0:
			j ^= bit
			bit >>= 1
		j ^= bit
		if i < j:
			var tr := re[i]
			re[i] = re[j]
			re[j] = tr
			var ti := im[i]
			im[i] = im[j]
			im[j] = ti
	var length := 2
	while length <= n:
		var ang := -TAU / float(length)
		var wr := cos(ang)
		var wi := sin(ang)
		var half := length >> 1
		var base := 0
		while base < n:
			var cr := 1.0
			var ci := 0.0
			for k in half:
				var ur := re[base + k]
				var ui := im[base + k]
				var vr := re[base + k + half] * cr - im[base + k + half] * ci
				var vi := re[base + k + half] * ci + im[base + k + half] * cr
				re[base + k] = ur + vr
				im[base + k] = ui + vi
				re[base + k + half] = ur - vr
				im[base + k + half] = ui - vi
				var ncr := cr * wr - ci * wi
				ci = cr * wi + ci * wr
				cr = ncr
			base += length
		length <<= 1


static func _measure(buf: PackedVector2Array, n: int) -> Dictionary:
	if n < 1024:
		return {"rms": -120.0, "hi": -180.0, "cent": 0.0, "n": n}
	var acc := 0.0
	for i in n:
		var v: float = buf[i].x
		acc += v * v
	var rms_db: float = 10.0 * log(acc / float(n) + 1e-12) / log(10.0)
	var nf := 1024
	var sr := AudioServer.get_mix_rate()
	var step := maxi(nf, int(n / 8.0))
	var lo := 0.0
	var tot := 0.0
	var cen := 0.0
	var wins := 0
	var start := 0
	while start + nf <= n and wins < 8:
		var re := PackedFloat32Array()
		var im := PackedFloat32Array()
		re.resize(nf)
		im.resize(nf)
		for i in nf:
			var w := 0.5 - 0.5 * cos(TAU * float(i) / float(nf - 1))
			re[i] = buf[start + i].x * w
			im[i] = 0.0
		_fft(re, im)
		for k in range(1, nf >> 1):
			var p: float = re[k] * re[k] + im[k] * im[k]
			var f := float(k) * sr / float(nf)
			tot += p
			cen += f * p
			if f >= 1500.0:
				lo += p
		wins += 1
		start += step
	if wins == 0 or tot <= 0.0:
		return {"rms": rms_db, "hi": -180.0, "cent": 0.0, "n": n}
	return {"rms": rms_db, "hi": 10.0 * log(lo / float(wins) + 1e-18) / log(10.0), "cent": cen / tot, "n": n}


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261240)
	q.main._load_location("corredor", "", false)
	await q._w(1.0)
	q._connect_player()

	# ------------------------------------------------------------ A. os OGG
	for f in WHISTLE_FILES:
		var path := "res://assets/audio/%s.ogg" % f
		var ok := ResourceLoader.exists(path)
		var st: AudioStream = load(path) if ok else null
		var dur: float = -1.0
		if st is AudioStreamOggVorbis:
			dur = (st as AudioStreamOggVorbis).get_length()
		q._check("assobio %s.ogg existe, é OGG Vorbis e tem 3-4 s" % f, st is AudioStreamOggVorbis and dur > 3.0 and dur <= 4.0, "dur=%.2f" % dur)

	# ------------------------------------------- B. distância e oclusão (medidos)
	# bus de teste (mudo, com captura) para não somar a música/ambiência do jogo
	var bidx := AudioServer.get_bus_index("QAAssobio")
	if bidx < 0:
		AudioServer.add_bus()
		bidx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bidx, "QAAssobio")
		AudioServer.set_bus_send(bidx, "Master")
	AudioServer.set_bus_mute(bidx, true)
	var cap := AudioEffectCapture.new()
	cap.buffer_length = 2.0
	AudioServer.add_bus_effect(bidx, cap, 0)
	# o passa-baixa de oclusão do jogo vive no bus Creature: mede com o mesmo
	Audio.set_occlusion(false)
	var cidx := AudioServer.get_bus_index(&"Creature")
	var cap2 := AudioEffectCapture.new()
	cap2.buffer_length = 2.0
	AudioServer.add_bus_effect(cidx, cap2)   # por último: pega reverb + passa-baixa
	var cam: Camera3D = q.main.player.camera
	var test := AudioStreamPlayer3D.new()
	test.name = "QAAssobioTeste"
	test.stream = load("res://assets/audio/drifter_whistle_a.ogg")
	test.bus = &"QAAssobio"
	test.unit_size = 2.6
	test.max_distance = 28.0
	test.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	test.volume_db = 0.0
	q.main.world.add_child(test)
	await q._w(0.2)
	var rows: Array = []
	for d in DISTS:
		test.global_position = cam.global_position + Vector3(0.0, 0.0, -float(d))
		test.stop()
		test.stream = load("res://assets/audio/drifter_whistle_a.ogg")
		test.play()
		await q._w(1.0)
		var buf := cap.get_buffer(cap.get_frames_available())
		cap.clear_buffer()
		var m := _measure(buf, buf.size())
		rows.append({"d": float(d), "rms": float(m["rms"]), "real": test.global_position.distance_to(cam.global_position)})
		print("[A20] distância %.1f m (real %.2f m): rms %.1f dB" % [float(d), float(rows[-1]["real"]), float(rows[-1]["rms"])])
	test.stop()
	var r_close: float = float(rows[0]["rms"])
	var ok_fall := true
	for i in range(1, 4):
		if float(rows[i]["rms"]) >= float(rows[i - 1]["rms"]) - 1.0:
			ok_fall = false
	q._check("volume do assobio cai a cada passo de distância (2,6 → 6 → 13 → 26 m)", ok_fall, "rms=%.1f, %.1f, %.1f, %.1f" % [float(rows[0]["rms"]), float(rows[1]["rms"]), float(rows[2]["rms"]), float(rows[3]["rms"])])
	q._check("a 13 m o assobio já está bem mais baixo que a 2,6 m (>= 8 dB)", r_close - float(rows[2]["rms"]) >= 8.0, "delta=%.1f dB" % (r_close - float(rows[2]["rms"])))
	q._check("além de max_distance (36 m > 28 m) o assobio some (-80 dB de piso)", float(rows[4]["rms"]) < -70.0, "rms36=%.1f" % float(rows[4]["rms"]))

	# oclusão: mesmo tom a 3 m no bus Creature, com e sem o passa-baixa do jogo
	test.queue_free()
	await q._w(0.2)
	var test2 := AudioStreamPlayer3D.new()
	test2.name = "QAAssobioOclusao"
	test2.bus = &"Creature"
	test2.unit_size = 2.6
	test2.max_distance = 28.0
	test2.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	test2.volume_db = 0.0
	test2.stream = load("res://assets/audio/drifter_whistle_a.ogg")
	q.main.world.add_child(test2)
	test2.global_position = cam.global_position + Vector3(0.0, 0.0, -3.0)
	Audio.set_occlusion(false)
	await q._w(0.2)
	cap2.clear_buffer()   # sem isso o buffer de 2 s estoura e volta zerado
	test2.play()
	await q._w(0.8)
	var b_open := cap2.get_buffer(cap2.get_frames_available())
	cap2.clear_buffer()
	var m_open := _measure(b_open, b_open.size())
	test2.stop()
	await q._w(0.15)
	Audio.set_occlusion(true)
	await q._w(0.2)
	cap2.clear_buffer()
	test2.play()
	await q._w(0.8)
	var b_wall := cap2.get_buffer(cap2.get_frames_available())
	cap2.clear_buffer()
	var m_wall := _measure(b_wall, b_wall.size())
	print("[A20] oclusão: sem parede n=%d rms %.1f dB · >1,5 kHz %.1f dB · centroide %.0f Hz | com parede n=%d rms %.1f dB · >1,5 kHz %.1f dB · centroide %.0f Hz" % [
		int(m_open["n"]), float(m_open["rms"]), float(m_open["hi"]), float(m_open["cent"]),
		int(m_wall["n"]), float(m_wall["rms"]), float(m_wall["hi"]), float(m_wall["cent"])])
	q._check("parede no meio (Audio.set_occlusion): o nível do assobio cai (>= 3 dB)", float(m_open["rms"]) - float(m_wall["rms"]) >= 3.0,
		"nível %.1f→%.1f dB" % [float(m_open["rms"]), float(m_wall["rms"])])
	q._check("com parede a energia acima de 1,5 kHz cai (>= 3 dB)", float(m_open["hi"]) - float(m_wall["hi"]) >= 3.0,
		">1,5 kHz %.1f→%.1f dB" % [float(m_open["hi"]), float(m_wall["hi"])])
	# abafado = passa-baixa: o agudo (>1,5 kHz) tem de cair mais que o nível total
	var rel_drop: float = (float(m_open["hi"]) - float(m_open["rms"])) - (float(m_wall["hi"]) - float(m_wall["rms"]))
	q._check("com parede o som fica abafado: o agudo cai >= 3 dB mais que o nível total", rel_drop >= 3.0,
		"agudo relativo -%.1f dB (total -%.1f dB, >1,5 kHz -%.1f dB)" % [rel_drop, float(m_open["rms"]) - float(m_wall["rms"]), float(m_open["hi"]) - float(m_wall["hi"])])
	Audio.set_occlusion(false)
	test2.queue_free()
	AudioServer.remove_bus_effect(cidx, AudioServer.get_bus_effect_count(cidx) - 1)
	AudioServer.remove_bus_effect(bidx, 0)
	AudioServer.remove_bus(bidx)
	await q._w(0.2)

	# ------------------------------------------- C. o Drifter assoviando no labirinto
	q.main.debug_noai = false
	Game.run["maze_floor"] = 1
	q.main._load_location("labirinto", "escritorio", false)
	await q._w(2.0)
	q._connect_player()
	var ele = q.main.ele
	if not q._check("Drifter nasce no labirinto (ElePresence ativo)", ele != null and is_instance_valid(ele)):
		return
	var wp: AudioStreamPlayer3D = ele.get_node_or_null("DrifterWhistle") as AudioStreamPlayer3D
	if not q._check("o Drifter tem o nó DrifterWhistle (AudioStreamPlayer3D)", wp != null):
		return
	q._check("assobio no bus Creature (o mesmo do passa-baixa de oclusão)", wp.bus == &"Creature", str(wp.bus))
	q._check("assobio posicional: atenuação inversa da distância, unit_size 2,6, alcance 25-30 m",
		wp.attenuation_model == AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE and wp.max_distance >= 25.0 and wp.max_distance <= 30.0 and wp.unit_size >= 2.0 and wp.unit_size <= 4.0,
		"modelo=%d unit=%.2f max=%.1f" % [int(wp.attenuation_model), wp.unit_size, wp.max_distance])
	q._check("assobio sai da cabeça dele (y entre 1,6 e 1,95 m)", wp.position.y >= 1.6 and wp.position.y <= 1.95, "y=%.2f" % wp.position.y)
	q._check("as 3 frases de assobio estão carregadas no Drifter", ele._whistle_streams.size() == 3, "n=%d" % ele._whistle_streams.size())
	q._check("ao nascer longe ele ainda não está assoviando", not wp.playing)

	# deixa ele patrulhando e assoviando em intervalo curto (determinístico)
	ele.configure({"whistle_gap_min": 1.0, "whistle_gap_max": 1.4, "vision_range": 0.0, "hearing_range": 0.0,
		"patrol_wait": 0.15, "hunt": false, "hunt_delay": 0.0, "arrival_grace": 30.0})
	ele.set_dormant()
	ele._hunt_wait = 0.0   # o labirinto nasce caçando (hunt_delay 6 s); senão vira CHASE no meio do laço
	ele.activate("patrol")
	ele._whistle_clock = 0.3
	await q._w(0.6)
	q._check("em PATROL, com o relógio vencido, ele começa a assoviar", wp.playing and ele.whistle_plays == 1, "plays=%d playing=%s" % [ele.whistle_plays, str(wp.playing)])
	var starts: Array = []
	var last_plays: int = ele.whistle_plays
	var seen_streams := {}
	var seen_states := {}
	var saw_playing := false
	var diag_next := 0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 17000 and starts.size() < 3:
		await q._w(0.1)
		if ele.whistle_plays != last_plays:
			last_plays = ele.whistle_plays
			starts.append(float(Time.get_ticks_msec()) / 1000.0)
		if wp.playing:
			saw_playing = true
			if wp.stream != null:
				seen_streams[str(wp.stream.resource_path).get_file()] = true
			seen_states[ele.state] = true
		var since := Time.get_ticks_msec() - t0
		if since >= diag_next:
			diag_next += 1500
			print("[A20] diag t=%.1f playing=%s pos=%.2f clock=%.2f estado=%d vis=%s plays=%d dist=%.1f" % [
				float(since) / 1000.0, str(wp.playing), wp.get_playback_position(), ele._whistle_clock, ele.state,
				str(ele.visible), ele.whistle_plays, ele._flat_distance(q.main.player.global_position)])
	q._check("com o Drifter patrulhando o assobio toca (visto playing)", saw_playing)
	q._check("toca mais 2 vezes em até 17 s (frases de ~4 s + pausa 1,0-1,4 s)", starts.size() >= 2, "n=%d times=%s" % [starts.size(), str(starts)])
	var allowed := [ElePresence.State.PATROL, ElePresence.State.INVESTIGATE, ElePresence.State.STALK, ElePresence.State.SEARCH]
	var states_ok := true
	for st_key in seen_states.keys():
		if not allowed.has(st_key):
			states_ok = false
	q._check("o assobio só toca em PATROL/INVESTIGATE/STALK/SEARCH", states_ok and not seen_states.is_empty(), str(seen_states.keys()))
	q._check("as frases usadas são os OGG do assobio", seen_streams.has("drifter_whistle_a.ogg") or seen_streams.has("drifter_whistle_b.ogg") or seen_streams.has("drifter_whistle_c.ogg"), str(seen_streams.keys()))
	q._check("o volume do assobio em jogo é o configurado (-5 dB)", wp.volume_db > -6.0 and wp.volume_db <= -4.0, "vol=%.1f" % wp.volume_db)

	# CHASE: cala
	if not wp.playing:
		ele._whistle_clock = 0.1
		await q._w(0.4)
	ele.activate("chase")
	await q._w(0.06)
	q._check("ao partir para cima (CHASE) o Drifter está caçando", ele.state == ElePresence.State.CHASE, "estado=%d" % ele.state)
	q._check("ao caçar o assobio para na hora", not wp.playing, "playing=%s" % str(wp.playing))
	var p_chase: int = ele.whistle_plays
	await q._w(2.0)
	q._check("caçando ele não assovia (2 s sem frase nova)", ele.whistle_plays == p_chase and not wp.playing, "plays %d→%d" % [p_chase, ele.whistle_plays])

	# volta a patrulhar: assovia de novo
	ele.set_dormant()
	ele.activate("patrol")
	ele._whistle_clock = 0.2
	await q._w(0.7)
	q._check("de volta a PATROL ele volta a assoviar", ele.whistle_plays > p_chase and wp.playing, "plays=%d playing=%s" % [ele.whistle_plays, str(wp.playing)])
	var p_resume: int = ele.whistle_plays

	# escondido: continua, mais baixo
	q.main.player.hidden = true
	await q._w(0.4)
	q._check("jogador escondido: o assobio continua tocando", wp.playing, "playing=%s plays=%d" % [str(wp.playing), ele.whistle_plays])
	q._check("jogador escondido: mais baixo (-11 dB)", wp.volume_db <= -10.0, "vol=%.1f" % wp.volume_db)
	q.main.player.hidden = false
	await q._w(0.4)
	q._check("jogador sai do esconderijo: volta ao volume normal (-5 dB)", wp.volume_db > -6.0, "vol=%.1f" % wp.volume_db)

	# fumaça: desligar o assobio pelo config
	ele.configure({"whistle_enabled": false})
	await q._w(0.3)
	q._check("whistle_enabled=false cala o assobio", not wp.playing, "playing=%s" % str(wp.playing))
	ele.configure({"whistle_enabled": true})
	ele._whistle_clock = 0.1
	await q._w(0.5)
	q._check("whistle_enabled=true devolve o assobio", ele.whistle_plays > p_resume and wp.playing, "plays=%d playing=%s" % [ele.whistle_plays, str(wp.playing)])
