class_name HillRoad extends Node3D
## The road through the hills: now and then an elephant steps out of the trees and stands on the tar. Switch the horn off in your head and wait, and it goes.
## And beside the road the tea pickers with their baskets, who would like one picture with you.
const WET := ["munnar", "ooty", "kodaikanal", "darjeeling"]
const LONG := 26.0                 # seconds it stands on the road when nobody disturbs it
const PICK := [["Selvi", "woman_sari"], ["Muthamma", "woman_elder"], ["Raja", "man_work"]]
const CALL := ["Anna! One photo with us?", "You there! Come into the picture!", "Photo, photo! We never have one together."]
## The elephant itself: a solid body, so nobody drives through it, and the traffic sees it like any animal on the road.
class Tusker extends AnimatableBody3D:
	var rig: Animal
	var half := 1.7
	var v := 0.0
	var st := "come"               # come, stand, warn, charge, go
	var t := 0.0
	var mid := Vector3.ZERO
	var far := Vector3.ZERO
	var horns := 0
	var calf: Animal = null
	static func make(from: Vector3, mid_: Vector3, far_: Vector3) -> Tusker:
		var o := Tusker.new(); o.sync_to_physics = false; o.collision_layer = 16; o.collision_mask = 0; o.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; o.rig = Animal.make("elephant"); o.add_child(o.rig); o.mid = mid_; o.far = far_
		var c := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(1.5, 2.6, 3.4); c.shape = x; c.position.y = 1.4; o.add_child(c); o.position = from; var d := mid_ - from; o.rotation.y = atan2(d.x, d.z); o.add_to_group("animals"); return o
	func voice(p := 1.0) -> void: Sfx.at("elephant", global_position, 2, p); rig.mouth = 1.0
	func walk(to: Vector3, want: float, dt: float) -> float:
		var d := (to - global_position) * Vector3(1, 0, 1); v = move_toward(v, want if d.length() > 0.3 else 0.0, dt * (1.2 if want < 3.0 else 6.0))
		if d.length() > 0.3: rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1.0 - exp(-(1.4 if want < 3.0 else 4.0) * dt))
		var q := global_position + Vector3(sin(rotation.y), 0, cos(rotation.y)) * v * dt; q.y = lerpf(global_position.y, World.ground(q), 1.0 - exp(-8.0 * dt)); global_position = q; return d.length()
var main: Node
var beast: Tusker = null
var waited := 0.0
var seen := 0                      # how often one stood in front of you
var _toot := false
var _next := 70.0
var _told := false
var _row: Array = []               # the pickers
var _site := Vector3.INF
var _yaw := 0.0
var _spot: Fair.Spot = null
var _stuff: Node3D = null
var _call := false
var _lens: Camera3D = null
var _lt := 0.0
var _r := RandomNumberGenerator.new()
func _ready() -> void: process_mode = Node.PROCESS_MODE_PAUSABLE; _r.randomize()
func here() -> bool: return World.P != null and World.P.head.kind == "hill" and String(World.P.id) in WET
func arrive() -> void:
	_end_photo(); if is_instance_valid(beast): beast.queue_free()
	beast = null; _next = 70.0; _clear_row(); _site = Vector3.INF; if here(): _find_row()
func _busy() -> bool: return main.state != main.PLAY or main.life.room != null or main.race.active() or main.player.air != null or main.traffic.law.stars() > 0 or main.tasks.busy() or main.player.global_position.y > 2000.0
func _process(dt: float) -> void:
	if _lens: _photo(dt); return
	if not here() or main.state != main.PLAY: return
	if is_instance_valid(beast): _beast(dt)
	else:
		var V: Vehicle = main.player.vehicle; if V and absf(V.speed) > 4.0 and not _busy(): _next -= dt
		if _next <= 0.0: _next = 20.0; if Settings.persist or main.street_life.auto: step_out()
	_pickers()
# --- the elephant ---------------------------------------------------------------------------------------------------
## A piece of road ahead with trees or tea on both sides and no house near: [middle, along the road, side it comes from].
func find(me: Vector3, yaw: float) -> Array:
	var P := World.P
	for i in 24:
		var a := yaw + _r.randf_range(-0.7, 0.7); var q := me + Vector3(sin(a), 0, cos(a)) * _r.randf_range(62.0, 120.0); var n := P.nearest(q, 7, 1); if n[0] < 0 or n[2] > 18.0 or P.ebridge(n[0]) or P.ewidth(n[0]) < 3.2: continue
		var w := P.along(n[0], n[1]); var m: Vector3 = w[0]; if m.distance_to(me) < 48.0: continue
		var sd: Vector3 = w[1].cross(Vector3.UP).normalized() * (1.0 if _r.randf() < 0.5 else -1.0); var free := true
		for d in [-15.0, -10.0, -6.0, 6.0, 10.0, 15.0]:
			var g: Vector3 = m + sd * d; if Nav.at(P, g) >= 0 or Arrive.inside(P, g) or absf(P.height(g.x, g.z) - m.y) > absf(d) * 0.55 + 0.4 or P.on_road(g, 0.5, n[0], true): free = false; break
		if free: return [m, w[1], sd]
	return []
func step_out() -> bool:
	var p: Player = main.player; var yaw: float = p.vehicle.rotation.y if p.vehicle else p.heading; var f := find(p.global_position, yaw); if f.is_empty(): return false
	var P := World.P; var a: Vector3 = f[0] - f[2] * 13.0; var z: Vector3 = f[0] + f[2] * 15.0; a.y = P.height(a.x, a.z); z.y = P.height(z.x, z.z)
	beast = Tusker.make(a, f[0], z); add_child(beast); beast.rig.animate(0.0); waited = 0.0; _told = false; seen += 1; return true
func _beast(dt: float) -> void:
	var b := beast; var p: Player = main.player; var V: Vehicle = p.vehicle; var me: Vector3 = V.global_position if V else p.global_position; var d := b.global_position.distance_to(me); b.t += dt
	if d > 190.0 or main.life.room: b.queue_free(); beast = null; _next = _r.randf_range(150.0, 280.0); return
	if not _told and d < 55.0: _told = true; b.voice(); GameState.toast.emit("An elephant on the road", "Stop, keep away and wait. It was here before the road. And no horn!")
	if V and d < 34.0 and absf(V.speed) < 1.2 and b.st in ["come", "stand"]: waited += dt
	var hh := GameInput.held("horn"); var toot := hh and not _toot; _toot = hh
	if V and d < 40.0 and toot and b.st in ["come", "stand", "warn"]:
		b.horns += 1; waited = 0.0; b.voice(0.9); b.t = 0.0; b.st = "warn" if b.horns < 3 else "charge"
		if b.horns < 3: GameState.toast.emit("It does not like that", "The ears are out. One more time and it comes to you." if b.horns == 2 else "It turns round and looks at you.")
	match b.st:
		"come": if b.walk(b.mid, 1.1, dt) < 0.5: b.st = "stand"; b.t = 0.0
		"stand":
			b.v = move_toward(b.v, 0.0, dt * 2.0); b.rig.act = "graze" if fmod(b.t, 11.0) < 6.0 else ""; if d < 6.0 and not V: b.st = "warn"; b.t = 0.0; b.voice(); GameState.toast.emit("Too near", "Go back, slowly. Do not run.")
			if b.t > LONG: b.st = "go"; b.rig.act = ""
		"warn":
			b.rig.act = ""; b.v = move_toward(b.v, 0.0, dt * 2.0); b.rotation.y = lerp_angle(b.rotation.y, atan2(me.x - b.global_position.x, me.z - b.global_position.z), 1.0 - exp(-2.0 * dt)); b.rig.nod = 0.25 * sin(b.t * 5.0)
			if b.t > 5.0: b.st = ("charge" if d < 5.0 and not V else "stand"); b.t = 0.0; b.rig.nod = 0.0
		"charge":
			if b.walk(me, 6.0, dt) < (4.2 if V else 2.4):
				if V: V.speed = -6.0; Sfx.at("crash", b.global_position, -3, 0.8)
				else: p.damage_quick(25.0, b.global_position); p.tumble((p.global_position - b.global_position).normalized() * 5.0 + Vector3.UP * 3.0)
				GameState.toast.emit("It pushed you back", "Nobody wins against four tons."); b.st = "go"; b.t = 0.0; b.voice(0.85)
			elif b.t > 7.0: b.st = "go"; b.t = 0.0
		"go":
			var left := b.walk(b.far, 1.3, dt); if b.t > 0.0 and waited > 6.0 and b.horns == 0 and b.global_position.distance_to(b.mid) > 5.0: waited = 0.0; Deeds.add(1); GameState.count("elephants"); GameState.toast.emit("The road is free", "You waited. It looked at you once, and then the forest closed behind it.")
			if left < 0.6 and (d > 45.0 or b.t > 60.0): b.queue_free(); beast = null; _next = _r.randf_range(150.0, 280.0); return
	b.rig.speed = b.v; if d < 110.0: b.rig.animate(dt)
# --- the tea pickers --------------------------------------------------------------------------------------------------
func _find_row() -> void:
	var P := World.P; var c: Vector3 = main.spawn_point(); var dice := RandomNumberGenerator.new(); dice.seed = hash(P.id) + 77
	for i in 400:
		var a := dice.randf() * TAU; var q := c + Vector3(cos(a), 0, sin(a)) * (60.0 + sqrt(float(i)) * 42.0); if maxf(absf(q.x), absf(q.z)) > P.R - 60.0: continue
		var n := P.nearest(q, 8, 2); if n[0] < 0 or P.ebridge(n[0]): continue
		var w := P.along(n[0], n[1]); var m: Vector3 = w[0]; var sd: Vector3 = w[1].cross(Vector3.UP).normalized() * (1.0 if i % 2 else -1.0); var g := m + sd * (P.ewidth(n[0]) / 2 + 2.6); var ok := true; g.y = P.height(g.x, g.z)
		for k in 7: var x: Vector3 = g + w[1] * ((k - 3) * 0.9); if absf(P.height(x.x, x.z) - g.y) > 0.55 or P.on_road(x, 0.5, -1, true) or Nav.at(P, x) >= 0 or Arrive.inside(P, x): ok = false; break
		if not ok or absf(g.y - m.y) > 0.9 or main.fair.sites.any(func(s): return s.position.distance_to(g) < s.r + 4.0): continue
		if [7.0, 11.0, 15.0].any(func(z): var x: Vector3 = m + sd * z; return P.land_at(x.x, x.z) != 3) or i < 250 and P.land_at(g.x, g.z) == 3 and not P.paved(g): continue
		_site = g; _yaw = atan2(-sd.x, -sd.z); main.fair.taken.append([g, 3.4]); return
func _clear_row() -> void:
	for p in _row: if is_instance_valid(p): p.queue_free()
	_row.clear(); if is_instance_valid(_spot): _spot.queue_free()
	if is_instance_valid(_stuff): _stuff.queue_free()
	_spot = null; _stuff = null; _call = false
func _pickers() -> void:
	if _site == Vector3.INF: return
	var d: float = main.player.global_position.distance_to(_site); var day := GameState.hour > 6.5 and GameState.hour < 18.0
	if _row.is_empty():
		if d < 80.0 and day: _set_row()
	elif d > 110.0 or not day: _clear_row()
	elif d < 12.0 and not _call and main.player.vehicle == null and not _busy(): _call = true; var t: String = CALL[GameState.day % CALL.size()]; _row[0].act = "hail"; Voice.say(t, 61, true, 1.0, true); GameState.toast.emit("Selvi", "\"%s\"" % t)
func _set_row() -> void:
	var right := Vector3(cos(_yaw), 0, -sin(_yaw)); var b := MeshBuilder.new(); _stuff = Node3D.new(); _stuff.position = _site; _stuff.rotation.y = _yaw; add_child(_stuff)
	for i in PICK.size():
		var x := [-1.5, -0.7, 1.5][i] as float; var at := _site + right * x; at.y = World.P.height(at.x, at.z); var t := {"top": [Color(0.78, 0.18, 0.30), Color(0.12, 0.46, 0.44), Color(0.72, 0.62, 0.42)][i]}
		var p := Cast.person(self, main, PICK[i][1], at, _yaw, ["", "talk", "akimbo"][i], PICK[i][0], t); _row.append(p)
		_basket(b, Vector3(x + 0.40, at.y - _site.y, 0.18), 1.0 if i < 2 else 1.25)
	Tales.mesh(_stuff, b, 120); _spot = Fair.Spot.new(); _spot.label = "Take a picture with them"; _spot.f = photo; _spot.position = _site + Vector3(sin(_yaw), 0, cos(_yaw)) * 1.1 + Vector3.UP * 0.9; add_child(_spot)
## A cane basket, full of green leaves.
func _basket(b: MeshBuilder, at: Vector3, k: float) -> void:
	b.lathe("wood", at, [Vector2(0.0, 0.0), Vector2(0.15 * k, 0.0), Vector2(0.21 * k, 0.20 * k), Vector2(0.25 * k, 0.42 * k), Vector2(0.27 * k, 0.44 * k), Vector2(0.235 * k, 0.44 * k), Vector2(0.22 * k, 0.38 * k)], 16, Color(0.66, 0.48, 0.26))
	for y in [0.10, 0.24, 0.36]: b.lathe("wood", at, [Vector2((0.18 + y * 0.17) * k, y * k - 0.012), Vector2((0.20 + y * 0.17) * k, y * k), Vector2((0.18 + y * 0.17) * k, y * k + 0.012)], 16, Color(0.42, 0.28, 0.13))
	for i in 26: var a := i * 2.4; var r := 0.20 * k * sqrt(float(i) / 26.0); var c := at + Vector3(cos(a) * r, (0.47 - r * 0.25) * k, sin(a) * r); var g := Color(0.16, 0.42, 0.10).lerp(Color(0.48, 0.66, 0.20), float(i * 7 % 10) / 10.0); b.lathe("cloth", c, [Vector2(0.0, -0.04), Vector2(0.045, 0.0), Vector2(0.0, 0.035)], 5, g)
func photo() -> void:
	if _lens or _row.is_empty() or _busy(): return
	var f := Vector3(sin(_yaw), 0, cos(_yaw)); var right := Vector3(cos(_yaw), 0, -sin(_yaw)); var at := _site + right * 0.35; at.y = World.P.height(at.x, at.z) + 0.05; main.player.teleport(at, _yaw); main.player.heading = _yaw
	_lens = Camera3D.new(); _lens.fov = 46; _lens.near = 0.1; _lens.far = 4000; add_child(_lens); _lens.look_at_from_position(_site + f * 4.6 + Vector3.UP * 1.5, _site + Vector3.UP * 1.05, Vector3.UP); _lens.current = true; _lt = 0.0
	main.cam.active = false; main.hud.visible = false; GameInput.enabled = false; for p in _row: p.act = "wave" if p == _row[1] else ""; p.yaw = _yaw
func _photo(dt: float) -> void:
	var was := _lt; _lt += dt; main.player.heading = _yaw
	if was < 1.6 and _lt >= 1.6: Sfx.play("click", -4)
	if _lt > 3.2: _end_photo(); GameState.count("tea_photo"); GameState.toast.emit("One picture, four people", "\"Send it to my son! No, to everybody!\" Selvi puts a handful of fresh leaves into your pocket."); _pocket()
func _pocket() -> void:
	var m: Dictionary = GameState.more; if int(m.get("tea_leaf", -1)) == GameState.day: return
	m["tea_leaf"] = GameState.day; Deeds.add(1)
func _end_photo() -> void:
	if _lens == null: return
	_lens.queue_free(); _lens = null; GameInput.enabled = true; main.cam.active = true; main.hud.visible = true; main.cam.cam.current = true; main.cam.snap()
