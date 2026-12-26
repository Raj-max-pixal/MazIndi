extends "res://tests/studio_people.gd"
## Teaches and tests "my face from a photo" with heads of this game, never with real people.
## godot --path game res://tests/lf_photo.tscn -- --out=DIR --show=render --n=200     pictures and their true sliders
## godot --headless --path game res://tests/lf_photo.tscn -- --out=DIR --show=read    what the game sees in them, one line of JSON each
const SETS := [0, 1, 6, 7, 8]
func render() -> void:
	var r := RandomNumberGenerator.new(); r.seed = int(arg("seed", "5")); var n := int(arg("n", "200")); var vp := SubViewport.new(); vp.size = Vector2i(420, 540); vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp); get_viewport().disable_3d = true
	var we := WorldEnvironment.new(); var v := Environment.new(); v.background_mode = Environment.BG_COLOR; v.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; v.ambient_light_color = Color(0.85, 0.88, 0.95); v.ambient_light_energy = 0.75; v.tonemap_mode = Environment.TONE_MAPPER_AGX; we.environment = v; vp.add_child(we)
	var s := DirectionalLight3D.new(); vp.add_child(s); var c := Camera3D.new(); vp.add_child(c); c.current = true; var out := FileAccess.open(arg("out") + "/true.jsonl", FileAccess.WRITE); var cuts := Wardrobe.CUTS.keys(); var beards := Wardrobe.BEARDS.keys()
	for i in n:
		var f := {}; for q in Wardrobe.FACE: f[q[0]] = snappedf(clampf(r.randfn(0.0, 0.55), -1, 1), 0.05) if i > 0 else 0.0
		f["tone"] = r.randi() % People.TONES.size(); GameState.more["face"] = f; GameState.outfit = SETS[r.randi() % 5]; GameState.more["cut"] = cuts[r.randi() % cuts.size()]; var b: String = beards[r.randi() % beards.size()] if r.randf() < 0.5 else ""; GameState.more["beard"] = b; var hair: String = ["", "", "", "hair_brown", "hair_grey", "hair_blond"][r.randi() % 6]; GameState.worn = {"hair": hair} if hair != "" else {}
		P.look = ""; var g := _hero(Vector3.ZERO, 0.0); remove_child(g); vp.add_child(g); g.set_process(false); v.background_color = Color.from_hsv(r.randf(), r.randf() * 0.5, r.randf_range(0.15, 0.95)); var yaw := r.randf_range(-0.10, 0.10) if i > 0 else 0.0; s.rotation = Vector3(r.randf_range(-0.9, -0.25), r.randf_range(-0.6, 0.6), 0); s.light_energy = r.randf_range(0.8, 1.35)
		var e := Vector3(0, 1.66 + r.randf_range(-0.05, 0.05), 0); c.fov = 20; c.look_at_from_position(e + Vector3(sin(yaw), r.randf_range(-0.05, 0.08), cos(yaw)) * r.randf_range(0.95, 1.9), e, Vector3(r.randf_range(-0.08, 0.08), 1, 0))
		for k in 3: await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_png("%s/h%03d.png" % [arg("out"), i]); out.store_line(JSON.stringify({"i": i, "face": f, "beard": b, "hair": hair, "cut": GameState.more.cut})); vp.remove_child(g); g.queue_free()
	print("view render ", n)
func read() -> void:
	var out := FileAccess.open(arg("out") + "/seen.jsonl", FileAccess.WRITE); var i := 0; var ms := 0
	while FileAccess.file_exists("%s/h%03d.png" % [arg("out"), i]):
		var r := PhotoFace.look("%s/h%03d.png" % [arg("out"), i], false); ms += int(r.get("ms", 0)); r.erase("pic"); r["cand"] = PhotoFace.seen; out.store_line(JSON.stringify(r)); i += 1
	print("RESULT read %d, %.0f ms each" % [i, float(ms) / maxi(1, i)])
