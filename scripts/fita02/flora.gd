class_name Fita02Flora
extends RefCounted
## Flores do Jardim, geradas na hora: uma malha leve por espécie, com cor por vértice, para plantar aos milhares:
##   folhagem(ts, {"malha": Fita02Flora.malha("tulipa"), "usa_cor": 1.0, "cor": a, "cor2": b, "flor": c, "flores": 0.2})
## Alfa do vértice: 1 = pétala (recebe a cor do pé), 0 = verde e miolo (cor própria). UV.y = altura (o vento usa).

const VERDE := Color("4a7432")
const CLARO := Color("7aa04a")
static var _prontas := {}


static func malha(nome: String) -> ArrayMesh:
	if not _prontas.has(nome):
		var f := Fita02Flora.new()
		f._st.begin(Mesh.PRIMITIVE_TRIANGLES)
		f._g.seed = hash(nome)
		f.call(nome)
		_prontas[nome] = f._st.commit()
	return _prontas[nome]


var _st := SurfaceTool.new()
var _g := RandomNumberGenerator.new()
var _alt := 1.0


func _cor(c: Color, tinge := 0.0) -> Color:
	var l := c.srgb_to_linear()
	return Color(l.r, l.g, l.b, tinge)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, cor: Color) -> void:
	var ordem := [a, b, c, a, c, d] if (c - a).cross(b - a).dot(n) >= 0.0 else [a, c, b, a, d, c]
	for i in 6:
		_st.set_color(cor)
		_st.set_normal(n)
		_st.set_uv(Vector2(0.5, clampf(ordem[i].y / _alt, 0.0, 1.0)))
		_st.add_vertex(ordem[i])


## Fita ao longo de pts com meia largura por ponto: caule chato, folha, pétala.
func _fita(pts: Array, largs: Array, lado: Vector3, cor: Color, cima := Vector3.UP) -> void:
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var n := (b - a).cross(lado).normalized()
		if n.dot(cima) < 0.0:
			n = -n
		n = (n + cima * 0.45).normalized()
		_quad(a - lado * largs[i], a + lado * largs[i], b + lado * largs[i + 1], b - lado * largs[i + 1], n, cor)


func _haste(a: Vector3, b: Vector3, r: float, cor := VERDE) -> void:
	var c := _cor(cor)
	for k in 3:
		var u := Vector3(cos(TAU * k / 3.0), 0, sin(TAU * k / 3.0))
		var v := Vector3(cos(TAU * (k + 1) / 3.0), 0, sin(TAU * (k + 1) / 3.0))
		_quad(a + u * r, a + v * r, b + v * r * 0.7, b + u * r * 0.7, (u + v).normalized(), c)


func _folhas(n: int, comp: float, larg: float, cor := VERDE, em := 0.0) -> void:
	for i in n:
		var a := i * 2.4 + _g.randf() * 0.5
		var d := Vector3(cos(a), 0, sin(a))
		var l := comp * _g.randf_range(0.7, 1.15)
		var p := d * 0.015 + Vector3(0, em, 0)
		_fita([p, p + d * l * 0.30 + Vector3(0, l * 0.62, 0), p + d * l * 0.72 + Vector3(0, l * 0.72, 0), p + d * l + Vector3(0, l * 0.46, 0)], [larg * 0.4, larg, larg * 0.75, 0.001], Vector3(-d.z, 0, d.x), _cor(cor if i % 2 == 0 else CLARO))


func _eixo(e: Vector3) -> Basis:
	return Basis(Quaternion(Vector3.UP, e.normalized()))


## Pétalas abertas em volta do eixo. abre: 0 = deitada, 90 = de pé.
func _corola(c: Vector3, e: Vector3, n: int, comp: float, larg: float, abre: float, cai: float, tom := 1.0, giro := 0.0) -> void:
	var b := _eixo(e)
	var el := deg_to_rad(abre)
	for i in n:
		var a := TAU * i / n + giro
		var rad := b * Vector3(cos(a), 0, sin(a))
		var d := rad * cos(el) + b.y * sin(el)
		var pts := []
		for t: float in [0.06, 0.42, 0.80, 1.0]:
			pts.append(c + d * comp * t - b.y * cai * comp * t * t)
		_fita(pts, [larg * 0.35, larg, larg * 0.82, larg * 0.18], b * Vector3(-sin(a), 0, cos(a)), _cor(Color(tom, tom, tom), 1.0), b.y)


## Pétalas em taça (tulipa, papoula, rosa). boca: raio da borda em relação à barriga.
func _taca(c: Vector3, e: Vector3, n: int, alto: float, raio: float, larg: float, boca: float, tom := 1.0, giro := 0.0) -> void:
	var b := _eixo(e)
	for i in n:
		var a := TAU * i / n + giro
		var rad := b * Vector3(cos(a), 0, sin(a))
		var pts := []
		for q: Array in [[0.15, 0.0], [1.0, 0.30], [0.96, 0.68], [boca, 1.0]]:
			pts.append(c + rad * raio * q[0] + b.y * alto * q[1])
		_fita(pts, [larg * 0.4, larg, larg * 0.92, larg * 0.28], b * Vector3(-sin(a), 0, cos(a)), _cor(Color(tom, tom, tom), 1.0), rad)


func _miolo(c: Vector3, e: Vector3, r: float, alto: float, cor: Color, n := 8) -> void:
	var b := _eixo(e)
	for i in n:
		var u := b * Vector3(cos(TAU * i / n), 0, sin(TAU * i / n))
		var v := b * Vector3(cos(TAU * (i + 1) / n), 0, sin(TAU * (i + 1) / n))
		_quad(c + u * r, c + v * r, c + v * r * 0.55 + b.y * alto, c + u * r * 0.55 + b.y * alto, (u + v + b.y).normalized(), _cor(cor))
		_quad(c + u * r * 0.55 + b.y * alto, c + v * r * 0.55 + b.y * alto, c + b.y * alto * 1.15, c + b.y * alto * 1.15, b.y, _cor(cor.lightened(0.12)))


func _florzinha(c: Vector3, fora: Vector3, t: float, tom := 1.0) -> void:
	var b := _eixo(fora) * Basis(Vector3.UP, _g.randf() * TAU)
	for u: Array in [[b.x, b.z], [(b.x + b.z).normalized(), (b.x - b.z).normalized()]]:
		_quad(c + u[0] * t - u[1] * t * 0.42, c + u[0] * t + u[1] * t * 0.42, c - u[0] * t + u[1] * t * 0.42, c - u[0] * t - u[1] * t * 0.42, (fora + Vector3.UP * 0.4).normalized(), _cor(Color(tom, tom, tom), 1.0))


func margarida() -> void:
	_alt = 0.42
	for k in 5:
		var a := k * 2.4
		var topo := Vector3(cos(a), 0, sin(a)) * (0.05 + 0.04 * k) + Vector3(0, _g.randf_range(0.24, 0.42), 0)
		_haste(Vector3(topo.x * 0.4, 0, topo.z * 0.4), topo, 0.004)
		var e := Vector3(cos(a) * 0.4, 1.0, sin(a) * 0.4)
		_corola(topo, e, 11, 0.056, 0.0115, 10.0, 0.22, 1.0, _g.randf())
		_miolo(topo, e, 0.017, 0.012, Color("e8b01c"))
	_folhas(8, 0.15, 0.014)


func tulipa() -> void:
	_alt = 0.52
	for k in 4:
		var a := k * 1.7 + 0.4
		var topo := Vector3(cos(a), 0, sin(a)) * (0.03 + 0.03 * k) + Vector3(0, _g.randf_range(0.32, 0.44), 0)
		_haste(Vector3(topo.x * 0.4, 0, topo.z * 0.4), topo, 0.0055, CLARO)
		var e := Vector3(cos(a) * 0.12, 1.0, sin(a) * 0.12)
		_taca(topo, e, 3, 0.082, 0.029, 0.027, 0.72, 0.86, 0.5)
		_taca(topo, e, 3, 0.086, 0.032, 0.028, 0.78, 1.0, 0.5 + TAU / 6.0)
	_folhas(6, 0.32, 0.021, Color("4f7a52"))


func papoula() -> void:
	_alt = 0.62
	for k in 4:
		var a := k * 1.9
		var topo := Vector3(cos(a), 0, sin(a)) * (0.04 + 0.05 * k) + Vector3(0, _g.randf_range(0.36, 0.60), 0)
		_haste(Vector3(topo.x * 0.3, 0, topo.z * 0.3), topo, 0.0032, CLARO)
		var e := Vector3(cos(a) * 0.35, 1.0, sin(a) * 0.35)
		_taca(topo, e, 2, 0.044, 0.050, 0.050, 1.35, 0.86, 0.0)
		_taca(topo, e, 2, 0.040, 0.046, 0.048, 1.30, 1.0, PI * 0.5)
		_miolo(topo + Vector3(0, 0.006, 0), e, 0.013, 0.016, Color("22201c"), 6)
	_folhas(9, 0.20, 0.011, CLARO)


func lavanda() -> void:
	_alt = 0.62
	for k in 9:
		var a := k * 2.4
		var topo := Vector3(cos(a), 0, sin(a)) * (0.02 + 0.017 * k) + Vector3(0, _g.randf_range(0.42, 0.62), 0)
		var pe := Vector3(topo.x * 0.35, 0, topo.z * 0.35)
		_haste(pe, topo, 0.0026, Color("7a9a70"))
		for i in 8:
			var t := 0.60 + 0.40 * i / 7.0
			_florzinha(pe.lerp(topo, t), Vector3(cos(i * 2.1 + a), 0.3, sin(i * 2.1 + a)), 0.017 * (1.25 - 0.6 * (t - 0.6) / 0.4), 0.82 + 0.18 * (i % 2))
	_folhas(12, 0.20, 0.006, Color("7a9a78"))


func dedaleira() -> void:
	_alt = 1.25
	for k in 3:
		var a := k * 2.1
		var h := 1.22 - 0.22 * k
		var pe := Vector3(cos(a), 0, sin(a)) * 0.05
		var topo := pe * 2.0 + Vector3(0, h, 0)
		_haste(pe, topo, 0.007, CLARO)
		for i in 15:
			var t := 0.36 + 0.60 * i / 14.0
			var g := i * 2.4
			var d := Vector3(cos(g), -0.45, sin(g)).normalized()
			_taca(pe.lerp(topo, t), d, 4, 0.060 * (1.25 - t * 0.75), 0.017 * (1.25 - t * 0.7), 0.017 * (1.25 - t * 0.7), 1.5, 0.82 + 0.18 * (i % 2), g)
	_folhas(11, 0.30, 0.036)


func girassol() -> void:
	_alt = 1.70
	for k in 2:
		var a := k * 2.9 + 0.4
		var pe := Vector3(cos(a), 0, sin(a)) * 0.10
		var topo := pe * 1.7 + Vector3(0, 1.66 - 0.36 * k, 0)
		_haste(pe, topo, 0.014, CLARO)
		var e := Vector3(0.25 * k, 0.55, 1.0)
		_corola(topo, e, 17, 0.150, 0.026, 6.0, 0.10, 1.0)
		_corola(topo + e.normalized() * 0.006, e, 15, 0.125, 0.024, 18.0, 0.10, 0.90, 0.2)
		_miolo(topo + e.normalized() * 0.004, e, 0.078, 0.022, Color("3a2412"), 14)
		for i in 6:
			var g := i * 2.4 + a
			var d := Vector3(cos(g), 0, sin(g))
			var p := pe.lerp(topo, 0.25 + i * 0.11)
			_fita([p, p + d * 0.12 + Vector3(0, 0.06, 0), p + d * 0.24 + Vector3(0, 0.02, 0), p + d * 0.32 - Vector3(0, 0.08, 0)], [0.012, 0.075, 0.065, 0.004], Vector3(-d.z, 0, d.x), _cor(VERDE if i % 2 == 0 else CLARO))


func hortensia() -> void:
	_alt = 0.80
	for k in 7:
		var a := k * TAU / 6.0
		var c := Vector3(cos(a) * 0.27, 0.46 + 0.05 * (k % 2), sin(a) * 0.27) if k < 6 else Vector3(0, 0.66, 0)
		_haste(Vector3(c.x * 0.3, 0, c.z * 0.3), c, 0.006)
		for i in 26:
			var y := 1.0 - 1.35 * (i + 0.5) / 26.0
			var r := sqrt(maxf(0.0, 1.0 - y * y))
			var d := Vector3(cos(i * 2.4) * r, y, sin(i * 2.4) * r)
			_florzinha(c + d * 0.118, d, 0.031, 0.84 + 0.16 * (i % 3) / 2.0)
	for i in 26:
		var a := i * 2.4
		var d := Vector3(cos(a), 0, sin(a))
		var p := d * _g.randf_range(0.05, 0.22) + Vector3(0, _g.randf_range(0.10, 0.44), 0)
		_fita([p, p + d * 0.09 + Vector3(0, 0.03, 0), p + d * 0.19 - Vector3(0, 0.01, 0)], [0.012, 0.055, 0.004], Vector3(-d.z, 0, d.x), _cor(VERDE if i % 3 else CLARO))


func rosa() -> void:
	_alt = 0.95
	for k in 7:
		var a := k * 2.4
		var topo := Vector3(cos(a), 0, sin(a)) * (0.08 + 0.035 * k) + Vector3(0, _g.randf_range(0.52, 0.92), 0)
		_haste(Vector3(topo.x * 0.2, 0, topo.z * 0.2), topo, 0.005, Color("4a5a2a"))
		var e := Vector3(cos(a) * 0.5, 1.0, sin(a) * 0.5)
		_taca(topo, e, 5, 0.042, 0.042, 0.029, 1.30, 0.92)
		_taca(topo + Vector3(0, 0.004, 0), e, 4, 0.045, 0.027, 0.024, 1.05, 1.0, 0.6)
		_taca(topo + Vector3(0, 0.006, 0), e, 3, 0.044, 0.014, 0.016, 0.8, 0.80, 1.1)
		for i in 6:
			var g := i * 1.9 + a
			var d := Vector3(cos(g), 0, sin(g))
			var p := Vector3(topo.x * 0.2, 0, topo.z * 0.2).lerp(topo, 0.22 + i * 0.12)
			_fita([p, p + d * 0.05 + Vector3(0, 0.02, 0), p + d * 0.105], [0.004, 0.027, 0.002], Vector3(-d.z, 0, d.x), _cor(Color("3a5a2c") if i % 2 else VERDE))


func capim() -> void:
	_alt = 0.70
	_folhas(26, 0.62, 0.007, Color("6d8a3e"))
	for k in 6:
		var a := k * 2.4
		var topo := Vector3(cos(a), 0, sin(a)) * 0.16 + Vector3(0, _g.randf_range(0.62, 0.78), 0)
		_haste(Vector3.ZERO, topo, 0.0022, Color("b8a060"))
		for i in 6:
			_florzinha(Vector3.ZERO.lerp(topo, 0.72 + i * 0.055), Vector3(cos(i * 2.1), 0.5, sin(i * 2.1)), 0.012, 1.0)
