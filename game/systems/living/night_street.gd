class_name NightStreet extends Node3D
## A food corner that wakes up when the sun goes down: three stalls with neon tubes, plastic chairs, steam, a radio, and coloured light on the wet ground. By day it sleeps under its shutters.
const OPEN := 0.75              # the sunset of the game is between one and two
const SHUT := 6.0
const STALLS := [
	{"n": "EGG PAROTTA", "x": -4.7, "c": Color(1.0, 0.10, 0.42), "d": Color(0.10, 0.75, 1.0), "eat": ["Egg parotta, chopped", 90, 0.45], "who": "Parotta master", "say": "Tak-tak, tak-tak! You hear that? That is your dinner.", "act": "stir"},
	{"n": "TAWA KEBAB", "x": 0.0, "c": Color(1.0, 0.42, 0.04), "d": Color(1.0, 0.12, 0.10), "eat": ["Kebab with onion rings", 140, 0.55], "who": "Kebab cook", "say": "From the fire to your plate in one minute. Lemon on top?", "act": "stir"},
	{"n": "COLD FALOODA", "x": 4.7, "c": Color(0.05, 1.0, 0.62), "d": Color(0.78, 0.22, 1.0), "eat": ["Rose falooda", 70, 0.22], "who": "Falooda maker", "say": "Ice, rose, noodles, milk. Midnight medicine.", "act": "pour"}]
const TALK := ["\"Ten years I come here. Never once by daylight.\"", "\"My shift ends at two. Then this, then sleep.\"", "\"They say an actor ate at that table. Which one? They say.\"", "\"Rain on the ground, neon on the rain. Who needs a cinema?\"", "\"Last bus is gone. So, one more plate.\""]
var main: Node
var s: Fair.Site
var folk: Array = []
var _night: Node3D              # all that is there only when it is open
var _glow: ShaderMaterial
var _radio: AudioStreamPlayer3D
var _r := RandomNumberGenerator.new()
var _t := 0.0
var _y0 := 0.0
var on := false
static func now() -> bool: return GameState.hour >= OPEN and GameState.hour < SHUT
static func place(F: Fair) -> void:
	if World.P == null or World.P.head.kind in ["ruins", "island"] or F.site("nightfood"): return
	var dice := F._r.state; F._r.seed = hash(World.P.id) + 6163; var at := Vector3.INF; for q in [[30.0, 320.0, 0.07], [30.0, 800.0, 0.10], [40.0, 1800.0, 0.15]]: if at == Vector3.INF: at = F.free_land(8.6, q[0], q[1], q[2])
	F._r.state = dice; if at == Vector3.INF: return
	var st := Fair.Site.new(); st.kind = "nightfood"; st.r = 8.6; st.fair = F; st.name_ = "Night food corner"; st.position = at; st.process_mode = Node.PROCESS_MODE_PAUSABLE; F.add_child(st); F.sites.append(st); F._level(st); var n := NightStreet.new(); n.main = F.main; n.s = st; n.name = "nightfood"; st.add_child(n); n._build()
func _g(x: float, z: float) -> float: var q := Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z); return s.fair._y(s, q.x, q.z)
func _mesh(b: MeshBuilder, par: Node3D, far: float, shadow := true) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = far; if not shadow: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	par.add_child(m); return m
func _tube(b: MeshBuilder, a: Vector3, c: Vector3, col: Color, w := 0.045) -> void: var d := c - a; b.xf = Transform3D(Basis(Vector3.BACK, atan2(d.y, d.x)), (a + c) / 2); b.box("bulb", Vector3.ZERO, Vector3(d.length() + w * 0.6, w, w), col, "fblrtd"); b.xf = Transform3D()
func _build() -> void:
	var P := World.P; _r.seed = hash(P.id) + 88; var e := P.nearest(s.position, 10, 2); var to: Vector3 = (P.along(e[0], e[1])[0] - s.position) if e[0] >= 0 else Vector3.BACK; rotation.y = atan2(to.x, to.z)
	for x in [-6.5, 0.0, 6.5]: for z in [-4.5, 0.0, 4.5]: _y0 = maxf(_y0, _g(x, z)) if _y0 != 0.0 else _g(x, z)
	var y := _y0 + 0.05; var b := MeshBuilder.new(); b.box("concrete", Vector3(0, y - 0.5, 0), Vector3(14.2, 1.0, 9.8), Color(0.30, 0.30, 0.31), "fblr"); var body := StaticBody3D.new(); body.collision_layer = 16; body.collision_mask = 0; add_child(body); _solid(body, Vector3(0, y - 0.5, 0), Vector3(14.2, 1.0, 9.8))
	for k in 2: b.box("concrete", Vector3(0, y - 0.18 - k * 0.17, 5.05 + k * 0.3), Vector3(14.2, 0.17, 0.32), Color(0.42, 0.41, 0.40), "fblrt")
	_solid(body, Vector3(0, y - 0.24, 5.3), Vector3(14.2, 0.06, 1.1), Basis(Vector3.RIGHT, 0.42)); _night = Node3D.new(); add_child(_night); var nb := MeshBuilder.new(); var lights := []
	for q in STALLS: _stall(b, nb, body, q, y, lights)
	_tables(b, body, y); _wires(b, nb, y); _mesh(b, self, 170); _mesh(nb, _night, 220, false); _floor(y, lights)
	for i in STALLS.size():
		var q: Dictionary = STALLS[i]; OwnPlaces.text(_night, q.n, Vector3(q.x, y + 3.07, -2.68), 2.7, 0.40, q.c.lightened(0.55)); var l := OmniLight3D.new(); l.light_color = q.c.lerp(Color(1, 0.8, 0.6), 0.55); l.light_energy = 4.5; l.omni_range = 8.0; l.position = Vector3(q.x, y + 2.45, -1.7); l.distance_fade_enabled = true; l.distance_fade_begin = 60; l.distance_fade_length = 20; _night.add_child(l)
		var c := _person(["man_lungi", "man_kurta", "woman_sari"][i], Vector3(q.x, y, -3.75), 0.0, q.act, q.who, {}); c.set_meta("cook", true); _steam(Vector3(q.x - 0.5, y + 1.05, -2.75), i < 2)
		_spot(Vector3(q.x, y + 0.3, -1.7), "%s · ₹%d" % [q.eat[0], q.eat[1]], order.bind(i))
	_spot(Vector3(-2.4, y + 0.3, 3.9), "Sit down with the others", sit_down); _radio = AudioStreamPlayer3D.new(); _radio.stream = Sfx.stream("song_beat"); _radio.unit_size = 3.0; _radio.max_distance = 45.0; _radio.volume_db = -14; _radio.position = Vector3(4.7, y + 1.4, -3.6); add_child(_radio); _radio.finished.connect(func(): if on: _radio.play())
	on = not now(); _switch()
func _spot(p: Vector3, label: String, f: Callable) -> void: var q := Fair.Spot.new(); q.label = label; q.f = f; q.position = p; _night.add_child(q)
func _solid(body: StaticBody3D, c: Vector3, size: Vector3, bs := Basis()) -> void: var q := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = size; q.shape = x; q.transform = Transform3D(bs, c); body.add_child(q)
func _person(look: String, at: Vector3, yaw: float, act: String, who: String, tint: Dictionary) -> Interior.Person:
	var q := Cast.person(self, main, look, global_transform * at, rotation.y + yaw, act, who, tint); q.position = at; q.yaw = yaw; folk.append(q); return q
## A stall: counter with a hot plate, back wall, tin roof, the dark board with its tubes, and a shutter for the day.
func _stall(b: MeshBuilder, nb: MeshBuilder, body: StaticBody3D, q: Dictionary, y: float, lights: Array) -> void:
	var x: float = q.x; var wall: Color = q.d.lerp(Color(0.35, 0.33, 0.34), 0.80); b.box("plaster", Vector3(x, y + 1.35, -4.72), Vector3(3.9, 2.7, 0.10), wall, "fblrt"); for k in [-1.92, 1.92]: b.box("plaster", Vector3(x + k, y + 1.35, -3.85), Vector3(0.08, 2.7, 1.75), wall.darkened(0.15), "fblrt")
	b.box("metal", Vector3(x, y + 0.45, -2.85), Vector3(3.5, 0.90, 0.75), Color(0.60, 0.61, 0.63), "fblr"); b.box("metal", Vector3(x, y + 0.92, -2.85), Vector3(3.6, 0.05, 0.85), Color(0.74, 0.75, 0.77), "fblrtd"); _solid(body, Vector3(x, y + 0.48, -2.85), Vector3(3.6, 0.96, 0.85)); _solid(body, Vector3(x, y + 1.35, -4.72), Vector3(3.9, 2.7, 0.12)); for k in [-1.92, 1.92]: _solid(body, Vector3(x + k, y + 1.35, -3.85), Vector3(0.1, 2.7, 1.75))
	for i in 5: b.box("cloth", Vector3(x - 1.4 + i * 0.70, y + 0.45, -2.465), Vector3(0.66, 0.70, 0.01), (q.c if i % 2 else q.d).lerp(Color(0.20, 0.18, 0.18), 0.55), "f")
	b.box("metal", Vector3(x, y + 2.75, -3.45), Vector3(4.2, 0.06, 2.8), Color(0.36, 0.38, 0.40), "fblrtd"); b.box("wood", Vector3(x, y + 3.05, -2.76), Vector3(3.5, 0.92, 0.10), Color(0.035, 0.03, 0.05), "fblrtd")
	var z := -2.68; var A := [Vector3(x - 1.66, y + 2.68, z), Vector3(x + 1.66, y + 2.68, z), Vector3(x + 1.66, y + 3.43, z), Vector3(x - 1.66, y + 3.43, z)]; for k in 4: _tube(nb, A[k], A[(k + 1) % 4], q.d * 0.55)
	_tube(nb, Vector3(x - 1.85, y + 2.62, -2.10), Vector3(x + 1.85, y + 2.62, -2.10), q.c * 0.60, 0.05); lights.append([x, -2.5, q.c, 1.5]); lights.append([x - 1.7, -2.5, q.d, 0.55]); lights.append([x + 1.7, -2.5, q.d, 0.55])
	# above the board a picture of tubes: a plate with steam, a flame, a glass
	var c := Vector3(x, y + 4.02, -2.74); match int(signf(x)):
		-1:
			for k in 9: var a := PI + PI * k / 9.0; var a1 := PI + PI * (k + 1) / 9.0; _tube(nb, c + Vector3(cos(a) * 0.55, sin(a) * 0.34, 0), c + Vector3(cos(a1) * 0.55, sin(a1) * 0.34, 0), q.c * 0.6)
			_tube(nb, c + Vector3(-0.66, 0, 0), c + Vector3(0.66, 0, 0), q.c * 0.6); for w in [-0.25, 0.0, 0.25]: for k in 4: _tube(nb, c + Vector3(w + 0.05 * sin(k * 1.6), 0.10 + k * 0.10, 0), c + Vector3(w + 0.05 * sin((k + 1) * 1.6), 0.20 + k * 0.10, 0), q.d * 0.55, 0.03)
		0:
			for f in [[0.42, q.c], [0.22, Color(1.0, 0.75, 0.08)]]: var F: float = f[0]; var L := [Vector3(-0.75, -0.75, 0), Vector3(-1.0, -0.1, 0), Vector3(-0.55, 0.55, 0), Vector3(-0.35, 0.1, 0), Vector3(0.05, 1.25, 0), Vector3(0.45, 0.35, 0), Vector3(0.65, 0.6, 0), Vector3(1.0, -0.1, 0), Vector3(0.75, -0.75, 0), Vector3(-0.75, -0.75, 0)]; for k in 9: _tube(nb, c + L[k] * F, c + L[k + 1] * F, (f[1] as Color) * 0.6)
		_:
			var L := [Vector3(-0.30, 0.42, 0), Vector3(-0.18, -0.34, 0), Vector3(0.18, -0.34, 0), Vector3(0.30, 0.42, 0), Vector3(-0.30, 0.42, 0)]; for k in 4: _tube(nb, c + L[k], c + L[k + 1], q.c * 0.6)
			_tube(nb, c + Vector3(-0.25, 0.12, 0), c + Vector3(0.25, 0.12, 0), q.d * 0.55); _tube(nb, c + Vector3(0.05, 0.30, 0), c + Vector3(0.28, 0.72, 0), Color(1, 0.85, 0.2) * 0.6, 0.03)
	for k in [-1.2, 1.2]: b.box("metal", Vector3(x + k, y + 3.75, -2.80), Vector3(0.04, 0.55, 0.04), Color(0.2, 0.2, 0.22), "fblr")
	# what stands on the counter
	if x < 4.0:
		b.lathe("metal", Vector3(x - 0.5, y + 0.95, -2.85), [Vector2(0, 0.0), Vector2(0.36, 0.0), Vector2(0.38, 0.05), Vector2(0.34, 0.05), Vector2(0, 0.035)], 20, Color(0.07, 0.07, 0.08)); for k in 14: var a := _r.randf() * TAU; var d := _r.randf() * 0.24; b.box("cloth", Vector3(x - 0.5 + cos(a) * d, y + 1.005, -2.85 + sin(a) * d), Vector3(0.09, 0.03, 0.07), (Color(0.82, 0.60, 0.26) if x < -1.0 else Color(0.50, 0.17, 0.08)).darkened(0.25 * _r.randf()), "fblrt")
		for k in 3: b.lathe("metal", Vector3(x + 0.35 + k * 0.32, y + 0.945, -2.80), [Vector2(0, 0), Vector2(0.10, 0), Vector2(0.13, 0.10), Vector2(0.12, 0.10), Vector2(0.11, 0.07), Vector2(0, 0.075)], 14, Color(0.70, 0.71, 0.73)); b.lathe("cloth", Vector3(x + 0.35 + k * 0.32, y + 1.01, -2.80), [Vector2(0.11, 0), Vector2(0, 0.045)], 12, [Color(0.75, 0.22, 0.10), Color(0.90, 0.88, 0.80), Color(0.20, 0.45, 0.12)][k])
	else:
		for k in 6: b.lathe("glass", Vector3(x - 1.2 + k * 0.34, y + 0.945, -2.78), [Vector2(0.045, 0), Vector2(0.065, 0.24), Vector2(0.06, 0.24), Vector2(0.04, 0.01)], 12, Color(0.9, 0.95, 1.0, 0.4)); b.lathe("cloth", Vector3(x - 1.2 + k * 0.34, y + 0.955, -2.78), [Vector2(0.040, 0), Vector2(0.056, 0.18), Vector2(0.03, 0.22), Vector2(0, 0.235)], 11, [Color(0.95, 0.45, 0.60), Color(0.96, 0.88, 0.72), Color(0.86, 0.22, 0.40)][k % 3])
	b.box("cloth", Vector3(x + 1.45, y + 1.10, -2.9), Vector3(0.34, 0.28, 0.24), Color(0.12, 0.12, 0.14), "fblrt")
	var sh := MeshBuilder.new(); for k in 11: sh.box("metal", Vector3(x, y + 1.02 + k * 0.155, -2.42), Vector3(3.76, 0.165, 0.05 if k % 2 else 0.035), Color(0.40, 0.43, 0.45), "fblrt")
	var m := _mesh(sh, self, 120); m.name = "shutter%d" % int(x * 10 + 100); m.add_to_group("night_shutter")
## Tables with a cloth of plastic, chairs on both sides, plates, and whoever eats there.
func _tables(b: MeshBuilder, body: StaticBody3D, y: float) -> void:
	var L := ["man_shirt", "woman_churidar", "man_kurta", "man_worker", "woman_sari", "man_lungi"].filter(func(k): return Npc.LOOKS.has(k)); var want := 5 if int(Settings.v.npcs) < 10 else (8 if int(Settings.v.npcs) < 20 else 11); var n := 0; var T := [Vector3(-4.6, y, 0.6), Vector3(-0.2, y, 0.9), Vector3(4.4, y, 0.5), Vector3(-5.0, y, 3.4), Vector3(1.6, y, 3.5), Vector3(5.2, y, 3.3)]
	for i in T.size():
		var c: Vector3 = T[i]; b.box("cloth", c + Vector3(0, 0.72, 0), Vector3(0.95, 0.035, 0.75), [Color(0.55, 0.06, 0.08), Color(0.06, 0.22, 0.50), Color(0.70, 0.46, 0.05)][i % 3], "fblrtd"); for u in [-0.40, 0.40]: for w in [-0.30, 0.30]: b.box("metal", c + Vector3(u, 0.35, w), Vector3(0.035, 0.72, 0.035), Color(0.60, 0.61, 0.62), "fblr")
		_solid(body, c + Vector3(0, 0.38, 0), Vector3(0.95, 0.76, 0.75))
		for sd in [-1.0, 1.0]:
			b.xf = Transform3D(Basis(Vector3.UP, sd * PI / 2 + PI), c + Vector3(sd * 0.82, 0, 0)); s.fair._chair(b, Vector3.ZERO, [Color(0.72, 0.08, 0.07), Color(0.88, 0.88, 0.86), Color(0.08, 0.28, 0.62)][(i + int(sd > 0)) % 3]); b.xf = Transform3D()
			if n < want: n += 1; var q := _person(L[(i * 2 + int(sd > 0)) % L.size()], c + Vector3(sd * 0.80, 0, 0), -sd * PI / 2, "eat" if n % 3 else "talk", "guest %d of %s" % [n, World.P.id], {}); q.sit = 1.0
			b.lathe("metal", c + Vector3(sd * 0.27, 0.74, 0.04), [Vector2(0, 0), Vector2(0.11, 0.0), Vector2(0.13, 0.018), Vector2(0.12, 0.018), Vector2(0, 0.008)], 14, Color(0.74, 0.75, 0.77)); b.lathe("cloth", c + Vector3(sd * 0.27, 0.75, 0.04), [Vector2(0.075, 0), Vector2(0.04, 0.03), Vector2(0, 0.035)], 9, Color(0.72, 0.42, 0.14))
		b.lathe("metal", c + Vector3(0.0, 0.74, -0.22), [Vector2(0.035, 0), Vector2(0.04, 0.11), Vector2(0.034, 0.11), Vector2(0.03, 0.01)], 10, Color(0.74, 0.75, 0.77))
func _wires(b: MeshBuilder, nb: MeshBuilder, y: float) -> void:
	for x in [-6.9, 6.9]: b.box("metal", Vector3(x, y + 1.95, 4.6), Vector3(0.07, 3.9, 0.07), Color(0.16, 0.17, 0.19), "fblrt")
	for w in [[Vector3(-6.9, y + 3.8, 4.6), Vector3(6.9, y + 3.8, 4.6)], [Vector3(-6.9, y + 3.8, 4.6), Vector3(-1.9, y + 3.5, -2.8)], [Vector3(6.9, y + 3.8, 4.6), Vector3(1.9, y + 3.5, -2.8)]]:
		var last := Vector3.INF
		for k in 15:
			var t := k / 14.0; var p: Vector3 = w[0].lerp(w[1], t) - Vector3.UP * 0.55 * 4.0 * t * (1.0 - t); nb.box("bulb", p - Vector3.UP * 0.06, Vector3(0.055, 0.075, 0.055), [Color(1.0, 0.62, 0.16), Color(1.0, 0.16, 0.30), Color(0.12, 0.70, 1.0)][k % 3] * 0.6, "fblrtd"); if last != Vector3.INF: b.quad("metal", last, p, p + Vector3.UP * 0.014, last + Vector3.UP * 0.014, Color(0.05, 0.05, 0.05)); b.quad("metal", p, last, last + Vector3.UP * 0.014, p + Vector3.UP * 0.014, Color(0.05, 0.05, 0.05))
			last = p
## Wet ground: dark and smooth, and the tubes lie on it as long torn streaks. Painted light, no mirror is calculated.
const WET := "shader_type spatial; render_mode cull_back; uniform vec4 lamp[9]; uniform vec4 tint[9]; uniform float open = 1.0; uniform sampler2D noise : repeat_enable, filter_linear_mipmap; varying vec3 v;
void vertex(){ v=VERTEX; }
void fragment(){ float n=texture(noise,v.xz*0.21).r; float f=texture(noise,v.xz*vec2(0.9,2.6)+vec2(TIME*0.010,0.0)).r; float wet=smoothstep(0.40,0.60,n); vec3 g=vec3(0.0); vec3 c=(INV_VIEW_MATRIX*vec4(0.0,0.0,0.0,1.0)).xyz; vec3 lc=(inverse(MODEL_MATRIX)*vec4(c,1.0)).xyz;
 for(int i=0;i<9;i++){ vec2 a=lamp[i].xy; vec2 d=normalize(lc.xz-a+vec2(0.0001)); vec2 q=v.xz-a; float along=dot(q,d); float side=abs(dot(q,vec2(d.y,-d.x)))+(f-0.5)*0.55; float s=smoothstep(lamp[i].z*(0.7+0.10*along),0.0,side)*smoothstep(-0.4,0.9,along)*smoothstep(8.5,1.0,along); g+=tint[i].rgb*s*lamp[i].w; }
 ALBEDO=mix(vec3(0.16,0.155,0.15),vec3(0.050,0.052,0.060),wet)*(0.8+0.4*f); ROUGHNESS=mix(0.80,0.16,wet); SPECULAR=0.5; EMISSION=g*open*mix(0.10,0.62,wet)*(0.45+0.9*f); }"
func _floor(y: float, lights: Array) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for k in [[-1, 1], [-1, -1], [1, -1], [-1, 1], [1, -1], [1, 1]]: st.set_normal(Vector3.UP); st.add_vertex(Vector3(k[0] * 7.1, y + 0.004, k[1] * 4.9))
	var L := []; var T := []; for i in 9: L.append(Vector4(lights[i][0], lights[i][1], lights[i][3], 1.0)); var c: Color = lights[i][2]; T.append(Vector4(c.r, c.g, c.b, 1.0))
	var n := FastNoiseLite.new(); n.frequency = 0.012; var t := NoiseTexture2D.new(); t.width = 256; t.height = 256; t.seamless = true; t.generate_mipmaps = true; t.noise = n; _glow = ShaderMaterial.new(); var sh := Shader.new(); sh.code = WET; _glow.shader = sh; _glow.set_shader_parameter("lamp", L); _glow.set_shader_parameter("tint", T); _glow.set_shader_parameter("noise", t)
	var m := MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = _glow; m.visibility_range_end = 160; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
func _steam(p: Vector3, hot: bool) -> void:
	if not hot: return
	var q := CPUParticles3D.new(); q.amount = 12; q.lifetime = 2.4; q.direction = Vector3.UP; q.spread = 14; q.initial_velocity_min = 0.35; q.initial_velocity_max = 0.7; q.gravity = Vector3(0.05, 0.12, 0); q.scale_amount_min = 0.5; q.scale_amount_max = 1.5; q.position = p; q.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; q.emission_sphere_radius = 0.18; var g := Gradient.new(); g.set_color(0, Color(0.85, 0.85, 0.88, 0.22)); g.set_color(1, Color(0.85, 0.85, 0.88, 0.0)); q.color_ramp = g
	var m := QuadMesh.new(); m.size = Vector2(0.5, 0.5); var t := StandardMaterial3D.new(); t.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; t.billboard_keep_scale = true; t.vertex_color_use_as_albedo = true; t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; t.albedo_texture = ColourCrowd._soft(); m.material = t; q.mesh = m; q.visibility_range_end = 45; _night.add_child(q)
func _switch() -> void:
	on = not on; _night.visible = on; _glow.set_shader_parameter("open", 1.0 if on else 0.0); s.folk = folk.duplicate() if on else []      # the site lets them rest when nobody is near
	for q in folk: q.visible = on; q.set_process(on); q.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	for m in get_children(): if m.is_in_group("night_shutter"): m.visible = not on
	for q in _night.get_children(): if q is Fair.Spot: q.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	if on: _radio.play()
	else: _radio.stop()
func _process(dt: float) -> void: _t -= dt; if _t <= 0.0: _t = 1.0; if on != now(): _switch()

# --- eating ---------------------------------------------------------------------------------------------------------------
func order(i: int) -> void:
	if not on: return
	var q: Dictionary = STALLS[i]; main.life.ask(q.who, "\"%s\"" % q.say, [["%s, ₹%d" % [q.eat[0], q.eat[1]], buy.bind(i)], ["Not hungry", main.life.close]])
func buy(i: int) -> void:
	var q: Dictionary = STALLS[i]; main.life.close(); if not main.life.pay(int(q.eat[1]), q.eat[0]): return
	main.life._do("eat", 3.5, func(): main.life.eat(float(q.eat[2]), 10.0); GameState.count("night_food"); GameState.toast.emit(q.eat[0], ["Hot, sharp, and gone in a minute.", "The lemon runs down to the elbow.", "Pink, cold and far too sweet. Perfect."][i]), Vector3.INF, INF, "Standing, with a steel plate")
func sit_down() -> void:
	if not on: return
	var w: String = TALK[_r.randi() % TALK.size()]; main.life._do("look", 4.0, func(): GameState.energy = minf(1.0, GameState.energy + 0.06); main.life.ask("Somebody at the table", w, [["True", main.life.close]]), Vector3.INF, INF, "You pull up a red chair")
