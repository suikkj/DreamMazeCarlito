# -*- coding: utf-8 -*-
"""kit.py  Bonecos low poly pintados da Fita 02 (Python comum + numba; nao usa Blender).

Cada personagem e feito de PECAS em grade (linhas x colunas): cabeca, mechas, manga, laco, bota... Cada peca tem o seu retangulo no atlas
e um pintor, que recebe a posicao 3D, a normal, a oclusao e a sombra de cada texel e devolve a cor. Nada de corpo escondido por baixo da roupa:
a roupa E o corpo, por isso nao desencaixa nem fura na animacao. As juntas vem de medidas.py; o monta.py veste isso no esqueleto e exporta.

Eixos (Blender): frente = -Y, esquerda do personagem = +X, cima = +Z. Metros."""
import math, os
import numpy as np
from numba import njit, prange
from scipy import ndimage as nd
from scipy.spatial import cKDTree
from PIL import Image
PI, TAU = math.pi, 2 * math.pi
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
DIR = "C:/dm-work/f02/bonecos"; TEX = RAIZ + "/assets/fita02/tex/"
LUZ = np.array([-0.38, -0.72, 0.58]); LUZ = LUZ / np.linalg.norm(LUZ)


# ------------------------------------------------------------------ miudezas
def rgb(h): return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
def norma(v): v = np.asarray(v, float); return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)
def passo(x, a, b): t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def mist(a, b, t): t = np.asarray(t, float); return np.asarray(a) * (1 - t[..., None]) + np.asarray(b) * t[..., None]
def interp(x, xs, ys): return np.interp(x, xs, ys)


def spline(p, n, fecha=False):
    """Catmull-Rom por p (k x d) reamostrada em n pontos a passo igual"""
    p = np.asarray(p, float); k = len(p); q = []
    for i in range(k if fecha else k - 1):
        a, b, c, d = (p[(i + j) % k] if fecha else p[min(max(i + j, 0), k - 1)] for j in (-1, 0, 1, 2))
        for t in np.linspace(0, 1, 24, endpoint=False): q.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    q.append(p[0] if fecha else p[-1]); q = np.array(q); s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))])
    x = np.linspace(0, s[-1], n); return np.stack([np.interp(x, s, q[:, j]) for j in range(p.shape[1])], 1)


_pm = {}
def ruido(p, sem=0):
    """ruido de Perlin 3D em [-1, 1] para um vetor de pontos (... x 3)"""
    if sem not in _pm:
        g = np.random.default_rng(sem); q = g.permutation(256); v = g.normal(size=(256, 3)); _pm[sem] = (np.concatenate([q, q, q]).astype(np.int64), norma(v))
    q, G = _pm[sem]; p = np.asarray(p, float); f0 = p.shape[:-1]; return _perlin(p.reshape(-1, 3), q, G).reshape(f0)


@njit(parallel=True, cache=True, fastmath=True)
def _perlin(p, q, G):
    n = len(p); r = np.empty(n)
    for i in prange(n):
        x, y, z = p[i]; xi, yi, zi = math.floor(x), math.floor(y), math.floor(z); fx, fy, fz = x - xi, y - yi, z - zi; X, Y, Z = int(xi) & 255, int(yi) & 255, int(zi) & 255
        u = fx * fx * fx * (fx * (fx * 6 - 15) + 10); v = fy * fy * fy * (fy * (fy * 6 - 15) + 10); w = fz * fz * fz * (fz * (fz * 6 - 15) + 10); s = 0.0
        for a in range(2):
            for b in range(2):
                for c in range(2):
                    g = G[q[q[q[X + a] + Y + b] + Z + c] & 255]; s += (u if a else 1 - u) * (v if b else 1 - v) * (w if c else 1 - w) * ((fx - a) * g[0] + (fy - b) * g[1] + (fz - c) * g[2])
        r[i] = s * 1.55
    return r


def fbm(p, sem=0, o=3): p = np.asarray(p, float); return sum(ruido(p * 2 ** k, sem + 17 * k) * 0.5 ** k for k in range(o)) / 1.5


# ------------------------------------------------------------------ o corpo que serve de manequim
class Corpo:
    def __init__(s, nome):
        z = np.load("%s/%s_corpo.npz" % (DIR, nome)); s.nome = nome; s.v = z["v"].astype(float); s.f = z["f"]; s.P = z["P"].astype(float); s.nomes = [str(x) for x in z["nomes"]]; s.ix = {n: i for i, n in enumerate(s.nomes)}
        s.J = {str(n): np.array(p) for n, p in zip(z["jn"], z["jv"])}; s.alt = float(z["alt"]); s.k = float(z["k"]); s.cab = z["cab"]; s.olho = z["olho"]
        soma = lambda pre, l: s.P[:, [i for n, i in s.ix.items() if n.endswith("_" + l) and n.startswith(pre)]].sum(1)
        MAO = ("mao_", "polegar", "indicador", "medio", "anelar", "minimo"); s.wb = {l: soma(("braco_", "antebraco") + MAO, l) for l in "ED"}; s.wp = {l: soma(("coxa_", "canela_", "pe_", "artelhos_"), l) for l in "ED"}; s.wm = {l: soma(MAO, l) for l in "ED"}
        s.m_tronco = (s.wb["E"] < 0.5) & (s.wb["D"] < 0.5); s.arv = {}

    def ganha(s, extras):
        """ossos que o corpo nao tem (cabelo solto, camera na mao): [(nome, pai, cabeca, ponta)]. Chamar antes de criar qualquer peca"""
        s.extras = getattr(s, "extras", []) + [(n, pai, np.asarray(a, float), np.asarray(b, float)) for n, pai, a, b in extras]
        for q in extras: s.ix[q[0]] = len(s.nomes); s.nomes.append(q[0])
        s.P = np.concatenate([s.P, np.zeros((len(s.P), len(extras)))], 1)

    def corte(s, c, n, masc):
        """pontos onde o plano (c, n) cruza o corpo, so nos vertices de masc"""
        f = s.f[masc[s.f].all(1)]; d = (s.v - c) @ n; q = []
        for a, b in ((0, 1), (1, 2), (2, 0)):
            i, j = f[:, a], f[:, b]; k = d[i] * d[j] < 0; i, j = i[k], j[k]; t = d[i] / (d[i] - d[j]); q.append(s.v[i] + (s.v[j] - s.v[i]) * t[:, None])
        return np.concatenate(q)

    def raio(s, c, n, u, masc, ang, casco=False, rmax=9.0):
        """raio do corpo em cada angulo (a partir de u, girando para n x u)"""
        c, n = np.asarray(c, float), norma(n); u = norma(np.asarray(u, float) - np.dot(u, n) * n); w = np.cross(n, u); p = s.corte(c, n, masc) - c; x, y = p @ u, p @ w; r = np.hypot(x, y); k = r < rmax; x, y, r = x[k], y[k], r[k]; ang = np.asarray(ang, float)
        if len(r) < 4: return np.full(len(ang), 0.05)
        if casco:
            a = np.arange(180) * TAU / 180; h = (np.stack([x, y], 1) @ np.stack([np.cos(a), np.sin(a)])).max(0); q = np.stack([h[(np.arange(180) + j) % 180] / math.cos(TAU * j / 180) for j in range(-30, 31)]).min(0); return np.interp(ang % TAU, np.append(a, TAU), np.append(q, q[0]))
        b = np.zeros(72); i = ((np.arctan2(y, x) % TAU) / TAU * 72).astype(int) % 72; np.maximum.at(b, i, r); ok = b > 0; a = (np.arange(72) + 0.5) * TAU / 72; b = np.interp(a, np.concatenate([a[ok] - TAU, a[ok], a[ok] + TAU]), np.tile(b[ok], 3))
        b = nd.gaussian_filter1d(b, 1.2, mode="wrap"); return np.interp(ang % TAU, np.concatenate([a - TAU, a, a + TAU]), np.tile(b, 3))

    def pesos(s, v, masc=None, k=10, chave=None):
        """peso de um ponto = media dos vertices do corpo mais proximos"""
        ch = chave or (None if masc is None else masc.tobytes()); 
        if ch not in s.arv: i = np.arange(len(s.v)) if masc is None else np.flatnonzero(masc); s.arv[ch] = (cKDTree(s.v[i]), i)
        t, i = s.arv[ch]; v = np.asarray(v, float); d, q = t.query(v.reshape(-1, 3), k=k); w = 1 / (d + 0.004) ** 2; P = (s.P[i[q]] * w[..., None]).sum(1) / w.sum(1)[:, None]; return P.reshape(*v.shape[:-1], -1)

    def rigido(s, forma, **osso):
        """pesos iguais para a peca toda: rigido((l, c), cabeca=1)"""
        P = np.zeros((*forma, len(s.nomes)))
        for n, w in osso.items(): P[..., s.ix[n]] = w
        return P


# ------------------------------------------------------------------ peca em grade
class Peca:
    """G: linhas x colunas x 3. fecha: a ultima coluna emenda na primeira. P: pesos (linhas x colunas x ossos).
    dens: texels por metro. lisa: angulo (graus) acima do qual a quina fica dura. fora: para onde olha uma peca aberta."""
    def __init__(s, nome, G, P, pinta, mat="0.8|0|0", fecha=True, dens=900, lisa=48, fora=None, dupla=False, us=None, vs=None, N=None, tampa=(False, False), extra=None, sombra=True):
        G = np.asarray(G, float); P = np.asarray(P, float)
        for i, t in enumerate(tampa):
            if t:      # fecha a ponta num ponto
                l = 0 if i == 0 else -1; c = np.repeat(G[l].mean(0)[None, None], G.shape[1], 1) + (0 if t is True else np.asarray(t, float)); G = np.concatenate([c, G] if i == 0 else [G, c]); P = np.concatenate([P[l][None], P] if i == 0 else [P, P[l][None]])
                if vs is not None: vs = np.concatenate([[vs[0]], vs]) if i == 0 else np.concatenate([vs, [vs[-1]]])
        assert np.isfinite(G).all() and np.abs(G).max() < 5, "ponto solto na peca " + nome
        if fecha: G = np.concatenate([G, G[:, :1]], 1); P = np.concatenate([P, P[:, :1]], 1)
        s.nome, s.G, s.P, s.pinta, s.mat, s.fecha, s.lisa, s.dupla, s.extra, s.sombra = nome, G, P, pinta, mat, fecha, lisa, dupla, extra or {}, sombra; R, C, _ = G.shape
        du = np.linalg.norm(np.diff(G, axis=1), axis=2); dv = np.linalg.norm(np.diff(G, axis=0), axis=2)
        if us is None: a = np.concatenate([[0], np.cumsum(np.maximum(du.mean(0), 1e-5))]); us = a / a[-1]
        if vs is None: a = np.concatenate([[0], np.cumsum(np.maximum(dv.mean(1), 1e-5))]); vs = a / a[-1]
        s.us, s.vs = np.asarray(us, float), np.asarray(vs, float); s.lu, s.lv = float(du.sum(1).max()), float(dv.sum(0).max()); s.dens = dens
        q = [];      # triangulos: a diagonal mais curta de cada quadrado
        for i in range(R - 1):
            for j in range(C - 1):
                a, b, c, d = i * C + j, i * C + j + 1, (i + 1) * C + j + 1, (i + 1) * C + j; A, B, C_, D = (G[i, j], G[i, j + 1], G[i + 1, j + 1], G[i + 1, j]); dg = np.linalg.norm(A - C_) <= np.linalg.norm(B - D) + 1e-7
                for t in (((a, b, c), (a, c, d)) if dg else ((a, b, d), (b, c, d))): q.append(t)
        T = np.array(q, np.int32); V = G.reshape(-1, 3); n = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); ar = np.linalg.norm(n, axis=1); T = T[ar > 1e-10]; n = n[ar > 1e-10]
        m = V[T].mean(1); fo = (n * (m - V.mean(0))).sum() if fora is None else (n * (np.asarray(fora, float) if np.ndim(fora) == 1 else fora(m))).sum()
        if fo < 0: T = T[:, ::-1].copy(); n = -n
        s.T, s.V = T, V; s._normais(n, N)

    def _normais(s, n, N):
        """normal por canto: soma as faces vizinhas (mesmo lugar) que fazem menos de `lisa` graus com esta; N fixa tudo"""
        s.nf = norma(n)
        if N is not None: s.NC = np.asarray(N, float).reshape(-1, 3)[s.T]; s.NG = np.asarray(N, float); return
        _, ig = np.unique(np.round(s.V * 2e4).astype(np.int64), axis=0, return_inverse=True); ig = ig.ravel(); s.NC = _cantos(s.T, ig, n, s.nf, math.cos(math.radians(s.lisa)), int(ig.max()) + 1)
        A = np.zeros((int(ig.max()) + 1, 3)); [np.add.at(A, ig[s.T[:, k]], n) for k in range(3)]; s.NG = norma(A)[ig].reshape(s.G.shape)

    def carta(s, h, w, m):
        """posicao, normal e parametros de cada texel (com m texels de sobra em volta)"""
        i = np.clip((np.arange(-m, h + m) + 0.5) / h, 0, 1); j = np.clip((np.arange(-m, w + m) + 0.5) / w, 0, 1); R, C, _ = s.G.shape
        l = np.clip(np.searchsorted(s.vs, i, "right") - 1, 0, R - 2); c = np.clip(np.searchsorted(s.us, j, "right") - 1, 0, C - 2); b = (i - s.vs[l]) / np.maximum(s.vs[l + 1] - s.vs[l], 1e-9); a = (j - s.us[c]) / np.maximum(s.us[c + 1] - s.us[c], 1e-9)
        L, K = l[:, None], c[None, :]; a, b = np.clip(a, 0, 1)[None, :, None], np.clip(b, 0, 1)[:, None, None]; bl = lambda X: (X[L, K] * (1 - a) + X[L, K + 1] * a) * (1 - b) + (X[L + 1, K] * (1 - a) + X[L + 1, K + 1] * a) * b
        A, B, D, E = s.G[L, K], s.G[L, K + 1], s.G[L + 1, K + 1], s.G[L + 1, K]; dg = (np.linalg.norm(A - D, axis=2) <= np.linalg.norm(B - E, axis=2) + 1e-7)[..., None]
        p1 = np.where(a >= b, A + (B - A) * a + (D - B) * b, A + (D - E) * a + (E - A) * b); p2 = np.where(a + b <= 1, A + (B - A) * a + (E - A) * b, D + (E - D) * (1 - a) + (B - D) * (1 - b)); P = np.where(dg, p1, p2)
        return P.astype(np.float32), norma(bl(s.NG)).astype(np.float32), np.broadcast_to(j[None], (len(i), len(j))), np.broadcast_to(i[:, None], (len(i), len(j)))


@njit(cache=True)
def _cantos(T, ig, n, nf, lim, ng):
    cont = np.zeros(ng + 1, np.int64)
    for t in range(len(T)):
        for k in range(3): cont[ig[T[t, k]] + 1] += 1
    ini = np.cumsum(cont); pos = ini[:-1].copy(); viz = np.empty(ini[-1], np.int64)
    for t in range(len(T)):
        for k in range(3): g = ig[T[t, k]]; viz[pos[g]] = t; pos[g] += 1
    out = np.empty((len(T), 3, 3))
    for t in range(len(T)):
        for k in range(3):
            g = ig[T[t, k]]; s = np.zeros(3)
            for q in range(ini[g], ini[g + 1]):
                u = viz[q]
                if nf[t, 0] * nf[u, 0] + nf[t, 1] * nf[u, 1] + nf[t, 2] * nf[u, 2] >= lim: s += n[u]
            l = math.sqrt((s * s).sum()); out[t, k] = s / l if l > 1e-12 else nf[t]
    return out


# ------------------------------------------------------------------ oclusao e sombra por voxel
@njit(parallel=True, cache=True, fastmath=True)
def _oclui(P, N, vox, o, h, dirs, passos):
    n = len(P); r = np.empty(n, np.float32); X, Y, Z = vox.shape; ult = passos[-1]
    for i in prange(n):
        nx, ny, nz = N[i]; ax, ay, az = (0.0, 0.0, 1.0) if abs(nz) < 0.9 else (1.0, 0.0, 0.0); ux, uy, uz = ny * az - nz * ay, nz * ax - nx * az, nx * ay - ny * ax; l = math.sqrt(ux * ux + uy * uy + uz * uz) + 1e-9; ux /= l; uy /= l; uz /= l; wx, wy, wz = ny * uz - nz * uy, nz * ux - nx * uz, nx * uy - ny * ux; oc = 0.0
        for d in range(len(dirs)):
            a, b, c = dirs[d]; vx, vy, vz = ux * a + wx * b + nx * c, uy * a + wy * b + ny * c, uz * a + wz * b + nz * c
            for q in range(len(passos)):
                t = passos[q]; x, y, z = int((P[i, 0] + vx * t - o[0]) / h), int((P[i, 1] + vy * t - o[1]) / h), int((P[i, 2] + vz * t - o[2]) / h)
                if x < 0 or y < 0 or z < 0 or x >= X or y >= Y or z >= Z: break
                if vox[x, y, z]: oc += 1.0 - 0.75 * t / ult; break
        r[i] = 1.0 - oc / len(dirs)
    return r


@njit(parallel=True, cache=True, fastmath=True)
def _sombra(P, vox, o, h, d, t0, t1, dt):
    n = len(P); r = np.zeros(n, np.float32); X, Y, Z = vox.shape
    for i in prange(n):
        t = t0
        while t < t1:
            x, y, z = int((P[i, 0] + d[0] * t - o[0]) / h), int((P[i, 1] + d[1] * t - o[1]) / h), int((P[i, 2] + d[2] * t - o[2]) / h)
            if x < 0 or y < 0 or z < 0 or x >= X or y >= Y or z >= Z: break
            if vox[x, y, z]: r[i] = 1.0; break
            t += dt
    return r


# ------------------------------------------------------------------ o boneco
IMPORT = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=2
compress/high_quality=true
mipmaps/generate=true
detect_3d/compress_to=0
"""


IMPORT_FOLHA = """[remap]

importer="2d_array_texture"
type="CompressedTexture2DArray"

[params]

compress/mode=2
compress/high_quality=true
mipmaps/generate=true
slices/horizontal=%d
slices/vertical=%d
"""


class Contexto: pass


class Boneco:
    def __init__(s, nome, corpo=None): s.nome = nome; s.c = corpo if hasattr(corpo, "J") else Corpo(corpo or nome); s.J = s.c.J; s.k = s.c.k; s.pecas = []; s.lado = 2048; s.anexos = {}
    def poe(s, *ps): s.pecas += [p for p in ps if p is not None]; return ps[0] if len(ps) == 1 else ps

    def _empacota(s, m=5):
        """prateleiras; reduz tudo por igual ate caber no atlas"""
        k = 1.0
        while True:
            tam = [(max(6, int(round(p.lv * p.dens * k))), max(6, int(round(p.lu * p.dens * k)))) for p in s.pecas]; tam = [(min(h, s.lado - 2 * m - 2), min(w, s.lado - 2 * m - 2)) for h, w in tam]; x = y = al = 0; r = [None] * len(tam); ok = True
            for i in sorted(range(len(tam)), key=lambda q: -tam[q][0]):
                h, w = tam[i][0] + 2 * m, tam[i][1] + 2 * m
                if x + w > s.lado: x = 0; y += al; al = 0
                if y + h > s.lado: ok = False; break
                r[i] = (x + m, y + m, tam[i][1], tam[i][0]); x += w; al = max(al, h)
            if ok: s.esc_uv = k; return r
            k *= 0.965

    def assa(s, m=5, voxel=0.003, verbo=True):
        """atlas: posicao de cada texel -> oclusao e sombra -> pintores"""
        ret = s._empacota(m); s.ret = ret; dados = [p.carta(r[3], r[2], m) for p, r in zip(s.pecas, ret)]; tudo = np.concatenate([d[0].reshape(-1, 3)[::2] for d in dados]); o = tudo.min(0) - 0.03; D = np.ceil((tudo.max(0) + 0.03 - o) / voxel).astype(int); vox, cab = np.zeros(D, np.uint8), np.zeros(D, np.uint8); duas = any(p.extra.get("so_na") for p in s.pecas); vox_f = np.zeros(D, np.uint8) if duas else vox      # duas cabecas no mesmo lugar (a do olho e a da foto): uma nao sombreia a outra
        for p, d in zip(s.pecas, dados):
            q = ((d[0].reshape(-1, 3) - o) / voxel).astype(int)
            if not p.extra.get("so_na"): vox[q[:, 0], q[:, 1], q[:, 2]] = 1
            if duas and not p.extra.get("some_na"): vox_f[q[:, 0], q[:, 1], q[:, 2]] = 1
            if p.extra.get("cabelo"): cab[q[:, 0], q[:, 1], q[:, 2]] = 1
        g = np.random.default_rng(3); nd_ = 28; a = (np.arange(nd_) + 0.5) / nd_; z = np.sqrt(1 - a * 0.97); f = np.arange(nd_) * 2.39996; dirs = np.stack([np.sqrt(1 - z * z) * np.cos(f), np.sqrt(1 - z * z) * np.sin(f), z], 1); ps = np.array([0.0065, 0.009, 0.012, 0.016, 0.021, 0.028, 0.038, 0.052, 0.070, 0.095, 0.13])
        T = np.zeros((s.lado, s.lado, 3), np.float32); sl = np.array([0.10, -0.62, 0.78]); sl /= np.linalg.norm(sl)
        for p, r, (P, N, U, V) in zip(s.pecas, ret, dados):
            c = Contexto(); c.P, c.N, c.u, c.v, c.peca, c.b = P, N, U, V, p, s; c.um, c.vm = U * p.lu, V * p.lv; c.px = r[3] / max(p.lv, 1e-6); sub = max(1, int(c.px / 700)); H, W = U.shape
            pa, na = P[::sub, ::sub], N[::sub, ::sub]; q = _oclui(pa.reshape(-1, 3), na.reshape(-1, 3), vox_f if p.extra.get("so_na") else vox, o, voxel, dirs, ps).reshape(pa.shape[:2]); q = nd.gaussian_filter(q, max(0.8, 0.004 * c.px / sub)); c.ao = np.clip(nd.zoom(q, (H / q.shape[0], W / q.shape[1]), order=1, grid_mode=True, mode="nearest"), 0, 1) if sub > 1 else q
            c.franja = np.zeros((H, W), np.float32)
            if p.extra.get("recebe"): c.franja = nd.gaussian_filter(_sombra(P.reshape(-1, 3), cab, o, voxel, sl, 0.004, 0.034, 0.0022).reshape(H, W), 0.0026 * c.px)
            cor = np.clip(p.pinta(c), 0, 1); T[r[1] - m:r[1] + r[3] + m, r[0] - m:r[0] + r[2] + m] = cor
            if p.extra.get("recebe"): s.ctx_rosto = (p, r, c, m)
        s.tex = T; s._malha(); 
        if verbo: print("[boneco] %s: %d pecas, %d tris, atlas %d, escala %.2f" % (s.nome, len(s.pecas), len(s.tri), s.lado, s.esc_uv), flush=True)
        return s

    def humores(s, camadas, corte, lagrima, tam=(1024, 768), col=4):
        """a cabeca pintada em cada humor, numa folha so (Texture2DArray no Godot). camadas: [(nome de cima, nome de baixo, pintor)].
        Olhos e boca trocam separados: `corte` e a altura (mm da cabeca) em que uma metade emenda na outra. lagrima(x, z) -> (hora, forma)"""
        import json
        p, r, c, m = s.ctx_rosto; q = s.cab.mm(c.P); hora, forma = lagrima(q[..., 0], q[..., 2]); fr = passo(-c.N[..., 1], 0.0, 0.35) * (q[..., 1] < 10); W, H = tam; lin = (len(camadas) + col - 1) // col; F = Image.new("RGBA", (W * col, H * lin))
        for i, (_, _, pinta) in enumerate(camadas):
            a = {0: hora, 1: forma * fr}.get(i, np.ones_like(hora)); im = np.concatenate([np.clip(pinta(c), 0, 1), np.clip(a, 0, 1)[..., None]], 2); im = Image.fromarray((im * 255 + 0.5).astype(np.uint8), "RGBA"); a_ = im.getchannel("A").resize(tam, Image.LANCZOS); im = im.convert("RGB").resize(tam, Image.LANCZOS); im.putalpha(a_); F.paste(im, ((i % col) * W, (i // col) * H))
        arq = TEX + "rosto_%s.png" % s.nome; F.save(arq); open(arq + ".import", "w", newline="\n").write(IMPORT_FOLHA % (col, lin)) if not os.path.exists(arq + ".import") else None
        zl = s.cab.linhas_z * 1.0; k = float(np.interp(-corte, -zl, p.vs[1:1 + len(zl)] if len(p.vs) > len(zl) else p.vs[:len(zl)])); alt = r[3] + 2 * m; dados = RAIZ + "/data/fita02/rostos.json"; J = json.load(open(dados, encoding="utf-8")) if os.path.exists(dados) else {}
        J[s.nome] = dict(ret=[round(x / s.lado, 7) for x in (r[0] - m, r[1] - m, r[2] + 2 * m, alt)], corte=round((k * r[3] + m) / alt, 5), cima={n: i for i, (n, _, _) in enumerate(camadas) if n}, baixo={n: i for i, (_, n, _) in enumerate(camadas) if n})
        open(dados, "w", encoding="utf-8", newline="\n").write(json.dumps(J, ensure_ascii=False, indent=1) + "\n"); print("[boneco] %s: %d humores, folha %dx%d" % (s.nome, len(camadas), F.size[0], F.size[1]), flush=True); return F

    def _malha(s):
        """junta as pecas: um vertice por (ponto, normal)"""
        V, N, U, P, T, M, mats, d = [], [], [], [], [], [], [], 0; s.solta, s.nomes_solta = [], []
        for p, r in zip(s.pecas, s.ret):
            uv = np.stack(np.meshgrid(p.us, p.vs), 2).reshape(-1, 2); uv = (uv * [r[2], r[3]] + [r[0], r[1]]) / s.lado; ch = np.concatenate([p.T.reshape(-1, 1).astype(np.int64), np.round(p.NC.reshape(-1, 3) * 64).astype(np.int64)], 1); u, ind, inv = np.unique(ch, axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); iv = u[:, 0]
            v = p.V[iv]; n = p.NC.reshape(-1, 3)[ind]; t = inv.reshape(-1, 3); pw = p.P.reshape(-1, p.P.shape[-1])[iv]; copias = [(v, n, t)] + ([(v - n * 0.0006, -n, t[:, ::-1])] if p.dupla else [])
            pm = s.classe(p.mat)
            if pm not in mats: mats.append(pm)
            for a, b, c in copias: V.append(a); N.append(b); U.append(uv[iv]); P.append(pw); T.append(c + d); M += [mats.index(pm)] * len(c); d += len(a); so = p.extra.get("objeto"); s.nomes_solta += [so] if so and so not in s.nomes_solta else []; s.solta += [s.nomes_solta.index(so) + 1 if so else 0] * len(c)
        s.V, s.N, s.U, s.P, s.tri, s.M, s.mats = np.concatenate(V), np.concatenate(N), np.concatenate(U), np.concatenate(P), np.concatenate(T).astype(np.int32), np.array(M, np.int32), mats

    @staticmethod
    def classe(m):
        """junta brilhos quase iguais: menos superficies por boneco. A pele (0.62) fica separada, porque o Campo escurece so ela"""
        p = m.split("|")
        if p[0] in ("vidro", "liso") or p[0] == "0.62" or float(p[2]) > 0: return m
        a, me = float(p[0]), float(p[1]); return "0.28|0.65|0" if me >= 0.45 else ("0.4|0.22|0" if me > 0.05 else "%s|0|0" % min((0.12, 0.25, 0.38, 0.55, 0.85), key=lambda x: abs(x - a - 1e-6)))

    def salva(s, textura=True):
        P = s.P; o4 = np.sort(P, 1)[:, -4][:, None]; P = np.where(P < np.maximum(o4, 0.01), 0, P); P = P / np.maximum(P.sum(1, keepdims=True), 1e-9)
        np.savez_compressed("%s/%s_malha.npz" % (DIR, s.nome), V=s.V.astype(np.float32), N=s.N.astype(np.float32), U=s.U.astype(np.float32), P=P.astype(np.float32), T=s.tri, M=s.M, mats=np.array([m if m.split("|")[0] in ("vidro", "liso") else "bon|%s|%s" % (s.nome, m) for m in s.mats]), nomes=np.array(s.c.nomes), solta=np.array(s.solta, np.int32), nomes_solta=np.array(s.nomes_solta, dtype="U32"), extras=np.array([[n, pai, *["%.6f" % x for x in (*a, *b)]] for n, pai, a, b in getattr(s.c, "extras", [])] or np.zeros((0, 8), "U8")), pontos=np.array([[k, *["%.6f" % x for x in v]] for k, v in s.anexos.items()]) if s.anexos else np.zeros((0, 4), "U8"))
        if textura:
            im = Image.fromarray((np.clip(s.tex, 0, 1) * 255 + 0.5).astype(np.uint8)); arq = TEX + "bon_%s.jpg" % s.nome; mao = os.path.join(os.path.dirname(os.path.abspath(__file__)), "pintadas", "bon_%s.png" % s.nome)
            if os.path.exists(mao): im = Image.open(mao).convert("RGB").resize(im.size, Image.LANCZOS); print("[bon] %s com a pintura feita a mao" % s.nome, flush=True)
            im.save(arq, quality=94, subsampling=0)
            if not os.path.exists(arq + ".import"): open(arq + ".import", "w", newline="\n").write(IMPORT)
        return s


# ------------------------------------------------------------------ ver sem abrir nada
@njit(cache=True)
def _raster(S, T, W, H):
    zb = np.full((H, W), 1e9); ib = np.full((H, W), -1, np.int32); ba = np.zeros((H, W, 3))
    for t in range(len(T)):
        a, b, c = S[T[t, 0]], S[T[t, 1]], S[T[t, 2]]
        if a[2] < 0.02 or b[2] < 0.02 or c[2] < 0.02: continue
        ar = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
        if ar >= 0: continue
        x0, x1 = max(0, int(min(a[0], b[0], c[0]))), min(W - 1, int(max(a[0], b[0], c[0])) + 1); y0, y1 = max(0, int(min(a[1], b[1], c[1]))), min(H - 1, int(max(a[1], b[1], c[1])) + 1)
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                px, py = x + 0.5, y + 0.5; w0 = ((b[0] - px) * (c[1] - py) - (b[1] - py) * (c[0] - px)) / ar; w1 = ((c[0] - px) * (a[1] - py) - (c[1] - py) * (a[0] - px)) / ar; w2 = 1 - w0 - w1
                if w0 < 0 or w1 < 0 or w2 < 0: continue
                iz = w0 / a[2] + w1 / b[2] + w2 / c[2]; z = 1 / iz
                if z < zb[y, x]: zb[y, x] = z; ib[y, x] = t; ba[y, x, 0] = w0 / a[2] * z; ba[y, x, 1] = w1 / b[2] * z; ba[y, x, 2] = w2 / c[2] * z
    return zb, ib, ba


def ver(b, arq, vistas, tam=(520, 900), fundo="8f8a84", col=None, fov=24.0, luz=1.0, fio=False, V=None, N=None):
    """vistas: [(giro, altura do olhar em graus, centro (x, y, z) ou None, altura vista em metros)]. giro 0 = de frente"""
    W, H = tam[0] * 2, tam[1] * 2; im = []; V = b.V if V is None else V; N = b.N if N is None else N; tx = b.tex.astype(float) ** 2.2
    for g, e, ct, alt in vistas:
        ct = np.array([0, 0, b.c.alt * 0.5]) if ct is None else np.asarray(ct, float); alt = alt or b.c.alt * 1.12; g, e = math.radians(g), math.radians(e); f = np.array([math.sin(g) * math.cos(e), -math.cos(g) * math.cos(e), math.sin(e)]); d = alt / 2 / math.tan(math.radians(fov / 2)); o = ct + f * d; z = -f; x = norma(np.cross(z, [0, 0, 1.0])); y = np.cross(x, z)
        q = V - o; zc = q @ z; fo = H / 2 / math.tan(math.radians(fov / 2)); S = np.stack([W / 2 + q @ x / zc * fo, H / 2 - q @ y / zc * fo, zc], 1); zb, ib, ba = _raster(S, b.tri, W, H); m = ib >= 0; t = b.tri[ib[m]]; w = ba[m]
        uv = (b.U[t] * w[..., None]).sum(1) * b.lado - 0.5; n = norma((N[t] * w[..., None]).sum(1)); cor = np.stack([nd.map_coordinates(tx[..., k], [uv[:, 1], uv[:, 0]], order=1, mode="nearest") for k in range(3)], 1)
        l1 = norma(x * -0.55 + y * 0.65 - z * 0.75); l2 = norma(x * 0.9 + y * 0.1 - z * -0.2); k = np.clip(n @ l1 * 0.5 + 0.5, 0, 1) ** 1.6; r = np.clip(n @ l2, 0, 1) ** 2; I = np.zeros((H, W, 3)); I[:] = rgb(fundo) ** 2.2; I[m] = cor * ((0.34 + 0.95 * k) * luz)[:, None] * [1.0, 0.985, 0.96] + cor * (0.22 * r * luz)[:, None] * [0.8, 0.9, 1.1]
        if fio: bd = np.zeros((H, W), bool); u = (ba.min(2) < 0.035) & m; bd |= u; I[bd] = I[bd] * 0.45 + 0.02
        I = np.clip(I, 0, 1) ** (1 / 2.2); im.append(np.asarray(Image.fromarray((I * 255).astype(np.uint8)).resize(tam, Image.LANCZOS)))
    c = col or len(im); im += [np.full_like(im[0], 60)] * (-len(im) % c); A = np.concatenate([np.concatenate(im[i:i + c], 1) for i in range(0, len(im), c)]); Image.fromarray(A).save(arq, quality=94); return A.shape
