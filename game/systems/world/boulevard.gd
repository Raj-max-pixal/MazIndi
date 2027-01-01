class_name Boulevard extends Object
## The big roads of a city have two carriageways. Where they run side by side there is a planted strip between them: kerb stones in black and yellow, earth,
## flower bushes, palms and lamps with two arms. It stops at junctions, at crossings for people, and wherever another street passes.
const STEP := 4.0
const PIECE := 4.0
## Worked out once while the place loads: P.mid[edge] = [[along the edge, how far right of its middle, half width, draw it here], ...]
static func plan(P: Place) -> void:
	P.mid.clear(); P.slim.clear(); if not P.head.kind in ["city", "town"]: return
	var big := {}; for e in P.elen.size(): if _big(P, e): big[e] = true
	var cells := {}
	for e: int in big:
		var o := []; var s := STEP / 2
		while s < P.elen[e]:
			var q := _beside(P, e, s, big, cells); if q.size() > 0: o.append([s, q[0], q[1], e < int(q[2])])
			s += STEP
		if o.size() > 2: P.mid[e] = o
		if o.size() > 2: P.slim[e] = P.ewidth(e) / 2; for q in o: P.slim[e] = minf(P.slim[e], float(q[1]) - float(q[2]))
static func _big(P: Place, e: int) -> bool: return P.eoneway(e) and P.ecls(e) <= 2 and P.ewidth(e) >= 9.0 and not P.ebridge(e)
## The carriageway for the other direction, to the right of this point: [middle of the strip, half width, edge], or nothing.
static func _beside(P: Place, e: int, s: float, big: Dictionary, cells: Dictionary) -> Array:
	for end in 2: if (s if end == 0 else P.elen[e] - s) < 11.5 and P.nodes[P.enode(e, end)].size() > 2: return []
	var a := P.along(e, s); var t := Vector2(a[1].x, a[1].z).normalized(); var n := Vector2(-t.y, t.x); var c := Vector2(a[0].x, a[0].z); var w := P.ewidth(e) / 2; var best := INF; var x_ := -1; var k0 := Vector2i(floori(c.x / 50), floori(c.y / 50)); var k1 := Vector2i(floori((c.x + n.x * 14.0) / 50), floori((c.y + n.y * 14.0) / 50)); var key := [k0, k1]
	if not cells.has(key):
		var l := {}; for k in key: for x: int in P.grid.get(k, []): if P.ecls(x) <= 8: l[x] = true
		cells[key] = l.keys()
	var near: Array = cells[key]
	for x: int in near:
		if x == e or not big.has(x): continue
		var q := _foot(P, x, c, n); if q == INF or q < 8.0 or q > w + P.ewidth(x) / 2 + 14.0 or q > best: continue
		if _dir(P, x, c + n * q).dot(t) < -0.9: best = q; x_ = x
	if x_ < 0: return []
	var gap := best - w - P.ewidth(x_) / 2; var mid := (w + best - P.ewidth(x_) / 2) / 2; var half := clampf(gap / 2 - 0.15, 0.6, 2.4); var m := c + n * mid
	if absf(P.height(m.x, m.y) - (a[0] as Vector3).y) > 0.9: return []
	for x: int in near:      # another street passes here
		if x == x_ or x == e: continue
		var d := _far(P, x, m); if d < P.ewidth(x) / 2 + half + 2.2 and not (big.has(x) and absf(_dir(P, x, m).dot(t)) > 0.95): return []
	return [mid, half, x_]
static func _foot(P: Place, x: int, c: Vector2, n: Vector2) -> float:      # where the line to the right meets street x
	var o := P.ei[x * 8 + 2]; var b := INF
	for i in range(o, o + P.ei[x * 8 + 3] - 1):
		var h = Geometry2D.segment_intersects_segment(c + n * 0.5, c + n * 46.0, Vector2(P.ep[i].x, P.ep[i].z), Vector2(P.ep[i + 1].x, P.ep[i + 1].z)); if h != null: b = minf(b, (h as Vector2).distance_to(c))
	return b
static func _far(P: Place, x: int, m: Vector2) -> float:
	var o := P.ei[x * 8 + 2]; var b := INF; for i in range(o, o + P.ei[x * 8 + 3] - 1): b = minf(b, Geometry2D.get_closest_point_to_segment(m, Vector2(P.ep[i].x, P.ep[i].z), Vector2(P.ep[i + 1].x, P.ep[i + 1].z)).distance_to(m))
	return b
static func _dir(P: Place, x: int, m: Vector2) -> Vector2:
	var o := P.ei[x * 8 + 2]; var b := INF; var d := Vector2.ZERO
	for i in range(o, o + P.ei[x * 8 + 3] - 1): var A := Vector2(P.ep[i].x, P.ep[i].z); var B := Vector2(P.ep[i + 1].x, P.ep[i + 1].z); var l := Geometry2D.get_closest_point_to_segment(m, A, B).distance_to(m); if l < b: b = l; d = (B - A).normalized()
	return d
## The strip beside edge e at s: [middle, half width], or nothing. Cheap: the rows lie STEP apart.
static func at(P: Place, e: int, s: float) -> Array:
	if not P.mid.has(e): return []
	var L: Array = P.mid[e]; var i := clampi(int((s - float(L[0][0])) / STEP + 0.5), 0, L.size() - 1)
	while i > 0 and float(L[i][0]) > s + STEP: i -= 1
	return [L[i][1], L[i][2]] if absf(float(L[i][0]) - s) <= STEP else []
## How far right of its middle a carriageway is free, the same along the whole street so that nobody swerves.
static func room(P: Place, e: int) -> float: return P.slim.get(e, P.ewidth(e) / 2)
static func twin(P: Place, e: int) -> bool: return P.mid.has(e)
# --- drawing ------------------------------------------------------------------------------------------------------
static func lanes(b: ChunkBuilder, e: int, L: float, w: float) -> void:
	if not b.P.eoneway(e) or w < 9.0 or b.P.ecls(e) > 2: return
	var n := 3 if w >= 12.0 else 2; var s := 12.0
	while s < L - 12.0:
		if b._in(b.P.along(e, s)[0] - b.O): for k in range(1, n): b._dash(e, s, 3.0, -w / 2 + w * k / n, 0.07, Color(0.84, 0.82, 0.76))
		s += 9.0
static func draw(b: ChunkBuilder, e: int) -> void:
	if not b.P.mid.has(e): return
	var ya := Color(0.93, 0.68, 0.04); var bl := Color(0.05, 0.05, 0.055); var k := -1; var L: Array = b.P.mid[e]
	for q in L:
		k = int(float(q[0]) / STEP); if not q[3]: continue
		var c := _at(b, e, q[0], q[1]); if not b._in(c[0]): continue
		var h: float = q[2]; var P0 := _at(b, e, q[0] - PIECE / 2, q[1]); var P1 := _at(b, e, q[0] + PIECE / 2, q[1]); var far := Vector3.UP * 0.24
		for sd: float in [1.0, -1.0]:
			for j in 2:
				var A: Vector3 = (P0[0] as Vector3).lerp(P1[0], j * 0.5); var B: Vector3 = (P0[0] as Vector3).lerp(P1[0], j * 0.5 + 0.5); var n: Vector3 = (P0[1] as Vector3).lerp(P1[1], 0.5).normalized() * sd * h; var i := n * (1.0 - 0.16 / h); var col := ya if (k * 2 + j) % 2 else bl; var dn := Vector3.DOWN * 0.10
				var f := [A + n + dn, B + n + dn, B + n + far, A + n + far]; var g := [A + n + far, B + n + far, B + i + far, A + i + far]
				if sd > 0: b.base.quad("paint", f[1], f[0], f[3], f[2], col); b.base.quad("paint", g[1], g[0], g[3], g[2], col)
				else: b.base.quad("paint", f[0], f[1], f[2], f[3], col); b.base.quad("paint", g[0], g[1], g[2], g[3], col)
		var n0: Vector3 = P0[1] * (h - 0.14); var n1: Vector3 = P1[1] * (h - 0.14); var u := Vector3.UP * 0.20; b.base.quad("dirt", P0[0] + n0 + u, P0[0] - n0 + u, P1[0] - n1 + u, P1[0] + n1 + u, Color(0.52, 0.36, 0.25))
		for end in 2: if not _row(L, float(q[0]) + (PIECE if end else -PIECE)):      # a closed end
			var Z: Vector3 = (P1 if end else P0)[0]; var z: Vector3 = (P1 if end else P0)[1] * h; var d := Vector3.DOWN * 0.1; if end: b.base.quad("paint", Z + z + d, Z - z + d, Z - z + far, Z + z + far, ya)
			else: b.base.quad("paint", Z - z + d, Z + z + d, Z + z + far, Z - z + far, ya)
		var t: Vector3 = P1[0] - P0[0]; b.base.xf = Transform3D(Basis(Vector3.UP, atan2(t.x, t.z)), c[0]); b.solid(Vector3(0, 0.2, 0), Vector3(h * 2, 0.5, PIECE)); b.base.xf = Transform3D()
		var g0: Vector3 = c[0] + Vector3.UP * 0.18; var v := hash(e * 7 + k); var spot := k % 8
		if spot == 4: b.add("lamp", g0, atan2(c[1].x, c[1].z), 1); b.add("lamp", g0, atan2(-c[1].x, -c[1].z), 1); for sd in [1.0, -1.0]: b.lights.append(b.O + g0 + Vector3(0, 6.1, 0) + (c[1] as Vector3) * sd * 1.7)
		elif spot == 0 or h > 1.6 and spot in [2, 6]: var z := 0.72 + 0.03 * (v % 7); var gr := b._green(v % 50); b.add("palm", g0, v % 6, z, gr, Vector3(0.35, 3, 0.35)); b.add("far_palm", g0, v % 6, z, gr)
		for x in [-1.2, 1.2]: b.add(["hibiscus", "jasmine", "hibiscus", "marigold"][(k / 6) % 4], g0 + t.normalized() * x + (c[1] as Vector3) * (h - 0.6) * (0.5 if x > 0 else -0.5), v % 5 + x, 0.80 + 0.05 * (v % 5))
static func _row(L: Array, s: float) -> bool: return L.any(func(q): return absf(float(q[0]) - s) < 0.5)
static func _at(b: ChunkBuilder, e: int, s: float, mid: float) -> Array:
	var a := b.P.along(e, s); var n: Vector3 = (a[1] as Vector3).cross(Vector3.UP).normalized(); var p: Vector3 = a[0] + n * mid - b.O; p.y = b.H(p.x, p.z); return [p, n]
