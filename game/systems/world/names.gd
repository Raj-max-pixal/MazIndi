class_name Names
## The shops of the open map (tools/places/names.py): every name goes on the board of the street shop nearest to its true spot.
## The letters are quads from one sheet, laid straight into the mesh of the chunk, so a street full of boards costs one draw call.
const CAPTION := {"tea": "Tea stall", "mess": "Restaurant", "grocery": "Stores", "books": "Books", "medical": "Medicals", "silks": "Silks and sarees", "readymade": "Clothes", "mobile": "Mobiles", "flower": "Flowers", "bakery": "Bakery", "tailor": "Tailor", "fish": "Fish", "vegetables": "Vegetables and fruits", "jewel": "Jewellery", "salon": "Salon", "electronics": "Electronics", "footwear": "Footwear", "toys": "Gifts and toys", "chicken": "Fresh meat", "sports": "Sports goods", "computers": "Computers", "bags": "Bags and watches", "coffee": "Coffee", "fastfood": "Fast food", "sweets": "Sweets", "juice": "Fresh juice", "icecream": "Ice cream", "hardware": "Hardware and paints", "xerox": "Xerox and stationery", "rice": "Rice", "cycle": "Cycles", "vessels": "Vessels"}
const PAINT := [Color(0.62, 0.07, 0.07), Color(0.06, 0.20, 0.46), Color(0.05, 0.34, 0.18), Color(0.92, 0.72, 0.10), Color(0.90, 0.88, 0.82), Color(0.42, 0.08, 0.32), Color(0.84, 0.36, 0.05), Color(0.07, 0.08, 0.10), Color(0.04, 0.38, 0.42), Color(0.80, 0.10, 0.22)]
const NEAR := 45.0                   # farther away than this a board would be a lie
const ADV := [0.2, 0.286, 0.375, 0.702, 0.554, 0.792, 0.664, 0.199, 0.292, 0.292, 0.338, 0.546, 0.219, 0.363, 0.214, 0.334, 0.6, 0.384, 0.519, 0.515, 0.589, 0.526, 0.556, 0.476, 0.562, 0.557, 0.241, 0.25, 0.486, 0.511, 0.483, 0.488, 1.052, 0.618, 0.614, 0.575, 0.663, 0.544, 0.528, 0.658, 0.668, 0.294, 0.405, 0.603, 0.51, 0.793, 0.674, 0.7, 0.578, 0.701, 0.604, 0.544, 0.548, 0.66, 0.621, 0.848, 0.599, 0.568, 0.559, 0.294, 0.355, 0.305, 0.482, 0.498, 0.302, 0.533, 0.58, 0.486, 0.576, 0.542, 0.422, 0.558, 0.577, 0.272, 0.276, 0.538, 0.275, 0.839, 0.575, 0.578, 0.575, 0.577, 0.404, 0.481, 0.391, 0.574, 0.533, 0.776, 0.513, 0.536, 0.478, 0.323, 0.274, 0.323, 0.489]
## chunk -> [[name, x, z, trade]]. The places you can enter already have their board.
static func of(p: Place) -> Dictionary:
	var L = p.head.get("boards"); var f := "res://data/names/%s.json" % p.id
	if L == null and FileAccess.file_exists(f): L = JSON.parse_string(FileAccess.get_file_as_string(f))
	var out := {}; if not L is Array: return out
	var has := {}; for q in p.head.get("facilities", []): has[str(q.get("n", "")).to_lower()] = true
	for q in L:
		if has.has(str(q[0]).to_lower()): continue
		var c := Vector2i(floori((q[1] + p.R) / p.CH), floori((q[2] + p.R) / p.CH)); if not out.has(c): out[c] = []
		out[c].append(q)
	return out
## The nearest free name to a point, taken out of the list. office: names of offices, else of shops.
static func take(list: Array, at: Vector3, office: bool) -> Array:
	var bd := NEAR * NEAR; var best := -1
	for i in list.size():
		var q: Array = list[i]; if (q[3] == "x") != office: continue
		var d := Vector2(q[1] - at.x, q[2] - at.z).length_squared(); if d < bd: bd = d; best = i
	return list.pop_at(best) if best >= 0 else []
static func width(t: String) -> float:
	var w := 0.0; for i in t.length(): w += ADV[clampi(t.unicode_at(i) - 32, 0, 94)]
	return w
## One line of letters, centred on c, facing f. a: letter size at most, w: room. Colour alpha 1: cream letters, 0: dark letters.
static func line(b: MeshBuilder, t: String, c: Vector3, right: Vector3, w: float, a: float, paint: Color) -> void:
	var L := width(t); a = minf(a, w / maxf(L, 0.1)); var dark := paint.get_luminance() > 0.45; var col := Color(paint, 0.0 if dark else 1.0); var x := -L * a / 2; var up := Vector3.UP * a
	for i in t.length():
		var k := clampi(t.unicode_at(i) - 32, 0, 94); var v: float = ADV[k]
		if k > 0: var u := Rect2(((k % 10) * 102 + 51 - v * 42 - 1.0) / 1024.0, ((k / 10) * 102 + 8) / 1024.0, (v * 84 + 2.0) / 1024.0, 92.0 / 1024.0); var p := c + right * x; var r := right * (v * a); b.quad("letters", p - up * 0.55, p + r - up * 0.55, p + r + up * 0.545, p + up * 0.545, col, Color(0, 0, 0, 0), u)
		x += v * a
static func paint_of(n: String) -> Color: return PAINT[absi(hash(n)) % PAINT.size()]
## The words on a shop board that Shops has built (own colour).
static func board(b: MeshBuilder, W: float, H: float, q: Array) -> void:
	var w := minf(W - 0.14, 6.4) - 0.3; var y := H - 0.24; var c := paint_of(q[0]); line(b, q[0], Vector3(0, y + 0.57, 0.225), Vector3.RIGHT, w, 0.50, c); line(b, CAPTION.get(q[3], ""), Vector3(0, y + 0.19, 0.225), Vector3.RIGHT, w, 0.21, c)
## A board that stands out from the wall on the first floor, to be read from both sides.
static func flag(b: MeshBuilder, x: float, y: float, q: Array) -> void:
	var c := paint_of(q[0]); var n: String = q[0]; var two := [n]; if n.length() > 13 and " " in n: var m := n.length() / 2; var a := n.rfind(" ", m); var e := n.find(" ", m); var k := a if e < 0 or (a > 0 and m - a <= e - m) else e; two = [n.substr(0, k), n.substr(k + 1)]
	b.box("signpaint", Vector3(x, y, 0.92), Vector3(0.08, 0.72, 1.35), c, "flrtdb"); for z in [0.12]: for h in [-0.24, 0.24]: b.box("metal", Vector3(x, y + h, z), Vector3(0.04, 0.04, 0.28), Color(0.3, 0.3, 0.3), "tdlr")
	for s in [-1.0, 1.0]: for i in two.size(): line(b, two[i], Vector3(x + s * 0.044, y + (0.0 if two.size() == 1 else 0.16 - 0.32 * i), 0.92), Vector3(0, 0, -s), 1.24, 0.30, c)
## A cloth banner across the road on two bamboo poles, in the language of the state, to be read from both sides.
const ROW := {"Tamil Nadu": 0, "Puducherry": 0, "Kerala": 1, "Karnataka": 2, "Telangana": 3, "Andhra Pradesh": 3}
static func banner(b: MeshBuilder, state: String, a: Vector3, z: Vector3, k: int) -> void:
	for p in [a, z]: b.lathe("bark", p, [Vector2(0.06, 0), Vector2(0.05, 6.9)], 7, Color(0.82, 0.72, 0.44))
	var h := 1.05; var d := z - a; var L := Vector2(d.x, d.z).length(); var w := minf(L - 0.5, h * 8.0); var i: int = ROW.get(state, 4) * 4 + k % 4; var U := Rect2((i % 2) * 0.5, (i / 2) * 0.1, 0.5, 0.1); var t := (1.0 - w / L) / 2; var N := 8; var n := Vector3(-d.z, 0, d.x).normalized() * 0.02
	for s in [1, -1]: for j in N:
		var q := func(x: float) -> Vector3: var e := x if s > 0 else 1.0 - x; return a.lerp(z, lerpf(t, 1.0 - t, e)) + Vector3.UP * (5.75 - 0.30 * 4.0 * e * (1.0 - e)) + n * s
		var u := float(j) / N; var v := float(j + 1) / N; var A: Vector3 = q.call(u); var B: Vector3 = q.call(v); b.quad("banner", A, B, B + Vector3.UP * h, A + Vector3.UP * h, Color.WHITE, Color(0, 0, 0, 0), Rect2(U.position.x + U.size.x * u, U.position.y, U.size.x / N, U.size.y))
	for e in [[a, a.lerp(z, t)], [z, z.lerp(a, t)]]: for y in [5.78, 5.75 + h]: var A: Vector3 = e[0] + Vector3.UP * (y + 0.1); var B: Vector3 = e[1] + Vector3.UP * y; b.quad("wire", A, B, B + Vector3.UP * 0.03, A + Vector3.UP * 0.03, Color(0.3, 0.25, 0.18))
