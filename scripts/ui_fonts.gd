class_name UiFonts
## Fontes do jogo: monoespaçada para o HUD de câmera, serifada para ficção.
## SystemFont evita baixar fontes e funciona no Windows com Consolas/Georgia.

static var _mono: SystemFont
static var _serif: SystemFont


static func mono() -> SystemFont:
	if _mono == null:
		_mono = SystemFont.new()
		_mono.font_names = PackedStringArray(["Cascadia Mono", "Consolas", "Lucida Console", "Courier New", "monospace"])
		_mono.font_weight = 500
	return _mono


static func serif() -> SystemFont:
	if _serif == null:
		_serif = SystemFont.new()
		_serif.font_names = PackedStringArray(["Georgia", "Times New Roman", "serif"])
	return _serif
