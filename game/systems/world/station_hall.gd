class_name StationHall extends Fair.Site
## The hall of a big station: iron trusses, a high roof of tin with strips of glass through which the sun falls on the platform, red and white
## edges, pillars with yellow and black bands. And the people of a platform: waiting, walking, sitting on their bags, porters and a tea seller.
const BLUE := Color(0.24, 0.34, 0.42)
const LOOK := ["man_shirt", "woman_sari", "man_veshti", "woman_kurta", "man_tee", "woman_elder", "woman_salwar", "man_lungi", "man_formal", "woman_tee"]
static func _beam(b: MeshBuilder, p: Vector3, q: Vector3, w: float, col := BLUE) -> void:
	var d := (q - p); var l := d.length(); d /= l; var up := Vector3.FORWARD if absf(d.z) < 0.9 else Vector3.UP; var x := up.cross(d).normalized(); var keep := b.xf
	b.xf = keep * Transform3D(Basis(x, d, x.cross(d)), (p + q) / 2); b.box("paint", Vector3.ZERO, Vector3(w, l, w), col, "fblr"); b.xf = keep
static func _sheet(b: MeshBuilder, m: String, p: Array, col: Color) -> void: b.quad(m, p[0], p[1], p[2], p[3], col); if m != "pane": b.quad(m, p[3], p[2], p[1], p[0], col.darkened(0.25))
## One piece of 12 m. u counts from the middle of the platform away from the track; the track lies at u = -4.7.
static func roof(b: MeshBuilder, on: float, L2: float, h: float, first: bool, last: bool) -> void:
	var E := 3.7; var I := -6.5; var R := -1.2; var eo := h + 5.0; var top := h + 7.3; var at := func(u: float, y: float, z: float) -> Vector3: return Vector3(on * u, y, z)
	var n := 8
	for i in n:      # two sheets of tin, then one of glass
		var z0 := -L2 / 2 + L2 * i / n; var z1 := z0 + L2 / n; var m := "pane" if i % 4 == 2 else "tin"; var c := Color(0.80, 0.90, 0.95, 0.22) if m == "pane" else Color(0.66, 0.68, 0.68).darkened(0.05 * (i % 3))
		for s in [[E, R], [I, R]]: var q := [at.call(s[0], eo, z0), at.call(s[0], eo, z1), at.call(s[1], top, z1), at.call(s[1], top, z0)]; _sheet(b, m, q, c)
	for z in [-L2 / 2 + 1.5, -L2 / 2 + 1.5 + L2 / 2]:      # the trusses stand on two rows of pillars
		for u in [-1.5, 2.5]:
			b.box("paint", at.call(u, h + 2.6, z), Vector3(0.24, 5.2, 0.24), BLUE, "fblr"); for k in 6: b.box("paint", at.call(u, h + 0.62 + k * 0.17, z), Vector3(0.27, 0.17, 0.27), Color(0.92, 0.72, 0.06) if k % 2 == 0 else Color(0.06, 0.06, 0.06), "fblr")
			b.box("tile", at.call(u, h + 0.22, z), Vector3(0.78, 0.44, 0.78), Color(0.50, 0.12, 0.08), "fblrt")
		_beam(b, at.call(I, eo - 0.06, z), at.call(E, eo - 0.06, z), 0.14); _beam(b, at.call(I, eo, z), at.call(R, top - 0.1, z), 0.14); _beam(b, at.call(E, eo, z), at.call(R, top - 0.1, z), 0.14); _beam(b, at.call(R, eo, z), at.call(R, top - 0.1, z), 0.10)
		for s in [[I, R], [E, R]]: for k in [0.33, 0.66]: var u := lerpf(s[0], s[1], k); var y := lerpf(eo, top, k) - 0.1; _beam(b, at.call(u, eo, z), at.call(u, y, z), 0.07); _beam(b, at.call(u, y, z), at.call(lerpf(s[0], s[1], k + 0.33), eo, z), 0.07)
	for u in [E, I]:      # the red and white edge
		for i in 16: b.box("paint", at.call(u, eo - 0.18, -L2 / 2 + L2 * (i + 0.5) / 16.0), Vector3(0.05, 0.62, L2 / 16.0), Color(0.72, 0.08, 0.07) if i % 2 else Color(0.92, 0.90, 0.86), "lr")
	for e in [[first, -L2 / 2], [last, L2 / 2]]:      # the open gable: boards up to the ridge
		if e[0]: for s in [[E, R], [I, R]]: _sheet(b, "tin", [at.call(s[0], eo - 0.4, e[1]), at.call(s[1], eo + 0.6, e[1]), at.call(s[1], top, e[1]), at.call(s[0], eo, e[1])], Color(0.62, 0.30, 0.20))
	b.box("paint", at.call(-0.5, h + 3.68, 0), Vector3(0.10, 0.10, L2), BLUE, "lrtd"); for z in [-3.0, 3.0]: b.box("bulb", at.call(-0.5, h + 3.60, z), Vector3(0.14, 0.06, 1.3), Color(0.95, 0.97, 1.0), "fblrd"); _beam(b, at.call(-0.5, h + 3.7, z), at.call(-0.5, eo, z), 0.04)

# --- the people --------------------------------------------------------------------------
var main: Node
var st: Dictionary                 # line, s, sd, off, h, len
var done := false
var _pace: Array = []              # [person, one end, the other end, where to]
static func make(m: Node, q: Dictionary, s: float) -> StationHall:
	var c := StationHall.new(); c.main = m; c.fair = m.fair; c.st = q.duplicate(); c.st.s = s; c.kind = "stand"; c.process_mode = Node.PROCESS_MODE_PAUSABLE; c.position = c._at(0.0, 0.0); c.r = 25.0; m.add_child(c); c._build(); return c
## Along the platform and across it, as a place in the world.
func _at(along: float, u: float) -> Vector3: var q := Hubs.at(st.L, st.s + along); return q[0] + Vector3.UP.cross(q[1]).normalized() * st.sd * (st.off + u) + Vector3.UP * (st.h + 0.03)
func _who(along: float, u: float, turn: float, look: String, act := "", tint := {}) -> Interior.Person:      # turn 0: looking at the track
	var w := _at(along, u); var d := _at(along, u - 1.0) - w; var m := fair._man(self, w.x - position.x, w.z - position.z, atan2(d.x, d.z) + turn, look, act, 0.0, tint); m.position.y = w.y - position.y; return m
func _build() -> void:
	var r_ := RandomNumberGenerator.new(); r_.seed = hash("%d %d" % [int(position.x), int(position.z)]); var N := clampi(int(Settings.v.npcs * 0.7), 8, 26); var k := 0
	for i in N:
		var a := -24.0 + 48.0 * (i + r_.randf() * 0.7) / N; var look: String = LOOK[(i * 3 + r_.randi() % 2) % LOOK.size()]
		if i % 4 == 3: var u := -0.6 + 0.9 * (k % 3); var m := _who(a, u, 0.0, look); m.pace = 0.95 + 0.12 * (k % 4); _pace.append([m, _at(-25.0, u) - position, _at(25.0, u) - position, k % 2]); k += 1
		else: _who(a, -2.0 + r_.randf_range(0.0, 0.5) if i % 2 == 0 else r_.randf_range(0.2, 1.0), r_.randf_range(-0.7, 0.7), look, ["look", "phone", "", "talk", "look", "film"][i % 6])
		await get_tree().process_frame; if not is_inside_tree() or is_queued_for_deletion(): return
	for i in 2: var m := _who(-10.0 + 21.0 * i, -0.2, 0.4, "man_work", "", {"top": Color(0.70, 0.08, 0.06), "bottom": Color(0.85, 0.82, 0.74)}); m.rig.hold("bag"); m.pace = 1.25; _pace.append([m, _at(-22.0, -0.2) - position, _at(22.0, -0.2) - position, i])      # porters in red
	var b := MeshBuilder.new(); var w := _at(6.0, 2.1); var d := _at(6.0, 1.1) - w; var yaw := atan2(d.x, d.z); b.xf = Transform3D(Basis(Vector3.UP, yaw), w - position); StandCrowd.cart(b, Color(0.78, 0.10, 0.09)); b.xf = Transform3D(); fair._mesh(self, b)
	var man := _who(6.0, 2.85, 0.0, "man_shirt"); fair._voice(self, man, "Tea, tea, hot tea!|Tea! Coffee! Samosa!|Water bottle, cold water!|Hot vada, two for twenty five!")
	var sp := Fair.Spot.new(); sp.label = "Buy tea and snacks"; sp.f = (func(): main.store.open(["tea"], "Platform stall")); sp.position = _at(6.0, 1.0) - position; add_child(sp); done = true
func _process(dt: float) -> void:
	super(dt)
	if visible: for q in _pace: if is_instance_valid(q[0]) and q[0].go == Vector3.INF: q[3] = 1 - q[3]; q[0].go = q[1 + q[3]]
