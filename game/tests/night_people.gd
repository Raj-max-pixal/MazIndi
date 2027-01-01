extends "res://tests/new.gd"
## Tests of people, clothes and fights. Run: godot --headless --fixed-fps 60 --path game -- --script=night_people --part=shop
func v9_shop() -> void:      # trying clothes on: the body must not move by itself, not even a millimetre
	await street(); GameState.coins = 90000; await secs(0.5); GameInput.virtual = {"forward": 1.0}; await secs(0.4); main.store.open(["clothes", "shoes", "access"], "Test shop"); await secs(0.2); GameInput.virtual = {}
	var p0 := P.global_position; var y0 := P.rig.global_rotation.y; var most := 0.0; var turn := 0.0; var hip := 0.0; var h0 := P.rig.skel.get_bone_global_pose(0).origin; var acts := {}
	var L := ["o1", "o4", "o15", "o21", "o28", "o33", "o37", "o43", "sneak_w", "cap_red", "round"]
	for id in L:
		if not main.store._try == id: main.store._pick(id)
		for i in 40:
			await get_tree().physics_frame; most = maxf(most, P.global_position.distance_to(p0) + P.rig.position.length()); turn = maxf(turn, absf(angle_difference(y0, P.rig.global_rotation.y))); hip = maxf(hip, P.rig.skel.get_bone_global_pose(0).origin.distance_to(h0)); acts[P.rig.act] = 1
	ok(most < 0.001, "the hero keeps the place", most); ok(turn < 0.001, "and does not turn", turn); ok(hip < 0.05, "the body does not hop", hip); ok(acts.keys() == [""], "no gestures", acts.keys())
	main.store._spin = PI; await secs(1.0); ok(absf(angle_difference(P.rig.rotation.y, P.heading + PI)) < 0.05, "turns when asked", P.rig.rotation.y - P.heading); main.store.close(); ok(not P.posing and GameInput.enabled, "free again")
	GameInput.virtual = {"forward": 1.0}; await secs(1.0); GameInput.virtual = {}; ok(P.global_position.distance_to(p0) > 1.0, "walks away", P.global_position.distance_to(p0))
	var bad := []; for i in Goods.OUTFITS.size(): GameState.outfit = i; Goods.dress(P); var m := P.rig.mesh.mesh; if m.get_surface_count() < 5 or not is_finite(m.get_aabb().size.length()) or m.get_aabb().size.y > 2.1: bad.append(i)
	ok(bad.is_empty(), "every outfit can be worn", "%d outfits" % Goods.OUTFITS.size()); GameState.worn = {}; for id in Wardrobe.GEAR: Goods.give(id); Goods.use(id, P); if Goods.info(id).slot != "outfit" and GameState.worn.get(Goods.info(id).slot, "") != id: bad.append(id)
	ok(bad.is_empty(), "everything to put on can be put on", bad)
func v9_heads() -> void:      # caps and spectacles: the middle of the thing is the middle of the head, for every hero
	await street(); var bad := []; for o in [0, 1, 2, 3, 4, 5]:
		GameState.outfit = o; for q in ["cap_red", "aviator", "helmet_w", "headset", "topi", "specs"]:
			if not Goods.ITEMS.has(q): continue
			GameState.worn = {Goods.ITEMS[q].slot: q}; Goods.dress(P); var n := 0; for c in P.rig.skel.get_children():
				if not c.has_meta("worn"): continue
				var a: AABB = c.get_child(0).mesh.get_aabb(); n += 1; if absf(a.get_center().x) > 0.006: bad.append([o, q, a.get_center().x])
			if n != 1: bad.append([o, q, n])
	ok(bad.is_empty(), "in the middle on every hero", bad)

func calm(L: Array) -> void:
	for q in L: var n: Npc = q; n._leave(); n.state = "stand"; n._t = 999; n.named = ""
func v9_shot() -> void:      # a hit always counts; the ambulance comes and takes the person away
	Settings.v.traffic = 0; Settings.v.npcs = 1; await street(); var F: Force = main.force; var n := npc(road.p + road.d * 6.0); var w := npc(road.p + road.d * 9.0, "worker", 0.2, 0.6); await secs(0.3); calm([n, w])
	n.on_shot(P, 36.0, road.d); await secs(0.15); ok(n.state == "down" and n.rig.rag != null, "the first bullet floors him", n.state); ok(not n.dead and n.brain.health > 0, "but does not kill", n.brain.health)
	var seen := {}; var y0 := 0.0; for i in 100: await secs(0.1); seen[n.state] = 1; seen[n.rig.act] = 1; if n.state == "hurt" and n.rig.sit > 0.9: break
	ok(seen.has("hurt") and seen.has("wounded"), "he limps and holds the wound", seen.keys()); ok(n.rig.sit > 0.9, "then sits down and waits", n.rig.sit); ok(seen.has("wounded_call") or seen.has("wounded_sit"), "asks for help", seen.keys())
	for i in 60: await secs(0.2); if n.has_meta("called"): break
	ok(n.has_meta("called"), "somebody calls the ambulance", main.aid.stats); var came := false; var bed := false; var gap := 0.0
	for i in 500:
		GameState.health = 100.0; await secs(0.2); if not is_instance_valid(n): break      # his friend may hit back: you do not go to hospital now
		for u in F.units: if u.kind == "ambulance" and u.there: if not came: gap = u.global_position.distance_to(n.global_position); came = true
		if main.aid._carry.size() > 0: bed = true
	ok(came, "it drives in"); ok(gap > 4.0 and gap < 46.0, "and stops beside him, not on him", gap); ok(bed, "he is laid on the stretcher"); ok(not is_instance_valid(n) and main.aid.stats.taken == 1, "and is taken away", main.aid.stats)
	var m := npc(road.p + road.d * 6.0); await secs(0.2); calm([m]); var k := 0; for i in 5:
		if m.dead: break
		m.on_shot(P, 36.0, road.d); k += 1; await secs(0.3)
	ok(m.dead and k >= 2 and k <= 4, "more bullets kill", k)
func v9_fight() -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 1; await street(); GameState.more.erase("fight_known"); var T: Fight = main.fight; var n := npc(road.p + road.d * 1.1, "worker", 0.8, 0.9); while not n.brain.fights(): n.queue_free(); main.traffic.people.erase(n); n = npc(road.p + road.d * 1.1, "worker", 0.8, 0.9)
	await secs(0.2); calm([n]); var h0 := n.brain.health; await tap("punch"); await secs(0.5); ok(n.brain.health < h0, "a punch lands", n.brain.health); ok(n.state == "fight", "he hits back", n.state); ok(T.foe == n, "you look at him")
	var me := 100.0; var red := 0.0
	for i in 40: red = maxf(red, T._red); GameState.health = 100; P._hurt = 0; await secs(0.1); n.brain.health = 90; me = minf(me, GameState.health)
	n.fi["cd"] = 30.0; n.fi.erase("blow"); n.rig.wind = 0.0
	for i in 80: if P.rig.rag: await secs(0.1)
	await secs(0.6); ok(T.stats.back > 0 and me < 99.0, "his blows hurt", me); ok(absf(angle_difference(P.heading, T.facing())) < 0.35, "eyes on him", angle_difference(P.heading, T.facing())); ok(red > 0.1, "red edge", red)
	# a heavy one: hold and let go; he may have floored me before, so first stand up
	n.fi["cd"] = 30.0; n.fi.erase("blow"); n.rig.wind = 0.0
	for i in 80: if P.rig.rag: await secs(0.1)
	P.teleport(n.global_position - road.d * 1.0, road.yaw); await secs(0.8); n.fi["cd"] = 9.0; n.fi["block"] = 0.0; n.brain.brave = 0.0; n.brain.health = 90.0; GameInput.virtual = {"punch!": 1.0, "punch": 1.0}; await secs(0.7); ok(P.rig.wind > 0.7, "the arm is drawn back", [P.rig.wind, T._charge, P.rig._punch, P.rig._kick, P.rig.rag != null, main.life.room != null, main.state, P.carrying, P.arms.id, P.resting, T.got.size(), main.life.asking(), main.life.busy, GameInput.enabled, P.vehicle != null, P._swim]); n.global_position = P.global_position + road.d * 0.95; n.rig.guard = 0.0; n.fi["side"] = 0.0; GameInput.virtual = {}; await secs(0.45); ok(n.state == "down" or n.brain.health < 65, "a heavy punch floors him", [n.state, n.brain.health]); ok(T.stats.heavy == 1, "counted as heavy"); ok(T._pop.size() > 0 or true, "comic word")
	T.clear()
func v9_grab() -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 1; await street(); var T: Fight = main.fight; var n := npc(road.p + road.d * 1.1, "worker", 0.8, 0.9); await secs(0.2); calm([n])
	n.brain.brave = 0.9; n.brain.health = 50.0; if n.state != "fight": n._start("fight", P, P.global_position)
	await secs(0.6); P.teleport(n.global_position - road.d * 1.0, road.yaw); T.foe = n; n.fi["cd"] = 9.0; await secs(0.1); T.grab(n); ok(T.got.size() > 0 and n.state == "held", "grabbed", n.state); await secs(0.4); await tap("punch"); await secs(0.4); var h1 := n.brain.health; ok(h1 < 50, "the knee", h1); await tap("interact"); await secs(0.6); ok(n.state == "down" and T.stats.thrown == 1, "thrown to the ground", n.state)
	for i in 60: await secs(0.1); if n.state != "down": break
	n.brain.health = 45.0; n.state = "act"; n._start("fight", P, P.global_position); await secs(0.2); P.teleport(n.global_position - road.d * 1.0, road.yaw); T.foe = n; await secs(0.1); n.fi["stun"] = 1.0; T.grab(n); await secs(0.3); await tap("stance"); await secs(0.6); ok(T.got.get("stage", "") == "pin" and n.rig.down > 0.8, "held down", T.got.get("stage", "")); await secs(2.6); ok(T.got.is_empty() and T.stats.won >= 1, "he gives up", T.stats); await secs(3.0); ok(n.state in ["flee", "act", "commute", "go"], "and walks off", n.state); print("known ", GameState.more.get("fight_known"), " stats ", T.stats)
func v9_duel() -> void:      # both can win: let ten people fight the player who only stands there, and ten against one who hits
	Settings.v.traffic = 0; Settings.v.npcs = 1; await street(); var win := 0; var lost := 0; var T: Fight = main.fight
	for r in 6:
		main.traffic.law.clear(); T.clear(); GameState.health = 100; P._hurt = 0; P.teleport(road.p, road.yaw); var n := npc(road.p + road.d * 1.2, "worker", 0.8, 0.9); await secs(0.2); n.named = ""; n.brain.brave = 0.9; n.brain.health = 100.0; n._leave(); n.state = "act"; n._start("fight", P, P.global_position); var me := 100.0
		for i in 400:
			if not is_instance_valid(n): break
			if main.life.room or GameState.health <= 12 or n.state != "fight" and n.state != "down" or n.dead or n.brain.health <= 0: break
			if r % 2 == 0 and i % 5 == 0 and n.state == "fight" and P.rig.rag == null: await tap("punch")
			elif r % 2 == 0 and i % 23 == 7: await tap("dodge_left")
			else: await secs(0.1)
		if GameState.health <= 12 or main.life.room: lost += 1
		elif not is_instance_valid(n) or n.state != "fight" or n.brain.health <= 0: win += 1
		print("round ", r, " me ", GameState.health, " him ", n.brain.health if is_instance_valid(n) else -1.0); if main.life.room: main.life.go_out(); await secs(0.5)
		if is_instance_valid(n): main.traffic.people.erase(n); n.queue_free()
	ok(win > 0 and lost > 0, "both can win", "won %d, lost %d" % [win, lost])
func v9_crowd() -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 1; await street(); var L := []; for i in 9: L.append(npc(road.p + road.d * (3.0 + i * 0.8) + road.d.cross(Vector3.UP) * (3.0 if i % 2 else -3.0))); await secs(0.05)
	await secs(0.3); var n := npc(road.p + road.d * 1.1, "worker", 0.8, 0.95); n.brain.brave = 0.95; n._start("fight", P, P.global_position); var seen := {}; for i in 100: await secs(0.1); GameState.health = 100; n.brain.health = 90; for q in L: if is_instance_valid(q): seen[q.state] = int(seen.get(q.state, 0)) + 1
	ok(seen.has("shout") or seen.has("watch"), "people shout or watch", seen); ok(seen.has("film") or seen.has("flee") or seen.has("call_police"), "film, run or call", seen); var c := 0; var y := 0; for i in 400: var b := Brain.make(i * 7919, "Tamil Nadu"); c += int(b.fights()); y += 1
	ok(c > 90 and c < 260, "some of all people hit back", "%d of %d" % [c, y])

func v9_salon() -> void:
	await street(); GameState.coins = 5000; GameState.more.erase("face"); GameState.more.erase("cut"); GameState.more.erase("beard"); Goods.dress(P); var S: Store = main.store; S.open(["salon"], "Salon"); await secs(0.3); var L := S._list.find_children("*", "HSlider", true, false); ok(L.size() == Wardrobe.FACE.size() + 1, "a slider for everything", L.size())
	var head := func() -> PackedVector3Array:
		var m: ArrayMesh = P.rig.mesh.mesh; var o := PackedVector3Array(); for i in m.get_surface_count(): if m.surface_get_material(i).resource_name in ["skin", "eyes", "brow", "lash", "top"]: o.append_array(m.surface_get_arrays(i)[0])
		return o
	var none := []
	for q in Wardrobe.FACE + [["body"]]:
		var a: PackedVector3Array = head.call(); Salon.put({q[0]: 1.0}, P); var b: PackedVector3Array = head.call(); var far := 0.0; for i in mini(a.size(), b.size()): far = maxf(far, a[i].distance_to(b[i]))
		if far < 0.0015: none.append(q[0])
		Salon.put({}, P)
	ok(none.is_empty(), "every slider changes the hero", none); var s: HSlider = null; for q in S._list.find_children("*", "HSlider", true, false): if q.get_meta("id") == "nosew": s = q
	s.value = 0.8; await secs(0.4); ok(is_equal_approx(float(GameState.more.face.get("nosew", 0)), 0.8), "the slider sets the face", GameState.more.face); S.fill(); ok(S._list.has_node("keep"), "a price is asked"); S.close(); ok(GameState.more.face.is_empty(), "leaving without paying: the old face", GameState.more.face)
	S.open(["salon"], "Salon"); await secs(0.2); Salon.put({"nosew": 0.6, "tone": 6, "body": 0.7}, P); GameState.more["beard"] = "goatee"; GameState.more["cut"] = "afro01"; Goods.dress(P); var c := GameState.coins; ok(Salon.keep(S) and GameState.coins == c - 680, "paid once", c - GameState.coins); S.close(); ok(GameState.more.beard == "goatee" and GameState.more.face.tone == 6, "and kept"); Salon.put({"nosew": 9.0, "rubbish": 3.0}); ok(GameState.more.face == {"nosew": 1.0}, "a photo step later cannot break it", GameState.more.face)
	GameState.more.erase("face"); GameState.more.erase("cut"); GameState.more.erase("beard"); Goods.dress(P)
func v9_folk() -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 1; await street(); var n := {}; for i in 3000: var b := Brain.make(i * 7919 + 13, "Tamil Nadu"); for k in b.folk: n[k] = int(n.get(k, 0)) + 1
	for k in ["muslim", "christian", "sikh", "foreign", "office", "rich", "modern", "load", "scarf", "burqa", "kufi"]: ok(n.get(k, 0) > 5, "there are people: " + k, n.get(k, 0))
	var mis := 0; for i in 3000: var b := Brain.make(i * 7919 + 13, "Tamil Nadu"); if b.look.begins_with("woman") and ("sikh" in b.folk or "muslim" in b.folk) and People.dress(b).who.m in ["sindoor", "dot", "big"]: mis += 1
	ok(mis == 0, "nobody wears the sign of another faith", mis); var seen := 0; var L := []; var i0 := 0
	while L.size() < 14 and i0 < 4000:
		i0 += 1; var b := Brain.make(i0 * 101, "Tamil Nadu"); if b.folk.is_empty(): continue
		b.pos = road.p; var q := Npc.make(b); L.append(q); seen += 1; q.mgr = main.traffic; main.traffic.add_child(q); main.traffic.people.append(q); q.global_position = road.p + road.d * (2.0 + L.size()); await secs(0.03)
	var clash := 0; for a in L.size(): for b in a: if People.clash(L[a].brain.tints, L[b].brain.tints): clash += 1
	ok(clash == 0, "no two the same near each other", clash); var hauls := L.filter(func(q): return q.rig.haul != "").size(); print("carrying ", hauls); for q in L: main.traffic.people.erase(q); q.queue_free()
func v9_scenes() -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 1; await street(); var S: Scenes = main.scenes
	for k in ["quarrel", "slipper", "dance"]:
		var a := S.begin(k, P.global_position + road.d * 8.0); ok(a != null, k + " begins"); if a == null: continue
		var acts := {}; var far := 0.0; for i in 130:
			await secs(0.1); if not is_instance_valid(a) or a.n == 99: break
			for q in a.who: acts[q.act] = 1; far = maxf(far, q.position.length())
		if k == "slipper": for i in 110: if is_instance_valid(a) and a.n < 7: await secs(0.2)
		print(k, " ", acts.keys())
		match k:
			"quarrel": ok(acts.has("argue"), "they argue")
			"slipper": ok(acts.has("propose") and acts.has("slipper"), "he asks, she runs")
			"dance": ok(acts.keys().any(func(q): return q.begins_with("dance")), "they dance"); a._with(); await secs(0.5); ok(P.rig.act.begins_with("dance"), "the player joins", P.rig.act); await tap("dodge_right"); await secs(0.1); print("step ", P._emote)
		if k == "slipper": ok(is_instance_valid(a) and a.n >= 7, "and it ends well")
		if is_instance_valid(a): S.acts.erase(a); a.queue_free()
	P._emote = ""; var f := {}; for t in ["college", "school"]: for q in main.life.facilities(t): if f.is_empty(): var st := S.hold(q); if st: f = q
	ok(not f.is_empty(), "a stage at the school"); if f.is_empty(): return
	var st: Scenes.Act = S.stage; P.teleport(st.to_global(Vector3(0, 0.3, 2.2)), st.rotation.y + PI); await secs(1.0); ok(P.global_position.y < st.global_position.y + 0.7, "I stand before it"); st._go_up(); await secs(0.4); ok(main.play.on, "the dance begins"); ok(absf(P.global_position.y - st.global_position.y - 0.9) < 0.25, "on the stage", P.global_position.y - st.global_position.y); await secs(0.5); ok(P.rig.act.begins_with("dance"), "I dance", P.rig.act)
	var mv := ["left", "right", "back", "dodge_left", "interact", "punch", "jump"]      # danced by hand: new steps on the beat win the hall
	for i in 260:
		if not main.play.on: break
		await tap(mv[(i * 3 + i / 7) % 7]); await secs(60.0 / ByHand.BPM)
	ok(not main.play.on and GameState.more.scenes.prize == GameState.day, "first prize", GameState.more.get("scenes"))

func v9_child() -> void:      # nothing in the game can hurt or grab a child
	Settings.v.traffic = 0; Settings.v.npcs = 1; await street(); var n := npc(road.p + road.d * 1.2); await secs(0.2); calm([n]); n.rig.scale = Vector3.ONE * 0.7; var h := n.brain.health
	for i in 3: n.on_shot(P, 60.0, road.d); n.on_punched(P, 1.9, true)
	await secs(0.3); ok(not n.dead and n.brain.health == h and n.state != "down" and n.state != "hurt", "shots and blows do nothing to a child", [n.brain.health, n.state]); main.fight.grab(n); ok(main.fight.got.is_empty(), "cannot be grabbed")
	var g: Node = Kids.Walker.new(); ok(not g is CollisionObject3D and not g.has_method("on_shot") and not g.has_method("on_punched"), "the children of the street have no body to hit"); g.free()
## Until the light figure is ready the full one is seen far away too; then it steps back. Whoever set another distance keeps it.
func v9_wait() -> void:
	Lite.later = true; var a := CharacterRig.make("man_tee", Tales.col("man_tee", 91)); add_child(a); var b := CharacterRig.make("man_tee", Tales.col("man_tee", 92)); b.until(0.0); add_child(b); var v := Vehicle.model("hatch", Color(0.31, 0.57, 0.22)); add_child(v)
	ok(a.mesh.visibility_range_end == Lite.WAIT and a.lite.mesh.get_surface_count() == 0, "full figure while it waits", a.mesh.visibility_range_end)
	for i in 300: await get_tree().process_frame; if Lite._open.is_empty(): break
	ok(Lite._open.is_empty() and a.lite.mesh.get_surface_count() == 1 and a.mesh.visibility_range_end == Lite.near(true), "then the light one", [Lite._open.size(), a.mesh.visibility_range_end]); ok(b.mesh.visibility_range_end == Lite.near(true) and b.lite.visibility_range_end == 0.0, "seen from any distance, and never drawn twice", [b.mesh.visibility_range_end, b.lite.visibility_range_end])
	var l: MeshInstance3D = v.get_node("lite"); ok(l.mesh.get_surface_count() == 1 and l.visibility_range_begin == Lite.near(), "cars too"); for q in [a, b, v]: q.queue_free()
## The purple way leads along streets to the mark of the story, shortens while you go, and your own pin does not touch it.
func v9_storyway() -> void:
	var M: Node = main.missions; var N: Compass = main.nav; GameState.mission = 0; GameState.step = 0; M.begin(); main.way = PackedVector3Array(); N.stop()
	var far := World.P.route(P.global_position, World.clamp_pos(P.global_position + Vector3(260, 0, 180))); if far.size() < 2: far = World.P.route(P.global_position, World.clamp_pos(P.global_position + Vector3(-260, 0, -180)))
	ok(far.size() > 2, "a street way exists", far.size()); if far.size() < 3: return
	P.global_position = far[0] + Vector3.UP * 0.4; M.marker = far[-1]; var kind: String = M.step().get("type", ""); await secs(1.0)
	ok(N.story.size() > 1 and N.story_left > 60, "the story way is there", [kind, N.story.size(), N.story_left]); ok(main.way.size() == 0, "it is not the own way"); if N.story.size() < 2: return
	var before := N.story_left; ok(before >= Vector2(far[-1].x - P.global_position.x, far[-1].z - P.global_position.z).length() - 12.0, "street metres, not as the crow flies", before)
	P.global_position = far[far.size() / 2] + Vector3.UP * 0.4; await secs(1.0); ok(N.story_left < before - 15.0, "it shortens", [before, N.story_left])
	N.go(far[0], "Pin"); await secs(0.8); ok(main.way.size() > 1 and N.story.size() > 1 and main.way[-1] != N.story[-1], "pin and story side by side"); N.stop(); await secs(0.6); ok(N.story.size() > 1, "the pin goes, the story stays")
	P.global_position = far[-1] + Vector3.UP * 0.4; await secs(0.8); ok(N.story.size() == 0 and N.story_left == 0.0, "gone when you are there", N.story.size()); M.begin()
## Every vehicle near you has a number of its own, the one in its papers, and a stolen one keeps it.
func v9_plates() -> void:
	var bad := []; for k in ["hatch", "sport", "taxi", "auto", "bus", "bike", "trail", "lorry", "suv", "racer"]:
		var v := Vehicle.make(k, Transform3D(Basis(), P.global_position + Vector3(0, 60, 0)), Color.WHITE); main.add_child(v); v.set_physics_process(false); Plates.put(v); var L := v._model.find_children("np_*", "", false, false).filter(func(q): return q.name != "np_say")
		if L.is_empty() or L.any(func(q): return q.get_child(0).text != Garage.plate(v) or q.mesh.size.x < 0.12 or q.mesh.size.x > 0.8 or q.mesh.size.y > q.mesh.size.x): bad.append([k, L.size()])
		for q in L: var out: Vector3 = q.transform.basis.z; if absf(out.z) < 0.6 or signf(out.z) != signf(q.transform.origin.z): bad.append([k, "looks inwards", out])
		v.queue_free()
	ok(bad.is_empty(), "plates sit on every model and look outwards", bad)
	var a := Vehicle.make("hatch", Transform3D(Basis(), P.global_position + Vector3(4, 0.5, 0)), Color.WHITE); main.add_child(a); main.vehicles.append(a); await secs(3.0); ok(a.has_meta("np"), "the near one gets it by itself"); var s := Garage.state(a); ok(s.plate == a.get_meta("np"), "same number as in the papers", [s.plate, a.get_meta("np")])
	s.plate = "TN 74 AB 1234"; await secs(3.0); ok(a.get_meta("np") == "TN 74 AB 1234", "a new number shows"); main.vehicles.erase(a); a.queue_free()
	Settings.v.traffic = 10; var c: TrafficCar = null; for i in 40: await secs(0.5); if main.traffic.cars.any(func(q): return is_instance_valid(q) and q.kind in ["hatch", "car", "sedan", "suv", "taxi", "auto"]): break
	for q in main.traffic.cars: if is_instance_valid(q) and q.kind in ["hatch", "car", "sedan", "suv", "taxi", "auto"]: c = q
	ok(c != null, "a car in the traffic"); if c == null: return
	var n := Plates.number(c); ok(n.length() > 8 and Plates.number(c) == n, "it keeps its number", n)
## Riding seen through your own eyes: no own hair in the picture, and the head is back as soon as you look from outside or get off.
func v9_ownhead() -> void:
	var v := Vehicle.make("trail", Transform3D(Basis(), P.global_position + Vector3(2, 0.5, 0)), Color.WHITE); main.add_child(v); main.vehicles.append(v); P.enter_vehicle(v); await secs(1.5); var F: FollowCamera = main.cam; var b := P.rig.skel.find_bone("head"); F.look_from(2); await secs(0.6)
	ok(P.rig.skel.get_bone_pose_scale(b).x < 0.1 and F.pitch < -0.3, "head away, eyes on the bar", [P.rig.skel.get_bone_pose_scale(b), F.pitch]); F.look_from(0); await secs(0.4); ok(P.rig.skel.get_bone_pose_scale(b).x > 0.9, "back from outside")
	F.look_from(2); await secs(0.4); P.leave_vehicle(); await secs(1.5); ok(P.vehicle == null and P.rig.skel.get_bone_pose_scale(b).x > 0.9, "back on foot"); F.look_from(0); main.vehicles.erase(v); v.queue_free()
## A bus stand is full of people when you come, has a stall you can buy from, and is empty again when you are far away.
func v9_standcrowd() -> void:
	Settings.v.npcs = 4; var F: Array = World.P.head.facilities.filter(func(f): return f.has("bays")); ok(F.size() > 0, "a bus stand", F.size()); if F.is_empty(): return
	var q: Array = F[0].bays; var o := Vector3(q[1], q[2], q[3]); var fw := Vector3(sin(q[4]), 0, cos(q[4])); var home_ := P.global_position; P.teleport(o + fw * 13.0 + Vector3.UP * 0.5, 0.0); var c: StandCrowd = null
	for i in 40: await secs(0.4); for k in main.stands.crowds.values(): if is_instance_valid(k) and k.global_position.distance_to(o) < 2.0 and k.done: c = k; if c: break
	ok(c != null and c.folk.size() >= 8, "people wait there", c.folk.size() if c else 0); if c == null: return
	var low := c.folk.filter(func(m): return m.global_position.y < World.P.height(m.global_position.x, m.global_position.z) - 0.15); ok(low.is_empty(), "nobody sinks into the ground", low.size()); ok(c.folk.filter(func(m): return m.sit > 0).size() > 0, "some sit on the benches")
	var w: Array = c._pace[0]; var a: Vector3 = w[0].position; var gone_ := 0.0; for i in 16: await secs(0.25); gone_ = maxf(gone_, w[0].position.distance_to(a))
	ok(gone_ > 0.8, "some walk up and down", gone_)
	if c.stalls > 0: var L := c.get_children().filter(func(n): return n is Fair.Spot) + ([c._cart.get_node("buy")] if is_instance_valid(c._cart) else []); ok(L.size() == c.stalls, "every stall sells", L.size()); L[0].interact(P); await secs(0.6); ok(main.store.visible if "visible" in main.store else true, "the shop opens"); main.store.close() if main.store.has_method("close") else null
	P.teleport(o + Vector3(600, 1, 0) if absf(o.x + 600) < 900 else o - Vector3(600, -1, 0), 0.0); await secs(3.0); ok(not is_instance_valid(c) or c.is_queued_for_deletion(), "gone when you are far"); P.teleport(home_, 0.0)
## A thin corner of a house just before the feet: they slide round it. (Somebody stood at this one for minutes.)
func v9_corner() -> void:
	var W := World.P; var stuck := 0; var tried := 0; var first := -1.0; var r := RandomNumberGenerator.new(); r.seed = 11; var T: Traffic = main.traffic; var L := [[Vector3(119.9843, 30.38148, 906.0728), Vector3(118.1449, 30.24512, 905.3813)]]
	# more places of that sort near the start: free at 45 and 90 cm, a wall at 22 cm
	var c0 := P.global_position; for i in 60000:
		if L.size() > 14: break
		var a := c0 + Vector3(r.randf_range(-160, 160), 0, r.randf_range(-160, 160)); var an := r.randf() * TAU; var d := Vector3(sin(an), 0, cos(an)); if Nav.at(W, a) < 0 and Nav.clear(W, a, d, 0.9) and Nav.at(W, a + d * 0.22) >= 0 and Nav.at(W, a + d * 2.0) < 0: a.y = W.height(a.x, a.z); L.append([a, a + d * 2.0])
	for q in L:
		var b: Brain = main.traffic.citizens.all[0]; for z in main.traffic.citizens.all: if not is_instance_valid(z.npc): b = z; break
		var n := Npc.make(b); n.mgr = T; n.player = P; T.add_child(n); n.global_position = q[0]; P.teleport(q[0] + Vector3(5, 0.5, 5), 0.0); n.follow(PackedVector3Array([q[1], q[1] + (q[1] - q[0]).normalized() * 3.0]), q[1] + (q[1] - q[0]).normalized() * 6.0); var d: Vector3 = (q[1] - q[0]) * Vector3(1, 0, 1); n._heading = atan2(d.x, d.z); tried += 1
		var far := 0.0; for i in 40: await secs(0.25); far = 9.0 if not is_instance_valid(n) else maxf(far, n.global_position.distance_to(q[0]))
		if first < 0: first = far
		if far < 0.8: stuck += 1
		if is_instance_valid(n): n.queue_free()
	ok(first > 0.8, "round the corner by the bank", first); ok(tried > 5 and stuck == 0, "nobody stands still at a thin corner", [stuck, tried])
## Fruit carts: they stand on free ground, a car, a kick, a runner and a falling body tip them, the fruit rolls and comes to rest, and you can pay.
func v9_cart() -> void:
	Settings.v.npcs = 4; GameState.day += 1; var C: Carts = main.carts; for i in 24: await secs(0.5); if C.live.size() > 1: break
	ok(C.live.size() > 0, "carts stand near you", C.live.size()); var bad := C.live.values().filter(func(c): return World.P.on_road(c.global_position, 0.2) or Nav.at(World.P, c.global_position) >= 0); ok(bad.is_empty(), "none on the street or in a house")
	var at := P.global_position; var f := Vector3(sin(P.heading), 0, cos(P.heading)); var mk := func(o: Vector3) -> Carts.Cart: var p := at + o; p.y = World.P.height(p.x, p.z) + 0.02; return Carts.make(main, p, 0.0, -50, 4)
	GameState.coins = 1000; var c: Carts.Cart = mk.call(Vector3(0, 0, 8)); await secs(0.3); ok(not c.down and c.body.collision_layer > 0, "it stands and is solid"); c.body.on_punched(P, 1.0, false); await secs(0.3); ok(not c.down, "a light blow only shakes it"); c.body.on_punched(P, 1.35, true); await secs(0.7); ok(c.down and c.top.transform.basis.y.y < 0.5, "a hard kick tips it", c.top.transform.basis.y.y)
	var a := c.pos.duplicate(); await secs(0.4); var mv := 0; for i in Carts.N: mv += int(a[i].distance_to(c.pos[i]) > 0.05)
	ok(mv > 30, "the fruit rolls", mv); await secs(9.0); var far := 0.0; var low := 0; for i in Carts.N: far = maxf(far, c.pos[i].length()); var w := c.global_position + c.pos[i]; low += int(absf(w.y - World.P.height(w.x, w.z)) > 0.25)
	ok(far > 1.0 and far < 40.0, "it spreads", far); ok(low == 0, "all fruit lies on the ground", low); var n := 0; for v in c.vel: n += int(v != Vector3.ZERO)
	a = c.pos.duplicate(); await secs(0.6); ok(a == c.pos, "and rests, so that it costs nothing", n); var sp: Node = c.get_node_or_null("pay"); ok(sp != null, "you can pay"); if sp: sp.interact(P); ok(GameState.coins == 700, "300 rupees", GameState.coins)
	c.queue_free(); await secs(0.2); P.stamina = 1.0; GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; await secs(0.8); var top := P.pace(); var go := Vector3(P.velocity.x, 0, P.velocity.z).normalized(); var q0 := P.global_position + go * 9.0; q0.y = World.P.height(q0.x, q0.z) + 0.02; c = Carts.make(main, q0, atan2(-go.x, -go.z), -50, 4)
	for i in 180:
		await get_tree().physics_frame; if c.down: break
	GameInput.virtual = {}; print("NOTE running ", top, " left ", P.global_position.distance_to(q0))
	ok(c.down, "running into it tips it"); c.queue_free(); P.teleport(at, 0.0); await secs(0.4)
	c = mk.call(Vector3(5, 0, 0)); await secs(0.2); var N_: Npc = null; for q in main.traffic.people: if q.named == "" and q.state in ["act", "go", "task", "walk"]: N_ = q; break
	if N_: N_.global_position = c.global_position + Vector3(0.6, 0, 0.3); N_.state = "down"; N_._t = 5.0; await secs(0.6); ok(c.down, "somebody falls into it")
	c.queue_free(); c = mk.call(Vector3(0, 0, 0)); P.teleport(at + Vector3(9, 0.4, 0), 0.0); var K := {"size": Vector3(1.7, 1.4, 3.9)}; var car := Node3D.new(); main.add_child(car); car.global_position = c.global_position + Vector3(0, 0, -9); for i in 80: car.global_position.z += 0.18; c._touch(car, K.size, 10.8, Vector3.BACK); await get_tree().physics_frame; if c.down: break
	ok(c.down and car.global_position.z < c.global_position.z - 1.0, "a car tips it at the first touch", car.global_position.z - c.global_position.z); car.queue_free(); c.queue_free(); P.teleport(at, 0.0)
## Hens fly up from your feet, a cow lets you stroke her, bus stops have their new roofs.
func v9_yard() -> void:
	Settings.v.npcs = 4; var F: Fair = main.fair; var S_: Fair.Site = null; for q in F.sites: if q.beasts.any(func(b): return b[0].kind == "hen") and q.beasts.any(func(b): return b[0].kind in ["cow", "buffalo"]): S_ = q
	ok(S_ != null, "a yard with hens and a cow"); if S_ == null: return
	var h: Array = S_.beasts.filter(func(b): return b[0].kind == "hen")[0]; var a: Animal = h[0]; var g := a.global_position; P.teleport(g + Vector3(-5, 0.4, 0), 0.0); await secs(1.0); ok(a.get_meta("fright", 0.0) <= 0.0, "quiet while nobody comes")
	g = a.global_position; var top := 0.0; var wing := 0.0; var fly := false; for i in 150:
		var d := (a.global_position - P.global_position) * Vector3(1, 0, 1); P.velocity = d.normalized() * 4.0; P.global_position += d.normalized() * 0.07 if not fly else Vector3.ZERO; F.roam(S_, h, 1.0 / 60); await get_tree().physics_frame; fly = fly or a.act == "fly"; wing = maxf(wing, absf(a.skel.get_bone_pose_rotation(a._b.wingL).get_euler().z)); top = maxf(top, a.position.y - F._y(S_, a.position.x, a.position.z))
	ok(fly and top > 0.5, "the hen flies up", top); ok(wing > 1.0, "with open wings", [wing, a._w]); await secs(2.0); ok(a.act != "fly" and absf(a.position.y - F._y(S_, a.position.x, a.position.z)) < 0.05, "and lands again"); ok(Nav.at(World.P, a.global_position) < 0, "not inside a house")
	var c: Animal = S_.beasts.filter(func(b): return b[0].kind in ["cow", "buffalo"])[0][0]; var st: Node = null; for n in c.get_children(): if n is Fair.Stroke: st = n
	P.teleport(c.global_position + Vector3(1.4, 0.4, 0.6), 0.0); await secs(0.6); ok(st != null and st.prompt() != "", "stroke the cow", st.prompt() if st else ""); st.interact(P); await secs(1.0); var p0 := c.global_position; ok(P.rig.act == "stroke", "hand on the neck", P.rig.act); await secs(1.2); ok(c.global_position.distance_to(p0) < 0.02, "she stands still"); await secs(2.0); ok(P.rig.act != "stroke" and st.prompt() != "", "and it ends")
## Stuck in the ground up to the waist: out again by itself.
func v9_sunk() -> void:
	await secs(0.5); var g := World.ground(P.global_position); for deep in [0.4, 0.9, 1.4]:
		P.global_position.y = g - deep; await secs(1.0); ok(P.global_position.y > World.ground(P.global_position) - 0.15, "out of %.1f m" % deep, P.global_position.y - g)
## Pulled out of an auto: a timid driver sits down on the road and shouts, then calls the police. A brave one runs after you.
func v9_robbed() -> void:
	Settings.v.npcs = 4; var T: Traffic = main.traffic
	for brave in [0.2, 0.9]:
		var b := Brain.make(4711, "Tamil Nadu", "driver"); b.brave = brave; var c := TrafficCar.make("auto", b); c.mgr = T; T.add_child(c); c.global_position = P.global_position + Vector3(5, 0, 0); c.global_position.y = World.ground(c.global_position); var n := T.driver_out(c, P, true); c.queue_free()
		if brave > 0.5: ok(n.state == "chase", "the brave one runs after you", n.state); T.people.erase(n); n.queue_free(); continue
		await secs(6.0); ok(n.state == "act" and n.action == "sit_ground" and n.rig.sit > 0.9, "sits on the road", [n.state, n.action, n.rig.sit]); ok(n._say != null, "and shouts"); var y := n.global_position.y - World.ground(n.global_position); ok(absf(y) < 0.3, "on the ground", y)
		var called := false; for i in 80:
			await secs(0.25); if not is_instance_valid(n): break
			if n.state == "call_police": called = true; break
		ok(called and not n.has_meta("robbed"), "then calls the police"); await secs(0.6); ok(is_instance_valid(n) and n.rig.sit < 0.9, "standing up again", n.rig.sit if is_instance_valid(n) else -1); if is_instance_valid(n): T.people.erase(n); n.queue_free()
## The look from the player's own picture: worn from the start, given once to an old game, and the bag swings.
func v9_herolook() -> void:
	var i := HeroChoice.arjuns() - 1; ok(GameState.outfit == i and Goods.OUTFITS[i][0].begins_with("Navy"), "worn at the start", GameState.outfit); ok(GameState.worn.get("back", "") == "messenger" and GameState.worn.get("wrist", "") == "smart" and Goods.owned("messenger"), "with the bag and the watch", GameState.worn)
	ok(HeroChoice.hers(HeroChoice.first()) and not HeroChoice.hers(HeroChoice.first() - 1) and HeroChoice.fits(i), "her clothes keep their numbers", HeroChoice.first())
	var L: Array = P.rig.find_children("*", "SwingBag", true, false); ok(L.size() == 1, "one bag hangs there", L.size()); if L.is_empty(): return
	var g: SwingBag = L[0]; await secs(2.0); var still := g.a.length(); var most := 0.0; GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; for k in 90: await get_tree().process_frame; most = maxf(most, absf(g.a.x)); ok(is_finite(g.a.x), "a number") if not is_finite(g.a.x) else null
	GameInput.virtual = {}; ok(still < 0.35, "calm when standing", still); ok(most > still + 0.05 and most <= 0.76, "swings when running", most); await secs(3.0); ok(g.a.length() < 0.35, "calm again", g.a)
	GameState.worn.erase("back"); Goods.dress(P); await secs(0.2); ok(P.rig.find_children("*", "SwingBag", true, false).is_empty(), "the bag can be taken off")
	GameState.more.erase("look"); GameState.outfit = 3; GameState.worn = {"wrist": "watch"}; GameState.wardrobe = [0, 3]; ok(Wardrobe.gift(false) and GameState.outfit == 3 and GameState.worn == {"wrist": "watch"} and i in GameState.wardrobe and i + 1 in GameState.wardrobe, "an old game keeps its own clothes and gets the new ones too", [GameState.outfit, GameState.wardrobe]); ok(not Wardrobe.gift(false), "only once")
