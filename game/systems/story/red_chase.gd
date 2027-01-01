class_name RedChase extends Node3D
## One take through the market: you drive the red car, two police jeeps stay behind you, tyres smoke, and boxes fly.
## The jeeps drive in your own tracks, so they find every way that you find.
const GAP := [10.0, 19.0]
const TIME := 120.0
const CATCH := 4.5                   # seconds you may stand before they have you
var main: Node
var way := PackedVector3Array()
var len_ := 0.0
var start := Vector3.INF
var goal := Vector3.INF
var car: Vehicle = null
var jeeps: Array[Jeep] = []
var things: Array = []               # [node, place, size]: what stands in the way and can fly
var track := PackedVector3Array()    # a point for every metre you drove
var st := ""                         # wait, run
var held := 0.0
var left := TIME
var stats := {"boxes": 0, "caught": 0, "done": 0}
var _smoke: Array[CPUParticles3D] = []
var _bits: Array[CPUParticles3D] = []
var _bi := 0
var _planned := false
var _set: Node3D = null

## A police jeep that follows a trail. It has the look, the lights and the siren of the real ones.
class Jeep extends Responder:
	var owner_: RedChase
	var at := 0.0                    # metres along the track
	var sp := 0.0
	func _physics_process(dt: float) -> void:
		_t += dt; for i in 2: _blue[i].emission_energy_multiplier = 4.0 if (int(_t * 5) + i) % 2 == 0 else 0.3
		var l: OmniLight3D = get_node("lamp"); l.light_color = Color(0.2, 0.4, 1) if int(_t * 5) % 2 == 0 else Color(1, 0.15, 0.1); l.light_energy = 1.0 + 3.0 * World.night
		for w in _wheels: w.rotate_x(sp * dt / 0.34)
static func jeep(o: RedChase, i: int) -> Jeep:
	var r := Jeep.new(); r.owner_ = o; r.kind = "police"; r.force = o.main.force; r.size = Vehicle.SPECS.police.size; r._model = Vehicle.model("police", Color.WHITE); r.add_child(r._model); for w in r._model.find_children("wheel*", "", true, false): r._wheels.append(w)
	var d := TrafficCar.driver("police", 40 + i); if d: d.name = "driver"; r.add_child(d); Uniform.cap(d)
	return r

func arrive() -> void: _clear(); _planned = false; start = Vector3.INF; goal = Vector3.INF; way = PackedVector3Array()
func tick() -> bool: return false
func spot(n: String) -> Vector3: _plan(); return goal if n == "end" else start
## A long way over real streets, wide enough for a chase.
func _plan() -> void:
	if _planned: return
	_planned = true; var P := World.P; var c: Vector3 = main.spawn_point(); var best := PackedVector3Array(); var bl := 0.0
	for i in 18:
		var a := i * 2.39996 + 0.7; var g := c + Vector3(cos(a), 0, sin(a)) * (520.0 + 25.0 * i); if maxf(absf(g.x), absf(g.z)) > P.R - 70.0: continue
		var L := P.route(c, g); var l := 0.0; var wide := 0.0
		for k in range(1, L.size()): var u := L[k].distance_to(L[k - 1]); l += u; var e := P.nearest(L[k], 9, 2); wide += u * (1.0 if e[0] >= 0 and P.ewidth(e[0]) > 5.5 else 0.35)
		if wide > bl: bl = wide; best = L
		if bl > 760.0: break
	len_ = 0.0; way = PackedVector3Array(); if bl < 180.0: return
	for k in best.size(): if way.is_empty() or Vector2(best[k].x - way[-1].x, best[k].z - way[-1].z).length() > 1.0: way.append(best[k])
	for k in range(1, way.size()):
		len_ += way[k].distance_to(way[k - 1]); if len_ > 780.0: way.resize(k + 1); break
	var gone := 0.0; for k in range(1, way.size()):      # after a good while it ends before the first narrow lane
		gone += way[k].distance_to(way[k - 1]); var e := P.nearest(way[k], 9, 2)
		if gone > 420.0 and (e[0] < 0 or P.ewidth(e[0]) < 5.5): way.resize(k); break
		if gone > 420.0 and k + 1 < way.size() and ((way[k] - way[k - 1]) * Vector3(1, 0, 1)).normalized().dot(((way[k + 1] - way[k]) * Vector3(1, 0, 1)).normalized()) < 0.2: way.resize(k); break      # nor behind a hairpin
	len_ = 0.0; for k in range(1, way.size()): len_ += way[k].distance_to(way[k - 1])
	start = at(12.0)[0]; goal = at(len_ - 4.0)[0]
func at(x: float) -> Array:
	x = clampf(x, 0.0, len_ - 0.1); for k in range(1, way.size()):
		var l := way[k].distance_to(way[k - 1]); if x > l and k < way.size() - 1: x -= l; continue
		var d := ((way[k] - way[k - 1]) * Vector3(1, 0, 1)).normalized(); var p := way[k - 1].lerp(way[k], clampf(x / maxf(l, 0.01), 0, 1)); p.y = World.ground(p); return [p, d]
	return [way[-1], Vector3.BACK]
var _shut := 0.0
## The street is closed for the film: whoever stands or drives on the way ahead, too far off to be seen well, is gone.
func _free(here: Vector3) -> void:
	var v: Errand = main.rounds.van if is_instance_valid(main.rounds.van) else null; if v and v.global_position.distance_to(here) > 40.0: main.rounds._stop()      # nor the rubbish and gas rounds
	var C: Array = main.traffic.cars; for i in range(C.size() - 1, -1, -1):
		var p: Vector3 = C[i].global_position; if p.distance_to(here) < 55.0 or p.distance_to(here) > 260.0: continue
		for k in range(1, way.size()):
			if Geometry3D.get_closest_point_to_segment(p, way[k - 1], way[k]).distance_to(p) < 5.0: C[i].queue_free(); C.remove_at(i); break
func _clear() -> void:
	_film_end()
	for j in jeeps: if is_instance_valid(j): j.queue_free()
	jeeps.clear(); things.clear(); _smoke.clear(); _bits.clear(); if is_instance_valid(_set): _set.queue_free()
	_set = null; st = ""; track = PackedVector3Array()
	if is_instance_valid(car) and main.player.vehicle == car: main.get_tree().create_timer(40.0, false).timeout.connect(_take.bind(car))
	elif is_instance_valid(car): _take(car)
	car = null
func _take(c: Variant) -> void: if is_instance_valid(c) and main.player.vehicle != c: main.vehicles.erase(c); c.queue_free()
func begin(_s: Dictionary) -> void:
	_plan(); if start == Vector3.INF: return
	_clear(); var a := at(12.0); var d: Vector3 = a[1]; _set = Node3D.new(); _set.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(_set)
	car = Vehicle.make("sport", Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), a[0] + Vector3.UP * 0.15), Color(0.72, 0.03, 0.03)); car.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(car); main.vehicles.append(car); _market()
	for x in [-0.8, 0.8]: var p := VehicleFx.puff(34, 1.7, 0.5, 2.8, Color(0.86, 0.85, 0.84, 0.40)); p.position = Vector3(x, 0.2, -1.6); car.add_child(p); _smoke.append(p)
	for i in 3: var q := CPUParticles3D.new(); q.emitting = false; q.one_shot = true; q.explosiveness = 1.0; q.amount = 16; q.lifetime = 1.3; q.direction = Vector3.UP; q.spread = 65; q.initial_velocity_min = 3; q.initial_velocity_max = 8; q.angular_velocity_min = -400; q.angular_velocity_max = 400; q.gravity = Vector3(0, -12, 0); var b := MeshBuilder.new(); b.box("wood", Vector3.ZERO, Vector3(0.34, 0.03, 0.12), Color(0.72, 0.55, 0.34), "fblrtd"); b.lathe("flat", Vector3(0.1, 0.1, 0), [Vector2(0, -0.06), Vector2(0.06, 0), Vector2(0, 0.06)], 6, Color(0.95, 0.45, 0.08)); q.mesh = b.commit(); _set.add_child(q); _bits.append(q)
	for i in 2: var j := jeep(self, i); _set.add_child(j); jeeps.append(j)
	st = "wait"; held = 0.0; left = TIME; _seed()
## The trail starts behind the car, so the jeeps have somewhere to stand.
func _seed() -> void:
	track.clear(); var a := at(12.0); var d: Vector3 = a[1]; for i in range(34, 0, -1): var p: Vector3 = a[0] - d * i; p.y = World.ground(p); track.append(p)
	for i in 2: jeeps[i].at = track.size() - 13.0 - i * 9.0; jeeps[i].sp = 0.0; _pose(jeeps[i], 1.0)
func _pose(j: Jeep, k: float) -> void:
	var i := clampi(int(j.at), 1, track.size() - 2); var p := track[i].lerp(track[i + 1], clampf(j.at - i, 0, 1)); var d := (track[mini(i + 3, track.size() - 1)] - track[maxi(i - 3, 0)]); if d.length() < 0.5: return
	j.global_position = p; j.global_basis = j.global_basis.orthonormalized().slerp(Basis.looking_at(-d.normalized(), Vector3.UP), k)
## Fruit stands at both sides and boxes on the road, from the second bend to the last street.
func _market() -> void:
	var g := RandomNumberGenerator.new(); g.seed = 32; var cr := _crates(); var stand := _stand(); var x := 95.0; var i := 0
	while x < len_ - 60.0:
		var a := at(x); var d: Vector3 = a[1]; var n := d.cross(Vector3.DOWN); var e := World.P.nearest(a[0], 9, 2); var w: float = World.P.ewidth(e[0]) if e[0] >= 0 else 6.0; var sd := 1.0 if i % 2 else -1.0
		if i % 5 in [1, 3]: _thing(cr, a[0] + n * sd * g.randf_range(0.2, maxf(0.3, w * 0.28)), d, 1.0)      # on the road, one side is always free
		else: _thing(stand, a[0] + n * sd * (w * 0.5 - 0.5), n * -sd, 1.4)
		x += g.randf_range(17.0, 27.0); i += 1
func _thing(m: ArrayMesh, p: Vector3, d: Vector3, r: float) -> void: p.y = World.ground(p); var o := MeshInstance3D.new(); o.mesh = m; o.visibility_range_end = 170; _set.add_child(o); o.global_position = p; o.rotation.y = atan2(d.x, d.z); things.append([o, p, r])
static func _crates() -> ArrayMesh:
	var b := MeshBuilder.new(); for q in [[-0.42, 0.0, 0.0], [0.42, 0.0, 0.1], [0.0, 0.55, 0.05], [0.05, 0.0, 0.85]]:
		for k in 3: b.box("wood", Vector3(q[0], q[1] + 0.10 + k * 0.17, q[2]), Vector3(0.74, 0.13, 0.52), Color(0.74, 0.57, 0.35).darkened(k * 0.06), "fblrtd")
		for f in 5: b.lathe("flat", Vector3(q[0] - 0.24 + f * 0.12, q[1] + 0.54, q[2] + (0.1 if f % 2 else -0.1)), [Vector2(0, -0.08), Vector2(0.09, 0), Vector2(0, 0.08)], 7, Color(0.94, 0.45, 0.08))
	return b.commit()
static func _stand() -> ArrayMesh:
	var b := MeshBuilder.new(); b.box("wood", Vector3(0, 0.42, 0), Vector3(2.0, 0.84, 0.8), Color(0.45, 0.33, 0.22), "fblr"); b.box("wood", Vector3(0, 0.86, 0.05), Vector3(2.2, 0.06, 1.0), Color(0.60, 0.45, 0.28), "fblrtd")
	for x in [-1.0, 1.0]: b.box("wood", Vector3(x, 1.15, -0.4), Vector3(0.06, 2.3, 0.06), Color(0.5, 0.38, 0.24)); b.box("wood", Vector3(x, 1.0, 0.5), Vector3(0.05, 2.0, 0.05), Color(0.5, 0.38, 0.24))
	for i in 6: b.quad("cloth", Vector3(-1.2 + i * 0.4, 2.0, 0.75), Vector3(-0.8 + i * 0.4, 2.0, 0.75), Vector3(-0.8 + i * 0.4, 2.35, -0.55), Vector3(-1.2 + i * 0.4, 2.35, -0.55), Color(0.85, 0.16, 0.12) if i % 2 else Color(0.96, 0.93, 0.84)); b.quad("cloth", Vector3(-1.2 + i * 0.4, 2.35, -0.55), Vector3(-0.8 + i * 0.4, 2.35, -0.55), Vector3(-0.8 + i * 0.4, 2.0, 0.75), Vector3(-1.2 + i * 0.4, 2.0, 0.75), Color(0.6, 0.12, 0.1) if i % 2 else Color(0.7, 0.68, 0.6))
	var C := [Color(0.95, 0.45, 0.08), Color(0.80, 0.10, 0.08), Color(0.35, 0.60, 0.15), Color(0.95, 0.80, 0.15)]; for i in 4: for k in 12: b.lathe("flat", Vector3(-0.85 + i * 0.52 + (k % 4) * 0.12, 0.96 + 0.08 * (k / 8), -0.2 + (k / 4) * 0.16), [Vector2(0, -0.07), Vector2(0.052, -0.05), Vector2(0.075, 0), Vector2(0.052, 0.05), Vector2(0, 0.062)], 9, C[i].darkened(0.10 * ((k * 7) % 3) / 2.0))
	return b.commit()
func _burst(q: Array) -> void:
	(q[0] as Node3D).hide(); things.erase(q); stats.boxes += 1; var p := _bits[_bi]; _bi = (_bi + 1) % _bits.size(); p.global_position = q[1] + Vector3.UP * 0.6; p.restart(); p.emitting = true; Sfx.at("hit", q[1], -2, randf_range(0.7, 1.1))
func step(s: Dictionary, dt: float) -> int:
	if start == Vector3.INF: return 1
	if not is_instance_valid(car): begin(s); return 0
	var P: Player = main.player; var M: Missions = main.missions
	if st == "film": return 0 if _run(dt) else 1
	if st == "wait":
		M.marker = car.global_position; M.objective.emit("Get into the red car", M.mission().title); for p in _smoke: p.emitting = false
		if P.vehicle == car: st = "run"; Tales.toast("Camera... and GO!", "Through the market to the other end. The jeeps must not touch you."); Sfx.play("horn_car", -4)
		return 0
	M.marker = goal; left -= dt; var here := car.global_position; if track[-1].distance_to(here) > 1.0: var o := track[-1]; var n := int(o.distance_to(here)); for i in n: track.append(o.lerp(here, (i + 1.0) / n))
	_shut -= dt; if _shut <= 0.0: _shut = 0.5; _free(here)
	if track.size() > 700: track = track.slice(300); for j in jeeps: j.at -= 300.0
	var v := absf(car.speed); var gas := GameInput.throttle() > 0.3; for p in _smoke: p.emitting = gas and v < 9.0 or absf(car._steer) > 0.35 and v > 9.0
	for i in 2:
		var j := jeeps[i]; var gap := track.size() - 1.0 - j.at - 2.2; var want := clampf(v + (gap - GAP[i]) * 0.55, 0.0, 25.0 if i == 0 else 24.0); if gap < 6.0 + i * 8.0: want = 0.0
		j.sp = move_toward(j.sp, want, dt * (9.0 if want > j.sp else 16.0)); j.at = minf(j.at + j.sp * dt, track.size() - 2.5); _pose(j, 1 - exp(-7.0 * dt))
	for q in things.duplicate(): if here.distance_squared_to(q[1]) < pow(1.7 + q[2], 2): _burst(q); car.speed *= 0.86
	var close: float = track.size() - 1.0 - jeeps[0].at; held = held + dt if v < 1.6 and close < 13.0 else maxf(0.0, held - dt * 2.0)
	M.objective.emit("Drive to the other end of the market    %d m    %d s" % [int(Vector2(goal.x - here.x, goal.z - here.z).length()), maxi(0, int(left))] if held < 0.5 else "GO, GO! They have you in %.1f" % maxf(0.0, CATCH - held), M.mission().title)
	if P.vehicle != car and held < CATCH: held += dt * 0.6
	if held >= CATCH or left <= 0.0: stats.caught += 1; Tales.toast("Cut! Cut! Cut!", "They caught you. The director wants it once more, from the start." if held >= CATCH else "Too slow. My grandmother overtakes you. Once more!", true); if P.vehicle == car: P.leave_vehicle(); P.teleport(at(9.0)[0] + Vector3.UP * 0.2, P.heading)
	if held >= CATCH or left <= 0.0: begin(s); return 0
	if Vector2(goal.x - here.x, goal.z - here.z).length() < 13.0: stats.done += 1; GameState.count("red_chase"); Tales.toast("CUT! What a take!", "%d boxes flew. The fruit is already paid." % stats.boxes); return 0 if _film() else 1
	return 0

# --- what the director filmed -----------------------------------------------------------------
## Your own drive once more, through his three cameras: at the front wheel, from above through the leaves, and low behind the car.
const SHOT := 2.9
const FILM_V := 13.0
var _lens: Camera3D = null
var _leaf: MeshInstance3D = null
var _ft := 0.0
var _from := 0.0
func _film() -> bool:
	if main.player.vehicle != car or track.size() < 170: return false
	_from = clampf(track.size() * 0.45, 42.0, track.size() - SHOT * 3.0 * FILM_V - 6.0); _ft = 0.0; _lens = Camera3D.new(); _lens.fov = 62; _lens.near = 0.04; _lens.far = 2600; _set.add_child(_lens); _lens.current = true; var b := MeshBuilder.new(); var r := RandomNumberGenerator.new(); r.seed = 5
	for i in 130:      # a branch at the edge of the picture, every leaf with a stalk end, a belly and a tip, folded a little
		var a := r.randf() * TAU; var far := r.randf(); var d := r.randf_range(0.66, 1.10); var c := Vector3(cos(a) * d * 1.55, sin(a) * d * 0.90, -1.2 - far * 0.5); var t := a + 2.4 + r.randf() * 1.3; var u := Vector3(cos(t), sin(t), r.randf_range(-0.5, 0.5)) * r.randf_range(0.055, 0.095); var w := Vector3(-u.y, u.x, 0.02) * 0.42; var col := Color(0.05, 0.13, 0.035).lerp(Color(0.14, 0.27, 0.06), r.randf()); var m := c - u * 0.25 - Vector3(0, 0, 0.012)
		for k: float in [1.0, -1.0]: var e := c - u * 0.25 + w * k; var n := c + u * 0.45 + w * k * 0.62; var q := c + u * 0.45; b.quad("flat", c - u, e, n, q, col.lightened(0.05 if k > 0 else 0.0)); b.quad("flat", c - u, q, n, e, col); var tip := c + u * 1.15; b.quad("flat", q, n, tip, q.lerp(tip, 0.5), col); b.quad("flat", q.lerp(tip, 0.5), tip, n, q, col)
	_leaf = MeshInstance3D.new(); _leaf.mesh = b.commit(); _leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _lens.add_child(_leaf); _leaf.hide()
	car.process_mode = Node.PROCESS_MODE_DISABLED; main.cam.active = false; main.hud.visible = false; GameInput.enabled = false; st = "film"; for p in _smoke: p.emitting = false
	return true
func _run(dt: float) -> bool:
	_ft += dt; var n := int(_ft / SHOT); if n > 2 or _ft > 0.6 and Input.is_action_just_pressed("interact"): _film_end(); return false
	var x := minf(_from + _ft * FILM_V, track.size() - 4.0); var i := int(x); var p := track[i].lerp(track[i + 1], x - i); var d := (track[mini(i + 3, track.size() - 1)] - track[maxi(i - 3, 0)]); if d.length() < 0.5: d = car.global_basis.z
	car.global_transform = Transform3D(car.global_basis.orthonormalized().slerp(Basis.looking_at(-d.normalized(), Vector3.UP), 1.0 - exp(-9.0 * dt)), p); for w in car._wheels: w.rotate_x(FILM_V * dt / 0.34)
	for k in 2: jeeps[k].at = clampf(x - 9.5 - k * 8.5, 2.0, track.size() - 3.0); jeeps[k].sp = FILM_V; _pose(jeeps[k], 1.0 - exp(-7.0 * dt))
	var T := car.global_transform; var from := Vector3.ZERO; var to := Vector3.ZERO; _leaf.visible = n == 1
	match n:
		0: from = T * Vector3(1.62, 0.46, 0.35); to = T * Vector3(0.95, 0.42, 2.1)
		1: var m := track[clampi(int(_from + SHOT * 1.55 * FILM_V), 0, track.size() - 1)]; from = m + Vector3(2.2, 8.5, 1.4); to = p + Vector3.UP * 0.5
		2: from = T * Vector3(-0.75, 0.36, -4.3); to = T * Vector3(0.1, 0.75, 3.0)
	from.y = maxf(from.y, World.ground(from) + 0.25); from += Vector3(sin(_ft * 23.0), cos(_ft * 31.0), 0) * (0.006 if n != 1 else 0.0); if from.distance_to(to) > 0.2: _lens.look_at_from_position(from, to, Vector3.UP)
	return true
func _film_end() -> void:
	if _lens == null: return
	_lens.queue_free(); _lens = null; _leaf = null; GameInput.enabled = true; main.cam.active = true; main.hud.visible = true; main.cam.cam.current = true; if not is_instance_valid(car): return
	car.process_mode = Node.PROCESS_MODE_PAUSABLE; var p := track[-1]; var d := p - track[maxi(0, track.size() - 5)]; car.global_transform = Transform3D(Basis.looking_at(-d.normalized(), Vector3.UP) if d.length() > 0.5 else car.global_basis, p + Vector3.UP * 0.1); car.speed = 0.0; car.velocity = Vector3.ZERO; car.reset_physics_interpolation(); main.cam.snap()
func stop() -> void: _clear()
