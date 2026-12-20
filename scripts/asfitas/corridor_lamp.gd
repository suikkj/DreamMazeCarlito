extends Node
## Lâmpada pendurada do corredor — o corpo oscila de leve; o FEIXE e a LUZ ficam parados.
##
## Pedido do autor (20/12/2026): "A luz do corredor se mexe muito para a pouca luz que vem
## da lampada". O que havia antes: um tween girava o holder do GLB `mrf_an_swinging_lamp`
## ±2° em 3,6 s com o pivô no CHÃO do cone (a origem do holder fica em y = 0,23 m): o topo
## da lâmpada varria ±10 cm na laje (parecia descolar do teto) e o cone/halo `fx_*`, que
## são superfícies da MESMA malha, varriam o corredor junto; como a cúpula projeta sombra,
## as poças de luz nas paredes e no chão também varriam.
##
## O que este script faz (chamado por WorldBuilder._build_corridor):
##  - separa as superfícies `fx_*` (cone + halo, já com os materiais `fx_soft_*` suaves do
##    AssetLibrary) da malha da lâmpada e as põe num nó próprio, filho do mundo, PARADO
##    sob a lâmpada — o feixe não acompanha mais o balanço;
##  - só o CORPO (malha sólida, com a cúpula que projeta sombra) oscila: dois senos de
##    períodos diferentes (6,3 s e 9,7 s) no eixo Z e um terceiro (8,3 s) no eixo X, para
##    não ser um pêndulo plano perfeito; resultante ≤ 0,30° (antes: ±2°);
##  - a OmniLight (em h−1,05) passa a ser filha do corpo, no PIVÔ do balanço (o soquete):
##    a luz não anda nem 1 mm e a cúpula gira em volta dela, então as poças de luz, os
##    brilhos no chão molhado e o padrão de sombra ficam praticamente parados — o topo do
##    cabo desliza ~5 mm para cada lado (medido: 1,0 cm de ponta a ponta; antes o topo
##    varria ±10 cm, 20,6 cm de ponta a ponta). A intensidade da
##    luz fica constante (sem flicker): o que se mexe é só o corpo, de leve.
## Sem `class_name` de propósito: o WorldBuilder chama por preload (evita mexer no cache de
## classes global e no arquivo disputado além das poucas linhas da lâmpada).

const SWAY_Z_DEG := 0.24      # amplitude do eixo Z (graus)
const SWAY_X_DEG := 0.18      # amplitude do eixo X (graus); resultante ≤ 0,30°
const T_Z1 := 6.3             # s
const T_Z2 := 9.7             # s
const T_X := 8.3              # s
const FX_NODE_NAME := "corredor_lamp_fx"

var body: Node3D
var light: OmniLight3D
var _t := 0.0
var _rest := Transform3D.IDENTITY   # transform do corpo no repouso (holder)
var _pivot := Vector3.ZERO          # pivô do balanço, em coordenadas do corpo (= posição da luz)
var _pivot_ok := false


## Monta o feixe fixo e devolve o animador (já filho de `holder`).
## `holder` = holder de AssetLibrary.place (nomeado "corredor_swinging_lamp" pelo WorldBuilder);
## `light` = OmniLight3D da lâmpada (filha do mundo, em h−1,05).
static func setup(world: Node3D, holder: Node3D, light: OmniLight3D) -> Node:
	var driver = new()
	driver.name = "corredor_lamp_sway"
	driver.light = light
	var body: Node3D = _split_fx(world, holder)
	driver.body = body
	if light != null and body != null:
		# A luz vira filha do corpo, mas no PIVÔ do balanço: cúpula gira em volta dela.
		var light_in_world: Vector3 = light.position if light.get_parent() == world else light.global_position
		var body_in_world: Transform3D = _transform_to(body, world)
		light.get_parent().remove_child(light)
		body.add_child(light)
		light.position = body_in_world.affine_inverse() * light_in_world
		# o balanço passa a girar em torno da LUZ (o soquete): ela fica parada no mundo
		driver._pivot = light.position
		driver._rest = body.transform
		driver._pivot_ok = true
	holder.add_child(driver)
	return driver


## Tira as superfícies `fx_*` da malha da lâmpada (o corpo fica só com as sólidas) e devolve
## a instância GLB dentro do holder (o corpo que gira em volta do soquete).
static func _split_fx(world: Node3D, holder: Node3D) -> Node3D:
	var body: Node3D = null
	if holder != null and holder.get_child_count() > 0:
		body = holder.get_child(0) as Node3D
	var mesh_node: MeshInstance3D = null
	for n in holder.find_children("*", "MeshInstance3D", true, false):
		mesh_node = n as MeshInstance3D
		break
	if mesh_node == null or mesh_node.mesh == null or world == null or not (mesh_node.mesh is ArrayMesh):
		return body
	var src := mesh_node.mesh as ArrayMesh
	if src.get_surface_count() <= 1:
		return body
	var solid := ArrayMesh.new()
	var fx := ArrayMesh.new()
	var fx_mats: Array = []
	var k := 0
	for i in src.get_surface_count():
		var mat: Material = mesh_node.get_active_material(i)
		var nm := "" if mat == null else mat.resource_name
		if nm.begins_with("fx_"):
			fx.add_surface_from_arrays(src.surface_get_primitive_type(i), src.surface_get_arrays(i))
			fx_mats.append(mat)
		else:
			solid.add_surface_from_arrays(src.surface_get_primitive_type(i), src.surface_get_arrays(i))
			if mat != null:
				mesh_node.set_surface_override_material(k, mat)
			k += 1
	if fx.get_surface_count() == 0:
		return body
	mesh_node.mesh = solid
	var fxn := MeshInstance3D.new()
	fxn.name = FX_NODE_NAME
	fxn.mesh = fx
	for j in fx_mats.size():
		fxn.set_surface_override_material(j, fx_mats[j])
	fxn.transform = _transform_to(mesh_node, world)
	world.add_child(fxn)
	return body


## Transformação de `node` em relação a `ancestor` (soma dos transforms locais até ele).
static func _transform_to(node: Node3D, ancestor: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n: Node = node
	while n != null and n != ancestor:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


func _process(delta: float) -> void:
	_t += delta
	if body != null and is_instance_valid(body):
		var rz := deg_to_rad(SWAY_Z_DEG) * (0.72 * sin(TAU * _t / T_Z1) + 0.28 * sin(TAU * _t / T_Z2 + 1.1))
		var rx := deg_to_rad(SWAY_X_DEG) * sin(TAU * _t / T_X + 0.4)
		var b := Basis.from_euler(Vector3(rx, 0.0, rz))
		if _pivot_ok:
			# rotação em volta de um ponto (o soquete/luz), não da origem do corpo
			var piv: Vector3 = _rest * _pivot
			body.transform = Transform3D(b, piv - b * piv) * _rest
		else:
			body.rotation = Vector3(rx, body.rotation.y, rz)
