class_name DanceBattle extends Node3D
## A ring of people in the evening, a strong wrestler in blue shorts who can dance, and arrows that must be danced at the right moment.
const BEAT := 0.62
const NOTES := 24
const KEYS := ["left", "forward", "right", "back"]
const SIGN := ["◀", "▲", "▶", "▼"]
const STEP := ["dance_kuthu", "dance_bhangra", "dance_gana", "dance_hop"]
var main: Node
var ring := Vector3.INF
var set_: Node3D = null
var rival: CharacterRig = null
var crowd: Array[CharacterRig] = []
var on := false
var t := 0.0
var notes: Array = []                # [second, key, state: 0 open, 1 good, 2 perfect, -1 missed]
var score := 0
var his := 0
var combo := 0
var level := 0
var stats := {"played": 0, "won": 0}
var _hud := Control.new()
var _word := ""
var _wt := 0.0
var _act := ""
var _late := 0.0
var _end := -1.0
var _bub: Bubble
var _i := 0
var _music := AudioStreamPlayer.new()
func _ready() -> void:
	var L := CanvasLayer.new(); L.layer = 2; add_child(L); L.add_child(_hud); _hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; _hud.draw.connect(_draw_hud); _hud.hide(); _music.stream = Sfx.stream("song_beat"); _music.volume_db = -6; add_child(_music)
func arrive() -> void:
	quit(); if set_: set_.queue_free()
	set_ = null; crowd.clear(); _todo.clear(); ring = Vector3.INF; if World.P == null or not World.P.id in ["nagercoil", "mumbai", "delhi", "chennai"]: return
	ring = main.fair.free_land(5.0, 40, 700, 0.12, true); if ring != Vector3.INF: main.fair.taken.append([ring, 5.0])
func spot(_n: String) -> Vector3: return ring + Vector3(0, 0, 6.4) if ring != Vector3.INF else Vector3.INF
func _build() -> void:
	set_ = Node3D.new(); set_.position = ring; set_.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(set_); set_.reset_physics_interpolation(); var b := MeshBuilder.new()
	b.lathe("cloth", Vector3(0, 0.02, 0), [Vector2(3.4, 0.0), Vector2(3.4, 0.03), Vector2(0.0, 0.035)], 28, Color(0.55, 0.36, 0.22)); b.lathe("signpaint", Vector3(0, 0.05, 0), [Vector2(3.35, 0.0), Vector2(3.2, 0.006)], 28, Color(0.95, 0.92, 0.85))
	for i in 4: var a := i * PI / 2 + PI / 4; var p := Vector3(cos(a) * 5.0, 0, sin(a) * 5.0); b.lathe("wood", p, [Vector2(0.05, 0), Vector2(0.04, 3.6)], 6, Color(0.40, 0.28, 0.17))
	for i in 4:
		var a := i * PI / 2 + PI / 4; var p := Vector3(cos(a) * 5.0, 3.5, sin(a) * 5.0); var q := Vector3(cos(a + PI / 2) * 5.0, 3.5, sin(a + PI / 2) * 5.0)
		for k in 12: var u := (k + 0.5) / 12.0; var c := p.lerp(q, u) - Vector3(0, 0.5 * sin(PI * u), 0); b.lathe("bulb", c, [Vector2(0, 0), Vector2(0.04, 0.05), Vector2(0, 0.10)], 6, [Color(1.0, 0.75, 0.3), Color(1.0, 0.25, 0.2), Color(0.3, 0.8, 1.0), Color(0.5, 1.0, 0.4)][k % 4])
	b.box("flat", Vector3(-3.9, 0.55, -2.4), Vector3(0.7, 1.1, 0.6), Color(0.05, 0.05, 0.06), "fblrt"); for y in [0.35, 0.80]: b.lathe("metal", Vector3(-3.9, y, -2.09), [Vector2(0.19, 0.0), Vector2(0.0, 0.01)], 14, Color(0.3, 0.3, 0.32))
	Tales.mesh(set_, b, 220); var l := OmniLight3D.new(); l.position.y = 3.2; l.omni_range = 8.5; l.light_energy = 1.4; l.light_color = Color(1.0, 0.82, 0.6); l.distance_fade_enabled = true; l.distance_fade_begin = 45; set_.add_child(l)
	_todo = range(clampi(int(Settings.v.npcs * 0.6), 9, 18)); _of = _todo.size()
	rival = CharacterRig.make("hero", {"skin": Color(0.60, 0.44, 0.33), "feet": Color(0.60, 0.44, 0.33), "hair": Color(0.2, 0.2, 0.2), "brow": Color(0.2, 0.2, 0.2), "top": Color(0.60, 0.44, 0.33), "bottom": Color(0.05, 0.20, 0.75)}); set_.add_child(rival); rival.position = Vector3(-1.2, 0.05, -0.5); _shorts(); _bub = Bubble.on(rival, 2.15)
	Tales.use(set_, Vector3(0, 0.1, 1.6), "Dance against Bheem", begin_battle)
## Whoever stands around: one in each picture, so that the picture never waits for eighteen people at once.
var _todo: Array = []
var _of := 1
func _comer(i: int) -> void:
	var a := TAU * i / _of + 0.12; if absf(angle_difference(a, PI / 2)) < 0.24: return      # the way in
	var k: String = ["man_shirt", "woman_kurta", "man_tee", "woman_sari", "man_lungi", "woman_tee", "man_shirt"][i % 7]; var r := CharacterRig.make(k, Tales.col(k, i * 11 + 4)); r.position = Vector3(cos(a), 0, sin(a)) * (4.1 + 0.35 * (i % 2)); r.rotation.y = atan2(-cos(a), -sin(a)); set_.add_child(r); r.position.y = World.ground(r.global_position) - ring.y + 0.02; r.until(70); crowd.append(r)
## Bare shoulders and blue shorts, broader than anybody in town.
func _shorts() -> void:
	var R := {"bottom": "man_shirt", "baggy": 0.25, "cuff": 1.0, "short": 0.55, "bare": 1}; rival.mesh.mesh = Wardrobe.hero_mesh("hero", R, "bare"); var S := Color(0.60, 0.44, 0.33)
	for i in rival.mesh.mesh.get_surface_count():
		var m: StandardMaterial3D = (rival.mesh.mesh.surface_get_material(i) as StandardMaterial3D).duplicate(); var n := m.resource_name; m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true
		match n:
			"bottom": m.albedo_texture = null; m.normal_enabled = false; m.albedo_color = Color(0.05, 0.20, 0.78)
			"top": m.albedo_texture = null; m.normal_enabled = false; m.albedo_color = Color(0.93, 0.72, 0.10)
			"shin": m.albedo_texture = null; m.normal_enabled = false; m.albedo_color = S * Lite.FLESH
			"skin", "feet": m.albedo_color = S
			_: m.albedo_color = Color.WHITE
		rival.mesh.set_surface_override_material(i, m)
	if rival.lite: rival.lite.queue_free(); rival.lite = null
	rival.skel.scale = Vector3(1.20, 1.03, 1.16); rival.until(0.0)
func begin_battle() -> void:
	if on or main.missions.talking(): return
	var P: Player = main.player; if P.vehicle: return
	on = true; stats.played += 1; t = -2.2; score = 0; his = 0; combo = 0; _i = 0; _end = -1.0; _act = ""; notes.clear(); var g := RandomNumberGenerator.new(); g.seed = stats.played * 77 + Time.get_ticks_msec(); var s := 1.2; var last := -1
	for i in NOTES:
		var k := g.randi() % 4; if k == last: k = (k + 1 + g.randi() % 3) % 4
		last = k; notes.append([s, k, 0]); s += BEAT * (2.0 if i < 6 else ([1.0, 2.0, 1.0][i % 3] if i < 15 else 1.0)) * (1.0 - 0.06 * level)
	P.teleport(set_.global_transform * Vector3(1.2, 0.08, -0.3), 0.0); P.riding = self; main.cam.yaw = 0.0; main.cam.pitch = -0.12; main.cam.snap(); _hud.show(); _music.play(); _bub.put("You? Dance? Against me?", 2.6); Voice.say("You? Dance? Against me?", 13, false, 1.1, true); GameState.toast.emit("Dance battle", "When an arrow reaches the circle, press that direction: W, A, S or D.")
func quit() -> void:
	if not on: return
	on = false; _hud.hide(); _music.stop(); if main.player.riding == self: main.player.riding = null; main.player.rig.act = ""
func press(k: int) -> void:
	if _i >= notes.size() or t < 0: return
	var q: Array = notes[_i]; var off := absf(t - q[0]); if off > 0.34: return      # nothing near: no punishment for eager feet
	if k != q[1]: _miss("Wrong way!"); return
	q[2] = 2 if off < 0.12 else 1; _i += 1; combo += 1; score += q[2] + (1 if combo >= 5 else 0); _word = "Perfect!" if q[2] == 2 else "Good"; _wt = 0.6; _act = STEP[k]; _late = 0.9; Sfx.play("click", -8, 1.0 + 0.1 * k)
	if combo in [5, 12, 20]: Sfx.play("cheer", -6)
func _miss(w: String) -> void: notes[_i][2] = -1; _i += 1; combo = 0; _word = w; _wt = 0.6; _act = ""; main.player.rig.play("stagger", 0.5); Sfx.play("step1", -4, 0.6)
func _physics_process(dt: float) -> void:
	if ring == Vector3.INF or main.state != main.PLAY: return
	var P: Player = main.player; var d := P.global_position.distance_to(ring)
	if set_ == null:
		if d < 110 and main.life.room == null: _build()
		return
	set_.visible = d < 240 and main.life.room == null
	if _todo.size() > 0: _comer(_todo.pop_front())
	if not on:
		if d < 60 and set_.visible: _idle(dt)
		return
	if P.rig.rag or P.vehicle: quit(); return
	t += dt; _wt -= dt; _late -= dt; var mv := GameInput
	for k in 4: if mv.just(KEYS[k]): press(k)
	if _i < notes.size() and t > notes[_i][0] + 0.26: _miss("Missed")
	for q in notes: if q.size() == 3 and t > q[0]: q.append(1); his += (2 if randf() < 0.40 + 0.08 * level else 1) if randf() < 0.82 + 0.03 * level else 0; rival.set_meta("a", STEP[q[1]])
	P.velocity = Vector3.ZERO; P.rig.speed = 0.0; P.rig.airborne = 0.0; P.rig.act = _act if _late > 0 else ("clap" if t < 0 else "dance"); P.heading = lerp_angle(P.heading, -0.25, 1 - exp(-6 * dt)); P.rig.rotation = Vector3(0, P.heading, 0); P.rig.animate(dt); rival.rotation.y = 0.25; rival.act = rival.get_meta("a", "dance") if t > 1.0 and _end < 0 else "flex"; rival.animate(dt)
	for i in crowd.size(): if (Engine.get_physics_frames() + i) % 2 == 0: crowd[i].act = "cheer" if combo >= 5 and i % 3 else ["clap", "film", "clap", "cheer"][i % 4]; crowd[i].animate(dt * 2)
	if _i >= notes.size() and _end < 0: _end = 1.4
	if _end > 0: _end -= dt; if _end <= 0: _finish()
	_hud.queue_redraw()
func _idle(dt: float) -> void:
	for i in crowd.size(): if (Engine.get_physics_frames() + i) % 3 == 0: crowd[i].act = ["clap", "", "talk", "film", "clap"][i % 5]; crowd[i].animate(dt * 3)
	rival.act = "flex" if fmod(Time.get_ticks_msec() * 0.001, 9.0) < 4.0 else "akimbo"; rival.animate(dt)
func _finish() -> void:
	var won := score > his; quit(); GameState.count("battle")
	if won: stats.won += 1; level = mini(level + 1, 4); GameState.coins += 250; Deeds.add(2); Sfx.play("cheer", 0); Tales.toast("You win the dance battle!   %d : %d" % [score, his], "₹250, and Bheem lifts your hand up to the sky."); _bub.put("Teach me that last step, please!", 4.0); main.player.rig.play("throw", 0.8)
	else: Tales.toast("Bheem wins   %d : %d" % [his, score], "He bows to you. Again?", true); _bub.put("Not bad! Come back tomorrow.", 4.0)
func _draw_hud() -> void:
	var W := _hud.size.x; var H := _hud.size.y; var c := Vector2(W / 2 - 220, H - 150); var F := Style.font(true, 700); _hud.draw_rect(Rect2(W / 2 - 330, H - 205, 660, 110), Color(Style.INK, 0.62)); _hud.draw_arc(c, 36, 0, TAU, 40, Style.MARI, 5.0, true)
	for i in range(_i, notes.size()):
		var q: Array = notes[i]; var x: float = c.x + (q[0] - t) * 190.0; if x > W / 2 + 310: break
		if x > c.x - 60: _hud.draw_circle(Vector2(x, c.y), 27, [Style.TEAL, Style.VERM, Color(0.30, 0.45, 0.85), Color(0.55, 0.30, 0.70)][q[1]]); _arrow(Vector2(x, c.y), q[1])
	_hud.draw_string(F, Vector2(W / 2 - 320, H - 215), "You  %d" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Style.MARI); _hud.draw_string(F, Vector2(W / 2 + 160, H - 215), "Bheem  %d" % his, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Style.CREAM)
	if _wt > 0: _hud.draw_string(F, Vector2(W / 2 - 120, H - 235), _word + ("   x%d" % combo if combo > 2 else ""), HORIZONTAL_ALIGNMENT_CENTER, 240, 38, Style.CREAM if _word != "Perfect!" else Style.MARI)
	if t < 0: _hud.draw_string(F, Vector2(W / 2 - 100, H / 2 - 60), str(ceili(-t)), HORIZONTAL_ALIGNMENT_CENTER, 200, 90, Style.MARI)
func _arrow(p: Vector2, k: int) -> void: var a: float = [PI, -PI / 2, 0.0, PI / 2][k]; var d := Vector2.from_angle(a); var s := d.orthogonal(); _hud.draw_colored_polygon(PackedVector2Array([p + d * 16, p + s * 14 - d * 8, p - s * 14 - d * 8]), Style.CREAM)
func tick() -> bool: return on
func begin(_s: Dictionary) -> void: _mark = stats.won
var _mark := 0
func step(s: Dictionary, _dt: float) -> int:
	if ring == Vector3.INF or stats.won > _mark: return 1
	main.missions.marker = ring; main.missions.objective.emit(s.objective, main.missions.mission().title); return 0
func stop() -> void: quit()
