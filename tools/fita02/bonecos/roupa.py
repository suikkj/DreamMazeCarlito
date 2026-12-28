# -*- coding: utf-8 -*-
"""roupa.py  Corpo e roupa dos bonecos: cada peca e modelada na medida do manequim (kit.Corpo) e pintada a mao por codigo.

Angulos dos aneis: 0 = costas, 180 = frente, 90 = direita dela (-X), 270 = esquerda dela (+X). Metros. Coordenada t dos membros:
0..1 = braco ou coxa, 1..2 = antebraco ou canela, 2..3 = palma."""
from cabelo import *
from rosto import _raios
Zu = np.array([0, 0, 1.0])
def gr(n, de=0.0, ate=360.0, fecha=True): return np.radians(np.linspace(de, ate, n + (1 if fecha else 0))[:n])
def fn(x): return x if callable(x) else (lambda *a: x)
def curva(xs, ys): return lambda t, *a: np.interp(t, xs, ys)


def alvo(*pecas): return Alvo(list(pecas))
def por_fora(al, c, n, u, ang, R=0.55):
    """de fora para dentro: a superficie mais externa em cada angulo do anel"""
    c, n = np.asarray(c, float), norma(n); u = norma(np.asarray(u, float) - np.dot(u, n) * n); w = np.cross(n, u); d = np.cos(ang)[:, None] * u + np.sin(ang)[:, None] * w; p, q, ok = al.lanca(c + d * R, -d); r = ((p - c) * d).sum(1); ok = ok & (r > 0) & (r < R)
    if not ok.all(): a = np.asarray(ang) % TAU; r = np.interp(a, np.concatenate([np.sort(a[ok]) - TAU, np.sort(a[ok]), np.sort(a[ok]) + TAU]), np.tile(r[ok][np.argsort(a[ok])], 3)) if ok.any() else np.full(len(a), 0.08)
    return c + d * r[:, None], d, ok
def na_frente(al, x, z, h=0.0, lado=-1):
    """ponto da roupa visto de frente (lado -1) ou de costas (+1), h para fora"""
    x, z = np.atleast_1d(np.asarray(x, float)), np.atleast_1d(np.asarray(z, float)); x, z = np.broadcast_arrays(x, z); p, n, ok = al.lanca(np.stack([x, np.full_like(x, 1.2 * lado), z], 1), [0, -1.0 * lado, 0])
    for f in (0.94, 0.86, 0.76, 0.6, 0.4, 0.0):      # caiu fora da roupa: anda para dentro ate achar pano
        if ok.all(): break
        i = ~ok; p2, n2, o2 = al.lanca(np.stack([x[i] * f, np.full(i.sum(), 1.2 * lado), z[i]], 1), [0, -1.0 * lado, 0]); j = np.flatnonzero(i)[o2]; p[j] = np.stack([x[j], p2[o2][:, 1], z[j]], 1); n[j] = n2[o2]; ok[j] = True
    if not ok.all(): y = np.median(p[ok][:, 1]) if ok.any() else 0.1 * lado; p[~ok] = np.stack([x[~ok], np.full((~ok).sum(), y), z[~ok]], 1); n[~ok] = [0, lado, 0]
    q = p + n * h; return (q[0], n[0]) if len(q) == 1 else (q, n)


# ------------------------------------------------------------------ tronco e membros
def centro(b, z):
    q = b.c.corte(np.array([0, 0, z]), Zu, b.c.m_tronco); return np.array([0, (q[:, 1].min() + q[:, 1].max()) / 2, z])


def tronco(b, nome, zs, folga, tinta, nc=24, ang=None, fecha=True, mat="0.85|0|0", dens=1000, P=None, casco=True, tampa=(False, False), suave=1, lisa=60, extra=None, dobra_z=None, junta=True):
    """aneis horizontais. folga(t, a) em metros; ang: angulos (abre a peca se nao der a volta)"""
    ang = gr(nc) if ang is None else ang; zs = np.asarray(zs, float); f = fn(folga); G = []
    for i, z in enumerate(zs):
        c = centro(b, z); r = b.c.raio(c, Zu, [0, 1.0, 0], b.c.m_tronco, ang, casco); G.append((c, r))
    R = np.array([g[1] for g in G]); C = np.array([g[0] for g in G])
    for _ in range(suave): q = np.pad(R, ((1, 1), (0, 0)), mode="edge"); R = (q[:-2] + 2 * q[1:-1] + q[2:]) / 4
    t = np.linspace(0, 1, len(zs)); R = R + np.array([[f(x, a) for a in ang] for x in t]); d = np.stack([-np.sin(ang), np.cos(ang), ang * 0], 1); g = C[:, None] + d[None] * R[..., None]
    if dobra_z is not None: g[..., 2] += np.array([[dobra_z(x, a) for a in ang] for x in t])
    P = b.c.pesos(g, b.c.m_tronco, chave="tronco") if P is None else P; p = Peca(nome, g, P, tinta, mat, fecha, dens, lisa, tampa=tampa, fora=(lambda m: m - np.array([0, 0.0, 0]) * m - [0, float(C[:, 1].mean()), 0] * np.ones_like(m) - m * [0, 0, 1.0]) if not fecha else None, extra=extra); p.C, p.R, p.ang, p.zs = C, R, ang, zs; return b.poe(p) if junta else p


def eixo(b, l, tipo):
    J = b.J; n = ("braco_", "antebraco_", "mao_", "medio1_") if tipo == "braco" else ("coxa_", "canela_", "pe_"); return np.array([J[x + l] for x in n])


def anel_membro(b, l, tipo, t, nc, ang, masc, u0, rt=None, casco=True):
    E = eixo(b, l, tipo); k = min(max(int(math.floor(t)), 0), len(E) - 2); f = t - k; c = E[k] + (E[k + 1] - E[k]) * f; d = [norma(E[i + 1] - E[i]) for i in range(len(E) - 1)]; n = d[k]
    if f < 0.18 and k > 0: n = norma(d[k - 1] * (0.5 - f / 0.36) + d[k] * (0.5 + f / 0.36))
    if f > 0.82 and k < len(d) - 1: n = norma(d[k + 1] * (0.5 - (1 - f) / 0.36) + d[k] * (0.5 + (1 - f) / 0.36))
    tm = max(t, rt) if rt is not None else t; kk = min(max(int(math.floor(tm)), 0), len(E) - 2); cm = E[kk] + (E[kk + 1] - E[kk]) * (tm - kk); r = b.c.raio(cm, n if tm == t else d[kk], u0, masc, ang, casco, 0.16); u = norma(np.asarray(u0, float) - np.dot(u0, n) * n); w = np.cross(n, u); return c, n, np.cos(ang)[:, None] * u + np.sin(ang)[:, None] * w, r


def anel_ombro(b, l, t, ang, u0):
    """t < 0: o anel entra no peito e gira para a horizontal, formando a curva do deltoide"""
    A, B = b.J["braco_" + l], b.J["antebraco_" + l]; sx = 1 if l == "E" else -1; s_ = float(np.linalg.norm(B - A)) * -t; fora = norma([sx, 0, -0.10]); w = float(passo(s_ / (0.0825 * b.k), 0.0, 0.80)); n = norma(norma(B - A) * (1 - w) + fora * w); c = A + np.array([-sx * 0.97, 0, 0.14]) * s_; u = norma(np.asarray(u0, float) - np.dot(u0, n) * n); v = np.cross(n, u); return c, np.cos(ang)[:, None] * u + np.sin(ang)[:, None] * v


def membro(b, nome, l, tipo, ts, folga, tinta, nc=12, mat="0.85|0|0", dens=1000, tampa=(False, False), casco=True, rt=None, desce=None, lisa=60, masc=None, extra=None, P=None, junta=True, u0=(0, 1.0, 0), aperta=1.0):
    """manga, perna de calca, meia ou braco nu. folga(t, a) em metros; aperta multiplica o raio medido"""
    ang = gr(nc) * (1 if l == "D" else -1); f = fn(folga); ma = (b.c.wb if tipo == "braco" else b.c.wp)[l] > 0.4; ma = ma if masc is None else masc; rt = (0.16 if tipo == "braco" else 0.22) if rt is None else rt; G, ce, ra = [], [], []; ap = fn(aperta)
    if tipo == "braco":
        sf = b.c.P[:, [i for n, i in b.c.ix.items() if n.endswith("_" + l) and n[:-2].rstrip("0123456789") in ("polegar", "indicador", "medio", "anelar", "minimo")]].sum(1); ma = ma & (sf < 0.5)
    for t in ts:
        c, n, d, r = anel_membro(b, l, tipo, t, nc, ang, ma, u0, rt, casco)
        if tipo == "braco" and t < 0: c, d = anel_ombro(b, l, t, ang, u0)
        r = r * ap(t) + np.array([f(t, a) for a in ang]); g = c + d * r[:, None]; g = g + (np.asarray(desce(t)) if desce else 0); G.append(g); ce.append(c); ra.append(r)
    G = np.array(G); P = b.c.pesos(G, ma, chave=tipo + l) if P is None else P; p = Peca(nome, G, P, tinta, mat, True, dens, lisa, tampa=tampa, extra=dict(lado=1 if l == "E" else -1, **(extra or {}))); p.ce, p.ra, p.ts, p.ang = np.array(ce), np.array(ra), np.array(ts), ang; return b.poe(p) if junta else p


class Casca:
    """superficie da roupa em (altura, angulo): para colete, lapela e alca pousarem nela"""
    def __init__(s, b, al, z0, z1, nz=44, na=120):
        s.z = np.linspace(z0, z1, nz); s.a = np.arange(na) * TAU / na; s.C = np.array([centro(b, z) for z in s.z]); R = []
        for z, c in zip(s.z, s.C): p, d, ok = por_fora(al, c, Zu, [0, 1.0, 0], s.a); r = np.linalg.norm(p - c, axis=1); r[~ok] = np.nan; R.append(r)
        R = np.array(R); i = np.isnan(R); R[i] = np.nanmedian(R) if i.any() else 0; s.R = nd.gaussian_filter(R, (0.8, 0.8), mode=("nearest", "wrap"))

    def __call__(s, z, a, h=0.0):
        """a em graus"""
        z, a, h = np.broadcast_arrays(np.asarray(z, float), np.asarray(a, float), np.asarray(h, float)); um = z.ndim == 0; z, a, h = np.atleast_1d(z), np.atleast_1d(a), np.atleast_1d(h); r = np.radians(a) % TAU; i = (z - s.z[0]) / (s.z[1] - s.z[0]); j = r / TAU * len(s.a); R = nd.map_coordinates(np.concatenate([s.R, s.R[:, :1]], 1), [i, j], order=1, mode="nearest") + h; cy = np.interp(z, s.z, s.C[:, 1]); q = np.stack([-np.sin(r) * R, cy + np.cos(r) * R, z], -1); return q[0] if um else q


def colete(b, ca, tinta, baixo, topo, h=0.007, n=(12, 40), nome="colete", mat="0.7|0|0", dens=1100, abre=0.6, extra=None):
    """veste sem manga: baixo(d) e topo(d) em metros, d = graus a partir da frente (0..180, com sinal: + = esquerda dela)"""
    d = np.concatenate([np.linspace(abre, 36, n[1] // 5 + 2), np.linspace(46, 134, n[1] // 5), np.linspace(146, 180, 4)]); d = np.concatenate([d, 360 - d[:-1][::-1]]); G = []; dd = np.where(d > 180, d - 360, d); z0, z1 = np.array([baixo(x) for x in dd]), np.array([topo(x) for x in dd])
    for i in range(n[0]):
        t = [0, 0.02, *np.linspace(0.12, 0.88, n[0] - 4), 0.98, 1.0][i]; hh = 0.0005 if i in (0, n[0] - 1) else h; G.append(ca(z0 + (z1 - z0) * t, 180 + d, hh))
    G = np.array(G); return lamina(b, nome, G, tinta, None, None, lambda m: (m - [0, float(np.mean(ca.C[:, 1])), 0]) * [1, 1, 0], mat, dens, True, 60, extra, b.c.m_tronco, "tronco")


# ------------------------------------------------------------------ mao
DED = ("indicador", "medio", "anelar", "minimo")
R_DEDO = dict(polegar=0.0104, indicador=0.0086, medio=0.0088, anelar=0.0083, minimo=0.0073)
def dedos(b, l, tinta, grosso=1.0, unha=None, unha_c=0.0055, nc=6, polegar=True, dens=2600, longo=1.0, tintas=None, no=1.06, ponta=0.66):
    """dedos de seis lados que saem de dentro da palma; unha: pintor da lamina da unha (ou None). no: quanto a junta engrossa"""
    c = b.c; J = b.J; e = norma(J["indicador1_" + l] - J["minimo1_" + l])
    for d in (("polegar",) if polegar else ()) + DED:
        q = np.array([J["%s%d_%s" % (d, i, l)] for i in (1, 2, 3, 4)]); os_ = ["%s%d_%s" % (d, i, l) for i in (1, 2, 3)]; T = norma(np.diff(q, axis=0)); ti = [0.0 if d == "polegar" else -0.32, 0.45, 1.0, 1.5, 2.0, 2.55, 2.92]; G, P = [], []; R = R_DEDO[d] * grosso * b.k
        lado = e if d != "polegar" else norma(np.cross(T[1], np.cross(T[1], e) + 0.6 * np.cross(e, T[0]))); an = gr(nc) + PI / nc
        for t in ti:
            k = min(max(int(math.floor(t)), 0), 2); f = t - k; ce = q[k] + (q[k + 1] - q[k]) * f; n = norma(T[k] + T[k - 1]) if k > 0 and f < 0.1 else T[k]; u = norma(lado - (lado @ n) * n); w = np.cross(n, u); r = R * np.interp(t, [-0.32, 0.0, 0.45, 0.9, 1.0, 1.1, 1.5, 1.9, 2.0, 2.1, 2.55, 2.92], [1.02, 1.30 if d == "polegar" else 1.04, 1.02 if d == "polegar" else 0.99, 0.97, 0.97 * no, 0.96, 0.92, 0.90, 0.90 * no, 0.89, 0.84, ponta])
            if longo != 1.0 and t > 0: ce = ce + (q[-1] - q[0]) * (longo - 1) * t / 3
            G.append(ce + (np.cos(an)[:, None] * u * 1.03 + np.sin(an)[:, None] * w * 0.95) * r); p = np.zeros(len(c.nomes)); B = os_[k]; ant = os_[k - 1] if k > 0 else "mao_" + l; s_ = 0.5 + 0.5 * min(1, max(0, f) / 0.25); p[c.ix[B]] = s_ if t >= 0 else 0.0; p[c.ix[ant]] += 1 - p[c.ix[B]]; P.append(np.repeat(p[None], nc, 0))
        G = np.array(G); pt = q[3] + (q[-1] - q[0]) * (longo - 1); b.poe(Peca("dedo_" + d + l, G, np.array(P), (tintas or {}).get(d, tinta), "0.62|0|0", True, dens, 70, tampa=(False, tuple(pt + T[2] * 0.001 - G[-1].mean(0))), extra=dict(dedo=d, lado=1 if l == "E" else -1)))
        if unha is not None:
            n = T[2]; u = norma(lado - (lado @ n) * n); w = np.cross(n, u); w = w * (1 if (w @ dorso(b, l)) > 0 else -1) if d != "polegar" else w * (1 if (w @ (dorso(b, l) + e * 0.8)) > 0 else -1); r = np.linalg.norm(G[-2] - G[-2].mean(0), axis=1).mean(); L_ = []
            for s_, wd, h in ((-0.0085, 0.72, 0.86), (-0.0015, 0.82, 0.92), (unha_c * 0.55, 0.68, 0.74), (unha_c, 0.30, 0.62)): ce = pt + n * s_ * b.k; L_.append([ce + u * r * wd * x + w * r * (h + 0.22 * (1 - x * x)) for x in (-1, -0.45, 0.45, 1)])
            b.poe(Peca("unha", np.array(L_), c.rigido((4, 4), **{os_[2]: 1.0}), unha, "0.25|0|0", False, 2600, 70, fora=w, dupla=True))


def dorso(b, l):
    """para onde olham as costas da mao"""
    J = b.J; n = norma(np.cross(J["medio1_" + l] - J["mao_" + l], J["indicador1_" + l] - J["minimo1_" + l])); return n * (1 if n[0] * (1 if l == "E" else -1) > 0 else -1)


PALMA = ((2.0, 0.0255, 0.0185, 0.0), (2.22, 0.0290, 0.0180, 0.0015), (2.50, 0.0345, 0.0170, 0.0010), (2.78, 0.0372, 0.0150, 0.0), (2.97, 0.0368, 0.0118, 0.0), (3.06, 0.0325, 0.0070, 0.0))      # t, meia largura, meia grossura, desvio para o polegar


def ombro_f(b, l): return min(1.0, 0.275 * b.k / float(np.linalg.norm(b.J["antebraco_" + l] - b.J["braco_" + l])))


def braco_nu(b, l, tinta, de=0.75, fino=0.94, folga=0.0, nc=12, dens=1500, mao=1.0, mat="0.62|0|0", nome="braco_", junta=True):
    """antebraco e palma numa peca so; mao = grossura da palma e do pulso"""
    J = b.J; c = b.c; nu = de < 0; fo_ = ombro_f(b, l); ts = [(t * fo_ if t < 0 else t) for t in ((-0.30, -0.17, -0.06, 0.05, 0.17, 0.35, 0.6, 0.85, 0.93, 1.0, 1.07, 1.15, 1.4, 1.65, 1.86) if nu else (0.10, 0.35, 0.6, 0.85, 1.0, 1.15, 1.4, 1.65, 1.86)) if t >= de - 1e-6]; ts = ([de] if ts[0] - de > 0.04 else []) + ts; ff = fn(folga); fo = (lambda t, a: ff(t, a) + float(np.interp(t / fo_ if t < 0 else t, [-0.30, -0.17, -0.06, 0.05], [-0.042, -0.018, -0.004, 0.0])) * b.k) if nu else folga      # de < 0: braco inteiro nu, com ombro
    p = membro(b, "x", l, "braco", ts, fo, tinta, nc, casco=True, aperta=fino, junta=False); G, P = [g for g in p.G[:, :-1]], [x for x in p.P[:, :-1]]; ang = p.ang; k = b.k * mao
    W = J["mao_" + l]; K = np.mean([J[d + "1_" + l] for d in DED], 0); K = K * 0.5 + (W + norma(J["medio1_" + l] - W) * np.linalg.norm(K - W)) * 0.5; u = norma(K - W); e = J["indicador1_" + l] - J["minimo1_" + l]; e = norma(e - (e @ u) * u); nd_ = np.cross(u, e); nd_ = nd_ * (1 if nd_ @ dorso(b, l) > 0 else -1); a0 = eixo(b, l, "braco"); d1 = norma(a0[2] - a0[1])
    for t, hw, ht, dv in PALMA:
        f = t - 2; ce = W + (K - W) * f + e * dv * k; n = norma(d1 * max(0, 1 - f * 5) + u * min(1, f * 5)); U = norma(np.array([0, 1.0, 0]) - n[1] * n); V = np.cross(n, U); d = np.cos(ang)[:, None] * U + np.sin(ang)[:, None] * V; ph = np.arctan2(d @ nd_, d @ e); x, y = np.cos(ph), np.sin(ph); G.append(ce + e * (np.sign(x) * np.abs(x) ** 0.8 * hw * k)[:, None] + nd_ * (np.sign(y) * np.abs(y) ** 0.9 * ht * k)[:, None]); w = np.zeros((nc, len(c.nomes))); m = min(1.0, 0.55 + f * 3); w[:, c.ix["mao_" + l]] = m; w[:, c.ix["antebraco2_" + l]] = 1 - m; P.append(w)
    q = Peca(nome + l, np.array(G), np.array(P), tinta, mat, True, dens, 80, tampa=(False, True), extra=dict(lado=1 if l == "E" else -1)); return b.poe(q) if junta else q


def tornozelo(b, l, aperta=1.0): K, Q = b.J["canela_" + l], b.J["pe_" + l]; ce = K + (Q - K) * (t_canela(b, l, 0.115 * b.k) - 1); return float(np.clip(float(b.c.raio(ce, Zu, [0, 1.0, 0], b.c.wp[l] > 0.4, gr(12), True, 0.14).mean()) * aperta / (0.040 * b.k), 0.5, 1.1))
def t_canela(b, l, z): K, Q = b.J["canela_" + l], b.J["pe_" + l]; return 1 + (K[2] - z) / (K[2] - Q[2])
def pe_nu(b, l, tinta, unha=None, cano=0.17, larg=1.0, dedao=0.0125, mat="0.62|0|0", aperta=1.0):
    """pe descalco: a mesma forma do calcado, sem sola, com os cinco artelhos"""
    k = b.k; O, f, s, a0, a1, w0, za = pe_medidas(b, l); p = calcado(b, l, tinta, cano * k, larg, -0.024 * k, 0.0, 0.0, mat, 14, 1100, sola_h=0.004, boca=0.0, redondo=1.25, aperta=aperta, torn=tornozelo(b, l, aperta)); w = p.w; de = -1 if l == "E" else 1; Lt = a1 - a0; o = {"artelhos_" + l: 1.0}
    for u, r_, c0, c1 in ((0.60, 1.0, 0.78, 1.0), (0.20, 0.72, 0.80, 0.995), (-0.14, 0.66, 0.79, 0.965), (-0.45, 0.62, 0.76, 0.925), (-0.72, 0.58, 0.72, 0.875)):
        R = dedao * k * r_; pa = O + f * (a0 + Lt * c0) + s * de * u * w + Zu * (0.026 * k * r_ ** 0.3); pb = O + f * (a0 + Lt * c1 - R * 0.6) + s * de * u * w * 1.03 + Zu * R * 0.95; pm = (pa + pb) / 2 + Zu * 0.004 * k; tubo(b, "artelho", [pa, pm, pb], [R * 1.05, R, R * 1.02, R * 0.70], tinta, osso=o, nc=6, mat=mat, dens=1500, n=5)
        if unha: d = norma(pb - pm); X = norma(np.cross(d, Zu)); U = np.cross(X, d); U = U if U[2] > 0 else -U; q = pb + U * R * 0.80; lamina(b, "unha", [[q + d * R * a + X * R * 0.62 * e * w_ + U * R * (0.10 - 0.20 * e * e) for e in (-1, 0, 1)] for a, w_ in ((-0.55, 1.0), (0.25, 0.95), (0.72, 0.55))], unha, o, fora=U, mat="0.3|0|0", dens=2200)
    return p


# ------------------------------------------------------------------ calcado
def pe_medidas(b, l):
    c = b.c; m = c.P[:, [i for n, i in c.ix.items() if n in ("pe_" + l, "artelhos_" + l)]].sum(1) > 0.5; v = c.v[m]; A = b.J["pe_" + l]; T = b.J["artelhos_" + l]; f = T - A; f[2] = 0; f = norma(f); s = np.array([-f[1], f[0], 0]); q = (v - A * [1, 1, 0]) @ np.stack([f, s, Zu], 1); return A * [1, 1, 0], f, s, q[:, 0].min(), q[:, 0].max(), np.abs(q[:, 1]).max(), A[2]


def calcado(b, l, tinta, cano=0.12, larg=1.0, bico=0.010, salto=0.0, folga=0.006, mat="0.45|0|0", nc=14, dens=1200, sola=None, sola_h=0.012, salto_h=0.030, boca=0.004, perfil=None, ponta=0.0, tinta_sola=None, cano_ts=None, redondo=1.0, aperta=1.0, torn=1.0):
    """bota, sapato ou sapatilha numa peca so: o cano desce, vira no tornozelo e vai ate o bico. cano: altura em metros"""
    O, f, s, a0, a1, w, za = pe_medidas(b, l); k = b.k; L = a1 - a0 + bico; a1 = a1 + bico; w = w * larg * 0.92 + folga * 0.5; P2 = lambda a, z: O + f * a + Zu * z; R = []; zt = za + 0.028 * k      # pares frente/tras dos aneis
    if cano > zt + 0.02:
        ts = np.linspace(cano, zt + 0.012, cano_ts or max(3, int((cano - zt) / 0.055) + 1)); K, Q = b.J["canela_" + l], b.J["pe_" + l]
        for i, z in enumerate(ts):
            t = (K[2] - z) / (K[2] - Q[2]); ce = K + (Q - K) * t; ang = np.array([0, PI / 2, PI, 1.5 * PI]); r = b.c.raio(ce, Zu, -f, b.c.wp[l] > 0.4, ang, True, 0.14) * aperta; u = i / max(1, len(ts) - 1); fo = folga + boca * max(0, 1 - i / 1.2) + (perfil(u) if perfil else 0); o = (ce - O) @ f; R.append(((o + r[2] + fo, z), (o - r[0] - fo, z), (r[1] + r[3]) / 2 + fo, 0.0, (ce - O) @ s))
        zc = [(0.052 * torn, 0.112), (-0.046 * torn, 0.104)]
    else: zc = [(0.050, max(cano, 0.085 * k) / k), (-0.044, max(cano, 0.085 * k) / k)]
    e = folga; h = sola_h; q = lambda x: a0 + L * x; hs = lambda x: h + salto * (1 - float(passo(x, 0.26, 0.66))); oc = float((b.J["pe_" + l] - O) @ s)
    R += [((zc[0][0] * k + e, zc[0][1] * k), (max(zc[1][0] * k, a0 + 0.006) - e, zc[1][1] * k), 0.036 * k * torn + e, 0.0, oc), ((0.066 * k * (torn * 0.5 + 0.5) + e, 0.094 * k + e), (a0 + 0.002 - e, 0.060 * k), 0.036 * k * (torn * 0.7 + 0.3) + e, 0.05, oc * 0.8), ((q(0.44), 0.082 * k + e + salto * 0.25), (a0 - e, max(0.024 * k + h * 0.6, hs(0) + 0.012)), 0.036 * k + e, 0.35, oc * 0.5), ((q(0.52), 0.072 * k + e + salto * 0.15), (q(0.10), hs(0.10)), w * 0.80, 0.75, 0.0), ((q(0.61), 0.061 * k + e), (q(0.36), hs(0.36)), w * 0.80, 0.9, 0.0), ((q(0.72), 0.050 * k + e), (q(0.62), hs(0.62)), w * 0.97, 0.9, 0.0), ((q(0.84), 0.040 * k + e), (q(0.82), h), w * 0.96, 0.9, 0.0), ((q(0.945), 0.029 * k + e * 0.7), (q(0.945), h + 0.001), w * (0.74 - 0.30 * ponta) * redondo, 0.8, 0.0), ((q(0.992), 0.019 * k + e * 0.4), (q(0.992), h + 0.003), w * (0.42 - 0.22 * ponta) * redondo, 0.5, 0.0)]
    an = gr(nc); G = []
    for (Pt, Pb, ww, fl, os_) in R:
        ct, cb = P2(*Pt) + s * os_, P2(*Pb) + s * os_; c = (ct + cb) / 2; ax = (cb - ct) / 2; x = np.cos(an); y = np.sin(an); ex = 1 - 0.38 * fl * (x > 0); yy = np.sign(y) * np.abs(y) ** ex; xx = np.where(x > 0, np.abs(x) ** (1 - 0.55 * fl), x); xx = np.sign(x) * np.abs(xx); G.append(c + xx[:, None] * ax + yy[:, None] * s * ww)
    G = np.array(G); m = b.c.wp[l] > 0.4; P = b.c.pesos(G, m, chave="perna" + l); p = b.poe(Peca("calcado_" + l, G, P, tinta, mat, True, dens, 60, tampa=(False, True), extra=dict(lado=1 if l == "E" else -1, f=f, s=s, O=O, a0=a0, L=L))); p.f, p.s, p.O, p.a0, p.L, p.w = f, s, O, a0, L, w
    # sola e salto
    xs = [0.0, 0.03, 0.12, 0.30, 0.45, 0.62, 0.80, 0.93, 1.0]; ws = [0.40, 0.66, 0.78, 0.74, 0.76, 0.98, 0.97, 0.78 - 0.30 * ponta, 0.30 - 0.15 * ponta]; T_ = tinta_sola or tinta; S = []
    for x, y in zip(xs, ws): c = P2(q(x) + (0.003 if x == 1.0 else -0.003 if x == 0 else 0), 0); d = s * (w * y + 0.003); z1, z0 = hs(x) + 0.003, max(0.0, hs(x) - h); S.append([c - d + Zu * z1, c + d + Zu * z1, c + d + Zu * z0, c - d + Zu * z0])
    b.poe(Peca("sola_" + l, np.array(S), b.c.pesos(np.array(S), m, chave="perna" + l), T_, "0.7|0|0", True, 700, 40, tampa=(True, True)))
    if salto: H = [[P2(q(x), 0) + s * (w * y + 0.0045) * i + Zu * z for i, z in ((-1, 1), (1, 1), (1, 0), (-1, 0)) for z in [z * (hs(x) - h * 0.5)]] for x, y in ((0.0, 0.42), (0.04, 0.64), (0.13, 0.72), (0.23, 0.68), (0.25, 0.66))]; b.poe(Peca("salto_" + l, np.array(H), b.c.pesos(np.array(H), m, chave="perna" + l), T_, "0.7|0|0", True, 700, 40, tampa=(True, True)))
    return p


# ------------------------------------------------------------------ peças soltas
def ossos(b, n, **o): return b.c.rigido((n,), **o)
def tubo(b, nome, pts, raio, tinta, P=None, osso=None, nc=6, mat="0.6|0|0", dens=1200, n=None, fecha=False, tampa=(True, True), achata=1.0, cima=(0.3, 1.0, 0.2), lisa=70, suave=True, extra=None, junta=True):
    """mangueira por uma linha de pontos do mundo. raio: numero ou lista ao longo"""
    q = spline(pts, n or max(6, len(pts) * 3), fecha) if suave else np.asarray(pts, float); q = q[:-1] if fecha and suave else q; m = len(q); T = norma(np.roll(q, -1, 0) - np.roll(q, 1, 0)) if fecha else norma(np.gradient(q, axis=0)); a = norma(np.asarray(cima, float)); G = []; A = norma(a - (a @ T[0]) * T[0]); an = gr(nc); rr = np.interp(np.linspace(0, 1, m), np.linspace(0, 1, len(np.atleast_1d(raio))), np.atleast_1d(raio))
    for i in range(m): A = norma(A - (A @ T[i]) * T[i]); B = np.cross(T[i], A); G.append(q[i] + (np.cos(an)[:, None] * A * achata + np.sin(an)[:, None] * B) * rr[i])
    if fecha: G.append(G[0])
    G = np.array(G); P = (b.c.rigido(G.shape[:2], **(osso if isinstance(osso, dict) else {osso: 1.0})) if osso else b.c.pesos(G)) if P is None else P; p = Peca(nome, G, P, tinta, mat, True, dens, lisa, tampa=(False, False) if fecha else tampa, fora=None if not fecha else (lambda M: M - q[np.argmin(((M[:, None] - q[None]) ** 2).sum(2), 1)]), extra=extra); return b.poe(p) if junta else p


def torno(b, nome, perfil, c, eixo_, tinta, osso=None, P=None, nc=10, mat="0.5|0|0", dens=1500, u=(0, 0, 1.0), esc=(1, 1), lisa=45, extra=None, tampa=(False, False), dupla=False, junta=True):
    """solido de revolucao: perfil [(raio, altura no eixo)]"""
    n = norma(eixo_); u = np.asarray(u, float); u = np.array([1.0, 0, 0]) if abs(norma(u) @ n) > 0.95 else u; u = norma(u - (u @ n) * n); w = np.cross(n, u); an = gr(nc); G = np.array([np.asarray(c, float) + n * h + (np.cos(an)[:, None] * u * esc[0] + np.sin(an)[:, None] * w * esc[1]) * max(r, 1e-5) for r, h in perfil]); P = (b.c.rigido(G.shape[:2], **(osso if isinstance(osso, dict) else {osso: 1.0})) if osso else b.c.pesos(G)) if P is None else P; p = Peca(nome, G, P, tinta, mat, True, dens, lisa, extra=extra, tampa=tampa, dupla=dupla); return b.poe(p) if junta else p


def bloco(b, nome, c, m, tinta, osso=None, eixos=None, P=None, mat="0.6|0|0", dens=1200, chanfro=0.0, lisa=30, extra=None):
    """caixa (largura, fundo, altura) com quina chanfrada"""
    X, Y, Z = np.eye(3) if eixos is None else np.asarray(eixos, float); a, d, h = np.asarray(m, float) / 2; k = chanfro; c = np.asarray(c, float); an = lambda x, y, z: [c + X * i * x + Y * j * y + Z * z for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    G = np.array(([an(a - k, d - k, -h)] if k else []) + [an(a, d, -h + k), an(a, d, h - k)] + ([an(a - k, d - k, h)] if k else [])); P = (b.c.rigido(G.shape[:2], **(osso if isinstance(osso, dict) else {osso: 1.0})) if osso else b.c.pesos(G)) if P is None else P; return b.poe(Peca(nome, G, P, tinta, mat, True, dens, lisa, tampa=(True, True), extra=extra))


def lamina(b, nome, G, tinta, osso=None, P=None, fora=(0, -1.0, 0), mat="0.8|0|0", dens=1100, dupla=True, lisa=60, extra=None, masc=None, chave=None):
    """pano aberto: grade de pontos do mundo"""
    G = np.asarray(G, float); P = (b.c.rigido(G.shape[:2], **(osso if isinstance(osso, dict) else {osso: 1.0})) if osso else b.c.pesos(G, masc, chave=chave)) if P is None else P; return b.poe(Peca(nome, G, P, tinta, mat, False, dens, lisa, fora=fora, dupla=dupla, extra=extra))


def cinta(b, nome, al, z, alt, folga, esp, tinta, nc=24, mat="0.55|0|0", dens=1300, inclina=0.0, osso=None, dz=None, u=(0, 1.0, 0)):
    """cinto ou faixa por cima da roupa que ja existe (al)"""
    an = gr(nc); c = centro(b, z); L = []; 
    for h, e in ((-0.5, -0.004), (-0.5, esp), (0.5, esp), (0.5, -0.004)): n = norma([0, inclina, 1.0]); p, d, ok = por_fora(al, c + n * h * alt, n, u, an); r = np.linalg.norm(p - c - n * h * alt, axis=1); L.append((c + n * h * alt, d, r))
    r = np.maximum(np.maximum(L[0][2], L[3][2]), 0); q = np.stack([np.roll(r, i) for i in (-1, 0, 1)]); r = np.maximum(r, q.mean(0)); G = np.array([o + d * (r + folga + e)[:, None] for (o, d, _), (h, e) in zip(L, ((-0.5, -0.004), (-0.5, esp), (0.5, esp), (0.5, -0.004)))]); 
    if dz is not None: G[..., 2] += np.array([dz(a) for a in an])[None]
    P = b.c.rigido(G.shape[:2], **osso) if osso else b.c.pesos(G, b.c.m_tronco, chave="tronco"); return b.poe(Peca(nome, G, P, tinta, mat, True, dens, 40))


def saia(b, nome, zs, raio, tinta, nc=36, mat="0.85|0|0", dens=800, prega=0, amp=0.0, al=None, frente=1.0, barra=0.0, dupla=True, segue=0.75, lisa=70, ang=None, sem=0, tampa=(False, False), extra=None, recua=None):
    """cone de pano. raio(t): folga alem do corpo na linha de cima; prega: quantas dobras; segue: quanto acompanha as pernas"""
    fecha = ang is None; an = gr(nc) if ang is None else ang; c0 = centro(b, zs[0]); r0 = b.c.raio(c0, Zu, [0, 1.0, 0], b.c.m_tronco, an, True); G = []; zs = np.asarray(zs, float); f = fn(raio); d = np.stack([-np.sin(an), np.cos(an) * frente, an * 0], 1); g = np.random.default_rng(sem); fa = g.uniform(0, TAU); zf = float(zs[-1]); lg = (b.J["coxa_E"], b.J["canela_E"], b.J["pe_E"]); rc = recua if recua is not None else float(np.interp(-zf, [-q[2] for q in lg], [q[1] for q in lg])) - float(b.J["coxa_E"][1])
    for i, z in enumerate(zs):
        t = i / (len(zs) - 1); r = r0 + f(t); o = 0 if not prega else amp * t ** 0.8 * np.sin(an * prega + fa * 0) * (1 + 0.25 * np.sin(an * 2 + fa)); cz = c0 * [1, 1, 0] + [0, rc * t ** 1.3, z]; G.append(cz + d * (r + o)[:, None] + Zu * (barra * t * np.sin(an * max(prega, 3) + 1.3))[:, None])
    G = np.array(G); P = np.zeros((*G.shape[:2], len(b.c.nomes))); t = np.clip((zs[0] - G[..., 2]) / max(zs[0] - b.J["canela_E"][2], 0.05), 0, 1.2); e = passo(G[..., 0], -0.10, 0.10); w = np.clip(t, 0, 1) ** 0.8 * segue; P[..., b.c.ix["coxa_E"]] = w * e; P[..., b.c.ix["coxa_D"]] = w * (1 - e); P[..., b.c.ix["quadril"]] = 1 - w; cy = float(c0[1]); return b.poe(Peca(nome, G, P, tinta, mat, fecha, dens, lisa, fora=(lambda m: (m - [0, cy, 0]) * [1, 1, 0]), dupla=dupla, tampa=tampa, extra=extra))


def gola(b, nome, z, alt, folga, tinta, abre=16, ponta=0.030, aba=0.024, nc=18, mat="0.85|0|0", dens=1500, tomba=0.0, bico=22, desce=0.0, osso=None, cai=0.010, vira=0.0, de=None):
    """colarinho com pe e aba dobrada; ponta: quanto o bico desce na frente"""
    an = np.radians(np.linspace(180 + abre if de is None else de, 540 - abre, nc)); c = b.J["pescoco"] * [1, 1, 0] + [0, 0, z]; d = np.stack([-np.sin(an), np.cos(an), an * 0], 1); c[1] = (b.cab.p.G[b.cab.linha_pesc][:, 1].min() + b.cab.p.G[b.cab.linha_pesc][:, 1].max()) / 2; r = np.max([np.linalg.norm(por_fora(b.cab.alvo, c + Zu * h, Zu, [0, 1.0, 0], an)[0] - c - Zu * h, axis=1) for h in (0.0, alt * 0.8)], 0); r = np.minimum(r, np.median(r) * 1.35); fr = np.degrees(np.abs((an % TAU) - PI)); bi = np.exp(-((fr - abre) / bico) ** 2); fz = -desce * passo(180 - fr, 60, 180)[:, None] * Zu; L = [(folga, -0.004), (folga + 0.002, alt * 0.55), (folga + 0.005, alt), (folga + 0.0095, alt * 0.98)]; G = [c + d * (r + e)[:, None] + Zu * h + fz for e, h in L]
    for q in (0.5, 1.0): G.append(c + d * (r + folga + 0.0095 + aba * q * (1 + 0.25 * bi))[:, None] + Zu * (alt - (alt + cai) * q) + fz - Zu * (bi * ponta * q)[:, None] + np.array([0, -1.0, 0]) * (bi * 0.006 * q)[:, None] + np.array([1.0, 0, 0]) * (np.sign(d[:, 0]) * bi * vira * q)[:, None])
    G = np.array(G); P = b.c.rigido(G.shape[:2], **(osso or dict(peito=0.75, pescoco=0.25))); return b.poe(Peca(nome, G, P, tinta, mat, False, dens, 60, fora=lambda m: (m - c) * [1, 1, 0.4], dupla=True))


def botoes(b, al, pts, r, tinta, mat="0.35|0|0", lado=-1, nc=8, alto=0.45):
    for x, z in pts: p, n = na_frente(al, x, z, 0.0, lado); torno(b, "botao", [(r, -0.001), (r, r * alto * 0.7), (r * 0.7, r * alto), (0, r * alto * 0.85)], p, n, tinta, "peito" if z > b.J["peito"][2] else {"coluna1": 0.5, "coluna2": 0.5}, nc=nc, mat=mat)


def laco(b, c, tinta, osso="peito", larg=0.062, alt=0.050, cauda=0.105, fundo=0.020, frente=(0, -1.0, 0.0), mat="0.7|0|0", tomba=0.0, no=0.013, abre=16, dens=1500, sobe=0.10, caudas=True, assim=0.0, sobre=None):
    """laco de fita: duas almofadas pregueadas, no e duas pontas"""
    os_ = osso if isinstance(osso, dict) else {osso: 1.0}; c = np.asarray(c, float); F = norma(frente); X = norma(np.cross(Zu, F)) * -1; X = np.array([1.0, 0, 0]) if X[0] < 0 else X; X = norma(X - (X @ F) * F); U = np.cross(X, F); U = U if U[2] > 0 else -U; ct, st = math.cos(math.radians(tomba)), math.sin(math.radians(tomba)); X, U = X * ct + U * st, U * ct - X * st; an = gr(10)
    for sx in (1, -1):
        L = []; f = 1 + assim * sx
        for t, h, d in ((0.10, 0.30, 0.45), (0.26, 0.52, 0.85), (0.52, 0.88, 1.10), (0.78, 1.0, 0.95), (0.95, 0.90, 0.55), (1.0, 0.72, 0.22)):
            x = np.cos(an); y = np.sin(an); vin = 1 + 0.10 * np.cos(an * 4) * (1 - t * 0.5); L.append(c + X * sx * larg * f * t + U * (sobe * larg * t + x[:, None] * alt * 0.5 * h * vin[:, None]) + F * (fundo * 0.5 * d * y[:, None] * vin[:, None] + fundo * 0.30 * math.sin(t * PI)))
        b.poe(Peca("laco", np.array(L), b.c.rigido((6, 10), **os_), tinta, mat, True, dens, 70, tampa=(True, True), extra=dict(laco=True, c=c, X=X * sx, U=U, F=F)))
        if caudas:
            pousa = (lambda g_: g_) if sobre is None else (lambda g_: np.array([[p_ + F * max(0.0, (na_frente(sobre, p_[0], p_[2], 0.0)[0] - p_) @ F + 0.010) for p_ in L1] for L1 in g_]))
            a = math.radians(abre) * sx; D = -U * math.cos(a) + X * math.sin(a); W = np.cross(D, F); L = []
            for i, t in enumerate(np.linspace(0, 1, 6)): w = np.interp(t, [0, 0.2, 1], [0.34, 0.52, 0.80]) * alt; q = c + D * (0.004 + cauda * f * t) + F * (0.004 + 0.007 * math.sin(t * 5.2 + sx)) + X * sx * 0.004 * math.sin(t * 4); L.append([q + W * w * u + F * 0.005 * math.cos(u * PI) + D * (0.020 * u * sx * (t == 1.0)) for u in (-0.5, -0.17, 0.17, 0.5)])
            b.poe(Peca("cauda", pousa(np.array(L)), b.c.rigido((6, 4), **os_), tinta, mat, False, dens, 70, fora=F, dupla=True, extra=dict(cauda=True, c=c, X=X * sx, U=U, F=F)))
    G = [c + X * no * x + (U * no * 1.15 * np.cos(an)[:, None] * h + F * (no * 0.85 * np.sin(an)[:, None] * h + 0.006)) for x, h in ((-0.75, 0.72), (-0.35, 1.0), (0.35, 1.0), (0.75, 0.72))]; b.poe(Peca("no", np.array(G), b.c.rigido((4, 10), **os_), tinta, mat, True, dens, 60, tampa=(True, True), extra=dict(no=True, c=c, X=X, U=U, F=F)))


# ------------------------------------------------------------------ pintura de pano, couro e metal
def dobras(P, focos, sem=0):
    """pregas que saem de pontos de tensao. foco: (ponto, quantas, alcance m, forca[, eixo])"""
    r = np.zeros(P.shape[:-1])
    for i, q in enumerate(focos):
        c, n, al, fo = q[:4]; ax = norma(q[4]) if len(q) > 4 else np.array([0, -1.0, 0]); d = P - np.asarray(c, float); L = np.linalg.norm(d, axis=-1); a0 = norma(np.cross(ax, [0.12, 0.2, 1.0])); a1 = np.cross(ax, a0); th = np.arctan2(d @ a1, d @ a0); w = ruido(P * 9 + i * 7, sem + i) * 1.6; u = np.stack([np.cos(th) * 1.7, np.sin(th) * 1.7, np.full_like(th, i * 3.7)], -1); am = passo(ruido(u, sem + 31), -0.35, 0.40); s = np.sin(th * n * (1 + 0.0 * th) + w * 1.3 + i + ruido(u * 1.6, sem + 8) * 2.4); s = np.sign(s) * np.abs(s) ** 0.7; r += s * am * np.exp(-(L / al) ** 2 * 1.6) * passo(L, al * 0.16, al * 0.55) * fo
    return r


def pano(base, sombra, luz, linha="0a080c", focos=(), solta=0.35, esc=(7, 7, 3.2), trama=0.0, trama_e=900, borda=(0, 0), costura=None, sem=1, forma=0.62, oc=0.85, luz_a=0.55, extra=None, sujo=None, sujo_z=0.0, bainha=0.012, macio=0.5):
    """tecido pintado: volume, pregas de pincel, oclusao, barra e costura. borda = (inicio, fim) em v com linha escura"""
    B, S, Lz, K = (rgb(x) for x in (base, sombra, luz, linha))

    def f(c):
        k = c.N @ LUZ; d = dobras(c.P, focos, sem) if focos else 0.0; n = fbm(c.P * np.array(esc), sem, 2) * solta; h = d + n; cor = np.broadcast_to(B, (*k.shape, 3)).copy(); q = k + h * 0.55
        cor = mist(cor, S, (1 - passo(q, -0.55, 0.40)) * forma); cor = mist(cor, S, passo(-h, 0.20, 0.20 + macio) * forma * 0.75); cor = mist(cor, Lz, passo(q, 0.45, 1.05) * luz_a); cor = mist(cor, Lz, passo(h, 0.25, 0.25 + macio) * passo(k, -0.1, 0.5) * luz_a * 0.7)
        if trama: cor = cor * (1 + trama * (ruido(c.P * trama_e, 3) * 0.6 + ruido(c.P * trama_e * 0.31, 4) * 0.6))[..., None]
        if extra: cor = extra(c, cor)
        L = c.peca.lv
        for lado, b_ in enumerate(borda):
            if b_: x = (c.v if lado == 0 else 1 - c.v) * L; cor = mist(cor, K, (1 - passo(x, 0.0008, 0.0030)) * 0.85 * b_); cor = mist(cor, S, np.exp(-((x - bainha) / 0.0016) ** 2) * 0.75 * b_); cor = mist(cor, Lz, np.exp(-((x - bainha * 0.5) / (bainha * 0.32)) ** 2) * 0.22 * b_)
        if sujo: cor = mist(cor, rgb(sujo), np.clip(passo(-(c.P[..., 2] - sujo_z), -0.10, 0.10) * 0.6 + fbm(c.P * 14, sem + 9) * 0.5 * passo(-(c.P[..., 2] - sujo_z), -0.3, 0.1), 0, 1) * 0.6)
        return mist(cor, K * 0.6 + S * 0.4, np.clip((1 - c.ao) * 1.2, 0, 1) * oc)
    return f


def couro(base, sombra, luz, linha="0a080c", brilho=None, brilho_a=0.30, gasto=None, gasto_a=0.5, sem=2, extra=None, vinco=0.35, esc=16, oc=0.85):
    """couro ou metal pintado: reflexo de janela, risco e canto gasto"""
    B, S, Lz, K = (rgb(x) for x in (base, sombra, luz, linha)); W = rgb(brilho) if brilho else np.clip(Lz * (1.9 if brilho_a > 0.5 else 1.25) + (0.12 if brilho_a > 0.5 else 0.0), 0, 1)

    def f(c):
        k = c.N @ LUZ; n = fbm(c.P * esc, sem, 3); cor = np.broadcast_to(B, (*k.shape, 3)).copy(); q = k + n * vinco; cor = mist(cor, S, (1 - passo(q, -0.45, 0.35)) * 0.75); cor = mist(cor, Lz, passo(q, 0.35, 0.9) * 0.65); cor = mist(cor, W, passo(q, 0.86, 1.02) * brilho_a); cor = mist(cor, S, np.exp(-(ruido(c.P * np.array([esc * 4.5, esc * 4.5, esc * 0.9]), sem + 3) / 0.10) ** 2) * passo(ruido(c.P * 9, sem + 6), 0.0, 0.5) * vinco * 0.55)      # vinco comprido e raro
        if gasto: cor = mist(cor, rgb(gasto), np.clip(fbm(c.P * 30, sem + 5) * 2.0 - 0.55, 0, 1) * passo(c.ao, 0.7, 1.0) * passo(k, -0.1, 0.6) * gasto_a)
        if extra: cor = extra(c, cor)
        return mist(cor, K, np.clip((1 - c.ao) * 1.15, 0, 1) * oc)
    return f


def liso_(cor, sombra=None, luz=None, oc=0.8):
    B = rgb(cor); S = rgb(sombra) if sombra else B * 0.45; Lz = rgb(luz) if luz else np.clip(B * 1.25 + 0.05, 0, 1)
    def f(c): k = c.N @ LUZ; q = np.broadcast_to(B, (*k.shape, 3)).copy(); q = mist(q, S, (1 - passo(k, -0.4, 0.4)) * 0.7); q = mist(q, Lz, passo(k, 0.55, 0.98) * 0.7); return mist(q, S * 0.6, np.clip((1 - c.ao) * 1.1, 0, 1) * oc)
    return f


def pinta_laco(base, sombra, luz, linha, brilho=0.35):
    """fita: pregas que nascem no no, borda de nanquim"""
    B, S, Lz, K = (rgb(x) for x in (base, sombra, luz, linha))

    def f(c):
        e = c.peca.extra; d = c.P - e["c"]; x, u, fr = d @ e["X"], d @ e["U"], d @ e["F"]; k = c.N @ LUZ; cor = np.broadcast_to(B, (*k.shape, 3)).copy()
        if e.get("no"): h = np.sin(u * 900 + ruido(c.P * 60, 2)) * 0.35
        else: th = np.arctan2(u, np.abs(x) + 0.004) if e.get("laco") else np.arctan2(x, -u + 0.012); L = np.hypot(x, u); h = np.sin(th * (9 if e.get("laco") else 11) + ruido(c.P * 26, 4) * 1.4) * (1 - passo(L, 0.02, 0.10) * 0.75) * 0.75
        q = k + h * 0.55; cor = mist(cor, S, (1 - passo(q, -0.35, 0.45)) * 0.85); cor = mist(cor, Lz, passo(q, 0.50, 1.05) * 0.8); cor = mist(cor, K, passo(-h, 0.42, 0.72) * 0.55)
        if e.get("cauda"): b_ = np.minimum(c.u, 1 - c.u) * c.peca.lu; cor = mist(cor, K, (1 - passo(b_, 0.0006, 0.0022)) * 0.85); y = (1 - c.v) * c.peca.lv; cor = mist(cor, K, (1 - passo(y, 0.0008, 0.0026)) * 0.85)
        return mist(cor, K, np.clip((1 - c.ao) * 1.2, 0, 1) * 0.85)
    return f


def pele_corpo(pele_, rosa=None, focos=(), linha="6a4a52", dedos_=0.5):
    """pele do braco e da mao: rosado nas juntas e contorno entre os dedos. focos: [(ponto, raio, forca)]"""
    R = rgb(rosa) if rosa else None

    def f(c):
        cor = pele_(c)
        for p, r, a in focos: cor = mist(cor, R, np.exp(-(np.linalg.norm(c.P - p, axis=-1) / r) ** 2 * 1.3) * a)
        return mist(cor, rgb(linha), np.clip((0.62 - c.ao) * 1.8, 0, 1) * dedos_)
    return f
