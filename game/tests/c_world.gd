extends "res://tests/new.gd"
## Tests of the ground, the ways and the weather. Run: godot --headless --fixed-fps 60 --path game -- --script=c_world --part=plots0
func _enter(id: String) -> void:      # opens a place without waiting for its streets
	GameState.place = id; GameState.position = Vector3.ZERO; main._load_then(func(): pass); for i in 4: await get_tree().process_frame
## Everything that is placed on free land: [name, place, radius, ground that is really built on]
func things() -> Array:
	var o := []; for s in main.fair.sites: o.append([s.kind, s.position, s.r])
	for q in main.identity.made: o.append([q[0], q[1].position, main.identity.R[q[0]]])
	var sea := OwnPlaces.beach_at(World.P); for q in main.fair.taken: if (sea.is_empty() or q[0] != sea[0]) and not o.any(func(z): return Vector2(z[1].x - q[0].x, z[1].z - q[0].z).length() < 0.5): o.append(["taken%.1f_%d_%d" % [q[1], q[0].x, q[0].z], q[0], q[1]])
	return o
func _plots(k: int, n := 8) -> void:
	var ids: Array = Place.index().keys(); var bad := {}; var sites := 0; var none := {}
	for i in ids.size():
		if i % n != k: continue
		await _enter(ids[i]); var P1 := World.P; var L := things(); var b := []; sites += L.size()
		for a in L.size():
			var q: Array = L[a]; var c := Vector2(q[1].x, q[1].z); if q[0] == "beach": continue
			if q[0] == "holysteps":      # a long strip at the water, no round place: measured as it is built
				var H: HolySteps = main.holy; for u in [-7.0, -3.5, 0.0, 3.5, 7.0]: for v in [0.0, -3.0, -6.0, -9.0]: if Nav.at(P1, H.at(u, 0, v)) >= 0: b.append("holysteps in a house"); break
				if not H.way_in([H.n.position, H.n.global_basis.z]): b.append("holysteps without a way in")
				continue
			if Plot.house(P1, c, q[2] - 0.6 if q[2] != 24.0 else 9.0): b.append(q[0] + " in a house")
			for j in range(a + 1, L.size()): if L[j][0] != "beach" and Vector2(L[j][1].x, L[j][1].z).distance_to(c) < q[2] + L[j][2] - 0.6: b.append("%s in %s" % [q[0], L[j][0]])
			for z in P1.head.get("civic", []) + P1.head.get("own", []): if _gap(z, c) < q[2] - 1.0: b.append("%s in %s" % [q[0], z[4]])
			if String(q[0]).begins_with("taken"): continue
			var block := L.filter(func(z): return z != q and z[0] != "beach").map(func(z): return [Vector2(z[1].x, z[1].z), z[2]]); var e := P1.nearest(q[1], 8, 3)
			var w: PackedVector2Array = PackedVector2Array(); if P1.head.has("gates") and P1.head.gates.has(q[0]): w = P1.head.gates[q[0]]
			elif e[0] >= 0: var m: Vector3 = P1.along(e[0], e[1])[0]; var d: Vector2 = (Vector2(m.x, m.z) - c).normalized() * (float(q[2]) + 0.4); w = Plot.way(P1, q[1] + Vector3(d.x, 0, d.y), block, 4000)
			if w.is_empty(): b.append(q[0] + " without a way out")
		for h in ["temple", "church", "mosque"]: if not L.any(func(z): return z[0] == h): none[h] = none.get(h, []) + [ids[i]]
		if b.size() > 0: bad[ids[i]] = b; print("BAD ", ids[i], " ", b)
	print("NONE ", none); ok(bad.is_empty(), "no site in a house, in another site or without a way", "%d sites, bad in %d places" % [sites, bad.size()])
func v9_plots0() -> void: await _plots(0)
func v9_plots1() -> void: await _plots(1)
func v9_plots2() -> void: await _plots(2)
func v9_plots3() -> void: await _plots(3)
func v9_plots4() -> void: await _plots(4)
func v9_plots5() -> void: await _plots(5)
func v9_plots6() -> void: await _plots(6)
func v9_plots7() -> void: await _plots(7)

## Bring me out: from inside a house, the mosque, a room, and in a vehicle; not while the police stand near.
func v9_out() -> void:
	Settings.v.npcs = 0; Settings.v.traffic = 0; await street(); var A: Arrive = main.arrive; var m: Node3D = main.fair.site("mosque")
	ok(m != null, "a mosque in Chennai"); P.teleport(m.position + Vector3.UP * 0.3, 0); await secs(0.5); ok(A.bring_out() == "", "out of the mosque"); await secs(0.5)
	ok(World.P.nearest(P.global_position, 8, 2)[2] < 12.0 and P.global_position.y > -5 and not Arrive.inside(World.P, P.global_position), "on a street", P.global_position)
	var a := P.global_position; Input.action_press("move_up" if InputMap.has_action("move_up") else "forward"); await secs(2.0); for n in ["move_up", "forward"]: if InputMap.has_action(n): Input.action_release(n)
	print("walked ", P.global_position.distance_to(a))
	var f: Dictionary = main.life.homes()[0]; main.life.go_in(f); await secs(0.4); ok(main.life.room != null, "in a room"); ok(A.bring_out() == "", "out of a room"); await secs(0.4); ok(main.life.room == null and P.global_position.y < 900, "on the ground again", P.global_position)
	var v := Vehicle.make("car", Transform3D(Basis(), m.position + Vector3.UP * 0.5)); main.add_child(v); main.vehicles.append(v); P.enter_vehicle(v); await secs(0.4); ok(A.bring_out() == "", "with the car"); await secs(1.0); ok(P.vehicle == v and World.P.on_road(v.global_position, 0.5), "the car stands on the road", v.global_position); ok(v.global_transform.basis.y.y > 0.95, "on its wheels")
	P.leave_vehicle(); await secs(0.4); main.traffic.law.heat = Law.STEPS[2] + 0.1; main.traffic.law.blind = 0.0; var u := A.bring_out(); ok(u != "", "not in a chase", u)

## One storm in 28 days, rain only on the third day after it; water stands only in hollows and drains away.
func v9_month() -> void:
	var storm := {}; var wet := {}; var h := 0.0; var bad := 0
	for d in 84: for q in 240:
		var t := q / 10.0; var c := Weather.calendar(d, t); if c[0] >= 0.9: storm[d] = true
		elif c[0] > 0: wet[d] = true
		h += 0.1 * float(c[0] > 0); var e := Weather.calendar(d + int((t + c[1] + 0.01) / 24.0), fmod(t + c[1] + 0.01, 24.0)); bad += int(e[0] != c[2])
	ok(storm.keys() == [15, 43, 71], "one storm a month", storm.keys()); ok(wet.keys() == [18, 46, 74], "rain on the third day after it", wet.keys()); ok(bad == 0, "the forecast is true"); ok(h / 84.0 < 0.25, "hardly ever wet", "%.1f hours in 84 days" % h)
	Settings.v.npcs = 0; Settings.v.traffic = 0; await street(); var F: Fair = main.fair; var W: Weather = main.weather; Settings.v.weather = 1; Weather.rain = 0.5; W.target = 0.5; F.flood = 0.0; W.set_process(false); await secs(5); ok(F.flood == 0.0 and not F._water.visible, "normal rain leaves no flood", F.flood)
	Weather.rain = 1.0; await secs(20); ok(F.flood > 0.05 and F.flood < 0.4, "a storm fills slowly", F.flood); F.flood = 1.0; F._pools(P.global_position); var big := 0; var deep := 0.0; var P1 := World.P
	print("pools here ", F.pools, " of 1296"); for i in 12:
		var e := i * 37 % P1.elen.size(); var a: Vector3 = P1.along(e, 1.0)[0]; var t0 := Time.get_ticks_usec(); F._pools(a); var us := Time.get_ticks_usec() - t0; print("  ", F.pools, " squares, ", us, " us"); big = maxi(big, F.pools)
	ok(big < 700, "never the whole street", big); Weather.rain = 0.0; F.flood = 1.0; await secs(30); ok(F.flood < 0.8, "and drains", F.flood); W.set_process(true)
## From a point to the edge of a turned box on the ground.
func _gap(z: Array, c: Vector2) -> float: var d := Vector2(c.x - z[0], c.y - z[2]).rotated(z[3]).abs() - Vector2(z[5], z[6]); return Vector2(maxf(d.x, 0.0), maxf(d.y, 0.0)).length()
