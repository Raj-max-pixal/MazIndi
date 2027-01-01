class_name SeaRoad extends Object
## Where a wide street of a town runs right beside the sea: a broad walk of pale stone, a long low wall to sit on, and grey four-legged concrete blocks
## that break the waves. Found from the map itself, nothing is placed by hand.
const STEP := 4.0
const IN := 2.35                 # the footpath of the street ends here, metres beside the road
const OUT := 8.6                 # outer face of the wall
const WALL := 1.15
const HIGH := 0.50
## P.shore[edge] = [side, first metre, last metre], one or two rows
static func plan(P: Place) -> void:
	P.shore.clear(); if not P.sea or not P.head.kind in ["city", "town"]: return
	for e in P.elen.size():
		if P.ebridge(e) or P.ecls(e) < 1 or P.ecls(e) > 4 or not P.epaved(e) or P.ewidth(e) < 6.5 or P.elen[e] < 24.0: continue
		for sd: float in [-1.0, 1.0]:
			var a := -1.0; var s := STEP / 2; var L := P.elen[e]; var miss := 0
			while s < L + STEP:
				var ok := s < L and _good(P, e, s, sd)
				if ok: miss = 0
				elif a >= 0.0 and s < L and _clear(P, e, s, sd) and miss < 9: miss += 1; ok = true      # the water bends away for a few steps: the walk goes on
				if ok and a < 0.0: a = s - STEP / 2
				elif not ok and a >= 0.0:
					if s - a > 30.0: if not P.shore.has(e): P.shore[e] = []
					if s - a > 30.0: P.shore[e].append([sd, a, minf(s - STEP / 2, L)])
					a = -1.0
				s += STEP
static func _good(P: Place, e: int, s: float, sd: float) -> bool:
	var a := P.along(e, s); var n: Vector3 = (a[1] as Vector3).cross(Vector3.UP).normalized() * sd; var f: Vector3 = a[0] + n * (P.ewidth(e) / 2 + 27.0); if P.height(f.x, f.z) > -0.6 or not _clear(P, e, s, sd): return false
	for b in P.head.get("civic", []) + P.head.get("own", []): if Vector2(b[0] - f.x, b[2] - f.z).length() < 30.0 + Vector2(b[5], b[6]).length(): return false
	for l in P.head.get("landmarks", []): if Vector2(l.p[0] - f.x, l.p[2] - f.z).length() < 90.0: return false
	return true
static func _clear(P: Place, e: int, s: float, sd: float) -> bool:
	var a := P.along(e, s); var n: Vector3 = (a[1] as Vector3).cross(Vector3.UP).normalized() * sd; var w := P.ewidth(e) / 2; var y := P.height(a[0].x, a[0].z); if y < 1.0 or y > 5.0: return false
	for d in [IN + 1.0, 6.0, OUT + 1.0]:
		var p: Vector3 = a[0] + n * (w + d); if absf(P.height(p.x, p.z) - y) > 1.9 or Nav.at(P, p) >= 0 or P.on_road(p, 0.6, e): return false
	return true
static func at(P: Place, e: int, s: float, sd: float) -> bool:
	if P.shore.has(e): for r in P.shore[e]: if r[0] == sd and s >= r[1] and s <= r[2]: return true
	return false
# --- drawing -------------------------------------------------------------------------------------------------------
static func _row(b: ChunkBuilder, e: int, s: float, sd: float) -> Array:      # [edge of the road, outwards, height of the walk]
	var a := b.P.along(e, s); var n: Vector3 = (a[1] as Vector3).cross(Vector3.UP).normalized() * sd; var p: Vector3 = a[0] + n * (b.P.ewidth(e) / 2) - b.O; var q := p + n * 1.2; p.y = maxf(b.H(p.x, p.z), b.H(q.x, q.z)) + 0.145; return [p, n]
static func draw(b: ChunkBuilder, e: int) -> void:
	if not b.P.shore.has(e): return
	for r in b.P.shore[e]:
		var sd: float = r[0]; var s: float = r[1]; var k := int(s / STEP)
		while s < float(r[2]) - 0.1:
			var s1 := minf(s + STEP, r[2]); if b._in(_row(b, e, (s + s1) / 2, sd)[0]): _piece(b, _row(b, e, s, sd), _row(b, e, s1, sd), sd, k, s <= float(r[1]) + 0.01, s1 >= float(r[2]) - 0.01)
			s = s1; k += 1
## One side of something long: the four corners in the order that faces outwards on both sides of the street.
static func _q(b: ChunkBuilder, sd: float, m: String, A: Vector3, B: Vector3, C: Vector3, D: Vector3, c: Color, uv := Rect2(0, 0, 1, 1)) -> void:
	if sd < 0.0: b.base.quad(m, A, B, C, D, c, Color(0, 0, 0, 0), uv)
	else: b.base.quad(m, B, A, D, C, c, Color(0, 0, 0, 0), uv)
static func _piece(b: ChunkBuilder, A: Array, B: Array, sd: float, k: int, first: bool, last: bool) -> void:
	var a: Vector3 = A[0]; var c: Vector3 = B[0]; var na: Vector3 = A[1]; var nc: Vector3 = B[1]; var up := Vector3.UP; var stone := Color(0.80, 0.76, 0.69); var con := Color(0.74, 0.71, 0.66).darkened(0.04 * (k % 3))
	var i0 := OUT - WALL; var pt := func(o: bool, d: float, h: float) -> Vector3: return (c + nc * d if o else a + na * d) + up * h
	_q(b, sd, "paving", pt.call(false, IN, 0.0), pt.call(true, IN, 0.0), pt.call(true, i0, 0.0), pt.call(false, i0, 0.0), stone)
	_q(b, sd, "concrete", pt.call(false, i0, 0.0), pt.call(true, i0, 0.0), pt.call(true, i0, HIGH), pt.call(false, i0, HIGH), con)
	_q(b, sd, "concrete", pt.call(false, i0, HIGH), pt.call(true, i0, HIGH), pt.call(true, OUT, HIGH), pt.call(false, OUT, HIGH), con.lightened(0.12))
	_q(b, sd, "concrete", pt.call(true, OUT, -3.2), pt.call(false, OUT, -3.2), pt.call(false, OUT, HIGH), pt.call(true, OUT, HIGH), con.darkened(0.10))
	if first: _q(b, sd, "concrete", pt.call(false, OUT, -3.0), pt.call(false, IN, -3.0), pt.call(false, IN, 0.0), pt.call(false, OUT, 0.0), con); _q(b, sd, "concrete", pt.call(false, OUT, 0.0), pt.call(false, i0, 0.0), pt.call(false, i0, HIGH), pt.call(false, OUT, HIGH), con)
	if last: _q(b, sd, "concrete", pt.call(true, IN, -3.0), pt.call(true, OUT, -3.0), pt.call(true, OUT, 0.0), pt.call(true, IN, 0.0), con); _q(b, sd, "concrete", pt.call(true, i0, 0.0), pt.call(true, OUT, 0.0), pt.call(true, OUT, HIGH), pt.call(true, i0, HIGH), con)
	var t := c - a; var L := t.length(); var yaw := atan2(na.x, na.z); var m := (a + c) / 2; var n := (na + nc).normalized(); var K: Transform3D = b.base.xf
	b.base.xf = Transform3D(Basis(up, yaw), m); b.solid(Vector3(0, -1.0, (IN + i0) / 2), Vector3(L + 0.1, 2.0, i0 - IN)); b.solid(Vector3(0, (HIGH - 3.0) / 2, OUT - WALL / 2), Vector3(L + 0.1, HIGH + 3.0, WALL)); b.base.xf = K
	var v := absi(hash([k, sd, int(m.x), int(m.z)])); var w := b.O + m
	if k % 2 == 0: for z in 1 + (v / 5) % 3: b.spots.append(["sea", w + n * (OUT - 0.16 if v % 2 else i0 + 0.18) + t.normalized() * (z * 0.72 - 0.7), yaw if v % 2 else yaw + PI, v])      # kept for those who come every evening, see SeaFolk
	if k % 4 == 1: b.spots.append(["bench", w + n * (OUT - 0.16 if v % 2 else i0 + 0.18), yaw if v % 2 else yaw + PI])      # some look at the sea, some at the street
	for row in 7:
		for j in 2:
			var h := absi(hash([v, row, j])); var d := OUT + 1.25 + row * 2.05 + (h % 7) * 0.06; var p := m + n * d + t.normalized() * ((j - 0.5) * 2.1 + (row % 2) * 1.0 - 0.5); var g := b.H(p.x, p.z); if g < -2.2: continue
			b.add(["tetrapod", "tetrapod_b"][h % 2], Vector3(p.x, maxf(g, -1.2) + 0.35 + (0.45 if row == 0 else 0.0), p.z), h % 628 / 100.0, 0.92 + (h % 9) * 0.03, Color(1, 1, 1).darkened(0.05 * (h % 5)), Vector3(1.4, 1.5, 1.4) if row < 2 else Vector3.ZERO)
	if k % 8 == 3: b.add("lamp", m + n * (i0 - 0.35), yaw + PI, 1, Color.WHITE, Vector3(0.2, 3, 0.2)); b.lights.append(w + n * (i0 - 2.0) + Vector3(0, 6.1, 0))
## A block with four thick legs, as they lie at every harbour.
static func tetrapod(b: MeshBuilder, turned: bool) -> void:
	var R := Basis.from_euler(Vector3(1.05, 0.4, 0.5)) if turned else Basis(); var c := Color(0.50, 0.49, 0.47); var legs := [Vector3.UP]; for i in 3: var a := i * TAU / 3; legs.append(Vector3(cos(a) * 0.943, -0.333, sin(a) * 0.943))
	for l: Vector3 in legs: var d := (R * l).normalized(); b.xf = Transform3D(Basis(Quaternion(Vector3.UP, d)) if d.y > -0.999 else Basis(Vector3.RIGHT, PI), Vector3.ZERO); b.lathe("concrete", Vector3.ZERO, [Vector2(0.50, 0.0), Vector2(0.34, 1.16), Vector2(0.26, 1.24), Vector2(0.0, 1.24)], 8, c.lightened(0.10 * maxf(0.0, d.y)).darkened(0.25 * maxf(0.0, -d.y)))
	b.xf = Transform3D()
