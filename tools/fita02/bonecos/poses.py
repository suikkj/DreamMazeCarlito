# -*- coding: utf-8 -*-
"""poses.py  As animacoes de cada personagem (rodam no Blender, sobre o esqueleto do cri4_kit). g.pt = pontos do boneco novo: olho_E, olho_D, boca, orelha_D..."""
from cri4_kit import *


def _poses_vitrine(g, base=35):
    def pose(e, d, cab, q):
        def fn(t):
            p = pose_base(g, base, 8, 0, 12, cab); p["quadril"] = rot(Z, q); p["coxa_E"] = rot(X, -10) @ rot(Z, -q); p["coxa_D"] = rot(X, 8) @ rot(Z, -q)
            for l, x in (("E", e), ("D", d)):
                if x: g.braco_em(p, l, *x)
            return p
        return fn
    g.anima("pose_1", 1.0, pose(((0.62, 0.30, -0.72), (-0.72, -0.55, -0.30), (-0.8, -0.2, -0.5), (-0.3, 0.8, 0.1)), None, (30, 6, 0), 10)); g.anima("pose_2", 1.0, pose(((0.28, -0.72, -0.62), (0.12, -0.98, -0.02), (0.1, -1, 0.05), (0, 0, 1)), ((0.20, 0.12, -1), (0.12, -0.9, -0.35)), (-24, -8, 4), -12)); g.anima("pose_3", 1.0, pose(((0.26, -0.05, -1), (-0.62, -0.78, -0.12)), ((0.26, -0.05, -1), (-0.62, -0.78, -0.20)), (0, 12, 6), 0))


def no_chao(g, baixa=24, colo=False):
    """de pernas cruzadas no chao; colo=True segura alguma coisa (o tablet) na frente do peito"""
    def f(t):
        p = pose_base(g, 36, 20, baixa + 1.2 * math.sin(TAU * t), 16, (0, 0, 6)); p["_desloca"] = (0, 0, -g.J["quadril"][2] + 0.145 * g.k)
        for l, sx, abre, dobra in (("E", 1, 50, 108), ("D", -1, 57, 134)): p["coxa_" + l] = rot(Z, sx * abre) @ rot(X, -80) @ rot(Z, sx * 78); p["canela_" + l] = rot(X, dobra); p["pe_" + l] = rot(X, 26)
        for l in "ED":
            if colo: g.braco_em(p, l, (0.24, -0.55, -0.80), (-0.18, -0.95, 0.22 + 0.01 * math.sin(TAU * t)), (-0.10, -0.95, 0.25), (-0.8, 0.1, 0.5), 34)
            else: g.alcanca(p, l, g.ponto(p, "coxa_" + l, g.J["canela_" + l] + np.array([-0.074 if l == "E" else 0.074, -0.016, 0.05]) * g.k), (0.9, 0.3, -0.5), (0, -0.8, -0.5), (0, 0, -1), 24)
        return p
    return f


def oribela(g):
    import atos_oribela; atos_oribela.atos(g); k = dict(baixa=39, cotovelo=12, curva=2, dedos=16)
    def filma(t):      # a pose da arte: a camera na frente do rosto, uma mao de cada lado, dedos por cima e polegar por baixo
        p = parado(g, 1.0, 0.8, cabeca=(0, 9, 3), **k)(t); c = g.pt["camera"]
        for l, sx in (("D", -1), ("E", 1)): g.alcanca(p, l, g.ponto(p, "cabeca", c + [sx * 0.083, 0.008, -0.078]), (1, 0.25, -0.70), (-0.10, 0.02, 1.0), (-1.0, 0.06, 0.0), 40, )
        return p
    g.anima("filma", 4.0, filma); g.anima("sentado", 5.0, no_chao(g, 30, True), False)


def eris(g):
    import atos_eris; atos_eris.atos(g)


def expedicao(g):
    k = dict(baixa=36, cotovelo=16, curva=4, dedos=18); g.anima("parado", 5.0, parado(g, 1.2, 1.2, **k)); g.anima("andar", 1.1, andar(g, 22, 42, 16, 6, 3, 6, **k))
    def bate(t): p = parado(g, 1.0, 0.8, cabeca=(0, 0, 2), **k)(t); q = max(0, math.sin(3 * TAU * t)) * 0.10; g.braco_em(p, "D", (0.34, -0.80, -0.10), (0.06, -0.42 - q, 0.88), (0.0, -0.12, 1), (0, -1, 0), 12); g.braco_em(p, "E", (0.34, -0.80, -0.16), (0.06, -0.40, 0.88), (0.0, -0.10, 1), (0, -1, 0), 8); return p
    g.anima("olha", 5.0, parado(g, 1.0, 0.8, cabeca=(0, 0, -30), **k)); g.anima("bate", 1.6, bate); g.anima("sentado", 5.0, no_chao(g), False)


def aurora(g):
    zc = g.J["coluna1"][2]; k = dict(baixa=37, cotovelo=22, curva=5, dedos=20); g.anima("parado", 4.5, parado(g, 1.5, 1.3, cabeca=(0, 5, 3), **k)); g.anima("andar", 1.1, andar(g, 17, 34, 10, 5, 3, 5, **k))
    def acena(t): p = parado(g, 1.0, 1.0, cabeca=(0, 7, 6), **k)(t); a = math.sin(2 * TAU * t); g.braco_em(p, "D", (0.72, -0.30, -0.62), (0.28 + 0.16 * a, -0.35, 0.90), (0.10 + 0.34 * a, -0.10, 1.0), (0, -1, 0.05), 6); return p
    def cozinha(t):
        p = parado(g, 1.0, 0.8, cabeca=(0, 0, 20), **k)(t); a = TAU * t
        g.alcanca(p, "D", np.array([-0.10 + 0.05 * math.cos(2 * a), -0.42 + 0.05 * math.sin(2 * a), zc + 0.12]), (0.9, 0.3, -0.6), (0.05, -0.9, -0.25), (0.9, 0, -0.2), 60); g.alcanca(p, "E", np.array([0.17, -0.38, zc + 0.05]), (0.9, 0.3, -0.6), (-0.2, -0.95, -0.1), (-0.5, 0, -0.8), 26); return p
    def abraco(t): p = parado(g, 1.2, 1.0, cabeca=(0, 10, 4), **k)(t); q = 0.05 * math.sin(TAU * t); [g.braco_em(p, l, (0.62, -0.62, -0.42), (0.30, -0.92, 0.02 + q), (0.05, -0.95, 0.15), (-0.8, 0.0, 0.5), 10) for l in "ED"]; return p
    g.anima("acena", 2.4, acena); g.anima("cozinha", 3.0, cozinha); g.anima("abraco", 3.6, abraco); import atos_aurora; atos_aurora.atos(g)


def magrelo(g):
    k = dict(baixa=40, cotovelo=10, curva=26, dedos=12, pende=8); g.anima("parado", 5.0, parado(g, 1.0, 0.8, cabeca=(0, 24, 6), **k)); g.anima("andar", 1.7, andar(g, 25, 42, 9, 5, 4, 10, 2.0, cabeca=(0, 18, 4), **k))
    def aponta(t):
        p = parado(g, 1.0, 0.6, cabeca=(-38, 14, 2), **k)(t); g.braco_em(p, "D", (0.30, -0.92, -0.18), (0.10, -1, 0.02 + 0.02 * math.sin(TAU * t)), (0.02, -1, 0.04), (0, 0, -1), 66)
        for i in (1, 2, 3): p["indicador%d_D" % i] = Quaternion()
        return p
    g.anima("aponta", 4.0, aponta)
    desl = Vector((0, 0.31, 0.60 - g.J["quadril"][2])); d = Vector((0, 0.20, 0.18)).normalized(); u = Vector((1, 0, 0)); n = d.cross(u); aro = Vector((0, -0.09, 0.73))

    def volante(t):      # num carrinho de bate-bate feito para crianca: joelhos na altura do peito, as duas maos no volante, olhando para a frente. Medidas do f02_batebate
        p = pose_base(g, 36, 20, 16, 12, (0, 0, -3)); r = 0.8 * math.sin(TAU * t); p["peito"] = rot(X, -r) @ p["peito"]; p["_desloca"] = desl; O = g.fk(p)[1]
        for l, sx in (("E", 1), ("D", -1)):
            A = Vector(O["coxa_" + l]); q = Vector((sx * 0.20, -0.15, 0.40 + 0.085 * g.k)) - A; L1, L2 = np.linalg.norm(g.J["canela_" + l] - g.J["coxa_" + l]), np.linalg.norm(g.J["pe_" + l] - g.J["canela_" + l]); D = min(max(q.length, abs(L1 - L2) + 0.01), (L1 + L2) * 0.998); w = q.normalized(); c = Vector((sx * 0.42, -0.30, 1.0)); c = (c - w * c.dot(w)).normalized(); x = (L1 * L1 - L2 * L2 + D * D) / (2 * D); j = w * x + c * math.sqrt(max(L1 * L1 - x * x, 0))
            g.dirige(p, "coxa_" + l, "canela_" + l, j); g.dirige(p, "canela_" + l, "pe_" + l, w * D - j); g.dirige(p, "pe_" + l, "artelhos_" + l, (sx * 0.12, -1, -0.28))
            a = -0.30; pega = aro + (u * sx * math.cos(a) + n * math.sin(a)) * 0.152; g.alcanca(p, l, pega + Vector((sx * 0.010, 0.075, 0.085)), (1.0, 0.25, 0.10), (-0.10, -0.62, -0.78), (-0.35, -0.55, -0.60), 58)
        return p
    g.anima("volante", 5.0, volante, False)


def professora(g):
    k = dict(baixa=39, cotovelo=26, curva=0, dedos=24); g.anima("parado", 4.5, parado(g, 0.9, 0.5, **k)); g.anima("andar", 1.15, andar(g, 19, 36, 8, 3, 1.5, 4, **k))
    def escreve(t):
        p = parado(g, 0.8, 0.5, **k)(t); a = TAU * t; o = g.J["cabeca"] + np.array([-0.24 + 0.09 * math.sin(a), -0.44, 0.10 + 0.030 * math.sin(6 * a)]); g.alcanca(p, "D", o, (0.8, 0.2, -0.9), (0.10, -0.55, 0.75), (-0.35, -0.8, -0.3), 46); p["cabeca"] = rot(X, -8) @ rot(Z, 2 * math.sin(2 * a)); return p
    def encara(t): p = escreve(0.1); a = TAU * t; p["pescoco"] = rot(Z, 62); p["cabeca"] = rot(Z, 104) @ rot(Y, 9 + 1.5 * math.sin(a)) @ rot(X, 7); return p      # o corpo continua no quadro; a cabeca deu a volta
    def pega(t): p = parado(g, 0.8, 0.5, cabeca=(0, 10, 12), **k)(t); [g.braco_em(p, l, (0.30, -0.85, -0.25), (0.05, -1, 0.12 + 0.05 * math.sin(TAU * t + (l == "D"))), (0, -1, -0.15), (0, 0, -1), 30) for l in "ED"]; return p
    g.anima("escreve", 4.0, escreve); g.anima("encara", 3.0, encara); g.anima("pega", 1.6, pega)


def salvavidas(g):
    b = g.pt["boca"]; k = dict(baixa=33, cotovelo=22, curva=10, dedos=26, pende=4)
    g.anima("parado", 5.0, parado(g, 2.2, 2.2, cabeca=(0, 6, 4), **k)); g.anima("andar", 1.5, andar(g, 20, 40, 12, 9, 5, 12, cabeca=(0, 7, 4), **k)); g.anima("sentado", 5.0, sentado(g, 84, 84, 12, 1.8, cabeca=(0, -5, 14), **k), False)
    def nada(t):
        p = pose_base(g, 30, 10, 0, 6, (0, 0, -52)); a = TAU * t; p["quadril"] = rot(X, 84) @ rot(Z, 14 * math.sin(a)); p["_desloca"] = (0, 0, -g.J["quadril"][2] + 0.10)
        for l, o in (("E", 0), ("D", PI)):
            f = a + o; c, s_ = math.cos(f), math.sin(f); g.braco_em(p, l, (0.35, -c, 0.55 * s_ + 0.1), (0.05, -c - 0.35, 0.9 * s_ - 0.1), dedos=6); p["coxa_" + l] = rot(X, 13 * math.sin(f * 3)); p["canela_" + l] = rot(X, 12 + 9 * math.sin(f * 3 - 1)); p["pe_" + l] = rot(X, 48)
        return p
    def apita(t): p = parado(g, 1.0, 0.5, cabeca=(0, 0, -4), **k)(t); g.alcanca(p, "D", g.ponto(p, "cabeca", b + [-0.055, -0.075, -0.055]), (0.9, 0.0, -0.5), (0.55, 0.35, 0.75), (0, 0.9, -0.2), 62); return p
    def pega(t): p = parado(g, 1.0, 1.0, cabeca=(0, 4, 0), **k)(t); [g.braco_em(p, l, (0.35, -0.85, -0.2), (0.02, -1, 0.05 + 0.06 * math.sin(TAU * t + (l == "D") * 2)), (0, -1, -0.1), (0, 0, -1), 34) for l in "ED"]; return p
    g.anima("nadar", 1.9, nada, False); g.anima("apita", 2.0, apita); g.anima("pega", 1.6, pega)


def rasurado(g):
    k = dict(baixa=38, cotovelo=8, curva=2, dedos=12); g.anima("parado", 6.0, parado(g, 0.0, 0.0, **k)); g.anima("andar", 1.2, andar(g, 25, 44, 5, 4, 2, 4, 5.0, **k)); _poses_vitrine(g)


def faroleiro(g):
    k = dict(baixa=34, cotovelo=18, curva=14, dedos=22, pende=2)
    def segura(fn):
        def f(t): p = fn(t); q = 0.03 * math.sin(TAU * t); g.braco_em(p, "E", (0.34, -0.42 + q, -0.84), (0.05, -0.92, -0.30 + q)); fecha(g, p, "E", 78); return g.prumo(p, "E")
        return f
    def grava(t): p = segura(parado(g, 1.2, 0.8, cabeca=(-10, 0, 22), **k))(t); a = TAU * t; g.alcanca(p, "D", np.array([-0.10, -0.52, g.J["peito"][2] + 0.02 + 0.04 * max(0, math.sin(3 * a))]), (0.9, 0.2, -0.5), (0, -0.8, -0.4), (-0.3, -0.2, -0.8), 74); return p
    def pega(t): p = segura(parado(g, 1.2, 0.8, cabeca=(0, 0, 4), **k))(t); g.braco_em(p, "D", (0.28, -0.88, -0.2), (0.0, -1, 0.05 + 0.05 * math.sin(TAU * t)), (0, -1, -0.1), (0, 0, -1), 34); return p
    g.anima("parado", 5.0, segura(parado(g, 1.8, 1.4, cabeca=(0, 0, 10), **k))); g.anima("andar", 1.45, segura(andar(g, 19, 38, 12, 7, 5, 8, manca=0.35, cabeca=(0, 3, 8), **k))); g.anima("grava", 2.4, grava); g.anima("pega", 1.6, pega)


def atendente(g):
    me = g.pt["fone"]; k = dict(baixa=39, cotovelo=10, curva=-3, dedos=14)
    def ouve(fn):
        def f(t): p = fn(t); g.alcanca(p, "D", g.ponto(p, "cabeca", me + [-0.050, 0.020, -0.060]), (1.0, 0.0, -0.75), (0.30, -0.20, 0.90), (-0.85, -0.10, 0.1), 58); return p
        return f
    def pega(t): p = parado(g, 0.8, 0.8, cabeca=(0, 14, -4), **k)(t); [g.braco_em(p, l, (0.42, -0.80, -0.15), (0.0, -1, 0.10 + 0.05 * math.sin(TAU * t + (l == "D"))), (0, -1, -0.05), (0, 0, -1), 22) for l in "ED"]; return p
    g.anima("parado", 5.0, ouve(parado(g, 0.8, 0.8, cabeca=(0, -9, 0), **k))); g.anima("andar", 1.0, ouve(andar(g, 24, 44, 14, 5, 2, 4, cabeca=(0, -9, 0), **k))); g.anima("vira", 3.0, ouve(parado(g, 0.4, 0.3, cabeca=(86, -14, 0), **k))); g.anima("pega", 1.4, pega)


def bailarina(g):
    k = dict(baixa=34, cotovelo=20, curva=-6, dedos=16)
    def arco_(p, alto=1.0):
        for l in "ED": g.braco_em(p, l, (0.80, -0.22, 0.62 * alto - 0.35 * (1 - alto)), (-0.18, -0.28 - 0.5 * (1 - alto), 0.95 * alto - 0.1), (-0.72, -0.12, 0.55 * alto - 0.2 * (1 - alto)), (-0.55, -0.1, -0.8), 14); p["pe_" + l] = rot(X, 46); p["artelhos_" + l] = rot(X, 10)
        return p
    def gira(t): p = arco_(pose_base(g, **k)); a = TAU * t; p["coxa_D"] = rot(Z, -34) @ rot(X, 40 + 1.5 * math.sin(a)); p["canela_D"] = rot(X, 62); p["cabeca"] = rot(Y, 5) @ rot(X, -6); return p
    def ponta(t): p = andar(g, 13, 14, 0, 2, 0.5, 0, 0, base=pose_base(g, **k))(t); return arco_(p, 0.35)
    def dorme(t):
        r = 1.2 * math.sin(TAU * t); p = pose_base(g, 40, 8, 0, 12)
        for o in ("coluna1", "coluna2", "peito"): p[o] = rot(X, 24 + r)
        p["pescoco"] = rot(X, 24); p["cabeca"] = rot(X, 30) @ rot(Y, 8)
        for l in "ED": g.braco_em(p, l, (0.10, -0.04 + 0.01 * r, -1), (0.02, -0.02, -1), dedos=10); p["coxa_" + l] = rot(X, -8); p["canela_" + l] = rot(X, 16); p["pe_" + l] = rot(X, -8)
        return p
    def pega(t): p = pose_base(g, **k); [g.braco_em(p, l, (0.35, -0.85, 0.05), (0.0, -1, 0.10 + 0.04 * math.sin(TAU * t)), (0, -1, 0), (0, 0, -1), 20) for l in "ED"]; p["pe_E"] = p["pe_D"] = rot(X, 46); p["cabeca"] = rot(Y, 16); return p
    g.anima("girar", 3.0, gira); g.anima("parado", 3.0, gira); g.anima("andar", 0.62, ponta); g.anima("dormir", 5.0, dorme); g.anima("pega", 1.6, pega)


def mascote(g):
    k = dict(baixa=26, cotovelo=14, curva=0, pende=2); g.anima("parado", 5.0, parado(g, 0.0, 1.6, cabeca=(0, 9, 4), **k)); g.anima("andar", 1.2, andar(g, 17, 26, 16, 12, 9, 4, cabeca=(0, 5, 2), **k))
    def acena(t): p = parado(g, 0, 1.0, cabeca=(0, 14, 0), **k)(t); a = math.sin(2 * TAU * t); g.braco_em(p, "D", (0.85, -0.30, 0.25), (0.25 + 0.35 * a, -0.25, 0.95), (0.15 + 0.45 * a, -0.1, 1), (0, -1, 0)); return p
    def pega(t): p = parado(g, 0, 0.6, cabeca=(0, 0, 10), **k)(t); [g.braco_em(p, l, (0.35, -0.90, 0.10), (-0.12, -1, 0.10 + 0.08 * math.sin(TAU * t + (l == "D"))), (-0.1, -1, 0), (-0.3, 0, -1)) for l in "ED"]; return p
    def montado(t):      # sentado no cavalo, largado: a cabeca caida para a frente
        p = pose_base(g, 30, 20, 16, 0, (10, 12, 34))
        for l, sx in (("E", 1), ("D", -1)): p["coxa_" + l] = rot(Z, sx * 30) @ rot(X, -62); p["canela_" + l] = rot(X, 52); g.braco_em(p, l, (0.12, -0.35, -0.9), (0.02, -0.45, -0.9))
        return p
    g.anima("acena", 2.2, acena); g.anima("pega", 1.4, pega); g.anima("montado", 1.0, montado, False)


def manequim(g): g.anima("parado", 1.0, parado(g, 0, 0, baixa=37, cotovelo=10, dedos=8)); _poses_vitrine(g)
def aluno(g): g.anima("parado", 4.0, parado(g, 0.8, 0.8, baixa=38, cotovelo=10, curva=4, dedos=16))


def estatua(g): import atos_estatua; atos_estatua.atos(g)


T = dict(estatua_1=estatua, estatua_2=estatua, estatua_3=estatua, estatua_4=estatua, oribela=oribela, eris=eris, jerico=expedicao, sunny=expedicao, exp3=expedicao, exp4=expedicao, aurora=aurora, magrelo=magrelo, professora=professora, salvavidas=salvavidas, rasurado=rasurado, rasurado_nome=rasurado, faroleiro=faroleiro, atendente=atendente, bailarina=bailarina, manequim=manequim, mascote=mascote, aluno_1=aluno, aluno_2=aluno, aluno_3=aluno, aluno_4=aluno, aluno_5=aluno)
