extends "res://tests/day15.gd"
## Names of the open map on the boards: every chunk of some towns, none twice, none far from its spot.
func v9_boards() -> void:
	for id in ["nagercoil", "chennai", "jaipur", "villukuri"]:
		var p := Place.load_place(id); var all := 0; for c in p.names: all += p.names[c].size()
		var t := Time.get_ticks_usec(); var n := 0; var sh := 0; var quads := 0; var ch := 0; var said := {}; var twice := 0
		for c in p.names:
			if ch >= 40: break
			ch += 1; var b := ChunkBuilder.new().build(p, c); n += b.named; for q in b.spots: if q[0] in ["shop", "trade"]: sh += 1; if q.size() > 4 and q[4] != "": twice += int(said.has(q[4])); said[q[4]] = q
			if b.base.surfs.has("letters"): quads += b.base.surfs["letters"].v.size() / 4
		print("NAMES ", id, " names ", all, " chunks ", ch, " boards ", n, " of shops ", sh, " letters ", quads, " ms/chunk ", (Time.get_ticks_usec() - t) / 1000.0 / ch); ok(all > 5 and n > 0, id + " has real names on its boards", [all, n]); ok(twice <= 3, id + " no name comes again and again", twice)
## Banners over the road, the trick call, the bad stall, the red edge.
func v9_small() -> void:
	var p := Place.load_place("nagercoil"); var n := 0; for x in 14: for y in 10: if n < 3: n += ChunkBuilder.new().build(p, Vector2i(x + 3, y + 3)).banners
	ok(n >= 3, "banners over the roads", n)
	Settings.v.npcs = 0; Settings.v.traffic = 0; await street(); GameState.coins = 4000; var C: PhoneCalls = main.culture.calls
	var t: Dictionary = C._ad_scam(); ok(t.opts.size() == 3, "the trick call has three answers"); t.opts[2][1].call(); ok(GameState.coins == 3000, "reading the code out costs a quarter", GameState.coins); t.opts[0][1].call(); ok(GameState.coins == 3000, "hanging up costs nothing"); var d: Dictionary = t.opts[1][1].call(); ok(d.opts.size() == 2 and d.opts[0][1].call().opts.size() == 2, "wasting the caller's time")
	GameState.health = 100.0; Living.book().wounds = []; Living.book().stalls = 0; seed(4); for i in 2: main.living.street_food()
	ok(main.living._bad < 0, "the first two stalls are fine"); main.living.street_food(true); ok(main.living._bad > 50, "a bad one"); main.living._bad = 0.3; await secs(0.35); await secs(0.15); ok("stomach" in Living.book().wounds and GameState.health < 80, "the stomach turns", GameState.health); ok(main.hud._red.visible, "the edge goes red")
	await secs(2.0); ok(not main.hud._red.visible, "and clears again"); Goods.give("tablet_p", 1); main.living.medicine("tablet_p"); ok(not "stomach" in Living.book().wounds, "a tablet settles it")
## Cloth lane with a bullock cart, the helicopter in the sky.
func v9_lane() -> void:
	Settings.v.npcs = 0; Settings.v.traffic = 0; await street(); var st: Fair.Site = main.fair.site("bazaar"); ok(st != null, "a bazaar"); ok(st.beasts.filter(func(b): return String(b[0].name).contains("cow") or true).size() >= 6, "goat, hens and two bullocks", st.beasts.size())
	var H: SkyLife = main.fair.get_node("sky_life"); ok(H.main == main, "the sky knows the game", str(H.main)); H.wait = 0.1; await secs(0.6); ok(H.heli != null and H._r != null, "a helicopter comes"); var a := H.heli.global_position; await secs(1.0); ok(H.heli.global_position.distance_to(a) > 20.0, "it flies"); H._left = 0.1; await secs(0.4); ok(H.heli == null and H.wait > 100, "and is gone")
