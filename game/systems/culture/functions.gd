class_name Functions extends Node3D
## The functions of a street: weddings (yours too), the evening of the mehendi, a house warming, a family feast. Somebody brings a card, on the day the phone rings, and a tent stands
## near you with lights, a stage, food, a table for the gifts and music. You can help with the rites, dance, eat, and drive the couple home. One tent at a time, built piece by piece.
const KIND := {
	"wedding": ["Wedding", "wedding", 9.5], "mehendi": ["Mehendi evening", "evening before the wedding, with henna and songs,", 17.5], "house": ["House warming", "house warming", 8.5], "family": ["Family feast", "family feast", 11.0],
	"mine": ["Your wedding", "wedding", 10.0], "myhouse": ["Your house warming", "house warming", 9.0]}
const GRAND := {"temple": 1, "hall": 2, "grand": 3}
const LAST := 21.5                    # a function is over
const LIGHTS := [Color(1.0, 0.55, 0.12), Color(1.0, 0.16, 0.36), Color(0.20, 0.62, 1.0), Color(0.42, 1.0, 0.36), Color(0.86, 0.30, 1.0)]
const CLOTH := [Color(0.93, 0.42, 0.05), Color(0.72, 0.06, 0.16), Color(0.95, 0.72, 0.12), Color(0.10, 0.42, 0.40), Color(0.52, 0.10, 0.40)]
const RITES := {
	"wedding": [["The drums get louder", "stand"], ["The knot is tied, three times", "knot"], ["Rice and flowers fly from all sides", "petals"], ["Seven steps around the fire", "round"], ["Everybody wants a photo", "photo"]],
	"mehendi": [["The cone draws a peacock on her hand", "stand"], ["The aunts sing, very loud", "photo"]],
	"house": [["Milk is boiled until it runs over", "fire"], ["The first step into the new house, with the right foot", "petals"], ["The priest is satisfied, the uncles are hungry", "photo"]],
	"family": [["The elders bless her, one after the other", "stand"], ["New silk, bangles, and far too many sweets", "petals"], ["One photo with all forty cousins", "photo"]]}
var main: Node
var auto := true
var cur := {}                         # the function that stands here: {k, who, grand, ...}
var tent: Node3D
var step := ""                        # "", "build", "wait", "rites", "party", "end"
var folk: Array = []                  # Interior.Person
var couple: Array = []
var stats := {"built": 0, "rites": 0, "danced": 0, "drove": 0, "cards": 0}
var _todo: Array = []                 # builders, one each frame
var _t := 0.0
var _i := 0
var _ask := 4.0
var _bulbs: Array = []                # three meshes that blink in turn
var _mats: Array = []
var _spots_l: Array = []              # coloured lights
var _snd := AudioStreamPlayer3D.new()
var _bub: Bubble
var _card: Interior.Person            # who brings the card
var _card_q := {}
var _card_t := 0.0
var _fire: CPUParticles3D
var _dance_t := 0.0
var _yaw := 0.0
var _far := 0
var _r := RandomNumberGenerator.new()
func _ready() -> void: _r.randomize(); _snd.unit_size = 7.0; _snd.max_distance = 95.0; _snd.volume_db = -9.0; _snd.bus = &"Master"; add_child(_snd)
static func book() -> Dictionary: return GameState.more.get_or_add("func", {"list": [], "last": -9, "n": 0})
func arrive() -> void: clear(); if is_instance_valid(_card): _card.queue_free(); _card = null
func clear() -> void:
	step = ""; cur = {}; _todo.clear(); _snd.stop(); if is_instance_valid(tent): tent.queue_free()
	tent = null; folk.clear(); couple.clear(); _bulbs.clear(); _mats.clear(); _spots_l.clear(); _fire = null; _bub = null
func plan(k: String, who: String, day: int, grand := 1, more := {}) -> Dictionary:
	var q := {"k": k, "who": who, "day": day, "grand": grand, "said": false}; q.merge(more, true); book().list.append(q); return q
func new_day() -> void:
	var B := book(); for q in B.list.duplicate():
		if int(q.day) >= GameState.day: continue
		if q.k == "mine": q.day = GameState.day; q.said = false; Phone.msg("Amma", "Where WERE you? Four hundred people ate without a wedding! The priest found another good hour: today. Come this time.")
		else: B.list.erase(q); if q.get("yes", false) and q.k != "myhouse": Phone.msg(q.who, "We waited for you. Your leaf stayed empty. Next time, promise.")
	if step != "" and cur.get("k", "") != "": clear()
	if GameState.day - int(B.last) >= 3 and B.list.is_empty() and auto: B.last = GameState.day; B["card"] = GameState.day
## You bought a house: two days later it is warmed.
func own_house() -> void: if not book().list.any(func(q): return q.k == "myhouse"): plan("myhouse", "You", GameState.day + 1, 2, {"yes": true}); Phone.msg("Amma", "A new house! Tomorrow at nine we boil the milk. I have told everybody. Everybody.")
func today() -> Array: return book().list.filter(func(q): return int(q.day) == GameState.day and (q.get("yes", false) or q.k in ["mine", "myhouse"]) and not q.get("over", false))

func _free_now() -> bool: return main.life.busy.is_empty() and not main.missions.talking() and not main.life.asking() and not main.race.active() and not main.tasks.busy() and main.traffic.law.stars() == 0
func _process(dt: float) -> void:
	if main.state != main.PLAY or World.P == null: return
	_carrier(dt)
	if step != "": _run(dt); return
	_ask -= dt; if _ask < 0.0: _ask = 2.0; _look()
## Every two seconds: is a function due? It is never missed because of one wrong moment.
func _look() -> void:
	var B := book(); if B.get("card", -1) == GameState.day and _card == null and GameState.hour > 8.0 and GameState.hour < 20.0 and _free_now() and not main.player.vehicle and (Settings.persist or main.street_life.auto): if bring_card(): B.erase("card")
	for q in today():
		if GameState.hour < float(KIND[q.k][2]) or GameState.hour > LAST - 1.0: continue
		if not q.said and _free_now() and not main.phone.on and main.phone.ringing.is_empty(): _call(q); return
		if q.said and q.get("go", false) and not main.life.room and not World.P.head.kind in ["island"]: if build(q): return
func _call(q: Dictionary) -> void:
	q.said = true; var mine: bool = q.k in ["mine", "myhouse"]; var who: Dictionary = PhoneCalls.AMMA if mine else {"n": q.who, "r": "neighbour", "look": q.get("look", "man_shirt"), "c": Color(0.8, 0.5, 0.2), "id": "func"}
	var say: Array = {"mine": ["It is TIME! The groom's side is here, the bride's side is here, only YOU are not here!", "The tent is close to you. Follow the drums. And comb your hair!"], "myhouse": ["The milk stands on the stove. We begin when you come.", "Bring nothing. Only yourself, and clean feet."]}.get(q.k, ["Did you forget? Today is our %s!" % KIND[q.k][1].trim_suffix(","), "The tent is up, the food is ready. It is close to you, just follow the music."])
	main.culture.calls.ring(who, func() -> Dictionary: return {"say": say, "opts": [["I am coming now", func() -> Dictionary: q["go"] = true; return {}], ["In one hour", func() -> Dictionary: q["later"] = GameState.hour + 1.0; q["go"] = true; return {}]]}); q["go"] = true      # it stands there, whether you pick up or not

# --- the card ---------------------------------------------------------------------------------------------
func bring_card(k := "", pal := -1) -> bool:
	if pal < 0: pal = _r.randi() % Neighbours.FAM.size()
	var q: Dictionary = Neighbours.FAM[pal]; if k == "": k = ["wedding", "house", "mehendi", "family", "wedding"][_r.randi() % 5]
	var P: Player = main.player; var R: Interior = main.life.room; var at := Vector3.INF
	if R: if not main.life.is_mine(R.f): return false
	if R: at = R.to_global(R.enter * Vector3(1, 0, 1))
	else:
		for i in 16:
			var a := P.heading + (0.5 + i * 0.15) * (1 if i % 2 else -1); var c := P.global_position + Vector3(sin(a), 0, cos(a)) * 13.0; if Nav.at(World.P, c) >= 0 or not Nav.clear(World.P, c, (P.global_position - c).normalized(), 11.0): continue
			c.y = World.ground(c + Vector3.UP); if absf(c.y - P.global_position.y) > 1.2: continue
			at = c; break
	if at == Vector3.INF: return false
	_card = Cast.person(R if R else self, main, q.look, at, 0.0, "", "card" + q.n); _card.pace = 1.7; _card_q = {"k": k, "who": q.n, "look": q.look}; _card_t = 0.0; _card.rig.hold("letter") if _card.rig.has_method("hold") else null; if R: main.house._ding() if main.house.has_method("_ding") else Sfx.play("ring", -10)
	stats.cards += 1; return true
func _carrier(dt: float) -> void:
	if _card == null: return
	if not is_instance_valid(_card): _card = null; return
	_card_t += dt; var P: Player = main.player; var d := ((_card.global_position - P.global_position) * Vector3(1, 0, 1)).length(); if _card_t > 40.0 or d > 60.0: _card.queue_free(); _card = null; return
	if _card_q.is_empty():      # going home again
		if _card_t > 9.0: _card.queue_free(); _card = null
		return
	if d > 1.9:
		var par: Node3D = _card.get_parent(); var to := par.to_local(P.global_position); to.y = _card.position.y; _card.go = _card.position + (to - _card.position).normalized() * maxf(0.2, d - 1.5); if par == self: _card.position.y = World.ground(_card.global_position + Vector3.UP * 0.6)
		return
	if _free_now(): _card.go = Vector3.INF; _invite(_card_q); _card_q = {}; _card_t = 0.0
func _invite(q: Dictionary) -> void:
	var day := GameState.day + 1; var K: Array = KIND[q.k]; var t := "\"%s! We have a %s in the family, tomorrow from %s. You must come. No, no excuse. Here is the card.\"" % [String(GameState.more.get("name", "Nanba")), K[1].trim_suffix(","), "%d:%02d" % [int(K[2]), int(fmod(K[2], 1.0) * 60)]]
	main.life.ask(q.who, t, [["I will come, for sure", _yes.bind(q, day)], ["I will come, and I bring somebody", _yes.bind(q, day)], ["Sorry, tomorrow I work", func(): main.life.close(); GameState.toast.emit(q.who, "\"Work, work. The biryani will ask for you.\""); _home_()]])
func _yes(q: Dictionary, day: int) -> void: main.life.close(); plan(q.k, q.who, day, 1 + (hash(q.who + str(day)) & 0xff) % 3, {"yes": true, "look": q.look}); Kin.warm(q.who, 0.05); GameState.toast.emit("A card with gold letters", "%s of %s: tomorrow. The phone will remind you." % [KIND[q.k][0], q.who]); Sfx.play("coin", -10, 1.2); _home_()
func _home_() -> void: if is_instance_valid(_card): _card.go = _card.position + (_card.position - _card.get_parent().to_local(main.player.global_position)).normalized() * Vector3(12, 0, 12); _card_t = 0.0

# --- the tent -----------------------------------------------------------------------------------------------
## Looks for level ground 25 to 90 m away and starts to build. False: nothing free here, it tries again when you are somewhere else.
func build(q: Dictionary) -> bool:
	var me: Vector3 = main.player.global_position; var at := Vector3.INF; var P := World.P; for r in [9.0, 7.6]:
		for i in 5:      # a few places each time it is asked, further out each time: no long search in one picture
			var a := i * 2.4 + float(GameState.day) + _far * 1.7; var far := World.clamp_pos(me + Vector3(cos(a), 0, sin(a)) * (32.0 + i * 7.0 + _far * 14.0)); var c := Farewell.free_(far, r); if c == Vector3.INF or c.distance_to(me) < 16.0 or c.distance_to(me) > 260.0: continue
			at = c; break
		if at != Vector3.INF: break
	if at == Vector3.INF: _far = (_far + 1) % 14; return false
	_far = 0; clear(); cur = q; var e := P.nearest(at, 9, 3); var to: Vector3 = (P.along(e[0], e[1])[0] - at) if e[0] >= 0 else me - at; _yaw = atan2(to.x, to.z); _yaw = snappedf(_yaw, 0.01)
	tent = Node3D.new(); tent.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(tent); tent.global_position = at; tent.rotation.y = _yaw; var y := -INF; for x in [-6.0, 0.0, 6.0]: for z in [-6.0, 0.0, 6.0]: y = maxf(y, _g(x, z))
	tent.set_meta("top", y); step = "build"; _t = 0.0; _i = 0; stats.built += 1
	_todo = [_floor, _roof, _stage, _lights, _arch, _desk, _table, _chairs]; for k in _guests(): _todo.append(_guest.bind(k))
	_todo.append(_ready_); main.nav.go(at, KIND[q.k][0]); GameState.toast.emit(KIND[q.k][0], "%s The tent stands %d m from here." % ["Your people wait." if q.k in ["mine", "myhouse"] else "The family of %s waits for you." % q.who, int(at.distance_to(me))]); return true
func _g(x: float, z: float) -> float: var p := tent.global_position + Basis(Vector3.UP, _yaw) * Vector3(x, 0, z); return World.P.height(p.x, p.z) - tent.global_position.y
func _put(b: MeshBuilder, range_ := 150.0, shadow := true) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = range_; tent.add_child(m); if not shadow: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m
func _grand() -> int: return int(cur.get("grand", 1))
func _cloth(i: int) -> Color: return CLOTH[(absi(hash(str(cur.who) + str(cur.day))) + i) % CLOTH.size()]
## A carpet that follows the ground.
func _floor() -> void:
	var b := MeshBuilder.new(); for i in 8: for k in 8:
		var x := -6.0 + i * 1.5; var z := -6.0 + k * 1.5; var c := _cloth(0).darkened(0.45 if (i + k) % 2 else 0.52); b.quad("cloth", Vector3(x, _g(x, z + 1.5) + 0.05, z + 1.5), Vector3(x + 1.5, _g(x + 1.5, z + 1.5) + 0.05, z + 1.5), Vector3(x + 1.5, _g(x + 1.5, z) + 0.05, z), Vector3(x, _g(x, z) + 0.05, z), c)
	_put(b, 120.0, false)
## Poles, and cloth in stripes that sags between them.
func _roof() -> void:
	var b := MeshBuilder.new(); var h: float = tent.get_meta("top") + 3.5; tent.set_meta("roof", h); var body := StaticBody3D.new(); body.collision_layer = 16; body.collision_mask = 0; tent.add_child(body)
	for x in [-6.0, 0.0, 6.0]: for z in [-6.0, 6.0]:
		if x == 0.0 and z == 6.0: continue
		var y0 := _g(x, z); var l := h - y0; b.box("cloth", Vector3(x, y0 + l / 2, z), Vector3(0.14, l, 0.14), _cloth(1), "fblr"); b.lathe("cloth", Vector3(x, h - 0.45, z), [Vector2(0.10, 0), Vector2(0.26, 0.14), Vector2(0.22, 0.34), Vector2(0.08, 0.42)], 10, Color(0.96, 0.90, 0.80)); var s := CollisionShape3D.new(); var q := BoxShape3D.new(); q.size = Vector3(0.16, l, 0.16); s.shape = q; s.position = Vector3(x, y0 + l / 2, z); body.add_child(s)
	var top := func(u: float, v: float) -> Vector3: return Vector3(-6.2 + u * 12.4, h + 0.9 * (1.0 - absf(v * 2.0 - 1.0)) - 0.22 * absf(sin(u * PI * 4.0)), -6.2 + v * 12.4)
	for i in 16: for k in 6: var A: Vector3 = top.call(i / 16.0, k / 6.0); var B: Vector3 = top.call((i + 1) / 16.0, k / 6.0); var C: Vector3 = top.call((i + 1) / 16.0, (k + 1) / 6.0); var D: Vector3 = top.call(i / 16.0, (k + 1) / 6.0); b.quad("wire", D, C, B, A, _cloth(0) if (i / 2) % 2 else Color(0.95, 0.91, 0.82))
	for i in 24: for z in [-6.2, 6.2]: var x := -6.2 + i * 0.5167; var c := _cloth(1) if i % 2 else Color(0.96, 0.78, 0.20); b.quad("wire", Vector3(x, h - 0.55, z), Vector3(x + 0.5167, h - 0.55, z), Vector3(x + 0.5167, h + 0.05, z), Vector3(x, h + 0.05, z), c)
	_put(b, 260.0)
func _stage() -> void:
	var b := MeshBuilder.new(); var y: float = tent.get_meta("top") + 0.32; tent.set_meta("stage", y); b.box("cloth", Vector3(0, y - 0.45, -4.4), Vector3(6.0, 0.9, 2.8), _cloth(1), "fblrt"); b.box("cloth", Vector3(0, y - 0.55, -2.75), Vector3(2.2, 0.76, 0.6), _cloth(1).darkened(0.15), "fblrt")
	var body := StaticBody3D.new(); body.collision_layer = 16; body.collision_mask = 0; tent.add_child(body); for q in [[Vector3(0, y - 0.45, -4.4), Vector3(6.0, 0.9, 2.8)], [Vector3(0, y - 0.55, -2.75), Vector3(2.2, 0.76, 0.6)]]: var s := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = q[1]; s.shape = x; s.position = q[0]; body.add_child(s)
	for i in 18: b.box("cloth", Vector3(-2.9 + i * 0.341, y + 1.25, -5.72 + 0.05 * (i % 2)), Vector3(0.35, 2.5, 0.03), [_cloth(2), Color(0.96, 0.90, 0.80)][(i / 3) % 2], "fb")
	var n: int = [90, 170, 280][_grand() - 1]; for i in n: var a := _r.randf_range(-0.1, PI + 0.1); var R := 1.5 + _r.randf_range(-0.12, 0.12); _bloom(b, Vector3(cos(a) * R, y + 0.7 + sin(a) * R * 1.05, -5.55 + _r.randf_range(-0.06, 0.12)))
	if cur.k in ["wedding", "mine", "family", "mehendi"]: for x in [-0.5, 0.5]: b.box("gold", Vector3(x, y + 0.24, -4.9), Vector3(0.72, 0.10, 0.62), Color(0.86, 0.66, 0.28), "fblrt"); b.box("cloth", Vector3(x, y + 0.36, -4.9), Vector3(0.68, 0.14, 0.58), Color(0.62, 0.05, 0.12), "fblrt"); b.box("gold", Vector3(x, y + 0.80, -5.20), Vector3(0.72, 0.95, 0.08), Color(0.86, 0.66, 0.28), "fblrt"); b.box("cloth", Vector3(x, y + 0.80, -5.15), Vector3(0.58, 0.78, 0.06), Color(0.62, 0.05, 0.12), "f"); for z in [-4.65, -5.15]: b.box("gold", Vector3(x, y + 0.1, z), Vector3(0.6, 0.2, 0.06), Color(0.70, 0.50, 0.20), "fblr")
	if cur.k in ["wedding", "mine", "house", "myhouse"]:
		b.lathe("brick", Vector3(0, y, -3.7), [Vector2(0.34, 0), Vector2(0.36, 0.18), Vector2(0.28, 0.18), Vector2(0.26, 0.10), Vector2(0, 0.10)], 4, Color(0.60, 0.26, 0.14)); _fire = CPUParticles3D.new(); _fire.amount = 26; _fire.lifetime = 0.7; _fire.direction = Vector3.UP; _fire.spread = 14.0; _fire.gravity = Vector3(0, 1.2, 0); _fire.initial_velocity_min = 0.5; _fire.initial_velocity_max = 1.0; _fire.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; _fire.emission_sphere_radius = 0.14; var qm := QuadMesh.new(); qm.size = Vector2(0.20, 0.26); var fm := StandardMaterial3D.new(); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; fm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; fm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; fm.vertex_color_use_as_albedo = true; var gt := GradientTexture2D.new(); gt.width = 32; gt.height = 32; gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(0.5, 0.0); var g0 := Gradient.new(); g0.set_color(0, Color.WHITE); g0.set_color(1, Color(1, 1, 1, 0)); gt.gradient = g0; fm.albedo_texture = gt; qm.material = fm; _fire.mesh = qm; var rp := Gradient.new(); rp.set_color(0, Color(1.0, 0.72, 0.25, 0.85)); rp.set_color(1, Color(0.9, 0.16, 0.02, 0.0)); _fire.color_ramp = rp; _fire.position = Vector3(0, y + 0.22, -3.7); tent.add_child(_fire)
	for x in [-2.6, 2.6]: TempleKit.lamp(b, Vector3(x, y, -3.6), 0.9)
	_put(b)
func _bloom(b: MeshBuilder, p: Vector3) -> void: var k := _r.randf_range(0.8, 1.35); b.lathe("cloth", p, [Vector2(0, 0), Vector2(0.065 * k, 0.03 * k), Vector2(0.05 * k, 0.08 * k), Vector2(0, 0.09 * k)], 5, GardenWedding.PETAL[_r.randi() % 5])
## Light strings in three groups that blink in turn, and coloured lamps: more of them the grander it is.
func _lights() -> void:
	var h: float = tent.get_meta("roof"); var at := [[], [], []]; var n := 0; var step_: int = [22, 32, 44][_grand() - 1]
	for q in [[Vector3(-6.2, h, 6.2), Vector3(6.2, h, 6.2)], [Vector3(-6.2, h, -6.2), Vector3(-6.2, h, 6.2)], [Vector3(6.2, h, 6.2), Vector3(6.2, h, -6.2)], [Vector3(-6, h + 0.2, 6), Vector3(0, h + 0.4, -5)], [Vector3(6, h + 0.2, 6), Vector3(0, h + 0.4, -5)], [Vector3(-3, h, 6.2), Vector3(-9.5, h - 2.8, 10.5)], [Vector3(3, h, 6.2), Vector3(9.5, h - 2.8, 10.5)]]:
		for i in step_: var t := (i + 0.5) / step_; var p: Vector3 = (q[0] as Vector3).lerp(q[1], t) - Vector3.UP * (0.12 + 0.75 * 4.0 * t * (1.0 - t)); at[n % 3].append(p); n += 1
		if _grand() >= 2 and q[0].z == q[1].z: for i in step_: for j in 4: at[(n + j) % 3].append((q[0] as Vector3).lerp(q[1], (i + 0.5) / step_) - Vector3.UP * (0.6 + j * 0.24)); n += 1      # a curtain of light over the entrance
	for k in 3:
		var mat := StandardMaterial3D.new(); mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mat.vertex_color_use_as_albedo = true; mat.vertex_color_is_srgb = true; var bm := BoxMesh.new(); bm.size = Vector3(0.055, 0.07, 0.055); bm.material = mat; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = bm; mm.instance_count = at[k].size()
		for i in at[k].size(): mm.set_instance_transform(i, Transform3D(Basis(), at[k][i])); mm.set_instance_color(i, LIGHTS[k] if _grand() > 1 else Color(1.0, 0.72, 0.34))
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = 240; tent.add_child(mi); _bulbs.append(mi); _mats.append(mat)
	for i in 2: var l := OmniLight3D.new(); l.position = Vector3([-3.4, 3.4][i], h - 1.0, 0.5); l.omni_range = 11.0; l.light_energy = 2.2; l.light_color = Color(1.0, 0.80, 0.55); l.distance_fade_enabled = true; l.distance_fade_begin = 55; tent.add_child(l); _spots_l.append(l)
func _arch() -> void:
	var b := MeshBuilder.new(); var z := 7.6; var y := minf(_g(-2.0, z), _g(2.0, z)); for x in [-2.1, 2.1]: b.box("cloth", Vector3(x, y + 1.45, z), Vector3(0.34, 2.9, 0.34), _cloth(2), "fblr"); for i in 26: _bloom(b, Vector3(x + _r.randf_range(-0.2, 0.2), y + _r.randf_range(0.1, 2.9), z + 0.19))
	b.box("cloth", Vector3(0, y + 3.05, z), Vector3(4.6, 0.75, 0.22), _cloth(1), "fblrtd"); for i in 44: _bloom(b, Vector3(-2.3 + i * 0.107, y + 2.66 - 0.16 * absf(sin(i * 0.42)), z + 0.12))
	if cur.k in ["house", "myhouse"]: for x in [-2.45, 2.45]: for i in 7: var a := i * 0.9; b.quad("wire", Vector3(x, y + 2.2 + i * 0.1, z), Vector3(x + 0.12, y + 2.24 + i * 0.1, z + 0.1), Vector3(x + cos(a) * 1.0, y + 2.5 + i * 0.12, z + sin(a) * 1.0), Vector3(x + cos(a + 0.25) * 0.9, y + 2.4 + i * 0.12, z + sin(a + 0.25) * 0.9), Color(0.22, 0.46, 0.12))      # two banana plants at the gate
	_put(b); var l := Label3D.new(); l.text = {"mine": "%s  ♥  %s" % [String(GameState.more.get("name", "Nanba")), main.kin.mate().get("n", "")], "wedding": "WEDDING · FAMILY OF %s" % str(cur.who).to_upper(), "mehendi": "MEHENDI NIGHT", "house": "HOUSE WARMING · WELCOME", "myhouse": "OUR NEW HOUSE · WELCOME", "family": "FAMILY FEAST · WELCOME"}[cur.k]; l.font_size = 60; l.pixel_size = 0.0052; l.outline_size = 10; l.modulate = Color(1.0, 0.90, 0.55); l.outline_modulate = Color(0.3, 0.05, 0.05); l.width = 860; l.position = Vector3(0, y + 3.05, z + 0.125); l.visibility_range_end = 90; tent.add_child(l)
## The man with the music: a desk, two towers of loudspeakers, coloured lamps.
func _desk() -> void:
	if cur.k == "house" or cur.k == "myhouse" and _grand() < 2: return
	var b := MeshBuilder.new(); var x := 4.9; var z := 0.2; var y := _g(x, z); b.box("paint", Vector3(x, y + 0.5, z), Vector3(0.7, 1.0, 1.7), Color(0.05, 0.05, 0.07), "fblrt"); b.box("bulb", Vector3(x - 0.355, y + 0.5, z), Vector3(0.01, 0.06, 1.6), Color(0.2, 0.7, 1.0), "l"); for k in [-0.45, 0.45]: b.lathe("gloss", Vector3(x, y + 1.0, z + k), [Vector2(0.22, 0), Vector2(0.22, 0.02), Vector2(0, 0.025)], 18, Color(0.02, 0.02, 0.02)); b.lathe("gloss", Vector3(x, y + 1.025, z + k), [Vector2(0.07, 0), Vector2(0, 0.004)], 12, Color(0.86, 0.12, 0.10))
	b.box("metal", Vector3(x, y + 1.02, z), Vector3(0.34, 0.05, 0.3), Color(0.2, 0.2, 0.22), "fblrt")
	for zz in [-1.9, 2.3]: for i in 2: var yy := _g(x + 0.4, zz); b.box("cloth", Vector3(x + 0.4, yy + 0.45 + i * 0.92, zz), Vector3(0.62, 0.90, 0.66), Color(0.045, 0.045, 0.05), "fblrt"); for r in [[0.25, 0.19], [0.62, 0.11]]: b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(x + 0.085, yy + r[0] + i * 0.92, zz)); b.lathe("flat", Vector3.ZERO, [Vector2(r[1], 0), Vector2(r[1] * 0.8, 0.02), Vector2(r[1] * 0.25, -0.03), Vector2(0, 0.0)], 14, Color(0.12, 0.12, 0.13)); b.xf = Transform3D()
	_put(b, 90.0); for i in 2: var l := SpotLight3D.new(); l.position = Vector3(4.6, tent.get_meta("roof") - 0.5, -1.2 + i * 3.0); l.look_at_from_position(l.position, Vector3(0.5 - i, 0, 1.0 + i), Vector3.UP); l.spot_range = 12; l.spot_angle = 26; l.light_energy = 6.0; l.light_color = LIGHTS[i]; l.distance_fade_enabled = true; l.distance_fade_begin = 45; tent.add_child(l); l.set_meta("turn", 1); _spots_l.append(l)
	var dj := Cast.person(tent, main, "man_tee", tent.global_transform * Vector3(x + 0.62, y, z), _yaw - PI / 2, "type", "dj" + str(cur.who), {"top": Color(0.08, 0.08, 0.10)}); dj.player = null; folk.append(dj); _spot(Vector3(x - 0.8, _g(x - 0.8, z), z), "Ask for another song", _wish)
## Long table with food, benches, and a small one for presents.
func _table() -> void:
	var b := MeshBuilder.new(); var x := -5.0; var y := maxf(_g(x, -1.5), _g(x, 3.5)); tent.set_meta("ty", y); b.box("cloth", Vector3(x, y + 0.735, 1.0), Vector3(0.72, 0.03, 5.0), Color(0.94, 0.93, 0.90), "fblrtd"); b.box("cloth", Vector3(x, y + 0.40, 1.0), Vector3(0.66, 0.66, 4.94), Color(0.88, 0.85, 0.80), "fblr"); b.box("wood", Vector3(x + 0.85, y + 0.42, 1.0), Vector3(0.32, 0.05, 5.0), Color(0.46, 0.30, 0.17), "fblrtd"); for z in [-1.2, 1.0, 3.2]: b.box("wood", Vector3(x + 0.85, y + 0.1, z), Vector3(0.28, 0.6, 0.05), Color(0.40, 0.26, 0.15), "fblr")
	var gx := 3.0; var gz := 4.7; var gy := _g(gx, gz); b.box("cloth", Vector3(gx, gy + 0.38, gz), Vector3(1.5, 0.76, 0.7), _cloth(3), "fblrt"); for i in 8: var h := _r.randf_range(0.12, 0.26); var p := Vector3(gx - 0.55 + (i % 4) * 0.37, gy + 0.76 + h / 2 + (0.0 if i < 4 else 0.22), gz); var c: Color = CLOTH[_r.randi() % 5]; b.box("gloss", p, Vector3(0.30, h, 0.26), c, "fblrt"); b.box("gloss", p, Vector3(0.05, h + 0.01, 0.27), Color(0.96, 0.90, 0.70), "fblrt")
	_put(b, 90.0); var lm := Feast.leaf_mesh(); for i in 4: var le := MeshInstance3D.new(); le.mesh = lm; le.position = Vector3(x + 0.18, y + 0.752, -0.9 + i * 1.25); le.rotation.y = PI / 2; le.visibility_range_end = 30; tent.add_child(le); for q in Feast.COURSES[2][2] + Feast.COURSES[3][2]: if i != 1: le.add_child(Feast.heap(q))
	_spot(Vector3(x + 1.5, y, 0.35), "Sit down and eat · free", func(): main.feast.begin(tent.global_transform * Vector3(x + 0.85, y + 0.02, 0.35), _yaw - PI / 2)); _spot(Vector3(gx, gy, gz - 0.9), "Give a present", _gift)
func _chairs() -> void:
	var b := MeshBuilder.new(); for i in 8: var x: float = [-3.0, -2.2, 2.2, 3.0][i % 4]; var z := -0.6 + int(i / 4) * 1.15; b.xf = Transform3D(Basis(), Vector3(x, _g(x, z), z)); main.fair._chair(b, Vector3.ZERO, Color(0.62, 0.05, 0.07) if i % 2 else Color(0.90, 0.88, 0.84))
	b.xf = Transform3D(); _put(b, 70.0)
func _spot(p: Vector3, l: String, f: Callable) -> void: var q := Fair.Spot.new(); q.label = l; q.f = f; q.position = p; tent.add_child(q)
## [look, x, z, yaw, act, sit, y or INF, name, tint, couple]
func _guests() -> Array:
	var g := []; var gold := {"top": Color(0.95, 0.88, 0.70), "bottom": Color(0.96, 0.93, 0.84)}; var red := {"top": Color(0.70, 0.05, 0.10), "bottom": Color(0.75, 0.06, 0.12), "accent": Color(0.90, 0.68, 0.20)}; var W: String = str(cur.who)
	match cur.k:
		"wedding": g.append(["man_veshti", -0.5, -4.55, 0.0, "", 0.0, 1, W + " groom", gold, true]); g.append(["woman_sari", 0.5, -4.55, 0.0, "", 0.0, 1, W + " bride", red, true])
		"mine": g.append([main.kin.mate().get("look", "woman_sari"), 0.5, -4.55, 0.0, "", 0.0, 1, main.kin.mate().get("n", "bride"), red if Cast.woman(main.kin.mate().get("look", "woman_sari")) else gold, true])
		"mehendi": g.append(["woman_sari", 0.5, -4.6, 0.0, "", 1.0, 1, W + " bride", {"top": Color(0.10, 0.46, 0.26), "bottom": Color(0.95, 0.74, 0.16), "accent": Color(0.95, 0.80, 0.30)}, true]); g.append(["woman_kurta", 1.05, -4.05, -2.4, "kneel", 0.0, 1, W + " artist", {}, false])
		"family": g.append(["woman_elder", -0.5, -4.6, 0.0, "clap", 1.0, 1, W + " grandmother", {}, false]); g.append(["woman_sari", 0.5, -4.6, 0.0, "greet", 0.0, 1, W + " mother", red, true])
		_: g.append(["man_veshti", -0.7, -4.5, 0.2, "", 0.0, 1, W + " host", gold, true]); g.append(["woman_sari", 0.6, -4.5, -0.2, "", 0.0, 1, W + " hostess", red, true])
	if cur.k in ["wedding", "mine", "house", "myhouse"]: g.append(["man_veshti", -1.35, -3.7, PI / 2, "pray", 1.0, 1, W + " priest", {"top": Color(0.80, 0.56, 0.40), "bottom": Color(0.95, 0.92, 0.84)}, false])
	g.append(["man_formal", 1.7, 8.2, 0.0, "greet", 0.0, 0, W + " uncle", {}, false]); var n: int = [7, 9, 11][_grand() - 1]
	for i in n:
		if i < 4: g.append([["woman_sari", "man_shirt", "woman_salwar", "man_kurta"][i], [-3.0, 3.0, -2.2, 2.2][i], [-0.6, -0.6, 0.55, 0.55][i], PI, ["clap", "talk", "", "film"][i], 1.0, 0, W + "g%d" % i, {}, false])
		elif i < 6: g.append([["woman_elder", "man_shirt"][i - 4], -4.15, [1.60, 2.85][i - 4], -PI / 2, "eat", 1.0, 2, W + "g%d" % i, {}, false])
		else: var a := (i - 6) * 1.3; g.append([["man_shirt", "woman_kurta", "man_kurta", "woman_salwar", "man_tee"][(i - 6) % 5], cos(a) * 1.5, 2.9 + sin(a) * 1.3, a + 2.6, "talk", 0.0, 0, W + "g%d" % i, {}, false])
	return g
func _guest(q: Array) -> void:
	var y: float = [_g(q[1], q[2]) + 0.05, tent.get_meta("stage"), tent.get_meta("ty")][q[6]]; var n := Cast.person(tent, main, q[0], tent.global_transform * Vector3(q[1], y, q[2]), _yaw + q[3], q[4], q[7], q[8]); n.player = null; n.sit = q[5]; if q[4] == "pray" and q[5] > 0: n.drop = 0.80; n.rig.cross = 1.0
	n.yaw = q[3]; n.rotation.y = q[3]      # the tent is turned already
	n.set_meta("seat", [n.position, q[3], q[4], q[5]]); folk.append(n); if q[9]: couple.append(n)
	if str(q[7]).ends_with("uncle"): _bub = Bubble.on(n, 2.0)
func _ready_() -> void:
	step = "wait"; _t = 0.0; _snd.global_position = tent.global_transform * Vector3(4.5, 1.5, 0); _music("procession")
	if cur.k == "mine": _spot(Vector3(0, tent.get_meta("stage") - 0.2, -2.9), "Take your place beside %s" % main.kin.mate().get("n", "the bride"), begin)
	elif cur.k == "myhouse": _spot(Vector3(0, tent.get_meta("stage") - 0.2, -2.9), "Boil the milk", begin)
	else: _spot(Vector3(0, tent.get_meta("stage") - 0.2, -2.9), "Come to the stage", begin)
	_spot(Vector3(0, _g(0, 2.9), 2.9), "Dance with them", dance)
func _music(n: String) -> void: _snd.stream = Sfx.stream(n); _snd.play()
## A song in the language of this state, another one each time.
func _ours(n := "") -> void: var L: Array = Tunes.LOCAL.get(World.P.head.state, ["radio_hi"]); _snd.stream = Tunes.load_(n if n != "" else L[_r.randi() % L.size()]); _snd.play()

# --- what happens ----------------------------------------------------------------------------------------
func _run(dt: float) -> void:
	_t += dt; if step == "build": if _todo.size() > 0: (_todo.pop_front() as Callable).call()
	if step == "build": return
	if not is_instance_valid(tent): clear(); return
	var P: Player = main.player; var d := P.global_position.distance_to(tent.global_position); tent.visible = main.life.room == null; if main.life.room: _snd.stream_paused = true; return
	if step == "row": return      # a fight: the wedding stands still, WeddingRow leads
	_snd.stream_paused = false; if not _snd.playing: _snd.play()
	var tick := int(_t * (3.2 if step == "party" else 1.4)) % 3; for i in _mats.size(): var on: bool = i == tick or step != "party" and i != (tick + 1) % 3; (_mats[i] as StandardMaterial3D).albedo_color = Color(1.35, 1.35, 1.35) if on else Color(0.55, 0.52, 0.48)
	var dark: bool = DayNight.dark()
	for i in _spots_l.size(): var l: Light3D = _spots_l[i]; l.visible = d < 60.0 and (dark or l.has_meta("turn") and step == "party"); if l.has_meta("turn") and l.visible: l.light_color = LIGHTS[(int(_t * 2.0) + i) % 5]; l.rotation.y += sin(_t * 1.4 + i * 2.0) * dt * 0.8
	for n in folk: if is_instance_valid(n): n.slow = 1 if d < 16.0 else (2 if d < 34.0 else 3)
	if (d > 230.0 and step != "end") or GameState.hour > LAST or GameState.hour < 5.0 and GameState.hour > 0.0 and _t > 60: _finish(d < 60.0); return
	match step:
		"wait":
			if d < 16.0 and _bub and fmod(_t, 7.0) < dt: _bub.put(["Come, come! First eat, then bless them!", "Bride side or our side? Never mind, sit!", "You came! Now the function can begin."][_r.randi() % 3], 3.5)
			if d < 12.0 and cur.k not in ["mine", "myhouse"] and _t > 25.0 and _free_now(): begin()
		"rites": _rite(dt)
		"party":
			if P._emote == "dance" and P.pace() < 0.4 and d < 11.0: _dance_t += dt; if _dance_t > 9.0 and not cur.get("danced", false): cur["danced"] = true; stats.danced += 1; GameState.count("danced"); Kin.warm(str(cur.who), 0.10); GameState.energy = minf(1.0, GameState.energy + 0.05); GameState.toast.emit("The whole tent claps", "An uncle copies your step, and pulls a muscle.")
func _kind() -> String: return {"mine": "wedding", "myhouse": "house"}.get(cur.k, cur.k)
func begin() -> void:
	if step != "wait": GameState.toast.emit(KIND[cur.k][0], "They bless you and push you to the food.") if step == "party" else null; return
	step = "rites"; _i = -1; _t = 0.0; stats.rites += 1; _music("procession"); _snd.volume_db = -5.0
	if cur.k in ["mine", "myhouse"]:
		var P: Player = main.player; var at := tent.global_transform * Vector3(-0.5 if cur.k == "mine" else 0.0, tent.get_meta("stage") + 0.02, -4.55); if P.vehicle: P.leave_vehicle() if P.has_method("leave_vehicle") else null
		main.life.busy = {"act": "", "left": 999.0, "at": at, "yaw": _yaw, "line": "", "back": tent.global_transform * Vector3(0, _g(0, -1.8) + 0.2, -1.8), "back_yaw": _yaw + PI}; main.life._hold_player(); P.cam.yaw = _yaw + 0.5; P.cam.pitch = -0.16; P.cam._want = 4.6; P.cam.snap()
	_next()
func _next() -> void:
	_i += 1; var L: Array = RITES[_kind()]; if _i >= L.size(): _party(); return
	_t = 0.0; var q: Array = L[_i]; main.hud.set_dialogue(KIND[cur.k][0], q[0]); var y: float = tent.get_meta("stage"); for n in folk: if is_instance_valid(n) and n.has_meta("seat") and n.get_meta("seat")[2] != "eat" and not n in couple: n.act = "clap" if q[1] in ["knot", "petals", "photo"] else ("film" if q[1] == "round" and n.sit == 0.0 else n.act)
	match q[1]:
		"knot": Sfx.at("hit", tent.global_position, -6, 0.5); if cur.k == "mine": main.life.ask("Priest, uncles, everybody", "Tie the knot, three times. Not so tight!", [["One... two... three", func(): main.life.close(); cur["tied"] = true; _petals(70)]])
		"petals": _petals(110); Sfx.at("cheer", tent.global_position, -6)
		"photo": Sfx.play("click", -2); main.fair.fireworks(tent.global_position + Vector3.UP * 4.0) if _grand() >= 2 else null
		"fire": _petals(20); Sfx.at("cooker", tent.global_position + Vector3.UP * y, -8)
func _petals(n: int) -> void:
	var c := CPUParticles3D.new(); c.one_shot = true; c.amount = n; c.lifetime = 3.4; c.explosiveness = 0.75; c.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; c.emission_box_extents = Vector3(2.0, 0.2, 1.0); c.direction = Vector3(0, 1, 0.2); c.spread = 60; c.initial_velocity_min = 0.4; c.initial_velocity_max = 1.6; c.gravity = Vector3(0, -1.5, 0); c.angular_velocity_min = -200; c.angular_velocity_max = 200; c.angle_max = 360; var q := QuadMesh.new(); q.size = Vector2(0.055, 0.04); var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; q.material = m; c.mesh = q
	var g := Gradient.new(); g.offsets = PackedFloat32Array([0.0, 0.3, 0.6, 1.0]); g.colors = PackedColorArray([Color(0.95, 0.52, 0.04), Color(0.90, 0.12, 0.24), Color(0.98, 0.80, 0.20), Color(0.96, 0.90, 0.86)]); c.color_initial_ramp = g; c.position = Vector3(0, float(tent.get_meta("stage")) + 2.3, -4.0); tent.add_child(c); c.emitting = true; get_tree().create_timer(6.0, false).timeout.connect(func(): if is_instance_valid(c): c.queue_free())
func _rite(dt: float) -> void:
	var q: Array = RITES[_kind()][_i]; if q[1] == "knot" and cur.k == "mine" and not cur.get("tied", false):
		if not main.life.asking() and _t > 1.0: cur["tied"] = true
		return
	if q[1] == "round":      # once around the fire, hand in hand
		var a := _t / 8.0 * TAU + PI; var y: float = tent.get_meta("stage"); var C := Vector3(0, y, -3.95); var walkers: Array = couple.duplicate(); var at := func(b: float) -> Vector3: return C + Vector3(sin(b) * 1.75, 0, cos(b) * 0.82)
		for i in walkers.size(): _lead(walkers[i], at.call(a - 0.55 * (i + (1 if cur.k == "mine" else 0))), at.call(a - 0.55 * (i + (1 if cur.k == "mine" else 0)) + 0.1), dt)
		if cur.k == "mine" and main.life.busy.size() > 0: var p: Vector3 = at.call(a); var n2: Vector3 = at.call(a + 0.1) - p; var P: Player = main.player; P.global_position = tent.global_transform * p; main.life.busy.yaw = _yaw + atan2(n2.x, n2.z); P.heading = main.life.busy.yaw; main.life.busy["pace"] = 1.1
		if _t > 8.0:
			for n in walkers: n.position = n.get_meta("seat")[0]; n.yaw = 0.0; n.act = ""
			if cur.k == "mine" and main.life.busy.size() > 0: main.life.busy["pace"] = 0.0; main.life.busy.yaw = _yaw; main.player.global_position = tent.global_transform * Vector3(-0.5, y + 0.02, -4.55); main.player.heading = _yaw
			_next()
		return
	if _t > 4.6: _next()
func _lead(n: Interior.Person, p: Vector3, to: Vector3, _dt: float) -> void: n.go = to; n.position = p; n.pace = 1.1
func _party() -> void:
	step = "party"; _t = 0.0; _dance_t = 0.0; main.hud.set_dialogue("", ""); if main.life.busy.size() > 0 and cur.k in ["mine", "myhouse"]: main.life._stop_busy(); main.player.global_position = tent.global_transform * Vector3(0, _g(0, -1.7) + 0.15, -1.7); main.player.reset_physics_interpolation()
	_ours("song_dawn" if cur.k == "house" else ""); _snd.volume_db = -7.0; var k := 0; for n in folk:
		if not is_instance_valid(n) or not n.has_meta("seat"): continue
		var s: Array = n.get_meta("seat"); if s[2] == "talk" and s[3] == 0.0 or k < _grand() and s[3] > 0.0 and s[2] in ["clap", "film", ""] and not n in couple: k += 1; n.sit = 0.0; n.act = "dance"; if s[3] > 0.0: var p := Vector3(-1.6 + k * 1.1, 0, 1.4); p.y = _g(p.x, p.z) + 0.05; n.go = p; n.pace = 1.2
	if cur.k == "mine": _wed()
	elif cur.k == "myhouse": GameState.count("housewarming"); GameState.coins += 1500 * _grand(); cur["over"] = true; book().list.erase(cur); GameState.toast.emit("The house is warm", "The guests leave envelopes with ₹%s, and eleven wall clocks." % Store.money(1500 * _grand()))
	else: cur["over"] = true; book().list.erase(cur); GameState.count("function"); Seen.add("food", "%s of a neighbour" % KIND[cur.k][0]); GameState.toast.emit("Now eat, dance, and give a present", "That is the order the aunts want.")
	if cur.k in ["wedding", "mine"]: _spot(Vector3(0, float(tent.get_meta("stage")) - 0.2, -2.9), "Drive the couple home" if cur.k == "wedding" else "Drive home together", drive_home)
	elif cur.k != "myhouse": _spot(Vector3(2.4, _g(2.4, 6.6), 6.6), "Drive the grandparents home", drive_home)
func _wed() -> void:
	var K: Kin = main.kin; var B := Kin.book(); var k: String = cur.get("hall", "hall"); B.erase("wedding"); book().list.erase(cur); cur["over"] = true; var m := K.mate(); m["wed"] = true; Kin.warm(m.n, Kin.HALL[k][2]); GameState.count("wedding"); var n: int = {"temple": 6000, "hall": 21000, "grand": 60000}[k]; main.dwell._paid(n, "Wedding envelopes"); Dwell.win("Wedding of you and %s" % m.n, "saying yes"); Sfx.play("complete", -4); GameState.toast.emit("Married!", "%s moves in with you. The envelopes hold ₹%s. Now dance!" % [m.n, Store.money(n)])
func dance() -> void:
	if step == "rites": GameState.toast.emit("Shhh!", "The aunt looks at you. First the priest."); return
	main.player._emote = "dance" if main.player._emote != "dance" else ""; if step == "wait": GameState.toast.emit("You start early", "Two children join you at once.")
func _wish() -> void: _ours(); GameState.toast.emit("DJ", "\"For you, boss!\" He turns it up.")
func _gift() -> void:
	var L: Life = main.life; if cur.k in ["mine", "myhouse"]: GameState.toast.emit("Your presents", "Eleven clocks, six dinner sets, one fish tank."); return
	if cur.get("gift", false): GameState.toast.emit("You gave already", "Now eat."); return
	var o := []; for id in GameState.bag: if Goods.info(id).get("slot", "") == "gift" and o.size() < 2: o.append(["Give the %s" % str(Goods.info(id).n).to_lower(), func(): Goods.take(id); _given(0.14)])
	for n in [101, 501, 1001]: o.append(["Envelope with ₹%d" % n, func(): if L.pay(n, "Gift"): _given(0.04 + n * 0.00008)])
	L.ask("The table for the gifts", "A cousin writes every name into a book. Every single one.", o)
func _given(x: float) -> void: main.life.close(); cur["gift"] = true; Kin.warm(str(cur.who), x); Deeds.add(1); GameState.count("gift"); Sfx.play("coin", -10); GameState.toast.emit("Written in the book", "\"%s, with love.\" They will not forget it." % String(GameState.more.get("name", "Nanba")))
func _finish(near: bool) -> void:
	if near: GameState.toast.emit("The tent comes down", "Somebody is already looking for his left shoe.")
	if cur.get("k", "") == "mine" and not cur.get("over", false): cur.said = false; cur.erase("go"); _ask = 20.0
	elif cur.size() > 0 and not cur.get("over", false): cur.erase("go"); _ask = 30.0; if GameState.hour < LAST - 2.0: cur["go"] = true
	clear()

# --- the decorated car -----------------------------------------------------------------------------------
## Two of them sit behind you, flowers on the bonnet and tins on a string. Slowly: the garlands count.
func drive_home() -> void:
	var T: Tasks = main.tasks; if T.busy(): GameState.toast.emit("First finish your job", "Two things at once is how accidents happen."); return
	var P := World.P; var mine: bool = cur.k == "mine"; var from: Vector3 = main.player.global_position; var e := P.nearest(from, 8, 4); if e[0] < 0: return
	var road: Array = P.along(e[0], e[1]); var to := Vector3.INF
	if mine and GameState.home.size() > 0 and GameState.home.place == P.id: for f in main.life.homes(): if main.life.is_mine(f): to = Life.front(f, 2.0)
	if to == Vector3.INF: for i in 24:
		var a := _r.randf() * TAU; var far := World.clamp_pos(from + Vector3(cos(a), 0, sin(a)) * _r.randf_range(280, 620)); var x := P.nearest(far, 8, 4); if x[0] < 0 or P.ebridge(x[0]): continue
		var c: Vector3 = P.along(x[0], x[1])[0]; if c.distance_to(from) > 200.0 and P.route(road[0], c).size() > 2: to = c; break
	if to == Vector3.INF: GameState.toast.emit("They walk", "It is only two houses away."); return
	var dir: Vector3 = road[1]; var side := -dir.cross(Vector3.UP) * maxf(0.0, P.ewidth(e[0]) / 2 - 1.3); var at: Vector3 = road[0] + side; at.y = World.ground(at + Vector3.UP * 2.0) + 0.4; var v := Vehicle.make("luxury" if _grand() > 1 else "car", Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.z)), at), Color(0.94, 0.93, 0.90)); main.add_child(v); v.process_mode = Node.PROCESS_MODE_PAUSABLE; main.vehicles.append(v); v.set_meta("keep", true); deck(v)
	for i in 2:
		if mine and i == 1: continue
		var g := CharacterRig.make(main.kin.mate().get("look", "woman_sari") if mine else (["man_veshti", "woman_sari"][i] if cur.k == "wedding" else ["man_veshti", "woman_elder"][i]), {"skin": Npc.SKINS[1 + i], "top": Color(0.95, 0.88, 0.70) if i == 0 and not mine else Color(0.70, 0.05, 0.10), "bottom": Color(0.96, 0.93, 0.84) if i == 0 and not mine else Color(0.75, 0.06, 0.12)}); Seats.put(v, g); g.animate(0.02)
	for n in couple: if is_instance_valid(n): n.hide()
	T.job = {"k": "couple", "who": null, "title": "The couple" if cur.k in ["wedding", "mine"] else "The grandparents", "pay": 0 if mine else 600 + 200 * _grand(), "left": -1.0, "v": v, "hp": 1.0, "mine": mine}; T._sign.hide(); main.missions._beam.hide(); main.missions._clear(); T._point(at); T._say("Get into the car with the flowers"); GameState.toast.emit("The car with the flowers", "It waits on the road. F to get in. Drive softly."); var P2: Player = main.player; if P2._emote == "dance": P2._emote = ""
	T.job["goal"] = to; T.job["in"] = false
static func deck(v: Vehicle) -> void:
	var b := MeshBuilder.new(); var S: Vector3 = v.spec.size; var r := RandomNumberGenerator.new(); r.seed = 9; var y0 := 0.0; for sd in [-1.0, 1.0]:
		for i in 26: var t := i / 25.0; b.lathe("cloth", Vector3(sd * lerpf(0.10, S.x * 0.42, t), y0 + S.y * 0.62 + 0.03, S.z * (0.47 - 0.25 * t)), [Vector2(0, 0), Vector2(0.05, 0.02), Vector2(0.04, 0.055), Vector2(0, 0.06)], 6, GardenWedding.PETAL[r.randi() % 5])
		for i in 22: var t := i / 21.0; b.lathe("cloth", Vector3(sd * S.x * 0.40, y0 + S.y * 0.99 - 0.10 * absf(sin(t * PI * 3)), lerpf(-S.z * 0.26, S.z * 0.10, t)), [Vector2(0, 0), Vector2(0.045, 0.02), Vector2(0, 0.055)], 6, GardenWedding.PETAL[r.randi() % 5])
	for i in 40: var a := i * 2.4; var q := sqrt(i / 40.0) * 0.24; b.lathe("cloth", Vector3(cos(a) * q, y0 + S.y * 0.63, S.z * 0.36 + sin(a) * q), [Vector2(0, 0), Vector2(0.05, 0.02), Vector2(0, 0.07)], 6, GardenWedding.PETAL[r.randi() % 3])
	for i in 4: b.lathe("metal", Vector3(-0.4 + i * 0.26, y0 + 0.06, -S.z * 0.5 - 0.35 - (i % 2) * 0.25), [Vector2(0, 0), Vector2(0.05, 0), Vector2(0.05, 0.12), Vector2(0, 0.12)], 8, Color(0.75, 0.76, 0.78))
	var m := MeshInstance3D.new(); m.name = "flowers"; m.mesh = b.commit(); m.visibility_range_end = 90; v.add_child(m)
func work(dt: float) -> void:
	var T: Tasks = main.tasks; var J: Dictionary = T.job; var v = J.v; if not is_instance_valid(v): T._end(false, "The car is gone. They take a bus, in silk."); return
	var P: Player = main.player; if not J["in"]: if P.vehicle == v: J["in"] = true; J["pv"] = v.velocity; T._point(J.goal); main.way = World.P.route(P.global_position, J.goal); T._say("Bring them home, softly"); main.nav.go(J.goal, "Home")
	if not J["in"]: return
	var a: float = (v.velocity - (J.pv as Vector3)).length() / maxf(dt, 0.004); J.pv = v.velocity; if a > 60.0: J.hp = maxf(0.0, float(J.hp) - 0.12); J["said"] = float(J.get("said", 0.0)); if J.said <= 0.0: J.said = 5.0; GameState.toast.emit("From the back seat", ["My garland!", "Slowly! We want to be married longer than one day!", "The tiffin box is on my dress now."][_r.randi() % 3])
	J["said"] = float(J.get("said", 0.0)) - dt
	if v.global_position.distance_to(J.goal) < 9.0 and v.velocity.length() < 1.5:
		stats.drove += 1; GameState.count("couple"); for c in v.get_children(): if c is CharacterRig and not c == P.rig and c != v.get_node_or_null("driver"): c.queue_free()
		var fl: Node = v.get_node_or_null("flowers"); if fl: fl.queue_free()
		v.remove_meta("keep"); T._end(true, "Home. You carry the suitcase, twice, because it is tradition." if J.mine else ("They wave until you are around the corner." if J.hp > 0.6 else "They are home. A little green in the face."))
