class_name RiverRun extends Node3D
## A red scooter through the old town, two police motorbikes with two riders each, one on your left and one on your right, and at the end
## of the street the stone steps and the river. The bikes drive in your own tracks, beside your line; where the steps begin they cannot stop.
const TIME := 130.0
const CATCH := 4.5
var shouts: Array = ["Stop the scooter!", "Left side, left side!", "You are driving into the river!", "Brake! BRAKE!"]
var main: Node
var way := PackedVector3Array()
var len_ := 0.0
var scooter: Vehicle = null
var bikes: Array[Node3D] = []
var track := PackedVector3Array()    # a point for every metre you drove
var st := ""                         # wait, run, swim
var held := 0.0
var left := TIME
var stats := {"passed": 0, "crashed": 0, "caught": 0, "jumped": 0, "done": 0, "both": 0}
var _set: Node3D = null
var _planned := false
var _seller: Interior.Person = null
var _look := 0.0                     # seconds of the look back
var _lens: Camera3D = null
var _shut := 0.0
var _t := 0.0
var _jumps := 0
var _dust: Array[CPUParticles3D] = []

func arrive() -> void: _clear(); _planned = false; way = PackedVector3Array(); len_ = 0.0
func tick() -> bool: return false
func spot(n: String) -> Vector3: _plan(); return Vector3.INF if len_ < 1.0 else (at(len_)[0] if n == "end" else at(8.0)[0])
func river() -> RiverSteps: return main.tales.river
## Real streets to the top of the steps, the last half kilometre of them.
func _plan() -> void:
	if _planned: return
	_planned = true; var R := river(); if R.n == null: return
	var P := World.P; var top := R.at(0, 0, -6.0); var best := PackedVector3Array(); var bl := 0.0
	for i in 18:
		var a := i * 2.39996; var g := top + Vector3(cos(a), 0, sin(a)) * (380.0 + 22.0 * i); if maxf(absf(g.x), absf(g.z)) > P.R - 70.0 or Sea.depth(g) > 0.0: continue
		var L := P.route(g, top); var l := 0.0; for k in range(1, L.size()): l += L[k].distance_to(L[k - 1])
		if l > bl and (L.size() > 0 and L[-1].distance_to(top) < 70.0): bl = l; best = L
		if bl > 620.0: break
	if bl < 160.0: return
	best.append(top); best.reverse(); way = PackedVector3Array(); var l := 0.0
	for p in best:
		if way.size() > 0: var d := Vector2(p.x - way[-1].x, p.z - way[-1].z).length(); if d < 1.0: continue
		if way.size() > 0: l += p.distance_to(way[-1])
		way.append(p); if l > 560.0: break
	way.reverse(); len_ = 0.0; for k in range(1, way.size()): len_ += way[k].distance_to(way[k - 1])
func at(x: float) -> Array:
	x = clampf(x, 0.0, maxf(0.0, len_ - 0.1)); for k in range(1, way.size()):
		var l := way[k].distance_to(way[k - 1]); if x > l and k < way.size() - 1: x -= l; continue
		var d := ((way[k] - way[k - 1]) * Vector3(1, 0, 1)).normalized(); var p := way[k - 1].lerp(way[k], clampf(x / maxf(l, 0.01), 0, 1)); p.y = World.ground(p); return [p, d]
	return [way[-1], Vector3.BACK]

# --- who takes part ------------------------------------------------------------------------------------------------
func begin(_s: Dictionary) -> void:
	_plan(); if len_ < 1.0: return
	_clear(); var a := at(8.0); var d: Vector3 = a[1]; _set = Node3D.new(); _set.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(_set)
	scooter = Vehicle.make("scooter", Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), a[0] + Vector3.UP * 0.15), Color(0.80, 0.08, 0.06)); scooter.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(scooter); main.vehicles.append(scooter)
	for i in 2: bikes.append(_bike(i))
	_stall(); st = "wait"; held = 0.0; left = TIME; _t = 0.0; _jumps = river().stats.jumps; track.clear()
	for i in range(26, 0, -1): var p: Vector3 = a[0] - d * i; p.y = World.ground(p); track.append(p)
	for i in 2: _pose(bikes[i], 1.0)
func _bike(i: int) -> Node3D:
	var v := Node3D.new(); _set.add_child(v); var m := Vehicle.model("police_bike", Color.WHITE); v.add_child(m); v.set_meta("model", m)
	var who := []; for k in 2:      # khaki, moustache or not, cap on the head; the second one holds on
		var q := CharacterRig.make("man_formal", {"skin": Npc.SKINS[(i * 2 + k + 1) % 4], "top": Color(0.62, 0.48, 0.28), "bottom": Color(0.52, 0.40, 0.23), "plain": true}); q.name = ["driver", "second"][k]; q.transform = Vehicle.seat_xf("police_bike"); q.sit = 1; who.append(q); v.add_child(q); Uniform.cap(q)
	var r: CharacterRig = who[0]; var two: CharacterRig = who[1]; r.ride = Stunts.pose("police_bike"); r.position.z += r.ride.fwd; r.ride.hand = r.transform.affine_inverse() * r.ride.hand; two.position = Seats.BEHIND.police_bike; two.act = "wave" if i else ""
	for q: CharacterRig in [r, two]: q.ready.connect(func(): q.animate(0.3))
	var l := OmniLight3D.new(); l.name = "lamp"; l.omni_range = 7.0; l.position = Vector3(0, 1.3, 0.7); v.add_child(l); var s := AudioStreamPlayer3D.new(); s.name = "siren"; s.stream = Sfx.stream("siren"); s.unit_size = 9; s.max_distance = 140; s.volume_db = -11; v.add_child(s)
	var p := VehicleFx.puff(16, 1.1, 0.4, 1.9, Color(0.78, 0.68, 0.54, 0.34)); p.position = Vector3(0, 0.15, -0.9); p.emitting = false; v.add_child(p); _dust.append(p)
	v.set_meta("at", 14.0 - i * 6.0); v.set_meta("sp", 0.0); v.set_meta("side", 1.0 if i else -1.0); v.set_meta("off", 0.0); return v
## The woman in the orange sari sells fruit half way. She has seen worse than this.
func _stall() -> void:
	var P := World.P; var x := len_ * 0.45; var a := at(x); for i in 30:
		a = at(len_ * 0.45 + i * 4.0); var e := P.nearest(a[0], 9, 2); var w: float = P.ewidth(e[0]) if e[0] >= 0 else 6.0; var q: Vector3 = a[0] + (a[1] as Vector3).cross(Vector3.UP) * -(w * 0.5 + 0.9)
		if not Plot.house(P, Vector2(q.x, q.z), 1.2) and not P.on_road(q, -0.3): break
	var e := P.nearest(a[0], 9, 2); var w: float = P.ewidth(e[0]) if e[0] >= 0 else 6.0; var d: Vector3 = a[1]; var n := d.cross(Vector3.UP) * -1.0; var p: Vector3 = a[0] + n * (w * 0.5 + 0.9); p.y = World.ground(p)
	var c := Node3D.new(); _set.add_child(c); c.global_position = p; c.rotation.y = atan2(-n.x, -n.z); var m := MeshInstance3D.new(); m.mesh = RedChase._stand(); c.add_child(m)
	_seller = Tales.who(c, main.player, Vector3(0.3, 0.0, -0.75), 0.0, "woman_sari", "", {"top": Color(0.95, 0.45, 0.08), "bottom": Color(0.95, 0.45, 0.08), "drape": Color(1.0, 0.55, 0.12)}); _seller.set_meta("keep", true)

# --- the ride ------------------------------------------------------------------------------------------------------
## Each bike keeps to its own side of your line, as far out as the street is wide.
func _pose(v: Node3D, k: float) -> void:
	var s: float = v.get_meta("at"); var i := clampi(int(s), 1, track.size() - 2); var p := track[i].lerp(track[i + 1], clampf(s - i, 0, 1)); var d := (track[mini(i + 3, track.size() - 1)] - track[maxi(i - 3, 0)]) * Vector3(1, 0, 1); if d.length() < 0.5: return
	d = d.normalized(); var e := World.P.nearest(p, 9, 2); var w: float = World.P.ewidth(e[0]) if e[0] >= 0 else 6.0; var n := d.cross(Vector3.UP); var mid: Vector3 = World.P.along(e[0], e[1])[0] if e[0] >= 0 else p
	var want := clampf((p - mid).dot(n) + float(v.get_meta("side")) * 1.9, -w * 0.5 + 0.5, w * 0.5 - 0.5) - (p - mid).dot(n) if e[0] >= 0 and e[2] < w else float(v.get_meta("side")) * 1.7
	var off: float = lerpf(v.get_meta("off"), want, k * 0.4); v.set_meta("off", off); p += n * off; p.y = World.surface(p + Vector3.UP * 0.4, 0.8, 3.0); if p.y == INF: p.y = World.ground(p)
	var b := Basis.looking_at(-d, Vector3.UP); var turn := angle_difference(v.global_rotation.y, b.get_euler().y); v.global_position = p; v.global_basis = v.global_basis.orthonormalized().slerp(b, k); (v.get_meta("model") as Node3D).rotation.z = lerpf((v.get_meta("model") as Node3D).rotation.z, clampf(turn * 2.5, -0.5, 0.5), k)
func step(s: Dictionary, dt: float) -> int:
	if len_ < 1.0: return 1
	if not is_instance_valid(scooter): begin(s); return 0
	var P: Player = main.player; var M: Missions = main.missions; var R := river(); _t += dt
	if st == "wait":
		M.marker = scooter.global_position; M.objective.emit("Take the red scooter", M.mission().title)
		if P.vehicle == scooter: st = "run"; Tales.toast("★★★★", "Two bikes, four policemen. To the river, and do not stop at the steps!", true); for b in bikes: b.get_node("siren").play()
		return 0
	_ride(dt); var swam: bool = R.stats.jumps > _jumps or P.vehicle == null and P._swim > 0.5
	if st == "run" and swam: st = "swim"; stats.jumped = 1; for b in bikes: if not b.has_meta("down"): _crash(b)
	if st == "swim":
		M.marker = R.at(R.low.x + 3.0, R.low.y + 0.1, R.low.z); M.objective.emit("Swim to the steps. They will not come into this water", M.mission().title)
		if P.vehicle == null and P._swim < 0.1 and P.is_on_floor() and Sea.wade(P.global_position) < 0.3: stats.done += 1; GameState.count("river_run"); Tales.toast("Gone!", "Nobody writes a report about a wet uniform."); return 1
		return 0
	left -= dt; var here := scooter.global_position; M.marker = at(len_)[0]; var far := Vector2(M.marker.x - here.x, M.marker.z - here.z).length(); var in_ := R.n.to_local(here)
	if in_.z > -7.0 and absf(in_.x) < R.W + 2.0: M.marker = R.at(R.W - 2.0, -R.D + 2.0, R.low.z + 7.0)
	if track[-1].distance_to(here) > 1.0: var o := track[-1]; var n := int(o.distance_to(here)); for i in n: track.append(o.lerp(here, (i + 1.0) / n))
	_shut -= dt; if _shut <= 0.0: _shut = 0.5; _free(here)
	var v := absf(scooter.speed); var near: float = INF; for b in bikes: if not b.has_meta("down"): near = minf(near, b.global_position.distance_to(here))
	held = held + dt if near < 11.0 and (v < 1.6 or P.vehicle != scooter) else maxf(0.0, held - dt * 2.0)
	M.objective.emit(("Down the stone slide, into the river!" if in_.z > -9.0 and absf(in_.x) < R.W + 4.0 else "To the river steps    %d m    %d s    ★★★★" % [int(far), maxi(0, int(left))]) if held < 0.5 else "GO, GO! They have you in %.1f" % maxf(0.0, CATCH - held), M.mission().title)
	if is_instance_valid(_seller) and _look == 0.0 and v > 3.0 and _seller.global_position.distance_to(here) < 9.0: _glance()
	if held >= CATCH or left <= 0.0:
		stats.caught += 1; Tales.toast("Caught", "A night in the cell, and a friend who pays. Once more.", true); if P.vehicle == scooter: P.leave_vehicle()
		P.teleport(at(5.0)[0] + Vector3.UP * 0.2, P.heading); begin(s)
	return 0
func _ride(dt: float) -> void:
	if track.size() > 700: track = track.slice(300); for b in bikes: b.set_meta("at", float(b.get_meta("at")) - 300.0)
	var v := absf(scooter.speed) if is_instance_valid(scooter) and main.player.vehicle == scooter else 0.0; var sides := 0
	for i in 2:
		var b := bikes[i]; if b.has_meta("down"): _fall(b, dt); continue
		var gap: float = track.size() - 1.0 - float(b.get_meta("at")); var want_gap := 4.2 + 2.6 * sin(_t * 0.55 + i * PI) if v > 4.0 else 6.5 + i * 2.5; var sp: float = b.get_meta("sp"); var want := clampf(v + (gap - want_gap) * 0.7, 0.0, 24.0); if gap < 2.2: want = minf(want, v * 0.8)
		sp = move_toward(sp, want, dt * (10.0 if want > sp else 17.0)); b.set_meta("sp", sp); b.set_meta("at", minf(float(b.get_meta("at")) + sp * dt, track.size() - 2.2)); _pose(b, 1.0 - exp(-8.0 * dt)); _dust[i].emitting = sp > 6.0
		var l: OmniLight3D = b.get_node("lamp"); l.light_color = Color(0.2, 0.4, 1.0) if int(_t * 5) % 2 == i else Color(1.0, 0.15, 0.1); l.light_energy = 0.8 + 2.5 * World.night
		for w in (b.get_meta("model") as Node3D).find_children("wheel*", "", true, false): w.rotate_x(sp * dt / 0.34)
		(b.get_node("driver") as CharacterRig).animate(dt); (b.get_node("second") as CharacterRig).animate(dt); if is_instance_valid(scooter) and b.global_position.distance_to(scooter.global_position) < 9.0: sides += 1
		if fmod(_t + i * 3.1, 6.2) < dt: Bubble.on(b.get_node("second"), 2.0).put(shouts[(int(_t / 3.1) + i) % shouts.size()], 2.2)
		if _edge(b.global_position): _crash(b)
	stats.both += int(sides == 2)
	if _look > 0.0: _glance_step(dt / maxf(Engine.time_scale, 0.05))
## Is this over the edge of the steps?
func _edge(p: Vector3) -> bool: var q := river().n.to_local(p); return q.z > -1.2 and q.z < 12.0 and absf(q.x) < river().W + 3.0
## Where the steps begin: one bike goes over the edge and somersaults, both riders fly off and roll.
func _crash(b: Node3D) -> void:
	b.set_meta("down", true); stats.crashed += 1; var f := b.global_basis.z * Vector3(1, 0, 1); var sp: float = minf(b.get_meta("sp"), 9.0); b.set_meta("v", f.normalized() * (sp * 0.6 + 1.5) + Vector3.UP * 3.0); b.set_meta("w", Vector3(3.2, 0.6, float(b.get_meta("side")) * 2.0)); b.get_node("siren").stop(); Sfx.at("crash", b.global_position, -2)
	for k: String in ["driver", "second"]: var r: CharacterRig = b.get_node(k); r.top_level = true; r.force_update_transform(); r.ride = {}; r.sit = 0; Ragdoll.start(r, f.normalized() * sp * 0.6 + Vector3.UP * (2.6 if k == "second" else 1.8) + b.global_basis.x * float(b.get_meta("side")) * 0.8)
	var i := bikes.find(b); _dust[i].emitting = false
func _fall(b: Node3D, dt: float) -> void:
	for k: String in ["driver", "second"]: var r: CharacterRig = b.get_node_or_null(k); if r and r.rag and r.rag.time < 9.0: r.rag.tick(dt)
	if b.has_meta("lies"): return
	var v: Vector3 = b.get_meta("v"); var w: Vector3 = b.get_meta("w"); v.y -= 9.8 * dt; var p := b.global_position + v * dt; var y := World.surface(p + Vector3.UP * 0.8, 0.9, 5.0); if y == INF: y = World.ground(p)
	b.rotate_object_local(Vector3.RIGHT, w.x * dt); b.rotate_object_local(Vector3.BACK, w.z * dt)
	if p.y < y + 0.25 and v.y < 0.0:
		p.y = y + 0.25; v = Vector3(v.x * 0.62, -v.y * 0.32, v.z * 0.62); w *= 0.55; if absf(v.y) > 0.8: Sfx.at("hit", p, -4, 0.7)
		if Vector2(v.x, v.z).length() < 0.5 and absf(v.y) < 0.7:
			b.set_meta("lies", true); var h := b.global_rotation.y; var n := Vector3.UP; var a := World.surface(p + Vector3(0, 0.8, 0.5), 0.9, 4.0); var c := World.surface(p + Vector3(0, 0.8, -0.5), 0.9, 4.0); if a != INF and c != INF: n = Vector3(0, 1, c - a).normalized()
			b.global_basis = Basis(Quaternion(Vector3.UP, n)) * Basis(Vector3.UP, h) * Basis(Vector3.BACK, PI * 0.47 * float(b.get_meta("side")))
	b.global_position = p; b.set_meta("v", v); b.set_meta("w", w)
## Time slows for a moment: she smiles over her fruit, you look back, and there they are behind you.
func _glance() -> void:
	stats.passed += 1; _look = 0.001; _seller.act = "wave"; if Settings.v.calm or main.player.vehicle != scooter: _look = -1.0; return
	Engine.time_scale = 0.22; _lens = Camera3D.new(); _lens.fov = 48; _lens.near = 0.05; _lens.far = 2600; _set.add_child(_lens); _lens.current = true; main.cam.active = false; main.hud.visible = false; _glance_step(0.0)
func _glance_step(real: float) -> void:
	_look += real; if not is_instance_valid(_lens) or _look > 2.6 or main.player.vehicle != scooter: _glance_end(); return
	var X := scooter.global_transform; var s := _seller.global_position + Vector3.UP * 1.45; var rig: CharacterRig = main.player.rig
	if _look < 1.1: var to := (X.origin - s) * Vector3(1, 0, 1); _lens.look_at_from_position(s + to.normalized().rotated(Vector3.UP, 0.5) * 1.7 + Vector3.UP * 0.1, s, Vector3.UP)
	else: _lens.look_at_from_position(X * Vector3(-0.9, 1.35, 2.3), X * Vector3(0.0, 1.35, -1.2), Vector3.UP); rig.head_look = Vector2(-1.1, 0.0)
func _glance_end() -> void:
	_look = -1.0; if not is_instance_valid(_lens): return
	_lens.queue_free(); _lens = null; Engine.time_scale = 1.0; main.cam.active = true; main.hud.visible = true; main.cam.cam.current = true; main.player.rig.head_look = Vector2.ZERO
## The way ahead is free of lorries, further off than you can see well.
func _free(here: Vector3) -> void:
	var v: Errand = main.rounds.van if is_instance_valid(main.rounds.van) else null; if v and v.global_position.distance_to(here) > 40.0: main.rounds._stop()
	var C: Array = main.traffic.cars; for i in range(C.size() - 1, -1, -1):
		var p: Vector3 = C[i].global_position; if p.distance_to(here) < 55.0 or p.distance_to(here) > 260.0: continue
		for k in range(1, way.size()): if Geometry3D.get_closest_point_to_segment(p, way[k - 1], way[k]).distance_to(p) < 5.0: C[i].queue_free(); C.remove_at(i); break
func _clear() -> void:
	_glance_end(); _look = 0.0; bikes.clear(); _dust.clear(); _seller = null; if is_instance_valid(_set): _set.queue_free()
	_set = null; st = ""; track = PackedVector3Array(); var c := scooter; scooter = null; if not is_instance_valid(c): return
	if main.player.vehicle == c: main.get_tree().create_timer(40.0, false).timeout.connect(_take.bind(c))
	else: _take(c)
func _take(c: Variant) -> void: if is_instance_valid(c) and main.player.vehicle != c: main.vehicles.erase(c); c.queue_free()
func stop() -> void: _clear()
