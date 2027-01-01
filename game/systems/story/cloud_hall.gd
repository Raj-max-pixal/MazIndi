class_name CloudHall extends Node3D
## Sit down with the holy men at the river, close your eyes: a hall of golden pillars above the clouds, and in it somebody as tall as a house
## who keeps the book of everything you did. One question, one answer, golden light, and you wake beside the river.
## The Keeper of the Book is our own invention and stands for no god and no faith.
const SCALE := 7.5
const SEAT := -34.0                  # where the throne stands
const ASKS := [
	["If you could take one day back, which one?", [["The day I was too proud to say sorry", 4, "Then say it tomorrow. The river can wait, people cannot."], ["The day I lost all my money", 1, "Money comes back. You have seen it come back."], ["None. I would do it all again", 0, "Brave, or forgetful. I have both words in this book."]]],
	["A hungry man and a friend stand at your door, and there is one plate of food.", [["Three spoons, we share it", 4, "Nobody was full, and nobody was alone. I wrote that down in gold."], ["My friend first", 1, "Loyal. But the other one is still standing there."], ["I close the door and eat", -2, "You were full. Were you happy?"]]],
	["What should people say when you have left the room?", [["That I kept my word", 4, "That is a short sentence. It takes a whole life to write."], ["That I was strong", 1, "Strong for whom? Leave a line free for the answer."], ["Nothing. I do not care", 0, "Everybody who says so looks back at the door."]]]]
var main: Node
var area: Arena = null
var keeper: CharacterRig
var st := ""                         # walk, talk, light
var stats := {"dreams": 0, "answers": 0, "woken": 0}
var _t := 0.0
var _hour := 0.0
var _light: OmniLight3D
var _bub: Bubble
var _clouds: Array = []              # [mesh, speed]
var _spot: Fair.Spot
var _veil := ColorRect.new()          # the golden light over everything
func _ready() -> void: var L := CanvasLayer.new(); L.layer = 4; add_child(L); _veil.color = Color(1.0, 0.90, 0.62, 0.0); _veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _veil.mouse_filter = Control.MOUSE_FILTER_IGNORE; L.add_child(_veil)
func arrive() -> void:
	area = null; st = ""; _clouds.clear(); _spot = null
	var R: RiverSteps = main.tales.river; if R.n: _spot = Tales.use(R.n, Vector3(-1.9, 0.2, -2.6), "Sit with the holy men and close your eyes", ask)
func spot(_k: String) -> Vector3: return Vector3.INF
func tick() -> bool: return area != null
func begin(_s: Dictionary) -> void: pass
func step(_s: Dictionary, _dt: float) -> int: return 1
func stop() -> void: if area: Arena.shut(); _wake()
func ask() -> void:
	if area or main.life.asking() or not main.tales.hero.calm(): return
	if int(GameState.more.get("cloudhall", -9)) == GameState.day: Tales.toast("Not twice in one day", "The holy man smiles. \"The same door does not open twice.\""); return
	main.life.ask("A holy man", "Sit, child. The river is loud only as long as you listen to it. Close your eyes.", [["Sit down and close your eyes", open], ["Not now", main.life.close]])
# --- above the clouds ---------------------------------------------------------------------------------------------
static func h(x: float, z: float) -> float:      # a floor of stone in the middle, round clouds on all sides
	var d := maxf(absf(x) - 13.0, maxf(z - 30.0, -44.0 - z)); return 0.0 if d < 0.0 else -minf(d * 0.5, 3.0) + smoothstep(6.0, 40.0, d) * (2.2 * sin(x * 0.11) * cos(z * 0.09) + 1.2 * sin(x * 0.23 + z * 0.17))
func open() -> void:
	main.life.close(); var P: Player = main.player; if P.arms and P.arms.id != "": P.arms.take("")
	GameState.more["cloudhall"] = GameState.day; _hour = GameState.hour; area = Arena.open(main, h, Color(0.93, 0.90, 0.88), Color(1.0, 0.98, 0.95), 0.0); area.enter(0, 24, PI); GameState.hour = 7.6; st = "walk"; _t = 0.0; stats.dreams += 1
	_hall(); _sit(); Sfx.play("conch", -6, 0.8); GameState.toast.emit("It is quiet", "No street, no river. A hall above the clouds. Somebody waits at the end of it.")
func _hall() -> void:
	var b := MeshBuilder.new(); var S := Tales.body(area, 1); var W := Color(0.96, 0.93, 0.86); var G := Color(0.95, 0.74, 0.30)
	for z in 18: for x in 6: b.quad("gloss", Vector3(-12 + x * 4, 0.03, 28 - z * 4), Vector3(-8 + x * 4, 0.03, 28 - z * 4), Vector3(-8 + x * 4, 0.03, 24 - z * 4), Vector3(-12 + x * 4, 0.03, 24 - z * 4), W if (x + z) % 2 else Color(0.84, 0.76, 0.62))
	for z in 15: b.quad("cloth", Vector3(-1.5, 0.05, 27 - z * 3.6), Vector3(1.5, 0.05, 27 - z * 3.6), Vector3(1.5, 0.05, 23.4 - z * 3.6), Vector3(-1.5, 0.05, 23.4 - z * 3.6), Color(0.58, 0.08, 0.12))
	for s: float in [-1.0, 1.0]:
		b.box("gold", Vector3(s * 1.6, 0.05, 0), Vector3(0.14, 0.04, 54), Color.WHITE, "t")
		for i in 8:
			var p := Vector3(s * 9.5, 0, 24.0 - i * 8.0)
			b.box("plaster", p + Vector3(0, 0.45, 0), Vector3(2.4, 0.9, 2.4), W, "fblrt"); b.lathe("gold", p + Vector3(0, 0.9, 0), [Vector2(1.15, 0), Vector2(1.15, 0.3), Vector2(0.9, 0.5)], 20, Color.WHITE)
			b.lathe("plaster", p + Vector3(0, 1.3, 0), [Vector2(0.84, 0), Vector2(0.76, 7.0), Vector2(0.70, 15.0)], 20, W)
			for k in 3: b.lathe("gold", p + Vector3(0, 4.4 + k * 4.2, 0), [Vector2(0.83, 0), Vector2(0.90, 0.14), Vector2(0.83, 0.28)], 20, Color.WHITE)
			b.lathe("gold", p + Vector3(0, 16.2, 0), [Vector2(0.72, 0), Vector2(1.5, 1.2), Vector2(1.7, 1.3), Vector2(1.7, 1.7), Vector2(0, 1.7)], 20, Color.WHITE); Tales.solid(S, p + Vector3(0, 4, 0), Vector3(2.4, 8, 2.4))
			b.lathe("bulb", p + Vector3(-s * 1.9, 2.3, 0), [Vector2(0, -0.2), Vector2(0.13, 0), Vector2(0.07, 0.2), Vector2(0, 0.42)], 8, Color(1.0, 0.72, 0.28)); b.lathe("gold", p + Vector3(-s * 1.9, 0, 0), [Vector2(0.30, 0), Vector2(0.06, 0.2), Vector2(0.05, 1.9), Vector2(0.26, 2.05), Vector2(0.0, 2.1)], 12, Color.WHITE)
			if i < 7: b.box("plaster", p + Vector3(0, 18.5, -4.0), Vector3(1.7, 1.2, 8.0), G.lightened(0.45), "fblrtd")
	# the high seat: three steps, a back with the sun behind it
	for i in 3: b.box("plaster", Vector3(0, 0.3 + i * 0.6, SEAT - 1.0), Vector3(19.0 - i * 2.2, 0.6, 13.0 - i * 2.0), W.darkened(0.05 * i), "fblrt")
	Tales.solid(S, Vector3(0, 0.9, SEAT - 1.0), Vector3(19.0, 1.8, 13.0)); b.box("gold", Vector3(0, 3.1, SEAT - 2.4), Vector3(7.0, 2.6, 4.2), Color.WHITE, "fblrt"); b.box("cloth", Vector3(0, 4.45, SEAT - 2.3), Vector3(6.2, 0.35, 4.0), Color(0.62, 0.08, 0.14), "fblrt")
	b.box("plaster", Vector3(0, 9.0, SEAT - 5.0), Vector3(7.6, 14.0, 0.8), Color(0.62, 0.08, 0.14), "fblrt"); for s in [-1.0, 1.0]: b.lathe("gold", Vector3(s * 4.1, 1.8, SEAT - 4.9), [Vector2(0.45, 0), Vector2(0.38, 14.0), Vector2(0.75, 14.8), Vector2(0.0, 16.4)], 14, Color.WHITE)
	for i in 24: var a := TAU * i / 24; var r := 7.4 if i % 2 else 5.9; var c := Vector3(0, 17.5, SEAT - 5.5); var u := Vector3(cos(a), sin(a), 0); var v := Vector3(-sin(a), cos(a), 0) * 0.42; b.quad("gold", c + u * 3.4 - v, c + u * 3.4 + v, c + u * r + v * 0.15, c + u * r - v * 0.15, Color.WHITE)
	b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 17.5, SEAT - 5.6)); b.lathe("gold", Vector3.ZERO, [Vector2(3.7, 0.0), Vector2(3.5, 0.25), Vector2(0.0, 0.3)], 32, Color.WHITE); b.xf = Transform3D()
	# the book on its stand, as large as a door
	b.lathe("gold", Vector3(6.4, 1.8, SEAT + 1.6), [Vector2(0.9, 0), Vector2(0.18, 0.4), Vector2(0.16, 2.6), Vector2(0.5, 2.9)], 14, Color.WHITE); b.xf = Transform3D(Basis(Vector3.UP, -0.5) * Basis(Vector3.RIGHT, 0.55), Vector3(6.4, 4.9, SEAT + 1.6)); b.box("cloth", Vector3.ZERO, Vector3(3.6, 0.2, 2.5), Color(0.35, 0.12, 0.08), "fblrt"); for s in [-1.0, 1.0]: b.box("linen", Vector3(s * 0.85, 0.2, 0), Vector3(1.6, 0.22, 2.25), Color(0.97, 0.93, 0.80), "fblrt")
	for s in [-1.0, 1.0]: for k in 9: b.box("flat", Vector3(s * 0.85, 0.32, -0.85 + k * 0.2), Vector3(1.25 - 0.3 * float(k % 4 == 3), 0.01, 0.05), Color(0.30, 0.20, 0.14), "t")
	b.xf = Transform3D(); Tales.mesh(area, b, 900)
	# heaps of cloud around and below, drifting slowly
	var g := RandomNumberGenerator.new(); g.seed = 5; var heaps: Array[Mesh] = []
	for k in 3:
		var c := MeshBuilder.new()
		for i in 9: var q := Vector3(g.randf_range(-7, 7), g.randf_range(-0.8, 1.6), g.randf_range(-4, 4)); var r := g.randf_range(2.6, 4.8); c.lathe("flat", q, range(9).map(func(j): return Vector2(r * sin(PI * j / 8.0), -r * 0.62 * cos(PI * j / 8.0))), 14, Color(0.99, 0.97, 0.96), Color(0.99, 0.97, 0.96))
		heaps.append(c.commit())
	for i in 46:
		var s := -1.0 if i % 2 else 1.0; var far := 20.0 + 1.9 * i; var p := Vector3(s * g.randf_range(far * 0.8, far * 1.3), g.randf_range(-3.0, 2.0 + i * 0.25), g.randf_range(-100, 60)) if i < 36 else Vector3(g.randf_range(-60, 60), g.randf_range(-2, 8), -66.0 - (i - 36) * 5.0)
		var m := MeshInstance3D.new(); m.mesh = heaps[i % 3]; m.position = p; m.rotation.y = g.randf() * TAU; m.scale = Vector3.ONE * g.randf_range(0.9, 2.1); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; area.add_child(m); _clouds.append([m, g.randf_range(0.15, 0.5) * s])
	_light = OmniLight3D.new(); _light.light_color = Color(1.0, 0.82, 0.48); _light.light_energy = 2.4; _light.omni_range = 46.0; _light.position = Vector3(0, 15.0, SEAT + 7.0); area.add_child(_light)
func _sit() -> void:
	keeper = CharacterRig.make("man_veshti", Tales.col("man_veshti", 3, {"top": Color(0.98, 0.95, 0.86), "bottom": Color(0.98, 0.95, 0.86), "accent": Color(0.92, 0.68, 0.22)})); area.add_child(keeper); keeper.scale = Vector3.ONE * SCALE; keeper.position = Vector3(0, 4.6 - 0.44 * SCALE, SEAT - 1.9); keeper.sit = 1.0; keeper.act = ""; keeper.animate(0.3)
	if keeper.lite: keeper.lite.visible = false      # as tall as a house: always the full figure
	for m in keeper.pieces(): m.visibility_range_end = 900.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bub = Bubble.on(keeper, 2.15); _bub.put("Come closer.", 6.0)
func _process(dt: float) -> void:
	if area == null: return
	if Arena.now != area or not is_instance_valid(area): _wake(); return
	_t += dt; var P: Player = main.player; var z := P.global_position.z; keeper.animate(dt); for q in _clouds: q[0].position.x += q[1] * dt
	match st:
		"walk":
			if z < SEAT + 17.0: st = "talk"; _t = 0.0; _read()
			elif _t > 90.0: st = "light"; _t = 0.0      # somebody who only looks at the clouds wakes as well
		"talk": if _t > 120.0: main.life.close(); st = "light"; _t = 0.0
		"light":
			var k := maxf(_t, 0.0); _light.light_energy = 2.4 + k * 5.0; _light.omni_range = 46.0 + k * 10.0; _veil.color.a = minf(k / 3.2, 1.0)
			if _t > 3.4: Arena.shut(); _wake()
## What the book says about you comes from what you really did here.
func line() -> String:
	var r := Deeds.respect(); var c: int = main.traffic.law.beaten; var w := "In this town they call you %s. " % Deeds.word(r)
	if c > 0: return w + "And I see %d who fell by your hand. They have names, all of them." % c
	return w + ("I had to add a page for the good things." if r >= 20 else ("The page is still almost white." if r > -20 else "It was not a pleasure to read."))
func _read() -> void:
	var q: Array = ASKS[GameState.day % ASKS.size()]; keeper.act = "talk"; var s := line(); _bub.put("I keep the book.", 5.0); Voice.say(s, 21, false, 0.75, true); Sfx.play("conch", -10, 0.7)
	main.life.ask("The Keeper of the Book", s, [["I am listening", func(): main.life.ask("The Keeper of the Book", q[0], q[1].map(func(o): return [o[0], _answer.bind(o)]))]])
func _answer(o: Array) -> void:
	if st != "talk": return
	main.life.close(); stats.answers += 1; Deeds.add(int(o[1])); GameState.count("cloudhall"); _bub.put(o[2], 6.0); Voice.say(o[2], 21, false, 0.75, true); GameState.toast.emit("The Keeper of the Book", o[2]); st = "light"; _t = -4.5
func _wake() -> void:
	if area == null: return
	area = null; st = ""; _clouds.clear(); main.life.close(); create_tween().tween_property(_veil, "color:a", 0.0, 1.6); stats.woken += 1; var P: Player = main.player; P.rig.act = ""; GameState.hour = _hour; GameState.energy = minf(1.0, GameState.energy + 0.15); Sfx.play("ring_old", -14, 0.8)
	GameState.toast.emit("You open your eyes", "The holy men sit beside you as before. One of them nods, as if he had been there too.")
