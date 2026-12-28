"""Biblioteca dos modelos modC da Fita 02 (hotel, conjunto, ginásio, jardim e crisálida). Blender 5.0.

Eixos do Blender: x = direita de quem olha de frente, frente = -Y, z = cima. O .glb sai com a frente em +Z do Godot.
Toda geometria é um G (vértices + faces em numpy), então repetir, espelhar e juntar é barato. Um Modelo junta os G
por objeto (nó) e material, põe a base no chão, centra em XZ e exporta.

  blender -b --python tools/fita02/blender/modC_hotel.py -- f02_lustre,f02_telefone     (sem nomes = todos)
"""
import bpy, bmesh, functools, math, os, struct, json, subprocess, sys, time
import numpy as np
from mathutils import Matrix, Vector, Quaternion, geometry

AQUI = os.path.dirname(os.path.abspath(__file__)).replace("\\", "/")
RAIZ = os.path.normpath(os.path.join(AQUI, "../../..")).replace("\\", "/")
MOD = RAIZ + "/assets/fita02/mod"
TEXPH = RAIZ + "/assets/fita02/ph/tex/"
FONTES = RAIZ + "/assets/fonts/"
TMP = os.environ.get("MODC_TMP", "C:/dm-work/f02/ajud/modC").replace("\\", "/")
PY312 = os.environ.get("MODC_PY", "C:/Python312/python.exe")
os.makedirs(TMP + "/tex", exist_ok=True)
TAU = math.tau
rng = np.random.default_rng(12)


def semente(n):
    global rng
    rng = np.random.default_rng(n)
    return rng


# ------------------------------------------------------------------------------------------- materiais
NOMES = []          # nome do material por índice
_FEITOS = {}        # nome -> bpy material com imagem própria


def mid(nome):
    if nome not in NOMES: NOMES.append(nome)
    return NOMES.index(nome)


def _lin(c): c = np.asarray(c, float); return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
def _srgb(c): c = np.clip(np.asarray(c, float), 0, 1); return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)
def _hex(h): h = h.lstrip("#"); return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
def _pra_hex(c): return "%02x%02x%02x" % tuple(int(round(float(v) * 255)) for v in np.clip(c, 0, 1))


@functools.lru_cache(None)
def media(tex):
    im = bpy.data.images.load(TEXPH + tex + "_diff.jpg")
    px = np.empty(len(im.pixels), np.float32); im.pixels.foreach_get(px)
    c = _lin(px.reshape(-1, 4)[::7, :3]).mean(0); bpy.data.images.remove(im)
    return c


def ph(tex, metros, cor=None, rug=1.0, metal=0.0, tinta=None):
    """Receita de PBR do Poly Haven. cor = cor final desejada (calcula a tinta); tinta = multiplicador direto."""
    if cor is not None: tinta = _pra_hex(_srgb(_lin(_hex(cor)) / np.maximum(media(tex), 1e-3)))
    return "ph|%s|%s|%s|%s|%s" % (tex, _n(metros), tinta or "ffffff", _n(rug), _n(metal))


def liso(cor, rug=0.5, metal=0.0, brilho=0.0): return "liso|%s|%s|%s|%s" % (cor, _n(rug), _n(metal), _n(brilho))
def vidro(cor): return "vidro|" + cor
def _n(x): return ("%.3f" % x).rstrip("0").rstrip(".") or "0"


def mat_img(nome, png, rug=0.7, metal=0.0, alfa=None, brilho=0.0, normal=None, orm=None, dois_lados=False, escala_n=1.0):
    """Material com textura própria embutida (o nome não pode ter '|'). alfa: None | 'recorte' | 'mistura'."""
    m = bpy.data.materials.new(nome)
    nt = m.node_tree; bs = nt.nodes["Principled BSDF"]
    t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(png, check_existing=True)
    nt.links.new(t.outputs["Color"], bs.inputs["Base Color"])
    bs.inputs["Roughness"].default_value = rug; bs.inputs["Metallic"].default_value = metal
    if alfa:
        if alfa == "recorte":
            r = nt.nodes.new("ShaderNodeMath"); r.operation = "GREATER_THAN"; r.inputs[1].default_value = 0.4
            nt.links.new(t.outputs["Alpha"], r.inputs[0]); nt.links.new(r.outputs[0], bs.inputs["Alpha"])
        else: nt.links.new(t.outputs["Alpha"], bs.inputs["Alpha"])
    if brilho > 0:
        nt.links.new(t.outputs["Color"], bs.inputs["Emission Color"]); bs.inputs["Emission Strength"].default_value = brilho
    if normal:
        n = nt.nodes.new("ShaderNodeTexImage"); n.image = bpy.data.images.load(normal, check_existing=True); n.image.colorspace_settings.name = "Non-Color"
        nm = nt.nodes.new("ShaderNodeNormalMap"); nm.inputs["Strength"].default_value = escala_n
        nt.links.new(n.outputs["Color"], nm.inputs["Color"]); nt.links.new(nm.outputs["Normal"], bs.inputs["Normal"])
    if orm:
        o = nt.nodes.new("ShaderNodeTexImage"); o.image = bpy.data.images.load(orm, check_existing=True); o.image.colorspace_settings.name = "Non-Color"
        s = nt.nodes.new("ShaderNodeSeparateColor"); nt.links.new(o.outputs["Color"], s.inputs["Color"])
        nt.links.new(s.outputs["Green"], bs.inputs["Roughness"]); nt.links.new(s.outputs["Blue"], bs.inputs["Metallic"])
        g = _grupo_gltf(); gn = nt.nodes.new("ShaderNodeGroup"); gn.node_tree = g; nt.links.new(s.outputs["Red"], gn.inputs["Occlusion"])
    m.use_backface_culling = not dois_lados
    _FEITOS[nome] = m
    return nome


def _grupo_gltf():
    g = bpy.data.node_groups.get("glTF Material Output")
    if g is None:
        g = bpy.data.node_groups.new("glTF Material Output", "ShaderNodeTree")
        g.interface.new_socket("Occlusion", in_out="INPUT", socket_type="NodeSocketFloat")
    return g


def _material(nome):
    if nome in _FEITOS: return _FEITOS[nome]
    m = bpy.data.materials.get(nome) or bpy.data.materials.new(nome)
    bs = m.node_tree.nodes["Principled BSDF"]; p = nome.split("|")
    if p[0] == "ph":
        c = np.clip(media(p[1]) * _lin(_hex(p[3])), 0, 1); bs.inputs["Base Color"].default_value = (*c, 1)
        bs.inputs["Roughness"].default_value = 0.7; bs.inputs["Metallic"].default_value = float(p[5])
    elif p[0] == "liso":
        c = _lin(_hex(p[1])); bs.inputs["Base Color"].default_value = (*c, 1); bs.inputs["Roughness"].default_value = float(p[2])
        bs.inputs["Metallic"].default_value = float(p[3])
        if float(p[4]) > 0: bs.inputs["Emission Color"].default_value = (*c, 1); bs.inputs["Emission Strength"].default_value = float(p[4])
    elif p[0] == "vidro":
        bs.inputs["Base Color"].default_value = (*_lin(_hex(p[1][:6])), 1); bs.inputs["Alpha"].default_value = int(p[1][6:8], 16) / 255
        bs.inputs["Roughness"].default_value = 0.06
    else: bs.inputs["Base Color"].default_value = (0.02, 0.025, 0.025, 1); bs.inputs["Roughness"].default_value = 0.2
    m.use_backface_culling = p[0] != "vidro"
    return m


# paleta que se repete (hotel e casa)
def madeira(cor="4a2a18", metros=0.9, rug=0.75, tex="dark_wood"): return ph(tex, metros, cor, rug)
LATAO = liso("b98a3e", 0.3, 0.85)
LATAO_V = liso("8a6a34", 0.42, 0.8)
CROMO = liso("c9ccd0", 0.16, 0.9)
ACO = ph("metal_plate_02", 0.6, "8d9092", 0.7, 0.75)
FERRO = ph("metal_plate_02", 0.5, "26282a", 0.8, 0.55)
PRETO = liso("141416", 0.35)
BORRACHA = liso("1b1b1c", 0.85)
AMPOLA = "liso|ffd79a|0.3|0|3"


# ------------------------------------------------------------------------------------------- geometria
class G:
    """v (N,3); lp = índices de todas as faces em sequência; n = lados de cada face; m = material por face; uv por canto."""
    __slots__ = ("v", "lp", "n", "m", "uv")

    def __init__(s, v, faces=None, lp=None, n=None, m=None, uv=None):
        s.v = np.asarray(v, float).reshape(-1, 3)
        if faces is not None:
            n = [len(f) for f in faces]; lp = [i for f in faces for i in f]
        s.lp = np.asarray(lp, np.int64); s.n = np.asarray(n, np.int64)
        s.m = np.full(len(s.n), -1, np.int64) if m is None else np.asarray(m, np.int64)
        s.uv = None if uv is None else np.asarray(uv, float).reshape(-1, 2)

    def copia(s): return G(s.v.copy(), lp=s.lp.copy(), n=s.n.copy(), m=s.m.copy(), uv=None if s.uv is None else s.uv.copy())

    def mat(s, nome): g = s.copia(); g.m[:] = mid(nome); return g

    def t(s, M):
        """Matriz 4x4 (mathutils ou numpy). Espelho inverte as faces."""
        M = np.array(M, float); g = s.copia(); g.v = s.v @ M[:3, :3].T + M[:3, 3]
        return g.inverter() if np.linalg.det(M[:3, :3]) < 0 else g

    def mv(s, x=0, y=0, z=0): g = s.copia(); g.v = s.v + np.array([x, y, z], float); return g
    def rx(s, a): return s.t(Matrix.Rotation(math.radians(a), 4, "X"))
    def ry(s, a): return s.t(Matrix.Rotation(math.radians(a), 4, "Y"))
    def rz(s, a): return s.t(Matrix.Rotation(math.radians(a), 4, "Z"))
    def esc(s, x, y=None, z=None): y = x if y is None else y; z = x if z is None else z; return s.t(Matrix.Diagonal((x, y, z, 1)))
    def esp(s, eixo="x"): return s.esc(*[-1 if e == eixo else 1 for e in "xyz"])

    def inverter(s):
        g = s.copia(); f0 = np.repeat(np.cumsum(s.n) - s.n, s.n); k = np.arange(len(s.lp)) - f0; idx = f0 + np.repeat(s.n, s.n) - 1 - k
        g.lp = s.lp[idx]
        if s.uv is not None: g.uv = s.uv[idx]
        return g

    def df(s, fn):
        """Deforma: fn(x, y, z) -> (x, y, z)."""
        g = s.copia(); g.v = np.stack(np.broadcast_arrays(*fn(*s.v.T)), 1).astype(float); return g

    def __add__(s, o): return junta([s, o])
    @property
    def cx(s): return s.v.min(0), s.v.max(0)
    @property
    def tris(s): return int((s.n - 2).sum())

    def chao(s): return s.mv(z=-s.v[:, 2].min())

    def bm(s):
        me = s.mesh(); b = bmesh.new(); b.from_mesh(me); bpy.data.meshes.remove(me); return b

    def mesh(s, nome="g", materiais=False):
        me = bpy.data.meshes.new(nome); nv, nl, nf = len(s.v), len(s.lp), len(s.n)
        me.vertices.add(nv); me.loops.add(nl); me.polygons.add(nf)
        me.vertices.foreach_set("co", s.v.astype(np.float32).ravel()); me.loops.foreach_set("vertex_index", s.lp.astype(np.int32))
        me.polygons.foreach_set("loop_start", (np.cumsum(s.n) - s.n).astype(np.int32))
        if s.uv is not None:
            l = me.uv_layers.new(name="UVMap"); l.uv.foreach_set("vector", s.uv.astype(np.float32).ravel())
        if materiais:
            usados = sorted(set(s.m.tolist()))
            for u in usados: me.materials.append(_material(NOMES[u]))
            me.polygons.foreach_set("material_index", np.searchsorted(usados, s.m).astype(np.int32))
        else: me.polygons.foreach_set("material_index", np.maximum(s.m, 0).astype(np.int32))
        me.update(calc_edges=True); return me


def de_mesh(me, com_mat=True):
    v = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("co", v)
    lp = np.empty(len(me.loops), np.int32); me.loops.foreach_get("vertex_index", lp)
    n = np.empty(len(me.polygons), np.int32); me.polygons.foreach_get("loop_total", n)
    m = np.empty(len(me.polygons), np.int32); me.polygons.foreach_get("material_index", m)
    uv = None
    if me.uv_layers:
        uv = np.empty(len(me.loops) * 2, np.float32); me.uv_layers.active.uv.foreach_get("vector", uv)
    return G(v.astype(float).reshape(-1, 3), lp=lp, n=n, m=m if com_mat else None, uv=uv)


def de_bm(b, livre=True, com_mat=False):
    me = bpy.data.meshes.new("b"); b.to_mesh(me); g = de_mesh(me, com_mat); bpy.data.meshes.remove(me)
    if livre: b.free()
    return g


def junta(gs):
    gs = [g for g in gs if g is not None and len(g.v)]
    off = np.cumsum([0] + [len(g.v) for g in gs[:-1]]); tem = any(g.uv is not None for g in gs)
    return G(np.concatenate([g.v for g in gs]), lp=np.concatenate([g.lp + o for g, o in zip(gs, off)]), n=np.concatenate([g.n for g in gs]),
             m=np.concatenate([g.m for g in gs]),
             uv=np.concatenate([g.uv if g.uv is not None else np.zeros((len(g.lp), 2)) for g in gs]) if tem else None)


def repetir(g, onde):
    """onde = lista de (x,y,z) ou matrizes."""
    return junta([g.mv(*o) if len(o) == 3 and not hasattr(o, "row") and np.ndim(o) == 1 else g.t(o) for o in onde])


def roda(g, n, eixo="z", ini=0.0, total=360.0):
    return junta([getattr(g, "r" + eixo)(ini + total * i / n) for i in range(n)])


def evaluar(g, mods, cena_extra=()):
    """Passa G por modificadores do Blender. mods = [(tipo, {params})]."""
    ob = bpy.data.objects.new("tmp", g.mesh()); bpy.context.scene.collection.objects.link(ob)
    for i, (tipo, ps) in enumerate(mods):
        md = ob.modifiers.new("m%d" % i, tipo)
        for k, v in ps.items(): setattr(md, k, v)
    dg = bpy.context.evaluated_depsgraph_get(); ev = ob.evaluated_get(dg); me = ev.to_mesh()
    r = de_mesh(me); ev.to_mesh_clear(); old = ob.data
    bpy.data.objects.remove(ob); bpy.data.meshes.remove(old)
    return r


def subd(g, n=1, simples=False): return evaluar(g, [("SUBSURF", dict(levels=n, subdivision_type="SIMPLE" if simples else "CATMULL_CLARK"))])


def corta(a, b, op="DIFFERENCE"):
    """Booleana. As faces novas herdam o material do cortador (b.m)."""
    oa = bpy.data.objects.new("a", a.mesh()); ob = bpy.data.objects.new("b", b.mesh()); sc = bpy.context.scene.collection
    n = int(max(a.m.max(), b.m.max(), 0)) + 1
    for o in (oa, ob):
        for i in range(n): o.data.materials.append(bpy.data.materials.get("_s%d" % i) or bpy.data.materials.new("_s%d" % i))
        sc.objects.link(o)
    md = oa.modifiers.new("x", "BOOLEAN"); md.operation = op; md.object = ob; md.solver = "EXACT"; md.use_self = False
    try: md.material_mode = "TRANSFER"
    except Exception: pass
    dg = bpy.context.evaluated_depsgraph_get(); ev = oa.evaluated_get(dg); me = ev.to_mesh(); r = de_mesh(me)
    nomes = [m.name if m else "" for m in me.materials]
    if nomes: r.m = np.array([int(nomes[i][2:]) if i < len(nomes) and nomes[i].startswith("_s") else 0 for i in r.m])
    ev.to_mesh_clear()
    if (a.m < 0).all() and (b.m < 0).all(): r.m[:] = -1
    for o in (oa, ob): d = o.data; bpy.data.objects.remove(o); bpy.data.meshes.remove(d)
    return r


# ---- sólidos
@functools.lru_cache(4096)
def _caixa(x, y, z, r, seg):
    b = bmesh.new(); bmesh.ops.create_cube(b, size=1.0); bmesh.ops.scale(b, vec=(x, y, z), verts=b.verts)
    r = min(r, 0.49 * min(x, y, z))
    if r > 1e-5 and seg > 0: bmesh.ops.bevel(b, geom=b.edges[:], offset=r, offset_type="OFFSET", segments=seg, profile=0.5, affect="EDGES", clamp_overlap=True)
    return de_bm(b)


def caixa(x, y, z, r=0.004, seg=2, em=(0, 0, 0), base=False):
    """Caixa com quinas arredondadas. em = centro (ou centro da base, com base=True)."""
    g = _caixa(round(x, 5), round(y, 5), round(z, 5), round(r, 5), seg)
    return g.mv(em[0], em[1], em[2] + (z / 2 if base else 0))


def suaviza(pts, sub=6, fechado=False):
    """Catmull-Rom centrípeta por pontos 2D ou 3D (última coluna pode ser raio)."""
    P = np.asarray(pts, float); n = len(P)
    if n < 3: return P
    out = []
    for i in range(n if fechado else n - 1):
        p0 = P[(i - 1) % n] if fechado or i > 0 else 2 * P[0] - P[1]; p1 = P[i]; p2 = P[(i + 1) % n]
        p3 = P[(i + 2) % n] if fechado or i + 2 < n else 2 * P[-1] - P[-2]
        for k in range(sub):
            t = k / sub
            out.append(0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3))
    if not fechado: out.append(P[-1])
    return np.array(out)


def torno(perfil, seg=32, ang=360.0, sub=0, uv=False):
    """Gira o perfil [(r, z)...] em volta de z. Raio 0 nas pontas fecha em polo. sub = suaviza o perfil."""
    P = np.asarray(perfil, float)
    if sub: P = suaviza(P, sub)
    P[:, 0] = np.maximum(P[:, 0], 0); cheio = abs(ang) >= 359.9; na = seg if cheio else seg + 1
    a = np.radians(ang) * np.arange(na) / seg; ca, sa = np.cos(a), np.sin(a); v = []; idx = []; faces = []; uvs = []
    comp = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]); comp /= max(comp[-1], 1e-9)
    for r, z in P:
        if r < 1e-6: idx.append([len(v)] * na); v.append((0, 0, z))
        else: idx.append(list(range(len(v), len(v) + na))); v.extend(zip(r * ca, r * sa, [z] * na))
    for i in range(len(P) - 1):
        for k in range(seg):
            j = (k + 1) % na if cheio else k + 1
            q = [idx[i][k], idx[i][j], idx[i + 1][j], idx[i + 1][k]]; u = [(k / seg, comp[i]), ((k + 1) / seg, comp[i]), ((k + 1) / seg, comp[i + 1]), (k / seg, comp[i + 1])]
            q2 = []; u2 = []
            for a_, b_ in zip(q, u):
                if not q2 or a_ != q2[-1]: q2.append(a_); u2.append(b_)
            if q2[0] == q2[-1]: q2.pop(); u2.pop()
            if len(q2) > 2: faces.append(q2); uvs.extend(u2)
    return G(v, faces, uv=uvs if uv else None)


def cil(r, h, seg=32, r2=None, b=0.003, bs=2, em=(0, 0, 0)):
    """Cilindro ou cone em pé com quinas arredondadas; em = centro da base."""
    r2 = r if r2 is None else r2; b = min(b, h * 0.45, max(r, r2) * 0.45); p = [(0, 0)]
    if b > 0:
        for i in range(bs + 1): a = math.pi / 2 * i / bs; p.append((max(r - b + b * math.sin(a), 0), b - b * math.cos(a)))
        for i in range(bs + 1): a = math.pi / 2 * i / bs; p.append((max(r2 - b + b * math.cos(a), 0), h - b + b * math.sin(a)))
    else: p += [(r, 0), (r2, h)]
    p.append((0, h)); return torno(p, seg).mv(*em)


def esfera(r, seg=24, aneis=12, em=(0, 0, 0), esc=(1, 1, 1)):
    p = [(r * math.sin(math.pi * i / aneis), -r * math.cos(math.pi * i / aneis)) for i in range(aneis + 1)]
    p[0] = (0, -r); p[-1] = (0, r); return torno(p, seg).esc(*esc).mv(*em)


def anel(R, r, seg=40, lados=10, ang=360.0):
    """Toro deitado (eixo z)."""
    a = np.radians(ang) * np.arange(seg + (ang < 359.9)) / seg
    return tubo(np.stack([R * np.cos(a), R * np.sin(a), a * 0], 1), r, lados, fechado=ang >= 359.9)


def _quadros(P, fechado):
    n = len(P); T = np.empty_like(P)
    if fechado: T[:] = np.roll(P, -1, 0) - np.roll(P, 1, 0)
    else: T[1:-1] = P[2:] - P[:-2]; T[0] = P[1] - P[0]; T[-1] = P[-1] - P[-2]
    T /= np.maximum(np.linalg.norm(T, axis=1, keepdims=True), 1e-12)
    u = np.cross(T[0], [0, 0, 1.0]); u = np.cross(T[0], [0, 1.0, 0]) if np.linalg.norm(u) < 1e-3 else u; u /= np.linalg.norm(u)
    U = [u]
    for i in range(1, n):
        w = U[-1] - T[i] * np.dot(U[-1], T[i]); l = np.linalg.norm(w); U.append(w / l if l > 1e-9 else U[-1])
    U = np.array(U); W = np.cross(T, U)
    if fechado:    # distribui a torção que sobra
        u = U[-1] - T[0] * np.dot(U[-1], T[0]); u /= np.linalg.norm(u); a = math.atan2(np.dot(np.cross(U[0], u), T[0]), np.dot(U[0], u))
        g = -a * np.arange(n) / n; U, W = U * np.cos(g)[:, None] + W * np.sin(g)[:, None], W * np.cos(g)[:, None] - U * np.sin(g)[:, None]
    return T, U, W


def tubo(pts, r, lados=8, sub=0, fechado=False, tampas=True, perfil=None, uv=False, giro=0.0):
    """Varre um círculo (ou perfil 2D) pela curva. r = número ou lista por ponto. sub = suaviza a curva."""
    P = np.asarray(pts, float); R = np.broadcast_to(np.asarray(r, float), (len(P),)).copy()
    if sub: Q = suaviza(np.column_stack([P, R]), sub, fechado); P, R = Q[:, :3], Q[:, 3]
    T, U, W = _quadros(P, fechado); n = len(P)
    if perfil is None: a = TAU * np.arange(lados) / lados + giro; C = np.stack([np.cos(a), np.sin(a)], 1)
    else: C = np.asarray(perfil, float); lados = len(C)
    v = (P[:, None] + R[:, None, None] * (C[None, :, :1] * U[:, None] + C[None, :, 1:] * W[:, None])).reshape(-1, 3)
    m = n if fechado else n - 1; i = np.arange(m)[:, None] * lados; k = np.arange(lados)[None]; k2 = (k + 1) % lados; i2 = (np.arange(m)[:, None] + 1) % n * lados
    f = np.stack([i + k, i + k2, i2 + k2, i2 + k], -1).reshape(-1, 4); faces = f.tolist(); uvs = None
    if uv:
        d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]); d = d / max(d[-1], 1e-9); uvs = []
        for a_ in range(m):
            for b_ in range(lados): uvs += [(b_ / lados, d[a_]), ((b_ + 1) / lados, d[a_]), ((b_ + 1) / lados, d[min(a_ + 1, n - 1)]), (b_ / lados, d[min(a_ + 1, n - 1)])]
    if tampas and not fechado:
        faces.append(list(range(lados))[::-1]); faces.append(list(range((n - 1) * lados, n * lados)))
        if uv: uvs += [(0, 0)] * (2 * lados)
    return G(v, faces, uv=uvs)


def _area2(p): p = np.asarray(p, float); q = np.roll(p, -1, 0); return 0.5 * float((p[:, 0] * q[:, 1] - q[:, 0] * p[:, 1]).sum())


def prisma(poli, h, r=0.0, seg=2, furos=(), base=True):
    """Polígono no plano XY (com furos) extrudado em z, com bisel nas duas bordas."""
    aneis = [list(map(tuple, poli if _area2(poli) > 0 else poli[::-1]))] + [list(map(tuple, f if _area2(f) < 0 else f[::-1])) for f in furos]
    b = bmesh.new(); todas = [p for a in aneis for p in a]; vb = [b.verts.new((p[0], p[1], 0)) for p in todas]; vt = [b.verts.new((p[0], p[1], h)) for p in todas]
    if len(aneis) == 1: b.faces.new(vb[::-1]); b.faces.new(vt)
    else:
        for t in geometry.tessellate_polygon([[Vector((p[0], p[1], 0)) for p in a] for a in aneis]):
            if len(set(t)) < 3: continue
            n = (vb[t[1]].co - vb[t[0]].co).cross(vb[t[2]].co - vb[t[0]].co).z
            if abs(n) < 1e-14: continue
            t = t if n > 0 else t[::-1]
            try: b.faces.new([vt[i] for i in t]); b.faces.new([vb[i] for i in t[::-1]])
            except ValueError: pass
    k = 0; bordas = []
    for a in aneis:
        n = len(a)
        for i in range(n):
            j = (i + 1) % n; f = b.faces.new([vb[k + i], vb[k + j], vt[k + j], vt[k + i]]); bordas += [f.edges[0], f.edges[2]]
        k += n
    if r > 0:
        if len(aneis) > 1: bmesh.ops.join_triangles(b, faces=[f for f in b.faces if len(f.verts) == 3], angle_face_threshold=0.01, angle_shape_threshold=3.14, cmp_seam=False, cmp_sharp=False, cmp_uvs=False, cmp_vcols=False, cmp_materials=False)
        b.edges.ensure_lookup_table(); bs = [e for e in b.edges if len(e.link_faces) == 2 and abs(e.link_faces[0].normal.z - e.link_faces[1].normal.z) > 0.5 or not e.is_manifold]
        b.normal_update(); bs = [e for e in b.edges if len(e.link_faces) == 2 and (abs(e.link_faces[0].normal.z) > 0.9) != (abs(e.link_faces[1].normal.z) > 0.9)]
        bmesh.ops.bevel(b, geom=bs, offset=r, offset_type="OFFSET", segments=seg, profile=0.5, affect="EDGES", clamp_overlap=True)
    return de_bm(b)


def ret(w, h, r=0.0, n=4, c=(0, 0)):
    """Retângulo 2D com cantos redondos (anti-horário)."""
    x, y = w / 2, h / 2
    if r <= 0: return [(c[0] + a, c[1] + b) for a, b in ((-x, -y), (x, -y), (x, y), (-x, y))]
    r = min(r, x * 0.999, y * 0.999); out = []
    for cx_, cy_, a0 in ((x - r, -y + r, -90), (x - r, y - r, 0), (-x + r, y - r, 90), (-x + r, -y + r, 180)):
        for i in range(n + 1): a = math.radians(a0 + 90 * i / n); out.append((c[0] + cx_ + r * math.cos(a), c[1] + cy_ + r * math.sin(a)))
    return out


def circ(r, n=24, c=(0, 0), a0=0.0): return [(c[0] + r * math.cos(a0 + TAU * i / n), c[1] + r * math.sin(a0 + TAU * i / n)) for i in range(n)]


def friso(caminho, perfil, fechado=False, normal=(0, 0, 1)):
    """Moldura com quina em meia-esquadria. caminho 3D num plano de normal dada; perfil = [(para fora, para cima)...]
    em volta (anti-horário). 'para fora' = direita de quem anda pelo caminho."""
    P = np.asarray(caminho, float); N = np.asarray(normal, float); N /= np.linalg.norm(N); n = len(P); C = np.asarray(perfil, float); L = len(C); v = []
    def lado(a, b): d = b - a; d = d / np.linalg.norm(d); return np.cross(d, N)
    for i in range(n):
        l = []
        if fechado or i > 0: l.append(lado(P[i - 1], P[i]))
        if fechado or i < n - 1: l.append(lado(P[i], P[(i + 1) % n]))
        m = sum(l) / len(l); m = m / max(np.dot(m, m), 1e-9) if len(l) == 2 else m
        if len(l) == 2: m = (l[0] + l[1]) / max(1 + float(np.dot(l[0], l[1])), 1e-6)
        for a, b in C: v.append(P[i] + m * a + N * b)
    faces = []; q = n if fechado else n - 1
    for i in range(q):
        j = (i + 1) % n
        for k in range(L): k2 = (k + 1) % L; faces.append((i * L + k, i * L + k2, j * L + k2, j * L + k))
    if not fechado: faces.append(tuple(range(L))[::-1]); faces.append(tuple(range((n - 1) * L, n * L)))
    g = G(v, faces); return g if _fora(g) else g.inverter()


def _fora(g):
    """Volume com sinal positivo = faces para fora."""
    vol = 0.0; ini = np.cumsum(g.n) - g.n
    for k in range(3, int(g.n.max()) + 1 if len(g.n) else 3): pass
    for a, n in zip(ini, g.n):
        p = g.v[g.lp[a:a + n]]; q = np.cross(p[1:-1], p[2:]) if n > 2 else None
        vol += float((np.broadcast_to(p[0], q.shape) * q).sum())
    return vol > 0


PERFIL_CORNIJA = [(0, 0), (0.25, 0), (0.3, 0.12), (0.34, 0.3), (0.5, 0.46), (0.74, 0.55), (0.88, 0.7), (0.9, 0.82), (1, 0.84), (1, 1), (0, 1)]
PERFIL_RODAPE = [(0, 0), (1, 0), (1, 0.62), (0.8, 0.7), (0.62, 0.74), (0.5, 0.86), (0.4, 0.94), (0.2, 1), (0, 1)]
PERFIL_FILETE = [(0, 0), (0.45, 0.02), (0.85, 0.2), (1, 0.5), (0.85, 0.8), (0.45, 0.98), (0, 1)]
def perfil(p, larg, alt): return [(a * larg, b * alt) for a, b in p]


def quadro(w, h, larg, esp, r=0.003, em=(0, 0, 0), sobre=None):
    """Quadro retangular em pé (plano XZ, frente -Y), centro em 'em': 4 ripas em meia-esquadria com bisel. w, h = medida de fora."""
    p = sobre or [(0, 0), (0, esp - r), (r, esp), (larg - r, esp), (larg, esp - r), (larg, 0)]
    c = [(-w / 2, 0, -h / 2), (-w / 2, 0, h / 2), (w / 2, 0, h / 2), (w / 2, 0, -h / 2)]
    g = friso(c, p, True, (0, -1, 0)); m0, m1 = g.cx
    if m1[0] - m0[0] > w + 1e-4: g = friso(c[::-1], p, True, (0, -1, 0))
    return g.mv(*em)


def almofadado(w, h, esp=0.02, larg=0.09, vao=0.012, fundo=0.008, em=(0, 0, 0)):
    """Painel de porta de armário com almofada: quadro + placa chanfrada recuada. Plano XZ, frente -Y, costas em y=0."""
    q = quadro(w, h, larg, esp); wi, hi = w - 2 * larg, h - 2 * larg
    p = [(-wi / 2, -hi / 2), (wi / 2, -hi / 2), (wi / 2, hi / 2), (-wi / 2, hi / 2)]
    ch = min(0.035, wi * 0.22, hi * 0.22); z0, z1 = esp - fundo - 0.006, esp - 0.003; v = []; faces = []
    for (x, y), e in ((None, None),) if False else [(q_, 0) for q_ in p]: v.append((x, -z0, y))
    for x, y in p: v.append((x - math.copysign(vao, x), -z0, y - math.copysign(vao, y)))
    for x, y in p: v.append((x - math.copysign(vao + ch, x), -z1, y - math.copysign(vao + ch, y)))
    for a in (0, 4):
        for i in range(4): j = (i + 1) % 4; faces.append((a + i, a + j, a + 4 + j, a + 4 + i))
    faces.append((8, 9, 10, 11)); return (q + G(v, faces)).mv(*em)


def grade(fn, nu, nv, fecha_u=False, uv=True):
    """Superfície paramétrica: fn(u, v) com matrizes 0..1 -> (x, y, z)."""
    U, V = np.meshgrid(np.linspace(0, 1, nu + 1)[:nu + (not fecha_u)], np.linspace(0, 1, nv + 1), indexing="ij")
    X = np.stack(np.broadcast_arrays(*fn(U, V)), -1).astype(float); a = X.shape[0]; b = nv + 1
    i, j = np.meshgrid(np.arange(nu), np.arange(nv), indexing="ij"); i2 = (i + 1) % a
    f = np.stack([i * b + j, i2 * b + j, i2 * b + j + 1, i * b + j + 1], -1).reshape(-1, 4)
    uvs = None
    if uv: uvs = np.stack([np.stack([p, q], -1) for p, q in ((i / nu, j / nv), ((i + 1) / nu, j / nv), ((i + 1) / nu, (j + 1) / nv), (i / nu, (j + 1) / nv))], -2).reshape(-1, 2)
    return G(X.reshape(-1, 3), lp=f.ravel(), n=np.full(len(f), 4), uv=uvs)


def normais(g):
    """Normal por vértice (média pelas áreas)."""
    N = np.zeros_like(g.v); ini = np.cumsum(g.n) - g.n
    for n in np.unique(g.n):
        F = g.lp[(ini[g.n == n])[:, None] + np.arange(n)]; p = g.v[F]; c = p - p.mean(1, keepdims=True); f = np.cross(c, np.roll(c, -1, 1)).sum(1)
        for k in range(n): np.add.at(N, F[:, k], f)
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)


def engrossar(g, esp, lado=0.0):
    """Casca com espessura. lado: 0 = só para dentro (contra a normal), 1 = só para fora, 0.5 = meio a meio."""
    return evaluar(g, [("SOLIDIFY", dict(thickness=esp, offset=-1 + 2 * lado, use_even_offset=False, use_rim=True, use_quality_normals=True))])


def solda(g, d=1e-5):
    neg = g.m.max() < 0 if len(g.m) else True; b = g.bm(); bmesh.ops.remove_doubles(b, verts=b.verts, dist=d); r = de_bm(b, com_mat=True)
    if neg: r.m[:] = -1
    return r


def almofada(w, d, h, cheia=0.55, n=2, vinco=0.0, em=(0, 0, 0)):
    """Almofada/estofado: caixa subdividida que estufa no meio; costura no contorno sai do vinco."""
    g = subd(_caixa(1, 1, 1, 0, 0), 3, True)
    def f(x, y, z):
        u, v, t = x * 2, y * 2, z * 2; e = np.clip(1 - np.maximum(np.abs(u), np.abs(v)) ** 6, 0, 1)
        k = (1 - np.abs(u) ** 2.6) * (1 - np.abs(v) ** 2.6); s = np.sign(t)
        r = 1 - 0.06 * np.abs(t) ** 4
        return u * w / 2 * r, v * d / 2 * r, t * h / 2 * (0.62 + cheia * np.clip(k, 0, 1) ** 0.45)
    return subd(g.df(f), max(n - 1, 0) or 1).mv(*em)


@functools.lru_cache(256)
def _fonte(arq): return bpy.data.fonts.load(arq if "/" in arq else FONTES + arq + ".ttf")


def texto(t, alt=0.1, esp=0.01, fonte="Oswald", bisel=0.0, alinha="CENTER", res=3, esparso=1.0):
    """Letras em relevo no plano XZ, frente -Y, apoiadas em y=0 e centradas em z. alt = altura das maiúsculas (aprox.)."""
    c = bpy.data.curves.new("t", "FONT"); c.body = t; c.font = _fonte(fonte); c.size = 1; c.align_x = alinha; c.align_y = "CENTER"; c.resolution_u = res
    c.space_character = esparso; c.fill_mode = "BOTH" if esp > 0 else "FRONT"
    o = bpy.data.objects.new("t", c); bpy.context.scene.collection.objects.link(o); dg = bpy.context.evaluated_depsgraph_get()
    H = c.copy(); H.body = "H"; oh = bpy.data.objects.new("h", H); bpy.context.scene.collection.objects.link(oh); dg.update()
    m = oh.evaluated_get(dg).to_mesh(); cap = max(v.co.y for v in m.vertices) - min(v.co.y for v in m.vertices); oh.evaluated_get(dg).to_mesh_clear()
    k = alt / cap; c.extrude = esp / k / 2; c.bevel_depth = bisel / k; c.bevel_resolution = 1; dg.update()
    e = o.evaluated_get(dg); me = e.to_mesh(); g = de_mesh(me, False); e.to_mesh_clear(); g.uv = None
    for x in (o, oh): d = x.data; bpy.data.objects.remove(x); bpy.data.curves.remove(d)
    g = solda(g, 1e-4); g.m[:] = -1
    g.v *= k; return g.rx(90).mv(y=-g.v[:, 2].max())


def uv_plano(g, eixos="xz", caixa_=None):
    """UV por projeção: eixos 'xz' = frente. Cobre 0..1 na caixa (u0, v0, u1, v1) ou na própria medida."""
    a, b = ("xyz".index(e) for e in eixos); p = g.v[:, (a, b)]; lo, hi = (p.min(0), p.max(0)) if caixa_ is None else (np.array(caixa_[:2]), np.array(caixa_[2:]))
    g = g.copia(); g.uv = ((p - lo) / np.maximum(hi - lo, 1e-9))[g.lp]; return g


def placa_uv(w, h, em=(0, 0, 0), y=0.0):
    """Quad de frente (-Y) com UV 0..1, para rótulo, tela e estampa."""
    x, z = w / 2, h / 2
    return G([(-x, y, -z), (x, y, -z), (x, y, z), (-x, y, z)], [(0, 1, 2, 3)], uv=[(0, 0), (1, 0), (1, 1), (0, 1)]).mv(*em)


def parafuso(r=0.006, esp=0.003, fenda=True, seg=10):
    """Cabeça de parafuso para -Y."""
    g = torno([(0, esp), (r * 0.55, esp * 0.92), (r * 0.9, esp * 0.55), (r, 0)], seg)
    if fenda: g = g + caixa(r * 1.5, r * 0.22, esp * 0.1, 0, 0, (0, 0, esp * 1.0))
    return g.rx(90)


# ---- ruído (gradiente de Perlin, vetorizado)
_P = np.random.default_rng(7).permutation(256).astype(np.int64); _P = np.concatenate([_P, _P, _P])
_GR = np.array([[1, 1, 0], [-1, 1, 0], [1, -1, 0], [-1, -1, 0], [1, 0, 1], [-1, 0, 1], [1, 0, -1], [-1, 0, -1], [0, 1, 1], [0, -1, 1], [0, 1, -1], [0, -1, -1], [1, 1, 0], [-1, 1, 0], [0, -1, 1], [0, -1, -1]], np.float32)


def ruido(x, y, z, sem=0):
    x, y, z = (np.asarray(a, np.float32) for a in np.broadcast_arrays(x, y, z)); x = x + sem * 17.13; y = y + sem * 9.71
    fx, fy, fz = np.floor(x), np.floor(y), np.floor(z); X, Y, Z = (a.astype(np.int64) & 255 for a in (fx, fy, fz)); x, y, z = x - fx, y - fy, z - fz
    u, v, w = (t * t * t * (t * (t * 6 - 15) + 10) for t in (x, y, z)); r = 0
    A = _P[X] + Y; B = _P[X + 1] + Y; AA, AB, BA, BB = _P[A] + Z, _P[A + 1] + Z, _P[B] + Z, _P[B + 1] + Z
    def g(h, a, b, c): q = _GR[_P[h] & 15]; return q[..., 0] * a + q[..., 1] * b + q[..., 2] * c
    def l(t, a, b): return a + t * (b - a)
    return l(w, l(v, l(u, g(AA, x, y, z), g(BA, x - 1, y, z)), l(u, g(AB, x, y - 1, z), g(BB, x - 1, y - 1, z))),
             l(v, l(u, g(AA + 1, x, y, z - 1), g(BA + 1, x - 1, y, z - 1)), l(u, g(AB + 1, x, y - 1, z - 1), g(BB + 1, x - 1, y - 1, z - 1))))


def fbm(x, y, z, oit=4, sem=0, ganho=0.5, lac=2.03):
    r = 0; a = 1.0
    for i in range(oit): r = r + a * ruido(x, y, z, sem + i * 3); x, y, z = x * lac, y * lac, z * lac; a *= ganho
    return r


# ---- escultura por campo de distância (SDF): fn(x, y, z) < 0 dentro
def smin(a, b, k): h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1); return b + (a - b) * h - k * h * (1 - h)
def smax(a, b, k): return -smin(-a, -b, k)
def sd_caixa(x, y, z, c, m, r=0.0):
    qx, qy, qz = np.abs(x - c[0]) - m[0] + r, np.abs(y - c[1]) - m[1] + r, np.abs(z - c[2]) - m[2] + r
    return np.sqrt(np.maximum(qx, 0) ** 2 + np.maximum(qy, 0) ** 2 + np.maximum(qz, 0) ** 2) + np.minimum(np.maximum(qx, np.maximum(qy, qz)), 0) - r
def sd_elips(x, y, z, c, m):
    a, b, d = (x - c[0]) / m[0], (y - c[1]) / m[1], (z - c[2]) / m[2]; k0 = np.sqrt(a * a + b * b + d * d); k1 = np.sqrt((a / m[0]) ** 2 + (b / m[1]) ** 2 + (d / m[2]) ** 2); return k0 * (k0 - 1) / np.maximum(k1, 1e-9)
def sd_capsula(x, y, z, a, b, ra, rb=None):
    rb = ra if rb is None else rb; a = np.asarray(a, np.float32); b = np.asarray(b, np.float32); d = b - a; L = max(float(d @ d), 1e-12)
    t = np.clip(((x - a[0]) * d[0] + (y - a[1]) * d[1] + (z - a[2]) * d[2]) / L, 0, 1)
    return np.sqrt((x - a[0] - t * d[0]) ** 2 + (y - a[1] - t * d[1]) ** 2 + (z - a[2] - t * d[2]) ** 2) - (ra + t * (rb - ra))
def sd_curva(x, y, z, P, R):
    r = None
    for i in range(len(P) - 1): d = sd_capsula(x, y, z, P[i], P[i + 1], R[i], R[i + 1]); r = d if r is None else np.minimum(r, d)
    return r


def esculpir(fn, lo, hi, vox, tris=None, bloco=48, lip=1.6, polir=2, fios=22):
    """Malha da superfície fn = 0 na caixa lo..hi. Só calcula blocos perto da superfície, em paralelo. tris = alvo da redução."""
    import openvdb as vdb
    from concurrent.futures import ThreadPoolExecutor
    lo, hi = np.asarray(lo, float), np.asarray(hi, float); nb = np.ceil((hi - lo) / vox / bloco).astype(int); banda = 4 * vox
    I = np.stack(np.meshgrid(*[np.arange(k) for k in nb], indexing="ij"), -1).reshape(-1, 3); C = lo + (I + 0.5) * bloco * vox
    fc = np.concatenate([np.asarray(fn(*C[i:i + 4096].T.astype(np.float32))) for i in range(0, len(C), 4096)]); meia = bloco * vox * math.sqrt(3) / 2
    ativo = np.abs(fc) < meia * lip + banda; grid = vdb.FloatGrid(background=banda)
    for ijk, f in zip(I[~ativo], fc[~ativo]):
        if f < 0: a = [int(v) * bloco for v in ijk]; grid.fill(tuple(a), tuple(v + bloco - 1 for v in a), -banda, True)
    e = (np.arange(bloco) * vox).astype(np.float32)
    def um(ijk):
        o = lo + ijk * bloco * vox; X, Y, Z = np.meshgrid(e + np.float32(o[0]), e + np.float32(o[1]), e + np.float32(o[2]), indexing="ij")
        return ijk, np.clip(np.asarray(fn(X, Y, Z), np.float32), -banda, banda)
    with ThreadPoolExecutor(fios) as ex:
        for ijk, A in ex.map(um, I[ativo]): grid.copyFromArray(A, ijk=tuple(int(v) * bloco for v in ijk), tolerance=0.0)
    P, T, Q = grid.convertToPolygons(isovalue=0.0, adaptivity=0.0); P = P.astype(float) * vox + lo
    f = np.concatenate([Q.astype(np.int64).ravel(), T.astype(np.int64).ravel()]); g = G(P, lp=f, n=np.concatenate([np.full(len(Q), 4), np.full(len(T), 3)]))
    for _ in range(polir): g.v = _na_casca(fn, g.v, vox, 0.8)
    p = g.v[g.lp[:4 * len(Q)].reshape(-1, 4)] if len(Q) else None
    if p is not None and np.einsum("ij,ij->i", p[:, 0], np.cross(p[:, 1] - p[:, 0], p[:, 2] - p[:, 0])).sum() < 0: g = g.inverter()
    if tris and g.tris > tris:
        g = reduzir(g, tris); g.v = _na_casca(fn, g.v, vox, 0.9)
    return g


def _na_casca(fn, V, vox, passo=1.0, fios=22):
    """Um passo de Newton: leva os vértices para fn = 0. Agrupa por vizinhança, porque fn descarta o que está longe."""
    from concurrent.futures import ThreadPoolExecutor
    out = V.copy(); h = vox * 0.5; q = np.floor((V - V.min(0)) / 0.3).astype(np.int64); ch = (q[:, 0] * 4096 + q[:, 1]) * 4096 + q[:, 2]
    ordem = np.argsort(ch, kind="stable"); cortes = np.nonzero(np.diff(ch[ordem]))[0] + 1
    def um(I):
        x, y, z = V[I].T.astype(np.float32); f = np.asarray(fn(x, y, z))
        g = np.stack([fn(x + h, y, z) - fn(x - h, y, z), fn(x, y + h, z) - fn(x, y - h, z), fn(x, y, z + h) - fn(x, y, z - h)], 1) / (2 * h)
        d = f[:, None] * g / np.maximum((g * g).sum(1, keepdims=True), 0.25); l = np.linalg.norm(d, axis=1, keepdims=True); out[I] = V[I] - passo * d * np.minimum(1, vox * 0.7 / np.maximum(l, 1e-9))
    with ThreadPoolExecutor(fios) as ex: list(ex.map(um, np.split(ordem, cortes)))
    return out


def reduzir(g, tris): return evaluar(g, [("DECIMATE", dict(ratio=min(1.0, tris / g.tris), use_collapse_triangulate=True))])


# ---- pano simulado
def pano(g, pinos=None, colide=(), quadros=60, massa=0.3, rigidez=15.0, dobra=0.5, ar=1.0, proprio=False, dist=0.004, forca=None, encolhe=0.0, qualidade=8, pressao=None, atrito=8.0, vento=None):
    """Solta G como tecido sobre os colisores (lista de G). pinos = função(x,y,z)->bool/peso."""
    sc = bpy.context.scene; sc.frame_start = 1; sc.frame_end = quadros + 1; sc.frame_set(1); obs = []
    for c in colide:
        o = bpy.data.objects.new("col", c.mesh()); sc.collection.objects.link(o); md = o.modifiers.new("c", "COLLISION"); obs.append(o)
        o.collision.thickness_outer = dist; o.collision.cloth_friction = atrito; o.collision.damping = 0.6
    o = bpy.data.objects.new("pano", g.mesh()); sc.collection.objects.link(o); obs.append(o); md = o.modifiers.new("p", "CLOTH"); s = md.settings
    s.quality = qualidade; s.mass = massa; s.tension_stiffness = s.compression_stiffness = rigidez; s.shear_stiffness = rigidez * 0.4; s.bending_stiffness = dobra; s.air_damping = ar
    s.shrink_min = encolhe
    if pressao is not None: s.use_pressure = True; s.uniform_pressure_force = pressao
    if pinos is not None:
        w = np.asarray(pinos(*g.v.T), float); vg = o.vertex_groups.new(name="pin")
        for i in np.nonzero(w > 0)[0]: vg.add([int(i)], float(w[i]), "REPLACE")
        s.vertex_group_mass = "pin"
    c = md.collision_settings; c.use_collision = bool(colide); c.distance_min = dist; c.collision_quality = 4; c.use_self_collision = proprio; c.self_distance_min = dist
    if vento:
        f = bpy.data.objects.new("vento", None); sc.collection.objects.link(f); bpy.context.view_layer.objects.active = f
        f.field.type = "WIND"; f.field.strength = vento[0]; f.field.noise = vento[2] if len(vento) > 2 else 1.0; f.rotation_euler = vento[1]; obs.append(f)
    md.point_cache.frame_start = 1; md.point_cache.frame_end = quadros + 1
    for k in range(1, quadros + 2): sc.frame_set(k)
    ev = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); me = ev.to_mesh(); r = de_mesh(me); ev.to_mesh_clear(); r.m = g.m.copy(); r.uv = g.uv
    for x in obs:
        d = x.data; bpy.data.objects.remove(x)
        if d is not None: bpy.data.meshes.remove(d)
    sc.frame_set(1); return r


def chapa(w, h, nu, nv, plano="xy", uv=True):
    """Malha plana centrada, para simular pano."""
    g = grade(lambda u, v: ((u - 0.5) * w, (v - 0.5) * h, 0 * u), nu, nv, uv=uv); return g if plano == "xy" else g.rx(90)


# ------------------------------------------------------------------------------------------- modelo e exportação
def limpar():
    bpy.ops.wm.read_factory_settings(use_empty=True); NOMES.clear(); _FEITOS.clear(); media.cache_clear(); _fonte.cache_clear(); semente(12)


class Modelo:
    def __init__(s, nome): limpar(); s.nome = nome; s.p = {}; s.o = {}; s.at = "corpo"; s.t0 = time.time(); s.centrar = True; s.angulo = 35.0; s.ajuste = {}

    def parte(s, nome, origem=(0, 0, 0)):
        """Passa a juntar no objeto 'nome'; origem = eixo de giro (na posição final do modelo)."""
        s.at = nome; s.o.setdefault(nome, origem); s.p.setdefault(nome, []); return s

    def add(s, g, mat=None):
        if isinstance(g, (list, tuple)): g = junta(g)
        if mat is not None: g = g.mat(mat)
        s.p.setdefault(s.at, []).append(g); s.o.setdefault(s.at, (0, 0, 0)); return g

    def salvar(s, tangentes=False, centrar=None, chao=True):
        todos = [junta(v) for v in s.p.values() if v]; lo = np.min([g.v.min(0) for g in todos], 0); hi = np.max([g.v.max(0) for g in todos], 0)
        c = (lo + hi) / 2 if (s.centrar if centrar is None else centrar) else np.zeros(3); d = np.array([-c[0], -c[1], -lo[2] if chao else 0.0]); obs = []; tem_uv = False
        for nome, gs in s.p.items():
            if not gs: continue
            g = junta(gs); assert (g.m >= 0).all(), "%s/%s: face sem material" % (s.nome, nome); o = np.array(s.o[nome], float); g.v = g.v - o
            if g.uv is not None and any(NOMES[i] in _FEITOS or "|" not in NOMES[i] for i in set(g.m.tolist())): tem_uv = True
            else: g.uv = None
            me = g.mesh(nome, True); ob = bpy.data.objects.new(nome, me); ob.location = o + d; bpy.context.scene.collection.objects.link(ob); obs.append(ob)
            me.shade_smooth(); me.set_sharp_from_angle(angle=math.radians(s.ajuste.get(nome, s.angulo)))
            w = ob.modifiers.new("wn", "WEIGHTED_NORMAL"); w.keep_sharp = True; w.weight = 50
        tris = sum(int((junta(v).n - 2).sum()) for v in s.p.values() if v)
        exportar(s.nome, tem_uv, tangentes)
        print("[MODC] %s  %.2f x %.2f x %.2f m  %d tris  %d materiais  partes=%s  %.1fs" % (s.nome, *(hi - lo)[[0, 2, 1]], tris, len({i for v in s.p.values() for g in v for i in g.m.tolist()}), list(s.p), time.time() - s.t0), flush=True)
        return hi - lo


def exportar(nome, uv=True, tangentes=False, jpeg=False):
    os.makedirs(MOD, exist_ok=True); arq = "%s/%s.glb" % (MOD, nome)
    bpy.ops.export_scene.gltf(filepath=arq, export_format="GLB", export_yup=True, export_apply=True, export_texcoords=uv, export_tangents=tangentes, export_normals=True,
                              export_animations=False, export_skins=False, export_morph=False, export_cameras=False, export_lights=False, export_image_format="JPEG" if jpeg else "AUTO",
                              export_jpeg_quality=92, export_vertex_color="NONE")
    soltar_imagens(arq)


IMPORT_TEX = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=2
compress/high_quality=false
compress/lossy_quality=0.7
compress/hdr_compression=1
compress/normal_map=%d
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
"""


def soltar_imagens(arq):
    """O Godot extrai as imagens do .glb sem compressão de placa de vídeo. Aqui elas já saem ao lado, com .import comprimido
    e mipmap; sem o md5 dele, o importador usa estas e não reescreve."""
    b = open(arq, "rb").read(); n = struct.unpack_from("<I", b, 12)[0]; j = json.loads(b[20:20 + n]); bi = 20 + n + 8; base = arq[:-4]
    for im in j.get("images", []):
        bv = j["bufferViews"][im["bufferView"]]; d = b[bi + bv.get("byteOffset", 0):][:bv["byteLength"]]; ext = ".jpg" if im["mimeType"] == "image/jpeg" else ".png"
        p = "%s_%s%s" % (base, im["name"], ext); open(p, "wb").write(d)
        nor = "normal" in im["name"].lower() or "_nor" in im["name"].lower()
        if not os.path.exists(p + ".import"): open(p + ".import", "w", encoding="utf-8", newline="\n").write(IMPORT_TEX % (1 if nor else 2))


def textura(nome, *args):
    """Desenha a textura 'nome' com modC_texturas.py (Python com PIL) e devolve o caminho do PNG."""
    p = "%s/tex/%s.png" % (TMP, nome); fonte = AQUI + "/modC_texturas.py"
    if not os.path.exists(p) or os.path.getmtime(p) < os.path.getmtime(fonte):
        r = subprocess.run([PY312, fonte, nome, p, *map(str, args)], capture_output=True, text=True)
        if r.returncode or not os.path.exists(p): raise RuntimeError("textura %s: %s" % (nome, r.stderr[-800:]))
    return p


def rodar(tabela):
    """Bloco final de cada arquivo: roda os modelos pedidos depois de '--' (ou todos)."""
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []; nomes = [x for y in a for x in y.split(",") if x] or list(tabela); ruins = []
    for n in nomes:
        n = n if n in tabela else "f02_" + n
        if n not in tabela: continue
        try: tabela[n]()
        except Exception:
            import traceback; traceback.print_exc(); ruins.append(n)
    print("[MODC] fim. falhas:", ruins or "nenhuma", flush=True)
