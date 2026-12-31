extends "res://tests/new.gd"
## How long the map takes: opening, dragging, zooming. --script=mapt --part=time
func v9_time() -> void:
	for id in ["chennai", "nagercoil"]:
		main.new_game(id); while main.state != 2: await get_tree().process_frame
		await secs(1.0); var M = main.menu; var t := Time.get_ticks_usec(); main.pause(); M.open("map"); var a := Time.get_ticks_usec() - t; t = Time.get_ticks_usec(); await get_tree().process_frame; await get_tree().process_frame; var b := Time.get_ticks_usec() - t; print("NOTE open ", id, " ", a / 1000, " ms, first picture ", b / 1000)
		for z in [6000.0, 1350.0, 420.0, 200.0, 60.0, 10.0]:
			var B: BigMap = M._big; if B._fly: B._fly.kill()
			B.z = z; B.at = B.here(); B._sync(); await get_tree().process_frame; var worst := 0; var sum := 0; for i in 12:
				B.at += Vector2(8, 3) / z; B._sync(); t = Time.get_ticks_usec(); await get_tree().process_frame; var d := Time.get_ticks_usec() - t; sum += d; worst = maxi(worst, d)
			t = Time.get_ticks_usec(); B._over_time() if B.has_method("_over_time") else null; print("NOTE ", id, " zoom ", z, " mean ", sum / 12000, " ms worst ", worst / 1000)
			ok(worst < 60000, "drag at %d" % z, worst / 1000)
		main.resume()
