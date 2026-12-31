class_name ColourCrowd extends Node3D
## The festival of colours in the street: a decorated hand cart with heaps of powder, two drummers on it, and a whole crowd in white that dances round it and throws colours.
## You can throw a handful, be hit by one, and dance with them. Season places it on the festival day; it is gone with the day.
const C := [Color(0.92, 0.08, 0.42), Color(0.98, 0.74, 0.04), Color(0.10, 0.62, 0.24), Color(0.14, 0.34, 0.86), Color(0.94, 0.38, 0.05), Color(0.55, 0.12, 0.66)]
const WORDS := ["Holi hai!", "Don't be angry, it is Holi!", "Here, take some pink!", "White shirt? Not any more!", "Louder, drummer!"]
const DANCES := ["dance_bhangra", "dance_kuthu", "dance_garba", "clap", "dance_bhangra", "dance_filmy"]
var main: Node
var folk: Array[Interior.Person] = []
var _clouds: Array[CPUParticles3D] = []
var _r := RandomNumberGenerator.new()
var _t := 2.0
var _w := 5.0
var _next := 0
var _want := 0
var _song: AudioStreamPlayer3D
var _bub: Bubble
static func make(m: Node, par: Node3D, p: Vector3) -> ColourCrowd:
	var at := room(m, p); if at == Vector3.INF: return null
	var c := ColourCrowd.new(); c.main = m; par.add_child(c); c.global_position = at; var e := World.P.nearest(at, 10, 3); if e[0] >= 0: var r: Vector3 = World.P.along(e[0], e[1])[0]; c.rotation.y = atan2(r.x - at.x, r.z - at.z)
	c._r.seed = hash(at); c._build(); return c
## A free, nearly level round of ground beside a street.
static func room(m: Node, p: Vector3) -> Vector3:
	var P := World.P
	for i in 2400:
		var r := 5.4 if i % 2 == 0 or i < 500 else 4.5; var a := i * 2.399; var q := p + Vector3(cos(a), 0, sin(a)) * (12.0 + i * 0.16); if maxf(absf(q.x), absf(q.z)) > P.R - 30.0: continue
		q.y = P.height(q.x, q.z); if P.on_road(q, r) or P.sea and q.y < 0.8 or P.land_at(q.x, q.z) & 15 == 8 or P.nearest(q, 8, 2)[2] > 26.0: continue
		var lo := q.y; var hi := q.y; var bad := false
		for k in 20: var w := q + Vector3(cos(k * TAU / 20), 0, sin(k * TAU / 20)) * (r if k % 2 else r * 0.55); var y := P.height(w.x, w.z); lo = minf(lo, y); hi = maxf(hi, y); if Nav.at(P, w) >= 0 or P.on_road(w, 0.2): bad = true; break
		if bad or hi - lo > (0.7 if i < 700 else 1.3) or m.fair.sites.any(func(s): return Vector2(s.position.x - q.x, s.position.z - q.z).length() < s.r + r): continue
		return q
	return Vector3.INF
func _low(p: Vector3) -> float: return World.P.height((global_transform * p).x, (global_transform * p).z) - global_position.y
func _build() -> void:
	var b := MeshBuilder.new(); var g := _low(Vector3.ZERO) + 0.02
	b.box("wood", Vector3(0, g + 0.86, 0), Vector3(2.7, 0.09, 1.5), Color(0.44, 0.28, 0.16), "fblrtd")
	for s in [-1.0, 1.0]:      # wheels with spokes, and a skirt of coloured cloth
		for k in 16: var a := TAU * k / 16; b.xf = Transform3D(Basis(Vector3.BACK, a), Vector3(0, g + 0.50, s * 0.80)); b.box("wood", Vector3(0, 0.45, 0), Vector3(0.19, 0.08, 0.07), Color(0.62, 0.12, 0.10), "fblrtd"); if k % 2 == 0: b.box("wood", Vector3(0, 0.24, 0), Vector3(0.045, 0.40, 0.045), Color(0.92, 0.72, 0.16), "fblr")
		b.xf = Transform3D(); for k in 9: b.quad("cloth", Vector3(-1.32 + k * 0.2933, g + 0.56 - 0.06 * (k % 2), s * 0.77), Vector3(-1.32 + (k + 1) * 0.2933, g + 0.56 - 0.06 * ((k + 1) % 2), s * 0.77), Vector3(-1.32 + (k + 1) * 0.2933, g + 0.86, s * 0.76), Vector3(-1.32 + k * 0.2933, g + 0.86, s * 0.76), C[k % 6]); b.quad("cloth", Vector3(-1.32 + (k + 1) * 0.2933, g + 0.56 - 0.06 * ((k + 1) % 2), s * 0.765), Vector3(-1.32 + k * 0.2933, g + 0.56 - 0.06 * (k % 2), s * 0.765), Vector3(-1.32 + k * 0.2933, g + 0.86, s * 0.755), Vector3(-1.32 + (k + 1) * 0.2933, g + 0.86, s * 0.755), C[k % 6])
		b.box("wood", Vector3(1.95, g + 0.80, s * 0.42), Vector3(1.3, 0.07, 0.07), Color(0.44, 0.28, 0.16), "fblrtd")
	for x in [-1.25, 1.25]: for z in [-0.66, 0.66]: b.box("wood", Vector3(x, g + 2.05, z), Vector3(0.06, 2.35, 0.06), Color(0.90, 0.68, 0.18), "fblr")
	for s in [1.0, -1.0]: for k in 6:      # the canopy in stripes
		var x0 := -1.45 + k * 0.4833; b.quad("cloth", Vector3(x0, g + 3.12, s * 0.95), Vector3(x0 + 0.4833, g + 3.12, s * 0.95), Vector3(x0 + 0.4833, g + 3.62, 0), Vector3(x0, g + 3.62, 0), C[k % 6]); b.quad("cloth", Vector3(x0 + 0.4833, g + 3.115, s * 0.95), Vector3(x0, g + 3.115, s * 0.95), Vector3(x0, g + 3.615, 0), Vector3(x0 + 0.4833, g + 3.615, 0), C[k % 6].darkened(0.2))
	for z in [-0.95, 0.95]: for k in 24: var u := k / 24.0; b.lathe("cloth", Vector3(-1.45 + 2.9 * u, g + 3.02 - 0.16 * absf(sin(u * PI * 4)), z), [Vector2(0, 0), Vector2(0.055, 0.045), Vector2(0, 0.09)], 6, [Color(0.98, 0.52, 0.04), Color(0.98, 0.78, 0.08)][k % 2])
	for i in 5: b.lathe("metal", Vector3(-1.05 + i * 0.52, g + 0.905, 0.50), [Vector2(0, 0), Vector2(0.20, 0.0), Vector2(0.23, 0.05), Vector2(0.21, 0.05)], 16, Color(0.80, 0.80, 0.82)); b.lathe("flat", Vector3(-1.05 + i * 0.52, g + 0.93, 0.50), [Vector2(0.20, 0), Vector2(0.12, 0.10), Vector2(0.04, 0.17), Vector2(0, 0.18)], 14, C[i])
	var L := []; for i in 110: var a := _r.randf() * TAU; var d := sqrt(_r.randf()) * 5.2; var c := Vector3(cos(a) * d, 0, sin(a) * d); c.y = _low(c) + 0.03; L.append([c, _r.randf_range(0.3, 0.95), Color(C[i % 6].lerp(Color(0.55, 0.48, 0.40), 0.15), _r.randf_range(0.35, 0.85))])
	add_child(dust(L, _r, 60.0, func(q: Vector3) -> float: return _low(q) + 0.03))
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 130; add_child(m); var body := StaticBody3D.new(); body.collision_layer = 16; body.collision_mask = 0; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(2.8, 1.2, 1.7); cs.shape = bx; cs.position = Vector3(0, g + 0.6, 0); body.add_child(cs); add_child(body)
	for i in 6: _clouds.append(_cloud(C[i]))
	_want = 10 if int(Settings.v.npcs) < 10 else (16 if int(Settings.v.npcs) < 20 else 22); _song = AudioStreamPlayer3D.new(); _song.stream = Sfx.stream("song_beat"); _song.unit_size = 8.0; _song.max_distance = 90.0; _song.volume_db = -5; _song.position.y = 1.8; add_child(_song); _song.finished.connect(_song.play); _song.play()
	for q in [[Vector3(-0.6, 0.2, 5.0), "Throw colours", throw_], [Vector3(1.5, 0.2, 4.4), "Dance with them", join]]: var s := Fair.Spot.new(); s.label = q[1]; s.f = q[2]; s.position = Vector3(q[0].x, _low(q[0]) + 0.3, q[0].z); add_child(s)
func _cloud(col: Color) -> CPUParticles3D:
	var q := CPUParticles3D.new(); q.emitting = false; q.one_shot = true; q.explosiveness = 0.9; q.amount = 26; q.lifetime = 2.2; q.direction = Vector3.UP; q.spread = 55; q.initial_velocity_min = 1.0; q.initial_velocity_max = 3.2; q.gravity = Vector3(0, -0.9, 0); q.damping_min = 1.2; q.damping_max = 2.2; q.scale_amount_min = 0.5; q.scale_amount_max = 1.5; var cv := Curve.new(); cv.add_point(Vector2(0, 0.35)); cv.add_point(Vector2(1, 1.0)); q.scale_amount_curve = cv
	var k := Gradient.new(); k.set_color(0, Color(col, 0.55)); k.set_color(1, Color(col, 0.0)); q.color_ramp = k; var m := QuadMesh.new(); m.size = Vector2(0.75, 0.75); var t := StandardMaterial3D.new(); t.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; t.billboard_keep_scale = true; t.vertex_color_use_as_albedo = true; t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; t.roughness = 1.0; t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; t.albedo_texture = _soft(); m.material = t; q.mesh = m; add_child(q); return q
## Powder that has fallen on the ground: soft, torn spots. L holds [where, how wide, colour with its strength]; hh gives the height of the ground.
static func dust(L: Array, r: RandomNumberGenerator, far := 40.0, hh := Callable()) -> MeshInstance3D:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var i := 0
	for q in L:
		var g := r.randf() * TAU; var u: Vector3 = Vector3(cos(g), 0, sin(g)) * q[1]; var v: Vector3 = Vector3(-sin(g), 0, cos(g)) * q[1] * r.randf_range(0.5, 1.0); var P := [q[0] - u - v, q[0] + u - v, q[0] + u + v, q[0] - u + v]
		if hh.is_valid(): for k in 4: P[k].y = maxf(q[0].y, hh.call(P[k]))
		for k in [0, 1, 2, 0, 2, 3]: st.set_normal(Vector3.UP); st.set_color(q[2]); st.set_uv([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)][k]); st.add_vertex(P[k] + Vector3(0, 0.0003 * i, 0))
		i += 1
	var t := StandardMaterial3D.new(); t.vertex_color_use_as_albedo = true; t.vertex_color_is_srgb = true; t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; t.roughness = 1.0; t.albedo_texture = _soft(); t.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m := MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = t; m.visibility_range_end = far; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return m
static var _tex: ImageTexture
static func _soft() -> ImageTexture:
	if _tex: return _tex
	var n := FastNoiseLite.new(); n.frequency = 0.09; var im := Image.create(64, 64, false, Image.FORMAT_RGBA8); for y in 64: for x in 64: var d := Vector2(x - 31.5, y - 31.5).length() / 31.5; im.set_pixel(x, y, Color(1, 1, 1, clampf((1.0 - smoothstep(0.15, 1.0, d + 0.75 * n.get_noise_2d(x, y))), 0.0, 1.0)))
	_tex = ImageTexture.create_from_image(im); return _tex
## n handfuls fly up out of the crowd.
func puff(n: int) -> void: for i in n: var a := _r.randf() * TAU; _burst(Vector3(cos(a) * 2.6, 1.6, sin(a) * 2.6))
func _burst(p: Vector3) -> void: var q := _clouds[_next % _clouds.size()]; _next += 1; q.position = p; q.restart(); q.emitting = true
func _come() -> void:
	var i := folk.size(); var inner := int(_want * 0.4); var drum := i < 2; var look: String = ["man_kurta", "woman_kurta", "man_tee", "woman_salwar", "man_shirt"][i % 5] if not drum else "man_kurta"; var p := Vector3([-0.75, 0.75][i % 2], _low(Vector3.ZERO) + 0.93, -0.25); var yaw := 0.0
	if not drum:
		var ring := i - 2 < inner; var k := i - 2 if ring else i - 2 - inner; var n := inner if ring else _want - 2 - inner; var a := TAU * (k + (0.0 if ring else 0.5)) / n + 0.3; var d := 2.7 if ring else 4.0; p = Vector3(cos(a) * d, 0, sin(a) * d); p.y = _low(p) + 0.02; yaw = atan2(-p.x, -p.z)
		if World.P.on_road(global_transform * p, 0.2) or Nav.at(World.P, global_transform * p) >= 0: p = p * 0.75; p.y = _low(p) + 0.02
	var w := Color(0.94, 0.94, 0.92); var q := Cast.person(self, main, look, global_transform * p, yaw, "drum" if drum else DANCES[i % 6], "colour %d %s" % [i, World.P.id], {"top": w, "bottom": w.darkened(0.03), "accent": w, "plain": true}); q.position = p; q.rotation.y = yaw; q.player = null; q._t = _r.randf() * 0.4; q.who = "In the crowd"; FeastCorner.splash(q.rig, i); folk.append(q)
func _process(dt: float) -> void:
	var d := global_position.distance_to(main.player.global_position); var near: bool = d < 75.0 and not main.life.room; for q in folk: q.visible = near; q.slow = 1 if d < 14.0 else (2 if d < 30.0 else 3)
	if not near: return
	if folk.size() < _want: _come()      # one in every picture, so nothing stops
	var h := GameState.hour; _t -= dt; if _t <= 0.0: _t = _r.randf_range(0.8, 2.2); puff(1 + _r.randi() % 2)
	_w -= dt; if _w <= 0.0 and d < 18.0 and folk.size() > 3:
		_w = _r.randf_range(5, 9); var q: Interior.Person = folk[2 + _r.randi() % (folk.size() - 2)]; if is_instance_valid(_bub): _bub.queue_free()
		_bub = Bubble.on(q, 1.95); var t: String = WORDS[_r.randi() % WORDS.size()]; _bub.put(t, 3.0); Voice.say(t, 300 + folk.find(q), Cast.woman(str(q.rig.tints.get("who", {}).get("k", ""))), 0.6)
		if d < 7.0 and _r.randf() < 0.5 and main.player.vehicle == null: _burst(to_local(main.player.global_position) + Vector3.UP * 1.2); _hero()      # you are not spared
func _hero() -> void: FeastCorner.splash(main.player.rig, GameState.day); GameState.more["holi"] = GameState.day
func throw_() -> void:
	main.life._do("wave", 1.0, func(): _burst(Vector3(0, 1.8, 2.6)); _burst(Vector3(0.8, 1.6, 3.2)); _hero(); GameState.count("holi"); Sfx.at("splash", global_position, -14, 1.5); GameState.toast.emit("Happy Holi!", "One handful out, three handfuls back. A bath takes it off."), Vector3.INF, INF, "A handful of pink")
func join() -> void: var P: Player = main.player; P._emote = "dance_bhangra"; GameState.count("dance"); GameState.energy = minf(1.0, GameState.energy + 0.02); GameState.toast.emit("Dance!", "Walk away to stop.")
