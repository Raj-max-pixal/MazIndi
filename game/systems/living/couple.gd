class_name Couple
## What two people do together, told as small filmed scenes: a hug, a present, cleaning the house, an evening out. Grown-ups, dressed, tender.
const HUG := [["I was waiting for that all day.", "So was I."], ["You smell of petrol and rain.", "And you of cardamom."], ["One more minute.", "Take ten."], ["What happened?", "Nothing. Only this."], ["People are looking.", "Let them learn."]]
static func name_() -> String: return str(Kin.mate().get("n", ""))
## Where the partner stands now, and how they look: [position, rig, what is hidden meanwhile]. Empty: not here.
static func there(m: Node) -> Array:
	var n := name_(); if n == "": return []
	if m.life.room: for q in m.kin._here: if q[1] == n and is_instance_valid(q[0]): return [q[0].global_position, q[0].rig, [q[0]]]
	var b: Buddy = m.buddy; if b.along and is_instance_valid(b.rig) and is_instance_valid(b.body) and b.riding == null and not m.life.room: return [b.body.global_position, b.rig, [b.body]]
	return []
static func far_() -> void: GameState.toast.emit(name_() if name_() != "" else "Nobody yet", "They are not here. Phone, Family: Come with me." if name_() != "" else "Phone, Family: meet somebody.")
## The place before you where both have room, as the middle of the picture.
static func _base(m: Node) -> Transform3D:
	var P: Player = m.player; return Transform3D(Basis(Vector3.UP, P.heading), P.global_position)
static func _start(m: Node, w: Array) -> Dictionary:
	var O := _base(m); var v: Vector3 = O.affine_inverse() * (w[0] as Vector3); v.y = 0.0
	if v.length() < 0.8 or v.length() > 2.4:
		v = Vector3(0, 0, 1.3); for k in 8:
			var a := k * TAU / 8 * (1 if k % 2 else -1); var q := Vector3(sin(a), 0, cos(a)) * 1.3; if m.film.clear_(O * (Vector3.UP * 0.9), O * (q * 1.3 + Vector3.UP * 0.9)): v = q; break
	var y := atan2(-v.x, -v.z); var c := {"rig": w[1], "at": v, "yaw": y}; if O.origin.y > 2000.0: c["flat"] = O.origin.y
	return {"You": {"at": Vector3.ZERO, "yaw": atan2(v.x, v.z)}.merged({"flat": O.origin.y} if O.origin.y > 2000.0 else {}), name_(): c}
static func _bond(before: float) -> Dictionary: return {"bond": [name_(), before, Kin.love(name_())], "t": "", "T": 2.6}
static func hug(m: Node) -> void:
	var w := there(m); if w.is_empty(): far_(); return
	var n := name_(); var was := Kin.love(n); if Buddy._day("hug%d" % (int(GameState.hour) / 4)): Kin.warm(n, 0.03)
	GameState.energy = minf(1.0, GameState.energy + 0.05); GameState.count("hug"); var L: Array = HUG[(GameState.day + int(GameState.hour)) % HUG.size()]
	FilmScene.show_(m, _base(m), _start(m, w), [{"see": {"You": n, n: "You"}, "wide": true, "T": 0.9, "music": ["radio_ta4", 0.26]}, {"hug": ["You", n], "T": 2.6}, [n, L[0]], ["You", L[1]], _bond(was).merged({"T": 3.2}), {"part": true, "T": 1.0, "dark": 1.0}], Callable(), w[2])
## A present out of your bag.
static func give(m: Node) -> void:
	m.life.close(); if there(m).is_empty(): far_(); return
	var g: Array = GameState.bag.keys().filter(func(id): return Goods.info(id).get("slot", "") in ["gift", "read"] and Goods.count(id) > 0); if g.is_empty(): GameState.toast.emit("Nothing to give", "Flower and gift shops have something. Jasmine costs ₹30."); return
	m.life._list("A present for " + name_(), "What do you give?", g.map(func(id): return [Goods.info(id).n, _given.bind(m, id)]))
static func _given(m: Node, id: String) -> void:
	var w := there(m); if w.is_empty(): return
	var n := name_(); var was := Kin.love(n); var q := Goods.info(id); Goods.take(id); Kin.warm(n, float(q.get("love", 0.15)) * 0.35); GameState.count("present"); var fl: bool = id in ["jasmine", "roses", "marigold", "lotus", "mixed"]; var thing := "flowers" if fl else "gift"
	FilmScene.show_(m, _base(m), _start(m, w), [{"see": {"You": n, n: "You"}, "pose": {"You": "arms_back"}, "near": n, "T": 1.2, "music": ["radio_ta7", 0.24]}, [n, "What are you hiding behind your back?"], {"w": "You", "t": "Close your eyes. Now open them.", "act": "haul", "hold": {"You": thing}}, {"hold": {"You": "", n: thing}, "pose": {n: "hands" if fl else "haul"}, "near": n, "snd": ["coin", -12, 1.4], "T": 1.0}, {"w": n, "t": "Jasmine! Tie it into my hair." if id == "jasmine" else ("For me? From you? I have to sit down." if fl else "%s! How did you know?" % str(q.n).get_slice(",", 0)), "act": "laugh"}, _bond(was), {"hug": ["You", n], "hold": {n: ""}, "T": 3.4}, {"part": true, "T": 0.8, "dark": 1.0}], Callable(), w[2])
## Saturday morning: one sweeps, one wipes, the radio is too loud.
static func clean(m: Node) -> void:
	var w := there(m); var R: Interior = m.life.room; if w.is_empty() or R == null: GameState.toast.emit("At home", "Do it at home, when %s is there." % name_()); return
	var n := name_(); var was := Kin.love(n); var O := Transform3D(Basis(), R.position); var P: Vector3 = m.player.global_position - R.position; var free := []; for i in 60:      # four places in the room with air around them
		var s: Vector3 = Interior.SIZE[R.kind]; var q := Vector3(randf_range(-s.x / 2 + 1.0, s.x / 2 - 1.0), P.y, randf_range(-s.z / 2 + 1.0, s.z / 2 - 1.0)); var ok := not free.any(func(f): return f.distance_to(q) < 1.6)
		for k in 6: if ok and not m.film.clear_(O * (q + Vector3.UP * 0.6), O * (q + Vector3(sin(k), 0, cos(k)) * 0.75 + Vector3.UP * 0.6)): ok = false
		if ok: free.append(q)
		if free.size() == 4: break
	while free.size() < 4: free.append(P + Vector3(0.9 * free.size(), 0, 0))
	var fy: float = m.player.global_position.y; var C := {"You": {"at": free[0], "yaw": 0.4, "flat": fy, "hold": "broom", "act": "sweep"}, n: {"rig": w[1], "at": free[1], "yaw": 2.0, "flat": fy, "act": "wipe"}}
	var end := func() -> void: Living.book().floor = 1.0; if Buddy._day("clean"): Kin.warm(n, 0.06)
	end.call(); GameState.count("clean_two")
	FilmScene.show_(m, O, C, [{"card": "Saturday, half past nine", "T": 1.8, "music": ["radio_ta", 0.34]}, {"wide": true, "T": 3.0}, {"w": n, "t": "You sweep like a policeman. Corners too!"}, {"w": "You", "t": "The corners have rights. They were here first."}, {"card": "The kitchen", "sub": "an hour later", "T": 1.4}, {"put": {"You": [free[2], 1.0], n: [free[3], 3.6]}, "hold": {"You": ""}, "pose": {"You": "wipe", n: "sweep"}, "wide": true, "T": 2.6}, {"w": n, "t": "This song! Leave the cloth. Dance!", "act": "dance"}, {"pose": {"You": "dance", n: "dance"}, "wide": true, "T": 4.0}, {"pose": {"You": "", n: ""}, "hug": ["You", n], "T": 3.2}, _bond(was), {"part": true, "T": 0.8, "dark": 1.0}],
		func(): m.life.skip(1.5); GameState.toast.emit("The house shines", "The floor is clean. So is the mood."), w[2])
## One evening, told like a film: the walk, the flowers, the cinema, the last light.
static func evening(m: Node) -> void:
	if m.life.room: GameState.toast.emit("Go to the street first", "An evening out begins at the door."); return
	if not m.buddy.along and not m.buddy.come(): return
	var w := there(m); if w.is_empty() or m.player.vehicle: GameState.toast.emit("On foot", "Get down first. This evening is for walking."); return
	if not m.life.pay(600, "An evening out"): return
	var n := name_(); var was := Kin.love(n); Kin.mate()["film"] = GameState.day; Kin.warm(n, 0.10); GameState.count("evening"); var O := FilmScene.open_spot(m, m.player.global_position); var C := {"You": {"at": Vector3(-0.35, 0, 0)}, n: {"rig": w[1], "at": Vector3(0.35, 0, 0)}}
	FilmScene.show_(m, O, C, [{"card": "One evening", "sub": World.P.head.name, "T": 2.2, "hour": 1.9, "music": ["radio_ta4", 0.42]},
		{"go": {"You": Vector3(-0.35, 0, 9), n: Vector3(0.35, 0, 9)}, "pace": 1.05, "cam": [Vector3(0.6, 1.5, 6.5), Vector3(0, 1.25, 2.5), 40, Vector3(1.0, 1.5, 12.5)], "T": 5.0}, {"w": n, "t": "Do you remember where we met?", "wait": false}, {"w": "You", "t": "You asked me for the time. You had a watch."},
		{"see": {"You": n, n: "You"}, "hold": {"You": "flowers"}, "pose": {"You": "haul"}, "near": n, "T": 1.2}, {"w": n, "t": "Jasmine! Tie it into my hair.", "act": "laugh"}, {"hold": {"You": "", n: "flowers"}, "pose": {"You": ""}, "near": n, "T": 1.6},
		{"card": "The second show", "sub": "row G, one popcorn, two straws", "T": 2.2}, {"put": {"You": [Vector3(-0.32, 0, 2), 0.0], n: [Vector3(0.32, 0, 2), 0.0]}, "hold": {n: ""}, "hour": 2.35, "sit": {"You": 0.0}, "pose": {"You": "eat", n: "laugh"}, "cam": [Vector3(0.2, 1.5, 4.4), Vector3(0, 1.45, 2), 34, Vector3(-0.3, 1.5, 4.0)], "T": 3.4}, {"w": n, "t": "You cried at the end. I saw it."}, {"w": "You", "t": "It was the popcorn. Too much salt."},
		{"card": "Going home slowly", "T": 1.6}, {"put": {"You": [Vector3(-0.5, 0, 0), 1.57], n: [Vector3(0.5, 0, 0), -1.57]}, "pose": {"You": "", n: ""}, "see": {"You": n, n: "You"}, "near": n, "T": 1.6}, {"w": n, "t": "If every evening were like this, I would forget to be angry."}, {"hug": ["You", n], "T": 4.4}, _bond(was).merged({"T": 3.4}), {"card": "", "dark": 1.0, "part": true, "T": 1.4}],
		func(): GameState.hour = 22.0; m.sky.update(); GameState.toast.emit(n, "\"Good night. Do not say anything now.\""), w[2])
