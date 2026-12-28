extends VBoxContainer
## Terminal do KALI-OS. Só comandos de sistema e de arquivos; nada de texto
## narrativo novo (os textos novos estão listados em docs/TEXTOS-NOVOS-REVISAO).

const OsTheme := preload("res://scripts/asfitas/os/os_theme.gd")

const PROMPT := "eris@kali:~$ "
const C_DIM := Color(0.56, 0.60, 0.68)
const C_TXT := Color(0.74, 0.78, 0.86)
const C_OK := Color(0.50, 0.70, 0.55)
const C_ERR := Color(0.88, 0.39, 0.35)

var shell: Node
var output: RichTextLabel
var input: LineEdit
var last_output := ""
var _history: Array = []
var _hpos := 0


func setup(sh: Node) -> void:
	shell = sh
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 0)
	output = RichTextLabel.new()
	output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	output.bbcode_enabled = false
	output.scroll_following = true
	output.selection_enabled = true
	output.context_menu_enabled = false
	output.add_theme_font_override("normal_font", OsTheme.mono())
	output.add_theme_font_size_override("normal_font_size", 15)
	output.add_theme_color_override("default_color", C_TXT)
	var ob := OsTheme.box(Color(0.020, 0.027, 0.040))
	ob.content_margin_left = 16.0
	ob.content_margin_right = 16.0
	ob.content_margin_top = 12.0
	ob.content_margin_bottom = 6.0
	output.add_theme_stylebox_override("normal", ob)
	add_child(output)
	var row := PanelContainer.new()
	var rb := OsTheme.box(Color(0.020, 0.027, 0.040))
	rb.content_margin_left = 16.0
	rb.content_margin_right = 16.0
	rb.content_margin_bottom = 10.0
	row.add_theme_stylebox_override("panel", rb)
	add_child(row)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 0)
	row.add_child(hb)
	var pl := OsTheme.label(PROMPT, 15, C_OK)
	hb.add_child(pl)
	input = LineEdit.new()
	input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	input.flat = true
	input.caret_blink = true
	input.keep_editing_on_text_submit = true                 # depois do primeiro comando o terminal não aceitava mais nada
	OsTheme.style_input(input, 15)
	var clear_sb := OsTheme.box(OsTheme.CLEAR)
	for n in ["normal", "focus", "read_only"]:
		input.add_theme_stylebox_override(n, clear_sb)
	input.text_submitted.connect(_on_submit)
	input.gui_input.connect(_on_input_event)
	hb.add_child(input)
	_say("KALI-OS  ·  digite ajuda", C_DIM)
	input.call_deferred("grab_focus")


func _say(text: String, color: Color = C_TXT) -> void:
	output.push_color(color)
	output.add_text(text + "\n")
	output.pop()
	last_output = text


func _on_submit(text: String) -> void:
	input.text = ""
	run_command(text)
	input.call_deferred("grab_focus")


func _on_input_event(ev: InputEvent) -> void:
	var ek := ev as InputEventKey
	if ek == null or not ek.pressed:
		return
	if ek.keycode == KEY_UP and not _history.is_empty():
		_hpos = clampi(_hpos - 1, 0, _history.size() - 1)
		input.text = str(_history[_hpos])
		input.caret_column = input.text.length()
		input.accept_event()
	elif ek.keycode == KEY_DOWN and not _history.is_empty():
		_hpos = clampi(_hpos + 1, 0, _history.size())
		input.text = str(_history[_hpos]) if _hpos < _history.size() else ""
		input.caret_column = input.text.length()
		input.accept_event()


func run_command(raw: String) -> void:
	var line := raw.strip_edges()
	output.push_color(C_OK)
	output.add_text(PROMPT)
	output.pop()
	output.push_color(C_TXT)
	output.add_text(line + "\n")
	output.pop()
	if line == "":
		return
	_history.append(line)
	_hpos = _history.size()
	var parts := line.split(" ", false)
	var cmd := str(parts[0]).to_lower()
	var args: Array = []
	for i in range(1, parts.size()):
		args.append(str(parts[i]))
	match cmd:
		"ajuda", "help":
			_say("comandos: ls · cat <arquivo> · abrir <arquivo> · fitas · whoami · pwd · uname · clear · exit", C_TXT)
		"ls":
			_say("FITA_01.vhs  FITA_02.vhs  FITA_03.rec  leia-me.txt" + ("  etiqueta_02.txt" if bool(shell.call("tape01_done")) else ""), C_TXT)
		"pwd":
			_say("/home/eris", C_TXT)
		"whoami":
			_say("eris", C_TXT)
		"uname":
			_say("KALI-OS", C_TXT)
		"fitas":
			for i in 3:
				var inf: Dictionary = shell.call("tape_info", i)
				_say("%s  —  %s" % [str(inf["name"]), str(inf["state_text"])], C_TXT)
		"cat":
			if args.is_empty():
				_say("cat: informe o arquivo", C_ERR)
			else:
				var a := str(args[0]).to_lower()
				if a == "leia-me.txt" or a == "leia-me":
					_say(str(shell.call("leia_me_text")), C_TXT)
				elif a.begins_with("etiqueta") and bool(shell.call("tape01_done")):
					_say(str(shell.call("etiqueta_text")), C_TXT)
				elif a.begins_with("fita"):
					_say("cat: %s: arquivo binário" % str(args[0]), C_ERR)
				else:
					_say("cat: %s: arquivo não encontrado" % str(args[0]), C_ERR)
		"abrir":
			_open(args)
		"clear", "limpar":
			output.clear()
		"exit", "sair":
			shell.call("close_app", "term")
		"sudo", "su", "rm", "mv", "cp", "chmod", "chown":
			_say("%s: permissão negada" % cmd, C_ERR)
		_:
			_say("%s: comando não encontrado — digite ajuda" % cmd, C_ERR)


func _open(args: Array) -> void:
	if args.is_empty():
		_say("abrir: informe o arquivo", C_ERR)
		return
	var a := str(args[0]).to_lower().replace(".vhs", "").replace(".rec", "").replace("_", "")
	match a:
		"fita01", "1":
			shell.call("open_app", "player")
		"fita02", "2":
			shell.call("_on_tape_pressed", 1)
		"fita03", "3":
			shell.call("_on_tape_pressed", 2)
		"leia-me.txt", "leia-me", "leiame.txt", "leiame":
			shell.call("open_app", "text")
		"etiqueta02.txt", "etiqueta02", "etiqueta":
			if bool(shell.call("tape01_done")):
				shell.call("open_app", "etiqueta")
			else:
				_say("abrir: %s: arquivo não encontrado" % str(args[0]), C_ERR)
		_:
			_say("abrir: %s: arquivo não encontrado" % str(args[0]), C_ERR)
