class_name Plot
## The ground of everything that is placed on free land: temples, mosques, churches, stands, fairs, companies.
## One place for the three questions that decide whether something may stand somewhere: is a house in the way,
## can a person walk from its gate to the street, and is the ground level enough. The street builder asks here too,
## so that no garden wall, stall or tree is put before a gate.
const STEP := 1.0
## Is any house closer to c than r? Looks at whole walls, not only at corners, and at houses that hold c inside them.
static func house(P: Place, c: Vector2, r: float) -> bool:
	var g := Nav._grid(P); var seen := {}
	for x in range(floori((c.x - r) / Nav.CELL), floori((c.x + r) / Nav.CELL) + 1):
		for z in range(floori((c.y - r) / Nav.CELL), floori((c.y + r) / Nav.CELL) + 1):
			var l = g.get(Vector2i(x, z)); if l == null: continue
			for i: int in l:
				if seen.has(i): continue
				seen[i] = 1; var q := Nav._poly(P, i); if Geometry2D.is_point_in_polygon(c, q): return true
				for k in q.size(): if Geometry2D.get_closest_point_to_segment(c, q[k], q[(k + 1) % q.size()]).distance_squared_to(c) < r * r: return true
	return false
static func _shut(P: Place, q: Vector2, wide: float, block: Array) -> bool:
	for b in block: if b[0].distance_squared_to(q) < b[1] * b[1]: return true
	if P.sea and P.height(q.x, q.y) < 0.25: return true
	return house(P, q, wide)
static func _steep(P: Place, a: Vector2, b: Vector2) -> bool: return absf(P.height(a.x, a.y) - P.height(b.x, b.y)) > a.distance_to(b) * 0.8
## The way on foot from a gate to the nearest street, as points; empty when there is none. block: [place, radius] of what else stands there.
static func way(P: Place, from: Vector3, block := [], cap := 1500) -> PackedVector2Array:
	var a := Vector2(from.x, from.z); var o := PackedVector2Array(); if P.on_road(from, 0.0): o.append(a); return o
	var e := P.nearest(from, 8, 2); if e[0] < 0 or e[2] > 120.0: return o
	var m: Vector3 = P.along(e[0], e[1])[0]; var g := Vector2(m.x, m.z); var L := a.distance_to(g); var ok := true; var n := maxi(1, ceili(L / STEP)); var last := a
	for i in n + 1:
		var q := a.lerp(g, float(i) / n); if P.on_road(Vector3(q.x, 0, q.y), -0.3): o.append(a); o.append(q); return o
		if _shut(P, q, 1.1, block) or _steep(P, last, q): ok = false; break
		last = q
	if ok: o.append(a); o.append(g); return o
	# round the corners: best first over squares of one metre
	var open := {}; var from_ := {}; var done := {}; var s := Vector2i.ZERO; open[s] = L; var heap: Array = [[L, s]]
	while heap.size() > 0 and done.size() < cap:
		var best := 0; for i in heap.size(): if heap[i][0] < heap[best][0]: best = i
		var c: Vector2i = heap[best][1]; heap[best] = heap[-1]; heap.pop_back(); if done.has(c): continue
		done[c] = 1; var q := a + Vector2(c)
		if P.on_road(Vector3(q.x, 0, q.y), -0.3):
			var back := [q]; while from_.has(c): c = from_[c]; back.append(a + Vector2(c))
			back.reverse(); for i in back.size(): if i == 0 or i == back.size() - 1 or (back[i] - back[i - 1]).dot((back[i + 1] - back[i]).orthogonal()) != 0.0: o.append(back[i])
			return o
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
			var k := c + d; if done.has(k) or open.has(k): continue
			var w := a + Vector2(k); if _shut(P, w, 0.8, block) or _steep(P, q, w): open[k] = INF; continue
			open[k] = 1.0; from_[k] = c; heap.append([w.distance_to(g) + 0.25 * k.length(), k])
	return o
## The ground of a site becomes level where that harms nobody: never beside a street or under the wall of a house. Gives back its height.
static func level(P: Place, c: Vector3, r: float) -> float:
	var N := P.N; var sum := 0.0; var n := 0; var L: Array[int] = []; var lim := P.G * 1.45
	for x in range(maxi(0, floori((c.x - r + P.R) / P.G)), mini(N - 1, ceili((c.x + r + P.R) / P.G)) + 1):
		for z in range(maxi(0, floori((c.z - r + P.R) / P.G)), mini(N - 1, ceili((c.z + r + P.R) / P.G)) + 1):
			var q := Vector2(x * P.G - P.R, z * P.G - P.R); if q.distance_to(Vector2(c.x, c.z)) > r + 1.0: continue
			sum += P.h[z * N + x]; n += 1; if not P.on_road(Vector3(q.x, 0, q.y), lim) and not house(P, q, lim): L.append(z * N + x)
	if n == 0: return P.height(c.x, c.z)
	var y := sum / n; for i in L: P.h[i] += clampf(y - P.h[i], -1.8, 1.8)
	return y
static func highest(P: Place, c: Vector3, yaw: float, hx: float, hz: float) -> float:
	var B := Basis(Vector3.UP, yaw); var y := -INF; var nx := maxi(2, ceili(hx)); var nz := maxi(2, ceili(hz))
	for i in nx + 1: for k in nz + 1: var v := B * Vector3(lerpf(-hx, hx, float(i) / nx), 0, lerpf(-hz, hz, float(k) / nz)); y = maxf(y, P.height(c.x + v.x, c.z + v.z))
	return y
static func lowest(P: Place, c: Vector3, yaw: float, hx: float, hz: float) -> float:
	var B := Basis(Vector3.UP, yaw); var y := INF; var nx := maxi(2, ceili(hx)); var nz := maxi(2, ceili(hz))
	for i in nx + 1: for k in nz + 1: var v := B * Vector3(lerpf(-hx, hx, float(i) / nx), 0, lerpf(-hz, hz, float(k) / nz)); y = minf(y, P.height(c.x + v.x, c.z + v.z))
	return y

# --- what the street builder has to leave alone ---------------------------------------------------------------------
## P.head.plots: [x, z, radius] of every site; P.head.ways: [ax, az, bx, bz] of the paths from their gates to the street.
static func settle(P: Place, L: Array, W: Array) -> void:
	var o := []; for q in L: o.append([q[0].x, q[0].z, q[1]])
	var w := []; for l: PackedVector2Array in W: for i in range(1, l.size()): w.append([l[i - 1].x, l[i - 1].y, l[i].x, l[i].y])
	P.put("plots", o); P.put("ways", w); var gone := []
	for i in range(0, P.trees.size(), 5):      # no tree in the middle of a way
		if P.trees[i + 4] <= 0: continue
		for q in w: if absf(P.trees[i] - q[0]) < 130 and absf(P.trees[i + 2] - q[1]) < 130 and Geometry2D.get_closest_point_to_segment(Vector2(P.trees[i], P.trees[i + 2]), Vector2(q[0], q[1]), Vector2(q[2], q[3])).distance_to(Vector2(P.trees[i], P.trees[i + 2])) < 1.3: gone.append(i); break
	P.fell(gone)
static func near_chunk(P: Place, c: Vector3) -> Array:
	var h := P.CH / 2 + 12.0; var A := []; var B := []; var L: Array = P.head["plots"]; var W: Array = P.head["ways"]
	for q: Array in L: if absf(q[0] - c.x) < h + q[2] and absf(q[1] - c.z) < h + q[2]: A.append(q)
	for q: Array in W: if minf(q[0], q[2]) < c.x + h and maxf(q[0], q[2]) > c.x - h and minf(q[1], q[3]) < c.z + h and maxf(q[1], q[3]) > c.z - h: B.append(q)
	return [A, B]
static func keep(L: Array, x: float, z: float) -> bool:
	for q in L[0]: if (q[0] - x) * (q[0] - x) + (q[1] - z) * (q[1] - z) < q[2] * q[2]: return true
	for q in L[1]: if Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(q[0], q[1]), Vector2(q[2], q[3])).distance_squared_to(Vector2(x, z)) < 2.2: return true
	return false
