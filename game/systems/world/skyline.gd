class_name Skyline
## Big cities look like big cities: along the wide streets and on the large plots stand office towers of glass and flats of ten to forty floors.
## The ground plans and streets are those of the open map; heights that nobody has measured are free, and here they are made city-like. Old temple towns stay low.
# place -> [share of the large houses that grow, most floors]
const BIG := {"chennai": [0.50, 26], "chennai_anna": [0.62, 32], "chennai_guindy": [0.60, 32], "chennai_omr": [0.72, 34], "chennai_tnagar": [0.50, 24], "chennai_central": [0.42, 22], "mumbai": [0.55, 38], "mumbai_bkc": [0.75, 44], "bengaluru": [0.60, 32],
	"hyderabad": [0.45, 26], "hyderabad_hitec": [0.80, 44], "gurugram": [0.80, 42], "delhi": [0.38, 24], "kolkata": [0.42, 30], "visakhapatnam": [0.42, 22], "coimbatore": [0.38, 18], "kochi": [0.45, 24], "thiruvananthapuram": [0.32, 16], "kozhikode": [0.30, 16],
	"mangaluru": [0.35, 18], "vijayawada": [0.32, 16], "mysuru": [0.20, 12], "nagercoil": [0.26, 13], "jaipur": [0.18, 12], "amritsar": [0.18, 12], "madurai": [0.16, 11]}
const FLOOR := 3.2
static var off := false
static var count := {}               # place -> [towers, highest in metres], for the tests
static func raise(p: Place) -> void:
	if off or not BIG.has(p.id) or p.bf.is_empty(): return
	var B: Array = BIG[p.id]; var n := p.bi.size() / 6; var keep := {}; var holy: Array = []; for f in p.head.get("facilities", []): if f.has("front"): keep[int(f.front.q)] = true
	for l in p.head.get("landmarks", []): holy.append(Vector2(l.p[0], l.p[2]))
	var run: Array = p.head.get("runways", []); var c := 0; var hi := 0.0
	for q in n:
		var o := q * 6; var style := p.bi[o + 3]; if not style in [0, 7, 8]: continue
		var v0 := p.bi[o]; var m := p.bi[o + 1]; var A := 0.0; var wide := false; var mid := Vector2.ZERO
		for i in m: var a := p.bv[v0 + i]; var b := p.bv[v0 + (i + 1) % m]; A += a.cross(b); mid += a; if p.be[v0 + i] & 2: wide = true
		A = absf(A) / 2.0; if A < 190.0 or A < 330.0 and not wide: continue
		mid /= m; var sd := p.bi[o + 4]; var z := float((sd / 17) % 1000) / 1000.0; var share: float = B[0] * (1.0 if wide else 0.55) * clampf(A / 420.0, 0.55, 1.25); if z > share: continue
		if holy.any(func(h): return h.distance_to(mid) < 75.0) or run.size() > 0: continue
		var u := float((sd / 1013) % 1000) / 1000.0; var fl := 7 + int((int(B[1]) - 7) * pow(u, 1.5) * clampf(A / 520.0, 0.45, 1.0)); if fl <= p.bi[o + 2]: continue
		p.bi[o + 2] = fl; p.bf[q * 4 + 1] = fl * FLOOR; c += 1; hi = maxf(hi, fl * FLOOR)
		if not keep.has(q): p.bi[o + 3] = 8 if (sd / 7) % 100 < 52 and A > 260.0 else 7
		elif style == 0: p.bi[o + 3] = 7
	count[p.id] = [c, hi]
## What runs overhead stays free: a house below a metro line or a flyover ends under the deck. On the map the long station buildings lie below their own
## track, and some grew into towers with the trains driving through them.
static var capped := {}              # place -> [houses made lower, houses for which there is no room at all]
static func clear(p: Place) -> void:
	var S: Array = []      # [from, to, half width, thickness of the deck]
	for l in p.head.get("rails", []): if l.k == "metro": for i in range(3, l.p.size() - 2, 3): S.append([Vector3(l.p[i - 3], l.p[i - 2], l.p[i - 1]), Vector3(l.p[i], l.p[i + 1], l.p[i + 2]), 4.8, 1.9])
	for e in p.elen.size():
		if not p.ebridge(e): continue
		var o := p.ei[e * 8 + 2]; for i in range(o, o + p.ei[e * 8 + 3] - 1): S.append([p.ep[i], p.ep[i + 1], p.ewidth(e) / 2.0 + 0.4, 1.2])
	if S.is_empty(): capped.erase(p.id); return
	var grid := {}; for q in p.bi.size() / 6:
		var box := Rect2(p.bv[p.bi[q * 6]], Vector2.ZERO); for i in p.bi[q * 6 + 1]: box = box.expand(p.bv[p.bi[q * 6] + i])
		for x in range(floori(box.position.x / 40.0), floori(box.end.x / 40.0) + 1): for z in range(floori(box.position.y / 40.0), floori(box.end.y / 40.0) + 1):
			var k := Vector2i(x, z); if not grid.has(k): grid[k] = []
			grid[k].append(q)
	var low := {}; var none := {}
	for g in S:
		var a: Vector3 = g[0]; var b: Vector3 = g[1]; var n := ceili(Vector2(b.x - a.x, b.z - a.z).length() / 12.0); if n < 1: continue
		for i in n:      # in short pieces, so that a climbing deck gives the height where it is
			var u := a.lerp(b, float(i) / n); var v := a.lerp(b, float(i + 1) / n); var A := Vector2(u.x, u.z); var B := Vector2(v.x, v.z); var sd := (B - A).orthogonal().normalized() * float(g[2]); var strip := PackedVector2Array([A - sd, B - sd, B + sd, A + sd]); var near := {}
			for c in strip: for q in grid.get(Vector2i(floori(c.x / 40.0), floori(c.y / 40.0)), []): near[q] = true
			for q in near:
				var base := p.bf[q * 4]; var room: float = minf(u.y, v.y) - g[3] - 1.5 - base; if room >= p.bf[q * 4 + 1]: continue
				if Geometry2D.intersect_polygons(strip, p.bv.slice(p.bi[q * 6], p.bi[q * 6] + p.bi[q * 6 + 1])).is_empty(): continue
				if room < 2.8:      # a deck near the ground: the map itself has the house there. It stays, but small
					none[q] = true; if p.bi[q * 6 + 2] > 2: p.bi[q * 6 + 2] = 2; p.bf[q * 4 + 1] = minf(p.bf[q * 4 + 1], 2 * FLOOR)
					continue
				var fl := clampi(int(room / FLOOR), 1, p.bi[q * 6 + 2]); p.bi[q * 6 + 2] = fl; p.bf[q * 4 + 1] = minf(room, fl * FLOOR); low[q] = true
	capped[p.id] = [low.size(), none.size()]
