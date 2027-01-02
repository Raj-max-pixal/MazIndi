class_name Saga extends Node
## Story mode: chapters that are played one after another, film scenes and played parts in turn. It has a saved game of its own
## (<save>.story), so the free world of the player is never touched. The chapters themselves are in saga_one.gd and its neighbours.
## A step is a table:  k: scene / go / do    town    in: a room ("home", "flat", ...) or out: a place in the street    put: [place, yaw]    hour
##   scene: callable that gives {o, who, beats, hide}
##   go: say (what to do), to (callable: the place), r, press (words at the place: E), limit (seconds) and late (callable)
##   do: f, and then on at once
const LIST := [["1a", "Chapter 1, part 1", "The memories we left behind"], ["1b", "Chapter 1, part 2", "Seven hundred and forty rupees"], ["2a", "Chapter 2, part 1", "A stranger in the mirror"], ["2b", "Chapter 2, part 2", "Behind the friendly faces"]]
const READY := ["1a"]
var main: Node
var on := false
var at := -1
var L: Array = []
var places := {}                    # rooms of the story in this town: name -> facility
var spots := {}                     # marks in the streets: name -> Vector3
var target := Vector3.INF
var near := false                   # the key E belongs to the story now
var left := 0.0
var extra: Array[Node] = []         # people and things a played part has put up
static var bare := false            # at home nobody wears shoes
var _base := ""
var _for := ""
var _wait := 0.0
func _ready() -> void: process_mode = Node.PROCESS_MODE_PAUSABLE

# --- the book of the story -------------------------------------------------------------------------------------------
static func fresh() -> Dictionary: return {"ch": "1a", "step": 0, "open": ["1a"], "trust": {"Yaalni": 0.4, "Surya": 0.3, "Arjun": 0.3}, "honest": 0.5, "flags": {}, "notes": []}
func book() -> Dictionary: return GameState.more.get_or_add("saga", fresh())
func flag(k: String, v = true) -> void: book().flags[k] = v
func has(k: String) -> bool: return bool(book().flags.get(k, false))
func said(k: String, v: String) -> bool: return str(book().flags.get(k, "")) == v
func trust(n: String, d := 0.0) -> float: var t: Dictionary = book().trust; t[n] = clampf(float(t.get(n, 0.3)) + d, 0.0, 1.0); return t[n]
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
		b.step = int(b.step); GameState.more["saga"] = b; GameState.coins = {"1a": 300, "1b": 740, "2a": 210, "2b": 1260}.get(b.ch, 300); GameState.outfit = 0; GameState.place = town_of(b.ch); GameState.playtime = 2.0
	else: b.step = int(b.step); GameState.position = Vector3.ZERO
	main.menu.close(); main._load_then(main._play)
static func town_of(ch: String) -> String: return "bengaluru" if ch == "1a" else "chennai"
## Back in the menu: the free world has its own file again.
func leave() -> void:
	if not on: return
	_drop(); on = false; bare = false; GameState.PATH = _base; L = []; at = -1; near = false; target = Vector3.INF; main.way = PackedVector3Array(); main.missions._beam.scale = Vector3.ONE; grown(); FilmScene.me = "You"
func steps() -> Array:
	match str(book().ch):
		"1a": return SagaOne.steps(self)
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
	if book().ch == "1a": GameState.home = {"place": World.P.id, "x": h.p[0], "z": h.p[2], "rent": 0, "owned": true, "due": 9999}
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
	var f: Dictionary = places.get(n, {}); var g: Dictionary = main.life.room.f; return not f.is_empty() and Vector2(f.p[0] - g.p[0], f.p[2] - g.p[2]).length() < 0.5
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
	FilmScene.me = "Rushan"; if L.is_empty(): L = steps()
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
## What he wears: the last word about it in the chapter counts.
func _clothes(n: int) -> void:
	var o := 53; for i in n + 1: o = int(L[i].get("wear", o))
	var q: Dictionary = L[n]; var b: bool = q.get("in", "") in ["home", "flat"] or q.get("room", "") in ["home", "flat"] and q.has("in"); GameState.more.erase("legs"); GameState.worn.erase("back")
	if o != GameState.outfit or b != bare: GameState.outfit = o; bare = b; Goods.dress(main.player)
func _scene(q: Dictionary) -> void:
	if q.has("out"): while main.world.focus == main.player and not main.world.ready_at(main.player.global_position): await get_tree().process_frame
	if not on or TalkScene.on: return
	var s: Dictionary = q.scene.call(); FilmScene.show_(main, s.o, s.who, s.beats, done, s.get("hide", []))
func done() -> void:
	if not on: return
	book().step = at + 1 if at >= 0 else int(book().step) + 1; near = false; target = Vector3.INF; main.missions._beam.hide(); main.way = PackedVector3Array()
	if main.life.room == null or main.life.room.f.t == "home": main.save()
func goal(t: String) -> void: main.missions.objective.emit(t, name_of(book().ch)[2])
## The mission beam and the way on the map show the place.
func _tick(dt: float) -> void:
	var q := now(); if q.is_empty() or q.k != "go": return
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
	b.step = maxi(0, L.size()); main.save(); GameState.toast.emit("To be continued", "The next part comes with the next version. Your choices are kept."); at = -2; _wait = 4.0; get_tree().create_timer(3.5).timeout.connect(func(): if on and main.state == main.PLAY: main.to_menu())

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
		"Yaalni": q = {"look": "woman_tee", "tint": {"skin": Color(0.72, 0.50, 0.36), "guest": {"id": "woman1"}}, "voice": 21}
		"Arjun": q = {"look": "man_tee", "tint": {"skin": Color(0.55, 0.37, 0.25), "guest": {"id": "man1"}}, "voice": 34}
		"Surya": q = {"look": "man_work", "tint": {"skin": Color(0.50, 0.33, 0.22), "guest": {"id": "survivor"}}, "voice": 58}
		"Karthik": q = {"look": "man_tee", "tint": {"skin": Color(0.60, 0.41, 0.29), "guest": {"id": "college"}}, "voice": 71}
		"Vicky": q = {"look": "man_tee", "tint": {"skin": Color(0.60, 0.41, 0.29), "guest": {"id": "ivan"}}, "voice": 12}
		"Amma": q = {"look": "woman_sari", "tint": People.wear("woman_sari", 335, 46, {"plain": true}), "voice": 5}
		"Appa": q = {"look": "man_shirt", "tint": People.wear("man_shirt", 507, 52), "voice": 88}
		"Nila": q = {"look": "woman_salwar", "tint": People.wear("woman_salwar", 307, 20), "voice": 41}
		"Mani": q = {"look": "man_lungi", "tint": People.wear("man_lungi", 535, 55), "voice": 93}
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
