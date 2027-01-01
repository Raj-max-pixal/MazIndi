class_name Salon
## The chair in front of the mirror: change the face with sliders, the hair, the beard and the body, look at it at once, pay only for what you keep.
## Everything is a number in GameState.more["face"] (-1..1 for each slider, see Wardrobe.FACE), so any later way of making a face only has to call put().
const PRICE := {"face": 500, "hair": 120, "beard": 60, "ink": 400}
const TABS := [["face", "Change face"], ["hair", "Hair"], ["beard", "Beard"], ["ink", "Tattoo"]]
static var tab := "face"
static var was := {}
static var pic: Image                  # the face from the photo, only in memory
static var says := ""
static var _run := false
static var _ask: FileDialog
static func book() -> Dictionary: return {"dye": String(GameState.worn.get("hair", "")), "face": (GameState.more.get("face", {}) as Dictionary).duplicate(), "cut": String(GameState.more.get("cut", "")), "beard": String(GameState.more.get("beard", "")), "beard_c": String(GameState.more.get("beard_c", "")), "ink": Ink.book().duplicate()}
static func start() -> void: was = book(); tab = "face"; says = ""; pic = null; if PhotoFace.kept(): pic = Image.load_from_file(PhotoFace.COPY)
## Sets the whole face at once from numbers: unknown names are left out, all others are kept between -1 and 1.
static func put(d: Dictionary, P: Player = null) -> void:
	var f := {}; for q in Wardrobe.FACE: if d.has(q[0]) and absf(float(d[q[0]])) > 0.02: f[q[0]] = snappedf(clampf(float(d[q[0]]), -1.0, 1.0), 0.05)
	if d.has("body") and absf(float(d.body)) > 0.02: f["body"] = snappedf(clampf(float(d.body), -1.0, 1.0), 0.1)
	if d.has("tone"): f["tone"] = clampi(int(d.tone), 0, People.TONES.size() - 1)
	GameState.more["face"] = f; if P: Goods.dress(P)
static func changed() -> int:      # what it costs
	var n := book(); var c := 0; if n.face.hash() != was.face.hash(): c += PRICE.face
	if n.cut != was.cut or n.dye != was.dye: c += PRICE.hair
	if n.beard != was.beard or n.beard_c != was.beard_c: c += PRICE.beard
	for k in Ink.PLACES: if n.ink.get(k, "") != was.ink.get(k, ""): c += PRICE.ink      # taking one off costs the same as putting one on
	return c
static func back(P: Player) -> void:
	if was.is_empty(): return
	var same := changed() == 0; GameState.more["face"] = was.face.duplicate(); GameState.more["cut"] = was.cut; GameState.more["beard"] = was.beard; GameState.more["beard_c"] = was.beard_c; _dye(was.dye); GameState.more["ink"] = was.ink.duplicate(); if not same: Goods.dress(P)
static func _dye(id: String) -> void:
	if id == "": GameState.worn.erase("hair")
	else: GameState.worn["hair"] = id
## Your own face: choose a picture, it is looked at on this computer only, and the sliders are set to what comes nearest.
static func _photo(v: VBoxContainer, P: Player, S: Store) -> void:
	var h := HBoxContainer.new(); h.name = "photo"; h.add_theme_constant_override("separation", 10); v.add_child(h); if pic: var t := TextureRect.new(); t.texture = ImageTexture.create_from_image(pic); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.custom_minimum_size = Vector2(84, 112); h.add_child(t)
	var c := VBoxContainer.new(); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(c); var f := HFlowContainer.new(); c.add_child(f)
	if Web.on(): c.add_child(Style.label("A face from your photo needs the Windows version.", 15, Style.DIM)); return
	var b := Style.button("Looking at your photo..." if _run else "Make my face from a photo", 18, func(): choose(P, S)); b.disabled = _run; b.set_meta("id", "photo"); f.add_child(b)
	if pic and not PhotoFace.kept(): f.add_child(Style.button("Keep a small copy", 15, func(): PhotoFace.keep(pic); says = "A small copy lies on this computer only."; S.fill()))
	if pic or PhotoFace.kept(): var d := Style.button("Delete my photo", 15, func(): PhotoFace.wipe(); pic = null; says = "Deleted. The face stays as it is."; S.fill()); d.set_meta("id", "wipe"); f.add_child(d)
	var l := Style.label(says if says != "" else "Your photo never leaves this computer. Nothing is sent and nothing is kept unless you say so.", 15, Style.DIM); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; c.add_child(l)
static func choosing() -> bool: return is_instance_valid(_ask) and _ask.visible
static func choose(P: Player, S: Store) -> void:
	if _run: return
	if not is_instance_valid(_ask):
		_ask = FileDialog.new(); _ask.access = FileDialog.ACCESS_FILESYSTEM; _ask.file_mode = FileDialog.FILE_MODE_OPEN_FILE; _ask.use_native_dialog = true; _ask.title = "Choose a photo of your face"; _ask.filters = PackedStringArray(["*.jpg, *.jpeg, *.png, *.webp, *.bmp ; Pictures"]); S.add_child(_ask); _ask.file_selected.connect(func(p: String): from(p, P, S)); var d := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES); if DirAccess.dir_exists_absolute(d): _ask.current_dir = d
	_ask.popup_centered(Vector2i(820, 560))
## Works beside the game. An unclear picture changes nothing.
static func from(path: String, P: Player, S: Store, helper := true) -> bool:
	if _run: return false
	_run = true; if S.on: S.fill()
	var box := [{}]; var job := WorkerThreadPool.add_task(func(): box[0] = PhotoFace.look(path, helper)); while not WorkerThreadPool.is_task_completed(job): await S.get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(job); _run = false; var r: Dictionary = box[0]; if not S.on or S._t != "salon": return false
	if not r.get("ok", false): says = String(PhotoFace.WHY.get(r.get("why", ""), PhotoFace.WHY.none)) + " Your old face stays."; S.fill(); return false
	var d: Dictionary = book().face; for q in Wardrobe.FACE: d.erase(q[0])
	d.merge(r.face, true); pic = r.pic; if r.hair != "": _dye("" if r.hair == "hair_black" else r.hair)
	GameState.more["beard"] = r.beard; Body.book().beard = 0.0; put(d, P); if P == null: Goods.dress(S.main.player)
	says = "That is the nearest I can make. The sliders below correct it."; tab = "face"; S.fill(); return true
static func fill(S: Store, v: VBoxContainer) -> void:
	var P: Player = S.main.player; var h := HFlowContainer.new(); v.add_child(h); S._sub.text = "Move a slider and look in the mirror. A and D turn you round. You pay only for what you keep."
	for t in TABS:
		var b := Style.button(t[1], 17, func(): tab = t[0]; S.fill()); h.add_child(b); if t[0] == tab: b.add_theme_stylebox_override("normal", Style.box(Style.VERM, 5, 12))
	for t in S._types: if t != "salon": h.add_child(Style.button(Goods.LABEL.get(t, GoodsNew.LABEL.get(t, t)), 17, func(): back(P); S._t = t; S.fill()))
	if HeroChoice.woman(): HeroChoice.page(S, v); return
	match tab:
		"face":
			_photo(v, P, S)
			var g := HFlowContainer.new(); g.add_theme_constant_override("h_separation", 4); v.add_child(Style.label("Skin", 16, Style.DIM)); v.add_child(g)
			for i in People.TONES.size():
				var b := Style.button(" ", 15, func(): var d: Dictionary = book().face; d["tone"] = i; put(d, P); S.fill()); b.custom_minimum_size = Vector2(44, 34); g.add_child(b); var c: Color = People.TONES[i] * Color(0.86, 0.68, 0.55); c.a = 1; var on: bool = int(book().face.get("tone", -1)) == i; var bx := Style.box(c, 5, 6); bx.set_border_width_all(3 if on else 0); bx.border_color = Style.MARI; for st in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(st, bx)
			for q in Wardrobe.FACE + [["body", "Body", "slim", "broad"]]: _row(v, q, P, S)
			v.add_child(Style.button("As I was born", 16, func(): put({}, P); S.fill()))
		"hair":
			for k in Wardrobe.CUTS: _pick(v, Wardrobe.CUTS[k], "cut", k, P, S)
			v.add_child(Style.label("Colour", 16, Style.DIM)); var g := HFlowContainer.new(); v.add_child(g)
			for k in ["", "hair_brown", "hair_red", "hair_blond", "hair_grey", "hair_green", "hair_blue", "hair_pink", "hair_orange"]:
				var b := Style.button(Goods.info(k).n if k != "" else "Black", 16, func(): _dye(k); Goods.dress(P); S.fill()); g.add_child(b); if book().dye == k or k == "" and book().dye == "hair_black": b.add_theme_stylebox_override("normal", Style.box(Style.VERM, 5, 12))
		"ink": _ink(v, P, S)
		"beard":
			for k in Wardrobe.BEARDS: _pick(v, Wardrobe.BEARDS[k], "beard", k, P, S)
			v.add_child(Style.label("Colour", 16, Style.DIM)); var g := HFlowContainer.new(); v.add_child(g); for k in Closet.BEARD: var b := Style.button(Closet.BEARD[k][0], 16, func(): GameState.more["beard_c"] = k; Goods.dress(P); S.fill()); g.add_child(b); if String(GameState.more.get("beard_c", "")) == k: b.add_theme_stylebox_override("normal", Style.box(Style.VERM, 5, 12))
	var c := changed(); if c > 0: var b := Style.button("Keep it · ₹%d" % c, 20, func(): keep(S)); b.name = "keep"; v.add_child(b); v.move_child(b, 1); v.add_child(Style.button("Back as it was", 16, func(): back(P); S.fill()))
static func keep(S: Store) -> bool:
	var c := changed(); if c <= 0: return true
	if not S.main.life.pay(c, "Salon"): return false
	was = book(); GameState.count("salon"); S.main.hud.toast("That is you now", "Not bad at all."); S.fill(); return true
## Tattoos: first the place, then the picture. Under a long sleeve you do not see it, and the page says so.
static var where := "forearm_L"
static func _ink(v: VBoxContainer, P: Player, S: Store) -> void:
	var g := HFlowContainer.new(); v.add_child(g); for k in Ink.PLACES: var b := Style.button(Ink.PLACES[k], 16, func(): where = k; S.fill()); g.add_child(b); if k == where: b.add_theme_stylebox_override("normal", Style.box(Style.TEAL, 5, 12))
	if not Ink.seen(P.rig, where): v.add_child(Style.label("Your sleeve covers this place. It shows in a shirt with short sleeves.", 15, Style.DIM))
	for k in [""] + Ink.DESIGNS.keys():
		var b := Style.button(Ink.DESIGNS.get(k, "Bare skin"), 18, _tattoo.bind(k, P, S))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_child(b); if String(Ink.book().get(where, "")) == k: b.add_theme_stylebox_override("normal", Style.box(Style.VERM, 5, 12))
	v.add_child(Style.label("₹%d for each. The needle is new, the plant in the corner has seen everything." % Ink.PRICE, 15, Style.DIM))
static func _tattoo(k: String, P: Player, S: Store) -> void:
	if k == "": Ink.book().erase(where)
	else: Ink.book()[where] = k
	Goods.dress(P); S.fill()
static func _pick(v: Control, text: String, key: String, k: String, P: Player, S: Store) -> void:
	var f := func():
		GameState.more[key] = k; if key == "beard": Body.book().beard = 0.0
		Goods.dress(P); S.fill()
	var b := Style.button(text, 18, f); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_child(b); if String(GameState.more.get(key, "")) == k: b.add_theme_stylebox_override("normal", Style.box(Style.VERM, 5, 12))
static func _row(v: Control, q: Array, P: Player, S: Store) -> void:
	var r := HBoxContainer.new(); v.add_child(r); var a := Style.label(q[1], 16, Style.CREAM, false, 600); a.custom_minimum_size = Vector2(118, 0); r.add_child(a); var lo := Style.label(q[2], 13, Style.DIM); lo.custom_minimum_size = Vector2(56, 0); r.add_child(lo)
	var s := HSlider.new(); s.min_value = -1.0; s.max_value = 1.0; s.step = 0.05; s.value = float(book().face.get(q[0], 0.0)); s.custom_minimum_size = Vector2(190, 32); s.set_meta("id", q[0]); s.add_theme_stylebox_override("slider", Style.box(Color(Style.CREAM, 0.25), 3, 3)); s.add_theme_stylebox_override("grabber_area", Style.box(Style.MARI, 3, 3)); s.add_theme_stylebox_override("grabber_area_highlight", Style.box(Style.MARI, 3, 3)); r.add_child(s); r.add_child(Style.label(q[3], 13, Style.DIM))
	s.value_changed.connect(func(x: float): S.later(func(): var d: Dictionary = book().face; d[q[0]] = x; put(d, P)))
	s.drag_ended.connect(func(_c): S.later(S.fill))
