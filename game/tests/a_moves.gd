extends "res://tests/new.gd"
## Riders, limping, climbing, sitting, walkers and vehicles.  Run: tr.sh R a1 a_moves <part>
const TWO := ["bike", "police_bike", "scooter", "moped", "escooter", "vandi", "cruiser", "streetbike", "racer", "cycle", "trail"]
## The grip of a model as drawn: middle of the rubber at the end of the bar, in the space of the vehicle.
static func palm(r: CharacterRig, s: String) -> Vector3:
	var b := r.skel.find_bone("hand_" + s); var g := r.skel.global_transform * r.skel.get_bone_global_pose(b); var L: Vector3 = r._dir["f" + s]; return g.origin + g.basis * L * 0.07
func car_(k: String, p: Vector3, yaw: float) -> Vehicle:
	var v := Vehicle.make(k, Transform3D(Basis(Vector3.UP, yaw), p), Color(0.7, 0.05, 0.05)); v.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(v); main.vehicles.append(v); P.enter_vehicle(v); return v
func off_(v: Vehicle) -> void:
	if P.vehicle: P.leave_vehicle()
	if P.rig.rag: P._get_up()
	main.vehicles.erase(v); v.queue_free(); GameState.health = 100; P._hurt = 0
## Closest distance from a point to the rubber of the grips (material names of our own models).
func rubber(m: Node3D, k: String) -> PackedVector3Array:
	var o := PackedVector3Array(); for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or mi.mesh is PlaneMesh: continue
		for i in mi.mesh.get_surface_count():
			var mt := mi.mesh.surface_get_material(i); if mt == null or mt.resource_name != ("matte" if k in ["scooter", "moped", "escooter"] else "trim"): continue
			if not mi.name in ["bar", "body"]: continue
			var V: PackedVector3Array = mi.mesh.surface_get_arrays(i)[0]; var x := (m.global_transform.affine_inverse() * mi.global_transform)
			for v in V: var p := x * v; if absf(p.x) > 0.23 and p.y > 0.85 and p.y < 1.26 and p.z > 0.15 and p.z < 0.6: o.append(p)
	return o
func v9_grips() -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 0; await street()
	for k in TWO:
		await street(); var v := car_(k, road.p, road.yaw); await secs(0.4); var bar: Node3D = v._bar; var hub: Vector3 = bar.position; var R := rubber(v._model, k); var worst := 0.0; var far := 0.0; var when := ""; GameInput.virtual = {"forward": 1.0}; v.speed = v.spec.top * 0.8
		for f in 150:
			if f == 60: GameInput.virtual = {"forward": 1.0, "left": 1.0}; v.speed = 5.0
			if f == 100: GameInput.virtual = {"forward": 1.0, "right": 1.0}
			await get_tree().physics_frame; if P.vehicle != v or P.rig.rag: print("NOTE fell ", f); break
			var inv := v._model.global_transform.affine_inverse(); far = maxf(far, P.global_position.distance_to(v.global_position))
			for s in ["L", "R"]:
				var gp: Vector3 = Stunts.GRIP[k] * Vector3(1 if s == "L" else -1, 1, 1); var real: Vector3 = inv * (bar.global_transform * (gp - hub)); var d := (inv * palm(P.rig, s)).distance_to(real); if d > worst: worst = d; when = "%d %s steer %.2f %s" % [f, s, v._steer, (inv * palm(P.rig, s) - real).snapped(Vector3.ONE * 0.01)] + " act %s w %.2f" % [P.rig.act, P.rig._act_w]
		var inv := v._model.global_transform.affine_inverse(); var g := inv * palm(P.rig, "L"); var t := inv * (P.rig.skel.global_transform * P.rig.skel.get_bone_global_pose(P.rig.skel.find_bone("foot_L"))).origin
		var mid := Vector3.ZERO; var n := 0; for q in R: if q.x > 0: mid += q; n += 1
		print("NOTE ", k, " palm ", g.snapped(Vector3.ONE * 0.01), " rubber ", (mid / maxi(n, 1)).snapped(Vector3.ONE * 0.01), " foot ", t.snapped(Vector3.ONE * 0.01), " dive ", v._steer)
		GameInput.virtual = {}; ok(worst < 0.04, k + ": hands on the grips", [snappedf(worst, 0.001), when]); ok(far < 0.02, k + ": the rider does not trail", snappedf(far, 0.001)); off_(v); await secs(0.1)
func go_(id: String) -> void:
	if World.P.id != id: main.travel(id); for i in 6000: await get_tree().process_frame; if main.state == 2 and World.P.id == id: break
	main.traffic.clear(); await secs(1.0)
## Police and ambulance on their way: always on the road surface, never in a house; bridges and slopes on the way.
func _resp(id: String) -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 0; await go_(id); var PL := World.P; var spots_: Array[Vector3] = [P.global_position]
	var br := []; for e in PL.ei.size() / 8: if PL.ebridge(e) and PL.ecls(e) <= 7 and PL.ecls(e) > 0 and PL.elen[e] > 25: var m: Vector3 = PL.along(e, PL.elen[e] / 2)[0]; br.append([m.y - PL.height(m.x, m.z), e, m])
	br.sort_custom(func(a, b): return a[0] > b[0]); for i in mini(2, br.size()): spots_.append(br[i][2]); print("NOTE bridge ", br[i])
	var st := []; for e in PL.ei.size() / 8: if not PL.ebridge(e) and PL.ecls(e) in [2, 3, 4, 5, 6] and PL.elen[e] > 60: var a: Vector3 = PL.along(e, 0)[0]; var b: Vector3 = PL.along(e, PL.elen[e])[0]; st.append([absf(a.y - b.y) / PL.elen[e], e, PL.along(e, PL.elen[e] / 2)[0]])
	st.sort_custom(func(a, b): return a[0] > b[0]); if st.size() > 0: spots_.append(st[0][2]); print("NOTE steep ", st[0])
	var air := 0.0; var deep := 0.0; var n := 0; var got := 0; var sent := 0; var bad := {}; var off := 0
	for c in spots_:
		await at(c + Vector3(0, 0.3, 0)); for k in ["police", "ambulance", "police_bike"]:
			var u := Responder.make(k, main.force); var from := Vector3.INF; for a in 24: var q := PL.nearest(World.clamp_pos(c + Vector3(cos(a), 0, sin(a)) * 110.0), 6, 4); if q[0] >= 0 and PL.route(PL.along(q[0], q[1])[0], c).size() > 1: from = PL.along(q[0], q[1])[0]; break
			if from == Vector3.INF: u.free(); continue
			sent += 1; main.add_child(u); u.goal = c; u.start(from); var t := 0.0
			while t < 45.0 and not u.there:
				await get_tree().physics_frame; t += 1.0 / 60; n += 1; var p := u.global_position; if p.distance_to(P.global_position) > 90: continue
				if n % 4 == 0: var s := World.surface(p + Vector3.UP * 0.6, 1.0, 9.0); var h := p.y - (s if s != INF else p.y); air = maxf(air, absf(h) if h < 0 or h > 0.0 else 0.0); if absf(h) > 0.45: bad["%s y %.1f" % [k, h]] = p.snapped(Vector3.ONE * 0.1); off += 1
				if n % 4 == 0: deep = maxf(deep, Walls.inside(Transform3D(u.global_basis, p), u.size) if absf(p.y - World.ground(p)) < 2.5 else 0.0)
			got += int(u.there); if not u.there: print("NOTE not there ", k, " ", u.global_position, " goal ", c, " i ", u._i, "/", u._way.size(), " v ", u.speed)
			for o in u.out: if is_instance_valid(o): main.traffic.people.erase(o); o.brain.npc = null; o.queue_free()
			u.queue_free()
	print("NOTE samples ", n, " off ", off, " ", bad.keys().slice(0, 12), bad.values().slice(0, 4)); ok(off < n / 400.0, id + ": wheels on the road", [snappedf(air, 0.01), off]); ok(deep < 0.15, id + ": in no house", snappedf(deep, 0.01)); ok(got >= sent - 1, id + ": they arrive", [got, sent])
const Walls := preload("res://tests/a_walls.gd")
func v9_resp() -> void: await _resp("chennai")
func v9_resp2() -> void: await _resp("ooty")
func v9_resp3() -> void: await _resp("kochi")
## A procession and the car of the player: standing in it, slowly through it, fast into it. And walkers against parked vehicles.
func v9_crowd() -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 0; await at(road.p); main.fair.start_parade(false); await secs(1.0); var F: Array = main.fair.parade.get("folk", []); ok(F.size() > 6, "a procession walks", F.size()); if F.is_empty(): return
	var g: CharacterRig = F[6][0]; var r2 := func(q: CharacterRig) -> Vector3: return q.global_position + q.aside
	var v := car_("car", g.global_position + Vector3(0, 0.3, 0), g.global_rotation.y); v.speed = 0.0
	await secs(2.0); var worst := 0; for f in 240:
		await get_tree().physics_frame; var n := 0; for q in F: var l := v.global_transform.affine_inverse() * r2.call(q[0]) as Vector3; if absf(l.x) < v.size.x / 2 - 0.1 and absf(l.z) < v.size.z / 2: n += 1
		if n > 0: print("NOTE in ", f)
		worst = maxi(worst, n)
	ok(worst == 0 and main.crowd.hurt == 0, "nobody stands in the standing car", [worst, main.crowd.hurt])
	worst = 0; GameInput.virtual = {"forward": 0.4}; for f in 300:
		await get_tree().physics_frame; v.speed = minf(v.speed, 2.4); for q in F: var l := v.global_transform.affine_inverse() * r2.call(q[0]) as Vector3; if absf(l.x) < v.size.x / 2 - 0.05 and absf(l.z) < v.size.z / 2: worst += 1
	GameInput.virtual = {}; ok(worst < 12 and main.crowd.hurt == 0, "they make room for a slow car", [worst, main.crowd.hurt])
	off_(v); await secs(3.0); var gone := 0; for q in F: if q[0].aside != Vector3.ZERO: gone += 1
	ok(gone == 0, "they go back to their places", gone)
	if main.fair.parade.is_empty(): main.fair.start_parade(false); F = main.fair.parade.folk; await secs(0.5)
	for i in F.size(): if i > 1: F[i][0].set_meta("dreams", true)      # nobody looks round
	F[1][0].tints["kid"] = true; var d: Vector3 = Vector3(sin(F[0][0].global_rotation.y), 0, cos(F[0][0].global_rotation.y)); var o: Vector3 = F[8][0].global_position - d * 14.0
	v = car_("car", o + Vector3(0, 0.3, 0), atan2(d.x, d.z)); await secs(0.2); v.speed = 14.0; var t := 0; Settings.v.npcs = 10; var kidhit := false; while t < 200:
		await get_tree().physics_frame; t += 1; if t < 110: v.speed = maxf(v.speed, 12.0)
		if t % 12 == 0 and t < 140: print("NOTE t ", t, " v %.1f" % v.speed, " hurt ", main.crowd.hurt, " ", [0, 1, 6, 8, 10].map(func(i): return (v.global_transform.affine_inverse() * r2.call(F[i][0]) as Vector3).snapped(Vector3.ONE * 0.1)), " mine ", main.crowd._mine.size(), " cars ", main.crowd._cars.size())
	kidhit = not F[1][0].body.visible; ok(main.crowd.hurt >= 1, "a fast car hurts them", main.crowd.hurt); ok(not kidhit, "never a child", kidhit); var down := 0; for n in main.traffic.people: if n.state in ["down", "hurt"] or n.dead: down += 1
	ok(down >= 1, "they lie there like others", down); off_(v)
func v9_walkers() -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 0; await at(road.p); main.traffic.clear(); Settings.v.npcs = 6; var d: Vector3 = road.d; var bad := 0; var got := 0; var N := []; var V := []
	for i in 6:
		var o: Vector3 = road.p + d * (i * 9.0 - 22.0); var v := Vehicle.make(["car", "suv", "bike", "bus", "auto", "lorry"][i], Transform3D(Basis(Vector3.UP, 1.2), near(o, 0.05)), Color.WHITE); main.add_child(v); main.vehicles.append(v); V.append(v)
		var b := Brain.make(700 + i, World.P.head.state, "tourist"); var n: Npc = main.force.step_out(b, near(o - d * 5.0 if i != 3 else o - d.cross(Vector3.UP) * 6.0, 0.1)); n.state = "task"; n._task = [near(o + d * 5.0 if i != 3 else o + d.cross(Vector3.UP) * 6.0), "", "", "", 5.0, "", 0.0]; n.goal = n._task[0]; n._t = 60; n.e = -1; n.set_meta("to", n.goal); N.append(n)
	for f in 1500:
		await get_tree().physics_frame; for i in 6:
			if not is_instance_valid(N[i]): continue
			var n: Npc = N[i]; if n.has_meta("ok"): continue
			var l: Vector3 = V[i].global_transform.affine_inverse() * n.global_position; if absf(l.x) < V[i].size.x / 2 - 0.05 and absf(l.z) < V[i].size.z / 2 - 0.05:
				bad += 1; n.set_meta("in", int(n.get_meta("in", 0)) + 1); if bad % 60 == 1: print("NOTE in ", V[i].kind, " f ", f, " ", l.snapped(Vector3.ONE * 0.1), " thing ", n._thing, " ", n.state, " goal ", n.goal.distance_to(n.global_position))
			if n.global_position.distance_to(n.get_meta("to")) < 1.6: n.set_meta("ok", f); got += 1
	print("NOTE ", N.map(func(n): return [n.state, n.get_meta("ok", -1)] if is_instance_valid(n) else null)); ok(bad == 0, "nobody walks through a vehicle", bad); ok(got >= 5, "and they get past it", got); for v in V: main.vehicles.erase(v); v.queue_free()
func wall_(h: float, thick: float, off := 3.0) -> StaticBody3D:
	var b := StaticBody3D.new(); b.collision_layer = 16; b.collision_mask = 0; var c := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(4, h, thick); c.shape = x; c.position.y = h / 2; b.add_child(c); main.add_child(b); var o: Vector3 = road.p + road.d * off; b.global_position = Vector3(o.x, World.surface(o + Vector3.UP, 1.0, 4.0), o.z); b.rotation.y = road.yaw; return b
func stuck_() -> bool: var q := PhysicsShapeQueryParameters3D.new(); var c := CapsuleShape3D.new(); c.radius = 0.24; c.height = 1.4; q.shape = c; q.transform.origin = P.global_position + Vector3.UP * 0.95; q.collision_mask = 25; q.exclude = [P.get_rid()]; return P.get_world_3d().direct_space_state.intersect_shape(q, 1).size() > 0
func v9_climb() -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 0; await street()
	for q in [[1.2, 0.25], [1.6, 0.25], [2.0, 0.25], [2.3, 0.25], [1.5, 2.5], [2.0, 2.5], [2.3, 2.5], [2.8, 2.5]]:
		await street(); var b := wall_(q[0], q[1]); P.teleport(road.p + Vector3.UP * 0.1, road.yaw); P.cam.yaw = road.yaw + PI; await secs(0.3); var n := P.over.count; GameInput.virtual = {"forward": 1.0}; var hi := 0.0; var mad := 0.0; var y0 := P.global_position.y; var last := P.global_position
		for f in 200:
			if f % 20 == 10 and P.over.count == n: GameInput.virtual = {"forward": 1.0, "jump": 1.0, "jump!": 1.0}
			if f % 20 == 14 and P.over.count == n: GameInput.virtual = {"forward": 1.0}
			if P.over.count > n: GameInput.virtual = {}
			await get_tree().physics_frame; hi = maxf(hi, P.global_position.y - y0); mad = maxf(mad, P.global_position.distance_to(last)); last = P.global_position
		GameInput.virtual = {}; await secs(0.5); var z: float = (P.global_position - road.p).dot(road.d); var y := P.global_position.y - y0
		if q[0] > 2.4: ok(P.over.count == n, "2.8 m is too high", [y, z])
		elif q[1] > 1: ok(absf(y - q[0]) < 0.15 and P.is_on_floor(), "%.1f m: stands on it" % q[0], [snappedf(y, 0.01), snappedf(z, 0.01), snappedf(mad, 0.01)])
		else: ok(y < 0.2 and z > 3.1, "%.1f m thin: over it" % q[0], [snappedf(y, 0.01), snappedf(z, 0.01), "step", snappedf(mad, 0.01), P.over.kind])
		ok(not stuck_(), "   stuck in nothing"); b.queue_free()
	for k in ["car", "suv", "sedan", "pickup", "auto", "taxi"]:
		for side in 2:
			await street(); var o: Vector3 = road.p + road.d * 4.0; var v := Vehicle.make(k, Transform3D(Basis(Vector3.UP, road.yaw + PI if side == 0 else road.yaw + PI / 2), o + Vector3(0, 0.1, 0)), Color.WHITE); main.add_child(v); main.vehicles.append(v); await secs(0.3); var n := P.over.count; var L := []
			for f in 330:
				GameInput.virtual = {"forward": 1.0} if f % 60 < 34 else {}; if f % 60 in [28, 29, 30]: GameInput.virtual = {"forward": 1.0, "jump": 1.0, "jump!": 1.0}
				await get_tree().physics_frame; if f % 60 == 58: var l := v.global_transform.affine_inverse() * P.global_position; L.append([snappedf(l.y, 0.01), snappedf(l.z, 0.1)])
			GameInput.virtual = {}; var top := 0.0; for l in L: top = maxf(top, l[0])
			ok(top > 0.7 and not stuck_(), "%s from %s" % [k, ["the front", "the side"][side]], [L, P.over.count - n]); main.vehicles.erase(v); v.queue_free()
func v9_roll() -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 0
	for h in [1.0, 2.2, 2.9, 4.0, 7.0]:
		await street(); GameState.health = 100; P._hurt = 0; P.teleport(road.p + Vector3.UP * (h + 0.1), road.yaw); P.cam.yaw = road.yaw + PI; GameInput.virtual = {"forward": 1.0}; var kinds := {}; for f in 150:
			await get_tree().physics_frame; if P.over.on(): kinds[P.over.kind] = 1
			if P.rig.rag: kinds["rag"] = 1
			if P.rig.playing() == "land": kinds["land"] = 1
		GameInput.virtual = {}; print("NOTE drop ", h, " ", kinds.keys(), " health ", GameState.health); if P.rig.rag: P._get_up()
		ok({1.0: "land", 2.2: "roll", 2.9: "roll", 4.0: "roll", 7.0: "rag"}[h] in kinds, "drop %.1f" % h)
