extends Node
## Tudo que foi posto num andar está mesmo apoiado? Acha objeto enterrado no chão e objeto flutuando, medindo pela malha
## que se vê (não pela colisão). Precisa de janela: sem placa de vídeo os MultiMesh não devolvem as posições.
##   bash g.sh 580 --resolution 640x360 scenes/fita02.tscn -- --assento [--andares=a,b] [--tudo]
## Sai uma linha por suspeito: ENTERRADO (o chão corta o objeto) ou FLUTUA (há um vão embaixo e nada encosta nele).
## --coluna=x:y:z,x:y:z  lista o que existe embaixo (e até 30 cm acima) de cada ponto. --escondidos conta também o que está invisível agora.
## --lado=x:y:z,x:y:z    a que distância está a superfície mais próxima, nas oito direções, para cima e para baixo.

const CEL := 2.0
var main: Node
var args: Dictionary
var _grade := {}                        # célula -> índices em _pecas
var _pecas: Array = []                  # [caixa no mundo, malha triangulada, inversa, transformação, nome do modelo]
var _tri := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()


func _malha(m: Mesh) -> TriangleMesh:
	if not _tri.has(m):
		_tri[m] = m.generate_triangle_mesh()
	return _tri[m]


func _guarda(m: Mesh, t: Transform3D, nome: String) -> void:
	if m == null or absf(t.basis.determinant()) < 1e-9:
		return
	var cx: AABB = t * m.get_aabb()
	var i := _pecas.size()
	_pecas.append([cx, m, t.affine_inverse(), t, nome])
	for x in range(floori(cx.position.x / CEL), floori(cx.end.x / CEL) + 1):
		for z in range(floori(cx.position.z / CEL), floori(cx.end.z / CEL) + 1):
			var k := Vector2i(x, z)
			if not _grade.has(k):
				_grade[k] = PackedInt32Array()
			_grade[k].append(i)


func _junta(andar: Node3D) -> void:
	_grade.clear()
	_pecas.clear()
	for v: VisualInstance3D in andar.find_children("*", "GeometryInstance3D", true, false):
		if (not v.is_visible_in_tree() and not args.has("escondidos")) or not (v.layers & (1 | Fita02Andar.CAMADA_SO_OLHO)):
			continue
		var nome := str(v.get_meta("modelo")[0]) if v.has_meta("modelo") else ""
		if v is MeshInstance3D:
			_guarda(v.mesh, v.global_transform, nome)
		elif v is MultiMeshInstance3D and v.multimesh != null:
			var mm: MultiMesh = v.multimesh
			if mm.instance_count > 6000:
				continue                             # capim, folhas, estrelas
			for i in mm.instance_count:
				_guarda(mm.mesh, v.global_transform * mm.get_instance_transform(i), nome)


## A superfície mais alta debaixo de p, de p.y para baixo até fundo. INF negativo = nada.
func _sob(p: Vector3, fundo: float, nome: String, cx: AABB) -> float:
	var melhor := -INF
	for i: int in _grade.get(Vector2i(floori(p.x / CEL), floori(p.z / CEL)), PackedInt32Array()):
		var q: Array = _pecas[i]
		var c: AABB = q[0]
		if p.x < c.position.x or p.x > c.end.x or p.z < c.position.z or p.z > c.end.z or c.position.y > p.y or c.end.y < fundo or c.end.y <= melhor:
			continue
		if q[4] == nome and nome != "" and cx.grow(0.02).has_point(c.get_center()):
			continue                                 # é ele mesmo
		var a: Vector3 = q[2] * p
		var b: Vector3 = q[2] * Vector3(p.x, fundo, p.z)
		var r := _malha(q[1]).intersect_segment(a, b)
		if not r.is_empty():
			melhor = maxf(melhor, ((q[3] as Transform3D) * (r["position"] as Vector3)).y)
	return melhor


func _perto(p: Vector3, d: Vector3, ate: float) -> Array:
	var melhor := ate
	var quem := ""
	var linha := AABB(p, Vector3.ZERO).expand(p + d * ate).grow(0.01)
	var ele := {}                                    # o próprio objeto não conta
	for q: Array in _pecas:
		if q[4] != "" and (q[0] as AABB).grow(0.02).has_point(p):
			ele[q[4]] = true
	for q: Array in _pecas:
		if ele.has(q[4]) or not (q[0] as AABB).intersects(linha):
			continue
		var r := _malha(q[1]).intersect_segment((q[2] as Transform3D) * p, (q[2] as Transform3D) * (p + d * ate))
		if r.is_empty():
			continue
		var k: float = ((q[3] as Transform3D) * (r["position"] as Vector3)).distance_to(p)
		if k < melhor:
			melhor = k
			quem = q[4] if q[4] != "" else "(peça)"
	return [] if quem == "" else [melhor, quem]


func _raio(p: Vector3, d: Vector3, ate: float) -> float:
	var melhor := INF
	for i: int in _grade.get(Vector2i(floori(p.x / CEL), floori(p.z / CEL)), PackedInt32Array()):
		var q: Array = _pecas[i]
		if not (q[0] as AABB).grow(0.01).intersects_segment(p, p + d * ate):
			continue
		var r := _malha(q[1]).intersect_segment((q[2] as Transform3D) * p, (q[2] as Transform3D) * (p + d * ate))
		if not r.is_empty():
			melhor = minf(melhor, ((q[3] as Transform3D) * (r["position"] as Vector3)).distance_to(p))
	return melhor


## Papel, cartaz e letreiro: tem parede logo atrás? Tem alguma coisa tapando?
func _papeis(b: String) -> int:
	var n := 0
	for p: Array in Fita02Andar.planos:
		var t: Transform3D = p[1]
		var z := t.basis.z.normalized()
		var sz: Vector2 = p[2]
		var atras := []
		var tapa := 0
		for c: Vector2 in [Vector2.ZERO, Vector2(0.4, 0.4), Vector2(-0.4, 0.4), Vector2(0.4, -0.4), Vector2(-0.4, -0.4)]:
			var o := t.origin + t.basis.x.normalized() * c.x * sz.x + t.basis.y.normalized() * c.y * sz.y
			atras.append(_raio(o - z * 0.003, -z, 0.6))
			if _raio(o + z * 0.06, -z, 0.054) < 1.0:
				tapa += 1
		atras.sort()
		var o := ""
		if tapa >= 3:
			o = "TAPADO"
		elif atras[2] == INF:
			o = "SOLTO"
		elif atras[2] > 0.045:
			o = "LONGE %.0f cm" % (atras[2] * 100.0)
		if o != "":
			n += 1
			print("[PAPEL] %s %-34s %-12s em (%.2f, %.2f, %.2f) olha (%.1f, %.1f, %.1f) tam (%.2f, %.2f)" % [b, p[0], o, t.origin.x, t.origin.y, t.origin.z, z.x, z.y, z.z, sz.x, sz.y])
	return n


## Encosta em alguma coisa pelos lados ou por cima (parede, teto, prateleira)?
func _preso(cx: AABB, nome: String) -> bool:
	var g := cx.grow(0.05)
	var ce := cx.get_center()
	for x in range(floori(g.position.x / CEL), floori(g.end.x / CEL) + 1):
		for z in range(floori(g.position.z / CEL), floori(g.end.z / CEL) + 1):
			for i: int in _grade.get(Vector2i(x, z), PackedInt32Array()):
				var q: Array = _pecas[i]
				if not (q[0] as AABB).intersects(g) or (q[4] == nome and nome != "" and g.has_point((q[0] as AABB).get_center())):
					continue
				var tm := _malha(q[1])
				for alvo: Vector3 in [Vector3(g.position.x, ce.y, ce.z), Vector3(g.end.x, ce.y, ce.z), Vector3(ce.x, ce.y, g.position.z), Vector3(ce.x, ce.y, g.end.z), Vector3(ce.x, g.end.y, ce.z),
						Vector3(g.position.x, g.position.y + 0.1, ce.z), Vector3(g.end.x, g.position.y + 0.1, ce.z), Vector3(ce.x, g.position.y + 0.1, g.position.z), Vector3(ce.x, g.position.y + 0.1, g.end.z)]:
					if not tm.intersect_segment((q[2] as Transform3D) * ce, (q[2] as Transform3D) * alvo).is_empty():
						return true
	return false


func _rodar() -> void:
	Fita02Andar.registra = true
	main.sem_ameacas = true
	var total := 0
	for b: String in str(args.get("andares", "a,b,c,d,e,f,g,h,i,j,k,l")).split(","):
		main.save.d = Fita02Save.novo()
		main.save.d["aviso"] = true
		main.save.d["abertura"] = true
		main.dar_tudo_antes_de(b)
		Fita02Andar.postos.clear()
		Fita02Andar.planos.clear()
		await main.trocar_andar(b, "")
		for i in 6:
			await get_tree().process_frame
		_junta(main.andar)
		if args.has("coluna"):
			for s: String in str(args["coluna"]).split(","):
				var c := s.split(":")
				var p := Vector3(float(c[0]), float(c[1]), float(c[2]))
				print("[COLUNA] %s %s" % [b, s])
				for i: int in _grade.get(Vector2i(floori(p.x / CEL), floori(p.z / CEL)), PackedInt32Array()):
					var q: Array = _pecas[i]
					var cx: AABB = q[0]
					if p.x < cx.position.x or p.x > cx.end.x or p.z < cx.position.z or p.z > cx.end.z or cx.position.y > p.y + 0.3 or cx.end.y < p.y - 1.8:
						continue
					var r := _malha(q[1]).intersect_segment((q[2] as Transform3D) * (p + Vector3(0, 0.3, 0)), (q[2] as Transform3D) * (p - Vector3(0, 1.8, 0)))
					print("[COLUNA]    y %.3f a %.3f  corte em %s  %s tam (%.2f, %.2f, %.2f)" % [cx.position.y, cx.end.y, "%.3f" % ((q[3] as Transform3D) * (r["position"] as Vector3)).y if not r.is_empty() else "não corta", q[4] if q[4] != "" else "(peça)", cx.size.x, cx.size.y, cx.size.z])
			if not args.has("lado"):
				continue
		if args.has("lado"):
			for s: String in str(args["lado"]).split(","):
				var c := s.split(":")
				var p := Vector3(float(c[0]), float(c[1]), float(c[2]))
				var o := ""
				for d: Array in [["+x", Vector3.RIGHT], ["-x", Vector3.LEFT], ["+z", Vector3.BACK], ["-z", Vector3.FORWARD], ["cima", Vector3.UP], ["baixo", Vector3.DOWN]]:
					var q: Array = _perto(p, d[1], 6.0)
					o += "  %s %s" % [d[0], "nada" if q.is_empty() else "%.3f %s" % [q[0], q[1]]]
				print("[LADO] %s %s %s" % [b, s, o])
			continue
		var n := 0
		for p: Array in Fita02Andar.postos:
			var nome: String = p[0]
			var cx: AABB
			if p[1] is Node3D:
				if not is_instance_valid(p[1]) or not (p[1] as Node3D).is_visible_in_tree():
					continue
				var no := p[1] as Node3D
				cx = no.global_transform * (no.transform.affine_inverse() * Fita02Andar.caixa_de(no)) if no.get_child_count() > 0 else AABB()
			else:
				cx = p[1]
			if cx.size.length() < 0.05:
				continue
			var alto := cx.position.y + minf(cx.size.y * 0.45, 0.6)
			var ys := []
			for d: Vector2 in [Vector2.ZERO, Vector2(0.3, 0.3), Vector2(-0.3, 0.3), Vector2(0.3, -0.3), Vector2(-0.3, -0.3)]:
				ys.append(_sob(Vector3(cx.get_center().x + d.x * cx.size.x, alto, cx.get_center().z + d.y * cx.size.z), cx.position.y - 1.6, nome, cx))
			ys.sort()
			var base := cx.position.y
			var meio: float = ys[2]
			var topo: float = ys[4]
			var o := ""
			if meio > base + maxf(0.035, cx.size.y * 0.04):
				o = "ENTERRADO %.0f cm" % ((meio - base) * 100.0)
			elif topo < base - 0.035 and not _preso(cx, nome):
				o = "FLUTUA %s" % ("%.0f cm" % ((base - topo) * 100.0) if topo > -INF else "sem nada embaixo")
			if o != "":
				n += 1
				print("[ASSENTO] %s %-34s %-24s em (%.2f, %.2f, %.2f) tam (%.2f, %.2f, %.2f)" % [b, nome, o, cx.get_center().x, base, cx.get_center().z, cx.size.x, cx.size.y, cx.size.z])
		total += n
		print("[PAPEL] %s FIM %d suspeitos de %d" % [b, _papeis(b), Fita02Andar.planos.size()])
		print("[ASSENTO] %s FIM %d suspeitos de %d objetos" % [b, n, Fita02Andar.postos.size()])
	print("[ASSENTO] FIM total=%d" % total)
	get_tree().quit()
