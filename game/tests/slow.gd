extends "res://tests/perf.gd"
## Who makes the slow frames? Every system is called by a stopwatch instead of by the engine; frames over 25 ms tell their three most expensive ones. --script=slow [--ngc]
var watch: Watch
class Watch extends Node:
	var sys: Array = []; var kind := {}; var cost := {}; var frame := {}; var log_: Array = []; var last := 0; var note := ""; var peak := {}
	func take(root: Node, depth: int) -> void:
		for c in root.get_children():
			if c == self or c == get_parent() and false: continue
			var s: Script = c.get_script(); if s and (c.is_processing() or c.is_physics_processing()) and not c is CharacterBody3D: sys.append(c); kind[c] = [c.is_processing(), c.is_physics_processing(), s.get_global_name() if s.get_global_name() != "" else s.resource_path.get_file()]; c.set_process(false); c.set_physics_process(false)
			if depth > 0: take(c, depth - 1)
	func _run(c: Node, f: String, dt: float) -> void: var t := Time.get_ticks_usec(); c.call(f, dt); var u := Time.get_ticks_usec() - t; var n: String = kind[c][2] + (" ph" if f == "_physics_process" else ""); frame[n] = frame.get(n, 0) + u; cost[n] = cost.get(n, 0) + u; peak[n] = maxi(peak.get(n, 0), u)
	func _process(dt: float) -> void:
		var t := Time.get_ticks_usec(); var ms := (t - last) / 1000.0; last = t; if ms > 25.0: var K := frame.keys(); K.sort_custom(func(a, b): return frame[a] > frame[b]); log_.append("%.0f ms: %s" % [ms, ", ".join(K.slice(0, 3).map(func(k): return "%s %.1f" % [k, frame[k] / 1000.0]))])
		frame = {}; for c in sys: if is_instance_valid(c) and kind[c][0] and c.can_process(): _run(c, "_process", dt)
	func _physics_process(dt: float) -> void: for c in sys: if is_instance_valid(c) and kind[c][1] and c.can_process(): _run(c, "_physics_process", dt)
func run(n: String, v: float) -> void:
	if watch == null: watch = Watch.new(); watch.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(watch); watch.take(main, 2); print("systems ", watch.sys.size())
	watch.log_.clear(); watch.cost.clear(); watch.peak.clear(); await super(n, v); var K := watch.peak.keys(); K.sort_custom(func(a, b): return watch.peak[a] > watch.peak[b]); print("PEAK ", ", ".join(K.slice(0, 9).map(func(k): return "%s %.1f" % [k, watch.peak[k] / 1000.0]))); K.sort_custom(func(a, b): return watch.cost[a] > watch.cost[b]); print("SUM ms per s ", ", ".join(K.slice(0, 9).map(func(k): return "%s %.0f" % [k, watch.cost[k] / 1000.0 / (10.0 if v == 0 else 20.0)])))
	for l in watch.log_.slice(0, 24): print("   ", l)
