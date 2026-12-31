class_name Grove extends Node3D
## Paddy fields under water with earth banks to walk on, and a banana grove beside them. Plant a row for a wage, buy a bunch straight from the plant.
const TUFT := "shader_type spatial; render_mode cull_disabled, diffuse_burley; global uniform float wind; varying vec3 c;
void vertex(){ vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; float g=sin(TIME*(1.1+wind)+w.x*0.35+w.z*0.21)*0.6+sin(TIME*2.7+w.x*1.1)*0.25; VERTEX.x+=g*VERTEX.y*VERTEX.y*(0.16+0.5*wind); c=COLOR.rgb*(0.86+0.20*fract(sin(dot(floor(w.xz*3.0),vec2(12.9,78.2)))*437.5))*(1.0+0.12*g); NORMAL=vec3(0.0,1.0,0.0); }
void fragment(){ ALBEDO=c; ROUGHNESS=0.8; SPECULAR=0.15; BACKLIGHT=c*0.35; }"
const PAY := 60
const ROWS := 6                  # rows a day
var main: Node
var s: Fair.Site
var _mm: MultiMesh
static func book() -> Dictionary: var g: Dictionary = GameState.more.get_or_add("grove", {}).get_or_add(World.P.id, {"day": -1, "rows": 0, "all": 0}); return g
static func place(F: Fair) -> void:
	if World.P == null or World.P.head.kind in ["ruins", "island"] or F.site("grove"): return
	var dice := F._r.state; F._r.seed = hash(World.P.id) + 9173; var at := Vector3.INF; for q in [[60.0, 800.0, 0.10], [60.0, 1700.0, 0.16], [60.0, 2800.0, 0.22]]: if at == Vector3.INF: at = F.free_land(16.0, q[0], q[1], q[2])
	F._r.state = dice; if at == Vector3.INF: return
	var st := Fair.Site.new(); st.kind = "grove"; st.r = 16.0; st.fair = F; st.name_ = "Paddy and banana grove"; st.position = at; st.process_mode = Node.PROCESS_MODE_PAUSABLE; F.add_child(st); F.sites.append(st); F._level(st); var g := Grove.new(); g.main = F.main; g.s = st; g.name = "grove"; st.add_child(g); g._build()
func _y(x: float, z: float) -> float: var q := Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z); return s.fair._y(s, q.x, q.z)
func _spot(p: Vector3, label: String, f: Callable) -> void: var q := Fair.Spot.new(); q.label = label; q.f = f; q.position = p; add_child(q)
func _build() -> void:
	var P := World.P; var r := RandomNumberGenerator.new(); r.seed = hash(P.id) + 31; var e := P.nearest(s.position, 10, 2); var to: Vector3 = (P.along(e[0], e[1])[0] - s.position) if e[0] >= 0 else Vector3.BACK; rotation.y = atan2(to.x, to.z)
	var b := MeshBuilder.new(); var body := StaticBody3D.new(); body.collision_layer = 16; body.collision_mask = 0; add_child(body); var E := Color(0.34, 0.21, 0.12); var g := -INF; for q in [[-12, -8], [-12, 8], [-2, -8], [-2, 8], [-7, 0]]: g = maxf(g, _y(q[0], q[1]))
	var o := g + 0.05      # the water stands level in the fields
	b.quad("gloss", Vector3(-12.6, o, 9.6), Vector3(-1.4, o, 9.6), Vector3(-1.4, o, -9.6), Vector3(-12.6, o, -9.6), Color(0.13, 0.13, 0.085))
	for q in [[-7.0, 9.7, 11.6, 0.9], [-7.0, 0.0, 11.0, 0.8], [-7.0, -9.7, 11.6, 0.9], [-12.7, 0.0, 0.9, 20.2], [-1.3, 0.0, 1.0, 20.2]]:      # the banks, a little uneven, good to walk on
		var n := int(maxf(q[2], q[3]) / 1.4); for i in n: var t := (i + 0.5) / n - 0.5; var long: bool = q[2] > q[3]; var c := Vector3(q[0] + (t * q[2] if long else 0.0), o + 0.04 + 0.03 * sin(i * 1.7), q[1] + (0.0 if long else t * q[3])); b.box("flat", c, Vector3(q[2] / n + 0.02 if long else q[2], 0.40, q[3] if long else q[3] / n + 0.02), E.darkened(0.14 * r.randf()), "fblrt")
		var sh := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(q[2], 0.42, q[3]); sh.shape = bx; sh.position = Vector3(q[0], o + 0.04, q[1]); body.add_child(sh)
	var m := MeshBuilder.new(); for k in 7: var a := k * 2.4; var d := Vector3(cos(a), 0, sin(a)); var w := Vector3(-d.z, 0, d.x) * 0.014; var c := Color(0.24, 0.50, 0.08).lightened(0.05 * (k % 3)); var p1 := d * 0.09 + Vector3.UP * 0.34; var p2 := d * 0.24 + Vector3.UP * (0.50 + 0.03 * (k % 3)); m.quad("flat", -w * 0.6, w * 0.6, p1 + w, p1 - w, c.darkened(0.25)); m.quad("flat", p1 - w, p1 + w, p2 + w * 0.1, p2 - w * 0.1, c)
	var pts := []; var x := -12.0
	while x < -1.9:
		for j in 61: var z := -9.0 + j * 0.30; if absf(z) > 0.65: pts.append(Vector3(x + r.randf_range(-0.05, 0.05), o - 0.03, z + r.randf_range(-0.05, 0.05)))
		x += 0.30
	var sm := ShaderMaterial.new(); sm.shader = Shader.new(); sm.shader.code = TUFT; _mm = MultiMesh.new(); _mm.transform_format = MultiMesh.TRANSFORM_3D; _mm.mesh = m.commit(); _mm.instance_count = pts.size(); for i in pts.size(): _mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.8, 1.2)), pts[i]))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = _mm; mi.material_override = sm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = 95; add_child(mi)
	for v in 2:      # two kinds of banana plant, each many times
		var bb := MeshBuilder.new(); FishFarm.banana(bb, Vector3.ZERO, r); var mb := MultiMesh.new(); mb.transform_format = MultiMesh.TRANSFORM_3D; mb.mesh = bb.commit(); var L := []
		for i in 5: for j in 7: if (i + j) % 2 == v and not (j == 3 and i < 4): var q := Vector3(2.2 + i * 2.5 + r.randf_range(-0.3, 0.3), 0, -9.0 + j * 3.0 + r.randf_range(-0.3, 0.3)); if Vector2(q.x, q.z).length() < 15.2: q.y = _y(q.x, q.z); L.append(q)
		mb.instance_count = L.size(); for i in L.size():
			mb.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.92, 1.22)), L[i])); var sh := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = 0.16; cy.height = 2.4; sh.shape = cy; sh.position = L[i] + Vector3.UP * 1.2; body.add_child(sh)
		var bi := MultiMeshInstance3D.new(); bi.multimesh = mb; bi.visibility_range_end = 150; add_child(bi)
	for i in 70: var q := Vector3(r.randf_range(1.0, 13.0), 0, r.randf_range(-10, 10)); q.y = _y(q.x, q.z) + 0.02; FishFarm.leaf(b, q, Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * r.randf_range(0.4, 0.9), 0.05, 0.13, Color(0.38, 0.27, 0.11).lightened(0.08 * r.randf()), 0.3)      # dry leaves on the ground
	var sc := Vector3(-7.4, o, -4.6); b.box("wood", sc + Vector3.UP * 0.9, Vector3(0.06, 1.9, 0.06), Color(0.42, 0.30, 0.18), "fblrt"); b.box("wood", sc + Vector3.UP * 1.35, Vector3(1.3, 0.05, 0.05), Color(0.42, 0.30, 0.18), "fblrtd"); b.box("cloth", sc + Vector3(0, 1.16, 0), Vector3(0.52, 0.62, 0.16), Color(0.72, 0.14, 0.12), "fblrtd"); for sd in [-1.0, 1.0]: b.box("cloth", sc + Vector3(sd * 0.42, 1.33, 0), Vector3(0.40, 0.17, 0.13), Color(0.72, 0.14, 0.12), "fblrtd")
	b.lathe("gloss", sc + Vector3.UP * 1.56, [Vector2(0.0, 0), Vector2(0.15, 0.06), Vector2(0.17, 0.20), Vector2(0.11, 0.30), Vector2(0.07, 0.34)], 14, Color(0.12, 0.10, 0.09)); for sd in [-0.06, 0.06]: b.box("paint", sc + Vector3(sd, 1.74, 0.155), Vector3(0.04, 0.04, 0.02), Color(0.95, 0.95, 0.9), "f")      # the scarecrow with a painted pot for a head
	var mesh := MeshInstance3D.new(); mesh.mesh = b.commit(); mesh.visibility_range_end = 160; add_child(mesh)
	for q in [[-9.4, 3.2, "woman_sari"], [-8.0, 3.4, "woman_sari"], [-5.2, -3.0, "man_lungi"]]: _man(Vector3(q[0], o - 0.12, q[1]), r.randf_range(-0.4, 0.4) + (PI if q[1] < 0 else 0.0), q[2], "kneel")
	_man(Vector3(1.2, _y(1.2, 8.6), 8.6), 0.0, "man_veshti", "akimbo"); _spot(Vector3(1.2, _y(1.2, 8.6), 9.7), "Talk to the farmer", talk); _spot(Vector3(-7.0, o + 0.25, 1.0), "Plant a row of paddy", plant); _spot(Vector3(4.6, _y(4.6, 0.0), 0.0), "Under the banana leaves", rest)
	s.fair._sign(s, "PADDY AND BANANA", (Basis(Vector3.UP, rotation.y) * Vector3(3.6, 0, 12.0)).x, (Basis(Vector3.UP, rotation.y) * Vector3(3.6, 0, 12.0)).z, rotation.y, 2.3)
	for ix_ in range(-13, 0): for iz_ in range(-10, 11): var q := s.position + Basis(Vector3.UP, rotation.y) * Vector3(ix_, 0, iz_); var ix := roundi((q.x + P.R) / P.G); var iz := roundi((q.z + P.R) / P.G); if ix >= 0 and iz >= 0 and ix < P.N and iz < P.N: P.hard[iz * P.N + ix] = 16
func _man(p: Vector3, yaw: float, look: String, act: String) -> void:
	var q := Basis(Vector3.UP, rotation.y) * p; var n: Interior.Person = s.fair._man(s, q.x, q.z, rotation.y + yaw, look, act); n.position.y = p.y
func talk() -> void: main.life.ask("Farmer", "\"Rice needs feet in the water and a head in the sun. Six rows a day I can pay, ₹%d each.\"" % PAY, [["A bunch of bananas, ₹40", buy], ["When is the harvest?", func(): main.life.close(); GameState.toast.emit("Farmer", "Four months from the seedling to the rice. The bananas take a year, and then the plant gives its place to its child.")], ["Goodbye", func(): main.life.close()]])
func buy() -> void:
	main.life.close(); if main.life.pay(40, "Bananas from the plant"): Goods.give("banana_b"); GameState.count("buy")
func rows() -> int: var b := book(); return int(b.rows) if int(b.day) == GameState.day else 0
func plant() -> void:
	if rows() >= ROWS: GameState.toast.emit("Enough for today", "The field is full. Tomorrow the next one."); return
	main.life._do("kneel", 7.0, _planted, Vector3.INF, INF, "Three seedlings, one step back, three seedlings")
func _planted() -> void: var b := book(); b.rows = rows() + 1; b.day = GameState.day; b.all = int(b.all) + 1; GameState.coins += PAY; GameState.count("work"); Sfx.play("coin", -6); GameState.toast.emit("A straight row", "+₹%d. %d of %d today." % [PAY, b.rows, ROWS])
func rest() -> void: main.life._do("look", 4.0, func(): GameState.energy = minf(1.0, GameState.energy + 0.06); GameState.toast.emit("Cool and green", "Drops fall from leaf to leaf. Somewhere a bird, and a pump."))
