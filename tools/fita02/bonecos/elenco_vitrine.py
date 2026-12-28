# -*- coding: utf-8 -*-
"""elenco_vitrine.py  Os manequins do cenario, parados e sem esqueleto: f02_uni_* veste a MESMA receita da criatura (o terno do Rasurado e identico ao dos manequins em volta dele) e f02_maneq_1..4 sao os civis das vitrines.
A pele vira gesso, o rosto some e a plaquinha esta sempre riscada."""
from vestir import *
import elenco_monstros as M
SOME = ("mecha", "barba", "risco", "lente", "aro", "ponte", "elastico", "haste", "coque", "fita_coque", "lapis", "ponta", "giz", "unha", "orelha", "fone", "fio_fone", "jugular", "espelho_corda", "haste_corda", "chave_corda", "coroa", "pedra", "craca", "martelo", "cabo", "lampiao", "grade", "alca_l", "vidro_lampiao", "chama", "plaquinha", "perola")


def cabeca_lisa(b, F):
    """mesmo cranio e mesmo pescoco (para o chapeu e a gola servirem), feicoes quase apagadas"""
    G = {k: v for k, v in F.items() if k in ("esc", "homem", "larg", "comp", "mand", "pesc", "topo", "desce", "cume", "base_p", "recuo", "crianca")}; b.cab = Cabeca(b, **{**G, **dict(nariz=9, ponte=3.0, orbita=4.0, labio=0.6, maca=2.0, sobr=1.6, queixo=1.0, suave=0.6)}); b.cab.tinta = Tinta(); g_ = M.pinta_gesso(b); p = b.cab.peca(g_); p.mat = "0.30|0|0"; b.poe(p); b.anexos.update(olho_E=b.cab.m([32, -84, 0])); return b.cab, g_


def pedestal(b):
    ba = couro("8a8c8e", "36383a", "e0e2e4", brilho_a=0.7, vinco=0.15); torno(b, "base", [(0.0, 0.0), (0.185, 0.0), (0.187, 0.008), (0.174, 0.018), (0.0, 0.0205)], (0, 0, 0), (0, 0, 1.0), ba, "raiz", nc=22, mat="0.28|0.75|0"); tubo(b, "base", [(0, 0.10, 0.012), (0, 0.10, 0.44)], 0.0085, ba, osso="raiz", nc=6, n=2, suave=False, mat="0.28|0.75|0")


def uniforme_(nome, x=0.095, z=1.235, some=(), gesso=("torso", "colo", "braco", "perna", "dedo", "artelho"), fica=()):
    real = M.cara; M.cara = lambda b, F, *a, **k: cabeca_lisa(b, F)
    try: b = getattr(M, nome)()
    finally: M.cara = real
    b.nome = "f02_uni_" + nome; b.lado = 1024; g_ = M.pinta_gesso(b); b.pecas = [p for p in b.pecas if not (p.nome.startswith(SOME) or p.nome.startswith(tuple(some) or ("\0",))) or p.nome.startswith(tuple(fica) or ("\0",))]
    for p in b.pecas:
        if p.nome.startswith(tuple(gesso)): p.pinta = g_; p.mat = "0.30|0|0"
    plaquinha(b, alvo(*[p for p in b.pecas if p.nome not in ("sueste", "casquete")]), x * b.k, float(zn(b, z)), riscada=True); pedestal(b); return b


def f02_uni_rasurado(): return uniforme_("rasurado", -0.124, 1.225, ("calota",))
def f02_uni_professora(): return uniforme_("professora", 0.105, 1.215, ("calota",), ("colo", "braco", "dedo"))
def f02_uni_faroleiro(): return uniforme_("faroleiro", 0.115, 1.225, ("calota",))
def f02_uni_atendente(): return uniforme_("atendente", -0.104, 1.250, ("calota",), ("colo",))
def f02_uni_bailarina(): return uniforme_("bailarina", 0.052, 1.185, ("calota",))
def f02_uni_salvavidas(): return uniforme_("salvavidas", 0.090, 1.245, (), ("torso", "braco", "perna", "dedo", "artelho", "calcado", "sola"))


# ------------------------------------------------------------------ civis
def bolinhas(cor, passo_=0.020, r_=0.0046):
    def f(c, cor_): u = np.arctan2(c.P[..., 0], -c.P[..., 1]) * 0.17 if not c.peca.nome.startswith("manga") else c.um; v = c.P[..., 2] if not c.peca.nome.startswith("manga") else c.vm; i = np.floor(v / passo_); x = (u / passo_ + 0.5 * (i % 2)) % 1 - 0.5; y = v / passo_ - i - 0.5; return mist(cor_, rgb(cor), 1 - passo(np.hypot(x, y) * passo_, r_ * 0.8, r_ * 1.1))
    return f


def _civil(n, corpo): b = Boneco("f02_maneq_%d" % n, corpo); b.lado = 1024; _, g_ = cabeca_lisa(b, dict(esc=1.10, homem=0.0 if corpo == "civil_f" else 0.8, larg=0.96, comp=0.98, pesc=0.82, topo=0.96, desce=6, cume=6.0, base_p=0.92, recuo=0.008)); return b, b.J, b.k, b.J["pescoco"][2] / 1.412, g_
def _pele(b, g_, de=1.5):
    for l in "ED": braco_nu(b, l, g_, de, 0.96, mao=0.92, mat="0.30|0|0"); dedos(b, l, g_, 0.92, None, no=1.0, ponta=0.72)
    for p in b.pecas:
        if p.nome.startswith("dedo_"): p.mat = "0.30|0|0"
def _fecha(b, x=0.095, z=1.235): plaquinha(b, alvo(*b.pecas), x * b.k, float(zn(b, z)), riscada=True); pedestal(b); return b
def _sapato(b, l, cor, **k): return calcado(b, l, couro(*cor, brilho_a=0.8), **{**dict(cano=0.066 * b.k, larg=0.94, bico=0.014, salto=0.018, folga=0.005, mat="0.25|0|0", boca=0.004), **k})


def f02_maneq_1():
    """sueter de trico mostarda e saia jeans"""
    b, J, k, kz, g_ = _civil(1, "civil_f"); zp = J["pescoco"][2]; mo = dict(base="c08a30", sombra="6a4410", luz="e8bc62", linha="241402"); je = dict(base="35506e", sombra="182638", luz="6a88a8", linha="080e16"); tr_ = lambda c, cor: nervura(0.0085, 0.30)(c, cor); foc = [((s_ * 0.15 * k, -0.02, 1.27 * k), 9, 0.15, 0.7) for s_ in (1, -1)]
    colo(b, g_, kz); s0 = saia(b, "saia", zn(b, np.array([0.985, 0.95, 0.90, 0.82, 0.71, 0.60, 0.50])), curva([0, 0.10, 0.3, 1], [0.000, 0.006, 0.022, 0.052]), pano(**je, solta=0.45, borda=(0, 1), bainha=0.014, trama=0.10, trama_e=600, extra=junta(bolsos([(0.095 * k, float(zn(b, 0.885)), 0.090, 0.075, 0.0)], "e0b060"), lambda c, cor: mist(cor, rgb("d8a850"), np.exp(-((np.abs(c.P[..., 0]) - 0.016) / 0.0010) ** 2) * (c.N[..., 1] < 0) * 0.8))), 34, dens=800); cam = camisa_(b, pano(**mo, solta=0.55, borda=(1, 0), bainha=0.030, extra=tr_, focos=foc), z0=0.940, folga=0.024, topo=0.004, abre=0.016, kz=kz, mat="0.95|0|0"); gola(b, "gola", zp - 0.010, 0.022 * k, 0.007, pano("d8d0c0", "8a8070", "faf6ea", linha="2a241a", borda=(0, 1), bainha=0.004), 14, 0.022 * k, 0.030 * k, 18, bico=24, cai=0.006, vira=0.010 * k); botoes(b, alvo(s0), [(0.0, float(zn(b, z))) for z in (0.905, 0.84, 0.775, 0.71)], 0.0085, couro("b0803a", "4a300c", "f0c878", brilho_a=0.9), "0.3|0.6|0")
    for l in "ED": d = norma(J["mao_" + l] - J["antebraco_" + l]); manga(b, l, pano(**mo, solta=0.55, extra=tr_, focos=[(J["antebraco_" + l], 11, 0.12, 1.0, d)]), 1.80, 0.017, 0.020, ombro=0.017, mat="0.95|0|0"); punho(b, l, pano(**mo, extra=nervura(0.0065, 0.45)), 1.77, 1.90, 0.010, 0.004, mat="0.95|0|0"); perna_nua(b, l, g_, 0.85, 1.97, 0.97, mat="0.30|0|0"); _sapato(b, l, ("6a2a22", "2a0c0a", "a85a4a"))
    _pele(b, g_, 1.6); return _fecha(b)


def f02_maneq_2():
    """vestido vermelho de bolinha, cinto claro"""
    b, J, k, kz, g_ = _civil(2, "civil_f"); zp = J["pescoco"][2]; ve = dict(base="a42e2a", sombra="4c0e10", luz="d8605a", linha="1c0404"); bo = bolinhas("f0e4d0"); colo(b, g_, kz); cam = camisa_(b, pano(**ve, solta=0.4, extra=bo, focos=[((s_ * 0.15 * k, -0.02, 1.27 * k), 9, 0.15, 0.7) for s_ in (1, -1)]), z0=1.03, folga=0.008, topo=0.003, abre=0.055, larg=30, kz=kz)
    sa = saia(b, "saia", zn(b, np.array([1.075, 1.03, 0.97, 0.88, 0.78, 0.69, 0.635])), curva([0, 0.12, 0.35, 1], [0.008, 0.018, 0.048, 0.125]), pano(**ve, solta=0.3, borda=(0, 1), bainha=0.010, extra=junta(bo, lambda c, cor: mist(cor, rgb("2c0606"), passo(np.sin(c.u * TAU * 11 + 0.6), 0.35, 1.0) * passo(c.v, 0.05, 0.3) * 0.5))), 44, prega=11, amp=0.017, dens=800); cinta(b, "cinto", alvo(cam, sa), float(zn(b, 1.070)), 0.034, 0.003, 0.004, couro("e4d8bc", "8a7c5c", "fffaf0", brilho_a=0.5), 24); q, n = na_frente(alvo(b.pecas[-1]), 0, float(zn(b, 1.070)), 0.002); bloco(b, "fivela", q, (0.040, 0.006, 0.036), couro("c09a3e", "54400e", "ffe698", brilho_a=1.0), dict(coluna1=1.0), mat="0.25|0.7|0", chanfro=0.004); bloco(b, "fivela", q + [0, -0.0036, 0], (0.024, 0.003, 0.020), couro("e4d8bc", "8a7c5c", "fffaf0"), dict(coluna1=1.0))
    gola(b, "gola", zp - 0.008, 0.018 * k, 0.005, pano("f0e8d8", "9a907c", "fffcf2", linha="3a3224", borda=(0, 1), bainha=0.004), 20, 0.026 * k, 0.040 * k, 20, bico=30, cai=0.010, vira=0.012 * k)
    for l in "ED": d = norma(J["antebraco_" + l] - J["braco_" + l]); manga(b, l, pano(**ve, solta=0.5, borda=(0, 1), bainha=0.008, extra=bo, focos=[(J["braco_" + l], 10, 0.10, 0.9, d)]), 0.62, 0.016, 0.020, ombro=0.015, prega=0.003); perna_nua(b, l, g_, 0.55, 1.97, 0.97, mat="0.30|0|0"); _sapato(b, l, ("8a221e", "3a0808", "d85a50"), salto=0.030, ponta=0.55, larg=0.90)
    _pele(b, g_, 0.40); return _fecha(b)


def f02_maneq_3():
    """jaqueta jeans aberta, camiseta creme, calca escura"""
    b, J, k, kz, g_ = _civil(3, "civil_m"); zp = J["pescoco"][2]; je = dict(base="456a8c", sombra="1e3044", luz="86a8c4", linha="0a121a"); lin = lambda c, cor: mist(cor, rgb("d8a850"), (np.exp(-((np.abs(c.P[..., 0]) - 0.105 * k) / 0.0011) ** 2) * (np.abs(c.N[..., 1]) > 0.3) + np.exp(-((c.P[..., 2] - float(zn(b, 1.315))) / 0.0012) ** 2)) * 0.75) if c.peca.nome == "casaco" else cor
    colo(b, g_, kz); cam = camisa_(b, pano("dcd4c0", "877c66", "faf6e8", linha="2a2418", solta=0.45, extra=listras("8a3a30", 0.032, 0.12, 0.7, "h")), folga=0.007, topo=0.002, abre=0.020, kz=kz); calca_(b, pano("272b34", "0f1116", "515864", linha="050608", solta=0.5, borda=(0, 1), bainha=0.018, trama=0.08, trama_e=600, focos=[(J["canela_" + l] + [0, -0.02, 0.0], 8, 0.12, 0.7, (0, 0, 1.0)) for l in "ED"] + [(J["pe_" + l] + [0, 0, 0.06], 7, 0.09, 0.9, (0, 0, 1.0)) for l in "ED"]), 0.98, 0.011, 0.014, 1.955, z1=0.985); al = alvo(cam, *b.pecas[-3:]); cinta(b, "cinto", al, float(zn(b, 0.985)), 0.034, 0.002, 0.004, couro("4a2e1a", "1e1008", "80583a", brilho_a=0.5), 24)
    cs = casaco(b, alvo(*b.pecas), pano(**je, solta=0.55, borda=(0, 1), bainha=0.022, trama=0.10, trama_e=600, extra=junta(lin, bolsos([(0.098 * k, float(zn(b, 1.225)), 0.082, 0.080, 0.022)], "e0b060")), focos=[((s_ * 0.165 * k, -0.02, 1.285 * k), 9, 0.16, 0.8) for s_ in (1, -1)]), 1.424 * kz, float(zn(b, 0.925)), curva([0, 0.12, 0.5, 1], [27, 24, 19, 20]), curva([0, 0.25, 0.8, 1], [0.012, 0.020, 0.018, 0.010]), 0.0, 34, 14, topo=0.005); esconde(b, cam, cs); a_c = alvo(cs); gola(b, "gola", zp - 0.002, 0.032 * k, 0.016, pano(**je, borda=(0, 1), bainha=0.006, trama=0.10, trama_e=600), 24, 0.034 * k, 0.048 * k, 20, bico=28, cai=0.012, vira=0.014 * k); e = cs.G[:, 0]
    for i in np.linspace(1, len(e) - 2, 6): p = e[int(i)]; q, n = na_frente(a_c, p[0] + (0.012 if p[0] > 0 else -0.012), p[2], 0.002); torno(b, "botao", [(0.0085, 0), (0.0085, 0.003), (0, 0.004)], q, n, couro("b88a44", "4a300c", "f0d090", brilho_a=0.9), dict(peito=0.5, coluna2=0.5) if p[2] > zn(b, 1.15) else dict(coluna1=0.7, quadril=0.3), nc=8, mat="0.3|0.6|0")
    for l in "ED": d = norma(J["mao_" + l] - J["antebraco_" + l]); manga(b, l, pano(**je, solta=0.55, trama=0.10, trama_e=600, focos=[(J["antebraco_" + l], 11, 0.13, 1.0, d), (J["braco_" + l], 8, 0.10, 0.6, d)]), 1.82, 0.020, 0.018, ombro=0.019); punho(b, l, pano(**je, borda=(1, 1), bainha=0.007), 1.78, 1.90, 0.014, 0.004); _sapato(b, l, ("2e221a", "100a06", "66503e"), cano=0.085 * k, larg=1.0)
    _pele(b, g_, 1.6); return _fecha(b, 0.098, 1.292)


def f02_maneq_4():
    """camisa polo verde e calca caqui"""
    b, J, k, kz, g_ = _civil(4, "civil_m"); zp = J["pescoco"][2]; vd = dict(base="6f8e76", sombra="32463a", luz="a8c4ac", linha="0e1812"); ca = dict(base="ab9064", sombra="5c4a2c", luz="d8c094", linha="1e160a"); fx = lambda c, cor: mist(cor, rgb("e8e0cc"), np.exp(-((c.P[..., 2] - float(zn(b, 1.205))) / 0.014) ** 6) * 0.9) if c.peca.nome == "camisa" else cor
    colo(b, g_, kz); calca_(b, pano(**ca, solta=0.5, borda=(0, 1), bainha=0.018, extra=lambda c, cor: mist(cor, rgb("d8c094"), np.exp(-(((c.u - 0.5) * c.peca.lu) / 0.0018) ** 2) * 0.6) if c.peca.nome.startswith("calca") else cor, focos=[(J["pe_" + l] + [0, 0, 0.06], 7, 0.09, 0.8, (0, 0, 1.0)) for l in "ED"]), 0.98, 0.012, 0.0, 1.96, z1=1.0, reto=(0.085 * k, 0.076 * k)); cal = b.pecas[-3:]; cam = camisa_(b, pano(**vd, solta=0.45, extra=junta(fx, nervura(0.0042, 0.14), lambda c, cor: mist(cor, rgb("32463a"), np.exp(-((np.abs(c.P[..., 0]) - 0.013) / 0.0011) ** 2) * (c.N[..., 1] < 0) * (c.P[..., 2] > zn(b, 1.27)) * 0.8)), focos=[((s_ * 0.16 * k, -0.02, 1.28 * k), 9, 0.15, 0.7) for s_ in (1, -1)]), z0=0.985, folga=0.012, topo=0.003, abre=0.030, larg=22, kz=kz); cinta(b, "cinto", alvo(cam, *cal), float(zn(b, 0.992)), 0.036, 0.003, 0.004, couro("4a2c18", "1c0e06", "8a5c3a", brilho_a=0.6), 26); q, n = na_frente(alvo(b.pecas[-1]), 0, float(zn(b, 0.992)), 0.002); bloco(b, "fivela", q, (0.044, 0.006, 0.036), couro("b0a890", "4a4434", "f4ecd8", brilho_a=1.0), dict(quadril=0.5, coluna1=0.5), mat="0.25|0.7|0", chanfro=0.004)
    gola(b, "gola", zp - 0.004, 0.026 * k, 0.006, pano(**vd, borda=(0, 1), bainha=0.005, extra=nervura(0.0042, 0.2)), 14, 0.028 * k, 0.040 * k, 20, bico=26, cai=0.008, vira=0.014 * k); botoes(b, alvo(cam), [(0.0, float(zn(b, z))) for z in (1.345, 1.300)], 0.0062, couro("e8e0cc", "8a8068", "ffffff", brilho_a=0.8))
    for l in "ED": d = norma(J["antebraco_" + l] - J["braco_" + l]); manga(b, l, pano(**vd, solta=0.5, borda=(0, 1), bainha=0.014, extra=nervura(0.0042, 0.14), focos=[(J["braco_" + l], 10, 0.10, 0.9, d)]), 0.72, 0.016, 0.022, ombro=0.015); _sapato(b, l, ("4a2e1c", "1c1008", "8a6444"))
    _pele(b, g_, 0.50); return _fecha(b)
