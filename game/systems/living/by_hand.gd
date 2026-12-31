class_name ByHand extends Node
## Small games done with your own hands and not by hitting a green field:
## "beat": every key is one stroke. Left hand, right hand, or both, when the stroke reaches the line. Drums, oars, ropes, clapping, the running belt.
## "body": free dancing. Every key moves a part of the body; the crowd likes new steps, and steps on the beat.
## "aim":  a gun, a wall of balloons and your own breath.
const TOUCH := 0.17                  # so many seconds beside the stroke still count
const LOOK := 1.7                    # so far ahead the strokes are seen
## rhythm: [name, strokes (L left, R right, B both), seconds of one step, rounds]
const RHYTHM := {
	"south": [["Kuthu", "B.RLR.L.B.RLR.RR", 0.165, 4], ["Eight beats, as in Adi tala", "B...R.L.B.R.L.R.", 0.20, 3]],
	"north": [["Eight beats, as in Keherwa", "B.L.R.R.L.R.B.R.", 0.18, 4], ["Dhol for the bhangra", "B..R..L.B..R.RL.", 0.165, 4]],
	"gym_run": [["Left, right, left", "L.R.L.R.L.R.L.R.", 0.17, 4]], "gym_lift": [["Up, and slowly down", "B.......B.......", 0.17, 4]], "gym_push": [["Down, up", "B.....B.....", 0.17, 5]],
	"concert": [["With the crowd", "B...B...B.B.B...", 0.17, 3]], "milk": [["Left hand, right hand", "L..R..L..R..", 0.18, 4]], "stir": [["Round and round", "L...R...L.R.L...", 0.18, 3]],
	"row": [["All oars together", "B....B....B....", 0.16, 4]], "rope": [["Ho! And ho!", "B.......B.......", 0.16, 4]], "plough": [["Lift, and set", "L....R....", 0.17, 5]]}
const NORTH := ["Punjab", "Haryana", "Delhi", "Uttar Pradesh", "Rajasthan", "Himachal Pradesh", "Uttarakhand", "Bihar", "Madhya Pradesh", "Gujarat", "Maharashtra", "West Bengal", "Jharkhand", "Chhattisgarh", "Odisha", "Assam", "Jammu and Kashmir"]
## key, what it says on the card, name of the step
const STEPS := [["forward", "W", "Hands up, shake"], ["left", "A", "Left arm"], ["right", "D", "Right arm"], ["back", "S", "Down in the knees"], ["dodge_left", "Q", "Hip left"], ["interact", "E", "Hip right"], ["punch", "Click", "Clap"], ["jump", "Space", "Jump"]]
const DANCE_LONG := 24.0
const BPM := 132.0                   # of the song that plays
var play: Play
var main: Node
var k := ""                          # what runs: beat, body, aim
var id := ""
var clock := 0.0
var score := 0
var said := ""
var _notes: Array = []               # [time, kind, state]  state 0 waits, 1 hit, 2 missed
var _name := ""
var _end := 0.0
var _hitL := 0.0                     # how far the hands still are from the skin
var _hitR := 0.0
var _flash := {"L": 0.0, "R": 0.0}
var _w := {}                         # body: how strongly each step is seen in the figure now
var _last: Array = []
var meter := 0.0
var _air := -1.0
var _drum: MeshInstance3D
var _snd := AudioStreamPlayer.new()
var _targets: Array = []             # aim: [place, radius, colour, what to do when it is hit]
var _shots := 0
var _want := Color.WHITE
var _cool := 0.0
func _ready() -> void: add_child(_snd); _tones()
func start(id_: String, kind: String) -> void:
	k = kind; id = id_; clock = 0.0; score = 0; said = ""; _notes.clear(); _last.clear(); meter = 0.15; _air = -1.0; _w = {}; _cool = 0.5; _targets = []; _shots = 0; var P: Player = main.player
	if k == "beat":
		var L: Array = RHYTHM[id] if RHYTHM.has(id) else RHYTHM["north" if World.P.head.get("state", "") in NORTH else "south"]; var q: Array = L[randi() % L.size()]; _name = q[0]; var n: int = q[1].length()
		for r in int(q[3]): for i in n: if q[1][i] != ".": _notes.append([2.2 + (r * n + i) * float(q[2]), q[1][i], 0])
		_end = _notes[-1][0] + 0.6; said = "A or left click: left hand.  D or right click: right hand.  Space: both."
		if id == "drums": _drum = drum_node(); P.rig.add_child(_drum); P.rig.own = {}; main.life.busy["act"] = "own"
	elif k == "body": P.rig.own = {}; main.life.busy["act"] = "own"; _snd.stream = Sfx.stream("song_beat"); _snd.volume_db = -9.0; _snd.play(); said = "Dance as you like. New steps, on the beat."; P.cam._want = 3.2; P.cam.yaw = P.heading; P.cam.pitch = -0.08
func stop() -> void:
	if k == "": return
	k = ""; _snd.stop(); var P: Player = main.player; P.rig.own = {}; if is_instance_valid(_drum): _drum.queue_free()
	_drum = null; P.cam.scope = 0.0; main.life.busy.erase("up")
## The stall hands over what can be hit.
func aim(L: Array) -> void: _targets = L; k = "aim"; var c: FollowCamera = main.player.cam; c.scope = 46.0; c._want = 1.15; c._height = 1.62; c.side = 0.62; c.snap(); _call_colour()
func _call_colour() -> void: if _targets.size() > 0: _want = _targets[randi() % _targets.size()][2]
func share() -> float:
	if k == "beat": return float(score) / maxf(1, _notes.size())
	if k == "body": return clampf(meter, 0, 1)
	return float(score) / 6.0
func _over() -> void: var G: Dictionary = Play.GAMES[id]; play.got = int(round(share() * int(G.of))); play._finish()
# --- keys, once in every step of the game
func tick() -> void:
	match k:
		"beat":
			main.hud.say_prompt("[A]  Left     [D]  Right     [Space]  Both     [F]  Stop"); var l := GameInput.just("left") or GameInput.just("punch"); var r := GameInput.just("right") or GameInput.just("kick"); if GameInput.just("jump") or GameInput.just("interact"): l = true; r = true
			if l and r: stroke("B")
			elif l: stroke("L")
			elif r: stroke("R")
		"body": main.hud.say_prompt("[F]  Stop"); for i in STEPS.size(): if GameInput.just(STEPS[i][0]): step_(i)
		"aim": main.hud.say_prompt("[Mouse]  Aim     [Click]  Shoot     [F]  Stop"); if _cool <= 0.0 and (GameInput.just("punch") or GameInput.just("interact")): shoot()
func stroke(c: String) -> void:
	if c != "R": _hitL = 1.0; _flash.L = 1.0
	if c != "L": _hitR = 1.0; _flash.R = 1.0
	var best: Array = []; for n in _notes: if n[2] == 0 and absf(n[0] - clock) < TOUCH and (best.is_empty() or absf(n[0] - clock) < absf(best[0] - clock)): best = n
	var ok: bool = not best.is_empty() and best[1] == c; if ok: best[2] = 1; score += 1; play.got = int(share() * int(Play.GAMES[id].of))
	if id == "drums":
		if c != "R": Sfx.play("dhum", -3.0, randf_range(0.97, 1.03))
		if c != "L": Sfx.play("tha", -5.0, randf_range(0.97, 1.03))
	elif id == "concert": Sfx.play("clap_", -6.0)
	else: Sfx.play("step1", -10.0, 1.2 if ok else 0.8)
	if ok and id == "row": main.customs.stroke(true)
	play._ok = ok; if ok and score % 10 == 0: main.hud.set_dialogue(Play.GAMES[id].n, Play.GAMES[id].good)
func step_(i: int) -> void:
	_w[i] = 1.0; if i == 7 and _air < 0: _air = 0.0
	if i == 6: Sfx.play("clap_", -7.0)
	var beat := 60.0 / BPM; var off := fposmod(clock + beat * 0.5, beat) - beat * 0.5; var on := absf(off) < 0.11; var new_ := not i in _last; _last.append(i); if _last.size() > 2: _last.pop_front()
	meter = clampf(meter + (0.062 if on else 0.022) * (1.0 if new_ else 0.3), 0, 1); if on and new_: score += 1; said = ["On the beat!", "They make room for you.", "Again, again!", "Whistles from the back."][score % 4]
	elif not new_: said = "That one again? Show them something new."
	else: said = STEPS[i][2]
func _ray() -> Array: var c: Camera3D = main.player.cam.cam; var p := _cross(); return [c.project_ray_origin(p), c.project_ray_normal(p)]
func _cross() -> Vector2: var s := play._c.size; return s * 0.5 + Vector2(sin(clock * 1.3) + 0.5 * sin(clock * 2.9 + 1.0), 0.8 * sin(clock * 1.75) + 0.4 * cos(clock * 3.7)) * s.y * 0.016
func shoot() -> void:
	_cool = 0.7; _shots += 1; var r := _ray(); var best := -1; var bd := INF; for i in _targets.size():
		var t: Array = _targets[i]; var v: Vector3 = t[0] - r[0]; var a: float = v.dot(r[1]); if a > 0.2 and (v - r[1] * a).length() < t[1] and a < bd: bd = a; best = i
	Sfx.play("shot", -17.0, 2.2); main.player.cam.pitch += 0.012
	if best >= 0: _pop(best)
	else: said = "A hole in the sea breeze."; play._ok = false
	if _shots >= 6: _over()
func _pop(i: int) -> void:
	var t: Array = _targets[i]; _targets.remove_at(i); t[3].call(); Sfx.play("pop_", -2.0, randf_range(0.9, 1.15)); score += 1; play.got = score; play._ok = true
	if t[2] == _want: GameState.coins += 10; said = "Pop! The right colour: ₹10 for you."
	else: said = "Pop!"
	_call_colour()
## For play.hit(): one good stroke of whatever runs.
func gift() -> void: if k == "aim" and _targets.size() > 0: _pop(randi() % _targets.size())
# --- time and body
func step(dt: float) -> void:
	if k == "": return
	clock += dt; _cool -= dt; _hitL = move_toward(_hitL, 0, dt * 5.5); _hitR = move_toward(_hitR, 0, dt * 5.5); for c in _flash: _flash[c] = maxf(0, _flash[c] - dt * 4.0)
	var P: Player = main.player
	match k:
		"beat":
			for n in _notes: if n[2] == 0 and clock > n[0] + TOUCH: n[2] = 2
			if id == "drums": P.rig.own = drum_pose(_hitL, _hitR, clock)
			if clock > _end: _over()
		"body":
			for i in STEPS.size(): var held: bool = GameInput.held(STEPS[i][0]); if held and _w.get(i, 0.0) > 0.0: _w[i] = maxf(_w[i], 0.9)
			for i in _w: _w[i] = move_toward(_w[i], 0.0, dt * 2.4)
			if _air >= 0: _air += dt * 1.9; if _air >= 1.0: _air = -1.0
			var up := sin(maxf(_air, 0.0) * PI) * 0.42; main.life.busy["up"] = up; P.rig.own = dance_pose(clock, _w, up); meter = maxf(0, meter - dt * 0.012); play.got = int(meter * int(Play.GAMES[id].of))
			if clock > DANCE_LONG: _over()
		"aim":
			var c: FollowCamera = P.cam; c.pitch = clampf(c.pitch, -0.45, 0.35); var y0: float = P.heading + PI; c.yaw = y0 + clampf(angle_difference(y0, c.yaw), -0.5, 0.5)
static func drum_pose(l: float, r: float, t: float) -> Dictionary:
	return {"r": [Vector3(-0.62, -0.72, 0.22 - 0.10 * r), Vector3(-0.30 + 0.62 * r, 0.10 - 0.18 * r, 0.80), 0.25], "l": [Vector3(0.62, -0.72, 0.22 - 0.10 * l), Vector3(0.30 - 0.62 * l, 0.10 - 0.18 * l, 0.80), 0.25], "side": (r - l) * 0.08, "crouch": 0.07 * maxf(l, r), "head": Vector2((l - r) * 0.15 + 0.08 * sin(t * 2.0), 0.16), "bend": -0.04}
static func dance_pose(t: float, w: Dictionary, up: float) -> Dictionary:
	var g := func(i: int) -> float: return smoothstep(0.0, 0.45, float(w.get(i, 0.0)))
	var b := sin(t * TAU * BPM / 60.0 * 0.5); var sh := sin(t * 17.0)
	var R := Vector3(-0.38, -0.84, 0.30 + 0.12 * b); var r := Vector3(0.05, 0.05 + 0.18 * b, 0.95); var L := Vector3(0.38, -0.84, 0.30 - 0.12 * b); var l := Vector3(-0.05, 0.05 - 0.18 * b, 0.95); var side := b * 0.10; var hip := b * 0.10; var cr := 0.10 + 0.10 * absf(b); var turn := 0.0; var a: float
	a = g.call(1); L = L.lerp(Vector3(1.0, 0.12, 0.10), a); l = l.lerp(Vector3(0.75, 0.62 + 0.22 * sh, 0.10), a); side -= 0.16 * a; turn += 0.20 * a
	a = g.call(2); R = R.lerp(Vector3(-1.0, 0.12, 0.10), a); r = r.lerp(Vector3(-0.75, 0.62 + 0.22 * sh, 0.10), a); side += 0.16 * a; turn -= 0.20 * a
	a = g.call(0); R = R.lerp(Vector3(-0.50, 0.90, 0.12), a); L = L.lerp(Vector3(0.50, 0.90, 0.12), a); r = r.lerp(Vector3(-0.10 + 0.40 * sh, 1.0, 0.12), a); l = l.lerp(Vector3(0.10 + 0.40 * sh, 1.0, 0.12), a)
	a = g.call(6); R = R.lerp(Vector3(-0.25, -0.35, 0.80), a); L = L.lerp(Vector3(0.25, -0.35, 0.80), a); var ap := 0.25 * (1.0 - clampf(float(w.get(6, 0.0)), 0, 1)); r = r.lerp(Vector3(0.40 - ap, 0.55, 0.70), a); l = l.lerp(Vector3(-0.40 + ap, 0.55, 0.70), a)
	a = g.call(3); cr = lerpf(cr, 0.80 + 0.10 * b, a)
	a = g.call(4); side += 0.26 * a; hip += 0.45 * a
	a = g.call(5); side -= 0.26 * a; hip -= 0.45 * a
	var o := {"r": [R, r, 0.15], "l": [L, l, 0.15], "side": side, "hip": hip, "twist": turn + sin(t * 2.5) * 0.08, "crouch": cr, "head": Vector2(-turn * 0.6, -0.12 * float(g.call(0)))}
	if up > 0.02: o["legs"] = [0.9, 1.5, 0.35, 1.3]; o["crouch"] = 0.0
	return o
## A barrel drum before the belly, on a red band over the shoulder.
static func drum_node() -> MeshInstance3D:
	var b := MeshBuilder.new(); b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(0.24, 1.02, 0.30)); b.lathe("wood", Vector3.ZERO, [Vector2(0.115, 0.0), Vector2(0.155, 0.10), Vector2(0.17, 0.24), Vector2(0.155, 0.38), Vector2(0.115, 0.48)], 20, Color(0.42, 0.17, 0.08))
	for y in [0.0, 0.48]: b.lathe("cloth", Vector3(0, y - 0.012, 0), [Vector2(0.0, 0.0), Vector2(0.118, 0.0), Vector2(0.126, 0.012), Vector2(0.118, 0.024), Vector2(0.0, 0.024)], 20, Color(0.88, 0.80, 0.66))
	for y in [0.0, 0.48]: b.lathe("flat", Vector3(0, y - 0.016, 0), [Vector2(0.0, 0.0), Vector2(0.045, 0.0), Vector2(0.045, 0.032), Vector2(0.0, 0.032)], 14, Color(0.05, 0.04, 0.04))
	for i in 12: var a := i * TAU / 12; b.box("cloth", Vector3(cos(a) * 0.158, 0.24, sin(a) * 0.158), Vector3(0.010, 0.44, 0.010), Color(0.86, 0.78, 0.60), "fblr")
	b.xf = Transform3D(); for s in [-1, 1]: var A := Vector3(s * 0.20, 1.12, 0.30); var B := Vector3(s * 0.11, 1.50, 0.03); b.quad("cloth", A + Vector3(-0.02, 0, 0.0), A + Vector3(0.02, 0, 0.0), B + Vector3(0.02, 0, 0), B + Vector3(-0.02, 0, 0), Color(0.75, 0.06, 0.06)); b.quad("cloth", A + Vector3(0.02, 0, 0.0), A + Vector3(-0.02, 0, 0.0), B + Vector3(-0.02, 0, 0), B + Vector3(0.02, 0, 0), Color(0.75, 0.06, 0.06))
	var m := MeshInstance3D.new(); m.mesh = b.commit(); return m
# --- sounds made here: the low skin, the high skin, a clap, a balloon
static func _tones() -> void:
	if Sfx._s.has("dhum"): return
	var mk := func(n: String, secs: float, f: Callable) -> void:
		var R := 22050; var d := PackedByteArray(); d.resize(int(secs * R) * 2); for i in int(secs * R): d.encode_s16(i * 2, int(clampf(f.call(float(i) / R), -1, 1) * 32000))
		var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = R; w.data = d; Sfx._s[n] = w
	var r := RandomNumberGenerator.new(); r.seed = 7
	mk.call("dhum", 0.42, func(t: float) -> float: return 0.95 * sin(TAU * (72.0 * t + 34.0 * (1.0 - exp(-t * 22.0)) / 22.0)) * exp(-t * 9.0) + 0.25 * r.randf_range(-1, 1) * exp(-t * 90.0))
	mk.call("tha", 0.22, func(t: float) -> float: return (0.50 * sin(TAU * 318.0 * t) + 0.30 * sin(TAU * 507.0 * t) + 0.18 * sin(TAU * 742.0 * t)) * exp(-t * 24.0) + 0.45 * r.randf_range(-1, 1) * exp(-t * 120.0))
	mk.call("clap_", 0.16, func(t: float) -> float: return r.randf_range(-1, 1) * (exp(-t * 60.0) + 0.6 * exp(-absf(t - 0.012) * 260.0)) * 0.55)
	mk.call("pop_", 0.12, func(t: float) -> float: return (r.randf_range(-1, 1) * 0.8 + 0.4 * sin(TAU * 190.0 * t)) * exp(-t * 48.0))
# --- on the screen
func draw(c: Control) -> void:
	var S := c.size; var F := Style.font(true, 800); var n: String = Play.GAMES[id].n; var say := func(y: float, z: int, col: Color) -> void: if said != "": c.draw_string_outline(F, Vector2(0, y), said, HORIZONTAL_ALIGNMENT_CENTER, S.x, z, 6, Color(0, 0, 0, 0.7)); c.draw_string(F, Vector2(0, y), said, HORIZONTAL_ALIGNMENT_CENTER, S.x, z, col)
	match k:
		"beat":
			var w := minf(620.0, S.x * 0.62); var o := Vector2((S.x - w) / 2, S.y * 0.66); c.draw_style_box(Style.box(Color(Style.INK, 0.80), 10, 0), Rect2(o - Vector2(16, 40), Vector2(w + 32, 128))); c.draw_string(F, o - Vector2(0, 14), "%s  ·  %s" % [n, _name], HORIZONTAL_ALIGNMENT_LEFT, w, 20, Style.MARI); c.draw_string(F, o - Vector2(0, 14), "%d / %d" % [score, _notes.size()], HORIZONTAL_ALIGNMENT_RIGHT, w, 20, Style.CREAM)
			var x0 := o.x + 54.0; for i in 2: var y := o.y + 18.0 + i * 40.0; var fl: float = _flash["LR"[i]]; c.draw_line(Vector2(x0, y), Vector2(o.x + w, y), Color(Style.CREAM, 0.18), 3); c.draw_circle(Vector2(x0, y), 17.0 + 4.0 * fl, Color(Style.MARI, 0.25 + 0.6 * fl)); c.draw_arc(Vector2(x0, y), 17.0, 0, TAU, 28, Style.MARI, 2.5, true); c.draw_string(F, Vector2(o.x, y + 8), "AD"[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Style.CREAM)
			for q in _notes:
				var a: float = (q[0] - clock) / LOOK; if a > 1.0 or a < -0.10 or q[2] == 1: continue
				var x := x0 + a * (o.x + w - x0); var col: Color = Color(0.6, 0.6, 0.6, 0.5) if q[2] == 2 else (Style.TEAL.lightened(0.35) if q[1] == "L" else (Color(0.98, 0.55, 0.25) if q[1] == "R" else Color(0.98, 0.86, 0.35)))
				if q[1] == "B": c.draw_line(Vector2(x, o.y + 18), Vector2(x, o.y + 58), col, 7)
				if q[1] != "R": c.draw_circle(Vector2(x, o.y + 18), 12, col)
				if q[1] != "L": c.draw_circle(Vector2(x, o.y + 58), 12, col)
			if clock < 2.6: say.call(o.y - 56, 19, Style.CREAM)
		"body":
			var cw := 118.0; var all := cw * STEPS.size(); var sc := minf(1.0, S.x * 0.94 / all); cw *= sc; var o := Vector2((S.x - cw * STEPS.size()) / 2, S.y * 0.74); var beat := 1.0 - fposmod(clock * BPM / 60.0, 1.0)
			for i in STEPS.size():
				var a: float = _w.get(i, 0.0); var R := Rect2(o + Vector2(i * cw + 4, -6 * a), Vector2(cw - 8, 62)); c.draw_style_box(Style.box(Color(Style.INK, 0.78).lerp(Color(0.80, 0.36, 0.05, 0.95), a), 8, 0), R); c.draw_string(F, R.position + Vector2(0, 26), STEPS[i][1], HORIZONTAL_ALIGNMENT_CENTER, R.size.x, 22, Style.CREAM); c.draw_string(F, R.position + Vector2(2, 49), STEPS[i][2], HORIZONTAL_ALIGNMENT_CENTER, R.size.x - 4, 12, Style.CREAM)
			var bw := cw * STEPS.size() - 60; var y := o.y - 30; c.draw_circle(Vector2(o.x + 14, y + 5), 7 + 9 * beat * beat, Color(Style.MARI, 0.35 + 0.6 * beat)); c.draw_style_box(Style.box(Color(Style.INK, 0.7), 6, 0), Rect2(Vector2(o.x + 44, y), Vector2(bw, 12))); c.draw_style_box(Style.box(Style.TEAL.lightened(0.2).lerp(Style.MARI, meter), 6, 0), Rect2(Vector2(o.x + 44, y), Vector2(maxf(8.0, bw * meter), 12))); say.call(y - 14, 19, Style.CREAM)
		"aim":
			var p := _cross(); for i in 4: var d := Vector2.RIGHT.rotated(i * PI / 2); c.draw_line(p + d * 7, p + d * 20, Color(0, 0, 0, 0.6), 5); c.draw_line(p + d * 8, p + d * 19, Style.CREAM, 2.5)
			c.draw_circle(p, 2.5, Color(1, 0.25, 0.2)); var o := Vector2(S.x / 2 - 170, S.y * 0.70); c.draw_style_box(Style.box(Color(Style.INK, 0.8), 8, 0), Rect2(o, Vector2(340, 44))); c.draw_string(F, o + Vector2(14, 29), "₹10 more for", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Style.CREAM); c.draw_circle(o + Vector2(152, 22), 12, _want); for i in 6: c.draw_circle(o + Vector2(196 + i * 24, 22), 7, Color(Style.CREAM, 0.95 if i >= _shots else 0.18))
			say.call(o.y - 14, 20, Style.CREAM)
