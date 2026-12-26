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
