class_name WeddingRow extends Node
## Somebody strikes the bride or the groom, and a whole wedding answers, as it would in life: the music breaks off, the groom and the men of both families
## come down from the chairs, one person telephones the police, the aunts stand around the bride and shout, the rest hold up their phones. Children are taken away.
## Nobody vanishes. Who goes away and comes back later finds the wedding in order again.
const MEN := 5                        # as many come at you, the others stand around
const HERO := ["Nobody touches my wife!", "You came to MY wedding for this?", "Hold my garland."]
const MENF := ["Catch him! Lock the gate!", "In front of four hundred people!", "He hit our girl!", "You will not walk home!", "Uncle, hold my watch!"]
const AUNT := ["Shame on you!", "Animal! Who invited this one?", "My child, my child!", "Call the police! Call everybody!", "He broke the good hour!"]
static var now: WeddingRow
var main: Node
var home: Node3D                      # the tent or the garden
var at := Vector3.ZERO
var own := false                      # the player's own wedding
var left: Array = []                  # [figure, what it did] of everybody who stays a figure
var men: Array = []                   # people who got up
var hidden: Array = []
var stats := {"men": 0, "aunts": 0, "phones": 0, "police": 0}
var _wait: Array = []
var _t := 0.0
var _said := 0.0
var _over := false
static func role(q: Node) -> String:
	if not q is Interior.Person or q.rig == null: return ""
	var c: Color = (q as Interior.Person).rig.tints.get("top", Color.BLACK); return "bride" if c.is_equal_approx(Color(0.70, 0.05, 0.10)) else ("groom" if c.is_equal_approx(Color(0.95, 0.88, 0.70)) else "guest")
static func wedding(main_: Node, q: Node) -> Node3D:
	var p := q.get_parent(); if p == null: return null
	if p == main_.functions.tent and main_.functions.cur.get("k", "") in ["wedding", "mine", "mehendi", "family", "house", "myhouse"]: return p
	return p if p is Fair.Site and p.kind in ["wedding", "garden"] else null
## The figure q was just struck and got up as n.
static func begin(main_: Node, q: Interior.Person, n: Npc) -> void:
	var w := wedding(main_, q); if w == null: return
	if is_instance_valid(now) and now.home == w and not now._over: now.more(q, n); return
	if is_instance_valid(now): now.queue_free()
	var r := WeddingRow.new(); r.main = main_; r.home = w; r.at = q.global_position; r.name = "row"; now = r; main_.add_child(r); r._go(q, n)
func _ready() -> void: process_mode = Node.PROCESS_MODE_PAUSABLE
func _go(q: Interior.Person, n: Npc) -> void:
	var F: Functions = main.functions; own = home == F.tent and F.cur.get("k", "") == "mine"
	if home == F.tent: F.step = "row"; F._snd.stop(); main.hud.set_dialogue("", "")
	for c in home.find_children("*", "AudioStreamPlayer3D", true, false): (c as AudioStreamPlayer3D).stop()
	if main.life.busy.size() > 0: main.life._stop_busy()
	Sfx.at("cheer", at, -4, 0.62); GameState.count("weddingrow"); more(q, n)
	var who := role(q); main.hud.toast("The music stops", {"bride": "You hit the bride. The whole wedding gets up.", "groom": "You hit the groom. His brothers put down their plates."}.get(who, "You hit a guest at a wedding. Everybody saw it."))
	var L: Array = home.get_children().filter(func(c): return c is Interior.Person and c != q and c.is_visible_in_tree() and not c.has_meta("safe")); L.sort_custom(func(a, b): return _first(a) < _first(b))
	for c in L:
		if Struck.grown(c) and not Cast.woman(str(c.rig.get_meta("look", ""))) and str(c.rig.get_meta("look", "")) != "man_elder" and not str(c.who).ends_with("priest") and _wait.size() < (MEN if who != "guest" else 2): _wait.append(c)
		else: _stay(c)
func _first(a: Interior.Person) -> float: return a.global_position.distance_to(at) - (50.0 if role(a) == "groom" else 0.0)
func more(q: Interior.Person, n: Npc) -> void:
	hidden.append(q); var who := role(q); n.set_meta("row", true)
	if who == "bride" or Cast.woman(n.brain.look): n._start("cower", main.player, main.player.global_position); n._t = 30.0; n.bark("Amma!" if who == "bride" else "Aiyo!", 3.0)
	else: n._start("fight", main.player, main.player.global_position); n._t = 50.0; men.append(n)
## Women go to the bride and shout, the old ones weep into the phone, the others film.
func _stay(c: Interior.Person) -> void:
	if not Struck.grown(c): left.append([c, c.act, c.sit, c.position]); c.sit = 0.0; c.go = c.position + (c.position - home.to_local(at)).normalized() * Vector3(9, 0, 9); c.pace = 3.4; return
	left.append([c, c.act, c.sit, c.position]); c.sit = 0.0; c.player = main.player; var woman := Cast.woman(str(c.rig.get_meta("look", ""))); var k := left.size()
	if woman and stats.aunts < 4:      # around the one who was hurt
		stats.aunts += 1; var a: float = stats.aunts * 1.5; var p := home.to_local(at) + Vector3(cos(a) * 1.15, 0, sin(a) * 1.15); p.y = c.position.y if absf(c.position.y - home.to_local(at).y) < 0.25 else home.to_local(at).y; c.go = p; c.pace = 2.4; c.act = "shout"
	elif k % 3 == 0: c.act = "call"; c.rig.hold("phone")
	else: c.act = "film"; c.rig.hold("phone"); stats.phones += 1
func _process(dt: float) -> void:
	_t += dt; _said -= dt; var P: Player = main.player
	if not is_instance_valid(home): queue_free(); return
	if _wait.size() > 0 and _t > 0.9 + 0.35 * stats.men:      # one after the other, not all in one picture
		var c: Interior.Person = _wait.pop_front(); if is_instance_valid(c) and not c.has_meta("safe"):
			var groom := role(c) == "groom"; var n := Struck.awake(main, c)
			if n: hidden.append(c); men.append(n); stats.men += 1; n.brain.brave = 1.0; n.brain.health = maxf(n.brain.health, 130.0 if groom else 90.0); n._start("fight", P, P.global_position); n._t = 50.0; n.bark((HERO if groom else MENF)[randi() % (HERO if groom else MENF).size()], 3.2)
	if _t > 3.0 and stats.police == 0: stats.police = 1; main.traffic.law.add("wedding", true); main.traffic._dispatch(); GameState.toast.emit("Somebody calls the police", "And the gate of the wedding is a small one.")
	if _said <= 0.0 and _t < 45.0 and left.size() > 0:
		_said = 2.6; var q: Interior.Person = left[randi() % left.size()][0]; if is_instance_valid(q) and Struck.grown(q):
			var b: Bubble = q.get_meta("bub") if q.has_meta("bub") else Bubble.on(q, 1.95); q.set_meta("bub", b); b.put(AUNT[randi() % AUNT.size()], 2.6)
	_climb(dt, P)
	var d := P.global_position.distance_to(home.global_position)
	if not _over and _t > 8.0 and (d > 45.0 or GameState.health <= 1.0 or _t > 75.0): _end()
	if _over and d > 75.0: _mend(); queue_free()
## The stage is half a metre high: two of them step up to you, the others stay below.
func _climb(dt: float, P: Player) -> void:
	var up := 0; for n in men:
		if not is_instance_valid(n): continue
		var q: Vector3 = (P.global_position - n.global_position) * Vector3(1, 0, 1); var go: bool = up < 2 and not n.dead and n.state == "fight" and q.length() < 9.0
		if go: up += 1; n.set_meta("climb", 1)
		elif n.has_meta("climb"): n.remove_meta("climb")
		if go and q.length() > 1.3: var h := World.surface(n.global_position + q.normalized() * 0.3 + Vector3.UP * 0.9); if h != INF: n.global_position.y = move_toward(n.global_position.y, h, dt * 4.0)
func _end() -> void:
	_over = true; for n in men: if is_instance_valid(n) and n.state == "fight" and not n.dead: n._start("shout", main.player, at); n.remove_meta("keep")
	var F: Functions = main.functions
	if home == F.tent and F.cur.size() > 0:
		var q := F.cur; Kin.warm(str(q.who), -0.5)
		if own: Kin.warm(Kin.mate().get("n", ""), -0.4); q.day = GameState.day + 2; if Kin.book().has("wedding"): Kin.book().wedding.day = q.day
		if own: Phone.msg("Amma", "What have you DONE? In front of everybody! I spoke to both families for two hours. In two days, one more time. With folded hands, you hear me?")
		else: Functions.book().list.erase(q); q["over"] = true; Phone.msg(str(q.who), "You were a guest in our house. Do not come near my family again.")
	else: Phone.msg("Amma", "The whole town talks about a fight at a wedding. Tell me that was not you.")
func _mend() -> void:      # out of sight: everybody sits where he sat
	var F: Functions = main.functions; if home == F.tent: F.clear(); return
	for c in hidden: if is_instance_valid(c): c.remove_meta("safe"); c.add_to_group("figures"); for k in c.get_children(): if k is Node3D: k.show()
	for q in left: if is_instance_valid(q[0]): q[0].act = q[1]; q[0].sit = q[2]; q[0].go = Vector3.INF; q[0].position = q[3]; q[0].rig.hold("")
	for c in home.find_children("*", "AudioStreamPlayer3D", true, false): (c as AudioStreamPlayer3D).play()
func _exit_tree() -> void: if now == self: now = null
