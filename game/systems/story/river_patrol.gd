class_name RiverPatrol extends Node3D
## The water scooter of the holy city, and the patrol on every water: whoever drives a boat past the red buoys hears "Out of bounds".
## Turn round in time, or the police boat comes. In the evening a ride past the lamps ends under fireworks.
const HIRE := 150
const ROOM := 130.0                 # so far from the edge of the built water the buoys lie
const TIME := 12.0
var main: Node
var scooter: Boat
var cop: Node3D
var out := -1.0                     # seconds since the line was crossed, -1 inside
var caught := 0
var lights := 0                     # fireworks seen from the water
var _men: Array = []
var _v := 0.0
var _near := 0.0
var _rocket := 0.0
var _berth := Vector3.INF
var _buoys: Node3D
func arrive() -> void:
	_end(); scooter = null; _berth = Vector3.INF; if is_instance_valid(_buoys): _buoys.queue_free()
	_buoys = null; if Sea.kind == 0: return
	_buoys = Node3D.new(); add_child(_buoys); _line()
	var R: RiverSteps = main.tales.river; if R.n == null: return
	var o := R.n.global_basis.z; var p := R.at(R.low.x + 7.0, 0.0, R.end_z); var k := 0; while Sea.depth(p) < 1.2 and k < 60: p += o; k += 1
	if Sea.depth(p) < 1.0: return
	_berth = p + o * 1.5; var q := Fair.Spot.new(); q.label = "Water scooter for a ride · ₹%d" % HIRE; q.f = hire; q.position = Vector3(R.low.x + 6.0, R.low.y + 0.1, R.low.z); R.n.add_child(q)
func hire() -> bool:
	if is_instance_valid(scooter) and scooter.driver == null and scooter.global_position.distance_to(_berth) < 25.0: GameState.toast.emit("Boatman", "Yours is still there, in the water. Swim over and climb on."); return false
	if not main.life.pay(HIRE, "Water scooter"): return false
	if is_instance_valid(scooter) and scooter.driver == null: main.vehicles.erase(scooter); scooter.queue_free()
	var o: Vector3 = main.tales.river.n.global_basis.z; scooter = Boat.launch("jetski", Transform3D(Basis(Vector3.UP, atan2(o.x, o.z)), Vector3(_berth.x, Sea.height(_berth), _berth.z)), Color(1.0, 0.45, 0.20)); scooter.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(scooter); main.vehicles.append(scooter)
	main.player.teleport(scooter.global_position + Vector3.UP * 0.6, atan2(o.x, o.z)); main.player.enter_vehicle(scooter); GameState.toast.emit("Boatman", "Stay inside the red buoys. Behind them the police boat waits." if not DayNight.dark() else "Ride slowly past the steps. They light the sky tonight."); return true
## Red buoys wherever the line crosses deep water.
func _line() -> void:
	var L: float = World.P.R - ROOM; var b := MeshBuilder.new(); b.lathe("paint", Vector3.ZERO, [Vector2(0.42, 0.0), Vector2(0.50, 0.25), Vector2(0.30, 0.55), Vector2(0.06, 1.25), Vector2(0, 1.3)], 10, Color(0.85, 0.08, 0.05)); var m := b.commit(); var n := 0
	for s in 4:
		for i in range(-int(L / 24.0), int(L / 24.0) + 1):
			var p := [Vector3(i * 24.0, 0, L), Vector3(i * 24.0, 0, -L), Vector3(L, 0, i * 24.0), Vector3(-L, 0, i * 24.0)][s] as Vector3; if n >= 90 or Sea.depth(p) < 1.2: continue
			var g := MeshInstance3D.new(); g.mesh = m; g.visibility_range_end = 260.0; _buoys.add_child(g); g.global_position = Vector3(p.x, Sea.height(p) - 0.15, p.z); n += 1
func _past(p: Vector3) -> bool: return maxf(absf(p.x), absf(p.z)) > World.P.R - ROOM
func _physics_process(dt: float) -> void:
	if Sea.kind == 0 or main.state != main.PLAY: return
	var B := main.player.vehicle as Boat; var on: bool = B != null
	if on: _evening(B, dt); _bob()
	if not on or main.tasks.busy():
		if out >= 0.0 or cop: _end()
	elif out < 0.0 and cop == null:
		if _past(B.global_position) and B.kind != "surf": out = 0.0; Sfx.play("fail", -10)
	elif cop: _chase(B, dt)
	elif not _past(B.global_position): out = -1.0; main.hud.say_prompt("")
	else:
		out += dt; main.hud.say_prompt("Out of bounds! Turn back: %d" % ceili(maxf(0.0, TIME - out))); if out >= TIME: _send(B)
func _bob() -> void: if Engine.get_physics_frames() % 6 == 0 and _buoys: for g in _buoys.get_children(): if g.global_position.distance_squared_to(main.player.global_position) < 40000.0: g.global_position.y = Sea.height(g.global_position) - 0.15
func _send(B: Boat) -> void:
	var f := B.global_basis.z; var p := B.global_position - f * 60.0
	for d: Vector3 in [-f * 70.0, B.global_basis.x * 60.0, -B.global_basis.x * 60.0, f * 60.0]: if Sea.depth(B.global_position + d) > 1.2: p = B.global_position + d; break
	cop = Node3D.new(); cop.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(cop); cop.add_child(Vehicle.model("boat", Color(0.85, 0.90, 1.0))); cop.global_position = Vector3(p.x, Sea.height(p), p.z); _men.clear(); _v = 4.0; _near = 0.0
	for i in 2: var g := CharacterRig.make("man_shirt", {"skin": Npc.SKINS[1 + i], "top": Color(0.52, 0.40, 0.22), "bottom": Color(0.48, 0.36, 0.20)}); cop.add_child(g); g.position = Vector3(-0.4 + i * 0.8, 0.42, 0.6 - i * 1.4); g.act = ["akimbo", "wave"][i]; _men.append(g)
	var l := OmniLight3D.new(); l.light_color = Color(0.2, 0.4, 1.0); l.light_energy = 3.0; l.omni_range = 12.0; l.position.y = 2.2; l.name = "blue"; cop.add_child(l); var s := AudioStreamPlayer3D.new(); s.stream = Sfx.stream("siren"); s.unit_size = 12; s.max_distance = 160; s.volume_db = -8; cop.add_child(s); s.play()
func _chase(B: Boat, dt: float) -> void:
	var d := (B.global_position - cop.global_position) * Vector3(1, 0, 1); var L := d.length(); _v = move_toward(_v, clampf(L * 0.6, 2.0, 17.0), dt * 4.0); var f := d.normalized() if L > 0.1 else Vector3.FORWARD; var q := cop.global_position + f * _v * dt; if Sea.depth(q) < 0.8: f = (f + Sea.out(q)).normalized(); q = cop.global_position + f * _v * dt
	if L > 5.0: cop.global_position = Vector3(q.x, Sea.height(q), q.z); cop.rotation.y = lerp_angle(cop.rotation.y, atan2(f.x, f.z), 1.0 - exp(-2.5 * dt))
	(cop.get_node("blue") as OmniLight3D).visible = fmod(Time.get_ticks_msec() * 0.001, 0.5) < 0.25; for g in _men: g.animate(dt)
	if not _past(B.global_position): out -= dt * 3.0
	_near = _near + dt if L < 8.0 and _past(B.global_position) else maxf(0.0, _near - dt); main.hud.say_prompt("Water police, %d m! Back inside the buoys" % roundi(L) if _past(B.global_position) else "Keep going, they turn round")
	if out < 0.0 or L > 190.0: GameState.toast.emit("Water police", "\"Next time we take the boat.\""); _end()
	elif _near > 3.0: _take(B)
## Caught: a fine, and both boats go back to the middle of the built water.
func _take(B: Boat) -> void:
	caught += 1; var fine := mini(200, main.life.have()); if fine > 0: main.life.pay(fine, "Fine of the water police")
	var c := B.global_position; var back := c; for i in range(1, 60): var q := c.lerp(Vector3.ZERO, i / 60.0); if not _past(q) and Sea.depth(q) > 1.2 and maxf(absf(q.x), absf(q.z)) < World.P.R - ROOM - 40.0: back = q; break
	if back == c and _berth != Vector3.INF: back = _berth
	B.speed = 0.0; B._v = Vector3.ZERO; B.global_position = Vector3(back.x, Sea.height(back), back.z); B.reset_physics_interpolation(); main.cam.snap(); GameState.toast.emit("Water police", "\"Can you not read the buoys?\" Fine ₹%d. They towed you back." % fine); _end()
func _end() -> void:
	if out >= 0.0 or cop: main.hud.say_prompt("")
	out = -1.0; _near = 0.0; _men.clear(); if is_instance_valid(cop): cop.queue_free()
	cop = null
## At night, slowly past the lamps of the steps: rockets go up over them.
func _evening(B: Boat, dt: float) -> void:
	if _berth == Vector3.INF or World.night < 0.5 or Weather.rain > 0.3 or B.global_position.distance_to(_berth) > 220.0: return
	_rocket -= dt; if _rocket > 0.0: return
	_rocket = randf_range(1.6, 4.0); lights += 1; var n: Node3D = main.tales.river.n; main.fair.fireworks(n.global_position + n.global_basis.x * randf_range(-50, 50) - n.global_basis.z * 20.0 + Vector3.UP * 2.0)
