"""A posed figure without bones (npz of points, triangles and places in the picture + joints found by guest_joints.py) gets a skeleton and weights; the pose it stands in becomes its rest.
   python3 -I tools/guest_rig.py <dir> <name> <out.blend> [stuck=L|R ...] [carry=L|R ...]
   stuck: this hand is in a pocket or on the strap of a bag, the arm moves with the body; carry: whatever hangs below this hand goes with it."""
import bpy, sys, json, numpy as np
D, n, OUT = sys.argv[sys.argv.index([a for a in sys.argv if a.endswith("guest_rig.py")][0]) + 1:][:3]; opt = [a.split("=") for a in sys.argv if "=" in a]; stuck = {b for a, b in opt if a == "stuck"}; carry = {b for a, b in opt if a == "carry"}
from PIL import Image
z = np.load(f"{D}/{n}_r.npz"); V, T, U = z["V"], z["T"], z["U"]; Q = {k: np.array(v[:3]) for k, v in json.load(open(f"{D}/{n}.json")).items()}
# one point per place
_, f, w = np.unique(np.round(V * 2e4).astype(np.int64), axis=0, return_index=True, return_inverse=True); w = w.ravel(); V = V[f]; T = w[T]; ok = (T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2]); T = T[ok]; U = U.reshape(-1, 3, 2)[ok].reshape(-1, 2)
mid = lambda a, b: (a + b) / 2
J = {}; hp = mid(Q["hip_L"], Q["hip_R"]); hp[2] = np.median(V[np.abs(V[:, 1] - hp[1]) < .03][:, 2]); sh = mid(Q["shoulder_L"], Q["shoulder_R"]); head = mid(Q["ear_L"], Q["ear_R"]); top = V[np.abs(V[:, 0] - head[0]) < .1][:, 1].max(); J["hips"] = hp + [0, .03, 0]; neck = np.array([mid(sh, head)[0], sh[1] + .055, sh[2] - .01]); J["spine"] = hp * .72 + neck * .28; J["chest"] = hp * .42 + neck * .58; J["neck"] = neck; J["head"] = np.array([head[0], neck[1] + .085, (neck[2] + head[2]) / 2])
for s in "LR":
    g = 1 if s == "L" else -1; a, e, h = Q["shoulder_" + s].copy(), Q["elbow_" + s], Q["wrist_" + s]; a[1] -= .005; J["shoulder_" + s] = np.array([neck[0] + .03 * g, a[1] + .03, a[2]]); J["upperarm_" + s] = a; J["forearm_" + s] = e; J["hand_" + s] = h; d = (h - e) / np.linalg.norm(h - e); i = Q["index_" + s]; fd = i - h; fd = fd / np.linalg.norm(fd) if np.linalg.norm(fd) > .03 else d; fd = fd * .6 + d * .4; fd /= np.linalg.norm(fd); J["fingersA_" + s] = h + fd * .085; J["fingersB_" + s] = h + fd * .125; J["thumb_" + s] = h * .4 + Q["thumb_" + s] * .6 + [0, 0, .01]
    t = Q["hip_" + s].copy(); t[2] = hp[2]; t[1] -= .01; J["thigh_" + s] = t; J["shin_" + s] = Q["knee_" + s]; J["foot_" + s] = Q["ankle_" + s]; to = Q["toe_" + s]; J["toe_" + s] = np.array([to[0], max(.02, to[1]), to[2]]) * .6 + J["foot_" + s] * np.array([.4, .0, .4]) + [0, .012, 0]
B = list(J); PAR = {"spine": "hips", "chest": "spine", "neck": "chest", "head": "neck", "shoulder": "chest", "upperarm": "shoulder", "forearm": "upperarm", "hand": "forearm", "fingersA": "hand", "fingersB": "fingersA", "thumb": "hand", "thigh": "hips", "shin": "thigh", "foot": "shin", "toe": "foot"}
def par(b): k, _, s = b.partition("_"); p = PAR.get(k); return None if p is None else (p + "_" + s if p + "_" + s in J else p)
END = {"head": np.array([J["head"][0], top, J["head"][2]])}
for s in "LR": END |= {"fingersB_" + s: J["fingersB_" + s] * 2.6 - J["fingersA_" + s] * 1.6, "thumb_" + s: J["thumb_" + s] + (J["thumb_" + s] - J["hand_" + s]) * .5, "toe_" + s: J["toe_" + s] + (J["toe_" + s] - J["foot_" + s]) * [.5, 0, .5], "upperarm_" + s: J["forearm_" + s], "forearm_" + s: J["hand_" + s], "hand_" + s: J["fingersA_" + s], "fingersA_" + s: J["fingersB_" + s], "thigh_" + s: J["shin_" + s], "shin_" + s: J["foot_" + s], "foot_" + s: J["toe_" + s], "shoulder_" + s: J["upperarm_" + s]}
END |= {"hips": J["spine"], "spine": J["chest"], "chest": J["neck"], "neck": J["head"]}
# how thick each part is: a point belongs to the part whose skin it is nearest to
R = {"hips": .135, "spine": .12, "chest": .125, "neck": .055, "head": .10, "shoulder": .06, "upperarm": .052, "forearm": .04, "hand": .035, "fingersA": .03, "fingersB": .025, "thumb": .014, "thigh": .075, "shin": .052, "foot": .05, "toe": .045}
S_ = np.empty((len(V), len(B)))
for i, b in enumerate(B):
    a, e = J[b], END[b]; d = e - a; t = np.clip(((V - a) @ d) / (d @ d + 1e-9), 0, 1); q = V - a - t[:, None] * d; k = b.split("_")[0]
    if k in ("hips", "spine", "chest"): q = q * [.72, 1, 1.05]
    S_[:, i] = np.linalg.norm(q, axis=1) / R[k] if k not in ("thumb", "fingersA", "fingersB", "hand") else np.linalg.norm(q, axis=1) / R[k] * 1.0
I = {b: i for i, b in enumerate(B)}
for s in "LR":
    g = 1 if s == "L" else -1; x = V[:, 0] * g; o = "R" if s == "L" else "L"
    for b in ("hand", "fingersA", "fingersB", "thumb"): S_[V[:, 1] < J["fingersB_" + s][1] - .12, I[f"{b}_{s}"]] = 99
    S_[V[:, 1] < J["thigh_" + s][1] - .10, :][:, [I["hips"], I["spine"], I["chest"]]] = 99
    S_[V[:, 1] > J["neck"][1] + .03, I["upperarm_" + s]] += 9 * (np.linalg.norm(J["hand_" + s] - J["head"]) > .25)
low = V[:, 1] < min(J["thigh_L"][1], J["thigh_R"][1]) - .06
for b in ("hips", "spine", "chest"): S_[low, I[b]] = 99
L = S_.argmin(1); off = float(next((b for a, b in opt if a == "off"), ".13"))
for s in carry:      # a bag: what hangs below the hand, beside the leg
    hn = J["fingersA_" + s]; g = 1 if s == "L" else -1; L[(np.linalg.norm((V - hn) * [1, 0, 1], axis=1) < .32) & (V[:, 1] < hn[1] - .02) & (V[:, 1] > hn[1] - float(next((b for a, b in opt if a == "deep"), ".62"))) & ((V[:, 0] - J["thigh_" + s][0]) * g > off)] = I["hand_" + s]
# where an arm touches the body or a leg the other leg, the downloaded skin is one piece: it is cut there
G = np.array([{"upperarm": 1, "forearm": 1, "hand": 1, "fingersA": 1, "fingersB": 1, "thumb": 1, "thigh": 3, "shin": 3, "foot": 3, "toe": 3}.get(b.split("_")[0], 0) + (b.endswith("_R") and b.split("_")[0] != "shoulder") for b in B])
pit = {1: J["upperarm_L"][1] - .11, 2: J["upperarm_R"][1] - .11}; crotch = J["thigh_L"][1] - .09
def apart(a, b):      # may these two not hold together?
    ga, gb, y = G[lab[a]], G[lab[b]], (V[a, 1] + V[b, 1]) / 2; lo, hi = np.minimum(ga, gb), np.maximum(ga, gb); arm_ = ((lo == 0) & ((hi == 1) | (hi == 2))) & (y < np.where(hi == 1, pit[1], pit[2])); return arm_ | ((lo >= 1) & (lo <= 2) & (hi >= 3)) | ((lo == 1) & (hi == 2)) | ((lo == 3) & (hi == 4) & (y < crotch))
# hair and collars hang from the head, they are not part of the shoulders
E = np.unique(np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1), axis=0); cnt = np.bincount(E.ravel(), minlength=len(V)).clip(1)[:, None]
def smooth(W, k, a=.5):
    for _ in range(k): N = np.zeros_like(W); np.add.at(N, E[:, 0], W[E[:, 1]]); np.add.at(N, E[:, 1], W[E[:, 0]]); W = W * (1 - a) + a * N / cnt
    return W
W = np.eye(len(B))[L]; W = smooth(W, 3); lab = W.argmax(1)
for s in stuck: G = np.where(np.array([b.endswith("_" + s) and g in (1, 2) for b, g in zip(B, G)]), 0, G)
W = np.eye(len(B))[lab]; E = E[~apart(E[:, 0], E[:, 1])]; cnt = np.bincount(E.ravel(), minlength=len(V)).clip(1)[:, None]; cut = apart(T[:, 0], T[:, 1]) | apart(T[:, 1], T[:, 2]) | apart(T[:, 2], T[:, 0]); print("##", n, "cut", int(cut.sum())); np.savez(f"{D}/{n}_l.npz", V=V, T=T, L=lab, cut=cut, J=np.array([J[b] for b in B]))
tex = np.asarray(Image.open(f"{D}/{n}.png").convert("RGB")).astype(float) / 255; h_ = len(tex); c = U.reshape(-1, 3, 2).mean(1) % 1; C = tex[((1 - c[:, 1]) * (h_ - 1)).astype(int), (c[:, 0] * (h_ - 1)).astype(int)]
r_, g_, b_ = C.T; l = C.mean(1); sat = (C.max(1) - C.min(1)) / (C.max(1) + 1e-6); warm = (r_ > g_ * 1.10) & (g_ > b_ * 1.0)
skinc = warm & (l > .30) & (sat > .18) & (sat < .68); pos = V[T].mean(1); arms = np.array([b.split("_")[0] in ("forearm", "hand", "fingersA", "fingersB", "thumb") for b in B]); heads = np.array([b in ("head", "neck") for b in B]); TL = W[T].sum(1).argmax(1)
hairc = (l < .36) & heads[TL] | (l < .30) & (pos[:, 1] > J["chest"][1] + .08) & warm & (pos[:, 2] < J["neck"][2] + .2) & (np.abs(pos[:, 0] - J["neck"][0]) < .17) & (sat > .22)
hang = np.zeros(len(V), bool); hang[T[hairc & (pos[:, 1] > J["chest"][1])].ravel()] = True; W[hang] = 0; W[hang, I["head"]] = .55; W[hang, I["chest"]] = .45; hi = hang & (V[:, 1] > J["neck"][1] + .02); W[hi, I["head"]] = 1; W[hi, I["chest"]] = 0
W = smooth(W, 7)
for s in stuck:      # the arm stays with the body
    A = [I[f"{b}_{s}"] for b in ("upperarm", "forearm", "hand", "fingersA", "fingersB", "thumb")]; m = W[:, A].sum(1); W[:, A] = 0; t = np.clip((V[:, 1] - J["hips"][1]) / (J["chest"][1] - J["hips"][1]), 0, 1); W[:, I["hips"]] += m * (1 - t); W[:, I["chest"]] += m * t
W /= W.sum(1, keepdims=True)
kind = np.full(len(T), 1); leg = np.array([b.split("_")[0] in ("thigh", "shin", "foot", "toe", "hips") for b in B]); foot = np.array([b.split("_")[0] in ("foot", "toe") for b in B]); kind[leg[TL]] = 2; kind[foot[TL] & (pos[:, 1] < .16)] = 3; kind[hairc] = 4
blue = b_ > r_ * 1.08; waist = J["hips"][1]
if (blue & (pos[:, 1] < waist) & (pos[:, 1] > .3)).sum() > 400: kind[(kind == 2) & ~blue & (pos[:, 1] > waist - .12) & (sat < .2)] = 1; kind[(kind == 1) & blue & (pos[:, 1] < waist + .04)] = 2      # jeans and the shirt that hangs over them
kind[(heads[TL] | arms[TL]) & (kind != 2) & ~((sat < .16) & (l > .30)) | hairc] = 0      # face, hair and hands are one surface: their colours are in the picture, a seam would show
adj = {}
for t, tri in enumerate(T):
    for a, b in ((0, 1), (1, 2), (2, 0)): adj.setdefault((min(tri[a], tri[b]), max(tri[a], tri[b])), []).append(t)
P2 = np.array([q for q in adj.values() if len(q) == 2])
for _ in range(4): K = np.eye(5)[kind] * 1.4; np.add.at(K, P2[:, 0], np.eye(5)[kind[P2[:, 1]]]); np.add.at(K, P2[:, 1], np.eye(5)[kind[P2[:, 0]]]); kind = K.argmax(1)
print("##", n, "parts", dict(zip(("skin", "top", "bottom", "shoes", "hair"), np.bincount(kind, minlength=5).tolist())))
# into Blender, with the names guest_people.py knows
bpy.ops.wm.read_factory_settings(use_empty=True); me = bpy.data.meshes.new("Figure"); back = lambda p: np.stack([p[..., 0], -p[..., 2], p[..., 1]], -1); T, U, kind = T[~cut], U.reshape(-1, 3, 2)[~cut].reshape(-1, 2), kind[~cut]; me.from_pydata(back(V).tolist(), [], T.tolist()); u = me.uv_layers.new(name="u"); u.data.foreach_set("uv", U.ravel()); o = bpy.data.objects.new("Figure", me); bpy.context.scene.collection.objects.link(o); 
q = tex.copy(); r2, g2, b2 = q[..., 0], q[..., 1], q[..., 2]; l2 = q.mean(2); s2 = (q.max(2) - q.min(2)) / (q.max(2) + 1e-6); ramp = lambda x, a, b: np.clip((x - a) / (b - a), 0, 1); mk = ramp(r2 / (g2 + 1e-3), 1.10, 1.22) * ramp(g2 / (b2 + 1e-3), 1.0, 1.10) * ramp(l2, .20, .34) * ramp(s2, .16, .24) * (1 - ramp(s2, .66, .76)); hd = (1 - ramp(l2, .24, .42)) * ramp(r2 - b2, .0, .03)
# which pixels belong to head, hair and arms
from PIL import ImageDraw, ImageFilter
M_ = Image.new("L", (h_, h_)); dr = ImageDraw.Draw(M_); um = U.reshape(-1, 3, 2) % 1
for i in np.nonzero(kind == 0)[0]: dr.polygon([(float(x) * h_, (1 - float(y)) * h_) for x, y in um[i]], fill=255, outline=255)
M_ = np.asarray(M_.filter(ImageFilter.MaxFilter(5))).astype(float)[..., None] / 255; tone = np.array(json.loads(next((b for a, b in opt if a == "tone"), "[0.80,0.69,0.60]")))
q = q * (1 - M_) + M_ * q * (1 + mk[..., None] * (tone - 1)) * (1 - hd[..., None] * .45); Image.fromarray((q.clip(0, 1) * 255).astype("u1")).save(f"{D}/{n}_c.png"); img = bpy.data.images.load(f"{D}/{n}_c.png"); img.pack()
for k in ("skin", "top", "bottom", "shoes", "hair"):
    m = bpy.data.materials.new("P_" + k); m.use_nodes = True; tx = m.node_tree.nodes.new("ShaderNodeTexImage"); tx.image = img; m.node_tree.links.new(tx.outputs[0], m.node_tree.nodes["Principled BSDF"].inputs["Base Color"]); me.materials.append(m)
me.polygons.foreach_set("material_index", kind.astype("i4")); UE = {"hips": "pelvis", "spine": "spine_01", "chest": "spine_02", "neck": "neck_01", "head": "head", "shoulder": "clavicle", "upperarm": "upperarm", "forearm": "lowerarm", "hand": "hand", "fingersA": "middle_01", "fingersB": "middle_02", "thumb": "thumb_02", "thigh": "thigh", "shin": "calf", "foot": "foot", "toe": "ball"}
def ue(b): k, _, s = b.partition("_"); return UE[k] + ("_" + s.lower() if s else "")
ar = bpy.data.armatures.new("A"); ao = bpy.data.objects.new("A", ar); bpy.context.scene.collection.objects.link(ao); bpy.context.view_layer.objects.active = ao; bpy.ops.object.mode_set(mode="EDIT")
for b in B: e = ar.edit_bones.new(ue(b)); e.head = back(J[b]).tolist(); e.tail = (back(J[b]) + [0, 0, .05]).tolist(); e.parent = ar.edit_bones[ue(par(b))] if par(b) else None
bpy.ops.object.mode_set(mode="OBJECT")
for i, b in enumerate(B):
    g = o.vertex_groups.new(name=ue(b))
    for v in np.nonzero(W[:, i] > .01)[0]: g.add([int(v)], float(W[v, i]), "REPLACE")
bpy.ops.wm.save_as_mainfile(filepath=OUT, compress=True)
