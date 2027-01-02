class_name LandmarksMore
## More famous places, built from code: a golden temple in its tank, the great river bridge, the sun temple, hill forts, palaces, a cable bridge, clock towers.
## Places and sizes come from the open map; the ornament is our own.
const ROCK := Color(0.80, 0.63, 0.40)
static func bar(b: ChunkBuilder, m: String, p: Vector3, q: Vector3, r: float, c: Color) -> void: ShoreNets.bar(b.base, m, p, q, r, c)
## One straight steel member, cheap: four faces.
static func beam(b: ChunkBuilder, p: Vector3, q: Vector3, w: float, c: Color) -> void:
	var d := q - p; var L := d.length(); if L < 0.01: return
	var y := d / L; var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized(); var k: Transform3D = b.base.xf; b.base.xf = k * Transform3D(Basis(x, y, x.cross(y)), (p + q) / 2); b.base.box("metal", Vector3.ZERO, Vector3(w, L, w), c, "fblr"); b.base.xf = k
static func windows(b: ChunkBuilder, W: float, y: float, z: float, n: int, w: float, h: float, frame: Color, pointed := true) -> void:
	for i in n: Landmarks.arch(b, (i + 0.5) * W / n - W / 2, y, z, w, h, frame, Color(0.09, 0.08, 0.08), pointed)
## Four sides of a block, one after the other, each with +z outwards.
static func sides(b: ChunkBuilder, c: Vector3, w: float, d: float, f: Callable) -> void:
	var k: Transform3D = b.base.xf
	for e in 4: b.base.xf = k * Transform3D(Basis(Vector3.UP, e * PI / 2), c); b.detail.xf = b.base.xf; f.call(w if e % 2 == 0 else d, (d if e % 2 == 0 else w) / 2, e)
	b.base.xf = k; b.detail.xf = k
static func flag(b: ChunkBuilder, p: Vector3, h: float, s: float, col: Color) -> void:
	b.base.box("rail", p + Vector3(0, h / 2, 0), Vector3(0.12, h, 0.12), Color(0.8, 0.75, 0.5), "fblr"); b.detail.quad("wire", p + Vector3(0, h - s, 0), p + Vector3(s * 1.7, h - s * 0.5, 0), p + Vector3(0, h, 0), p + Vector3(0, h, 0), col)

static func townhall(b: ChunkBuilder, l: Dictionary) -> void: TownHall.build(b, l.get("ups", [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]))
static func oldterminus(b: ChunkBuilder, _l: Dictionary) -> void: OldTerminus.build(b)
static func golden(b: ChunkBuilder, l: Dictionary) -> void:      # marble below, gold above, in the middle of the water, with a marble way to the shore
	var W := Color(0.96, 0.95, 0.91); var G := Color(1.0, 0.78, 0.28); b.base.box("marble", Vector3(0, -1.4, 0), Vector3(27, 4.4, 27), W, "fblrt", true); b.solid(Vector3(0, -1.4, 0), Vector3(27, 4.4, 27))
	var way: float = l.get("way", 62.0); b.base.box("marble", Vector3(0, -1.4, 13.5 + way / 2), Vector3(6.4, 4.3, way), W, "fblrt"); b.solid(Vector3(0, -1.4, 13.5 + way / 2), Vector3(6.4, 4.3, way))
	for s in [-1, 1]:
		b.base.box("marble", Vector3(s * 3.0, 1.25, 13.5 + way / 2), Vector3(0.18, 0.9, way), W.darkened(0.06), "lrt"); for i in int(way / 6.0): var z := 16.0 + i * 6.0; b.base.box("gold", Vector3(s * 3.0, 2.3, z), Vector3(0.12, 3.0, 0.12), G, "fblr"); b.base.box("lampw", Vector3(s * 3.0, 3.9, z), Vector3(0.36, 0.42, 0.36), Color(1, 0.9, 0.7), "fblrt")
		for e in 2: b.base.box("marble", Vector3(s * 13.2 if e == 0 else 0.0, 1.25, 0.0 if e == 0 else -13.2), Vector3(0.18 if e == 0 else 26.4, 0.9, 26.4 if e == 0 else 0.18), W.darkened(0.06), "fblrt")
	b.solid(Vector3(0, 7, 0), Vector3(16, 14, 16)); b.base.box("marble", Vector3(0, 3.4, 0), Vector3(16, 5.2, 16), W, "fblr", true); b.base.box("gold", Vector3(0, 9.4, 0), Vector3(16, 6.8, 16), G, "fblrt")
	sides(b, Vector3.ZERO, 16, 16, func(w: float, o: float, _e: int) -> void:
		Landmarks.arch(b, 0, 0.8, o + 0.04, 3.0, 4.4, G, Color(0.30, 0.18, 0.06)); for s in [-1, 1]: Landmarks.arch(b, s * 5.0, 1.6, o + 0.04, 1.7, 3.0, G, Color(0.16, 0.12, 0.08))
		b.base.box("gold", Vector3(0, 6.1, o + 0.5), Vector3(w + 2.0, 0.30, 1.2), G, "fblrtd"); b.base.box("gold", Vector3(0, 12.9, o + 0.35), Vector3(w + 1.4, 0.34, 0.9), G, "fblrtd"); b.base.box("gold", Vector3(0, 13.7, o - 0.1), Vector3(w, 0.9, 0.3), G.darkened(0.08), "fbt")
		for i in 7: var x := (i - 3) * 2.15; b.base.lathe("gold", Vector3(x, 6.6, o + 0.10), [Vector2(0.9, 0), Vector2(0.9, 2.6), Vector2(1.05, 2.8), Vector2(0.9, 3.6), Vector2(0.4, 4.3), Vector2(0, 4.6)], 8, G.lightened(0.05)) if i % 3 == 0 else Landmarks.arch(b, x, 7.0, o + 0.04, 1.2, 2.7, G.darkened(0.12), Color(0.20, 0.11, 0.04)))
	b.base.box("gold", Vector3(0, 15.0, 0), Vector3(8.6, 3.4, 8.6), G, "fblrt"); b.base.lathe("gold", Vector3(0, 16.7, 0), [Vector2(4.5, 0), Vector2(4.9, 0.9), Vector2(4.7, 2.2), Vector2(3.7, 3.6), Vector2(2.2, 4.5), Vector2(0.9, 5.0), Vector2(0.5, 5.4), Vector2(0.8, 5.9), Vector2(0.1, 6.6), Vector2(0.0, 8.2)], 24, G)
	for q in [[-1, -1], [1, -1], [-1, 1], [1, 1]]:
		var c := Vector3(q[0] * 7.0, 14.1, q[1] * 7.0); for i in 6: var a := TAU * i / 6; b.base.box("gold", c + Vector3(cos(a) * 1.05, 0.9, sin(a) * 1.05), Vector3(0.18, 1.8, 0.18), G, "fblr")
		b.base.lathe("gold", c + Vector3(0, 1.8, 0), [Vector2(1.7, 0), Vector2(1.3, 0.2), Vector2(1.45, 0.8), Vector2(1.05, 1.7), Vector2(0.2, 2.2), Vector2(0, 3.1)], 12, G)
	b.base.box("lampw", Vector3(0, 0.95, 8.3), Vector3(3.0, 0.04, 0.3), Color(1, 0.9, 0.7), "t")
	Landmarks.at(b, Vector3(0, 0, 13.5 + way + 5.0)); b.base.box("marble", Vector3(-5.6, 5.0, 0), Vector3(5.2, 10.0, 7), W, "fblrt", true); b.base.box("marble", Vector3(5.6, 5.0, 0), Vector3(5.2, 10.0, 7), W, "fblrt", true); b.base.box("marble", Vector3(0, 7.8, 0), Vector3(6.2, 4.4, 7), W, "fbtd")      # the gate house on the shore
	for s in [-1, 1]: b.solid(Vector3(s * 5.6, 5.0, 0), Vector3(5.2, 10.0, 7)); for z in [-3.55, 3.55]: var k: Transform3D = b.detail.xf; b.detail.xf = k * Transform3D(Basis(Vector3.UP, 0.0 if z > 0 else PI), Vector3(s * 5.6, 0, z)); Landmarks.arch(b, 0, 1.0, 0.03, 2.0, 3.4, G); Landmarks.arch(b, 0, 5.8, 0.03, 2.0, 2.8, G); b.detail.xf = k
	for s in [-1, 0, 1]: Landmarks.onion(b, Vector3(s * 5.6, 10.0, 0), 1.9, 3.0, W, 18)
	Landmarks.at(b, Vector3.ZERO)

static func howrah(b: ChunkBuilder, l: Dictionary) -> void:      # a cantilever bridge of riveted steel over the road that is already there
	var S := Color(0.50, 0.53, 0.56); var D: float = l.get("deck", 9.0); var A := 99.0; var half: float = l.get("long", 490.0) / 2.0; var T := 228.0; var w := 12.0
	var hi := func(x: float) -> float:      # the upper chord
		var u := absf(x); if u > A + 20: pass
		if u <= 86.0: return 17.0 + 3.0 * (1.0 - u / 86.0)
		if u <= 228.0: var t := (u - 86.0) / 142.0; return 17.0 + 47.0 * pow(t, 1.35)
		return lerpf(64.0, 9.0, pow(clampf((u - 228.0) / 99.0, 0.0, 1.0), 0.8))
	var k := 228.0 / (half - 30.0); var n := 42; var x0 := -half - 60.0; var st := (half + 60.0) * 2.0 / n
	for s in [-1, 1]:
		for i in n:
			var xa := x0 + i * st; var xb := xa + st; var ya: float = D + hi.call(xa * k); var yb: float = D + hi.call(xb * k); var a := Vector3(xa, ya, s * w); var c := Vector3(xb, yb, s * w); var fa := Vector3(xa, D - 1.0, s * w); var fc := Vector3(xb, D - 1.0, s * w)
			beam(b, a, c, 1.3, S); beam(b, fa, fc, 1.0, S.darkened(0.1)); beam(b, a, fa, 0.55, S); beam(b, a if i % 2 else fa, fc if i % 2 else c, 0.6, S.lightened(0.05))
			if ya - D > 26.0: var m := (a + fa) / 2; beam(b, m, (c + fc) / 2, 0.45, S); beam(b, m, c if i % 2 else fc, 0.35, S)
	for i in n + 1: var x := x0 + i * st; var y: float = D + hi.call(x * k); if y - D > 9.5: beam(b, Vector3(x, y, -w), Vector3(x, y, w), 0.6, S); if i < n: beam(b, Vector3(x, y, -w), Vector3(x + st, D + hi.call((x + st) * k), w), 0.3, S)
	for e in [-1, 1]: for s in [-1, 1]:
		var x: float = e * (half - 30.0); b.base.box("concrete", Vector3(x, D / 2 - 7.0, s * w), Vector3(9, D + 12.0, 6.5), Color(0.62, 0.58, 0.52), "fblrt"); b.solid(Vector3(x, D / 2 - 7.0, s * w), Vector3(9, D + 12.0, 6.5)); for q in [-1, 1]: beam(b, Vector3(x + q * 2.2, D - 1, s * w), Vector3(x + q * 0.8, D + 64.0, s * w), 1.5, S.darkened(0.06))
		b.base.box("beacon", Vector3(x, D + 65.5, s * w), Vector3(0.5, 0.5, 0.5), Color(1, 0.15, 0.1), "fblrt")

static func cable(b: ChunkBuilder, l: Dictionary) -> void:      # two pale pylons and a fan of cables that glow at night
	var half: float = l.get("long", 234.0) / 2.0; var D: float = l.get("deck", 12.0); var H := 57.0; var w: float = l.get("wide", 15.0); var W := Color(0.90, 0.91, 0.92)
	for e in [-1, 1]:
		var x: float = e * half
		for s in [-1, 1]:
			beam(b, Vector3(x, -14, s * (w + 1.0)), Vector3(x, D, s * (w + 2.0)), 4.0, W); beam(b, Vector3(x, D, s * (w + 2.0)), Vector3(x, D + H * 0.62, s * 3.2), 3.0, W); beam(b, Vector3(x, D + H * 0.62, s * 3.2), Vector3(x, D + H, s * 1.4), 2.4, W); b.solid(Vector3(x, D / 2 - 5, s * (w + 1.5)), Vector3(4, D + 20, 4))
			for i in 13:
				var t := (i + 1) / 13.5; var top := Vector3(x, D + H * (0.66 + 0.32 * t), s * 2.0)
				for g in [-1, 1]: var c := Color.from_hsv(fmod(0.55 + i * 0.03, 1.0), 0.5, 1.0); var f := Vector3(x + g * t * half * 0.95, D + 0.6, s * w); ShoreNets.bar(b.base, "metal", top, f, 0.11, Color(0.96, 0.96, 0.97)); if i % 2 == 0: b.detail.box("bulb", f + Vector3(0, 0.5, 0), Vector3(0.3, 0.3, 0.3), c, "fblrt")
		beam(b, Vector3(x, D + H * 0.62, -3.4), Vector3(x, D + H * 0.62, 3.4), 2.2, W); b.base.box("beacon", Vector3(x, D + H + 0.6, 0), Vector3(0.5, 0.5, 0.5), Color(1, 0.15, 0.1), "fblrt")

static func _rim(a: float, r: float, z: float) -> Vector3: return Vector3(cos(a) * r, sin(a) * r, z)
static func konark(b: ChunkBuilder, _l: Dictionary) -> void:      # a temple as the chariot of the sun: twelve pairs of wheels, a stepped pyramid roof, the great tower fallen
	var C := Color(0.66, 0.50, 0.38); b.base.box("carving", Vector3(0, 2.2, -8), Vector3(38, 4.4, 62), C, "fblrt", true); b.solid(Vector3(0, 2.2, -8), Vector3(38, 4.4, 62)); b.base.box("templecarve", Vector3(0, 4.5, -8), Vector3(39, 0.5, 63), C.lightened(0.1), "fblrtd"); b.base.box("concrete", Vector3(0, 0.25, -6), Vector3(52, 0.5, 78), C.darkened(0.1), "fblrt")
	b.base.box("carving", Vector3(0, 12.0, 4), Vector3(28, 15.2, 28), C.lightened(0.04), "fblr", true); b.solid(Vector3(0, 12.0, 4), Vector3(28, 15.2, 28))
	sides(b, Vector3(0, 0, 4), 28, 28, func(w: float, o: float, e: int) -> void:
		for s in [-1, 1]: for q in 3: b.base.box("templecarve", Vector3(s * (4.2 + q * 4.0), 11.6, o + 0.45 - q * 0.12), Vector3(2.3, 14.0, 0.9), C.lightened(0.08), "flrt")
		b.base.box("flat", Vector3(0, 8.4, o + 0.06), Vector3(4.2, 7.6, 0.1), Color(0.10, 0.08, 0.07) if e == 0 else C.darkened(0.35), "f"); for q in 4: b.base.box("templecarve", Vector3(0, 5.2 + q * 4.6, o + 0.2), Vector3(w + 1.0, 0.5, 1.4), C.lightened(0.1), "flrtd"))
	var y := 19.6
	for t in 3:
		var n: int = [6, 6, 5][t]; var w0: float = [31.0, 23.5, 16.0][t]
		for i in n: var w := w0 - i * 1.25; b.base.box("carving", Vector3(0, y + 0.40, 4), Vector3(w, 0.52, w), C.lightened(0.06 * (i % 2)), "fblrtd"); b.base.box("carving", Vector3(0, y + 0.02, 4), Vector3(w - 1.4, 0.5, w - 1.4), C.darkened(0.25), "fblr"); y += 0.82
		b.base.box("templecarve", Vector3(0, y + 0.9, 4), Vector3(w0 - 9.4, 1.9, w0 - 9.4), C.darkened(0.08), "fblr"); y += 1.8
	b.base.lathe("carving", Vector3(0, y, 4), [Vector2(3.2, 0), Vector2(3.0, 1.0), Vector2(5.0, 1.5), Vector2(5.6, 2.6), Vector2(4.8, 3.8), Vector2(2.4, 4.3), Vector2(2.2, 4.8), Vector2(0.6, 5.6), Vector2(0, 7.2)], 24, C.lightened(0.05))
	for i in 26: var r := RandomNumberGenerator.new(); r.seed = i; var a := r.randf() * TAU; var rr := 2.0 + r.randf() * 9.0; b.base.box("carving", Vector3(cos(a) * rr, 5.0 + maxf(0, 9.0 - rr) * r.randf() * 0.8, -25 + sin(a) * rr), Vector3(1.5 + r.randf() * 3, 1.2 + r.randf() * 2.4, 1.5 + r.randf() * 3), C.darkened(r.randf() * 0.2), "fblrt")
	for s in [-1, 1]: for i in 12:
		var k: Transform3D = b.base.xf; b.base.xf = k * Transform3D(Basis(Vector3.UP, s * PI / 2), Vector3(s * 19.05, 2.3, -35.0 + i * 4.9)); var F := C.lightened(0.16)
		for q in 24: var a0 := TAU * q / 24; var a1 := TAU * (q + 1) / 24; b.base.quad("templecarve", _rim(a0, 1.35, 0.42), _rim(a0, 1.72, 0.42), _rim(a1, 1.72, 0.42), _rim(a1, 1.35, 0.42), F); b.base.quad("carving", _rim(a0, 1.72, 0.42), _rim(a0, 1.72, 0.0), _rim(a1, 1.72, 0.0), _rim(a1, 1.72, 0.42), F.darkened(0.2))
		for q in 8: var a := TAU * q / 8; ShoreNets.bar(b.base, "carving", Vector3(cos(a), sin(a), 0) * 0.25 + Vector3(0, 0, 0.3), Vector3(cos(a), sin(a), 0) * 1.4 + Vector3(0, 0, 0.3), 0.10, F)
		b.base.box("carving", Vector3(0, 0, 0.35), Vector3(0.6, 0.6, 0.5), F, "ftlrd"); b.base.xf = k
	for i in 9: b.base.box("carving", Vector3(0, 4.15 - i * 0.48, 24.0 + i * 0.5), Vector3(9, 0.5, 0.6), C.lightened(0.05), "ftlr")
	var ramp := Transform3D(Basis(Vector3.RIGHT, 0.765), Vector3(0, 2.15, 25.4)); b.solids.append([ramp, Vector3(9, 0.3, 6.4)])

static func _h(b: ChunkBuilder, x: float, z: float) -> float: return b.H(x, z) - b.O.y
## A town or fort wall along its true line on the map, with round towers; where a street passes there is an opening between two towers.
static func fort(b: ChunkBuilder, l: Dictionary) -> void:
	var H: float = l.get("h", 9.0); var C := Color(l.c[0], l.c[1], l.c[2]) if l.has("c") else ROCK; var R: Array = l.ring; var thick: float = l.get("thick", 1.8); var every := 0.0; var was := false; var last := Vector3.INF
	for i in R.size() - 1:
		var p := Vector2(R[i][0], R[i][1]); var q := Vector2(R[i + 1][0], R[i + 1][1]); var L := p.distance_to(q); var n := maxi(1, ceili(L / 7.0))
		for j in n:
			var u := p.lerp(q, float(j) / n); var v := p.lerp(q, float(j + 1) / n); var m := (u + v) / 2; var hit: Array = b.P.nearest(Vector3(m.x + b.O.x, 0, m.y + b.O.z), 9, 1); var street: bool = hit[0] >= 0 and hit[2] < b.P.ewidth(hit[0]) / 2.0 + 2.4
			var y0 := minf(_h(b, u.x, u.y), _h(b, v.x, v.y)) - 1.2; var y1 := maxf(_h(b, u.x, u.y), _h(b, v.x, v.y)) + H; var c := Vector3(m.x, (y0 + y1) / 2, m.y); var d := (v - u) / maxf(0.01, u.distance_to(v)); every += u.distance_to(v)
			if not street:
				Landmarks.at(b, Vector3(c.x, 0, c.z), -atan2(d.y, d.x)); var s := Vector3(u.distance_to(v) + 0.5, y1 - y0, thick); b.base.box("sandstone", Vector3(0, c.y, 0), s, C, "fblrt", true); b.solid(Vector3(0, c.y, 0), s)
				for g in 4: b.detail.box("sandstone", Vector3((g - 1.5) * s.x / 4, y1 + 0.45, thick * 0.3), Vector3(s.x / 4 * 0.62, 0.9, 0.5), C.lightened(0.05), "fblrt"); b.detail.xf = b.base.xf
				Landmarks.at(b, Vector3.ZERO)
			if street != was or every > 30.0:
				every = 0.0; var e := Vector3(u.x, 0, u.y); if last == Vector3.INF or last.distance_to(e) > 7.5:
					var hh: Array = b.P.nearest(Vector3(u.x + b.O.x, 0, u.y + b.O.z), 9, 1); last = e
					if hh[0] < 0 or hh[2] > b.P.ewidth(hh[0]) / 2.0 + 3.4: var g0 := _h(b, u.x, u.y) - 1.5; b.base.lathe("sandstone", Vector3(u.x, g0, u.y), [Vector2(4.2, 0), Vector2(3.2, H + 3.4), Vector2(3.6, H + 3.6), Vector2(3.6, H + 4.8), Vector2(2.9, H + 4.8), Vector2(2.9, H + 4.0), Vector2(0, H + 4.0)], 14, C.lightened(0.04)); b.solid(Vector3(u.x, g0 + H / 2 + 2, u.y), Vector3(6.0, H + 4, 6.0))
			was = street
## A palace on a rock: blind sandstone walls below, rows of carved balconies and roof pavilions above.
static func rockpalace(b: ChunkBuilder, l: Dictionary) -> void:
	var C := Color(l.c[0], l.c[1], l.c[2]) if l.has("c") else ROCK; var w: float = l.get("w", 70.0); var d: float = l.get("d", 34.0); var h: float = l.get("h", 30.0); var base_ := -10.0
	for q in [[0.0, 0.0, 1.0, 1.0, 1.0], [-0.42, 0.24, 0.34, 0.7, 1.22], [0.40, 0.18, 0.30, 0.8, 0.84]]:
		var c := Vector3(q[0] * w, 0, q[1] * d); var ww: float = w * q[2]; var dd: float = d * q[3]; var hh: float = h * q[4]; var k: Transform3D = b.base.xf; b.base.xf = k.translated_local(c); b.base.taper("sandstone", base_, hh * 0.55, ww + 3.0, dd + 3.0, ww, dd, C.darkened(0.06), C.darkened(0.25)); b.base.box("sandstone", Vector3(0, hh * 0.775, 0), Vector3(ww, hh * 0.45, dd), C, "fblrt", true); b.solid(Vector3(0, (hh + base_) / 2, 0), Vector3(ww + 1.5, hh - base_, dd + 1.5)); b.detail.xf = b.base.xf
		sides(b, c, ww, dd, func(L: float, o: float, _e: int) -> void:
			var n := maxi(2, int(L / 4.6)); for f in maxi(1, int(hh * 0.45 / 4.2)):
				var y := hh * 0.56 + f * 4.2
				for i in n:
					var x := (i + 0.5) * L / n - L / 2
					if (i + f) % 2 == 0: b.base.box("sandstone", Vector3(x, y + 1.6, o + 0.45), Vector3(2.3, 2.5, 1.0), C.lightened(0.10), "flr"); b.base.box("sandstone", Vector3(x, y + 0.2, o + 0.5), Vector3(2.7, 0.3, 1.3), C.lightened(0.16), "flrtd"); b.base.box("sandstone", Vector3(x, y + 3.0, o + 0.6), Vector3(3.0, 0.2, 1.6), C.lightened(0.16), "flrtd"); for s in [-1, 0, 1]: b.detail.box("flat", Vector3(x + s * 0.72, y + 1.6, o + 0.97), Vector3(0.5, 1.5, 0.03), Color(0.10, 0.07, 0.05), "f")
					else: Landmarks.arch(b, x, y + 0.6, o + 0.05, 1.3, 2.2, C.lightened(0.14), Color(0.10, 0.07, 0.05))
			b.base.box("sandstone", Vector3(0, hh + 0.5, o - 0.2), Vector3(L, 1.1, 0.4), C.lightened(0.08), "fbt"))
		for s in [-1, 1]: for z in [-1, 1]: Landmarks.chhatri(b, c + Vector3(s * (ww / 2 - 2.2), hh, z * (dd / 2 - 2.2)), 1.8, 2.5, C.lightened(0.12), 8)
		b.base.xf = k; b.detail.xf = k
static func whitepalace(b: ChunkBuilder, l: Dictionary) -> void:      # a long pale palace by a lake: +z looks at the water
	var w: float = l.get("w", 170.0); var d: float = l.get("d", 26.0); var h: float = l.get("h", 22.0); var C := Color(0.93, 0.88, 0.77) if not l.has("white") else Color(0.97, 0.96, 0.93); var n := maxi(3, int(w / 21.0))
	for i in n:
		var x := (i + 0.5) * w / n - w / 2; var hh := h * (0.72 + 0.42 * absf(sin(i * 2.1 + 0.6))); var ww := w / n; b.base.box("plaster", Vector3(x, hh / 2 - 4, 0), Vector3(ww, hh + 8, d), C, "fblrt", true); b.solid(Vector3(x, hh / 2 - 4, 0), Vector3(ww, hh + 8, d)); var k: Transform3D = b.base.xf
		for e in 2:
			b.base.xf = k * Transform3D(Basis(Vector3.UP, e * PI), Vector3(x, 0, 0)); b.detail.xf = b.base.xf
			for f in int(hh / 4.0):
				for j in 4:
					var wx := (j - 1.5) * ww / 4.2; if f == int(hh / 4.0) - 1 and j in [1, 2]: b.base.box("marble", Vector3(wx, f * 4.0 + 2.2, d / 2 + 0.4), Vector3(2.5, 2.7, 0.9), C.lightened(0.3), "flr"); b.base.box("marble", Vector3(wx, f * 4.0 + 3.7, d / 2 + 0.5), Vector3(3.2, 0.2, 1.5), C.lightened(0.3), "flrtd"); b.base.box("marble", Vector3(wx, f * 4.0 + 0.75, d / 2 + 0.45), Vector3(2.9, 0.25, 1.2), C.lightened(0.3), "flrtd")
					Landmarks.arch(b, wx, f * 4.0 + 1.0, d / 2 + (0.88 if f == int(hh / 4.0) - 1 and j in [1, 2] else 0.04), 1.3, 2.4, C.lightened(0.35), Color(0.12, 0.10, 0.09))
			for f in int(hh / 4.0): b.base.box("plaster", Vector3(0, f * 4.0 + 4.0, d / 2 + 0.12), Vector3(ww, 0.18, 0.3), C.lightened(0.25), "ftd")
		b.base.xf = k; b.detail.xf = k; if i % 2 == 0: Landmarks.chhatri(b, Vector3(x, hh, d / 2 - 2.6), 2.0, 2.8, C.lightened(0.3), 8); Landmarks.chhatri(b, Vector3(x, hh, -d / 2 + 2.6), 2.0, 2.8, C.lightened(0.3), 8)
	if not l.has("white"): for s in [-1, 1]: b.base.lathe("plaster", Vector3(s * w * 0.5, -6, d / 2), [Vector2(6.5, 0), Vector2(6.0, h + 9)], 8, C.darkened(0.03)); Landmarks.chhatri(b, Vector3(s * w * 0.5, h + 3, d / 2), 4.2, 4.0, C.lightened(0.3), 8); b.solid(Vector3(s * w * 0.5, h / 2 - 2, d / 2), Vector3(11, h + 8, 11))
	if l.has("white"): b.base.box("marble", Vector3(0, -2.0, 0), Vector3(w + 14, 5.0, d + 14), C, "fblrt", true); b.solid(Vector3(0, -2.0, 0), Vector3(w + 14, 5.0, d + 14))
static func lehpalace(b: ChunkBuilder, l: Dictionary) -> void:      # nine storeys of mud brick that lean inwards, small windows, timber balconies, prayer flags
	var w: float = l.get("w", 62.0); var d: float = l.get("d", 38.0); var h := 36.0; var C := Color(0.74, 0.62, 0.48); b.base.taper("plaster", -9.0, h * 0.72, w + 5.0, d + 5.0, w, d, C, C.darkened(0.2)); b.base.box("plaster", Vector3(0, h * 0.72 + 0.03, 0), Vector3(w, 0.06, d), C.darkened(0.1), "t"); b.solid(Vector3(0, h * 0.36 - 4.5, 0), Vector3(w + 2, h * 0.72 + 9, d + 2)); var k: Transform3D = b.base.xf
	b.base.xf = k.translated_local(Vector3(-w * 0.08, 0, -d * 0.10)); b.base.taper("plaster", h * 0.72, h, w * 0.66, d * 0.66, w * 0.63, d * 0.63, C.lightened(0.05)); b.base.box("plaster", Vector3(0, h, 0), Vector3(w * 0.65, 0.5, d * 0.65), Color(0.36, 0.14, 0.10), "fblrt"); b.base.xf = k
	sides(b, Vector3.ZERO, w, d, func(L: float, o: float, _e: int) -> void:
		for f in 7:
			var y := 1.5 + f * 3.5; var out := o + 2.5 * (1.0 - (y + 9) / (h * 0.72 + 9)) + 0.05; var n := int(L / 4.4)
			for i in n: var x := (i + 0.5) * L / n - L / 2; var big := f >= 4; b.detail.box("flat", Vector3(x, y + 1.0, out), Vector3(1.5 if big else 0.7, 1.7 if big else 1.0, 0.12), Color(0.14, 0.10, 0.08), "f"); b.detail.box("wood", Vector3(x, y + 2.0 if big else y + 1.6, out + 0.1), Vector3(2.0 if big else 1.0, 0.25, 0.4), Color(0.34, 0.20, 0.12), "flrtd"); if f == 5 and i % 3 == 1: b.base.box("wood", Vector3(x, y + 0.9, out + 0.7), Vector3(3.2, 2.2, 1.4), Color(0.40, 0.24, 0.14), "flrtd"); b.detail.box("flat", Vector3(x, y + 1.1, out + 1.42), Vector3(2.5, 1.2, 0.03), Color(0.10, 0.07, 0.05), "f")
		b.base.box("plaster", Vector3(0, h * 0.72 + 0.4, o - 0.2), Vector3(L, 0.9, 0.5), Color(0.92, 0.89, 0.82), "fbt"))
	var P := [Color(0.1, 0.3, 0.75), Color(0.95, 0.95, 0.92), Color(0.8, 0.1, 0.1), Color(0.1, 0.5, 0.2), Color(0.95, 0.75, 0.1)]
	for s in [-1, 1]: for i in 40: var t := i / 40.0; var p := Vector3(s * w * 0.2, h + 3.0, 0).lerp(Vector3(s * (w * 0.5 + 22), 3.0, d * 0.5 + 12), t) - Vector3(0, sin(t * PI) * 4.0, 0); b.detail.quad("wire", p + Vector3(-0.4, -0.7, 0), p + Vector3(0.4, -0.7, 0), p + Vector3(0.4, 0, 0), p + Vector3(-0.4, 0, 0), P[i % 5])
static func stupa(b: ChunkBuilder, _l: Dictionary) -> void:
	var W := Color(0.95, 0.94, 0.91); for i in 3: var r := 17.0 - i * 3.6; b.base.lathe("plaster", Vector3(0, i * 2.6, 0), [Vector2(r, -2.0 if i == 0 else 0.0), Vector2(r, 2.1), Vector2(r + 0.5, 2.2), Vector2(r + 0.5, 2.6), Vector2(0, 2.6)], 36, W.darkened(0.03 * i)); b.solid(Vector3(0, i * 2.6 + 1.3, 0), Vector3(r * 1.45, 2.6, r * 1.45)); for j in 24: var a := TAU * j / 24; b.detail.box("flat", Vector3(cos(a) * (r + 0.02), i * 2.6 + 1.2, sin(a) * (r + 0.02)), Vector3(0.6, 0.8, 0.6), [Color(0.12, 0.36, 0.70), Color(0.85, 0.62, 0.14), Color(0.70, 0.14, 0.12)][j % 3], "fblr")
	b.base.lathe("plaster", Vector3(0, 7.8, 0), [Vector2(7.2, 0), Vector2(7.9, 2.0), Vector2(7.7, 4.4), Vector2(6.0, 6.8), Vector2(3.0, 8.0), Vector2(1.9, 8.2)], 32, W); b.base.box("plaster", Vector3(0, 16.8, 0), Vector3(3.2, 1.8, 3.2), W, "fblrt"); for i in 11: b.base.lathe("gold", Vector3(0, 17.7 + i * 0.62, 0), [Vector2(1.5 - i * 0.11, 0), Vector2(1.4 - i * 0.11, 0.5), Vector2(0.6, 0.62)], 14, Color(0.95, 0.72, 0.30))
	b.base.lathe("gold", Vector3(0, 24.5, 0), [Vector2(1.6, 0), Vector2(1.5, 0.3), Vector2(0.2, 0.6), Vector2(0.3, 1.2), Vector2(0, 2.0)], 12, Color(1, 0.8, 0.35)); b.solid(Vector3(0, 12, 0), Vector3(11, 9, 11))
static func clock(b: ChunkBuilder, l: Dictionary) -> void:      # a clock tower of stone over a crossing
	var h: float = l.get("h", 25.0); var C := Color(l.c[0], l.c[1], l.c[2]) if l.has("c") else Color(0.82, 0.58, 0.42); var w := h * 0.25; b.solid(Vector3(0, h * 0.35, 0), Vector3(w * 1.3, h * 0.7, w * 1.3)); b.base.box("sandstone", Vector3(0, h * 0.09, 0), Vector3(w * 1.5, h * 0.18, w * 1.5), C, "fblrt", true); b.base.box("sandstone", Vector3(0, h * 0.40, 0), Vector3(w, h * 0.50, w), C.lightened(0.04), "fblr", true); b.base.box("sandstone", Vector3(0, h * 0.655, 0), Vector3(w * 1.25, h * 0.02, w * 1.25), C.lightened(0.16), "fblrtd"); b.base.box("sandstone", Vector3(0, h * 0.745, 0), Vector3(w * 1.02, h * 0.17, w * 1.02), C, "fblrt")
	sides(b, Vector3.ZERO, w, w, func(_L: float, o: float, _e: int) -> void:
		Landmarks.arch(b, 0, 0.1, w * 0.76, w * 0.5, h * 0.14, C.lightened(0.2)); for f in 2: Landmarks.arch(b, 0, h * (0.21 + 0.2 * f), o + 0.04, w * 0.36, h * 0.13, C.lightened(0.2))
		var z := o * 1.02 + 0.06; var R := h * 0.068; var y := h * 0.745; for q in 20: var a0 := TAU * q / 20; var a1 := TAU * (q + 1) / 20; b.base.quad("lampw", Vector3(0, y, z), Vector3(cos(a0) * R, y + sin(a0) * R, z), Vector3(cos(a1) * R, y + sin(a1) * R, z), Vector3(cos(a1) * R, y + sin(a1) * R, z), Color(0.97, 0.95, 0.88))
		for q in 12: var a := TAU * q / 12; b.detail.box("flat", Vector3(cos(a) * R * 0.84, y + sin(a) * R * 0.84, z + 0.03), Vector3(0.12, 0.12, 0.02), Color(0.08, 0.08, 0.08), "f")
		b.detail.box("flat", Vector3(0, y + R * 0.3, z + 0.05), Vector3(0.09, R * 0.7, 0.02), Color(0.05, 0.05, 0.05), "f"); b.detail.box("flat", Vector3(R * 0.22, y, z + 0.05), Vector3(R * 0.5, 0.12, 0.02), Color(0.05, 0.05, 0.05), "f"))
	Landmarks.chhatri(b, Vector3(0, h * 0.83, 0), w * 0.40, h * 0.07, C.lightened(0.1), 8); for s in [-1, 1]: for z in [-1, 1]: Landmarks.onion(b, Vector3(s * w * 0.52, h * 0.83, z * w * 0.52), w * 0.10, w * 0.28, C.lightened(0.1), 10)
## A long public building of the old city with a clock tower in the middle and two corner towers: the red station or the white town hall.
static func hall(b: ChunkBuilder, l: Dictionary) -> void:
	var w: float = l.get("w", 90.0); var d: float = l.get("d", 30.0); var h: float = l.get("h", 41.0); var red: bool = l.has("red"); var C := Color(0.66, 0.24, 0.17) if red else Color(0.95, 0.94, 0.90); var T := Color(0.95, 0.93, 0.88); var m := "brick" if red else "plaster"; var e_ := 13.5
	b.base.box(m, Vector3(0, e_ / 2 - 0.5, -d / 2), Vector3(w, e_ + 1, d), C, "fblrt", true); b.solid(Vector3(0, e_ / 2, -d / 2), Vector3(w, e_ + 1, d))
	for f in 3: b.base.box("plaster", Vector3(0, f * 4.5 + 4.4, 0.12), Vector3(w, 0.28, 0.5), T, "ftdlr"); windows(b, w, f * 4.5 + 0.7, 0.04, int(w / 4.0), 1.9, 3.1, T, red)
	for s in [-1, 1]: b.base.box(m, Vector3(s * (w / 2 - 3.5), e_ / 2 + 2, 1.0), Vector3(7.5, e_ + 5, 7.5), C, "fblrt", true); b.solid(Vector3(s * (w / 2 - 3.5), e_ / 2 + 2, 1.0), Vector3(7.5, e_ + 5, 7.5)); Landmarks.spire(b, Vector3(s * (w / 2 - 3.5), e_ + 4.5, 1.0), 7.0, 8.0, Color(0.30, 0.27, 0.27) if red else Color(0.72, 0.72, 0.70)); for f in 4: Landmarks.arch(b, s * (w / 2 - 3.5), f * 4.3 + 0.8, 4.80, 2.2, 3.0, T, Color(0.09, 0.08, 0.08), red)
	b.base.box(m, Vector3(0, h * 0.38, 0.5), Vector3(8.4, h * 0.76 + 1, 8.4), C, "fblrt", true); b.solid(Vector3(0, h * 0.38, 0.5), Vector3(8.4, h * 0.76, 8.4)); Landmarks.arch(b, 0, 0.1, 4.76, 4.2, 6.4, T); for f in 3: Landmarks.arch(b, 0, 8.0 + f * 5.0, 4.76, 2.4, 3.6, T)
	sides(b, Vector3(0, 0, 0.5), 8.4, 8.4, func(_L: float, o: float, _e: int) -> void: var R := 2.0; var y := h * 0.69; for q in 20: var a0 := TAU * q / 20; var a1 := TAU * (q + 1) / 20; b.base.quad("lampw", Vector3(0, y, o + 0.08), Vector3(cos(a0) * R, y + sin(a0) * R, o + 0.08), Vector3(cos(a1) * R, y + sin(a1) * R, o + 0.08), Vector3(cos(a1) * R, y + sin(a1) * R, o + 0.08), Color(0.97, 0.95, 0.88)); if q == 19: b.detail.box("flat", Vector3(0, y + 0.7, o + 0.12), Vector3(0.14, 1.5, 0.02), Color(0.05, 0.05, 0.05), "f"); b.detail.box("flat", Vector3(0.45, y, o + 0.12), Vector3(1.0, 0.16, 0.02), Color(0.05, 0.05, 0.05), "f"))
	b.base.box("plaster", Vector3(0, h * 0.765, 0.5), Vector3(9.4, 0.5, 9.4), T, "fblrtd"); Landmarks.spire(b, Vector3(0, h * 0.77, 0.5), 7.6, h * 0.25, Color(0.30, 0.27, 0.27) if red else Color(0.72, 0.72, 0.70)) if red else Landmarks.onion(b, Vector3(0, h * 0.77, 0.5), 3.2, h * 0.2, C, 20)
static func stonecar(b: ChunkBuilder, _l: Dictionary) -> void:      # a temple car of stone as a monument, two stone elephants before it
	var C := Color(0.78, 0.70, 0.58); b.base.box("templestone", Vector3(0, 1.8, 0), Vector3(12.5, 3.6, 12.5), C, "fblrt", true); b.solid(Vector3(0, 5, 0), Vector3(12.5, 10, 12.5)); b.base.box("templecarve", Vector3(0, 5.2, 0), Vector3(10.0, 3.2, 10.0), C.lightened(0.05), "fblrt", true); b.base.box("templecarve", Vector3(0, 7.0, 0), Vector3(13.0, 0.6, 13.0), C.lightened(0.12), "fblrtd")
	for s in [-1, 1]: for z in [-4.2, 4.2]: var k: Transform3D = b.base.xf; b.base.xf = k * Transform3D(Basis(Vector3.BACK, -s * PI / 2), Vector3(s * 6.3, 1.9, z)); b.base.lathe("templecarve", Vector3.ZERO, [Vector2(2.0, 0), Vector2(2.0, 0.7), Vector2(1.6, 0.8), Vector2(0.5, 0.8), Vector2(0.5, 1.2), Vector2(0, 1.2)], 24, C.lightened(0.08)); b.base.xf = k
	for x in [-5.0, -1.7, 1.7, 5.0]: for z in [-5.0, -1.7, 1.7, 5.0]: if absf(x) > 4 or absf(z) > 4: b.base.lathe("templestone", Vector3(x, 7.3, z), [Vector2(0.45, 0), Vector2(0.28, 0.5), Vector2(0.28, 4.0), Vector2(0.55, 4.6)], 8, C)
	b.base.box("templecarve", Vector3(0, 12.2, 0), Vector3(12.4, 0.7, 12.4), C.lightened(0.12), "fblrtd"); var k2: Transform3D = b.base.xf; b.base.xf = k2.translated_local(Vector3(0, 12.5, 0)); b.detail.xf = b.base.xf; Landmarks.gopuram(b, 11.5, 11.5, 6, 25.0, false, true); b.base.xf = k2; b.detail.xf = k2
	for s in [-1, 1]:
		var c := Vector3(s * 3.4, 0, 11.5); Landmarks.blob(b, "templestone", c + Vector3(0, 2.3, 0), Vector3(1.25, 1.35, 2.1), C); Landmarks.blob(b, "templestone", c + Vector3(0, 3.0, 2.3), Vector3(0.85, 0.95, 0.9), C); ShoreNets.bar(b.base, "templestone", c + Vector3(0, 2.8, 3.0), c + Vector3(0, 0.5, 3.5), 0.26, C); for q in [-1, 1]: for z in [-1.2, 1.2]: Landmarks.cyl(b, "templestone", c + Vector3(q * 0.7, 0, z), 0.42, 0.42, 1.8, C, 8)
		b.solid(c + Vector3(0, 1.8, 0.4), Vector3(2.6, 3.6, 5.4))
## Curved stone towers on one high platform, as the medieval temples of the north stand.
static func stonespire(b: ChunkBuilder, l: Dictionary) -> void:
	var h: float = l.get("h", 30.0); var C := Color(l.c[0], l.c[1], l.c[2]) if l.has("c") else Color(0.80, 0.64, 0.44); var r := h * 0.19; var pl := h * 0.11; b.base.box("carving", Vector3(0, pl / 2, r * 0.9), Vector3(r * 3.3, pl, r * 5.6), C.darkened(0.06), "fblrt", true); b.solid(Vector3(0, pl / 2, r * 0.9), Vector3(r * 3.3, pl, r * 5.6)); b.solid(Vector3(0, h * 0.35, -r * 0.5), Vector3(r * 2.1, h * 0.7, r * 2.1))
	var sp := func(c: Vector3, rad: float, tall: float) -> void:
		var pr := [Vector2(rad, 0), Vector2(rad, tall * 0.22)]; for i in range(1, 10): var t := i / 9.0; pr.append(Vector2(rad * (1.0 - pow(t, 2.0) * 0.76), tall * (0.22 + 0.62 * t)))
		pr.append_array([Vector2(rad * 0.20, tall * 0.85), Vector2(rad * 0.20, tall * 0.87), Vector2(rad * 0.42, tall * 0.885), Vector2(rad * 0.44, tall * 0.91), Vector2(rad * 0.20, tall * 0.94), Vector2(rad * 0.10, tall * 0.96), Vector2(0, tall)]); b.base.lathe("templecarve", c, pr, 16, C)
		for k in 8: var a := k * TAU / 8; for i in 9: var t := i / 9.0; b.detail.xf = Transform3D(Basis(Vector3.UP, a), c + Vector3(0, tall * (0.06 + 0.78 * t), 0)); b.detail.box("templecarve", Vector3(0, 0, rad * (1.0 - pow(maxf(0.0, (t * 0.78 - 0.16) / 0.62), 2.0) * 0.76) + 0.03), Vector3(rad * 0.34 * (1.0 - t * 0.6), tall * 0.065, 0.3), C.lightened(0.10), "ftlr")
		b.detail.xf = Transform3D()
	sp.call(Vector3(0, pl, -r * 0.5), r, h - pl)
	for k in 8: var a := k * TAU / 8; sp.call(Vector3(cos(a) * r * 0.86, pl, -r * 0.5 + sin(a) * r * 0.86), r * 0.36, (h - pl) * (0.62 if k % 2 == 0 else 0.44))
	for q in [[1.15, 0.50, 0.78], [2.05, 0.38, 0.66], [2.85, 0.28, 0.5]]:      # halls that step down to the door
		var z: float = r * q[0]; var hh: float = h * q[1]; var ww: float = r * 2.0 * q[2] * 1.2; b.base.box("templecarve", Vector3(0, pl + hh * 0.22, z), Vector3(ww, hh * 0.44, r * 0.98), C, "fblr", true); for i in 6: var t := i / 6.0; b.base.box("carving", Vector3(0, pl + hh * (0.47 + 0.45 * t), z), Vector3(ww * (1.08 - t * 0.85), hh * 0.055, r * (1.06 - t * 0.8)), C.lightened(0.04 * (i % 2)), "fblrtd")
		b.base.lathe("carving", Vector3(0, pl + hh * 0.96, z), [Vector2(r * 0.10, 0), Vector2(r * 0.2, hh * 0.03), Vector2(0, hh * 0.12)], 10, C)
	b.detail.box("flat", Vector3(0, pl + h * 0.045, r * 3.36), Vector3(r * 0.5, h * 0.09, 0.05), Color(0.08, 0.06, 0.05), "f"); var n := int(pl / 0.42) + 1; for i in n: b.base.box("carving", Vector3(0, pl - (i + 0.5) * pl / n, r * 3.7 + 0.2 + i * 0.42), Vector3(r * 1.1, pl / n, 0.46), C.lightened(0.06), "ftlr")
	var g := n * 0.42; b.solids.append([Transform3D(Basis(Vector3.RIGHT, atan2(pl, g)), Vector3(0, pl / 2 - 0.12, r * 3.7 + g / 2)), Vector3(r * 1.1, 0.3, Vector2(pl, g).length())])
	if l.has("flag"): flag(b, Vector3(0, h - 0.5, -r * 0.5), h * 0.16, h * 0.06, Color(0.85, 0.12, 0.08) if int(l.flag) == 1 else Color(0.95, 0.45, 0.05))
