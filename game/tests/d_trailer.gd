extends "res://tests/pic_night.gd"
## Pictures of the trailer. --part=trailer [--at=1.2,3] --out=
func p_trailer() -> void:
	var at := []; for a in OS.get_cmdline_user_args(): if a.begins_with("--at="): for x in a.substr(5).split(","): at.append(float(x))
	if at.is_empty(): at = [1.5, 5.4, 8.0, 11.5, 14.5, 17.5, 21.5, 25.0, 27.5, 30.0, 32.2, 33.8, 36.5, 40.0, 43.0]
	main.menu.close(); var t0 := Time.get_ticks_msec(); main.show_trailer(); var T: Trailer = main.trailer; print("BUILT ms ", Time.get_ticks_msec() - t0); T.set_process(false); await get_tree().create_timer(0.5).timeout
	for x in at: 
		for i in 12: T.seek(x); await get_tree().process_frame
		await shot("d_tr_%04.1f" % x)
