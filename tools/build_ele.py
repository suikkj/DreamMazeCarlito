"""Constrói o modelo 3D d'Ele no Blender 5.0 e exporta GLB para o Godot.

Uso:
    "C:/Program Files/Blender Foundation/Blender 5.0/blender.exe" -b --python tools/build_ele.py

O modelo é low-poly, com armature simples e cinco animações:
idle, walk, hunt, attack, listen. Sem assets de terceiros.
"""
from __future__ import annotations

import math
import os
import sys

import bpy
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "models", "ele.glb")
os.makedirs(os.path.dirname(OUT), exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.fps = 24


def material(name: str, color, rough=0.9, emission=None):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = rough
    if emission is not None:
        bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
        bsdf.inputs["Emission Strength"].default_value = 4.0
    return m


CLOTH = material("Ele_Cloth", (0.018, 0.020, 0.017), 0.95)
CLOTH2 = material("Ele_Coat", (0.028, 0.030, 0.026), 1.0)
TROUSER = material("Ele_Trouser", (0.065, 0.068, 0.060), 0.98)
BOOT = material("Ele_Boot", (0.012, 0.013, 0.011), 0.85)
SKIN = material("Ele_Skin", (0.30, 0.28, 0.23), 0.88)
HAT = material("Ele_Hat", (0.020, 0.022, 0.019), 0.9)
MOUTH = material("Ele_Mouth", (0.006, 0.005, 0.005), 1.0)
EYE = material("Ele_Eye", (0.25, 0.010, 0.008), 0.4, emission=(0.40, 0.012, 0.008))

parts = []


def add_cone(name, r1, r2, depth, loc, mat, vertices=10, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=r1, radius2=r2, depth=depth, location=loc, rotation=rot)
    ob = bpy.context.object
    ob.name = name
    ob.data.materials.append(mat)
    parts.append(ob)
    return ob


def add_cylinder(name, radius, depth, loc, mat, vertices=10, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc, rotation=rot)
    ob = bpy.context.object
    ob.name = name
    ob.data.materials.append(mat)
    parts.append(ob)
    return ob


def add_sphere(name, radius, loc, mat, scale=(1, 1, 1), segments=12, rings=8):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, radius=radius, location=loc)
    ob = bpy.context.object
    ob.name = name
    ob.scale = scale
    ob.data.materials.append(mat)
    parts.append(ob)
    return ob


def add_box(name, size, loc, mat):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc)
    ob = bpy.context.object
    ob.name = name
    ob.scale = size
    ob.data.materials.append(mat)
    parts.append(ob)
    return ob


# --- corpo (Blender Z-up; frente para -Y) ---------------------------------
add_cone("legs", 0.30, 0.24, 1.10, (0, 0, 0.62), TROUSER, vertices=8)
add_cylinder("leg_l", 0.105, 0.95, (-0.17, 0, 0.48), TROUSER, vertices=8)
add_cylinder("leg_r", 0.105, 0.95, (0.17, 0, 0.48), TROUSER, vertices=8)
add_box("foot_l", (0.18, 0.34, 0.14), (-0.17, -0.09, 0.07), BOOT)
add_box("foot_r", (0.18, 0.34, 0.14), (0.17, -0.09, 0.07), BOOT)
add_cone("coat", 0.50, 0.27, 1.55, (0, 0, 1.42), CLOTH2, vertices=10)
add_box("shoulders", (0.66, 0.28, 0.22), (0, 0, 2.02), CLOTH2)
# braços compridos, separados do casaco
add_cylinder("arm_l", 0.078, 1.25, (-0.46, 0, 1.48), CLOTH2, vertices=8, rot=(0, math.radians(7), 0))
add_cylinder("arm_r", 0.078, 1.25, (0.46, 0, 1.48), CLOTH2, vertices=8, rot=(0, math.radians(-7), 0))
add_sphere("hand_l", 0.095, (-0.50, 0, 0.82), SKIN, scale=(0.8, 0.7, 1.2))
add_sphere("hand_r", 0.095, (0.50, 0, 0.82), SKIN, scale=(0.8, 0.7, 1.2))
# pescoço e cabeça
add_cylinder("neck", 0.09, 0.22, (0, 0, 2.12), SKIN, vertices=8)
add_sphere("head", 0.20, (0, 0, 2.36), SKIN, scale=(1.0, 0.92, 1.22))
add_box("jaw", (0.20, 0.18, 0.16), (0, -0.05, 2.22), SKIN)
add_box("mouth", (0.11, 0.02, 0.018), (0, -0.195, 2.245), MOUTH)
# cartola
add_cylinder("brim", 0.42, 0.035, (0, 0, 2.56), HAT, vertices=16)
add_cylinder("crown", 0.22, 0.30, (0, 0, 2.72), HAT, vertices=12)
# olhos
add_sphere("eye_l", 0.024, (-0.075, -0.176, 2.39), EYE, scale=(1, 0.6, 1))
add_sphere("eye_r", 0.024, (0.075, -0.176, 2.39), EYE, scale=(1, 0.6, 1))

# junta tudo em um objeto
bpy.ops.object.select_all(action="DESELECT")
for p in parts:
    p.select_set(True)
bpy.context.view_layer.objects.active = parts[0]
bpy.ops.object.join()
body = bpy.context.object
body.name = "Ele_Body"
bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)

# --- armature --------------------------------------------------------------
bpy.ops.object.armature_add(enter_editmode=True, location=(0, 0, 0))
rig = bpy.context.object
rig.name = "Ele_Rig"
eb = rig.data.edit_bones
for b in list(eb):
    eb.remove(b)

bones = {
    "root": ((0, 0, 0.0), (0, 0, 0.15), None),
    "hips": ((0, 0, 0.85), (0, 0, 1.10), "root"),
    "spine": ((0, 0, 1.10), (0, 0, 1.55), "hips"),
    "chest": ((0, 0, 1.55), (0, 0, 1.98), "spine"),
    "neck": ((0, 0, 1.98), (0, 0, 2.18), "chest"),
    "head": ((0, 0, 2.18), (0, 0, 2.60), "neck"),
    "shoulder.L": ((0.05, 0, 1.95), (0.34, 0, 1.95), "chest"),
    "upper_arm.L": ((0.34, 0, 1.95), (0.42, 0, 1.48), "shoulder.L"),
    "forearm.L": ((0.42, 0, 1.48), (0.44, 0, 0.90), "upper_arm.L"),
    "shoulder.R": ((-0.05, 0, 1.95), (-0.34, 0, 1.95), "chest"),
    "upper_arm.R": ((-0.34, 0, 1.95), (-0.42, 0, 1.48), "shoulder.R"),
    "forearm.R": ((-0.42, 0, 1.48), (-0.44, 0, 0.90), "upper_arm.R"),
    "thigh.L": ((0.17, 0, 0.95), (0.17, 0, 0.52), "hips"),
    "shin.L": ((0.17, 0, 0.52), (0.17, 0, 0.10), "thigh.L"),
    "foot.L": ((0.17, 0, 0.10), (0.17, -0.24, 0.06), "shin.L"),
    "thigh.R": ((-0.17, 0, 0.95), (-0.17, 0, 0.52), "hips"),
    "shin.R": ((-0.17, 0, 0.52), (-0.17, 0, 0.10), "thigh.R"),
    "foot.R": ((-0.17, 0, 0.10), (-0.17, -0.24, 0.06), "shin.R"),
}
made = {}
for name, (h, t, parent) in bones.items():
    b = eb.new(name)
    b.head = Vector(h)
    b.tail = Vector(t)
    made[name] = b
for name, (h, t, parent) in bones.items():
    if parent:
        made[name].parent = made[parent]
        made[name].use_connect = False
bpy.ops.object.mode_set(mode="OBJECT")

# --- pesos rígidos por região ---------------------------------------------
def classify(v: Vector) -> str:
    x, y, z = v
    if z < 0.13:
        return "foot.L" if x >= 0 else "foot.R"
    if z < 0.52:
        return "shin.L" if x >= 0 else "shin.R"
    if z < 0.95:
        return "thigh.L" if x >= 0 else "thigh.R"
    if abs(x) > 0.30 and z < 1.95:
        side = "L" if x >= 0 else "R"
        return f"upper_arm.{side}" if z > 1.40 else f"forearm.{side}"
    if z < 1.10:
        return "hips"
    if z < 1.55:
        return "spine"
    if z < 1.98:
        return "chest"
    if z < 2.18:
        return "neck"
    return "head"


for name in bones:
    body.vertex_groups.new(name=name)
for v in body.data.vertices:
    g = classify(v.co)
    body.vertex_groups[g].add([v.index], 1.0, "REPLACE")

mod = body.modifiers.new("Armature", "ARMATURE")
mod.object = rig
body.parent = rig

# --- animações -------------------------------------------------------------
rig.animation_data_create()
for pb in rig.pose.bones:
    pb.rotation_mode = "XYZ"


def reset_pose():
    for pb in rig.pose.bones:
        pb.rotation_euler = (0, 0, 0)
        pb.location = (0, 0, 0)


def key_all(frame):
    for pb in rig.pose.bones:
        pb.keyframe_insert("rotation_euler", frame=frame)
        pb.keyframe_insert("location", frame=frame)


def make_action(name, length, fn, loop=True):
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    rig.animation_data.action = act
    frames = length + (1 if loop else 0)
    for i in range(frames):
        scene.frame_set(i)
        reset_pose()
        fn(i / max(1, length), i)
        key_all(i)
    return act


def idle(t, _i):
    rig.pose.bones["chest"].rotation_euler.x = math.sin(t * math.tau) * 0.025
    rig.pose.bones["head"].rotation_euler.x = math.sin(t * math.tau + 0.6) * 0.04
    rig.pose.bones["head"].rotation_euler.z = math.sin(t * math.tau * 0.5) * 0.05
    rig.pose.bones["upper_arm.L"].rotation_euler.x = math.sin(t * math.tau) * 0.03
    rig.pose.bones["upper_arm.R"].rotation_euler.x = -math.sin(t * math.tau) * 0.03


def walk(t, _i):
    s = math.sin(t * math.tau)
    c = math.cos(t * math.tau)
    rig.pose.bones["thigh.L"].rotation_euler.x = s * 0.55
    rig.pose.bones["thigh.R"].rotation_euler.x = -s * 0.55
    rig.pose.bones["shin.L"].rotation_euler.x = max(0.0, -s) * 0.7
    rig.pose.bones["shin.R"].rotation_euler.x = max(0.0, s) * 0.7
    rig.pose.bones["foot.L"].rotation_euler.x = -max(0.0, -s) * 0.3
    rig.pose.bones["foot.R"].rotation_euler.x = -max(0.0, s) * 0.3
    rig.pose.bones["upper_arm.L"].rotation_euler.x = -s * 0.35
    rig.pose.bones["upper_arm.R"].rotation_euler.x = s * 0.35
    rig.pose.bones["chest"].rotation_euler.x = 0.06
    rig.pose.bones["head"].rotation_euler.x = -0.04
    rig.pose.bones["hips"].location.z = abs(c) * 0.03


def hunt(t, _i):
    s = math.sin(t * math.tau)
    c = math.cos(t * math.tau)
    rig.pose.bones["thigh.L"].rotation_euler.x = s * 0.85
    rig.pose.bones["thigh.R"].rotation_euler.x = -s * 0.85
    rig.pose.bones["shin.L"].rotation_euler.x = max(0.0, -s) * 1.1
    rig.pose.bones["shin.R"].rotation_euler.x = max(0.0, s) * 1.1
    rig.pose.bones["upper_arm.L"].rotation_euler.x = -s * 0.8
    rig.pose.bones["upper_arm.R"].rotation_euler.x = s * 0.8
    rig.pose.bones["chest"].rotation_euler.x = 0.24
    rig.pose.bones["head"].rotation_euler.x = -0.18
    rig.pose.bones["hips"].location.z = abs(c) * 0.06


def attack(t, i):
    # 0-40% ergue os braços; 40-70% desce; 70-100% recupera
    if t < 0.4:
        k = t / 0.4
        rig.pose.bones["upper_arm.L"].rotation_euler.x = -1.4 * k
        rig.pose.bones["upper_arm.R"].rotation_euler.x = -1.4 * k
        rig.pose.bones["chest"].rotation_euler.x = -0.2 * k
    elif t < 0.7:
        k = (t - 0.4) / 0.3
        rig.pose.bones["upper_arm.L"].rotation_euler.x = -1.4 + 2.6 * k
        rig.pose.bones["upper_arm.R"].rotation_euler.x = -1.4 + 2.6 * k
        rig.pose.bones["chest"].rotation_euler.x = -0.2 + 0.6 * k
        rig.pose.bones["head"].rotation_euler.x = 0.3 * k
    else:
        k = (t - 0.7) / 0.3
        rig.pose.bones["upper_arm.L"].rotation_euler.x = 1.2 * (1 - k)
        rig.pose.bones["upper_arm.R"].rotation_euler.x = 1.2 * (1 - k)
        rig.pose.bones["chest"].rotation_euler.x = 0.4 * (1 - k)


def listen(t, _i):
    rig.pose.bones["head"].rotation_euler.z = 0.45 * math.sin(t * math.pi)
    rig.pose.bones["head"].rotation_euler.x = -0.12
    rig.pose.bones["chest"].rotation_euler.x = 0.08
    rig.pose.bones["upper_arm.L"].rotation_euler.x = -0.08
    rig.pose.bones["upper_arm.R"].rotation_euler.x = 0.08


make_action("idle", 72, idle, loop=True)
make_action("walk", 36, walk, loop=True)
make_action("hunt", 26, hunt, loop=True)
make_action("attack", 34, attack, loop=False)
make_action("listen", 60, listen, loop=True)
reset_pose()
rig.animation_data.action = bpy.data.actions.get("idle")

# --- export ----------------------------------------------------------------
bpy.ops.object.select_all(action="DESELECT")
body.select_set(True)
rig.select_set(True)
bpy.context.view_layer.objects.active = rig
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format="GLB",
    use_selection=True,
    export_animations=True,
    export_animation_mode="ACTIONS",
    export_apply=False,
    export_yup=True,
)
print("GLB:", OUT)
