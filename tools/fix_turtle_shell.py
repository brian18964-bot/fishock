"""The old turtle's shell kept whole while it moves (user report, 12/9: "龜殼在角色動作時，會有拉扯破圖，幫我修正好").

The user's Meshy turtle (Peaceful Turtle Sage) was auto-rigged in Mixamo; Mixamo's skin hangs a good part of the shell
on the shoulders, the upper legs, the neck and the arms (the shoulders alone lead some 15,000 of its vertices), so an
arm raised pulls the shell's rim out and folds its top and back. A shell is hard: here everything hard on the body -
the shell, its moss, the plastron, the rope belt, the beads, and the stole lying on them - follows the spine alone, all
of it with the same weights (TORSO), so it turns as one piece and never bends. The skin keeps Mixamo's weights, but
within EASE metres of the hard parts (over the skin) it eases over to theirs, so the arms, legs and neck come out of
the shell's openings and the shell's edge stays put.

What's hard and what's skin is read off the model's own picture (the Meshy original's texture, by each vertex's UV):
the skin is a grey green (hue SKIN_HUE, saturation under SKIN_SAT); the stole purple (STOLE_HUE); the shell a deeper
brown (BROWN). The rest, within the torso's box (TORSO_BOX), is hard - but the front of the neck is a pale cream much
like the plastron's, so whatever Mixamo already gives the neck and head (NECK_LED or more) and isn't stole or brown
stays skin. Then the odd dark scale on an arm (a speck cut off from the shell) goes back to the skin, and the odd pale
spot on the shell (a small island of skin colour within it, under HOLE vertices) to the shell. The Mixamo export
carries no texture or UVs of its own, so they're carried over from the original, polygon for polygon (the same
vertices, in another order).

  bpyenv/bin/python tools/fix_turtle_shell.py -- MESHY_ORIGINAL.fbx MIXAMO_SKINNED.fbx OUT.fbx [OUT.npz]

OUT.fbx: the skinned turtle with its texture and the fixed weights, its clip as Mixamo gave it (it can go back into
Mixamo as a rigged character to try other clips, or on into tools/build_meshy_character.py as the `mixamo` rig).
OUT.npz: the weights alone (the vertex groups' names and an n x groups array), for a look at them.
"""
import colorsys
import os
import sys

import bpy
import numpy as np
from mathutils import kdtree
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components, dijkstra

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
ORIGINAL, SKINNED, OUT = args[:3]
OUT_NPZ = args[3] if len(args) > 3 else ""

# (hue in degrees, saturation 0..1 - measured on the turtle's picture: the arms, legs, neck and head are hue 40-58,
# saturation 0.16-0.32, the front of the neck hue 38-43 at about 0.29; the shell hue 33-42, saturation 0.35-0.5; the
# plastron and belt hue 30-45, paler and brighter; the stole hue 260-320)
SKIN_HUE = (43.0, 63.0)
SKIN_SAT = 0.27
STOLE_HUE = (245.0, 335.0)
BROWN = {"hue": 38.0, "sat": 0.33}
# (how much of a vertex Mixamo gives the neck and head for it to be the neck's, unless it's stole or brown)
NECK_LED = 0.15
# (vertices: a patch of skin colour within the shell this small is the shell's)
HOLE = 300
# (m, in the rest pose, z up: the torso's box - from under the shell's lower rim to over its top, out to its sides)
TORSO_BOX = {"z": (-0.56, 0.62), "x": 0.46}
# The hard parts' weights - one set for all of them, so they move as one piece (the chest leading, as a turtle's
# shell is fused to its ribs and spine).
TORSO = {"Hips": 0.1, "Spine": 0.2, "Spine1": 0.3, "Spine2": 0.4}
# How far (m, over the skin) the skin round the hard parts eases over to their weights. The bend the shell no longer
# takes is the skin's now, where an arm or the neck leaves the shell, and a wider way spreads it: over the Talking
# clip the worst 1% of the skin's edges stretch 140% at 5 cm, 110% at 8 cm, 95% at 12 cm (Mixamo's own skin: 70%,
# with the shell stretching as much as 4,700% in places); a shorter way round the neck only made a sharper crease there.
EASE = 0.08


def bone(name: str) -> str:
    return "mixamorig:" + name


def load():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=ORIGINAL)
    src = [o for o in bpy.context.scene.objects if o.type == "MESH"][0]
    src.name = "MeshyOriginal"
    bpy.ops.import_scene.fbx(filepath=SKINNED)
    arm = [o for o in bpy.context.scene.objects if o.type == "ARMATURE"][0]
    dst = [o for o in bpy.context.scene.objects if o.type == "MESH" and o is not src][0]
    return src, arm, dst


def vertex_match(src, dst) -> list:
    """Each of the skinned mesh's vertices, the original's at the same place (rest pose)."""
    kd = kdtree.KDTree(len(src.data.vertices))
    for v in src.data.vertices:
        kd.insert(src.matrix_world @ v.co, v.index)
    kd.balance()
    out = []
    worst = 0.0
    for v in dst.data.vertices:
        _co, i, d = kd.find(dst.matrix_world @ v.co)
        out.append(i)
        worst = max(worst, d)
    print("vertices matched, farthest %.6f m" % worst)
    return out


def carry_uvs(src, dst, match: list) -> None:
    """The original's UVs and material onto the skinned mesh, polygon for polygon (seams and all)."""
    by_key = {}
    for p in src.data.polygons:
        by_key[tuple(sorted(p.vertices))] = p
    suv = src.data.uv_layers.active.data
    if not dst.data.uv_layers:
        dst.data.uv_layers.new(name="UVMap")
    duv = dst.data.uv_layers.active.data
    missing = 0
    for p in dst.data.polygons:
        sp = by_key.get(tuple(sorted(match[v] for v in p.vertices)))
        if sp is None:
            missing += 1
            continue
        at = {src.data.loops[li].vertex_index: li for li in sp.loop_indices}
        for li in p.loop_indices:
            duv[li].uv = suv[at[match[dst.data.loops[li].vertex_index]]].uv
    print("uvs carried, %d polygons without a match" % missing)
    dst.data.materials.clear()
    dst.data.materials.append(src.data.materials[0])


def picture_of(src):
    for node in src.data.materials[0].node_tree.nodes:
        if node.type == "TEX_IMAGE" and node.image is not None:
            links = [l for l in node.outputs[0].links if l.to_socket.name == "Base Color"]
            if links:
                return node.image
    raise SystemExit("no base colour picture on the original")


def colours(src, dst, match: list) -> np.ndarray:
    """Each skinned vertex's hue (degrees), saturation and value off the original's picture."""
    img = picture_of(src)
    w, h = img.size
    px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
    suv = src.data.uv_layers.active.data
    vuv = np.zeros((len(src.data.vertices), 2))
    for p in src.data.polygons:
        for li in p.loop_indices:
            vuv[src.data.loops[li].vertex_index] = suv[li].uv
    out = np.zeros((len(dst.data.vertices), 3))
    for i, si in enumerate(match):
        u, v = vuv[si]
        r, g, b = px[min(h - 1, max(0, int(v * h))), min(w - 1, max(0, int(u * w))), :3]
        hh, ss, vv = colorsys.rgb_to_hsv(float(r), float(g), float(b))
        out[i] = (hh * 360.0, ss, vv)
    return out


def parts(mask: np.ndarray, edges: np.ndarray) -> np.ndarray:
    """Each vertex's connected piece within the mask (-1 outside it)."""
    n = len(mask)
    keep = mask[edges[:, 0]] & mask[edges[:, 1]]
    e = edges[keep]
    graph = coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n))
    _k, label = connected_components(graph, directed=False)
    return np.where(mask, label, -1)


def classify(co: np.ndarray, hsv: np.ndarray, W: np.ndarray, names: list, edges: np.ndarray) -> np.ndarray:
    """Which vertices are hard (see the top)."""
    hue, sat = hsv[:, 0], hsv[:, 1]
    skin = (hue >= SKIN_HUE[0]) & (hue <= SKIN_HUE[1]) & (sat < SKIN_SAT)
    stole = (hue >= STOLE_HUE[0]) & (hue <= STOLE_HUE[1])
    brown = (hue < BROWN["hue"]) & (sat > BROWN["sat"])
    inside = (co[:, 2] > TORSO_BOX["z"][0]) & (co[:, 2] < TORSO_BOX["z"][1]) & (np.abs(co[:, 0]) < TORSO_BOX["x"])
    led = [j for j, nm in enumerate(names) if nm in (bone("Neck"), bone("Head"))]
    neck = (W[:, led].sum(axis=1) >= NECK_LED) & ~stole & ~brown
    hard = inside & ~skin & ~neck
    # (the shell's one piece: specks cut off from it go back to the skin)
    label = parts(hard, edges)
    count = np.bincount(label[hard])
    hard &= label == int(count.argmax())
    # (and small islands of skin colour within it go to the shell)
    label = parts(~hard, edges)
    size = np.bincount(label[~hard])
    hard |= ~hard & inside & (size[np.maximum(label, 0)] < HOLE)
    return hard


def fix(arm, dst, hsv: np.ndarray) -> tuple:
    arm.data.pose_position = "REST"
    bpy.context.view_layer.update()
    co = np.array([tuple(dst.matrix_world @ v.co) for v in dst.data.vertices])
    names = [g.name for g in dst.vertex_groups]
    for b in TORSO:
        if bone(b) not in names:
            dst.vertex_groups.new(name=bone(b))
            names.append(bone(b))
    n = len(dst.data.vertices)
    W = np.zeros((n, len(names)))
    for v in dst.data.vertices:
        for g in v.groups:
            W[v.index, g.group] = g.weight
    edges = np.zeros(len(dst.data.edges) * 2, dtype=np.int64)
    dst.data.edges.foreach_get("vertices", edges)
    hard = classify(co, hsv, W, names, edges.reshape(-1, 2))
    torso = np.zeros(len(names))
    for b, w in TORSO.items():
        torso[names.index(bone(b))] = w
    new = W.copy()
    new[hard] = torso
    # The skin round the hard parts eases over to them, by its distance from the nearest one measured over the skin
    # (an arm hanging by the shell's side is close to it through the air, not over the skin, and keeps its own).
    e = edges.reshape(-1, 2)
    length = np.linalg.norm(co[e[:, 0]] - co[e[:, 1]], axis=1) + 1e-9
    graph = coo_matrix((length, (e[:, 0], e[:, 1])), shape=(n, n)).tocsr()
    far = dijkstra(graph, directed=False, indices=np.nonzero(hard)[0], min_only=True, limit=EASE)
    near = ~hard & (far < EASE)
    t = 1.0 - far[near] / EASE
    t = (t * t * (3.0 - 2.0 * t))[:, None]
    new[near] = W[near] * (1.0 - t) + torso[None, :] * t
    eased = int(near.sum())
    sums = new.sum(axis=1, keepdims=True)
    new = np.where(sums > 0, new / np.maximum(sums, 1e-9), new)
    print("hard %d, skin %d (eased round the hard parts %d)" % (int(hard.sum()), int((~hard).sum()), eased))
    # (the weights written back)
    for g in dst.vertex_groups:
        dst.vertex_groups.remove(g)
    groups = [dst.vertex_groups.new(name=nm) for nm in names]
    for j, g in enumerate(groups):
        col = new[:, j]
        for i in np.nonzero(col > 1e-4)[0]:
            g.add([int(i)], float(col[i]), "REPLACE")
    arm.data.pose_position = "POSE"
    return new, names, hard


def main() -> None:
    src, arm, dst = load()
    match = vertex_match(src, dst)
    carry_uvs(src, dst, match)
    hsv = colours(src, dst, match)
    new, names, hard = fix(arm, dst, hsv)
    if OUT_NPZ:
        np.savez_compressed(OUT_NPZ, names=np.array(names), w=new.astype(np.float32), hard=hard)
    bpy.data.objects.remove(src, do_unlink=True)
    # (the scene spans the clip, so the take baked is the clip's own frames)
    # The exporter writes frame f at f / fps seconds and the importer reads 0 s as frame 1, so the clip is moved to
    # start at frame 0 here to come back where it was (frames 1-119 stay 1-119).
    act = arm.animation_data.action if arm.animation_data else None
    if act is not None:
        first, last = int(act.frame_range[0]), int(act.frame_range[1])
        for layer in act.layers:
            for strip in layer.strips:
                for bag in strip.channelbags:
                    for fc in bag.fcurves:
                        for k in fc.keyframe_points:
                            k.co.x -= first
                            k.handle_left.x -= first
                            k.handle_right.x -= first
        scene = bpy.context.scene
        scene.frame_start, scene.frame_end = 0, last - first
        print("clip %s, frames %d-%d at %s fps" % (act.name, first, last, scene.render.fps))
    bpy.ops.object.select_all(action="SELECT")
    # (the clip as one take: with NLA strips asked for and none there, the exporter would leave it out)
    bpy.ops.export_scene.fbx(filepath=OUT, use_selection=True, path_mode="COPY", embed_textures=True,
        add_leaf_bones=False, bake_anim=True, bake_anim_use_all_actions=False, bake_anim_use_nla_strips=False)
    print("written", OUT, os.path.getsize(OUT))


main()
