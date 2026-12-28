# -*- coding: utf-8 -*-
"""oribela.py  Oribela Narciso, pela arte de referencia do autor (M&M Artes/Oribela.png) e, da cintura para baixo, pela skin do video dela:
cabelo preto comprido e ondulado com franja em gancho, orelhas pontudas, sombra vermelha, camisa cinza de manga bufante ate o cotovelo, colete preto,
laco vermelho, faixa clara na cintura, calca preta e botas douradas."""
from roupa import *
import humor


OLHOS = dict(x=32.5, z=0.0, meia=19.8, cima=7.8, baixo=5.6, tomba=2.6, cai=0.8, r=8.3, rp=3.2, olhar=(0.0, 0.0), sombra="5e2b31", sombra_a=0.85, dobra_h=5.2, asa=4.6, agua="a3282d", agua_a=0.9, olheira="b88f99", olheira_a=0.45, iris="7a1f24", iris2="c93c3c", anel="26090c", umido=0.0)
SOBR = dict(cor="1b171e", x0=16, x1=52, z=21.5, arco=4.2, tomba=0.6, larg=(0.9, 1.4, 1.1, 0.2))
BOCA = dict(z=-56.5, meia=17.6, sorri=0.5, linha="431418", labio="93454b", labio_a=0.75, cima=3.2, baixo=4.8, sombra="b89aa4", torto=0.4, canto=1.0, aberta=0.0, arco=0.8)


def cabeca_oribela(b):
    cab = b.cab = Cabeca(b, esc=1.09, larg=0.99, comp=0.88, mand=-5.0, afina=0.17, nariz=15, ponte=4.0, maca=2.8, bochecha=-0.5, queixo=0.0, labio=2.6, sobr=1.2, orbita=5.0, pesc=0.72, topo=0.95, desce=9); C = cab.F["comp"]; pl = pele("efe3e4", "b08c9c", "fcf5f4"); t = Tinta()
    bo = {**BOCA, "z": BOCA["z"] * C}
    def tela(t):
        nariz(t, z=-35 * C, asa=7.4, sombra="b79aa2", linha="5a3238", rosa="d79a9e", forca=0.9)
        for x, z in ((26, 9.8), (28.5, 10.6), (-38, 9.6), (-35.5, 10.8)): t.mancha((x, z), (1.0, 0.7), "fff0ee", 0.75)
    pinta = lambda t: pinta_rosto(cab, pl, t, vermelho=((36, -16, 21, 7, 0.36), (0, -33, 13, 7, 0.28), (0, -84, 11, 6, 0.18)), franja=0.60)
    tela(t); boca(t, **bo); olhos(t, **OLHOS); sobrancelhas(t, **SOBR); b.poe(cab.peca(pinta(t))); b.humor = lambda: b.humores(humor.camadas(tela, OLHOS, SOBR, bo, pinta), -27.0 * C, humor.lagrima(C))
    for l in "ED": b.poe(orelha(b, cab, l, comp=68, larg=15, el=30, az=26, pintor=pinta_orelha(pl), base=(-3, 4, -8)))
    return cab, pl


def cabelo_oribela(b, pano):
    cab = b.cab; pc = pinta_cabelo("2b2732", "474254", "16131b", "6e6680", "0a080c"); g = np.random.default_rng(11); k = [0]
    def M(pts, larg, **kw): k[0] += 1; return mecha(b, pts, larg, pc, sem=k[0], **kw)
    calota(b, pc, [(0, 42), (30, 40), (55, 26), (75, 6), (95, -2), (120, -20), (150, -34), (180, -38), (210, -34), (240, -20), (265, -2), (285, 6), (305, 26), (330, 40)], (13, 14, 13, 10, 3))
    # costas: tres camadas compridas, largas e onduladas
    for cam, (h, z1, passo_, l0) in enumerate(((7, -500, 21, 62), (12, -450, 25, 60), (17, -370, 29, 54))):
        for az in np.arange(110 + cam * 8, 252 - cam * 5, passo_):
            a = math.radians(az); sx = math.sin(a); f = g.uniform(-1, 1); fa = g.uniform(0, TAU); on = 17 + 6 * f; R = 90 + h * 0.6; z2 = z1 + g.uniform(-60, 45); w = lambda q: on * math.sin(fa + q)
            M([("c", az * 0.35 + 117, 85, h + 1), ("c", az, 60, h + 3), ("c", az, 24, h + 5), ("c", az, -6, h + 7), (sx * R + w(0) * 0.4, 72 + h, -105), (sx * R * 1.08 + w(1.7), 80 + h, -190), (sx * R * 1.14 + w(3.4), 86 + h, -285), (sx * R * 1.08 + w(5.1), 84 + h, (z2 - 285) / 2 - 15), (sx * R * 1.06 + w(6.8), 84 + h, z2), (sx * R * 0.95 + w(6.8) + 38 * np.sign(sx + 0.01) * (0.4 + abs(f)), 94 + h, z2 - 16)], l0 + 7 * f, pano=pano, giro=(0, 6 * f, -10 * f, 12 * f, 24 * f), perfil=(0.4, 0.8, 1.0, 1.0, 0.95, 0.72, 0.04), extra=dict(solto=True))
    for s_ in (1, -1):      # lados: caem para a frente do ombro, com a orelha furando
        A = lambda az: az if s_ > 0 else 360 - az; X = lambda x: s_ * x
        M([("c", A(26), 82, 10), ("c", A(96), 58, 13), ("c", A(104), 24, 14), (X(96), 26, -42), (X(114), 20, -104), (X(97), 0, -174), (X(122), -34, -244), (X(94), -58, -316), (X(118), -66, -380), (X(100), -74, -424), (X(126), -80, -410)], 58, pano=pano, giro=(0, 0, -8 * s_, 10 * s_, -8 * s_))
        M([("c", A(18), 83, 15), ("c", A(62), 60, 17), ("c", A(76), 34, 16), (X(89), -6, -20), (X(103), -10, -78), (X(83), -24, -140), (X(108), -50, -205), (X(77), -82, -272), (X(102), -90, -336), (X(70), -90, -386), (X(44), -94, -388)], 46, pano=pano, giro=(0, 0, 8 * s_, -10 * s_, 16 * s_))
        M([("c", A(20), 79, 12), ("c", A(52), 54, 14), ("c", A(62), 28, 13), (X(80), -40, -8), (X(82), -40, -56), (X(70), -42, -102), (X(80), -50, -150), (X(66), -66, -198), (X(78), -80, -238), (X(96), -84, -240)], 30, pano=pano, giro=(0, 0, 0, 12 * s_, 20 * s_))
    # franja da arte: massas largas que se abrem no risco e fecham em gancho
    G5 = (0.55, 0.95, 1.0, 0.86, 0.62, 0.36, 0.03)
    M([("c", 342, 78, 12), ("c", 318, 56, 15), ("c", 311, 34, 15), (-67, -82, 18), (-71, -82, -8), (-65, -88, -30), (-49, -97, -41), (-33, -103, -36)], 50, perfil=G5)
    M([("c", 356, 81, 14), ("c", 346, 62, 18), ("c", 339, 46, 18), (-26, -101, 50), (-14, -108, 34), (-15, -110, 19), (-27, -108, 11), (-42, -103, 16)], 50, perfil=G5)
    M([("c", 14, 80, 13), ("c", 26, 58, 17), ("c", 35, 36, 17), (56, -91, 32), (67, -90, 6), (65, -93, -16), (52, -100, -32), (33, -107, -31)], 50, perfil=G5)
    M([("c", 4, 82, 17), ("c", 6, 60, 21), ("c", 8, 42, 21), (8, -109, 36), (10, -115, 10), (5, -117, -12), (-7, -117, -26), (-24, -112, -23)], 38, perfil=G5)
    M([("c", 24, 76, 10), ("c", 44, 52, 13), ("c", 52, 30, 13), (75, -72, 8), (81, -68, -18), (77, -72, -42), (63, -84, -54), (49, -94, -48)], 36, perfil=G5)
    M([("c", 0, 84, 11), ("c", 356, 62, 14), ("c", 352, 46, 15), (-9, -104, 44), (-5, -110, 27), (3, -111, 15), (13, -109, 12)], 34, perfil=G5); M([("c", 18, 82, 11), ("c", 19, 60, 14), ("c", 20, 44, 15), (32, -100, 42), (36, -103, 25), (32, -106, 13), (22, -108, 9)], 32, perfil=G5)
    M([("c", 354, 88, 17), ("c", 350, 72, 24), ("c", 346, 57, 26), ("c", 338, 46, 22)], 18); M([("c", 6, 88, 17), ("c", 10, 72, 24), ("c", 15, 57, 26), ("c", 24, 46, 22)], 18)
    M([("c", 66, 66, 14), ("c", 80, 42, 18), (98, -4, 26), (110, -6, 10), (124, -8, 10), (130, -10, 24), (124, -10, 34)], 26, perfil=G5); M([("c", 98, 34, 13), (95, 18, -40), (100, 12, -88), (113, 6, -116), (131, 2, -114), (137, 0, -98), (131, -2, -88)], 28, perfil=G5)
    # pontas viradas para fora, como na arte: uma na altura da testa, de um lado, e uma volta grande no ombro, do outro
    M([("c", 308, 66, 15), ("c", 292, 46, 19), (-102, -22, 50), (-118, -28, 42), (-133, -30, 50), (-134, -31, 64)], 29, perfil=G5)
    M([("c", 88, 20, 15), (102, 10, -66), (113, 0, -134), (131, -10, -174), (154, -16, -174), (163, -18, -154), (155, -20, -140)], 38, perfil=G5)
    M([("c", 296, 60, 14), ("c", 282, 36, 17), (-98, -2, 18), (-112, -4, 6), (-125, -6, 12), (-128, -8, 24)], 16, perfil=G5); M([("c", 262, 28, 13), (-96, 20, -60), (-101, 14, -120), (-112, 6, -152), (-128, 2, -156), (-137, 0, -144)], 24, perfil=G5)


def oribela(lado=2048):
    b = Boneco("oribela"); b.lado = lado; J, k = b.J, b.k; correntes(b, J["pescoco"][2] - 0.005, J["pescoco"][2] - 0.43 * k); b.c.ganha([("lente", "raiz", (0, -0.62, 1.50), (0, -0.62, 1.55)), ("mira", "raiz", (0, -0.10, 1.50), (0, -0.10, 1.55))]); cab, pl = cabeca_oribela(b); zp, zt, zq = J["pescoco"][2], J["peito"][2], J["quadril"][2]; S = lambda l: 1 if l == "E" else -1; ax = lambda s_: (s_ * 0.135 * k, -0.02, 1.300 * k)
    # pele: colo, antebraco e mao
    pm = pele_corpo(pl, "dba0a6", [(J["antebraco_" + l], 0.045, 0.45) for l in "ED"] + [(J["%s%d_%s" % (d, i, l)], 0.012, 0.5) for l in "ED" for d in DED for i in (1, 2)] + [(J["mao_" + l], 0.022, 0.22) for l in "ED"]); un = couro("141217", "08070a", "2c2832", brilho_a=0.9)
    tronco(b, "colo", np.array([1.33, 1.36, 1.385, 1.405, 1.42, 1.435]) * k, lambda t, a: 0.0005 - 0.014 * float(passo(abs(math.degrees(a) - 180), 38, 62)), pm, 24, mat="0.62|0|0")
    for l in "ED": braco_nu(b, l, pm, 0.74, 0.93, mao=0.93); dedos(b, l, pm, 0.90, un, 0.0062, longo=1.08)
    # camisa cinza
    foc = [(ax(1), 9, 0.16, 0.8), (ax(-1), 9, 0.16, 0.8), ((0, -0.13, 1.02 * k), 12, 0.13, 0.55), ((0, 0.07, 1.02 * k), 12, 0.13, 0.5)]; cz = dict(base="3d3b46", sombra="201f27", luz="5b5966", linha="0c0b0f")
    zs = np.array([0.96, 1.02, 1.08, 1.14, 1.19, 1.235, 1.275, 1.31, 1.338, 1.362, 1.382, 1.399, 1.413, 1.426]) * k
    cam = tronco(b, "camisa", zs, curva([0, 0.6, 0.85, 1], [0.010, 0.009, 0.006, 0.0045]), pano(**cz, focos=foc, trama=0.03, borda=(0, 0)), 28, dobra_z=lambda t, a: -0.050 * math.exp(-((math.degrees(a) - 180) / 34) ** 2) * float(passo(t, 0.68, 1.0)))
    for l in "ED":      # manga bufante: franzida no ombro, cheia no meio, presa no cotovelo
        s_ = S(l); e, c = J["braco_" + l], J["antebraco_" + l]; d = norma(c - e); L = np.linalg.norm(c - e); fm = [(e + d * 0.01, 15, 0.13, 1.15, d), (e + d * L * 0.90, 17, 0.12, 1.45, d)]; ts = [-0.20, -0.08, 0.02, 0.12, 0.26, 0.42, 0.58, 0.72, 0.82, 0.88, 0.93]
        fo = curva(ts, [-0.034, -0.006, 0.012, 0.026, 0.040, 0.046, 0.047, 0.040, 0.026, 0.012, 0.004]); membro(b, "manga_" + l, l, "braco", ts, lambda t, a, fo=fo: fo(t) + 0.0035 * math.sin(a * 6 + t * 5) * math.exp(-((t - 0.5) / 0.42) ** 4), pano(**cz, focos=fm, trama=0.03, solta=0.45), 16, desce=lambda t, d=d: np.array([0, 0.003, -0.012]) * math.sin(max(0, min(1, t)) * PI), dens=1000)
        membro(b, "punho_" + l, l, "braco", [0.862, 0.866, 0.945, 0.949], curva([0.862, 0.866, 0.945, 0.949], [0.002, 0.0125, 0.0115, 0.002]), pano("35333d", "1c1b22", "545260", linha="0c0b0f", borda=(1, 1), bainha=0.004), 14, dens=1400)
    al = alvo(cam); ca = Casca(b, al, 0.955 * k, 1.412 * k)
    gola(b, "gola", zp + 0.010, 0.030, 0.0045, pano("45434e", "24232b", "64626f", linha="0c0b0f", borda=(0, 1), bainha=0.004), 19, 0.036, 0.032, 20, bico=26)
    # colete preto: decote fundo, aberto ate a barriga
    zv = 1.075 * k; zz = 1.404 * k; pr = dict(base="17161a", sombra="08070a", luz="302e37", linha="000000")
    def topo(d): d = abs(d); v = zv + (zz - zv) * min(1.0, (d / 33.0)) ** 0.82; ar = 1.268 * k; return float(min(v, zz) - (zz - ar) * math.exp(-((d - 92) / 25) ** 4))
    def baixo(d): d = abs(d); return 0.985 * k - 0.028 * math.exp(-((d - 13) / 10) ** 2) + 0.010 * float(passo(d, 60, 110))
    colete(b, ca, pano(**pr, focos=foc[:2], trama=0.02, borda=(1, 1), bainha=0.007, solta=0.25, luz_a=0.6), baixo, topo, 0.0095, (13, 44)); bt = couro("0d0c0f", "020203", "3a3742", brilho_a=0.9); botoes(b, al, [(0.0, z * k) for z in (1.300, 1.235, 1.170, 1.105)], 0.0066, bt)
    # calca, faixa clara, botas douradas
    ca_ = dict(base="1b1a20", sombra="0b0a0e", luz="33313c", linha="000000"); fp = [((s_ * 0.055, -0.08, 0.83 * k), 9, 0.13, 0.5) for s_ in (1, -1)] + [(J["canela_" + l] + [0, 0.03, 0], 9, 0.10, 0.6) for l in "ED"]
    tronco(b, "quadril", np.array([1.0, 0.96, 0.915, 0.87, 0.83, 0.800, 0.785]) * k, curva([0, 0.3, 0.6, 0.8, 1], [0.004, 0.0, -0.006, -0.010, -0.030]), pano(**ca_, focos=fp, trama=0.03), 24, tampa=(False, True))
    for l in "ED": membro(b, "calca_" + l, l, "perna", [-0.04, 0.08, 0.22, 0.40, 0.60, 0.80, 0.93, 1.0, 1.08, 1.20, 1.34], curva([-0.04, 0.08, 0.22, 1.0, 1.15, 1.34], [-0.018, -0.006, 0.006, 0.007, 0.004, -0.005]), pano(**ca_, focos=fp, trama=0.03), 14, masc=(b.c.wp[l] > 0.4), aperta=curva([0, 0.3, 1, 2], [0.90, 0.90, 0.95, 0.95]))
    al2 = alvo(*[p for p in b.pecas if p.nome in ("quadril", "camisa", "colete")]); cr = pano("d9d2c8", "8d8088", "f4efe8", linha="3a2e30", borda=(1, 1), bainha=0.006, focos=[((0.05 * k, -0.13, 0.975 * k), 12, 0.10, 0.9)], solta=0.5, luz_a=0.4)
    cinta(b, "faixa", al2, 0.978 * k, 0.050, 0.003, 0.0055, cr, 26, dz=lambda a: 0.010 * math.cos(2 * a) * -1); f0, n0 = na_frente(alvo(b.pecas[-1]), 0.062 * k, 0.974 * k, 0.004); laco(b, f0, cr, dict(quadril=0.5, coluna1=0.5), 0.030, 0.026, 0.115, 0.012, n0, tomba=-8, no=0.0085, abre=9)
    ou = couro("82612a", "35230e", "bd954a", "1a0f05", "ffe6a4", 0.65, "553c1a", 0.50, vinco=0.55); mr = couro("2a1c16", "120a08", "4a342a", "0a0504", brilho_a=0.25)
    for l in "ED":
        p = calcado(b, l, ou, 0.395 * k, 0.90, 0.016, 0.034, 0.0055, "0.40|0.22|0", 14, 1150, boca=0.009, tinta_sola=mr, ponta=0.55); a2 = alvo(p); an = gr(12)
        for z in (0.350, 0.255, 0.150):      # correias de couro com fivela
            K, Q = J["canela_" + l], J["pe_" + l]; o = K + (Q - K) * ((K[2] - z * k) / (K[2] - Q[2])); L_ = []
            for h, e_ in ((-0.007, 0.0), (-0.007, 0.0035), (0.007, 0.0035), (0.007, 0.0)): q, d, ok = por_fora(a2, o + Zu * h, Zu, -p.f, an); L_.append(q + d * e_)
            b.poe(Peca("correia", np.array(L_), b.c.pesos(np.array(L_), b.c.wp[l] > 0.4, chave="perna" + l), mr, "0.5|0|0", True, 1100, 40)); q, n = L_[1][3 if S(l) < 0 else 9], norma((L_[1][3 if S(l) < 0 else 9] - o) * [1, 1, 0]); bloco(b, "fivela", q + n * 0.002 + Zu * 0.007, (0.017, 0.004, 0.018), couro("8f8a84", "3a3638", "dcd6cc", brilho_a=0.8), None, np.array([np.cross(Zu, n), n, Zu]), np.repeat(np.repeat(b.c.pesos(q[None], b.c.wp[l] > 0.4, chave="perna" + l)[None], 2, 0), 4, 1), "0.3|0.6|0", chanfro=0)
    # laco vermelho e cabelo por cima de tudo
    q, n = na_frente(alvo(cam, *[p for p in b.pecas if p.nome == "colete"]), 0.0, 1.352 * k, 0.012); laco(b, q, pinta_laco("5e1012", "2c0608", "9a2224", "140203"), "peito", 0.082, 0.072, 0.150, 0.030, (0, -1.0, 0.12), tomba=-6, no=0.0145, abre=21, assim=0.06, sobre=alvo(cam, *[p for p in b.pecas if p.nome == "colete"]))
    cabelo_oribela(b, Pano(b, 14, [p for p in b.pecas if p.nome in ("camisa", "colete", "manga_E", "manga_D", "quadril")]))
    # a camera da arte, no lugar em que ela a segura
    b.anexos.update(olho_E=cab.m([32.5, -84, 0]), olho_D=cab.m([-32.5, -84, 0]), boca=cab.m([0, -92, -50])); ct = np.array([-0.020, cab.m([0, -92, 0])[1] - 0.066, cab.m([0, 0, -34])[2]]); b.anexos["camera"] = ct; n0 = len(b.pecas); pt = couro("141317", "050507", "33313a", brilho_a=0.5, vinco=0.15); mt = "0.38|0|0"; md = dict(mao_D=1.0)
    bloco(b, "camera", ct, (0.112, 0.040, 0.060), pt, md, chanfro=0.005, mat=mt, dens=1800); bloco(b, "camera", ct + [0.030, 0.002, 0.034], (0.026, 0.020, 0.010), pt, md, chanfro=0.002, mat=mt); torno(b, "camera", [(0.0, 0.020), (0.024, 0.020), (0.025, 0.030), (0.0225, 0.036), (0.0195, 0.036), (0.0185, 0.030)], ct + [-0.012, 0, 0], (0, -1.0, 0), couro("1b1a20", "070709", "4a4854", brilho_a=0.7, vinco=0.1), md, nc=16, mat=mt, dens=2200)
    def vd(c): r_ = np.linalg.norm((c.P - (ct + [-0.012, 0, 0])) * [1, 0, 1], axis=-1) / 0.0185; q = mist(rgb("a9adc4"), rgb("5a5e78"), passo(r_, 0.35, 0.85)); q = mist(q, rgb("15151c"), passo(r_, 0.80, 0.98)); return mist(q, rgb("f4f6ff"), np.exp(-(((c.P[..., 0] - ct[0] + 0.018) / 0.004) ** 2 + ((c.P[..., 2] - ct[2] - 0.006) / 0.003) ** 2)) * 0.9)
    torno(b, "camera", [(0.0195, 0.029), (0.012, 0.0325), (0.0, 0.034)], ct + [-0.012, 0, 0], (0, -1.0, 0), vd, md, nc=16, mat="0.12|0|0", dens=3000); torno(b, "camera", [(0.003, 0.019), (0.003, 0.0215), (0, 0.022)], ct + [0.040, 0, 0.017], (0, -1.0, 0), liso_("c01818", "701010", "ff5040"), md, nc=8, mat=mt)
    for p in b.pecas[n0:]: p.extra["objeto"] = "camera_mao"; p.sombra = False
    return b


