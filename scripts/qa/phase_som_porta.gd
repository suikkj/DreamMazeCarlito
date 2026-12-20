extends RefCounted
## Fase de QA "som_porta" (pedido a09_som_porta_trancada): som de porta trancada mais grave e com
## 3 variações sorteadas (door_locked / door_locked_b / door_locked_c, sintetizadas no SoundCraft).
## Rode com:  bash C:/dm-work/agents/tools/qa_slot.sh a09 som_porta

const VARIANTS := ["door_locked", "door_locked_b", "door_locked_c"]


static func _distinct(seq: Array) -> int:
	var seen := {}
	for s in seq:
		if s != "":
			seen[s] = true
	return seen.size()


static func _total(counts: Dictionary) -> int:
	var n := 0
	for k in counts:
		n += int(counts[k])
	return n


## caminho do stream de porta trancada que está tocando agora no bus SFX ("" = nenhum).
static func _door_stream_playing() -> String:
	for c in Audio.get_children():
		if c is AudioStreamPlayer and (c as AudioStreamPlayer).playing:
			var pl := c as AudioStreamPlayer
			if pl.stream != null and pl.bus == &"SFX" and str(pl.stream.resource_path).find("door_locked") >= 0:
				return str(pl.stream.resource_path)
	return ""


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true

	# 1) os três arquivos existem, carregam e são SFX curto (0,5–0,9 s)
	for v in VARIANTS:
		var path := "res://assets/audio/%s.ogg" % v
		var exists := ResourceLoader.exists(path)
		var st: AudioStream = load(path) if exists else null
		var is_ogg := st is AudioStreamOggVorbis
		q._check("variação '%s.ogg' existe e carrega como OGG Vorbis" % v, is_ogg, path)
		var dur: float = (st as AudioStreamOggVorbis).get_length() if is_ogg else -1.0
		q._check("'%s' dura entre 0,5 e 0,9 s (%.3f s)" % [v, dur], dur >= 0.5 and dur <= 0.9, "dur=%.3f" % dur)
		q._check("'%s' não é o som antigo (0,97 s)" % v, dur > 0.0 and dur < 0.9, "dur=%.3f" % dur)

	# 2) o Audio conhece as três variações
	var avail: Array = Audio.door_locked_variants()
	q._check("Audio.door_locked_variants() devolve as 3 variações", avail.size() == 3, str(avail))
	for v in VARIANTS:
		q._check("Audio.door_locked_variants() contém '%s'" % v, avail.has(v), str(avail))

	# 3) sorteio: 12 pedidos seguidos — nunca a mesma duas vezes seguidas, e mais de uma variação
	Audio.sfx_reset()
	var seq: Array = []
	for i in 12:
		Audio.play_sfx("door_locked", -10.0)
		seq.append(str(Audio.sfx_last))
		await q._frames(1)
	var repeated := false
	for i in range(1, seq.size()):
		if seq[i] == seq[i - 1] and seq[i] != "":
			repeated = true
	q._check("12 pedidos de door_locked nunca repetem a mesma variação em seguida", not repeated, str(seq))
	q._check("12 pedidos de door_locked usam pelo menos 2 variações diferentes", _distinct(seq) >= 2, str(seq))
	q._check("só tocaram variações de porta trancada", seq.size() == 12 and _distinct(seq) <= 3, str(seq))
	q._check("sfx_counts registrou os 12 toques", _total(Audio.sfx_counts) == 12, str(Audio.sfx_counts))

	# 4) o player criado por play_sfx está no bus SFX e toca o stream da variação
	Audio.sfx_reset()
	Audio.play_sfx("door_locked", -10.0)
	await q._frames(1)
	var players: Array = []
	for c in Audio.get_children():
		if c is AudioStreamPlayer and (c as AudioStreamPlayer).playing:
			players.append(c)
	var ok_player := false
	var detail := "players=%d" % players.size()
	if not players.is_empty():
		var pl: AudioStreamPlayer = players[players.size() - 1]
		var nm := str(Audio.sfx_last)
		var want_db := -10.0 + float(Audio.DOOR_LOCKED_GAIN_DB)
		ok_player = pl.bus == &"SFX" and pl.stream != null and absf(pl.volume_db - want_db) < 0.01 and pl.pitch_scale > 0.95 and pl.pitch_scale < 1.05
		detail = "bus=%s vol=%.1f (esperado %.1f) pitch=%.3f last=%s stream=%s" % [str(pl.bus), pl.volume_db, want_db, pl.pitch_scale, nm, str(pl.stream.resource_path)]
	q._check("play_sfx('door_locked') toca no bus SFX com volume e tom da variação", ok_player and detail.find("/%s.ogg" % str(Audio.sfx_last)) >= 0, detail)

	# 5) no jogo: a porta trancada do corredor (manutenção) dispara o som novo pelo caminho real
	Game.new_run(20261216)
	q.main._load_location("corredor", "", false)
	await q._w(1.2)
	q._connect_player()
	Audio.sfx_reset()
	var res: String = await q._use_id("maintenance_door", "MANUTENÇÃO")
	var total := _total(Audio.sfx_counts)
	var fired: String = str(Audio.sfx_last)
	var stream_now := _door_stream_playing()
	q._check("porta da manutenção (trancada) responde à interação com E", res == "used", res)
	q._check("interagir com a porta trancada toca door_locked exatamente 1 vez", total == 1, "total=%d counts=%s" % [total, str(Audio.sfx_counts)])
	q._check("o som tocado é uma das variações novas (%s)" % fired, VARIANTS.has(fired), fired)
	q._check("o stream da variação '%s' está tocando no bus SFX após o uso da porta" % fired, stream_now.ends_with("/%s.ogg" % fired), stream_now)
