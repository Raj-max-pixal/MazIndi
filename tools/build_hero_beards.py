"""The beards of the salon for the skin of the hero (his skin has another layout than the people in the street).
Every point of the skin picture is first given its place on the head; the beards are then drawn round the mouth in metres.
    python tools/build_hero_beards.py          writes game/assets/people/heromark_*.png
"""
import json, os, struct
import cv2
import numpy as np

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game", "assets")
W = 1024


def skin(path):
    b = open(path, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); B = b[28 + n:]

    def acc(i):
        a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; t = {5126: "f4", 5123: "u2", 5125: "u4", 5121: "u1"}[a["componentType"]]
        c = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
        return np.frombuffer(B, t, a["count"] * c, v.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, c)
    for m in j["meshes"]:
        for p in m["primitives"]:
            if j["materials"][p["material"]]["name"] == "skin":
                return acc(p["attributes"]["POSITION"]), acc(p["attributes"]["TEXCOORD_0"]), acc(p["indices"]).reshape(-1, 3)


def places(P, U, F):
    """x, y, z of the head for each point of the picture."""
    o = np.full((W, W, 3), np.nan, "f4"); top = P[:, 1].max(); keep = (P[F][:, :, 1].min(1) > top - 0.34) & (np.abs(P[F][:, :, 0]).max(1) < 0.13)
    for f in F[keep]:
        uv = U[f] * W; x0, y0 = np.floor(uv.min(0)).astype(int) - 1; x1, y1 = np.ceil(uv.max(0)).astype(int) + 1
        if x1 - x0 > 300 or y1 - y0 > 300: continue
        X, Y = np.meshgrid(np.arange(max(0, x0), min(W, x1)), np.arange(max(0, y0), min(W, y1)))
        a, b, c = uv; d = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
        if abs(d) < 1e-6: continue
        s = ((X + .5 - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (Y + .5 - a[1])) / d; t = ((b[0] - a[0]) * (Y + .5 - a[1]) - (X + .5 - a[0]) * (b[1] - a[1])) / d
        k = (s > -.05) & (t > -.05) & (s + t < 1.05); o[Y[k], X[k]] = (1 - s - t)[k][:, None] * P[f[0]] + s[k][:, None] * P[f[1]] + t[k][:, None] * P[f[2]]
    return o


def main():
    P, U, F = skin(os.path.join(ROOT, "characters", "hero.glb")); Q = places(P, U, F); M = ~np.isnan(Q[..., 0]); x, y, z = [np.where(M, Q[..., i], -9) for i in range(3)]; ax = np.abs(x)
    ys = np.arange(P[:, 1].max() - .25, P[:, 1].max() - .08, .001); prof = np.array([z[M & (ax < .004) & (np.abs(y - q) < .0015)].max(initial=-9) for q in ys])
    nose = ys[np.argmax(prof)]; below = [(q, p) for q, p in zip(ys, prof) if q < nose and p > -1][::-1]; d = [p for _, p in below]; v = [q for q, _ in below]
    turn = [(v[i], "min" if d[i] < d[i - 1] and d[i] <= d[i + 1] else "max") for i in range(2, len(d) - 2) if (d[i] < d[i - 1] and d[i] <= d[i + 1]) or (d[i] > d[i - 1] and d[i] >= d[i + 1])]
    print("nose %.4f" % nose, [(round(float(nose - a), 4), b) for a, b in turn])
    sub, lip, mouth, low, dent, chin = [float(a) for a, _ in turn[:6]] if len(turn) >= 6 else [nose - k for k in (.018, .028, .035, .044, .054, .068)]
    grow = cv2.imread(os.path.join(ROOT, "characters", "beard_mask.png"), 0).astype("f4") / 255; r = np.random.default_rng(4); g = lambda e0, e1, q: (lambda t: t * t * (3 - 2 * t))(np.clip((q - e0) / (e1 - e0), 0, 1))
    hw = .027; front = g(.02, .05, z - z[M].max() + .10)
    top = sub - .0005 - .10 * ax; bot = lip - .0005 - .22 * np.maximum(0, ax - .012); mous = g(-.0015, .0015, top - y) * g(-.0015, .0015, y - bot) * g(-.004, 0, hw * 1.22 - ax)
    curl = .5 * np.maximum(0, ax - hw * .9) ** 2 / .012; mid = (sub + lip) / 2 - .002 - .10 * ax + .75 * curl; hand = g(-.0015, .001, (.0068 - .06 * np.maximum(0, ax - .02)) - np.abs(y - mid)) * g(-.003, 0, hw * 1.85 - ax)
    pencil = g(-.0008, .0006, .0014 - np.abs(y - (lip + .0045 - .10 * ax))) * g(-.004, 0, hw * 1.05 - ax)
    ell = np.sqrt((ax / (hw * 1.42)) ** 2 + ((y - mouth) / (sub - mouth + .004)) ** 2); lips = g(.86, 1.0, np.sqrt((ax / (hw * 1.10)) ** 2 + ((y - (lip + low) / 2) / ((lip - low) / 2 + .0055)) ** 2))
    chin_ = g(-.004, .002, hw * 1.0 - ax) * g(-.003, .002, low - .004 - y) * g(chin - .034, chin - .022, y); ring = g(-.10, .06, 1.0 - ell) * lips
    full = np.clip(grow * 1.3, 0, 1) * lips; jaw = full * g(-.003, .004, (mouth - .012 - .0 * ax) - y + np.maximum(0, ax - .045) * 1.6) * g(-.01, .0, y - (chin - .035)); side = np.maximum(jaw * g(.0, .012, (mouth - .018 + np.maximum(0, ax - .05) * 3.2) - y), chin_ * g(-.002, .003, .010 - ax))
    n = cv2.GaussianBlur(r.random((W, W)).astype("f4"), (0, 0), .9); n = (n - n.min()) / (n.max() - n.min()); st = cv2.GaussianBlur(r.random((W, W)).astype("f4"), (1, 9), 0); st = np.clip((st - st.mean()) / st.std() * .22 + .5, 0, 1)
    L = {"moustache": (mous, .96), "handlebar": (np.maximum(hand, mous * .9), .97), "pencil": (pencil, .92), "goatee": (np.maximum(np.maximum(ring, chin_), mous * .9) * lips, .93), "short": (np.maximum(full, mous), .93), "stubble": (np.maximum(full, mous) * (.25 + .75 * (n > .52)), .52), "strap": (side, .92)}
    for k, (a, most) in L.items():
        a = np.clip(a * front, 0, 1) * M; a = np.clip(a * (.62 + .75 * st) if k != "stubble" else a, 0, 1) * most; a = cv2.GaussianBlur(a.astype("f4"), (0, 0), .8); c = (.030 + .055 * st)[..., None] * np.array([1, .86, .76])
        im = np.dstack([c[..., ::-1], a]); im = (np.clip(im, 0, 1) * 255).astype("u1"); im[..., :3] = im[..., :3] // 6 * 6; im[im[..., 3] < 3] = (10, 12, 14, 0); cv2.imwrite(os.path.join(ROOT, "people", "heromark_%s.png" % k), im, [cv2.IMWRITE_PNG_COMPRESSION, 9]); print(k, int((a > .3).sum()), os.path.getsize(os.path.join(ROOT, "people", "heromark_%s.png" % k)) // 1024, "KB")


if __name__ == "__main__":
    main()
