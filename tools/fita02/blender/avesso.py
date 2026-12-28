# -*- coding: utf-8 -*-
"""Procura peças fechadas com as faces viradas para dentro nos .glb da Fita 02 (volume com sinal negativo).
blender -b --factory-startup --python tools/fita02/blender/avesso.py -- [pasta ou arquivos...]"""
import bpy, bmesh, sys, os, glob
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
fs = [f for x in (a or [R + "/assets/fita02/mod"]) for f in (sorted(glob.glob(x + "/*.glb")) if os.path.isdir(x) else [x if os.path.exists(x) else R + "/assets/fita02/mod/%s.glb" % x])]
ruins = 0
for f in fs:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    try: bpy.ops.import_scene.gltf(filepath=f)
    except Exception as e: print("[avesso] nao abriu", os.path.basename(f), e); continue
    achou = []
    for o in [o for o in bpy.data.objects if o.type == "MESH"]:
        b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.remove_doubles(b, verts=b.verts, dist=2e-5); b.faces.ensure_lookup_table(); visto = set()
        for q in b.faces:
            if q.index in visto: continue
            pilha, parte = [q], []; visto.add(q.index)
            while pilha:
                x = pilha.pop(); parte.append(x)
                for e in x.edges:
                    for y in e.link_faces:
                        if y.index not in visto: visto.add(y.index); pilha.append(y)
            if len(parte) < 4 or any(len(e.link_faces) != 2 for x in parte for e in x.edges): continue
            vol = 0.0
            for x in parte:
                p = [l.vert.co for l in x.loops]
                for i in range(1, len(p) - 1): vol += p[0].dot(p[i].cross(p[i + 1])) / 6.0
            if vol < -1e-7: c = sum((v.co for x in parte for v in x.verts), parte[0].verts[0].co * 0) / sum(len(x.verts) for x in parte); achou.append((round(vol, 6), len(parte), tuple(round(t, 2) for t in c), o.data.materials[parte[0].material_index].name[:40] if o.data.materials else ""))
        b.free()
    if achou: ruins += 1; print("[avesso]", os.path.basename(f), len(achou), sorted(achou)[:4], flush=True)
print("[avesso] fim: %d modelos, %d com peca ao avesso" % (len(fs), ruins))
