class_name Pooram extends FunFair
## The temple festival of Kerala: seven elephants in a row with shields of gold, riders with silk umbrellas that all change their colour together, tail fans, two rows of drums, a bright frame of lamps behind, and bananas for the big ones.
const W := 3.5
const SILK := [[Color(0.86, 0.06, 0.10), Color(1.0, 0.78, 0.20)], [Color(0.04, 0.34, 0.66), Color(0.96, 0.96, 0.92)], [Color(0.96, 0.66, 0.04), Color(0.72, 0.04, 0.20)], [Color(0.04, 0.46, 0.24), Color(1.0, 0.86, 0.30)], [Color(0.52, 0.08, 0.52), Color(1.0, 0.72, 0.84)], [Color(0.95, 0.93, 0.88), Color(0.86, 0.44, 0.04)]]
static var _gold := []                 # shield and back cloth, cut once to the shape of the elephant
static var _silk := []
var ele: Array[Animal] = []
var brolly: Array[MeshInstance3D] = []
var riders: Array = []
var drums: Array = []
var fruit: Array = []                  # bananas in the air: [node, from, elephant, time]
var turn := 0.0
var shown := 0
var snd := AudioStreamPlayer3D.new()
var n_el := 5
static func place(f: Fair) -> void:
	if World.P == null or World.P.head.state != "Kerala": return
	var dice := f._r.state; f._r.seed = hash(World.P.id) + 3301; var at := Vector3.INF; for q in [[60.0, 900.0, 0.07, false], [60.0, 1700.0, 0.10, true], [300.0, 2600.0, 0.15, true]]: if at == Vector3.INF: at = f.free_land(15.0, q[0], q[1], q[2], q[3])
	if at != Vector3.INF: var t := Fair.Site.new(); t.kind = "pooram"; t.r = 15.0; t.fair = f; t.name_ = "Pooram"; t.position = at; t.process_mode = Node.PROCESS_MODE_PAUSABLE; f.add_child(t); f.sites.append(t); f._level(t); StandEat._face(t); var n := Pooram.new(); n.main = f.main; n.s = t; t.add_child(n); n._build()
	f._r.state = dice
static func at(m: Node) -> Pooram:
	var t: Fair.Site = m.fair.site("pooram"); if t == null: return null
	for c in t.get_children(): if c is Pooram: return c
	return null
## The gold is laid on the real skin: every point is found by a ray onto the elephant.
static func _cut(a: Animal) -> void:
	if _gold.size() > 0: return
	var mi: MeshInstance3D = a.skel.find_children("*", "MeshInstance3D", true, false)[0] if a.skel.find_children("*", "MeshInstance3D", true, false).size() > 0 else a.find_children("*", "MeshInstance3D", true, false)[0]; var t: TriangleMesh = mi.mesh.generate_triangle_mesh(); var b := MeshBuilder.new(); var R := 15; var C := 10; var P := []; var gold := Color(1.0, 0.80, 0.36)
	for i in R + 1:
		var v := float(i) / R; var y := lerpf(2.70, 1.52, v); var w := lerpf(0.20, 0.33, smoothstep(0.0, 0.35, v)) * (1.0 - 0.68 * smoothstep(0.40, 1.0, v)); var row := []
		for j in C + 1: var x := lerpf(-w, w, float(j) / C); var h := t.intersect_ray(Vector3(x, y, 4.0), Vector3(0, 0, -1)); row.append((h.position as Vector3) + Vector3(0, 0, 0.022) if not h.is_empty() and h.position.z > 1.0 else Vector3.INF)
		P.append(row)
	for i in R: for j in C: var q := [P[i + 1][j], P[i + 1][j + 1], P[i][j + 1], P[i][j]]; if not q.has(Vector3.INF): b.quad("gold", q[0], q[1], q[2], q[3], gold if (i + j) % 2 else gold.darkened(0.14))
	for i in range(1, R, 2): for j in range(1, C, 2): var p: Vector3 = P[i][j]; if p != Vector3.INF: TempleKit._ball(b, p + Vector3(0, 0, 0.012), Vector3.ONE * 0.030, gold.lightened(0.1), 7, "gold")
	for i in R + 1: for j in [0, C]: var p: Vector3 = P[i][j]; if p != Vector3.INF: TempleKit._ball(b, p, Vector3.ONE * 0.028, Color(0.86, 0.06, 0.10), 6, "cloth")
	for v in [Vector3(0, 2.38, 0), Vector3(0.14, 2.18, 0), Vector3(-0.14, 2.18, 0), Vector3(0, 1.98, 0)]: var h := t.intersect_ray(Vector3(v.x, v.y, 4.0), Vector3(0, 0, -1)); if not h.is_empty(): TempleKit._ball(b, (h.position as Vector3) + Vector3(0, 0, 0.03), Vector3(0.062, 0.062, 0.035), Color(0.80, 0.02, 0.10) if v.x == 0 else Color(0.02, 0.44, 0.26), 12, "gloss")
	var d := MeshBuilder.new(); P = []; for i in 15:      # the red cloth over the back, with a golden hem
		var z := lerpf(-1.05, 0.62, i / 14.0); var row := []; var top := 0.0; for j in 17:
			var x := lerpf(-0.74, 0.74, j / 16.0); var h := t.intersect_ray(Vector3(x, 4.0, z), Vector3(0, -1, 0)); var p: Vector3 = (h.position as Vector3) + Vector3(0, 0.025, 0) if not h.is_empty() and h.position.y > 1.25 else Vector3.INF; row.append(p)
		for j in range(8, -1, -1): if row[j] == Vector3.INF: row[j] = (row[j + 1] as Vector3) + Vector3(-0.012, -0.16, 0)
		for j in range(8, 17): if row[j] == Vector3.INF: row[j] = (row[j - 1] as Vector3) + Vector3(0.012, -0.16, 0)
		P.append(row)
	for i in 14: for j in 16: var c := Color(0.95, 0.72, 0.22) if i in [0, 13] or j in [0, 15] else Color(0.62, 0.03, 0.07); var m := "gold" if c.g > 0.5 else "cloth"; d.quad(m, P[i + 1][j], P[i + 1][j + 1], P[i][j + 1], P[i][j], c); d.quad(m, P[i + 1][j + 1], P[i + 1][j], P[i][j], P[i][j + 1], c.darkened(0.3))
	for i in 15: for j in [0, 16]: TempleKit._ball(d, P[i][j] + Vector3(0, -0.03, 0), Vector3(0.03, 0.05, 0.03), Color(0.95, 0.72, 0.22), 6, "gold")
	for k in [-1.0, 1.0]: TempleKit._ball(d, Vector3(k * 0.10, 1.34, 1.06), Vector3(0.07, 0.09, 0.07), Color(0.95, 0.72, 0.22), 10, "gold")      # two bells
	_gold = [b.commit(), d.commit(), (t.intersect_ray(Vector3(0, 4, -0.1), Vector3(0, -1, 0)).position as Vector3).y]
	for s_ in SILK:
		var u := MeshBuilder.new(); var n := 16; var pr := [Vector2(0.0, 0.52), Vector2(0.30, 0.47), Vector2(0.62, 0.30), Vector2(0.86, 0.02), Vector2(0.88, -0.30)]
		for i in n:
			var a0 := TAU * i / n; var a1 := TAU * (i + 1) / n; var c: Color = s_[0] if i % 2 else s_[0].lightened(0.08)
			var d0 := Vector3(sin(a0), 0, cos(a0)); var d1 := Vector3(sin(a1), 0, cos(a1))
			for k in 4: var A: Vector3 = d0 * pr[k + 1].x + Vector3.UP * pr[k + 1].y; var B: Vector3 = d1 * pr[k + 1].x + Vector3.UP * pr[k + 1].y; var D: Vector3 = d1 * pr[k].x + Vector3.UP * pr[k].y; var E: Vector3 = d0 * pr[k].x + Vector3.UP * pr[k].y; var cc: Color = s_[1] if k == 3 else c; u.quad("cloth", A, B, D, E, cc); u.quad("cloth", B, A, E, D, cc.darkened(0.25))
			TempleKit._ball(u, Vector3(sin(a0) * 0.88, -0.34, cos(a0) * 0.88), Vector3(0.025, 0.06, 0.025), s_[1], 5, "cloth"); var m0 := Vector3(sin(a0) * 0.60, 0.325, cos(a0) * 0.60); TempleKit._ball(u, m0, Vector3(0.05, 0.03, 0.05), s_[1], 6, "gold")
		u.lathe("gold", Vector3(0, 0.50, 0), [Vector2(0.05, 0), Vector2(0.08, 0.05), Vector2(0.03, 0.12), Vector2(0.05, 0.17), Vector2(0, 0.26)], 10, Color(1, 0.8, 0.36)); u.lathe("gold", Vector3(0, -2.3, 0), [Vector2(0.018, 0), Vector2(0.018, 2.8), Vector2(0, 2.8)], 7, Color(0.9, 0.75, 0.4)); _silk.append(u.commit())
func _build() -> void:
	wheel.free(); ring.free(); ship.free(); y = -INF; for x in [-9.0, 0.0, 9.0]: for z in [-7.0, 0.0, 8.0]: y = maxf(y, _g(x, z))
	var b := MeshBuilder.new(); b.box("ground", Vector3(0, y - 0.55, 0.5), Vector3(21.0, 1.2, 17.0), Color(0.66, 0.53, 0.36), "fblrt"); _solid(Vector3(0, y - 0.55, 0.5), Vector3(21.0, 1.2, 17.0), 1); y += 0.05
	for k in 4: b.box("stonewall", Vector3(0, y - 0.18 - 0.17 * k, 9.2 + 0.34 * k), Vector3(7.0, 0.34, 0.5), Color(0.72, 0.68, 0.62), "fblrt"); _solid(Vector3(0, y - 0.18 - 0.17 * k, 9.2 + 0.34 * k), Vector3(7.0, 0.34, 0.5), 1)
	_frame(b); n_el = 7 if Settings.v.get("npcs", 1.0) > 0.7 else 5
	for i in n_el:
		var e := Animal.make("elephant", 0); _cut(e); var x := (i - (n_el - 1) / 2.0) * 2.75; e.position = Vector3(x, y, -2.4 - 0.05 * absf(x)); var big := 1.20 if i == n_el / 2 else 1.10; e.scale = Vector3.ONE * big; add_child(e); ele.append(e); e._t = i * 1.7
		var at_ := BoneAttachment3D.new(); at_.bone_name = "head"; e.skel.add_child(at_); var sh := MeshInstance3D.new(); sh.mesh = _gold[0]; sh.transform = e.skel.get_bone_global_rest(e.skel.find_bone("head")).affine_inverse(); sh.visibility_range_end = 160.0; at_.add_child(sh)
		var bk := BoneAttachment3D.new(); bk.bone_name = "body"; e.skel.add_child(bk); var cl := MeshInstance3D.new(); cl.mesh = _gold[1]; cl.transform = e.skel.get_bone_global_rest(e.skel.find_bone("body")).affine_inverse(); cl.visibility_range_end = 160.0; bk.add_child(cl)
		var top: float = y + _gold[2] * big; var c := StaticBody3D.new(); c.collision_layer = 16; c.collision_mask = 0; var q := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(1.35, 2.6, 3.6); q.shape = bx; c.position = e.position + Vector3(0, 1.3, 0.3); c.add_child(q); add_child(c)
		for k in 3:
			var p := _man(x + [0.0, -0.22, 0.22][k], e.position.z + [0.42, -0.10, -0.55][k] * big, 0.0, "man_veshti", ["umbrella", "wave", "wave"][k]); p.sit = 1.0; p.rig.cross = 1.0; p.drop = 0.80; p.player = null; p.set_meta("float", 1); p.position.y = top - 0.02; p.slow = 2; riders.append(p)
			if k > 0: _tail(p)
		var u := MeshInstance3D.new(); u.mesh = _silk[0]; u.position = Vector3(x + 0.34, top + 2.15, e.position.z + 0.55 * big); u.visibility_range_end = 260.0; add_child(u); brolly.append(u)
	_put(self, b, 420.0); _light_up(_bulb, self, 420.0); _drummers(); _crowd()
	for p in [Vector3(-5, 5.5, 2.5), Vector3(5, 5.5, 2.5), Vector3(0, 6.5, 4.5)]: var l := OmniLight3D.new(); l.position = p + Vector3.UP * y; l.light_color = Color(1.0, 0.82, 0.56); l.light_energy = 4.5; l.omni_range = 14.0; l.distance_fade_enabled = true; l.distance_fade_begin = 70.0; l.distance_fade_length = 20.0; add_child(l); _lamps.append(l)
	snd.stream = load("res://assets/audio/melam.ogg"); snd.stream.loop = true; snd.max_distance = 130.0; snd.unit_size = 9.0; snd.volume_db = -5.0; snd.bus = "World" if AudioServer.get_bus_index("World") >= 0 else "Master"; snd.position = Vector3(0, y + 1.5, 3.0); add_child(snd)
	_spot(0.0, 1.6, "Bananas for the elephants · ₹20", feed); _spot(3.4, 6.6, "Take a drum and play along", func(): main.life.close(); main.play.begin("drums", []))
func _tail(p: Interior.Person) -> void:      # the white fan of yak hair, in the right hand
	var a := BoneAttachment3D.new(); for n in ["hand_R"]: if p.rig.skel.find_bone(n) >= 0: a.bone_name = n
	if a.bone_name == "": a.free(); return
	p.rig.skel.add_child(a); var b := MeshBuilder.new(); TempleKit._limb(b, Vector3.ZERO, Vector3(0, 0.02, 0.16), 0.014, 0.018, 6, Color(1, 0.8, 0.36), "gold"); for i in 9: var v := Vector3(sin(i * 2.4) * 0.07, cos(i * 2.4) * 0.07, 0.42); TempleKit._limb(b, Vector3(0, 0.02, 0.15), v, 0.03, 0.012, 5, Color(0.97, 0.96, 0.92), "cloth")
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 60.0; a.add_child(m)
## Behind the row: a tall frame of coloured panels and bulbs, five steps high, built for a week and taken down again.
func _frame(b: MeshBuilder) -> void:
	var z := -6.6; for t in 5:
		var w := 8.6 - t * 1.35; var y0 := y + 0.2 + t * 2.5; var bays := 9 - t; for k in bays:
			var x0 := lerpf(-w, w, float(k) / bays); var x1 := lerpf(-w, w, float(k + 1) / bays); var xm := (x0 + x1) / 2; var hw := (x1 - x0) / 2; var c: Color = [Color(0.10, 0.24, 0.58), Color(0.62, 0.06, 0.16), Color(0.06, 0.40, 0.28)][(t + k) % 3]
			b.box("paint", Vector3(x0, y0 + 1.15, z), Vector3(0.16, 2.3, 0.16), Color(0.96, 0.80, 0.36), "fblr"); if t > 0 or absf(xm) > 1.2: b.box("paint", Vector3(xm, y0 + 0.5, z - 0.05), Vector3(hw * 2 - 0.16, 1.0, 0.05), c, "fb")
			for i in 9: var a := PI * i / 8.0; _bulb.append([Vector3(xm + cos(a) * hw * 0.82, y0 + 1.25 + sin(a) * 0.72, z + 0.06), PAL[(t + k) % 5], 2, k * 0.11 + t * 0.2, 0.13])
		b.box("paint", Vector3(w, y0 + 1.15, z), Vector3(0.16, 2.3, 0.16), Color(0.96, 0.80, 0.36), "fblr"); b.box("paint", Vector3(0, y0 + 2.36, z), Vector3(w * 2 + 0.5, 0.2, 0.5), Color(0.84, 0.12, 0.16), "fblrtd"); bulbs(Vector3(-w - 0.2, y0 + 2.5, z + 0.24), Vector3(w + 0.2, y0 + 2.5, z + 0.24), 0.24, null, 1, t * 0.2, 0.0, 0.11); bulbs(Vector3(-w, y0, z + 0.1), Vector3(-w, y0 + 2.3, z + 0.1), 0.24, Color(1, 0.84, 0.4), 1); bulbs(Vector3(w, y0, z + 0.1), Vector3(w, y0 + 2.3, z + 0.1), 0.24, Color(1, 0.84, 0.4), 1)
	var h := y + 0.2 + 12.5; b.lathe("gloss", Vector3(0, h, z), [Vector2(1.6, 0), Vector2(1.9, 0.5), Vector2(1.3, 1.3), Vector2(0.4, 1.8), Vector2(0.1, 2.6), Vector2(0, 2.7)], 20, Color(0.95, 0.72, 0.15)); _solid(Vector3(0, y + 2.0, z), Vector3(17.4, 4.0, 0.5))
	for sx in [-1.0, 1.0]: b.lathe("gold", Vector3(sx * 9.4, y, 7.2), [Vector2(0.34, 0), Vector2(0.36, 0.08), Vector2(0.10, 0.20), Vector2(0.07, 0.9), Vector2(0.30, 0.96), Vector2(0.30, 1.0), Vector2(0.06, 1.06), Vector2(0.05, 1.5), Vector2(0.22, 1.55), Vector2(0.22, 1.59), Vector2(0.04, 1.65), Vector2(0, 1.95)], 20, Color(1, 0.78, 0.34)); for i in 12: var a := TAU * i / 12; var q := Vector3(sx * 9.4 + sin(a) * 0.27, y + 1.05, 7.2 + cos(a) * 0.27); _bulb.append([q, Color(1, 0.62, 0.2), 2, i * 0.3, 0.05])
func _drummers() -> void:
	var b := MeshBuilder.new(); b.lathe("wood", Vector3(0, -0.28, 0), [Vector2(0.155, 0), Vector2(0.165, 0.02), Vector2(0.15, 0.28), Vector2(0.165, 0.54), Vector2(0.155, 0.56)], 18, Color(0.50, 0.26, 0.12)); for q in [-0.28, 0.28]: b.lathe("linen", Vector3(0, q, 0), [Vector2(0.158, -0.004), Vector2(0.158, 0.004), Vector2(0, 0.005)] if q > 0 else [Vector2(0, -0.005), Vector2(0.158, -0.004), Vector2(0.158, 0.004)], 18, Color(0.92, 0.88, 0.78))
	for i in 12: var a := TAU * i / 12; TempleKit._limb(b, Vector3(sin(a) * 0.165, -0.26, cos(a) * 0.165), Vector3(sin(a + 0.26) * 0.165, 0.26, cos(a + 0.26) * 0.165), 0.006, 0.006, 4, Color(0.88, 0.84, 0.72), "cloth")
	var dm := b.commit(); for i in 10:
		var sd := -1.0 if i < 5 else 1.0; var z := 3.0 if sd < 0 else 6.0; var x := -4.6 + (i % 5) * 1.05; var p: Interior.Person = s.fair._man(s, x, z, 0.0 if sd < 0 else PI, "man_veshti", "drum", 0.0, {"top": Color(0.96, 0.95, 0.90), "skin": Npc.SKINS[1 + i % 3]}); p.position.y = y; p.player = null; p.slow = 2
		var m := MeshInstance3D.new(); m.mesh = dm; m.transform = Transform3D(Basis(Vector3.RIGHT, 0.20), Vector3(0, 0.84, 0.30)); m.visibility_range_end = 70.0; p.rig.add_child(m); drums.append(p)
func _crowd() -> void:
	var g := RandomNumberGenerator.new(); g.seed = 12; var S := TempleSite.stills(); var L := {}; for i in 26: var x := g.randf_range(1.2, 9.4) if i % 3 else g.randf_range(-9.4, -6.2); var z := g.randf_range(2.6, 8.2); if absf(x - 3.4) > 0.9 or z < 5.5: L.get_or_add([0, 1, 2, 3, 4, 5][g.randi() % 6], []).append(Transform3D(Basis(Vector3.UP, PI + g.randf_range(-0.5, 0.5)), Vector3(x, y, z)))
	for k in L:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = S[k][0]; m.instance_count = L[k].size(); for i in L[k].size(): m.set_instance_transform(i, L[k][i])
		var q := MultiMeshInstance3D.new(); q.multimesh = m; q.visibility_range_end = 90.0; add_child(q)
	for q in [[1.6, 4.2, "woman_sari", "clap"], [2.9, 3.4, "man_shirt", "selfie"], [-7.4, 4.0, "man_veshti", "wave"]]: var p := _man(q[0], q[1], PI, q[2], q[3]); p.position.y = y; p.player = null
	var mah := _man(-1.3, 0.9, 0.5, "man_veshti", ""); mah.position.y = y; s.fair._voice(s, mah, "Bananas for the big ones! Hold them flat on your hand.|Look up: now the umbrellas change!|He is Keshavan. He has come to this festival for thirty years.|Not behind him, please. In front he can see you.")
func _process(dt: float) -> void:
	var on: bool = s.visible and not main.life.room; if snd.playing != on: snd.playing = on
	if not on: return
	var near: bool = main.player.global_position.distance_squared_to(global_position) < 8100.0; for e in ele: if near: e.animate(dt)
	turn += dt; var k := fposmod(turn, 11.0); for i in brolly.size():      # once in eleven seconds the silk goes down and comes up in the next colour, from the middle outwards
		var d := absf(i - (brolly.size() - 1) / 2.0) * 0.16; var q := clampf((k - 8.6 - d) / 1.5, 0.0, 1.0); var dip := sin(q * PI); var u := brolly[i]; var w := (shown + (1 if q > 0.5 else 0)) % SILK.size(); if u.mesh != _silk[w]: u.mesh = _silk[w]
		u.scale = Vector3(1.0 - 0.72 * dip, 1.0 - 0.30 * dip, 1.0 - 0.72 * dip); u.rotation = Vector3(0.05 * sin(turn * 2.6 + i), turn * 0.5, 0.05 * cos(turn * 2.1 + i))
	if k < dt: shown = (shown + 1) % SILK.size()
	var n := World.night > 0.1; for l in _lamps: l.visible = n
	for f in fruit.duplicate():
		f[3] += dt; var e: Animal = f[2]; var to := to_local(e.to_global(Vector3(0, 1.35, 1.75))); var t: float = minf(1.0, f[3] / 0.9); f[0].position = (f[1] as Vector3).lerp(to, t) + Vector3.UP * 0.5 * sin(t * PI); e.mouth = sin(minf(1.0, f[3] / 2.2) * PI); e.nod = 0.22 * sin(minf(1.0, f[3] / 2.2) * PI)
		if t >= 1.0: f[0].hide()
		if f[3] > 2.2: f[0].queue_free(); e.mouth = 0.0; e.nod = 0.0; fruit.erase(f)
func feed() -> void:
	if fruit.size() > 0 or not main.life.pay(20, "Bananas"): return
	var p: Vector3 = to_local(main.player.global_position); var e := ele[0]; for a in ele: if absf(a.position.x - p.x) < absf(e.position.x - p.x): e = a
	var b := MeshBuilder.new(); for i in 5: var a := -0.5 + i * 0.25; TempleKit._limb(b, Vector3(a * 0.05, 0.09, 0), Vector3(a * 0.22, -0.02, 0.05), 0.018, 0.020, 7, Color(0.98, 0.80, 0.10), "gloss"); TempleKit._limb(b, Vector3(a * 0.22, -0.02, 0.05), Vector3(a * 0.26, -0.11, 0.02), 0.020, 0.009, 7, Color(0.98, 0.80, 0.10), "gloss")
	var m := _put(self, b, 60.0); m.position = p + Vector3(0, 1.3, 0); fruit.append([m, m.position, e, 0.0]); main.player._emote = "give"; Sfx.at("elephant", e.global_position, -6); GameState.count("pooramfeed"); GameState.toast.emit("Bananas", "The trunk takes them one by one, very politely.")
