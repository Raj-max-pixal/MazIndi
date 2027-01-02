extends Node
## Persistent options + graphics presets. Everything here takes effect immediately.
signal changed
## Premium is the same game drawn by the big renderer: bounced light, mirror reflections, soft shadows. It needs a real graphics card, so the game starts itself again in that mode.
const PREMIUM := {"target_height": 1440, "shadows": 4, "view_chunks": 4, "detail_range": 260.0, "npcs": 60, "traffic": 24, "texture": 2, "msaa": 1, "glow": true}
## Max (called Ultra Pro before 0.21) is Premium with everything at its top: for a strong gaming PC with 8 GB of graphics memory or more. It is only ever chosen by hand.
const PRO := {"target_height": 2160, "shadows": 4, "view_chunks": 6, "detail_range": 460.0, "npcs": 120, "traffic": 40, "texture": 2, "msaa": 1, "glow": true}
var pro := false
## Premium on graphics inside the processor: the film light stays, what makes such a chip stop answering goes.
const PREMIUM_LITE := {"target_height": 1080, "shadows": 2, "view_chunks": 2, "detail_range": 110.0, "npcs": 24, "traffic": 12, "texture": 1, "msaa": 0, "glow": true}
func inside() -> bool: return card(RenderingServer.get_video_adapter_name()) == "weak"
func _best() -> Dictionary: return PRO if pro else (PREMIUM_LITE if inside() else PREMIUM)
const PATH := "user://settings.cfg"
const PRESETS := {
	"VERY LOW": {"target_height": 810, "shadows": 0, "view_chunks": 1, "detail_range": 45.0, "npcs": 9, "traffic": 5, "texture": 0, "msaa": 0, "glow": false},
	"LOW": {"target_height": 1080, "shadows": 1, "view_chunks": 1, "detail_range": 65.0, "npcs": 14, "traffic": 7, "texture": 1, "msaa": 1, "glow": true},
	"MEDIUM": {"target_height": 1080, "shadows": 2, "view_chunks": 2, "detail_range": 100.0, "npcs": 24, "traffic": 12, "texture": 1, "msaa": 1, "glow": true},
	"HIGH": {"target_height": 1440, "shadows": 3, "view_chunks": 3, "detail_range": 150.0, "npcs": 38, "traffic": 16, "texture": 2, "msaa": 2, "glow": true},
	"ULTRA": {"target_height": 2160, "shadows": 4, "view_chunks": 5, "detail_range": 340.0, "npcs": 80, "traffic": 28, "texture": 2, "msaa": 2, "glow": true},
}
var v := {
	"film": true,
	"preset": "LOW", "target_height": 1080, "shadows": 1, "view_chunks": 1, "detail_range": 65.0, "npcs": 14, "traffic": 7, "texture": 1, "msaa": 1, "glow": true, "auto": true, "rays": 0, "auto_most": 3, "steady": 0,
	"adaptive": true, "vsync": true, "show_fps": true, "fullscreen": true, "fov": 68.0, "mouse_sens": 1.0, "invert_y": false, "volume": 0.8, "music": 0.6,
	"control_mode": 0, "cam_index": 0, "cam_enabled": false, "cam_preview": true, "cam_sensitivity": 1.0, "cam_confidence": 0.6, "cam_hands": true, "cam_face": false, "stealth_turn": false, "voices": true, "local_talk": true, "weather": 0,
	"keys": {}, "text": 1, "subs": true, "life": 1, "calm": false, "speed_blur": true, "shots": true, "run_lock": false, "pad_sens": 1.0, "vol_talk": 1.0, "vol_city": 1.0,
	"opening": true, "taught": false, "dive": true, "rides": true, "night_shut": false, "signs": true, "ratings": true, "events": true, "attacks": true, "local_ai": true, "helper": true, "helper_lang": 0,
}
var persist := true
var premium_note := ""          # why Premium did not start last time
var _adapt := 1.0
var _drops := 0
var _slow := 0.0
var _fast := 0.0

## People and cars that are not in the public source lie in a pack beside the game. It has to be there before anything looks for a model.
func _init() -> void:
	if OS.has_feature("web") or OS.has_feature("editor"): return
	var f := OS.get_executable_path().get_base_dir() + "/people.pck"; if FileAccess.file_exists(f): ProjectSettings.load_resource_pack(f, false)
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var c := ConfigFile.new()
	if c.load(PATH) == OK:
		for k in v:
			var x = c.get_value("settings", k, v[k])
			if typeof(x) == typeof(v[k]): v[k] = x
	elif not Web.on() and not "--premium" in OS.get_cmdline_user_args(): v.preset = first(RenderingServer.get_video_adapter_name(), OS.get_processor_count())      # the very first start: a level that fits this computer, then it adjusts itself
	if PRESETS.has(v.preset): v.merge(PRESETS[v.preset], true)      # presets get better with new versions
	if Web.on() and c.get_value("web", "set", 0) < 2:      # browsers draw slower than the Windows version: start light, everything can be raised in Settings
		v.fullscreen = false; v.preset = "CUSTOM"; var phone := OS.has_feature("web_android") or OS.has_feature("web_ios")
		v.merge({"target_height": 540 if phone else 720, "shadows": 0 if phone else 1, "view_chunks": 1, "detail_range": 40.0 if phone else 55.0, "npcs": 7 if phone else 10, "traffic": 4 if phone else 5, "texture": 0 if phone else 1, "msaa": 0, "glow": false}, true)
	var args := OS.get_cmdline_user_args(); if "--ultra" in args and not v.preset in ["HIGH", "ULTRA", "CUSTOM"]: v.preset = "ULTRA"; v.merge(PRESETS.ULTRA, true)
	if args.size() > 0 and not args[0] in ["--ultra", "--premium", "--normal", "--pro"]: persist = false   # tests never touch the player's options
	if persist and not premium() and inside() and not c.get_value("settings", "inside_seen", false):      # older versions took a Vega 11 for a gaming card
		if v.preset in ["HIGH", "ULTRA"] or v.target_height > 1080: v.preset = "MEDIUM"; v.merge(PRESETS.MEDIUM, true)
		v.auto = true; v.auto_most = mini(v.auto_most, 2); c.set_value("settings", "inside_seen", true); c.save(PATH)
	if persist and not Web.on() and not c.get_value("settings", "clear_low", false):      # 0.21: Low is now drawn in full size, as in the measuring run. Who was pushed below it may try again
		if v.preset == "VERY LOW": v.preset = "LOW"; v.merge(PRESETS.LOW, true)
		v.auto_most = maxi(int(v.auto_most), 1); c.set_value("settings", "clear_low", true); c.save(PATH)
	_premium_check(c, args)
	apply.call_deferred()

## Graphics inside the processor (Vega, Iris, UHD): the same levels, drawn with less work where it is hardly seen.
var _shared := -1
func shared() -> bool:
	if _shared < 0: _shared = int(card(RenderingServer.get_video_adapter_name()) == "weak" and not DayNight.rich() or "--shared" in OS.get_cmdline_user_args())
	return _shared == 1
func premium() -> bool: return DayNight.rich()
## Words for the menu about the card this computer draws with. Built-in graphics can run Premium, but slowly.
static func card(n: String) -> String:
	var t := n.to_lower().replace("(tm)", "").replace("  ", " ")
	if RegEx.create_from_string("vega ?(3|5|6|7|8|9|10|11)\\b").search(t) or t.contains("radeon graphics") or RegEx.create_from_string("radeon [6-9][0-9]0m").search(t): return "weak"      # "Radeon RX Vega 11" sounds like a card and sits inside the processor
	for w in ["geforce", "nvidia", "rtx", "gtx", "quadro", "radeon rx", "radeon pro", "arc a", "arc b", "arc(tm) a", "arc(tm) b"]: if t.contains(w): return "good"
	for w in ["llvmpipe", "swiftshader", "basic render", "lavapipe"]: if t.contains(w): return "none"
	return "weak"
## The level of the first start: a real graphics card begins high, built-in graphics low, an old processor very low.
static func first(n: String, cores: int) -> String: var c := card(n); return "HIGH" if c == "good" and cores >= 6 else ("MEDIUM" if c == "good" else ("LOW" if cores >= 6 else "VERY LOW"))
static func premium_args(yes: bool, top := false) -> PackedStringArray: return PackedStringArray(["--rendering-method", "forward_plus", "--", "--premium"] + (["--pro"] if top else [])) if yes else PackedStringArray(["--rendering-method", "gl_compatibility", "--", "--normal"])
## Starts the game again in the other mode. A mark in a file tells the next start whether Premium ever reached the menu.
func switch_premium(yes: bool, top := false) -> bool:
	if Web.on() or yes == premium() and (not yes or top == pro): return false
	if yes and premium(): use_pro(top); return true      # the big renderer runs already: no new start is needed
	_mark("trying" if yes else "off"); var a := premium_args(yes, top); if OS.has_feature("editor"): a = PackedStringArray(["--path", ProjectSettings.globalize_path("res://")]) + a
	if OS.create_process(OS.get_executable_path(), a) <= 0: _mark("off"); return false
	get_tree().quit(); return true
## The normal picture can be drawn through OpenGL or through Direct3D 11. Some AMD drivers end a game in the middle of OpenGL; Direct3D goes another way through the driver.
## The choice lies in override.cfg beside the game, which the engine reads before the window opens.
static func _override() -> String: return OS.get_executable_path().get_base_dir() + "/override.cfg"
static func direct() -> bool: return RenderingServer.get_current_rendering_driver_name() == "opengl3_angle"
static func can_direct() -> bool: return OS.has_feature("windows") and not OS.has_feature("editor") and not DayNight.rich()
static func amd(n: String) -> bool: n = n.to_lower(); return "radeon" in n or "amd" in n or "vega" in n or n.begins_with("ati ")
## Writes the choice down. False when the folder is not ours to write in.
static func put_driver(d3d: bool, path := "") -> bool:
	if path == "": path = _override()
	var c := ConfigFile.new(); c.load(path); c.set_value("rendering", "gl_compatibility/driver", "opengl3_angle" if d3d else "opengl3"); c.set_value("rendering", "gl_compatibility/driver.windows", "opengl3_angle" if d3d else "opengl3"); return c.save(path) == OK
## Starts again with the other way of drawing.
func switch_driver(d3d: bool) -> bool:
	if not can_direct() or d3d == direct() or not persist: return false
	put_driver(d3d); var a := PackedStringArray(["--rendering-method", "gl_compatibility", "--rendering-driver", "opengl3_angle" if d3d else "opengl3", "--", "--normal"])
	if OS.create_process(OS.get_executable_path(), a) <= 0: return false
	get_tree().quit(); return true
func _mark(t: String) -> void: if persist: var f := FileAccess.open("user://premium.txt", FileAccess.WRITE); if f: f.store_string(t)
func _premium_check(c: ConfigFile, args: PackedStringArray) -> void:
	var was := FileAccess.get_file_as_string("user://premium.txt") if FileAccess.file_exists("user://premium.txt") else ""
	if "--premium" in args or "--ultra" in args:
		if premium():
			v.preset = "CUSTOM"; v.auto = false; pro = "--pro" in args; var own := _own(); v.merge(_best(), true); if c.has_section(own) and not (inside() and not c.get_value("premium", "lite", false)): for k in PREMIUM: v[k] = c.get_value(own, k, v[k])
			if inside() and persist: c.set_value("premium", "lite", true); c.save(PATH)
		else: premium_note = "Premium could not start on this graphics chip, so this is Normal."; _mark("off")
	elif was == "trying" and persist: premium_note = "Premium closed before it was ready. This is Normal."; _mark("off")
func _own() -> String: return "ultra_pro" if pro else "premium"
## Between Premium and Max, while the big renderer runs. Each keeps its own changes.
func use_pro(yes: bool) -> void:
	if not premium(): return
	pro = yes; v.merge(_best(), true); var c := ConfigFile.new(); if persist and c.load(PATH) == OK and c.has_section(_own()): for k in PREMIUM: v[k] = c.get_value(_own(), k, v[k])
	v.preset = "CUSTOM"; v.auto = false; _adapt = 1.0; _drops = 0; apply()
## The menu is on the screen: Premium works here.
func premium_ready() -> void: if premium() and persist: _mark("works")

func put(key: String, value) -> void:
	v[key] = value
	if PRESETS.LOW.has(key): v.preset = "CUSTOM"; v.auto = false
	if key == "auto" and value: v.auto_most = 3; if v.preset not in STEPS: v.preset = "LOW"; v.merge(PRESETS.LOW, true)
	apply()

func use_preset(n: String) -> void:
	v.preset = n; v.auto = false; v.merge(PRESETS[n], true); _adapt = 1.0; _drops = 0; apply()

func apply() -> void:
	var w := get_window()
	if DisplayServer.get_name() != "headless":
		if persist:
			var want := Window.MODE_FULLSCREEN if v.fullscreen else Window.MODE_WINDOWED
			if w.mode != want: w.mode = want
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if v.vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = [0, 30, 60][v.steady] if persist else Engine.max_fps
	_scale()
	w.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][v.msaa]
	w.mesh_lod_threshold = [6.0, 3.0, 1.5, 1.0, 0.5][v.shadows] * (0.5 if pro else 1.0)
	w.texture_mipmap_bias = [0.0, -0.35, -0.6][v.texture] - (0.25 if pro else 0.0); w.anisotropic_filtering_level = Viewport.ANISOTROPY_16X if pro else Viewport.ANISOTROPY_8X
	RenderingServer.directional_shadow_atlas_set_size(([256, 2048, 2048, 4096, 8192][v.shadows] if not pro else 16384), v.shadows < 4)
	if DayNight.rich(): _rich(v.shadows)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v.volume, 0.0001)))
	if persist:
		var c := ConfigFile.new(); c.load(PATH)
		for k in v:
			var own: bool = premium() and (PREMIUM.has(k) or k in ["preset", "auto", "auto_most"])      # Premium keeps its own picture settings
			if not own: c.set_value("settings", k, v[k])
			elif PREMIUM.has(k): c.set_value(_own(), k, v[k])
		if Web.on(): c.set_value("web", "set", 2)
		c.save(PATH)
	changed.emit()

## How far the picture may shrink when it is slow. Below 720 lines a face is only a brown spot, so people, shadows and distance give way first.
func floor_() -> float:
	if v.preset == "LOW" or v.preset == "VERY LOW" and v.target_height >= 1080: return 1.0      # the clear picture comes first: shadows, people and distance give way
	var h := minf(float(v.target_height), maxf(float(get_window().size.y), 1.0)); return clampf(900.0 / h, 0.75, 1.0) if v.preset != "VERY LOW" else 0.89
func _scale() -> void:
	var h := float(get_window().size.y)
	var w := get_window(); var k := clampf(float(mini(v.target_height, 1080) if shared() else v.target_height) / maxf(h, 1.0), 0.25, 2.0 if v.target_height >= 2160 else 1.0) * _adapt      # 4K is drawn in full and scaled down on a smaller screen
	w.scaling_3d_scale = k; if not DayNight.rich(): return
	w.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if k < 0.99 else Viewport.SCALING_3D_MODE_BILINEAR; w.use_taa = k >= 0.99 and k < 1.3; w.use_debanding = true
## Gaming PCs: how finely light, contact shadows and reflections are computed.
func _rich(q: int) -> void:
	var R := RenderingServer; var top := q >= 4; R.directional_soft_shadow_filter_set_quality(R.SHADOW_QUALITY_SOFT_ULTRA if top else R.SHADOW_QUALITY_SOFT_HIGH); R.positional_soft_shadow_filter_set_quality(R.SHADOW_QUALITY_SOFT_HIGH if top else R.SHADOW_QUALITY_SOFT_MEDIUM)
	R.environment_set_ssao_quality(R.ENV_SSAO_QUALITY_ULTRA if top else R.ENV_SSAO_QUALITY_MEDIUM, not top, 0.5, 3, 60, 340); R.environment_set_ssil_quality(R.ENV_SSIL_QUALITY_HIGH if top else R.ENV_SSIL_QUALITY_MEDIUM, not top, 0.5, 4, 50, 300)
	R.environment_set_sdfgi_ray_count(R.ENV_SDFGI_RAY_COUNT_64 if top else R.ENV_SDFGI_RAY_COUNT_16); R.gi_set_use_half_resolution(not top); R.environment_set_volumetric_fog_volume_size(128 if top else 64, 128 if top else 64); 
	if pro: R.environment_set_sdfgi_ray_count(R.ENV_SDFGI_RAY_COUNT_128); R.environment_set_ssil_quality(R.ENV_SSIL_QUALITY_ULTRA, false, 0.5, 4, 50, 300); R.environment_set_volumetric_fog_volume_size(192, 160); R.environment_set_volumetric_fog_filter_active(true); R.positional_soft_shadow_filter_set_quality(R.SHADOW_QUALITY_SOFT_ULTRA)
	R.camera_attributes_set_dof_blur_quality(R.DOF_BLUR_QUALITY_HIGH if top else R.DOF_BLUR_QUALITY_LOW, true); R.camera_attributes_set_dof_blur_bokeh_shape(R.DOF_BOKEH_CIRCLE)

## Finds the best picture this computer can hold: a smooth half minute earns the next preset, a slow one goes back for good.
const STEPS := ["VERY LOW", "LOW", "MEDIUM", "HIGH"]
var _good := 0.0
var _bad := 0.0
signal picked(preset: String)
var most := -1             # built-in graphics share the memory of the computer: above Medium they run out of it
func _auto(dt: float, fps: float) -> void:
	if most < 0: most = 3 if card(RenderingServer.get_video_adapter_name()) == "good" else 2
	var at := STEPS.find(v.preset); if at < 0: return
	_good = _good + dt if fps > 54 and _adapt >= 1.0 else maxf(0.0, _good - dt * 2.0); _bad = _bad + dt if fps < 31 and fps > 1 else maxf(0.0, _bad - dt)
	var to := at
	if _good > 30.0 and at < mini(v.auto_most, most): to = at + 1
	elif _bad > 8.0 and at > 0: to = at - 1; v.auto_most = to
	if at == 0 and _bad > 8.0 and v.target_height > 810 and fps < 25: _bad = 0.0; v.target_height = 810; apply(); return      # only when nothing else helped
	if to == at: return
	_good = 0.0; _bad = 0.0; use_preset(STEPS[to]); v.auto = true; if to == 0 and at == 1: v.target_height = 1080
	apply(); picked.emit(STEPS[to])
func _process(dt: float) -> void:
	if v.auto and v.steady != 1 and persist and not Web.on() and dt < 1.0 and not get_tree().paused and get_tree().get_first_node_in_group("player") and World.P: _auto(dt, Engine.get_frames_per_second())
	# Adaptive resolution: drop the 3D render scale when under 30 FPS, recover above 50.
	if not v.adaptive: 
		if _adapt != 1.0: _adapt = 1.0; _scale()
		return
	var fps := Engine.get_frames_per_second()
	_slow = _slow + dt if fps < (30 if v.steady != 1 else 26) and fps > 1 else 0.0
	_fast = _fast + dt if fps > 50 else 0.0
	# Every change of size stops the picture for a moment, so it goes down in two big steps and comes back only while that has been working.
	if _slow > 2.5 and _adapt > floor_(): _adapt = floor_(); _slow = 0.0; _drops += 1; _scale()
	elif _fast > 20.0 and _adapt < 1.0 and _drops < 3: _adapt = 1.0; _fast = 0.0; _scale()
