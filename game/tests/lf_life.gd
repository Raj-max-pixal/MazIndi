extends "res://tests/new.gd"
## Photo face, churches and mosques, neighbours, rich houses, police by state, trades, tattoos, festival corners. --script=lf_life --part=photo
func _until(f: Callable, t: float) -> bool:
	for i in int(t * 10): if f.call(): return true
	else: await secs(0.1)
	return f.call()
func go(id: String, k := 0) -> void:      # to a spot of the room, and use it
	var L: Life = main.life; var Q: Array = L.room.spots.filter(func(q): return q[1] == id); if Q.size() <= k: ok(false, "spot " + id, L.room.spots.map(func(q): return q[1])); return
	P.teleport(L.room.position + Q[k][0] + Vector3.UP * 0.05, PI); await secs(0.4); await tap("interact"); await secs(0.3)
func say(t: String) -> void:
	for i in main.life._dlg.size(): if t in str(main.life._dlg[i][0]): await tap("opt%d" % (i + 1)); await secs(0.2); return
	ok(false, "answer on offer: " + t, main.life._dlg.map(func(q): return q[0]))
func use(n: Node3D, label: String, off := Vector3.ZERO) -> bool:      # a spot under the sky
	for q in n.find_children("*", "", true, false):
		if q is Fair.Spot and q.prompt().begins_with(label): P.teleport(q.global_position + off + Vector3.UP * 0.15, 0.0); await secs(0.4); var had: bool = main._near != null and main._near.prompt().begins_with(label); await tap("interact"); await secs(0.3); return had
	return false
# --- the photo --------------------------------------------------------------------------------------------------
func v9_photo() -> void:
	var dir := OS.get_environment("LF_FACES"); await street(); GameState.coins = 9000; GameState.more.erase("face"); Goods.dress(P); PhotoFace.wipe(); var S: Store = main.store; S.open(["salon"], "Salon"); await secs(0.3)
	var B := S._list.find_children("*", "Button", true, false).filter(func(b): return b.has_meta("id") and b.get_meta("id") == "photo"); ok(B.size() == 1, "the button stands on the page")
	ok(S._list.find_children("*", "HSlider", true, false).size() == Wardrobe.FACE.size() + 1, "all sliders are still there"); var T := {}; for l in FileAccess.get_file_as_string(dir + "/true.jsonl").split("\n", false): var j: Dictionary = JSON.parse_string(l); T[int(j.i)] = j
	for how in [false, true]:
		var i := 14 if not how else 21; var t := Time.get_ticks_msec(); var f0: Dictionary = GameState.more.get("face", {}).duplicate(); var r: bool = await Salon.from(dir + "/h%03d.png" % i, P, S, how); var f: Dictionary = GameState.more.get("face", {}); print("NOTE photo ", [how, r, Time.get_ticks_msec() - t, Salon.says, f.size()]); ok(r and f.size() > 8 and f != f0, "a photo sets the face", f.size()); ok(f.has("tone"), "and the skin", [f.get("tone"), T[i].face.tone])
	var s: HSlider = null; for q in S._list.find_children("*", "HSlider", true, false): if q.get_meta("id") == "nosew": s = q
	ok(s and absf(s.value - float(GameState.more.face.get("nosew", 0))) < 0.06, "the sliders show it", s.value if s else 0); s.value = 0.9; await secs(0.3); ok(is_equal_approx(GameState.more.face.nosew, 0.9), "and still correct it")
	var had: Dictionary = GameState.more.face.duplicate(); var im := Image.create(300, 300, false, Image.FORMAT_RGB8); im.fill(Color(0.3, 0.5, 0.7)); im.save_png("user://lf_none.png"); var r2: bool = await Salon.from("user://lf_none.png", P, S, false); ok(not r2 and GameState.more.face == had, "no face in it: the old face stays", Salon.says)
	r2 = await Salon.from("user://lf_none.png", P, S, true); ok(not r2 and GameState.more.face == had, "the add-on says so too", Salon.says); r2 = await Salon.from("res://project.godot", P, S, false); ok(not r2, "not a picture", Salon.says); DirAccess.remove_absolute("user://lf_none.png")
	ok(not PhotoFace.kept(), "nothing was written"); PhotoFace.keep(Salon.pic); ok(PhotoFace.kept(), "a copy only when asked"); S.fill(); await secs(0.1); var D := S._list.find_children("*", "Button", true, false).filter(func(b): return b.has_meta("id") and b.get_meta("id") == "wipe"); ok(D.size() == 1, "one button deletes it"); if D.size() > 0: D[0].pressed.emit()
	await secs(0.2); ok(not PhotoFace.kept() and Salon.pic == null and GameState.more.face.size() > 8, "deleted, the face stays"); var c := GameState.coins; ok(Salon.keep(S), "paid", c - GameState.coins); S.close(); ok(GameState.more.face.nosew == 0.9, "and kept"); GameState.more.erase("face"); Goods.dress(P)
# --- faith ------------------------------------------------------------------------------------------------------
func _house(k: String) -> PrayerHouse:
	var T := PrayerHouse.here(main, k); if T == null: ok(false, "a %s stands here" % k, main.fair.sites.map(func(s): return s.kind)); return null
	var t := Time.get_ticks_msec(); P.teleport(T.at(0, 17.0, 0.5 - T.down), T.face(PI)); await _until(func(): return T.stage == 2 and T.elder != null, 30.0); ok(T.stage == 2 and T.elder != null, "the %s stands" % k, [T.name_, T.down, Time.get_ticks_msec() - t]); return T
func _visit(k: String) -> void:
	await street(); GameState.hour = 10.0; GameState.day = 7; GameState.coins = 5000; GameState.worn.erase("cap"); var T := await _house(k); if T == null or T.stage < 2: return
	var L: Life = main.life; P.teleport(T.at(0, 13.6, 0.6), T.face(PI)); await secs(0.5); P.teleport(T.at(0, 6.4, 0.2), T.face(PI)); main.cam.yaw = T.face(PI) + PI; await secs(0.4); await hold({"forward": 1.0}, 3.0); var z := T.to_local(P.global_position).z
	if k != "church": ok(z > 2.4, "with shoes on nobody goes in", z)
	ok(await use(T, "Leave your shoes") or await use(T, "Shoes") or L.asking(), "the rack", main._near.prompt() if main._near else ""); if L.asking(): await tap("opt1"); await secs(2.0)
	ok(PrayerHouse.off, "barefoot"); var cap: String = GameState.worn.get("cap", ""); ok(cap == {"church": "", "mosque": "topi", "gurdwara": "patka"}[k], "the head", cap)
	P.teleport(T.at(0, 5.0, 0.2), T.face(PI)); main.cam.yaw = T.face(PI) + PI; await secs(0.4); await hold({"forward": 1.0}, 3.4); z = T.to_local(P.global_position).z; ok(z < 1.5 and T.inside(P.global_position), "in through the door", T.to_local(P.global_position))
	T.sit(); await secs(8.0); ok(int(PrayerHouse.book().quiet) == 7, "a quiet while"); var c := L.have(); T.give(); await secs(0.2); await tap("opt2"); await secs(0.3); ok(L.have() == c - 50 and int(PrayerHouse.book().gave) >= 50, "money given")
	T.talk(); print("NOTE talk ", [T.elder, L._dlg.size(), main.hud]); await secs(0.05); print("NOTE talk2 ", L._dlg.size()); await secs(0.15); ok(L.asking(), "talk"); L.close(); T.friend(); await secs(0.2); ok(L.asking(), "a friend of another faith"); L.close()
	if k == "church": T.bell(); await secs(0.4); ok(T._snd.playing and T._snd.stream == Sfx.stream("church_bell"), "the bell"); T.candle(); await secs(2.6); ok(GameState.tally.get("candle", 0) > 0, "a candle")
	if k == "mosque": GameState.hour = 12.74; T._hour = 12.74; GameState.hour = 12.76; await secs(0.6); ok(T._snd.playing and T._snd.stream == Sfx.stream("mosque_call"), "the soft call at noon", [T._snd.playing, T._hour]); T.wash(); await secs(3.4)
	if k == "gurdwara": T.meal(); await secs(9.0); ok(int(PrayerHouse.book().meal) == 7, "langar"); T.help(); await secs(10.6); ok(int(PrayerHouse.book().help) == 7, "helped in the kitchen")
	else:
		var d := 0; for i in range(3, 200, 3): if Fair.festival(i) == PrayerHouse.FEAST[k]: d = i; break
		GameState.day = d; await secs(1.6); ok(d > 0 and T._party != null, "the festival day", [d, T.festive()]); T.meal(); await secs(6.0); ok(int(PrayerHouse.book().meal) == d, "food for everybody"); T.help(); await secs(10.6); ok(int(PrayerHouse.book().help) == d, "helped"); GameState.day = d + 1; await secs(1.6); ok(T._party == null, "gone the next day")
	T.shoes(); await secs(1.8); ok(not PrayerHouse.off and not GameState.worn.has("cap"), "shoes on, own head again"); T.wear(false, "topi" if k != "gurdwara" else "patka"); P.teleport(T.at(0, 70, 0.6), 0.0); await secs(1.0); ok(not PrayerHouse.off and not GameState.worn.has("cap"), "nobody walks home barefoot"); print("NOTE fps ", Performance.get_monitor(Performance.TIME_PROCESS))
func v9_church() -> void: await _visit("church")
func v9_mosque() -> void: await _visit("mosque")
func v9_gurdwara() -> void:
	main.travel(OS.get_environment("LF_CITY") if OS.get_environment("LF_CITY") != "" else "delhi"); await secs(1.0); while main.state != 2 or main.world.pending() > 0: await get_tree().process_frame
	_find_road(); await _visit("gurdwara")
## In how many built-in places is there land for all of them?
func v9_land() -> void:
	var W: Array = OS.get_environment("LF_PLACES").split(",", false) if OS.get_environment("LF_PLACES") != "" else Place.index().keys(); var without := []; var n := 0
	for id: String in W:
		main.travel(id); for i in 1500: await get_tree().process_frame; if main.state == 2 and World.P.id == id: break
		await secs(1.0); var k: Array = main.fair.sites.map(func(s): return s.kind); var t := Time.get_ticks_msec(); var far: Array = main.fair.sites.filter(func(s): return s.kind in ["church", "mosque", "gurdwara", "villa", "manor"]).map(func(s): return "%s %d" % [s.kind, s.position.distance_to(main.spawn_point())]); n += 1
		print("NOTE land ", id, " ", World.P.head.kind, " ", far); if not "church" in k or not "mosque" in k: without.append("%s (%s)" % [id, World.P.head.kind])
	print("NOTE without: ", without); ok(without.size() * 4 < n, "land in most places", [without.size(), n])
# --- neighbours -------------------------------------------------------------------------------------------------
func v9_stairs() -> void:
	await street(); GameState.hour = 10.0; GameState.day = 4; GameState.hunger = 0.8; var L: Life = main.life; var s: Fair.Site = main.fair.site("colony"); ok(s != null, "the colony stands"); var t := Time.get_ticks_msec(); if s: var sp := s.position; Neighbours.stairs(main, sp + Vector3(8, 0, 0), 0.0, 0)
	else: Neighbours.stairs(main, road.p, 0.0, 0)
	await secs(0.5); var R := L.room as RoomsHomes; ok(R != null and R.kind == "stairs", "the staircase", Time.get_ticks_msec() - t); if R == null: return
	ok(R.host != null and R.host.global_position.distance_to(R.position + RoomsHomes.DOORS[0][0]) < 1.0, "a neighbour stands at the open door"); ok(R.doors.size() == 4 and R.doors[0].is_open(), "his door is open"); main.cam.yaw = PI
	# walk up: from the first step to the upper floor
	var top := 0.0; for o in RoomsHomes.DOORS: top = maxf(top, o[0].y)
	print("NOTE doors ", RoomsHomes.DOORS.map(func(o): return o[0]), " spots ", R.spots.map(func(q): return [q[1], q[0]])); await go("nb_bell", 0); ok(L.asking(), "the open door: he talks", L.asking()); await say("I will come in"); await secs(0.6); R = L.room as RoomsHomes; ok(R != null and R.kind == "nflat", "in the flat", R.kind if R else ""); if R.kind != "nflat": return
	await go("nb_talk"); ok(L.asking(), "a talk"); L.close(); var h := GameState.hunger; await go("nb_tea"); await secs(4.8); ok(GameState.hunger < h, "tea and a plate"); await go("nb_help"); await secs(4.2); ok(int(Neighbours.book().help.get(str(R.f.fam), -1)) == 4, "helped"); await go("nb_photos"); await secs(2.8)
	await go("exit"); await secs(1.4); R = L.room as RoomsHomes; ok(R != null and R.kind == "stairs", "back on the stairs", R.kind if R else ""); var i := 2; var no := Neighbours.awake(Neighbours.fam_at(R, i)); await go("nb_bell", i); await secs(1.8); ok(L.asking() or no != "", "rung upstairs", no); ok(P.global_position.y - R.position.y > 1.5, "really upstairs", P.global_position.y - R.position.y); L.close()
	await go("exit"); await secs(1.4); ok(L.room == null and P.global_position.y < 500, "and out through the carved door")
	GameState.hour = 2.0; GameState.day = 6; Neighbours.next_door(main, L.facilities("home")[0] if L.facilities("home") else {"p": [road.p.x, road.p.y, road.p.z], "yaw": 0.0}); await secs(1.4); ok(not L.asking(), "at night nobody opens"); GameState.hour = 10.0; GameState.day = 7; Neighbours.book().met = [0]; Neighbours.morning(main); ok(Neighbours.invited(0), "an invitation on the phone", Neighbours.book().inv)
func v9_climb() -> void:      # every step with real walking
	await street(); GameState.hour = 10.0; Neighbours.stairs(main, road.p, 0.0, 0); await secs(0.5); var R := main.life.room as RoomsHomes; var W := [Vector3(-2.2, 0, 3.0), Vector3(-3.72, 0, 2.2), Vector3(-3.72, 0, -3.9), Vector3(-2.0, 0, -3.9), Vector3(-2.0, 0, 2.2), Vector3(1.0, 0, 2.2)]; var hi := 0.0
	for q: Vector3 in W:
		for i in 60:
			var d := R.position + q - P.global_position; d.y = 0; if d.length() < 0.25: break
			main.cam.yaw = atan2(d.x, d.z) + PI; await hold({"forward": 1.0}, 0.1); hi = maxf(hi, P.global_position.y - R.position.y)
	ok(hi > 2.9, "up the stairs on foot", [hi, P.global_position - R.position])
func v9_doorexit() -> void:
	await street(); var L: Life = main.life; var f := {"t": "visit", "rk": "nflat", "fam": 0, "n": "x", "p": [road.p.x, road.p.y, road.p.z], "yaw": 0.0}; L.go_in(f); await secs(0.4); var D: DoorWood = L.room.get_meta("door"); await go("exit"); await secs(0.5); ok(D.leaf.rotation.y < -0.3 and D.sun.visible, "the leaf turns and light falls in", [D.leaf.rotation.y, D.sun.light_energy]); await secs(1.0); ok(L.room == null, "outside")
# --- rich people ------------------------------------------------------------------------------------------------
func v9_villa() -> void:
	await street(); GameState.hour = 10.0; GameState.day = 5; GameState.coins = 100; var L: Life = main.life; var V := Villa.here(main, "villa"); ok(V != null, "a villa stands", main.fair.sites.map(func(s): return s.kind)); if V == null: return
	P.teleport(V.at(0, 16.0, 0.6 - V.down), V.global_rotation.y + PI); await _until(func(): return V.stage == 4 and V._parked, 20.0); await secs(1.0); var near_: Array = main.vehicles.filter(func(v): return is_instance_valid(v) and v.global_position.distance_to(V.at(6, 4)) < 8); ok(near_.size() == 3, "three costly cars", near_.map(func(v): return v.kind)); for v in near_: ok(v.global_basis.y.y > 0.95 and absf(V.to_local(v.global_position).y) < 0.8, "%s stands" % v.kind, V.to_local(v.global_position).y)
	main.cam.yaw = V.global_rotation.y; await hold({"forward": 1.0}, 3.0); ok(V.to_local(P.global_position).z > Villa.HALF, "the gate is shut", V.to_local(P.global_position)); await use(V, "Talk to Mahadevan"); ok(L.asking(), "the guard asks"); await say("₹"); await secs(7.0); ok(GameState.coins > 100 and V.trust() == 1, "worked and paid", GameState.coins); V.go_in(); ok(L.room == null, "not yet into the house"); Villa.book().trust["villa"] = 2
	V.let(3.0); await secs(2.0); ok(V._open > 0.9 and V.bar.disabled, "the gate opens"); P.teleport(V.at(0, 13.6, 0.5 - V.down), V.global_rotation.y + PI); main.cam.yaw = V.global_rotation.y; V.let(5.0); await secs(0.3); await hold({"forward": 1.0}, 2.4); ok(V.to_local(P.global_position).z < 9.5, "walked in", V.to_local(P.global_position)); await secs(6.0); ok(V._open < 0.1, "and shuts")
	V.talk(); await secs(0.2); ok(L.asking(), "the owner talks"); L.close(); await secs(0.2); V.go_in(); await secs(0.5); ok(L.room != null and L.room.kind == "villa", "a guest in the house"); await go("rich_tea"); await secs(5.0); await go("exit"); await secs(1.5); ok(L.room == null and absf(V.to_local(P.global_position).x + 1.5) < 1.5 and P.global_position.y < 500, "out at the steps", V.to_local(P.global_position))
# --- police, school ---------------------------------------------------------------------------------------------
func v9_police() -> void:
	await street(); print("NOTE state ", Uniform.state()); for k in ["police", "police_bike"]:
		var v := Vehicle.model(k); add_child(v); var w := v.find_children("word*", "Label3D", true, false) + v.find_children("*", "Label3D", true, false); ok(w.any(func(l): return l.text == Uniform.word()), "%s carries %s" % [k, Uniform.word()], w.size()); v.free()
	var h0: Dictionary = World.P.head; var st: String = h0.state; for s in ["Tamil Nadu", "Karnataka", "Kerala", "Puducherry", "West Bengal", "Delhi"]: h0.state = s; var r := CharacterRig.make("man_formal", Uniform.tint()); add_child(r); Uniform.cap(r); ok(r.skel.find_children("*", "MeshInstance3D", true, false).size() > 0, "cap and cloth in " + s, Uniform.word()); r.free()
	h0.state = st; var n := npc(road.p + road.d * 3.0, "police"); n.set_meta("keep", true); await secs(0.4); ok(is_instance_valid(n) and n.rig != null and n.rig.find_children("*", "BoneAttachment3D", true, false).size() > 0, "an officer in the street", [is_instance_valid(n), n.rig != null if is_instance_valid(n) else false, n.rig.find_children("*", "BoneAttachment3D", true, false).size() if is_instance_valid(n) and n.rig else -1, n.brain.look if is_instance_valid(n) else ""])
func v9_school() -> void:
	await street(); GameState.day = 8; var K = main.life.kids if "kids" in main.life else main.kids; var S: Dictionary = main.life.nearest("school", P.global_position); ok(S.size() > 0, "a school"); P.teleport(near(Life.front(S, 12.0)), 0.0); await at(P.global_position, 0.0)
	for q in [[8.0, "school"], [14.85, "wait"], [15.1, "home"]]:
		GameState.hour = q[0]; ok(Kids.when(q[0], 8) == q[1], "%.1f: %s" % q); var n: int = K.stats[q[1]]; for i in 24: if K.stats[q[1]] == n: K.add(q[1]); await secs(0.2)
		ok(K.stats[q[1]] > n, "seen at %.1f" % q[0], K.stats); if K.groups.size() > 0: print("NOTE folk ", K.groups[-1].folk.map(func(w): return [w.rig.look if w.rig and "look" in w.rig else "", w.kid if "kid" in w else ""]))
# --- trades, tattoos --------------------------------------------------------------------------------------------
func v9_trades() -> void:
	await street(); GameState.coins = 3000; var T: Trades = null; for q in main.find_children("*", "", true, false): if q is Trades: T = q
	if T == null: for n in main.get_property_list(): if main.get(n.name) is Trades: T = main.get(n.name)
	ok(T != null, "trades"); if T == null: return
	var L: Life = main.life; var x0 := P.global_position; Wear._p = x0; for i in 40: P.teleport(x0 + road.d * (i % 2) * 2.0, 0.0); await secs(0.3)
	ok(Wear.sole() > 0.004, "walking wears the sole", Wear.sole()); Wear.book().sole = 1.0; Wear.book().cloth = 1.0; P.stamina = 1.0; P.teleport(x0 + road.d * 1.0, 0.0); await secs(0.6); ok(P.stamina <= 0.86, "a sole that is through tires", P.stamina)
	T._sole(30); await secs(4.6); ok(Wear.sole() == 0.0, "the cobbler mends it", Wear.sole()); T._seam(); await secs(4.8); ok(Wear.cloth() == 0.0 and int(GameState.more.get("neat", -1)) == GameState.day, "the tailor mends the seam"); var had := [String(GameState.more.get("cut", "")), String(GameState.worn.get("hair", "")), String(GameState.more.get("beard", ""))]
	T._crazy(); await secs(5.2); ok(L.asking(), "the barber shows it"); ok(String(GameState.worn.get("hair", "")).begins_with("hair_"), "wild colour", [GameState.more.cut, GameState.worn.hair]); await say("as it was"); ok([String(GameState.more.get("cut", "")), String(GameState.worn.get("hair", "")), String(GameState.more.get("beard", ""))] == had, "and back again")
func v9_ink() -> void:
	await street(); GameState.coins = 3000; GameState.worn = {}; GameState.outfit = 0; GameState.more.erase("ink"); Goods.dress(P); for o in 10: GameState.outfit = o; Goods.dress(P); print("NOTE skin ", o, " ", Ink.PLACES.keys().map(func(p): return Ink.seen(P.rig, p)))
	GameState.outfit = 0; Goods.dress(P); var S: Store = main.store; S.open(["salon"], "Salon"); await secs(0.2); Salon.tab = "ink"; S.fill(); var t := Time.get_ticks_usec(); for p in Ink.PLACES: Salon.where = p; Salon._tattoo("lotus", P, S)
	print("NOTE ink ms ", (Time.get_ticks_usec() - t) / 1000.0); var n := P.rig.mesh.get_parent().get_children().filter(func(c): return c.has_meta("ink")).size(); ok(n > 0, "tattoos lie on the skin", n); var c := GameState.coins; ok(Salon.changed() == 1600, "four cost 1600", Salon.changed()); S.close(); ok(Ink.book().is_empty(), "not paid: gone", Ink.book()); S.open(["salon"], "Salon"); Salon.tab = "ink"; Salon.where = "forearm_L"; Salon._tattoo("tiger", P, S); ok(Salon.keep(S) and GameState.coins == c - 400, "paid", c - GameState.coins); S.close(); ok(Ink.book().get("forearm_L") == "tiger", "and stays")
# --- festival ---------------------------------------------------------------------------------------------------
func v9_feast() -> void:
	await street(); var Z: Season = null; for q in main.find_children("*", "", true, false): if q is Season: Z = q
	ok(Z != null, "season"); if Z == null: return
	for f in ["Pongal", "Diwali", "Holi"]:
		var d := 0; for i in range(3, 200, 3): if Fair.festival(i) == f: d = i; break
		GameState.day = d; GameState.hour = 10.0; await street(); await _until(func(): return Z._for == f and Z._deco != null and Z._deco.has_meta("corner"), 6.0); var C: FeastCorner = null
		if Z._deco: for q in Z._deco.get_children(): if q is FeastCorner: C = q
		ok(C != null, "a corner for " + f, d); if C == null: continue
		P.teleport(C.to_global(Vector3(0, 0.3, 1.6)), 0.0); await secs(0.4); print("NOTE corner ", f, C.global_position.distance_to(road.p))
		match f:
			"Pongal": C.pongal(); await secs(4.6); ok(int(GameState.more.get("pongal_pot", -1)) == d, "the pot boils over")
			"Diwali": C.lamps(); await secs(3.6); ok(C._flames.all(func(q): return q.visible), "twelve lamps"); C.fountain(); await secs(0.3); ok(C._p[0].emitting, "a fountain of sparks"); await secs(7.5); ok(not C._p[0].emitting, "burnt out")
			"Holi": C.holi(); await secs(2.8); ok(P.rig.mesh.material_overlay != null, "colour on you"); main.living.after_bath(); ok(P.rig.mesh.material_overlay == null, "the bath takes it off")
