extends "res://tests/night_world.gd"
## What each script costs per frame: calls every _process and _physics_process by hand and times it. --script=cost2 --part=scripts
func v9_scripts() -> void:
	Settings.v.npcs = 14; Settings.v.traffic = 7; await street(); await secs(8.0); var a := []; var b := []
	for i in 200: await get_tree().process_frame; a.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0); b.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
	a.sort(); b.sort(); print("NOTE process %.2f ms   physics %.2f ms   slowest %.1f %.1f   nodes %d" % [a[100], b[100], a[-3], b[-3], Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	var S := {}; var todo: Array[Node] = [get_tree().root]; var all: Array[Node] = []
	while todo.size() > 0: var n: Node = todo.pop_back(); all.append(n); todo.append_array(n.get_children())
	for k in 12:
		for n in all:
			if not is_instance_valid(n) or n == self or n.get_script() == null or not n.can_process(): continue
			var s: String = n.get_script().resource_path.get_file(); for m in ["_process", "_physics_process"]:
				if not n.has_method(m) or not (n.is_processing() if m == "_process" else n.is_physics_processing()): continue
				var t := Time.get_ticks_usec(); n.call(m, 0.016); var d := Time.get_ticks_usec() - t; var q: Array = S.get_or_add(s + " " + m, [0, 0, 0]); q[0] += d; q[1] += 1; q[2] = maxi(q[2], d)
		await get_tree().process_frame
	var o := []; var sum := 0.0; for s in S: o.append([S[s][0] / 12000.0, s, S[s][1] / 12, S[s][2] / 1000.0]); sum += S[s][0] / 12000.0
	o.sort_custom(func(x, y): return x[0] > y[0]); print("NOTE scripts together %.2f ms" % sum); for q in o.slice(0, 28): print("NOTE %.3f ms  %s  x%d  worst %.2f" % q)
	ok(true, "measured")
## Who among the standing people is awake, and how far away.
func v9_awake() -> void:
	Settings.v.npcs = 14; Settings.v.traffic = 7; await street(); await secs(6.0); var S := {}; for n in main.find_children("*", "Node3D", true, false):
		if n.get_script() == null or n.get_script().resource_path != "" or not n.is_processing(): continue
		var p: Node = n.get_parent(); var k: String = "%s | %s" % ["Person" if n is Interior.Person else ("Site" if n is Fair.Site else ("Spot" if n is Fair.Spot else n.get_class())), (p.kind if "kind" in p else p.name) if not p is Fair.Site else "site " + p.kind]; if p.get_script(): k += " " + p.get_script().resource_path.get_file()
		var d: float = n.global_position.distance_to(P.global_position); var q: Array = S.get_or_add(k, [0, 1e9]); q[0] += 1; q[1] = minf(q[1], d)
	var o := []; for k in S: o.append([S[k][0], k, S[k][1]])
	o.sort_custom(func(x, y): return x[0] > y[0]); for q in o.slice(0, 24): print("NOTE %d  %s  nearest %.0f m" % q)
	ok(true, "counted")
