class_name Trials extends Node3D
## The mist hill: an old stone gate, three cold lamps and mist that does not go away. Three trials light the lamps: fly through eight rings with the big kite,
## take ten hurdles on a horse in fifty seconds, remember the safe stones and walk over them. With each lamp the mist lifts; then the bell rings.
const RINGS := 8
const HURDLES := 10
const TIME := 50.0
const COLS := 5
const ROWS := 7
const MIST := "shader_type spatial; render_mode blend_mix, unshaded, depth_draw_never, cull_disabled, shadows_disabled; uniform float k = 1.0; uniform sampler2D noise: repeat_enable; varying float id; varying float wy; uniform float low = 0.0; void vertex(){ id=INSTANCE_CUSTOM.x; vec3 c=MODEL_MATRIX[3].xyz; c.x+=sin(TIME*0.13+id*9.0)*1.6; c.z+=cos(TIME*0.11+id*7.0)*1.6; VIEW_MATRIX; MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*length(MODEL_MATRIX[0].xyz),INV_VIEW_MATRIX[1]*length(MODEL_MATRIX[1].xyz),INV_VIEW_MATRIX[2],vec4(c,1.0)); wy=c.y+VERTEX.y*length(MODEL_MATRIX[1].xyz)-low; } void fragment(){ vec2 p=UV*2.0-1.0; float r=length(p); float n=texture(noise,UV*0.35+vec2(id*3.1+TIME*0.008,id)).r*0.6+texture(noise,UV*0.8-vec2(TIME*0.011,id*2.0)).g*0.4; float d=-VERTEX.z; ALBEDO=vec3(0.80,0.84,0.88); ALPHA=k*smoothstep(1.0,0.25,r)*smoothstep(0.25,0.75,n)*0.42*smoothstep(1.5,8.0,d)*smoothstep(-0.2,2.4,wy); }"
const COLD := Color(0.45, 0.47, 0.50)
var main: Node
var s: Fair.Site
var run := ""                         # the trial that is under way: rings, horse, stones
var horse: Horse
var _t := 0.0
var _mist: MultiMeshInstance3D
var _mm := ShaderMaterial.new()
var _lamps: Array = []                # [mesh, light]
var course := PackedVector3Array()      # the way along the hurdles
static var say := ""                   # the line at the bottom while riding
var _beam: MeshInstance3D = null      # over the next hurdle
var _fx: Node3D                       # rings or hurdles
var _list: Array = []
var _i := 0
var _miss := 0
var _path: Array = []                 # the safe column of each row
var _slabs: Array = []                # [node, row, column]
var _show := 0.0
var _row := -1
var _bell: Node3D
var _last := Vector3.ZERO
var log_: Array = []                  # how far from the middle each ring was passed
var g0 := 0.0
static func place(F: Fair) -> void:
	if World.P == null or World.P.head.kind in ["ruins", "island"]: return
	var dice := F._r.state; F._r.seed = hash(World.P.id) + 4711; var at := Vector3.INF; for q in [[140.0, 1400.0, 0.12], [90.0, 2600.0, 0.22]]: if at == Vector3.INF: at = F.free_land(13.0, q[0], q[1], q[2])
	F._r.state = dice; if at == Vector3.INF: return
	var st := Fair.Site.new(); st.kind = "mist"; st.r = 13.0; st.fair = F; st.name_ = "Mist hill"; st.position = at; st.process_mode = Node.PROCESS_MODE_PAUSABLE; F.add_child(st); F.sites.append(st); F._level(st); var t := Trials.new(); t.main = F.main; t.s = st; t.name = "trials"; st.add_child(t); t._build()
static func book() -> Dictionary: var B: Dictionary = GameState.more.get_or_add("trials", {}); return B.get_or_add(World.P.id, {})
func lit() -> int: return ["rings", "horse", "stones"].filter(func(k): return book().has(k)).size()
func _y(x: float, z: float) -> float: var q := Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z); return s.fair._y(s, q.x, q.z)
func _build() -> void:
	var P := World.P; var e := P.nearest(s.position, 9, 2); var to: Vector3 = (P.along(e[0], e[1])[0] - s.position) if e[0] >= 0 else Vector3.BACK; rotation.y = atan2(to.x, to.z); var r := RandomNumberGenerator.new(); r.seed = 41; var b := MeshBuilder.new(); var body := StaticBody3D.new(); body.collision_layer = 17; body.collision_mask = 0; add_child(body)
	g0 = -INF; for x in [-5.0, 0.0, 5.0]: for z in [-10.0, -5.0, 0.0, 4.0]: g0 = maxf(g0, _y(x, z))
	g0 += 0.12; var box := func(m: String, c: Vector3, z: Vector3, col: Color) -> void:
		b.box(m, c, z, col, "fblrtd"); var q := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = z; q.shape = bx; q.position = c; body.add_child(q)
	box.call("sandstone", Vector3(0, g0 - 1.2, -3.2), Vector3(11.0, 2.4, 14.4), COLD.lightened(0.12)); for i in 3: box.call("sandstone", Vector3(0, g0 - 0.12 * (i + 1) - 1.0, 4.2 + i * 0.5), Vector3(5.0, 2.0, 0.6), COLD.lightened(0.05 * i))
	for sx: float in [-1.0, 1.0]:      # the gate with its leaning lintel
		box.call("templestone", Vector3(sx * 2.1, g0 + 1.7, 3.1), Vector3(0.9, 3.4, 0.9), COLD.lightened(0.10)); b.lathe("templestone", Vector3(sx * 2.1, g0 + 3.4, 3.1), [Vector2(0.62, 0), Vector2(0.70, 0.18), Vector2(0.5, 0.26)], 10, COLD)
		for i in 4: var h := [2.8, 1.5, 2.1, 0.9][i] as float; box.call("sandstone", Vector3(sx * 5.0, g0 + h / 2, 1.4 - i * 3.3), Vector3(0.7, h, 0.7), COLD.lightened(0.04 * i)); for k in 7: FishFarm.leaf(b, Vector3(sx * 5.0, g0 + h, 1.4 - i * 3.3), Vector3(cos(k * 0.9), 0, sin(k * 0.9)) * r.randf_range(0.3, 0.6), r.randf_range(0.05, 0.2), 0.09, Color(0.16, 0.30, 0.10), 2.2)
	b.xf = Transform3D(Basis(Vector3.BACK, 0.03), Vector3(0, g0 + 3.85, 3.1)); b.box("templestone", Vector3.ZERO, Vector3(6.2, 0.55, 1.0), COLD.lightened(0.12), "fblrtd"); b.box("templecarve", Vector3(0, 0.42, 0), Vector3(4.6, 0.35, 0.8), COLD.lightened(0.10), "fblrtd"); b.xf = Transform3D()
	box.call("templestone", Vector3(0, g0 + 0.25, -9.0), Vector3(3.6, 0.5, 2.4), COLD); for sx: float in [-1.3, 1.3]: box.call("templestone", Vector3(sx, g0 + 1.8, -9.0), Vector3(0.35, 2.7, 0.35), COLD.lightened(0.10))
	b.box("templestone", Vector3(0, g0 + 3.3, -9.0), Vector3(3.6, 0.3, 1.2), COLD.lightened(0.08), "fblrtd"); for i in 3: b.box("templestone", Vector3(0, g0 + 3.6 + i * 0.3, -9.0), Vector3(2.8 - i * 0.8, 0.3, 1.0 - i * 0.2), COLD.lightened(0.05 * i), "fblrt")
	_bell = Node3D.new(); _bell.position = Vector3(0, g0 + 3.1, -9.0); add_child(_bell); var bb := MeshBuilder.new(); bb.lathe("gold", Vector3(0, -1.15, 0), [Vector2(0.50, 0), Vector2(0.46, 0.05), Vector2(0.34, 0.35), Vector2(0.29, 0.72), Vector2(0.18, 0.92), Vector2(0, 0.97)], 20, Color(0.72, 0.52, 0.22)); bb.box("metal", Vector3(0, -0.1, 0), Vector3(0.05, 0.3, 0.05), Color(0.2, 0.2, 0.2), "fblr"); bb.lathe("metal", Vector3(0, -1.28, 0), [Vector2(0, 0), Vector2(0.09, 0.07), Vector2(0, 0.16)], 8, Color(0.2, 0.18, 0.16)); var bm := MeshInstance3D.new(); bm.mesh = bb.commit(); _bell.add_child(bm)
	for i in 3:
		var p := Vector3([-3.6, 0.0, 3.6][i], g0, [-7.4, -6.9, -7.4][i]); b.lathe("templestone", p, [Vector2(0.34, 0), Vector2(0.34, 0.12), Vector2(0.16, 0.2), Vector2(0.14, 0.95), Vector2(0.36, 1.1), Vector2(0.38, 1.22), Vector2(0, 1.14)], 12, COLD.lightened(0.14)); var f := MeshInstance3D.new(); var fb := MeshBuilder.new(); fb.lathe("bulb", Vector3.ZERO, [Vector2(0, 0), Vector2(0.10, 0.10), Vector2(0.07, 0.25), Vector2(0, 0.45)], 8, Color(1.0, 0.62, 0.18)); f.mesh = fb.commit(); f.position = p + Vector3(0, 1.18, 0); add_child(f)
		var o := OmniLight3D.new(); o.light_color = Color(1.0, 0.66, 0.28); o.omni_range = 6.0; o.shadow_enabled = false; o.position = p + Vector3(0, 1.7, 0); add_child(o); _lamps.append([f, o])
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 260; add_child(m)
	for row in ROWS: for c in COLS:      # the stones lie in a shallow bed in front of the bell
		var n := MeshInstance3D.new(); var sb := MeshBuilder.new(); sb.box("concrete", Vector3(0, 0.05, 0), Vector3(0.92, 0.10, 0.92), COLD.lightened(0.10 + 0.05 * ((row * 3 + c) % 3)), "fblrt"); sb.lathe("templecarve", Vector3(0, 0.10, 0), [Vector2(0.26, 0), Vector2(0.24, 0.012), Vector2(0, 0.012)], [5, 6, 8, 4][(row + c * 2) % 4], COLD.lightened(0.02)); n.mesh = sb.commit(); n.position = Vector3((c - 2) * 1.0, g0, 1.7 - row * 1.0); add_child(n); _slabs.append([n, row, c])
	var k := _man(Vector3(3.4, g0, 4.6 - 1.8), 0.5, "woman_elder"); s.bub = Bubble.on(k, 2.0); s.call_ = "The mist came with a question. It leaves with an answer.|Three lamps. Three who dare.|My grandmother kept this bell. It has been silent since."
	var q := Fair.Spot.new(); q.label = "Ask the keeper of the hill"; q.f = ask; q.position = Vector3(3.4, g0, 3.4); add_child(q); var bs := Fair.Spot.new(); bs.label = "Ring the bell"; bs.f = ring_bell; bs.position = Vector3(0, g0 + 0.5, -7.9); add_child(bs)
	_make_mist(r); _lights()
func _man(p: Vector3, yaw: float, look: String) -> Interior.Person: var q := Basis(Vector3.UP, rotation.y) * p; var n: Interior.Person = s.fair._man(s, q.x, q.z, rotation.y + yaw, look); n.position.y = p.y; return n
func _make_mist(r: RandomNumberGenerator) -> void:
	var sh := Shader.new(); sh.code = MIST.replace(" VIEW_MATRIX;", ""); _mm.shader = sh; _mm.set_shader_parameter("low", s.position.y + g0); _mm.set_shader_parameter("noise", Mats.tex("noise.png")); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var q := QuadMesh.new(); q.size = Vector2(1, 1); mm.mesh = q; mm.instance_count = 42; _mist = MultiMeshInstance3D.new(); _mist.multimesh = mm; _mist.material_override = _mm; _mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _mist.custom_aabb = AABB(Vector3(-22, -4, -24), Vector3(44, 20, 44)); _mist.visibility_range_end = 230; add_child(_mist)
	for i in mm.instance_count: var a := r.randf() * TAU; var d := 4.0 + sqrt(r.randf()) * 11.0; var sc := r.randf_range(7.0, 12.0); mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * sc), Vector3(cos(a) * d, g0 + r.randf_range(0.8, 4.2), -3.0 + sin(a) * d))); mm.set_instance_custom_data(i, Color(r.randf(), 0, 0, 0))
func _lights() -> void:
	var L := ["rings", "horse", "stones"]; for i in 3: var on: bool = book().has(L[i]); _lamps[i][0].visible = on; _lamps[i][1].visible = on
	_mm.set_shader_parameter("k", [1.0, 0.62, 0.30, 0.0][lit()]); _mist.visible = lit() < 3
func ask() -> void:
	if run != "": main.life.ask("Keeper Vellamma", "One thing at a time.", [["I give up", func(): _end(); main.life.close()], ["Yes, yes", main.life.close]]); return
	var B := book(); var w := func(k: String, t: String) -> String: return t + ("   ✓" if B.has(k) else "")
	main.life.ask("Keeper Vellamma", "The mist sits on this hill since the lamps went out. Do what the old riders did, and each lamp wakes again." if lit() < 3 else "Look, one sees the whole land again! The lamps burn. You may play once more, only for the joy.", [[w.call("rings", "Trial of the air: eight rings, one flight"), func(): main.life.close(); rings()], [w.call("horse", "Trial of the horse: ten hurdles, %d seconds" % int(TIME)), func(): main.life.close(); hurdles()], [w.call("stones", "Trial of the stones: remember the way"), func(): main.life.close(); stones()], ["Another day", main.life.close]])
func _end() -> void:
	run = ""; say = ""; _list.clear(); if is_instance_valid(_fx): _fx.queue_free()
	_fx = null; for q in _slabs: q[0].position.y = g0; q[0].material_overlay = null
	main.hud.say_prompt("")
func _won(k: String, t: String) -> void:
	var first: bool = not book().has(k); var took := _t; _end(); var B := book(); B[k] = minf(float(B.get(k, 999.0)), took); _lights(); Sfx.play("complete", -3); GameState.coins += 600 if first else 120; GameState.count("trial"); GameState.toast.emit(t, ("A lamp wakes, and the mist lifts a little. ₹600." if lit() < 3 else "The last lamp! The mist is gone. Now ring the bell.") if first else "Once more, for the joy. ₹120.")
func ring_bell() -> void:
	Sfx.at("bell", _bell.global_position, 0); var t := create_tween(); for i in 6: t.tween_property(_bell, "rotation:x", 0.5 * pow(0.7, i) * (1 if i % 2 else -1), 0.5).set_trans(Tween.TRANS_SINE)
	if lit() == 3 and not book().has("bell"): book()["bell"] = GameState.day; GameState.coins += 3000; GameState.count("mist_hill"); Seen.add("place", s.name_); main.hud.big_done("THE MIST IS GONE", "The bell of the hill rings again.   +₹3,000")
	elif lit() < 3: GameState.toast.emit("A dull sound", "The mist swallows it. %d of 3 lamps burn." % lit())

# --- the rings -----------------------------------------------------------------------------------
## Where the big kite goes when nobody steers: the same wind as in the flight itself, a little lower, because steering costs height.
static func flight(o: Vector3, h: float) -> PackedVector3Array:
	var f := Vector3(sin(h), 0, cos(h)); var v := Vector3(f.x, 0.9, f.z) * 5.0; var p := o; var g := 4.2; var t := 0.0; var out := PackedVector3Array(); var dt := 1.0 / 60.0
	for i in 1500: t += dt; g = maxf(0.0, g - dt); var lift := 8.5 * smoothstep(0.0, 1.0, g) + 0.7 * sin(t * 0.45); v.y = lerpf(v.y, lift - 2.3, 1 - exp(-2.6 * dt)); var fl := Vector3(v.x, 0, v.z).lerp(f * 9.0, 1 - exp(-1.1 * dt)); v = Vector3(fl.x, v.y, fl.z); p += v * dt; if i % 12 == 0: out.append(p)
	return out
func _bad(q: Vector3) -> float: return 20.0 if World.clamp_pos(q).distance_to(q) > 1.0 else (1.0 if q.y - World.ground(q) < 16.0 and Plot.house(World.P, Vector2(q.x, q.z), 7.0) else 0.0)
func rings() -> void:
	var P: Player = main.player; var w: String = main.kite_wing.can(); var o := to_global(Vector3(0, g0 + 0.3, 7.5)); o.y = maxf(World.ground(o) + 0.3, o.y - 0.4)
	if w != "" and not w.begins_with("Find"): GameState.toast.emit("Trial of the air", w); return
	_end(); var best := 0.0; var bs := INF; for k in 24:      # the way with the fewest roofs
		var h := k * TAU / 24; var sc := 0.0; var L := flight(o, h); for i in range(4, L.size(), 4): sc += _bad(L[i])
		if sc < bs: bs = sc; best = h
	run = "rings"; log_.clear(); _t = 0.0; _i = 0; _miss = 0; var F := flight(o, best); var side := Vector3(sin(best), 0, cos(best)).cross(Vector3.UP); _fx = Node3D.new(); main.add_child(_fx); var last := F.size() - 1; for i in range(20, F.size()): if F[i].y - World.ground(F[i]) < 7.0: last = i; break
	for i in RINGS:
		var j := int(lerpf(24.0, last - 2.0, float(i) / (RINGS - 1))); var p := F[j] + side * 2.0 * sin(i * 1.1); var n := Node3D.new(); _fx.add_child(n); n.global_transform = Transform3D(Basis(Vector3.UP, best), p); var m := MeshInstance3D.new(); var t := TorusMesh.new(); t.inner_radius = 3.8; t.outer_radius = 4.2; t.rings = 40; t.ring_segments = 8; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color(1.0, 0.72, 0.16); t.material = mt; m.mesh = t; m.rotation.x = PI / 2; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(m); _list.append([n, mt, 0])
	P.teleport(o, best); P.heading = best; main.cam.yaw = best + PI; main.cam.snap(); _last = o; main.sky_dive.kite(); GameState.count("kitewing"); GameState.toast.emit("Trial of the air", "Eight rings in one flight. [A] [D] steer, [W] faster, [S] higher and slower.")
func _rings() -> void:
	var p: Vector3 = main.player.global_position + Vector3.UP * 1.0
	for q in _list: if q[2] == 0: var n: Node3D = q[0]; var a := n.to_local(_last); var c := n.to_local(p); if a.z < 0.0 and c.z >= 0.0: var hit := a.lerp(c, a.z / (a.z - c.z)); var ok := Vector2(hit.x, hit.y).length() < 4.3; q[2] = 1 if ok else 2; log_.append(Vector2(hit.x, hit.y).snappedf(0.1)); q[1].albedo_color = Color(0.25, 0.95, 0.45) if ok else Color(0.95, 0.20, 0.16); _i += int(ok); _miss += int(not ok); Sfx.play("coin" if ok else "fail", -6, 1.0 + _i * 0.06)
	_last = p
	if main.player.air == null and _t > 1.0:
		if _i == RINGS: _won("rings", "Eight of eight!")
		else: var n := _i; _end(); GameState.toast.emit("%d of %d rings" % [n, RINGS], "So close to the sky. Ask the keeper for another try.")

# --- the horse -----------------------------------------------------------------------------------
## A way without a step back: the route may look into a side street first and turn round there.
static func _plain(w: PackedVector3Array) -> PackedVector3Array:
	var i := 0
	while i + 2 < w.size():
		if w[i].distance_to(w[i + 2]) < 0.6: w.remove_at(i + 1); w.remove_at(i + 1); i = maxi(0, i - 1)
		else: i += 1
	while w.size() > 2 and (w[1] - w[0]).dot(w[2] - w[1]) < 0.0: w.remove_at(0)
	return w
## How much the way turns from sixteen metres before this place to ten metres after it.
static func _bend(w: PackedVector3Array, d: float) -> float: var a := _on(w, d - 16.0); var m := _on(w, d); var c := _on(w, d + 10.0); return absf(angle_difference(atan2(m.x - a.x, m.z - a.z), atan2(c.x - m.x, c.z - m.z)))
static func _on(w: PackedVector3Array, d: float) -> Vector3:
	for i in range(1, w.size()):
		var L := w[i].distance_to(w[i - 1]); if d <= L: return w[i - 1].lerp(w[i], maxf(0.0, d) / maxf(L, 0.01))
		d -= L
	return w[-1]
func hurdles() -> void:
	_end(); var P := World.P; var o := to_global(Vector3(0, 0, 10.0)); var best := PackedVector3Array(); var bs := INF
	for k in 16:      # a course along the street, as straight as the town has one
		var a := k * TAU / 16; var q := World.clamp_pos(o + Vector3(cos(a), 0, sin(a)) * 330.0); var w := _plain(P.route(o, q)); var L := 0.0; var bend := 0.0; for i in range(1, w.size()): L += w[i].distance_to(w[i - 1]); if i > 1: bend += absf(angle_difference(atan2(w[i].x - w[i - 1].x, w[i].z - w[i - 1].z), atan2(w[i - 1].x - w[i - 2].x, w[i - 1].z - w[i - 2].z)))
		if L < 300.0: continue
		if bend < bs: bs = bend; best = w
	if best.is_empty(): GameState.toast.emit("Trial of the horse", "No street here is long enough."); return
	run = "horse"; _t = -3.0; _i = 0; _miss = 0; _fx = Node3D.new(); main.add_child(_fx); var at := 0.0; var next := 24.0; var bm := MeshBuilder.new(); for sd in [-1.0, 1.0]: for h in 5: bm.box("paint", Vector3(sd * 1.5, 0.12 + h * 0.24, 0), Vector3(0.14, 0.24, 0.14), Color(0.85, 0.12, 0.10) if h % 2 == 0 else Color(0.95, 0.95, 0.93), "fblrt")
	var post := bm.commit(); var bb := MeshBuilder.new(); for i in 6: bb.box("paint", Vector3(-1.25 + i * 0.5, 0, 0), Vector3(0.5, 0.09, 0.09), Color(0.85, 0.12, 0.10) if i % 2 == 0 else Color(0.95, 0.95, 0.93), "fblrtd")
	var bar := bb.commit(); var start := best[0]; var d0 := (best[1] - best[0]).normalized()
	for i in range(1, best.size()):
		var a := best[i - 1]; var c := best[i]; var L := a.distance_to(c); var d := (c - a) / maxf(L, 0.01)
		while next <= at + L and _list.size() < HURDLES:
			if _bend(best, next) > 0.42: next += 3.0; continue      # never in a corner: the horse needs a straight run
			var p := a + d * (next - at) - d.cross(Vector3.UP) * 1.4; p.y = World.ground(p); var n := Node3D.new(); _fx.add_child(n); n.global_transform = Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), p); var m := MeshInstance3D.new(); m.mesh = post; n.add_child(m); var m2 := MeshInstance3D.new(); m2.mesh = bar; m2.position.y = 0.62; n.add_child(m2); _list.append([n, m2, 0]); next += 24.0
		at += L
	if not is_instance_valid(horse): horse = Horse.saddle(Transform3D(Basis(), start), 1); horse.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(horse); main.vehicles.append(horse)
	var q := start - d0.cross(Vector3.UP) * 1.4; q.y = World.ground(q) + 0.1; horse.wind = 1.0; horse.speed = 0.0; horse.global_transform = Transform3D(Basis(Vector3.UP, atan2(d0.x, d0.z)), q); horse.reset_physics_interpolation(); if main.player.vehicle != horse: main.player.teleport(q + Vector3.UP * 0.2, atan2(d0.x, d0.z)); main.player.enter_vehicle(horse)
	main.cam.yaw = atan2(d0.x, d0.z) + PI; main.cam.pitch = -0.16; main.cam.snap(); main.film.stop()
	_last = horse.global_position; course = best; main.way = best.duplicate(); GameState.toast.emit("Trial of the horse", "[SHIFT] gallop, [SPACE] jump. A fallen bar costs three seconds.")
func _horse() -> void:
	if main.player.vehicle != horse:
		if _t > 2.0: _end(); GameState.toast.emit("You got off", "The trial is over. Ask the keeper again.")
		return
	if _beam == null or not is_instance_valid(_beam):      # a pillar of light over the hurdle that comes next
		var cm := CylinderMesh.new(); cm.top_radius = 0.9; cm.bottom_radius = 0.9; cm.height = 26.0; cm.cap_top = false; cm.cap_bottom = false; cm.radial_segments = 16
		_beam = MeshInstance3D.new(); _beam.mesh = cm; _beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _beam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _beam.material_override = Mats.shader("shader_type spatial; render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never; void fragment(){ ALBEDO=vec3(1.0,0.72,0.22); ALPHA=0.34*clamp(UV.y*2.0,0.0,1.0); }"); _fx.add_child(_beam)
	for q in _list: if q[2] == 0: _beam.global_position = q[0].global_position + Vector3.UP * 13.0; break
	var p := horse.global_position; if _t < 0.0: horse.speed = 0.0; say = "%d" % ceili(-_t); _last = p; return
	for q in _list:
		if q[2] != 0: continue
		var n: Node3D = q[0]; var a := n.to_local(_last); var c := n.to_local(p)
		if a.z < 0.0 and c.z >= 0.0 and absf(c.x) < 6.0:
			var ok := absf(c.x) < 1.7 and horse.hop > 0.42; q[2] = 1 if ok else 2; _i += 1; if ok: Sfx.play("coin", -6, 1.0 + _i * 0.05)
			else: _t += 3.0; _miss += 1; horse.speed *= 0.5; Sfx.play("hit", -6); var b: Node3D = q[1]; var t := create_tween(); t.tween_property(b, "position", Vector3(0.2, 0.06, 0.7), 0.35); t.parallel().tween_property(b, "rotation", Vector3(0.4, 0.5, 0.2), 0.35)
	_last = p; say = ("%d of %d hurdles     %.1f s     [SPACE]  jump" % [_i, HURDLES, maxf(0.0, TIME - _t)])
	if _t > TIME: var n := _i; _end(); GameState.toast.emit("Time is over", "%d of %d hurdles. The horse wants to try again." % [n, HURDLES])
	elif _i >= _list.size(): var left := TIME - _t; _won("horse", "Ten hurdles, %.1f seconds left" % left)

# --- the stones ----------------------------------------------------------------------------------
func stones() -> void:
	_end(); run = "stones"; _t = 0.0; _row = -1; _path.clear(); var c := 1 + randi() % 3; for i in ROWS: _path.append(c); c = clampi(c + [-1, 1, 1, -1, 0][randi() % 5], 0, COLS - 1)
	_show = 4.5; main.player.teleport(to_global(Vector3(0, g0 + 0.1, 3.5)), rotation.y + PI); main.cam.yaw = rotation.y; main.cam.pitch = -0.45; main.cam.snap(); _light(true); GameState.toast.emit("Trial of the stones", "Remember the stones that glow. Then walk over them, row by row.")
func _light(on: bool) -> void:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.albedo_color = Color(1.0, 0.66, 0.18, 0.55)
	for q in _slabs: q[0].material_overlay = m if on and q[2] == _path[q[1]] else null
## Row and column of the stone under a place of this hill; row -1: none.
func stone_at(l: Vector3) -> Vector2i: var row := roundi(1.7 - l.z); var c := roundi(l.x) + 2; return Vector2i(row, c) if row >= 0 and row < ROWS and c >= 0 and c < COLS else Vector2i(-1, -1)
func _stones(dt: float) -> void:
	if _show > 0.0:
		_show -= dt; main.player.velocity = Vector3.ZERO; main.hud.say_prompt("Remember   %d" % ceili(_show)); if stone_at(to_local(main.player.global_position)).x >= 0: main.player.teleport(to_global(Vector3(0, g0 + 0.1, 3.5)), rotation.y + PI); return
		if _show <= 0.0: _light(false)
		return
	var l := to_local(main.player.global_position); var q := stone_at(l); main.hud.say_prompt("Stone %d of %d" % [_row + 1, ROWS])
	if l.y < g0 - 1.5 or Vector2(l.x, l.z + 1.0).length() > 16.0: _end(); GameState.toast.emit("You left the stones", "They will wait."); return
	if l.z < -4.9 and _row < ROWS - 1 and _row >= 0 or q.x > _row + 1 or q.x >= 0 and q.y != _path[q.x]: _fell(q); return
	if q.x == _row + 1: _row = q.x; Sfx.play("click", -4, 0.8 + 0.1 * _row); for w in _slabs: if w[1] == q.x and w[2] == q.y: w[0].position.y = g0 - 0.03
	if _row == ROWS - 1: _won("stones", "Over the stones!")
func _fell(q: Vector2i) -> void:
	for w in _slabs: if w[1] == q.x and w[2] == q.y: var t := create_tween(); t.tween_property(w[0], "position:y", g0 - 0.4, 0.15); t.tween_interval(0.6); t.tween_property(w[0], "position:y", g0, 0.4)
	Sfx.play("hit", -8, 0.7); _miss += 1; _row = -1; for w in _slabs: if w[1] != q.x: w[0].position.y = g0
	main.player.teleport(to_global(Vector3(0, g0 + 0.1, 3.5)), rotation.y + PI); _show = 2.5; _light(true); GameState.toast.emit("The stone gives way", "Back to the gate. Look once more.")
func _physics_process(dt: float) -> void:
	if run == "": return
	_t += dt; match run:
		"rings": _rings()
		"horse": _horse()
		"stones": _stones(dt)
func _exit_tree() -> void:
	say = ""; if is_instance_valid(_fx): _fx.queue_free()
