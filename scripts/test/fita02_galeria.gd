extends Node3D
## Galeria de teste da Fita 02: as imagens base do Setor 05 no motor, em tamanho de
## mundo, uma parede por pacote, e um trecho 3D da planta da folha 13 do RAM-502.
## Cena isolada, fora do fluxo do jogo. Não é sala final.
##   ver:       godot --path . scenes/test/fita02_galeria.tscn          (A/D troca de parede)
##   conferir:  godot --headless --path . scenes/test/fita02_galeria.tscn -- --conferir
##   capturar:  godot --path . scenes/test/fita02_galeria.tscn -- --shots=C:/pasta

const PACOTES := ["502", "503", "504", "505", "506", "507", "508", "510", "511", "512"]
const PASSO := 14.0
const CEL := 2.4
const ALT := 2.8

var _cam: Camera3D
var _poses: Array[Transform3D] = []
var _nomes: Array[String] = []
var _i := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if "--conferir" in args:
		get_tree().quit(_conferir())
		return
	_ambiente()
	for k in PACOTES.size():
		_parede(PACOTES[k], float(k) * PASSO)
	_labirinto("folha_13", Vector3(0, 0, 40))
	_cam = Camera3D.new()
	_cam.fov = 62.0
	add_child(_cam)
	_cam.global_transform = _poses[0]
	for a in args:
		if a.begins_with("--shots="):
			_capturar(a.trim_prefix("--shots="))


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		var d := int(e.physical_keycode == KEY_D) - int(e.physical_keycode == KEY_A)
		_i = wrapi(_i + d, 0, _poses.size())
		_cam.global_transform = _poses[_i]


func _ambiente() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.02, 0.02, 0.022)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.8, 0.85)
	env.ambient_light_energy = 0.35
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	add_child(we)


func _mat(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.albedo_texture = load("res://assets/textures/2k/concrete_color.jpg")
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.5
	m.roughness = 0.95
	return m


func _caixa(tam: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tam
	mi.mesh = b
	mi.material_override = mat
	mi.position = pos
	add_child(mi)


## Dispõe os itens do pacote em fileiras centradas na parede e enquadra a câmera.
func _parede(pac: String, x: float) -> void:
	var itens := Fita02Dados.imagens(pac)
	var folga := 0.06
	var area := 0.0
	var maior := 0.0
	for it: Dictionary in itens:
		var t := Fita02Dados.tamanho(it)
		area += (t.x + folga) * (t.y + folga)
		maior = maxf(maior, t.x)
	var larg := maxf(maior + folga, sqrt(area * 1.9))
	var linhas: Array = [[]]
	var usado := 0.0
	for it: Dictionary in itens:
		var t := Fita02Dados.tamanho(it)
		if usado + t.x + folga > larg + 0.001 and usado > 0.0:
			linhas.append([])
			usado = 0.0
		(linhas[-1] as Array).append(it)
		usado += t.x + folga
	var total := 0.0
	var largura_real := 0.0
	for l: Array in linhas:
		var h := 0.0
		var w := -folga
		for it: Dictionary in l:
			h = maxf(h, Fita02Dados.tamanho(it).y)
			w += Fita02Dados.tamanho(it).x + folga
		total += h + folga
		largura_real = maxf(largura_real, w)
	var y := 1.6 + total * 0.5
	for l: Array in linhas:
		var h := 0.0
		var w := -folga
		for it: Dictionary in l:
			h = maxf(h, Fita02Dados.tamanho(it).y)
			w += Fita02Dados.tamanho(it).x + folga
		var px := x - w * 0.5
		for it: Dictionary in l:
			var t := Fita02Dados.tamanho(it)
			var q := Fita02Dados.quadro(it)
			q.position = Vector3(px + t.x * 0.5, y - h * 0.5, 0.03)
			add_child(q)
			px += t.x + folga
		y -= h + folga
	_caixa(Vector3(PASSO, 5, 0.1), Vector3(x, 1.6, -0.05), _mat(Color(0.32, 0.33, 0.34)))
	var dist := maxf(total * 0.5 / tan(deg_to_rad(31.0)), largura_real * 0.5 / (tan(deg_to_rad(31.0)) * 16.0 / 9.0)) * 1.12 + 0.03
	var luz := OmniLight3D.new()
	luz.position = Vector3(x - largura_real * 0.3, 1.6 + total * 0.4, maxf(dist, 0.8))
	luz.omni_range = maxf(dist * 3.0, 4.0)
	luz.light_energy = 0.9 * maxf(dist, 0.8)
	luz.light_color = Color(1.0, 0.94, 0.84)
	add_child(luz)
	_poses.append(Transform3D(Basis.IDENTITY, Vector3(x, 1.6, dist)))
	_nomes.append("ram_" + pac)


## Ergue as paredes que estão desenhadas na folha: prova que a imagem base vira nível.
func _labirinto(folha: String, o: Vector3) -> void:
	var p: Dictionary = Fita02Dados.plantas()[folha]
	var cols := int(p["cols"])
	var rows := int(p["rows"])
	var mat := _mat(Color(0.16, 0.155, 0.16))
	for r in rows:
		for c in cols:
			var b := int(p["walls"][r][c])
			var ctr := o + Vector3((c + 0.5) * CEL, ALT * 0.5, (r + 0.5) * CEL)
			if b & 1:
				_caixa(Vector3(CEL + 0.2, ALT, 0.2), ctr + Vector3(0, 0, -CEL * 0.5), mat)
			if b & 8:
				_caixa(Vector3(0.2, ALT, CEL + 0.2), ctr + Vector3(-CEL * 0.5, 0, 0), mat)
			if c == cols - 1 and b & 2:
				_caixa(Vector3(0.2, ALT, CEL + 0.2), ctr + Vector3(CEL * 0.5, 0, 0), mat)
			if r == rows - 1 and b & 4:
				_caixa(Vector3(CEL + 0.2, ALT, 0.2), ctr + Vector3(0, 0, CEL * 0.5), mat)
	var meio := o + Vector3(cols * CEL * 0.5, 0, rows * CEL * 0.5)
	_caixa(Vector3(cols * CEL, 0.1, rows * CEL), meio + Vector3(0, -0.05, 0), _mat(Color(0.5, 0.5, 0.47)))
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-62, 28, 0)
	sol.light_energy = 0.5
	sol.shadow_enabled = true
	add_child(sol)
	var topo := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), meio + Vector3(0, 40, 0))
	_poses.append(topo)
	_nomes.append("planta_502_folha_13_topo")


func _capturar(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	for k in _poses.size():
		_cam.global_transform = _poses[k]
		for f in 12:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var err := get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, _nomes[k]])
		print("SHOT %s err=%d" % [_nomes[k], err])
	get_tree().quit()


## Cada textura importada tem de ser igual, pixel a pixel, ao arquivo de origem:
## o ponto amarelo do 502 e o relevo do 511 somem com qualquer compressão.
func _conferir() -> int:
	var ruins := 0
	var itens := Fita02Dados.imagens()
	for it: Dictionary in itens:
		var tex := load(str(it["path"])) as Texture2D
		var orig := Image.load_from_file(ProjectSettings.globalize_path(str(it["path"])))
		var motivo := ""
		if tex == null:
			motivo = "não carregou"
		else:
			var img := tex.get_image()
			if img.is_compressed():
				motivo = "comprimida na GPU"
			elif not img.has_mipmaps():
				motivo = "sem mipmaps"
			else:
				img.clear_mipmaps()
				img.convert(Image.FORMAT_RGB8)
				orig.convert(Image.FORMAT_RGB8)
				if img.get_size() != orig.get_size() or img.get_data() != orig.get_data():
					motivo = "pixels diferentes"
		if motivo != "":
			ruins += 1
			print("FALHA %s: %s" % [it["id"], motivo])
	var salas: Array = Fita02Dados.salas().get("salas", [])
	print("FITA02 imagens=%d ruins=%d salas=%d plantas=%d" % [itens.size(), ruins, salas.size(), Fita02Dados.plantas().size()])
	return 0 if ruins == 0 and itens.size() == 83 and salas.size() == int(Fita02Dados.salas()["resumo"]["salas"]) and Fita02Dados.plantas().size() == 13 else 1
