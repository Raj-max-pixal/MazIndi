"""Paints the hand-painted panels of the goods lorry (own drawings): peacock, lotus, hills with river, roses; tail board, doors, name boards, border.
usage: python build_lorry_art.py <out.png> <font.ttf>"""
import sys, math, random
from PIL import Image, ImageDraw, ImageFont, ImageFilter
K = 3; W, H = 1024, 768; im = Image.new("RGB", (W * K, H * K), (150, 40, 20)); d = ImageDraw.Draw(im); random.seed(5)
F = lambda s: ImageFont.truetype(sys.argv[2], int(s * K))
RED, YE, GR, BL, OR, CRM, PK, DK = (190, 24, 26), (250, 196, 30), (14, 104, 66), (18, 66, 168), (232, 104, 18), (250, 238, 208), (232, 74, 128), (34, 20, 26)
def el(x, y, rx, ry, c, o=None, w=1): d.ellipse([(x - rx) * K, (y - ry) * K, (x + rx) * K, (y + ry) * K], fill=c, outline=o, width=int(w * K))
def poly(p, c, o=None, w=1.2):
    q = [(x * K, y * K) for x, y in p]; d.polygon(q, fill=c)
    if o: d.line(q + q[:1], fill=o, width=int(w * K), joint="curve")
def ln(p, c, w): d.line([(x * K, y * K) for x, y in p], fill=c, width=int(w * K), joint="curve"); [el(x, y, w / 2, w / 2, c) for x, y in (p[0], p[-1])]
def petal(x, y, a, L, w, c, o=CRM, tip=None):
    """One brush leaf from (x, y) along angle a; a second lighter stroke inside gives the two-tone look of sign painters."""
    P = []; n = 14
    for s in (1, -1):
        for i in range(n + 1):
            t = i / n if s > 0 else 1 - i / n; r = math.sin(t ** .8 * math.pi) * w * s; P.append((x + math.cos(a) * L * t - math.sin(a) * r, y + math.sin(a) * L * t + math.cos(a) * r))
    poly(P, c, o, .9)
    if tip: Q = [(x + (px - x) * .72, y + (py - y) * .72) for px, py in P]; poly(Q, tip)
def rose(x, y, r, c=RED, l=True):
    if l: [petal(x, y, a, r * 2.1, r * .5, GR, CRM, (60, 160, 84)) for a in (.5, 2.5, 4.4)]
    for k, n, rr in ((1., 7, .62), (.66, 6, .50), (.36, 5, .36)):
        for i in range(n): a = i * 2 * math.pi / n + k * 3; el(x + math.cos(a) * r * k * .62, y + math.sin(a) * r * k * .62, r * rr, r * rr, tuple(min(255, int(v * (1.25 - k * .45) + 26 * (1 - k))) for v in c), tuple(int(v * .55) for v in c), .8)
    el(x, y, r * .2, r * .2, YE)
def lotus(x, y, r, c=PK):
    for a in (-2.9, -.24): petal(x, y, a, r * 1.25, r * .24, GR, CRM, (60, 160, 84))
    for a in (-2.62, -.52, -2.25, -.89, -1.9, -1.24): petal(x, y, a, r * 1.05, r * .24, c, CRM, (250, 160, 190))
    petal(x, y, -math.pi / 2, r * 1.15, r * .28, (244, 120, 160), CRM, (255, 210, 222))
def frame(x, y, w, h, c1=YE, c2=RED):
    for i, c in ((2, c1), (7, c2), (10, c1)): d.rectangle([(x + i) * K, (y + i) * K, (x + w - i) * K, (y + h - i) * K], outline=c, width=int((5 if i == 2 else 2.4) * K))
    for a, b in ((x + 12, y + 12), (x + w - 12, y + 12), (x + 12, y + h - 12), (x + w - 12, y + h - 12)): [petal(a, b, k * math.pi / 2 + .78, 15, 4, c1, c2) for k in range(4)]
def bg(x, y, w, h, a, b):
    for i in range(int(h * K)): t = i / (h * K); d.line([(x * K, y * K + i), ((x + w) * K, y * K + i)], fill=tuple(int(a[k] + (b[k] - a[k]) * t) for k in range(3)))
def peacock(x, y, s, flip=1):
    """Body at (x, y), tail fanned up behind it."""
    cx, cy = x, y
    for ring, (R, n, c) in enumerate(((92, 17, GR), (70, 13, (10, 130, 96)), (48, 9, (20, 150, 120)))):
        for i in range(n):
            a = -math.pi * (.04 + .92 * i / (n - 1)); px, py = cx + math.cos(a) * R * s, cy + math.sin(a) * R * s
            ln([(cx, cy), (px, py)], (190, 160, 40), 1.6 * s); petal(cx + math.cos(a) * R * .45 * s, cy + math.sin(a) * R * .45 * s, a, R * .66 * s, 8.5 * s, c, (200, 190, 70)); el(px, py, 7.6 * s, 7.6 * s, YE); el(px, py, 5.6 * s, 5.6 * s, (20, 150, 190)); el(px, py + 1 * s, 3 * s, 3 * s, (20, 24, 90))
    f = flip; N = []
    for i in range(21):
        t = i / 20; N.append((cx + f * (-4 + math.sin(t * 2.7) * 20 - t * 8) * s, cy + (22 - t * 74) * s))
    for i, p in enumerate(N): r = (20 - 15 * min(1, i / 15)) * s; el(p[0], p[1], r + 1.3 * s, r + 1.3 * s, CRM)
    for i, p in enumerate(N): r = (20 - 15 * min(1, i / 15)) * s; el(p[0], p[1], r, r, (16, 50 + i * 3, 170 + i * 2))
    hx, hy = N[-1]; el(hx, hy, 8 * s, 7 * s, (20, 100, 210), CRM, .8); poly([(hx + f * 7 * s, hy - 3 * s), (hx + f * 18 * s, hy + 2 * s), (hx + f * 6 * s, hy + 3 * s)], YE, DK, .6); el(hx + f * 2 * s, hy - 1.5 * s, 2.6 * s, 2.2 * s, CRM); el(hx + f * 2.4 * s, hy - 1.5 * s, 1.2 * s, 1.2 * s, DK)
    for a in (-.5, -.2, .1, .4): q = (hx + (math.sin(a) * 20 - f * 2) * s, hy - math.cos(a) * 20 * s); ln([(hx, hy - 5 * s), q], YE, 1.1 * s); el(q[0], q[1], 2.6 * s, 2.6 * s, (20, 150, 190), YE, .7)
    for i in range(5): petal(cx - f * (2 + i * 3) * s, cy + (6 + i * 5) * s, math.pi * (.5 + f * .22), 20 * s, 4 * s, (240, 150, 30), RED)
    for k in (-5, 5): ln([(cx + k * s, cy + 38 * s), (cx + k * s, cy + 54 * s)], OR, 2.2 * s); [ln([(cx + k * s, cy + 54 * s), (cx + (k + j) * s, cy + 58 * s)], OR, 1.8 * s) for j in (-5, 0, 5)]
def word(x, y, t, s, c, o, sh=None):
    f = F(s)
    if sh: d.text((x * K + s * .07 * K, y * K + s * .07 * K), t, font=f, fill=sh, anchor="mm", stroke_width=int(s * .07 * K), stroke_fill=sh)
    d.text((x * K, y * K), t, font=f, fill=c, anchor="mm", stroke_width=int(s * .055 * K), stroke_fill=o)
# --- four bays of 256 x 256
bg(0, 0, 256, 256, (250, 214, 90), (238, 128, 40)); peacock(128, 156, 1.08); rose(38, 218, 13); rose(218, 218, 13, PK); frame(0, 0, 256, 256)
bg(256, 0, 256, 256, (20, 74, 150), (16, 130, 150)); [d.arc([(256 + 20 + i * 52) * K, (196 + j * 12) * K, (256 + 60 + i * 52) * K, (208 + j * 12) * K], 180, 360, fill=(150, 220, 230), width=2 * K) for i in range(4) for j in range(3)]; lotus(384, 176, 78); lotus(312, 206, 26); lotus(458, 206, 26); el(384, 50, 17, 17, YE, OR, 2); [petal(384 + math.cos(a * math.pi / 6) * 20, 50 + math.sin(a * math.pi / 6) * 20, a * math.pi / 6, 15, 3.4, YE, OR) for a in range(12)]; frame(256, 0, 256, 256, YE, GR)
bg(512, 0, 256, 256, (238, 96, 40), (254, 214, 110)); el(640, 118, 30, 30, (255, 240, 170), YE, 3)
for p, c, e in (([(512, 150), (566, 74), (604, 122), (650, 62), (704, 128), (736, 92), (768, 142), (768, 190), (512, 190)], (84, 70, 150), (230, 230, 245)), ([(512, 172), (560, 130), (620, 168), (690, 136), (768, 176), (768, 256), (512, 256)], (26, 120, 66), (120, 190, 90))): poly(p, c, e, 2)
poly([(628, 160), (652, 160), (700, 256), (566, 256)], (70, 150, 210), (210, 236, 250), 2); [ln([(600 + j * 20, 190 + j * 14), (640 + j * 16, 190 + j * 14)], (220, 240, 250), 1.6) for j in range(4)]
d.rectangle([536 * K, 176 * K, 578 * K, 208 * K], fill=CRM, outline=DK, width=K); poly([(530, 178), (557, 156), (584, 178)], RED, DK); d.rectangle([552 * K, 188 * K, 562 * K, 208 * K], fill=(110, 60, 30))
for x in (726, 742): ln([(x, 222), (x + 5, 176)], (110, 66, 30), 4); [petal(x + 5, 176, a, 26, 4.5, GR, (150, 210, 90)) for a in (-.4, .5, 2.6, 3.6, -1.4, 1.3)]
for x in (586, 606, 660): ln([(x, 96), (x + 6, 91), (x + 12, 96)], DK, 1.5); ln([(x + 12, 96), (x + 18, 91), (x + 24, 96)], DK, 1.5)
frame(512, 0, 256, 256, YE, BL)
bg(768, 0, 256, 256, (16, 96, 62), (8, 62, 48)); poly([(866, 170), (926, 170), (914, 232), (878, 232)], YE, RED, 3); [petal(896, 232 - j * 0, a, 24, 5, OR, RED) for j, a in enumerate((-1.9, -1.24, -1.57))]
for x, y, r, c in ((896, 92, 30, RED), (842, 124, 24, PK), (950, 124, 24, OR), (866, 64, 17, YE), (928, 64, 17, PK), (812, 88, 15, OR), (980, 88, 15, RED), (896, 146, 22, PK)): rose(x, y, r, c)
frame(768, 0, 256, 256, YE, RED)
# --- tail board 640 x 320 (a quiet band in the middle stays free for the words of the lorry)
bg(0, 256, 640, 320, (196, 34, 28), (138, 16, 24)); d.rectangle([24 * K, 372 * K, 616 * K, 456 * K], fill=(12, 84, 56), outline=YE, width=4 * K)
peacock(92, 330, .50); peacock(548, 330, .50, -1); word(320, 308, "GOODS CARRIER", 40, YE, DK, (70, 6, 10)); rose(160, 352, 8, PK); rose(480, 352, 8, PK); word(320, 514, "HORN  OK  PLEASE", 54, CRM, BL, DK); lotus(64, 534, 30); lotus(576, 534, 30); frame(0, 256, 640, 320)
# --- door 384 x 320
bg(640, 256, 384, 320, (240, 150, 34), (226, 96, 20)); peacock(832, 446, 1.05); [rose(x, 540, 12, c) for x, c in ((690, RED), (976, RED), (740, PK), (926, PK))]; frame(640, 256, 384, 320, YE, GR)
# --- boards and the border
bg(0, 576, 1024, 64, (16, 62, 150), (10, 40, 110)); word(512, 608, "ROAD KING", 44, YE, RED, DK); [lotus(x, 626, 22) for x in (70, 954)]; [rose(x, 608, 13, c) for x, c in ((160, RED), (240, OR), (864, RED), (784, OR))]; d.rectangle([2 * K, 578 * K, 1022 * K, 638 * K], outline=YE, width=4 * K)
bg(0, 640, 1024, 64, (200, 30, 28), (150, 16, 24))
for i in range(16): x = 32 + i * 64; rose(x, 672, 11, (YE, PK, CRM)[i % 3], False); [petal(x + 32, 672, a, 18, 5, (250, 196, 30), GR) for a in (0, math.pi / 2, math.pi, -math.pi / 2)]
d.rectangle([0, 642 * K, 1024 * K, 645 * K], fill=YE); d.rectangle([0, 699 * K, 1024 * K, 702 * K], fill=YE)
bg(0, 704, 1024, 64, (250, 190, 30), (240, 150, 20)); word(512, 736, "ALL INDIA PERMIT", 42, RED, CRM, None); [petal(x, 736, a, 24, 7, GR, CRM) for x in (110, 200, 824, 914) for a in (0, 2.1, 4.2)]
im = im.resize((W, H), Image.LANCZOS)
n = Image.effect_noise((W, H), 16).convert("L").filter(ImageFilter.GaussianBlur(.6)); g = Image.merge("RGB", (n, n, n)); im = Image.blend(im, Image.blend(im, g, .22), .5); im.save(sys.argv[1])      # brush and dust
