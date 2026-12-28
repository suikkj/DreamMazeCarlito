class_name Fita02Som
extends RefCounted
## Sons da Fita 02: assets/fita02/som/<nome>.ogg, com queda para assets/audio/.
## Nome sem arquivo não quebra nada: fica em `faltando` (o diagnóstico cobra).

static var faltando := {}
static var _cache := {}


static func fluxo(nome: String, laco := false) -> AudioStream:
	var k := "%s|%s" % [nome, laco]
	if not _cache.has(k):
		var s: AudioStream = null
		for c: String in ["res://assets/fita02/som/%s.ogg" % nome, "res://assets/fita01/som/%s.ogg" % nome, "res://assets/audio/%s.ogg" % nome]:
			if ResourceLoader.exists(c):
				s = load(c)
				break
		if s == null:
			faltando[nome] = true
		elif laco and s is AudioStreamOggVorbis:
			s = s.duplicate()
			(s as AudioStreamOggVorbis).loop = true
		_cache[k] = s
	return _cache[k]


static func tocar(nome: String, db := -8.0, tom := 1.0, barramento := &"SFX") -> AudioStreamPlayer:
	var s := fluxo(nome)
	if s == null:
		return null
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	p.pitch_scale = tom
	p.bus = barramento
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	(Engine.get_main_loop() as SceneTree).root.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	return p
