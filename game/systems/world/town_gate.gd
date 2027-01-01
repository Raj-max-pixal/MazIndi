class_name TownGate extends Node3D
## The painted arch over the main road where a town begins: "Welcome" and the name in the script of the state and in English,
## "Come again" on the way out, a string of lamps after dark, and a flower seller with a painted cart beside it.
const TAMIL := {"Agra": "आगरा", "Jaipur": "जयपुर", "Varanasi": "वाराणसी", "Delhi": "दिल्ली", "Mumbai": "मुंबई", "Alappuzha": "ആലപ്പുഴ", "Kochi": "കൊച്ചി", "Kozhikode": "കോഴിക്കോട്", "Munnar": "മൂന്നാർ", "Thiruvananthapuram": "തിരുവനന്തപുരം", "Varkala": "വർക്കല", "Neyyattinkara": "നെയ്യാറ്റിൻകര", "Chadayamangalam": "ചടയമംഗലം",
	"Bengaluru": "ಬೆಂಗಳೂರು", "Mangaluru": "ಮಂಗಳೂರು", "Mysuru": "ಮೈಸೂರು", "Hampi": "ಹಂಪಿ", "Hyderabad": "హైదరాబాద్", "Warangal": "వరంగల్", "Tirupati": "తిరుపతి", "Vijayawada": "విజయవాడ", "Visakhapatnam": "విశాఖపట్నం",
	"Chennai": "சென்னை", "Coimbatore": "கோயம்புத்தூர்", "Colachel": "குளச்சல்", "Kanyakumari": "கன்னியாகுமரி", "Madurai": "மதுரை", "Mahabalipuram": "மாமல்லபுரம்", "Marthandam": "மார்த்தாண்டம்", "Nagercoil": "நாகர்கோவில்", "Ooty": "உதகை", "Puducherry": "புதுச்சேரி", "Rameswaram": "இராமேஸ்வரம்", "Srirangam": "திருவரங்கம்", "Suchindram": "சுசீந்திரம்", "Thanjavur": "தஞ்சாவூர்", "Thuckalay": "தக்கலை", "Karaikudi": "காரைக்குடி",
	"Anjugramam": "அஞ்சுகிராமம்", "Aralvaimozhi": "ஆரல்வாய்மொழி", "Boothapandi": "பூதப்பாண்டி", "Kulasekharam": "குலசேகரம்", "Karungal": "கருங்கல்", "Kottaram": "கொட்டாரம்", "Mandaikadu": "மண்டைக்காடு", "Muttom": "முட்டம்", "Pechiparai": "பேச்சிப்பாறை", "Rajakkamangalam": "ராஜாக்கமங்கலம்", "Thirparappu": "திற்பரப்பு", "Thiruvattar": "திருவட்டார்", "Valliyoor": "வள்ளியூர்", "Villukuri": "வில்லுக்குறி"}
const HELLO := {"Tamil Nadu": ["நல்வரவு", "நன்றி, மீண்டும் வருக"], "Puducherry": ["நல்வரவு", "நன்றி, மீண்டும் வருக"], "Kerala": ["സ്വാഗതം", "നന്ദി, വീണ്ടും വരിക"], "Karnataka": ["ಸುಸ್ವಾಗತ", "ಧನ್ಯವಾದ, ಮತ್ತೆ ಬನ್ನಿ"], "Telangana": ["సుస్వాగతం", "ధన్యవాదాలు, మళ్ళీ రండి"], "Andhra Pradesh": ["సుస్వాగతం", "ధన్యవాదాలు, మళ్ళీ రండి"], "Maharashtra": ["सुस्वागतम्", "धन्यवाद, पुन्हा या"]}
const PAINT := [[Color(0.96, 0.76, 0.26), Color(0.62, 0.08, 0.14), Color(0.05, 0.40, 0.36)], [Color(0.95, 0.90, 0.78), Color(0.70, 0.24, 0.10), Color(0.10, 0.30, 0.52)], [Color(0.93, 0.62, 0.50), Color(0.42, 0.10, 0.30), Color(0.95, 0.78, 0.30)]]
var main: Node
var n: Node3D = null
var W := 4.0                         # half the way between the pillars
var seller: Interior.Person = null
var _lamps: MeshInstance3D
var _slow := 0.0
func arrive() -> void:
	if n: n.queue_free()
	n = null; seller = null; var P := World.P; if P == null or P.head.kind in ["ruins", "island"] or P.head.name.ends_with("Airport"): return
	var q := _find(); if q.size() > 0: _build(q[0], q[1], q[2])
## [middle of the road, way into the town, half width] on the widest road that has room for two pillars.
func _find() -> Array:
	var P := World.P; var c: Vector3 = main.spawn_point(); var best := []; var bs := -INF
	var T := {}; for i in range(0, P.trees.size(), 5): if P.trees[i + 4] > 0: var k := Vector2i(int(P.trees[i]) >> 3, int(P.trees[i + 2]) >> 3); T[k] = int(T.get(k, 0)) + 1      # how many trees in every square of eight metres
	for e in P.elen.size():
		if P.ecls(e) > 6 or P.ebridge(e) or P.elen[e] < 34.0 or P.ewidth(e) > 17.0 or P.ewidth(e) < 5.5: continue
		for step in maxi(1, int(P.elen[e] / 22.0)):
			var u0 := P.elen[e] * 0.5 if P.elen[e] < 66.0 else 22.0 + step * 22.0; if u0 > P.elen[e] - 14.0: break
			var a := P.along(e, u0); var d := c.distance_to(a[0]); if d < 170.0 or d > 1500.0 or maxf(absf(a[0].x), absf(a[0].z)) > P.R - 60.0: continue
			var sc := P.ewidth(e) * 14.0 - absf(d - 420.0) * 0.25; if sc <= bs: continue
			var dir: Vector3 = a[1]; if dir.dot(c - a[0]) < 0: dir = -dir      # it greets those who come in
			var s := dir.cross(Vector3.UP).normalized(); var w := P.ewidth(e) / 2 + 1.9; var ok := true
			if P.ecls(e) <= 2 and P.elen[e] > 45.0: for z in [u0, P.elen[e] - u0]: if z < 56.0: sc -= 90.0      # the boards with the directions hang 38 m before a junction
			for k in [-1.0, 1.0]: for z in [-14.0, -7.0, 0.0, 7.0, 14.0]: var q: Vector3 = a[0] + s * w * k + dir * z; sc -= 22.0 * minf(2.0, T.get(Vector2i(int(q.x) >> 3, int(q.z) >> 3), 0))      # a crown before it hides the name
			if sc <= bs: continue
			for k in [-1.0, 1.0]:
				for u in [-0.7, 0.0, 0.7]:
					var g: Vector3 = a[0] + s * (w + absf(u) * 0.6) * k + dir * u; g.y = P.height(g.x, g.z); if P.on_road(g, 0.3, -1, true) or Nav.at(P, g) >= 0 or Arrive.inside(P, g) or absf(g.y - a[0].y) > 1.0: ok = false
				var at_: Vector3 = a[0] + s * w * k; if ok and P.has_chunk(P.chunk_of(at_)) and P.corners_near(P.chunk_of(at_), Vector2(at_.x, at_.z), 1.6) > 0: ok = false
				if ok and main.fair.sites.any(func(z): return z.position.distance_to(at_) < z.r + 2.0): ok = false
			if ok: bs = sc; best = [a[0], dir, w]
	return best
func _build(p: Vector3, d: Vector3, w: float) -> void:
	var P := World.P; W = w; n = Node3D.new(); n.position = Vector3(p.x, P.height(p.x, p.z), p.z); n.rotation.y = atan2(-d.x, -d.z); n.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(n); n.reset_physics_interpolation(); var S := Tales.body(n); var b := MeshBuilder.new()      # +Z looks at those who arrive
	var C: Array = PAINT[absi(hash(P.id)) % 3]; var H := 5.9
	for s in [-1.0, 1.0]:
		var x: float = s * w; b.box("sandstone", Vector3(x, 0.2, 0), Vector3(1.3, 2.4, 1.3), Color(0.72, 0.66, 0.58), "fblrt"); b.box("plaster", Vector3(x, H / 2 + 0.7, 0), Vector3(0.95, H - 1.4, 0.95), C[0], "fblr")
		for i in 4: b.box("plaster", Vector3(x, 1.75 + i * 1.15, 0), Vector3(1.05, 0.14, 1.05), C[1] if i % 2 == 0 else C[2], "fblrtd")
		for z in [-0.49, 0.49]: for i in 3: b.lathe("gold", Vector3(x, 2.30 + i * 1.15, z), [Vector2(0.0, -0.17), Vector2(0.16, 0.0), Vector2(0.0, 0.17)], 8, Color(0.95, 0.72, 0.25))
		b.box("plaster", Vector3(x, H + 0.12, 0), Vector3(1.35, 0.24, 1.35), C[1], "fblrtd"); for i in 3: var q := 1.1 - i * 0.28; b.box("plaster", Vector3(x, H + 1.72 + i * 0.42, 0), Vector3(q, 0.36, q), C[i % 3], "fblrt")
		b.lathe("gold", Vector3(x, H + 2.95, 0), [Vector2(0.05, 0), Vector2(0.16, 0.08), Vector2(0.20, 0.22), Vector2(0.06, 0.36), Vector2(0.10, 0.44), Vector2(0.0, 0.72)], 10, Color(0.95, 0.72, 0.25)); Tales.solid(S, Vector3(x, 3.0, 0), Vector3(1.2, 7.0, 1.2))
	b.box("plaster", Vector3(0, H + 0.85, 0), Vector3(w * 2 + 0.9, 1.35, 0.55), C[2].darkened(0.1), "fblrtd"); b.box("plaster", Vector3(0, H + 1.60, 0), Vector3(w * 2 + 1.3, 0.16, 0.85), C[1], "fblrtd"); b.box("plaster", Vector3(0, H + 0.12, 0), Vector3(w * 2 + 0.9, 0.14, 0.75), C[0], "fblrtd")
	var N := 15; for i in N:      # the round top: a fan of painted stones with a gold edge
		var a0 := PI * i / N; var a1 := PI * (i + 1) / N; var R := minf(w * 0.55, 2.6); for z in [-1.0, 1.0]:
			var A := Vector3(cos(a0) * R, H + 1.68 + sin(a0) * R * 0.55, 0.2 * z); var B := Vector3(cos(a1) * R, H + 1.68 + sin(a1) * R * 0.55, 0.2 * z); var M := Vector3(0, H + 1.68, 0.2 * z); var col: Color = C[0] if i % 2 == 0 else C[1]
			if z > 0: b.quad("plaster", M, A, B, M, col)
			else: b.quad("plaster", M, B, A, M, col)
		var A2 := Vector3(cos(a0) * R, H + 1.68 + sin(a0) * R * 0.55, 0); var B2 := Vector3(cos(a1) * R, H + 1.68 + sin(a1) * R * 0.55, 0); b.quad("gold", A2 + Vector3(0, 0, 0.24), A2 - Vector3(0, 0, 0.24), B2 - Vector3(0, 0, 0.24), B2 + Vector3(0, 0, 0.24), Color(0.95, 0.72, 0.25))
	Tales.solid(S, Vector3(0, H + 0.9, 0), Vector3(w * 2, 1.8, 0.8)); Tales.mesh(n, b, 520); var lb := MeshBuilder.new(); var L := int(w * 2 / 0.45); for i in L + 1: for z in [-0.42, 0.42]: lb.lathe("bulb", Vector3(-w + i * 0.45, H - 0.02 - 0.16 * absf(sin(i * 0.52)), z), [Vector2(0, -0.05), Vector2(0.04, 0), Vector2(0, 0.05)], 5, [Color(1.0, 0.75, 0.25), Color(1.0, 0.25, 0.20), Color(0.30, 0.9, 0.45), Color(0.35, 0.6, 1.0)][i % 4])
	_lamps = Tales.mesh(n, lb, 320); _lamps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var name_: String = P.head.name; var own: String = TAMIL.get(name_, ""); var hi: Array = HELLO.get(P.head.state, ["स्वागतम्", "धन्यवाद, फिर आइए"]); var gold := Color(1.0, 0.90, 0.55)
	for z in [0.29, -0.29]:
		var yaw := 0.0 if z > 0 else PI; var up: String = ("%s  %s" % [own, hi[0]] if own != "" else hi[0]) if z > 0 else hi[1]; OwnPlaces.text(n, up, Vector3(0, H + 1.12, z), w * 1.85, 0.56, gold, yaw); OwnPlaces.text(n, ("Welcome to " + name_) if z > 0 else "Thank you, come again", Vector3(0, H + 0.52, z), w * 1.85, 0.36, Color(0.98, 0.97, 0.93), yaw)
	_cart(w)
## The flower cart: two wheels, painted boards, garlands on a rod, baskets of blossoms.
func _cart(w: float) -> void:
	var P := World.P; var at := Vector3.INF
	for z in [3.2, -3.2, 5.5, -5.5, 8.0, -8.0]: for s in [1.0, -1.0]:
		if at != Vector3.INF: continue
		var q := Vector3(s * (w + 0.5), 0, z); var g: Vector3 = n.global_transform * q; if P.on_road(g, 0.9, -1, true) or Nav.at(P, g) >= 0 or Arrive.inside(P, g) or absf(P.height(g.x, g.z) - n.global_position.y) > 0.8: continue
		at = Vector3(q.x, P.height(g.x, g.z) - n.global_position.y, q.z)
	if at == Vector3.INF: return
	var c := Node3D.new(); c.position = at; c.rotation.y = -PI / 2 if at.x > 0 else PI / 2; n.add_child(c); var b := MeshBuilder.new(); var S := Tales.body(c); var r := RandomNumberGenerator.new(); r.seed = 9      # +Z looks at the road
	b.box("paint", Vector3(0, 0.72, 0), Vector3(1.7, 0.10, 0.85), Color(0.10, 0.42, 0.50), "fblrtd"); b.box("paint", Vector3(0, 0.58, 0.43), Vector3(1.7, 0.26, 0.03), Color(0.86, 0.16, 0.20), "fblrtd"); for i in 7: b.lathe("paint", Vector3(-0.72 + i * 0.24, 0.58, 0.45), [Vector2(0.0, -0.07), Vector2(0.07, 0.0), Vector2(0.0, 0.07)], 6, [Color(0.98, 0.80, 0.20), Color.WHITE][i % 2])
	for x in [-0.55, 0.55]: b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(x * 1.72, 0.36, 0)); b.lathe("wood", Vector3(0, -0.03, 0), [Vector2(0.30, 0), Vector2(0.36, 0), Vector2(0.36, 0.06), Vector2(0.30, 0.06), Vector2(0.30, 0)], 16, Color(0.45, 0.28, 0.14)); b.box("wood", Vector3.ZERO, Vector3(0.64, 0.04, 0.05), Color(0.50, 0.32, 0.16), "fblrtd"); b.box("wood", Vector3.ZERO, Vector3(0.05, 0.04, 0.64), Color(0.50, 0.32, 0.16), "fblrtd"); b.xf = Transform3D()
	for x in [-0.80, 0.80]: b.box("wood", Vector3(x, 1.40, -0.36), Vector3(0.05, 1.32, 0.05), Color(0.50, 0.34, 0.18), "fblr"); b.box("wood", Vector3(x, 0.35, 0.30), Vector3(0.05, 0.70, 0.05), Color(0.50, 0.34, 0.18), "fblr")
	b.box("wood", Vector3(0, 2.04, -0.36), Vector3(1.70, 0.05, 0.05), Color(0.50, 0.34, 0.18), "fblrtd"); b.quad("linen", Vector3(-0.95, 1.98, 0.50), Vector3(0.95, 1.98, 0.50), Vector3(0.95, 2.20, -0.45), Vector3(-0.95, 2.20, -0.45), Color(0.95, 0.72, 0.15)); b.quad("linen", Vector3(0.95, 1.975, 0.50), Vector3(-0.95, 1.975, 0.50), Vector3(-0.95, 2.195, -0.45), Vector3(0.95, 2.195, -0.45), Color(0.80, 0.58, 0.12))
	var F := []; for k in 6: for i in 15: F.append([Transform3D(Basis(Vector3.UP, i).scaled(Vector3.ONE * 0.036), Vector3(-0.66 + k * 0.265, 1.98 - i * 0.052, -0.30)), [Color(1.0, 0.50, 0.03), Color(0.97, 0.96, 0.90), Color(1.0, 0.74, 0.05), Color(0.80, 0.06, 0.16)][k % 4]])
	for k in 4:
		var m := Vector3(-0.60 + k * 0.40, 0.77, 0.10); b.lathe("wood", m, [Vector2(0.13, 0), Vector2(0.18, 0.12), Vector2(0.16, 0.12), Vector2(0.0, 0.09)], 12, Color(0.62, 0.46, 0.24)); for i in 26: var a := i * 2.4; var d := 0.15 * sqrt(i / 26.0); F.append([Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * r.randf_range(0.026, 0.036)), m + Vector3(cos(a) * d, 0.13 + 0.05 * (1.0 - d / 0.15), sin(a) * d)), [Color(1.0, 0.60, 0.04), Color(0.97, 0.96, 0.90), Color(0.86, 0.10, 0.24), Color(0.98, 0.70, 0.78)][k]])
	Tales.mesh(c, b, 140); var mm := MultiMeshInstance3D.new(); mm.multimesh = TempleKit.new().many(F, TempleKit.flower_mesh(), true); mm.visibility_range_end = 70; mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.add_child(mm); Tales.solid(S, Vector3(0, 0.6, 0), Vector3(1.7, 1.2, 0.85))
	seller = Tales.who(c, main.player, Vector3(0.1, 0, -0.85), 0.0, "woman_sari", "tie", {"bottom": Color(0.80, 0.12, 0.34), "top": Color(0.10, 0.45, 0.30)}); seller.rig.until(70); Tales.use(c, Vector3(0, 0.1, 1.0), "Flowers from the painted cart", buy)
func buy() -> void:
	if main.life.busy.is_empty(): main.life.ask("Flower seller at the gate", "\"Jasmine for the hair, marigold for the door. Everybody who comes in takes some!\"", [["Jasmine string, ₹30", _sold.bind("jasmine", 30)], ["Marigold garland, ₹40", _sold.bind("marigold", 40)], ["Not today", main.life.close]])
func _sold(id: String, c: int) -> void:
	main.life.close(); if main.life.pay(c, Goods.info(id).n): Goods.give(id); GameState.toast.emit(Goods.info(id).n, "In your bag. Give it to somebody you like, or to the priest.")
func _process(dt: float) -> void:
	if n == null or main.state != main.PLAY: return
	_slow -= dt; if _slow > 0.0: return
	_slow = 0.8; var d: float = main.player.global_position.distance_to(n.global_position); n.visible = d < 560.0 and not DayNight.indoors; _lamps.visible = DayNight.dark() or World.night > 0.25
	if seller: var on: bool = d < 75.0 and n.visible and not Life.closing(); seller.visible = on; seller.set_process(on)
