extends "res://tests/pic_night.gd"
func p_show() -> void:
	await _start("chennai", 10.0); GameState.coins = 900000; var q: Array = OwnPlaces.list(World.P).filter(func(x): return x.t == "garage"); main.player.teleport(Vector3(q[0].p[0], q[0].p[1] + 0.3, q[0].p[2]) + Vector3(sin(q[0].yaw), 0, cos(q[0].yaw)) * 6.0, 0.0)
	for i in 60: await get_tree().create_timer(0.25).timeout; if main.own.at.has("garage"): break
	await get_tree().create_timer(1.0).timeout; var s: Node3D = main.own.at.get("garage"); var v := Vehicle.make("sport", Transform3D(Basis(Vector3.UP, s.global_rotation.y + PI), s.to_global(Vector3(0, 0.2, 0))), Color(0.6, 0.05, 0.05)); v.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(v); main.vehicles.append(v); main.player.enter_vehicle(v); v.speed = 0.0; var G: GaragePage = main.garage_page; await get_tree().create_timer(2.5).timeout; if not G.on: main.own.drive.bay = v; G.open(main.own.drive); await get_tree().create_timer(1.0).timeout
	G.look_in(); G._in.up = 0.60; await get_tree().create_timer(0.3).timeout; await shot("show_a"); G._in.up = 1.0; await get_tree().create_timer(0.4).timeout; await shot("show_b")
func p_hire() -> void:
	await _start("chennai", 9.0); var s: Fair.Site = main.fair.site("cycles"); main.player.teleport(s.global_transform * Vector3(0.6, 0.4, 3.2), 0.0); await get_tree().create_timer(3.0).timeout; for c in main.get_children(): if c is CanvasLayer: c.hide()
	_look(s.global_transform * Vector3(3.5, 2.0, 7.5), s.global_transform * Vector3(0, 0.9, 0), 58); await shot("hire")
func p_wheel() -> void:
	await _start("chennai", 9.0); main.sky_wheel.open(); var W: SkyWheel = main.sky_wheel; W.set_process(false); for i in 240: W.roll(0.02, clampf(-W.lean * 3.0 - W.fall * 1.2, -1, 1), W.way > 4 and not W._planks.any(func(q): return W.way + 0.5 >= q[1] and W.way + 0.5 <= q[2]))
	W.lean = 0.25; W._cam.position = Vector3(1.5, 2.7, W.way - 4.2); W._process(0.016); W._process(0.016); await shot("wheel")
func p_globes() -> void:
	await _start("chennai", 9.0); main.pause(); main.menu.open("globes"); var g: Globes = main.menu.root.find_children("*", "SubViewportContainer", true, false)[0]
	for i in 200: await get_tree().create_timer(0.2).timeout; if g._g.values().filter(func(q): return q.st == 1).size() >= 3: break
	await shot("globes"); g.set_process(false); g._cam.position = Vector3(0, 0.12, 0.80); g._cam.look_at(Vector3(0, -0.24, 0)); await shot("globes_in")
func p_bus() -> void:
	await _start("chennai", 9.0); await _buses("bus")
	GameState.hour = 21.0; await get_tree().create_timer(1.5).timeout; await shot("bus_night")
func _buses(n: String) -> void:
	var P := World.P; var e := P.nearest(main.player.global_position, 6, 0); var a := P.along(e[0], e[1]); var d: Vector3 = a[1]; var o: Vector3 = a[0]; var sd := d.cross(Vector3.UP); var i := 0
	for t in [BusDress.BODY, Color.WHITE, Livery.BLUE]: var v := Vehicle.make("bus", Transform3D(Basis(Vector3.UP, atan2(d.x, d.z) + 0.25), o + sd * (i * 3.6 - 3.6) - d * i * 1.5 + Vector3.UP * 0.1), t); main.add_child(v); v.set_physics_process(false); BusDress.tell(v._model, ["", "27B", "12"][i], ["Nagercoil - Kanyakumari", "Marina Beach", "Central Station"][i]); i += 1
	main.player.teleport(o - d * 25.0, 0.0); await get_tree().create_timer(2.0).timeout; for c in main.get_children(): if c is CanvasLayer: c.hide()
	_look(o + d * 11.0 - sd * 7.0 + Vector3.UP * 2.2, o + Vector3.UP * 1.3, 55); await shot(n)
## Quick look at models without a town: plain ground, sun, camera.
func p_studio() -> void:
	var r := Node3D.new(); add_child(r); r.position = Vector3(0, 600, 0); var g := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(80, 80); g.mesh = pm; var m := StandardMaterial3D.new(); m.albedo_color = Color(0.35, 0.35, 0.36); g.material_override = m; r.add_child(g); var i := 0
	for t in [BusDress.BODY, Color.WHITE, Livery.BLUE]: var v := Vehicle.model("bus", t); r.add_child(v); v.position = Vector3(i * 4.2 - 4.2, 0, -i * 1.5); v.rotation.y = 0.35; BusDress.tell(v, ["", "27B", "12"][i], ["Nagercoil - Kanyakumari", "Marina Beach", "Central Station"][i]); i += 1
	for c in main.get_children(): if c is CanvasLayer: c.hide()
	_look(r.position + Vector3(7.5, 2.6, 12.5), r.position + Vector3(0, 1.4, 1.0), 50); await get_tree().create_timer(1.0).timeout; await shot("studio_day"); GameState.hour = 21.0; main.sky.update(); await get_tree().create_timer(1.0).timeout; await shot("studio_night")
## Every gate that is really built: read back from the finished blocks. --only=town
func gates(P: Place) -> Array:
	var o := []
	for at in StreetMore.temples(P):
		var e := StreetMore._first(P, at); if e < 0: continue
		var a := P.along(e, minf(9.0, P.elen[e] * 0.4)); var b := ChunkBuilder.new(); b.P = P; b.C = P.chunk_of(a[0]); b.O = Vector3((b.C.x + 0.5) * P.CH - P.R, 0, (b.C.y + 0.5) * P.CH - P.R); b._ground(); b._buildings(true); var n := b.solids.size()
		StreetMore._gate(b, e, P.elen[e], P.ewidth(e)); if b.solids.size() > n: o.append(a)
	return o
func p_gate() -> void:
	var id := "nagercoil"; await _start(id, 8.5); var G := gates(World.P); print("GATES ", G.size(), " of ", StreetMore.temples(World.P).size()); if G.is_empty(): return
	var a: Array = G[0]; main.player.teleport(a[0] + a[1] * 6.0 + Vector3.UP * 0.5, 0.0); await get_tree().create_timer(6.0).timeout; for c in main.get_children(): if c is CanvasLayer: c.hide()
	_look(a[0] - a[1] * 9.0 + Vector3.UP * 2.0, a[0] + Vector3.UP * 3.4, 62); await shot("gate")
func p_busnight() -> void:
	await _start("chennai", 3.0); var P := World.P; var e := P.nearest(main.player.global_position, 6, 0); var a := P.along(e[0], e[1]); var d: Vector3 = a[1]; var o: Vector3 = a[0]; var i := 0
	for t in [BusDress.BODY, Color.WHITE]: var v := Vehicle.make("bus", Transform3D(Basis(Vector3.UP, atan2(d.x, d.z) + 0.2), o + d * (i * 11.0) + Vector3.UP * 0.1), t); main.add_child(v); v.set_physics_process(false); BusDress.tell(v._model, ["", "27B"][i], ["Nagercoil - Kanyakumari", "Marina Beach"][i]); i += 1
	await get_tree().create_timer(2.0).timeout; for c in main.get_children(): if c is CanvasLayer: c.hide()
	_look(o + d * 22.0 + d.cross(Vector3.UP) * 1.5 + Vector3.UP * 2.0, o + d * 8.0 + Vector3.UP * 1.5, 50); await shot("bus_night")
func p_storm() -> void:
	await _start("chennai", 9.0); var o: Vector3 = main.player.global_position + Vector3.UP * 8.0; for c in main.get_children(): if c is CanvasLayer: c.hide()
	var s := DayNight.sun_angle(9.0); main.storm._wet = 0.9; main.storm.bow = 1.0; _look(o, o - Vector3(cos(s), -0.15, 0.42) * 50.0, 80); await get_tree().create_timer(1.0).timeout; main.storm.bow = 1.0; main.storm._wet = 0.9; await shot("rainbow")
	Settings.v.weather = 2; main.weather.set_rain(true, true); await get_tree().create_timer(1.5).timeout; main.storm.strike(420.0); main.storm.set_process(false); main.storm._bolt.show(); main.sky.env.ambient_light_energy *= 2.6; await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/n_storm.png" % out); print("view storm")
func p_revel() -> void:
	await _start("chennai", 18.0); var s: Fair.Site = main.fair.site("stage"); main.player.teleport(s.global_transform * Vector3(0, 0.5, 12), PI); await get_tree().create_timer(5.0).timeout; for c in main.get_children(): if c is CanvasLayer: c.hide()
	_look(s.global_transform * Vector3(1.0, 2.4, 13.0), s.global_transform * Vector3(0, 2.6, -4), 62); await shot("revel")
func p_shore() -> void:
	await _start("chennai", 16.0); var B: Seaside = main.find_children("*", "Seaside", true, false)[0]; B.find_now(); main.player.teleport(B.spot(0, 13.0, 0.3), 0.0); for i in 400: await get_tree().process_frame; if B.built: break
	for c in main.get_children(): if c is CanvasLayer: c.hide()
	await get_tree().create_timer(2.0).timeout; _look(B.spot(2, 17.0, 2.6), B.spot(14, 5.0, 1.8), 62); await shot("shore"); _look(B.spot(-14, 11.5, 1.8), B.spot(-7, 4.0, 0.9), 60); await shot("chairs"); _look(B.spot(19, 12.0, 1.6), B.spot(21, 6.0, 0.9), 55); await shot("trolley")
	var I := []; for i in Goods.OUTFITS.size(): if Goods.OUTFITS[i].size() > 5 and Goods.OUTFITS[i][5].get("k", "") == "Heroes": I.append(i)
	for k in I.size():
		GameState.outfit = I[k]; Goods.dress(main.player); var g: CharacterRig = main.player.rig.duplicate(); main.add_child(g); g.set_process(false); g.global_position = B.spot(-3.0 + k * 0.95, 9.0, 0.0); g.rotation.y = B.yaw + PI
	main.player.hide(); _look(B.spot(-0.6, 13.6, 1.3), B.spot(-0.6, 9.0, 0.95), 48); await shot("heroes")
func p_station() -> void:
	await _start("nagercoil", 9.0); var f: Dictionary; for q in World.P.head.facilities: if q.t == "rail" and q.has("halt"): f = q; if q.n.contains("Junction"): break
	var c: Vector3 = f.halt; main.player.teleport(c + Vector3.UP * 0.3, 0.0); await get_tree().create_timer(4.0).timeout; for q in main.get_children(): if q is CanvasLayer: q.hide()
	var b: Label3D; for l in main.find_children("*", "Label3D", true, false): if l.text == "நாகர்கோவில் சந்திப்பு": b = l
	var z := b.global_basis.z; _look(b.global_position + z * 9.0 + b.global_basis.x * 2.0, b.global_position - Vector3.UP * 0.4, 50); await shot("station"); _look(c + Vector3.UP * 1.7 + z * 14.0, c + Vector3.UP * 1.5 - z * 6.0, 65); await shot("platform")

func p_bridge() -> void:
	await _start("nagercoil", 9.0); var f: Dictionary; for q in World.P.head.facilities: if q.t == "rail" and q.has("bridge"): f = q
	var b: Dictionary = f.bridge; var at := func(x: float, y: float, z: float) -> Vector3: return b.o + b.b * Vector3(x, y, z)
	main.player.teleport(at.call(b.near, 7.0, b.z0), 0.0); await get_tree().create_timer(4.0).timeout; for q in main.get_children(): if q is CanvasLayer: q.hide()
	_look(at.call(-2.0, 4.6, b.zs * 24.0), at.call(1.0, 4.0, 0), 62); await shot("bridge"); main.player.hide(); _look(at.call(b.near + 0.6, 8.4, b.z0), at.call(b.far, 7.6, b.z0), 70); await shot("bridge_on")

func p_shrines() -> void:
	await _start("madurai", 9.0); var T: TempleSite = TempleSite.here(main); main.player.teleport(T.at(-7.4, 3.6, 0.1), 0.0); await get_tree().create_timer(4.0).timeout; for q in main.get_children(): if q is CanvasLayer: q.hide()
	_look(T.at(-6.9, 5.4, 1.8), T.at(-8.9, -4.0, 1.4), 62); await shot("shrines"); _look(T.at(-6.7, -2.6, 1.6), T.at(-9.1, -2.6, 1.5), 55); await shot("shrine")

func p_offroad() -> void:
	await _start("jaipur", 16.0); var D: Node = null; for n in main.find_children("*", "Node", true, false): if n.get_script() and n.get_script().resource_path.ends_with("dunes.gd"): D = n; break
	GameState.coins = 5000; for k in ["buggy", "trail"]:
		D.hire(k, 1); await get_tree().create_timer(2.0).timeout; for q in main.get_children(): if q is CanvasLayer: q.hide()
		var v: Vehicle = main.player.vehicle; var X := v.global_transform; _look(X * Vector3(3.4, 1.5, 3.6), X * Vector3(0, 0.7, 0), 50); await shot("off_" + k); _look(X * Vector3(-2.6, 1.3, -3.0), X * Vector3(0, 0.7, 0), 50); await shot("off_%s_back" % k)
## A street with real names on its boards: the chunk with the most of them.
func p_names() -> void:
	await _start(OS.get_environment("PLACE") if OS.get_environment("PLACE") else "nagercoil", 10.5); var pt := Vector3.ZERO; var m := 0
	for k in World.P.names: if World.P.names[k].size() > m: m = World.P.names[k].size(); pt = Vector3((k.x + 0.5) * World.P.CH - World.P.R, 0, (k.y + 0.5) * World.P.CH - World.P.R)
	main.player.teleport(Vector3(pt.x, World.P.height(pt.x, pt.z) + 2.0, pt.z), 0.0); await get_tree().create_timer(5.0).timeout; for q in main.get_children(): if q is CanvasLayer: q.hide()
	var L: Array = World.spots.filter(func(q): return q[0] in ["shop", "trade"] and q.size() > 4 and q[4] != ""); L.sort_custom(func(a, b): return a[1].distance_to(pt) < b[1].distance_to(pt)); print("BOARDS ", L.size())
	for i in mini(3, L.size()):
		var q: Array = L[i * 4 % L.size()]; var f := Vector3(-sin(q[2]), 0, -cos(q[2])); _look(q[1] + f * 7.5 + f.cross(Vector3.UP) * 6.0 + Vector3.UP * 2.0, q[1] + Vector3.UP * 2.8, 60); await get_tree().create_timer(0.3).timeout; await shot("names%d" % i)
func p_banner() -> void:
	await _start(OS.get_environment("PLACE") if OS.get_environment("PLACE") else "nagercoil", 9.5); var hit := Vector3.INF; var dir := Vector3.ZERO
	for x in World.P.nc: for y in World.P.nc:
		if hit != Vector3.INF or absi(x - World.P.nc / 2) + absi(y - World.P.nc / 2) > 8: continue
		var b := ChunkBuilder.new().build(World.P, Vector2i(x, y)); if b.banners > 0: var v: PackedVector3Array = b.base.surfs["banner"].v; hit = b.O + v[16]; dir = b.base.surfs["banner"].n[0]
	print("BANNER ", hit); main.player.teleport(Vector3(hit.x, World.P.height(hit.x, hit.z) + 0.3, hit.z), 0.0); await get_tree().create_timer(4.0).timeout; for q in main.get_children(): if q is CanvasLayer: q.hide()
	main.player.hide(); _look(hit + dir * 13.0 - Vector3.UP * 3.6, hit, 65); await get_tree().create_timer(0.3).timeout; await shot("banner")

func p_lane() -> void:
	await _start(OS.get_environment("PLACE") if OS.get_environment("PLACE") else "chennai", 10.0); var st: Fair.Site = main.fair.site("bazaar"); var Z: Node3D; for c in st.get_children(): if c is Bazaar: Z = c
	main.player.teleport(Z.to_global(Vector3(0, 1.0, 0)), 0.0); await get_tree().create_timer(4.0).timeout; for q in main.get_children(): if q is CanvasLayer: q.hide()
	main.player.hide(); var L: float = Z.LONG; _look(Z.to_global(Vector3(0.6, 1.7, -L / 2 + 7.5)), Z.to_global(Vector3(-0.2, 1.7, -L / 2)), 65); await get_tree().create_timer(0.3).timeout; await shot("lane")
	_look(Z.to_global(Vector3(-8.6, 2.2, L / 2 + 6.5)), Z.to_global(Vector3(-4.2, 0.9, L / 2 - 0.2)), 60); await get_tree().create_timer(0.3).timeout; await shot("cart")
func p_buschase() -> void:
	await _start("nagercoil", 9.0); var B: BusChase = main.tales.bus; B.begin({}); main.player.teleport(B.stand, 0.0); await get_tree().create_timer(5.0).timeout; for q in main.get_children(): if q is CanvasLayer: q.hide()
	var f := B.bus.global_basis.z; var r := B.bus.global_basis.x; main.player.teleport(B.door() + f * 0.6 + r * 0.4, atan2(f.x, f.z)); GameInput.virtual = {"forward": 1.0}; main.cam.yaw = atan2(f.x, f.z) + PI; await get_tree().create_timer(0.4).timeout
	_look(B.bus.global_position + r * 6.5 - f * 10.0 + Vector3.UP * 2.4, B.bus.global_position + Vector3.UP * 1.3 - f * 1.5, 58); await shot("chase"); GameInput.virtual = {}; B.catch_(); await get_tree().create_timer(1.5).timeout; f = B.bus.global_basis.z; r = B.bus.global_basis.x; var go: Vector3 = B.at(B.s + B.v * 0.55 + 1.0)[0] - B.at(B.s)[0]; _look(B.bus.global_position + go + r * 5.5 - f * 0.5 + Vector3.UP * 2.0, B.bus.global_transform * (BusChase.DOOR + Vector3.UP) + go, 62); await shot("hang"); main.cam.cam.current = true; await shot("hang_play")
func p_street() -> void:
	Settings.v.npcs = 24; Settings.v.traffic = 12; GameState.reset(); main.new_game("chennai"); while main.state != 2: await get_tree().process_frame
	GameState.hour = 9.5; await get_tree().create_timer(9.0).timeout; for q in main.get_children(): if q is CanvasLayer: q.hide()
	var p: Vector3 = main.player.global_position; var e := World.P.nearest(p, 6, 3); var a := World.P.along(e[0], e[1]); print("NOTE people ", main.traffic.people.size(), " cars ", main.traffic.cars.size(), " far shapes waiting ", Lite._open.size())
	for i in 2: var d: Vector3 = a[1] * (1.0 if i == 0 else -1.0); _look(a[0] + Vector3.UP * 3.2 - d * 4.0, a[0] + d * 40.0 + Vector3.UP * 1.0, 60); await shot("street%d" % i)
func p_storyway() -> void:
	await _start("chennai", 10.0); var P := World.P; var a: Vector3 = main.player.global_position; var w := P.route(a, World.clamp_pos(a + Vector3(190, 0, 140))); main.missions.marker = w[-1]; await get_tree().create_timer(1.5).timeout; print("NOTE story ", main.nav.story.size(), " left ", main.nav.story_left, " step ", main.missions.step().get("type", "")); await shot("storyway")
func p_dawnsea() -> void:
	await _start("chennai", 6.62); var B: Seaside = main.find_children("*", "Seaside", true, false)[0]; B.find_now(); main.player.teleport(B.spot(0, 13.0, 0.3), 0.0); for i in 300: await get_tree().process_frame; if B.built: break
	for c in main.get_children(): if c is CanvasLayer: c.hide()
	GameState.hour = 6.62; await get_tree().create_timer(1.0).timeout; var s: Vector3 = main.find_children("*", "DayNight", true, false)[0].sun.global_basis.z; print("NOTE sun ", s)
	var a := B.spot(0, 8.0, 1.7); GameState.hour = 6.62; _look(a, a + Vector3(s.x, 0.02, s.z).normalized() * 50, 62); await shot("dawnsea")
func p_seat() -> void:
	await _start("chennai", 10.0); var P := World.P; var e := P.nearest(main.player.global_position, 6, 3); var a := P.along(e[0], e[1])
	for k in ["hatch", "sport", "trail"]:
		var v := Vehicle.make(k, Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), a[0] + Vector3.UP * 0.5), Color(0.05, 0.05, 0.06) if k == "sport" else Color(0.7, 0.1, 0.1)); main.add_child(v); main.vehicles.append(v); await get_tree().create_timer(1.0).timeout; main.player.enter_vehicle(v); await get_tree().create_timer(1.6).timeout
		if k == "sport": _look(v.to_global(Vector3(1.3, 1.1, -4.6)), v.to_global(Vector3(0, 0.6, 0)), 42); C.make_current(); await shot("sportback"); C.clear_current(); main.cam.cam.make_current()
		main.cam.look_from(2); print("NOTE ", k, " view ", main.cam.view); await get_tree().create_timer(0.8).timeout; await shot("seat_" + k); main.cam.look_from(0); main.player.leave_vehicle(); await get_tree().create_timer(1.0).timeout; v.queue_free(); main.vehicles.erase(v)
func p_stand() -> void:
	await _start(OS.get_environment("PLACE") if OS.get_environment("PLACE") != "" else "nagercoil", 9.0); var P := World.P; var F: Array = P.head.facilities.filter(func(f): return f.get("bays", []).size() > 4); print("NOTE stands ", F.size()); if F.is_empty(): return
	F.sort_custom(func(a, b): return a.bays[0] > b.bays[0]); var q: Array = F[0].bays; var o := Vector3(q[1], q[2], q[3]); var f := Vector3(sin(q[4]), 0, cos(q[4])); var r := f.cross(Vector3.UP); print("NOTE bays ", q); main.player.teleport(o + f * 12.0 + Vector3.UP * 0.4, 0.0); Settings.v.npcs = 4; await get_tree().create_timer(6.0).timeout; for c in main.get_children(): if c is CanvasLayer: c.hide()
	for c in main.stands.crowds.values(): print("NOTE crowd ", c.folk.size(), " stalls ", c.stalls, " done ", c.done)
	main.player.hide(); _look(o + f * 19.0 + r * 9.0 + Vector3.UP * 3.0, o - f * 2.0 + Vector3.UP * 1.2, 62); await shot("stand"); _look(o - f * 1.0 + r * 11.0 + Vector3.UP * 1.7, o - f * 5.0 - r * 4.0 + Vector3.UP * 1.2, 62); await shot("stand_near")

func p_cart() -> void:      # a fruit cart in the street, standing and tipped over
	await _start(OS.get_environment("PLACE") if OS.get_environment("PLACE") != "" else "chennai", 10.0); Settings.v.npcs = 14; for i in 30:
		await get_tree().create_timer(0.5).timeout; if main.carts.live.size() > 1: break
	print("NOTE carts ", main.carts.live.size()); if main.carts.live.is_empty(): return
	var c: Carts.Cart = main.carts.live.values()[0]; var o := c.global_position; var f := Vector3(sin(c.yaw), 0, cos(c.yaw)); var r := f.cross(Vector3.UP); main.player.teleport(o + f * 6.0 + r * 9.0 + Vector3.UP * 0.4, 0.0); await get_tree().create_timer(3.0).timeout; for k in main.get_children(): if k is CanvasLayer: k.hide()
	if not is_instance_valid(c): print("NOTE cart went away"); return
	main.player.hide(); _look(o + f * 3.4 + r * 1.6 + Vector3.UP * 1.7, o + Vector3.UP * 0.95, 58); await shot("cart"); c.tip((f * 0.5 + r).normalized(), 6.0, true); for i in 90: await get_tree().process_frame
	await get_tree().create_timer(2.0).timeout; _look(o + f * 5.2 + r * 7.5 + Vector3.UP * 2.6, o + Vector3.UP * 0.3 + r * 1.0 + f * 0.8, 60); await shot("cart_down")

func p_yard() -> void:      # stroking a cow, hens in the air, a bus stop
	await _start(OS.get_environment("PLACE") if OS.get_environment("PLACE") != "" else "nagercoil", 9.5); Settings.v.npcs = 8; var F: Fair = main.fair; var s: Fair.Site = null; for q in F.sites: if q.beasts.any(func(b): return b[0].kind == "hen") and q.beasts.any(func(b): return b[0].kind in ["cow", "buffalo"]): s = q
	for k in main.get_children(): if k is CanvasLayer: k.hide()
	if s:
		var c: Animal = s.beasts.filter(func(b): return b[0].kind in ["cow", "buffalo"])[0][0]; main.player.teleport(c.global_position + c.global_basis.x * 1.0 + c.global_basis.z * 0.7 + Vector3.UP * 0.2, 0.0); await get_tree().create_timer(3.0).timeout; for n in c.get_children(): if n is Fair.Stroke: n.interact(main.player)
		await get_tree().create_timer(1.6).timeout; var pl: Player = main.player; print("NOTE hero ", pl.global_position, " ground ", World.P.height(pl.global_position.x, pl.global_position.z), " rig ", pl.rig.position, " cow ", c.global_position, " land ", World.P.land_at(pl.global_position.x, pl.global_position.z), " swim ", pl._swim, " surface ", World.surface(pl.global_position + Vector3.UP), " floor ", pl.is_on_floor()); var o := c.global_position; _look(o + c.global_basis.z * 3.4 + c.global_basis.x * 2.2 + Vector3.UP * 1.7, o + c.global_basis.z * 0.6 + Vector3.UP * 1.0, 52); await shot("cow")
		var H: Array = s.beasts.filter(func(b): return b[0].kind == "hen"); var h: Animal = H[0][0]; main.player.teleport(h.global_position + Vector3(1.2, 0.1, 0), 0.0); for b in H: b[0].set_meta("from", Vector2(b[0].position.x, b[0].position.z)); b[0].set_meta("to", Vector2(b[0].position.x + randf_range(-3, 3), b[0].position.z + 3)); b[0].set_meta("fright", 0.97); b[0].act = "fly"
		o = h.global_position; _look(o + h.global_basis.z * 1.9 + Vector3.UP * 0.5, o + Vector3.UP * 0.55, 50); await shot("hens"); print("NOTE hen ", h.act, " ", h._w, " ", h.skel.get_bone_pose_rotation(h._b.wingL).get_euler())
	var S_: Array = World.P.head.stops; if S_.is_empty(): return
	S_.sort_custom(func(a, b): return Vector2(a[0] - World.P.head.spawn[0], a[2] - World.P.head.spawn[2]).length() < Vector2(b[0] - World.P.head.spawn[0], b[2] - World.P.head.spawn[2]).length()); var b: Array = S_[0]; for q in S_: if [0, 2].has(absi(int(q[0]) + int(q[2])) % 4) and not World.P.on_road(Vector3(q[0], 0, q[2]), 0.7): b = q; break
	var o2 := Vector3(b[0], b[1], b[2]); var f := Vector3(sin(b[3]), 0, cos(b[3])); main.player.teleport(o2 + f * 9.0 + Vector3.UP * 0.4, 0.0); await get_tree().create_timer(5.0).timeout; main.player.hide(); _look(o2 + f * 5.5 + f.cross(Vector3.UP) * 3.0 + Vector3.UP * 1.9, o2 + Vector3.UP * 1.4, 58); await shot("busstop")

func p_robbed() -> void:      # the auto is gone, the driver sits on the road
	await _start("chennai", 10.0); Settings.v.npcs = 10; var T: Traffic = main.traffic; var b := Brain.make(4711, "Tamil Nadu", "driver"); b.brave = 0.2; var c := TrafficCar.make("auto", b); c.mgr = T; T.add_child(c); c.global_position = main.player.global_position + Vector3(3, 0, 3); c.global_position.y = World.ground(c.global_position); var n := T.driver_out(c, main.player, true); c.queue_free()
	for k in main.get_children(): if k is CanvasLayer: k.hide()
	await get_tree().create_timer(6.0).timeout; var o := n.global_position; var f := Vector3(sin(n._heading), 0, cos(n._heading)); print("NOTE ", n.state, " ", n.action, " ", n.rig.act); main.player.hide(); _look(o + f * 2.8 + f.cross(Vector3.UP) * 1.0 + Vector3.UP * 1.3, o + Vector3.UP * 0.6, 55); await shot("robbed")

func p_look() -> void:      # the hero of the player's pictures, in the street
	await _start("chennai", 9.5); for k in main.get_children(): if k is CanvasLayer: k.hide()
	var P: Player = main.player; await get_tree().create_timer(2.0).timeout; var f := Vector3(sin(P.heading), 0, cos(P.heading)); var r := f.cross(Vector3.UP); var o := P.global_position
	_look(o + f * 2.6 + r * 0.5 + Vector3.UP * 1.35, o + Vector3.UP * 0.95, 50); await shot("look_front"); _look(o - f * 2.4 - r * 1.5 + Vector3.UP * 1.5, o + Vector3.UP * 0.95, 50); await shot("look_back"); _look(o + f * 1.0 + r * 0.25 + Vector3.UP * 1.65, o + Vector3.UP * 1.5, 45); await shot("look_face")
