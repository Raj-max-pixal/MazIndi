class_name BlueMarket extends RiverRun
## Delhi: a green and yellow auto, a police motorbike on each side, and where the market lane begins nothing with wheels gets through.
## Then on foot: under blue covers, between hanging cloths that swing away, past towers of baskets that you pull down behind you,
## and under the cover of a vegetable cart until the two policemen have run on.
const RUN := 5.7                     # how fast they run; you are a little faster when you sprint
const COLS := [Color(0.86, 0.10, 0.34), Color(0.96, 0.66, 0.08), Color(0.10, 0.50, 0.40), Color(0.52, 0.16, 0.56), Color(0.92, 0.36, 0.10), Color(0.12, 0.34, 0.66)]
var B: Bazaar = null
var men: Array = []                  # [rig, metres on your track, stumble, speed]
var foot := PackedVector3Array()     # your way through the lane, a point every half metre
var cloths: Array = []               # [node, angle, turn speed]
var towers: Array = []               # [pieces, place, fallen, how long ago]
var cart: Node3D = null
var _hid := 0.0
var _near_cart := false
var _tug := 0.0
func _init() -> void: shouts = ["Stop the auto!", "Left side, left side!", "You have no licence for this!", "Not into the market! NOT INTO THE MARKET!"]; stats.merge({"cloths": 0, "tripped": 0, "hid": 0, "towers": 0})
func river() -> RiverSteps: return null
func _edge(_p: Vector3) -> bool: return false
func gate(out := 1.0) -> Vector3: return B.to_global(Vector3(0, 0, B.LONG / 2 + 0.6 + out))
func lane(x: float, z: float, up := 0.0) -> Vector3: var p := B.to_global(Vector3(x, 0, z * B.LONG)); var y := World.surface(p + Vector3.UP * 0.4, 0.6, 3.0); p.y = (y if y != INF else World.ground(p)) + up; return p
func _plan() -> void:
	if _planned: return
	_planned = true; var s: Fair.Site = main.fair.site("bazaar"); if s == null: return
	for c in s.get_children(): if c is Bazaar: B = c
	if B == null: return
	# the nearest street that is really joined to the town; some lanes lead nowhere
	var P := World.P; var g := gate(); var top := Vector3.INF; var tried := {}; var home := main.spawn_point() as Vector3
	for i in 60:
		var q := g + Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * i * 2.0; var e := P.nearest(q, 10, 2); if e[0] < 0 or tried.has(e[0]): continue
		tried[e[0]] = true; var t: Vector3 = P.along(e[0], e[1])[0]; if P.route(home, t).size() > 0: top = t; break
	if top == Vector3.INF: return
	var best := PackedVector3Array(); var bl := 0.0
	for i in 18:
		var a := i * 2.39996; var q := top + Vector3(cos(a), 0, sin(a)) * (380.0 + 22.0 * i); if maxf(absf(q.x), absf(q.z)) > P.R - 70.0: continue
		var L := P.route(q, top); var l := 0.0; for k in range(1, L.size()): l += L[k].distance_to(L[k - 1])
		if l > bl and L.size() > 0 and L[-1].distance_to(top) < 70.0: bl = l; best = L
		if bl > 620.0: break
	if bl < 160.0: return
	best.append(top); best.reverse(); way = PackedVector3Array(); var l := 0.0
	for p in best:
		if way.size() > 0 and Vector2(p.x - way[-1].x, p.z - way[-1].z).length() < 1.0: continue
		if way.size() > 0: l += p.distance_to(way[-1])
		way.append(p); if l > 560.0: break
	way.reverse(); len_ = 0.0; for k in range(1, way.size()): len_ += way[k].distance_to(way[k - 1])
func begin(_s: Dictionary) -> void:
	_plan(); if len_ < 1.0: return
	_clear(); var a := at(8.0); var d: Vector3 = a[1]; _set = Node3D.new(); _set.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(_set)
	scooter = Vehicle.make("auto", Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), a[0] + Vector3.UP * 0.15), Color.WHITE); scooter.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(scooter); main.vehicles.append(scooter)
	for i in 2: bikes.append(_bike(i))
	_dress_lane(); st = "wait"; held = 0.0; left = TIME; _t = 0.0; _hid = 0.0; for i in range(26, 0, -1): var p: Vector3 = a[0] - d * i; p.y = World.ground(p); track.append(p)
	for i in 2: _pose(bikes[i], 1.0)
## Blue covers high over the stalls, cloths on a rope across the lane, towers of baskets, and the cart at the far end.
func _dress_lane() -> void:
	cloths.clear(); towers.clear(); var b := MeshBuilder.new(); var L := B.LONG; var o := Node3D.new(); _set.add_child(o); o.global_transform = B.global_transform; var up := func(p: Vector3) -> Vector3: return o.to_local(p)
	for i in 5:
		for sd in [-1.0, 1.0]:
			var z: float = -0.40 + i * 0.20 + sd * 0.04; var c := Color(0.06, 0.24, 0.62).lightened(0.05 * (i % 3)); var A: Vector3 = up.call(lane(sd * 3.6, z - 1.7 / L, 2.75)); var D: Vector3 = up.call(lane(sd * 3.6, z + 1.7 / L, 2.75)); var E: Vector3 = up.call(lane(sd * 1.3, z - 1.6 / L, 2.50)); var F: Vector3 = up.call(lane(sd * 1.3, z + 1.6 / L, 2.50)); var M1 := (A + E) / 2 - Vector3.UP * 0.16; var M2 := (D + F) / 2 - Vector3.UP * 0.16
			for q in [[A, D, M2, M1], [M1, M2, F, E]]: b.quad("cloth", q[0], q[1], q[2], q[3], c); b.quad("cloth", q[3], q[2], q[1], q[0], c.darkened(0.2))
			ShoreNets.bar(b, "wood", up.call(lane(sd * 1.35, z - 1.6 / L)), E, 0.03, Color(0.55, 0.42, 0.26)); ShoreNets.bar(b, "wood", up.call(lane(sd * 1.35, z + 1.6 / L)), F, 0.03, Color(0.55, 0.42, 0.26))
	for i in 4:
		var z := 0.33 - i * 0.21; ShoreNets.bar(b, "wire", up.call(lane(-2.3, z, 2.42)), up.call(lane(2.3, z, 2.42)), 0.01, Color(0.75, 0.72, 0.62))
		for k in 3: var n := Node3D.new(); o.add_child(n); n.position = up.call(lane((k - 1) * 1.12, z, 2.40)); var m := MeshBuilder.new(); _cloth(m, COLS[(i * 3 + k) % 6]); Tales.mesh(n, m, 70.0); cloths.append([n, 0.0, 0.0])
	for i in 3:
		var p := lane([-0.95, 0.95, -0.95][i], [0.21, 0.0, -0.20][i]); var T := []
		for k in 5: var n := Node3D.new(); _set.add_child(n); n.global_position = p + Vector3(0.02 * (k % 2), 0.27 * k, 0); var m := MeshBuilder.new(); m.lathe("fabric", Vector3.ZERO, [Vector2(0, 0.01), Vector2(0.23, 0), Vector2(0.31, 0.24), Vector2(0.33, 0.27), Vector2(0.29, 0.25), Vector2(0, 0.20)], 14, Color(0.72, 0.52, 0.28).darkened(0.08 * (k % 2))); for j in 5: TempleKit._ball(m, Vector3(cos(j * 1.3) * 0.15, 0.25, sin(j * 1.3) * 0.15), Vector3.ONE * 0.085, [Color(0.80, 0.12, 0.08), Color(0.30, 0.50, 0.14), Color(0.93, 0.56, 0.10)][k % 3], 8, "gloss"); Tales.mesh(n, m, 60.0); T.append(n)
		towers.append([T, p, false, 0.0, []])
	cart = Node3D.new(); _set.add_child(cart); cart.global_position = lane(0.9, -0.5 - 1.4 / L); cart.global_rotation.y = B.global_rotation.y; var c := MeshBuilder.new(); var blue := Color(0.05, 0.22, 0.60)
	c.box("wood", Vector3(0, 0.78, 0), Vector3(1.9, 0.08, 1.15), Color(0.45, 0.30, 0.18), "fblrtd"); for x in [-0.8, 0.8]: for z in [-0.45, 0.45]: c.box("wood", Vector3(x, 0.39, z), Vector3(0.07, 0.78, 0.07), Color(0.40, 0.26, 0.15), "fblr")
	for q in [[0.0, 0.62, 0.0, 0.0], [0.0, -0.62, PI, 0.0]]: for k in 8: var x0 := -1.0 + k * 0.25; var w0 := 0.05 * sin(k * 2.1); var w1 := 0.05 * sin((k + 1) * 2.1); var X := c.xf; c.xf = Transform3D(Basis(Vector3.UP, q[2]), Vector3.ZERO); c.quad("cloth", Vector3(x0, 0.05, 0.62 + w0), Vector3(x0 + 0.25, 0.05, 0.62 + w1), Vector3(x0 + 0.25, 0.90, 0.60), Vector3(x0, 0.90, 0.60), blue.lightened(0.04 * (k % 3))); c.xf = X
	for sd in [-1.0, 1.0]: for k in 5: var z0 := -0.60 + k * 0.24; var X := c.xf; c.xf = Transform3D(Basis(Vector3.UP, sd * PI / 2), Vector3.ZERO); c.quad("cloth", Vector3(z0, 0.05, 1.02 + 0.04 * sin(k * 2.0)), Vector3(z0 + 0.24, 0.05, 1.02 + 0.04 * sin(k * 2.0 + 2.0)), Vector3(z0 + 0.24, 0.90, 1.0), Vector3(z0, 0.90, 1.0), blue.lightened(0.04 * (k % 2))); c.xf = X
	for k in 6: for j in 3: c.quad("cloth", Vector3(-1.0 + k / 3.0, 0.90 + _hump(k, j + 1), -0.6 + (j + 1) * 0.4), Vector3(-1.0 + (k + 1) / 3.0, 0.90 + _hump(k + 1, j + 1), -0.6 + (j + 1) * 0.4), Vector3(-1.0 + (k + 1) / 3.0, 0.90 + _hump(k + 1, j), -0.6 + j * 0.4), Vector3(-1.0 + k / 3.0, 0.90 + _hump(k, j), -0.6 + j * 0.4), blue)
	for k in 30: TempleKit._ball(c, Vector3(-0.72 + (k % 10) * 0.16, 1.09 + 0.05 * sin(k * 2.3) - 0.02 * absf(k / 10 - 1), (k / 10 - 1) * 0.17 + 0.03 * sin(k * 3.0)), Vector3(0.085, 0.078, 0.085), [Color(0.80, 0.14, 0.08), Color(0.34, 0.52, 0.16), Color(0.50, 0.14, 0.36), Color(0.92, 0.55, 0.10)][(k / 2) % 4], 8, "gloss")
	for sd in [-1.0, 1.0]:      # two spoked wheels and the handles
		var W := Vector3(0.0, 0.42, sd * 0.72); for k in 14: var a0 := TAU * k / 14; var a1 := TAU * (k + 1) / 14; ShoreNets.bar(c, "wood", W + Vector3(cos(a0), sin(a0), 0) * 0.42, W + Vector3(cos(a1), sin(a1), 0) * 0.42, 0.028, Color(0.34, 0.22, 0.13)); if k % 2 == 0: ShoreNets.bar(c, "wood", W, W + Vector3(cos(a0), sin(a0), 0) * 0.42, 0.016, Color(0.40, 0.26, 0.15))
		ShoreNets.bar(c, "wood", Vector3(0.9, 0.80, sd * 0.42), Vector3(1.75, 0.92, sd * 0.36), 0.025, Color(0.45, 0.30, 0.18))
	Tales.mesh(cart, c, 90.0); var body := Tales.body(cart, 16); Tales.solid(body, Vector3(0, 0.5, 0), Vector3(1.9, 1.0, 1.1)); Tales.mesh(o, b, 120.0)
static func _hump(k: int, j: int) -> float: return 0.0 if k in [0, 6] or j in [0, 3] else 0.16 + 0.05 * sin(k * 2.0 + j)
static func _cloth(m: MeshBuilder, c: Color) -> void:
	for i in 5: for j in 4: var x := -0.5 + j * 0.25; var y := i * 0.34; var h := c if i < 4 else c.lightened(0.35); var q := [_fold(x, y + 0.34), _fold(x + 0.25, y + 0.34), _fold(x + 0.25, y), _fold(x, y)]; m.quad("linen", q[0], q[1], q[2], q[3], h); m.quad("linen", q[1], q[0], q[3], q[2], h)
static func _fold(x: float, y: float) -> Vector3: return Vector3(x, -y, 0.045 * sin(x * 17.0) * minf(1.0, y * 2.0))

# --- the chase -----------------------------------------------------------------------------------------------------------
func tick() -> bool:
	if st != "foot" or not _near_cart or main.player.vehicle: return false
	main.hud.set_prompt(""); main.hud.say_prompt("[E]  Under the blue cover"); if GameInput.just("interact"): duck()
	return true
func step(s: Dictionary, dt: float) -> int:
	if len_ < 1.0: return 1
	if not is_instance_valid(scooter): begin(s); return 0
	var P: Player = main.player; var M: Missions = main.missions; _t += dt; var title: String = M.mission().title; _swing(dt)
	match st:
		"wait":
			M.marker = scooter.global_position; M.objective.emit("Take the green and yellow auto", title)
			if P.vehicle == scooter: st = "run"; Tales.toast("★★★", "One bike on the left, one on the right. To the market, there they cannot follow on wheels!", true); for b in bikes: b.get_node("siren").play()
		"run":
			_ride(dt); left -= dt; var here := scooter.global_position; M.marker = at(len_)[0]; var far := Vector2(M.marker.x - here.x, M.marker.z - here.z).length()
			if track[-1].distance_to(here) > 1.0: var o := track[-1]; var n := int(o.distance_to(here)); for i in n: track.append(o.lerp(here, (i + 1.0) / n))
			_shut -= dt; if _shut <= 0.0: _shut = 0.5; _free(here)
			var near: float = INF; for b in bikes: near = minf(near, b.global_position.distance_to(here))
			var afoot := P.vehicle != scooter; held = held + dt if near < 11.0 and (absf(scooter.speed) < 1.6 or afoot) and far > 42.0 else maxf(0.0, held - dt * 2.0)
			if far < 42.0 and afoot: _on_foot(); return 0
			M.objective.emit("GO, GO! They have you in %.1f" % maxf(0.0, CATCH - held) if held > 0.5 else ("The lane is too narrow. Out of the auto and run!" if far < 30.0 else "To the market    %d m    %d s    ★★★" % [int(far), maxi(0, int(left))]), title)
			if held >= CATCH or left <= 0.0: _caught(s)
		"foot":
			M.marker = cart.global_position; var d := P.global_position.distance_to(cart.global_position); _near_cart = d < 2.4; M.objective.emit("Through the market! The cart with the blue cover    %d m" % int(d) if d > 2.4 else "Under the cover, quickly!", title)
			if foot[-1].distance_to(P.global_position) > 0.5: foot.append(P.global_position)
			for T in towers: if not T[2] and P.global_position.distance_to(T[1]) < 1.25 and P.pace() > 1.5: _topple(T)
			if _chase(dt): _caught(s)
		"hide":
			_hid += dt; P.visible = false; _search(dt); M.objective.emit("Do not breathe. Do not sneeze. Chilli everywhere", title)
			if _hid > 5.0: P.visible = true; stats.hid += 1; stats.done += 1; GameState.count("blue_market"); Tales.toast("They ran past!", "You smell of onions, and of freedom."); st = "done"; return 1
	return 0
func _caught(s: Dictionary) -> void:
	stats.caught += 1; Tales.toast("Caught", "They were laughing, but they held you well. Once more.", true); var P: Player = main.player; if P.vehicle == scooter: P.leave_vehicle()
	P.teleport(at(5.0)[0] + Vector3.UP * 0.2, P.heading); begin(s)
## Both drivers jump off their bikes and run; the second men stay with the engines.
func _on_foot() -> void:
	st = "foot"; held = 0.0; foot.clear(); var P := main.player as Player; var a: Vector3 = bikes[0].global_position; var m := (a + bikes[1].global_position) / 2; var to := P.global_position; if m.distance_to(to) < 7.0: m = to + (m - to + Vector3(0.01, 0, 0)).normalized() * 7.0
	var n := int(m.distance_to(to) / 0.5) + 1; for i in n + 1: var p := m.lerp(to, float(i) / n); p.y = World.ground(p); foot.append(p)
	for i in 2:
		var b := bikes[i]; b.get_node("siren").stop(); _dust[i].emitting = false; (b.get_node("driver") as Node3D).visible = false; var r := CharacterRig.make("man_formal", {"skin": Npc.SKINS[(i * 2 + 1) % 4], "top": Color(0.62, 0.48, 0.28), "bottom": Color(0.52, 0.40, 0.23), "plain": true}); _set.add_child(r); Uniform.cap(r); r.global_position = b.global_position; men.append([r, -2.0 - i * 2.4, 0.0, 0.0])
	Tales.toast("They run too!", "Pull the baskets down behind you.", true)
## They follow your own steps; true when one of them has you.
func _chase(dt: float) -> bool:
	var P: Player = main.player
	for i in men.size():
		var m: Array = men[i]; var r: CharacterRig = m[0]; m[2] = maxf(0.0, m[2] - dt); var want := RUN if m[2] <= 0.0 else 0.9; m[3] = move_toward(m[3], want, dt * (7.0 if want > m[3] else 14.0)); m[1] = minf(m[1] + m[3] * dt * 2.0, foot.size() - 1.0)
		for T in towers: if T[2] and not i in T[4] and r.global_position.distance_to(T[1]) < 1.5: T[4].append(i); m[2] = 1.5; stats.tripped += 1; Sfx.at("hit", r.global_position, -8, 1.3); Bubble.on(r, 2.0).put(["Ayy! Baskets!", "My knee!"][i], 2.0)
		var x := maxf(m[1], 0.0); var k := mini(int(x), foot.size() - 2); var p := foot[k].lerp(foot[k + 1], x - k); var d := (foot[mini(k + 3, foot.size() - 1)] - foot[maxi(k - 1, 0)]) * Vector3(1, 0, 1); var side := d.normalized().cross(Vector3.UP) * (0.35 if i else -0.35); p += side
		var y := World.surface(p + Vector3.UP * 0.5, 0.6, 2.5); p.y = y if y != INF else World.ground(p); r.global_position = r.global_position.lerp(p, 1.0 - exp(-12.0 * dt)); if d.length() > 0.1: r.global_rotation.y = lerp_angle(r.global_rotation.y, atan2(d.x, d.z), 1.0 - exp(-9.0 * dt))
		r.speed = m[3] if m[1] > 0.0 else 0.0; r.act = "halt" if m[2] > 0.6 else ""; r.animate(dt)
		if fmod(_t + i * 2.3, 4.6) < dt: Bubble.on(r, 2.0).put(["Stop! Police!", "Hold him! Hold the cloth!", "Not the tomatoes!", "I am too old for this!"][(int(_t / 2.3) + i) % 4], 1.8)
		if m[1] > 0.0 and r.global_position.distance_to(P.global_position) < 1.15: held += dt
	held = maxf(0.0, held - dt * 0.35); return held > 0.45
func _topple(T: Array) -> void:
	T[2] = true; stats.towers += 1; Sfx.at("crash", T[1], -12, 1.6); var v: Vector3 = (main.player.velocity * Vector3(1, 0, 1)).normalized(); var c: Vector3 = lane(0.0, B.to_local(T[1]).z / B.LONG) - T[1]; for n: Node3D in T[0]: n.set_meta("v", -v * randf_range(0.2, 1.0) + c * randf_range(0.6, 1.8) + Vector3.UP * randf_range(0.5, 2.2)); n.set_meta("w", Vector3(randf_range(-5, 5), 0, randf_range(-5, 5)))
## Hanging cloths and falling baskets.
func _swing(dt: float) -> void:
	var P: Player = main.player; var who := [[P.global_position, P.velocity]]; for m in men: who.append([m[0].global_position, m[0].global_basis.z * m[3]])
	for c in cloths:
		var n: Node3D = c[0]; for w in who:
			var q: Vector3 = n.to_local(w[0]) if absf(c[1]) < 0.05 else n.get_parent().to_local(w[0]) - n.position; if absf(q.x) < 0.75 and absf(q.z) < 0.55 and q.y < 0.0 and q.y > -3.2 and (w[1] as Vector3).length() > 0.6: var s := signf((w[1] as Vector3).dot(n.get_parent().global_basis.z)); if c[2] * s < 3.0: stats.cloths += int(absf(c[1]) < 0.1); c[2] = s * 5.5
		c[2] += (-9.0 * c[1] - 1.5 * c[2]) * dt; c[1] = clampf(c[1] + c[2] * dt, -1.45, 1.45); n.rotation.x = -c[1]
	for T in towers:
		if not T[2] or T[3] > 4.0: continue
		T[3] += dt
		for n: Node3D in T[0]:
			var v: Vector3 = n.get_meta("v"); var w: Vector3 = n.get_meta("w"); v.y -= 9.8 * dt; var p := n.global_position + v * dt; var y := World.ground(p) + 0.08; if p.y < y: p.y = y; v = Vector3(v.x * 0.6, -v.y * 0.3, v.z * 0.6); w *= 0.5
			n.global_position = p; n.rotation += w * dt; n.set_meta("v", v); n.set_meta("w", w)
func duck() -> void:
	var P: Player = main.player; var near := INF; for m in men: near = minf(near, m[0].global_position.distance_to(P.global_position))
	if near < 4.5: Tales.toast("Too close", "They would see you. Get away from them first.", true); return
	st = "hide"; _hid = 0.0; _near_cart = false; held = 0.0; Sfx.play("swing", -12, 0.5); main.life._do("kneel", 5.2, func(): P.visible = true, Vector3.INF, P.heading); P.visible = false
## They come, stop, look left and right, and run on behind the market.
func _search(dt: float) -> void:
	for i in men.size():
		var m: Array = men[i]; var r: CharacterRig = m[0]; var stop := cart.global_position + B.global_basis.x * (-1.7 - i * 0.9) + B.global_basis.z * 1.2; var go := stop if _hid < 3.4 else cart.global_position + B.global_basis.x * -4.0 - B.global_basis.z * (16.0 + i * 2.0); var d := (go - r.global_position) * Vector3(1, 0, 1); var v := 0.0
		if d.length() > 0.3: v = RUN; var p := r.global_position + d.normalized() * minf(d.length(), v * dt); var y := World.surface(p + Vector3.UP * 0.5, 0.6, 2.5); p.y = y if y != INF else World.ground(p); r.global_position = p; r.global_rotation.y = lerp_angle(r.global_rotation.y, atan2(d.x, d.z), 1.0 - exp(-9.0 * dt))
		r.speed = v; r.act = "look" if v == 0.0 else ""; r.animate(dt)
	if _hid > 2.0 and _hid - dt <= 2.0 and men.size() > 1: Bubble.on(men[0][0], 2.0).put("Where is he? He was HERE.", 1.8)
func _clear() -> void:
	if st == "hide" and main.player: main.player.visible = true
	super(); men.clear(); cloths.clear(); towers.clear(); cart = null; foot.clear(); _near_cart = false
func arrive() -> void: super(); B = null
