"""Shop posters from portraits of our own figures (tests/d_tales.gd, part "posters"). All names are invented. usage: make_posters.py <folder with n_po*.png> <game>"""
import sys, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
src, game = sys.argv[1], sys.argv[2]
W, H = 384, 512
P = [(5, "Nilaveni", "SILKS FOR ONE HUNDRED WEDDINGS", (120, 18, 40), (245, 190, 70)), (21, "Semponn", "GOLD THAT YOUR MOTHER LIKES", (250, 214, 120), (120, 20, 30)),
     (13, "Kayal", "NEW SAREES EVERY FRIDAY", (246, 236, 214), (28, 60, 140)), (3, "Thulir", "HAIR  ·  FACE  ·  BRIDE", (250, 205, 190), (170, 50, 70)),
     (15, "Veeran", "KURTAS FOR EVERY FUNCTION", (222, 190, 110), (70, 35, 100)), (6, "Kavin", "SHIRTS THAT STAY WHITE", (40, 92, 120), (255, 255, 255)),
     (9, "Oosi & Nool", "STITCHED IN TWO HOURS", (252, 226, 150), (170, 30, 60)), (12, "Pesu", "TALK MORE, PAY LESS", (36, 120, 96), (255, 214, 80))]
out = Image.new("RGB", (W * 4, H * 2))
big = ImageFont.truetype(game + "/assets/fonts/BalooThambi2.ttf", 74); big.set_variation_by_axes([800])
small = ImageFont.truetype(game + "/assets/fonts/BalooThambi2.ttf", 21); small.set_variation_by_axes([700])
for n, (i, name, line, bg, fg) in enumerate(P):
    im = Image.new("RGB", (W, H), bg); d = ImageDraw.Draw(im, "RGBA"); cx, cy = W // 2, 215
    for k in range(24):      # rays and rings behind the figure
        a = math.tau * k / 24; b = a + math.tau / 48
        d.polygon([(cx, cy), (cx + 600 * math.cos(a), cy + 600 * math.sin(a)), (cx + 600 * math.cos(b), cy + 600 * math.sin(b))], fill=(255, 255, 255, 20))
    for r, al in ((178, 50), (160, 60)): d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=fg + (al * 3,), width=3)
    for k in range(36): a = math.tau * k / 36; x, y = cx + 169 * math.cos(a), cy + 169 * math.sin(a); d.ellipse((x - 3, y - 3, x + 3, y + 3), fill=fg + (190,))
    m = Image.open(f"{src}/n_po{i}.png").convert("RGBA"); box = m.getbbox(); m = m.crop((0, max(0, box[1] - 6), W, 512)); k = 1.42; m = m.resize((int(m.width * k), int(m.height * k)), Image.LANCZOS)
    bb = m.getbbox(); x0 = cx - (bb[0] + bb[2]) // 2; sh = Image.new("RGBA", m.size, (0, 0, 0, 0)); sh.paste((0, 0, 0, 90), mask=m.split()[3]); sh = sh.filter(ImageFilter.GaussianBlur(7))
    im.paste(sh, (x0 + 8, 34), sh); im.paste(m, (x0, 26), m); d = ImageDraw.Draw(im, "RGBA")
    d.rectangle((0, 398, W, H), fill=fg + (255,)); d.rectangle((0, 394, W, 400), fill=bg + (255,))
    f = big; w = d.textlength(name, font=f)
    if w > W - 24: f = ImageFont.truetype(game + "/assets/fonts/BalooThambi2.ttf", int(74 * (W - 24) / w)); f.set_variation_by_axes([800]); w = d.textlength(name, font=f)
    d.text(((W - w) / 2, 436), name, font=f, fill=bg, anchor="lm"); w = d.textlength(line, font=small); d.text(((W - w) / 2, 490), line, font=small, fill=bg, anchor="lm")
    d.rectangle((3, 3, W - 4, H - 4), outline=(255, 255, 255, 120), width=3); out.paste(im, ((n % 4) * W, (n // 4) * H))
out.save(game + "/assets/posters.jpg", quality=88)
