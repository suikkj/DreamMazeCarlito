# -*- coding: utf-8 -*-
"""atuacao.py (Blender)  Atuacao por quadros-chave em poucas medidas. O pe que pisa fica onde pisou (cinematica inversa), a mao pode encostar
num ponto do mundo, e respiracao e vida entram por cima. Eixos do corpo: frente -Y, esquerda dela +X, cima +Z. Metros e graus.

  a = Ator(g, baixa=39, cotovelo=12, curva=2, dedos=16)
  a.toca("larga", 1.1, [(0, S), (0.5, dict(...)), (1.1, dict(...))])      cada quadro herda o que nao diz do anterior
Medidas: q bacia (desloca) · gq bacia (vira, inclina p/ frente, tomba) · tr tronco (torce, curva, tomba) · ca cabeca (vira, tomba, olha p/ baixo)
  om ombros (sobe E, sobe D, fecha p/ frente) · pE pD pes (x, y, z, vira, calcanhar+/ponta-) · jo joelhos para fora (E, D)
  mE mD pulso no espaco do peito · nE nD pulso no mundo · w (E, D) quanto vale o do mundo · gr (E, D) quanto o braco acompanha a inclinacao do peito
  cE cD para onde dobra o cotovelo · hE hD direcao da mao · lE lD para onde olha a palma · dE dD dedos (fecha, polegar) · le lente · mi mira da lente"""
from cri4_kit import *


def _pchip(ts, Y, t):
    """interpola sem passar do ponto; onde dois quadros sao iguais, fica parado"""
    n = len(ts)
    if n == 1 or t <= ts[0]: return Y[0]
    if t >= ts[-1]: return Y[-1]
    i = min(int(np.searchsorted(ts, t, "right")) - 1, n - 2); h = np.diff(ts); d = np.diff(Y, axis=0) / h[:, None]
    def m(k):
        if k in (0, n - 1): return np.zeros(Y.shape[1])
        a, b, w1, w2 = d[k - 1], d[k], 2 * h[k] + h[k - 1], h[k] + 2 * h[k - 1]; ok = a * b > 0; return np.where(ok, (w1 + w2) / (w1 / np.where(ok, a, 1) + w2 / np.where(ok, b, 1)), 0.0)
    u = (t - ts[i]) / h[i]; return (1 + 2 * u) * (1 - u) ** 2 * Y[i] + u * (1 - u) ** 2 * m(i) * h[i] + u * u * (3 - 2 * u) * Y[i + 1] + u * u * (u - 1) * m(i + 1) * h[i]


def sua(x, a=0.0, b=1.0): t = min(max((x - a) / (b - a), 0.0), 1.0); return t * t * (3 - 2 * t)
def rz(a, v): c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); return np.array([v[0] * c - v[1] * s, v[0] * s + v[1] * c] + list(v[2:]))
def vq(q, v): return np.array(q @ Vector(v))


ADIANTA = dict(ca=-0.07, om=0.03, mE=0.05, mD=0.05, hE=0.09, hD=0.09, dE=0.10, dD=0.10)      # a cabeca puxa, a mao chega depois


class Ator:
    def __init__(s, g, **k):
        s.g = g; p = pose_base(g, **k); T, O = g.fk(p); s.fns = {}; Ti, o = T["peito"].inverted(), O["peito"]; f = dict(cu=(0, 0), q=(0, 0, 0), gq=(0, 0, 0), tr=(0, k.get("curva", 0), 0), ca=(0, 0, 0), om=(0, 0, 0), jo=(4, 4), w=(0, 0), gr=(0.35, 0.35), le=(0, -0.62, 1.50), mi=(0, 0.4, 1.50), rs=(1.0,), vi=(1.0,))
        for l in "ED":
            u = g.dir("mao_" + l, "medio1_" + l); e = g.J["indicador1_" + l] - g.J["minimo1_" + l]; n0 = norma(np.cross(u, e)) * (1 if l == "E" else -1); me = (np.array(O["braco_" + l]) + np.array(O["mao_" + l])) / 2
            f.update({"m" + l: tuple(vq(Ti, np.array(O["mao_" + l]) - np.array(o))), "n" + l: tuple(O["mao_" + l]), "c" + l: tuple(vq(Ti, norma(np.array(O["antebraco_" + l]) - me))), "h" + l: tuple(vq(Ti, vq(T["mao_" + l], u))), "l" + l: tuple(vq(Ti, vq(T["mao_" + l], n0))), "d" + l: (k.get("dedos", 14), k.get("dedos", 14) * 0.5), "p" + l: (0, 0, 0, 0, 0)})
        s.base = {a: np.array(b, float) for a, b in f.items()}

    def ficha(s, **k): return {**{a: np.array(b) for a, b in s.base.items()}, **{a: np.array(b, float) for a, b in k.items()}}

    # ---- uma ficha vira uma pose do esqueleto
    def _pe(s, l, v):
        """tornozelo e giro do pe no mundo. O calcanhar sobe girando na bola do pe; a ponta sobe girando no calcanhar"""
        J = s.g.J; a0 = np.array(J["pe_" + l]); piv = np.array([*J["artelhos_" + l][:2], 0.0]) if v[4] > 0 else np.array([a0[0], a0[1] + 0.045, 0.0]); R = rot(Z, v[3]) @ rot(X, v[4]); c = np.array([a0[0], a0[1], 0.0]); pw = c + v[:3] + rz(v[3], piv - c); return pw + vq(R, a0 - piv), R

    def pose(s, f):
        g = s.g; J = g.J; p = {}; p["quadril"] = rot(Z, f["gq"][0]) @ rot(X, f["gq"][1]) @ rot(Y, f["gq"][2]); d = np.array(f["q"]); tw, cv, ld = f["tr"]; pes = {l: s._pe(l, f["p" + l]) for l in "ED"}
        for _ in range(4):      # a bacia desce ate as duas pernas alcancarem o chao
            falta = 0.0
            for l in "ED": h = np.array(J["quadril"]) + d + vq(p["quadril"], np.array(J["coxa_" + l]) - np.array(J["quadril"])); L = (np.linalg.norm(J["canela_" + l] - J["coxa_" + l]) + np.linalg.norm(J["pe_" + l] - J["canela_" + l])) * 0.994; a = pes[l][0]; r2 = L * L - (h[0] - a[0]) ** 2 - (h[1] - a[1]) ** 2; falta = max(falta, h[2] - a[2] - math.sqrt(max(r2, 0.01)))
            if falta < 1e-4: break
            d[2] -= falta
        p["_desloca"] = tuple(d)
        for o, a, b, c in (("coluna1", 0.25, 0.30, 0.30), ("coluna2", 0.35, 0.35, 0.35), ("peito", 0.40, 0.35, 0.35)): p[o] = rot(Z, tw * a) @ rot(X, cv * b) @ rot(Y, ld * c)
        gi, to, ba = f["ca"]; p["pescoco"] = rot(Z, gi * 0.36) @ rot(X, ba * 0.32 - cv * 0.30) @ rot(Y, to * 0.35); p["cabeca"] = rot(Z, gi * 0.64) @ rot(X, ba * 0.68 - cv * 0.45) @ rot(Y, to * 0.65)
        p["clavicula_E"] = rot(Z, -f["om"][2]) @ rot(Y, -f["om"][0]); p["clavicula_D"] = rot(Z, f["om"][2]) @ rot(Y, f["om"][1]); T, O = g.fk(p)
        for i, l in enumerate("ED"):
            sx = 1 if l == "E" else -1; A = np.array(O["coxa_" + l]); alvo, R = pes[l]; q = alvo - A; L1, L2 = np.linalg.norm(J["canela_" + l] - J["coxa_" + l]), np.linalg.norm(J["pe_" + l] - J["canela_" + l]); D = min(max(np.linalg.norm(q), abs(L1 - L2) + 0.01), (L1 + L2) * 0.999); u = norma(q); fr = rz((f["p" + l][3] + f["gq"][0]) / 2 + sx * f["jo"][i], [0, -1.0, 0.0]); c = fr + np.array([0, 0, 0.35]); c = norma(c - u * (c @ u)); x = (L1 * L1 - L2 * L2 + D * D) / (2 * D); jl = u * x + c * math.sqrt(max(L1 * L1 - x * x, 0))
            g.dirige(p, "coxa_" + l, "canela_" + l, tuple(jl)); g.dirige(p, "canela_" + l, "pe_" + l, tuple(u * D - jl)); Tp = g.fk(p)[0]["canela_" + l]; p["pe_" + l] = Tp.inverted() @ R; p["artelhos_" + l] = rot(X, -max(0.0, f["p" + l][4]) * 0.92)
        Tp, Op = T["peito"], np.array(O["peito"]); fr = vq(Tp, (0, -1, 0)); so = rot(Z, math.degrees(math.atan2(fr[0], -fr[1])))      # so o giro: braco pendurado cai no prumo
        for i, l in enumerate("ED"):
            sx = 1 if l == "E" else -1; R = so.slerp(Tp, float(np.clip(f["gr"][i], 0, 1))); alvo = Op + vq(R, f["m" + l]); alvo = alvo * (1 - f["w"][i]) + np.array(f["n" + l]) * f["w"][i]; e = lambda v: (v[0] * sx, v[1], v[2])
            g.alcanca(p, l, tuple(alvo), e(vq(R, f["c" + l])), e(vq(R, norma(f["h" + l]))), e(vq(R, norma(f["l" + l]))), None); fecha(g, p, l, f["d" + l][0], f["d" + l][1])
            if f["cu"][i]:      # anelar e minimo dobrados, os outros dois esticados
                e_ = Vector(g.eixo_dedo(l)) * (-1 if l == "E" else 1)
                for d_ in ("anelar", "minimo"):
                    for i_, k_ in ((1, 0.8), (2, 1.0), (3, 0.7)): p["%s%d_%s" % (d_, i_, l)] = p["%s%d_%s" % (d_, i_, l)] @ Quaternion(e_, math.radians(f["cu"][i] * k_))
            for d_, w_ in ((("indicador", 0.75), ("anelar", 0.75), ("minimo", 0.75)) if "indicador1_" + l in J else ()):      # o repouso tem os dedos em leque: junta no do meio. O de fora fecha um pouco mais
                a_, b_ = Vector(g.dir(d_ + "1_" + l, d_ + "2_" + l)), Vector(g.dir("medio1_" + l, "medio2_" + l)); p[d_ + "1_" + l] = Quaternion().slerp(a_.rotation_difference(b_), w_) @ p[d_ + "1_" + l] @ Quaternion(Vector(g.eixo_dedo(l)) * (-1 if l == "E" else 1), math.radians(dict(indicador=-4, anelar=5, minimo=9)[d_] * min(1.0, f["d" + l][0] / 20.0)))
        p["_solto"] = {"lente": tuple(np.array(f["le"]) - np.array([0, -0.62, 1.50])), "mira": tuple(np.array(f["mi"]) - np.array([0, -0.10, 1.50]))}; return p

    def vive(s, f, t, dur, laco):
        """respiracao e tremor de gente parada. No laco, tudo fecha com o periodo"""
        en = 1.0 if laco else sua(t, 0, 0.5) * (1 - sua(t, dur - 0.5, dur)); n = max(1, round(dur / 3.7)) if laco else dur / 3.7; r = en * f["rs"][0] * math.sin(TAU * n * t / dur); v = en * f["vi"][0]; o = lambda a, b: math.sin(TAU * a * t / dur) if laco else math.sin(1.31 * a * t + b); f["tr"] = f["tr"] + np.array([0.5 * v * o(1, 0.4), -1.5 * r, 0.5 * v * o(1, 2.0)]); f["om"] = f["om"] + np.array([1.5 * r, 1.5 * r, 0]); f["ca"] = f["ca"] + np.array([1.1 * v * o(1, 1.1), 0.6 * v * o(2, 0.3), 0.8 * r + 0.6 * v * o(2, 2.4)]); f["q"] = f["q"] + np.array([0.0035 * v * o(1, 0.0), 0.002 * v * o(1, 1.7), 0.0012 * r]); return f

    def toca(s, nome, dur, chaves, laco=False, mexe=None, atraso=None, passo=2):
        """grava a animacao. chaves: [(segundo, {medida: valor})]; mexe(t, f): ajuste por codigo (passos, balanco)"""
        F = []; at = s.ficha()
        for t, d in chaves: at = {**at, **{a: np.array(b, float) for a, b in d.items()}}; F.append((t, at))
        ts = np.array([q[0] for q in F], float); Y = {a: np.stack([np.atleast_1d(q[1][a]) for q in F]) for a in F[0][1]}; at_ = {**ADIANTA, **(atraso or {})}
        def fn(u):
            t = u * dur; f = {a: _pchip(ts, y, t - (at_.get(a, 0.0) if 0 < t < dur else 0.0)) for a, y in Y.items()}
            if mexe: mexe(t, f)
            return s.pose(s.vive(f, t, dur, laco))
        s.fns[nome] = fn; s.g.anima(nome, dur, fn, False, passo); return F[-1][1]


# ------------------------------------------------------------------ passos
def pisa(lista, ini=None):
    """lista: [(pe, t0, t1, (x, y, z, vira), altura)]. Devolve mexe(t, f) que leva cada pe de um lugar ao outro e o deixa la"""
    P = {l: [np.zeros(4)] for l in "ED"}
    if ini: P = {l: [np.array(ini[l], float)] for l in "ED"}
    seg = {l: [] for l in "ED"}
    for l, t0, t1, d, h in lista: seg[l].append((t0, t1, P[l][-1], np.array(d, float), h)); P[l].append(np.array(d, float))
    def f_(t, f):
        for l in "ED":
            v, pit = P[l][0], 0.0
            for t0, t1, a, b, h in seg[l]:
                if t < t0 - 0.12: break
                k = (t - t0) / (t1 - t0); e = sua(k); v = a + (b - a) * e
                if k < 0: pit = 16 * sua(t, t0 - 0.12, t0)
                elif k < 1: v = v + np.array([0, 0, h * math.sin(PI * min(1, k * 1.05)) ** 0.9 + max(0.0, (b[2] - a[2])) * (sua(k * 1.7) - e), 0]); pit = 16 * (1 - sua(k, 0, 0.45)) - 9 * sua(k, 0.45, 0.9) * (1 - sua(k, 0.92, 1.0))
            f["p" + l] = np.array([*v, pit])
    f_.fim = {l: P[l][-1] for l in "ED"}; return f_


def em_volta(g, l, a):
    """onde fica o pe quando o corpo todo vira a graus no mesmo lugar"""
    c = np.array(g.J["pe_" + l][:2]); d = rz(a, c) - c; return (d[0], d[1], 0.0, a)


def andar_(a, T, S, alto=0.055, dentro=0.030, calc=15.0, ponta=30.0, sobe=0.016, lado=0.018, vira=5.0, tomba=2.6, braco=0.15, desce=0.010, base=None, contra=1.5, apoio=0.62):
    """ciclo de passos. T: segundos por ciclo; S: quanto o pe de apoio anda para tras. Velocidade = S / (apoio * T). Fase 0 = calcanhar esquerdo no chao"""
    b = base or {}; ma, mb = np.array(b.get("mE", a.base["mE"])), np.array(b.get("mD", a.base["mD"]))
    def pe(f, sx):
        f = f % 1.0
        if f < apoio: u = f / apoio; y = -S / 2 + S * u; pit = -calc * (1 - sua(u, 0, 0.16)) + ponta * sua(u, 0.58, 1.0) ** 1.35; z = 0.0
        else: u = (f - apoio) / (1 - apoio); m = S / apoio * (1 - apoio); y = (1 + 2 * u) * (1 - u) ** 2 * S / 2 + u * (1 - u) ** 2 * m - u * u * (3 - 2 * u) * S / 2 + u * u * (u - 1) * m; z = alto * math.sin(PI * u ** 0.8); pit = ponta * (1 - sua(u, 0.0, 0.55)) - calc * sua(u, 0.55, 1.0)
        return np.array([-sx * dentro, y, z, -sx * -3.0, pit])
    def mexe(t, f):
        k = t / T; c, s_ = math.cos(TAU * k), math.sin(TAU * (k - 0.06)); f["pE"], f["pD"] = pe(k, 1), pe(k + 0.5, -1); f["q"] = f["q"] + np.array([lado * s_, 0.0, -desce + sobe * math.cos(2 * TAU * (k - 0.31))]); f["gq"] = f["gq"] + np.array([-vira * c, 0, -tomba * s_]); f["tr"] = f["tr"] + np.array([vira * contra * c, 0, tomba * 1.1 * s_]); f["ca"] = f["ca"] + np.array([-vira * (contra - 1) * 0.8 * c, -0.4 * tomba * s_, 0.9 * math.cos(2 * TAU * (k - 0.02))]); q = braco * c
        f["mE"] = f["mE"] + np.array([-0.02 * max(0, -c), q + 0.055, 0.07 * braco / 0.15 * max(0, -c) ** 1.5 - 0.022]); f["mD"] = f["mD"] + np.array([0.02 * max(0, c), -q + 0.055, 0.07 * braco / 0.15 * max(0, c) ** 1.5 - 0.022])
    return mexe, S / (apoio * T)
