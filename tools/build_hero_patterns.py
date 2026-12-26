"""Three seamless patterns of our own for the clothes of the heroes: palm trees, large flowers, dust. White with alpha. usage: build_hero_patterns.py <game/assets/people>"""
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFilter
OUT = sys.argv[1]; N = 1024; R = np.random.default_rng(8)
def save(n, im): a = im.resize((256, 256), Image.LANCZOS); o = Image.new("RGBA", (256, 256), (255, 255, 255, 0)); o.putalpha(a); o.save(f"{OUT}/pat_{n}.png", optimize=True)
def wrap(draw_one, spots):
    im = Image.new("L", (N * 3, N * 3), 0); d = ImageDraw.Draw(im)
    for s in spots:
        for ox in range(3):
            for oy in range(3): draw_one(d, s[0] + ox * N, s[1] + oy * N, *s[2:])
    return im.crop((N, N, 2 * N, 2 * N))
def palm(d, x, y, k, lean):
    P = [(x + lean * k * (t / 9) ** 2 * 60, y - t / 9 * 230 * k) for t in range(10)]; d.line(P, fill=230, width=int(15 * k)); tx, ty = P[-1]
    for i in range(9):
        a = np.pi * (i / 8) * 1.24 - .38; L = 135 * k; mid = [(tx + np.cos(a) * L * t, ty - np.sin(a) * L * .72 * t + 95 * k * t * t) for t in np.linspace(0, 1, 9)]
        for q in range(8): d.line([mid[q], mid[q + 1]], fill=230, width=max(2, int((26 - 24 * abs(q / 7 - .35)) * k)))
save("palms", wrap(palm, [(210, 420, 1.15, 1), (700, 330, .9, -1), (470, 860, 1.2, -1), (930, 800, 1.0, 1), (60, 980, .8, 1)]))
def petals(d, x, y, r, turn):
    for i in range(5):
        a = turn + i * 2 * np.pi / 5; c = (x + np.cos(a) * r * .62, y + np.sin(a) * r * .62); d.ellipse([c[0] - r * .46, c[1] - r * .46, c[0] + r * .46, c[1] + r * .46], fill=215)
    for i in range(5): a = turn + (i + .5) * 2 * np.pi / 5; d.line([(x, y), (x + np.cos(a) * r * 1.0, y + np.sin(a) * r * 1.0)], fill=0, width=int(r * .09))
    d.ellipse([x - r * .2, y - r * .2, x + r * .2, y + r * .2], fill=0); d.ellipse([x - r * .11, y - r * .11, x + r * .11, y + r * .11], fill=255)
    for s in (-1, 1): a = turn + s * .9 + 2; p = (x + np.cos(a) * r * 1.35, y + np.sin(a) * r * 1.35); d.line([(x + np.cos(a) * r * .95, y + np.sin(a) * r * .95), (x + np.cos(a) * r * 1.8, y + np.sin(a) * r * 1.8)], fill=150, width=int(r * .26))
save("petals", wrap(petals, [(180, 200, 120, .3), (640, 130, 90, 1.1), (430, 540, 135, 2.0), (860, 480, 105, .7), (150, 800, 100, 1.7), (690, 880, 125, 2.6)]))
f = np.fft.fftfreq(N)[:, None] ** 2 + np.fft.fftfreq(N)[None] ** 2; n = np.fft.ifft2(np.fft.fft2(R.standard_normal((N, N))) / (f + 2e-5) ** .8).real; n = (n - n.mean()) / n.std()
save("dust", Image.fromarray((np.clip((n - .2) * .45, 0, .72) * 255).astype("uint8")))
