class_name BikeTaxi extends Node3D
## "Where are you?" Whoever loves you can be called in two ways: they come to you on the back seat of a bike taxi, or they wait
## somewhere and you have to be there in time. The taxi drives the real streets, keeps left, waits behind others and stops beside you.
const TOP := 11.5
const SCOLD := ["Which street is this? My map shows a river.", "Helmet was too big. I looked like a mushroom.", "He knows a shortcut. It was not a shortcut.", "He told me about his sister's wedding the whole way."]
var main: Node
var bike: Node3D
var _pax: CharacterRig
var _man: CharacterRig
var _way := PackedVector3Array()
var _i := 0
var _at := 0.0
var _len := 0.0
var v := 0.0
var _out := false                     # has set down the passenger and drives away
var _stuck := 0.0
var wait := {}                        # you pick them up: {p, t, full, n, said}
var _wn: Interior.Person
var _mark := Label3D.new()
func _ready() -> void:
	_mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED; _mark.font = Style.font(true, 800); _mark.font_size = 48; _mark.pixel_size = 0.006; _mark.modulate = Style.MARI; _mark.outline_size = 14; _mark.hide(); add_child(_mark)
func arrive() -> void: _free(); _drop_wait()
func busy() -> bool: return is_instance_valid(bike) and not _out or wait.size() > 0
func name_() -> String: return main.buddy.name_()
func caller() -> Dictionary: var m := Kin.mate(); return {"n": m.n, "r": "You are married" if Kin.wed() else "You are seeing each other", "look": m.look, "c": Color("d0406a"), "id": absi(hash(m.n)) % 90 + 20}
## The call, as in PhoneCalls: what they say, and what you can answer.
func talk() -> Dictionary:
	var bye := func(t: String) -> Dictionary: return main.culture.calls._bye(t)
	if main.buddy.along: return {"say": "I am standing beside you. Put the phone away, you funny person."}
	if busy(): return {"say": "I am on my way! Do not call me every minute."}
	if int(Kin.mate().get("cross", -1)) == GameState.day: return {"say": ["Not today. I am still a little angry.", "Tomorrow, with something sweet in your hand."]}
	if Kin.love(name_()) < 0.30: return {"say": "Let us have a coffee first. I hardly know how you laugh."}
	return {"say": ["Hello you! I was just thinking of you.", "Where are you?"], "opts": [
		["Come to me!", func(): return bye.call("Send me the place. I take a bike taxi." if bring() else "No bike finds its way to you there. Go to a street, then call again.")],
		["I pick you up", func(): return bye.call("%s. %d minutes! Whoever is late gets blocked." % [wait.where, ceili(wait.full / 60.0)] if fetch() else "I am at the other end of the town. Another day.")],
		["I only wanted to hear your voice", _voice]]}

func _voice() -> Dictionary:
	if Buddy._day("voice"): Kin.warm(name_(), 0.02)
	return {"say": "Now you have heard it. Say something too!"}

# --- the taxi --------------------------------------------------------------------------------------------
## Sends one on its way: from a street out of sight to the kerb beside you. False when no street leads here.
func bring() -> bool:
	if main.buddy.along or Kin.mate().is_empty() or main.life.room or main.player.global_position.y > 2000.0: return false
	var P := World.P; var me: Vector3 = main.player.global_position; var n := P.nearest(me, 9, 2); if n[0] < 0 or n[2] > 70.0: return false
	_free(); var best := PackedVector3Array()
	for k in 14:
		var a := k * 2.4; var r := 190.0 + k * 9.0; var s := me + Vector3(cos(a), 0, sin(a)) * r; if absf(s.x) > P.R - 30 or absf(s.z) > P.R - 30: continue
		var w := P.route(s, me); var L := 0.0; for i in range(1, w.size()): L += w[i - 1].distance_to(w[i])
		if w.size() > 1 and L > 110.0 and L < 750.0 and w[0].distance_to(me) > 90.0: best = w; break
	if best.size() < 2: return false
	_set_way(best); var spot: Vector3 = P.along(n[0], n[1])[0]; if _way[-1].distance_to(spot) > 2.0 and _way[-1].distance_to(me) > 9.0: _way.append(spot)
	_len = 0.0; for i in range(1, _way.size()): _len += _way[i - 1].distance_to(_way[i])
	bike = Node3D.new(); add_child(bike); bike.add_child(Vehicle.model("bike", Color(0.96, 0.76, 0.10))); _man = TrafficCar.driver("bike", 77 + GameState.day); bike.add_child(_man); bike.set_meta("seat", true)
	var b := MeshBuilder.new(); b.box("signpaint", Vector3(0, 0.62, -1.04), Vector3(0.30, 0.16, 0.03), Color(0.96, 0.76, 0.10), "fblrt"); var m := MeshInstance3D.new(); m.mesh = b.commit(); bike.add_child(m); var l := Label3D.new(); l.text = "ETHU BIKE"; l.font = Style.font(true, 800); l.font_size = 30; l.pixel_size = 0.0016; l.modulate = Color(0.08, 0.07, 0.06); l.outline_size = 0; l.position = Vector3(0, 0.62, -1.058); l.rotation.y = PI; bike.add_child(l)
	_pax = _figure(); bike.add_child(_pax); _pax.position = Seats.BEHIND.bike; _pax.set_meta("seat", 0); _pax.sit = 1.0; Wardrobe.lid(_pax, "half_y"); v = 0.0; _at = 0.0; _out = false; _place(0.0)
	GameState.toast.emit(name_(), "On the way. Ethu Bike, yellow, about %d seconds." % int(_len / TOP + 8.0)); GameState.count("bike_taxi"); return true
func _figure() -> CharacterRig:
	var look: String = Kin.mate().look; if not Npc.LOOKS.has(look): look = "man_shirt"
	var h := absi(hash(name_())); var tint := {"skin": Npc.SKINS[h % 4]}; for k in Npc.LOOKS[look]: tint[k] = Npc.LOOKS[look][k][h % Npc.LOOKS[look][k].size()]
	return CharacterRig.make(look, tint)
func _set_way(w: PackedVector3Array) -> void: _way = w; _i = 0
func _free() -> void:
	if is_instance_valid(bike): bike.queue_free()
	bike = null; _pax = null; _man = null; v = 0.0; _stuck = 0.0
## The point s metres along the way: [position, direction].
func _point(s: float) -> Array:
	var left := s
	for i in range(1, _way.size()):
		var d := _way[i] - _way[i - 1]; d.y = 0; var L := d.length(); if left <= L or i == _way.size() - 1: return [_way[i - 1] + d * clampf(left / maxf(L, 0.01), 0, 1), d / maxf(L, 0.01)]
		left -= L
	return [_way[0], Vector3.FORWARD]
func _place(dt: float) -> void:
	var a := _point(_at); var ahead := _point(minf(_at + 4.0, _len)); var d: Vector3 = (ahead[0] - a[0]) * Vector3(1, 0, 1); d = d.normalized() if d.length() > 0.2 else a[1]; var p: Vector3 = a[0] - d.cross(Vector3.UP) * 1.5      # keeps left
	var yaw := atan2(d.x, d.z); var was := bike.rotation.y; bike.rotation.y = lerp_angle(was, yaw, 1.0 if dt == 0.0 else 1.0 - exp(-6.0 * dt)); var y := World.ground(p); var f := World.ground(p + d * 0.7); var r := World.ground(p - d * 0.7)
	if dt == 0.0: bike.global_position = Vector3(p.x, y, p.z)
	else: var q := bike.global_position.lerp(Vector3(p.x, y, p.z), 1.0 - exp(-9.0 * dt)); bike.global_position = Vector3(q.x, maxf(q.y, World.ground(q)), q.z)
	bike.rotation.x = -atan2(f - r, 1.4); bike.rotation.z = clampf(-wrapf(yaw - was, -PI, PI) * v * 0.10, -0.35, 0.35)
## Nobody is run over: metres of free street ahead, up to 12.
func _clear() -> float:
	var f := bike.global_basis.z; var p := bike.global_position; var best := 12.0; var L: Array = main.vehicles + get_tree().get_nodes_in_group("traffic") + [main.player]
	for q in L: if is_instance_valid(q) and q is Node3D: var d: Vector3 = q.global_position - p; if absf(d.y) < 2.0 and d.length() < 14.0: var z := d.dot(f); var x := absf(d.dot(f.cross(Vector3.UP))); var hz: float = q.size.z / 2 if "size" in q else 0.3; if z > 0.5 and x < 1.15 + (q.size.x / 2 if "size" in q else 0.0) * 0.6: best = minf(best, z - hz - 1.1)
	return best
func _process(dt: float) -> void:
	if main.state != main.PLAY: return
	_tick_wait(dt); if not is_instance_valid(bike): return
	var rest := _len - _at; var free := _clear(); _stuck = _stuck + dt if free < 1.0 and rest > 4.0 else 0.0; if _stuck > 9.0: free = 12.0      # squeezes past, as they do
	var want := minf(TOP, sqrt(maxf(0.0, 2.0 * 3.0 * (rest if not _out else 40.0)))); want = minf(want, maxf(0.0, free - 1.0) * 1.3); v = move_toward(v, want, dt * (3.0 if want > v else 6.5)); _at = minf(_at + v * dt, _len); _place(dt)
	if _man: _man.animate(dt)
	if _pax and not _out: _pax.sit = 1.0; _pax.animate(dt)
	if not _out and (rest < 1.0 or rest < 14.0 and v < 0.3 and _stuck > 3.0): _off()
	elif _out and (_at >= _len - 0.5 or bike.global_position.distance_to(main.player.global_position) > 130.0): _free()
## They get off beside the bike, pay, and walk up to you; the taxi drives on.
func _off() -> void:
	_out = true; var p := bike.global_position - bike.global_basis.z.cross(Vector3.UP) * 0.9; _pax.queue_free(); _pax = null; main.buddy.come(); if main.buddy.along: _stand(p); main.buddy.say(SCOLD[randi() % SCOLD.size()]); Kin.warm(name_(), 0.01)
	var d := bike.global_basis.z; var n := World.P.route(bike.global_position, bike.global_position + d * 240.0); if n.size() < 2: n = PackedVector3Array([bike.global_position, bike.global_position + d * 60.0])
	n[0] = bike.global_position + d.cross(Vector3.UP) * 1.5; _set_way(n); _at = 0.0; _len = 0.0; for i in range(1, n.size()): _len += n[i - 1].distance_to(n[i])
func _stand(p: Vector3) -> void: var b: Node3D = main.buddy.body; if is_instance_valid(b): b.global_position = Vector3(p.x, World.ground(p), p.z)

# --- you pick them up ------------------------------------------------------------------------------------
func fetch() -> bool:
	var me: Vector3 = main.life.out_at if main.life.room else main.player.global_position; var L: Array = []
	for t in ["college", "school", "office", "hospital", "park", "mall", "bus", "food"]: for f in main.life.facilities(t): var d := Vector2(f.p[0] - me.x, f.p[2] - me.z).length(); if d > 220.0 and d < 1300.0: L.append([absf(d - 520.0) - (160.0 if t == "college" else 0.0), f, d])
	L.sort_custom(func(a, b): return a[0] < b[0]); _drop_wait()
	var U: Fair.Site = main.fair.site("campus"); if U: var c: Node = U.get_node("campus"); var d: float = c.gate.distance_to(me); if d > 180.0 and d < 1600.0 and Buddy._day("campus"): L.push_front([0.0, {}, d, c.gate, U.name_])
	for q in L.slice(0, 8):
		var s := Pairs.room_at(Life.front(q[1], 2.6) if q.size() < 4 else q[3]); var nm: String = Life.title(q[1]) if q.size() < 4 else q[4]; if s == Vector3.INF: continue
		var w := World.P.route(me, s); var far := 0.0; for i in range(1, w.size()): far += w[i - 1].distance_to(w[i])
		far = maxf(far, q[2] * 1.2); var full := clampf(far / 7.5 + 50.0, 80.0, 330.0); wait = {"p": s, "t": full, "full": full, "where": "At the gate of %s" % nm, "said": 0}
		_wn = Cast.person(self, main, String(Kin.mate().look), s, 0.0, "scroll", name_(), {}); _mark.text = name_(); _mark.global_position = s + Vector3.UP * 2.15; _mark.show(); main.nav.go(s, "%s, %s" % [name_(), nm]); return true
	return false
func _drop_wait() -> void:
	if is_instance_valid(_wn): _wn.queue_free()
	if wait.size() > 0 and main.nav.on() and main.nav.to.distance_to(wait.p) < 12.0: main.nav.stop()
	_wn = null; wait = {}; _mark.hide()
func _tick_wait(dt: float) -> void:
	if wait.is_empty(): return
	if Kin.mate().is_empty(): _drop_wait(); return
	wait.t -= dt; var me: Vector3 = main.player.global_position; var d := Vector2(me.x - wait.p.x, me.z - wait.p.z).length(); var u: float = wait.t / wait.full; var who := name_()
	if int(wait.said) == 0 and u < 0.55: wait.said = 1; Phone.msg(who, "Where are you?"); GameState.toast.emit(who, "\"Where are you?\"  %d s left" % int(wait.t))
	elif int(wait.said) == 1 and u < 0.22: wait.said = 2; Phone.msg(who, "You said two minutes!!"); GameState.toast.emit(who, "\"You said two minutes!!\"  %d s left" % int(wait.t))
	if is_instance_valid(_wn) and d < 22.0: _wn.act = "wave"
	var car: Vehicle = main.player.vehicle; if d < (9.0 if car else 4.0) and (car == null or absf(car.speed) < 2.5):
		var late: bool = wait.t < 0.0; var p: Vector3 = wait.p; _drop_wait(); main.buddy.come(); _stand(p); Kin.warm(who, -0.02 if late else 0.05); GameState.count("fetched"); main.buddy.say("Late! But you came. Next time I take the bus." if late else ["In time! I did not expect that.", "You drove like a film hero. Slowly now."][randi() % 2]); return
	if wait.t < -45.0: Kin.mate()["cross"] = GameState.day; Kin.warm(who, -0.05); _drop_wait(); Phone.msg(who, "I went home. You are blocked until tomorrow."); GameState.toast.emit(who + " went home", "\"Blocked until tomorrow!\"")
