class_name BusChase extends Node3D
## The bus leaves without you. Run beside it, catch the rail at the back door, swing up, and look out until the next stop.
## The bus follows the left lane of the real streets. In town traffic it is slow for half a minute, then the road is free and it is gone.
const DOOR := Vector3(1.42, 0.42, -3.80)      # the back door is on the left side, beside the footpath
const CRY := ["Run, run! Last bus till evening!", "Come, come, come! Give the hand!", "Driver, slowly! One more is coming!", "Faster! My grandmother was faster!"]
const RIDE := ["Ticket, ticket! Ten rupees. Change I do not have, change nobody has.", "Move inside, inside is empty! ... It was empty in 1998.", "Hold the rail with two hands. The driver learned on a tractor."]
var main: Node
var stand := Vector3.INF
var bus: Node3D = null
var man: CharacterRig = null
var way := PackedVector3Array()
var off := PackedFloat32Array()       # how far left of the middle the lane is, narrow streets have less
var len_ := 0.0
var s := 0.0
var v := 0.0
var st := ""                          # wait, go, ride, end
var stats := {"caught": 0, "missed": 0, "done": 0}
var _t := 0.0
var _say := 2.0
var _bub: Bubble
var _snd: AudioStreamPlayer3D
var _body: AnimatableBody3D
var _cy := 0.0
var _from := Vector3.ZERO
var _mark := 0
var _lost := false
func arrive() -> void:
	clear(); stand = Vector3.INF; if World.P == null or World.P.head.kind in ["ruins", "island"]: return
	var B: Array = main.life.facilities("bus"); var c: Vector3 = Life.front(B[0], 3.0) if B.size() > 0 else main.spawn_point(); _plan(c)
## A stretch of real streets of at least 380 m from here.
func _plan(c: Vector3) -> void:
	var P := World.P; var best := PackedVector3Array(); var bl := 0.0
	for i in 16:      # the streets decide how long the way gets
		var a := i * 2.39996; var g := c + Vector3(cos(a), 0, sin(a)) * (420.0 + 25.0 * i); if maxf(absf(g.x), absf(g.z)) > P.R - 60.0: continue
		var L := P.route(c, g); var l := 0.0; for k in range(1, L.size()): l += L[k].distance_to(L[k - 1])
		if l > bl: bl = l; best = L
		if bl > 460.0: break
	if bl < 200.0: return
	way = PackedVector3Array(); for k in best.size(): if way.is_empty() or Vector2(best[k].x - way[-1].x, best[k].z - way[-1].z).length() > 1.0: way.append(best[k])
	len_ = 0.0; for k in range(1, way.size()):
		len_ += way[k].distance_to(way[k - 1]); if len_ > 380.0: way.resize(k + 1); break
	off.resize(way.size()); for k in way.size(): var e := P.nearest(way[k], 9, 2); off[k] = clampf(P.ewidth(e[0]) / 2 - 1.45, 0.0, 1.9) if e[0] >= 0 else 0.6
	var q := at(10.0); var d: Vector3 = q[1]; stand = q[0] + d.cross(Vector3.DOWN) * 3.2 - d * 3.0; stand.y = World.ground(stand) + 0.1
## Place and direction of the lane x metres along the way.
func at(x: float) -> Array:
	x = clampf(x, 0.0, len_ - 0.1); for k in range(1, way.size()):
		var l := way[k].distance_to(way[k - 1]); if x > l and k < way.size() - 1: x -= l; continue
		var d := ((way[k] - way[k - 1]) * Vector3(1, 0, 1)).normalized(); var p := way[k - 1].lerp(way[k], clampf(x / maxf(l, 0.01), 0, 1)) + d.cross(Vector3.DOWN) * lerpf(off[k - 1], off[k], clampf(x / maxf(l, 0.01), 0, 1)); p.y = World.ground(p); return [p, d]
	return [way[-1], Vector3.BACK]
func spot(_n: String) -> Vector3: return stand
func clear() -> void:
	if st == "ride": _hold(false)
	st = ""; if is_instance_valid(bus): bus.queue_free()
	bus = null; man = null; _bub = null; _snd = null
func _make() -> void:
	clear(); bus = Vehicle.model("bus", BusDress.BODY, false); add_child(bus); bus.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; BusDress.tell(bus, "9B", "Town Hall"); s = 10.0; v = 0.0; st = "wait"; _t = 0.0; _lost = false; _pose(1.0)
	var b := AnimatableBody3D.new(); b.collision_layer = 8; b.collision_mask = 0; _body = b; b.sync_to_physics = false; var c := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(2.4, 2.6, 9.3); c.shape = x; c.position.y = 1.55; b.add_child(c); bus.add_child(b)
	man = CharacterRig.make("man_shirt", Tales.col("man_shirt", 5, {"top": Color(0.62, 0.50, 0.30)})); bus.add_child(man); man.position = DOOR + Vector3(-0.42, 0.18, 0.45); man.rotation.y = PI * 0.62; man.act = "wave"; _bub = Bubble.on(man, 2.0)
	_snd = AudioStreamPlayer3D.new(); _snd.stream = Sfx.stream("engine_bus"); _snd.unit_size = 9; _snd.max_distance = 130; bus.add_child(_snd); _snd.finished.connect(_snd.play); _snd.play()
func _pose(k: float) -> void:
	var a: Vector3 = at(s + 3.0)[0]; var b: Vector3 = at(s - 3.0)[0]; var f := (a - b).normalized(); var m := (a + b) / 2; m.y = (a.y + b.y) / 2 + 0.02; var B := Basis.looking_at(-f, Vector3.UP); bus.global_position = m; bus.global_basis = bus.global_basis.orthonormalized().slerp(B, k)
func _hold(yes: bool) -> void:
	var P: Player = main.player; P.riding = self if yes else null; P.velocity = Vector3.ZERO; P.resting = []; P._col.disabled = yes; P._emote = ""; P.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF if yes else Node.PHYSICS_INTERPOLATION_MODE_INHERIT; P.rig.hold(""); P.rig.act = ""; P.rig.speed = 0.0; P.rig.airborne = 0.0; P.rig.rotation.z = 0.0; P.reset_physics_interpolation(); if yes: main.arms.take(""); P.cam._want = 5.2
	else: P.cam.follow_player()
func door() -> Vector3: return bus.global_transform * (DOOR + Vector3(0.55, 0, 0))
func tick() -> bool:
	if st == "ride": main.hud.set_prompt(""); main.hud.say_prompt("Hold tight. The next stop is %d m away" % maxi(0, roundi(len_ - 14.0 - s))); return true
	if st != "go" or main.player.vehicle or main.player.riding or main.life.room: return false
	var d := main.player.global_position.distance_to(door()) as float; if d > 1.9: return false
	main.hud.set_prompt("Jump on"); if GameInput.just("interact") or GameInput.just("jump"): catch_()
	return true
func catch_() -> void:
	_body.collision_layer = 0; _cy = atan2(bus.global_basis.z.x, bus.global_basis.z.z); main.cam.yaw = _cy + PI * 0.70; main.cam.pitch = -0.14      # the camera hangs outside and must not be pushed away by the bus
	_from = main.player.global_position; st = "ride"; _t = 0.0; _say = 3.0; stats.caught += 1; _hold(true); Sfx.play("hit", -10, 1.3); _bub.put("Got you!", 2.0); GameState.toast.emit("You have the rail!", "One foot on the step, that is enough in this town."); GameState.count("bus_door")
func _process(dt: float) -> void:
	if st == "" or not is_instance_valid(bus) or main.state != main.PLAY: return
	var P: Player = main.player; _t += dt; _say -= dt; var want := 0.0
	match st:
		"wait": if P.global_position.distance_to(bus.global_position) < 24.0 and _t > 1.5 or _t > 40.0: st = "go"; _t = 0.0; _say = 0.0; Sfx.at("horn_bus", bus.global_position, 0)
		"go": want = minf(1.2 + _t * 0.9, 5.4) if _t < 32.0 else 11.0
		"ride": want = 9.5 if len_ - s > 45.0 else maxf(0.0, (len_ - 14.0 - s) * 0.30)
	if want > 0.0: want = minf(want, _room())
	v = move_toward(v, want, dt * (1.6 if want > v else 4.0)); s = minf(s + v * dt, len_ - 13.0); _pose(1 - exp(-4.0 * dt)); if _snd: _snd.pitch_scale = 0.75 + v * 0.05
	for q in bus.find_children("*wheel*", "Node3D", true, false): q.rotate_x(v * dt / 0.5)
	man.act = "wave" if st in ["wait", "go"] else ""; man.animate(dt)
	if _say <= 0 and st in ["go", "ride"] and P.global_position.distance_to(bus.global_position) < 45: _say = randf_range(5, 8); var w: String = (CRY if st == "go" else RIDE)[randi() % (4 if st == "go" else 3)]; _bub.put(w, 3.2); Voice.say(w, 43, false, 1.0, true)
	if st == "go" and (P.global_position.distance_to(bus.global_position) > 75.0 or s > len_ - 20.0): stats.missed += 1; _lost = true; clear(); return
	if st == "ride": _ride(dt)
## The bus keeps its distance to what drives before it.
func _room() -> float:
	var f := bus.global_basis.z; var r := 99.0
	for c in main.traffic.cars: var q: Vector3 = c.global_position - bus.global_position; var z := q.dot(f); if z > 0 and z < 24.0 and absf(q.dot(bus.global_basis.x)) < 1.9 and c.global_basis.z.dot(f) > 0.3: r = minf(r, maxf(0.0, z - 9.5) * 0.8)
	return r
func _ride(dt: float) -> void:
	var P: Player = main.player; if P.riding != self or main.life.room: _hold(false); clear(); return
	var u := smoothstep(0.0, 0.45, _t); var to := bus.global_transform * DOOR; P.global_position = _from.lerp(to, u) + Vector3.UP * sin(u * PI) * 0.35; var cy := atan2(bus.global_basis.z.x, bus.global_basis.z.z); main.cam.yaw += angle_difference(_cy, cy); _cy = cy; P.heading = cy + 0.75; P.rig.rotation.y = P.heading; P.rig.act = "hang_door_l"; P.rig.speed = 0.0; P.rig.airborne = 0.0; P.rig.animate(dt)
	if s >= len_ - 14.6 and v < 0.5:
		var g := door() + bus.global_basis.x * 0.7; g.y = World.ground(g) + 0.12; _body.collision_layer = 8; _hold(false); P.teleport(g, cy + PI / 2); st = "end"; stats.done += 1; if GameState.coins >= 10: GameState.coins -= 10; Sfx.play("coin", -8)
		Tales.toast("Next stop. Everybody out!", "₹10 for the ticket. The conductor keeps the change that he does not have."); get_tree().create_timer(12.0, false).timeout.connect(func(): if st == "end": clear())
func begin(_s: Dictionary) -> void: _mark = stats.done; if stand != Vector3.INF: _make()
func step(q: Dictionary, _dt: float) -> int:
	if stand == Vector3.INF or stats.done > _mark: return 1
	if _lost: _lost = false; Tales.toast("The bus is gone", "The next one is only a little late, too. Go back to the stop.", true)
	if not is_instance_valid(bus) and main.player.global_position.distance_to(stand) < 45.0: _make()
	main.missions.marker = door() if is_instance_valid(bus) else stand; main.missions.objective.emit(q.objective if st != "ride" else "Hold tight until the next stop", main.missions.mission().title); return 0
func stop() -> void: clear()
