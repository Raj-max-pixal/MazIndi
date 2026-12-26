"""Takes the handlebar, fork, front mudguard and lamp of our two-wheelers out of the body mesh into a part of its own ("bar"), so that it can turn with the front wheel.
usage: python split_bars.py <vehicles dir>      Run once after build_vehicles/build_fleet/build_showroom. Prints the middle of each grip for Stunts.GRIP."""
import json, struct, sys, os
import numpy as np
FROM = {"bike": .25, "police_bike": .25, "scooter": .37, "moped": .37, "escooter": .355, "vandi": .36, "cruiser": .20, "streetbike": .30, "racer": .27, "cycle": .20, "trail": .29}
T = {5126: "<f4", 5123: "<u2", 5125: "<u4", 5121: "u1"}; N = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}
def fixed(k, m, lo, hi):
    """what stands still although it is far in front: shields, fairings, windscreens"""
    if k in ("scooter", "moped", "escooter", "vandi"): return hi[0] - lo[0] > .20 and lo[1] < .75 or k == "escooter" and m == "lamp" and lo[1] < .95 or k == "moped" and m == "matte" and lo[1] > .6 and hi[1] < .95 or lo[1] > .55 and hi[1] < .7 and m == "signs"
    if k == "racer": return m in ("glass", "lamp", "matte") or m == "trim" and lo[2] > .6 or hi[1] - lo[1] > .7
    return False
def islands(p, I):
    _, w = np.unique(p.round(3), axis=0, return_inverse=True); w = w.ravel(); par = list(range(w.max() + 1))
    def f(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    for a, b, c in w[I.reshape(-1, 3)]: a, b, c = f(a), f(b), f(c); par[b] = a; par[f(c)] = a
    return np.array([f(x) for x in w])
def split(path, k):
    d = open(path, "rb").read(); n = struct.unpack("<I", d[12:16])[0]; j = json.loads(d[20:20 + n]); B = d[28 + n:]
    if any(x.get("name") == "bar" for x in j["nodes"]): return print(k, "already split")
    def acc(i):
        a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; o = v.get("byteOffset", 0) + a.get("byteOffset", 0); c = N[a["type"]]; assert not v.get("byteStride")
        return np.frombuffer(B, T[a["componentType"]], a["count"] * c, o).reshape(-1, c)
    out = bytearray(); views = []; accs = []
    def put(x, old, idx=False):
        while len(out) % 4: out.append(0)
        v = {"buffer": 0, "byteOffset": len(out), "byteLength": x.nbytes, "target": 34963 if idx else 34962}; views.append(v); out.extend(x.tobytes())
        a = {q: old[q] for q in ("componentType", "type", "normalized") if q in old}; a.update(bufferView=len(views) - 1, count=len(x))
        if old["type"] == "VEC3": a["min"] = [float(q) for q in x.min(0)]; a["max"] = [float(q) for q in x.max(0)]
        accs.append(a); return len(accs) - 1
    body = next(x for x in j["nodes"] if x.get("name") == "body"); wf = next(x for x in j["nodes"] if x.get("name") == "wheel_f"); C = np.array(wf["translation"], "<f4"); bar = []; done = {}; grips = []
    for mi, me in enumerate(j["meshes"]):
        keep = []
        for pr in me["primitives"]:
            A = {q: (acc(i), j["accessors"][i]) for q, i in pr["attributes"].items()}; I = acc(pr["indices"]).ravel(); io = j["accessors"][pr["indices"]]; m = j["materials"][pr["material"]]["name"]; sel = np.zeros(len(I) // 3, bool)
            if mi == body["mesh"]:
                p = A["POSITION"][0]; g = islands(p, I)
                for r in np.unique(g):
                    q = p[g == r]; lo, hi = q.min(0), q.max(0)
                    if lo[2] >= FROM[k] and not fixed(k, m, lo, hi): sel |= (g[I.reshape(-1, 3)[:, 0]] == r); (grips.append((lo + hi) / 2) if m in ("trim", "matte") and lo[0] > .2 and hi[2] - lo[2] > .06 and hi[1] < 1.26 else None)
                    if k in ("scooter", "moped", "escooter") and m == "matte" and hi[0] - lo[0] > .6 and lo[1] > .95: grips.append(np.array([hi[0] - .05, (lo[1] + hi[1]) / 2, (lo[2] + hi[2]) / 2]))
            for s, to, off in ((~sel, keep, None), (sel, bar, C)):
                if not s.any(): continue
                t = I.reshape(-1, 3)[s].ravel(); u, inv = np.unique(t, return_inverse=True); at = {}
                for q, (x, old) in A.items(): y = x[u].copy(); y = (y - off).astype("<f4") if off is not None and q == "POSITION" else y; at[q] = put(y, old)
                ii = inv.ravel().astype("<u4" if len(u) > 65535 else "<u2"); to.append({"attributes": at, "indices": put(ii.reshape(-1, 1), {"componentType": 5125 if len(u) > 65535 else 5123, "type": "SCALAR"}, True), "material": pr["material"]})
        me["primitives"] = keep
    j["meshes"].append({"name": "bar", "primitives": bar}); j["nodes"].append({"name": "bar", "mesh": len(j["meshes"]) - 1, "translation": wf["translation"]}); new = len(j["nodes"]) - 1; bi = j["nodes"].index(body)
    for x in j["nodes"]:
        if bi in x.get("children", []): x["children"].append(new)
    for s in j["scenes"]:
        if bi in s["nodes"]: s["nodes"].append(new)
    assert not j.get("images"), "pictures inside"; j["bufferViews"] = views; j["accessors"] = accs
    while len(out) % 4: out.append(0)
    j["buffers"] = [{"byteLength": len(out)}]; s = json.dumps(j, separators=(",", ":")).encode(); s += b" " * (-len(s) % 4)
    open(path, "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(s) + len(out)) + struct.pack("<I4s", len(s), b"JSON") + s + struct.pack("<I4s", len(out), b"BIN\0") + bytes(out))
    print('"%s": Vector3(%.3f, %.3f, %.3f), ' % ((k,) + tuple(grips[0])), len(grips), [(j["materials"][q["material"]]["name"], j["accessors"][q["indices"]]["count"] // 3) for q in bar])
for k in FROM: split(os.path.join(sys.argv[1], k + ".glb"), k)
