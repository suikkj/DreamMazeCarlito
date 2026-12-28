"""cri2_comum.py — ferramentas compartilhadas dos geradores cri2_* (Fita 02: Mascote, Rasurado, Bailarina, Faroleiro,
os quatro da expedição e manequins). Roda dentro do Blender 5.0 (numpy e openvdb já vêm nele).

Partes: campo de distância (modelagem orgânica) · malha · corpo humano CC0 · pano (simulação) · materiais de nó ·
assar texturas · osso e peso · animação · exportar."""
import bpy, bmesh, math, os, sys, time
import numpy as np
import openvdb as vdb
from mathutils import Vector, Matrix, Quaternion, Euler
from mathutils.bvhtree import BVHTree

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, "..", "..", ".."))
MOD = os.path.join(RAIZ, "assets", "fita02", "mod").replace("\\", "/")
TEX = os.path.join(RAIZ, "assets", "fita02", "ph", "tex").replace("\\", "/")
RASC = os.environ.get("CRI2_RASC", "C:/dm-work/f02/ajud/cri2")
HBM = "C:/dm-work/f02/baixar/hbm/human-base-meshes-bundle-v1.4.1/human_base_meshes_bundle.blend"
T0 = time.time()


def diz(*a):
    print("[cri2 %5.1fs]" % (time.time() - T0), *a, flush=True)


def limpar(fps=30):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.fps = fps
    s.unit_settings.system = "METRIC"
    return s


def rad(g):
    return math.radians(g)


# ───────────────────────────── campo de distância ─────────────────────────────
def smin(a, b, k):
    if k <= 0:
        return np.minimum(a, b)
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * 0.25


def smax(a, b, k):
    return -smin(-a, -b, k)


def elip(c, r, rot=None):
    c = np.array(c, np.float32); r = np.array(r, np.float32)
    R = None if rot is None else np.array(rot, np.float32).T
    def f(X, Y, Z):
        x, y, z = X - c[0], Y - c[1], Z - c[2]
        if R is not None:
            x, y, z = (R[0, 0] * x + R[0, 1] * y + R[0, 2] * z, R[1, 0] * x + R[1, 1] * y + R[1, 2] * z, R[2, 0] * x + R[2, 1] * y + R[2, 2] * z)
        k0 = np.sqrt((x / r[0]) ** 2 + (y / r[1]) ** 2 + (z / r[2]) ** 2)
        k1 = np.sqrt((x / r[0] ** 2) ** 2 + (y / r[1] ** 2) ** 2 + (z / r[2] ** 2) ** 2)
        return np.where(k0 < 1e-4, -r.min(), k0 * (k0 - 1.0) / np.maximum(k1, 1e-6)).astype(np.float32)
    m = float(r.max())
    f.a, f.b = c - m, c + m
    return f


def cone_r(a, b, ra, rb):
    """cápsula com raio diferente em cada ponta"""
    a = np.array(a, np.float32); b = np.array(b, np.float32)
    ba = b - a; l2 = float(ba @ ba); rr = ra - rb; a2 = l2 - rr * rr; il2 = 1.0 / max(l2, 1e-9)
    def f(X, Y, Z):
        px, py, pz = X - a[0], Y - a[1], Z - a[2]
        y = px * ba[0] + py * ba[1] + pz * ba[2]
        z = y - l2
        qx, qy, qz = px * l2 - ba[0] * y, py * l2 - ba[1] * y, pz * l2 - ba[2] * y
        x2 = qx * qx + qy * qy + qz * qz
        y2 = y * y * l2; z2 = z * z * l2
        k = np.sign(rr) * rr * rr * x2
        d = (np.sqrt(np.maximum(x2 * a2 * il2, 0)) + y * rr) * il2 - ra
        d = np.where(np.sign(z) * a2 * z2 > k, np.sqrt(x2 + z2) * il2 - rb, d)
        d = np.where(np.sign(y) * a2 * y2 < k, np.sqrt(x2 + y2) * il2 - ra, d)
        return d.astype(np.float32)
    m = max(ra, rb)
    f.a, f.b = np.minimum(a, b) - m, np.maximum(a, b) + m
    return f


def tubo(pts, raios, k=0.0):
    fs = [cone_r(pts[i], pts[i + 1], raios[i], raios[i + 1]) for i in range(len(pts) - 1)]
    def f(X, Y, Z):
        d = fs[0](X, Y, Z)
        for g in fs[1:]:
            d = smin(d, g(X, Y, Z), k)
        return d
    f.a = np.min([g.a for g in fs], 0); f.b = np.max([g.b for g in fs], 0)
    return f


def caixa(c, m, rot=None, r=0.0):
    c = np.array(c, np.float32); m = np.array(m, np.float32) - r
    R = None if rot is None else np.array(rot, np.float32).T
    def f(X, Y, Z):
        x, y, z = X - c[0], Y - c[1], Z - c[2]
        if R is not None:
            x, y, z = (R[0, 0] * x + R[0, 1] * y + R[0, 2] * z, R[1, 0] * x + R[1, 1] * y + R[1, 2] * z, R[2, 0] * x + R[2, 1] * y + R[2, 2] * z)
        qx, qy, qz = np.abs(x) - m[0], np.abs(y) - m[1], np.abs(z) - m[2]
        return (np.sqrt(np.maximum(qx, 0) ** 2 + np.maximum(qy, 0) ** 2 + np.maximum(qz, 0) ** 2) + np.minimum(np.maximum(qx, np.maximum(qy, qz)), 0) - r).astype(np.float32)
    g = float(np.linalg.norm(m)) + r
    f.a, f.b = c - g, c + g
    return f


def toro(c, R_, r, eixo=(0, 0, 1)):
    c = np.array(c, np.float32); n = np.array(eixo, np.float32); n /= np.linalg.norm(n)
    def f(X, Y, Z):
        x, y, z = X - c[0], Y - c[1], Z - c[2]
        h = x * n[0] + y * n[1] + z * n[2]
        q = np.sqrt(np.maximum(x * x + y * y + z * z - h * h, 0)) - R_
        return (np.sqrt(q * q + h * h) - r).astype(np.float32)
    f.a, f.b = c - R_ - r, c + R_ + r
    return f


def plano(p, n):
    """negativo do lado oposto à normal"""
    p = np.array(p, np.float32); n = np.array(n, np.float32); n /= np.linalg.norm(n)
    return lambda X, Y, Z: ((X - p[0]) * n[0] + (Y - p[1]) * n[1] + (Z - p[2]) * n[2]).astype(np.float32)


class Campo:
    def __init__(s, mn, mx, h, fora=1.0):
        s.h = float(h); s.mn = np.array(mn, np.float32)
        s.n = np.ceil((np.array(mx) - np.array(mn)) / h).astype(int) + 1
        s.d = np.full(tuple(s.n), fora, np.float32)

    def copia(s):
        c = Campo.__new__(Campo); c.h, c.mn, c.n, c.d = s.h, s.mn.copy(), s.n.copy(), s.d.copy()
        return c

    def eixos(s, a=None, b=None):
        i0 = np.zeros(3, int) if a is None else np.clip(np.floor((np.array(a) - s.mn) / s.h).astype(int), 0, s.n)
        i1 = s.n if b is None else np.clip(np.ceil((np.array(b) - s.mn) / s.h).astype(int) + 1, 0, s.n)
        sl = tuple(slice(int(i0[k]), int(max(i1[k], i0[k]))) for k in range(3))
        ax = [s.mn[k] + s.h * np.arange(sl[k].start, sl[k].stop, dtype=np.float32) for k in range(3)]
        return sl, ax[0][:, None, None], ax[1][None, :, None], ax[2][None, None, :]

    def _op(s, f, op, k, folga):
        a = getattr(f, "a", None); b = getattr(f, "b", None)
        if a is not None:
            a = a - folga - k; b = b + folga + k
        sl, X, Y, Z = s.eixos(a, b)
        if min(q.stop - q.start for q in sl) <= 0:
            return s
        s.d[sl] = op(s.d[sl], np.broadcast_to(f(X, Y, Z), s.d[sl].shape))
        return s

    def une(s, f, k=0.0, folga=0.06):
        return s._op(f, lambda a, b: smin(a, b, k), k, folga)

    def tira(s, f, k=0.0, folga=0.06):
        return s._op(f, lambda a, b: smax(a, -b, k), k, folga)

    def corta(s, f, k=0.0):
        return s._op(f, lambda a, b: smax(a, b, k), k, 0.0)

    def borra(s, sigma):
        """suaviza a forma (gaussiana), sigma em metros"""
        r = max(1, int(round(2.2 * sigma / s.h))); x = np.arange(-r, r + 1) * s.h
        w = np.exp(-0.5 * (x / sigma) ** 2); w = (w / w.sum()).astype(np.float32)
        d = s.d
        for e in range(3):
            p = np.pad(d, [(r, r) if i == e else (0, 0) for i in range(3)], mode="edge")
            o = np.zeros_like(d)
            for i in range(2 * r + 1):
                sl = [slice(None)] * 3; sl[e] = slice(i, i + d.shape[e])
                o += w[i] * p[tuple(sl)]
            d = o
        s.d = d
        return s

    def amostra(s, P):
        """valor interpolado nos pontos P (n,3)"""
        q = (np.asarray(P, np.float32) - s.mn) / s.h
        q = np.clip(q, 0, s.n - 1.001)
        i = np.floor(q).astype(int); f = q - i
        o = np.zeros(len(q), np.float32)
        for dx in (0, 1):
            for dy in (0, 1):
                for dz in (0, 1):
                    w = (f[:, 0] if dx else 1 - f[:, 0]) * (f[:, 1] if dy else 1 - f[:, 1]) * (f[:, 2] if dz else 1 - f[:, 2])
                    o += w * s.d[i[:, 0] + dx, i[:, 1] + dy, i[:, 2] + dz]
        return o

    def grad(s, P):
        e = s.h; P = np.asarray(P, np.float32); g = np.zeros_like(P)
        for k in range(3):
            d = np.zeros(3, np.float32); d[k] = e
            g[:, k] = s.amostra(P + d) - s.amostra(P - d)
        n = np.linalg.norm(g, axis=1, keepdims=True)
        return g / np.maximum(n, 1e-9)

    def raio(s, O, D, tmax=1.0, iso=0.0, passos=160):
        """anda pelos raios de fora para dentro até cruzar iso; devolve pontos (nan onde não bate)"""
        O = np.asarray(O, np.float32); D = np.asarray(D, np.float32); D = D / np.linalg.norm(D, axis=-1, keepdims=True)
        t = np.zeros(len(O), np.float32); vivo = np.ones(len(O), bool); ach = np.zeros(len(O), bool)
        for _ in range(passos):
            v = s.amostra(O + D * t[:, None]) - iso
            ach |= vivo & (v < s.h * 0.05); vivo &= ~ach
            t = np.where(vivo, t + np.clip(v * 0.8, s.h * 0.12, 0.03), t)     # passo curto: longe o campo não é confiável
            vivo &= t < tmax
            if not vivo.any():
                break
        P = O + D * t[:, None]; P[~ach] = np.nan
        return P

    def malha(s, nome, iso=0.0, tri=False, adapt=0.0):
        g = vdb.FloatGrid(1.0); g.copyFromArray(s.d)
        if adapt > 0 or tri:
            p, t, q = g.convertToPolygons(iso, adapt)
            f = [tuple(int(i) for i in reversed(x)) for x in t] + [tuple(int(i) for i in reversed(x)) for x in q]
            return cria(nome, p * s.h + s.mn, f)
        p, q = g.convertToQuads(iso)
        return cria(nome, p * s.h + s.mn, q[:, ::-1])


def campo_da_malha(o, h, mn, mx, banda=0.1):
    """campo de distância com sinal de um objeto fechado (no espaço do mundo)"""
    V, _ = arr(o); M = np.array(o.matrix_world, np.float32); V = V @ M[:3, :3].T + M[:3, 3]
    o.data.calc_loop_triangles()
    T = np.empty(len(o.data.loop_triangles) * 3, np.int32); o.data.loop_triangles.foreach_get("vertices", T)
    c = Campo(mn, mx, h)
    g = vdb.FloatGrid.createLevelSetFromPolygons((V - c.mn).astype(np.float32), triangles=T.reshape(-1, 3).astype(np.uint32), transform=vdb.createLinearTransform(voxelSize=h), halfWidth=banda / h)
    a = np.zeros(tuple(c.n), np.float32); g.copyToArray(a)
    c.d = a
    return c


# ───────────────────────────── malha ─────────────────────────────
def cria(nome, V, F, liga=True):
    me = bpy.data.meshes.new(nome)
    V = np.asarray(V, np.float32)
    if isinstance(F, np.ndarray) and F.ndim == 2:
        n, k = F.shape
        me.vertices.add(len(V)); me.vertices.foreach_set("co", V.ravel())
        me.loops.add(n * k); me.loops.foreach_set("vertex_index", F.astype(np.int32).ravel())
        me.polygons.add(n); me.polygons.foreach_set("loop_start", np.arange(0, n * k, k, dtype=np.int32))
        me.update(calc_edges=True); me.validate()
    else:
        me.from_pydata([tuple(map(float, v)) for v in V], [], [tuple(map(int, f)) for f in F]); me.update(); me.validate()
    o = bpy.data.objects.new(nome, me)
    if liga:
        bpy.context.scene.collection.objects.link(o)
    suave(o)
    return o


def suave(o, angulo=None):
    me = o.data
    me.polygons.foreach_set("use_smooth", np.ones(len(me.polygons), bool))
    if angulo:
        me.set_sharp_from_angle(angle=rad(angulo))
    me.update()


def arr(o):
    me = o.data
    V = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("co", V)
    E = np.empty(len(me.edges) * 2, np.int32); me.edges.foreach_get("vertices", E)
    return V.reshape(-1, 3), E.reshape(-1, 2)


def poe(o, V):
    o.data.vertices.foreach_set("co", np.asarray(V, np.float32).ravel()); o.data.update()


def normais(o):
    N = np.empty(len(o.data.vertices) * 3, np.float32); o.data.vertex_normals.foreach_get("vector", N)
    return N.reshape(-1, 3)


def tri_de(o):
    o.data.calc_loop_triangles()
    T = np.empty(len(o.data.loop_triangles) * 3, np.int32); o.data.loop_triangles.foreach_get("vertices", T)
    return T.reshape(-1, 3)


def ntris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)


def borda(o):
    """máscara dos vértices de borda aberta"""
    me = o.data
    cont = np.zeros(len(me.edges), np.int32)
    le = np.empty(len(me.loops), np.int32); me.loops.foreach_get("edge_index", le)
    np.add.at(cont, le, 1)
    _, E = arr(o); m = np.zeros(len(me.vertices), bool); m[E[cont == 1].ravel()] = True
    return m


def media_viz(V, E, n):
    """média dos vizinhos por vértice"""
    g = np.bincount(E.ravel(), minlength=n).astype(np.float32)
    S = np.stack([np.bincount(E[:, 0], V[E[:, 1], k], n) + np.bincount(E[:, 1], V[E[:, 0], k], n) for k in range(V.shape[1])], 1)
    return (S / np.maximum(g, 1)[:, None]).astype(np.float32)


def alisa(o, vezes=10, f=0.5, taubin=True, peso=None, fixa_borda=True):
    V, E = arr(o); n = len(V)
    p = np.ones(n, np.float32) if peso is None else np.asarray(peso, np.float32)
    if fixa_borda:
        p = p * (~borda(o))
    p = p[:, None]
    for _ in range(vezes):
        V = V + (media_viz(V, E, n) - V) * f * p
        if taubin:
            V = V + (media_viz(V, E, n) - V) * (-f * 1.03) * p
    poe(o, V)
    return o


def alisa_borda(o, vezes=6):
    """alisa só as linhas de borda aberta"""
    me = o.data; cont = np.zeros(len(me.edges), np.int32)
    le = np.empty(len(me.loops), np.int32); me.loops.foreach_get("edge_index", le); np.add.at(cont, le, 1)
    V, E = arr(o); B = E[cont == 1]; m = np.zeros(len(V), bool); m[B.ravel()] = True
    for _ in range(vezes):
        A = media_viz(V, B, len(V)); V[m] += (A[m] - V[m]) * 0.5
    poe(o, V)


def corta(o, f, eps=0.12):
    """apaga onde f(vértice) > 0, cortando as arestas exatamente em f = 0 (borda limpa). f: array por vértice"""
    f = np.asarray(f, np.float64).copy()
    V, E = arr(o)
    # gruda no zero quem está quase lá, para não nascer lasca
    L = np.linalg.norm(V[E[:, 0]] - V[E[:, 1]], axis=1).mean()
    f[np.abs(f) < L * eps] = 0.0
    bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
    lay = bm.verts.layers.float.new("f_corte")
    for v, x in zip(bm.verts, f):
        v[lay] = x
    novos = []
    for e in list(bm.edges):
        a, b = e.verts; fa, fb = a[lay], b[lay]
        if (fa > 0 and fb < 0) or (fa < 0 and fb > 0):
            t = fa / (fa - fb)
            _, nv = bmesh.utils.edge_split(e, a, t); nv[lay] = 0.0; novos.append(nv)
    for fc in list(bm.faces):
        z = [v for v in fc.verts if v[lay] == 0.0]
        if len(z) == 2 and any(v[lay] > 0 for v in fc.verts) and any(v[lay] < 0 for v in fc.verts):
            if not any(z[1] in e.verts for e in z[0].link_edges):
                bmesh.utils.face_split(fc, z[0], z[1])
    bmesh.ops.delete(bm, geom=[fc for fc in bm.faces if sum(v[lay] for v in fc.verts) > 0], context="FACES")
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    bm.verts.layers.float.remove(lay)
    bm.to_mesh(o.data); bm.free(); o.data.update(); suave(o)
    return o


def apaga(o, mask_v=None, mask_f=None):
    bm = bmesh.new(); bm.from_mesh(o.data)
    if mask_v is not None:
        bmesh.ops.delete(bm, geom=[v for v, m in zip(bm.verts, mask_v) if m], context="VERTS")
    if mask_f is not None:
        bmesh.ops.delete(bm, geom=[f for f, m in zip(bm.faces, mask_f) if m], context="FACES")
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    bm.to_mesh(o.data); bm.free(); o.data.update()
    return o


def maior_ilha(o, quantas=1):
    """fica só com as maiores partes ligadas"""
    V, E = arr(o); n = len(V); r = np.arange(n)
    while True:
        m = np.minimum(r[E[:, 0]], r[E[:, 1]]); r2 = r.copy()
        np.minimum.at(r2, E[:, 0], m); np.minimum.at(r2, E[:, 1], m); r2 = r2[r2]
        if (r2 == r).all():
            break
        r = r2
    ids, c = np.unique(r, return_counts=True); fica = ids[np.argsort(-c)[:quantas]]
    return apaga(o, ~np.isin(r, fica)) if len(ids) > quantas else o


def ativa(o, outros=()):
    bpy.ops.object.select_all(action="DESELECT")
    for x in outros:
        x.select_set(True)
    o.select_set(True); bpy.context.view_layer.objects.active = o


def modif(o, tipo, aplica=True, **k):
    m = o.modifiers.new(tipo, tipo)
    for a, v in k.items():
        setattr(m, a, v)
    if aplica:
        ativa(o); bpy.ops.object.modifier_apply(modifier=m.name)
    return m


def junta(objs, nome=None):
    objs = [o for o in objs if o is not None]
    ativa(objs[0], objs[1:]); bpy.ops.object.join(); o = bpy.context.view_layer.objects.active
    if nome:
        o.name = nome; o.data.name = nome
    return o


def duplica(o, nome=None):
    n = o.copy(); n.data = o.data.copy(); bpy.context.scene.collection.objects.link(n)
    if nome:
        n.name = nome; n.data.name = nome
    return n


def remove(*os_):
    for o in os_:
        if o is not None:
            bpy.data.objects.remove(o, do_unlink=True)


def aplica_t(o):
    ativa(o); bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return o


def quads(o, faces, borda_=True, afiado=False):
    """retopologia em quadrados (QuadriFlow)"""
    ativa(o)
    bpy.ops.object.quadriflow_remesh(use_mesh_symmetry=False, use_preserve_sharp=afiado, use_preserve_boundary=borda_, smooth_normals=False, mode="FACES", target_faces=int(faces), seed=1)
    suave(o)
    return o


def dizima(o, tris):
    n = ntris(o)
    if n > tris:
        modif(o, "DECIMATE", ratio=tris / n, use_collapse_triangulate=True)
    suave(o)
    return o


def varre(nome, pts, raio, lados=8, fecha=False, tampa=True, achata=None, up=None):
    """tubo ao longo de pts. raio: número ou lista. achata: (largura, altura) relativas do perfil"""
    P = np.asarray(pts, float); n = len(P); R = np.broadcast_to(np.asarray(raio, float), (n,))
    T = np.roll(P, -1, 0) - np.roll(P, 1, 0) if fecha else np.gradient(P, axis=0)
    T /= np.maximum(np.linalg.norm(T, axis=1, keepdims=True), 1e-9)
    u = np.array(up if up is not None else ([0, 0, 1] if abs(T[0][2]) < 0.9 else [1, 0, 0]), float)
    N = np.zeros_like(P); u = u - T[0] * (u @ T[0]); u /= np.linalg.norm(u); N[0] = u
    for i in range(1, n):
        v = N[i - 1] - T[i] * (N[i - 1] @ T[i]); N[i] = v / max(np.linalg.norm(v), 1e-9)
    if fecha:   # espalha a torção que sobra
        b0 = np.cross(T[0], N[0]); v = N[-1] - T[0] * (N[-1] @ T[0]); ang = math.atan2(v @ b0, v @ N[0])
        for i in range(n):
            q = -ang * i / n; B = np.cross(T[i], N[i]); N[i] = N[i] * math.cos(q) + B * math.sin(q)
    B = np.cross(T, N); a = np.linspace(0, 2 * math.pi, lados, endpoint=False)
    wx, wy = achata if achata else (1.0, 1.0)
    V = (P[:, None] + (N[:, None] * (np.cos(a) * wy)[None, :, None] + B[:, None] * (np.sin(a) * wx)[None, :, None]) * R[:, None, None]).reshape(-1, 3)
    F = []
    for i in range(n if fecha else n - 1):
        j = (i + 1) % n
        for k in range(lados):
            q = (k + 1) % lados; F.append((i * lados + k, i * lados + q, j * lados + q, j * lados + k))
    if tampa and not fecha:
        F.append(tuple(range(lados))[::-1]); F.append(tuple((n - 1) * lados + k for k in range(lados)))
    return cria(nome, V, F)


def torneia(nome, perfil, seg=48, eixo=None, centro=(0, 0, 0)):
    """sólido de revolução em Z. perfil: [(raio, z)...]"""
    p = np.array(perfil, float); a = np.linspace(0, 2 * math.pi, seg, endpoint=False); V = []; F = []; idx = []
    for r, z in p:
        if r < 1e-6:
            idx.append([len(V)] * seg); V.append((0, 0, z))
        else:
            idx.append(list(range(len(V), len(V) + seg))); V += [(r * math.cos(t), r * math.sin(t), z) for t in a]
    for i in range(len(p) - 1):
        for k in range(seg):
            q = (k + 1) % seg; f = [idx[i][k], idx[i][q], idx[i + 1][q], idx[i + 1][k]]
            f = [x for j, x in enumerate(f) if x not in f[:j]]
            if len(f) >= 3:
                F.append(tuple(f))
    V = np.array(V)
    if eixo is not None:
        R = np.array(Vector((0, 0, 1)).rotation_difference(Vector(eixo)).to_matrix()); V = V @ R.T
    return cria(nome, V + np.array(centro), F)


def catmull(pts, n=12, fecha=False):
    P = np.asarray(pts, float)
    Q = np.vstack([P[-1], P, P[0], P[1]]) if fecha else np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]])
    out = []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1], Q[i], Q[i + 1], Q[i + 2]
        for t in np.linspace(0, 1, n, endpoint=False):
            out.append(0.5 * ((2 * b) + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (-a + 3 * b - 3 * c + d) * t ** 3))
    if not fecha:
        out.append(P[-1])
    return np.array(out)


def reamostra(P, passo):
    P = np.asarray(P, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]
    n = max(2, int(round(s[-1] / passo)) + 1); q = np.linspace(0, s[-1], n)
    return np.stack([np.interp(q, s, P[:, k]) for k in range(3)], 1)


def dentro_poli(P, C):
    """pontos 2D dentro do polígono C"""
    x, y = P[:, 0], P[:, 1]; r = np.zeros(len(P), bool); n = len(C)
    for i in range(n):
        x1, y1 = C[i]; x2, y2 = C[(i + 1) % n]
        c = ((y1 > y) != (y2 > y)); r ^= c & (x < (x2 - x1) * (y - y1) / np.where(y2 == y1, 1e-9, y2 - y1) + x1)
    return r


def dist_poli(P, C, fecha=True):
    d = np.full(len(P), 1e9); n = len(C); C = np.asarray(C, float)
    for i in range(n if fecha else n - 1):
        a, b = C[i], C[(i + 1) % n]; ab = b - a; t = np.clip(((P - a) @ ab) / max(ab @ ab, 1e-12), 0, 1)
        d = np.minimum(d, np.linalg.norm(P - a - t[:, None] * ab, axis=1))
    return d


def painel(nome, contorno, arv, origem, dir_, cima=(0, 0, 1), res=0.010, alto=0.005, rampa=0.006, afunda=0.0015, vinco=None, lisura=0):
    """peça de pano aplicada: contorno 2D (lado, altura) projetado na superfície 'arv' (BVH) na direção dir_.
    alto = quanto sobe do pano; a beirada desce até a superfície (sem fresta). Guarda a coord 2D no mapa UV 'painel'."""
    from mathutils.geometry import delaunay_2d_cdt
    d = Vector(dir_).normalized(); u = Vector(cima); lado = d.cross(u).normalized() * -1.0; u = lado.cross(d).normalized() * -1.0 if False else (u - d * u.dot(d)).normalized()
    lado = u.cross(d).normalized()     # com d = +Y (olhando a frente) e cima = Z, lado = -X·(-1) = +X
    C = np.asarray(contorno, float); L = []
    for i in range(len(C)):
        a, b = C[i], C[(i + 1) % len(C)]; m = max(1, int(np.ceil(np.linalg.norm(b - a) / res)))
        L += [a + (b - a) * j / m for j in range(m)]
    L = np.array(L); mn, mx = L.min(0), L.max(0)
    gx, gy = np.meshgrid(np.arange(mn[0] + res / 2, mx[0], res), np.arange(mn[1] + res / 2, mx[1], res)); G = np.stack([gx.ravel(), gy.ravel()], 1)
    G = G[dentro_poli(G, L)]; G = G[dist_poli(G, L) > res * 0.45] if len(G) else G
    P = np.vstack([L, G]) if len(G) else L
    r = delaunay_2d_cdt([Vector(p) for p in P], [(i, (i + 1) % len(L)) for i in range(len(L))], [], 1, 1e-6)
    Q = np.array([tuple(v) for v in r[0]]); F = [tuple(f) for f in r[2]]
    db = dist_poli(Q, L); V = []; o0 = Vector(origem); ruim = 0
    for q, e in zip(Q, db):
        o1 = o0 + lado * q[0] + u * q[1]; h = arv.ray_cast(o1, d)
        if h[0] is None:
            h = arv.find_nearest(o1 + d * 0.3); ruim += 1
        t = min(1.0, e / max(rampa, 1e-6)); t = t * (2 - t); z = -afunda + (alto + afunda) * t
        n = h[1] if h[1].dot(d) < 0 else -h[1]
        if vinco is not None:
            z += vinco(q)
        V.append(h[0] + n * z)
    V = np.array(V)
    o = cria(nome, V, F)
    N = np.array([p.normal @ d for p in o.data.polygons]) if False else np.array([p.normal.dot(d) for p in o.data.polygons])
    if N.mean() > 0:
        o.data.flip_normals()
    if lisura:
        alisa(o, lisura, 0.5, False)
    uv = o.data.uv_layers.new(name="painel"); li = np.empty(len(o.data.loops), np.int32); o.data.loops.foreach_get("vertex_index", li)
    q = ((Q - mn) / (mx - mn))[li].astype(np.float32); uv.data.foreach_set("uv", q.ravel())
    if ruim:
        diz("painel", nome, "pontos fora:", ruim)
    return o


def barra(o, esp=0.004, volta=0.018, mask=None):
    """dobra a borda aberta para dentro: dá espessura de pano na bainha sem duplicar a peça"""
    V, E = arr(o); N = normais(o)
    bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
    be = [e for e in bm.edges if e.is_boundary and (mask is None or (mask[e.verts[0].index] and mask[e.verts[1].index]))]
    A = media_viz(V, E, len(V)); cen = {}
    for e in be:
        for v in e.verts:
            if v.index not in cen:
                viz = [x.other_vert(v) for x in v.link_edges if not x.is_boundary]
                d = (sum((w.co for w in viz), Vector()) / len(viz) - v.co) if viz else Vector()
                cen[v.index] = d.normalized() if d.length > 1e-9 else Vector()
    def ext(edges, desl):
        r = bmesh.ops.extrude_edge_only(bm, edges=edges)["geom"]; vs = [g for g in r if isinstance(g, bmesh.types.BMVert)]
        return vs, [g for g in r if isinstance(g, bmesh.types.BMEdge) and g.is_boundary]
    orig = {v: v.index for e in be for v in e.verts}
    vs, e2 = ext(be, None)
    m = {}
    for v in vs:
        q = min((x for x in orig if (x.co - v.co).length < 1e-7), key=lambda x: (x.co - v.co).length, default=None)
        i = orig.get(q, 0); m[v] = i; v.co += Vector(N[i]) * -esp
    vs2, _ = ext(e2, None)
    for v in vs2:
        q = next((x for x in m if (x.co - v.co).length < 1e-7), None); i = m.get(q, 0)
        v.co += cen.get(i, Vector()) * volta - Vector(N[i]) * esp * 0.2
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces) if False else None
    bm.to_mesh(o.data); bm.free(); o.data.update(); suave(o)
    return o


def bvh(o):
    V, _ = arr(o); M = np.array(o.matrix_world); V = V @ M[:3, :3].T + M[:3, 3]
    return BVHTree.FromPolygons([Vector(v) for v in V], [tuple(p.vertices) for p in o.data.polygons])


def ruido3(P, escala=1.0, oitavas=3, semente=0):
    """ruído de valor 3D em numpy, -1..1"""
    r = np.random.RandomState(semente); perm = r.permutation(4096); val = r.uniform(-1, 1, 4096).astype(np.float32)
    P = np.asarray(P, np.float32) * escala + r.uniform(0, 100, 3).astype(np.float32); o = np.zeros(P.shape[:-1], np.float32); a = 1.0; tot = 0
    for _ in range(oitavas):
        i = np.floor(P).astype(np.int64); f = P - i; f = f * f * f * (f * (f * 6 - 15) + 10); s = 0
        for dx in (0, 1):
            for dy in (0, 1):
                for dz in (0, 1):
                    h = perm[(i[..., 0] + dx) & 4095]; h = perm[(h + i[..., 1] + dy) & 4095]; h = perm[(h + i[..., 2] + dz) & 4095]
                    w = (f[..., 0] if dx else 1 - f[..., 0]) * (f[..., 1] if dy else 1 - f[..., 1]) * (f[..., 2] if dz else 1 - f[..., 2])
                    s = s + val[h] * w
        o += a * s; tot += a; a *= 0.5; P = P * 2.03 + 17.1
    return o / tot


# ───────────────────────────── corpo humano CC0 ─────────────────────────────
def corpo(sexo="male", nivel=0, altura=None, olhos=True):
    """malha do pacote Human Base Meshes (CC0), centrada na origem, pés em z=0. Devolve (corpo, [olho.L, olho.R])"""
    nome = "GEO-body_%s_realistic" % sexo
    with bpy.data.libraries.load(HBM, link=False) as (a, b):
        b.objects = [n for n in a.objects if n == nome or n.startswith(nome + ".eye")]
    oc = None; ol = []
    for o in b.objects:
        bpy.context.scene.collection.objects.link(o)
        if o.name.startswith(nome + ".eye"):
            ol.append(o)
        else:
            oc = o
    bpy.context.view_layer.update()
    m = oc.modifiers.get("Multires")
    if nivel > 0:
        m.levels = nivel; m.sculpt_levels = nivel; m.render_levels = nivel; ativa(oc); bpy.ops.object.modifier_apply(modifier=m.name)
    else:
        oc.modifiers.remove(m)
    base = oc.location.copy()
    for o in ol:
        M = o.matrix_world.copy(); o.parent = None; o.matrix_world = M; o.location -= base; aplica_t(o)
    oc.location = (0, 0, 0); aplica_t(oc)
    V, _ = arr(oc); z0 = V[:, 2].min(); e = 1.0 if altura is None else altura / (V[:, 2].max() - z0)
    for o in [oc] + ol:
        V, _ = arr(o); V[:, 2] -= z0; poe(o, V * e)
    oc.name = "corpo_base"
    for a_ in [x.name for x in oc.data.attributes if x.name in (".sculpt_mask", ".sculpt_face_set", "custom_normal")]:
        oc.data.attributes.remove(oc.data.attributes[a_])
    ol.sort(key=lambda o: -np.mean(arr(o)[0][:, 0]))
    suave(oc)
    if not olhos:
        remove(*ol); ol = []
    return oc, ol


# ───────────────────────────── ver (Cycles rápido) ─────────────────────────────
def ver(saida, objs=None, vistas=((25, 12),), lado=520, alvo=None, dist=None, amostras=20, fundo=(0.20, 0.22, 0.24), lente=60, sol=3.0, amb=0.7):
    """folha de prévias. vistas: (giro em graus a partir da frente, altura em graus)"""
    s = bpy.context.scene
    esc = [o for o in s.objects if o.type == "MESH" and objs is not None and o not in objs and not o.hide_render]
    for o in esc:
        o.hide_render = True
    s.render.engine = "CYCLES"; s.cycles.samples = amostras; s.cycles.use_denoising = True; s.cycles.device = "CPU"
    s.render.resolution_x = lado; s.render.resolution_y = lado; s.view_settings.view_transform = "AgX"
    s.render.film_transparent = False
    w = bpy.data.worlds.get("prev") or bpy.data.worlds.new("prev"); s.world = w; w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (*fundo, 1); w.node_tree.nodes["Background"].inputs[1].default_value = amb
    L = []
    for e, rot in ((sol, (50, 0, 35)), (sol * 0.25, (70, 0, -130))):
        l = bpy.data.lights.new("prev", "SUN"); l.energy = e; l.angle = 0.1; o = bpy.data.objects.new("prev", l); s.collection.objects.link(o); o.rotation_euler = [rad(x) for x in rot]; L.append(o)
    c = bpy.data.cameras.new("prev"); c.lens = lente; c.clip_start = 0.01; co = bpy.data.objects.new("prev", c); s.collection.objects.link(co); s.camera = co
    ms = [o for o in (objs or s.objects) if o.type == "MESH"]
    dg = bpy.context.evaluated_depsgraph_get()
    P = np.vstack([np.array([o.matrix_world @ Vector(b) for b in o.evaluated_get(dg).bound_box]) for o in ms]); mn, mx = P.min(0), P.max(0)
    al = Vector(alvo if alvo is not None else (mn + mx) / 2); di = dist or float(np.linalg.norm(mx - mn)) * 0.5 / math.tan(math.atan(18 / lente)) * 1.05
    ims = []
    for i, (g, h) in enumerate(vistas):
        d = Vector((math.sin(rad(g)) * math.cos(rad(h)), -math.cos(rad(g)) * math.cos(rad(h)), math.sin(rad(h))))
        co.location = al + d * di; co.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
        p = RASC + "/tmp/_v%d.png" % i; os.makedirs(os.path.dirname(p), exist_ok=True)
        s.render.filepath = p; s.render.image_settings.file_format = "PNG"; bpy.ops.render.render(write_still=True)
        im = bpy.data.images.load(p); a = np.empty(lado * lado * 4, np.float32); im.pixels.foreach_get(a); ims.append(a.reshape(lado, lado, 4)); bpy.data.images.remove(im)
    cols = {1: 1, 2: 2, 3: 3, 4: 2, 6: 3}.get(len(ims), 4); lin = math.ceil(len(ims) / cols)
    F = np.zeros((lin * lado, cols * lado, 4), np.float32); F[..., 3] = 1
    for i, a in enumerate(ims):
        y = lin - 1 - i // cols; x = i % cols; F[y * lado:(y + 1) * lado, x * lado:(x + 1) * lado] = a
    grava(saida, F)
    for o in esc:
        o.hide_render = False
    for o in L + [co]:
        bpy.data.objects.remove(o, do_unlink=True)
    diz("prévia", saida)


def grava(caminho, A):
    """A: (alt, larg, 3|4) 0..1, linha 0 embaixo (convenção do Blender)"""
    h, w = A.shape[:2]
    if A.ndim == 2:
        A = np.repeat(A[..., None], 3, 2)
    if A.shape[2] == 3:
        A = np.dstack([A, np.ones((h, w), np.float32)])
    im = bpy.data.images.new("tmp_grava", w, h, alpha=True, float_buffer=False); im.colorspace_settings.name = "sRGB"
    im.pixels.foreach_set(np.clip(A, 0, 1).astype(np.float32).ravel()); im.filepath_raw = caminho; im.file_format = "JPEG" if caminho.endswith(".jpg") else "PNG"
    os.makedirs(os.path.dirname(caminho), exist_ok=True); im.save(); bpy.data.images.remove(im)


def le_img(caminho):
    """lê como está no arquivo (sem converter cor), (alt, larg, 4)"""
    im = bpy.data.images.load(caminho, check_existing=False); im.colorspace_settings.name = "Non-Color"
    w, h = im.size; a = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(a); bpy.data.images.remove(im)
    return a.reshape(h, w, 4)
