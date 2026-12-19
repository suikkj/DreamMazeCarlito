"""Gera os 6 modelos Blender do DreamMaze (GLB) em assets/models/blender/.
Uso: blender.exe -b --python tools/gen_blender_models.py
Blender é Z-up; o exportador glTF converte para Y-up do Godot automaticamente.
Frente dos modelos = -Y no Blender (= +Z no Godot). Origem no chão (Z=0).
"""
import bpy
import bmesh
import math
import os
from mathutils import Vector

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                   "assets", "models", "blender")
os.makedirs(OUT, exist_ok=True)


def reset():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
    for b in (bpy.data.meshes, bpy.data.materials, bpy.data.curves):
        for x in list(b):
            if x.users == 0:
                b.remove(x)


def mat(name, color, metallic=0.0, roughness=0.85, emission=None):
    m = bpy.data.materials.get(name)
    if m is None:
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        bsdf = m.node_tree.nodes.get("Principled BSDF")
        if bsdf:
            bsdf.inputs["Base Color"].default_value = (*color, 1.0)
            bsdf.inputs["Metallic"].default_value = metallic
            bsdf.inputs["Roughness"].default_value = roughness
            if emission is not None:
                try:
                    bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
                    bsdf.inputs["Emission Strength"].default_value = 1.0
                except Exception:
                    pass
    return m


def add_mat(obj, m):
    obj.data.materials.append(m)
    return obj


def cube(size, loc, m, rot=(0, 0, 0), bevel=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o = bpy.context.object
    o.scale = (size[0], size[1], size[2])
    o.rotation_euler = rot
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    add_mat(o, m)
    if bevel > 0:
        mod = o.modifiers.new("bev", 'BEVEL')
        mod.width = bevel
        mod.segments = 2
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return o


def cyl(r1, r2, depth, loc, m, verts=16, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=r1, radius2=r2,
                                    depth=depth, location=loc)
    o = bpy.context.object
    o.rotation_euler = rot
    add_mat(o, m)
    bpy.ops.object.shade_smooth()
    return o


def sphere(radius, loc, m, scale=(1, 1, 1), segs=20, rings=12):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=rings,
                                         radius=radius, location=loc)
    o = bpy.context.object
    o.scale = scale
    add_mat(o, m)
    bpy.ops.object.shade_smooth()
    return o


def torus(major, minor, loc, m, rot=(0, 0, 0), scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor,
                                     major_segments=24, minor_segments=8,
                                     location=loc, rotation=rot)
    o = bpy.context.object
    o.scale = scale
    add_mat(o, m)
    bpy.ops.object.shade_smooth()
    return o


def export(name):
    bpy.ops.object.select_all(action='SELECT')
    path = os.path.join(OUT, name)
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB',
                              use_selection=True, export_apply=True,
                              export_yup=True)
    print("EXPORT", path, os.path.getsize(path))


# ---------------------------------------------------------------- Agaleon
def make_agaleon():
    reset()
    stone = mat("agaleon_pedra", (0.34, 0.33, 0.30), 0.05, 0.82)
    shadow = mat("agaleon_sombra", (0.16, 0.15, 0.14), 0.05, 0.9)
    gold = mat("agaleon_ouro", (0.62, 0.46, 0.16), 0.85, 0.32)
    # pedestal + base
    cube((0.80, 0.62, 0.24), (0, 0, 0.12), stone, bevel=0.02)
    cube((0.68, 0.52, 0.08), (0, 0, 0.28), shadow, bevel=0.01)
    # robe (tapered) + drape folds
    cyl(0.34, 0.23, 1.28, (0, 0, 0.94), stone, verts=18)
    for i in range(7):
        a = math.tau * i / 7.0
        x, y = math.cos(a) * 0.28, math.sin(a) * 0.24
        c = cyl(0.045, 0.020, 1.05, (x, y, 0.88), shadow, verts=6,
                rot=(0, 0.07 * math.sin(a * 2), 0))
    # torso / shoulders / hooded head
    sphere(0.27, (0, 0, 1.60), stone, scale=(1.05, 0.72, 0.85))
    sphere(0.185, (0, -0.02, 1.98), shadow, scale=(1.0, 0.95, 1.05))
    sphere(0.23, (0, 0.05, 1.95), stone, scale=(1.0, 0.92, 1.08))
    # hood peak and veil sides
    cyl(0.03, 0.20, 0.34, (0, 0.06, 2.18), stone, verts=12)
    for sx in (-0.18, 0.18):
        cyl(0.10, 0.06, 0.72, (sx, 0.03, 1.72), stone, verts=10)
    # face shadow + closed eyes
    sphere(0.135, (0, -0.115, 1.96), shadow, scale=(0.86, 0.5, 1.05))
    for sx in (-0.055, 0.055):
        cube((0.06, 0.012, 0.010), (sx, -0.205, 1.985), gold, rot=(0, 0, 0))
    # arms and hands holding an orb
    for sx in (-0.34, 0.34):
        cyl(0.075, 0.055, 0.62, (sx, -0.08, 1.45), stone, verts=10,
            rot=(0.35, sx * 0.7, 0))
    sphere(0.075, (-0.11, -0.27, 1.24), stone)
    sphere(0.075, (0.11, -0.27, 1.24), stone)
    sphere(0.12, (0, -0.30, 1.22), gold, scale=(1, 1, 1))
    # gold triangle on chest
    cyl(0.001, 0.20, 0.36, (0, -0.265, 1.55), gold, verts=3)
    export("estatua_agaleon.glb")


# ---------------------------------------------------------------- Piedade
def make_piedade():
    reset()
    stone = mat("piedade_pedra", (0.40, 0.39, 0.36), 0.03, 0.88)
    dark = mat("piedade_sombra", (0.20, 0.19, 0.18), 0.03, 0.92)
    blue = mat("piedade_manto", (0.18, 0.24, 0.34), 0.05, 0.8)
    # rock base
    sphere(0.45, (0, 0, 0.08), dark, scale=(1.15, 0.95, 0.35))
    # kneeling robe
    cyl(0.36, 0.22, 0.62, (0, 0.05, 0.38), blue, verts=16)
    cyl(0.25, 0.19, 0.46, (0, -0.08, 0.80), blue, verts=16)
    # bent torso leaning forward
    sphere(0.24, (0, -0.12, 1.02), blue, scale=(0.95, 0.75, 1.25))
    # bowed head + veil
    sphere(0.17, (0, -0.30, 1.24), dark, scale=(0.95, 1.0, 0.95))
    sphere(0.24, (0, -0.22, 1.28), blue, scale=(1.0, 0.95, 1.05))
    cyl(0.04, 0.18, 0.30, (0, -0.14, 1.46), blue, verts=12)
    for sx in (-0.20, 0.20):
        cyl(0.09, 0.055, 0.62, (sx, -0.22, 1.18), blue, verts=10,
            rot=(0.65, sx * 0.5, 0))
    # hands covering face
    sphere(0.075, (-0.07, -0.43, 1.27), dark, scale=(0.9, 0.7, 1.15))
    sphere(0.075, (0.07, -0.43, 1.27), dark, scale=(0.9, 0.7, 1.15))
    # little gold tears (two thin drops)
    for sx in (-0.10, 0.10):
        sphere(0.022, (sx, -0.47, 1.16), mat("piedade_ouro", (0.72, 0.55, 0.20), 0.85, 0.3))
    export("piedade.glb")


# ---------------------------------------------------------------- Sino
def make_sino():
    reset()
    bronze = mat("sino_bronze", (0.44, 0.31, 0.12), 0.88, 0.38)
    dark = mat("sino_ferro", (0.08, 0.07, 0.06), 0.7, 0.55)
    # bell body: wide cone + rounded shoulder + lip
    cyl(0.185, 0.07, 0.30, (0, 0, 0.02), bronze, verts=24)
    sphere(0.145, (0, 0, 0.15), bronze, scale=(1.0, 1.0, 0.75))
    cyl(0.060, 0.045, 0.09, (0, 0, 0.25), bronze, verts=18)
    torus(0.185, 0.026, (0, 0, -0.135), bronze, scale=(1, 1, 0.8))
    torus(0.20, 0.014, (0, 0, -0.105), bronze)
    # crown loop + clapper
    torus(0.05, 0.016, (0, 0, 0.325), bronze, rot=(math.pi / 2, 0, 0))
    cyl(0.012, 0.012, 0.16, (0, 0, -0.09), dark, verts=8)
    sphere(0.046, (0, 0, -0.185), dark)
    export("sino.glb")


# ---------------------------------------------------------------- Mochila
def make_mochila():
    reset()
    fabric = mat("mochila_tecido", (0.19, 0.21, 0.15), 0.0, 0.94)
    pocket = mat("mochila_bolso", (0.16, 0.18, 0.13), 0.0, 0.95)
    strap = mat("mochila_tiras", (0.07, 0.065, 0.06), 0.15, 0.75)
    gold = mat("mochila_ziper", (0.62, 0.48, 0.18), 0.85, 0.32)
    # body (origin bottom, front = -Y)
    cube((0.36, 0.27, 0.40), (0, 0, 0.20), fabric, bevel=0.055)
    cube((0.37, 0.28, 0.07), (0, 0, 0.385), fabric, bevel=0.03)
    cube((0.25, 0.09, 0.17), (0, -0.155, 0.145), pocket, bevel=0.03)
    # zipper
    cube((0.30, 0.012, 0.016), (0, -0.145, 0.335), gold)
    cube((0.014, 0.012, 0.12), (0.142, -0.145, 0.275), gold)
    # top handle
    torus(0.075, 0.016, (0, 0.02, 0.445), strap, rot=(math.pi / 2, 0, 0), scale=(1, 1, 0.7))
    # shoulder straps at the back (+Y), loops down
    for sx in (-0.105, 0.105):
        torus(0.115, 0.020, (sx, 0.16, 0.24), strap,
              rot=(0, 0, 0), scale=(0.62, 0.35, 1.15))
        cube((0.05, 0.03, 0.34), (sx, 0.155, 0.20), strap, bevel=0.008)
    export("mochila.glb")


# ---------------------------------------------------------------- Confessionário
def make_confessionario():
    reset()
    wood = mat("conf_marrom", (0.25, 0.16, 0.095), 0.0, 0.86)
    wood2 = mat("conf_escuro", (0.15, 0.095, 0.055), 0.0, 0.9)
    cloth = mat("conf_cortina", (0.10, 0.03, 0.03), 0.0, 0.95)
    # plinth + corner posts
    cube((1.45, 1.00, 0.14), (0, 0, 0.07), wood2, bevel=0.02)
    for sx in (-0.66, 0.66):
        for sy in (-0.42, 0.42):
            cube((0.12, 0.12, 2.26), (sx, sy, 1.23), wood, bevel=0.015)
    # side and back walls
    cube((0.06, 0.90, 2.10), (-0.66, 0, 1.17), wood)
    cube((0.06, 0.90, 2.10), (0.66, 0, 1.17), wood)
    cube((1.40, 0.06, 2.10), (0, 0.42, 1.17), wood)
    # front panels around opening (opening 0.55 wide centered, front = -Y)
    for sx in (-0.43, 0.43):
        cube((0.44, 0.055, 1.00), (sx, -0.42, 0.62), wood)
        cube((0.44, 0.055, 0.92), (sx, -0.42, 1.82), wood2)
        for k in range(6):
            cube((0.025, 0.035, 0.86), (sx - 0.18 + k * 0.072, -0.46, 1.82), wood)
    cube((1.44, 0.07, 0.30), (0, -0.42, 2.18), wood)
    # inner curtain
    cube((0.58, 0.035, 2.10), (0, -0.30, 1.12), cloth)  # cortina vai até o piso (sem flutuar)
    # roof
    cube((1.54, 1.10, 0.10), (0, 0, 2.40), wood2, bevel=0.02)
    bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=1.05, radius2=0.06,
                                    depth=0.42, location=(0, 0, 2.66),
                                    rotation=(0, 0, math.pi / 4))
    roof = bpy.context.object
    roof.scale = (1.05, 0.78, 1.0)
    add_mat(roof, wood)
    export("confessionario.glb")


# ---------------------------------------------------------------- Crisálida
def make_crisalida():
    reset()
    chitin = mat("crisalida_quitina", (0.105, 0.075, 0.052), 0.25, 0.58)
    dark = mat("crisalida_escuro", (0.022, 0.017, 0.013), 0.1, 0.9)
    gold = mat("crisalida_ouro", (0.72, 0.50, 0.16), 0.88, 0.35)
    # main pod
    pod = sphere(1.0, (0, 0, 1.30), chitin, scale=(0.62, 0.58, 1.26), segs=28, rings=18)
    tex = bpy.data.textures.new("cris_noise", 'CLOUDS')
    tex.noise_scale = 0.55
    mod = pod.modifiers.new("disp", 'DISPLACE')
    mod.texture = tex
    mod.strength = 0.06
    bpy.context.view_layer.objects.active = pod
    bpy.ops.object.modifier_apply(modifier=mod.name)
    # ribs (torus rings) and gold veins
    for i, z in enumerate((0.28, 0.62, 1.0, 1.42, 1.82, 2.16, 2.40)):
        t = (z - 1.30) / 1.26
        rad = 0.60 * math.sqrt(max(0.12, 1.0 - t * t))
        torus(rad, 0.030, (0, 0, z), chitin, scale=(1.0, 0.94, 1.0))
    for i in range(8):
        a = math.tau * i / 8.0
        x, y = math.cos(a) * 0.55, math.sin(a) * 0.51
        cyl(0.016, 0.010, 2.20, (x, y, 1.32), gold, verts=6,
            rot=(0.10 * math.cos(a), 0.10 * math.sin(a), 0))
    # dark slit opening on front (-Y in Blender = +Z Godot)
    sphere(0.30, (0, -0.565, 1.30), dark, scale=(0.75, 0.22, 3.1))
    torus(0.32, 0.032, (0, -0.555, 1.30), gold, rot=(math.pi / 2, 0, 0), scale=(0.8, 1, 2.9))
    # root tendrils at the base
    for i in range(6):
        a = math.tau * i / 6.0
        cyl(0.07, 0.025, 0.75, (math.cos(a) * 0.55, math.sin(a) * 0.52, 0.16),
            chitin, verts=8, rot=(0.55 * math.sin(a), 0.55 * math.cos(a), 0))
    # top crown
    cyl(0.10, 0.02, 0.42, (0, 0, 2.66), chitin, verts=10)
    sphere(0.10, (0, 0, 2.90), gold)
    export("crisalida.glb")


for fn in (make_agaleon, make_piedade, make_sino, make_mochila, make_confessionario, make_crisalida):
    fn()
print("DONE")
