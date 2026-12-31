extends "res://tests/pic_night.gd"
## Pictures of the movement work.  R=.. bash pic.sh a_pic <part>
func w_(s: float) -> void: await get_tree().create_timer(s).timeout
func hud_(on := false) -> void:
	for c in main.get_children(): if c is CanvasLayer: c.visible = on
## Several frames side by side in one picture.
func strip(n: String, L: Array[Image], cols := 5) -> void:
	var w := L[0].get_width(); var h := L[0].get_height(); var o := Image.create(w * mini(cols, L.size()), h * ceili(float(L.size()) / cols), false, L[0].get_format()); for i in L.size(): o.blit_rect(L[i], Rect2i(0, 0, w, h), Vector2i(i % cols * w, i / cols * h))
	o.save_png("%s/n_%s.png" % [out, n]); print("view ", n)
func grab(crop := Rect2i(280, 70, 400, 400), to := 0.6) -> Image:
	await RenderingServer.frame_post_draw; var i := get_viewport().get_texture().get_image().get_region(crop); i.resize(int(crop.size.x * to), int(crop.size.y * to)); return i
func flat_() -> Array:
	var P := World.P; var p: Vector3 = main.player.global_position; var e := P.nearest(p, 4, 0); var a := P.along(e[0], P.elen[e[0]] * 0.5); return [Vector3(a[0].x, World.ground(a[0]), a[0].z), a[1]]
func p_a_bikes() -> void:
	await _start("chennai", 10.5); hud_(); var g := flat_(); var o: Vector3 = g[0]; var d: Vector3 = g[1]; main.player.teleport(o - d * 9 + Vector3(0, 0.5, 0)); await w_(2.0); var yaw := atan2(d.x, d.z); var side := Vector3.UP.cross(d); var L: Array[Image] = []; var F: Array[Image] = []
	for k in ["bike", "scooter", "moped", "escooter", "vandi", "cruiser", "streetbike", "racer", "cycle", "trail"]:
		var m := Vehicle.model(k, Color(0.6, 0.05, 0.05)); add_child(m); m.global_transform = Transform3D(Basis(Vector3.UP, yaw), o); var r := TrafficCar.driver(k, 5); m.add_child(r); await w_(0.3)
		_look(o + side * 3.4 + Vector3(0, 1.1, 0), o + Vector3(0, 0.95, 0), 38); L.append(await grab()); _look(o + d * 3.3 + side * 1.2 + Vector3(0, 1.5, 0), o + Vector3(0, 1.0, 0), 38); L.append(await grab()); m.queue_free()
	strip("a_bikes", L, 5)
	main.player.global_position = o; for k in ["bike", "scooter", "racer", "cycle"]:
		var v := Vehicle.make(k, Transform3D(Basis(Vector3.UP, yaw), o + Vector3(0, 0.1, 0)), Color(0.05, 0.2, 0.6)); main.add_child(v); main.vehicles.append(v); main.player.enter_vehicle(v); await w_(0.3); GameInput.virtual = {"forward": 0.5, "left": 1.0}; await w_(0.7)
		for q in 2: var dd := Vector3(sin(v.rotation.y), 0, cos(v.rotation.y)); var s2 := Vector3.UP.cross(dd); _look(v.global_position + s2 * (3.0 if q == 0 else 1.0) + dd * (0.6 if q == 0 else 3.0) + Vector3(0, 1.4, 0), v.global_position + Vector3(0, 0.95, 0), 40); F.append(await grab())
		GameInput.virtual = {}; main.player.leave_vehicle(); main.vehicles.erase(v); v.queue_free(); await w_(0.2)
	strip("a_steer", F, 4)
func p_a_hand() -> void:
	await _start("chennai", 10.5); hud_(); var g := flat_(); var o: Vector3 = g[0]; var d: Vector3 = g[1]; main.player.teleport(o + Vector3(0, 0.5, 0)); await w_(1.0); var yaw := atan2(d.x, d.z); var F: Array[Image] = []
	for k in ["bike", "racer", "scooter"]:
		var v := Vehicle.make(k, Transform3D(Basis(Vector3.UP, yaw), o + Vector3(0, 0.1, 0)), Color(0.05, 0.2, 0.6)); main.add_child(v); main.vehicles.append(v); main.player.enter_vehicle(v); await w_(0.8)
		for q in 4: var h: Vector3 = v._bar.global_transform * (Stunts.GRIP[k] - v._bar.position); var s := Vector3.UP.cross(d); _look(h + [s * 0.6 + Vector3(0, 0.25, 0), d * 0.6 + Vector3(0, 0.3, 0), Vector3(0, 0.7, 0) + d * 0.05, d * 0.5 - Vector3(0, 0.3, 0) + s * 0.2][q], h, 40); F.append(await grab(Rect2i(230, 20, 500, 500), 0.5))
		main.player.leave_vehicle(); main.vehicles.erase(v); v.queue_free(); await w_(0.2)
	strip("a_hand", F, 4)
func wall_(o: Vector3, yaw: float, h: float, thick: float) -> StaticBody3D:
	var b := StaticBody3D.new(); b.collision_layer = 16; b.collision_mask = 0; var c := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(4, h, thick); c.shape = x; c.position.y = h / 2; b.add_child(c); var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = x.size; m.mesh = bm; m.position.y = h / 2; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.85, 0.72, 0.55); m.material_override = mt; b.add_child(m); main.add_child(b); b.global_position = o; b.rotation.y = yaw; return b
## The player from the side, frame by frame.
func film_(name_: String, start: Vector3, d: Vector3, n: int, step: float, keys: Callable, dist := 4.6, cols := 6, along := 1.4) -> void:
	var P: Player = main.player; P.teleport(start + Vector3(0, 0.1, 0), atan2(d.x, d.z)); P.cam.yaw = atan2(d.x, d.z) + PI; await w_(0.6); var s := Vector3.UP.cross(d); var L: Array[Image] = []
	Engine.time_scale = 0.12
	for i in n:
		keys.call(i); await get_tree().create_timer(step).timeout; var q := P.global_position; q.y = start.y; var c := q + d * along * 0.0; _look(c - s * dist + Vector3(0, 1.5, 0), c + Vector3(0, 1.25, 0), 48); L.append(await grab(Rect2i(300, 40, 360, 460), 0.55))
	Engine.time_scale = 1.0; GameInput.virtual = {}; strip(name_, L, cols)
func p_a_climb() -> void:
	await _start("chennai", 10.5); hud_(); var g := flat_(); var o: Vector3 = g[0]; var d: Vector3 = g[1]; var yaw := atan2(d.x, d.z)
	var go := func(i: int) -> void: GameInput.virtual = {"forward": 1.0} if i < 6 else {}; if i == 3: GameInput.virtual["jump!"] = 1.0
	var b := wall_(o + d * 1.6, yaw, 2.1, 0.25); await film_("a_climb_over", o, d, 18, 0.105, go); b.queue_free()
	b = wall_(o + d * 2.8, yaw, 1.5, 2.6); await film_("a_climb_on", o, d, 12, 0.105, go); b.queue_free()
	await film_("a_jump", o, d, 12, 0.07, func(i: int) -> void: GameInput.virtual = {"forward": 1.0}; if i == 2: GameInput.virtual["jump!"] = 1.0)
	b = wall_(o - d * 2.0, yaw, 2.6, 5.0); await film_("a_roll", o - d * 1.4 + Vector3(0, 2.6, 0), d, 18, 0.09, func(_i: int) -> void: GameInput.virtual = {"forward": 1.0}, 5.5)
	b.queue_free(); var v := Vehicle.make("sedan", Transform3D(Basis(Vector3.UP, yaw + PI), o + d * 3.6), Color(0.6, 0.05, 0.05)); main.add_child(v); main.vehicles.append(v); await w_(0.5)
	await film_("a_car", o, d, 18, 0.12, func(i: int) -> void: GameInput.virtual = {"forward": 1.0} if i < 14 else {}; if i in [3, 11]: GameInput.virtual["jump!"] = 1.0, 5.5)
## The real limp beside the healthy walk, eight moments of one step each; and the small insects.
func p_a_limp() -> void:
	await _start("chennai", 10.0); hud_(); var g := flat_(); var o: Vector3 = g[0]; var out: Array[Image] = []; main.player.rig.hide()
	for q in [0.0, 1.0]:
		var r := CharacterRig.make("hero"); main.add_child(r); r.global_position = o; r.rotation.y = 0.0; r.speed = 1.0 if q > 0 else 1.4; r.lame = q; var n := 0; var last := -1
		for i in 120: r.animate(1.0 / 60)
		_look(o + Vector3(2.6, 1.1, 1.6), o + Vector3.UP * 0.95, 50)
		while n < 8: r.animate(1.0 / 60); if int(r._phase / TAU * 8) != last: last = int(r._phase / TAU * 8); n += 1; out.append(await grab(Rect2i(330, 20, 300, 500), 0.8))
		r.queue_free()
	strip("a_limp", out, 8)
func p_a_bugs() -> void:
	await _start("chennai", 3.0); hud_(); var W: Wild = main.wild; var g := flat_(); W.set_process(false)
	for k in ["fire", "dragon", "moth"]:
		GameState.hour = 12.0 if k == "dragon" else 3.0; main._t = 0.0; main.sky.update(); await w_(1.0); var at: Vector3 = g[0] + Vector3(0, 1.4, 0); if k == "moth": at = main.world.lamp_near(g[0], 60.0); print("NOTE lamp ", at); if at == Vector3.INF: continue
		var m := W._swarm(k); m.global_position = at; m.show(); _look(at + (Vector3(0, 0.2, 0) - g[1] * 3.0 if k != "moth" else Vector3(0, -1.2, 0) - g[1] * 2.6), at); await w_(1.0); await shot("a_bugs_" + k); m.hide()
