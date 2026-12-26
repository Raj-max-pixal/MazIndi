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
