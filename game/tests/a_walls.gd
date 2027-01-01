extends "res://tests/new.gd"
## Vehicles against real walls: houses, compounds, shops, temples. Nothing may get in, at no speed and no angle.
func go_(id: String) -> void:
	if World.P.id != id: main.travel(id); for i in 6000: await get_tree().process_frame; if main.state == 2 and World.P.id == id: break
	Settings.v.traffic = 0; Settings.v.npcs = 0; main.traffic.clear(); await secs(1.0)
func car_(k: String, p: Vector3, yaw: float) -> Vehicle:
	var v := Vehicle.make(k, Transform3D(Basis(Vector3.UP, yaw), p), Color.WHITE); v.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(v); main.vehicles.append(v); P.enter_vehicle(v); return v
func off_(v: Vehicle) -> void:
	if P.vehicle: P.leave_vehicle()
	if P.rig.rag: P._get_up()
	main.vehicles.erase(v); v.queue_free(); GameState.health = 100; P._hurt = 0
## How far the body of the vehicle is inside a house, in metres.
static func inside(at: Transform3D, s: Vector3) -> float:
	var d := 0.0
	for q: Vector2 in [Vector2.ZERO, Vector2(0, 1), Vector2(0, -1), Vector2(1, 0), Vector2(-1, 0), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(0, 0.5), Vector2(0, -0.5)]:
		var p := at.origin + at.basis.x * q.x * s.x / 2 + at.basis.z * q.y * s.z / 2; var b := Nav.at(World.P, p); if b < 0: continue
		var o := Nav._edge(World.P, p, b, 0.0); d = maxf(d, Vector2(o.x - p.x, o.z - p.z).length())
	return d
## Walls that can be reached in a straight line: [start, direction, distance, point, normal]
func walls_(c: Vector3, r: float, n: int) -> Array:
	var o := []; var g := RandomNumberGenerator.new(); g.seed = 5; var sp := P.get_world_3d().direct_space_state
	for i in 4000:
		if o.size() >= n: break
		var p := c + Vector3(g.randf_range(-r, r), 0, g.randf_range(-r, r)); var b := World.P.nearest(p, 8, 3); if b[0] < 0 or World.P.ebridge(b[0]): continue
		p = World.P.along(b[0], b[1])[0]; p.y = World.ground(p) + 0.1; if Vector2(p.x - c.x, p.z - c.z).length() > r * 1.2 or World.surface(p) == INF: continue
		var a := g.randf() * TAU; var d := Vector3(sin(a), 0, cos(a)); var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.8, p + Vector3.UP * 0.8 + d * 45.0, 16)); if h.is_empty() or absf(h.normal.y) > 0.3: continue
		var L: float = h.position.distance_to(p); if L < 7.0: continue
		var s := SphereShape3D.new(); s.radius = 2.6; var q := PhysicsShapeQueryParameters3D.new(); q.shape = s; q.transform.origin = p + Vector3.UP * 3.0; q.collision_mask = 24; if sp.intersect_shape(q, 1).size() > 0: continue
		if o.any(func(x): return x[3].distance_to(h.position) < 5.0): continue
		o.append([p, d, L, h.position, h.normal])
	return o
func _ram(id: String, n: int) -> void:
	await go_(id); var c: Vector3 = main.spawn_point(); await at(c); await secs(1.0); var W := walls_(c, 130.0, n); print("walls ", W.size()); var sp := P.get_world_3d().direct_space_state; var L := [["hatch", 5.6], ["sport", 33.4], ["bike", 16.7], ["suv", 16.7], ["bus", 13.0], ["auto", 12.0]]; var bad := []; var through := []; var worst := 0.0; var hits := 0
	for i in W.size():
		var w: Array = W[i]; for q in [L[i % 6], L[(i + 1) % 6], L[(i + 3) % 6]]:
			var yaw := atan2(w[1].x, w[1].z); P.teleport(w[0], yaw); GameState.health = 100; P._hurt = 0; main.traffic.law.clear(); var v := car_(q[0], w[0], yaw); v.last_hit = {}; var sharp := 1.0 if i % 2 else -1.0; var old := v.global_position; var deep := 0.0; var push := false
			GameInput.virtual = {"forward": 1.0}
			for f in 60 * 5:
				if v.last_hit.is_empty() and not push: v.speed = q[1]
				if (not v.last_hit.is_empty() or f > 90) and not push: push = true; hits += int(not v.last_hit.is_empty()); GameInput.virtual = {"forward": 1.0, ("left" if sharp > 0 else "right"): 1.0}
				if f == 200: GameInput.virtual = {"back": 1.0, ("left" if sharp > 0 else "right"): 1.0}
				await get_tree().physics_frame; if not is_instance_valid(v): break
				GameState.health = 100; var dd := inside(v.global_transform, v.size); if dd > 0.3 and dd > deep: print("NOTE deep ", i, " ", q[0], " f ", f, " d %.2f" % dd, " at ", v.global_position.snapped(Vector3.ONE * 0.1), " ground %.1f" % World.ground(v.global_position), " house ", Nav.at(World.P, v.global_position), " v %.1f" % v.speed)
				deep = maxf(deep, dd); var u := Vector3.UP * 1.0; var now := v.global_position
				if old.distance_to(now) > 0.02 and not sp.intersect_ray(PhysicsRayQueryParameters3D.create(old + u, now + u, 16)).is_empty(): through.append([i, q[0], now.snapped(Vector3.ONE * 0.1)])
				old = now
			GameInput.virtual = {}; worst = maxf(worst, deep); if deep > 0.3: bad.append([i, q[0], snappedf(deep, 0.01), w[3].snapped(Vector3.ONE * 0.1), v.global_position.snapped(Vector3.ONE * 0.1)])
			off_(v); await secs(0.05)
		print("NOTE wall ", i, " hits ", hits, " deepest ", snappedf(worst, 0.01), " ", Time.get_ticks_msec() / 1000, " s")
	ok(W.size() >= n / 2, id + ": walls found", W.size()); ok(hits > W.size(), "they were hit", hits); ok(bad.is_empty(), "nothing gets into a house", [worst, bad]); ok(through.is_empty(), "nothing goes through a wall", through.slice(0, 12))
func v9_ram() -> void:
	var id := "chennai"; var n := 14; for a in OS.get_cmdline_user_args(): if a.begins_with("--at="): id = a.substr(5)
	await _ram(id, n)
func v9_ram2() -> void: await _ram("nagercoil", 14)
func v9_ram3() -> void: await _ram("kanyakumari", 14)
func v9_ram4() -> void: await _ram("madurai", 14)
## Everything drawn as a wall between knee and chest height must also stop a vehicle.
func bare_(root: Node, c: Vector3, r: float) -> Dictionary:
	var sp := P.get_world_3d().direct_space_state; var out := {}; var s := SphereShape3D.new(); s.radius = 0.45; var q := PhysicsShapeQueryParameters3D.new(); q.shape = s; q.collision_mask = 16
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if not mi.is_visible_in_tree() or mi.mesh == null: continue
		var up: Node = mi; var skip := false; while up: skip = skip or up is CharacterRig or up is Vehicle or up is TrafficCar or up is Animal; up = up.get_parent()
		var ow := ""; if skip or mi.global_transform * mi.get_aabb().get_center() == Vector3.ZERO or (mi.global_transform * mi.get_aabb()).grow(r).has_point(c) == false: continue
		for si in mi.mesh.get_surface_count():
			var A := mi.mesh.surface_get_arrays(si); var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var I = A[Mesh.ARRAY_INDEX]; var m := mi.get_active_material(si); var mn := str(m.resource_name) if m else ""; for k in Mats._m: if Mats._m[k] == m: mn = k
			var n: int = I.size() if I != null and I.size() > 0 else V.size()
			for t in range(0, n - 2, 3):
				var a := mi.global_transform * V[I[t] if I != null and I.size() > 0 else t]; var b := mi.global_transform * V[I[t + 1] if I != null and I.size() > 0 else t + 1]; var d := mi.global_transform * V[I[t + 2] if I != null and I.size() > 0 else t + 2]
				if Vector2(a.x - c.x, a.z - c.z).length() > r: continue
				var nn := (b - a).cross(d - a); if nn.length() < 1.2 or absf(nn.normalized().y) > 0.3: continue
				var g := World.ground((a + b + d) / 3); var lo := minf(a.y, minf(b.y, d.y)) - g; var hi := maxf(a.y, maxf(b.y, d.y)) - g; if lo > 0.7 or hi < 0.8: continue
				var p := (a + b + d) / 3; p.y = g + 0.8; if Nav.at(World.P, p) >= 0: continue
				q.transform.origin = p; if sp.intersect_shape(q, 1).size() > 0: continue
				ow = ""; up = mi; while up and ow.count("<") < 2: if up.get_script(): ow += "<" + up.get_script().resource_path.get_file(); up = up.get_parent()
				if mn.begins_with("leaf") or mn in ["goods", "terrain", "bark"] or ow == "" or mi.get_parent().get_script() == null and ow.begins_with("<world.gd"): continue
				var key := "%s:%s" % [ow, mn]; if not out.has(key): out[key] = [0.0, p.snapped(Vector3.ONE * 0.1)]
				out[key][0] += nn.length() / 2
	return out
func v9_bare() -> void:
	var id := "chennai"; for a in OS.get_cmdline_user_args(): if a.begins_with("--at="): id = a.substr(5)
	await go_(id); var L := [[main.spawn_point(), "start"]]; var had := {}
	for b in World.P.head.get("own", []) + World.P.head.get("civic", []): if not had.has(b[4]): had[b[4]] = 1; L.append([Vector3(b[0], 0, b[2]), b[4]])
	for f in World.P.head.get("facilities", []): if not had.has(f.t): had[f.t] = 1; L.append([Vector3(f.p[0], 0, f.p[2]), f.t])
	for f in World.P.head.get("landmarks", []): if not had.has(f.type): had[f.type] = 1; L.append([Vector3(f.p[0], 0, f.p[2]), f.type])
	print("NOTE places ", L.map(func(x): return x[1])); var all := {}
	for i in L.size():
		var c: Vector3 = near(L[i][0], 0.3); await at(c); await secs(1.5); var o := bare_(main, c, 28.0); for k in o: var kk: String = L[i][1] + " " + k; if o[k][0] > 4.0 and not all.has(kk): all[kk] = o[k]; print("NOTE ", kk, " ", o[k])
## Traffic, parked vehicles and services over some minutes: how deep in houses?
func v9_street_in() -> void:
	var id := "chennai"; for a in OS.get_cmdline_user_args(): if a.begins_with("--at="): id = a.substr(5)
	await go_(id); Settings.v.traffic = 16; Settings.v.npcs = 4; await at(main.spawn_point()); var worst := {}; var n := 0; var deep := 0
	for i in 400:
		await secs(0.25); for c in main.traffic.cars + get_tree().get_nodes_in_group("drivable"):
			if c is Boat or c is Aeroplane: continue
			var d := inside(c.global_transform, c.size); n += 1; if d > 0.15: deep += 1; if d > 0.15 and c is TrafficCar: print("NOTE deep ", c.kind, " ", snappedf(d, 0.01), " edge ", c.e, " s ", snappedf(c.s, 0.1), " of ", snappedf(World.P.elen[c.e], 0.1), " curve ", not c._curve.is_empty(), " u ", snappedf(c._u, 0.01), " blind ", c.has_meta("blind"), " line ", not c.line.is_empty(), " kv ", c._kv, " yaw off ", snappedf(wrapf(c.rotation.y - atan2(c.at(c.s)[1].x, c.at(c.s)[1].z), -PI, PI), 0.01)); var k := [c.get_script().resource_path.get_file(), c.kind, World.P.nearest(c.global_position, 9, 2)[0]]; if d > worst.get(k, [0])[0]: worst[k] = [snappedf(d, 0.01), c.global_position.snapped(Vector3.ONE * 0.1), World.P.ewidth(maxi(k[2], 0))]
	print("NOTE samples ", n, " deep ", deep); for k in worst: print("NOTE ", k, worst[k])
	var far := 0.0; for k in worst: far = maxf(far, worst[k][0])
	ok(far < 0.5, "no vehicle of the street is in a house", far)
## A turn that puts a corner through a wall is taken back.
func v9_nose() -> void:
	await go_("nagercoil"); var c: Vector3 = main.spawn_point(); await at(c); await secs(1.0); var W := walls_(c, 130.0, 6); ok(W.size() > 2, "walls", W.size()); var good := 0; var n := 0
	for w in W:
		var h := -1; var q: Vector3 = w[3]; h = Nav.at(World.P, q + w[1] * 1.2); if h < 0 or Nav.at(World.P, q - w[1] * 0.5) >= 0: continue
		n += 1; var v := car_("sport", w[0], atan2(w[1].x, w[1].z)); v.global_position = q - w[1] * 3.4 + Vector3.UP * 0.1; v._wall_t = 1.5; v._out_of_houses(0.016); if v._free == Transform3D(): n -= 1; off_(v); await secs(0.05); continue
		var was := v.global_position; v.global_position += w[1] * 2.2; v._out_of_houses(0.016); good += int(v.global_position.distance_to(was) < 0.05 or Nav.at(World.P, v.global_transform * Vector3(0.6, 0, v.size.z / 2 - 0.25)) < 0); off_(v); await secs(0.05)
	ok(n > 0 and good == n, "put back outside", [good, n])
## Every bend of every bus line, driven on paper from end to end.
func v9_busbends() -> void:
	for id in ["chennai", "madurai", "kochi", "varanasi"]:
		await go_(id); Settings.v.traffic = 16; Settings.v.npcs = 0; var P := World.P; var bends := 0; var old := 0; var bad := 0; var there := 0; var runs := 0
		var big := TrafficCar.make("bus", Brain.make(1, P.head.state, "driver")); var sz := big.size; big.free(); TrafficCar._dead.clear(); var us := Time.get_ticks_usec(); var D := TrafficCar.dead(P, "bus"); print("NOTE dead streets for buses ", D.size(), " of ", P.elen.size() * 2, " ms ", (Time.get_ticks_usec() - us) / 1000.0); var turned := 0
		for l in main.traffic.lines:
			for h in 2:
				var c := TrafficCar.new(); c.mgr = main.traffic; c.kind = "bus"; c.size = sz; c._model = Node3D.new(); c.add_child(c._model); c.line = l; c.heading_to = h; var q0 := -1
				for q in P.nodes[l.nodes[1 - h]]: if TrafficCar.usable(P, q, "bus") and (q0 < 0 or l.to[h].get(P.enode(q / 2, 1 - q % 2), INF) < l.to[h].get(P.enode(q0 / 2, 1 - q0 % 2), INF)): q0 = q
				if q0 < 0: c.free(); continue
				c.e = q0 / 2; c.dirn = 1 if q0 % 2 == 0 else -1; runs += 1
				for i in 400:
					c._pick(); if c.heading_to != h: there += 1; break
					turned += int(c.nxt == (c.e * 2 + (1 if c.dirn > 0 else 0))); var w: Array = c._bend(c.nxt); bends += 1; bad += int(w[2] > 0); old += int(w[0] != 0.45 or w[2] > 0); c.e = c.nxt / 2; c.dirn = 1 if c.nxt % 2 == 0 else -1
				c.free()
		print("NOTE ", id, " runs ", runs, " bends ", bends, " needed another curve ", old, " still touch ", bad, " turned round ", turned, " size ", sz); ok(runs > 0 and there >= runs * 0.9, id + ": the buses reach their ends", [there, runs]); ok(bad <= bends * 0.01, id + ": bends stay out of houses", [bad, bends])
## The cliff of Varkala: a real wall in many places, and no street or house left hanging or buried by it.
func v9_cliff() -> void:
	await go_("varkala"); var W := World.P; var steep := 0; var n := 0
	for i in W.cliff.size(): if W.cliff[i]: n += 1; var x := (i % W.N) * W.G - W.R; var z := (i / W.N) * W.G - W.R; if W.normal(x, z).y < 0.75: steep += 1
	ok(n > 300 and steep > 120, "a wall of rock", [n, steep]); var off := 0; var all := 0; var worst := 0.0
	for e in W.elen.size():
		if W.ebridge(e) or W.ecls(e) == 0: continue
		var s := 2.0
		while s < W.elen[e]:
			var q: Vector3 = W.along(e, s, 1)[0]; if W.cliff[roundi((q.z + W.R) / W.G) * W.N + roundi((q.x + W.R) / W.G)]: var d := absf(W.height(q.x, q.z) - q.y); worst = maxf(worst, d); off += int(d > 0.8)
			all += 1; s += 4.0
	ok(off == 0, "streets lie on their ground", [off, all, worst]); var b := OwnPlaces.beach_at(W); await at(Vector3(b[0].x, W.height(b[0].x, b[0].z) + 0.3, b[0].z)); await secs(1.0); ok(main.player.is_on_floor(), "the beach carries you")
