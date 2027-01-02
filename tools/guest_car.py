"""Turns a downloaded car (.fbx/.blend) into a vehicle of this game: one body and four wheels, surfaces paint/glass/lamp/tail/trim/matte/metal with colours in the
vertices, no badges, no make, what nobody sees taken out, reduced to what a weak computer can draw. The results are not in the repository.
usage: python -I guest_car.py cars.json <name> <out.glb>"""
import sys, json, os, re, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from glb import Glb
C = json.load(open(sys.argv[1]))[sys.argv[2]]; OUT = sys.argv[3]; log = lambda *a: print("##", sys.argv[2], *a, flush=True)
SURF = ["paint", "glass", "lamp", "tail", "trim", "matte", "metal", "cloth", "signs"]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.wm.open_mainfile(filepath=C["file"]) if C["file"].endswith(".blend") else bpy.ops.import_scene.fbx(filepath=C["file"])
rules = [(re.compile(r[0]), r[1], r[2:] and r[2]) for r in C["mats"]]; drop = re.compile(C.get("drop", "^$"))
def rule(n):
    for r, s, c in rules:
        if r.search(n): return s, c or [1, 1, 1]
    log("no rule for", n); return "matte", [.05, .05, .05]
pic = {}
def picture(p):
    if p not in pic: i = bpy.data.images.load(p); w, h = i.size; a = np.empty(w * h * 4, "f4"); i.pixels.foreach_get(a); pic[p] = a.reshape(h, w, 4)[..., :3]
    return pic[p]
dg = bpy.context.evaluated_depsgraph_get(); V = []; T = []; S = []; K = []; O = []; off = 0; names = []
for o in list(bpy.data.objects):
    if o.type != "MESH" or drop.search(o.name): continue
    e = o.evaluated_get(dg); m = e.to_mesh(); m.calc_loop_triangles(); n = len(m.loop_triangles)
    if n == 0: continue
    M = np.array(o.matrix_world); v = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", v); v = v.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]
    t = np.empty(n * 3, "i4"); m.loop_triangles.foreach_get("vertices", t); t = t.reshape(-1, 3); mi = np.empty(n, "i4"); m.loop_triangles.foreach_get("material_index", mi)
    if np.linalg.det(M[:3, :3]) < 0: t = t[:, ::-1]
    mats = [x.material.name if x.material else "none" for x in o.material_slots] or ["none"]; s = np.zeros(n, "i4"); k = np.ones((n, 3)); keep = np.ones(n, bool)
    if C.get("tex"):      # one picture for the whole car: the two colour versions tell what is paint
        uv = np.empty(len(m.loops) * 2); m.uv_layers[0].data.foreach_get("uv", uv); uv = uv.reshape(-1, 2); L = np.empty(n * 3, "i4"); m.loop_triangles.foreach_get("loops", L); c = uv[L.reshape(-1, 3)].mean(1) % 1
        g = lambda f: (lambda a: a[np.minimum((c[:, 1] * a.shape[0]).astype(int), a.shape[0] - 1), np.minimum((c[:, 0] * a.shape[1]).astype(int), a.shape[1] - 1)])(picture(C["tex"] + "/" + f))
        a, b, op, em, me = g(C["two"][0]), g(C["two"][1]), g(C["opacity"]), g(C["emissive"]), g(C["metallic"]); pa = np.abs(a - b).sum(1) > .25; k = a ** 1.0
        s[:] = SURF.index("matte"); s[me[:, 0] > .5] = SURF.index("metal"); s[pa] = 0; s[op[:, 0] < .9] = 1; l = em.max(1) > .25; red = em[:, 0] > em[:, 1] * 1.8; s[l & ~red] = 2; s[l & red] = 3; k[pa] = 1; k[op[:, 0] < .9] = .1; k[l & ~red] = [.95, .95, .92]; k[l & red] = [.75, .02, .02]
        if not mats[0].startswith("Car"): keep[:] = False
    else:
        for j, nm in enumerate(mats):
            f = mi == j
            if not f.any(): continue
            r, c = rule(nm)
            if r == "drop": keep[f] = False
            else: s[f] = SURF.index(r); k[f] = c
        for rx, r, c in C.get("objs", []):
            if re.search(rx, o.name): s[:] = SURF.index(r); k[:] = c
    V.append(v); T.append(t[keep] + off); S.append(s[keep]); K.append(k[keep]); O.append(np.full(keep.sum(), len(names))); names.append(o.name); off += len(v); e.to_mesh_clear()
V = np.concatenate(V); T = np.concatenate(T); S = np.concatenate(S); K = np.concatenate(K); O = np.concatenate(O); log("read", len(T), "triangles")
if C.get("front", "-y") == "+y": V[:, :2] *= -1
u = np.unique(T); lo = V[u].min(0); hi = V[u].max(0); f = C["length"] / (hi[1] - lo[1]); V = (V - [(lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, lo[2]]) * f
if C.get("mirror"): V[:, 0] *= -1; T = T[:, ::-1]      # the steering wheel belongs on the right
V = np.stack([V[:, 0], V[:, 2], -V[:, 1]], 1)      # game: y up, front +z
for lo_, hi_, a_, b_, col in C.get("swap", []): c = V[T].mean(1); f = ((c > lo_) & (c < hi_)).all(1) & (S == SURF.index(a_)); S[f] = SURF.index(b_); K[f] = col
if C.get("cut"):      # boxes where names and signs of a real make sit
    c = V[T].mean(1); bad = np.zeros(len(T), bool)
    for lo_, hi_, surf in C["cut"]: bad |= ((c > lo_) & (c < hi_)).all(1) & np.isin(S, [SURF.index(x) for x in surf])
    log("signs taken off", int(bad.sum())); T = T[~bad]; S = S[~bad]; K = K[~bad]; O = O[~bad]
ax = C["axles"]; R = C["r"]; half = C["tyre"]      # inner edge of the tyre
cen = V[T].mean(1); W = np.full(len(T), -1)
if C.get("loose"):      # wheels are not objects of their own: whole connected pieces inside the wheel well
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    q = np.round(V / .0005).astype("i8"); _, w = np.unique(q, axis=0, return_inverse=True); w = w.ravel(); t = w[T]; _, lab = connected_components(coo_matrix((np.ones(len(t) * 2), (np.r_[t[:, 0], t[:, 1]], np.r_[t[:, 1], t[:, 2]])), shape=(w.max() + 1,) * 2), False); O = lab[t[:, 0]]
n = O.max() + 1; lo = np.full((n, 3), 9e9); hi = -lo; [np.minimum.at(lo, O, V[T[:, i]]) for i in range(3)]; [np.maximum.at(hi, O, V[T[:, i]]) for i in range(3)]
for i, (sx, z) in enumerate(((-1, ax[0]), (1, ax[0]), (-1, ax[1]), (1, ax[1]))):      # fl fr rl rr, as in the other vehicles: -x first
    c = np.array([R, z]); ins = (np.minimum(lo[:, 0] * sx, hi[:, 0] * sx) > half) & (lo[:, 1] > -.03) & (hi[:, 1] < 2 * R * 1.05) & (lo[:, 2] > z - R * 1.06) & (hi[:, 2] < z + R * 1.06)
    W[ins[O]] = i; log("wheel", i, int(ins[O].sum()), sorted({names[a] for a in np.unique(O[ins[O]])})[:9] if not C.get("loose") else "")
def solid(t, s, k, target, see=False):      # weld, reduce, throw out what cannot be seen, reduce again
    def reduce(vv, tt, mm, want):
        me = bpy.data.meshes.new("x"); me.vertices.add(len(vv)); me.vertices.foreach_set("co", vv.ravel()); me.loops.add(len(tt) * 3); me.loops.foreach_set("vertex_index", tt.ravel().astype("i4")); me.polygons.add(len(tt)); me.polygons.foreach_set("loop_start", np.arange(0, len(tt) * 3, 3, "i4")); me.polygons.foreach_set("loop_total", np.full(len(tt), 3, "i4"))
        for i in range(len(pal)): me.materials.append(M[i])
        me.polygons.foreach_set("material_index", mm.astype("i4")); me.update(); me.validate(); ob = bpy.data.objects.new("x", me); bpy.context.scene.collection.objects.link(ob)
        if want < len(tt): d = ob.modifiers.new("d", "DECIMATE"); d.ratio = want / len(tt); d.use_collapse_triangulate = True
        g = bpy.context.evaluated_depsgraph_get(); m = ob.evaluated_get(g).to_mesh(); m.calc_loop_triangles(); a = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", a); b = np.empty(len(m.loop_triangles) * 3, "i4"); m.loop_triangles.foreach_get("vertices", b); c = np.empty(len(m.loop_triangles), "i4"); m.loop_triangles.foreach_get("material_index", c)
        bpy.data.objects.remove(ob); return a.reshape(-1, 3), b.reshape(-1, 3), c
    pal, pi = np.unique(np.c_[s, np.round(k, 2)], axis=0, return_inverse=True); pi = pi.ravel(); M = [bpy.data.materials.new(str(i)) for i in range(len(pal))]
    q, w = np.unique(np.round(V[t.ravel()] / .0004).astype("i8"), axis=0, return_inverse=True); t = w.reshape(-1, 3); vv = q * .0004; ok = (t[:, 0] != t[:, 1]) & (t[:, 1] != t[:, 2]) & (t[:, 0] != t[:, 2]); t = t[ok]; pi = pi[ok]; _, a = np.unique(np.sort(t, 1), axis=0, return_index=True); t = t[a]; pi = pi[a]
    v, t, m = reduce(vv, t, pi, min(len(t), target * 4))
    if see:
        g = pal[m, 0] == 1; L = [tuple(int(i) for i in x) for x in t[~g]]; tree = BVHTree.FromPolygons([tuple(x) for x in v], L, epsilon=0); c = v[t].mean(1); nn = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]]); nn /= np.linalg.norm(nn, axis=1)[:, None] + 1e-12
        D = [(math.cos(a) * math.cos(b), math.sin(b), math.sin(a) * math.cos(b)) for b in (.08, .35, .75, 1.3) for a in np.arange(0, 6.28, .52)] + [(math.cos(a) * .97, -.10, math.sin(a) * .97) for a in np.arange(0, 6.28, .52)]; D = np.array(D); F = np.zeros(len(t)); B = np.zeros(len(t)); dn = nn @ D.T
        for i in range(len(t)):
            p = c[i]
            for j in range(len(D)):
                side = dn[i, j]
                if abs(side) < .05 or (F[i] >= 2 and side > 0) or (B[i] >= 2 and side < 0): continue
                d = D[j]
                if tree.ray_cast(Vector(p + d * .0015), Vector(d), 9.0)[0] is None:
                    if side > 0: F[i] += 1
                    else: B[i] += 1
                if F[i] >= 2: break
        turn = (B > F) & (F == 0); t[turn] = t[turn][:, ::-1]; seen = (F + B > 0) | g; log("seen", int(seen.sum()), "of", len(t), "turned", int(turn.sum())); t = t[seen]; m = m[seen]; uu, w = np.unique(t, return_inverse=True); v = v[uu]; t = w.reshape(-1, 3)
    v, t, m = reduce(v, t, m, min(len(t), target)); return v, t, pal[m, 0].astype(int), pal[m, 1:]
def corners(v, t, deg):      # smooth shading up to an angle
    fn = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]]); l = np.linalg.norm(fn, axis=1)[:, None] + 1e-12; un = fn / l; N = np.empty((len(t), 3, 3)); at = [[] for _ in v]; cs = math.cos(math.radians(deg))
    for i, x in enumerate(t):
        for y in x: at[y].append(i)
    for i, x in enumerate(t):
        for j, y in enumerate(x): a = np.array(at[y]); w = a[un[a] @ un[i] > cs]; N[i, j] = fn[w].sum(0) if len(w) else un[i]
    return N / (np.linalg.norm(N, axis=2)[..., None] + 1e-12)
g = Glb(); PBR = {"paint": (.35, .1), "matte": (.85, 0), "metal": (.3, .8), "glass": (.06, .3), "lamp": (.2, 0), "tail": (.3, 0), "signs": (.6, 0), "trim": (.7, 0), "cloth": (.95, 0)}; mat = {}
def mesh(name, v, t, s, k, extra=()):
    N = corners(v, t, 42); prim = []
    for i, n in enumerate(SURF):
        f = s == i
        if not f.any() and n != "signs" or n == "signs" and not extra: continue
        if n == "signs": p, nr, uv, c, idx = extra
        else:
            p = v[t[f]].reshape(-1, 3); nr = N[f].reshape(-1, 3); c = np.repeat(k[f], 3, 0); a = np.round(np.c_[p, nr, c], 4); _, fi, inv = np.unique(a, axis=0, return_index=True, return_inverse=True); p, nr, c = p[fi], nr[fi], c[fi]; idx = inv.reshape(-1, 3); uv = p[:, [2, 1]]
        if n not in mat: mat[n] = g.material(n, rough=PBR[n][0], metal=PBR[n][1])
        prim.append(g.primitive(p, nr, uv, np.c_[c, np.ones(len(c))], idx, mat[n])); log(name, n, len(idx))
    g.meshes.append({"name": sys.argv[2] + "_" + name, "primitives": prim}); return len(g.meshes) - 1
b = W < 0; body = solid(T[b], S[b], K[b], C.get("tris", 34000), True); q = []; 
pw = .24; PL = C["plates"]; P = []; Nn = []; U = []; I = []
for y, d in zip(PL, (1, -1)):      # front and back number plate, each at its height, laid against the outermost point there
    near = body[0][(np.abs(body[0][:, 0]) < .30) & (body[0][:, 1] > y - .05) & (body[0][:, 1] < y + .16)]; z = (near[:, 2] * d).max() * d + .008 * d
    a = len(P); P += [(x * d * pw, y + h * pw * .44, z) for x, h in ((-1, 0), (1, 0), (1, 1), (-1, 1))]; Nn += [(0, 0, d)] * 4; U += [(x, h) for x, h in ((.7578, 1.0), (1.0, 1.0), (1.0, .9375), (.7578, .9375))]; I += [(a, a + 1, a + 2), (a, a + 2, a + 3)]
ids = [mesh("body", *body, extra=(np.array(P, float), np.array(Nn, float), np.array(U, float), np.ones((len(P), 3)), np.array(I)))]; g.nodes.append({"name": "body", "mesh": ids[0]}); kids = [0]
for i, n in enumerate(("fl", "fr", "rl", "rr")):
    sx = (-1, 1)[i % 2]; z = ax[i // 2]; f = W == i
    if not f.any(): log("NO WHEEL", n); continue
    lathe = C.get("lathe")
    if lathe: f = f & (S != SURF.index("matte"))      # a tyre with every groove as triangles: turned anew instead
    v, t, s, k = solid(T[f], S[f], K[f], C.get("wheel", 2400)); x = C["track"] * sx; v = v - [x, R, z]
    if lathe:
        ri, w = lathe; pr = [(ri, -w), (ri + .012, -w - .004), (R - .03, -w - .004), (R - .008, -w + .016), (R, -w + .035), (R, w - .035), (R - .008, w - .016), (R - .03, w + .004), (ri + .012, w + .004), (ri, w)]; nt = 36; mp = len(pr)
        q = np.array([(x_, math.sin(a) * r_, math.cos(a) * r_) for a in np.arange(nt) * 2 * math.pi / nt for r_, x_ in pr]); u = []
        for i_ in range(nt):
            for j_ in range(mp - 1): a, b_, c_, d_ = i_ * mp + j_, i_ * mp + j_ + 1, (i_ + 1) % nt * mp + j_ + 1, (i_ + 1) % nt * mp + j_; u += [(a, b_, c_), (a, c_, d_)]
        u = np.array(u); c_ = q[u].mean(1); nn = np.cross(q[u[:, 1]] - q[u[:, 0]], q[u[:, 2]] - q[u[:, 0]]); o_ = (nn * (c_ - [0, 0, 0]) * [1, 1, 1]).sum(1) < 0
        if o_.mean() > .5: u = u[:, ::-1]
        t = np.r_[t, u + len(v)]; v = np.r_[v, q]; s = np.r_[s, np.full(len(u), SURF.index("matte"))]; k = np.r_[k, np.full((len(u), 3), .045)]
    m = mesh("wheel_" + n, v, t, s, k); g.nodes.append({"name": "wheel_" + n, "mesh": m, "translation": [x, R, z]}); kids.append(len(g.nodes) - 1)
g.nodes.append({"name": sys.argv[2], "children": kids}); g.save(OUT, [len(g.nodes) - 1]); v = body[0]; log("box", v.min(0).round(3).tolist(), v.max(0).round(3).tolist(), "size", round(os.path.getsize(OUT) / 1e6, 2), "MB")
