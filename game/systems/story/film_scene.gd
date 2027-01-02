class_name FilmScene extends TalkScene
## A filmed scene: people walk in, speak, hold each other; the camera cuts; words below in the black bar; E goes on, Esc skips to the next choice or to the end.
## FilmScene.show(main, origin, {"Yalini": {"look": "woman_kurta", "tint": {..}, "at": Vector3(1, 0, 0), "yaw": 1.2}}, beats, done). Places are seen from origin (z ahead, x right hand of the picture).
## Beats: ["Yalini", "You are late.", "talk"]  or a table with one or more of:
##   w/t/act: who speaks    say: words of a teller without a face    card/sub: words on black    t: seconds    go: {name: place}    pace    turn: {name: yaw}    see: {name: name}
##   pose: {name: gesture}   sit: {name: 0/1}   lie   hold: {name: thing}   hug: [a, b]   part: true   cam: [from, to, angle, from at the end]   near: name, a face   wide: true
##   music: [piece, loudness]   snd: [name, db]   dark: 0..1   bond: [name, before, after]   f: callable   hide/show: [names]   hour: of the day   opts: [[label, beats or callable]]
static var me := "You"               # how the player is called below the picture
static var tune := ""
static var loud := 0.3
var _gone := {}
var origin := Transform3D()
var who := {}
var hidden: Array = []
var auto := true
var title := Style.label("", 56, Color.WHITE, true, 800)
var under := Style.label("", 24, Style.CREAM, false, 500)
var _veil := ColorRect.new()
var _dark := 1.0
var _to_dark := 0.0
var _left := 0.0
var _cam: Array = []
var _cam_t := 0.0
var _cam_T := 4.0
var _orbit: Array = []             # [a, b]: the camera goes round these two
var _bond: Array = []
var _bond_t := 0.0
var _tie: Puppet = null             # the picture goes along with this one
var _tie_at := Vector3.ZERO
var _key := OmniLight3D.new()      # a soft lamp beside the camera, so that faces can be read at night
var _heart := Control.new()
var _pic := TextureRect.new()      # a picture of the story fills the screen and slowly comes nearer
var _pic_in := 0.0
var _other := ""
var _spoke := ""
var _cuts := 0
var _was_hour := -1.0
static func show_(m: Node, at: Transform3D, people: Dictionary, beats: Array, f := Callable(), hide_ := []) -> FilmScene:
	if TalkScene.on: TalkScene.on._end()
	var s := FilmScene.new(); s.main = m; s.origin = at; s.who = people; s.lines = beats.duplicate(); s.done = f; s.hidden = hide_; TalkScene.on = s; m.culture.add_child(s); return s
func _ready() -> void:
	super(); _hint.text = Touch.say("E   Next      Esc   Skip")
func _begin() -> void:
	_bg.anchor_left = 0.5; _bg.anchor_right = 0.5; _bg.anchor_top = 1.0; _bg.anchor_bottom = 1.0; _bg.offset_left = -560; _bg.offset_right = 560; _bg.offset_bottom = -92; _bg.offset_top = -92; _bg.grow_vertical = Control.GROW_DIRECTION_BEGIN; _bg.add_theme_stylebox_override("panel", Style.box(Color(0, 0, 0, 0.0), 8, 6))
	for l in [_who, _own, _eng]: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for l in [[_who, 1.3], [_own, 1.3], [_eng, 1.3], [_opt, 1.08]]: l[0].add_theme_font_size_override("font_size", int(l[0].get_theme_font_size("font_size") * l[1]))
	_veil.color = Color.BLACK; _veil.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_veil); _veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); move_child(_veil, 0)
	var v := VBoxContainer.new(); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_left = 80; v.offset_right = -80
	add_child(_pic); move_child(_pic, 1); _pic.mouse_filter = Control.MOUSE_FILTER_IGNORE; _pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; _pic.modulate.a = 0.0; _pic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for l in [title, under]: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(l)
	add_child(_heart); _heart.mouse_filter = Control.MOUSE_FILTER_IGNORE; _heart.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _heart.draw.connect(_draw_heart)
	for n in hidden: if is_instance_valid(n): n.set_meta("was", n.visible); n.visible = false
	var P: Player = main.player; cast = {}; P.set_physics_process(false); P.set_process(false); P.rig.hold(""); var me := Puppet.player(P); add_child_3d(me); me.flat = INF; cast["You"] = me; me.stand(P.global_position, P.heading)
	for n in who:
		if n == "You": _place(me, who[n])
		else: _enter(n, who[n])
	_key.light_color = Color(1.0, 0.86, 0.70); _key.omni_range = 5.5; _key.omni_attenuation = 1.3; _key.light_specular = 0.2; _key.light_energy = 0.0; add_child_3d(_key)
	_clear_way(); main.film.force = true; Voice.story = true; main.film.k = 1.0
func add_child_3d(n: Node3D) -> void: main.culture.add_child(n)
func _enter(n: String, q: Dictionary) -> Puppet:
	var o: Puppet = Puppet.make(q.look, q.get("tint", {"skin": Npc.SKINS[absi(hash(n)) % 4]})) if not q.has("rig") else Puppet.make((q.rig as CharacterRig).get_meta("look"), (q.rig as CharacterRig).tints); add_child_3d(o); o.seed_ = int(q.get("voice", absi(hash(n)) % 97)); if q.has("scale"): Kin.small(o.rig, q.scale)
	cast[n] = o; _place(o, q); return o
func _place(o: Puppet, q: Dictionary) -> void:
	if q.has("flat"): o.flat = q.flat
	if q.has("at"): o.stand(origin * (q.at as Vector3), yaw_(q.get("yaw", 0.0)))
	o.sit = q.get("sit", 0.0); o.drop = q.get("drop", 0.36); o.lie = q.get("lie", 0.0); o.act = q.get("act", ""); if q.has("hold"): o.rig.hold(q.hold)
func yaw_(a: float) -> float: return a + origin.basis.get_euler().y
func _show(l: Label, t: String) -> void: l.text = t; l.visible = t != ""
func next() -> void:
	if who.size() >= 0 and not cast.get("You") is Puppet: _begin()
	i += 1; _age = 0.0; opts = []; if i >= lines.size(): _end(); return
	var q := _line(lines[i]); _run(q)
func _run(q: Dictionary) -> void:
	var t: String = q.get("t", "") if q.get("t") is String else ""; var speaks := q.has("w") and t != ""; _left = float(q.T) if q.has("T") else 0.0
	for a in _acted: if is_instance_valid(a[0]): a[0].act = a[1]
	_acted.clear(); if is_instance_valid(_face): _face.off()
	_face = null; _show(title, q.get("card", "")); _show(under, q.get("sub", ""))
	if q.has("hour"):
		if _was_hour < 0.0: _was_hour = GameState.hour
		GameState.hour = q.hour; main.sky.update()
	if q.has("new"): for n in q.new: _enter(n, q.new[n])
	if q.has("hide"): for n in q.hide: if cast.has(n): cast[n].hide(); cast[n].rig.hide(); _gone[n] = true
	if q.has("show"): for n in q.show: if cast.has(n): cast[n].show(); cast[n].rig.show(); _gone.erase(n)
	if q.has("put"): for n in q.put: var w: Array = q.put[n]; cast[n].stand(origin * (w[0] as Vector3), yaw_(w[1]))
	if q.has("go"): for n in q.go: cast[n].go = origin * (q.go[n] as Vector3); cast[n].pace = q.get("pace", 1.25); cast[n].see = null
	if q.has("turn"): for n in q.turn: cast[n].see = null; cast[n].yaw = yaw_(q.turn[n])
	if q.has("see"): for n in q.see: cast[n].see = cast.get(q.see[n])
	if q.has("pose"): for n in q.pose: cast[n].act = q.pose[n]
	if q.has("sit"): for n in q.sit: cast[n].sit = q.sit[n]
	if q.has("lie"): for n in q.lie: cast[n].lie = q.lie[n]
	if q.has("hold"): for n in q.hold: cast[n].rig.hold(q.hold[n])
	if q.has("part"): for n in cast: cast[n].arms = null
	if q.has("hug"): _hug(cast[q.hug[0]], cast[q.hug[1]])
	if q.has("music"): tune = q.music[0]; loud = q.music[1]
	if q.has("snd"): Sfx.play(q.snd[0], q.snd[1], q.snd[2] if q.snd.size() > 2 else 1.0)
	_pic_in = 1.0 if q.get("pic", "") != "" else 0.0
	if _pic_in > 0.0: _pic.texture = load("res://assets/story/%s.jpg" % q.pic); _pic.scale = Vector2.ONE; _pic.pivot_offset = _pic.size / 2
	_to_dark = q.get("dark", 1.0 if q.has("card") else 0.0); if q.get("cut", false): _dark = _to_dark
	if q.has("bond"): _bond = q.bond; _bond_t = 0.0; if _bond[2] > _bond[1]: Sfx.play("complete", -14, 1.2)
	if q.has("opts"): opts = q.opts; var s := ""; for k in opts.size(): s += "%s[%d]  %s" % ["" if k == 0 else "\n", k + 1, opts[k][0]]; _opt.text = s
	var ask := not opts.is_empty(); _bg.offset_bottom = -26 if ask else -92; _bg.offset_top = _bg.offset_bottom; _bg.offset_left = -400 if ask else -560; _bg.offset_right = 400 if ask else 560; _bg.add_theme_stylebox_override("panel", Style.box(Color(0, 0, 0, 0.62 if ask else 0.0), 12, 14 if ask else 6))
	_opt.visible = not opts.is_empty(); _hint.text = Touch.say("Choose" if not opts.is_empty() else "E  Next     Esc  Skip")
	if t != "" and not speaks: speaks = false
	_who.text = (me if q.get("w", "") == "You" else str(q.get("w", ""))) if speaks else ""; _who.visible = speaks; var own := Tongue.own(t); var eng := Tongue.english(t); if own == "" and Voice.words(eng) != "": own = Voice.words(eng)
	_show(_own, own); _show(_eng, eng); _eng.add_theme_color_override("font_color", Style.CREAM if own == "" else Color(0.86, 0.84, 0.78)); _bg.visible = speaks or t != "" or not opts.is_empty()
	if speaks or t != "": _left = maxf(_left, 1.3 + eng.length() * 0.062)
	elif _left == 0.0 and opts.is_empty(): _left = 0.05 if not q.has("card") else 3.2
	if speaks and cast.has(q.w):
		var n: Puppet = cast[q.w]; if n.arms == null: _acted.append([n, n.act]); var act: String = q.get("act", ""); n.act = act if act != "" else ("talk" if n.act == "" else n.act)
		_face = Face.on(n.rig); if _face: _face.say(eng, q.get("mood", Face.mood(eng)))
		if _spoke != q.w: _other = _spoke
		_spoke = q.w; if not q.has("cam") and not q.has("wide") and _orbit.is_empty(): _look(q.w, n)
	if t != "" and not q.get("mute", false): _voice(q.get("w", ""), eng)
	if q.has("near") and cast.has(q.near): _look(q.near, cast[q.near], "close")
	if q.has("wide"): _wide()
	if q.has("cam"): var c: Array = q.cam; _orbit = []; _tie = null; _cam = [origin * (c[0] as Vector3), origin * (c[1] as Vector3), float(c[2]) if c.size() > 2 else 45.0, origin * (c[3] as Vector3) if c.size() > 3 else origin * (c[0] as Vector3)]; _cam_t = 0.0; _cam_T = maxf(_left, 2.0); _cam[0] = _open(_cam[1], _cam[0]); _cam[3] = _open(_cam[1], _cam[3]); _shoot()
	if q.has("f"): q.f.call()
func _voice(w: String, eng: String) -> void:
	var n: Puppet = cast.get(w); var f: bool = n.woman if n else w in ["Yalini", "Amma", "Nila"]; var own := Voice.tamil(eng, f); if own: Voice._play(own, n.seed_ if n else absi(hash(w)) % 97, 1.0, true); return
	if w == "You" and not f: Voice.me(eng)
	else: Voice.say(eng, n.seed_ if n else 5, f, 1.0, true)
## Nothing that is parked or drives stands in the picture.
func _clear_way() -> void:
	if origin.origin.y > 2000.0: return
	var inv := origin.affine_inverse(); var L: Array = main.vehicles + main.traffic.cars; var q3 := PhysicsShapeQueryParameters3D.new(); var x3 := BoxShape3D.new(); x3.size = Vector3(7, 2, 21); q3.shape = x3; q3.transform = origin * Transform3D(Basis(), Vector3(0, 1.3, 4.5)); q3.collision_mask = 8
	for h in main.player.get_world_3d().direct_space_state.intersect_shape(q3, 32): if not h.collider in L: L.append(h.collider)
	for v in L:
		if not is_instance_valid(v) or v == main.player.vehicle or v in hidden or not v.visible: continue
		var q: Vector3 = inv * v.global_position; if absf(q.x) < 3.6 and q.z > -6.0 and q.z < 15.0: v.set_meta("was", true); v.visible = false; hidden.append(v)
## A place for the camera that sees the point: nearer where a wall stands between.
func _open(to: Vector3, p: Vector3) -> Vector3:
	for k in 8: if main.film.clear_(to, to + (p - to) * (1.0 - k * 0.11) * 1.06): return to + (p - to) * (1.0 - k * 0.11)
	return p
## An open piece of street near a point, with room to walk ahead (z) and for the camera at both sides. The street runs along z.
static func open_spot(m: Node, near_: Vector3, ahead := 12.0, side := 3.5, reach := 70.0, pull := 0.03) -> Transform3D:
	var P := World.P; var best := Transform3D(Basis(), near_); var bs := -INF; var F: Film = m.film
	for i in 48:
		var a := i * 2.399; var q := near_ + Vector3(cos(a), 0, sin(a)) * reach * sqrt(i / 48.0); var b := P.nearest(q, 8, 2); if b[0] < 0 or P.ebridge(b[0]) or P.ewidth(b[0]) < 5.0: continue
		for sd in [1.0, -1.0]:
			var c := P.roadside(q, sd, -1.1); var t: Vector3 = (P.along(b[0], b[1])[1] as Vector3).normalized(); c.y = World.ground(c); var y := World.surface(c, 2.0, 2.0); if y != INF and absf(y - c.y) > 0.5: continue
			if y != INF: c.y = y
			var r := Vector3(t.z, 0, -t.x); var up := Vector3.UP * 1.2; var s := -c.distance_to(near_) * pull
			for z in [0.0, 0.35, 0.7, 1.0]:
				var at: Vector3 = c + t * ahead * z + up; s += 2.0 if F.clear_(c + up, at) else -2.0
				for x in [-1.0, 1.0]: s += 0.8 if F.clear_(at, at + r * side * x) else 0.0
			if s > bs: bs = s; best = Transform3D(Basis(Vector3.UP, atan2(t.x, t.z)), c)
	return best
## Both walk together until they stand close, then the arms go round.
func _hug(a: Puppet, b: Puppet) -> void:
	var m := (a.global_position + b.global_position) * 0.5; var d := ((b.global_position - a.global_position) * Vector3(1, 0, 1)).normalized(); a.go = m - d * 0.155; b.go = m + d * 0.155; a.pace = 0.9; b.pace = 0.9; a.see = b; b.see = a; a.act = ""; b.act = ""
	var t := create_tween(); t.tween_interval(maxf(0.05, a.global_position.distance_to(b.global_position) * 0.5 / 0.9 - 0.45)); t.tween_callback(func(): if is_instance_valid(a) and is_instance_valid(b): a.arms = b; b.arms = a)
	_orbit = [a, b, _free_arc(m + Vector3.UP * 1.35, d)]; _cam_t = 0.0
func _free_arc(c: Vector3, along := Vector3.ZERO) -> float:      # where the camera can go round for a while without a wall in between
	var best := 0.0; var bn := -1.0
	for k in 12:
		var a := TAU * k / 12.0; var n := -2.5 * absf(along.dot(Vector3(sin(a + 0.35), 0, cos(a + 0.35)))); for j in 5: if main.film.clear_(c, c + Vector3(sin(a + j * 0.2), 0.12, cos(a + j * 0.2)) * 2.0): n += 1.0
		if n > bn: bn = n; best = a
	return best
## Somebody else stands before the lens, or so near to it that the picture is all shirt.
func _in_way(p: Vector3, to: Vector3, n: Node3D, over: Node3D) -> bool:
	var a := Vector2(p.x, p.z); var b := Vector2(to.x, to.z)
	for k in cast:
		var c: Node3D = cast[k]; if c == n or not c.rig.visible or absf(c.global_position.y - p.y) > 3.0: continue
		var q := Vector2(c.global_position.x, c.global_position.z); var bad := q.distance_to(a) < 0.62 if c == over else q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b)) < 0.36
		if bad: return true
	return false
func _wide() -> void:
	var m := Vector3.ZERO; var n := 0; for k in cast: if cast[k].rig.visible: m += cast[k].global_position; n += 1
	m = m / maxf(1, n) + Vector3.UP * 1.1; _orbit = []; var a := _free_arc(m) + 0.4; var r := 3.6; while r > 1.6 and not main.film.clear_(m, m + Vector3(sin(a), 0.28, cos(a)) * r): r -= 0.4
	_tie = null; _cam = [m + Vector3(sin(a), 0.28, cos(a)) * r, m, 48.0, m + Vector3(sin(a + 0.12), 0.26, cos(a + 0.12)) * r * 0.94]; _cam_t = 0.0; _cam_T = 7.0; _shoot()
func _look(w: String, n: Node3D, only := "") -> void:
	var o: Node3D = cast.get(_other) if _other != w else null
	if o == null or not o.rig.visible: o = null; var bd := 6.0; for k in cast: if k != w and cast[k].rig.visible: var d: float = cast[k].global_position.distance_to(n.global_position); if d < bd: bd = d; o = cast[k]
	var b := Film.eyes(n); var f := Vector3(sin(n.yaw), 0, cos(n.yaw)); var a := Film.eyes(o) if o else b + f * 1.5; var d := (b - a) * Vector3(1, 0, 1); if d.length() < 0.3: d = -f
	d = d.normalized(); var s := Vector3(-d.z, 0, d.x); var F: Film = main.film; _cuts += 1; _orbit = []
	if n is Puppet and n.lie > 0.5:      # somebody who lies: from above, past the shoulder
		var h: Vector3 = n.global_position - f * 1.45 + Vector3.UP * 0.25; var w1 := Vector3(f.z, 0, -f.x)
		for sd in [_side, -_side]:
			var p: Vector3 = h + f * 0.85 + w1 * sd * 0.75 + Vector3.UP * 1.0
			if _in_way(p, h, n, null) and sd == _side: continue
			_cam = [p, h, 40.0, p + (h - p).normalized() * 0.14]; _tie = null; _tie_at = n.global_position; _cam_t = 0.0; _cam_T = 6.0; _shoot(); return
	for kind in ([["over", "close", "side"], ["close", "side", "over"], ["side", "over", "close"]][_cuts % 3] if only == "" else [only]) + ["near", "far"]:
		if kind == "over" and o == null: continue
		for sd in [_side, -_side]:
			var p := Vector3.ZERO; var to := b; var fv := 40.0
			match kind:
				"over": p = a - d * 0.85 + s * sd * 0.5 + Vector3.UP * 0.1; fv = 40
				"close": p = b - d * 1.25 + s * sd * 0.42; fv = 34
				"side": p = (a + b) * 0.5 + s * sd * maxf(2.1, a.distance_to(b) * 1.2); to = (a + b) * 0.5 - Vector3.UP * 0.14; fv = 46
				"near": p = b - d * 0.85 + s * sd * 0.25; fv = 46
				"far": p = (a + b) * 0.5 + s * sd * 3.4 + Vector3.UP * 1.0; to = (a + b) * 0.5; fv = 44
			if not F.clear_(to, p) or _in_way(p, to, n, o if kind == "over" else null): continue
			_cam = [p, to, fv, p + (to - p).normalized() * 0.16]; _tie = n if n is Puppet and n.go != Vector3.INF else null; _tie_at = n.global_position; _cam_t = 0.0; _cam_T = 6.0; _shoot(); return
func _shoot() -> void:
	if not _orbit.is_empty() and is_instance_valid(_orbit[0]) and is_instance_valid(_orbit[1]):
		var c: Vector3 = (_orbit[0].global_position + _orbit[1].global_position) * 0.5 + Vector3.UP * 1.36; var a: float = _orbit[2] + minf(_cam_t * 0.13, 0.8); var r := lerpf(2.3, 1.45, smoothstep(0.0, 1.0, _cam_t / 4.0)); while r > 0.8 and not main.film.clear_(c, c + Vector3(sin(a), 0.10, cos(a)) * r): r -= 0.2
		var p := c + Vector3(sin(a), 0.10, cos(a)) * r; main.film.shot(Transform3D(Basis.looking_at(c - p, Vector3.UP), p), 42.0, 9999.0, "stage"); return
	if _cam.is_empty(): return
	var off := _tie.global_position - _tie_at if is_instance_valid(_tie) else Vector3.ZERO; var q: Vector3 = (_cam[0] as Vector3).lerp(_cam[3], smoothstep(0.0, 1.0, clampf(_cam_t / _cam_T, 0, 1))) + off; var d: Vector3 = _cam[1] + off - q; if d.length() < 0.05: return
	main.film.shot(Transform3D(Basis.looking_at(d, Vector3.UP if absf(d.normalized().y) < 0.98 else Vector3.BACK), q), _cam[2], 9999.0, "stage")
func _process(dt: float) -> void:
	_pic.modulate.a = move_toward(_pic.modulate.a, _pic_in, dt * 1.6); if _pic.modulate.a > 0.0: _pic.scale += Vector2.ONE * dt * 0.012
	if cast.has("You") and not _gone.has("You") and not cast.You.rig.visible: cast.You.rig.show()      # the view out of the own eyes hides the own body: not in a film
	_age += dt; _cam_t += dt; GameInput.enabled = false; _dark = move_toward(_dark, _to_dark, dt * 1.6); _veil.color.a = _dark; _shoot(); main.film.k = 1.0; var x: Transform3D = main.film._x; _key.global_position = x * Vector3(0.9, 0.55, 0.2); _key.light_energy = lerpf(_key.light_energy, 0.5 + 1.1 * World.night if not DayNight.indoors else 0.35, 0.2)
	if not _bond.is_empty(): _bond_t += dt; _heart.queue_redraw(); if _bond_t > 5.5: _bond = []; _heart.queue_redraw()
	if _age < 0.25: return
	if not opts.is_empty():
		for k in opts.size():
			var a := "opt%d" % (k + 1); if Input.is_action_just_pressed(a) or GameInput.virtual.has(a + "!"): GameInput.virtual.erase(a + "!"); choose(k); return
		return
	if Input.is_action_just_pressed("pause") or GameInput.virtual.has("pause!"): GameInput.virtual.erase("pause!"); skip()
	elif _pressed(): next()
	elif auto and _age > _left and not (cast.values().any(func(c): return is_instance_valid(c) and c.go != Vector3.INF) and _age < 12.0 and _line(lines[i]).get("wait", false)): next()
func choose(k: int) -> void:
	var r = opts[k][1]; Sfx.play("click", -10); if r is Callable: r = r.call()
	var add: Array = r if r is Array else []; lines = lines.slice(0, i + 1) + add + lines.slice(i + 1); next()
func skip() -> void:
	while i + 1 < lines.size():
		var q := _line(lines[i + 1]); if q.has("opts"): next(); return
		i += 1; if q.has("f"): q.f.call()
		if q.has("music"): tune = q.music[0]; loud = q.music[1]
	i = lines.size(); _end()
func _end() -> void:
	if TalkScene.on != self: return
	if _was_hour >= 0.0: GameState.hour = _was_hour; main.sky.update()
	for n in hidden: if is_instance_valid(n): n.visible = n.get_meta("was", true)
	_acted.clear(); var P: Player = main.player; P.rig.own = {}; P.rig.act = ""; P.rig.sit = 0.0; P.rig.down = 0.0; P.rig.position = Vector3.ZERO; P.rig.hold(""); P.rig.show()
	for k in cast: if is_instance_valid(cast[k]): cast[k].queue_free()
	_key.queue_free()
	cast = {}; P.set_physics_process(true); P.set_process(true); P.velocity = Vector3.ZERO; P.reset_physics_interpolation(); P.cam.yaw = P.heading + PI; P.cam.snap(); tune = ""; main.film.force = false; Voice.story = false; main.film.k = 0.0; super()
## The bond between two people: a heart that fills.
func _draw_heart() -> void:
	if _bond.is_empty(): return
	var c := _heart; var a := clampf(minf(_bond_t * 2.0, (5.5 - _bond_t) * 2.0), 0.0, 1.0); var v := lerpf(_bond[1], _bond[2], smoothstep(0.0, 1.0, clampf((_bond_t - 0.6) / 1.6, 0, 1))); var o := Vector2(c.size.x / 2 - 190, 96); var up: bool = _bond[2] >= _bond[1]
	c.draw_style_box(Style.box(Color(Style.INK, 0.72 * a), 12), Rect2(o, Vector2(380, 74))); var h := o + Vector2(40, 36); var k := 1.0 + 0.10 * sin(_bond_t * 6.0) * float(up); var R := Color(0.92, 0.16, 0.30, a) if up else Color(0.45, 0.45, 0.50, a)
	c.draw_circle(h + Vector2(-7, -5) * k, 9.0 * k, R); c.draw_circle(h + Vector2(7, -5) * k, 9.0 * k, R); c.draw_colored_polygon(PackedVector2Array([h + Vector2(-15.2, -1) * k, h + Vector2(15.2, -1) * k, h + Vector2(0, 17) * k]), R)
	var f := Style.font(false, 700); c.draw_string(f, o + Vector2(76, 30), "%s   %s" % [_bond[0], bond_word(v)], HORIZONTAL_ALIGNMENT_LEFT, 296, 19, Color(1, 1, 1, a)); c.draw_rect(Rect2(o + Vector2(76, 44), Vector2(280, 9)), Color(1, 1, 1, 0.18 * a)); c.draw_rect(Rect2(o + Vector2(76, 44), Vector2(280 * v, 9)), R)
static func bond_word(v: float) -> String: return ["Just met", "Getting to know each other", "Good friends", "In love", "Two hearts, one home"][clampi(int(v * 5.0), 0, 4)]
