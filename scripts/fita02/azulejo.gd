class_name Fita02Azulejo
extends RefCounted
## Malhas de azulejo curvo (arco, abóbada, coluna, bacia, canto) com UV em metros: o rejunte acompanha a curva.
## Material: Fita02Azulejo.mat({...}) — parâmetros em shaders/fita02/azulejo.gdshader.

const SH := "res://shaders/fita02/azulejo.gdshader"

var v := PackedVector3Array()
var n := PackedVector3Array()
var u := PackedVector2Array()
var ix := PackedInt32Array()


static func mat(o := {}) -> ShaderMaterial:
	return Fita02Andar.com_shader(SH, o)


## Folha de pontos: ps/ns/us = linhas (arrays) de mesma largura. O lado visível é o da normal.
func folha(ps: Array, ns: Array, us: Array) -> void:
	var w: int = ps[0].size()
	var b := v.size()
	for l in ps.size():
		v.append_array(PackedVector3Array(ps[l]))
		n.append_array(PackedVector3Array(ns[l]))
		u.append_array(PackedVector2Array(us[l]))
	for l in ps.size() - 1:
		for c in w - 1:
			var q := b + l * w + c
			_tri(q, q + 1, q + w + 1)
			_tri(q, q + w + 1, q + w)


func _tri(a: int, b: int, c: int) -> void:
	var g := (v[c] - v[a]).cross(v[b] - v[a])
	if g.length_squared() < 1e-14:
		return
	if g.dot(n[a] + n[b] + n[c]) < 0.0:
		ix.append_array(PackedInt32Array([a, c, b]))
	else:
		ix.append_array(PackedInt32Array([a, b, c]))


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, nm: Vector3, ua: Vector2, ub: Vector2, uc: Vector2, ud: Vector2) -> void:
	folha([[a, b], [d, c]], [[nm, nm], [nm, nm]], [[ua, ub], [ud, uc]])


func leque(centro: Vector3, anel: Array, nm: Vector3, uv: Callable) -> void:
	var b := v.size()
	v.append(centro)
	n.append(nm)
	u.append(uv.call(centro))
	for p: Vector3 in anel:
		v.append(p)
		n.append(nm)
		u.append(uv.call(p))
	for k in anel.size():
		_tri(b, b + 1 + k, b + 1 + (k + 1) % anel.size())


func fecha() -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_TEX_UV] = u
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


# ------------------------------------------------------------------ muro com vãos de verdade
## Ao longo de +X, de y0 a alt, espessura centrada em Z. vaos: [{em, larg, alt, base, forma: "ret"|"arco"|"olho"}]
## (alt = altura total do vão, com o arco; no "olho" só vale larg = diâmetro e base). u0 = posição no mundo do começo.
static func muro(comp: float, alt: float, esp: float, vaos := [], u0 := 0.0, y0 := 0.0, topo := false) -> ArrayMesh:
	var a := Fita02Azulejo.new()
	var xs := [0.0, comp]
	for q: Dictionary in vaos:
		var r := float(q["larg"]) * 0.5
		var e := float(q["em"])
		if str(q.get("forma", "ret")) == "ret":
			xs.append_array([e - r, e + r])
		else:
			var k := clampi(int(r * 9.0) + 8, 10, 26)
			for i in k + 1:
				xs.append(e - r * cos(PI * i / k))
	xs.sort()
	var lim := func(x: float) -> Array:
		for q: Dictionary in vaos:
			var r := float(q["larg"]) * 0.5
			var dx := x - float(q["em"])
			if absf(dx) <= r + 1e-6:
				var base := float(q.get("base", 0.0))
				var arc := sqrt(maxf(0.0, r * r - dx * dx))
				match str(q.get("forma", "ret")):
					"ret":
						return [base, base + float(q["alt"])]
					"arco":
						return [base, base + float(q["alt"]) - r + arc]
					_:
						return [base + r - arc, base + r + arc]
		return []
	for i in xs.size() - 1:
		var x0: float = xs[i]
		var x1: float = xs[i + 1]
		if x1 - x0 < 1e-5:
			continue
		var m0: Array = lim.call(x0 + (x1 - x0) * 0.001)
		var m1: Array = lim.call(x1 - (x1 - x0) * 0.001)
		var meio: Array = lim.call((x0 + x1) * 0.5)
		for s: float in [-1.0, 1.0]:
			var z := s * esp * 0.5
			var nm := Vector3(0, 0, s)
			var f := func(ya0: float, ya1: float, yb0: float, yb1: float) -> void:
				if maxf(yb0 - ya0, yb1 - ya1) < 1e-4:
					return
				a.quad(Vector3(x0, ya0, z), Vector3(x1, ya1, z), Vector3(x1, yb1, z), Vector3(x0, yb0, z), nm,
					Vector2(u0 + x0, ya0), Vector2(u0 + x1, ya1), Vector2(u0 + x1, yb1), Vector2(u0 + x0, yb0))
			if meio.is_empty():
				f.call(y0, y0, alt, alt)
			else:
				f.call(y0, y0, m0[0], m1[0])
				f.call(m0[1], m1[1], alt, alt)
	for q: Dictionary in vaos:
		_miolo(a, q, esp, y0)
	if topo:
		a.quad(Vector3(0, alt, -esp * 0.5), Vector3(comp, alt, -esp * 0.5), Vector3(comp, alt, esp * 0.5), Vector3(0, alt, esp * 0.5), Vector3.UP,
			Vector2(0, 0), Vector2(comp, 0), Vector2(comp, esp), Vector2(0, esp))
	return a.fecha()


## A face de dentro do vão (batente, peitoril e a volta do arco).
static func _miolo(a: Fita02Azulejo, q: Dictionary, esp: float, y0: float) -> void:
	var r := float(q["larg"]) * 0.5
	var e := float(q["em"])
	var base := float(q.get("base", 0.0))
	var forma := str(q.get("forma", "ret"))
	var h := esp * 0.5
	var tira := func(pts: Array, ns: Array) -> void:
		var l := 0.0
		var pa := []
		var pb := []
		var na := []
		var ua := []
		var ub := []
		for i in pts.size():
			if i > 0:
				l += (pts[i] as Vector2).distance_to(pts[i - 1])
			var p: Vector2 = pts[i]
			pa.append(Vector3(p.x, p.y, -h))
			pb.append(Vector3(p.x, p.y, h))
			na.append(Vector3(ns[i].x, ns[i].y, 0))
			ua.append(Vector2(l, -h))
			ub.append(Vector2(l, h))
		a.folha([pa, pb], [na, na], [ua, ub])
	if forma == "olho":
		var ps := []
		var ns := []
		for i in 41:
			var t := TAU * i / 40.0
			ps.append(Vector2(e + r * cos(t), base + r + r * sin(t)))
			ns.append(Vector2(-cos(t), -sin(t)))
		tira.call(ps, ns)
		return
	var topo := base + float(q["alt"])
	var mola := topo - r if forma == "arco" else topo
	tira.call([Vector2(e - r, maxf(base, y0)), Vector2(e - r, mola)], [Vector2.RIGHT, Vector2.RIGHT])
	tira.call([Vector2(e + r, maxf(base, y0)), Vector2(e + r, mola)], [Vector2.LEFT, Vector2.LEFT])
	if base > y0 + 0.001:
		tira.call([Vector2(e - r, base), Vector2(e + r, base)], [Vector2.UP, Vector2.UP])
	if forma == "arco":
		var ps := []
		var ns := []
		for i in 25:
			var t := PI - PI * i / 24.0
			ps.append(Vector2(e + r * cos(t), mola + r * sin(t)))
			ns.append(Vector2(-cos(t), -sin(t)))
		tira.call(ps, ns)
	else:
		tira.call([Vector2(e - r, topo), Vector2(e + r, topo)], [Vector2.DOWN, Vector2.DOWN])


# ------------------------------------------------------------------ coluna
## Origem no pé. boca = quanto ela abre em trombeta no alto; pe = o mesmo embaixo.
static func coluna(r: float, alt: float, boca := 0.35, pe := 0.10, lados := 28, peca := 0.10) -> ArrayMesh:
	var perfil := []          # [raio, y, nr, ny]
	for i in 7:
		var t := PI * 0.5 * i / 6.0
		perfil.append([r + pe - pe * sin(t), pe - pe * cos(t), sin(t), cos(t)])
	for i in 11:
		var t := PI * 0.5 * i / 10.0
		perfil.append([r + boca - boca * cos(t), alt - boca + boca * sin(t), cos(t), -sin(t)])
	return _torno(perfil, lados, maxf(1.0, roundf(TAU * r / peca)) * peca)


static func _torno(perfil: Array, lados: int, volta: float) -> ArrayMesh:
	var a := Fita02Azulejo.new()
	var ps := []
	var ns := []
	var us := []
	var l := 0.0
	for i in perfil.size():
		var q: Array = perfil[i]
		if i > 0:
			l += Vector2(q[0] - perfil[i - 1][0], q[1] - perfil[i - 1][1]).length()
		var lp := []
		var ln := []
		var lu := []
		for k in lados + 1:
			var t := TAU * k / lados
			lp.append(Vector3(cos(t) * q[0], q[1], sin(t) * q[0]))
			ln.append(Vector3(cos(t) * q[2], q[3], sin(t) * q[2]).normalized())
			lu.append(Vector2(volta * k / lados, l))
		ps.append(lp)
		ns.append(ln)
		us.append(lu)
	a.folha(ps, ns, us)
	return a.fecha()


# ------------------------------------------------------------------ abóbadas
## Abóbada de aresta sobre um vão quadrado de meio-lado a. y = 0 na mola, flecha no centro. olho = raio do furo no meio,
## poco = altura do canudo acima dele.
static func aresta(a: float, flecha: float, olho := 0.0, poco := 0.4, nq := 5, nt := 9) -> ArrayMesh:
	var m := Fita02Azulejo.new()
	var arco := [0.0]                                             # comprimento ao longo da elipse, por z/a
	const T := 64
	for i in T:
		var z0 := float(i) / T
		var z1 := float(i + 1) / T
		arco.append(float(arco[-1]) + Vector2(a * (z1 - z0), flecha * (sqrt(1.0 - z1 * z1) - sqrt(1.0 - z0 * z0))).length())
	var comp := func(z: float) -> float:
		var q := clampf(absf(z) / a, 0.0, 1.0) * T
		var i := mini(int(q), T - 1)
		return signf(z) * lerpf(arco[i], arco[i + 1], q - i)
	for k in 4:
		var b := Basis(Vector3.UP, PI * 0.5 * k)
		var ps := []
		var ns := []
		var us := []
		for i in nq + 1:
			var s := float(i) / nq
			var lp := []
			var ln := []
			var lu := []
			for j in range(-nt, nt + 1):
				var t := float(j) / nt
				var ini := Vector2(cos(t * PI * 0.25), sin(t * PI * 0.25)) * olho
				var fim := Vector2(a, a * sin(t * PI * 0.5))
				var p := ini.lerp(fim, s)
				var h := sqrt(maxf(0.0, 1.0 - (p.y / a) * (p.y / a)))
				lp.append(b * Vector3(p.x, flecha * h, p.y))
				ln.append(b * Vector3(0, -maxf(h, 0.02) / flecha, -p.y / (a * a)).normalized())
				lu.append(Vector2(p.x, comp.call(p.y)))
			ps.append(lp)
			ns.append(ln)
			us.append(lu)
		m.folha(ps, ns, us)
		if olho > 0.0:
			var pa := []
			var pb := []
			var na := []
			var ua := []
			var ub := []
			for j in range(-nt, nt + 1):
				var t := float(j) / nt * PI * 0.25
				var d := Vector3(cos(t), 0, sin(t))
				var z := sin(t) * olho
				var h := flecha * sqrt(1.0 - (z / a) * (z / a))
				pa.append(b * (d * olho + Vector3(0, h, 0)))
				pb.append(b * (d * olho + Vector3(0, flecha + poco, 0)))
				na.append(b * -d)
				ua.append(Vector2((t + PI * 0.5 * k) * olho, h))
				ub.append(Vector2((t + PI * 0.5 * k) * olho, flecha + poco))
			m.folha([pa, pb], [na, na], [ua, ub])
	return m.fecha()


## Abóbada de berço ao longo de +X: largura em Z centrada, y = 0 na mola. tampas = fecha as duas pontas (tímpano).
static func berco(larg: float, comp: float, flecha: float, seg := 22, tampas := false) -> ArrayMesh:
	var m := Fita02Azulejo.new()
	var a := larg * 0.5
	var ps := [[], []]
	var ns := []
	var us := [[], []]
	var l := 0.0
	for i in seg + 1:
		var t := PI * i / seg
		var p := Vector2(-a * cos(t), flecha * sin(t))
		if i > 0:
			var q := Vector2(-a * cos(PI * (i - 1) / seg), flecha * sin(PI * (i - 1) / seg))
			l += p.distance_to(q)
		ps[0].append(Vector3(0, p.y, p.x))
		ps[1].append(Vector3(comp, p.y, p.x))
		ns.append(Vector3(0, -p.y / (flecha * flecha), -p.x / (a * a)).normalized())
		us[0].append(Vector2(0, l))
		us[1].append(Vector2(comp, l))
	m.folha(ps, [ns, ns], us)
	if tampas:
		for q: Array in [[0.0, Vector3.RIGHT], [comp, Vector3.LEFT]]:
			for i in seg:
				var p0: Vector3 = ps[0][i]
				var p1: Vector3 = ps[0][i + 1]
				m.quad(Vector3(q[0], 0, p0.z), Vector3(q[0], 0, p1.z), Vector3(q[0], p1.y, p1.z), Vector3(q[0], p0.y, p0.z), q[1],
					Vector2(p0.z, 0), Vector2(p1.z, 0), Vector2(p1.z, p1.y), Vector2(p0.z, p0.y))
	return m.fecha()


## Forro plano lx × lz (centro na origem, visto de baixo) com um furo redondo e o canudo dele para cima.
static func forro_olho(lx: float, lz: float, r: float, poco := 0.5, em := Vector2.ZERO, seg := 44) -> ArrayMesh:
	var m := Fita02Azulejo.new()
	var ang := []
	for i in seg:
		ang.append(TAU * i / seg)
	for c: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]:
		ang.append(fposmod((Vector2(c.x * lx * 0.5, c.y * lz * 0.5) - em).angle(), TAU))
	ang.sort()
	ang.append(float(ang[0]) + TAU)
	var dentro := []
	var fora := []
	var no := []
	var nd := []
	var ud := []
	var uf := []
	var ua := []
	var ub := []
	var alto := []
	for t: float in ang:
		var d := Vector2(cos(t), sin(t))
		var kx := ((lx * 0.5 * signf(d.x)) - em.x) / d.x if absf(d.x) > 1e-6 else INF
		var kz := ((lz * 0.5 * signf(d.y)) - em.y) / d.y if absf(d.y) > 1e-6 else INF
		var pf := em + d * minf(kx, kz)
		var pd := em + d * r
		dentro.append(Vector3(pd.x, 0, pd.y))
		fora.append(Vector3(pf.x, 0, pf.y))
		alto.append(Vector3(pd.x, poco, pd.y))
		no.append(Vector3.DOWN)
		nd.append(Vector3(-d.x, 0, -d.y))
		ud.append(pd)
		uf.append(pf)
		ua.append(Vector2(t * r, 0))
		ub.append(Vector2(t * r, poco))
	m.folha([dentro, fora], [no, no], [ud, uf])
	m.folha([dentro, alto], [nd, nd], [ua, ub])
	return m.fecha()


## Canto côncavo entre parede (z = 0, sala em +Z) e forro (y = 0, sala embaixo), ao longo de +X.
static func canto(comp: float, r: float, seg := 6) -> ArrayMesh:
	var m := Fita02Azulejo.new()
	var ps := [[], []]
	var ns := []
	var us := [[], []]
	for i in seg + 1:
		var t := PI * 0.5 * i / seg
		var y := -r + r * sin(t)
		var z := r - r * cos(t)
		ps[0].append(Vector3(0, y, z))
		ps[1].append(Vector3(comp, y, z))
		ns.append(Vector3(0, -sin(t), cos(t)))
		us[0].append(Vector2(0, r * t))
		us[1].append(Vector2(comp, r * t))
	m.folha(ps, [ns, ns], us)
	return m.fecha()


# ------------------------------------------------------------------ piscina
static func _volta(mx: float, mz: float, rc: float, nc: int) -> Array:
	var out := []            # [ponto, normal para dentro, canto vivo]
	for c in 4:
		var s := [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)][c] as Vector2
		var o := Vector2(s.x * (mx - rc), s.y * (mz - rc))
		for i in nc + 1:
			var t := PI * 0.5 * (c + float(i) / nc)
			var d := Vector2(cos(t), sin(t))
			out.append([o + d * rc, -d, Vector2(s.x * mx, s.y * mz)])
	out.append(out[0])
	return out


## Bacia lx × lz centrada na origem, boca em y = 0, fundo em -fundo, cantos e pé arredondados. uv0 = origem no mundo (x, z).
static func bacia(lx: float, lz: float, fundo: float, rc := 0.9, rp := 0.35, uv0 := Vector2.ZERO, nc := 7) -> ArrayMesh:
	var m := Fita02Azulejo.new()
	rp = minf(rp, fundo * 0.9)
	var perfil := [[0.0, 0.0, 0.0], [0.0, -(fundo - rp), 0.0]]
	for i in range(1, 6):
		var t := PI * 0.5 * i / 5.0
		perfil.append([rp * (1.0 - cos(t)), -(fundo - rp) - rp * sin(t), t])
	var ps := []
	var ns := []
	var us := []
	var l := 0.0
	for j in perfil.size():
		var q: Array = perfil[j]
		if j > 0:
			l += Vector2(q[0] - perfil[j - 1][0], q[1] - perfil[j - 1][1]).length()
		var volta := _volta(lx * 0.5 - q[0], lz * 0.5 - q[0], maxf(rc - q[0], 0.02), nc)
		var base := _volta(lx * 0.5, lz * 0.5, rc, nc)
		var lp := []
		var ln := []
		var lu := []
		var w := 0.0
		for i in volta.size():
			if i > 0:
				w += (base[i][0] as Vector2).distance_to(base[i - 1][0])
			var p: Vector2 = volta[i][0]
			var d: Vector2 = volta[i][1]
			lp.append(Vector3(p.x, q[1], p.y))
			ln.append(Vector3(d.x * cos(q[2]), sin(q[2]), d.y * cos(q[2])).normalized())
			lu.append(Vector2(w, -l))
		ps.append(lp)
		ns.append(ln)
		us.append(lu)
	m.folha(ps, ns, us)
	var anel: Array = ps[-1].slice(0, ps[-1].size() - 1)
	m.leque(Vector3(0, -fundo, 0), anel, Vector3.UP, func(p: Vector3) -> Vector2: return Vector2(p.x, p.z) + uv0)
	return m.fecha()


## A beira da bacia: de um retângulo de quina viva (encosta no piso) até a volta redonda, com o lábio arredondado.
static func beira(lx: float, lz: float, rc := 0.9, larg := 0.45, alt := 0.06, uv0 := Vector2.ZERO, nc := 7) -> ArrayMesh:
	var m := Fita02Azulejo.new()
	var volta := _volta(lx * 0.5, lz * 0.5, rc, nc)
	var dentro := []
	var fora := []
	for c in 4:
		var arco := volta.slice(c * (nc + 1), (c + 1) * (nc + 1))
		var canto_ := (arco[0][2] as Vector2)
		canto_ += Vector2(signf(canto_.x), signf(canto_.y)) * larg
		dentro.append(arco[0])
		fora.append((arco[0][0] as Vector2) - (arco[0][1] as Vector2) * larg)
		for q: Array in arco:
			dentro.append(q)
			fora.append(canto_)
		dentro.append(arco[-1])
		fora.append((arco[-1][0] as Vector2) - (arco[-1][1] as Vector2) * larg)
	dentro.append(dentro[0])
	fora.append(fora[0])
	const B := 0.045
	var ps := []
	var ns := []
	var us := []
	for q: Array in [[0.0, -0.01, -0.9, 0.4], [0.004, alt - 0.012, -0.7, 0.7], [0.03, alt, 0.0, 1.0], [1.0, alt, 0.0, 1.0]]:
		var lp := []
		var ln := []
		var lu := []
		for i in dentro.size():
			var d: Vector2 = dentro[i][1]
			var p: Vector2 = (fora[i] as Vector2).lerp((dentro[i][0] as Vector2) - d * B, q[0])
			lp.append(Vector3(p.x, q[1], p.y))
			ln.append(Vector3(d.x * q[2], q[3], d.y * q[2]).normalized())
			lu.append(p + uv0)
		ps.append(lp)
		ns.append(ln)
		us.append(lu)
	m.folha(ps, ns, us)
	ps = []
	ns = []
	us = []
	for k in 6:                                                    # lábio: um quarto de volta para dentro da água
		var t := PI * 0.5 * k / 5.0
		var lp := []
		var ln := []
		var lu := []
		var w := 0.0
		for i in dentro.size():
			if i > 0:
				w += (dentro[i][0] as Vector2).distance_to(dentro[i - 1][0])
			var d: Vector2 = dentro[i][1]
			var p: Vector2 = (dentro[i][0] as Vector2) - d * B + d * (B + 0.012) * sin(t)
			lp.append(Vector3(p.x, alt - (alt + 0.02) * (1.0 - cos(t)), p.y))
			ln.append(Vector3(d.x * sin(t), cos(t), d.y * sin(t)).normalized())
			lu.append(Vector2(w, 0.07 * t))
		ps.append(lp)
		ns.append(ln)
		us.append(lu)
	m.folha(ps, ns, us)
	return m.fecha()


## Divisória em pé (frente em X, espessura em Z) com o canto de cima da frente arredondado.
static func divisoria(prof: float, alt: float, esp: float, r := 0.55) -> ArrayMesh:
	var m := Fita02Azulejo.new()
	var c := [Vector2(0, 0), Vector2(0, alt)]
	for i in 9:
		var t := PI * 0.5 - PI * 0.5 * i / 8.0
		c.append(Vector2(prof - r + r * cos(t), alt - r + r * sin(t)))
	c.append(Vector2(prof, 0))
	for s: float in [-1.0, 1.0]:
		var anel := []
		for p: Vector2 in c:
			anel.append(Vector3(p.x, p.y, s * esp * 0.5))
		m.leque(Vector3(prof * 0.5, alt * 0.4, s * esp * 0.5), anel, Vector3(0, 0, s), func(p: Vector3) -> Vector2: return Vector2(p.x, p.y))
	var pa := []
	var pb := []
	var ns := []
	var ua := []
	var ub := []
	var l := 0.0
	for i in range(1, c.size()):
		if i > 1:
			l += (c[i] as Vector2).distance_to(c[i - 1])
		var d := Vector2(0, 1)
		if i == c.size() - 1:
			d = Vector2(1, 0)
		elif i > 1:
			d = ((c[i] as Vector2) - Vector2(prof - r, alt - r)).normalized()
		pa.append(Vector3(c[i].x, c[i].y, -esp * 0.5))
		pb.append(Vector3(c[i].x, c[i].y, esp * 0.5))
		ns.append(Vector3(d.x, d.y, 0))
		ua.append(Vector2(l, 0))
		ub.append(Vector2(l, esp))
	m.folha([pa, pb], [ns, ns], [ua, ub])
	return m.fecha()


## Capa em meia-cana para o alto de um muro solto (ao longo de +X, centro em Z, y = 0 no alto do muro).
static func capa(comp: float, r: float, seg := 8) -> ArrayMesh:
	var m := Fita02Azulejo.new()
	var ps := [[], []]
	var ns := []
	var us := [[], []]
	for i in seg + 1:
		var t := PI * i / seg
		ps[0].append(Vector3(0, r * sin(t), -r * cos(t)))
		ps[1].append(Vector3(comp, r * sin(t), -r * cos(t)))
		ns.append(Vector3(0, sin(t), -cos(t)))
		us[0].append(Vector2(0, r * t))
		us[1].append(Vector2(comp, r * t))
	m.folha(ps, [ns, ns], us)
	return m.fecha()


## Nervura de abóbada de berço: arco grosso (e) e largo (w, ao longo de +X) que sai para dentro da abóbada larg x flecha.
static func nervura(larg: float, flecha: float, e: float, w: float, seg := 22) -> ArrayMesh:
	var m := Fita02Azulejo.new()
	var a := larg * 0.5
	var b := a - e
	var g := flecha - e
	var ps := [[], []]
	var ns := []
	var us := [[], []]
	var l := 0.0
	var de := []
	for i in seg + 1:
		var t := PI * i / seg
		var p := Vector2(-b * cos(t), g * sin(t))
		if i > 0:
			l += p.distance_to(de[-1])
		de.append(p)
		ps[0].append(Vector3(0, p.y, p.x))
		ps[1].append(Vector3(w, p.y, p.x))
		ns.append(Vector3(0, -p.y / (g * g), -p.x / (b * b)).normalized())
		us[0].append(Vector2(0, l))
		us[1].append(Vector2(w, l))
	m.folha(ps, [ns, ns], us)
	for q: Array in [[0.0, Vector3.LEFT], [w, Vector3.RIGHT]]:
		var fora := []
		var dentro := []
		var nm := []
		var uf := []
		var ud := []
		for i in seg + 1:
			var t := PI * i / seg
			fora.append(Vector3(q[0], flecha * sin(t), -a * cos(t)))
			dentro.append(Vector3(q[0], de[i].y, de[i].x))
			nm.append(q[1])
			uf.append(Vector2(us[0][i].y, 0))
			ud.append(Vector2(us[0][i].y, e))
		m.folha([fora, dentro], [nm, nm], [uf, ud])
	return m.fecha()


## Poço redondo visto de dentro (centro na origem, y de 0 a alt). portas: [[ângulo, meia largura em metros, altura]].
static func tambor(r: float, alt: float, portas := [], seg := 72) -> ArrayMesh:
	var m := Fita02Azulejo.new()
	for k in seg:
		var t0 := TAU * k / seg
		var t1 := TAU * (k + 1) / seg
		var y0 := 0.0
		for q: Array in portas:
			if absf(wrapf((t0 + t1) * 0.5 - float(q[0]), -PI, PI)) * r < float(q[1]):
				y0 = q[2]
		var d0 := Vector3(cos(t0), 0, sin(t0))
		var d1 := Vector3(cos(t1), 0, sin(t1))
		m.folha([[d0 * r + Vector3(0, y0, 0), d1 * r + Vector3(0, y0, 0)], [d0 * r + Vector3(0, alt, 0), d1 * r + Vector3(0, alt, 0)]],
			[[-d0, -d1], [-d0, -d1]], [[Vector2(t0 * r, y0), Vector2(t1 * r, y0)], [Vector2(t0 * r, alt), Vector2(t1 * r, alt)]])
	return m.fecha()
