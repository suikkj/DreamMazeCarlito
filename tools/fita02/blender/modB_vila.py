# -*- coding: utf-8 -*-
"""modB_vila.py — VILA (andar 3): sino, máquina de escrever, orelhão, janela."""
from modB_lib import *

BRONZE, BRONZE_CLARO = "ph|plastered_wall_04|0.6|d89a4c|0.42|0.72", "ph|plastered_wall_04|0.5|f2b866|0.3|0.8"
AZINHAVRE = "ph|plastered_wall_04|0.4|6a9a80|0.9|0.15"
FERRO_VELHO = "ph|concrete_floor_worn_001|0.4|8a7466|0.8|0.4"
MADEIRA_ESCURA = "ph|dark_wooden_planks|0.9|c8a888|1|0"


@modelo("f02_sino", 15000)
def sino(m):
    ey = 1.13
    s = m.obj("sino", (0, ey, 0)); sup = m.obj("suporte"); bad = m.obj("badalo", (0, 0.86, 0), pai="sino")
    fora = [(0.532, 0.05), (0.55, 0.058), (0.552, 0.075), (0.534, 0.115), (0.503, 0.165), (0.506, 0.172), (0.506, 0.180), (0.497, 0.186), (0.500, 0.193), (0.500, 0.201), (0.486, 0.21),
            (0.452, 0.28), (0.420, 0.36), (0.392, 0.45), (0.370, 0.54), (0.358, 0.60), (0.364, 0.606), (0.364, 0.616), (0.355, 0.622), (0.345, 0.70), (0.351, 0.706), (0.351, 0.716), (0.342, 0.722),
            (0.345, 0.729), (0.345, 0.737), (0.334, 0.743), (0.322, 0.80), (0.300, 0.845), (0.262, 0.885), (0.205, 0.908), (0.200, 0.925), (0.186, 0.932), (0.0, 0.935)]
    dentro = [(0.0, 0.862), (0.17, 0.855), (0.25, 0.82), (0.285, 0.74), (0.305, 0.60), (0.345, 0.45), (0.40, 0.30), (0.445, 0.19), (0.478, 0.11), (0.505, 0.058), (0.518, 0.05)]
    casco = torno(dentro + fora, 56, 28)
    casco = casco.pinta(lambda c, n: c[1] > 0.845 and n[1] > 0.2, AZINHAVRE)
    casco.m = [BRONZE if x is None else x for x in casco.m]
    r_c = [np.hypot(*casco.v[list(q)].mean(0)[[0, 2]]) for q in casco.f]
    for i, q in enumerate(casco.f):
        c = casco.v[list(q)].mean(0)
        if 0.05 < c[1] < 0.11 and r_c[i] > 0.52: casco.m[i] = BRONZE_CLARO                 # beiço polido pela batida
        elif (0.186 < c[1] < 0.194 or 0.722 < c[1] < 0.73) and r_c[i] > 0.33: casco.m[i] = AZINHAVRE
    s.add(casco)
    ys, rs = [p[1] for p in fora], [p[0] for p in fora]
    s.add(encurva_perfil(texto("AVE MARIA CHEIA DE GRAÇA", 0.050, 0.010, "cinzel", res=1).em(0, 0.661, 0), ys, rs, 0), BRONZE_CLARO)
    s.add(encurva_perfil(texto("ANNO DE 1907", 0.050, 0.010, "cinzel", res=1).em(0, 0.661, 0), ys, rs, 180), BRONZE_CLARO)
    cruz = extr([(-.012, -.10), (.012, -.10), (.012, .02), (.055, .02), (.055, .044), (.012, .044), (.012, .09), (-.012, .09), (-.012, .044), (-.055, .044), (-.055, .02), (-.012, .02)], 0.012, 0.003, 1)
    base = extr([(-.05, -.128), (.05, -.128), (.036, -.10), (-.036, -.10)], 0.012, 0.003, 1)
    for a in (0, 180): s.add(encurva_perfil((cruz + base).em(0, 0.46, 0), ys, rs, a), BRONZE_CLARO)
    for i in range(16):                                                                      # guirlanda de folhas
        f = extr([(0, -.018), (.010, -.006), (.012, .006), (0, .022), (-.012, .006), (-.010, -.006)], 0.008, 0.002, 1)
        s.add(encurva_perfil(f.em(0, 0.772, 0), ys, rs, 22.5 * i), BRONZE_CLARO)
    asa = cano([(0.135, 0.92, 0), (0.135, 1.045, 0), (0.0, 1.045, 0)], 0.021, 0.045, 5, 10)
    s.add(asa.roda(6), BRONZE); s.add(cil(0.055, 0.12, 0.01, 20).em(0, 0.985, 0), BRONZE)
    # cabeçote
    pf = [(-.66, 1.075), (.66, 1.075), (.66, 1.20, .02), (.47, 1.235, .05), (.33, 1.43, .06), (.16, 1.475, .08), (-.16, 1.475, .08), (-.33, 1.43, .06), (-.47, 1.235, .05), (-.66, 1.20, .02)]
    s.add(extr(arred([p if len(p) == 3 else (*p, .008) for p in pf], .008, 3, True), 0.22, 0.012, 2), MADEIRA_ESCURA)
    for x, top in ((-.60, 1.215), (.60, 1.215), (-.13, 1.478), (.13, 1.478), (-.27, 1.452), (.27, 1.452)):
        z = 0.115; c = varre(ret(0.05, 0.009), arred([(x, 1.066, z), (x, top + .004, z), (x, top + .004, -z), (x, 1.066, -z)], .014, 3, True), fecha=True, lado=(1, 0, 0), ang=50)
        s.add(c, FERRO_VELHO)
        for zz in (-1, 1):
            for yy in (1.10, top - .05): s.add(torno([(.013, 0), (.013, .008), (.009, .012), (0, .012)], 6, 25).rx(90 * zz).em(x, yy, zz * (z + .0045)), FERRO_VELHO)
    for q in (-1, 1): s.add(cil(0.024, 0.30, 0.004, 16).rz(90).em(q * .74, ey, 0), FERRO); s.add(cil(0.036, 0.02, 0.004, 6).rz(90).em(q * .672, ey, 0), FERRO_VELHO)
    # alavanca da corda
    s.add(ripa((.60, 1.21, 0), (.60, 1.29, -.02), .05, .012), FERRO_VELHO)
    s.add(varre(ret(.044, .012), arred([(.60, 1.20, -.09), (.60, 1.24, -.30), (.60, 1.18, -.66)], .12, 5), lado=(1, 0, 0), ang=50), FERRO_VELHO)
    s.add(tubo([(.60, 1.155 + .03 * cos(a), -.66 + .03 * sen(a)) for a in range(0, 360, 36)], .007, 6, fecha=True), FERRO)
    # badalo
    bad.add(tubo([(0, .87, 0), (0, .70, 0), (0, .40, 0), (0, .20, 0)], [.013, .017, .022, .028], 12), FERRO_VELHO)
    bad.add(torno([(0, -.025), (.020, -.022), (.026, .02), (.030, .055), (.055, .085), (.072, .125), (.066, .165), (.04, .20), (.028, .215), (0, .215)], 20, 60), FERRO_VELHO)
    bad.add(anel(.028, .009, 16, 8).rx(90).em(0, .865, 0), FERRO)
    # berço: dois barrotes com mancais
    for q in (-1, 1):
        x = q * .78
        sup.add(caixa(.15, .19, 1.0, .012, 2).em(x, ey - .145, 0), "ph|dark_wooden_planks|0.7|b89a7c|1|0")
        man = extr(arred([(-.11, -.05), (.11, -.05), (.11, -.028), (.052, -.022), (.052, .02), (.030, .052), (-.030, .052), (-.052, .02), (-.052, -.022), (-.11, -.028)], .008, 2, True), .07, .004, 1, [circ(.026, 16)])
        sup.add(man.ry(90).em(x, ey, 0), FERRO_VELHO)
        for z in (-.085, .085): sup.add(parafuso(.013, .012).em(x, ey - .028, z), FERRO)
        for z in (-.40, .40): sup.add(varre(ret(.045, .006), [(x + .078 * q, ey - .24, z), (x + .078 * q, ey - .047, z), (x - .078 * q, ey - .047, z), (x - .078 * q, ey - .24, z)], lado=(0, 0, 1), mitra=True), FERRO_VELHO)


# ------------------------------------------------------------------ máquina de escrever
textura("teclas", "teclas.png", rug=0.35)
CORPO = "liso|2c3430|0.35|0.4|0"
TECLAS = ["1234567890-=", "QWERTYUIOP´", "ASDFGHJKLÇ~", "ZXCVBNM,.;/", "@*§+"]


def tecla(c, r=0.0088):
    i = "".join(TECLAS).index(c); u, v = i % 8, i // 8
    topo = disco(r * .86, 14).uv_plano(caixa_uv=(u / 8 + .008, 1 - (v + 1) / 6 + .010, (u + 1) / 8 - .008, 1 - v / 6 - .010)).rx(-90).em(0, .0008, 0).mat("teclas")
    aro = torno([(r * .55, -.003), (r, -.0016), (r * 1.04, .0004), (r * .95, .0016), (r * .84, .0008)], 14, 60).mat(CROMO)
    return topo + aro


@modelo("f02_maquina_escrever", 14000)
def maquina(m):
    g = m.obj("corpo"); c = m.obj("carro", (0, .232, -.075))
    # base e laterais
    g.add(caixa(.300, .020, .335, .006, 2).em(0, .022, 0), CORPO)
    for x in (-1, 1):
        for z in (-1, 1): g.add(torno([(0, 0), (.013, 0), (.015, .003), (.011, .013), (0, .013)], 12), BORRACHA) if False else g.add(torno([(0, 0), (.013, 0), (.015, .003), (.011, .013), (0, .013)], 12).em(x * .125, 0, z * .14), BORRACHA)
    lado = arred([(-.165, .012), (.165, .012), (.168, .046, .008), (.085, .070, .02), (.052, .118, .02), (.022, .170, .022), (-.030, .186, .01), (-.150, .186, .012), (-.168, .165, .01)], .006, 3, True)
    furo = arred([(-.125, .062), (.040, .062), (.004, .140), (-.125, .140)], .014, 3, True)
    for x in (-1, 1): g.add(extr(lado, .014, .004, 2, [furo[::-1]]).ry(-90).em(x * .150, 0, 0).esp("z"), CORPO)
    g.add(caixa(.290, .165, .008, .003, 1).em(0, .10, -.163), CORPO)
    for i in range(9): g.add(caixa(.20, .004, .004, .0012, 1).em(0, .060 + i * .010, -.168), PRETO)
    g.add(caixa(.292, .010, .13, .004, 2).em(0, .183, -.090), CORPO)
    # capota da frente com o arco dos tipos
    arco = [(.082 * cos(a), .182 + -.082 * sen(a) * .86) for a in range(0, 181, 12)]
    esc = [(-.146, .188), (-.146, .108), (.146, .108), (.146, .188)] + arco
    capa = extr(arred(esc[:4], .006, 2) + arco, .006, .0022, 1)
    g.add(capa.rx(-24).em(0, .018, .098), CORPO)
    g.add(tubo([(.084 * cos(a), .182 - .084 * sen(a) * .86, .0045) for a in range(0, 181, 12)], .0026, 6).rx(-24).em(0, .018, .098), CROMO)
    nome = texto("JAÇANÃ", .0125, .0012, "limelight", res=1).em(0, .1235, .0032).rx(-24).em(0, .018, .098); g.add(nome, OURO)
    for q in (-1, 1): g.add(tubo([(q * .060, .122, .0034), (q * .132, .122, .0034)], .0008, 4).rx(-24).em(0, .018, .098), OURO)
    # cesta de tipos: 40 hastes num meio-funil
    for i in range(40):
        a = -88 + 176 * i / 39
        h = caixa(.0015, .0050, .060, 0).em(0, 0, .030) + caixa(.0046, .0075, .0105, .0008, 1).em(0, .0012, .0625)
        g.add(h.rx(-17).em(0, .1405, .020).ry(a).esc(1.08, 1, .88).em(0, 0, -.022), "liso|9aa0a2|0.32|0.75|0")
    g.add(torno([(.012, .126), (.030, .128), (.034, .138), (.028, .146), (.012, .148)], 24, 40, arco=200, ini=-100).esc(1.08, 1, .9).em(0, 0, -.022), FERRO)
    g.add(torno([(.098, .118), (.103, .120), (.103, .150), (.099, .150)], 28, 40, arco=184, ini=-92).esc(1.06, 1, .86).em(0, 0, -.022), PRETO)
    g.add(caixa(.215, .004, .10, 0).em(0, .118, .02), PRETO)
    # carretéis e fita
    for q in (-1, 1):
        g.add(torno([(.030, 0), (.0315, .002), (.0315, .013), (.029, .016), (.012, .017), (.010, .022), (.004, .024), (0, .024)], 24, 35).em(q * .108, .187, -.028), CORPO)
        g.add(anel(.0308, .0012, 28, 6).em(q * .108, .1965, -.028), CROMO); g.add(torno([(.009, 0), (.009, .004), (0, .005)], 10, 40).em(q * .108, .208, -.028), CROMO)
        g.add(varre(ret(.0008, .011), curva([(q * .088, .199, -.052), (q * .050, .204, -.054), (q * .014, .211, -.0525)], 4), lado=(0, 0, 1)), "liso|241a1c|0.8|0|0")
        g.add(cano([(q * .072, .184, -.050), (q * .072, .206, -.052)], .0018, 0, 1, 6), CROMO)
    g.add(caixa(.030, .014, .0015, .0005, 1).em(0, .211, -.0522), "liso|5a1c1c|0.8|0|0"); g.add(caixa(.034, .003, .003, .0008, 1).em(0, .2015, -.0515), CROMO)
    # teclado
    linhas = [(TECLAS[0], .1035, .078, -.129), (TECLAS[1], .0905, .099, -.1235), (TECLAS[2], .0775, .120, -.1175), (TECLAS[3], .0645, .141, -.1115)]
    for t, y, z, x0 in linhas:
        for i, ch in enumerate(t):
            x = x0 + i * .0234
            if x > .132: continue
            g.add(tecla(ch).rx(9).em(x, y, z)); g.add(ripa((x, y - .002, z), (x * .96, .058, z - .012), .0035, .0016, bis=0), FERRO)
    for x, z, w in ((-.137, .141, .017), (.142, .141, .0), (-.1405, .1195, .010)):
        if w: g.add(extr(ret(w + .006, .0165, .006, 3), .004, .0014, 1).rx(-81).em(x - .001, .0655 if z > .13 else .078, z), "teclas_escuras" if False else "liso|1a1a1a|0.3|0|0")
    g.add(caixa(.150, .009, .0125, .004, 2).em(0, .0525, .160), "liso|1a1a1a|0.3|0|0")
    for q in (-1, 1): g.add(ripa((q * .055, .049, .158), (q * .055, .030, .140), .006, .002, bis=0), FERRO)
    g.add(caixa(.282, .012, .010, .003, 1).em(0, .036, .162), CORPO)
    g.add(caixa(.270, .003, .085, 0).em(0, .040, .11), PRETO)
    # trilho
    g.add(caixa(.286, .008, .012, .002, 1).em(0, .192, -.112), "liso|9aa0a2|0.3|0.8|0"); g.add(caixa(.286, .006, .010, .002, 1).em(0, .191, -.055), "liso|9aa0a2|0.3|0.8|0")
    # carro
    y, z = .232, -.075
    c.add(cil(.0205, .286, .0015, 28, 1).rz(90).em(0, y, z), "liso|1d1d1e|0.62|0|0")
    for q in (-1, 1):
        c.add(torno(arred([(0, 0), (.0165, 0), (.0185, .004), (.0185, .018), (.014, .022), (0, .022)], .002, 2), 24, 30, onda=lambda t, r, yy: (r * (1 + (.045 * math.sin(math.radians(t * 16)) if .003 < yy < .019 else 0)), yy)).rz(-90 * q).em(q * .158, y, z), "liso|171717|0.35|0|0")
        c.add(cil(.005, .020, .001, 10, 1).rz(90).em(q * .152, y, z), CROMO)
        pl = extr(arred([(-.052, -.034), (.026, -.034), (.030, -.004), (.018, .024), (-.020, .030), (-.052, .010)], .008, 3, True), .007, .002, 1).ry(-90).esp("z") if False else extr(arred([(-.030, -.034), (.046, -.034), (.052, .010), (.024, .032), (-.012, .026), (-.028, .004)], .008, 3, True), .007, .002, 1).ry(90)
        c.add(pl.em(q * .1455, y, z), CORPO)
    c.add(caixa(.288, .010, .058, .002, 1).em(0, y - .030, z - .008), "liso|3a3f3d|0.4|0.6|0")
    c.add(caixa(.276, .058, .003, .001, 1).rx(-24).em(0, y + .030, z - .045), CORPO)                 # mesa do papel
    c.add(caixa(.276, .004, .010, .001, 1).rx(-24).em(0, y + .0005, z - .032), CROMO)
    c.add(caixa(.014, .022, .010, .002, 1).rx(-24).em(-.088, y + .040, z - .043), CROMO)
    c.add(tubo([(-.140, y + .010, z + .018), (-.140, y + .030, z + .010), (.140, y + .030, z + .010), (.140, y + .010, z + .018)], .0022, 8), CROMO)
    for x in (-.070, .070): c.add(cil(.0055, .016, .001, 12, 1).rz(90).em(x, y + .029, z + .0105), BORRACHA)
    c.add(caixa(.270, .006, .0012, 0).em(0, y + .012, z + .0215), "liso|c9ccc8|0.3|0.6|0")
    for i in range(28): c.add(caixa(.0007, .0022 if i % 5 else .0040, .0004, 0).em(-.1215 + i * .009, y + .0125, z + .0223), PRETO)
    c.add(varre(ret(.009, .0032, .001, 1), curva([(-.150, y + .016, z + .010), (-.176, y + .020, z + .040), (-.186, y + .016, z + .078), (-.178, y + .010, z + .108)], 5), ang=60), CROMO)   # alavanca de retorno
    c.add(cil(.0085, .006, .0015, 14).em(-.150, y + .016, z + .008), CROMO)
    for q in (-1, 1): c.add(caixa(.010, .012, .020, .002, 1).em(q * .118, y + .036, z - .056), CROMO)


# ------------------------------------------------------------------ orelhão
textura("orelhao_adesivo", "orelhao_adesivo.png", rug=0.5); textura("orelhao_rotulo", "orelhao_rotulo.png", rug=0.5)
FIBRA_L, FIBRA_A = "ph|plastered_wall_04|0.9|ff7a1e|0.42|0", "ph|plastered_wall_04|0.9|2f62b0|0.45|0"


@modelo("f02_orelhao", 15000)
def orelhao(m):
    g = m.obj("orelhao"); C = np.array([0, 1.625, 0.0]); n = np.array([0, -sen(25), cos(25)]); up = np.array([0, cos(25), sen(25)]); h = .13
    def raio(d, e):
        b = np.where(d[..., 1] > 0, .575, .60); a = .475 + .035 * np.clip(-d[..., 1], -1, 1); cz = np.where(d[..., 2] > 0, .56, .50)
        return 1 / np.sqrt((d[..., 0] / (a + e)) ** 2 + (d[..., 1] / (b + e)) ** 2 + (d[..., 2] / (cz + e)) ** 2)
    def ponto(U, V, e, hh=h):
        th = U * 2 * np.pi; lat = np.cos(th)[..., None] * np.array([1.0, 0, 0]) + np.sin(th)[..., None] * up
        lo, hi = np.zeros_like(U), np.full_like(U, np.pi)
        for _ in range(40):
            md = (lo + hi) / 2; d = -np.cos(md)[..., None] * n + np.sin(md)[..., None] * lat; q = raio(d, e) * (d @ n); lo = np.where(q < hh, md, lo); hi = np.where(q < hh, hi, md)
        ph_ = lo * V; d = -np.cos(ph_)[..., None] * n + np.sin(ph_)[..., None] * lat
        return C + d * raio(d, e)[..., None]
    fora = superficie(lambda U, V: ponto(U, V, 0), 48, 18, fecha_u=True, vira=True); dentro = superficie(lambda U, V: ponto(U, V, -.014), 48, 18, fecha_u=True)
    if volume(fora) < 0: fora = fora.vira()
    if volume(dentro) > 0: dentro = dentro.vira()
    g.add(fora, FIBRA_L); g.add(dentro, FIBRA_A)
    th = np.arange(48) / 48; bd = ponto(th, np.ones(48), -.007)
    g.add(tubo([tuple(p) for p in bd], .019, 8, fecha=True, ang=180), FIBRA_A)                          # beiço
    for v0 in (.80, .885): g.add(tubo([tuple(p) for p in ponto(th, np.full(48, v0), .001)], .006, 6, fecha=True, ang=180), FIBRA_A)
    # adesivos redondos assentados no casco
    for q in (-1, 1):
        dk = disco(.13, 28, 4).uv_plano(); d0 = np.array([q * .80, .16, -.40]); d0 /= np.linalg.norm(d0); x = np.cross([0, 1, 0], d0); x /= np.linalg.norm(x); y = np.cross(d0, x)
        P = C + d0 * raio(d0[None], 0)[0] + dk.v[:, :1] * x + dk.v[:, 1:2] * y; D = P - C; D /= np.linalg.norm(D, axis=1, keepdims=True)
        g.add(dk._novo(C + D * (raio(D, 0) + .0025)[:, None]), "orelhao_adesivo")
    # poste
    cz = "ph|plastered_wall_04|0.6|b8c0c4|0.55|0.2"
    g.add(tubo([(0, .012, -.30), (0, 1.80, -.30)], .045, 20), cz); g.add(torno(arred([(0, 1.80), (.047, 1.80), (.040, 1.82), (0, 1.83)], .004, 2), 20).em(0, 0, -.30), cz)
    g.add(extr(ret(.26, .26, .02, 3), .016, .003, 1).rx(-90).em(0, .008, -.30), cz); g.add(torno([(.045, .016), (.075, .016), (.048, .05)], 20, 50).em(0, 0, -.30), cz)
    for x in (-1, 1):
        for z in (-1, 1): g.add(parafuso(.013, .012).em(x * .095, .016, -.30 + z * .095), FERRO)
    for y in (1.16, 1.86):                                                                               # abraçadeiras
        g.add(torno([(.045, -.03), (.055, -.028), (.055, .028), (.045, .03)], 20, 40).em(0, y, -.30), FERRO)
    g.add(ripa((0, 1.86, -.34), (0, 1.88, -.475), .10, .012), FERRO); g.add(ripa((-.17, 1.13, -.28), (.17, 1.13, -.28), .05, .012, (0, 0, 1)), FERRO)
    # telefone
    tz, ty = -.115, 1.50; az, pt = "ph|plastered_wall_04|0.5|5a7088|0.4|0.45", "liso|15171a|0.4|0|0"
    g.add(caixa(.36, .50, .012, .003, 1).em(0, ty, tz - .115), INOX_SUJO); g.add(caixa(.12, .30, .035, .003, 1).em(0, ty, tz - .137), FERRO)
    perfil = arred([(-.105, -.20), (.070, -.20), (.082, -.12), (.082, .07), (.040, .20), (-.105, .20)], .018, 3, True)       # (z, y) lateral
    g.add(extr([(-a, b) for a, b in perfil], .27, .008, 2).ry(90).em(0, ty, tz), az)
    fr = tz + .082
    g.add(caixa(.158, .155, .006, .002, 1).em(.040, ty - .045, fr + .002), INOX)
    for i in range(12):
        g.add(caixa(.030, .024, .010, .004, 2).em(.040 + (i % 3 - 1) * .042, ty + .012 - (i // 3) * .035, fr + .008), CROMO)
    for i, ch in enumerate("123456789*0#"): g.add(texto(ch, .013, .0012, "barlow", res=1).em(.040 + (i % 3 - 1) * .042, ty + .012 - (i // 3) * .035, fr + .0135), PRETO)
    g.add(caixa(.13, .036, .005, .002, 1).em(.040, ty + .055, fr + .001), pt); g.add(caixa(.112, .022, .003, .001, 1).em(.040, ty + .055, fr + .0035), "liso|6f7a48|0.25|0|0")
    topo = lambda ma: ma.rx(-17.9).em(0, ty + .135, tz + .0615)
    g.add(topo(rosto(ret(.15, .105)).uv_plano().em(.030, 0, .0012)), "orelhao_rotulo"); g.add(topo(caixa(.022, .058, .008, .003, 1).em(-.075, .012, 0)), INOX); g.add(topo(caixa(.0035, .034, .010, 0).em(-.075, .012, 0)), pt)
    g.add(caixa(.075, .055, .012, .004, 2).em(.075, ty - .162, fr - .002), INOX); g.add(caixa(.055, .036, .006, .002, 1).em(.075, ty - .162, fr + .006), pt)   # devolução
    g.add(torno([(0, 0), (.013, 0), (.013, .006), (.010, .008), (0, .008)], 14).rx(90).em(-.105, ty - .165, fr - .004), CROMO)
    # gancho e fone
    fx = -.168
    for y in (.085, -.085): g.add(extr(arred([(-.036, -.018), (.036, -.018), (.036, .018), (.018, .018), (.018, -.002), (-.018, -.002), (-.018, .018), (-.036, .018)], .004, 2, True), .030, .003, 1).rx(-90).em(fx, ty + .04 + y, tz + .035), INOX)
    g.add(caixa(.05, .25, .05, .006, 2).em(fx + .012, ty + .04, tz - .015), az)
    fo = m.obj("fone", (fx, ty + .125, tz + .072)); fz = tz + .072
    fo.add(varre([(a * .017, b * .013) for a, b in circ(1, 14)], curva([(fx, ty - .070, fz - .004), (fx, ty - .040, fz + .016), (fx, ty + .04, fz + .024), (fx, ty + .120, fz + .016), (fx, ty + .150, fz - .004)], 4), lado=(1, 0, 0), ang=60), pt)
    for y in (-.062, .142): fo.add(torno(arred([(0, -.022), (.026, -.022), (.030, -.004), (.024, .012), (0, .014)], .004, 2), 20).rx(90).em(fx, ty + y, fz - .002), pt); fo.add(torno([(0, 0), (.017, 0), (.015, .002)][::-1], 16).rx(-90).em(fx, ty + y, fz - .0245), INOX)
    g.add(tubo(curva([(fx, ty - .078, fz - .002), (fx - .004, ty - .16, fz + .004), (fx + .02, ty - .27, fz - .004), (fx + .075, ty - .295, tz + .02), (fx + .095, ty - .24, tz + .01), (fx + .098, ty - .195, tz + .008)], 6), .0062, 8), "liso|8f9496|0.35|0.75|0")


# ------------------------------------------------------------------ janela de guilhotina
textura("cortina", rug=0.95, cor="efe6d0", dupla=True)


@modelo("f02_janela_vila", 9000)
def janela(m):
    g = m.obj("janela"); f = m.obj("folha", (0, .74, .012)); v = m.obj("vidros"); ct = m.obj("cortina")
    P = "ph|black_painted_planks|0.6|ffffff|0.9|0"; W, H = 1.10, 1.40
    e = .06
    for q in (-1, 1): g.add(caixa(e, H - .05, .13, .006, 2).em(q * (W / 2 - e / 2), H / 2 + .02, 0), P)
    g.add(caixa(W, .07, .13, .006, 2).em(0, H - .035, 0), P); g.add(caixa(W + .06, .035, .045, .008, 2).em(0, H - .012, .062), P)
    g.add(caixa(W + .10, .045, .20, .010, 2).em(0, .0225, .035), P); g.add(caixa(W - .02, .03, .13, .004, 1).em(0, .056, 0), P)
    for q in (-1, 1):
        for z in (.052, .006, -.040): g.add(caixa(.014, H - .13, .012, .002, 1).em(q * (W / 2 - e - .006), H / 2 + .02, z), P)
    iw = W - 2 * e - .012
    def folha(o, vo, y0, y1, z):
        t = .042; c = (y0 + y1) / 2; hh = y1 - y0
        for q in (-1, 1): o.add(caixa(t, hh, .032, .005, 2).em(q * (iw / 2 - t / 2), c, z), P)
        for y in (y0 + t / 2, y1 - t / 2): o.add(caixa(iw - 2 * t + .004, t, .032, .005, 2).em(0, y, z), P)
        for x in (-iw / 6 + .007, iw / 6 - .007): o.add(caixa(.018, hh - 2 * t + .004, .024, .004, 1).em(x, c, z), P)
        o.add(caixa(iw - 2 * t + .004, .018, .024, .004, 1).em(0, c, z), P)
        vo.add(caixa(iw - 2 * t + .01, hh - 2 * t + .01, .004, 0).em(0, c, z), "vidro|a9c2c42c")
    folha(g, v, .71, H - .07, -.017); folha(f, f, .072, .752, .029)
    for q in (-1, 1): f.add(cano([(q * .22 - .03, .092, .044), (q * .22 - .03, .092, .062), (q * .22 + .03, .092, .062), (q * .22 + .03, .092, .044)], .004, .008, 3, 8), LATAO)
    g.add(torno([(0, 0), (.018, 0), (.018, .006), (.010, .010), (0, .011)], 14).em(0, .755, .028), LATAO); g.add(caixa(.034, .005, .010, .002, 1).em(.012, .765, .028), LATAO)
    # varão e cortinas
    g.add(cil(.009, W - .03, .002, 12).rz(90).em(0, H - .085, -.085), LATAO)
    for q in (-1, 1): g.add(esfera(.016, 12, 8).em(q * (W / 2 - .012), H - .085, -.085), LATAO); g.add(cano([(q * (W / 2 - .03), H - .06, -.05), (q * (W / 2 - .03), H - .06, -.085), (q * (W / 2 - .03), H - .085, -.085)], .005, .006, 2, 6), LATAO)
    def pano(q):
        def fn(U, V):
            aberto = .40 + .055 * np.sin(V * 2.2) ; x0 = q * (W / 2 - .045); x = x0 - q * U * aberto
            am = .012 + .014 * V; z = -.085 + am * np.sin(U * 2 * np.pi * 7.5 + .7 * np.sin(V * 3) + q) + .006 * ruido(U * 5, V * 3, 0, 3)
            y = H - .072 - V * (1.22 + .008 * np.sin(U * 2 * np.pi * 7.5)); return np.stack([x + .010 * ruido(U * 4, V * 4, 1.0), y, z], -1)
        return superficie(fn, 60, 10)
    for q in (-1, 1): p = pano(q); ct.add(p + p.vira(), "cortina")
    for q in (-1, 1): ct.add(superficie(lambda U, V: np.stack([q * (W / 2 - .045 - U * .43), H - .060 - V * .05, -.085 + .0135 * np.sin(U * 2 * np.pi * 7.5 + q) * np.sign(.5 - 0)], -1), 40, 1, .001), "cortina")
