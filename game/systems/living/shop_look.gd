class_name ShopLook extends Node3D
## Rebuilding a shop that belongs to you: its name, the board and the sun roof outside, the walls and shelves inside, plants and lamps before the door.
## Kept beside the shop in Trade.shop(key).look. The new front stands before the old one; the room asks here for its colours.
const BOARD := [["Bottle green", Color(0.02, 0.27, 0.17)], ["Deep blue", Color(0.04, 0.15, 0.42)], ["Red", Color(0.55, 0.05, 0.06)], ["Turmeric", Color(0.88, 0.60, 0.06)], ["Black and gold", Color(0.05, 0.05, 0.06)], ["Rose", Color(0.70, 0.14, 0.36)], ["Teal", Color(0.02, 0.36, 0.38)], ["White", Color(0.92, 0.91, 0.87)]]
const WALLS := [["Cream", Color(0.95, 0.91, 0.82)], ["White", Color(0.95, 0.95, 0.94)], ["Mint", Color(0.72, 0.88, 0.76)], ["Sky", Color(0.72, 0.84, 0.94)], ["Turmeric", Color(0.96, 0.82, 0.48)], ["Rose", Color(0.94, 0.76, 0.76)], ["Brick", Color(0.72, 0.40, 0.30)], ["Dark blue", Color(0.16, 0.22, 0.36)]]
const SHELVES := [["Teak", Color(0.50, 0.32, 0.19)], ["White", Color(0.92, 0.92, 0.90)], ["Black steel", Color(0.10, 0.10, 0.12)], ["Light oak", Color(0.76, 0.60, 0.40)], ["Red paint", Color(0.60, 0.08, 0.07)], ["Blue paint", Color(0.08, 0.28, 0.52)]]
const ROOFS := [["None", null], ["Red and white", Color(0.72, 0.08, 0.08)], ["Green and white", Color(0.05, 0.42, 0.20)], ["Blue and white", Color(0.07, 0.25, 0.58)], ["Yellow and white", Color(0.90, 0.62, 0.05)]]
const PARTS := {"board": ["The board", BOARD, 1500], "roof": ["The sun roof", ROOFS, 2200], "wall": ["Walls inside", WALLS, 2400], "shelf": ["Shelves", SHELVES, 3800]}
var main: Node
var _root: Node3D
static func of_key(k: String) -> Dictionary: return Trade.book().shops.get(k, {}).get("look", {})
static func of(f: Dictionary) -> Dictionary: return of_key(Tasks.key(f)) if World.P and f.has("p") and GameState.owned.has(Tasks.key(f)) else {}
static func colour(f: Dictionary, part: String, c: Color) -> Color:
	var l := of(f); return PARTS[part][1][int(l[part])][1] if l.has(part) else c
static func _keep(k: String, part: String, v: Variant) -> void:
	var s := Trade.shop(k); var l: Dictionary = s.get("look", {}); l[part] = v; s["look"] = l; s.name = minf(1.0, float(s.name) + 0.03)      # people like to look at what is new
func arrive() -> void: dress()
# --- the pages -----------------------------------------------------------------------------
func open(k: String) -> void:
	var l := of_key(k); var r := []
	r.append({"n": "A new name", "p": "₹500", "d": "Now: " + str(GameState.owned[k].name), "f": func(): main.board.close(); main.typing.open(rename.bind(k), "The name on the board, for example: Anbu Stores")})
	for p in PARTS: r.append({"n": PARTS[p][0], "p": "₹" + Store.money(PARTS[p][2]), "d": "Now: " + (PARTS[p][1][int(l[p])][0] if l.has(p) else "as it was"), "f": part.bind(k, p)})
	r.append({"n": "Plants and lamps before the door", "p": "" if l.has("green") else "₹1,200", "d": "They stand there" if l.has("green") else "Two pots, two lamps, a mat", "f": func(): if not of_key(k).has("green") and main.life.pay(1200, "Building work"): _keep(k, "green", 1); _done(k)})
	r.append({"n": "Back", "f": main.trade.manage.bind(k)}); main.board.open("Rebuild " + str(GameState.owned[k].name), "The painters and the carpenter come at once.", r)
func part(k: String, p: String) -> void:
	var r := []; var l := of_key(k)
	for i in PARTS[p][1].size(): var q: Array = PARTS[p][1][i]; r.append({"n": q[0] + ("   (now)" if int(l.get(p, -1)) == i else ""), "p": "₹" + Store.money(PARTS[p][2]), "c": q[1] if q[1] != null else Style.INK, "f": choose.bind(k, p, i)})
	r.append({"n": "Back", "f": open.bind(k)}); main.board.open(PARTS[p][0], "Which one?", r)
func choose(k: String, p: String, i: int) -> bool:
	if int(of_key(k).get(p, -1)) == i or not main.life.pay(PARTS[p][2], "Building work"): return false
	_keep(k, p, i); _done(k); return true
func rename(t: String, k: String) -> void:
	t = t.strip_edges().left(26); if t == "" or not GameState.owned.has(k) or not main.life.pay(500, "Painter"): return
	GameState.owned[k].name = t; _keep(k, "name", t); _done(k)
func _done(k: String) -> void:
	Sfx.play("complete", -8); dress(); var r: Interior = main.life.room; if r and Tasks.key(r.f) == k: GameState.toast.emit("The workers are done", "Go out and in again to see the room.")
	else: GameState.toast.emit("The workers are done", str(GameState.owned[k].name))
	open(k)
# --- outside -------------------------------------------------------------------------------
func dress() -> void:
	if _root: _root.queue_free()
	_root = Node3D.new(); add_child(_root); if World.P == null: return
	for f in World.P.head.get("facilities", []): var l := of(f); if ["board", "roof", "green", "name"].any(func(q): return l.has(q)): _front(f, l)
func _front(f: Dictionary, l: Dictionary) -> void:
	var g: Dictionary = f.get("front", {}); var wide := g.size() > 0; var out: Vector3 = g.out if wide else Vector3(sin(f.yaw), 0, cos(f.yaw)); var W: float = minf(g.w - 0.14, 6.4) if wide else 2.1; var o: Vector3 = g.mid if wide else Vector3(f.p[0], 0, f.p[2]) - out * 0.35
	if not wide: o.y = World.P.height(o.x, o.z)
	var b := MeshBuilder.new(); var c: Color = BOARD[int(l.get("board", 0))][1]; var ink := Color(0.10, 0.06, 0.04) if c.get_luminance() > 0.35 else (Color(0.96, 0.80, 0.42) if int(l.get("board", 0)) == 4 else Color(1, 0.96, 0.86)); var y := 3.43 if wide else 2.75; var H := 0.96 if wide else 0.72; var z := 0.27 if wide else 0.02
	var m := MeshInstance3D.new(); var n: String = Life.title(f)
	if l.has("board") or l.has("name"):
		b.box("signpaint", Vector3(0, y, z - 0.03), Vector3(W + 0.03, H, 0.09 if wide else 0.17), c, "fblrtd"); var gold := Color(0.93, 0.76, 0.38)
		for s in [-1, 1]: b.box("gold", Vector3(0, y + s * (H / 2 - 0.03), z + (0.02 if wide else 0.06)), Vector3(W + 0.05, 0.045, 0.03), gold, "fblrtd"); b.box("gold", Vector3(s * (W / 2 - 0.01), y, z + (0.02 if wide else 0.06)), Vector3(0.045, H, 0.03), gold, "fblrtd")
		for i in (4 if wide else 2): var x := W * ((i + 0.5) / (4.0 if wide else 2.0) - 0.5); b.box("metal", Vector3(x, y + H / 2 + 0.12, z + 0.16), Vector3(0.03, 0.03, 0.40), Color(0.15, 0.15, 0.16), "fblrtd"); b.box("bulb", Vector3(x, y + H / 2 + 0.07, z + 0.36), Vector3(0.16, 0.06, 0.10), Color(1, 0.88, 0.66), "fblrd")
		var a: Label3D = main.hubs._text(n, W - 0.3, H * 0.50, ink, 0.012); a.position = Vector3(0, y + H * 0.13, z + (0.03 if wide else 0.075)); a.visibility_range_end = 130; m.add_child(a); var t: Label3D = main.hubs._text(Life.TITLE.get(f.t, str(f.t).capitalize()), W - 0.4, H * 0.22, Color(ink, 0.85), 0.004); t.position = Vector3(0, y - H * 0.28, a.position.z); m.add_child(t)
	if int(l.get("roof", 0)) > 0:
		var k: Color = ROOFS[int(l.roof)][1]; var N := maxi(6, int(W / 0.42) / 2 * 2 + 1); var aw := (W + 0.1) / N; var y1 := 2.94 if wide else 2.36; var y0 := y1 - 0.46; var dz := 1.35
		for i in N:
			var x := -W / 2 - 0.05 + i * aw; var cc := k if i % 2 == 0 else Color(0.93, 0.91, 0.86); var q := [Vector3(x, y0, z + dz), Vector3(x + aw, y0, z + dz), Vector3(x + aw, y1, z), Vector3(x, y1, z)]
			b.quad("fabric", q[0], q[1], q[2], q[3], cc); b.quad("fabric", q[1] - Vector3.UP * 0.012, q[0] - Vector3.UP * 0.012, q[3] - Vector3.UP * 0.012, q[2] - Vector3.UP * 0.012, cc.darkened(0.3))
			for e in 4: var u0 := x + aw * e / 4.0; var u1 := x + aw * (e + 1) / 4.0; var d0: float = 0.13 + 0.07 * sin(PI * e / 4.0); var d1: float = 0.13 + 0.07 * sin(PI * (e + 1) / 4.0); var A := Vector3(u0, y0, z + dz); var B := Vector3(u1, y0, z + dz); b.quad("fabric", A - Vector3.UP * d0, B - Vector3.UP * d1, B, A, cc.darkened(0.06)); b.quad("fabric", B - Vector3.UP * d1, A - Vector3.UP * d0, A, B, cc.darkened(0.3))
		for s in [-1, 1]: b.box("metal", Vector3(s * W / 2, y0 + 0.01, z + dz / 2), Vector3(0.03, 0.03, dz), Color(0.3, 0.3, 0.32), "fblrtd")
	if l.has("green"):
		for s in [-1, 1]:
			var p := Vector3(s * (W / 2 - 0.15), 0.06, z + 0.30); b.lathe("paint", p, [Vector2(0.15, 0), Vector2(0.13, 0.05), Vector2(0.21, 0.36), Vector2(0.23, 0.40), Vector2(0.19, 0.40), Vector2(0.0, 0.36)], 12, Color(0.58, 0.24, 0.13))
			for i in 16: var a := i * 2.4; FishFarm.leaf(b, p + Vector3.UP * 0.36, Vector3(cos(a), 0, sin(a)) * (0.18 + 0.02 * (i % 5)), 0.35 + 0.05 * (i % 4), 0.045, Color(0.14, 0.40, 0.10).lightened(0.03 * (i % 4)), 0.5)
			b.box("metal", Vector3(s * (W / 2 - 0.02), 2.0, z + 0.06), Vector3(0.05, 0.05, 0.16), Color(0.12, 0.12, 0.13), "fblrtd"); b.box("bulb", Vector3(s * (W / 2 - 0.02), 1.92, z + 0.15), Vector3(0.11, 0.17, 0.11), Color(1, 0.86, 0.62), "fblrtd")
	m.mesh = b.commit(); m.visibility_range_end = 150; m.transform = Transform3D(Basis(Vector3.UP, atan2(out.x, out.z)), o); m.set_meta("k", Tasks.key(f)); _root.add_child(m)
