extends "res://tests/pic_night.gd"
## Pictures of the hanging menu on many screens; needs a window. --part=sizes --out=
const SIZES := [Vector2i(1920, 1080), Vector2i(1366, 768), Vector2i(1280, 720), Vector2i(1024, 768), Vector2i(2560, 1080), Vector2i(800, 600)]
func p_sizes() -> void:
	GameState.reset(); GameState.save_game() if GameState.has_method("save_game") else null; await one("main")
	main.new_game("chennai"); while main.state != 2: await get_tree().process_frame
	main.pause(); await one("pause")
func one(p: String) -> void:
	var W := get_window()
	for q in SIZES:
		W.size = q; await get_tree().create_timer(0.5).timeout; main.menu.open(p); await get_tree().create_timer(0.5).timeout; var all: Rect2 = main.menu.root.get_global_rect(); var B: Array = main.menu.root.find_children("*", "Button", true, false); var bad := []
		for b in B:
			var r: Rect2 = b.get_global_rect(); if not all.encloses(r) or r.size.y < 26: bad.append([b.text, r])
			for c in B: if c != b and r.grow(-3).intersects(c.get_global_rect().grow(-3)): bad.append([b.text, "over", c.text])
			if (b as Button).get_minimum_size().x > 0 and b.get_theme_font("font").get_string_size(b.text, 0, -1, b.get_theme_font_size("font_size")).x > b.size.x: bad.append([b.text, "too wide"])
		print("SIZE ", p, " ", q, " ", all.size, " buttons ", B.size(), " bad ", bad); if p == "main" and q == SIZES[1]: main.menu.root.find_child("exit", true, false).grab_focus()
		await shot("d_%s_%dx%d" % [p, q.x, q.y])
func p_load() -> void:
	main.menu.show_loading(true, Place.index()["chennai"]); main.menu.set_loading(0.6); await shot("d_load"); main.menu.show_loading(false); main.menu.open("credits"); await shot("d_credits")
	await _start("chennai", 9.0); main.phone.open(); await get_tree().create_timer(0.8).timeout; await shot("d_phone"); await get_tree().create_timer(2.0).timeout; await shot("d_phone2"); main.phone.close()
	var f: Dictionary = {}; for q in World.P.facades if "facades" in World.P else []: if q.get("t", "") == "laptops": f = q
	if f.is_empty(): f = main.life.homes()[0].duplicate(); f.erase("rk"); f.t = "laptops"
	main.life.go_in(f); await get_tree().create_timer(1.0).timeout; for c in main.get_children(): if c is CanvasLayer: c.hide()
	var L: Array = main.life.room.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.mesh is QuadMesh and m.mesh.size.x < 0.19); print("LAPTOPS ", L.size()); if L.size() > 0: var m: MeshInstance3D = L[0]; _look(m.global_transform * Vector3(0.25, 0.25, 1.1), m.global_position, 50); await shot("d_laptop")
## The three heroes, from the front, the side and behind.
func p_heroes() -> void:
	await _start("nagercoil", 10.0); var P: Player = main.player; main.hud.root.hide(); P.teleport(P.global_position, 0.0); for id in ["arjun", "woman"]:
		HeroChoice.be(id, P); await get_tree().create_timer(1.2).timeout
		var c := P.global_position; for q in [["front", 0.35, 2.3, 1.05, 34.0], ["back", PI + 0.25, 2.1, 1.15, 30.0], ["face", 0.55, 1.0, 1.50, 30.0]]:
			var a: float = P.heading + q[1]; _look(c + Vector3(sin(a), 0, cos(a)) * q[2] + Vector3.UP * (q[3] + 0.15), c + Vector3.UP * q[3], q[4]); await get_tree().create_timer(0.3).timeout; await shot("d_hero_%s_%s" % [id if id != "" else "rayan", q[0]])
