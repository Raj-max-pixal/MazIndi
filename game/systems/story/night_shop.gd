class_name NightShop extends Node3D
## After dark in a small supermarket: two loud men at the counter do not want to pay, and the cashier is alone.
## Step between them, pay their bill, or call the police. Outside, a jeep with blue light takes down what you saw.
const SHOPS := ["grocery", "supermarket", "bakery", "general"]
const SAY := ["Pay? Do you know who my uncle is?", "Put it on the wall, next to the clock!", "Smile a little, it is only two packets of chips!", "We come here every night, and every night you ask!"]
const TILL := ["Please pay, or I must pay it myself.", "Sir, please. I am alone here until six.", "I will call the owner!"]
var main: Node
var auto := true
var men: Array[Interior.Person] = []
var st := ""                         # in, loud, out
var stats := {"scenes": 0, "stopped": 0, "paid": 0, "called": 0, "hurt": 0}
var _in := 0
var _t := 0.0
var _say := 0.0
var _bubs: Array = []
var _r := RandomNumberGenerator.new()
func arrive() -> void: _clear(); _in = 0
func _clear() -> void:
	for m in men: if is_instance_valid(m): m.queue_free()
	men.clear(); _bubs.clear(); st = ""
func _process(dt: float) -> void:
	if World.P == null or main.state != main.PLAY: return
	var R: Interior = main.life.room
	if R == null: if _in != 0: men.clear(); _bubs.clear(); st = ""; _in = 0
	if R == null: return
	if _in != R.get_instance_id():
		_in = R.get_instance_id(); men.clear(); _bubs.clear(); st = ""
		if auto and Settings.persist and String(R.f.get("t", "")) in SHOPS and DayNight.dark() and GameState.day >= int(GameState.more.get("nightshop", -9)) + 3 and main.crime_wave._step == "" and _r.randf() < 0.35: st = "soon"; _t = 0.0
	if st == "": return
	_t += dt
	if st == "soon":
		if _t > 5.0 and not main.life.asking() and not main.store.on: begin()
	elif st == "in":
		if men.all(func(m): return m.go == Vector3.INF) or _t > 9.0: st = "loud"; _t = 0.0; _say = 0.3; for m in men: m.act = "akimbo" if m == men[0] else "drink"
	elif st == "loud":
		_say -= dt; if _say <= 0.0: _say = 3.4; var b: Bubble = _bubs[int(_t / 3.4) % _bubs.size()]; if is_instance_valid(b): b.put((TILL if b == _bubs[-1] and _bubs.size() > 2 else SAY).pick_random(), 3.0); Voice.say(b.text, 52, b == _bubs[-1] and _bubs.size() > 2, 0.95, false)
		if _t > 4.0 and not main.life.asking() and not main.store.on and not has_meta("asked"):
			set_meta("asked", true); main.life.ask("Trouble at the counter", "Two men have chips and cold drinks under the arm and will not pay. The cashier looks at you.", [["Step between them", between], ["Pay it for them · ₹180", pay], ["Call 100", call_], ["It is not your business", func(): main.life.close(); _off("Tomorrow again!")]])
	elif st == "out": if _t > 7.0 or men.all(func(m): return not is_instance_valid(m) or m.go == Vector3.INF): _clear()
func begin() -> bool:
	var R: Interior = main.life.room; if R == null or st in ["in", "loud", "out"]: return false
	if has_meta("asked"): remove_meta("asked")
	GameState.more["nightshop"] = GameState.day; stats.scenes += 1; st = "in"; _t = 0.0; men.clear(); _bubs.clear(); var door: Vector3 = R.enter * Vector3(1, 0, 1); var S: Vector3 = Interior.SIZE[R.kind]
	var K: Interior.Person = null
	var at := Vector3(0, 0, -S.z / 4); for q in R.spots: if q[1] == "shop": at = q[0] * Vector3(1, 0, 1)      # the place before the counter
	K = null; for w in R.staff: if is_instance_valid(w) and (K == null or w.position.distance_to(at) < K.position.distance_to(at)): K = w
	var to := K.position * Vector3(1, 0, 1) if K else at + (at - door).normalized(); var way := (at - to).normalized(); var side := way.cross(Vector3.UP)
	for i in 2:
		var m := Cast.person(R, main, ["man_shirt", "man_tee"][i], R.to_global(door + side * (i - 0.5) * 0.8), PI, "", ["Loud man", "His friend"][i]); m.player = null; m.pace = 1.7; m.rig.hold(["bag", "bottle"][i]); var q := at + way * 0.25 + side * (i - 0.5) * 1.1; q.x = clampf(q.x, -S.x / 2 + 0.8, S.x / 2 - 0.8); q.z = clampf(q.z, -S.z / 2 + 0.8, S.z / 2 - 0.8); m.go = q; var f := to - q; m.yaw = atan2(f.x, f.z); men.append(m); _bubs.append(Bubble.on(m, 2.05))
	if K: _bubs.append(Bubble.on(K, 2.0))
	Sfx.play("door", 0, 0.8); return true
func between() -> void:
	main.life.close(); if st != "loud": return
	var P: Player = main.player; var m := men[0]; P.heading = atan2(m.global_position.x - P.global_position.x, m.global_position.z - P.global_position.z); var strong := 0.40 + 0.35 * clampf(GameState.energy, 0, 1) + (0.15 if Deeds.respect() >= 20 else 0.0)
	if _r.randf() < strong: stats.stopped += 1; Deeds.add(5); GameState.count("nightshop"); m.rig.flinch(); Sfx.play("hit", -8, 1.1); _off("Okay, okay, we pay! Keep the change."); GameState.toast.emit("They put the money down", "You get a cold drink, and nobody will hear a word about money."); GameState.energy = minf(1.0, GameState.energy + 0.08)
	else: stats.hurt += 1; m.rig.punch(); P.rig.flinch(); Sfx.play("hit", 0); P.damage(14.0); Deeds.add(3); _off("Mind your own shop, hero!"); GameState.toast.emit("A fist on the ear", "But they run. The cashier writes down the number of their scooter.")
	_jeep()
func pay() -> void:
	main.life.close(); if st != "loud" or not main.life.pay(180, "Chips and cold drinks for two strangers"): _off("Nobody has any money here!"); return
	stats.paid += 1; Deeds.add(2); _off("See? That is a gentleman."); GameState.toast.emit("Quiet again", "\"You should not have to do that,\" says the cashier. \"But thank you.\"")
func call_() -> void: main.life.close(); stats.called += 1; Deeds.add(3); main.player.rig.hold("phone"); get_tree().create_timer(2.5, false).timeout.connect(func(): if main.player.rig._held_n == "phone": main.player.rig.hold("")); _off("He is calling the police! Run!"); GameState.toast.emit("100 · Police control room", "A jeep is on its way. They ask you to wait at the door."); _jeep()
func _off(w: String) -> void:
	if men.is_empty(): return
	if _bubs.size() > 0 and is_instance_valid(_bubs[0]): _bubs[0].put(w, 3.5); Voice.say(w, 52, false, 0.95, false)
	var R: Interior = main.life.room; st = "out"; _t = 0.0; for i in men.size(): var m := men[i]; m.act = ""; m.pace = 3.8; m.go = R.enter * Vector3(1, 0, 1) + Vector3(i * 0.3, 0, 0.3)
## The jeep comes to the door of the shop; it waits there with its blue light when you step out.
func _jeep() -> void:
	if main.traffic.law.stars() > 0: return
	var u: Responder = main.force.send("police", Life.front(main.life.room.f, 2.5)); if u: u.job["nightshop"] = true; stats["jeep"] = int(stats.get("jeep", 0)) + 1
