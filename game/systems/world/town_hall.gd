class_name TownHall extends Object
## The great municipal building across the crossing from the old terminus: two long wings of dark stone in a V, pointed arcades to walk under, and at the corner a tower with
## a tall ribbed dome. It stands on the outline that the open map gives; all ornament is our own.
const AT := {"mumbai": [570.0, -932.0, 0.547]}
const DARK := Color(0.44, 0.42, 0.40)
const PALE := Color(0.84, 0.77, 0.64)
const ROOF := Color(0.50, 0.24, 0.18)
const VOID := Color(0.08, 0.09, 0.12)
const DEEP := 3.8                      # the walk behind the arches
const WING := 57.0
const SWING := 0.411                   # how far the wings fold back
static func plan(P: Place) -> void:
	if not AT.has(P.id) or P.head.landmarks.any(func(l): return l.type == "townhall"): return
	var q: Array = AT[P.id]; var o := Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0, q[1])); var top := -INF
	for x in [-18.0, -9.0, 0.0, 9.0, 18.0]: for z in [7.0, 12.5]: var g := o * Vector3(x, 0, z); top = maxf(top, P.height(g.x, g.z))
	# the street climbs beside the wings: each third of a wing has its own level
	var ups := []; for s: float in [-1.0, 1.0]:
		var was := 0.0; for i in 3:
			var hi := -INF; for x in 5: for z in [-3.4, 0.4]: var g := o * wing(s) * Vector3(s * (i + x / 4.0) * WING / 3.0, 0, z); hi = maxf(hi, P.height(g.x, g.z))
			was = clampf(hi - top, was if s > 0 else -1.0, 3.6); ups.append(snappedf(was, 0.05))
		if s < 0: var m: float = ups.max(); ups = [m, m, m]
	P.head.landmarks.append({"type": "townhall", "ups": ups, "p": [q[0], top + 0.05, q[1]], "yaw": q[2], "name": "The Town Hall", "clear": 60.0})
	# the house of the map goes in under our roof: a low block inside the left wing
	for i in P.bi.size() / 6:
		var f := P.bi[i * 6]; var n := P.bi[i * 6 + 1]; var c := Vector2.ZERO; for j in range(f, f + n): c += P.bv[j] / n
		var z := o.affine_inverse() * Vector3(c.x, 0, c.y)      # a small house on the forecourt would hide the porch: it goes inside too
		if absf(z.x) < 20.0 and z.z > 8.0 and z.z < 42.0:
			P.bi[i * 6 + 2] = 1; for j in n: var t := TAU * j / n * (-1.0 if _turn(P, f, n) > 0.0 else 1.0); var v := o * Vector3(cos(t) * 2.5, 0, -4.0 - sin(t) * 2.5); P.bv[f + j] = Vector2(v.x, v.z)
			continue
		if n < 9 or c.distance_to(Vector2(562.0, -950.0)) > 22.0: continue
		P.bi[i * 6 + 2] = 2; var w := o * wing(-1.0); for j in n: var t := 4.0 * j / n; var u := fposmod(t, 1.0); var k := int(t); var e: Vector2 = [Vector2(u, 0), Vector2(1, u), Vector2(1.0 - u, 1), Vector2(0, 1.0 - u)][k]; var v := w * Vector3(-50.0 + e.x * 40.0, 0, -14.5 + e.y * 8.0); P.bv[f + j] = Vector2(v.x, v.z)
static func _turn(P: Place, f: int, n: int) -> float:      # which way round its corners are listed
	var a := 0.0; for j in n: a += P.bv[f + j].cross(P.bv[f + (j + 1) % n])
	return a
## The place of a wing: x runs along it, z points out to the street. Left one: x from -WING to 0; right one: 0 to WING.
static func wing(s: float) -> Transform3D: return Transform3D(Basis(Vector3.UP, s * (PI / 2 - SWING)), Vector3(s * 18.6, 0, 8.4))
static func _to(b: ChunkBuilder, t: Transform3D) -> void: b.base.xf = t; b.detail.xf = t
static func build(b: ChunkBuilder, ups := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]) -> void:
	for s: float in [-1.0, 1.0]:
		var w := wing(s); for i in 3: _wing(b, w, minf(s * i, s * (i + 1)) * WING / 3.0, maxf(s * i, s * (i + 1)) * WING / 3.0, ups[i + (0 if s < 0 else 3)], i, s, ups[maxi(0, i - 1) + (0 if s < 0 else 3)] if i > 0 else 0.0)
		_to(b, w * Transform3D(Basis(), Vector3(s * WING / 2, 0, -8.5))); b.base.taper("rooftile", 20.0, 26.2, WING - 1.4, 15.6, WING - 14.0, 1.2, ROOF, ROOF.darkened(0.12)); var e := -WING if s < 0 else WING
		_turret(b, w * Transform3D(Basis(), Vector3(e, 0, -2.2)), 2.1, 25.0, 9.0); _turret(b, w * Transform3D(Basis(), Vector3(e, 0, -15.5)), 2.2, 22.0, 7.0); _turret(b, Transform3D(Basis(), Vector3(s * 17.6, 0, 6.2)), 1.9, 29.0, 8.5)
		var mid := w * Transform3D(Basis(), Vector3(e * 0.52, 0, 0.0)); _gable(b, mid, 11.0, 20.5)
	_heart(b); _to(b, Transform3D())
static func _wing(b: ChunkBuilder, w: Transform3D, x0: float, x1: float, up: float, no: int, s: float, was: float) -> void:
	var H := 20.0; var D := 17.0; var F := 6.6 + up; var L := x1 - x0; var xm := (x0 + x1) / 2; _to(b, w)
	b.base.box("stone", Vector3(xm, (F - 8.0) / 2, -(D + DEEP) / 2), Vector3(L, F + 8.0, D - DEEP), DARK, "fblr", true); _solid(b, w, Vector3(xm, (F - 8.0) / 2, -(D + DEEP) / 2), Vector3(L, F + 8.0, D - DEEP))
	b.base.box("stone", Vector3(xm, (F + H) / 2, -D / 2), Vector3(L, H - F, D), DARK, "fblr", true); b.base.box("plaster", Vector3(xm, F, -DEEP / 2), Vector3(L, 0.1, DEEP), PALE, "d"); _solid(b, w, Vector3(xm, (F + H) / 2, -D / 2), Vector3(L, H - F, D))
	b.base.box("paving", Vector3(xm, up - 4.0 + 0.10, -DEEP / 2 + 0.3), Vector3(L, 8.0, DEEP + 0.8), PALE.darkened(0.12), "ftlr"); _solid(b, w, Vector3(xm, up - 3.9, -DEEP / 2 + 0.3), Vector3(L, 8.0, DEEP + 0.8))
	if up - was > 0.02:      # steps from the third before
		var run := (up - was) * 2.2; var xs := (x0 if s > 0 else x1) - s * run / 2; var k := maxi(2, int((up - was) / 0.17)); for i in k: var t := (i + 0.5) / k; b.base.box("plaster", Vector3(xs - s * run / 2 + s * run * t, was + (up - was) * (i + 1.0) / k / 2 - 0.2 + 0.1, -DEEP / 2), Vector3(run / k + 0.01, (up - was) * (i + 1.0) / k + 0.4, DEEP), PALE.darkened(0.06 * (i % 2)), "fblrt")
		b.solids.append([w * Transform3D(Basis(Vector3.BACK, s * atan2(up - was, run)), Vector3(xs, (up + was) / 2 + 0.02, -DEEP / 2)), Vector3(sqrt(run * run + (up - was) * (up - was)) + 0.1, 0.16, DEEP)])
	var out := 2.2; var deep := 1.2
	if s > 0:      # the street runs right along the left wing: no steps there
		b.base.quad("plaster", Vector3(x0, up + 0.1 - deep, 0.68 + out), Vector3(x1, up + 0.1 - deep, 0.68 + out), Vector3(x1, up + 0.1, 0.68), Vector3(x0, up + 0.1, 0.68), PALE.darkened(0.16)); b.solids.append([w * Transform3D(Basis(Vector3.RIGHT, atan2(deep, out)), Vector3(xm, up + 0.03 - deep / 2, 0.68 + out / 2)), Vector3(L, 0.14, sqrt(out * out + deep * deep))])
	for y in [[F + 0.35, 0.5], [13.6, 0.36], [H + 0.15, 0.9]]: b.base.box("plaster", Vector3(xm, y[0], 0.16), Vector3(L + 0.4, y[1], 0.62), PALE, "ftd"); b.base.box("plaster", Vector3(xm, y[0], -D - 0.16), Vector3(L + 0.4, y[1], 0.62), PALE, "btd")
	var n := int(L / 4.43); var p := L / n
	for i in n + 1:
		var x := x0 + i * p; b.base.box("stone", Vector3(x, up + 2.45, -0.45), Vector3(0.95, 4.9, 0.95), DARK.lightened(0.07), "fblr"); _solid(b, w, Vector3(x, up + 2.45, -0.45), Vector3(0.95, 4.9, 0.95)); b.base.box("plaster", Vector3(x, up + 0.45, -0.45), Vector3(1.2, 0.7, 1.2), PALE, "fblrt"); b.base.box("plaster", Vector3(x, up + 3.75, -0.45), Vector3(1.22, 0.3, 1.22), PALE, "fblrtd")
		b.base.box("stone", Vector3(x, (F + H) / 2, 0.14), Vector3(0.6, H - F, 0.4), DARK.lightened(0.10), "flr"); b.base.lathe("plaster", Vector3(x, H + 0.5, 0.1), [Vector2(0.34, 0), Vector2(0.34, 0.8), Vector2(0.5, 0.95), Vector2(0.28, 1.2), Vector2(0.03, 2.9)], 6, PALE)
	for i in n:
		var x := x0 + (i + 0.5) * p; var hw := p / 2 - 0.48; _hollow(b, w, Vector3(x, 0, 0.03), 0.0, hw, up + 3.9, up + 6.0, F); _hollow(b, w, Vector3(x, 0, -0.93), PI, hw, up + 3.9, up + 6.0, F); _vault(b, w, Vector3(x, 0, -0.45), hw, up + 3.9, up + 6.0)
		_to(b, w); var h := hash([int(x0), i]); Landmarks.arch(b, x, up + 0.2, -DEEP + 0.05, 2.1, 4.3, PALE, Color(0.24, 0.13, 0.07) if i % 3 == 1 else VOID)
		for q in [-0.95, 0.95]: Landmarks.arch(b, x + q, 7.5 + up, 0.05, 1.35, 5.1 - up * 0.8, PALE, VOID); Landmarks.arch(b, x + q, 14.2, 0.05, 1.25, 4.3, PALE, VOID)
		for q in 4: if (h >> (q * 2)) % 4 == 0: var c := Vector3(x + (-0.95 if q % 2 else 0.95), 7.7 + up if q < 2 else 14.4, 0.07); b.detail.quad("lamp", c + Vector3(-0.5, 0, 0), c + Vector3(0.5, 0, 0), c + Vector3(0.5, 3.2 - up * 0.7 if q < 2 else 2.5, 0), c + Vector3(-0.5, 3.2 - up * 0.7 if q < 2 else 2.5, 0), Color(0.75, 0.52, 0.26))
		b.detail.box("lamp", Vector3(x, up + 5.5, -DEEP / 2), Vector3(0.34, 0.5, 0.34), Color(1.0, 0.76, 0.42), "fblrd"); b.detail.box("rail", Vector3(x, up + 6.15, -DEEP / 2), Vector3(0.04, 0.9, 0.04), Color(0.15, 0.13, 0.10)); b.detail.box("lamp", Vector3(x, up + 7.05, 0.52), Vector3(2.4, 0.10, 0.12), Color(1.0, 0.70, 0.34))
	for i in int(L / 5.0): var x := x0 + (i + 0.5) * 5.0; for f in 3: Landmarks.at(b, Vector3.ZERO); _to(b, w * Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0, -D))); Landmarks.arch(b, 0, 0.8 + f * 6.4, 0.05, 1.7, 4.3, PALE, VOID)
	_to(b, w)
static func _solid(b: ChunkBuilder, w: Transform3D, c: Vector3, s: Vector3) -> void: b.solids.append([w * Transform3D(Basis(), c), s])
## The wall above an open pointed arch, half width `w`.
static func _hollow(b: ChunkBuilder, t: Transform3D, at: Vector3, yaw: float, w: float, spring: float, point: float, top: float) -> void:
	_to(b, t * Transform3D(Basis(Vector3.UP, yaw), at)); var n := 8
	for i in n: var u := i * 2.0 / n - 1.0; var v := (i + 1) * 2.0 / n - 1.0; var a := _bow(u, spring, point); var c := _bow(v, spring, point); b.base.quad("stone", Vector3(u * w, a, 0), Vector3(v * w, c, 0), Vector3(v * w, top, 0), Vector3(u * w, top, 0), DARK); b.base.quad("plaster", Vector3(u * w, a - 0.02, 0.06), Vector3(v * w, c - 0.02, 0.06), Vector3(v * w, c + 0.34, 0.06), Vector3(u * w, a + 0.34, 0.06), PALE)
static func _bow(u: float, spring: float, point: float) -> float: return spring + (point - spring) * (1.0 - pow(absf(u), 1.7))
static func _vault(b: ChunkBuilder, t: Transform3D, at: Vector3, w: float, spring: float, point: float, d := 0.49) -> void:
	_to(b, t * Transform3D(Basis(), at)); var n := 8; for i in n: var u := i * 2.0 / n - 1.0; var v := (i + 1) * 2.0 / n - 1.0; var a := _bow(u, spring, point); var c := _bow(v, spring, point); b.base.quad("stone", Vector3(u * w, a, -d), Vector3(v * w, c, -d), Vector3(v * w, c, d), Vector3(u * w, a, d), DARK.darkened(0.15))
static func _gable(b: ChunkBuilder, t: Transform3D, w: float, H: float) -> void:
	_to(b, t); var h := w * 0.95; var z := 0.55; b.base.box("stone", Vector3(0, (6.6 + H) / 2, 0.2), Vector3(w, H - 6.6, 0.6), DARK.lightened(0.05), "flrd"); b.base.quad("stone", Vector3(-w / 2, H, z), Vector3(w / 2, H, z), Vector3(0, H + h, z), Vector3(0, H + h, z), DARK.lightened(0.05)); b.base.quad("stone", Vector3(w / 2, H, -3.0), Vector3(-w / 2, H, -3.0), Vector3(0, H + h, -3.0), Vector3(0, H + h, -3.0), DARK)
	b.base.quad("rooftile", Vector3(w / 2, H, z), Vector3(w / 2, H, -3.0), Vector3(0, H + h, -3.0), Vector3(0, H + h, z), ROOF); b.base.quad("rooftile", Vector3(-w / 2, H, -3.0), Vector3(-w / 2, H, z), Vector3(0, H + h, z), Vector3(0, H + h, -3.0), ROOF)
	for s in [-1, 1]: ShoreNets.bar(b.base, "plaster", Vector3(s * w / 2, H, z + 0.05), Vector3(0, H + h, z + 0.05), 0.26, PALE); b.base.lathe("plaster", Vector3(s * w / 2, H - 6.0, z), [Vector2(0.5, 0), Vector2(0.5, 7.5), Vector2(0.75, 7.8), Vector2(0.4, 8.4), Vector2(0.04, 11.5)], 8, PALE)
	for x in [-3.3, 0.0, 3.3]: Landmarks.arch(b, x, 8.0, z + 0.05, 2.0, 5.4, PALE, VOID); Landmarks.arch(b, x, 14.4, z + 0.05, 1.8, 4.8 if x != 0.0 else 6.0, PALE, VOID)
	var c := Vector3(0, H + h * 0.36, z + 0.05); for i in 16: var p := Vector3(cos(TAU * i / 16), sin(TAU * i / 16), 0); var q := Vector3(cos(TAU * (i + 1) / 16), sin(TAU * (i + 1) / 16), 0); b.detail.quad("flat", c, c + p * 1.5, c + q * 1.5, c + q * 1.5, VOID); b.detail.quad("plaster", c + p * 1.5, c + p * 1.9, c + q * 1.9, c + q * 1.5, PALE)
## A round stair tower under an onion cap.
static func _turret(b: ChunkBuilder, t: Transform3D, r: float, h: float, cap: float) -> void:
	_to(b, t); b.base.lathe("stone", Vector3.DOWN * 7.0, [Vector2(r, 0), Vector2(r, h + 3.0), Vector2(r * 1.2, h + 3.5), Vector2(r * 1.2, h + 4.1), Vector2(r * 0.9, h + 4.2), Vector2(r * 0.9, h + 7.4), Vector2(r * 1.2, h + 7.8), Vector2(r * 1.2, h + 8.2)], 12, DARK.lightened(0.08)); _solid(b, t, Vector3.UP * (h / 2 - 3.5), Vector3(r * 1.7, h + 7.0, r * 1.7))
	for y in [6.9, 13.6]: b.base.lathe("plaster", Vector3(0, y, 0), [Vector2(r, 0), Vector2(r * 1.10, 0.1), Vector2(r * 1.10, 0.45), Vector2(r, 0.55)], 12, PALE)
	b.base.lathe("plaster", Vector3.UP * (h + 1.1), [Vector2(r * 1.02, 0), Vector2(r * 1.12, cap * 0.14), Vector2(r * 1.02, cap * 0.30), Vector2(r * 0.72, cap * 0.47), Vector2(r * 0.34, cap * 0.62), Vector2(r * 0.12, cap * 0.76), Vector2(0.16, cap * 0.84), Vector2(0.03, cap * 1.15)], 14, PALE)
	for i in 6: _to(b, t * Transform3D(Basis(Vector3.UP, TAU * i / 6), Vector3.ZERO)); Landmarks.arch(b, 0, h - 3.0, r * 0.9, r * 0.46, 2.7, PALE, VOID); if i < 3: Landmarks.arch(b, 0, 8.6, r * 0.985, r * 0.34, 3.4, PALE, VOID)
## The corner: the porch with three open arches, the hall behind it and the tower with the dome.
static func _heart(b: ChunkBuilder) -> void:
	var I := Transform3D(); _to(b, I); b.base.box("stone", Vector3(0, 9.0, -3.0), Vector3(36.0, 34.0, 20.0), DARK, "fblr", true); _solid(b, I, Vector3(0, 9.0, -3.0), Vector3(36.0, 34.0, 20.0)); b.base.taper("rooftile", 26.0, 31.0, 34.6, 34.6 * 0.55, 20.0, 9.0, ROOF, ROOF.darkened(0.1))
	for y in [[6.95, 0.5], [13.6, 0.36], [20.2, 0.4], [26.1, 0.9]]: b.base.box("plaster", Vector3(0, y[0], 7.16), Vector3(36.4, y[1], 0.7), PALE, "ftd")
	for x in [-14.6, -11.6, 11.6, 14.6]: Landmarks.arch(b, x, 0.3, 7.06, 2.0, 5.2, PALE, VOID); Landmarks.arch(b, x, 7.7, 7.06, 1.8, 5.2, PALE, VOID); Landmarks.arch(b, x, 14.3, 7.06, 1.8, 5.2, PALE, VOID); Landmarks.arch(b, x, 20.8, 7.06, 1.6, 4.4, PALE, VOID)
	# the porch
	b.base.box("stone", Vector3(0, 17.3, 9.6), Vector3(17.0, 20.0, 5.2), DARK.lightened(0.03), "flr", true); b.base.box("plaster", Vector3(0, 7.3, 9.6), Vector3(17.0, 0.1, 5.2), PALE, "d"); _solid(b, I, Vector3(0, 17.3, 9.6), Vector3(17.0, 20.0, 5.2)); b.base.box("paving", Vector3(0, -3.9, 9.9), Vector3(18.0, 8.0, 6.0), PALE.darkened(0.12), "flrt"); _solid(b, I, Vector3(0, -3.9, 9.9), Vector3(18.0, 8.0, 6.0))
	b.base.quad("plaster", Vector3(-9.0, -1.5, 15.8), Vector3(9.0, -1.5, 15.8), Vector3(9.0, 0.1, 12.88), Vector3(-9.0, 0.1, 12.88), PALE.darkened(0.16)); b.solids.append([Transform3D(Basis(Vector3.RIGHT, atan2(1.6, 2.92)), Vector3(0, -0.77, 14.3)), Vector3(18.0, 0.14, 3.3)])
	for x in [-7.9, -2.75, 2.75, 7.9]: b.base.box("stone", Vector3(x, 2.5, 11.6), Vector3(1.2, 5.0, 1.2), DARK.lightened(0.08), "fblr"); _solid(b, I, Vector3(x, 2.5, 11.6), Vector3(1.2, 5.0, 1.2)); b.base.box("plaster", Vector3(x, 4.5, 11.6), Vector3(1.5, 0.35, 1.5), PALE, "fblrtd"); b.base.box("plaster", Vector3(x, 0.5, 11.6), Vector3(1.5, 0.8, 1.5), PALE, "fblrt")
	for q in [[-5.32, 1.97], [0.0, 2.15], [5.32, 1.97]]: _hollow(b, I, Vector3(q[0], 0, 12.22), 0.0, q[1], 4.7, 7.0, 7.4); _hollow(b, I, Vector3(q[0], 0, 11.0), PI, q[1], 4.7, 7.0, 7.4); _vault(b, I, Vector3(q[0], 0, 11.6), q[1], 4.7, 7.0, 0.62); _to(b, I); Landmarks.arch(b, q[0], 0.2, 7.06, 2.6, 5.4, PALE, Color(0.24, 0.13, 0.07)); b.detail.box("lamp", Vector3(q[0], 6.0, 9.4), Vector3(0.5, 0.8, 0.5), Color(1.0, 0.76, 0.42))
	for x in [-5.3, 0.0, 5.3]: Landmarks.arch(b, x, 8.4, 12.26, 3.0, 9.0 if x == 0.0 else 7.6, PALE, VOID); for k in [-0.5, 0.5]: b.detail.box("plaster", Vector3(x + k, 11.2, 12.28), Vector3(0.12, 5.6, 0.12), PALE, "flr"); 
	for x in [-5.3, -1.7, 1.7, 5.3]: Landmarks.arch(b, x, 20.0, 12.26, 1.7, 5.2, PALE, VOID)
	for y in [[7.7, 0.5], [19.2, 0.45], [27.3, 1.0]]: b.base.box("plaster", Vector3(0, y[0], 9.8), Vector3(17.6, y[1], 5.6), PALE, "flrtd")
	for s in [-1, 1]: _turret(b, Transform3D(Basis(), Vector3(s * 8.4, 0, 12.0)), 1.35, 30.0, 6.5)
	# the tower: a square stage with open arches, an eight-sided stage, the dome
	_to(b, I); var c := Vector3(0, 0, 1.5); b.base.box("stone", c + Vector3(0, 33.0, 0), Vector3(14.0, 13.0, 14.0), DARK, "fblr", true); b.base.box("plaster", c + Vector3(0, 39.6, 0), Vector3(15.0, 0.9, 15.0), PALE, "fblrtd")
	for e in 4: _to(b, Transform3D(Basis(Vector3.UP, e * PI / 2), c)); for x in [-3.9, 0.0, 3.9]: Landmarks.arch(b, x, 29.6, 7.06, 2.4, 8.2, PALE, VOID)
	for e in 4: var g := Vector3(7.0 if e % 2 else -7.0, 0, 7.0 if e > 1 else -7.0); _to(b, I); b.base.lathe("plaster", c + g + Vector3.UP * 27.0, [Vector2(1.2, 0), Vector2(1.2, 13.6), Vector2(1.6, 14.0), Vector2(1.6, 14.6), Vector2(1.1, 14.7), Vector2(1.1, 16.6), Vector2(1.5, 17.0), Vector2(1.5, 18.2), Vector2(1.1, 19.6), Vector2(0.4, 20.8), Vector2(0.05, 23.5)], 10, PALE)
	b.base.lathe("stone", c + Vector3.UP * 40.0, [Vector2(6.3, 0), Vector2(6.3, 1.2), Vector2(5.7, 1.4), Vector2(5.7, 8.4), Vector2(6.5, 9.0), Vector2(6.5, 9.8), Vector2(5.9, 9.8)], 8, DARK.lightened(0.05))
	for i in 8: _to(b, Transform3D(Basis(Vector3.UP, (i + 0.5) * TAU / 8), c)); Landmarks.arch(b, 0, 41.8, 5.7 * cos(PI / 8) + 0.06, 2.3, 5.9, PALE, VOID); b.detail.box("lamp", Vector3(0, 41.5, 5.6), Vector3(1.8, 0.12, 0.12), Color(1.0, 0.72, 0.36))
	_to(b, I); var pr := [Vector2(5.9, 0), Vector2(6.15, 1.3), Vector2(6.0, 3.0), Vector2(5.4, 5.0), Vector2(4.5, 7.0), Vector2(3.4, 8.8), Vector2(2.3, 10.2), Vector2(1.5, 11.0)]; var o := c + Vector3.UP * 49.8; b.base.lathe("plaster", o, pr, 24, PALE.darkened(0.06))
	for i in 12: var a := i * TAU / 12; var d := Vector3(sin(a), 0, cos(a)); for j in pr.size() - 1: ShoreNets.bar(b.base, "plaster", o + d * pr[j].x + Vector3.UP * pr[j].y, o + d * pr[j + 1].x + Vector3.UP * pr[j + 1].y, 0.16, PALE.lightened(0.15))
	b.base.lathe("plaster", o + Vector3.UP * 10.9, [Vector2(1.9, 0), Vector2(1.9, 0.4), Vector2(1.3, 0.5), Vector2(1.3, 3.0), Vector2(1.8, 3.3), Vector2(1.5, 4.2), Vector2(0.6, 5.6), Vector2(0.16, 6.6), Vector2(0.05, 9.4)], 10, PALE); b.base.box("lamp", o + Vector3.UP * 12.6, Vector3(2.7, 1.3, 2.7), Color(1.0, 0.76, 0.42), "fblr"); _solid(b, I, c + Vector3.UP * 38.0, Vector3(13.0, 30.0, 13.0))
