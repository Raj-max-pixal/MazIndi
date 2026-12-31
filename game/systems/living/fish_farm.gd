class_name FishFarm extends Node3D
## A fish farm behind a red tiled house: a pond with banks of earth, carps under the water, a floating garden on bamboo, a paddle wheel that brings air into the water,
## ducks, a frog on a lotus leaf, paddy, haystack and banana plants. Feed the fish every day, keep the wheel running, and after some days take the net.
const HX := 5.6                 # half the pond
const HZ := 3.6
const CZ := -0.8                # its middle
const TOP := 0.62               # height of the banks
const WATER := 0.47
const READY := 4                # days of food until the net is worth it
const FARMER := "Kasi, fish farmer"
const FISH := "shader_type spatial; render_mode cull_disabled; uniform vec2 half_; uniform vec2 food; uniform float gather = 0.0; uniform float grown = 1.0; varying vec3 col;
void vertex(){ vec4 k=INSTANCE_CUSTOM; float a=TIME*(0.10+0.22*k.w)*(k.x>0.5?1.0:-1.0)+k.y*6.2831; float w=0.35+0.6*k.z; vec2 e=half_*w; vec2 p=vec2(cos(a),sin(a*(k.w>0.6?2.0:1.0)+k.x*3.0))*e; vec2 d=vec2(-sin(a)*e.x,cos(a*(k.w>0.6?2.0:1.0)+k.x*3.0)*e.y*(k.w>0.6?2.0:1.0))*(k.x>0.5?1.0:-1.0);
 float b=TIME*(1.6+k.w)+k.y*6.2831; vec2 q=food+vec2(cos(b),sin(b*1.3))*(0.15+0.75*k.z); vec2 qd=vec2(-sin(b),1.3*cos(b*1.3)); p=mix(p,q,gather); d=normalize(mix(normalize(d+vec2(0.0001)),normalize(qd),gather)); float s=(0.55+0.75*k.z)*grown; vec3 v=VERTEX*s; v.x+=sin(TIME*(6.0+8.0*gather)+k.y*20.0+VERTEX.z*9.0)*0.05*s*(0.35-VERTEX.z*2.0);
 vec3 f=vec3(d.x,0.0,d.y); vec3 r=vec3(f.z,0.0,-f.x); float y=mix(0.10+0.24*k.x,0.40+0.05*sin(b*2.0),gather); VERTEX=r*v.x+vec3(0.0,v.y+y,0.0)+f*v.z+vec3(p.x,0.0,p.y); NORMAL=r*NORMAL.x+vec3(0.0,NORMAL.y,0.0)+f*NORMAL.z; col=COLOR.rgb*(k.w>0.82?vec3(1.6,0.62,0.30):vec3(1.0)); }
void fragment(){ ALBEDO=col; ROUGHNESS=0.35; SPECULAR=0.6; }"
const WAVES := "shader_type spatial; render_mode cull_disabled, depth_draw_never; uniform sampler2D n1 : hint_normal, repeat_enable, filter_linear_mipmap; global uniform float night; uniform float churn = 1.0; uniform vec2 wheel; varying vec3 w;
void vertex(){ w=VERTEX; }
void fragment(){ vec3 a=texture(n1,w.xz*0.22+TIME*vec2(0.020,0.013)).xyz+texture(n1,w.xz*0.47-TIME*vec2(0.017,0.026)).xyz-1.0; float d=distance(w.xz,wheel); float r=churn*smoothstep(3.4,0.3,d); float ring=sin(d*11.0-TIME*7.0)*r*0.35; NORMAL_MAP=vec3(a.xy*0.5+0.25+vec2(ring*0.25),1.0); NORMAL_MAP_DEPTH=0.28; float fr=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.0); float foam=smoothstep(1.5,0.4,d+a.x*0.5)*churn; ALBEDO=mix(vec3(0.020,0.115,0.090),vec3(0.80,0.86,0.86),foam*0.7); ROUGHNESS=0.12; SPECULAR=0.32; ALPHA=clamp(0.30+0.55*fr+foam*0.4,0.0,0.95); }"
var main: Node
var s: Fair.Site
var wheel: Node3D
var person: Interior.Person
var ducks: Array = []            # [node, goal, wait]
var _fish: MultiMeshInstance3D
var _fm: ShaderMaterial
var _wm: ShaderMaterial
var _spray: CPUParticles3D
var _frog: Node3D
var _food := 0.0
var _hop := 9.0
var _r := RandomNumberGenerator.new()
static func book() -> Dictionary: return GameState.more.get_or_add("fishfarm", {}).get_or_add(World.P.id, {"fed": 0, "day": -1, "air": true, "own": false, "earned": 0})
## Placed after everything else, and the dice stay as they were. Only outside the dense quarters is there room.
static func place(F: Fair) -> void:
	if World.P == null or World.P.head.kind in ["ruins", "island"] or F.site("fishfarm"): return
	var dice := F._r.state; F._r.seed = hash(World.P.id) + 4711; var at := Vector3.INF; for q in [[60.0, 700.0, 0.10], [60.0, 1500.0, 0.16], [60.0, 2600.0, 0.24]]: if at == Vector3.INF: at = F.free_land(12.5, q[0], q[1], q[2])
	F._r.state = dice; if at == Vector3.INF: return
	var st := Fair.Site.new(); st.kind = "fishfarm"; st.r = 12.5; st.fair = F; st.name_ = "Fish farm"; st.position = at; st.process_mode = Node.PROCESS_MODE_PAUSABLE; F.add_child(st); F.sites.append(st); F._level(st); var f := FishFarm.new(); f.main = F.main; f.s = st; f.name = "fishfarm"; st.add_child(f); f._build()
func _y(x: float, z: float) -> float: var q := Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z); return s.fair._y(s, q.x, q.z)
func _spot(p: Vector3, label: String, f: Callable) -> Fair.Spot: var q := Fair.Spot.new(); q.label = label; q.f = f; q.position = p; add_child(q); return q
func _solid(body: StaticBody3D, c: Vector3, size: Vector3, b := Basis()) -> void: var q := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = size; q.shape = x; q.transform = Transform3D(b, c); body.add_child(q)
func _build() -> void:
	var P := World.P; _r.seed = hash(P.id) + 12; var e := P.nearest(s.position, 10, 2); var to: Vector3 = (P.along(e[0], e[1])[0] - s.position) if e[0] >= 0 else Vector3.BACK; rotation.y = atan2(to.x, to.z)
	var b := MeshBuilder.new(); var body := StaticBody3D.new(); body.collision_layer = 16; body.collision_mask = 0; add_child(body); var g := 0.0; for q in [[0, 0], [-6, -4], [6, -4], [-6, 3], [6, 3]]: g = maxf(g, _y(q[0], q[1]))
	var o := g
	_banks(b, body, o); _house(b, body); _field(b); _plants(b)
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 150; add_child(m); _water(o); _fishes(o); _raft(o); _wheel_(o, body); _ducks(o)
	person = Cast.person(self, main, "man_lungi", global_transform * Vector3(-1.4, o + TOP + 0.01, CZ + HZ + 0.55), rotation.y + PI, "fill", FARMER, {"top": Color(0.42, 0.56, 0.72), "bottom": Color(0.93, 0.93, 0.90)}); person.position = Vector3(-1.4, o + TOP + 0.01, CZ + HZ + 0.55); person.yaw = PI; s.folk.append(person)
	_spot(Vector3(-1.4, o + TOP + 0.3, CZ + HZ + 0.9), "Talk to the fish farmer", talk); _spot(Vector3(1.4, o + TOP + 0.3, CZ + HZ + 0.6), "Feed the fish", feed); _spot(Vector3(4.6, o + TOP + 0.3, CZ + HZ + 0.6), "Paddle wheel on or off", air); _spot(Vector3(-4.6, o + TOP + 0.3, CZ + HZ + 0.6), "Feet into the water", rest)
	s.fair._sign(s, "FISH FARM", (Basis(Vector3.UP, rotation.y) * Vector3(7.6, 0, 8.6)).x, (Basis(Vector3.UP, rotation.y) * Vector3(7.6, 0, 8.6)).z, rotation.y, 2.3); _set_air()
	for x in range(-7, 8): for z in range(-6, 5): var q := s.position + Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z + CZ); var ix := roundi((q.x + P.R) / P.G); var iz := roundi((q.z + P.R) / P.G); if ix >= 0 and iz >= 0 and ix < P.N and iz < P.N: P.hard[iz * P.N + ix] = 16
## Four banks of red earth, flat on top, sloping to both sides, with steps at the front.
func _banks(b: MeshBuilder, body: StaticBody3D, o: float) -> void:
	var E := Color(0.36, 0.215, 0.125); var D := Color(0.22, 0.14, 0.08); var rim := [[-HX, -HZ], [HX, -HZ], [HX, HZ], [-HX, HZ]]
	b.quad("flat", Vector3(-HX, o + 0.03, CZ + HZ), Vector3(HX, o + 0.03, CZ + HZ), Vector3(HX, o + 0.03, CZ - HZ), Vector3(-HX, o + 0.03, CZ - HZ), Color(0.16, 0.20, 0.11))
	for i in 4:
		var p := Vector3(rim[i][0], 0, rim[i][1]); var q := Vector3(rim[(i + 1) % 4][0], 0, rim[(i + 1) % 4][1]); var n := 12
		for k in n:
			var P := []; for t in [float(k) / n, float(k + 1) / n]:
				var c := p.lerp(q, t); for w in [[-0.45, 0.02], [0.05, TOP - 0.03], [1.05, TOP], [2.05, -0.25]]: var out := Vector3(signf(c.x) * float(absf(c.x) > HX - 0.01), 0, signf(c.z) * float(absf(c.z) > HZ - 0.01)); var j := 0.05 * sin(c.x * 3.1 + c.z * 2.3) * float(w[0] > 0.0); P.append(Vector3(c.x, o + w[1] + j * 0.6, c.z + CZ) + out * (w[0] + j))
			for l in 3: var col := D if l == 0 else (E if l == 1 else E.darkened(0.14)); col = col.darkened(0.10 * _r.randf()); b.quad("flat", P[l], P[l + 1], P[l + 5], P[l + 4], col); b.quad("flat", P[l + 4], P[l + 5], P[l + 1], P[l], col)
	for q in [[Vector3(0, 0, CZ + HZ + 0.55), Vector3(HX * 2 + 2.2, TOP, 1.0)], [Vector3(0, 0, CZ - HZ - 0.55), Vector3(HX * 2 + 2.2, TOP, 1.0)], [Vector3(HX + 0.55, 0, CZ), Vector3(1.0, TOP, HZ * 2 + 2.0)], [Vector3(-HX - 0.55, 0, CZ), Vector3(1.0, TOP, HZ * 2 + 2.0)]]: _solid(body, q[0] + Vector3(0, o + TOP / 2, 0), q[1])
	for k in 3: b.box("concrete", Vector3(0, o + TOP * (k + 1) / 4.0 - 0.13, CZ + HZ + 2.22 - k * 0.34), Vector3(2.6, 0.4, 0.36), Color(0.60, 0.56, 0.50), "fblrt")
	_solid(body, Vector3(0, o + TOP * 0.42, CZ + HZ + 1.62), Vector3(2.6, 0.06, 1.5), Basis(Vector3.RIGHT, atan2(TOP + 0.05, 1.45)))      # one ramp under the steps
func _water(o: float) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for k in [[-1, 1], [1, 1], [1, -1], [-1, 1], [1, -1], [-1, -1]]: st.set_normal(Vector3.UP); st.set_tangent(Plane(1, 0, 0, 1)); st.set_uv(Vector2(k[0], k[1])); st.add_vertex(Vector3(k[0] * (HX + 0.02), o + WATER, CZ + k[1] * (HZ + 0.02)))
	var n := FastNoiseLite.new(); n.frequency = 0.02; var t := NoiseTexture2D.new(); t.width = 256; t.height = 256; t.seamless = true; t.as_normal_map = true; t.bump_strength = 6.0; t.generate_mipmaps = true; t.noise = n; _wm = ShaderMaterial.new(); var sh := Shader.new(); sh.code = WAVES; _wm.shader = sh; _wm.set_shader_parameter("n1", t); _wm.set_shader_parameter("wheel", Vector2(3.5, CZ - 1.4))
	var m := MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = _wm; m.visibility_range_end = 150; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
func _fishes(o: float) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var R := [[-0.24, 0.012, 0.030], [-0.14, 0.026, 0.050], [0.0, 0.042, 0.075], [0.12, 0.040, 0.068], [0.20, 0.024, 0.040], [0.25, 0.004, 0.008]]; var V := []
	for r in R: for a in 8: var g := TAU * a / 8; V.append([Vector3(cos(g) * r[1], sin(g) * r[2], r[0]), Vector3(cos(g), sin(g) * 0.6, 0), Color(0.16, 0.20, 0.17).lerp(Color(0.74, 0.74, 0.66), clampf(0.5 - sin(g) * 0.6, 0, 1))])
	for r in R.size() - 1: for a in 8: for i in [r * 8 + a, (r + 1) * 8 + a, r * 8 + (a + 1) % 8, r * 8 + (a + 1) % 8, (r + 1) * 8 + a, (r + 1) * 8 + (a + 1) % 8]: st.set_normal(V[i][1].normalized()); st.set_color(V[i][2]); st.add_vertex(V[i][0])
	for f in [[Vector3(0, 0, -0.22), Vector3(0, 0.085, -0.36), Vector3(0, -0.085, -0.36)], [Vector3(0, 0.06, 0.08), Vector3(0, 0.125, -0.03), Vector3(0, 0.05, -0.10)], [Vector3(0, -0.05, 0.02), Vector3(0, -0.105, -0.05), Vector3(0, -0.035, -0.10)]]: for p in f: st.set_normal(Vector3.RIGHT); st.set_color(Color(0.66, 0.25, 0.18)); st.add_vertex(p)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = st.commit(); mm.instance_count = 46; for i in 46: mm.set_instance_transform(i, Transform3D()); mm.set_instance_custom_data(i, Color(_r.randf(), _r.randf(), _r.randf(), _r.randf()))
	_fm = ShaderMaterial.new(); var sh := Shader.new(); sh.code = FISH; _fm.shader = sh; _fm.set_shader_parameter("half_", Vector2(HX - 0.6, HZ - 0.6)); _fm.set_shader_parameter("food", Vector2(1.4, HZ - 0.9)); _fish = MultiMeshInstance3D.new(); _fish.multimesh = mm; _fish.material_override = _fm; _fish.position = Vector3(0, o, CZ); _fish.custom_aabb = AABB(Vector3(-HX, 0, -HZ), Vector3(HX * 2, 1, HZ * 2)); _fish.visibility_range_end = 45; _fish.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_fish); _size()
func _size() -> void: _fm.set_shader_parameter("grown", lerpf(0.65, 1.15, clampf(float(book().fed) / READY, 0.0, 1.0)))
static func leaf(b: MeshBuilder, at: Vector3, dir: Vector3, up: float, w: float, c: Color, droop := 0.5) -> void:      # a blade that rises and hangs over, seen from both sides
	var side := Vector3(-dir.z, 0, dir.x) * w; var L := []; for k in 4: var t := k / 3.0; L.append([at + dir * t + Vector3.UP * (up * t - droop * up * t * t * 1.6), side * [0.55, 1.0, 0.75, 0.06][k]])
	for k in 3: b.quad("flat", L[k][0] - L[k][1], L[k][0] + L[k][1], L[k + 1][0] + L[k + 1][1], L[k + 1][0] - L[k + 1][1], c.lightened(0.06 * k)); b.quad("flat", L[k + 1][0] - L[k + 1][1], L[k + 1][0] + L[k + 1][1], L[k][0] + L[k][1], L[k][0] - L[k][1], c.darkened(0.08))
func _raft(o: float) -> void:
	var b := MeshBuilder.new(); var c := Vector3(-3.2, o + WATER + 0.03, CZ - 1.5); var Y := Color(0.72, 0.62, 0.34)
	for z in [-1.1, 1.1]: b.box("wood", c + Vector3(0, 0, z), Vector3(3.5, 0.11, 0.11), Y, "fblrtd")
	for i in 5: b.box("wood", c + Vector3(-1.6 + i * 0.8, 0.02, 0), Vector3(0.09, 0.09, 2.4), Y.darkened(0.12), "fblrtd")
	b.box("flat", c + Vector3(0, 0.03, 0), Vector3(3.2, 0.03, 2.1), Color(0.16, 0.12, 0.07), "t")
	for i in 19: for j in 11: var p := c + Vector3(-1.5 + i * 0.166 + _r.randf_range(-0.03, 0.03), 0.05, -0.95 + j * 0.19); var red := i % 7 in [2, 3]; for k in 4: var a := _r.randf() * TAU; leaf(b, p, Vector3(cos(a), 0, sin(a)) * 0.13, 0.22, 0.045, Color(0.50, 0.05, 0.13) if red else Color(0.20, 0.50, 0.08).darkened(0.2 * _r.randf()), 0.45)
	for i in 60: var p := c + Vector3(_r.randf_range(-1.55, 1.55), 0, [-1.0, 1.0][i % 2] * _r.randf_range(0.6, 1.05)); b.box("cloth", p - Vector3(0, 0.12, 0), Vector3(0.008, 0.2, 0.008), Color(0.86, 0.84, 0.76), "fblr")      # roots
	for q in [Vector3(1.2, 0, 1.5), Vector3(2.0, 0, 1.0), Vector3(0.2, 0, 2.3), Vector3(-4.6, 0, 1.9), Vector3(-3.7, 0, 2.6), Vector3(4.8, 0, 2.2)]:      # lotus leaves, one with a flower
		var y := o + WATER + 0.018; var R := _r.randf_range(0.34, 0.52); var g := Color(0.16, 0.42, 0.10); var a0 := _r.randf() * TAU; for k in 15: var a := a0 + TAU * k / 16.0; var a1 := a0 + TAU * (k + 1) / 16.0; b.quad("flat", Vector3(q.x, y, q.z + CZ), Vector3(q.x + cos(a1) * R, y + 0.022, q.z + CZ + sin(a1) * R), Vector3(q.x + cos(a) * R, y + 0.022, q.z + CZ + sin(a) * R), Vector3(q.x, y, q.z + CZ), g.lightened(0.10 * (k % 2)))
		if q.x in [2.0, -4.6]: for k in 14: var a := TAU * k / 7.0 + (0.4 if k > 6 else 0.0); leaf(b, Vector3(q.x + 0.3, y + 0.02, q.z + CZ), Vector3(cos(a), 0, sin(a)) * (0.16 if k < 7 else 0.09), 0.17 if k < 7 else 0.22, 0.045, Color(0.92, 0.42, 0.62), 0.1)
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 60; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	b = MeshBuilder.new(); var G := Color(0.24, 0.46, 0.08); b.lathe("gloss", Vector3(0, 0.0, 0), [Vector2(0, 0), Vector2(0.050, 0.008), Vector2(0.058, 0.035), Vector2(0.035, 0.062), Vector2(0, 0.068)], 10, G); b.lathe("gloss", Vector3(0, 0.025, 0.048), [Vector2(0, 0), Vector2(0.036, 0.008), Vector2(0.036, 0.024), Vector2(0, 0.040)], 9, G.lightened(0.08))
	for x in [-1.0, 1.0]: b.lathe("gloss", Vector3(x * 0.022, 0.055, 0.056), [Vector2(0, 0), Vector2(0.012, 0.010), Vector2(0, 0.020)], 7, Color(0.03, 0.03, 0.02)); b.box("gloss", Vector3(x * 0.058, 0.018, -0.022), Vector3(0.026, 0.028, 0.075), G.darkened(0.15), "fblrt"); b.box("gloss", Vector3(x * 0.050, 0.014, 0.055), Vector3(0.014, 0.026, 0.040), G, "fblrt")
	_frog = Node3D.new(); m = MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 25; _frog.add_child(m); _frog.position = Vector3(1.2, o + WATER + 0.035, CZ + 1.5); _frog.rotation.y = 0.5; add_child(_frog)
func _wheel_(o: float, body: StaticBody3D) -> void:
	var b := MeshBuilder.new(); var c := Vector3(3.5, o + WATER, CZ - 1.4); for x in [-0.55, 0.55]: b.box("gloss", c + Vector3(x, 0.02, 0), Vector3(0.28, 0.18, 1.7), Color(0.05, 0.22, 0.62), "fblrtd")
	b.box("gloss", c + Vector3(0, 0.26, 0), Vector3(0.36, 0.28, 0.46), Color(0.72, 0.06, 0.06), "fblrtd"); b.box("metal", c + Vector3(0, 0.12, 0), Vector3(1.3, 0.04, 0.08), Color(0.6, 0.62, 0.64), "fblrtd"); var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 90; add_child(m); _solid(body, c, Vector3(1.6, 0.9, 1.8))
	wheel = Node3D.new(); wheel.position = c + Vector3(0, 0.26, 0); add_child(wheel); b = MeshBuilder.new(); b.box("metal", Vector3.ZERO, Vector3(2.5, 0.035, 0.035), Color(0.6, 0.62, 0.64), "fbtd")
	for x in [-1.05, -0.85, 0.85, 1.05]: for k in 6: b.xf = Transform3D(Basis(Vector3.RIGHT, TAU * k / 6.0 + x), Vector3(x, 0, 0)); b.box("gloss", Vector3(0, 0.17, 0), Vector3(0.04, 0.34, 0.03), Color(0.93, 0.94, 0.95), "fblr"); b.box("gloss", Vector3(0, 0.29, 0.02), Vector3(0.16, 0.13, 0.02), Color(0.93, 0.94, 0.95), "fblrtd")
	m = MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 90; wheel.add_child(m)
	_spray = CPUParticles3D.new(); _spray.amount = 90; _spray.lifetime = 0.75; _spray.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; _spray.emission_box_extents = Vector3(1.05, 0.02, 0.18); _spray.position = c + Vector3(0, 0.06, 0.15); _spray.direction = Vector3(0, 1.0, 0.75); _spray.spread = 26; _spray.initial_velocity_min = 1.4; _spray.initial_velocity_max = 3.2; _spray.gravity = Vector3(0, -9.0, 0); var q := QuadMesh.new(); q.size = Vector2(0.075, 0.075); var t := StandardMaterial3D.new(); t.albedo_color = Color(0.92, 0.96, 0.97, 0.55); t.albedo_texture = ColourCrowd._soft(); t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; t.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; t.roughness = 0.2; q.material = t; _spray.mesh = q; _spray.visibility_range_end = 60; add_child(_spray)
static func duck(white: bool, drake: bool) -> Node3D:
	var n := Node3D.new(); var b := MeshBuilder.new(); var c := Color(0.93, 0.93, 0.90) if white else Color(0.44, 0.31, 0.20); var h := c if white or not drake else Color(0.03, 0.26, 0.13); var egg := func(p: Vector3, s: Vector3, bas: Basis, col: Color) -> void: b.xf = Transform3D(bas * Basis.from_scale(s), p); b.lathe("cloth", Vector3(0, -1, 0), [Vector2(0, 0), Vector2(0.5, 0.13), Vector2(0.87, 0.5), Vector2(1, 1), Vector2(0.87, 1.5), Vector2(0.5, 1.87), Vector2(0, 2)], 12, col)
	egg.call(Vector3(0, 0.075, -0.02), Vector3(0.095, 0.17, 0.085), Basis(Vector3.RIGHT, PI / 2 - 0.12), c); egg.call(Vector3(0, 0.12, -0.20), Vector3(0.035, 0.075, 0.022), Basis(Vector3.RIGHT, -0.9), c.darkened(0.25)); egg.call(Vector3(0, 0.17, 0.13), Vector3(0.036, 0.095, 0.036), Basis(Vector3.RIGHT, 0.22), h); egg.call(Vector3(0, 0.262, 0.165), Vector3(0.042, 0.052, 0.042), Basis(Vector3.RIGHT, PI / 2), h)
	for x in [-1.0, 1.0]: egg.call(Vector3(x * 0.082, 0.098, -0.04), Vector3(0.022, 0.13, 0.058), Basis(Vector3.RIGHT, PI / 2 - 0.18), c.darkened(0.14)); b.xf = Transform3D(); b.box("gloss", Vector3(x * 0.037, 0.272, 0.185), Vector3(0.008, 0.012, 0.012), Color(0.02, 0.02, 0.02), "fblrt")
	b.xf = Transform3D(); b.box("gloss", Vector3(0, 0.250, 0.235), Vector3(0.036, 0.014, 0.072), Color(0.90, 0.56, 0.08), "fblrtd"); if drake and not white: b.lathe("cloth", Vector3(0, 0.185, 0.137), [Vector2(0.040, 0), Vector2(0.040, 0.014)], 10, Color(0.92, 0.92, 0.88))
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 55; n.add_child(m); return n
func _ducks(o: float) -> void: for i in 5: var d := duck(i == 1 or i == 4, i % 2 == 0); d.position = _free_water(o); d.rotation.y = _r.randf() * TAU; add_child(d); ducks.append([d, d.position, _r.randf() * 5.0])
func _free_water(o: float) -> Vector3:
	for i in 20:
		var p := Vector3(_r.randf_range(-HX + 0.5, HX - 0.5), o + WATER - 0.025, CZ + _r.randf_range(-HZ + 0.5, HZ - 0.5)); if not _blocked(p): return p
	return Vector3(0, o + WATER - 0.025, CZ)
func _blocked(p: Vector3) -> bool: return absf(p.x + 3.2) < 2.1 and absf(p.z - CZ + 1.5) < 1.5 or absf(p.x - 3.5) < 1.6 and absf(p.z - CZ + 1.4) < 1.5
## A small house: red below, white above, green shutters, a tiled roof and a second one over the door.
func _house(b: MeshBuilder, body: StaticBody3D) -> void:
	var y := maxf(maxf(_y(-3.2, -9.6), _y(3.2, -9.6)), maxf(_y(-3.2, -7.0), _y(3.2, -7.0))); var c := Vector3(0.6, y, -8.6); var R := Color(0.60, 0.22, 0.12); var W := Color(0.90, 0.87, 0.80)
	b.box("concrete", c + Vector3(0, 0.0, 0.15), Vector3(6.6, 0.5, 3.5), Color(0.46, 0.10, 0.12), "fblrt"); b.box("plaster", c + Vector3(0, 0.75, 0), Vector3(6.0, 1.0, 2.8), Color(0.74, 0.30, 0.24), "fblr"); b.box("plaster", c + Vector3(0, 1.95, 0), Vector3(6.0, 1.45, 2.8), W, "fblr"); _solid(body, c + Vector3(0, 1.4, 0), Vector3(6.0, 2.9, 2.8))
	b.box("wood", c + Vector3(0, 1.25, 1.41), Vector3(1.0, 2.0, 0.05), Color(0.34, 0.16, 0.10), "fblrt"); for x in [-0.25, 0.25]: b.box("wood", c + Vector3(x, 1.25, 1.44), Vector3(0.36, 1.7, 0.02), Color(0.40, 0.20, 0.12), "fblrt")
	for x in [-1.9, 1.9]: b.box("flat", c + Vector3(x, 1.5, 1.405), Vector3(0.8, 0.95, 0.03), Color(0.03, 0.04, 0.05), "f"); for q in [-0.60, 0.60]: b.box("wood", c + Vector3(x + q, 1.5, 1.45), Vector3(0.40, 1.0, 0.04), Color(0.05, 0.34, 0.24), "fblrt"); for k in 6: b.box("wood", c + Vector3(x + q, 1.10 + k * 0.16, 1.475), Vector3(0.32, 0.03, 0.02), Color(0.04, 0.26, 0.18), "ft")
	for x in [-2.95, -0.62, 0.62, 2.95]: b.box("plaster", c + Vector3(x, 1.45, 1.43), Vector3(0.18, 2.4, 0.10), W, "fblr")
	for q in [[2.70, 3.62, 0.0, 1.85, 6.8], [2.70, 3.62, 0.0, -1.85, 6.8], [2.05, 2.52, 1.35, 2.35, 6.4]]:      # [low, high, z of the high edge, z of the low edge, how long]
		var run: float = q[3] - q[2]; var ang := atan2(q[1] - q[0], absf(run)) * signf(run); var L := Vector2(run, q[1] - q[0]).length(); b.xf = Transform3D(Basis(Vector3.RIGHT, ang), c + Vector3(0, (q[0] + q[1]) / 2, (q[2] + q[3]) / 2)); b.box("brick", Vector3.ZERO, Vector3(q[4], 0.06, L), R.darkened(0.12), "fblrtd"); var rows := int(L / 0.26)
		for i in rows: for k in int(q[4] / 0.26): b.box("brick", Vector3(-q[4] / 2 + 0.13 + k * 0.26, 0.05, (-L / 2 + 0.13 + i * 0.26) * signf(run)), Vector3(0.20, 0.035, 0.24), R.darkened(0.24 * _r.randf()), "fblrt")
	b.xf = Transform3D(); b.box("brick", c + Vector3(0, 3.66, 0), Vector3(6.8, 0.12, 0.22), R.darkened(0.2), "fblrt"); for s1 in [-1.0, 1.0]: b.quad("plaster", c + Vector3(s1 * 3.0, 2.66, 1.4), c + Vector3(s1 * 3.0, 2.66, -1.4), c + Vector3(s1 * 3.0, 3.58, 0.0), c + Vector3(s1 * 3.0, 3.58, 0.0), W); b.quad("plaster", c + Vector3(s1 * 3.0, 2.66, -1.4), c + Vector3(s1 * 3.0, 2.66, 1.4), c + Vector3(s1 * 3.0, 3.58, 0.0), c + Vector3(s1 * 3.0, 3.58, 0.0), W)
## Ripe paddy on the left in front, a haystack behind it.
func _field(b: MeshBuilder) -> void:
	for i in 13: for j in 22:
		var x := -9.8 + j * 0.29; var z := 5.2 + i * 0.32; if Vector2(x, z).length() > 11.8: continue
		var p := Vector3(x + _r.randf_range(-0.08, 0.08), _y(x, z), z + _r.randf_range(-0.08, 0.08)); for k in 6: var a := _r.randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); leaf(b, p, d * _r.randf_range(0.16, 0.30), _r.randf_range(0.62, 0.82), 0.017, Color(0.62, 0.52, 0.13) if k < 4 else Color(0.40, 0.50, 0.14), 0.42)
		b.box("cloth", p + Vector3(0.12, 0.62, 0.05), Vector3(0.035, 0.12, 0.035), Color(0.84, 0.62, 0.16), "fblrt"); b.box("cloth", p + Vector3(-0.10, 0.58, -0.08), Vector3(0.035, 0.12, 0.035), Color(0.80, 0.58, 0.14), "fblrt")
	var h := Vector3(-8.6, _y(-8.6, -5.6), -5.6); b.lathe("cloth", h, [Vector2(1.25, -0.2), Vector2(1.42, 0.5), Vector2(1.35, 1.2), Vector2(0.95, 2.1), Vector2(0.35, 2.9), Vector2(0.0, 3.1)], 18, Color(0.58, 0.44, 0.17)); for i in 160: var a := _r.randf() * TAU; var t := _r.randf(); var R := lerpf(1.40, 0.45, t * t); var p := h + Vector3(cos(a) * R, 0.2 + 2.6 * t, sin(a) * R); b.box("cloth", p, Vector3(0.02, 0.38, 0.02), Color(0.70, 0.56, 0.24).darkened(0.35 * _r.randf()), "fblr")
func _plants(b: MeshBuilder) -> void:
	for q in [Vector3(8.7, 0, 0.6), Vector3(9.3, 0, 2.6), Vector3(8.4, 0, 4.4), Vector3(9.6, 0, -1.4)]: banana(b, Vector3(q.x, _y(q.x, q.z), q.z), _r)
	for i in 26: var a := _r.randf_range(-HX, HX); var z := CZ - HZ - 2.2 + _r.randf_range(-0.2, 0.2); var p := Vector3(a, _y(a, z), z); for k in 7: var g := _r.randf() * TAU; leaf(b, p, Vector3(cos(g), 0, sin(g)) * 0.16, 0.36, 0.012, Color(0.26, 0.44, 0.10), 0.35)
## A banana plant: a smooth stem of leaf sheaths, wide leaves torn at the edge, a bunch with its red flower.
static func banana(b: MeshBuilder, at: Vector3, r: RandomNumberGenerator) -> void:
	var h := r.randf_range(2.0, 2.7); b.lathe("cloth", at, [Vector2(0.17, -0.2), Vector2(0.14, 0.4), Vector2(0.105, h * 0.7), Vector2(0.07, h)], 11, Color(0.30, 0.38, 0.14)); for i in 5: b.box("cloth", at + Vector3(0.11 * cos(i * 1.3), h * 0.3 + 0.25 * i, 0.11 * sin(i * 1.3)), Vector3(0.05, 0.5, 0.05), Color(0.44, 0.32, 0.16), "fblr")
	for i in 9:
		var a := i * 2.4 + r.randf() * 0.4; var d := Vector3(cos(a), 0, sin(a)); var L := r.randf_range(1.3, 1.9); var up := r.randf_range(0.9, 1.5); var side := Vector3(-d.z, 0, d.x); var c := Color(0.20, 0.44, 0.08).lightened(0.10 * r.randf()); var K := []
		for k in 9: var t := k / 8.0; K.append(at + Vector3.UP * (h - 0.05 + up * t - up * 1.55 * t * t) + d * L * t)
		for k in 8: for e in [-1.0, 1.0]: var w0 := 0.30 * sin(PI * clampf((k + 0.6) / 8.6, 0, 1)); var w1 := 0.30 * sin(PI * clampf((k + 1.4) / 8.6, 0, 1)); var A: Vector3 = K[k]; var B: Vector3 = K[k + 1]; var A1: Vector3 = A + side * e * w0 - Vector3.UP * w0 * 0.35; var B1: Vector3 = A.lerp(B, 0.86) + side * e * w1 - Vector3.UP * w1 * 0.35; b.quad("flat", A, B, B1, A1, c.darkened(0.06 * (k % 2))); b.quad("flat", A1, B1, B, A, c.darkened(0.12))
	if r.randf() < 0.7:
		var o := at + Vector3(0.26, h - 0.10, 0.08); b.box("cloth", o + Vector3(-0.08, -0.02, 0), Vector3(0.24, 0.05, 0.05), Color(0.40, 0.48, 0.18), "fblrt"); for j in 5: for i in 9: var a := TAU * i / 9 + j; b.box("cloth", o + Vector3(cos(a) * (0.13 - 0.012 * j), -0.12 - j * 0.13, sin(a) * (0.13 - 0.012 * j)), Vector3(0.036, 0.15, 0.036), Color(0.46, 0.58, 0.14) if j > 1 else Color(0.72, 0.66, 0.14), "fblrtd")
		b.lathe("cloth", o + Vector3(0, -1.12, 0), [Vector2(0, 0), Vector2(0.055, 0.08), Vector2(0.06, 0.16), Vector2(0.012, 0.26), Vector2(0.012, 0.42)], 9, Color(0.40, 0.07, 0.14))

# --- what you can do ------------------------------------------------------------------------------------------------------
func talk() -> void:
	var B := book(); var L: Life = main.life; var o := [["What have you got here?", _explain]]
	if int(B.fed) >= READY: o.append(["Take the net", net])
	if not B.own: o.append(["Buy half of the farm, ₹12,000", _buy])
	if Goods.count("feed") == 0: o.append(["A bag of fish food, ₹40", func(): L.close(); if L.pay(40, "Fish food"): Goods.give("feed"); GameState.toast.emit("Fish food", "Now to the edge of the water.")])
	o.append(["See you", L.close]); L.ask(FARMER, "They are big! Bring the net." if int(B.fed) >= READY else ("Feed them every day, and leave the wheel on at night. %s" % ("%d more days, then the net." % (READY - int(B.fed)))), o)
func _explain() -> void: main.life.ask(FARMER, "The plants float and drink the dirt out of the water. The wheel gives air when the night is warm. Ducks eat the snails, and the mud from the bottom makes my bananas sweet. Nothing is waste here.", [["Clever", main.life.close]])
func _buy() -> void: main.life.close(); if main.life.pay(12000, "Half a fish farm"): book().own = true; GameState.count("fishfarm"); GameState.toast.emit("Half of it is yours", "From now on you get the full price for each net.")
func feed() -> void:
	var B := book(); if Goods.count("feed") == 0: GameState.toast.emit("Nothing to give", "The farmer has bags for ₹40."); return
	main.life._do("fill", 1.8, func():
		Goods.take("feed"); _food = 9.0; Sfx.at("splash", global_position, -12, 1.4); GameState.count("feed_fish")
		if int(B.day) == GameState.day: GameState.toast.emit("They eat again", "Once a day is enough, but nobody complains."); return
		B.day = GameState.day; B.fed = mini(READY, int(B.fed) + (1 if B.air else 0)); _size(); var pay_ := 0 if B.own else 60; GameState.coins += pay_
		GameState.toast.emit("The water boils with fish" if B.air else "They hardly eat", ("Day %d of %d.%s" % [int(B.fed), READY, "" if B.own else "   The farmer gives you ₹60."]) if B.air else "No air in the water. Switch the wheel on."), Vector3.INF, INF, "One hand, wide over the water")
func air() -> void: var B := book(); B.air = not B.air; _set_air(); Sfx.play("click", -6, 0.8); GameState.toast.emit("Wheel on" if B.air else "Wheel off", "White water, and the fish go deep and happy." if B.air else "The fish come up for air. Not for long, please.")
func _set_air() -> void: var on: bool = book().air; _spray.emitting = on; _wm.set_shader_parameter("churn", 1.0 if on else 0.0)
func net() -> void:
	main.life.close(); var B := book(); if int(B.fed) < READY: return
	main.life._do("haul", 4.0, func(): var n := 1500 if B.own else 600; B.fed = 0; B.day = GameState.day; B.earned = int(B.earned) + n; _size(); GameState.coins += n; Goods.give("fishes", 2); Sfx.play("complete", -5); GameState.count("net"); GameState.toast.emit("A full net", "The lorry pays ₹%d, and two cleaned fish go home with you." % n), Vector3.INF, INF, "Slowly, both together")
func rest() -> void: main.life._do("look", 5.0, func(): GameState.energy = minf(1.0, GameState.energy + 0.12); main.living.heal(6.0); GameState.toast.emit("Cool water", "The small ones nibble at your toes. It tickles."), Vector3.INF, INF, "Feet in the water, nothing else")
func _process(dt: float) -> void:
	var d := global_position.distance_to(main.player.global_position); if d > 70.0 or not is_visible_in_tree(): return
	if book().air: wheel.rotation.x += dt * 7.0
	_food = maxf(0.0, _food - dt); var g: float = _fm.get_shader_parameter("gather") if _fm.get_shader_parameter("gather") != null else 0.0; _fm.set_shader_parameter("gather", move_toward(g, 1.0 if _food > 0.0 else 0.0, dt * 0.7))
	for q in ducks:
		var n: Node3D = q[0]; q[2] -= dt; if q[2] > 0.0: n.position.y = q[1].y + 0.006 * sin(Time.get_ticks_msec() * 0.002 + n.position.x * 3.0); continue
		var w: Vector3 = (q[1] - n.position) * Vector3(1, 0, 1); if w.length() < 0.12: q[1] = _free_water(q[1].y - WATER + 0.025); q[2] = _r.randf_range(1.0, 6.0); continue
		n.rotation.y = lerp_angle(n.rotation.y, atan2(w.x, w.z), 1.0 - exp(-2.5 * dt)); var f := Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)) * 0.32 * dt; if _blocked(n.position + f): q[1] = _free_water(q[1].y - WATER + 0.025); q[2] = 0.4; n.rotation.y += 0.7
		else: n.position += f
	_hop -= dt; if _hop < 0.0 and d < 25.0:      # the frog jumps to the next leaf and back
		_hop = _r.randf_range(7, 16); var to := Vector3(2.0, _frog.position.y, CZ + 1.0) if _frog.position.x < 1.6 else Vector3(1.2, _frog.position.y, CZ + 1.5); var a := _frog.position; _frog.rotation.y = atan2(to.x - a.x, to.z - a.z); var t := create_tween(); t.tween_method(func(k: float): _frog.position = a.lerp(to, k) + Vector3.UP * 0.30 * 4.0 * k * (1.0 - k), 0.0, 1.0, 0.45)
