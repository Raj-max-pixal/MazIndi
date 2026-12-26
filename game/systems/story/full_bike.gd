class_name FullBike extends Node3D
## Five friends, one motorbike. They climb on one after the other, somebody counts, and the bike gets slower and wobbles more with each of them.
const AT := [Vector3(0, 0.17, 0.20), Vector3(0, 0.13, -0.66), Vector3(0, 0.15, -0.98), Vector3(0, 0.18, -1.27), Vector3(0, 0.24, -1.46)]
const LOOK := ["man_tee", "man_shirt", "man_tee", "man_shirt", "woman_tee"]
const COUNT := ["One!", "Two!", "Three!", "Four! Move forward, move forward!", "Five! That is all! ... Is that all?"]
var main: Node
var stand := Vector3.INF
var goal := Vector3.INF
var bike: Vehicle = null
var folk: Array = []                 # [rig, state: wait, walk, climb, on, off, seconds, from]
var on_ := 0
var stats := {"most": 0, "done": 0}
var _spot: Fair.Spot
var _t := 0.0
var _n := 0.0
var _hud: Label3D
var _top := 0.0
var _say := 0.0
var going := false
func arrive() -> void:
	_clear(); if World.P == null: return
	var L: Array = main.life.facilities("college"); var C: Array = main.life.facilities("cinema"); if L.is_empty() or C.is_empty(): return
	var c: Vector3 = Life.front(L[0], 3.0); stand = World.P.roadside(c, 1.0, 1.2); stand.y = World.ground(stand); goal = Life.front(C[0], 3.0); var best := INF; for f in C: var g: Vector3 = Life.front(f, 3.0); var d := absf(g.distance_to(stand) - 420.0); if d < best: best = d; goal = g
func spot(_n2: String) -> Vector3: return stand
func _clear() -> void:
	for q in folk: if is_instance_valid(q[0]): q[0].queue_free()
	folk.clear(); on_ = 0; going = false; if _hud and is_instance_valid(_hud): _hud.queue_free()
	_hud = null; if _spot and is_instance_valid(_spot): _spot.queue_free()
	_spot = null; if is_instance_valid(bike): _light(); if main.player.vehicle != bike: main.vehicles.erase(bike); bike.queue_free()
	bike = null; stand = Vector3.INF
func _light() -> void: if is_instance_valid(bike): bike.spec.top = _top
## They stand by the road as long as you are near.
func _build() -> void:
	var e := World.P.nearest(stand, 8, 4); var d: Vector3 = World.P.along(e[0], e[1])[1] if e[0] >= 0 else Vector3.FORWARD; var m: Vector3 = World.P.along(e[0], e[1])[0] if e[0] >= 0 else stand; var in_ := (m - stand).normalized(); var yaw := atan2(d.x, d.z); var p := stand + in_ * 1.3; p.y = World.ground(p) + 0.1
	bike = Vehicle.make("bike", Transform3D(Basis(Vector3.UP, yaw), p), Color(0.62, 0.07, 0.06)); bike.spec = bike.spec.duplicate(); _top = bike.spec.top; bike.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(bike); main.vehicles.append(bike)
	for i in 5: var r := CharacterRig.make(LOOK[i], Tales.col(LOOK[i], i * 7 + 3)); add_child(r); var q := stand - in_ * 0.7 + d * (-1.6 + i * 0.75); q.y = World.ground(q) + 0.04; r.global_position = q; r.rotation.y = atan2(in_.x, in_.z); r.until(80); folk.append([r, "wait", 0.0, q])
	_spot = Tales.use(self, stand - in_ * 0.2, "\"Will you take us to the cinema? All of us?\"", _agree); _hud = Label3D.new(); _hud.billboard = BaseMaterial3D.BILLBOARD_ENABLED; _hud.font = Style.font(true, 700); _hud.font_size = 120; _hud.pixel_size = 0.005; _hud.outline_size = 26; _hud.modulate = Style.MARI; _hud.no_depth_test = true; _hud.visible = false; add_child(_hud)
func _agree() -> void:
	if main.player.vehicle != null or bike == null: return
	main.player.enter_vehicle(bike); going = true; _t = 0.0; if _spot: _spot.queue_free(); _spot = null
	GameState.toast.emit("Hold it steady", "They get on one by one. Wait until everybody sits, or ride off with fewer.")
func seated() -> int: return folk.filter(func(q): return q[1] == "on").size()
func tick() -> bool: return false
func _process(dt: float) -> void:
	if stand == Vector3.INF or main.state != main.PLAY: return
	var P: Player = main.player
	if folk.is_empty():
		if P.global_position.distance_to(stand) < 60 and main.life.room == null and GameState.hour > 7 and GameState.hour < 22: _build()
		return
	if not is_instance_valid(bike): var s := stand; _clear(); stand = s; return
	_t += dt; _say -= dt; var climbing := false
	for i in folk.size():
		var q: Array = folk[i]; var r: CharacterRig = q[0]; q[2] += dt
		match q[1]:
			"wait":
				r.act = ["", "wave", "talk", "", "clap"][i] if fmod(_t + i, 7.0) < 3.0 else ""; r.animate(dt)
				if going and not climbing and P.vehicle == bike and absf(bike.speed) < 0.6 and i == seated() and _t > 0.8: q[1] = "walk"; q[2] = 0.0
				climbing = climbing or going
			"walk":
				climbing = true; var to: Vector3 = bike.global_transform * (AT[i] + Vector3(0.75, 0, 0)); to.y = r.global_position.y; var g := to - r.global_position; if absf(bike.speed) > 1.5: q[1] = "wait"; r.speed = 0.0
				elif g.length() < 0.18 or q[2] > 6.0: q[1] = "climb"; q[2] = 0.0; q[3] = bike.global_transform.affine_inverse() * r.global_position; r.reparent(bike); r.speed = 0.0
				else: r.global_position += g.limit_length(2.0 * dt); r.rotation.y = lerp_angle(r.rotation.y, atan2(g.x, g.z), 1 - exp(-9 * dt)); r.speed = 2.0; r.animate(dt)
			"climb":
				climbing = true; var u := smoothstep(0.0, 1.0, q[2] / 0.75); var x := _seat(i); r.transform = Transform3D(x.basis, (q[3] as Vector3).lerp(x.origin, u) + Vector3.UP * 0.35 * sin(PI * u)); r.sit = u; r.astride = u; r.act = "steady"; r.animate(dt)
				if q[2] >= 0.75: q[1] = "on"; _up(i)
			"on":
				var x := _seat(i); r.transform = bike.sway() * x; r.sit = 1.0; r.astride = 0.6; r.act = "rail_look" if i == 0 else ("wave" if i == 4 and fmod(_t, 6.0) < 2.0 else ("steady" if absf(_n) > 0.55 and i > 1 else "holdon")); r.speed = 0.0; r.animate(dt)
			"off":
				r.act = "wave" if q[2] < 4.0 else ""; r.speed = 0.0; r.animate(dt)
	var k := seated(); if _hud: _hud.visible = k > 0 and _hud.has_meta("t") and _t - float(_hud.get_meta("t")) < 1.6; _hud.global_position = bike.global_position + Vector3.UP * 2.7; if _hud.visible: _hud.scale = Vector3.ONE * (1.0 + 0.5 * exp(-6.0 * (_t - float(_hud.get_meta("t")))))
	if going and P.vehicle == bike: _ride(dt, k)
	elif going and P.vehicle != bike and k > 0 and _t > 2.0 and stats.done == 0 and P.rig.rag: _spill()
	if going and folk.all(func(q): return q[1] == "off") and P.global_position.distance_to(folk[0][0].global_position) > 45: var s := stand; _clear(); stand = s
	elif not going and P.global_position.distance_to(stand) > 90: var s := stand; _clear(); stand = s
func _seat(i: int) -> Transform3D: return Transform3D(Basis(Vector3.UP, PI if i == 4 else 0.0), AT[i])
func _up(i: int) -> void:
	on_ = i + 1; stats.most = maxi(stats.most, on_); _hud.text = str(on_); _hud.set_meta("t", _t); Sfx.at("jump", bike.global_position, -4, 0.8); Voice.say(COUNT[i], 40 + i, false, 1.1, true); GameState.toast.emit("%d of 5" % on_, COUNT[i]); bike._lean_v += Vector2(-0.8, 0.9 if i % 2 else -0.9); bike.spec.top = _top * [1.0, 0.72, 0.58, 0.47, 0.38, 0.30][on_]
	if on_ == 5: main.missions.marker = goal if not _in_mission() else main.missions.marker; main.way = World.P.route(bike.global_position, goal)
func _in_mission() -> bool: return main.missions.step().get("scene", "").begins_with("full")
## The weight pushes the handlebar left and right; a bump makes it worse. Too fast in a bend, and everybody lies on the road (nobody is hurt).
func _ride(dt: float, k: int) -> void:
	var w := k / 5.0; var v := absf(bike.speed); _n = lerpf(_n, sin(_t * 2.3) * 0.6 + sin(_t * 3.7 + 1.0) * 0.4 + randf_range(-0.6, 0.6), 1 - exp(-5 * dt)); if v > 0.8: bike._steer += _n * w * w * 0.62 * dt * lerpf(1.6, 0.6, clampf(v / 9.0, 0, 1)); bike._lean.y += _n * w * 0.35 * dt
	if v > bike.spec.top: bike.speed = move_toward(bike.speed, bike.spec.top * signf(bike.speed), 5.0 * dt)
	if k > 2 and _say <= 0 and v > 2: _say = randf_range(7, 12); var q: String = ["Do not breathe in, there is no place!", "My foot is on the road!", "Left! Other left!", "Who has his elbow in my ear?"][randi() % 4]; Voice.say(q, 41, false, 1.0, false); GameState.toast.emit("From behind", q)
	if k > 0 and bike.global_position.distance_to(goal) < 14.0 and v < 1.0: _arrive(k)
func _arrive(k: int) -> void:
	stats.done += 1; var pay := [0, 20, 45, 80, 130, 200][k] as int; GameState.coins += pay; Sfx.play("coin", -3); Tales.toast("%d friends at the cinema" % k, "They count again: nobody is missing. ₹%d for petrol." % pay); GameState.count("fullbike", k); bike.spec.top = _top; var r := bike.global_basis.x
	for i in folk.size():
		var q: Array = folk[i]
		if q[1] == "on": var f: CharacterRig = q[0]; f.reparent(self); var p := bike.global_position + r * (1.2 + 0.3 * (i % 2)) + bike.global_basis.z * (-1.5 + i * 0.7); p.y = World.ground(p) + 0.04; f.transform = Transform3D(Basis(Vector3.UP, atan2(-r.x, -r.z)), p); f.sit = 0.0; f.astride = 0.0; f.act = ""; q[1] = "off"; q[2] = 0.0
		else: q[1] = "off"; q[2] = 0.0
	on_ = 0
func _spill() -> void:
	bike.spec.top = _top; Tales.toast("Everybody is on the road", "They dust each other off and laugh. The cinema can wait.", true); var r := bike.global_basis.x
	for i in folk.size():
		var q: Array = folk[i]
		if q[1] == "on" or q[1] == "climb": var f: CharacterRig = q[0]; f.reparent(self); var p := bike.global_position + r * (1.4 + 0.5 * (i % 2)) + bike.global_basis.z * (-1.5 + i * 0.8); p.y = World.ground(p) + 0.04; f.transform = Transform3D(Basis(Vector3.UP, i * 1.3), p); f.sit = 0.0; f.astride = 0.0
		q[1] = "off"; q[2] = 0.0
func begin(_s: Dictionary) -> void: _mark = stats.done
var _mark := 0
func step(s: Dictionary, _dt: float) -> int:
	if stand == Vector3.INF or stats.done > _mark: return 1
	main.missions.marker = goal if going and seated() > 0 and absf(bike.speed) > 1.0 or seated() == 5 else stand; main.missions.objective.emit("%s   %d of 5" % [s.objective, seated()], main.missions.mission().title); return 0
func stop() -> void: pass
