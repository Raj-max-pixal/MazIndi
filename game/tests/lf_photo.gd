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

## Tattoos, the wild haircuts of the barber, and a photo beside the face the game makes of it.
func ink() -> void:
	var vp := SubViewport.new(); vp.size = Vector2i(420, 620); vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp); get_viewport().disable_3d = true; var we := WorldEnvironment.new(); var v := Environment.new(); v.background_mode = Environment.BG_COLOR; v.background_color = Color(0.45, 0.55, 0.60); v.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; v.ambient_light_color = Color(0.85, 0.88, 0.95); v.ambient_light_energy = 0.75; v.tonemap_mode = Environment.TONE_MAPPER_AGX; we.environment = v; vp.add_child(we)
	var s := DirectionalLight3D.new(); s.rotation = Vector3(-0.6, 0.4, 0); vp.add_child(s); var c := Camera3D.new(); vp.add_child(c); c.current = true; var D := Ink.DESIGNS.keys(); GameState.more["face"] = {}
	var shot := func(n: String, yaw: float, from: Vector3, at: Vector3, act := "") -> void:
		P.look = ""; var g := _hero(Vector3.ZERO, yaw, act); remove_child(g); vp.add_child(g); g.set_process(false); Goods_ink(g); c.fov = 24; c.look_at_from_position(from, at); for k in 3: await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_png("%s/%s.png" % [arg("out"), n]); vp.remove_child(g); g.queue_free()
	for i in 10: GameState.outfit = i; P.look = ""; var g := _hero(Vector3.ZERO, 0.0); print("NOTE outfit ", i, " ", Ink.PLACES.keys().map(func(q): return Ink.seen(g, q))); g.free()
	GameState.outfit = 0
	for i in 4: GameState.more["ink"] = {"forearm_L": D[i], "forearm_R": D[(i + 3) % 7], "upperarm_L": D[(i + 5) % 7], "upperarm_R": D[(i + 6) % 7]}; await shot.call("ink%d" % i, [0.0, 0.0, -0.9, 0.9][i], Vector3(0, 1.3, 2.6), Vector3(0, 1.2, 0))
	GameState.more["ink"] = {}
	for i in 6: var q: Array = Trades.CRAZY[i]; GameState.more["cut"] = q[1]; GameState.worn = {"hair": q[2]}; GameState.more["beard"] = q[3]; await shot.call("crazy%d" % i, 0.35, Vector3(0, 1.68, 1.1), Vector3(0, 1.66, 0))
	for i in [12, 17, 26, 40]: for how in [false, true]:
		var r := PhotoFace.look(arg("faces") + "/h%03d.png" % i, how); if not r.ok: print("NOTE no ", i, r); continue
		GameState.more["face"] = r.face; GameState.more["beard"] = r.beard; GameState.more["cut"] = ""; GameState.worn = {"hair": r.hair} if r.hair != "" else {}; await shot.call("made%d_%d" % [i, int(how)], 0.0, Vector3(0, 1.67, 1.3), Vector3(0, 1.66, 0))
	var im := Image.load_from_file(arg("faces") + "/h012.png"); im.resize(3024, 3888); im.save_jpg(arg("out") + "/big.jpg"); for how in [false, true]: var r := PhotoFace.look(arg("out") + "/big.jpg", how); print("NOTE 12 megapixel photo ", [how, r.ok, r.get("ms")])
func Goods_ink(g: CharacterRig) -> void: Ink.wear(g)
class Stand extends Node:
	var player: Player; var life: Node = null; var state := 2
## The three festival corners on a plain floor.
func feast() -> void:
	var m := Stand.new(); m.player = P; add_child(m); get_viewport().size = Vector2i(960, 540); var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(40, 40); fl.mesh = pm; var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.42, 0.36, 0.28); fl.material_override = fm; add_child(fl); var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 50; c.look_at_from_position(Vector3(2.4, 2.4, 5.2), Vector3(0, 0.6, -0.3))
	for f in ["Pongal", "Diwali", "Holi"]:
		var h := Node3D.new(); add_child(h); FeastCorner.make(m, h, f, Vector3.ZERO, 0.0); var C: FeastCorner = h.get_child(0)
		for q in C._flames: q.show()
		await get_tree().create_timer(1.0).timeout
		for q in C._p: q.restart(); q.emitting = true
		await get_tree().create_timer(0.7).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/feast_%s.png" % [arg("out"), f]); h.free()
## Jeep, car and motorbike of the police with the word on them.
func jeep() -> void:
	get_viewport().size = Vector2i(960, 540); var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 46; c.look_at_from_position(Vector3(0, 2.4, 9.0), Vector3(0, 0.8, 0)); World.P = Place.new(); World.P.head = {"state": "Tamil Nadu", "kind": "town"}
	for q in [["police", -3.4, 0.5], ["police", 0.0, 2.6]]: var m := Vehicle.model(q[0]); add_child(m); m.position = Vector3(q[1], 0, 0); m.rotation.y = q[2]
	World.P.head.kind = "city"; for q in [["police", 3.4, 1.2]]: var m := Vehicle.model(q[0]); add_child(m); m.position = Vector3(q[1], 0, 0); m.rotation.y = q[2]
	await get_tree().create_timer(0.6).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/jeep.png" % arg("out")); World.P = null
