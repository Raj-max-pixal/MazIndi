extends "res://tests/e_street.gd"
## Finds the ground for a stadium in every big city, when everything else has its place. --script=sitefind --part=arena|arena2; the result is the table in systems/world/stadium.gd
func v9_arena() -> void: await _find(0)
func v9_arena2() -> void: await _find(1)
func v9_arena3() -> void: await _find(2)
func _find(part: int) -> void:
	var ids: Array = Skyline.BIG.keys(); for i in ids.size():
		if i % 3 != part or not Place.index().has(ids[i]): continue
		await town(ids[i]); await secs(0.3); var p := World.P; var F: Fair = main.fair; var t0 := Time.get_ticks_msec(); var c: Vector3 = main.spawn_point(); var got := []
		for R: float in [78.0, 70.0, 62.0, 54.0]:
			var best := [INF]; var x := -p.R + R + 12.0
			while x < p.R - R - 12.0:
				var z := -p.R + R + 12.0
				while z < p.R - R - 12.0:
					var d := Vector2(x - c.x, z - c.z).length(); if d < best[0] and d > R + 30.0 and _ok(p, F, Vector3(x, p.height(x, z), z), R): best = [d, x, z]
					z += 9.0
				x += 9.0
			if best.size() > 1: got = [roundi(best[1]), roundi(best[2]), int(R), roundi(best[0])]; break
		print("NOTE arena \"", ids[i], "\": ", got, " ", Time.get_ticks_msec() - t0, " ms")
	ok(true, "x")
func _ok(p: Place, F: Fair, at: Vector3, R: float) -> bool:
	var lo := INF; var hi := -INF
	for q in [[0.0, 1], [0.35, 6], [0.7, 10], [1.0, 20]]:
		for i in int(q[1]):
			var a: float = TAU * i / float(q[1]); var v := at + Vector3(cos(a), 0, sin(a)) * R * float(q[0]); var l := p.land_at(v.x, v.z); var y := p.height(v.x, v.z); lo = minf(lo, y); hi = maxf(hi, y)
			if l == 3 or l == 8 or hi - lo > 4.2 or p.sea and y < 0.8 or p.on_road(v, 1.0) or Nav.at(p, v) >= 0: return false
	if not F.open_at(at, R) or F._busy_ground(at, R) or F._lake(at, R + 2.0): return false
	for e in p.elen.size():
		if Vector2(p.along(e, 0.0)[0].x - at.x, p.along(e, 0.0)[0].z - at.z).length() > R + p.elen[e]: continue
		var s := 0.0; while s <= p.elen[e]: var v: Vector3 = p.along(e, s)[0]; s += 6.0; if Vector2(v.x - at.x, v.z - at.z).length() < R + p.ewidth(e) / 2.0 + 1.0: return false
	if p.head.get("landmarks", []).any(func(l): return Vector2(l.p[0] - at.x, l.p[2] - at.z).length() < R + 30.0) or p.head.facilities.any(func(f): return Vector2(f.p[0] - at.x, f.p[2] - at.z).length() < R + 4.0): return false
	var e := p.nearest(at, 14, 3); return e[0] >= 0 and e[2] < R + 60.0
func v9_halts() -> void:
	for id in ["chennai", "madurai", "mumbai", "bengaluru", "delhi", "coimbatore", "nagercoil"]:
		await town(id); var f: Dictionary = main.life.nearest("rail", main.spawn_point()); print("NOTE ", id, " spawn to station ", f.n, " ", f.p)
		for l in main.hubs.lines: if l.len > 200: print("   NOTE ", l.k, " ", int(l.len), " ", l.halts.map(func(h): return [h.name, int(h.s), int(h.len), h.side]))
	ok(true, "seen")
## Which cities have wide roads, and how high their flyovers stand.
func v9_roads() -> void:
	for id in Place.index():
		var P := Place.load_place(id); if P == null or P.head.kind != "city": continue
		var w := {}; var n := 0; var hi := 0.0; var at := -1; var km := 0.0
		for e in P.elen.size():
			var c := "%d:%d" % [P.ecls(e), int(P.ewidth(e))]; if P.ewidth(e) >= 10.0: w[c] = snappedf(w.get(c, 0.0) + P.elen[e] / 1000.0, 0.1)
			if not P.ebridge(e): continue
			n += 1; km += P.elen[e] / 1000.0; for k in 9:
				var a: Vector3 = P.along(e, P.elen[e] * k / 8.0)[0]; var h := a.y - P.height(a.x, a.z); if h > hi and P.ecls(e) < 9: hi = h; at = e
		print("NOTE R ", id, " bridges ", n, " km ", snappedf(km, 0.1), " highest ", snappedf(hi, 0.1), " at ", P.along(at, P.elen[at] / 2)[0].round() if at >= 0 else Vector3.ZERO, " wide ", w)
func v9_mumbai() -> void:
	await town("mumbai"); var P := World.P; print("NOTE lm ", P.head.landmarks.map(func(l): return [l.get("kind", l.get("t", "")), l.get("n", l.get("name", "")), l.p])); print("NOTE sea ", P.head.sea)
	var n := {}; for e in P.elen.size(): var q := P.ename(e).to_lower(); if q.contains("marine") or q.contains("subhash") or q.contains("naoroji") or q.contains("terminus"): if not n.has(q): n[q] = []
	for e in P.elen.size(): var q := P.ename(e).to_lower(); if n.has(q): n[q].append([e, P.ecls(e), snappedf(P.ewidth(e), 0.1), snapped(P.along(e, 0.0)[0], Vector3.ONE), snapped(P.along(e, P.elen[e])[0], Vector3.ONE), P.eoneway(e)])
	for k in n: print("NOTE ", k, " ", n[k])
	for f in P.head.facilities: if f.t == "rail": print("NOTE rail ", f)
	print("NOTE stops ", P.head.get("stations", [])); ok(true, "x")
func v9_mumbai2() -> void:
	await town("mumbai"); var P := World.P
	for q in [[447, 60.0], [447, 300.0], [447, 520.0], [457, 60.0], [457, 250.0], [332, 100.0], [341, 8.0], [255, 120.0], [118, 200.0]]:
		var a := P.along(q[0], q[1]); var n: Vector3 = (a[1] as Vector3).cross(Vector3.UP).normalized(); var o := []
		for d in range(-4, -80, -4): var p: Vector3 = a[0] + n * d; o.append([d, snappedf(P.height(p.x, p.z), 0.1), P.land_at(p.x, p.z), "B" if Nav.at(P, p) >= 0 else ""])
		print("NOTE ", q, " ", snapped(a[0], Vector3.ONE), " w ", P.ewidth(q[0]), " mid ", Boulevard.at(P, q[0], q[1]), " ", o)
	for i in P.bi.size() / 6:
		var c := Vector2.ZERO; var m: int = P.bi[i * 6 + 1]; for k in m: c += P.bv[P.bi[i * 6] + k]
		c /= m; if c.distance_to(Vector2(690, -900)) < 130.0: var r := Rect2(P.bv[P.bi[i * 6]], Vector2.ZERO); for k in m: r = r.expand(P.bv[P.bi[i * 6] + k])
		if c.distance_to(Vector2(690, -900)) < 130.0: print("NOTE bld ", i, " ", c, " n ", m, " ", Array(P.bi.slice(i * 6, i * 6 + 6)), " h ", Array(P.bf.slice(i * 4, i * 4 + 4)), " first ", P.bv[P.bi[i * 6]], " pts ", Array(P.bv.slice(P.bi[i * 6], P.bi[i * 6] + mini(m, 14))))
	ok(true, "x")
func v9_mumbai3() -> void:
	await town("mumbai"); var P := World.P
	for z in range(-1010, -760, 10):
		var l := ""
		for x in range(570, 800, 6):
			var p := Vector3(x, 0, z); var c := "."
			if P.on_road(p, 0.5): c = "#"
			elif Nav.at(P, p) >= 0: c = "B"
			elif P.paved(p): c = "+"
			elif P.head.rails.any(func(r): return _near(r, p)): c = "="
			l += c
		print("NOTE %5d %s %s" % [z, l, snappedf(P.height(650, z), 0.1)])
	print("NOTE rails ", typeof(P.head.rails), " ", str(P.head.rails).left(300)); ok(true, "x")
func _near(r, p: Vector3) -> bool:
	if r.k != "rail": return false
	var L = r.p; for i in range(3, L.size() - 2, 3): if Geometry3D.get_closest_point_to_segment(Vector3(p.x, 0, p.z), Vector3(L[i - 3], 0, L[i - 1]), Vector3(L[i], 0, L[i + 2])).distance_to(Vector3(p.x, 0, p.z)) < 3.0: return true
	return false
func v9_mumbai4() -> void:
	await town("mumbai"); var P := World.P; var got := {}
	for q in [Vector3(660, 0, -860), Vector3(650, 0, -920), Vector3(690, 0, -935), Vector3(640, 0, -838), Vector3(700, 0, -885), Vector3(720, 0, -950), Vector3(520, 0, -700), Vector3(560, 0, -985)]: got[Nav.at(P, q)] = q
	for i in got: if i >= 0: print("NOTE bld ", i, " ", got[i], " ", Array(P.bi.slice(i * 6, i * 6 + 6)), " h ", Array(P.bf.slice(i * 4, i * 4 + 4)), " be ", P.be[i] if i < P.be.size() else "", " pts ", Array(P.bv.slice(P.bi[i * 6], P.bi[i * 6] + P.bi[i * 6 + 1])).map(func(v): return [snappedf(v.x, 0.1), snappedf(v.y, 0.1)]))
	ok(true, "x")
func v9_mumbai5() -> void:
	await town("mumbai"); var P := World.P; for e in P.shore: print("NOTE ", e, " ", P.ename(e), " ", P.shore[e], " of ", P.elen[e])
	for s in range(2, 600, 30):
		var a := P.along(447, s); var n: Vector3 = (a[1] as Vector3).cross(Vector3.UP).normalized() * -1.0; var o := []; for d in [3.35, 6.0, 9.6, 27.0]: var p: Vector3 = a[0] + n * (6.5 + d); o.append([snappedf(P.height(p.x, p.z), 0.1), Nav.at(P, p), P.on_road(p, 0.6, 447)])
		print("NOTE ", s, " ", snappedf(P.height(a[0].x, a[0].z), 0.1), " ", o)
	print("NOTE civ ", P.head.get("civic", []).map(func(b): return [int(b[0]), int(b[2]), int(b[5]), int(b[6])]), " own ", P.head.get("own", []).map(func(b): return [int(b[0]), int(b[2]), int(b[5]), int(b[6])])); ok(true, "x")
func v9_mumbai6() -> void:
	await town("mumbai"); var P := World.P; var got := {}
	for x in range(480, 620, 6): for z in range(-900, -700, 6): var i: int = Nav.at(P, Vector3(x, 0, z)); if i >= 0: got[i] = got.get(i, 0) + 1
	for i in got: if got[i] > 10: print("NOTE bld ", i, " cells ", got[i], " ", Array(P.bi.slice(i * 6, i * 6 + 6)), " h ", Array(P.bf.slice(i * 4, i * 4 + 4)), " pts ", Array(P.bv.slice(P.bi[i * 6], P.bi[i * 6] + P.bi[i * 6 + 1])).map(func(v): return [snappedf(v.x, 0.1), snappedf(v.y, 0.1)]))
	ok(true, "x")
