# -*- coding: utf-8 -*-
"""elenco_turma.py  A turma 7B: Bento, Clara, Helena, Damiao e Icaro. So aparecem na foto da parede e nas sombras das portas; mesmo assim, cinco criancas de verdade."""
from vestir import *
BR = dict(base="efeae0", sombra="9c97a0", luz="fffdf8", linha="4a4650"); AZ = dict(base="2f3d5e", sombra="141b2e", luz="566a94", linha="070a14"); VM = dict(base="8c2430", sombra="44101a", luz="c45a60", linha="1c0408")
CRI = dict(esc=1.0, crianca=1.0, homem=0.0, larg=1.07, comp=0.80, mand=-2.0, afina=0.05, bochecha=4.5, nariz=10.5, ponte=2.2, arrebita=2.5, labio=2.6, queixo=0.0, maca=1.2, sobr=0.6, orbita=3.8, pesc=0.72, topo=0.97, desce=-27, olho_x=31.5, testa=2.0)
OL = dict(x=31.5, meia=16.8, cima=8.0, baixo=5.4, tomba=0.4, cai=0.2, r=8.0, rp=3.5, branco="f4efe8", veia="d0a8a4", sombra="a8705e", sombra_a=0.28, dobra="6a3e34", dobra_h=4.0, asa=1.2, fios=2, fios_b=0, grosso=0.75, agua="c47a70", agua_a=0.6, olheira="c89a90", olheira_a=0.3, cilio="24140f", brilho=1.4)


def crianca(i, F, tons, tela, rosa="e08478", orelha_=None, extra=None): b = Boneco("aluno_%d" % i); cab, pl = cara(b, {**CRI, **F}, tons, tela, ((40, -19, 16, 11, 0.60), (0, -29, 10, 6, 0.35)), rosa, 0.45, extra=extra, orelhas=dict(comp=48, larg=14, dentro="c87e6e", linha="6a3a30", base=(-1.5, 12, -24), **(orelha_ or {}))); return b, cab, pl
def nariz_(t, C, **k): return nariz(t, z=-29 * C / 0.80, asa=6.6, sombra="c89a88", linha="8a5044", rosa="ec9a88", forca=0.55, narina=0.5, **k)


def uniforme(b, pl, menina, meia_alt=1.30, colete_=True, gravata=0.0, solta=False, rosa="d08a78", mochila_=None):
    """camisa branca, colete azul com o 7B, bermuda ou saia de prega, meia tres quartos, sapato preto"""
    J, k = b.J, b.k; zp = J["pescoco"][2]; kz = zp / 1.412; pm = pele_corpo(pl, rosa, [(J["antebraco_" + l], 0.04, 0.4) for l in "ED"] + [(J["canela_" + l] + [0, -0.03, 0], 0.045, 0.55) for l in "ED"] + [(J["%s%d_%s" % (d, i, l)], 0.010, 0.4) for l in "ED" for d in DED for i in (1, 2)], "7a4a40"); colo(b, pm, kz)
    cam = camisa_(b, pano(**BR, solta=0.45, focos=[((s_ * 0.15 * k, -0.02, 1.285 * kz), 9, 0.13, 0.6) for s_ in (1, -1)], extra=lambda c, cor: mist(cor, rgb("8a8690"), np.exp(-((np.abs(c.P[..., 0]) - 0.010) / 0.0010) ** 2) * (c.N[..., 1] < 0) * 0.5)), z0=0.90 if solta else (1.004 if menina else 0.96), abre=0.030, larg=26, folga=0.011, kz=kz)
    if menina: sa = saia(b, "saia", zn(b, np.array([1.03, 0.98, 0.92, 0.84, 0.74, 0.665])), curva([0, 0.15, 0.4, 1], [0.012, 0.022, 0.045, 0.105]), pano(**AZ, solta=0.25, borda=(0, 1), bainha=0.010, extra=lambda c, cor: mist(mist(cor, rgb("0a0f1c"), passo(np.sin(c.u * TAU * 18 + 0.6), 0.45, 1.0) * passo(c.v, 0.05, 0.25) * 0.75), rgb("c8ccd8"), np.exp(-(((1 - c.v) * c.peca.lv - 0.026) / 0.0022) ** 2) * 0.85)), 54, prega=18, amp=0.012, dens=800); baixo = sa
    else: calca_(b, pano(**AZ, solta=0.5, borda=(0, 1), bainha=0.012, focos=[((0, -0.1, J["coxa_E"][2] + 0.02), 12, 0.14, 0.9)]), 1.0, 0.012, 0.022, 0.78, z1=1.0); baixo = b.pecas[-3]
    if not solta and (menina or not colete_): cinta(b, "cos", alvo(cam, baixo), float(zn(b, 1.018)), 0.026, 0.002, 0.004, couro("2a1c16", "120a08", "4c382c") if not menina else pano(**AZ, borda=(1, 1), bainha=0.004), 24)
    if colete_:
        ca = Casca(b, alvo(cam, baixo), 0.93 * kz, 1.405 * kz); zz = 1.398 * kz
        def topo(d): d = abs(d); v = 1.185 * kz + (zz - 1.185 * kz) * min(1.0, d / 32.0) ** 0.8; return float(v - (zz - 1.235 * kz) * math.exp(-((d - 92) / 30) ** 4))
        cr = J["peito"] * [0, 0, 1] + [0.058 * k, -0.10, -0.028 * k]; em = carimbo(letras("7B", 90), cr, 0.022, "f0e4c0")
        def escudo(c, cor): x, z = c.P[..., 0] - cr[0], c.P[..., 2] - cr[2]; fr = c.N[..., 1] < -0.1; y = np.maximum(np.abs(x) - 0.018 * (1 - np.clip(-z / 0.03, 0, 1) ** 2 * 0.7), np.abs(z) - 0.021); cor = mist(cor, rgb("d8b04a"), (y < 0.0022) * fr); cor = mist(cor, rgb("8c2430"), (y < 0) * fr); return em(c, cor)
        colete(b, ca, pano(**AZ, solta=0.35, borda=(1, 1), bainha=0.007, trama=0.06, trama_e=900, extra=junta(nervura(0.0058, 0.28), escudo, lambda c, cor: mist(cor, rgb("d8d4cc"), np.exp(-(((1 - c.v) * c.peca.lv - 0.010) / 0.0018) ** 2) * 0.85))), lambda d: 0.985 * kz, topo, 0.007, (12, 40), mat="0.9|0|0", abre=0.0)
    for l in "ED":
        d = norma(J["antebraco_" + l] - J["braco_" + l]); manga(b, l, pano(**BR, solta=0.5, borda=(0, 1), bainha=0.010, focos=[(J["braco_" + l], 10, 0.09, 0.8, d)]), 0.70, 0.013, 0.021, ombro=0.013, prega=0.0018); braco_nu(b, l, pm, 0.48, 0.97, mao=0.95); dedos(b, l, pm, 0.98, liso_("f0c4b4", "b07a6c", "ffe4d8") if tuple(rgb("808080")) else None, 0.0005, no=1.0, ponta=0.74); perna_nua(b, l, pm, 0.40 if menina else 0.62, meia_alt + 0.05, 0.97, some=True)
        me = pano(**BR, solta=0.3, borda=(1, 0), bainha=0.018, extra=junta(nervura(0.0050, 0.25), lambda c, cor: mist(cor, rgb("2f3d5e"), (np.exp(-((c.v * c.peca.lv - 0.030) / 0.0050) ** 4) + np.exp(-((c.v * c.peca.lv - 0.046) / 0.0032) ** 4)) * 0.9))); ts = [meia_alt - 0.012, meia_alt, meia_alt + 0.06, 1.5, 1.7, 1.88, 1.98]; membro(b, "meia_" + l, l, "perna", ts, curva([meia_alt - 0.012, meia_alt, meia_alt + 0.06, 2], [-0.004, 0.0055, 0.0040, 0.0025]), me, 12, "0.9|0|0", 1000, masc=b.c.wp[l] > 0.4, aperta=0.99); calcado(b, l, couro("1c1a1c", "080708", "4e4a52", brilho_a=0.9, vinco=0.15), 0.066 * k, 1.06, 0.010, 0.012, 0.005, "0.2|0|0", boca=0.004, redondo=1.12, tinta_sola=liso_("0e0c0d"))
    gola(b, "gola", zp - 0.002, 0.020 * k, 0.005, pano(**BR, borda=(0, 1), bainha=0.004), 9, 0.024 * k, 0.030 * k, 20, bico=26, cai=0.006, vira=0.010 * k); ve = alvo(cam, *[p for p in b.pecas if p.nome == "colete"]); q, n = na_frente(ve, 0.0, zp - 0.030 * k, 0.008)
    if menina: laco(b, q + [0, -0.004, 0.004], pinta_laco("9a2834", "4c0e18", "d8686e", "20040a"), "peito", 0.044 * k, 0.034 * k, 0.052 * k, 0.016, no=0.009, abre=18, sobre=ve)
    else:
        zs = np.linspace(zp - 0.030 * k, 1.17 * kz if colete_ else 1.06 * kz, 7); wd = np.interp(np.arange(7), [0, 1, 5, 6], [0.011, 0.012, 0.022, 0.020]) * k; pg = pano(**VM, solta=0.3, extra=listras("e0c890", 0.024, 0.16, 0.85, "d")); L = [[na_frente(cam and alvo(cam), x * w + gravata * k * i / 6, z, 0.007 + 0.002 * (x == 0))[0] for x in (-1, 0, 1)] for i, (z, w) in enumerate(zip(zs, wd))]; lamina(b, "gravata", L, pg, masc=b.c.m_tronco, chave="tronco"); bloco(b, "no_gravata", q + [0, -0.003, 0.003], (0.026 * k, 0.015, 0.022 * k), pg, "peito", chanfro=0.005)
    if mochila_: cb = Casca(b, alvo(ve, cam), 0.95 * kz, 1.40 * kz); mochila(b, ve, cb, mochila_, couro("4a3222", "21140c", "70503a"), None, (0.225, 0.095, 0.27), -0.02)
    return pm


def aluno_1():
    """Bento: risca do lado, oculos, tudo no lugar"""
    def tela(t, C, cab): nariz_(t, C); boca(t, z=-45 * C / 0.80, meia=12.5, sorri=1.4, linha="6a3028", labio="c0786c", cima=2.2, baixo=3.4, labio_a=0.6, sombra="c89a88", brilho=0.4); olhos(t, **{**OL, "cima": 7.2}, iris="4a2e1c", iris2="8c5c34", anel="1c100a"); sobrancelhas(t, "35241b", 13, 49, 19, 3.6, 0.8, (2.2, 2.6, 1.8, 0.2), fios=30)
    b, cab, pl = crianca(1, dict(larg=1.04, comp=0.83, homem=0.12), ("ecc9b0", "ab7c68", "fde4d0"), tela); uniforme(b, pl, False, mochila_=("6a4a34", "33211a", "9a7454")); pc = pinta_cabelo("3a281e", "6a4c3a", "1b110c", "a07e66", "0c0705"); H = Cabelo(b, pc, None, 101); lin = [(0, 42), (25, 40), (48, 28), (66, 14), (80, 4), (100, -6), (130, -20), (160, -30), (180, -32), (200, -30), (230, -20), (260, -6), (280, 4), (294, 14), (312, 28), (335, 40)]; calota(b, pc, lin, (10, 11, 11, 9, 3))
    H.filas(dict(el=68, az=(84, 276), n=13, comp=60, h=11, lift=5, larg=34, jit=0.25), dict(el=34, az=(84, 276), n=14, comp=48, h=9, lift=5, larg=30, jit=0.25))
    for e0, h, larg in ((82, 15, 40), (74, 16, 38), (64, 16, 36), (55, 14, 32), (47, 11, 26)): H.m([("c", 34, e0 - 4, h - 5), ("c", 8, e0 + 3, h + 3), ("c", 336, e0 - 6, h + 3), ("c", 312, e0 - 22, h), ("c", 292, e0 - 40, h - 3), ("c", 280, max(4, e0 - 56), h - 7)], larg, perfil=(0.4, 0.95, 1, 0.9, 0.6, 0.06), esp=0.18)
    for e0, h in ((76, 14), (60, 13), (46, 11)): H.m([("c", 36, e0 - 2, h - 5), ("c", 52, e0 - 8, h + 1), ("c", 72, e0 - 24, h), ("c", 86, max(2, e0 - 44), h - 6)], 32, perfil=(0.4, 1, 0.9, 0.06), esp=0.18)
    H.m([("c", 172, 78, 12), (4, 34, 142), (-4, 44, 156)], 13, perfil=(0.7, 0.9, 0.05)); oculos(b, 20.5, 1.7, "2c2420", 0.1, None, y=9.5, z=-1, ponte_z=1); return b


def aluno_2():
    """Clara: duas trancas, sardas e um dente a menos"""
    def tela(t, C, cab):
        nariz_(t, C); z = -45 * C / 0.80; boca(t, z=z, meia=17, sorri=5.0, linha="7a342c", labio="d08478", cima=2.0, baixo=3.2, labio_a=0.6, sombra="d0a090", aberta=5.0, brilho=0.0, dentro="5a1c20"); t.forma([(1.0, z + 3), (4.6, z + 3), (4.4, z - 3.4), (1.2, z - 3.4)], "4a161a", 1.0, 0.25, False)
        olhos(t, **{**OL, "cima": 7.6}, iris="3f6e58", iris2="8cbc94", anel="14281e"); sobrancelhas(t, "9a6a34", 14, 48, 20, 5.0, 1.0, (1.6, 2.0, 1.4, 0.2), fios=20); sardas("c0764e", 54, 6, -15, 0.6, 46, 11)(t)
    b, cab, pl = crianca(2, dict(larg=1.09, comp=0.78, bochecha=5.5), ("f4d6c4", "bc8c7a", "fff0e4"), tela, "f08c7e"); uniforme(b, pl, True); pc = pinta_cabelo("b07c3e", "dcaa66", "6c4820", "fadc9c", "38220c"); H = Cabelo(b, pc, Pano(b, 12, [p for p in b.pecas if p.nome in ("camisa", "colete")]), 102); lin = [(0, 43), (28, 41), (52, 28), (72, 12), (92, 0), (120, -16), (150, -26), (180, -30), (210, -26), (240, -16), (268, 0), (288, 12), (308, 28), (332, 41)]; calota(b, pc, lin, (8, 9, 9, 7, 2.5)); la = np.array(lin)
    for s_ in (1, -1):
        A = lambda x: x if s_ > 0 else 360 - x
        for e0, e1, e2 in ((44, 34, 6), (54, 42, 10), (65, 52, 16), (76, 62, 22), (86, 70, 28)): H.m([("c", A(3), e0, 7), ("c", A(34), e1 + 4, 11), ("c", A(72), (e1 + e2) / 2 + 2, 11), ("c", A(100), e2 - 6, 10), ("c", A(112), -14, 9)], 34, perfil=(0.5, 1, 1, 0.9, 0.55), esp=0.17, pano=None)
        for a, e in ((172, 34), (158, 10), (166, -14)): H.m([("c", A(178), e + 14, 8), ("c", A(a - 14), e, 10), ("c", A(128), -12, 9), ("c", A(114), -15, 9)], 32, perfil=(0.5, 1, 0.9, 0.55), esp=0.17, pano=None)
        H.trancinha([("c", A(112), -14, 10), (s_ * 90, 20, -52), (s_ * 92, 2, -96), (s_ * 84, -22, -138), (s_ * 78, -40, -176)], 31, 8); p = b.cab.m([s_ * 86, 18, -34]); laco(b, p, pinta_laco("9a2834", "4c0e18", "d8686e", "20040a"), "cabeca", 0.026, 0.020, 0.0, 0.010, frente=(s_ * 0.75, -0.65, 0), no=0.005, caudas=False)
    for x, z1 in ((-30, 22), (-14, 18), (4, 20), (22, 19), (36, 24)): H.m([("c", x * 0.6 + 2, 46, 6), (x * 0.92, -99 + abs(x) * 0.12, 40), (x * 1.05 + 3, -97 + abs(x) * 0.16, z1)], 19, perfil=(0.6, 1, 0.8, 0.06), pano=None)
    return b


def aluno_3():
    """Helena: cabelo comprido, franja reta, laco branco"""
    def tela(t, C, cab): nariz_(t, C); boca(t, z=-45 * C / 0.80, meia=10.5, sorri=0.4, linha="6a2c2c", labio="c87a78", cima=2.6, baixo=3.6, labio_a=0.75, sombra="c89c92", brilho=0.6); olhos(t, **{**OL, "cima": 7.4, "tomba": 1.4, "cai": 0.6, "fios": 3, "asa": 2.0}, iris="3a241c", iris2="6e4632", anel="140b08"); sobrancelhas(t, "2a1c18", 14, 49, 20.5, 3.0, 0.4, (1.4, 1.9, 1.3, 0.2))
    b, cab, pl = crianca(3, dict(larg=1.02, comp=0.82, bochecha=3.5), ("f0d4c4", "b28a80", "fff0e6"), tela, "e8908a"); uniforme(b, pl, True); pc = pinta_cabelo("26201f", "4c4242", "110d0d", "8a7e80", "070505"); H = Cabelo(b, pc, Pano(b, 14, [p for p in b.pecas if p.nome in ("camisa", "colete", "manga_E", "manga_D")]), 103); g = H.g; lin = [(0, 44), (28, 42), (52, 28), (72, 10), (92, -4), (120, -20), (150, -30), (180, -34), (210, -30), (240, -20), (268, -4), (288, 10), (308, 28), (332, 42)]; calota(b, pc, lin, (12, 13, 12, 9, 3))
    for cam_, (h, z1, st) in enumerate(((9, -196, 19), (14, -178, 22))):
        for az_ in np.arange(98 + cam_ * 8, 264 - cam_ * 6, st): a = math.radians(az_); sx = math.sin(a); f = g.uniform(-1, 1); H.m([("c", az_ * 0.35 + 117, 84, h + 2), ("c", az_, 54, h + 4), ("c", az_, 16, h + 5), ("c", az_, -16, h + 5), (sx * (84 + h * 0.5), 60 + h, -96), (sx * (88 + h * 0.5), 64 + h, (z1 - 96) / 2), (sx * (86 + h * 0.5), 62 + h, z1 + 8 * f)], 50 + 4 * f, perfil=(0.45, 0.95, 1, 1, 1, 0.95, 0.72), esp=0.13)
    for s_ in (1, -1): A = lambda x: x if s_ > 0 else 360 - x; H.m([("c", A(22), 82, 12), ("c", A(76), 54, 14), ("c", A(88), 22, 13), (s_ * 85, -6, -40), (s_ * 88, -14, -92), (s_ * 80, -26, -140), (s_ * 76, -32, -170)], 40, perfil=(0.45, 0.95, 1, 1, 1, 0.9, 0.65), esp=0.14)
    for i, az_ in enumerate(np.linspace(-46, 46, 9)): x = 62 * math.sin(math.radians(az_)); H.m([("c", az_ * 0.55, 80, 13), ("c", az_ * 0.8, 58, 17), ("c", az_ * 0.95, 40, 14), (x * 1.08, -104 + abs(x) * 0.30, 26), (x * 1.10, -101 + abs(x) * 0.32, 13)], 25, perfil=(0.5, 0.95, 1, 1, 0.92), esp=0.16, pano=None)
    p = b.cab.m(b.cab.cranio(48, 62, 20)); laco(b, p, pinta_laco("eae4d8", "9a9298", "ffffff", "4a444c"), "cabeca", 0.046, 0.036, 0.0, 0.016, frente=(0.45, -0.80, 0.42), no=0.009, caudas=False, tomba=-14); return b


def aluno_4():
    """Damiao: o maior sorriso da foto"""
    def tela(t, C, cab): nariz(t, z=-30 * C / 0.80, asa=9.0, sombra="5a3424", linha="2e160e", rosa="a0604a", luz="d09a74", forca=0.7, narina=0.6); boca(t, z=-46 * C / 0.80, meia=21, sorri=5.4, linha="34140e", labio="a05c4e", cima=3.0, baixo=4.6, labio_a=0.8, sombra="5a3424", aberta=6.5, brilho=0.0, dentes="fbf6ea"); olhos(t, **{**OL, "cima": 7.4, "baixo": 4.6, "sombra": "4a281c", "dobra": "2c140c", "olheira": "5a3426", "agua": "8a4a3e", "cilio": "120806"}, iris="3a1e10", iris2="6e4022", anel="140804"); sobrancelhas(t, "150d0a", 13, 50, 20.5, 5.4, 1.0, (2.6, 3.0, 2.0, 0.3), fios=36)
    b, cab, pl = crianca(4, dict(larg=1.05, comp=0.83, homem=0.12, nariz=12, asa=2.0, labio=3.4), ("8e5a40", "472820", "b98260"), tela, "b06048", dict(az=40)); uniforme(b, pl, False, rosa="a0604a"); pc = pinta_tufo("1f1512", "4e3a2e", "0d0706", "050302"); H = Cabelo(b, pc, None, 104); lin = [(0, 43), (26, 42), (44, 34), (58, 26), (80, 18), (110, 2), (150, -14), (180, -20), (210, -14), (250, 2), (280, 18), (302, 26), (316, 34), (334, 42)]; p = calota(b, pc, lin, (24, 25, 23, 18, 11, 2), n=36, rows=12); G = p.G; q = b.cab.mm(G); o = np.array([0, 6, 14.0]); d = norma(q - o); a_ = passo(np.linalg.norm(q - o, axis=2), 94, 106)[..., None]; G += d * (ruido(q * 0.075, 3) * 4.6 + ruido(q * 0.17, 4) * 2.4)[..., None] * a_ * b.cab.e; p.lisa = 32; refaz(p); return b


def aluno_5():
    """Icaro: cabelo que nao obedece, camisa para fora, curativo no nariz e no joelho"""
    def tela(t, C, cab):
        nariz_(t, C); boca(t, z=-45 * C / 0.80, meia=15, sorri=2.6, linha="6a3028", labio="c0786c", cima=2.0, baixo=3.2, labio_a=0.6, sombra="c89a88", brilho=0.4, torto=1.6); olhos(t, **{**OL, "cima": 7.8}, iris="3e5a78", iris2="84aaca", anel="14202e"); sobrancelhas(t, "5a3a24", 13, 49, 20, 4.6, -0.6, (2.4, 2.8, 1.8, 0.2), fios=34, e_dz=2.0)
        cu = [(-13, -13), (12, -9), (13, -17), (-12, -21)]; t.forma(cu, "8a5a40", 0.8, 0.35, False); t.forma([(x * 0.95, z * 0.97 - 0.3) for x, z in cu], "dcb490", 1.0, 0.1, False); t.forma([(-3.5, -12.6), (3.6, -11.4), (4.2, -18.4), (-3.0, -19.6)], "f0dcc0", 0.95, 0.1, False); t.mancha((36, 24), (6, 3), "8a4a40", 0.55)
    b, cab, pl = crianca(5, dict(larg=1.08, comp=0.79, homem=0.08), ("ecc8ae", "aa7a64", "fde2ce"), tela, orelha_=dict(az=42)); pm = uniforme(b, pl, False, colete_=False, gravata=0.030, solta=True); J = b.J
    q = J["canela_D"] + [0, -0.062 * b.k, 0.006]; bloco(b, "curativo", q, (0.040, 0.004, 0.014), liso_("dcb490", "9a7450", "f4dcc0"), "canela_D", mat="0.85|0|0"); bloco(b, "curativo", q + [0, -0.0008, 0], (0.014, 0.004, 0.040), liso_("dcb490", "9a7450", "f4dcc0"), "canela_D", mat="0.85|0|0")
    pc = pinta_cabelo("6e4a2c", "a47a4e", "3c2614", "d8b080", "1c1008"); H = Cabelo(b, pc, None, 105); g = H.g; lin = [(0, 42), (25, 40), (48, 28), (66, 14), (80, 4), (100, -8), (130, -22), (160, -30), (180, -32), (200, -30), (230, -22), (260, -8), (280, 4), (294, 14), (312, 28), (335, 40)]; calota(b, pc, lin, (13, 14, 13, 10, 3.5))
    H.filas(dict(el=80, az=(0, 360), n=9, comp=46, h=14, lift=20, larg=36, daz=16, jit=0.8, onda=14), dict(el=48, az=(56, 304), n=13, comp=46, h=12, lift=20, larg=34, daz=12, jit=0.8, onda=12), dict(el=18, az=(82, 278), n=13, comp=42, h=9, lift=16, larg=30, daz=10, jit=0.8, onda=12))
    for a0, x1, z1, x2, z2 in ((26, 40, 40, 50, 24), (12, 18, 42, 26, 20), (354, -8, 42, -2, 16), (338, -26, 42, -34, 22), (322, -44, 38, -56, 26), (4, 4, 52, 12, 34)): H.m([("c", a0 * 0.8 if a0 < 180 else 360 - (360 - a0) * 0.8, 74, 14), ("c", a0, 52, 19), (x1, -106 + abs(x1) * 0.25, z1), (x2, -104 + abs(x2) * 0.30, z2)], 27, perfil=(0.5, 1, 0.9, 0.05), esp=0.2)
    [H.m([("c", a, e, 12), ("c", a + 6, e + 4, 26), ("c", a + 16, e + 10, 42)], 18, perfil=(0.8, 0.9, 0.05)) for a, e in ((170, 74), (205, 66), (140, 60), (60, 70))]; return b
