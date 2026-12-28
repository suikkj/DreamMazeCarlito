# -*- coding: utf-8 -*-
"""f01_modelos.py (Blender)  Modelos da Fita 01 nova, primeiro andar (o túnel). Usa a biblioteca da Fita 02 (modB_lib).
  bash C:/dm-work/f02/bl01.sh [nome,nome...]      sem nomes = todos -> assets/fita01/mod/"""
import sys, os, traceback
A = os.path.dirname(os.path.abspath(__file__)); PR = os.path.abspath(os.path.join(A, "..", "..", ".."))
os.environ["MODB_SAIDA"] = PR + "/assets/fita01/mod"; sys.path.insert(0, PR + "/tools/fita02/blender"); sys.dont_write_bytecode = True
from modB_lib import *
import modB_lib as L

CREME, VERDE = "liso|d3cbb2|0.36|0.05|0", "liso|3d7748|0.36|0.05|0"
FORRO, PLAST, PLAST2 = "phn|dirty_carpet|0.7|4c483e|1|0", "liso|27282b|0.72|0|0", "liso|4c483f|0.78|0|0"
TECIDO, CHAPA, CINTO = "ph|denim_fabric|0.45|a89a7e|1|0", "liso|5d6062|0.5|0.55|0", "liso|1b1b1f|0.75|0|0"
VID, ACESO_V, ACESO_A = "vidro|1e2c2a30", "liso|9df0b0|0.5|0|1.6", "liso|ffb24a|0.5|0|1.8"
CONC, CONC2, AZUL_ = "ph|concrete_wall_008|3|b4ac9e|1|0", "ph|concrete_floor_worn_001|2.2|b0aaa0|1|0", "ph|long_white_tiles|1.3|d3c9a6|0.8|0"
AMAR, LARANJA, VERM = "liso|d2a52a|0.55|0|0", "liso|dd6a1c|0.42|0|0", "liso|a62a20|0.42|0.1|0"
ZINCO, ACO_PINT, OXID = "ph|metal_plate_02|0.8|b9bcbc|0.8|0.4", "ph|green_metal_rust|1.6|c8cfc4|1|0.2", "ph|rusty_metal_02|1.2|b89a86|1|0.2"
PLACA = "CAM-2051"


def _lat(poly, prof, x=0.0): return extr(poly, prof).ry(-90).em(x, 0, 0)      # polígono (z, y) extrudado em x


# ================================================================== a van
_Z = [-2.80, -2.77, -2.70, -2.58, -2.46, -2.30, -2.10, -1.90, -1.72, -1.60, -1.40, -0.9, -0.2, 0.8, 1.7, 2.35, 2.62, 2.74, 2.80]
_YL = [.46, .60, .74, .92, 1.10, 1.17, 1.36, 1.56, 1.75]
def _topo(z): return float(np.interp(z, [-2.80, -2.77, -2.70, -2.58, -2.46, -1.72, -1.60, -1.40, -.9, 1.7, 2.62, 2.74, 2.80], [.84, .93, 1.02, 1.09, 1.13, 1.93, 1.985, 2.02, 2.045, 2.05, 2.03, 1.99, 1.93]))
def _fundo(z): return float(np.interp(z, [-2.80, -2.6, -2.2, 2.3, 2.80], [.44, .37, .32, .32, .42]))
def _meia(z): return float(np.interp(z, [-2.80, -2.70, -2.5, -2.2, -1.6, 2.3, 2.7, 2.80], [.86, .94, .99, 1.02, 1.04, 1.04, 1.02, .98]))
def _lado(y, w=1.04): return w - .125 * max(0.0, (y - 1.17) / .80) ** 1.35 - .05 * max(0.0, (.60 - y) / .28) ** 2


def _secao(z, d=0.0):
    b, t, w = _fundo(z) + d, _topo(z) - d, _meia(z) - d; r = min(.15, (t - b) * .32); lim = t - r; n = len(_YL)
    ys = [max(y, b + .05 + .004 * i) for i, y in enumerate(_YL)]; ys = [min(y, lim - .004 * (n - i)) for i, y in enumerate(ys)]; cx = _lado(lim, w) - r
    D = [(0, b), (w * .5, b), (_lado(b, w) - .06, b), (_lado(b + .035, w), b + .035)] + [(_lado(y, w), y) for y in ys] + [(cx + r * cos(a), lim + r * sen(a)) for a in (0, 22, 45, 68, 90)] + [(cx * .62, t + .012), (cx * .28, t + .018), (0, t + .02)]
    return [(x, y, z) for x, y in D + [(-x, y) for x, y in D[1:-1]][::-1]]


P_FRENTE = [(-2.06, .42), (-1.05, .42), (-1.05, 1.89), (-1.60, 1.89), (-2.06, 1.36)]; J_FRENTE = [(-1.97, 1.21), (-1.14, 1.21), (-1.14, 1.80), (-1.56, 1.80), (-1.97, 1.36)]
P_CORRER = [(-.97, .42), (.68, .42), (.68, 1.88), (-.97, 1.88)]; J_CORRER = [(-.86, 1.21), (.57, 1.21), (.57, 1.80), (-.86, 1.80)]; J_TRAS = [(.80, 1.21), (2.44, 1.21), (2.44, 1.80), (.80, 1.80)]
P_BAU = [(.006, .48), (.90, .48), (.90, 1.20), (.80, 1.88), (.006, 1.88)]; J_BAU = [(.10, 1.24), (.80, 1.24), (.74, 1.78), (.10, 1.78)]; PARA = [(-.88, 1.17), (.88, 1.17), (.80, 1.85), (-.80, 1.85)]
RODAS_Z = (-1.74, 1.62)


def _r(p, r=.05): return arred(p, r, 3, True)


def _carcaca(pinta=CREME, faixa=VERDE, dentro=FORRO):
    """casca com vãos: (casca, {nome: folha}). Folhas: porta_m (motorista), porta_p, porta_c (de correr), bau_E, bau_D"""
    c = corta(loft([_secao(z) for z in _Z], ang=38), loft([_secao(z, .045) for z in [-2.72] + [z for z in _Z if -2.70 < z < 2.70] + [2.735]], ang=38), 38); F = {}
    for z in RODAS_Z:
        for s in (-1, 1): c = corta(c, cil(.43, .50, 0, 28).rz(90).em(s * 1.0, .35, z), 38)
    def folha(nome, corpo, vao):
        nonlocal c
        F[nome] = cruza(c, corpo, 38); c = corta(c, vao, 38)
    for s, n in ((-1, "porta_m"), (1, "porta_p")): folha(n, _lat(recuo(ccw(P_FRENTE), .005), .7, s * 1.0), _lat(P_FRENTE, .7, s * 1.0))
    folha("porta_c", _lat(recuo(ccw(P_CORRER), .005), .7, 1.0), _lat(P_CORRER, .7, 1.0))
    for s, n in ((-1, "bau_E"), (1, "bau_D")): p = [(s * x, y) for x, y in P_BAU]; folha(n, extr(recuo(ccw(p), .005), .5).em(0, 0, 2.80), extr(p, .5).em(0, 0, 2.80))
    for n, s, j in (("porta_m", -1, J_FRENTE), ("porta_p", 1, J_FRENTE), ("porta_c", 1, J_CORRER)): F[n] = corta(F[n], _lat(_r(j), .8, s * 1.0), 38)
    c = corta(c, _lat(_r(J_CORRER), .8, -1.0), 38)
    for s in (-1, 1): c = corta(c, _lat(_r(J_TRAS), .8, s * 1.0), 38); n = "bau_E" if s < 0 else "bau_D"; F[n] = corta(F[n], extr(_r([(s * x, y) for x, y in J_BAU]), .8).em(0, 0, 2.80), 38)
    c = corta(c, extr(_r(PARA, .07), 1.50).em(0, 0, -2.31), 38)
    def cor(q):
        q = q.mat(pinta).pinta(lambda p, n: .60 < p[1] < .92 and abs(n[0]) > .7, faixa).pinta(lambda p, n: p[1] < .60 and n[1] < .5, PLAST if pinta == CREME else pinta)
        return q.pinta(lambda p, n: (p[0] * n[0] + (p[1] - (_fundo(p[2]) + _topo(p[2])) / 2) * n[1] < -.05 and abs(n[2]) < .8) or (abs(n[2]) >= .8 and n[2] * p[2] < 0 and abs(p[2]) > 2.6), dentro)
    return cor(c), {n: cor(q) for n, q in F.items()}


def _vidro_lat(j, s, rec=.022):
    q = rosto(_r(j)); r = q._novo(np.stack([s * (np.array([_lado(y) for y in q.v[:, 1]]) - rec), q.v[:, 1], q.v[:, 0]], 1)); return r if s < 0 else r.vira()
def _vidro_para(): q = rosto(_r(PARA, .07)); return q._novo(np.stack([q.v[:, 0], q.v[:, 1], -2.46 + (q.v[:, 1] - 1.13) / .80 * .74 + .030], 1)).vira()


def _roda(x, z, s, pneu=True, y=.33):
    aro = torno([(0, .02), (.07, .02), (.085, .045), (.15, .03), (.185, .055), (.205, .085), (.215, .09), (.215, -.09), (.19, -.09), (.18, -.05), (0, -.05)], 28).mat("liso|a9a79c|0.45|0.4|0"); por_ = junta([cil(.012, .02, .003, 6).em(.10 * cos(a), .035, .10 * sen(a)) for a in range(0, 360, 72)]).mat(FERRO); p = [aro, por_]
    if pneu: p.append(torno([(.205, -.095), (.30, -.105), (.325, -.085), (.332, -.05), (.332, .05), (.325, .085), (.30, .105), (.205, .095)], 32).mat(BORRACHA)); p.append(junta([caixa(.012, .19, .035, .003, 1).em(.331, 0, 0).ry(a) for a in range(0, 360, 12)]).mat(BORRACHA))
    return junta(p).rz(-90 * s).em(x, y, z)


CAMA = [(-.50, .02), (-.46, .12), (-.36, .19), (-.27, .23), (-.21, .34), (-.12, .26), (.02, .31), (.18, .26), (.30, .15), (.37, .02), (.40, -.10), (.36, -.22), (.27, -.27), (.19, -.22), (.18, -.13), (.24, -.10), (.27, -.15), (.24, -.19), (.27, -.21), (.32, -.16), (.31, -.06), (.24, -.02), (.12, -.05), (.10, -.19), (.03, -.19), (.03, -.07), (-.16, -.07), (-.18, -.19), (-.25, -.19), (-.25, -.05), (-.38, -.04)]
def _cama(t, prof): return extr([(x * t, y * t) for x, y in CAMA], prof)


def _banco(x, z, w=.50, h=.62):
    return [almofada(w, .17, .52, .05, .35).em(x, .845, z).mat(TECIDO), almofada(w, .14, h, .05, .35).rx(-79).em(x, .92 + h / 2, z + .30).mat(TECIDO), almofada(.28, .10, .18, .04, .35).rx(-80).em(x, 1.07 + h, z + .375).mat(TECIDO), caixa(w - .06, .30, .44, .02, 2).em(x, .60, z).mat(PLAST),
            barra((x - .08, .92 + h, z + .37), (x - .08, 1.05 + h, z + .385), .007, 6).mat(CROMO), barra((x + .08, .92 + h, z + .37), (x + .08, 1.05 + h, z + .385), .007, 6).mat(CROMO)] + [caixa(.05, .10, .26, .015, 2).em(x + s * (w / 2 + .02), .82, z + .16).mat(PLAST) for s in (-1, 1)]


def _cinto(x, z):
    """afivelado em volta de ninguém: a fita guarda a forma do corpo"""
    def fita(p, w=.048): q = curva(p, 5); return junta([ripa(a, b, w, .003, (0, .15, -1), .0008, 1) for a, b in zip(q, q[1:])])
    return [fita([(x + .25, 1.46, z + .37), (x + .19, 1.45, z + .16), (x + .10, 1.34, z + .01), (x - .02, 1.17, z - .05), (x - .13, 1.03, z - .04), (x - .23, .93, z + .08)]).mat(CINTO), fita([(x - .23, .93, z + .08), (x - .15, 1.00, z - .10), (x, 1.02, z - .14), (x + .15, 1.00, z - .10), (x + .24, .90, z + .10)]).mat(CINTO),
            caixa(.055, .075, .022, .006, 2).em(x - .235, .925, z + .08).mat(CROMO), caixa(.03, .018, .026, .004, 1).em(x - .235, .945, z + .08).mat("liso|b3261c|0.4|0|0"), caixa(.05, .07, .03, .008, 2).em(x + .25, 1.47, z + .38).mat(PLAST)]


@modelo("f01_van", 60000, centrar=(0, 0, 0))
def van(m):
    c, F = _carcaca(); g = m.obj("casca"); g.add(c); v = m.obj("vidros")
    for s in (-1, 1):
        v.add(_vidro_lat(J_TRAS, s), VID)
        for z in RODAS_Z: g.add(_roda(s * .90, z, s)); g.add(caixa(.02, .56, .98, .004, 1).em(s * .66, .62, z), PRETO); g.add(varre(ret(.05, .035, .012, 2), [(s * 1.035, .35 + .45 * sen(a), z + .45 * cos(a)) for a in range(-8, 189, 14)], lado=(1, 0, 0)), PLAST)
    v.add(_vidro_lat(J_CORRER, -1), VID); v.add(_vidro_para(), VID)
    # portas
    org = dict(porta_m=(-1.02, 1.0, -2.06), porta_p=(1.02, 1.0, -2.06), porta_c=(1.03, 1.0, 0), bau_E=(-.92, 1.0, 2.79), bau_D=(.92, 1.0, 2.79))
    for n, q in F.items():
        p = m.obj(n, org[n]); p.add(q)
        if n in ("porta_m", "porta_p"):
            s = -1 if n == "porta_m" else 1; p.add(_vidro_lat(J_FRENTE, s), VID); p.add(caixa(.035, .60, .90, .02, 2).em(s * .965, .84, -1.56), PLAST2); p.add(caixa(.07, .05, .52, .02, 2).em(s * .935, .98, -1.50), PLAST); p.add(caixa(.06, .14, .60, .02, 2).em(s * .94, .60, -1.54), PLAST); p.add(cano([(s * .93, 1.06, -1.30), (s * .90, 1.06, -1.30), (s * .90, 1.06, -1.42), (s * .93, 1.06, -1.42)], .008, .01), CROMO)
            p.add(cil(.022, .02, .004, 14).rz(90).em(s * .925, .84, -1.36), CROMO); p.add(ripa((s * .915, .84, -1.36), (s * .915, .93, -1.32), .016, .01), CROMO); p.add(cil(.012, .03, .004, 10).rz(90).em(s * .90, .93, -1.32), PRETO)
            p.add(caixa(.03, .032, .15, .008, 2).em(s * (_lado(1.09) + .012), 1.09, -1.17), PLAST)
            p.add(cano([(s * 1.02, 1.18, -1.98), (s * 1.12, 1.22, -2.02), (s * 1.17, 1.30, -2.02)], .012, .03), PLAST); p.add(caixa(.15, .24, .07, .025, 3).em(s * 1.20, 1.38, -2.02), PLAST); p.add(caixa(.125, .205, .004, .012, 2).em(s * 1.20, 1.38, -1.984), "liso|8d979c|0.06|0.95|0")
        elif n == "porta_c": p.add(_vidro_lat(J_CORRER, 1), VID); p.add(caixa(.03, .62, 1.50, .02, 2).em(.965, .84, -.14), PLAST2); p.add(caixa(.035, .032, .17, .008, 2).em(_lado(1.09) + .012, 1.09, -.80), PLAST)
        else: s = -1 if n == "bau_E" else 1; p.add(rosto(_r([(s * x, y) for x, y in J_BAU]), 2.765), VID); p.add(caixa(.035, .12, .03, .008, 2).em(s * .06, 1.05, 2.815), PLAST) if s > 0 else None
    g.add(caixa_em(.98, 1.085, .70, 1.052, 1.105, 2.50, .004, 1), PLAST)
    # letreiro e bicho dos dois lados
    for s in (-1, 1):
        x = s * (_lado(1.0) + .003); g.add(texto("EXPEDIÇÃO CAMALEÃO", .088, .004, "barlow").ry(90 * s).em(x, 1.005, 1.60), VERDE); g.add(_cama(.42, .005).esc(s * -1 if s > 0 else 1, 1, 1).ry(90 * s).em(s * (_lado(.99) + .003), 1.00, -.28 if s < 0 else 2.38), VERDE)
    # frente
    g.add(varre(ret(.10, .20, .03, 3), arred([(-1.04, .50, -2.24), (-1.03, .50, -2.66), (-.84, .50, -2.90), (.84, .50, -2.90), (1.03, .50, -2.66), (1.04, .50, -2.24)], .12, 4), lado=(0, 0, 0) if False else None), PLAST)
    g.add(varre(ret(.10, .20, .03, 3), arred([(1.04, .52, 2.30), (1.02, .52, 2.72), (.86, .52, 2.88), (-.86, .52, 2.88), (-1.02, .52, 2.72), (-1.04, .52, 2.30)], .10, 4)), PLAST)
    g.add(caixa(.94, .20, .05, .02, 2).em(0, .80, -2.785), PLAST); [g.add(caixa(.90, .012, .03, .004, 1).em(0, .725 + i * .028, -2.812), CHAPA) for i in range(6)]; g.add(_cama(.17, .012).esc(-1, 1, 1).ry(180).em(0, .81, -2.835), CROMO)
    fa = m.obj("farol"); la = m.obj("lanterna")
    for s in (-1, 1):
        g.add(caixa(.33, .215, .09, .03, 3).em(s * .69, .80, -2.765), CROMO); fa.add(caixa(.275, .165, .03, .025, 3).em(s * .69, .80, -2.806), "liso|e9e4d2|0.12|0.1|0"); g.add(caixa(.09, .13, .08, .02, 2).em(s * .885, .80, -2.725), "liso|d9781e|0.2|0|0")
        g.add(caixa(.13, .46, .05, .02, 2).em(s * .955, .98, 2.782), PLAST); la.add(caixa(.10, .20, .03, .015, 2).em(s * .955, 1.09, 2.805), "liso|8e1a14|0.2|0|0"); g.add(caixa(.10, .10, .03, .012, 2).em(s * .955, .93, 2.805), "liso|d9781e|0.2|0|0"); g.add(caixa(.10, .08, .03, .012, 2).em(s * .955, .82, 2.805), "liso|dcd8cc|0.2|0|0")
    for z, a in ((-2.965, 180), (2.945, 0)): g.add(caixa(.42, .14, .012, .006, 1).em(0, .50, z), "liso|b9bab4|0.45|0.2|0"); g.add(texto(PLACA, .068, .006, "barlow").ry(a).em(0, .488, z + (-.009 if a else .009)), PRETO); g.add(texto("REFÚGIOS UNIDOS", .017, .004, "barlow", res=1).ry(a).em(0, .548, z + (-.008 if a else .008)), PRETO)
    qm = [(-.62, .44, -2.90), (-.62, .70, -3.02), (-.56, 1.02, -3.02), (.56, 1.02, -3.02), (.62, .70, -3.02), (.62, .44, -2.90)]; g.add(cano(qm, .028, .10, 5, 12), FERRO); g.add(barra((-.61, .74, -3.02), (.61, .74, -3.02), .020, 10), FERRO)
    for s in (-1, 1): a, b = (s * .10 - .35, 1.165, -2.45), (s * .10 + .28 - .35 + .30, 1.30, -2.325); g.add(ripa((s * .42, 1.155, -2.475), (s * .42 + .40, 1.30, -2.335), .016, .012), PRETO)
    # teto: bagageiro, estepe, galões, lona, faróis de milha
    tr = [(-.86, 2.20, -1.30), (-.86, 2.20, 2.40), (.86, 2.20, 2.40), (.86, 2.20, -1.30)]; g.add(cano(tr, .016, .10, 4, 10, True), FERRO); g.add(cano([(x, y - .10, z) for x, y, z in tr], .012, .10, 4, 8, True), FERRO); [g.add(barra((-.86, 2.11, z), (.86, 2.11, z), .012, 8), FERRO) for z in np.linspace(-1.1, 2.2, 8)]; [g.add(barra((s * .86, 1.94, z), (s * .86, 2.21, z), .013, 8), FERRO) for s in (-1, 1) for z in (-1.0, .2, 1.3, 2.2)]
    g.add(_roda(0, 0, 1, y=0).rz(90).em(-.30, 2.24, 1.55)); g.add(tubo(curva([(-.62, 2.14, 1.2), (-.30, 2.36, 1.55), (.05, 2.14, 1.95)], 6), .012, 6), "liso|a33c22|0.8|0|0")
    for i in range(2): g.add(caixa(.17, .44, .34, .035, 3).em(.42 + i * .21, 2.35, 1.75), "liso|4d5a3a|0.55|0.1|0"); g.add(cano([(.42 + i * .21, 2.56, 1.66), (.42 + i * .21, 2.61, 1.68), (.42 + i * .21, 2.61, 1.82), (.42 + i * .21, 2.56, 1.84)], .012, .015), "liso|4d5a3a|0.55|0.1|0")
    g.add(cil(.15, 1.35, .05, 20).rz(90).em(.05, 2.28, .55), "phn|denim_fabric|0.8|565d42|1|0"); [g.add(anel(.155, .008, 20, 6).rz(90).em(x, 2.28, .55), "liso|a33c22|0.8|0|0") for x in (-.35, .45)]; g.add(caixa(.62, .26, .46, .012, 1).em(-.45, 2.26, -.10), "ph|raw_plank_wall|0.9|ffffff|1|0"); g.add(caixa(.64, .03, .06, .006, 1).em(-.45, 2.30, -.10), "liso|a33c22|0.8|0|0")
    mi_ = m.obj("milha"); [(g.add(torno([(0, -.07), (.05, -.065), (.085, -.02), (.09, .03), (.08, .035)], 20).rx(-90).em(x, 2.27, -1.32), PRETO), mi_.add(cil(.078, .012, .004, 20).rx(-90).em(x, 2.27, -1.355), "liso|e9e4d2|0.12|0.1|0")) for x in (-.54, -.18, .18, .54)]
    for x in (.40, .72): g.add(cano([(x, 2.12, 2.34), (x, 2.12, 2.90), (x, .62, 2.90)], .014, .06), FERRO)
    [g.add(barra((.40, y, 2.90), (.72, y, 2.90), .010, 8), FERRO) for y in np.arange(.75, 2.1, .27)]; g.add(tubo([(-.55, .30, 2.2), (-.55, .28, 2.93)], .03, 12), OXID)
    # ---------------- interior
    i = m.obj("interior"); i.add(caixa(1.94, .05, 4.86, .004, 1).em(0, .435, .16), "phn|rubber_tiles|0.5|35373a|1|0"); i.add(_lat([(-2.44, .50), (-1.99, .50), (-2.02, .74), (-1.90, .86), (-1.88, 1.04), (-1.94, 1.12), (-2.10, 1.155), (-2.44, 1.10)], 1.88), PLAST2)
    [i.add(q) for x in (-.50, .50) for q in _banco(x, -1.22)]; [i.add(q) for x in (-.62, 0, .62) for q in _banco(x, .52, .48, .60)]; i.add(caixa(1.80, .06, .50, .01, 1).em(0, .47, .55), PLAST)
    cs = m.obj("cintos"); [cs.add(q) for x in (-.62, 0, .62) for q in _cinto(x, .52)]
    i.add(caixa(.40, .20, .95, .04, 3).em(0, .56, -1.35), PLAST2); i.add(tubo([(-.10, .66, -1.62), (-.11, .92, -1.70)], .010, 10), CROMO); i.add(esfera(.028, 14, 10).em(-.112, .945, -1.708), PRETO); i.add(torno([(.055, 0), (.05, .02), (.02, .06), (.012, .07)], 14).em(-.10, .655, -1.62), PRETO); i.add(ripa((.13, .67, -1.25), (.13, .78, -1.62), .03, .025, bis=.008), PRETO)
    # painel do motorista
    i.add(_lat(arred([(-2.13, 1.10), (-1.89, 1.10), (-1.885, 1.145), (-1.93, 1.255), (-2.01, 1.275), (-2.13, 1.20)], .03, 3, True), .46, -.50), PLAST); i.add(caixa(.40, .115, .01, .01, 2).rx(-22).em(-.50, 1.185, -1.903), PRETO)
    pa = m.obj("painel")
    for x, r, n, ponta in ((-.60, .050, 11, 214), (-.44, .050, 9, 150)):
        C_ = np.array([x, 1.188, -1.894]); q = [anel(r, .0016, 32, 6).rx(90).mat(ACESO_V)] + [caixa(.0022, .009 if k % 2 == 0 else .005, .001, 0).em(0, r * .84, .001).rz(130 - 260 * k / (n - 1)).mat(ACESO_V) for k in range(n)] + [ripa((0, 0, .003), (r * .72 * cos(ponta), r * .72 * sen(ponta), .003), .003, .001, (0, 0, 1), 0, 1).mat("liso|ff5a32|0.5|0|1.8"), cil(.006, .005, .001, 10).rx(90).mat(PRETO)]
        pa.add(junta(q).rx(-22).em(*C_))
    pa.add(texto("20:51", .024, .002, "mono").rx(-22).em(-.02, 1.075, -1.888), ACESO_V); i.add(caixa(.11, .042, .012, .006, 2).rx(-22).em(-.02, 1.075, -1.898), PRETO)
    i.add(caixa(.21, .062, .02, .006, 2).em(-.02, .975, -1.885), PRETO); pa.add(texto("88.9", .018, .002, "mono").em(-.02, .985, -1.873), ACESO_A); [i.add(cil(.013, .02, .003, 14).rx(90).em(-.02 + s * .083, .975, -1.872), CROMO) for s in (-1, 1)]; i.add(caixa(.105, .010, .004, .001, 1).em(-.02, .958, -1.874), CHAPA)
    [i.add(caixa(.13, .05, .02, .008, 2).em(x, 1.03, -1.888), PLAST) for x in (-.80, .36, .78)]; [i.add(caixa(.12, .004, .02, 0).rx(25).em(x, 1.012 + .012 * k, -1.878), PRETO) for x in (-.80, .36, .78) for k in range(4)]; i.add(caixa(.44, .17, .012, .01, 2).em(.52, .925, -1.889), PLAST2); i.add(caixa(.07, .02, .02, .005, 1).em(.52, .985, -1.878), CROMO)
    for x in (-.62, -.50, -.36): i.add(ripa((x, .62, -2.04), (x, .53, -1.90), .05 if x > -.4 else .06, .012, bis=.004), BORRACHA)
    # volante
    C_ = (-.50, 1.065, -1.63); vo = m.obj("volante", C_); q = [anel(.195, .0135, 40, 10).mat(PLAST), torno([(0, -.03), (.055, -.03), (.066, -.01), (.06, .012), (0, .02)], 24).mat(PLAST), _cama(.055, .004).esc(-1, 1, 1).rx(-90).ry(180).em(0, .021, 0).mat(CROMO)] + [ripa((.05 * sen(a), -.008, .05 * cos(a)), (.19 * sen(a), 0, .19 * cos(a)), .032, .010, (0, 1, 0), .004).mat(PLAST) for a in (0, 105, 255)]
    vo.add(junta(q).rx(38).em(*C_)); i.add(barra((-.50, 1.03, -1.675), (-.50, .80, -1.95), .030, 12), PLAST); i.add(ripa((-.52, 1.02, -1.72), (-.70, 1.06, -1.70), .018, .012, bis=.004), PRETO)
    # teto e espelho
    i.add(caixa(.34, .012, .17, .01, 2).rx(-28).em(-.50, 1.885, -1.60), FORRO); i.add(caixa(.34, .012, .17, .01, 2).rx(-28).em(.50, 1.885, -1.60), FORRO); i.add(barra((0, 1.93, -1.60), (0, 1.80, -1.66), .008, 8), PRETO); i.add(caixa(.25, .07, .03, .015, 3).rx(-8).em(0, 1.775, -1.665), PRETO); i.add(caixa(.232, .055, .003, .010, 2).rx(-8).em(0, 1.775, -1.648), "liso|8d979c|0.05|0.95|0")
    pg = m.obj("pingente", (0, 1.735, -1.655)); pg.add(barra((0, 1.735, -1.655), (0, 1.62, -1.655), .0012, 5), PRETO); pg.add(_cama(.085, .003).em(0, 1.595, -1.655), "liso|58b068|0.6|0|0")
    i.add(caixa(.20, .03, .10, .012, 2).em(0, 1.965, -.40), PLAST2); m.obj("luz_teto").add(caixa(.17, .012, .075, .006, 2).em(0, 1.946, -.40), "liso|efe8d4|0.4|0|0")
    # carga atrás
    i.add(caixa(.60, .42, .46, .012, 1).em(-.52, .68, 1.95), "ph|raw_plank_wall|0.9|ffffff|1|0"); i.add(caixa(.52, .36, .36, .03, 3).em(.55, .64, 2.12), "liso|2f5f86|0.5|0|0"); i.add(caixa(.54, .05, .38, .02, 2).em(.55, .84, 2.12), "liso|e2ded0|0.5|0|0"); i.add(cil(.075, .98, .02, 16).rz(90).em(0, .54, 1.50), "phn|denim_fabric|0.5|383b3f|1|0")


def _estado(m, est):
    tinta = [("ph|white_plaster_02|1.6|a89c7e|1|0", "ph|white_plaster_02|1.6|3f5a40|1|0"), ("ph|worn_plaster_wall|1.5|9a8d72|1|0", "ph|worn_plaster_wall|1.5|475c44|1|0"), ("ph|rusty_metal_02|1.4|a48a78|1|0.2",) * 2, ("ph|rusty_metal_02|1.1|5a4e48|1|0.15",) * 2][est]      # escuro: queimadas
    c, F = _carcaca(tinta[0], tinta[1], "liso|15130f|0.95|0|0" if est > 1 else "liso|2c2922|0.95|0|0"); g = m.obj("casca"); p = [c]; baixo = [0, .06, .16, .19][est]; r_ = np.random.default_rng(40 + est)
    for n, q in F.items():
        if est == 3 and n in ("porta_m", "porta_c", "bau_D"): continue
        if est == 2 and n == "porta_p": q = q.em(-1.02, 0, 2.06).ry(-38).em(1.02, 0, -2.06)
        if est == 1 and n == "bau_E": q = q.em(.92, 0, -2.79).ry(-64).em(-.92, 0, 2.79)
        p.append(q)
    fosco = "liso|23261f|0.55|0.05|0"
    if est == 0: p += [_vidro_lat(J_TRAS, s).mat(fosco) for s in (-1, 1)] + [_vidro_lat(J_FRENTE, s).mat(fosco) for s in (-1, 1)] + [_vidro_lat(J_CORRER, s).mat(fosco) for s in (-1, 1)] + [_vidro_para().mat(fosco)] + [rosto([(s * x, y) for x, y in J_BAU], 2.765).mat(fosco) for s in (-1, 1)]
    if est == 1: p += [_vidro_lat(J_TRAS, s).mat(fosco) for s in (-1, 1)] + [rosto([(-.88, 1.17), (-.88 + .18 * k, 1.17), (-.88 + .18 * k - .1, 1.17 + r_.uniform(.05, .22))]).deforma(lambda v: np.stack([v[:, 0], v[:, 1], -2.46 + (v[:, 1] - 1.13) / .80 * .74 + .03], 1)).mat(fosco) for k in range(2, 10)]
    p.append(varre(ret(.10, .20, .03, 1), arred([(-1.04, .50, -2.24), (-1.03, .50, -2.66), (-.84, .50, -2.90), (.84, .50, -2.90), (1.03, .50, -2.66), (1.04, .50, -2.24)], .12, 2)).mat(PLAST if est < 2 else tinta[0])); p.append(varre(ret(.10, .20, .03, 1), arred([(1.04, .52, 2.30), (1.02, .52, 2.72), (.86, .52, 2.88), (-.86, .52, 2.88), (-1.02, .52, 2.72), (-1.04, .52, 2.30)], .10, 2)).mat(PLAST if est < 2 else tinta[0]))
    for s in (-1, 1): p += [caixa(.33, .215, .09, .03, 1).em(s * .69, .80, -2.765).mat(CHAPA if est < 2 else tinta[0]), caixa(.275, .165, .03, .02, 1).em(s * .69, .80, -2.806).mat("liso|6d6a5e|0.3|0|0" if est == 0 else PRETO), caixa(.13, .46, .05, .02, 1).em(s * .955, .98, 2.782).mat("liso|4a1713|0.4|0|0" if est < 2 else tinta[0])]
    if est < 3: p.append(caixa(.42, .14, .012, .004, 1).em(0, .50, -2.965).mat("liso|9a9a92|0.6|0.2|0" if est < 2 else tinta[0])); p.append(texto(PLACA, .068, .006, "barlow", res=1).ry(180).em(0, .488, -2.973).mat(PRETO))
    for x in (-.50, .50, -.62, 0, .62):      # só as molas dos bancos
        z = -1.0 if abs(x) == .5 else .75
        if est >= 2: p += [cano([(x - .2, .8, z - .2), (x - .2, .85, z), (x - .2, 1.45, z + .10), (x + .2, 1.45, z + .10), (x + .2, .85, z), (x + .2, .8, z - .2)], .012, .04, 2, 6).mat(tinta[0])] + [barra((x - .2, y, z + .05), (x + .2, y, z + .05), .005, 4).mat(tinta[0]) for y in (1.0, 1.12, 1.24, 1.36)]
        else: p += [caixa(.46, .62, .12, .03, 1).em(x, 1.22, z + .02).mat("liso|3a352c|0.9|0|0")]
    p.append(cano([(-.86, 2.16, -1.30), (-.86, 2.16, 2.40), (.86, 2.16, 2.40), (.86, 2.16, -1.30)], .016, .10, 2, 6, True).mat(FERRO if est < 2 else tinta[0]))
    q = junta(p)
    def amassa(v):
        w = v.copy()
        if est == 1: k = np.clip((-1.5 - v[:, 2]) / 1.3, 0, 1); w[:, 2] += k * .42 * (1 + .5 * np.sin(v[:, 0] * 3.1)); w[:, 1] += k * .10 * np.sin(v[:, 0] * 5 + v[:, 2] * 7); w[:, 0] *= 1 - .06 * k
        if est == 2: w[:, 1] -= .05 * np.clip(v[:, 1] - 1.4, 0, 1) * (1 + np.sin(v[:, 2] * 2.1 + v[:, 0])); w[:, 0] += .02 * np.sin(v[:, 2] * 4 + v[:, 1] * 6)
        if est == 3: k = np.clip((v[:, 1] - 1.2) / .8, 0, 1); w[:, 1] -= k * (.16 + .13 * np.sin(v[:, 2] * 1.4 + 1.0)) * np.cos(np.clip(v[:, 0], -1, 1) * 1.3); w[:, 0] += .05 * np.sin(v[:, 2] * 2.7) * k
        w[:, 1] -= baixo; return w
    g.add(q.deforma(amassa)); [g.add(_roda(s * .90, z, s, est < 2, .33 if est == 0 else (.28 if est == 1 else .20))) for s in (-1, 1) for z in RODAS_Z]


for _e in range(4): modelo("f01_van_fila_%d" % (_e + 1), 16000, centrar=(0, 0, 0))((lambda e: lambda m: _estado(m, e))(_e))


# ================================================================== o túnel: um lance de 10 m (ferradura de 14 x 7)
def _perfil(): d = [(7 * cos(t), 2.4 + 4.6 * sen(t)) for t in np.linspace(0, 180, 25)]; f = [(7.7 * cos(t), 2.4 + 5.3 * sen(t)) for t in np.linspace(180, 0, 13)]; return [(7, -.4)] + d + [(-7, -.4), (-7.7, -.4)] + f + [(7.7, -.4)]


def _modulo(m, vaos=(), sem=()):
    """vaos: caixas (x0, y0, z0, x1, y1, z1) abertas na casca. sem: (lado, z) dos painéis que não existem ali"""
    g = m.obj("lance"); c = extr(_perfil(), 10.0, ang=32)
    for v in vaos: c = corta(c, caixa_em(*v, 0, 1), 32)
    g.add(c, CONC); livre = lambda s, z: not any((v[0] + v[3]) * s > 0 and v[2] - .98 < z < v[5] + .98 for v in vaos)
    for s in (-1, 1):
        for z in (-4, -2, 0, 2, 4):
            if livre(s, z): g.add(caixa(.05, 1.94, 1.965, .012, 1).em(s * 6.965, 1.36, z), AZUL_); g.add(caixa(.045, .16, 1.965, .01, 1).em(s * 6.955, .30, z), CONC2); g.add(caixa(.035, .10, 1.98, .008, 1).em(s * 6.955, 2.42, z), AMAR)
        g.add(caixa_em(s * 5.60, -.05, -5, s * 6.99, .14, 5, .015, 1), CONC2); [g.add(caixa_em(s * 5.55, -.05, z + .01, s * 5.72, .146, z + .99, .02, 2), AMAR if k % 2 == 0 else PRETO) for k, z in enumerate(range(-5, 5))]
        g.add(caixa(.14, .008, 10, .002, 1).em(s * 5.28, .003, 0), "liso|c9c5b8|0.8|0|0"); g.add(caixa(.22, .006, 10, .001, 1).em(s * 5.44, .002, 0), "ph|metal_grate_rusty|0.5|ffffff|1|0.3")
        a = 34; bx, by = s * (6.86 * cos(a)), 2.4 + 4.46 * sen(a); g.add(caixa(.34, .02, 10, .004, 1).rz(-s * 30).em(bx, by - .20, 0), ZINCO); [g.add(caixa(.02, .07, 10, .004, 1).rz(-s * 30).em(bx + s * d * .87, by - .17 - d * .5 * 1, 0), ZINCO) for d in (-.17, .17)]; [g.add(tubo([(bx + d, by - .15 - s * d * .5, -5), (bx + d * 1.05, by - .155 - s * d * .5, 0), (bx + d, by - .15 - s * d * .5, 5)], .022, 8), PRETO) for d in (-.09, -.03, .04, .10)]
        [g.add(ripa((bx, by - .20, z), (bx + s * .10, by + .12, z), .03, .03), ZINCO) for z in (-3.75, -1.25, 1.25, 3.75)]
    if livre(1, 0) or True:
        g.add(tubo([(6.80, 2.66, -5), (6.80, 2.66, 5)], .055, 12), VERM); [g.add(caixa(.16, .03, .05, .004, 1).em(6.87, 2.66, z), ZINCO) for z in (-3, 0, 3)]; g.add(cil(.075, .10, .01, 14).rx(90).em(6.80, 2.66, -4.9), VERM)
    g.add(caixa(.16, .008, 4, .002, 1).em(-.0, .003, 0), "liso|c79a2a|0.8|0|0"); g.add(caixa(.10, .022, .10, .008, 1).em(0, .010, 4.4), "liso|e6b84a|0.25|0|0.15")
    for z in (0,): g.add(varre([(-.16, 0), (.16, 0), (.12, .05), (-.12, .05)], [(6.98 * cos(t), 2.4 + 4.58 * sen(t), z) for t in np.linspace(4, 176, 25)], lado=(0, 0, 1)), CONC2)
    for z in (-4.985, 4.985): g.add(varre(ret(.03, .02), [(6.985 * cos(t), 2.4 + 4.585 * sen(t), z) for t in np.linspace(2, 178, 25)], lado=(0, 0, 1)), PRETO)


@modelo("f01_tunel", 9000, centrar=(0, 0, 0))
def tunel(m): _modulo(m)
@modelo("f01_tunel_nicho", 9000, centrar=(0, 0, 0))
def tunel_nicho(m): _modulo(m, [(6.2, .14, -3.0, 8.4, 3.14, 3.0)])
@modelo("f01_tunel_porta", 9000, centrar=(0, 0, 0))      # vão de 1,3 x 2,24 no meio da parede direita
def tunel_porta(m): _modulo(m, [(6.2, .14, -.65, 8.4, 2.38, .65)])
@modelo("f01_tunel_retorno", 9000, centrar=(0, 0, 0))      # boca do retorno na parede esquerda
def tunel_retorno(m): _modulo(m, [(-8.4, .0, -4.0, -5.15, 4.74, 4.0)])


@modelo("f01_luminaria", 2500, centrar=(0, 0, 0))      # pendurada: origem no suporte; a lente olha para baixo
def luminaria(m):
    g = m.obj("corpo"); g.add(loft([[(x * w, y, z * l) for x, z in [(-1, -1), (1, -1), (1, 1), (-1, 1)]] for w, y, l in ((.12, 0, .30), (.15, -.03, .36), (.19, -.13, .44), (.20, -.17, .46), (.20, -.19, .46))], ang=30), ZINCO); g.add(caixa(.06, .10, .30, .008, 1).em(0, .05, 0), ZINCO); [g.add(caixa(.02, .03, .10, .004, 1).em(s * .19, -.17, z), CHAPA) for s in (-1, 1) for z in (-.28, .28)]
    g.add(tubo(curva([(0, .06, .15), (.05, .10, .5), (.02, .12, 1.0)], 5), .012, 6), PRETO); m.obj("lente").add(loft([[(x * w, y, z * l) for x, z in [(-1, -1), (1, -1), (1, 1), (-1, 1)]] for w, y, l in ((.175, -.188, .43), (.165, -.215, .42), (.12, -.235, .36))], ang=30).vira(), "liso|7a6a48|0.25|0|0")


@modelo("f01_jato", 6000, centrar=(0, 0, 0))      # ventilador de teto do túnel, comprido em z
def jato(m):
    g = m.obj("corpo"); g.add(torno([(.42, -1.45), (.50, -1.50), (.54, -1.44), (.52, -1.30), (.52, 1.30), (.54, 1.44), (.50, 1.50), (.42, 1.45), (.42, -1.45)], 32).rx(90), ZINCO); [g.add(anel(.525, .014, 32, 6).rx(90).em(0, 0, z), CHAPA) for z in (-1.0, -.35, .35, 1.0)]; g.add(cil(.13, .9, .04, 18).rx(90), CHAPA)
    [g.add(junta([caixa(.02, .30, .16, .004, 1).ry(28).em(0, .27, 0).rz(a) for a in range(0, 360, 45)]).em(0, 0, z), CHAPA) for z in (-.75, .75)]; [g.add(caixa(.05, .32, .05, .006, 1).em(s * .33, .60, z), FERRO) for s in (-1, 1) for z in (-.8, .8)]; [g.add(barra((-.42 * cos(a), .42 * sen(a), z), (.42 * cos(a), -.42 * sen(a), z), .008, 5), FERRO) for z in (-1.44, 1.44) for a in (0, 45, 90, 135)]


@modelo("f01_hidrante", 3000)
def hidrante(m):
    g = m.obj("corpo"); g.add(corta(caixa(.80, 1.0, .24, .01, 1).mat(VERM), caixa(.62, .66, .06, 0).em(0, .08, .12)), VERM); g.add(caixa(.60, .64, .012, .004, 1).em(0, .08, .095), "vidro|b8c8c440"); g.add(anel(.20, .055, 28, 10).rx(90).em(0, .08, .02), "liso|d8cfb4|0.85|0|0"); g.add(texto("INCÊNDIO", .075, .004, "barlow").em(0, -.36, .122), BRANCO); g.add(caixa(.03, .10, .03, .006, 1).em(.36, .08, .13), CROMO)


# ================================================================== SOS
@modelo("f01_sos", 9000, centrar=(0, 0, 0))      # frente em +Z
def sos(m):
    g = m.obj("totem"); g.add(caixa(.62, .08, .50, .02, 2).em(0, .04, 0), CONC2); p = arred(ret(.46, 1.62), .06, 4, True); g.add(extr(p, .30, .02, 3).em(0, .89, 0), LARANJA); g.add(caixa(.56, .05, .46, .02, 2).em(0, 1.74, .04), LARANJA); g.add(caixa(.48, .20, .32, .008, 1).em(0, 1.42, 0), BRANCO)
    for z, a in ((.166, 0), (-.166, 180)): g.add(texto("SOS", .135, .008, "oswald").ry(a).em(0, 1.42, z), "liso|1c3f86|0.5|0|0")
    g.add(caixa(.34, .50, .02, .012, 2).em(0, .98, .152), CHAPA); g.add(caixa(.10, .30, .035, .012, 2).em(-.085, 1.02, .172), PRETO); [g.add(caixa(.075, .03, .05, .008, 1).em(-.085, y, .20), PRETO) for y in (1.135, .905)]
    [g.add(cil(.0045, .004, 0, 8).rx(90).em(.045 + .02 * i, 1.13 - .02 * j, .164), PRETO) for i in range(5) for j in range(5)]; g.add(cil(.036, .018, .005, 20).rx(90).em(.085, .93, .168), "liso|a81f18|0.3|0|0"); g.add(anel(.044, .005, 24, 6).rx(90).em(.085, .93, .164), CROMO); g.add(texto("APERTE E FALE", .014, .002, "barlow", res=1).em(.085, .868, .164), BRANCO); g.add(cil(.014, .012, .003, 12).rx(90).em(-.085, .80, .166), CROMO)      # a saída do fio, tampada
    g.add(torno([(.07, 0), (.075, .02), (.06, .03)], 20).em(0, 1.765, 0), CHAPA); m.obj("luz").add(torno([(.055, .03), (.062, .05), (.06, .12), (.04, .15), (0, .155)], 20).em(0, 1.765, 0), "liso|2f6bd0|0.15|0|0")
    f = m.obj("fone", (-.085, 1.02, .215)); f.add(cano([(-.085, 1.125, .225), (-.085, 1.125, .262), (-.085, .915, .262), (-.085, .915, .225)], .017, .03, 4, 12), PRETO); [f.add(torno([(0, -.016), (.028, -.014), (.032, .008), (.022, .020), (0, .020)], 18).rx(-90).em(-.085, y, .222), PRETO) for y in (1.125, .915)]


# ================================================================== ventilador da galeria: parede de 8 x 4 com o furo, moldura e pás
@modelo("f01_ventilador", 22000, centrar=(0, 0, 0))
def ventilador(m):
    H = 2.02; g = m.obj("moldura"); g.add(extr(ret(8.0, 4.1, 0, 1, 0, 2.05), .40, 0, 1, [circ(1.90, 56, 0, H)], ang=30), CONC); duto = torno([(1.80, -.62), (1.96, -.62), (1.96, -.58), (1.87, -.55), (1.87, .55), (1.96, .58), (1.96, .62), (1.80, .62), (1.80, -.62)], 56).rx(90).em(0, H, 0); g.add(duto, ACO_PINT)
    [g.add(cil(.018, .03, .004, 6).rx(90).em(1.915 * cos(a), H + 1.915 * sen(a), z), FERRO) for a in range(0, 360, 15) for z in (-.632, .632)]; [g.add(anel(1.885, .022, 56, 6).rx(90).em(0, H, z), ACO_PINT) for z in (-.30, .30)]
    mo = m.obj("motor"); mo.add(torno([(0, -.10), (.26, -.10), (.30, -.05), (.30, .40), (.26, .46), (0, .46)], 28).rx(90).em(0, H, .02), ACO_PINT); [mo.add(caixa(.022, .10, .42, .004, 1).em(0, .33, .20).rz(a).em(0, H, 0), ACO_PINT) for a in range(0, 360, 20)]; [mo.add(ripa((.28 * cos(a), H + .28 * sen(a), .24), (1.82 * cos(a), H + 1.82 * sen(a), .24), .14, .05, (0, 0, 1), .01), ACO_PINT) for a in (0, 90, 180)]
    mo.add(tubo(curva([(.06, H + .30, .34), (.12, H + 1.0, .36), (.12, H + 1.8, .36)], 5), .022, 8), PRETO)
    p = m.obj("pas", (0, H, -.24)); p.add(torno([(0, -.30), (.10, -.28), (.22, -.18), (.30, -.02), (.32, .10), (.32, .20), (0, .20)], 32).rx(90).em(0, H, -.24), CHAPA)
    def pa_():
        S = []
        for r in np.linspace(.26, 1.76, 9):
            k = (r - .26) / 1.5; c_ = .62 - .16 * k; t = 44 - 24 * k; e = .050 - .030 * k; q = [(-.5, 0), (-.38, .55), (-.10, 1), (.25, .75), (.5, .05), (.25, -.15), (-.10, -.2), (-.38, -.25)]
            S.append([(x * c_ * cos(t) - y * e * sen(t), r, x * c_ * sen(t) + y * e * cos(t)) for x, y in q])
        return loft(S, ang=60)
    [p.add(pa_().rz(a).em(0, H, -.20), ACO_PINT) for a in range(0, 360, 72)]; [p.add(caixa(.16, .16, .10, .02, 2).em(0, .28, 0).rz(a).em(0, H, -.20), CHAPA) for a in range(0, 360, 72)]


@modelo("f01_quadro_forca", 5000)      # tira o fusível daqui: frente em +Z
def quadro_forca(m):
    g = m.obj("caixa"); g.add(corta(caixa(.80, 1.10, .26, .012, 2).mat(ACO_PINT), caixa(.70, 1.0, .20, 0).em(0, 0, .06)), ACO_PINT); g.add(caixa(.68, .98, .01, 0).em(0, 0, -.06), "liso|3c3a34|0.7|0.1|0")
    for i in range(3): x = -.21 + .21 * i; [g.add(caixa(.09, .10, .07, .01, 1).em(x, y, -.02), "liso|d8d0bc|0.35|0|0") for y in (.27, -.03)]; [g.add(caixa(.03, .06, .05, .003, 1).em(x, y, .02), LATAO) for y in (.25, -.01)]; g.add(tubo(curva([(x, .32, -.02), (x + .02, .42, 0), (x - .01, .54, -.02)], 4), .013, 8), PRETO); g.add(tubo(curva([(x, -.08, -.02), (x - .02, -.25, .01), (x, -.54, -.02)], 4), .013, 8), PRETO)
    pt = m.obj("tampa", (-.40, 0, .13)); pt.add(caixa(.79, 1.09, .02, .008, 1).em(-.0, 0, .14), ACO_PINT); pt.add(caixa(.03, .12, .03, .006, 1).em(.34, 0, .165), CROMO); pt.add(extr([(-.09, -.07), (.09, -.07), (0, .09)], .004).em(0, .28, .153), AMAR); pt.add(texto("!", .075, .003, "oswald").em(0, .265, .157), PRETO); pt.add(texto("EXAUSTÃO", .05, .003, "barlow").em(0, .10, .153), PRETO)


@modelo("f01_fusivel", 1500)
def fusivel(m): g = m.obj("fusivel"); g.add(caixa(.052, .10, .052, .008, 2), "liso|e2dac6|0.3|0|0"); [g.add(caixa(.024, .05, .006, .002, 1).em(0, s * .072, 0), LATAO) for s in (-1, 1)]; g.add(caixa(.054, .035, .054, .006, 1), "liso|2c5d9c|0.4|0|0"); g.add(texto("200A", .016, .002, "barlow", res=1).em(0, 0, .0275), BRANCO)


# ================================================================== sala de controle: doze monitores e a mesa. Telas: x = (c - 1,5) * 0,76; y = 2,30 - 0,60 * l; z = 0,300
@modelo("f01_monitores", 30000, centrar=(0, 0, 0))
def monitores(m):
    g = m.obj("estante"); [g.add(caixa(.06, 2.62, .52, .006, 1).em(x, 1.31, 0), FERRO) for x in (-1.55, 1.55)]; [g.add(caixa(3.10, .03, .50, .004, 1).em(0, y, 0), FERRO) for y in (.80, 1.40, 2.00, 2.60)]; g.add(caixa(3.10, .80, .04, .004, 1).em(0, .40, -.22), ZINCO)
    for l in range(3):
        for c in range(4):
            x, y = (c - 1.5) * .76, 2.30 - .60 * l; T = lambda w, h, z, r: [(a, b, z) for a, b in [q[:2] for q in arred(ret(w, h), r, 3, True)]]
            corpo = loft([T(.40, .32, -.24, .02), T(.46, .38, -.10, .02), T(.62, .50, .06, .03), T(.64, .52, .26, .03), T(.63, .51, .30, .03)], ang=30); boca = loft([T(.52, .39, .32, .05), T(.50, .37, .285, .05), T(.49, .36, .27, .05)], ang=30); g.add(corta(corpo, boca, 30).em(x, y, 0), "liso|c4bfae|0.6|0|0" if (l + c) % 3 else "liso|a8a79c|0.6|0|0")
            g.add(caixa(.42, .035, .012, .003, 1).em(x - .06, y - .225, .305), PRETO); [g.add(cil(.009, .012, .002, 10).rx(90).em(x + .20 + .03 * k, y - .225, .308), CHAPA) for k in range(3)]; g.add(tubo(curva([(x, y - .1, -.24), (x + .05, y - .25, -.30), (x, y - .55, -.26)], 4), .010, 6), PRETO)
    # mesa: doze teclas grandes na mesma ordem dos monitores
    g.add(_lat(arred([(.62, .70), (1.42, .70), (1.42, .755), (1.02, .79), (.66, .93), (.60, .93)], .012, 2, True), 3.10), "liso|6f7268|0.55|0.15|0"); [g.add(caixa(.05, .70, .70, .006, 1).em(x, .35, 1.02), ZINCO) for x in (-1.48, 0, 1.48)]
    for l in range(3):
        for c in range(4):
            n = l * 4 + c + 1; x = (c - 1.5) * .19; t = l * .085; P0 = np.array([x, .905 - t * .37, .70 + t * .93]); m.obj("tecla_%d" % n).add(caixa(.070, .030, .055, .008, 2).rx(21).em(*(P0 + [0, .014, 0])), "liso|b8b09a|0.4|0|0"); g.add(texto(str(n), .020, .002, "barlow", res=1).rx(-69).em(*(P0 + [-.055, .006, 0])), BRANCO)
    g.add(cano([(-1.0, .80, .98), (-1.0, .98, .98), (-.98, 1.12, .92), (-.92, 1.18, .84)], .007, .08), CROMO); g.add(torno([(0, 0), (.018, .004), (.020, .05), (.012, .065), (0, .066)], 14).ate((-.92, 1.18, .84), (-.90, 1.20, .81)), PRETO); g.add(caixa(.46, .02, .16, .008, 2).em(1.02, .815, .98).rx(0), PLAST); [g.add(caixa(.025, .014, .022, .004, 1).em(.83 + .03 * i, .832, .93 + .03 * j), "liso|cfc9b6|0.5|0|0") for i in range(13) for j in range(4)]
    g.add(torno([(0, 0), (.036, 0), (.04, .09), (.036, .09), (.033, .01), (0, .01)], 18).em(.62, .785, 1.20), "liso|d8d2c2|0.3|0|0"); g.add(torno([(0, 0), (.06, 0), (.07, .02), (.062, .022), (.05, .008), (0, .008)], 18).em(-.62, .785, 1.20), "liso|7a5a30|0.2|0|0"); [g.add(cil(.004, .035, 0, 6).rz(90 + 20 * k).em(-.62 + .015 * k, .797, 1.20 + .02 * k), "liso|e8e0cc|0.9|0|0") for k in range(-1, 2)]


@modelo("f01_cadeira_op", 6000)
def cadeira_op(m):
    g = m.obj("cadeira"); g.add(almofada(.48, .10, .46, .06, .3).em(0, .50, 0), "liso|5a2f28|0.6|0|0"); g.add(almofada(.44, .09, .50, .06, .3).rx(-80).em(0, .86, .24), "liso|5a2f28|0.6|0|0"); g.add(ripa((0, .46, .16), (0, .80, .27), .06, .015, (0, 0, 1)), FERRO); g.add(cil(.028, .30, .004, 14).em(0, .30, 0), CROMO); [g.add(ripa((0, .13, 0), (.28 * sen(a), .075, .28 * cos(a)), .045, .03, bis=.008), FERRO) for a in range(0, 360, 72)]; [g.add(esfera(.032, 12, 8).em(.28 * sen(a), .032, .28 * cos(a)), PRETO) for a in range(0, 360, 72)]


# ================================================================== a marca
@modelo("f01_refletor", 12000, centrar=(0, 0, 0))      # aponta para +Z e um pouco para baixo; lente em y = 2,42
def refletor(m):
    g = m.obj("tripe"); C_ = (0, 2.42, 0); [g.add(barra((.05 * sen(a), .62, .05 * cos(a)), (.62 * sen(a), .03, .62 * cos(a)), .016, 10), PRETO) for a in (30, 150, 270)]; [g.add(barra((.03 * sen(a), .34, .03 * cos(a)), (.32 * sen(a), .32, .32 * cos(a)), .010, 8), PRETO) for a in (30, 150, 270)]; [g.add(esfera(.028, 10, 8).em(.62 * sen(a), .028, .62 * cos(a)), BORRACHA) for a in (30, 150, 270)]
    g.add(barra((0, .28, 0), (0, 1.40, 0), .024, 14), PRETO); g.add(barra((0, 1.30, 0), (0, 2.04, 0), .017, 12), CROMO); g.add(cil(.034, .08, .008, 14).em(0, 1.40, 0), PRETO); g.add(ripa((.03, 1.40, 0), (.09, 1.43, 0), .014, .014), CROMO); g.add(cil(.032, .07, .006, 14).em(0, .60, 0), PRETO); g.add(cil(.030, .06, .006, 14).em(0, 2.04, 0), PRETO)
    g.add(cano([(-.25, 2.42, 0), (-.25, 2.08, 0), (.25, 2.08, 0), (.25, 2.42, 0)], .014, .06, 4, 10), PRETO); [g.add(cil(.035, .03, .006, 14).rz(90).em(s * .262, 2.42, 0), CROMO) for s in (-1, 1)]
    c = m.obj("cabeca", C_); q = [torno([(0, -.24), (.14, -.24), (.19, -.18), (.20, -.10), (.20, .16), (.215, .17), (.215, .20), (.19, .20), (.19, .10), (0, .10)], 32).mat("liso|1c1d1f|0.45|0.35|0")] + [caixa(.10, .012, .16, .003, 1).em(0, .205, -.06 + .04 * k).rz(0).mat(PRETO) for k in range(2)] + [anel(.19, .008, 32, 6).em(0, .195, 0).mat(CROMO)]
    for a in (0, 90, 180, 270): q.append(extr([(-.17, 0), (.17, 0), (.12, .20), (-.12, .20)], .006, .001, 1).rx(-62).em(0, .20, -.205).ry(a).mat(PRETO))
    c.add(junta(q).rx(90).rx(9).em(*C_)); m.obj("lente", C_).add(torno([(0, .150), (.03, .150), (.032, .142), (.07, .146), (.072, .138), (.11, .142), (.112, .134), (.15, .138), (.152, .128), (.186, .134), (.19, .12)], 32).rx(90).rx(9).em(*C_), "liso|f4ead2|0.1|0|0"); g.add(tubo(curva([(0, 2.30, -.22), (.10, 1.6, -.20), (.05, .60, -.12), (.25, .04, -.35), (.9, .015, -.9), (1.6, .015, -1.1), (2.4, .015, -2.2)], 7), .010, 8), PRETO)


# ================================================================== a cabine: a mesma em toda a fita. Porta em +Z; por dentro 2,0 x 2,0 x 2,35
@modelo("f01_cabine", 30000, centrar=(0, 0, 0))
def cabine(m):
    MAD, BEGE, LAM = "ph|plywood|1.3|f2c4b0|0.7|0", "liso|c9bfa4|0.5|0|0", "liso|8f9391|0.3|0.6|0"; g = m.obj("caixa"); g.add(caixa(2.12, .06, 2.24, .004, 1).em(0, -.03, .06), FERRO); g.add(caixa(2.0, .012, 2.0, .002, 1).em(0, .004, 0), "ph|old_linoleum_flooring_01|0.8|b07464|0.8|0")
    for x0, x1, eixo, k in ((-1, 1, "z", -1.0), (-1, 1, "x", -1.0), (-1, 1, "x", 1.0)):
        for i in range(3):
            c_ = -.667 + .667 * i; a = lambda w, h, e, y, mat, r=.006: g.add((caixa(w, h, e, r, 2).em(c_, y, k + .012) if eixo == "z" else caixa(e, h, w, r, 2).em(k - np.sign(k) * .012, y, c_)), mat)
            if not (eixo == "z" and i == 1): a(.645, 1.20, .024, 1.62, MAD)
            else: a(.645, 1.20, .010, 1.62, "liso|b7a98a|0.8|0|0"); [g.add(caixa(.03, .03, .012, .004, 1).em(c_ + sx * .29, 1.62 + sy * .55, k + .024), CROMO) for sx in (-1, 1) for sy in (-1, 1)]      # aqui havia um espelho
            a(.645, .84, .024, .52, MAD); a(.66, .10, .030, .06, LAM, .004)
        w = caixa(2.02, 2.36, .04, 0); g.add(w.em(0, 1.18, k - .02) if eixo == "z" else w.ry(90).em(k + np.sign(k) * .02, 1.18, 0), FERRO)
        b = [(-.88, .98), (.88, .98)]; P_ = (lambda u, y, d: (u, y, k + d)) if eixo == "z" else (lambda u, y, d: (k - np.sign(k) * d, y, u)); g.add(tubo([P_(-.88, .98, .085), P_(.88, .98, .085)], .018, 14), LATAO); [g.add(barra(P_(u, .98, .02), P_(u, .98, .085), .010, 8), LATAO) for u in (-.75, 0, .75)]
    g.add(caixa(2.02, .05, 2.02, .004, 1).em(0, 2.385, 0), BEGE); [g.add(caixa(.05, .05, 1.7, .008, 1).em(x, 2.34, 0), LAM) for x in (-.62, 0, .62)]; lz = m.obj("luz"); [lz.add(caixa(.54, .012, 1.60, .004, 1).em(x, 2.352, 0), "liso|efe9d8|0.6|0|0") for x in (-.31, .31)]
    # frente: batentes, bandeira com o visor, painel de botões
    for s in (-1, 1): g.add(caixa(.44, 2.12, .05, .006, 1).em(s * .78, 1.06, 1.0), LAM); g.add(caixa(.03, 2.12, .16, .006, 1).em(s * .565, 1.06, 1.05), LAM)
    g.add(caixa(2.0, .26, .05, .006, 1).em(0, 2.24, 1.0), LAM); g.add(caixa(.30, .15, .03, .008, 2).em(0, 2.235, .972), PRETO); g.add(caixa(1.16, .025, .16, .004, 1).em(0, .0, 1.08), LATAO)
    g.add(caixa(.30, 1.20, .03, .01, 2).em(.78, 1.30, .965), "liso|a7a89f|0.35|0.55|0"); fl = [51, 48, 44, 40, 31, 28, 23, 20, 17, 14, 8, 5, 2, 0]
    for k, n in enumerate(fl): x, y = .72 + .12 * (k % 2), 1.80 - .115 * (k // 2); g.add(anel(.030, .004, 24, 6).rx(90).em(x, y, .946), CROMO); m.obj("andar_%d" % n).add(cil(.026, .018, .004, 22).rx(90).em(x, y, .945), "liso|d9d2be|0.4|0|0"); g.add(texto(str(n), .020, .002, "barlow", res=1).ry(180).em(x, y - .002, .9345), PRETO)
    g.add(cil(.024, .02, .005, 20).rx(90).em(.78, .92, .944), VERM); g.add(texto("ALARME", .012, .002, "barlow", res=1).ry(180).em(.78, .878, .949), PRETO); [g.add(cil(.004, .003, 0, 8).rx(90).em(.735 + .018 * i, 1.0 + .0 - .0 + .018 * j - .02, .949), PRETO) for i in range(6) for j in range(3)]
    g.add(caixa(.36, .17, .008, .004, 1).em(-.78, 1.72, .970), LATAO); g.add(texto("LOTAÇÃO", .024, .002, "barlow", res=1).ry(180).em(-.78, 1.765, .965), PRETO); g.add(texto("3 PASSAGEIROS", .034, .002, "barlow", res=1).ry(180).em(-.78, 1.705, .965), PRETO); g.add(texto("240 KG", .016, .002, "barlow", res=1).ry(180).em(-.78, 1.662, .965), PRETO)
    # banquinho do ascensorista, dobrado para baixo
    g.add(almofada(.34, .06, .30, .04, .3).em(-.80, .56, .52), "liso|6d2f28|0.55|0|0"); g.add(caixa(.30, .02, .26, .004, 1).em(-.82, .515, .52), FERRO); g.add(ripa((-.98, .30, .52), (-.72, .50, .52), .03, .012), FERRO)
    for s, n in ((-1, "porta_E"), (1, "porta_D")): p = m.obj(n, (s * .275, 1.05, 1.06)); p.add(caixa(.55, 2.10, .035, .004, 1).em(s * .275, 1.05, 1.06), LAM); p.add(corta(caixa(.40, 1.70, .012, .004, 1), caixa(.36, 1.66, .02, 0)).em(s * .275, 1.10, 1.04), LAM); p.add(caixa(.012, 2.08, .045, .003, 1).em(s * .006, 1.05, 1.06), BORRACHA)


@modelo("f01_grade", 9000, centrar=(0, 0, 0))      # boca do retorno: 8,0 x 4,7. Duas folhas; origem no meio, no chão
def grade(m):
    q = m.obj("batente"); [q.add(caixa(.12, 4.74, .12, .01, 1).em(x, 2.37, 0), OXID) for x in (-3.94, 3.94)]; q.add(caixa(8.0, .12, .12, .01, 1).em(0, 4.68, 0), OXID); [q.add(barra((x, 2.62, 0), (x, 4.62, 0), .014, 8), OXID) for x in np.arange(-3.7, 3.75, .185)]; q.add(caixa(7.8, .07, .06, .006, 1).em(0, 2.60, 0), OXID)
    for s, n in ((-1, "folha_E"), (1, "folha_D")): f = m.obj(n, (s * 3.86, 1.28, 0)); [f.add(caixa(3.82, .06, .05, .006, 1).em(s * 1.94, y, 0), OXID) for y in (.10, 1.28, 2.50)]; [f.add(caixa(.06, 2.46, .05, .006, 1).em(x, 1.30, 0), OXID) for x in (s * .05, s * 3.83)]; [f.add(barra((s * x, .10, 0), (s * x, 2.50, 0), .012, 8), OXID) for x in np.arange(.22, 3.8, .165)]
    c = m.obj("corrente"); c.add(L.corrente(curva([(-.06, 1.42, .05), (.02, 1.30, .075), (.08, 1.42, .05)], 6), .035, .005), FERRO); c.add(L.corrente(curva([(.07, 1.38, -.05), (0, 1.36, .06), (-.07, 1.38, -.05)], 6), .035, .005), FERRO); c.add(caixa(.075, .085, .03, .012, 2).em(.02, 1.225, .085), LATAO); c.add(cano([(-.005, 1.26, .085), (-.005, 1.315, .085), (.045, 1.315, .085), (.045, 1.26, .085)], .007, .02), CROMO)


if __name__ == "__main__":
    arg = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []; meus = [n for n in L.MODELOS if n.startswith("f01_")]; nomes = [n if n.startswith("f01_") else "f01_" + n for n in arg[0].split(",")] if arg and arg[0] else meus; ruins = []
    for n in nomes:
        try: L.rodar([n])
        except Exception: traceback.print_exc(); ruins.append(n)
    print("F01 total", len(nomes), "erros", ruins, flush=True)
