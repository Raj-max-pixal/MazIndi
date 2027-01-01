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
