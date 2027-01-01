class_name ShoreWalk extends Node3D
## Two friends wait at the sea. You walk side by side along the water, a big ship passes far out, and what all of you type to the third one stands beside you as message bubbles.
## Afterwards one of them sits behind you on the scooter, along the road by the sea.
const TALK := [
	[[1, "Trip cancelled."], [0, "WHAT"], [1, "Boss said no leave. Sorry guys."], [2, "We bought the tickets!"], [0, "Then we go without you and send photos."], [1, "Please don't."], [2, "Too late. Smile!"], [0, "Same sea, fewer friends. Next month, all four."]],
	[[1, "I am five minutes away."], [2, "You said that an hour ago."], [1, "Traffic."], [0, "You are still in bed."], [1, "...how do you know"], [2, "Your mother picked up."], [0, "We walk slowly. Hurry."], [1, "Keep a corn for me!"]],
	[[1, "Exam results are out."], [2, "And??"], [1, "Passed! All of us!"], [0, "Even maths?"], [1, "Even maths. By one mark."], [2, "One mark is a mark."], [0, "Tonight nobody sleeps."], [1, "Coming with sweets."]]]
var main: Node
var st := ""                         # "", wait, walk, offer, ride
var two: Array = []                  # [rig, yaw]
var walked := 0.0
var stats := {"walks": 0, "rides": 0}
var _day := -1
var _t := 0.0
var _n := 0
var _said := 0.0
var _last := Vector3.INF
var _talk := Fair.Spot.new()
var _ship: MeshInstance3D = null
var _sea := Vector3.ZERO             # where the water is, from the friends
var _layer := CanvasLayer.new()
var _box := VBoxContainer.new()
var _home := Vector3.INF
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(_talk); _talk.hide(); add_child(_layer); _layer.layer = 3; _layer.add_child(_box); _box.add_theme_constant_override("separation", 6); _box.mouse_filter = Control.MOUSE_FILTER_IGNORE; _layer.hide()
func arrive() -> void: _free(); _day = -1
func _free() -> void:
	st = ""; _talk.hide(); _layer.hide()
	for q in two: if is_instance_valid(q[0]): q[0].queue_free()
	two.clear(); if is_instance_valid(_ship): _ship.queue_free()
	_ship = null
func open(at: Vector3) -> void:
	_day = GameState.day; st = "wait"; _home = at; walked = 0.0; _n = 0; var o := at; var sum := Vector3.ZERO
	for i in 32: var a := i * TAU / 32; var d := Vector3(cos(a), 0, sin(a)); for r in [40.0, 90.0, 160.0, 260.0]: if Sea.depth(at + d * r) > 0.4: sum += d * r
	_sea = sum.normalized() if sum.length() > 1.0 else Vector3.FORWARD
	for i in 2:
		var g := CharacterRig.make(["man_tee", "woman_kurta"][i], {"skin": Npc.SKINS[1 + i], "top": [Color(0.90, 0.86, 0.76), Color(0.86, 0.36, 0.30)][i], "bottom": Color(0.22, 0.28, 0.42)}); add_child(g); g.global_position = o + _sea.cross(Vector3.UP) * (0.5 - i) * 1.1; g.global_position.y = World.ground(g.global_position) + 0.02; g.until(90.0); two.append([g, atan2(_sea.x, _sea.z)]); g.rotation.y = two[i][1]
	_talk.label = "Walk with Kavin and Meera"; _talk.f = walk; _talk.global_position = o + Vector3.UP * 0.1; _talk.show(); GameState.toast.emit("Two friends at the sea", "Kavin and Meera wave to you from the sand.")
func walk() -> void:
	st = "walk"; _talk.hide(); _last = main.player.global_position; _t = 1.5; stats.walks += 1; GameState.count("shorewalk"); _make_ship(); GameState.toast.emit("Side by side", "Walk along the water. They come with you.")
## A cargo ship, far out, slowly passing.
static func ship_mesh() -> Mesh:
	var b := MeshBuilder.new(); var H := Color(0.42, 0.10, 0.08); var L := 62.0; b.box("paint", Vector3(0, 1.0, 0), Vector3(9.5, 2.4, L), H, "fblrt"); b.box("paint", Vector3(0, 4.0, 0), Vector3(10, 3.8, L), Color(0.08, 0.14, 0.24), "fblrt"); b.box("paint", Vector3(0, 6.4, L * 0.46), Vector3(9, 1.6, 6), Color(0.08, 0.14, 0.24), "fblrt")
	for s in [-1.0, 1.0]: b.quad("paint", Vector3(s * 5, 0, L / 2), Vector3(0, 0, L / 2 + 8), Vector3(0, 7.2, L / 2 + 11), Vector3(s * 5, 5.9, L / 2), Color(0.08, 0.14, 0.24)); b.quad("paint", Vector3(0, 0, L / 2 + 8), Vector3(s * 5, 0, L / 2), Vector3(s * 5, 5.9, L / 2), Vector3(0, 7.2, L / 2 + 11), Color(0.08, 0.14, 0.24))
	b.box("paint", Vector3(0, 11, -L * 0.40), Vector3(9, 10.5, 7), Color(0.93, 0.92, 0.88), "fblrt"); for k in 3: b.box("paint", Vector3(0, 9 + k * 2.6, -L * 0.40 + 3.52), Vector3(8.2, 0.9, 0.06), Color(0.10, 0.14, 0.18), "f"); b.box("paint", Vector3(4.52, 9 + k * 2.6, -L * 0.40), Vector3(0.06, 0.9, 6), Color(0.10, 0.14, 0.18), "r"); b.box("paint", Vector3(-4.52, 9 + k * 2.6, -L * 0.40), Vector3(0.06, 0.9, 6), Color(0.10, 0.14, 0.18), "l")
	b.box("paint", Vector3(0, 18, -L * 0.44), Vector3(3, 4.5, 3), Color(0.88, 0.50, 0.10), "fblrt"); var C := [Color(0.72, 0.18, 0.12), Color(0.14, 0.32, 0.56), Color(0.82, 0.56, 0.14), Color(0.20, 0.44, 0.32), Color(0.62, 0.62, 0.60)]
	for z in 6: for x in 3: var h := 1 + (z * 7 + x * 3) % 3; for y in h: b.box("paint", Vector3(-3 + x * 3, 7.1 + y * 2.5, -L * 0.24 + z * 7.0), Vector3(2.8, 2.4, 6.6), C[(z * 5 + x * 2 + y) % 5], "fblrt")
	return b.commit()
func _make_ship() -> void:
	_ship = MeshInstance3D.new(); _ship.mesh = ship_mesh(); _ship.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_ship); var side := _sea.cross(Vector3.UP); var p := _home + _sea * 190.0 - side * 70.0; p.y = Sea.height(p) - 0.6; _ship.global_position = p; _ship.rotation.y = atan2(side.x, side.z)
func _bubble(who: int, t: String) -> void:
	var p := PanelContainer.new(); var s := StyleBoxFlat.new(); s.bg_color = [Color(0.83, 0.96, 0.78, 0.96), Color(1, 1, 1, 0.96), Color(0.98, 0.93, 0.80, 0.96)][who]; s.set_corner_radius_all(14); s.content_margin_left = 14; s.content_margin_right = 14; s.content_margin_top = 7; s.content_margin_bottom = 7; if who == 0: s.corner_radius_bottom_right = 3
	else: s.corner_radius_bottom_left = 3
	p.add_theme_stylebox_override("panel", s); p.size_flags_horizontal = Control.SIZE_SHRINK_END if who == 0 else Control.SIZE_SHRINK_BEGIN; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); p.add_child(v)
	for q in [[["You", "Surya", "Meera"][who], 13, Color(0.10, 0.45, 0.32)], [t, 19, Color(0.09, 0.10, 0.12)]]: var l := Label.new(); l.text = q[0]; l.add_theme_font_override("font", Style.font(false, 700 if q[1] < 15 else 600)); l.add_theme_font_size_override("font_size", q[1]); l.add_theme_color_override("font_color", q[2]); v.add_child(l)
	_box.add_child(p); if _box.get_child_count() > 4: _box.get_child(0).free()
	_layer.show(); Sfx.play("click", -12, 1.6)
func _process(dt: float) -> void:
	if main.state != main.PLAY: _layer.hide(); return
	var P: Player = main.player
	if st == "":
		_t -= dt; if _t > 0.0: return
		_t = 2.0; if _day == GameState.day or Sea.kind != 1 or P.vehicle or main.life.room or DayNight.dark() or main.tasks.busy() or main.missions.talking() or main.traffic.law.stars() > 0: return
		if SeaLife.edge(P.global_position, 30.0) == INF: return
		var q := SeaLife.beach(P.global_position); if q != Vector3.INF and q.distance_to(P.global_position) < 60.0 and q.distance_to(P.global_position) > 5.0 and Farewell.free_(q, 1.0): open(q)
		return
	if st in ["wait", "offer"]:
		for q in two: q[0].speed = 0.0; q[0].act = "wave" if st == "wait" and P.global_position.distance_to(q[0].global_position) > 4.0 else "scroll"; q[0].animate(dt)
		if P.global_position.distance_to(_talk.global_position) > 90.0: _free()
	elif st == "walk": _along(dt)
	if is_instance_valid(_ship): _ship.global_position += _ship.global_basis.z * 2.6 * dt
	if _layer.visible:
		var cam: Camera3D = main.cam.cam; var at := P.global_position + Vector3.UP * 1.5; _layer.visible = _box.get_child_count() > 0; if not cam.is_position_behind(at): var sc := cam.unproject_position(at) * (Vector2(get_viewport().get_visible_rect().size) / Vector2(cam.get_viewport().get_visible_rect().size)); _box.position = (sc + Vector2(70, -_box.size.y * 0.8)).clamp(Vector2(20, 120), get_viewport().get_visible_rect().size - _box.size - Vector2(20, 120)); _box.size = Vector2(300, 0)
	if st != "walk" and st != "ride" and _layer.visible: _said += dt; if _said > 7.0: _clear()
func _clear() -> void:
	_said = 0.0; _layer.hide(); for c in _box.get_children(): c.queue_free()
func _along(dt: float) -> void:
	var P: Player = main.player; var me := P.global_position; if P.vehicle or main.life.room or P.global_position.distance_to(_home) > 600.0: _clear(); _free(); return
	var f := Vector3(sin(P.heading), 0, cos(P.heading)); var r := -f.cross(Vector3.UP); var step := (me - _last) * Vector3(1, 0, 1); if step.length() < 3.0: walked += step.length()
	_last = me; for i in 2:
		var g: CharacterRig = two[i][0]; var side := 0.95 if i == 0 else -0.95; var to := me + r * side - f * 0.15; var w := (to - g.global_position) * Vector3(1, 0, 1); var v := clampf(w.length() * 2.6, 0.0, 6.0) if w.length() > 0.12 else 0.0
		if Sea.depth(to) > 0.35: to = me - f * 1.2; w = (to - g.global_position) * Vector3(1, 0, 1)
		g.global_position += w.limit_length(v * dt); var y := World.surface(g.global_position + Vector3.UP * 0.4, 1.0, 3.0); g.global_position.y = (y if y != INF else World.ground(g.global_position)) + 0.02
		var yaw := atan2(w.x, w.z) if v > 0.5 and w.length() > 0.6 else P.heading; two[i][1] = lerp_angle(two[i][1], yaw, 1.0 - exp(-7.0 * dt)); g.rotation.y = two[i][1]; g.speed = move_toward(g.speed, v, dt * 9.0); g.act = "scroll" if i == 1 and v < 2.0 else ""; g.animate(dt); if v > 0.3 and Marks.it and int(walked * 1.4) != int((walked - step.length()) * 1.4): Marks.it.foot(g.global_position, two[i][1], 0.92)
	_t -= dt; var T: Array = TALK[_day % TALK.size()]
	if _t <= 0.0 and _n < T.size(): _t = 3.4; _bubble(T[_n][0], T[_n][1]); _n += 1
	elif _t <= 0.0 and _n >= T.size() and walked > 45.0:
		st = "offer"; _said = 0.0; GameState.health = minf(100.0, GameState.health + 10.0); GameState.energy = minf(1.0, GameState.energy + 0.06); _talk.label = "Ride along the sea together"; _talk.f = ride; _talk.global_position = two[0][0].global_position; _talk.show(); GameState.toast.emit("The sun, the sand, no plan", "Meera has a scooter key in her hand. One more round along the sea road?")
## One sits behind you, the road by the sea before you.
func ride() -> void:
	var T: Tasks = main.tasks; if T.busy(): return
	var W := World.P; var P: Player = main.player; var e := W.nearest(P.global_position, 8, 6); if e[0] < 0: GameState.toast.emit("No road", "The sand is too deep here."); return
	var road: Array = W.along(e[0], e[1]); var o: Vector3 = road[0]; var best := Vector3.INF; var bs := INF
	for i in 26:
		var a := i * TAU / 26.0; var x := W.nearest(World.clamp_pos(o + Vector3(cos(a), 0, sin(a)) * randf_range(350, 800)), 8, 4); if x[0] < 0 or W.ebridge(x[0]): continue
		var c: Vector3 = W.along(x[0], x[1])[0]; if c.distance_to(o) < 260.0: continue
		var k := SeaLife.edge(c, 160.0); k = 400.0 if k == INF else k; if k < bs and W.route(o, c).size() > 2: bs = k; best = c
	if best == Vector3.INF: GameState.toast.emit("No road", "Every way ends at a wall. Tea instead?"); return
	var d: Vector3 = road[1]; var at := o - d.cross(Vector3.UP) * 1.0; at.y = World.ground(at + Vector3.UP) + 0.35; var v := Vehicle.make("scooter", Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), at), Color(0.94, 0.78, 0.30)); main.add_child(v); v.process_mode = Node.PROCESS_MODE_PAUSABLE; main.vehicles.append(v); v.reset_physics_interpolation(); var g: CharacterRig = two[1][0]; remove_child(g); Seats.put(v, g); g.animate(0.02); v.set_meta("keep", true)
	two[0][0].queue_free(); two.clear(); st = "ride"; _talk.hide(); _clear(); stats.rides += 1; T.job = {"k": "shore", "who": null, "title": "The road by the sea", "pay": 0, "left": -1.0, "v": v, "g": g, "goal": best, "in": false}; T._sign.hide(); main.missions._beam.hide(); main.missions._clear(); T._point(at); T._say("Get on the yellow scooter")
func work(dt: float) -> void:
	var T: Tasks = main.tasks; var J: Dictionary = T.job; var v = J.v; if not is_instance_valid(v): _free(); T._end(false, "The scooter is gone."); return
	J.g.act = ""; J.g.speed = 0.0; J.g.sit = 1.0; J.g.animate(dt)
	if not J["in"]:
		if main.player.vehicle == v: J["in"] = true; _t = 4.0; _n = 0; T._point(J.goal); main.way = World.P.route(main.player.global_position, J.goal); T._say("Along the sea, no hurry")
		elif main.player.global_position.distance_to(v.global_position) > 250.0: _done(J); T._end(false, "Meera took the bus.")
		return
	_t -= dt; var W := ["Faster! No, slower. No, like this.", "Look, the ship is still there!", "Nobody knows where we are. Good.", "Remember this one when we are old."]
	if _t <= 0.0 and _n < W.size(): _t = 9.0; _bubble(2, W[_n]); _n += 1
	if v.global_position.distance_to(J.goal) < 12.0 and v.velocity.length() < 2.0: GameState.health = minf(100.0, GameState.health + 10.0); GameState.count("shoreride"); _done(J); T._end(true, "She gives you half of her corn and walks home, humming.")
func _done(J: Dictionary) -> void:
	if is_instance_valid(J.g): J.g.queue_free()
	if is_instance_valid(J.v): J.v.remove_meta("keep")
	_clear(); _free()
