class_name Finds extends Node3D
## What lies about: a coin, a note, now and then a purse. It glitters, and walking up to it is enough.
## And boxes and sacks at the side of the street, where one may look inside once: mostly nothing, sometimes a ball, a present, gold, rounds for a gun.
const MANY := 5                      # so many things lie round the player
const BOXES := 2
const DAY_CAP := 260                 # rupees a day from the ground, no more: it must not become a trade
const FAR := 110.0
const INSIDE := [["", 34], ["money", 18], ["ball", 12], ["toycar", 7], ["teddy", 6], ["comics", 6], ["ammo_9", 6], ["g_coin", 6], ["g_ring", 5]]
const EMPTY := ["Old newspapers, and a cricket who lives here.", "Somebody was here before you.", "One left slipper. Only the left one.", "Dust. And a smell of oranges."]
const SHINE := "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
varying flat float seed;
void vertex() { seed = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.99, 78.23))) * 437.5) * 6.28; MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment() { vec2 p = UV * 2.0 - 1.0; float t = TIME * 2.1 + seed; float a = 0.35 + 0.65 * pow(abs(sin(t)), 3.0); float s = max(0.0, 1.0 - abs(p.x)) * exp(-abs(p.y) * 26.0) + max(0.0, 1.0 - abs(p.y)) * exp(-abs(p.x) * 26.0); float g = exp(-dot(p, p) * 9.0); ALBEDO = vec3(1.0, 0.84, 0.42) * (s * a * 1.7 + g * 0.55) * (1.0 - smoothstep(0.7, 1.0, length(p))); }"
var main: Node
var auto := true
var things: Array = []               # [node, kind, worth]
var boxes: Array = []                # [node, spot, looked]
var _t := 3.0
var _r := RandomNumberGenerator.new()
static var _m := {}
static var _shine: ShaderMaterial
func _ready() -> void: _r.randomize()
func arrive() -> void: clear(); _t = 2.0
func clear() -> void:
	for q in things: if is_instance_valid(q[0]): q[0].queue_free()
	for q in boxes: if is_instance_valid(q[0]): q[0].queue_free()
	things.clear(); boxes.clear()
static func book() -> Dictionary: var B: Dictionary = GameState.more.get_or_add("finds", {"day": GameState.day, "got": 0}); return _day(B)
static func _day(B: Dictionary) -> Dictionary:
	if int(B.day) != GameState.day: B.day = GameState.day; B.got = 0
	return B
static func shape(k: String) -> ArrayMesh:
	if _m.has(k): return _m[k]
	var b := MeshBuilder.new()
	match k:
		"coin": for i in 3: b.lathe("metal", Vector3([0.0, 0.035, -0.02][i], 0.002 + i * 0.0035, [0.0, 0.02, 0.04][i]), [Vector2(0, 0), Vector2(0.022, 0), Vector2(0.022, 0.0035), Vector2(0, 0.0035)], 16, [Color(0.86, 0.66, 0.24), Color(0.80, 0.80, 0.82), Color(0.86, 0.66, 0.24)][i])
		"note": for i in 6: var x := -0.075 + i * 0.025; var y0 := 0.006 + 0.012 * sin(i * 1.3); var y1 := 0.006 + 0.012 * sin((i + 1) * 1.3); b.quad("cloth", Vector3(x, y0, 0.034), Vector3(x + 0.025, y1, 0.034), Vector3(x + 0.025, y1 + 0.004, -0.034), Vector3(x, y0 + 0.004, -0.034), Color(0.50, 0.36, 0.66) if i != 2 else Color(0.80, 0.76, 0.86))
		"purse": b.box("cloth", Vector3(0, 0.016, 0), Vector3(0.13, 0.026, 0.095), Color(0.30, 0.15, 0.08), "fblrt"); b.box("cloth", Vector3(0, 0.031, 0.02), Vector3(0.115, 0.004, 0.012), Color(0.50, 0.30, 0.16), "fblrt")
		"box":
			b.box("cloth", Vector3(0, 0.19, 0), Vector3(0.56, 0.38, 0.40), Color(0.62, 0.45, 0.27), "fblr"); b.box("cloth", Vector3(0, 0.34, 0), Vector3(0.53, 0.01, 0.37), Color(0.16, 0.10, 0.06), "t"); for s in [-1, 1]: b.xf = Transform3D(Basis(Vector3.RIGHT, s * 0.75), Vector3(0, 0.38, s * 0.20)); b.box("cloth", Vector3(0, 0, s * 0.09), Vector3(0.56, 0.008, 0.18), Color(0.68, 0.50, 0.31), "tdfblr")
			b.xf = Transform3D(Basis(Vector3.UP, 0.5), Vector3(0.50, 0, 0.05)); b.lathe("cloth", Vector3.ZERO, [Vector2(0, 0), Vector2(0.20, 0.0), Vector2(0.24, 0.14), Vector2(0.20, 0.34), Vector2(0.07, 0.42), Vector2(0.10, 0.50), Vector2(0, 0.50)], 12, Color(0.72, 0.64, 0.48)); b.xf = Transform3D()
	_m[k] = b.commit(); return _m[k]
func _glitter(n: Node3D, h: float, size: float) -> void:
	if _shine == null: _shine = ShaderMaterial.new(); var s := Shader.new(); s.code = SHINE; _shine.shader = s
	var q := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2.ONE * size; q.mesh = m; q.material_override = _shine; q.position.y = h; q.visibility_range_end = 45.0; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(q)
func lay(k: String, worth: int, at: Vector3) -> Node3D:
	var n := MeshInstance3D.new(); n.mesh = shape(k); n.visibility_range_end = 50.0; add_child(n); n.global_position = at + Vector3.UP * 0.012; n.rotation.y = _r.randf() * TAU; n.scale = Vector3.ONE * (1.7 if k != "purse" else 1.3); _glitter(n, 0.12, 0.40); things.append([n, k, worth]); return n
## Free ground beside a street, not in the middle of the traffic and not in a house.
func _place(P: Vector3, near_: float, far_: float, off: float) -> Vector3:
	for i in 12:
		var a := _r.randf() * TAU; var q := World.P.roadside(P + Vector3(cos(a), 0, sin(a)) * _r.randf_range(near_, far_), 1.0 if i % 2 else -1.0, off + _r.randf_range(0.0, 0.5)); if q.distance_to(P) < near_ * 0.8 or World.P.on_road(q, 0.1) or q.y < 0.8 and World.P.sea: continue
		if Nav.at(World.P, q) >= 0 or Nav.at(World.P, q + Vector3(0.6, 0, 0)) >= 0 or Nav.at(World.P, q - Vector3(0.6, 0, 0)) >= 0 or absf(World.P.height(q.x + 0.6, q.z) - World.P.height(q.x, q.z)) > 0.2: continue
		var y := World.surface(q + Vector3.UP * 0.3, 0.3, 1.5); if y != INF and absf(y - q.y) < 0.35: return Vector3(q.x, y, q.z)
	return Vector3.INF
func _more(P: Vector3) -> void:
	if things.size() < MANY and int(book().got) < DAY_CAP:
		var at := _place(P, 14.0, 70.0, 0.7); var x := _r.randf()
		if at == Vector3.INF: pass
		elif x < 0.60: lay("coin", _r.randi_range(2, 12), at)
		elif x < 0.94: lay("note", [20, 20, 50, 50, 100][_r.randi() % 5], at)
		else: lay("purse", _r.randi_range(24, 70) * 10, at)
	if boxes.size() < BOXES:
		var at := _place(P, 22.0, 80.0, 1.5); if at != Vector3.INF: box(at)
func box(at: Vector3) -> Array:
	var n := MeshInstance3D.new(); n.mesh = shape("box"); n.visibility_range_end = 90.0; add_child(n); n.global_position = at; n.rotation.y = _r.randf() * TAU; var s := Fair.Spot.new(); s.label = "Look inside"; n.add_child(s); s.position = Vector3(0, 0.5, 0); var q := [n, s, false]; s.f = look.bind(q); boxes.append(q); return q
func look(q: Array, sure := "?") -> void:
	if q[2] or main.life.busy.size() > 0: return
	var n: Node3D = q[0]; var d: Vector3 = n.global_position - main.player.global_position
	main.life._do("kneel", 1.6, _open.bind(q, sure), Vector3.INF, atan2(d.x, d.z), "Looking through old things")
func _open(q: Array, sure: String) -> void:
	q[2] = true; if is_instance_valid(q[1]): q[1].queue_free()
	_inside(sure)
func _inside(sure: String) -> void:
	GameState.count("search"); var k := sure
	if k == "?":
		var sum := 0; for z in INSIDE: sum += z[1]
		var x := _r.randi() % sum; for z in INSIDE: x -= z[1]; if x < 0: k = z[0]; break
	if k == "money" and int(book().got) >= DAY_CAP: k = ""
	if k == "": Sfx.play("step1", -10); GameState.toast.emit("Nothing", EMPTY[_r.randi() % EMPTY.size()]); return
	if k == "money": _take(_r.randi_range(2, 9) * 10, "Between the papers"); return
	Goods.give(k); Sfx.play("complete", -8); GameState.toast.emit("You found something", "%s. It is in your bag." % Goods.info(k).get("n", k))
func _take(n: int, title: String) -> void:
	var B := book(); n = mini(n, maxi(0, DAY_CAP - int(B.got))); B.got = int(B.got) + n; GameState.coins += n; Sfx.play("coin", -8, _r.randf_range(0.95, 1.1)); GameState.count("found"); GameState.toast.emit("₹%d" % n, title)
func _purse(worth: int) -> void:
	main.life.ask("A purse", "₹%d, a bus pass, and a photo of two children. The address is on a paper." % worth, [["Bring it back to the address", func(): main.life.close(); Deeds.add(3); GameState.count("honest"); GameState.coins += worth / 10; Sfx.play("complete", -8); GameState.toast.emit("\"God bless you!\"", "They count it twice, and give you ₹%d and a banana. People will talk well of you." % (worth / 10))], ["Keep the money", func(): main.life.close(); Deeds.add(-2); _take(worth, "The photo looks at you for a while.")]])
func _process(dt: float) -> void:
	if main.state != main.PLAY or not World.P: return
	var P: Vector3 = main.player.global_position; visible = main.life.room == null; if not visible: return
	if main.player.vehicle == null and main.player.air == null: for q in things.duplicate(): if (q[0] as Node3D).global_position.distance_to(P) < 1.15: _pick(q); break
	_t -= dt; if _t > 0: return
	_t = 1.5; for L in [things, boxes]: for q in L.duplicate(): if (q[0] as Node3D).global_position.distance_to(P) > FAR: q[0].queue_free(); L.erase(q)
	if auto and main.player.air == null and not World.P.head.kind in ["ruins", "island"]: _more(P)
func _pick(q: Array) -> void:
	if main.life.busy.size() > 0 or main.life.asking(): return
	things.erase(q); q[0].queue_free(); main.player.rig.play("pick", 0.5); if q[1] == "purse": _purse(q[2])
	else: _take(q[2], "Lay on the ground" if q[1] == "note" else "Coins on the ground")
