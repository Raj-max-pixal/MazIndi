"""Mends the baked pictures of clothes: places the baking left black (inside a sleeve, along the seams) get the colour of the cloth next to them,
and the hard grey patches beside them become soft shadow. Pictures that are not plain baked cloth are left alone.
usage: python mend_cloth.py DIR   (needs pillow, numpy, scipy)"""
import glob, sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd
for f in sorted(sum([glob.glob(f"{sys.argv[1]}/*_{k}.jpg") for k in ("top", "bottom", "accent")], [])):
    a = np.asarray(Image.open(f).convert("RGB")).astype(np.float32); l = a.max(2); ok = l >= 60
    if ok.mean() > 0.9 or not 215 < np.median(l[ok]) < 240 or np.percentile(l[ok], 5) < 150: continue
    good = nd.binary_erosion(ok, iterations=3)      # the edge itself is mixed with black
    i = nd.distance_transform_edt(~good, return_distances=False, return_indices=True); b = a[i[0], i[1]]
    low = 190.0; b = np.where(b < low, low - (low - b) * 0.4, b); s = np.stack([nd.gaussian_filter(b[..., c], 3) for c in range(3)], 2); soft = nd.gaussian_filter((l < 185).astype(np.float32), 2)[..., None].clip(0, 1)
    out = b * (1 - soft) + s * soft; Image.fromarray(out.clip(0, 255).astype(np.uint8)).save(f, quality=92, subsampling=0); print("mended", f.split("/")[-1])
