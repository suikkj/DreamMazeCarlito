class_name UiFonts
## Compatibilidade: as telas antigas continuam chamando mono/serif.
## A fonte real vem do Theme único; não há mais SystemFont.

static var _mono: Font
static var _serif: Font
static var _serif_italic: Font
static var _display: Font


static func mono() -> Font:
	if _mono == null:
		_mono = ArchiveTheme.theme().get_font("font", &"HudLabel")
	return _mono


static func serif() -> Font:
	if _serif == null:
		_serif = ArchiveTheme.theme().get_font("font", &"DocLabel")
	return _serif


static func serif_italic() -> Font:
	if _serif_italic == null:
		var path := "res://assets/fonts/CormorantGaramond-Italic.ttf"
		if ResourceLoader.exists(path):
			_serif_italic = load(path)
		else:
			_serif_italic = serif()
	return _serif_italic


static func display() -> Font:
	if _display == null:
		_display = ArchiveTheme.theme().get_font("font", &"TitleLabel")
	return _display
