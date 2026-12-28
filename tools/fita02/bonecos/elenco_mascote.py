# -*- coding: utf-8 -*-
"""elenco_mascote.py  O Mascote: fantasia vazia de coelho medico. Nao tem manequim: juntas e formas sao dadas aqui, em metros."""
from vestir import *
import juntas_mascote as JM
from juntas_mascote import CAB, QUADRIL, JOELHO, TORNO, OMBRO, COTOV, PULSO, DM
TR = ("quadril", "coluna1", "coluna2", "peito"); PT = lambda p, s_: np.array(p, float) * [s_, 1, 1]


class CorpoSolto:
    """so juntas e ossos. peso = distancia a cada osso; membro so pega o lado dele"""
    def __init__(s, J, alt):
        z = np.load(DIR + "/rasurado_corpo.npz"); s.ossos = [tuple(str(x) for x in q) for q in z["ossos"] if not str(q[0]).startswith(DED + ("polegar",))]; s.nomes = [q[0] for q in s.ossos]; s.ix = {n: i for i, n in enumerate(s.nomes)}; s.pt = {q[0]: q[2] for q in s.ossos}; s.J = {n: np.array(p, float) for n, p in J.items()}; s.alt, s.k = alt, 1.0; s.m_tronco = None

    def cap(s, v, ossos, dureza=7.0):
        v = np.asarray(v, float); q = v.reshape(-1, 3); P = np.zeros((len(q), len(s.nomes)))
        for n in ossos:
            a, b = s.J[n], s.J[s.pt[n]]; e = b - a; t = np.clip((q - a) @ e / (e @ e), 0, 1); w = 1 / (np.linalg.norm(q - (a + t[:, None] * e), axis=1) + 0.02) ** dureza
            if n[-2:] in ("_E", "_D"): w = w * passo(q[:, 0] * (1 if n[-1] == "E" else -1), -0.05, 0.05)
            P[:, s.ix[n]] = w
        return (P / np.maximum(P.sum(1, keepdims=True), 1e-30)).reshape(*v.shape[:-1], -1)

    def pesos(s, v, masc=None, k=10, chave=None): return s.cap(v, TR)
    def rigido(s, forma, **osso):
        P = np.zeros((*forma, len(s.nomes)))
        for n, w in osso.items(): P[..., s.ix[n]] = w
        return P


# ------------------------------------------------------------------ formas
def _rot(x, y, z): c, s = np.cos(np.radians([x, y, z])), np.sin(np.radians([x, y, z])); X = np.array([[1, 0, 0], [0, c[0], -s[0]], [0, s[0], c[0]]]); Y = np.array([[c[1], 0, s[1]], [0, 1, 0], [-s[1], 0, c[1]]]); Z = np.array([[c[2], -s[2], 0], [s[2], c[2], 0], [0, 0, 1]]); return Z @ Y @ X
def _elip(p, c, r_): r_ = np.array(r_, float); return (np.linalg.norm((p - np.asarray(c, float)) / r_, axis=-1) - 1) * r_.min()
def _une(a, b, k): h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1); return b * (1 - h) + a * h - k * h * (1 - h)
def _cabeca(p):
    f = _elip(p, CAB + (0, 0.010, 0.045), (0.258, 0.252, 0.235)); f = _une(f, _elip(p, CAB + (0, 0.015, 0.110), (0.205, 0.225, 0.190)), 0.08)
    for s in (1, -1): f = _une(f, _elip(p, CAB + (0.150 * s, -0.070, -0.095), (0.172, 0.185, 0.150)), 0.13)
    f = _une(f, _elip(p, CAB + (0, -0.165, -0.165), (0.135, 0.105, 0.075)), 0.09)
    for s in (1, -1): f = _une(f, _elip(p, CAB + (0.066 * s, -0.262, -0.062), (0.088, 0.082, 0.070)), 0.050)
    for s in (1, -1): f = _une(f, _elip(p, CAB + (0.105 * s, -0.190, 0.140), (0.085, 0.060, 0.045)), 0.09)
    return f


def _acha(o, d, t0, t1, f=_cabeca):
    """de fora (t0) para dentro (t1): onde a superficie comeca"""
    o, d = np.broadcast_arrays(np.asarray(o, float), np.asarray(d, float)); ts = np.linspace(t0, t1, 160); a = np.full(o.shape[:-1], float(t0)); b = np.full(o.shape[:-1], float(t1)); achou = np.zeros(o.shape[:-1], bool); ant = ts[0]
    for t in ts[1:]: dentro = f(o + d * t) < 0; n = dentro & ~achou; a[n], b[n] = ant, t; achou |= dentro; ant = t
    for _ in range(24): m = (a + b) / 2; q = f(o + d * m[..., None]) < 0; b = np.where(q, m, b); a = np.where(q, a, m)
    return o + d * b[..., None]


def frente(x, z): x, z = np.broadcast_arrays(np.asarray(x, float), np.asarray(z, float)); return _acha(np.stack([CAB[0] + x, np.full(x.shape, -0.75), CAB[2] + z], -1), [0, 1.0, 0], 0, 0.75)
def normal(p, f=_cabeca, h=0.002): return norma(np.stack([f(p + e) - f(p - e) for e in np.eye(3) * h], -1))
OR = (0.052, 0.076); EIXO = {s: (CAB + (0.112 * s, -0.215, 0.062), _rot(-3, 9 * s, -20 * s)) for s in (1, -1)}
def _f_olho(P, s): c, R = EIXO[s]; q = (P - c) @ R; return np.hypot(q[..., 0] / OR[0], q[..., 2] / OR[1]), q


def pelucia(base, sombra, luz, linha, extra=None, fino=1.0, sujo=0.5):
    """pelucia velha: tufos, fio curto para baixo, encardido"""
    B, S_, Lz, K = (rgb(x) for x in (base, sombra, luz, linha))
    def f(c):
        P = c.P; fi = ruido(P * np.array([210, 210, 80]) * fino, 31) * 0.6 + ruido(P * np.array([430, 430, 170]) * fino, 32) * 0.4; tu = ruido(P * np.array([34, 34, 22]) * fino, 33) * 0.65 + ruido(P * 11, 34) * 0.5; k = c.N @ LUZ; cor = np.broadcast_to(B, (*k.shape, 3)).copy()
        cor = mist(cor, S_, (1 - passo(k + fi * 0.40 + tu * 0.35, -0.55, 0.45)) * 0.80); cor = mist(cor, Lz, passo(k + fi * 0.50 + tu * 0.45, 0.45, 1.15) * 0.75); cor = mist(cor, S_, passo(-tu, 0.15, 0.50) * 0.45); cor = mist(cor, K, passo(-fi, 0.26, 0.55) * 0.30); cor = mist(cor, Lz, passo(fi, 0.28, 0.55) * 0.35)
        cor = mist(cor, rgb("6a5638"), np.clip(fbm(P * 5.5, 35) * 1.7 - 0.05, 0, 1) * sujo)
        if extra: cor = extra(c, cor)
        return mist(cor, K, np.clip((1 - c.ao) * 1.2, 0, 1) * 0.85)
    return f


PELO = ("cdb690", "7c6240", "ecdcb8", "2c1e10"); PANO_J = dict(base="dedacc", sombra="8a8474", luz="f8f5ea", linha="2e2a22")
# perfil do tronco de pelucia: z, meia largura, meia fundura, centro em y
TZ = np.array([0.500, 0.545, 0.61, 0.70, 0.80, 0.90, 1.00, 1.08, 1.145, 1.190, 1.225]); TX = np.array([0.060, 0.185, 0.235, 0.260, 0.262, 0.240, 0.208, 0.186, 0.158, 0.134, 0.126]); TY = np.array([0.060, 0.165, 0.205, 0.226, 0.234, 0.214, 0.178, 0.158, 0.140, 0.128, 0.122]); TC = np.array([0.02, 0.020, 0.015, 0.005, -0.012, -0.010, -0.002, 0.002, 0.004, 0.004, 0.002])
def _tr(z): return np.interp(z, TZ, TX), np.interp(z, TZ, TY), np.interp(z, TZ, TC)
def _anel(z, an, folga=0.0, zx=None): rx, ry, cy = _tr(z if zx is None else zx); return np.stack([-np.sin(an) * (rx + folga), np.cos(an) * (ry + folga) + cy, np.broadcast_to(z, np.shape(an)) + 0.0], -1)


def mascote():
    b = Boneco("mascote", CorpoSolto(JM.J, JM.ALT)); c = b.c; J = b.J; g = np.random.default_rng(8); preto = "0.95|0|0"; pl = pelucia(*PELO); escuro = lambda q: np.zeros((*q.u.shape, 3)) + rgb("050404")
    linha_ = lambda cor: liso_(cor, "1e0606", "9a3a34"); rosa = pelucia("b8747a", "6e3840", "dca4a4", "2a1014", fino=0.8, sujo=0.35)
    # ---------------- cabeca
    an = np.pi + np.sign(np.linspace(-1, 1, 33)[:-1]) * np.abs(np.linspace(-1, 1, 33)[:-1]) ** 1.22 * np.pi; el = np.radians([-60, -53, -44, -35, -26, -17, -8, 1, 10, 19, 28, 38, 49, 61, 74]); o = CAB + [0, -0.02, 0.0]; E, A = np.meshgrid(el, an, indexing="ij"); D = np.stack([-np.sin(A) * np.cos(E), np.cos(A) * np.cos(E), np.sin(E)], -1); G = _acha(o, D, 0.60, 0.0)
    cz = CAB[2]; topo_ = _acha(o, np.array([0, 0, 1.0]), 0.6, 0.0); bai = G[0]; cb = bai.mean(0); dent = [(bai - cb) * f_ + cb + [0, 0, h_] for f_, h_ in ((0.55, 0.16), (0.82, 0.05), (0.93, 0.012))]; G = np.concatenate([np.array(dent), G])
    LB = np.array([(-0.226, 0.004), (-0.208, -0.062), (-0.165, -0.116), (-0.092, -0.151), (0, -0.163), (0.092, -0.151), (0.165, -0.116), (0.208, -0.062), (0.226, 0.004)]); q = spline(LB, 90); PB = frente(q[:, 0], q[:, 1]); arv = cKDTree(PB); fil = frente(np.zeros(20), np.linspace(-0.055, -0.160, 20)); arf = cKDTree(fil)
    def rosto_(k_, cor):
        P = k_.P; z = P[..., 2] - cz; fr = passo(-(P[..., 1] - CAB[1]), 0.0, 0.08); cor = mist(cor, rgb("f0e4c8"), np.exp(-((P[..., 0] / 0.15) ** 2 + ((z + 0.095) / 0.075) ** 2) ** 2) * fr * 0.50)      # focinho mais claro
        d, _ = arv.query(P.reshape(-1, 3)); d = d.reshape(z.shape); cor = mist(cor, rgb("4a2a18"), np.exp(-(d / 0.017) ** 2) * 0.55); cor = mist(cor, rgb("1c0a08"), np.exp(-(d / 0.0052) ** 2) * 0.95); d2, _ = arf.query(P.reshape(-1, 3)); d2 = d2.reshape(z.shape); cor = mist(cor, rgb("2a140e"), np.exp(-(d2 / 0.0050) ** 2) * 0.9); cor = mist(cor, rgb("5a3a22"), np.exp(-(d2 / 0.015) ** 2) * 0.4)
        cor = mist(cor, rgb("b8605c"), np.exp(-(((np.abs(P[..., 0]) - 0.185) / 0.050) ** 2 + ((z + 0.055) / 0.040) ** 2)) * fr * 0.45)      # bochecha rosada
        for s in (1, -1):
            f_, q_ = _f_olho(P, s); m = fr * (q_[..., 1] < 0.14); cor = mist(cor, rgb("4a3018"), np.exp(-(np.maximum(f_ - 1, 0) / 0.30) ** 2) * m * 0.75); esc_ = passo(-q_[..., 2] / OR[1] - 0.35 * np.abs(q_[..., 0] / OR[0]), 0.10, 0.95); dent_ = mist(np.broadcast_to(rgb("040303"), cor.shape), rgb("3a2614"), esc_ * passo(f_, 0.45, 1.0) * 0.9); cor = cor * (1 - ((f_ < 1.0) * m)[..., None]) + dent_ * ((f_ < 1.0) * m)[..., None]
        for sx in (1, -1):
            for x, zz in ((0.052, -0.085), (0.078, -0.070), (0.066, -0.108), (0.096, -0.096)): cor = mist(cor, rgb("2a1a10"), np.exp(-(((P[..., 0] - sx * x) / 0.0042) ** 2 + ((z - zz) / 0.0042) ** 2) ** 2) * fr * 0.9)
        cost = np.exp(-(P[..., 0] / 0.0030) ** 2) * (z > 0.10); pt_ = np.exp(-((np.abs(P[..., 0]) - 0.0065) / 0.0045) ** 2) * (np.sin(z * 420 + k_.P[..., 1] * 420) > 0.35) * (z > 0.10); return mist(mist(cor, rgb("3a2814"), cost * 0.75), rgb("6a4a2a"), pt_ * 0.7)      # costura do molde, do alto da testa a nuca
    pr = pelucia(*PELO, extra=rosto_); cabe = b.poe(Peca("cabeca", G, c.rigido(G.shape[:2], cabeca=1.0), lambda k_: mist(pr(k_), rgb("050404"), (1 - passo(k_.vm, 0.255, 0.285))), "0.95|0|0", True, 1500, 75, tampa=(True, tuple(topo_ - G[-1].mean(0))), fora=None))
    b.anexos.update(olho_E=EIXO[1][0], olho_D=EIXO[-1][0], boca=frente(0.0, -0.163))
    def na_pele(P, h): n = normal(P); return P + n * h
    for s in (1, -1):      # olho oco: um aro de feltro quase plano, saltado do rosto, e uma cuia preta atras dele
        c0, R = EIXO[s]; a = np.arange(20) * TAU / 20; ax = R[:, 1]; L0 = np.stack([OR[0] * np.cos(a), a * 0, OR[1] * np.sin(a)], 1); sup = lambda f_: _acha(c0 + (L0 * f_ + [0, -0.30, 0]) @ R.T, ax, 0.0, 0.7); P = sup(1.03); t_ = -(P - c0) @ ax; M_ = np.stack([np.ones(20), L0[:, 0], L0[:, 2]], 1); co = np.linalg.lstsq(M_, t_, rcond=None)[0]; tp = M_ @ co; tn = np.maximum(0.25 * t_ + 0.75 * tp, t_ + 0.002); em = lambda f_, h_: c0 + (L0 * f_) @ R.T - ax * (np.stack([np.ones(20), L0[:, 0] * f_, L0[:, 2] * f_], 1) @ co + (tn - tp) * f_ ** 2 - h_)[:, None]
        aro = em(1.03, 0.0); fe = pelucia("3a2818", "140c06", "6a4e34", "080402", sujo=0.2); P2 = sup(1.20); G = np.array([em(1.05, 0.001), aro * 0.45 + P2 * 0.55 - ax * 0.004, P2 + ax * 0.004]); b.poe(Peca("palpebra", G, c.rigido(G.shape[:2], cabeca=1.0), pelucia("8a7048", "4a3820", "c0a478", "20140a", sujo=0.4), preto, True, 900, 80, fora=-ax)); tubo(b, "aro", aro, 0.0088, fe, osso="cabeca", nc=6, fecha=True, n=26, mat=preto, dens=900)
        G = np.array([em(1.00, 0.002), em(0.90, 0.013), em(0.66, 0.024), em(0.35, 0.030)]); b.poe(Peca("cuia", G, c.rigido(G.shape[:2], cabeca=1.0), lambda k_, L0=L0: mist(np.broadcast_to(rgb("040303"), (*k_.u.shape, 3)).copy(), rgb("4a3018"), (1 - passo(k_.v, 0.0, 0.34)) * (0.35 + 0.65 * passo(-np.sin(k_.u * TAU), -0.3, 0.9)) * 0.85), preto, True, 1000, 80, tampa=(False, True), fora=-ax))
    tubo(b, "costura", na_pele(PB[::4], 0.0012), 0.0042, linha_("5a1614"), osso="cabeca", nc=5, n=46, mat="0.7|0|0", dens=900); T_ = norma(np.gradient(PB, axis=0)); N_ = normal(PB)
    for i in range(3, 88, 5):      # pontos cruzados
        t_, n_, p = T_[i], N_[i], PB[i]; w = norma(np.cross(t_, n_)); j_ = g.uniform(-0.25, 0.25); L_ = 0.019 * g.uniform(0.85, 1.15); pts = [p + (w + t_ * j_) * L_ * x + n_ * h_ for x, h_ in ((-1, -0.003), (-0.6, 0.0055), (0, 0.0075), (0.6, 0.0055), (1, -0.003))]; tubo(b, "ponto", [_acha(q_ + n_ * 0.1, -n_, 0, 0.2) + n_ * (h_ + 0.001) for q_, h_ in zip(pts, (-0.002, 0.0042, 0.0062, 0.0042, -0.002))], 0.0031, linha_("6e1c18"), osso="cabeca", nc=4, n=5, suave=False, mat="0.7|0|0", dens=900)
    pn = frente(0.0, -0.038); G = np.array([[pn + np.array([math.cos(a) * 0.037 * math.sin(p) * (1 + 0.42 * math.cos(p)) , -0.006 - 0.022 * math.sin(p) * max(0, math.sin(a)) * 1.0 + 0.012 * math.sin(p) * max(0, -math.sin(a)), 0.024 * math.cos(p) + 0.006]) for a in np.arange(12) * TAU / 12] for p in np.linspace(0.05, PI - 0.05, 8)]); b.poe(Peca("nariz", G, c.rigido(G.shape[:2], cabeca=1.0), couro("b0626a", "5a242c", "f0b8b4", brilho_a=0.7, vinco=0.1), "0.45|0|0", True, 2200, 80))
    for sx in (1, -1):      # bigode de arame, um deles torto
        for x, zz, dx, dz, tr in ((0.078, -0.070, 0.20, 0.035, 0), (0.096, -0.096, 0.21, -0.012, 1 if sx > 0 else 0), (0.066, -0.108, 0.17, -0.060, 0)): p = frente(sx * x, zz); tubo(b, "bigode", [p, p + [sx * dx * 0.4, -0.030, dz * 0.4], p + [sx * dx * 0.7, -0.020, dz * (0.7 if not tr else -1.5)], p + [sx * dx, 0.010, dz * (0.8 if not tr else -5.0)]], [0.0019, 0.0016, 0.0011, 0.0006], liso_("2c2824", "0c0a08", "6a645c"), osso="cabeca", nc=3, n=8, mat="0.5|0|0", dens=700)
    # ---------------- orelhas: a direita em pe, a esquerda dobrada
    def orelha_(pts, larg, F, sem):
        q = spline(np.array(pts, float), 11); t = np.linspace(0, 1, 11); T = norma(np.gradient(q, axis=0)); w_ = np.interp(t, [0, 0.12, 0.35, 0.62, 0.85, 0.96, 1.0], [0.55, 0.72, 1.0, 0.98, 0.72, 0.42, 0.16]) * larg; e_ = np.interp(t, [0, 0.2, 0.8, 1.0], [0.030, 0.024, 0.018, 0.010]); G = []; a = np.arange(14) * TAU / 14; Fv = norma(np.array(F[0], float))
        for i in range(11): Fi = norma(np.interp(t[i], [0, 0.5, 1], [0, 0.5, 1]) * np.array(F[1], float) + (1 - t[i]) * Fv); W = norma(np.cross(T[i], Fi)); N = np.cross(W, T[i]); N = N if N @ Fi > 0 else -N; s_ = np.sin(a); f_ = np.where(s_ > 0, e_[i] * (0.80 * s_ - 1.45 * np.clip(1 - np.abs(np.cos(a)) / 0.80, 0, 1) ** 0.8), e_[i] * 1.1 * s_); G.append(q[i] + np.cos(a)[:, None] * W * w_[i] + f_[:, None] * N)
        def pinta(k_): x = np.cos(k_.u * TAU); fr = np.sin(k_.u * TAU) > 0; m = passo(0.80 - np.abs(x), 0.0, 0.12) * fr * passo(k_.v, 0.05, 0.16) * (1 - passo(k_.v, 0.90, 0.97)); cor = pl(k_); cor = cor * (1 - m[..., None]) + rosa(k_) * m[..., None]; bd = np.exp(-((np.abs(x) - 0.78) / 0.035) ** 2) * fr * passo(k_.v, 0.08, 0.16) * (1 - passo(k_.v, 0.88, 0.95)); return mist(cor, rgb("4a2c1c"), bd * 0.7)
        b.poe(Peca("orelha", np.array(G), c.rigido((11, 14), cabeca=1.0), pinta, "0.95|0|0", True, 1100, 80, tampa=(False, True)))
    orelha_([CAB + (-0.105, 0.012, 0.225), CAB + (-0.130, 0.012, 0.330), CAB + (-0.142, 0.022, 0.450), CAB + (-0.132, 0.040, 0.560), CAB + (-0.108, 0.060, 0.630)], 0.082, ((-0.25, -1, 0.05), (-0.10, -1, 0.35)), 1)
    orelha_([CAB + (0.110, 0.012, 0.215), CAB + (0.150, 0.010, 0.325), CAB + (0.215, -0.010, 0.372), CAB + (0.292, -0.035, 0.315), CAB + (0.330, -0.055, 0.195), CAB + (0.325, -0.060, 0.075)], 0.080, ((0.20, -1, 0.10), (0.95, -0.55, 0.05)), 2)
    for i, z_ in enumerate((0.36, 0.385, 0.41)): p = CAB + np.array([-0.142, -0.004, z_ + 0.03]); tubo(b, "ponto", [p + [-0.022, 0.0, 0.004 * i], p + [0, -0.012, 0], p + [0.022, 0.0, -0.004 * i]], 0.0028, linha_("6e1c18"), osso="cabeca", nc=4, n=5, dens=900)      # remendo
    # ---------------- corpo de pelucia
    an = gr(26); zs = np.array([0.500, 0.545, 0.61, 0.70, 0.80, 0.90, 1.00, 1.08, 1.145, 1.190, 1.225]); G = np.array([_anel(z, an) for z in zs]); G = np.concatenate([G, np.array([_anel(1.222, an, -0.018), _anel(1.17, an, -0.030, 1.225), _anel(1.05, an, -0.045, 1.225)])]); por = lambda k_: mist(pl(k_), rgb("050404"), passo(k_.P[..., 2] * 0 + k_.vm, k_.peca.lv - 0.215, k_.peca.lv - 0.195)); corpo = b.poe(Peca("corpo", G, c.cap(G, TR + ("coxa_E", "coxa_D")), por, "0.95|0|0", True, 800, 80, tampa=(True, True), fora=lambda m: (m - [0, 0, 0.85]) * [1, 1, 0.4]))
    for l, s in (("E", 1), ("D", -1)):
        zs = [0.690, 0.62, 0.545, 0.475, 0.425, 0.390, 0.355, 0.300, 0.230, 0.160, 0.105, 0.070]; q = np.array([QUADRIL, JOELHO, (0.145, 0.0, 0.19), (0.148, -0.002, 0.07)]); rr = np.interp([-z for z in zs], [-0.69, -0.62, -0.50, -0.39, -0.28, -0.19, -0.10, -0.07], [0.105, 0.138, 0.134, 0.117, 0.113, 0.110, 0.122, 0.112]); G = np.array([np.stack([-np.sin(an2) * r_ * 1.02 + np.interp(-z, -q[:, 2], q[:, 0]) * s, np.cos(an2) * r_ + np.interp(-z, -q[:, 2], q[:, 1]), an2 * 0 + z], 1) for an2 in (gr(16),) for z, r_ in zip(zs, rr)]); b.poe(Peca("perna_" + l, G, c.cap(G, ("quadril", "coxa_" + l, "canela_" + l), 6.0), pelucia(*PELO, sujo=0.65), "0.95|0|0", True, 750, 80, tampa=(True, True)))
        # pata: um pao com tres dedos
        f = norma([0.10 * s, -1.0, 0]); X = np.array([-f[1], f[0], 0]); O = np.array([0.147 * s, 0.03, 0.0]); G = []; a = gr(16)
        for y, w, h in ((-0.095, 0.045, 0.060), (-0.085, 0.085, 0.105), (-0.045, 0.108, 0.150), (0.02, 0.114, 0.172), (0.09, 0.118, 0.160), (0.16, 0.124, 0.138), (0.23, 0.128, 0.116), (0.29, 0.120, 0.096), (0.325, 0.090, 0.070)): cs, sn = np.cos(a), np.sin(a); zc = h * 0.5 + 0.004; z = zc + np.sign(cs) * np.abs(cs) ** 0.72 * h * 0.5; G.append(O + f * y + X * (np.sign(sn) * np.abs(sn) ** 0.80 * w)[:, None] + Zu * np.maximum(z, 0.004)[:, None])
        G = np.array(G); W = lambda G: c.cap(G, ("pe_" + l, "artelhos_" + l), 5.0); sola = lambda k_, cor: mist(cor, rgb("8a5a58"), passo(-k_.N[..., 2], 0.5, 0.8) * 0.8); pp = pelucia(*PELO, extra=sola, sujo=0.95); b.poe(Peca("pata_" + l, G, W(G), pp, "0.95|0|0", True, 800, 80, tampa=(True, True)))
        for u, r_, y in ((-0.076, 0.050, 0.300), (0.0, 0.056, 0.322), (0.076, 0.050, 0.300)): ce = O + f * y + X * u + Zu * 0.052; G = np.array([[ce + X * r_ * 0.98 * math.sin(p) * math.cos(t) + f * r_ * 1.25 * math.sin(p) * math.sin(t) + Zu * 0.050 * math.cos(p) * (1.0 if math.cos(p) > 0 else 0.94) for t in np.arange(12) * TAU / 12] for p in np.linspace(0.03, PI - 0.03, 8)]); b.poe(Peca("dedo_pata", G, W(G), pp, "0.95|0|0", True, 900, 80))
    esfera(b, "rabo", (0, 0.300, 0.655), 0.066, pelucia("e6dabc", "9a8460", "fbf6e6", "3a2c18", fino=0.8), "quadril", 12, 8, "0.95|0|0", 900)
    # ---------------- jaleco cortado na medida da barriga
    zs = np.array([1.212, 1.165, 1.115, 1.06, 1.00, 0.94, 0.87, 0.80, 0.73, 0.66, 0.58, 0.49, 0.40]); gap = np.interp(-zs, [-1.212, -1.115, -1.03, -0.965, -0.93, -0.70, -0.62, -0.40], [31, 21, 9, 1.5, 0.0, 0.0, 5, 19]); fo = np.interp(-zs, [-1.212, -1.15, -1.0, -0.80, -0.60, -0.40], [0.012, 0.016, 0.014, 0.012, 0.030, 0.062]); G = []
    for z, gp, f_ in zip(zs, gap, fo): a = np.radians(np.linspace(180 + gp - (3.5 if gp < 1 else 0), 540 - gp + (3.5 if gp < 1 else 0), 37)); p = _anel(z, a, f_, max(z, 0.80)); u = passo(0.80 - z, 0.0, 0.40); p = p + norma(p * [1, 1, 0]) * (0.014 * u * np.sin(a * 9 + 0.6))[:, None]; p[:, 1] -= np.where(np.arange(37) < 4, 0.0045, 0.0) * (gp < 1); G.append(p)
    G = np.array(G); h = passo(-G[..., 2], -0.70, -0.42)[..., None]; P = c.cap(G, TR) * (1 - h * 0.7) + c.cap(G, ("quadril", "coxa_E", "coxa_D"), 3.0) * h * 0.7
    man = lambda k_, cor: mist(mist(cor, rgb("8a7038"), np.clip(fbm(k_.P * 9, 41) * 2.0 - 0.35, 0, 1) * 0.55), rgb("5a4a30"), passo(-(k_.P[..., 2] - 0.52), -0.14, 0.14) * np.clip(fbm(k_.P * 16, 42) + 0.45, 0, 1) * 0.55)
    foc = [((0.0, -0.25, z), 14, 0.17, 0.9) for z in (0.95, 0.83, 0.71)] + [((sx * 0.185, -0.03, 1.02), 9, 0.17, 0.9) for sx in (1, -1)]; jal = b.poe(Peca("jaleco", G, P, pano(**PANO_J, solta=0.55, focos=foc, borda=(0, 1), bainha=0.016, trama=0.05, trama_e=700, extra=man), "0.9|0|0", False, 1000, 70, fora=lambda m: (m - [0, 0, 0]) * [1, 1, 0], dupla=True)); aj = alvo(jal)
    lapela(b, jal, pano(**PANO_J, borda=(0, 1), extra=man), 0.6, 4.5, 0.088, 0.005, forma=lambda u: float(np.interp(u, [0, 0.14, 0.30, 0.325, 0.36, 0.42, 0.7, 1.0], [0.55, 0.72, 0.92, 0.50, 0.50, 1.0, 0.72, 0.06])), m=18)
    a = np.radians(np.linspace(180 + 27, 540 - 27, 25)); Gg = np.array([_anel(1.206, a, 0.014, 1.206), _anel(1.236, a, 0.022, 1.21), _anel(1.250, a, 0.030, 1.21), _anel(1.236, a, 0.050, 1.21), _anel(1.196, a, 0.064, 1.20) + [0, 0, 0]]); b.poe(Peca("gola", Gg, c.rigido(Gg.shape[:2], peito=1.0), pano(**PANO_J, borda=(0, 1), bainha=0.008, extra=man), "0.9|0|0", False, 1200, 70, fora=lambda m: (m - [0, 0, 1.19]) * [1, 1, 1.5], dupla=True))
    ps = lambda x, z, e: na_frente(aj, x, z, e)[0]; bo = couro("a83228", "4a0e0a", "f08a70", brilho_a=1.0, vinco=0.0); q = lambda **k_: pano(**PANO_J, borda=(1, 1), bainha=0.008, extra=man, **k_)
    for z in (0.915, 0.815, 0.715): p, n = na_frente(aj, 0.010, z, 0.003); torno(b, "botao", [(0.0165, -0.002), (0.0175, 0.003), (0.0140, 0.0065), (0.0100, 0.0045), (0, 0.0045)], p, n, bo, dict(coluna1=0.5, coluna2=0.5) if z > 0.8 else "quadril", nc=11, mat="0.3|0|0"); [tubo(b, "linha", [p + n * 0.0062 + [sx * 0.005, 0, -0.005], p + n * 0.0072, p + n * 0.0062 + [-sx * 0.005, 0, 0.005]], 0.0012, liso_("f0e8d8"), osso=dict(coluna1=0.5, coluna2=0.5) if z > 0.8 else "quadril", nc=3, n=3, suave=False) for sx in (1, -1)]
    for sx in (1, -1):
        L_ = [[ps(sx * (0.155 + 0.110 * u), 0.665 + v, e) for u in (-0.5, -0.17, 0.17, 0.5)] for v, e in ((0.062, 0.012), (0.03, 0.013), (-0.03, 0.013), (-0.066, 0.005))]; lamina(b, "bolso", L_, q(), None, c.cap(np.array(L_), ("quadril", "coxa_E" if sx > 0 else "coxa_D"), 4.0)); L_ = [[ps(sx * (0.155 + 0.118 * u), 0.665 + v, e) for u in (-0.5, -0.17, 0.17, 0.5)] for v, e in ((0.070, 0.006), (0.066, 0.017), (0.040, 0.016))]; lamina(b, "vista", L_, q(), None, c.cap(np.array(L_), ("quadril", "coxa_E" if sx > 0 else "coxa_D"), 4.0))
    # bolso do peito com a cruz azul, caneta e o cracha
    L_ = [[ps(0.128 + 0.074 * u, 1.010 + v, 0.007) for u in (-0.5, 0, 0.5)] for v in (0.040, 0.0, -0.042)]; cz_ = ps(0.128, 1.008, 0.007); cruz = lambda k_, cor: mist(cor, rgb("2f6a8a"), ((np.abs(k_.P[..., 0] - 0.128) < 0.0065) & (np.abs(k_.P[..., 2] - 1.004) < 0.019) | (np.abs(k_.P[..., 0] - 0.128) < 0.019) & (np.abs(k_.P[..., 2] - 1.004) < 0.0065)) * 0.92); lamina(b, "bolso", L_, pano(**PANO_J, borda=(1, 1), bainha=0.007, extra=lambda k_, cor: cruz(k_, man(k_, cor))), dict(peito=0.6, coluna2=0.4), dens=1700); p = ps(0.150, 1.052, 0.010); tubo(b, "caneta", [p + [0, 0, -0.02], p + [0.002, -0.002, 0.028]], 0.0048, liso_("2a4a8a", "101c3a", "7a9ada"), osso=dict(peito=0.6, coluna2=0.4), nc=6, n=3, suave=False, mat="0.3|0|0")
    pc, nn = na_frente(aj, -0.118, 1.015, 0.008); nn = norma(nn * [1, 1, 0.3]); X = norma(np.cross(Zu, nn)); X = X if X[0] > 0 else -X; Zz = norma(np.cross(X, nn)); Zz = Zz if Zz[2] > 0 else -Zz
    def cracha(k_, cor):
        d = k_.P - pc; x, z = d @ X, d @ Zz; fr = k_.N @ nn > 0.6; cor = mist(cor, rgb("2f6a8a"), (z > 0.021) * fr); cor = mist(cor, rgb("b8a888"), (np.abs(x + 0.020) < 0.0125) * (np.abs(z + 0.004) < 0.0175) * fr); u_ = np.hypot((x + 0.020) / 0.0085, (z + 0.006) / 0.0080); cor = mist(cor, rgb("6a5236"), ((u_ < 1) | ((np.abs(np.abs(x + 0.020) - 0.0045) < 0.0020) & (z > -0.002) & (z < 0.0115))) * fr); cor = mist(cor, rgb("100a06"), ((np.abs(np.abs(x + 0.020) - 0.0035) < 0.0015) & (np.abs(z + 0.005) < 0.0022)) * fr)      # a foto dele mesmo
        for i, w in enumerate((0.034, 0.026, 0.030)): cor = mist(cor, rgb("4a463e"), (np.abs(z - 0.009 + 0.0095 * i) < 0.0014) * (x > -0.001) * (x < w * 0.95) * (np.sin(x * 1900 + i) > -0.3) * fr * 0.85)
        return cor
    bloco(b, "cracha", pc, (0.082, 0.005, 0.060), couro("efe9da", "9a9484", "ffffff", brilho_a=0.5, vinco=0.0, extra=cracha), dict(peito=0.6, coluna2=0.4), [X, nn, Zz], mat="0.25|0|0", chanfro=0.0015, dens=2600); bloco(b, "presilha", pc + Zz * 0.036 + nn * 0.001, (0.016, 0.007, 0.018), couro("8a8880", "3a3834", "e0ded6", brilho_a=0.8), dict(peito=0.6, coluna2=0.4), [X, nn, Zz], mat="0.3|0.6|0")
    # mangas e luvas
    for l, s in (("E", 1), ("D", -1)):
        O_, C_, M_ = PT(OMBRO, s), PT(COTOV, s), PT(PULSO, s); dm = PT(DM, s); pts = np.array([O_ + [-0.135 * s, 0, 0.012], O_ + [-0.070 * s, 0, 0.024], O_ + [-0.010 * s, 0, 0.004], O_ * 0.62 + C_ * 0.38, O_ * 0.24 + C_ * 0.76, C_, C_ * 0.80 + M_ * 0.20, C_ * 0.45 + M_ * 0.55, M_ - dm * 0.030, M_ - dm * 0.004]); rr = np.array([0.055, 0.092, 0.112, 0.108, 0.099, 0.097, 0.096, 0.095, 0.099, 0.101]); T = norma(np.gradient(pts, axis=0)); T[0] = T[1] = norma(T[2] + [s * 1.2, 0, 0.5]); G = []; a = gr(16)
        for p, t, r_ in zip(pts, T, rr): u = norma(np.array([0, 1.0, 0]) - t[1] * t); w = np.cross(t, u); G.append(p + (np.cos(a)[:, None] * u + np.sin(a)[:, None] * w) * r_)
        ax = M_ - dm * 0.006; G += [ax + (np.cos(a)[:, None] * u + np.sin(a)[:, None] * w) * 0.090, ax - dm * 0.05 + (np.cos(a)[:, None] * u + np.sin(a)[:, None] * w) * 0.080]; G = np.array(G); P = c.cap(G, ("peito", "braco_" + l, "antebraco_" + l, "antebraco2_" + l), 6.0); P[:2] = P[:2] * 0.35 + c.rigido((2, 16), peito=1.0) * 0.65; d_ = norma(M_ - C_); b.poe(Peca("manga_" + l, G, P, pano(**PANO_J, solta=0.6, focos=[(C_, 11, 0.14, 1.1, d_), (O_, 9, 0.13, 0.8, d_), (M_, 9, 0.09, 0.6, d_)], extra=lambda k_, cor: mist(man(k_, cor), rgb("4a4436"), np.maximum(np.exp(-((k_.vm - (k_.peca.lv - 0.120)) / 0.0018) ** 2) * 0.7, passo(k_.vm, k_.peca.lv - 0.066, k_.peca.lv - 0.050) * 0.75))), "0.9|0|0", True, 950, 70, tampa=(True, False), fora=None))
        o_ = "mao_" + l; lv = pano("e8e4d8", "8e8878", "ffffff", linha="2c2820", solta=0.45, esc=(18, 18, 18), extra=lambda k_, cor: mist(cor, rgb("7a6a48"), np.clip(fbm(k_.P * 22, 45) * 1.9 - 0.2, 0, 1) * 0.5)); Y = np.array([0, 1.0, 0]); Y = norma(Y - (Y @ dm) * dm); N = norma(np.cross(dm, Y)); N = N if N[0] * s < 0 else -N      # N: palma, virada para o corpo
        torno(b, "punho_luva", [(0.050, -0.030), (0.066, -0.022), (0.074, -0.004), (0.070, 0.014), (0.056, 0.020)], M_ + dm * 0.018, dm, lv, o_, nc=14, u=Y, esc=(1.0, 0.86), mat="0.9|0|0", lisa=70); G = []
        for t, w, e in ((0.010, 0.044, 0.040), (0.040, 0.058, 0.042), (0.075, 0.068, 0.042), (0.108, 0.070, 0.038), (0.130, 0.058, 0.030)): G.append(M_ + dm * t + Y * (np.cos(a) * w)[:, None] + N * (np.sin(a) * e)[:, None])
        b.poe(Peca("palma", np.array(G), c.rigido((5, 16), **{o_: 1.0}), lv, "0.9|0|0", True, 1300, 75, tampa=(True, True)))
        for y, L1, r_ in ((-0.046, 0.076, 0.0265), (0.0, 0.086, 0.0280), (0.046, 0.074, 0.0265)): p = M_ + dm * 0.112 + Y * y; tubo(b, "dedo", [p, p + dm * L1 * 0.5 + Y * y * 0.16 + N * 0.004, p + dm * L1 * 0.95 + Y * y * 0.24 + N * 0.018, p + dm * L1 * 1.12 + Y * y * 0.25 + N * 0.026], [r_ * 0.95, r_, r_ * 0.94, r_ * 0.45], lv, osso=o_, nc=9, n=7, mat="0.9|0|0", dens=1300, lisa=80); q0 = p - N * 0.036 - dm * 0.052 + Y * y * -0.12; tubo(b, "risco", [q0 + N * 0.004, q0 + dm * 0.026 - N * 0.0035, q0 + dm * 0.050 + N * 0.001], 0.0030, liso_("2a2620"), osso=o_, nc=4, n=5, dens=700)
        p = M_ + dm * 0.040 - Y * 0.046; dp = norma(dm * 0.62 - Y * 0.74 + N * 0.22); tubo(b, "dedo", [p, p + dp * 0.042, p + dp * 0.078 + dm * 0.010, p + dp * 0.090 + dm * 0.016], [0.026, 0.0275, 0.0255, 0.012], lv, osso=o_, nc=9, n=7, mat="0.9|0|0", dens=1300, lisa=80)
    # estetoscopio: da a volta no pescoco por dentro da gola, passa por cima dela e pende
    at = alvo(jal, *[p for p in b.pecas if p.nome in ("lapela", "gola", "corpo")]); br = couro("23262b", "0a0b0d", "5c626c", brilho_a=0.8, vinco=0.0); fr_ = lambda x, z, h: na_frente(at, x, z, h)[0]; F_ = [fr_(x, z, 0.0125) for x, z in ((0.118, 1.238), (0.128, 1.205), (0.134, 1.155), (0.124, 1.09), (0.090, 1.02), (0.040, 0.978))]; F_[0] = F_[0] + [0, 0.010, 0.012]; mei = fr_(0.0, 0.964, 0.013); lado = [np.array(p) for p in ((0.0, 0.128, 1.262), (0.092, 0.082, 1.264), (0.126, 0.0, 1.268), (0.124, -0.078, 1.268))] + F_; tubo(b, "estetoscopio", lado[::-1][::-1] + [mei] + [p * [-1, 1, 1] for p in lado[:0:-1]], 0.0072, br, nc=6, n=60, mat="0.35|0|0", dens=800, fecha=True)
    p2 = fr_(-0.030, 0.905, 0.014); dc = fr_(-0.062, 0.830, 0.016); d_ = norma(dc - p2); tubo(b, "estetoscopio", [mei, p2, dc - d_ * 0.030], 0.0072, br, nc=6, n=9, mat="0.35|0|0", dens=800); torno(b, "campanula", [(0.0, -0.012), (0.026, -0.012), (0.0335, -0.004), (0.0335, 0.004), (0.0270, 0.0085), (0.0130, 0.0100), (0.0110, 0.0165), (0, 0.0175)], dc, norma(na_frente(at, -0.062, 0.830, 0)[1] * [1, 1, 0.4]), couro("a8a69e", "44423c", "f6f4ec", brilho_a=1.0, vinco=0.1), dict(coluna1=0.7, coluna2=0.3), nc=16, mat="0.22|0.7|0"); return b
