#!/usr/bin/env python3
"""Draws the embroidered peacock for the black jacket (our own drawing): game/assets/people/peacock.png, 512 x 512, see-through ground."""
import math, random, os
from PIL import Image, ImageDraw, ImageFilter
K = 4; N = 512 * K
random.seed(7)
im = Image.new("RGBA", (N, N), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
GOLD = (236, 184, 74); TEAL = (22, 150, 142); BLUE = (28, 84, 190); GREEN = (70, 168, 84); DEEP = (14, 48, 112); RED = (196, 44, 58)
def stitch(p, q, c, w):
    """One line of thread: short stitches, each a little lighter or darker."""
    L = math.dist(p, q); n = max(1, int(L / (9 * K)))
    for i in range(n):
        a = i / n; b = (i + 0.86) / n; f = random.uniform(0.78, 1.18)
        d.line([p[0] + (q[0] - p[0]) * a, p[1] + (q[1] - p[1]) * a, p[0] + (q[0] - p[0]) * b, p[1] + (q[1] - p[1]) * b], fill=tuple(min(255, int(v * f)) for v in c) + (255,), width=int(w * K))
def curve(P, c, w):
    for a, b in zip(P, P[1:]): stitch(a, b, c, w)
def petal(cx, cy, r, ang, c, k=1.0):
    """A drop filled with threads that run to its tip."""
    n = int(r / K * 1.2)
    for i in range(n):
        t = -1 + 2 * (i + 0.5) / n; h = math.sqrt(1 - t * t) * r * k; x0 = t * r * 0.62; f = random.uniform(0.8, 1.15)
        a = (x0, h * 0.6); b = (x0 * 0.35, -h * 1.05); R = lambda p: (cx + p[0] * math.cos(ang) - p[1] * math.sin(ang), cy + p[0] * math.sin(ang) + p[1] * math.cos(ang))
        d.line([R(a), R(b)], fill=tuple(min(255, int(v * f)) for v in c) + (255,), width=int(1.6 * K))
O = (N * 0.5, N * 0.66)
rings = [(0.585, 15, 1.02), (0.45, 13, 0.97), (0.315, 9, 0.90)]
for R, n, span in rings:
    for i in range(n):
        a = -math.pi / 2 + (i / (n - 1) - 0.5) * math.pi * span; L = N * R * (1.0 - 0.10 * abs(i / (n - 1) - 0.5)); e = (O[0] + math.cos(a) * L * 0.80, O[1] + math.sin(a) * L)
        curve([(O[0] + (e[0] - O[0]) * t + math.sin(t * math.pi) * 10 * K * (1 if i < n / 2 else -1), O[1] + (e[1] - O[1]) * t) for t in [j / 8 for j in range(1, 9)]], GOLD, 1.7)
        for j in range(3, 11):
            t = j / 11; p = (O[0] + (e[0] - O[0]) * t, O[1] + (e[1] - O[1]) * t)
            for s in (-1, 1):
                b = a + s * 0.62; l = (13 + 9 * t) * K; stitch(p, (p[0] + math.cos(b) * l, p[1] + math.sin(b) * l), GREEN if (i + j) % 2 else TEAL, 1.6)
        r = 30 * K * (0.72 + R * 0.55); petal(e[0], e[1], r, a + math.pi / 2, GOLD); petal(e[0], e[1], r * 0.80, a + math.pi / 2, TEAL); petal(e[0], e[1] , r * 0.52, a + math.pi / 2, BLUE); petal(e[0], e[1], r * 0.27, a + math.pi / 2, DEEP)
# the body: breast, neck in an S, head with a crown
for i in range(60):
    t = i / 59; y = O[1] + (0.10 - 0.42 * t) * N; x = O[0] + math.sin(t * 5.2) * 0.016 * N; w = (0.072 * (1 - t) ** 0.55 * math.sin(math.pi * min(1, 0.32 + t * 0.7)) + 0.020) * N
    c = BLUE if t > 0.35 else tuple(int(BLUE[k] * (t / 0.35) + TEAL[k] * (1 - t / 0.35)) for k in range(3)); stitch((x - w, y + w * 0.35), (x, y - w * 0.25), c, 4.4); stitch((x, y - w * 0.25), (x + w, y + w * 0.35), c, 4.4)
for i in range(7):
    for s in (-1, 1): petal(O[0] + s * (0.012 + 0.012 * (i % 3)) * N, O[1] + (0.09 - i * 0.030) * N, 7.5 * K, 0.35 * s, GOLD if i % 2 else GREEN, 1.0)
hx, hy = O[0] + math.sin(5.2) * 0.016 * N, O[1] - 0.335 * N
petal(hx, hy, 17 * K, 0, BLUE); d.polygon([(hx + 12 * K, hy - 3 * K), (hx + 31 * K, hy + 4 * K), (hx + 12 * K, hy + 7 * K)], fill=GOLD + (255,)); d.ellipse([hx + 1 * K, hy - 7 * K, hx + 9 * K, hy + 1 * K], fill=(250, 246, 230, 255)); d.ellipse([hx + 4 * K, hy - 5 * K, hx + 8 * K, hy - 1 * K], fill=(12, 12, 20, 255))
for i in range(5):
    a = -math.pi / 2 + (i - 2) * 0.26; e = (hx + math.cos(a) * 42 * K, hy + math.sin(a) * 42 * K); stitch((hx + math.cos(a) * 14 * K, hy + math.sin(a) * 14 * K), e, GOLD, 1.7); d.ellipse([e[0] - 4.5 * K, e[1] - 4.5 * K, e[0] + 4.5 * K, e[1] + 4.5 * K], fill=(RED if i % 2 else TEAL) + (255,), outline=GOLD + (255,), width=K)
for s in (-1, 1):      # feet, a branch with leaves and flowers
    stitch((O[0] + s * 13 * K, O[1] + 0.10 * N), (O[0] + s * 17 * K, O[1] + 0.165 * N), GOLD, 3.0)
curve([(N * (0.16 + 0.68 * t), O[1] + (0.17 + 0.030 * math.sin(t * math.pi * 2)) * N) for t in [j / 24 for j in range(25)]], GOLD, 3.0)
for i in range(16):
    t = (i + 0.5) / 16; x = N * (0.16 + 0.68 * t); y = O[1] + (0.17 + 0.030 * math.sin(t * math.pi * 2)) * N; s = 1 if i % 2 else -1
    if i % 5 == 2:
        for k in range(6): petal(x + math.cos(k * math.pi / 3) * 9 * K, y + s * 15 * K + math.sin(k * math.pi / 3) * 9 * K, 8 * K, k * math.pi / 3 + math.pi / 2, RED)
        petal(x, y + s * 15 * K, 5 * K, 0, GOLD)
    else: petal(x, y + s * 13 * K, 10 * K, 0.5 * s if s > 0 else math.pi - 0.5, GREEN, 1.1)
# the thread stands up: a little light from the left above
im = im.resize((512, 512), Image.LANCZOS); a = im.getchannel("A"); hi = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, (255, 255, 255)), 0.0)
bg = Image.new("RGB", im.size, (40, 60, 70)); bg.paste(im.convert("RGB"), mask=a); bg = Image.composite(im.convert("RGB"), bg.filter(ImageFilter.GaussianBlur(3)), a)
o = bg.convert("RGBA"); o.putalpha(a.point(lambda v: 255 if v > 150 else int(v * 1.6))); out = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "people", "peacock.png"); o.save(out, optimize=True); print(os.path.getsize(out) // 1024, "KB")
