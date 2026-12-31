class_name GardenWedding extends Node3D
## The large wedding in a garden: a lawn, an aisle of petals between the chairs, a stage under a ring of flowers, light strings from pole to pole,
## a table for the gifts, and two long buffets. Eat like a guest, or jump onto the table and run: every bowl you kick flies.
const DISH := [Color(0.88, 0.62, 0.12), Color(0.62, 0.20, 0.06), Color(0.95, 0.92, 0.84), Color(0.22, 0.42, 0.10), Color(0.80, 0.36, 0.08), Color(0.93, 0.80, 0.50)]
const PETAL := [Color(0.95, 0.52, 0.04), Color(0.98, 0.78, 0.10), Color(0.86, 0.12, 0.26), Color(0.96, 0.88, 0.86), Color(0.92, 0.42, 0.56)]
const SHOUT := ["My biryani!", "Get DOWN from there!", "Aiyo, the payasam!", "Four hundred guests, and now this!", "Somebody hold that one!"]
const LAWN := "shader_type spatial; render_mode diffuse_burley; varying vec3 c; varying vec3 w; float h(vec2 p){ return fract(sin(dot(p,vec2(12.99,78.23)))*43758.5); } float n(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
void vertex(){ c=COLOR.rgb; w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; } void fragment(){ float d=length(VERTEX); float a=n(w.xz*0.55)*0.6+n(w.xz*2.3)*0.4; float b=n(w.xz*vec2(38.0,90.0))*0.6+n(w.zx*vec2(46.0,110.0))*0.4; b=mix(b,0.5,smoothstep(5.0,26.0,d)); vec3 g=c*(0.70+0.62*b)*(0.80+0.42*a); g=mix(g,vec3(0.21,0.19,0.075),smoothstep(0.62,0.95,a)*0.45); ALBEDO=g; ROUGHNESS=1.0; SPECULAR=0.05; }"
const PAY := 45                      # each bowl
var main: Node
var s: Fair.Site
var bowls: Array = []                # [node, where, broken]
var fly: Array = []                  # [node, speed, spin, time]
var debt := 0
var ran := 0
var _bulbs: Array[MeshInstance3D] = []
var _light: Array[OmniLight3D] = []
var _bub: Bubble
var _boss: Interior.Person
var _guests: Array = []
var _t := 0.0
var _quiet := 0.0
var _dark := false
static func place(F: Fair) -> void:
	if World.P == null or World.P.head.kind in ["ruins", "island"] or F.site("garden"): return
	var dice := F._r.state; F._r.seed = hash(World.P.id) + 60211; var at := Vector3.INF; for q in [[90.0, 900.0, 0.06], [80.0, 1900.0, 0.11], [80.0, 3000.0, 0.17]]: if at == Vector3.INF: at = F.free_land(17.0, q[0], q[1], q[2])
	F._r.state = dice; if at == Vector3.INF: return
	var st := Fair.Site.new(); st.kind = "garden"; st.r = 17.0; st.fair = F; st.name_ = "Garden wedding"; st.position = at; st.process_mode = Node.PROCESS_MODE_PAUSABLE; F.add_child(st); F.sites.append(st); F._level(st); var g := GardenWedding.new(); g.main = F.main; g.s = st; g.name = "garden"; st.add_child(g); g._build()
func _y(x: float, z: float) -> float: var q := Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z); return s.fair._y(s, q.x, q.z)
func _spot(p: Vector3, label: String, f: Callable) -> void: var q := Fair.Spot.new(); q.label = label; q.f = f; q.position = p; add_child(q)
func _man(p: Vector3, yaw: float, look: String, act := "", sit := 0.0, tint := {}) -> Interior.Person: var q := Basis(Vector3.UP, rotation.y) * p; var n: Interior.Person = s.fair._man(s, q.x, q.z, rotation.y + yaw, look, act, sit, tint); n.position.y = p.y; return n
func _build() -> void:
	var P := World.P; var r := RandomNumberGenerator.new(); r.seed = hash(P.id) + 77; var e := P.nearest(s.position, 10, 2); var to: Vector3 = (P.along(e[0], e[1])[0] - s.position) if e[0] >= 0 else Vector3.BACK; rotation.y = atan2(to.x, to.z)
	var b := MeshBuilder.new(); var body := StaticBody3D.new(); body.collision_layer = 16; body.collision_mask = 0; add_child(body)
	var lawn := MeshBuilder.new(); for i in range(-6, 6): for k in range(-6, 6):      # mown lawn in two greens, following the ground
		var a := Vector3(i * 2.4, 0, k * 2.4); var c := [a, a + Vector3(2.4, 0, 0), a + Vector3(2.4, 0, 2.4), a + Vector3(0, 0, 2.4)]; if c.any(func(v): return Vector2(v.x, v.z).length() > 17.5): continue
		for j in 4: c[j].y = _y(c[j].x, c[j].z) + 0.035
		lawn.quad("flat", c[3], c[2], c[1], c[0], Color(0.150, 0.245, 0.060) if posmod(i, 2) == 0 else Color(0.185, 0.300, 0.075))
	for i in 10: var z := 12.0 - i * 1.9; var z1 := z - 1.9; b.quad("cloth", Vector3(-0.8, _y(-0.8, z) + 0.055, z), Vector3(0.8, _y(0.8, z) + 0.055, z), Vector3(0.8, _y(0.8, z1) + 0.055, z1), Vector3(-0.8, _y(-0.8, z1) + 0.055, z1), Color(0.93, 0.90, 0.84))
	for i in 420:
		var x := r.randf_range(-1.1, 1.1); var z := r.randf_range(-6.8, 12.0); if absf(x) > 0.45 or r.randf() > 0.75: _petal(b, Vector3(x, _y(x, z) + 0.065, z), r)
	var sy := maxf(_y(-3, -9), _y(3, -9)) + 0.34; b.box("cloth", Vector3(0, sy - 0.30, -9.4), Vector3(7.4, 0.6, 4.2), Color(0.60, 0.07, 0.14), "fblrt"); b.box("cloth", Vector3(0, sy - 0.42, -7.0), Vector3(3.0, 0.3, 0.7), Color(0.52, 0.05, 0.11), "fblrt"); _solid(body, Vector3(0, sy - 0.30, -9.4), Vector3(7.4, 0.6, 4.2)); _solid(body, Vector3(0, sy - 0.42, -7.0), Vector3(3.0, 0.3, 0.7))
	for x in [-3.3, 3.3]: b.box("paint", Vector3(x, sy + 1.6, -11.2), Vector3(0.14, 3.2, 0.14), Color(0.90, 0.86, 0.78), "fblrt")
	for i in 16: b.box("cloth", Vector3(-3.1 + i * 0.413, sy + 1.55, -11.25 + 0.05 * (i % 2)), Vector3(0.42, 3.0, 0.03), Color(0.96, 0.88, 0.80) if i % 4 < 2 else Color(0.93, 0.72, 0.70), "fb")      # hanging cloth in folds
	for i in 260: var a := r.randf() * TAU; var R := 1.65 + r.randf_range(-0.14, 0.14); _bloom(b, Vector3(cos(a) * R, sy + 1.62 + sin(a) * R, -10.7 + r.randf_range(-0.10, 0.12)), r)      # the ring of flowers behind the couple
	for x in [-1.35, 1.35]: for z in [12.4, 5.6, -1.0]:
		var y := _y(x, z); b.lathe("paint", Vector3(x, y, z), [Vector2(0.20, 0), Vector2(0.10, 0.10), Vector2(0.09, 0.80), Vector2(0.22, 0.95), Vector2(0, 0.95)], 12, Color(0.94, 0.92, 0.88)); for i in 34: var d := Vector3(r.randfn(), r.randfn(), r.randfn()).normalized(); _bloom(b, Vector3(x, y + 1.12, z) + d * 0.25, r)
	for x in [-1.9, 1.9]: b.box("paint", Vector3(x, _y(x, 13.4) + 1.35, 13.4), Vector3(0.12, 2.7, 0.12), Color(0.92, 0.90, 0.84), "fblrt"); _solid(body, Vector3(x, _y(x, 13.4) + 1.35, 13.4), Vector3(0.14, 2.7, 0.14))
	var gy := maxf(_y(-1.9, 13.4), _y(1.9, 13.4)) + 2.65; for i in 200: var t := r.randf_range(-1.0, 1.0); _bloom(b, Vector3(t * 1.95, gy + 0.35 * (1.0 - t * t) + r.randf_range(-0.12, 0.12), 13.4 + r.randf_range(-0.12, 0.12)), r)
	for row in 5: for k in 6: var x := (1.9 + (k % 3) * 0.78) * (1.0 if k < 3 else -1.0); var z := -4.2 + row * 1.35; b.xf = Transform3D(Basis(Vector3.UP, PI), Vector3(x, _y(x, z), z)); s.fair._chair(b, Vector3.ZERO, Color(0.93, 0.91, 0.86)); b.xf = Transform3D()
	for x in [-13.0, 13.0]: _buffet(b, body, x, r)
	var gx := -4.4; var ty := _y(gx, 9.6); b.box("cloth", Vector3(gx, ty + 0.38, 9.6), Vector3(1.8, 0.76, 0.8), Color(0.62, 0.05, 0.18), "fblrt"); _solid(body, Vector3(gx, ty + 0.38, 9.6), Vector3(1.8, 0.76, 0.8)); for i in 9:
		var h := r.randf_range(0.12, 0.28); var p := Vector3(gx - 0.72 + (i % 5) * 0.36, ty + 0.76 + h / 2 + (0.0 if i < 5 else 0.24), 9.6 + (0.05 if i < 5 else -0.05)); var c: Color = [Color(0.80, 0.10, 0.14), Color(0.12, 0.36, 0.56), Color(0.90, 0.70, 0.16), Color(0.42, 0.14, 0.44), Color(0.10, 0.46, 0.32)][i % 5]; b.box("gloss", p, Vector3(0.30, h, 0.26), c, "fblrt"); b.box("gloss", p, Vector3(0.05, h + 0.01, 0.27), Color(0.95, 0.90, 0.72), "fblrt")
	var mesh := MeshInstance3D.new(); mesh.mesh = b.commit(); mesh.visibility_range_end = 170; add_child(mesh); _strings(r); var sm := ShaderMaterial.new(); sm.shader = Shader.new(); sm.shader.code = LAWN; var lm := MeshInstance3D.new(); lm.mesh = lawn.commit(); lm.material_override = sm; lm.visibility_range_end = 170; lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(lm)
	var gold := {"top": Color(0.95, 0.88, 0.70), "bottom": Color(0.96, 0.93, 0.84)}; var g := _man(Vector3(-0.42, sy, -9.9), 0.0, "man_veshti", "", 0.0, gold); var br := _man(Vector3(0.42, sy, -9.9), 0.0, "woman_sari", "", 0.0, {"top": Color(0.70, 0.05, 0.10), "bottom": Color(0.75, 0.06, 0.12), "accent": Color(0.90, 0.68, 0.20)}); g.player = null; br.player = null
	for i in 14: var row := i / 4; var k: int = [0, 2, 3, 5][i % 4]; var x := (1.9 + (k % 3) * 0.78) * (1.0 if k < 3 else -1.0); var z := -4.2 + row * 1.35; var n := _man(Vector3(x, _y(x, z), z), PI, "", ["clap", "", "talk", ""][i % 4], 1.0); n.player = null; _guests.append(n)
	for q in [[-11.2, 1.6, -PI / 2, "eat"], [-11.2, -2.4, -PI / 2, "talk"], [11.2, 2.6, PI / 2, "eat"], [3.4, 8.2, 2.0, "talk"], [4.3, 7.6, -1.1, "talk"], [2.4, 11.0, -2.4, "film"]]: _guests.append(_man(Vector3(q[0], _y(q[0], q[1]), q[1]), q[2], "", q[3]))
	_boss = _man(Vector3(-14.4, _y(-14.4, 0), 0.0), PI / 2, "man_formal", "akimbo", 0.0, {"top": Color(0.95, 0.94, 0.90), "bottom": Color(0.10, 0.10, 0.12)}); _bub = Bubble.on(_boss, 2.0)
	_spot(Vector3(0, _y(0, -6.2), -6.2), "Bless the couple, give a gift", main.feast.bless); _spot(Vector3(gx, ty, 8.6), "Put a gift on the table", main.feast.bless); for x in [-11.7, 11.7]: _spot(Vector3(x, _y(x, 0.2), 0.2), "Take a plate from the buffet · free", eat)
	var mus := AudioStreamPlayer3D.new(); mus.stream = Sfx.stream("procession"); mus.max_distance = 60; mus.unit_size = 6; mus.volume_db = -12; mus.position = Vector3(3.6, 2.0, -9.0); add_child(mus); mus.autoplay = true; mus.play.call_deferred()
	for ix in range(-18, 19): for iz in range(-18, 19): var q := s.position + Vector3(ix, 0, iz); var hx := roundi((q.x + P.R) / P.G); var hz := roundi((q.z + P.R) / P.G); if Vector2(ix, iz).length() < 17.5 and hx >= 0 and hz >= 0 and hx < P.N and hz < P.N: P.hard[hz * P.N + hx] = 16      # no weeds on the lawn
	var w := Basis(Vector3.UP, rotation.y) * Vector3(4.6, 0, 13.6); s.fair._sign(s, "GARDEN WEDDING · WELCOME", w.x, w.z, rotation.y, 2.8)
func _solid(body: StaticBody3D, c: Vector3, z: Vector3) -> void: var q := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = z; q.shape = x; q.position = c; body.add_child(q)
func _petal(b: MeshBuilder, p: Vector3, r: RandomNumberGenerator) -> void: var a := r.randf() * TAU; var d := Vector3(cos(a), 0, sin(a)) * 0.035; var w := Vector3(-d.z, 0, d.x) * 0.7; b.quad("flat", p - d - w, p - d + w, p + d + w, p + d - w, PETAL[r.randi() % 5])
func _bloom(b: MeshBuilder, p: Vector3, r: RandomNumberGenerator) -> void: var k := r.randf_range(0.7, 1.25); b.lathe("cloth", p - Vector3.UP * 0.05 * k, [Vector2(0, 0), Vector2(0.065 * k, 0.03 * k), Vector2(0.055 * k, 0.085 * k), Vector2(0, 0.10 * k)], 6, (PETAL[r.randi() % 5] as Color) if r.randf() < 0.84 else Color(0.14, 0.32, 0.08))
## Eleven metres of table in one level, white cloth to the ground, and a bench at the end that is just high enough.
func _buffet(b: MeshBuilder, body: StaticBody3D, x: float, r: RandomNumberGenerator) -> void:
	var y := -INF; for k in 7: y = maxf(y, _y(x, -5.4 + k * 1.8))
	var top := y + 0.78; b.box("cloth", Vector3(x, top - 0.02, 0), Vector3(1.0, 0.04, 11.0), Color(0.95, 0.94, 0.91), "fblrt"); b.box("cloth", Vector3(x, top - 0.60, 0), Vector3(0.96, 1.16, 10.96), Color(0.90, 0.88, 0.84), "fblr"); _solid(body, Vector3(x, top - 0.55, 0), Vector3(1.0, 1.10, 11.0)); b.box("cloth", Vector3(x, top + 0.002, 0), Vector3(0.34, 0.01, 11.0), Color(0.62, 0.05, 0.18), "fblrt")
	for sd in [-1.0, 1.0]: for i in 27: var z := -5.3 + i * 0.41; _bloom(b, Vector3(x + sd * 0.51, top - 0.10 - 0.09 * absf(sin(i * 0.52)), z), r)
	b.box("wood", Vector3(x, y + 0.36, 6.1), Vector3(0.9, 0.08, 0.8), Color(0.46, 0.30, 0.17), "fblrtd"); _solid(body, Vector3(x, y + 0.10, 6.1), Vector3(0.9, 0.60, 0.8))
	for i in 11: for sd in [-0.24, 0.24]: var c: Color = DISH[r.randi() % 6]; var m := MeshBuilder.new(); var R := r.randf_range(0.14, 0.19); m.lathe("metal", Vector3.ZERO, [Vector2(0, 0), Vector2(R * 0.55, 0), Vector2(R, 0.11), Vector2(R * 0.94, 0.11), Vector2(0, 0.10)], 12, Color(0.72, 0.60, 0.36) if i % 3 == 0 else Color(0.70, 0.71, 0.73)); m.lathe("flat", Vector3(0, 0.10, 0), [Vector2(R * 0.93, 0), Vector2(R * 0.6, 0.045), Vector2(0, 0.07)], 10, c); var q := MeshInstance3D.new(); q.mesh = m.commit(); q.position = Vector3(x + sd, top, -5.0 + i); q.visibility_range_end = 60; q.set_meta("c", c); add_child(q); bowls.append([q, q.position, false])
func _strings(r: RandomNumberGenerator) -> void:
	var at := []; var b := MeshBuilder.new(); var poles := [Vector3(-9, 0, 9), Vector3(9, 0, 9), Vector3(-9, 0, -7), Vector3(9, 0, -7), Vector3(0, 0, 15)]
	for i in poles.size(): poles[i].y = _y(poles[i].x, poles[i].z) + 4.3; if i < 4: b.box("paint", poles[i] - Vector3.UP * 2.15, Vector3(0.08, 4.3, 0.08), Color(0.30, 0.22, 0.14), "fblrt")
	for q in [[0, 1], [2, 3], [0, 3], [1, 2], [0, 2], [1, 3]]:
		var a: Vector3 = poles[q[0]]; var c: Vector3 = poles[q[1]]; var last := a; for i in range(1, 25): var t := i / 24.0; var p := a.lerp(c, t) - Vector3.UP * 0.9 * 4.0 * t * (1.0 - t); var d := (p - last).normalized(); var w := d.cross(Vector3.UP).normalized() * 0.008; b.quad("flat", last - w, last + w, p + w, p - w, Color(0.08, 0.08, 0.08)); at.append(p - Vector3.UP * 0.05); last = p
	var w_ := MeshInstance3D.new(); w_.mesh = b.commit(); w_.visibility_range_end = 120; add_child(w_); var m := MeshBuilder.new(); for p in at: m.box("bulb", p, Vector3(0.055, 0.075, 0.055), Color(1.0, 0.56, 0.20).darkened(0.15 * r.randf()), "fblrtd")
	var g := MeshInstance3D.new(); g.mesh = m.commit(); g.visibility_range_end = 170; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g); _bulbs.append(g); for p in [Vector3(-4, 3.4, 2), Vector3(4, 3.4, -5)]: var l := OmniLight3D.new(); l.position = p + Vector3.UP * _y(p.x, p.z); l.light_color = Color(1.0, 0.78, 0.48); l.light_energy = 2.6; l.omni_range = 16.0; l.visible = false; l.distance_fade_enabled = true; l.distance_fade_begin = 50; add_child(l); _light.append(l)
func eat() -> void:
	if debt > 0: main.life.ask("Caterer", "\"You! %d bowls. ₹%d, and I never saw you.\"" % [debt / PAY, debt], [["Pay ₹%d" % debt, pay], ["Later", main.life.close]]); return
	main.life._do("eat", 4.0, func(): main.life.eat(0.6); GameState.toast.emit("Buffet", "Biryani, paneer, three kinds of payasam. Nobody asks which side of the family you are."))
func pay() -> void:
	main.life.close(); if main.life.pay(debt, "Broken bowls"): debt = 0; for b in bowls: if b[2]: b[2] = false; b[0].position = b[1]; b[0].rotation = Vector3.ZERO; b[0].visible = true
func _kick(b: Array, v: Vector3) -> void:
	b[2] = true; ran += 1; debt += PAY; var q: MeshInstance3D = b[0]; var d := (global_basis.inverse() * v) * 0.7 + Vector3(randf_range(-1.6, 1.6), randf_range(2.6, 4.4), randf_range(-1.6, 1.6)); fly.append([q, d, Vector3(randf_range(-9, 9), 0, randf_range(-9, 9)), 0.0]); Sfx.at("hit", q.global_position, -6, randf_range(1.8, 2.6)); main.impact.hit(v, 0.25)
	var p := CPUParticles3D.new(); p.one_shot = true; p.emitting = true; p.amount = 16; p.lifetime = 0.9; p.explosiveness = 1.0; p.direction = Vector3.UP; p.spread = 60; p.initial_velocity_min = 1.4; p.initial_velocity_max = 3.6; p.gravity = Vector3(0, -9.8, 0); var m := BoxMesh.new(); m.size = Vector3.ONE * 0.035; var mt := StandardMaterial3D.new(); mt.albedo_color = q.get_meta("c"); m.material = mt; p.mesh = m; p.position = q.position + Vector3.UP * 0.12; add_child(p); get_tree().create_timer(1.4, false).timeout.connect(p.queue_free)
	if _t <= 0.0: _t = 2.6; _bub.put(SHOUT[randi() % SHOUT.size()], 2.6); for n in _guests: n.act = ["film", "clap", "wave", "akimbo"][randi() % 4]
	if ran % 10 == 0: GameState.toast.emit("Run on the buffet", "%d bowls down. The caterer keeps the bill." % ran); GameState.count("buffet")
func _process(dt: float) -> void:
	if not s.visible: return
	for f in fly.duplicate():
		f[3] += dt; var q: MeshInstance3D = f[0]; f[1].y -= 9.8 * dt; q.position += f[1] * dt; q.rotation += f[2] * dt; var y := _y(q.position.x, q.position.z) + 0.10; if q.position.y < y: q.position.y = y; q.rotation = Vector3(PI, randf() * TAU, 0); fly.erase(f)
	_t -= dt; var P: Player = main.player; var l := to_local(P.global_position); if absf(absf(l.x) - 13.0) < 1.0 and absf(l.z) < 5.9 and P.vehicle == null:
		for b in bowls: if not b[2] and P.velocity.length() > 1.5 and Vector2(l.x - b[1].x, l.z - b[1].z).length() < 0.42 and l.y > b[1].y - 0.12 and l.y < b[1].y + 0.5: _kick(b, P.velocity)
	_quiet += dt; if _quiet < 1.0: return
	_quiet = 0.0; var dark := World.night > 0.12 or DayNight.dark(); if dark != _dark or _light[0].visible != dark: _dark = dark; _bulbs[0].visible = dark; for q in _light: q.visible = dark
