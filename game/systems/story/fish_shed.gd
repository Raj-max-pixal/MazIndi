class_name FishShed extends Node3D
## Rosammal's place: a shed of tin sheets, a stove of mud, a wide iron pan full of whole fish in red-hot oil, smoke, and a cook who shouts at everybody.
const CRY := ["Hands away! It is as hot as the sun!", "Who touched my pan?", "Forty for the big one, twenty for the small one!", "You there! Eat, or make place!", "Do not stand in my smoke, stand in my queue!", "Lemon? Lemon is free, manners also."]
const RED := {"bottom": Color(0.90, 0.38, 0.06), "top": Color(0.92, 0.42, 0.56), "accent": Color(0.96, 0.70, 0.20)}
var main: Node
var n: Node3D = null
var cook: Interior.Person = null
var bub: Bubble
var fire: OmniLight3D
var sound: AudioStreamPlayer3D
var _for: Place = null
var _at := Vector3.INF
var _t := 0.0
var _say := 4.0
var _fish: MeshInstance3D
func arrive() -> void: _ensure()
func _ensure() -> void:
	if _for == World.P: return
	_for = World.P; if n: n.queue_free(); n = null
	_at = Vector3.INF; if _for == null or _for.id != "nagercoil": return
	var c: Vector3 = main.missions.spot("food#1"); var P := World.P; var best := INF
	for i in 420:      # level, free ground beside a street, as near to the old stall as there is
		var a := i * 2.39996; var r := 6.0 + sqrt(i) * 9.0; var q := P.roadside(c + Vector3(cos(a), 0, sin(a)) * r, 1.0 if i % 2 else -1.0, 4.0); var e := P.nearest(q, 8, 3); if e[0] < 0: continue
		var m: Vector3 = P.along(e[0], e[1])[0]; var f := (m - q) * Vector3(1, 0, 1); if f.length() < P.ewidth(e[0]) / 2 + 2.9 or f.length() > 16.0: continue
		var y := P.height(q.x, q.z); var bad := false
		for k in 8: var w := q + Vector3(cos(k * PI / 4), 0, sin(k * PI / 4)) * 2.9; if absf(P.height(w.x, w.z) - y) > 0.35 or P.on_road(w, 0.1) or Nav.at(P, w) >= 0: bad = true; break
		if bad or P.has_chunk(P.chunk_of(q)) and P.corners_near(P.chunk_of(q), Vector2(q.x, q.z), 3.2) > 0 or P.head.facilities.any(func(z): return Vector2(z.p[0] - q.x, z.p[2] - q.z).length() < 6.0) or main.fair.sites.any(func(s): return s.position.distance_to(q) < s.r + 4.0): continue
		var d := q.distance_to(c); if d < best: best = d; _at = Vector3(q.x, y, q.z); _yaw = atan2(f.x, f.z)
		if best < 60.0: break
	if _at != Vector3.INF: _build()
var _yaw := 0.0
func spot(k: String) -> Vector3:
	_ensure(); if _at == Vector3.INF: return main.missions.spot("food#1")
	var p := _at + Basis(Vector3.UP, _yaw) * (Vector3(0.0, 0, 3.3) if k != "cook" else Vector3(-0.47, 0.08, 0.85)); p.y = World.P.height(p.x, p.z) + 0.05; return p
static func sheet(b: MeshBuilder, a: Vector3, c: Vector3, up: Vector3, col: Color) -> void:      # a wall or roof of tin, seen from both sides
	b.quad("tin", a, c, c + up, a + up, col); b.quad("tin", c, a, a + up, c + up, col * 0.7)
func _build() -> void:
	n = Node3D.new(); n.position = _at; n.rotation.y = _yaw; n.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(n); n.reset_physics_interpolation(); main.fair.taken.append([_at, 4.0]); var b := MeshBuilder.new(); var T := Color(0.62, 0.60, 0.57); var R := Color(0.52, 0.33, 0.22)
	b.box("concrete", Vector3(0, 0.02, 0), Vector3(4.6, 0.12, 4.4), Color(0.40, 0.31, 0.24), "fblrt")
	for x in [-2.1, 2.1]: for z in [-1.9, 1.9]: b.lathe("wood", Vector3(x, 0, z), [Vector2(0.055, 0), Vector2(0.045, 2.55 if z < 0 else 2.95)], 7, Color(0.40, 0.29, 0.18))
	for i in 5: var x := -2.1 + i * 0.84; sheet(b, Vector3(x, 0.06, -1.95), Vector3(x + 0.86, 0.06, -1.95), Vector3(0, 2.45, 0), [T, R, T * 0.9, T, R * 1.2][i])
	for i in 3: var z := -1.95 + i * 0.8; sheet(b, Vector3(-2.12, 0.06, z), Vector3(-2.12, 0.06, z + 0.82), Vector3(0, 2.45, 0), [R, T, T * 0.85][i])
	for i in 6: var x := -2.5 + i * 0.84; var a := Vector3(x, 2.50 + 0.02 * (i % 2), -2.3); var c := Vector3(x + 0.88, 2.50 + 0.02 * (i % 2), -2.3); var q: Color = [T, T * 0.9, R, T, R * 1.1, T][i]; b.quad("tin", c, a, a + Vector3(0, 0.55, 4.9), c + Vector3(0, 0.55, 4.9), q); b.quad("tin", a, c, c + Vector3(0, 0.55, 4.9), a + Vector3(0, 0.55, 4.9), Color(0.16, 0.12, 0.10))
	for z in [-1.9, 0.0, 1.9]: b.box("wood", Vector3(0, 2.50 + (z + 2.3) * 0.112, z), Vector3(4.6, 0.07, 0.07), Color(0.34, 0.24, 0.15), "fblrtd")
	# the stove: a horseshoe of mud, black inside, wood in its mouth
	var S := Vector3(0.55, 0.08, 0.75); var mud := Color(0.47, 0.32, 0.22); b.lathe("plaster", S, [Vector2(0.78, 0.0), Vector2(0.76, 0.42), Vector2(0.66, 0.56), Vector2(0.50, 0.58), Vector2(0.46, 0.30)], 18, mud, mud.darkened(0.55)); b.box("flat", S + Vector3(0, 0.20, 0.70), Vector3(0.44, 0.34, 0.20), Color(0.04, 0.02, 0.02), "f"); b.box("bulb", S + Vector3(0, 0.12, 0.81), Vector3(0.36, 0.13, 0.01), Color(1.0, 0.34, 0.05), "f")
	for i in 4: b.xf = Transform3D(Basis(Vector3.UP, -0.24 + i * 0.16) * Basis(Vector3.RIGHT, -0.10), S + Vector3(-0.10 + i * 0.07, 0.10 + 0.05 * (i % 2), 1.05)); b.box("wood", Vector3.ZERO, Vector3(0.065, 0.065, 0.95), Color(0.36, 0.23, 0.13), "fblrtd"); b.box("bulb", Vector3(0, 0, -0.44), Vector3(0.07, 0.07, 0.12), Color(1.0, 0.30, 0.05), "fblrtd"); b.xf = Transform3D()
	# the pan, 1.3 m across, with a rim that glows and oil that is hotter than anything
	b.lathe("metal", S, [Vector2(0.0, 0.44), Vector2(0.40, 0.48), Vector2(0.62, 0.62), Vector2(0.68, 0.72), Vector2(0.65, 0.72), Vector2(0.58, 0.64)], 26, Color(0.10, 0.09, 0.09)); b.lathe("bulb", S, [Vector2(0.585, 0.632), Vector2(0.655, 0.722)], 26, Color(0.95, 0.20, 0.03)); for s in [-1.0, 1.0]: b.box("metal", S + Vector3(s * 0.75, 0.74, 0), Vector3(0.16, 0.03, 0.22), Color(0.14, 0.13, 0.13), "fblrtd")
	var oil := Mats.shader("shader_type spatial; varying vec3 w; float h(vec2 p){return fract(sin(dot(p,vec2(12.9,78.2)))*43758.5);} float n(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);} void vertex(){w=VERTEX;} void fragment(){ float r=length(w.xz)/0.6; float k=n(w.xz*14.0+vec2(0,TIME*0.7))*0.6+n(w.xz*37.0-vec2(TIME*1.6,0))*0.4; ALBEDO=mix(vec3(0.50,0.11,0.02),vec3(0.75,0.28,0.05),k); EMISSION=vec3(1.0,0.20,0.03)*(0.25+0.9*smoothstep(0.55,1.0,r)+0.7*smoothstep(0.62,0.8,k)); ROUGHNESS=0.12; }")
	var om := CylinderMesh.new(); om.top_radius = 0.595; om.bottom_radius = 0.5; om.height = 0.04; om.radial_segments = 28; var o := MeshInstance3D.new(); o.mesh = om; o.material_override = oil; o.position = S + Vector3(0, 0.635, 0); o.visibility_range_end = 70; n.add_child(o)
	var fb := MeshBuilder.new(); for i in 7: var a := i * 0.9 + 0.2; var r := 0.0 if i == 0 else 0.36; fb.xf = Transform3D(Basis(Vector3.UP, a + 1.2) * Basis(Vector3.BACK, 0.10 * sin(i * 3.0)), S + Vector3(cos(a) * r, 0.668, sin(a) * r)); _one(fb, 0.21 + 0.03 * (i % 3), Color(0.62, 0.22, 0.06) if i % 2 else Color(0.74, 0.30, 0.08)); fb.xf = Transform3D()
	_fish = Tales.mesh(n, fb, 60)
	# the table: raw fish on leaves, lemons, spice tins, plates
	b.box("wood", Vector3(-1.35, 0.78, 0.95), Vector3(1.25, 0.06, 0.75), Color(0.42, 0.29, 0.17), "fblrtd"); for x in [-1.85, -0.85]: for z in [0.65, 1.25]: b.box("wood", Vector3(x, 0.40, z), Vector3(0.06, 0.74, 0.06), Color(0.34, 0.23, 0.14), "fblr")
	b.quad("leaf_solid", Vector3(-1.9, 0.815, 1.25), Vector3(-1.05, 0.815, 1.25), Vector3(-1.05, 0.815, 0.75), Vector3(-1.9, 0.815, 0.75), Color(0.24, 0.50, 0.16)); for i in 5: b.xf = Transform3D(Basis(Vector3.UP, 1.5 + 0.1 * i), Vector3(-1.78 + i * 0.15, 0.845, 1.0)); _one(b, 0.20, Color(0.58, 0.62, 0.66) if i % 2 else Color(0.70, 0.52, 0.40)); b.xf = Transform3D()
	for i in 6: b.lathe("paint", Vector3(-0.95 + 0.07 * (i % 3), 0.81, 0.85 + 0.07 * (i / 3)), [Vector2(0, 0), Vector2(0.032, 0.03), Vector2(0, 0.065)], 8, Color(0.96, 0.84, 0.14))
	for i in 4: b.lathe("tin", Vector3(-1.8 + i * 0.2, 0.81, 0.66), [Vector2(0.07, 0), Vector2(0.07, 0.16), Vector2(0.0, 0.165)], 12, [Color(0.75, 0.16, 0.08), Color(0.90, 0.66, 0.12), Color(0.35, 0.22, 0.12), Color(0.80, 0.80, 0.78)][i])
	for i in 6: b.lathe("metal", Vector3(1.55, 0.10 + i * 0.022, 1.45), [Vector2(0.0, 0.0), Vector2(0.10, 0.0), Vector2(0.14, 0.025)], 14, Color(0.78, 0.78, 0.76))
	b.box("wood", Vector3(1.6, 0.30, -0.7), Vector3(0.8, 0.5, 1.4), Color(0.33, 0.22, 0.13), "fblrt"); for i in 9: b.box("wood", Vector3(1.35 + 0.12 * (i % 3) * 1.6, 0.60 + 0.08 * (i / 3), -0.7), Vector3(0.08, 0.07, 1.2), Color(0.40, 0.27, 0.16).lightened(0.05 * (i % 2)), "fblrt")
	# a calendar with a lamp and a lotus, a bulb on a wire, soot over the stove
	b.box("signpaint", Vector3(0.2, 1.72, -1.90), Vector3(0.50, 0.72, 0.012), Color(0.93, 0.88, 0.74), "f"); b.box("signpaint", Vector3(0.2, 1.86, -1.892), Vector3(0.44, 0.40, 0.006), Color(0.10, 0.26, 0.42), "f"); b.lathe("gold", Vector3(0.2, 1.72, -1.885), [Vector2(0.09, 0.0), Vector2(0.015, 0.03), Vector2(0.015, 0.15), Vector2(0.075, 0.19), Vector2(0.0, 0.20)], 12, Color.WHITE); b.lathe("bulb", Vector3(0.2, 1.92, -1.885), [Vector2(0.0, 0.0), Vector2(0.018, 0.03), Vector2(0.0, 0.09)], 8, Color(1.0, 0.72, 0.30)); for i in 5: b.box("cloth", Vector3(-0.0 + i * 0.1, 2.12, -1.885), Vector3(0.085, 0.07, 0.02), Color(0.96, 0.55, 0.05) if i % 2 else Color(0.98, 0.80, 0.10), "f")
	b.lathe("bulb", Vector3(-0.7, 2.20, 0.6), [Vector2(0.0, 0.0), Vector2(0.035, 0.03), Vector2(0.015, 0.09)], 10, Color(1.0, 0.82, 0.5)); b.box("wire", Vector3(-0.7, 2.52, 0.6), Vector3(0.008, 0.5, 0.008), Color(0.05, 0.05, 0.05), "fblr"); for x in [1.0, 1.75]: b.box("wood", Vector3(x + 0.1, 0.34, 2.35), Vector3(0.36, 0.05, 0.30), Color(0.48, 0.33, 0.19), "fblrtd"); for s in [-0.14, 0.14]: b.box("wood", Vector3(x + 0.1 + s, 0.17, 2.35), Vector3(0.04, 0.32, 0.26), Color(0.36, 0.25, 0.15), "fblr")
	Tales.mesh(n, b, 260); var B := Tales.body(n, 16); Tales.solid(B, Vector3(0, 1.25, -1.95), Vector3(4.3, 2.5, 0.1)); Tales.solid(B, Vector3(-2.12, 1.25, -0.75), Vector3(0.1, 2.5, 2.4)); Tales.solid(B, S + Vector3(0, 0.36, 0), Vector3(1.2, 0.72, 1.2)); Tales.solid(B, Vector3(-1.35, 0.4, 0.95), Vector3(1.25, 0.8, 0.75)); Tales.solid(B, Vector3(1.6, 0.4, -0.7), Vector3(0.8, 0.8, 1.4))
	Tales.smoke(n, S + Vector3(0, 0.85, 0), Color(0.88, 0.86, 0.83, 0.34), 0.8, 14, 1.0); Tales.smoke(n, Vector3(0.7, 3.0, 1.9), Color(0.55, 0.52, 0.50, 0.26), 1.7, 10, 0.9)
	fire = OmniLight3D.new(); fire.light_color = Color(1.0, 0.42, 0.14); fire.omni_range = 4.6; fire.light_energy = 1.6; fire.position = S + Vector3(0, 1.05, 0.5); fire.distance_fade_enabled = true; fire.distance_fade_begin = 40; n.add_child(fire)
	sound = AudioStreamPlayer3D.new(); sound.stream = Sfx.stream("rain"); sound.unit_size = 1.6; sound.max_distance = 22; sound.volume_db = -8; sound.pitch_scale = 1.9; sound.position = S; n.add_child(sound)
	var l := Label3D.new(); l.text = "ROSAMMAL  FISH FRY"; l.font = Style.font(false, 700); l.font_size = 64; l.pixel_size = 0.0036; l.position = Vector3(0, 2.86, 2.66); l.modulate = Color(0.98, 0.90, 0.70); l.outline_size = 8; l.outline_modulate = Color(0.45, 0.06, 0.03); l.visibility_range_end = 60; n.add_child(l)
	cook = Tales.who(n, main.player, Vector3(0.55, 0.08, -0.35), 0.0, "woman_sari", "stir", RED); cook.rig.hold("ladle"); cook.rig.until(75); bub = Bubble.on(cook, 1.95); Tales.use(n, Vector3(0.9, 0.1, 2.0), "Eat a hot fish · ₹40", _eat)
## A whole fish lying on its side, L long: body, tail, fins, cuts across the flank, a white eye.
static func _one(b: MeshBuilder, L: float, c: Color) -> void:
	var X := b.xf; var pr := [[-0.50, 0.03], [-0.36, 0.14], [-0.12, 0.21], [0.12, 0.18], [0.32, 0.08], [0.40, 0.045]]
	for i in pr.size() - 1:
		var p: Array = pr[i]; var q: Array = pr[i + 1]; for s in [-1.0, 1.0]:
			var a := Vector3(p[0] * L, 0.0, s * p[1] * L); var d := Vector3(q[0] * L, 0.0, s * q[1] * L); var u := Vector3(q[0] * L, q[1] * L * 0.42, 0); var t := Vector3(p[0] * L, p[1] * L * 0.42, 0)
			if s > 0: b.quad("gloss", a, d, u, t, c)
			else: b.quad("gloss", d, a, t, u, c)
	b.quad("gloss", Vector3(0.38, 0.012, 0.03) * L, Vector3(0.58, 0.012, 0.17) * L, Vector3(0.58, 0.012, -0.17) * L, Vector3(0.38, 0.012, -0.03) * L, c.darkened(0.35)); for i in 3: b.box("flat", Vector3(-0.16 + i * 0.14, 0.078 - 0.012 * i, 0.03) * L, Vector3(0.018, 0.012, 0.20 - 0.03 * i) * L, c.darkened(0.6), "t")
	b.lathe("flat", Vector3(-0.38, 0.045, 0.02) * L, [Vector2(0.03 * L, 0.0), Vector2(0.0, 0.015 * L)], 6, Color(0.95, 0.94, 0.88)); b.xf = X
func mine() -> bool: return main.missions.people.has("Rosammal") and is_instance_valid(main.missions.people["Rosammal"])
func _eat() -> void:
	if not main.life.pay(40, "Fried fish"): shout("No money? Then smell it and go!"); return
	GameState.count("hotfish"); main.player.play_act("eat", 3.6); main.life.eat(0.35, 20); shout("Blow on it first! ... I told you.")
func shout(t: String) -> void:
	bub.put(t, 3.2);  Voice.say(t, 103, true, 1.25, true); _say = randf_range(14, 26)
func tick() -> bool: return false
func _process(dt: float) -> void:
	if n == null: return
	var d: float = main.player.global_position.distance_to(_at); n.visible = d < 280 and main.life.room == null; var near := d < 40 and n.visible; fire.visible = near; if near != sound.playing: sound.playing = near
	if not near: return
	var R: Npc = main.missions.people["Rosammal"] if mine() else null; cook.visible = R == null
	if R:      # she is the cook herself
		if bub.get_parent() != R: bub.reparent(R, false); bub.position = Vector3(0, 1.95, 0)
		if not R.has_meta("work"): R.set_meta("work", "stir"); R._heading = _yaw + PI / 2; R.set_meta("yaw", _yaw + PI / 2); R.rig.hold("ladle")
	_t += dt; fire.light_energy = 1.5 + 0.35 * sin(_t * 11.0) + 0.25 * sin(_t * 17.3); _fish.position.y = 0.004 * sin(_t * 9.0); cook.set_process(d < 40); _say -= dt; if d < 13.0 and _say <= 0 and not main.missions.talking() and not main.life.asking(): shout(CRY[randi() % CRY.size()])
func begin(_s: Dictionary) -> void: pass
func step(_s: Dictionary, _dt: float) -> int: return 1
func stop() -> void: pass
