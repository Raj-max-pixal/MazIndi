class_name RailOver extends Object
## Bridges over the railway. In the map data nearly every road bridge lies only one to three metres above the rails, so the trains drove through its deck.
## Where there is length enough the whole bridge rises: a ramp at each end, and room for a train below. Where the street is too short for a ramp
## it crosses the track on the level, and RailGate puts its arms and its keeper there.
const CLEAR := 6.3                  # from the rails to the road above: 5.6 m of air and the deck
const SLOPE := 0.085
const STEEP := 0.13                  # short bridges, mostly over a canal with the rails beside it
const TIGHT := 5.6
const PIECE := 6.0
## The places where a street of the given list crosses a rail: street -> [[metres along it, height of the rail], ...]
static func crossings(P: Place, want: Dictionary) -> Dictionary:
	var out := {}
	for l in P.head.get("rails", []):
		if l.k == "metro": continue
		for i in range(3, l.p.size() - 2, 3):
			var a := Vector2(l.p[i - 3], l.p[i - 1]); var b := Vector2(l.p[i], l.p[i + 2]); var L := a.distance_to(b); var seen := {}
			for k in ceili(L / 25.0) + 1:
				var q := a.lerp(b, minf(1.0, k * 25.0 / maxf(L, 0.01))); var c := Vector2i(floori(q.x / 50), floori(q.y / 50))
				for x in [-1, 0, 1]: for z in [-1, 0, 1]: for e in P.grid.get(c + Vector2i(x, z), []): if want.has(e): seen[e] = true
			for e in seen:
				var o := P.ei[e * 8 + 2]; var s := 0.0
				for j in range(o, o + P.ei[e * 8 + 3] - 1):
					var c := Vector2(P.ep[j].x, P.ep[j].z); var d := Vector2(P.ep[j + 1].x, P.ep[j + 1].z); var m := c.distance_to(d); var x = Geometry2D.segment_intersects_segment(a, b, c, d)
					if x != null:
						if not out.has(e): out[e] = []
						out[e].append([s + c.distance_to(x), lerpf(l.p[i - 2], l.p[i + 1], a.distance_to(x) / maxf(L, 0.01)), x, lerpf(P.ep[j].y, P.ep[j + 1].y, c.distance_to(x) / maxf(m, 0.01))])
					s += m
	return out
static func flat_len(P: Place, e: int) -> float:
	var o := P.ei[e * 8 + 2]; var s := 0.0; for j in range(o, o + P.ei[e * 8 + 3] - 1): s += Vector2(P.ep[j].x - P.ep[j + 1].x, P.ep[j].z - P.ep[j + 1].z).length()
	return s
static func plan(P: Place) -> void:
	if P.head.get("rails", []).is_empty(): return
	var all := {}; for e in P.elen.size(): if P.ebridge(e): all[e] = true
	if all.is_empty(): return
	var X := crossings(P, all)
	if _pass(P, all, X, SLOPE, CLEAR, false): return
	_pass(P, all, X, STEEP, TIGHT, true)      # what is left: shorter, so steeper
## One go over all bridges that are still too low. True when nothing is left to do.
static func _pass(P: Place, want: Dictionary, X: Dictionary, slope: float, clear: float, last: bool) -> bool:
	# how high the deck can be at every joint: the street at the ends is where it is, from there it may climb
	var cap := {}; var todo := []
	for e in want: for k in 2:
		var nd := P.enode(e, k); if cap.has(nd): continue
		var o := P.ei[e * 8 + 2]; var p := P.ep[o if k == 0 else o + P.ei[e * 8 + 3] - 1]; var ends := true
		for q in P.nodes[nd]: if not P.ebridge(q / 2) and P.ecls(q / 2) <= 11: ends = false
		var free: bool = ends and (P.nodes[nd].size() > 1 or maxf(absf(p.x), absf(p.z)) > P.R - 12.0)
		cap[nd] = INF if free else p.y; if not free: todo.append(nd)
	while todo.size() > 0:
		var nd: int = todo.pop_back()
		for q in P.nodes[nd]:
			var e: int = q / 2; if not want.has(e): continue
			var other := P.enode(e, 1 - q % 2); var y: float = cap[nd] + flat_len(P, e) * slope; if y < cap[other] - 0.01: cap[other] = y; todo.append(other)
	var need := {}; var up := []; var left := {}; var sink := []
	for e in X.keys():
		if not want.has(e): continue
		var L := flat_len(P, e); var can := true; var low := false
		for c in X[e]:
			if minf(cap[P.enode(e, 0)] + c[0] * slope, cap[P.enode(e, 1)] + (L - c[0]) * slope) < c[1] + clear - 0.7: can = false
			if c[3] - c[1] < clear - 0.5: low = true
		if not low: continue
		if can: up.append(e)
		elif last and P.edges_wet(e): sink.append(e)
		else: left[e] = true
	for e in up: for c in X[e]: need[c[2]] = c[1] + clear
	if last: for e in left: level(P, e); want.erase(e)      # no room for a ramp: across the rails on the level
	var group := {}; var open := up.duplicate(); for e in open: group[e] = true      # joined bridges rise together
	while open.size() > 0:
		var e: int = open.pop_back(); for k in 2: for q in P.nodes[P.enode(e, k)]: if want.has(q / 2) and not left.has(q / 2) and not group.has(q / 2): group[q / 2] = true; open.append(q / 2)
	for e in group: rise(P, e, cap, need, slope)
	for e in sink: down(P, e, X[e]); X.erase(e)
	for e in up: X.erase(e)
	return left.is_empty()
## Over a canal there is no ground to lie on: the deck comes down to the rails and crosses them at their own height.
static func down(P: Place, e: int, C: Array) -> void:
	var o := P.ei[e * 8 + 2]; var n := P.ei[e * 8 + 3]; var pts := PackedVector3Array()
	for i in range(o, o + n - 1):
		var m := maxi(1, ceili(P.ep[i].distance_to(P.ep[i + 1]) / 4.0)); for k in m + int(i == o + n - 2):
			var p := P.ep[i].lerp(P.ep[i + 1], float(k) / m); var w := 1.0; var y := p.y
			for c in C: var d: float = Vector2(p.x, p.z).distance_to(c[2]); var t := smoothstep(22.0, 5.0, d); if 1.0 - t < w: w = 1.0 - t; y = c[1] + 0.06
			p.y = lerpf(y, p.y, w); pts.append(p)
	_put(P, e, pts); P.sunk[e] = true
## The street lies on the ground again.
static func level(P: Place, e: int) -> void:
	var o := P.ei[e * 8 + 2]; var n := P.ei[e * 8 + 3]; var pts := PackedVector3Array()
	for i in range(o, o + n - 1):
		var m := maxi(1, ceili(P.ep[i].distance_to(P.ep[i + 1]) / PIECE)); for k in m: var p := P.ep[i].lerp(P.ep[i + 1], float(k) / m); p.y = P.height(p.x, p.z) + 0.05; pts.append(p)
	var z := P.ep[o + n - 1]; z.y = P.height(z.x, z.z) + 0.05; pts.append(z); _put(P, e, pts); P.ei[e * 8 + 6] &= ~1; P.flats[e] = true
static func rise(P: Place, e: int, cap: Dictionary, need: Dictionary, slope: float) -> void:
	var o := P.ei[e * 8 + 2]; var n := P.ei[e * 8 + 3]; var L := flat_len(P, e); var a: float = cap[P.enode(e, 0)]; var b: float = cap[P.enode(e, 1)]; var pts := PackedVector3Array(); var s := 0.0
	for i in range(o, o + n - 1):
		var l := Vector2(P.ep[i].x - P.ep[i + 1].x, P.ep[i].z - P.ep[i + 1].z).length(); var m := maxi(1, ceili(l / PIECE)); for k in m + int(i == o + n - 2): pts.append(_up(P.ep[i].lerp(P.ep[i + 1], float(k) / m), minf(a + (s + l * k / m) * slope, b + (L - s - l * k / m) * slope), need, slope))
		s += l
	for r in 2:      # no corner at the foot and at the top of the ramp
		var q := pts.duplicate(); for i in range(1, pts.size() - 1): q[i].y = (pts[i - 1].y + pts[i].y * 2.0 + pts[i + 1].y) / 4.0
		pts = q
	_put(P, e, pts)
static func _up(p: Vector3, most: float, need: Dictionary, slope: float) -> Vector3:
	var y := p.y; for x in need: y = maxf(y, need[x] + 0.25 - maxf(0.0, Vector2(p.x, p.z).distance_to(x) - 9.0) * slope)
	p.y = maxf(p.y, minf(y, most)); return p
static func _put(P: Place, e: int, pts: PackedVector3Array) -> void:
	P.ei[e * 8 + 2] = P.ep.size(); P.ei[e * 8 + 3] = pts.size(); P.ep.append_array(pts)
	for q in pts: var c := Vector2i(floori(q.x / 50), floori(q.z / 50)); if not P.grid.has(c): P.grid[c] = PackedInt32Array([e])
	for q in pts: var c := Vector2i(floori(q.x / 50), floori(q.z / 50)); if not e in P.grid[c]: P.grid[c].append(e)
	var l := 0.0; for i in range(1, pts.size()): l += pts[i].distance_to(pts[i - 1])
	P.elen[e] = maxf(l, 0.1); for k in 2: P.npos[P.enode(e, k)] = pts[0 if k == 0 else pts.size() - 1]
## Is there a rail within so many metres of this point? Piers keep off it.
static func rail(P: Place, p: Vector3, margin: float) -> bool:
	for l in P.head.get("rails", []):
		if l.k == "metro": continue
		for i in range(3, l.p.size() - 2, 3):
			if absf(l.p[i] - p.x) > 400.0 and absf(l.p[i - 3] - p.x) > 400.0: continue
			if Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(l.p[i - 3], l.p[i - 1]), Vector2(l.p[i], l.p[i + 2])).distance_to(Vector2(p.x, p.z)) < margin: return true
	return false
