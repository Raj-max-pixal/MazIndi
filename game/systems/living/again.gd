class_name Again extends Node3D
## People do not forget. Whoever you helped, or ran over, stands at your street a day later and speaks to you about it.
## And there is an old woman at her gate: ask her for water once, and from the next day on she calls you herself.
const KEEP := 6
## What they call out, what they say, and what you can answer: [words, their last word, good will, money]
const WORDS := {
	"lift": ["Hello! You there! The lift!", "You drove me yesterday, remember? I was in time, they had not even started. Today the tea is on me.", [["Any time", "No, no. People say that. You did it.", 0.1, 0], ["Then I take the tea", "Strong, with ginger. Sit, sit!", 0.15, -1]]],
	"photo": ["It's you! The photo!", "The picture you took of me: two hundred likes, and my mother has it in a frame beside the gods.", [["Beside the gods?", "A little lower. She is strict.", 0.1, 0], ["One more, both of us", "Yes! Chin up. Smile. Done!", 0.15, -2]]],
	"parcel": ["Hey! The packet!", "They got it, one minute before they closed. He asked who brought it. I said: a friend.", [["Good to hear", "So the word was true.", 0.1, 0], ["Is there another one?", "Not today. Today I carry it myself.", 0.1, 0]]],
	"wallet": ["My wallet! I mean, you!", "Every note was still inside. I told it at home and nobody believed me. Take this, for sweets.", [["Keep it", "Then take my blessing. It is heavier.", 0.2, 0], ["Thank you", "Jalebi, from the shop at the corner. Not the other one.", 0.1, 50]]],
	"bully": ["Wait! It's you!", "They walk on the other side of the street since that day. I sleep well again.", [["Call me if they come back", "They will not. They described you, and you were two metres tall.", 0.15, 0]]],
	"run": ["Runner! Hey!", "My legs still hurt. I practise now, every morning at five. You will see my back next time.", [["We will see", "You will. I said my back.", 0.1, 0]]],
	"way": ["I found it! Hello!", "You told me the right way. Everybody else pointed in a new direction.", [["Are you not new here any more?", "Since yesterday I also show people the way. All wrong, I think.", 0.1, 0]]],
	"other": ["Hello! Hello, you!", "You helped me, and then you were gone before I could say it. So I say it today: thank you.", [["It was nothing", "For you.", 0.1, 0]]],
	"hit": ["You! Stop there!", "You drove into me, and then you drove away. Look at this arm! Do you know what the doctor costs?", [["I am sorry. Take this for the doctor", "All right. You came back to it. Not everybody does. Drive slowly.", 0.9, -300], ["That was not me", "I saw your face from below. One does not forget it from there.", -0.2, 0], ["I have no time", "I had time. I lay on the road.", -0.3, 0]]],
	"beat": ["No. Stay there. Talk from there.", "You beat me, in the middle of the street. I have nothing to say to you. I only wanted to see if you look away.", [["I am sorry. Truly", "Hm. Then look at me when you say it. Good. Go now.", 0.7, 0], ["You started it", "I was buying bananas.", -0.2, 0]]]}
const AMMA := "Amma at the gate"
const CALLS := ["Come, come! Water?", "There you are. The pot is full.", "In this sun? Drink first, then walk."]
var main: Node
var who: Interior.Person = null
var now := {}                    # the entry that stands on the street
var amma: Interior.Person = null
var _spot: Fair.Spot = null
var _amma_spot: Fair.Spot = null
var _called := false
var _amma_called := false
var _t := 9.0
var _gate: Node3D = null
var _r := RandomNumberGenerator.new()
func _ready() -> void: _r.randomize()
static func book() -> Dictionary: return GameState.more.get_or_add("folk_again", {"list": [], "water": {}})
func arrive() -> void: _free(); _free_amma(); _t = 9.0
func _free() -> void:
	if is_instance_valid(who): who.queue_free()
	if is_instance_valid(_spot): _spot.queue_free()
	who = null; _spot = null; now = {}; _called = false
func _free_amma() -> void:
	if is_instance_valid(amma): amma.queue_free()
	if is_instance_valid(_amma_spot): _amma_spot.queue_free()
	if is_instance_valid(_gate): _gate.queue_free()
	amma = null; _amma_spot = null; _gate = null; _amma_called = false
## Something happened between you and this person. Only the colours are kept, not the person.
static func note(k: String, b: Brain) -> void:
	if b == null or not Npc.LOOKS.has(b.look) or b.job in ["police", "traffic police", "goon"] or World.P == null: return
	var L: Array = book().list; for q in L: if int(q.id) == int(b.id): if k in ["hit", "beat"] or not q.k in ["hit", "beat"]: q.k = k; q.day = GameState.day; q.tries = 0
	if L.any(func(q): return int(q.id) == int(b.id)): return
	var t := {}; for c in b.tints: if b.tints[c] is Color: t[c] = "#" + (b.tints[c] as Color).to_html(true)
	elif b.tints[c] is int or b.tints[c] is float or b.tints[c] is String: t[c] = b.tints[c]
	L.append({"k": k if WORDS.has(k) else "other", "id": b.id, "n": b.full if b.full != "" else b.name, "look": b.look, "tints": t, "day": GameState.day, "town": World.P.id, "tries": 0}); while L.size() > KEEP: L.pop_front()
func due() -> Dictionary:
	for q in book().list: if q.town == World.P.id and int(q.day) < GameState.day and int(q.tries) < 3: return q
	return {}
func _calm() -> bool: return main.state == main.PLAY and World.P != null and not main.life.room and main.player.vehicle == null and main.tasks._calm() and not main.tasks.busy() and main.player.global_position.y < 2000.0
func _process(dt: float) -> void:
	if main.state != main.PLAY or World.P == null: return
	var me: Vector3 = main.player.global_position
	if is_instance_valid(who):
		var d := who.global_position.distance_to(me); who.yaw = lerp_angle(who.yaw, atan2(me.x - who.global_position.x, me.z - who.global_position.z), 1.0 - exp(-4.0 * dt))
		if d < 13.0 and not _called: _called = true; who.act = "shout" if now.k in ["hit", "beat"] else "hail"; _say(who, WORDS[now.k][0], int(now.id)); GameState.toast.emit(now.n, "\"%s\"" % WORDS[now.k][0])
		elif d > 75.0: now.tries = int(now.tries) + 1; _free(); _t = 40.0
	if main.life.room: _home(dt); return
	if is_instance_valid(amma):
		var d := amma.global_position.distance_to(me); if d > 110.0 or GameState.hour > 20.5: _free_amma()
		elif d < 9.0 and not _amma_called and knows() and _calm(): _amma_called = true; var w: String = CALLS[GameState.day % CALLS.size()]; amma.act = "hail"; _say(amma, w, 70); GameState.toast.emit(AMMA, "\"%s\"" % w)
	_t -= dt; if _t > 0.0: return
	_t = 5.0; if not _calm() or not (Settings.persist or main.street_life.auto): return
	if who == null and GameState.hour > 7.0 and GameState.hour < 21.5: var q := due(); if q.size() > 0: meet(q)
	if amma == null and GameState.hour > 7.0 and GameState.hour < 19.5: water_gate()
func _say(p: Interior.Person, t: String, seed_: int) -> void: Voice.say(t, seed_, Cast.woman(p.get_meta("look", "man_shirt")), 1.0, true)
# --- the one who remembers -----------------------------------------------------------------------------------------
func meet(q: Dictionary) -> bool:
	var at: Vector3 = main.street_life.place_old(main.player.global_position); if at == Vector3.INF: return false
	_free(); now = q; var t := {}; for c in q.tints: t[c] = Color(String(q.tints[c])) if q.tints[c] is String and String(q.tints[c]).begins_with("#") else q.tints[c]
	who = Cast.person(self, main, q.look, at, 0.0, "", q.n, t); who.set_meta("look", q.look); who.player = null; _spot = Fair.Spot.new(); _spot.label = "Talk to %s" % q.n; _spot.f = talk; add_child(_spot); _spot.global_position = at + Vector3.UP * 0.3; return true
## You sit at home, and the bell rings: it is the one you helped yesterday.
var _ring := 14.0
var _room: Node = null
func at_home() -> bool: var R = main.life.room; return R != null and R.f.t == "home" and main.life.is_mine(R.f)
func _home(dt: float) -> void:
	if main.life.room != _room: _room = main.life.room; _ring = 14.0; return
	if who != null or not at_home() or not main.life.busy.is_empty() or main.life.asking() or GameState.hour < 9.0 or GameState.hour > 21.0 or not (Settings.persist or main.street_life.auto): return
	_ring -= dt; if _ring > 0.0: return
	_ring = 30.0; var q := due(); if q.size() > 0 and not q.k in ["hit", "beat"]: ring(q)
func ring(q: Dictionary) -> void:
	_free(); main.life.room_spots_off("again"); now = q; var R: Interior = main.life.room; var at := R.enter * Vector3(1, 0, 1) + Vector3(0.7, 0, -0.5); var t := {}; for c in q.tints: t[c] = Color(String(q.tints[c])) if q.tints[c] is String and String(q.tints[c]).begins_with("#") else q.tints[c]
	who = Cast.person(self, main, q.look, R.position + at, PI, "", q.n, t); who.set_meta("look", q.look); who.set_meta("float", 1); who.player = null; who.global_position = R.position + at; _called = true; Sfx.play("bell", -6); GameState.toast.emit("The bell rings", "%s stands at your door." % q.n); R.spots.append([at + Vector3(0, 0, 0.4), "again", "Talk to " + q.n, [], 0.0])
func at_spot(q: Array) -> bool:
	if q[1] != "again": return false
	if is_instance_valid(who): talk()
	return true
func talk() -> void:
	if now.is_empty(): return
	var W: Array = WORDS[now.k]; who.act = "argue" if now.k in ["hit", "beat"] else "talk"; _say(who, W[1], int(now.id)); var o := []; for a in W[2]: o.append([a[0] + ("  (₹%d)" % -int(a[3]) if int(a[3]) < -9 else ""), answer.bind(a)])
	main.life.ask(now.n, W[1], o)
func answer(a: Array) -> void:
	var L: Life = main.life; L.close(); var m := int(a[3]); if m < -9 and not L.pay(-m, "For the doctor"): return
	if m > 0: GameState.coins += m; Sfx.play("coin", -6)
	for b: Brain in main.traffic.residents: if b.id == int(now.id): b.opinion = clampf(b.opinion + float(a[2]), -1.0, 1.0); if float(a[2]) > 0.5: b.news = b.news.filter(func(z): return not z.get("bad", false))
	if m == -1: who.rig.hold("glass"); L.eat(0.06, 2.0); main.living.drink(0.35)
	if m == -2: main.player._emote = "selfie"; get_tree().create_timer(2.5, false).timeout.connect(func(): if main.player._emote == "selfie": main.player._emote = ""); Sfx.play("click", -2, 1.4)
	if float(a[2]) > 0.5: Deeds.add(2)
	who.act = {-1: "drink", -2: "selfie"}.get(m, "greet" if float(a[2]) > 0.0 else "fold"); _say(who, a[1], int(now.id)); GameState.toast.emit(now.n, "\"%s\"" % a[1]); GameState.count("remembered"); book().list.erase(now); now = {"k": "other", "id": now.id, "n": now.n, "tries": 9}; _called = true; main.life.room_spots_off("again"); if is_instance_valid(_spot): _spot.queue_free(); _spot = null
# --- water at the gate ----------------------------------------------------------------------------------------------
func knows() -> bool: return int(book().water.get(World.P.id, 999999)) < GameState.day
func water_gate() -> bool:
	if World.P.head.kind in ["ruins", "island"]: return false
	var P := World.P; for i in 6:
		var at: Vector3 = main.street_life.place_old(main.player.global_position); if at == Vector3.INF: continue
		var n := P.nearest(at, 8, 2); if n[0] < 0: continue
		var road: Vector3 = P.along(n[0], n[1])[0]; var out := (at - road) * Vector3(1, 0, 1); if out.length() < 0.5: continue
		out = out.normalized(); var house := false; for d in [2.0, 3.5, 5.0, 7.0]: if Nav.at(P, at + out * d) >= 0: house = true; break
		if house: stand(at, atan2(-out.x, -out.z)); return true
	return false
func stand(at: Vector3, yaw: float) -> void:
	_free_amma(); amma = Cast.person(self, main, "woman_elder", at, yaw, "", AMMA + World.P.id, People.wear("woman_elder", hash(World.P.id + "amma") % 99991, 70, {}, [])); amma.set_meta("look", "woman_elder"); var b := MeshBuilder.new()
	b.box("wood", Vector3(0.75, 0.24, 0.0), Vector3(0.5, 0.48, 0.5), Color(0.40, 0.26, 0.15), "fblrt"); b.lathe("flat", Vector3(0.75, 0.48, 0.0), [Vector2(0.10, 0), Vector2(0.20, 0.10), Vector2(0.21, 0.20), Vector2(0.11, 0.32), Vector2(0.14, 0.37), Vector2(0.0, 0.37)], 14, Color(0.66, 0.33, 0.19)); b.lathe("metal", Vector3(0.93, 0.48, 0.16), [Vector2(0.0, 0), Vector2(0.035, 0), Vector2(0.042, 0.11), Vector2(0.036, 0.11), Vector2(0.0, 0.02)], 10, Color(0.80, 0.81, 0.83))
	_gate = Node3D.new(); add_child(_gate); _gate.global_position = at; _gate.rotation.y = yaw; var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 45.0; _gate.add_child(m)
	_amma_spot = Fair.Spot.new(); _amma_spot.label = "A glass of water" if knows() else "Ask for water"; _amma_spot.f = water; add_child(_amma_spot); _amma_spot.global_position = at + Vector3(sin(yaw), 0.3 / 0.9, cos(yaw)) * 0.9
func water() -> void:
	var first: bool = not book().water.has(World.P.id); var old := knows(); if first: book().water[World.P.id] = GameState.day
	amma.act = "fill"; main.life.ask(AMMA, "Water? Of course. Nobody goes thirsty past this gate. Wait, the cool pot." if first else ("You rang yesterday, you need not ring today. I saw you from the window." if old else "Another one? Drink slowly."), [["Drink", _drink], ["Thank you, not now", main.life.close]])
func _drink() -> void:
	main.life.close(); var P: Player = main.player; P.rig.hold("glass"); P._emote = "drink"; main.living.drink(0.8); GameState.count("gate_water"); amma.act = "greet"
	get_tree().create_timer(2.6, false).timeout.connect(func(): if P._emote == "drink": P._emote = ""; P.rig.hold("")); GameState.toast.emit(AMMA, "\"%s\"" % ["Go well. Come again when you pass.", "My son drank exactly like that.", "And put something on your head!"][GameState.day % 3])
