# -*- coding: utf-8 -*-
"""cri4_kit.py  Gerador das pessoas e criaturas da Fita 02 (Blender 5.0).

  g = Gente("cri_x", mix=1.0, alt=1.8, comp={...}, gross={...})     mix 0 = mulher, 1 = homem (mesma topologia)
  g.pele("d8c0a8"); g.mancha(...); g.pinta(...); g.olhos(...)       pintura por vértice
  g.tecido("camisa", regiao, mat, ...)                               roupa: sai do corpo, afrouxa e cai por simulação
  g.saia("saia", z0, z1, mat, ...)                                   pano solto a partir de um anel (saia, casacão, jaleco)
  g.peca(nome, v, f, mat, osso)                                      peça rígida presa a um osso
  g.anima("andar", 1.1, andar(...))                                  ciclo; o pé mais baixo encosta no chão
  g.exporta()

Eixos do Blender: frente do personagem = -Y, esquerda dele = +X, cima = +Z. No Godot vira frente +Z.
Materiais só com nome (andar.gd veste): "pele|rug|esc"  "cor|rug"  "uv|textura|metros|hex|rug|metal"  "uvn|..." (só o relevo da textura)  "liso|hex|rug|metal|brilho"
"""
import bpy, math, os, sys
import numpy as np
from mathutils import Vector, Matrix, Quaternion
from mathutils.bvhtree import BVHTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cri1_corpo as C1
from cri1_corpo import CJ, DEDOS, DEDOS_CJ, UNHAS_MAO, ARTELHOS, Tela, apagar, bvh, dados_base, fronteira, norma, objeto, so_ativo, suave01, subdividir, verts_cj, escalar_em, mover

MOD = C1.SAIDA
PREV = "C:/dm-work/f02/ajud/cri4"
os.makedirs(PREV, exist_ok=True)
PI, TAU = math.pi, 2 * math.pi


def lin(h):
    h = h.strip("#")
    c = np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


# ------------------------------------------------------------------ ruído
_perm = {}


def ruido(p, sem=0):
    if sem not in _perm:
        g = np.random.RandomState(sem); q = g.permutation(256); v = g.normal(size=(256, 3)); v /= np.linalg.norm(v, axis=1, keepdims=True)
        _perm[sem] = (np.concatenate([q, q, q]), v)
    q, G = _perm[sem]
    p = np.asarray(p, float); i = np.floor(p).astype(int); f = p - i; i &= 255
    u = f * f * f * (f * (f * 6 - 15) + 10); r = 0
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1):
                n = G[q[q[q[i[:, 0] + a] + i[:, 1] + b] + i[:, 2] + c] % 256]
                w = (u[:, 0] if a else 1 - u[:, 0]) * (u[:, 1] if b else 1 - u[:, 1]) * (u[:, 2] if c else 1 - u[:, 2])
                r = r + w * ((f - [a, b, c]) * n).sum(1)
    return r * 1.5


def fbm(p, sem=0, o=3): return sum(ruido(np.asarray(p) * 2 ** k, sem + k) * 0.5 ** k for k in range(o))


def mat(nome):
    m = bpy.data.materials.get(nome[:250])
    if m is None:
        m = bpy.data.materials.new(nome[:250]); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; p = nome.split("|")
        if p[0] in ("pele", "cor"):
            a = m.node_tree.nodes.new("ShaderNodeVertexColor"); a.layer_name = "Col"; m.node_tree.links.new(a.outputs["Color"], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = float(p[1])
        else:
            h = p[3] if p[0][:2] == "uv" else p[1]; b.inputs["Base Color"].default_value = (*lin(h[:6]), 1); b.inputs["Roughness"].default_value = float(p[4] if p[0][:2] == "uv" and len(p) > 4 else p[2] if p[0] == "liso" and len(p) > 2 else 0.8)
            if p[0] == "liso" and len(p) > 4 and float(p[4]) > 0: b.inputs["Emission Color"].default_value = (*lin(h[:6]), 1); b.inputs["Emission Strength"].default_value = float(p[4])
    return m


def tri_uv(v, f, m=1.0):
    """UV em caixa, em metros, por face"""
    uv = []
    for q in f:
        p = v[q]; n = np.abs(np.cross(p, np.roll(p, -1, 0)).sum(0)); k = int(np.argmax(n))
        a = p[:, [1, 2]] if k == 0 else p[:, [0, 2]] if k == 1 else p[:, [0, 1]]
        uv += (a / m).tolist()
    return np.array(uv)


# ------------------------------------------------------------------ malhas simples (v, f)
def loft(an, fecha=True, tampa=(False, False)):
    A = np.array(an, float); k, n, _ = A.shape; f = []
    for i in range(k - 1):
        for j in range(n if fecha else n - 1): f.append([i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j])
    if tampa[0]: f.append(list(range(n))[::-1])
    if tampa[1]: f.append([(k - 1) * n + j for j in range(n)])
    return A.reshape(-1, 3), f


def tubo(pts, r, n=10, sub=6, fecha=False, achata=1.0):
    P = np.array(pts, float)
    if sub:
        Q = []; m = len(P)
        for i in range(m if fecha else m - 1):
            a, b, c, d = (P[(i + k) % m] if fecha else P[min(max(i + k, 0), m - 1)] for k in (-1, 0, 1, 2))
            for t in np.linspace(0, 1, sub, endpoint=False): Q.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
        if not fecha: Q.append(P[-1])
        P = np.array(Q)
    k = len(P); R = np.full(k, r) if np.isscalar(r) else np.interp(np.linspace(0, 1, k), np.linspace(0, 1, len(r)), r)
    T = norma(np.roll(P, -1, 0) - np.roll(P, 1, 0)) if fecha else norma(np.gradient(P, axis=0))
    u = np.cross(T[0], [0, 0, 1.0]); u = np.array([1.0, 0, 0]) if np.linalg.norm(u) < 1e-3 else u / np.linalg.norm(u); an = []
    for i in range(k):
        u = norma(u - (u @ T[i]) * T[i]); w = np.cross(T[i], u)
        a = np.arange(n) * TAU / n; an.append(P[i] + R[i] * (np.cos(a)[:, None] * u + achata * np.sin(a)[:, None] * w))
    if fecha: an.append(an[0])
    return loft(an, True, (not fecha, not fecha))


def esfera(c, r, n=20, m=12):
    c, r = np.array(c, float), np.array(r, float) * np.ones(3)
    an = [[c + r * [math.sin(t) * math.cos(a), math.sin(t) * math.sin(a), -math.cos(t)] for a in np.arange(n) * TAU / n] for t in np.linspace(0.02, PI - 0.02, m)]
    return loft(an, True, (True, True))


def torno(perfil, c=(0, 0, 0), n=32):
    return loft([[np.array(c) + [r * math.cos(a), r * math.sin(a), z] for a in np.arange(n) * TAU / n] for r, z in perfil], True, (perfil[0][0] > 1e-4, perfil[-1][0] > 1e-4))


def caixa(c, m, giro=None):
    c, m = np.array(c, float), np.array(m, float) / 2; b = 0.12 * m.min()
    v = np.array([[sx * (m[0] - (b if e != 0 else 0)), sy * (m[1] - (b if e != 1 else 0)), sz * (m[2] - (b if e != 2 else 0))] for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1) for e in range(3)])
    import bmesh
    bm = bmesh.new(); [bm.verts.new(p) for p in v]; bmesh.ops.convex_hull(bm, input=bm.verts); bm.verts.index_update()
    V = np.array([p.co for p in bm.verts]); F = [[p.index for p in q.verts] for q in bm.faces]; bm.free()
    if giro is not None: V = V @ np.array(giro).T
    return V + c, F


def une(*ps):
    v, f, d = [], [], 0
    for a, b in ps: v.append(np.asarray(a)); f += [[i + d for i in q] for q in b]; d += len(a)
    return np.concatenate(v), f


def rot(eixo, g): return Quaternion(Vector(eixo), math.radians(g))


def girar(p, eixo, g, c=(0, 0, 0)):
    R = np.array(rot(eixo, g).to_matrix()); return (np.asarray(p[0]) - c) @ R.T + c, p[1]


def pesos_mix(d, mix):
    """pesos dos dois corpos extremos, interpolados (a difusão do Blender falha em algumas misturas; a topologia é a mesma)"""
    def extremo(homem):
        V = d["m_v"] if homem else d["f_v"]; V = V - [0, 0, V[:, 2].min()]
        n, P = C1.pesos_automaticos(V, d["faces"], C1.juntas_base(V), C1.lista_ossos(), chave="c4_100" if homem else "c4_000"); assert (P.sum(1) > 0.5).all(), "corpo sem peso"; return n, P
    if mix in (0, 1): return extremo(mix == 1)
    n, a = extremo(True); _, b = extremo(False); return n, a * mix + b * (1 - mix)


# ================================================================== a pessoa
class Gente:
    def __init__(s, nome, mix=1.0, alt=1.75, comp=None, gross=None, ombro=1.0, quadril=1.0, sem=1):
        C1.cena_nova(); s.nome = nome; d = dados_base(); s.d = d; s.f = d["faces"]; s.sem = sem
        V = d["m_v"] * mix + d["f_v"] * (1 - mix); z0 = V[:, 2].min(); V = V - [0, 0, z0]
        J = C1.juntas_base(V); s.ossos = C1.lista_ossos()
        s.nomes, P = pesos_mix(d, mix); s.P = P; s.ix = {n: i for i, n in enumerate(s.nomes)}
        N = C1.alvo_juntas(J, comp or {}, ombro, quadril); V1 = C1.proporcionar(V, P, s.nomes, s.ossos, J, N, gross or {}); k = alt / V1[:, 2].max()
        s.v = V1 * k; s.J = {n: np.asarray(p) * k for n, p in N.items()}
        s.olho = {}
        for l in "ED":
            o = d["m_olho_" + l] * mix + d["f_olho_" + l] * (1 - mix); q = np.zeros((1, len(s.nomes))); q[0, s.ix["cabeca"]] = 1
            c = C1.proporcionar((o[:3] - [0, 0, z0])[None], q, s.nomes, s.ossos, J, N, gross or {})[0] * k; s.olho[l] = (c, o[3] * k)
        s.k = k; s.T = Tela(s.v, s.f); s.cor = np.tile(lin("c8a890"), (len(s.v), 1)); s.alt = alt
        s.tirar = np.zeros(len(s.f), bool); s.partes = []; s.panos = []; s.mpele = "pele|0.55|7"; s.extras = []; s.pend = []
        s.fc = np.array([s.v[q].mean(0) for q in s.f])

    # ---- forma
    def cj(s, *n): return verts_cj(*[CJ[x] for x in n])

    def alisa(s, idx, n=20, k=0.5, faixa=0.03):
        """alisa a região (com borda suave)"""
        m = np.zeros(len(s.v)); m[idx] = 1; m = s.T.alisar(m, 3, 0.6); s.v = s.T.alisar(s.v, n, k, m); return s

    def move(s, c, raio, delta, espelha=True): s.v = mover(s.v, c, raio, delta, espelha); return s
    def escala(s, c, raio, e, espelha=True): s.v = escalar_em(s.v, c, raio, e, espelha); return s

    def boca(s):
        i = s.cj("boca_cima", "boca_baixo"); return s.v[i].mean(0), s.v[i][:, 0].max()

    # ---- pintura
    def pele(s, h, rug=0.55, esc=7): s.cor[:] = lin(h); s.mpele = "pele|%g|%g" % (rug, esc); return s

    def mistura(s, w, h):
        w = np.clip(w, 0, 1)[:, None]; s.cor = s.cor * (1 - w) + lin(h) * w; return s

    def pinta(s, c, raio, h, forca=1.0, espelha=False):
        w = 0
        for e in ((1, -1) if espelha else (1,)):
            q = np.linalg.norm((s.v - np.array(c) * [e, 1, 1]) / (np.array(raio) * np.ones(3)), axis=1); w = np.maximum(w, np.where(q < 1, (1 - q ** 2) ** 1.5, 0))
        return s.mistura(w * forca, h)

    def pinta_cj(s, nomes, h, forca=1.0, alisa=1):
        m = np.zeros(len(s.v)); m[verts_cj(*[CJ[x] if isinstance(x, str) else x for x in nomes])] = 1; return s.mistura(s.T.alisar(m, alisa, 0.5) * forca if alisa else m * forca, h)

    def mancha(s, h, esc=6.0, forca=0.5, corte=0.1, sem=0, filtro=None):
        w = np.clip((fbm(s.v * esc + 31.7, s.sem * 10 + sem) - corte) * 2.2, 0, 1) * forca
        return s.mistura(w if filtro is None else w * filtro(s.v), h)

    def rosto_vivo(s, frio=0.0):
        """olheira, lábio, nariz e juntas"""
        for l in "ED": c, r = s.olho[l]; s.pinta(c + [0, -r, -0.004], (0.026, 0.03, 0.022), "5a3a40", 0.45 + 0.35 * frio)
        s.pinta_cj(["boca_cima", "boca_baixo"], "a05a55" if frio < 0.5 else "6a5560", 0.65, 1)
        for l in "ED":
            s.pinta_cj(list(UNHAS_MAO[l]), "c8a49a" if frio < 0.5 else "8a8a9a", 0.6, 0)
            for d in DEDOS: s.pinta(s.J[d + "2_" + l], 0.016, "a86a5c" if frio < 0.5 else "77707c", 0.35)
        return s

    def olhos(s, branco="e8e2d6", iris="4a3626", pupila="0a0806", r_iris=0.5, r_pup=0.24, olhar=(0, 0), esc=1.0, brilho=0.0, rug=0.12):
        """globos oculares; com brilho > 0 o olho inteiro acende"""
        for l in "ED":
            c, r = s.olho[l]; r = r * esc; v, f = esfera((0, 0, 0), r, 24, 16)
            v = v[:, [0, 2, 1]] * [1, -1, 1]      # polo na frente (-Y)
            v, f = v[:, :], f
            v = np.asarray(v); R = np.array((rot((0, 0, 1), olhar[0]) @ rot((1, 0, 0), -olhar[1])).to_matrix()); v = v @ R.T
            fr = -(v @ R[:, 1]) / r; a = np.arccos(np.clip(fr, -1, 1)); cr = np.tile(lin(branco), (len(v), 1)); cr[a < r_iris] = lin(iris); cr[a < r_pup] = lin(pupila)
            s.partes.append(dict(nome="olho_" + l, v=v + c, f=f, mat=("liso|%s|0.3|0|%g" % (branco, brilho)) if brilho else "pele|%g|1" % rug, P=s._rigido("cabeca", len(v)), cor=cr))
        return s

    def _rigido(s, osso, n): p = np.zeros((n, len(s.nomes))); p[:, s.ix[osso]] = 1; return p

    # ---- peças
    def peca(s, nome, vf, m, osso="cabeca", cor=None, P=None):
        v, f = np.asarray(vf[0], float), vf[1]
        s.partes.append(dict(nome=nome, v=v, f=f, mat=m, P=P if P is not None else (s._rigido(osso, len(v)) if osso else s.pesos_de(v)), cor=None if cor is None else (np.tile(lin(cor), (len(v), 1)) if isinstance(cor, str) else cor))); return s

    def pesos_de(s, v, exclui=()):
        """peso de um ponto qualquer = peso da pele mais próxima"""
        if not hasattr(s, "_bv") or s._bv_v is not s.v: s._bv, s._bv_v = bvh(s.v, s.f), s.v
        P = np.zeros((len(v), len(s.nomes)))
        for i, p in enumerate(v):
            co, _, fi, _ = s._bv.find_nearest(Vector(p)); q = s.f[fi]; w = 1 / (np.linalg.norm(s.v[q] - np.array(co), axis=1) + 1e-5); P[i] = (s.P[q] * w[:, None]).sum(0) / w.sum()
        return P

    def raio_frente(s, x, z, y0=-1.0):
        if not hasattr(s, "_bv") or s._bv_v is not s.v: s._bv, s._bv_v = bvh(s.v, s.f), s.v
        h = s._bv.ray_cast(Vector((x, y0, z)), Vector((0, 1, 0))); return None if h[0] is None else (np.array(h[0]), np.array(h[1]))

    # ---- roupa
    def _faces(s, pred):
        ok = pred(s.v); return np.array([all(ok[i] for i in q) for q in s.f])

    def reg(s, *nomes):
        m = np.zeros(len(s.v), bool); m[s.cj(*nomes)] = True; return m

    def ao_longo(s, osso, ponta, v=None):
        """posição 0..1 de cada vértice ao longo do osso (junta osso -> junta ponta)"""
        a, b = s.J[osso], s.J[ponta]; e = b - a; return (((s.v if v is None else v) - a) @ e) / (e @ e)

    def tecido(s, nome, sel, m, folga=0.016, alisa=14, sub=1, quadros=36, pino=None, rigidez=14, dobra=0.7, massa=0.22, esp=0.0045, dec=5200, rugas=0.004, encolhe=0.0, tapa=0.030, cor=None, estica=None):
        """sel: máscara de faces do corpo. pino: função(v) -> 0..1 (1 = preso). estica: função(v, braço) -> v (ver caimento)"""
        fs = [s.f[i] for i in np.flatnonzero(sel)]; us = np.unique(np.concatenate(fs)); mp = -np.ones(len(s.v), int); mp[us] = np.arange(len(us))
        v, f = s.v[us].copy(), [[int(mp[i]) for i in q] for q in fs]; T = Tela(v, f); borda = [i for l in T.bordas() for i in l]; livre = np.ones(len(v)); livre[borda] = 0; br = s.braco()[us]
        v = s._barra_lisa(T, v, 26 if alisa else 12); db = T.dist_borda(borda, 0.2); solto = suave01(db, 0.0, 0.05)
        v = T.alisar(v, alisa, 0.5, livre * (0.25 + 0.75 * solto)); n = T.alisar(T.normais(v), 6, 0.5); v = v + norma(n) * (folga * (0.72 + 0.28 * solto))[:, None]
        v = v + norma(n) * (rugas * fbm(v * [9, 9, 16], s.sem + len(s.panos)))[:, None]
        if estica is not None: v = estica(v, br); v = T.alisar(v, 2, 0.5, livre)
        for _ in range(sub):
            v, f, a, _ = subdividir(v, f, [br[:, None]]); br = a[0][:, 0]; T = Tela(v, f); l2 = np.ones(len(v)); l2[[i for l in T.bordas() for i in l]] = 0; v = T.alisar(v, 1, 0.5, l2)
        if quadros: v = s._cai(v, f, quadros, pino, rigidez, dobra, massa, encolhe)
        s.panos.append((v, f, br > 0.3)); s.tirar |= s._tapadas(sel, tapa); s._pano(nome, v, f, m, esp, dec, None, cor); return s

    def _barra_lisa(s, T, v, n=26):
        """tira o serrilhado das bordas (a seleção segue os quadrados do corpo) e devolve a borda para cima da pele"""
        v = v.copy(); fixo = np.zeros(len(v), bool)
        for l in T.bordas():
            l = np.array(l); q = v[l]
            for _ in range(n): q = q * 0.5 + (np.roll(q, 1, 0) + np.roll(q, -1, 0)) * 0.25
            v[l] = q; fixo[l] = True
        s.pesos_de(v[:1]); u = np.where(fixo)[0]
        for i in u: v[i] = np.array(s._bv.find_nearest(Vector(v[i]))[0])
        d = T.dist_borda(u, 0.2); m = np.where(fixo, 0.0, np.clip(1.2 - d / 0.05, 0, 1)); return T.alisar(v, 8, 0.5, m)

    def _tapadas(s, sel, tapa):
        """faces do corpo que a roupa cobre (menos uma faixa na barra) saem da malha"""
        fs = [s.f[i] for i in np.flatnonzero(sel)]; T = Tela(s.v, fs); b = [i for l in T.bordas() for i in l]; d = T.dist_borda(b, 0.3); r = np.zeros(len(s.f), bool)
        for i in np.flatnonzero(sel): r[i] = min(d[j] for j in s.f[i]) > tapa
        return r

    def _cai(s, v, f, quadros, pino, rigidez, dobra, massa, encolhe, sem_bracos=False):
        sc = bpy.context.scene; sc.frame_start = 1; sc.frame_end = quadros + 1; sc.frame_set(1); obs = []; ps = [(s.v, s.f)] + s.panos
        if sem_bracos:      # o corpo está de braços abertos em repouso: mão, dedo e manga não podem segurar a saia
            b = s.braco() > 0.25; ps = [(s.v, [q for q in s.f if not any(b[i] for i in q)])] + [(a, [q for q in c if not any(e[i] for i in q)]) for a, c, e in s.panos]
        for cv, cf, *_ in ps:
            o = objeto("col", cv, cf); md = o.modifiers.new("c", "COLLISION"); o.collision.thickness_outer = 0.004; o.collision.cloth_friction = 12; o.collision.damping = 0.8; obs.append(o)
        o = objeto("pano", v, f); obs.append(o); md = o.modifiers.new("p", "CLOTH"); q = md.settings
        q.quality = 9; q.mass = massa; q.tension_stiffness = q.compression_stiffness = rigidez; q.shear_stiffness = rigidez * 0.4; q.bending_stiffness = dobra; q.air_damping = 1.5; q.tension_damping = q.compression_damping = 6; q.shrink_min = encolhe
        md.collision_settings.use_collision = True; md.collision_settings.distance_min = 0.004; md.collision_settings.collision_quality = 4; md.collision_settings.use_self_collision = False
        if pino is not None:
            w = np.clip(pino(v), 0, 1); vg = o.vertex_groups.new(name="pino")
            for i in np.flatnonzero(w > 0.001): vg.add([int(i)], float(w[i]), "REPLACE")
            q.vertex_group_mass = "pino"; q.pin_stiffness = 1.0
        for k in range(1, quadros + 2): sc.frame_set(k)
        me = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); r = C1.ler_co(me).copy(); sc.frame_set(1); apagar(*obs)
        if not np.isfinite(r).all() or np.abs(r - v).max() > 0.7: print("[cri4] AVISO: pano explodiu, fica sem simular"); return v
        return r

    def _pano(s, nome, v, f, m, esp, dec, P, cor=None):
        o = objeto(nome, v, f)
        if dec and sum(len(q) - 2 for q in f) > dec: md = o.modifiers.new("d", "DECIMATE"); md.ratio = dec / sum(len(q) - 2 for q in f)
        md = o.modifiers.new("e", "SOLIDIFY"); md.thickness = esp; md.offset = -1.0; md.use_rim = True; md.use_quality_normals = True; C1.aplicar_mods(o)
        v2 = C1.ler_co(o.data); f2 = C1.lista_faces(*C1.ler_faces(o.data)); apagar(o)
        s.partes.append(dict(nome=nome, v=v2, f=f2, mat=m, P=s.pesos_de(v2) if P is None else P(v2), cor=None if cor is None else np.tile(lin(cor), (len(v2), 1))))

    def braco(s):
        """quanto cada vértice é braço, mão ou dedo (0..1), pelos pesos"""
        if not hasattr(s, "_pb"): s._pb = s.P[:, [i for n, i in s.ix.items() if n.startswith(("braco", "antebraco", "mao_") + tuple(DEDOS))]].sum(1)
        return s._pb

    def anel(s, z, folga, n=72, cy=None):
        """contorno convexo do corpo (sem os braços) na altura z"""
        m = (np.abs(s.v[:, 2] - z) < 0.022) & (s.braco() < 0.3); p = s.v[m][:, :2]; c = np.array([0.0, (p[:, 1].min() + p[:, 1].max()) / 2 if cy is None else cy])
        a = np.arange(n) * TAU / n; d = np.stack([np.cos(a), np.sin(a)], 1); r = ((p - c) @ d.T).max(0)      # função de apoio do casco
        q = np.stack([(r[(np.arange(n) + k) % n]) / math.cos(TAU * k / n) for k in range(-n // 6, n // 6 + 1)]).min(0); return c, d, q + folga

    def _engrossa(s, v, juntas, r0, r1, w):
        """afasta os pontos do eixo (polilinha de 3 juntas) até um raio mínimo: manga e perna de calça com caimento"""
        A = [np.asarray(s.J[x]) for x in juntas]; L = [np.linalg.norm(A[1] - A[0]), np.linalg.norm(A[2] - A[1])]; md = np.full(len(v), 9.0); q = v.copy(); T = np.zeros(len(v))
        for i in (0, 1):
            e = A[i + 1] - A[i]; t = np.clip((v - A[i]) @ e / (e @ e), 0, 1); c = A[i] + t[:, None] * e; d = np.linalg.norm(v - c, axis=1); k = d < md; md = np.where(k, d, md); q[k] = c[k]; T = np.where(k, (sum(L[:i]) + t * L[i]) / sum(L), T)
        k = 1 + (np.maximum((r0 + (r1 - r0) * T) / np.maximum(md, 1e-4), 1) - 1) * w * suave01(T, 0.05, 0.25); return q + (v - q) * k[:, None]

    def caimento(s, z0=None, z1=None, folga=0.0, reto=0.997, manga=None, perna=None, forca=1.0):
        """para o `estica` do tecido: cai reto do ponto mais largo em vez de colar no corpo. manga, perna = (raio em cima, raio na barra)"""
        n = 48; cy = float(s.J["coluna2"][1]); zv = s.J["coxa_E"][2] - 0.10 * s.k
        if z0 is not None:
            zs = np.linspace(z0, max(z1, zv + 0.02), 36); R = [s.anel(z, folga, n, cy)[2] for z in zs]
            for i in range(1, 36): R[i] = np.maximum(R[i], R[i - 1] * reto)
            R = np.array(R)

        def f(v, br):
            v = v.copy()
            if z0 is not None:
                a = (np.arctan2(v[:, 1] - cy, v[:, 0]) % TAU) / TAU * n; i0 = np.floor(a).astype(int) % n; fr = a - np.floor(a); zi = np.interp(-v[:, 2], -zs, np.arange(36.0)); k0 = np.floor(zi).astype(int); k1 = np.minimum(k0 + 1, 35); fz = zi - k0
                raio = lambda k: R[k, i0] * (1 - fr) + R[k, (i0 + 1) % n] * fr
                e = np.maximum((raio(k0) * (1 - fz) + raio(k1) * fz) / np.maximum(np.hypot(v[:, 0], v[:, 1] - cy), 1e-4), 1.0); w = forca * (1 - np.clip(br * 3, 0, 1)) * suave01(-v[:, 2], -z0, -z0 + 0.06); e = 1 + (e - 1) * w; v[:, 0] *= e; v[:, 1] = cy + (v[:, 1] - cy) * e
            for l, sx in (("E", 1), ("D", -1)):
                if manga: v = s._engrossa(v, ("braco_" + l, "antebraco_" + l, "mao_" + l), manga[0], manga[1], np.clip(br * 2 - 0.4, 0, 1) * (v[:, 0] * sx > 0))
                if perna: v = s._engrossa(v, ("coxa_" + l, "canela_" + l, "pe_" + l), perna[0], perna[1], (br < 0.3) * (v[:, 0] * sx > 0) * suave01(-v[:, 2], -zv - 0.03, -zv + 0.05)); m = (v[:, 2] < zv) & (v[:, 0] * sx > 0) & (br < 0.3) if perna else None
                if perna: v[m, 0] = np.where(v[m, 0] * sx < 0.006, 0.006 * sx, v[m, 0])
            return v
        return f

    def saia(s, nome, z0, z1, m, folga=0.012, roda=1.5, dobras=0, amp=0.02, n=120, k=26, quadros=46, rigidez=10, dobra=0.35, massa=0.25, esp=0.004, dec=6000, abre=None, cor=None, segue=0.9, cresce=None, onda=None, tapa=True, preso=0.05):
        """pano solto do anel z0 até z1. roda = quanto a barra é mais larga; abre = (ângulo do vão em graus, largura) para casaco"""
        c0, d, r0 = s.anel(z0, folga, n); zs = np.linspace(z0, z1, k); an = []; rm = r0.copy()
        for i, z in enumerate(zs):
            t = i / (k - 1); c, _, r = s.anel(max(z, 0.10), folga, n); rm = np.maximum(rm, r) if z > s.J["coxa_E"][2] - 0.12 else np.maximum(rm * 0.998, r * 0.9)
            R = rm * (1 + (roda - 1) * t ** 1.1); a = np.arange(n) * TAU / n
            R = R + (amp * t ** 0.8 * np.sin(a * dobras) if dobras else 0) + 0.006 * t * ruido(np.stack([np.cos(a) * 3, np.sin(a) * 3, a * 0 + z * 5], 1), s.sem)
            if onda is not None: R = R + onda(a, t)
            an.append(np.column_stack([c[0] + d[:, 0] * R, c[1] + d[:, 1] * R, np.full(n, z)]))
        v, f = loft(an); 
        if abre is not None:
            ab = (np.degrees(np.arctan2(v[:, 1], v[:, 0])) + 360) % 360; g = np.abs((ab - abre[0] + 180) % 360 - 180) < abre[1]; f = [q for q in f if not all(g[i] for i in q)]
            us = np.unique(np.concatenate(f)); mp = -np.ones(len(v), int); mp[us] = np.arange(len(us)); v = v[us]; f = [[int(mp[i]) for i in q] for q in f]
        f = [q[::-1] for q in f]
        if quadros: v = s._cai(v, f, quadros, lambda q: suave01(q[:, 2], z0 - preso - 0.02, z0 - preso * 0.3), rigidez, dobra, massa, 0.0, True)
        s.panos.append((v, f, np.zeros(len(v), bool))); zc, zj = s.J["coxa_E"][2], s.J["canela_E"][2]

        def P(q):
            h = suave01(-q[:, 2], -zc - 0.02, -zj) * segue; e = suave01(q[:, 0], -0.10, 0.10); p = np.zeros((len(q), len(s.nomes))); p[:, s.ix["quadril"]] = 1 - h; p[:, s.ix["coxa_E"]] = h * e; p[:, s.ix["coxa_D"]] = h * (1 - e)
            u = suave01(q[:, 2], s.J["coluna1"][2] - 0.02, s.J["coluna2"][2])[:, None]; w = np.zeros_like(p); w[:, s.ix["coluna1"]] = 1; return p * (1 - u) + w * u
        s._pano(nome, v, f, m, esp, dec, P, cor); return s

    def cabelo(s, nome, m, pred, off=0.012, fios=0.004, esc=(60, 60, 6), alisa=5, dec=3600, cor=None):
        """touca de base a partir do couro cabeludo; nunca afunda na cabeça e tira a pele de baixo"""
        sel = s._faces(lambda v: pred(v) & s.reg("cabeca")); fs = [s.f[i] for i in np.flatnonzero(sel)]; us = np.unique(np.concatenate(fs)); mp = -np.ones(len(s.v), int); mp[us] = np.arange(len(us)); v, f = s.v[us].copy(), [[int(mp[i]) for i in q] for q in fs]
        T = Tela(v, f); b = [i for l in T.bordas() for i in l]; livre = np.ones(len(v)); livre[b] = 0; v = s._barra_lisa(T, v, 10); t = suave01(T.dist_borda(b, 0.2), 0.0, 0.022); v = T.alisar(v, alisa, 0.5, livre * (0.2 + 0.8 * t)); n = norma(T.alisar(T.normais(v), 3)); v = v + n * (off * (0.25 + 0.75 * t))[:, None]
        v, f, a, _ = subdividir(v, f, [n]); T = Tela(v, f); l2 = np.ones(len(v)); l2[[i for l in T.bordas() for i in l]] = 0; v = T.alisar(v, 1, 0.5, l2); n = norma(a[0]); v = v + n * (fios * ruido(v * np.array(esc), s.sem + 3))[:, None]
        for i in range(len(v)):
            co, no, _, _ = s._bv.find_nearest(Vector(v[i])); co, no = np.array(co), np.array(no); d = (v[i] - co) @ no
            if d < off * 0.6: v[i] = co + no * off * 0.6
        s.tirar |= s._tapadas(sel, 0.014); s._pano(nome, v, f, m, 0.005, dec, lambda q: s._rigido("cabeca", len(q)), cor); return s

    def penteado(s, cor, nasc, campo, n=300, comp=0.10, larg=0.011, alto=(0.003, 0.010), passo=0.012, onda=0.0, solto=False, nome="cabelo_fios", sem=1, esp=0.35, rug=0.5, varia=0.30, regs=("cabeca",), ponta=0.15, peso=0.45):
        """cabelo em mechas (fitas). nasc(v): onde nasce; campo(p, normal, t, rnd): para onde vai; solto: desgruda da cabeça e cai nos ombros"""
        g = np.random.default_rng(sem); s.pesos_de(s.v[:1]); na = nasc(s.v) & s.reg(*regs); fs = [q for q in s.f if all(na[i] for i in q)]; ar = np.array([np.linalg.norm(np.cross(s.v[q[2]] - s.v[q[0]], s.v[q[-1]] - s.v[q[1]])) for q in fs]); ar /= ar.sum(); esc_ = g.choice(len(fs), n, p=ar); base = lin(cor); V, F, C = [], [], []
        for k in range(n):
            q = fs[esc_[k]]; w = g.dirichlet(np.ones(len(q))); p = (s.v[q] * w[:, None]).sum(0); h = g.uniform(*alto); L = (comp(p) if callable(comp) else comp) * g.uniform(0.75, 1.15); m = max(4, int(round(L / passo))); d = None; Q, N = [], []; rn = g.normal(size=3); fz = g.uniform(0, TAU); longe = 0.0
            for i in range(m + 1):
                t = i / m; co, no, _, _ = s._bv.find_nearest(Vector(p)); co, no = np.array(co), np.array(no); fora = (p - co) @ no; enc = fora < h + 0.012; longe = max(longe, np.linalg.norm(p - co) if p[2] > s.J["cabeca"][2] else 0.0); a = np.array(campo(p, no, t, rn), float)
                if not solto or (enc and t < 0.9): a = a - no * min(0.0, a @ no) if solto else a - no * (a @ no)
                if solto and enc is False and p[2] > co[2] - 0.02: a = a - no * min(1.2, (fora - h) * 22)
                d = norma(a + 1e-9) if d is None else norma(d * (1 - peso) + norma(a + 1e-9) * peso); alvo = h * min(1.0, 0.25 + t / 0.18) * (1.0 if solto else 1 - 0.55 * max(0, t - 0.7) / 0.3)
                if (not solto) or fora < alvo: p = co + no * alvo
                Q.append(p.copy()); N.append(no if enc else norma(N[-1] * 0.8 + no * 0.2)); p = p + d * (L / m)
            Q, N = np.array(Q), np.array(N)
            if solto and longe > 0.040: continue      # mecha que escapou no ar
            T_ = norma(np.gradient(Q, axis=0)); B = norma(np.cross(T_, N)); N = np.cross(B, T_); t = np.linspace(0, 1, m + 1)
            if onda: Q = Q + (B * np.sin(t * L * 30 + fz)[:, None] + N * (0.5 + 0.5 * np.cos(t * L * 30 + fz))[:, None]) * (onda * suave01(t, 0.15, 0.8))[:, None]
            lg = larg * g.uniform(0.7, 1.25) * np.interp(t, [0, 0.2, 0.6, 1], [0.7, 1, 0.9, ponta]); e = lg * esp; sec = np.stack([Q - B * lg[:, None] - N * (0.25 * e)[:, None], Q - B * (lg * 0.42)[:, None] + N * e[:, None], Q + B * (lg * 0.42)[:, None] + N * e[:, None], Q + B * lg[:, None] - N * (0.25 * e)[:, None]], 1)
            i0 = sum(len(x) for x in V); V.append(sec.reshape(-1, 3)); F += [[i0 + a * 4 + j, i0 + a * 4 + j + 1, i0 + (a + 1) * 4 + j + 1, i0 + (a + 1) * 4 + j][::-1] for a in range(m) for j in range(3)]; tom = base * (1 + varia * g.uniform(-1, 1)); C.append((tom[None, None] * np.array([0.42, 1.0, 1.0, 0.42])[None, :, None] * np.interp(t, [0, 0.25, 1], [0.6, 1, 1.12])[:, None, None]).reshape(-1, 3))
        v = np.concatenate(V); P = s._rigido("cabeca", len(v))
        if solto: zt = s.J["pescoco"][2]; h = suave01(-v[:, 2], -zt - 0.02, -zt + 0.16)[:, None]; P = P * (1 - h); P[:, s.ix["peito"]] += h[:, 0]
        s.partes.append(dict(nome=nome, v=v, f=F, mat="cor|%g|0" % rug, P=P, cor=np.clip(np.concatenate(C), 0, 1))); return s

    def orelha_ponta(s, comp=0.034):
        """orelha pontuda, como a da Oribela"""
        q = s.v[s.cj("orelha_E")]; t = q[np.argmax(q[:, 2])]; s.move(t, (0.030, 0.034, 0.030), np.array([0.40, 0.55, 0.85]) * comp); s.move(t + np.array([0.40, 0.55, 0.85]) * comp * 0.8, (0.016, 0.018, 0.018), np.array([0.45, 0.6, 0.7]) * comp * 0.7); return s

    def mechas(s, m, linhas, nome="mechas", sem=1, dec=9000):
        """mechas soltas. linhas: [(ponto do couro cabeludo, comprimento, raio, direção de saída, onda, para onde pende)]. Caem encostando na cabeça e nos ombros."""
        g = np.random.default_rng(sem); s.pesos_de(s.v[:1]); ps = []
        for a, L, r, d, onda, puxa in linhas:
            n = max(8, int(L / 0.03)); p = np.array(a, float); d = norma(np.array(d, float)); Q = [p.copy()]; passo_ = L / n; fz = g.uniform(0, TAU); lado = norma(np.cross(d, [0, 0, 1.0]) + 1e-4)
            for i in range(n):
                t = i / n; d = norma(d * 0.80 + np.array([puxa[0], puxa[1], -1.0]) * 0.24); q = Q[-1] + d * passo_; co, no, _, di = s._bv.find_nearest(Vector(q)); co, no = np.array(co), np.array(no); alto = r * 0.9 + 0.006
                if (q - co) @ no < alto: q = co + no * alto
                Q.append(q)
            Q = np.array(Q); t = np.linspace(0, 1, len(Q)); Q += (lado[None] * np.sin(t * L * 26 + fz)[:, None] + np.array([0, 1, 0])[None] * np.cos(t * L * 22 + fz)[:, None] * 0.7) * (onda * t ** 0.7)[:, None]
            ps.append(tubo(Q, [r * 0.55, r, r, r * 0.85, r * 0.6, r * 0.12], 7, 2, achata=0.55))
        v, f = une(*ps); zt = s.J["pescoco"][2]
        pp = s._rigido("cabeca", len(v)); k = suave01(-v[:, 2], -zt - 0.02, -zt + 0.16)[:, None]; pp = pp * (1 - k); pp[:, s.ix["peito"]] += k[:, 0]; s.partes.append(dict(nome=nome, v=v, f=f, mat=m, P=pp, cor=None)); return s

    def frente(s, xm, z0, z1, nx=61, nz=81, fecha=3, suave=5, roupa=False):
        """mapa do que se vê de frente, sem buracos (boca, narina): devolve f(x, z) -> (ponto, normal)"""
        xs, zs = np.linspace(-xm, xm, nx), np.linspace(z0, z1, nz); Y = np.full((nx, nz), np.nan); r_ = s.raio_roupa if roupa else s.raio_frente
        for i, x in enumerate(xs):
            for j, z in enumerate(zs):
                h = r_(x, z)
                if h is not None: Y[i, j] = h[0][1]
        viz = lambda A: np.stack([np.pad(A, 1, mode="edge")[1 + a:nx + 1 + a, 1 + b:nz + 1 + b] for a, b in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1))])
        while np.isnan(Y).any() and not np.isnan(Y).all(): Y = np.where(np.isnan(Y), np.nanmax(np.where(np.isnan(viz(Y)), -9, viz(Y)), 0), Y); Y = np.where(Y < -8, np.nan, Y)
        for _ in range(fecha): Y = viz(Y).min(0)
        for _ in range(suave): Y = viz(Y).mean(0)
        dx, dz = xs[1] - xs[0], zs[1] - zs[0]; gx, gz = np.gradient(Y, dx, dz)

        def f(x, z):
            a, b = np.clip((x - xs[0]) / dx, 0, nx - 1.001), np.clip((z - zs[0]) / dz, 0, nz - 1.001); i, j = int(a), int(b); u, w = a - i, b - j; bl = lambda A: A[i, j] * (1 - u) * (1 - w) + A[i + 1, j] * u * (1 - w) + A[i, j + 1] * (1 - u) * w + A[i + 1, j + 1] * u * w
            return np.array([x, bl(Y), z]), norma(np.array([bl(gx), -1.0, bl(gz)]))
        return f

    def raio_roupa(s, x, z, de=(0, -1, 0)):
        """primeiro ponto atingido na roupa ou na pele. de = de onde vem o olhar"""
        if not hasattr(s, "_bvp"): s._bvp = {}
        o = Vector((x, -1.0, z)) if de[1] else Vector((x, z, 3.0)); d = Vector((0, 1, 0)) if de[1] < 0 else Vector((0, 0, -1)); m = None; s.pesos_de(s.v[:1])
        for i in range(len(s.panos) + 1):
            if i and i not in s._bvp: s._bvp[i] = bvh(s.panos[i - 1][0], s.panos[i - 1][1])
            h = (s._bv if i == 0 else s._bvp[i]).ray_cast(o, d)
            if h[0] is not None and (m is None or h[3] < m[2]): n = np.array(h[1]); m = (np.array(h[0]), n * (-1 if n @ np.array(d) > 0 else 1), h[3])
        return None if m is None else m[:2]

    def placa(s, f, c, r, m=None, nome="placa_rosto", sobe=0.0012, n=40, k=10):
        """tampa elíptica que segue a superfície f e mergulha na pele na borda, com a cor da pele de lá"""
        an = []
        for t in np.linspace(0.02, 1, k):
            a_ = []
            for a in np.arange(n) * TAU / n: q, no = f(c[0] + r[0] * t * math.cos(a), c[1] + r[1] * t * math.sin(a)); a_.append(q + no * (sobe if t < 0.8 else sobe - (t - 0.8) / 0.2 * 0.004))
            an.append(a_)
        v, fs = loft(an, True, (True, False)); s.pesos_de(s.v[:1]); cr = np.array([s.cor[s.f[s._bv.find_nearest(Vector(q))[2]][0]] for q in v]); cr = Tela(v, fs).alisar(cr, 12, 0.6); s.partes.append(dict(nome=nome, v=v, f=[q[::-1] for q in fs], mat=m or s.mpele, P=s._rigido("cabeca", len(v)), cor=cr)); return s

    def risco(s, pts, raio, m, nome="risco", sobe=0.001, osso=None, f=None, achata=0.35, n=5, fino=0.004):
        """linha colada na superfície: pts (x, z) vistos de frente, refeitos em passo curto para não cortar por dentro"""
        P = np.array(pts, float); Q = [P[0]]
        for a, b in zip(P[:-1], P[1:]): k = max(1, int(np.linalg.norm(b - a) / fino)); Q += [a + (b - a) * i / k for i in range(1, k + 1)]
        q = []
        for x, z in Q:
            h = f(x, z) if f else s.raio_frente(x, z)
            if h is not None: q.append(h[0] + h[1] * sobe)
        if len(q) > 2: s.peca(nome, tubo(q, raio, n, 0, achata=achata), m, osso)
        return s

    def abre_boca(s, graus=20, dentes=True, cor="140607"):
        """gira a mandíbula para baixo. boca_cima / boca_baixo são o interior; o lábio de baixo é do conjunto queixo"""
        b, _ = s.boca(); k = s.k; lc, lb, qx = s.reg("boca_cima"), s.reg("boca_baixo"), s.reg("queixo"); cm = np.flatnonzero(lc & lb); xc = np.abs(s.v[cm[np.argsort(s.v[cm][:, 1])[:4]], 0]).mean(); ax = np.abs(s.v[:, 0])
        ore = s.v[s.cj("orelha_E")].mean(0); pv = np.array([0, ore[1] - 0.004, ore[2] - 0.014]); q = s.v - pv; th = np.degrees(np.arctan2(q[:, 2], -q[:, 1])); fr = s.v[lc & (ax < 0.006)][:, 1].min(); tm = math.degrees(math.atan2(b[2] - pv[2], -(fr - pv[1]))); cab = s.P[:, s.ix["cabeca"]]
        w = suave01(tm - th, 0.0, 4 + 28 * np.clip((ax - 0.6 * xc) / 0.035, 0, 1)) * (1 - suave01(tm - th, 36, 84)) * np.clip(cab * 1.6 - 0.3, 0, 1) * (q[:, 1] < 0.01)
        canto = suave01(ax, 0.70 * xc, 1.25 * xc) * suave01(s.v[:, 2], b[2] - 0.030 * k, b[2] - 0.006 * k); w = np.where(qx, np.maximum(w, 1 - canto) * np.clip(cab * 1.6 - 0.3, 0, 1), w); w[lb] = 1; w[lc] = 0; w[lc & lb] = 0.45
        fixo = lc | lb | (qx & (ax < 0.65 * xc) & (np.abs(s.v[:, 2] - b[2]) < 0.012 * k)) | ((ax < 0.9 * xc) & (np.abs(s.v[:, 2] - b[2]) < 0.012 * k) & ~qx); w = s.T.alisar(w, 8, 0.5, (~fixo).astype(float))
        a = np.radians(graus) * w; c, e = np.cos(a), np.sin(a); s.v = np.stack([s.v[:, 0], pv[1] + q[:, 1] * c - q[:, 2] * e, pv[2] + q[:, 1] * e + q[:, 2] * c], 1); s.cor[lc | lb] = lin(cor)
        if dentes:
            for sinal, giro in ((1, 0.0), (-1, math.radians(graus))):
                ps = []
                for i in range(12):
                    a_ = (i - 5.5) / 5.5 * 1.1; o = np.array([0.80 * xc * math.sin(a_), fr + 0.007 + 0.020 * (1 - math.cos(a_)), b[2] - 0.004 + sinal * 0.0035]); u = o - pv; o = pv + np.array([u[0], u[1] * math.cos(giro) - u[2] * math.sin(giro), u[1] * math.sin(giro) + u[2] * math.cos(giro)]); ps.append(caixa(o, (0.0044, 0.0035, 0.0100), np.array((rot((0, 0, 1), math.degrees(a_)) @ rot((1, 0, 0), math.degrees(giro))).to_matrix())))
                s.peca("dentes", une(*ps), "liso|cfc4a6|0.3|0|0")
        return s

    def anel_cabeca(s, z, folga=0.0):
        """centro e raios (x, y) da cabeça na altura z: para chapéu, elástico, fone"""
        q = s.v[s.cj("cabeca")]; q = q[(np.abs(q[:, 2] - z) < 0.010) & (np.abs(q[:, 0]) < 0.12)]; a, b = q.min(0), q.max(0); return np.array([(a[0] + b[0]) / 2, (a[1] + b[1]) / 2, z]), (b[0] - a[0]) / 2 + folga, (b[1] - a[1]) / 2 + folga

    def sorriso(s, larg, alt, sobe_canto, dentes=16, esc_z=0.0, m_boca="liso|120506|0.3|0|0", m_dente="liso|efe6cf|0.25|0|0"):
        """rasgo de boca de orelha a orelha com duas fileiras de dentes, sobre a superfície do rosto"""
        b, _ = s.boca(); zb = b[2] + esc_z; f = s.frente(larg * 0.62, zb - 0.06, zb + 0.08, 61, 61, 4, 6); N = 41; an = []; de = []
        def pt(u, w, o): h, n = f(u * larg / 2, zb + sobe_canto * abs(u) ** 1.8 + w * alt / 2 * math.sqrt(max(0.0, 1 - u * u) + 0.02)); return h + n * o
        for i in range(N): u = -1 + 2 * i / (N - 1); an.append([pt(u, w, 0.0016) for w in (-1, -0.5, 0, 0.5, 1)])
        v, q = loft(an, False); s.peca("boca", (v, q + [x[::-1] for x in q] if False else [x[::-1] for x in q]), m_boca)
        for k in range(dentes):
            u0, u1 = -0.94 + 1.88 * k / dentes, -0.94 + 1.88 * (k + 0.90) / dentes
            for w0, w1 in ((0.05, 0.82), (-0.82, -0.03)):
                c = [pt(u0, w0, 0.0018), pt(u1, w0, 0.0018), pt(u1, w1, 0.0018), pt(u0, w1, 0.0018), pt(u0 + 0.008, w0, 0.0056), pt(u1 - 0.008, w0, 0.0056), pt(u1 - 0.008, w1, 0.0046), pt(u0 + 0.008, w1, 0.0046)]; de.append((np.array(c), [[4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]))
        s.peca("dentes", une(*de), m_dente); return s

    def nascente(s, testa=0.058, lado=0.030, orelha=0.012, nuca=-0.085):
        """linha do cabelo: função(v) -> bool. Alturas contadas a partir dos olhos"""
        zo = s.olho["E"][0][2]; k = s.k; y0 = s.olho["E"][0][1]; ore = s.v[s.cj("orelha_E")][:, 1].mean(); er = s.reg("orelha_E", "orelha_D")
        return lambda v: (v[:, 2] > zo + k * np.interp(v[:, 1], [y0 - 0.02, y0 + 0.02, ore - 0.03, ore, ore + 0.025, ore + 0.07], [testa, testa, lado, orelha, -0.035, nuca])) & ~er

    def sapato(s, m, l, cano=0.085, folga=0.006, bico=0.012, salto=0.0, dec=900):
        """forma fechada em volta do pé (sem os dedos), sola reta"""
        a, b = s.J["pe_" + l], s.J["artelhos_" + l]; d = b - a; d[2] = 0; d = norma(d); e = np.array([-d[1], d[0], 0.0]); w = (s.reg("pe_" + l, "antepe_" + l, "canela_" + l) | s.reg_v(*ARTELHOS[l])) & (s.v[:, 2] < cano * s.k); p = s.v[w] - [a[0], a[1], 0]
        t, u = p @ d, p @ e; t0, t1 = t.min() - folga, t.max() + folga + bico; n = 26; an = []; ang = np.arange(n) * TAU / n; dr = np.stack([np.cos(ang), np.sin(ang)], 1)
        for q in np.linspace(0, 1, 15):
            x = t0 + (t1 - t0) * (0.5 - 0.5 * math.cos(PI * q)); k = np.abs(t - np.clip(x, t.min() + 0.012, t.max() - 0.014)) < 0.020; h = np.stack([u[k], p[k][:, 2]], 1); c = (h.min(0) + h.max(0)) / 2; r = ((h - c) @ dr.T).max(0); r = np.stack([np.roll(r, -j) / math.cos(TAU * j / n) for j in range(-6, 7)]).min(0) + folga
            fecha_ = math.sin(PI * min(1, 0.08 + 0.92 * min(q / 0.16, 1) * 0.5)) if q < 0.16 else math.sqrt(max(0.02, 1 - ((q - 0.80) / 0.205) ** 2)) if q > 0.80 else 1.0; z = c[1] + dr[:, 1] * r * (fecha_ if q > 0.8 else 1.0); z = np.maximum(z, -0.004); an.append(np.array([a[0], a[1], 0]) + d * x + e * (c[0] + dr[:, 0] * r * fecha_)[:, None] + np.stack([0 * z, 0 * z, z], 1))
        v, f = loft(an, True, (True, True)); s.partes.append(dict(nome="sapato_" + l, v=v, f=[q[::-1] for q in f], mat=m, P=s.pesos_de(v), cor=None)); w2 = s.reg("pe_" + l, "antepe_" + l) | s.reg_v(*ARTELHOS[l]); s.tirar |= s._faces(lambda v: w2 & (v[:, 2] < cano * s.k - 0.02))
        if salto: q = a + d * (t0 + 0.028); s.peca("salto", torno([(0.017, -salto), (0.022, 0.0), (0.024, 0.012)], (q[0], q[1], 0.0), 14), m, "pe_" + l)
        return s

    def _mistura_cintura(s, v):
        """cinto e fivela: metade quadril, metade coluna"""
        p = np.zeros((len(v), len(s.nomes))); p[:, s.ix["quadril"]] = 0.45; p[:, s.ix["coluna1"]] = 0.55; return p

    def reg_v(s, *cjs): m = np.zeros(len(s.v), bool); m[verts_cj(*cjs)] = True; return m

    # ---- esqueleto e animação
    def monta(s, extras=()):
        s.arm = C1.criar_armadura(s.J, s.ossos, "esqueleto", extras); s.acoes = []; return s

    def dir(s, a, b): return norma(s.J[b] - s.J[a])

    def fk(s, p):
        """rotação total e posição de cada junta na pose p (eixos do corpo)"""
        T, O = {"raiz": Quaternion()}, {"raiz": Vector((0, 0, 0))}
        for n, pai, _ in s.ossos[1:]: a = Vector(s.J[pai]) if pai != "raiz" else Vector((0, 0, 0)); O[n] = O[pai] + T[pai] @ (Vector(s.J[n]) - a) + (Vector(p.get("_desloca", (0, 0, 0))) if n == "quadril" else Vector((0, 0, 0))); T[n] = T[pai] @ p.get(n, Quaternion())
        return T, O

    def ponto(s, p, osso, x):
        """onde fica, na pose p, um ponto do corpo em repouso preso a um osso"""
        T, O = s.fk(p); return np.array(O[osso] + T[osso] @ (Vector(x) - Vector(s.J[osso])))

    def dirige(s, p, osso, ponta, alvo, torce=0.0, palma=None):
        """aponta o osso para uma direção do mundo. palma: direção da palma (só para a mão)"""
        pai = [o[1] for o in s.ossos if o[0] == osso][0]; Tp = s.fk(p)[0][pai]; u = Vector(s.dir(osso, ponta)); a = Vector(alvo).normalized()
        if palma is None: R = u.rotation_difference(a); R = Quaternion(a, math.radians(torce)) @ R if torce else R
        else:
            l = osso[-1]; sx = 1 if l == "E" else -1; e = Vector(s.J["indicador1_" + l] - s.J["minimo1_" + l]); n0 = (u.cross(e) * sx).normalized(); n1 = Vector(palma); n1 = (n1 - a * n1.dot(a)).normalized(); A = Matrix((u, n0, u.cross(n0))).transposed(); B = Matrix((a, n1, a.cross(n1))).transposed(); R = (B @ A.transposed()).to_quaternion()
        p[osso] = Tp.inverted() @ R; return p

    def braco_em(s, p, l, alto, ante, mao=None, palma=None, dedos=None):
        """direções do braço, do antebraço e da mão; x positivo = para fora do corpo"""
        sx = 1 if l == "E" else -1; e = lambda d: None if d is None else (d[0] * sx, d[1], d[2]); s.dirige(p, "braco_" + l, "antebraco_" + l, e(alto)); s.dirige(p, "antebraco_" + l, "mao_" + l, e(ante))
        if mao: s.dirige(p, "mao_" + l, "medio1_" + l, e(mao), 0, e(palma))
        if dedos is not None: fecha(s, p, l, dedos)
        return p

    def alcanca(s, p, l, alvo, cotovelo=(0.6, 0.35, -1), mao=None, palma=None, dedos=None):
        """leva o pulso até um ponto do mundo; cotovelo = para onde ele dobra (x positivo = para fora)"""
        sx = 1 if l == "E" else -1; A = s.fk(p)[1]["braco_" + l]; t = Vector(alvo) - A; L1, L2 = np.linalg.norm(s.J["antebraco_" + l] - s.J["braco_" + l]), np.linalg.norm(s.J["mao_" + l] - s.J["antebraco_" + l]); d = min(max(t.length, abs(L1 - L2) + 0.01), (L1 + L2) * 0.998); u = t.normalized(); c = Vector((cotovelo[0] * sx, cotovelo[1], cotovelo[2])); c = (c - u * c.dot(u)).normalized(); x = (L1 * L1 - L2 * L2 + d * d) / (2 * d); q = u * x + c * math.sqrt(max(L1 * L1 - x * x, 0)); s.dirige(p, "braco_" + l, "antebraco_" + l, q); s.dirige(p, "antebraco_" + l, "mao_" + l, u * d - q)
        if mao: s.dirige(p, "mao_" + l, "medio1_" + l, (mao[0] * sx, mao[1], mao[2]), 0, None if palma is None else (palma[0] * sx, palma[1], palma[2]))
        if dedos is not None: fecha(s, p, l, dedos)
        return p

    def prumo(s, p, l, rumo=-90.0):
        """a mão só gira na vertical: o que está pendurado nela continua no prumo"""
        u = s.dir("mao_" + l, "medio1_" + l); a = rumo - math.degrees(math.atan2(u[1], u[0])); p["mao_" + l] = s.fk(p)[0]["antebraco2_" + l].inverted() @ rot(Z, a); return p

    def eixo_cotovelo(s, l):
        u = s.dir("braco_" + l, "antebraco_" + l); return norma(np.cross(u, [0, -1.0, 0]))

    def eixo_dedo(s, l):
        """eixo em que os dedos fecham para a palma"""
        u = norma(s.J["indicador1_" + l] - s.J["minimo1_" + l]); return u if l == "E" else u

    def anima(s, nome, dur, fn, chao=True, passo=2, fps=30):
        a = s.arm; a.animation_data_create(); act = bpy.data.actions.new(nome); a.animation_data.action = act; n = max(2, int(round(dur * fps / passo)) * passo); ant = {}; B = {b.name: b.bone.matrix_local.to_quaternion() for b in a.pose.bones}
        z0 = min(s.J["artelhos_E"][2], s.J["pe_E"][2] - 0.06 * s.k); pes = [b for b in a.pose.bones if b.name.startswith(("pe_", "artelhos_"))]; sola = {b.name: b.bone.tail_local.z for b in pes}
        for k in range(0, n + 1, passo):
            pose = fn(k / n)
            for b in a.pose.bones:
                q = pose.get(b.name, None); q = q if q is not None else Quaternion(); w = B[b.name].inverted() @ q @ B[b.name]
                if b.name in ant and ant[b.name].dot(w) < 0: w.negate()
                ant[b.name] = w.copy(); b.rotation_quaternion = w; b.location = (0, 0, 0)
            d = Vector(pose.get("_desloca", (0, 0, 0)))
            if chao:
                bpy.context.view_layer.update(); m = min(b.tail.z - sola[b.name] for b in pes); d.z -= m
            a.pose.bones["quadril"].location = B["quadril"].inverted() @ d
            for n_, d_ in pose.get("_solto", {}).items():      # osso sem corpo: so muda de lugar
                if n_ in B: a.pose.bones[n_].location = B[n_].inverted() @ Vector(d_); a.pose.bones[n_].keyframe_insert("location", frame=k)
            for b in a.pose.bones:
                b.keyframe_insert("rotation_quaternion", frame=k)
            a.pose.bones["quadril"].keyframe_insert("location", frame=k)
        tr = a.animation_data.nla_tracks.new(); tr.name = nome; st = tr.strips.new(nome, 0, act); st.name = nome; a.animation_data.action = None; tr.mute = True; s.acoes.append((nome, act, n))
        for b in a.pose.bones: b.rotation_quaternion = (1, 0, 0, 0); b.location = (0, 0, 0)
        return s

    # ---- junta e grava
    def _junta(s):
        """uma malha só, com um material por peça e os pesos em grupos"""
        us = np.unique(np.concatenate([s.f[i] for i in np.flatnonzero(~s.tirar)])); mp = -np.ones(len(s.v), int); mp[us] = np.arange(len(us)); uvb = s.d["uv"]; uv = []
        fb = []
        for i in np.flatnonzero(~s.tirar): fb.append([int(mp[j]) for j in s.f[i]]); a = s.d["ls"][i]; uv.append(uvb[a:a + len(s.f[i])])
        ps = [dict(nome="pele", v=s.v[us], f=fb, mat=s.mpele, P=s.P[us], cor=s.cor[us], uv=np.concatenate(uv))] + s.partes; V, F, U, M, C, PP, d = [], [], [], [], [], [], 0
        ms = []
        for p in ps:
            if p["mat"] not in ms: ms.append(p["mat"])
            q = p["mat"].split("|"); V.append(p["v"]); F += [[i + d for i in x] for x in p["f"]]; M += [ms.index(p["mat"])] * len(p["f"]); U.append(p["uv"] if "uv" in p else tri_uv(p["v"], p["f"], 1.0)); C.append(p["cor"] if p.get("cor") is not None else np.ones((len(p["v"]), 3))); PP.append(p["P"]); d += len(p["v"])
        V, U, C, PP = np.concatenate(V), np.concatenate(U), np.concatenate(C), np.concatenate(PP); o = objeto(s.nome.replace("cri_", ""), V, F, U); me = o.data
        for x in ms: me.materials.append(mat(x))
        me.polygons.foreach_set("material_index", M); at = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT"); at.data.foreach_set("color", np.column_stack([C, np.ones(len(C))]).astype(np.float32).ravel()); me.color_attributes.active_color = at
        o4 = np.sort(PP, 1)[:, -4][:, None]; PP = np.where(PP < np.maximum(o4, 0.01), 0, PP); PP /= np.maximum(PP.sum(1, keepdims=True), 1e-9)
        for j, n in enumerate(s.nomes):
            w = PP[:, j]; i = np.flatnonzero(w > 0)
            if len(i):
                g = o.vertex_groups.new(name=n)
                for q in i: g.add([int(q)], float(w[q]), "REPLACE")
        md = o.modifiers.new("esq", "ARMATURE"); md.object = s.arm; o.parent = s.arm; s.obj = o; s.tris = sum(len(q) - 2 for q in F); return o

    def exporta(s, previa=("parado", 0.0), vistas=((0, 3), (35, 5), (90, 4), (180, 4)), alvo_rosto=True):
        o = s._junta(); a = s.arm
        if previa: s.mostra(previa[0], previa[1], vistas, alvo_rosto)
        if previa and "--tira" in sys.argv: s.tira("andar")
        for t in a.animation_data.nla_tracks: t.mute = False
        for x in bpy.context.scene.objects: x.select_set(x in (o, a))
        bpy.context.view_layer.objects.active = a; arq = "%s/%s.glb" % (MOD, s.nome)
        bpy.ops.export_scene.gltf(filepath=arq, export_format="GLB", use_selection=True, export_yup=True, export_apply=False, export_animations=True, export_animation_mode="NLA_TRACKS", export_force_sampling=True, export_optimize_animation_size=True, export_skins=True, export_morph=False,
                                  export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_active_vertex_color_when_no_material=True, export_cameras=False, export_lights=False, export_def_bones=False, export_image_format="AUTO")
        print("[cri4] %s alt=%.2f tris=%d kB=%d peças=%s animações=%s" % (s.nome, s.alt, s.tris, os.path.getsize(arq) // 1024, [p["nome"] for p in s.partes], [x[0] for x in s.acoes]), flush=True); return s

    def tira(s, acao, n=6, giro=90):
        """n quadros da animação lado a lado, vistos de lado"""
        a = s.arm; q = [x for x in s.acoes if x[0] == acao][0]; import cri2_comum as C2; C2.RASC = "%s/t_%s" % (PREV, s.nome); os.makedirs(C2.RASC, exist_ok=True); ims = []
        for i in range(n):
            a.animation_data.action = q[1]; bpy.context.scene.frame_set(int(q[2] * i / n)); bpy.context.view_layer.update(); C2.ver("%s/_q%d.png" % (C2.RASC, i), [s.obj], ((giro, 3),), 300, alvo=(0, 0, s.alt * 0.5), dist=s.alt * 2.1, amostras=6); ims.append(C2.le_img("%s/_q%d.png" % (C2.RASC, i)))
        C2.grava("%s/%s_%s.jpg" % (PREV, s.nome, acao), np.concatenate(ims, 1)); a.animation_data.action = None; bpy.context.scene.frame_set(0)
        for b in a.pose.bones: b.rotation_quaternion = (1, 0, 0, 0); b.location = (0, 0, 0)

    def mostra(s, acao, t, vistas, rosto=True):
        a = s.arm; q = [x for x in s.acoes if x[0] == acao]
        if q: a.animation_data.action = q[0][1]; bpy.context.scene.frame_set(int(q[0][2] * t))
        import cri2_comum as C2
        C2.RASC = "%s/t_%s" % (PREV, s.nome); bpy.context.view_layer.update(); alvo = None
        C2.ver("%s/%s.jpg" % (PREV, s.nome), [s.obj], vistas, 460, amostras=14)
        if rosto:
            bpy.context.view_layer.update(); b = a.pose.bones["cabeca"]; c = (b.head + b.tail) / 2; C2.ver("%s/%s_rosto.jpg" % (PREV, s.nome), [s.obj], ((0, 0), (32, 6)), 460, alvo=tuple(c), dist=0.95 * s.alt / 1.75, amostras=20)
        a.animation_data.action = None; bpy.context.scene.frame_set(0)
        for b in a.pose.bones: b.rotation_quaternion = (1, 0, 0, 0); b.location = (0, 0, 0)


# ================================================================== poses. Tudo em eixos do corpo em repouso.
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)


def pose_base(g, baixa=36, cotovelo=12, curva=0, dedos=14, cabeca=(0, 0, 0), pende=0):
    """em pé, braços ao lado do corpo. baixa: 45 = braço na vertical; cotovelo e pende em graus; cabeca = (giro, tomba, olha para baixo)"""
    p = {o: rot(X, curva / 3) for o in ("coluna1", "coluna2", "peito")}; p["pescoco"] = rot(X, -curva * 0.35); p["cabeca"] = rot(Z, cabeca[0]) @ rot(Y, cabeca[1]) @ rot(X, cabeca[2] - curva * 0.4)
    a = math.radians(max(5, 48 - baixa)); f, c = math.radians(pende + 1), math.radians(pende + 1 + cotovelo)
    for l in "ED": g.braco_em(p, l, (math.sin(a), -math.sin(f), -math.cos(f)), (math.sin(a) * 0.3, -math.sin(c), -math.cos(c)), dedos=dedos)
    return p

def fecha(g, p, l, a, polegar=None):
    e = Vector(g.eixo_dedo(l)) * (-1 if l == "E" else 1)      # fecha para a palma
    for d in DEDOS[1:]:
        for i, k in ((1, 0.8), (2, 1.0), (3, 0.7)): p["%s%d_%s" % (d, i, l)] = Quaternion(e, math.radians(a * k))
    q = a * 0.5 if polegar is None else polegar
    for i in (2, 3): p["polegar%d_%s" % (i, l)] = Quaternion(e, math.radians(q))


def parado(g, resp=1.6, balanco=1.2, **k):
    """respira e troca o peso de perna"""
    b = pose_base(g, **k)

    def fn(t):
        p = dict(b); a = TAU * t; r = resp * math.sin(2 * a)
        p["peito"] = rot(X, -r) @ b["peito"]; p["coluna2"] = rot(Y, balanco * math.sin(a)) @ b["coluna2"]; p["cabeca"] = rot(Y, -balanco * 1.2 * math.sin(a - 0.4)) @ rot(Z, balanco * math.sin(a + 1)) @ b["cabeca"]
        for l, s in (("E", 1), ("D", -1)): p["braco_" + l] = rot(Y, -s * r * 0.8) @ b["braco_" + l]
        p["quadril"] = rot(Y, -balanco * math.sin(a)); p["coxa_E"] = p["coxa_D"] = rot(Y, balanco * math.sin(a)); return p
    return fn


def andar(g, passada=24, dobra=48, bracos=20, gira=6, tomba=3, joelho0=6, treme=0.0, base=None, manca=0.0, **k):
    """ciclo de passos. passada/dobra em graus; manca = 0..1 (arrasta a perna direita)"""
    b = base or pose_base(g, **k)

    def fn(t):
        p = dict(b); a = TAU * t
        for l, s, o in (("E", 1, 0.0), ("D", -1, PI)):
            f = a + o; m = 1 - manca * (l == "D") * 0.6; h = passada * m * math.sin(f) + 3; j = joelho0 + dobra * m * max(0.0, math.cos(f - 0.45)) ** 1.6 + 7 * max(0.0, math.sin(f - 0.2)) ** 2
            pe = -h + j * 0.86 - 16 * max(0.0, -math.sin(f + 0.35)) ** 3 * m + 6 * max(0.0, math.sin(f + 0.25)) ** 2
            p["coxa_" + l] = rot(X, -h); p["canela_" + l] = rot(X, j); p["pe_" + l] = rot(X, -(pe) * 0.92 if False else -(j - h) * 0.90 + 20 * max(0.0, -math.sin(f + 0.35)) ** 3 * m - 8 * max(0.0, math.sin(f + 0.2)) ** 2); p["artelhos_" + l] = rot(X, -18 * max(0.0, -math.sin(f + 0.35)) ** 3 * m)
            p["braco_" + l] = rot(X, bracos * math.sin(f)) @ b["braco_" + l]; p["antebraco_" + l] = Quaternion(Vector(g.eixo_cotovelo(l)), math.radians(bracos * 0.5 * max(0, -math.sin(f)))) @ b["antebraco_" + l]
        w = treme * math.sin(a * 7 + 1.3 * math.sin(a * 3))
        p["quadril"] = rot(Z, gira * math.sin(a)) @ rot(Y, tomba * math.cos(a)); p["coluna2"] = rot(Z, -gira * 1.4 * math.sin(a)) @ rot(Y, -tomba * 1.2 * math.cos(a)) @ b["coluna2"]; p["cabeca"] = rot(Z, gira * 0.4 * math.sin(a) + w) @ rot(Y, w * 0.6) @ b["cabeca"]; return p
    return fn


def sentado(g, joelho=88, coxa=86, abre=8, resp=1.4, **k):
    b = pose_base(g, **k)

    def fn(t):
        p = dict(b); r = resp * math.sin(TAU * t); p["peito"] = rot(X, -r) @ b["peito"]; p["cabeca"] = rot(Z, 3 * math.sin(TAU * t)) @ b["cabeca"]
        for l, s in (("E", 1), ("D", -1)): p["coxa_" + l] = rot(Z, s * abre) @ rot(X, -coxa); p["canela_" + l] = rot(X, joelho)
        for l, s in (("E", 1), ("D", -1)): q = g.ponto(p, "coxa_" + l, g.J["canela_" + l] + [0, -0.085 * g.k, 0.10 * g.k]); g.alcanca(p, l, q, (0.7, 0.4, -0.6), (0.0, -0.9, -0.35), (0, 0, -1), 22)
        return p
    return fn

def roda(nomes, tabela):
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []; quais = [x if x.startswith("cri_") else "cri_" + x for x in a if not x.startswith("-")] or list(tabela); ruins = []
    import time, traceback
    for q in quais:
        t = time.time()
        try: tabela[q]()
        except Exception: traceback.print_exc(); ruins.append(q)
        print("[cri4] %s %.0fs" % (q, time.time() - t), flush=True)
    print("[cri4] fim, falhas:", ruins, flush=True)
