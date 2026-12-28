class_name Fita02Dados
extends RefCounted
## Fita 02 (Oribela): leitura das fontes únicas em data/fita02/.
##   imagens.json      catálogo das imagens base do Setor 05 (tools/fita02/importar_setor05.py)
##   salas.json        salas, travas e caminhos (tools/fita02/fluxo.py)
##   plantas_502.json  paredes reais das 13 folhas do RAM-502 (bits do MazeGen: N1 E2 S4 W8)

const DIR := "res://data/fita02/"

static var fita := "fita02"              # de quem são as salas e os itens: "fita01" usa data/fita01/. Modelos e camadas são de todas
static var _cache := {}


static func _json(nome: String) -> Dictionary:
	var arq := DIR + nome
	if fita != "fita02" and nome in ["salas.json", "itens.json"]:
		arq = "res://data/%s/%s" % [fita, nome]
	if not _cache.has(arq):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(arq))
		if not v is Dictionary:
			push_error("[FITA02] %s ausente ou inválido" % arq)
			return {}
		_cache[arq] = v
	return _cache[arq]


static func imagens(pacote := "") -> Array:
	var todas: Array = _json("imagens.json").get("itens", [])
	if pacote == "":
		return todas
	return todas.filter(func(i: Dictionary) -> bool: return str(i["pacote"]) == pacote)


static func salas() -> Dictionary:
	return _json("salas.json")


static func plantas() -> Dictionary:
	return _json("plantas_502.json")


## Catálogo de modelos 3D (tools/fita02/catalogo.gd): nome -> {path, tam, tris, grupo}
static func modelos() -> Dictionary:
	return _json("modelos.json") if FileAccess.file_exists(DIR + "modelos.json") else {}


## Partes de um mesmo modelo que dividem um plano: modelo -> {malha -> {superfície -> quantas camadas ela sobe}}. Feito pelo camadas.py.
static func camadas() -> Dictionary:
	return _json("camadas.json") if FileAccess.file_exists(DIR + "camadas.json") else {}


## Textos do diário do Setor 05: "RAM-501" -> {titulo, texto}
static func diario() -> Dictionary:
	return _json("diario_setor05.json")


static func itens() -> Dictionary:
	return _json("itens.json")


static func item(id: String) -> Dictionary:
	return itens().get(id, {})


static func sala(id: String) -> Dictionary:
	var guarda := "#salas_" + fita             # as duas fitas podem abrir na mesma sessão
	if not _cache.has(guarda):
		var m := {}
		for s: Dictionary in salas()["salas"]:
			m[s["id"]] = s
		_cache[guarda] = m
	return _cache[guarda].get(id, {})


static func escada(codigo: String) -> Dictionary:
	for e: Dictionary in salas()["escadas"]:
		if e["codigo"] == codigo:
			return e
	return {}


## Tamanho em metros da imagem no mundo, respeitando a proporção do arquivo.
static func tamanho(item: Dictionary) -> Vector2:
	var px: Array = item["px"]
	var h := float(item["altura_m"])
	return Vector2(h * float(px[0]) / float(px[1]), h)


## Folha/placa pronta para o mundo: fosca, sem brilho próprio, com mipmaps.
static func quadro(item: Dictionary) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = str(item["id"]).replace(".", "_")
	var qm := QuadMesh.new()
	qm.size = tamanho(item)
	mi.mesh = qm
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(str(item["path"]))
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mi.material_override = m
	return mi
