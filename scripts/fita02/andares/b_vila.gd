extends Fita02Andar
## ANDAR 1 — Vila de tijolo preto. Uma vila operária inteira dentro de um galpão: tijolo preto vitrificado, todas as janelas
## acesas, ninguém em nenhuma. O céu é um pano azul com 548 lâmpadas em fileira. As casas dos becos estão em elevadores de
## palco: a cada badalada umas afundam no chão e outras sobem, até as seis máquinas de escrever concordarem.
## Salas: b1 Largo do poste (E1), b2 Becos + Avenida, b3 Casa das plantas (RAM-502), b4 Casa das máquinas de escrever
## (RAM-503), b5 Varal de fitas, b6 Casa do primeiro, b7 Barraca 1, b8 Sótão (E2), b9 Casa 13 (E4), b10 Torre do sino.
## Projeto: C:/dm-work/f02/VILA.md. Plantas: tools/fita02/gerar_vila.py -> data/fita02/vila.json. Kit: docs/fita02/KIT.md

const TX := "res://assets/fita02/tex/"
const TV := "res://assets/fita02/tex/vila/"
const S503 := "res://assets/fita02/setor05/503/"
const GX := -36.0
const GZ := -60.0
const CEL := 4.0
const COL := 18
const LIN := 12
const MEIA := 0.8                              # meia espessura das casas dos becos: o corredor tem 2,4 m
const PAV := 2.7                               # um pavimento
const HB := 5.4                                # beiral dos becos
const PANO := 24.0                             # altura do céu
const CICLO := 38.0                            # segundos entre badaladas
const DESCE := 6.6                             # quanto a casa afunda
const TEMPO := 3.4                             # segundos que ela leva
const RODAPE := {1: "17/04/5911", 2: "03/09/5911", 3: "28/11/5911", 4: "19/01/5912", 5: "12/12/5911", 6: "07/03/5911", 7: "25/10/5911", 8: "14/05/5911", 9: "06/08/5911", 10: "30/01/5911", 11: "02/09/5911", 12: "19/06/5911", 13: "23/02/5911"}
const PONTO := {1: "03/11/5911", 2: "21/09/5911", 3: "05/01/5912", 4: "02/01/5912", 5: "17/06/5911", 6: "28/12/5911", 7: "09/03/5911", 8: "30/10/5911", 9: "14/02/5912", 10: "22/05/5911", 11: "11/04/5911", 12: "01/07/5911", 13: "08/08/5911"}
const RESP := ["A", "B", "C", "D", "E", "F"]
## Painéis de fachada (2,4 m x um pavimento). Cada vão: [dx, largura, altura, peitoril, forma].
const TIPOS := {
	"porta": [[0.0, 1.0, 2.4, 0.0, "ret"]],
	"porta_j": [[-0.58, 1.0, 2.4, 0.0, "ret"], [0.72, 0.6, 1.0, 1.05, "ret"]],
	"larga": [[0.0, 1.5, 1.3, 0.85, "ret"]],
	"duas": [[-0.6, 0.75, 1.3, 0.85, "ret"], [0.6, 0.75, 1.3, 0.85, "ret"]],
	"uma": [[0.0, 0.75, 1.3, 0.85, "ret"]],
	"arco": [[0.0, 1.0, 1.6, 0.62, "arco"]],
	"vitrine": [[0.0, 2.0, 1.9, 0.5, "ret"]],
	"cega": [],
}

var _m := {}
var _dados := {}
var _casas: Array[Dictionary] = []             # as que se mexem
var _fixas := {}                               # "N|l|c" -> [tipo, l, c]
var _cunhais: Array[Vector3] = []
var _congelado := false                        # robô e fotos de revisão: a vila não troca sozinha
var _estado := 0                               # planta valendo agora (0 = a que fica quando o sino para)
var _t_bad := 0.0
var _avisou := false
var _bateu := 0
var _sino_parado := false
var _sino: Node3D
var _plantas_dia: Array[StandardMaterial3D] = []
var _onde_planta: Array = []                   # [posição, yaw] de cada cartaz
var _tex_dia: Array[Texture2D] = []
var _mini: Array[Dictionary] = []              # as casinhas da maquete, na mesma ordem de _casas
var _pisca := 0.0
var _lampadas: Array[OmniLight3D] = []
var _cand: Array = []                          # lanternas que podem virar luz de verdade
var _vulto_m: ShaderMaterial
var _vulto_l: OmniLight3D
var _vulto_some := false
var _sombra: Array[MeshInstance3D] = []
var _sombra_i := 0
var _sombra_vista := false
var _b9_porta: Fita02Porta
var _b9_maq: Area3D
var _copiar: Area3D
var _sobe: Area3D
var _cordinha: Area3D
var _tampa: Node3D
var _escada_b8: Node3D
var _escada_col: Array[CollisionShape3D] = []
var _maq_som: Array[AudioStreamPlayer3D] = []
var _rnd := RandomNumberGenerator.new()


# ================================================================= materiais
func _materiais() -> void:
	var tj := {"peca": Vector2(0.23, 0.076), "amarra": 0.5, "junta": 0.010, "cor": Color("4a403b"), "cor2": Color("231d1a"), "desenho": 3,
		"rejunte": Color("6a6056"), "varia": 0.24, "inclina": 0.032, "rug": 0.21, "suja": 0.55}
	_m.tij = Fita02Azulejo.mat(tj)
	_m.tij_u = Fita02Azulejo.mat(tj.merged({"usa_uv": 1.0}))
	_m.telha = pbr("roof_slates_02", 1.5, Color("8791a0"), {"uv": true})
	_m.rua = com_shader("res://shaders/fita02/asfalto.gdshader", {"cor_tex": load(TEX + "cobblestone_pavement_diff.jpg"), "rel_tex": load(TEX + "cobblestone_pavement_nor.jpg"),
		"rug_tex": load(TEX + "cobblestone_pavement_arm.jpg"), "tinta": Color("c2c6d2"), "metros": 2.4, "molhado": 0.58, "ganho": 2.3, "aneis": 0.0})
	_m.laje = pbr("concrete_wall_006", 1.6, Color("8f8778"))
	_m.ferro = liso(Color("15181b"), 0.42, 0.55)
	_m.preto = liso(Color("070709"), 0.95)
	_m.creme = pbr("painted_plaster_wall", 1.2, Color("c2b595"), {"so_relevo": true})
	_m.madeira = pbr("dark_wooden_planks", 1.4, Color("8a6e50"))
	_m.zinco = liso(Color("4c5358"), 0.5, 0.45)
	for n: String in ["f02_vj_75", "f02_vj_75v", "f02_vj_75f", "f02_vj_60", "f02_vj_150", "f02_vj_150f", "f02_vj_arco", "f02_beiral", "f02_condutor", "f02_luz_quadro", "f02_prendedor", "f02_trilho_casa", "f02_vp_1", "f02_vp_2", "f02_vp_3", "f02_vp_4", "f02_lanterna_beco"]:
		_miudos[n] = true


## Vidro com um quarto falso atrás. sem = pavimento/face, para duas janelas na mesma prumada não terem o mesmo quarto.
var _vidros := {}

func _vivo(tam: Vector2, sem := 0) -> ShaderMaterial:
	var k := "%.2f|%.2f|%d" % [tam.x, tam.y, sem]
	if not _vidros.has(k):
		_vidros[k] = com_shader("res://shaders/fita02/janela_viva.gdshader", {"tam": tam, "semente": float(sem), "forca": 1.3}).duplicate()
	return _vidros[k]


var _paineis_m := {}

func _quad(tam: Vector2) -> QuadMesh:
	var k := "q%.2f|%.2f" % [tam.x, tam.y]
	if not _paineis_m.has(k):
		var q := QuadMesh.new()
		q.size = tam
		_paineis_m[k] = q
	return _paineis_m[k]


func _malha_painel(tipo: String, y0 := 0.0) -> ArrayMesh:
	var k := "p%s|%.1f" % [tipo, y0]
	if not _paineis_m.has(k):
		var vs := []
		for v: Array in TIPOS[tipo]:
			vs.append({"em": 1.2 + float(v[0]), "larg": v[1], "alt": v[2], "base": y0 + float(v[3]), "forma": v[4]})
		_paineis_m[k] = Fita02Azulejo.muro(2.4, y0 + PAV, 0.16, vs, 0.0, y0)
	return _paineis_m[k]


# ================================================================= fachadas
static func _lado(eixo: String, lado: float) -> Basis:
	if eixo == "x":
		return Basis(Vector3.UP, 0.0 if lado > 0.0 else PI)
	return Basis(Vector3.UP, PI * 0.5 if lado > 0.0 else -PI * 0.5)


## Um painel: t = meio da base, na face de fora, +Z para fora. And = pavimento.
func _painel(t: Transform3D, tipo: String, andar_n := 0, lanterna := true) -> void:
	peca(_malha_painel(tipo), t * Transform3D(Basis.IDENTITY, Vector3(-1.2, 0, -0.08)), _m.tij)
	for v: Array in TIPOS[tipo]:
		var q := t * Transform3D(Basis.IDENTITY, Vector3(v[0], v[3], 0))
		_no_vao(q, v, andar_n)
	if tipo.begins_with("porta") and andar_n == 0:
		var dx := 0.0 if tipo == "porta" else -0.58
		var yaw := atan2(t.basis.z.x, t.basis.z.z)
		quadro("vila_numeros.png", t * Vector3(dx + (0.86 if tipo == "porta" else -0.0) , 1.72 if tipo == "porta" else 2.72, 0.012), yaw, Vector2(0.27, 0.2025), {"grade": Vector2i(8, 4), "i": _rnd.randi_range(0, 30), "alfa": true})
		if lanterna and tipo == "porta":
			_cand.append(t * Transform3D(Basis.IDENTITY, Vector3(-0.92, 2.28, 0)))


## O que vai dentro de um vão: porta, caixilho, vidro com quarto.
func _no_vao(q: Transform3D, v: Array, n: int) -> void:
	var larg := float(v[1])
	var alt := float(v[2])
	if is_equal_approx(larg, 1.0) and is_equal_approx(alt, 2.4):
		por_t("f02_vp_%d" % _rnd.randi_range(1, 4), q)
		return
	if is_equal_approx(larg, 2.0):
		return                                                         # vitrine: a loja cuida
	por_t(_nome_janela(v), q)
	peca(_quad(Vector2(larg, alt)), q * Transform3D(Basis.IDENTITY, Vector3(0, alt * 0.5, -0.128)), _vivo(Vector2(larg, alt), n), "")


func _nome_janela(v: Array) -> String:
	if v[4] == "arco":
		return "f02_vj_arco"
	var s := _rnd.randf()
	if is_equal_approx(v[1], 1.5):
		return "f02_vj_150f" if s < 0.22 else "f02_vj_150"
	if is_equal_approx(v[1], 0.6):
		return "f02_vj_60"
	if is_equal_approx(v[0], 0.0) and s < 0.6:
		return "f02_vj_75v"
	return "f02_vj_75f" if s < 0.24 else "f02_vj_75"


## Fileira de casas reta. eixo "x": corre em X com a face em z = fixo; eixo "z": corre em Z com a face em x = fixo. lado = para
## onde olha (+1/-1). und: [[centro, térreo, 1º, 2º...]] ("" = tijolo). o: {andares, prof, vaos: [[centro, larg, alt]], corpo, telhado}
func _fileira(eixo: String, fixo: float, lado: float, ini: float, fim: float, und: Array, o := {}) -> void:
	var n := int(o.get("andares", 2))
	var prof := float(o.get("prof", 1.6))
	var h := PAV * n
	var b := _lado(eixo, lado)
	var vaos: Array = o.get("vaos", [])
	var em := func(c: float, y: float, d: float) -> Vector3:
		return (Vector3(c, y, fixo) if eixo == "x" else Vector3(fixo, y, c)) + b.z * d
	var tira := func(a: float, c: float, y0: float, y1: float, pr: float, m: Material, bate: bool) -> void:
		if c - a < 0.02 or y1 - y0 < 0.02:
			return
		var tam := Vector3(c - a, y1 - y0, pr) if eixo == "x" else Vector3(pr, y1 - y0, c - a)
		if m != null:
			caixa(tam, em.call((a + c) * 0.5, (y0 + y1) * 0.5, -pr * 0.5), m, false)
		if bate:
			bloqueio(tam, em.call((a + c) * 0.5, (y0 + y1) * 0.5, -pr * 0.5))
			if tam.y > 1.8 and c - a > 1.8:
				# plano fino, não a caixa inteira: dentro da fileira moram as vitrines (e a caixa as apagaria)
				var fino := Vector3(tam.x * 0.98, tam.y * 0.98, 0.16) if eixo == "x" else Vector3(0.16, tam.y * 0.98, tam.z * 0.98)
				_oclusores.append(Transform3D(Basis.IDENTITY.scaled(fino), em.call((a + c) * 0.5, (y0 + y1) * 0.5, -pr * float(o.get("oclu", 0.5)))))
	for k in n:
		var y := PAV * k
		var cob := []
		for u: Array in und:
			if u.size() > k + 1 and str(u[k + 1]) != "":
				if str(u[k + 1]) != "-":                               # "-" = vão reservado: quem chamou põe a peça
					_painel(Transform3D(b, em.call(u[0], y, 0.0)), str(u[k + 1]), k)
				cob.append([float(u[0]) - 1.2, float(u[0]) + 1.2])
		for q: Array in vaos:
			if float(q[2]) > y + 0.01:
				var a := float(q[0]) - float(q[1]) * 0.5
				cob.append([a, a + float(q[1])])
				tira.call(a, a + float(q[1]), float(q[2]), y + PAV, 0.16, _m.tij, false)
		cob.sort_custom(func(p: Array, r: Array) -> bool: return p[0] < r[0])
		var x := ini
		for q: Array in cob + [[fim, fim]]:
			tira.call(x, q[0], y, y + PAV, 0.16, _m.tij, false)
			x = maxf(x, q[1])
	for k in range(1, n):                                              # cordão de pedra entre os pavimentos
		var x := ini
		var gs := vaos.filter(func(q: Array) -> bool: return float(q[2]) > PAV * k + 0.01)
		gs.sort_custom(func(p: Array, r: Array) -> bool: return p[0] < r[0])
		for q: Array in gs + [[fim, 0.0, 0.0]]:
			var a := float(q[0]) - float(q[1]) * 0.5
			if a - x > 0.05:
				var tam := Vector3(a - x, 0.09, 0.07) if eixo == "x" else Vector3(0.07, 0.09, a - x)
				caixa(tam, em.call((a + x) * 0.5, PAV * k, 0.03), _m.laje, false)
			x = a + float(q[1])
	if o.get("corpo", true):
		var x := ini
		var gs := vaos.duplicate()
		gs.sort_custom(func(p: Array, r: Array) -> bool: return p[0] < r[0])
		for q: Array in gs + [[fim, 0.0, h]]:
			var a := float(q[0]) - float(q[1]) * 0.5
			tira.call(x, a, 0.0, h, prof, null, true)
			tira.call(a, a + float(q[1]), float(q[2]), h, prof, null, true)
			x = a + float(q[1])
	var nb := int(round((fim - ini) / 4.0))
	for k in nb:                                                       # beiral
		por_t("f02_beiral", Transform3D(b.scaled_local(Vector3((fim - ini) / (4.0 * nb), 1, 1)), em.call(ini + (fim - ini) * (k + 0.5) / nb, h - 0.03, 0.0)))
	for k in range(1, nb):
		if k % 2 == 1 and not vaos.any(func(q: Array) -> bool: return absf(float(q[0]) - (ini + (fim - ini) * k / nb)) < float(q[1]) * 0.5 + 0.2):
			por_t("f02_condutor", Transform3D(b.scaled_local(Vector3(1, h / HB, 1)), em.call(ini + (fim - ini) * k / nb, 0.0, 0.0)))
	if o.get("telhado", true):
		var c0: Vector3 = em.call(ini, 0.0, 0.0)
		var c1: Vector3 = em.call(fim, 0.0, -prof)
		_telhado(minf(c0.x, c1.x), minf(c0.z, c1.z), maxf(c0.x, c1.x), maxf(c0.z, c1.z), h, prof * 0.52, eixo)


## Telhado de duas águas sobre um retângulo; cumeeira ao longo do eixo. quatro = as pontas também caem.
func _telhado(x0: float, z0: float, x1: float, z1: float, y: float, alto: float, eixo: String, beira := 0.16, quatro := false, empena: Material = null, raiz := Transform3D.IDENTITY, telha: Material = null) -> void:
	var a := Fita02Azulejo.new()
	var e := Fita02Azulejo.new()
	var t := Transform3D.IDENTITY
	var comp := x1 - x0
	var larg := z1 - z0
	if eixo == "x":
		t.origin = Vector3(x0, y, (z0 + z1) * 0.5)
	else:
		comp = z1 - z0
		larg = x1 - x0
		t = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3((x0 + x1) * 0.5, y, z0))
	var m := larg * 0.5
	var q := alto / m
	var ye := -beira * q
	var l := Vector2(m + beira, alto - ye).length()
	var ip := m if quatro else 0.0
	var bp := beira if quatro else 0.05
	for s: float in [-1.0, 1.0]:
		var nm := Vector3(0, m, s * alto).normalized()
		a.quad(Vector3(-bp, ye, s * (m + beira)), Vector3(comp + bp, ye, s * (m + beira)), Vector3(comp - ip if quatro else comp + bp, alto, 0), Vector3(ip if quatro else -bp, alto, 0), nm,
			Vector2(-bp, 0), Vector2(comp + bp, 0), Vector2(comp - ip if quatro else comp + bp, l), Vector2(ip if quatro else -bp, l))
	for q2: Array in [[0.0, -1.0], [comp, 1.0]]:
		var x: float = q2[0]
		var s: float = q2[1]
		if quatro:
			var nm := Vector3(s * alto, m, 0).normalized()
			a.quad(Vector3(x + s * beira, ye, -m - beira), Vector3(x + s * beira, ye, m + beira), Vector3(x - s * m, alto, 0), Vector3(x - s * m, alto, 0), nm, Vector2(-m - beira, 0), Vector2(m + beira, 0), Vector2(0, l), Vector2(0, l))
		else:
			e.quad(Vector3(x, 0, -m), Vector3(x, 0, m), Vector3(x, alto, 0), Vector3(x, alto, 0), Vector3(s, 0, 0), Vector2(-m, 0), Vector2(m, 0), Vector2(0, alto), Vector2(0, alto))
	peca(a.fecha(), raiz * t, telha if telha != null else _m.telha)
	if not quatro:
		peca(e.fecha(), raiz * t, empena if empena != null else _m.tij)
	if telha != null:
		return                                                         # miniatura: sem cumeeira
	var cb := (comp - ip * 2.0) if quatro else comp
	var meio := t * Vector3(comp * 0.5, alto + 0.02, 0)
	caixa(Vector3(cb + 0.1, 0.10, 0.20) if eixo == "x" else Vector3(0.20, 0.10, cb + 0.1), meio, _m.zinco, false)


## Passagem em arco de lado a lado. ao longo do eixo "x" (muro corre em X) ou "z".
func _arco(eixo: String, c: Vector3, larg_muro: float, prof: float, h: float, larg: float, alt: float) -> void:
	var t := Transform3D(Basis.IDENTITY, c - Vector3(larg_muro * 0.5, 0, 0)) if eixo == "x" else Transform3D(Basis(Vector3.UP, -PI * 0.5), c - Vector3(0, 0, larg_muro * 0.5))
	peca(Fita02Azulejo.muro(larg_muro, h, prof, [{"em": larg_muro * 0.5, "larg": larg, "alt": alt, "base": 0.0, "forma": "arco"}]), t, _m.tij)
	var lat := (larg_muro - larg) * 0.5
	for s: float in [-1.0, 1.0]:
		if lat > 0.03:
			var d := s * (larg + lat) * 0.5
			bloqueio(Vector3(lat, h, prof) if eixo == "x" else Vector3(prof, h, lat), c + (Vector3(d, h * 0.5, 0) if eixo == "x" else Vector3(0, h * 0.5, d)))
	bloqueio(Vector3(larg, h - alt, prof) if eixo == "x" else Vector3(prof, h - alt, larg), c + Vector3(0, (h + alt) * 0.5, 0))
	var pd := 13                                                       # aduelas de pedra nas duas faces
	for s: float in [-1.0, 1.0]:
		for k in pd:
			var a := PI * (k + 0.5) / pd
			var r := larg * 0.5 + 0.11
			var p := Vector3(cos(a) * r, alt - larg * 0.5 + sin(a) * r, s * (prof * 0.5 + 0.01))
			var gi := Basis(Vector3.BACK, a - PI * 0.5)
			var tr := t * Transform3D(Basis.IDENTITY, Vector3(larg_muro * 0.5, 0, 0)) * Transform3D(gi.scaled_local(Vector3(PI * r / pd - 0.02, 0.24, 0.07)), p)
			peca(_cubo(), tr, _m.laje)


# ================================================================= o galpão e o céu de pano
func _galpao() -> void:
	var fer := pbr("corrugated_iron", 3.6, Color("4a5056"))
	piso(-60.0, -86.0, 70.0, 50.0, 0.0, _m.rua, 0.5)
	for q: Array in [[Vector3(130.0, 28.0, 0.4), Vector3(5.0, 14.0, -86.0)], [Vector3(130.0, 28.0, 0.4), Vector3(5.0, 14.0, 50.0)], [Vector3(0.4, 28.0, 136.0), Vector3(-60.0, 14.0, -18.0)], [Vector3(0.4, 28.0, 136.0), Vector3(70.0, 14.0, -18.0)]]:
		caixa(q[0], q[1], fer, true)
	teto(-60.0, -86.0, 70.0, 50.0, 28.0, fer, 0.3)
	for k in 17:                                                       # tesouras do telhado: aparecem onde o pano acaba
		var z := -84.0 + k * 8.2
		caixa(Vector3(130.0, 0.24, 0.24), Vector3(5.0, 27.4, z), _m.ferro, false)
		caixa(Vector3(130.0, 0.20, 0.20), Vector3(5.0, 25.3, z), _m.ferro, false)
		for j in 26:
			caixa(Vector3(0.10, 3.25, 0.10), Vector3(-57.5 + j * 5.0, 26.35, z), _m.ferro, false, Vector3(0, 0, 0.87 if j % 2 == 0 else -0.87))
	for x: float in [-59.6, 69.6]:
		for k in 9:
			caixa(Vector3(0.5, 27.0, 0.5), Vector3(x, 13.5, -84.0 + k * 16.4), _m.ferro, false)
	# o pano: 8 x 8 panos costurados, com barriga
	var a := Fita02Azulejo.new()
	var ps := []
	var ns := []
	var us := []
	const N := 64
	for j in N + 1:
		var lp := []
		var ln := []
		var lu := []
		for i in N + 1:
			var x := -52.0 + 114.0 * i / N
			var z := -78.0 + 120.0 * j / N
			var fx := PI * 8.0 * i / N
			var fz := PI * 8.0 * j / N
			lp.append(Vector3(x, PANO - 0.75 * absf(sin(fx) * sin(fz)), z))
			ln.append(Vector3.DOWN)
			lu.append(Vector2(x / 46.0, z / 38.0))
		ps.append(lp)
		ns.append(ln)
		us.append(lu)
	a.folha(ps, ns, us)
	var ceu := StandardMaterial3D.new()
	ceu.albedo_color = Color.BLACK
	ceu.roughness = 1.0
	ceu.metallic_specular = 0.0
	ceu.emission_enabled = true
	ceu.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	ceu.emission = Color(0.17, 0.25, 0.60)
	ceu.emission_texture = load(TX + "pat_ceu.jpg")
	ceu.emission_energy_multiplier = 0.42
	ceu.cull_mode = BaseMaterial3D.CULL_DISABLED
	var pano_ := malha(a.fecha(), Transform3D.IDENTITY, ceu)
	pano_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pano_.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var corda := liso(Color("8a8272"), 0.9)
	for k in 9:
		caixa(Vector3(0.05, 0.05, 120.0), Vector3(-52.0 + 14.25 * k, PANO + 0.01, -18.0), corda, false)
		caixa(Vector3(114.0, 0.05, 0.05), Vector3(5.0, PANO + 0.01, -78.0 + 15.0 * k), corda, false)
	# as estrelas: 19 fios de 29 lâmpadas. Três queimadas.
	var esf := SphereMesh.new()
	esf.radius = 0.10
	esf.height = 0.23
	esf.radial_segments = 8
	esf.rings = 5
	var ts: Array[Transform3D] = []
	var mortas := [Vector2i(4, 11), Vector2i(12, 7), Vector2i(9, 21)]
	for i in 19:
		caixa(Vector3(0.022, 0.022, 118.0), Vector3(-50.8 + 6.2 * i, PANO - 1.35, -18.0), _m.preto, false)
		for j in 29:
			if not Vector2i(i, j) in mortas:
				ts.append(Transform3D(Basis.IDENTITY, Vector3(-50.8 + 6.2 * i, PANO - 1.50, -76.8 + 4.2 * j)))
	var est := repetir(esf, ts, liso(Color("fff0cc"), 0.4, 0.0, 6.0))
	est.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	est.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	for q: Vector2i in mortas:
		esfera(Vector3(0.10, 0.12, 0.10), Vector3(-50.8 + 6.2 * q.x, PANO - 1.50, -76.8 + 4.2 * q.y), _m.preto)
	# luar de refletor: vem de um canto do galpão, só para dar forma aos telhados e às bocas dos becos
	var lua := DirectionalLight3D.new()
	lua.look_at_from_position(Vector3.ZERO, Vector3(-0.55, -1.0, -0.62))
	lua.light_color = Color(0.56, 0.68, 1.0)
	lua.light_energy = 0.95
	lua.light_specular = 0.7
	lua.shadow_enabled = true
	lua.directional_shadow_max_distance = 95.0
	lua.light_volumetric_fog_energy = 0.3
	add_child(lua)


## Refletor de palco no chão. A vila é cenário: dá para ver de onde a luz vem.
func _refletor(em: Vector3, para: Vector3, cor: Color, forca: float, alcance: float, abre: float) -> SpotLight3D:
	var p := em + Vector3(0, 1.30, 0)
	var d := (para - p).normalized()
	por("f02_tripe", em, atan2(d.x, d.z))
	por_t("f02_refletor_cabeca", Transform3D(Basis.looking_at(-d), p))
	bloqueio(Vector3(0.55, 1.5, 0.55), em + Vector3(0, 0.75, 0))
	var l := foco(p + d * 0.36, para, cor, forca, alcance, abre, true)
	l.distance_fade_begin = 110.0
	l.light_volumetric_fog_energy = 1.8
	return l


## Globo leitoso pendurado (sala de desenho, repartição).
func _globo(p: Vector3, teto_y: float, energia: float, alcance: float, sombra := false) -> void:
	esfera(Vector3.ONE * 0.17, p, liso(Color("fff1d6"), 0.35, 0.0, 1.5))
	cilindro(0.075, 0.07, p + Vector3(0, 0.18, 0), liso(Color("a8843c"), 0.35, 0.8), false)
	cilindro(0.010, teto_y - p.y - 0.2, Vector3(p.x, (teto_y + p.y + 0.2) * 0.5, p.z), _m.preto, false)
	var l := luz(p - Vector3(0, 0.22, 0), Color("ffe6bc"), energia, alcance, sombra)
	l.light_specular = 0.25                                            # assoalho encerado: sem isso vira uma bola de luz no chão
	l.set_meta("base", energia)
	_lampadas.append(l)


# ================================================================= b2 · becos
func _chave(t: String, l: int, c: int) -> String:
	return "%s|%d|%d" % [t, l, c]


func _centro(t: String, l: int, c: int) -> Vector3:
	if t == "N":
		return Vector3(GX + (c + 0.5) * CEL, 0, GZ + l * CEL)
	return Vector3(GX + c * CEL, 0, GZ + (l + 0.5) * CEL)


var _terreo := ["porta", "porta", "porta", "porta_j", "larga", "larga", "duas", "duas", "duas", "cega"]
var _alto := ["duas", "duas", "duas", "larga", "larga", "larga", "arco", "arco", "uma", "cega"]

func _becos() -> void:
	_dados = JSON.parse_string(FileAccess.get_file_as_string("res://data/fita02/vila.json"))
	_rnd.seed = 5911
	var fixas := _fixas
	var movel := {}
	var saidas: Array[int] = []
	for v: float in _dados["saidas"]:
		saidas.append(int(v))
	for q: Array in _dados["fixas"]:
		fixas[_chave(q[0], int(q[1]), int(q[2]))] = [q[0], int(q[1]), int(q[2])]
	for q: Dictionary in _dados["moveis"]:
		movel[_chave(q["t"], int(q["l"]), int(q["c"]))] = true
	for c in COL:
		if c != 12:
			fixas[_chave("N", 0, c)] = ["N", 0, c]
		if not c in saidas:
			fixas[_chave("N", LIN, c)] = ["N", LIN, c]
	for l in LIN:
		if l != 5 and l != 11:
			fixas[_chave("O", l, 0)] = ["O", l, 0]
		if l != 8:
			fixas[_chave("O", l, COL)] = ["O", l, COL]
	# --- as casas fixas: duas frentes cada uma (as da borda só têm frente para dentro)
	var tr := _telha_reta()
	for k: String in fixas:
		var q: Array = fixas[k]
		var eixo := "x" if q[0] == "N" else "z"
		var c := _centro(q[0], q[1], q[2])
		for s: float in [1.0, -1.0]:
			if (q[0] == "N" and q[1] == 0 and s < 0.0) or (q[0] == "O" and q[2] == 0 and s < 0.0) or (q[0] == "O" and q[2] == COL and s > 0.0):
				continue
			var b := _lado(eixo, s)
			var t := Transform3D(b, c + b.z * MEIA)
			_painel(t, _terreo[_rnd.randi() % _terreo.size()], 0)
			_painel(t.translated(Vector3(0, PAV, 0)), _alto[_rnd.randi() % _alto.size()], 1)
			por_t("f02_beiral", t.translated(Vector3(0, HB - 0.03, 0)))
			caixa(Vector3(4.0, 0.09, 0.07) if eixo == "x" else Vector3(0.07, 0.09, 4.0), t.origin + Vector3(0, PAV, 0) + b.z * 0.03, _m.laje, false)
		var tam := Vector3(2.44, HB, 1.6) if eixo == "x" else Vector3(1.6, HB, 2.44)
		bloqueio(tam, c + Vector3(0, HB * 0.5, 0))
		_oclusores.append(Transform3D(Basis.IDENTITY.scaled(tam * 0.98), c + Vector3(0, HB * 0.5, 0)))
		peca(tr, Transform3D(Basis.IDENTITY if eixo == "x" else Basis(Vector3.UP, PI * 0.5), c + Vector3(0, HB, 0)), _m.telha)
	# --- os cunhais: um bloco de 1,6 m em cada nó da grade. Ao lado de casa que se mexe, vira torre com trilho e chaminé
	var qt := [[_telha_canto(false, false), _telha_canto(false, true)], [_telha_canto(true, false), _telha_canto(true, true)]]
	var livres := []                                                   # faces de cunhal que dão para um beco
	for j in LIN + 1:
		for i in COL + 1:
			var p := Vector3(GX + i * CEL, 0, GZ + j * CEL)
			var ks := {"e": _chave("N", j, i), "w": _chave("N", j, i - 1), "s": _chave("O", j, i), "n": _chave("O", j - 1, i)}
			var tem := {}
			var mexe := false
			for d: String in ks:
				tem[d] = fixas.has(ks[d])
				mexe = mexe or movel.has(ks[d])
			var nada: bool = not (tem.e or tem.w or tem.n or tem.s or mexe)
			if nada:
				continue
			_cunhais.append(p)
			caixa(Vector3(1.6, HB, 1.6), p + Vector3(0, HB * 0.5, 0), _m.tij)
			for d: Array in [["e", Vector3.RIGHT], ["w", Vector3.LEFT], ["s", Vector3.BACK], ["n", Vector3.FORWARD]]:
				if movel.has(ks[d[0]]):
					var v: Vector3 = d[1]
					var lat := Vector3(v.z, 0, v.x)
					for s: float in [-0.42, 0.42]:
						caixa(Vector3(0.05, HB + 0.8, 0.05) + v.abs() * 0.05 + lat.abs() * 0.07, p + v * 0.82 + lat * s + Vector3(0, HB * 0.5 + 0.4, 0), _m.zinco, false)
				elif not tem[d[0]] and i > 0 and i < COL and j > 0 and j < LIN:
					livres.append([p + (d[1] as Vector3) * MEIA, d[1]])
			if mexe:
				caixa(Vector3(1.6, 1.0, 1.6), p + Vector3(0, HB + 0.5, 0), _m.tij, false)
				caixa(Vector3(1.78, 0.11, 1.78), p + Vector3(0, HB + 1.04, 0), _m.laje, false)
				if _rnd.randf() < 0.6:
					por("f02_chamine_v%d" % _rnd.randi_range(1, 2), p + Vector3(0, HB + 1.06, 0), PI * 0.5 * _rnd.randi_range(0, 1))
			else:
				for g: Array in [[0.0, tem.e, tem.s], [PI * 0.5, tem.n, tem.e], [PI, tem.w, tem.n], [-PI * 0.5, tem.s, tem.w]]:
					peca(qt[int(g[1])][int(g[2])], Transform3D(Basis(Vector3.UP, g[0]), p + Vector3(0, HB, 0)), _m.telha)
				if _rnd.randf() < 0.20:
					por("f02_chamine_v%d" % _rnd.randi_range(1, 2), p + Vector3(0, HB + 0.35, 0), PI * 0.5 * _rnd.randi_range(0, 1))
	# --- as passagens para as casas: arco fundo na borda
	_arco("z", Vector3(-36.6, 0, -38.0), 2.4, 2.8, HB, 2.3, 3.1)
	_arco("z", Vector3(-36.6, 0, -14.0), 2.4, 2.8, HB, 2.3, 3.1)
	_arco("z", Vector3(36.6, 0, -26.0), 2.4, 2.8, HB, 2.3, 3.1)
	_arco("x", Vector3(14.0, 0, -60.6), 2.4, 2.8, HB, 2.3, 3.1)
	for q: Array in [[-38.0, -39.2, -35.2, -36.8, "z"], [-38.0, -15.2, -35.2, -12.8, "z"], [35.2, -27.2, 38.0, -24.8, "z"], [12.8, -62.0, 15.2, -59.2, "x"]]:
		_telhado(q[0], q[1], q[2], q[3], HB, 1.1, q[4])
	for c: int in [4, 10, 14]:                                         # três saídas para a avenida também são arcos
		_arco("x", Vector3(GX + (c + 0.5) * CEL, 0, -12.0), 2.4, 1.6, HB, 2.3, 3.2)
		peca(tr, Transform3D(Basis.IDENTITY, Vector3(GX + (c + 0.5) * CEL, HB, -12.0)), _m.telha)
	# --- o miolo entre a borda dos becos e as casas grandes
	for q: Array in [[-38.0, -60.8, -36.78, -39.2], [-38.0, -36.8, -36.78, -15.2], [-38.0, -12.8, -36.78, -11.2], [36.78, -60.8, 38.0, -27.2], [36.78, -24.8, 38.0, -11.2], [-38.0, -62.0, 12.8, -60.78], [15.2, -62.0, 38.0, -60.78]]:
		caixa(Vector3(q[2] - q[0], HB + 0.3, q[3] - q[1]), Vector3((q[0] + q[2]) * 0.5, HB * 0.5 + 0.15, (q[1] + q[3]) * 0.5), _m.tij)
	# --- placas de beco, cartazes e a planta do dia nas faces livres
	_tex_dia = []
	for k in 3:
		_tex_dia.append(load(TV + "planta_dia_%d.jpg" % k))
	_espalhar_papeis(livres)
	# --- nomes das casas nos arcos
	for q: Array in [["1 · PLANTAS", Vector3(-35.17, 3.62, -38.0), PI * 0.5], ["PRIMEIRO MORADOR", Vector3(-35.17, 3.62, -14.0), PI * 0.5], ["VARAL", Vector3(35.17, 3.62, -26.0), -PI * 0.5], ["DATILOGRAFIA", Vector3(14.0, 3.62, -59.17), 0.0]]:
		var b := Basis(Vector3.UP, q[2])
		caixa(Vector3(2.0, 0.40, 0.04), (q[1] as Vector3) + b.z * 0.02, _m.creme, false, Vector3(0, q[2], 0))
		placa(q[0], (q[1] as Vector3) + b.z * 0.045, q[2], 0.24, Color("1c1a18"), "Oswald")
		_cand.push_front(Transform3D(b, (q[1] as Vector3) + b * Vector3(-1.35, -1.15, 0.0)))
	_vida_nos_becos()
	_acende(8.2, 44, 2.6, 9.0)
	for l in LIN / 2:                                                  # claridade que sobra das janelas: sem sombra, sem brilho no tijolo
		for c in COL / 2:
			var g := luz(Vector3(GX + (c * 2 + 1.0 + (l % 2)) * CEL - 2.0, 2.9, GZ + (l * 2 + 1.0) * CEL), Color("ffb870"), 0.95, 9.0)
			g.light_specular = 0.0
			g.distance_fade_begin = 110.0
			g.light_volumetric_fog_energy = 0.7
			g.set_meta("base", 0.95)
			_lampadas.append(g)
	var eco := [0.62, 0.42, 0.03, 0.6]
	zona("b2", Vector3(0, 9, -36), Vector3(76, 18, 48), {"piso": "concrete", "eco": eco, "amb": "amb_becos", "amb_db": -22.0})
	zona("b2", Vector3(0, 9, -1), Vector3(76, 18, 22), {"piso": "concrete", "eco": [0.6, 0.46, 0.03, 0.62], "amb": "amb_becos", "amb_db": -22.0})


## Escolhe lanternas com distância mínima entre si e acende uma luz em cada; as outras viram só enfeite.
func _acende(longe: float, maximo: int, forca: float, alcance: float) -> void:
	var usadas: Array[Vector3] = []
	for t: Transform3D in _cand:
		por_t("f02_lanterna_beco", t)
		var p := t * Vector3(0, -0.10, 0.44)
		if usadas.size() >= maximo or usadas.any(func(u: Vector3) -> bool: return u.distance_to(p) < longe):
			continue
		usadas.append(p)
		var l := luz(p, Color("ffc27c"), forca, alcance, true)
		l.distance_fade_begin = 110.0                                  # da torre se vê o fundo dos becos aceso
		l.distance_fade_shadow = 15.0
		l.light_volumetric_fog_energy = 1.6
		l.set_meta("base", forca)
		_lampadas.append(l)
	_cand.clear()


func _espalhar_papeis(livres: Array) -> void:
	var usados: Array[Vector3] = []
	var pega := func(longe: float) -> Array:
		for q: Array in livres:
			var p: Vector3 = q[0]
			if usados.all(func(u: Vector3) -> bool: return u.distance_to(p) > longe):
				usados.append(p)
				return q
		return []
	_embaralha(livres)
	for k in 9:                                                        # nove plantas do dia, bem espalhadas, com luz em cima
		var q: Array = pega.call(11.0)
		if q.is_empty():
			break
		var d: Vector3 = q[1]
		_planta_dia((q[0] as Vector3) + Vector3(0, 1.72, 0) + d * 0.02, atan2(d.x, d.z))
	usados.clear()
	_embaralha(livres)
	for k in 16:
		var q: Array = pega.call(7.0)
		if q.is_empty():
			break
		var d: Vector3 = q[1]
		quadro("vila_becos.jpg", (q[0] as Vector3) + Vector3(0, 3.02, 0) + d * 0.012, atan2(d.x, d.z), Vector2(1.20, 0.30), {"grade": Vector2i(2, 4), "i": k % 7})
	for k in 22:
		var q: Array = pega.call(5.2)
		if q.is_empty():
			break
		var d: Vector3 = q[1]
		quadro("vila_cartazes.jpg", (q[0] as Vector3) + Vector3(0, 1.62, 0) + d * 0.010, atan2(d.x, d.z), Vector2(0.64, 0.96), {"grade": Vector2i(4, 2), "i": k % 8, "gira": _rnd.randf_range(-0.03, 0.03)})


func _embaralha(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := _rnd.randi_range(0, i)
		var t: Variant = a[i]
		a[i] = a[j]
		a[j] = t


## Cartaz "PLANTA DO DIA": troca de folha junto com a vila.
func _planta_dia(em: Vector3, yaw: float, larg := 1.10) -> void:
	var b := Basis(Vector3.UP, yaw)
	_onde_planta.append([em, yaw])
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex_dia[_estado]
	m.roughness = 0.85
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	malha(_quad(Vector2(larg, larg * 1500.0 / 1400.0)), Transform3D(b, em + b.z * 0.022), m)
	_plantas_dia.append(m)
	caixa(Vector3(larg + 0.12, larg * 1.0714 + 0.12, 0.035), em, _m.madeira, false, Vector3(0, yaw, 0))
	por("f02_luz_quadro", em + Vector3(0, larg * 0.536 + 0.10, 0) + b.z * 0.02, yaw, Vector3.ONE * 1.3)
	var l := luz(em + b * Vector3(0, larg * 0.5 + 0.10, 0.55), Color("ffd8a0"), 0.75, 3.2)
	l.set_meta("base", 0.75)
	_lampadas.append(l)


# ------------------------------------------------------------------ malhas do telhado dos becos
const TEL_E := 0.94
const TEL_B := -0.10
const TEL_H := 0.86

func _telha_reta() -> ArrayMesh:
	var a := Fita02Azulejo.new()
	var l := Vector2(TEL_E, TEL_H - TEL_B).length()
	for s: float in [-1.0, 1.0]:
		a.quad(Vector3(-1.2, TEL_B, s * TEL_E), Vector3(1.2, TEL_B, s * TEL_E), Vector3(1.2, TEL_H, 0), Vector3(-1.2, TEL_H, 0), Vector3(0, TEL_E, s * (TEL_H - TEL_B)).normalized(),
			Vector2(-1.2, 0), Vector2(1.2, 0), Vector2(1.2, l), Vector2(-1.2, l))
	return a.fecha()


## Um quarto do telhado de um cunhal (+X, +Z). ax / az = há casa continuando em +X / +Z.
func _telha_canto(ax: bool, az: bool) -> ArrayMesh:
	var a := Fita02Azulejo.new()
	var l := Vector2(TEL_E, TEL_H - TEL_B).length()
	var nz := Vector3(0, TEL_E, TEL_H - TEL_B).normalized()
	var nx := Vector3(TEL_H - TEL_B, TEL_E, 0).normalized()
	var o := Vector3(0, TEL_H, 0)
	var f := func(d: float) -> float: return TEL_H + (TEL_B - TEL_H) * d / TEL_E
	var uz := func(p: Vector3) -> Vector2: return Vector2(p.x, l * (1.0 - p.z / TEL_E))
	var ux := func(p: Vector3) -> Vector2: return Vector2(p.z, l * (1.0 - p.x / TEL_E))
	var tri := func(p: Vector3, q: Vector3, n: Vector3, uv: Callable) -> void: a.quad(o, p, q, q, n, uv.call(o), uv.call(p), uv.call(q), uv.call(q))
	if ax and az:
		var c := Vector3(0.8, f.call(0.8), 0.8)
		tri.call(Vector3(0.8, TEL_H, 0), c, nz, uz)
		tri.call(c, Vector3(0, TEL_H, 0.8), nx, ux)
	elif ax:
		var p := [o, Vector3(0.8, TEL_H, 0), Vector3(0.8, TEL_B, TEL_E), Vector3(0, TEL_B, TEL_E)]
		a.quad(p[0], p[1], p[2], p[3], nz, uz.call(p[0]), uz.call(p[1]), uz.call(p[2]), uz.call(p[3]))
	elif az:
		var p := [o, Vector3(0, TEL_H, 0.8), Vector3(TEL_E, TEL_B, 0.8), Vector3(TEL_E, TEL_B, 0)]
		a.quad(p[0], p[1], p[2], p[3], nx, ux.call(p[0]), ux.call(p[1]), ux.call(p[2]), ux.call(p[3]))
	else:
		var c := Vector3(TEL_E, TEL_B, TEL_E)
		tri.call(Vector3(TEL_E, TEL_B, 0), c, nx, ux)
		tri.call(c, Vector3(0, TEL_B, TEL_E), nz, uz)
	return a.fecha()


## Roupa no varal entre as janelas de cima, lixeira, caixote, bicicleta: o que diz que alguém mora ali.
func _vida_nos_becos() -> void:
	var cores := [Color("c8bfae"), Color("7a8ea0"), Color("a86a58"), Color("d8cba0"), Color("6a7a64"), Color("e4ded0")]
	for q: Array in [[2, 9, "x"], [6, 4, "z"], [9, 6, "x"], [4, 13, "z"], [7, 16, "x"], [1, 3, "z"], [10, 11, "x"], [3, 7, "x"], [8, 14, "z"]]:
		var c := Vector3(GX + (int(q[1]) + 0.5) * CEL, 4.25, GZ + (int(q[0]) + 0.5) * CEL)
		var v := Vector3(1.2, 0, 0) if q[2] == "x" else Vector3(0, 0, 1.2)
		fio(c - v, c + v, 0.08, 0.007, liso(Color("b8ae98"), 0.9))
		for k in 3:
			pano(Vector2(0.52, 0.72 + 0.2 * _rnd.randf()), c + v * (-0.62 + 0.62 * k) - Vector3(0, 0.06, 0), 0.0 if q[2] == "x" else PI * 0.5, null, {"cor": cores[_rnd.randi() % 6], "dobras": 0.03, "atravessa": 0.35})
	for q: Array in [["metal_trash_can", 1.0, -13.4, 0.75], ["metal_trash_can", -33.0, -27.0, 0.75], ["metal_trash_can", 26.9, -49.2, 0.75], ["metal_trash_can", -14.9, -37.2, 0.75], ["wooden_crate_01", 9.0, -37.2, 0.5], ["wooden_crate_01", -23.1, -52.9, 0.5], ["wicker_basket_01", 30.9, -33.1, 0.4], ["barrel", -8.9, -57.0, 0.9], ["barrel", 33.0, -45.1, 0.9]]:
		modelo(q[0], Vector3(q[1], 0, q[2]), _rnd.randf() * TAU, {"alt": q[3]})


# ================================================================= as casas que se mexem
func _soma(g: Dictionary, me: Mesh, t: Transform3D, m: Material = null) -> void:
	for s in me.get_surface_count():
		var mt: Material = m if m != null else me.surface_get_material(s)
		if not g.has(mt):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			g[mt] = st
		(g[mt] as SurfaceTool).append_from(me, s, t)


func _soma_modelo(g: Dictionary, nome: String, t: Transform3D) -> void:
	var c := cena(nome)
	if c == null:
		return
	var n := c.instantiate() as Node3D
	var cx := caixa_de(n)
	var folga := _desempate_modelo(nome, cx.get_center(), cx.size)
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		_soma(g, mi.mesh, t * folga * n.transform * _ate(mi, n))
	n.free()


## Uma casa inteira (2,4 x 1,6 x 5,4 m, duas frentes, telhado) fundida numa malha só: cada uma vira um nó.
func _malha_casa(v: int) -> ArrayMesh:
	var g := {}
	var tipos: Array = [["porta", "duas", "larga", "arco"], ["duas", "larga", "porta", "duas"], ["larga", "arco", "duas", "larga"], ["porta_j", "duas", "porta", "uma"]][v]
	for f in 2:
		var b := Basis(Vector3.UP, PI * f)
		for k in 2:
			var tp: String = tipos[f * 2 + k]
			var t := Transform3D(b, b.z * MEIA)
			_soma(g, _malha_painel(tp, PAV * k), t * Transform3D(Basis.IDENTITY, Vector3(-1.2, 0, -0.08)), _m.tij_u)
			for q: Array in TIPOS[tp]:
				var p := t * Transform3D(Basis.IDENTITY, Vector3(q[0], PAV * k + float(q[3]), 0))
				if is_equal_approx(q[2], 2.4):
					_soma_modelo(g, "f02_vp_%d" % (1 + (v + f) % 4), p)
				else:
					_soma_modelo(g, _nome_janela(q), p)
					_soma(g, _quad(Vector2(q[1], q[2])), p * Transform3D(Basis.IDENTITY, Vector3(0, float(q[2]) * 0.5, -0.128)), _vivo(Vector2(q[1], q[2]), f * 2 + k))
		_soma_modelo(g, "f02_beiral", Transform3D(b.scaled_local(Vector3(0.6, 1, 1)), b.z * MEIA + Vector3(0, HB - 0.03, 0)))
		var cx := BoxMesh.new()
		cx.size = Vector3(2.4, 0.09, 0.07)
		_soma(g, cx, Transform3D(Basis.IDENTITY, b.z * (MEIA + 0.03) + Vector3(0, PAV, 0)), _m.laje)
	_soma(g, _telha_reta(), Transform3D(Basis.IDENTITY, Vector3(0, HB, 0)), _m.telha)
	var tampa := BoxMesh.new()                                         # testadas: aparecem quando a vizinha afunda
	tampa.size = Vector3(2.38, HB, 1.42)
	_soma(g, tampa, Transform3D(Basis.IDENTITY, Vector3(0, HB * 0.5, 0)), _m.preto)
	var out := ArrayMesh.new()
	for mt: Material in g:
		(g[mt] as SurfaceTool).commit(out)
		out.surface_set_material(out.get_surface_count() - 1, mt)
	return out


func _casas_moveis() -> void:
	var ms: Array[ArrayMesh] = []
	for v in 4:
		ms.append(_malha_casa(v))
	var i := 0
	for q: Dictionary in _dados["moveis"]:
		var eixo_x: bool = q["t"] == "N"
		var c := _centro(q["t"], int(q["l"]), int(q["c"]))
		var no := Node3D.new()
		no.position = c
		no.rotation.y = 0.0 if eixo_x else PI * 0.5
		add_child(no)
		var mi := MeshInstance3D.new()
		mi.mesh = ms[i % 4]
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		no.add_child(mi)
		var corpo := AnimatableBody3D.new()
		corpo.sync_to_physics = false
		var fo := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(2.44, HB + 0.6, 1.6)
		fo.shape = bx
		fo.position = Vector3(0, (HB + 0.6) * 0.5, 0)
		corpo.add_child(fo)
		no.add_child(corpo)
		var cerca := solido(_cx(Vector3(2.5, 9.0, 1.7) if eixo_x else Vector3(1.7, 9.0, 2.5)), Transform3D(Basis.IDENTITY, c + Vector3(0, 4.5, 0)), true)
		cerca.disabled = true                                          # só enquanto a casa anda: ninguém sobe de carona no telhado
		por("f02_trilho_casa", c + Vector3(0, 0.004, 0), no.rotation.y)
		var po := particulas("fumaca", c + Vector3(0, 0.25, 0), Vector3(2.6, 0.3, 1.9) if eixo_x else Vector3(1.9, 0.3, 2.6), 14)
		po.emitting = false
		var sobe: Array[int] = []
		for s: float in q["sobe"]:
			sobe.append(int(s))
		var h := {"no": no, "c": c, "x": eixo_x, "sobe": sobe, "alta": sobe[0] == 1, "y": 0.0 if sobe[0] == 1 else -DESCE, "po": po, "som": null, "cerca": cerca}
		no.position.y = h["y"]
		no.visible = h["alta"]
		_casas.append(h)
		i += 1


## Troca a planta. de_uma_vez = sem animação (carregar o jogo, robô).
func _mudar(e: int, de_uma_vez := false) -> void:
	_estado = e
	for m in _plantas_dia:
		m.albedo_texture = _tex_dia[e]
	for h in _casas:
		h["alta"] = h["sobe"][e] == 1
		if de_uma_vez:
			h["y"] = 0.0 if h["alta"] else -DESCE
			(h["no"] as Node3D).position.y = h["y"]
			(h["no"] as Node3D).visible = h["alta"]
			(h["cerca"] as CollisionShape3D).set_deferred("disabled", true)
	if de_uma_vez:
		for m in _mini:
			(m["no"] as Node3D).position.y = 0.0 if m["sobe"][e] == 1 else -float(m["h"])


## A casa espera quem está em cima do trilho sair.
func _tem_gente(h: Dictionary) -> bool:
	var d: Vector3 = main.player.global_position - (h["c"] as Vector3)
	var a := Vector2(absf(d.x), absf(d.z)) if h["x"] else Vector2(absf(d.z), absf(d.x))
	return a.x < 1.75 and a.y < 1.35 and d.y < 7.0


func _mexer_casas(delta: float) -> void:
	for h in _casas:
		var alvo := 0.0 if h["alta"] else -DESCE
		var y: float = h["y"]
		if is_equal_approx(y, alvo):
			if h["som"] != null:
				if is_instance_valid(h["som"]):
					(h["som"] as Node).queue_free()
				h["som"] = null
				(h["cerca"] as CollisionShape3D).set_deferred("disabled", true)
				(h["po"] as GPUParticles3D).emitting = false
				if (h["c"] as Vector3).distance_to(main.player.global_position) < 11.0:
					main.tremer(0.16, 0.25)
			continue
		if alvo > y and y < -DESCE + 0.02 and _tem_gente(h):
			continue
		var no: Node3D = h["no"]
		if h["som"] == null:
			no.visible = true
			(h["cerca"] as CollisionShape3D).set_deferred("disabled", false)
			(h["po"] as GPUParticles3D).emitting = true
			h["som"] = som3d("casa_mexe", (h["c"] as Vector3) + Vector3(0, 1.2, 0), -3.0, 26.0, false)
		var resto := absf(alvo - y)
		var vel := DESCE / TEMPO * clampf(minf(resto, DESCE - resto) * 1.6 + 0.25, 0.25, 1.25)
		y = move_toward(y, alvo, vel * delta)
		h["y"] = y
		no.position.y = y
		if is_equal_approx(y, -DESCE):
			no.visible = false


# ================================================================= a avenida
func _avenida() -> void:
	_rnd.seed = 1204
	var pt := func() -> String: return _terreo[_rnd.randi() % _terreo.size()]
	var pa := func() -> String: return _alto[_rnd.randi() % _alto.size()]
	var und := func(cs: Array, n: int) -> Array:
		var out := []
		for c: float in cs:
			var u := [c, pt.call()]
			for k in n - 1:
				u.append(pa.call())
			out.append(u)
		return out
	_fileira("z", -38.0, 1.0, -11.2, 9.2, und.call([-9.2, -5.0, -0.8, 3.4, 7.4], 2))
	_fileira("z", 38.0, -1.0, -11.2, 9.2, [[-9.6, "duas", "larga"], [6.8, "duas", "arco"]], {"vaos": [[-2.0, 1.15, 2.12]], "prof": 0.3, "telhado": false})
	var cs := []
	for k in 18:
		cs.append(-36.0 + 4.0 * k + (0.0 if k < 9 else 4.0))
	_fileira("x", 9.2, -1.0, -38.0, 38.0, und.call(cs, 3), {"andares": 3, "vaos": [[0.0, 4.0, 8.1]], "oclu": 0.2})
	_arco("x", Vector3(0, 0, 10.0), 4.0, 1.6, 8.1, 3.4, 4.3)
	placa("LARGO DO POSTE", Vector3(0, 5.05, 9.17), PI, 0.34, Color("e8dcc0"), "Oswald")
	# dois quarteirões no meio: a avenida vira duas ruas e um cruzamento em frente ao portão
	for q: Array in [[-29.0, -9.0, [-27.0, -23.0, -19.0, -15.0, -11.0]], [9.0, 25.0, [11.0, 15.0, 19.0, 23.0]]]:
		var x0: float = q[0]
		var x1: float = q[1]
		var op := {"prof": 0.2, "telhado": false}
		_fileira("x", -5.2, -1.0, x0, x1, und.call(q[2], 2), op)
		_fileira("x", 2.8, 1.0, x0, x1, und.call(q[2], 2), op)
		_fileira("z", x0, -1.0, -5.2, 2.8, und.call([-3.2, 0.8], 2), op)
		if x0 < 0.0:
			_fileira("z", x1, 1.0, -5.2, 2.8, [[-3.2, "duas", "-"], [0.8, "porta", "duas"]], op)
		else:
			_fileira("z", x1, 1.0, -5.2, 2.8, und.call([-3.2, 0.8], 2), op)
		bloqueio(Vector3(x1 - x0 - 0.3, HB, 7.6), Vector3((x0 + x1) * 0.5, HB * 0.5, -1.2))
		_oclusores.append(Transform3D(Basis.IDENTITY.scaled(Vector3(x1 - x0 - 0.4, HB - 0.1, 7.5)), Vector3((x0 + x1) * 0.5, HB * 0.5, -1.2)))
		_telhado(x0, -5.2, x1, 2.8, HB, 2.7, "x", 0.22, true)
		for k in 3:
			por("f02_chamine_v2", Vector3(lerpf(x0 + 4.4, x1 - 4.4, k * 0.5), HB + 2.35, -1.2), 0.0, Vector3.ONE * 1.15)
	# a janela do Magrelo: alta, de frente para o cruzamento
	var tv := Transform3D(_lado("z", 1.0), Vector3(-9.0, PAV, -3.2))
	peca(_malha_painel("larga"), tv * Transform3D(Basis.IDENTITY, Vector3(-1.2, 0, -0.08)), _m.tij)
	por_t("f02_vj_150", tv * Transform3D(Basis.IDENTITY, Vector3(0, 0.85, 0)))
	_vulto_m = _vivo(Vector2(1.5, 1.3), 0).duplicate()
	_vulto_m.set_shader_parameter("vulto", 1.0)
	_vulto_m.set_shader_parameter("forca", 1.5)
	malha(_quad(Vector2(1.5, 1.3)), tv * Transform3D(Basis.IDENTITY, Vector3(0, 1.5, -0.128)), _vulto_m)
	_vulto_l = luz(Vector3(-7.6, 3.4, -3.2), Color("fff0d8"), 0.22, 4.0)
	# coluna de cartazes no cruzamento, com a planta do dia em três lados
	var cc := Vector3(0, 0, -1.2)
	modelo("f02_coluna_cartaz", cc, 0.0, {"bruto": true, "colide": ""})
	var fc := CylinderShape3D.new()
	fc.radius = 0.95
	fc.height = 3.0
	solido(fc, Transform3D(Basis.IDENTITY, cc + Vector3(0, 1.5, 0)))
	for k in 3:
		var m := StandardMaterial3D.new()
		m.albedo_texture = _tex_dia[0]
		m.roughness = 0.85
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		malha(_curvo(0.724, 1.06, 1.136), Transform3D(Basis(Vector3.UP, TAU * k / 3.0), cc + Vector3(0, 1.80, 0)), m)
		_plantas_dia.append(m)
		quadro("vila_cartazes.jpg", cc + Basis(Vector3.UP, TAU * (k + 0.5) / 3.0) * Vector3(0, 1.62, 0.726), TAU * (k + 0.5) / 3.0, Vector2(0.36, 0.54), {"grade": Vector2i(4, 2), "i": [3, 0, 5][k]})
		var l := luz(cc + Basis(Vector3.UP, TAU * k / 3.0) * Vector3(0, 3.0, 1.35), Color("ffe0b0"), 0.8, 3.4)
		l.set_meta("base", 0.8)
		_lampadas.append(l)
	interagir(cc + Vector3(0, 1.6, 0), Vector3(1.9, 1.6, 1.9), "PLANTA DO DIA — LER", _ler_planta_dia)
	for q: Array in [[7.6, -6.4], [-7.6, -6.4], [7.6, 4.0], [-7.6, 4.0], [31.0, 4.4], [-33.6, -1.2]]:
		modelo("f02_poste_rua", Vector3(q[0], 0, q[1]), 0.4, {"bruto": true, "sombra": false})
		var l := luz(Vector3(q[0], 3.62, q[1]), Color("ffcf90"), 4.6, 15.0, true)
		l.set_meta("base", 4.6)
		l.distance_fade_begin = 110.0
		_lampadas.append(l)
	# a Casa 13 se anuncia de longe: chapa acesa, de topo, para as duas ruas
	caixa(Vector3(0.95, 0.72, 0.08), Vector3(37.40, 3.55, -3.55), _m.ferro, false)
	for s: float in [-1.0, 1.0]:
		quadro("vila_numeros.png", Vector3(37.40, 3.55, -3.55 + s * 0.045), 0.0 if s > 0.0 else PI, Vector2(0.84, 0.63), {"grade": Vector2i(8, 4), "i": 31, "brilho": 0.9, "alfa": true})
	por_t("f02_vp_13", Transform3D(_lado("z", -1.0), Vector3(38.0, 0, -2.0)))
	luz(Vector3(36.6, 2.9, -2.0), Color("ffd8a0"), 1.6, 6.0, true)
	_refletor(Vector3(33.2, 0, 2.6), Vector3(38.0, 4.2, -2.6), Color("cfe0ff"), 6.0, 13.0, 32.0)
	modelo("f02_bicicleta", Vector3(27.0, 0, 3.6), 0.3, {"alt": 1.05})
	modelo("painted_wooden_bench", Vector3(-31.0, 0, 8.4), PI, {"alt": 0.86})
	modelo("metal_trash_can", Vector3(-10.4, 0, 8.5), 0.3, {"alt": 0.8})
	modelo("wooden_crate_01", Vector3(26.4, 0, -9.9), 0.3, {"alt": 0.6})
	modelo("wooden_crate_01", Vector3(26.5, 0.6, -9.95), 0.7, {"alt": 0.45, "colide": ""})
	_acende(9.0, 14, 2.6, 9.5)


func _curvo(r: float, larg: float, alt: float) -> ArrayMesh:
	var a := Fita02Azulejo.new()
	var ps := [[], []]
	var ns := []
	var us := [[], []]
	for i in 15:
		var u := i / 14.0
		var t := (u - 0.5) * larg / r
		var d := Vector3(sin(t), 0, cos(t))
		ps[0].append(d * r + Vector3(0, alt * 0.5, 0))
		ps[1].append(d * r - Vector3(0, alt * 0.5, 0))
		ns.append(d)
		us[0].append(Vector2(u, 0))
		us[1].append(Vector2(u, 1))
	a.folha(ps, [ns, ns], us)
	return a.fecha()


func _ler_planta_dia() -> void:
	main.tocar("papel", -14.0)
	var t := "“Vale até a próxima badalada.”\n\nQuatro casas marcadas de vermelho: plantas, a primeira casa, varal e máquinas. O resto é parede. E a parede muda de lugar."
	if _sino_parado:
		t = "O sino parou. Esta é a folha A, e agora ela vale para sempre.\n\nPara sempre, aqui, é até alguém mexer nas máquinas."
	await main.ler("Planta do dia", t, [TV + "planta_dia_%d.jpg" % _estado], {"papel": "papel_branco"})
	main.anotar("planta_dia_b2", "Becos: os cartazes “PLANTA DO DIA” trocam junto com a vila. Olhar um deles logo depois da badalada.")


# ================================================================= b1 · largo do poste (E1)
func _largo() -> void:
	_rnd.seed = 34
	_fileira("x", 10.8, 1.0, -20.0, 20.0, [[-18.0, "porta", "duas", "arco"], [-14.0, "vitrine", "larga", "duas"], [-10.0, "porta_j", "duas", "arco"], [-6.0, "larga", "duas", "duas"],
		[6.0, "duas", "larga", "duas"], [10.0, "porta", "duas", "arco"], [14.0, "vitrine", "larga", "duas"], [18.0, "porta", "duas", "arco"]], {"andares": 3, "vaos": [[0.0, 4.0, 8.1]], "corpo": false, "telhado": false})
	_fileira("z", -20.0, 1.0, 10.8, 44.0, [[13.4, "porta", "duas", "duas"], [17.6, "vitrine", "larga", "arco"], [22.0, "duas", "duas", "duas"], [28.0, "", "larga", "duas"], [33.2, "porta", "duas", "arco"], [37.4, "larga", "duas", "duas"], [41.6, "porta_j", "larga", "duas"]],
		{"andares": 3, "vaos": [[28.0, 5.0, 2.7]], "oclu": 0.86})
	_fileira("z", 20.0, -1.0, 10.8, 16.0, [[13.4, "porta", "duas", "arco"]], {"andares": 3})
	_fileira("z", 20.0, -1.0, 24.0, 44.0, [[26.4, "duas", "duas", "duas"], [30.6, "porta", "larga", "arco"], [34.8, "larga", "duas", "duas"], [38.8, "porta", "duas", "arco"], [42.4, "duas", "larga", "duas"]], {"andares": 3})
	_fileira("x", 44.0, -1.0, -20.0, 20.0, [[-18.0, "duas", "duas", "arco"], [-14.0, "porta", "larga", "duas"], [-10.0, "larga", "duas", "duas"], [-6.0, "cega", "cega", "porta"], [-2.0, "cega", "cega", "duas"], [2.6, "cega", "larga", "duas"],
		[6.6, "porta", "duas", "arco"], [10.4, "larga", "duas", "duas"], [14.2, "porta", "larga", "duas"], [18.0, "duas", "duas", "arco"]], {"andares": 3})
	# faixa de laje rente às fachadas
	var lj := pbr("pavement_02", 2.2, Color("8f9096"))
	for q: Array in [[-20.0, 10.8, 20.0, 12.4], [-20.0, 42.4, 20.0, 44.0], [-20.0, 12.4, -18.4, 42.4], [18.4, 12.4, 20.0, 42.4]]:
		caixa(Vector3(q[2] - q[0], 0.012, q[3] - q[1]), Vector3((q[0] + q[2]) * 0.5, 0.006, (q[1] + q[3]) * 0.5), lj, false)
	# as três lojas
	_vitrine(Transform3D(_lado("x", 1.0), Vector3(-14.0, 0.5, 10.8)), 1, 0)
	_vitrine(Transform3D(_lado("x", 1.0), Vector3(14.0, 0.5, 10.8)), 2, 1)
	_vitrine(Transform3D(_lado("z", 1.0), Vector3(-20.0, 0.5, 17.6)), 3, 2)
	placa("BECOS", Vector3(0, 5.1, 10.83), 0.0, 0.62, Color("e8dcc0"), "Oswald")
	# o poste
	var c := Vector3(0, 0, 27.0)
	modelo("f02_poste_largo", c, 0.0, {"bruto": true, "colide": "", "sombra": false, "tinta": Color(0.52, 0.50, 0.47)})      # a luz mora dentro da lanterna
	var f := CylinderShape3D.new()
	f.radius = 2.3
	f.height = 0.6
	solido(f, Transform3D(Basis.IDENTITY, c + Vector3(0, 0.3, 0)))
	var f2 := CylinderShape3D.new()
	f2.radius = 0.6
	f2.height = 5.0
	solido(f2, Transform3D(Basis.IDENTITY, c + Vector3(0, 2.5, 0)))
	var lp := luz(c + Vector3(0, 6.2, 0), Color("ffcf94"), 9.0, 34.0, true)
	lp.set_meta("base", 9.0)
	lp.distance_fade_begin = 90.0
	_lampadas.append(lp)
	for k in 4:
		var a := k * PI * 0.5 + PI * 0.25
		var l := luz(c + Vector3(cos(a) * 1.5, 4.5, sin(a) * 1.5), Color("ffcf94"), 1.3, 9.0)
		l.set_meta("base", 1.3)
		_lampadas.append(l)
	# orelhão, bomba d'água, banco, floreira
	modelo("f02_orelhao", Vector3(10.4, 0, 20.5), -PI * 0.5, {"colide": "caixa"})
	interagir(Vector3(9.9, 1.45, 20.5), Vector3(0.45, 1.3, 1.1), "ORELHÃO — ESCUTAR", _escutar_orelhao)
	luz(Vector3(10.1, 2.0, 20.5), Color("bfe0ff"), 0.6, 2.6)
	modelo("f02_bomba_mao", Vector3(-12.6, 0, 34.6), PI * 0.5, {"bruto": true, "colide": ""})
	bloqueio(Vector3(1.3, 1.3, 0.9), Vector3(-12.2, 0.65, 34.6))
	modelo("painted_wooden_bench", Vector3(-17.6, 0, 38.9), PI * 0.5, {"alt": 0.86})
	modelo("painted_wooden_bench", Vector3(17.6, 0, 32.6), -PI * 0.5, {"alt": 0.86})
	modelo("metal_trash_can", Vector3(3.2, 0, 11.7), 0.3, {"alt": 0.8})
	modelo("planter_box_02", Vector3(16.4, 0, 42.2), 0.0, {"alt": 0.5})
	modelo("f02_bicicleta", Vector3(-8.3, 0, 11.7), PI * 0.5 + 0.08, {"alt": 1.05})
	modelo("wooden_crate_01", Vector3(-17.0, 0, 15.4), 0.3, {"alt": 0.45})
	interagir(Vector3(-19.7, 1.6, 22.0), Vector3(0.5, 1.4, 2.0), "JANELA ACESA — OLHAR", _ver_janela)
	# E1: dois lances de ferro pela parede sul, até a porta do segundo andar
	for k in 2:
		por("f02_lance_ferro", Vector3(-0.44 - 3.04 * k, 2.71 * (k + 1), 43.25), 0.0, Vector3(1, 0.944, 1))
	caixa(Vector3(2.4, 0.08, 1.2), Vector3(-6.2, 5.38, 43.3), pbr("metal_plate", 1.0, Color("5a6064"), {"rug": 0.5, "metal": 0.6}), false)
	guarda(Vector3(-7.4, 5.42, 42.72), Vector3(-5.0, 5.42, 42.72), _m.ferro)
	guarda(Vector3(-7.4, 5.42, 43.9), Vector3(-7.4, 5.42, 42.72), _m.ferro)
	for x: float in [-7.3, -5.1, -2.0]:
		caixa(Vector3(0.09, 5.4 if x < -3.0 else 2.7, 0.09), Vector3(x, 2.7 if x < -3.0 else 1.35, 42.80), _m.ferro, false)
	bloqueio(Vector3(8.4, 2.6, 1.2), Vector3(-3.4, 1.3, 43.35))
	passagem("E1", Vector3(1.0, 0.95, 43.1), Vector3(0.9, 1.8, 1.2), "ESCADA DE FERRO — SUBIR", Vector3(3.4, 0.05, 40.6), 0.20, Vector3(4.6, 1.9, 43.97), PI)
	_acende(9.5, 10, 2.8, 10.0)
	for q: Array in [[Vector3(-6.2, 7.9, 43.42), 3.2, 9.0], [Vector3(1.7, 3.2, 43.5), 2.6, 7.5]]:      # a escada de ferro tem luz própria
		por("f02_arandela", (q[0] as Vector3) + Vector3(0, 0, 0.50), PI)
		var le := luz(q[0], Color("ffd29a"), q[1], q[2], true)
		le.set_meta("base", q[1])
		_lampadas.append(le)
	_refletor(Vector3(-6.4, 0, 17.2), Vector3(-3.0, 5.6, 10.8), Color("ffd8a0"), 9.0, 16.0, 30.0)
	_refletor(Vector3(6.4, 0, 17.2), Vector3(3.0, 5.6, 10.8), Color("ffd8a0"), 9.0, 16.0, 30.0)
	_refletor(Vector3(13.4, 0, 23.4), Vector3(20.0, 13.4, 19.8), Color("ffe0b4"), 26.0, 30.0, 27.0)
	_refletor(Vector3(-14.6, 0, 40.2), Vector3(-20.0, 6.2, 34.6), Color("ffd8a0"), 7.0, 15.0, 32.0)
	_refletor(Vector3(14.2, 0, 38.4), Vector3(20.0, 6.0, 33.6), Color("ffd8a0"), 7.0, 15.0, 32.0)
	sonda(Vector3(0, 3.5, 27.4), Vector3(40, 12, 33), 0.7)
	zona("b1", Vector3(0, 9, 27.4), Vector3(40, 18, 33.2), {"piso": "concrete", "eco": [0.55, 0.5, 0.04, 0.55], "amb": "amb_vila", "amb_db": -24.0})


## Loja: caixa funda atrás do vidro com mercadoria de verdade. t = meio da base do vão; +Z para a rua.
func _vitrine(t: Transform3D, n: int, loja: int) -> void:
	por_t("f02_vl_%d" % n, t)
	var yaw := atan2(t.basis.z.x, t.basis.z.z)
	quadro("vila_letreiros.png", t * Vector3(0, 2.11, 0.112), yaw, Vector2(2.02, 0.3367), {"grade": Vector2i(1, 4), "i": loja, "alfa": true, "macio": true})
	var fundo := pbr("painted_plaster_wall", 1.1, [Color("c9a870"), Color("7a8a86"), Color("9a5f52")][loja], {"so_relevo": true})
	var mad := pbr("dark_wood", 1.0, Color("a88058"))
	for q: Array in [[Vector3(2.2, 2.1, 0.05), Vector3(0, 0.95, -1.05)], [Vector3(0.05, 2.1, 0.95), Vector3(-1.05, 0.95, -0.60)], [Vector3(0.05, 2.1, 0.95), Vector3(1.05, 0.95, -0.60)], [Vector3(2.2, 0.05, 0.95), Vector3(0, 1.98, -0.60)]]:
		peca(_cubo(), t * Transform3D(Basis.IDENTITY.scaled(q[0]), q[1]), fundo)
	peca(_cubo(), t * Transform3D(Basis.IDENTITY.scaled(Vector3(2.2, 0.06, 0.95)), Vector3(0, 0.0, -0.60)), mad)
	malha(_quad(Vector2(2.0, 1.9)), t * Transform3D(Basis.IDENTITY, Vector3(0, 0.95, -0.10)), vidro(Color(0.75, 0.88, 0.92, 0.07)))
	luz(t * Vector3(0, 1.70, -0.55), Color("ffdca4"), 1.5, 2.6).light_specular = 0.2
	var poe := func(nome: String, p: Vector3, g: float, o: Dictionary) -> void:
		o["colide"] = ""
		modelo(nome, t * p, yaw + g, o)
	match loja:
		0:
			for k in 2:
				peca(_cubo(), t * Transform3D(Basis.IDENTITY.scaled(Vector3(1.9, 0.03, 0.34)), Vector3(0, 0.62 + 0.46 * k, -0.86)), mad)
			for k in 5:
				poe.call("f02_pao", Vector3(-0.76 + 0.38 * k, 0.64, -0.86), 0.5 * k, {"alt": 0.13})
				poe.call("croissant", Vector3(-0.70 + 0.35 * k, 1.10, -0.86), 1.1 * k, {"alt": 0.07})
			for k in 3:
				poe.call("wicker_basket_01", Vector3(-0.66 + 0.66 * k, 0.03, -0.42), 0.4 * k, {"alt": 0.20})
				poe.call("f02_pao", Vector3(-0.66 + 0.66 * k, 0.17, -0.42), 0.9 * k + 0.4, {"alt": 0.15})
		1:
			peca(_cubo(), t * Transform3D(Basis.IDENTITY.scaled(Vector3(1.9, 0.30, 0.30)), Vector3(0, 0.18, -0.84)), mad)
			for k in 5:
				poe.call("alarm_clock_01", Vector3(-0.76 + 0.38 * k, 0.33, -0.84), 0.12 * (k - 2), {"alt": 0.17})
			for k in 3:
				poe.call("mantel_clock_01", Vector3(-0.60 + 0.60 * k, 0.03, -0.38), 0.10 * (1 - k), {"alt": 0.27})
			for k in 3:
				poe.call("wall_clock", Vector3(-0.62 + 0.62 * k, 0.92 + 0.22 * (k % 2), -1.00), 0.0, {"alt": 0.42})
		_:
			poe.call("f02_maneq_1", Vector3(-0.42, 0.03, -0.62), 0.25, {"alt": 1.72})
			poe.call("f02_casaco_2", Vector3(0.48, 0.03, -0.66), -0.2, {"alt": 1.62})
			poe.call("vintage_suitcase", Vector3(0.02, 0.03, -0.32), 0.3, {"alt": 0.26})


func _escutar_orelhao() -> void:
	main.tocar("orelhao_gancho", -8.0)
	if main.marcado("letra_b1"):
		await main.ler("Orelhão sem fio", "Encosto no ouvido. Um tom de discar, comprido, como se alguém estivesse discando e nunca terminasse.", [], {"papel": "papel_velho"})
		return
	main.marcar("letra_b1")
	await main.ligacao([
		["", "Alô? ...Não tem fio nesse telefone."],
		["voz", "Que letra bonita a sua."],
		["", "Eu não escrevi nada aqui."],
		["voz", "Ainda não. Mas a gente guarda lugar para letra bonita."],
		["voz", "Temos casa. Temos mesa. Falta quem assine."],
		["", "Obrigada. Eu tô só de passagem."],
		["voz", "Foi o que o primeiro disse."],
	], "voz")
	main.anotar("orelhao_b1", "Orelhão do largo: sem fio. A voz elogiou a minha letra e disse que falta quem assine.")


func _ver_janela() -> void:
	await main.ler("Janela acesa", "Tem uma cortina fina atrás do vidro, uma luz amarela, uma mesa. Tudo arrumado como se alguém tivesse levantado agora.\n\nJá é a terceira janela que eu olho. Todas acesas. Nenhuma com ninguém.", [], {"papel": "papel_branco"})


# ================================================================= b7 · barraca 1, na varanda
func _barraca1() -> void:
	var mt := pbr("plastered_wall_04", 2.4, Color("8d7a64"))
	var mf := pbr("weathered_planks", 1.5, Color("a08a6c"))
	piso(-28.2, 25.3, -19.9, 30.7, 0.02, mf, 0.3)
	teto(-28.2, 25.3, -20.0, 30.7, 2.72, pbr("raw_plank_wall", 1.6, Color("8a7458")), 0.2)
	parede(Vector3(-28, 0, 25.5), Vector3(-28, 0, 30.5), 2.75, 0.25, mt)
	parede(Vector3(-28, 0, 25.5), Vector3(-20.1, 0, 25.5), 2.75, 0.25, mt)
	parede(Vector3(-28, 0, 30.5), Vector3(-20.1, 0, 30.5), 2.75, 0.25, mt)
	for z: float in [25.72, 27.0, 29.0, 30.28]:                        # colunas da varanda (vão central de 1,9 m)
		cilindro(0.075, 2.7, Vector3(-20.12, 1.35, z), _m.creme, true, Vector3.ZERO, 0.06)
		caixa(Vector3(0.22, 0.10, 0.22), Vector3(-20.12, 2.62, z), _m.creme, false)
	for q: Array in [[25.72, 27.0], [29.0, 30.28]]:
		caixa(Vector3(0.09, 0.06, float(q[1]) - float(q[0])), Vector3(-20.12, 0.92, (float(q[0]) + float(q[1])) * 0.5), _m.creme, true)
		for k in 7:
			caixa(Vector3(0.035, 0.80, 0.035), Vector3(-20.12, 0.48, lerpf(q[0], q[1], (k + 1) / 8.0)), _m.creme, false)
		bloqueio(Vector3(0.1, 0.95, float(q[1]) - float(q[0])), Vector3(-20.12, 0.47, (float(q[0]) + float(q[1])) * 0.5), Vector3.ZERO, true)
	barraca(Vector3(-25.4, 0.02, 28.0), PI * 0.5)
	modelo("Lantern_01", Vector3(-23.2, 0.02, 26.5), 0.4, {"alt": 0.34, "colide": ""})
	luz(Vector3(-23.2, 0.35, 26.5), Color("ffc27a"), 0.9, 4.0)
	luz(Vector3(-23.6, 2.3, 28.4), Color("ffcf8a"), 1.5, 7.0, true)
	modelo("Rockingchair_01", Vector3(-22.2, 0.02, 29.7), 2.3, {"alt": 1.0})
	modelo("vintage_suitcase", Vector3(-27.4, 0.02, 29.8), 0.4, {"alt": 0.42})
	modelo("wicker_basket_02", Vector3(-21.4, 0.02, 26.1), 0.4, {"alt": 0.32})
	quadro("papel_pautado.jpg" if ResourceLoader.exists(TX + "papel_pautado.jpg") else "vila_contrato.jpg", Vector3(-27.86, 1.45, 26.4), PI * 0.5, Vector2(0.30, 0.42))
	interagir(Vector3(-27.6, 1.35, 26.4), Vector3(0.5, 1.0, 1.0), "RECADO DA BARRACA — LER", _ler_recado)
	zona("b7", Vector3(-24, 1.8, 28), Vector3(8, 3.6, 5.4), {"piso": "wood", "eco": [0.2, 0.85, 0.02, 0.4], "amb": "amb_vila", "amb_db": -28.0})


func _ler_recado() -> void:
	await main.ler("Recado aos espectadores imaginários", "Pregado na parede da varanda, um papel amassado:\n\n“Oi, quem estiver vendo isso depois. A barraca tá de pé, a luz tá ligada e eu tô com a câmera na mão. Se você for eu daqui a uns anos: eu não desisti.”\n\nA letra é bonita. Deve ser de quem chegou antes de mim.", [], {"papel": "papel_pautado", "letra": "mao"})
	main.anotar("recado_b7", "Recado na varanda: alguém morou aqui antes. A barraca é de chegar e ficar.")


# ================================================================= casas grandes: casca, porta, pendente
func _quarto(x0: float, z0: float, x1: float, z1: float, h: float, m: Material, o := {}, vaos := {}, pular := "") -> void:
	piso(x0 - 0.3, z0 - 0.3, x1 + 0.3, z1 + 0.3, 0.012, o.get("piso", m), 0.4)
	if not "t" in pular:
		teto(x0 - 0.3, z0 - 0.3, x1 + 0.3, z1 + 0.3, h, o.get("teto", m), 0.3)
	if not "n" in pular:
		parede(Vector3(x0, 0, z0), Vector3(x1, 0, z0), h, 0.3, m, vaos.get("n", []), o)
	if not "e" in pular:
		parede(Vector3(x1, 0, z0), Vector3(x1, 0, z1), h, 0.3, m, vaos.get("e", []), o)
	if not "s" in pular:
		parede(Vector3(x1, 0, z1), Vector3(x0, 0, z1), h, 0.3, m, vaos.get("s", []), o)
	if not "w" in pular:
		parede(Vector3(x0, 0, z1), Vector3(x0, 0, z0), h, 0.3, m, vaos.get("w", []), o)


func _teto_furado(x0: float, z0: float, x1: float, z1: float, y: float, m: Material, f: Rect2, esp := 0.3) -> void:
	teto(x0, z0, x1, f.position.y, y, m, esp)
	teto(x0, f.end.y, x1, z1, y, m, esp)
	var e := 0.004 if y > 6.0 else 0.0                  # o assoalho do sótão recua 4 mm na boca do alçapão: a beirada é a do forro
	teto(x0, f.position.y, f.position.x - e, f.end.y, y, m, esp)
	teto(f.end.x + e, f.position.y, x1, f.end.y, y, m, esp)


## Pele de tijolo por fora da casa (só se vê da torre, da água-furtada e do beco de serviço). lados = "nslo" que recebem.
func _casca(x0: float, z0: float, x1: float, z1: float, h: float, lados := "nslo") -> void:
	if "n" in lados:
		caixa(Vector3(x1 - x0 + 0.7, h, 0.12), Vector3((x0 + x1) * 0.5, h * 0.5, z0 - 0.22), _m.tij, false)
	if "s" in lados:
		caixa(Vector3(x1 - x0 + 0.7, h, 0.12), Vector3((x0 + x1) * 0.5, h * 0.5, z1 + 0.22), _m.tij, false)
	if "l" in lados:
		caixa(Vector3(0.12, h, z1 - z0 + 0.7), Vector3(x1 + 0.22, h * 0.5, (z0 + z1) * 0.5), _m.tij, false)
	if "o" in lados:
		caixa(Vector3(0.12, h, z1 - z0 + 0.7), Vector3(x0 - 0.22, h * 0.5, (z0 + z1) * 0.5), _m.tij, false)


## Porta centrada em c. eixo "x" = parede que corre em X; "z" = parede em Z.
func _porta(c: Vector3, eixo: String, larg: float, o := {}) -> Fita02Porta:
	var oo: Dictionary = {"alt": 2.4, "mat": pbr("dark_wood", 1.1, Color("8c6a48"))}.merged(o, true)
	oo["larg"] = larg
	return porta(c, 0.0 if eixo == "x" else -PI * 0.5, oo)


func _pode_varal() -> bool:
	return main.marcado("planta_vigente")


func _pode_abrir_b9() -> bool:
	return main.marcado("b9_aberta")


## Luminária esmaltada pendurada do teto.
func _pendente(p: Vector3, teto_y: float, esmalte: Color, energia: float, alcance: float, cor := Color("ffdca8"), raio := 0.30) -> OmniLight3D:
	cilindro(raio, 0.20, p + Vector3(0, 0.02, 0), liso(esmalte, 0.35, 0.1), false, Vector3.ZERO, raio * 0.24)
	cilindro(raio * 0.94, 0.010, p - Vector3(0, 0.070, 0), liso(Color("d8cfb8"), 0.6, 0.0, 0.22), false)
	esfera(Vector3(0.05, 0.065, 0.05), p - Vector3(0, 0.085, 0), liso(cor, 0.5, 0.0, 5.0))
	cilindro(0.045, 0.10, p + Vector3(0, 0.16, 0), _m.ferro, false)
	cilindro(0.008, teto_y - p.y - 0.2, Vector3(p.x, (teto_y + p.y + 0.2) * 0.5, p.z), _m.preto, false)
	var l := luz(p - Vector3(0, 0.24, 0), cor, energia, alcance, true)
	l.set_meta("base", energia)
	_lampadas.append(l)
	return l


# ================================================================= b3 · Casa das plantas (RAM-502): o ateliê
func _casa_plantas() -> void:
	var cal := pbr("plastered_wall_04", 2.4, Color("cabfa4"))
	var lam := pbr("painted_plaster_wall", 0.9, Color("33503f"), {"so_relevo": true, "rug": 0.7})
	var mad := pbr("dark_wood", 1.1, Color("b08a60"))
	_quarto(-54, -40, -38, -26, 6.0, cal, {"piso": pbr("herringbone_parquet", 1.5, Color("a8875e")), "rodape": lam, "alt_rodape": 0.82}, {"e": [{"em": 2.0, "larg": 2.3, "alt": 2.75}]}, "t")
	var furo := Rect2(-49.0, -35.0, 6.0, 4.0)
	_teto_furado(-54.3, -40.3, -37.7, -25.7, 6.0, cal, furo)
	_casca(-54, -40, -38, -26, 6.9, "nso")
	for q: Array in [[Vector3(16.8, 0.6, 0.3), Vector3(-46, 6.6, -40.15)], [Vector3(16.8, 0.6, 0.3), Vector3(-46, 6.6, -25.85)], [Vector3(0.3, 0.6, 14.4), Vector3(-54.15, 6.6, -33)], [Vector3(0.3, 0.6, 14.4), Vector3(-37.95, 6.6, -33)]]:
		caixa(q[0], q[1], _m.tij, false)
	piso(-54.0, -40.0, -38.1, -26.0, 6.32, _m.zinco, 0.02)
	# lanternim: gola, caixilho branco e vidro. Dá para ver as lâmpadas do céu.
	for q: Array in [[Vector3(6.2, 1.1, 0.12), Vector3(-46, 6.5, -35.02)], [Vector3(6.2, 1.1, 0.12), Vector3(-46, 6.5, -30.98)], [Vector3(0.12, 1.1, 4.1), Vector3(-49.02, 6.5, -33)], [Vector3(0.12, 1.1, 4.1), Vector3(-42.98, 6.5, -33)]]:
		caixa(q[0], q[1], _m.creme, false)
	for k in 7:
		caixa(Vector3(0.055, 0.08, 4.1), Vector3(-49.0 + k, 7.02, -33), _m.creme, false)
	for k in 5:
		caixa(Vector3(6.1, 0.06, 0.055), Vector3(-46, 7.02, -35.0 + k), _m.creme, false)
	caixa(Vector3(6.0, 0.012, 4.0), Vector3(-46, 7.07, -33), vidro(Color(0.55, 0.70, 0.95, 0.10)), false, Vector3.ZERO, "vidro")
	for q: Array in [[Vector3(15.7, 0.06, 0.05), Vector3(-46, 0.85, -39.82)], [Vector3(15.7, 0.06, 0.05), Vector3(-46, 0.85, -26.18)], [Vector3(0.05, 0.06, 13.7), Vector3(-53.82, 0.85, -33)]]:
		caixa(q[0], q[1], mad, false)
	# as 13 pranchas, cada uma com a sua luz
	for k in 5:
		_prancha(k + 1, Vector3(-51.0 + k * 2.5, 1.90, -39.82), 0.0)
	for k in 4:
		_prancha(k + 6, Vector3(-53.82, 1.90, -36.9 + k * 2.6), PI * 0.5)
	for k in 4:
		_prancha(k + 10, Vector3(-50.0 + k * 2.6, 1.90, -26.18), PI)
	_maquete(Vector3(-46.0, 0.0, -33.0))
	for q: Array in [[-51.2, -37.0, true], [-41.2, -37.0, false], [-51.2, -29.0, false], [-41.2, -29.0, true]]:
		_globo(Vector3(q[0], 4.1, q[1]), 6.0, 2.1, 10.5, q[2])
	var luar := foco(Vector3(-46.8, 10.6, -33.6), Vector3(-46, 0.9, -33), Color("9dbcff"), 16.0, 16.0, 17.0, true)      # o luar entra pela claraboia
	luar.light_volumetric_fog_energy = 2.0
	facho(Vector3(-46.2, 7.0, -33.1), Vector3(-46, 0.95, -33), 1.9, 2.1, Color("8fb0ff"), 0.055)
	for x: float in [-47.0, -45.0]:
		_pendente(Vector3(x, 3.05, -33.0), 7.0, Color("20443a"), 1.05, 9.0)
	# pranchetas, mapoteca, rolos
	modelo("f02_prancheta", Vector3(-41.0, 0.012, -28.0), PI * 0.5 + 0.12, {"bruto": true})
	modelo("painted_wooden_stool", Vector3(-42.1, 0.012, -27.9), 0.4, {"alt": 0.68})
	var bp := Basis(Vector3.UP, PI * 0.5 + 0.12) * Basis(Vector3.RIGHT, deg_to_rad(-76.0))
	_entregue(TX + "vila_orcamento.jpg", Transform3D(bp, Vector3(-41.0, 1.055, -28.0)), Vector2(0.62, 0.845))
	interagir(Vector3(-41.0, 1.2, -28.0), Vector3(0.9, 0.5, 1.2), "ORÇAMENTO DA VILA — LER", _ler_orcamento)
	var lm := modelo("desk_lamp_arm_01", Vector3(-41.40, 1.105, -28.52), PI * 0.8, {"alt": 0.5, "colide": ""})
	lm.basis = Basis(Vector3.BACK, -0.23) * lm.basis                   # em pé na tábua inclinada
	luz(Vector3(-41.0, 1.60, -28.2), Color("ffe0b0"), 0.9, 2.6)
	for k in 2:
		modelo("f02_mapoteca", Vector3(-38.75, 0.012, -34.4 + k * 1.46), -PI * 0.5, {"bruto": true})
	for q: Array in [[-38.9, -34.7, 0.2], [-38.6, -33.0, -0.1], [-39.0, -32.6, 0.4]]:
		cilindro(0.035, 0.95, Vector3(q[0], 1.10, q[1]), pbr("rough_linen", 0.5, Color("e6dcc4")), false, Vector3(PI * 0.5, q[2], 0))
	modelo("wicker_basket_02", Vector3(-39.0, 0.012, -31.0), 0.4, {"alt": 0.5})
	for k in 6:
		cilindro(0.030, 0.95, Vector3(-39.0 + 0.09 * cos(k * 1.05), 0.62, -31.0 + 0.09 * sin(k * 1.05)), pbr("rough_linen", 0.5, Color("e9e0ca") if k % 2 else Color("9fb4c8")), false, Vector3(0.10 * sin(k * 2.1), 0, 0.12 * cos(k * 1.7)))
	# latas do céu: o que sobrou da primeira demão
	for k in 5:
		var p := Vector3(-52.9 + 0.36 * (k % 3) + 0.18 * float(k / 3), 0.012 + 0.27 * float(k / 3), -27.0)
		cilindro(0.15, 0.26, p + Vector3(0, 0.13, 0), liso(Color("8e9498"), 0.35, 0.6), k == 1)
		cilindro(0.152, 0.13, p + Vector3(0, 0.12, 0), liso(Color("3d6fb8"), 0.5), false)
	placa("CÉU · 1ª DEMÃO", Vector3(-52.5, 0.95, -26.17), PI, 0.10, Color("e9e0ca"), "SpecialElite-Regular")
	# a mesa do carimbo
	modelo("painted_wooden_table", Vector3(-39.5, 0.012, -36.0) + Vector3(0, 0, 5.6), PI * 0.5, {"alt": 0.78})
	modelo("f02_carimbo", Vector3(-39.55, 0.79, -30.4), -PI * 0.5, {"bruto": true, "colide": ""})
	luz(Vector3(-39.9, 1.75, -30.4), Color("ffdca8"), 0.8, 2.6)
	interagir(Vector3(-39.6, 1.1, -30.4), Vector3(0.7, 0.7, 1.2), "CARIMBO DA PLANTA VIGENTE", _carimbar)
	sonda(Vector3(-46, 2.6, -33), Vector3(15.8, 6.4, 13.8), 0.5)
	zona("b3", Vector3(-46, 3, -33), Vector3(16, 6, 14), {"piso": "wood", "eco": [0.28, 0.72, 0.02, 0.4], "amb": "amb_vila", "amb_db": -26.0})


## Papel deitado ou inclinado com transformação livre (o quadro() só gira em pé).
func _entregue(arq: String, t: Transform3D, tam: Vector2, lote_ := "") -> void:
	peca(_quad(Vector2.ONE), t * Transform3D(Basis.IDENTITY.scaled(Vector3(tam.x, tam.y, 1.0)), Vector3.ZERO), imagem(arq), lote_)


func _prancha(i: int, em: Vector3, yaw: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	caixa(Vector3(1.28, 1.90, 0.05), em, pbr("dark_wood", 1.1, Color("b08a60")), false, Vector3(0, yaw, 0))
	peca(_quad(Vector2(1.0, 1.0)), Transform3D(b.scaled_local(Vector3(1.74 * _asp_prancha(), 1.74, 1.0)), em + b.z * 0.030), _papel_prancha(TV + "planta_%02d.jpg" % i))
	por("f02_luz_quadro", em + Vector3(0, 0.99, 0) + b.z * 0.02, yaw, Vector3.ONE * 1.6)
	var l := luz(em + b * Vector3(0, 0.80, 0.85), Color("ffe2b4"), 0.42, 3.4)
	l.light_specular = 0.1
	interagir(em + b * Vector3(0, -0.1, 0.30), Vector3(1.2, 1.7, 0.5), "PLANTA %02d — LER O PONTO" % i, _ler_ponto.bind(i))


var _asp := 0.0

func _asp_prancha() -> float:
	if _asp <= 0.0:
		var t: Texture2D = load(TV + "planta_01.jpg")
		_asp = float(t.get_width()) / t.get_height()
	return _asp


## Papel vegetal amarelado: sem isso a luz do quadro apaga o traço.
func _papel_prancha(arq: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(arq)
	m.albedo_color = Color("b8ae98")
	m.roughness = 0.95
	m.metallic_specular = 0.1
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


func _ler_ponto(i: int) -> void:
	main.tocar("papel", -14.0)
	await main.ler("Ponto amarelo — planta %02d" % i, "Rodapé impresso: “LEVANTADA EM %s”.\n\nNo ponto amarelo, a lápis: %s." % [RODAPE[i], PONTO[i]], [TV + "ponto_%02d.jpg" % i], {"papel": "papel_velho"})


func _ler_orcamento() -> void:
	main.tocar("papel", -14.0)
	await main.ler("Orçamento da vila", "Mil duzentas e quatro janelas com luz. Mil duzentas e quatro lâmpadas. Moradores: zero, “a contratar”.\n\nE o céu está na lista. Duzentas e quatorze latas, primeira demão. A segunda foi cancelada.\n\nAlguém circulou de vermelho e perguntou do lado: “é tinta?”\n\nÉ. Eu vi a marca do rolo lá no Pátio.", [TX + "vila_orcamento.jpg"], {"papel": "papel_velho"})
	main.anotar("orcamento_b3", "Casa das plantas: no orçamento da vila o céu está contado em latas de tinta. 214, primeira demão.")


func _carimbar() -> void:
	if main.trocando or not main.livre():
		return
	if main.marcado("planta_vigente"):
		await main.ler("Carimbo da planta vigente", "Já está carimbado: a prancha 09. A vigente é a do ponto mais novo — 14/02/5912, escrito à mão, não o rodapé.", [], {"papel": "papel"})
		return
	var opcoes: Array = []
	for i in 13:
		opcoes.append("%02d" % (i + 1))
	opcoes.append("Ainda não sei")
	var op: int = await main.escolher("Qual prancha está valendo?", opcoes, {"texto": "O rodapé mente. O ponto amarelo não. Qual das treze está valendo hoje?"})
	if op < 0 or op == 13:
		return
	if op == 8:
		main.marcar("planta_vigente")
		main.tocar("acerto", -6.0)
		main.diario("502")
		await main.ler("Carimbado", "Bati o carimbo.\n\nPLANTA 09 — é ela que está valendo. O rodapé jurava que era velha, de 06/08/5911. Mas o ponto amarelo, escrito à mão, diz 14/02/5912. É o mais novo de todos.\n\nPor que será que eles deixam o rodapé mentir assim? ... Ah. Pra ver se a gente confia no que está impresso.", [], {"papel": "papel_pautado"})
		main.pista("b3", "d5")
		_atualizar_objetivo()
	else:
		main.tocar("erro", -8.0)
		main.legenda("O carimbo recusa a prancha %02d. Volto a ler os pontos amarelos." % (op + 1), 3.5)


# ------------------------------------------------------------------ a maquete: a vila inteira em 1:50, e ela se mexe junto
const MK := 0.02
const MQ_ALTO := 0.90
var _mq := Vector3.ZERO
var _boneca: Node3D

func _mapa(p: Vector3) -> Vector3:
	return _mq + Vector3(p.x - 5.0, p.y, p.z + 17.0) * MK


## Miniatura de uma casa dos becos (em metros de verdade; quem usa escala por MK).
func _malha_mini() -> ArrayMesh:
	var corpo := SurfaceTool.new()
	corpo.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cx := BoxMesh.new()
	cx.size = Vector3(2.4, HB, 1.6)
	corpo.append_from(cx, 0, Transform3D(Basis.IDENTITY, Vector3(0, HB * 0.5, 0)))
	var tel := SurfaceTool.new()
	tel.begin(Mesh.PRIMITIVE_TRIANGLES)
	tel.append_from(_telha_reta(), 0, Transform3D.IDENTITY.translated(Vector3(0, HB, 0)))
	var jan := SurfaceTool.new()
	jan.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f in 2:
		for x: float in [-0.6, 0.6]:
			for y: float in [1.45, 4.15]:
				jan.append_from(_quad(Vector2(0.62, 1.25)), 0, Transform3D(Basis(Vector3.UP, PI * f), Vector3(x, y, 0.83 if f == 0 else -0.83)))
	var m := corpo.commit()
	tel.commit(m)
	jan.commit(m)
	m.surface_set_material(0, liso(Color("2b2523"), 0.45))
	m.surface_set_material(1, liso(Color("6a727c"), 0.6))
	m.surface_set_material(2, liso(Color("ffc56a"), 0.5, 0.0, 0.95))
	return m


func _maquete(c: Vector3) -> void:
	_mq = c + Vector3(0, MQ_ALTO, 0)
	var mad := pbr("dark_wood", 1.1, Color("b08a60"))
	caixa(Vector3(2.62, 0.20, 2.70), c + Vector3(0, MQ_ALTO - 0.11, 0), mad)
	caixa(Vector3(2.40, 0.012, 2.48), c + Vector3(0, MQ_ALTO - 0.006, 0), liso(Color("3a3f47"), 0.55), false)
	for q: Array in [[Vector3(2.62, 0.05, 0.06), Vector3(0, 0, -1.32)], [Vector3(2.62, 0.05, 0.06), Vector3(0, 0, 1.32)], [Vector3(0.06, 0.05, 2.70), Vector3(-1.28, 0, 0)], [Vector3(0.06, 0.05, 2.70), Vector3(1.28, 0, 0)]]:
		caixa(q[0], c + (q[1] as Vector3) + Vector3(0, MQ_ALTO + 0.012, 0), mad, false)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			caixa(Vector3(0.12, MQ_ALTO - 0.2, 0.12), c + Vector3(sx * 1.18, (MQ_ALTO - 0.2) * 0.5, sz * 1.22), mad, false)
	bloqueio(Vector3(2.62, 1.0, 2.70), c + Vector3(0, 0.5, 0))
	var me := _malha_mini()
	var e := Vector3.ONE * MK
	var ts: Array[Transform3D] = []
	for k: String in _fixas:
		var q: Array = _fixas[k]
		ts.append(Transform3D(Basis(Vector3.UP, 0.0 if q[0] == "N" else PI * 0.5).scaled(e), _mapa(_centro(q[0], q[1], q[2]))))
	repetir(me, ts)
	var tc: Array[Transform3D] = []
	for p in _cunhais:
		tc.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.6, HB + 0.5, 1.6) * MK), _mapa(p + Vector3(0, (HB + 0.5) * 0.5, 0))))
	repetir(_cubo(), tc, liso(Color("241f1d"), 0.45))
	for h in _casas:
		var mi := MeshInstance3D.new()
		mi.mesh = me
		mi.transform = Transform3D(Basis(Vector3.UP, 0.0 if h["x"] else PI * 0.5).scaled(e), _mapa(h["c"]))
		var no := Node3D.new()
		add_child(no)
		no.add_child(mi)
		_mini.append({"no": no, "sobe": h["sobe"], "h": DESCE * MK})
	# casas grandes, torre, poste, quarteirões
	var tj := liso(Color("2b2523"), 0.45)
	var tl := liso(Color("6a727c"), 0.6)
	var raiz := Transform3D(Basis.IDENTITY.scaled(e), _mq + Vector3(-5.0, 0, 17.0) * MK)
	for q: Array in [[4, -78, 24, -62, 6.3, 4.6, "x", false], [-52, -22, -38, -10, 4.4, 2.6, "x", true], [38, -8, 52, 4, 4.4, 2.6, "x", true], [20, 16, 28, 24, 19.9, 2.0, "x", true], [-29, -5.2, -9, 2.8, 5.4, 2.7, "x", true], [9, -5.2, 25, 2.8, 5.4, 2.7, "x", true],
		[-38, 9.2, -2, 10.8, 8.1, 0.8, "x", false], [2, 9.2, 38, 10.8, 8.1, 0.8, "x", false], [-20, 44, 20, 45.6, 8.1, 0.8, "x", false], [-21.6, 10.8, -20, 44, 8.1, 0.8, "z", false], [20, 24, 21.6, 44, 8.1, 0.8, "z", false], [20, 10.8, 21.6, 16, 8.1, 0.8, "z", false]]:
		var tam := Vector3(float(q[2]) - float(q[0]), q[4], float(q[3]) - float(q[1]))
		caixa(tam * MK, _mapa(Vector3((float(q[0]) + float(q[2])) * 0.5, float(q[4]) * 0.5, (float(q[1]) + float(q[3])) * 0.5)), tj, false)
		_mini_vidros(q[0], q[1], q[2], q[3], q[4])
		_telhado(q[0], q[1], q[2], q[3], q[4], q[5], q[6], 0.3, q[7], tj, raiz, tl)
	for q: Array in [[Vector3(26, 5, 0.6), Vector3(51, 2.5, -34)], [Vector3(26, 5, 0.6), Vector3(51, 2.5, -12)], [Vector3(0.6, 5, 22), Vector3(64, 2.5, -23)], [Vector3(16, 6, 0.6), Vector3(-46, 3, -40)], [Vector3(16, 6, 0.6), Vector3(-46, 3, -26)], [Vector3(0.6, 6, 14), Vector3(-54, 3, -33)]]:
		caixa((q[0] as Vector3) * MK, _mapa(q[1]), tj, false)
	caixa(Vector3(2.6, 0.9, 2.7) * MK, _mapa(Vector3(-46, 0.45, -33)), liso(Color("8a6a46"), 0.6), false)      # a mesinha dentro da casinha
	cilindro(0.004, 0.13, _mapa(Vector3(0, 3.2, 27)), _m.ferro, false)
	esfera(Vector3.ONE * 0.011, _mapa(Vector3(0, 6.8, 27)), liso(Color("ffd08a"), 0.4, 0.0, 5.0))
	esfera(Vector3.ONE * 0.012, _mapa(Vector3(24, 18.4, 20)), liso(Color("c89a4a"), 0.3, 0.8, 0.6))
	var alf := liso(Color("c23a2c"), 0.35)
	for q: Vector3 in [Vector3(-46, 6.2, -39.6), Vector3(14, 11.1, -70), Vector3(51, 5.2, -12), Vector3(-45, 7.2, -16)]:                       # alfinete vermelho nas quatro casas
		cilindro(0.0022, 0.07, _mapa(q) + Vector3(0, 0.035, 0), _m.zinco, false)
		esfera(Vector3.ONE * 0.012, _mapa(q) + Vector3(0, 0.075, 0), alf)
	# a bonequinha de laço vermelho: anda quando ela anda
	_boneca = Node3D.new()
	add_child(_boneca)
	var pc: Array = [[0.0085, 0.030, 0.015, Color("17181c")], [0.0070, 0.006, 0.033, Color("d8a88a")]]
	for q: Array in pc:
		var cy := CylinderMesh.new()
		cy.top_radius = float(q[0]) * 0.62
		cy.bottom_radius = q[0]
		cy.height = q[1]
		cy.radial_segments = 14
		_peca_boneca(cy, Vector3(0, q[2], 0), Vector3.ONE, q[3], 0.0)
	var ca := SphereMesh.new()
	ca.radius = 0.0088
	ca.height = 0.0176
	_peca_boneca(ca, Vector3(0, 0.043, 0), Vector3(1.12, 1.15, 1.12), Color("0d0c10"), 0.0)
	_peca_boneca(ca, Vector3(0, 0.0425, 0.0034), Vector3(0.86, 0.92, 0.86), Color("e0b094"), 0.0)
	for s: float in [-1.0, 1.0]:
		_peca_boneca(ca, Vector3(s * 0.0062, 0.0535, -0.001), Vector3(0.62, 0.42, 0.30), Color("d8281e"), 0.5)
	interagir(c + Vector3(0, 1.10, 0), Vector3(2.5, 0.42, 2.6), "MAQUETE DA VILA — OLHAR", _olhar_maquete)


## Janelinhas acesas nas quatro faces de um prédio da maquete (medidas de verdade).
func _mini_vidros(x0: float, z0: float, x1: float, z1: float, h: float) -> void:
	var m := liso(Color("ffc56a"), 0.5, 0.0, 0.95)
	var torre := h > 15.0
	for f in 4:
		var em_x := f < 2
		var a := x0 if em_x else z0
		var b := x1 if em_x else z1
		var n := maxi(1, int((b - a) / 3.6))
		if b - a < 3.0:
			continue
		var yaw: float = [0.0, PI, PI * 0.5, -PI * 0.5][f]
		for k in (1 if torre else int(h / PAV)):
			for i in (2 if torre else n):
				var u := lerpf(a, b, (i + 0.5) / (2 if torre else n))
				var p := Vector3(u, 17.9 if torre else 1.5 + PAV * k, (z1 + 0.06) if f == 0 else (z0 - 0.06)) if em_x else Vector3((x1 + 0.06) if f == 2 else (x0 - 0.06), 17.9 if torre else 1.5 + PAV * k, u)
				if absf(p.x) < 2.4 and p.y < 5.0 and p.z > 8.0 and p.z < 12.0:
					continue
				peca(_quad(Vector2(2.4, 2.0) if torre else Vector2(1.05, 1.25)), Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * MK), _mapa(p)), m)


func _peca_boneca(me: Mesh, em: Vector3, esc: Vector3, cor: Color, brilho: float) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = me
	mi.position = em
	mi.scale = esc
	mi.material_override = liso(cor, 0.5, 0.0, brilho)
	_boneca.add_child(mi)


func _olhar_maquete() -> void:
	var t := "A vila inteira em cima de uma mesa. Cada casa do tamanho de uma caixa de fósforo, com luz dentro.\n\nBate o sino lá fora e aqui também: umas casinhas afundam na madeira, outras sobem. Na mesma hora. Iguais."
	if _sino_parado:
		t = "A vila inteira em cima de uma mesa. O sino parou lá fora, e as casinhas pararam junto."
	await main.ler("Maquete da vila", t + "\n\nTem uma bonequinha de laço vermelho. Ela está dentro desta casa aqui, encostada numa mesinha.\n\nEm cima da mesinha dela tem uma coisa. Pequena demais pra eu ver.", [], {"papel": "papel_pautado", "letra": "mao"})
	main.anotar("maquete_b3", "Casa das plantas: a maquete da vila se mexe junto com a vila. Tem uma boneca de laço vermelho nela, e ela está sempre onde eu estou.")


func _mexer_mini(delta: float) -> void:
	for m in _mini:
		var alvo := 0.0 if m["sobe"][_estado] == 1 else -float(m["h"])
		var no: Node3D = m["no"]
		if not is_equal_approx(no.position.y, alvo):
			no.position.y = move_toward(no.position.y, alvo, float(m["h"]) / TEMPO * delta)


# ================================================================= b4 · Casa das máquinas de escrever (RAM-503)
const MESAS := [Vector3(9.2, 0, -65.9), Vector3(18.2, 0, -65.9), Vector3(9.2, 0, -69.6), Vector3(18.2, 0, -69.6), Vector3(9.2, 0, -73.3), Vector3(18.2, 0, -73.3)]
const ALC := Vector3(21.9, 0, -66.2)           # alçapão do sótão
var _papel_m: Array[StandardMaterial3D] = []
var _papel_v := 0.0

func _casa_maquinas() -> void:
	var pa := pbr("painted_plaster_wall", 2.2, Color("b7ab8c"), {"so_relevo": true})
	var lam := pbr("painted_plaster_wall", 0.9, Color("5b3b2c"), {"so_relevo": true, "rug": 0.7})
	var mad := pbr("dark_wood", 1.1, Color("a67c52"))
	var tt := pbr("worn_plaster_wall", 2.6, Color("a8a08c"))
	_quarto(4, -78, 24, -62, 6.0, pa, {"piso": pbr("old_wood_floor", 1.8, Color("8f7a5e")), "rodape": lam, "alt_rodape": 1.1}, {"s": [{"em": 10.0, "larg": 1.5, "alt": 2.42}], "e": [{"em": 8.0, "larg": 1.3, "alt": 2.2}]}, "t")
	_teto_furado(3.7, -78.3, 24.3, -61.7, 6.0, tt, Rect2(21.1, -67.6, 1.6, 2.8))
	_casca(4, -78, 24, -62, 6.4, "no")
	for q: Array in [[Vector3(0.12, 6.4, 7.45), Vector3(24.22, 3.2, -74.38)], [Vector3(0.12, 6.4, 7.45), Vector3(24.22, 3.2, -65.62)], [Vector3(0.12, 4.2, 1.3), Vector3(24.22, 4.3, -70.0)]]:
		caixa(q[0], q[1], _m.tij, false)
	_porta(Vector3(14, 0.012, -62), "x", 1.5, {"nome": "PORTA"})
	_porta(Vector3(24, 0.012, -70), "z", 1.3, {"nome": "PORTA DE SERVIÇO", "alt": 2.18, "tranca": _pode_varal, "id": "porta_serv_b4", "aviso": "Ferrolho do outro lado. Dá para ouvir pano batendo no vento, longe."})
	for z: float in [-74.0, -66.0]:                                    # vigas
		caixa(Vector3(19.7, 0.34, 0.26), Vector3(14, 5.84, z - 0.0), mad, false)
	# seis mesas: a máquina bate sozinha, o papel sobe até o rolo do teto e cai num monte
	for k in 6:
		var p: Vector3 = MESAS[k]
		modelo("f02_mesa_datilo", p + Vector3(0, 0.012, 0), 0.0, {"bruto": true})
		modelo("f02_maquina_escrever", p + Vector3(0, 0.80, -0.02), 0.0, {"esc": 1.12, "bruto": true, "colide": ""})
		modelo("painted_wooden_chair_01", p + Vector3(0.06, 0.012, 0.78), PI + 0.10 * sin(k * 2.2), {"alt": 0.90})
		modelo("f02_lampada_banco", p + Vector3(-0.50, 0.775, -0.12), 0.25, {"bruto": true, "colide": ""})
		luz(p + Vector3(-0.42, 1.02, 0.05), Color("ffd79a"), 0.85, 2.6, k % 2 == 0).light_specular = 0.4
		por("f02_rolo_teto", Vector3(p.x, 6.0, p.z - 0.15), 0.0)
		for j in 3:
			por("f02_sanfona", p + Vector3(-0.04 + 0.10 * (j - 1), 0.012 + 0.16 * j, -1.18 + 0.05 * j), 0.5 * j, Vector3(1.0, 0.45, 1.0))
		_tira_papel(p)
		cilindro(0.29, 0.03, Vector3(p.x, 3.42, p.z + 0.35), liso(Color("16345e"), 0.3), false, Vector3(PI * 0.5, 0, 0))
		for s: float in [-1.0, 1.0]:
			placa(RESP[k], Vector3(p.x, 3.42, p.z + 0.35 + s * 0.018), 0.0 if s > 0.0 else PI, 0.42, Color("f2ecda"), "Oswald")
		caixa(Vector3(0.012, 2.3, 0.012), Vector3(p.x, 4.86, p.z + 0.35), _m.ferro, false)
		interagir(p + Vector3(0.05, 1.12, 0.10), Vector3(0.75, 0.55, 0.55), "MÁQUINA %s — OLHAR" % RESP[k], _ver_maquina.bind(k))
		var sm := som3d("maquina_bate", p + Vector3(0, 1.0, 0), -14.0, 7.0, true, true)
		sm.pitch_scale = 0.88 + 0.05 * k
		_maq_som.append(sm)
	# a mesa do chefe, no fim do corredor, com as seis folhas soltas
	var mz := Vector3(14.0, 0, -75.7)
	caixa(Vector3(3.3, 0.055, 0.95), mz + Vector3(0, 0.80, 0), mad)
	caixa(Vector3(3.1, 0.12, 0.80), mz + Vector3(0, 0.72, 0), mad, false)
	for sx: float in [-1.5, 1.5]:
		for sz: float in [-0.36, 0.36]:
			caixa(Vector3(0.09, 0.70, 0.09), mz + Vector3(sx, 0.36, sz), mad, false)
	bloqueio(Vector3(3.3, 0.8, 0.95), mz + Vector3(0, 0.4, 0))
	for i in 6:
		quadro(S503 + str(Fita02Maquinas.FOLHAS[i][0]), mz + Vector3(-1.05 + 0.42 * i, 0.832 + 0.0006 * i, 0.16 + 0.10 * sin(i * 2.4)), 0.13 * sin(i * 1.7), Vector2(0.40, 0.338), {"deitada": true, "lote": "folha_%d" % (i + 1)})
	for x: float in [-1.42, 1.42]:
		modelo("f02_lampada_banco", mz + Vector3(x, 0.828, -0.20), -0.4 * signf(x), {"bruto": true, "colide": ""})
		luz(mz + Vector3(x * 0.86, 1.20, 0.05), Color("ffd79a"), 1.1, 3.0, true).light_specular = 0.4
	modelo("f02_mural_cortica", Vector3(14.0, 1.35, -77.80), 0.0, {"alt": 1.25, "colide": ""})
	for k in 6:
		quadro(S503 + "RAM-503_teste_maquina_%s.png" % RESP[k], Vector3(13.28 + 0.72 * (k % 3), 2.24 - 0.44 * float(k / 3), -77.785), 0.0, Vector2(0.60, 0.295), {"gira": 0.03 * sin(k * 3.1)})
	placa("A VILA ESTÁ EM ORDEM.", Vector3(14.0, 3.30, -77.82), 0.0, 0.46, Color("4a2c20"), "SpecialElite-Regular")
	modelo("wall_clock", Vector3(14.0, 4.05, -77.80), 0.0, {"alt": 1.15, "colide": ""})
	interagir(mz + Vector3(0, 1.05, 0.05), Vector3(3.0, 0.5, 0.9), "FOLHAS SOLTAS — COMPARAR", _comparar)
	_copiar = interagir(mz + Vector3(0, 1.05, 0.05), Vector3(3.0, 0.5, 0.9), "COPIAR O QUE AS SEIS ESCREVEM", _copiar_o_texto)
	Fita02Andar.prompt(_copiar, "", false)
	for z: float in [-67.7, -72.4]:
		_pendente(Vector3(14.0, 3.7, z), 6.0, Color("2b4f42"), 4.8, 14.0, Color("ffdfb0"), 0.36)
	# arquivos na parede oeste
	for k in 4:
		modelo("drawer_cabinet", Vector3(4.55, 0.012, -76.6 + k * 0.95), PI * 0.5, {"alt": 1.32})
	modelo("cardboard_box_01", Vector3(4.7, 1.33, -75.2), 0.3, {"alt": 0.32, "colide": ""})
	modelo("metal_trash_can", Vector3(16.4, 0.012, -75.4), 0.3, {"alt": 0.5})
	# o alçapão, a tampa, a cordinha e a escada que desliza
	modelo("f02_alcapao_vila", ALC, 0.0, {"bruto": true, "colide": ""})
	_tampa = Node3D.new()
	_tampa.position = ALC + Vector3(0, 5.97, -1.34)
	add_child(_tampa)
	modelo("f02_tampa_vila", Vector3.ZERO, 0.0, {"bruto": true, "colide": ""}).reparent(_tampa, false)
	_escada_b8 = modelo("f02_escada_vila", ALC, 0.0, {"bruto": true, "colide": ""})
	_escada_b8.visible = false
	_escada_col = [bloqueio(Vector3(0.95, 2.2, 0.5), ALC + Vector3(0, 1.1, 1.35), Vector3(-0.47, 0, 0))]
	_escada_col[0].disabled = true
	caixa(Vector3(0.012, 3.2, 0.012), ALC + Vector3(0, 4.25, 1.16), liso(Color("cdbb92"), 0.9), false, Vector3.ZERO, "cordinha")
	esfera(Vector3(0.035, 0.05, 0.035), ALC + Vector3(0, 2.62, 1.16), liso(Color("a8763c"), 0.5), false, Vector3.ZERO, "cordinha")
	_cordinha = interagir(ALC + Vector3(0, 2.45, 1.16), Vector3(0.6, 0.9, 0.6), "CORDINHA — PUXAR", _puxar_cordinha)
	_sobe = interagir(ALC + Vector3(0, 1.3, 1.75), Vector3(1.0, 1.8, 0.8), "ESCADA DO SÓTÃO — SUBIR", _subir_sotao)
	Fita02Andar.prompt(_sobe, "", false)
	sonda(Vector3(14, 2.4, -70), Vector3(19.8, 5.8, 15.8), 0.5)
	zona("b4", Vector3(14, 3, -70), Vector3(20, 6, 16), {"piso": "wood", "eco": [0.3, 0.76, 0.02, 0.4], "amb": "amb_maquinas", "amb_db": -26.0})


## O papel contínuo: sai do rolo da máquina, sobe, dá a volta no rolo do teto e desce até o monte.
func _tira_papel(p: Vector3) -> void:
	var pts: Array[Vector2] = [Vector2(-0.05, 1.05), Vector2(-0.10, 1.22), Vector2(-0.085, 1.6), Vector2(-0.085, 5.74)]      # (z, y)
	for k in range(1, 8):
		var a := PI * k / 8.0
		pts.append(Vector2(-0.15 + 0.066 * cos(a), 5.80 + 0.066 * sin(a)))
	pts.append_array([Vector2(-0.22, 5.70), Vector2(-0.26, 4.2), Vector2(-0.40, 2.2), Vector2(-0.68, 1.1), Vector2(-1.00, 0.62), Vector2(-1.16, 0.55)])
	var a := Fita02Azulejo.new()
	var ps := []
	var ns := []
	var us := []
	var l := 0.0
	for i in pts.size():
		if i > 0:
			l += pts[i].distance_to(pts[i - 1])
		var d := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var n := Vector3(0, -d.x, d.y)
		ps.append([Vector3(-0.15, pts[i].y, pts[i].x), Vector3(0.15, pts[i].y, pts[i].x)])
		ns.append([n, n])
		us.append([Vector2(0, -l / 2.4), Vector2(1, -l / 2.4)])
	a.folha(ps, ns, us)
	var m := imagem(TX + "vila_papel.jpg").duplicate() as StandardMaterial3D
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_repeat = true
	m.uv1_offset = Vector3(0, 0.137 * _papel_m.size(), 0)
	_papel_m.append(m)
	malha(a.fecha(), Transform3D(Basis.IDENTITY, p), m)


func _seis() -> bool:
	for k in 6:
		if not main.marcado("maq_%d" % (k + 1)):
			return false
	return true


func _ver_maquina(k: int) -> void:
	main.tocar("tecla", -12.0)
	await main.ler("Máquina %s" % RESP[k], "A tira de teste, presa na mesa com um alfinete. Todas as seis bateram a mesma coisa. Cada uma errou do seu jeito, e erra sempre igual.\n\nNinguém nas teclas.", [S503 + "RAM-503_teste_maquina_%s.png" % RESP[k]], {"papel": "papel_branco"})


func _comparar() -> void:
	if main.trocando or not main.livre():
		return
	main.tocar("papel", -14.0)
	if not main.marcado("lida_folhas"):
		main.marcar("lida_folhas")
		main.anotar("folhas_b4", "Casa das máquinas: seis folhas soltas, seis tiras de teste. Cada máquina tem um defeito só. O defeito diz de quem é a folha.")
	var c := Fita02Maquinas.new()
	c.main = main
	c.set_meta("robo_espera", true)
	await main.janela(c)
	_estado_folhas()
	if _seis():
		main.diario("503")
		main.legenda("As seis batem juntas agora, uma frase só.", 3.0)
	_atualizar_objetivo()


func _estado_folhas() -> void:
	for i in 6:
		lote("folha_%d" % (i + 1), not main.marcado("maq_%d" % (i + 1)))
	var falta: bool = _seis() and not main.feito("ordem_maquinas")
	if _comp != null and is_instance_valid(_comp):
		Fita02Andar.prompt(_comp, "", not _seis())
	Fita02Andar.prompt(_copiar, "", falta)


var _comp: Area3D

func _copiar_o_texto() -> void:
	if main.trocando or not main.livre():
		return
	if main.feito("ordem_maquinas"):
		return
	if not main.tem("carbono"):
		main.legenda("As seis batem juntas. Sem o papel carbono eu não copio o que elas escrevem.", 3.5)
		return
	main.marcar("ordem_maquinas")
	main.tocar("acerto", -6.0)
	await main.ler("O que as seis escrevem", "Pus o papel carbono por cima da última folha. As seis máquinas batem a frase ao mesmo tempo, uma letra cada.\n\nO que fica no carbono:\n\n“QUANDO AS SEIS CONCORDAM, O SINO PARA.”", [], {"papel": "papel_branco"})
	Fita02Andar.prompt(_copiar, "", false)
	_parar_sino()
	main.falas([["O sino parou. Lá em cima, a vila inteira parou de trocar.", 3.0], ["É agora que a foto fecha.", 2.4]])
	_atualizar_objetivo()


func _puxar_cordinha() -> void:
	if main.trocando or not main.livre() or main.marcado("escada_b8"):
		return
	if not main.feito("ordem_maquinas"):
		main.tocar("trancado", -10.0)
		main.legenda("Puxo e não vem. A cordinha sobe pela parede e vai dar nas máquinas. Enquanto elas brigarem, isso não solta.", 4.2)
		return
	main.marcar("escada_b8")
	main.tocar("escada_desce", -6.0)
	main.tremer(0.25, 0.7)
	Fita02Andar.prompt(_cordinha, "", false)
	lote("cordinha", false)
	_abrir_sotao(true)
	main.falas([["Puxei a cordinha. Uma escada de madeira desceu do teto, degrau por degrau.", 3.0], ["Sobe pro sótão.", 1.8]])


func _abrir_sotao(anima: bool) -> void:
	_escada_b8.visible = true
	_escada_col[0].set_deferred("disabled", false)
	Fita02Andar.prompt(_sobe, "", true)
	if not anima:
		_tampa.rotation.x = deg_to_rad(80.0)
		_escada_b8.position = ALC
		return
	_escada_b8.position = ALC + Vector3(0, 6.0, -3.05) * 0.93
	var tw := create_tween()
	tw.tween_property(_tampa, "rotation:x", deg_to_rad(80.0), 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_property(_escada_b8, "position", ALC, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void: main.tremer(0.2, 0.25))


func _subir_sotao() -> void:
	if main.trocando or not main.livre() or not main.marcado("escada_b8"):
		return
	_levar(Vector3(21.2, 6.35, -69.2), 0.5, "escada_sobe")


func _descer_sotao() -> void:
	if main.trocando or not main.livre():
		return
	_levar(Vector3(20.3, 0.05, -64.6), PI * 0.5, "escada_desce")


## Vai de um ponto a outro do mesmo andar, com o escuro rápido no meio (mesmo ritmo das escadas).
func _levar(para: Vector3, yaw: float, som := "escada_sobe") -> void:
	main.trocando = true
	main.player.set_travel_lock(true)
	main.hud.set_prompt("")
	await main.escurecer(1.0, 0.35)
	main.tocar(som, -8.0)
	main.player.teleport(para, yaw)
	await main.esperar(0.25)
	main.player.set_travel_lock(false)
	main.trocando = false
	await main.escurecer(0.0, 0.5)


# ================================================================= b8 · Sótão (telhado em V sobre a casa das máquinas)
const CUM := 4.7                               # altura da cumeeira acima do piso do sótão
const MEIO_V := 8.3                            # meia largura do telhado
const YS := 6.3

func _alt_v(dz: float) -> float:
	return YS + CUM * (1.0 - absf(dz) / MEIO_V)


## Uma água do telhado (lado = +1 sul, -1 norte) com furo opcional [x0, x1, dz0, dz1] (dz0 < dz1, longe da cumeeira).
func _agua_v(lado: float, furo := []) -> void:
	var x0 := 3.55
	var x1 := 24.45
	var fim := MEIO_V + 0.32
	var fora := Fita02Azulejo.new()
	var dentro := Fita02Azulejo.new()
	var nf := Vector3(0, MEIO_V, lado * CUM).normalized()
	var trechos := [[x0, x1, 0.0, fim]] if furo.is_empty() else [[x0, furo[0], 0.0, fim], [furo[1], x1, 0.0, fim], [furo[0], furo[1], 0.0, furo[2]], [furo[0], furo[1], furo[3], fim]]
	var k := Vector2(1.0, CUM / MEIO_V).length()
	for q: Array in trechos:
		var ps := []
		var us := []
		for c: Array in [[q[0], q[3]], [q[1], q[3]], [q[1], q[2]], [q[0], q[2]]]:
			ps.append(Vector3(c[0], _alt_v(c[1]) if float(c[1]) <= MEIO_V else YS - (float(c[1]) - MEIO_V) * CUM / MEIO_V, -70.0 + lado * float(c[1])))
			us.append(Vector2(c[0], (fim - float(c[1])) * k))
		fora.quad(ps[0], ps[1], ps[2], ps[3], nf, us[0], us[1], us[2], us[3])
		var d := nf * -0.13
		dentro.quad(ps[0] + d, ps[1] + d, ps[2] + d, ps[3] + d, -nf, us[0], us[1], us[2], us[3])
	peca(fora.fecha(), Transform3D.IDENTITY, _m.telha)
	peca(dentro.fecha(), Transform3D.IDENTITY, pbr("raw_plank_wall", 1.6, Color("a08a6c"), {"uv": true}))


func _sotao() -> void:
	var mad := pbr("dark_wooden_planks", 1.4, Color("96785a"))
	var tab := pbr("weathered_planks", 1.7, Color("a89272"))
	var cal := pbr("brick_wall_10", 1.8, Color("8a7a6c"))
	# piso com o furo do alçapão; meias-paredes; empenas
	_teto_furado(4.0, -78.0, 24.0, -62.0, YS - 0.016, tab, Rect2(21.1, -67.6, 1.6, 2.8), 0.02)      # tábua fina por cima do forro
	var df := [12.2, 14.6, 3.43, 6.2]                                  # água-furtada: x0, x1, dz de cima, dz de baixo
	_agua_v(-1.0)
	_agua_v(1.0, df)
	caixa(Vector3(20.9, 0.14, 0.26), Vector3(14, YS + CUM + 0.04, -70), _m.zinco, false)
	for q: Array in [[-1.0, 4.1, 23.9], [1.0, 4.1, 12.2], [1.0, 14.6, 23.9]]:
		caixa(Vector3(float(q[2]) - float(q[1]), 1.72, 0.10), Vector3((float(q[1]) + float(q[2])) * 0.5, YS + 0.86, -70.0 + float(q[0]) * 5.35), tab)
	for x: float in [3.86, 24.14]:                                     # empenas de tijolo, duas faces
		var e := Fita02Azulejo.new()
		for f: float in [-1.0, 1.0]:
			var xx := x + f * 0.13
			var nm := Vector3(f, 0, 0)
			e.quad(Vector3(xx, YS - 0.1, -70 - MEIO_V), Vector3(xx, YS - 0.1, -70 + MEIO_V), Vector3(xx, YS + CUM - 0.02, -70), Vector3(xx, YS + CUM - 0.02, -70), nm, Vector2(-MEIO_V, 0), Vector2(MEIO_V, 0), Vector2(0, CUM), Vector2(0, CUM))
		peca(e.fecha(), Transform3D.IDENTITY, _m.tij)
		bloqueio(Vector3(0.3, 4.6, 16.0), Vector3(x, YS + 2.3, -70))
	# caibros, linhas e pendurais
	var ang := atan2(CUM, MEIO_V)
	var comp := Vector2(MEIO_V, CUM).length()
	for k in 14:
		var x := 4.9 + k * 1.4
		for s: float in [-1.0, 1.0]:
			if s > 0.0 and x > 12.0 and x < 14.8:
				continue
			caixa(Vector3(0.10, 0.17, comp), Vector3(x, YS + CUM * 0.5 - 0.21, -70.0 + s * MEIO_V * 0.5), mad, false, Vector3(s * ang, 0, 0))
		if k % 3 == 1:
			var dz := MEIO_V * (1.0 - 2.62 / CUM)
			caixa(Vector3(0.14, 0.20, dz * 2.0), Vector3(x, YS + 2.55, -70), mad, false)
			caixa(Vector3(0.14, CUM - 2.6, 0.14), Vector3(x, YS + 2.6 + (CUM - 2.6) * 0.5, -70), mad, false)
	# água-furtada: a janela que olha por cima dos becos
	var yt := _alt_v(df[2])
	var yb := _alt_v(df[3])
	var fz := -70.0 + float(df[3])
	var w := float(df[1]) - float(df[0])
	var xm := (float(df[0]) + float(df[1])) * 0.5
	for f: float in [0.0, 1.0]:
		var x := float(df[0]) if f == 0.0 else float(df[1])
		var e := Fita02Azulejo.new()
		for g: float in [-1.0, 1.0]:
			var xx := x + g * 0.05
			e.quad(Vector3(xx, yb, fz), Vector3(xx, yt, fz), Vector3(xx, yt, -70.0 + float(df[2])), Vector3(xx, yt, -70.0 + float(df[2])), Vector3(g, 0, 0), Vector2(fz, yb), Vector2(fz, yt), Vector2(-70.0 + float(df[2]), yt), Vector2(-70.0 + float(df[2]), yt))
		peca(e.fecha(), Transform3D.IDENTITY, tab)
		caixa(Vector3(0.10, 1.75, 0.90), Vector3(x, YS + 0.86, fz - 0.45), tab)
	caixa(Vector3(w + 0.4, 0.10, 3.1), Vector3(xm, yt + 0.06, fz - 1.36), _m.zinco, false)
	caixa(Vector3(w, 0.03, 2.75), Vector3(xm, yt - 0.02, fz - 1.38), tab, false)
	malha(Fita02Azulejo.muro(w, yt - YS, 0.12, [_v(w * 0.5, 1.5, 1.3, 1.02)], 0.0, 0.0), Transform3D(Basis.IDENTITY, Vector3(df[0], YS, fz)), pbr("painted_plaster_wall", 1.2, Color("b8ab8c"), {"so_relevo": true}))
	bloqueio(Vector3(w, 2.4, 0.14), Vector3(xm, YS + 1.2, fz), Vector3.ZERO, true)
	por_t("f02_vj_150", Transform3D(Basis.IDENTITY, Vector3(xm, YS + 1.02, fz + 0.06)))
	caixa(Vector3(1.9, 0.06, 0.42), Vector3(xm, YS + 0.98, fz - 0.24), mad, false)
	interagir(Vector3(xm, YS + 1.6, fz - 0.25), Vector3(1.7, 1.2, 0.5), "JANELA DO SÓTÃO — OLHAR", _olhar_telhados)
	# guarda em volta do alçapão
	var gm := liso(Color("6a4e32"), 0.7)
	guarda(Vector3(21.0, YS, -67.75), Vector3(21.0, YS, -64.7), gm)
	guarda(Vector3(21.0, YS, -67.75), Vector3(22.8, YS, -67.75), gm)
	bloqueio(Vector3(1.7, 1.2, 2.9), ALC + Vector3(0, YS + 0.6, 0), Vector3.ZERO, true)
	interagir(Vector3(21.55, YS + 0.75, -68.0), Vector3(1.5, 1.3, 0.7), "ESCADA DO SÓTÃO — DESCER", _descer_sotao)
	# E2: um poço de azulejo branco no meio da madeira velha, com luz de piscina subindo
	var pc := Vector3(7.6, YS, -70.0)
	var az := Fita02Azulejo.mat({"peca": Vector2(0.10, 0.10), "cor": Color("eef1ea"), "rejunte": Color("a4aba4"), "nivel": YS - 0.25, "caustica": 1.2, "alcance": 1.6})
	for q: Array in [[Vector3(2.0, 0.62, 0.12), Vector3(0, 0.31, -0.94)], [Vector3(2.0, 0.62, 0.12), Vector3(0, 0.31, 0.94)], [Vector3(0.12, 0.62, 1.76), Vector3(-0.94, 0.31, 0)], [Vector3(0.12, 0.62, 1.76), Vector3(0.94, 0.31, 0)]]:
		caixa(q[0], pc + q[1], az)
		caixa((q[0] as Vector3) * Vector3(1, 0, 1) + Vector3(0.10, 0.07, 0.10), pc + (q[1] as Vector3) * Vector3(1, 0, 1) + Vector3(0, 0.65, 0), mad, false)
	caixa(Vector3(1.76, 0.02, 1.76), pc + Vector3(0, 0.015, 0), liso(Color("c4f2f0"), 0.5, 0.0, 1.9), false)
	por("f02_escada_pisc", pc + Vector3(0.94, 0.66, 0.1), -PI * 0.5)
	caixa(Vector3(1.9, 0.05, 1.9), pc + Vector3(-1.38, 1.38, 0), tab, false, Vector3(0, 0, deg_to_rad(76.0)))
	luz(pc + Vector3(0, 0.5, 0), Color("c8fff8"), 2.4, 7.0, true)
	facho(pc + Vector3(0, 0.1, 0), pc + Vector3(0, 3.6, 0), 0.85, 1.25, Color("c8f6f2"), 0.12)
	particulas("vapor", pc + Vector3(0, 0.8, 0), Vector3(1.6, 0.4, 1.6), 12)
	passagem("E2", pc + Vector3(0.7, 0.95, 0), Vector3(1.6, 1.0, 1.9), "ESCADA RETRÁTIL — DESCER", Vector3(10.2, YS + 0.05, -70.0), -PI * 0.5, Vector3(4.02, YS + 1.9, -71.6), PI * 0.5)
	# tralha de teatro: rolos de céu, caixas de estrela, a bola do badalo antigo
	var ceu := imagem(TX + "pat_ceu.jpg").duplicate() as StandardMaterial3D
	ceu.uv1_scale = Vector3(0.5, 0.25, 1)
	for k in 7:
		cilindro(0.15, 3.0, Vector3(10.6 + 0.30 * (k % 4) + 0.15 * float(k / 4), YS + 0.15 + 0.26 * float(k / 4), -74.4), ceu if k % 3 else pbr("rough_linen", 0.5, Color("cfc6ae")), k < 4, Vector3(PI * 0.5, 0, 0))
	for q: Array in [[17.6, 0.0, -74.2, 0.10], [18.4, 0.0, -74.3, -0.08], [18.0, 0.56, -74.25, 0.2], [19.3, 0.0, -73.9, 0.4]]:
		modelo("wooden_crate_01", Vector3(q[0], YS + float(q[1]), q[2]), q[3], {"alt": 0.55})
	placa("ESTRELAS\n40 W", Vector3(18.0, YS + 0.84, -73.90), 0.2, 0.13, Color("1c1816"), "Oswald")
	for k in 5:
		esfera(Vector3(0.05, 0.065, 0.05), Vector3(19.1 + 0.11 * k, YS + 0.60, -73.9 + 0.08 * sin(k * 2.0)), liso(Color("fff0cc"), 0.25, 0.0, 0.6 if k == 2 else 0.0))
	cilindro(0.27, 0.022, Vector3(16.0, YS + 0.011, -74.0), liso(Color("c9c3b2"), 0.35), false)      # a base de vitrine: o sapato é preto e sumia no assoalho
	modelo("f02_maneq_2", Vector3(16.0, YS + 0.022, -74.0), 0.5, {"alt": 1.74})
	modelo("vintage_suitcase", Vector3(16.9, YS, -73.4), 0.5, {"alt": 0.44})
	modelo("Rockingchair_01", Vector3(16.6, YS, -66.6), PI * 0.85, {"alt": 1.0})
	modelo("wicker_basket_01", Vector3(11.4, YS, -66.0), 0.4, {"alt": 0.36})
	for x: float in [11.6, 18.6]:
		_pendente(Vector3(x, YS + 2.1, -70.0), YS + 2.6, Color("3a3f44"), 3.4, 12.0, Color("ffcf96"), 0.24)
	zona("b8", Vector3(14, YS + 2.0, -70), Vector3(20, 4.4, 16), {"piso": "wood", "eco": [0.18, 0.86, 0.02, 0.4], "amb": "amb_vila", "amb_db": -28.0})


func _v(em: float, larg: float, alt: float, base := 0.0, forma := "ret") -> Dictionary:
	return {"em": em, "larg": larg, "alt": alt, "base": base, "forma": forma}


func _olhar_telhados() -> void:
	await main.ler("Janela do sótão", "Os telhados todos de uma vez. Chaminé sem fumaça. Janela acesa até onde a vista vai.\n\nE em cima, em vez de estrela, lâmpada. Em fileira. Dá até pra contar: dezenove fios.\n\nTrês queimaram e ninguém trocou.", [], {"papel": "papel_pautado", "letra": "mao"})


# ================================================================= b5 · Varal de fitas
func _varal() -> void:
	var tj := _m.tij_u as Material
	var mu := func(t: Transform3D, comp: float, vs: Array) -> void:
		malha(Fita02Azulejo.muro(comp, 5.0, 0.3, vs), t, tj)
		var x := 0.0
		var ord := vs.duplicate()
		ord.append(_v(comp, 0.0, 0.0))
		for q: Dictionary in ord:
			var a := float(q["em"]) - float(q["larg"]) * 0.5
			for c: Array in [[x, a, 0.0, 5.0], [a, a + float(q["larg"]), float(q["alt"]), 5.0]]:
				if float(c[1]) - float(c[0]) > 0.03:
					solido(_cx(Vector3(float(c[1]) - float(c[0]), float(c[3]) - float(c[2]), 0.3)), t * Transform3D(Basis.IDENTITY, Vector3((float(c[0]) + float(c[1])) * 0.5, (float(c[2]) + float(c[3])) * 0.5, 0)))
			x = a + float(q["larg"])
	var giz := Basis(Vector3.UP, -PI * 0.5)
	mu.call(Transform3D(Basis.IDENTITY, Vector3(38, 0, -34)), 26.0, [_v(8.0, 1.5, 2.4)])
	mu.call(Transform3D(Basis.IDENTITY, Vector3(38, 0, -12)), 26.0, [])
	mu.call(Transform3D(giz, Vector3(38, 0, -34)), 22.0, [_v(8.0, 1.6, 2.42)])
	mu.call(Transform3D(giz, Vector3(64, 0, -34)), 22.0, [])
	for q: Array in [[Vector3(26.5, 0.11, 0.46), Vector3(51, 5.05, -34)], [Vector3(26.5, 0.11, 0.46), Vector3(51, 5.05, -12)], [Vector3(0.46, 0.11, 22.0), Vector3(38, 5.05, -23)], [Vector3(0.46, 0.11, 22.0), Vector3(64, 5.05, -23)]]:
		caixa(q[0], q[1], _m.laje, false)
	_porta(Vector3(38, 0.0, -26), "z", 1.6, {"nome": "PORTA", "tranca": _pode_varal, "id": "porta_b5", "aviso": "Trancada. Pregaram um aviso na porta: “SÓ ENTRA QUEM SABE QUAL É A PLANTA”."})
	_porta(Vector3(46, 0.0, -34), "x", 1.5, {"nome": "PORTÃO DE SERVIÇO", "tranca": _pode_varal, "id": "porta_serv_b5", "aviso": "Ferrolho do lado de lá.", "mat": pbr("weathered_planks", 1.2, Color("7a6a54"))})
	placa("SERVIÇO", Vector3(46, 2.72, -33.83), 0.0, 0.22, Color("e8dcc0"), "Oswald")
	# os vizinhos por cima do muro
	_rnd.seed = 77
	_fileira("x", -11.4, -1.0, 38.6, 64.0, [[42.0, "", "duas", "larga"], [46.4, "", "larga", "duas"], [50.8, "", "duas", "arco"], [55.2, "", "larga", "duas"], [59.6, "", "duas", "arco"]], {"andares": 3, "prof": 1.0, "corpo": false})
	_fileira("z", 64.6, -1.0, -34.0, -12.0, [[-31.6, "", "duas", "arco"], [-27.4, "", "larga", "duas"], [-23.0, "", "duas", "larga"], [-18.6, "", "larga", "duas"], [-14.4, "", "duas", "arco"]], {"andares": 3, "prof": 1.4, "corpo": false})
	# cinco varais atravessados: papel carbono grande, preso com prendedor, luz por trás
	var corda := liso(Color("cbb98e"), 0.9)
	var tx: Array[Texture2D] = [load(TX + "vila_carbono_0.jpg"), load(TX + "vila_carbono_1.jpg"), load(TX + "vila_carbono_2.jpg")]
	for k in 5:
		var x := 43.4 + k * 4.2
		var z0 := -32.6 if k % 2 == 0 else -31.0
		var z1 := -14.8 if k % 2 == 0 else -13.2
		for z: float in [z0, (z0 + z1) * 0.5, z1]:
			modelo("f02_varal_poste", Vector3(x, 0, z), 0.0, {"bruto": true, "colide": ""})
			bloqueio(Vector3(0.16, 2.4, 0.16), Vector3(x, 1.2, z))
		for dx: float in [-0.55, 0.55]:
			for h: Array in [[z0, (z0 + z1) * 0.5], [(z0 + z1) * 0.5, z1]]:
				fio(Vector3(x + dx, 2.50, h[0]), Vector3(x + dx, 2.50, h[1]), 0.16, 0.008, corda)
				for j in 6:
					var u := (j + 0.75) / 6.5
					var z := lerpf(h[0], h[1], u)
					if absf(z + 26.0) < 1.5 and k < 4 or _rnd.randf() < 0.24:             # corredor de quem entra, e uns buracos
						continue
					if dx > 0.0 and _rnd.randf() < 0.45:
						continue
					var y := 2.50 - 0.16 * 4.0 * u * (1.0 - u)
					var i := 0 if _rnd.randf() < 0.72 else 1
					pano(Vector2(0.94, 1.34), Vector3(x + dx, y, z), PI * 0.5, tx[i], {"dobras": 0.045, "atravessa": 0.9, "forca": 0.10, "ritmo": 0.8 + 0.4 * _rnd.randf()})
					for d: float in [-0.34, 0.34]:
						por("f02_prendedor", Vector3(x + dx, y - 0.045, z + d), 0.0, Vector3.ONE * 1.3)
	# a folha que treina a assinatura dela
	pano(Vector2(0.98, 1.40), Vector3(48.9, 2.36, -26.2), PI * 0.5, tx[2], {"dobras": 0.02, "atravessa": 1.0, "forca": 0.04})
	fio(Vector3(48.9, 2.50, -28.4), Vector3(48.9, 2.50, -24.0), 0.13, 0.008, corda)
	for z: float in [-28.4, -24.0]:
		cilindro(0.045, 2.6, Vector3(48.9, 1.3, z), pbr("dark_wood", 0.9, Color("8a7458")))
	luz(Vector3(50.2, 1.9, -26.2), Color("dfe8ff"), 1.4, 4.0)
	interagir(Vector3(48.7, 1.6, -26.2), Vector3(0.5, 1.4, 1.1), "CARBONO — LER CONTRA A LUZ", _ler_assinatura)
	# gambiarra de lâmpadas em zigue-zague
	var pts: Array[Vector3] = [Vector3(38.3, 4.4, -31.0), Vector3(63.7, 4.4, -28.5), Vector3(38.3, 4.4, -22.0), Vector3(63.7, 4.4, -19.0), Vector3(38.3, 4.4, -14.5)]
	for k in 4:
		fio(pts[k], pts[k + 1], 0.55, 0.009, _m.preto)
		for j in 7:
			var u := (j + 0.5) / 7.0
			var p := pts[k].lerp(pts[k + 1], u) - Vector3(0, 0.55 * 4.0 * u * (1.0 - u) + 0.09, 0)
			esfera(Vector3(0.045, 0.06, 0.045), p, liso(Color("ffdfa6"), 0.4, 0.0, 4.5))
			if j % 3 == 1:
				var l := luz(p - Vector3(0, 0.2, 0), Color("ffce8e"), 1.7, 8.5, j == 1)
				l.set_meta("base", 1.7)
				_lampadas.append(l)
	# o carbono que ela leva, a corda, o tanque
	var vc := Node3D.new()
	vc.name = "Carbono"
	add_child(vc)
	fio(Vector3(44.4, 2.05, -29.2), Vector3(44.4, 2.05, -27.2), 0.05, 0.007, corda)
	for z: float in [-29.2, -27.2]:
		cilindro(0.035, 2.12, Vector3(44.4, 1.06, z), pbr("dark_wood", 0.9, Color("8a7458")))
	modelo("f02_carbono", Vector3(44.4, 1.70, -28.2), PI * 0.5, {"alt": 0.24, "colide": ""}).reparent(vc, false)
	pano(Vector2(0.055, 1.05), Vector3(44.4, 1.72, -28.03), PI * 0.5, null, {"cor": Color("14161e"), "dobras": 0.0, "forca": 0.2}).reparent(vc, false)
	luz(Vector3(43.8, 2.0, -28.2), Color("ffe2b0"), 0.8, 2.4)
	pegar("carbono", Vector3(44.4, 1.65, -28.2), Vector3(0.7, 1.0, 0.8), vc, _pegou_carbono)
	modelo("f02_varal_poste", Vector3(61.4, 0, -14.4), 0.3, {"bruto": true})
	var vk := Node3D.new()
	vk.name = "Corda"
	add_child(vk)
	var ck := modelo("f02_corda", Vector3.ZERO, 0.0, {"esc": 1.35, "colide": ""})
	ck.transform = Transform3D(Basis(Vector3.UP, 0.3) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(61.36, 1.42, -14.26))
	ck.reparent(vk, false)
	luz(Vector3(61.0, 2.1, -13.6), Color("ffe2b0"), 0.8, 2.6)
	pegar("corda", Vector3(61.36, 1.35, -14.2), Vector3(0.9, 1.0, 0.8), vk, _pegou_corda)
	modelo("f02_tanque_roupa", Vector3(57.0, 0, -12.50), PI, {"bruto": true})
	modelo("f02_bomba_mao", Vector3(53.6, 0, -13.1), PI, {"bruto": true, "colide": ""})
	bloqueio(Vector3(0.9, 1.3, 1.3), Vector3(53.6, 0.65, -13.6))
	modelo("wicker_basket_02", Vector3(55.4, 0, -13.2), 0.4, {"alt": 0.42})
	modelo("wicker_basket_01", Vector3(42.0, 0, -29.6), 0.7, {"alt": 0.40})
	modelo("painted_wooden_bench", Vector3(62.8, 0, -24.0), -PI * 0.5, {"alt": 0.86})
	zona("b5", Vector3(51, 9, -23), Vector3(26, 18, 22), {"piso": "concrete", "eco": [0.35, 0.55, 0.06, 0.5], "amb": "amb_vila", "amb_db": -22.0})


func _cx(t: Vector3) -> BoxShape3D:
	var f := BoxShape3D.new()
	f.size = t
	return f


func _pegou_carbono() -> void:
	main.falas([["Uma fita de carbono pendurada no varal, feito roupa.", 2.6], ["Suja a mão inteira. Serve pra copiar o que o olho não pega.", 2.8]])
	_atualizar_objetivo()


func _pegou_corda() -> void:
	main.falas([["A corda do varal. Nó de marinheiro.", 2.2], ["O Sunny me ensinou. Aguenta uma Oribela e meia.", 2.6]])
	_atualizar_objetivo()


func _ler_assinatura() -> void:
	main.tocar("papel", -14.0)
	await main.ler("Carbono contra a luz", "Contra a luz dá pra ler, ao contrário.\n\nÉ uma assinatura. A mesma, de cima até embaixo, onze vezes. As primeiras saem tortas. As últimas saem perfeitas.\n\n“Oribela Narciso.”\n\nÉ a minha letra.\n\nEu não assinei nada aqui dentro. Tem alguém treinando.", [TX + "vila_carbono_2.jpg"], {"papel": "papel_pautado", "letra": "mao"})
	if not main.marcado("assinatura_b5"):
		main.marcar("assinatura_b5")
		main.tocar("susto_2", -16.0, 0.7)
		main.anotar("assinatura_b5", "Varal de fitas: uma folha de carbono com a minha assinatura repetida onze vezes, cada vez melhor. Eu nunca assinei nada aqui.")


# ------------------------------------------------------------------ o avesso da vila: beco de serviço do varal até as máquinas
func _avesso() -> void:
	var comp := pbr("plywood", 1.3, Color("b89a6e"))
	var sar := pbr("raw_plank_wall", 0.9, Color("a08a68"))
	# as costas das casas: compensado, sarrafo, escora e saco de areia
	caixa(Vector3(0.05, 5.7, 33.4), Vector3(38.05, 2.85, -44.0), comp, false)
	caixa(Vector3(12.9, 5.7, 0.05), Vector3(31.4, 2.85, -62.05), comp, false)
	for k in 14:
		var z := -28.2 - k * 2.45
		caixa(Vector3(0.09, 5.6, 0.07), Vector3(38.12, 2.8, z), sar, false)
		if k > 2 and k % 2 == 1:
			por("f02_escora", Vector3(38.12, 0, z), PI * 0.5)
	for k in 5:
		caixa(Vector3(0.07, 5.6, 0.09), Vector3(26.2 + k * 2.6, 2.8, -62.12), sar, false)
		if k % 2 == 0:
			por("f02_escora", Vector3(26.2 + k * 2.6, 0, -62.12), PI)
	for y: float in [1.4, 3.9]:
		caixa(Vector3(0.08, 0.10, 33.0), Vector3(38.13, y, -44.0), sar, false)
	for z: float in [-38.4, -45.8, -53.0, -58.0]:
		modelo("f02_contrapeso", Vector3(39.2, 0, z), PI * 0.5, {"bruto": true})
		fio(Vector3(39.2, 3.9, z), Vector3(38.1, 5.5, z + 0.8), 0.05, 0.010, _m.preto)
	# corda de isolamento dos dois lados
	var fer := liso(Color("2a2e32"), 0.5, 0.5)
	var cor := liso(Color("b8382c"), 0.8)
	var linha := func(a: Vector3, b: Vector3) -> void:
		var n := maxi(1, int(a.distance_to(b) / 3.4))
		for k in n + 1:
			var p := a.lerp(b, float(k) / n)
			cilindro(0.025, 0.95, p + Vector3(0, 0.475, 0), fer, false)
			cilindro(0.15, 0.025, p + Vector3(0, 0.012, 0), fer, false)
			if k > 0:
				fio(a.lerp(b, float(k - 1) / n) + Vector3(0, 0.88, 0), p + Vector3(0, 0.88, 0), 0.13, 0.016, cor)
		var v := b - a
		bloqueio(Vector3(absf(v.x) + 0.1, 3.0, absf(v.z) + 0.1), (a + b) * 0.5 + Vector3(0, 1.5, 0), Vector3.ZERO, true)
	linha.call(Vector3(48.6, 0, -34.3), Vector3(48.6, 0, -37.4))
	linha.call(Vector3(48.6, 0, -37.4), Vector3(43.6, 0, -37.4))
	linha.call(Vector3(43.6, 0, -37.4), Vector3(43.6, 0, -72.2))
	linha.call(Vector3(43.6, 0, -72.2), Vector3(24.5, 0, -72.2))
	linha.call(Vector3(40.2, 0, -34.3), Vector3(40.2, 0, -67.8))
	linha.call(Vector3(40.2, 0, -67.8), Vector3(24.5, 0, -67.8))
	bloqueio(Vector3(0.1, 3.0, 4.4), Vector3(24.42, 1.5, -70.0) + Vector3(0.0, 0, -2.9), Vector3.ZERO, true)
	# fachadas de reserva, encostadas umas nas outras
	for k in 4:
		var t := Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.05 * k) * Basis(Vector3.RIGHT, -0.16 - 0.03 * k), Vector3(47.6 + 0.34 * k, 0.0, -44.0 - 0.5 * k))
		var tp: String = ["duas", "larga", "porta", "arco"][k]
		peca(_malha_painel(tp), t * Transform3D(Basis.IDENTITY, Vector3(-1.2, 0, -0.08)), _m.tij_u)
		for v: Array in TIPOS[tp]:
			if float(v[2]) < 2.0:
				por_t(_nome_janela(v), t * Transform3D(Basis.IDENTITY, Vector3(v[0], v[3], 0)))
	for q: Array in [[46.2, 0.0, -52.0, 0.1], [47.0, 0.0, -52.3, -0.1], [46.6, 0.62, -52.1, 0.3], [46.4, 0.0, -53.4, 0.5], [30.4, 0.0, -65.4, 0.2], [31.2, 0.0, -65.0, -0.2]]:
		modelo("wooden_crate_01", Vector3(q[0], q[1], q[2]), q[3], {"alt": 0.6, "colide": ""})
	placa("ESTRELAS 40 W", Vector3(46.15, 0.34, -51.62), 0.1, 0.11, Color("1c1816"), "Oswald")
	placa("SILÊNCIO\nMORADOR EM CENA", Vector3(38.09, 2.35, -41.0), PI * 0.5, 0.30, Color("a02a20"), "Oswald")
	placa("CASAS 1 A 32 · COSTAS", Vector3(38.09, 3.05, -50.0), PI * 0.5, 0.24, Color("2a2622"), "Oswald")
	# dois refletores no chão, apontados para as costas das casas
	for q: Array in [[45.4, -41.0, -PI * 0.5, 38.3], [45.6, -58.4, -PI * 0.5, 38.3]]:
		_refletor(Vector3(q[0], 0, q[1]), Vector3(q[3], 2.6, float(q[1]) - 0.8), Color("ffd8a0"), 7.0, 14.0, 44.0)
	luz(Vector3(41.9, 3.0, -50.0), Color("ffd8a4"), 1.2, 9.0)
	luz(Vector3(41.0, 3.0, -69.5), Color("ffd8a4"), 1.5, 9.0, true)
	luz(Vector3(28.6, 2.8, -69.6), Color("ffd8a4"), 1.4, 9.0)
	interagir(Vector3(39.2, 1.5, -45.8), Vector3(1.4, 2.4, 1.6), "COSTAS DAS CASAS — OLHAR", _olhar_avesso)
	zona("b5", Vector3(41.9, 3, -53.2), Vector3(13.6, 6, 38.4), {"piso": "concrete", "eco": [0.6, 0.4, 0.05, 0.6], "amb": "amb_becos", "amb_db": -24.0})
	zona("b5", Vector3(34.0, 3, -70.0), Vector3(20.0, 6, 5.0), {"piso": "concrete", "eco": [0.6, 0.4, 0.05, 0.6], "amb": "amb_becos", "amb_db": -24.0})


func _olhar_avesso() -> void:
	await main.ler("Costas das casas", "Por trás não tem casa. Tem compensado, sarrafo, saco de areia. E um contrapeso pra cada uma que sobe e desce.\n\nÉ cenário. A vila inteira é a parte da frente.\n\nEntão pra quem é que eles deixam a luz acesa?", [], {"papel": "papel_pautado", "letra": "mao"})
	main.anotar("avesso_b5", "Beco de serviço: por trás as casas são compensado e saco de areia. Cenário, com contrapeso para subir e descer.")


# ================================================================= b6 · Casa do primeiro
const MESA6 := Vector3(-45.4, 0, -16.0)

func _casa_primeiro() -> void:
	var pp := estampa("vila_parede_0.jpg", 1.05, "plastered_wall_04", {"tinta": Color("d8c8b0")})
	var lam := pbr("dark_paneled_wood", 1.3, Color("c89c74"))
	var mad := pbr("dark_wood", 1.0, Color("a07850"))
	_quarto(-52, -22, -38, -10, 4.0, pp, {"piso": pbr("herringbone_parquet", 1.4, Color("8a6c4a")), "teto": pbr("plastered_wall_04", 2.4, Color("b4a68c")), "rodape": lam, "alt_rodape": 1.05}, {"e": [{"em": 8.0, "larg": 1.4, "alt": 2.42}]})
	_casca(-52, -22, -38, -10, 4.4, "nso")
	_telhado(-52.3, -22.3, -37.9, -9.7, 4.4, 2.6, "x", 0.25, true)
	por("f02_chamine_v2", Vector3(-47.5, 6.3, -16.0), 0.0, Vector3.ONE * 1.1)
	_porta(Vector3(-38, 0.012, -14), "z", 1.4, {"nome": "PORTA", "tranca": _pode_varal, "id": "porta_b6", "abre": -1, "aviso": "Trancada. Rasgaram na madeira: “A CASA É DE QUEM SABE A PLANTA”."})
	for q: Array in [[Vector3(13.7, 0.06, 0.05), Vector3(-45, 1.08, -21.82)], [Vector3(13.7, 0.06, 0.05), Vector3(-45, 1.08, -10.18)], [Vector3(0.05, 0.06, 11.7), Vector3(-51.82, 1.08, -16)], [Vector3(13.7, 0.12, 0.14), Vector3(-45, 3.92, -21.78)], [Vector3(13.7, 0.12, 0.14), Vector3(-45, 3.92, -10.22)], [Vector3(0.14, 0.12, 11.7), Vector3(-51.78, 3.92, -16)]]:
		caixa(q[0], q[1], mad, false)
	quadro("vila_tapete.png", MESA6 + Vector3(0, 0.020, 0.0), PI * 0.5, Vector2(5.6, 3.504), {"deitada": true, "alfa": true})
	# a mesa comprida: um lado puxado para ela, o outro ocupado por ninguém
	modelo("dining_table", MESA6 + Vector3(0, 0.02, 0), PI * 0.5, {"alt": 0.80})
	modelo("dining_chair_02", MESA6 + Vector3(0.18, 0.02, 1.75), PI - 0.32, {"alt": 1.02})
	modelo("dining_chair_02", MESA6 + Vector3(0, 0.02, -1.50), 0.0, {"alt": 1.02})
	var y := 0.768                                                     # o tampo da toalha
	for s: float in [-1.0, 1.0]:
		modelo("f02_prato", MESA6 + Vector3(0, y, s * 0.78), 0.0, {"colide": "", "alt": 0.035})
		caixa(Vector3(0.018, 0.006, 0.20), MESA6 + Vector3(-0.22, y + 0.004, s * 0.78), _m.zinco, false)
		caixa(Vector3(0.022, 0.006, 0.21), MESA6 + Vector3(0.22, y + 0.004, s * 0.78), _m.zinco, false)
	modelo("croissant", MESA6 + Vector3(0.03, y + 0.02, -0.78), 0.6, {"esc": 1.2, "colide": ""})
	modelo("food_apple_01", MESA6 + Vector3(-0.42, y, 0.10), 0.3, {"esc": 1.1, "colide": ""})
	modelo("wine_bottles_01", MESA6 + Vector3(0.36, y, -0.16), 0.4, {"alt": 0.31, "colide": ""})
	modelo("pot_enamel_01", MESA6 + Vector3(-0.30, y, -0.24), 0.0, {"alt": 0.17, "colide": ""})
	modelo("f02_pao", MESA6 + Vector3(0.10, y, 0.18), 0.5, {"alt": 0.11, "colide": ""})
	# a vela na ponta de cá: é dela que sai a sombra
	cilindro(0.05, 0.02, MESA6 + Vector3(-0.02, y + 0.01, 0.42), liso(Color("b8903c"), 0.3, 0.8), false)
	cilindro(0.017, 0.20, MESA6 + Vector3(-0.02, y + 0.12, 0.42), liso(Color("efe6cf"), 0.6), false)
	esfera(Vector3(0.012, 0.030, 0.012), MESA6 + Vector3(-0.02, y + 0.255, 0.42), liso(Color("ffc060"), 0.5, 0.0, 9.0))
	var vela := luz(MESA6 + Vector3(-0.02, y + 0.30, 0.42), Color("ffb060"), 3.4, 12.0, true)
	vela.set_meta("vela", true)
	_vela = vela
	for z: float in [-19.4, -11.4]:                                    # arandelas da parede da porta
		por("f02_arandela", Vector3(-38.16, 2.15, z), -PI * 0.5)
		luz(Vector3(-38.75, 2.25, z), Color("ffb878"), 1.5, 7.0, z < -15.0)
	# a sombra: alguém sentado na cadeira do fundo, projetado na parede
	for k in 3:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = load(TX + "vila_sombra_%d.png" % k)
		m.albedo_color = Color(1, 1, 1, 0.92)
		var mi := malha(_quad(Vector2(2.25, 3.0)), Transform3D(Basis.IDENTITY, MESA6 + Vector3(0.02, 1.98, -5.80)), m)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = k == 0
		_sombra.append(mi)
	interagir(MESA6 + Vector3(0, 1.10, 0.0), Vector3(1.3, 0.5, 2.2), "MESA POSTA — OLHAR", _olhar_mesa)
	# o contrato do primeiro, emoldurado; a via em branco, no prato dela
	caixa(Vector3(0.05, 1.16, 0.90), Vector3(-51.83, 1.92, -16.0), mad, false)
	cartaz(TX + "vila_contrato.jpg", Vector3(-51.795, 1.92, -16.0), PI * 0.5, 1.02)
	por("f02_luz_quadro", Vector3(-51.82, 2.55, -16.0), PI * 0.5, Vector3.ONE * 1.4)
	luz(Vector3(-51.1, 2.45, -16.0), Color("ffd8a0"), 0.8, 2.6)
	interagir(Vector3(-51.55, 1.85, -16.0), Vector3(0.5, 1.2, 1.1), "CONTRATO NA PAREDE — LER", _ler_contrato)
	modelo("vintage_grandfather_clock_01", Vector3(-51.4, 0.012, -20.6), PI * 0.5, {"alt": 2.2})
	modelo("GothicCabinet_01", Vector3(-51.4, 0.012, -12.2), PI * 0.5, {"alt": 2.3})
	modelo("f02_comoda", Vector3(-40.6, 0.012, -21.4), 0.0, {})
	modelo("ornate_mirror_01", Vector3(-40.6, 1.45, -21.80), 0.0, {"alt": 1.1, "colide": ""})
	for q: Array in [[-49.4, 1.95, 0.0], [-42.6, 2.0, 0.02]]:
		modelo("fancy_picture_frame_01", Vector3(q[0], q[1], -21.80), 0.0, {"alt": 0.62, "colide": ""})
	for x: float in [-49.0, -46.0]:
		_janela_dentro(Vector3(x, 0.0, -10.17), PI)
	sonda(Vector3(-45, 1.6, -16), Vector3(13.8, 3.9, 11.8), 0.4)
	zona("b6", Vector3(-45, 2, -16), Vector3(14, 4, 12), {"piso": "wood", "eco": [0.2, 0.85, 0.02, 0.4], "amb": "amb_vila", "amb_db": -30.0})


var _vela: OmniLight3D

## Janela vista de dentro: vidro escuro com a noite azul lá fora, e cortina.
func _janela_dentro(em: Vector3, yaw: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	por_t("f02_vj_75", Transform3D(b, em + Vector3(0, 1.15, 0) - b.z * 0.03))
	peca(_quad(Vector2(0.75, 1.3)), Transform3D(b, em + Vector3(0, 1.80, 0) + b.z * 0.008), liso(Color("0c1628"), 0.12, 0.2, 0.25))
	for s: float in [-1.0, 1.0]:
		pano(Vector2(0.42, 1.75), em + b * Vector3(s * 0.46, 2.72, 0.12), yaw, null, {"cor": Color("8a3a30"), "dobras": 0.05, "forca": 0.02, "atravessa": 0.25})
	tubo(PackedVector3Array([em + b * Vector3(-0.75, 2.76, 0.12), em + b * Vector3(0.75, 2.76, 0.12)]), 0.014, liso(Color("a8843c"), 0.35, 0.8), false, false, 8)


func _olhar_mesa() -> void:
	await main.ler("Mesa posta para dois", "Dois pratos. Um servido, cheio. O outro... dividido. Metade na mesa, metade no prato de quem não está.\n\nA cadeira do fundo está encostada na mesa e tem uma sombra sentada nela. A sombra tem ombros, cabeça e pescoço. Não tem braços.\n\nAlguém aqui dividiu a comida com a sombra.", [], {"papel": "papel_pautado", "letra": "mao"})
	main.anotar("mesa_b6", "Casa do primeiro: mesa posta para dois, um prato cheio, o outro dividido com a sombra sentada.")


func _ler_contrato() -> void:
	main.tocar("papel", -14.0)
	await main.ler("Contrato do primeiro", "O primeiro que chegou aqui assinou isso.\n\nCargo: PRIMEIRO. Prazo: até chegar o próximo. Pagamento: companhia.\n\n“O nome do morador será recolhido na assinatura e não será devolvido.”\n\nA assinatura é um borrão. Não é letra feia. É que não tem mais nome ali embaixo.\n\nEu não vou encostar em caneta nenhuma neste prédio.", [TX + "vila_contrato.jpg"], {"papel": "papel_velho"})
	if not main.marcado("contrato_b6"):
		main.marcar("contrato_b6")
		main.anotar("contrato_b6", "Casa do primeiro: um contrato de moradia assinado. O cargo é “primeiro”, o prazo é até chegar o próximo, e o nome não é devolvido.")
		_sombra_i = 2


## A sombra só muda de pose quando ninguém está olhando para ela.
func _ver_sombra() -> void:
	if _sombra.is_empty() or main.sala != "b6":
		_sombra_vista = false
		return
	var cam: Camera3D = main.player.camera
	var p: Vector3 = _sombra[0].global_position
	var ve := cam.is_position_in_frustum(p)
	if ve:
		_sombra_vista = true
	elif _sombra_vista:
		_sombra_vista = false
		if _sombra_i < 2:
			_sombra_i = 1 - _sombra_i
		for k in 3:
			_sombra[k].visible = k == _sombra_i


## Lugar posto para uma pessoa que chega pela porta: jogo americano, garfo, faca e nada no lugar do prato.
func _mesa_posta(c: Vector3) -> void:
	caixa(Vector3(0.36, 0.006, 0.50), c + Vector3(0, 0.003, 0), pbr("rough_linen", 0.5, Color("2f4438"), {"so_relevo": true}), false)
	for k in 2:
		caixa(Vector3(0.36, 0.002, 0.012), c + Vector3(0, 0.0075, -0.225 + k * 0.45), liso(Color("a8483a"), 0.9), false)
	var aco := liso(Color("c4c8cc"), 0.32, 0.85)
	var g := c + Vector3(-0.02, 0.010, -0.195)                                # garfo, à esquerda de quem senta
	caixa(Vector3(0.125, 0.004, 0.009), g + Vector3(-0.045, 0, 0), aco, false)
	caixa(Vector3(0.030, 0.004, 0.024), g + Vector3(0.030, 0, 0), aco, false)
	for k in 4:
		caixa(Vector3(0.045, 0.003, 0.0032), g + Vector3(0.067, 0, -0.0102 + k * 0.0068), aco, false)
	var f := c + Vector3(-0.02, 0.010, 0.195)                                 # faca, à direita
	caixa(Vector3(0.090, 0.008, 0.015), f + Vector3(-0.060, 0, 0), liso(Color("3a2c22"), 0.5), false)
	caixa(Vector3(0.120, 0.003, 0.018), f + Vector3(0.045, 0, 0), aco, false)


# ================================================================= b9 · Casa 13
func _casa13() -> void:
	var pp := estampa("vila_parede_1.jpg", 1.10, "worn_plaster_wall", {"tinta": Color("c4c2b8")})
	var lam := pbr("painted_plaster_wall", 0.9, Color("4b4a44"), {"so_relevo": true, "rug": 0.8})
	var mad := pbr("dark_wood", 1.0, Color("8a6a48"))
	_quarto(38.33, -8, 52, 4, 4.0, pp, {"piso": pbr("wood_floor", 1.6, Color("7a6248")), "teto": pbr("worn_plaster_wall", 2.4, Color("8a8270")), "rodape": lam, "alt_rodape": 1.0}, {"w": [{"em": 6.0, "larg": 1.15, "alt": 2.12}]})
	_casca(38, -8, 52, 4, 4.4, "nsl")
	_telhado(38.3, -8.3, 52.3, 4.3, 4.4, 2.6, "x", 0.25, true)
	for q: Array in [[Vector3(0.05, 4.4, 5.3), Vector3(37.75, 2.2, -5.3)], [Vector3(0.05, 4.4, 5.3), Vector3(37.75, 2.2, 1.35)]]:
		bloqueio(q[0], q[1])
	_b9_porta = _porta(Vector3(38, 0.012, -2), "z", 1.15, {"nome": "PORTA", "alt": 2.1, "lisa": true, "tranca": _pode_abrir_b9, "id": "porta_b9", "mat": pbr("painted_plaster_wall", 0.9, Color("2a2723"), {"so_relevo": true, "rug": 0.6}),
		"aviso": "Sem maçaneta, sem fechadura, sem campainha. Essa porta não abre por fora."})
	_pendente(Vector3(45.0, 2.55, -1.4), 4.0, Color("5a5a52"), 4.6, 14.0, Color("ffd6a0"), 0.28)
	luz(Vector3(40.6, 2.8, 2.0), Color("ffcf98"), 1.0, 7.0)
	luz(Vector3(45.0, 2.4, -5.6), Color("ffcf98"), 0.8, 7.0)
	# a mesa, o cartão no lugar do prato
	modelo("painted_wooden_table", Vector3(45.0, 0.012, -1.4), 0.0, {"alt": 0.78})
	_mesa_posta(Vector3(44.72, 0.792, -1.4))
	var vc := Node3D.new()
	vc.name = "Cartao13"
	add_child(vc)
	var ct := modelo("f02_cartao", Vector3.ZERO, 0.0, {"esc": 1.35, "colide": "", "tinta": Color("b8a67c")})
	ct.transform = Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.10) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.09), Vector3(44.665, 0.812, -1.4))
	ct.reparent(vc, false)
	pegar("cartao_13", Vector3(44.72, 0.95, -1.4), Vector3(0.6, 0.35, 0.6), vc, _pegou_cartao)
	# sete cadeiras de castigo
	for k in 7:
		modelo("painted_wooden_chair_01", Vector3(39.9 + k * 1.72, 0.012, -7.32), PI + 0.04 * sin(k * 2.7), {"alt": 0.92, "tinta": Color("6e5844")})
	for k in 7:                                                        # o risco que cada encosto fez na parede
		caixa(Vector3(0.44, 0.02, 0.012), Vector3(39.9 + k * 1.72, 0.94, -7.84), liso(Color("5a5244"), 0.9), false)
	interagir(Vector3(45.0, 1.2, -6.9), Vector3(11.0, 1.5, 0.9), "CADEIRAS DA CASA 13 — OLHAR", _olhar_cadeiras13)
	# a casa laranja, a óleo
	var qz := Vector3(41.6, 1.95, 3.82)
	caixa(Vector3(1.50, 1.16, 0.06), qz, liso(Color("a8843c"), 0.4, 0.6), false, Vector3(0, 0, 0.035))
	cartaz(TX + "vila_quadro_casa.jpg", qz - Vector3(0, 0, 0.034), PI, 0.98, -0.035)
	por("f02_luz_quadro", qz + Vector3(0, 0.62, -0.02), PI, Vector3.ONE * 1.6)
	luz(qz + Vector3(0, 0.55, -0.75), Color("ffdca8"), 0.9, 2.8)
	interagir(qz - Vector3(0, 0.1, 0.3), Vector3(1.5, 1.2, 0.5), "QUADRO DA CASA LARANJA — OLHAR", _olhar_casa)
	# por dentro a porta tem maçaneta
	_b9_maq = interagir(Vector3(38.6, 1.15, -2.0), Vector3(0.6, 1.3, 1.1), "ABERTURA DA PORTA — ABRIR POR DENTRO", _abrir_b9_por_dentro)
	quadro("vila_numeros.png", Vector3(51.83, 2.3, -2.0), -PI * 0.5, Vector2(0.84, 0.63), {"grade": Vector2i(8, 4), "i": 31, "alfa": true})
	# o guarda-roupa (E4): cabides, fundo falso
	modelo("f02_roupeiro", Vector3(48.6, 0.012, 3.50), PI, {"bruto": true})
	modelo("vintage_suitcase", Vector3(50.6, 0.012, 3.3), 0.3, {"alt": 0.42})
	luz(Vector3(48.6, 1.9, 2.4), Color("ffcf98"), 0.6, 3.0)
	passagem("E4", Vector3(48.6, 1.2, 3.0), Vector3(1.9, 1.9, 0.6), "GUARDA-ROUPA — ENTRAR", Vector3(48.6, 0.05, 2.1), 0.0, Vector3(50.6, 1.9, 3.83), PI)
	zona("b9", Vector3(45, 2, -2), Vector3(14, 4, 12), {"piso": "wood", "eco": [0.25, 0.8, 0.02, 0.4], "amb": "amb_vila", "amb_db": -30.0})


func _olhar_casa() -> void:
	await main.ler("Casa laranja", "Um quadro a óleo, torto na parede. Casa laranja, telhado vermelho, porta aberta.\n\nÉ a mesma do desenho de giz lá do Pátio. Só que aquele era de criança, e este é de alguém que pintou olhando.\n\nNa janela da esquerda tem uma luz azul. Luz de tela. Alguém deixou uma coisa ligada lá dentro.", [TX + "vila_quadro_casa.jpg"], {"papel": "papel_pautado", "letra": "mao"})
	main.anotar("casa_b9", "Casa 13: um quadro da mesma casa laranja do desenho do Pátio. A porta está aberta, e na janela tem luz de tela.")


func _olhar_cadeiras13() -> void:
	await main.ler("Casa 13", "Sete cadeiras, todas viradas para a parede, encostadas nela. Como se alguém tivesse castigado as cadeiras.\n\nA mesa tem um cartão perfurado no lugar do prato. Treze furinhos.\n\nE a porta... essa porta não tem maçaneta do lado de fora. Só do lado de dentro. Essa casa não é pra entrar. É pra sair.", [], {"papel": "papel_velho"})
	main.anotar("casa13", "Casa 13: cadeiras castigadas de frente para a parede, cartão perfurado na mesa. A porta só abre por dentro.")


func _pegou_cartao() -> void:
	main.falas([["Um cartão perfurado, sozinho numa mesa posta, no lugar do prato.", 2.6], ["Tem o número 13 no canto. Treze furinhos. Isso não é um cartão de recados. É um cartão de máquina.", 3.0]])
	_atualizar_objetivo()


func _abrir_b9_por_dentro() -> void:
	if main.trocando or not main.livre():
		return
	if not main.marcado("b9_aberta"):
		main.marcar("b9_aberta")
		main.tocar("porta_abre", -8.0)
		main.legenda("Achei a maçaneta: é aqui dentro. A porta destranca pra fora, não pra dentro.", 3.2)
		_b9_porta.mover(true)
		Fita02Andar.prompt(_b9_maq, "", false)


# ================================================================= b10 · Torre do sino
const TC := Vector3(24, 0, 20)
const YT := 16.6

func _torre() -> void:
	var tj := _m.tij_u as Material
	var mad := pbr("dark_wooden_planks", 1.3, Color("9a7a58"))
	var gi := Basis(Vector3.UP, -PI * 0.5)
	var lados := {"n": Transform3D(Basis.IDENTITY, Vector3(19.8, 0, 16)), "s": Transform3D(Basis.IDENTITY, Vector3(19.8, 0, 24)), "o": Transform3D(gi, Vector3(20, 0, 15.8)), "l": Transform3D(gi, Vector3(28, 0, 15.8))}
	var frestas := {"n": [[_v(4.2, 0.55, 1.6, 5.95, "arco")], [_v(4.2, 0.55, 1.6, 14.2, "arco")]], "s": [[], [_v(4.2, 0.55, 1.6, 10.1, "arco")]], "o": [[_v(4.2, 1.5, 2.42)], [_v(4.2, 0.55, 1.6, 8.4, "arco")]], "l": [[_v(4.2, 0.55, 1.6, 3.9, "arco")], [_v(4.2, 0.55, 1.6, 12.2, "arco")]]}
	for l: String in lados:
		var t: Transform3D = lados[l]
		for k in 2:
			malha(Fita02Azulejo.muro(8.4, 8.3 * (k + 1), 0.4, frestas[l][k], 0.0, 8.3 * k), t, tj)
		malha(Fita02Azulejo.muro(8.4, 19.9, 0.4, [_v(2.45, 2.6, 2.05, YT + 0.95, "arco"), _v(5.95, 2.6, 2.05, YT + 0.95, "arco")], 0.0, YT), t, tj)
		var base := 2.42 if l == "o" else 0.0
		for q: Array in [[0.0, 3.45, 0.0, YT + 0.95], [4.95, 8.4, 0.0, YT + 0.95], [3.45, 4.95, base, YT + 0.95], [0.0, 8.4, YT + 3.0, YT + 3.3]]:
			solido(_cx(Vector3(float(q[1]) - float(q[0]), float(q[3]) - float(q[2]), 0.4)), t * Transform3D(Basis.IDENTITY, Vector3((float(q[0]) + float(q[1])) * 0.5, (float(q[2]) + float(q[3])) * 0.5, 0)))
		solido(_cx(Vector3(8.4, 2.1, 0.12)), t * Transform3D(Basis.IDENTITY, Vector3(4.2, YT + 1.98, 0)), true)
		var bz := t.basis.z
		var c := t * Vector3(4.2, 0, 0)
		for y: float in [8.3, YT, YT + 0.95, 19.9]:                    # cordões de pedra por fora
			var fora := bz * (0.24 if (c - TC).dot(bz) > 0.0 else -0.24)
			caixa(Vector3(8.9, 0.14, 0.14) if absf(bz.z) > 0.5 else Vector3(0.14, 0.14, 8.9), c + Vector3(0, y, 0) + fora, _m.laje, false)
	_oclusores.append(Transform3D(Basis.IDENTITY.scaled(Vector3(8.0, 16.0, 0.2)), TC + Vector3(0, 8, -4)))
	_telhado(19.8, 15.8, 28.2, 24.2, 19.9, 2.0, "x", 0.35, true)
	teto(20, 16, 28, 24, 19.86, mad, 0.06)
	piso(20.2, 16.2, 27.8, 23.8, 0.012, pbr("slate_floor", 1.8, Color("9a9a98")), 0.3)
	_porta(Vector3(20, 0.012, 20), "z", 1.5, {"nome": "PORTA"})
	placa("TORRE DO SINO", Vector3(19.78, 2.95, 20), -PI * 0.5, 0.30, Color("e8dcc0"), "Oswald")
	var tl := Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(19.80, 2.30, 18.5))
	por_t("f02_lanterna_beco", tl)
	var lz := luz(tl * Vector3(0, -0.1, 0.44), Color("ffc27c"), 1.6, 8.0, true)
	lz.set_meta("base", 1.6)
	_lampadas.append(lz)
	# oito lances de madeira em volta do poço
	var gm := pbr("dark_wood", 0.9, Color("8a6a48"))
	const A := 3.15
	const B := 2.5
	var rise := YT / 8.0
	var ini: Array = [[Vector3(-B, 0, A), -PI * 0.5], [Vector3(A, 0, B), 0.0], [Vector3(B, 0, -A), PI * 0.5], [Vector3(-A, 0, -B), PI]]
	var pat: Array = [Vector3(A, 0, A), Vector3(A, 0, -A), Vector3(-A, 0, -A), Vector3(-A, 0, A)]
	var bor: Array = [[Vector3(-B, 0, B), Vector3(B, 0, B)], [Vector3(B, 0, B), Vector3(B, 0, -B)], [Vector3(B, 0, -B), Vector3(-B, 0, -B)], [Vector3(-B, 0, -B), Vector3(-B, 0, B)]]
	for k in 8:
		var y0 := rise * k
		var q: Array = ini[k % 4]
		escada_reta(TC + (q[0] as Vector3) + Vector3(0, y0, 0), q[1], 1.3, rise, 5.0, mad, null)
		var b := Basis(Vector3.UP, q[1])
		for s: float in [-0.62, 0.62]:                                  # pernas da escada
			var c: Vector3 = TC + (q[0] as Vector3) + b * Vector3(s, 0, -2.5) + Vector3(0, y0 + rise * 0.5 - 0.10, 0)
			caixa(Vector3(0.06, 0.26, Vector2(5.0, rise).length()), c, gm, false, (b * Basis(Vector3.RIGHT, atan2(rise, 5.0))).get_euler())
		if k < 7:
			var p: Vector3 = TC + (pat[k % 4] as Vector3) + Vector3(0, y0 + rise, 0)
			caixa(Vector3(1.34, 0.12, 1.34), p - Vector3(0, 0.06, 0), mad)
			for d: float in [-0.5, 0.5]:
				caixa(Vector3(1.3, 0.12, 0.08), p + Vector3(0, -0.18, d), gm, false)
		var g: Array = bor[k % 4]
		guarda(TC + (g[0] as Vector3) + Vector3(0, y0 + 0.02, 0), TC + (g[1] as Vector3) + Vector3(0, y0 + rise + 0.02, 0), gm, null, 0.98, 1.0)
	# o campanário: piso com o furo da escada e o furo do sino
	for q: Array in [[-2.5, -3.8, 3.8, -0.95], [-2.5, -0.95, -0.95, 0.95], [0.95, -0.95, 3.8, 0.95], [-2.5, 0.95, 3.8, 3.8], [-3.8, 2.5, -2.5, 3.8]]:
		caixa(Vector3(float(q[2]) - float(q[0]), 0.16, float(q[3]) - float(q[1])), TC + Vector3((float(q[0]) + float(q[2])) * 0.5, YT - 0.08, (float(q[1]) + float(q[3])) * 0.5), mad)
	for q: Array in [[Vector3(-0.95, YT, -0.95), Vector3(0.95, YT, -0.95)], [Vector3(-0.95, YT, 0.95), Vector3(0.95, YT, 0.95)], [Vector3(-0.95, YT, -0.95), Vector3(-0.95, YT, 0.95)], [Vector3(0.95, YT, -0.95), Vector3(0.95, YT, 0.95)], [Vector3(-2.5, YT, -3.8), Vector3(-2.5, YT, 2.5)]]:
		guarda(TC + (q[0] as Vector3), TC + (q[1] as Vector3), gm, null, 0.98, 1.0)
	for x: float in [-1.0, 1.0]:                                       # o jugo do sino
		caixa(Vector3(0.18, 0.22, 7.6), TC + Vector3(x * 0.80, 19.60, 0), gm, false)
	_sino = Node3D.new()
	_sino.position = TC + Vector3(0, 19.42, 0)
	add_child(_sino)
	modelo("f02_sino_torre", Vector3.ZERO, 0.0, {"bruto": true, "colide": ""}).reparent(_sino, false)
	tubo(PackedVector3Array([TC + Vector3(0.0, 18.0, 0), TC + Vector3(0.02, 9.0, 0.02), TC + Vector3(0, 1.1, 0)]), 0.022, pbr("rough_linen", 0.25, Color("c8b080")), false, true, 9)
	esfera(Vector3(0.06, 0.10, 0.06), TC + Vector3(0, 1.05, 0), pbr("rough_linen", 0.25, Color("a83a30")))
	for q: Array in [[0.55, 7.0], [-0.55, 5.2]]:                       # pesos do relógio que não existe
		caixa(Vector3(0.010, 18.6 - float(q[1]), 0.010), TC + Vector3(q[0], (18.6 + float(q[1])) * 0.5, 0.4), _m.zinco, false)
		cilindro(0.13, 0.9, TC + Vector3(q[0], float(q[1]) - 0.45, 0.4), liso(Color("4a4e52"), 0.4, 0.7), false)
	interagir(TC + Vector3(0, 1.3, 0), Vector3(0.5, 1.1, 0.5), "CORDA DO SINO — PUXAR", _puxar_sino)
	for q: Array in [[Vector3(2.9, 2.6, -2.9), 2.6, 1.05], [Vector3(-2.9, 6.6, 2.9), 2.4, 1.20], [Vector3(2.9, 11.0, -2.9), 2.4, 0.95], [Vector3(-2.9, 15.0, -2.9), 2.2, 4.48]]:
		var p: Vector3 = TC + (q[0] as Vector3)
		modelo("Lantern_01", p, 0.4, {"alt": 0.40, "colide": "", "sombra": false})
		cilindro(0.007, q[2], p + Vector3(0, 0.38 + float(q[2]) * 0.5, 0), _m.ferro, false, Vector3.ZERO, -1.0, "", 6)      # a corrente até o lance de cima
		var l := luz(p - Vector3(0, 0.1, 0), Color("ffbc70"), q[1], 9.5, true)
		l.set_meta("base", q[1])
		_lampadas.append(l)
	for q: Array in [[2.7, 2.7, 3.4], [-2.9, 2.9, 2.2]]:
		modelo("Lantern_01", TC + Vector3(q[0], YT + 2.55, q[1]), 0.4, {"alt": 0.40, "colide": "", "sombra": false})
		cilindro(0.007, 0.34, TC + Vector3(q[0], YT + 3.10, q[1]), _m.ferro, false, Vector3.ZERO, -1.0, "", 6)
		luz(TC + Vector3(q[0], YT + 2.5, q[1]), Color("ffcf98"), q[2], 9.0, true).distance_fade_begin = 110.0
	alvo_foto("foto_vila", Vector3(-4.0, 8.5, -34.0), 78.0, func() -> bool: return main.feito("ordem_maquinas"), _foto_vila_feita, true)
	zona("b10", TC + Vector3(0, 7.6, 0), Vector3(8, 15.6, 8), {"piso": "wood", "eco": [0.7, 0.4, 0.02, 0.7], "amb": "amb_vila", "amb_db": -24.0})
	zona("b10", TC + Vector3(0, 18.2, 0), Vector3(8, 3.6, 8), {"piso": "wood", "eco": [0.5, 0.5, 0.02, 0.6], "amb": "amb_becos", "amb_db": -20.0})


func _puxar_sino() -> void:
	main.tocar("trancado", -12.0)
	if _sino_parado:
		main.legenda("Puxo a corda. O sino nem se mexe. Ele só obedecia às máquinas.", 3.4)
	else:
		main.legenda("Puxo a corda e ela puxa de volta. Quem bate esse sino não sou eu.", 3.4)


func _foto_vila_feita() -> void:
	main.legenda("A vila inteira parada, vista de cima. Todas as janelas acesas, nenhuma acesa por alguém.", 4.6)
	_atualizar_objetivo()


# ================================================================= a badalada
func _badalada() -> void:
	_bateu += 1
	var d: float = main.player.global_position.distance_to(TC + Vector3(0, 18, 0))
	main.tocar("sino_badala", clampf(-1.0 - d * 0.10, -11.0, -1.0))
	if _sino != null:
		var tw := create_tween()
		for a: float in [0.42, -0.38, 0.27, -0.17, 0.08, 0.0]:
			tw.tween_property(_sino, "rotation:x", a, 0.62).set_trans(Tween.TRANS_SINE)
	main.tremer(0.12, 0.5)
	_mudar((_estado + 1) % 3)
	if _bateu == 1 and not main.marcado("fio_sino_b"):
		main.marcar("fio_sino_b")
		main.legenda("Um sino. E o chão respondeu.", 3.0)


## Primeira vez que ela vê uma casa andar.
func _ver_casa_andar() -> void:
	if main.marcado("fio_casa_b2") or main.sala != "b2":
		return
	for h in _casas:
		var y: float = h["y"]
		if y > -0.4 or y < -DESCE + 0.8:
			continue
		var c: Vector3 = h["c"]
		if c.distance_to(main.player.global_position) < 17.0 and main.player.camera.is_position_in_frustum(c + Vector3(0, 2.0, 0)):
			main.marcar("fio_casa_b2")
			main.falas([["A casa andou. A casa inteira, com a luz acesa e tudo.", 2.8], ["Então o caminho que eu fiz não vale mais.", 2.6]])
			main.anotar("casas_b2", "Becos: a cada badalada umas casas descem no chão e outras sobem. A vila tem três plantas. O chão marcado de amarelo é onde ela muda.")
			return


func _parar_sino() -> void:
	_sino_parado = true
	if _estado != 0:
		_mudar(0)


func _piscar(delta: float) -> void:
	if _pisca <= 0.0:
		return
	_pisca -= delta
	var k := 1.0
	if _pisca > 0.0:
		k = 1.0 - 0.35 * sin(PI * clampf(_pisca / 1.6, 0.0, 1.0)) if main.calmo else 0.45 + 0.55 * absf(sin(_pisca * 23.0) * sin(_pisca * 9.1 + 1.0))
	for l in _lampadas:
		if is_instance_valid(l):
			l.light_energy = float(l.get_meta("base")) * k
	for v: ShaderMaterial in _vidros.values():
		v.set_shader_parameter("acesa", k)


## O Magrelo na janela do cruzamento: apaga quando ela chega perto ou encara demais.
var _vulto_t := 0.0

func _ver_vulto(delta: float) -> void:
	if _vulto_some or _vulto_m == null:
		return
	var p := Vector3(-9.0, 4.3, -3.2)
	var d: float = main.player.global_position.distance_to(p)
	if d > 34.0 or main.player.global_position.x < -9.0:
		return
	if d < 24.0 and main.player.camera.is_position_in_frustum(p):
		_vulto_t += delta
	if d < 9.5 or _vulto_t > 5.0:
		_vulto_some = true
		var tw := create_tween()
		tw.tween_method(func(x: float) -> void: _vulto_m.set_shader_parameter("acesa", x), 1.0, 0.0, 0.10)
		tw.parallel().tween_property(_vulto_l, "light_energy", 0.0, 0.10)
		tw.tween_callback(func() -> void: _vulto_m.set_shader_parameter("vulto", 0.0))
		tw.tween_interval(2.2)
		tw.tween_method(func(x: float) -> void: _vulto_m.set_shader_parameter("acesa", x), 0.0, 1.0, 0.25)
		tw.parallel().tween_property(_vulto_l, "light_energy", 0.22, 0.25)
		if not main.marcado("vulto_b2"):
			main.marcar("vulto_b2")
			main.tocar("disjuntor", -14.0, 0.8)
			main.anotar("vulto_b2", "Becos: uma silhueta branca numa janela alta do cruzamento. Quando cheguei perto a luz apagou. Quando voltou, não tinha mais ninguém.")
			main.falas([["Tinha alguém naquela janela. Branco. Comprido.", 2.6], ["É a única janela acesa com alguém dentro. E ele apagou a luz.", 3.0]])


# ================================================================= construir, ambiente e estado
func construir() -> void:
	_materiais()
	for parte: Callable in [_galpao, _becos, _casas_moveis, _avenida, _largo, _barraca1, _casa_plantas, _casa_maquinas, _sotao, _varal, _avesso, _casa_primeiro, _casa13, _torre]:
		parte.call()
		despejar()
		fechar_lotes()
	_comp = _achar("FOLHAS SOLTAS — COMPARAR")
	assar_nav()


func _achar(texto: String) -> Area3D:
	for n in find_children("*", "Area3D", true, false):
		if n.has_meta("interaction") and str((n.get_meta("interaction") as Dictionary).get("prompt", "")) == texto:
			return n
	return null


func ambiente(env: Environment) -> void:
	env.ambient_light_color = Color(0.42, 0.50, 0.74)
	env.ambient_light_energy = 1.3
	env.tonemap_exposure = 1.14
	env.glow_intensity = 0.42
	env.glow_bloom = 0.03
	env.glow_hdr_threshold = 1.25
	env.ssao_enabled = true
	env.ssr_enabled = true
	env.ssr_max_steps = 48
	env.ssr_fade_out = 1.6
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.013
	env.volumetric_fog_albedo = Color(0.80, 0.84, 0.95)
	env.volumetric_fog_anisotropy = 0.45
	env.volumetric_fog_length = 60.0
	env.volumetric_fog_ambient_inject = 0.10
	env.sdfgi_enabled = false                                          # sala fechada: a luz é toda de lâmpada, igual em qualquer qualidade


## [cor do ambiente, energia, exposição, preenchimento da câmera]
const LUZ_SALA := {
	"b1": [Color(0.44, 0.54, 0.84), 0.62, 1.16, 0.30], "b2": [Color(0.44, 0.54, 0.84), 0.60, 1.16, 0.30],
	"b3": [Color(0.64, 0.58, 0.48), 0.92, 1.08, 0.34], "b4": [Color(0.62, 0.57, 0.47), 0.86, 1.08, 0.34],
	"b5": [Color(0.44, 0.54, 0.84), 0.66, 1.16, 0.30], "b6": [Color(0.62, 0.48, 0.38), 0.86, 1.08, 0.28],
	"b7": [Color(0.60, 0.54, 0.48), 0.74, 1.10, 0.30], "b8": [Color(0.52, 0.53, 0.56), 1.05, 1.12, 0.34],
	"b9": [Color(0.54, 0.53, 0.52), 0.95, 1.10, 0.32], "b10": [Color(0.44, 0.54, 0.84), 0.95, 1.18, 0.34],
}
var _luz_agora: Array = []

func _luz_da_sala(delta: float) -> void:
	var l: Array = LUZ_SALA.get(main.sala, LUZ_SALA["b1"])
	if _luz_agora.is_empty() or delta <= 0.0:
		_luz_agora = l.duplicate()
	elif _luz_agora == l:
		return
	else:
		var k := 1.0 - exp(-delta * 3.2)
		_luz_agora = [(_luz_agora[0] as Color).lerp(l[0], k), lerpf(_luz_agora[1], l[1], k), lerpf(_luz_agora[2], l[2], k), lerpf(_luz_agora[3], l[3], k)]
		if absf(float(_luz_agora[1]) - float(l[1])) < 0.004:
			_luz_agora = l.duplicate()
	main.cor_ambiente(_luz_agora[0])
	main.base_ambiente(_luz_agora[1], _luz_agora[2])
	main.fill_luz(_luz_agora[3])


func ao_entrar() -> void:
	_luz_da_sala(0.0)
	if not main.entrou_na_sala.is_connected(_ao_sala):
		main.entrou_na_sala.connect(_ao_sala)
	if main.robo:
		_congelado = true
	if main.marcado("escada_b8"):
		lote("cordinha", false)
		Fita02Andar.prompt(_cordinha, "", false)
		_abrir_sotao(false)
	_estado_folhas()
	if main.feito("ordem_maquinas"):
		_sino_parado = true
	_mudar(0, true)
	_t_bad = CICLO - 14.0                                              # a primeira badalada chega cedo, ela ainda no largo
	if main.marcado("vulto_b2"):
		_vulto_some = true
		_vulto_m.set_shader_parameter("vulto", 0.0)
	if main.marcado("contrato_b6"):
		_sombra_i = 2
		for k in 3:
			_sombra[k].visible = k == 2
	if main.marcado("b9_aberta") and _b9_porta != null:
		_b9_porta.mover(true)
		Fita02Andar.prompt(_b9_maq, "", false)
	_atualizar_objetivo()


func _ao_sala(id: String) -> void:
	flash = 0.10 if id == "b10" else 1.0                               # lá de cima o flash só clarearia o parapeito
	if id == "b1" and not main.marcado("fio_vila"):
		main.marcar("fio_vila")
		main.falas([["Uma rua. Dentro de um prédio.", 2.2], ["Tudo aceso. E nem um barulho de prato, de televisão, de gente.", 3.0]])


func _atualizar_objetivo() -> void:
	var t := ""
	if not main.marcado("planta_vigente"):
		t = "Casa das plantas, a oeste dos becos: descobrir qual prancha está valendo. Os cartazes “PLANTA DO DIA” mostram o caminho."
	elif not main.feito("carbono") or not main.feito("corda"):
		t = "O Varal de fitas, a leste dos becos, abre com a planta. Quero o carbono e a corda."
	elif not main.feito("ordem_maquinas"):
		t = "Casa das máquinas, ao norte dos becos: devolver cada folha à máquina com o mesmo defeito."
	elif not main.feito("foto_vila"):
		t = "Torre do sino, no largo: subir e fotografar a vila parada."
	else:
		t = "Sótão da casa das máquinas: puxar a cordinha e descer pela escada retrátil (E2)."
	main.objetivo(t)


func _process(delta: float) -> void:
	if main == null or main.player == null:
		return
	_mexer_casas(delta)
	_mexer_mini(delta)
	_piscar(delta)
	_luz_da_sala(delta)
	if _boneca != null and main.sala == "b3":
		var p: Vector3 = main.player.global_position
		_boneca.position = _mapa(Vector3(clampf(p.x, -53.0, 63.0), 0, clampf(p.z, -77.0, 43.0)))
		_boneca.rotation.y = main.player.rotation.y + PI
	if main.sala == "b4":
		var v := 0.055 if _seis() else 0.030
		_papel_v = move_toward(_papel_v, 0.0 if main.feito("ordem_maquinas") else v, delta * 0.05)
		for k in _papel_m.size():
			_papel_m[k].uv1_offset.y += _papel_v * delta / 2.4 * (1.0 if _seis() else 0.7 + 0.12 * k)
	if _vela != null and main.sala == "b6":
		var t := Time.get_ticks_msec() * 0.001
		_vela.light_energy = 3.4 * (0.90 + 0.07 * sin(t * 9.0) + 0.05 * sin(t * 23.0 + 1.0))
	_ver_sombra()
	if main.trocando:
		return
	_ver_vulto(delta)
	_ver_casa_andar()
	if _sino_parado or _congelado or not main.livre():
		return
	_t_bad += delta
	if not _avisou and _t_bad >= CICLO - 1.6:
		_avisou = true
		_pisca = 1.6
	if _t_bad >= CICLO:
		_t_bad = 0.0
		_avisou = false
		_badalada()


# ================================================================= vistas (revisão visual)
func _celula(c: int, l: int) -> Vector3:
	return Vector3(GX + (c + 0.5) * CEL, 0.05, GZ + (l + 0.5) * CEL)


func _vista_parada() -> void:
	_congelado = true


func _vista_movendo() -> void:
	_congelado = true
	_mudar(1)
	for h in _casas:
		h["y"] = -DESCE * 0.42
		(h["no"] as Node3D).position.y = h["y"]
		(h["no"] as Node3D).visible = true
	for m in _mini:
		(m["no"] as Node3D).position.y = -float(m["h"]) * 0.42


func _vista_volta() -> void:
	_mudar(0, true)


func _vista_maquinas() -> void:
	main.robo = false
	main.andar.call("_comparar")


func vistas() -> Array:
	var pl: Array = _onde_planta[2]
	var bp := Basis(Vector3.UP, float(pl[1]) + 0.35)
	return [
		["b1_chegada", Vector3(3.4, 0.05, 40.6), 11.0, 3.0, Callable(_vista_parada)],
		["b1_largo", Vector3(-13.0, 0.05, 39.0), -38.0, 7.0],
		["b1_portao", Vector3(2.4, 0.05, 20.5), 5.0, 6.0],
		["b1_loja", Vector3(-12.4, 0.05, 15.2), 22.0, 2.0],
		["b1_torre", Vector3(4.6, 0.05, 32.0), -58.0, 16.0],
		["b1_escada", Vector3(4.2, 0.05, 36.0), 146.0, 8.0],
		["b7_barraca", Vector3(-18.6, 0.05, 28.0), 90.0, -1.0],
		["b2_cruzamento", Vector3(1.6, 0.05, 7.4), 6.0, 5.0],
		["b2_vulto", Vector3(1.5, 0.05, -5.8), 76.0, 9.0],
		["b2_avenida", Vector3(29.6, 0.05, 6.2), 82.0, 4.0],
		["b2_casa13", Vector3(30.6, 0.05, 1.6), -66.0, 3.0],
		["b2_beco", _celula(8, 6), 0.0, 5.0],
		["b2_beco2", _celula(5, 5), 90.0, 6.0],
		["b2_planta", ((pl[0] as Vector3) + bp.z * 2.0) * Vector3(1, 0, 1) + Vector3(0, 0.05, 0), rad_to_deg(float(pl[1]) + 0.35), 3.0],
		["b2_movendo", _celula(9, 5), 40.0, 4.0, Callable(_vista_movendo)],
		["b3_atelie", Vector3(-39.2, 0.05, -37.6), 62.0, 0.0, Callable(_vista_volta)],
		["b3_maquete", Vector3(-46.8, 0.05, -30.9), -8.0, -36.0],
		["b3_pranchas", Vector3(-50.6, 0.05, -31.0), 72.0, 3.0],
		["b4_entrada", Vector3(14.0, 0.05, -63.2), 0.0, 5.0],
		["b4_papel", Vector3(12.6, 0.05, -67.6), 62.0, 12.0],
		["b4_chefe", Vector3(14.6, 0.05, -72.6), 8.0, -4.0],
		["b8_sotao", Vector3(19.4, 6.35, -69.6), 82.0, 0.0],
		["b8_poco", Vector3(10.0, 6.35, -68.8), 66.0, -14.0],
		["b8_janela", Vector3(13.4, 6.35, -65.4), 180.0, -6.0],
		["b5_varal", Vector3(39.4, 0.05, -26.0), -90.0, 3.0],
		["b5_meio", Vector3(53.6, 0.05, -18.6), 58.0, 4.0],
		["b5_avesso", Vector3(42.4, 0.05, -39.0), 14.0, 4.0],
		["b6_mesa", Vector3(-43.6, 0.05, -12.4), 20.0, 0.0],
		["b6_contrato", Vector3(-48.2, 0.05, -14.6), 72.0, 2.0],
		["b9_casa13", Vector3(39.6, 0.05, 1.4), -64.0, -2.0],
		["b9_quadro", Vector3(42.4, 0.05, 0.8), 164.0, 3.0],
		["b10_poco", Vector3(22.4, 0.05, 18.0), -128.0, 46.0],
		["b10_sino", Vector3(21.9, 16.65, 22.9), -40.0, 24.0],
		["b10_alto", Vector3(23.2, 16.65, 17.2), 29.0, -9.0],
		["b10_foto", Vector3(23.2, 16.65, 17.2), 28.4, -11.0, Callable(_vista_volta), "foto"],
		["b4_janela", Vector3(14.0, 0.05, -73.8), 0.0, -8.0, Callable(_vista_maquinas)],
	]


# ================================================================= robô
func _fechada(t: String, l: int, c: int, e: int) -> bool:
	if _fixas.has(_chave(t, l, c)):
		return true
	for h in _dados["moveis"]:
		if h["t"] == t and int(h["l"]) == l and int(h["c"]) == c:
			return int(h["sobe"][e]) == 1
	return false


## Caminho pelas células (coluna, linha) na planta e, em pontos do mapa.
func _trilha(a: Vector2i, b: Vector2i, e := 0) -> Array:
	var pai := {a: a}
	var fila: Array[Vector2i] = [a]
	var i := 0
	while i < fila.size() and not pai.has(b):
		var u := fila[i]
		i += 1
		for q: Array in [[Vector2i.UP, "N", u.y, u.x], [Vector2i.DOWN, "N", u.y + 1, u.x], [Vector2i.LEFT, "O", u.y, u.x], [Vector2i.RIGHT, "O", u.y, u.x + 1]]:
			var v: Vector2i = u + (q[0] as Vector2i)
			if v.x < 0 or v.y < 0 or v.x >= COL or v.y >= LIN or pai.has(v) or _fechada(q[1], q[2], q[3], e):
				continue
			pai[v] = u
			fila.append(v)
	var out := []
	if not pai.has(b):
		return out
	var p := b
	while true:
		out.push_front(_celula(p.x, p.y))
		if p == a:
			break
		p = pai[p]
	return out


## Anima as três plantas de verdade e confere cada casa por física.
var _plantas_ok := ""

func _testar_plantas() -> void:
	_plantas_ok = ""
	var esp := get_world_3d().direct_space_state
	for e: int in [1, 2, 0]:
		_mudar(e)
		var t := 0.0
		while t < 9.0 and _casas.any(func(h: Dictionary) -> bool: return not is_equal_approx(h["y"], 0.0 if h["alta"] else -DESCE)):
			await get_tree().process_frame
			t += get_process_delta_time()
		await get_tree().physics_frame
		await get_tree().physics_frame
		for h in _casas:
			var q := PhysicsPointQueryParameters3D.new()
			q.position = (h["c"] as Vector3) + Vector3(0, 1.5, 0)
			q.collision_mask = 1
			var cheio := not esp.intersect_point(q, 1).is_empty()
			if cheio != (int(h["sobe"][e]) == 1):
				_plantas_ok += " S%d%s" % [e, h["c"]]
	if _plantas_ok == "":
		_plantas_ok = "ok"


func roteiro() -> Array:
	var P := func(x: float, z: float) -> Vector3: return Vector3(x, 0.05, z)
	var r: Array = []
	var pri := Vector2i(0, 11)
	var pla := Vector2i(0, 5)
	var var_ := Vector2i(17, 8)
	var maq := Vector2i(12, 0)
	r.append(["reto", [P.call(4.6, 35.0), P.call(8.4, 24.0), P.call(8.8, 20.5)], 0.5])
	r.append(["usar", "ORELHÃO — ESCUTAR"])
	r.append(["reto", [P.call(4.0, 31.6), P.call(-8.0, 31.0), P.call(-17.0, 28.2), P.call(-21.0, 28.0), P.call(-23.0, 28.0)], 0.5])
	r.append(["usar", "BARRACA — DESCANSAR"])
	r.append(["esperar", func() -> bool: return main.save.d["ponto"] == "barraca", 8.0, "descansou na barraca"])
	r.append(["usar", "RECADO DA BARRACA — LER"])
	r.append(["reto", [P.call(-21.0, 28.0), P.call(-17.0, 27.4), P.call(-5.6, 19.0), P.call(-0.4, 12.4), P.call(0.0, 7.0)], 0.5])
	r.append(["fazer", _testar_plantas])
	r.append(["conferir", "as três plantas da vila batem com os dados", func() -> bool: return _plantas_ok == "ok"])
	r.append(["reto", [P.call(-6.4, 6.2), P.call(-31.2, 5.6), P.call(-31.4, -8.6), P.call(-34.0, -9.8)] + _trilha(pri, pla) + [P.call(-36.4, -38.0), P.call(-39.6, -38.0)], 0.5])
	r.append(["usar", "PLANTA 09 — LER O PONTO"])
	r.append(["usar", "MAQUETE DA VILA — OLHAR"])
	r.append(["usar", "ORÇAMENTO DA VILA — LER"])
	r.append(["responder", "09"])
	r.append(["usar", "CARIMBO DA PLANTA VIGENTE"])
	r.append(["conferir", "planta vigente", func() -> bool: return main.marcado("planta_vigente")])
	r.append(["reto", [P.call(-40.4, -36.6), P.call(-39.6, -38.0), P.call(-36.4, -38.0)] + _trilha(pla, pri) + [P.call(-36.9, -14.0)], 0.5])
	r.append(["usar", "PORTA", Vector3(-38, 1.2, -14)])
	r.append(["fazer", func() -> void: await main.esperar(1.0)])
	r.append(["reto", [P.call(-39.6, -14.0), P.call(-43.4, -13.4)], 0.5])
	r.append(["usar", "MESA POSTA — OLHAR"])
	r.append(["usar", "CONTRATO NA PAREDE — LER"])
	r.append(["reto", [P.call(-47.0, -12.4), P.call(-43.2, -12.6), P.call(-39.6, -14.0), P.call(-36.9, -14.0), P.call(-34.0, -14.0), P.call(-34.0, -9.6), P.call(-20.0, -8.4), P.call(-7.6, -8.6), P.call(6.0, -8.6), P.call(27.6, -8.4), P.call(31.4, -3.0), P.call(36.2, -2.0)], 0.5])
	r.append(["fazer", func() -> void: main.marcar("b9_aberta")])
	r.append(["usar", "PORTA", Vector3(38, 1.2, -2)])
	r.append(["fazer", func() -> void: await main.esperar(1.0)])
	r.append(["reto", [P.call(39.6, -2.0), P.call(42.4, -2.8)], 0.5])
	r.append(["usar", "CADEIRAS DA CASA 13 — OLHAR"])
	r.append(["usar", "QUADRO DA CASA LARANJA — OLHAR"])
	r.append(["usar", "CARTÃO COM FURINHOS — PEGAR"])
	r.append(["conferir", "pegou o cartão 13", func() -> bool: return main.tem("cartao_13")])
	r.append(["reto", [P.call(42.4, -2.8), P.call(39.6, -2.0), P.call(36.2, -2.0), P.call(31.0, -4.6), P.call(25.6, -8.4), P.call(22.0, -9.8)] + _trilha(Vector2i(14, 11), var_) + [P.call(36.8, -26.0)], 0.5])
	r.append(["usar", "PORTA", Vector3(38, 1.2, -26)])
	r.append(["fazer", func() -> void: await main.esperar(1.0)])
	r.append(["reto", [P.call(39.8, -26.0), P.call(42.2, -27.0)], 0.5])
	r.append(["usar", "FITA DE CARBONO — PEGAR"])
	r.append(["usar", "CARBONO — LER CONTRA A LUZ"])
	r.append(["usar", "CORDA DO VARAL — PEGAR"])
	r.append(["conferir", "carbono e corda", func() -> bool: return main.tem("carbono") and main.tem("corda")])
	r.append(["ir", P.call(46.0, -32.4)])
	r.append(["usar", "PORTÃO DE SERVIÇO", Vector3(46, 1.2, -34)])
	r.append(["fazer", func() -> void: await main.esperar(1.0)])
	r.append(["reto", [P.call(46.0, -35.8), P.call(42.0, -36.0), P.call(41.9, -45.8)], 0.5])
	r.append(["usar", "COSTAS DAS CASAS — OLHAR"])
	r.append(["reto", [P.call(41.9, -52.0), P.call(41.9, -70.0), P.call(25.6, -70.0)], 0.5])
	r.append(["usar", "PORTA DE SERVIÇO", Vector3(24, 1.2, -70)])
	r.append(["fazer", func() -> void: await main.esperar(1.0)])
	r.append(["reto", [P.call(22.4, -70.0), P.call(20.6, -71.4), P.call(14.0, -71.4), P.call(14.0, -74.0)], 0.5])
	r.append(["usar", "FOLHAS SOLTAS — COMPARAR"])
	r.append(["esperar", func() -> bool: return _seis(), 14.0, "seis folhas devolvidas"])
	r.append(["usar", "COPIAR O QUE AS SEIS ESCREVEM"])
	r.append(["esperar", func() -> bool: return main.feito("ordem_maquinas"), 8.0, "ordem das máquinas"])
	r.append(["ir", P.call(20.4, -64.6)])
	r.append(["usar", "CORDINHA — PUXAR"])
	r.append(["esperar", func() -> bool: return main.marcado("escada_b8"), 5.0, "cordinha puxada"])
	r.append(["ir", P.call(14.0, -64.0)])
	r.append(["usar", "PORTA", Vector3(14, 1.2, -62)])
	r.append(["fazer", func() -> void: await main.esperar(1.0)])
	var sai := _trilha(maq, Vector2i(11, 11))
	r.append(["reto", [P.call(14.0, -60.4)] + sai + [P.call(10.0, -9.4), P.call(5.0, -8.6), P.call(3.6, -4.0), P.call(3.2, 5.0), P.call(0.0, 7.6), P.call(0.0, 13.0), P.call(8.0, 18.0), P.call(17.4, 20.0)], 0.5])
	r.append(["usar", "PORTA", Vector3(20, 1.2, 20)])
	r.append(["fazer", func() -> void: await main.esperar(1.0)])
	var sobe: Array = [P.call(21.2, 20.4), P.call(20.8, 21.6), P.call(20.8, 23.25)]
	var qs := [Vector3(3.28, 0, 3.28), Vector3(3.28, 0, -3.28), Vector3(-3.28, 0, -3.28), Vector3(-3.28, 0, 3.28)]
	for k in 8:
		sobe.append(TC + (qs[k % 4] as Vector3) + Vector3(0, YT / 8.0 * (k + 1) + 0.05, 0))
	r.append(["reto", sobe + [TC + Vector3(-1.7, YT + 0.05, 3.2), TC + Vector3(-1.7, YT + 0.05, -2.0), TC + Vector3(-0.9, YT + 0.05, -2.8)], 0.45])
	r.append(["conferir", "subiu a torre andando", func() -> bool: return main.player.global_position.y > 16.0])
	r.append(["foto", "foto_vila", Vector3(23.1, YT + 0.05, 17.2)])
	r.append(["conferir", "foto da vila no álbum", func() -> bool: return main.feito("foto_vila")])
	var desce: Array = [TC + Vector3(-1.7, YT + 0.05, -2.0), TC + Vector3(-1.7, YT + 0.05, 3.2)] + sobe.slice(3)
	var volta: Array = sobe.duplicate()
	volta.reverse()
	r.append(["reto", desce.slice(0, 2) + volta + [P.call(18.6, 20.0), P.call(8.0, 18.0), P.call(0.0, 13.0), P.call(0.0, 7.6), P.call(3.2, 5.0), P.call(3.6, -4.0), P.call(5.0, -8.6), P.call(10.0, -9.4)] + _trilha(Vector2i(11, 11), maq) + [P.call(14.0, -60.4), P.call(14.0, -63.6), P.call(19.9, -63.6)], 0.28])
	r.append(["usar", "ESCADA DO SÓTÃO — SUBIR"])
	r.append(["esperar", func() -> bool: return main.player.global_position.y > 6.0, 6.0, "subiu ao sótão"])
	r.append(["usar", "JANELA DO SÓTÃO — OLHAR"])
	r.append(["passagem", "E2"])
	return r
