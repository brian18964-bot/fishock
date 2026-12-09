"""The old turtle's crook (user request, 12/9: "老龜取代柳" - the user's Meshy "Fisherman's Crook", the staff the elder
by the altar holds): our own copy of it for the game - brought down from Meshy's 27,600 triangles to TRIS, sized to
LENGTH (m, foot to the top of its hook: a little taller than the turtle), stood with its foot's tip at the origin and
its shaft up +Y (Godot's frame), its picture brought down to PICTURE px (JPEG). Only the colour picture goes along:
seen from the night's camera, Meshy's normal, roughness and metal pictures added nothing but size.

  bpyenv/bin/python tools/make_crook.py -- MESHY_CROOK.fbx OUT.glb   (repo root; the source stays out of the repo)

RunView3D hangs it in the turtle's right hand (its foot on the ground where it stands in Idle).
"""
import sys

import bpy
import numpy as np

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
SRC, OUT = args[:2]
TRIS = 5000
LENGTH = 1.65
PICTURE = 1024


def main() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=SRC)
    for o in list(bpy.context.scene.objects):
        if o.type != "MESH":
            bpy.data.objects.remove(o, do_unlink=True)
    ob = [o for o in bpy.context.scene.objects if o.type == "MESH"][0]
    bpy.context.view_layer.objects.active = ob
    ob.select_set(True)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    # (fewer triangles, its UVs kept)
    tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
    mod = ob.modifiers.new("down", "DECIMATE")
    mod.ratio = min(1.0, TRIS / max(tris, 1))
    bpy.ops.object.modifier_apply(modifier=mod.name)
    # (its length up Blender's z: sized, its foot's tip on the origin - the middle of its lowest part)
    co = np.array([tuple(v.co) for v in ob.data.vertices])
    k = LENGTH / float(co[:, 2].max() - co[:, 2].min())
    low = co[co[:, 2] < co[:, 2].min() + 0.05 * (co[:, 2].max() - co[:, 2].min())]
    foot = np.array([low[:, 0].mean(), low[:, 1].mean(), co[:, 2].min()])
    for v in ob.data.vertices:
        v.co = (np.array(tuple(v.co)) - foot) * k
    ob.data.update()
    # (the colour picture alone, smaller)
    mat = ob.data.materials[0]
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    for name in ("Normal", "Metallic", "Roughness"):
        for link in list(bsdf.inputs[name].links):
            nt.links.remove(link)
    bsdf.inputs["Metallic"].default_value = 0.0
    bsdf.inputs["Roughness"].default_value = 0.8
    for node in nt.nodes:
        if node.type == "TEX_IMAGE" and node.image is not None and node.image.size[0] > PICTURE:
            node.image.scale(PICTURE, PICTURE)
    ob.name = "Crook"
    bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", use_selection=True, export_image_format="JPEG",
                              export_jpeg_quality=85, export_yup=True)
    print("crook: %d triangles, %.2f m, written to %s" % (sum(len(p.vertices) - 2 for p in ob.data.polygons), LENGTH, OUT))


main()
