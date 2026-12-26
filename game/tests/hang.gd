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
	Voice._slow = 0; Voice._timed(Time.get_ticks_msec() - 500); Voice._timed(Time.get_ticks_msec() - 500); ok(Voice.off, "slow speech is left alone"); Voice.off = false
	ok(Settings.card("AMD Radeon(TM) RX Vega 11 Graphics") != "good", "built-in graphics stop at Medium")
