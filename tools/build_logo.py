#!/usr/bin/env python3
"""From the player's own logo picture to every size the game needs: black ground made clear, the small badges on the motorbike painted over, icons cut to the big M.
Usage: python3 tools/build_logo.py"""
import pathlib
import cv2, numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage
R = pathlib.Path(__file__).resolve().parents[1]; L = R / "assets 2/logo"
im = cv2.imread(str(R / "assets 2/file_0000000095bc92118ea280f7d8e9f0b2.png"))
m = np.zeros(im.shape[:2], np.uint8)
for x0, y0, x1, y1 in [(564, 797, 621, 829), (778, 908, 808, 930)]: m[y0:y1, x0:x1] = 255      # badges on the tank and the side panel
soft = cv2.inpaint(im, m, 9, cv2.INPAINT_TELEA); k = cv2.GaussianBlur(m, (0, 0), 2)[..., None] / 255.0; im = (im * (1 - k) + cv2.GaussianBlur(soft, (0, 0), 1.2) * k).astype(np.uint8)
rgb = im[..., ::-1].astype(np.float32); lum = rgb.max(2)
lab, n = ndimage.label(lum < 34); edge = set(np.unique(np.r_[lab[0], lab[-1], lab[:, 0], lab[:, -1]])) - {0}; out = np.isin(lab, list(edge))      # the black that touches the rim of the picture
disc = np.hypot(*np.mgrid[-11:12, -11:12]) <= 11; solid = np.pad(~out, 30); solid = ndimage.binary_fill_holes(ndimage.binary_closing(solid, disc))[30:-30, 30:-30]; out &= ~solid      # nothing inside the shield becomes clear
grown = ndimage.binary_dilation(out, iterations=2); a = np.where(out, 0.0, np.where(grown, np.clip(lum / 110.0, 0, 1), 1.0))
# a thin dark rim keeps the gold readable on a bright ground
rim = np.asarray(Image.fromarray(((1 - out) * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.GaussianBlur(1.6))).astype(np.float32) / 255
al = np.maximum(a, rim * 0.92); col = np.where(out[..., None], np.array([12, 8, 8], np.float32), rgb)
full = Image.fromarray(np.dstack([col, al * 255]).astype(np.uint8), "RGBA")
def save(i, p, colours=256): i.quantize(colours, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.FLOYDSTEINBERG).save(p, optimize=True); print(p.relative_to(R), i.size, p.stat().st_size // 1024, "KB")
box = full.getbbox(); s = max(box[2] - box[0], box[3] - box[1]) + 12; cx, cy = (box[0] + box[2]) // 2, (box[1] + box[3]) // 2; sq = Image.new("RGBA", (s, s), (0, 0, 0, 0)); sq.paste(full, (s // 2 - cx, s // 2 - cy))
black = Image.new("RGB", full.size, (0, 0, 0)); black.paste(full, (0, 0), full)
sq.resize((512, 512), Image.LANCZOS).quantize(256, method=Image.Quantize.FASTOCTREE).save(L / "mazindi_512.png", optimize=True); sq.resize((1280, 1280), Image.LANCZOS).quantize(256, method=Image.Quantize.FASTOCTREE).save(L / "mazindi_1280.png", optimize=True)
wide = Image.new("RGB", (1280, 640), (12, 7, 11)); w = sq.resize((620, 620), Image.LANCZOS); wide.paste(w, (330, 10), w); wide.save(L / "mazindi_wide_1280x640.jpg", quality=88, optimize=True)
save(sq.resize((640, 640), Image.LANCZOS), R / "game/assets/logo.png")
# the icon: whole shield when big, only the gold M on ink when small
def small(n):
    M = Image.fromarray(im[..., ::-1]).crop((474, 26, 782, 226)); W = 512; bg = Image.new("RGBA", (W, W), (0, 0, 0, 0)); mk = Image.new("L", (W * 2, W * 2), 0)
    from PIL import ImageDraw
    d = ImageDraw.Draw(mk); d.polygon([(40, 60), (984, 60), (984, 640), (512, 1000), (40, 640)], fill=255); mk = mk.resize((W, W), Image.LANCZOS); g = Image.new("RGBA", (W, W), (226, 150, 34, 255)); bg.paste(g, (0, 0), mk)
    mk2 = mk.resize((W - 44, W - 44), Image.LANCZOS); bg.paste(Image.new("RGBA", mk2.size, (24, 12, 20, 255)), (22, 20), mk2)
    lb, _ = ndimage.label(np.asarray(M).max(2) > 70); keep = ndimage.binary_fill_holes(lb == np.bincount(lb[150:195, 25:80].ravel())[1:].argmax() + 1)
    return bg, M, keep
def icon(n):
    if n >= 128: return sq.resize((n, n), Image.LANCZOS)
    bg, M, keep = small(n); al = np.asarray(Image.fromarray((keep * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8))); M = Image.fromarray(np.dstack([np.asarray(M), al])).crop((10, 18, 268, 200)).resize((410, 292), Image.LANCZOS); bg.alpha_composite(M, (51, 74)); return bg.resize((n, n), Image.LANCZOS).filter(ImageFilter.UnsharpMask(0.6, 60, 0))
sizes = [256, 128, 64, 48, 32, 24, 16]; ic = [icon(n) for n in sizes]; ic[0].save(R / "game/assets/icon.ico", sizes=[(n, n) for n in sizes], append_images=ic[1:]); print("icon.ico", (R / "game/assets/icon.ico").stat().st_size // 1024, "KB")
icon(256).quantize(256, method=Image.Quantize.FASTOCTREE).save(R / "game/assets/icon.png", optimize=True); icon(256).save(L / "icon.png", optimize=True)
