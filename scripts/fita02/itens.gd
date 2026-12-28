class_name Fita02Itens
extends RefCounted
## Objeto 3D de cada item de data/fita02/itens.json: o mesmo no mundo, na mão e no caderno.
## Campos: nome, texto, modelo (catálogo) ou imagem (papel), alt (altura em m), giro (graus, no caderno).


static func visual(id: String) -> Node3D:
	var it := Fita02Dados.item(id)
	var pai := Node3D.new()
	pai.name = "Item_" + id
	var m := str(it.get("modelo", ""))
	var c: PackedScene = Fita02Andar.cena(m) if m != "" else null
	if c != null:
		var n := c.instantiate() as Node3D
		pai.add_child(n)
		var cx := Fita02Andar.caixa_de(n)
		var esc := float(it["alt"]) / maxf(cx.size.y, 0.001) if it.has("alt") else 1.0
		n.scale *= esc
		n.position = n.position * esc - Vector3(cx.get_center().x, cx.position.y, cx.get_center().z) * esc
		return pai
	# papel: folha fina com a imagem na frente
	var larg := 0.21
	var alt := 0.297
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	var mat := StandardMaterial3D.new()
	mat.roughness = 0.95
	mat.albedo_color = Color("e4dac2")
	if it.has("imagem"):
		var t: Texture2D = load(it["imagem"])
		mat.albedo_texture = t
		mat.albedo_color = Color.WHITE
		alt = float(it.get("alt", 0.26))
		larg = alt * t.get_width() / t.get_height()
	b.size = Vector3(larg, alt, 0.002)
	mi.mesh = b
	mi.material_override = Fita02Andar.liso(Color("d9cfb6"), 0.95)
	mi.position.y = alt * 0.5
	pai.add_child(mi)
	var f := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(larg, alt)
	f.mesh = q
	f.material_override = mat
	f.position = Vector3(0, alt * 0.5, 0.0012)
	pai.add_child(f)
	return pai
