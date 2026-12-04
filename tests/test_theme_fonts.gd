extends SceneTree

func _init() -> void:
	var t: Theme = ArchiveTheme.theme()
	for type_name: String in ["TitleLabel", "MenuAction", "HudLabel", "TerminalLabel", "SubtitleLabel"]:
		var f := t.get_font("font", type_name)
		print("[FONT] ", type_name, "=", f.resource_path if f != null else "NULL")
	quit()
