#!/usr/bin/env python3
"""The hanging boards of the menu, drawn from nothing: wood in three colours, a rope, and the leaves on top. Own work, no pictures of others.
Usage: python3 tools/build_menu_art.py   ->  game/assets/menu/*.png"""
import math, random, pathlib
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
O = pathlib.Path(__file__).resolve().parents[1] / "game/assets/menu"; O.mkdir(parents=True, exist_ok=True)
S = 2
def noise(w, h, sx, sy, r):
    n = r.random((max(2, h // sy + 2), max(2, w // sx + 2))).astype(np.float32)
    return np.asarray(Image.fromarray(n).resize((w, h), Image.BICUBIC))
def board(name, base, dark, light, seed):
    W, H = 760 * S, 112 * S; r = np.random.default_rng(seed); yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    warp = noise(W, H, 260, 70, r) * 34 + noise(W, H, 900, 40, r) * 60
    ring = 0.5 + 0.5 * np.sin((yy + warp) / (5.2 * S)); fine = noise(W, H, 130, 2, r)
    g = np.clip(0.34 + 0.30 * ring ** 2 + 0.36 * fine, 0, 1)
    for kx, ky, rr in [(0.27, 0.62, 15), (0.71, 0.33, 11)]:      # two knots
        d = np.hypot((xx - W * kx) / 2.3, yy - H * ky) / S; g = np.where(d < rr, 0.5 + 0.4 * np.sin(d * 1.7), g) * np.clip(0.45 + d / rr * 0.55, 0.4, 1)
    b, k, l = (np.array(c, np.float32) for c in (base, dark, light)); col = k + (b - k) * g[..., None]; col = col + (l - col) * np.clip(g - 0.78, 0, 1)[..., None] * 1.2
    # outline: a sawn plank, round corners, edges a little uneven
    rnd = random.Random(seed); m = Image.new("L", (W, H), 0); d = ImageDraw.Draw(m); p = 8 * S; R = 20 * S; pts = []
    for cx, cy, a0 in [(W - p - R, p + R, -90), (W - p - R, H - p - R, 0), (p + R, H - p - R, 90), (p + R, p + R, 180)]:
        for i in range(9): a = math.radians(a0 + i * 90 / 8); pts.append((cx + R * math.cos(a), cy + R * math.sin(a) * 0.95))
        n = 26 if a0 in (0, 180) else 3; nx = {-90: (0, 1), 0: (-1, 0), 90: (0, -1), 180: (1, 0)}[a0]; L = (W - 2 * p - 2 * R) if a0 in (0, 180) else (H - 2 * p - 2 * R)
        for i in range(1, n): q = L * i / n; pts.append((pts[-1][0] if nx[0] == 0 else (cx + nx[0] * q), (cy + nx[1] * q) if nx[1] else (cy + (R if a0 == 0 else -R) * 0.95) + rnd.uniform(-1.2, 1.2) * S))
    d.polygon(pts, fill=255); m = m.filter(ImageFilter.GaussianBlur(1.2 * S)).point(lambda v: 0 if v < 110 else (255 if v > 145 else (v - 110) * 7)); a = np.asarray(m).astype(np.float32) / 255
    soft = lambda q: np.asarray(m.filter(ImageFilter.GaussianBlur(q * S))).astype(np.float32) / 255
    s = soft(3.2); gy, gx = np.gradient(s); lit = -(gy * 1.0 + gx * 0.35) * 9 * S / 2 * -1
    col = col * (1 + np.clip(lit, -0.62, 0.55))[..., None]; col += (l * 0.5)[None, None] * np.clip(lit - 0.12, 0, 0.6)[..., None]
    inner = np.clip((soft(9) - 0.55) / 0.45, 0, 1); col *= (0.80 + 0.20 * inner)[..., None]
    end = np.clip(np.maximum(1 - (xx - p) / (22 * S), 1 - (W - p - xx) / (22 * S)), 0, 1); col *= (1 - 0.34 * (end > 0.02) * (0.55 + 0.45 * ring))[..., None]      # sawn ends
    for q in (46, 760 - 46):      # holes for the ropes
        for y in (24, 112 - 24):
            dd = np.hypot(xx - q * S, yy - y * S) / S; col = np.where((dd < 7.5)[..., None], col * 0.55, col); col = np.where((dd < 5.2)[..., None], np.array([24, 12, 8], np.float32), col)
    sh = np.asarray(m.filter(ImageFilter.GaussianBlur(4 * S)).transform((W, H), Image.AFFINE, (1, 0, 0, 0, 1, -5 * S))).astype(np.float32) / 255 * 0.55
    al = a + sh * (1 - a); out = np.dstack([np.clip(col, 0, 255) * (a / np.maximum(al, 1e-3))[..., None], al * 255]).astype(np.uint8)
    Image.fromarray(out, "RGBA").resize((W // S, H // S), Image.LANCZOS).save(O / name, optimize=True)
def rope():
    W, H = 16 * 4, 32 * 4; im = np.zeros((H, W, 4), np.float32)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); u = (xx - W / 2) / (W * 0.40); ph = (yy / H * 2 - u * 0.45) % 1.0; strand = np.sin(ph * math.pi) ** 0.6; rd = np.sqrt(np.clip(1 - u * u, 0, 1)); c = np.array([214, 172, 104], np.float32)
    im[..., :3] = c * (0.30 + 0.70 * strand * (0.35 + 0.65 * rd))[..., None]; im[..., 3] = np.clip((1 - np.abs(u)) * 12, 0, 1) * 255
    Image.fromarray(im.astype(np.uint8), "RGBA").resize((16, 32), Image.LANCZOS).save(O / "rope.png", optimize=True)
def leaf(im, x, y, L, w, a, c, rnd):
    q = int(L * 2.2); t = Image.new("RGBA", (q, q), (0, 0, 0, 0)); d = ImageDraw.Draw(t); o = q / 2; up, lo = [], []
    for i in range(15): f = i / 14; s = math.sin(math.pi * f ** 0.85) * w * (1 - 0.25 * f); b = math.sin(f * math.pi) * L * 0.06; up.append((o + L * f, o - s + b)); lo.append((o + L * f, o + s * 0.95 + b))
    d.polygon(up + lo[::-1], fill=tuple(int(v * 0.45) for v in c) + (255,)); k = lambda P, e: [(o + (px - o) * 0.97 + L * 0.01, o + (py - o) * e) for px, py in P]
    d.polygon(k(up, 0.86) + k(lo, 0.82)[::-1], fill=c + (255,)); d.polygon(k(up, 0.80) + [(o + L * i / 14, o + math.sin(i / 14 * math.pi) * L * 0.06) for i in range(14, -1, -1)], fill=tuple(min(255, int(v * 1.22 + 8)) for v in c) + (255,))
    mid = [(o + L * i / 14, o + math.sin(i / 14 * math.pi) * L * 0.06) for i in range(15)]; d.line(mid, fill=tuple(min(255, int(v * 1.55 + 30)) for v in c) + (255,), width=max(1, int(L / 34)))
    for i in range(3, 12, 2): fx, fy = mid[i]; s = math.sin(math.pi * (i / 14) ** 0.85) * w * 0.7; [d.line([(fx, fy), (fx + L * 0.10, fy + g * s)], fill=tuple(int(v * 0.8) for v in c) + (255,), width=1) for g in (-1, 1)]
    t = t.rotate(-math.degrees(a), resample=Image.BICUBIC); im.alpha_composite(t, (int(max(0, min(im.width - q, x - o))), int(max(0, min(im.height - q, y - o)))))
def flower(im, x, y, R, c, rnd):
    d = ImageDraw.Draw(im); d.ellipse((x - R * 1.04, y - R * 1.0, x + R * 1.04, y + R * 1.1), fill=(80, 26, 6, 255))
    for k in range(5):
        rr = R * (1 - k * 0.19); n = 15 - k * 2
        for i in range(n): a = i * math.tau / n + k * 0.7; px, py = x + math.cos(a) * rr * 0.80, y + math.sin(a) * rr * 0.80; q = R * 0.25; e = 0.70 + 0.11 * k + rnd.uniform(-0.07, 0.07); d.ellipse((px - q, py - q, px + q, py + q), fill=tuple(min(255, int(v * e)) for v in c) + (255,))
def leaves():
    W, H = 900 * S, 150 * S; im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); rnd = random.Random(7); G = [(44, 104, 34), (62, 132, 40), (86, 154, 46), (36, 88, 40), (112, 170, 52)]
    for j, (n, y0, sp, dn) in enumerate([(54, 46, 14, 0.9), (60, 40, 12, 0.6), (46, 32, 10, 0.2)]):
        for i in range(n):
            x = 60 * S + (W - 120 * S) * (i + rnd.random()) / n; e = abs(x / W - 0.5) * 2; y = (y0 + rnd.uniform(-sp, sp) + 10 * e ** 6) * S; a = math.pi / 2 * rnd.uniform(0.35, 1.65) if rnd.random() < dn else rnd.uniform(-math.pi, math.pi); L = rnd.uniform(28, 46) * S * (1.0 + 0.25 * e ** 4); leaf(im, x, y, L, L * 0.20, a, G[(rnd.randrange(3) + j) % 5], rnd)
    for ex, sg in ((66, 1), (834, -1)):      # hanging twigs at both ends
        for i in range(6): leaf(im, (ex + rnd.uniform(-9, 9)) * S, (56 + i * 11) * S, rnd.uniform(24, 34) * S, 6.4 * S, math.pi / 2 + (0.7 if i % 2 else -0.7), G[i % 5], rnd)
    for x, y, r in [(150, 44, 15), (176, 54, 12), (450, 42, 16), (424, 52, 12), (477, 53, 12), (738, 44, 15), (712, 54, 12)]: flower(im, x * S, y * S, r * S, (255, 168, 26) if r > 13 else (240, 104, 24), rnd)
    sh = Image.new("RGBA", im.size, (10, 6, 4, 0)); sh.putalpha(im.getchannel("A").filter(ImageFilter.GaussianBlur(4 * S)).point(lambda v: int(v * 0.5))); o = Image.new("RGBA", im.size, (0, 0, 0, 0)); o.alpha_composite(sh, (0, 5 * S)); o.alpha_composite(im)
    o.resize((W // S, H // S), Image.LANCZOS).quantize(192, method=Image.Quantize.FASTOCTREE).save(O / "leaves.png", optimize=True)
board("board.png", (176, 112, 58), (92, 48, 22), (226, 170, 104), 3)
board("board_on.png", (255, 196, 52), (226, 138, 22), (255, 238, 170), 5)
board("board_exit.png", (226, 62, 44), (132, 20, 18), (255, 140, 110), 9)
rope(); leaves()
