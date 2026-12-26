class_name Shore
## What stands on the sand between the carts: a wooden tower for the lifeguard, red and white umbrellas with deck chairs to lie on, a surfboard in the sand, a red ice box with cold drinks, a water scooter on its trolley, a carved name board.
const WOOD := Color(0.56, 0.38, 0.22)
const RED := Color(0.78, 0.08, 0.07)
const WHITE := Color(0.94, 0.93, 0.90)
static func dress(B: Seaside, b: MeshBuilder) -> void:
	var n := {}; var q := B._room(13.0, 7.5, 1.9); if q != Vector2.INF: tower(B, b, q); n.tower = 1
	for i in 4:
		q = B._room(-18.0 + i * 9.0, 5.8, 1.5); if q == Vector2.INF: continue
		umbrella(B, b, q, i); n.umbrella = int(n.get("umbrella", 0)) + 1
	q = B._room(8.5, 6.5, 0.7); if q != Vector2.INF: b.xf = Transform3D(B._basis(0.3), B.loc(q.x, q.y)); board(b); n.board = 1
	q = B._room(17.5, 9.0, 0.8); if q != Vector2.INF: icebox(B, b, q); n.icebox = 1
	q = B._room(22.0, 7.0, 1.8); if q != Vector2.INF: trolley(B, b, q); n.trolley = 1
	q = B._room(0.0, 22.0, 1.4); if q != Vector2.INF: carved(B, b, q); n.sign = 1
	b.xf = Transform3D(); B.s.set_meta("shore", n)
static func post(b: MeshBuilder, a: Vector3, c: Vector3, w: float, col: Color) -> void:
	var was := b.xf; var d := c - a; var y := d.normalized(); var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized(); b.xf = was * Transform3D(Basis(x, y, x.cross(y)), (a + c) / 2); b.box("wood", Vector3.ZERO, Vector3(w, d.length(), w), col, "fblrtd"); b.xf = was
static func tower(B: Seaside, b: MeshBuilder, q: Vector2) -> void:
	b.xf = Transform3D(B._basis(), B.loc(q.x, q.y)); for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]: post(b, Vector3(x * 1.35, -0.4, z * 1.35), Vector3(x * 1.05, 2.45, z * 1.05), 0.14, WOOD); post(b, Vector3(x * 1.02, 2.5, z * 1.02), Vector3(x * 1.02, 4.55, z * 1.02), 0.09, WOOD)
		post(b, Vector3(x * 1.32, 0.2, -1.3), Vector3(x * 1.08, 2.2, 1.1), 0.08, WOOD.darkened(0.15)); post(b, Vector3(x * 1.32, 0.2, 1.3), Vector3(x * 1.08, 2.2, -1.1), 0.08, WOOD.darkened(0.15))
	for i in 9: b.box("wood", Vector3(-1.2 + i * 0.3, 2.5, 0), Vector3(0.28, 0.06, 2.6), WOOD.lightened(0.05 * (i % 3)), "fblrtd")
	for h in [2.95, 3.35]: b.box("wood", Vector3(0, h, 1.12), Vector3(2.3, 0.08, 0.06), WHITE, "fblrtd"); for x in [-1.12, 1.12]: b.box("wood", Vector3(x, h, 0), Vector3(0.06, 0.08, 2.3), WHITE, "fblrtd")
	b.lathe("tin", Vector3(0, 4.5, 0), [Vector2(1.95, 0), Vector2(1.90, 0.05), Vector2(0.0, 0.95)], 4, RED); b.lathe("tin", Vector3(0, 4.49, 0), [Vector2(0.0, 0.85), Vector2(1.90, 0.0)], 4, WHITE)
	for i in 8: b.box("wood", Vector3(0, 0.30 + i * 0.29, -1.95 + i * 0.105), Vector3(0.7, 0.05, 0.12), WOOD.lightened(0.1), "fblrtd")
	for x in [-0.36, 0.36]: post(b, Vector3(x, -0.1, -2.10), Vector3(x, 2.55, -1.12), 0.07, WOOD)
	b.xf = b.xf * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0.62, 2.95, 1.22)); for i in 16: var a := i * TAU / 16; var e := (i + 1) * TAU / 16; b.quad("gloss", Vector3(cos(a), 0, sin(a)) * 0.30, Vector3(cos(e), 0, sin(e)) * 0.30, Vector3(cos(e), 0, sin(e)) * 0.17, Vector3(cos(a), 0, sin(a)) * 0.17, RED if i % 4 < 2 else WHITE); b.quad("gloss", Vector3(cos(a), 0, sin(a)) * 0.17, Vector3(cos(e), 0, sin(e)) * 0.17, Vector3(cos(e), 0, sin(e)) * 0.30, Vector3(cos(a), 0, sin(a)) * 0.30, RED if i % 4 < 2 else WHITE)
	var m := B._man(q.x, q.y, 0.0, "man_tee", "look", 0.0, {"top": Color(0.92, 0.74, 0.06), "bottom": RED}); m.position.y += 2.53; m.player = null
	B._label(B.loc(q.x, q.y, 2.18) + B._basis() * Vector3(0, 0, 1.36), 0.0, "LIFEGUARD", 1.5, RED); B._spot(q.x, q.y - 2.2, "Ask the lifeguard", ask.bind(B))
static func ask(B: Seaside) -> void:
	var w: String = "Wild today. Up to the knees, not further!" if Weather.rain > 0.3 else ["Calm on this side. Stay left of the red flag.", "Good for a swim. The current pulls to the right, so keep an eye on my tower.", "Yesterday I pulled out two college boys. Both could swim. In the pool."][GameState.day % 3]
	B.main.life.ask("Lifeguard", w, [["Thank you", B.main.life.close]])
static func umbrella(B: Seaside, b: MeshBuilder, q: Vector2, i: int) -> void:
	b.xf = Transform3D(B._basis(), B.loc(q.x, q.y)); b.lathe("rail", Vector3(0, -0.3, 0), [Vector2(0.03, 0), Vector2(0.03, 2.75)], 8, Color(0.85, 0.85, 0.86)); var n := 12
	for k in n: var a := k * TAU / n; var e := (k + 1) * TAU / n; var top := Vector3(0, 2.55, 0); var A := Vector3(cos(a) * 1.45, 2.05, sin(a) * 1.45); var E := Vector3(cos(e) * 1.45, 2.05, sin(e) * 1.45); var c := RED if k % 2 else WHITE; b.quad("cloth", E, A, top, top, c); b.quad("cloth", A, E, top, top, c.darkened(0.2)); var d := Vector3.DOWN * 0.16; b.quad("cloth", E + d, A + d, A, E, c); b.quad("cloth", A + d, E + d, E, A, c)
	var base := b.xf
	for sd in [-0.85, 0.85]:      # wooden frame, striped cloth, the back leans away from the sea
		b.xf = base * Transform3D(Basis(Vector3.UP, sd * 0.12), Vector3(sd, 0, 0.35)); for x in [-0.30, 0.30]: post(b, Vector3(x, 0.02, 0.55), Vector3(x, 0.36, -0.40), 0.045, WOOD); post(b, Vector3(x, 0.30, -0.10), Vector3(x, 1.02, -0.86), 0.045, WOOD); post(b, Vector3(x, 0.0, -0.62), Vector3(x, 0.55, -0.35), 0.04, WOOD)
		for s in 6: var x0 := -0.28 + s * 0.093; var c: Color = Color(0.10, 0.34, 0.62) if s % 2 == i % 2 else WHITE; for g in [[Vector3(0, 0.36, 0.62), Vector3(0, 0.30, -0.18)], [Vector3(0, 0.30, -0.18), Vector3(0, 1.00, -0.84)]]: var A: Vector3 = g[0] + Vector3(x0, 0, 0); var Q: Vector3 = g[1] + Vector3(x0, 0, 0); var w := Vector3(0.093, 0, 0); b.quad("cloth", A, A + w, Q + w, Q, c); b.quad("cloth", A + w, A, Q, Q + w, c.darkened(0.2))
	var free: float = -0.85 if i % 2 else 0.85; if i < 3: var p := B._man(q.x - free, q.y + 0.10, 0.0, ["man_tee", "woman_kurta", "man_shirt"][i], "", 1.0); p.player = null; p.drop = 0.60
	B._spot(q.x + free, q.y - 0.9, "Lie down in the deck chair · ₹30", lie.bind(B, Vector2(q.x + free, q.y - 0.30)))
static func lie(B: Seaside, q: Vector2) -> void:
	var L: Life = B.main.life; if not L.pay(30, "Deck chair"): return
	var P: Player = B.main.player; L.busy = {"act": "", "sit": 1.0, "left": 7.0, "at": B.spot(q.x, q.y, 0.12), "yaw": B.yaw, "line": "You listen to the waves", "back": P.global_position, "back_yaw": P.heading, "done": _up}; L._hold_player()
static func _up() -> void: GameState.energy = minf(1.0, GameState.energy + 0.18); GameState.toast.emit("Sea, wind, nothing else", ["A crab looked at you and decided against it.", "Somebody sold you nothing for seven whole minutes.", "You counted the waves up to eleven."][randi() % 3])
## One face, turned to the side that is seen.
static func _q(b: MeshBuilder, front: bool, L: Array, c: Color) -> void:
	if front: b.quad("gloss", L[0], L[1], L[2], L[3], c)
	else: b.quad("gloss", L[1], L[0], L[3], L[2], c)
static func board(b: MeshBuilder) -> void:      # a yellow surfboard, stuck in the sand
	b.xf = b.xf * Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0, -0.25, 0)); var P := []; for i in 13: var t := i / 12.0; P.append([t * 2.2, 0.27 * pow(sin(PI * clampf(t * 0.93 + 0.05, 0, 1)), 0.55)])
	for i in 12:
		var a: Array = P[i]; var e: Array = P[i + 1]; var c := Color(0.96, 0.76, 0.05) if i != 5 and i != 7 else (RED if i == 5 else Color(0.05, 0.36, 0.60))
		for s in [1.0, -1.0]: var z: float = 0.035 * s; var L := [Vector3(-a[1], a[0], z), Vector3(a[1], a[0], z), Vector3(e[1], e[0], z), Vector3(-e[1], e[0], z)]; _q(b, s > 0, L, c)
		b.quad("gloss", Vector3(a[1], a[0], 0.035), Vector3(a[1], a[0], -0.035), Vector3(e[1], e[0], -0.035), Vector3(e[1], e[0], 0.035), WHITE); b.quad("gloss", Vector3(-a[1], a[0], -0.035), Vector3(-a[1], a[0], 0.035), Vector3(-e[1], e[0], 0.035), Vector3(-e[1], e[0], -0.035), WHITE)
static func icebox(B: Seaside, b: MeshBuilder, q: Vector2) -> void:
	b.xf = Transform3D(B._basis(0.2), B.loc(q.x, q.y)); b.box("gloss", Vector3(0, 0.24, 0), Vector3(0.78, 0.46, 0.46), RED, "fblrt"); b.box("gloss", Vector3(0, 0.50, 0), Vector3(0.82, 0.08, 0.50), WHITE, "fblrtd"); b.box("rail", Vector3(0, 0.62, 0), Vector3(0.5, 0.03, 0.03), Color(0.8, 0.8, 0.8), "fblrtd"); for x in [-0.25, 0.25]: b.box("rail", Vector3(x, 0.575, 0), Vector3(0.03, 0.09, 0.03), Color(0.8, 0.8, 0.8), "fblr")
	B._label(B.loc(q.x, q.y, 0.25) + B._basis(0.2) * Vector3(0, 0, 0.24), 0.2, "ICE COLD", 0.6, WHITE, 20.0); B._man(q.x - 0.9, q.y + 0.1, 0.2, "man_lungi", "talk"); B._spot(q.x, q.y - 0.7, "Cold lemon soda · ₹25", func(): var L: Life = B.main.life; if L.pay(25, "Lemon soda"): L._do("drink", 2.5, func(): L.eat(0.03, 3); GameState.toast.emit("Ice cold", "The bottle sings when the marble drops."), Vector3.INF, INF, "Lemon, salt, bubbles"))
static func trolley(B: Seaside, b: MeshBuilder, q: Vector2) -> void:
	b.xf = Transform3D(B._basis(0.5), B.loc(q.x, q.y)); for x in [-0.55, 0.55]: b.box("rail", Vector3(x, 0.42, 0), Vector3(0.07, 0.07, 2.9), Color(0.7, 0.7, 0.72), "fblrtd"); var was := b.xf; b.xf = was * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(x * 1.35, 0.30, -0.2)); b.lathe("cloth", Vector3(0, -0.09, 0), [Vector2(0.0, 0), Vector2(0.28, 0), Vector2(0.30, 0.09), Vector2(0.28, 0.18), Vector2(0, 0.18)], 18, Color(0.05, 0.05, 0.05)); b.xf = was
	for z in [-1.3, 0.0, 1.3]: b.box("rail", Vector3(0, 0.42, z), Vector3(1.1, 0.06, 0.07), Color(0.7, 0.7, 0.72), "fblrtd")
	for k in 9:      # the hull: pointed in front, wide behind
		var a := k / 9.0; var e := (k + 1) / 9.0; var f := func(t: float) -> Array: return [lerpf(-1.35, 1.45, t), 0.52 * (1.0 - pow(maxf(0.0, t - 0.45) / 0.55, 2.2)) + 0.02, 0.92 + 0.16 * t * t]
		var A: Array = f.call(a); var E: Array = f.call(e); var c := RED if k % 9 < 6 else WHITE
		b.quad("gloss", Vector3(A[1], A[2], A[0]), Vector3(E[1], E[2], E[0]), Vector3(-E[1], E[2], E[0]), Vector3(-A[1], A[2], A[0]), WHITE)
		for s in [1.0, -1.0]: var L := [Vector3(s * A[1], 0.62, A[0]), Vector3(s * E[1], 0.62 + 0.16 * e * e, E[0]), Vector3(s * E[1], E[2], E[0]), Vector3(s * A[1], A[2], A[0])]; var u := [Vector3(0, 0.46, A[0]), Vector3(0, 0.46 + 0.3 * e * e, E[0])]; _q(b, s < 0, L, c); _q(b, s < 0, [u[0], u[1], L[1], L[0]], WHITE)
	b.quad("gloss", Vector3(0.53, 0.92, -1.35), Vector3(-0.53, 0.92, -1.35), Vector3(-0.53, 0.46, -1.35), Vector3(0.53, 0.46, -1.35), RED); b.box("cloth", Vector3(0, 1.08, -0.45), Vector3(0.36, 0.30, 1.25), Color(0.06, 0.06, 0.07), "fblrt"); b.box("gloss", Vector3(0, 1.20, 0.50), Vector3(0.44, 0.46, 0.42), RED, "fblrt"); post(b, Vector3(-0.42, 1.48, 0.36), Vector3(0.42, 1.48, 0.36), 0.05, Color(0.05, 0.05, 0.05)); b.box("gloss", Vector3(0, 1.52, 0.66), Vector3(0.40, 0.18, 0.04), Color(0.10, 0.12, 0.15), "fblrt")
static func carved(B: Seaside, b: MeshBuilder, q: Vector2) -> void:
	b.xf = Transform3D(B._basis(PI), B.loc(q.x, q.y)); for x in [-1.25, 1.25]: post(b, Vector3(x, -0.3, 0), Vector3(x * 0.98, 2.15, 0), 0.16, WOOD.darkened(0.2)); b.lathe("wood", Vector3(x * 0.98, 2.13, 0), [Vector2(0.10, 0), Vector2(0.14, 0.06), Vector2(0.05, 0.14), Vector2(0, 0.22)], 8, WOOD)
	b.box("wood", Vector3(0, 1.55, 0), Vector3(2.7, 0.72, 0.09), WOOD.lightened(0.08), "fblrtd"); b.box("wood", Vector3(0, 1.94, 0), Vector3(2.8, 0.09, 0.13), WOOD.darkened(0.3), "fblrtd"); b.box("wood", Vector3(0, 1.16, 0), Vector3(2.8, 0.09, 0.13), WOOD.darkened(0.3), "fblrtd")
	B._label(B.loc(q.x, q.y, 1.55) + B._basis(PI) * Vector3(0, 0, 0.055), PI, World.P.head.name + " Beach", 2.3, Color(0.98, 0.90, 0.66)); B._label(B.loc(q.x, q.y, 1.55) + B._basis(0) * Vector3(0, 0, 0.055), 0.0, World.P.head.name + " Beach", 2.3, Color(0.98, 0.90, 0.66))
