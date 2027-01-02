class_name Doorstep extends Node3D
## What is ordered on the phone really comes. Food: a rider with a hot box on the back comes along the street, gets off, looks for you and hands it over; then you
## sit down and eat, keep it, or give it to somebody. A cab or a bike taxi: comes to the kerb, you get in, it drives you there, and you look out of the window.
const NAMES := ["Karthi", "Selvam", "Imran", "Devi", "Prakash", "Joseph", "Lakshmi", "Bala"]
const SEAT := {"bike": Vector3(0, 0.12, -0.78), "auto": Vector3(0.0, 0.34, -0.62), "car": Vector3(0.36, 0.14, -0.55)}
const LINES := ["Is the air conditioner good, or shall I open the window?", "I know a shortcut. My last guest said so too.", "All day traffic. At night this street is a poem.", "My daughter writes her exam tomorrow. Say a prayer.", "Five stars, please! The other app gave me four for a red light."]
var main: Node
var food := {}                   # {ids, who, look, step, run, man, t, say}
var ride := {}                   # {kind, to, name, fare, who, step, run, t, far}
var bag := ""                    # food in your hand for somebody else
var stats := {"food": 0, "rides": 0, "given": 0}
func arrive() -> void:
	if food.size() > 0: _into_bag("The rider left it with the neighbour of your last street.")
	if ride.size() > 0: _end_ride(false)
	bag = ""
func _me() -> Vector3: return main.life.out_at if main.life.room else main.player.global_position
func _note(a: String, b: String) -> void: GameState.toast.emit(a, b)

# --- food ------------------------------------------------------------------------------------------------------------
## False when no street leads to you: then the old way, by foot messenger, is used.
func order(id: String) -> bool:
	if food.size() > 0 and food.step in ["cook", "way"]: food.ids.append(id); _note("One more thing", "%s packs it too." % food.who); return true
	if food.size() > 0: return false
	var f: Dictionary = main.life.nearest("food", _me()); var w := StreetRun.way_to(_me(), 90.0, 700.0, Life.front(f, 3.0) if not f.is_empty() else Vector3.INF); if w.size() < 2: return false
	var n: String = NAMES[randi() % NAMES.size()]; food = {"ids": [id], "who": n, "look": "woman_tee" if n in ["Devi", "Lakshmi"] else "man_tee", "step": "cook", "t": 6.0, "way": w, "from": Life.title(f) if not f.is_empty() else "the kitchen"}
	Phone.msg("Food", "%s cooks. %s brings it on a red bike." % [food.from, n]); _note("Order taken", "%s brings it. About %d seconds." % [n, int(StreetRun.long(w) / 10.0 + 12.0)]); return true
func _tint() -> Dictionary: return {"skin": Npc.SKINS[absi(hash(food.who)) % 4], "top": Color(0.80, 0.13, 0.10), "bottom": Color(0.13, 0.14, 0.18)}
func _food(dt: float) -> void:
	var me := _me()
	match food.step:
		"cook":
			food.t -= dt; if food.t > 0: return
			var r := StreetRun.make(main, "bike", Color(0.72, 0.10, 0.09)); food["run"] = r; var m := TrafficCar.driver("bike", 31 + GameState.day); r.add_child(m); food["man"] = m; _box(r)
			r.send(food.way); food.step = "way"; food["goal"] = me; food.t = 0.0
		"way":
			var r: StreetRun = food.run; if not is_instance_valid(r): _into_bag("The bike broke down. Somebody else brought it."); return
			food.man.animate(dt); food.t += dt
			if me.distance_to(food.goal) > 30.0 and fmod(food.t, 3.0) < dt: var w := World.P.route(r.global_position, me); if w.size() > 1: w[0] = r.global_position + r.global_basis.z.cross(Vector3.UP) * 1.5; r.send(w, false); food.goal = me
			if food.t > 150.0: _into_bag("You were hard to find. It is in your bag now."); return
			if r.there() and me.distance_to(r.global_position) < 80.0: _get_off()
		"walk":
			var q: Puppet = food.p; food.t += dt; if not is_instance_valid(q): _into_bag("It is in your bag."); return
			if main.life.room:
				var H: House = main.house; if food.t > 1.5 and H.mine() and H.bell.is_empty(): q.hide(); food.step = "bell"; H.ring(food.who, food.look, "food", {}); return
				_walk(q, Life.front(main.life.room.f, 1.3) if main.life.room.f.has("p") else me); return
			var p: Vector3 = main.player.global_position; var d: float = (p - q.global_position).length()
			if d > 110.0: _into_bag("You ran away from your own dinner. %s put it into your bag." % food.who); return
			if d > 1.5: _walk(q, p)
			else: q.go = Vector3.INF; q.act = "offer"; q.yaw = atan2(p.x - q.global_position.x, p.z - q.global_position.z)
			if d < 6.0 and not food.has("say"): food["say"] = true; Voice.say("Your food! Hot, hot!", 31, food.look.begins_with("woman"), 1.0, true); Subtitle(food.who, "Your food! Hot, hot!")
		"bell":
			if not main.life.room or main.house.bell.get("kind", "") != "food": _into_bag("%s hung it on your door." % food.who)
		"back":
			var q: Puppet = food.p; food.t += dt; if not is_instance_valid(q) or not is_instance_valid(food.run): _clear(); return
			var to: Vector3 = food.run.global_position; if q.global_position.distance_to(to) > 1.6 and food.t < 20.0: _walk(q, to); return
			q.queue_free(); food.man.show(); food.run.away(); food = {}
func Subtitle(who: String, t: String) -> void: _note(who, "\"%s\"" % t)
func _box(r: StreetRun) -> void:
	var b := MeshBuilder.new(); b.box("cloth", Vector3(0, 0.98, -0.86), Vector3(0.44, 0.44, 0.42), Color(0.78, 0.12, 0.10), "fblrtd"); b.box("rail", Vector3(0, 1.04, -0.86), Vector3(0.446, 0.03, 0.426), Color(0.9, 0.9, 0.88), "fblr"); var m := MeshInstance3D.new(); m.mesh = b.commit(); r.add_child(m)
	var l := Label3D.new(); l.text = "SOORU"; l.font = Style.font(true, 800); l.font_size = 34; l.pixel_size = 0.0018; l.modulate = Color(0.98, 0.95, 0.86); l.outline_size = 0; l.position = Vector3(0, 0.90, -1.075); l.rotation.y = PI; r.add_child(l)
func _get_off() -> void:
	var r: StreetRun = food.run; r.hold = true; food.man.hide(); var q := Puppet.make(food.look, _tint()); main.add_child(q); q.stand(r.global_position + r.global_basis.z.cross(Vector3.UP) * -0.9, r.rotation.y); q.rig.hold("bag"); Goods._attach(q.rig, "ridebag", Color(0.78, 0.12, 0.10)); Sfx.play("bell", -8)
	food["p"] = q; food.step = "walk"; food.t = 0.0; if not main.life.room: _note("%s is here" % food.who, "Red shirt, hot box on the back. Stand still, they come to you.")
func _walk(q: Puppet, to: Vector3) -> void: q.act = ""; q.pace = 2.2; q.go = to
func _names() -> String: return ", ".join(food.ids.map(func(i): return String(Goods.info(i).n)))
## The food changes hands: here in the street, or at the door of the house.
func take_() -> void:
	var L: Life = main.life; var ids: Array = food.ids.duplicate(); var who: String = food.who; var t := _names(); for i in ids: Goods.give(i)
	stats.food += 1; GameState.count("delivered"); Sfx.play("objective", -6); if is_instance_valid(food.get("p")): food.p.rig.hold(""); food.p.show(); food.step = "back"; food.t = 0.0
	else: food.step = "back"
	L.ask(who, "%s from your kitchen. Anything else?" % t, [["Keep the change · ₹20", func(): _tip(); _what(ids, "\"God bless you, %s!\"" % ("akka" if HeroChoice.woman() else "anna"))], ["Thank you!", func(): _what(ids, "\"Five stars, please!\"")]])
func _tip() -> void: if GameState.coins >= 20: GameState.coins -= 20; Deeds.add(1)
func _what(ids: Array, line: String) -> void:
	var id: String = ids[0]; main.life.ask("Hot food: " + String(Goods.info(id).n), line, [["Sit down and eat it now", eat.bind(id)], ["Give it to somebody who is hungry", _for_other.bind(id)], ["Keep it in my bag", main.life.close]])
func _for_other(id: String) -> void: main.life.close(); bag = id; main.player.rig.hold("bag"); _note("Who looks hungry?", "Go to somebody and press E.")
func eat(id: String) -> void:
	var P: Player = main.player; main.life.close(); P.velocity = Vector3.ZERO
	main.life._do("eat", 6.0, func(): _note("That was good", Goods.use(id, P))); if not main.life.room: main.life.busy["sit"] = 1.0; main.life.busy["cross"] = true
func _into_bag(t: String) -> void:
	for i in food.get("ids", []): Goods.give(i)
	_note("Your food", t); _clear()
func _clear() -> void:
	for k in ["p", "run"]: if food.has(k) and is_instance_valid(food[k]): food[k].queue_free()
	food = {}
func _hungry() -> Npc:
	var best: Npc = null; var bd := 2.3; for n in get_tree().get_nodes_in_group("npc"): if n is Npc and n.visible and n.brain: var d: float = n.global_position.distance_to(main.player.global_position); if d < bd: bd = d; best = n
	return best
const THANKS := ["For me? I have not eaten since morning. Thank you, kanna.", "You are somebody's good child. God bless you.", "Still hot! Nobody did this for me before.", "Half for me, half for my little one. Thank you!"]
func _give(n: Npc) -> void:
	var id := bag; bag = ""; if Goods.count(id) <= 0: return
	Goods.take(id); main.player.rig.hold(""); n.rig.hold("bag"); n.bark(THANKS[randi() % THANKS.size()], 5.0); Deeds.add(3); stats.given += 1; GameState.count("fed_somebody"); Kin.warm(n.brain.full, 0.10); Sfx.play("complete", -8); _note("%s eats tonight" % n.brain.name, "Because of you.")

# --- a ride ----------------------------------------------------------------------------------------------------------
func call_ride(kind: String, to: Vector3, name_: String, fare: int) -> bool:
	if ride.size() > 0 or main.player.vehicle: return false
	var w := StreetRun.way_to(_me(), 80.0, 620.0); if w.size() < 2: return false
	var far := World.P.route(_me(), to); if far.size() < 2: return false
	var r := StreetRun.make(main, kind, {"bike": Color(0.96, 0.76, 0.10), "auto": Color(0.96, 0.78, 0.10), "car": Color(0.93, 0.93, 0.92)}[kind]); var m := TrafficCar.driver(kind, 11 + randi() % 60); r.add_child(m); r.send(w); var n: String = NAMES[randi() % 5]
	ride = {"kind": kind, "to": to, "name": name_, "fare": fare, "who": n, "run": r, "man": m, "step": "come", "t": 0.0, "goal": _me(), "num": "TN %02d %s %04d" % [randi() % 70 + 1, ["AB", "CK", "MZ"].pick_random(), randi() % 9000 + 1000]}
	Phone.msg("Cab", "%s comes: %s, %s. Code 4 2 1 7." % [n, {"bike": "yellow bike", "auto": "yellow auto", "car": "white car"}[kind], ride.num]); _note("%s is on the way" % n, "%s, about %d seconds" % [ride.num, int(r.len / r.top + 6.0)]); return true
func aboard() -> bool: return ride.size() > 0 and ride.step == "ride"
func _ride(dt: float) -> void:
	var r: StreetRun = ride.run; if not is_instance_valid(r): _end_ride(false); return
	ride.man.animate(dt); ride.t += dt; var P: Player = main.player
	match ride.step:
		"come":
			if _me().distance_to(ride.goal) > 30.0 and fmod(ride.t, 3.0) < dt: var w := World.P.route(r.global_position, _me()); if w.size() > 1: w[0] = r.global_position + r.global_basis.z.cross(Vector3.UP) * 1.5; r.send(w, false); ride.goal = _me()
			if r.there(): r.hold = true; ride.step = "wait"; ride.t = 0.0; Sfx.play("horn_car", -8); _note("%s is here" % ride.who, "%s. Go to it and get in." % ride.num)
			elif ride.t > 150.0: _note("Cab", "%s did not find you. Nothing was paid." % ride.who); _end_ride(false)
		"wait":
			if ride.t > 90.0 or _me().distance_to(r.global_position) > 120.0: _note("Cab", "%s waited long enough. Nothing was paid." % ride.who); _end_ride(false)
		"ride":
			if main.life.room or P.vehicle: _end_ride(false); return
			_sit(); P.rig.animate(dt); P.cam.yaw += wrapf(r.rotation.y - float(ride.yaw), -PI, PI); ride.yaw = r.rotation.y; ride.say -= dt
			if ride.say <= 0.0: ride.say = randf_range(13.0, 22.0); var t: String = LINES[randi() % LINES.size()]; _note(ride.who, "\"%s\"" % t); Voice.say(t, 11, false, 1.0, true)
			if ride.get("out", false): r.top = move_toward(r.top, 0.0, dt * 5.0); if r.v < 0.3: _get_out(false); return
			if r.there(): _get_out(true)
func _sit() -> void:
	var r: StreetRun = ride.run; var P: Player = main.player; var x := r.get_global_transform_interpolated() if r.is_inside_tree() else r.global_transform; P.global_position = x * (SEAT[ride.kind] as Vector3); P.heading = r.rotation.y; P.rig.rotation = Vector3(0, r.rotation.y, 0); P.rig.position = Vector3.ZERO; P.rig.sit = 1.0; P.rig.act = ""; P.rig.speed = 0.0
func get_in() -> void:
	if not main.life.pay(ride.fare, "Cab"): return
	var r: StreetRun = ride.run; var P: Player = main.player; var w := World.P.route(r.global_position, ride.to); if w.size() < 2: main.life.cab(ride.to, 0.2, ride.name); _end_ride(false); return
	w[0] = r.global_position + r.global_basis.z.cross(Vector3.UP) * 1.5; P.resting = []; P.velocity = Vector3.ZERO; P.riding = self; ride["layer"] = P.collision_layer; P.collision_layer = 0; P.rig.hold(""); P.set_meta("aboard", r); if ride.kind == "bike": Wardrobe.lid(P.rig, "half_y")
	r.skip = [P]; r.send(w, false); r.top = 15.0; ride["yaw"] = r.rotation.y; ride["say"] = 5.0; ride.step = "ride"; ride.t = 0.0; P.cam.fly(6.2, 2.4); P.cam.pitch = -0.16; P.cam.yaw = r.rotation.y + PI; _sit(); P.cam.snap(); P.reset_physics_interpolation(); Sfx.play("click", -4); stats.rides += 1; GameState.count("cab_rides"); _note(ride.who, "\"Code? 4 2 1 7. Right. %s!\"" % ride.name)
func _get_out(end: bool) -> void:
	var r: StreetRun = ride.run; var P: Player = main.player; var to: Vector3 = r.global_position - r.global_basis.z.cross(Vector3.UP) * (r.size.x / 2 + 0.8); to.y = World.surface(to, 1.5, 2.5) + 0.08; var n: String = ride.name; _free_player(); P.teleport(to, r.rotation.y); P.cam.follow_player(); P.cam.snap(); r.hold = false; r.top = 12.0; r.skip = []; r.away(); ride = {}
	_note("You are here" if end else "You got out", n if end else "The rest of the way is yours."); if end: main.rate.after("ride", "Cab", "The driver")
func _free_player() -> void:
	var P: Player = main.player; if not ride.has("layer"): return
	P.collision_layer = ride.layer; P.riding = null; P.remove_meta("aboard"); P.rig.sit = 0.0; P.rig.position = Vector3.ZERO; if ride.kind == "bike": Goods.dress(P)
func _end_ride(_x: bool) -> void:
	if ride.get("step", "") == "ride": var to: Vector3 = main.player.global_position; _free_player(); if not main.life.room and not main.player.vehicle: to.y = World.ground(to) + 0.1; main.player.teleport(to, main.player.heading); main.player.cam.follow_player()
	if is_instance_valid(ride.get("run")): ride.run.queue_free()
	ride = {}
## Straight to the end, for those in a hurry. The clock goes on.
func hurry() -> void:
	var to: Vector3 = ride.to; var n: String = ride.name; var h: float = ride.run.left() / 24000.0; var r = ride.run; _free_player(); r.queue_free(); ride = {}; main.life.cab(to, h, n)

func _process(dt: float) -> void:
	if main.state != main.PLAY or TalkScene.on != null: return
	if food.size() > 0: _food(dt)
	if ride.size() > 0: _ride(dt)
## The line under the picture. True when E belongs to this.
func tick() -> bool:
	var P: Player = main.player
	if aboard():
		main.hud.set_prompt(""); main.hud.say_prompt("One moment, %s looks for a place" % ride.who if ride.get("out", false) else "%s   %.1f km     [F]  Get out here     [SPACE]  Skip the way" % [ride.name, ride.run.left() / 1000.0])
		if GameInput.just("vehicle") or GameInput.just("interact"): ride["out"] = true
		elif GameInput.just("jump"): hurry()
		return true
	if main.life.asking() or main.life.busy.size() > 0 or P.vehicle or main.life.room: return false
	if food.size() > 0 and food.step == "walk" and is_instance_valid(food.p) and food.p.global_position.distance_to(P.global_position) < 2.4:
		main.hud.set_prompt("Take your food from %s" % food.who); if GameInput.just("interact"): take_()
		return true
	if ride.size() > 0 and ride.step == "wait" and ride.run.global_position.distance_to(P.global_position) < ride.run.size.z / 2 + 1.9:
		main.hud.set_prompt("Get in  ·  %s  ·  ₹%d" % [ride.name, ride.fare]); if GameInput.just("interact"): get_in()
		return true
	if bag != "":
		var n := _hungry(); if n == null: return false
		main.hud.set_prompt("Give the food to %s" % n.brain.name); if GameInput.just("interact"): _give(n)
		return true
	return false
