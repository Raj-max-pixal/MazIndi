class_name RedHall extends Node3D
## The red hall: a vehicle shop with a glass front, an open door, a sign on the roof that you see from three streets away, and a mast with antennas.
## The name is the word for red in the language of the place. What stands inside can be looked at, tried and bought (Motors).
const W := 8.6                       # half the width
const Z := 5.2                       # half the depth
const H := 4.6
const DOOR := 1.9                    # half the opening
const FLAT := 11.8                   # radius of the ground it needs
const WORD := {"Tamil Nadu": "Sivappu", "Puducherry": "Sivappu", "Kerala": "Chuvanna", "Karnataka": "Kempu", "Andhra Pradesh": "Erra", "Telangana": "Erra", "West Bengal": "Laal", "Gujarat": "Laal"}
const SHOWN := [["kombu", -7.1, 2.9, 1, 0.5], ["nawab", -5.6, 2.9, 1, 0.5], ["minmini", -4.1, 2.9, 2, 0.5], ["oktav", 5.6, 1.9, 3, -0.45], ["chittu", -5.6, -1.6, 2, 1.15]]
var main: Node
var s: Fair.Site
var title := ""
var man: Interior.Person
var _in := Node3D.new()              # cars, lamps and people: near only
var _plate := Node3D.new()
var _lights: Array[OmniLight3D] = []
var _beacon: MeshInstance3D
var _t := 0.0
static func here(m: Node) -> RedHall: var q: Fair.Site = m.fair.site("redhall"); return q.get_node_or_null("hall") if q else null
## Called when all others have their land; the dice are put back, so nothing else moves.
static func place(F: Fair) -> void:
	if World.P.head.kind in ["ruins", "island", "village"] or F.site("redhall"): return
	var dice: int = F._r.state; F._r.seed = hash(World.P.id) + 4110; var at := Vector3.INF; var bd := INF      # several pieces of land, and the one nearest to a street
	for q in [[60.0, 600.0, 0.07], [60.0, 600.0, 0.07], [60.0, 800.0, 0.07], [60.0, 800.0, 0.07], [80.0, 1000.0, 0.09], [80.0, 1000.0, 0.09], [100.0, 1300.0, 0.11], [100.0, 1600.0, 0.11], [60.0, 2800.0, 0.16], [60.0, 2800.0, 0.20], [60.0, 1600.0, 0.16], [60.0, 2800.0, 0.24]]:
		if bd < 17.0 or at != Vector3.INF and q[2] > 0.13: break
		var p: Vector3 = F.free_land(FLAT, q[0], q[1], q[2]); if p == Vector3.INF: continue
		var d: float = World.P.nearest(p, 8, 3)[2]; if d < bd: bd = d; at = p
	F._r.state = dice; if at == Vector3.INF: return
	var t := Fair.Site.new(); t.kind = "redhall"; t.r = FLAT; t.fair = F; t.position = at; t.process_mode = Node.PROCESS_MODE_PAUSABLE; F.add_child(t); F.sites.append(t); F._level(t); var h := RedHall.new(); h.main = F.main; h.s = t; h.name = "hall"; t.add_child(h); h._build()
func _build() -> void:
	var P := World.P; var o := s.position; var e := P.nearest(o, 8, 3); if e[0] >= 0: var q: Vector3 = P.along(e[0], e[1])[0]; rotation.y = atan2(q.x - o.x, q.z - o.z)
	var B := Basis(Vector3.UP, rotation.y); var hi := -INF; for x in range(-9, 10, 3): for z in range(-6, 7, 3): var v := B * Vector3(x, 0, z); hi = maxf(hi, P.height(o.x + v.x, o.z + v.z) - o.y)
	position.y = hi + 0.10; var v := B * Vector3(0, 0, Z + 2.6); var down := maxf(0.10, hi + 0.10 - (P.height(o.x + v.x, o.z + v.z) - o.y)); title = "%s Motors" % WORD.get(P.head.get("state", ""), "Lal"); s.name_ = title
	var b := MeshBuilder.new(); var red := Color(0.70, 0.045, 0.05); var deep := Color(0.46, 0.03, 0.04); var white := Color(0.94, 0.94, 0.93); var S := Tales.body(self, 17)
	b.box("concrete", Vector3(0, -1.0, 0), Vector3(W * 2 + 0.4, 2.0, Z * 2 + 0.4), Color(0.55, 0.54, 0.52), "fblr"); b.box("tile", Vector3(0, 0.0, 0), Vector3(W * 2 + 0.4, 0.02, Z * 2 + 0.4), Color(0.93, 0.93, 0.91), "t"); Tales.solid(S, Vector3(0, -1.0, 0), Vector3(W * 2 + 0.4, 2.0, Z * 2 + 0.4))
	# ramp to the street: a car can roll out on it
	var L := 2.4; var y1 := -down - 0.03; b.quad("concrete", Vector3(-DOOR - 0.6, y1, Z + 0.2 + L), Vector3(DOOR + 0.6, y1, Z + 0.2 + L), Vector3(DOOR + 0.6, 0.01, Z + 0.2), Vector3(-DOOR - 0.6, 0.01, Z + 0.2), Color(0.60, 0.59, 0.56)); var a := atan2(down + 0.04, L); Tales.solid(S, Vector3(0, (y1 + 0.01) / 2 - 0.10 * cos(a), Z + 0.2 + L / 2 - 0.10 * sin(a)), Vector3(DOOR * 2 + 1.2, 0.20, L / cos(a)), Basis(Vector3.RIGHT, a))
	for x in [-1.0, 1.0]: b.quad("concrete", Vector3(x * (DOOR + 0.6), y1 - 0.6, Z + 0.2 + L), Vector3(x * (DOOR + 0.6), y1 - 0.6, Z + 0.2), Vector3(x * (DOOR + 0.6), 0.01, Z + 0.2), Vector3(x * (DOOR + 0.6), y1, Z + 0.2 + L), Color(0.5, 0.49, 0.47)); b.quad("concrete", Vector3(x * (DOOR + 0.6), y1, Z + 0.2 + L), Vector3(x * (DOOR + 0.6), 0.01, Z + 0.2), Vector3(x * (DOOR + 0.6), y1 - 0.6, Z + 0.2), Vector3(x * (DOOR + 0.6), y1 - 0.6, Z + 0.2 + L), Color(0.5, 0.49, 0.47))
	# walls: red outside, white inside
	for q in [[0.0, -Z + 0.1, W * 2, 0.2], [-W + 0.1, 0.0, 0.2, Z * 2], [W - 0.1, 0.0, 0.2, Z * 2]]: b.box("plaster", Vector3(q[0], H / 2, q[1]), Vector3(q[2], H, q[3]), deep, "fblr"); Tales.solid(S, Vector3(q[0], H / 2, q[1]), Vector3(q[2], H, q[3]))
	b.box("plaster", Vector3(0, H / 2, -Z + 0.22), Vector3(W * 2 - 0.4, H, 0.03), white, "f"); b.box("plaster", Vector3(-W + 0.22, H / 2, 0), Vector3(0.03, H, Z * 2 - 0.4), white, "r"); b.box("plaster", Vector3(W - 0.22, H / 2, 0), Vector3(0.03, H, Z * 2 - 0.4), white, "l")
	b.box("concrete", Vector3(0, H + 0.1, 0), Vector3(W * 2, 0.2, Z * 2), Color(0.45, 0.44, 0.43), "td"); Tales.solid(S, Vector3(0, H + 0.1, 0), Vector3(W * 2, 0.2, Z * 2)); b.box("plaster", Vector3(0, H - 0.01, 0), Vector3(W * 2 - 0.4, 0.02, Z * 2 - 0.3), white, "d")
	for x in [-6.0, -2.0, 2.0, 6.0]: b.box("lampw", Vector3(x, H - 0.04, -0.2), Vector3(0.12, 0.03, Z * 1.6), Color(1.0, 0.97, 0.90), "fblrd")
	# the front: a red beam all along, glass with thin bars, and the way in
	b.box("gloss", Vector3(0, H + 0.02, Z + 0.10), Vector3(W * 2 + 0.3, 1.20, 0.50), red, "fblrtd"); for y in [-0.64, 0.66]: b.box("lampw", Vector3(0, H + 0.02 + y, Z + 0.30), Vector3(W * 2 + 0.3, 0.05, 0.12), Color(1.0, 0.95, 0.85), "fblrtd")
	for x in [-1.0, 1.0]:
		var x0: float = x * DOOR; var x1: float = x * (W - 0.2); var m := (x0 + x1) / 2; var w := absf(x1 - x0); b.box("pane", Vector3(m, 1.98, Z), Vector3(w, 3.96, 0.03), Color(0.70, 0.84, 0.88, 0.20), "fb"); Tales.solid(S, Vector3(m, 2.0, Z), Vector3(w, 4.0, 0.12)); for k in 5: b.box("metal", Vector3(lerpf(x0, x1, k / 4.0), 1.98, Z), Vector3(0.07, 3.96, 0.10), Color(0.16, 0.16, 0.17), "fblr")
		b.box("metal", Vector3(m, 0.05, Z), Vector3(w, 0.10, 0.10), Color(0.16, 0.16, 0.17), "fbt"); b.box("gloss", Vector3(m, 1.05, Z + 0.022), Vector3(w - 0.1, 0.10, 0.004), red, "f")
	OwnPlaces.text(self, title.to_upper(), Vector3(-3.1, H + 0.04, Z + 0.37), 7.2, 0.74, Color.WHITE); OwnPlaces.text(self, "CARS  ·  BIKES  ·  SCOOTERS  ·  EXCHANGE", Vector3(4.9, H + 0.04, Z + 0.37), 5.6, 0.34, Color(1.0, 0.90, 0.55))
	# the sign on the roof, on its steel legs, readable from both sides
	var y := H + 2.95; for x in [-5.0, -1.7, 1.7, 5.0]: b.box("metal", Vector3(x, H + 2.0, 1.85), Vector3(0.12, 3.8, 0.12), Color(0.24, 0.24, 0.26), "fblr"); _stick(b, Vector3(x, H + 0.2, 0.2), Vector3(x, H + 2.9, 1.85), 0.07)
	b.box("signpaint", Vector3(0, y, 2.05), Vector3(12.0, 2.3, 0.26), red, "fblrtd"); for q in [[0.0, 1.22, 12.3, 0.12], [0.0, -1.22, 12.3, 0.12], [-6.08, 0.0, 0.12, 2.5], [6.08, 0.0, 0.12, 2.5]]: b.box("lampw", Vector3(q[0], y + q[1], 2.05), Vector3(q[2], q[3], 0.34), Color(1.0, 0.86, 0.45), "fblrtd")
	OwnPlaces.text(self, title.to_upper(), Vector3(0, y + 0.18, 2.20), 11.2, 1.55, Color.WHITE); OwnPlaces.text(self, "RED IS FASTER", Vector3(0, y - 0.82, 2.20), 6.0, 0.36, Color(1.0, 0.86, 0.45)); OwnPlaces.text(self, title.to_upper(), Vector3(0, y, 1.90), 11.2, 1.55, Color.WHITE, PI)
	# the mast
	var c := Vector3(W - 1.4, H + 0.2, -Z + 1.4); var top := 11.0; for k in 4: var d := Vector3([-1, 1, 1, -1][k], 0, [-1, -1, 1, 1][k]); _stick(b, c + d * 0.62, c + d * 0.14 + Vector3.UP * top, 0.07)
	for i in 9:
		var r0 := lerpf(0.62, 0.14, i / 9.0); var r1 := lerpf(0.62, 0.14, (i + 1) / 9.0); var ya := top * i / 9.0; var yb := top * (i + 1) / 9.0
		for k in 4: var d0 := Vector3([-1, 1, 1, -1][k], 0, [-1, -1, 1, 1][k]); var d1 := Vector3([1, 1, -1, -1][k], 0, [-1, 1, 1, -1][k]); _stick(b, c + d0 * r0 + Vector3.UP * ya, c + d1 * r1 + Vector3.UP * yb, 0.035); _stick(b, c + d0 * r1 + Vector3.UP * yb, c + d1 * r1 + Vector3.UP * yb, 0.035)
	for q in [[0.3, 7.2], [2.5, 8.6], [4.4, 7.9]]: b.xf = Transform3D(Basis(Vector3.UP, q[0]) * Basis(Vector3.RIGHT, PI / 2), c + Vector3(sin(q[0]), 0, cos(q[0])) * 0.55 + Vector3.UP * q[1]); b.lathe("paint", Vector3.ZERO, [Vector2(0.10, -0.24), Vector2(0.42, -0.06), Vector2(0.46, 0.05), Vector2(0.44, 0.06), Vector2(0, 0.10)], 16, white)
	b.xf = Transform3D(); for k in 3: var g := k * TAU / 3 + 0.5; b.xf = Transform3D(Basis(Vector3.UP, g), c + Vector3(sin(g), 0, cos(g)) * 0.45 + Vector3.UP * 10.0); b.box("paint", Vector3.ZERO, Vector3(0.24, 1.5, 0.12), white, "fblrtd")
	b.xf = Transform3D(); b.box("metal", c + Vector3.UP * (top + 0.9), Vector3(0.04, 1.8, 0.04), Color(0.7, 0.7, 0.72), "fblr")
	# flags along the kerb
	for x in [-7.6, -5.2, 5.2, 7.6]: var yy := P.height(o.x + (B * Vector3(x, 0, Z + 2.4)).x, o.z + (B * Vector3(x, 0, Z + 2.4)).z) - o.y - position.y; b.box("metal", Vector3(x, yy + 2.1, Z + 2.4), Vector3(0.05, 4.2, 0.05), Color(0.80, 0.80, 0.82), "fblr"); Tales.solid(S, Vector3(x, yy + 1.0, Z + 2.4), Vector3(0.10, 2.0, 0.10)); for f in [1.0, -1.0]: b.quad("cloth", Vector3(x + 0.03 * f, yy + 1.9, Z + 2.4), Vector3(x + 0.03 * f + 0.62, yy + 2.0, Z + 2.44), Vector3(x + 0.03 * f + 0.60, yy + 4.0, Z + 2.44), Vector3(x + 0.03 * f, yy + 4.15, Z + 2.4), red if int(x * 10) % 3 else Color(0.96, 0.80, 0.16)) if f > 0 else b.quad("cloth", Vector3(x + 0.65, yy + 2.0, Z + 2.43), Vector3(x + 0.03, yy + 1.9, Z + 2.39), Vector3(x + 0.03, yy + 4.15, Z + 2.39), Vector3(x + 0.63, yy + 4.0, Z + 2.43), red if int(x * 10) % 3 else Color(0.96, 0.80, 0.16))
	# the desk, chairs for waiting, pictures
	b.box("wood", Vector3(1.6, 0.52, -3.5), Vector3(3.0, 1.04, 0.7), Color(0.30, 0.19, 0.11), "fblrt"); b.box("gloss", Vector3(1.6, 1.06, -3.5), Vector3(3.2, 0.05, 0.85), white, "fblrtd"); Tales.solid(S, Vector3(1.6, 0.55, -3.5), Vector3(3.2, 1.1, 0.85)); b.box("gloss", Vector3(0.7, 1.26, -3.5), Vector3(0.50, 0.32, 0.03), Color(0.05, 0.05, 0.06), "fblrt")
	for i in 3: b.box("fabric", Vector3(6.6, 0.26, -3.9 + i * 0.72), Vector3(0.62, 0.52, 0.62), red, "fblrt"); b.box("fabric", Vector3(6.95, 0.60, -3.9 + i * 0.72), Vector3(0.14, 0.80, 0.62), deep, "fblrt")
	Tales.solid(S, Vector3(6.7, 0.35, -3.18), Vector3(0.9, 0.7, 2.1)); Tales.mesh(self, b, 420.0)
	_beacon = MeshInstance3D.new(); var bm := MeshBuilder.new(); bm.lathe("beacon", Vector3.ZERO, [Vector2(0, -0.1), Vector2(0.10, 0), Vector2(0, 0.12)], 8, Color(1, 0.12, 0.06)); _beacon.mesh = bm.commit(); _beacon.position = c + Vector3.UP * (top + 1.85); add_child(_beacon)
	OwnPlaces.text(_in, "ONE KEY. ONE ROAD. YOUR NAME ON THE PAPERS.", Vector3(1.6, 2.7, -Z + 0.27), 6.4, 0.30, red, 0.0, false)
	add_child(_in); var p := MeshBuilder.new(); p.lathe("gloss", Vector3.ZERO, [Vector2(2.6, 0), Vector2(2.6, 0.13), Vector2(2.52, 0.16), Vector2(0, 0.16)], 44, Color(0.16, 0.16, 0.18)); p.lathe("lampw", Vector3.ZERO, [Vector2(2.63, 0.05), Vector2(2.61, 0.09), Vector2(2.58, 0.05)], 44, Color(1.0, 0.45, 0.35)); _plate.position = Vector3(0.9, 0, 0.4); _in.add_child(_plate); Tales.mesh(_plate, p, 90.0); Tales.solid(S, Vector3(0.9, 0.6, 0.4), Vector3(3.2, 1.2, 3.2))
	var car := Vehicle.model("luxury", Color(0.72, 0.03, 0.04), false); car.position.y = 0.16; _plate.add_child(car); spot(Vector3(0.9, 0.2, 3.1), "Look at the red one on the plate", "rani" if Motors.CAT.has("rani") else Motors.CAT.keys().filter(func(k): return Motors.CAT[k][2] == "luxury")[0])
	for q in SHOWN: var k: String = Motors.CAT[q[0]][2]; var z: Vector3 = Vehicle.SPECS[k].size; var m := Vehicle.model(k, Tasks.PAINT[q[3]][1], false); m.transform = Transform3D(Basis(Vector3.UP, q[4]), Vector3(q[1], 0.02, q[2])); _in.add_child(m); Tales.solid(S, Vector3(q[1], 0.6, q[2]), Vector3(z.x * 0.9, 1.2, z.z * 0.86), Basis(Vector3.UP, q[4])); var d := Basis(Vector3.UP, q[4]) * Vector3(signf(-q[1]) * (z.x / 2 + 0.7), 0.2, 0); spot(Vector3(q[1], 0, q[2]) + d, "Look at the " + Motors.CAT[q[0]][0], q[0])
	var F := s.fair; man = _who(F, Vector3(1.9, 0, -4.15), 0.0, "man_formal", "talk"); _who(F, Vector3(-2.0, 0, 1.4), 1.3, "man_shirt", "look"); _who(F, Vector3(4.0, 0, -1.2), 2.6, "woman_salwar", "point"); F._voice(s, man, "Sit inside, sit! Sitting is free.|Petrol, battery or pedal, we have all three.|Red one? Everybody looks at the red one.")
	var t := Fair.Spot.new(); t.label = "Ask for the catalogue"; t.f = func(): main.motors.page(); t.hours = [9, 21]; t.position = Vector3(1.6, 0.2, -2.7); _in.add_child(t)
	for x in [-5.0, 0.9, 5.4]: var l := OmniLight3D.new(); l.position = Vector3(x, H - 0.7, 0.6); l.omni_range = 7.5; l.light_energy = 1.3; l.light_color = Color(1.0, 0.95, 0.88); l.shadow_enabled = false; _in.add_child(l); _lights.append(l)
func _stick(b: MeshBuilder, p: Vector3, q: Vector3, w: float) -> void: var d := (q - p).normalized(); b.xf = Transform3D(Basis(Quaternion(Vector3.UP, d)), (p + q) / 2); b.box("metal", Vector3.ZERO, Vector3(w, p.distance_to(q), w), Color(0.62, 0.20, 0.16) if w < 0.05 else Color(0.66, 0.66, 0.68), "fblr"); b.xf = Transform3D()
func spot(p: Vector3, label: String, id: String) -> void: var q := Fair.Spot.new(); q.label = label; q.hours = [9, 21]; q.f = func(): main.motors.model(id); q.position = p; _in.add_child(q)
func _who(F: Fair, p: Vector3, yaw: float, look: String, act: String) -> Interior.Person: var w := Basis(Vector3.UP, rotation.y) * p; var q := F._man(s, w.x, w.z, rotation.y + yaw, look, act); q.position.y = position.y + 0.01; return q
func _process(dt: float) -> void:
	_t += dt; var d: float = main.player.global_position.distance_to(global_position); _in.visible = d < 75.0; _beacon.visible = fmod(_t, 1.6) < 0.8
	if Life.closing() and DayNight.dark(): for q in s.folk: q.visible = false      # at home
	if _in.visible: _plate.rotation.y += dt * 0.22; var on: bool = d < 45.0 and (DayNight.dark() or d < 16.0); for l in _lights: l.visible = on
