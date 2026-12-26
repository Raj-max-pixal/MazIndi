class_name TrainRide extends Node3D
## The open door and the roof of a moving train: run beside it and catch the door, hold the rail and look out, climb up, walk over the coaches,
## sit down among the others, and get your head down when a low bridge comes. Player.riding is set while the train carries the player.
const DOOR_Z := 9.5
const FOOT := Vector3(1.74, 0.74, 0.0)      # where the feet stand on the board outside the door
const HALF := 10.7
const CALL := ["Bridge! Heads down!", "Paalam! Kunnu, kunnu!", "Down, everybody down!"]
var main: Node
var st := ""                        # "", door, climb, roof, down
var T: Train = null
var c := 1                          # the coach
var at := Vector3.ZERO              # place on the coach
var side := 1.0
var z0 := DOOR_Z
var out := 0.0                      # how far the body leans out
var sitting := false
var ducked := false
var dance := ""                     # what is danced on the roof
var hop := 0.0
var bars := {}                      # line -> [distance along it]
var stats := {"caught": 0, "ducked": 0, "hit": 0, "roof": 0.0, "jumped": 0}
var _hv := 0.0
var _t := 0.0
var _from := Vector3.ZERO
var _lay := 0.0                     # seconds left lying flat after a knock
var _yaw := 0.0
var _crowd: Array = []              # [rig, coach, kind, side] of the train that is near
var _crowd_of: Train = null
var _bub: Bubble
var _ahead := INF
var _next := 0
var _slow := 0.0

func on() -> bool: return st != ""
func arrive() -> void: st = ""; T = null; bars.clear(); _drop_crowd(); if World.P: for l in main.hubs.lines: if l.k == "rail" and l.len > 260: _low_bridges(l)
static func roof_y(x: float) -> float:
	x = absf(x); return lerpf(3.87, 3.75, x / 1.025) if x < 1.025 else (lerpf(3.75, 3.55, (x - 1.025) / 0.4) if x < 1.425 else 3.4)

# --- low bridges over the line -------------------------------------------------------------------------------------
## Up to three pipe bridges on each long line: too low for somebody who stands on the roof.
func _low_bridges(l: Dictionary) -> void:
	var P := World.P; var o := []; var want := 3 if l.len > 1200 else 2
	for k in want:
		var mid: float = l.len * (k + 0.7) / (want + 0.4)
		for i in 60:
			var s: float = mid + (i / 2) * 6.0 * (1.0 if i % 2 else -1.0); if s < 60 or s > l.len - 60 or l.halts.any(func(h): return absf(h.s - s) < h.len / 2 + 25) or o.any(func(q): return absf(q - s) < 150): continue
			var a := Hubs.at(l, s); var n: Vector3 = Vector3.UP.cross(a[1]).normalized(); if P.on_road(a[0], 9.0, -1, true): continue
			var w := 0.0; for x in [3.3, 7.2, 11.0]: if w == 0.0 and _free(a[0] + n * x) and _free(a[0] - n * x): w = x
			if w == 0.0: continue
			_bridge(a[0], atan2(a[1].x, a[1].z), w); o.append(s); break
	bars[l] = o
func _free(p: Vector3) -> bool:
	var P := World.P; for l in main.hubs.lines: if Hubs.project(l, p)[1] < 2.0: return false
	if P.on_road(p, 1.0): return false
	var k := P.chunk_of(p); return not P.has_chunk(k) or P.corners_near(k, Vector2(p.x, p.z), 3.0) == 0
func _bridge(p: Vector3, yaw: float, w: float) -> void:
	var b := MeshBuilder.new(); var iron := Color(0.34, 0.20, 0.13); var y := 5.42
	b.box("paint", Vector3(0, y + 0.10, 0.45), Vector3(w * 2 + 0.6, 0.20, 0.14), iron, "fblrtd"); b.box("paint", Vector3(0, y + 0.10, -0.45), Vector3(w * 2 + 0.6, 0.20, 0.14), iron, "fblrtd"); b.box("paint", Vector3(0, y + 1.05, 0.45), Vector3(w * 2 + 0.6, 0.10, 0.10), iron, "fblrtd"); b.box("paint", Vector3(0, y + 1.05, -0.45), Vector3(w * 2 + 0.6, 0.10, 0.10), iron, "fblrtd")
	b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(0, y + 0.52, 0)); b.lathe("metal", Vector3.ZERO, [Vector2(0.34, -w - 0.4), Vector2(0.34, w + 0.4)], 14, Color(0.52, 0.54, 0.55)); b.xf = Transform3D()
	var n := int(w * 2 / 1.1); for i in n: for z in [0.45, -0.45]: var x := -w + (i + 0.5) * w * 2 / n; b.xf = Transform3D(Basis(Vector3.BACK, 0.72 if i % 2 else -0.72), Vector3(x, y + 0.58, z)); b.box("paint", Vector3.ZERO, Vector3(0.05, 1.25, 0.05), iron, "fblr")
	b.xf = Transform3D(); for i in 12: b.box("signpaint", Vector3(-1.65 + i * 0.30, y + 0.10, 0.535), Vector3(0.30, 0.20, 0.02), Color(0.95, 0.75, 0.05) if i % 2 else Color(0.05, 0.05, 0.05), "f"); b.box("signpaint", Vector3(-1.65 + i * 0.30, y + 0.10, -0.535), Vector3(0.30, 0.20, 0.02), Color(0.95, 0.75, 0.05) if i % 2 else Color(0.05, 0.05, 0.05), "b")
	for s in [-1, 1]:
		var q := p + Basis(Vector3.UP, yaw) * Vector3(s * w, 0, 0); var g := World.P.height(q.x, q.z) - p.y - 0.3
		for z in [-0.45, 0.45]: b.box("paint", Vector3(s * w, (y + g) / 2, z), Vector3(0.18, y - g, 0.18), iron, "fblr")
		b.box("concrete", Vector3(s * w, g + 0.45, 0), Vector3(0.6, 0.9, 1.5), Color(0.62, 0.60, 0.56), "fblrt")
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 420; m.transform = Transform3D(Basis(Vector3.UP, yaw), p); main.hubs._root.add_child(m)

# --- catching the door ---------------------------------------------------------------------------------------------
## The door in reach: [train, coach, side, z] or nothing. From a bike the arm is longer.
func reach() -> Array:
	var P: Player = main.player; var bike: bool = P.vehicle != null; var best := []; var bd := 1.5 if not bike else 3.4
	if bike and not (P.vehicle is Vehicle and P.vehicle.size.x < 1.0 and not P.vehicle is Boat and not P.vehicle is Horse): return []
	for t: Train in get_tree().get_nodes_in_group("trains"):
		if t.k != "rail" or t.speed > (8.6 if not bike else 16.0) or not is_instance_valid(t) or t.cars.is_empty(): continue
		for i in range(1, t.cars.size()):
			if not t.cars[i].visible: continue
			var q := t.cars[i].global_transform.affine_inverse() * P.global_position; if absf(q.z) > 13 or absf(q.x) < 1.2 or absf(q.x) > (3.1 if not bike else 5.4) or q.y < -2.2 or q.y > 2.0: continue
			for z in [-DOOR_Z, DOOR_Z]: var d := Vector2((absf(q.x) - 1.7) * (0.7 if not bike else 0.5), q.z - z).length(); if d < bd: bd = d; best = [t, i, signf(q.x), z]
	return best
func catch_(q: Array) -> void:
	var P: Player = main.player; _from = P.global_position; if P.vehicle:
		var v := P.vehicle; var sp := v.speed; P.leave_vehicle(); v.speed = sp * 0.6; v.push = v.basis.x * -float(q[2]) * 1.5; v.tipped = 1.0; stats.jumped += 1; Sfx.play("swing", -3, 0.8)
	dance = ""; T = q[0]; c = q[1]; side = q[2]; z0 = q[3]; at = Vector3(FOOT.x * side, FOOT.y, z0); st = "door"; out = 1.0; _t = 0.0; sitting = false; ducked = false; stats.caught += 1; GameState.count("train_door"); Sfx.play("hit", -10, 1.3); _hold(true); GameState.toast.emit("You have the rail!" if T.speed > 1.0 else "In the open door", "Hold tight. The wind is strong out here." if T.speed > 1.0 else "The best seat costs nothing.")
func _hold(yes: bool) -> void:
	var P: Player = main.player; P.riding = self if yes else null; P.velocity = Vector3.ZERO; P.resting = []; P.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF if yes else Node.PHYSICS_INTERPOLATION_MODE_INHERIT; P._col.disabled = yes; P._emote = ""; P.rig.hold(""); P.rig.act = ""; P.rig.arm_override = {}; P.rig.override_w = 0.0; P.rig.sit = 0.0; P.rig.cross = 0.0; P.rig.crouch = 0.0; P.rig.speed = 0.0; P.rig.airborne = 0.0; P.rig.position = Vector3.ZERO; P.reset_physics_interpolation(); if yes: main.arms.take(""); P.cam._want = 4.4
	else: P.cam.follow_player()
## Lets go: beside the train, running with it, or rolling over the stones when it is too fast.
func let_go(why := "") -> void:
	if st == "": return
	var P: Player = main.player; st = ""; _hold(false); P.rig.down = 0.0; if not is_instance_valid(T): P.teleport(P.global_position, P.heading); T = null; return
	var car := T.cars[c].global_transform; var q := car * Vector3(side * 2.45, 0.9, clampf(at.z, -9.5, 9.5)); var y := World.surface(q + Vector3.UP * 0.6, 0.6, 4.0); q.y = maxf(y if y != INF else -INF, World.ground(q)) + 0.12; var v := T.speed; var f := car.basis.z * 1.0; var yaw := P.cam.yaw; T = null
	P.teleport(q, atan2(f.x, f.z)); P.cam.yaw = yaw; P.velocity = f * v; if why != "": GameState.toast.emit(why, "")
	if v > 8.2: P.damage(10.0); if GameState.health > 0: P.tumble(f * v * 0.7 + car.basis.x * side * 1.5 + Vector3.UP * 1.0)
	elif v > 2.0: P.rig.play("stagger", 0.7)
	if v > 8.2: GameState.toast.emit("Ouch", "Step down when the train is slow.")

# --- each frame ----------------------------------------------------------------------------------------------------
func tick() -> bool:
	var P: Player = main.player
	if st == "":
		if P.air or main.life.room or P.riding: return false
		var q := reach(); if q.is_empty(): return false
		if q[0].at_halt.size() > 0 and P.vehicle == null: if GameInput.just("jump"): catch_(q)
		if st != "": return true
		if q[0].at_halt.size() > 0: return false
		main.hud.set_prompt("Jump to the train door" if P.vehicle else "Catch the train door"); if GameInput.just("interact"): catch_(q)
		return true
	main.hud.set_prompt(""); var h: Hud = main.hud
	match st:
		"door":
			h.say_prompt("[E]  %s   [W] lean out   [SPACE] climb to the roof   [F] step down" % ("Stand up" if sitting else "Sit in the door")); if _t < 0.4: return true
			if GameInput.just("interact"): sitting = not sitting
			elif GameInput.just("jump"): st = "climb"; sitting = false; _t = 0.0; _from = at
			elif GameInput.just("vehicle"): let_go()
		"roof":
			h.say_prompt(("[E]  Stand up" if sitting else "[E]  Sit down") + "   hold [C]  head down   " + ("[F]  Down to the door" if absf(absf(at.z) - DOOR_Z) < 2.2 else "[WASD] walk") if _ahead > T.speed * 4.5 else "LOW BRIDGE!   hold [C]  head down")
			if GameInput.just("emote"): var D := Moves.DANCES.keys(); dance = D[randi() % D.size()] if dance == "" else ""; sitting = false
			if GameInput.just("interact"): sitting = not sitting; dance = ""
			elif GameInput.just("vehicle") and absf(absf(at.z) - DOOR_Z) < 2.2: st = "down"; sitting = false; _t = 0.0; _from = at; side = signf(at.x) if at.x != 0 else 1.0; z0 = signf(at.z) * DOOR_Z
	return true
func _process(dt: float) -> void:
	if main.state != main.PLAY or World.P == null: return
	_people(dt); if st == "": return
	var P: Player = main.player; if P.riding != self: st = ""; T = null; _hold_off(); return
	if not is_instance_valid(T) or not T.cars[c].visible or main.life.room: let_go(); return
	if T._along(T.s - T.gap[c]) * T.dir > (T.L.len - 16.0 if T.dir > 0 else -16.0): let_go("End of the line"); return
	_t += dt; var r := P.rig; var car := T.cars[c].global_transform; var cy := atan2(car.basis.z.x, car.basis.z.z); r.act = ""; r.airborne = 0.0; r.crouch = 0.0; r.stance = 0.0; r.guard = 0.0; r.speed = 0.0; var low := false; var tilt := 0.0; var wind := clampf(T.speed / 14.0, 0, 1)
	match st:
		"door":
			out = move_toward(out, 1.0 if GameInput.move_vector().y < -0.3 and not sitting else 0.25, dt * 2.0); var u := smoothstep(0.0, 0.4, _t); at = Vector3(FOOT.x * side, FOOT.y, z0); if sitting: at = Vector3(side * 1.50, 0.98, z0)
			_yaw = side * (PI / 2 if sitting else lerpf(1.35, 0.85, out)); tilt = 0.05 + 0.34 * out if not sitting else 0.0; P.global_position = (_from.lerp(car * at, u) + Vector3.UP * sin(u * PI) * 0.35) if _t < 0.4 else car * at
			P.global_position += car.basis.x * side * 0.10 * out
		"climb", "down":
			var u := smoothstep(0.0, 1.0, minf(_t / 1.7, 1.0)); var b := u if st == "climb" else 1.0 - u; var hang := Vector3(side * 1.74, 0.74, z0); var edge := Vector3(side * 1.62, 2.55, z0); var up := Vector3(side * 0.75, roof_y(0.75), z0 - signf(z0) * 0.3)
			at = hang.lerp(edge, minf(b / 0.6, 1.0)) if b < 0.6 else edge.lerp(up, (b - 0.6) / 0.4); _yaw = -side * PI / 2; r.act = "climb"; r.crouch = 0.3 if b < 0.6 else 0.8; P.global_position = car * at
			if _t >= 1.7: st = "roof" if st == "climb" else "door"; _t = 0.5; out = 0.25
		"roof": low = _roof(dt, car); r.act = dance; P.global_position = car * at + Vector3.UP * hop
	P.heading = wrapf(cy + _yaw, -PI, PI); var bas := Basis(Vector3.UP, P.heading) * Basis(Vector3.RIGHT, tilt + 0.02 * sin(_t * 7.0) * wind); r.basis = bas; r.position = Vector3(0, sin(_t * 9.0) * 0.008 * wind, 0)
	r.sit = move_toward(r.sit, 1.0 if sitting else 0.0, dt * 3.0); r.cross = r.sit if st == "roof" else 0.0; r.position.y += (-0.80 if st == "roof" else -0.36) * r.sit
	if _lay > 0: _lay -= dt; r.down = 1.0; r.basis = Basis(Vector3.UP, P.heading) * Basis(Vector3.RIGHT, PI / 2); r.position.y = 0.22
	else: r.down = 0.0
	if low: r.act = "duckdown"; r.crouch = 1.0 if not sitting else 0.0
	if st == "door" and not sitting: _grab(r, "R" if side > 0 else "L", car * Vector3(side * 1.60, 2.05, z0 + 0.6)); if out > 0.7 and int(_t / 5.0) % 2 == 1: r.act = "wave" if side < 0 else ""
	else: r.override_w = move_toward(r.override_w, 0.0, dt * 6)
	r.animate(dt); P.cam.crouch = 0.0
func _hold_off() -> void: _hold(false)
func _grab(r: CharacterRig, s: String, p: Vector3) -> void:
	var a := r.reach(s, r.global_transform.affine_inverse() * p); var k := s.to_lower(); r.arm_override = {k + "u": a[0], k + "f": a[1]}; r.fist[k] = 0.95; r.override_w = 1.0
func _roof(dt: float, car: Transform3D) -> bool:
	stats.roof += dt; var P: Player = main.player; var mv := GameInput.move_vector(); var low: bool = GameInput.held("crouch"); if sitting or _lay > 0: mv = Vector2.ZERO
	var d := Vector3(mv.x, 0, mv.y).rotated(Vector3.UP, P.cam.yaw); d = car.basis.inverse() * d; d.y = 0
	var v := (1.3 if low else (3.4 if GameInput.running() else 1.7)) * minf(d.length(), 1.0)
	if d.length() > 0.1 or low or _lay > 0: dance = ""
	if d.length() > 0.1: _yaw = lerp_angle(_yaw, atan2(d.x, d.z), 1 - exp(-9 * dt)); at += d.normalized() * v * dt; P.rig.speed = v
	if absf(at.x) > 1.12: at.x = signf(at.x) * 1.12; if v > 0.5 and int(_t * 2) % 6 == 0: P.rig.lean = 0.3 * signf(at.x)
	else: P.rig.lean = 0.0
	if GameInput.just("jump") and hop <= 0.0 and not sitting and not low: _hv = 4.2; hop = 0.001; Sfx.play("jump", -10)
	if hop > 0.0: _hv -= 18.0 * dt; hop = maxf(0.0, hop + _hv * dt); P.rig.airborne = 1.0 if hop > 0.05 else 0.0
	if at.z > HALF: if c > 1: c -= 1; at.z = -HALF + 0.05; if hop <= 0: hop = 0.001; _hv = 2.4
	elif at.z < -HALF: if c < T.cars.size() - 1: c += 1; at.z = HALF - 0.05; if hop <= 0: hop = 0.001; _hv = 2.4
	at.z = clampf(at.z, -HALF, HALF); at.y = roof_y(at.x)
	var a := ahead(); if _ahead > 0.0 and _ahead < 60.0 and a > _ahead + 20.0 or a <= 0.0 and _ahead > 0.0: _under(low)
	_ahead = a if a > 0 else INF; return low
## Metres to the next low bridge, seen from the player's place on the roof.
func ahead() -> float:
	var L: Array = bars.get(T.L, []); var me := T._along(T.s - T.gap[c] + at.z); var best := INF; for s in L: var d: float = (s - me) * T.dir; if d > 0 and d < best: best = d
	return best
func _under(low: bool) -> void:
	Sfx.play("swing", 0, 0.5); if low or _lay > 0 or T.speed < 2.0: stats.ducked += 1; GameState.count("ducked"); GameState.toast.emit("That was close!", "The bridge went over your hair."); return
	stats.hit += 1; _lay = 2.2; sitting = false; Sfx.play("hit", 0, 0.6); main.player.damage(24.0); GameState.toast.emit("The bridge won", "Hold [C] when the others put their heads down.")

# --- the others ----------------------------------------------------------------------------------------------------
## The train that is close gets people: some hang from the doors, and in the big cities of the north and west some sit on the roof.
const ROOF := ["Maharashtra", "Uttar Pradesh", "Delhi", "Bihar", "West Bengal", "Rajasthan"]
func _drop_crowd() -> void:
	for q in _crowd: if is_instance_valid(q[0]): q[0].queue_free()
	_crowd.clear(); _crowd_of = null; _bub = null
func _people(dt: float) -> void:
	_slow -= dt
	if _slow <= 0:
		_slow = 1.0; var P: Player = main.player; var best: Train = null; var bd := 150.0
		for t: Train in get_tree().get_nodes_in_group("trains"): if t.k == "rail" and t.cars.size() > 1: for car in t.cars: var d: float = car.global_position.distance_to(P.global_position); if d < bd and car.visible: bd = d; best = t
		if T: best = T
		if _crowd_of != null and not is_instance_valid(_crowd_of): _drop_crowd()
		if best != null and best != _crowd_of: _drop_crowd(); _fill(best)
		elif best == null and _crowd_of != null and _far(_crowd_of) > 230.0: _drop_crowd()
	if _crowd.is_empty() or not is_instance_valid(_crowd_of): return
	var a := INF; if _crowd.size() > 0 and bars.has(_crowd_of.L): var me := _crowd_of._along(_crowd_of.s - _crowd_of.gap[_crowd[0][1]]); for s in bars[_crowd_of.L]: var d: float = (s - me) * _crowd_of.dir; if d > -26.0 and d < a: a = d
	var down := a < maxf(_crowd_of.speed * 3.2, 6.0); if down and _bub and is_instance_valid(_bub) and st == "roof" and _bub.text == "" and a > 5.0: _shout()
	elif not down and _bub and is_instance_valid(_bub): _bub.text = ""
	for i in mini(5, _crowd.size()):
		_next = (_next + 1) % _crowd.size(); var q: Array = _crowd[_next]; var r: CharacterRig = q[0]; if not is_instance_valid(r) or not r.is_visible_in_tree(): continue
		r.act = "duckdown" if down and q[2] == "roof" else q[4]; r.animate(dt * maxf(1.0, _crowd.size() / 5.0))
func _shout() -> void: var t: String = CALL[randi() % CALL.size()]; _bub.put(t, 2.6); _bub.text = t; Voice.say(t, 31, false, 1.0, true)
func _far(t: Train) -> float:
	var d := INF; for car in t.cars: d = minf(d, car.global_position.distance_to(main.player.global_position))
	return d
func _fill(t: Train) -> void:
	_crowd_of = t; var n := mini(3, t.cars.size() - 1); var g := RandomNumberGenerator.new(); g.seed = hash([t.L.len, t.dir]); var up: bool = World.P.head.state in ROOF; var L := ["man_shirt", "man_tee", "man_lungi", "man_kurta", "man_formal"]
	for i in range(1, n + 1):
		for sd in [-1.0, 1.0]: for z in [-DOOR_Z, DOOR_Z]:
			if g.randf() > (0.75 if up else 0.5) or T == t and c == i and side == sd and z0 == z: continue
			var r := _one(L[g.randi() % L.size()], g); t.cars[i].add_child(r); r.position = Vector3(sd * 1.76, 0.74, z - 0.22); r.basis = Basis(Vector3.UP, sd * g.randf_range(0.8, 1.4)) * Basis(Vector3.RIGHT, g.randf_range(0.02, 0.16)); r.act = "hang_door_r" if sd > 0 else "hang_door_l"; _crowd.append([r, i, "door", sd, r.act])
		if not up: continue
		for k in 3:
			var w: bool = g.randf() < 0.25; var r := _one("woman_salwar" if w else L[g.randi() % L.size()], g); t.cars[i].add_child(r); var x := g.randf_range(-0.8, 0.8); r.position = Vector3(x, roof_y(x), -6.5 + k * 6.2 + g.randf_range(-1.2, 1.2)); r.rotation.y = g.randf() * TAU; var how := g.randf(); var act := "talk" if how < 0.4 else ("look" if how < 0.7 else "")
			if how < 0.8 or w: r.sit = 1.0; r.cross = 1.0; r.position.y -= 0.80
			r.act = act; _crowd.append([r, i, "roof", 0.0, act]); if _bub == null and not w: _bub = Bubble.on(r, 2.0 if r.sit == 0 else 1.9)
	for q in _crowd: q[0].animate(0.3); q[0].animate(0.3)
static func _one(look: String, g: RandomNumberGenerator) -> CharacterRig:
	var t := {"skin": Npc.SKINS[g.randi() % 4]}; for k in Npc.LOOKS[look]: t[k] = Npc.LOOKS[look][k][g.randi() % Npc.LOOKS[look][k].size()]
	return CharacterRig.make(look, t)
