class_name StreetLife extends Node3D
## Three small things of an Indian street: somebody snatches your phone and you run after them, an old person sits at the side of the street and you can give something,
## and the village head writes: tea, two minutes, hot.
const GIFT_DAYS := 3             # after so many days of help the old person has a basket to sell from
const THANKS := ["May you live a hundred years.", "God sees what the street does not.", "My own son walks past. You did not.", "Today I will eat rice, not only tea."]
const TALES := ["I drove a bus for thirty-one years. This road was red earth and two rows of tamarind trees.", "My wife sold jasmine at this corner. When the evening smells of it, I sit a little longer.", "I had land once. The paper had one wrong letter, and the letter won.", "Children ask me the time. I say: time for you to go home."]
const HEADS := ["Village head Ponnusamy", "Village head Meenakshi", "Village head Bhaskaran", "Village head Lakshmamma"]
var main: Node
var asking := Asking.new()
var auto := false                # tests: let the random things happen too
var thief: Npc = null
var old: Interior.Person = null
var _old_spot: Fair.Spot = null
var _basket: Node3D = null
var office: Node3D = null
var head: Interior.Person = null
var _head_at := Vector3.INF
var _t := 8.0
var _snatch := 150.0
var _far := 0.0
var _caught := false
var _since := 0.0
var _pal := {}                   # the tea job: {from, heat, full, spill, v}
var _r := RandomNumberGenerator.new()
func _ready() -> void: asking.main = main; add_child(asking); _r.randomize()
static func book() -> Dictionary: return GameState.more.get_or_add("street_life", {})
func gone() -> bool: return bool(book().get("no_phone", false))
func arrive() -> void: clear(); _t = 6.0; _snatch = maxf(_snatch, 60.0)
func clear() -> void:
	asking.drop(); if is_instance_valid(thief): thief.queue_free()
	thief = null; if gone(): _back("The phone was in the lining of your bag all the time.", false)
	if is_instance_valid(old): old.queue_free()
	if is_instance_valid(_old_spot): _old_spot.queue_free()
	if is_instance_valid(_basket): _basket.queue_free()
	if is_instance_valid(office): office.queue_free()
	old = null; _old_spot = null; _basket = null; office = null; head = null; _head_at = Vector3.INF; _pal = {}
func _spot(par: Node3D, p: Vector3, label: String, f: Callable) -> Fair.Spot: var s := Fair.Spot.new(); s.label = label; s.f = f; par.add_child(s); s.global_position = p; return s
func _calm() -> bool: return main.state == main.PLAY and World.P != null and not main.life.room and main.tasks._calm() and not main.tasks.busy() and main.culture.calls.free_() and not asking.up() and not main.player.rig.rag
func _process(dt: float) -> void:
	if main.state != main.PLAY or not World.P: return
	_chase(dt); _t -= dt; if _t <= 0.0: _t = 2.0; _sitting(); _maybe()
	if office and _pal.is_empty() and office.global_position.distance_to(main.player.global_position) > 160.0: office.queue_free(); office = null; head = null
func _maybe() -> void:
	if not (Settings.persist or auto) or not _calm(): return
	var h := GameState.hour; var B := book()
	if h > 8.0 and h < 18.0 and GameState.day >= int(B.get("tea_next", 1)) and _r.randf() < 0.02: B["tea_next"] = GameState.day + 2; message(); return
	_snatch -= 2.0; if _snatch > 0.0 or int(B.get("snatched", -9)) > GameState.day - 3 or main.player.vehicle or gone() or int(Settings.v.npcs) < 1: return
	var P: Vector3 = main.player.global_position; var n: int = main.traffic.people.filter(func(q): return is_instance_valid(q) and q.global_position.distance_to(P) < 22.0).size()
	if n >= 5 and _r.randf() < 0.10: _snatch = 200.0; snatch()

# --- the phone thief ------------------------------------------------------------------------------------------
## Comes from behind, takes the phone out of the hand and runs. Tap them, knock them down, or win the short fight.
func snatch() -> bool:
	var P: Player = main.player; if gone() or P.vehicle or P.air or main.life.room: return false
	if main.phone.on: main.phone.close()
	var at := Vector3.INF; for i in 12: var a := P.heading + PI + (i - 6) * 0.35; var q := P.global_position + Vector3(sin(a), 0, cos(a)) * 1.1; if Nav.at(World.P, q) < 0: at = q; break
	if at == Vector3.INF: return false
	var b := Brain.make(_r.randi() & 0xffffff, World.P.head.state, "labourer"); b.job = "goon"; b.look = ["man_tee", "man_shirt"][_r.randi() % 2]; b.brave = 0.4; b.health = 60.0; at.y = World.ground(at + Vector3.UP) + 0.05
	thief = main.force.step_out(b, at); thief.set_meta("keep", true); thief._heading = P.heading; _run(); _caught = false; _far = 0.0; _since = 0.0
	book()["no_phone"] = true; book()["snatched"] = GameState.day; P._emote = ""; P.rig.hold(""); P.rig.flinch(); Sfx.play("hit", -8, 1.4);
	GameState.toast.emit("Your phone!", "Snatched. Run after the thief."); Voice.say("Hey! Stop! My phone!", 11, false, 1.0, true); return true
func _run() -> void: thief._leave(); var e := World.P.nearest(thief.global_position, 11, 4); thief.e = e[0]; thief.s = e[1] if e[0] >= 0 else 0.0; thief.state = "steal"; thief._t = 60.0; thief.rig.act = ""; thief.rig.hold("phone"); thief._flee_from(main.player.global_position)
func _chase(dt: float) -> void:
	if not gone(): return
	if not is_instance_valid(thief) or thief.dead: thief = null; _back("It lay on the ground. One more scratch, that is all."); return
	var P: Player = main.player; var d := thief.global_position.distance_to(P.global_position); main.missions.marker = thief.global_position if main.missions.marker == Vector3.INF else main.missions.marker
	if thief.state in ["down", "hurt", "held"]: _let_go("\"Take it, take it! It has no charge anyway.\""); return
	if thief.state in ["arrest", "carried"]: _let_go("The police hand it back. They took one selfie."); return
	_since += dt; if d < 1.5 and not _caught and _since > 2.0 and P.vehicle == null:
		_caught = true
		if _r.randf() < 0.55: thief._start("fight", P, P.global_position); GameState.toast.emit("Cornered", "They will not give it back. Fight!")
		else: P._emote = ""; thief._fall((thief.global_position - P.global_position).normalized() * 2.0, 6.0); return
	if thief.state != "fight" and thief.state != "steal": _run()
	if thief.state == "steal": thief._t = 30.0
	_far = _far + dt if d > 85.0 else 0.0
	if _far > 5.0: _lost()
func _let_go(words: String) -> void: var n := thief; thief = null; n.remove_meta("keep"); n.rig.hold(""); GameState.count("phone_back"); Deeds.add(1); _back(words)
func _back(words: String, tell := true) -> void:
	book().erase("no_phone"); if tell: GameState.toast.emit("You have your phone again", words); Sfx.play("complete", -6)
## Out of sight. The phone is not gone for ever: the company blocks it, and a cheap one is brought.
func _lost() -> void:
	if is_instance_valid(thief): thief.remove_meta("keep"); thief.queue_free()
	thief = null; var c: int = mini(600, main.life.have()); if c > 0: main.life.pay(c, "New phone")
	_back("", false); GameState.toast.emit("The thief got away", "You buy a simple phone at the corner for ₹%d. Your number is the same." % c)

# --- somebody at the side of the street ---------------------------------------------------------------------------
func _town() -> Dictionary: var D: Dictionary = book().get_or_add("old", {}); return D.get_or_add(World.P.id, {"days": 0, "last": -1})
func _sitting() -> void:
	var P: Vector3 = main.player.global_position
	if is_instance_valid(old):
		if old.global_position.distance_to(P) < 120.0 and GameState.hour > 6.0 and GameState.hour < 21.5: return
		if old.global_position.distance_to(P) < 35.0: return
		old.queue_free(); _old_spot.queue_free(); if is_instance_valid(_basket): _basket.queue_free()
		old = null; _basket = null
	if main.life.room or main.player.air or GameState.hour < 6.5 or GameState.hour > 20.5 or World.P.head.kind in ["ruins", "island"]: return
	var at := place_old(P); if at != Vector3.INF: seat(at)
func place_old(P: Vector3) -> Vector3:
	for i in 16:
		var a := _r.randf() * TAU; var side := 1.0 if i % 2 else -1.0; var q := World.P.roadside(P + Vector3(cos(a), 0, sin(a)) * _r.randf_range(28, 70), side, 1.7)
		if q.distance_to(P) < 22.0 or World.P.on_road(q, 0.9) or q.y < 0.8 and World.P.sea: continue
		var ok := true; for k in 8: var w := q + Vector3(cos(k * TAU / 8), 0, sin(k * TAU / 8)) * 0.9; if Nav.at(World.P, w) >= 0 or absf(World.P.height(w.x, w.z) - q.y + 0.16) > 0.25: ok = false; break
		if ok: return Vector3(q.x, World.ground(q + Vector3.UP), q.z)
	return Vector3.INF
func seat(at: Vector3) -> void:
	var e := World.P.nearest(at, 8, 4); var r: Vector3 = World.P.along(e[0], e[1])[0] if e[0] >= 0 else at + Vector3.BACK; var yaw := atan2(r.x - at.x, r.z - at.z); var T := _town(); var woman := posmod(hash(World.P.id), 2) == 0
	old = Cast.person(self, main, "woman_elder" if woman else "man_veshti", at, yaw, "", "old one of " + World.P.id, People.wear("woman_elder" if woman else "man_veshti", hash(World.P.id) % 99991, 74, {}, [])); old.sit = 1.0; old.drop = 0.80; old.rig.cross = 1.0; old.player = null
	var sells: bool = int(T.days) >= GIFT_DAYS; _basket = Node3D.new(); add_child(_basket); _basket.global_position = at; _basket.rotation.y = yaw; var b := MeshBuilder.new(); b.box("cloth", Vector3(0, 0.012, 0.1), Vector3(1.0, 0.016, 0.95), Color(0.42, 0.20, 0.17) if woman else Color(0.25, 0.32, 0.36), "ft")
	b.lathe("metal", Vector3(0.40, 0.02, 0.50), [Vector2(0, 0), Vector2(0.06, 0), Vector2(0.10, 0.055), Vector2(0.095, 0.055), Vector2(0.05, 0.012), Vector2(0, 0.012)], 14, Color(0.72, 0.73, 0.75))
	if sells:
		b.lathe("cloth", Vector3(-0.05, 0.02, 0.62), [Vector2(0, 0), Vector2(0.22, 0), Vector2(0.29, 0.14), Vector2(0.27, 0.14), Vector2(0.25, 0.10), Vector2(0, 0.13)], 16, Color(0.66, 0.50, 0.28)); for i in 40: var g := _r.randf() * TAU; var q := sqrt(_r.randf()) * 0.22; b.box("flat", Vector3(-0.05 + cos(g) * q, 0.155 + 0.03 * (1.0 - q / 0.22), 0.62 + sin(g) * q), Vector3(0.034, 0.022, 0.02), Color(0.74, 0.54, 0.30).darkened(0.25 * _r.randf()), "fblrt")
		for i in 4: b.lathe("cloth", Vector3(-0.40, 0.02, 0.42 + i * 0.09), [Vector2(0, 0), Vector2(0.036, 0.11), Vector2(0, 0.11)], 7, Color(0.88, 0.86, 0.78))
	else: b.lathe("wood", Vector3(-0.44, 0.02, 0.30), [Vector2(0.012, 0), Vector2(0.012, 0.02)], 6, Color(0.4, 0.26, 0.15)); b.box("wood", Vector3(-0.46, 0.03, 0.15), Vector3(0.026, 0.026, 0.95), Color(0.42, 0.28, 0.16), "fblrt")
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 45; _basket.add_child(m); _old_spot = _spot(self, _basket.global_transform * Vector3(0, 0.3, 1.1), "Buy peanuts" if sells else "Sit down for a moment", _meet_old)
func _name() -> String: return "The old woman" if posmod(hash(World.P.id), 2) == 0 else "The old man"
func _meet_old() -> void:
	var L: Life = main.life; var T := _town(); if int(T.days) >= GIFT_DAYS: L.ask(_name(), "You again! Look, I sell now. You paid for this basket, a little every day.", [["A paper cone, ₹20", _peanuts], ["I am glad", L.close], ["Tell me something", _tale]]); return
	var o := [["Give ₹10", give.bind(10)], ["Give ₹100", give.bind(100)]]; for id in GameState.bag: if o.size() < 3 and Goods.info(str(id)).get("slot", "") == "food" and Goods.count(str(id)) > 0: o.append(["Give the " + str(Goods.info(str(id)).n).to_lower(), _food.bind(str(id))])
	o.append(["Tell me something", _tale]); o.append(["Go on", L.close]); L.ask(_name(), "Come, sit. The road is long, and I have the whole day.", o)
func give(n: int) -> void:
	main.life.close(); if not main.life.pay(n, "For the old one"): return
	_gave(1 if n < 100 else 2)
func _food(id: String) -> void:
	main.life.close(); if Goods.count(id) < 1: return
	Goods.take(id); if is_instance_valid(old): old.act = "eat"
	_gave(2)
func _gave(good: int) -> void:
	var T := _town(); var P: Player = main.player; P._emote = "greet"; get_tree().create_timer(1.6, false).timeout.connect(func(): if P._emote == "greet": P._emote = ""); if is_instance_valid(old) and old.act != "eat": old.act = "greet"
	var w: String = THANKS[_r.randi() % THANKS.size()]; Voice.say(w, 77, posmod(hash(World.P.id), 2) == 0, 1.0, true); GameState.toast.emit(_name(), "\"%s\"" % w); GameState.count("gave")
	if int(T.last) == GameState.day: return      # the good name of a day comes once
	T.last = GameState.day; T.days = int(T.days) + 1; Deeds.add(good); if int(T.days) == GIFT_DAYS: Phone.msg("Somebody from the street", "The old one at the corner sells peanuts now. They told everybody who helped.")
func _peanuts() -> void: main.life.close(); if main.life.pay(20, "Peanuts"): main.life.eat(0.10, 4.0); GameState.toast.emit("Warm peanuts", "With salt, in yesterday's newspaper.")
func _tale() -> void: main.life.close(); var w: String = TALES[(GameState.day + int(_town().days)) % TALES.size()]; Voice.say(w, 77, posmod(hash(World.P.id), 2) == 0, 1.0, true); main.life.ask(_name(), w, [["Thank you", main.life.close]])

# --- tea for the village head ----------------------------------------------------------------------------------
func _who() -> String: return HEADS[posmod(hash(World.P.id + "head"), HEADS.size())]
func message() -> void: asking.ask(_who(), "I am in the office, twenty people are waiting. Bring me a glass of tea from the stall. In two minutes, hot. Can you?", _answered)
func _answered(yes: bool) -> void:
	if not yes: GameState.toast.emit(_who(), "\"No? Then I drink water.\""); Phone.msg(_who(), "Fine. I remember who had no time."); return
	if not begin(): Phone.msg(_who(), "Leave it, somebody brought coffee.")
## Picks a stall near you and an office a short ride from it.
func begin() -> bool:
	var L: Life = main.life; var P := World.P; if main.tasks.busy(): return false
	var S := {}; var bd := INF
	for t in ["tea", "coffee", "food", "bakery"]:
		for f in L.facilities(t): var d: float = Life.at(f).distance_to(main.player.global_position) + (0.0 if t == "tea" else 120.0); if d < bd and P.nearest(Life.at(f), 11, 2)[0] >= 0: bd = d; S = f
	if S.is_empty() or bd > 900.0: return false
	var from := Life.front(S, 1.4); if not _office(from): return false
	main.tasks.job = {"k": "headtea", "who": null, "title": "Tea for the village head", "pay": 0, "left": -1.0}; main.tasks._sign.hide(); main.missions._beam.hide(); main.missions._clear()
	_pal = {"from": from, "way": _pal_way, "at": 0}; main.tasks._point(from); main.way = P.route(main.player.global_position, from); main.tasks._say("Fetch a glass of tea at %s" % Life.title(S)); return true
var _pal_way := 0.0
func _office(from: Vector3) -> bool:
	var P := World.P
	for i in 300:
		var a := _r.randf() * TAU; var q := P.roadside(from + Vector3(cos(a), 0, sin(a)) * _r.randf_range(130, 330 + i), 1.0 if i % 2 else -1.0, 3.6); var c := Vector3(q.x, P.height(q.x, q.z), q.z); if P.on_road(c, 2.9) or P.sea and c.y < 0.8: continue
		var lo := INF; var hi := -INF; var bad := false; for k in 12: var w := c + Vector3(cos(k * TAU / 12), 0, sin(k * TAU / 12)) * (2.7 if k % 2 else 1.5); var y := P.height(w.x, w.z); lo = minf(lo, y); hi = maxf(hi, y); bad = bad or Nav.at(P, w) >= 0
		if bad or hi - lo > (0.6 if i < 150 else 1.0) or main.fair.sites.any(func(s): return s.position.distance_to(c) < s.r + 4.0): continue
		var way := P.route(from, c); var l := 0.0; for z in range(1, way.size()): l += way[z].distance_to(way[z - 1])
		if way.size() < 2 or l < 140.0 or l > 460.0 + i: continue
		var e := P.nearest(c, 8, 4); var r: Vector3 = P.along(e[0], e[1])[0]; c.y = hi; _pal_way = l; _build(c, atan2(r.x - c.x, r.z - c.z)); return true
	return false
func _build(at: Vector3, yaw: float) -> void:
	if is_instance_valid(office): office.queue_free()
	office = Node3D.new(); add_child(office); office.global_position = at; office.rotation.y = yaw; var b := MeshBuilder.new(); var R := Color(0.60, 0.27, 0.17)
	b.box("concrete", Vector3(0, 0.0, 0), Vector3(4.2, 0.30, 3.2), Color(0.56, 0.32, 0.25), "fblrt"); b.box("plaster", Vector3(0, 1.45, -1.45), Vector3(4.0, 2.7, 0.14), Color(0.90, 0.86, 0.74), "fblrt"); for x in [-1.93, 1.93]: b.box("plaster", Vector3(x, 0.65, -0.55), Vector3(0.12, 1.1, 1.8), Color(0.88, 0.83, 0.70), "fblrt"); b.lathe("wood", Vector3(x, 0.15, 1.35), [Vector2(0.09, 0), Vector2(0.07, 0.12), Vector2(0.06, 2.1), Vector2(0.09, 2.25)], 9, Color(0.36, 0.21, 0.12))
	b.box("plaster", Vector3(0, 0.42, -1.36), Vector3(4.0, 0.5, 0.02), Color(0.14, 0.42, 0.45), "f")      # the painted lower half of every office
	for s in [1.0, -1.0]:      # two slopes of clay tiles
		for i in 7: var z0: float = s * (0.02 + i * 0.29); var y0 := 3.35 - i * 0.135; b.xf = Transform3D(Basis(Vector3.RIGHT, s * 0.44), Vector3(0, y0, z0)); for k in 18: b.lathe("brick", Vector3(-2.38 + k * 0.28, 0, 0), [Vector2(0.10, -0.012), Vector2(0.10, 0.02), Vector2(0, 0.05)], 7, R.darkened(0.22 * _r.randf()))
		b.xf = Transform3D(Basis(Vector3.RIGHT, s * 0.44), Vector3(0, 2.92, s * 0.92)); b.box("brick", Vector3.ZERO, Vector3(5.05, 0.05, 2.25), R.darkened(0.15), "fblrtd")
	b.xf = Transform3D(); b.box("wood", Vector3(0, 0.90, 0.15), Vector3(1.5, 0.05, 0.72), Color(0.42, 0.26, 0.15), "fblrtd"); for x in [-0.68, 0.68]: for z in [-0.14, 0.44]: b.box("wood", Vector3(x, 0.52, z), Vector3(0.06, 0.74, 0.06), Color(0.36, 0.22, 0.12), "fblr")
	for i in 5: b.box("cloth", Vector3(-0.50 + 0.012 * (i % 2), 0.945 + i * 0.035, 0.10), Vector3(0.24, 0.032, 0.32), [Color(0.80, 0.62, 0.40), Color(0.78, 0.76, 0.68), Color(0.62, 0.30, 0.26)][i % 3], "fblrt")
	b.box("cloth", Vector3(0.05, 0.93, 0.18), Vector3(0.22, 0.008, 0.30), Color(0.95, 0.94, 0.90), "ft"); b.lathe("metal", Vector3(0.45, 0.925, 0.2), [Vector2(0, 0), Vector2(0.06, 0), Vector2(0.055, 0.04), Vector2(0, 0.075)], 12, Color(0.72, 0.56, 0.22))
	b.box("wood", Vector3(0, 0.55, -0.62), Vector3(0.52, 0.05, 0.50), Color(0.40, 0.25, 0.14), "fblrtd"); b.box("wood", Vector3(0, 1.0, -0.86), Vector3(0.52, 0.80, 0.05), Color(0.40, 0.25, 0.14), "fblrt"); for x in [-0.23, 0.23]: for z in [-0.84, -0.40]: b.box("wood", Vector3(x, 0.34, z), Vector3(0.05, 0.40, 0.05), Color(0.34, 0.20, 0.11), "fblr")
	b.box("wood", Vector3(1.25, 1.95, -1.36), Vector3(0.62, 0.46, 0.03), Color(0.30, 0.18, 0.10), "f"); b.box("flat", Vector3(1.25, 1.95, -1.34), Vector3(0.52, 0.36, 0.01), Color(0.80, 0.74, 0.60), "f"); var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 220; office.add_child(m)
	OwnPlaces.text(office, "VILLAGE OFFICE", Vector3(0, 2.32, -1.36), 2.4, 0.26, Color(0.25, 0.10, 0.06)); var body := StaticBody3D.new(); body.collision_layer = 16; body.collision_mask = 0; office.add_child(body)
	for q in [[Vector3(0, 0, 0), Vector3(4.2, 0.30, 3.2)], [Vector3(0, 1.45, -1.45), Vector3(4.0, 2.7, 0.14)], [Vector3(0, 0.55, 0.15), Vector3(1.5, 0.8, 0.72)], [Vector3(-1.93, 0.65, -0.55), Vector3(0.12, 1.1, 1.8)], [Vector3(1.93, 0.65, -0.55), Vector3(0.12, 1.1, 1.8)]]: var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = q[1]; c.shape = s; c.position = q[0]; body.add_child(c)
	var woman := _who().ends_with("i") or _who().ends_with("a"); var X := office.global_transform; head = Cast.person(office, main, "woman_sari" if woman else "man_veshti", X * Vector3(0, 0.15, -0.55), yaw, "scroll", _who(), People.wear("woman_sari" if woman else "man_veshti", hash(World.P.id) % 9973, 58, {}, []) if woman else {"top": Color(0.95, 0.95, 0.93), "bottom": Color(0.96, 0.96, 0.94)}); head.sit = 1.0; head.drop = 0.42; head.rig.hold("phone"); head.player = null
	for i in 2: Cast.person(office, main, ["woman_sari", "man_lungi"][i], X * Vector3([-1.35, 1.35][i], 0.15, 0.95), yaw + PI + [0.4, -0.4][i], ["fold", "read"][i], "waiting %d" % i)
	_head_at = X * Vector3(0, 0.15, 1.15)
## Called by Tasks while the tea is on its way.
func tea_work(dt: float) -> void:
	var P: Player = main.player; var J: Dictionary = main.tasks.job
	if _pal.is_empty() or not is_instance_valid(office): main.tasks._end(false, "The office is closed."); return
	if _pal.at == 0:
		if P.vehicle == null and P.global_position.distance_to(_pal.from) < 2.6 and main.life.pay(12, "A glass of tea"):
			var full := maxf(120.0, 25.0 + _pal_way / 3.2); _pal.merge({"at": 1, "heat": full, "full": full, "spill": 0.0, "v": 0.0}, true); P.rig.hold("glass"); main.tasks._point(_head_at); main.way = World.P.route(P.global_position, _head_at); main.tasks._say("Bring the tea to the village office while it is hot. No jumping, no bumps."); GameState.toast.emit("Hot tea", "Two minutes. Hold it straight.")
		return
	_pal.heat -= dt; main.missions.time_left = maxf(0.0, _pal.heat); var v := P.vehicle.speed if P.vehicle else P.velocity.length(); var jump: bool = P.vehicle == null and (P.velocity.y > 2.5 and not _pal.get("up", false)); _pal["up"] = P.vehicle == null and P.velocity.y > 2.5
	if jump: _spill(0.12)
	if P.vehicle and P.vehicle.get("bumped_") == true: P.vehicle.bumped_ = false; _spill(0.25)
	elif P.vehicle and absf(v - _pal.v) > 26.0 * dt + 0.6: _spill(0.10)
	if P.rig.rag: _spill(1.0)
	_pal.v = v; if P.vehicle == null and P._emote == "" and P.rig._held_n != "glass": P.rig.hold("glass")
	if _pal.spill >= 0.85: _done(); GameState.toast.emit("The glass is empty", "The tea is on the road and on your trousers."); main.tasks._end(false, "No tea today."); return
	if _pal.heat < -60.0: _done(); Phone.msg(_who(), "Keep it. I went home."); main.tasks._end(false, "Too late. The office is empty."); return
	if P.vehicle == null and P.global_position.distance_to(_head_at) < 2.0: _serve(J)
func _spill(n: float) -> void:
	if Time.get_ticks_msec() < int(_pal.get("wet", 0)): return
	_pal["wet"] = Time.get_ticks_msec() + 700; _pal.spill += n; Sfx.play("splash", -16, 1.8); if _pal.spill < 0.85: GameState.toast.emit("Careful!", "Tea over the fingers. %d%% left." % int(100 * (1.0 - _pal.spill)))
func _serve(J: Dictionary) -> void:
	var hot: float = clampf(_pal.heat / _pal.full, 0.0, 1.0); var rest: float = 1.0 - _pal.spill; J.pay = int((60 + 240 * smoothstep(0.0, 0.25, hot)) * rest) if _pal.heat > 0.0 else 20; var w := "\"Hot! And full! You are a treasure.\"" if hot > 0.2 and rest > 0.8 else ("\"Half a glass. The road drank the rest?\"" if rest <= 0.8 else ("\"Warm. I say nothing.\"" if _pal.heat > 0.0 else "\"This is cold. In my time tea was a duty.\""))
	_done(); if is_instance_valid(head): head.rig.hold("glass"); head.act = "drink"
	Voice.say(w.trim_prefix("\"").trim_suffix("\""), 52, _who().ends_with("i") or _who().ends_with("a"), 1.0, true); GameState.count("headtea"); main.tasks._end(true, w)
func _done() -> void: main.player.rig.hold(""); _pal = {}
