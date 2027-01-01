extends Node3D
## People from close, without the town. godot --path . res://tests/b_look.tscn -- --out=dir --part=name
var out := "."
var part := "women"
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	for a in OS.get_cmdline_user_args(): if a.begins_with("--part="): part = a.substr(7)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0.62, 0.70, 0.76); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(0.75, 0.78, 0.85); e.environment.ambient_light_energy = 0.7; add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 28, 0); s.light_energy = 1.2; s.shadow_enabled = true; add_child(s)
	var g := MeshInstance3D.new(); g.mesh = PlaneMesh.new(); g.mesh.size = Vector2(40, 40); var m := StandardMaterial3D.new(); m.albedo_color = Color(0.55, 0.50, 0.44); g.material_override = m; add_child(g)
	call("l_" + part); get_tree().quit.call_deferred() if false else null
func cam(p: Vector3, to: Vector3, fov := 30.0) -> void:
	for c in get_children(): if c is Camera3D: c.free()
	var c := Camera3D.new(); c.fov = fov; add_child(c); c.look_at_from_position(p, to); c.make_current()
func snap(n: String) -> void:
	for i in 4: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/n_%s.png" % [out, n]); print("view ", n)
func put(kind: String, t: Dictionary, x: float, z := 0.0, yaw := 0.0, pace := 0.0, ph := 0.0) -> CharacterRig:
	var r := CharacterRig.make(kind, t); add_child(r); r.position = Vector3(x, 0, z); r.rotation.y = yaw; r.speed = pace
	for i in int(6 + ph * 10): r.animate(0.05)
	r.until(0.0); return r
func l_women() -> void:
	for i in 8: var k: String = ["woman_sari", "woman_kurta", "woman_salwar", "woman_tee"][i % 4]; put(k, People.wear(k, 100 + i * 31, 24), (i - 3.5) * 0.62)
	cam(Vector3(0, 1.1, 6.2), Vector3(0, 0.95, 0)); await snap("look1"); cam(Vector3(0.9, 1.65, 1.6), Vector3(0.9, 1.5, 0), 45); await snap("look2"); get_tree().quit()
func faces(n: String, L: Array) -> void:      # portraits: every figure alone in front of the camera, put together to one sheet
	var im := Image.create(320 * 5, 400 * ceili(L.size() / 5.0), false, Image.FORMAT_RGB8); var k := 0
	for f in L:
		var r: CharacterRig = f.call(); r.animate(0.05); await get_tree().process_frame; var h := r.skel.global_transform * r.skel.get_bone_global_pose(r.skel.find_bone("head")).origin
		cam(h + Vector3(0.10 if k % 2 else -0.22, 0.10, 1.15), h + Vector3(0, 0.035, 0), 24)
		for i in 3: await RenderingServer.frame_post_draw
		var q := get_viewport().get_texture().get_image(); q.convert(Image.FORMAT_RGB8); var H := q.get_height(); q = q.get_region(Rect2i((q.get_width() - H * 4 / 5) / 2, 0, H * 4 / 5, H)); q.resize(320, 400, Image.INTERPOLATE_LANCZOS); im.blit_rect(q, Rect2i(0, 0, 320, 400), Vector2i(k % 5 * 320, k / 5 * 400)); k += 1; r.free()
	im.save_png("%s/n_%s.png" % [out, n]); print("view ", n)
func face(i: int, off := 40) -> CharacterRig:
	var k: String = ["woman_kurta", "woman_tee", "woman_sari", "woman_salwar"][i % 4]; var t := People.wear(k, off + i, 23); t.who.f = i % 10; t.who.p = "f%d" % (i % 3)
	if t.who.h in ["veil", "bob01", "bob02"]: t.who.h = "plait"
	return put(k, t, 0.0)
func l_faces() -> void: await faces("faces", range(10).map(func(i): return face.bind(i))); get_tree().quit()
func l_info() -> void:
	for k in ["woman_sari", "woman_kurta", "woman_salwar", "woman_tee", "woman_elder"]:
		var B := Wardrobe.body(k); var J: PackedVector3Array = B.joints; print("view ", k, " J ", [J[0], J[1], J[2], J[3], J[4], J[6], J[12], J[13], J[14]])
		for n in B.at: var a: Array = (B.mesh as Mesh).surface_get_arrays(B.at[n]); var b := AABB(a[0][0], Vector3.ZERO); for p in a[0]: b = b.expand(p)
		for n in B.at: var a: Array = (B.mesh as Mesh).surface_get_arrays(B.at[n]); var b := AABB(a[0][0], Vector3.ZERO); _grow(a[0], b, n, a)
	var H := People.head("woman_tee", 0, false); for i in H.get_surface_count(): _grow(H.surface_get_arrays(i)[0], AABB(H.surface_get_arrays(i)[0][0], Vector3.ZERO), H.surface_get_name(i), H.surface_get_arrays(i))
	get_tree().quit()
func _grow(v: PackedVector3Array, b: AABB, n: String, a: Array) -> void:
	for p in v: b = b.expand(p)
	print("view   ", n, " v", v.size(), " t", a[Mesh.ARRAY_INDEX].size() / 3, " y ", snappedf(b.position.y, 0.01), "..", snappedf(b.end.y, 0.01), " x ", snappedf(b.position.x, 0.01), "..", snappedf(b.end.x, 0.01), " z ", snappedf(b.position.z, 0.01), "..", snappedf(b.end.z, 0.01), " col ", a[Mesh.ARRAY_COLOR] != null, " uv2 ", a[Mesh.ARRAY_TEX_UV2] != null)
func l_uv() -> void:
	for q in [["woman_sari", "bottom"], ["woman_salwar", "top"], ["woman_tee", "bottom"]]:
		var B := Wardrobe.body(q[0]); var a: Array = (B.mesh as Mesh).surface_get_arrays(B.at[q[1]]); var v: PackedVector3Array = a[0]; var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for t in [0, 300, 900, 1500, 2400]: if t + 2 < ix.size(): print("view ", q, v[ix[t]], u[ix[t]], v[ix[t + 1]], u[ix[t + 1]], " c ", a[Mesh.ARRAY_COLOR][ix[t]], " len/uv ", v[ix[t]].distance_to(v[ix[t + 1]]) / maxf(0.0001, u[ix[t]].distance_to(u[ix[t + 1]])))
	get_tree().quit()

func l_dress() -> void:
	var i := 0; var K := ["half", "lehenga", "mekhela", "puan", "anarkali", "kurti", "half", "lehenga"]
	for s in K: var k: String = Attire.base(s); var t := People.wear(k, 200 + i * 37, 22, {"dress": s}); put(k, t, (i - 3.5) * 0.74, 0.0, 0.0 if i < 6 else PI * 0.8, 1.3 if i % 2 else 0.0, 0.4); i += 1
	cam(Vector3(0, 1.0, 6.4), Vector3(0, 0.85, 0)); await snap("dress1"); cam(Vector3(-2.2, 1.3, 3.0), Vector3(-2.1, 0.95, 0), 40); await snap("dress2"); cam(Vector3(0.9, 1.3, 3.0), Vector3(0.8, 0.95, 0), 40); await snap("dress3"); get_tree().quit()
func l_dress2() -> void:
	var i := 0
	for s in ["maxi", "longskirt", "rara", "maxi", "longskirt", "rara", "maxi", "rara"]: var k: String = Attire.base(s); var t := People.wear(k, 300 + i * 41, 24, {"dress": s}); put(k, t, (i - 3.5) * 0.74, 0.0, 0.0 if i < 6 else PI * 0.8, 1.3 if i % 2 else 0.0, 0.4); i += 1
	cam(Vector3(0, 1.0, 6.4), Vector3(0, 0.85, 0)); await snap("dress4"); cam(Vector3(-2.2, 1.3, 3.0), Vector3(-2.1, 0.95, 0), 40); await snap("dress5"); get_tree().quit()
func l_guns() -> void:
	var i := 0
	for n in ["pistol", "target", "flare", "revolver", "smg", "carbine", "pump", "guard", "dart", "rifle", "sniper", "shotgun", "country"]:
		var b := MeshBuilder.new(); Arms.shape(b, n); var m := MeshInstance3D.new(); m.mesh = b.commit(); add_child(m); m.position = Vector3((i % 3 - 1) * 1.25, 1.75 - (i / 3) * 0.42, 0); m.rotation.y = PI / 2 - 0.25; i += 1
	cam(Vector3(0, 0.95, 5.6), Vector3(0, 0.95, 0), 24); await snap("guns"); get_tree().quit()
