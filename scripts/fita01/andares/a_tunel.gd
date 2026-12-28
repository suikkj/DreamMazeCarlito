extends Fita01Andar
## Andar 0 do fluxograma v2, o Túnel viário: é aqui que a fita começa (docs/fita01/ANDAR1-TUNEL.md).
## Frente da van = -Z, direita = +X. O túnel é um anel de 320 m: quem anda até o fim chega na própria van, por trás.
## Nada captura aqui. As lâmpadas se apagam atrás dele, e a fita mostra quem o olho não viu.

const VOLTA := 320.0
const EMENDA := 85.0                        # +85 e -235 são o mesmo lugar
const P := 0.14                             # altura da calçada: todas as salas ficam nela
const SODIO := Color("ffb45c")
const OLHOS := Vector3(-0.50, 1.40, -1.14)
const INCLINA := Vector3(0.46, 0.06, -0.06)  # a cabeça passa entre os dois bancos da frente
const MARCA := Vector3(0, 0, -160)
const REFLETOR := Vector3(0, 0, -172)
const COMPORTA := -145.0
const FUNDO := [-54.0, -34.0, -14.0]        # paredes dos ventiladores
const CERTO := [2, 0, 1]                    # coluna certa em cada salão
const COLUNA := [17.0, 25.0, 33.0]
const FILMAR := 5.6                         # segundos de nicho vazio

const DATAS := ["04 JAN", "19 JAN", "02 MAR", "27 MAR", "11 ABR", "30 MAI", "08 JUN", "21 JUL", "15 AGO", "06 OUT", "24 NOV"]

var _van: Node3D
var _partes := {}
var _lamp: Array[Dictionary] = []
var _lentes: MultiMesh
var _saloes: Array[Dictionary] = []
var _comp: Array[Node3D] = []
var _comp_forma: CollisionShape3D
var _porta_g: Fita02Porta
var _porta_c: Fita02Porta
var _porta_r: Fita02Porta
var _luz_refugio: OmniLight3D
var _telas: Array[MeshInstance3D] = []
var _selos: Array[Label3D] = []
var _areas_tela: Array[Area3D] = []
var _luz_telas: OmniLight3D
var _luz_controle: Array[Light3D] = []
var _luz_galeria: Array[Light3D] = []
var _slot: Area3D
var _tampa_g: Node3D
var _cab: Fita01Cabine
var _toca: AudioStreamPlayer3D
var _motor: AudioStreamPlayer3D
var _radio: AudioStreamPlayer3D
var _film_t := 0.0
var _passou_em := -1.0
var _deu_volta := 0.0                       # metros andados sem voltar atrás
var _z_ant := 0.0
var _farol_fila: Array[Node] = []
var _fila_apagou := false
var _sombras: Array[Node3D] = []
var _grade: Node3D
var _espelho: SubViewport                # retrovisor da van: só desenha com ele sentado (ou com a fita passando ali dentro)
var _olho_esp: Camera3D
var _luz_sombra: SpotLight3D             # rente ao chão, só na cena da marca: faz a sombra crescer na comporta
var _viu_agora := ""


func gravando_no_colo() -> bool:
	return not main.feito("camera")


func ambiente(env: Environment) -> void:
	env.background_color = Color(0.004, 0.003, 0.002)
	env.ambient_light_color = Color(0.60, 0.52, 0.42)
	env.ambient_light_energy = 0.10
	env.tonemap_exposure = 1.05
	env.fog_enabled = true
	env.fog_light_color = Color(0.110, 0.074, 0.038)
	env.fog_light_energy = 1.0
	env.fog_density = 0.0095
	env.fog_sky_affect = 0.0
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.011
	env.volumetric_fog_albedo = Color(0.80, 0.74, 0.66)
	env.volumetric_fog_length = 60.0
	env.glow_intensity = 0.42
	env.glow_bloom = 0.10
	env.ssao_intensity = 1.6


# ================================================================= construção
func construir() -> void:
	musica = ""
	sem_gi = 1.0
	_tunel()
	_lampadas()
	_a_van()
	ala("fila", [area(-45, -250, -6.0, 6), area(-7.2, -58, 7.2, -2)], _fila)
	_retorno()
	_nicho()
	_galeria()
	_controle()
	_comportas()
	a_marca(MARCA, REFLETOR, _cena_da_marca, Vector2(3.2, 6.4))
	_luz_sombra = foco(REFLETOR + Vector3(0, 0.42, 0.4), Vector3(0, 3.0, COMPORTA), Color("fff0d2"), 0.0, 60.0, 17.0, true)
	_luz_sombra.spot_attenuation = 0.5
	_luz_sombra.shadow_blur = 0.8
	_luz_sombra.distance_fade_enabled = false
	_luz_sombra.light_volumetric_fog_energy = 0.2
	_refugio()
	_quem_a_fita_mostra()
	_lugares()
	main.fill_luz(0.0)
	assar_nav()


## O módulo do anel que mora em k (os de fora do anel são cópias só para os olhos).
static func _modulo(k: int) -> String:
	match posmod(k + 23, 32) - 23:
		-3: return "f01_tunel_retorno"
		-6: return "f01_tunel_nicho"
		-15, 1: return "f01_tunel_porta"
	return "f01_tunel"


func _tunel() -> void:
	var asf := pbr("worn_asphalt", 4.0, Color(1.10, 1.07, 1.03))
	for k in range(-36, 22):
		por(_modulo(k), Vector3(0, 0, k * 10.0))
	for k in range(-9, 6):
		caixa(Vector3(15.6, 0.3, 40.0), Vector3(0, -0.15, k * 40.0), asf, false)
	for z: float in [-190.0, -110.0, -70.0, 40.0, 130.0, 210.0, -280.0]:      # ventiladores de teto, em par
		for x: float in [-1.5, 1.5]:
			por("f01_jato", Vector3(x, 5.72, z + 5.0))
	bloqueio(Vector3(16, 0.4, 348), Vector3(0, -0.2, -75))
	# calçadas com a guia em rampa; na boca do retorno a guia é rebaixada
	for q: Array in [[1.0, -249.0, 99.0], [-1.0, -249.0, -34.0], [-1.0, -26.0, 99.0]]:
		var s: float = q[0]
		var meio := (float(q[1]) + float(q[2])) * 0.5
		var comp := float(q[2]) - float(q[1])
		bloqueio(Vector3(1.6, 0.3, comp), Vector3(s * 6.4, P - 0.15, meio))
		bloqueio(Vector3(0.42, 0.10, comp), Vector3(s * 5.41, 0.07, meio) - Vector3(-s * sin(0.352), cos(0.352), 0) * 0.05, Vector3(0, 0, s * 0.352))
	# paredes: a direita tem o nicho e duas portas; a esquerda, a boca do retorno
	var dir := [[-250.0, -150.66], [-149.34, -63.0], [-57.0, 9.34], [10.66, 100.0]]
	for t: Array in dir:
		bloqueio(Vector3(0.6, 5.0, float(t[1]) - float(t[0])), Vector3(7.25, 2.5, (float(t[0]) + float(t[1])) * 0.5))
	for t: Array in [[-250.0, -34.0], [-26.0, 100.0]]:
		bloqueio(Vector3(0.6, 5.0, float(t[1]) - float(t[0])), Vector3(-7.25, 2.5, (float(t[0]) + float(t[1])) * 0.5))


func _lampadas() -> void:
	var ts: Array[Transform3D] = []
	var idx: Array[int] = []
	for k in range(-36, 22):
		for x: float in [-3.1, 3.1]:
			ts.append(Transform3D(Basis.IDENTITY, Vector3(x, 6.36, k * 10.0)))
			idx.append(posmod(k + 23, 32))
	espalhar("f01_luminaria", ts, {"bruto": true, "sombra": false})
	var n := cena("f01_luminaria").instantiate() as Node3D
	var lente := parte(n, "lente")
	var base := _ate(lente, n)
	_lentes = MultiMesh.new()
	_lentes.transform_format = MultiMesh.TRANSFORM_3D
	_lentes.use_custom_data = true
	_lentes.mesh = lente.mesh
	_lentes.instance_count = ts.size()
	for i in ts.size():
		_lentes.set_instance_transform(i, ts[i] * base * Transform3D(Basis.from_scale(Vector3(1.02, 1.05, 1.02)), Vector3(0, 0.006, 0)))
	n.free()
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _lentes
	mi.material_override = com_shader("res://shaders/fita01/lente.gdshader", {"cor": SODIO})
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	for j in 32:
		_lamp.append({"z": (j - 23) * 10.0, "on": true, "v": 1.0, "visto": false, "luzes": [], "lentes": []})
	for i in idx.size():
		(_lamp[idx[i]]["lentes"] as Array).append(i)
	for k in range(-36, 22):
		var l := luz(Vector3(0, 5.6, k * 10.0), SODIO, 2.7, 14.0)
		l.omni_attenuation = 1.15
		l.distance_fade_begin = 120.0
		l.distance_fade_shadow = 24.0
		l.distance_fade_length = 20.0
		l.light_specular = 0.6
		(_lamp[posmod(k + 23, 32)]["luzes"] as Array).append(l)
	for j in 32:
		_por_lampada(j, 1.0)


func _por_lampada(j: int, v: float) -> void:
	_lamp[j]["v"] = v
	for l: OmniLight3D in _lamp[j]["luzes"]:
		l.light_energy = 2.7 * v
		l.visible = v > 0.01
	for i: int in _lamp[j]["lentes"]:
		_lentes.set_instance_custom_data(i, Color(v, 0, 0, 0))


## Distância pelo anel, com sinal: quanto falta andar para +Z até lá.
static func _anel(z: float, de: float) -> float:
	return wrapf(z - de, -VOLTA * 0.5, VOLTA * 0.5)


# ----------------------------------------------------------------- a van
func _a_van() -> void:
	for z: float in [0.0, -VOLTA]:
		var m := modelo("f01_van", Vector3(0, 0, z), 0.0, {"bruto": true, "colide": ""})
		acende(parte(m, "farol"), Color("ffe9bd"), 6.0)
		acende(parte(m, "lanterna"), Color("ff2a18"), 2.6)
		acende(parte(m, "luz_teto"), Color("ffdca0"), 1.4)
		for s: float in [-1.0, 1.0]:
			var f := foco(Vector3(s * 0.69, 0.80, z - 2.90), Vector3(s * 1.0, 0.0, z - 24.0), Color("ffe6b4"), 13.0, 52.0, 21.0, s < 0.0 and z == 0.0)
			f.spot_attenuation = 0.8
			f.light_volumetric_fog_energy = 1.6
			f.distance_fade_begin = 130.0
		luz(Vector3(0, 0.95, z + 3.2), Color("ff3018"), 0.7, 4.5)
		if z == 0.0:
			_van = m
			luz(Vector3(0, 1.72, -0.12), Color("ffd9a4"), 1.05, 3.2)
			luz(Vector3(-0.50, 1.28, -1.72), Color("9ad8a0"), 0.10, 1.0)
	bloqueio(Vector3(2.12, 2.1, 5.80), Vector3(0, 1.05, -0.03))
	for n: String in ["porta_m", "volante", "pingente"]:
		var q := _van.find_child(n + "*", true, false) as Node3D
		_partes[n] = [q, q.transform]
	_retrovisor()
	# freada: começa no meio do asfalto limpo e termina debaixo da van
	for s: float in [-1.0, 1.0]:
		for i in 3:
			quadro("res://assets/fita01/tex/freada.png", Vector3(s * 0.80 + 0.05 * sin(i * 2.1), 0.006, 8.0 + i * 10.0), 0.0, Vector2(0.30, 10.02), {"deitada": true, "macio": true, "grade": Vector2i(3, 1), "i": 2 - i, "gira": 0.004 * (i - 1)})
	# o que há para ler no painel
	quadro("res://assets/fita01/tex/adesivo.png", Vector3(0.46, 1.075, -1.874), 0.0, Vector2(0.235, 0.125), {"gira": 0.03})
	var cx := Vector3(0.02, 0.695, -1.12)
	caixa(Vector3(0.105, 0.024, 0.190), cx, liso(Color("1d1e21"), 0.45), false, Vector3(0, 0.35, 0))
	quadro("res://assets/fita01/tex/etiqueta.png", cx + Vector3(0, 0.0125, 0), 0.35 + PI * 0.5, Vector2(0.176, 0.092), {"deitada": true})
	_motor = som3d("van_motor", Vector3(0, 0.9, -2.0), -9.0, 26.0, true, true)
	_radio = som3d("radio_chiado", Vector3(-0.02, 1.0, -1.85), -15.0, 9.0, true, true)
	# dentro
	interagir(Vector3(0.46, 1.08, -1.86), Vector3(0.28, 0.17, 0.08), "ADESIVO — LER", func() -> void:
		main.ler("Adesivo no painel", "Expedição Camaleão.\n3 passageiros e 1 guia.\nDirija olhando para a frente.", ["res://assets/fita01/tex/adesivo.png"]))
	interagir(cx + Vector3(0, 0.03, 0), Vector3(0.20, 0.08, 0.22), "CAIXA DA FITA — LER", func() -> void:
		await main.ler("Etiqueta, com a minha letra", "QUINTAL. 135 min.\nNão gravar por cima.", ["res://assets/fita01/tex/etiqueta.png"])
		main.anotar("etiqueta", "A fita que está na câmera é a do quintal. 135 minutos. Não gravar por cima."))
	interagir(Vector3(-0.02, 0.985, -1.86), Vector3(0.24, 0.09, 0.08), "RÁDIO — OUVIR", _ouvir_radio)
	interagir(Vector3(0, 0.98, 0.42), Vector3(1.80, 0.72, 0.50), "BANCOS — OLHAR", func() -> void:
		main.marcar("viu_bancos")
		main.falas(["Os três cintos estão fechados.", "Ninguém sai de um cinto sem abrir."]))
	interagir(Vector3(-0.93, 1.02, -1.50), Vector3(0.14, 0.75, 0.95), "PORTA — SAIR", sair_da_van)
	# por fora
	interagir(Vector3(-1.12, 1.15, -1.45), Vector3(0.20, 1.5, 1.2), "VAN — ENTRAR", entrar_na_van)
	interagir(Vector3(0, 0.25, 18.0), Vector3(2.6, 0.5, 6.0), "FREADA — OLHAR", func() -> void:
		main.falas(["Trinta metros de freada.", "Antes dela, asfalto limpo. Como se a van tivesse aparecido aqui, já freando."]))


## O espelho mostra os bancos de trás. Ao vivo, vazios; na fita, não.
func _retrovisor() -> void:
	var de := Vector3(0.0, 1.775, -1.60)
	var giro := Basis(Vector3.UP, deg_to_rad(-24.0)) * Basis(Vector3.RIGHT, deg_to_rad(11.0))
	caixa(Vector3(0.285, 0.098, 0.030), de - giro.z * 0.018, liso(Color("0f1011"), 0.45), false, giro.get_euler())
	_espelho = SubViewport.new()
	_espelho.size = Vector2i(448, 144)
	_espelho.msaa_3d = Viewport.MSAA_2X
	_espelho.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_espelho)
	_olho_esp = Camera3D.new()
	_olho_esp.fov = 21.0
	_olho_esp.near = 0.05
	_olho_esp.far = 40.0
	_olho_esp.cull_mask = main.player.camera.cull_mask & ~Fita01Fita.CAMADA
	_espelho.add_child(_olho_esp)
	var alvo := Vector3(0.0, 1.32, 0.62)
	_olho_esp.global_transform = Transform3D(Basis.looking_at((alvo - Vector3(0, 1.70, -1.45)).normalized()), Vector3(0, 1.70, -1.45))
	var q := QuadMesh.new()
	q.size = Vector2(0.262, 0.0842)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.BLACK
	m.metallic_specular = 0.2
	m.roughness = 0.2
	m.emission_enabled = true
	m.emission_texture = _espelho.get_texture()
	m.emission_energy_multiplier = 1.9
	m.uv1_scale = Vector3(-1, 1, 1)                           # espelho troca os lados
	m.uv1_offset = Vector3(1, 0, 0)
	var mi := malha(q, Transform3D(giro, de), m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _espelho_vivo(sim: bool, na_fita_ := false) -> void:
	_espelho.render_target_update_mode = SubViewport.UPDATE_ALWAYS if sim else SubViewport.UPDATE_DISABLED
	_olho_esp.cull_mask = _olho_esp.cull_mask | Fita01Fita.CAMADA if na_fita_ else _olho_esp.cull_mask & ~Fita01Fita.CAMADA


func na_fita(t: float, olho: Vector3) -> void:
	super(t, olho)
	_espelho_vivo(absf(olho.x) < 1.1 and absf(olho.z) < 3.0 and olho.y < 2.2, true)


func volta_da_fita() -> void:
	super()
	_espelho_vivo(sentado)


var _faixa_radio := 0
func _ouvir_radio() -> void:
	const LINHAS := [
		["…quilômetro quarenta, sem ocorrências. São vinte e cinquenta e um.", "Oitenta e oito e nove. Só chiado e isso."],
		["…vinte e cinquenta e um. Sem ocorrências. São vinte e cinquenta e um.", "Ele já falou a hora."],
		["…sem ocorrências. Sem ocorrências. Sem.", "Tá. Chega."],
	]
	var l: Array = LINHAS[mini(_faixa_radio, LINHAS.size() - 1)]
	_faixa_radio += 1
	main.falas([[l[0], 3.4, "RÁDIO"], l[1]])


# ----------------------------------------------------------------- o outro tubo e a fila
func _retorno() -> void:
	var con := pbr("concrete_wall_008", 3.0, Color("b4ac9e"))
	for z: float in [-34.2, -25.8]:
		caixa(Vector3(19.4, 5.2, 0.4), Vector3(-16.2, 2.5, z), con)
	caixa(Vector3(19.4, 0.4, 8.8), Vector3(-16.2, 4.94, -30), con)
	caixa(Vector3(19.0, 0.3, 8.4), Vector3(-16.2, -0.151, -30), pbr("worn_asphalt", 4.0, Color(1.10, 1.07, 1.03)), false)
	bloqueio(Vector3(34, 0.4, 260), Vector3(-24, -0.2, -120))
	caixa(Vector3(0.30, 0.08, 0.16), Vector3(-15.0, 4.66, -30), liso(Color("ffcf8e"), 0.3, 0.0, 1.8), false)
	luz(Vector3(-15.0, 4.3, -30), Color("ffc684"), 0.62, 11.0)
	_grade = modelo("f01_grade", Vector3(-9.0, 0, -30), PI * 0.5, {"bruto": true, "colide": ""})
	var aberta: bool = main.feito("volta_tunel")
	if aberta:
		for n: Array in [["folha_E*", 1.7], ["folha_D*", -1.7]]:
			(_grade.find_child(n[0], true, false) as Node3D).rotation.y += float(n[1])
		var c := _grade.find_child("corrente*", true, false) as Node3D
		if c != null:
			c.visible = false
	else:
		bloqueio(Vector3(0.2, 4.7, 8.0), Vector3(-9.0, 2.35, -30))
		interagir(Vector3(-8.9, 1.25, -30), Vector3(0.4, 1.0, 1.4), "GRADE — SACUDIR", func() -> void:
			main.tocar("portao_ferro", -8.0)
			main.falas(["Corrente e cadeado, do lado de lá.", "Quem tranca uma fila de carro?"]))


func _fila() -> void:
	for k in range(-24, 1):
		if k == -3:
			por_t("f01_tunel_retorno", Transform3D(Basis(Vector3.UP, PI), Vector3(-32, 0, k * 10.0)))
		else:
			por("f01_tunel", Vector3(-32, 0, k * 10.0))
	for k in 7:
		caixa(Vector3(15.6, 0.3, 40.0), Vector3(-32, -0.15, -230.0 + k * 40.0), pbr("worn_asphalt", 4.0, Color(1.10, 1.07, 1.03)), false)
	for s: float in [-1.0, 1.0]:
		bloqueio(Vector3(1.6, 0.3, 250), Vector3(-32 + s * 6.4, P - 0.15, -120))
	bloqueio(Vector3(0.6, 5.0, 260), Vector3(-39.25, 2.5, -120))
	bloqueio(Vector3(0.6, 5.0, 210), Vector3(-24.75, 2.5, -139.2))
	bloqueio(Vector3(0.6, 5.0, 30), Vector3(-24.75, 2.5, -11.0))
	for z: float in [-241.0, 4.0]:
		caixa(Vector3(16, 8, 0.6), Vector3(-32, 3.8, z), pbr("rock_wall_08", 4.0, Color("c8beb0")))
	# trinta e nove, todas a dele. A quadragésima vaga está vazia
	var g := RandomNumberGenerator.new()
	g.seed = 40
	var por_estado := [[], [], [], []]
	for i in 39:
		var x := -35.2 if i % 2 == 0 else -28.8
		var z := -36.4 - float(i / 2) * 9.3
		var est := clampi(int(i / 39.0 * 4.0) + g.randi_range(-1, 1), 0, 3) if i > 0 else 0
		por_estado[est].append(Transform3D(Basis(Vector3.UP, PI + g.randf_range(-0.045, 0.045)), Vector3(x + g.randf_range(-0.25, 0.25), 0, z)))
	for e in 4:
		var ts: Array[Transform3D] = []
		ts.assign(por_estado[e])
		espalhar("f01_van_fila_%d" % (e + 1), ts, {"bruto": true})
		for t in ts:
			solido(_caixa_van(), t * Transform3D(Basis.IDENTITY, Vector3(0, 1.05, 0)))
	# o primeiro par de faróis
	for s: float in [-1.0, 1.0]:
		var em := Vector3(-35.2 + s * 0.69, 0.80, -33.55)
		esfera(Vector3(0.12, 0.08, 0.03), em, liso(Color("ffdf9e"), 0.2, 0.0, 5.0), false, Vector3.ZERO, "farol_fila")
		var f := foco(em, em + Vector3(s * 0.4, -0.5, 14.0), Color("ffd792"), 6.0, 30.0, 24.0, false)
		f.light_volumetric_fog_energy = 1.4
		_farol_fila.append(f)
	if main.feito("volta_tunel"):
		_ultima_van()


static func _caixa_van() -> BoxShape3D:
	var f := BoxShape3D.new()
	f.size = Vector3(2.12, 2.1, 5.7)
	return f


## No fim da fita (volta_tunel): a câmera da tentativa 39, no chão da vaga vazia.
func _ultima_van() -> void:
	var em := Vector3(-28.8, 0, -36.4 - 19.0 * 9.3)
	luz(em + Vector3(0, 0.6, 0), Color("ff5a3a"), 0.5, 3.0)
	if main.feito("fita_39"):
		return
	var v := Fita02Itens.visual("fita_39")
	v.position = em
	add_child(v)
	pegar("fita_39", em + Vector3(0, 0.12, 0), Vector3(0.5, 0.4, 0.5), v, func() -> void:
		main.falas(["Ainda tá quente.", "A mesma fita crepe na alça. A mesma letra na etiqueta. Trinta e nove."]))


# ----------------------------------------------------------------- nicho do SOS
func _azulejo() -> StandardMaterial3D:
	return pbr("long_white_tiles", 1.3, Color("cfc6a6"), {"rug": 0.8})


func _nicho() -> void:
	var az := _azulejo()
	var con := pbr("concrete_wall_008", 3.0, Color("a79f92"))
	piso(6.9, -63.1, 12.4, -56.9, P, pbr("floor_tiles_06", 1.6, Color("9a978e")))
	teto(6.95, -63.2, 12.4, -56.8, 3.14, con)
	parede(Vector3(12.2, P, -63.2), Vector3(12.2, P, -56.8), 3.1, 0.4, az, [{"em": 4.2, "larg": 1.02, "alt": 2.12}], {"rodape": liso(Color("3b3d3e"), 0.7), "moldura": liso(Color("5c5f60"), 0.5, 0.4)})
	for z: float in [-63.2, -56.8]:
		parede(Vector3(7.0, P, z), Vector3(12.3, P, z), 3.1, 0.4, az, [], {"rodape": liso(Color("3b3d3e"), 0.7)})
	var t := modelo("f01_sos", Vector3(11.25, P, -61.75), -PI * 0.5, {"bruto": true})
	acende(parte(t, "luz"), Color("4f8dff"), 5.0)
	luz(Vector3(11.0, 2.2, -61.7), Color("4f8dff"), 1.0, 6.5, true)
	caixa(Vector3(0.9, 0.06, 0.16), Vector3(9.9, 3.10, -60.6), liso(Color("dfe9f2"), 0.3, 0.0, 1.6), false)
	luz(Vector3(9.9, 2.75, -60.6), Color("cfe0ee"), 0.95, 6.0, true)
	# placa acesa sobre a boca
	caixa(Vector3(0.14, 0.62, 1.50), Vector3(6.62, 3.62, -60), liso(Color("1c3f86"), 0.4, 0.0, 0.9), false)
	placa("SOS", Vector3(6.545, 3.60, -60), -PI * 0.5, 0.62, Color("f4f1e6"), "Oswald", 1.5)
	luz(Vector3(6.0, 3.4, -60), Color("6f9dff"), 0.7, 6.0)
	modelo("f01_hidrante", Vector3(9.6, P + 0.55, -57.08), PI, {"colide": ""})
	quadro("res://assets/fita01/tex/placa_tunel.png", Vector3(9.3, 1.78, -62.985), 0.0, Vector2(1.24, 0.70))
	interagir(Vector3(9.3, 1.75, -62.9), Vector3(1.24, 0.75, 0.2), "PLACA — LER", func() -> void:
		main.ler("Placa do túnel", "Em caso de emergência, permaneça no veículo.\nEm caso de permanência, aguarde.", ["res://assets/fita01/tex/placa_tunel.png"]))
	interagir(Vector3(11.05, 1.18, -61.75), Vector3(0.45, 0.75, 0.55), "TELEFONE DO SOS — ATENDER", _atender)
	_toca = som3d("tel_toca", Vector3(11.1, 1.2, -61.75), -6.0, 60.0, true, false)
	_porta_g = porta(Vector3(12.2, P, -59.0), -PI * 0.5, {"larg": 0.98, "alt": 2.08, "mat": pbr("green_metal_rust", 1.6, Color(1.30, 1.38, 1.26), {"rug": 0.9, "metal": 0.0}), "lisa": true,
		"id": "porta_galeria", "nome": "PORTA DA VENTILAÇÃO", "tranca": func() -> bool: return main.feito("rever"),
		"aviso": func() -> String: return "Trancada. E ninguém passou por aqui." if main.feito("sos_ouviu") else "Trancada por dentro."})
	placa("VENTILAÇÃO", Vector3(11.985, 2.46, -59.0), -PI * 0.5, 0.15, Color("2f3133"))


func _atender() -> void:
	if dirigindo:
		return
	if main.feito("sos_ouviu"):
		main.tocar("tel_atende", -14.0)
		if main.feito("rever"):
			main.legenda("Nem chiado. Só um telefone sem fio na minha mão.")
		else:
			main.falas([["Filme o local por cinco segundos. Depois, reveja.", 3.6, "CENTRAL"], "Tá. Tá bom."])
		return
	dirigindo = true
	_toca.stop()
	main.tocar("tel_atende", -8.0)
	await main.ligacao([
		["CENTRAL", "Túnel, quilômetro quarenta. Qual é a emergência?"],
		["", "Eu perdi três pessoas. Da minha van."],
		["CENTRAL", "O senhor está filmando?"],
		["", "Tô. Eu sempre tô."],
		["CENTRAL", "Filme o local por cinco segundos. Depois, reveja."],
		["", "Mas não tem ninguém aqui."],
		["CENTRAL", "A pergunta não foi essa."],
	], "atendente")
	main.tocar("tel_desliga", -8.0)
	dirigindo = false
	main.marcar("sos_ouviu")
	main.anotar("sos", "O telefone do SOS não tem fio e tocou. A Central mandou filmar o nicho por cinco segundos e rever a fita.")
	main.legenda("…O fio tá cortado. Desde quando ele tá cortado?", 4.0)
	_atualizar_objetivo()


# ----------------------------------------------------------------- galeria de ventilação
func _galeria() -> void:
	var con := pbr("concrete_wall_006", 3.2, Color("ccc8bd"))
	var con2 := pbr("concrete_wall_008", 3.0, Color("938d82"))
	var chao := pbr("concrete_floor_worn_001", 2.6, Color("cbc6bc"))
	var alt := 4.1
	piso(12.4, -64.2, 37.2, -3.8, P, chao)
	teto(12.4, -64.4, 37.4, -3.6, P + alt, con2)
	parede(Vector3(12.6, P, -64.2), Vector3(12.6, P, -3.8), alt, 0.4, con, [{"em": 5.2, "larg": 1.02, "alt": 2.12}])
	parede(Vector3(37.2, P, -64.2), Vector3(37.2, P, -3.8), alt, 0.4, con)
	parede(Vector3(12.4, P, -64.2), Vector3(37.4, P, -64.2), alt, 0.4, con)
	parede(Vector3(12.4, P, -3.9), Vector3(37.4, P, -3.9), alt, 0.3, con, [{"em": 12.6, "larg": 1.02, "alt": 2.12}], {"moldura": liso(Color("5c5f60"), 0.5, 0.4)})
	for h in 3:
		var zf: float = FUNDO[h]
		var ven: Array[Fita01Ventilador] = []
		for c in 3:
			ven.append(Fita01Ventilador.criar(self, Vector3(COLUNA[c], P, zf), 0.0, c))
			placa("V-%d%d" % [h + 1, c + 1], Vector3(COLUNA[c] - 2.75, P + 3.35, zf - 0.215), PI, 0.34, Color("d9d2bc"), "Oswald")
			# o contraluz: as pás cortam a luz e a sombra delas varre o salão
			var l := foco(Vector3(COLUNA[c], P + 2.7, zf + 6.2), Vector3(COLUNA[c], P + 1.7, zf - 5.0), Color("d6ebe4"), 17.0, 22.0, 33.0, true)
			l.light_volumetric_fog_energy = 2.2
			l.shadow_blur = 0.6
			l.distance_fade_begin = 26.0
			l.distance_fade_shadow = 20.0
			_luz_galeria.append(l)
			caixa(Vector3(0.7, 0.10, 0.22), Vector3(COLUNA[c], P + 2.86, zf + 6.35), liso(Color("dff2ec"), 0.3, 0.0, 3.0), false)
		_saloes.append({"ven": ven, "atraso": 0.0, "dentro": area(12.6, zf - 10.0, 37.2, zf + 10.0)})
		# celas atrás dos ventiladores; só a certa tem saída
		for x: float in [21.0, 29.0]:
			caixa(Vector3(0.3, alt, 9.3), Vector3(x, P + alt * 0.5, zf + 5.15), con2)
		if h < 2:
			parede(Vector3(12.8, P, zf + 10.0), Vector3(37.0, P, zf + 10.0), alt, 0.3, con2, [{"em": COLUNA[CERTO[h]] - 12.8, "larg": 1.7, "alt": 2.5}], {"moldura": liso(Color("8a7a2e"), 0.7)})
		for c in 3:
			_luz_galeria.append(luz(Vector3(COLUNA[c], P + 3.0, zf + 7.6), Color("cfe0d8"), 1.15, 8.0))
		_tralha_do_salao(h, zf)
	# lâmpada de serviço na entrada de cada salão
	for h in 3:
		var em := Vector3(15.0 if h != 1 else 34.6, P + 3.7, float(FUNDO[h]) - 7.6)
		caixa(Vector3(0.16, 0.10, 0.34), em, liso(Color("ffc27a"), 0.3, 0.0, 2.4), false)
		var l := luz(em - Vector3(0, 0.25, 0), Color("ffb66a"), 0.75, 8.5)
		_luz_galeria.append(l)
	particulas("poeira", Vector3(25, 2.2, -34), Vector3(23, 3.6, 58), 220)
	som3d("amb_maquinas", Vector3(25, 3.0, -34), -16.0, 60.0)
	# o fusível, na última cela
	var q := modelo("f01_quadro_forca", Vector3(21.30, P + 0.95, -9.0), PI * 0.5, {"colide": ""})
	_tampa_g = q.find_child("tampa*", true, false) as Node3D
	luz(Vector3(22.6, P + 2.3, -9.0), Color("ff7a58"), 1.1, 5.0)
	esfera(Vector3.ONE * 0.03, Vector3(21.45, P + 2.18, -9.0), liso(Color("ff4326"), 0.3, 0.0, 5.0))
	if main.feito("quadro_aberto"):
		_tampa_g.rotation.y -= 1.9
	else:
		var a: Array[Area3D] = []
		a.append(interagir(Vector3(21.5, P + 1.5, -9.0), Vector3(0.4, 1.1, 0.9), "QUADRO DE FORÇA — ABRIR", func() -> void:
			main.marcar("quadro_aberto")
			main.tocar("cabinet_open", -8.0)
			create_tween().tween_property(_tampa_g, "rotation:y", _tampa_g.rotation.y - 1.9, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			a[0].queue_free()
			_por_fusivel()))
	_por_fusivel()


func _por_fusivel() -> void:
	if not main.feito("quadro_aberto") or main.feito("fusivel"):
		return
	var v := Fita02Itens.visual("fusivel")
	v.position = Vector3(21.40, P + 1.42, -9.0)
	v.rotation.y = PI * 0.5
	add_child(v)
	pegar("fusivel", Vector3(21.5, P + 1.5, -9.0), Vector3(0.35, 0.5, 0.5), v, func() -> void: _sem_forca(true))


## Sem o fusível os nove ventiladores morrem, e a galeria fica no vermelho de emergência.
func _sem_forca(cena_: bool) -> void:
	for s in _saloes:
		for v: Fita01Ventilador in s["ven"]:
			v.morrer(cena_)
	for l in _luz_galeria:
		l.visible = false
	for z: float in [-59.0, -39.0, -19.0]:
		luz(Vector3(25, P + 3.4, z), Color("ff4a30"), 2.0, 17.0)
	if cena_:
		main.tocar("disjuntor", -4.0)
		main.falas(["Duzentos ampères. Desculpa, gente do vento.", "…Agora dá para ouvir o túnel."])
		main.trilha.cena("mus_tensao")
		_atualizar_objetivo()


## O que cada cela guarda. As erradas contam alguma coisa, para o erro não ser só parede.
func _tralha_do_salao(h: int, zf: float) -> void:
	var cano := pbr("rusty_metal_02", 1.2, Color("a68f80"), {"metal": 0.2})
	for y: float in [3.2, 3.55]:
		cilindro(0.07, 24.0, Vector3(25, P + y, zf - 9.7), cano, false, Vector3(0, 0, PI * 0.5))
	caixa(Vector3(24, 0.012, 1.1), Vector3(25, P + 0.006, zf - 1.5), pbr("metal_grate_rusty", 0.8, Color.WHITE, {"metal": 0.3}), false)
	for c in 3:
		caixa(Vector3(1.6, 0.004, 0.14), Vector3(COLUNA[c], P + 0.014, zf - 2.2), liso(Color("c9a22c"), 0.8), false)
	var fundo := zf + 9.8
	if h == 0:
		# coluna 0: alguém contou as tentativas na parede. Coluna 1: fita puxada para fora das caixas
		quadro("res://assets/fita01/tex/riscos.png", Vector3(17, P + 1.65, fundo), PI, Vector2(3.2, 1.5), {"macio": true})
		interagir(Vector3(17, P + 1.6, fundo - 0.1), Vector3(3.2, 1.5, 0.3), "RISCOS — CONTAR", func() -> void:
			main.marcar("contou_39")
			main.anotar("riscos", "Numa cela sem saída da ventilação: trinta e nove riscos na parede. O último ainda solta pó.")
			main.falas(["Trinta e nove.", "O último ainda tá soltando pó."]))
		_monte_de_fitas(Vector3(25, P, fundo - 1.4))
	elif h == 1:
		# coluna 1: um banco da van, com o cinto fechado. Coluna 2: um refletor caído e um X arrancado
		var b := modelo("f01_cadeira_op", Vector3(25, P, fundo - 1.6), PI)
		b.rotation.y = 0.2
		interagir(Vector3(25, P + 0.8, fundo - 1.6), Vector3(0.9, 1.2, 0.9), "CADEIRA — OLHAR", func() -> void:
			main.legenda("Virada para a parede. Esperando alguém dizer que pode levantar."))
		for s: float in [-1.0, 1.0]:
			caixa(Vector3(0.42, 0.004, 0.055), Vector3(33 + s * 0.3, P + 0.004, fundo - 3.0 + s * 0.2), liso(Color("b9ab86"), 0.95), false, Vector3(0, s * 0.8 + 0.2, 0))
		interagir(Vector3(33, P + 0.2, fundo - 3.0), Vector3(1.4, 0.4, 1.4), "FITA CREPE — OLHAR", func() -> void:
			main.legenda("Um X no chão, arrancado com a unha."))
	else:
		_monte_de_fitas(Vector3(33, P, fundo - 1.6))
		quadro("res://assets/fita01/tex/placa_tunel.png", Vector3(17, P + 1.7, fundo), PI, Vector2(1.24, 0.70), {"gira": 0.16})


func _monte_de_fitas(em: Vector3) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = int(absf(em.x) * 10.0)
	var ts: Array[Transform3D] = []
	for i in 18:
		var a := g.randf() * TAU
		var r := g.randf_range(0.0, 0.75)
		ts.append(Transform3D(Basis.from_euler(Vector3(g.randf_range(-0.1, 0.1), g.randf() * TAU, 0)), em + Vector3(cos(a) * r, 0.002 + 0.024 * float(i % 3), sin(a) * r)))
	espalhar("px_vhs_tape", ts, {"colide": ""})
	foco(em + Vector3(0.0, 3.6, -0.9), em, Color("ffe6c0"), 9.0, 6.0, 26.0, false)          # a lâmpada da cela cai em cima delas
	var filme := liso_duplo(Color("6b4630"), 0.22)
	for i in 5:
		var pts := PackedVector3Array()
		var p := em + Vector3(g.randf_range(-0.4, 0.4), 0.05, g.randf_range(-0.4, 0.4))
		for k in 9:
			p += Vector3(g.randf_range(-0.34, 0.34), 0, g.randf_range(-0.34, 0.34))
			p.y = em.y + g.randf_range(0.01, 0.22)
			pts.append(p)
		tubo(pts, 0.006, filme, false, true, 4)
	interagir(em + Vector3(0, 0.2, 0), Vector3(1.6, 0.5, 1.4), "FITAS — OLHAR", func() -> void:
		main.falas(["Puxaram o filme todo para fora.", "Quem faz isso com uma fita?"]))


# ----------------------------------------------------------------- controle do túnel
func _controle() -> void:
	var baixo := gesso(Color("6d8074"), 0.7)
	var cima := gesso(Color("c9c2ac"))
	var ro := liso(Color("35302b"), 0.7)
	var alt := 3.4
	# antessala entre a galeria e o controle
	piso(23.0, -3.8, 27.0, 2.2, P, pbr("linoleum_brown", 2.4, Color("a59b8a"), {"rug": 0.8}))
	teto(22.8, -3.9, 27.2, 2.2, P + 2.7, cima)
	for x: float in [22.85, 27.15]:
		parede(Vector3(x, P, -3.8), Vector3(x, P, 2.0), 2.7, 0.3, cima, [], {"rodape": ro})
	porta(Vector3(25.0, P, -3.9), 0.0, {"larg": 0.98, "alt": 2.08, "mat": pbr("green_metal_rust", 1.6, Color(1.30, 1.38, 1.26), {"rug": 0.9, "metal": 0.0}), "lisa": true, "nome": "PORTA DO CONTROLE"})
	caixa(Vector3(0.34, 0.12, 0.10), Vector3(25.0, P + 2.62, -4.12), liso(Color("ff6a48"), 0.3, 0.0, 3.2), false)
	luz(Vector3(25.0, P + 2.35, -4.9), Color("ff9a78"), 1.3, 6.5).distance_fade_enabled = false
	placa("CONTROLE", Vector3(25.0, P + 2.36, -4.08), PI, 0.17, Color("e9e2cc"), "Oswald")
	# sala: 14 x 10
	piso(12.8, 2.0, 27.2, 12.2, P, pbr("linoleum_brown", 2.4, Color("b1a693"), {"rug": 0.75}))
	teto(12.7, 1.9, 27.3, 12.3, P + alt, pbr("ceiling_interior", 2.4, Color("c6c0ae")))
	var paredes := [
		[Vector3(12.8, P, 2.05), Vector3(27.2, P, 2.05), [{"em": 12.2, "larg": 1.6, "alt": 2.3}]],
		[Vector3(12.8, P, 12.15), Vector3(27.2, P, 12.15), []],
		[Vector3(12.85, P, 2.0), Vector3(12.85, P, 12.2), [{"em": 8.0, "larg": 1.6, "alt": 2.3}]],
		[Vector3(27.15, P, 2.0), Vector3(27.15, P, 12.2), []],
	]
	for w: Array in paredes:
		parede(w[0], w[1], alt, 0.3, cima, w[2], {"rodape": ro, "moldura": liso(Color("4f4438"), 0.6)})
		_barra(w[0], w[1], w[2], baixo)
	# corredor até a pista
	piso(7.0, 8.8, 12.9, 11.2, P, pbr("concrete_floor_worn_001", 2.6, Color("cbc6bc")))
	teto(7.55, 8.7, 12.8, 11.3, P + 2.5, cima)
	for z: float in [8.75, 11.25]:
		parede(Vector3(7.5, P, z), Vector3(12.8, P, z), 2.5, 0.2, cima, [], {"rodape": ro})
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.25, 2.5, 0.70), Vector3(7.62, P + 1.25, 10.0 + s * 0.95), cima)
	_porta_c = porta(Vector3(7.62, P, 10.0), PI * 0.5, {"larg": 1.16, "alt": 2.16, "mat": pbr("metal_plate_02", 1.5, Color(1.32, 1.30, 1.20), {"rug": 0.95, "metal": 0.0}), "lisa": true,
		"id": "porta_controle", "nome": "SAÍDA PARA A PISTA", "tranca": func() -> bool: return main.feito("energia") and main.player.global_position.x > 7.4,
		"aviso": func() -> String: return "Sem maçaneta deste lado." if main.player.global_position.x < 7.4 else "A trava é elétrica. Sem energia, não abre."})
	placa("SAÍDA", Vector3(7.80, P + 2.32, 10.0), PI * 0.5, 0.16, Color("58d08a"), "Oswald", 1.6)
	# os doze monitores e a mesa
	var em := Vector3(18.6, P, 3.0)
	modelo("f01_monitores", em, 0.0, {"bruto": true, "colide": ""})
	bloqueio(Vector3(3.2, 2.7, 0.7), em + Vector3(0, 1.35, 0))
	bloqueio(Vector3(3.2, 0.95, 0.9), em + Vector3(0, 0.47, 1.0))
	modelo("f01_cadeira_op", Vector3(19.7, P, 5.5), 2.5)
	var sh: Shader = load("res://shaders/fita01/monitor.gdshader")
	var hoje := _monitor_de_hoje()
	var datas := DATAS.duplicate()
	for n in 12:
		var c := n % 4
		var l := n / 4
		var p := em + Vector3((c - 1.5) * 0.76, 2.30 - 0.60 * l, 0.276)
		var q := QuadMesh.new()
		q.size = Vector2(0.505, 0.378)
		var m := ShaderMaterial.new()
		m.shader = sh
		m.set_shader_parameter("quadros", load("res://assets/fita01/tex/entrada.jpg"))
		m.set_shader_parameter("sem", fposmod(n * 0.377 + 0.13, 1.0))
		m.set_shader_parameter("vazio", 1.0 if n == hoje else 0.0)
		var mi := malha(q, Transform3D(Basis.IDENTITY, p), m)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_telas.append(mi)
		var s := Label3D.new()
		s.font = HorrorUI.font_osd()
		s.font_size = 40
		s.pixel_size = 0.030 / 40.0
		s.outline_size = 6
		s.modulate = Color(0.92, 0.95, 0.90)
		s.shaded = false
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		s.text = "CAM %02d   %s\n%s  20:51" % [n + 1, main_placa(), "13 DEZ" if n == hoje else datas.pop_front()]
		s.position = p + Vector3(-0.232, 0.142, 0.004)
		s.visible = false
		add_child(s)
		_selos.append(s)
		_areas_tela.append(interagir(p + Vector3(0, 0, 0.17), Vector3(0.56, 0.44, 0.38), "MONITOR %d — ESCOLHER" % (n + 1), _escolher_monitor.bind(n), false))
	quadro("res://assets/fita01/tex/ordem_servico.png", em + Vector3(-1.02, 0.802, 1.10), 0.12, Vector2(0.21, 0.297), {"deitada": true})
	interagir(em + Vector3(-1.02, 0.84, 1.10), Vector3(0.30, 0.10, 0.36), "ORDEM DE SERVIÇO — LER", func() -> void:
		await main.ler("Ordem de serviço", "Religar o túnel:\n1. fusível de 200 A no quadro;\n2. nos doze monitores, marcar a entrada que AINDA NÃO ACONTECEU.\n\nAs que já aconteceram não se corrigem.", ["res://assets/fita01/tex/ordem_servico.png"])
		main.anotar("ordem", "Para religar o túnel: fusível no quadro e marcar, nos doze monitores, a entrada que ainda não aconteceu."))
	_luz_telas = luz(em + Vector3(0, 1.8, 1.3), Color("b7cfd6"), 0.0, 6.5, true)
	# quadro de força da sala
	var qd := modelo("f01_quadro_forca", Vector3(26.90, P + 0.95, 8.2), -PI * 0.5, {"colide": ""})
	(qd.find_child("tampa*", true, false) as Node3D).rotation.y -= 1.9
	if main.feito("fusivel_posto"):
		_fusivel_no_quadro()
	else:
		_slot = interagir(Vector3(26.75, P + 1.5, 8.2), Vector3(0.4, 1.1, 0.9), "QUADRO DE FORÇA — COLOCAR FUSÍVEL", _por_no_quadro)
	# o resto da vida de quem trabalhava aqui
	quadro("res://assets/fita01/tex/planta_tunel.png", Vector3(16.2, P + 1.75, 11.985), PI, Vector2(1.70, 1.05))
	interagir(Vector3(16.2, P + 1.75, 11.9), Vector3(1.7, 1.1, 0.25), "PLANTA — OLHAR", func() -> void:
		main.falas(["O túnel é um anel. Trezentos e vinte metros.", "Não tem entrada desenhada. Nem saída."]))
	for i in 4:
		caixa(Vector3(0.44, 1.85, 0.48), Vector3(21.6 + i * 0.46, P + 0.925, 11.72), pbr("blue_metal_plate", 1.4, Color(1.20, 1.30, 1.34), {"metal": 0.1}))
		caixa(Vector3(0.30, 0.012, 0.02), Vector3(21.6 + i * 0.46, P + 1.55, 11.47), liso(Color("2b2d2f"), 0.6), false)
	placa("20:51", Vector3(20.0, P + 2.82, 11.985), PI, 0.24, Color("ff5030"), "Oswald", 1.8)
	caixa(Vector3(0.86, 0.34, 0.05), Vector3(20.0, P + 2.82, 12.02), liso(Color("141210"), 0.4), false)
	for x: float in [16.4, 20.0, 23.6]:
		caixa(Vector3(1.25, 0.05, 0.22), Vector3(x, P + alt - 0.03, 7.2), liso(Color("d8d6c8"), 0.5, 0.0, 0.02), false)
		caixa(Vector3(1.20, 0.02, 0.18), Vector3(x, P + alt - 0.065, 7.2), liso(Color("fff3d8"), 0.4, 0.0, 2.4), false, Vector3.ZERO, "luz_controle")
		var l := luz(Vector3(x, P + alt - 0.35, 7.2), Color("ffeccb"), 0.95, 8.0, x == 20.0)
		l.visible = false
		_luz_controle.append(l)
	luz(Vector3(26.2, P + 2.5, 8.2), Color("ff6a4a"), 0.75, 5.5)
	for x: float in [15.0, 21.6]:                      # luminárias de emergência: o bastante para ler a sala
		caixa(Vector3(0.26, 0.12, 0.06), Vector3(x, P + 2.9, 11.96), liso(Color("ffc890"), 0.3, 0.0, 2.2), false)
		luz(Vector3(x, P + 2.6, 11.0), Color("ffc08a"), 1.7, 12.0, x > 20.0)
	esfera(Vector3.ONE * 0.03, Vector3(26.95, P + 2.18, 8.2), liso(Color("ff4326"), 0.3, 0.0, 5.0))
	luz(Vector3(25, P + 2.4, -0.8), Color("ffb66a"), 0.55, 6.0)
	caixa(Vector3(0.34, 0.08, 0.16), Vector3(25, P + 2.64, -0.8), liso(Color("ffc27a"), 0.3, 0.0, 2.0), false)


## Pintura a óleo até 1,45 m, respeitando os vãos.
func _barra(a: Vector3, b: Vector3, vaos: Array, m: Material) -> void:
	var d := (b - a).normalized()
	var comp := a.distance_to(b)
	var x := 0.0
	for v: Dictionary in vaos:
		var i := float(v["em"]) - float(v["larg"]) * 0.5 - 0.10
		_faixa(a, d, x, i, m)
		x = i + float(v["larg"]) + 0.20
	_faixa(a, d, x, comp, m)


func _faixa(a: Vector3, d: Vector3, x0: float, x1: float, m: Material) -> void:
	if x1 - x0 < 0.02:
		return
	caixa(Vector3(x1 - x0, 1.33, 0.312), a + d * ((x0 + x1) * 0.5) + Vector3(0, 0.12 + 0.665, 0), m, false, Vector3(0, atan2(-d.z, d.x), 0))
	caixa(Vector3(x1 - x0, 0.03, 0.330), a + d * ((x0 + x1) * 0.5) + Vector3(0, 1.46, 0), liso(Color("35302b"), 0.7), false, Vector3(0, atan2(-d.z, d.x), 0))


static func main_placa() -> String:
	return "CML-3940"


## Qual dos doze é o de hoje: sorteado uma vez por fita e guardado.
func _monitor_de_hoje() -> int:
	var v: Variant = main.valor("monitor_hoje")
	if v == null:
		v = randi_range(1, 10)
		main.save.d["marcas"]["monitor_hoje"] = v
	return int(v)


func _fusivel_no_quadro() -> void:
	var v := Fita02Itens.visual("fusivel")
	v.position = Vector3(26.80, P + 1.42, 8.2)
	v.rotation.y = -PI * 0.5
	add_child(v)


func _por_no_quadro() -> void:
	if not main.tem("fusivel"):
		main.falas(["Falta um fusível. Duzentos ampères."])
		main.anotar("falta_fusivel", "O quadro do controle está sem o fusível de 200 A.")
		return
	main.gastar("fusivel")
	main.marcar("fusivel_posto")
	main.tocar("fuse_insert", -5.0)
	_slot.queue_free()
	_fusivel_no_quadro()
	await main.esperar(0.1 if main.pressa else 0.7)
	_ligar_telas(true)
	_atualizar_objetivo()
	await main.esperar(0.1 if main.pressa else 2.4)
	if is_inside_tree() and not main.feito("energia"):
		main.falas(["Doze câmeras. A mesma entrada.", "Essa van é a minha. Em todas."])


func _ligar_telas(estalo: bool) -> void:
	for n in 12:
		(_telas[n].material_override as ShaderMaterial).set_shader_parameter("ligado", 1.0)
		_selos[n].visible = true
		Fita02Andar.prompt(_areas_tela[n], "", not main.feito("energia"))
		if estalo:
			main.tocar("power_up" if n == 0 else "ui_tick", -10.0 if n == 0 else -20.0, 1.0 + n * 0.02)
			await main.esperar(0.02 if main.pressa else 0.09)
	_luz_telas.light_energy = 1.0


func _escolher_monitor(n: int) -> void:
	if dirigindo or main.feito("energia"):
		return
	main.tocar("tecla", -8.0)
	if n != _monitor_de_hoje():
		main.tocar("lock_reject", -8.0)
		var m := _telas[n].material_override as ShaderMaterial
		m.set_shader_parameter("ruido", 1.0)
		create_tween().tween_property(m, "shader_parameter/ruido", 0.0, 1.4).set_delay(0.5)
		main.vhs.pulse("tracking")
		var ditas := int(main.valor("errou_monitor", 0))
		main.marcar("errou_monitor", ditas + 1)
		main.legenda(["Nessa eu já entrei.", "Nessa também. A van passa, olha lá.", "Tem que ser a que ainda tá vazia."][mini(ditas, 2)])
		return
	_as_doze_entram()


## O susto do andar: a van que ainda não tinha entrado entra, e as outras onze entram com ela.
func _as_doze_entram() -> void:
	dirigindo = true
	for a in _areas_tela:
		Fita02Andar.prompt(a, "", false)
	main.tocar("lock_accept", -8.0)
	main.legenda("Essa. Essa ainda não aconteceu.", 2.4)
	await main.esperar(0.1 if main.pressa else 2.2)
	var agora_ := Time.get_ticks_msec() / 1000.0
	for t in _telas:
		var m := t.material_override as ShaderMaterial
		m.set_shader_parameter("junto", 0.0)
	main.tocar("van_passa", -5.0)
	var dura := 0.5 if main.pressa else 6.0
	var k := 0.0
	while k < dura:
		await get_tree().process_frame
		k += get_process_delta_time()
		for t in _telas:
			(t.material_override as ShaderMaterial).set_shader_parameter("junto", minf(1.0, k / dura))
	if not is_inside_tree():
		return
	main.tocar("freada", -4.0)                       # aqui fora, no túnel de verdade
	main.tremer(0.5, 1.4)
	await main.esperar(0.1 if main.pressa else 3.4)
	main.legenda("…Freou aqui fora.", 2.6)
	await main.esperar(0.1 if main.pressa else 2.8)
	_ligar_energia()
	dirigindo = false


func _ligar_energia() -> void:
	main.marcar("energia")
	main.tocar("disjuntor", -3.0)
	_luzes_do_controle(true)
	_descer_comporta(true)
	main.save.d["ponto"] = "controle"
	main.gravar()
	_apagar_tudo()
	_acender_caminho(true)
	main.falas(["A energia voltou.", "Alguém tá acendendo o túnel para mim. Que gentileza."])
	_atualizar_objetivo()


func _luzes_do_controle(sim: bool) -> void:
	lote("luz_controle", sim)
	for l in _luz_controle:
		l.visible = sim


# ----------------------------------------------------------------- comporta, refúgio e cabine
func _comportas() -> void:
	for z: float in [COMPORTA, COMPORTA + VOLTA]:
		var n := Node3D.new()
		n.position = Vector3(0, 7.7, z)
		add_child(n)
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(14.6, 7.5, 0.24)
		mi.mesh = b
		mi.material_override = pbr("painted_metal_shutter", 2.6, Color("8f938f"), {"metal": 0.25})
		mi.position.y = 3.75
		n.add_child(mi)
		for i in 15:
			var f := MeshInstance3D.new()
			var c := BoxMesh.new()
			c.size = Vector3(0.98, 0.34, 0.27)
			f.mesh = c
			f.material_override = liso(Color("c9a22c") if i % 2 == 0 else Color("1c1c1c"), 0.7)
			f.position = Vector3(-6.9 + i * 0.985, 0.17, 0)
			n.add_child(f)
		n.visible = false
		_comp.append(n)
	_comp_forma = bloqueio(Vector3(14.6, 7.0, 0.5), Vector3(0, 3.5, COMPORTA))
	_comp_forma.disabled = true


func _descer_comporta(cena_: bool) -> void:
	_comp_forma.set_deferred("disabled", false)
	for n in _comp:
		n.visible = true
		if cena_:
			var tw := create_tween()
			tw.tween_property(n, "position:y", 0.0, 1.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(0.6)
		else:
			n.position.y = 0.0
	if cena_:
		main.tocar("comporta", -6.0)
		main.tremer(0.8, 1.8)


func _refugio() -> void:
	var con := pbr("concrete_wall_008", 3.0, Color("9c9486"))
	var ro := liso(Color("35302b"), 0.7)
	piso(6.95, -153.2, 16.2, -146.8, P, pbr("concrete_floor_painted", 2.4, Color("d2d6ce")))
	teto(7.5, -153.3, 16.3, -146.7, P + 3.0, con)
	parede(Vector3(7.65, P, -153.2), Vector3(7.65, P, -146.8), 3.0, 0.3, con, [{"em": 3.2, "larg": 1.30, "alt": 2.24}], {"rodape": ro})
	parede(Vector3(16.05, P, -153.2), Vector3(16.05, P, -146.8), 3.0, 0.22, con, [{"em": 3.2, "larg": 1.30, "alt": 2.20}], {"rodape": ro, "moldura": liso(Color("7d8180"), 0.35, 0.5)})
	for z: float in [-153.2, -146.8]:
		parede(Vector3(7.5, P, z), Vector3(16.2, P, z), 3.0, 0.3, con, [], {"rodape": ro})
	_porta_r = porta(Vector3(7.65, P, -150.0), -PI * 0.5, {"larg": 1.26, "alt": 2.22, "mat": pbr("metal_plate_02", 1.5, Color(1.55, 1.52, 1.42), {"rug": 0.95, "metal": 0.0}), "lisa": true,
		"id": "porta_refugio", "nome": "REFÚGIO DE PEDESTRES", "tranca": func() -> bool: return main.feito("fala_a"),
		"aviso": func() -> String: return "Não abre. A luzinha em cima tá vermelha."})
	placa("REFÚGIO DE PEDESTRES", Vector3(6.90, 2.86, -150), -PI * 0.5, 0.20, Color("58d08a"), "Oswald", 1.3)
	_luz_refugio = luz(Vector3(6.6, 2.75, -150), Color("ff3a26"), 0.8, 4.5)
	for z: float in [-152.4, -147.6]:
		caixa(Vector3(3.6, 0.07, 0.42), Vector3(11.6, P + 0.46, z), pbr("raw_plank_wall", 1.4, Color("a58f72")))
		for x: float in [10.2, 13.0]:
			caixa(Vector3(0.08, 0.44, 0.36), Vector3(x, P + 0.22, z), liso(Color("4a4c4d"), 0.6, 0.4), false)
	quadro("res://assets/fita01/tex/placa_tunel.png", Vector3(11.6, P + 1.75, -153.04), 0.0, Vector2(1.24, 0.70))
	luz(Vector3(11.6, P + 2.5, -150), Color("ffd2a0"), 1.5, 9.0, true)
	caixa(Vector3(0.34, 0.08, 0.16), Vector3(11.6, P + 2.94, -150), liso(Color("ffd29a"), 0.3, 0.0, 2.2), false)
	_cab = Fita01Cabine.criar(self, Vector3(17.22, P, -150), -PI * 0.5, "2", 3)


# ================================================================= quem a fita mostra
func _quem_a_fita_mostra() -> void:
	# nos bancos da van, de cinto fechado, desde o começo
	var bancos := []
	for x: float in [-0.62, 0.0, 0.62]:
		bancos.append(Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0.90, 0.58)))
	cortejo("van", PackedVector3Array(), func(_t: float) -> float: return 1.0, {"fica": "banco", "lugares": bancos, "encara": 2})
	# entrando na ventilação enquanto ele filma o nicho vazio; a última para e olha
	cortejo("nicho", PackedVector3Array([Vector3(5.2, 0.0, -57.2), Vector3(6.8, P, -58.3), Vector3(8.4, P, -59.9), Vector3(9.7, P, -60.3), Vector3(11.1, P, -59.5), Vector3(11.9, P, -59.0), Vector3(13.4, P, -59.0)]),
		func(t: float) -> float: return t - _passou_em if _passou_em >= 0.0 else -1.0, {"vel": 1.80, "passo": 0.72, "encara": 2, "para": 5.3, "seg": 9.0})
	# em cada salão, pelo ventilador certo, na vez dele
	for h in 3:
		var x: float = COLUNA[CERTO[h]]
		var z: float = FUNDO[h]
		var lado := -1.0 if x > 20.0 else 1.0
		var r := PackedVector3Array([Vector3(x + lado * 8.2, P, z - 6.6), Vector3(x + lado * 1.6, P, z - 4.0), Vector3(x, P, z - 2.2), Vector3(x, P + 0.17, z + 0.35)])
		var comp := 0.0
		for i in range(1, r.size()):
			comp += r[i].distance_to(r[i - 1])
		var chega := (comp - 1.2) / 1.35
		cortejo("salao_%d" % (h + 1), r, func(t: float) -> float:
			if main.feito("fusivel"):
				return -1.0
			return fposmod(t - float(_saloes[h]["atraso"]) - CERTO[h] * Fita01Ventilador.VEZ - 1.1 + chega, Fita01Ventilador.CICLO), {"vel": 1.35, "passo": 0.85})
	# dentro da cabine: a lotação está certa
	var pes := []
	for q: Array in [[-0.52, -0.62, 0.35], [0.05, -0.72, -0.05], [0.58, -0.55, -0.4]]:
		var b := Basis(Vector3.UP, -PI * 0.5)
		pes.append(Transform3D(b * Basis(Vector3.UP, q[2]), Vector3(17.22, P, -150) + b * Vector3(q[0], 0, q[1])))
	cortejo("cabine", PackedVector3Array(), func(_t: float) -> float: return 1.0 if main.feito("fala_a") else -1.0, {"fica": "parado", "lugares": pes, "encara": 0})


func mecanismos(t: float) -> void:
	for s in _saloes:
		for v: Fita01Ventilador in s["ven"]:
			v.pose(t - float(s["atraso"]))


func _viu(id: String) -> void:
	_viu_agora = id


## Acabou de rever: o que a fita mostrou vale agora.
func _acabou_de_rever() -> void:
	var id := _viu_agora
	_viu_agora = ""
	match id:
		"nicho":
			if not main.feito("rever"):
				main.marcar("rever")
				main.anotar("rever", "A fita vê o que eu não vejo. Três pessoas passaram por mim e entraram na ventilação. A última olhou para a câmera. (%s para rever)" % Game.key_label("rewind", "R"))
				main.tocar("porta_abre", -6.0)
				main.falas(["…Eles passaram por mim.", "Eu tava olhando para cá. Eu tava FILMANDO para cá.", "A porta abriu."])
				_porta_g.mover(true)
				main.save.d["ponto"] = "nicho"
				_atualizar_objetivo()
		"van":
			if not main.feito("viu_na_van"):
				main.marcar("viu_na_van")
				main.falas(["Eles estão na fita.", "Sentados. De cinto. Atrás de mim."])
		"cabine":
			if not main.feito("viu_na_cabine"):
				main.marcar("viu_na_cabine")
				main.falas(["…Três.", "A lotação tá certa."])
		"salao_1", "salao_2", "salao_3":
			if not main.feito(id):
				main.marcar(id)
				if id == "salao_1":
					main.legenda("Por ali. A fita sabe o caminho.")
		_:
			if _passou_em >= 0.0 and not main.feito("rever"):
				main.legenda("Rebobinei e não olhei para o lugar certo.")


# ================================================================= lugares, objetivo, robô
func _lugares() -> void:
	ponto("inicio", Vector3(-2.0, 0.02, -1.3), 0.0)
	ponto("pista", Vector3(-2.2, 0.02, -4.0), 0.0)
	ponto("nicho", Vector3(8.2, P + 0.02, -60.0), -PI * 0.5)
	ponto("galeria", Vector3(14.2, P + 0.02, -59.0), -PI * 0.5)
	ponto("galeria_2", Vector3(33.0, P + 0.02, -42.6), PI)
	ponto("galeria_3", Vector3(17.0, P + 0.02, -22.6), PI)
	ponto("fusivel", Vector3(24.0, P + 0.02, -8.0), PI * 0.5)
	ponto("controle", Vector3(20.6, P + 0.02, 7.6), 0.35)
	ponto("saida", Vector3(4.6, 0.02, 10.0), PI)
	ponto("marca", Vector3(0.0, 0.02, -200.0), PI)
	ponto("refugio", Vector3(9.2, P + 0.02, -150.0), -PI * 0.5)
	ponto("cabine", Vector3(17.0, P + 0.02, -150.0), PI * 0.5)
	ponto("fila", Vector3(-20.0, 0.02, -30.0), PI * 0.5)
	var eco := [0.92, 0.32, 0.30, 0.9]
	zona("a2", Vector3(0, 3, -75), Vector3(15, 9, 340), {"piso": "concrete", "eco": eco, "amb": "amb_tunel", "amb_db": -12.0})
	zona("a1", Vector3(0, 1.2, 0), Vector3(2.2, 2.6, 6.0), {"piso": "carpet", "eco": [0.1, 0.8, 0.02], "amb": "amb_tunel", "amb_db": -22.0, "nome": false})
	zona("a3", Vector3(9.7, 1.8, -60), Vector3(5.4, 4.0, 6.4), {"piso": "tile", "eco": [0.45, 0.4, 0.22], "amb": "amb_tunel", "amb_db": -18.0})
	zona("a4", Vector3(25, 2.4, -34), Vector3(25, 5.0, 60.6), {"piso": "metal", "eco": [0.70, 0.35, 0.26], "amb": "amb_galeria", "amb_db": -12.0})
	zona("a5", Vector3(17.4, 2.2, 4.4), Vector3(20, 4.6, 16.4), {"piso": "tile", "eco": [0.30, 0.6, 0.12], "amb": "amb_ruido", "amb_db": -22.0})
	zona("a6", Vector3(-25, 3, -118), Vector3(32, 9, 250), {"piso": "concrete", "eco": eco, "amb": "amb_tunel", "amb_db": -12.0})
	zona("a7", Vector3(12.4, 2, -150), Vector3(12, 4.4, 7), {"piso": "concrete", "eco": [0.35, 0.5, 0.18], "amb": "amb_tunel", "amb_db": -22.0})
	zona("a8", Vector3(0, 3, -160), Vector3(14, 9, 30), {"piso": "concrete", "eco": eco, "amb": "amb_tunel", "amb_db": -12.0})


func _atualizar_objetivo() -> void:
	var o := ""
	if not main.feito("fora_da_van"):
		o = "Sair da van."
	elif not main.feito("sos_ouviu"):
		o = "Achar os três passageiros. Tem um telefone tocando mais à frente."
	elif not main.feito("rever"):
		o = "Filmar o nicho vazio por cinco segundos e rever a fita (%s)." % Game.key_label("rewind", "R")
	elif not main.feito("fusivel_posto"):
		if main.feito("fusivel"):
			o = "Colocar o fusível no quadro da sala de controle."
		else:
			o = "Seguir os três pela ventilação. A fita mostra por qual ventilador eles passaram."
	elif not main.feito("energia"):
		o = "Nos doze monitores, marcar a entrada que ainda não aconteceu."
	elif not main.feito("fala_a"):
		o = "Seguir as lâmpadas até a luz do refletor. Ficar no X, olhando para ela."
	elif not main.feito("fim_do_trecho"):
		o = "Entrar no refúgio e apertar o 2."
	else:
		o = "O próximo andar ainda não foi gravado."
	main.objetivo(o)


func ao_entrar() -> void:
	main.fita.viu.connect(_viu)
	main.fita.acabou.connect(_acabou_de_rever)
	main.entrou_na_sala.connect(_entrou)
	main.vinheta(0.5)
	main.player.agacha_corpo = true
	_z_ant = main.player.global_position.z
	if not main.feito("fora_da_van"):
		sentar(OLHOS, 0.0, INCLINA)
	if main.feito("fusivel"):
		_sem_forca(false)
	if main.feito("fusivel_posto"):
		_ligar_telas(false)
	if main.feito("energia"):
		_luzes_do_controle(true)
		_descer_comporta(false)
		_apagar_tudo()
		if not main.feito("fala_a"):
			_acender_caminho(false)
	if main.feito("fala_a"):
		_luz_refugio.light_color = Color("58ff9a")
	if main.feito("porta_galeria"):
		_porta_g.mover(true)
	_cab.deixar(main.feito("fala_a"))
	mecanismos(main.fita.agora)


## Entrou numa sala: vira o ponto de volta de quem fecha o jogo aqui.
func _entrou(id: String) -> void:
	match id:
		"a3":
			main.save.d["ponto"] = "nicho"
		"a4":
			main.save.d["ponto"] = "galeria"
			if not main.feito("disse_galeria"):
				main.marcar("disse_galeria")
				main.falas(["Três ventiladores. Cada um do tamanho de uma casa.", "Eles param um de cada vez. Dá para passar agachado."])
				main.dica([Game.key_label("crouch", "CTRL"), "agachar", Game.key_label("rewind", "R"), "rever a fita"], 9.0)
		"a5":
			main.save.d["ponto"] = "controle"
		"a7":
			main.save.d["ponto"] = "refugio"
			if main.feito("fala_a") and not main.feito("disse_refugio"):
				main.marcar("disse_refugio")
				main.falas(["Uma porta no meio da rocha. E atrás dela…", "…um elevador."])


# ================================================================= quadro a quadro
func _process(delta: float) -> void:
	super(delta)
	if main == null or main.andar != self or main.trocando:
		return
	if not main.fita.rodando:
		mecanismos(main.fita.agora)
	if not main.fita.rodando and (_espelho.render_target_update_mode == SubViewport.UPDATE_ALWAYS) != sentado:
		_espelho_vivo(sentado)
	# a van treme parada: motor ligado
	var t: float = main.relogio
	var pg: Array = _partes["pingente"]
	(pg[0] as Node3D).rotation = Vector3(0.05 * sin(t * 1.9), 0, 0.09 * sin(t * 1.35 + 0.6))


func _physics_process(delta: float) -> void:
	if main == null or main.andar != self or main.trocando or main.fita.rodando:
		return
	var j: PlayerCharacter = main.player
	var p := j.global_position
	if sentado or dirigindo:
		_z_ant = p.z
		return
	_dar_a_volta(p)
	_ver_lampadas(delta, j.global_position.z)
	_ver_saloes(delta, j.global_position)
	_ver_nicho(delta, j.global_position)
	_ver_fila(j.global_position)
	_ver_refletor(j.global_position)
	ver_marca(delta)


## +85 e -235 são o mesmo lugar: ele passa de um ao outro sem perceber.
func _dar_a_volta(p: Vector3) -> void:
	if absf(p.x) > 7.0:
		_z_ant = p.z
		return
	var passo := p.z - _z_ant
	if absf(passo) < 2.0:
		_deu_volta = _deu_volta + passo if signf(passo) == signf(_deu_volta) or absf(_deu_volta) < 1.0 else passo
	if p.z > EMENDA:
		emendar(Transform3D(Basis.IDENTITY, Vector3(0, 0, EMENDA)), Transform3D(Basis.IDENTITY, Vector3(0, 0, EMENDA - VOLTA)))
	elif p.z < EMENDA - VOLTA:
		emendar(Transform3D(Basis.IDENTITY, Vector3(0, 0, EMENDA - VOLTA)), Transform3D(Basis.IDENTITY, Vector3(0, 0, EMENDA)))
	_z_ant = main.player.global_position.z
	if absf(_deu_volta) > VOLTA - 14.0 and not main.feito("deu_a_volta"):
		main.marcar("deu_a_volta")
		main.falas(["Essa é a minha van.", "Eu andei reto o tempo todo."])


## Lâmpada por onde ele passou apaga quando ele se afasta. Só volta longe, onde ele não vê.
func _ver_lampadas(delta: float, z: float) -> void:
	for i in 32:
		var l := _lamp[i]
		var d := absf(_anel(float(l["z"]), z))
		if l["on"]:
			if d < 6.0:
				l["visto"] = true
			elif l["visto"] and d > 21.0:
				l["on"] = false
				l["visto"] = false
				var em := Vector3(0, 5.6, main.player.global_position.z + _anel(float(l["z"]), z))
				var s := som3d("lampada_apaga", em, 3.0, 75.0, false, true)
				s.finished.connect(s.queue_free)
				if not main.feito("disse_lampada"):
					main.marcar("disse_lampada")
					main.legenda("Tão apagando atrás de mim. Economia.")
		elif d > 125.0 and not main.feito("energia"):
			l["on"] = true
			l["visto"] = false
		var alvo := 1.0 if l["on"] else 0.0
		if absf(float(l["v"]) - alvo) > 0.001:
			_por_lampada(i, move_toward(float(l["v"]), alvo, delta * (1.6 if alvo > 0.5 else 5.0)))
		for x: OmniLight3D in l["luzes"]:                      # sombra só na lâmpada de cima dele
			var perto := d < 8.0 and absf(x.position.z - z) < 8.0
			if x.shadow_enabled != perto:
				x.shadow_enabled = perto


func _apagar_tudo() -> void:
	for i in 32:
		_lamp[i]["on"] = false
		_lamp[i]["visto"] = false
		_por_lampada(i, 0.0)


## Da porta do controle, para trás da van, dando a volta até perto do refletor.
func _acender_caminho(cena_: bool) -> void:
	var de: float = 10.0
	if not cena_:
		de = main.player.global_position.z if absf(main.player.global_position.x) < 7.0 else 10.0
	var falta := fposmod(REFLETOR.z - 24.0 - de, VOLTA)
	for i in 32:
		var a := fposmod(float(_lamp[i]["z"]) - de + 5.0, VOLTA)
		if a > falta + 5.0:
			continue
		if cena_ and not main.pressa:
			var s := get_tree().create_timer(0.8 + a / 10.0 * 0.42, false)
			s.timeout.connect(func() -> void:
				if is_instance_valid(self) and is_inside_tree():
					_lamp[i]["on"] = true
					var p := som3d("lampada_acende", Vector3(0, 5.6, float(_lamp[i]["z"])), 2.0, 80.0, false, true)
					p.finished.connect(p.queue_free))
		else:
			_lamp[i]["on"] = true
			_por_lampada(i, 1.0)


func _ver_saloes(delta: float, p: Vector3) -> void:
	if p.x > 12.7 and p.z < -4.2:                              # quem fecha o jogo aqui volta ao salão em que estava
		if main.feito("fusivel") and p.z > float(FUNDO[2]) + 0.6:
			main.save.d["ponto"] = "fusivel"
		else:
			main.save.d["ponto"] = "galeria" if p.z < float(FUNDO[0]) + 9.0 else ("galeria_2" if p.z < float(FUNDO[1]) + 9.0 else "galeria_3")
	for s in _saloes:
		for v: Fita01Ventilador in s["ven"]:
			if v.no_duto(p) and v.parado(main.fita.agora - float(s["atraso"])) and not v.morto:
				s["atraso"] = float(s["atraso"]) + delta      # as pás esperam: ninguém é cortado ao meio
				break


func _ver_nicho(delta: float, p: Vector3) -> void:
	# o telefone chama quando ele se aproxima
	if not main.feito("sos_ouviu"):
		var d := Vector2(p.x - 11.0, _anel(-61.7, p.z)).length()
		if d < 48.0 and not _toca.playing and not dirigindo:
			_toca.play()
			if not main.feito("ouviu_tocar"):
				main.marcar("ouviu_tocar")
				main.legenda("Telefone. Tem um telefone tocando.")
		elif d > 60.0 and _toca.playing:
			_toca.stop()
		return
	if main.feito("rever"):
		return
	if _passou_em >= 0.0:
		if main.fita.agora - _passou_em > Fita01Fita.GUARDA - 2.0:
			_passou_em = -1.0
			_film_t = 0.0
			main.legenda("A câmera só guarda vinte segundos. Vou ter que filmar de novo.")
		return
	var olha := p.z > -66.0 and p.z < -54.0 and filmando(Vector3(11.3, 1.35, -59.3), 13.0, 25.0)
	if olha:
		var antes := int(_film_t)
		_film_t += delta
		if int(_film_t) != antes and int(_film_t) <= 5:
			main.hud.flash_saved("● FILMANDO O LOCAL  0:0%d" % int(_film_t))
			main.tocar("ui_tick", -22.0)
	else:
		_film_t = maxf(0.0, _film_t - delta * 1.5)
	if _film_t >= FILMAR:
		_passou_em = main.fita.agora - FILMAR - 0.7                # a câmera já apontava para lá um instante antes da conta
		main.falas(["Cinco segundos de nada."])
		main.dica([Game.key_label("rewind", "R"), "rever a fita"], 12.0)


func _ver_fila(p: Vector3) -> void:
	if _fila_apagou or main.feito("volta_tunel"):
		return
	if p.x < -3.0 and absf(p.z + 30.0) < 6.0:
		_fila_apagou = true
		main.falas(["Ei! Tem farol ali. EI!"])
		await main.esperar(0.1 if main.pressa else 1.9)
		if not is_inside_tree():
			return
		for f in _farol_fila:
			(f as Light3D).visible = false
		lote("farol_fila", false)
		main.tocar("switch", -14.0, 0.7)
		await main.esperar(0.1 if main.pressa else 1.2)
		if is_inside_tree():
			main.legenda("…Apagou.")


## O refletor acende sozinho quando ele chega perto, com a energia ligada.
func _ver_refletor(p: Vector3) -> void:
	if main.feito("energia") and not main.feito("fala_a") and not _marca["acesa"] and absf(p.x) < 7.0 and absf(_anel(REFLETOR.z, p.z)) < 46.0:
		acender_marca(true)
		main.legenda("Um refletor. De teatro.")


# ================================================================= cenas
func _olhos_do_jogador() -> Fita02Olho:
	return Fita02Olho.criar(main)


## A fita começa com a câmera no colo dele, já gravando.
func abertura() -> void:
	dirigindo = true
	var j: PlayerCharacter = main.player
	j.set_travel_lock(true)
	sentar(OLHOS, 0.0, INCLINA)
	var o := _olhos_do_jogador()
	var colo := Vector3(-0.40, 0.80, -1.22)
	o.vai(colo, 0.0)
	o.olha(Vector3(-0.60, 1.46, -1.95), 0.0)
	o.tomba(68.0, 0.0)
	o.fov(66.0, 0.0)
	o.palpebra(1.2, 0.0)
	o.folego = 1.4
	await main.esperar(0.2 if main.pressa else 2.6)                 # preto: motor e rádio
	await main.escurecer(0.0, 1.4)
	await o.espera(0.1 if main.pressa else 2.4)
	main.legenda("Hm…", 1.6)
	o.olha(Vector3(-0.52, 1.52, -1.90), 1.6)                        # a perna dele se mexe, a câmera escorrega
	o.tomba(76.0, 0.5)
	main.tocar("pano_mexe", -14.0, 0.9)
	await o.espera(0.1 if main.pressa else 2.2)
	main.legenda("Ai. Minha cabeça.", 2.2)
	o.tomba(64.0, 1.8)
	await o.espera(0.1 if main.pressa else 1.6)
	await pedir_tecla("CÂMERA — PEGAR")
	if not is_inside_tree():
		return
	main.tocar("camera_on", -8.0)
	main.ganhar("camera", true)
	o.tomba(8.0, 0.9)
	o.vai(OLHOS, 1.3)
	o.olha(Vector3(-0.45, 1.15, -8.0), 1.2)
	o.fov(j.camera.fov, 1.4)
	await o.espera(0.1 if main.pressa else 1.1)
	o.tomba(0.0, 0.8)
	main.legenda("Tá gravando. Ela sempre tá gravando.", 2.8)
	await o.espera(0.1 if main.pressa else 2.9)
	o.olha(Vector3(0.5, 0.9, -9.0), 1.4)
	main.legenda("Eu dormi no volante. Só pode.", 2.8)
	await o.espera(0.1 if main.pressa else 3.0)
	o.olha(Vector3(0.0, 1.775, -1.60), 0.7)                         # o retrovisor: os bancos de trás, vazios
	o.fov(34.0, 1.1)
	await o.espera(0.1 if main.pressa else 1.5)
	main.legenda("Dona Teodora?", 1.6)
	await o.espera(0.1 if main.pressa else 2.0)
	o.fov(j.camera.fov, 0.7)
	o.folego = 2.4
	o.vai(OLHOS + INCLINA, 0.9)
	o.olha(Vector3(0.40, 1.05, 0.55), 0.85)                         # vira para trás
	main.tocar("pano_mexe", -12.0)
	await o.espera(0.1 if main.pressa else 1.2)
	main.legenda("Ivo? …Nara?", 2.0)
	o.olha(Vector3(-0.45, 1.0, 0.55), 1.4)
	await o.espera(0.1 if main.pressa else 2.4)
	o.olha(Vector3(0.0, 0.85, 0.55), 0.9)
	main.legenda("Os cintos estão fechados.", 2.8)
	await o.espera(0.1 if main.pressa else 3.0)
	o.folego = 1.2
	o.vai(OLHOS, 0.9)
	o.olha(OLHOS + Vector3(-0.25, -0.15, -2.0), 1.0)
	main.legenda("Calma. Devem ter descido para esticar as pernas.", 3.2)
	await o.espera(0.1 if main.pressa else 1.6)
	if not is_inside_tree():
		return
	sentar(OLHOS, atan2(0.25, 2.0), INCLINA)
	j.set_pitch(-0.07)
	await get_tree().physics_frame
	j.camera.make_current()
	o.queue_free()
	dirigindo = false
	main.save.d["abertura"] = true
	main.gravar()
	_atualizar_objetivo()
	main.dica([Game.key_label("interact", "E"), "usar o que está na mira"], 7.0)


func _porta_da_van(abre: bool) -> void:
	var pm: Array = _partes["porta_m"]
	main.tocar("van_porta_abre" if abre else "van_porta_fecha", -7.0)
	create_tween().tween_property(pm[0], "rotation:y", (pm[1] as Transform3D).basis.get_euler().y - (1.15 if abre else 0.0), 0.7 if abre else 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT if abre else Tween.EASE_IN)


func sair_da_van() -> void:
	if dirigindo:
		return
	dirigindo = true
	var j: PlayerCharacter = main.player
	var o := _olhos_do_jogador()
	o.folego = 1.4
	o.olha(Vector3(-1.6, 1.0, -1.45), 0.6)
	await o.espera(0.1 if main.pressa else 0.6)
	_porta_da_van(true)
	await o.espera(0.1 if main.pressa else 0.7)
	o.vai(Vector3(-1.25, 1.30, -1.20), 0.8)
	o.tomba(-7.0, 0.5)
	await o.espera(0.1 if main.pressa else 0.6)
	main.tocar("step_concrete_2", -12.0)
	o.vai(Vector3(-2.15, 1.58, -1.45), 0.9)
	o.tomba(0.0, 0.8)
	o.olha(Vector3(-3.2, 1.7, -9.0), 1.1)
	await o.espera(0.1 if main.pressa else 0.9)
	soltar_corpo()
	j.global_position.y = 0.02
	await o.entrega(0.6)
	if not is_inside_tree():
		return
	j.set_travel_lock(false)
	_porta_da_van(false)
	dirigindo = false
	if not main.feito("fora_da_van"):
		main.marcar("fora_da_van")
		main.save.d["ponto"] = "pista"
		main.gravar()
		main.falas(["Gente? Alguém?", "…Não tem entrada. Não tem saída. Só lâmpada."])
	_atualizar_objetivo()


func entrar_na_van() -> void:
	if dirigindo or main.trocando:
		return
	dirigindo = true
	main.player.set_travel_lock(true)
	main.tocar("van_porta_abre", -9.0)
	await main.escurecer(1.0, 0.3)
	sentar(OLHOS, 0.0, INCLINA)
	main.tocar("van_porta_fecha", -8.0)
	await main.esperar(0.1 if main.pressa else 0.4)
	dirigindo = false
	await main.escurecer(0.0, 0.5)


## A primeira marca. Ele repete a frase que disse aos três; na comporta, a sombra dele faz o resto.
func _cena_da_marca() -> void:
	dirigindo = true
	var j: PlayerCharacter = main.player
	j.set_travel_lock(true)
	main.hud.set_prompt("")
	var o := _olhos_do_jogador()
	var cabeca := MARCA + Vector3(0, 1.58, 0)
	o.vai(cabeca, 0.8)
	o.olha(REFLETOR + Vector3(0, 2.4, 0), 0.8)
	_chamar_sombras()
	create_tween().tween_property(_luz_sombra, "light_energy", 9.0, 0.1 if main.pressa else 1.6)
	await o.espera(0.1 if main.pressa else 1.6)
	main.tocar("claquete", -4.0)
	await o.espera(0.1 if main.pressa else 0.9)
	main.tocar("voz_da_marca", -3.0)
	main.legenda("Tomada quarenta.", 3.0, "ALGUÉM")
	o.folego = 2.2
	await o.espera(0.1 if main.pressa else 2.6)
	# a mão vira a câmera para o rosto dele: o que ela pega é a comporta atrás, e a sombra
	o.folego = 0.8
	o.vai(cabeca + Vector3(0.55, 0.05, -0.75), 1.5)
	o.olha(Vector3(-0.4, 2.4, COMPORTA), 1.7)
	o.tomba(-4.0, 1.4)
	main.trilha.cena("mus_tensao")
	await o.espera(0.1 if main.pressa else 1.7)
	main.legenda("Oi, gente! Aqui é o Carlito, da Expedição Camaleão!", 3.4)
	_sombra_faz(0, "acena")
	await o.espera(0.1 if main.pressa else 3.6)
	_sombra_faz(0, "solto")
	main.legenda(FALA, 4.4)
	await o.espera(0.1 if main.pressa else 2.2)
	for i in [1, 2, 3]:                                             # três sombras chegam por trás da dele
		_sombras[i].visible = true
	o.fov(46.0, 3.4)
	o.olha(Vector3(-0.4, 2.7, COMPORTA), 2.0)
	await o.espera(0.1 if main.pressa else 2.8)
	for i in [1, 2, 3]:                                             # e viram o rosto para ele
		create_tween().tween_property(_sombras[i], "rotation:y", _sombras[i].rotation.y + [0.0, 0.9, -0.2, -0.95][i], 1.3).set_trans(Tween.TRANS_SINE)
	await o.espera(0.1 if main.pressa else 2.2)
	main.legenda("…Por que eu falei isso?", 2.8)
	await o.espera(0.1 if main.pressa else 2.6)
	_sombra_faz(0, "acena")                                         # ele parou. A sombra, não
	await o.espera(0.1 if main.pressa else 1.8)
	main.legenda("Eu não tô acenando.", 2.4)
	await o.espera(0.1 if main.pressa else 2.2)
	acender_marca(false)
	_luz_sombra.light_energy = 0.0
	main.tocar("refletor_desliga", -4.0)
	for s in _sombras:
		s.queue_free()
	_sombras.clear()
	o.folego = 2.6
	await o.espera(0.1 if main.pressa else 1.4)
	if not is_inside_tree():
		return
	o.fov(j.camera.fov, 0.8)
	o.vai(cabeca, 0.8)
	o.tomba(0.0, 0.8)
	o.olha(Vector3(6.5, 2.0, -150.6), 1.2)                          # a luz verde sobre a porta
	_luz_refugio.light_color = Color("58ff9a")
	_luz_refugio.light_energy = 1.3
	main.tocar("acerto", -12.0)
	await o.espera(0.1 if main.pressa else 1.3)
	main.marcar("fala_a")
	main.save.d["ponto"] = "marca"
	main.gravar()
	await o.entrega(0.6)
	j.set_travel_lock(false)
	dirigindo = false
	main.legenda("Abriu alguma coisa ali.", 2.6)
	_cab.mover(true)
	_atualizar_objetivo()


## Corpos que só existem como sombra: a dele, de casaco e com a câmera na mão, e as três dos passageiros.
func _chamar_sombras() -> void:
	for q: Array in [["estatua_3", Vector3(-0.25, 0, -159.3), 0.93, 0.0], ["professora", Vector3(-1.05, 0, -158.0), 0.885, 0.35], ["jerico", Vector3(0.05, 0, -157.4), 0.965, 0.0], ["exp3", Vector3(0.85, 0, -158.1), 0.915, -0.35]]:
		var pai := Node3D.new()
		pai.position = q[1]
		pai.rotation.y = PI + float(q[3])                            # de frente para a luz, como ele
		add_child(pai)
		var n := cena("cri_" + str(q[0])).instantiate() as Node3D
		n.scale = Vector3.ONE * float(q[2])
		pai.add_child(n)
		for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		var ap := n.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if _sombras.is_empty():
			_emprestar(ap, "aurora", "acena")
			_emprestar(ap, "jerico", "parado", "solto")
			for es: Skeleton3D in n.find_children("*", "Skeleton3D", true, false):
				if es.find_bone("mao_E") >= 0:
					var b := BoneAttachment3D.new()
					b.bone_name = "mao_E"
					es.add_child(b)
					var c := MeshInstance3D.new()
					var bx := BoxMesh.new()
					bx.size = Vector3(0.10, 0.12, 0.24)
					c.mesh = bx
					c.position = Vector3(0, 0.12, 0.05)
					c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
					b.add_child(c)
		if ap != null:
			ap.play("solto" if ap.has_animation("solto") else "parado")
		pai.visible = _sombras.is_empty()
		_sombras.append(pai)


func _sombra_faz(i: int, gesto: String) -> void:
	var ap := _sombras[i].find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap != null and ap.has_animation(gesto):
		ap.play(gesto, 0.35)


## Subiu: por enquanto a fita nova acaba aqui.
func chegou_viagem(_cena: int) -> void:
	main.save.d["ponto"] = "cabine"
	main.marcar("fim_do_trecho")
	_atualizar_objetivo()
	main.gravar()
	if main.robo:
		main.player.set_travel_lock(false)
		return
	main.legenda("Dois.", 1.8)
	await main.esperar(2.2)
	await main.escurecer(1.0, 0.8)
	main._letreiro("2 · Aeroporto de madrugada", "Este trecho da fita ainda não foi gravado.")
	await main.esperar(5.0)
	main.sair()


# ================================================================= teste
func _filme_marca() -> void:
	main.player.teleport(MARCA + Vector3(0, 0.02, 0), 0.0)
	acender_marca(true, false)
	await main.esperar(0.6)
	await _cena_da_marca()


## Filma o nicho vazio como gente (a mão não para) e revê.
func _filme_rever() -> void:
	main.player.teleport(Vector3(4.6, 0.02, -60.6), -1.46)
	for i in 60 * 9:
		if _passou_em >= 0.0:
			break
		main.player._target_yaw = -1.46 + 0.05 * sin(i * 0.021)
		await get_tree().physics_frame
	await main.esperar(0.6)
	await main.fita.tocar()


func _filme_doze() -> void:
	main.player.teleport(Vector3(18.6, P + 0.02, 5.4), 0.0)
	await main.esperar(0.4)
	_escolher_monitor(_monitor_de_hoje())
	await main.esperar(17.0)


## Anda como gente, olha para trás, liga a visão noturna.
func _filme_andar() -> void:
	var j: PlayerCharacter = main.player
	j.teleport(Vector3(-1.2, 0.02, -72.0), 0.0)
	Input.action_press("move_forward")
	await main.esperar(15.0)
	Input.action_release("move_forward")
	j._target_yaw = PI - 0.1
	await main.esperar(5.0)
	var ev := InputEventAction.new()
	ev.action = "night_vision"
	ev.pressed = true
	Input.parse_input_event(ev)
	await main.esperar(3.0)
	j._target_yaw = 0.2
	await main.esperar(2.0)


func _filme_cabine() -> void:
	var j: PlayerCharacter = main.player
	main.respostas.append(4)
	j.teleport(Vector3(17.2, P + 0.02, -150.0), -PI * 0.5)
	await main.esperar(2.0)
	j._target_yaw = PI * 0.5
	await main.esperar(1.6)
	_cab.viajar()
	await main.esperar(22.0)


func _filme_van() -> void:
	sentar(OLHOS, 0.0, INCLINA)
	for q: Array in [[0.0, -0.05, 1.2], [PI, -0.28, 2.6], [0.0, -0.05, 1.0]]:
		main.player._target_yaw = q[0]
		main.player._target_pitch = q[1]
		await main.esperar(q[2])
	await main.fita.tocar()


func _encher() -> void:
	var d: Dictionary = main.save.d
	d["itens"] = ["camera", "fusivel"]
	d["quintal"] = [4, 10]
	d["salas"] = ["a1", "a2", "a3", "a4"]
	main.marcar("camera")
	_atualizar_objetivo()
	main.anotar("etiqueta", "A fita que está na câmera é a do quintal. 135 minutos. Não gravar por cima.")
	main.anotar("sos", "O telefone do SOS não tem fio e tocou. A Central mandou filmar o nicho por cinco segundos e rever a fita.")
	main.anotar("rever", "A fita vê o que eu não vejo. Três pessoas passaram por mim e entraram na ventilação. A última olhou para a câmera.")


func _ver_apagar() -> void:
	_encher()
	main.gravar_por_cima()


func _ver_confirma() -> void:
	_ver_apagar()
	await main.esperar(0.3)
	var c: Node = main.janelas.find_child("apagar", true, false)
	c.call("_mostrar", 6)
	c.call("_escolher", 6)


func _ver_menu(aba := "mochila") -> void:
	_encher()
	main.caderno.abrir(aba)


func _ver_notas() -> void:
	_ver_menu("diario")


func _ver_quintal() -> void:
	_ver_menu("quintal")


func _ver_mapa() -> void:
	_ver_menu("mapa")


func _ver_pausa() -> void:
	_encher()
	main.pausa.open()


func vistas() -> Array:
	return [
		["van_dentro", OLHOS - Vector3(0, 1.58, 0), 0.0, -6.0], ["van_bancos", OLHOS + INCLINA - Vector3(0, 1.58, 0), 180.0, -16.0], ["van_painel", OLHOS - Vector3(0, 1.58, 0), -32.0, -24.0],
		["van_fora", Vector3(-3.4, 0, -6.2), 208.0, -4.0], ["van_tras", Vector3(2.6, 0, 12.0), 12.0, -8.0], ["pista", Vector3(-1.6, 0, -9.0), 2.0, 1.0], ["freada", Vector3(0.4, 0, 38.0), 0.0, -14.0], ["freada_2", Vector3(0.3, 0, 23.0), 0.0, -20.0],
		["retorno", Vector3(-4.6, 0, -29.6), 90.0, 0.0], ["fila", Vector3(-26.0, 0, -31.0), 18.0, -3.0], ["sos_longe", Vector3(1.0, 0, -42.0), -24.0, 2.0], ["nicho", Vector3(5.6, 0, -59.4), -96.0, -4.0],
		["galeria_1", Vector3(14.6, P, -62.6), -132.0, 0.0], ["vent_perto", Vector3(33, P, -58.4), 180.0, 6.0], ["cela_39", Vector3(17, P, -51.6), 180.0, 0.0], ["galeria_2", Vector3(35.4, P, -42.6), 128.0, 2.0],
		["quadro_g", Vector3(24.2, P, -8.4), 100.0, -4.0], ["controle", Vector3(21.6, P, 9.6), 24.0, -4.0], ["monitores", Vector3(18.6, P, 5.5), 0.0, 3.0], ["controle_fundo", Vector3(17.6, P, 3.8), 196.0, -2.0],
		["comporta", Vector3(-1.4, 0, -176.0), 176.0, 2.0], ["marca", Vector3(0.0, 0, -157.4), 0.0, -8.0], ["refugio", Vector3(9.0, P, -151.8), -106.0, 0.0], ["cabine", Vector3(17.6, P, -150.0), 90.0, 3.0], ["cabine_porta", Vector3(13.4, P, -150.0), -90.0, 0.0],
		["cab_esq", Vector3(17.2, P, -150.0), 0.0, -4.0], ["cab_dir", Vector3(17.2, P, -150.0), 180.0, -4.0], ["cab_fundo", Vector3(16.8, P, -150.0), -90.0, -4.0],
		["x_chega", Vector3(0.9, 0, -170.4), 176.0, -8.0], ["x_longe", Vector3(0.7, 0, -165.0), 174.0, -14.0], ["x_perto", Vector3(0.4, 0, -162.2), 170.0, -32.0],
	]


func _olhar_para(p_: Vector3) -> void:
	var j: PlayerCharacter = main.player
	for i in 3:                                              # sentado, a cabeça se inclina quando vira: mira de novo
		var d := p_ - j.camera.global_position
		var yaw := atan2(-d.x, -d.z)
		j.rotation.y = yaw
		j._target_yaw = yaw
		j.set_pitch(atan2(d.y, Vector2(d.x, d.z).length()))
		if not sentado:
			break
		await get_tree().process_frame
		await get_tree().process_frame


func _quadros(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


## Sentado, o robô mira e aperta E como o jogador.
func _robo_sentado(trecho: String) -> bool:
	for a: Area3D in find_children("*", "Area3D", true, false):
		if a.has_meta("interaction") and a.collision_layer == 4 and str((a.get_meta("interaction") as Dictionary)["prompt"]).begins_with(trecho):
			await _olhar_para(a.global_position)
			await _quadros(6)
			await get_tree().process_frame
			await get_tree().process_frame
			if _na_mira != a:
				print("[ROBO] FAIL sentado: a mira em %s achou %s" % [trecho, (_na_mira.get_meta("interaction") as Dictionary)["prompt"] if _na_mira != null else "nada"])
				return false
			Input.action_press("interact")
			var ev := InputEventAction.new()
			ev.action = "interact"
			ev.pressed = true
			Input.parse_input_event(ev)
			await _quadros(3)
			Input.action_release("interact")
			await _quadros(6)
			return true
	print("[ROBO] FAIL sentado: não achei ", trecho)
	return false


func _esperar_pas(h: int, c: int) -> void:
	var v: Fita01Ventilador = _saloes[h]["ven"][c]
	for i in 60 * 60:
		var u := v._u(main.fita.agora - float(_saloes[h]["atraso"]))
		if v.morto or u > 0.95 and u < 1.5:
			return
		await get_tree().physics_frame


func _robo_rever() -> void:
	var ev := InputEventAction.new()
	ev.action = "rewind"
	ev.pressed = true
	Input.parse_input_event(ev)
	for i in 30:                                             # acelerado, cabem vários passos de física num quadro só
		await get_tree().process_frame
		if main.fita.rodando:
			break
	var foi: bool = main.fita.rodando
	while main.fita.rodando:
		await get_tree().process_frame
	await get_tree().process_frame
	await _quadros(4)
	print("[REVER] tocou=%s guardado=%.1f vistos=%s" % [foi, main.fita.guardado(), main.fita.vistos])


## De frente para a mesa, quantos dos doze monitores a mira alcança?
var _ao_alcance := 0
func _robo_mirar_monitores() -> void:
	_ao_alcance = 0
	for a in _areas_tela:
		_olhar_para(a.global_position)
		await _quadros(5)
		if main.player.get("_focus_area") == a:
			_ao_alcance += 1
		else:
			print("[ROBO-DBG] monitor fora da mira: ", (a.get_meta("interaction") as Dictionary)["prompt"])


func _robo_monitor(n: int) -> void:
	_olhar_para(_areas_tela[n].global_position)
	await _quadros(6)
	if main.player.get("_focus_area") == _areas_tela[n]:
		main.player.call("_try_interact")
	await _quadros(6)


func _passar(h: int, c: int, volta := false) -> Array:
	var x: float = COLUNA[c]
	var z: float = FUNDO[h]
	var s := -1.0 if volta else 1.0
	return [["ir", Vector3(x, P, z - s * 2.3)], ["fazer", _esperar_pas.bind(h, c)], ["agachar", true], ["reto", [Vector3(x, P, z - s * 1.0), Vector3(x, P, z + s * 2.0)], 0.35], ["agachar", false]]


func roteiro() -> Array:
	var l := [
		["fazer", abertura],
		["conferir", "acordou com a câmera na mão, sentado", func() -> bool: return main.feito("camera") and sentado and main.player.global_position.distance_to(_assento) < 0.05],
		["fazer", func() -> void:
			await _robo_sentado("ADESIVO")
			await _robo_sentado("CAIXA DA FITA")
			await _robo_sentado("BANCOS")
			await _quadros(100)
			await _robo_rever()],
		["conferir", "a fita mostra os três sentados na van", func() -> bool: return main.feito("viu_na_van")],
		["fazer", func() -> void: await _robo_sentado("PORTA")],
		["esperar", func() -> bool: return main.feito("fora_da_van") and not dirigindo, 12.0, "sair da van"],
		["usar", "FREADA"],
		["ir", Vector3(-5.6, 0, -30.0)],
		["esperar", func() -> bool: return not (_farol_fila[0] as Light3D).visible, 8.0, "os faróis da fila se apagam"],
		["usar", "GRADE"],
		["ir", Vector3(5.0, 0, -50.0)],
		["conferir", "a lâmpada da van já se apagou atrás dele", func() -> bool: return not _lamp[23]["on"]],
		["conferir", "o telefone chama", func() -> bool: return _toca.playing],
		["ir", Vector3(9.0, P, -60.0)],
		["usar", "PORTA DA VENTILAÇÃO"],
		["conferir", "sem rever, a ventilação não abre", func() -> bool: return not _porta_g.aberta],
		["usar", "TELEFONE DO SOS"],
		["esperar", func() -> bool: return main.feito("sos_ouviu") and not dirigindo, 6.0, "a Central atende"],
		["ir", Vector3(4.6, 0, -60.4)],
		["fazer", func() -> void:
			_olhar_para(Vector3(11.3, 1.35, -59.3))
			for i in 60 * 14:
				if _passou_em >= 0.0:
					break
				await get_tree().physics_frame],
		["conferir", "cinco segundos de nicho vazio valem", func() -> bool: return _passou_em >= 0.0],
		["fazer", _robo_rever],
		["conferir", "a fita mostrou os três e a porta abriu", func() -> bool: return main.feito("rever") and _porta_g.aberta],
		["ir", Vector3(14.6, P, -59.2)],
	]
	l.append_array(_passar(0, 1))                                   # a cela errada: entra, olha e sai
	l.append_array([["usar", "FITAS"], ["conferir", "a cela errada não tem saída", func() -> bool: return main.player.global_position.z < -44.0]])
	l.append_array(_passar(0, 1, true))
	l.append_array([["ir", Vector3(24.0, P, -61.0)], ["fazer", func() -> void:
		_olhar_para(Vector3(33.0, 1.4, -54.0))
		await _quadros(60 * 17)
		await _robo_rever()], ["conferir", "a fita mostra por qual ventilador eles foram", func() -> bool: return main.feito("salao_1")]])
	for h in 3:
		l.append_array(_passar(h, CERTO[h]))
	l.append_array([
		["usar", "QUADRO DE FORÇA — ABRIR"],
		["usar", "FUSÍVEL"],
		["item", "fusivel"],
		["conferir", "sem fusível os ventiladores morrem", func() -> bool: return (_saloes[0]["ven"][0] as Fita01Ventilador).morto],
		["recarregar"],
		["conferir", "o fusível continua na bolsa", func() -> bool: return main.tem("fusivel")],
		["ir", Vector3(25.0, P, -5.6)],
		["abrir", "PORTA DO CONTROLE"],
		["ir", Vector3(20.6, P, 8.2)],
		["usar", "SAÍDA PARA A PISTA"],
		["conferir", "sem energia a saída não abre", func() -> bool: return not _porta_c.aberta],
		["usar", "QUADRO DE FORÇA — COLOCAR"],
		["esperar", func() -> bool: return main.feito("fusivel_posto") and _selos[11].visible, 10.0, "os doze monitores ligam"],
		["usar", "ORDEM DE SERVIÇO"],
		["ir", Vector3(18.6, P, 4.95)],
		["fazer", _robo_mirar_monitores],
		["conferir", "de frente para a mesa, os doze monitores estão ao alcance", func() -> bool: return _ao_alcance == 12],
		["fazer", func() -> void: await _robo_monitor(posmod(_monitor_de_hoje() + 5, 12))],
		["conferir", "monitor errado não liga nada", func() -> bool: return not main.feito("energia")],
		["conferir", "e ele diz que nessa já entrou", func() -> bool: return int(main.valor("errou_monitor", 0)) == 1],
		["fazer", func() -> void: await _robo_monitor(_monitor_de_hoje())],
		["esperar", func() -> bool: return main.feito("energia") and not dirigindo, 20.0, "as doze vans entram e a energia volta"],
		["recarregar"],
		["conferir", "a comporta ficou descida", func() -> bool: return _comp[0].visible and not _comp_forma.disabled],
		["abrir", "SAÍDA PARA A PISTA"],
		["ir", Vector3(4.4, 0, 10.0)],
		["conferir", "as lâmpadas apontam para trás da van", func() -> bool: return _lamp[26]["on"] and not _lamp[20]["on"]],
		["ir", Vector3(0, 0, 78.0)],
		["emenda", Vector3(0, 0, 100.0)],
		["conferir", "a volta do anel o leva a -235", func() -> bool: return main.player.global_position.z < -200.0],
		["ir", Vector3(2.4, 0, -186.0)],
		["conferir", "o refletor acendeu sozinho", func() -> bool: return _marca["acesa"]],
		["ir", Vector3(2.4, 0, -168.0)],
		["reto", [MARCA], 0.30],
		["fazer", func() -> void: _olhar_para(REFLETOR + Vector3(0, 2.4, 0))],
		["esperar", func() -> bool: return main.feito("fala_a") and not dirigindo, 60.0, "a fala na marca"],
		["recarregar"],
		["abrir", "REFÚGIO DE PEDESTRES"],
		["ir", Vector3(14.6, P, -150.0)],
		["reto", [Vector3(15.2, P, -150.0), Vector3(17.1, P, -150.0)], 0.3],
		["fazer", func() -> void:
			_olhar_para(Vector3(16.4, 1.7, -150.2))
			await _quadros(100)
			await _robo_rever()],
		["conferir", "a fita mostra os três na cabine", func() -> bool: return main.feito("viu_na_cabine")],
		["responder", 4],
		["usar", "BOTÃO 2"],
		["esperar", func() -> bool: return main.feito("fim_do_trecho"), 40.0, "a viagem"],
		["conferir", "a cadeira quebrada foi gravada por cima", func() -> bool: return main._apagada(4) and main.cenas_vivas().size() == 14],
	])
	return l
