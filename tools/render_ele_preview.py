"""Renderiza um preview do GLB d'Ele para inspeção visual."""
from __future__ import annotations

import math
import os

import bpy
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GLB = os.path.join(ROOT, "assets", "models", "ele.glb")
OUT = os.path.join(ROOT, "docs", "img", "ele_preview.png")
os.makedirs(os.path.dirname(OUT), exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=GLB)

print("OBJETOS:", [(o.name, o.type) for o in bpy.data.objects])
for a in bpy.data.actions:
    print("ACAO:", a.name, tuple(a.frame_range))
for o in bpy.data.objects:
    if o.type == "MESH":
        print("MESH:", o.name, "dim", tuple(round(v, 2) for v in o.dimensions), "verts", len(o.data.vertices))

scene = bpy.context.scene
scene.render.engine = "BLENDER_EEVEE"
scene.render.resolution_x = 640
scene.render.resolution_y = 640
scene.render.film_transparent = False

# mundo escuro
world = bpy.data.worlds.new("W")
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.01, 0.012, 0.01, 1)
world.node_tree.nodes["Background"].inputs[1].default_value = 0.4
scene.world = world

# chão
bpy.ops.mesh.primitive_plane_add(size=10, location=(0, 0, 0))
floor = bpy.context.object
fm = bpy.data.materials.new("floor")
fm.use_nodes = True
fm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.06, 0.07, 0.06, 1)
fm.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.9
floor.data.materials.append(fm)

# luz principal
bpy.ops.object.light_add(type="AREA", location=(2.4, -3.2, 3.4))
key = bpy.context.object
key.data.energy = 350
key.data.size = 3.0
key.data.color = (0.9, 0.92, 0.8)

bpy.ops.object.light_add(type="AREA", location=(-2.8, -1.0, 2.0))
fill = bpy.context.object
fill.data.energy = 120
fill.data.size = 2.0
fill.data.color = (0.55, 0.65, 0.75)

bpy.ops.object.light_add(type="SPOT", location=(0.0, -1.4, 2.7))
rim = bpy.context.object
rim.data.energy = 220
rim.data.spot_size = math.radians(50)
rim.data.color = (1.0, 0.25, 0.18)

# câmera
bpy.ops.object.camera_add(location=(2.9, -4.6, 2.2))
cam = bpy.context.object
target = Vector((0, 0, 1.35))
direction = target - cam.location
cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
cam.data.lens = 58
scene.camera = cam

scene.frame_set(0)
scene.render.filepath = OUT
bpy.ops.render.render(write_still=True)
print("PREVIEW:", OUT)
