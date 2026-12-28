# -*- coding: utf-8 -*-
"""Biblioteca de modelagem dos objetos da Fita 02 (itens, flores, creche, parquinho, praia).

Tudo é escrito no espaço do Godot: metros, Y para cima, frente em +Z. `construir()` passa para o Blender,
calcula as normais (quina viva só acima do ângulo da peça, face grande continua plana), assenta a base em y=0,
centra em XZ e exporta o .glb.

Materiais são texto: as receitas do jogo ("ph|...", "liso|...", "vidro|...") ou um material próprio criado com
`mt()` (textura embutida). As texturas próprias vêm de modA_tex.py e são geradas na hora se faltarem.
"""
import bpy, bmesh, json, math, os, struct, subprocess, sys
import numpy as np
from mathutils import Matrix, Vector
from mathutils.geometry import delaunay_2d_cdt

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(AQUI)))
SAIDA = os.path.join(RAIZ, "assets", "fita02", "mod")
PH = os.path.join(RAIZ, "assets", "fita02", "ph", "tex")
FONTES = os.path.join(RAIZ, "assets", "fonts")
RASCUNHO = os.environ.get("MODA_RASCUNHO", "C:/dm-work/f02/ajud/modA")
TEX = os.path.join(RASCUNHO, "tex")
PY = os.environ.get("MODA_PY", "C:/Python312/python.exe")
os.makedirs(TEX, exist_ok=True)
os.makedirs(SAIDA, exist_ok=True)
PI = math.pi
TAU = 2 * math.pi


# ------------------------------------------------------------------ cor e material
def _lin(c):
    c = np.asarray(c, float)
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def _srgb(c):
    c = np.clip(np.asarray(c, float), 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def cor(h, a=1.0):
    """'rrggbb' -> RGBA linear"""
    h = h.strip("#")
    r = _lin([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
    return np.array([r[0], r[1], r[2], a if len(h) < 8 else int(h[6:8], 16) / 255])


def hexa(lin):
    return "%02x%02x%02x" % tuple(int(round(v * 255)) for v in _srgb(lin[:3]))


def misto(a, b, t):
    return hexa(cor(a) * (1 - t) + cor(b) * t)


_medias_arq = os.path.join(RASCUNHO, "medias.json")
_medias = json.load(open(_medias_arq)) if os.path.exists(_medias_arq) else {}


def _media(tex):
    if tex not in _medias:
        im = bpy.data.images.load(os.path.join(PH, tex + "_diff.jpg"))
        px = np.empty(im.size[0] * im.size[1] * 4, np.float32)
        im.pixels.foreach_get(px)
        _medias[tex] = [float(x) for x in _lin(px.reshape(-1, 4)[::7, :3]).mean(0)]
        bpy.data.images.remove(im)
        json.dump(_medias, open(_medias_arq, "w"))
    return np.array(_medias[tex])


def ph(tex, metros, alvo=None, rug=1.0, metal=0.0, tinta=None):
    """Receita PBR compartilhada. alvo = cor média que a peça deve ter (a tinta é calculada); tinta = multiplicador cru."""
    t = tinta or ("ffffff" if alvo is None else hexa(np.clip(cor(alvo)[:3] / np.maximum(_media(tex), 1e-4), 0, 1)))
    return "ph|%s|%g|%s|%g|%g" % (tex, metros, t, rug, metal)


def liso(h, rug=0.6, metal=0.0, brilho=0.0):
    return "liso|%s|%g|%g|%g" % (h, rug, metal, brilho)


def vidro(h):
    return "vidro|" + h


_mt = {}


def mt(nome, img=None, tinta="ffffff", rug=0.6, metal=0.0, nor=None, orm=None, emis=0.0, emis_img=None, alfa="", corte=0.4,
       dupla=False, metros=None, forca=1.0):
    """Material próprio. img/nor/orm = nomes de textura de modA_tex. alfa: ''|'mask'|'blend'. metros = UV em caixa."""
    _mt[nome] = dict(img=img, tinta=tinta, rug=rug, metal=metal, nor=nor, orm=orm, emis=emis, emis_img=emis_img, alfa=alfa,
                     corte=corte, dupla=dupla, metros=metros, forca=forca)
    return nome


def plastico(h, rug=1.0, metros=0.35, sujo=False):
    """Plástico de brinquedo desbotado e riscado (textura própria em caixa)."""
    b = "plastico_sujo" if sujo else "plastico"
    return mt("%s_%s_%g" % ("plasts" if sujo else "plast", h, metros), b, tinta=h, rug=rug, nor="plastico_nor", orm="plastico_orm", metros=metros, forca=0.7)


def metal(h, rug=1.0, metros=0.12, gasto=False):
    """Metal usado: aço, latão, alumínio (cor na tinta)."""
    return mt("metal_%s_%g" % (h, metros), "metal_gasto" if gasto else "metal", tinta=h, rug=rug, metal=1.0, nor="metal_nor", orm="metal_orm", metros=metros, forca=0.6)


def tex(nome):
    """Caminho de uma textura própria; gera se ainda não existe."""
    for e in (".png", ".jpg"):
        p = os.path.join(TEX, nome + e)
        if os.path.exists(p):
            return p
    subprocess.check_call([PY, os.path.join(AQUI, "modA_tex.py"), nome])
    for e in (".png", ".jpg"):
        p = os.path.join(TEX, nome + e)
        if os.path.exists(p):
            return p
    raise RuntimeError("textura não gerada: " + nome)


# ------------------------------------------------------------------ malha
class M:
    """Malha: vértices, faces (qualquer n), material, ângulo de quina e UV por canto, cor por vértice."""

    def __init__(s, v, f, mat="liso|999999|0.6|0|0", uv=None, c=None, ang=38.0):
        s.v = np.array(v, float).reshape(-1, 3)
        s.f = [tuple(int(i) for i in q) for q in f]
        n = len(s.f)
        s.m = list(mat) if isinstance(mat, (list, tuple)) else [mat] * n
        s.a = list(ang) if isinstance(ang, (list, tuple)) else [ang] * n
        s.uv = None if uv is None else np.array(uv, float).reshape(-1, 2)
        s.c = None if c is None else np.array(c, float).reshape(-1, 4)
        s.n = None      # normais impostas por vértice (folhagem)

    def copia(s):
        r = M(s.v, [], "")
        r.f, r.m, r.a = list(s.f), list(s.m), list(s.a)
        r.uv = None if s.uv is None else s.uv.copy()
        r.c = None if s.c is None else s.c.copy()
        r.n = None if s.n is None else s.n.copy()
        return r

    # transformações (alteram e devolvem a própria peça)
    def mv(s, x=0.0, y=0.0, z=0.0):
        if not np.isscalar(x):
            x, y, z = x
        s.v = s.v + np.array([x, y, z], float)
        return s

    def lin(s, m3, c=(0, 0, 0)):
        m3 = np.array(m3, float)
        c = np.array(c, float)
        s.v = (s.v - c) @ m3.T + c
        if s.n is not None:
            s.n = s.n @ np.linalg.inv(m3)
            s.n /= np.maximum(np.linalg.norm(s.n, axis=1, keepdims=True), 1e-9)
        if np.linalg.det(m3) < 0:
            s.vira()
        return s

    def rx(s, g, c=(0, 0, 0)):
        a = math.radians(g); k, q = math.cos(a), math.sin(a)
        return s.lin([[1, 0, 0], [0, k, -q], [0, q, k]], c)

    def ry(s, g, c=(0, 0, 0)):
        a = math.radians(g); k, q = math.cos(a), math.sin(a)
        return s.lin([[k, 0, q], [0, 1, 0], [-q, 0, k]], c)

    def rz(s, g, c=(0, 0, 0)):
        a = math.radians(g); k, q = math.cos(a), math.sin(a)
        return s.lin([[k, -q, 0], [q, k, 0], [0, 0, 1]], c)

    def esc(s, a, b=None, c=None, o=(0, 0, 0)):
        b = a if b is None else b
        c = a if c is None else c
        return s.lin(np.diag([a, b, c]), o)

    def aponta(s, d, cima=None):
        """O eixo +Y local passa a apontar para d (o +Z local tenta seguir `cima`)."""
        d = np.array(d, float); d /= np.linalg.norm(d)
        h = np.array(cima if cima is not None else ((0, 0, 1) if abs(d[2]) < 0.9 else (1, 0, 0)), float)
        x = np.cross(d, h); x /= np.linalg.norm(x)
        z = np.cross(x, d)
        return s.lin(np.stack([x, d, z], 1))

    def vira(s):
        """Inverte o lado das faces."""
        if s.uv is not None:
            i = 0; u = s.uv.copy()
            for q in s.f:
                u[i:i + len(q)] = s.uv[i:i + len(q)][::-1]; i += len(q)
            s.uv = u
        s.f = [q[::-1] for q in s.f]
        return s

    def espelho(s, eixo="x"):
        k = {"x": (-1, 1, 1), "y": (1, -1, 1), "z": (1, 1, -1)}[eixo]
        return s.copia().esc(*k)

    def mat(s, m):
        s.m = [m] * len(s.f)
        return s

    def quina(s, g):
        s.a = [g] * len(s.f)
        return s

    def deforma(s, fn):
        s.v = np.array(fn(s.v), float).reshape(-1, 3)
        return s

    def pinta(s, c):
        """c: 'rrggbb', RGBA linear ou função(v) -> (n,3|4) linear."""
        if callable(c):
            r = np.array(c(s.v), float)
        else:
            r = np.tile(cor(c) if isinstance(c, str) else np.array(c, float), (len(s.v), 1))
        if r.shape[1] == 3:
            r = np.concatenate([r, np.ones((len(r), 1))], 1)
        s.c = r
        return s

    def solda(s, eps=1e-6):
        k = np.round(s.v / eps).astype(np.int64)
        _, pri, inv = np.unique(k, axis=0, return_index=True, return_inverse=True)
        inv = inv.reshape(-1)
        s.v = s.v[pri]
        if s.c is not None: s.c = s.c[pri]
        if s.n is not None: s.n = s.n[pri]
        nf, nm, na, nu, i = [], [], [], [], 0
        for q, mm, aa in zip(s.f, s.m, s.a):
            r = [int(inv[x]) for x in q]
            guarda = [j for j in range(len(r)) if r[j] != r[j - 1]]
            if len(guarda) >= 3 and len(set(r[j] for j in guarda)) >= 3:
                nf.append(tuple(r[j] for j in guarda)); nm.append(mm); na.append(aa)
                if s.uv is not None: nu.append(s.uv[[i + j for j in guarda]])
            i += len(q)
        s.f, s.m, s.a = nf, nm, na
        if s.uv is not None: s.uv = np.concatenate(nu) if nu else np.zeros((0, 2))
        return s

    def uv_plano(s, eixo="z", caixa=None, rect=(0, 0, 1, 1)):
        """UV por projeção: eixo 'z' (frente), 'y' (de cima, topo da arte para -Z), 'x' (lado)."""
        p = {"z": s.v[:, [0, 1]], "y": np.stack([s.v[:, 0], -s.v[:, 2]], 1), "x": np.stack([-s.v[:, 2], s.v[:, 1]], 1)}[eixo]
        a, b = (p.min(0), p.max(0)) if caixa is None else (np.array(caixa[:2], float), np.array(caixa[2:], float))
        u = (p - a) / np.maximum(b - a, 1e-9)
        u = u * [rect[2] - rect[0], rect[3] - rect[1]] + [rect[0], rect[1]]
        s.uv = np.concatenate([u[list(q)] for q in s.f]) if s.f else np.zeros((0, 2))
        return s

    def cx(s):
        return s.v.min(0), s.v.max(0)

    def tris(s):
        return sum(len(q) - 2 for q in s.f)

    def normais_v(s):
        """Normal média por vértice."""
        n = np.zeros_like(s.v)
        for q in s.f:
            p = s.v[list(q)]
            k = np.cross(p, np.roll(p, -1, 0)).sum(0)
            for i in q: n[i] += k
        return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)


def junta(*ps):
    l = []

    def abre(p):
        if p is None: return
        if isinstance(p, M): l.append(p)
        else:
            for q in p: abre(q)
    abre(ps)
    r = M(np.zeros((0, 3)), [], "")
    if not l: return r
    d = 0
    tem_uv, tem_c, tem_n = any(p.uv is not None for p in l), any(p.c is not None for p in l), any(p.n is not None for p in l)
    vs, uvs, cs, ns = [], [], [], []
    for p in l:
        vs.append(p.v)
        r.f += [tuple(i + d for i in q) for q in p.f] if d else p.f
        r.m += p.m; r.a += p.a
        nl = sum(map(len, p.f))
        if tem_uv: uvs.append(p.uv if p.uv is not None else np.zeros((nl, 2)))
        if tem_c: cs.append(p.c if p.c is not None else np.ones((len(p.v), 4)))
        if tem_n: ns.append(p.n if p.n is not None else np.zeros((len(p.v), 3)))
        d += len(p.v)
    r.v = np.concatenate(vs)
    if tem_uv: r.uv = np.concatenate(uvs)
    if tem_c: r.c = np.concatenate(cs)
    if tem_n: r.n = np.concatenate(ns)
    return r


# ------------------------------------------------------------------ contornos 2D (anti-horários)
def circ(r, n=24, r2=None, a0=0.0):
    a = a0 + np.arange(n) * TAU / n
    return np.stack([np.cos(a) * r, np.sin(a) * (r if r2 is None else r2)], 1)


def fil(pts, raio=0.0, seg=4, fecha=True):
    """Arredonda os cantos de uma polilinha 2D. raio: número ou lista (um por ponto). Ponto pode vir como (x, y, raio)."""
    rs = [p[2] if len(p) > 2 else (raio[i] if not np.isscalar(raio) else raio) for i, p in enumerate(pts)]
    P = [np.array(p[:2], float) for p in pts]
    n, r = len(P), []
    for i in range(n):
        if rs[i] <= 0 or (not fecha and i in (0, n - 1)):
            r.append(P[i]); continue
        a, b, c = P[i - 1], P[i], P[(i + 1) % n]
        u, w = a - b, c - b
        lu, lw = np.linalg.norm(u), np.linalg.norm(w)
        if lu < 1e-12 or lw < 1e-12: r.append(b); continue
        u /= lu; w /= lw
        cosx = np.clip(np.dot(u, w), -1, 1)
        meio = math.acos(cosx) / 2
        if meio > PI / 2 - 1e-3 or meio < 1e-3: r.append(b); continue
        t = min(rs[i] / math.tan(meio), lu * 0.499, lw * 0.499)
        rr = t * math.tan(meio)
        ce = b + (u + w) / np.linalg.norm(u + w) * (rr / math.sin(meio))
        p0, p1 = b + u * t - ce, b + w * t - ce
        a0 = math.atan2(p0[1], p0[0]); a1 = math.atan2(p1[1], p1[0])
        da = (a1 - a0 + PI) % TAU - PI
        for k in range(seg + 1):
            q = a0 + da * k / seg
            r.append(ce + rr * np.array([math.cos(q), math.sin(q)]))
    return np.array(r)


def ret(w, h, r=0.0, seg=4, cx=0.0, cy=0.0):
    w, h = w / 2, h / 2
    return fil([(cx - w, cy - h), (cx + w, cy - h), (cx + w, cy + h), (cx - w, cy + h)], min(r, w * 0.999, h * 0.999), seg)


def estrela(R, r, pontas=5, arred=0.0, seg=3, a0=PI / 2):
    p = [(math.cos(a0 + i * PI / pontas) * (R if i % 2 == 0 else r), math.sin(a0 + i * PI / pontas) * (R if i % 2 == 0 else r)) for i in range(pontas * 2)]
    return fil(p, arred, seg) if arred > 0 else np.array(p)


def lua(R, desl=0.42, r2=0.82, n=22, arred=0.0):
    """Meia-lua: círculo R menos círculo r2*R deslocado."""
    d, q = desl * R, r2 * R
    x = (R * R - q * q + d * d) / (2 * d)
    y = math.sqrt(max(R * R - x * x, 0))
    a = math.atan2(y, x); b = math.atan2(y, x - d)
    fora = [(R * math.cos(t), R * math.sin(t)) for t in np.linspace(a, TAU - a, n)]
    den = [(d + q * math.cos(t), q * math.sin(t)) for t in np.linspace(TAU - b, b, n)][1:-1]
    return np.array(fora + den)


def cat(pts, sub=6, fecha=False):
    """Catmull-Rom por qualquer lista de pontos (2D ou 3D)."""
    P = np.array(pts, float); n = len(P)
    if n < 3 or sub < 2: return P
    r = []
    for i in range(n if fecha else n - 1):
        a, b, c, d = (P[(i - 1) % n], P[i], P[(i + 1) % n], P[(i + 2) % n]) if fecha else (P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, n - 1)])
        for k in range(sub):
            t = k / sub
            r.append(0.5 * ((2 * b) + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (-a + 3 * b - 3 * c + d) * t ** 3))
    if not fecha: r.append(P[-1])
    return np.array(r)


def bez(a, b, c, d, n=12):
    a, b, c, d = (np.array(x, float) for x in (a, b, c, d))
    t = np.linspace(0, 1, n + 1)[:, None]
    return (1 - t) ** 3 * a + 3 * (1 - t) ** 2 * t * b + 3 * (1 - t) * t * t * c + t ** 3 * d


def reamostra(pts, n, fecha=False):
    P = np.array(pts, float)
    if fecha: P = np.concatenate([P, P[:1]])
    d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
    s = np.linspace(0, d[-1], n + 1)[:-1] if fecha else np.linspace(0, d[-1], n)
    return np.stack([np.interp(s, d, P[:, k]) for k in range(P.shape[1])], 1)


def compr(pts):
    return float(np.linalg.norm(np.diff(np.array(pts, float), axis=0), axis=1).sum())


def desloca(cont, d):
    """Contorno recuado para dentro em d (esquadria limitada)."""
    P = np.array(cont, float)
    a, c = np.roll(P, 1, 0), np.roll(P, -1, 0)
    e0, e1 = P - a, c - P
    e0 /= np.maximum(np.linalg.norm(e0, axis=1, keepdims=True), 1e-12)
    e1 /= np.maximum(np.linalg.norm(e1, axis=1, keepdims=True), 1e-12)
    n0, n1 = np.stack([-e0[:, 1], e0[:, 0]], 1), np.stack([-e1[:, 1], e1[:, 0]], 1)
    b = n0 + n1
    q = np.maximum((b * n0).sum(1, keepdims=True), 0.35)
    return P + b / q * d


def dentro(P, cont):
    """Pontos dentro do polígono."""
    P = np.array(P, float); C = np.array(cont, float)
    x, y = P[:, 0:1], P[:, 1:2]
    x0, y0 = C[:, 0], C[:, 1]; x1, y1 = np.roll(x0, -1), np.roll(y0, -1)
    k = ((y0 > y) != (y1 > y)) & (x < (x1 - x0) * (y - y0) / np.where(y1 == y0, 1e-12, y1 - y0) + x0)
    return k.sum(1) % 2 == 1


# ------------------------------------------------------------------ peças
def loft(aneis, mat, fecha=True, t0=False, t1=False, uv=None, volta=False, ang=38.0, mat_t=None):
    """Pele entre anéis de mesmo tamanho. uv: None = 0..1, ou (repetições em volta, metros por repetição ao longo)."""
    A = np.array(aneis, float); k, n, _ = A.shape
    nn, kk = (n if fecha else n - 1), (k if volta else k - 1)
    if uv is None:
        vv = np.linspace(0, 1, kk + 1); ru = 1.0
    else:
        c = A.mean(1); c = np.concatenate([c, c[:1]]) if volta else c
        d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(c, axis=0), axis=1))]); vv = d / uv[1]; ru = uv[0]
        if volta: vv = vv * (max(1, round(vv[-1])) / vv[-1])
    i, j = np.meshgrid(np.arange(kk), np.arange(nn), indexing="ij")
    i, j = i.ravel(), j.ravel(); i2, j2 = (i + 1) % k, (j + 1) % n
    f = np.stack([i * n + j, i * n + j2, i2 * n + j2, i2 * n + j], 1)
    u0, u1 = j / nn * ru, (j + 1) / nn * ru
    U = np.stack([u0, vv[i], u1, vv[i], u1, vv[i + 1], u0, vv[i + 1]], 1).reshape(-1, 2)
    r = M(A, f.tolist(), mat, U, ang=ang)
    for liga, base, s in ((t0, 0, -1), (t1, (k - 1) * n, 1)):
        if not liga: continue
        q = [base + x for x in range(n)][::s]
        p = A.reshape(-1, 3)[q]; c = p.mean(0)
        e = p[0] - c; e /= max(np.linalg.norm(e), 1e-9)
        nr = np.cross(p - c, np.roll(p, -1, 0) - c).sum(0); nr /= max(np.linalg.norm(nr), 1e-12)
        w = np.cross(nr, e); R = max(np.linalg.norm(p - c, axis=1).max(), 1e-9)
        r.f.append(tuple(q)); r.m.append(mat_t or mat); r.a.append(ang)
        r.uv = np.concatenate([r.uv, np.stack([(p - c) @ e, (p - c) @ w], 1) / R * 0.5 + 0.5])
    return r


def prisma(cont, h, mat, r=0.0, seg=3, rb=None, topo=None, base=None, uv=None, furos=None, ang=38.0):
    """Contorno XY anti-horário extrudado de z=0 a z=h, com as bordas de cima (r) e de baixo (rb) arredondadas.
    topo/base = material das tampas; uv = (u0,v0,u1,v1) da tampa de cima; furos = contornos vazados."""
    C = np.array(cont, float)[:, :2]
    rb = r if rb is None else rb
    H = [np.array(q, float)[::-1] for q in (furos or [])]     # horários: o lado de fora do sólido é o miolo do furo
    perfil = []
    for i in range(seg + 1 if rb > 0 else 1):
        t = i / seg * PI / 2 if rb > 0 else PI / 2
        perfil.append((rb * (1 - math.sin(t)), rb * (1 - math.cos(t)) if rb > 0 else 0.0))
    for i in range(seg + 1 if r > 0 else 1):
        t = i / seg * PI / 2 if r > 0 else 0.0
        perfil.append((r * (1 - math.cos(t)), h - r + r * math.sin(t) if r > 0 else h))
    ps, tampas = [], ([], [])
    for q in [C] + H:
        an = [np.concatenate([desloca(q, d), np.full((len(q), 1), z)], 1) for d, z in perfil]
        ps.append(loft(an, mat, ang=ang))
        tampas[0].append(an[0]); tampas[1].append(an[-1])
    a, b = C.min(0), C.max(0)
    for k, (an, m_, z) in enumerate(((tampas[0], base, 0.0), (tampas[1], topo, h))):
        if H:
            v, f = triang(an[0][:, :2], [x[::-1, :2] for x in an[1:]])
            p = M(np.concatenate([v, np.full((len(v), 1), z)], 1), f, m_ or mat, ang=ang)
        else:
            p = M(an[0], [tuple(range(len(C)))], m_ or mat, ang=ang)
        if k == 0: p.vira()
        re = uv or (0, 0, 1, 1)
        p.uv_plano("z", (a[0], a[1], b[0], b[1]), re if k == 1 else (re[2], re[1], re[0], re[3]))
        ps.append(p)
    return junta(ps).solda()


def triang(cont, furos=(), passo=None, extra=None):
    """Triangula um contorno com furos (e pontos internos a cada `passo`). -> (v2d, faces)"""
    C = np.array(cont, float)[:, :2]; pts, ed = [C], []
    n = len(C); ed += [(i, (i + 1) % n) for i in range(n)]; b = n
    for q in furos:
        q = np.array(q, float)[:, :2]; pts.append(q); ed += [(b + i, b + (i + 1) % len(q)) for i in range(len(q))]; b += len(q)
    if passo:
        a, z = C.min(0), C.max(0)
        nx, ny = max(2, int((z[0] - a[0]) / passo)), max(2, int((z[1] - a[1]) / passo))
        g = np.stack(np.meshgrid(np.linspace(a[0], z[0], nx + 1)[1:-1], np.linspace(a[1], z[1], ny + 1)[1:-1]), -1).reshape(-1, 2)
        k = dentro(g, desloca(C, passo * 0.35))
        for q in furos: k &= ~dentro(g, desloca(np.array(q, float)[:, :2], -passo * 0.35))
        pts.append(g[k])
    if extra is not None and len(extra): pts.append(np.array(extra, float))
    P = np.concatenate(pts)
    v, _, f = delaunay_2d_cdt([Vector(p) for p in P], ed, [], 0, 1e-9)[:3]
    v = np.array([tuple(x) for x in v])
    f = np.array([tuple(q) for q in f])
    ce = v[f].mean(1); k = dentro(ce, C)
    for q in furos: k &= ~dentro(ce, q)
    f = f[k]
    d = np.cross(np.append(v[f[:, 1]] - v[f[:, 0]], np.zeros((len(f), 1)), 1), np.append(v[f[:, 2]] - v[f[:, 0]], np.zeros((len(f), 1)), 1))[:, 2]
    f[d < 0] = f[d < 0][:, ::-1]
    return v, f[np.abs(d) > 1e-14].tolist()


def caixa(x, y, z, mat, r=0.003, seg=3, **o):
    """Caixa centrada, todas as quinas arredondadas."""
    r = min(r, x * 0.499, y * 0.499, z * 0.499)
    return prisma(ret(x, y, r, seg), z, mat, r, seg, **o).mv(0, 0, -z / 2)


def torno(perfil, mat, n=32, a0=0.0, a1=360.0, ang=38.0, uv=None, r=None, seg=4):
    """Revolução em torno de Y. perfil: [(raio, y) ou (raio, y, arredondamento)], de baixo para cima por fora."""
    P = [tuple(p) for p in perfil]
    if any(len(p) > 2 for p in P) or r: P = fil([(p[0], p[1], p[2] if len(p) > 2 else (r or 0)) for p in P], 0, seg, fecha=False)
    P = np.array(P, float)[:, :2]
    cheio = abs(a1 - a0) > 359.9
    a = np.radians(a0) + np.arange(n if cheio else n + 1) * math.radians(a1 - a0) / n
    A = np.stack([np.stack([p[0] * np.cos(a), np.full(len(a), p[1]), -p[0] * np.sin(a)], 1) for p in P])
    m = loft(A, mat, fecha=cheio, ang=ang)
    d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]) / 1.0
    d = d / max(d[-1], 1e-9)
    if uv:      # (repetições em volta, metros por repetição na altura do perfil)
        d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]) / uv[1]
        m.uv[:, 0] *= uv[0]
    k = len(a) if cheio else len(a) - 1
    i = np.repeat(np.arange(len(P) - 1), k)
    m.uv[:, 1] = np.stack([d[i], d[i], d[i + 1], d[i + 1]], 1).ravel()
    return m.solda()


def _quadros(P, fecha, cima):
    T = np.gradient(P, axis=0) if not fecha else np.roll(P, -1, 0) - np.roll(P, 1, 0)
    T /= np.maximum(np.linalg.norm(T, axis=1, keepdims=True), 1e-12)
    n = len(P); N = np.zeros_like(P)
    if cima is not None:
        C = np.array(cima, float); C = np.tile(C, (n, 1)) if C.ndim == 1 else C
        N = C - (C * T).sum(1, keepdims=True) * T
        N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
    else:
        h = np.array([0, 1, 0.0]) if abs(T[0][1]) < 0.9 else np.array([1.0, 0, 0])
        u = h - h.dot(T[0]) * T[0]; N[0] = u / np.linalg.norm(u)
        for i in range(1, n):
            v = P[i] - P[i - 1]; c = v.dot(v)
            if c < 1e-18: N[i] = N[i - 1]; continue
            rl = N[i - 1] - 2 / c * v.dot(N[i - 1]) * v; tl = T[i - 1] - 2 / c * v.dot(T[i - 1]) * v
            w = T[i] - tl; c2 = w.dot(w)
            N[i] = rl - (2 / c2 * w.dot(rl) * w if c2 > 1e-18 else 0)
            N[i] -= N[i].dot(T[i]) * T[i]; N[i] /= np.linalg.norm(N[i])
        if fecha:       # espalha a torção que sobra
            v = P[0] - P[-1]; c = v.dot(v)
            rl = N[-1] - 2 / c * v.dot(N[-1]) * v; tl = T[-1] - 2 / c * v.dot(T[-1]) * v
            w = T[0] - tl; c2 = w.dot(w); e = rl - (2 / c2 * w.dot(rl) * w if c2 > 1e-18 else 0)
            t = math.atan2(np.cross(e, N[0]).dot(T[0]), e.dot(N[0]))
            for i in range(n):
                q = t * i / n; b = np.cross(T[i], N[i]); N[i] = N[i] * math.cos(q) + b * math.sin(q)
    return T, N, np.cross(T, N)


def tubo(pts, r, mat, n=8, sub=0, fecha=False, tampa=True, bola=False, uv=None, perfil=None, cima=None, torce=0.0, ang=50.0, esc=None):
    """Tubo por uma linha. r: raio, lista ou função(t). perfil: contorno 2D (x = normal, y = lateral) no lugar do círculo;
    cima: direção que o perfil segue (alça, fita). torce: voltas ao longo do comprimento. esc: função(t) -> escala do perfil."""
    P = cat(pts, sub, fecha) if sub else np.array(pts, float)
    k = len(P); t = np.linspace(0, 1, k)
    T, N, B = _quadros(P, fecha, cima)
    R = np.array([r(x) for x in t]) if callable(r) else (np.full(k, float(r)) if np.isscalar(r) else np.interp(t, np.linspace(0, 1, len(r)), r))
    S = circ(1.0, n) if perfil is None else np.array(perfil, float)
    if perfil is not None: R = np.ones(k) if esc is None else np.array([esc(x) for x in t])
    if torce:
        q = torce * TAU * t; ca, sa = np.cos(q)[:, None], np.sin(q)[:, None]
        N, B = N * ca + B * sa, -N * sa + B * ca
    A = P[:, None] + (N[:, None] * S[None, :, 0:1] + B[:, None] * S[None, :, 1:2]) * R[:, None, None]
    if bola and not fecha:
        ini, fim = [], []
        for a in (0.0, 0.5, 0.8):
            c, s = math.cos((1 - a) * PI / 2 * 0.98), 0
            c = math.sin(a * PI / 2) if a > 0 else 0.05; s = math.cos(a * PI / 2)
            ini.append(P[0] - T[0] * R[0] * s + (A[0] - P[0]) * c); fim.insert(0, P[-1] + T[-1] * R[-1] * s + (A[-1] - P[-1]) * c)
        A = np.concatenate([np.array(ini), A, np.array(fim)])
    c = tampa and not fecha
    return loft(A, mat, t0=c, t1=c, uv=uv, volta=fecha, ang=ang)


def esfera(rx, mat, ry=None, rz=None, n=20, m=12, ang=80.0):
    p = [(math.sin(PI * i / m), -math.cos(PI * i / m)) for i in range(m + 1)]
    p[0], p[-1] = (0, -1), (0, 1)
    return torno(p, mat, n, ang=ang).esc(rx, rx if ry is None else ry, rx if rz is None else rz)


def grade(fn, nu, nv, mat, esp=0.0, fecha_u=False, ang=60.0, uv=(0, 0, 1, 1), verso=None, lado=0.0):
    """Superfície paramétrica. fn(U, V) -> (..., 3), U e V em 0..1. A frente é dU x dV. esp > 0 dá espessura
    (lado: -1 toda para trás, 0 no meio, 1 toda para a frente)."""
    U, V = np.meshgrid(np.linspace(0, 1, nu + 1), np.linspace(0, 1, nv + 1))
    P = np.array(fn(U, V), float)
    if P.shape[0] == 3 and P.shape[-1] != 3 or (P.shape[0] == 3 and P.ndim == 3 and P.shape[1:] == U.shape): P = np.moveaxis(P, 0, -1)
    k, n = P.shape[0], P.shape[1]
    I = np.arange(k * n).reshape(k, n)
    f = np.stack([I[:-1, :-1], I[:-1, 1:], I[1:, 1:], I[1:, :-1]], -1).reshape(-1, 4)
    W = np.stack([U * (uv[2] - uv[0]) + uv[0], V * (uv[3] - uv[1]) + uv[1]], -1).reshape(-1, 2)
    if not esp:
        m = M(P, f.tolist(), mat, W[f].reshape(-1, 2), ang=ang)
        return m.solda() if fecha_u else m
    if fecha_u:
        du = np.roll(P[:, :-1], -1, 1) - np.roll(P[:, :-1], 1, 1); du = np.concatenate([du, du[:, :1]], 1)
    else: du = np.gradient(P, axis=1)
    N = np.cross(du, np.gradient(P, axis=0)); N /= np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-12)
    F, B = P + N * esp * (0.5 + lado / 2), P - N * esp * (0.5 - lado / 2)
    a = M(F, f.tolist(), mat, W[f].reshape(-1, 2), ang=ang)
    b = M(B, f.tolist(), verso or mat, W[f].reshape(-1, 2), ang=ang).vira()
    bd = []
    lados = [(I[0, :], 1), (I[-1, :], -1)] + ([] if fecha_u else [(I[:, -1], 1), (I[:, 0], -1)])
    for l, s in lados:
        l = l[::s]
        Fv, Bv = F.reshape(-1, 3)[l], B.reshape(-1, 3)[l]
        q = loft([Bv, Fv], mat, fecha=False, ang=ang)
        w = W[l]; q.uv = np.stack([w[:-1], w[1:], w[1:], w[:-1]], 1).reshape(-1, 2)
        bd.append(q)
    r = junta(a, b, bd)
    return r.solda()


def engrossa(m, esp, verso=None, lado=0.0):
    """Dá espessura a uma malha aberta."""
    m = m.solda()
    n = m.normais_v(); a, b = m.copia(), m.copia().vira()
    a.v = m.v + n * esp * (0.5 + lado / 2); b.v = m.v - n * esp * (0.5 - lado / 2)
    if verso: b.mat(verso)
    ar = {}
    for q, mm, i in zip(m.f, m.m, range(len(m.f))):
        for x, y in zip(q, q[1:] + q[:1]):
            if (y, x) in ar: ar.pop((y, x))
            else: ar[(x, y)] = mm
    k = len(m.v); f = [(x + k, y + k, y, x) for x, y in ar]
    c = M(np.concatenate([a.v, b.v]), f, list(ar.values()), ang=m.a[0] if m.a else 38)
    if m.uv is not None: c.uv = np.zeros((len(f) * 4, 2))
    if m.c is not None: c.c = np.concatenate([m.c, m.c])
    return junta(a, b, c).solda()


def setor(r0, r1, a0, a1, h, mat, r=0.0, seg=2, passo=8.0, **o):
    """Fatia de anel (raios r0..r1, graus a0..a1) extrudada em +Z."""
    k = max(2, int(abs(a1 - a0) / passo))
    a = np.radians(np.linspace(a0, a1, k + 1))
    c = np.concatenate([np.stack([np.cos(a), np.sin(a)], 1) * r1, np.stack([np.cos(a[::-1]), np.sin(a[::-1])], 1) * r0])
    return prisma(c, h, mat, r, seg, **o)


def anel(R, r, mat, n=32, k=10):
    """Toro deitado (eixo Y)."""
    a = np.arange(n) * TAU / n
    return tubo(np.stack([np.cos(a) * R, 0 * a, -np.sin(a) * R], 1), r, mat, n=k, fecha=True)


def _bpy_para_m(me, mats, ang=38.0):
    f = [tuple(p.vertices) for p in me.polygons]
    v = np.empty(len(me.vertices) * 3); me.vertices.foreach_get("co", v)
    uv = None
    if me.uv_layers:
        uv = np.empty(len(me.loops) * 2); me.uv_layers[0].data.foreach_get("uv", uv)
    return M(v, f, [mats[p.material_index] if p.material_index < len(mats) else mats[0] for p in me.polygons] if mats else "", uv, ang=ang)


def texto(t, fonte, tam, prof, mat, bev=0.0, res=4, espaco=1.0, ang=38.0, linha=1.0):
    """Letras em relevo no plano XY, viradas para +Z, centradas. tam = altura da maiúscula aproximada."""
    c = bpy.data.curves.new("t", "FONT"); c.body = t
    c.font = bpy.data.fonts.load(fonte if os.path.isabs(fonte) else os.path.join(FONTES, fonte), check_existing=True)
    c.size = tam * 1.4; c.extrude = prof / 2; c.bevel_depth = bev; c.bevel_resolution = 1; c.resolution_u = res
    c.space_character = espaco; c.space_line = linha; c.align_x = "CENTER"; c.align_y = "CENTER"
    o = bpy.data.objects.new("t", c); bpy.context.scene.collection.objects.link(o)
    me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    m = _bpy_para_m(me, [mat], ang); m.uv = None
    bpy.data.objects.remove(o); bpy.data.curves.remove(c); bpy.data.meshes.remove(me)
    a, b = m.cx(); return m.solda(1e-7).mv(-(a[0] + b[0]) / 2, -(a[1] + b[1]) / 2, prof / 2 + bev)


def elo(c, l, r, mat, n=6, k=4):
    """Elo de corrente no plano XY (comprimento c em Y, largura l)."""
    a = (c - l) / 2; R = l / 2 - r
    p = [(R * math.cos(t), a + R * math.sin(t), 0) for t in np.linspace(0, PI, k + 1)] + [(R * math.cos(t), -a + R * math.sin(t), 0) for t in np.linspace(PI, TAU, k + 1)]
    return tubo(p, r, mat, n=n, fecha=True, cima=(0, 0, 1))


def corrente(pts, c, l, r, mat, n=5, k=3, giro0=0.0):
    """Corrente de elos ao longo de uma linha."""
    P = np.array(pts, float); L = compr(P); q = max(1, int(round(L / (c - 2 * r))))
    P = reamostra(P, q + 1); r_ = []
    for i in range(q):
        d = P[i + 1] - P[i]
        r_.append(elo(c, l, r, mat, n, k).ry(giro0 + 90 * (i % 2)).aponta(d).mv(*((P[i] + P[i + 1]) / 2)))
    return junta(r_)


def parafuso(r, mat, tipo="fenda", h=None, n=16):
    """Cabeça de parafuso apontando para +Y, base em y=0."""
    h = h or r * 0.55
    if tipo == "sext":
        a = prisma(circ(r, 6), h, mat, r * 0.12, 2).rx(-90)
        return junta(torno([(0, 0), (r * 1.35, 0), (r * 1.35, h * 0.22), (0, h * 0.22)], mat, n), a.mv(0, h * 0.18, 0))
    if tipo == "bola":
        return torno([(r, 0)] + [(r * math.cos(t), h * math.sin(t)) for t in np.linspace(0.15, PI / 2, 5)][:-1] + [(0, h)], mat, n)
    fundo = torno([(r * 0.96, 0), (r * 0.96, h * 0.5), (0, h * 0.5)], mat, n)
    g = r * 0.13; ps = [fundo]
    if tipo == "fenda":
        t0 = math.asin(g / r); t = np.linspace(t0, PI - t0, 9)
        c = np.stack([np.cos(t) * r, np.sin(t) * r], 1)
        for s in (0, 180): ps.append(prisma(c, h, mat, r * 0.12, 2, rb=0).rz(s).rx(-90))
    else:
        t0 = math.asin(g / r); t = np.linspace(t0, PI / 2 - t0, 5)
        c = np.concatenate([[(g, g)], np.stack([np.cos(t) * r, np.sin(t) * r], 1)])
        for s in range(4): ps.append(prisma(c, h, mat, r * 0.1, 2, rb=0).rz(90 * s).rx(-90))
    return junta(ps)


def costura(pts, ponto, vao, r, mat, normal=None, n=4):
    """Pontos de costura ao longo de uma linha."""
    P = np.array(pts, float); L = compr(P); q = max(1, int(L / (ponto + vao)))
    Q = reamostra(P, q * 4 + 1); ps = []
    for i in range(q):
        a, b = Q[i * 4], Q[i * 4 + 3]
        ps.append(tubo([a, (a + b) / 2, b], [r * 0.55, r, r * 0.55], mat, n=n))
    return junta(ps)


def helice(a, b, raio, voltas, por_volta=10, r_fim=None):
    """Linha em hélice do ponto a ao b."""
    a, b = np.array(a, float), np.array(b, float); d = b - a; L = np.linalg.norm(d); d /= L
    h = np.array([0, 0, 1.0]) if abs(d[2]) < 0.9 else np.array([1.0, 0, 0])
    x = np.cross(d, h); x /= np.linalg.norm(x); y = np.cross(d, x)
    n = int(voltas * por_volta) + 1; t = np.linspace(0, 1, n)[:, None]; q = t * voltas * TAU
    R = raio if r_fim is None else raio + (r_fim - raio) * t
    return a + d * L * t + (x * np.cos(q) + y * np.sin(q)) * R


# ------------------------------------------------------------------ ruído
_perm = {}


def ruido(p, seed=0):
    """Perlin 3D vetorizado, -1..1."""
    if seed not in _perm:
        g = np.random.RandomState(seed); q = g.permutation(256); v = g.normal(size=(256, 3)); v /= np.linalg.norm(v, axis=1, keepdims=True)
        _perm[seed] = (np.concatenate([q, q, q]), v)
    q, G = _perm[seed]
    p = np.array(p, float); sh = p.shape[:-1]; p = p.reshape(-1, 3)
    i = np.floor(p).astype(int); f = p - i; i &= 255
    u = f * f * f * (f * (f * 6 - 15) + 10); r = 0
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1):
                h = q[q[q[(i[:, 0] + a) & 255] + ((i[:, 1] + b) & 255)] + ((i[:, 2] + c) & 255)]
                d = (G[h & 255] * (f - [a, b, c])).sum(1)
                r = r + d * (u[:, 0] if a else 1 - u[:, 0]) * (u[:, 1] if b else 1 - u[:, 1]) * (u[:, 2] if c else 1 - u[:, 2])
    return (r * 1.5).reshape(sh)


def fbm(p, e=1.0, oit=4, seed=0):
    p = np.array(p, float); r, a = 0, 1.0
    for o in range(oit):
        r = r + ruido(p * e * 2 ** o + 17.3 * o, seed + o) * a; a *= 0.5
    return r / 1.6


# ------------------------------------------------------------------ operações do Blender
def _obj(m, nome="tmp"):
    mats = sorted(set(m.m)); me = bpy.data.meshes.new(nome)
    me.from_pydata(m.v.tolist(), [], m.f)
    for x in mats: me.materials.append(_mat_bpy(x))
    me.polygons.foreach_set("material_index", [mats.index(x) for x in m.m])
    if m.uv is not None:
        l = me.uv_layers.new(name="UVMap"); l.data.foreach_set("uv", m.uv.ravel())
    me.update()
    o = bpy.data.objects.new(nome, me); bpy.context.scene.collection.objects.link(o)
    return o, mats


def _avalia(o, mats, ang):
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg), depsgraph=dg)
    r = _bpy_para_m(me, mats, ang); bpy.data.meshes.remove(me); return r


def _some(*os_):
    for o in os_:
        me = o.data; bpy.data.objects.remove(o)
        if me.users == 0: bpy.data.meshes.remove(me)


def subdivide(m, niveis=1, ang=60.0, simples=False, vinco=None):
    """Catmull-Clark. vinco: função(v0, v1) -> 0..1 por aresta."""
    o, mats = _obj(m)
    if vinco:
        cr = o.data.attributes.new("crease_edge", "FLOAT", "EDGE")
        cr.data.foreach_set("value", [vinco(m.v[e.vertices[0]], m.v[e.vertices[1]]) for e in o.data.edges])
    s = o.modifiers.new("s", "SUBSURF"); s.levels = s.render_levels = niveis
    if simples: s.subdivision_type = "SIMPLE"
    bpy.context.view_layer.update(); r = _avalia(o, mats, ang); _some(o); return r


def booleana(a, b, op="DIFFERENCE", ang=38.0):
    oa, ma = _obj(a); ob, mb = _obj(b)
    d = oa.modifiers.new("b", "BOOLEAN"); d.object = ob; d.operation = op; d.solver = "EXACT"; d.material_mode = "TRANSFER"
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(oa.evaluated_get(dg), depsgraph=dg)
    nomes = [(_nome_real.get(x.name, x.name) if x else ma[0]) for x in me.materials]
    r = _bpy_para_m(me, nomes, ang); bpy.data.meshes.remove(me); _some(oa, ob); return r


def enxuga(m, razao, ang=None):
    """Decimate por colapso."""
    o, mats = _obj(m); d = o.modifiers.new("d", "DECIMATE"); d.ratio = razao
    bpy.context.view_layer.update(); r = _avalia(o, mats, ang or (m.a[0] if m.a else 38)); _some(o); return r


def pano(m, colisores, quadros=60, massa=0.25, rigidez=8.0, dobra=0.15, preso=None, chao=True, folga=0.004, atrito=8.0, vento=None):
    """Solta um tecido sobre os colisores (e o chão em y=0) e devolve a malha assentada. preso: função(v) -> bool."""
    def bl(q): return _para_blender(q.copia())
    sc = bpy.context.scene; o, mats = _obj(bl(m)); cs = []
    for q in list(colisores) + ([caixa(6, 0.2, 6, "liso|0|1|0|0", 0).mv(0, -0.1, 0)] if chao else []):
        c, _ = _obj(bl(q)); c.modifiers.new("c", "COLLISION"); c.collision.thickness_outer = folga; c.collision.cloth_friction = atrito; cs.append(c)
    if preso is not None:
        g = o.vertex_groups.new(name="p"); g.add([i for i, v in enumerate(m.v) if preso(v)], 1.0, "REPLACE")
    k = o.modifiers.new("t", "CLOTH"); s = k.settings; s.quality = 8; s.mass = massa
    s.tension_stiffness = s.compression_stiffness = s.shear_stiffness = rigidez; s.bending_stiffness = dobra
    if preso is not None: s.vertex_group_mass = "p"
    k.collision_settings.distance_min = folga; k.collision_settings.collision_quality = 4
    k.collision_settings.use_self_collision = True; k.collision_settings.self_distance_min = folga
    k.point_cache.frame_start = 1; k.point_cache.frame_end = quadros + 1
    sc.frame_start = 1; sc.frame_end = quadros + 1
    for i in range(1, quadros + 1): sc.frame_set(i)
    r = _avalia(o, mats, m.a[0]); _some(o, *cs); sc.frame_set(1)
    r.v = np.stack([r.v[:, 0], r.v[:, 2], -r.v[:, 1]], 1); return r


# ------------------------------------------------------------------ exportação
_nome_real = {}


def _imagem(nome, dado=False):
    p = tex(nome); im = bpy.data.images.get(nome)
    if im is None:
        im = bpy.data.images.load(p); im.name = nome
        if dado: im.colorspace_settings.name = "Non-Color"
    return im


def _mat_bpy(nome):
    b = bpy.data.materials.get(nome[:250])
    if b: return b
    b = bpy.data.materials.new(nome[:250]); _nome_real[b.name] = nome; b.use_nodes = True
    nt = b.node_tree; bs = nt.nodes["Principled BSDF"]; p = nome.split("|")
    if p[0] == "liso":
        bs.inputs["Base Color"].default_value = cor(p[1]); bs.inputs["Roughness"].default_value = float(p[2]); bs.inputs["Metallic"].default_value = float(p[3]); return b
    if p[0] == "ph":
        bs.inputs["Base Color"].default_value = cor(p[3]); bs.inputs["Roughness"].default_value = 0.8; return b
    if p[0] == "vidro":
        bs.inputs["Base Color"].default_value = cor(p[1][:6]); return b
    d = _mt.get(nome)
    if d is None: raise RuntimeError("material sem definição: " + nome)

    def no(img, dado=False):
        t = nt.nodes.new("ShaderNodeTexImage"); t.image = _imagem(img, dado); return t
    if d["img"]:
        t = no(d["img"]); nt.links.new(t.outputs["Color"], bs.inputs["Base Color"])
        if d["alfa"]: nt.links.new(t.outputs["Alpha"], bs.inputs["Alpha"])
    if d["nor"]:
        t = no(d["nor"], True); q = nt.nodes.new("ShaderNodeNormalMap"); q.inputs["Strength"].default_value = d["forca"]
        nt.links.new(t.outputs["Color"], q.inputs["Color"]); nt.links.new(q.outputs["Normal"], bs.inputs["Normal"])
    if d["orm"]:
        t = no(d["orm"], True); q = nt.nodes.new("ShaderNodeSeparateColor"); nt.links.new(t.outputs["Color"], q.inputs["Color"])
        nt.links.new(q.outputs["Green"], bs.inputs["Roughness"]); nt.links.new(q.outputs["Blue"], bs.inputs["Metallic"])
    if d["emis_img"]:
        t = no(d["emis_img"]); nt.links.new(t.outputs["Color"], bs.inputs["Emission Color"]); bs.inputs["Emission Strength"].default_value = 1.0
    return b


def _para_blender(m):
    m.v = np.stack([m.v[:, 0], -m.v[:, 2], m.v[:, 1]], 1)
    if m.n is not None: m.n = np.stack([m.n[:, 0], -m.n[:, 2], m.n[:, 1]], 1)
    return m


def _normais(m):
    """Normal por canto: faces ligadas por aresta suave se misturam, pesadas pela área."""
    tam = np.array([len(q) for q in m.f]); ini = np.concatenate([[0], np.cumsum(tam)[:-1]]); L = int(tam.sum())
    lv = np.fromiter((i for q in m.f for i in q), int, L); lf = np.repeat(np.arange(len(m.f)), tam)
    prox = np.arange(L) + 1; prox[ini + tam - 1] = ini
    P, Q = m.v[lv], m.v[lv[prox]]
    nf = np.zeros((len(m.f), 3)); np.add.at(nf, lf, np.cross(P - m.v[lv[ini]][lf], Q - m.v[lv[ini]][lf]))
    ar = np.linalg.norm(nf, axis=1, keepdims=True); un = nf / np.maximum(ar, 1e-18)
    a, b = lv, lv[prox]; ch = np.minimum(a, b) * len(m.v) + np.maximum(a, b)
    o = np.argsort(ch, kind="stable"); igual = ch[o][1:] == ch[o][:-1]
    e0, e1 = o[:-1][igual], o[1:][igual]
    ang = np.radians(np.array(m.a, float)); lim = np.cos(np.minimum(ang[lf[e0]], ang[lf[e1]]))
    k = (un[lf[e0]] * un[lf[e1]]).sum(1) >= lim; e0, e1 = e0[k], e1[k]
    mesmo = lv[e0] == lv[e1]
    x = np.concatenate([e0, prox[e0]]); y = np.concatenate([np.where(mesmo, e1, prox[e1]), np.where(mesmo, prox[e1], e1)])
    lab = np.arange(L)
    while True:
        w = np.minimum(lab[x], lab[y]); ant = lab.copy()
        np.minimum.at(lab, x, w); np.minimum.at(lab, y, w); lab = lab[lab]
        if (lab == ant).all(): break
    s = np.zeros((L, 3)); np.add.at(s, lab, nf[lf]); r = s[lab]
    c = np.linalg.norm(r, axis=1, keepdims=True); r = np.where(c > 1e-18, r / np.maximum(c, 1e-18), un[lf])
    if m.n is not None:
        imp = m.n[lv]; tem = np.linalg.norm(imp, axis=1) > 0.5; r[tem] = imp[tem]
    return r


def _uv_caixa(m):
    """UV em caixa para os materiais com `metros` (plástico, metal, barro...), no espaço do modelo."""
    alvo = [(_mt[x]["metros"] if x in _mt else None) for x in m.m]
    if not any(alvo): return
    if m.uv is None: m.uv = np.zeros((sum(map(len, m.f)), 2))
    i = 0
    for q, k in zip(m.f, alvo):
        if k:
            p = m.v[list(q)]; n = np.abs(np.cross(p, np.roll(p, -1, 0)).sum(0)); e = int(n.argmax())
            m.uv[i:i + len(q)] = p[:, [(1, 2), (0, 2), (0, 1)][e]] / k + e * 0.37
        i += len(q)


def limpa():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    for c in (bpy.data.meshes, bpy.data.materials, bpy.data.images, bpy.data.curves):
        for x in list(c): c.remove(x)
    _nome_real.clear()


def construir(nome, corpo=None, partes=None, centra=True, base=True, filhos=None):
    """Exporta assets/fita02/mod/<nome>.glb. corpo: M ou lista (vira o objeto principal). partes: {objeto: (M, origem)}
    para o que o jogo mexe; filhos: {objeto: pai}. Devolve o deslocamento aplicado."""
    objs = []
    if corpo is not None: objs.append((nome.replace("f02_", ""), junta(corpo), np.zeros(3)))
    for k, (p, o) in (partes or {}).items(): objs.append((k, junta(p), np.array(o, float)))
    a = np.min([m.v.min(0) for _, m, _ in objs], 0); b = np.max([m.v.max(0) for _, m, _ in objs], 0)
    d = np.array([-(a[0] + b[0]) / 2 if centra else 0, -a[1] if base else 0, -(a[2] + b[2]) / 2 if centra else 0])
    bpy.ops.object.select_all(action="DESELECT") if bpy.context.scene.objects else None
    feitos, tris, usados = {}, 0, set()
    for k, m, o in objs:
        m = m.solda(1e-7); m.v = m.v + d; org = o + d if k in (partes or {}) else np.zeros(3)
        _uv_caixa(m); m.v = m.v - org; _para_blender(m)
        ob, mats = _obj(m, k); usados |= set(mats)
        if ob.data.validate(): print("   AVISO: malha corrigida pelo Blender em", nome, k)
        me = ob.data; me.shade_smooth()
        if len(me.loops) == sum(map(len, m.f)): me.normals_split_custom_set(_normais(m).tolist())
        else: print("   AVISO: normais automáticas em", nome, k)
        if m.c is not None:
            at = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT"); at.data.foreach_set("color", m.c.ravel()); me.color_attributes.active_color = at
        ob.location = (org[0], -org[2], org[1]); ob.name = k; ob.select_set(True); feitos[k] = ob; tris += m.tris()
    for f, p in (filhos or {}).items():
        w = feitos[f].location.copy(); feitos[f].parent = feitos[p]; feitos[f].location = w - feitos[p].location
    arq = os.path.join(SAIDA, nome + ".glb")
    antigo = sys.stdout
    bpy.ops.export_scene.gltf(filepath=arq, export_format="GLB", use_selection=True, export_yup=True, export_apply=True, export_animations=False,
                              export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_active_vertex_color_when_no_material=True, export_image_format="AUTO", export_tangents=False)
    sys.stdout = antigo
    _acerta_glb(arq)
    t = b - a
    print("[MOD] %s %.3fx%.3fx%.3f tris=%d kb=%d objs=%s" % (nome, t[0], t[1], t[2], tris, os.path.getsize(arq) // 1024, [k for k, _, _ in objs]))
    for ob in feitos.values(): _some(ob)
    return d


def _acerta_glb(arq):
    """Escreve no JSON do .glb os fatores que o exportador não garante: tinta, alfa, dupla face, rugosidade."""
    d = open(arq, "rb").read(); n = struct.unpack_from("<I", d, 12)[0]; j = json.loads(d[20:20 + n]); resto = d[20 + n:]
    for m in j.get("materials", []):
        nome = _nome_real.get(m["name"], m["name"]); m["name"] = nome; q = _mt.get(nome)
        if not q: continue
        p = m.setdefault("pbrMetallicRoughness", {}); c = cor(q["tinta"])
        p["baseColorFactor"] = [round(float(x), 5) for x in c]; p["roughnessFactor"] = q["rug"]; p["metallicFactor"] = q["metal"]
        m["doubleSided"] = bool(q["dupla"])
        for k in ("alphaMode", "alphaCutoff"): m.pop(k, None)
        if q["alfa"] == "mask": m["alphaMode"] = "MASK"; m["alphaCutoff"] = q["corte"]
        elif q["alfa"] == "blend": m["alphaMode"] = "BLEND"
        if q["emis_img"]: m["emissiveFactor"] = [min(1.0, q["emis"])] * 3
    s = json.dumps(j, separators=(",", ":"), ensure_ascii=False).encode("utf-8"); s += b" " * (-len(s) % 4)
    d = struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(s) + len(resto)) + struct.pack("<II", len(s), 0x4E4F534A) + s + resto
    open(arq, "wb").write(d)


# ------------------------------------------------------------------ roteiro: cada arquivo registra modelos com @modelo
_registro = {}


def modelo(fn):
    _registro[fn.__name__] = fn
    return fn


def rodar():
    """blender -b --python modA_x.py -- [nomes]   sem nomes faz todos."""
    quais = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    quais = [q if q.startswith("f02_") else "f02_" + q for q in quais] or list(_registro)
    ruins = []
    import time, traceback
    for q in quais:
        if q not in _registro: continue
        t = time.time(); limpa(); _mt.clear(); np.random.seed(7)
        try: _registro[q]()
        except Exception: traceback.print_exc(); ruins.append(q)
        print("   %.1fs" % (time.time() - t))
    print("[MOD] fim, falhas:", ruins)
