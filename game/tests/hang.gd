extends "res://tests/new.gd"
## The guard against hanging: slow pictures are written down, a dead game is noticed, the long Escape frees the keys. --script=hang
func v9_keys() -> void:
	for q in [main.phone, main.bag]: q.open(); await secs(0.2); ok(main.watch.holders().size() == 1, "a page holds the keys"); main.watch.free_keys(); ok(main.watch.holders().is_empty() and GameInput.enabled, "set free"); await secs(0.2)
	var said := []; TalkScene.play(main, {}, [{"w": "Amma", "t": "Did you eat?", "opts": [["Yes", [["You", "Yes."]]], ["No", func(): said.append(1); return []]]}]); await secs(0.6); ok(TalkScene.on != null and TalkScene.on.opts.size() == 2, "a question is asked")
	for k in 2: Input.action_press("pause"); await secs(0.05); Input.action_release("pause"); await secs(0.6)
	ok(said.size() == 1 and TalkScene.on == null, "Escape answers the question with the last answer"); ok(GameInput.enabled, "keys are back")
	TalkScene.play(main, {}, [["Amma", "One"], ["Amma", "Two"]]); await secs(0.4); main.watch.free_keys(); ok(TalkScene.on == null and GameInput.enabled, "a talk is ended")
func v9_guard() -> void:
	var w: Watchdog = main.watch; w.begin(); w._again = false; await secs(0.3); ok(w._th != null and w._th.is_alive(), "the guard runs"); ok(FileAccess.get_file_as_string(Watchdog.DIR + "hanging.txt").contains("MAZINDI"), "a head is written")
	Watchdog.mark("test of a slow picture"); OS.delay_msec(400); await get_tree().process_frame; await get_tree().process_frame; w._write(); ok(FileAccess.get_file_as_string(Watchdog.DIR + "hanging.txt").contains("test of a slow picture"), "slow picture written with its reason")
	Watchdog.mark("test of standing still"); OS.delay_msec(6500); await secs(0.2); ok(FileAccess.get_file_as_string(Watchdog.DIR + "stood_still.txt").contains("test of standing still"), "standing still noticed from outside")
	ok(Settings.card("AMD Radeon(TM) RX Vega 11 Graphics") != "good", "built-in graphics stop at Medium")
## The voices speak in a program of their own; here a small script stands in for it.
func v9_speech() -> void:
	var f := ProjectSettings.globalize_path("user://speaker.sh"); var log_ := ProjectSettings.globalize_path("user://spoken.txt"); var w := FileAccess.open(f, FileAccess.WRITE)
	w.store_string("#!/bin/bash\nprintf 'V\\t0\\tMicrosoft Heera\\ten-IN\\nV\\t1\\tMicrosoft Ravi\\ten-IN\\nV\\t2\\tMicrosoft Ravi Desktop\\ten-IN\\nV\\t3\\tMicrosoft Valluvar\\tta-IN\\nREADY\\n'\nwhile read -r l; do [ \"$l\" = DIE ] && exit 3; echo \"$l\" >> '%s'; done\n" % log_); w.close(); OS.execute("chmod", ["+x", f]); OS.execute("rm", ["-f", log_])
	Voice.close(); Voice.off = false; Voice._falls = 0; Voice._all.clear(); Voice._own.clear(); Voice.helper = f; Settings.v.voices = true; Settings.v.volume = 1.0; Settings.v.vol_talk = 1.0; Voice.voices(); await secs(0.8); ok(Voice.voices().size() == 2 and Voice._own.has("ta"), "two voices, each once, and the Tamil one", [Voice._all, Voice._own])
	var t0 := Time.get_ticks_usec(); for i in 40: Voice.say("Line number %d, and it is cut off." % i, i, i % 2 == 0, 1.0, true); Voice.hush()
	ok(Time.get_ticks_usec() - t0 < 60000, "forty cut off lines hold nobody up", (Time.get_ticks_usec() - t0) / 1000.0); await secs(0.5); var L := FileAccess.get_file_as_string(log_).split("\n", false); ok(L.size() == 80 and L[78].begins_with("S\t0\t") == false and L[78].contains("number 39"), "all of them arrive", L.size())
	for k in 3: Voice.voices(); await secs(0.5); Voice._send("DIE"); await secs(0.5); Voice._send("X")
	ok(Voice.off and is_inside_tree(), "the program falls over three times: silence, and the game goes on", Voice._falls); Voice.say("Nobody hears this", 1, true, 1.0, true); Voice.close(); Voice.helper = ""; Voice.off = false; Voice._falls = 0
