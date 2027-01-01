extends "res://tests/new.gd"
## Tests of helper b: bag pages, mirrors, dating, vehicle paint, loans and so on. Run: godot --headless --fixed-fps 60 --path game -- --script=b_people --part=bagpages
func press(k: Key) -> void: var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = true; Input.parse_input_event(e); await secs(0.03); e = e.duplicate(); e.pressed = false; Input.parse_input_event(e); await secs(0.03)
func roll(down := true, at_ := Vector2(640, 500)) -> void: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_WHEEL_DOWN if down else MOUSE_BUTTON_WHEEL_UP; e.pressed = true; e.position = at_; e.global_position = at_; Input.parse_input_event(e); await secs(0.05)
func v9_bagpages() -> void:
	await street(); var all := []; for id in Goods.ITEMS: if BagUi.pocket(id) == 1: Goods.give(id); all.append(id)
	var B: BagUi = main.bag; B.open(); await secs(0.1); await press(KEY_2); ok(B.slot == 1 and B._items.size() >= 40, "the food pocket is full", B._items.size()); var seen := {}; var n := B.pages()
	for i in n:
		await secs(0.05); for q in B._rects: if q[1] == "item": seen[B._items[q[2]]] = 1
		if i < n - 1: await roll()
	ok(seen.size() == B._items.size(), "the wheel shows every single thing", "%d of %d on %d pages" % [seen.size(), B._items.size(), n]); ok(B.page() == n - 1, "last page", B.page()); await roll(); ok(B.slot == 2, "after the last page the next pocket", B.slot); await roll(false); ok(B.slot == 1 and B.page() == n - 1, "and back", [B.slot, B.page()])
	await press(KEY_HOME); var x := {}
	for i in 400:
		x[B.pick] = 1; if B.pick >= B._items.size() - 1: break
		await press(KEY_D)
	ok(x.size() == B._items.size(), "D reaches all", x.size()); await press(KEY_PAGEUP); ok(B.page() == n - 2, "page up", B.page()); await press(KEY_S); ok(B.pick == (n - 2) * 16 + 8, "one row down", B.pick)
	var bad := []
	for i in 6:
		B.slot = i; B.pick = 0; B.fill()
		for p in B.pages():
			B.pick = p * 16; B._root.queue_redraw(); await secs(0.03); for q in B._rects: if not Rect2(Vector2.ZERO, B._root.size).encloses(q[0]): bad.append([i, q])
	ok(bad.is_empty(), "nothing outside the picture", bad); B.close()
func head() -> Vector2: var s := P.rig.skel; return main.cam.cam.unproject_position((s.global_transform * s.get_bone_global_pose(s.find_bone("head"))).origin + Vector3.UP * 0.09)
func v9_mirror() -> void:
	await street(); GameState.coins = 90000; var L: Life = main.life; var W := get_window(); var places := [null]; for t in ["salon", "mall", "clothes"]: var F := L.facilities(t); if F.size() > 0: places.append(F[0])
	for f in places:
		if f: L.go_in(f); await secs(0.4)
		var spots: Array = [["here", ["salon", "clothes", "shoes", "access"], null]] if f == null else L.room.spots.filter(func(q): return q[1] == "shop" and q.size() > 4 and q[3] is Array and (q[3] as Array).any(func(t): return t in ["salon", "clothes", "shoes", "access", "jewel"])).map(func(q): return [q[2], q[3], q])
		for sp in spots:
			if sp[2]: L._shop(sp[2])
			else: main.store.open(sp[1], "Test")
			var h0 := P.heading
			for t in sp[1]:
				if not t in ["salon", "clothes", "shoes", "access", "jewel"]: continue
				main.store._t = t; if t == "salon": Salon.start()
				for hr in ([false, true] if t == "salon" else [false]):
					HeroChoice.choose(hr, P); main.store.fill()
					for tb in (Salon.TABS.map(func(q): return q[0]) if t == "salon" and not hr else [""]):
						if tb != "": Salon.tab = tb; main.store.fill()
						await secs(0.9); var sz: Vector2 = W.get_visible_rect().size; var h := head(); var good: bool = h.x > 640 and h.x < sz.x - 60 and (h.y > 40 and h.y < sz.y - 120 or t == "shoes") and P.rig.visible
						var free: float = main.cam.cam.global_position.distance_to(P.global_position + Vector3.UP * 1.3); if not good: ok(false, "%s %s %s: head beside the list" % [sp[0], t, tb], [h, P.rig.visible, free])
						else: passed_quiet += 1
			HeroChoice.choose(false, P)
			main.store.close(); await secs(0.2)
		if f: L.go_out(); await secs(0.3)
	ok(passed_quiet > 10, "heads seen beside the list", passed_quiet)
	for a in [Vector2(1280, 720), Vector2(1366, 768), Vector2(1920, 1080), Vector2(1024, 768)]:      # the picture is 720 high (or 1280 wide) in the game's own measure, whatever the screen
		var k: float = minf(a.x / 1280.0, a.y / 720.0); var v: Vector2 = a / k; ok((560.0 + v.x) / 2.0 + 100 < v.x, "%d x %d" % [a.x, a.y], (560.0 + v.x) / 2.0)
var passed_quiet := 0
func v9_inai() -> void:
	await street(); GameState.hour = 11.0; Dating.book().seek = "women"; var D: Dating = main.culture.dating; var faces := {}; var names := {}; var jobs := {}; var ages := [99, 0]; var cities := {}
	for i in 600: var q := Dating.who(i); var t := Dating.tints(q); names[q.n] = 1; jobs[q.job] = 1; cities[q.city] = 1; ages = [mini(ages[0], q.age), maxi(ages[1], q.age)]; faces[People.sign_(t)] = 1
	ok(ages[0] >= 21 and ages[1] < 50, "all of them are grown up", ages); ok(names.size() > 55 and jobs.size() >= 28 and cities.size() > 30, "many different people", [names.size(), jobs.size(), cities.size()]); ok(faces.size() > 560, "different faces and clothes", faces.size())
	main.phone.open("inai"); await secs(0.2); for i in 60: D.choose(main.phone, int(D.next().id), true)
	ok(D.next().size() > 0, "no end after sixty"); await secs(18.0); ok(Dating.pals().size() > 25, "some like you too, not all", Dating.pals().size()); var id := int(Dating.pals().keys()[0]); for k in Dating.pals().keys(): if int(k) != id: Dating.pals().erase(k)
	var m := Dating.pal(id); var q := Dating.who(id); var w0 := float(m.w); D.write(main.phone, id, "my name is Raj", ""); await until_(m); ok(m.get("name", "") == "Raj", "remembers your name", m.said[-1][1])
	D.write(main.phone, id, "How was your day?", ""); await until_(m); m.erase("ask_me"); print(m.said); D.write(main.phone, id, "how was your day today", ""); await until_(m); ok(m.said.any(func(s): return s[1] in HeartTalk.AGAIN), "knows what was asked already", m.said[-1][1]); m.erase("ask_me")
	main.phone.close(); D.write(main.phone, id, "Do you like the rain?", "rain"); await until_(m); ok(int(m.get("new", 0)) > 0, "the answer comes with the phone in the pocket", m.last); m.erase("ask_me")
	m["ask_me"] = "food"; main.phone.open("inai"); D.chat(main.phone, id); await secs(0.1); D._tell(main.phone, id, "Cold dosa from yesterday"); await until_(m); ok(m.me.food == "Cold dosa from yesterday", "asks you and keeps it", m.last); ok(float(m.w) > w0, "it gets warmer", m.w)
	print("later: ", HeartTalk.recall(q, m, 0), " | ", HeartTalk.recall(q, m, 1)); GameState.day += 1; m.w = 0.4; m.erase("prop"); for i in 30: D._first()
	ok(int(m.get("wrote", -1)) == GameState.day, "writes first", m.last); m.w = 0.6; for i in 40:
		if m.get("prop", false): break
		m["topics"] = []; D.write(main.phone, id, "Tell me more %d" % i, ["day", "city", "food", "music"][i % 4]); m.erase("ask_me"); await until_(m); m.erase("ask_me"); m.w = 0.6
	ok(m.get("prop", false), "one day the question comes from there", m.last); D.ask(main.phone, id); ok(main.culture.meet.on(), "a meeting in a real place", m.last); ok(main.culture.meet.man.rig.tints.who.f == Dating.tints(q).who.f and main.culture.meet.man.rig.tints.who.h == Dating.tints(q).who.h, "the same face as in the picture")
	var s0: int = m.said.size(); D.write(main.phone, id, "send nude photo", ""); await until_(m); ok(m.last in HeartTalk.LIMIT and float(m.w) < 0.5, "a clear limit", m.last); D.write(main.phone, id, "you are sexy", ""); await secs(40); ok(Dating.pal(id).is_empty(), "the second time it is over", s0)
	main.phone.close(); var o := Dating._old(200007, true); Dating.pals()["200007"] = {"st": "match", "w": 0.3, "said": [[0, "a"], [1, "b"]], "no": 0, "ask": -1}; ok(Dating.who(200007).n == o.n, "friends of old saves stay", o.n); main.phone.open("inai"); D.chat(main.phone, 200007); await secs(0.1); ok(main.phone._page.get_child_count() > 1, "and can be read"); main.phone.close()
func until_(m: Dictionary) -> void:
	for i in 80:
		if not m.has("due"): return
		await secs(0.5)
func v9_paint() -> void:      # a new colour, free: nobody saw it, nobody looks any more
	Settings.v.traffic = 0; Settings.v.npcs = 0; await street(); GameState.coins = 0; var L: Law = main.traffic.law
	var v := Vehicle.make("hatch", Transform3D(Basis(Vector3.UP, road.yaw), road.p + road.d * 4), Color(0.6, 0.1, 0.1)); v.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(v); main.vehicles.append(v); await secs(0.4)
	var heat := func(): L.add("assault_police", true); L.add("kill_police", true); L.report(); return L.stars()
	ok(heat.call() >= 3, "searched", L.stars()); main.force.clear(); var c0 := v.tint; ok(main.motors.waiting() == v, "the workshop sees it outside"); main.motors.respray(); ok(main.board.cards.size() >= 9, "colours on the board", main.board.cards.size()); main.board.cards[3].f.call(); ok(not v.tint.is_equal_approx(c0), "another colour", v.tint); main.board.close()
	for i in 20: await secs(0.5); if L.stars() == 0: break
	ok(L.stars() == 0 and L.heat == 0.0, "the search ends", L.heat); ok(GameState.coins == 0, "and it cost nothing"); heat.call(); main.force.clear(); var n0: String = Garage.state(v).plate; main.motors.spray(v, -1); main.board.close(); ok(Garage.state(v).plate != n0, "a new number", [n0, Garage.state(v).plate])
	for i in 20: await secs(0.5); if L.stars() == 0: break
	ok(L.stars() == 0, "that works too"); heat.call(); main.force.clear(); var b := Brain.make(77, World.P.head.state, "police"); var o: Npc = main.force.step_out(b, near(P.global_position + road.d * 6.0, 0.1)); await secs(0.3); o.brain.job = "police"; if main.shade.eyes(): main.motors.spray(v, 5); main.board.close(); await secs(2.0); ok(L.stars() > 0, "but not when an officer looks on", L.stars())
	main.force.clear(); L.clear(); for q in main.traffic.people.duplicate(): main.traffic.people.erase(q); q.queue_free()
	var G: GaragePage = main.garage_page; var s: Node3D = null; for i in 40: await secs(0.25); s = main.own.at.get("garage"); if s: break
	if s == null: var Q: Array = OwnPlaces.list(World.P).filter(func(x): return x.t == "garage"); await at(Vector3(Q[0].p[0], Q[0].p[1] + 0.3, Q[0].p[2]) + Vector3(sin(Q[0].yaw), 0, cos(Q[0].yaw)) * 6.0); await secs(6.0); s = main.own.at.get("garage")
	ok(s != null, "the drive-in garage is there"); if s == null: return
	main.own.drive.bay = v; G.open(main.own.drive); await secs(0.2); G.go(0, "paint"); ok(G.tiles.all(func(q): return int(q.p) == 0), "every colour is free"); heat.call(); main.force.clear(); G.pick(2); G.buy(); await secs(4.0); ok(L.stars() == 0, "stars gone after the garage", L.stars()); G.go(0, "plate"); ok(G.tiles[-1].has("number"), "a new number on the page"); n0 = Garage.state(v).plate; G.pick(G.tiles.size() - 1); G.buy(); await secs(3.0); ok(Garage.state(v).plate != n0, "and it is another one"); G.close()
func v9_loan() -> void:
	await street(); GameState.reset(); GameState.coins = 20000; var C: Credit = main.credit; var p := Trade.price("tv"); main.store.open(["electric"], "Test shop"); await secs(0.1); main.store._pick("tv"); await secs(0.1); ok(main.board.on and not main.store.on, "a television: all at once, or on loan", main.board.cards.map(func(q): return q.n))
	main.board.close(); await secs(0.2); ok(main.store.on, "back at the counter"); main.store._pick("tv"); await secs(0.1); main.board.cards[2].f.call(); await secs(0.2); ok(Goods.count("tv") == 1 and GameState.coins == 20000 - Credit.down(p), "yours for a fifth", GameState.coins); ok(main.store.on, "still at the counter"); main.store.close(); ok(GameInput.enabled and not P.posing, "and free again")
	var q: Dictionary = Credit.book()[0]; GameState.coins = 60000; for i in 28: GameState.day += 1; C.morning()
	ok(int(q.left) == 5 and GameState.coins == 60000 - int(q.each), "one month later the bank takes one part", [q.left, GameState.coins]); C.pay(q); ok(int(q.left) == 4, "paid one early"); main.phone.open("bank"); await secs(0.1); ok(main.phone._page.find_children("*", "Button", true, false).any(func(b): return b.text.contains("television")), "it stands in the bank app"); main.phone.close(); GameState.coins = 60000; C.pay_all(q); ok(Credit.book().is_empty() and Credit.closed() == 1, "paid to the end")
	GameState.coins = 900000; var id: String = Motors.CAT.keys().filter(func(k): return not Motors.CAT[k][2] in Motors.FREE)[0]; var n := GameState.garage.size(); ok(main.motors.buy(id, 0, 2, false, -1, 0), "a vehicle on loan"); main.motors._due = -1; ok(GameState.garage.size() == n + 1 and not Credit.of(GameState.garage[-1]).is_empty(), "with papers of the bank"); var r: Dictionary = JSON.parse_string(JSON.stringify(Credit.book()[0])); GameState.more.credit[0] = r
	GameState.coins = 0; GameState.bank.balance = 0; for i in 28: GameState.day += 1; C.morning()
	ok(int(r.late) == 1 and GameState.garage.size() == n + 1, "one missed: a warning"); for i in 28: GameState.day += 1; C.morning()
	ok(GameState.garage.size() == n and Credit.book().is_empty(), "two missed: it goes back", GameState.garage.size()); GameState.coins = 10; ok(C.why(60000) != "", "no money, no loan", C.why(60000))
	GameState.coins = 900000; main.motors.buy(id, 0, 2, false, -1, 2); main.motors._due = -1; var got: int = main.motors.sell(0); ok(Credit.book().is_empty() and got < main.motors.price(id, 0), "sold: the bank gets its part first", got); main.board.close(); main.vault.desk("Bank"); ok(main.life.asking(), "the clerk knows it too"); main.life.close(); C.desk(); ok(main.board.on, "and shows the list"); main.board.close()
func v9_ears() -> void:
	await street(); GameState.reset(); for id in ["buds_w", "buds_b", "buds_m", "head_r", "head_g", "lid_w", "lid_r", "lid_b", "half_b", "half_y"]: ok(Goods.ITEMS.has(id), "in the shops: " + id); Goods.give(id)
	for o in [0, HeroChoice.hers(0)]:
		var worn := func(): return P.rig.skel.get_children().filter(func(q): return q.has_meta("worn"))
		for id in ["buds_w", "head_r", "lid_w", "half_y"]:
			GameState.worn.erase("ears"); GameState.worn.erase("cap"); Goods.dress(P); await secs(0.1); var n: int = worn.call().size(); Goods.use(id, P); await secs(0.1); ok(worn.call().size() == n + 1, "%s is on the head" % id, [n, worn.call().size()])
		break
	GameState.worn = {}; Goods.dress(P); var ph: Phone = main.phone; ph.put_on(Tunes.every()[0]); await secs(0.6); ok(Sfx.hush == 1.0, "from the phone itself"); var v0 := ph._player.volume_db; Goods.use("buds_w", P); await secs(0.6); ok(Phone.on_ears() and ph._player.volume_db > v0 + 4, "louder in the ears", [v0, ph._player.volume_db]); ok(Sfx.hush < 0.5, "and the street goes quiet"); ph.put_on(""); await secs(0.6); ok(Sfx.hush == 1.0, "no music: the street is back")
	GameState.worn = {}; Goods.dress(P); GameState.bag = {}; var with := 0; var T: Traffic = main.traffic; for i in 60: if Wardrobe.rider_lid(i * 137 + 5) != "": with += 1
	ok(with > 25 and with < 55, "many riders wear one, not all", with); var c: TrafficCar = null; var sd := 0; while Wardrobe.rider_lid(sd) == "" : sd += 1
	c = TrafficCar.make("bike", Brain.make(sd, World.P.head.state, "driver")); T.add_child(c); T.cars.append(c); c.set_physics_process(false); c.global_position = P.global_position + road.d * 5; await secs(0.3); var r: CharacterRig = c.get_node("driver"); ok(r.skel.get_node_or_null("lid") != null, "the rider wears a helmet", r.get_meta("lid", ""))
	var id: String = r.get_meta("lid"); var v: Vehicle = T.hijack(c); main.vehicles.append(v); P.enter_vehicle(v); await secs(0.3); ok(Goods.count(id) == 1 and GameState.worn.get("cap", "") == id, "it came along and is on your head", GameState.worn); ok(Cabin.soft(v) == 0.5, "half the harm"); Goods.use(id, P); ok(not GameState.worn.has("cap") and Cabin.soft(v) == 1.0, "taken off again")
func v9_dress() -> void:      # dresses: indices, meshes, bones; and who wears them in the street
	await street(); var n := Goods.OUTFITS.size() - HeroChoice.LATE.size(); var L := Wardrobe.latest(); ok(Goods.OUTFITS[n - 1][0] == L[-1][0] and HeroChoice.hers(HeroChoice.first()) and not HeroChoice.hers(HeroChoice.first() - 1) and Goods.OUTFITS[HeroChoice.first()][0] == HeroChoice.WOMEN[0][0], "old numbers stay", [HeroChoice.first(), n])
	for s in Attire.STYLES:
		var m := Attire.mesh(s); var good := m.get_surface_count() >= 4
		for i in m.get_surface_count():
			var a := m.surface_get_arrays(i); var w: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]; for k in range(0, w.size(), 40): if absf(w[k] + w[k + 1] + w[k + 2] + w[k + 3] - 1.0) > 0.03: good = false
		ok(good, "mesh of " + s, m.get_surface_count())
	HeroChoice.choose(true, P); for i in n: if HeroChoice.hers(i): GameState.wardrobe.append(i)
	for i in range(n - L.size(), n): if HeroChoice.hers(i): GameState.outfit = i; Goods.dress(P); await secs(0.05); ok(P.rig.mesh.mesh.get_surface_count() >= 4 and P.look == Goods.OUTFITS[i][4], "she wears: " + Goods.OUTFITS[i][0])
	HeroChoice.choose(false, P); for i in range(n - L.size(), n): if not HeroChoice.hers(i): GameState.wardrobe.append(i); GameState.outfit = i; Goods.dress(P); await secs(0.05); ok(P.look == Goods.OUTFITS[i][4], "he wears: " + Goods.OUTFITS[i][0])
	var W: Array = main.traffic.residents.filter(func(b): return b.look.begins_with("woman")); var st := {}; var young := 0
	for b in W: var t := People.dress(b); var o: String = t.who.get("o", ""); st[o] = st.get(o, 0) + 1; if String(t.who.p) in ["f0", "f1", "f2"]: young += 1
	print("women ", W.size(), " of ", main.traffic.residents.size(), " young ", young, " ", st); ok(W.size() - st.get("", 0) > W.size() * 0.15, "many in new dresses", st); ok(young > W.size() * 0.35, "many are young", young)

func v9_lines() -> void:      # what people say stands at the right side
	await street(); var H: Hud = main.hud; H.show(); await secs(0.2); var n: Npc = await friend_(); n.bark("வணக்கம்|Vanakkam|Hello, how are you today?", 3.0); await secs(0.1); var R := H.root.size
	ok(H._caps.get_child_count() == 1, "a line at the right", H._caps.get_child_count()); var r: Rect2 = H._caps.get_child(0).get_global_rect(); ok(r.position.x > R.x * 0.6 and r.end.x <= R.x and r.end.y < R.y - 90, "beside, not below", r); var T: Array = H._caps.get_child(0).find_children("*", "Label", true, false).map(func(l): return l.text); ok(T[0].begins_with(n.brain.name) and T[-1] == "Hello, how are you today?", "with the name", T)
	for i in 6: n.bark("Line number %d, and it is a long one so that it needs more than a single row on the screen." % i, 3.0); await secs(0.05)
	ok(H._caps.get_child_count() == 4, "four at most", H._caps.get_child_count()); n._resume(); n.interact(P); await secs(0.3); r = H._dlg.get_global_rect(); ok(H._dlg.visible and r.position.x > R.x * 0.6 and r.end.x <= R.x + 1 and r.end.y < R.y - 70, "the talk stands there too", [r, R]); ok(H._opts.get_global_rect().size.x < 390, "with the answers below it"); await shot_("lines"); main.end_talk()
	var c := H._caps.get_child(0); await secs(12.0); ok(H._caps.get_child_count() == 0, "old lines go away", H._caps.get_child_count()); Settings.v.subs = false; n.bark("Quiet now.", 2.0); ok(H._caps.get_child_count() == 0, "and they can be switched off"); Settings.v.subs = true
func shot_(_n: String) -> void: pass
func friend_() -> Npc:
	var b := Brain.make(4242, World.P.head.state, "student"); var n := Npc.make(b); n.mgr = main.traffic; n.player = P; n.named = b.name; main.traffic.add_child(n); n.global_position = P.global_position + Vector3(sin(P.heading), 0.05, cos(P.heading)) * 1.6; await secs(0.3); return n
func v9_vests() -> void:      # cloth ends at the shoulder, skin takes over, nothing open; the clothes before them keep their numbers
	await street(); var n := Goods.OUTFITS.size(); var old := GameState.outfit
	for i in range(n - 3, n):
		var o: Array = Goods.OUTFITS[i]; ok(o[5].has("vest") and not HeroChoice.hers(i), o[0]); GameState.outfit = i; if not i in GameState.wardrobe: GameState.wardrobe.append(i)
		Goods.dress(P); var m: Mesh = P.rig.mesh.mesh; var cloth := 0; var skin := 0; var broken := 0
		for s in m.get_surface_count():
			var a := m.surface_get_arrays(s); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var nm := (m as ArrayMesh).surface_get_name(s)
			for k in ix: if k >= v.size() or not v[k].is_finite(): broken += 1
			if nm == "top": for k in ix: if absf(v[k].x) > 0.20 and v[k].y > 1.36: cloth += 1
			if nm == "skin": for k in ix: if absf(v[k].x) > 0.15 and absf(v[k].x) < 0.25 and v[k].y > 1.38 and v[k].y < 1.52: skin += 1
		ok(broken == 0, "whole mesh", broken); ok(cloth == 0, "no cloth on the arm", cloth); ok(skin > 60, "a shoulder of skin", skin)
	Wardrobe._done.clear(); var t := Time.get_ticks_usec(); Goods.dress(P); print("NOTE vest in ", (Time.get_ticks_usec() - t) / 1000, " ms"); GameState.outfit = old; Goods.dress(P)
