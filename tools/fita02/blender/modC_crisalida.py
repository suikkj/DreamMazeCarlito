"""A Crisálida da Fita 02 (f02_crisalida): casulo de 3,6 m, escultura por campo de distância.

Ideia da forma: uma ninfa de cigarra enraizada no chão. Capuz curvado para a frente, anéis de quitina nas costas e duas
asas de cigarra dobradas na frente, que são as portas. A costura entre as asas deixa sair a luz de dentro.

  blender -b --python tools/fita02/blender/modC_crisalida.py -- densa      esculpe e guarda em TMP/cris_densa.npz
  ... -- previa [az:el:dist:altura:fov;...]                                render rápido da malha densa (Cycles)
  ... -- final                                                              reduz, abre UV, assa e exporta
Sem argumento faz densa + final.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modC_lib import *

ALT = 3.6
F32 = np.float32
R_ = semente(41)

# ------------------------------------------------------------------ forma base: raio por altura e eixo torto
#            z     lado  frente costas  eixo_x eixo_y
TAB = np.array([
    (-0.40, 0.98, 0.88, 0.92, 0.00, 0.00), (0.00, 0.74, 0.66, 0.70, 0.00, 0.00), (0.16, 0.585, 0.52, 0.56, 0.00, 0.00), (0.42, 0.515, 0.47, 0.51, 0.00, 0.005), (0.80, 0.60, 0.55, 0.58, 0.00, 0.02),
    (1.20, 0.715, 0.64, 0.66, 0.00, 0.035), (1.60, 0.80, 0.695, 0.70, 0.00, 0.045), (2.00, 0.835, 0.70, 0.725, 0.00, 0.045), (2.30, 0.80, 0.65, 0.70, 0.00, 0.035),
    (2.58, 0.665, 0.545, 0.61, 0.00, 0.01), (2.82, 0.50, 0.44, 0.50, 0.00, -0.03), (3.02, 0.39, 0.365, 0.405, 0.005, -0.08), (3.20, 0.295, 0.285, 0.315, 0.015, -0.145),
    (3.36, 0.205, 0.20, 0.22, 0.03, -0.225), (3.48, 0.125, 0.125, 0.135, 0.05, -0.30), (3.565, 0.055, 0.055, 0.06, 0.068, -0.36), (3.60, 0.012, 0.012, 0.012, 0.078, -0.385)])
_S = suaviza(TAB, 40); ZF = np.arange(-0.4, ALT + 0.001, 0.002)
_T = [np.interp(ZF, _S[:, 0], _S[:, k]).astype(F32) for k in range(1, 6)]
_drz = np.gradient(_T[1], ZF); _dcy = np.gradient(_T[4], ZF); _G = (1 / np.sqrt(1 + np.minimum(np.abs(_drz), 6) ** 2)).astype(F32)


def tab(k, z):
    t = _G if k == 5 else _T[k]; i = np.clip((z + 0.4) / 0.002, 0, len(ZF) - 1.001); j = i.astype(np.int32); f = (i - j).astype(F32); return t[j] * (1 - f) + t[j + 1] * f


def ss(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


def polar(x, y, z): dx, dy = x - tab(3, z), y - tab(4, z); return np.arctan2(dx, -dy), np.sqrt(dx * dx + dy * dy)


def raio(th, z):
    s, c = np.abs(np.sin(th)), np.cos(th); rx = np.maximum(tab(0, z), 2e-3); k = ss(-0.35, 0.35, c); ry = np.maximum(tab(2, z) * (1 - k) + tab(1, z) * k, 2e-3)
    return ((s / rx) ** 2.2 + (np.abs(c) / ry) ** 2.2) ** (-1 / 2.2)


def ponto(th, z, fora=0.0):
    th, z = np.asarray(th, F32), np.asarray(z, F32); r = raio(th, z) + fora; return np.stack([tab(3, z) + r * np.sin(th), tab(4, z) - r * np.cos(th), z], -1).astype(float)


# ------------------------------------------------------------------ contorno das asas (portas), em amêndoa
Z0, Z1 = 0.40, 2.90
_q = np.clip((ZF - Z0) / (Z1 - Z0), 0, 1); _W = 0.735 * np.sin(math.pi * _q ** 0.92) ** 0.78
_W = np.where(ZF < Z0, (ZF - Z0) * 1.3, np.where(ZF > Z1, (Z1 - ZF) * 1.3, _W)); _dW = np.clip(np.abs(np.gradient(_W, ZF)), 0, 2.2)


def larg(z): return np.interp(z, ZF, _W).astype(F32)
def borda(th, z, r): return ((np.abs(th) * r - larg(z)) / np.sqrt(1 + np.interp(z, ZF, _dW) ** 2)).astype(F32)     # > 0 fora da asa
def costura(z): return (0.013 * ruido(z * 2.3, 3.1, 0.7) + 0.007 * ruido(z * 7.1, 1.7, 5.2)).astype(F32)
def fresta(z): q = (z - Z0) / (Z1 - Z0); return (0.006 + 0.024 * np.clip(np.sin(math.pi * np.clip(q, 0, 1)), 0, 1) ** 0.7 * (1 + 0.5 * ruido(z * 4.3, 8.8, 2.2))).astype(F32)


# ------------------------------------------------------------------ mapas de relevo em (ângulo, altura), 2 mm
NT, DZ = 2624, 0.002
NZ = int(3.66 / DZ); TH = (np.arange(NT) / NT * TAU - math.pi).astype(F32)[:, None]; ZZ = (np.arange(NZ) * DZ).astype(F32)[None]
Rm = raio(TH, ZZ); Am = TH * Rm; Em = borda(TH, ZZ, Rm)


def amostra(M, th, z):
    u = (th + math.pi) / TAU * NT; v = np.clip(z / DZ, 0, NZ - 1.001); i = np.floor(u).astype(np.int32); fu = (u - i).astype(F32); i %= NT; k = (i + 1) % NT; j = v.astype(np.int32); fv = (v - j).astype(F32)
    return (M[i, j] * (1 - fu) + M[k, j] * fu) * (1 - fv) + (M[i, j + 1] * (1 - fu) + M[k, j + 1] * fu) * fv


def risca(M, pts, alto, larg_, soma=False):
    """Nervura de perfil redondo ao longo de pontos (arco em m a partir da frente, z). alto e larg_ por ponto."""
    P = np.asarray(pts, float); n = len(P); H = np.broadcast_to(np.asarray(alto, float), (n,)); W = np.broadcast_to(np.asarray(larg_, float), (n,))
    for i in range(n - 1):
        (a0, z0), (a1, z1) = P[i], P[i + 1]; w = max(W[i], W[i + 1]) * 1.02; zm = (z0 + z1) / 2; r = float(raio(F32(0.5 * (a0 + a1) / 0.7), F32(zm)))
        j0, j1 = int(max((min(z0, z1) - w) / DZ, 0)), int(min((max(z0, z1) + w) / DZ + 2, NZ)); t0, t1 = (min(a0, a1) - w) / r, (max(a0, a1) + w) / r
        i0, i1 = int((t0 + math.pi) / TAU * NT) - 1, int((t1 + math.pi) / TAU * NT) + 2; ii = np.arange(i0, i1) % NT
        if j1 <= j0: continue
        A = Am[np.ix_(ii, np.arange(j0, j1))]; A = np.where(A - (a0 + a1) / 2 > 2.2, A - TAU * r, np.where(A - (a0 + a1) / 2 < -2.2, A + TAU * r, A)); Z = ZZ[:, j0:j1]
        dx, dz = a1 - a0, z1 - z0; L = max(dx * dx + dz * dz, 1e-12); t = np.clip(((A - a0) * dx + (Z - z0) * dz) / L, 0, 1); d = np.sqrt((A - a0 - t * dx) ** 2 + (Z - z0 - t * dz) ** 2)
        ww = W[i] + t * (W[i + 1] - W[i]); hh = H[i] + t * (H[i + 1] - H[i]); q = np.clip(1 - (d / ww) ** 2, 0, 1); v = hh * q * np.sqrt(q)
        ix = np.ix_(ii, np.arange(j0, j1)); M[ix] = np.maximum(M[ix], v)


# ------------------------------------------------------------------ tubos 3D (veias, raízes, estais, espinhos)
class Tubos:
    def __init__(s): s.a, s.b, s.ra, s.rb, s.id, s.n = [], [], [], [], [], 0
    def add(s, P, R):
        P = np.asarray(P, float); R = np.broadcast_to(np.asarray(R, float), (len(P),)); s.a += list(P[:-1]); s.b += list(P[1:]); s.ra += list(R[:-1]); s.rb += list(R[1:]); s.id += [s.n] * (len(P) - 1); s.n += 1
    def fecha(s):
        s.a, s.b = np.array(s.a, F32).reshape(-1, 3), np.array(s.b, F32).reshape(-1, 3); s.ra, s.rb, s.id = np.array(s.ra, F32), np.array(s.rb, F32), np.array(s.id)
        rm = np.maximum(s.ra, s.rb)[:, None]; s.lo, s.hi = np.minimum(s.a, s.b) - rm, np.maximum(s.a, s.b) + rm; return s
    def d(s, x, y, z, k=0.03, marg=0.07):
        """Distância unida com fusão k entre tubos diferentes."""
        lo = np.array([x.min(), y.min(), z.min()]) - marg - k; hi = np.array([x.max(), y.max(), z.max()]) + marg + k
        I = np.nonzero(((s.lo <= hi) & (s.hi >= lo)).all(1))[0]; r = None; at = -1; dt = None
        for i in I:
            d = sd_capsula(x, y, z, s.a[i], s.b[i], s.ra[i], s.rb[i])
            if s.id[i] != at:
                if dt is not None: r = dt if r is None else smin(r, dt, k)
                at, dt = s.id[i], d
            else: dt = np.minimum(dt, d)
        if dt is not None: r = dt if r is None else smin(r, dt, k)
        return r


def onda(t, s, f=1.0): return float(ruido(F32(t * f + 11.3 * s), F32(4.7 * s), F32(0.37 * s)))


# ------------------------------------------------------------------ relevos
def relevo_corpo():
    H = np.zeros((NT, NZ), F32); zl = [0.30, 0.66, 1.03, 1.39, 1.74, 2.07, 2.37, 2.64, 2.87, 3.06, 3.22, 3.355, 3.465, 3.70]; amp = [0.018, 0.034, 0.042, 0.047, 0.048, 0.047, 0.044, 0.040, 0.034, 0.027, 0.020, 0.013, 0.007]
    lim = []; at = np.abs(TH)
    for i, z in enumerate(zl):
        b = z + 0.035 * ruido(TH * 1.6, i * 3.3, 0.5) + 0.012 * ruido(TH * 6, i * 2.1, 1.5) - 0.085 * np.exp(-((at - math.pi) / 0.42) ** 2) * (1 if z < 3.0 else 0.4)
        if z > 2.5: b = b - 0.10 * np.exp(-(TH / 0.5) ** 2) * (1 if z < 3.1 else 0.45)
        lim.append(b)
    F = np.ones((NT, NZ), F32)
    for i in range(len(zl) - 1):
        f = (ZZ - lim[i]) / (lim[i + 1] - lim[i]); m = (f >= 0) & (f < 1); q = np.clip(f / 0.07, 0, 1); lab = np.sqrt(np.clip(1 - (1 - q) ** 2, 0, 1)); cai = np.clip(1 - (f - 0.07) / 0.93, 0, 1) ** 1.25
        h = amp[i] * lab * np.minimum(cai, 1) - 0.010 * np.exp(-((1 - f) / 0.07) ** 2); H = np.where(m, h, H); F = np.where(m, f, F)
    dobra = fbm(np.cos(TH) * 3.1, np.sin(TH) * 3.1, ZZ * 1.0, 3, 5); est = ruido(np.cos(TH) * 15, np.sin(TH) * 15, ZZ * 2.4, 9)
    H += 0.016 * dobra + (0.007 * est - 0.004 * np.abs(ruido(np.cos(TH) * 34, np.sin(TH) * 34, ZZ * 4.5, 4))) * (1 - 0.55 * F) * ss(0.2, 0.6, ZZ)
    # crista das costas e espiráculos
    esp_ = np.exp(-(((at - math.pi) * Rm) / 0.05) ** 2); H += 0.026 * esp_ * (0.55 + 0.45 * np.sin(np.clip(F, 0, 1) * math.pi)) * ss(0.4, 0.9, ZZ)
    for i in range(1, 8):
        for s in (-1, 1):
            zc = float((lim[i] + 0.55 * (lim[i + 1] - lim[i]))[int((s * 1.92 + math.pi) / TAU * NT), 0]); d = np.sqrt(((TH - s * 1.92) * Rm / 1.25) ** 2 + (ZZ - zc) ** 2); e = 0.8 if i > 5 else 1.0
            H += 0.020 * e * np.exp(-((d - 0.044 * e) / 0.015) ** 2) - 0.055 * e * np.exp(-(d / (0.027 * e)) ** 2)
    # berço das asas: rebaixo sob a porta e moldura em volta
    k = ss(0.018, 0.075, Em); H = H * k - 0.036 * (1 - k) + 0.030 * np.exp(-((Em - 0.088) / 0.028) ** 2) * (1 + 0.35 * ruido(TH * 9, ZZ * 6, 2.0)); return H, F


NERV = {   # nervuras da asa de cigarra em (p = 0 costura .. 1 dobradiça, q = altura 0..1)
    "costa": [(.80, .88), (.925, .74), (.94, .55), (.93, .36), (.88, .20), (.72, .10), (.45, .055), (.2, .04)],
    "a": [(.80, .88), (.80, .70), (.775, .50), (.72, .32), (.60, .18), (.42, .09)],
    "b": [(.80, .88), (.68, .70), (.60, .50), (.50, .32), (.36, .19), (.22, .115)],
    "c": [(.80, .88), (.58, .74), (.45, .57), (.35, .41), (.24, .29), (.135, .215)],
    "d": [(.80, .88), (.52, .80), (.36, .67), (.26, .54), (.185, .435), (.125, .36)],
    "e": [(.80, .88), (.52, .86), (.36, .775), (.26, .68), (.185, .59), (.125, .52)],
    "f": [(.80, .88), (.56, .915), (.38, .87), (.26, .80), (.185, .73), (.125, .675)],
    "g": [(.80, .88), (.62, .945), (.42, .945), (.28, .91), (.19, .86), (.125, .815)],
    "marg": [(.10, .965), (.125, .88), (.125, .7), (.125, .5), (.125, .34), (.14, .21), (.22, .115), (.42, .085), (.66, .125), (.83, .22)]}
TRAV = [("a", .62, "b", .60), ("a", .42, "b", .45), ("b", .66, "c", .66), ("b", .44, "c", .50), ("b", .27, "c", .33), ("c", .69, "d", .72), ("c", .47, "d", .52), ("d", .72, "e", .76), ("d", .52, "e", .58),
        ("e", .79, "f", .83), ("e", .63, "f", .69), ("f", .87, "g", .90), ("f", .75, "g", .82), ("a", .24, "b", .26), ("costa", .58, "a", .52), ("costa", .36, "a", .34), ("costa", .72, "a", .72), ("costa", .16, "a", .2)]


def asa(lado, p, q):
    z = Z0 + q * (Z1 - Z0); return lado * np.maximum(p, 0.0) * larg(z).astype(float), z


def relevo_asa():
    H = np.zeros((NT, NZ), F32); r = np.random.default_rng(5)
    for lado in (-1, 1):
        linhas = {}
        for nome, P in NERV.items():
            P = np.array(P) + r.normal(0, 0.006, (len(P), 2)) * (np.arange(len(P)) > 0)[:, None]; S = suaviza(P, 10); a, z = asa(lado, S[:, 0], S[:, 1]); linhas[nome] = (S, a, z); t = np.linspace(0, 1, len(S))
            h, w = {"costa": (0.030, 0.034), "marg": (0.013, 0.013)}.get(nome, (0.021, 0.020)); k = 1.0 - 0.42 * t if nome != "marg" else 1 + 0 * t; risca(H, np.stack([a, z], 1), h * k, w * k)
        for na, qa, nb, qb in TRAV:
            Sa, aa, za = linhas[na]; Sb, ab, zb = linhas[nb]; i, j = np.argmin(np.abs(Sa[:, 1] - qa)), np.argmin(np.abs(Sb[:, 1] - qb)); m = ((aa[i] + ab[j]) / 2, (za[i] + zb[j]) / 2 + 0.02 * r.choice([-1, 1]))
            P = suaviza([(aa[i], za[i]), m, (ab[j], zb[j])], 6); risca(H, P, 0.0125, 0.012)
        # nervurinhas soltas dentro das células
        for _ in range(150):
            q = r.uniform(.06, .95); p = r.uniform(.12, .92); d = r.uniform(0, TAU); P = [(p, q)]
            for k in range(r.integers(5, 12)): d += r.normal(0, .35); P.append((P[-1][0] + math.cos(d) * .022, P[-1][1] + math.sin(d) * .0085))
            P = np.clip(np.array(P), .02, .97); a, z = asa(lado, P[:, 0], P[:, 1]); risca(H, np.stack([a, z], 1), np.linspace(0.0045, 0.001, len(P)), np.linspace(0.006, 0.003, len(P)))
    s = costura(ZZ); d = np.abs(Am - s); g = fresta(ZZ) / 2
    lab = np.exp(-((d - g - 0.020) / 0.021) ** 2) * (1 + 0.45 * ruido(ZZ * 11, TH * 3, 6.0) + 0.3 * ruido(ZZ * 27, TH * 4, 8.0)); beira = np.exp(-((Em + 0.020) / 0.020) ** 2)
    bojo = 0.020 * np.clip(-Em / 0.25, 0, 1) ** 0.6; enr = 0.0045 * ruido(Am * 9, ZZ * 5, 1.0) + 0.0022 * ruido(Am * 32 + 6 * ruido(Am * 3, ZZ * 3, 2.0), ZZ * 13, 3.0)
    return (0.030 + bojo + np.maximum(H, 0.75 * 0.034 * lab) + 0.010 * lab + 0.014 * beira + enr).astype(F32), (H / 0.022).astype(F32)


# ------------------------------------------------------------------ veias que sobem, raízes, estais, espinhos
def veias(Hc):
    T = Tubos(); r = np.random.default_rng(23); finas = []; estais = []
    def corre(th, z, ate, r0, vies, sem, nivel=0):
        P, R = [], []; z0 = z
        while z < ate:
            t = (z - z0) / (ate - z0); rr = max(r0 * (1 - t) ** 0.62 * (1 + 0.13 * onda(z, sem, 9)), 0.005); ang = vies * math.exp(-(z - z0) * (0.9 if nivel else 2.2)) + 0.55 * onda(z, sem, 1.5) + 0.25 * onda(z, sem + 7, 4)
            rb = float(raio(F32(th), F32(z))); e = float(borda(F32(th), F32(z), F32(rb))); folga = 0.105 + rr * 0.5
            if e < folga: th += math.copysign(min((folga - e), 0.03), th) / rb
            h = float(amostra(Hc, np.array([th], F32), np.array([z], F32))[0]); P.append((th, z, h * 0.7 + rr * (0.42 - 0.35 * t))); R.append(rr); th += 0.028 * math.tan(ang) / max(rb, 0.08); z += 0.028
            if len(P) > 5 and r.random() < (0.085 if nivel == 0 else 0.05) and rr > 0.011 and nivel < 3 and ate - z > 0.25: s = r.choice([-1, 1]); corre(th, z, min(z + r.uniform(0.35, 1.15), 3.45), rr * r.uniform(0.5, 0.78), s * r.uniform(0.55, 1.0), sem + 13.7 * r.random(), nivel + 1)
        A = np.array(P); X = ponto(A[:, 0], A[:, 1], A[:, 2].astype(F32)); X[:, 2] = A[:, 1]; return X, np.array(R)
    def chao(phi, comp, r0, sem, arcos=1, rho0=0.60):
        n = int(comp / 0.035); P, R = [], []; pos = np.array([rho0 * math.sin(phi), -rho0 * math.cos(phi)]); d = phi; ar = [(r.uniform(0.35, 0.85) * comp, r.uniform(0.03, 0.10), r.uniform(0.08, 0.15)) for _ in range(arcos)]
        for i in range(n):
            s = i * 0.035; t = s / comp; rr = max(r0 * (1 - t) ** 0.8 * (1 + 0.16 * onda(s, sem, 7)), 0.0055); d += 0.035 * (2.4 * onda(s, sem + 3, 1.3) + 1.5 * onda(s, sem + 5, 3.4)); alvo = math.atan2(pos[0], -pos[1]); d += 0.05 * math.sin(alvo - d)
            z = 0.12 * math.exp(-s / 0.13) + rr * 0.30 + 0.022 * onda(s, sem + 9, 2.6) * min(1, s / 0.3) + sum(h * math.exp(-((s - c) / w) ** 2) for c, h, w in ar)
            if np.hypot(*pos) > 2.47: break
            P.append((pos[0], pos[1], z)); R.append(rr); pos = pos + 0.035 * np.array([math.sin(d), -math.cos(d)])
        return np.array(P), np.array(R), d
    def galhos(P, R, nivel, sem):
        for i in range(6, len(P) - 6):
            if r.random() < (0.085 if nivel == 0 else 0.07) and R[i] > 0.010:
                t = P[i + 1] - P[i]; a = math.atan2(t[0], -t[1]) + r.choice([-1, 1]) * r.uniform(0.45, 1.05); comp = r.uniform(0.35, 1.0) * (1.0 if nivel == 0 else 0.55); n = int(comp / 0.035); r0 = R[i] * r.uniform(0.5, 0.75); p = P[i].copy(); Q, S = [], []; sm = r.random() * 99
                for k in range(n):
                    u = k / n; rr = max(r0 * (1 - u) ** 0.75, 0.0045); Q.append((p[0], p[1], max(p[2] * (1 - u) ** 2, 0) * 0.8 + rr * 0.3 + 0.012 * onda(k * .035, sm, 4))); S.append(rr); a += 0.035 * 5.0 * onda(k * .035, sm + 1, 2.2); p = p + 0.035 * np.array([math.sin(a), -math.cos(a), 0])
                    if np.hypot(p[0], p[1]) > 2.45: break
                if len(Q) > 4:
                    T.add(Q, S)
                    if nivel < 1: galhos(np.array(Q), np.array(S), nivel + 1, sm)
    # veias mestras: (ângulo, raio, até que altura, viés, comprimento da raiz)
    G_ = math.radians
    mestras = [(G_(47), .070, 3.05, .25, 1.86), (G_(-45), .074, 3.12, -.2, 1.80), (G_(76), .082, 2.75, .1, 1.72), (G_(-79), .078, 2.6, -.1, 1.87), (G_(101), .064, 2.35, .35, 1.88), (G_(-108), .072, 2.9, -.3, 1.5),
               (G_(131), .080, 2.85, .3, 1.55), (G_(-137), .068, 2.45, .1, 1.78), (G_(158), .070, 2.6, -.4, 1.88), (G_(-166), .080, 2.95, .35, 1.88)]
    for i, (th, r0, ate, vies, comp) in enumerate(mestras):
        X, RR = corre(th, 0.13, ate, r0, vies, 3.1 * i + 1); C, RC, _ = chao(th, comp, r0 * 1.02, 5.3 * i + 2, 1 + i % 2, 0.66); T.add(suaviza(np.column_stack([np.concatenate([C[::-1], X]), np.concatenate([RC[::-1], RR])]), 2)[:, :3], suaviza(np.concatenate([RC[::-1], RR])[:, None].repeat(2, 1), 2)[:, 0]); galhos(C, RC, 0, i)
    for i, (gr, r0, comp) in enumerate([(4, .050, 1.86), (-17, .042, 1.45), (23, .046, 1.6), (-31, .055, 1.86), (62, .040, 1.3), (-62, .044, 1.5), (90, .058, 1.89), (-92, .055, 1.89), (116, .045, 1.4), (-122, .050, 1.8), (145, .050, 1.7), (179, .055, 1.87), (-150, .04, 1.4)]):
        C, RC, _ = chao(G_(gr), comp, r0, 7.7 * i + 40, i % 3, 0.55); T.add(C, RC); galhos(C, RC, 0, 50 + i)
    # estais: saem do chão e encostam no corpo; entre eles e o corpo vai a membrana
    for i, (gr, base, zj, r0) in enumerate([(64, .60, 1.72, .036), (-60, .54, 1.50, .034), (97, .70, 2.22, .040), (-100, .74, 2.05, .040), (134, .62, 1.80, .036), (-139, .66, 2.30, .038), (176, .72, 2.42, .040)]):
        th = G_(gr); u = np.linspace(0, 1, 46); z = 0.015 + u ** 1.12 * (zj - 0.015); D = base * (1 - u) ** 2.05 + 0.035 * (1 - u) + 0.01; tt = th + 0.10 * np.array([onda(k, i + 61, 2) for k in u]) * np.sin(math.pi * u); X = ponto(tt, z, D.astype(F32)); X[:, 2] = z
        RR = r0 * (1 - 0.62 * np.sin(math.pi * u) ** 0.7) * (1 + 0.10 * np.array([onda(k, i + 71, 9) for k in u])); T.add(X, RR); estais.append((tt, z, D, RR))
        # pé do estal abre em três dedos
        for s in (-0.55, 0.0, 0.6):
            p = X[0].copy(); a = th + s; Q = []; S = []
            for k in range(16): Q.append((p[0], p[1], max(0.03 * (1 - k / 9), 0) + 0.004)); S.append(r0 * 0.75 * (1 - k / 17) ** 0.8); a += 0.05 * onda(k * .1, i * 3 + s, 3); p = p + 0.03 * np.array([math.sin(a), -math.cos(a), 0])
            T.add(Q, S)
    # espinhos da crista e gavinhas do capuz
    for z, c in [(0.98, .10), (1.33, .13), (1.68, .155), (2.0, .165), (2.30, .16), (2.56, .145), (2.79, .12), (2.98, .10), (3.14, .08)]:
        for s in (0,):
            X = [ponto(F32(math.pi + s), F32(z - 0.05), F32(-0.03)) + np.array([0, u * c * 1.15 + 0.03, c * 1.1 * u ** 1.7 - 0.02]) for u in np.linspace(0, 1, 7)]; T.add(X, 0.036 * (c / .13) * (1 - np.linspace(0, 1, 7)) ** 0.8 + 0.0035)
    for i, (gr, z, L, cur) in enumerate([(150, 3.18, .52, 1.2), (-152, 3.22, .60, -1.1), (118, 3.02, .42, 1.5), (-114, 3.06, .46, -1.4), (180, 3.33, .50, .5)]):
        p = ponto(F32(G_(gr)), F32(z), F32(-0.02)); a = G_(gr); el = 0.55; Q, S = [], []; n = 22
        for k in range(n): u = k / n; Q.append(p.copy()); S.append(0.017 * (1 - u) ** 0.9 + 0.0028); el += (0.10 if u < .5 else -0.17) + 0.05 * onda(k * .1, i + 81, 2); a += cur * 0.045; p = p + L / n * np.array([math.sin(a) * math.cos(el), -math.cos(a) * math.cos(el), math.sin(el)])
        T.add(Q, S)
    return T.fecha(), estais


def costelas(th, z):
    """Costelas por dentro: altura do relevo (para o vazio) e distância normalizada ao vão."""
    zc = z + 0.17 * np.cos(th) + 0.02 * np.sin(3 * th); f = (zc - 0.66) / 0.205; k = f - np.round(f); return np.exp(-(k * 0.205 / 0.026) ** 2) * ss(0.45, 0.75, z) * ss(2.75, 2.5, z), np.abs(k) * 2


class Forma:
    def __init__(s):
        s.Hc, s.F = relevo_corpo(); s.Ha, s.nerv = relevo_asa(); s.T, s.estais = veias(s.Hc); c = Tubos(); r = np.random.default_rng(9)
        for i, (a, b, rr) in enumerate([((.16, .30, 2.72), (.30, .42, 1.1), .016), ((-.20, .28, 2.70), (-.36, .34, 1.5), .014), ((.05, .42, 2.75), (-.08, .56, .95), .020), ((-.02, .2, 2.74), (.10, .50, 1.9), .011)]):
            u = np.linspace(0, 1, 26)[:, None]; P = np.array(a) * (1 - u) + np.array(b) * u; P[:, 0] += .05 * np.sin(u[:, 0] * 7 + i); P[:, 1] -= .10 * np.sin(math.pi * u[:, 0]); c.add(P, rr * (1 + .3 * np.sin(u[:, 0] * 23 + i)))
        s.cord = c.fecha(); s.pontos = {}
        for lado in (-1, 1):      # presilhas que cruzam a costura, alternadas
            t = Tubos(); q = np.linspace(.075, .93, 25); q = q + r.normal(0, .006, len(q)); 
            for i, qi in enumerate(q):
                if (i % 2 == 0) != (lado > 0) : continue
                z = Z0 + qi * (Z1 - Z0); s0, g = float(costura(F32(z))), float(fresta(F32(z))); alc = r.uniform(.8, 1.25); a = np.array([lado * (g / 2 + .052), lado * (g / 2 + .030), lado * g / 2, 0, -lado * (g / 2 + .012) * alc, -lado * (g / 2 + .034) * alc]) + s0
                zz = z + np.linspace(0, r.uniform(-.045, .045), 6); al = np.array([.044, .066, .078, .080, .070, .056]); rf = tab(1, zz.astype(F32)); th = a / rf; P = ponto(th, zz, al.astype(F32)); P[:, 2] = zz; Q = suaviza(np.column_stack([P, np.array([.015, .013, .0095, .0085, .008, .0045]) * r.uniform(.85, 1.25)]), 4); t.add(Q[:, :3], Q[:, 3])
            s.pontos[lado] = t.fecha()

    def liso(s, x, y, z):
        th, rho = polar(x, y, z); r = raio(th, z); g = tab(5, z); return th, rho, r, g

    def corpo(s, x, y, z):
        x, y, z = (np.asarray(a, F32) for a in (x, y, z)); th, rho, r, g = s.liso(x, y, z); ds = (rho - r) * g; d = ds - amostra(s.Hc, th, z) * g * ss(-0.02, 0.03, z)
        d = np.where(z > ALT - 0.004, np.sqrt(rho * rho + (z - ALT + 0.004) ** 2) - 0.012, d); t = s.T.d(x, y, z)
        if t is not None: d = smin(d, t, 0.036)
        perto = (ds < 0.12) & (z > 0.3) & (z < 3.0)
        if perto.any():
            cst, _ = costelas(th, z); esp = np.exp(-((np.abs(th) - math.pi) * r / 0.05) ** 2); par = 0.085 + 0.03 * ss(2.4, 2.8, z); cav = ds + par + 0.058 * cst * ss(0.3, 0.9, np.abs(th)) + 0.045 * esp
            cav = smax(cav, np.abs(z - 1.64) - 1.17, 0.16); e = borda(th, z, r); fr = np.abs(th) < 1.45; furo = smax(e + 0.055, np.abs(ds + 0.02) - 0.16, 0.02); furo = np.where(fr, furo, 1.0); vaz = smin(cav, furo, 0.03); d = smax(d, -vaz, 0.022)
            c = s.cord.d(x, y, z)
            if c is not None: d = smin(d, c, 0.03)
        return d

    def asa(s, lado):
        def f(x, y, z):
            x, y, z = (np.asarray(a, F32) for a in (x, y, z)); th, rho, r, g = s.liso(x, y, z); h = amostra(s.Ha, th, z); a = th * r; e = borda(th, z, r); ds = (rho - r) * g
            cst, _ = costelas(th, z); d = smax(ds - h * g, -(ds + 0.014 + 0.012 * cst), 0.012); d = smax(d, e, 0.026); d = smax(d, (fresta(z) / 2 - lado * (a - costura(z))) * 0.98, 0.018); t = s.pontos[lado].d(x, y, z)
            if t is not None: d = smin(d, t, 0.012)
            return np.where(np.abs(th) > 1.6, np.maximum(d, 0.05), d)
        return f

    def miolo(s, x, y, z):
        x, y, z = (np.asarray(a, F32) for a in (x, y, z)); th, rho, r, g = s.liso(x, y, z); ds = (rho - r) * g; _, k = costelas(th, z); par = 0.085 + 0.03 * ss(2.4, 2.8, z); gomo = np.sin(math.pi * np.clip(1 - k, 0, 1) * 0.5 + 0) ; gomo = 1 - k ** 2
        lob = 0.72 + 0.28 * np.abs(np.cos(th * 2.5 + 0.4)) ** 0.7; esp_ = 0.012 + 0.098 * np.clip(1 - np.abs(1 - k * 1.0) ** 2.2, 0, 1) * lob; q = ds + par; d = smax(q - 0.03, -(q + esp_), 0.015); d = smax(d, np.abs(z - 1.64) - 1.12, 0.05)
        e = borda(th, z, r); return np.where(np.abs(th) < 1.5, smax(d, -(e + 0.030), 0.02), d)


def densa():
    t0 = time.time(); f = Forma(); print("[MODC] mapas e tubos %.1fs  tubos=%d" % (time.time() - t0, f.T.n), flush=True); out = {}
    vox = float(os.environ.get("CRIS_VOX", "0.006"))
    for nome, fn, lo, hi, v in [("corpo", f.corpo, (-2.55, -2.55, -0.03), (2.55, 2.55, 3.68), vox), ("casca_e", f.asa(-1), (-0.95, -1.0, 0.3), (0.12, 0.35, 3.0), vox * 0.75), ("casca_d", f.asa(1), (-0.12, -1.0, 0.3), (0.95, 0.35, 3.0), vox * 0.75), ("miolo", f.miolo, (-0.9, -0.9, 0.4), (0.9, 0.9, 2.9), vox * 1.3)]:
        g = esculpir(fn, lo, hi, v); out[nome] = g; print("[MODC] %s denso %d tris %.1fs" % (nome, g.tris, time.time() - t0), flush=True)
    np.savez(TMP + "/cris_densa.npz", **{k + "_" + a: getattr(g, a) for k, g in out.items() for a in ("v", "lp", "n")}); return f, out


def carrega():
    z = np.load(TMP + "/cris_densa.npz"); return {k: G(z[k + "_v"], lp=z[k + "_lp"], n=z[k + "_n"]) for k in ("corpo", "casca_e", "casca_d", "miolo")}


# ------------------------------------------------------------------ render de conferência no Blender
def luz_ceu():
    w = bpy.data.worlds.new("ceu"); bpy.context.scene.world = w; nt = w.node_tree; bg = nt.nodes["Background"]; tc = nt.nodes.new("ShaderNodeTexCoord"); sep = nt.nodes.new("ShaderNodeSeparateXYZ"); rp = nt.nodes.new("ShaderNodeValToRGB")
    mp = nt.nodes.new("ShaderNodeMapRange"); mp.inputs["From Min"].default_value = -1; nt.links.new(tc.outputs["Generated"], sep.inputs[0]); nt.links.new(sep.outputs["Z"], mp.inputs[0]); nt.links.new(mp.outputs[0], rp.inputs[0]); nt.links.new(rp.outputs[0], bg.inputs[0])
    e = rp.color_ramp.elements; e[0].position = 0.0; e[0].color = (0.05, 0.16, 0.02, 1); e[1].position = 1.0; e[1].color = (0.02, 0.22, 0.65, 1)
    for p, c in ((0.485, (0.12, 0.33, 0.04, 1)), (0.505, (0.45, 0.78, 0.95, 1)), (0.7, (0.08, 0.42, 0.85, 1))): x = e.new(p); x.color = c
    s = bpy.data.lights.new("sol", "SUN"); s.energy = 3.5; s.angle = 0.02; s.color = (1, 0.95, 0.85); o = bpy.data.objects.new("sol", s); o.rotation_euler = (math.radians(48), 0, math.radians(50)); bpy.context.scene.collection.objects.link(o)


def ciclos(amostras=48, w=900, h=900):
    sc = bpy.context.scene; sc.render.engine = "CYCLES"; p = bpy.context.preferences.addons["cycles"].preferences
    try:
        p.compute_device_type = "HIP"; p.get_devices()
        for d in p.devices: d.use = "9070" in d.name
        sc.cycles.device = "GPU"
    except Exception as e: print("[MODC] sem GPU", e)
    sc.cycles.samples = amostras; sc.cycles.use_denoising = True; sc.render.resolution_x = w; sc.render.resolution_y = h; sc.view_settings.view_transform = "AgX"


def camera(az, el, dist, alt, fov, alvo=None):
    a, e = math.radians(az), math.radians(el); c = bpy.data.cameras.new("c"); c.angle = math.radians(fov); c.clip_start = 0.02; o = bpy.data.objects.new("c", c); bpy.context.scene.collection.objects.link(o); t = Vector(alvo or (0, 0, alt))
    o.location = t + Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e))) * dist; o.rotation_euler = (t - o.location).to_track_quat("-Z", "Y").to_euler(); bpy.context.scene.camera = o


def previa(cams):
    limpar(); g = carrega(); luz_ceu(); ciclos(40, 700, 900); sc = bpy.context.scene; q = bpy.data.materials.new("q"); b = q.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (0.012, 0.022, 0.024, 1); b.inputs["Roughness"].default_value = 0.24; b.inputs["Metallic"].default_value = 0.35
    lz = bpy.data.materials.new("lz"); b = lz.node_tree.nodes["Principled BSDF"]; b.inputs["Emission Color"].default_value = (1, 0.7, 0.35, 1); b.inputs["Emission Strength"].default_value = 2.2; gr = bpy.data.materials.new("gr"); gr.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.09, 0.22, 0.03, 1); gr.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.9
    for n, x in g.items():
        me = x.mesh(n); me.materials.append(lz if n == "miolo" else q); me.shade_smooth(); o = bpy.data.objects.new(n, me); sc.collection.objects.link(o)
        if os.environ.get("ABRE") and n.startswith("casca"):
            s = -1 if n.endswith("e") else 1; o.matrix_world = Matrix.Translation((s * .74, -.2, 0)) @ Matrix.Rotation(math.radians(s * float(os.environ["ABRE"])), 4, "Z") @ Matrix.Translation((-s * .74, .2, 0))
        if os.environ.get("SO") and n not in os.environ["SO"].split(","): o.hide_render = True
    c = G([(-30, -30, 0), (30, -30, 0), (30, 30, 0), (-30, 30, 0)], [(0, 1, 2, 3)]).mesh("chao"); c.materials.append(gr); sc.collection.objects.link(bpy.data.objects.new("chao", c))
    for i, cm in enumerate(cams.split(";")):
        v = [float(t) for t in cm.split(":")]; camera(*v[:5], alvo=v[5:8] or None); sc.render.filepath = "%s/prev_%d.png" % (TMP, i); bpy.ops.render.render(write_still=True)
    print("[MODC] previa ok", flush=True)


# ------------------------------------------------------------------ malha do jogo
ALVO = {"corpo": (64000, 2048), "casca_e": (15000, 1024), "casca_d": (15000, 1024), "miolo": (9000, 512)}


def _assa(alto, baixo, tam, tipo, dado):
    """Assa `tipo` (NORMAL ou AO) da malha densa para a leve, numa imagem nova."""
    sc = bpy.context.scene; mt = baixo.data.materials[0]; nt = mt.node_tree
    im = bpy.data.images.new("%s_%s" % (baixo.name, tipo.lower()), tam, tam, alpha=False, float_buffer=False, is_data=dado)
    no = nt.nodes.new("ShaderNodeTexImage"); no.image = im; nt.nodes.active = no
    for o in sc.collection.objects: o.select_set(False)
    alto.select_set(True); baixo.select_set(True); bpy.context.view_layer.objects.active = baixo
    bk = sc.render.bake; bk.use_selected_to_active = True; bk.cage_extrusion = 0.035; bk.max_ray_distance = 0.09; bk.margin = 8; bk.margin_type = "EXTEND"
    sc.cycles.samples = 4 if tipo == "NORMAL" else 48
    bpy.ops.object.bake(type=tipo, normal_space="TANGENT") if tipo == "NORMAL" else bpy.ops.object.bake(type=tipo)
    return no


def final():
    """Reduz, abre UV, assa e exporta f02_crisalida.glb. Nós: corpo, casca_e, casca_d (as portas) e miolo (aceso)."""
    limpar(); g = carrega(); ciclos(8); sc = bpy.context.scene; saem = []; t0 = time.time()
    for n, x in g.items():
        tris, tam = ALVO[n]
        ma = x.mesh(n + "_alto"); ma.shade_smooth(); alto = bpy.data.objects.new(n + "_alto", ma); sc.collection.objects.link(alto)
        mb = reduzir(x, tris).mesh(n); mb.shade_smooth(); baixo = bpy.data.objects.new(n, mb); sc.collection.objects.link(baixo)
        mt = bpy.data.materials.new("cris_" + n); mt.use_nodes = True; mb.materials.clear(); mb.materials.append(mt)
        for o in sc.collection.objects: o.select_set(False)
        baixo.select_set(True); bpy.context.view_layer.objects.active = baixo
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.004, area_weight=0.3); bpy.ops.object.mode_set(mode="OBJECT")
        nn = _assa(alto, baixo, tam, "NORMAL", True); ao = _assa(alto, baixo, tam, "AO", False)
        nt = mt.node_tree; b = nt.nodes["Principled BSDF"]
        nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(nn.outputs["Color"], nm.inputs["Color"]); nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
        # cor = quitina preta-esverdeada escurecida pela oclusão (a oclusão entra na própria cor: serve também sem SSAO)
        px = np.empty(tam * tam * 4, np.float32); ao.image.pixels.foreach_get(px); px = px.reshape(-1, 4); a = np.clip(px[:, :1], 0, 1)
        fundo, topo = (np.array(c, np.float32) for c in (((0.10, 0.035, 0.012), (0.85, 0.42, 0.16)) if n == "miolo" else ((0.012, 0.012, 0.014), (0.105, 0.135, 0.140))))
        px[:, :3] = fundo + (topo - fundo) * a ** 1.4; cor = bpy.data.images.new(n + "_cor", tam, tam, alpha=False); cor.pixels.foreach_set(px.ravel()); cor.pack()
        ao.image = cor; nt.links.new(ao.outputs["Color"], b.inputs["Base Color"]); nn.image.pack()
        if n == "miolo":
            nt.links.new(ao.outputs["Color"], b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value = 2.4; b.inputs["Roughness"].default_value = 0.5
        else: b.inputs["Roughness"].default_value = 0.27; b.inputs["Metallic"].default_value = 0.25
        bpy.data.objects.remove(alto); saem.append(baixo); print("[MODC] %s leve %d tris %.1fs" % (n, len(mb.loop_triangles) or len(mb.polygons), time.time() - t0), flush=True)
    # eixo das portas na dobradiça (a borda de fora de cada asa), para o jogo girar sem conta
    for o in saem:
        if o.name.startswith("casca"):
            sx = -0.74 if o.name.endswith("e") else 0.74; o.data.transform(Matrix.Translation((-sx, 0.2, 0))); o.location = (sx, -0.2, 0)
    exportar("f02_crisalida", tangentes=True, jpeg=False); print("[MODC] exportada", os.path.getsize(MOD + "/f02_crisalida.glb"), flush=True)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if not a or not a[0]: limpar(); densa(); final()
    elif a[0] == "densa": limpar(); densa()
    elif a[0] == "previa": previa(a[1] if len(a) > 1 else "0:6:10:1.75:26;35:8:10:1.75:26;180:8:10:1.75:26")
    elif a[0] == "final": final()
