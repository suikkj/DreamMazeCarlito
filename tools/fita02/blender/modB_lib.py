# -*- coding: utf-8 -*-
"""modB_lib.py — biblioteca de modelagem do ajudante modB (Fita 02, DreamMaze). Roda dentro do Blender 5.0.

Tudo é escrito em coordenadas do GODOT: X direita, Y para cima, Z para a frente do objeto, em metros. A conversão para o
Blender (x, -z, y) acontece só na hora de gravar. Cada peça é uma `Malha` imutável (vértices, faces, UV, material, ângulo de
sombreamento); um `Modelo` junta as peças em objetos nomeados e grava um .glb.

  m = Modelo('f02_x'); g = m.obj('x'); g.add(caixa(1, .1, .5), 'ph|dark_wood|0.8|8a6a4e|1|0'); m.salvar()
"""
import bpy, bmesh, math, os, sys, subprocess, functools
import numpy as np
from mathutils import Vector
from mathutils.geometry import tessellate_polygon

AQUI = os.path.dirname(os.path.abspath(__file__))
PROJ = os.path.abspath(os.path.join(AQUI, "..", "..", ".."))
SAIDA = os.environ.get("MODB_SAIDA", os.path.join(PROJ, "assets", "fita02", "mod")).replace("\\", "/") + "/"
TEXDIR = os.environ.get("MODB_TEX", "C:/dm-work/f02/ajud/modB/tex").replace("\\", "/") + "/"
PY312 = os.environ.get("MODB_PY", "C:/Python312/python.exe")
FONTES = {
    "oswald": PROJ + "/assets/fonts/Oswald.ttf", "barlow": PROJ + "/assets/fonts/BarlowCondensed-SemiBold.ttf",
    "cinzel": PROJ + "/assets/fonts/Cinzel.ttf", "slab": PROJ + "/assets/fonts/AlfaSlabOne.ttf",
    "limelight": PROJ + "/assets/fonts/Limelight.ttf", "mono": PROJ + "/assets/fonts/IBMPlexMono-Medium.ttf",
}
MODELOS = {}


def modelo(nome, max_tris=15000, **k):
    """decorador: registra a função que monta o modelo `nome`"""
    def d(fn):
        MODELOS[nome] = (fn, max_tris, k)
        return fn
    return d


# ------------------------------------------------------------------ álgebra curta
def sen(a): return math.sin(math.radians(a))
def cos(a): return math.cos(math.radians(a))
def tan(a): return math.tan(math.radians(a))
def mistura(a, b, t): return a + (b - a) * t
def suave(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)


def ruido(x, y=0.0, z=0.0, sem=0):
    """ruído de valor suave em [-1,1]; aceita vetores numpy"""
    x, y, z = np.broadcast_arrays(np.asarray(x, float), np.asarray(y, float), np.asarray(z, float))
    xi, yi, zi = np.floor(x).astype(np.int64), np.floor(y).astype(np.int64), np.floor(z).astype(np.int64)
    fx, fy, fz = x - xi, y - yi, z - zi
    fx, fy, fz = [t * t * (3 - 2 * t) for t in (fx, fy, fz)]

    def h(i, j, k):
        n = (i * 374761393 + j * 668265263 + k * 2147483647 + sem * 974711) & 0xFFFFFFFF
        n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
        n = (n ^ (n >> 16)) & 0xFFFFFFFF
        return n / 2147483647.5 - 1.0
    r = 0
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1):
                w = (fx if a else 1 - fx) * (fy if b else 1 - fy) * (fz if c else 1 - fz)
                r = r + w * h(xi + a, yi + b, zi + c)
    return r


# ------------------------------------------------------------------ Malha
class Malha:
    __slots__ = ("v", "f", "uv", "m", "ang")

    def __init__(s, v, f, m=None, uv=None, ang=40):
        s.v = np.asarray(v, float).reshape(-1, 3)
        s.f = [tuple(int(i) for i in q) for q in f]
        s.m = m if isinstance(m, list) else [m] * len(s.f)
        s.uv = uv
        s.ang = ang if isinstance(ang, list) else [ang] * len(s.f)

    def _novo(s, v=None, vira=False):
        r = Malha.__new__(Malha)
        r.v = s.v if v is None else v
        r.f = [q[::-1] for q in s.f] if vira else s.f
        r.uv = None if s.uv is None else ([q[::-1] for q in s.uv] if vira else s.uv)
        r.m = s.m
        r.ang = s.ang
        return r

    # transformações (todas devolvem cópia)
    def em(s, x=0, y=0, z=0): return s._novo(s.v + np.array([x, y, z], float))
    def _m(s, M): return s._novo(s.v @ np.asarray(M, float).T, np.linalg.det(M) < 0)
    def rx(s, a): return s._m([[1, 0, 0], [0, cos(a), -sen(a)], [0, sen(a), cos(a)]])
    def ry(s, a): return s._m([[cos(a), 0, sen(a)], [0, 1, 0], [-sen(a), 0, cos(a)]])
    def rz(s, a): return s._m([[cos(a), -sen(a), 0], [sen(a), cos(a), 0], [0, 0, 1]])
    def esc(s, x, y=None, z=None): return s._m(np.diag([x, x if y is None else y, x if z is None else z]))
    def esp(s, eixo="x"): return s._m(np.diag([-1 if "x" in eixo else 1, -1 if "y" in eixo else 1, -1 if "z" in eixo else 1]))
    def par(s, eixo="x"): return s + s.esp(eixo)
    def vira(s): return s._novo(vira=True)
    def base(s): return s.em(0, -s.v[:, 1].min(), 0)
    def centro(s): c = (s.v.min(0) + s.v.max(0)) / 2; return s.em(*(-c))
    def deforma(s, fn): return s._novo(np.asarray(fn(s.v.copy()), float))

    def ate(s, a, b, cima=(0, 1, 0)):
        """leva o eixo Y local (peça de comprimento unitário ou não) para o segmento a->b, base em a"""
        a, b = np.array(a, float), np.array(b, float)
        y = (b - a) / np.linalg.norm(b - a)
        c = np.array(cima, float)
        if abs(np.dot(c, y)) > 0.98: c = np.array([0, 0, 1.0])
        x = np.cross(y, c); x /= np.linalg.norm(x)
        z = np.cross(x, y)
        return s._novo(s.v @ np.stack([x, y, z]) + a)

    def mat(s, nome): r = s._novo(); r.m = [nome] * len(s.f); return r
    def liso(s, ang=180): r = s._novo(); r.ang = [ang] * len(s.f); return r

    def __add__(s, o): return junta([s, o])

    @property
    def cx(s): return s.v.min(0), s.v.max(0)
    @property
    def tam(s): return s.v.max(0) - s.v.min(0)
    @property
    def tris(s): return sum(len(q) - 2 for q in s.f)

    def rep(s, n, dx=0, dy=0, dz=0): return junta([s.em(dx * i, dy * i, dz * i) for i in range(n)])
    def roda(s, n, ini=0, arco=360): return junta([s.ry(ini + arco * i / n) for i in range(n)])

    # UV
    def uv_caixa(s, metros=1.0, giro=False, desl=(0, 0)):
        """projeção de caixa, por face, no espaço atual. giro troca U e V (fibra da madeira deitada)."""
        uv = []
        for q in s.f:
            p = s.v[list(q)]
            n = np.zeros(3)
            for i in range(len(q)):
                a, b = p[i], p[(i + 1) % len(q)]
                n += np.cross(a, b)
            k = int(np.argmax(np.abs(n)))
            if k == 0: c = np.stack([p[:, 2] * -np.sign(n[0] or 1), p[:, 1]], 1)
            elif k == 1: c = np.stack([p[:, 0], p[:, 2] * -np.sign(n[1] or 1)], 1)
            else: c = np.stack([p[:, 0] * np.sign(n[2] or 1), p[:, 1]], 1)
            c = c / metros + np.array(desl)
            if giro: c = c[:, ::-1]
            uv.append([tuple(t) for t in c])
        r = s._novo(); r.uv = uv; return r

    def uv_plano(s, u0=None, eixos=(0, 1), caixa_uv=(0, 0, 1, 1), vira_u=False, lim=None):
        """projeta a peça inteira num retângulo do espaço UV (caixa_uv = u0,v0,u1,v1; v=0 embaixo)"""
        a, b = eixos
        if lim is None: lo, hi = s.v.min(0), s.v.max(0); lim = (lo[a], lo[b], hi[a], hi[b])
        uu = (s.v[:, a] - lim[0]) / max(lim[2] - lim[0], 1e-9)
        vv = (s.v[:, b] - lim[1]) / max(lim[3] - lim[1], 1e-9)
        if vira_u: uu = 1 - uu
        uu = caixa_uv[0] + uu * (caixa_uv[2] - caixa_uv[0]); vv = caixa_uv[1] + vv * (caixa_uv[3] - caixa_uv[1])
        r = s._novo(); r.uv = [[(uu[i], vv[i]) for i in q] for q in s.f]; return r

    def uv_em(s, caixa_uv):
        """remapeia o UV 0..1 existente para um pedaço do atlas"""
        a, b, c, d = caixa_uv
        r = s._novo(); r.uv = [[(a + u * (c - a), b + v * (d - b)) for u, v in q] for q in s.uv]; return r

    def faces_onde(s, fn):
        """só as faces cujo centro passa em fn(centro, normal)"""
        idx = []
        for i, q in enumerate(s.f):
            p = s.v[list(q)]
            n = sum((np.cross(p[k], p[(k + 1) % len(q)]) for k in range(len(q))), np.zeros(3))
            n = n / (np.linalg.norm(n) + 1e-12)
            if fn(p.mean(0), n): idx.append(i)
        return s.pega(idx)

    def pega(s, idx):
        us = sorted({i for k in idx for i in s.f[k]}); mp = {a: b for b, a in enumerate(us)}
        r = Malha(s.v[us], [[mp[i] for i in s.f[k]] for k in idx], [s.m[k] for k in idx], None if s.uv is None else [s.uv[k] for k in idx], [s.ang[k] for k in idx])
        return r

    def pinta(s, fn, nome):
        """troca o material das faces em que fn(centro, normal) é verdade"""
        r = s._novo(); r.m = list(s.m)
        for i, q in enumerate(s.f):
            p = s.v[list(q)]
            n = sum((np.cross(p[k], p[(k + 1) % len(q)]) for k in range(len(q))), np.zeros(3))
            n = n / (np.linalg.norm(n) + 1e-12)
            if fn(p.mean(0), n): r.m[i] = nome
        return r


def junta(lista):
    lista = [x for x in lista if x is not None and len(x.f)]
    if not lista: return Malha(np.zeros((0, 3)), [])
    v, f, m, ang, uv, o = [], [], [], [], [], 0
    tem = any(x.uv is not None for x in lista)
    for x in lista:
        v.append(x.v)
        f += [tuple(i + o for i in q) for q in x.f] if o else x.f
        m += x.m; ang += x.ang
        if tem: uv += x.uv if x.uv is not None else [[(0.0, 0.0)] * len(q) for q in x.f]
        o += len(x.v)
    r = Malha.__new__(Malha)
    r.v = np.concatenate(v); r.f = f; r.m = m; r.ang = ang; r.uv = uv if tem else None
    return r


# ------------------------------------------------------------------ ponte com o Blender
def g2b(v): v = np.asarray(v, float).reshape(-1, 3); return np.stack([v[:, 0], -v[:, 2], v[:, 1]], 1)
def b2g(v): v = np.asarray(v, float).reshape(-1, 3); return np.stack([v[:, 0], v[:, 2], -v[:, 1]], 1)


def _para_mesh(ma, nome="t", conv=True, origem=(0, 0, 0)):
    me = bpy.data.meshes.new(nome)
    v = ma.v - np.array(origem, float)
    me.from_pydata((g2b(v) if conv else v).tolist(), [], ma.f)
    if ma.uv is not None:
        l = me.uv_layers.new(name="UVMap")
        l.data.foreach_set("uv", np.array([c for q in ma.uv for t in q for c in t], np.float32))
    nomes = []
    for x in ma.m:
        if x not in nomes: nomes.append(x)
    for x in nomes: me.materials.append(material(x or "liso|ff00ff|0.8|0|0"))
    if len(nomes) > 1: me.polygons.foreach_set("material_index", np.array([nomes.index(x) for x in ma.m], np.int32))
    return me, nomes


def _de_mesh(me, nomes=None, ang=40, conv=True):
    v = np.empty(len(me.vertices) * 3); me.vertices.foreach_get("co", v); v = v.reshape(-1, 3)
    f = [tuple(p.vertices) for p in me.polygons]
    uv = None
    if me.uv_layers:
        d = me.uv_layers.active.data
        uv = [[tuple(d[i].uv) for i in p.loop_indices] for p in me.polygons]
    m = [nomes[p.material_index] if nomes and p.material_index < len(nomes) else None for p in me.polygons]
    return Malha(b2g(v) if conv else v, f, m, uv, ang)


def modif(ma, *mods, ang=None):
    """aplica modificadores do Blender: modif(malha, ('SUBSURF', dict(levels=2, render_levels=2)), ...)"""
    me, nomes = _para_mesh(ma)
    ob = bpy.data.objects.new("t", me); bpy.context.scene.collection.objects.link(ob)
    extra = []
    for tipo, pr in mods:
        md = ob.modifiers.new(tipo, tipo)
        for k, val in pr.items():
            if isinstance(val, Malha):
                m2, _ = _para_mesh(val); o2 = bpy.data.objects.new("c", m2); bpy.context.scene.collection.objects.link(o2)
                extra += [o2]; val = o2
            setattr(md, k, val)
    dg = bpy.context.evaluated_depsgraph_get()
    ev = ob.evaluated_get(dg); m3 = ev.to_mesh()
    r = _de_mesh(m3, nomes, ang if ang is not None else (ma.ang[0] if ma.ang else 40))
    ev.to_mesh_clear()
    for o in [ob] + extra:
        d = o.data; bpy.data.objects.remove(o); bpy.data.meshes.remove(d)
    return r


def subsurf(ma, n=2, ang=180): return modif(ma, ("SUBSURF", dict(levels=n, render_levels=n)), ang=ang)
def dizima(ma, alvo, ang=None): return ma if ma.tris <= alvo else modif(ma, ("DECIMATE", dict(ratio=alvo / ma.tris)), ang=ang)
def corta(a, b, ang=None): return modif(a, ("BOOLEAN", dict(operation="DIFFERENCE", object=b, solver="EXACT")), ang=ang)
def une(a, b, ang=None): return modif(a, ("BOOLEAN", dict(operation="UNION", object=b, solver="EXACT")), ang=ang)
def cruza(a, b, ang=None): return modif(a, ("BOOLEAN", dict(operation="INTERSECT", object=b, solver="EXACT")), ang=ang)
def solda(ma, d=1e-5): return modif(ma, ("WELD", dict(merge_threshold=d)))
def engrossa(ma, esp, ang=None): return modif(ma, ("SOLIDIFY", dict(thickness=esp, offset=-1, use_quality_normals=True)), ang=ang)


def bisel(ma, b=0.004, s=2, ang=30):
    return modif(ma, ("BEVEL", dict(width=b, segments=s, limit_method="ANGLE", angle_limit=math.radians(ang), harden_normals=False, use_clamp_overlap=True)))


# ------------------------------------------------------------------ polígonos 2D
def area2(p): p = np.asarray(p, float); q = np.roll(p, -1, 0); return 0.5 * float(np.sum(p[:, 0] * q[:, 1] - q[:, 0] * p[:, 1]))
def ccw(p): p = np.asarray(p, float); return p if area2(p) > 0 else p[::-1]


def arred(pts, r=0.004, s=2, fecha=False):
    """arredonda os cantos de uma polilinha 2D ou 3D. Cada ponto pode trazer raio próprio como último valor extra (2D: x,y,r)."""
    P, R = [], []
    dim = min(len(p) for p in pts)
    for p in pts:
        P.append(np.array(p[:dim], float)); R.append(p[dim] if len(p) > dim else r)
    n = len(P); out = []
    for i in range(n):
        if (not fecha and i in (0, n - 1)) or R[i] <= 1e-9 or s < 1:
            out.append(P[i]); continue
        a, b, c = P[i - 1], P[i], P[(i + 1) % n]
        u, w = a - b, c - b; lu, lw = np.linalg.norm(u), np.linalg.norm(w)
        if lu < 1e-9 or lw < 1e-9: out.append(b); continue
        u, w = u / lu, w / lw
        co = float(np.clip(np.dot(u, w), -1, 1)); th = math.acos(co)
        if th > math.pi - 0.02: out.append(b); continue
        t = min(R[i] / math.tan(th / 2), lu * 0.499, lw * 0.499); rr = t * math.tan(th / 2)
        bi = (u + w) / np.linalg.norm(u + w); ce = b + bi * rr / math.sin(th / 2)
        p0, p1 = b + u * t - ce, b + w * t - ce
        tot = math.pi - th
        for k in range(s + 1):
            q = k / s
            out.append(ce + (math.sin((1 - q) * tot) * p0 + math.sin(q * tot) * p1) / math.sin(tot))
    return [tuple(p) for p in out]


def ret(w, h, r=0.0, s=3, x=0, y=0):
    p = [(x - w / 2, y - h / 2), (x + w / 2, y - h / 2), (x + w / 2, y + h / 2), (x - w / 2, y + h / 2)]
    return arred(p, r, s, True) if r > 0 else p


def circ(r, n=24, x=0, y=0, ini=0): return [(x + r * cos(ini + 360 * i / n), y + r * sen(ini + 360 * i / n)) for i in range(n)]
def elipse(a, b, n=24, x=0, y=0): return [(x + a * cos(360 * i / n), y + b * sen(360 * i / n)) for i in range(n)]
def espelha2(p, eixo="x"): return [(-a, b) if eixo == "x" else (a, -b) for a, b in p][::-1]


def recuo(p, d):
    """polígono CCW encolhido de d (mitra)"""
    p = np.asarray(p, float); a = p - np.roll(p, 1, 0); b = np.roll(p, -1, 0) - p
    a /= np.linalg.norm(a, axis=1, keepdims=True) + 1e-12; b /= np.linalg.norm(b, axis=1, keepdims=True) + 1e-12
    na = np.stack([-a[:, 1], a[:, 0]], 1); nb = np.stack([-b[:, 1], b[:, 0]], 1)
    den = np.maximum(1 + np.sum(na * nb, 1, keepdims=True), 0.35)
    return p + (na + nb) / den * d


# ------------------------------------------------------------------ geradores
@functools.lru_cache(maxsize=4096)
def _caixa(w, h, d, b, s):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co = Vector((v.co.x * w, v.co.y * h, v.co.z * d))
    b = min(b, w * 0.49, h * 0.49, d * 0.49)
    if b > 1e-6: bmesh.ops.bevel(bm, geom=list(bm.edges), offset=b, segments=s, profile=0.5, affect="EDGES", clamp_overlap=True)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.verts.index_update()
    r = Malha([tuple(v.co) for v in bm.verts], [[v.index for v in f.verts] for f in bm.faces], ang=50 if s < 3 else 40)
    bm.free(); return r


def caixa(w, h, d, b=0.004, s=2):
    """caixa centrada na origem, quinas com bevel de raio b e s segmentos"""
    return _caixa(float(w), float(h), float(d), float(b), int(s))._novo()


def caixa_em(x0, y0, z0, x1, y1, z1, b=0.004, s=2):
    """caixa pelos cantos"""
    return caixa(abs(x1 - x0), abs(y1 - y0), abs(z1 - z0), b, s).em((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)


def torno(perfil, n=32, ang=40, arco=360.0, ini=0.0, fecha=False, onda=None):
    """gira o perfil [(r, y)] em volta de Y. De baixo para cima = normal para fora. fecha: o perfil é um laço (anel).
    onda(theta_graus, r, y) -> (r, y) deforma por ângulo (caneluras, gomos)."""
    P = [(float(p[0]), float(p[1])) for p in perfil]
    volta = abs(arco - 360) < 1e-6; cols = n if volta else n + 1
    v, idx = [], []
    for r, y in P:
        if abs(r) < 1e-7 and onda is None:
            idx.append([len(v)] * cols); v.append((0, y, 0)); continue
        linha = []
        for i in range(cols):
            t = ini + arco * i / n; rr, yy = (r, y) if onda is None else onda(t, r, y)
            linha.append(len(v)); v.append((rr * sen(t), yy, rr * cos(t)))
        idx.append(linha)
    L = [0.0]
    for a, b in zip(P, P[1:]): L.append(L[-1] + math.hypot(b[0] - a[0], b[1] - a[1]))
    tot = L[-1] or 1; f, uv = [], []
    pares = list(zip(range(len(P) - 1), range(1, len(P))))
    if fecha: pares.append((len(P) - 1, 0))
    for a, b in pares:
        for i in range(n):
            j = (i + 1) % cols
            q = [idx[a][i], idx[a][j], idx[b][j], idx[b][i]]
            va, vb = L[a] / tot, (L[b] / tot if b else 1.0)
            t = [(i / n, va), ((i + 1) / n, va), ((i + 1) / n, vb), (i / n, vb)]
            qq, tt = [], []
            for k in range(4):
                if q[k] not in qq: qq.append(q[k]); tt.append(t[k])
            if len(qq) >= 3: f.append(qq); uv.append(tt)
    return Malha(v, f, None, uv, ang)


def cil(r, h, b=0.003, n=24, s=2, r2=None, ang=40):
    """cilindro (ou cone) centrado, eixo Y"""
    r2 = r if r2 is None else r2
    p = [(0, -h / 2), (r, -h / 2), (r2, h / 2), (0, h / 2)]
    return torno(arred(p, min(b, h * 0.45, max(min(r, r2), 1e-5) * 0.9), s) if b > 0 else p, n, ang)


def anel(r, sec, n=48, m=10, ang=180):
    """toro: raio r, seção sec (raio), deitado em XZ"""
    return torno([(r + sec * cos(-90 + 360 * i / m), sec * sen(-90 + 360 * i / m)) for i in range(m)], n, ang, fecha=True)


def esfera(r, n=24, m=12, ang=180):
    r = (r, r, r) if np.isscalar(r) else r
    return torno([(sen(180 * i / m), -cos(180 * i / m)) for i in range(m + 1)], n, ang).esc(*r)


def rosto(poly, z=0.0):
    """face plana de um polígono XY, normal +Z"""
    p = ccw(poly); return Malha([(a, b, z) for a, b in p], [list(range(len(p)))])


def extr(poly, prof, b=0.0, s=2, furos=(), ang=40):
    """polígono em XY extrudado em Z (centrado), com bevel nas duas bordas e furos opcionais"""
    poly = [(q[0], q[1]) for q in poly]      # arred() devolve (x, y, r): aqui só o 2D
    cont = [ccw(poly)] + [ccw([(q[0], q[1]) for q in q_])[::-1] for q_ in furos]
    aneis = []
    if b > 1e-7:
        for k in range(s + 1): a = 90 * k / s; aneis.append((b * (1 - sen(a)), prof / 2 - b * (1 - cos(a))))
        aneis += [(i, -z) for i, z in aneis[::-1]]
    else: aneis = [(0, prof / 2), (0, -prof / 2)]
    v, f, first, last = [], [], [], []
    for c in cont:
        n = len(c); ids = []
        for ins, z in aneis:
            q = recuo(c, ins) if ins > 1e-9 else c
            ids.append(list(range(len(v), len(v) + n))); v += [(x, y, z) for x, y in q]
        for a, bb in zip(ids, ids[1:]):
            for i in range(n):
                j = (i + 1) % n; f.append([a[j], a[i], bb[i], bb[j]])
        first.append(ids[0]); last.append(ids[-1])
    if not furos:
        f += [first[0], last[0][::-1]]
    else:
        tr = tessellate_polygon([[Vector((v[i][0], v[i][1], 0)) for i in ids] for ids in first])
        plano = [i for ids in first for i in ids]; atras = [i for ids in last for i in ids]
        for t in tr:
            a = [plano[i] for i in t]; ar = area2([v[i][:2] for i in a])
            if abs(ar) < 1e-12: continue
            if ar < 0: t = t[::-1]
            f.append([plano[i] for i in t]); f.append([atras[i] for i in t][::-1])
    return Malha(v, f, ang=ang)


def _quadros(P, fecha, lado):
    n = len(P); T = np.empty_like(P)
    for i in range(n):
        a = P[i - 1] if (i > 0 or fecha) else P[i]; b = P[(i + 1) % n] if (i < n - 1 or fecha) else P[i]
        u, w = P[i] - a, b - P[i]
        u = u / (np.linalg.norm(u) + 1e-12) if np.linalg.norm(u) > 1e-12 else 0; w = w / (np.linalg.norm(w) + 1e-12) if np.linalg.norm(w) > 1e-12 else 0
        t = u + w; T[i] = t / (np.linalg.norm(t) + 1e-12)
    X = np.empty_like(P)
    if lado is not None:
        for i in range(n):
            x = np.array(lado, float); x = x - T[i] * np.dot(x, T[i]); X[i] = x / (np.linalg.norm(x) + 1e-12)
    else:
        c = np.array([0, 1.0, 0]) if abs(T[0][1]) < 0.9 else np.array([1.0, 0, 0])
        x = np.cross(c, T[0]); X[0] = x / np.linalg.norm(x)
        for i in range(1, n):
            x = X[i - 1] - T[i] * np.dot(X[i - 1], T[i]); X[i] = x / (np.linalg.norm(x) + 1e-12)
        if fecha:
            x = X[-1] - T[0] * np.dot(X[-1], T[0]); x /= np.linalg.norm(x)
            a = math.atan2(np.dot(np.cross(X[0], x), T[0]), np.dot(X[0], x))
            for i in range(n):
                k = -a * i / n; X[i] = X[i] * math.cos(k) + np.cross(T[i], X[i]) * math.sin(k)
    return T, X, np.cross(T, X)


def varre(perfil, pts, fecha=False, lado=None, tampa=True, escala=None, giro=None, mitra=False, ang=40):
    """varre um perfil fechado 2D (a: lado, b: 'cima') por um caminho 3D. lado fixa a direção lateral (sem torção)."""
    P = np.array([p[:3] for p in pts], float); perfil = ccw(perfil); m = len(perfil); n = len(P)
    T, X, Y = _quadros(P, fecha, lado)
    v, L = [], [0.0]
    for i in range(n):
        e = 1.0 if escala is None else (escala(i / max(n - 1, 1)) if callable(escala) else escala[i])
        ex, ey = (e, e) if np.isscalar(e) else e
        a = perfil[:, 0] * ex; b = perfil[:, 1] * ey
        if giro is not None:
            g = giro(i / max(n - 1, 1)) if callable(giro) else giro
            a, b = a * cos(g) - b * sen(g), a * sen(g) + b * cos(g)
        if mitra and (fecha or 0 < i < n - 1):
            u = P[i] - P[i - 1]; u = u / np.linalg.norm(u); w = P[(i + 1) % n] - P[i]; w = w / np.linalg.norm(w)
            c = max(math.sqrt(max((1 + np.dot(u, w)) / 2, 0)), 0.3)
            bi = w - u; nb = np.linalg.norm(bi)
            if nb > 1e-6:
                bi /= nb; q = a[:, None] * X[i] + b[:, None] * Y[i]; q += np.outer(q @ bi, bi) * (1 / c - 1)
                v.append(P[i] + q)
                if i: L.append(L[-1] + np.linalg.norm(P[i] - P[i - 1]))
                continue
        v.append(P[i] + a[:, None] * X[i] + b[:, None] * Y[i])
        if i: L.append(L[-1] + np.linalg.norm(P[i] - P[i - 1]))
    v = np.concatenate(v); f, uv = [], []
    pm = np.concatenate([[0], np.cumsum(np.linalg.norm(np.roll(perfil, -1, 0) - perfil, axis=1))])
    for i in range(n if fecha else n - 1):
        j = (i + 1) % n; lb = L[j] if j else L[-1] + np.linalg.norm(P[0] - P[-1])
        for k in range(m):
            o = (k + 1) % m
            f.append([i * m + k, i * m + o, j * m + o, j * m + k]); uv.append([(pm[k], L[i]), (pm[k + 1], L[i]), (pm[k + 1], lb), (pm[k], lb)])
    if tampa and not fecha:
        f.append(list(range(m))[::-1]); uv.append([tuple(perfil[k]) for k in range(m)][::-1])
        f.append([(n - 1) * m + k for k in range(m)]); uv.append([tuple(perfil[k]) for k in range(m)])
    return Malha(v, f, None, uv, ang)


def tubo(pts, r, n=10, fecha=False, tampa=True, ang=60, lado=None):
    """cano redondo; r escalar ou lista por ponto"""
    e = None if np.isscalar(r) else list(r)
    return varre(circ(r if np.isscalar(r) else 1.0, n), pts, fecha, lado, tampa, e, ang=ang)


def cano(pts, r, dobra=0.05, s=5, n=10, fecha=False, tampa=True): return tubo(arred(pts, dobra, s, fecha), r, n, fecha, tampa)
def barra(a, b, r, n=10): return tubo([a, b], r, n)


def ripa(a, b, w, e, cima=(0, 1, 0), bis=0.003, s=2):
    """peça de seção w x e do ponto a ao b"""
    L = float(np.linalg.norm(np.array(b, float) - np.array(a, float)))
    return caixa(w, L, e, bis, s).em(0, L / 2, 0).ate(a, b, cima)


def curva(pts, passos=8, fecha=False):
    """Catmull-Rom pelos pontos"""
    P = [np.array(p, float) for p in pts]; n = len(P); out = []
    for i in range(n if fecha else n - 1):
        p0 = P[i - 1] if (i > 0 or fecha) else 2 * P[0] - P[1]; p1 = P[i]; p2 = P[(i + 1) % n]
        p3 = P[(i + 2) % n] if (i + 2 < n or fecha) else 2 * P[-1] - P[-2]
        for k in range(passos):
            t = k / passos
            out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3))
    if not fecha: out.append(P[-1])
    return [tuple(p) for p in out]


def bezier(a, b, c, d, n=12):
    a, b, c, d = [np.array(x, float) for x in (a, b, c, d)]
    return [tuple((1 - t) ** 3 * a + 3 * (1 - t) ** 2 * t * b + 3 * (1 - t) * t * t * c + t ** 3 * d) for t in np.linspace(0, 1, n + 1)]


def superficie(fn, nu, nv, esp=0.0, fecha_u=False, fecha_v=False, ang=180, vira=False):
    """superfície paramétrica fn(U, V) -> array [...,3], U,V em 0..1. esp > 0 dá espessura (para trás da normal) e fecha a borda."""
    u = np.linspace(0, 1, nu + 1); v = np.linspace(0, 1, nv + 1)
    if fecha_u: u = u[:-1]
    if fecha_v: v = v[:-1]
    U, V = np.meshgrid(u, v, indexing="ij"); P = np.asarray(fn(U, V), float); a, b = U.shape
    if P.shape[0] == 3 and P.shape[-1] != 3: P = np.moveaxis(P, 0, -1)
    ix = np.arange(a * b).reshape(a, b); f, uv = [], []
    for i in range(nu):
        for j in range(nv):
            i2, j2 = (i + 1) % a, (j + 1) % b
            q = [ix[i, j], ix[i2, j], ix[i2, j2], ix[i, j2]]; t = [(i / nu, j / nv), ((i + 1) / nu, j / nv), ((i + 1) / nu, (j + 1) / nv), (i / nu, (j + 1) / nv)]
            f.append(q); uv.append(t)
    r = Malha(P.reshape(-1, 3), f, None, uv, ang)
    if vira: r = r.vira()
    if esp <= 0: return r
    N = normais(r); r2 = Malha(r.v - N * esp, r.f, None, r.uv, ang).vira()
    d = Malha(np.concatenate([r.v, r2.v]), r.f + [tuple(i + len(r.v) for i in q) for q in r2.f], None, r.uv + r2.uv, ang)
    arest = {}
    for q in r.f:
        for k in range(len(q)):
            e = (q[k], q[(k + 1) % len(q)]); arest[e] = 1
    o = len(r.v)
    for (p, q) in list(arest):
        if (q, p) not in arest:
            d.f.append((q, p, p + o, q + o)); d.uv.append([(0, 0)] * 4); d.m.append(None); d.ang.append(40)
    return d


def normais(ma):
    N = np.zeros_like(ma.v)
    for q in ma.f:
        p = ma.v[list(q)]; n = np.zeros(3)
        for k in range(len(q)): n += np.cross(p[k], p[(k + 1) % len(q)])
        for i in q: N[i] += n
    return N / (np.linalg.norm(N, axis=1, keepdims=True) + 1e-15)


def loft(secoes, tampa=True, fecha=False, ang=180):
    """liga seções (listas de pontos 3D com a mesma contagem, laço fechado) numa casca"""
    S = [np.array(s, float) for s in secoes]; m = len(S[0]); f = []
    n = len(S)
    for i in range(n if fecha else n - 1):
        j = (i + 1) % n
        for k in range(m): o = (k + 1) % m; f.append([i * m + k, i * m + o, j * m + o, j * m + k])
    if tampa and not fecha: f += [list(range(m))[::-1], [(n - 1) * m + k for k in range(m)]]
    r = Malha(np.concatenate(S), f, ang=ang)
    return r if volume(r) >= 0 else r.vira()


def volume(ma):
    t = 0.0
    for q in ma.f:
        p = ma.v[list(q)]
        for k in range(1, len(q) - 1): t += float(np.dot(p[0], np.cross(p[k], p[k + 1])))
    return t / 6


def almofada(w, h, d, r=0.03, gomo=0.35, nx=10, nz=8, ny=2, ang=180):
    """almofada: caixa com cantos arredondados que estufa no meio (h é a altura no centro)"""
    n = 2 * (nx + nz)
    def lado(a): return np.sign(a) * (1 - (1 - abs(a)) ** 2.2)
    secs = []
    perf = [(0.0, 0.93, -0.5), (0.0, 1.0, -0.22), (0.0, 1.0, 0.22), (0.0, 0.93, 0.5)]
    cont = arred(ret(w, d), r, 4, True)
    base = np.array(cont)
    v, f = [], []; m = len(base); an = []
    e0 = 1 - gomo
    for esc_, yy in [(0.965, -0.5 * e0), (0.99, -0.40 * e0), (1.0, -0.18 * e0), (1.0, 0.18 * e0), (0.99, 0.40 * e0), (0.965, 0.5 * e0)]:
        an.append(len(v)); q = recuo(ccw(base), (1 - esc_) * min(w, d)); v += [(x, yy * h, -z) for x, z in q]
    for a, b in zip(an, an[1:]):
        for i in range(m): j = (i + 1) % m; f.append([a + i, a + j, b + j, b + i])
    topo = [an[-1] + i for i in range(m)]; fundo = [an[0] + i for i in range(m)]
    for ids, sg in ((topo, 1), (fundo, -1)):
        prev = ids
        for k in range(1, 5):
            t = k / 5; at = []
            for i in ids:
                x, y, z = v[i]; at.append(len(v)); v.append((x * (1 - t), y + sg * h * gomo * 0.5 * math.sin(t * math.pi / 2), z * (1 - t)))
            for i in range(m):
                j = (i + 1) % m; q = [prev[i], prev[j], at[j], at[i]]; f.append(q if sg > 0 else q[::-1])
            prev = at
        c = len(v); v.append((0, v[ids[0]][1] + sg * h * gomo * 0.5, 0))
        for i in range(m):
            j = (i + 1) % m; q = [prev[i], prev[j], c]; f.append(q if sg > 0 else q[::-1])
    r = Malha(v, f, ang=ang)
    return r if volume(r) > 0 else r.vira()


_fontes = {}


def texto(t, alt=0.1, prof=0.004, fonte="oswald", b=0.0, alin="C", res=2, larg=None):
    """letras em relevo no plano XY, de frente para +Z, centradas em altura; alt = altura da maiúscula"""
    cam = FONTES.get(fonte, fonte)
    if cam not in _fontes:
        _fontes[cam] = bpy.data.fonts.load(cam)
    def faz(s, ext):
        cu = bpy.data.curves.new("tx", "FONT"); cu.body = s; cu.font = _fontes[cam]; cu.size = 1.0; cu.resolution_u = res
        cu.extrude = ext; cu.bevel_depth = 0; cu.align_x = {"C": "CENTER", "E": "LEFT", "D": "RIGHT"}[alin]
        ob = bpy.data.objects.new("tx", cu); bpy.context.scene.collection.objects.link(ob)
        dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
        r = _de_mesh(me, None, 30, conv=False); bpy.data.objects.remove(ob); bpy.data.curves.remove(cu); bpy.data.meshes.remove(me)
        return r
    ref = faz("H", 0.0).tam[1]; e = alt / ref
    r = faz(t, prof / 2 / e)
    r = r.esc(e).em(0, -alt / 2, 0)
    if larg and r.tam[0] > larg: r = r.esc(larg / r.tam[0], 1, 1)
    r.uv = None
    return r


def encurva(ma, raio, eixo="y"):
    """enrola em volta do eixo Y uma peça que está no plano XY olhando para +Z (letreiro em volta de sino, rótulo em lata)"""
    def fn(v):
        a = v[:, 0] / raio; r = raio + v[:, 2]
        return np.stack([np.sin(a) * r, v[:, 1], np.cos(a) * r], 1)
    return ma.deforma(fn)


def encurva_perfil(ma, ys, rs, ang0=0.0, rref=None):
    """assenta uma peça do plano XY (y absoluto) sobre uma superfície de revolução raio(y)"""
    ym = float((ma.v[:, 1].min() + ma.v[:, 1].max()) / 2); rr = rref or float(np.interp(ym, ys, rs))
    def fn(v):
        a = v[:, 0] / rr + math.radians(ang0); r = np.interp(v[:, 1], ys, rs) + v[:, 2]
        return np.stack([np.sin(a) * r, v[:, 1], np.cos(a) * r], 1)
    return ma.deforma(fn)


def disco(r, n=24, aneis=1):
    """disco no plano XY olhando para +Z (com anéis internos, para poder curvar)"""
    v = [(0, 0, 0)]; f = []
    for k in range(1, aneis + 1):
        o = len(v); v += [(r * k / aneis * cos(360 * i / n), r * k / aneis * sen(360 * i / n), 0) for i in range(n)]
        for i in range(n):
            j = (i + 1) % n
            f.append([0, o + i, o + j] if k == 1 else [o - n + i, o + i, o + j, o - n + j])
    return Malha(v, f, ang=180)


def pau(a, b, w, e, m=0.5, cima=(0, 1, 0), bis=0.004, s=2, sem=[0]):
    """ripa com UV ao longo da fibra (V = comprimento), deslocado a cada chamada, para textura própria de madeira"""
    sem[0] += 1; L = float(np.linalg.norm(np.array(b, float) - np.array(a, float)))
    return caixa(w, L, e, bis, s).em(0, L / 2, 0).uv_caixa(m, desl=(sem[0] * 0.37 % 1, sem[0] * 0.61 % 1)).ate(a, b, cima)


def parafuso(r=0.006, h=0.004, n=6, fenda=False):
    """cabeça de parafuso no plano XZ, topo em +Y"""
    if n == 6: return torno(arred([(r, 0), (r, h * 0.75), (r * 0.8, h), (0, h)], 0, 0), 6, 30)
    return torno([(r, 0), (r * 0.92, h * 0.55), (r * 0.6, h * 0.92), (0, h)], n, 60)


def corrente(pts, elo=0.03, r=0.004, n=5):
    """elos alternados ao longo de um caminho"""
    P = [np.array(p, float) for p in pts]; L = [0]
    for a, b in zip(P, P[1:]): L.append(L[-1] + np.linalg.norm(b - a))
    q = max(1, int(L[-1] / (elo * 0.72))); out = []
    e = tubo([(0.32 * elo * c, 0.5 * elo * s, 0) if False else (0.30 * elo * cos(a), (0.22 * elo * (1 if sen(a) > 0 else -1) + 0.28 * elo * sen(a)), 0) for a in range(0, 360, 45) for c, s in [(0, 0)]], r, n, fecha=True)
    for i in range(q):
        d = (i + 0.5) / q * L[-1]; k = max(j for j in range(len(L) - 1) if L[j] <= d) if d > 0 else 0
        t = (d - L[k]) / (L[k + 1] - L[k]); c = P[k] + (P[k + 1] - P[k]) * t; dd = (P[k + 1] - P[k]) / np.linalg.norm(P[k + 1] - P[k])
        out.append(e.ry(90 * (i % 2)).ate(c, c + dd))
    return junta(out)


def mola(r, h, voltas, fio, n=8, passo=12, tampa=True):
    k = int(voltas * passo)
    return tubo([(r * sen(360 * i / passo), h * i / k, r * cos(360 * i / passo)) for i in range(k + 1)], fio, n, tampa=tampa)


def engrenagem(r, dentes, esp, alt_dente=None, furo=0.02, raios=5, aro=None, b=0.002, cubo=None):
    """engrenagem no plano XY (eixo Z) com raios vazados"""
    ad = alt_dente or 2.0 * r / dentes * 1.0; ri = r - ad * 0.55; re = r + ad * 0.45; p = []
    for i in range(dentes):
        a = 360 * i / dentes; g = 360 / dentes
        for da, rr in ((-0.27, ri), (-0.13, re), (0.13, re), (0.27, ri)): p.append((rr * cos(a + da * g), rr * sen(a + da * g)))
    aro = aro or r * 0.14; furos = [circ(furo, 16)]
    cb = cubo or max(furo * 2.2, r * 0.2)
    if raios:
        re2 = ri - aro; ri2 = cb
        for i in range(raios):
            g = 360 / raios; a0 = i * g; me_ = g * 0.5 - math.degrees(aro * 0.42 / re2); mi = g * 0.5 - math.degrees(aro * 0.42 / ri2)
            q = [(re2 * cos(a0 + t), re2 * sen(a0 + t)) for t in np.linspace(-me_, me_, 7)] + [(ri2 * cos(a0 + t), ri2 * sen(a0 + t)) for t in np.linspace(mi, -mi, 4)]
            furos.append(arred(q, r * 0.02, 1, True))
    g = extr(p, esp, b, 1, furos)
    return g + junta([torno(arred([(furo, 0), (cb * 0.8, 0), (cb * 0.8, esp * 0.45), (furo, esp * 0.45)], b, 1), 20).rx(90).em(0, 0, esp / 2)]).par("z")


# ------------------------------------------------------------------ escultura por campo de distância (mistura suave)
class Barro:
    """massa orgânica: some elipsoides e cápsulas com mistura suave; vira malha pelo OpenVDB"""
    def __init__(s, lo, hi, voxel):
        s.h = voxel; s.lo = np.array(lo, float); s.n = np.ceil((np.array(hi, float) - s.lo) / voxel).astype(int) + 1
        s.d = np.full(s.n, 1e3, np.float32)

    def _jan(s, a, b, marg):
        i0 = np.maximum(np.floor((np.minimum(a, b) - marg - s.lo) / s.h).astype(int), 0); i1 = np.minimum(np.ceil((np.maximum(a, b) + marg - s.lo) / s.h).astype(int) + 1, s.n)
        if np.any(i1 <= i0): return None, None
        sl = tuple(slice(x, y) for x, y in zip(i0, i1))
        g = np.stack(np.meshgrid(*[s.lo[k] + np.arange(i0[k], i1[k]) * s.h for k in range(3)], indexing="ij"), -1)
        return sl, g

    def _op(s, sl, d, k, op):
        a = s.d[sl]
        if op == "u":
            h = np.clip(0.5 + 0.5 * (a - d) / k, 0, 1); s.d[sl] = a * (1 - h) + d * h - k * h * (1 - h)
        elif op == "s":
            h = np.clip(0.5 - 0.5 * (a + d) / k, 0, 1); s.d[sl] = a * (1 - h) - d * h + k * h * (1 - h)

    def elipse(s, c, r, k=0.02, op="u", rot=None):
        c, r = np.array(c, float), np.array(r, float); R = r.max()
        sl, g = s._jan(c - R, c + R, k * 2 + s.h * 4)
        if sl is None: return s
        p = g - c
        if rot is not None: p = p @ np.asarray(rot, float)
        k0 = np.linalg.norm(p / r, axis=-1); k1 = np.linalg.norm(p / (r * r), axis=-1)
        s._op(sl, (k0 * (k0 - 1) / np.maximum(k1, 1e-9)).astype(np.float32), max(k, 1e-5), op); return s

    def capsula(s, a, b, ra, rb=None, k=0.02, op="u", achata=None):
        a, b = np.array(a, float), np.array(b, float); rb = ra if rb is None else rb; R = max(ra, rb)
        sl, g = s._jan(np.minimum(a, b) - R, np.maximum(a, b) + R, k * 2 + s.h * 4)
        if sl is None: return s
        ab = b - a; t = np.clip(((g - a) @ ab) / (ab @ ab), 0, 1); p = g - (a + t[..., None] * ab)
        if achata is not None: p = p / np.array(achata, float)
        s._op(sl, (np.linalg.norm(p, axis=-1) - (ra + (rb - ra) * t)).astype(np.float32), max(k, 1e-5), op); return s

    def linha(s, pts, raios, k=0.02, op="u", achata=None):
        for i in range(len(pts) - 1): s.capsula(pts[i], pts[i + 1], raios[i], raios[i + 1], k, op, achata)
        return s

    def malha(s, alvo=None, ang=180, adapt=0.0):
        import openvdb as vdb
        g = vdb.FloatGrid(1e3); g.copyFromArray(s.d.astype(np.float32)); p, t, q = g.convertToPolygons(isovalue=0.0, adaptivity=adapt)
        v = np.asarray(p, float) * s.h + s.lo
        r = Malha(v, [tuple(x) for x in np.asarray(q)] + [tuple(x) for x in np.asarray(t)], ang=ang)
        if volume(r) < 0: r = r.vira()
        return dizima(r, alvo, ang) if alvo else r


# ------------------------------------------------------------------ materiais
INOX, INOX_SUJO = "liso|b9bec2|0.3|0.7|0", "ph|plastered_wall_04|0.5|ffffff|0.4|0.6"
CROMO, LATAO, OURO = "liso|d5d8da|0.2|0.75|0", "liso|b8893a|0.3|0.75|0", "liso|c79a45|0.28|0.85|0"
FERRO, PRETO, BORRACHA = "liso|3a3c3e|0.55|0.6|0", "liso|17181a|0.5|0|0", "liso|1b1b1c|0.85|0|0"
BRANCO = "liso|e8e4da|0.4|0|0"


def _lin(h):
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c] + [int(h[6:8], 16) / 255 if len(h) >= 8 else 1.0]


TEXS = {}


def textura(nome, arq=None, rug=0.8, metal=0.0, brilho=0.0, normal=None, alfa=False, cor=None, dupla=False):
    """registra um material de nome comum com imagem própria (gerada por modB_tex.py) embutida no .glb"""
    TEXS[nome] = dict(arq=arq, rug=rug, metal=metal, brilho=brilho, normal=normal, alfa=alfa, cor=cor, dupla=dupla)
    return nome


def _imagem(arq):
    cam = TEXDIR + arq
    if not os.path.exists(cam) or os.environ.get("MODB_REFAZ_TEX"):
        amb = {k: v for k, v in os.environ.items() if not k.startswith("PYTHON")}
        subprocess.run([PY312, os.path.join(AQUI, "modB_tex.py"), TEXDIR, arq], check=True, env=amb)
    im = bpy.data.images.get(arq) or bpy.data.images.load(cam)
    return im


def material(nome):
    mt = bpy.data.materials.get(nome)
    if mt: return mt
    mt = bpy.data.materials.new(nome)
    if mt.node_tree is None: mt.use_nodes = True
    nt = mt.node_tree; bs = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    if "|" in nome:
        p = nome.split("|"); h = p[3] if p[0] in ("ph", "phn") and len(p) > 3 else p[1]
        if p[0] in ("ph", "phn") and len(p) <= 3: h = "ffffff"
        c = _lin(h if len(h) >= 6 else "ffffff"); bs.inputs["Base Color"].default_value = c
        r = {"ph": 4, "phn": 4, "liso": 2}.get(p[0]); bs.inputs["Roughness"].default_value = float(p[r]) if r and len(p) > r and p[r] else 0.5
        bs.inputs["Metallic"].default_value = float(p[r + 1]) if r and len(p) > r + 1 and p[r + 1] else 0.0
        return mt
    t = TEXS.get(nome, {})
    bs.inputs["Roughness"].default_value = t.get("rug", 0.8); bs.inputs["Metallic"].default_value = t.get("metal", 0.0)
    if t.get("cor"): bs.inputs["Base Color"].default_value = _lin(t["cor"])
    if t.get("dupla") is False or not t: mt.use_backface_culling = True
    if t.get("arq"):
        im = nt.nodes.new("ShaderNodeTexImage"); im.image = _imagem(t["arq"]); nt.links.new(im.outputs["Color"], bs.inputs["Base Color"])
        if t.get("alfa"): nt.links.new(im.outputs["Alpha"], bs.inputs["Alpha"])
        if t.get("brilho"):
            nt.links.new(im.outputs["Color"], bs.inputs["Emission Color"]); bs.inputs["Emission Strength"].default_value = t["brilho"]
    if t.get("normal"):
        im = nt.nodes.new("ShaderNodeTexImage"); im.image = _imagem(t["normal"]); im.image.colorspace_settings.name = "Non-Color"
        nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(im.outputs["Color"], nm.inputs["Color"]); nt.links.new(nm.outputs["Normal"], bs.inputs["Normal"])
    return mt


# ------------------------------------------------------------------ Modelo
class Grupo:
    def __init__(s, nome, origem, pai): s.nome, s.origem, s.pai, s.p = nome, None if origem is None else tuple(float(x) for x in origem), pai, []
    def add(s, ma, mat=None):
        if ma is None: return s
        if isinstance(ma, (list, tuple)): ma = junta(ma)
        s.p.append(ma.mat(mat) if mat else ma); return s


class Modelo:
    def __init__(s, nome): s.nome = nome; s.g = {}; s.wn = True
    def obj(s, nome=None, origem=None, pai=None):
        nome = nome or s.nome
        if nome not in s.g: s.g[nome] = Grupo(nome, origem, pai)
        return s.g[nome]

    def caixa(s): v = np.concatenate([p.v for g in s.g.values() for p in g.p]); return v.min(0), v.max(0)

    def salvar(s, centrar=True, max_tris=0):
        bpy.ops.wm.read_factory_settings(use_empty=True); _fontes.clear()
        lo, hi = s.caixa(); d = np.array([-(lo[0] + hi[0]) / 2, -lo[1], -(lo[2] + hi[2]) / 2]) if centrar is True else np.array(centrar or (0, 0, 0), float)
        obs = {}; tot = 0
        for g in s.g.values():
            ma = junta(g.p); ma = ma._novo(ma.v + d); org = np.zeros(3) if g.origem is None else np.array(g.origem) + d; tot += ma.tris
            if all("|" in (x or "|") for x in ma.m): ma.uv = None
            me, _ = _para_mesh(ma, g.nome, True, org)
            bm = bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table()
            for f in bm.faces: f.smooth = True
            for e in bm.edges:
                if len(e.link_faces) == 2:
                    a, b = e.link_faces
                    if math.degrees(a.normal.angle(b.normal, 0.0)) > min(ma.ang[a.index], ma.ang[b.index]): e.smooth = False
            bm.to_mesh(me); bm.free()
            ob = bpy.data.objects.new(g.nome, me); bpy.context.scene.collection.objects.link(ob)
            if s.wn:
                w = ob.modifiers.new("WN", "WEIGHTED_NORMAL"); w.keep_sharp = True; w.weight = 50; w.mode = "FACE_AREA"
            ob.location = g2b([org])[0]; obs[g.nome] = (ob, g, org)
        for ob, g, org in obs.values():
            if g.pai: pa, _, po = obs[g.pai]; ob.parent = pa; ob.location = g2b([org - po])[0]
        bpy.context.view_layer.update()
        os.makedirs(SAIDA, exist_ok=True)
        bpy.ops.export_scene.gltf(filepath=SAIDA + s.nome + ".glb", export_format="GLB", export_yup=True, export_apply=True, export_animations=False,
                                  export_image_format="AUTO", export_cameras=False, export_lights=False, export_extras=False)
        lo2, hi2 = lo + d, hi + d
        print("MODB %-26s %.2f x %.2f x %.2f m  tris=%d%s  objs=%s" % (s.nome, *(hi - lo), tot, "  ESTOUROU %d" % max_tris if max_tris and tot > max_tris else "", ",".join(s.g)))


def rodar(nomes):
    feitos = 0
    for n in nomes:
        fn, mx, k = MODELOS[n]
        m = Modelo(n); r = fn(m); m.salvar(centrar=k.get("centrar", True) if r is None else r, max_tris=mx); feitos += 1
    print("MODB feitos", feitos)
