class_name Fita02Gabinete
extends Node3D
## Gabinete de fliperama que se joga: o minijogo roda num SubViewport e aparece no vidro do
## modelo 3D. A frente do modelo é +Z. A tela é medida nos vértices do material 'arc_screens',
## então serve para qualquer gabinete do pacote.
##
## PROPORÇÃO: o que pôr em `tela` no _init() do jogo para o pixel sair quadrado no vidro
##   modelo                 jogo          vidro (m)      larg/alt  inclin.  tela
##   arc_cab_cryptcrawler   Comilão       0,209 x 0,278   0,752     14°     228 x 288 (pixel 5% estreito; exato: 228 x 303)
##   arc_cab_stepfever      Passo Certo   0,574 x 0,431   1,331      5°     320 x 240
##   arc_cab_turbohighway   Rota 13       0,515 x 0,387   1,331     12°     320 x 240
##   arc_cab_starlancer     Invasão       0,298 x 0,396   0,752     15°     240 x 320
##   arc_cab_stackfall      Encaixe       0,554 x 0,416   1,331     26°     320 x 240
##   arc_cab_brickblaster   Quebra-Céu    0,298 x 0,396   0,752     15°     240 x 320
## Perto da borda o tubo arredonda: deixe 6 px de margem em texto e placar.
##
## O QUE O JOGO GANHA AO ENTRAR NUM GABINETE (tudo opcional)
##   som.emit("rota_batida")   toca assets/fita02/jogos/rota_batida.ogg (ou .wav) saindo da máquina.
##                             Nome sem arquivo é ignorado: quem quiser trata o sinal por fora.
##   get_meta("gabinete")      este nó; use falante() para música, motor e o que precisar de controle.
##   var luz_tela: Color       se o jogo tiver, a luz que a tela joga na sala segue essa cor.

const PASTA := "res://assets_sourced/isberg_labs/ps2_arcade_pack/PS2_Arcade_Pack/props/"
const SONS := "res://assets/fita02/jogos/"
const CRT := "res://shaders/fita02/crt.gdshader"
const FOV := 50.0                 ## o da câmera de jogo do main
const LUZES := {
	"arc_cab_cryptcrawler": Color("7fd0c4"), "arc_cab_stepfever": Color("c07ad8"),
	"arc_cab_turbohighway": Color("7d8fd6"), "arc_cab_starlancer": Color("6fa8d8"),
	"arc_cab_stackfall": Color("d8a6c0"), "arc_cab_brickblaster": Color("8fc4e6"),
}

var jogo: Fita02Minijogo
var sv: SubViewport
var nome := ""
var vidro: ShaderMaterial
var luz: OmniLight3D
## Tela no espaço do gabinete: {centro, normal, larg, alt, base: Basis (x = direita, y = cima, z = normal)}
var medida := {"centro": Vector3(0, 1.1, 0.07), "normal": Vector3(0, 0.24, 0.97), "larg": 0.21, "alt": 0.28, "base": Basis.IDENTITY}
## Quanto a sala aparece no vidro (0 = nada, 0.1 = de relance, 0.3 = dá para reconhecer, 1 = espelho).
var forca_reflexo := 0.16:
	set(v):
		forca_reflexo = v
		if vidro != null:
			vidro.set_shader_parameter("forca_reflexo", v if _reflexo != null else 0.0)
var _reflexo: Texture2D
var _falantes := {}
var _a_vista: VisibleOnScreenNotifier3D
var _energia := 0.5


static func modelo(arquivo: String) -> Node3D:
	return (load(PASTA + arquivo + ".gltf") as PackedScene).instantiate() as Node3D


func montar(id: String, arquivo: String, j: Fita02Minijogo) -> void:
	nome = id
	jogo = j
	jogo.set_meta("gabinete", self)
	jogo.som.connect(func(n: String) -> void: tocar(n))
	sv = SubViewport.new()
	sv.size = jogo.tela
	sv.disable_3d = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(sv)
	sv.add_child(jogo)
	var m := modelo(arquivo)
	add_child(m)
	vidro = ShaderMaterial.new()
	vidro.shader = load(CRT)
	vidro.set_shader_parameter("tela", sv.get_texture())
	vidro.set_shader_parameter("resolucao", Vector2(jogo.tela))
	for n: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		for i in n.mesh.get_surface_count():
			var orig := n.mesh.surface_get_material(i)
			if orig != null and orig.resource_name == "arc_screens":
				medida = medir(n.mesh, i, m.transform * _ate(n, m))
				vidro.set_shader_parameter("uv_ini", medida["uv"].position)
				vidro.set_shader_parameter("uv_tam", medida["uv"].size)
				n.set_surface_override_material(i, vidro)
	_montar_luz(arquivo)
	_a_vista = VisibleOnScreenNotifier3D.new()
	_a_vista.transform = Transform3D(medida["base"], medida["centro"])
	_a_vista.aabb = AABB(Vector3(-0.3, -0.3, -0.05), Vector3(0.6, 0.6, 0.1))
	add_child(_a_vista)
	forca_reflexo = forca_reflexo


static func _ate(n: Node3D, raiz: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	while n != raiz and n != null:
		t = n.transform * t
		n = n.get_parent() as Node3D
	return t


## Mede o vidro pelos vértices: os quatro cantos do UV dão largura, altura e plano; o tubo é
## abaulado para a frente, e o centro já sai na altura da barriga.
static func medir(malha: Mesh, superficie: int, onde: Transform3D) -> Dictionary:
	var a := malha.surface_get_arrays(superficie)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var r := Rect2(uv[0], Vector2.ZERO)
	for u in uv:
		r = r.expand(u)
	var cantos: Array[Vector3] = []
	for alvo: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var melhor := 0
		for i in uv.size():
			if ((uv[i] - r.position) / r.size).distance_squared_to(alvo) < ((uv[melhor] - r.position) / r.size).distance_squared_to(alvo):
				melhor = i
		cantos.append(onde * v[melhor])
	var dx := (cantos[1] - cantos[0] + cantos[3] - cantos[2]) * 0.5
	var dy := (cantos[0] - cantos[2] + cantos[1] - cantos[3]) * 0.5
	var nrm := dx.cross(dy).normalized()
	var centro := (cantos[0] + cantos[1] + cantos[2] + cantos[3]) * 0.25
	var barriga := 0.0
	for p in v:
		barriga = maxf(barriga, (onde * p - centro).dot(nrm))
	return {"centro": centro + nrm * barriga * 0.5, "normal": nrm, "larg": dx.length(), "alt": dy.length(), "barriga": barriga,
			"base": Basis(dx.normalized(), nrm.cross(dx.normalized()), nrm), "uv": r}


## De onde se joga: de frente para o vidro, com a tela ocupando `ocupa` da altura da imagem.
## Janela estreita afasta a câmera: a largura também tem de caber.
func olhar(ocupa := 0.85, fov := FOV) -> Transform3D:
	var t := tan(deg_to_rad(fov * 0.5))
	var prop := 16.0 / 9.0
	if is_inside_tree():
		var s := get_viewport().get_visible_rect().size
		prop = s.x / maxf(s.y, 1.0)
	var c: Vector3 = medida["centro"]
	var d := maxf(medida["alt"] * 0.5 / (ocupa * t), medida["larg"] * 0.5 / (minf(ocupa + 0.09, 1.0) * t * prop))
	return global_transform * Transform3D(Basis.IDENTITY, c + medida["normal"] * d).looking_at(c, Vector3.UP)


# ---------------------------------------------------------------- vidro
## Põe a sala (ou só o Mascote) refletida no vidro, por cima do jogo. Aceita qualquer textura: um
## PNG com transparência, ou a get_texture() de um SubViewport com câmera em camera_reflexo().
## null tira. A força é `forca_reflexo`; dá para animar com tween.
func refletir(textura: Texture2D, espelhar := true) -> void:
	_reflexo = textura
	vidro.set_shader_parameter("reflexo", textura)
	vidro.set_shader_parameter("reflexo_espelhado", espelhar)
	forca_reflexo = forca_reflexo


## De onde uma câmera vê o que o vidro reflete: no lugar da tela, virada para a sala.
func camera_reflexo() -> Transform3D:
	var c: Vector3 = medida["centro"]
	var n: Vector3 = medida["normal"]
	return global_transform * Transform3D(Basis.IDENTITY, c + n * 0.04).looking_at(c + Vector3(n.x, 0.0, n.z).normalized() * 2.0, Vector3.UP)


# ---------------------------------------------------------------- luz
func _montar_luz(arquivo: String) -> void:
	luz = OmniLight3D.new()
	luz.position = medida["centro"] + medida["normal"] * 0.32
	luz.light_color = LUZES.get(arquivo, Color("9fc0d0"))
	_energia = 0.45 * clampf(sqrt(medida["larg"] * medida["alt"] / 0.058), 0.8, 2.0)
	luz.light_energy = _energia
	luz.light_specular = 0.0          # senão a própria luz vira uma bolinha no vidro
	luz.omni_range = 2.0 + medida["alt"]
	luz.distance_fade_enabled = true
	luz.distance_fade_begin = 16.0
	luz.distance_fade_length = 6.0
	add_child(luz)


func _process(_delta: float) -> void:
	if jogo == null:
		return
	# máquina ligada que ninguém vê não gasta quadro; partida em andamento nunca para
	var ativo := _a_vista.is_on_screen() or jogo.estado == Fita02Minijogo.JOGANDO
	if jogo.is_processing() != ativo:
		jogo.set_process(ativo)
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS if ativo else SubViewport.UPDATE_DISABLED
	var cor: Variant = jogo.get("luz_tela")
	if cor is Color:
		luz.light_color = cor
		luz.light_energy = _energia * lerpf(0.55, 1.25, (cor as Color).get_luminance())


# ---------------------------------------------------------------- som
## Alto-falante preso à máquina: quem se afasta ouve menos. Um por nome, guardado para reuso.
func falante(som: String, laco := false, db := -6.0) -> AudioStreamPlayer3D:
	if _falantes.has(som):
		return _falantes[som]
	var fluxo: AudioStream = null
	for ext: String in [".ogg", ".wav"]:
		if ResourceLoader.exists(SONS + som + ext):
			fluxo = load(SONS + som + ext)
			break
	if fluxo == null:
		_falantes[som] = null
		return null
	if laco:
		fluxo = fluxo.duplicate()
		if fluxo is AudioStreamOggVorbis:
			(fluxo as AudioStreamOggVorbis).loop = true
		elif fluxo is AudioStreamWAV:
			(fluxo as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
			(fluxo as AudioStreamWAV).loop_end = int(fluxo.get_length() * (fluxo as AudioStreamWAV).mix_rate)
	var p := AudioStreamPlayer3D.new()
	p.stream = fluxo
	p.bus = &"SFX"
	p.position = medida["centro"] + Vector3(0, 0.25, 0.05)
	p.unit_size = 1.4
	p.max_distance = 20.0
	p.panning_strength = 0.5
	p.max_polyphony = 1 if laco else 6
	volume(p, db)
	add_child(p)
	_falantes[som] = p
	return p


## Volume em dB ouvido por quem joga (de perto o motor de som não passa disso).
static func volume(p: AudioStreamPlayer3D, db: float) -> void:
	p.volume_db = db
	p.max_db = minf(db, 6.0)


func tocar(som: String, db := -6.0, tom := 1.0) -> AudioStreamPlayer3D:
	var p := falante(som)
	if p != null:
		volume(p, db)
		p.pitch_scale = tom
		p.play()
	return p
