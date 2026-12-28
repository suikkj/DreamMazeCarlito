# -*- coding: utf-8 -*-
"""rosto.py  Cabeca low poly com feicoes proprias de cada personagem, e a pintura do rosto.

O sistema da cabeca e em milimetros: origem no meio da linha dos olhos, no eixo do cranio. x = esquerda dela, y = para tras, z = para cima.
A malha e uma pilha de 26 aneis cujas linhas passam pela sobrancelha, palpebras, maca, ponta e base do nariz, labios e queixo; as colunas
passam pela asa do nariz, cantos do olho e canto da boca. As feicoes (F) mudam largura, comprimento, queixo, nariz, olho, labio."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from kit import *

ANG = np.radians([0, 7, 14, 23, 34, 46, 58, 70, 84, 100, 120, 142, 162, 180]); ANG = np.concatenate([ANG, TAU - ANG[-2:0:-1]])      # 26 colunas
#        zf    zs    zb     W     F     B    pf
MULHER = [(115, 115, 115, 26, 25, 33, 1.0), (107, 107, 107, 46, 49, 57, 1.0), (92, 92, 92, 61, 68, 76, 1.0), (72, 72, 71, 70, 81, 88, 1.0), (52, 51, 49, 74.5, 87, 93, 1.0), (34, 32, 28, 75.5, 90, 94, 1.0), (22, 19, 13, 75, 90.5, 93, 1.0),
          (10, 7, 0, 73.5, 88.5, 90, 1.0), (0, -3, -11, 72, 87.5, 87, 1.0), (-9, -12, -21, 70.5, 87.5, 82, 1.0), (-19, -21, -31, 68.5, 88, 77, 1.02), (-27, -28, -39, 66, 88.5, 73, 1.05), (-35, -35, -47, 63.5, 88.5, 69, 1.08), (-42, -41, -54, 61, 88, 66, 1.12),
          (-50, -47, -60, 58, 87.5, 63, 1.17), (-56.5, -52, -65, 55, 86.5, 60.5, 1.22), (-63, -57, -70, 52, 85.5, 58.5, 1.28), (-71, -62, -75, 49.5, 82.5, 57, 1.35), (-82, -67, -80, 47, 83, 55.5, 1.45), (-94, -72, -85, 45, 79, 54.5, 1.5), (-101, -76, -89, 43, 68, 53.5, 1.4),
          (-99, -82, -94, 41, 45, 53, 1.1), (-102, -92, -101, 40, 32, 52.5, 1.0)]
HOMEM = [(116, 116, 116, 28, 27, 35, 1.0), (108, 108, 108, 49, 51, 59, 1.0), (93, 93, 93, 64, 70, 78, 1.0), (73, 73, 72, 73, 82, 90, 1.0), (53, 52, 49, 77, 88, 95, 1.0), (35, 33, 28, 78, 91.5, 96, 1.0), (22, 19, 12, 77.5, 93.5, 95, 1.0),
         (10, 7, 0, 76, 90, 92, 1.0), (0, -3, -12, 74.5, 88.5, 89, 1.0), (-9, -12, -22, 73, 88.5, 85, 1.0), (-20, -22, -33, 71.5, 89, 80, 1.0), (-29, -30, -42, 70, 89.5, 76, 1.0), (-38, -38, -50, 68.5, 89.5, 73, 1.02), (-46, -45, -58, 67, 89, 70, 1.04),
         (-55, -52, -65, 65, 88.5, 67.5, 1.06), (-62, -58, -71, 63, 87.5, 65.5, 1.08), (-69, -64, -76, 61.5, 86.5, 64, 1.1), (-78, -70, -82, 60, 84, 62.5, 1.12), (-90, -76, -87, 57.5, 85, 61.5, 1.14), (-104, -82, -92, 54.5, 82, 61, 1.18), (-111, -86, -96, 53, 70, 60.5, 1.15),
         (-108, -91, -100, 51.5, 46, 60, 1.05), (-110, -100, -106, 50, 36, 59.5, 1.0)]
NEUTRO = dict(homem=0.0, esc=1.0, larg=1.0, comp=1.0, mand=0.0, queixo=0.0, quadrado=0.0, testa=0.0, maca=2.5, bochecha=0.0, nariz=17.0, ponte=5.0, giba=0.0, asa=0.0, arrebita=0.0, sobr=1.5, orbita=5.5, labio=3.0, pesc=1.0, suave=0.55, dy=0.0, olho_x=32.0, crianca=0.0, topo=1.0, afina=0.0, desce=0.0, covas=(), base_p=1.0, cume=0.0, recuo=0.0)


@njit(cache=True)
def _raios(O, D, V, T):
    n = len(O); r = np.full(n, 1e9); ft = np.full(n, -1, np.int32); uv = np.zeros((n, 2))
    for i in range(n):
        for t in range(len(T)):
            a = V[T[t, 0]]; e1 = V[T[t, 1]] - a; e2 = V[T[t, 2]] - a; p0 = D[i, 1] * e2[2] - D[i, 2] * e2[1]; p1 = D[i, 2] * e2[0] - D[i, 0] * e2[2]; p2 = D[i, 0] * e2[1] - D[i, 1] * e2[0]; de = e1[0] * p0 + e1[1] * p1 + e1[2] * p2
            if abs(de) < 1e-12: continue
            s0, s1, s2 = O[i, 0] - a[0], O[i, 1] - a[1], O[i, 2] - a[2]; u = (s0 * p0 + s1 * p1 + s2 * p2) / de
            if u < -1e-6 or u > 1.000001: continue
            q0 = s1 * e1[2] - s2 * e1[1]; q1 = s2 * e1[0] - s0 * e1[2]; q2 = s0 * e1[1] - s1 * e1[0]; v = (D[i, 0] * q0 + D[i, 1] * q1 + D[i, 2] * q2) / de
            if v < -1e-6 or u + v > 1.000001: continue
            k = (e2[0] * q0 + e2[1] * q1 + e2[2] * q2) / de
            if 1e-6 < k < r[i]: r[i] = k; ft[i] = t; uv[i, 0] = u; uv[i, 1] = v
    return r, ft, uv


class Alvo:
    """superficie para lancar raios: ponto e normal suave"""
    def __init__(s, pecas):
        V, T, N, d = [], [], [], 0
        for p in pecas: V.append(p.V); N.append(p.N if isinstance(p, Alvo) else p.NG.reshape(-1, 3)); T.append(p.T + d); d += len(p.V)
        s.V, s.T, s.N = np.concatenate(V), np.concatenate(T).astype(np.int32), np.concatenate(N)

    def lanca(s, o, d):
        o, d = np.atleast_2d(np.asarray(o, float)), norma(np.atleast_2d(np.asarray(d, float))); d = np.broadcast_to(d, o.shape).copy(); r, f, uv = _raios(o.copy(), d, s.V, s.T); ok = f >= 0; t = s.T[np.maximum(f, 0)]; u, v = uv[:, :1], uv[:, 1:]
        return o + d * r[:, None], norma(s.N[t[:, 0]] * (1 - u - v) + s.N[t[:, 1]] * u + s.N[t[:, 2]] * v), ok


class Cabeca:
    def __init__(s, b, **f):
        s.b = b; s.F = F = {**NEUTRO, **f}; s.e = e = F["esc"] * 0.001; c = b.c; v = c.v[c.cab]; q = np.abs(v[:, 2] - c.olho[0][2] - 0.03 * c.k) < 0.012; yc = (v[q][:, 1].min() + v[q][:, 1].max()) / 2 if q.any() else c.J["cabeca"][1]
        s.O = np.array([0.0, yc + F["dy"] * 0.001, c.alt - (30 + 88 * F["topo"]) * e - F["desce"] * 0.001]); s.ix = c.ix["cabeca"]; s._forma()

    def m(s, p): return s.O + np.asarray(p, float) * s.e      # mm da cabeca -> mundo
    def mm(s, P): return (np.asarray(P, float) - s.O) / s.e

    def _relevo(s, x, z):
        """o que sai (+) ou entra (-) do rosto, em mm, visto de frente"""
        F = s.F; ax = np.abs(x); h = F["homem"]; zl = lambda q: np.where(q < 0, q * F["comp"], q); g = lambda cx, cz, rx, rz, p=2.0: np.exp(-(np.abs((ax - cx) / rx) ** p + np.abs((z - zl(cz)) / rz) ** p)); a, po = F["nariz"], F["ponte"]; pt = -35 - 3 * h + F["arrebita"]
        zs = zl(np.array([-52 - 4 * h, -42 - 4 * h, pt, pt + 8, pt + 16, -9.0, 0.0, 10.0, 20.0])); n = np.interp(z, zs, [0, a * 0.42, a, a * 0.80 + F["giba"] * 0.5, (a - po) * 0.55 + po * 0.9 + F["giba"], (a - po) * 0.26 + po + F["giba"] * 0.8, po, po * 0.55, 0]); w = np.interp(z, zs, [12, 11.5 + F["asa"], 9.5 + F["asa"] * 0.8, 8.0 + F["asa"] * 0.4, 7, 6.2, 6.2, 7, 8]); y = n * np.exp(-(ax / w) ** 2.2)
        ox = F["olho_x"]; y -= F["orbita"] * g(ox, 1, 19, 12.5, 2.4) + 2.5 * g(15, 3, 6, 10); y += F["sobr"] * g(27, 20, 25, 6.5) + F["maca"] * g(43, -17, 16, 12) + F["bochecha"] * g(40, -44, 17, 17); la = F["labio"]; bz = -56.5 - 5.5 * h; lx = np.exp(-(ax / 18.0) ** 4)
        y += lx * (la * 0.95 * np.exp(-((z - zl(bz + 6.0)) / 3.6) ** 2) + la * np.exp(-((z - zl(bz - 6.3)) / 4.0) ** 2) - 1.6 * np.exp(-((z - zl(bz)) / 1.8) ** 2) - 1.8 * np.exp(-((z - zl(bz - 14.5)) / 4.5) ** 2)); y += (2.5 + F["queixo"]) * g(0, -84 - 8 * h, 14 + 5 * h, 10)
        for cx, cz, rx, rz, pr, po_ in F["covas"]: y -= pr * g(cx, cz, rx, rz, po_)      # orbita vazia, boca aberta
        return y

    def _forma(s):
        F = s.F; h = F["homem"]; A = np.array(MULHER, float) * (1 - h) + np.array(HOMEM, float) * h; b = s.b; zf, zs, zb, W, Fr, B, pf = A.T.copy(); n = len(A); i = np.arange(n); cr = F["crianca"]
        pk = 1 - (1 - F["pesc"]) * np.interp(i, [0, 19, 20, 21, 22], [0, 0, 0.55, 0.95, 1.0]); W *= pk; B *= 1 - (1 - pk) * 0.75; Fr *= 1 - (1 - pk) * passo(i, 20, 21); W *= F["larg"] * (1 - F["afina"] * passo(i, 9, 18)); W += F["mand"] * passo(i, 11, 16) * (1 - 0.35 * passo(i, 19, 22)); W += F["bochecha"] * 0.7 * np.exp(-((i - 13) / 3.0) ** 2); pf = 1 + (pf - 1) * (1 - F["quadrado"]); Fr[:7] += F["testa"] * np.array([0.2, 0.5, 0.8, 1, 1, 0.8, 0.4]); W[:7] += F["testa"] * 0.4
        for q in (zf, zs, zb): q[:] = np.where(q < 0, q * F["comp"], np.where(q > 30, 30 + (q - 30) * F["topo"], q))
        if cr: W[10:19] += 3.5 * cr; Fr[2:7] += 4 * cr; pf = 1 + (pf - 1) * (1 - 0.45 * cr)
        th = ANG; se, co = np.sin(th), np.cos(th); fr = co >= 0; L = []; s.linhas_z = zf.copy()
        for k in range(n):
            x = W[k] * np.sign(se) * np.abs(se) ** np.where(fr, pf[k], 0.95); qf = 0.80 if k > 3 else 0.95; ty = np.abs(co) ** np.where(fr, qf, 0.95); y = np.where(fr, -Fr[k] * ty, B[k] * ty); z = np.where(fr, zs[k] + (zf[k] - zs[k]) * ty ** 1.05, zs[k] + (zb[k] - zs[k]) * ty)
            if 3 <= k <= 20: y = y - s._relevo(x, z) * np.clip(co * 1.7, 0, 1) ** 0.6
            L.append(np.stack([x, y, z], 1))
        topo = np.repeat(np.array([[[0, 9.0, 30 + 88.0 * F["topo"] + F["cume"]]]]), len(th), 1); G = np.concatenate([topo, np.array(L)]); W0 = s.m(G)
        # pescoco: do anel de cima ate a base, seguindo o osso
        c0 = W0[-1].mean(0); c1 = b.J["pescoco"] + np.array([0, -0.002 + F["recuo"], -0.040]) * b.k; pn = b.c.P[:, b.c.ix["pescoco"]] > 0.3; r1 = b.c.raio(b.J["pescoco"] * 0.55 + b.J["cabeca"] * 0.45, [0, 0.0, 1], [0, -1, 0], b.c.m_tronco, th, True, 0.12) * F["pesc"]
        U = W0[-1] - c0; du = np.linalg.norm(U, axis=1); dire = U / du[:, None]; ex = []
        for t in (0.28, 0.58, 0.92): r = du * (1 - t) + r1 * t; r = r * np.interp(t, [0, 0.45, 0.70, 1], [1, 1.0, 0.5 + 0.5 * F["base_p"], 1.12 * F["base_p"]]); q = c0 * (1 - t) + c1 * t + dire * r[:, None]; q[:, 2] = (c0 * (1 - t) + c1 * t)[2] + U[:, 2] * (1 - t); ex.append(q)
        s.G = np.concatenate([W0, np.array(ex)]); s.nl = len(s.G); s.linha_pesc = n + 1; P = b.c.rigido(s.G.shape[:2], cabeca=1.0)
        for k, t in ((n - 1, 0.10), (n, 0.35), (n + 1, 0.65), (n + 2, 0.92), (n + 3, 1.0)): P[k, :, :] = 0; P[k, :, b.c.ix["pescoco"]] = min(1, t * 1.15) * (1 - max(0, t - 0.8) * 2.0); P[k, :, b.c.ix["cabeca"]] = 1 - min(1, t * 1.15); P[k, :, b.c.ix["peito"]] = np.clip((t - 0.8) * 2.0, 0, 1)
        s.Pw = P / P.sum(2, keepdims=True)

    def peca(s, pintor, dens=5000):
        G = s.G; mm = s.mm(G); dx = np.abs(np.diff(np.concatenate([ANG, [TAU]]))); wu = np.where((np.minimum(ANG, TAU - ANG) < math.radians(75)), 1.0, 0.42); meio = np.linalg.norm(np.diff(np.concatenate([G, G[:, :1]], 1), axis=1), axis=2)[9]; wj = np.array([1.0 if min(a, TAU - a) < math.radians(66) and min(ANG[(j + 1) % 26], TAU - ANG[(j + 1) % 26]) < math.radians(72) else 0.42 for j, a in enumerate(ANG)]); a = np.concatenate([[0], np.cumsum(meio * wj)]); us = a / a[-1]; lu = a[-1]
        dz = np.linalg.norm(np.diff(G[:, 0], axis=0), axis=1); wl = np.ones(len(dz)); wl[:4] = 0.45; wl[4] = 0.7; wl[21:] = 0.6; c = np.concatenate([[0], np.cumsum(dz * wl)]); vs = c / c[-1]
        p = Peca("cabeca", G, s.Pw, pintor, "0.62|0|0", True, dens, 180, us=us, vs=vs, extra=dict(recebe=True)); p.lu, p.lv = lu, c[-1]; N = p.NG.copy(); q = (p.G - s.O) / s.e; sf = norma(np.stack([q[..., 0] / 74 ** 2, (q[..., 1] - 2) / 92 ** 2, (q[..., 2] + 2) / 118 ** 2 * 0.8], 2)); w = s.F["suave"] * passo(-q[..., 1], 5, 50) * (1 - passo(-q[..., 2], 88, 104)); N = norma(N * (1 - w[..., None]) + sf * w[..., None]); p.NG = N; p.NC = N.reshape(-1, 3)[p.T]; s.p = p; s.alvo = Alvo([p]); return p

    # ---- superficie para o cabelo e para as pecas do rosto
    def frente(s, x, z, h=0.0):
        """ponto do rosto visto de frente em (x, z) mm, h mm para fora"""
        x, z = np.atleast_1d(np.asarray(x, float)), np.atleast_1d(np.asarray(z, float)); o = s.m(np.stack([x, np.full_like(x, -400.0), z], 1)); p, n, ok = s.alvo.lanca(o, [0, 1.0, 0]); q = s.mm(p) + n * np.asarray(h, float).reshape(-1, 1); return q[0] if len(q) == 1 else q

    def lado(s, az, z, h=0.0):
        """ponto da pele a altura z (mm), visto de fora na direcao az, h mm para fora"""
        az, z, h = np.broadcast_arrays(np.atleast_1d(np.asarray(az, float)), np.asarray(z, float), np.asarray(h, float)); a = np.radians(az); d = np.stack([np.sin(a), -np.cos(a), a * 0], 1); p, n, ok = s.alvo.lanca(s.m(np.array([0, 4.0, 0]) + d * 260 + np.stack([a * 0, a * 0, z], 1)), -d); q = s.mm(p) + d * h[:, None]; return q[0] if len(q) == 1 else q

    def cranio(s, az, el, h=0.0):
        """ponto do cranio na direcao (az: 0 frente, 90 esquerda dela, 180 nuca; el: 90 topo), h mm para fora"""
        az, el, h = np.broadcast_arrays(np.atleast_1d(np.asarray(az, float)), np.asarray(el, float), np.asarray(h, float)); a, e = np.radians(az), np.radians(el); d = np.stack([np.sin(a) * np.cos(e), -np.cos(a) * np.cos(e), np.sin(e)], 1); o = np.repeat(s.m([[0, 6, 14]]), len(d), 0); p, n, ok = s.alvo.lanca(o, d); q = s.mm(p) + norma(n * 0.6 + d * 0.4) * h[:, None]; return q[0] if len(q) == 1 else q


# ------------------------------------------------------------------ orelha
def orelha(b, cab, l, comp=62, larg=17, el=46, az=22, ponta=True, pintor=None, base=(-2, 8, -10), enc=0.0):
    """l = 'E' ou 'D'. ponta: pontuda, de elfo; senao orelha de gente"""
    sx = 1 if l == "E" else -1; e, a = math.radians(el), math.radians(az); ax = norma([sx * math.cos(e) * math.cos(a), math.cos(e) * math.sin(a), math.sin(e)]); n = np.array([sx * 0.50, -0.86, 0.10]) if ponta else np.array([sx * 0.86, -0.50, 0.0]); n = norma(n - (n @ ax) * ax); w = np.cross(ax, n) * sx
    t = np.array([-0.10, 0.10, 0.30, 0.52, 0.74, 0.90]) if ponta else np.array([-0.06, 0.12, 0.34, 0.58, 0.80, 0.95]); hw = larg * (np.array([0.80, 1.0, 0.94, 0.70, 0.38, 0.14]) if ponta else np.array([0.50, 0.66, 0.84, 1.0, 0.92, 0.50])); q = cab.mm(cab.p.G[9]); j = int(np.argmin(np.abs(q[:26, 1] - base[1]) + (q[:26, 0] * sx < 0) * 1e3)); o = np.array([q[j, 0] + sx * base[0], base[1], base[2]]); L = []
    for i in range(6):
        c = o + ax * comp * t[i] + np.array([0, 0, 1.0]) * comp * 0.10 * max(0, t[i]) ** 2 * ponta - n * enc * t[i]; f = 4.6 * (hw[i] / larg) ** 0.6; L.append([c + w * hw[i], c + w * hw[i] * 0.60 - n * f * 0.75, c - w * hw[i] * 0.05 - n * f, c - w * hw[i] * 0.62 - n * f * 0.55, c - w * hw[i], c - w * hw[i] * 0.45 - n * (f + 3.2), c + w * hw[i] * 0.45 - n * (f + 3.2)])
    G = cab.m(np.array(L)); G = G if sx > 0 else G[:, ::-1]; pt = o + ax * comp + np.array([0, 0, comp * 0.10 * ponta]); p = Peca("orelha_" + l, G, b.c.rigido(G.shape[:2], cabeca=1), pintor, "0.62|0|0", True, 2600, 60, tampa=(not ponta, tuple(cab.m(pt) - G[-1].mean(0)))); p.extra["lado"] = sx; return p


def pinta_orelha(pele, dentro="a86f70", linha="3a2226", ponta="d59a98"):
    def f(c):
        cor = pele(c); cor = mist(cor, rgb(dentro), (1 - passo(c.v, 0.04, 0.24)) * 0.55); sx = c.peca.extra["lado"]; u = c.u if sx > 0 else 1 - c.u; u7 = (u * 7) if sx > 0 else (u * 7 - 0.0); d = np.abs((u7 - 2.0)) / 1.7 if sx > 0 else np.abs(u7 - 2.0) / 1.7; m = np.clip(1 - d, 0, 1) * passo(c.v, 0.02, 0.18) * (1 - passo(c.v, 0.80, 0.98)); cor = mist(cor, rgb(dentro), m ** 0.7 * 0.75)
        cor = mist(cor, rgb(ponta), 0.45 * passo(c.v, 0.55, 1.0)); r = np.exp(-((u7 - 0.62) / 0.16) ** 2) + np.exp(-((u7 - 3.45) / 0.16) ** 2); return mist(cor, rgb(linha), np.clip(r, 0, 1) * 0.45 * passo(c.v, 0.05, 0.25))
    return f


# ------------------------------------------------------------------ a tela de pintura do rosto (vista de frente, em mm)
class Tinta:
    def __init__(s, x=(-82, 82), z=(-118, 78), esc=8.0):
        s.x0, s.x1, s.z0, s.z1, s.esc = x[0], x[1], z[0], z[1], esc; s.w, s.h = int((x[1] - x[0]) * esc), int((z[1] - z[0]) * esc); s.cor = np.zeros((s.h, s.w, 3), np.float32); s.a = np.zeros((s.h, s.w), np.float32); s.br = np.zeros((s.h, s.w), np.float32)

    def px(s, p): p = np.asarray(p, float); return np.stack([(p[..., 0] - s.x0) * s.esc, (s.z1 - p[..., 1]) * s.esc], -1)

    def _poe(s, m, cor, alfa, y0, x0, mascara=None):
        h, w = m.shape; Y, X = slice(y0, y0 + h), slice(x0, x0 + w); m = m * alfa * (1 if mascara is None else mascara[Y, X]); a = s.a[Y, X]; n = m + a * (1 - m); cc = rgb(cor) if isinstance(cor, str) else cor; s.cor[Y, X] = np.where(n[..., None] > 1e-5, (np.asarray(cc)[None, None] * m[..., None] + s.cor[Y, X] * (a * (1 - m))[..., None]) / np.maximum(n, 1e-5)[..., None], 0); s.a[Y, X] = n

    def _mask(s, polis, borra):
        q = np.concatenate(polis); pad = int(borra * s.esc * 3) + 3; x0, y0 = np.floor(q.min(0)).astype(int) - pad; x1, y1 = np.ceil(q.max(0)).astype(int) + pad; x0, y0, x1, y1 = max(0, x0), max(0, y0), min(s.w, x1), min(s.h, y1)
        if x1 - x0 < 2 or y1 - y0 < 2: return None, 0, 0
        im = Image.new("L", ((x1 - x0) * 3, (y1 - y0) * 3)); d = ImageDraw.Draw(im); [d.polygon([tuple(v) for v in (p - [x0, y0]) * 3], fill=255) for p in polis]; m = np.asarray(im.resize((x1 - x0, y1 - y0), Image.BOX)).astype(np.float32) / 255
        if borra: m = nd.gaussian_filter(m, borra * s.esc)
        return m, y0, x0

    def mascara(s, pts, borra=0.0, curva=True):
        r = np.zeros((s.h, s.w), np.float32); m, y, x = s._mask([s.px(spline(pts, 90, True) if curva else np.asarray(pts, float))], borra); r[y:y + m.shape[0], x:x + m.shape[1]] = m; return r

    def forma(s, pts, cor, alfa=1.0, borra=0.0, curva=True, mascara=None, espelha=False):
        for e in ((1, -1) if espelha else (1,)):
            q = np.asarray(pts, float) * [e, 1]; m, y, x = s._mask([s.px(spline(q, 90, True) if curva else q)], borra)
            if m is not None: s._poe(m, cor, alfa, y, x, mascara)
        return s

    def traco(s, pts, larg, cor, alfa=1.0, borra=0.0, mascara=None, espelha=False, n=60):
        """linha de largura variavel (larg: lista ao longo do traco, em mm)"""
        for e in ((1, -1) if espelha else (1,)):
            q = spline(np.asarray(pts, float) * [e, 1], n) if len(pts) > 2 else np.linspace(np.asarray(pts[0], float) * [e, 1], np.asarray(pts[-1], float) * [e, 1], n); t = norma(np.gradient(q, axis=0)); nn = np.stack([-t[:, 1], t[:, 0]], 1); l = np.interp(np.linspace(0, 1, n), np.linspace(0, 1, len(larg)), larg)[:, None] / 2; m, y, x = s._mask([s.px(np.concatenate([q + nn * l, (q - nn * l)[::-1]]))], borra)
            if m is not None: s._poe(m, cor, alfa, y, x, mascara)
        return s

    def mancha(s, c, r, cor, alfa=1.0, giro=0.0, mascara=None, espelha=False, dura=1.0):
        """nuvem redonda; dura > 1 = borda mais definida"""
        for e in ((1, -1) if espelha else (1,)):
            cx, cz = c[0] * e, c[1]; R = max(r) * 1.5; a, d = s.px((cx - R, cz + R)), s.px((cx + R, cz - R)); x0, y0, x1, y1 = max(0, int(a[0])), max(0, int(a[1])), min(s.w, int(d[0]) + 1), min(s.h, int(d[1]) + 1)
            if x1 <= x0 or y1 <= y0: continue
            X, Y = np.meshgrid((np.arange(x0, x1) + 0.5) / s.esc + s.x0 - cx, s.z1 - (np.arange(y0, y1) + 0.5) / s.esc - cz); g = math.radians(giro) * e; u, v = X * math.cos(g) + Y * math.sin(g), -X * math.sin(g) + Y * math.cos(g); q = np.exp(-((u / r[0]) ** 2 + (v / r[1]) ** 2) ** dura * 1.4); s._poe(q.astype(np.float32), cor, alfa, y0, x0, mascara)
        return s

    def le(s, x, z):
        """cor e alfa nos pontos (x, z)"""
        q = [(s.z1 - z) * s.esc - 0.5, (x - s.x0) * s.esc - 0.5]; pre = s.cor * s.a[..., None]; a = nd.map_coordinates(s.a, q, order=1, mode="constant"); return np.stack([nd.map_coordinates(pre[..., k], q, order=1, mode="constant") for k in range(3)], -1), a


OLHO = dict(x=32.0, z=0.0, meia=17.5, cima=6.6, baixo=4.6, tomba=2.2, cai=0.0, branco="e6dcde", veia="b0808a", iris="7e2226", iris2="c2403c", anel="2a0a0d", pupila="120406", r=7.0, rp=2.9, olhar=(0.0, 0.0), sombra="5a2a2e", sombra_a=0.8, cilio="140b0f", grosso=1.0, asa=4.0, fios=4, fios_b=3, dobra="3a1a1e", dobra_h=4.6, agua="a02c30", agua_a=0.9, olheira="b98f98", olheira_a=0.35, brilho=1.0, fechado=False, umido=0.0, pena=0.0, abre_e=None, abre_d=None)


def _olho(t, sx, o):
    M, hc, hb, tb, cx, cz = o["meia"], o["cima"], o["baixo"], o["tomba"], o["x"], o["z"]; pt = lambda u, v: (sx * (cx + u * M), cz + v); ci = o["cilio"]; gr = o["grosso"]
    cima = [(-1.0, -0.8), (-0.70, hc * 0.50), (-0.22, hc * 0.96), (0.25, hc), (0.66, hc * 0.72 + tb * 0.35), (1.0, tb)]; cima = [(u, v - o["cai"] * (1 - u * u) - o["cai"] * 0.5 * max(0, u) + o["pena"] * float(np.interp(u, [-1, -0.70, -0.22, 0.25, 0.66, 1], [0.5, 2.3, 1.0, -1.1, -2.1, -0.9]))) for u, v in cima]; bx = [(1.0, tb), (0.62, -hb * 0.62 + tb * 0.45), (0.12, -hb), (-0.42, -hb * 0.86), (-0.84, -hb * 0.42), (-1.0, -0.8)]
    P = lambda l: [pt(*q) for q in l]; sc = lambda l, d: [(u, v + d) for u, v in l]; ab = o["dobra_h"]
    # maquiagem e concavidade da palpebra
    so = o["sombra"]; t.forma(P([(-1.05, 0.0), (-0.7, hc * 0.6 + ab), (0.0, hc + ab * 1.9), (0.75, hc + ab * 1.5 + tb), (1.35, tb + ab * 1.1), (1.15, tb - 0.5), (0.3, hc * 0.7), (-0.5, hc * 0.5)]), so, o["sombra_a"] * 0.50, 1.7); t.forma(P([(-1.0, -0.5), (-0.66, hc * 0.55 + ab * 0.75), (0.0, hc + ab * 0.95), (0.7, hc * 0.8 + ab + tb * 0.4), (1.18, tb + 2.0), (1.0, tb), (0.2, hc * 0.9), (-0.5, hc * 0.6)]), so, o["sombra_a"], 0.55)
    t.forma(P([(-0.9, -hb * 0.4), (-0.2, -hb - 0.2), (0.6, -hb * 0.7 + tb * 0.3), (1.08, tb), (0.8, -hb * 0.7 - 1.6), (0.0, -hb - 2.4), (-0.7, -hb - 1.2)]), o["olheira"], o["olheira_a"] * 1.4, 0.8); t.mancha(pt(0.02, -hb - 4.4), (M * 0.85, 3.6), o["olheira"], o["olheira_a"])
    if o["fechado"]:      # palpebra descida: so a linha dos cilios
        ln = [(-1.0, -0.6), (-0.6, -hb * 0.45), (0.0, -hb * 0.78), (0.55, -hb * 0.45 + tb * 0.2), (1.02, tb * 0.8)]; t.forma(P(sc(cima, 0.6)[:] + ln[::-1]), so, o["sombra_a"] * 0.75, 0.5); t.traco(P(sc(ln, 0.9)), [0.2, 1.4, 1.8, 1.4, 0.3], o["agua"], o["agua_a"], 0.12); t.traco(P(ln + [(1.02 + o["asa"] / M, tb + 1.3)]), [0.5, 1.5, 2.1, 2.2, 1.9, 0.15], ci, 1.0)
        for u, v, du, dv in ((0.05, -hb * 0.78, 0.02, -3.6), (0.45, -hb * 0.55 + tb * 0.2, 0.10, -3.3), (0.78, 0.0, 0.18, -2.8), (1.0, tb * 0.7, 0.24, -1.0)): t.traco([pt(u, v), pt(u + du * 0.4, v + dv * 0.55), pt(u + du, v + dv)], [1.4, 0.8, 0.05], ci)
        t.traco(P(sc(cima, ab * 0.45)), [0.1, 0.5, 0.7, 0.6, 0.2], o["dobra"], 0.8, 0.1); return
    mk = t.mascara(P(cima[:-1] + bx[:-1])); t.forma(P(cima[:-1] + bx[:-1]), o["branco"]); t.mancha(pt(-0.95, -0.4), (3.2, 2.6), o["veia"], 0.75, mascara=mk); t.mancha(pt(1.0, tb * 0.6), (3.6, 3.0), o["veia"], 0.55, mascara=mk)
    ix, iz = o["olhar"][0], o["olhar"][1] + 0.4; r = o["r"]; C = np.array([sx * cx + ix, cz + iz]); cir = lambda q, dx=0, dz=0, e=1.06: [(C[0] + dx + q * math.cos(a), C[1] + dz + q * e * math.sin(a)) for a in np.arange(20) * TAU / 20]
    t.forma(cir(r), o["anel"], 1.0, 0.10, mascara=mk); t.forma(cir(r * 0.86), o["iris"], 1.0, 0.25, mascara=mk); im = np.minimum(mk, t.mascara(cir(r * 0.86), 0.2)); t.mancha((C[0], C[1] - r * 0.55), (r * 0.80, r * 0.55), o["iris2"], 0.95, mascara=im)
    for q in range(16): a = q * TAU / 16 + 0.2; t.traco([(C[0] + r * 0.42 * math.cos(a), C[1] + r * 0.42 * math.sin(a)), (C[0] + r * 0.82 * math.cos(a), C[1] + r * 0.82 * math.sin(a))], [0.5, 0.12], o["anel"] if q % 2 else o["iris2"], 0.45, mascara=im)
    t.forma(cir(o["rp"]), o["pupila"], 1.0, 0.12, mascara=mk); t.traco(P(sc(cima, -1.5)), [2.5, 3.6, 4.2, 3.8, 2.4], "2a1a22", 0.62, 0.7, mascara=mk)      # sombra da palpebra sobre o olho
    if o["brilho"]: t.forma([(C[0] - 2.6 + q[0], C[1] + 2.4 + q[1]) for q in ((-1.1, 0), (0, 1.2), (1.1, 0.1), (0, -1.1))], "fff6f4", 0.95 * o["brilho"], 0.06, mascara=mk); t.mancha((C[0] + 2.3, C[1] - 3.0), (1.1, 0.8), "ffd8d0", 0.55 * o["brilho"], mascara=mk)
    if o["umido"]: t.traco(P(sc(bx[1:-1], 0.9)), [0.2, 1.5, 1.9, 1.5, 0.2], "fff4f2", 0.80 * o["umido"], 0.22, mascara=mk); t.mancha((C[0] + 1.2, C[1] - r * 0.62), (3.0, 1.2), "fff0ee", 0.60 * o["umido"], mascara=mk); t.mancha(pt(0.55, -hb * 0.25 + tb * 0.3), (2.0, 1.5), "ffffff", 0.55 * o["umido"], mascara=mk)
    # linha d'agua, cilios e dobra
    t.traco(P(bx), [0.9, 1.1, 0.8, 0.7, 0.6, 0.4], o["agua"], o["agua_a"], 0.12); t.traco(P(sc(bx[:4], -0.75)), [1.1, 0.75, 0.5, 0.1], ci, 0.85, 0.06); t.traco(P(cima + [(1.0 + o["asa"] / M, tb + 1.6)]), [0.6 * gr, 1.5 * gr, 2.0 * gr, 2.3 * gr, 2.9 * gr, 2.4 * gr, 0.1], ci)
    for q in range(o["fios"]): u = 0.52 + 0.48 * q / max(1, o["fios"] - 1); v = float(np.interp(u, [c[0] for c in cima], [c[1] for c in cima])); L = 3.6 + 1.6 * q / max(1, o["fios"]); a = math.radians(66 - 13 * q); t.traco([pt(u, v), pt(u + math.cos(a) * L * 0.55 / M, v + math.sin(a) * L * 0.45), pt(u + math.cos(a) * L * 1.15 / M, v + math.sin(a) * L)], [1.5 * gr, 0.9 * gr, 0.05], ci)
    for q in range(o["fios_b"]): u = (0.10, 0.55, 0.88, 0.32)[q]; v = float(np.interp(-u, [-c[0] for c in bx], [c[1] for c in bx])); t.traco([pt(u, v), pt(u + 0.05 + 0.10 * u, v - 1.7), pt(u + 0.04 + 0.16 * u, v - 3.4)], [1.25 * gr, 0.7 * gr, 0.05], ci)
    t.traco(P(sc(cima[:-1], ab) + [(1.16, tb + ab * 0.55)]), [0.1, 0.55, 0.75, 0.75, 0.6, 0.1], o["dobra"], 0.85, 0.08)


def olhos(t, **k):
    """dois olhos iguais; e_x ou d_x vale so para o olho esquerdo (dela) ou direito"""
    for l, sx in (("e", 1), ("d", -1)):
        o = {**OLHO, **{q: v for q, v in k.items() if q[:2] not in ("e_", "d_")}, **{q[2:]: v for q, v in k.items() if q[:2] == l + "_"}}; o["olhar"] = tuple(o["olhar"]); _olho(t, sx, o)
    return t


def sobrancelhas(t, cor="17141a", x0=13.5, x1=50, z=20.0, arco=5.0, tomba=1.0, larg=(1.6, 2.2, 1.7, 0.25), alfa=1.0, fios=0, borra=0.12, e_dz=0.0, d_dz=0.0):
    for sx, dz in ((1, e_dz), (-1, d_dz)):
        m = lambda q: x0 + (x1 - x0) * q; pts = [(sx * m(0), z + dz - tomba), (sx * m(0.35), z + dz + arco * 0.62), (sx * m(0.68), z + dz + arco), (sx * m(1), z + dz + arco * 0.15 + tomba)]; t.traco(pts, larg, cor, alfa, borra)
        if fios:      # sobrancelha cheia: pelos um a um
            q = spline(pts, 40); g = np.random.default_rng(4); L = np.interp(np.linspace(0, 1, 40), np.linspace(0, 1, len(larg)), larg)
            for i in range(fios): j = g.integers(0, 38); p = q[j] + [0, g.normal(0, 0.28) * L[j]]; a = math.radians(np.interp(j, [0, 38], [72, 8]) + g.normal(0, 9)); t.traco([tuple(p), (p[0] + sx * math.cos(a) * 3.6, p[1] + math.sin(a) * 3.0)], [0.55, 0.08], cor, 0.8)
    return t


def nariz(t, z=-35.0, asa=8.5, sombra="b98e94", linha="5a3238", luz="fffaf8", rosa="d99a9c", lado=1, forca=1.0, narina=0.75, ponte=0.5):
    t.forma([(lado * 5.5, 6), (lado * 7.5, -10), (lado * 10.0, z + 6), (lado * (asa + 1.5), z - 3), (lado * 5.0, z - 5), (lado * 3.6, z + 3), (lado * 3.4, -12)], sombra, 0.42 * forca, 1.5); t.mancha((0, z), (9.5, 7.0), rosa, 0.50 * forca); t.forma([(-asa * 0.8, z - 4.5), (0, z - 7.2), (asa * 0.8, z - 4.5), (0, z - 2.6)], sombra, 0.75 * forca, 0.9)
    t.traco([(3.0, z - 5.6), (5.0, z - 4.9), (6.7, z - 5.6)], [0.3, 1.3, 0.2], linha, narina, 0.15, espelha=True); t.traco([(asa, z + 2.0), (asa + 1.2, z - 2.0), (asa - 0.6, z - 5.0)], [0.1, 0.7, 0.15], linha, 0.55 * forca, 0.15, espelha=True); t.mancha((-lado * 0.8, z + 2.0), (2.2, 2.4), luz, 0.55 * forca)
    if ponte: t.traco([(-lado * 0.6, 4), (-lado * 0.8, -12), (-lado * 0.8, z + 8)], [0.4, 2.2, 0.8], luz, 0.35 * ponte, 0.6)
    return t


def boca(t, z=-56.5, meia=21.0, sorri=3.0, linha="4a1a20", labio="9a4a50", labio_a=0.75, cima=3.6, baixo=5.2, brilho=0.8, sombra="b98e94", torto=0.0, canto=1.0, aberta=0.0, dentes="efe6da", dentro="2a0c10", arco=0.8):
    s = lambda u: z + sorri * abs(u) ** 1.7 - 0.6 + torto * u; ln = [(u * meia, s(u) + (0.5 if u == 0 else 0)) for u in (-1, -0.62, -0.28, 0, 0.28, 0.62, 1)]
    up = [(-meia * 0.88, s(-0.88)), (-meia * 0.42, s(-0.42) + cima * 0.72), (-meia * 0.15, z + cima), (0, z + cima - arco), (meia * 0.15, z + cima), (meia * 0.42, s(0.42) + cima * 0.72), (meia * 0.88, s(0.88))]; lo = [(meia * 0.80, s(0.80)), (meia * 0.45, s(0.45) - baixo * 0.80 - aberta), (0, z - baixo - aberta), (-meia * 0.45, s(-0.45) - baixo * 0.80 - aberta), (-meia * 0.80, s(-0.80))]
    t.forma(up + [(u * meia, s(u)) for u in (0.4, 0, -0.4)], labio, labio_a * 0.95, 0.35); t.forma(lo + [(u * meia, s(u)) for u in (-0.4, 0, 0.4)], labio, labio_a * 0.80, 0.55); t.mancha((0, z - baixo * 0.45 - aberta), (meia * 0.42, baixo * 0.42), labio, labio_a * 0.45)
    if aberta: q = [(u * meia * 0.82, s(u * 0.82) + 0.3) for u in (-1, -0.5, 0, 0.5, 1)] + [(u * meia * 0.82, s(u * 0.82) - aberta * (1 - u * u) - 0.4) for u in (1, 0.5, 0, -0.5, -1)]; t.forma(q, dentro, 1.0, 0.1); mk = t.mascara(q); de = [(u * meia * 0.78, s(u * 0.78) + 1.2) for u in (-1, -0.5, 0, 0.5, 1)] + [(u * meia * 0.70, s(u * 0.70) - aberta * 0.46 * (1 - 0.72 * abs(u) ** 2.4)) for u in (1, 0.6, 0, -0.6, -1)]; t.forma(de, dentes, 1.0, 0.12, True, mk); [t.traco([(u * meia, s(u) + 0.6), (u * meia, s(u) - aberta * 0.40 * (1 - abs(u) ** 2))], [0.35, 0.2], "a08a78", 0.45, 0.05, mk) for u in (-0.50, -0.33, -0.165, 0.0, 0.165, 0.33, 0.50)]
    t.traco(ln, [0.7, 0.9, 1.0, 1.25, 1.0, 0.9, 0.7], linha, 1.0, 0.10)
    if canto: [t.mancha((e * meia, s(e) + 0.2), (1.5, 1.3), linha, 0.85 * canto) for e in (1, -1)]; t.mancha((meia + 1.2, s(1) - 0.6), (3.0, 3.2), sombra, 0.5 * canto, espelha=True)
    t.forma([(-meia * 0.42, z - baixo - aberta - 1.6), (0, z - baixo - aberta - 2.4), (meia * 0.42, z - baixo - aberta - 1.6), (0, z - baixo - aberta - 5.2)], sombra, 0.50, 1.1)
    if brilho: [t.forma([(x, z - baixo * k - aberta), (x + 1.7, z - baixo * k + 0.7 - aberta), (x + 3.1, z - baixo * k + 0.5 - aberta), (x + 1.6, z - baixo * k - 0.3 - aberta)], "fff2f0", brilho, 0.12) for x, k in ((-4.5, 0.50), (0.8, 0.52))]
    return t


def pele(base, sombra, luz=None, rosa=None, rosa_a=0.5, forma=0.55, oc=0.85, manchas=(), sem=1, sarda=0.0):
    """pintor da pele: luz de cima, sombra colorida, oclusao, sombra da franja. manchas: [(cor, escala por metro, forca, corte)]"""
    B, S = rgb(base), rgb(sombra); L = rgb(luz) if luz else np.clip(B * 1.05 + 0.02, 0, 1); R = rgb(rosa) if rosa else None

    def f(c):
        k = c.N @ LUZ; cor = np.broadcast_to(B, (*k.shape, 3)).copy()
        for h, e, fo, co in manchas: cor = mist(cor, rgb(h), np.clip((fbm(c.P * e, sem + int(e)) - co) * 2.4, 0, 1) * fo)
        n = ruido(c.P * 90, sem) * 0.06; cor = mist(cor, S, (1 - passo(k + n, -0.35, 0.42)) * forma); cor = mist(cor, L, passo(k + n, 0.62, 0.98) * 0.55); return mist(cor, S * 0.72, np.clip((1 - c.ao) * 1.25, 0, 1) * oc)
    return f


def pinta_rosto(cab, pele_, tinta, sombra="8d6a78", franja=0.55, vermelho=((44, -22, 15, 10, 0.45),), rosa="dd9a9c", extra=None):
    """pele em 3D + a tela pintada de frente; a franja projeta sombra"""
    def f(c):
        cor = pele_(c); q = cab.mm(c.P); x, y, z = q[..., 0], q[..., 1], q[..., 2]; fr = passo(-c.N[..., 1], -0.05, 0.30) * (y < 10)
        for cx, cz, rx, rz, a in vermelho: cor = mist(cor, rgb(rosa), np.exp(-(((np.abs(x) - cx) / rx) ** 2 + ((z - cz) / rz) ** 2) * 1.3) * a * fr)
        if extra: cor = extra(c, cor, x, y, z, fr)
        t, a = tinta.le(x, z); a = a * fr; cor = cor * (1 - a[..., None]) + t * fr[..., None]; return mist(cor, cor * rgb(sombra) * 1.25, c.franja * franja * (0.35 + 0.65 * fr))
    return f
