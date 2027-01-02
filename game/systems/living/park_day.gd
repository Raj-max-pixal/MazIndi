class_name ParkDay extends Node3D
## A Sunday in the park, every day: a family plays the old race game on a carpet and has a place for you, and young people pass a football round that also comes to your feet.
## The race is a real game: three stones on a track of twenty-four squares, six cowrie shells to throw, whoever is hit starts again.
const N := 24
const WHO := ["Paatti", "Meena"]
const COL := [Color(0.95, 0.72, 0.06), Color(0.72, 0.06, 0.12), Color(0.08, 0.34, 0.62)]
const SAY := {"good": ["Look at that throw!", "The shells like me today.", "Walk, little stone, walk!"], "hit": ["Back home with you!", "Sorry. No, not sorry.", "Start again, my dear!"], "ouch": ["Aiyo! I was nearly there!", "You will wash the plates tonight.", "I will remember this."]}
var main: Node
var s: Fair.Site
var at := Vector3.ZERO                 # the middle of the carpet, in the site
var pos := [0, 0, 0]                   # you, the grandmother, the girl; N is home
var turn := 0
var on := false
var won := 0
var stones: Array[Node3D] = []
var shells: Array[Node3D] = []
var folk: Array = []
var _wait := 0.0
var _r := RandomNumberGenerator.new()
# the ball
var ball := MeshInstance3D.new()
var ring: Array = []
var mid := Vector3.ZERO
var _v := Vector3.ZERO
var _to := 0
var _mine := 0.0                       # how long the ball has been lying at your feet
var passes := 0
var kicks := 0
static func put(m: Node, site: Fair.Site, carpet: Vector3, pitch: Vector3, r: float) -> ParkDay:
	var q := ParkDay.new(); q.main = m; q.s = site; q.at = carpet; q.mid = pitch; site.add_child(q); q._build(r); return q
static func sq(i: int) -> Vector3:      # the track runs round a square of seven by seven
	var k := posmod(i, N); var e := k / 6; var f := (k % 6) - 3.0; return Basis(Vector3.UP, e * PI / 2) * Vector3(f, 0, 3.0) * 0.105
func _build(r: float) -> void:
	_r.randomize(); var b := MeshBuilder.new(); var red := Color(0.48, 0.06, 0.09); var cream := Color(0.88, 0.80, 0.62)
	b.box("cloth", at + Vector3(0, 0.055, 0), Vector3(3.0, 0.02, 2.4), red, "fblrt"); for q in [[1.36, 0.92, cream], [1.28, 0.84, Color(0.10, 0.22, 0.34)], [1.14, 0.70, red.lightened(0.08)]]: b.box("cloth", at + Vector3(0, 0.066 + 0.002 * (1.4 - q[0]) * 10, 0), Vector3(q[0] * 2, 0.002, q[1] * 2), q[2], "t")
	for i in 30: for sx in [-1.0, 1.0]: b.box("cloth", at + Vector3(sx * 1.55, 0.052, -1.16 + i * 0.08), Vector3(0.10, 0.008, 0.014), cream, "t")
	b.box("linen", at + Vector3(0, 0.079, 0), Vector3(0.86, 0.012, 0.86), cream, "fblrt")
	for i in N: b.box("cloth", at + sq(i) + Vector3(0, 0.087, 0), Vector3(0.094, 0.003, 0.094), Color(0.70, 0.10, 0.10) if i % 6 == 3 else (Color(0.16, 0.30, 0.24) if i % 2 else Color(0.84, 0.62, 0.20)), "t")
	b.lathe("cloth", at + Vector3(0, 0.086, 0), [Vector2(0.20, 0), Vector2(0.20, 0.002), Vector2(0, 0.002)], 24, red); b.lathe("cloth", at + Vector3(0, 0.088, 0), [Vector2(0.13, 0), Vector2(0.13, 0.002), Vector2(0, 0.002)], 8, Color(0.95, 0.78, 0.25))
	# a picnic beside the board
	b.lathe("metal", at + Vector3(1.05, 0.07, -0.75), [Vector2(0.11, 0), Vector2(0.11, 0.09), Vector2(0.115, 0.10), Vector2(0.11, 0.19), Vector2(0.10, 0.20), Vector2(0, 0.21)], 18, Color(0.82, 0.83, 0.85)); b.lathe("metal", at + Vector3(0.72, 0.07, -0.86), [Vector2(0.10, 0), Vector2(0.15, 0.03), Vector2(0.14, 0.03), Vector2(0, 0.01)], 18, Color(0.82, 0.83, 0.85)); for i in 5: b.lathe("cloth", at + Vector3(0.70 + 0.045 * (i % 3), 0.085 + 0.02 * (i / 3), -0.88 + 0.05 * (i % 2)), [Vector2(0.028, 0), Vector2(0.03, 0.02), Vector2(0, 0.045)], 8, Color(0.82, 0.50, 0.16))
	b.box("wood", at + Vector3(-1.1, 0.14, -0.8), Vector3(0.42, 0.16, 0.28), Color(0.55, 0.36, 0.18), "fblrt"); main.fair._mesh(s, b)
	for i in 3: var m := MeshBuilder.new(); m.lathe("gloss", Vector3.ZERO, [Vector2(0.026, 0), Vector2(0.028, 0.008), Vector2(0.014, 0.030), Vector2(0.020, 0.045), Vector2(0, 0.058)], 14, COL[i]); var o := MeshInstance3D.new(); o.mesh = m.commit(); o.visibility_range_end = 30.0; add_child(o); stones.append(o)
	for i in 6: var m := MeshBuilder.new(); m.lathe("gloss", Vector3.ZERO, [Vector2(0.013, 0), Vector2(0.011, 0.008), Vector2(0, 0.011)], 10, Color(0.95, 0.90, 0.80)); var o := MeshInstance3D.new(); o.mesh = m.commit(); o.scale = Vector3(1, 1, 1.4); o.visibility_range_end = 22.0; o.position = at + Vector3(0.02 * i - 0.05, 0.09, 0.02 * (i % 3)); add_child(o); shells.append(o)
	for q in [[-0.95, 0.0, PI / 2, "woman_elder"], [0.0, -0.78, 0.0, "woman_kurta"]]: var p: Interior.Person = main.fair._man(s, at.x + q[0], at.z + q[1], q[2], q[3], "", 1.0); p.position.y = at.y + 0.07; p.drop = 0.80; p.rig.cross = 1.0; folk.append(p)
	var g := Fair.Spot.new(); g.label = "Sit down and play the race game"; g.f = begin; g.position = at + Vector3(0, 0.1, 1.35); add_child(g); main.fair._voice(s, folk[0], "Come, sit, sit! We need a third one.|Four shells open, four steps. It is not difficult.|In my time we played for tamarind seeds."); _show_()
	# the football
	var h := 5 if r > 2.6 else 4
	for i in h:
		var a := TAU * i / h + 0.4; var c := mid + Vector3(cos(a), 0, sin(a)) * r; var p: Interior.Person = main.fair._man(s, c.x, c.z, atan2(-cos(a), -sin(a)), "man_tee" if i % 2 == 0 else "woman_tee", "", 0.0); p.position.y = mid.y + 0.05; ring.append(p)
		if i != 1: Kin.small(p.rig, 0.66 + 0.05 * (i % 2))      # the children of the street, and one uncle who cannot stop
	var t := MeshBuilder.new(); var f := SphereMesh.new(); f.radius = 0.11; f.height = 0.22; f.radial_segments = 18; f.rings = 10; ball.mesh = f; var w := StandardMaterial3D.new(); w.albedo_texture = _skin(); w.roughness = 0.5; ball.material_override = w; ball.position = mid + Vector3(0, 0.16, 0); ball.visibility_range_end = 70.0; add_child(ball); _to = 1
static var _tex: ImageTexture
static func _skin() -> Texture2D:
	if _tex: return _tex
	var i := Image.create(64, 32, false, Image.FORMAT_RGB8); i.fill(Color(0.96, 0.96, 0.94)); for k in 12: var c := Vector2(4 + (k % 6) * 10.7 + (5.3 if k > 5 else 0.0), 10 if k < 6 else 22); for y in range(-3, 4): for x in range(-3, 4): if Vector2(x, y).length() < 3.2: i.set_pixel(posmod(int(c.x) + x, 64), clampi(int(c.y) + y, 0, 31), Color(0.08, 0.08, 0.09))
	_tex = ImageTexture.create_from_image(i); return _tex
# --- the race -------------------------------------------------------------------------------------------------------
func _show_() -> void:
	for i in 3: var p: int = pos[i]; stones[i].position = at + Vector3(0, 0.09, 0) + (sq(p) if p < N and p > 0 else (Vector3(0.30 * (i - 1) * 0.3, 0, 0) if p >= N else Vector3([0.0, -0.46, 0.0][i], -0.008, [0.46, 0.0, -0.46][i])))
func throw() -> int:
	var n := 0; for i in 6: var up := _r.randf() < 0.5; n += int(up); var a := _r.randf() * TAU; shells[i].position = at + Vector3(cos(a) * 0.14, 0.09, sin(a) * 0.14); shells[i].rotation = Vector3(0.0 if up else PI, a, 0)
	Sfx.at("click", s.to_global(at), -6, 1.5); return 6 if n == 0 else n
func begin() -> void:
	on = true; pos = [0, 0, 0]; turn = 0; _show_(); var p := s.to_global(at + Vector3(0, 0.07, 0.95)); main.life.busy = {"act": "", "sit": 1.0, "cross": true, "left": INF, "at": p, "yaw": s.global_rotation.y + PI, "line": ""}; main.life._hold_player(); _ask("One time round, and back to the middle. Your stone is the yellow one.")
func _ask(t: String) -> void:
	main.life.ask("Race game", "%s\nYou %d · %s %d · %s %d of %d" % [t, pos[0], WHO[0], pos[1], WHO[1], pos[2], N], [["Throw the shells", mine], ["Stand up", leave]])
func move(i: int, n: int) -> String:
	pos[i] = mini(N, pos[i] + n); if pos[i] < N: for k in 3: if k != i and pos[k] == pos[i] and pos[k] % 6 != 3: pos[k] = 0; _show_(); return "hit"
	_show_(); return "home" if pos[i] >= N else "good"
func mine() -> void:
	main.life.close(); var n := throw(); var r := move(0, n); main.hud.caption("You", "%d shells open. %s" % [n, "You send one back to the start!" if r == "hit" else ("Home!" if r == "home" else "%d to go." % (N - pos[0]))], 2.5); if r == "home": _over(0); return
	turn = 0 if n == 6 else 1; _wait = 2.0
func _over(i: int) -> void:
	on = false; GameState.count("racegame"); if i == 0: won += 1; GameState.count("racewin")
	main.life.ask("Race game", "Your stone is home first. Paatti counts the shells again, just to be sure." if i == 0 else "%s is home first, and laughs until the whole park looks." % WHO[i - 1], [["Once more", func(): main.life.close(); begin()], ["Thank you, that was nice", leave]])
func leave() -> void: on = false; main.life.close(); main.life._stop_busy(); GameState.energy = minf(1.0, GameState.energy + 0.04)
func _process(dt: float) -> void:
	if not s.visible: return
	if on and _wait > 0.0:
		_wait -= dt; if _wait <= 0.0:
			if turn == 0: _ask("Six! You throw again.")
			else:
				var n := throw(); var old: int = pos[0]; var r := move(turn, n); var k := "hit" if r == "hit" else "good"; if r == "hit" and old > 0 and pos[0] == 0: main.hud.caption(WHO[turn - 1], "%d. %s" % [n, SAY.hit.pick_random()], 2.5)
				else: main.hud.caption(WHO[turn - 1], "%d. %s" % [n, SAY[k].pick_random()], 2.5)
				if r == "home": _over(turn); return
				if n != 6: turn = (turn + 1) % 3
				_wait = 2.2; if turn == 0: _wait = 0.0; _ask("Your turn.")
	if s.global_position.distance_squared_to(main.player.global_position) < 2500.0: _roll(dt)
# --- the ball -------------------------------------------------------------------------------------------------------
func _feet() -> Vector3: return s.to_local(main.player.global_position)
func _inside() -> bool: return main.player.vehicle == null and main.life.room == null and not on and Vector2(_feet().x - mid.x, _feet().z - mid.z).length() < 4.2
func _roll(dt: float) -> void:
	var g := mid.y + 0.16; var me := _to >= ring.size(); if me and not _inside(): _to = _r.randi() % ring.size(); _kick_to(_to); me = false
	ball.position += _v * dt; _v.y -= 9.0 * dt if ball.position.y > g + 0.002 or _v.y > 0.1 else 0.0; if ball.position.y < g: ball.position.y = g; _v.y = -_v.y * 0.45 if _v.y < -0.8 else 0.0
	var h := Vector3(_v.x, 0, _v.z); h = h.move_toward(Vector3.ZERO, 0.7 * dt); _v.x = h.x; _v.z = h.z; if h.length() > 0.02: ball.rotate(Vector3(h.z, 0, -h.x).normalized(), h.length() * dt / 0.11)
	var t: Vector3 = _feet() if me else ring[_to].position; var d := Vector2(ball.position.x - t.x, ball.position.z - t.z).length()
	if d < 0.45:
		_v = Vector3.ZERO; _mine += dt; if me and _mine > 1.4: kicks += 1; GameState.count("ballpass"); main.player.rig.kick()
		if _mine > (1.4 if me else 0.5): _kick_to(_next())
	elif h.length() < 0.15: _kick_to(_to)      # it stopped on the way: somebody steps up and gives it the rest
var _since := 0                         # passes without you; nobody is left standing there for long
func _next() -> int:
	if _to < ring.size() and _inside(): _since += 1; if _since > 3: _since = 0; return ring.size()
	var n := _r.randi() % (ring.size() + (1 if _inside() else 0)); if n == _to: n = (n + 1) % ring.size()
	if n == ring.size(): _since = 0
	return n
func _kick_to(i: int) -> void:
	if _to < ring.size() and i != _to: ring[_to].rig.kick()
	_to = i; _mine = 0.0; passes += 1; var t: Vector3 = _feet() if i >= ring.size() else ring[i].position; var d := (t - ball.position) * Vector3(1, 0, 1); _v = d.normalized() * sqrt(maxf(0.5, 2.0 * 0.7 * d.length()) + 4.0) + Vector3.UP * _r.randf_range(0.0, 1.6); Sfx.at("ball", s.to_global(ball.position), -10, _r.randf_range(0.9, 1.15))
