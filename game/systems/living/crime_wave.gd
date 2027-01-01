class_name CrimeWave extends Node3D
## Crime that is not yours: men with a gun who want your purse, a masked one in the shop while you buy, a bank with its bell ringing and three who run out with the bags.
## And yours: a till behind the counter, if you stand before it with a gun in the hand.
const WAIT := 540.0                  # seconds between two of these, at least
const TILL := {"goldsmith": 9000, "electronics": 5200, "mall": 4200, "food": 2600, "hotel": 3800, "petrol": 3400}
const HANDS := ["Nobody moves! The till, open it!", "Hands up, all of you! Quick!", "This is a robbery! Phones on the floor!"]
var main: Node
var auto := true
var men: Array = []                  # the armed ones of a scene in the street
var kind := ""                       # "", "purse", "bank"
var take := 0
var stats := {"purse": 0, "shop": 0, "bank": 0, "stopped": 0, "till": 0}
var _wait := 300.0
var _t := 0.0
var _step := ""
var _from := Vector3.ZERO
var _run := Vector3.ZERO
var _r := RandomNumberGenerator.new()
var _mask: Interior.Person           # the one in the shop
var _bub: Bubble
var _in := ""                        # room we are in
func _ready() -> void: _r.randomize()
static func book() -> Dictionary: return GameState.more.get_or_add("wave", {"till": {}, "shop": -9})
func arrive() -> void: clear(); _wait = maxf(_wait, 120.0)
func clear() -> void:
	for n in men: if is_instance_valid(n): n.remove_meta("keep"); if n.state == "puppet": n.state = "act"; n._resume()
	men.clear(); kind = ""; _step = ""; if is_instance_valid(_mask): _mask.queue_free()
	_mask = null; _bub = null
func _calm() -> bool: return main.traffic.law.stars() == 0 and not main.tasks.busy() and not main.missions.talking() and not main.life.asking() and main.life.busy.is_empty() and not main.film.robbing() and not main.race.active() and GameState.day >= 1

func _process(dt: float) -> void:
	if main.state != main.PLAY or World.P == null: return
	if main.life.room: _inside(dt); return
	if _in != "": _in = ""; if is_instance_valid(_mask): _mask.queue_free(); _mask = null
	match kind:
		"purse": _purse(dt); return
		"bank": _bank(dt); return
	_wait -= dt; if _wait > 0.0 or not auto or not (Settings.persist or main.street_life.auto): return
	_wait = 30.0; if not _calm() or World.P.head.kind in ["ruins", "island"] or Settings.v.npcs < 7: return
	var h := GameState.hour; var P: Player = main.player
	if not P.vehicle and (DayNight.dark() or h > 23.0 or h < 1.0) and _r.randf() < 0.5: if rob_you(): _wait = WAIT; return
	if h > 9.5 and h < 17.0 and _r.randf() < 0.25: if rob_bank(): _wait = WAIT * 1.6

# --- people with a gun -----------------------------------------------------------------------------------
func armed_man(at: Vector3, look := "") -> Npc:
	var b := Brain.make(_r.randi() & 0xffffff, World.P.head.state, "labourer"); b.job = "goon"; b.look = look if look != "" else ["man_tee", "man_shirt"][_r.randi() % 2]; b.brave = 0.8; b.health = 60.0
	var n: Npc = main.force.step_out(b, at); n.set_meta("keep", true); n.set_meta("gun", true); n._leave(); n.state = "puppet"; men.append(n); return n
## A puppet walks: true when it is there.
func _go(n: Npc, to: Vector3, v: float, dt: float) -> bool:
	var w := (to - n.global_position) * Vector3(1, 0, 1); var there := w.length() < 0.35; if not there:
		n._heading = lerp_angle(n._heading, atan2(w.x, w.z), 1.0 - exp(-9.0 * dt)); var q := n.global_position + w.limit_length(v * dt); if Nav.at(World.P, q) >= 0: q = n.global_position + w.normalized().rotated(Vector3.UP, 0.9) * v * dt
		q.y = World.surface(q + Vector3.UP * 0.4, 0.9, 3.0); if q.y == INF: q.y = World.ground(q)
		n.global_position = q
	n.rotation.y = n._heading; n.rig.speed = lerpf(n.rig.speed, 0.0 if there else v, 0.2); n.rig.animate(dt); return there
func _face(n: Npc, p: Vector3) -> void: var w := p - n.global_position; n._heading = atan2(w.x, w.z)

# --- your purse ------------------------------------------------------------------------------------------
func rob_you() -> bool:
	var P: Player = main.player; clear(); for i in 2:
		for k in 16:
			var a := P.heading + PI * 0.75 + k * 0.4 + i * 0.3; var q := P.global_position + Vector3(sin(a), 0, cos(a)) * (13.0 + i * 1.5); q.y = World.ground(q + Vector3.UP) + 0.03; if Nav.at(World.P, q) >= 0 or absf(q.y - P.global_position.y) > 2.0 or not Nav.clear(World.P, q, (P.global_position - q).normalized(), 11.0): continue
			armed_man(q); break
	if men.is_empty(): return false
	kind = "purse"; _step = "come"; _t = 0.0; stats.purse += 1; return true
func _purse(dt: float) -> void:
	_t += dt; var P: Player = main.player; men = men.filter(func(n): return is_instance_valid(n) and not n.dead); if men.is_empty(): _done("The street is quiet again."); return
	match _step:
		"come":
			if P.vehicle and _t > 2.0: _off(); return
			if men.any(func(n): return n.state != "puppet"): _angry(); return
			var near := true; for i in men.size():
				var n: Npc = men[i]; var side := Vector3(cos(P.heading), 0, -sin(P.heading)) * (0.9 if i else -0.9); var to := P.global_position + (n.global_position - P.global_position).normalized() * 2.4 + side; if not _go(n, to, 2.4 if _t < 9.0 else 4.4, dt) and n.global_position.distance_to(P.global_position) > 3.4: near = false
			if near and _t > 1.0:
				_step = "ask"; _t = 0.0; for n in men: _face(n, P.global_position); n.rig.hold("pistol"); n.rig.act = "aim"
				var want := clampi(int(GameState.coins * 0.25), 100, 4000); men[0].bark("Your money. Slowly.", 4.0); Sfx.play("lock", -2, 1.4)
				main.life.ask("Two men, one gun each", "\"Your money. No shouting, no heroes.\"", [["Give them ₹%d" % mini(want, GameState.coins), _give.bind(want)], ["I have nothing. Look yourself", _none], ["Not today", _angry], ["Run", func(): main.life.close(); _angry()]])
		"ask":
			for n in men: if is_instance_valid(n) and n.state == "puppet": _face(n, P.global_position); n.rotation.y = n._heading; n.rig.speed = 0.0; n.rig.animate(dt)
			if men.any(func(n): return n.state != "puppet"): main.life.close(); _angry(); return
			if not main.life.asking() and _t > 1.0: _angry()
		"off":
			for n in men.duplicate(): if n.state != "puppet": _angry(); return
			for n in men: _go(n, n.global_position + (n.global_position - _from).normalized() * 6.0, 5.2, dt)
			if _t > 14.0 or men.all(func(n): return n.global_position.distance_to(P.global_position) > 60.0): clear()
		"fight":
			var up := men.filter(func(n): return n.state in ["fight", "chase"] and n.global_position.distance_to(P.global_position) < 60.0); if _t > 3.0 and up.is_empty(): stats.stopped += 1; GameState.count("robbers"); Deeds.add(3); _done("They are gone. Your purse is still yours.")
			elif GameState.health < 14.0 or _t > 90.0: _off()
func _give(n: int) -> void: main.life.close(); n = mini(n, GameState.coins); GameState.coins -= n; take = n; GameState.more["mugged"] = {"n": n, "day": GameState.day}; Sfx.play("coin", -8, 0.7); GameState.toast.emit("₹%d less" % n, "You are whole, that is what counts. The police write a report."); _off()
func _none() -> void:
	main.life.close(); if GameState.coins < 60 or _r.randf() < 0.4: men[0].bark("Not even bus money. Here, take twenty.", 3.5); GameState.coins += 20; _off()
	else: men[0].bark("And what is this in the back pocket?", 3.0); _give(int(GameState.coins * 0.35))
func _off() -> void: _step = "off"; _t = 0.0; _from = main.player.global_position; for n in men: if is_instance_valid(n) and not n.dead: n._leave(); n.state = "puppet"; n.rig.act = ""; n.rig.hold("")
func _angry() -> void:
	main.life.close(); kind = "purse"; _step = "fight"; _t = 0.0; var P: Player = main.player; for n in men: if is_instance_valid(n) and not n.dead and n.state in ["puppet", "act"]: n.state = "act"; n.rig.act = ""; n._start("fight", P, P.global_position); n._t = 40.0; n.set_meta("drawn", true)
	main.traffic.event("fight", P.global_position, men[0] if men.size() > 0 else null)
func _done(w: String) -> void: clear(); if w != "": GameState.toast.emit("Over", w)

# --- the bank --------------------------------------------------------------------------------------------
func rob_bank() -> bool:
	var P: Player = main.player; var f := {}; for t in ["bank", "atm"]: if f.is_empty(): f = main.life.nearest(t, P.global_position)
	if f.is_empty(): return false
	var door := Life.front(f, 1.4); var d := door.distance_to(P.global_position); if d > 150.0 or d < 14.0: return false
	clear(); for i in 3: var q := door + Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * 0.8; q.y = World.ground(q + Vector3.UP) + 0.03; armed_man(q); men[-1].rig.hold("bag"); men[-1].set_meta("bagged", true)
	var e := World.P.nearest(door, 8, 3); var far := door + (door - P.global_position).normalized() * 130.0; if e[0] >= 0: var w: PackedVector3Array = World.P.route(door, World.clamp_pos(far)); if w.size() > 1: far = w[w.size() - 1]
	kind = "bank"; _step = "run"; _t = 0.0; _from = door; _run = far; take = 0; stats.bank += 1; Sfx.at("ring", door, 8); main.traffic.event("shot", door, men[0]); main.missions.objective.emit("The bell of the bank! Stop them, or stay out of it", Life.title(f)); GameState.toast.emit("Bank robbery", "Three men with bags run from %s." % Life.title(f)); main.force.send("police", door); return true
func _bank(dt: float) -> void:
	_t += dt; var P: Player = main.player; if int(_t / 2.4) != int((_t - dt) / 2.4) and _t < 30.0: Sfx.at("ring", _from, 6)
	for n in men.duplicate():
		if not is_instance_valid(n): men.erase(n); continue
		var down: bool = n.dead or n.state in ["down", "hurt"]; if down and n.has_meta("bagged"): n.remove_meta("bagged"); take += 6000; stats.stopped += 1; Sfx.at("coin", n.global_position, 2); GameState.toast.emit("A bag falls", "It is full of notes of the bank.")
		if n.state == "puppet":
			_go(n, _run, 4.7, dt); var d: float = n.global_position.distance_to(P.global_position)
			if d < 7.0 and _t > 1.0: n.bark(["Out of the way!", "Do you want a hole in your shirt?"][_r.randi() % 2], 2.0); n.state = "act"; n._start("fight", P, P.global_position); n._t = 20.0; n.set_meta("drawn", true)
	var free := men.filter(func(n): return n.state in ["puppet", "fight", "chase"] and n.global_position.distance_to(P.global_position) < 170.0)
	if free.is_empty() or _t > 80.0:
		var got := take; kind = ""; clear(); main.missions.begin(); if got > 0: main.life.ask("The bags", "₹%s of the bank lie before you. The first siren is two streets away." % Store.money(got), [["Give it to the officers", _honest.bind(got)], ["Take it and go", _keep.bind(got)]])
		else: GameState.toast.emit("They got away", "Tomorrow it is in the newspaper.")
func _honest(n: int) -> void: main.life.close(); var r := int(n * 0.25); GameState.coins += r; Deeds.add(8); Sfx.play("complete", -4); GameState.count("bank_saved"); GameState.toast.emit("The manager shakes your hand", "Reward: ₹%s. And a calendar of the bank." % Store.money(r))
func _keep(n: int) -> void: main.life.close(); GameState.coins += n; main.traffic.crime("robbery", main.player, main.player.global_position); GameState.toast.emit("₹%s" % Store.money(n), "Now you are the one they look for.")

# --- in a shop -------------------------------------------------------------------------------------------
func _inside(dt: float) -> void:
	var R: Interior = main.life.room; var key := "%s%d" % [str(R.f.get("t", "")), R.get_instance_id()]
	if _in != key:
		_in = key; _mask = null; _step = ""; _t = 0.0; var shop: bool = R.spots.any(func(s): return s[1] == "shop"); take = 0
		if auto and shop and GameState.day >= int(book().shop) + 3 and _calm() and (Settings.persist or main.street_life.auto) and _r.randf() < 0.10: _step = "soon"
	if _step == "soon": _t += dt; if _t > 7.0 and not main.life.asking() and not main.store.on: masked()
	if not is_instance_valid(_mask): return
	_t += dt; var P: Player = main.player
	if _step == "in" and _mask.go == Vector3.INF: _step = "stand"; _t = 0.0; _mask.act = "aim"; _mask.rig.hold("pistol"); _speak(HANDS[_r.randi() % 3]); Sfx.play("lock", -2, 1.3); for w in R.staff: if is_instance_valid(w) and w != _mask: w.act = "surrender"
	if _step == "stand" and _t > 1.6 and not main.life.asking():
		if take == 0: take = 1; main.life.ask("A man with a mask", "He looks at the till, then at you.", [["Hands up, stand still", func(): main.life.close(); P._emote = "surrender"; _leave_shop(true)], ["Give him your purse, so that he goes", func(): main.life.close(); var n := mini(300, GameState.coins); GameState.coins -= n; GameState.toast.emit("₹%d" % n, "He nods. Almost polite."); _leave_shop(false)], ["Jump at him", _jump]])
		elif _t > 12.0: _leave_shop(true)
	if _step == "out" and (_mask.go == Vector3.INF or _t > 6.0): _mask.queue_free(); _mask = null; _step = "after"; for w in R.staff: if is_instance_valid(w) and w.act == "surrender": w.act = ""
func masked() -> bool:
	var R: Interior = main.life.room; if R == null: return false
	book().shop = GameState.day; stats.shop += 1; var at: Vector3 = R.enter * Vector3(1, 0, 1); _mask = Cast.person(R, main, "man_tee", R.to_global(at), 0.0, "", "mask%d" % GameState.day, {"top": Color(0.06, 0.06, 0.07), "bottom": Color(0.10, 0.10, 0.12)}); _mask.rig.wear_mask() if _mask.rig.has_method("wear_mask") else null
	_mask.player = null; _mask.pace = 2.2; var to := at + Vector3(0.7, 0, -1.6); var S: Vector3 = Interior.SIZE[R.kind]; to.z = clampf(to.z, -S.z / 2 + 1.0, S.z / 2 - 1.0); _mask.go = to; _mask.yaw = PI; _step = "in"; _t = 0.0; take = 0; Sfx.play("door", 0, 0.7); return true
func _speak(w: String) -> void: _bub = Bubble.on(_mask, 1.95) if _bub == null or not is_instance_valid(_bub) else _bub; _bub.put(w, 3.4); Voice.say(w, 77, false, 0.9)
func _leave_shop(robbed: bool) -> void:
	if not is_instance_valid(_mask): return
	var R: Interior = main.life.room; _mask.act = ""; _mask.go = R.enter * Vector3(1, 0, 1) + Vector3(0, 0, 0.4); _mask.pace = 4.6; _step = "out"; _t = 0.0; get_tree().create_timer(2.0, false).timeout.connect(func(): if main.player._emote == "surrender": main.player._emote = "")
	if robbed: GameState.toast.emit("He takes the till and runs", "The owner calls the police with shaking hands. Everybody is alive.")
func _jump() -> void:
	main.life.close(); var P: Player = main.player; P.heading = atan2(_mask.global_position.x - P.global_position.x, _mask.global_position.z - P.global_position.z); P.rig.punch(); _mask.rig.flinch(); Sfx.play("hit", 0); var strong: float = 0.45 + 0.35 * clampf(GameState.energy, 0, 1) + (0.2 if main.arms.drawn() else 0.0)
	if _r.randf() < strong: stats.stopped += 1; GameState.count("robbers"); Deeds.add(6); _mask.rig.hold(""); _speak("Okay! Okay! It is a toy, it is only a toy!"); GameState.coins += 500; GameState.toast.emit("The gun slides under the shelf", "The owner presses ₹500 into your hand. In this shop you are family now.")
	else: main.arms.flash(_mask.global_position + Vector3.UP * 1.3); Sfx.play("shot", 0); P.damage(28.0); _speak("I said: nobody moves!")
	_leave_shop(false)

# --- your own hand in the till ---------------------------------------------------------------------------
func can_rob() -> bool: return main.life.room != null and main.arms.drawn() and main.arms.id in Arms.GUNS
func ask_till() -> void: main.life.ask("The owner", "The hands go up. \"Take it... please, I have two daughters.\"", [["Empty the till", till], ["Put the gun away", func(): main.life.close(); main.arms.take(""); GameState.toast.emit("You leave it", "The owner breathes again.")]])
func till() -> void:
	main.life.close(); var f: Dictionary = main.life.room.f; var k := "%s%d%d" % [World.P.id, int(f.p[0]), int(f.p[2])]; var B: Dictionary = book().till
	if int(B.get(k, -9)) > GameState.day - 3: GameState.toast.emit("The till is empty", "Somebody was here before you. It was you."); return
	var done: Array = GameState.more.get("tills", [GameState.day, 0]); if int(done[0]) != GameState.day: done = [GameState.day, 0]
	B[k] = GameState.day; done[1] = int(done[1]) + 1; GameState.more["tills"] = done; var n := int(TILL.get(f.t, 1600) * _r.randf_range(0.6, 1.2) / float(done[1])); for w in main.life.room.staff: if is_instance_valid(w): w.act = "surrender"
	GameState.coins += n; stats.till += 1; GameState.count("till"); Sfx.play("coin", -4); Deeds.add(-5); main.traffic.law.add("rob", true); GameState.toast.emit("₹%s from the till" % Store.money(n), "The bell rings already. Out!"); Sfx.play("ring", -2)
