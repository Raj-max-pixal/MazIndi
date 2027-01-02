class_name Saga extends Node
## Story mode: chapters that are played one after another, film scenes and played parts in turn. It has a saved game of its own
## (<save>.story), so the free world of the player is never touched. The chapters themselves are in saga_one.gd and its neighbours.
## A step is a table:  k: scene / go / do    town    in: a room ("home", "flat", ...) or out: a place in the street    put: [place, yaw]    hour
##   scene: callable that gives {o, who, beats, hide}
##   go: say (what to do), to (callable: the place), r, press (words at the place: E), limit (seconds) and late (callable)
##   do: f, and then on at once
const LIST := [["1a", "Chapter 1, part 1", "The memories we left behind"], ["1b", "Chapter 1, part 2", "Seven hundred and forty rupees"], ["2a", "Chapter 2, part 1", "A stranger in the mirror"], ["2b", "Chapter 2, part 2", "Behind the friendly faces"], ["3a", "Chapter 3, part 1", "Easy money"], ["3b", "Chapter 3, part 2", "The tour"], ["4a", "Chapter 4", "The photograph"], ["5a", "Chapter 5", "The watch"], ["6a", "Chapter 6", "The night at Besant Nagar"], ["7a", "Chapter 7", "Home"], ["8a", "Chapter 8", "South"], ["9a", "Chapter 9", "Inspector Rushan"]]
const READY := ["1a", "1b", "2a", "2b", "3a", "3b", "4a", "5a", "6a", "7a", "8a", "9a"]
var main: Node
var on := false
var at := -1
var L: Array = []
var places := {}                    # rooms of the story in this town: name -> facility
var spots := {}                     # marks in the streets: name -> Vector3
var target := Vector3.INF
var near := false                   # the key E belongs to the story now
var left := 0.0
var acting := ""                    # the player plays somebody else for a while
var extra: Array[Node] = []         # people and things a played part has put up
static var bare := false            # at home nobody wears shoes
var _base := ""
var _for := ""
var _wait := 0.0
func _ready() -> void: process_mode = Node.PROCESS_MODE_PAUSABLE

# --- the book of the story -------------------------------------------------------------------------------------------
static func fresh() -> Dictionary: return {"ch": "1a", "step": 0, "open": ["1a"], "trust": {"Yalini": 0.4, "Surya": 0.3, "Arjun": 0.3}, "honest": 0.5, "flags": {}, "notes": []}
func book() -> Dictionary:
	var b: Dictionary = GameState.more.get_or_add("saga", fresh())
	if b.trust.has("Yaal" + "ni"): b.trust["Yalini"] = b.trust["Yaal" + "ni"]; b.trust.erase("Yaal" + "ni")      # her name was spelled differently in 0.23.0
	return b
func flag(k: String, v = true) -> void: book().flags[k] = v
func has(k: String) -> bool: return bool(book().flags.get(k, false))
func said(k: String, v: String) -> bool: return str(book().flags.get(k, "")) == v
func trust(n: String, d := 0.0) -> float: var t: Dictionary = book().trust; t[n] = clampf(float(t.get(n, 0.3)) + d, 0.0, 1.0); return t[n]
func honest_() -> float: return float(book().honest)
func honest(d: float) -> void: book().honest = clampf(float(book().honest) + d, 0.0, 1.0)
func note(t: String, money := 0) -> void:
	(book().notes as Array).append([book().ch, t, money]); if money != 0: GameState.coins = maxi(0, GameState.coins + money); Sfx.play("coin", -10)
static func path() -> String: return GameState.PATH if GameState.PATH.ends_with(".story") else GameState.PATH + ".story"
static func peek() -> Dictionary: var d: Dictionary = Saves._read(path()); return d.get("more", {}).get("saga", {}) if not d.is_empty() else {}
static func name_of(ch: String) -> Array:
	for q in LIST: if q[0] == ch: return q
	return ["", "", ""]

# --- begin, go on, leave --------------------------------------------------------------------------------------------
func play(ch := "") -> void:      # "": go on where you were
	if not on: _base = GameState.PATH; GameState.PATH = path(); on = true
	at = -1; L = []; _for = ""; _wait = 0.6; var b := {}; if GameState.load_game(): b = book()
	if b.is_empty() or ch != "":
		GameState.reset(); if b.is_empty(): b = fresh()
		if ch != "": b.ch = ch; b.step = 0; b.notes = (b.notes as Array).filter(func(q): return String(q[0]) < ch)
		b.step = int(b.step); GameState.more["saga"] = b; GameState.coins = {"1a": 300, "1b": 740, "2a": 210, "2b": 1260, "3a": 640, "3b": 900, "4a": 2150, "5a": 1900, "6a": 1840, "7a": 540, "8a": 380, "9a": 120}.get(b.ch, 300); GameState.outfit = 0; GameState.place = town_of(b.ch); GameState.playtime = 2.0
	else: b.step = int(b.step); GameState.position = Vector3.ZERO
	main.menu.close(); main._load_then(main._play)
static func town_of(ch: String) -> String: return "bengaluru" if ch == "1a" else "chennai"
## Back in the menu: the free world has its own file again.
func leave() -> void:
	if not on: return
	_drop(); on = false; if is_instance_valid(car): car.queue_free()
	on = false; bare = false; GameState.PATH = _base; L = []; at = -1; near = false; target = Vector3.INF; main.way = PackedVector3Array(); main.missions._beam.scale = Vector3.ONE; grown(); FilmScene.me = "You"; acting = ""; Goods.dress(main.player)
func steps() -> Array:
	match str(book().ch):
		"1a": return SagaOne.steps(self)
		"1b": return SagaTwo.steps(self)
		"2a": return SagaThree.steps(self)
		"2b": return SagaFour.steps(self)
		"3a": return SagaFive.steps(self)
		"3b": return SagaTour.steps(self)
		"4a": return SagaSix.steps(self)
		"5a": return SagaSeven.steps(self)
		"6a": return SagaEight.steps(self)
		"7a": return SagaNine.steps(self)
		"8a": return SagaTen.steps(self)
		"9a": return SagaEnd.steps(self)
	return []

# --- places ---------------------------------------------------------------------------------------------------------
func _find() -> void:
	if _for == World.P.id + str(book().ch): return
	_for = World.P.id + str(book().ch); places = {}; spots = {}; var H: Array = main.life.homes(); if H.is_empty(): return
	var h: Dictionary = H[0]; var best := {}; var bd := INF      # the home with the best neighbour: her gate has to be in sight
	for k in H:
		var q := _neighbour(k); if q.is_empty(): continue
		var s: float = q.d + (0.0 if k.get("rk", "") == "home" else 25.0); if s < bd: bd = s; h = k; best = q
	h = h.duplicate(); h["rk"] = "home"
	places["home"] = h; if not best.is_empty(): spots["her"] = Life.front(best, 2.2); spots["her_door"] = Life.front(best, 0.7)
	else: spots["her"] = World.P.roadside(Life.front(h) + Vector3(30, 0, 8), 1.0, 0.8); spots["her_door"] = spots.her
	var at_home: bool = book().ch == "1a" or World.P.id == "bengaluru"
	if not at_home: _chennai(H, h)
	if at_home: GameState.home = {"place": World.P.id, "x": h.p[0], "z": h.p[2], "rent": 0, "owned": true, "due": 9999}
## The places of the Chennai chapters. Her flat and his room lie in one house; the others are houses nearby and real shops.
func _chennai(H: Array, h: Dictionary) -> void:
	h["rk"] = "flat"; h["story"] = true; places["her"] = h; places.erase("home"); var m := h.duplicate(); m["rk"] = "small"; places["mine"] = m; var near_ := Vector2(h.p[0], h.p[2]); var rest := H.filter(func(q): return Vector2(q.p[0], q.p[2]).distance_to(near_) > 60.0); rest.sort_custom(func(a, b): return Vector2(a.p[0], a.p[2]).distance_to(near_) < Vector2(b.p[0], b.p[2]).distance_to(near_))
	var k := 0
	for n in [["boys", "home", "home"], ["ruin", "ruin", "ruin"], ["mani", "office", ""], ["office", "office", ""], ["coast", "home", "small"]]:
		var q: Dictionary = (rest[mini(k, rest.size() - 1)] as Dictionary).duplicate(); q["t"] = n[1] if n[1] != "ruin" else "home"; q["story"] = true; q.erase("rk"); if n[2] != "": q["rk"] = n[2]
		if k == 2: q.t = "office"; q["n"] = "Mani Transport"
		places[n[0]] = q; k += 1
	for n in [["food", "food"], ["workshop", "workshop"], ["police", "police"], ["hospital", "hospital"], ["shop1", "grocery"], ["shop2", "office"], ["shop3", "clothes"]]:
		var f: Dictionary = main.life.nearest(n[1], Life.front(h)); if f.is_empty(): f = (rest[mini(k, rest.size() - 1)] as Dictionary).duplicate(); f.erase("rk"); f["t"] = n[1]; k += 1
		f = f.duplicate(); f["story"] = true; places[n[0]] = f
func door(n: String) -> Vector3: return Life.front(places[n], 2.2)
## The next building with a wall to the street that a door can be in.
func _neighbour(h: Dictionary) -> Dictionary:
	var P := World.P; var c := Vector2(h.p[0], h.p[2]); var out := {}; var bd := 85.0
	for q in P.bi.size() / 6:
		var o := P.bi[q * 6]; var n := P.bi[q * 6 + 1]; if n < 4 or P.bi[q * 6 + 3] != 0 or P.bv[o].distance_to(c) > 120.0: continue
		var mid := Vector2.ZERO; for i in n: mid += P.bv[o + i] / n
		var e := P.nearest(Vector3(mid.x, 0, mid.y), 30, 1); if e[0] < 0: continue
		var rd: Vector3 = P.along(e[0], e[1])[0]; var g := Vector2(rd.x, rd.z)
		for i in n:
			var a := P.bv[o + i]; var b := P.bv[o + (i + 1) % n]; if a.distance_to(b) < 2.6: continue
			var m := (a + b) / 2; var nn := (b - a).orthogonal().normalized(); if nn.dot(m - mid) < 0: nn = -nn
			var d := m.distance_to(c); if d < 15.0 or d > bd or nn.dot((g - m).normalized()) < 0.5 or m.distance_to(g) > 22.0 or main.life.door_taken(m): continue
			bd = d; out = {"p": [m.x, World.ground(Vector3(m.x, 0, m.y)), m.y], "yaw": atan2(nn.x, nn.y), "d": d}
	return out
func inside(n: String) -> bool:
	if main.life.room == null: return false
	if n == "": return true
	var f: Dictionary = places.get(n, {}); var g: Dictionary = main.life.room.f; return not f.is_empty() and str(f.get("rk", "")) == str(g.get("rk", "")) and Vector2(f.p[0] - g.p[0], f.p[2] - g.p[2]).length() < 0.5
func room(v: Vector3) -> Vector3: return main.life.room.position + v
## The middle of the room as the ground of a picture.
func floor_() -> Transform3D: return Transform3D(Basis(), main.life.room.position)
func flat() -> float: return main.life.room.position.y + 0.02

# --- step by step ---------------------------------------------------------------------------------------------------
func now() -> Dictionary: return L[at] if at >= 0 and at < L.size() else {}
func _process(dt: float) -> void:
	near = false
	if not on or main.state != main.PLAY or TalkScene.on: return
	if _wait > 0.0: _wait -= dt; return
	FilmScene.me = "Rushan" if acting == "" else acting; if L.is_empty(): L = steps()
	if at != int(book().step): _begin()
	else: _tick(dt)
func _begin() -> void:
	var n := int(book().step); if n >= L.size(): _finish(); return
	var q: Dictionary = L[n]; var town: String = q.get("town", town_of(book().ch))
	if World.P == null or World.P.id != town: GameState.more.erase("where"); _wait = 0.8; main.travel(town); return
	_drop(); _find(); at = n; left = float(q.get("limit", 0.0)); target = Vector3.INF; main.way = PackedVector3Array(); GameState.hunger = minf(GameState.hunger, 0.35); GameState.energy = maxf(GameState.energy, 0.7); GameState.health = maxf(GameState.health, 80.0); var P: Player = main.player; if P.vehicle and not q.get("ride", false): P.leave_vehicle()
	if q.has("skip_if") and has(q.skip_if): done(); return
	_clothes(n)
	if q.has("hour"): GameState.hour = q.hour; main.sky.update()
	if q.has("in") and not inside(q.in): main.life.go_in(places[q.in])
	if q.has("out") and main.life.room: main.life.go_out(q.out.call())
	elif q.has("out") and q.get("there", true) and P.global_position.distance_to(q.out.call()) > 60.0: P.teleport(q.out.call(), 0.0)
	if q.has("put"): var w: Array = q.put.call(); P.teleport(w[0], w[1])
	_wait = 0.15 if not q.has("out") else 0.4; if q.has("ready"): q.ready.call()
	match q.k:
		"do": q.f.call(); done()
		"scene": _scene.call_deferred(q)
		"go": goal(q.say)
		"drive": _ride_begin(q)
## What he wears: the last word about it in the chapter counts.
func _clothes(n: int) -> void:
	var o := 13; for i in n + 1: o = int(L[i].get("wear", o))
	var q: Dictionary = L[n]; var b: bool = q.get("in", "") in ["home", "flat"] or q.get("room", "") in ["home", "flat"] and q.has("in"); GameState.more.erase("legs"); GameState.worn.erase("back")
	var cut := "shaven" if book().ch in ["7a", "8a"] else ""; for i in n + 1: cut = L[i].get("cut", cut)      # he gave his hair in chapter 6
	if o != GameState.outfit or b != bare or cut != String(GameState.more.get("cut", "")): GameState.outfit = o; bare = b; GameState.more["cut"] = cut; Goods.dress(main.player)
func _scene(q: Dictionary) -> void:
	if q.has("out"): while main.world.focus == main.player and not main.world.ready_at(main.player.global_position): await get_tree().process_frame
	if not on or TalkScene.on: return
	var s: Dictionary = q.scene.call()
	if not s.who.has("You"): s.who["You"] = you(Vector3(0, 0, 3.7)); (s.beats[0] as Dictionary)["hide"] = ["You"]      # a scene without the hero
	FilmScene.show_(main, s.o, s.who, s.beats, done, s.get("hide", []))
func done() -> void:
	if not on: return
	book().step = at + 1 if at >= 0 else int(book().step) + 1; _album(); near = false; target = Vector3.INF; main.missions._beam.hide(); main.way = PackedVector3Array()
	if main.life.room == null or main.life.room.f.t == "home": main.save()
## The album: pictures made by the author of the game. Each row: title, name of the files, from where to where in the story they come, and what Rushan wrote below them.
const ALBUM := [
	["When we were small", "kid", 0.25, 1.0, ["Who loses carries the tyre", "My boat sank first. She says it was hers", "She cheats at marbles", "Higher! Higher! Not so high!", "One ice for two", "She held the kite, I held the thread"]],
	["Yalini and I", "album", 1.0, 5.0, ["On the roof, talking until the sun was gone", "The pinwheel at the beach", "We danced, badly", "She says I eat like a thief", "She cleaned the wound and said nothing", "The day it rained on everything", "Her scarf in the wind", "Cleaning day", "A film we did not watch", "Her first day as a director", "Jasmine, twenty rupees", "The boat"]],
	["The boys", "fun", 2.5, 4.0, ["Three teas, one bill, nobody pays", "Surya plays barefoot and wins", "Fifty kilometres for one photograph", "Carrom is war", "First day, first show", "The night nobody wanted to go home"]],
	["For the uniform", "dream", 3.0, 4.4, ["Five in the morning. Arjun ran in a shirt", "They brought tea and stayed until two", "He stood in front of us", "Reading between two engines", "The written test. Passed!", "What do you want to be? Say it loud"]],
	["What I did not want to see", "hard", 4.0, 7.0, ["My number was not on the list", "He said he was at a wedding", "One more round", "The envelope", "The day I asked him", "Until the lamp was hot"]],
	["The tour", "trip", 5.0, 5.4, ["The map was upside down", "Arjun sings. Nobody stops him", "Who asks, pays", "Two people at a bus stop", "I did not say no", "You hear the water first", "Nobody looked, so it is good", "All four. One corner is burnt"]],
	["At our house", "home", 5.35, 5.68, ["First the lamp, then the hugging", "She says I am thin", "In Chennai they fry with water", "Without teeth", "Badly, but with feeling", "Nobody touches his food", "Uncle, smile", "Arjun asked for a copy"]],
	["At her house", "fam", 5.68, 5.88, ["Three boys who have not slept", "Not before the second cup", "It was a lion", "No broken legs", "A film ends, kanna", "Everybody stopped eating", "He has seen everything", "I took this one"]],
	["One night", "party", 5.85, 5.95, ["Lights from a wedding", "Hands up, Chennai", "Too fast, without looking back", "Ten rupees on the brother", "I do not dance", "I danced"]],
	["The way back", "back", 5.9, 6.0, ["Next time as a policeman", "Arjun looked at the mirror", "Wake me up", "I did not move my shoulder", "This week was real"]]]
## How far the story has come: 1.5 is the middle of the second part.
static func far_() -> float: return float(GameState.more.get("saga", {}).get("far", 0.0))
static func album(k: int, p := -1.0) -> int: var q: Array = ALBUM[k]; return clampi(ceili(((p if p >= 0.0 else far_()) - q[2]) / (q[3] - q[2]) * q[4].size()), 0, q[4].size())
func _album() -> void:
	var b := book(); var i := 0; for q in LIST: if q[0] == b.ch: i = LIST.find(q)
	var was := far_(); var p := i + float(b.step) / maxi(1, L.size()); if p <= was: return
	b.far = p
	for k in ALBUM.size(): var n := album(k); if n > album(k, was): GameState.toast.emit("A new picture in the album", ALBUM[k][4][n - 1])
var aim := ""                    # the goal as it stands on the screen, also in the notebook
func goal(t: String) -> void: aim = t; main.missions.objective.emit(t, name_of(book().ch)[2])
## The mission beam and the way on the map show the place.
func _tick(dt: float) -> void:
	var q := now(); if q.is_empty(): return
	if q.k == "drive": _ride(q, dt); return
	if q.k != "go": return
	if q.has("tick"): q.tick.call(dt)
	if at != int(book().step) or TalkScene.on: return
	var P: Player = main.player; var R: Interior = main.life.room; var want: String = q.get("room", ""); var to: Vector3; var real := true
	if want != "" and not inside(want):
		if R: to = _exit(); real = false
		else: to = Life.front(places[want]); real = false
	elif want == "" and R and not q.get("any", false): to = _exit(); real = false
	else: to = q.to.call()
	var b: MeshInstance3D = main.missions._beam; var g := Vector2(to.x - P.global_position.x, to.z - P.global_position.z).length(); var inn := to.y > 900.0
	if to.distance_to(target) > 1.0 or not b.visible: target = to; main.missions.marker = Vector3.INF if inn else to; main.way = World.P.route(P.global_position, to) if not inn and g > 25.0 and R == null else PackedVector3Array()
	b.visible = not q.get("quiet", false); b.scale = Vector3(0.3, 0.07, 0.3) if inn else Vector3.ONE; b.global_position = to + Vector3.UP * (13.0 * b.scale.y)
	if left > 0.0:
		left -= dt; goal("%s    %d:%02d" % [q.say, int(left) / 60, int(left) % 60])
		if left <= 0.0 and q.has("late"): q.late.call()
		if left <= 0.0: done(); return
	if absf(to.y - P.global_position.y) > 4.0: return
	if not real:
		if want != "" and R == null and g < 2.0: near = true; main.hud.set_prompt("Go in"); if GameInput.just("interact"): main.life.go_in(places[want])
		return
	if g > float(q.get("r", 1.5 if inn else 2.6)): return
	if P.vehicle and not q.get("ride", false): return
	if q.has("press"):
		near = true; main.hud.set_prompt(q.press); if not GameInput.just("interact"): return
		main.hud.set_prompt(""); Sfx.play("click", -10)
	if q.has("end"): q.end.call()
	done()
func _exit() -> Vector3:
	for s in main.life.room.spots: if s[1] == "exit": return room(s[0])
	return main.player.global_position
func _drop() -> void:
	for n in extra: if is_instance_valid(n): n.queue_free()
	extra.clear()
func _finish() -> void:
	var b := book(); var i := 0; for k in LIST.size(): if LIST[k][0] == b.ch: i = k
	if i + 1 < LIST.size() and LIST[i + 1][0] in READY:
		b.ch = LIST[i + 1][0]; b.step = 0; if not b.ch in b.open: b.open.append(b.ch)
		at = -1; L = []; _for = ""; main.save(); return
	b.step = maxi(0, L.size()); main.save(); GameState.toast.emit("The end", "Play it again from any chapter: there are three endings."); at = -2; _wait = 4.0; get_tree().create_timer(3.5).timeout.connect(func(): if on and main.state == main.PLAY: main.to_menu())

# --- driving --------------------------------------------------------------------------------------------------------
var car: Vehicle = null
var _sat := false
var _say := 0
var _say_t := 0.0
var _trail: PackedVector3Array = []
var _hunter: Vehicle = null
var _hs := 0.0
var _close := 0.0
var _went := 0.0
func _ride_begin(q: Dictionary) -> void:
	_sat = false; _say = 0; _say_t = 2.0; _trail = PackedVector3Array(); _close = 0.0; _went = 0.0
	if not is_instance_valid(car) or car.kind != q.kind or car.global_position.distance_to(main.player.global_position) > 60.0: car = main.life.bring(q.kind); if car and q.has("tint"): car.repaint(q.tint)
	goal(q.say)
## Get in, whoever belongs to it gets in too, talk on the way, stop at the place.
func _ride(q: Dictionary, dt: float) -> void:
	var P: Player = main.player; if not is_instance_valid(car): _ride_begin(q); return
	var b: MeshInstance3D = main.missions._beam; b.scale = Vector3.ONE
	if P.vehicle != car:
		target = car.global_position; main.missions.marker = target; b.global_position = target + Vector3.UP * 13; b.visible = true; goal("Get in" if not _sat else "Back into the " + str(q.kind)); return
	if not _sat:
		_sat = true; for n in q.get("who", []): var c := cast(n); var r := CharacterRig.make(c.look, c.tint); Seats.put(car, r); extra.append(r)
		target = Vector3.INF; goal(q.say)
	var to: Vector3 = q.to.call() if q.has("to") else Vector3.INF
	if to != Vector3.INF and to.distance_to(target) > 1.0: target = to; main.missions.marker = to; main.way = World.P.route(car.global_position, to)
	b.visible = to != Vector3.INF; if to != Vector3.INF: b.global_position = to + Vector3.UP * 13
	var L: Array = q.get("lines", []); _say_t -= dt
	if _say_t < 0.0 and (absf(car.speed) > 1.5 or _say > 0):
		if _say < L.size(): var l: Array = L[_say]; _say += 1; _say_t = 2.2 + String(l[1]).length() * 0.06; main.hud.set_dialogue("Rushan" if l[0] == "You" else l[0], l[1]); Voice.say(l[1], int(cast(l[0]).get("voice", 7)) if l[0] != "You" else 7, l[0] != "You" and String(cast(l[0]).look).begins_with("woman"), 1.0, true)
		else: main.hud.set_dialogue("", ""); _say_t = 9999.0
	if q.get("chase", false): if _chase(q, dt): _ride_end(); return
	if to != Vector3.INF and Vector2(to.x - car.global_position.x, to.z - car.global_position.z).length() < float(q.get("r", 13.0)) and absf(car.speed) < 1.5: _ride_end()
	elif left > 0.0:
		left -= dt; goal("%s    %d:%02d" % [q.say, int(left) / 60, int(left) % 60]); if left <= 0.0: if q.has("late"): q.late.call(); _ride_end()
func _ride_end() -> void:
	main.hud.set_dialogue("", ""); if is_instance_valid(_hunter): _hunter.queue_free(); _hunter = null
	if now().has("end"): now().end.call()
	for v in extra: if is_instance_valid(v): v.queue_free()
	extra.clear(); main.player.leave_vehicle(); done()
## A bike that follows on your own trail. Standing still lets it come near; distance shakes it off.
func _chase(q: Dictionary, dt: float) -> bool:
	var p := car.global_position; if _trail.is_empty() or _trail[-1].distance_to(p) > 1.0: if not _trail.is_empty(): _went += _trail[-1].distance_to(p)
	if _trail.is_empty() or _trail[-1].distance_to(p) > 1.0: _trail.append(p)
	if _went < 25.0: return false
	if not is_instance_valid(_hunter):
		_hunter = Vehicle.make("bike", Transform3D(Basis(), _trail[0]), Color(0.05, 0.05, 0.06)); main.add_child(_hunter); _hunter.set_physics_process(false); _hunter.set_process(false); _hunter.collision_layer = 0; var r := CharacterRig.make("man_shirt", {"skin": Color(0.4, 0.28, 0.2), "top": Color(0.05, 0.05, 0.06), "bottom": Color(0.08, 0.08, 0.10)}); Seats.put(_hunter, r); Seats.helmet(r, true); extra.append(_hunter); _hs = 0.0; Sfx.play("horn_beep", -4, 0.8)
	var gap := float(_trail.size() - 1) - _hs; var v := clampf(absf(car.speed) * 0.93 + (gap - 14.0) * 0.12, 4.0, 19.0); _hs = minf(_hs + v * dt, _trail.size() - 2.0); var i := clampi(int(_hs), 0, _trail.size() - 2); var a := _trail[i].lerp(_trail[i + 1], _hs - i); var d := _trail[i + 1] - _trail[i]
	_hunter.global_position = _hunter.global_position.lerp(a, 1.0 - exp(-10.0 * dt)); if d.length() > 0.1: _hunter.rotation.y = lerp_angle(_hunter.rotation.y, atan2(d.x, d.z), 1.0 - exp(-6.0 * dt))
	gap = _hunter.global_position.distance_to(p); _close = _close + dt if gap < 6.5 else maxf(0.0, _close - dt); goal("%s    %d m   %s" % [q.say, maxi(0, int(float(q.get("far", 520.0)) - _went)), "RIGHT BEHIND YOU" if gap < 11.0 else ""])
	if _close > 4.0: GameState.toast.emit("Too slow", "They pulled you over. Try again: do not stop."); Sfx.play("fail", -4); _hunter.queue_free(); _hunter = null; extra.clear(); _sat = false; _went = 0.0; _trail = PackedVector3Array(); _close = 0.0; _say = 0
	return _went > float(q.get("far", 520.0))

# --- steps in the dark ----------------------------------------------------------------------------------------------
var torch: SpotLight3D = null
var _dread := 0.0
var _phase := 0
func light(on_: bool, e := 2.6) -> void:
	if is_instance_valid(torch): torch.queue_free()
	torch = null; if not on_: return
	torch = SpotLight3D.new(); torch.light_energy = e; torch.spot_range = 15.0; torch.spot_angle = 26.0; torch.spot_attenuation = 0.9; torch.light_color = Color(1.0, 0.93, 0.80); torch.shadow_enabled = true; main.culture.add_child(torch); extra.append(torch)
func beam(dt: float) -> void:      # the torch looks where the player looks; its battery is weak
	if not is_instance_valid(torch): return
	var P: Player = main.player; var y: float = P.cam.yaw + PI; var f := Vector3(sin(y), sin(P.cam.pitch) * 0.6, cos(y)).normalized(); var o := P.global_position + Vector3.UP * 1.35 + Vector3(f.z, 0, -f.x) * -0.18; torch.global_position = o; torch.global_basis = torch.global_basis.slerp(Basis.looking_at(f, Vector3.UP), 1.0 - exp(-12.0 * dt)).orthonormalized(); torch.visible = randf() > 0.012
func dread_begin() -> void: _dread = 1.4; _phase = 0
## Run while it is quiet, stand still while they walk. Who moves is heard.
func dread(dt: float) -> void:
	beam(dt); _dread -= dt; var P: Player = main.player; var v := Vector2(P.velocity.x, P.velocity.z).length()
	match _phase:
		0: goal("Out! Now!"); if _dread < 0.0: _phase = 1; _dread = 1.1; Sfx.play("step1", 2, 0.6)
		1: goal("STEPS. STAND STILL."); if _dread < 0.0: _phase = 2; _dread = 2.6
		2:
			goal("Do not move. Do not breathe."); if fmod(_dread, 0.55) < dt: Sfx.play("step%d" % (randi() % 3), 0, 0.55)
			if v > 0.5: Sfx.play("hit", 0, 0.5); main.life._blink(); GameState.toast.emit("They heard you", "\"You came back.\""); P.teleport(now().put.call()[0], now().put.call()[1]); dread_begin(); return
			if _dread < 0.0: _phase = 0; _dread = 1.7

# --- tools for the chapters -----------------------------------------------------------------------------------------
## The player as a child, and grown up again.
func child(size := 0.68) -> void: Kin.small(main.player.rig, size)
func grown() -> void:
	var r: CharacterRig = main.player.rig; if r.scale.x > 0.99: return
	r.scale = Vector3.ONE; var b := r.skel.find_bone("head"); if b >= 0: r.skel.set_bone_pose_scale(b, Vector3.ONE)
## Somebody who stands there while you play.
func stand(n: String, p: Vector3, yaw: float, size := 1.0) -> CharacterRig:
	var c := cast(n); var r := CharacterRig.make(c.look, c.tint); main.culture.add_child(r); r.global_position = p; if p.y < 900.0: r.global_position.y = World.ground(p) + 0.03
	r.rotation.y = yaw; if size < 1.0: Kin.small(r, size)
	r.animate(0.1); extra.append(r); return r
## How the people of the story look. The pictures of the author replace these one by one.
static var _cast := {}
static func cast(n: String) -> Dictionary:
	if _cast.has(n): return _cast[n]
	var q := {}
	match n:
		"Yalini": q = {"look": "woman_tee", "tint": {"skin": Color(0.72, 0.50, 0.36), "guest": {"id": "woman1", "top": Color(0.66, 0.13, 0.21)}}, "voice": 21}
		"Arjun": q = {"look": "man_shirt", "tint": {"skin": Color(0.55, 0.37, 0.25), "guest": {"id": "coat", "skin": People.TONES[4], "top": Color(0.62, 0.13, 0.19), "shirt": Color(0.10, 0.10, 0.11), "bottom": Color(0.36, 0.35, 0.35)}}, "voice": 34}
		"Surya":
			var l := People.who("man_shirt", 903, 21, {"plain": true}); l["h"] = "short04"; l["m"] = "moustache"; l["c"] = Color(0.035, 0.03, 0.03); l["t"] = 8; l["p"] = "m1"; l["g"] = 0
			var w := People._wear("man_shirt", 903, l, {"plain": true}); w["top"] = Color(0.10, 0.14, 0.24); w["accent"] = Color(0.12, 0.17, 0.28); w["bottom"] = Color(0.15, 0.14, 0.14)
			q = {"look": "man_shirt", "tint": w, "voice": 58}
		"Karthik": q = {"look": "man_tee", "tint": {"skin": Color(0.60, 0.41, 0.29), "guest": {"id": "college"}}, "voice": 71}
		"Vicky": q = {"look": "man_tee", "tint": {"skin": Color(0.60, 0.41, 0.29), "guest": {"id": "ivan"}}, "voice": 12}
		"Amma": q = {"look": "woman_sari", "tint": People.wear("woman_sari", 335, 46, {"plain": true}), "voice": 5}
		"Appa": q = {"look": "man_shirt", "tint": People.wear("man_shirt", 507, 52), "voice": 88}
		"Nila": q = {"look": "woman_salwar", "tint": People.wear("woman_salwar", 307, 20), "voice": 41}
		"Mani": q = {"look": "man_lungi", "tint": People.wear("man_lungi", 535, 55), "voice": 93}
		"Bala": q = {"look": "man_shirt", "tint": {"skin": Color(0.42, 0.28, 0.19), "guest": {"id": "citizen"}}, "voice": 62}
		"Raghu": q = {"look": "man_formal", "tint": People.wear("man_formal", 541, 45), "voice": 77}
		"Devraj": q = {"look": "man_formal", "tint": People.wear("man_formal", 548, 50), "voice": 19}
		"Imran": q = {"look": "man_kurta", "tint": People.wear("man_kurta", 712, 42), "voice": 53}
		"Paati": q = {"look": "woman_elder", "tint": People.wear("woman_elder", 342, 68), "voice": 9}
		"Divya": q = {"look": "woman_sari", "tint": People.wear("woman_sari", 361, 27), "voice": 27}
		"The lady at the desk": q = {"look": "woman_sari", "tint": People.wear("woman_sari", 377, 44), "voice": 15}
		"Meenakshi": q = {"look": "woman_tee", "tint": People.wear("woman_tee", 391, 38, {"plain": true}).merged({"top": Color(0.62, 0.50, 0.30), "bottom": Color(0.56, 0.45, 0.27)}, true), "voice": 33}
		"Naveen": q = {"look": "man_tee", "tint": People.wear("man_tee", 655, 27), "voice": 66}
		"Sathya": q = {"look": "man_tee", "tint": People.wear("man_tee", 688, 20), "voice": 49}
		"The lady with the clothes": q = {"look": "woman_sari", "tint": People.wear("woman_sari", 402, 41), "voice": 29}
		"Umma": q = {"look": "woman_salwar", "tint": People.wear("woman_salwar", 455, 50), "voice": 17}
		"Vaappa": q = {"look": "man_kurta", "tint": People.wear("man_kurta", 466, 58), "voice": 84}
		"Faizal": q = {"look": "man_kurta", "tint": People.wear("man_kurta", 477, 29), "voice": 37}
		"Boy": q = {"look": "man_tee", "tint": People.wear("man_tee", 611, 10, {"kid": true}), "voice": 30, "scale": 0.62}
		"Girl": q = {"look": "woman_salwar", "tint": People.wear("woman_salwar", 622, 9, {"kid": true}), "voice": 47, "scale": 0.62}
		_: q = {"look": "man_shirt", "tint": People.wear("man_shirt", absi(hash(n)) % 9999, 35), "voice": absi(hash(n)) % 97}
	_cast[n] = q; return q
## One of them in a scene: where, looking where, and more.
func who(n: String, p: Vector3, yaw := 0.0, more := {}) -> Dictionary:
	var q := cast(n).duplicate(); q["at"] = p; q["yaw"] = yaw; if main.life.room: q["flat"] = flat()
	q.merge(more, true); return q
func you(p: Vector3, yaw := 0.0, more := {}) -> Dictionary:
	var q := {"at": p, "yaw": yaw}; if main.life.room: q["flat"] = flat()
	q.merge(more, true); return q
