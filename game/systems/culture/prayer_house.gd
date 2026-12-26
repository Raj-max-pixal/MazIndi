class_name PrayerHouse extends Node3D
## A church, a mosque or a gurdwara you walk into: the yard with its rack for shoes, the hall with quiet visitors, a festival day with food for everybody.
## Made like the temple: worked out beside the game when you come near. The names are invented; nothing here copies a real house. Whatever is played from it is our own soft sound, never a recited prayer.
const NAMES := {
	"church": {"Tamil Nadu": ["நல்ல மேய்ப்பர் ஆலயம்", "Good Shepherd Church"], "Puducherry": ["நல்ல மேய்ப்பர் ஆலயம்", "Good Shepherd Church"], "Kerala": ["സമാധാന മാതാ പള്ളി", "Our Lady of Peace Church"], "Karnataka": ["ಶಾಂತಿ ದೇವಾಲಯ", "Church of Peace"], "Andhra Pradesh": ["శాంతి దేవాలయం", "Church of Peace"], "Telangana": ["శాంతి దేవాలయం", "Church of Peace"], "": ["शांति गिरजाघर", "Church of Peace"]},
	"mosque": {"Tamil Nadu": ["அமைதிப் பள்ளிவாசல்", "Mosque of Peace"], "Puducherry": ["அமைதிப் பள்ளிவாசல்", "Mosque of Peace"], "Kerala": ["സമാധാന മസ്ജിദ്", "Mosque of Peace"], "Karnataka": ["ಶಾಂತಿ ಮಸೀದಿ", "Mosque of Peace"], "Andhra Pradesh": ["శాంతి మసీదు", "Mosque of Peace"], "Telangana": ["శాంతి మసీదు", "Mosque of Peace"], "": ["अमन मस्जिद", "Mosque of Peace"]},
	"gurdwara": {"": ["गुरुद्वारा सेवा साहिब", "Gurdwara Seva Sahib"], "Punjab": ["ਗੁਰਦੁਆਰਾ ਸੇਵਾ ਸਾਹਿਬ", "Gurdwara Seva Sahib"]}}
const NORTH := ["Punjab", "Haryana", "Delhi", "Chandigarh", "Uttar Pradesh", "Uttarakhand", "Himachal Pradesh", "Rajasthan", "Jammu and Kashmir", "Ladakh", "Madhya Pradesh"]
const FEAST := {"church": "Christmas", "mosque": "Eid"}
const CALLS := [5.1, 12.75, 16.5, 18.6, 20.1]      # the five times of the mosque
const STROKES := [6.5, 12.0, 18.0]                 # the bell of the church
const HH := 5.2
static var off := false                            # shoes stand on the rack
static var _still := {}
var F: Fair
var s: Fair.Site
var main: Node
var kind := "church"
var local := ""
var name_ := ""
var top := 0.0
var down := 1.0
var stage := 0                      # 0 far, 1 being worked out, 2 stands
var solids: Array = []
var b: MeshBuilder                  # outside
var h: MeshBuilder                  # under the roof
var keeper: Interior.Person
var elder: Interior.Person
var _lamps: Array = []              # coloured lights in the windows and on strings: [place, colour, size]
var _job := -1
var _busy := false
var _told := 0.0
var _hour := -1.0
var _party: Node3D
var _bar := CollisionShape3D.new()
var _rack: MeshInstance3D
var _shoe: Fair.Spot
var _snd := AudioStreamPlayer3D.new()

static func book() -> Dictionary: return GameState.more.get_or_add("prayer", {"gave": 0, "quiet": -1, "meal": -1, "help": -1, "talk": 0})
static func make(F_: Fair, s_: Fair.Site) -> void: var c := PrayerHouse.new(); c.F = F_; c.s = s_; c.main = F_.main; c.kind = s_.kind; c.name = "house"; s_.add_child(c); c._plan()
static func here(m: Node, k: String) -> PrayerHouse: var q: Fair.Site = m.fair.site(k); return q.get_node_or_null("house") if q else null
func at(x: float, z: float, y := 0.0) -> Vector3: return global_transform * Vector3(x, y, z)
func face(a: float) -> float: return wrapf(global_rotation.y + a, -PI, PI)
func inside(p: Vector3) -> bool: var q := global_transform.affine_inverse() * p; return absf(q.x) < 6.2 and q.z > -12.6 and q.z < 3.2 and q.y > -1.0 and q.y < 8.0
func festive() -> bool: return FEAST.has(kind) and F.today() == FEAST[kind]
func covers() -> bool: return kind == "gurdwara"

func _plan() -> void:
	var P := World.P; var N: Dictionary = NAMES[kind]; var q: Array = N.get(P.head.state, N[""]); local = q[0]; name_ = q[1]; var o := s.position; var yaw := PI / 2      # from India one prays towards the west: the wall of the mosque with the niche stands there
	if kind != "mosque": var e := P.nearest(o, 8, 3); if e[0] >= 0: var a: Array = P.along(e[0], e[1]); yaw = atan2(a[0].x - o.x, a[0].z - o.z)
	rotation.y = yaw; var B := Basis(Vector3.UP, yaw); var hi := -INF; for x in range(-9, 10, 3): for z in range(-13, 13, 3): var v := B * Vector3(x, 0, z); hi = maxf(hi, P.height(o.x + v.x, o.z + v.z) - o.y)
	top = hi + 0.16; position.y = top; var g := INF; for x in [-2.0, 0.0, 2.0]: var v := B * Vector3(x, 0, 13.5); g = minf(g, P.height(o.x + v.x, o.z + v.z) - o.y)
	down = maxf(0.16, top - g); s.name_ = name_; _snd.unit_size = 6.0; _snd.max_distance = 110.0; _snd.position = Vector3(0, 6.0, 0.0); add_child(_snd)

# --- shape -------------------------------------------------------------------------------------------------------
func solid(c: Vector3, z: Vector3) -> void: solids.append([c, z])
## How high an opening of width w and height hi is at x, round or pointed.
static func bow(x: float, w: float, hi: float, sharp: bool) -> float:
	var t := clampf(absf(x) / (w / 2), 0.0, 1.0); return hi - w * 0.5 + (w * 0.5 * sqrt(1.0 - t * t) if not sharp else w * 0.62 * (1.0 - pow(t, 1.7)) - w * 0.12)
## A filled arch standing on p, looking along +z of the builder.
func leaf(m: MeshBuilder, mat: String, p: Vector3, w: float, hi: float, c: Color, sharp := false, n := 12, low := Color(0, 0, 0, 0)) -> void:
	for i in n: var x0 := -w / 2 + w * i / n; var x1 := -w / 2 + w * (i + 1) / n; m.quad(mat, p + Vector3(x0, 0, 0), p + Vector3(x1, 0, 0), p + Vector3(x1, maxf(0.02, bow(x1, w, hi, sharp)), 0), p + Vector3(x0, maxf(0.02, bow(x0, w, hi, sharp)), 0), c, low)
## The border round it, r wide and d deep.
func rim(m: MeshBuilder, mat: String, p: Vector3, w: float, hi: float, r: float, d: float, c: Color, sharp := false, n := 14) -> void:
	for sx in [-1.0, 1.0]: m.box(mat, p + Vector3(sx * (w + r) / 2, (hi - w / 2) / 2, 0), Vector3(r, hi - w / 2, d), c, "flr")
	for i in n:
		var x0 := -w / 2 + w * i / n; var x1 := -w / 2 + w * (i + 1) / n; var k := 1.0 + 2.0 * r / w; var a := p + Vector3(x0, bow(x0, w, hi, sharp), d / 2); var e := p + Vector3(x1, bow(x1, w, hi, sharp), d / 2); var a1 := p + Vector3(x0 * k, bow(x0, w, hi, sharp) + r * (0.35 + 0.65 * (1.0 - absf(x0) / (w / 2))), d / 2); var e1 := p + Vector3(x1 * k, bow(x1, w, hi, sharp) + r * (0.35 + 0.65 * (1.0 - absf(x1) / (w / 2))), d / 2); var z := Vector3(0, 0, d)
		m.quad(mat, a, e, e1, a1, c); m.quad(mat, a1, e1, e1 - z, a1 - z, c.lightened(0.05)); m.quad(mat, a - z, e - z, e, a, c.darkened(0.25))
## Wall with a doorway in it, seen from both sides.
func _front(m0: String, z: float, w: float, hi: float, dw: float, dh: float, c: Color, ci: Color, sharp: bool) -> void:
	for sx in [-1.0, 1.0]: var q := (w - dw) / 2; b.box(m0, Vector3(sx * (dw + q) / 2, hi / 2, z), Vector3(q, hi, 0.30), c, "flr", true); h.box(m0, Vector3(sx * (dw + q) / 2, hi / 2, z - 0.01), Vector3(q, hi, 0.30), ci, "b"); solid(Vector3(sx * (dw + q) / 2, hi / 2, z), Vector3(q, hi, 0.3))
	var n := 14; for i in n: var x := -dw / 2 + dw * (i + 0.5) / n; var y := bow(x, dw, dh, sharp); b.box(m0, Vector3(x, (y + hi) / 2, z), Vector3(dw / n, hi - y, 0.30), c, "fd"); h.box(m0, Vector3(x, (y + hi) / 2, z - 0.01), Vector3(dw / n, hi - y, 0.30), ci, "b")
	solid(Vector3(0, (dh + hi) / 2, z), Vector3(dw, hi - dh, 0.3)); rim(b, m0, Vector3(0, 0, z + 0.17), dw, dh, 0.20, 0.10, c.lightened(0.1) if kind != "church" else Color(0.86, 0.72, 0.36), sharp)
func _geometry() -> void:
	b = MeshBuilder.new(); h = MeshBuilder.new(); var g := RandomNumberGenerator.new(); g.seed = hash(name_ + str(s.position)); var W: Color = {"church": Color(0.95, 0.94, 0.90), "mosque": Color(0.93, 0.95, 0.91), "gurdwara": Color(0.97, 0.96, 0.93)}[kind]; var A: Color = {"church": Color(0.30, 0.46, 0.66), "mosque": Color(0.10, 0.42, 0.26), "gurdwara": Color(0.94, 0.66, 0.14)}[kind]; var fl := "templestone" if kind != "gurdwara" else "marble"
	# floor on a low wall, yard and steps
	b.box(fl, Vector3(0, -1.75, 7.6), Vector3(17.4, 3.5, 9.2), Color(0.78, 0.75, 0.70), "flrt"); b.box(fl, Vector3(0, -1.75, -4.9), Vector3(17.4, 3.5, 15.8), Color(0.72, 0.70, 0.66), "blrt"); solid(Vector3(0, -1.75, -0.35), Vector3(17.4, 3.5, 25.1)); var n := int(ceil(down / 0.16)); for i in n: b.box(fl, Vector3(0, -0.16 * (i + 1) - 0.6, 12.2 + 0.32 * (i + 0.5)), Vector3(4.6, 1.2, 0.32), Color(0.84, 0.82, 0.77) if i % 2 else Color(0.76, 0.74, 0.69), "flrt")
	# low wall with a gate
	for q in [[-5.4, 12.0, 6.4, 0.3], [5.4, 12.0, 6.4, 0.3], [-8.55, -0.4, 0.3, 24.8], [8.55, -0.4, 0.3, 24.8], [0.0, -12.8, 17.2, 0.3]]:
		var p := Vector3(q[0], 0.6, q[1]); var z := Vector3(q[2], 1.2, q[3]); b.box("plaster", p, z, W, "fblr", true); b.box("plaster", p + Vector3(0, 0.65, 0), z * Vector3(1, 0, 1) + Vector3(0.12, 0.10, 0.12), A, "fblrtd"); solid(p + Vector3(0, 0.3, 0), z + Vector3(0, 0.6, 0))
	for sx in [-1.0, 1.0]: b.box("plaster", Vector3(sx * 2.0, 1.35, 12.0), Vector3(0.55, 2.7, 0.55), W, "fblr", true); b.box("plaster", Vector3(sx * 2.0, 2.76, 12.0), Vector3(0.72, 0.14, 0.72), A, "fblrtd"); b.lathe("gloss", Vector3(sx * 2.0, 2.83, 12.0), [Vector2(0.10, 0), Vector2(0.17, 0.12), Vector2(0.10, 0.30), Vector2(0, 0.34)], 12, Color(0.98, 0.95, 0.86))
	b.box("signpaint", Vector3(-5.2, 1.75, 12.0), Vector3(5.2, 1.15, 0.10), A.darkened(0.35), "fblrtd"); b.box("gold", Vector3(-5.2, 1.75, 11.99), Vector3(5.34, 1.29, 0.07), Color.WHITE, "flrtd")
	# hall: walls, windows, floor, ceiling
	var ic := W.darkened(0.06); for sx in [-1.0, 1.0]: b.box("plaster", Vector3(sx * 6.15, HH / 2, -4.7), Vector3(0.3, HH, 15.4), W, "lr", true); h.box("plaster", Vector3(sx * 6.13, HH / 2, -4.7), Vector3(0.3, HH, 15.4), ic, "l" if sx > 0 else "r", true); solid(Vector3(sx * 6.15, HH / 2, -4.7), Vector3(0.3, HH, 15.4))
	b.box("plaster", Vector3(0, HH / 2, -12.4), Vector3(12.6, HH, 0.3), W, "b", true); h.box("plaster", Vector3(0, HH / 2, -12.4), Vector3(12.6, HH, 0.3), ic, "f", true); solid(Vector3(0, HH / 2, -12.4), Vector3(12.6, HH, 0.3))
	for sx in [-1.0, 1.0]: for i in 4: _window(sx, -10.6 + i * 3.6, A, i)
	h.box(fl if kind != "church" else "tile", Vector3(0, 0.0, -4.7), Vector3(12.0, 0.03, 15.4), Color(0.86, 0.83, 0.76), "t"); h.box("plaster", Vector3(0, HH, -4.7), Vector3(12.2, 0.1, 15.4), ic.lightened(0.02), "d"); for i in 5: h.box("wood" if kind == "church" else "plaster", Vector3(0, HH - 0.12, -11.4 + i * 3.4), Vector3(12.0, 0.24, 0.22), Color(0.42, 0.28, 0.17) if kind == "church" else W, "fbd")
	solid(Vector3(0, HH + 0.15, -4.7), Vector3(12.6, 0.3, 15.6)); _rack_(b, g)
	match kind:
		"church": _church(W, A)
		"mosque": _mosque(W, A, g)
		_: _gurdwara(W, A, g)
func _rack_(m: MeshBuilder, g: RandomNumberGenerator) -> void:
	var o := Vector3(4.9, 0, 3.55); for i in 3: m.box("wood", o + Vector3(0, 0.14 + i * 0.34, 0), Vector3(2.0, 0.04, 0.36), Color(0.46, 0.30, 0.17), "fblrtd")
	for x in [-1.0, 1.0]: m.box("wood", o + Vector3(x, 0.48, 0), Vector3(0.05, 0.96, 0.36), Color(0.40, 0.26, 0.15), "fblrt")
	for i in 3: for j in 7: if g.randf() < 0.7 and not (i == 2 and j == 3): TempleSite._pair(m, o + Vector3(-0.84 + j * 0.28, 0.165 + i * 0.34, 0.02), [Color(0.12, 0.10, 0.09), Color(0.45, 0.25, 0.12), Color(0.12, 0.25, 0.60), Color(0.72, 0.12, 0.14)][g.randi() % 4])
	solid(o + Vector3(0, 0.5, 0), Vector3(2.05, 1.0, 0.4))
func _window(sx: float, z: float, A: Color, i: int) -> void:
	var sharp := kind != "church"; var k := Transform3D(Basis(Vector3.UP, sx * PI / 2), Vector3(sx * 6.31, 1.3, z)); b.xf = k; leaf(b, "glass", Vector3.ZERO, 1.3, 2.7, Color(0.36, 0.42, 0.46), sharp); rim(b, "plaster", Vector3.ZERO, 1.3, 2.7, 0.14, 0.12, A, sharp); b.xf = Transform3D()
	k = Transform3D(Basis(Vector3.UP, -sx * PI / 2), Vector3(sx * 5.97, 1.3, z)); h.xf = k
	if kind == "church":      # small panes in clear colours
		var C := [Color(0.86, 0.24, 0.18), Color(0.96, 0.74, 0.20), Color(0.20, 0.46, 0.78), Color(0.24, 0.62, 0.36), Color(0.92, 0.90, 0.80), Color(0.52, 0.28, 0.66)]
		for x in 6: for y in 11: var x0 := -0.65 + x * 0.2167; var y0 := y * 0.245; var hi := minf(bow(x0, 1.3, 2.7, false), bow(x0 + 0.2167, 1.3, 2.7, false)); if y0 + 0.05 < hi: h.quad("daylight", Vector3(x0 + 0.012, y0 + 0.012, 0), Vector3(x0 + 0.205, y0 + 0.012, 0), Vector3(x0 + 0.205, minf(y0 + 0.233, hi), 0), Vector3(x0 + 0.012, minf(y0 + 0.233, hi), 0), (C[(mini(x, 5 - x) * 2 + y + i) % 6] as Color) * 0.62)
		h.box("flat", Vector3(0, 1.0, -0.01), Vector3(1.3, 2.0, 0.01), Color(0.07, 0.07, 0.08), "f"); leaf(h, "flat", Vector3(0, 0, -0.008), 1.3, 2.7, Color(0.07, 0.07, 0.08))
	else:
		leaf(h, "daylight", Vector3.ZERO, 1.3, 2.7, Color(0.62, 0.66, 0.62), true); for q in range(-2, 3): h.box("wood", Vector3(q * 0.22, 0.95, 0.02), Vector3(0.03, 1.9, 0.03), A.darkened(0.2), "flr")
		for y in 4: h.box("wood", Vector3(0, 0.4 + y * 0.45, 0.02), Vector3(1.3, 0.03, 0.03), A.darkened(0.2), "ftd")
	rim(h, "plaster", Vector3(0, 0, 0.02), 1.3, 2.7, 0.12, 0.08, A.lightened(0.25), sharp); h.xf = Transform3D()
func _cross(m: MeshBuilder, mat: String, p: Vector3, z: float, c: Color) -> void: m.box(mat, p + Vector3(0, 0.5, 0) * z, Vector3(0.10, 1.0, 0.09) * z, c, "fblrtd"); m.box(mat, p + Vector3(0, 0.68, 0) * z, Vector3(0.62, 0.10, 0.09) * z, c, "fblrtd")
func _church(W: Color, A: Color) -> void:
	# front with a stepped gable, a tower on one side, tiled roof
	_front("plaster", 3.0, 12.6, HH + 0.4, 2.2, 3.4, W, W.darkened(0.06), false); for i in 9: var t := i / 9.0; var w := 12.6 * (1.0 - t) * (1.0 - 0.10 * sin(t * PI)); b.box("plaster", Vector3(0, HH + 0.4 + i * 0.42 + 0.21, 3.0), Vector3(maxf(0.9, w), 0.42, 0.34), W, "fblrt")
	b.box("plaster", Vector3(0, HH + 0.45, 3.06), Vector3(12.9, 0.18, 0.46), A, "fblrtd"); _cross(b, "gold", Vector3(0, HH + 4.15, 3.0), 1.5, Color.WHITE); b.xf = Transform3D(Basis(), Vector3(0, HH + 1.5, 3.20)); leaf(b, "glass", Vector3(0, -0.4, 0), 1.5, 1.5, Color(0.30, 0.40, 0.60)); rim(b, "plaster", Vector3(0, -0.4, 0), 1.5, 1.5, 0.16, 0.12, A); b.xf = Transform3D()
	for sx in [-1.0, 1.0]: b.quad("rooftile", Vector3(sx * 6.6, HH - 0.1, 2.9) if sx > 0 else Vector3(sx * 6.6, HH - 0.1, -12.7), Vector3(sx * 6.6, HH - 0.1, -12.7) if sx > 0 else Vector3(sx * 6.6, HH - 0.1, 2.9), Vector3(0, HH + 3.4, -12.7) if sx > 0 else Vector3(0, HH + 3.4, 2.9), Vector3(0, HH + 3.4, 2.9) if sx > 0 else Vector3(0, HH + 3.4, -12.7), Color(0.74, 0.38, 0.26))
	b.quad("plaster", Vector3(6.3, HH, -12.55), Vector3(-6.3, HH, -12.55), Vector3(-0.05, HH + 3.4, -12.55), Vector3(0.05, HH + 3.4, -12.55), W); for sx in [-1.0, 1.0]: for x in [3.6]: b.box("plaster", Vector3(sx * x, HH / 2, 3.2), Vector3(0.4, HH, 0.16), A.lightened(0.45), "flrt")
	var t0 := Vector3(-7.25, 0, 1.6); b.box("plaster", t0 + Vector3(0, 4.6, 0), Vector3(2.0, 9.2, 2.6), W, "fblr", true); solid(t0 + Vector3(0, 4.6, 0), Vector3(2.0, 9.2, 2.6)); for y in [3.4, 6.6, 9.2]: b.box("plaster", t0 + Vector3(0, y, 0), Vector3(2.24, 0.18, 2.84), A, "fblrtd")
	b.taper("rooftile", 9.3, 12.2, 2.3, 2.9, 0.2, 0.2, Color(0.74, 0.38, 0.26)) if false else _spire(t0 + Vector3(0, 9.3, 0), Color(0.70, 0.36, 0.25)); _cross(b, "gold", t0 + Vector3(0, 12.1, 0), 0.9, Color.WHITE); b.xf = Transform3D(Basis(), t0 + Vector3(0, 7.0, 1.32)); leaf(b, "flat", Vector3.ZERO, 1.1, 1.8, Color(0.08, 0.08, 0.10)); b.xf = Transform3D(); TempleSite._bell(b, t0 + Vector3(0, 8.6, 1.40), 1.2)
	# benches left and right of the way, altar with flowers, candles, the plain cross
	for i in 6: for sx in [-1.0, 1.0]: _pew(Vector3(sx * 3.1, 0, 0.6 - i * 1.35))
	h.box("marble", Vector3(0, 0.12, -10.6), Vector3(11.8, 0.24, 3.2), Color(0.88, 0.86, 0.82), "ft"); h.box("marble", Vector3(0, 0.04, -8.85), Vector3(11.8, 0.10, 0.4), Color(0.84, 0.82, 0.78), "ft"); solid(Vector3(0, 0.12, -10.6), Vector3(11.8, 0.24, 3.2)); h.box("marble", Vector3(0, 0.72, -10.6), Vector3(2.6, 0.96, 0.9), Color(0.94, 0.92, 0.88), "fblr"); h.box("cloth", Vector3(0, 1.22, -10.6), Vector3(2.8, 0.05, 1.0), Color(0.97, 0.96, 0.93), "fblrt"); h.box("cloth", Vector3(0, 0.95, -10.12), Vector3(0.7, 0.55, 0.02), A.darkened(0.1), "f"); solid(Vector3(0, 0.7, -10.6), Vector3(2.8, 1.2, 1.0)); _cross(h, "gold", Vector3(0, 0.78, -10.1), 0.34, Color.WHITE)
	h.xf = Transform3D(Basis(), Vector3(0, 0.6, -12.22)); leaf(h, "plaster", Vector3.ZERO, 3.6, 4.2, Color(0.60, 0.72, 0.86), false, 18, Color(0.90, 0.92, 0.94)); rim(h, "gold", Vector3(0, 0, 0.05), 3.6, 4.2, 0.14, 0.10, Color.WHITE); h.xf = Transform3D(); _cross(h, "wood", Vector3(0, 1.75, -12.05), 2.1, Color(0.36, 0.22, 0.12))
	for sx in [-1.0, 1.0]:
		for i in 3: var p := Vector3(sx * (0.55 + i * 0.28), 1.25, -10.6); h.lathe("gold", p, [Vector2(0.07, 0), Vector2(0.02, 0.04), Vector2(0.02, 0.16), Vector2(0.05, 0.19)], 9, Color.WHITE); h.lathe("gloss", p + Vector3(0, 0.19, 0), [Vector2(0.022, 0), Vector2(0.022, 0.22 - i * 0.04), Vector2(0, 0.225 - i * 0.04)], 8, Color(0.98, 0.96, 0.88)); TempleKit.flame(h, p + Vector3(0, 0.41 - i * 0.04, 0), 0.8)
		h.lathe("gloss", Vector3(sx * 2.4, 0.24, -10.9), [Vector2(0.16, 0), Vector2(0.24, 0.35), Vector2(0.15, 0.62), Vector2(0.20, 0.70)], 14, Color(0.93, 0.93, 0.95)); for i in 16: TempleKit._ball(h, Vector3(sx * 2.4 + cos(i * 2.4) * 0.05 * sqrt(i), 1.02 + 0.24 * (1.0 - i / 16.0), -10.9 + sin(i * 2.4) * 0.05 * sqrt(i)), Vector3.ONE * 0.055, [Color(0.97, 0.96, 0.92), Color(0.92, 0.55, 0.62), Color(0.97, 0.85, 0.40)][i % 3], 7)
	h.box("wood", Vector3(-4.2, 0.85, -9.6), Vector3(0.7, 1.22, 0.5), Color(0.40, 0.25, 0.14), "fblrt"); h.box("wood", Vector3(-4.2, 1.50, -9.55), Vector3(0.8, 0.05, 0.6), Color(0.46, 0.29, 0.16), "fblrtd"); solid(Vector3(-4.2, 0.8, -9.6), Vector3(0.7, 1.5, 0.5))
	# the stand where everybody lights a candle
	h.box("metal", Vector3(4.6, 0.80, -8.2), Vector3(1.5, 0.05, 0.6), Color(0.35, 0.33, 0.30), "fblrtd"); for x in [-0.68, 0.68]: h.box("metal", Vector3(4.6 + x, 0.4, -8.2), Vector3(0.05, 0.8, 0.5), Color(0.30, 0.28, 0.26), "fblr")
	for i in 14: var p := Vector3(4.0 + (i % 7) * 0.2, 0.83, -8.35 + (i / 7) * 0.26); h.lathe("gloss", p, [Vector2(0.02, 0), Vector2(0.02, 0.08 + 0.03 * (i * 5 % 4)), Vector2(0, 0.085 + 0.03 * (i * 5 % 4))], 7, Color(0.98, 0.96, 0.88)); if i % 3 != 1: TempleKit.flame(h, p + Vector3(0, 0.08 + 0.03 * (i * 5 % 4), 0), 0.55)
	solid(Vector3(4.6, 0.5, -8.2), Vector3(1.5, 1.0, 0.6)); _box_(Vector3(1.9, 0, 2.2), A)
func _spire(p: Vector3, c: Color) -> void: for i in 4: var a := PI / 4 + i * PI / 2; var e := a + PI / 2; b.quad("rooftile", p + Vector3(cos(e) * 1.6, 0, sin(e) * 1.95), p + Vector3(cos(a) * 1.6, 0, sin(a) * 1.95), p + Vector3(cos(a) * 0.05, 2.9, sin(a) * 0.05), p + Vector3(cos(e) * 0.05, 2.9, sin(e) * 0.05), c)
func _pew(p: Vector3) -> void:
	var c := Color(0.48, 0.31, 0.18); h.box("wood", p + Vector3(0, 0.44, 0), Vector3(3.9, 0.05, 0.42), c, "fblrtd"); h.box("wood", p + Vector3(0, 0.76, 0.24), Vector3(3.9, 0.50, 0.04), c.lightened(0.04), "fblrt"); h.box("wood", p + Vector3(0, 0.18, 0.55), Vector3(3.7, 0.06, 0.20), Color(0.50, 0.16, 0.14), "fblrt")
	for x in [-1.93, 1.93]: h.box("wood", p + Vector3(x, 0.50, 0.06), Vector3(0.05, 1.0, 0.50), c.darkened(0.1), "fblrt")
	solid(p + Vector3(0, 0.5, 0.2), Vector3(3.95, 1.0, 0.14)); solid(p + Vector3(0, 0.22, 0.0), Vector3(3.95, 0.44, 0.3))
func _box_(p: Vector3, c: Color) -> void: h.box("paint", p + Vector3(0, 0.5, 0), Vector3(0.5, 1.0, 0.42), c, "fblrt"); h.box("gold", p + Vector3(0, 1.02, 0), Vector3(0.56, 0.05, 0.48), Color.WHITE, "fblrtd"); h.box("flat", p + Vector3(0, 1.05, 0), Vector3(0.26, 0.012, 0.04), Color(0.03, 0.02, 0.02), "t"); solid(p + Vector3(0, 0.5, 0), Vector3(0.55, 1.0, 0.45))
func _onion(m: MeshBuilder, mat: String, p: Vector3, r: float, c: Color, seg := 28) -> void:
	var P := []; for i in 15: var t := i / 14.0; P.append(Vector2(r * (0.90 + 0.16 * sin(t * PI * 1.15)) * pow(maxf(0.0, 1.0 - pow(t, 2.6)), 0.62), r * 1.45 * t))
	m.lathe(mat, p, P, seg, c); m.lathe("gold", p + Vector3(0, r * 1.42, 0), [Vector2(0.05, 0) * r, Vector2(0.11, 0.08) * r, Vector2(0.03, 0.18) * r, Vector2(0.07, 0.27) * r, Vector2(0.02, 0.36) * r, Vector2(0, 0.56) * r], 10, Color.WHITE)
func _mosque(W: Color, A: Color, g: RandomNumberGenerator) -> void:
	_front("plaster", 3.0, 12.6, HH + 0.3, 2.4, 3.6, W, W.darkened(0.06), true); for sx in [-1.0, 1.0]: b.xf = Transform3D(Basis(), Vector3(sx * 3.7, 0.0, 3.17)); leaf(b, "plaster", Vector3(0, 0.25, 0), 1.9, 3.3, A.lightened(0.55), true); rim(b, "plaster", Vector3(0, 0.25, 0.02), 1.9, 3.3, 0.16, 0.12, A, true); b.xf = Transform3D()
	b.box("plaster", Vector3(0, HH + 0.75, 3.0), Vector3(4.2, 1.1, 0.42), W, "fblrt"); b.box("plaster", Vector3(0, HH + 1.34, 3.0), Vector3(4.5, 0.12, 0.6), A, "fblrtd"); b.box("plaster", Vector3(0, HH + 0.22, 3.06), Vector3(12.9, 0.16, 0.5), A, "fblrtd"); b.box("plaster", Vector3(0, HH + 0.12, -4.7), Vector3(12.7, 0.24, 15.6), W.darkened(0.08), "blrt")
	for i in 22: var x := -6.15 + i * 0.586; if absf(x) > 2.2: b.xf = Transform3D(Basis(), Vector3(x, HH + 0.3, 3.0)); leaf(b, "wire", Vector3.ZERO, 0.44, 0.62, W, true, 6); b.xf = Transform3D()
	for sx in [-1.0, 1.0]: for i in 24: b.xf = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(sx * 6.25, HH + 0.24, 2.4 - i * 0.62)); leaf(b, "wire", Vector3.ZERO, 0.44, 0.62, W, true, 6)
	b.xf = Transform3D(); b.lathe("plaster", Vector3(0, HH + 0.2, -5.2), [Vector2(3.0, 0), Vector2(3.0, 0.9), Vector2(3.2, 1.0), Vector2(3.2, 1.12)], 28, W); _onion(b, "gloss", Vector3(0, HH + 1.3, -5.2), 2.9, Color(0.16, 0.50, 0.34), 32)
	for sx in [-1.0, 1.0]:
		var p := Vector3(sx * 7.1, 0, 2.6); b.lathe("plaster", p, [Vector2(0.80, 0), Vector2(0.80, 0.8), Vector2(0.62, 0.95), Vector2(0.56, 5.6), Vector2(0.90, 5.9), Vector2(0.92, 6.1), Vector2(0.50, 6.12), Vector2(0.46, 9.4), Vector2(0.74, 9.7), Vector2(0.76, 9.86), Vector2(0.40, 9.88), Vector2(0.38, 11.0)], 16, W); b.lathe("plaster", p + Vector3(0, 6.1, 0), [Vector2(0.94, 0), Vector2(0.94, 0.5)], 16, A.lightened(0.3)); _onion(b, "gloss", p + Vector3(0, 11.0, 0), 0.52, Color(0.16, 0.50, 0.34), 14); solid(p + Vector3(0, 5, 0), Vector3(1.5, 10, 1.5))
	# taps to wash hands, face and feet before prayer
	b.box("tile", Vector3(-6.9, 0.55, 8.2), Vector3(0.5, 1.1, 5.2), Color(0.55, 0.74, 0.70), "fblrt"); b.box("tile", Vector3(-6.1, 0.05, 8.2), Vector3(1.1, 0.10, 5.2), Color(0.70, 0.78, 0.74), "fblrt"); solid(Vector3(-6.9, 0.55, 8.2), Vector3(0.5, 1.1, 5.2)); for i in 5: b.box("metal", Vector3(-6.58, 0.72, 6.2 + i), Vector3(0.16, 0.04, 0.04), Color(0.8, 0.8, 0.82), "fblrtd"); b.box("tile", Vector3(-5.7, 0.2, 6.2 + i), Vector3(0.36, 0.40, 0.36), Color(0.62, 0.72, 0.68), "fblrt"); solid(Vector3(-5.7, 0.2, 6.2 + i), Vector3(0.36, 0.4, 0.36))
	# rows of prayer places in the carpet, all towards the west; the niche and the steps of the speaker
	for r in 8: for i in 13: var x := -5.4 + i * 0.9; var z := 1.6 - r * 1.42; h.quad("cloth", Vector3(x - 0.43, 0.022, z + 0.68), Vector3(x + 0.43, 0.022, z + 0.68), Vector3(x + 0.43, 0.022, z - 0.68), Vector3(x - 0.43, 0.022, z - 0.68), Color(0.46, 0.09, 0.11) if r % 2 == 0 else Color(0.40, 0.08, 0.10)); h.xf = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(x, 0.026, z + 0.55)); leaf(h, "cloth", Vector3.ZERO, 0.62, 1.12, Color(0.82, 0.68, 0.42), true, 6); leaf(h, "cloth", Vector3(0, 0.04, 0.003), 0.52, 1.00, Color(0.12, 0.30, 0.24), true, 6); h.xf = Transform3D()
	h.box("cloth", Vector3(0, 0.012, -4.7), Vector3(11.9, 0.012, 15.2), Color(0.36, 0.07, 0.09), "t"); h.xf = Transform3D(Basis(), Vector3(0, 0, -12.22)); leaf(h, "marble", Vector3.ZERO, 2.0, 3.6, Color(0.86, 0.90, 0.84), true, 16, Color(0.62, 0.74, 0.66)); rim(h, "marble", Vector3(0, 0, 0.05), 2.0, 3.6, 0.32, 0.16, A.lightened(0.1), true); rim(h, "gold", Vector3(0, 0, 0.10), 2.0, 3.6, 0.07, 0.14, Color.WHITE, true); for i in 6: for j in 8: h.box("tile", Vector3(-4.7 + i * 0.32, 0.4 + j * 0.32, 0.02), Vector3(0.30, 0.30, 0.02), [A.lightened(0.2), Color(0.90, 0.92, 0.86), Color(0.20, 0.44, 0.62)][(i + j) % 3], "f"); h.box("tile", Vector3(3.1 + i * 0.32, 0.4 + j * 0.32, 0.02), Vector3(0.30, 0.30, 0.02), [A.lightened(0.2), Color(0.90, 0.92, 0.86), Color(0.20, 0.44, 0.62)][(i + j) % 3], "f")
	h.xf = Transform3D(); for i in 4: h.box("wood", Vector3(1.95, 0.12 + i * 0.24, -10.6 - i * 0.32), Vector3(0.9, 0.24 + i * 0.0, 0.34 + 0.0), Color(0.44, 0.28, 0.16), "fblrt"); h.box("wood", Vector3(1.95, 0.12 + i * 0.12, -10.6 - i * 0.32), Vector3(0.88, 0.24 * (i + 1), 0.32), Color(0.40, 0.25, 0.14), "flr")
	solid(Vector3(1.95, 0.5, -11.2), Vector3(0.9, 1.0, 1.5)); for z in [-1.6, -6.4]: h.box("rail", Vector3(0, HH - 0.7, z), Vector3(0.02, 1.2, 0.02), Color(0.7, 0.6, 0.35), "fblr"); h.lathe("gold", Vector3(0, HH - 1.4, z), [Vector2(0.05, 0), Vector2(0.55, 0.06), Vector2(0.55, 0.10), Vector2(0.05, 0.12)], 18, Color.WHITE); for i in 8: h.lathe("room_light", Vector3(cos(i * TAU / 8) * 0.5, HH - 1.30, z + sin(i * TAU / 8) * 0.5), [Vector2(0.03, 0), Vector2(0.06, 0.08), Vector2(0.02, 0.16)], 7, Color(1.0, 0.86, 0.58))
	# the women's side behind a carved screen
	for i in 9: h.box("wood", Vector3(2.6, 0.7, 1.9 - i * 0.55), Vector3(0.05, 1.4, 0.06), Color(0.42, 0.27, 0.15), "fblr"); if i < 8: for y in 5: h.box("wood", Vector3(2.6, 0.25 + y * 0.26, 1.62 - i * 0.55), Vector3(0.03, 0.05, 0.5), Color(0.50, 0.33, 0.19), "lrtd")
	solid(Vector3(2.6, 0.7, -0.3), Vector3(0.1, 1.4, 4.5)); _box_(Vector3(-1.9, 0, 2.3), A); h.box("wood", Vector3(-5.7, 0.8, -3.0), Vector3(0.4, 1.6, 1.6), Color(0.40, 0.25, 0.14), "fblrt"); for y in 4: for i in 12: h.box("cloth", Vector3(-5.48, 0.25 + y * 0.38, -3.65 + i * 0.115), Vector3(0.05, 0.28, 0.085), [Color(0.12, 0.32, 0.22), Color(0.42, 0.12, 0.12), Color(0.14, 0.18, 0.36)][(i + y) % 3], "frt"); solid(Vector3(-5.7, 0.8, -3.0), Vector3(0.4, 1.6, 1.6))
func _gurdwara(W: Color, A: Color, g: RandomNumberGenerator) -> void:
	_front("marble", 3.0, 12.6, HH + 0.3, 2.4, 3.6, W, W.darkened(0.05), true); b.box("marble", Vector3(0, HH + 0.12, -4.7), Vector3(12.9, 0.24, 15.9), W, "fblrtd"); b.box("marble", Vector3(0, HH + 0.62, 3.0), Vector3(12.9, 0.76, 0.3), W, "fblrt"); for i in 16: b.box("gold", Vector3(-6.0 + i * 0.8, HH + 0.62, 3.16), Vector3(0.42, 0.42, 0.03), Color.WHITE, "f")
	for sx in [-1.0, 1.0]: for z in [2.2, -11.6]: var p := Vector3(sx * 5.4, HH + 0.24, z); for q in 4: b.lathe("marble", p + Vector3(cos(PI / 4 + q * PI / 2), 0, sin(PI / 4 + q * PI / 2)) * 0.62, [Vector2(0.08, 0), Vector2(0.06, 0.1), Vector2(0.06, 1.3), Vector2(0.10, 1.4)], 8, W); b.box("marble", p + Vector3(0, 1.46, 0), Vector3(1.4, 0.12, 1.4), W, "fblrtd"); _onion(b, "marble", p + Vector3(0, 1.52, 0), 0.62, W, 16)
	for sx in [-1.0, 1.0]: b.xf = Transform3D(Basis(), Vector3(sx * 3.7, 0.0, 3.17)); leaf(b, "marble", Vector3(0, 0.25, 0), 1.7, 3.2, Color(0.86, 0.90, 0.92), true); rim(b, "marble", Vector3(0, 0.25, 0.02), 1.7, 3.2, 0.14, 0.12, Color(0.92, 0.78, 0.50), true); b.xf = Transform3D()
	b.lathe("marble", Vector3(0, HH + 0.24, -5.0), [Vector2(2.5, 0), Vector2(2.5, 1.0), Vector2(2.75, 1.12), Vector2(2.75, 1.26)], 28, W); _onion(b, "gold", Vector3(0, HH + 1.4, -5.0), 2.4, Color.WHITE, 32)
	# the flag of the house on its tall wrapped pole
	var f := Vector3(6.6, 0, 8.6); b.box("marble", f + Vector3(0, 0.25, 0), Vector3(1.6, 0.5, 1.6), W, "fblrt"); b.lathe("cloth", f + Vector3(0, 0.5, 0), [Vector2(0.16, 0), Vector2(0.14, 6.0), Vector2(0.10, 11.0)], 12, Color(0.94, 0.52, 0.08)); b.lathe("metal", f + Vector3(0, 11.5, 0), [Vector2(0.03, 0), Vector2(0.10, 0.25), Vector2(0.03, 0.6), Vector2(0, 0.9)], 8, Color(0.85, 0.86, 0.90)); b.quad("wire", f + Vector3(0.1, 9.4, 0), f + Vector3(2.0, 10.1, 0.25), f + Vector3(2.0, 10.15, 0.25), f + Vector3(0.1, 11.0, 0), Color(0.95, 0.50, 0.05)); solid(f + Vector3(0, 0.8, 0), Vector3(1.6, 1.6, 1.6))
	# shallow water in front of the door for the feet; white sheets, one way to the front, the book under its canopy
	b.box("marble", Vector3(0, 0.02, 4.4), Vector3(2.8, 0.05, 1.1), Color(0.80, 0.86, 0.88), "fblrt"); b.box("gloss", Vector3(0, 0.05, 4.4), Vector3(2.6, 0.012, 0.9), Color(0.32, 0.52, 0.58), "t")
	for sx in [-1.0, 1.0]: h.box("linen", Vector3(sx * 3.4, 0.03, -3.6), Vector3(4.8, 0.03, 11.0), Color(0.96, 0.95, 0.92), "flrt")
	h.box("cloth", Vector3(0, 0.025, -3.6), Vector3(1.5, 0.02, 12.6), Color(0.62, 0.10, 0.14), "flrt"); var o := Vector3(0, 0, -10.6); h.box("marble", o + Vector3(0, 0.25, 0), Vector3(3.4, 0.5, 2.2), W, "fblrt"); solid(o + Vector3(0, 0.3, 0), Vector3(3.4, 0.6, 2.2)); for sx in [-1.0, 1.0]: for z in [-0.9, 0.9]: h.lathe("gold", o + Vector3(sx * 1.45, 0.5, z), [Vector2(0.09, 0), Vector2(0.05, 0.12), Vector2(0.05, 2.1), Vector2(0.10, 2.25)], 10, Color.WHITE)
	h.box("cloth", o + Vector3(0, 2.86, 0), Vector3(3.2, 0.18, 2.1), Color(0.10, 0.22, 0.56), "fblrtd"); for i in 24: h.box("gold", o + Vector3(-1.55 + i * 0.135, 2.70, 1.05), Vector3(0.10, 0.16, 0.02), Color.WHITE, "f"); _onion(h, "gold", o + Vector3(0, 2.95, 0), 0.55, Color.WHITE, 16)
	h.box("linen", o + Vector3(0, 0.66, 0.1), Vector3(1.9, 0.32, 1.1), Color(0.95, 0.94, 0.90), "fblrt", true); h.box("cloth", o + Vector3(0, 0.86, 0.1), Vector3(1.6, 0.10, 0.86), Color(0.92, 0.58, 0.10), "fblrt"); h.box("cloth", o + Vector3(0, 0.95, 0.1), Vector3(1.1, 0.12, 0.58), Color(0.12, 0.26, 0.60), "fblrt"); h.box("gold", o + Vector3(0, 0.94, 0.54), Vector3(1.1, 0.03, 0.02), Color.WHITE, "f")
	# the kitchen side: rows of mats and steel plates, pots as big as a child
	for r in 2: h.box("cloth", Vector3(4.0 + r * 1.2, 0.05, -2.6), Vector3(0.5, 0.02, 7.6), Color(0.70, 0.20, 0.18) if r else Color(0.20, 0.34, 0.60), "flrt"); for i in 7: h.lathe("metal", Vector3(4.55 + r * 0.05 + (r * 2 - 1) * 0.22, 0.06, 0.6 - i * 1.05), [Vector2(0.15, 0), Vector2(0.17, 0.025), Vector2(0.15, 0.015), Vector2(0, 0.012)], 14, Color(0.86, 0.87, 0.90)); TempleKit._ball(h, Vector3(4.55 + r * 0.05 + (r * 2 - 1) * 0.22, 0.08, 0.6 - i * 1.05), Vector3(0.07, 0.02, 0.06), Color(0.82, 0.60, 0.18), 8)
	for i in 3: h.lathe("metal", Vector3(5.2, 0.0, -8.0 - i * 0.95), [Vector2(0.30, 0), Vector2(0.42, 0.10), Vector2(0.44, 0.62), Vector2(0.38, 0.72), Vector2(0.36, 0.70), Vector2(0.36, 0.60), Vector2(0, 0.60)], 18, Color(0.80, 0.76, 0.68)); TempleKit._ball(h, Vector3(5.2, 0.58, -8.0 - i * 0.95), Vector3(0.35, 0.05, 0.35), [Color(0.80, 0.58, 0.16), Color(0.94, 0.92, 0.86), Color(0.52, 0.28, 0.12)][i], 12); solid(Vector3(5.2, 0.4, -8.0 - i * 0.95), Vector3(0.9, 0.8, 0.9))
	_box_(Vector3(-1.9, 0, 2.3), Color(0.12, 0.24, 0.56))

# --- it stands -----------------------------------------------------------------------------------------------------
func _raise() -> void:
	_show(b.commit(), 1); await get_tree().process_frame; if not is_inside_tree(): return
	_show(h.commit(), TempleSite.LAYER); await get_tree().process_frame; if not is_inside_tree(): return
	var rock := StaticBody3D.new(); rock.collision_layer = 16; rock.collision_mask = 0; add_child(rock); for q in solids: var cs := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = q[1]; cs.shape = x; cs.position = q[0]; rock.add_child(cs)
	var n: float = ceil(down / 0.16) * 0.32; var ramp := CollisionShape3D.new(); var rb := BoxShape3D.new(); rb.size = Vector3(4.8, 0.3, Vector2(n, down).length() + 0.3); ramp.shape = rb; var a := atan2(down, n); ramp.rotation.x = a; ramp.position = Vector3(0, -down / 2, 12.2 + n / 2) - Vector3(0, cos(a), sin(a)) * 0.15; rock.add_child(ramp)
	if kind != "church": var st := StaticBody3D.new(); st.collision_layer = 16; st.collision_mask = 0; var bx := BoxShape3D.new(); bx.size = Vector3(2.5, 2.4, 0.16); _bar.shape = bx; _bar.position = Vector3(0, 1.2, 2.95); st.add_child(_bar); add_child(st)
	for z in [-1.0, -8.4]: var l := OmniLight3D.new(); l.position = Vector3(0, 4.0, z); l.omni_range = 9.5; l.light_energy = 1.9; l.light_color = Color(1.0, 0.86, 0.66); l.distance_fade_enabled = true; l.distance_fade_begin = 40; l.distance_fade_length = 12; add_child(l)
	for q in [[local, 2.02, 4.9, 0.40], [name_, 1.48, 4.6, 0.28]]: var l := Label3D.new(); l.text = q[0]; l.font = Style.font(false, 700); l.font_size = 72; var w := l.font.get_string_size(q[0], 0, -1, 72).x; l.pixel_size = minf(q[3] / 72.0, q[2] / maxf(1.0, w)); l.position = Vector3(-5.2, q[1], 12.07); l.outline_size = 0; l.modulate = Color(1.0, 0.95, 0.78); l.double_sided = false; l.visibility_range_end = 70; add_child(l)
	_rack = MeshInstance3D.new(); _rack.position = Vector3(4.9, 0.845, 3.57); add_child(_rack); _mine(); await get_tree().process_frame; if not is_inside_tree(): return
	await _folk(); if not is_inside_tree(): return
	_spots(); b = null; h = null; solids.clear(); stage = 2; _busy = false
func _show(m: Mesh, layer: int) -> void: var q := MeshInstance3D.new(); q.mesh = m; q.layers = layer; q.visibility_range_end = 150 if layer == 1 else 70; add_child(q)
func _mine() -> void:
	if not is_instance_valid(_rack): return
	_rack.visible = off; if off: var m := MeshBuilder.new(); TempleSite._pair(m, Vector3.ZERO, Goods.info(GameState.worn.get("shoes", "sneaker")).get("c", Color.WHITE)); _rack.mesh = m.commit()

# --- people --------------------------------------------------------------------------------------------------------
const HATS := {"mosque": ["topi", "veil"], "gurdwara": ["turban", "veil"], "church": ["", ""]}
func _dress(look: String, n: String) -> Dictionary:
	var fem := look.begins_with("woman"); var w := People.who(look, hash(n), -1, {}); var hat: String = HATS[kind][1 if fem else 0]; if hat != "": w.h = hat; w.hc = Color(0.95, 0.95, 0.92) if hat == "topi" else People.TURBAN[hash(n) % People.TURBAN.size()]
	if fem and kind == "mosque": w.m = ""
	return {"who": w}
## Bodies that sit or stand still, for the rows: made once for each kind of house.
func _stills() -> Array:
	if _still.has(kind): return _still[kind]
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = 0.9; var L := {"church": [["man_shirt", "greet"], ["woman_sari", "greet"], ["man_formal", ""], ["woman_salwar", "greet"]], "mosque": [["man_kurta", ""], ["man_shirt", ""], ["man_lungi", ""], ["woman_salwar", ""]], "gurdwara": [["man_kurta", "greet"], ["man_shirt", ""], ["woman_salwar", ""], ["woman_kurta", "greet"]]}[kind] as Array; var o := []; var i := 0
	for q in L:
		var n := "%s %d" % [kind, i]; i += 1; var t := _dress(q[0], n); t["skin"] = Npc.SKINS[hash(n) % 4]; for k in Npc.LOOKS[q[0]]: t[k] = Npc.LOOKS[q[0]][k][hash(n + k) % Npc.LOOKS[q[0]][k].size()]
		var r := CharacterRig.make(q[0], t); r.act = q[1]; r.sit = 1; r.cross = 0 if kind == "church" else 1; add_child(r); for f in 30: r.animate(0.05)
		o.append(Chariot._freeze(r, m)); r.free(); await get_tree().process_frame; if not is_inside_tree(): return o
	_still[kind] = o; return o
func _folk() -> void:
	var S: Array = await _stills(); if S.size() < 4 or not is_inside_tree(): return
	var g := RandomNumberGenerator.new(); g.seed = hash(name_); var L := [[], [], [], []]; match kind:
		"church": for i in 6: for sx in [-1.0, 1.0]: for k in 3: if g.randf() < 0.42: L[g.randi() % 4].append(Transform3D(Basis(Vector3.UP, PI), Vector3(sx * (1.7 + k * 1.25 + g.randf() * 0.3), -0.36, 0.55 - i * 1.35)))
		"mosque":
			for r in 5: for i in 8: if g.randf() < (0.75 if r > 2 else 0.25): L[g.randi() % 3].append(Transform3D(Basis(Vector3.UP, PI + g.randf_range(-0.1, 0.1)), Vector3(-5.4 + i * 0.9, -0.79, 0.2 - r * 1.42 - 2.8)))
			for i in 4: if g.randf() < 0.7: L[3].append(Transform3D(Basis(Vector3.UP, PI), Vector3(3.6 + (i % 2) * 0.9, -0.79, 0.2 - (i / 2) * 1.42)))
		_:
			for i in 14: var sx := -1.0 if i % 2 else 1.0; L[g.randi() % 4].append(Transform3D(Basis(Vector3.UP, PI + g.randf_range(-0.2, 0.2)), Vector3(-1.4 - g.randf() * 4.0 if sx < 0 else 1.2 + g.randf() * 1.8, -0.78, -1.2 - (i / 2) * 1.05)))
			for i in 7: if g.randf() < 0.75: var r := i % 2; L[g.randi() % 4].append(Transform3D(Basis(Vector3.UP, -PI / 2 if r == 0 else PI / 2), Vector3(3.95 if r == 0 else 5.25, -0.77, 0.6 - i * 1.05)))
	for v in 4:
		if L[v].is_empty(): continue
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = S[v]; mm.instance_count = L[v].size(); for i in L[v].size(): mm.set_instance_transform(i, L[v][i])
		var q := MultiMeshInstance3D.new(); q.multimesh = mm; q.layers = TempleSite.LAYER; q.visibility_range_end = 45; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q)
	match kind:
		"church": elder = _man("man_formal", 1.9, -9.0, 0.0, "", "Father Anbu", {"top": Color(0.95, 0.94, 0.91), "bottom": Color(0.95, 0.94, 0.91)}); keeper = _man("woman_sari", 5.0, 4.6, 0.0, "", "Stella, who cares for the flowers"); _man("man_veshti", -3.6, 7.5, 1.2, "", "Raghavan from the temple"); _man("woman_kurta", -2.6, 8.0, -1.9, "", "church visitor")
		"mosque": elder = _man("man_kurta", -0.2, -10.6, 0.0, "", "Imam Rahmath", {"top": Color(0.95, 0.95, 0.92), "bottom": Color(0.95, 0.95, 0.92)}); keeper = _man("man_lungi", 5.0, 4.6, 0.0, "", "Yusuf at the rack"); _man("man_shirt", 3.4, 8.2, -1.2, "", "John from the church"); _man("man_kurta", 2.2, 8.0, 1.6, "", "mosque visitor"); _man("man_shirt", -5.6, 7.2, -PI / 2, "", "washing visitor")
		_: elder = _man("man_kurta", -2.4, -9.6, 0.4, "", "Bhai Harjot", {"top": Color(0.95, 0.95, 0.92), "bottom": Color(0.95, 0.95, 0.92)}); keeper = _man("woman_salwar", 5.0, 4.6, 0.0, "", "Simran at the rack"); _man("man_kurta", 4.6, 1.6, PI, "serve", "langar server"); _man("man_shirt", 4.6, -8.8, PI / 2, "stir", "langar cook"); _man("woman_kurta", -3.0, 8.2, 1.3, "", "Fatima from the next street")
func _man(look: String, x: float, z: float, a: float, act: String, n: String, tint := {}) -> Interior.Person: var t := _dress(look, n) if not "from" in n else {}; t.merge(tint, true); var q := Cast.person(self, main, look, at(x, z), a, act, n, t); q.position = Vector3(x, 0, z); q.rotation.y = a; s.folk.append(q); return q

# --- what you can do ------------------------------------------------------------------------------------------------
func _spot(x: float, z: float, label: String, f: Callable, par: Node3D = self) -> Fair.Spot: var q := Fair.Spot.new(); q.label = label; q.f = f; q.position = Vector3(x, 0, z); par.add_child(q); return q
func _spots() -> void:
	_shoe = _spot(4.9, 4.2, "", shoes); match kind:
		"church": _spot(4.6, -7.5, "Light a candle", candle); _spot(0.0, -7.9, "Sit quietly for a while", sit); _spot(1.9, 1.6, "Give money for the poor", give); _spot(1.9, -8.2, "Talk to Father Anbu", talk); _spot(-3.2, 7.7, "Talk to Raghavan from the temple", friend); _spot(-7.2, 3.6, "Pull the rope of the bell", bell)
		"mosque": _spot(-5.6, 8.7, "Wash hands, face and feet", wash); _spot(-0.4, -1.4, "Sit quietly for a while", sit); _spot(-1.9, 1.7, "Give money for the poor", give); _spot(-0.2, -9.7, "Talk to Imam Rahmath", talk); _spot(3.0, 8.4, "Talk to John from the church", friend)
		_: _spot(0.0, -8.4, "Fold your hands before the holy book", sit); _spot(-1.9, 1.7, "Give money for the kitchen", give); _spot(3.4, -1.0, "Sit down and eat langar", meal); _spot(4.4, -8.0, "Help in the kitchen", help); _spot(-2.2, -8.8, "Talk to Bhai Harjot", talk); _spot(-2.6, 7.8, "Talk to Fatima from the next street", friend)
func shoes() -> void:
	if main.life.busy.size() > 0: return
	if off: main.life._do("load", 1.2, func(): wear(true); GameState.toast.emit("Shoes on again", "\"Come again. The door is open.\"")); return
	var o := []; match kind:
		"mosque": o = [["Shoes off, and a white cap please", _off.bind("topi")], ["Shoes off", _off.bind("")]]
		"gurdwara": o = [["Shoes off, and a cloth for my head", _off.bind("patka")]]
		_: o = [["Shoes off", _off.bind("")]]
	o.append(["Not now", main.life.close]); main.life.ask("At the rack", {"church": "Many people here go in barefoot. You may also keep your shoes on.", "mosque": "\"Welcome! Shoes stay here. A cap, if you like: it is the custom, not a must for guests.\"", "gurdwara": "\"Everybody is welcome. Shoes stay here, and everybody covers the head. Take a cloth from the basket.\""}[kind], o)
func _off(cap: String) -> void: main.life._do("load", 1.4, func(): wear(false, cap); GameState.toast.emit("Barefoot", {"church": "The tiles are cool.", "mosque": "The carpet is soft and red.", "gurdwara": "The marble is cool, the cloth is tied."}[kind]), Vector3.INF, face(PI))
## Shoes and cap: what you wore before is remembered, also in a saved game.
func wear(on: bool, cap := "") -> void:
	off = not on; var B := book()
	if on:
		if B.has("cap"): put_back(B)
	elif cap != "": B["cap"] = String(GameState.worn.get("cap", "")); GameState.worn["cap"] = cap
	Goods.dress(main.player); _mine(); _bar.set_deferred("disabled", not on)
static func put_back(B: Dictionary) -> void:
	if String(B.cap) == "": GameState.worn.erase("cap")
	else: GameState.worn["cap"] = B.cap
	B.erase("cap")
func sit() -> void:
	var L: Life = main.life; if L.busy.size() > 0: return
	var p: Vector3 = {"church": at(1.7, 0.55 - 5 * 1.35, 0.04), "mosque": at(-0.4, -2.0, 0.03), "gurdwara": at(0.0, -8.3, 0.04)}[kind]; main.player.teleport(p, face(PI)); L._do("greet" if kind != "mosque" else "", 7.0, _calm, Vector3.INF, face(PI)); if kind != "gurdwara": L.busy.sit = 1.0; if kind == "mosque": L.busy.cross = true
func _calm() -> void:
	var B := book(); GameState.count("pray"); if int(B.quiet) == GameState.day: GameState.toast.emit("It is quiet inside you", "You sit a little longer."); return
	B.quiet = GameState.day; GameState.energy = minf(1.0, GameState.energy + 0.12); main.living.heal(15); Deeds.add(1); GameState.toast.emit("It is quiet inside you", {"church": "Coloured light lies on the floor. Somebody hums.", "mosque": "Only the fan, and thirty people breathing.", "gurdwara": "You bow. A spoon of warm sweet halwa is laid in both your hands."}[kind]); if kind == "gurdwara": main.life.eat(0.10, 4)
func candle() -> void:
	if not main.life.pay(10, "A candle"): return
	main.life._do("load", 2.0, func(): Deeds.add(1); GameState.count("candle"); GameState.toast.emit("One more light", "You think of somebody you miss."); _light(), Vector3.INF, face(PI))
var _lit := 0
func _light() -> void: _lit = _lit % 6 + 1; var m := MeshBuilder.new(); TempleKit.flame(m, Vector3.ZERO, 0.6); var q := MeshInstance3D.new(); q.mesh = m.commit(); q.position = Vector3(3.95 + _lit * 0.2, 0.93, -7.98); q.layers = TempleSite.LAYER; add_child(q); get_tree().create_timer(240.0, false).timeout.connect(q.queue_free)
func bell() -> void: main.life._do("wave", 2.4, func(): pass, Vector3.INF, face(PI)); play_("church_bell", -2.0); GameState.count("bell")
func wash() -> void: main.life._do("splash", 3.0, func(): GameState.energy = minf(1.0, GameState.energy + 0.03); GameState.toast.emit("Hands, mouth, face, arms, feet", "The water is cool. Yusuf hands you a towel."), Vector3.INF, face(-PI / 2))
func give() -> void: main.life.ask("Money box", {"church": "For the school books of children whose parents have little.", "mosque": "For widows, and for people without work. Of every faith.", "gurdwara": "Two hundred plates a day, free for everybody."}[kind], [10, 50, 100, 500].map(func(n): return ["₹%d" % n, _gave.bind(n)]))
func _gave(n: int) -> void:
	if not main.life.pay(n, name_): return
	book().gave = int(book().gave) + n; if n >= 50: Deeds.add(1)
	GameState.toast.emit("It falls into the box", "Nobody looks how much it was.")
func talk() -> void:
	var T: Array = {"church": ["Welcome. You do not have to believe what I believe to sit here. Only the third bench squeaks.", "On Sundays the temple lends us chairs. On their car day we give the water.", "The bell is older than me. Pull it once, not all night.", "Quarrels end faster when somebody brings cake. That is my whole theology."], "mosque": ["Peace be with you. Sit, rest. The carpet is for everybody who is tired.", "When the river came into the streets we all slept in one house. Nobody asked who prays how.", "Five times a day the town stops for us a little. So we also stop for the town.", "John from the church repairs our loudspeaker. We repair his roof."], "gurdwara": ["Welcome! First eat, then talk. That is the order here.", "Rich man, poor man, all sit on the same mat. The floor teaches quickly.", "My knees peel two sacks of onions a day. They call it service. I call it crying together.", "Nobody is asked for a name in our kitchen. Only: one roti or two?"]}[kind]
	var B := book(); B.talk = int(B.talk) + 1; var o := [["Thank you", main.life.close]]; if festive(): o.push_front(["Happy %s!" % F.today(), wish]); main.life.ask(elder.who, T[int(B.talk) % T.size()], o)
func wish() -> void: Deeds.add(1); GameState.toast.emit(F.today(), {"church": "\"And to you and your house! There is cake outside. Take a big piece.\"", "mosque": "He embraces you three times. \"Eid Mubarak! Now go and eat, or the cooks will be sad.\""}.get(kind, "\"Come and eat!\""))
func friend() -> void:
	var T: Array = {"church": ["I bring the marigolds. My god has enough today, so his neighbour gets the rest.", "When my wife was ill, the sisters here cooked for us for a month. Rice, dal, and very strange soup.", "Today I watch the bikes. On our car festival they watch ours."], "mosque": ["I am the electrician. Their wires, our wires, all the same bad wires.", "At Christmas Yusuf brings three buckets of biryani. We bring the cake. Nobody can walk home.", "I came to borrow the long ladder. I always come for the ladder and stay for the tea."], "gurdwara": ["I bring flour from my shop. They feed my workers at noon, so who helps whom?", "My children learnt to make round rotis here. Mine still look like maps.", "Everybody of our street washes plates here once a week. I like Thursdays."]}[kind]
	var B := book(); B.talk = int(B.talk) + 1; main.life.ask({"church": "Raghavan", "mosque": "John", "gurdwara": "Fatima"}[kind], T[int(B.talk) % T.size()], [["You are good neighbours", func(): GameState.toast.emit("\"It is not difficult\"", "\"You only have to know each other's names.\"")], ["See you", main.life.close]])
## Food for everybody: langar every day, cake at Christmas, biryani at Eid.
func meal() -> void:
	var B := book(); if int(B.meal) == GameState.day: GameState.toast.emit("One more?", "\"You had your plate. Now let the next one sit.\""); return
	if kind != "gurdwara": main.life._do("eat", 5.0, _ate, Vector3.INF, main.player.heading); return
	main.player.teleport(at(3.95, 0.6 - 1.05, 0.04), face(PI / 2)); main.life._do("eat", 8.0, _ate, Vector3.INF, face(PI / 2)); main.life.busy.sit = 1.0; main.life.busy.cross = true
func _ate() -> void:
	var B := book(); B.meal = GameState.day; GameState.count("feast"); main.life.eat({"church": 0.35, "mosque": 0.8, "gurdwara": 0.8}[kind], 25); main.living.drink(0.3); Seen.add("food", {"church": "Christmas cake", "mosque": "Eid biryani", "gurdwara": "Langar: dal, roti, rice and kheer"}[kind]); GameState.toast.emit({"church": "Plum cake", "mosque": "Eid biryani", "gurdwara": "Dal, roti, rice and kheer"}[kind], {"church": "Raisins, orange peel, and a paper cup of coffee. All free.", "mosque": "From the big pot, with raita. The man beside you gives you his egg.", "gurdwara": "On the floor between a banker and a boy who drives an auto. All free."}[kind])
func help() -> void:
	var B := book(); if int(B.help) == GameState.day: GameState.toast.emit("Enough for today", "\"You helped already. Now sit!\""); return
	main.life._do("stir" if kind == "gurdwara" else "serve", 10.0, func(): B.help = GameState.day; Deeds.add(3); GameState.count("help"); GameState.toast.emit("You helped", {"church": "Forty pieces of cake, forty kinds of thank you.", "mosque": "You carried plates to all, also to the policemen at the corner.", "gurdwara": "Sixty rotis. Eleven of them round."}[kind]), Vector3.INF, main.player.heading)

# --- the festival ---------------------------------------------------------------------------------------------------
## A paper star with a light in it. Five points, both sides.
static func star(m: MeshBuilder, p: Vector3, r: float, c: Color) -> void:
	for f in [1.0, -1.0]: for i in 10: var a0 := PI / 2 + i * TAU / 10; var a1 := PI / 2 + (i + 1) * TAU / 10; var r0 := r if i % 2 == 0 else r * 0.42; var r1 := r if i % 2 == 1 else r * 0.42; var A := p + Vector3(cos(a0), sin(a0), 0) * r0; var B := p + Vector3(cos(a1), sin(a1), 0) * r1; var o := p + Vector3(0, 0, r * 0.28 * f); var k := c if i % 2 == 0 else c.darkened(0.22); m.quad("lampw", o, A if f > 0 else B, B if f > 0 else A, o, k); m.quad("signpaint", o, A if f > 0 else B, B if f > 0 else A, o, k)
static func string_(m: MeshBuilder, a: Vector3, c: Vector3, sag: float, n: int, C: Array) -> void:
	for i in n: var t := (i + 0.5) / n; var p := a.lerp(c, t) - Vector3.UP * sag * 4.0 * t * (1.0 - t); m.box("bulb", p, Vector3(0.07, 0.09, 0.07), C[i % C.size()], "fblrtd"); if i > 0: var u := (i - 0.5) / n; var q := a.lerp(c, u) - Vector3.UP * sag * 4.0 * u * (1.0 - u); m.quad("wire", q, p, p + Vector3(0, 0.015, 0), q + Vector3(0, 0.015, 0), Color(0.05, 0.05, 0.05))
func _feast() -> void:
	_party = Node3D.new(); add_child(_party); var m := MeshBuilder.new(); var t := Vector3(5.6, 0, 8.4) if kind == "church" else Vector3(5.4, 0, 8.6); m.box("cloth", t + Vector3(0, 0.40, 0), Vector3(1.0, 0.80, 3.4), Color(0.96, 0.95, 0.92), "fblrt", true)
	if kind == "church":
		star(m, Vector3(0, HH + 1.0, 3.75), 1.0, Color(1.0, 0.34, 0.20)); for i in 4: star(m, Vector3(-5.4 + i * 3.6, 3.9, 3.7), 0.42, [Color(1.0, 0.80, 0.30), Color(0.95, 0.95, 0.90), Color(1.0, 0.45, 0.35), Color(0.55, 0.80, 1.0)][i]); m.box("wire", Vector3(-5.4 + i * 3.6, 4.6, 3.6), Vector3(0.01, 0.8, 0.01), Color(0.1, 0.1, 0.1), "fblr")
		for sx in [-1.0, 1.0]: string_(m, Vector3(sx * 2.0, 2.9, 12.0), Vector3(sx * 6.2, HH + 0.2, 3.3), 0.5, 26, [Color(1.0, 0.75, 0.30), Color(1.0, 0.25, 0.20), Color(0.35, 0.90, 0.40), Color(0.40, 0.60, 1.0)]); string_(m, Vector3(sx * 6.3, HH + 0.7, 3.35), Vector3(0, HH + 4.1, 3.35), 0.0, 30, [Color(1.0, 0.85, 0.55)])
		var r := Vector3(-5.6, 0, 9.4); m.lathe("wood", r, [Vector2(0.10, 0), Vector2(0.08, 0.5)], 8, Color(0.36, 0.24, 0.14)); for i in 5: m.lathe("cloth", r + Vector3(0, 0.45 + i * 0.52, 0), [Vector2(1.05 - i * 0.18, 0), Vector2(0.55 - i * 0.09, 0.36), Vector2(0.10, 0.80)], 14, Color(0.09, 0.32, 0.16).lightened(0.05 * i))
		for i in 34: var y := 0.55 + i * 0.075; var a := i * 2.4; var q := (1.02 - (y - 0.45) * 0.36) * 0.86; m.lathe("gloss" if i % 2 else "bulb", r + Vector3(cos(a) * q, y, sin(a) * q), [Vector2(0, -0.05), Vector2(0.05, 0), Vector2(0, 0.05)], 7, [Color(0.86, 0.10, 0.10), Color(1.0, 0.80, 0.30), Color(0.15, 0.35, 0.85), Color(0.95, 0.95, 0.95)][i % 4])
		star(m, r + Vector3(0, 3.35, 0), 0.26, Color(1.0, 0.85, 0.35)); var o := Vector3(-6.2, 0, 6.0)      # the crib: a stable of straw, the family under the star, one cow and one goat
		for sx in [-1.0, 1.0]: m.box("wood", o + Vector3(sx * 0.95, 0.6, 0), Vector3(0.08, 1.2, 0.8), Color(0.38, 0.25, 0.14), "fblr"); m.quad("cloth", o + Vector3(sx * 1.25, 1.1, 0.6) if sx > 0 else o + Vector3(sx * 1.25, 1.1, -0.6), o + Vector3(sx * 1.25, 1.1, -0.6) if sx > 0 else o + Vector3(sx * 1.25, 1.1, 0.6), o + Vector3(0, 1.75, -0.6) if sx > 0 else o + Vector3(0, 1.75, 0.6), o + Vector3(0, 1.75, 0.6) if sx > 0 else o + Vector3(0, 1.75, -0.6), Color(0.74, 0.60, 0.30))
		m.box("cloth", o + Vector3(0, 0.05, 0), Vector3(1.9, 0.10, 1.1), Color(0.80, 0.66, 0.34), "fblrt"); m.box("wood", o + Vector3(0, 0.6, -0.42), Vector3(1.9, 1.2, 0.05), Color(0.34, 0.22, 0.13), "f"); m.box("wood", o + Vector3(0, 0.22, 0.15), Vector3(0.36, 0.20, 0.24), Color(0.46, 0.30, 0.17), "fblrt"); TempleKit._ball(m, o + Vector3(0, 0.36, 0.15), Vector3(0.13, 0.05, 0.08), Color(0.96, 0.95, 0.92), 9); TempleKit._ball(m, o + Vector3(0.12, 0.40, 0.15), Vector3.ONE * 0.045, Color(0.72, 0.50, 0.36), 9)
		for q in [[-0.38, Color(0.25, 0.42, 0.75), 0.70], [0.38, Color(0.50, 0.34, 0.20), 0.82]]: m.lathe("cloth", o + Vector3(q[0], 0.1, -0.05), [Vector2(0.15, 0), Vector2(0.13, 0.25), Vector2(0.10, q[2] - 0.22), Vector2(0.05, q[2] - 0.14)], 10, q[1]); TempleKit._ball(m, o + Vector3(q[0], q[2], -0.03), Vector3(0.065, 0.08, 0.07), Color(0.70, 0.49, 0.35), 9); m.lathe("cloth", o + Vector3(q[0], q[2] - 0.03, -0.05), [Vector2(0.085, 0), Vector2(0.08, 0.08), Vector2(0, 0.13)], 9, (q[1] as Color).lightened(0.35))
		star(m, o + Vector3(0, 1.95, 0.2), 0.24, Color(1.0, 0.90, 0.45)); for i in 4: m.box("dirt", t + Vector3(0, 0.88, -1.3 + i * 0.85), Vector3(0.5, 0.14, 0.32), Color(0.30, 0.15, 0.08), "fblrt"); m.box("gloss", t + Vector3(0, 0.96, -1.3 + i * 0.85), Vector3(0.5, 0.02, 0.32), Color(0.97, 0.96, 0.93), "fblrt"); for k in 3: TempleKit._ball(m, t + Vector3(-0.15 + k * 0.15, 0.98, -1.3 + i * 0.85), Vector3.ONE * 0.025, Color(0.80, 0.08, 0.10), 7)
		_man_("woman_sari", 6.4, 7.6, -PI / 2, "serve", "Mary with the cake"); _man_("man_kurta", 6.4, 9.2, -PI / 2, "serve", "Yusuf from the mosque"); _spot(4.7, 8.0, "Take a piece of Christmas cake", meal, _party); _spot(4.7, 9.6, "Help to give out the cake", help, _party); _call("Happy Christmas! Cake for everybody!|One piece each. Two, if you smile.|Yusuf brought biryani again!")
	else:
		for i in 5: string_(m, Vector3(-8.4, 2.6 + (i % 2) * 0.5, 4.2 + i * 1.8), Vector3(8.4, 2.6 + (i % 2) * 0.5, 4.2 + i * 1.8), 0.35, 34, [Color(0.40, 1.0, 0.55), Color(1.0, 0.95, 0.75), Color(1.0, 0.78, 0.30)]); for k in 22: var x := -8.0 + k * 0.75; var y := 2.5 + (i % 2) * 0.5 - 0.35 * 4.0 * ((x + 8.4) / 16.8) * (1.0 - (x + 8.4) / 16.8); m.quad("wire", Vector3(x, y - 0.32, 4.2 + i * 1.8), Vector3(x + 0.02, y - 0.32, 4.2 + i * 1.8), Vector3(x + 0.18, y, 4.2 + i * 1.8), Vector3(x - 0.18, y, 4.2 + i * 1.8), [Color(0.12, 0.52, 0.30), Color(0.95, 0.95, 0.92), Color(0.94, 0.74, 0.20)][k % 3])
		for sx in [-1.0, 1.0]: for i in 10: m.box("bulb", Vector3(sx * 7.1 + cos(i * 2.1) * 0.66, 1.2 + i * 0.9, 2.6 + sin(i * 2.1) * 0.66), Vector3(0.08, 0.10, 0.08), Color(0.45, 1.0, 0.6), "fblrtd")
		for i in 2: var p := t + Vector3(1.6, 0, -0.9 + i * 1.8); m.lathe("metal", p, [Vector2(0.35, 0), Vector2(0.58, 0.18), Vector2(0.60, 0.62), Vector2(0.48, 0.80), Vector2(0.52, 0.86), Vector2(0.46, 0.80), Vector2(0.44, 0.70), Vector2(0, 0.70)], 20, Color(0.72, 0.52, 0.36)); TempleKit._ball(m, p + Vector3(0, 0.68, 0), Vector3(0.44, 0.10, 0.44), Color(0.88, 0.62, 0.20), 14); for k in 14: TempleKit._ball(m, p + Vector3(cos(k * 2.4) * 0.1 * sqrt(k), 0.77 - 0.004 * k, sin(k * 2.4) * 0.1 * sqrt(k)), Vector3(0.05, 0.03, 0.04), [Color(0.50, 0.24, 0.10), Color(0.95, 0.94, 0.88), Color(0.20, 0.46, 0.14), Color(0.94, 0.52, 0.10)][k % 4], 6)
		for i in 5: m.lathe("metal", t + Vector3(0.1, 0.80, -1.4 + i * 0.7), [Vector2(0.17, 0), Vector2(0.20, 0.03), Vector2(0.17, 0.015), Vector2(0, 0.012)], 14, Color(0.86, 0.87, 0.90)); TempleKit._ball(m, t + Vector3(0.1, 0.83, -1.4 + i * 0.7), Vector3(0.12, 0.05, 0.12), Color(0.90, 0.66, 0.24), 10)
		_man_("man_kurta", 6.4, 7.6, -PI / 2, "stir", "cook at the pot"); _man_("man_shirt", 6.4, 9.6, -PI / 2, "serve", "Selvam from the temple"); _man_("man_kurta", 1.4, 6.6, 1.57, "", "Eid guest 1"); _man_("man_kurta", 2.1, 6.6, -1.57, "", "Eid guest 2"); _spot(4.6, 8.0, "Eat Eid biryani with everybody", meal, _party); _spot(4.6, 9.8, "Help to carry the plates", help, _party); _call("Eid Mubarak! Come, eat, everybody!|Selvam, you put chilli again!|Plates for the next street too!")
	var q := MeshInstance3D.new(); q.mesh = m.commit(); q.visibility_range_end = 150; _party.add_child(q)
func _man_(look: String, x: float, z: float, a: float, act: String, n: String) -> void: var q := _man(look, x, z, a, act, n); q.reparent(_party, false)
func _call(t: String) -> void: s.call_ = t; if s.bub == null: s.bub = Bubble.on(keeper, 2.0)
func _pack_up() -> void: for q in s.folk.duplicate(): if is_instance_valid(q) and _party.is_ancestor_of(q): s.folk.erase(q)
func _process(dt: float) -> void:
	if not is_inside_tree() or main.player == null: return
	var P: Player = main.player; var d := P.global_position.distance_to(global_position)
	if stage == 0 and d < 170 and not main.life.room: stage = 1; _busy = true; TempleKit.figures(); _job = WorkerThreadPool.add_task(_geometry)
	if stage == 1: if _job >= 0 and WorkerThreadPool.is_task_completed(_job): WorkerThreadPool.wait_for_task_completion(_job); _job = -1; _raise()
	if stage != 2: return
	if off and (d > 40 or main.life.room) and is_instance_valid(_rack) and _rack.visible: wear(true); if d < 400: GameState.toast.emit("\"Your shoes!\"", "Somebody ran after you with them.")
	if d > 130: return
	if festive() != (_party != null):
		if _party: _pack_up(); _party.queue_free(); _party = null; s.call_ = ""
		else: _feast()
	_times(d); if d > 60 or main.life.room: return
	_bar.disabled = off; _shoe.label = "Put your shoes on" if off else "Leave your shoes on the rack"
	var q := global_transform.affine_inverse() * P.global_position; _told -= dt; if kind != "church" and not off and absf(q.x) < 1.6 and q.z > 2.9 and q.z < 4.0 and absf(q.y) < 1.5 and _told < 0: _told = 8.0; GameState.toast.emit("\"Shoes, please!\"", "The rack stands on the right of the door." + (" And a cloth for the head." if covers() else ""))
## The bell and the call, each a few times a day, soft and only near the house.
func _times(d: float) -> void:
	var t := GameState.hour; var was := _hour; _hour = t; if was < 0 or t < was or t - was > 0.5 or d > 110 or main.life.room: return
	for x in (STROKES if kind == "church" else CALLS if kind == "mosque" else [6.0, 11.5, 18.5]): if was < x and t >= x: play_({"church": "church_bell", "mosque": "mosque_call", "gurdwara": "harmonium"}[kind], {"church": -3.0, "mosque": -7.0, "gurdwara": -9.0}[kind])
func play_(n: String, db: float) -> void: _snd.stream = Sfx.stream(n); _snd.volume_db = db; _snd.play()
func _exit_tree() -> void:
	if _job >= 0: WorkerThreadPool.wait_for_task_completion(_job); _job = -1
	if off: off = false; if book().has("cap"): put_back(book())
