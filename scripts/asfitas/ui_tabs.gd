class_name UiTabs
extends HBoxContainer
## Abas do kit v6 (Acervo: itens / escritos / memórias): botões UiButton "tab" (Cinzel 26),
## aba ativa em tinta cheia + fio sangue embaixo; inativas em 72 % e acendem no hover.

signal tab_pressed(index: int)

var buttons: Array[UiButton] = []


func _init() -> void:
	add_theme_constant_override("separation", 6)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func add_tab(label_text: String, focusable := false) -> UiButton:
	var b := UiButton.new()
	b.configure("tab", 26)
	b.text = label_text
	b.set_meta("label", label_text.to_lower())
	b.focus_mode = Control.FOCUS_ALL if focusable else Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.pressed.connect(func() -> void: tab_pressed.emit(buttons.find(b)))
	add_child(b)
	buttons.append(b)
	return b


func set_active(index: int) -> void:
	for i in buttons.size():
		buttons[i].set_active(i == index)


func active_index() -> int:
	for i in buttons.size():
		if buttons[i].is_active():
			return i
	return -1
