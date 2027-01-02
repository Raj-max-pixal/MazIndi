class_name Closet
## Shirt and trousers are two things. What hangs on the upper body is GameState.outfit, as always; the trousers are the lower half of any set you own, kept in
## more["legs"] (the number of that set). Kurtas go with jeans, a veshti, a lungi or a suit stays one piece. Also the page of the wardrobe at home.
const TABS := [["top", "Shirts"], ["legs", "Trousers"], ["shoes", "Shoes"], ["gear", "Accessories"], ["hair", "Hair"], ["beard", "Beard"], ["face", "Face"], ["who", "Who you are"]]
## name, colour of the hairs; natural ones take the colour of the picture
const BEARD := {"": ["Natural", Color(0, 0, 0)], "brown": ["Brown", Color(0.30, 0.17, 0.08)], "henna": ["Henna red", Color(0.46, 0.15, 0.05)], "gold": ["Golden", Color(0.66, 0.46, 0.20)], "grey": ["Salt and pepper", Color(0.46, 0.45, 0.44)], "white": ["White", Color(0.86, 0.85, 0.82)], "blue": ["Blue", Color(0.08, 0.20, 0.55)], "green": ["Green", Color(0.06, 0.36, 0.16)]}
const HAIR := ["", "hair_brown", "hair_red", "hair_blond", "hair_grey", "hair_green", "hair_blue", "hair_pink", "hair_orange"]
static var tab := "top"
static var _dyed := {}

# --- two halves ---------------------------------------------------------------------------------
static func _R(i: int) -> Dictionary: var o: Array = Goods.OUTFITS[i]; return o[5] if o.size() > 5 else {}
## Can the trousers of this set be worn with another shirt, and another pair with its shirt?
static func two(i: int) -> bool:
	if i < 0 or i >= Goods.OUTFITS.size() or HeroChoice.hers(i): return false
	return not Goods.OUTFITS[i][4] in ["hero_veshti", "hero_suit"] and not String(_R(i).get("bottom", "")).begins_with("man_lungi")
## The set whose trousers are on now, -1 when the clothes are one piece.
static func legs() -> int:
	if not two(GameState.outfit): return -1
	var i := int(GameState.more.get("legs", -1)); return i if two(i) else GameState.outfit
static func on(i: int) -> void:      # another shirt: the trousers stay
	var l := legs(); if l < 0: l = int(GameState.more.get("legs", -1))
	GameState.outfit = i; if two(i) and two(l): GameState.more["legs"] = l
static func whole(i: int) -> void: GameState.outfit = i; GameState.more.erase("legs")
static func pull(i: int) -> void: if two(i): GameState.more["legs"] = i
static var _ends := {}
## The lowest line of a shirt and the highest of a pair of trousers, in front; do they leave skin between them?
static func short_of(top: String, bottom: String) -> bool:
	var k := top + "|" + bottom; if not _ends.has(k): _ends[k] = _edge(top, false) > _edge(bottom, true) - 0.015
	return _ends[k]
static func _edge(what: String, up: bool) -> float:
	if what == "": return 0.0 if not up else 2.0
	var m := what.get_slice(":", 0); var n := what.get_slice(":", 1) if ":" in what else ("bottom" if up else "top"); var a := Wardrobe.piece(m, n, Wardrobe.body("hero").joints); if a.is_empty(): return 0.0 if not up else 2.0
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var o := 9.0; var cols := []; cols.resize(6); cols.fill(-9.0 if up else 9.0)      # six strips over the belly and the back: the worst one counts
	for p in v:
		if absf(p.x) > 0.12: continue
		var i := clampi(int((p.x + 0.12) / 0.08), 0, 2) + (3 if p.z < 0.0 else 0); cols[i] = maxf(cols[i], p.y) if up else minf(cols[i], p.y)
	o = cols.min() if up else cols.max(); return o
const DOWN := ["baggy", "cuff", "short", "patb", "cargo", "bare"]
## What is worn now, as one row of Goods.OUTFITS.
static func row() -> Array:
	var i := clampi(GameState.outfit, 0, Goods.OUTFITS.size() - 1); var l := legs(); if l < 0 or l == i: return Goods.OUTFITS[i]
	var o: Array = (Goods.OUTFITS[i] as Array).duplicate(); var R: Dictionary = _R(i).duplicate(); var L := _R(l); for k in DOWN: R.erase(k); if L.has(k): R[k] = L[k]
	R["bottom"] = L.get("bottom", String(Goods.OUTFITS[l][4]) + ":bottom"); o[2] = Goods.OUTFITS[l][2]
	if short_of(String(R.get("top", String(o[4]) + ":top")), String(R.bottom)):      # a tucked shirt over low trousers would show a hole: its own cut of trousers, in the colour of the others
		R.erase("bottom"); for k in ["cargo", "patb", "baggy"]: R.erase(k)
		if (o[2] as Color).s < 0.05 and (o[2] as Color).v > 0.97 and String(Goods.OUTFITS[l][4]) in ["hero_stripe", "hero_jacket"]: o[2] = Color(0.36, 0.42, 0.56)
	if o[4] == "hero_formal" and not R.has("accent"): R["accent"] = "hero_formal:accent"; R["ac"] = Color(0.10, 0.07, 0.05)      # a tucked shirt needs its belt
	if o.size() > 5: o[5] = R
	else: o.append(R)
	return o
## Every pair of trousers once: many sets share the same.
static func _look(i: int) -> String: var R := _R(i); var c: Color = Goods.OUTFITS[i][2]; return "%s %s %s %s %s %s" % [R.get("bottom", String(Goods.OUTFITS[i][4])), R.get("patb", ""), R.get("short", 0), R.get("cargo", 0), snappedf(R.get("baggy", 0.0), 0.3), c.to_html(false).substr(0, 1) + c.to_html(false).substr(2, 1) + c.to_html(false).substr(4, 1)]
static func pairs(mine: bool) -> Array:
	var seen := {}; var o := []
	for i in (GameState.wardrobe if mine else range(Goods.OUTFITS.size())): if two(int(i)) and not seen.has(_look(int(i))): seen[_look(int(i))] = 1; o.append(int(i))
	if mine: for i in GameState.more.get("trousers", []): if two(int(i)) and not seen.has(_look(int(i))): seen[_look(int(i))] = 1; o.append(int(i))
	return o
static func has(i: int) -> bool: var k := _look(i); return pairs(true).any(func(j): return _look(j) == k)
static func colour(c: Color) -> String:
	if c.s < 0.16: return "white" if c.v > 0.82 else ("light grey" if c.v > 0.58 else ("grey" if c.v > 0.28 else "black"))
	if c.v < 0.17: return "black"
	var h := c.h * 360.0; var n := "red" if h < 14 or h > 345 else ("brown" if h < 46 and c.v < 0.55 else ("khaki" if h < 56 else ("olive" if h < 80 else ("green" if h < 165 else ("teal" if h < 195 else ("blue" if h < 255 else "maroon"))))))
	return ("dark " if c.v < 0.34 and n != "brown" else "") + n
static func name_of(i: int) -> String:
	var R := _R(i); var c: Color = Goods.OUTFITS[i][2]; var base: String = Goods.OUTFITS[i][4]; var b := String(R.get("bottom", base))
	var n := "jeans" if R.get("patb", "") == "denim" or not R.has("bottom") and base in ["hero", "hero_stripe", "hero_jacket"] else ("cargos" if R.has("cargo") else ("pyjama" if b == "man_kurta" else "trousers")); if R.has("short"): n = "shorts"
	elif float(R.get("baggy", 0.0)) > 0.7: n = "wide " + n
	return (colour(c) + " " + n).capitalize().to_lower().left(1).to_upper() + (colour(c) + " " + n).substr(1)
static func price(i: int) -> int: return clampi(int(Goods.OUTFITS[i][3]) * 45 / 1000 * 10, 190, 1900)
static func shirt(i: int) -> String: return String(Goods.OUTFITS[i][0]).get_slice(",", 0) if two(i) else String(Goods.OUTFITS[i][0])

# --- the beard in a colour ------------------------------------------------------------------------
static func dye(t: Texture2D, key: String) -> Texture2D:
	var k := String(GameState.more.get("beard_c", "")); if k == "" or not BEARD.has(k) or t == null: return t
	var id := key + k; if _dyed.has(id): return _dyed[id]
	var m := t.get_image(); if m == null: return t
	m = m.duplicate(); if m.is_compressed(): m.decompress()
	m.clear_mipmaps(); m.convert(Image.FORMAT_RGBA8); var c: Color = BEARD[k][1]; var d := m.get_data(); var r := int(c.r * 255); var g := int(c.g * 255); var b := int(c.b * 255)
	for i in range(0, d.size(), 4):
		if d[i + 3] == 0: continue
		var v := 0.72 + 0.9 * float(d[i] + d[i + 1] + d[i + 2]) / 765.0      # every hair keeps its own light and shade
		d[i] = mini(int(r * v), 255); d[i + 1] = mini(int(g * v), 255); d[i + 2] = mini(int(b * v), 255)
	m.set_data(m.get_width(), m.get_height(), false, Image.FORMAT_RGBA8, d); m.generate_mipmaps(); _dyed[id] = ImageTexture.create_from_image(m); return _dyed[id]

# --- the page -------------------------------------------------------------------------------------
static func page(S: Store, v: VBoxContainer) -> void:
	var P: Player = S.main.player; var w := HeroChoice.woman(); S._sub.text = "Everything here is yours. A and D turn you round, the wheel brings you nearer."; S._cash.text = ""
	var h := HFlowContainer.new(); v.add_child(h); if w and tab in ["legs", "beard", "hair"]: tab = "top"
	for t in TABS:
		if w and t[0] in ["legs", "beard", "hair"]: continue
		var b := Style.button("Clothes" if w and t[0] == "top" else t[1], 17, func(): tab = t[0]; S.fill()); h.add_child(b); if t[0] == tab: b.add_theme_stylebox_override("normal", Style.box(Style.VERM, 5, 12))
	var done := func(): Goods.dress(P); S.fill()
	match tab:
		"top":
			for i in HeroChoice.closet(): var n := int(i); _line(v, shirt(n) if not w else Goods.OUTFITS[n][0], Goods.OUTFITS[n][1] if Goods.OUTFITS[n][1] != Color.WHITE or two(n) else Goods.OUTFITS[n][2], "On" if GameState.outfit == n else ("" if two(n) else "one piece"), GameState.outfit == n, func(): on(n); GameState.count("dress"); done.call())
		"legs":
			if legs() < 0: v.add_child(_say("What you are wearing is one piece. Put on a shirt first, then the trousers can be changed.")); return
			for i in pairs(true): var n := int(i); var yes := _look(legs()) == _look(n); _line(v, name_of(n), Goods.OUTFITS[n][2], "On" if yes else "", yes, func(): pull(n); GameState.count("dress"); done.call())
		"shoes", "gear":
			var L := Goods.ITEMS.keys().filter(func(id): return (Goods.ITEMS[id].slot == "shoes" if tab == "shoes" else Goods.ITEMS[id].slot in ["cap", "eyes", "ears", "neck", "wrist", "back"]) and Goods.owned(id))
			if L.is_empty(): v.add_child(_say("Nothing yet. Caps, glasses, watches, chains and bags are sold in the accessory shop and the jewellery shop."))
			for id in L: _line(v, Goods.ITEMS[id].n, Goods.ITEMS[id].get("c", Color.GRAY), "On" if Goods.worn(id) else "", Goods.worn(id), func(): Goods.use(id, P); S.fill())
		"hair":
			_choice(v, "Style", Wardrobe.CUTS, String(GameState.more.get("cut", "")), func(k): GameState.more["cut"] = k; done.call())
			var N := {}; for k in HAIR: N[k] = Goods.info(k).n if k != "" else "Black"
			var at := String(GameState.worn.get("hair", "")); _choice(v, "Colour", N, "" if at == "hair_black" else at, func(k): Salon._dye(k); done.call())
		"beard":
			_choice(v, "Cut", Wardrobe.BEARDS, String(GameState.more.get("beard", "")), func(k): GameState.more["beard"] = k; Body.book().beard = 0.0; done.call())
			var N := {}; for k in BEARD: N[k] = BEARD[k][0]
			_choice(v, "Colour", N, String(GameState.more.get("beard_c", "")), func(k): GameState.more["beard_c"] = k; done.call())
		"face":
			if w: HeroChoice.page(S, v)
			else:
				for q in Wardrobe.FACE + [["body", "Body", "slim", "broad"]]: Salon._row(v, q, P, S)
		"who": for q in HeroChoice.WHO: _line(v, q[1], Style.MARI, q[2], q[0] == HeroChoice.now(), func(): HeroChoice.be(q[0], P); S.fill())
static func _say(t: String) -> Label: var l := Style.label(t, 17, Style.DIM); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; return l
static func _line(v: Control, t: String, c: Color, right: String, is_on: bool, f: Callable) -> void:
	var b := Style.button("", 18, f); b.custom_minimum_size = Vector2(0, 46); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.set_meta("id", t); b.add_theme_stylebox_override("normal", Style.box(Style.VERM if is_on else Color(Style.PLUM, 0.75), 6, 12)); v.add_child(b)
	var sw := ColorRect.new(); c.a = 1.0; sw.color = c; sw.position = Vector2(12, 9); sw.size = Vector2(28, 28); sw.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(sw)
	var l := Style.label(t, 18, Style.CREAM, false, 600); l.position = Vector2(54, 10); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(l)
	var r := Style.label(right, 14, Style.CREAM if is_on else Style.DIM); r.anchor_left = 1; r.anchor_right = 1; r.offset_left = -230; r.offset_right = -14; r.offset_top = 13; r.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(r)
static func _choice(v: Control, title: String, L: Dictionary, now: String, f: Callable) -> void:
	v.add_child(Style.label(title, 17, Style.MARI)); var h := HFlowContainer.new(); v.add_child(h)
	for k in L: var b := Style.button(L[k], 17, f.bind(k)); b.set_meta("id", title + k); h.add_child(b); if k == now: b.add_theme_stylebox_override("normal", Style.box(Style.VERM, 5, 12))
