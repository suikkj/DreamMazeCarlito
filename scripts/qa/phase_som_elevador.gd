extends RefCounted
## Fase de QA "som_elevador" (pedido b04_sons_elevador): os 5 sons da viagem de elevador —
## descida (motor grave + rangidos + ar), muzak de elevador em loop, ding-dong de chegada e
## portas deslizantes fechando/abrindo — sintetizados no SoundCraft
## (receitas em tools/sfx_specs/elevator_*.json; OGG Vorbis mono 48 kHz q5).
## Rode com:  bash C:/dm-work/agents/tools/qa_slot.sh b04 som_elevador

const DUR := {
	"elevator_descend": [5.0, 7.0],
	"elevator_music": [9.0, 14.0],
	"elevator_arrive": [0.8, 2.0],
	"elevator_door_close": [0.7, 1.6],
	"elevator_door_open": [0.7, 1.6],
}
const ORDER := ["elevator_descend", "elevator_music", "elevator_arrive", "elevator_door_close", "elevator_door_open"]


## canais e taxa de amostragem lidos do cabeçalho de identificação do Ogg Vorbis (0x01 "vorbis").
static func _ogg_info(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"ok": false}
	var head := f.get_buffer(160)
	f.close()
	for i in range(0, head.size() - 16):
		if head[i] == 1 and head[i + 1] == 118 and head[i + 2] == 111 and head[i + 3] == 114 and head[i + 4] == 98 and head[i + 5] == 105 and head[i + 6] == 115:
			var ch := int(head[i + 11])
			var rate := int(head[i + 12]) | (int(head[i + 13]) << 8) | (int(head[i + 14]) << 16) | (int(head[i + 15]) << 24)
			return {"ok": true, "channels": ch, "rate": rate}
	return {"ok": false}


static func _playing_stream(file: String) -> AudioStreamPlayer:
	for c in Audio.get_children():
		if c is AudioStreamPlayer and (c as AudioStreamPlayer).playing:
			var pl := c as AudioStreamPlayer
			if pl.stream != null and str(pl.stream.resource_path).ends_with("/%s.ogg" % file):
				return pl
	return null


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true

	# 1) os cinco OGGs existem, carregam como OGG Vorbis mono 48 kHz e duram o esperado
	for name in ORDER:
		var path := "res://assets/audio/%s.ogg" % name
		var exists := ResourceLoader.exists(path)
		var st: AudioStream = load(path) if exists else null
		var is_ogg := st is AudioStreamOggVorbis
		q._check("'%s.ogg' existe e carrega como OGG Vorbis" % name, is_ogg, path)
		if not is_ogg:
			continue
		var dur := float((st as AudioStreamOggVorbis).get_length())
		var lo: float = float(DUR[name][0])
		var hi: float = float(DUR[name][1])
		q._check("'%s' dura entre %.1f e %.1f s (%.3f s)" % [name, lo, hi, dur], dur >= lo and dur <= hi, "dur=%.3f" % dur)
		var info := _ogg_info(path)
		q._check("'%s' é mono 48 kHz" % name, bool(info.get("ok", false)) and int(info.get("channels", 0)) == 1 and int(info.get("rate", 0)) == 48000, str(info))

	# 2) os cinco tocam por Audio.play_sfx sem aviso (arquivo resolvido, bus SFX, volume pedido)
	Game.new_run(20261216)
	q.main._load_location("corredor", "", false)
	await q._w(1.0)
	q._connect_player()
	for name in ORDER:
		Audio.sfx_reset()
		Audio.play_sfx(name, -12.0)
		await q._frames(2)
		var p := _playing_stream(name)
		var ok: bool = str(Audio.sfx_last) == name and int(Audio.sfx_counts.get(name, 0)) == 1 and p != null and p.bus == &"SFX" and absf(p.volume_db + 12.0) < 0.01
		q._check("Audio.play_sfx('%s') toca no bus SFX, volume −12 dB, sem aviso" % name, ok, "last=%s counts=%s" % [str(Audio.sfx_last), str(Audio.sfx_counts)])
		if p != null:
			p.stop()
			p.queue_free()

	# 3) a música de elevador toca em loop (play_elevator_music liga loop na carga; volta ao início)
	var mpl: AudioStreamPlayer = Audio.play_elevator_music(-16.0)
	await q._frames(3)
	q._check("Audio.play_elevator_music() devolve player tocando no bus SFX", mpl != null and mpl.playing and mpl.bus == &"SFX" and Audio.elevator_music_playing(), "pl=%s" % str(mpl))
	var mst: AudioStreamOggVorbis = (mpl.stream as AudioStreamOggVorbis) if mpl != null else null
	q._check("a música é elevator_music.ogg com loop=true", mst != null and str(mst.resource_path).ends_with("/elevator_music.ogg") and mst.loop, str(mst.resource_path) if mst != null else "sem stream")
	if mpl != null and mst != null:
		mpl.seek(maxf(0.0, float(mst.get_length()) - 0.30))
		await q._w(0.8)
		var pos := float(mpl.get_playback_position())
		q._check("depois de passar do fim a música continua e volta ao início (posição %.2f s)" % pos, mpl.playing and pos >= 0.0 and pos < 2.5, "pos=%.2f playing=%s" % [pos, str(mpl.playing)])
	Audio.stop_elevator_music(0.08)
	await q._w(0.40)
	q._check("Audio.stop_elevator_music() para a música", not Audio.elevator_music_playing(), "playing=%s" % str(Audio.elevator_music_playing()))

	# 4) caminho real: chamar o elevador no corredor toca o ding-dong novo (elevator_arrive) e conclui
	Game.new_run(20261216)
	Game.add_item("mapa")
	q.main._load_location("corredor", "", false)
	await q._w(1.0)
	q._connect_player()
	Audio.sfx_reset()
	q.main.elevator_use()
	await q._w(0.30)
	var fired := str(Audio.sfx_last)
	var arr_pl := _playing_stream("elevator_arrive")
	q._check("elevator_use() no corredor toca elevator_arrive uma vez", fired == "elevator_arrive" and int(Audio.sfx_counts.get("elevator_arrive", 0)) == 1 and arr_pl != null, "last=%s counts=%s" % [fired, str(Audio.sfx_counts)])
	await q._w(1.75)
	q._check("elevator_use() conclui a chegada do elevador (elevator_floor = 0)", int(Game.run.get("elevator_floor", -99)) == 0, str(Game.run.get("elevator_floor", "?")))
