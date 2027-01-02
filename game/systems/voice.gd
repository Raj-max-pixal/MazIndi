class_name Voice
## Speaks lines aloud with the voices already installed in Windows. Nothing is sent anywhere; without a voice it stays silent.
static var _all: Array = []
static var _asked := false
static var _own := {}              # installed voices for ta, ml, kn, te
## The voices of Windows speak in a small program of their own, MAZINDI-voice.exe. The engine can do it too, but there a line that is cut off in the middle
## is touched by two threads at once, which ended the whole game now and then (most of all during phone calls), and every line held the picture for a moment.
## Here the worst that can happen is that the voices fall silent.
static var off := false
static var helper := ""             # tests put their own program here
static var _pipe := {}
static var _th: Thread = null
static var _falls := 0
static var _until := 0              # when the line that is being spoken will be over
static func _program() -> String:
	if helper != "": return helper
	return OS.get_executable_path().get_base_dir().path_join("MAZINDI-voice.exe") if OS.get_name() == "Windows" else ""
static func _start() -> void:
	var f := _program(); if f == "" or not FileAccess.file_exists(f): off = true; return
	_pipe = OS.execute_with_pipe(f, []); if _pipe.is_empty(): off = true; return
	_th = Thread.new(); _th.start(_hear.bind(_pipe.stdio))
## Beside the game: the list of voices comes line by line and ends with READY.
static func _hear(io: FileAccess) -> Array:
	var o := []; for i in 400:
		var l := io.get_line(); if l.begins_with("V\t"): o.append(l.split("\t"))
		elif l.begins_with("READY") or io.get_error() != OK: break
	return o
static func _alive() -> bool: return not _pipe.is_empty() and OS.is_process_running(_pipe.pid)
static func _send(t: String) -> bool:
	if off or _pipe.is_empty(): return false
	if not _alive():      # it fell over: once more, and after the third time it is left alone
		_falls += 1; _pipe = {}; _asked = false; _all.clear(); _own.clear(); if _falls >= 3: off = true
		return false
	_pipe.stdio.store_string(t + "\n"); _pipe.stdio.flush(); return true
static func _speak(t: String, id: String, vol: int, pitch: float, pace: float, _n: int, cut: bool) -> void:
	if off or not cut and _busy(): return
	if _send("S\t%s\t%d\t%.3f\t%.3f\t%s" % [id, vol, pitch, pace, t.replace("\t", " ").replace("\n", " ").left(600)]): _until = Time.get_ticks_msec() + 500 + int(t.length() * 72.0 / maxf(pace, 0.4))
static func _stop() -> void: if _busy(): _until = 0; _send("X")
static func _busy() -> bool: return off or Time.get_ticks_msec() < _until
## The program ends with the game.
static func close() -> void:
	if not _pipe.is_empty() and OS.is_process_running(_pipe.pid): OS.kill(_pipe.pid)
	if _th: _th.wait_to_finish(); _th = null
	_pipe = {}; _asked = false
static func voices() -> Array:
	if not _asked: _asked = true; if not off: _start()
	if _th and not _th.is_alive():      # the list is here
		var v: Array = _th.wait_to_finish(); _th = null; var pick := v.filter(func(q): return str(q[3]).replace("-", "_").begins_with("en_IN")); if pick.is_empty(): pick = v.filter(func(q): return str(q[3]).begins_with("en"))
		for q in pick: if not _all.any(func(w): return _bare(w[1]) == _bare(str(q[2]))): _all.append([str(q[1]), str(q[2])])      # the same voice can be listed twice
		for q in v: var g := str(q[3]).left(2); if g in ["ta", "ml", "kn", "te"] and not _own.has(g): _own[g] = str(q[1])
	return _all
static func _bare(n: String) -> String: return n.replace("Microsoft ", "").get_slice(" ", 0)
## Recorded Tamil: every line of tools/voice/ta.tsv was spoken by a real Tamil voice model and lies in assets/voice/ta. Heard where Tamil is spoken; the text below stays as it is.
static var story := false            # the people of the story speak Tamil wherever they are
const TA := "res://assets/voice/ta/"
static var _pl: Array = []
static func tamil(t: String, woman: bool) -> AudioStream:
	if not Settings.v.local_talk or World.P == null or not story and Local.LANG.get(World.P.head.state, "") != "ta": return null
	var k := t.get_slice("|", 0).md5_text().left(12); for g in (["f", "m"] if woman else ["m", "f"]): var f: String = TA + k + "_" + g + ".ogg"; if ResourceLoader.exists(f): return load(f)
	return null
## The Tamil words of a line, shown above the English ones.
static var _words: Dictionary = {}
static func words(t: String) -> String:
	if not Settings.v.local_talk or World.P == null or not story and Local.LANG.get(World.P.head.state, "") != "ta": return ""
	if _words.is_empty(): _words = JSON.parse_string(FileAccess.get_file_as_string("res://data/tamil.json"))
	return _words.get(t, "")
static func _play(a: AudioStream, seed_: int, loud: float, first: bool) -> void:
	var T := Engine.get_main_loop() as SceneTree; if T == null: return
	if _pl.is_empty(): for i in 3: var q := AudioStreamPlayer.new(); q.process_mode = Node.PROCESS_MODE_ALWAYS; T.root.add_child(q); _pl.append(q)
	var free: AudioStreamPlayer = _pl[0] if first else null      # the first one belongs to whoever speaks to you, two more to the street
	if not first: for i in [1, 2]: if free == null and not _pl[i].playing: free = _pl[i]
	if free == null: return
	free.stream = a; free.pitch_scale = 0.92 + 0.17 * (absi(hash(seed_)) % 100) / 100.0; free.volume_db = linear_to_db(maxf(0.001, loud * Settings.v.vol_talk)) + 2.0; free.play()
static func _woman(n: String) -> bool: return ["Heera", "Zira", "Hazel", "Susan", "Catherine", "Linda", "Female", "Neerja"].any(func(w): return n.contains(w))
## seed_ keeps one person's pitch and pace the same every time. loud 0..1. Talk to the player interrupts talk in the street.
static func say(t: String, seed_: int, woman: bool, loud := 1.0, first := false) -> void:
	if Settings.v.voices and loud >= 0.06:
		var own := tamil(t, woman); if first and not _pl.is_empty(): _pl[0].stop()
		if own: _play(own, seed_, loud, first); if first: hush_other()
		if own: return
	if not Settings.v.voices or Settings.v.volume <= 0.01 or loud < 0.06 or voices().is_empty() and _own.is_empty(): return
	if not first and _busy(): return
	if t.contains("|"):             # the real voice of that language if Windows has one, else the sounds read aloud
		var g := Local.lang(); if _own.has(g): _speak(t.get_slice("|", 0), _own[g], int(100 * loud * Settings.v.volume * Settings.v.vol_talk), 1.15 if woman else 0.85, 1.0, 0, first); return
		t = t.get_slice("|", 1)
	if _all.is_empty(): return
	var o := _all.filter(func(q): return _woman(q[1]) == woman); var hit := not o.is_empty(); if not hit: o = _all
	var h := absi(hash(seed_)); _speak(t.replace("₹", "rupees "), o[h % o.size()][0], int(100 * loud * Settings.v.volume * Settings.v.vol_talk), (1.0 if hit else (1.35 if woman else 0.72)) * (0.88 + 0.24 * ((h / 7) % 100) / 100.0), 0.95 + 0.25 * ((h / 700) % 100) / 100.0, 0, first)
## Your own voice: [name, pitch, pace]. The first one keeps you silent, the last ones suit an old or a very young grown-up.
const MINE := [["Silent", 0.0, 1.0], ["Calm", 1.0, 0.92], ["Deep", 0.72, 0.95], ["Bright", 1.22, 1.05], ["Quick", 1.05, 1.25], ["Rough", 0.62, 1.05], ["Old", 0.82, 0.78]]
static func mine() -> int: return clampi(int(GameState.more.get("voice", 1)), 0, MINE.size() - 1)
static func me(t: String, woman := false) -> void:
	var q: Array = MINE[mine()]; if q[1] <= 0.0 or not Settings.v.voices or Settings.v.volume <= 0.01 or voices().is_empty(): return
	var o := _all.filter(func(v): return _woman(v[1]) == woman); if o.is_empty(): o = _all
	_speak(t.replace("₹", "rupees "), o[0][0], int(100 * Settings.v.volume * Settings.v.vol_talk), q[1] * (1.0 if _woman(o[0][1]) == woman else (1.3 if woman else 0.75)), q[2], 0, true)
static func hush_other() -> void: if _asked and not _all.is_empty(): _stop()
static func hush() -> void:
	for q in _pl: if is_instance_valid(q): q.stop()
	if _asked and not _all.is_empty(): _stop()
