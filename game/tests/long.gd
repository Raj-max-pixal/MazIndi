extends "res://tests/new.gd"
## Wild play while the guard writes down every slow picture, and memory is watched. --script=long --part=play1..9
func _long(sd: int) -> void:
	main.watch.begin(); main.watch._again = false; var n0 := Performance.get_monitor(Performance.OBJECT_NODE_COUNT); var m0 := OS.get_static_memory_usage() / 1048576
	for r in 2: await _soak(sd + r * 10); print("NOTE round ", r, " things ", Performance.get_monitor(Performance.OBJECT_NODE_COUNT) - n0, " orphans ", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), " objects ", Performance.get_monitor(Performance.OBJECT_COUNT), " MB ", OS.get_static_memory_usage() / 1048576 - m0)
	main.watch._write(); var L := FileAccess.get_file_as_string(Watchdog.DIR + "hanging.txt").split("\n"); for l in L: if " ms " in l or "Keys" in l or "stood" in l: print("NOTE slow ", l.left(230))
func v9_play1() -> void: await _long(1)
func v9_play2() -> void: await _long(2)
func v9_play3() -> void: await _long(3)
func v9_play4() -> void: await _long(4)
