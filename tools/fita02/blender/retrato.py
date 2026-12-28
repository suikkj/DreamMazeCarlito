# -*- coding: utf-8 -*-
"""Retratos dos personagens com fundo transparente, para cartaz, foto e caixa dentro do jogo. Todos num processo so.
  blender -b --factory-startup --python tools/fita02/blender/retrato.py -- [grupo ou saida ...]      sem nada: todos
Cada linha: modelo, animacao, instante 0..1, saida, giro, enquadramento, altura coberta em metros, desvio vertical, largura, altura."""
import bpy, sys, math, os, re
from mathutils import Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))); MOD = RAIZ + "/assets/fita02/mod/"; TEX = RAIZ + "/assets/fita02/tex/"
FU, ES, FL, CO = "C:/dm-work/f02/ref/func/", "C:/dm-work/f02/tmp_esc/", "C:/dm-work/f02/ajud/cri4/", "C:/dm-work/f02/ref/cinco/"; EL = "C:/dm-work/f02/ref/elenco/"
B, C = "busto", "corpo"
T = [
    ("salvavidas", "parado", 0.1, FU + "1.png", 16, B, 0.86, -0.02, 480, 600), ("professora", "parado", 0.1, FU + "2.png", 14, B, 0.80, 0.0, 480, 600), ("faroleiro", "parado", 0.1, FU + "3.png", 18, B, 0.92, -0.03, 480, 600),
    ("atendente", "parado", 0.1, FU + "4.png", -16, B, 0.82, 0.02, 480, 600), ("mascote", "parado", 0.1, FU + "5.png", 14, B, 1.40, 0.20, 480, 600), ("bailarina", "parado", 0.1, FU + "6.png", 14, B, 1.12, 0.06, 480, 600),
    ("rasurado", "parado", 0.1, FU + "7.png", 12, B, 0.80, -0.03, 480, 600), ("magrelo", "parado", 0.1, FU + "8.png", 14, B, 0.96, -0.08, 480, 600), ("manequim", "parado", 0.0, FU + "9.png", 16, B, 0.80, -0.04, 480, 600),
    ("aurora", "parado", 0.1, FU + "10.png", -14, B, 0.74, -0.04, 480, 600), ("oribela", "filma", 0.1, FU + "12.png", 24, B, 0.86, -0.05, 480, 600), ("magrelo", "aponta", 0.5, FU + "b8.png", 24, C, 2.55, 0.0, 600, 750), ("bailarina", "girar", 0.1, FU + "b6.png", 16, C, 2.35, 0.10, 600, 750),
    *[("aluno_%d" % i, "parado", 0.1 * i, ES + "aluno_%d.png" % i, (6, -5, 3, -8, 9)[i - 1], C, 1.60, 0.0, 700, 1200) for i in range(1, 6)],
    ("jerico", "parado", 0.1, ES + "op1.png", 10, C, 2.05, 0.0, 900, 1200), ("magrelo", "aponta", 0.5, ES + "op2.png", 78, C, 2.60, 0.0, 900, 1200), ("professora", "parado", 0.1, ES + "prof_busto.png", 6, B, 0.92, -0.06, 900, 1100), ("professora", "escreve", 0.3, ES + "prof_escreve.png", 90, C, 2.45, 0.12, 900, 1200), ("professora", "parado", 0.0, ES + "prof_frente.png", 0, C, 2.15, 0.0, 900, 1200),
    ("mascote", "acena", 0.12, FL + "retrato_mascote.png", 10, C, 2.35, 0.08, 900, 1200),
    ("oribela", "parado", 0.0, CO + "molde.png", 0, C, 2.10, 0.0, 700, 1100),
    *[(n, a, t, EL + n + ".png", g, C, 2.52, 0.0, 700, 1100) for n, a, t, g in [("oribela", "lente", 0.1, 10), ("eris", "parado", 0.1, 12), ("aurora", "parado", 0.1, -10), ("jerico", "parado", 0.3, 14), ("sunny", "parado", 0.5, -10), ("exp3", "parado", 0.2, 12), ("exp4", "parado", 0.4, -14), ("magrelo", "parado", 0.1, 14), ("salvavidas", "parado", 0.1, 16), ("mascote", "acena", 0.12, 10), ("professora", "parado", 0.1, 10), ("rasurado", "pose_1", 0.0, 10), ("rasurado_nome", "parado", 0.1, -10), ("faroleiro", "parado", 0.1, 16), ("atendente", "parado", 0.1, -14), ("manequim", "pose_1", 0.0, 10), ("bailarina", "girar", 0.1, 16)] + [("aluno_%d" % i, "parado", 0.1 * i, (6, -5, 3, -8, 9)[i - 1]) for i in range(1, 6)]],
    *[(n, "parado", t, CO + n + ".png", g, C, 2.10, 0.0, 700, 1100) for n, t, g in (("oribela", 0.1, 8), ("jerico", 0.3, 14), ("sunny", 0.5, -10), ("exp3", 0.2, 12), ("exp4", 0.4, -16))]]


def pintado(nome):
    """bon|<quem>|aspereza|metal|brilho: a pintura ja traz a sombra, entao a luz aqui so arredonda"""
    q = nome.split("|"); m = bpy.data.materials.new("p"); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); L = nt.links; o = nt.nodes.new("ShaderNodeOutputMaterial"); tx = nt.nodes.new("ShaderNodeTexImage"); tx.image = bpy.data.images.load(TEX + "bon_%s.jpg" % q[1], check_existing=True); p = nt.nodes.new("ShaderNodeBsdfPrincipled"); p.inputs["Roughness"].default_value = float(q[2]); p.inputs["Metallic"].default_value = float(q[3]) * 0.5; p.inputs["Specular IOR Level"].default_value = 0.25; e = nt.nodes.new("ShaderNodeEmission"); e.inputs["Strength"].default_value = 0.34 + float(q[4]) * 0.8; s = nt.nodes.new("ShaderNodeAddShader")
    L.new(tx.outputs["Color"], p.inputs["Base Color"]); L.new(tx.outputs["Color"], e.inputs["Color"]); L.new(p.outputs[0], s.inputs[0]); L.new(e.outputs[0], s.inputs[1]); L.new(s.outputs[0], o.inputs[0]); return m


def retrato(nome, anim, t, saida, giro, modo, cob, dz, W, H):
    from cri4_kit import mat
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=MOD + "cri_%s.glb" % nome); sc = bpy.context.scene; arm = [o for o in sc.objects if o.type == "ARMATURE"][0]; ac = [x for x in bpy.data.actions if x.name == anim or x.name.startswith((anim + "_", anim + "."))]; arm.animation_data_create(); [setattr(tr, "mute", True) for tr in arm.animation_data.nla_tracks]
    if not ac: print("[retrato] SEM ANIMACAO", nome, anim, [x.name for x in bpy.data.actions], flush=True)
    else: arm.animation_data.action = ac[0]; arm.animation_data.action_slot = ac[0].slots[0]; f0, f1 = ac[0].frame_range; sc.frame_set(int(f0 + (f1 - f0) * t))
    feito = {}
    for o in sc.objects:
        if o.type != "MESH": continue
        if o.name.startswith("camera_mao") and anim != "filma": o.hide_render = True
        for s in o.material_slots: n = re.sub(r"\.\d{3}$", "", s.material.name); feito[n] = feito.get(n) or (pintado(n) if n.startswith("bon|") else mat(n) if "|" in n else s.material); s.material = feito[n]
    cab = arm.matrix_world @ arm.pose.bones["cabeca"].head; alvo = Vector((cab.x, cab.y, cab.z + dz)) if modo == "busto" else Vector((cab.x * 0.5, cab.y * 0.5, cob * 0.47 + dz)); g = math.radians(giro); dist = cob * 3.2; c = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(c); c.location = alvo + Vector((math.sin(g) * dist, -math.cos(g) * dist, dist * 0.03)); c.rotation_euler = (alvo - c.location).to_track_quat("-Z", "Y").to_euler(); c.data.sensor_fit = "VERTICAL"; c.data.sensor_height = 24; c.data.lens = 24 * dist / cob; sc.camera = c; k = cob
    for p, e, cor, r in (((1.5, -2.2, 1.9), 62, (1, .95, .88), 1.0), ((-2.0, -1.5, 0.5), 16, (.70, .82, 1), 1.6), ((0.9, 2.2, 1.7), 95, (1, .94, .86), 0.9)): l = bpy.data.lights.new("l", "AREA"); l.energy = e * k * k; l.color = cor; l.size = r * k; o = bpy.data.objects.new("l", l); sc.collection.objects.link(o); o.location = alvo + Vector(p) * k; o.rotation_euler = (alvo - o.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.engine = "CYCLES"; sc.cycles.samples = 40; sc.cycles.use_denoising = True
    try: p = bpy.context.preferences.addons["cycles"].preferences; p.compute_device_type = "HIP"; p.get_devices(); [setattr(d, "use", True) for d in p.devices]; sc.cycles.device = "GPU"
    except Exception: pass
    sc.render.film_transparent = True; sc.render.resolution_x, sc.render.resolution_y = W, H; sc.render.image_settings.file_format = "PNG"; sc.render.image_settings.color_mode = "RGBA"; sc.view_settings.view_transform = "Standard"; os.makedirs(os.path.dirname(saida), exist_ok=True); sc.render.filepath = saida; bpy.ops.render.render(write_still=True); print("[retrato]", nome, anim, saida, flush=True)


if __name__ == "__main__":
    quer = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for q in T:
        if not quer or any(x in q[3] or x == q[0] for x in quer): retrato(*q)
