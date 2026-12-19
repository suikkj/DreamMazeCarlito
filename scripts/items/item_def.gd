class_name ItemDef
extends Resource
## Definição de item com corpo (R0 — §3.3 do plano de realismo).
## Os ~19 itens do inventário vivem em data/items/<id>.tres. O visual 3D é
## gerado por código em ItemModels (decisão 6-A); scene_mundo/scene_mao/
## scene_inspecao ficam prontos para quando houver cenas próprias. Quando
## nulos, os helpers deste script caem no ItemModels.build(id).

@export var id: String = ""
@export var nome: String = ""
@export var descricao_curta: String = ""
@export var icone: Texture2D
@export var scene_mundo: PackedScene
@export var scene_mao: PackedScene
@export var scene_inspecao: PackedScene
@export var tags: PackedStringArray = PackedStringArray()
@export var peso: float = 0.2
@export var som_pegar: String = ""
@export var som_encaixar: String = ""


static func for_id(item_id: String) -> ItemDef:
	var p := "res://data/items/%s.tres" % item_id
	if ResourceLoader.exists(p):
		var r: Resource = load(p)
		if r is ItemDef:
			return r as ItemDef
	var d := ItemDef.new()
	d.id = item_id
	d.nome = item_id
	d.descricao_curta = ""
	return d


func has_tag(tag: String) -> bool:
	return tags.has(tag)


## Nó 3D do item no mundo (ou na mão/inspeção). Usa a cena própria quando
## existir; caso contrário, delega ao ItemModels (low-poly por código).
func build_node() -> Node3D:
	for cena: PackedScene in [scene_mundo, scene_inspecao, scene_mao]:
		if cena != null:
			var inst: Node = cena.instantiate()
			if inst is Node3D:
				return inst as Node3D
			if inst != null:
				inst.free()
	var im_script: Variant = load("res://scripts/item_models.gd")
	if im_script != null:
		var node: Variant = im_script.build(id)
		if node is Node3D:
			return node as Node3D
	var fb := Node3D.new()
	fb.name = "Item_" + id
	return fb
