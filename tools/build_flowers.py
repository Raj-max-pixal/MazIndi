"""Flowering plants scanned from nature (Poly Haven, CC0), made light enough for a whole street of them.
usage: python build_flowers.py <download dir> <out dir> [name...]"""
import json, os, sys, urllib.request
import bpy, numpy as np
from mathutils import Vector
DL, OUT = sys.argv[1], sys.argv[2]; ONLY = sys.argv[3:]
# name: (model, triangles, how many of the pieces in the file, size factor)
P = {"periwinkle": ("periwinkle_plant", 5200, 9, 1.0), "gazania": ("flower_gazania", 4600, 9, 1.0), "sorrel": ("flower_empodium", 4200, 9, 1.0), "anthurium": ("anthurium_botany_01", 4200, 9, 1.0), "pot_a": ("potted_plant_02", 7000, 9, 1.0), "pot_b": ("potted_plant_04", 6100, 9, 1.0)}
def get(u): return urllib.request.urlopen(urllib.request.Request(u, headers={"User-Agent": "game-asset-tool"}), timeout=90).read()
for name, (src, tris, take, size) in P.items():
    if ONLY and name not in ONLY: continue
    d = f"{DL}/{src}"; os.makedirs(d, exist_ok=True); g = json.loads(get(f"https://api.polyhaven.com/files/{src}"))["gltf"]["1k"]["gltf"]; files = {os.path.basename(g["url"]): g["url"], **{k: v["url"] for k, v in g["include"].items()}}
    for k, u in files.items():
        p = os.path.normpath(f"{d}/{k}"); assert p.startswith(os.path.normpath(d)) and u.startswith("https://dl.polyhaven.org/"), k
        if not os.path.exists(p): os.makedirs(os.path.dirname(p), exist_ok=True); open(p, "wb").write(get(u))
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f"{d}/{os.path.basename(g['url'])}")
    ob = [o for o in bpy.data.objects if o.type == "MESH"]; print(name, [(o.name, len(o.data.polygons), [round(x, 2) for x in o.dimensions], [m.name for m in o.data.materials]) for o in ob])
    if not name.startswith("pot"):      # the pieces lie in a row like in a shop: set them together as one clump, the tallest in the middle
        ob.sort(key=lambda o: -o.dimensions.z); r = {"anthurium": .26}.get(name, .17)
        for i, o in enumerate(ob): a = i * 2.39996; k = r * (i / max(1, len(ob) - 1)) ** .5 * 1.5; z = o.matrix_world.translation.z; o.location = (np.cos(a) * k, np.sin(a) * k, 0); o.rotation_mode = "XYZ"; o.rotation_euler = (o.rotation_euler.x, o.rotation_euler.y, a * 2)
        bpy.context.view_layer.update()
    bpy.ops.object.select_all(action="DESELECT")
    for o in ob[:take]: o.select_set(True)
    bpy.context.view_layer.objects.active = ob[0]
    if len(ob) > 1: bpy.ops.object.join()
    o = bpy.context.object; bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM"); bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    o.data.calc_loop_triangles(); n = len(o.data.loop_triangles); m = o.modifiers.new("d", "DECIMATE"); m.ratio = min(1, tris / n); bpy.ops.object.modifier_apply(modifier="d")
    c = np.array([v.co for v in o.data.vertices]); lo, hi = c.min(0), c.max(0)
    for v in o.data.vertices: v.co = (v.co - Vector(((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, lo[2] if name.startswith("pot") else max(lo[2], 0)))) * size
    for q in [x for x in bpy.data.objects if x is not o]: bpy.data.objects.remove(q)
    for m in o.data.materials:
        nt = m.node_tree; bs = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
        for k in ("Normal", "Roughness", "Metallic"):
            for l in list(bs.inputs[k].links): nt.links.remove(l)
    for im in bpy.data.images:
        if im.size[0] > 512: im.scale(512, 512)
        im.pack()
    o.name = name; bpy.ops.export_scene.gltf(filepath=f"{OUT}/{name}.glb", export_format="GLB", export_animations=False)
    o.data.calc_loop_triangles(); print("DONE", name, n, "->", len(o.data.loop_triangles), "tris", np.round(hi - lo, 2), os.path.getsize(f"{OUT}/{name}.glb") // 1024, "KB")
