@tool
extends EditorScenePostImport
## Os 335 .glb do PSX Labs Pack são importados com as texturas descartadas e pedem um script neste caminho exato
## (gravado em cada .glb.import): o pacote esperava morar em res://psx_kit e res://psx_labs, mas aqui ele fica em
## assets_sourced/. Sem este arquivo os modelos entram no jogo inteiros brancos.
## Cada material lb_* recebe de volta a textura de mesmo nome; o resto (cor de vértice, brilho, filtro) já vem do glTF.
## As placas do pacote são em inglês e têm a marca dele: se existir psx_<material>_<modelo>.png ou psx_<material>.png nossa
## (tools/fita02/gerar_placas_psx.py), ela entra no lugar.

const PASTA := "res://assets_sourced/isberg_labs/psx_labs_pack/PSX_Labs_Pack/psx_labs/textures/"
const NOSSAS := "res://assets/fita02/tex/psx_%s.png"
const VIDRO: Array[String] = ["lb_int_tankglass", "lb_int_frost", "lb_int_glass"]


func _post_import(cena: Node) -> Object:
	var lista := cena.find_children("*", "MeshInstance3D", true, false)
	lista.append(cena)
	for n: Node in lista:
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			_vestir(mi.mesh.surface_get_material(i) as BaseMaterial3D)
	return cena


func _vestir(m: BaseMaterial3D) -> void:
	if m == null:
		return
	var nome := m.resource_name.get_slice(".", 0)
	var arq := PASTA + nome + ".png"
	for q: String in [nome, nome + "_" + get_source_file().get_file().get_basename()]:
		if ResourceLoader.exists(NOSSAS % q):
			arq = NOSSAS % q
	if not ResourceLoader.exists(arq):
		push_warning("psx_post_import: sem textura para o material " + nome)
		return
	var t := load(arq) as Texture2D
	m.albedo_texture = t
	if m.emission_enabled and m.emission == Color.BLACK:      # o brilho vinha da própria textura
		m.emission_texture = t
	if m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and not nome in VIDRO:      # grade, folha e mancha: recorte, não mistura
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.5
