class_name Watchdog extends Node
## Looks after the game itself, on this computer only; nothing is sent anywhere.
## 1. Every picture that takes longer than a quarter of a second is written to user://report/hanging.txt with what was being done.
## 2. A second thread notices when the game stands still for good, writes that down as well, and starts the game again from the last save.
## 3. The long Escape: whatever page, talk or film holds the keys is closed.
const DIR := "user://report/"
const SLOW := 250.0                 # ms
const WAIT := 8                      # half seconds without a picture: written down, so that even an end by the task manager teaches the next start
const DEAD := 60                    # half seconds without a picture: nobody waits longer
static var at := "start"            # what the game is doing now; set by the heavy parts
static var _trail: Array = []       # the last things done
static func mark(t: String) -> void:
	at = t; _trail.append(t); if _trail.size() > 12: _trail.pop_front()
var main: Node
var _beat := 0
var _go := true
var _armed := false                 # only while playing or in the menu, not behind a loading picture
var _th: Thread
var _last := 0
var _lines: PackedStringArray = []
var _flush := 0.0
var _held := 0.0
var _sum := {"pictures": 0, "slow": 0, "worst": 0.0}
var _path := ""
var _again := false
var _memt := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; process_priority = -100
	if not Web.on() and Settings.persist: begin()
func begin() -> void:
	DirAccess.make_dir_recursive_absolute(DIR); _path = ProjectSettings.globalize_path(DIR)
	var f := DIR + "hanging.txt"; if FileAccess.file_exists(f): DirAccess.copy_absolute(f, DIR + "hanging_before.txt")
	var o := FileAccess.open(f, FileAccess.WRITE); if o: o.store_string(head())
	if Settings.persist: _closed()
	_after()
	_again = Settings.persist; _th = Thread.new(); _th.start(_guard)
## The last time the game had to be started again: what it was doing then is made lighter, and the player is told.
var said := ""
func _after() -> void:
	var g := DIR + "started_again.txt"; if not Settings.persist or not FileAccess.file_exists(g): return
	var t := FileAccess.get_file_as_string(g); DirAccess.remove_absolute(g)
	var i := Settings.STEPS.find(Settings.v.preset); if i > 0: Settings.use_preset(Settings.STEPS[i - 1]); said = "The picture is one step lighter now: %s. Settings, Graphics changes it back." % Settings.STEPS[i - 1].capitalize()
	else: said = "Everything goes on from the last save."
## 4. While the game runs, a small file says so; a proper end takes it away. If it is still there at the next start, the game was cut off in the middle:
## the driver, too little memory, the power. What was going on goes into closed_by_itself.txt, and the picture starts one step lighter, so that it does not happen again and again.
const RUN := "user://report/running.txt"
var _run_t := 0.0
func _closed() -> void:
	var was := FileAccess.get_file_as_string(RUN) if FileAccess.file_exists(RUN) else ""; var froze := FileAccess.file_exists(DIR + "started_again.txt")
	if was != "" and not froze:
		var f := DIR + "closed_by_itself.txt"; var o := FileAccess.open(f, FileAccess.READ_WRITE if FileAccess.file_exists(f) else FileAccess.WRITE)
		if o and o.get_length() < 300000: o.seek_end(); o.store_string("%s  found at the next start:\n%s\n%s\n\n" % [Time.get_datetime_string_from_system(false, true), was, _tail()]); o.close()
		var d := other_driver(was, Settings.direct(), Settings.can_direct()); said = after_end(was) if d == 0 else ""
		if d != 0: if FileAccess.file_exists(RUN): DirAccess.remove_absolute(RUN)
		if d != 0 and Settings.switch_driver(d == 1): return
	elif not froze and FileAccess.file_exists(DIR + "closed_by_itself.txt") and not FileAccess.file_exists(Settings._override()) and Settings.amd(RenderingServer.get_video_adapter_name()):      # it happened with an older version
		if Settings.switch_driver(true): return
	_running()
## Which way of drawing to take after the game was cut off: 1 Direct3D, -1 back to OpenGL, 0 as it is.
static func other_driver(was: String, now_direct: bool, can: bool) -> int:
	if not can or was.contains("forward_plus"): return 0
	if was.contains("opengl3_angle") and was.contains("starting"): return -1 if now_direct else 0      # it never came as far as the street
	return 1 if not now_direct and not was.contains("opengl3_angle") and Settings.amd(was) else 0
func after_end(was: String) -> String:
	if was.contains("starting") and not was.contains("forward_plus"): return ""      # ended by hand while loading: nothing to change
	if was.contains("forward_plus"): return "Premium was too much for this computer. This is the normal picture, with all people and places." if not Settings.premium() else ""
	var at_ := was.find("free memory "); if at_ >= 0 and was.substr(at_ + 12).to_int() > 1500 and not was.contains("doing start"): return "Last time it closed by itself. Your last save is safe."      # there was memory enough: a lighter picture would not have helped
	if Settings.v.auto: Settings.v.auto_most = maxi(0, mini(Settings.v.auto_most, Settings.STEPS.find(Settings.v.preset)) - 1)
	var i := Settings.STEPS.find(Settings.v.preset); if i > 0: Settings.use_preset(Settings.STEPS[i - 1]); return "Last time it closed by itself. The picture is one step lighter now: %s. Your last save is safe." % Settings.STEPS[i - 1].capitalize()
	return "Last time it closed by itself. Your last save is safe."
func _running() -> void:
	if not Settings.persist or Web.on(): return
	_run_t = 0.0; var f := FileAccess.open(RUN, FileAccess.WRITE); if f: f.store_string("%s  %s  %s  %s\nin %s, %s, doing %s, before %s\n%s, free memory %d MB, %d min played" % [Time.get_datetime_string_from_system(false, true), ProjectSettings.get_setting("application/config/version"), RenderingServer.get_current_rendering_method() + " " + RenderingServer.get_current_rendering_driver_name(), RenderingServer.get_video_adapter_name(), World.P.id if World.P else "-", "playing" if _armed and main.state == main.PLAY else "starting", at, " > ".join(PackedStringArray(_trail.slice(-5))), room(), int(OS.get_memory_info().free) / 1048576, Time.get_ticks_msec() / 60000])
static func _tail() -> String:      # the last lines the engine wrote before it ended
	var d := "user://logs/"; var best := ""; for n in DirAccess.get_files_at(d): if n != "godot.log" and n.ends_with(".log") and n > best: best = n
	if best == "": return ""
	var L := FileAccess.get_file_as_string(d + best).split("\n"); return "\n".join(L.slice(-30))
static func head() -> String:
	var R := RenderingServer; var m := OS.get_memory_info()
	return "MAZINDI %s  %s\n%s\n%s, %d threads\n%s (%s)\nmemory %d MB, free %d MB\npicture: %s, %s\n\n" % [ProjectSettings.get_setting("application/config/version"), Time.get_datetime_string_from_system(false, true), OS.get_name() + " " + OS.get_version(), OS.get_processor_name(), OS.get_processor_count(), R.get_video_adapter_name(), R.get_current_rendering_method(), m.physical / 1048576, m.available / 1048576, Settings.v.preset, DisplayServer.window_get_size()]
static func room() -> String: return "memory %d MB, picture memory %d MB, things %d" % [OS.get_static_memory_usage() / 1048576, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576, Performance.get_monitor(Performance.OBJECT_NODE_COUNT)]
func note(t: String) -> void: if _path != "": _lines.append(t)
func _process(dt: float) -> void:
	_beat += 1; var t := Time.get_ticks_usec(); var ms := (t - _last) / 1000.0; var playing: bool = main.state == main.PLAY; _armed = main.state != main.LOADING
	if _last > 0 and playing and _path != "":
		_sum.pictures += 1
		if ms > SLOW and Engine.get_process_frames() > 60: _sum.slow += 1; _sum.worst = maxf(_sum.worst, ms); note("%s  %.0f ms  at %s in %s  |  %s" % [Time.get_time_string_from_system(), ms, at, World.P.id if World.P else "-", " > ".join(PackedStringArray(_trail.slice(-6)))])
	_last = t; at = "play"; _memt += dt
	if _memt > 60.0: _memt = 0.0; note("%s  %s, %d pictures a second" % [Time.get_time_string_from_system(), room(), Engine.get_frames_per_second()])
	_flush += dt; if _flush > 5.0 and _lines.size() > 0: _write()
	_run_t += dt; if _run_t > 10.0 and _path != "": _running()
	_escape(dt); _dead_keys(dt); _mem(dt)
## Too little memory ends a game without a word. Long before that the far streets and the old rooms are let go.
var _mem_t := 0.0
var _low := 0
func _mem(dt: float) -> void:
	_mem_t += dt; if _mem_t < 15.0 or not Settings.persist or main.state != main.PLAY: return
	_mem_t = 0.0; var free: int = int(OS.get_memory_info().get("available", OS.get_memory_info().free)) / 1048576; if free <= 0 or free > 700: _low = 0; return
	_low += 1; if _low != 2: return      # twice in a row
	note("Only %d MB of memory left, the picture goes one step down" % free); var i := Settings.STEPS.find(Settings.v.preset); if i > 0: Settings.use_preset(Settings.STEPS[i - 1])
	GameState.toast.emit("This computer is almost full", "Close other programs, please. The picture is a little lighter now."); main.save()
func _write() -> void:
	_flush = 0.0; if _path == "": return
	var f := FileAccess.open(DIR + "hanging.txt", FileAccess.READ_WRITE)
	if f and f.get_length() < 400000: f.seek_end(); f.store_string("\n".join(_lines) + "\n")
	_lines.clear()
## Runs beside the game. It counts its own steps instead of looking at the clock, so a computer that slept is not a game that stands still.
func _guard() -> void:
	var was := -1; var n := 0; var told := false
	while _go:
		OS.delay_msec(500)
		if not _armed or _beat != was:
			was = _beat; n = 0; if told: told = false; DirAccess.remove_absolute(_path.path_join("started_again.txt"))      # it goes on: no harm done
			continue
		n += 1
		if n == WAIT and not told: told = true; _tell("The game stood still for 4 seconds"); _leave_word()
		if n == DEAD:
			_tell("The game stood still for 30 seconds and was started again")
			_leave_word()
			if _again and not OS.has_feature("editor"): OS.create_process(OS.get_executable_path(), Settings.premium_args(false)); OS.kill(OS.get_process_id())
func _leave_word() -> void: var g := FileAccess.open(_path.path_join("started_again.txt"), FileAccess.WRITE); if g: g.store_string(at); g.close()
func _tell(t: String) -> void:
	var f := FileAccess.open(_path.path_join("stood_still.txt"), FileAccess.READ_WRITE if FileAccess.file_exists(_path.path_join("stood_still.txt")) else FileAccess.WRITE); if not f: return
	f.seek_end(); f.store_string("%s  %s  |  doing: %s  |  before: %s\n" % [Time.get_datetime_string_from_system(false, true), t, at, " > ".join(PackedStringArray(_trail))]); f.close()
func _exit_tree() -> void:
	Voice.close()
	_go = false; if _th: _th.wait_to_finish()
	if Settings.persist and _path != "" and FileAccess.file_exists(RUN): DirAccess.remove_absolute(RUN)
	if _path != "" and _sum.pictures > 0: note("End: %d pictures, %d of them slow, the slowest %.0f ms, %s" % [_sum.pictures, _sum.slow, _sum.worst, room()]); _write()

## Escape held for one second closes everything that holds the keys and opens the pause menu.
func _escape(dt: float) -> void:
	if main.state != main.PLAY: _held = 0.0; return
	_held = _held + dt if Input.is_physical_key_pressed(KEY_ESCAPE) else 0.0
	if _held > 1.0: _held = 0.0; free_keys(); main.pause()
## The street is on the screen, nothing holds the keys, and still none works: that must not last.
var _mute := 0.0
func _dead_keys(dt: float) -> void:
	var lost: bool = main.state == main.PLAY and not GameInput.enabled and TalkScene.on == null and main.dive.t < 0 and holders().is_empty() and not main.life.asking()
	_mute = _mute + dt if lost else 0.0
	if _mute > 5.0: _mute = 0.0; note("Keys were dead without a reason"); free_keys()
	if main.state == main.PLAY and get_tree().paused and not main.helper.ui.on: _stuck_pause += dt; if _stuck_pause > 3.0: _stuck_pause = 0.0; get_tree().paused = false; note("The street stood still without a reason")
	else: _stuck_pause = 0.0
var _stuck_pause := 0.0
func holders() -> Array:
	var o := []; for q in [["shop", main.store], ["phone", main.phone], ["bag", main.bag], ["typing", main.typing], ["helper", main.helper.ui], ["garage", main.garage_page], ["wheel", main.sky_wheel], ["board", main.board], ["game", main.sport]]: if q[1].on: o.append(q)
	return o
func free_keys() -> void:
	var L := holders(); note("Keys set free from: " + (", ".join(PackedStringArray(L.map(func(q): return q[0]))) if L.size() > 0 else "nothing") + (", talk" if TalkScene.on else ""))
	if TalkScene.on: TalkScene.drop()
	for q in L:
		if q[0] == "game": q[1].quit()
		else: q[1].close()
		q[1].on = false
	if main.dive.t >= 0: main.dive.stop()
	main.life.close(); main.hud.visible = true; main.hud.root.visible = true; main.film.stop(); main.cam.active = true; if main.player.visible: main.cam.cam.current = true
	GameInput.enabled = true
