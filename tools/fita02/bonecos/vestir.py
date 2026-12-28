# -*- coding: utf-8 -*-
"""vestir.py  O guarda-roupa comum: rosto montado, cabelo curto, barba, casaco, lapela, calca, mochila, chapeu, oculos e estampas."""
from roupa import *
G5 = (0.55, 0.95, 1.0, 0.86, 0.62, 0.36, 0.03); LAM = (0.40, 0.90, 1.0, 0.92, 0.70, 0.40, 0.04)
HOMEM_O = dict(fios=0, fios_b=0, asa=0.8, grosso=0.62, sombra_a=0.32, sombra="7a5648", agua="b06a60", agua_a=0.55, olheira_a=0.35, dobra_h=3.6, meia=15.5, cima=4.9, baixo=3.9, r=6.0, rp=2.5, tomba=0.6, brilho=0.8)


def olhos_h(t, **k): return olhos(t, **{**HOMEM_O, **k})      # olho de homem: pouco cilio, palpebra mais reta


# ------------------------------------------------------------------ cabeca
def cara(b, F, tons, tela, vermelho=((38, -18, 18, 9, 0.30), (0, -34, 12, 7, 0.22)), rosa="d08a80", franja=0.5, sombra_f="8d6a70", extra=None, orelhas=None, manchas=(), pele_k=None, humor=None):
    """tons = (base, sombra, luz); tela(t, C, cab) pinta as feicoes; orelhas: dict da orelha() ou None"""
    cab = b.cab = Cabeca(b, **F); pl = pele(*tons, manchas=manchas, **(pele_k or {})); t = Tinta(); C = F.get("comp", 1.0); tela(t, C, cab); pinta = lambda t_: pinta_rosto(cab, pl, t_, sombra=sombra_f, vermelho=vermelho, rosa=rosa, franja=franja, extra=extra)
    if humor:      # (olhos, sobrancelhas, boca) em repouso: tela so pinta o que nao muda, e o boneco ganha a folha rosto_<nome>.png
        import humor as hu; ol, so, bo = humor; bo = {**bo, "z": bo["z"] * C}; boca(t, **bo); olhos(t, **ol); sobrancelhas(t, **so); b.humor = lambda: b.humores(hu.camadas(lambda q: tela(q, C, cab), ol, so, bo, pinta), -27.0 * C, hu.lagrima(C))
    cab.tinta = t; b.poe(cab.peca(pinta(t)))
    if orelhas is not None:
        o = dict(GENTE_OR); o.update(orelhas); pi = o.pop("tinta", None) or pinta_orelha(pl, o.pop("dentro", "9a5f58"), o.pop("linha", "4a2a26"), tons[0])
        for k_ in ("dentro", "linha"): o.pop(k_, None)
        for l in "ED": b.poe(orelha(b, cab, l, pintor=pi, **o))
    b.anexos.update(olho_E=cab.m([cab.F["olho_x"], -84, 0]), olho_D=cab.m([-cab.F["olho_x"], -84, 0]), boca=cab.m([0, -92, -56 * cab.F["comp"]])); return cab, pl


GENTE_OR = dict(comp=54, larg=14, el=76, az=52, ponta=False, base=(-1.5, 12, -30))
ELFO_OR = dict(comp=60, larg=15, el=32, az=26, ponta=True, base=(-3, 4, -8))


def barba_curta(cor, alto=-30, forca=0.75, bigode=True, larg=62, sem=5, corte=0.0, costeleta=True, queixo_so=False):
    """sombra de barba pintada, pelo a pelo"""
    K = rgb(cor)

    def f(c, base, x, y, z, fr):
        C = c.b.cab.F["comp"]; ax = np.abs(x); zl = z / C; m = passo(-(zl - alto - 36 * np.minimum(ax / 62, 1.15) ** 3), -6, 7); m = m * (1 - passo(-zl, 92, 106) * 0.6) * np.maximum(1 - passo(zl, -24, -10), 0); bo = np.exp(-(((ax) / 25) ** 4 + ((zl + 57) / 9.0) ** 4)); m = m * (1 - bo * 0.95)      # a linha da barba sobe em curva ate a costeleta
        if queixo_so: m = m * passo(-(ax - 24), -8, 8) * passo(-zl, 62, 74)
        if bigode: m = np.maximum(m, np.exp(-((ax / 24) ** 4 + ((zl + 46.5 + ax * 0.10) / 5.0) ** 4)) * 0.95)
        m = m * (1 - passo(y, 6, 18) * passo(z, -60, -40))
        if costeleta: m = np.maximum(m, passo(ax, 50, 58) * passo(y, -38 - np.clip(-z, 0, 30) * 0.8, -20 - np.clip(-z, 0, 30) * 0.8) * (1 - passo(y, 6, 16)) * passo(-z, -26, 2) * passo(z, -40, -24))
        n = ruido(np.stack([x * 1.6, y * 1.6, z * 0.45], -1), sem) * 0.6 + ruido(np.stack([x * 0.35, y * 0.35, z * 0.25], -1), sem + 1) * 0.4; return mist(base, K, np.clip(m * (forca + n * 0.35) - corte, 0, 1))
    return f


def soma(*fs):
    def f(c, cor, x, y, z, fr):
        for q in fs: cor = q(c, cor, x, y, z, fr)
        return cor
    return f


def sardas(cor, n=60, sem=3, zc=-14, a=0.55, lx=52, lz=13):
    g = np.random.default_rng(sem); p = np.stack([g.uniform(-lx, lx, n), zc + g.normal(0, lz * 0.6, n)], 1); rr = g.uniform(0.5, 1.15, n)
    def pinta(t): [t.mancha(tuple(q), (r_, r_), cor, a, dura=1.6) for q, r_ in zip(p, rr)]
    return pinta


def rugas(t, cor="7a4a42", forca=0.5, pes=True, testa=0, bigode=True, C=1.0, olho_x=32):
    """pes de galinha, vinco do sorriso e linhas da testa"""
    if bigode: t.traco([(12, -34 * C), (22, -44 * C), (26, -56 * C), (25, -64 * C)], [0.2, 0.9, 0.8, 0.1], cor, forca, 0.35, espelha=True)
    if pes:
        for dz, dx in ((3.5, 9), (0, 10), (-3.5, 8)): t.traco([(olho_x + 19, dz * 0.5), (olho_x + 19 + dx * 0.5, dz * 0.9), (olho_x + 19 + dx, dz * 1.8)], [0.6, 0.45, 0.05], cor, forca * 0.8, 0.15, espelha=True)
    for i in range(testa): t.traco([(-34 + i * 4, 40 + i * 9), (-12, 43 + i * 9), (14, 42 + i * 9), (33 - i * 5, 39 + i * 9)], [0.1, 0.7, 0.7, 0.1], cor, forca * 0.7, 0.3)
    return t


# ------------------------------------------------------------------ cabelo
class Cabelo:
    def __init__(s, b, tinta, pano=None, sem=7): s.b, s.t, s.pano, s.g, s.k = b, tinta, pano, np.random.default_rng(sem), sem * 40

    def m(s, pts, larg, **kw): s.k += 1; return mecha(s.b, pts, larg, kw.pop("tinta", s.t), sem=s.k, pano=kw.pop("pano", s.pano), **kw)

    def filas(s, *fs, perfil=LAM, esp=0.22):
        """cabelo curto em telhas. fila: el, az (de, ate), n, comp (graus), h, lift, larg, daz, jit"""
        g = s.g
        for f in fs:
            a0, a1 = f.get("az", (0, 360)); n = f["n"]; j = f.get("jit", 0.35)
            for i in range(n):
                az = a0 + (a1 - a0) * (i + 0.5 + g.uniform(-j, j) * 0.8) / n; cp = f["comp"] * (1 + g.uniform(-j, j) * 0.6); dz = f.get("daz", 0); dz = dz(az) if callable(dz) else dz; dz = dz * (1 + g.uniform(-j, j)); h, lf = f.get("h", 8), f.get("lift", 6) * (1 + g.uniform(-j, j)); e0 = f["el"] + g.uniform(-4, 4) * j; ond = g.uniform(-1, 1) * f.get("onda", 6)
                s.m([("c", az + dz * u + ond * math.sin(u * 4), max(-60, min(89, e0 - cp * u)), h + lf * u ** 1.6) for u in (0, 0.34, 0.68, 1.0)], f.get("larg", 24) * (1 + g.uniform(-0.2, 0.2)), perfil=f.get("perfil", perfil), esp=f.get("esp", esp))
        return s

    def tufos(s, linha, n=60, r=(9, 13), h=5, dens=1500, achata=0.8):
        """cabelo crespo: gominhos pela cabeca inteira"""
        b, g = s.b, s.g; la = np.array(sorted(linha)); el0 = lambda a: np.interp(a % 360, np.concatenate([la[:, 0] - 360, la[:, 0], la[:, 0] + 360]), np.tile(la[:, 1], 3)); k = 0; ph = 2.39996
        for i in range(n * 2):
            sz = 1 - (i + 0.5) / (n * 2) * 1.6; el = math.degrees(math.asin(max(-0.99, min(0.99, sz)))); az = math.degrees(i * ph) % 360
            if el < el0(az) + 4: continue
            q = b.cab.cranio(az, el, h); R = g.uniform(*r); d = norma(q - np.array([0, 6, 14.0])); s.k += 1; torno(b, "tufo", [(R * 0.55e-3, -R * 0.4e-3), (R * 1.0e-3, 0), (R * 0.92e-3, R * 0.55e-3 * achata), (R * 0.45e-3, R * 0.95e-3 * achata), (0, R * 1.02e-3 * achata)], b.cab.m(q), d, s.t, "cabeca", nc=7, mat="0.75|0|0", dens=dens, lisa=80, extra=dict(cabelo=True, sem=s.k, calota=False, tufo=True), u=(g.normal(), g.normal(), g.normal()))
        return s

    def coque(s, c, r, voltas=3, tinta=None, achata=0.8, eixo_=(0, 1.0, 0.5)):
        """c em mm da cabeca, r em mm: bola enrolada"""
        b = s.b; n = norma(eixo_); u = norma(np.cross(n, [1.0, 0.1, 0.2])); w = np.cross(n, u); c = np.asarray(c, float); torno(b, "coque", [(r * 0.75e-3, -r * 0.5e-3), (r * 0.98e-3, 0), (r * 0.80e-3, r * 0.5e-3), (r * 0.4e-3, r * 0.80e-3), (0, r * 0.86e-3)], b.cab.m(c), n, tinta or s.t, "cabeca", nc=12, mat="0.6|0|0", extra=dict(cabelo=True, sem=1, tufo=True), lisa=80)
        for i in range(voltas):
            f = 1 - i / voltas * 0.75; a0 = i * 2.1; s.m([tuple(c + (u * math.cos(a0 + q) + w * math.sin(a0 + q)) * r * f * (1.0 - 0.04 * q) + n * r * (0.10 + 0.62 * (1 - f) + 0.02 * q)) for q in np.linspace(0, 4.6, 7)], r * 0.62, esp=0.42, perfil=(0.3, 0.9, 1, 1, 0.9, 0.7, 0.1), pano=None, tinta=tinta or s.t, normal=None)
        return s

    def trancinha(s, pts, larg, gomos=9, tinta=None, ponta=True, P=None):
        """tranca: gomos em V, um dentro do outro"""
        q = caminho(s.b, pts, gomos + 1, s.pano, 0.1); T = norma(np.gradient(q, axis=0))
        for i in range(gomos):
            ho = norma((q[i] - np.array([0, 10, 0])) * [1, 1, 0] + [0, -1e-3, 0]); W = norma(np.cross(T[i], ho)); f = 1 - 0.35 * i / gomos; L = np.linalg.norm(q[i + 1] - q[i])
            for sx in (1, -1): a = q[i] + W * sx * larg * 0.30 * f; m_ = q[i] + W * sx * larg * 0.42 * f + T[i] * L * 0.55; e = q[i] + T[i] * L * 1.45; s.m([tuple(a + ho * 1), tuple(m_ + ho * 4), tuple(e + ho * 1)], larg * 0.62 * f, esp=0.45, perfil=(0.5, 1, 1, 0.8, 0.4), seg=5, pano=None, tinta=tinta or s.t)
        if ponta: s.m([tuple(q[-1]), tuple(q[-1] + T[-1] * larg * 0.6), tuple(q[-1] + T[-1] * larg * 1.4)], larg * 0.55, perfil=(0.5, 1, 0.8, 0.05), seg=5, pano=None, tinta=tinta or s.t)
        return s


def pinta_tufo(base, luz, sombra, linha, sem=0):
    """crespo: rabiscos em caracol"""
    B, Lz, S, K = (rgb(x) for x in (base, luz, sombra, linha))
    def f(c): n = ruido(c.P * 420, 3) * 0.6 + ruido(c.P * 900, 4) * 0.4; k = c.N @ LUZ; cor = np.broadcast_to(B, (*k.shape, 3)).copy(); cor = mist(cor, S, (1 - passo(k + n * 0.5, -0.4, 0.4)) * 0.8); cor = mist(cor, Lz, passo(k + n * 0.9, 0.35, 1.0) * 0.8); cor = mist(cor, K, np.exp(-(ruido(c.P * 330, 8) / 0.10) ** 2) * 0.55); return mist(cor, K, np.clip((1 - c.ao) * 1.3, 0, 1) * 0.85)
    return f


def barba_cheia(cb, comp=26, larg=17, n=13, h=5, alto=-22, ate=70, onda=4, camadas=2, queixo=1.35, bigode=True, desce=1.0, esp=0.30, puxa=0.0):
    """barba em mechas: nasce na linha do maxilar e do queixo. mm"""
    b, g = cb.b, cb.g; cab = b.cab; C = cab.F["comp"]
    for q in range(camadas):
        for i in range(n):
            u = -1 + 2 * (i + 0.5 * (q % 2) + 0.25) / n; u = max(-1, min(1, u)); az = u * ate; f = 1 - abs(u); x0 = cab.cranio(az, -34 - 16 * f + q * 13, h * 0.2); tip = x0 + np.array([math.sin(math.radians(az)) * (4 + 3 * q), -math.cos(math.radians(az)) * (5 + 5 * f), 0]); L = comp * (1 + (queixo - 1) * f ** 1.4) * (1 + g.uniform(-0.18, 0.18)); o = g.uniform(-1, 1) * onda
            cb.m([tuple(x0), tuple(x0 * 0.35 + tip * 0.65 + np.array([o * 0.4, -h * 0.5, -L * 0.40 * desce])), tuple(tip + np.array([-x0[0] * 0.12 * f - x0[0] * puxa + o, 2 * f, -L * desce]))], larg * (1 + g.uniform(-0.2, 0.2)), perfil=(0.55, 1.0, 0.9, 0.62, 0.05), esp=esp, seg=5, pano=None)
    if bigode:
        for sx in (1, -1): p = lambda x, z, e: tuple(cab.frente(sx * x, z * C, e)); cb.m([p(1.5, -43, 3), p(13, -46.5, 5), p(23, -55, 4), p(28, -66, 3)], 10.5, perfil=(0.5, 1, 0.95, 0.7, 0.1), seg=6, esp=0.45, pano=None, normal=(sx * 0.2, -1, 0.1))


def barba_volume(cb, h=9, comp=16, ate=82, topo=None, n=19, tinta=None, bigode=11.0, mechas_=9, queixo_so=0, dens=2600):
    """barba cheia numa peca so: nasce na costeleta, contorna a boca e passa do queixo. topo(az) = altura da linha de cima, em mm"""
    b = cb.b; cab = b.cab; C = cab.F["comp"]; tinta = tinta or cb.t; ate = queixo_so or ate; az = np.linspace(-ate, ate, n); zb = -98.0 * C; ab = np.abs(az)
    topo = topo or (lambda a: np.interp(np.abs(a), [0, 12, 20, 30, 45, 60, 74, 90], np.array([-73, -73, -68, -52, -42, -30, -8, 14]) * C)); zt = topo(az); G = []; fim = 1 - passo(ab, ate * 0.80, ate) * 0.9 if queixo_so else np.ones(n)
    for t, e in ((0.0, 0.0), (0.05, 0.55), (0.30, 0.95), (0.60, 1.0), (0.88, 1.0)): G.append(cab.lado(az, zt + (np.maximum(zb, zb + (ab / 90) ** 2 * 26) - zt) * t, h * e * fim))
    q = G[-1]; ct = np.array([0, 4.0, 0]); f = np.cos(np.radians(ab)) * 0.7 + 0.3
    for t, r_ in ((0.55, 0.93), (1.0, 0.72)): p = ct + (q - ct) * np.array([r_, r_, 0]) + np.stack([q[:, 0] * 0, q[:, 1] * 0, q[:, 2] - comp * t * f], 1); G.append(p)
    G.append(ct * [1, 1, 0] + (G[-1] - ct) * [0.45, 0.45, 1] + [0, 0, 3.0]); G = cab.m(np.array(G)); P = b.c.rigido(G.shape[:2], cabeca=1); o_ = cab.m(np.array([0, 4.0, -60])); b.poe(Peca("barba", G, P, tinta, "0.7|0|0", False, dens, 75, fora=lambda m: m - o_, extra=dict(cabelo=False, barba=True, sem=4)))
    for i in range(mechas_): u = -1 + 2 * (i + 0.5) / mechas_; a = u * ate * 0.72; p = cab.lado(a, zb + 4, h * 0.55); f_ = 1 - abs(u) * 0.55; d = np.array([math.sin(math.radians(a)), -math.cos(math.radians(a)), 0]); cb.m([tuple(p), tuple(p + d * 1.0 + [0, 0, -comp * 0.75 * f_]), tuple(p - d * 9 + [cb.g.uniform(-3, 3), 0, -comp * 1.7 * f_])], h * 2.6, tinta=tinta, perfil=(0.7, 1.0, 0.7, 0.05), esp=0.42, seg=5, pano=None)
    if bigode:
        for sx in (1, -1): p = lambda x, z, e: tuple(cab.frente(sx * x, z * C, e)); cb.m([p(1.0, -44, 2.5), p(12, -47, 5), p(22, -55, 4.5), p(28, -67, 3.5), p(30, -76, 2)], bigode, tinta=tinta, perfil=(0.6, 1, 1.0, 0.8, 0.25), seg=7, esp=0.42, pano=None, normal=(sx * 0.2, -1, 0.1))


def pinta_barba(base, luz_, sombra, linha, passo_=2.6):
    """pelos curtos pintados na barba"""
    B, Lz, S_, K = (rgb(x) for x in (base, luz_, sombra, linha))
    def f(c): q = c.b.cab.mm(c.P); az = np.degrees(np.arctan2(q[..., 0], -(q[..., 1] - 4))); s_ = np.stack([az * 0.42 + ruido(q * 0.05, 4) * 2.0, q[..., 2] * 0.11, az * 0], -1); n = ruido(s_, 5) * 0.6 + ruido(s_ * 2.3, 6) * 0.45; k = c.N @ LUZ; cor = np.broadcast_to(B, (*k.shape, 3)).copy(); cor = mist(cor, S_, (1 - passo(k + n * 0.5, -0.4, 0.4)) * 0.8); cor = mist(cor, Lz, passo(k + n * 0.9, 0.30, 1.0) * 0.8); cor = mist(cor, K, passo(-n, 0.25, 0.65) * 0.7); return mist(cor, K, np.clip((1 - c.ao) * 1.2, 0, 1) * 0.8)
    return f


def raspado(cor, forca, linha, sem=9):
    """cabelo passado na maquina: sombra pontilhada no couro cabeludo acima da linha [(az, el)]"""
    K = rgb(cor); la = np.array(sorted(linha))
    def f(c, base, x, y, z, fr): az = np.degrees(np.arctan2(x, -(y - 6))) % 360; el = np.degrees(np.arctan2(z - 14, np.hypot(x, y - 6))); e0 = np.interp(az, np.concatenate([la[:, 0] - 360, la[:, 0], la[:, 0] + 360]), np.tile(la[:, 1], 3)); m = passo(el - e0, -2.5, 3.0); n = ruido(np.stack([x, y, z], -1) * 1.5, sem) * 0.6 + ruido(np.stack([x, y, z], -1) * 0.7, sem + 1) * 0.4; return mist(base, K, np.clip(m * (forca + n * 0.35), 0, 1))
    return f


# ------------------------------------------------------------------ roupa composta
def camisa_(b, tinta, z0=0.96, folga=0.010, topo=0.0045, abre=0.050, larg=34, nc=28, nome="camisa", mat="0.85|0|0", z1=1.426, dens=1000, decote=None, kz=None):
    """tronco vestido ate o pescoco; abre: quanto a gola desce na frente (m)"""
    k = kz or b.J["pescoco"][2] / 1.405; zs = np.array([z0, 1.02, 1.08, 1.14, 1.19, 1.235, 1.275, 1.31, 1.338, 1.362, 1.382, 1.399, 1.413, 1.426]); zs = zs[(zs <= z1 + 1e-6)]; zs = np.concatenate([[z0], zs[zs > z0 + 0.02]]) * k
    return tronco(b, nome, zs, curva([0, 0.6, 0.85, 1], [folga, folga * 0.9, folga * 0.6, topo]), tinta, nc, mat=mat, dens=dens, dobra_z=(lambda t, a: -abre * math.exp(-((math.degrees(a) - 180) / larg) ** 2) * float(passo(t, 0.68, 1.0))) if abre else None)


def colo(b, tinta, k=None): k = k or b.J["pescoco"][2] / 1.405; return tronco(b, "colo", np.array([1.33, 1.36, 1.385, 1.405, 1.42, 1.435]) * k, lambda t, a: 0.0005 - 0.014 * float(passo(abs(math.degrees(a) - 180), 38, 62)), tinta, 24, mat="0.62|0|0")


def manga(b, l, tinta, ate=1.93, folga=0.010, boca=0.012, nc=14, cheia=0.0, onde=1.4, nome="manga_", mat="0.85|0|0", dens=1000, ombro=0.012, extra_ts=(), barra=True, prega=0.0, lisa=60):
    """manga: ombro ajustado, folga regular, boca na ponta; cheia = volume extra em t = onde"""
    fo_ = ombro_f(b, l); ts = sorted({-0.30 * fo_, -0.17 * fo_, -0.06 * fo_, 0.05, 0.17, 0.34, 0.55, 0.78, 0.92, 1.0, 1.08, 1.25, 1.5, 1.72, *extra_ts}); ts = [t for t in ts if t < ate - 0.05] + [ate]; f = lambda t, a: float(np.interp(t / fo_ if t < 0 else t, [-0.30, -0.17, -0.06, 0.05, 0.17, 0.4, ate - 0.12, ate], [-0.042, -0.018, ombro * 0.20, ombro * 0.75, ombro, folga, folga, boca])) + cheia * math.exp(-((t - onde) / 0.42) ** 2) + (prega * math.sin(a * 5 + t * 9) * float(passo(t, 0.1, 0.5)) if prega else 0)
    p = membro(b, nome + l, l, "braco", ts, f, tinta, nc, mat, dens, rt=0.16, lisa=lisa)      # a cabeca da manga entra por baixo do ombro
    if barra: d = membro(b, "dentro_" + l, l, "braco", [ate - 0.10, ate], lambda t, a: f(t, a) - 0.0030, liso_("0c0b0d"), nc, mat, 300, junta=False); d.T, d.NC, d.NG = d.T[:, ::-1].copy(), -d.NC[:, ::-1], -d.NG; b.poe(d)      # forro escuro por dentro da boca
    return p


def punho(b, l, tinta, de, ate, folga, esp=0.0035, nc=14, nome="punho_", mat="0.8|0|0"): return membro(b, nome + l, l, "braco", [de, de + 0.004, ate, ate + 0.004], curva([de, de + 0.004, ate, ate + 0.004], [folga - 0.006, folga + esp, folga + esp, folga - 0.006]), tinta, nc, mat, 1300)


def calca_(b, tinta, justa=0.95, folga=0.007, boca=0.006, ate=1.90, z1=1.0, quadril=0.0, nc=14, mat="0.85|0|0", dens=1000, joelho=0.0, reto=None):
    """quadril + pernas. reto: raio fixo (m) da perna de alfaiataria a partir da coxa"""
    k = b.J["pescoco"][2] / 1.405; zs = np.array([z1, 0.96, 0.915, 0.87, 0.83, 0.800, 0.785]) * b.J["quadril"][2] / 0.943; p = tronco(b, "quadril", zs, curva([0, 0.3, 0.6, 0.8, 1], [0.005 + quadril, 0.003 + quadril, -0.004 + quadril * 0.5, -0.010, -0.030]), tinta, 24, tampa=(False, True), mat=mat, dens=dens)
    for l in "ED":
        ts = [t for t in (-0.04, 0.08, 0.22, 0.40, 0.60, 0.80, 0.93, 1.0, 1.08, 1.22, 1.45, 1.70) if t < ate - 0.04] + [ate]
        if reto: membro(b, "calca_" + l, l, "perna", ts, lambda t, a: float(np.interp(t, [-0.04, 0.08, 0.22, 0.5], [-0.018, -0.006, folga, 0])), tinta, nc, mat, dens, masc=b.c.wp[l] > 0.4, aperta=justa); q = b.pecas[-1]; _reta(b, q, ts, reto, l)
        else: membro(b, "calca_" + l, l, "perna", ts, curva([-0.04, 0.08, 0.22, 1.0, ate], [-0.018, -0.006, folga, folga + joelho, boca]), tinta, nc, mat, dens, masc=b.c.wp[l] > 0.4, aperta=curva([0, 0.3, 1, 2], [justa * 0.96, justa * 0.96, justa, justa]))
    return p


def _reta(b, p, ts, reto, l):
    """perna de terno: do meio da coxa para baixo o raio vai a um valor fixo"""
    R0, R1 = reto if isinstance(reto, tuple) else (reto, reto); G = p.G
    for i, t in enumerate(ts):
        w = float(passo(t, 0.15, 0.75))
        if w <= 0: continue
        c = p.ce[i]; d = G[i] - c; r = np.linalg.norm(d, axis=1, keepdims=True); alvo_ = R0 + (R1 - R0) * np.clip((t - 0.5) / 1.4, 0, 1); alvo_ = np.maximum(alvo_, r * 0 + (r.max() * 0.0)); G[i] = c + d / r * (r * (1 - w) + np.maximum(alvo_, r * 0.96) * w)
    p.V = G.reshape(-1, 3); T = p.T; V = p.V; n = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); p._normais(n, None)


def lenco(b, cor, z=0.012, r=0.017, folga=0.010, frente=0.032, ponta=0.10, larg=0.10, sobre=None, extra=None, nome="lenco", no=True):
    """lenco de pescoco: rolo em volta, triangulo caindo na frente e no de lado"""
    k = b.k; zp = b.J["pescoco"][2] + z; an = gr(18); c = np.array([0, meio_pescoco(b, zp), zp]); p, d, ok = por_fora(b.cab.alvo, c, Zu, [0, 1.0, 0], an, 0.2); q = p + d * folga; q[:, 2] -= frente * passo(-np.cos(an), -0.2, 1.0); q[:, 1] -= 0.012 * passo(-np.cos(an), 0.0, 1.0); o = dict(peito=0.7, pescoco=0.3); pt = pano(*cor, solta=0.6, extra=extra, focos=[((0, -0.08, zp - 0.03), 13, 0.12, 0.9)])
    tubo(b, nome, q, r, pt, osso=o, nc=8, fecha=True, cima=(0, 0, 1.0), n=18, achata=0.85, dens=1100); a0 = c + np.array([0, 0, -frente]); L = []
    for t in np.linspace(0, 1, 6):
        w = larg * (1 - t) ** 0.9 * 0.5 + 0.004; x = np.linspace(-1, 1, 7) * w; zz = zp - frente - 0.004 - ponta * t + 0.018 * (np.abs(x) / max(larg * 0.5, 1e-6)); f_, n_ = na_frente(sobre, x, zz, 0.010 + 0.006 * math.sin(t * PI)); L.append(f_)
    lamina(b, nome, L, pt, "peito", dens=1100)
    if no: i = 5; q0 = q[12]; d0 = norma(q0 - c * [1, 1, 0] - [0, 0, q0[2]]); bloco(b, nome, q0 + d0 * 0.012, (0.026, 0.022, 0.026), pt, o, chanfro=0.007); [lamina(b, nome, [[q0 + d0 * 0.016 + np.array([sx * 0.010 + sx * 0.022 * t + u * 0.018 * (0.5 + t), 0.002 * u, -0.012 - 0.052 * t]) for u in (-1, 0, 1)] for t in (0, 0.5, 1.0)], pt, o, dens=1100) for sx in (1, -1)]


def casaco(b, al, tinta, z1, z0, abre, folga=0.012, aba=0.0, nc=34, n=16, nome="casaco", mat="0.85|0|0", dens=950, prega=0.0, pregas=7, segue=0.75, topo=0.004, gira=0.0, dupla=True, lisa=60, cruza=0.0, fundo=0.0, desce=0.050):
    """aberto na frente e comprido ate z0. abre(t): graus de cada lado da frente (t 0 em cima, 1 embaixo); aba: quanto abre para fora na barra; cruza: transpasse em graus"""
    k = b.J["pescoco"][2] / 1.405; zh = 0.82 * b.J["quadril"][2] / 0.943; ca = Casca(b, al, max(z0, zh), z1 + 0.002); zs = z1 + (z0 - z1) * np.linspace(0, 1, n) ** 0.92; ab = fn(abre); f = fn(folga); G, PP = [], []; Rh = None
    for i, z in enumerate(zs):
        t = i / (n - 1); a0 = ab(t) - cruza; d = np.linspace(a0, 360 - a0, nc); hh = np.full(nc, f(t) if t > 0.08 else topo + (f(t) - topo) * t / 0.08); hh[[0, -1]] -= 0.003; dz = -desce * np.exp(-(np.minimum(d, 360 - d) / 34) ** 2) * (1 - passo(t, 0.0, 0.30)); zz = z + dz
        if z >= zh: g = ca(zz, 180 + d, hh)
        else: w = (zh - z) / max(zh - z0, 1e-6); g = ca(np.full(nc, zh), 180 + d, hh); cy = float(np.interp(zh, ca.z, ca.C[:, 1])); q = g - [0, cy, 0]; r = np.linalg.norm(q[:, :2], axis=1, keepdims=True); q[:, :2] = q[:, :2] / r * (r + aba * w ** 0.9 + (prega * w * np.sin(np.radians(d) * pregas + 0.6))[:, None]); g = q + [0, cy + fundo * w, 0]; g[:, 2] = z
        G.append(g)
    n0 = np.array([0, meio_pescoco(b, z1), 0]); G.insert(0, n0 * [1, 1, 0] + (G[0] - n0) * [0.66, 0.66, 1] + [0, 0, 0.007]); n += 1      # a beira de cima morre no pescoco, debaixo da gola
    G = np.array(G); P = b.c.pesos(G, b.c.m_tronco, chave="tronco"); ix = b.c.ix; zc, zk = zh + 0.10, b.J["canela_E"][2]; t = np.clip((zc - G[..., 2]) / (zc - zk), 0, 1.0); e = passo(G[..., 0], -0.12, 0.12); w = (t ** 0.8 * segue)[..., None]; Q = np.zeros_like(P); Q[..., ix["coxa_E"]] = e; Q[..., ix["coxa_D"]] = 1 - e; P = P * (1 - w) + Q * w; cy = float(np.mean(ca.C[:, 1])); return b.poe(Peca(nome, G, P, tinta, mat, False, dens, lisa, fora=lambda m: (m - [0, cy, 0]) * [1, 1, 0], dupla=dupla))


def lapela(b, cas, tinta, t0=0, t1=9, larg=0.055, h=0.004, nome="lapela", mat="0.8|0|0", bico=0.35, forma=None, dens=1300, m=None, lados=(0, -1)):
    """vira a beira do casaco (linhas t0..t1 da grade dele) para fora, com largura que afina embaixo. forma(u): largura relativa, u 0 em cima; m: quantas linhas"""
    G = cas.G; al = alvo(cas); N = m or (t1 - t0 + 1); R_ = lambda x, c: G[int(x), c] * (1 - x % 1) + G[min(int(x) + 1, len(G) - 1), c] * (x % 1)
    for lado in lados:
        L = []
        for u in np.linspace(0, 1, N):
            x_ = t0 + (t1 - t0) * u; e = R_(x_, lado); viz = R_(x_, 1 if lado == 0 else -2); X = np.array([np.sign(viz[0] - e[0]) or 1.0, 0, 0]); w = larg * (forma(u) if forma else (0.55 + 0.45 * math.sin(PI * min(1, u / bico * 0.5)) if u < bico else 1.0 - ((u - bico) / (1 - bico)) ** 1.5 * 0.92)); row = []
            for q in (0.0, 0.5, 1.0): p = e + X * w * q; f_, n_ = na_frente(al, p[0], p[2] + 0.012 * q * (1 - u), 0.0); row.append((f_ if np.isfinite(f_).all() and abs(f_[1]) < 0.5 else p) + np.array([0, -1.0, 0]) * (h * (1.0 if q else 0.4) + 0.002 * (q == 0.5)))
            L.append(row)
        lamina(b, nome, L, tinta, mat=mat, dens=dens, masc=b.c.m_tronco, chave="tronco")


def volta(b, al, alto, baixo, h=0.006, n=30, y=None, macio=1.2, desl=0.0):
    """volta no corpo pelo plano que passa no ombro (x, z) e no quadril (x, z): pontos pousados na roupa, para corda, faixa e bandoleira"""
    A_, B_ = np.array([alto[0], 0, alto[1]]), np.array([baixo[0], 0, baixo[1]]); c = (A_ + B_) / 2; c[1] = centro(b, c[2])[1] if y is None else y; u = norma(A_ - B_); nn = np.cross(u, [0, 1.0, 0]); c = c + nn * desl; an = gr(n); p, d, ok = por_fora(al, c, nn, u, an, 0.6); r = np.linalg.norm(p - c, axis=1); r = np.maximum(r, nd.gaussian_filter1d(r, macio, mode="wrap")); return c + d * (r + h)[:, None], d, nn


def faixa(b, nome, al, alto, baixo, larg, tinta, h=0.003, esp=0.003, n=36, mat="0.7|0|0", dens=1200, zf=None, zt=None, osso=None):
    """banda chata a tiracolo, com as duas beiras pousadas na roupa. zf e zt: so a parte de cima, da altura zf (frente) a zt (costas): vira alca"""
    q0, d0, nn = volta(b, al, alto, baixo, h, n, macio=1.8, desl=-larg / 2); q1, d1, _ = volta(b, al, alto, baixo, h, n, macio=1.8, desl=larg / 2); m = (q0 + q1) / 2; G = np.stack([q0 - d0 * (h + 0.003), q0 + d0 * esp, m + (d0 + d1) / 2 * (esp + 0.0008), q1 + d1 * esp, q1 - d1 * (h + 0.003)], 1)
    if zf is None: G = np.concatenate([G, G[:1]]); mm = m
    else: o = (np.arange(n) + n // 2) % n; cy = m[:, 1].mean(); k_ = [i for i in o if m[i, 2] > (zf if m[i, 1] < cy else zt)]; G, mm = G[k_], m[k_]
    return b.poe(Peca(nome, G, b.c.pesos(G, b.c.m_tronco, chave="tronco") if osso is None else b.c.rigido(G.shape[:2], **osso), tinta, mat, True, dens, 40, fora=lambda M: M - mm[np.argmin(((M[:, None] - mm[None]) ** 2).sum(2), 1)]))


def franja_pelo(b, linha, centro_, filas, tinta, n=52, osso=None, sem=3, dens=1100):
    """gola de pele: fileiras de pelo com a ponta em dentes de serra. filas: (angulo em volta do rolo, raio, comprimento, quanto abre)"""
    g = np.random.default_rng(sem); R_ = spline(np.array(linha), n); T_ = norma(np.gradient(R_, axis=0)); d = norma((R_ - centro_) * [1, 1, 0]); d = norma(d - (d * T_).sum(1)[:, None] * T_); u = np.cross(T_, d); u = u * np.where(np.abs(u[:, 2:3]) > 0.3, np.sign(u[:, 2:3]), 1.0); o = osso or dict(peito=0.85, pescoco=0.15)
    for fi, (th, raio, L, ab) in enumerate(filas):
        no = d * math.cos(th) + u * math.sin(th); dente = np.where((np.arange(n) + fi) % 2 == 0, 1.0, 0.50) * g.uniform(0.82, 1.18, n); e = norma(d * ab + Zu * (-0.9 if th < 1.9 else -0.3) + T_ * g.uniform(-0.25, 0.25, n)[:, None]); G = []
        for t in (0.0, 0.34, 0.68, 1.0): k_ = (np.where(t > 0.5, dente, 0.5 + 0.5 * dente) * np.clip(np.minimum(np.arange(n), n - 1 - np.arange(n)) / 7, 0.12, 1))[:, None]; G.append(R_ + no * raio * (0.90 + 0.10 * math.sin(min(1, t * 2.2) * PI)) + (no * 0.45 * math.sin(t * PI * 0.6) + e * t) * L * k_)
        lamina(b, "pelo", np.array(G), tinta, o, None, lambda m: m - R_[np.argmin(((m[:, None] - R_[None]) ** 2).sum(2), 1)], "0.95|0|0", dens, True, 80, dict(cabelo=False, sem=fi))


def pinta_pelo(base, luz_, sombra, linha, fio=230):
    """pelo: riscos finos da raiz escura a ponta clara"""
    B, Lz, S_, K = (rgb(x) for x in (base, luz_, sombra, linha))
    def f(c): q = np.stack([c.um * fio + ruido(c.P * 40, 4) * 1.4, c.vm * 22, c.um * 0 + c.peca.extra.get("sem", 0) * 3.1], -1); n = ruido(q, 5) * 0.6 + ruido(q * [2.4, 1.6, 1], 6) * 0.45; k = c.N @ LUZ; cor = np.broadcast_to(B, (*k.shape, 3)).copy(); cor = mist(cor, S_, (1 - passo(c.v + n * 0.25, 0.05, 0.55)) * 0.85); cor = mist(cor, Lz, passo(c.v * 0.7 + k * 0.35 + n * 0.55, 0.35, 0.95) * 0.85); cor = mist(cor, K, passo(-n, 0.28, 0.62) * 0.65); return mist(cor, K, np.clip((1 - c.ao) * 1.0, 0, 1) * 0.75)
    return f


def tira(b, nome, ca, pts, larg, tinta, h=0.004, esp=0.0035, n=14, mat="0.7|0|0", dens=1200):
    """correia que segue o corpo. pts: [(z, graus)] (180 = frente)"""
    q = spline(np.array([(z * 100, a) for z, a in pts]), n); C = np.array([ca(z / 100, a, h) for z, a in q]); T = norma(np.gradient(C, axis=0)); cy = np.interp(C[:, 2], ca.z, ca.C[:, 1]); N = norma(np.stack([C[:, 0], C[:, 1] - cy, np.zeros(n)], 1)); N = norma(N - (N * T).sum(1)[:, None] * T); W = np.cross(T, N); G = np.stack([C + W * larg * a + N * e for a, e in ((-0.5, -0.001), (-0.5, esp), (0.5, esp), (0.5, -0.001))], 1); return b.poe(Peca(nome, G, b.c.pesos(G, b.c.m_tronco, chave="tronco"), tinta, mat, True, dens, 40))


def mochila(b, al, ca, cor, couro_, rolo=None, m=(0.29, 0.135, 0.37), sobe=0.0, metal="9a9284"):
    k = b.k; J = b.J; z = J["peito"][2] - 0.05 + sobe; p, _ = na_frente(al, 0.0, z, 0.0, 1); y = p[1] + 0.004; X, Y, Z_ = m; pt = pano(*cor, borda=(1, 1), bainha=0.006, solta=0.55, trama=0.05, focos=[((0, y, z + Z_ * 0.4), 10, 0.2, 0.6, (0, 1.0, 0))]); o = dict(peito=0.7, coluna2=0.3)
    bloco(b, "mochila", (0, y + Y / 2, z), (X, Y, Z_), pt, o, chanfro=0.030, dens=700); bloco(b, "mochila", (0, y + Y + 0.020, z - Z_ * 0.20), (X * 0.70, 0.055, Z_ * 0.42), pt, o, chanfro=0.016, dens=800); bloco(b, "mochila", (0, y + Y / 2 + 0.006, z + Z_ * 0.44), (X * 1.03, Y * 1.10, 0.075), pt, o, chanfro=0.024, dens=800)
    for sx in (1, -1):
        bloco(b, "mochila", (sx * (X / 2 + 0.024), y + Y * 0.45, z - Z_ * 0.24), (0.055, Y * 0.72, Z_ * 0.38), pt, o, chanfro=0.014, dens=700); cx = sx * X * 0.24; pf = [(y + Y * 0.80, z + Z_ * 0.44 + 0.0395), (y + Y * 1.05 + 0.0085, z + Z_ * 0.44 + 0.018), (y + Y * 1.05 + 0.0085, z + Z_ * 0.44 - 0.026), (y + Y + 0.0500, z - Z_ * 0.02), (y + Y + 0.0500, z - Z_ * 0.36)]; lamina(b, "correia", [[(cx + u, yy + (0.0012 if abs(u) < 0.001 else 0), zz) for u in (-0.011, 0.0, 0.011)] for yy, zz in pf], couro_, o, fora=(0, 1.0, 0.25), mat="0.6|0|0", dens=1300, lisa=30); bloco(b, "fivela", (cx, y + Y + 0.0525, z - Z_ * 0.10), (0.030, 0.006, 0.022), liso_(metal), o, mat="0.35|0.6|0", dens=900)
        a = 28 * sx; tira(b, "alca", ca, [(ca.z[-1] - 0.012, 180 - a * 1.1), (J["peito"][2] + 0.075 * k, 180 - a * 1.05), (J["peito"][2] - 0.02 * k, 180 - a * 1.25), (J["peito"][2] - 0.10 * k, 180 - a * 2.1), (J["peito"][2] - 0.135 * k, 180 - a * 3.4), (J["peito"][2] - 0.13 * k, 180 - a * 5.0)], 0.036 * k, couro_, h=0.006, esp=0.006)
    if rolo: zz = z + Z_ * 0.5 + 0.075; tubo(b, "rolo", [(-X * 0.62, y + Y * 0.55, zz), (0, y + Y * 0.55, zz), (X * 0.62, y + Y * 0.55, zz)], 0.062, pano(*rolo, solta=0.5, focos=[((s_ * X * 0.3, y + Y * 0.55, zz), 14, 0.10, 0.9, (1.0, 0, 0)) for s_ in (1, -1)]), osso=o, nc=12, dens=700, cima=(0, 0, 1.0), lisa=50, n=5); [tubo(b, "correia", [(sx * X * 0.30 + 0.0, y + Y * 0.55 + 0.0645 * math.sin(a), zz + 0.0645 * math.cos(a)) for a in np.arange(12) * TAU / 12], 0.006, couro_, osso=o, nc=4, fecha=True, cima=(1.0, 0, 0), n=12, dens=700) for sx in (1, -1)]


def chapeu(b, aneis, tinta, c=(0, 8, 40), rx=86, ry=100, giro=(0, 0), nc=24, forma=None, nome="chapeu", mat="0.8|0|0", dens=1000, lisa=50, dupla=False):
    """aneis: [(fator do raio, z em mm)]; forma(a, i) -> (dr, dz) extra em mm; giro = (tomba para tras, para o lado) em graus"""
    an = gr(nc); G = []; gx, gy = np.radians(giro)
    for i, (f, z) in enumerate(aneis):
        dr, dz = (forma(an, i) if forma else (0, 0)); p = np.stack([-np.sin(an) * (rx * f + dr), np.cos(an) * (ry * f + dr), np.full(nc, float(z)) + dz], 1); p = np.stack([p[:, 0], p[:, 1] * math.cos(gx) - p[:, 2] * math.sin(gx), p[:, 1] * math.sin(gx) + p[:, 2] * math.cos(gx)], 1); p = np.stack([p[:, 0] * math.cos(gy) + p[:, 2] * math.sin(gy), p[:, 1], -p[:, 0] * math.sin(gy) + p[:, 2] * math.cos(gy)], 1); G.append(p + c)
    G = b.cab.m(np.array(G)); return b.poe(Peca(nome, G, b.c.rigido(G.shape[:2], cabeca=1), tinta, mat, True, dens, lisa, dupla=dupla, extra=dict(cabelo=True)))


def oculos(b, r=22, aro=1.7, cor="2a2622", metal=0.5, lente=None, lente_mat="0.10|0|0", y=9, z=0, redondo=1.0, ponte_z=3, haste=True, x=None, mat=None, achata=0.0):
    """aro em volta de cada olho, ponte e hastes ate a orelha. lente: pintor (ou None)"""
    cab = b.cab; ox = x or cab.F["olho_x"]; pt = couro(cor, "0a0806", "c8b890" if metal > 0.4 else "5a5048", brilho_a=0.7, vinco=0.1); mt = mat or "0.35|%g|0" % metal
    for sx in (1, -1):
        o = np.array(cab.frente(sx * ox, z)) + [0, -y, 0]; L = [cab.m(o + [r * math.cos(a) * (1.0 if redondo >= 1 else 1.12), -1.4 + abs(math.cos(a)) * 1.2 * (math.cos(a) * sx > 0), r * redondo * math.sin(a)]) for a in np.arange(18) * TAU / 18]; tubo(b, "aro", L, aro * 0.001, pt, osso="cabeca", nc=5, fecha=True, cima=(0, 1.0, 0), n=18, suave=False, mat=mt)
        if haste: tubo(b, "haste", [cab.m(o + [sx * r * 1.02, 1.5, 4]), cab.m([sx * 71, -34, 4]), cab.m([sx * 75.5, 6, 2]), cab.m([sx * 74, 20, -8])], aro * 0.0009, pt, osso="cabeca", nc=4, mat=mt)
        if lente: torno(b, "lente", [(r * 0.97e-3, 0.0), (r * 0.6e-3, 0.0016), (0.0, 0.0022)], cab.m(o), (0, -1.0, 0), lente, "cabeca", nc=16, mat=lente_mat, esc=(1.0, redondo), dens=2500, extra=dict(c=cab.m(o), r=r * 0.001), dupla=True)
    a, c_ = np.array(cab.frente(ox, z)), np.array(cab.frente(0, ponte_z + 2)); tubo(b, "aro", [cab.m([-(ox - r * 0.98), a[1] - y, ponte_z]), cab.m([0, min(c_[1] - 2.5, a[1] - y - 1), ponte_z + 3.5]), cab.m([ox - r * 0.98, a[1] - y, ponte_z])], aro * 0.001, pt, osso="cabeca", nc=5, mat=mt)


# ------------------------------------------------------------------ estampas (entram no extra= do pano)
def _uv(c): return np.arctan2(c.P[..., 0], -(c.P[..., 1])) * 0.14, c.P[..., 2]
def xadrez(cores, passo_=0.040, a=0.55):
    """cores: [(hex, posicao 0..1, largura 0..1)] cruzadas nos dois sentidos"""
    def f(c, cor):
        u = c.um if c.peca.nome.startswith(("manga", "bolso")) else _uv(c)[0]; v = c.vm if c.peca.nome.startswith(("manga", "bolso")) else c.P[..., 2]
        for h, p, w in cores:
            for q in (u, v): x = np.abs(((q / passo_ - p) % 1.0) - 0.5) * 2; cor = mist(cor, rgb(h), passo(x, 1 - w - 0.05, 1 - w + 0.05) * a)
        return cor
    return f


def listras(cor2, passo_=0.012, larg=0.12, a=0.6, dir_="v", nitido=0.04):
    def f(c, cor): q = (c.P[..., 0] + c.P[..., 2]) if dir_ == "d" else (c.um if dir_ == "v" else c.vm) if c.peca.nome.startswith(("manga", "calca")) else (_uv(c)[0] if dir_ == "v" else c.P[..., 2]); x = np.abs((q / passo_) % 1.0 - 0.5) * 2; return mist(cor, rgb(cor2), passo(x, 1 - larg - nitido, 1 - larg + nitido) * a)
    return f


def floral(cores, passo_=0.034, r=0.0062, sem=2, folha="5a7a58"):
    """florzinhas de cinco petalas espalhadas"""
    def f(c, cor):
        u, v = (c.um, c.vm) if c.peca.nome.startswith("manga") else (_uv(c)[0], c.P[..., 2]); i, j = np.floor(u / passo_), np.floor(v / passo_)
        h = lambda a, b, s: np.modf(np.abs(np.sin(a * 127.1 + b * 311.7 + s * 74.7 + sem)) * 43758.5453)[0]
        for di in (-1, 0, 1):
            for dj in (-1, 0, 1):
                a, b_ = i + di, j + dj; x = (a + 0.2 + 0.6 * h(a, b_, 1)) * passo_ - u; y = (b_ + 0.2 + 0.6 * h(a, b_, 2)) * passo_ - v; d = np.hypot(x, y); th = np.arctan2(y, x) + h(a, b_, 3) * 6; R = r * (0.7 + 0.6 * h(a, b_, 4)); pe = R * (0.62 + 0.38 * np.abs(np.cos(th * 2.5))); k = (h(a, b_, 5) * len(cores)).astype(int).clip(0, len(cores) - 1); C = np.array([rgb(q) for q in cores])[k]; fo = np.exp(-(((x - R * 1.5) / (R * 0.9)) ** 2 + ((y + R * 0.6) / (R * 0.4)) ** 2)); cor = mist(cor, rgb(folha), passo(fo, 0.45, 0.6) * 0.7); m = 1 - passo(d - pe, -0.0008, 0.0008); cor = cor * (1 - m[..., None]) + C * m[..., None]; cor = mist(cor, rgb("e8d070"), (1 - passo(d, R * 0.18, R * 0.30)))
        return cor
    return f


def junta(*fs):
    def f(c, cor):
        for q in fs: cor = q(c, cor)
        return cor
    return f


def desenha(fn_):
    """pinta com uma funcao f(c, cor, x, z, frente) em coordenadas do mundo"""
    return lambda c, cor: fn_(c, cor, c.P[..., 0], c.P[..., 2], passo(-c.N[..., 1], 0.0, 0.25))


def bolsos(lista, linha="0c0b0a", luz_="ffffff", espelha=True, atras=False, a=0.8):
    """bolso chapado com aba e costura. lista: (x centro, z centro, largura, altura, altura da aba) em metros"""
    K, W = rgb(linha), rgb(luz_)

    def f(c, cor):
        X, Z = c.P[..., 0], c.P[..., 2]; fr = (c.N[..., 1] > 0.1) if atras else (c.N[..., 1] < -0.1)
        for x0, z0, w, h, ab in lista:
            for s_ in ((1, -1) if espelha else (1,)):
                u, v = np.abs(X - s_ * x0) - w / 2, np.abs(Z - z0) - h / 2; d = np.maximum(u, v); den = (d < 0) & fr; cor = mist(cor, W, den * 0.07); cor = mist(cor, K, np.exp(-(d / 0.0014) ** 2) * fr * a); cor = mist(cor, K, np.exp(-((d + 0.0042) / 0.0008) ** 2) * den * a * 0.35); sh = np.clip(1 - np.abs(Z - (z0 - h / 2 - 0.004)) / 0.006, 0, 1) * (u < 0) * fr; cor = mist(cor, K, sh * 0.35)
                if ab: y = Z - (z0 + h / 2 - ab); cor = mist(cor, K, np.exp(-(y / 0.0013) ** 2) * den * a); cor = mist(cor, K, np.clip(1 + y / 0.007, 0, 1) * (y < 0) * den * 0.40); r = np.hypot(X - s_ * x0, y - ab * 0.35); cor = mist(cor, W, (1 - passo(r, 0.0032, 0.0042)) * fr * 0.55); cor = mist(cor, K, np.exp(-((r - 0.0044) / 0.0008) ** 2) * fr * 0.8)
        return cor
    return f


def ziper(x=0.0, z0=0.0, z1=9.0, cor="b8b4a8", linha="0c0b0a"):
    def f(c, cor_): d = np.abs(c.P[..., 0] - x); m = (c.P[..., 2] > z0) & (c.P[..., 2] < z1) & (c.N[..., 1] < 0); cor_ = mist(cor_, rgb(linha), (1 - passo(d, 0.004, 0.006)) * m * 0.8); return mist(cor_, rgb(cor), (1 - passo(d, 0.0018, 0.0026)) * m * (0.5 + 0.5 * np.sign(np.sin(c.P[..., 2] * 2200))))
    return f


def nervura(passo_=0.0065, forca=0.35, cor="000000", eixo_="u"):
    """malha canelada"""
    def f(c, cor_): q = _uv(c)[0] if eixo_ == "u" else c.P[..., 2]; q = c.um if c.peca.nome.startswith(("manga", "punho", "gola", "meia", "luva")) and eixo_ == "u" else c.vm if eixo_ == "v" and c.peca.nome.startswith(("manga", "punho", "gola", "meia", "luva")) else q; s_ = np.sin(q / passo_ * TAU); cor_ = mist(cor_, rgb(cor), passo(-s_, 0.1, 0.9) * forca); return np.clip(cor_ * (1 + passo(s_, 0.2, 1.0) * forca * 0.35)[..., None], 0, 1)
    return f


def meio_pescoco(b, z):
    """y do meio do pescoco (da pele) na altura z"""
    g = b.cab.p.G[-4:]; zz = g[..., 2].mean(1); y = (g[..., 1].min(1) + g[..., 1].max(1)) / 2; i = np.argsort(zz); return float(np.interp(z, zz[i], y[i]))


def gola_alta(b, tinta, z0, z1, folga=0.005, dobra=True, nome="gola_alta", nc=20, mat="0.85|0|0", inclina=0.012, cheia=0.0, sobre=()):
    """gola role em volta do pescoco; inclina: a nuca sobe mais que a frente"""
    an = gr(nc); G = []; n = 7; z0 = z0 - 0.030 * b.k; H = np.linspace(z0, z1, n); al_ = alvo(b.cab.p, *[p for p in b.pecas if p.nome == "camisa"], *sobre)
    C = [np.array([0, meio_pescoco(b, z), z]) for z in H]; R = []
    for c in C: p, d, ok = por_fora(b.cab.alvo, c, Zu, [0, 1.0, 0], an, 0.2); r0 = np.linalg.norm(p - c, axis=1); p, d, o2 = por_fora(al_, c, Zu, [0, 1.0, 0], an, 0.3); r = np.linalg.norm(p - c, axis=1); lim = np.median(r0[ok]) * 1.12 + 0.016 * b.k if ok.sum() > nc // 2 else 0.075 * b.k; R.append(np.minimum(np.maximum(r, r0 * ok), lim))
    bons = [i for i, r in enumerate(R) if r is not None]
    for i, (c, r) in enumerate(zip(C, R)): r = R[min(bons, key=lambda j: abs(j - i))] if r is None else r; t = i / (n - 1); G.append(c + d * (r + folga * float(passo(t, -0.15, 0.25)) + cheia * math.sin(t * PI))[:, None] + Zu * (np.cos(an) * inclina * t)[:, None])
    if dobra: G += [G[-1] + (G[-1] - G[-1].mean(0)) * 0.10 + Zu * 0.002, G[-2] + (G[-2] - G[-2].mean(0)) * 0.13]
    else: G += [G[-1] - (G[-1] - G[-1].mean(0)) * 0.10 - Zu * 0.004]
    G = np.array(G); P = np.zeros((*G.shape[:2], len(b.c.nomes))); t = np.clip((G[..., 2] - z0) / max(z1 - z0, 1e-6), 0, 1); P[..., b.c.ix["pescoco"]] = 0.35 + 0.25 * t; P[..., b.c.ix["cabeca"]] = 0.40 * t; P[..., b.c.ix["peito"]] = 1 - P.sum(2); return b.poe(Peca(nome, G, P, tinta, mat, True, 1300, 60))


def luva(pele_, base, sombra, luz_, corte=0.40, linha="050506", **k):
    """luva sem dedo: couro ate `corte` do comprimento do dedo (1 = luva inteira)"""
    q = couro(base, sombra, luz_, linha, brilho_a=0.25, **k)

    def f(c):
        a = q(c)
        if corte >= 1: return a
        m = passo(c.v, corte - 0.012, corte + 0.012); r = mist(a, pele_(c), m); return mist(r, rgb(linha), np.exp(-((c.v - corte) / 0.016) ** 2) * 0.8)
    return f


def pinta_tranca(base, luz_, sombra, linha, passo_=0.011):
    """mecha com desenho de tranca"""
    B, Lz, S, K = (rgb(x) for x in (base, luz_, sombra, linha))
    def f(c): q = c.u * 6; cr = np.where(q <= 4, (q - 2) / 2, 0); y = c.vm / passo_; w = (y + np.abs(cr) * 0.75) % 1.0; k = c.N @ LUZ; lado = (np.sign(cr) + 1) / 2; w2 = (y + np.abs(cr) * 0.75 + 0.5 * lado) % 1.0; h = np.sin(w2 * PI); cor = np.broadcast_to(B, (*k.shape, 3)).copy(); cor = mist(cor, S, (1 - passo(k, -0.4, 0.4)) * 0.6); cor = mist(cor, Lz, passo(h, 0.55, 1.0) * passo(k, -0.1, 0.8) * 0.85); cor = mist(cor, K, np.exp(-(np.minimum(w2, 1 - w2) / 0.10) ** 2) * 0.9); cor = mist(cor, K, np.exp(-(cr / 0.12) ** 2) * 0.5); return mist(cor, K, np.clip((1 - c.ao) * 1.2, 0, 1) * 0.8)
    return f


def perna_nua(b, l, tinta, de=0.6, ate=2.0, fino=0.95, folga=0.0, nc=12, nome="perna_", mat="0.62|0|0", dens=1000, tampa=(False, False), some=False):
    """some=True: o ultimo anel encolhe e entra no pe (ou na meia)"""
    ts = [t for t in (0.0, 0.15, 0.3, 0.5, 0.7, 0.86, 0.94, 1.0, 1.06, 1.14, 1.3, 1.5, 1.7, 1.86) if de + 0.03 < t < ate - 0.03]; ff = fn(fino); return membro(b, nome + l, l, "perna", [de] + ts + [ate], folga, tinta, nc, mat, dens, tampa, aperta=(lambda t: ff(t) * (0.86 if some and t > ate - 1e-6 else 1.0)), lisa=80, masc=b.c.wp[l] > 0.4)


# ------------------------------------------------------------------ corpo nu, rasgo, letreiro, boca aberta (para as criaturas)
_ZN = (0.0, 0.935, 1.020, 1.130, 1.255, 1.412, 1.612)
def zn(b, z):
    """altura de um corpo de proporcao comum (k = 1) levada para este corpo, junta por junta"""
    J = b.J; return np.interp(z, _ZN, [0.0] + [J[o][2] for o in ("quadril", "coluna1", "coluna2", "peito", "pescoco")] + [J["pescoco"][2] + 0.2 * b.k])
def zi(b, z): J = b.J; return np.interp(z, [0.0] + [J[o][2] for o in ("quadril", "coluna1", "coluna2", "peito", "pescoco")] + [J["pescoco"][2] + 0.2 * b.k], _ZN)


def torso_nu(b, tinta, z0=0.90, relevo=None, n=20, nc=32, mat="0.62|0|0", dens=1000, nome="torso", ombro=1.0):
    """tronco de pele, da cintura ao pescoco. relevo(z, graus) em metros, z na proporcao comum. As ultimas linhas sobem coladas no pescoco e entram nele"""
    zc = np.concatenate([np.linspace(z0, 1.36, n - 5), [1.385, 1.405, 1.422, 1.440, 1.462]]); tt = np.linspace(0, 1, len(zc)); zm = zn(b, zc); qx = b.cab.m([0, 0, -101 * b.cab.F["comp"]])[2] - 0.034; a_ = zm[-4]; zm[-3:] = a_ + (zm[-3:] - a_) * min(1.0, (qx - a_) / (zm[-1] - a_)); p = tronco(b, nome, zm, lambda t, a: relevo(float(np.interp(t, tt, zc)), math.degrees(a)) * b.k if relevo else 0.0, tinta, nc, mat=mat, dens=dens, suave=1, lisa=70, junta=False); an = p.ang
    for i, w, e in ((-4, 0.18, 0.030), (-3, 0.55, 0.013), (-2, 0.92, 0.003), (-1, 1.0, -0.007)): z = p.G[i, 0, 2]; c = np.array([0, meio_pescoco(b, z), z]); q, d, ok = por_fora(b.cab.alvo, c, Zu, [0, 1.0, 0], an, 0.2); r_ = np.linalg.norm(q - c, axis=1); r_ = np.minimum(r_, np.median(r_) * 1.3); p.G[i, :len(an)] = p.G[i, :len(an)] * (1 - w) + (c + d * (r_ + e * b.k)[:, None]) * w
    if ombro:      # o canto do tronco recolhe, e o braco cobre
        A = b.J["braco_E"]; k = b.k; x = np.abs(p.G[..., 0]); z = p.G[..., 2]; m = passo(x, A[0] - 0.060 * k, A[0] + 0.004 * k) * passo(z, A[2] - 0.125 * k, A[2] - 0.045 * k); p.G[..., 0] -= np.sign(p.G[..., 0]) * 0.030 * k * ombro * m; p.G[..., 2] -= 0.014 * k * ombro * m * passo(z, A[2] - 0.01 * k, A[2] + 0.02 * k)
    return b.poe(refaz(p))


def esconde(b, p, cs, margem=10, quanto=0.016, desce=0.008):
    """o que fica debaixo do casaco encolhe, para nao furar o pano de cima"""
    G = p.G; cy = (G[:, :, 1].min(1) + G[:, :, 1].max(1)) / 2; v = G - np.stack([cy * 0, cy, cy * 0], 1)[:, None]; d = np.degrees(np.arctan2(np.abs(v[..., 0]), -v[..., 1])); e = (cs.G[:, 0] + cs.G[:, -1] * [-1, 1, 1]) / 2; ya = (cs.G[:, :, 1].min(1) + cs.G[:, :, 1].max(1)) / 2; a0 = np.degrees(np.arctan2(np.abs(e[:, 0]), -(e[:, 1] - ya))); o = np.argsort(e[:, 2]); m = passo(d - np.interp(G[..., 2], e[o, 2], a0[o]), margem - 6, margem + 6) * (G[..., 2] > e[:, 2].min() + 0.02); r_ = norma(v * [1, 1, 0]); G -= r_ * (quanto * m)[..., None]; G[..., 2] -= desce * m * passo(G[..., 2], float(zn(b, 1.28)), float(zn(b, 1.38))); return refaz(p)


def refaz(p):
    """depois de mexer nos pontos de uma peca pronta"""
    if p.fecha: p.G[:, -1] = p.G[:, 0]
    p.V = p.G.reshape(-1, 3); T = p.T; V = p.V; p._normais(np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]), None); return p


def rasga(p, amp=0.05, sem=1, linha=-1, sobe=0.4):
    """barra rasgada: cada coluna da ultima linha desce ou sobe um tanto, ao longo do proprio pano"""
    g = np.random.default_rng(sem); C = p.G.shape[1] - (1 if p.fecha else 0); d = norma(p.G[linha] - p.G[linha - (1 if linha < 0 else -1)]); x = g.uniform(-sobe, 1.0, C) * np.where(np.arange(C) % 2 == 0, 1.0, 0.35); p.G[linha, :C] += d[:C] * (x * amp)[:, None]; return refaz(p)


def letras(texto, tam=96, fonte="arialbd.ttf"):
    from PIL import ImageFont, ImageDraw
    try: ft = ImageFont.truetype("C:/Windows/Fonts/" + fonte, tam)
    except Exception: ft = ImageFont.load_default()
    x0, y0, x1, y1 = ft.getbbox(texto); im = Image.new("L", (x1 - x0 + 8, y1 - y0 + 8)); ImageDraw.Draw(im).text((4 - x0, 4 - y0), texto, 255, font=ft); return np.asarray(im).astype(np.float32) / 255


def carimbo(m, c0, larg, cor, a=1.0, X=(1.0, 0, 0), Z=(0, 0, 1.0), normal=(0, -1.0, 0), gasto=0.0):
    """estampa uma mascara (letras ou desenho) num plano: c0 = centro em metros. X = direita de quem le"""
    H, W = m.shape; X, Z, nn, c0 = (np.asarray(q, float) for q in (X, Z, normal, c0)); alt = larg * H / W
    def f(c, cor_): d = c.P - c0; u, v = (d @ X) / larg + 0.5, 0.5 - (d @ Z) / alt; q = nd.map_coordinates(m, [v * H - 0.5, u * W - 0.5], order=1, mode="constant") * (c.N @ nn > 0.15); q = q * (1 - np.clip(fbm(c.P * 60, 5) * 2 + 0.2, 0, 1) * gasto) if gasto else q; return mist(cor_, rgb(cor), np.clip(q, 0, 1) * a)
    return f


def boca_aberta(t, z, rx, rz, labio="8a6a66", dentro="0a0506", dente="ddd2bc", gengiva="4a2426", n=9, baixo=True, borda=1.8, sombra=None, dy=0.0, alto=0.22):
    """buraco de boca com dentes miudos em cima e embaixo"""
    el = lambda a, k=1.0: (rx * k * math.cos(a) * (1 - 0.10 * math.sin(a)), z + rz * k * math.sin(a)); an = np.arange(28) * TAU / 28
    if sombra: t.mancha((0, z), (rx * 1.9, rz * 1.5), sombra, 0.55)
    t.forma([el(a, 1.10) for a in an], labio, 0.9, 0.7); t.forma([el(a) for a in an], dentro, 1.0, 0.25); mk = t.mascara([el(a) for a in an], 0.1)
    for lado, e in ((1, 1.0), (-1, 0.8)) if baixo else ((1, 1.0),):
        t.traco([el(lado * a, 0.94) for a in np.linspace(0.12 * PI, 0.88 * PI, 9)], [0.8, 3.0, 3.6, 3.0, 0.8], gengiva, 0.95, 0.25, mk)
        for i in range(n):
            a = lado * PI * (0.16 + 0.68 * (i + 0.5) / n); p = np.array(el(a, 0.93)); w = rx * 1.42 / n * 0.46; h = rz * alto * e * (0.75 + 0.35 * math.sin(abs(a))) * (1.0 if i % 3 else 0.85); t.forma([(p[0] - w, p[1] + lado * 0.6), (p[0] + w, p[1] + lado * 0.6), (p[0] + w * 0.78, p[1] - lado * h), (p[0] - w * 0.78, p[1] - lado * h)], dente, 1.0, 0.12, False, mk)
    t.traco([el(a) for a in np.append(an, 0)], [borda * 0.5, borda, borda * 0.5, borda, borda * 0.5], "1a0c0c", 0.9, 0.2)
    return t


def arco_(a0, e0, a1, e1, hs):
    """caminho mais curto no cranio entre duas direcoes: cabelo esticado. hs: alturas ao longo"""
    v = lambda a, e: np.array([math.sin(math.radians(a)) * math.cos(math.radians(e)), -math.cos(math.radians(a)) * math.cos(math.radians(e)), math.sin(math.radians(e))]); p, q = v(a0, e0), v(a1, e1); w = math.acos(max(-1, min(1, p @ q))); r = []
    for t, h in zip(np.linspace(0, 1, len(hs)), hs): d = p if w < 1e-3 else (p * math.sin((1 - t) * w) + q * math.sin(t * w)) / math.sin(w); r.append(("c", math.degrees(math.atan2(d[0], -d[1])), math.degrees(math.asin(max(-1, min(1, d[2])))), h))
    return r


def esfera(b, nome, c, R, tinta, osso, nc=10, n=6, mat="0.5|0|0", dens=1500, eixo_=(0, 0, 1.0), esc=(1, 1, 1), extra=None):
    """bola de juntas, pompom, botao. esc: (x, y, z) relativo"""
    G = np.array([[np.asarray(c, float) + R * np.array([math.sin(p) * math.cos(a) * esc[0], math.sin(p) * math.sin(a) * esc[1], math.cos(p) * esc[2]]) for a in np.arange(nc) * TAU / nc] for p in np.linspace(0.02, PI - 0.02, n)]); return b.poe(Peca(nome, G, b.c.rigido(G.shape[:2], **(osso if isinstance(osso, dict) else {osso: 1.0})), tinta, mat, True, dens, 80, extra=extra))


def cordao(b, al, tinta, baixo=-0.145, raio=0.0024, h=0.004, sobe=0.012, tomba=0.42):
    """cordao de pescoco: contorna a nuca, desce pela clavicula e fecha em V no peito (baixo: metros abaixo da junta do pescoco). devolve o ponto baixo"""
    k = b.k; zz = b.J["pescoco"][2] + sobe * k; c = np.array([0, meio_pescoco(b, zz), zz]); n = norma([0, -tomba, 1.0]); p, d, ok = por_fora(al, c, n, [0, 1.0, 0], np.radians([0, 25, 50, 72, 92, 108]), 0.16); p = p + d * h; x0, z0 = -p[-1][0], p[-1][2]; F_ = []
    for s_ in np.linspace(0.12, 1.0, 8): F_.append(na_frente(al, -x0 * (1 - s_) ** 0.92, z0 + (b.J["pescoco"][2] + baixo * k - z0) * s_, h)[0])
    L = list(p) + F_; tubo(b, "cordao", L + [q * [-1, 1, 1] for q in L[-2:0:-1]], raio, tinta, nc=5, fecha=True, n=52, dens=1000); return F_[-1]


def plaquinha(b, al, x, z, m=(0.066, 0.020), cor="b8963e", texto=None, riscada=False, osso="peito"):
    p, n = na_frente(al, x, z, 0.003); g = np.random.default_rng(5); K = rgb("0a0808")
    def ex(c, cor_):
        d = c.P - p; d = np.stack([d @ X, d @ nn, d @ Zz], -1); fr = c.N @ nn > 0.6; bd = np.maximum(np.abs(d[..., 0]) - m[0] / 2, np.abs(d[..., 2]) - m[1] / 2); cor_ = mist(cor_, rgb("5a4414"), np.exp(-((bd + 0.0022) / 0.0006) ** 2) * fr * 0.9)
        if riscada:
            for i in range(9): a = g.uniform(-0.5, 0.5); q = d[..., 2] - (-0.006 + 0.0015 * i) - d[..., 0] * a; cor_ = mist(cor_, K, np.exp(-(q / 0.0014) ** 2) * fr * 0.96)
        else: cor_ = mist(cor_, rgb("3a2a10"), (np.abs(d[..., 2] - 0.0025) < 0.0022) * (np.abs(d[..., 0]) < 0.024) * (np.sin(d[..., 0] * 2300) > -0.25) * fr * 0.85); cor_ = mist(cor_, rgb("3a2a10"), (np.abs(d[..., 2] + 0.0042) < 0.0010) * (np.abs(d[..., 0]) < 0.016) * fr * 0.7)
        return cor_
    nn = norma(n * [1, 1, 0.3]); X = norma(np.cross(nn, Zu)) * -1; X = X * (1 if X[0] > 0 else -1); Zz = norma(np.cross(X, nn)); Zz = Zz * (1 if Zz[2] > 0 else -1); bloco(b, "plaquinha", p + nn * 0.0015, (m[0], 0.005, m[1]), couro(cor, "5a4418", "f0d890", brilho_a=0.7, extra=ex), osso, [X, nn, Zz], mat="0.3|0.65|0", chanfro=0.0015, dens=2600); return p


def sob(b, p, z0, z1, quanto=0.012, margem=0.02):
    """a pele debaixo de uma roupa justa encolhe entre z0 e z1 (proporcao comum), para nao furar"""
    G = p.G; m = passo(G[..., 2], float(zn(b, z0)) - margem * b.k, float(zn(b, z0))) * (1 - passo(G[..., 2], float(zn(b, z1)) - margem * b.k, float(zn(b, z1)))); cy = (G[:, :, 1].min(1) + G[:, :, 1].max(1)) / 2; v = (G - np.stack([cy * 0, cy, cy * 0], 1)[:, None]) * [1, 1, 0]; G -= norma(v) * (quanto * m)[..., None]; return refaz(p)
