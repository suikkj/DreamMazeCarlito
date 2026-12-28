# -*- coding: utf-8 -*-
"""monta.py (Blender): veste no esqueleto a malha pintada que o Python comum gerou e exporta assets/fita02/mod/cri_<nome>.glb
  blender -b --factory-startup --python tools/fita02/bonecos/monta.py -- oribela [outros...]"""
import bpy, os, sys, time, traceback
import numpy as np
A = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(os.path.dirname(A), "blender")); sys.path.insert(0, A)
from cri4_kit import *
from medidas import CORPOS, SAI, BASE
import poses
DEST = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(A))), "assets", "fita02", "mod")


class GenteSolta(Gente):
    """esqueleto com as juntas dadas a mao e sem dedos (o Mascote): serve para as mesmas poses das pessoas"""
    def __init__(s, nome, J, alt):
        s.nome, s.k, s.alt, s.J, s.sem = nome, 1.0, alt, {n: np.array(p, float) for n, p in J.items()}, 1; s.ossos = [o for o in C1.lista_ossos() if not o[0].startswith(tuple(DEDOS))]; s.nomes = [o[0] for o in s.ossos]; s.ix = {n: i for i, n in enumerate(s.nomes)}; s.partes, s.panos, s.extras = [], [], []; s.v = None


def malha(g, z, nome, faces):
    """um objeto com os triangulos escolhidos, normais fixas e pesos"""
    T = z["T"][faces]; us = np.unique(T); mp = np.full(len(z["V"]), -1); mp[us] = np.arange(len(us)); T = mp[T]; V, N, U, P = z["V"][us].astype(float), z["N"][us].astype(float), z["U"][us].astype(float), z["P"][us].astype(float); M = z["M"][faces]
    me = bpy.data.meshes.new(nome); me.from_pydata(V.tolist(), [], T.tolist()); uv = me.uv_layers.new(name="UVMap"); q = U[T.ravel()]; q = np.column_stack([q[:, 0], 1 - q[:, 1]]); uv.data.foreach_set("uv", q.astype(np.float32).ravel()); ms = [str(m) for m in z["mats"]]; usa = sorted(set(M.tolist()))
    for i in usa: me.materials.append(bpy.data.materials.get(ms[i]) or bpy.data.materials.new(ms[i]))
    me.polygons.foreach_set("material_index", [usa.index(i) for i in M]); me.polygons.foreach_set("use_smooth", [True] * len(T)); me.validate(clean_customdata=False); me.update(); N = N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9); me.normals_split_custom_set_from_vertices(N.tolist())
    o = bpy.data.objects.new(nome, me); bpy.context.scene.collection.objects.link(o)
    if g.arm is None: return o
    for j, n in enumerate(z["nomes"]):
        w = P[:, j]; i = np.flatnonzero(w > 0)
        if len(i):
            vg = o.vertex_groups.new(name=str(n))
            for a in np.unique(np.round(w[i], 3)): vg.add(i[np.round(w[i], 3) == a].tolist(), float(a), "REPLACE")
    md = o.modifiers.new("esq", "ARMATURE"); md.object = g.arm; o.parent = g.arm; return o


NA_POSE = dict(camera_mao=("mao_D", "filma", 0.0))      # modelado ja no lugar em que aparece nesta pose; aqui volta para o repouso


def preso(g, o, nome):
    if nome in NA_POSE:
        osso, anim, t = NA_POSE[nome]; T, O = g.fk(g.fns[anim](t)); q = T[osso].inverted(); me = o.data; nn = [q @ Vector(x.vector) for x in me.corner_normals]
        for v in me.vertices: v.co = Vector(g.J[osso]) + q @ (v.co - O[osso])
        me.normals_split_custom_set([tuple(x) for x in nn])
    return o


PARADOS = dict(f02_maneq_1=("civil_f", "pose_1"), f02_maneq_2=("civil_f", "pose_2"), f02_maneq_3=("civil_m", "pose_3"), f02_maneq_4=("civil_m", "pose_1"))


def exporta(ob, a, arq, **k):
    for x in bpy.context.scene.objects: x.select_set(x in ob or x == a)
    bpy.context.view_layer.objects.active = a or ob[0]; bpy.ops.export_scene.gltf(filepath=arq, export_format="GLB", use_selection=True, export_yup=True, export_apply=False, export_morph=False, export_normals=True, export_vertex_color="NONE", export_cameras=False, export_lights=False, export_image_format="AUTO", **k)


def parado_(nome):
    """manequim do cenario: a malha ja sai na pose, sem esqueleto, de pe na base"""
    base, pose = PARADOS.get(nome, (nome.replace("f02_uni_", ""), None)); mix, alt, comp, gross, om, qd = CORPOS[base]; g = Gente("x", mix, alt, comp=comp, gross=gross, ombro=om, quadril=qd); z = dict(np.load("%s/%s_malha.npz" % (SAI, nome))); fns = {}; g.anima = lambda n_, d_, f_, *a_, **k_: fns.__setitem__(n_, f_); poses._poses_vitrine(g)
    p = fns[pose](0.0) if pose else pose_base(g, 38, 8, 0, 8); T, O = g.fk(p); V, N, P = z["V"].astype(float), z["N"].astype(float), z["P"].astype(float); V2, N2 = np.zeros_like(V), np.zeros_like(N)
    for j, n in enumerate([str(x) for x in z["nomes"]]):
        w = P[:, j]; i = np.flatnonzero(w > 0)
        if not len(i): continue
        if n == "raiz": R, c, o = np.eye(3), np.zeros(3), np.zeros(3)
        else: R, c, o = np.array(T[n].to_matrix()), np.array(g.J[n], float), np.array(O[n])
        V2[i] += w[i, None] * ((V[i] - c) @ R.T + o); N2[i] += w[i, None] * (N[i] @ R.T)
    pe = P[:, [str(x) for x in z["nomes"]].index("raiz")] < 0.5; z0 = V2[pe, 2].min(); chao = pe & (V2[:, 2] < z0 + 0.03); m = V2[chao].mean(0); V2[pe] += [-m[0], 0.015 - m[1], 0.019 - z0]; z["V"], z["N"] = V2, N2; g.arm = None; o = malha(g, z, nome, np.arange(len(z["T"]))); arq = "%s/%s.glb" % (DEST, nome); exporta([o], None, arq, export_animations=False, export_skins=False); print("[monta] %s tris=%d kB=%d parado em %s" % (nome, len(z["T"]), os.path.getsize(arq) // 1024, pose or "repouso"), flush=True)


def monta(nome):
    if nome.startswith("f02_"): C1.cena_nova(); return parado_(nome)
    if nome == "mascote":      # juntas dadas a mao, sem dedos
        import juntas_mascote; g = GenteSolta("cri_mascote", juntas_mascote.J, juntas_mascote.ALT); C1.cena_nova()
    else: base = BASE.get(nome, nome); mix, alt, comp, gross, om, qd = CORPOS[base]; g = Gente("cri_" + nome, mix, alt, comp=comp, gross=gross, ombro=om, quadril=qd)
    z = np.load("%s/%s_malha.npz" % (SAI, nome)); g.pt = {str(q[0]): np.array([float(x) for x in q[1:4]]) for q in z["pontos"]}
    g.monta([(str(q[0]), str(q[1]), [float(x) for x in q[2:5]], [float(x) for x in q[5:8]]) for q in z["extras"]] if "extras" in z else ()); g.fns = {}; an = g.anima; g.anima = lambda n_, d_, f_, *a_, **k_: (g.fns.__setitem__(n_, f_), an(n_, d_, f_, *a_, **k_))[1]; poses.T[nome](g); so = z["solta"] if "solta" in z else np.zeros(len(z["T"]), int); ob = [malha(g, z, nome, np.flatnonzero(so == 0))]
    for i, n in enumerate([str(x) for x in z["nomes_solta"]] if "nomes_solta" in z else []): ob.append(preso(g, malha(g, z, n, np.flatnonzero(so == i + 1)), n))      # objeto a parte (a camera na mao), que o jogo pode esconder
    a = g.arm
    for t in a.animation_data.nla_tracks: t.mute = False
    arq = "%s/cri_%s.glb" % (DEST, nome); exporta(ob, a, arq, export_animations=True, export_animation_mode="NLA_TRACKS", export_force_sampling=True, export_optimize_animation_size=True, export_skins=True, export_def_bones=False)
    print("[monta] cri_%s tris=%d kB=%d animacoes=%s partes=%s" % (nome, len(z["T"]), os.path.getsize(arq) // 1024, [x[0] for x in g.acoes], [o.name for o in ob]), flush=True)


if __name__ == "__main__":
    for n in [a for a in sys.argv[sys.argv.index("--") + 1:] if not a.startswith("-")]:
        t = time.time()
        try: monta(n); print("[monta] %s %.0fs" % (n, time.time() - t), flush=True)
        except Exception: traceback.print_exc(); print("[monta] FALHOU " + n, flush=True)
