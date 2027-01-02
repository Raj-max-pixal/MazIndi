class_name Variety
## No two malls, theatres, parks or beach corners of a country are the same: each takes its shops, colours and centrepiece from its own name.
const MALLS := [
	{"wall": Color(0.95, 0.94, 0.92), "floor": Color(0.84, 0.80, 0.74), "base": Color(0.80, 0.74, 0.66), "post": Color(0.82, 0.80, 0.76), "lamp": Color(1, 0.95, 0.86), "mid": "tree", "air": "birds"},
	{"wall": Color(0.88, 0.93, 0.95), "floor": Color(0.66, 0.72, 0.76), "base": Color(0.52, 0.60, 0.66), "post": Color(0.16, 0.34, 0.46), "lamp": Color(0.90, 0.95, 1.0), "mid": "tank", "air": "fish"},
	{"wall": Color(0.97, 0.90, 0.78), "floor": Color(0.78, 0.60, 0.44), "base": Color(0.62, 0.34, 0.22), "post": Color(0.70, 0.46, 0.14), "lamp": Color(1, 0.86, 0.66), "mid": "lamp", "air": "garland"},
	{"wall": Color(0.90, 0.87, 0.94), "floor": Color(0.30, 0.28, 0.34), "base": Color(0.22, 0.20, 0.26), "post": Color(0.50, 0.30, 0.62), "lamp": Color(0.96, 0.90, 1.0), "mid": "clock", "air": "umbrella"},
	{"wall": Color(0.91, 0.95, 0.88), "floor": Color(0.76, 0.80, 0.68), "base": Color(0.46, 0.56, 0.38), "post": Color(0.26, 0.42, 0.20), "lamp": Color(1, 0.97, 0.88), "mid": "spring", "air": "kite"},
	{"wall": Color(0.96, 0.89, 0.87), "floor": Color(0.90, 0.88, 0.86), "base": Color(0.60, 0.16, 0.20), "post": Color(0.55, 0.10, 0.14), "lamp": Color(1, 0.92, 0.88), "mid": "elephant", "air": "lantern"}]
const FILMS := [
	{"wall": Color(0.20, 0.09, 0.12), "seat": Color(0.55, 0.06, 0.08), "cloth": Color(0.50, 0.04, 0.07), "lamp": Color(1, 0.62, 0.28), "deco": "plain"},
	{"wall": Color(0.05, 0.09, 0.20), "seat": Color(0.08, 0.18, 0.46), "cloth": Color(0.05, 0.12, 0.34), "lamp": Color(0.45, 0.70, 1.0), "deco": "stars"},
	{"wall": Color(0.26, 0.19, 0.09), "seat": Color(0.42, 0.26, 0.10), "cloth": Color(0.62, 0.42, 0.10), "lamp": Color(1, 0.80, 0.42), "deco": "arches"},
	{"wall": Color(0.06, 0.17, 0.13), "seat": Color(0.06, 0.34, 0.24), "cloth": Color(0.05, 0.28, 0.20), "lamp": Color(0.60, 1.0, 0.74), "deco": "reels"},
	{"wall": Color(0.15, 0.06, 0.19), "seat": Color(0.38, 0.10, 0.42), "cloth": Color(0.32, 0.06, 0.34), "lamp": Color(1, 0.50, 0.86), "deco": "strips"}]
const PARKS := [[Color(0.86, 0.80, 0.66), Color(0.08, 0.30, 0.18), "fountain"], [Color(0.78, 0.44, 0.34), Color(0.36, 0.10, 0.08), "stage"], [Color(0.90, 0.90, 0.86), Color(0.10, 0.24, 0.46), "chess"], [Color(0.72, 0.70, 0.62), Color(0.30, 0.20, 0.08), "banyan"], [Color(0.92, 0.82, 0.50), Color(0.52, 0.18, 0.30), "dial"]]
const SHORES := [[Color(0.85, 0.22, 0.14), Color(0.95, 0.72, 0.10), Color(0.10, 0.42, 0.55), "castle"], [Color(0.12, 0.45, 0.70), Color(0.92, 0.92, 0.90), Color(0.12, 0.45, 0.70), "net"], [Color(0.16, 0.50, 0.30), Color(0.96, 0.60, 0.16), Color(0.72, 0.14, 0.30), "raft"], [Color(0.92, 0.45, 0.55), Color(0.42, 0.30, 0.62), Color(0.95, 0.80, 0.30), "tower"], [Color(0.93, 0.55, 0.16), Color(0.90, 0.90, 0.86), Color(0.14, 0.42, 0.22), "kites"]]
const NAMES := {"clothes": ["Kavya Silks", "Neeli Textiles", "Vasantham Wear", "Tara Drapes"], "shoes": ["Nadai Shoes", "Paadham", "Step Street", "Kolhapuri House"], "access": ["Minuku", "Valaiyal Corner", "Shringar Box", "Jhumka Lane"], "mobile": ["Pesi Mobiles", "Hello Gadgets", "Signal Store", "Ring Ring"], "jewel": ["Thanga Maligai", "Ponni Jewels", "Navaratna House", "Swarna Mahal"], "flower": ["Malli Flowers", "Poo Kadai", "Marigold Days", "Petal Stop"], "gift": ["Pattam Toys", "Bommai World", "Little Giraffe", "Surprise Box"], "electric": ["Minnal Digital", "Watt and Volt", "Bright House", "Plug Point"], "laptops": ["Vaanam Computers", "Byte Bazaar", "Kanini Hub", "Screen Town"], "books": ["Aram Books", "Kaagitham", "Page Turner", "Ezhuthu"], "coffee": ["Filter and Foam", "Decoction Days", "Kaapi Corner", "Davara"], "pizza": ["Oven Street", "Woodfire Nadu", "Slice Yard", "Cheese Pull"], "burger": ["Bun and Co", "Patty Street", "Big Bite Box", "Vada and Bun"], "cakes": ["Butter Lane", "Sweet Layer", "Icing Room", "Sugar Kolam"], "salon": ["Mirror Mirror", "Azhagu", "Kathri", "Glow Room"], "sports": ["Maidan Sports", "Sixer Shop", "Goal Line", "Silambam Store"], "tailor": ["Needle and Nool", "Perfect Fit", "Measure Twice", "Thaiyal Corner"], "tea": ["Inji Tea", "Cutting Chai", "Two Glass Tea", "Steam Time"], "momo": ["Momo Meenakshi", "Hill Steam", "Dumpling Didi", "Cloud Bites"], "bakery": ["Rotti Kadai", "Warm Crumb", "Nei Biscuit House", "Oven Aunty"]}
static func seed_of(f: Dictionary) -> int: return absi(hash("%s %d %d" % [f.get("n", ""), int(f.p[0]) if f.has("p") else 0, int(f.p[2]) if f.has("p") else 0]))
static func mall(f: Dictionary) -> Dictionary: return MALLS[seed_of(f) % MALLS.size()]
static func film(f: Dictionary) -> Dictionary: return FILMS[seed_of(f) / 7 % FILMS.size()]
static func town(k: Array) -> Array: return k[absi(hash(World.P.id + str(k.size()) + "v")) % k.size()]
## The shops of this mall, in the order of its two floors: 9 places below (one is the food court) and 8 above.
static func shops(f: Dictionary, below: Array, above: Array) -> Array:
	var r := RandomNumberGenerator.new(); r.seed = seed_of(f); var k := NAMES.keys(); for i in range(k.size() - 1, 0, -1): var j := r.randi_range(0, i); var t: String = k[i]; k[i] = k[j]; k[j] = t
	var o := [[], []]; var n := 0
	for h in 2: for q in [below, above][h]:
		if q[0] == "food": o[h].append(q); continue
		o[h].append([k[n], NAMES[k[n]][r.randi() % 4], q[2], q[3]]); n += 1
	return o

# --- the middle of a mall, and what hangs in its high hall ------------------------------------------------------------
static func middle(b: MeshBuilder, kind: String, c: Vector3) -> Vector3:
	b.lathe("marble", c, [Vector2(1.15, 0), Vector2(1.15, 0.36), Vector2(1.05, 0.42), Vector2(0, 0.42)], 28, Color(0.88, 0.86, 0.82)); var t := c + Vector3(0, 0.42, 0)
	match kind:
		"tree":
			b.lathe("wood", t, [Vector2(0.14, 0), Vector2(0.09, 0.8), Vector2(0.08, 1.7)], 10, Color(0.40, 0.28, 0.18)); for i in 26: var a := i * 2.39996; var h := 1.3 + 1.2 * (i / 26.0); var r := 0.85 * sin(PI * (0.18 + 0.72 * i / 26.0)); b.lathe("cloth", t + Vector3(cos(a) * r, h, sin(a) * r), [Vector2(0, -0.20), Vector2(0.24, -0.06), Vector2(0.26, 0.08), Vector2(0, 0.24)], 7, Color(0.18, 0.40, 0.12) * (0.85 + 0.3 * fmod(i * 0.37, 1.0)))
		"tank":
			b.lathe("gloss", t, [Vector2(0.95, 0), Vector2(0.95, 0.10), Vector2(0, 0.10)], 28, Color(0.10, 0.14, 0.18)); for i in 14: var a := i * 2.4; b.lathe("gloss", t + Vector3(cos(a) * (0.25 + 0.04 * i), 0.35 + 0.09 * i, sin(a) * (0.25 + 0.04 * i)), [Vector2(0, -0.05), Vector2(0.06, 0), Vector2(0, 0.05)], 8, [Color(1.0, 0.45, 0.08), Color(0.98, 0.85, 0.20), Color(0.20, 0.55, 0.95)][i % 3])
			for i in 7: var a := i * 0.9; b.lathe("cloth", t + Vector3(cos(a) * 0.6, 0.1, sin(a) * 0.6), [Vector2(0.05, 0), Vector2(0.03, 0.5), Vector2(0, 0.8)], 5, Color(0.10, 0.45, 0.25))
			b.lathe("frost", t, [Vector2(0.94, 0.10), Vector2(0.94, 1.75), Vector2(0, 1.75)], 28, Color(0.35, 0.72, 0.88, 0.30)); b.lathe("gloss", t + Vector3(0, 1.75, 0), [Vector2(0.97, 0), Vector2(0.97, 0.12), Vector2(0, 0.14)], 28, Color(0.10, 0.14, 0.18))
		"lamp":
			b.lathe("rail", t, [Vector2(0.42, 0), Vector2(0.34, 0.12), Vector2(0.10, 0.24), Vector2(0.07, 0.7), Vector2(0.13, 0.8), Vector2(0.06, 0.9), Vector2(0.06, 2.3), Vector2(0.10, 2.4), Vector2(0, 2.7)], 20, Color(0.82, 0.58, 0.20)); for h in [[1.0, 0.62], [1.5, 0.48], [1.95, 0.34]]: b.lathe("rail", t + Vector3(0, h[0], 0), [Vector2(0.06, -0.06), Vector2(h[1], 0.0), Vector2(h[1] + 0.03, 0.06), Vector2(0, 0.03)], 20, Color(0.84, 0.60, 0.22)); for i in 7: var a: float = i * TAU / 7; b.lathe("room_light", t + Vector3(cos(a) * h[1], h[0] + 0.06, sin(a) * h[1]), [Vector2(0.018, 0), Vector2(0.024, 0.03), Vector2(0, 0.09)], 6, Color(1.0, 0.66, 0.22))
		"clock":
			b.box("gloss", t + Vector3(0, 1.1, 0), Vector3(0.46, 2.2, 0.46), Color(0.20, 0.14, 0.26), "fblrt", true); b.box("gloss", t + Vector3(0, 2.5, 0), Vector3(0.86, 0.86, 0.86), Color(0.24, 0.17, 0.32), "fblrtd", true); b.lathe("gloss", t + Vector3(0, 2.93, 0), [Vector2(0.50, 0), Vector2(0.10, 0.4), Vector2(0, 0.6)], 4, Color(0.80, 0.60, 0.22))
			for q in [[Vector3(0, 0, 1), 0.0], [Vector3(0, 0, -1), PI], [Vector3(1, 0, 0), PI / 2], [Vector3(-1, 0, 0), -PI / 2]]: b.xf = Transform3D(Basis(Vector3.UP, q[1]), t + Vector3(0, 2.5, 0) + q[0] * 0.44); b.box("room_light", Vector3.ZERO, Vector3(0.66, 0.66, 0.01), Color(0.98, 0.96, 0.88), "f"); b.box("paint", Vector3(0.07, 0.05, 0.01), Vector3(0.20, 0.035, 0.01), Color(0.06, 0.05, 0.08), "f"); b.box("paint", Vector3(0, 0.12, 0.01), Vector3(0.03, 0.28, 0.01), Color(0.06, 0.05, 0.08), "f"); b.xf = Transform3D()
		"spring":
			b.lathe("marble", t, [Vector2(1.0, 0), Vector2(1.0, 0.16), Vector2(0.9, 0.16), Vector2(0.88, 0.02), Vector2(0.16, 0.02), Vector2(0.12, 0.8), Vector2(0.55, 0.92), Vector2(0.58, 1.02), Vector2(0.10, 0.96), Vector2(0.07, 1.5), Vector2(0.28, 1.58), Vector2(0.30, 1.65), Vector2(0, 1.62)], 28, Color(0.86, 0.88, 0.82)); b.lathe("glass", t, [Vector2(0.90, 0.13), Vector2(0, 0.13)], 24, Color(0.25, 0.60, 0.66, 0.75)); for i in 18: var a := i * TAU / 18; b.box("glass", t + Vector3(cos(a) * 0.57, 0.55, sin(a) * 0.57), Vector3(0.03, 0.85, 0.03), Color(0.80, 0.94, 1.0, 0.5), "fblr")
		"elephant":
			var g := Color(0.62, 0.60, 0.60); for x in [-0.24, 0.24]: for z in [-0.42, 0.34]: b.lathe("paint", t + Vector3(x, 0, z), [Vector2(0.15, 0), Vector2(0.14, 0.7)], 12, g)
			b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), t + Vector3(0, 1.05, -0.72)); b.lathe("paint", Vector3.ZERO, [Vector2(0, 0), Vector2(0.36, 0.12), Vector2(0.50, 0.55), Vector2(0.44, 1.1), Vector2(0, 1.35)], 18, g); b.xf = Transform3D(); b.lathe("paint", t + Vector3(0, 1.02, 0.80), [Vector2(0, 0), Vector2(0.28, 0.12), Vector2(0.31, 0.36), Vector2(0.18, 0.60), Vector2(0, 0.66)], 16, g)
			for i in 6: b.lathe("paint", t + Vector3(0, 1.10 - i * 0.16, 1.08 + 0.05 * sin(i * 0.9)), [Vector2(0.11 - i * 0.012, -0.1), Vector2(0.10 - i * 0.012, 0.1)], 10, g)
			for s in [-1, 1]: b.box("paint", t + Vector3(s * 0.40, 1.30, 0.72), Vector3(0.34, 0.46, 0.06), g.darkened(0.1), "fblrtd")
			b.box("cloth", t + Vector3(0, 1.30, 0.0), Vector3(1.02, 0.66, 0.74), Color(0.70, 0.08, 0.12), "lrt"); b.box("gloss", t + Vector3(0, 1.66, 0), Vector3(0.74, 0.06, 0.60), Color(0.86, 0.62, 0.16), "fblrt")
	return Vector3(2.1, 2.4, 2.1)
static func air(b: MeshBuilder, kind: String, x0: float, x1: float, y: float, z: float) -> void:
	var n := 14; var C := [Color(0.90, 0.20, 0.14), Color(0.98, 0.70, 0.08), Color(0.10, 0.50, 0.55), Color(0.60, 0.20, 0.55), Color(0.20, 0.55, 0.24)]
	for i in n:
		var p := Vector3(lerpf(x0 + 0.5, x1 - 0.5, (i + 0.5) / n), y - 0.9 - 1.1 * fmod(i * 0.618, 1.0), z * (fmod(i * 0.381, 1.0) * 1.7 - 0.85)); var c: Color = C[i % 5]
		if kind != "garland": b.box("rail", Vector3(p.x, (y + p.y) / 2, p.z), Vector3(0.008, y - p.y, 0.008), Color(0.7, 0.7, 0.7), "fblr")
		match kind:
			"birds": b.quad("cloth", p + Vector3(-0.32, 0.14, 0), p + Vector3(0, 0, 0.10), p + Vector3(0, 0, -0.10), p + Vector3(-0.30, 0.14, -0.05), Color(0.97, 0.97, 0.95)); b.quad("cloth", p + Vector3(0, 0, 0.10), p + Vector3(0.32, 0.14, 0), p + Vector3(0.30, 0.14, -0.05), p + Vector3(0, 0, -0.10), Color(0.95, 0.95, 0.93)); b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), p - Vector3(0, 0, 0.18)); b.lathe("cloth", Vector3.ZERO, [Vector2(0, 0), Vector2(0.05, 0.14), Vector2(0, 0.42)], 6, Color.WHITE); b.xf = Transform3D()
			"fish": b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), p); b.lathe("gloss", Vector3(0, -0.25, 0), [Vector2(0, 0), Vector2(0.11, 0.14), Vector2(0.10, 0.28), Vector2(0.02, 0.44), Vector2(0.12, 0.56), Vector2(0, 0.52)], 8, c); b.xf = Transform3D()
			"umbrella": for k in 8: var a := k * TAU / 8; var e := (k + 1) * TAU / 8; var u := p + Vector3(cos(a), -0.35, sin(a)) * 0.46; var v := p + Vector3(cos(e), -0.35, sin(e)) * 0.46; b.quad("cloth", v, u, p, p, c if k % 2 else c.lightened(0.25)); b.quad("cloth", u, v, p, p, c.darkened(0.2))
			"kite": for s in [0.0, PI]: b.xf = Transform3D(Basis(Vector3.UP, i * 0.7 + s), p); b.quad("cloth", Vector3(-0.30, 0, 0), Vector3(0, -0.42, 0), Vector3(0.30, 0, 0), Vector3(0, 0.32, 0), c); b.xf = Transform3D()
			"lantern": b.lathe("room_light", p, [Vector2(0.05, -0.24), Vector2(0.19, -0.10), Vector2(0.19, 0.10), Vector2(0.05, 0.24)], 12, Color(1.0, 0.50 + 0.2 * (i % 3), 0.20)); b.lathe("gloss", p + Vector3(0, 0.23, 0), [Vector2(0.08, 0), Vector2(0.03, 0.06), Vector2(0, 0.07)], 10, Color(0.6, 0.42, 0.14))
			"garland": for k in 11: b.lathe("cloth", Vector3(p.x, y - 0.14 - k * 0.14, p.z), [Vector2(0, -0.07), Vector2(0.07, 0), Vector2(0, 0.07)], 7, Color(0.98, 0.55, 0.05) if i % 2 else Color(0.96, 0.78, 0.10))
static func deco(b: MeshBuilder, kind: String, x: float, z: float, h: float, lamp: Color) -> void:
	match kind:
		"stars": for i in 150: var a := i * 0.754877; var c := i * 0.569840; b.box("room_light", Vector3((fmod(a, 1.0) * 2.0 - 1.0) * (x - 0.3), h - 0.012, (fmod(c, 1.0) * 2.0 - 1.0) * (z - 0.4)), Vector3.ONE * (0.02 + 0.025 * fmod(i * 0.37, 1.0)), Color(0.85, 0.92, 1.0), "d")
		"arches": for s in [-1, 1]: for i in 5:
			var o := Vector3(s * (x - 0.10), 0, -z + 3.5 + i * 3.1)
			for k in 9: var a := PI * k / 8.0; b.box("gloss", o + Vector3(0, 3.9 + 0.95 * sin(a), 0.95 * cos(a)), Vector3(0.12, 0.34, 0.34), Color(0.84, 0.62, 0.22), "fblrtd")
			for e in [-0.95, 0.95]: b.box("gloss", o + Vector3(0, 1.95, e), Vector3(0.14, 3.9, 0.20), Color(0.78, 0.56, 0.20), "fblrtd")
		"reels": for s in [-1, 1]: for i in 4:
			b.xf = Transform3D(Basis(Vector3.BACK, s * PI / 2), Vector3(s * (x - 0.04), 4.5, -z + 5.0 + i * 3.1)); b.lathe("gloss", Vector3.ZERO, [Vector2(0.80, 0), Vector2(0.80, 0.10), Vector2(0.64, 0.10), Vector2(0.62, 0.05), Vector2(0, 0.05)], 26, Color(0.14, 0.15, 0.16))
			for k in 5: var a := k * TAU / 5; b.lathe("room_light", Vector3(cos(a) * 0.38, 0.055, sin(a) * 0.38), [Vector2(0.14, 0), Vector2(0, 0.006)], 14, lamp * 0.7)
			b.xf = Transform3D()
		"strips": for s in [-1, 1]: for i in 4: b.box("room_light", Vector3(s * (x - 0.03), 1.2 + i * 1.3, 0), Vector3(0.03, 0.05, z * 2 - 3.0), lamp if i % 2 else Color(0.35, 0.60, 1.0), "fblrtd")

# --- the middle of a park and of a beach corner -----------------------------------------------------------------------
## Returns the boxes one cannot walk through. The fountain is made by the park itself.
static func green(b: MeshBuilder, kind: String) -> Array:
	match kind:
		"stage":
			b.lathe("sandstone", Vector3.ZERO, [Vector2(2.6, 0), Vector2(2.6, 0.45), Vector2(0, 0.45)], 8, Color(0.76, 0.60, 0.44)); b.lathe("sandstone", Vector3.ZERO, [Vector2(3.0, 0), Vector2(3.0, 0.20), Vector2(0, 0.20)], 8, Color(0.66, 0.52, 0.38))
			for i in 8: var a := i * TAU / 8 + PI / 8; b.lathe("paint", Vector3(cos(a) * 2.2, 0.45, sin(a) * 2.2), [Vector2(0.11, 0), Vector2(0.08, 0.1), Vector2(0.07, 2.5), Vector2(0.14, 2.6)], 10, Color(0.94, 0.92, 0.86))
			b.lathe("gloss", Vector3(0, 3.05, 0), [Vector2(2.9, 0), Vector2(2.85, 0.08), Vector2(1.4, 0.75), Vector2(0.3, 1.45), Vector2(0.08, 1.6), Vector2(0.14, 1.75), Vector2(0, 2.1)], 8, Color(0.50, 0.16, 0.12)); b.lathe("paint", Vector3(0, 3.04, 0), [Vector2(0, 0), Vector2(2.9, 0)], 8, Color(0.92, 0.88, 0.78)); return [[Vector3(0, 0.22, 0), Vector3(4.6, 0.44, 4.6)]]
		"chess":
			for i in 64: var x := i % 8; var z := i / 8; b.box("paving", Vector3((x - 3.5) * 0.62, 0.08, (z - 3.5) * 0.62), Vector3(0.62, 0.05, 0.62), Color(0.90, 0.87, 0.80) if (x + z) % 2 else Color(0.15, 0.14, 0.15), "t")
			var B := []; for q in [[-3, -3, 0, 1], [-2, 1, 1, 0], [0, -1, 2, 0], [2, 2, 3, 1], [3, -2, 1, 1], [-1, 3, 0, 0], [1, 0, 0, 1], [-3, 0, 2, 1], [0, 2, 3, 0], [2, -3, 0, 0]]:
				var c := Color(0.93, 0.90, 0.82) if q[3] else Color(0.10, 0.09, 0.10); var o := Vector3((q[0] + 0.5) * 0.62, 0.10, (q[1] + 0.5) * 0.62); var h: float = [0.55, 0.72, 0.78, 0.98][q[2]]; b.lathe("gloss", o, [Vector2(0.23, 0), Vector2(0.23, 0.06), Vector2(0.12, 0.14), Vector2(0.08, h * 0.62), Vector2(0.16, h * 0.68), Vector2(0.09, h * 0.74), Vector2(0.14, h * 0.88), Vector2(0, h)], 14, c); B.append([o + Vector3(0, 0.4, 0), Vector3(0.34, 0.8, 0.34)])
			return B
		"banyan":
			b.lathe("concrete", Vector3.ZERO, [Vector2(2.3, 0), Vector2(2.3, 0.44), Vector2(2.4, 0.50), Vector2(1.7, 0.50), Vector2(1.7, 0.3), Vector2(0, 0.3)], 20, Color(0.72, 0.68, 0.60)); for i in 7: var a := i * 0.9; b.lathe("wood", Vector3(cos(a) * 0.42, 0.3, sin(a) * 0.42), [Vector2(0.42, 0), Vector2(0.26, 0.5), Vector2(0.20, 2.2), Vector2(0.12, 3.4)], 8, Color(0.44, 0.36, 0.28))
			for i in 13: var a := i * 2.4; var r := 1.1 + 0.11 * i; b.lathe("wood", Vector3(cos(a) * r, 0.35 if r < 1.7 else 1.5, sin(a) * r), [Vector2(0.03, 0), Vector2(0.02, 2.4)], 5, Color(0.42, 0.34, 0.26))
			for i in 34: var a := i * 2.39996; var r := 3.0 * sqrt(i / 34.0); b.lathe("cloth", Vector3(cos(a) * r, 3.9 + 0.9 * cos(r * 0.5) + 0.25 * sin(i * 1.7), sin(a) * r), [Vector2(0, -0.55), Vector2(0.75, -0.20), Vector2(0.80, 0.22), Vector2(0, 0.62)], 8, Color(0.13, 0.30, 0.09) * (0.85 + 0.35 * fmod(i * 0.37, 1.0)))
			return [[Vector3(0, 0.25, 0), Vector3(3.9, 0.5, 3.9)], [Vector3(0, 1.5, 0), Vector3(1.3, 3.0, 1.3)]]
		"dial":
			b.lathe("ground", Vector3.ZERO, [Vector2(2.6, 0), Vector2(2.4, 0.22), Vector2(0, 0.22)], 28, Color(0.22, 0.14, 0.08)); for i in 150: var a := i * 2.39996; var r := 2.3 * sqrt(i / 150.0); b.lathe("cloth", Vector3(cos(a) * r, 0.22, sin(a) * r), [Vector2(0.10, 0), Vector2(0.11, 0.10), Vector2(0, 0.17)], 5, [Color(0.95, 0.72, 0.05), Color(0.86, 0.20, 0.16), Color(0.93, 0.50, 0.72)][int(r * 1.3) % 3])
			for i in 12: var a := i * TAU / 12; b.box("marble", Vector3(sin(a) * 2.05, 0.38, -cos(a) * 2.05), Vector3(0.20, 0.10, 0.20), Color(0.95, 0.94, 0.90), "fblrt")
			b.quad("gloss", Vector3(0, 0.3, 0.1), Vector3(0.0, 0.3, -1.5), Vector3(0.02, 1.5, -1.5), Vector3(0.02, 1.5, -1.5), Color(0.70, 0.50, 0.20)); b.quad("gloss", Vector3(0.0, 0.3, -1.5), Vector3(0, 0.3, 0.1), Vector3(0.02, 1.5, -1.5), Vector3(0.02, 1.5, -1.5), Color(0.66, 0.47, 0.18)); return [[Vector3(0, 0.4, 0), Vector3(3.9, 0.8, 3.9)]]
	return []
static func shore(b: MeshBuilder, kind: String, c: Vector3) -> Array:
	match kind:
		"castle":
			var s := Color(0.80, 0.66, 0.44); b.box("sandstone", c + Vector3(0, 0.22, 0), Vector3(1.9, 0.44, 1.9), s, "fblrt"); for q in [[-0.8, -0.8, 0.9], [0.8, -0.8, 0.9], [-0.8, 0.8, 0.9], [0.8, 0.8, 0.9], [0, 0, 1.4]]: b.lathe("sandstone", c + Vector3(q[0], 0, q[1]), [Vector2(0.30, 0), Vector2(0.26, q[2]), Vector2(0.33, q[2]), Vector2(0.30, q[2] + 0.12), Vector2(0.0, q[2] + 0.5)], 12, s * 0.95)
			b.box("cloth", c + Vector3(0.14, 2.1, 0), Vector3(0.28, 0.18, 0.01), Color(0.9, 0.2, 0.1), "fb"); b.box("wood", c + Vector3(0, 1.95, 0), Vector3(0.02, 0.5, 0.02), Color(0.5, 0.35, 0.2), "fblr"); return [[c + Vector3(0, 0.6, 0), Vector3(2.0, 1.2, 2.0)]]
		"net":
			for x in [-3.2, 3.2]: b.box("paint", c + Vector3(x, 1.25, 0), Vector3(0.09, 2.5, 0.09), Color(0.95, 0.6, 0.1), "fblrt")
			for i in 25: b.box("cloth", c + Vector3(-3.1 + i * 0.26, 1.95, 0), Vector3(0.015, 0.9, 0.015), Color(0.95, 0.95, 0.95), "fb")
			for i in 6: b.box("cloth", c + Vector3(0, 1.52 + i * 0.18, 0), Vector3(6.3, 0.05 if i in [0, 5] else 0.015, 0.02), Color(0.95, 0.95, 0.95), "fbt")
			return [[c + Vector3(-3.2, 1.2, 0), Vector3(0.2, 2.4, 0.2)], [c + Vector3(3.2, 1.2, 0), Vector3(0.2, 2.4, 0.2)]]
		"raft":
			for i in 5: b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2 - 0.05), c + Vector3(-0.56 + i * 0.28, 0.22, -2.0 - 0.12 * (2 - absi(i - 2)))); b.lathe("wood", Vector3.ZERO, [Vector2(0.03, 0), Vector2(0.14, 0.3), Vector2(0.15, 3.6), Vector2(0.10, 4.1), Vector2(0, 4.2)], 10, Color(0.46, 0.34, 0.22)); b.xf = Transform3D()
			for z in [-1.2, 1.2]: b.box("cloth", c + Vector3(0, 0.36, z), Vector3(1.5, 0.05, 0.14), Color(0.75, 0.66, 0.45), "fblrt")
			b.box("wood", c + Vector3(0, 1.7, 0.2), Vector3(0.07, 2.8, 0.07), Color(0.5, 0.36, 0.2), "fblr")
			for s in [0.0, PI]: b.xf = Transform3D(Basis(Vector3.UP, s), c + Vector3(0, 0, 0.2)); b.quad("cloth", Vector3(0, 0.8, 0), Vector3(1.5 * cos(s), 0.9, 0), Vector3(0, 3.0, 0), Vector3(0, 3.0, 0), Color(0.90, 0.62, 0.30)); b.xf = Transform3D()
			return [[c + Vector3(0, 0.3, 0), Vector3(1.5, 0.6, 4.2)]]
		"tower":
			for x in [-0.7, 0.7]: for z in [-0.7, 0.7]: b.box("wood", c + Vector3(x, 1.3, z), Vector3(0.12, 2.6, 0.12), Color(0.95, 0.92, 0.86), "fblr"); b.box("wood", c + Vector3(x, 3.35, z), Vector3(0.08, 1.6, 0.08), Color(0.95, 0.92, 0.86), "fblr")
			b.box("wood", c + Vector3(0, 2.6, 0), Vector3(1.8, 0.10, 1.8), Color(0.85, 0.20, 0.14), "fblrtd"); for s in [-0.85, 0.85]: b.box("wood", c + Vector3(s, 3.05, 0), Vector3(0.05, 0.7, 1.7), Color(0.95, 0.92, 0.86), "fblrtd")
			b.lathe("cloth", c + Vector3(0, 4.1, 0), [Vector2(1.4, 0), Vector2(0, 0.7)], 4, Color(0.90, 0.24, 0.16))
			for i in 7: b.box("wood", c + Vector3(0, 0.3 + i * 0.35, 0.95), Vector3(0.6, 0.05, 0.08), Color(0.6, 0.45, 0.3), "fblrtd")
			return [[c + Vector3(0, 1.3, 0), Vector3(1.6, 2.6, 1.6)]]
		"kites":
			b.box("wood", c + Vector3(0, 0.45, 0), Vector3(1.8, 0.9, 0.7), Color(0.55, 0.38, 0.22), "fblrt"); for x in [-0.85, 0.85]: b.box("wood", c + Vector3(x, 1.3, -0.3), Vector3(0.05, 2.6, 0.05), Color(0.5, 0.35, 0.2), "fblr")
			b.box("cloth", c + Vector3(0, 2.6, 0.1), Vector3(2.2, 0.04, 1.3), Color(0.94, 0.74, 0.12), "fblrtd")
			for i in 6: for s in [0.0, PI]: b.xf = Transform3D(Basis(Vector3.UP, s), c + Vector3(-0.75 + (i % 3) * 0.75, 1.25 + 0.72 * (i / 3), -0.28)); b.quad("cloth", Vector3(-0.26, 0, 0.01), Vector3(0, -0.34, 0.01), Vector3(0.26, 0, 0.01), Vector3(0, 0.28, 0.01), [Color(0.90, 0.20, 0.14), Color(0.10, 0.50, 0.60), Color(0.98, 0.72, 0.10), Color(0.55, 0.20, 0.55), Color(0.20, 0.55, 0.24), Color(0.95, 0.45, 0.60)][i]); b.xf = Transform3D()
			return [[c + Vector3(0, 0.5, 0), Vector3(1.9, 1.0, 0.8)]]
	return []
