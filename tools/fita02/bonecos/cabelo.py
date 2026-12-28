# -*- coding: utf-8 -*-
"""cabelo.py  Cabelo em mechas esculpidas: calota presa no cranio + laminas grossas de seis lados que nascem nela.

Caminho de uma mecha: lista de pontos em mm da cabeca (rosto.Cabeca). ("c", az, el, h) = ponto colado no cranio, h mm para fora
(az 0 = testa, 90 = esquerda dela, 180 = nuca; el 90 = topo). (x, y, z) = ponto solto. A mecha deita na cabeca, engrossa e termina em ponta."""
from rosto import *
SEC = np.array([(-1.0, 0.0), (-0.60, 0.66), (0.0, 1.0), (0.60, 0.66), (1.0, 0.0), (0.0, -0.40)])


def pesos_cabelo(b, W, solto=1.0):
    """em cima do queixo segue a cabeca; o que cai segue o tronco"""
    c = b.c; J = b.J; z = W[..., 2]; zq = b.cab.m([0, 0, -86 * b.cab.F["comp"]])[2]; zs = [zq, J["pescoco"][2] - 0.01, J["peito"][2] - 0.02, J["coluna2"][2], J["coluna1"][2]]; on = ["cabeca", "pescoco", "peito", "coluna2", "coluna1"]
    P = np.zeros((*z.shape, len(c.nomes))); t = np.clip(np.interp(-z, [-q for q in zs], range(5)), 0, 4); i = np.minimum(t.astype(int), 3); f = t - i; A = np.array([c.ix[o] for o in on]); np.put_along_axis(P, A[i][..., None], (1 - f)[..., None], -1); np.put_along_axis(P, A[i + 1][..., None], f[..., None], -1); q = P[..., c.ix["pescoco"]] * 0.6; P[..., c.ix["pescoco"]] -= q; P[..., c.ix["cabeca"]] += q * 0.5; P[..., c.ix["peito"]] += q * 0.5; return solta(b, W, P)


# ------------------------------------------------------------------ cabelo que balanca: correntes de ossos com mola (SpringBoneSimulator3D no jogo)
def correntes(b, z0, z1, x=(0.075, 0.105), y=(0.115, -0.085), n=3, pai="peito"):
    """quatro correntes, da nuca ate a ponta: T/F (costas, frente) x E/D (esquerda, direita dela). Chamar logo depois de criar o Boneco"""
    yc = b.J["peito"][1]; ex = []
    for k, (f, xx, yy) in enumerate((("T", x[0], y[0]), ("F", x[1], y[1]))):
        for l, sx in (("E", 1), ("D", -1)):
            p = [np.array([sx * xx, yc + yy, z0 + (z1 - z0) * i / n]) for i in range(n + 1)]; ex += [("cabelo_%s%s%d" % (f, l, i + 1), pai if i == 0 else "cabelo_%s%s%d" % (f, l, i), p[i], p[i + 1]) for i in range(n)]
    b.c.ganha(ex); b.solto = dict(z0=z0, z1=z1, yc=yc, n=n, forca=0.92)


def solta(b, W, P):
    """passa o peso do que cai abaixo do ombro para as correntes"""
    q = getattr(b, "solto", None)
    if q is None: return P
    ix = b.c.ix; z = W[..., 2]; n = q["n"]; w = passo(q["z0"] - z, 0.0, 0.11) * q["forca"]; e = passo(W[..., 0], -0.03, 0.03); f = passo(q["yc"] - W[..., 1], -0.02, 0.05); t = np.clip((q["z0"] - z) / (q["z0"] - q["z1"]), 0, 1) * n - 0.5; P = P * (1 - w)[..., None]
    for i in range(n):
        k = np.clip(1 - np.abs(np.clip(t, 0, n - 1) - i), 0, 1) * w
        for a, wa in (("F", f), ("T", 1 - f)):
            for l, wl in (("E", e), ("D", 1 - e)): P[..., ix["cabelo_%s%s%d" % (a, l, i + 1)]] += k * wa * wl
    return P


class Pano:
    """superficie do corpo vestido, para o cabelo comprido cair por fora dela (mm da cabeca)"""
    def __init__(s, b, folga=20.0, pecas=()):
        s.b, s.folga = b, folga
        if pecas: a = Alvo(pecas); s.V, s.T, s.N = a.V, a.T, a.N
        else: m = b.c.m_tronco[b.c.f].all(1); s.V, s.T = b.c.v, b.c.f[m].astype(np.int32); s.N = None

    def y(s, x, z, lado):
        """lado +1 = costas, -1 = frente: ate onde o corpo chega em y"""
        o = s.b.cab.m(np.stack([x, np.full_like(x, 600.0 * lado), z], 1)); r, f, _ = _raios(o, np.repeat([[0, -1.0 * lado, 0]], len(o), 0), s.V, s.T); y = 600.0 * lado - lado * r / s.b.cab.e; return np.where(f >= 0, y + lado * s.folga, np.nan)


from rosto import _raios


def caminho(b, pts, n, pano=None, curva=0.55):
    """reamostra com mais pontos onde a mecha dobra"""
    q = []
    for p in pts: q.append(b.cab.cranio(p[1], p[2], p[3]) if p[0] == "c" else np.asarray(p, float))
    q = spline(np.array(q), 240); d = np.diff(q, axis=0); L = np.linalg.norm(d, axis=1); T = d / L[:, None]; a = np.arccos(np.clip((T[1:] * T[:-1]).sum(1), -1, 1)); a = nd.gaussian_filter1d(np.concatenate([[0], a]), 4); m = L / L.sum() * (1 - curva) + a / max(a.sum(), 1.2) * curva; m = np.concatenate([[0], np.cumsum(m)]); x = np.interp(np.linspace(0, m[-1], n), m, np.arange(240)); q = np.stack([np.interp(x, np.arange(240), q[:, j]) for j in range(3)], 1); caminho.t = x / 239
    if pano is not None:
        fora = q[:, 2] < -120; lado = np.where(q[:, 1] > 12, 1, -1)
        for l in (1, -1):
            m = fora & (lado == l)
            if m.any():
                y = pano.y(q[m, 0], q[m, 2], l); y = np.where(np.isnan(y), q[m, 1], y); q[m, 1] = np.maximum(q[m, 1], y) if l > 0 else np.minimum(q[m, 1], y)
        k = fora.copy(); k[[0, -1]] = False; i = np.flatnonzero(k); q[i, 1] = q[i, 1] * 0.5 + (q[i - 1, 1] + q[i + 1, 1]) * 0.25
    return q


PERFIL = (0.45, 0.85, 1.0, 0.98, 0.86, 0.62, 0.05)


def mecha(b, pts, larg, tinta, esp=0.17, perfil=PERFIL, giro=(0,), seg=None, pano=None, sem=0, dens=1500, extra=None, normal=None, nome="mecha"):
    """larg em mm; esp = grossura / largura; giro: torcao em graus ao longo da mecha"""
    q0 = caminho(b, pts, 60, pano); L = np.linalg.norm(np.diff(q0, axis=0), axis=1).sum(); dT = norma(np.diff(q0, axis=0)); gi = np.degrees(np.arccos(np.clip((dT[1:] * dT[:-1]).sum(1), -1, 1))).sum(); n = seg or int(np.clip(L / 48 + gi / 24, 6, 20)); q = caminho(b, pts, n, pano); t = caminho.t; T = norma(np.gradient(q, axis=0)); ce = q - np.array([0, 6, 14.0]); ho = q - np.array([0, 10.0, 0]); ho[:, 2] = 0; w = passo(q[:, 2], -70, 0)[:, None]; N = norma(norma(ce) * w + norma(ho) * (1 - w)) if normal is None else np.repeat([norma(normal)], n, 0)
    N = norma(N - (N * T).sum(1)[:, None] * T); W = np.cross(T, N); a = np.radians(interp(t, np.linspace(0, 1, len(giro)), giro))[:, None]; N, W = N * np.cos(a) + W * np.sin(a), W * np.cos(a) - N * np.sin(a); hw = interp(t, np.linspace(0, 1, len(perfil)), perfil) * larg / 2; e = hw * 2 * esp
    G = q[:, None] + W[:, None] * (SEC[None, :, :1] * hw[:, None, None]) + N[:, None] * (SEC[None, :, 1:] * e[:, None, None]); G = b.cab.m(G); return b.poe(massa(b, Peca(nome, G, pesos_cabelo(b, G), tinta, "0.60|0|0", True, dens, 75, tampa=(True, False), extra=dict(cabelo=True, sem=sem, t=t, **(extra or {})))))


def massa(b, p, w=0.55):
    """normal de massa: a mecha recebe luz como parte da cabeleira, nao como um cano"""
    def px(V): q = b.cab.mm(V); c = q - np.array([0, 10, 10.0]); h = q - np.array([0, 10.0, 0]); h[..., 2] = 0; k = passo(q[..., 2], -90, 0)[..., None]; return norma(norma(c) * k + norma(h + [0, 0, 1e-3]) * (1 - k))
    fr = (p.NG * px(p.G)).sum(2, keepdims=True); p.NG = norma(p.NG * (1 - w * (fr > -0.2)) + px(p.G) * w * (fr > -0.2)); q = px(p.V[p.T]); fr = (p.NC * q).sum(2, keepdims=True); p.NC = norma(p.NC * (1 - w * (fr > -0.2)) + q * w * (fr > -0.2)); return p


def fio(b, pts, larg, tinta, n=9, pano=None, sem=0):
    """fio solto: tres lados, fino"""
    q = caminho(b, pts, n, pano); T = norma(np.gradient(q, axis=0)); A = norma(np.cross(T, [0.3, 1.0, 0.1])); B = np.cross(T, A); hw = interp(np.linspace(0, 1, n), [0, 0.25, 0.7, 1], [0.6, 1.0, 0.8, 0.05]) * larg / 2; an = np.arange(3) * TAU / 3; G = b.cab.m(q[:, None] + (A[:, None] * np.cos(an)[None, :, None] + B[:, None] * np.sin(an)[None, :, None]) * hw[:, None, None]); return b.poe(Peca("fio", G, pesos_cabelo(b, G), tinta, "0.60|0|0", True, 700, 180, extra=dict(cabelo=False, sem=sem, fio=True)))


def calota(b, tinta, linha, h=(9, 10, 9, 7, 1.0), n=30, topo=(0, 90), dens=1500, rows=9, onda=0.0):
    """casca do couro cabeludo. linha: [(az, el)] da raiz do cabelo (interpolada); h: altura do topo a borda"""
    az = np.arange(n) * 360 / n; la = np.array(sorted(linha)); el = np.interp(az, np.concatenate([la[:, 0] - 360, la[:, 0], la[:, 0] + 360]), np.tile(la[:, 1], 3)); G = []
    for i in range(rows): t = (i + 0.35) / (rows - 0.65); e = 90 - (90 - el) * t; hh = interp(t, np.linspace(0, 1, len(h)), h); hh = hh + onda * np.sin(np.radians(az * 9)) * min(1, t * 2) * (t < 0.95); G.append(b.cab.cranio(az, e, hh))
    G = b.cab.m(np.array(G)); return b.poe(Peca("calota", G, b.c.rigido(G.shape[:2], cabeca=1), tinta, "0.60|0|0", True, dens, 80, tampa=((0, 0, 0.0), False), extra=dict(cabelo=True, calota=True, sem=3)))


def pinta_cabelo(base, luz, sombra, brilho, linha, fios=1.0, brilho_a=0.55, banda=(0.52, 0.17), ponta=None, ponta_a=0.0, risco=0.75):
    """lamina pintada: fios ao longo, borda escura de nanquim, faixa de brilho onde o cabelo dobra"""
    B, Lz, S, H, K = (rgb(x) for x in (base, luz, sombra, brilho, linha)); Pt = rgb(ponta) if ponta else None

    def f(c):
        sem = c.peca.extra.get("sem", 0); cal = c.peca.extra.get("calota"); m = c.peca.extra.get("fio")
        if cal: x = c.u * 60; s = np.stack([np.cos(c.u * TAU) * 14, np.sin(c.u * TAU) * 14, c.v * 1.2], -1); cr = np.zeros_like(c.u)
        else: q = c.u * 6; cr = np.where(q <= 4, (q - 2) / 2, np.sign(q - 5) * -1 * (1 - np.abs(q - 5)) * 1.0); s = np.stack([cr * 4.2 + sem * 1.7, c.vm * 3.2, np.where(q <= 4, 0.0, 5.0) + sem * 0.9], -1)
        fi = ruido(s, 5) * 0.55 + ruido(s * [2.6, 1.3, 1], 8) * 0.40 + ruido(s * [6.0, 1.5, 1], 9) * 0.22; fi = fi * fios; k = c.N @ LUZ; cor = np.broadcast_to(B, (*k.shape, 3)).copy()
        cor = mist(cor, S, (1 - passo(k + fi * 0.45, -0.45, 0.45)) * 0.85); cor = mist(cor, Lz, passo(k + fi * 0.7, 0.30, 1.05) * 0.85); g = np.exp(-((c.N[..., 2] - banda[0] + fi * 0.10) / banda[1]) ** 2) * passo(-c.N[..., 1] * 0.5 + 0.55 + 0.4 * np.abs(c.N[..., 0]), 0.25, 0.8) * passo(fi, -0.30, 0.45); cor = mist(cor, H, g * brilho_a)
        if m: return mist(cor, K, np.full(k.shape, 0.35))
        if not cal:
            g_ = np.random.default_rng(100 + sem); r = np.zeros(k.shape)      # riscos de pincel que acompanham a mecha
            for _ in range(3): p, a, b_ = g_.uniform(-0.75, 0.75), g_.uniform(0.0, 0.45), g_.uniform(0.6, 1.0); ce = p * (1 - 0.35 * c.v) + 0.10 * np.sin(c.v * 4 + p * 9); r = np.maximum(r, np.exp(-((cr - ce) / 0.045) ** 2) * passo(c.v, a, a + 0.12) * (1 - passo(c.v, b_ - 0.15, b_)) * (c.u * 6 <= 4))
            cor = mist(cor, K, r * risco); bd = passo(np.abs(cr), 0.80, 0.97) * (c.u * 6 <= 4.2); cor = mist(cor, K, bd * 0.80 * passo(c.v, 0.02, 0.2)); cor = mist(cor, S, (1 - passo(c.v, 0.0, 0.16)) * 0.35)
            if Pt is not None: cor = mist(cor, Pt, passo(c.v, 0.55, 1.0) * ponta_a)
        else: cor = mist(cor, S, passo(c.v, 0.80, 1.0) * 0.6)
        return mist(cor, K, np.clip((1 - c.ao) * 1.15, 0, 1) * 0.80)
    return f
