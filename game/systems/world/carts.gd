class_name Carts extends Node
## Fruit carts on the footpaths. A vehicle, a hard kick, somebody running into it at full speed or a falling body tips one over: the fruit rolls down the street.
## The fruit is moved by a few lines of our own (fall, bounce, roll with the slope) and drawn in one go, so that it costs a weak laptop almost nothing.
const MOST := 3
const NEAR := 95.0
const N := 72
var main: Node
var live := {}                     # street number -> cart
var gone := {}                     # street number -> the day it was tipped over
var _t := 1.0
class Cart extends Fair.Site:
	var main: Node; var yaw := 0.0; var down := false; var top := Node3D.new(); var body: Frame; var seller: Interior.Person; var mm := MultiMesh.new(); var pos := PackedVector3Array(); var vel := PackedVector3Array(); var rest := 0.0; var _side := Vector3.RIGHT; var _tip := 0.0; var _wob := 0.0; var paid := false; var _look := 0
	func _process(dt: float) -> void:
		super(dt); _look += 1
		if _wob > 0: _wob = maxf(0.0, _wob - dt * 1.6); top.rotation.z = sin(_wob * 22.0) * 0.035 * _wob
		if not down:
			if visible and fair.main.player.global_position.distance_squared_to(global_position) < 3600: _watch(dt)
			return
		if _tip < 1.0: _tip = minf(1.0, _tip + dt * 2.1); var ax := Vector3.UP.cross(_side).normalized(); var a := _tip * _tip * 1.42; var ed := _side * 0.48; top.transform = Transform3D(Basis(ax, a), ed - Basis(ax, a) * ed + Vector3.UP * 0.02)
		if rest < 9.0: rest += dt; _roll(minf(dt, 0.05))
	## Who touches it? Vehicles of the player and of the street, a runner, a body thrown against it.
	func _watch(_dt: float) -> void:
		var P: Player = fair.main.player; var B := Basis(Vector3.UP, yaw).inverse()
		if P.vehicle: _touch(P.vehicle, P.vehicle.size, absf(P.vehicle.speed), Vector3(sin(P.vehicle.rotation.y), 0, cos(P.vehicle.rotation.y)) * signf(P.vehicle.speed))
		elif P.pace() > 6.2: var q := B * (P.global_position - global_position); if absf(q.x) < 1.42 and absf(q.z) < 0.95 and absf(q.y) < 1.5: tip(Vector3(P.velocity.x, 0, P.velocity.z).normalized(), P.pace() * 0.55, true)
		if down or _look % 4: return
		for n in fair.main.traffic.people:
			if not is_instance_valid(n) or n.global_position.distance_squared_to(global_position) > 5.0: continue
			var at: Vector3 = n.rig.rag.pelvis() if n.rig.rag else n.global_position; var q := B * (at - global_position)
			if (n.rig.rag or n.state == "down") and absf(q.x) < 1.25 and absf(q.z) < 0.85: tip(Vector3(global_position.x - at.x, 0, global_position.z - at.z).normalized() if q.length() > 0.2 else Basis(Vector3.UP, yaw).z, 2.6, true); return
	func _touch(v: Node3D, size: Vector3, sp: float, dir: Vector3) -> void:
		if sp < 1.6 or v.global_position.distance_squared_to(global_position) > 64.0: return
		var q := v.global_transform.affine_inverse() * global_position; var ex := absf(sin(yaw - v.global_rotation.y)); if absf(q.y) > 1.6: return
		if absf(q.x) < size.x / 2 + lerpf(0.95, 0.48, ex) and absf(q.z) < size.z / 2 + lerpf(0.48, 0.95, ex) + 0.15: tip(dir, sp, true); if v is Vehicle and sp > 3.0: v.speed *= 0.86; Sfx.play("hit", 0, 0.45)
	func tip(dir: Vector3, v: float, mine: bool) -> void:
		if down: return
		down = true; rest = 0.0; body.collision_layer = 0; var B := Basis(Vector3.UP, yaw); var l := B.inverse() * dir; _side = Vector3(0, 0, 1.0 if l.z >= 0 else -1.0); var k := clampf(v, 1.5, 11.0)
		for i in N: var o := B * pos[i]; pos[i] = o; vel[i] = (dir * k * randf_range(0.12, 0.6) + (B * _side) * randf_range(0.4, 1.6) + Vector3(randf_range(-1, 1), randf_range(0.8, 2.4), randf_range(-1, 1)) * (0.6 + k * 0.08))
		(get_node("fruit") as Node3D).rotation.y = 0.0; Sfx.play("hit", -2, 0.55)
		for n in fair.main.traffic.people: if is_instance_valid(n): n.scare(global_position, 7.0)
		if seller: seller.act = "wave"; seller.position += (B * -_side) * 0.25; bub = Bubble.on(seller, 2.05); call_ = "My fruit! My whole day's work!|Who pays for this?|Look where you go!"; _t = 0.1
		if mine: fair.main.carts.gone[get_meta("e", -1)] = GameState.day; var sp := Fair.Spot.new(); sp.label = "Pay for the fruit ₹300"; sp.f = _pay; sp.position = seller.position + Vector3.UP * 0.1 if seller else Vector3.ZERO; sp.name = "pay"; add_child(sp); var b := get_node_or_null("buy"); if b: b.queue_free()
	func _pay() -> void:
		if paid: return
		if not fair.main.life.pay(300, "Fruit cart"): return
		paid = true; Deeds.add(2); call_ = "Thank you. Not everybody comes back.|God bless you."; _t = 0.1; seller.act = ""; get_node("pay").queue_free(); GameState.toast.emit("Fruit seller", "Paid. The seller will be back tomorrow.")
	func _roll(dt: float) -> void:
		var o := global_position; var P: Player = fair.main.player
		for i in N:
			var p := pos[i]; var v := vel[i]; if v == Vector3.ZERO: continue
			v.y -= 9.8 * dt; p += v * dt; var w := o + p; var g := World.P.height(w.x, w.z) - o.y + 0.055
			if p.y < g:
				p.y = g; if v.y < -0.9: v.y *= -0.32
				else: v.y = 0.0
				var e := 0.4; var sl := Vector3(World.P.height(w.x - e, w.z) - World.P.height(w.x + e, w.z), 0, World.P.height(w.x, w.z - e) - World.P.height(w.x, w.z + e)) / (2.0 * e); v += sl * 7.0 * dt; var f := Vector3(v.x, 0, v.z); f = f.move_toward(Vector3.ZERO, (1.1 + (i % 5) * 0.35) * dt); v.x = f.x; v.z = f.z
				if (i + _look) % 6 == 0 and f != Vector3.ZERO and Nav.at(World.P, w + f.normalized() * 0.15) >= 0: v.x *= -0.4; v.z *= -0.4      # a house wall
				if (P.global_position - w).length_squared() < 0.12: v += (w - P.global_position).normalized() * 1.2 * Vector3(1, 0, 1)
				if rest > 1.5 and f.length() < 0.06 and absf(v.y) < 0.1: v = Vector3.ZERO
			pos[i] = p; vel[i] = v; mm.set_instance_transform(i, Transform3D(Basis(Vector3(0.3, 0.2, 1).normalized(), p.x * 14.0), p))
class Frame extends StaticBody3D:
	var c: Cart
	func on_punched(by: Node, power: float, last: bool) -> void:
		var d: Vector3 = (global_position - by.global_position) * Vector3(1, 0, 1); if last and power > 1.2: c.tip(d.normalized(), 3.2, true)
		else: c._wob = 1.0
static var _meshes := {}
static var _ball: SphereMesh
static func _shape(col: int, fair: Fair) -> Mesh:
	if _meshes.has(col): return _meshes[col]
	var b := MeshBuilder.new(); StandCrowd.cart(b, [Color(0.78, 0.10, 0.09), Color(0.10, 0.34, 0.62), Color(0.12, 0.45, 0.22)][col]); _meshes[col] = b.commit(); return _meshes[col]
## One cart at a point of the ground, its long side along the street, the seller behind it.
static func make(m: Node, at: Vector3, yaw_: float, e: int, seed_: int, later := false) -> Cart:
	var c := Cart.new(); var F: Fair = m.fair; c.main = m; c.fair = F; c.kind = "cart"; c.r = 2.0; c.yaw = yaw_; c.set_meta("e", e); c.process_mode = Node.PROCESS_MODE_PAUSABLE; c.position = at; F.add_child(c); var B := Basis(Vector3.UP, yaw_); var r := RandomNumberGenerator.new(); r.seed = seed_
	var hold := Node3D.new(); hold.rotation.y = yaw_; c.add_child(hold); hold.add_child(c.top); var mi := MeshInstance3D.new(); mi.mesh = _shape(seed_ % 3, F); mi.visibility_range_end = 130; c.top.add_child(mi)
	if not _ball: _ball = SphereMesh.new(); _ball.radius = 0.056; _ball.height = 0.108; _ball.radial_segments = 10; _ball.rings = 5; var mt := StandardMaterial3D.new(); mt.vertex_color_use_as_albedo = true; mt.vertex_color_is_srgb = true; mt.roughness = 0.42; _ball.material = mt
	c.mm.transform_format = MultiMesh.TRANSFORM_3D; c.mm.use_colors = true; c.mm.mesh = _ball; c.mm.instance_count = N; var cols := [Color(0.80, 0.12, 0.08), Color(0.95, 0.52, 0.07), Color(0.46, 0.62, 0.18), Color(0.93, 0.70, 0.14)]; c.pos.resize(N); c.vel.resize(N); c.vel.fill(Vector3.ZERO)
	for i in N:
		var k := i / 18; var j := i % 18; var p := Vector3(-0.72 + k * 0.46 + (j % 4) * 0.107, 0.90, -0.25 + (j / 4) * 0.125) if j < 12 else Vector3(-0.665 + k * 0.46 + ((j - 12) % 3) * 0.107, 0.985, -0.19 + ((j - 12) / 3) * 0.125); p += Vector3(r.randf_range(-0.006, 0.006), 0, r.randf_range(-0.006, 0.006)); c.pos[i] = p; c.mm.set_instance_transform(i, Transform3D(Basis(Vector3(r.randf(), 1, r.randf()).normalized(), r.randf() * TAU), p)); c.mm.set_instance_color(i, cols[(k + seed_) % 4].lerp(Color(0.95, 0.75, 0.2), r.randf() * 0.16))
	var fr := MultiMeshInstance3D.new(); fr.name = "fruit"; fr.multimesh = c.mm; fr.rotation.y = yaw_; fr.visibility_range_end = 55; fr.custom_aabb = AABB(Vector3(-14, -4, -14), Vector3(28, 9, 28)); fr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.add_child(fr)
	c.body = Frame.new(); c.body.c = c; c.body.collision_layer = 1 | 4; c.body.collision_mask = 0; c.body.rotation.y = yaw_; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(1.9, 1.0, 0.95); cs.shape = bx; cs.position.y = 0.5; c.body.add_child(cs); c.add_child(c.body)
	var sp := Fair.Spot.new(); sp.name = "buy"; sp.label = "Buy fruit"; sp.f = (func(): m.store.open(["grocery"], "Fruit cart")); sp.hours = [6, 22]; sp.position = B * Vector3(0, 0, 1.0); c.add_child(sp)
	if later: _man_later(m, c, seed_)
	else: _man(c, seed_)
	return c
static func _man_later(m: Node, c: Cart, seed_: int) -> void:
	for i in 3: await m.get_tree().process_frame
	if is_instance_valid(c) and not c.is_queued_for_deletion() and not c.down: _man(c, seed_)
static func _man(c: Cart, seed_: int) -> void:
	var v := Basis(Vector3.UP, c.yaw) * Vector3(0.2, 0, -0.98); c.seller = c.fair._man(c, v.x, v.z, c.yaw, ["man_lungi", "woman_sari", "man_veshti", "woman_elder"][seed_ % 4], "wave" if seed_ % 2 else ""); c.fair._voice(c, c.seller, "Apples, oranges, sweet guava!|Fresh fruit, fresh from today!|Come, taste one, no charge!")
func clear() -> void:
	for c in live.values(): if is_instance_valid(c): c.queue_free()
	live.clear(); _spots.clear(); for i in 3: _shape(i, main.fair)
var _spots := {}                   # street number -> its place, or nothing: looked up once
func _process(dt: float) -> void:
	_t -= dt; if _t > 0 or World.P == null or main.player == null or Settings.v.npcs < 1: return
	_t = 0.8; if main.life.room: return
	var P := World.P; var me: Vector3 = main.player.global_position
	for e in live.keys():
		var c = live[e]; if is_instance_valid(c) and not c.is_queued_for_deletion() and c.global_position.distance_to(me) <= NEAR + 45: continue
		if is_instance_valid(c): c.queue_free()
		live.erase(e)
	if live.size() >= MOST: return
	var g := Vector2i(floori(me.x / 50), floori(me.z / 50))
	var near := []; for x in range(-2, 3): for z in range(-2, 3): near.append_array(P.grid.get(g + Vector2i(x, z), PackedInt32Array()))
	var looked := 0
	for e: int in near:
		if live.has(e) or hash(e * 7 + 3) % 100 >= 45 or P.elen[e] < 34 or P.ecls(e) < 2 or P.ecls(e) > 8 or P.ebridge(e) or gone.get(e, -9) == GameState.day: continue
		if not _spots.has(e): looked += 1; if looked > 2: _t = 0.05; return      # two new places per look
		if not _spots.has(e): _spots[e] = spot(P, e)
		var q: Array = _spots[e]; if q.is_empty() or q[0].distance_to(me) > NEAR or q[0].distance_to(me) < 16 or main.traffic._in_view(q[0]): continue
		if live.values().any(func(o): return is_instance_valid(o) and o.global_position.distance_to(q[0]) < 38): continue
		live[e] = make(main, q[0], q[1], e, absi(hash(e)), true); return
## The same place on the same street every day: beside the road, on level free ground.
func spot(P: Place, e: int) -> Array:
	var h := absi(hash(e * 13 + 5)); var s := lerpf(12.0, P.elen[e] - 12.0, (h % 97) / 96.0); var sd := 1.0 if h % 2 else -1.0; var a := P.along(e, s); var t: Vector3 = (a[1] * Vector3(1, 0, 1)).normalized(); var n := t.cross(Vector3.UP) * sd; var p: Vector3 = a[0] + n * (P.ewidth(e) / 2 + 1.5); var C := Civic.near_chunk(P, p); p.y = P.height(p.x, p.z) + (0.15 if P.epaved(e) else 0.02)
	for k in 9: var x: float = [-1.1, 0.0, 1.1][k % 3]; var z: float = [-0.6, 0.6, 1.5][k / 3]; var w := p + t * x + n * z; if Civic.keep(C, w.x, w.z) or Nav.at(P, w) >= 0 or P.on_road(w, 0.35 if z < 0 else 0.6) or absf(P.height(w.x, w.z) - P.height(p.x, p.z)) > 0.22: return []
	var y := atan2(-n.x, -n.z); var W: World3D = main.player.get_world_3d()
	var bx := BoxShape3D.new(); bx.size = Vector3(2.5, 0.8, 2.3); var sq := PhysicsShapeQueryParameters3D.new(); sq.shape = bx; sq.collision_mask = 1 | 8 | 16; sq.transform = Transform3D(Basis(Vector3.UP, y), p + Vector3.UP * 0.85 + n * 0.3); return [] if W.direct_space_state.intersect_shape(sq, 1).size() > 0 else [p, y]
