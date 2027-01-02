"""Turns a downloaded, rigged person (FBX) into a figure of the game: our 27 bones, few triangles, packed pictures, skin that takes our tones.
   python3 -I tools/guest_people.py <config.json> <name> <out.glb>
The downloaded files and the results are not part of this repository (their licence allows use inside a game, not passing them on); see docs/GUESTS.md."""
import bpy, sys, json, re, io, os, struct
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
cfg = json.load(open(sys.argv[-3]))[sys.argv[-2]]; OUT = sys.argv[-1]
B = ["hips", "spine", "chest", "neck", "head"] + [f"{b}_{s}" for s in "LR" for b in ("shoulder", "upperarm", "forearm", "hand", "fingersA", "fingersB", "thumb", "thigh", "shin", "foot", "toe")]
BI = {b: i for i, b in enumerate(B)}
PAR = {"spine": "hips", "chest": "spine", "neck": "chest", "head": "neck", "shoulder": "chest", "upperarm": "shoulder", "forearm": "upperarm", "hand": "forearm", "fingersA": "hand", "fingersB": "fingersA", "thumb": "hand", "thigh": "hips", "shin": "thigh", "foot": "shin", "toe": "foot"}
def parent(b): k, _, s = b.partition("_"); p = PAR.get(k); return None if p is None else (p + "_" + s if p + "_" + s in BI else p)
UE = [("pelvis", "hips"), ("spine_01", "spine"), ("spine_0[23]", "chest"), ("neck_01", "neck"), ("head", "head"), ("clavicle", "shoulder"), ("upperarm(_twist_01)?", "upperarm"), ("lowerarm(_twist_01)?", "forearm"), ("hand", "hand"), ("(index|middle|ring|pinky)_01", "fingersA"), ("(index|middle|ring|pinky)_0[23]", "fingersB"), ("thumb_0[123]", "thumb"), ("thigh(_twist_01)?", "thigh"), ("calf(_twist_01)?", "shin"), ("foot", "foot"), ("ball", "toe")]
CC = [("(Hip|Pelvis|BoneRoot)", "hips"), ("Waist", "spine"), ("(Spine0[12]|RibsTwist|Breast)", "chest"), ("NeckTwist0[12]", "neck"), ("(Head|FacialBone|JawRoot|Tongue0.|Teeth0.|Eye|UpperJaw)", "head"), ("Clavicle", "shoulder"), ("Upperarm(Twist0.)?", "upperarm"), ("(Forearm(Twist0.)?|ElbowShareBone)", "forearm"), ("Hand", "hand"), ("(Index|Mid|Ring|Pinky)1", "fingersA"), ("(Index|Mid|Ring|Pinky)[23]", "fingersB"), ("Thumb[123]", "thumb"), ("Thigh(Twist0.)?", "thigh"), ("(Calf(Twist0.)?|KneeShareBone)", "shin"), ("Foot", "foot"), ("(ToeBase|ToeBaseShareBone|.*Toe1)", "toe")]
AT = {"hips": ("pelvis", "CC_Base_Pelvis"), "spine": ("spine_01", "CC_Base_Waist"), "chest": ("spine_02", "CC_Base_Spine01"), "neck": ("neck_01", "CC_Base_NeckTwist01"), "head": ("head", "CC_Base_Head"), "shoulder": ("clavicle_s", "CC_Base_S_Clavicle"), "upperarm": ("upperarm_s", "CC_Base_S_Upperarm"), "forearm": ("lowerarm_s", "CC_Base_S_Forearm"), "hand": ("hand_s", "CC_Base_S_Hand"), "fingersA": ("middle_01_s", "CC_Base_S_Mid1"), "fingersB": ("middle_02_s", "CC_Base_S_Mid2"), "thumb": ("thumb_02_s", "CC_Base_S_Thumb2"), "thigh": ("thigh_s", "CC_Base_S_Thigh"), "shin": ("calf_s", "CC_Base_S_Calf"), "foot": ("foot_s", "CC_Base_S_Foot"), "toe": ("ball_s", "CC_Base_S_ToeBase")}
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=cfg["fbx"]) if not cfg["fbx"].endswith(".blend") else bpy.ops.wm.open_mainfile(filepath=cfg["fbx"])
arm = max((o for o in bpy.data.objects if o.type == "ARMATURE"), key=lambda a: len(a.data.bones)); cc = "CC_Base_Hip" in arm.data.bones
mix = "mixamorig:Hips" in arm.data.bones
MX = {"hips": "Hips", "spine": "Spine1", "chest": "Spine2", "neck": "Neck", "head": "Head", "shoulder": "Shoulder", "upperarm": "Arm", "forearm": "ForeArm", "hand": "Hand", "fingersA": "HandMiddle1", "fingersB": "HandMiddle2", "thumb": "HandThumb1", "thigh": "UpLeg", "shin": "Leg", "foot": "Foot", "toe": "ToeBase"}
def mixed(n):
    n = n.replace("mixamorig:", ""); s = "L" if n.startswith("Left") else ("R" if n.startswith("Right") else ""); n = n[4:] if s == "L" else (n[5:] if s else n)
    if n == "Spine": return "hips"
    if re.fullmatch(r"Hand(Index|Middle|Ring|Pinky)1", n): return "fingersA_" + s
    if re.fullmatch(r"Hand(Index|Middle|Ring|Pinky)[2-4]", n): return "fingersB_" + s
    if n.startswith("HandThumb"): return "thumb_" + s
    for b, x in MX.items():
        if x == n: return b + "_" + s if s else b
    return None
if cfg.get("lying"):      # some skeletons lie on their back at rest and only their first movement stands them up
    R_ = __import__("mathutils").Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1)))
    for o in [o for o in bpy.data.objects if o.parent is None]: o.matrix_world = R_ @ o.matrix_world
    bpy.context.view_layer.update()
def ours(n):
    if mix: return mixed(n)
    if cc:
        n = n.replace("CC_Base_", ""); s = "L" if n.startswith("L_") else ("R" if n.startswith("R_") else ""); n = n[2:] if s else n; T = CC
    else: s = "L" if n.endswith("_l") else ("R" if n.endswith("_r") else ""); n = n[:-2] if s else n; T = UE
    for p, b in T:
        if re.fullmatch(p, n): return b + "_" + s if b + "_L" in BI else b
    return None
def mapped(n):      # a face bone follows the head: the nearest ancestor we know
    b = arm.data.bones.get(n)
    while b:
        o = ours(b.name)
        if o: return BI[o]
        b = b.parent
    return None
def up(v): return np.stack([v[..., 0], v[..., 2], -v[..., 1]], -1)      # Blender to the game: y up, looking along +z
J = np.zeros((len(B), 3))
for b in B:
    k, _, s = b.partition("_"); n = "mixamorig:" + {"L": "Left", "R": "Right", "": ""}[s] + MX[k] if mix else AT[k][1 if cc else 0]; n = n if mix else n.replace("_S_", f"_{s}_") if cc else (n[:-2] + "_" + s.lower() if n.endswith("_s") else n); J[BI[b]] = up(np.array(arm.matrix_world @ arm.data.bones[n].head_local))
if cfg.get("bones"): J = J[0] + (J - J[0]) * cfg["bones"]      # some files carry a skeleton of another size
def pic(m, sock):
    if m.name in cfg.get("tx", {}) or m.name.split("_", 1)[-1] in cfg.get("tx", {}): p = (cfg["tx"].get(m.name) or cfg["tx"][m.name.split("_", 1)[-1]]).get(sock); return Image.open(p) if p else None
    if not m.use_nodes: return None
    for n in m.node_tree.nodes:
        if n.type != "BSDF_PRINCIPLED": continue
        L = list(n.inputs[sock].links)
        while L:
            f = L[0].from_node
            if f.type == "TEX_IMAGE" and f.image:
                i = f.image; w, h = i.size
                if not w: return None
                a = np.empty(w * h * 4, "f4"); i.pixels.foreach_get(a); a = a.reshape(h, w, 4)[::-1]; return Image.fromarray((a * 255).clip(0, 255).astype("u1"), "RGBA")
            L = [l for q in f.inputs for l in q.links]
    return None
for o in bpy.data.objects:      # the shape at rest, not the one of a movement that came along
    if o.type == "MESH":
        for q in list(o.modifiers):
            if q.type == "ARMATURE": o.modifiers.remove(q)
def take(o, mats, ratio):
    """triangles of the surfaces `mats` of a thing: corners, pictures' places, weights"""
    me = o.data.copy(); q = bpy.data.objects.new("t", me); bpy.context.scene.collection.objects.link(q); q.matrix_world = o.matrix_world
    for g in o.vertex_groups: q.vertex_groups.new(name=g.name)
    import bmesh
    bm = bmesh.new(); bm.from_mesh(me); idx = {i for i, m in enumerate(me.materials) if m and m.name in mats}
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index not in idx], context="FACES")
    if cover and any(re.search(cfg["skin_hide"], m) for m in mats):      # skin under the clothes: nobody sees it, and it would poke through
        M = q.matrix_world; N = M.to_3x3().inverted().transposed(); hid = set()
        for v in bm.verts:
            p = M @ v.co; n = (N @ v.normal).normalized(); h = cover.ray_cast(p - n * .004, n, .07); h2 = cover.ray_cast(p - n * .03, n, .034)
            if h[0] or h2[0]: hid.add(v)
        for _ in range(cfg.get("rim", 2)):      # keep a rim at cuffs and collar
            hid -= {v for v in hid if any(e.other_vert(v) not in hid for e in v.link_edges)}
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if all(v in hid for v in f.verts)], context="FACES")
    bm.to_mesh(me); bm.free()
    if ratio < 1.0 and len(me.polygons): d = q.modifiers.new("d", "DECIMATE"); d.ratio = ratio; d.use_collapse_triangulate = True; d.use_symmetry = False
    t = q.modifiers.new("t", "TRIANGULATE"); bpy.context.view_layer.update(); e = q.evaluated_get(bpy.context.evaluated_depsgraph_get()); m2 = e.to_mesh(); M = np.array(q.matrix_world)
    V = np.empty(len(m2.vertices) * 3); m2.vertices.foreach_get("co", V); V = up((np.c_[V.reshape(-1, 3), np.ones(len(V) // 3)] @ M.T)[:, :3]); L = np.empty(len(m2.loops), int); m2.loops.foreach_get("vertex_index", L); U = np.zeros(len(L) * 2); m2.uv_layers[0].data.foreach_get("uv", U); U = U.reshape(-1, 2); MI = np.repeat([p.material_index for p in m2.polygons], 3) if len(m2.polygons) else np.zeros(0, int)
    gm = [mapped(g.name) for g in o.vertex_groups]; W = np.zeros((len(V), len(B)))
    for v in m2.vertices:
        for g in v.groups:
            if g.group < len(gm) and gm[g.group] is not None: W[v.index, gm[g.group]] += g.weight
    if o.name in cfg.get("rigid", {}): W[:] = 0; W[:, BI[cfg["rigid"][o.name]]] = 1
    W[W.sum(1) < 1e-4, BI["head"]] = 1; names = [m.name if m else "" for m in me.materials]; e.to_mesh_clear(); bpy.data.objects.remove(q)
    return V, L, U, MI, W, names
def normals(V, T):      # one smooth normal per place, whatever the seams
    k = np.round(V * 20000).astype(np.int64); _, w = np.unique(k, axis=0, return_inverse=True); w = w.ravel(); n = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); A = np.zeros((w.max() + 1, 3))
    for i in range(3): np.add.at(A, w[T[:, i]], n)
    A /= np.linalg.norm(A, axis=1, keepdims=True) + 1e-12; return A[w]
def wipe(im, n, s, g):      # names and badges of other firms come off: a clean piece of the same cloth goes over them
    for r, x0, y0, x1, y1, dx, dy in g.get("wipe", []):
        if re.search(r, n): a = np.asarray(im).copy(); X0, Y0, X1, Y1, DX, DY = (int(q * s) for q in (x0, y0, x1, y1, dx, dy)); a[Y0:Y1, X0:X1] = a[Y0 + DY:Y1 + DY, X0 + DX:X1 + DX].copy(); im = Image.fromarray(a)
    return im
if cfg.get("head_from"):      # the clothes of one and the head of another: both bodies are made of the same points
    mine = set(bpy.data.objects); body = bpy.data.objects["CC_Base_Body"]; bpy.ops.import_scene.fbx(filepath=cfg["head_from"]); new = [o for o in bpy.data.objects if o not in mine]; A2 = max((o for o in new if o.type == "ARMATURE"), key=lambda a: len(a.data.bones)); hd = lambda a: np.array(a.matrix_world @ a.data.bones["CC_Base_Head" if "CC_Base_Head" in a.data.bones else "head"].head_local)
    o2 = next(o for o in new if o.name.startswith("CC_Base_Body")); off = hd(arm) - hd(A2); assert len(o2.data.vertices) == len(body.data.vertices), (len(o2.data.vertices), len(body.data.vertices))
    def world(o): v = np.empty(len(o.data.vertices) * 3); o.data.vertices.foreach_get("co", v); M = np.array(o.matrix_world); return v.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]
    a, b = world(body), world(o2) + off; z = hd(arm)[2]; t = np.clip((a[:, 2] - (z - .055)) / .05, 0, 1)[:, None]; t[np.abs(a[:, 0]) > .16] = 0; c = a * (1 - t) + b * t; M = np.linalg.inv(np.array(body.matrix_world)); body.data.vertices.foreach_set("co", (c @ M[:3, :3].T + M[:3, 3]).ravel()); body.data.update(); print("  head taken over, points moved", int((t > 0).sum()), "greatest move of the body's own", float(np.abs(a - b)[(t[:, 0] == 0)].max()))
    bare = lambda n: re.sub(r"\.\d+$", "", n)
    for i, m in enumerate(body.data.materials): body.data.materials[i] = next((q for q in o2.data.materials if bare(q.name) == bare(m.name)), m)
    for o in [q for q in bpy.data.objects if q in mine and q.type == "MESH" and re.search(cfg["head_gone"], q.name)]: bpy.data.objects.remove(o)
    for o in new:
        if o.type == "MESH" and re.search(cfg["head_takes"], o.name): o.matrix_world = __import__("mathutils").Matrix.Translation(off) @ o.matrix_world; o.vertex_groups.clear()
        elif o.type == "MESH": bpy.data.objects.remove(o)
    bpy.context.view_layer.update()
drop = re.compile(cfg.get("drop", "$^")); MS = [o for o in bpy.data.objects if o.type == "MESH" and not drop.search(o.name)]
cover = None
if cfg.get("skin_hide"):
    vs, fs = [], []
    for o in MS:
        if re.search(cfg["cloth"], o.name):
            b = len(vs); vs += [o.matrix_world @ v.co for v in o.data.vertices]; fs += [[b + i for i in p.vertices] for p in o.data.polygons]
    cover = BVHTree.FromPolygons(vs, fs)
surf = []; total = 0
for name, g in cfg["surfaces"].items():
    mats = {m.name: m for o in MS for m in o.data.materials if m and re.search(g["mats"], m.name)}; parts = []
    want = g["tris"]; have = sum(sum(len(p.vertices) - 2 for p in o.data.polygons if o.data.materials[p.material_index] and o.data.materials[p.material_index].name in mats) for o in MS if len(o.data.materials))
    for o in MS:
        mine = [m.name for m in o.data.materials if m and m.name in mats]
        if not mine: continue
        parts.append(take(o, set(mine), 1.0))
    left = sum(len(p[1]) // 3 for p in parts)
    if want < left: parts = [take(o, {m.name for m in o.data.materials if m and m.name in mats}, max(.02, want / left)) for o in MS if any(m and m.name in mats for m in o.data.materials)]
    # the pictures, side by side in one
    used = [n for n in mats if any(n in p[5] and (p[3] == p[5].index(n)).any() for p in parts)]; sz = {n: next((s for r, s in g.get("size", []) if re.search(r, n)), g.get("px", 512)) for n in used}; used.sort(key=lambda n: -sz[n]); W_ = max(sz.values()); H_ = W_; at = {}
    while True:
        at = {}; free = [(0, 0, W_, H_)]; ok = True
        for n in used:
            s = sz[n]; c = next((f for f in sorted(free, key=lambda f: (f[2] * f[3])) if f[2] >= s and f[3] >= s), None)
            if c is None: ok = False; break
            free.remove(c); x, y, w, h = c; at[n] = (x, y)
            if w > s: free.append((x + s, y, w - s, s))
            if h > s: free.append((x, y + s, w, h - s))
        if ok: break
        if W_ <= H_: W_ *= 2
        else: H_ *= 2
    alb = Image.new("RGBA" if g.get("alpha") else "RGB", (W_, H_), (128, 128, 128, 0) if g.get("alpha") else (128, 128, 128)); nor = Image.new("RGB", (W_, H_), (128, 128, 255)); hasn = False
    for n in used:
        s = sz[n]; im = pic(mats[n], "Base Color") if not g.get("flat") else Image.new("RGB", (8, 8), tuple(int(255 * x) for x in next(c for r, c in g["flat"] if re.search(r, n))))
        if im is None: c = tuple(int(255 * max(0, x) ** (1 / 2.2)) for x in next((q.inputs["Base Color"].default_value[:3] for q in (mats[n].node_tree.nodes if mats[n].use_nodes else []) if q.type == "BSDF_PRINCIPLED"), mats[n].diffuse_color[:3])); im = Image.new("RGB", (8, 8), c); print("  no picture:", n, c)
        rgb = im.convert("RGB").resize((s, s), 3)
        if name == "skin" and cfg.get("even"):      # every skin to the same lightness: the tones of the game multiply it
            a = np.asarray(rgb).astype("f4") / 255; l = a.mean(2); hd = l > np.percentile(l, 25); med = np.median(a[hd], 0); goal = np.array(cfg["even"]); gam = np.clip(np.log(goal.mean()) / np.log(max(med.mean(), .02)), .45, 1.2); a = a ** gam; med = np.median(a[hd], 0); a *= goal / med; rgb = Image.fromarray((a.clip(0, 1) * 255).astype("u1"))
        if g.get("dark"): a = np.asarray(rgb).astype("f4") / 255; l = a.mean(2, keepdims=True); l = np.clip(l / max(.02, np.median(l[l > .02])), .3, 2.2); rgb = Image.fromarray((l * np.array(g["dark"]) * 255).clip(0, 255).astype("u1"))      # black hair, its strands kept
        if g.get("brown"):      # brown eyes: whatever has a colour in the picture of the eye, but not the red veins
            a = np.asarray(rgb).astype("f4") / 255; l = a.mean(2, keepdims=True); yy, xx = np.mgrid[0:s, 0:s] / s - .5; k = np.clip((.19 - np.hypot(xx, yy)) / .02, 0, 1)[..., None]; rgb = Image.fromarray(((a * (1 - k) + k * l * np.array([.95, .58, .34])) * 255).clip(0, 255).astype("u1"))
        if g.get("draw"):      # the picture of the eye is useless: a plain brown one
            ox, oy = g.get("at", [.5, .5]); yy, xx = np.mgrid[0:s, 0:s] / s; xx = xx - ox; yy = yy - oy; d = np.hypot(xx, yy); ri, rp = g["draw"]; e = lambda r, w=.012: np.clip((r - d) / w + .5, 0, 1)[..., None]; rays = (.85 + .25 * np.sin(np.arctan2(yy, xx) * 23))[..., None]
            a = np.ones((s, s, 3)) * np.array([.80, .775, .745]); a = a * (1 - e(ri)) + e(ri) * np.array([.13, .075, .045]); a = a * (1 - e(ri * .88)) + e(ri * .88) * np.array([.31, .175, .095]) * rays; a = a * (1 - e(rp)) + e(rp) * .012; rgb = Image.fromarray((a * 255).clip(0, 255).astype("u1"))
        if g.get("gain"): rgb = Image.fromarray((np.asarray(rgb) / 255. * g["gain"] * 255).clip(0, 255).astype("u1"))
        if g.get("grey"): a = np.asarray(rgb.convert("L")).astype("f4") / 255; m = np.median(a[a > .03]); a = np.clip(.78 * (a / m) ** .8, .15, 1); rgb = Image.fromarray(np.repeat((a * 255).astype("u1")[..., None], 3, 2))
        rgb = wipe(rgb, n, s, g)
        if g.get("alpha"): op = pic(mats[n], "Alpha"); al = None if op is None else (op.convert("RGB").convert("L") if np.asarray(op.convert("RGBA"))[..., 3].min() > 250 else op.getchannel("A")); rgb = rgb.convert("RGBA"); al = (al or Image.new("L", (8, 8), 255)).resize((s, s), 3); rgb.putalpha(al.point(lambda q: min(255, int(q * g.get("full", 1)))))
        alb.paste(rgb, at[n]); nn = pic(mats[n], "Normal") if g.get("normal", True) else None
        if nn is not None: nor.paste(wipe(nn.convert("RGB").resize((s, s), 3), n, s, g), at[n]); hasn = True
    PP, UU, WW = [], [], []
    for V, L, U, MI, W, names in parts:
        for i, n in enumerate(names):
            k = MI == i
            if g.get('within'): k = k & (np.abs(V[L][:, 0]).reshape(-1, 3).max(1).repeat(3) < g['within'])      # a shirt without the sleeves nobody sees
            if n not in at or not k.any(): continue
            u = U[k].copy(); c = u.reshape(-1, 3, 2).mean(1).repeat(3, 0); u -= np.floor(c); u = u.clip(.0015, .9985); u[:, 1] = 1 - u[:, 1]; s = sz[n]; u = (u * s + np.array(at[n])) / (W_, H_); PP.append(V[L[k]]); UU.append(u); WW.append(W[L[k]])
    P, U, W = np.concatenate(PP), np.concatenate(UU), np.concatenate(WW); N = normals(P, np.arange(len(P)).reshape(-1, 3))
    key = np.c_[np.round(P * 1e5), np.round(U * 1e5)].astype(np.int64); _, f, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); T = inv.ravel().reshape(-1, 3); T = T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2])]
    surf.append([name, P[f], N[f], U[f], W[f], T, alb, nor if hasn else None, g]); total += len(T); print("  ", name, "tris", have, ">", len(T), "picture", alb.size, [n[:18] for n in used])
lo = min(s[1][:, 1].min() for s in surf); hi = max(s[1][:, 1].max() for s in surf); k = cfg["height"] / (hi - lo); cx = J[BI["hips"]][0]
def fit(p): return (p - np.array([cx, lo, J[BI["hips"]][2] * .0])) * k
J = fit(J); J = J - 0
buf = bytearray(); views = []; acc = []
def put(a, tgt=None, ct=5126, ty="VEC3", mm=False):
    while len(buf) % 4: buf.append(0)
    b = a.tobytes(); views.append({"buffer": 0, "byteOffset": len(buf), "byteLength": len(b), **({"target": tgt} if tgt else {})}); buf.extend(b); d = {"bufferView": len(views) - 1, "componentType": ct, "count": len(a) if ty != "SCALAR" else a.size, "type": ty}
    if mm: d["min"] = a.min(0).tolist(); d["max"] = a.max(0).tolist()
    acc.append(d); return len(acc) - 1
imgs = []; seen = {}; mats_ = []; prims = []
def image(im, q=88, png=False):
    b = io.BytesIO(); im.save(b, "PNG", optimize=True) if png else im.save(b, "JPEG", quality=q)
    if b.getvalue() in seen: return seen[b.getvalue()]      # the same picture on several surfaces is kept once
    seen[b.getvalue()] = len(imgs)
    while len(buf) % 4: buf.append(0)
    views.append({"buffer": 0, "byteOffset": len(buf), "byteLength": len(b.getvalue())}); buf.extend(b.getvalue()); imgs.append({"bufferView": len(views) - 1, "mimeType": "image/png" if png else "image/jpeg", "name": f"{sys.argv[-2]}_{len(imgs)}"}); return len(imgs) - 1
for name, P, N, U, W, T, alb, nor, g in surf:
    o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); w /= w.sum(1, keepdims=True); m = {"name": name, "pbrMetallicRoughness": {"baseColorTexture": {"index": image(alb, png=bool(g.get("alpha")))}, "metallicFactor": g.get("metal", 0), "roughnessFactor": g.get("rough", .75)}}
    if nor is not None: m["normalTexture"] = {"index": image(nor.resize((max(256, nor.width // g.get("nshrink", 1)), max(256, nor.height // g.get("nshrink", 1))), 3), 90)}
    if g.get("alpha"): m["alphaMode"] = "MASK"; m["alphaCutoff"] = .42; m["doubleSided"] = True
    if g.get("two"): m["doubleSided"] = True
    mats_.append(m); prims.append({"attributes": {"POSITION": put(fit(P).astype("<f4"), 34962, mm=True), "NORMAL": put(N.astype("<f4"), 34962), "TEXCOORD_0": put(U.astype("<f4"), 34962, ty="VEC2"), "JOINTS_0": put(o.astype("u1"), 34962, 5121, "VEC4"), "WEIGHTS_0": put(w.astype("<f4"), 34962, ty="VEC4")}, "indices": put(T.astype("<u4").ravel(), 34963, 5125, "SCALAR"), "material": len(mats_) - 1})
nodes = []
for b in B: p = parent(b); nodes.append({"name": b, "translation": (J[BI[b]] - (J[BI[p]] if p else 0)).tolist(), **({"children": [BI[c] for c in B if parent(c) == b]} if any(parent(c) == b for c in B) else {})})
ib = np.tile(np.eye(4, dtype="<f4"), (len(B), 1, 1)); ib[:, 3, :3] = -J; nodes += [{"name": "Body", "mesh": 0, "skin": 0}, {"name": "Armature", "children": [0, len(B)]}]
j = {"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [len(B) + 1]}], "nodes": nodes, "skins": [{"joints": list(range(len(B))), "inverseBindMatrices": put(ib.reshape(-1, 16), ty="MAT4"), "skeleton": 0}], "meshes": [{"name": "Body", "primitives": prims}], "materials": mats_, "textures": [{"source": i, "sampler": 0} for i in range(len(imgs))], "samplers": [{"magFilter": 9729, "minFilter": 9987}], "images": imgs, "accessors": acc, "bufferViews": views}
while len(buf) % 4: buf.append(0)
j["buffers"] = [{"byteLength": len(buf)}]; js = json.dumps(j).encode(); js += b" " * (-len(js) % 4); open(OUT, "wb").write(struct.pack("<4sIII4s", b"glTF", 2, 28 + len(js) + len(buf), len(js), b"JSON") + js + struct.pack("<I4s", len(buf), b"BIN\0") + buf); print(sys.argv[-2], "triangles", total, "size", round(os.path.getsize(OUT) / 1e6, 2), "MB", "hips", J[0].round(3))
