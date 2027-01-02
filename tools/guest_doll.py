"""A downloaded figure that cannot walk (no bones, no painted face) becomes a doll for the clothes shops: the clothes keep their colours, skin, hair and eyes turn to cream.
   python3 -I tools/guest_doll.py <in.fbx> <out.glb> <height> <triangles> <dress|suit>      See docs/GUESTS.md."""
import bpy, bmesh, sys, re
src, out, H, N, kind = sys.argv[-5:]; H = float(H); N = int(N); bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=src)
CREAM = (.80, .74, .66); DROP = {"dress": r"flanc", "suit": r"ear_dummy|eyelash|^eye_|^MatShape"}[kind]
def look(o, m):      # (material, colour)
    c = tuple(m.diffuse_color[:3]) if m else CREAM; n = m.name if m else ""
    if kind == "dress": return ("cloth", c) if n.startswith("clth") else (("gloss", c) if re.match("shoes|accs", n) else ("skin", CREAM))
    if re.match("bodyShape|MV_Hair", o.name): return "skin", CREAM
    if o.name.startswith("shoes"): return "gloss", (.05, .035, .025)
    if min(c) > .95: return "cloth", (.86, .86, .84)
    return "cloth", ((.030, .040, .085) if c[2] < .5 else (.72, .78, .86))      # the jacket, the shirt
M = {}
def mat(k, c):
    k2 = k + "_%02x%02x%02x" % tuple(int(x * 255) for x in c)
    if k2 not in M:
        m = bpy.data.materials.new(k2); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (*c, 1); b.inputs["Roughness"].default_value = {"skin": .38, "cloth": .82, "gloss": .22}[k]; M[k2] = m
    return M[k2]
obs = []
for o in list(bpy.data.objects):
    if o.type != "MESH" or re.search(DROP, o.name): bpy.data.objects.remove(o); continue
    for s in o.material_slots: s.material = mat(*look(o, s.material))
    if kind == "suit" and re.search("bodyShape", o.name):      # only the head and the hands are seen
        b = bmesh.new(); b.from_mesh(o.data); W = o.matrix_world; top = max((W @ v.co).z for v in b.verts); bmesh.ops.delete(b, geom=[v for v in b.verts if (W @ v.co).z < top * .80 and not (abs((W @ v.co).x) > .165 and (W @ v.co).z > top * .36 and (W @ v.co).z < top * .50)], context="VERTS"); b.to_mesh(o.data); b.free()
    obs.append(o)
def thin(o, want):
    b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.remove_doubles(b, verts=b.verts, dist=.0008); b.to_mesh(o.data); b.free(); o.data.calc_loop_triangles(); n = len(o.data.loop_triangles)
    if n > want: bpy.context.view_layer.objects.active = o; d = o.modifiers.new("d", "DECIMATE"); d.ratio = want / n; bpy.ops.object.modifier_apply(modifier="d")
if len(obs) > 3:      # a garment made of many pieces: every piece gets its share by its size, or the seams break
    W = {o: o.matrix_world.copy() for o in obs}
    for o in obs: o.data = o.data.copy(); o.data.transform(W[o]); o.parent = None
    for o in obs: o.matrix_world.identity()
    bpy.context.view_layer.update()
    from mathutils.bvhtree import BVHTree; from mathutils import Vector; import math      # linings and everything below the clothes is never seen: away with it
    P, F = [], []
    for o in obs: n0 = len(P); P += [v.co.copy() for v in o.data.vertices]; F += [[i + n0 for i in f.vertices] for f in o.data.polygons]
    B = BVHTree.FromPolygons(P, F); D = [Vector((math.cos(i * 2.4) * math.sqrt(1 - z * z), math.sin(i * 2.4) * math.sqrt(1 - z * z), z)) for i in range(90) for z in [1 - 2 * (i + .5) / 90]]
    for o in obs:
        b = bmesh.new(); b.from_mesh(o.data); b.faces.ensure_lookup_table(); dead = []
        for f in b.faces:
            c = f.calc_center_median(); u = f.normal
            if not any(B.ray_cast(c + d * .0015, d)[0] is None for d in D if d.dot(u) > .15): dead.append(f)
        bmesh.ops.delete(b, geom=dead, context="FACES"); b.to_mesh(o.data); b.free()
    obs = [o for o in obs if len(o.data.polygons)]
    A = {o: sum(p.area for p in o.data.polygons) * (3 if re.search("bodyShape|Hair|shoes", o.name) else 1) for o in obs}; T = sum(A.values())
    for o in obs: thin(o, max(40, int(N * A[o] / T)))
    N = 10 ** 9      # enough
bpy.ops.object.select_all(action="DESELECT")
for o in obs: o.select_set(True)
bpy.context.view_layer.objects.active = obs[0]; print("PARTS", [(x.name[-9:], len(x.data.polygons)) for x in obs]); bpy.ops.object.join(); o = bpy.context.object; bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.remove_doubles(b, verts=b.verts, dist=.0016 if kind == "dress" else .0004); b.to_mesh(o.data); b.free(); o.data.calc_loop_triangles(); n = len(o.data.loop_triangles)
d = o.modifiers.new("d", "DECIMATE"); d.ratio = min(1, N / n); bpy.ops.object.modifier_apply(modifier="d")
V = [v.co for v in o.data.vertices]; lo = [min(v[i] for v in V) for i in range(3)]; hi = [max(v[i] for v in V) for i in range(3)]; k = H / (hi[2] - lo[2])
for v in o.data.vertices: v.co = ((v.co.x - (lo[0] + hi[0]) / 2) * k, (v.co.y - (lo[1] + hi[1]) / 2) * k, (v.co.z - lo[2]) * k)
for p in o.data.polygons: p.use_smooth = True
while o.data.uv_layers: o.data.uv_layers.remove(o.data.uv_layers[0])
while o.data.color_attributes: o.data.color_attributes.remove(o.data.color_attributes[0])
o.data.calc_loop_triangles(); print("DOLL", out, "tris", n, ">", len(o.data.loop_triangles), "materials", [m.name for m in o.data.materials if m]); bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_yup=True, export_animations=False, use_selection=True)
