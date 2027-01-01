class_name OldTerminus extends Object
## The great old railway terminus: three ranges of yellow stone round a court, pointed arches on three floors, gables, turrets, and a ribbed dome over the
## porch. It stands on the outline that the open map gives for the real station; all ornament is our own.
const AT := {"mumbai": [670.7, -869.0, -1.472]}
const COL := Color(0.86, 0.72, 0.50)
const PALE := Color(0.95, 0.89, 0.76)
const ROOF := Color(0.52, 0.27, 0.20)
static func plan(P: Place) -> void:
	if not AT.has(P.id) or P.head.landmarks.any(func(l): return l.type == "oldterminus"): return
	var q: Array = AT[P.id]; P.head.landmarks.append({"type": "oldterminus", "p": [q[0], P.height(q[0] - 12.0, q[1]) + 0.1, q[1]], "yaw": q[2], "name": "The Old Terminus", "clear": 60.0})
	var o := Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0, q[1])); var back := o.affine_inverse()      # the porch of the map becomes an open one: a lane runs through under it
	for i in P.bv.size(): var v := back * Vector3(P.bv[i].x, 0, P.bv[i].y); if absf(v.x) < 9.0 and v.z > -3.0 and v.z < 11.0: v.z = -3.0; v = o * v; P.bv[i] = Vector2(v.x, v.z)
static func build(b: ChunkBuilder) -> void:
	_block(b, -26.3, 26.3, -18.0, 0.4, 18.5, [0]); _block(b, -55.0, -25.9, -20.0, 33.8, 17.5, [0, 1, 3]); _block(b, 25.5, 52.1, -20.0, 33.8, 17.5, [0, 1, 3])
	for w in [[-40.45, 29.1], [38.8, 26.6]]: _gable(b, Vector3(w[0], 0, 33.8), minf(13.0, w[1] * 0.5), 17.5); for s in [-1, 1]: turret(b, Vector3(w[0] + s * w[1] / 2, 0, 33.6), 1.9, 23.0, 8.0)
	for s in [-1, 1]: turret(b, Vector3(s * 24.6, 0, 1.2), 1.7, 24.0, 7.0); _gable(b, Vector3(s * 16.0, 0, 0.4), 8.0, 18.5)
	# the porch with the great arch, and the dome above it
	b.base.box("sandstone", Vector3(0, 16.9, 4.4), Vector3(14.0, 14.2, 9.0), COL, "flr"); b.base.box("sandstone", Vector3(0, 9.8, 4.4), Vector3(14.0, 0.2, 9.0), COL.darkened(0.25), "d"); b.solid(Vector3(0, 16.9, 4.4), Vector3(14.0, 14.2, 9.0))
	for s in [-1, 1]: b.base.box("sandstone", Vector3(s * 5.3, 1.0, 8.2), Vector3(3.4, 17.6, 1.4), COL, "fblr"); b.solid(Vector3(s * 5.3, 1.0, 8.2), Vector3(3.4, 17.6, 1.4))
	_hollow(b, Vector3(0, 0, 8.9), 0.0, 3.6, 4.6, 8.9, 9.8); _hollow(b, Vector3(0, 0, 7.5), PI, 3.6, 4.6, 8.9, 9.8); for s in [-1, 1]: _hollow(b, Vector3(s * 7.0, 0, 4.4), s * PI / 2, 4.2, 4.8, 8.6, 9.8); _hollow(b, Vector3(s * 6.6, 0, 4.4), -s * PI / 2, 4.2, 4.8, 8.6, 9.8)
	b.detail.box("lamp", Vector3(0, 8.6, 4.4), Vector3(0.6, 0.9, 0.6), Color(1.0, 0.78, 0.45)); b.detail.box("rail", Vector3(0, 9.4, 4.4), Vector3(0.05, 0.9, 0.05), Color(0.2, 0.17, 0.12)); Landmarks.at(b, Vector3(0, 0, 0.5)); Landmarks.arch(b, 0, 0, 0.1, 3.4, 6.4, PALE, Color(0.20, 0.11, 0.06)); Landmarks.at(b, Vector3(0, 0, 8.9))
	for x in [-2.6, 0.0, 2.6]: Landmarks.arch(b, x, 12.2, 0.05, 1.5, 4.6, PALE, Color(0.09, 0.10, 0.13))
	_rose(b, Vector3(0, 20.2, 0.08), 1.9)
	for y in [10.9, 17.6, 23.6]: b.base.box("sandstone", Vector3(0, y, 0.1), Vector3(14.6, 0.45, 0.9), PALE, "flrtd")
	Landmarks.at(b, Vector3.ZERO); for x in [-1, 1]: turret(b, Vector3(x * 7.0, 0, 8.8), 1.25, 26.0, 6.0); turret(b, Vector3(x * 7.0, 0, -0.9), 1.25, 26.0, 6.0)
	var c := Vector3(0, 24.0, 4.4); b.base.box("sandstone", Vector3(0, 24.0, 4.4), Vector3(14.0, 0.3, 9.0), PALE, "t")
	b.base.lathe("sandstone", c, [Vector2(5.6, 0), Vector2(5.6, 1.2), Vector2(5.0, 1.4), Vector2(5.0, 8.2), Vector2(5.7, 8.7), Vector2(5.7, 9.5), Vector2(5.2, 9.5)], 8, COL)
	for i in 8:
		var a := (i + 0.5) * TAU / 8; Landmarks.at(b, c + Vector3(sin(a), 0, cos(a)) * 5.0 * cos(PI / 8), a); Landmarks.arch(b, 0, 1.9, 0.06, 2.0, 5.4, PALE, Color(0.09, 0.10, 0.13)); b.detail.box("lamp", Vector3(0, 1.6, 0.25), Vector3(1.6, 0.12, 0.12), Color(1.0, 0.72, 0.36))
		b.base.quad("sandstone", Vector3(-1.1, 8.9, 0.45), Vector3(1.1, 8.9, 0.45), Vector3(0, 12.4, -0.1), Vector3(0, 12.4, -0.1), PALE)
		Landmarks.at(b, Vector3.ZERO); var q := i * TAU / 8; spike(b, c + Vector3(sin(q), 0, cos(q)) * 5.5 + Vector3.UP * 9.4, 0.42, 4.2)
	var pr := []; for i in 11: var a := PI / 2 * i / 10.0; pr.append(Vector2(5.0 * pow(cos(a), 0.85) + 0.02, 9.6 * sin(a)))
	b.base.lathe("sandstone", c + Vector3.UP * 9.4, pr, 24, COL.lightened(0.08)); for i in 8: var q := i * TAU / 8; for j in 8: var A: Vector2 = pr[j]; var B: Vector2 = pr[j + 1]; ShoreNets.bar(b.base, "sandstone", c + Vector3(sin(q) * A.x, 9.4 + A.y, cos(q) * A.x), c + Vector3(sin(q) * B.x, 9.4 + B.y, cos(q) * B.x), 0.17, PALE)
	b.base.lathe("sandstone", c + Vector3.UP * 18.8, [Vector2(1.3, 0), Vector2(1.3, 0.4), Vector2(0.9, 0.5), Vector2(0.9, 2.6), Vector2(1.25, 2.8), Vector2(0.5, 4.2), Vector2(0.14, 5.0), Vector2(0.05, 7.4)], 10, PALE); b.base.box("lamp", c + Vector3.UP * 20.4, Vector3(1.9, 0.9, 1.9), Color(1.0, 0.76, 0.42), "fblr")
## A range of the building; `open`: which sides have windows, 0 towards the street and then round to the right.
static func _block(b: ChunkBuilder, x0: float, x1: float, z0: float, z1: float, H: float, open: Array) -> void:
	var w := x1 - x0; var d := z1 - z0; var c := Vector3((x0 + x1) / 2, 0, (z0 + z1) / 2); b.base.box("sandstone", c + Vector3(0, (H - 8.0) / 2, 0), Vector3(w, H + 8.0, d), COL, "fblr", true); b.solid(c + Vector3(0, (H - 8.0) / 2, 0), Vector3(w, H + 8.0, d))
	b.base.xf = Transform3D(Basis(), c); b.base.taper("rooftile", H, H + 5.6, w - 1.6, d - 1.6, maxf(1.0, w - 15.0), maxf(1.0, d - 15.0), ROOF, ROOF.darkened(0.1)); b.base.xf = Transform3D()
	for e in 4:
		var L := w if e % 2 == 0 else d; var o := (d if e % 2 == 0 else w) / 2; Landmarks.at(b, c, e * PI / 2)
		for y in [0.25, 7.0, 12.6]: b.base.box("sandstone", Vector3(0, y, o + 0.12), Vector3(L + 0.5, 0.42, 0.55), PALE, "ftd")
		b.base.box("sandstone", Vector3(0, H + 0.1, o + 0.05), Vector3(L + 0.9, 0.9, 0.9), PALE, "fbtd")
		var n := maxi(2, int(L / 4.3)); var p := L / n
		for i in n + 1: var x := i * p - L / 2; b.base.box("sandstone", Vector3(x, (H - 8.0) / 2, o + 0.1), Vector3(0.62, H + 8.0, 0.55), COL.lightened(0.10), "flr"); if i % 2 == 0: spike(b, Vector3(x, H + 0.5, o), 0.30, 2.6)
		if not e in open: continue
		for i in n:
			var x := (i + 0.5) * p - L / 2; var h := hash([int(x0), e, i]); var dark := Color(0.09, 0.10, 0.13); Landmarks.arch(b, x, 0.5, o + 0.05, 2.7, 5.5, PALE, Color(0.10, 0.07, 0.05))
			for q in [-0.72, 0.72]: Landmarks.arch(b, x + q, 7.7, o + 0.05, 1.05, 3.9, PALE, dark); Landmarks.arch(b, x + q, 13.2, o + 0.05, 1.0, 3.0, PALE, dark)
			b.detail.box("lamp", Vector3(x, 7.32, o + 0.30), Vector3(2.6, 0.10, 0.14), Color(1.0, 0.70, 0.34))      # the stone is lit from below at night
			for f in 2: if (h >> (f * 3)) % 3 == 0: for q in [-0.72, 0.72]: b.detail.quad("lamp", Vector3(x + q - 0.40, [7.9, 13.35][f], o + 0.07), Vector3(x + q + 0.40, [7.9, 13.35][f], o + 0.07), Vector3(x + q + 0.40, [10.3, 15.2][f], o + 0.07), Vector3(x + q - 0.40, [10.3, 15.2][f], o + 0.07), Color(0.75, 0.52, 0.26))
	Landmarks.at(b, Vector3.ZERO)
## The wall above an open pointed arch, half width `w`, from the spring line to the point and up to `top`.
static func _hollow(b: ChunkBuilder, at: Vector3, yaw: float, w: float, spring: float, point: float, top: float) -> void:
	Landmarks.at(b, at, yaw); var n := 10; var f := func(u: float) -> float: return spring + (point - spring) * (1.0 - pow(absf(u), 1.7))
	for i in n: var u := i * 2.0 / n - 1.0; var v := (i + 1) * 2.0 / n - 1.0; b.base.quad("sandstone", Vector3(u * w, f.call(u), 0), Vector3(v * w, f.call(v), 0), Vector3(v * w, top, 0), Vector3(u * w, top, 0), COL); b.base.quad("sandstone", Vector3(u * w, f.call(u) - 0.05, 0.08), Vector3(v * w, f.call(v) - 0.05, 0.08), Vector3(v * w, f.call(v) + 0.5, 0.08), Vector3(u * w, f.call(u) + 0.5, 0.08), PALE)
	Landmarks.at(b, Vector3.ZERO)
## A steep gable that looks to the street, with a round window.
static func _gable(b: ChunkBuilder, at: Vector3, w: float, H: float) -> void:
	Landmarks.at(b, at); var h := w * 0.85; var z := 0.55; b.base.box("sandstone", Vector3(0, H / 2, 0.15), Vector3(w, H, 0.55), COL.lightened(0.06), "lr"); b.base.quad("sandstone", Vector3(-w / 2, H, z), Vector3(w / 2, H, z), Vector3(0, H + h, z), Vector3(0, H + h, z), COL.lightened(0.05)); b.base.quad("sandstone", Vector3(w / 2, H, -3.0), Vector3(-w / 2, H, -3.0), Vector3(0, H + h, -3.0), Vector3(0, H + h, -3.0), COL)
	b.base.quad("rooftile", Vector3(w / 2, H, z), Vector3(w / 2, H, -3.0), Vector3(0, H + h, -3.0), Vector3(0, H + h, z), ROOF); b.base.quad("rooftile", Vector3(-w / 2, H, -3.0), Vector3(-w / 2, H, z), Vector3(0, H + h, z), Vector3(0, H + h, -3.0), ROOF)
	for s in [-1, 1]: ShoreNets.bar(b.base, "sandstone", Vector3(s * w / 2, H, z + 0.05), Vector3(0, H + h, z + 0.05), 0.24, PALE); spike(b, Vector3(s * w / 2, H, z), 0.42, 4.4)
	_rose(b, Vector3(0, H + h * 0.34, z + 0.04), w * 0.15); spike(b, Vector3(0, H + h - 0.2, z), 0.30, 2.6); Landmarks.at(b, Vector3.ZERO)
static func _rose(b: ChunkBuilder, c: Vector3, R: float) -> void:
	for i in 16:
		var a := TAU * i / 16; var e := TAU * (i + 1) / 16; var p := Vector3(cos(a), sin(a), 0); var q := Vector3(cos(e), sin(e), 0); b.detail.quad("flat", c, c + p * R, c + q * R, c + q * R, Color(0.10, 0.11, 0.15)); b.detail.quad("sandstone", c + p * R + Vector3.BACK * 0.05, c + p * R * 1.22 + Vector3.BACK * 0.05, c + q * R * 1.22 + Vector3.BACK * 0.05, c + q * R + Vector3.BACK * 0.05, PALE)
		if i % 2 == 0: ShoreNets.bar(b.detail, "sandstone", c + Vector3.BACK * 0.05, c + p * R + Vector3.BACK * 0.05, 0.05, PALE)
static func spike(b: ChunkBuilder, p: Vector3, r: float, h: float) -> void: b.base.lathe("sandstone", p, [Vector2(r, 0), Vector2(r, h * 0.30), Vector2(r * 1.4, h * 0.34), Vector2(r * 0.9, h * 0.42), Vector2(0.03, h)], 6, PALE)
## An eight-sided stair tower with small windows and a pointed cap.
static func turret(b: ChunkBuilder, p: Vector3, r: float, h: float, cap: float) -> void:
	b.base.lathe("sandstone", p + Vector3.DOWN * 7.0, [Vector2(r, 0), Vector2(r, h + 2.4), Vector2(r * 1.22, h + 2.8), Vector2(r * 1.22, h + 3.3), Vector2(r * 0.92, h + 3.4), Vector2(r * 0.92, h + 6.3), Vector2(r * 1.25, h + 6.7), Vector2(r * 1.25, h + 7.0)], 8, COL.lightened(0.08)); b.solid(p + Vector3.UP * (h / 2 - 3.5), Vector3(r * 1.8, h + 7.0, r * 1.8))
	b.base.lathe("sandstone", p + Vector3.UP * h, [Vector2(r * 1.12, 0), Vector2(r * 1.0, cap * 0.22), Vector2(r * 0.72, cap * 0.45), Vector2(r * 0.34, cap * 0.66), Vector2(0.07, cap * 0.84), Vector2(0.04, cap * 1.1)], 8, PALE)
	for i in 8: var a := (i + 0.5) * TAU / 8; var k: Transform3D = b.detail.xf; b.detail.xf = k * Transform3D(Basis(Vector3.UP, a), p + Vector3(sin(a), 0, cos(a)) * r * 0.92 * cos(PI / 8)); b.detail.quad("flat", Vector3(-r * 0.2, h - 3.2, 0.04), Vector3(r * 0.2, h - 3.2, 0.04), Vector3(r * 0.2, h - 1.0, 0.04), Vector3(-r * 0.2, h - 1.0, 0.04), Color(0.08, 0.08, 0.10)); b.detail.xf = k
