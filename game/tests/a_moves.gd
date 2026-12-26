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
