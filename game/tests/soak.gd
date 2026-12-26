extends "res://tests/look9.gd"
## Long play with a real picture: many places, rooms, maps and pages one after the other. Prints memory after each round, so that growth is seen.
## --script=soak --watch [--rounds=2]
func mb() -> String: return "%s, orphans %d, files %d MB" % [Watchdog.room(), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), rss()]
func rss() -> int:
	var f := FileAccess.open("/proc/self/status", FileAccess.READ); if not f: return 0
	for l in f.get_as_text().split("\n"): if l.begins_with("VmRSS"): return int(l.replace("VmRSS:", "")) / 1024
	return 0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; Settings.use_preset("MEDIUM"); Settings.v.auto = false; Settings.v.adaptive = false; P = main.player; while main.state != 0: await get_tree().process_frame
	main.watch._path = ProjectSettings.globalize_path(Watchdog.DIR); DirAccess.make_dir_recursive_absolute(Watchdog.DIR); print("start  ", mb())
	var L := ["chennai", "madurai", "coimbatore", "nagercoil", "chennai", "madurai"]; for i in L.size():
		if not Place.index().has(L[i]): print("no ", L[i]); continue
		if i == 0: main.new_game(L[i])
		else: main.travel(L[i])
		while main.state != 2: await get_tree().process_frame
		await secs(2.0); print(L[i], " arrived  ", mb()); _find_road()
		for k in 6: print("hop ", k, " ", mb()); var e := randi() % World.P.elen.size(); P.teleport(World.P.along(e, 1.0)[0] + Vector3.UP * 0.4, 0.0); await secs(3.0)
		print(L[i], " walked   ", mb())
		for k in 3: main.pause(); main.menu.open("map"); await secs(0.25); main.menu.open("travel"); await secs(0.35); main.resume(); await secs(0.2)
		print(L[i], " maps     ", mb())
		for t in ["home", "tea", "gym", "grocery"]:
			var q = main.life.nearest(t, P.global_position); if q == null or q.is_empty(): continue
			main.life.go_in(q); await secs(1.0); main.life.go_out(); await secs(0.3)
		print(L[i], " rooms    ", mb())
	main.watch._write(); print(FileAccess.get_file_as_string(Watchdog.DIR + "hanging.txt").right(5000)); get_tree().quit()
