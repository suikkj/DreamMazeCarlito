# -*- coding: utf-8 -*-
"""Objetos de mão e brinquedos da Fita 02.  Y para cima, frente +Z, metros.
  blender -b --factory-startup --python tools/fita02/blender/modA_itens.py -- [nome ...]     (sem nome: todos)
As estampas saem de itens_tex.py."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modA_lib import *

SOMBRA = liso("15130f", 0.9)
_metal_puro = metal


def metal(h, rug=1.0, metros=0.12, gasto=False):
    """metal de objeto pequeno: metade metálico, senão fica preto onde não há o que refletir"""
    n = _metal_puro(h, rug, metros, gasto)
    import modA_lib
    modA_lib._mt[n]["metal"] = 0.45
    return n


def dupla(h, rug=0.55):
    """cor lisa de duas faces (pétala, folha)"""
    return mt("dupla_" + h, None, tinta=h, rug=rug, dupla=True)


def rotulo(nome, img, w, h, rug=0.75, emis=0.0, dupla=False):
    """retângulo de frente (+Z) com a estampa inteira"""
    m = mt(nome, img, rug=rug, dupla=dupla, emis=emis, emis_img=img if emis else None)
    return M([(-w / 2, -h / 2, 0), (w / 2, -h / 2, 0), (w / 2, h / 2, 0), (-w / 2, h / 2, 0)], [(0, 1, 2, 3)], m, [(0, 0), (1, 0), (1, 1), (0, 1)])


# ------------------------------------------------------------------ papel e livro
@modelo
def f02_album():
    capa = mt("alb", "alb_capa", rug=0.72)
    pg = mt("alb_folhas", "folhas_lado", rug=0.95)
    w, h, e = 0.26, 0.20, 0.026
    corpo = [caixa(w, h, 0.004, liso("33271f", 0.75), 0.0018).mv(0, 0, 0), caixa(w - 0.012, h - 0.012, e - 0.008, pg, 0.0008).mv(0.004, 0, e / 2),
             prisma(ret(w, h, 0.005), 0.004, liso("33271f", 0.75), 0.0016, 2, topo=capa).mv(0, 0, e - 0.002)]
    for y in (-0.06, 0.0, 0.06):
        corpo.append(tubo([(-w / 2 + 0.004 + 0.012 * math.cos(a), y, e / 2 + 0.017 * math.sin(a)) for a in np.linspace(0, TAU, 17)[:-1]], 0.0016, metal("b8b8b0"), 6, fecha=True))
    corpo.append(tubo([(w / 2 - 0.03, -h / 2 - 0.001, 0), (w / 2 - 0.03, -h / 2 - 0.001, e + 0.003), (w / 2 - 0.03, h / 2 + 0.001, e + 0.003), (w / 2 - 0.03, h / 2 + 0.001, 0)], 1, liso("14120f", 0.85), perfil=ret(0.0012, 0.007), cima=(0, 0, 1)))
    construir("f02_album", junta(corpo).rx(-14))


def _livro(aberto, img):
    capa = mt("lv_capa", "livro_capa", rug=0.8, metros=0.3)
    lado = mt("lv_folhas", "folhas_lado", rug=0.95)
    if not aberto:
        w, h, e = 0.15, 0.21, 0.03
        return [caixa(w, h, 0.003, capa, 0.001).mv(0, 0, 0), caixa(w, h, 0.003, capa, 0.001).mv(0, 0, e), caixa(w - 0.008, h - 0.01, e - 0.004, lado, 0.0006).mv(0.002, 0, e / 2),
                grade(lambda U, V: np.stack([-w / 2 - 0.007 * np.sin(PI * U), (V - 0.5) * h, U * e], -1), 6, 1, capa, 0.0022, lado=-1),
                tubo([(0.03, -h / 2 - 0.03, e / 2), (0.03, -h / 2, e / 2 + 0.002), (0.03, -h / 2 + 0.03, e / 2)], 1, liso("a03030", 0.8), perfil=ret(0.0008, 0.006), cima=(0, 0, 1))]
    w, h = 0.17, 0.235
    ps = [caixa(2 * w + 0.02, h + 0.008, 0.003, capa, 0.001)]
    for s, t in ((-1, "livro_pag"), (1, img)):
        fm = mt("pag_%d" % s, t, rug=0.92)
        f = lambda U, V, s=s: np.stack([(U if s > 0 else U - 1) * w, (V - 0.5) * h, 0.003 + 0.020 * np.sin(PI * np.clip((U if s > 0 else 1 - U), 0, 1) ** 0.55) ** 0.8 * (1 - 0.55 * (U if s > 0 else 1 - U))], -1)
        ps.append(grade(f, 18, 2, fm))
        g = 0.003 + 0.020 * 0.0
        ps.append(caixa(w * 0.985, h - 0.004, 0.006, lado, 0.0005).mv(s * w * 0.5, 0, 0.0045))
    return ps


@modelo
def f02_livro_vazio(): construir("f02_livro_vazio", junta(_livro(False, "")).rx(-12))


@modelo
def f02_livro_aberto(): construir("f02_livro_aberto", junta(_livro(True, "livro_escrito")).rx(-28))


@modelo
def f02_cartao():
    construir("f02_cartao", junta(rotulo("cf", "cartao_perf", 0.187, 0.083).mv(0, 0, 0.0004), rotulo("cf2", "cartao_perf", 0.187, 0.083).ry(180).mv(0, 0, -0.0004)).rx(-16))


@modelo
def f02_cartoes():
    ps = []
    g = np.random.default_rng(3)
    for i in range(7):
        a, b = float(g.normal(0, 5)), g.normal(0, 0.004, 2)
        for s in (1, -1):
            p = rotulo("cg", "cartao_perf2", 0.187, 0.083)
            if s < 0: p.ry(180)
            ps.append(p.mv(0, 0, s * 0.0003).rz(a).mv(b[0], b[1], i * 0.0014))
    ps.append(tubo([(-0.012, -0.047, 0.0045), (-0.012, -0.0, 0.012), (-0.012, 0.047, 0.0045), (-0.012, 0.0, -0.002)], 0.0011, liso("b0483a", 0.8), 6, 5, fecha=True))
    construir("f02_cartoes", junta(ps).rx(-16))


@modelo
def f02_cracha():
    ps = [prisma(ret(0.056, 0.086, 0.004), 0.0012, plastico("ece8dc"), 0.0004, 1, topo=mt("cr", "cracha", rug=0.35)), prisma(ret(0.016, 0.006, 0.002), 0.004, metal("c0c0b8"), 0.0008, 2).mv(0, 0.046, -0.001),
          tubo([(0, 0.049, 0.001), (-0.012, 0.075, 0.002), (-0.045, 0.10, 0.0), (-0.052, 0.13, -0.003), (0.0, 0.15, -0.004), (0.052, 0.13, -0.002), (0.045, 0.10, 0.003), (0.012, 0.075, 0.003), (0, 0.049, 0.002)], 1, liso("1f4a5c", 0.85), perfil=ret(0.001, 0.009), sub=5, cima=(0, 0, 1))]
    construir("f02_cracha", ps)


@modelo
def f02_placa_nome():
    ps = [prisma(ret(0.105, 0.035, 0.003), 0.002, metal("c9a24e"), 0.0006, 2, topo=mt("pn", "placa_nome", rug=0.38, metal=0.7))]
    for x in (-0.045, 0.045): ps.append(parafuso(0.002, metal("8a7440"), "fenda", n=10).rx(90).mv(x, 0, 0.002))
    construir("f02_placa_nome", junta(ps).rx(-14))


@modelo
def f02_pulseira():
    m = mt("pul", "pulseira", rug=0.4)
    R, h = 0.027, 0.017
    f = grade(lambda U, V: np.stack([R * np.sin((U - 0.5) * 5.9), (V - 0.5) * h, 0.8 * R * np.cos((U - 0.5) * 5.9)], -1), 40, 2, m, 0.0005, verso=liso("dfe6e8", 0.4))
    b = torno([(0.0, 0), (0.0048, 0, 0.001), (0.0048, 0.003, 0.0014), (0, 0.0035)], plastico("dce4e6"), 14).rx(-90).mv(0, 0, -0.8 * R - 0.001)
    construir("f02_pulseira", junta(f, b.ry(0)).rx(12))


# ------------------------------------------------------------------ chaves
def _chave(mat, c=0.055, tipo=0):
    ps = [prisma(circ(0.0125, 28), 0.0026, mat, 0.0007, 2, furos=[circ(0.0045, 14) + np.array([0, 0.004])]).mv(0, 0, -0.0013)]
    d = [(-0.0032, 0), (0.0032, 0)]
    corte = [(0.0032, -c), (0.0010, -c - 0.003), (-0.0032, -c)]
    q = [(-0.0034, -0.010), (-0.0034, -c), (-0.001, -c - 0.0032), (0.0014, -c)]
    y = -c
    while y < -0.022:
        a = 0.0010 + 0.0022 * abs(math.sin(y * 900 + tipo * 1.7))
        q += [(a + 0.0006, y + 0.001), (a + 0.0006, y + 0.0032)]
        y += 0.0052
    q += [(0.0038, -0.020), (0.0038, -0.010)]
    ps.append(prisma(q, 0.0021, mat, 0.0003, 1).mv(0, 0, -0.00105))
    return junta(ps)


def _argola(r=0.010, y=0.012): return tubo([(r * math.cos(a), y + r + r * math.sin(a), 0.0022 * math.sin(a * 2)) for a in np.linspace(0, TAU, 25)[:-1]], 0.0008, metal("c8c8c0"), 6, fecha=True)


@modelo
def f02_chave():
    construir("f02_chave", junta(_chave(metal("b8b4a8", gasto=True)), _argola(), prisma(ret(0.022, 0.04, 0.004), 0.004, plastico("e8782a"), 0.001, 2).mv(0.012, 0.048, -0.002).rz(-14)))


@modelo
def f02_chave_raia():
    bo = [(0.0, -0.034), (0.010, -0.033, 0.004), (0.0165, -0.02, 0.006), (0.0165, 0.02, 0.006), (0.010, 0.033, 0.004), (0, 0.034)]
    b = junta(torno(bo, plastico("e8482e"), 24), torno([(0.0169, -0.008), (0.0169, 0.008)], plastico("f2ead8"), 24)).rz(28).mv(0.032, 0.05, 0)
    construir("f02_chave_raia", junta(_chave(metal("9aa89a", gasto=True), tipo=1), _argola(), tubo([(0, 0.032, 0), (0.008, 0.038, 0.002), (0.018, 0.026, 0)], 0.0011, liso("e8e0c8", 0.9), 6, 5), b))


@modelo
def f02_chave_hotel():
    et = prisma(fil([(-0.021, -0.038), (0.021, -0.038), (0.021, 0.026), (0.010, 0.038), (-0.010, 0.038), (-0.021, 0.026)], 0.004), 0.005, plastico("7a1f24"), 0.0012, 2, topo=mt("eh", "etiqueta_hotel", rug=0.35), furos=None)
    construir("f02_chave_hotel", junta(_chave(metal("c9a24e"), 0.058, 2), _argola(0.012), et.mv(0, -0.012, 0).rz(24).mv(0.040, 0.030, -0.004)))


@modelo
def f02_chave_casa():
    c = [(0.021 * (16 * math.sin(t) ** 3) / 16, 0.021 * (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)) / 16) for t in np.linspace(0, TAU, 41)[:-1]][::-1]
    fe = ph("wool_boucle", 0.06, "e07a3a", 1.0)
    cor_ = prisma(c, 0.011, liso("d9682e", 0.95), 0.004, 3)
    P = np.array([(x * 0.86, y * 0.86, 0.0105) for x, y in c] + [(c[0][0] * 0.86, c[0][1] * 0.86, 0.0105)])
    ca = prisma([(-0.006, -0.006), (0.006, -0.006), (0.006, 0.002), (0, 0.008), (-0.006, 0.002)], 0.0016, liso("f4ead0", 0.9), 0.0005, 1).mv(0, 0, 0.0105)
    k = junta(cor_, costura(P, 0.0026, 0.0016, 0.0005, liso("f4ead0", 0.9)), ca).rz(16).mv(0.030, 0.034, -0.006)
    construir("f02_chave_casa", junta(_chave(metal("d0b060", gasto=True), 0.05, 3), _argola(0.011), k))


# ------------------------------------------------------------------ ferramentas
@modelo
def f02_comunicador():
    am, pr = plastico("c9a23a", sujo=True), plastico("22251f")
    corpo = [prisma(fil([(-0.042, -0.088), (0.042, -0.088), (0.046, -0.04), (0.046, 0.075), (0.036, 0.09), (-0.036, 0.09), (-0.046, 0.075), (-0.046, -0.04)], 0.008), 0.030, am, 0.005, 3).mv(0, 0, -0.015),
             prisma(ret(0.072, 0.088, 0.005), 0.004, pr, 0.0015, 2).mv(0, 0.028, 0.014), rotulo("tela", "com_tela", 0.060, 0.075, 0.15, 0.9).mv(0, 0.028, 0.0183),
             torno([(0.0075, 0), (0.0075, 0.012, 0.002), (0.0045, 0.016), (0.0042, 0.075), (0.006, 0.078, 0.002), (0.006, 0.086, 0.003), (0, 0.088)], pr, 14).mv(-0.030, 0.088, -0.004),
             torno([(0.0085, 0), (0.0085, 0.010, 0.002), (0, 0.0105)], pr, 18).mv(0.026, 0.088, -0.002)]
    for i in range(3):
        for k in range(4):
            corpo.append(prisma(ret(0.013, 0.0085, 0.002), 0.004, plastico(("d8d2c0", "b8402e", "3f7a4a")[0 if k else i % 3]), 0.0012, 2).mv(-0.0265 + k * 0.0177, -0.030 - i * 0.0135, 0.014))
    for i in range(5): corpo.append(caixa(0.034, 0.0016, 0.002, SOMBRA, 0.0005).mv(0, -0.074 - i * 0.0026, 0.0152))
    for s in (-1, 1): corpo.append(caixa(0.006, 0.12, 0.034, pr, 0.0025).mv(s * 0.046, 0.0, 0))
    corpo.append(tubo([(0.046, -0.07, -0.006), (0.075, -0.09, 0.0), (0.082, -0.13, 0.01), (0.06, -0.15, 0.012), (0.04, -0.12, 0.006), (0.044, -0.082, -0.004)], 1, liso("2a2a28", 0.9), perfil=ret(0.0016, 0.012), sub=5, cima=(0, 0, 1)))
    construir("f02_comunicador", corpo)


@modelo
def f02_carbono():
    pr, fi = plastico("1c1c1e"), liso("101014", 0.35)
    def carretel(x):
        a = [torno([(0.0, 0), (0.026, 0, 0.001), (0.026, 0.0016, 0.0006), (0.008, 0.0018), (0.008, 0.0112), (0.026, 0.0114), (0.026, 0.013, 0.001), (0.0, 0.013)], pr, 32), torno([(0.021, 0.002), (0.021, 0.011)], fi, 32)]
        for k in range(3): a.append(caixa(0.004, 0.0004, 0.004, metal("a8a8a0"), 0.0002).mv(0.015, 0.0134, 0).ry(120 * k))
        return junta(a).rx(90).mv(x, 0, 0)
    P = [(-0.040, 0.021, 0.006), (-0.02, 0.030, 0.006), (0.0, 0.012, 0.010), (0.02, 0.034, 0.006), (0.040, 0.021, 0.006)]
    q = [(0.058, 0.0, 0.006), (0.07, -0.03, 0.010), (0.055, -0.058, 0.004), (0.072, -0.085, 0.008), (0.06, -0.11, 0.004)]
    f = [tubo(P, 1, fi, perfil=ret(0.0004, 0.0085), sub=6, cima=(0, 1, 0)), tubo(q, 1, fi, perfil=ret(0.0004, 0.0085), sub=6, cima=(1, 0, 0))]
    construir("f02_carbono", junta(carretel(-0.038), carretel(0.038), f).rx(-10))


def _corda_mat(): return mt("cordao", "corda", tinta="d8c08e", rug=0.95, nor="corda_nor", forca=1.0)


@modelo
def f02_corda():
    P, g = [], np.random.default_rng(5)
    for i in range(7 * 26):
        a = i / 26 * TAU; v = i // 26
        r = 0.135 + 0.016 * math.sin(a * 0.31 + 1) + 0.010 * (v % 3 - 1)
        P.append((r * math.cos(a), 0.012 + 0.0125 * (i / 26) * 0.75 + 0.004 * math.sin(a * 2.3), r * 0.86 * math.sin(a)))
    P += [(0.17, 0.03, 0.05), (0.21, 0.012, 0.09), (0.25, 0.011, 0.07)]
    m = _corda_mat()
    v = [tubo(P, 0.0085, m, 8, uv=(1, 0.03), bola=True)]
    for x in (0.0, 0.05): v.append(tubo([(0.135 + 0.032 * math.cos(a), 0.045 + 0.05 * math.sin(a), -0.02 + x * 0.5 + 0.006 * math.sin(a)) for a in np.linspace(0, TAU, 17)[:-1]], 0.0085, m, 8, fecha=True, uv=(1, 0.03)))
    construir("f02_corda", v)


@modelo
def f02_estaca():
    g = metal("9a9c98", gasto=True)
    P = [(0.028, 0.232, 0), (0.030, 0.246, 0), (0.018, 0.258, 0), (0.002, 0.252, 0), (0.0, 0.235, 0), (0.0, 0.12, 0), (0, 0.03, 0), (0, 0.0, 0)]
    v = [tubo(P, [0.0042, 0.0045, 0.0045, 0.0045, 0.0045, 0.0045, 0.0045, 0.0008], g, 10, 4),
         tubo([(0.0, 0.226, 0.006), (0.02, 0.215, 0.014), (0.03, 0.18, 0.01), (0.018, 0.14, 0.012), (0.03, 0.10, 0.008)], 0.003, _corda_mat(), 7, 5, uv=(1, 0.012), bola=True),
         tubo([(0.0055 * math.cos(a), 0.226 + 0.003 * math.sin(a * 0.5), 0.0055 * math.sin(a)) for a in np.linspace(0, TAU * 2.6, 40)], 0.0026, _corda_mat(), 6, uv=(1, 0.012))]
    te = esfera(0.02, liso("3d2c1e", 1.0), 0.012, 0.018, 12, 8).deforma(lambda v: v * (1 + 0.3 * ruido(v * 90, 3)[:, None])).mv(0, 0.03, 0)
    construir("f02_estaca", junta(v, te).rz(-8))


@modelo
def f02_solvente():
    vd = vidro("b9d8d8a0")
    ps = [torno([(0.0, 0.001), (0.030, 0.0, 0.004), (0.031, 0.004, 0.003), (0.031, 0.085, 0.012), (0.013, 0.102, 0.006), (0.013, 0.116), (0.0155, 0.117, 0.0008), (0.0155, 0.121, 0.0008), (0.012, 0.121)], vd, 40),
          torno([(0.0, 0.004), (0.028, 0.004), (0.028, 0.066), (0.0, 0.066)], vidro("d8e6c4b0"), 32), torno([(0.0118, 0.112), (0.0122, 0.121), (0.0135, 0.134, 0.002), (0.0, 0.135)], ph("cork_board" if False else "plywood", 0.12, "c79a62", 1.0), 20),
          grade(lambda U, V: np.stack([0.0314 * np.sin((U - 0.5) * 3.4), 0.020 + V * 0.054, 0.0314 * np.cos((U - 0.5) * 3.4)], -1), 24, 1, mt("rt_solv", "solvente", rug=0.85))]
    construir("f02_solvente", ps)


@modelo
def f02_lente():
    la, vd = metal("c79f4c", gasto=True), vidro("7fb0a858")
    p = [(0.0, 0.022)]
    for i in range(1, 9):
        r = 0.115 * i / 9
        p += [(r - 0.0004, 0.030 - 0.0016 * i), (r, 0.018)]
    p += [(0.115, 0.018), (0.115, 0.004), (0.0, 0.004)]
    aro = torno([(0.112, 0.0, 0.002), (0.130, 0.0, 0.004), (0.130, 0.030, 0.004), (0.114, 0.030, 0.002), (0.114, 0.0)], la, 56)
    ps = [torno(p, vd, 56, ang=20), aro]
    for k in range(6): ps.append(parafuso(0.004, la, "fenda", n=10).mv(0.122, 0.030, 0).ry(60 * k))
    for s in (0, 180): ps.append(junta(caixa(0.030, 0.018, 0.020, la, 0.003).mv(0.142, 0.015, 0), torno([(0.007, 0), (0.007, 0.02, 0.002), (0, 0.021)], la, 16).rz(-90).mv(0.155, 0.015, 0)).ry(s))
    construir("f02_lente", junta(ps).rx(72))


@modelo
def f02_lascas():
    m = mt("lasca", "lasca", rug=0.92, nor="lasca_nor", metros=0.22, forca=1.0)
    g, ps = np.random.default_rng(17), []
    for i in range(4):
        n = int(g.integers(5, 8)); a = np.sort(g.uniform(0, TAU, n)); R = g.uniform(0.045, 0.085, n)
        c = np.stack([np.cos(a) * R, np.sin(a) * R * 0.8], 1)
        if len(c) < 3: continue
        p = prisma(c, float(g.uniform(0.020, 0.032)), m, 0.002, 1).solda()
        p.deforma(lambda v: v + 0.004 * np.stack([ruido(v * 34 + k, 20 + i) for k in (0, 7, 13)], 1))
        ps.append(p.rx(-90 + float(g.uniform(-12, 12))).ry(float(g.uniform(0, 360))).mv((i % 2) * 0.12 - 0.06, 0.012 + (i == 3) * 0.018, (i // 2) * 0.11 - 0.05))
    construir("f02_lascas", ps)


def _cabo(nome, h, letra):
    c, pr = plastico(h, 0.8), plastico("1d1d1f")
    P = []
    for i in range(5 * 24):
        a = i / 24 * TAU
        P.append(((0.082 + 0.006 * math.sin(a * 0.4)) * math.cos(a), 0.007 + 0.0085 * (i / 24) * 0.8, (0.082 + 0.005 * math.cos(a * 0.7)) * math.sin(a)))
    P += [(0.095, 0.03, 0.03), (0.105, 0.03, 0.065), (0.10, 0.022, 0.10)]
    pl = junta(torno([(0.0, 0.0), (0.0052, 0.0), (0.0062, 0.012, 0.002), (0.0135, 0.018, 0.003), (0.0145, 0.052, 0.003), (0.0115, 0.056, 0.001), (0.0, 0.056)], pr, 24), torno([(0.0148, 0.030), (0.0148, 0.044)], c, 24),
               torno([(0.0050, 0.056), (0.0050, 0.074), (0.0040, 0.076), (0.0050, 0.079), (0.0044, 0.086, 0.002), (0.0, 0.089)], metal("d8c27a"), 16),
               texto(letra, "Oswald.ttf", 0.013, 0.0012, liso("f4eeda", 0.7)).mv(0, 0.036, 0.0146)).rx(90).mv(0.10, 0.0155, 0.098)
    construir(nome, [tubo(P, 0.0052, c, 8, 2), pl, tubo([(0.082 + 0.02 * math.cos(a), 0.026 + 0.024 * math.sin(a), -0.004) for a in np.linspace(0, TAU, 13)[:-1]], 0.0016, liso("e8e2d0", 0.9), 6, fecha=True)])


@modelo
def f02_cabo_x(): _cabo("f02_cabo_x", "b8322a", "X")
@modelo
def f02_cabo_y(): _cabo("f02_cabo_y", "3a8a4a", "Y")
@modelo
def f02_cabo_z(): _cabo("f02_cabo_z", "2f62b0", "Z")


# ------------------------------------------------------------------ comida
@modelo
def f02_pao():
    cr = mt("casca", "pao_casca", rug=0.8, nor="pao_casca_nor", metros=0.16, forca=0.9)
    pp = mt("pardo", "papel_pardo", rug=0.95, nor="papel_pardo_nor", metros=0.35, dupla=True, forca=1.0)
    p = esfera(0.105, cr, 0.052, 0.064, 36, 22, 80).deforma(lambda v: v * (1 + 0.05 * ruido(v * 26, 4)[:, None]))
    def corte(v):
        v = v.copy()
        for x in (-0.05, 0.0, 0.05):
            d = np.exp(-(((v[:, 0] - x) + 0.35 * v[:, 2]) / 0.0065) ** 2) * (v[:, 1] > 0.02)
            v[:, 1] -= 0.010 * d
        return v
    p.deforma(corte).mv(0, 0.058, 0)
    def f(U, V):
        a = (U - 0.5) * 3.9; r = 0.074 + 0.007 * np.sin(U * 31 + V * 9) + 0.004 * np.sin(V * 40)
        return np.stack([(V - 0.5) * 0.25 - 0.018, np.maximum(0.052 - 0.90 * r * np.cos(a), 0.001 + 0.002 * np.sin(U * 40)), r * 1.08 * np.sin(a)], -1)
    e = grade(f, 44, 26, pp, 0.0006, ang=30)
    fio = [tubo([(x, 0.054 - 0.079 * math.cos(a) * 0.86, 0.085 * math.sin(a)) for a in np.linspace(-1.95, 1.95, 18)], 0.0013, liso("e8dcc0", 0.95), 6) for x in (-0.055,)]
    construir("f02_pao", [p, e, fio])


# ------------------------------------------------------------------ mudas
SEM_VASO = False


def _vaso(r=0.055, h=0.085):
    if SEM_VASO: return []
    b = mt("barro", "barro", rug=0.95, nor="barro_nor", metros=0.2)
    return [torno([(0.0, 0.0), (r * 0.68, 0.0, 0.003), (r * 0.92, h * 0.74), (r * 1.06, h * 0.74, 0.003), (r * 1.08, h, 0.003), (r * 0.97, h, 0.002), (r * 0.88, h * 0.78), (r * 0.86, h * 0.88)], b, 40),
            torno([(0.0, h * 0.90), (r * 0.45, h * 0.905), (r * 0.9, h * 0.87)], liso("2e2117", 1.0), 28).deforma(lambda v: v + np.stack([0 * v[:, 0], 0.004 * ruido(v * 120, 8), 0 * v[:, 0]], 1))]


def _folha(P, larg, h, ponta=0.0, cava=0.25, n=4, brilho=0.45):
    """fita com nervura ao longo da linha P; larg(t) = meia largura"""
    P = cat(P, 6)
    T, N, B = __import__("modA_lib")._quadros(P, False, (0, 0, 1) if abs(P[-1][2] - P[0][2]) < 0.02 else (0, 1, 0))
    t = np.linspace(0, 1, len(P)); L = np.array([larg(x) for x in t]); q = np.linspace(-1, 1, n + 1)
    A = P[:, None] + B[:, None] * (q[None, :, None] * L[:, None, None]) + N[:, None] * (cava * (np.abs(q)[None, :, None] ** 1.5) * L[:, None, None])
    I = np.arange(len(P) * (n + 1)).reshape(len(P), n + 1)
    f = np.stack([I[:-1, :-1], I[:-1, 1:], I[1:, 1:], I[1:, :-1]], -1).reshape(-1, 4)
    return M(A.reshape(-1, 3), f.tolist(), h, ang=70)


def _petala(c, d, comp, larg, mat, cima=(0, 1, 0), curva=0.3, n=6):
    d = np.array(d, float) / np.linalg.norm(d); u_ = np.array(cima, float); u_ = u_ - u_.dot(d) * d; u_ /= max(np.linalg.norm(u_), 1e-9)
    P = [np.array(c) + d * comp * t + u_ * comp * curva * t * t for t in np.linspace(0, 1, 5)]
    return _folha(P, lambda t: larg * math.sin(PI * min(1, 0.10 + 0.88 * t ** 0.8)) ** 0.8, mat, cava=0.15, n=n)




@modelo
def f02_muda_1():
    """amarela, com nariz: a que se olha na água"""
    am, la, g = dupla("f4cf3a"), dupla("ea8a1e"), np.random.default_rng(1)
    VD, VE = dupla("4f7a34", 0.5), dupla("6d9a44", 0.5)
    ps = _vaso()
    for i in range(9):
        a = i * 2.4; r = 0.014; h = float(g.uniform(0.17, 0.25)); q = float(g.uniform(0.02, 0.07))
        ps.append(_folha([(r * math.cos(a), 0.075, r * math.sin(a)), ((r + q * 0.3) * math.cos(a), 0.075 + h * 0.6, (r + q * 0.3) * math.sin(a)), ((r + q) * math.cos(a), 0.075 + h, (r + q) * math.sin(a))], lambda t: 0.0065 * (1 - t ** 3) + 0.0006, VD if i % 2 else VE))
    for k, (x, z, h, gi) in enumerate(((0.005, 0.004, 0.27, 10), (-0.02, -0.008, 0.21, 150), (0.018, -0.014, 0.17, 260))):
        a = math.radians(gi); d = np.array([math.sin(a), -0.35, math.cos(a)])
        top = np.array([x + 0.022 * math.sin(a), 0.075 + h, z + 0.022 * math.cos(a)])
        ps.append(tubo([(x, 0.075, z), (x, 0.075 + h * 0.6, z), (x, 0.075 + h * 0.97, z), tuple(top)], [0.0036, 0.0034, 0.003, 0.0032], VD, 8, 5))
        fl = [torno([(0.006, 0), (0.008, 0.010), (0.0105, 0.020), (0.0145, 0.026)] , la, 24, ang=70), torno([(0.0140, 0.0258), (0.0098, 0.020), (0.0074, 0.010), (0.0, 0.004)], la, 24, ang=70)]
        for i in range(6):
            b = i * TAU / 6 + (i % 2) * 0.05
            fl.append(_petala((0.004 * math.cos(b), 0.003 + (i % 2) * 0.001, 0.004 * math.sin(b)), (math.cos(b), 0.12, math.sin(b)), 0.034, 0.0125, am, curva=0.10))
        ps.append(junta(fl).aponta(d).mv(*top))
    construir("f02_muda_1", ps)


@modelo
def f02_muda_2():
    """gordinha e rasteira: a que só abre com luz"""
    g, ps = np.random.default_rng(2), _vaso(0.06, 0.07)
    cores = [dupla(h) for h in ("e2447e", "f0902c", "f4d23c")]
    VE = dupla("6d9a44", 0.5)
    for i in range(16):
        a = i * 2.399; c = float(g.uniform(0.05, 0.10)); y0 = 0.066
        P = [(0.02 * math.cos(a), y0, 0.02 * math.sin(a)), (c * 0.7 * math.cos(a), y0 + 0.022, c * 0.7 * math.sin(a)), (c * math.cos(a + 0.2), y0 + float(g.uniform(-0.015, 0.03)), c * math.sin(a + 0.2))]
        Q = cat(P, 5); ps.append(tubo(Q, 0.0021, liso("9a5a44", 0.6), 6))
        for k in range(2, len(Q)):
            for s in (0, 2.2, 4.3):
                b = s + k * 1.1; d = np.array([math.cos(b), 0.6, math.sin(b)])
                ps.append(esfera(0.0021, VE, 0.0088, 0.0021, 6, 5).mv(0, 0.0075, 0).aponta(d).mv(*Q[k]))
        if i % 3 == 0:
            m = cores[i // 3 % 3]; fl = [esfera(0.0030, liso("f6d34a", 0.6), n=8, m=5).mv(0, 0.004, 0)]
            for r in range(8): b = r * TAU / 8; fl.append(_petala((0, 0.001 + 0.001 * (r % 2), 0), (math.cos(b), 0.5, math.sin(b)), 0.016, 0.0078, m, curva=0.0, n=4))
            ps.append(junta(fl).mv(*(Q[-1] + np.array([0, 0.008, 0]))))
    construir("f02_muda_2", ps)


@modelo
def f02_muda_3():
    """cada pedaço nasce do pedaço de trás, com dentinhos na beira"""
    g, ps = np.random.default_rng(3), _vaso(0.058, 0.08)
    ro, br, VD, VE = dupla("e23a78", 0.5), dupla("f6c8da", 0.5), dupla("4f7a34", 0.5), dupla("6d9a44", 0.5)
    def gomo(L, w):
        c = [(0.0025, 0), (w * 0.75, L * 0.18), (w, L * 0.42), (w * 0.82, L * 0.50), (w * 1.02, L * 0.74), (w * 0.80, L * 0.82), (w * 0.72, L * 0.99), (w * 0.30, L * 0.93)]
        return prisma(c + [(-x, y) for x, y in c[::-1]], 0.0026, VD if g.random() < 0.6 else VE, 0.0009, 1).mv(0, 0, -0.0013)
    for i in range(11):
        a = i * TAU / 11 + 0.2; p = np.array([0.018 * math.cos(a), 0.074, 0.018 * math.sin(a)]); el = 1.15; n = int(g.integers(3, 6))
        for k in range(n):
            L = float(g.uniform(0.032, 0.040)); d = np.array([math.cos(a) * math.cos(el), math.sin(el), math.sin(a) * math.cos(el)])
            ps.append(gomo(L, 0.0105).aponta(d, (-math.sin(a) * 0.2, 1, math.cos(a) * 0.2)).mv(*p)); p = p + d * L * 0.96; el -= 0.55; a += float(g.normal(0, 0.12))
        if i % 2 == 0:
            d = np.array([math.cos(a) * math.cos(el), math.sin(el) - 0.2, math.sin(a) * math.cos(el)]); fl = [torno([(0.003, 0), (0.0045, 0.016), (0.0035, 0.034)], br, 12, ang=70)]
            for q in range(3):
                for r in range(6): b = r * TAU / 6 + q * 0.5; fl.append(_petala((0, 0.008 + q * 0.012, 0), (math.cos(b), 0.9 - 0.75 * (q == 0), math.sin(b)), 0.021, 0.0052, ro, (0, -1, 0), 0.30, 3))
            for r in range(6): fl.append(tubo([(0, 0.030, 0), (0.004 * math.cos(r), 0.050, 0.004 * math.sin(r))], 0.0005, br, 4))
            ps.append(junta(fl).aponta(d).mv(*p))
    construir("f02_muda_3", ps)


@modelo
def f02_muda_4():
    """bicho pousado num galho: a da mãe"""
    ps = _vaso(0.055, 0.10); br, ro, am, VD = dupla("f4eef2", 0.45), dupla("b8327a", 0.45), dupla("e8b83a", 0.5), dupla("4f7a34", 0.5)
    for i in range(5):
        a = i * 2.5 + 0.4; L = 0.12 + 0.02 * (i % 2)
        ps.append(_folha([(0.008 * math.cos(a), 0.092, 0.008 * math.sin(a)), (L * 0.5 * math.cos(a), 0.135, L * 0.5 * math.sin(a)), (L * math.cos(a), 0.112, L * math.sin(a))], lambda t: 0.024 * math.sin(PI * min(1, 0.12 + 0.86 * t)) ** 0.7, VD, cava=0.3))
    H = cat([(0, 0.092, 0), (0.012, 0.22, 0.004), (0.02, 0.33, 0.006), (0.065, 0.40, 0.010), (0.13, 0.405, 0.014), (0.185, 0.37, 0.016)], 7)
    ps += [tubo(H, [0.0030, 0.0028, 0.0024, 0.0018, 0.0012], liso("5a6a34", 0.6), 8), tubo([(-0.006, 0.085, -0.004), (0.008, 0.30, 0)], 0.0022, liso("b89a5c", 0.8), 8), tubo([(0.0095 + 0.006 * math.cos(a), 0.25, 0.002 + 0.006 * math.sin(a)) for a in np.linspace(0, TAU, 9)[:-1]], 0.0011, liso("d8483a", 0.6), 5, fecha=True)]
    for k, i in enumerate((20, 24, 28, 32, 35)):
        p = H[min(i, len(H) - 1)]; e = 1.0 - 0.09 * k; fl = []
        for an, c, w in ((90, 0.027, 0.0125), (210, 0.027, 0.0125), (330, 0.027, 0.0125)): b = math.radians(an); fl.append(_petala((0, 0, -0.001), (math.cos(b), math.sin(b), 0.05), c * e, w * e, br, (0, 0, 1), 0.08))
        for an in (20, 160): b = math.radians(an); fl.append(_petala((0, 0, 0.001), (math.cos(b), math.sin(b), 0.08), 0.031 * e, 0.021 * e, br, (0, 0, 1), 0.10))
        fl += [_petala((0, -0.001, 0.002), (0, -0.7, 0.7), 0.015 * e, 0.006, ro, (0, 0, 1), 0.5), _petala((0, 0, 0.002), (0.8, 0.1, 0.6), 0.010, 0.0045, ro, (0, 1, 0), 0.5), _petala((0, 0, 0.002), (-0.8, 0.1, 0.6), 0.010, 0.0045, ro, (0, 1, 0), 0.5), esfera(0.0028, am, n=10, m=6).mv(0, 0.001, 0.005)]
        q = p + np.array([0, -0.026, 0.016])
        ps += [tubo([tuple(p), tuple((p + q) / 2 + np.array([0, 0.004, 0.006])), tuple(q)], 0.0010, liso("8a9a5a", 0.6), 6, 4), junta(fl).ry(10 - 12 * k).mv(*q)]
    construir("f02_muda_4", ps)


# ------------------------------------------------------------------ brinquedos
def _flor(n, corta):
    """a mesma planta da muda, sem o vaso e assentada no chão (Jardim)"""
    global SEM_VASO, construir
    velho = construir; SEM_VASO = True
    construir = lambda nome, ps: velho("f02_flor_%d" % n, junta(ps).deforma(lambda v: v - [0, corta, 0]))
    try: globals()["f02_muda_%d" % n]()
    finally: SEM_VASO = False; construir = velho


@modelo
def f02_flor_1(): _flor(1, 0.075)


@modelo
def f02_flor_2(): _flor(2, 0.060)


@modelo
def f02_flor_3(): _flor(3, 0.030)


@modelo
def f02_flor_4(): _flor(4, 0.092)


@modelo
def f02_bola_praia():
    b = esfera(0.19, mt("bola", "bola_praia", rug=0.35, nor="plastico_nor", forca=0.4), n=48, m=26)
    v = torno([(0.0, 0), (0.007, 0, 0.001), (0.007, 0.006, 0.001), (0, 0.0065)], plastico("efe6d2"), 14).mv(0, 0.188, 0)
    construir("f02_bola_praia", junta(b.deforma(lambda v: v * np.array([1.02, 0.93, 1.02])), v.mv(0, -0.0135, 0)).rz(24).rx(12))


@modelo
def f02_blocos():
    g, ps = np.random.default_rng(6), []
    cs = ["c8402e", "2f6aa8", "e0ae34", "3f8a4e", "d8742c", "7a4a8a"]
    for i, (x, y, z, l) in enumerate(((-0.055, 0, 0.01, "O"), (0.012, 0, -0.012, "R"), (0.078, 0, 0.012, "I"), (-0.02, 0.06, 0.0, "B"), (0.046, 0.06, 0.004, "E"), (0.012, 0.12, 0.0, "L"))):
        t = ph("plywood", 0.25, "dcc090", 1.0); q = float(g.uniform(-12, 12))
        b = [caixa(0.058, 0.058, 0.058, t, 0.004)]
        for f in range(4): b.append(junta(prisma(ret(0.050, 0.050, 0.004), 0.0012, plastico(cs[(i + f) % 6]), 0.0005, 1, furos=[ret(0.040, 0.040, 0.003)]).mv(0, 0, 0.0285), texto("ORIBELA9"[(i + f * 3) % 8] if f else l, "LuckiestGuy.ttf", 0.026, 0.0012, plastico(cs[(i + f) % 6])).mv(0, 0, 0.0288)).ry(90 * f))
        ps.append(junta(b).ry(q).mv(x, y + 0.029, z))
    construir("f02_blocos", ps)


def _roda(r, e, mat, eixo):
    return junta(torno([(0, -e / 2), (r, -e / 2, 0.003), (r, e / 2, 0.003), (0, e / 2)], mat, 24), torno([(0, e / 2), (r * 0.35, e / 2, 0.001), (r * 0.35, e / 2 + 0.003, 0.001), (0, e / 2 + 0.003)], eixo, 14)).rx(90)


@modelo
def f02_trenzinho():
    az, ve, am, pr = plastico("2f6aa8", sujo=True), plastico("c8402e", sujo=True), plastico("e0ae34", sujo=True), plastico("2a2a2a")
    ps = [caixa(0.20, 0.016, 0.078, pr, 0.004).mv(0, 0.036, 0), torno([(0, 0), (0.030, 0, 0.004), (0.030, 0.105, 0.004), (0, 0.105)], az, 32).rz(-90).mv(-0.005, 0.076, 0), caixa(0.066, 0.092, 0.074, ve, 0.005).mv(-0.052, 0.09, 0), caixa(0.084, 0.010, 0.092, am, 0.004).mv(-0.052, 0.140, 0),
          torno([(0.010, 0), (0.010, 0.026), (0.018, 0.044, 0.003), (0.018, 0.050, 0.002), (0.012, 0.050), (0.010, 0.030)], ve, 22).mv(0.074, 0.102, 0), torno([(0, 0), (0.010, 0, 0.002), (0.010, 0.010, 0.004), (0, 0.014)], am, 16).mv(0.032, 0.104, 0), torno([(0, 0), (0.024, 0, 0.003), (0.024, 0.004, 0.002), (0, 0.004)], am, 24).rz(-90).mv(0.100, 0.076, 0)]
    for s in (-1, 1):
        ps.append(caixa(0.036, 0.034, 0.002, SOMBRA, 0.0008).mv(-0.052, 0.104, s * 0.0372))
        for x, r in ((-0.062, 0.030), (0.004, 0.021), (0.058, 0.021)): ps.append(_roda(r, 0.012, am if r > 0.025 else ve, pr).ry(0 if s > 0 else 180).mv(x, r, s * 0.045))
    for k in range(2):
        x0 = -0.215 - k * 0.165; c = (ve, plastico("3f8a4e", sujo=True))[k]
        ps += [caixa(0.14, 0.014, 0.076, pr, 0.004).mv(x0, 0.034, 0), prisma(ret(0.136, 0.072, 0.005), 0.05, c, 0.003, 2, furos=[ret(0.120, 0.056, 0.003)]).rx(-90).mv(x0, 0.040, 0), tubo([(x0 + 0.068, 0.034, 0), (x0 + 0.09, 0.034, 0)], 0.0035, metal("b0b0a8"), 8)]
        for s in (-1, 1):
            for x in (-0.045, 0.045): ps.append(_roda(0.019, 0.012, am, pr).ry(0 if s > 0 else 180).mv(x0 + x, 0.019, s * 0.044))
        g = np.random.default_rng(k)
        for i in range(5): ps.append(esfera(0.017, plastico(("e0ae34", "2f6aa8", "c8402e")[i % 3]), n=14, m=9).mv(x0 + float(g.uniform(-0.045, 0.045)), 0.062 + 0.012 * (i % 2), float(g.uniform(-0.016, 0.016))))
    construir("f02_trenzinho", ps)


@modelo
def f02_telefone_brinquedo():
    ve, az, am, br = plastico("c8402e", sujo=True), plastico("2f6aa8", sujo=True), plastico("e0ae34", sujo=True), plastico("efe6d2", sujo=True)
    c = fil([(-0.10, 0.0), (0.10, 0.0), (0.088, 0.085), (0.060, 0.125), (-0.060, 0.125), (-0.088, 0.085)], 0.020, 5)
    ps = [prisma(c, 0.15, ve, 0.014, 4).mv(0, 0.028, -0.075), prisma(ret(0.128, 0.086, 0.024), 0.004, br, 0.001, 1, topo=mt("cara", "tel_cara", rug=0.45)).mv(0, 0.078, 0.0745)]
    disco = [torno([(0, 0), (0.036, 0, 0.003), (0.036, 0.009, 0.003), (0, 0.010)], am, 36)]
    for k in range(10): a = k * TAU / 11; disco.append(torno([(0, 0), (0.0062, 0), (0.0062, 0.0004), (0, 0.0004)], SOMBRA, 12).mv(0.026 * math.cos(a), 0.0098, 0.026 * math.sin(a)))
    ps.append(junta(disco).rx(38).mv(0, 0.147, 0.030))
    for s in (-1, 1):
        ps.append(caixa(0.016, 0.034, 0.030, br, 0.005).mv(s * 0.050, 0.166, -0.034))
        for z in (-0.045, 0.045): ps.append(junta(_roda(0.030, 0.016, az, am)).ry(90 * s).mv(s * 0.104, 0.030, z))
    fo = [tubo([(-0.075, 0.186, -0.034), (-0.055, 0.204, -0.034), (0, 0.210, -0.034), (0.055, 0.204, -0.034), (0.075, 0.186, -0.034)], [0.013, 0.012, 0.0115, 0.012, 0.013], az, 14, 5)]
    for s in (-1, 1): fo.append(torno([(0, 0), (0.025, 0, 0.004), (0.024, 0.020, 0.008), (0, 0.026)], az, 24).mv(s * 0.080, 0.168, -0.034))
    P = helice((-0.082, 0.160, -0.034), (-0.108, 0.060, -0.050), 0.0085, 13, 9)
    construir("f02_telefone_brinquedo", [ps, fo, tubo(P, 0.0022, am, 6), tubo([(0, 0.05, 0.075), (0.01, 0.03, 0.12), (-0.02, 0.006, 0.17), (0.03, 0.005, 0.22)], 0.0018, liso("efe6d2", 0.9), 6, 5), esfera(0.012, am, n=16, m=10).mv(0.032, 0.012, 0.228)])


@modelo
def f02_mochila_infantil():
    vm, am, pr = (mt("pano_" + h, "lona", tinta=h, rug=0.95, nor="lona_nor", metros=0.35, forca=0.8) for h in ("c04a34", "e0b03c", "2a2a2a"))
    def corpo(v):
        t = (v[:, 1] + 0.14) / 0.28; v = v.copy(); v[:, 0] *= 1 - 0.14 * t ** 2; v[:, 2] *= 1.05 - 0.35 * t ** 2
        return v + 0.004 * np.stack([ruido(v * 22 + k, 9) for k in (0, 5, 11)], 1)
    a = subdivide(caixa(0.22, 0.28, 0.10, vm, 0.03, 4), 1).deforma(corpo).mv(0, 0.14, 0)
    b = subdivide(caixa(0.165, 0.12, 0.05, am, 0.016, 3), 1).deforma(lambda v: v + 0.002 * np.stack([ruido(v * 30 + k, 3) for k in (0, 5, 11)], 1)).mv(0, 0.082, 0.062)
    z = np.linspace(0, PI, 15)
    ps = [a, b, tubo([(0.098 * math.cos(t), 0.165 + 0.085 * math.sin(t), 0.050 - 0.012 * math.sin(t)) for t in z], 1, pr, perfil=ret(0.003, 0.009), cima=(0, 0, 1)), tubo([(-0.07, 0.142, 0.083), (0.0, 0.147, 0.088), (0.07, 0.142, 0.083)], 1, pr, perfil=ret(0.003, 0.008), sub=4, cima=(0, 0, 1)),
          tubo([(-0.028, 0.275, -0.012), (-0.022, 0.312, -0.012), (0.022, 0.312, -0.012), (0.028, 0.275, -0.012)], 1, vm, perfil=ret(0.004, 0.016), sub=5, cima=(0, 0, 1)), prisma(estrela(0.028, 0.013, 5, 0.003), 0.004, liso("f4ead0", 0.9), 0.0012, 2).mv(0, 0.078, 0.086), texto("009", "PatrickHand.ttf", 0.022, 0.0008, pr).mv(0, 0.215, 0.046)]
    for s in (-1, 1): ps.append(tubo([(s * 0.05, 0.255, -0.040), (s * 0.075, 0.23, -0.078), (s * 0.085, 0.14, -0.092), (s * 0.075, 0.05, -0.070), (s * 0.07, 0.025, -0.045)], 1, vm, perfil=ret(0.008, 0.034, 0.003), sub=5, cima=(0, 0, -1)))
    construir("f02_mochila_infantil", ps)


# ------------------------------------------------------------------ a barraca dela
@modelo
def f02_barraca():
    """canadense de duas águas, 2,1 x 1,5 x 1,25 m, porta (frente +Z) aberta e amarrada de um lado; saco de dormir e lanterna dentro"""
    lo = mt("lona", "lona", tinta="d8773a", rug=0.92, nor="lona_nor", metros=0.5, dupla=True, forca=0.8)
    ch = mt("lona_chao", "lona", tinta="3c4a44", rug=0.9, nor="lona_nor", metros=0.5, dupla=True, forca=0.8)
    H, Lx, Lz = 1.25, 0.78, 1.05
    ps = []
    def agua(s):
        def f(U, V):
            z = (U - 0.5) * 2 * Lz; k = np.sin(PI * U); b = 0.07 * k * np.sin(PI * V)       # a lona cede no meio
            x = s * Lx * (1 - V) - s * b; y = H * V - 0.045 * k * V ** 4 - 0.03 * np.sin(PI * V) * k
            x = x + s * 0.008 * np.sin(z * 9 + V * 5) * (1 - V); return np.stack([x, y + 0.004 * np.sin(z * 14 + V * 9), z * (1 + 0.02 * (1 - V))], -1)
        m = grade(f, 26, 14, lo, 0.0, ang=70)
        return m if s > 0 else m.vira()
    ps += [agua(1).vira(), agua(-1).vira()]
    # fundo fechado
    fu = grade(lambda U, V: np.stack([(U - 0.5) * 2 * Lx * (1 - V) * 0.995, H * V * 0.985, -Lz + 0.03 * np.sin(PI * V) * np.sin(PI * U)], -1), 12, 12, lo, ang=70); ps.append(fu)
    # porta: uma aba fechada, outra enrolada e amarrada
    ab = grade(lambda U, V: np.stack([-Lx * (1 - V) * (1 - U) * 0.99 - 0.02 * U, H * V * 0.98, Lz + 0.05 * np.sin(PI * V) * U + 0.012 * np.sin(U * 16)], -1), 12, 12, lo, ang=70); ps.append(ab)
    ro = tubo([(0.03, H * 0.95, Lz + 0.01), (0.27, H * 0.62, Lz + 0.045), (0.55, H * 0.26, Lz + 0.04), (0.74, 0.04, Lz + 0.02)], [0.018, 0.045, 0.052, 0.040], lo, 12, 6, uv=(1, 0.4)); ps.append(ro)
    for q in (0.42, 0.74): ps.append(tubo([(0.03 + 0.71 * q + 0.055 * math.cos(a), H * (0.95 - 0.93 * q) + 0.055 * math.sin(a), Lz + 0.045 + 0.055 * math.sin(a * 1.0) * 0.6) for a in np.linspace(0, TAU, 13)[:-1]], 0.005, liso("e8dcc0", 0.9), 6, fecha=True))
    ps.append(grade(lambda U, V: np.stack([(U - 0.5) * 2 * Lx, 0.006 + 0.004 * np.sin(U * 21) * np.sin(V * 17), (0.5 - V) * 2 * Lz], -1), 14, 18, ch, ang=70))
    # estacas, mastros e cordões
    al = metal("b8bab4"); co = liso("e8dcc0", 0.9)
    for s in (-1, 1): ps.append(tubo([(0, 0, s * (Lz - 0.02)), (0, H + 0.03, s * (Lz - 0.02))], 0.011, al, 12))
    for sx in (-1, 1):
        for z in (-Lz, 0, Lz):
            p = (sx * (Lx + 0.10), 0.0, z * 1.02); ps.append(tubo([(p[0] + sx * 0.02, 0.06, p[2]), (p[0] + sx * 0.012, 0.075, p[2]), (p[0], 0.066, p[2]), (p[0] - sx * 0.01, -0.02, p[2])], 0.004, al, 8, 3)); ps.append(tubo([(sx * Lx * 0.98, 0.02, z), (p[0], 0.05, p[2])], 0.0025, co, 6))
    for s in (-1, 1): ps.append(tubo([(0, H, s * Lz), (0, 0.03, s * (Lz + 0.62))], 0.0028, co, 6)); ps.append(tubo([(0, 0.06, s * (Lz + 0.64)), (0, -0.02, s * (Lz + 0.60))], 0.004, al, 8))
    # dentro
    sc = ph("denim_fabric", 0.35, "4a5a8a", 1.0)
    ps.append(subdivide(caixa(0.62, 0.11, 1.62, sc, 0.05, 3), 1).deforma(lambda v: v + np.stack([0 * v[:, 0], 0.018 * ruido(v * 6.0, 4) * (v[:, 1] > 0), 0 * v[:, 0]], 1)).mv(-0.30, 0.062, -0.12))
    ps.append(subdivide(caixa(0.42, 0.11, 0.26, ph("denim_fabric", 0.35, "d8ccb0", 1.0), 0.05, 3), 1).mv(-0.30, 0.13, -0.76))
    construir("f02_barraca", ps, centra=False)


rodar()
