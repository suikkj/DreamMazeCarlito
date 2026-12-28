# -*- coding: utf-8 -*-
"""cri1_corpo.py  Biblioteca das criaturas humanas da Fita 02 (Blender 5.0).

Base: Human Base Meshes 1.4.1 (Blender Studio, CC0). As malhas masculina e feminina têm a MESMA topologia
(10582 vértices, conjuntos de faces por parte do corpo), então dá para misturar as duas e reaproveitar índices.

Partes:
  dados_base()        lê o .blend uma vez e guarda em cache (npz)
  Corpo               malha base + esqueleto + pesos; proporcionar() muda comprimento e grossura osso a osso
  Tela                geometria em numpy (vizinhança, alisar, normais, subdividir, empurrar para fora do corpo)
  roupas              região do corpo -> tecido -> simulação -> barra dobrada
  exportar()          junta tudo, pesa, escreve o .glb e acerta o JSON

Eixos (Blender): frente do personagem = -Y, esquerda DELE = +X, cima = +Z. No Godot vira frente +Z.
"""
import bpy, bmesh, math, os, sys, time, json, struct
import numpy as np
from mathutils import Vector, Matrix, Quaternion, kdtree
from mathutils.bvhtree import BVHTree

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(AQUI)))            # pasta do jogo
RASC = os.environ.get('CRI1_RASC', 'C:/dm-work/f02/ajud/cri1')            # rascunho (cache, prévias)
BASE_BLEND = os.environ.get('CRI1_BASE', 'C:/dm-work/f02/baixar/hbm/human-base-meshes-bundle-v1.4.1/human_base_meshes_bundle.blend')
SAIDA = os.path.join(RAIZ, 'assets/fita02/mod')
TEX = os.path.join(RAIZ, 'assets/fita02/ph/tex')
CACHE = os.path.join(RASC, 'cache')
os.makedirs(CACHE, exist_ok=True)

# conjuntos de faces da malha base (E = lado esquerdo do personagem, +X)
CJ = dict(tronco=1, orbita_E=2, orbita_D=3, orelha_E=4, orelha_D=5, boca_cima=7, boca_baixo=8, mao_E=9, mao_D=10,
          anteb_D=11, anteb_E=12, pe_D=13, pe_E=14, canela_E=15, canela_D=16, cabeca=17, pelve=18, barriga=19,
          braco_D=20, braco_E=21, queixo=22, coxa_D=23, coxa_E=24, antepe_E=25, antepe_D=26)
DEDOS_CJ = {  # falanges proximal, média, distal, unha
    'E': dict(polegar=(80, 81, 82, 83), indicador=(76, 77, 78, 79), medio=(72, 73, 74, 75), anelar=(68, 69, 70, 71), minimo=(64, 65, 66, 67)),
    'D': dict(polegar=(84, 85, 86, 87), indicador=(88, 89, 90, 91), medio=(92, 93, 94, 95), anelar=(96, 97, 98, 99), minimo=(100, 101, 102, 103))}
UNHAS_MAO = {'E': (83, 79, 75, 71, 67), 'D': (87, 91, 95, 99, 103)}
ARTELHOS = {'E': tuple(range(46, 64)), 'D': tuple(range(27, 46))}


def log(*a):
    print('[cri1]', *a); sys.stdout.flush()


# ------------------------------------------------------------------ utilidades de malha
def cena_nova():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.unit_settings.system = 'METRIC'
    bpy.context.scene.render.fps = 30


def ler_co(me):
    v = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get('co', v)
    return v.reshape(-1, 3).astype(np.float64)


def por_co(me, v):
    me.vertices.foreach_set('co', np.asarray(v, np.float32).ravel()); me.update()


def ler_faces(me):
    n = len(me.polygons)
    ls = np.empty(n, np.int32); me.polygons.foreach_get('loop_start', ls)
    lt = np.empty(n, np.int32); me.polygons.foreach_get('loop_total', lt)
    vi = np.empty(len(me.loops), np.int32); me.loops.foreach_get('vertex_index', vi)
    return ls, lt, vi


def lista_faces(ls, lt, vi):
    return [vi[a:a + b].tolist() for a, b in zip(ls, lt)]


def objeto(nome, v, f, uv=None, suave=True, mat=None):
    """cria objeto; f = lista de listas; uv = (nloops,2) na ordem das faces"""
    me = bpy.data.meshes.new(nome)
    me.from_pydata(np.asarray(v, float).tolist(), [], [list(map(int, q)) for q in f])
    if uv is not None:
        l = me.uv_layers.new(name='UVMap'); l.data.foreach_set('uv', np.asarray(uv, np.float32).ravel())
    me.polygons.foreach_set('use_smooth', [suave] * len(me.polygons))
    me.update()
    o = bpy.data.objects.new(nome, me); bpy.context.scene.collection.objects.link(o)
    if mat is not None:
        me.materials.append(mat)
    return o


def so_ativo(o, outros=()):
    bpy.context.view_layer.update()
    for q in bpy.context.view_layer.objects:
        if q is not None: q.select_set(False)
    for q in outros: q.select_set(True)
    o.select_set(True); bpy.context.view_layer.objects.active = o


def apagar(*obs):
    for o in obs:
        if o is None: continue
        me = o.data if o.type == 'MESH' else None
        bpy.data.objects.remove(o)
        if me is not None and me.users == 0: bpy.data.meshes.remove(me)


def aplicar_mods(o):
    dg = bpy.context.evaluated_depsgraph_get(); dg.update()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
    velho = o.data; o.modifiers.clear(); o.data = me
    if velho.users == 0: bpy.data.meshes.remove(velho)
    return o


def bvh(v, f):
    return BVHTree.FromPolygons([tuple(p) for p in np.asarray(v, float)], [list(map(int, q)) for q in f])


def suave01(x, a, b):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def norma(v):
    v = np.asarray(v, float)
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)


class Tela:
    """malha em numpy: v (n,3), faces (lista). Guarda arestas para alisar rápido."""
    def __init__(s, v, f):
        s.v = np.array(v, float); s.f = [list(q) for q in f]
        ed = set()
        for q in s.f:
            for a, b in zip(q, q[1:] + q[:1]): ed.add((a, b) if a < b else (b, a))
        s.ar = np.array(sorted(ed), np.int64).reshape(-1, 2)
        n = len(s.v)
        s.grau = np.bincount(s.ar.ravel(), minlength=n).astype(float)

    def media(s, x):
        x = np.asarray(x, float); um = x.ndim == 1
        if um: x = x[:, None]
        out = np.empty_like(x); a, b = s.ar[:, 0], s.ar[:, 1]; n = len(x)
        for k in range(x.shape[1]):
            out[:, k] = np.bincount(a, x[b, k], n) + np.bincount(b, x[a, k], n)
        out /= np.maximum(s.grau, 1)[:, None]
        return out[:, 0] if um else out

    def alisar(s, x, n=1, k=0.5, masc=None):
        x = np.array(x, float)
        for _ in range(n):
            d = s.media(x) - x
            if masc is not None: d = d * (masc if x.ndim == 1 else masc[:, None])
            x = x + k * d
        return x

    def taubin(s, x, n=10, l=0.5, m=-0.53, masc=None):
        for _ in range(n):
            x = s.alisar(x, 1, l, masc); x = s.alisar(x, 1, m, masc)
        return x

    def normais(s, v=None):
        v = s.v if v is None else v
        if not hasattr(s, '_tri'):
            t = []
            for q in s.f:
                for i in range(1, len(q) - 1): t.append((q[0], q[i], q[i + 1]))
            s._tri = np.array(t, np.int64)
        t = s._tri
        fn = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])
        out = np.zeros_like(v)
        for k in range(3):
            for c in range(3):
                out[:, k] += np.bincount(t[:, c], fn[:, k], len(v))
        return norma(out)

    def bordas(s):
        """laços de borda: lista de listas de vértices ordenados"""
        cnt = {}
        for q in s.f:
            for a, b in zip(q, q[1:] + q[:1]):
                cnt.setdefault((a, b) if a < b else (b, a), []).append((a, b))
        prox = {}
        for k, l in cnt.items():
            if len(l) == 1: prox[l[0][0]] = l[0][1]
        lacos = []
        while prox:
            i0 = next(iter(prox)); lac = [i0]; j = prox.pop(i0)
            while j != i0 and j in prox:
                lac.append(j); j = prox.pop(j)
            lacos.append(lac)
        return lacos

    def dist_borda(s, fontes, maximo=1.0):
        """distância pela malha (arestas) até o conjunto de vértices fontes"""
        d = np.full(len(s.v), 9.0); d[list(fontes)] = 0
        L = np.linalg.norm(s.v[s.ar[:, 0]] - s.v[s.ar[:, 1]], axis=1)
        for _ in range(400):
            a, b = s.ar[:, 0], s.ar[:, 1]
            nd = d.copy()
            np.minimum.at(nd, a, d[b] + L); np.minimum.at(nd, b, d[a] + L)
            if np.allclose(nd, d) or nd[nd < 9].max() > maximo: d = nd; break
            d = nd
        return d


def subdividir(v, f, attrs=None, uv=None, suaviza=False):
    """um nível de subdivisão em quads. Mantém os vértices originais nos primeiros índices.
    attrs: lista de (n,k). uv: (nloops,2). Devolve v, f, attrs, uv"""
    v = np.asarray(v, float); n = len(v)
    ed = {}; fe = []
    for q in f:
        l = []
        for a, b in zip(q, q[1:] + q[:1]):
            k = (a, b) if a < b else (b, a)
            if k not in ed: ed[k] = n + len(ed)
            l.append(ed[k])
        fe.append(l)
    ne = len(ed); ek = np.array(list(ed.keys()), np.int64)
    nf = n + ne
    faces = []; uvs = [] if uv is not None else None
    p = 0
    for i, q in enumerate(f):
        m = len(q)
        if uv is not None:
            u = uv[p:p + m]; uc = u.mean(0); ue = [(u[j] + u[(j + 1) % m]) / 2 for j in range(m)]
        for j in range(m):
            faces.append([q[j], fe[i][j], nf + i, fe[i][j - 1]])
            if uv is not None: uvs += [u[j], ue[j], uc, ue[j - 1]]
        p += m

    def sobe(x):
        x = np.asarray(x, float)
        e = (x[ek[:, 0]] + x[ek[:, 1]]) / 2
        c = np.array([x[q].mean(0) for q in f])
        return np.concatenate([x, e, c], 0)
    nv = sobe(v)
    na = [sobe(a) for a in attrs] if attrs else None
    return nv, faces, na, (np.array(uvs) if uv is not None else None)


# ------------------------------------------------------------------ base
_dados = None
def dados_base():
    global _dados
    if _dados is not None: return _dados
    arq = os.path.join(CACHE, 'base_v2.npz')
    if not os.path.exists(arq):
        log('lendo a malha base (uma vez só)')
        nomes = ['GEO-body_male_realistic', 'GEO-body_female_realistic']
        nomes += [n + '.eye.' + s for n in nomes[:2] for s in 'LR']
        with bpy.data.libraries.load(BASE_BLEND, link=False) as (a, b):
            b.objects = [n for n in a.objects if n in nomes]
        obs = list(b.objects)
        for o in obs: bpy.context.scene.collection.objects.link(o)
        bpy.context.view_layer.update()
        d = {}
        for sx, k in (('male', 'm'), ('female', 'f')):
            o = bpy.data.objects['GEO-body_%s_realistic' % sx]; me = o.data
            d[k + '_v'] = ler_co(me)
            if k == 'm':
                d['ls'], d['lt'], d['vi'] = ler_faces(me)
                uv = np.empty(len(me.loops) * 2, np.float32); me.uv_layers[0].data.foreach_get('uv', uv); d['uv'] = uv.reshape(-1, 2)
                q = np.empty(len(me.polygons), np.int32); me.attributes['.sculpt_face_set'].data.foreach_get('value', q); d['cj'] = q
            for s, l in (('L', 'E'), ('R', 'D')):
                e = bpy.data.objects['GEO-body_%s_realistic.eye.%s' % (sx, s)]
                M = np.array(o.matrix_world.inverted() @ e.matrix_world)
                ev = ler_co(e.data) @ M[:3, :3].T + M[:3, 3]
                d[k + '_olho_' + l] = np.array([*(ev.min(0) + ev.max(0)) / 2, (ev[:, 0].max() - ev[:, 0].min()) / 2])
        np.savez(arq, **d)
        apagar(*obs)
    z = np.load(arq); _dados = {k: z[k] for k in z.files}
    _dados['faces'] = lista_faces(_dados['ls'], _dados['lt'], _dados['vi'])
    n = len(_dados['m_v']); fc = _dados['cj']
    vc = [set() for _ in range(n)]
    for i, q in enumerate(_dados['faces']):
        for a in q: vc[a].add(int(fc[i]))
    _dados['v_cj'] = vc
    return _dados


def verts_cj(*cjs):
    d = dados_base(); s = set(cjs)
    return np.array([i for i, c in enumerate(d['v_cj']) if c & s], np.int64)


def fronteira(a, b):
    d = dados_base()
    return np.array([i for i, c in enumerate(d['v_cj']) if a in c and b in c], np.int64)


# ------------------------------------------------------------------ esqueleto
DEDOS = ('polegar', 'indicador', 'medio', 'anelar', 'minimo')

def juntas_base(v):
    """posições das articulações na malha base v (lado E; o D sai por espelho da média)"""
    J = {}
    c = lambda a, b: v[fronteira(a, b)].mean(0)
    esp = lambda p: np.array([-p[0], p[1], p[2]])
    alt = v[:, 2].max()
    k = alt / 1.69
    J['quadril'] = np.array([0, 0.005, 0.935 * k]); J['coluna1'] = np.array([0, 0.012, 1.02 * k])
    J['coluna2'] = np.array([0, 0.020, 1.13 * k]); J['peito'] = np.array([0, 0.030, 1.255 * k])
    J['pescoco'] = np.array([0, 0.022, 1.415 * k]); J['cabeca'] = np.array([0, -0.022, 1.520 * k]); J['topo'] = np.array([0, -0.03, alt])
    for l, s in (('E', 1), ('D', -1)):
        cot = c(CJ['braco_' + l], CJ['anteb_' + l]); pun = c(CJ['mao_' + l], CJ['anteb_' + l])
        cava = c(CJ['braco_' + l], CJ['tronco'])
        omb = cava + np.array([s * 0.022, 0.004, 0.022])
        J['clavicula_' + l] = np.array([s * 0.022, -0.005, omb[2] + 0.025]); J['braco_' + l] = omb
        J['antebraco_' + l] = cot; J['mao_' + l] = pun
        J['antebraco2_' + l] = cot * 0.5 + pun * 0.5
        palma = v[verts_cj(CJ['mao_' + l])].mean(0)
        for d in DEDOS:
            p, m, t, u = DEDOS_CJ[l][d]
            r0, r1, r2 = c(CJ['mao_' + l], p), c(p, m), c(m, t)
            vt = v[verts_cj(t)]; dirp = norma(r2 - r1); ponta = vt[np.argmax(vt @ dirp)]
            ponta = r2 + dirp * ((ponta - r2) @ dirp)
            if d == 'polegar':
                # r1 = meio da falange proximal, r2 = articulação da ponta
                mcp = r2 + norma(r0 - r2) * 0.033; cmc = mcp + norma(pun * 0.55 + palma * 0.45 - mcp) * 0.040
                J['polegar1_' + l], J['polegar2_' + l], J['polegar3_' + l], J['polegar4_' + l] = cmc, mcp, r2, ponta
            else:
                comp = np.linalg.norm(r2 - r1)
                mcp = r1 + norma(r0 - r1) * comp * 1.62
                # o nó do dedo entra na palma seguindo o metacarpo
                mcp = mcp + (norma(pun - mcp) - norma(r0 - r1)) * 0.004
                J[d + '1_' + l], J[d + '2_' + l], J[d + '3_' + l], J[d + '4_' + l] = mcp, r1, r2, ponta
        cx = c(CJ['coxa_' + l], CJ['pelve'])
        J['coxa_' + l] = np.array([s * 0.088 * k, 0.004, 0.885 * k])
        J['canela_' + l] = c(CJ['coxa_' + l], CJ['canela_' + l]) + np.array([0, -0.004, 0.012])
        tz = c(CJ['pe_' + l], CJ['canela_' + l]); J['pe_' + l] = np.array([tz[0], tz[1], 0.078 * k])
        bo = c(CJ['pe_' + l], CJ['antepe_' + l]); J['artelhos_' + l] = np.array([bo[0], bo[1], 0.018])
        art = v[verts_cj(*ARTELHOS[l])]; J['artelhos4_' + l] = np.array([art[:, 0].mean(), art[:, 1].min(), 0.012])
    # simetriza
    for n in list(J):
        if n.endswith('_E'):
            m = n[:-1] + 'D'; a = (J[n] + esp(J[m])) / 2; J[n] = a; J[m] = esp(a)
    return J


def lista_ossos(pescoco2=False):
    """(nome, pai, junta da ponta)"""
    L = [('raiz', None, None), ('quadril', 'raiz', 'coluna1'), ('coluna1', 'quadril', 'coluna2'), ('coluna2', 'coluna1', 'peito'),
         ('peito', 'coluna2', 'pescoco')]
    if pescoco2:
        L += [('pescoco', 'peito', 'pescoco2'), ('pescoco2', 'pescoco', 'cabeca'), ('cabeca', 'pescoco2', 'topo')]
    else:
        L += [('pescoco', 'peito', 'cabeca'), ('cabeca', 'pescoco', 'topo')]
    for l in 'ED':
        L += [('clavicula_' + l, 'peito', 'braco_' + l), ('braco_' + l, 'clavicula_' + l, 'antebraco_' + l),
              ('antebraco_' + l, 'braco_' + l, 'antebraco2_' + l), ('antebraco2_' + l, 'antebraco_' + l, 'mao_' + l),
              ('mao_' + l, 'antebraco2_' + l, 'medio1_' + l)]
        for d in DEDOS:
            for i in (1, 2, 3):
                L.append(('%s%d_%s' % (d, i, l), 'mao_' + l if i == 1 else '%s%d_%s' % (d, i - 1, l), '%s%d_%s' % (d, i + 1, l)))
        L += [('coxa_' + l, 'quadril', 'canela_' + l), ('canela_' + l, 'coxa_' + l, 'pe_' + l), ('pe_' + l, 'canela_' + l, 'artelhos_' + l),
              ('artelhos_' + l, 'pe_' + l, 'artelhos4_' + l)]
    return L


def criar_armadura(J, ossos, nome='esqueleto', extras=()):
    """extras: (nome, pai, cabeca, ponta) com posições já prontas"""
    ad = bpy.data.armatures.new(nome); ao = bpy.data.objects.new(nome, ad)
    bpy.context.scene.collection.objects.link(ao); so_ativo(ao)
    bpy.ops.object.mode_set(mode='EDIT')
    for n, pai, pt in ossos:
        b = ad.edit_bones.new(n)
        if n == 'raiz':
            b.head = (0, 0, 0); b.tail = (0, 0, 0.12)
        else:
            b.head = J[n]; b.tail = J[pt]
        if pai: b.parent = ad.edit_bones[pai]
    for n, pai, a, c in extras:
        b = ad.edit_bones.new(n); b.head = a; b.tail = c; b.parent = ad.edit_bones[pai]
    bpy.ops.object.mode_set(mode='OBJECT')
    for b in ao.pose.bones: b.rotation_mode = 'QUATERNION'
    return ao


NAO_DEFORMA = ('raiz',)

def pesos_automaticos(v, f, J, ossos, chave=None):
    """pesos por difusão de calor do Blender + limpeza por região. Devolve (nomes, P[n,b])"""
    nomes = [o[0] for o in ossos]
    arq = os.path.join(CACHE, 'pesos_%s.npz' % chave) if chave else None
    if arq and os.path.exists(arq):
        z = np.load(arq); return [str(x) for x in z['nomes']], z['P']
    o = objeto('tmp_pesos', v, f); a = criar_armadura(J, ossos, 'tmp_arm')
    for n in NAO_DEFORMA: a.data.bones[n].use_deform = False
    so_ativo(a, [o])
    bpy.ops.object.parent_set(type='ARMATURE_AUTO')
    P = np.zeros((len(v), len(nomes)))
    gi = {g.index: nomes.index(g.name) for g in o.vertex_groups if g.name in nomes}
    for vt in o.data.vertices:
        for g in vt.groups:
            if g.group in gi: P[vt.index, gi[g.group]] = g.weight
    log('pesos: sem peso =', int((P.sum(1) < 1e-4).sum()))
    apagar(o); bpy.data.objects.remove(a)
    P = limpar_pesos(v, f, P, nomes, J)
    if arq: np.savez(arq, nomes=np.array(nomes), P=P)
    return nomes, P


def limpar_pesos(v, f, P, nomes, J):
    d = dados_base(); vc = d['v_cj']; ix = {n: i for i, n in enumerate(nomes)}
    T = Tela(v, f)
    P = P.copy()
    so = lambda lista: [ix[n] for n in lista if n in ix]
    def restringe(idx, permitidos):
        m = np.zeros(P.shape[1], bool); m[permitidos] = True
        P[np.ix_(idx, np.where(~m)[0])] = 0
    for l in 'ED':
        ded = [x for d_ in DEDOS for x in ('%s1_%s' % (d_, l), '%s2_%s' % (d_, l), '%s3_%s' % (d_, l))]
        for d_ in DEDOS:
            p, m, t, u = DEDOS_CJ[l][d_]
            os3 = ['%s%d_%s' % (d_, i, l) for i in (1, 2, 3)]
            so_p = verts_cj(p, m, t, u)
            restringe(so_p, so(os3 + ['mao_' + l]))
            restringe(verts_cj(t, u), so(os3[1:]))
        restringe(verts_cj(CJ['mao_' + l]), so(ded + ['mao_' + l, 'antebraco2_' + l]))
        restringe(verts_cj(CJ['anteb_' + l]), so(['mao_' + l, 'antebraco2_' + l, 'antebraco_' + l, 'braco_' + l]))
        restringe(verts_cj(CJ['braco_' + l]), so(['antebraco_' + l, 'braco_' + l, 'clavicula_' + l, 'peito']))
        restringe(verts_cj(CJ['coxa_' + l]), so(['quadril', 'coxa_' + l, 'canela_' + l]))
        restringe(verts_cj(CJ['canela_' + l]), so(['coxa_' + l, 'canela_' + l, 'pe_' + l]))
        restringe(verts_cj(CJ['pe_' + l]), so(['canela_' + l, 'pe_' + l, 'artelhos_' + l]))
        restringe(verts_cj(CJ['antepe_' + l], *ARTELHOS[l]), so(['pe_' + l, 'artelhos_' + l]))
        # orelhas e órbitas: cabeça pura
        restringe(verts_cj(CJ['orelha_' + l], CJ['orbita_' + l]), so(['cabeca']))
    restringe(verts_cj(CJ['boca_cima'], CJ['boca_baixo'], CJ['queixo']), so(['cabeca', 'pescoco', 'pescoco2']))
    s = P.sum(1); ruim = s < 1e-4
    if ruim.any():
        # sem peso: copia do vizinho mais próximo com peso
        kd = kdtree.KDTree(int((~ruim).sum())); bons = np.where(~ruim)[0]
        for i in bons: kd.insert(v[i], int(i))
        kd.balance()
        for i in np.where(ruim)[0]: P[i] = P[kd.find(v[i])[1]]
    P /= P.sum(1, keepdims=True)
    # cabeça: tudo acima da linha queixo-nuca é rígido
    ic = ix['cabeca']; q = J['cabeca']
    h = v[:, 2] - (q[2] - 0.065) - (v[:, 1] - (q[1] - 0.088)) * 0.333     # plano do queixo à nuca
    cab = np.array([bool(c & {CJ['cabeca'], CJ['queixo'], CJ['boca_cima'], CJ['boca_baixo'], 2, 3, 4, 5}) for c in vc])
    r = suave01(h, -0.035, 0.012) * cab
    P = P * (1 - r)[:, None]; P[:, ic] += r
    quei = verts_cj(CJ['queixo'], CJ['boca_cima'], CJ['boca_baixo'])
    P[quei] = 0; P[quei, ic] = 1
    # antebraço: a torção cresce do cotovelo ao punho
    for l in 'ED':
        i1, i2 = ix['antebraco_' + l], ix['antebraco2_' + l]
        a, b = J['antebraco_' + l], J['mao_' + l]; e = b - a; L2 = e @ e
        t = np.clip((v - a) @ e / L2, 0, 1); som = P[:, i1] + P[:, i2]
        P[:, i2] = som * suave01(t, 0.12, 0.85); P[:, i1] = som - P[:, i2]
    # um pouco de alisamento fora dos dedos e da cabeça
    fora = np.ones(len(v)); fora[verts_cj(*[x for l in 'ED' for t in DEDOS_CJ[l].values() for x in t])] = 0.25
    fora[cab & (h > 0.0)] = 0; fora[quei] = 0
    P = T.alisar(P, 4, 0.5, fora)
    P[P < 0.004] = 0
    # no máximo 4 influências
    o4 = np.sort(P, 1)[:, -4][:, None]; P[P < o4] = 0
    return P / P.sum(1, keepdims=True)


# ------------------------------------------------------------------ proporções
def alvo_juntas(J, comp, larg_ombro=1.0, larg_quadril=1.0, abre_pe=None):
    """nova posição de cada articulação. comp: escala de comprimento por osso (aceita nome com ou sem _E/_D,
    ou 'dedos'). Mantém os pés no chão."""
    g = lambda n, l='': comp.get(n + l, comp.get(n, 1.0))
    N = {}
    N['quadril'] = J['quadril'].copy()
    col = ['quadril', 'coluna1', 'coluna2', 'peito', 'pescoco'] + (['pescoco2'] if 'pescoco2' in J else []) + ['cabeca', 'topo']
    for a, b in zip(col, col[1:]): N[b] = N[a] + (J[b] - J[a]) * g(a)
    for l in 'ED':
        e = np.array([larg_ombro, 1, 1])
        N['clavicula_' + l] = N['pescoco'] + (J['clavicula_' + l] - J['pescoco']) * np.array([larg_ombro, 1, 1])
        N['braco_' + l] = N['clavicula_' + l] + (J['braco_' + l] - J['clavicula_' + l]) * e
        for a, b in (('braco_', 'antebraco_'), ('antebraco_', 'antebraco2_'), ('antebraco2_', 'mao_')):
            N[b + l] = N[a + l] + (J[b + l] - J[a + l]) * g(a[:-1].replace('2', ''), '_' + l)
        for d in DEDOS:
            ant = 'mao_' + l
            for i in (1, 2, 3, 4):
                n = '%s%d_%s' % (d, i, l)
                k = g('mao', '_' + l) if i == 1 else comp.get('%s%d_%s' % (d, i - 1, l), comp.get('%s%d' % (d, i - 1), comp.get(d, comp.get('dedos', 1.0))))
                N[n] = N[ant] + (J[n] - J[ant]) * k; ant = n
        N['coxa_' + l] = N['quadril'] + (J['coxa_' + l] - J['quadril']) * np.array([larg_quadril, 1, 1])
        for a, b in (('coxa_', 'canela_'), ('canela_', 'pe_'), ('pe_', 'artelhos_'), ('artelhos_', 'artelhos4_')):
            N[b + l] = N[a + l] + (J[b + l] - J[a + l]) * g(a[:-1], '_' + l)
    dz = J['pe_E'][2] * g('pe') - N['pe_E'][2]
    for n in N: N[n] = N[n] + np.array([0, 0, dz])
    return N


def proporcionar(v, P, nomes, ossos, J, N, gross):
    """leva a malha do esqueleto J para o N. gross: {osso: g ou (gx, gy)} escala transversal
    (gx = largura, gy = fundo, em eixos do personagem para tronco/cabeça; radial nos membros)."""
    ix = {n: i for i, n in enumerate(nomes)}
    out = np.zeros_like(v)
    pt = {n: (pai, t) for n, pai, t in ossos}
    for n in nomes:
        i = ix[n]; w = P[:, i]
        m = w > 0
        if not m.any(): continue
        if n == 'raiz':
            out[m] += v[m] * w[m][:, None]; continue
        t = pt[n][1]
        a, b, c, d = J[n], J[t], N[n], N[t]
        base = n[:-2] if n[-2:] in ('_E', '_D') else n
        gr = gross.get(n, gross.get(base, gross.get('dedos', 1.0) if base[:-1] in DEDOS else 1.0))
        gx, gy = gr if isinstance(gr, (tuple, list)) else (gr, gr)
        L0 = np.linalg.norm(b - a); L1 = np.linalg.norm(d - c)
        u0 = (b - a) / L0; u1 = (d - c) / L1
        q0 = Vector(u0).rotation_difference(Vector(u1)); R = np.array(q0.to_matrix())
        x = v[m] - a
        al = x @ u0
        perp = x - al[:, None] * u0
        # eixos transversais: X do mundo e o ortogonal
        ex = np.array([1.0, 0, 0]); ex = norma(ex - (ex @ u0) * u0); ey = np.cross(u0, ex)
        px, py = perp @ ex, perp @ ey
        y = (px * gx)[:, None] * ex + (py * gy)[:, None] * ey + (al * L1 / L0)[:, None] * u0
        out[m] += (y @ R.T + c) * w[m][:, None]
    return out


def mover(v, centro, raio, delta, espelha=True, masc=None):
    """pincel de agarrar: desloca com queda suave em volta do centro (raio pode ser vetor)"""
    v = np.asarray(v, float); out = v.copy()
    lados = [(np.array(centro, float), np.array(delta, float))]
    if espelha and abs(centro[0]) > 1e-4: lados.append((lados[0][0] * [-1, 1, 1], lados[0][1] * [-1, 1, 1]))
    r = np.array(raio, float) * np.ones(3)
    for c, dl in lados:
        q = np.linalg.norm((v - c) / r, axis=1)
        k = np.where(q < 1, (1 - q ** 2) ** 2, 0)
        if masc is not None: k = k * masc
        out += k[:, None] * dl
    return out


def escalar_em(v, centro, raio, esc, espelha=True, masc=None):
    """pincel de escala local em volta do centro"""
    v = np.asarray(v, float); out = v.copy()
    lados = [np.array(centro, float)]
    if espelha and abs(centro[0]) > 1e-4: lados.append(lados[0] * [-1, 1, 1])
    r = np.array(raio, float) * np.ones(3); e = np.array(esc, float) * np.ones(3) - 1
    for c in lados:
        q = np.linalg.norm((v - c) / r, axis=1)
        k = np.where(q < 1, (1 - q ** 2) ** 2, 0)
        if masc is not None: k = k * masc
        out += k[:, None] * (v - c) * e
    return out
