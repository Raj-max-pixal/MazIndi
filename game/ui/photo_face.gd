class_name PhotoFace
## The player's own face from a photo: finds the eyes, the mouth, the nose and the outline, measures them, and says which sliders of the salon come nearest.
## Everything happens in this program on this computer. The picture is only read; a small copy is kept under user:// when the player asks for it, and one button deletes it.
const COPY := "user://my_face.png"
const E := Vector2(44, 62)            # where the left eye of the picture is put; the right one stands 40 points beside it
const D := 40.0
const W := 128
const H := 184
## What is measured, all in distances between the eyes.
const M := ["face at the eyes", "face at the mouth", "jaw", "eyes to chin", "eyes to nose", "eyes to mouth", "nose", "mouth", "lips", "eye width", "eye opening", "brow", "hairline"]
const WHY := {"file": "This file is not a picture I can read.", "small": "The face is too small in this picture. Come nearer.", "none": "I cannot find a face in this picture. Look straight at the camera, in good light, without dark glasses.", "side": "The face looks to the side. Look straight at the camera.", "dark": "The picture is too dark. Try again in daylight.", "bright": "The picture is too bright to see the skin.", "shade": "One half of the face lies in the dark. Turn towards the light."}

# --- reading the file -----------------------------------------------------------------------------------------
static func read(path: String) -> Image:
	var f := FileAccess.open(path, FileAccess.READ); if f == null or f.get_length() < 100 or f.get_length() > 60000000: return null
	var b := f.get_buffer(f.get_length()); f.close(); var im := Image.new(); var e := ERR_FILE_UNRECOGNIZED
	if b[0] == 0xFF and b[1] == 0xD8: e = im.load_jpg_from_buffer(b)
	elif b[0] == 0x89 and b[1] == 0x50: e = im.load_png_from_buffer(b)
	elif b[0] == 0x52 and b[1] == 0x49: e = im.load_webp_from_buffer(b)
	elif b[0] == 0x42 and b[1] == 0x4D: e = im.load_bmp_from_buffer(b)
	if e != OK or im.is_empty(): return null
	if im.is_compressed(): im.decompress()
	match turned(b):      # a phone writes down how it was held
		3: im.rotate_180()
		6: im.rotate_90(CLOCKWISE)
		8: im.rotate_90(COUNTERCLOCKWISE)
	return im
## The way the phone was held, from the notes in a JPG: 1 upright, 3, 6, 8 turned.
static func turned(b: PackedByteArray) -> int:
	if b.size() < 40 or b[0] != 0xFF or b[1] != 0xD8: return 1
	var i := 2
	while i + 12 < b.size() and b[i] == 0xFF and b[i + 1] != 0xDA:
		var n := b[i + 2] * 256 + b[i + 3]
		if b[i + 1] == 0xE1 and b[i + 4] == 0x45 and b[i + 5] == 0x78:
			var t := i + 10; if t + 8 >= b.size(): return 1
			var le := b[t] == 0x49; var at: int = t + _u16(b, t + (4 if le else 6), le); var c := _u16(b, at, le)
			for k in mini(c, 64): if _u16(b, at + 2 + k * 12, le) == 0x0112: return _u16(b, at + 10 + k * 12, le)
			return 1
		i += 2 + maxi(n, 2)
	return 1
static func _u16(b: PackedByteArray, o: int, le: bool) -> int: return 0 if o + 1 >= b.size() else (b[o] + b[o + 1] * 256 if le else b[o] * 256 + b[o + 1])
static func shrink(im: Image, most: int) -> Image:
	var o: Image = im.duplicate(); o.convert(Image.FORMAT_RGB8); var m := maxi(o.get_width(), o.get_height()); if m > most * 2: o.generate_mipmaps()
	if m > most: o.resize(maxi(8, o.get_width() * most / m), maxi(8, o.get_height() * most / m), Image.INTERPOLATE_TRILINEAR if m > most * 2 else Image.INTERPOLATE_BILINEAR)
	o.clear_mipmaps(); return o

# --- finding the eyes ------------------------------------------------------------------------------------------
## Looks everywhere, in every size, for two dark places side by side with brighter skin round them. Gives [left eye, right eye, how sure] in points of the picture.
static func eyes(im: Image) -> Array:
	var w := im.get_width(); var h := im.get_height(); var px := im.get_data(); var S := PackedFloat32Array(); S.resize((w + 1) * (h + 1)); var Q := S.duplicate(); var L := PackedFloat32Array(); L.resize(w * h)
	for y in h:      # sums, so that the middle brightness of any box costs four numbers
		var a := 0.0; var c := 0.0
		for x in w:
			var i := (y * w + x) * 3; var r := px[i]; var g := px[i + 1]; var b := px[i + 2]; var l := (r * 0.3 + g * 0.59 + b * 0.11) / 255.0; L[y * w + x] = l; a += l; c += 1.0 if r > g and g >= b * 0.92 and r - b > 12 and r > 40 else 0.0
			S[(y + 1) * (w + 1) + x + 1] = S[y * (w + 1) + x + 1] + a; Q[(y + 1) * (w + 1) + x + 1] = Q[y * (w + 1) + x + 1] + c
	var W1 := w + 1; var best := []; var top := 0.0; var d := maxf(12.0, minf(w, h) * 0.055)
	while d < minf(w, h) * 0.52:
		var st := maxi(1, int(d / 9.0)); var n := 1.0 / (d * d)
		var e0 := int(d * 0.24); var e1 := int(d * 0.09); var hy := int(d * 0.62); var x := int(d * 0.95)
		while x < w - int(d * 0.95):
			var y := int(d * 0.75)
			while y < h - int(d * 1.55):
				# skin colour on both cheeks first: this throws most places out at once
				var c0 := y + int(d * 0.42); var c1 := y + int(d * 0.72); var l0 := x - int(d * 0.66); var l1 := x - int(d * 0.30); var r0 := x + int(d * 0.30); var r1 := x + int(d * 0.66); var ca := float((l1 - l0) * (c1 - c0))
				if (Q[c1 * W1 + l1] - Q[c0 * W1 + l1] - Q[c1 * W1 + l0] + Q[c0 * W1 + l0]) > ca * 0.6 and (Q[c1 * W1 + r1] - Q[c0 * W1 + r1] - Q[c1 * W1 + r0] + Q[c0 * W1 + r0]) > ca * 0.6:
					var cl := (S[c1 * W1 + l1] - S[c0 * W1 + l1] - S[c1 * W1 + l0] + S[c0 * W1 + l0]) / ca; var cr := (S[c1 * W1 + r1] - S[c0 * W1 + r1] - S[c1 * W1 + r0] + S[c0 * W1 + r0]) / ca
					var y0 := y - e1; var y1 := y + e1 + 1; var hx := int(d * 0.5); var ea := float((2 * e0) * (y1 - y0)); var a0 := x - hx - e0; var a1 := x - hx + e0; var b0 := x + hx - e0; var b1 := x + hx + e0
					var el := (S[y1 * W1 + a1] - S[y0 * W1 + a1] - S[y1 * W1 + a0] + S[y0 * W1 + a0]) / ea; var er := (S[y1 * W1 + b1] - S[y0 * W1 + b1] - S[y1 * W1 + b0] + S[y0 * W1 + b0]) / ea
					var m := maxf(0.06, (cl + cr) * 0.5); var u := minf(cl - el, cr - er) / m
					if u > 0.10:
						var g0 := x - int(d * 0.13); var g1 := x + int(d * 0.13) + 1; var ga := float((g1 - g0) * (y1 - y0)); var br := (S[y1 * W1 + g1] - S[y0 * W1 + g1] - S[y1 * W1 + g0] + S[y0 * W1 + g0]) / ga
						var f0 := maxi(0, y - int(d * 0.78)); var f1 := y - int(d * 0.52) + 1; var h0 := x - int(d * 0.3); var h1 := x + int(d * 0.3); var fo := (S[f1 * W1 + h1] - S[f0 * W1 + h1] - S[f1 * W1 + h0] + S[f0 * W1 + h0]) / float((f1 - f0) * (h1 - h0))
						var gap := (br - maxf(el, er)) / m
						if gap > 0.08:
							var mo := 9.0; var q0 := x - int(d * 0.30); var q1 := x + int(d * 0.30); var mh := maxi(1, int(d * 0.10))      # the mouth: the darkest band one eye distance below
							for k in 5: var v0 := y + int(d * (0.88 + 0.12 * k)); var v1 := v0 + mh; mo = minf(mo, (S[v1 * W1 + q1] - S[v0 * W1 + q1] - S[v1 * W1 + q0] + S[v0 * W1 + q0]) / float((q1 - q0) * mh))
							var s := minf(u, 0.5) + 0.7 * minf(gap, 0.5) + 0.5 * clampf((m - mo) / m, -0.2, 0.4) + 0.35 * clampf((fo - (el + er) * 0.5) / m, -0.3, 0.5) - 0.6 * absf(cl - cr) / m - 0.8 * absf(el - er) / m + 0.10 * d / minf(w, h)
							if s > top: top = s; best = [Vector2(x - d * 0.5, y), Vector2(x + d * 0.5, y), s, d]
				y += st
			x += st
		d *= 1.17
	if best.is_empty(): return []
	d = best[3]; var o := []      # each eye by itself: the middle of what is darkest there
	for k in 2:
		var p: Vector2 = best[k]
		for turn in 3:
			var sum := 0.0; var c := Vector2.ZERO; var lo := 9.0; var hi := 0.0; var R := int(d * (0.30 - 0.05 * turn)); var V := int(d * (0.22 - 0.04 * turn))
			for y in range(maxi(0, int(p.y) - V), mini(h, int(p.y) + V + 1)): for x in range(maxi(0, int(p.x) - R), mini(w, int(p.x) + R + 1)): var l := L[y * w + x]; lo = minf(lo, l); hi = maxf(hi, l)
			for y in range(maxi(0, int(p.y) - V), mini(h, int(p.y) + V + 1)): for x in range(maxi(0, int(p.x) - R), mini(w, int(p.x) + R + 1)): var g := maxf(0.0, 0.45 - (L[y * w + x] - lo) / maxf(0.02, hi - lo)); sum += g; c += Vector2(x, y) * g
			if sum > 0: p = c / sum
		o.append(p)
	return [o[0], o[1], top]

# --- measuring -------------------------------------------------------------------------------------------------
## The face turned upright and brought to one size, both eyes always at the same place.
static func upright(im: Image, a: Vector2, b: Vector2) -> Image:
	var o := Image.create_empty(W, H, false, Image.FORMAT_RGB8); var u := (b - a) / D; var v := Vector2(-u.y, u.x); var k := u.length(); var src := im; var f := 1.0
	if k > 1.6: src = im.duplicate(); src.resize(maxi(4, int(im.get_width() / k)), maxi(4, int(im.get_height() / k)), Image.INTERPOLATE_LANCZOS); f = src.get_width() / float(im.get_width())
	var w := src.get_width(); var h := src.get_height(); var px := src.get_data(); var q := PackedByteArray(); q.resize(W * H * 3)
	for y in H: for x in W:
		var p := (a + u * (x - E.x) + v * (y - E.y)) * f; var x0 := clampi(int(p.x), 0, w - 2); var y0 := clampi(int(p.y), 0, h - 2); var s := clampf(p.x - x0, 0, 1); var t := clampf(p.y - y0, 0, 1); var i := (y0 * w + x0) * 3; var j := i + w * 3
		for c in 3: q[(y * W + x) * 3 + c] = int(lerpf(lerpf(px[i + c], px[i + 3 + c], s), lerpf(px[j + c], px[j + 3 + c], s), t))
	o.set_data(W, H, false, Image.FORMAT_RGB8, q); return o
static func _mid(a: Array) -> float: a.sort(); return a[a.size() / 2] if a.size() > 0 else 0.0
static func _area(px: PackedByteArray, x0: int, y0: int, x1: int, y1: int) -> Color:      # the middle colour of a box
	var r := []; var g := []; var b := []; for y in range(maxi(0, y0), mini(H, y1)): for x in range(maxi(0, x0), mini(W, x1)): var i := (y * W + x) * 3; r.append(px[i]); g.append(px[i + 1]); b.append(px[i + 2])
	return Color(_mid(r) / 255.0, _mid(g) / 255.0, _mid(b) / 255.0)
static func lum(c: Color) -> float: return c.r * 0.3 + c.g * 0.59 + c.b * 0.11
## Where the picture changes most on the way from one place outwards, with a small liking for the expected place.
static func _edge(L: PackedFloat32Array, from: Vector2, to: Vector2, side: Vector2, want: float, wide := 3) -> float:
	var n := int(from.distance_to(to)); var best := 0.0; var at := want
	for i in range(2, n - 2):
		var a := 0.0; var b := 0.0
		for k in range(-wide, wide + 1):
			var p := from.lerp(to, float(i - 2) / n) + side * k; var q := from.lerp(to, float(i + 2) / n) + side * k; a += L[clampi(int(p.y), 0, H - 1) * W + clampi(int(p.x), 0, W - 1)]; b += L[clampi(int(q.y), 0, H - 1) * W + clampi(int(q.x), 0, W - 1)]
		var t := float(i) / n; var s := absf(a - b) * (1.0 - 0.55 * absf(t - want)); if s > best: best = s; at = t
	return at
## Everything about one face: {ok, why, m = the measures, skin, hair, bald, beard}.
static func measure(im: Image, a: Vector2, b: Vector2, pts := {}) -> Dictionary:
	var up := upright(im, a, b); var px := up.get_data(); var L := PackedFloat32Array(); L.resize(W * H); var C := PackedFloat32Array(); C.resize(W * H); var cx := E.x + D / 2; var ey := E.y
	for i in W * H: var r := px[i * 3]; var g := px[i * 3 + 1]; var bl := px[i * 3 + 2]; L[i] = (r * 0.3 + g * 0.59 + bl * 0.11) / 255.0; C[i] = float(r) / maxf(1.0, r + g + bl)
	var ca := _area(px, int(cx - 0.62 * D), int(ey + 0.42 * D), int(cx - 0.30 * D), int(ey + 0.72 * D)); var cb := _area(px, int(cx + 0.30 * D), int(ey + 0.42 * D), int(cx + 0.62 * D), int(ey + 0.72 * D)); var skin := ca.lerp(cb, 0.5); var sl := lum(skin)
	if sl < 0.09: return {"ok": false, "why": "dark"}
	if sl > 0.97: return {"ok": false, "why": "bright"}
	if absf(lum(ca) - lum(cb)) > sl * 0.62: return {"ok": false, "why": "shade"}
	# edges are looked for in brightness and colour together
	var X := PackedFloat32Array(); X.resize(W * H); for i in W * H: X[i] = L[i] / sl + 2.2 * C[i]
	var row := func(y: float, lo: float, hi: float, want: float) -> Array: return [-1.0, 1.0].map(func(s): return lerpf(lo, hi, _edge(X, Vector2(cx + s * lo * D, y), Vector2(cx + s * hi * D, y), Vector2(0, 1), want)))
	var dark := func(y0: float, y1: float, half: float) -> float:      # the darkest line in this part of the face
		var bv := 9.0; var by := y0
		for y in range(int(ey + y0 * D), int(ey + y1 * D)):
			var s := 0.0; for x in range(int(cx - half * D), int(cx + half * D)): s += L[y * W + x]
			s /= 2.0 * half * D; s += 0.10 * absf((y - ey) / D - (y0 + y1) / 2) / (y1 - y0); if s < bv: bv = s; by = (y - ey) / D
		return by
	var m := []; m.resize(M.size())
	var nose: float = dark.call(0.55, 0.92, 0.18); var mouth: float = dark.call(nose + 0.22, nose + 0.72, 0.26)
	var r0: Array = row.call(ey + 0.18 * D, 0.72, 1.45, 0.42); var r1: Array = row.call(ey + mouth * D, 0.55, 1.4, 0.45); var r2: Array = row.call(ey + (mouth + 0.32) * D, 0.4, 1.25, 0.42); m[0] = r0[0] + r0[1]; m[1] = r1[0] + r1[1]; m[2] = r2[0] + r2[1]
	m[3] = lerpf(mouth + 0.32, mouth + 1.05, _edge(X, Vector2(cx, ey + (mouth + 0.32) * D), Vector2(cx, ey + (mouth + 1.05) * D), Vector2(1, 0), 0.42, 7)); m[4] = nose; m[5] = mouth
	var rn: Array = row.call(ey + (nose - 0.06) * D, 0.14, 0.52, 0.42); m[6] = rn[0] + rn[1]
	# the mouth line runs outwards as long as it is darker than the skin round it
	var ends := []
	for s in [-1.0, 1.0]:
		var miss := 0; var x := 0.0; var k := 4
		while k < int(0.75 * D) and miss < 4:
			var lo := 9.0; var ro := 0.0; for y in range(-4, 5): lo = minf(lo, L[clampi(int(ey + mouth * D) + y, 0, H - 1) * W + int(cx + s * k)])
			for y in [-9, 9]: ro += 0.5 * L[clampi(int(ey + mouth * D) + y, 0, H - 1) * W + int(cx + s * k)]
			if lo < ro * 0.88: x = k; miss = 0
			else: miss += 1
			k += 1
		ends.append(x / D)
	m[7] = ends[0] + ends[1]
	var red := 0; var cs := skin.r / (skin.r + skin.g + skin.b)
	for y in range(int(ey + (mouth - 0.26) * D), int(ey + (mouth + 0.32) * D)):
		var s := 0.0; for x in range(-6, 7): s += C[clampi(y, 0, H - 1) * W + int(cx) + x]
		red += int(s / 13.0 > cs + 0.012)
	m[8] = red / D
	var ew := 0.0; var eh := 0.0; var bw := 0.0      # how far the dark of the eye goes to the side, how high it is, and where the brow lies
	for q in [E.x, E.x + D]:
		var lo := 9.0; for y in range(-5, 6): for x in range(-12, 13): lo = minf(lo, L[(int(ey) + y) * W + int(q) + x])
		var cut := lerpf(lo, sl, 0.55); var xs := 0; var ys := 0
		for x in range(-19, 20):
			var v := 9.0; for y in range(-4, 5): v = minf(v, L[(int(ey) + y) * W + clampi(int(q) + x, 0, W - 1)])
			xs += int(v < cut)
		for y in range(-9, 10):
			var v := 0.0; for x in range(-4, 5): v += L[(int(ey) + y) * W + int(q) + x] / 9.0
			ys += int(v < cut)
		ew += xs / D / 2; eh += ys / D / 2; var bv := 9.0; var by := 0.4
		for y in range(int(0.24 * D), int(0.72 * D)):
			var v := 0.0; for x in range(-9, 10): v += L[(int(ey) - y) * W + int(q) + x]
			if v < bv: bv = v; by = y / D
		bw += by / 2
	m[9] = ew; m[10] = eh; m[11] = bw
	# up from the forehead to the first hair
	var hl := 1.5; var bald := true; var fore := lum(_area(px, int(cx - 8), int(ey - 0.62 * D), int(cx + 8), int(ey - 0.42 * D)))
	for y in range(int(0.55 * D), int(1.5 * D)):
		var s := 0.0; for x in range(-5, 6): s += L[clampi(int(ey) - y, 0, H - 1) * W + int(cx) + x] / 11.0
		if s < fore * 0.58: hl = y / D; bald = false; break
	m[12] = hl
	var hc := _area(px, int(cx - 14), int(ey - (hl + 0.24) * D), int(cx + 14), int(ey - (hl + 0.06) * D)) if not bald else Color.BLACK
	if pts.size() > 0: _points(m, pts, a, b)
	# half of a face seen from the side is much narrower than the other
	var lean: float = absf(r0[0] - r0[1]) / maxf(0.1, m[0]) if pts.is_empty() else absf(float(pts.get("lean", 0.0)))
	if lean > 0.30: return {"ok": false, "why": "side"}
	# a beard: how dark the places are where it grows, against the cheeks
	var y1 := int(ey + (mouth - 0.24) * D); var lip := lum(_area(px, int(cx - 9), y1 - 2, int(cx + 9), y1 + 3)) / sl; var chin := lum(_area(px, int(cx - 8), int(ey + (mouth + 0.42) * D), int(cx + 8), int(ey + (mouth + 0.56) * D))) / sl; var jaw := 0.0
	for s in [-1.0, 1.0]: jaw += 0.5 * lum(_area(px, int(cx + s * 0.66 * D) - 4, int(ey + mouth * D), int(cx + s * 0.66 * D) + 4, int(ey + (mouth + 0.22) * D))) / sl
	return {"ok": true, "m": m, "skin": skin, "hair": hc, "bald": bald, "lip": lip, "chin": chin, "jaw": jaw, "face": up}
## With the points of the webcam add-on the same measures come from its points.
static func _points(m: Array, p: Dictionary, a: Vector2, b: Vector2) -> void:
	var d := a.distance_to(b); var u := (b - a) / d; var v := Vector2(-u.y, u.x); var c := (a + b) / 2
	var g := func(k: String) -> Vector2: return Vector2(p[k][0], p[k][1])
	var dn := func(k: String) -> float: return (g.call(k) - c).dot(v) / d
	var len_ := func(i: String, j: String) -> float: return absf((g.call(i) - g.call(j)).dot(u)) / d
	m[0] = len_.call("side_l", "side_r"); m[1] = len_.call("low_l", "low_r"); m[2] = len_.call("jaw_l", "jaw_r"); m[3] = dn.call("chin"); m[4] = dn.call("nose_b"); m[5] = (dn.call("lip_ti") + dn.call("lip_bi")) / 2; m[6] = len_.call("nose_l", "nose_r"); m[7] = len_.call("mouth_l", "mouth_r"); m[8] = dn.call("lip_b") - dn.call("lip_t") - maxf(0.0, dn.call("lip_bi") - dn.call("lip_ti"))
	m[9] = (len_.call("eye_lo", "eye_li") + len_.call("eye_ri", "eye_ro")) / 2; m[10] = (dn.call("lid_lb") - dn.call("lid_lt") + dn.call("lid_rb") - dn.call("lid_rt")) / 2; m[11] = -(dn.call("brow_l") + dn.call("brow_r")) / 2; m[12] = -dn.call("top")
	p["lean"] = (absf((g.call("side_l") - c).dot(u)) - absf((g.call("side_r") - c).dot(u))) / d / m[0]

# --- from the measures to the sliders --------------------------------------------------------------------------
## Learned from heads of this game with known sliders (tests/lf_photo.gd, part fit): for each slider a start value and one number for each measure. [from the picture alone, with the points of the add-on]
const MIDDLE := [[], []]
const REACH := [[], []]
const FIT := [{}, {}]
static func sliders(m: Array, how: int) -> Dictionary:
	var o := {}; if MIDDLE[how].is_empty(): return o
	for k in FIT[how]:
		var f: Array = FIT[how][k]; var s: float = f[0]
		for i in m.size(): s += f[i + 1] * clampf((float(m[i]) - MIDDLE[how][i]) / REACH[how][i], -2.2, 2.2)
		o[k] = clampf(s, -1.0, 1.0)
	return o
static func tone(c: Color) -> int:      # the skin of the game that is as light as the skin in the picture
	var at := inverse_lerp(0.33, 0.70, lum(c)); var L := People.TONES.map(func(q): return lum(q * Color(0.86, 0.68, 0.55))); var lo: float = L.min(); var hi: float = L.max(); var best := 0; for i in L.size(): if absf(inverse_lerp(lo, hi, L[i]) - at) < absf(inverse_lerp(lo, hi, L[best]) - at): best = i
	return best
static func hair(c: Color, bald: bool) -> String:
	if bald: return ""
	var l := lum(c); var hi := maxf(c.r, maxf(c.g, c.b)); var sat := (hi - minf(c.r, minf(c.g, c.b))) / maxf(0.01, hi)
	if l < 0.20: return "hair_black"
	if sat < 0.16: return "hair_grey"
	if l > 0.46: return "hair_blond"
	return "hair_red" if c.r > c.g * 1.75 else "hair_brown"
static func beard(q: Dictionary) -> String:
	if q.lip < 0.66 and q.chin < 0.66: return "short" if q.jaw < 0.72 else "goatee"
	if q.lip < 0.66: return "moustache"
	return "stubble" if q.lip < 0.86 and q.chin < 0.86 and q.jaw < 0.88 else ""

# --- all of it, beside the game ---------------------------------------------------------------------------------
## Looks at one picture. {ok, why} or {ok, face (for Salon.put), hair, beard, pic, how, ms}. Slow: call it in a thread.
static func look(path: String, helper := true) -> Dictionary:
	var t0 := Time.get_ticks_msec(); var big := read(path); if big == null: return {"ok": false, "why": "file"}
	if mini(big.get_width(), big.get_height()) < 60: return {"ok": false, "why": "small"}
	var im := shrink(big, 320); var a := Vector2.ZERO; var b := Vector2.ZERO; var P := {}; if helper: P = ask(path)
	var how := 0
	if P.get("ok", false):
		how = 1; var g := func(k: String) -> Vector2: return Vector2(P.p[k][0], P.p[k][1])
		a = (g.call("eye_lo") + g.call("eye_li")) / 2; b = (g.call("eye_ri") + g.call("eye_ro")) / 2
	else:
		if P.get("why", "") == "none": return {"ok": false, "why": "none"}
		var e := eyes(im); if e.is_empty() or e[2] < 0.62: return {"ok": false, "why": "none", "sure": e[2] if e else 0.0}
		var f := big.get_width() / float(im.get_width()); a = e[0] * f; b = e[1] * f; P = {"sure": e[2]}
	if a.distance_to(b) < 24: return {"ok": false, "why": "small"}
	big.convert(Image.FORMAT_RGB8); var q := measure(big, a, b, P.p if how == 1 else {}); if not q.ok: return q
	var o := sliders(q.m, how); o["tone"] = tone(q.skin); return {"ok": true, "face": o, "hair": hair(q.hair, q.bald), "beard": beard(q), "pic": q.face, "how": how, "m": q.m, "q": [q.skin, q.hair, q.lip, q.chin, q.jaw], "sure": P.get("sure", 1.0), "eyes": [a, b], "ms": Time.get_ticks_msec() - t0}
## The webcam add-on knows 478 points of a face. It reads the same file on this computer and only answers with numbers.
static func ask(path: String) -> Dictionary:
	var t := BodySync.tool(); if t.is_empty() or not FileAccess.file_exists(String(t[1]).path_join("tracking/photo.py")): return {}
	var p := OS.execute_with_pipe(t[0], ["-I", String(t[1]).path_join("main.py"), "--photo", ProjectSettings.globalize_path(path)], false); if p.is_empty(): return {}
	var s := ""; var end := Time.get_ticks_msec() + 25000; var io: FileAccess = p.stdio; var r := {}
	while Time.get_ticks_msec() < end:
		var b := io.get_buffer(8192); s += b.get_string_from_utf8(); var i := s.find("FACE {")
		if i >= 0 and s.find("\n", i) > 0: var j = JSON.parse_string(s.substr(i + 5, s.find("\n", i) - i - 5)); r = j if j is Dictionary else {}; break
		if b.is_empty():
			if not OS.is_process_running(p.pid): break
			OS.delay_msec(20)
	if OS.is_process_running(p.pid): OS.kill(p.pid)
	return r
static func kept() -> bool: return FileAccess.file_exists(COPY)
static func keep(pic: Image) -> void: if pic: pic.save_png(COPY)
static func wipe() -> void: if kept(): DirAccess.remove_absolute(ProjectSettings.globalize_path(COPY))
