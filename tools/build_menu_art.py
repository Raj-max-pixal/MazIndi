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
def plate(name, top, low, rim, glow, text_dark=False):
    """Lacquer with a bevelled gold rim, a soft shine in the upper half and two gold rings for the chains."""
    W, H = 760 * S, 112 * S; yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); p = 9 * S; R = 17 * S
    def box(q):      # distance to a rounded box, negative inside
        dx = np.abs(xx - W / 2) - (W / 2 - p - q - R); dy = np.abs(yy - H / 2) - (H / 2 - p - q - R); return np.hypot(np.maximum(dx, 0), np.maximum(dy, 0)) + np.minimum(np.maximum(dx, dy), 0) - R
    d = box(0.0) / S; f = (yy - p) / (H - 2 * p); a = np.clip(0.5 - d, 0, 1); t, l, g, w = (np.array(c, np.float32) for c in (top, low, rim, glow))
    col = t + (l - t) * np.clip(f, 0, 1)[..., None] ** 0.8
    r = np.random.default_rng(3); col *= (0.97 + 0.06 * noise(W, H, 300, 3, r))[..., None]      # brushed, only just visible
    shine = np.exp(-((f - 0.16) / 0.14) ** 2) * (0.55 + 0.45 * np.cos((xx / W - 0.42) * 3.0)); col += w * (shine * 0.42)[..., None]
    edge = np.exp(-((d + 11) / 9.0) ** 2); col *= (1 - 0.30 * edge)[..., None]      # the plate lies deeper than its rim
    band = np.clip(1 - np.abs(d + 3.1) / 2.7, 0, 1) ** 0.5; lit = 0.52 + 0.62 * np.clip(1 - f, 0, 1) + 0.28 * np.cos((xx / W) * 11.0 + f * 2.0) * 0.6; metal = g * lit[..., None] + np.array([255, 244, 205], np.float32) * (np.clip(lit - 0.95, 0, 1) * 0.9)[..., None]
    col = col + (metal - col) * band[..., None]; thin = np.clip(1 - np.abs(d + 9.4) / 0.9, 0, 1) * 0.55; col = col + (g - col) * thin[..., None]
    for q in (46, 760 - 46):
        for y in (22, 112 - 22):
            e = np.hypot(xx - q * S, yy - y * S) / S; ring = np.clip(1 - np.abs(e - 6.4) / 2.3, 0, 1) ** 0.5; col = np.where((e < 5.4)[..., None], np.array([16, 8, 10], np.float32), col); col = col + (metal * 1.1 - col) * ring[..., None]
    m = Image.fromarray((a * 255).astype(np.uint8)); sh = np.asarray(m.filter(ImageFilter.GaussianBlur(5 * S)).transform((W, H), Image.AFFINE, (1, 0, 0, 0, 1, -5 * S))).astype(np.float32) / 255 * 0.6
    al = a + sh * (1 - a); out = np.dstack([np.clip(col, 0, 255) * (a / np.maximum(al, 1e-3))[..., None], al * 255]).astype(np.uint8); Image.fromarray(out, "RGBA").resize((W // S, H // S), Image.LANCZOS).save(O / name, optimize=True)
def chain():
    W, H = 16 * 4, 32 * 4; yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); im = np.zeros((H, W, 4), np.float32)
    for k, (cy, wide) in enumerate([(0.0, 1), (0.5, 0), (1.0, 1)]):
        x = (xx - W / 2) / (W * (0.27 if wide else 0.10)); y = (yy - cy * H) / (H * 0.30); d = np.abs(np.hypot(x, y) - 1.0) * (W * 0.27 if wide else W * 0.22); q = np.clip(1 - d / 8.5, 0, 1) ** 0.5; lit = 0.55 + 0.55 * np.clip(0.5 - x * 0.45, 0, 1); c = np.array([232, 178, 78], np.float32) * lit[..., None]; im[..., :3] = im[..., :3] + (c - im[..., :3]) * np.clip(q * 1.6, 0, 1)[..., None]; im[..., 3] = np.maximum(im[..., 3], np.clip(q * 2, 0, 1) * 255)
    Image.fromarray(np.clip(im, 0, 255).astype(np.uint8), "RGBA").resize((16, 32), Image.LANCZOS).save(O / "rope.png", optimize=True)
plate("board.png", (64, 20, 34), (24, 7, 16), (214, 160, 68), (255, 170, 150))
plate("board_on.png", (255, 214, 92), (232, 132, 18), (255, 226, 140), (255, 255, 230))
plate("board_exit.png", (236, 54, 44), (128, 12, 20), (255, 196, 120), (255, 200, 180))
chain(); leaves()
