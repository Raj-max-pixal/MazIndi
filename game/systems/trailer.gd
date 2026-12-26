class_name Trailer extends CanvasLayer
## The trailer of the game, 46 seconds, every picture made here by the running game: own little film sets, own music (tools/build_trailer_music.py), own logo.
## A round tower with running letters, a street at night, a milk kiosk, a hand with a phone, a chase through the traffic, a painted wall, the logo.
## The city itself is not drawn meanwhile and only one set is shown at a time, so it runs on weak computers. Any key, click or touch ends it.
signal finished
const BAR := 60.0 / 112.0 * 4.0
const CUT := [0.0, 3 * BAR, 6 * BAR, 9 * BAR, 11 * BAR, 16 * BAR, 18 * BAR, 21.5 * BAR]
const RUN := "shader_type spatial; render_mode unshaded, fog_disabled; uniform sampler2D tex : filter_linear_mipmap, repeat_enable; uniform vec3 col = vec3(0.08,1.0,0.32); uniform float turns=1.0; void fragment(){ vec2 u=vec2(UV.x*turns+TIME*0.022,UV.y*2.0); vec2 G=vec2(620.0,30.0); vec2 g=fract(u*G)-0.5; float w=clamp(1.6-1.5*length(fwidth(u*G)),0.0,1.0); float d=mix(0.55,smoothstep(0.52,0.18,length(g)),w); vec2 q=mix(u,(floor(u*G)+0.5)/G,w); float a=smoothstep(0.45,0.85,texture(tex,q).r); ALBEDO=vec3(0.006,0.014,0.010)+col*d*(a*2.8+0.012); }"
const HAZE := "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled; uniform vec3 col=vec3(1.0,0.55,0.2); uniform float a=0.2; void fragment(){ float s=exp(-pow((UV.x-0.5)*4.2/(0.25+UV.y),2.0)); ALBEDO=col*a*s*pow(1.0-UV.y,1.6)*smoothstep(0.0,0.05,UV.y); }"
const HALO := "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled; uniform vec3 col=vec3(1.0); void vertex(){ MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*length(MODEL_MATRIX[0]),INV_VIEW_MATRIX[1]*length(MODEL_MATRIX[1]),INV_VIEW_MATRIX[2],MODEL_MATRIX[3]); } void fragment(){ float d=length(UV-0.5)*2.0; ALBEDO=col*pow(max(0.0,1.0-d),2.4); }"
const WET := "shader_type spatial; render_mode blend_mix, depth_draw_opaque; uniform vec3 col=vec3(0.03,0.032,0.04); uniform float wet=0.55; varying vec3 w; float h(vec2 p){ return fract(sin(dot(p,vec2(12.98,78.2)))*43758.5); } float n(vec2 p){ vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); } void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; } void fragment(){ float p=smoothstep(0.42,0.62,n(w.xz*0.55)*0.6+n(w.xz*1.9)*0.4); ALBEDO=col*(0.7+0.6*n(w.xz*14.0)); ROUGHNESS=mix(0.75,0.12,p); SPECULAR=0.6; ALPHA=1.0-p*wet; }"
const PAINTED := "shader_type spatial; uniform sampler2D tex : source_color, filter_linear_mipmap; varying vec3 w; float h(vec2 p){ return fract(sin(dot(p,vec2(12.98,78.2)))*43758.5); } float n(vec2 p){ vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); } void vertex(){ w=VERTEX; } void fragment(){ vec4 t=texture(tex,UV); float k=n(w.xy*3.0)*0.5+n(w.xy*11.0)*0.3+n(w.xy*40.0)*0.2; float worn=smoothstep(0.24,0.40,k); ALBEDO=t.rgb*(0.78+0.3*n(w.xy*22.0)); ROUGHNESS=0.85; ALPHA=t.a*mix(0.25,1.0,worn)*0.96; }"
var t := -1.0
var main: Node
var _vp := SubViewport.new()
var _view := TextureRect.new()
var _black := ColorRect.new()
var _fade := ColorRect.new()
var _cam := Camera3D.new()
var _sun := DirectionalLight3D.new()
var _env := Environment.new()
var _sky := ProceduralSkyMaterial.new()
var _sets: Array[Node3D] = []
var _steps: Array[Callable] = []
var _snd := AudioStreamPlayer.new()
var _skip := Style.label("Any key: skip", 15, Color(Style.CREAM, 0.55))
var _end := Control.new()
var _logo: TextureRect
var _shine: TextureRect
var _i := -1

func _ready() -> void:
	layer = 61; process_mode = Node.PROCESS_MODE_ALWAYS; process_priority = 50; _black.color = Color.BLACK; _fade.color = Color.BLACK; add_child(_black); add_child(_view); add_child(_fade); add_child(_end); add_child(_snd); _vp.own_world_3d = true; _vp.msaa_3d = Viewport.MSAA_2X; add_child(_vp)
	for c in [_black, _view, _fade, _end]: (c as Control).set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); (c as Control).mouse_filter = Control.MOUSE_FILTER_STOP if c == _black else Control.MOUSE_FILTER_IGNORE
	_view.anchor_top = 0.09; _view.anchor_bottom = 0.91; _view.texture = _vp.get_texture(); _view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _view.stretch_mode = TextureRect.STRETCH_SCALE      # a cinema picture: wide, with black above and below
	_vp.add_child(_cam); _vp.add_child(_sun); _sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; _sun.directional_shadow_max_distance = 60; _sun.shadow_enabled = Settings.v.shadows > 0
	var sk := Sky.new(); sk.sky_material = _sky; sk.radiance_size = Sky.RADIANCE_SIZE_32; _sky.sun_angle_max = 1.0; _env.sky = sk; _env.background_mode = Environment.BG_COLOR; _env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; _env.tonemap_mode = Environment.TONE_MAPPER_FILMIC; _env.fog_enabled = true; _env.glow_enabled = Settings.v.preset in ["HIGH", "ULTRA"]; var we := WorldEnvironment.new(); we.environment = _env; _vp.add_child(we)
	add_child(_skip); _skip.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); _skip.offset_left = -170; _skip.offset_top = -44
	_shine = Menu._logo(100); _logo = Menu._logo(100); for l in [_shine, _logo]: _end.add_child(l); l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); l.offset_top = 40; l.offset_bottom = -70
	_shine.material = ShaderMaterial.new(); var sh := Shader.new(); sh.code = "shader_type canvas_item; render_mode blend_add; uniform float a=0.0; void fragment(){ vec4 s=vec4(0.0); for(int i=0;i<12;i++){ float k=float(i)*0.5236; for(int j=1;j<4;j++) s+=texture(TEXTURE,UV+vec2(cos(k),sin(k))*float(j)*0.012); } float m=s.a/36.0; COLOR=vec4(vec3(1.0,0.62,0.16)*m*a,1.0); }"; _shine.material.shader = sh
	var lm := ShaderMaterial.new(); var ls := Shader.new(); ls.code = "shader_type canvas_item; uniform float a=0.0; void fragment(){ vec4 c=texture(TEXTURE,UV); float w=UV.x*0.9+UV.y*0.35; float on=smoothstep(w,w+0.18,a*1.5); float gl=exp(-pow((w+0.05-a*1.5)*9.0,2.0)); COLOR=vec4(c.rgb*on*1.05+c.rgb*gl*2.2,c.a*max(on,gl)); }"; lm.shader = ls; _logo.material = lm
	hide()
func play(m: Node) -> void:
	main = m; var W: Vector2 = get_viewport().get_visible_rect().size; var h := mini(int(Settings.v.target_height), 1080); _vp.size = Vector2i(int(h * 0.82 * W.x / maxf(1.0, W.y * 0.82)), int(h * 0.82))
	show(); t = 0.0; get_viewport().disable_3d = true; for f in [_tower, _night, _milk, _phone, _chase, _wall]: var s := Node3D.new(); s.visible = false; _vp.add_child(s); _sets.append(s); f.call(s)
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _snd.stream = load("res://assets/audio/trailer.ogg") if ResourceLoader.exists("res://assets/audio/trailer.ogg") else null; _snd.volume_db = linear_to_db(maxf(0.0005, Settings.v.music)); _snd.play(); _step(0.0)
func stop() -> void:
	if t < 0: return
	t = -1.0; get_viewport().disable_3d = false; _vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; hide(); if main: main.sky.update()
	var tw := create_tween(); tw.tween_property(_snd, "volume_db", -60.0, 0.4); tw.tween_callback(queue_free); finished.emit()
func _input(e: InputEvent) -> void:
	if t < 0: return
	if t > 0.8 and (e is InputEventKey and e.pressed and not e.echo or e is InputEventMouseButton and e.pressed or e is InputEventScreenTouch and e.pressed or e is InputEventJoypadButton and e.pressed): stop()
	if not e is InputEventMouseMotion: get_viewport().set_input_as_handled()
func _process(dt: float) -> void:
	if t < 0: return
	t += minf(dt, 0.1); if t >= CUT[7]: stop(); return
	_step(minf(dt, 0.1))
## Jumps to a moment (for pictures).
func seek(x: float) -> void: t = x; for i in 40: _step(0.05)
func _step(dt: float) -> void:
	var i := 0; while i < 6 and t >= CUT[i + 1]: i += 1
	if i != _i: _i = i; for k in _sets.size(): _sets[k].visible = k == i
	var u := t - float(CUT[i]); _view.visible = i < 6; _end.visible = i == 6
	if i < 6: _steps[i].call(u, dt); var L: float = CUT[i + 1] - CUT[i]; _fade.color.a = maxf(1.0 - u / (1.2 if i == 0 else 0.18), smoothstep(L - (0.5 if i == 5 else 0.12), L, u))
	else:
		_fade.color.a = 1.0; var a := smoothstep(0.1, 2.0, u); (_logo.material as ShaderMaterial).set_shader_parameter("a", a); var out := 1.0 - smoothstep(6.4, 7.4, u); (_shine.material as ShaderMaterial).set_shader_parameter("a", a * (0.55 + 0.20 * sin(u * 2.4)) * out); _logo.modulate.a = out; var s := 0.94 + 0.012 * u; _end.pivot_offset = _end.size * 0.5; _end.scale = Vector2(s, s)

# --- tools for the sets ----------------------------------------------------------------------------
func _light(night: float, sky: Color, amb: Color, amb_e: float, sun: Color, sun_e: float, dir: Vector3, fog := 0.01, top := Color.BLACK) -> void:
	_env.background_mode = Environment.BG_SKY if top != Color.BLACK else Environment.BG_COLOR; if top != Color.BLACK: _sky.sky_top_color = top; _sky.sky_horizon_color = sky; _sky.ground_horizon_color = sky; _sky.ground_bottom_color = sky
	RenderingServer.global_shader_parameter_set("night", night); _env.background_color = sky; _env.fog_light_color = sky; _env.fog_density = fog; _env.ambient_light_color = amb; _env.ambient_light_energy = amb_e; _sun.light_color = sun; _sun.light_energy = sun_e; _sun.look_at_from_position(Vector3.ZERO, dir, Vector3.UP if absf(dir.y) < 0.99 else Vector3.RIGHT)
func _see(p: Vector3, at: Vector3, fov := 50.0, roll := 0.0) -> void: _cam.fov = fov; _cam.position = p; _cam.look_at(at, Vector3(sin(roll), cos(roll), 0))
func _mesh(s: Node3D, m: Mesh, mat: Material = null, p := Vector3.ZERO) -> MeshInstance3D: var x := MeshInstance3D.new(); x.mesh = m; x.position = p; x.material_override = mat; s.add_child(x); return x
func _omni(s: Node3D, p: Vector3, c: Color, e: float, r: float) -> OmniLight3D: var o := OmniLight3D.new(); o.position = p; o.light_color = c; o.light_energy = e; o.omni_range = r; s.add_child(o); return o
func _halo(s: Node3D, p: Vector3, c: Color, n: float) -> MeshInstance3D: var q := QuadMesh.new(); q.size = Vector2.ONE; var x := _mesh(s, q, Mats.shader(HALO, {"col": Vector3(c.r, c.g, c.b)}), p); x.scale = Vector3.ONE * n; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return x
func _words(s: Node3D, txt: String, p: Vector3, size: float, c: Color, yaw := 0.0, w := 800, glow := false) -> Label3D:
	var l := Label3D.new(); l.text = txt; l.font = Style.font(true, w); l.font_size = 128; l.pixel_size = size / 128.0; l.modulate = c; l.outline_size = 0; l.position = p; l.rotation.y = yaw; l.shaded = not glow; l.double_sided = false; s.add_child(l); return l
func _man(s: Node3D, kind: String, top: Color, bot: Color, p: Vector3, yaw: float) -> CharacterRig: var r := CharacterRig.make(kind, {"top": top, "bottom": bot}); s.add_child(r); r.position = p; r.rotation.y = yaw; return r
func _car(s: Node3D, k: String, c: Color, p: Vector3, yaw := 0.0) -> Node3D: var m := Vehicle.model(k, c); s.add_child(m); m.position = p; m.rotation.y = yaw; return m
func _roll(m: Node3D, d: float, st := 0.0) -> void: for w in m.find_children("wheel*", "", true, false): Vehicle.spin(w, d, st)
func _ground(s: Node3D, size: Vector2, col: Color, wet := 0.0) -> MeshInstance3D: var p := PlaneMesh.new(); p.size = size; return _mesh(s, p, Mats.shader(WET if wet > 0.0 else WET.replace("ALPHA=1.0-p*wet;", "ROUGHNESS=0.9;"), {"col": Vector3(col.r, col.g, col.b), "wet": wet}))
## A picture of words, drawn once: for the running letters and the screen of the phone.
func _paper(size: Vector2i, f: Callable) -> ViewportTexture: var v := SubViewport.new(); v.size = size; v.transparent_bg = false; v.disable_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(v); f.call(v); return v.get_texture()
## A row of houses, one mesh: windows lit at night, shutters below.
func _houses(b: MeshBuilder, x: float, z0: float, z1: float, face: float, seed_: int) -> void:
	var r := RandomNumberGenerator.new(); r.seed = seed_; var z := z0; var C := [Color(0.86, 0.78, 0.62), Color(0.70, 0.80, 0.80), Color(0.88, 0.66, 0.52), Color(0.78, 0.82, 0.66), Color(0.92, 0.88, 0.80), Color(0.62, 0.70, 0.84)]
	while z < z1:
		var w := r.randf_range(7.0, 12.0); var fl := r.randi_range(2, 5); var h := fl * 3.3 + 0.8; var c: Color = C[r.randi() % 6]; var d := 9.0; var cx := x + face * -d * 0.5; b.box("plaster", Vector3(cx, h * 0.5, z + w * 0.5), Vector3(d, h, w - 0.15), c, "fblrt", true); var f := x + face * 0.03
		for k in fl:
			var y := 3.4 + k * 3.3 - 3.3; b.box("plaster", Vector3(x + face * 0.35, y + 3.05, z + w * 0.5), Vector3(0.8, 0.14, w - 0.3), c.lightened(0.25), "fblrtd"); var n := int(w / 2.6); for i in n:
				var zz := z + (i + 0.5) * w / n; var on := 0.9 if r.randf() < 0.45 else 0.3; if k == 0: b.box("shutter", Vector3(f, 1.35, zz), Vector3(0.10, 2.4, w / n - 0.5), Color(0.35, 0.5, 0.62).lerp(c, r.randf() * 0.6), "lrt")
				else: b.box("wood", Vector3(f, y + 1.4, zz), Vector3(0.14, 1.75, 1.35), c.darkened(0.5), "fblrt"); b.box("glass", Vector3(f + face * 0.02, y + 1.4, zz), Vector3(0.16, 1.5, 1.1), Color(0.24, 0.30, 0.34, on), "lr")
		if fl < 5: b.box("signpaint", Vector3(x + face * 0.55, 3.35, z + w * 0.5), Vector3(0.12, 0.8, w * 0.72), Color.from_hsv(r.randf(), 0.65, 0.62), "lrtd")
		z += w
func _lampost(b: MeshBuilder, p: Vector3, side: float, col := Color(0.16, 0.17, 0.18)) -> void: b.lathe("metal", p, [Vector2(0.09, 0), Vector2(0.06, 6.2)], 8, col); b.box("metal", p + Vector3(side * 0.7, 6.2, 0), Vector3(1.5, 0.07, 0.07), col, "fblrtd"); b.box("lamp", p + Vector3(side * 1.35, 6.13, 0), Vector3(0.5, 0.08, 0.2), Color(1, 0.8, 0.5), "fblrd")

# --- 1. the round tower ------------------------------------------------------------------------------
func _tower(s: Node3D) -> void:
	var b := MeshBuilder.new(); var c := Color(0.80, 0.76, 0.70); for k in 15:
		var y := 7.0 + k * 3.4; b.lathe("glass", Vector3(0, y, 0), [Vector2(9.6, 0.0), Vector2(9.6, 2.5)], 48, Color(0.10, 0.16, 0.20, 0.3)); b.lathe("plaster", Vector3(0, y + 2.5, 0), [Vector2(9.6, 0), Vector2(10.3, 0.0), Vector2(10.3, 0.9), Vector2(9.6, 0.9)], 48, c)
		for i in 24: var a := TAU * i / 24.0; b.xf = Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 9.75, y + 1.25, cos(a) * 9.75)); b.box("plaster", Vector3.ZERO, Vector3(0.28, 2.5, 0.35), c.darkened(0.12), "flr")
		b.xf = Transform3D()
	b.lathe("plaster", Vector3.ZERO, [Vector2(13, 0), Vector2(13, 4.6), Vector2(13.6, 4.7), Vector2(13.6, 5.3), Vector2(9.6, 5.4), Vector2(9.6, 7.0)], 48, c.darkened(0.1)); b.lathe("plaster", Vector3(0, 58, 0), [Vector2(10.6, 0), Vector2(10.6, 1.2), Vector2(4, 1.4), Vector2(4, 5.0), Vector2(0, 5.4)], 40, c); b.lathe("metal", Vector3(0, 63.4, 0), [Vector2(0.16, 0), Vector2(0.05, 11)], 8, Color(0.7, 0.2, 0.15))
	for i in 40: var a := TAU * i / 40.0; b.xf = Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 13.05, 2.4, cos(a) * 13.05)); b.box("shutter" if i % 3 else "glass", Vector3.ZERO, Vector3(1.7, 3.2, 0.12), Color(0.45, 0.55, 0.6, 0.9), "f")
	b.xf = Transform3D(); _houses(b, -34, -70, 60, 1.0, 5); _houses(b, 36, -80, 50, -1.0, 8); for z in [-16.0, 4.0, 22.0]: _lampost(b, Vector3(19, 0, z), -1.0)
	_mesh(s, b.commit()); _ground(s, Vector2(220, 220), Color(0.16, 0.15, 0.145))
	var txt := _paper(Vector2i(2048, 118), func(v: SubViewport): var q := Style.label("வணக்கம்   VANAKKAM   ★   சென்னை   CHENNAI   ★   வாங்க   WELCOME   ★   ", 74, Color.WHITE, true, 800); v.add_child(q); q.position = Vector2(8, -6))
	for q in [[11.4, 9.3, 3.4, "row"], [10.9, 60.6, 2.6, "top"]]: var cy := CylinderMesh.new(); cy.top_radius = q[0]; cy.bottom_radius = q[0]; cy.height = q[2]; cy.cap_top = false; cy.cap_bottom = false; cy.radial_segments = 64; _mesh(s, cy, Mats.shader(RUN, {"tex": txt}), Vector3(0, q[1] + 0.3, 0))
	var sun := _halo(s, Vector3(-55, 70, -160), Color(1.0, 0.80, 0.50), 150.0); sun.name = "sun"
	# the plate of the street on its curled iron arm
	var pl := Node3D.new(); s.add_child(pl); var p := MeshBuilder.new(); p.box("signpaint", Vector3.ZERO, Vector3(1.50, 0.62, 0.03), Color(0.05, 0.20, 0.50), "fblrtd"); p.box("signpaint", Vector3(0, 0, 0.004), Vector3(1.44, 0.56, 0.03), Color(0.95, 0.95, 0.92), "f"); p.box("signpaint", Vector3(0, 0, 0.008), Vector3(1.40, 0.52, 0.03), Color(0.05, 0.20, 0.50), "f"); var iron := Color(0.06, 0.06, 0.07)
	p.box("metal", Vector3(0, 0.52, 0), Vector3(2.3, 0.035, 0.035), iron, "fblrtd"); for x in [-0.6, 0.6]: p.box("metal", Vector3(x, 0.41, 0), Vector3(0.018, 0.22, 0.018), iron, "fblr")
	for q in [[0.96, 0.33, -1.0, 0.18], [0.30, 0.74, 1.0, 0.22], [-0.30, 0.74, -1.0, 0.22], [-0.96, 0.33, 1.0, 0.18]]:      # scrolls of bent iron
		for i in 34: var a := i * 0.27 + (PI / 2 if q[1] < 0.5 else -PI / 2); var rr: float = q[3] * exp(-i * 0.055); var o := Vector3(q[0] + cos(a) * rr * q[2], q[1] + sin(a) * rr, 0.0); p.xf = Transform3D(Basis(Vector3.BACK, a * q[2]), o); p.box("metal", Vector3.ZERO, Vector3(0.022, 0.24 * rr + 0.045, 0.022), iron, "fblrtd")
	p.xf = Transform3D(); _mesh(pl, p.commit()); _words(pl, "கடற்கரை சாலை", Vector3(0, 0.10, 0.03), 0.145, Color.WHITE); _words(pl, "BEACH ROAD", Vector3(0, -0.13, 0.03), 0.165, Color.WHITE)
	_steps.append(func(u: float, _dt: float):
		_light(0.55, Color(0.98, 0.70, 0.45), Color(0.62, 0.62, 0.86), 0.55, Color(1, 0.74, 0.46), 2.0, Vector3(0.75, -0.40, 0.45), 0.0022, Color(0.36, 0.42, 0.66)); var x := lerpf(9.0, -3.5, u / float(CUT[1])); _see(Vector3(x, 0.75, 31.0), Vector3(x * 0.10, 20.5, 0), 66)
		var k := 1.0 - pow(1.0 - clampf((u - 2.6) / 1.3, 0, 1), 3.0); pl.transform = _cam.transform * Transform3D(Basis(Vector3.UP, 0.34 + 0.03 * sin(u * 1.6)), Vector3(lerpf(3.9, 0.95, k), -0.50 + 0.02 * sin(u * 2.0), -2.05)))

# --- 2. night street, somebody runs --------------------------------------------------------------------
func _night(s: Node3D) -> void:
	var b := MeshBuilder.new(); var st := Color(0.50, 0.40, 0.30); var L := 46.0; b.box("brick", Vector3(-10.0, 6.5, 0), Vector3(8, 13, L), st, "fblrt", true)      # the old stone house with pointed arches
	for i in 11:
		var z := -L / 2 + 2.2 + i * 4.16; for q in [[0.2, 3.2, 2.6], [5.2, 2.9, 2.1], [9.4, 2.2, 1.7]]:
			var lit := (i * 7 + int(q[0])) % 5 < 2; var y: float = q[0]; var hh: float = q[1]; var w: float = q[2]; b.box("wood", Vector3(-5.99, y + hh * 0.5, z), Vector3(0.10, hh, w), Color(0.10, 0.07, 0.05), "r"); b.box("glass" if lit else "paint", Vector3(-5.96, y + hh * 0.5 + 0.1, z), Vector3(0.10, hh - 0.4, w - 0.5), Color(0.5, 0.36, 0.2, 0.7) if lit else Color(0.05, 0.05, 0.06), "r")
			for sd in [-1, 1]: b.box("plaster", Vector3(-5.9, y + hh * 0.5, z + sd * (w * 0.5 + 0.14)), Vector3(0.42, hh, 0.28), st.lightened(0.18), "fbrt")
			for a in 9: var an := PI * a / 8.0; b.xf = Transform3D(Basis(Vector3.RIGHT, -(an - PI / 2)), Vector3(-5.9, y + hh + sin(an) * w * 0.62, z + cos(an) * (w * 0.5 + 0.14))); b.box("plaster", Vector3.ZERO, Vector3(0.42, 0.30, w * 0.26), st.lightened(0.24), "fbrtd")
			b.xf = Transform3D()
		b.box("plaster", Vector3(-5.75, 6.5, z + 2.08), Vector3(0.6, 13, 0.6), st.lightened(0.08), "fbr")
	for y in [4.7, 8.8, 12.9]: b.box("plaster", Vector3(-5.7, y, 0), Vector3(0.9, 0.35, L + 0.4), st.lightened(0.2), "fbrtd")
	for i in 23: b.box("plaster", Vector3(-6.0, 13.6, -L / 2 + 1 + i * 2.0), Vector3(0.7, 1.1, 1.1), st.lightened(0.1), "fblrt")
	for q in [[-10.0, -L / 2], [-10.0, L / 2]]: b.lathe("plaster", Vector3(-7.0, 13, q[1]), [Vector2(1.7, 0), Vector2(1.7, 3.2), Vector2(2.0, 3.3), Vector2(1.9, 4.2), Vector2(1.2, 5.4), Vector2(0.1, 6.3), Vector2(0.0, 7.4)], 20, st.lightened(0.12))
	_houses(b, 8.5, -60, 60, -1.0, 21); _houses(b, -6.2, -90, -24, 1.0, 22); b.box("paving", Vector3(-4.9, 0.08, 0), Vector3(2.0, 0.16, 180), Color(0.45, 0.42, 0.40), "rt"); b.box("paving", Vector3(7.4, 0.08, 0), Vector3(2.2, 0.16, 180), Color(0.45, 0.42, 0.40), "lt"); for z in range(-40, 30, 14): _lampost(b, Vector3(-4.2, 0, z), 1.0); _lampost(b, Vector3(6.7, 0, z + 7), -1.0)
	_mesh(s, b.commit()); _ground(s, Vector2(60, 200), Color(0.07, 0.065, 0.06))
	for z in range(-40, 30, 14): for q in [[-2.9, z], [5.3, z + 7]]: var m := PlaneMesh.new(); m.size = Vector2(8, 7.5); m.orientation = PlaneMesh.FACE_Z; _mesh(s, m, Mats.shader(HAZE, {"a": 0.34}), Vector3(q[0], 2.6, q[1])).cast_shadow = 0; _halo(s, Vector3(q[0], 6.05, q[1]), Color(1.0, 0.56, 0.20) * 1.2, 3.2)
	for z in [-26.0, -12.0, 2.0, 9.0]: _omni(s, Vector3(-2.6 if int(z) % 4 else 4.0, 5.6, z), Color(1.0, 0.56, 0.24), 3.0, 15.0)
	var man := _man(s, "man_tee", Color(0.72, 0.16, 0.12), Color(0.16, 0.18, 0.26), Vector3.ZERO, 0.0); var car := _car(s, "sedan", Color(0.05, 0.05, 0.06), Vector3(2.4, 0, -60)); var hl := SpotLight3D.new(); hl.position = Vector3(0, 0.8, 2.3); hl.rotation = Vector3(-0.06, PI, 0); hl.spot_range = 32; hl.spot_angle = 30; hl.light_energy = 9; hl.light_color = Color(1, 0.93, 0.8); car.add_child(hl); for x in [-0.6, 0.6]: _halo(car, Vector3(x, 0.72, 2.2), Color(1, 0.9, 0.7), 1.5)
	_steps.append(func(u: float, dt: float):
		_light(1.0, Color(0.15, 0.085, 0.05), Color(0.62, 0.42, 0.34), 0.36, Color(0.5, 0.55, 0.8), 0.10, Vector3(0.3, -0.8, 0.4), 0.020); var k := u / 6.43
		var z := -24.0 + u * 5.7; man.position = Vector3(lerpf(4.2, -1.9, smoothstep(0.05, 0.80, k)), 0, z); man.rotation.y = -0.30 * sin(PI * clampf((k - 0.05) / 0.75, 0, 1)); man.speed = 5.7; man.animate(dt); var cz := z - lerpf(16.0, 6.2, k); car.rotation.y = -0.07; _roll(car, 7.2 * dt); car.position = Vector3(lerpf(3.0, -0.2, smoothstep(0.1, 1.0, k)), 0, cz)
		_see(Vector3(1.9 - k * 2.2, 0.85 + k * 0.35, z + 6.2 - k * 0.9), Vector3(man.position.x * 0.55, 1.5, z - 4.0), 50))

# --- 3. the milk kiosk ------------------------------------------------------------------------------------
func _milk(s: Node3D) -> void:
	var b := MeshBuilder.new(); var blue := Color(0.10, 0.30, 0.78); b.box("paint", Vector3(0, 0.55, 0), Vector3(3.4, 1.1, 2.2), blue, "fblrt"); for x in [-1.62, 1.62]: b.box("paint", Vector3(x, 1.8, 0.95), Vector3(0.16, 1.5, 0.16), blue.lightened(0.2), "fblr")
	b.box("paint", Vector3(0, 1.8, -1.05), Vector3(3.4, 1.5, 0.1), Color(0.75, 0.86, 1.0), "f"); b.box("paint", Vector3(0, 2.62, 0.1), Vector3(3.9, 0.14, 2.9), Color(0.9, 0.92, 0.95), "fblrtd"); b.box("signpaint", Vector3(0, 3.0, 1.25), Vector3(3.6, 0.66, 0.10), Color(0.04, 0.16, 0.52), "fblrtd"); b.box("lampw", Vector3(0, 2.5, 0.7), Vector3(2.8, 0.05, 0.10), Color(0.75, 0.88, 1.0, 1.0), "fbd")
	var r := RandomNumberGenerator.new(); r.seed = 3; for y in [1.25, 1.72, 2.12]: b.box("wood", Vector3(0, y - 0.02, -0.75), Vector3(3.2, 0.04, 0.5), Color(0.8, 0.84, 0.9), "ft"); for i in 15: b.box("flat", Vector3(-1.5 + i * 0.21, y + 0.13, -0.72), Vector3(0.12, 0.24, 0.12), [Color(0.95, 0.97, 1.0), Color(0.25, 0.5, 0.95), Color(0.95, 0.75, 0.2), Color(0.9, 0.35, 0.3)][r.randi() % 4], "flrt")
	for i in 3: b.lathe("metal", Vector3(-1.2 + i * 0.44, 1.1, 0.7), [Vector2(0.17, 0), Vector2(0.17, 0.32), Vector2(0.10, 0.40), Vector2(0.10, 0.46), Vector2(0, 0.46)], 16, Color(0.75, 0.77, 0.80))
	for i in 4: b.box("flat", Vector3(2.15, 0.17 + i * 0.32, 0.5), Vector3(0.6, 0.30, 0.42), [Color(0.12, 0.35, 0.8), Color(0.8, 0.2, 0.15)][i % 2], "fblrt")
	var body := b.commit(); for up in [1.0, -1.0]:      # what shines in the puddles is the same kiosk upside down, seen through the wet ground
		var h := Node3D.new(); h.scale.y = up; s.add_child(h); _mesh(h, body); for q in [["ஆவி பறக்கும் பால்", 0.22, Vector3(0, 3.13, 1.32)], ["MILK · TEA · CURD", 0.17, Vector3(0, 2.86, 1.32)]]: _words(h, q[0], q[2], q[1], Color(0.92, 0.97, 1.0), 0.0, 700, true)
	_halo(s, Vector3(0, 2.3, 1.4), Color(0.18, 0.42, 1.0) * 0.8, 7.0); _omni(s, Vector3(0, 2.2, 1.9), Color(0.42, 0.64, 1.0), 4.2, 9.0); _omni(s, Vector3(-9, 5, -8), Color(1, 0.55, 0.25), 2.0, 12.0)
	var g := _ground(s, Vector2(60, 60), Color(0.035, 0.038, 0.05), 0.80); g.position.y = 0.0; var hb := MeshBuilder.new(); _houses(hb, 0, -30, 30, 1.0, 40); var row := _mesh(s, hb.commit(), null, Vector3(0, 0, -9)); row.rotation.y = -PI / 2
	for q in [[-7.0, 4.6, 1.0, 0.45, 0.12], [6.0, 3.4, 1.0, 0.30, 0.10], [9.5, 5.2, 0.2, 0.9, 0.35]]: _halo(s, Vector3(q[0], q[1], -7.5), Color(q[2], q[3], q[4]) * 0.6, 2.4)
	var A: Array[CharacterRig] = []; for q in [["man_shirt", Color(0.88, 0.86, 0.80), Color(0.25, 0.22, 0.20), Vector3(-0.8, 0, 2.0), PI, "tea"], ["woman_kurta", Color(0.70, 0.18, 0.34), Color(0.92, 0.86, 0.7), Vector3(0.35, 0, 2.15), PI - 0.3, ""], ["man_veshti", Color(0.92, 0.92, 0.88), Color(0.95, 0.94, 0.88), Vector3(1.5, 0, 2.5), PI + 0.9, "talk"], ["man_shirt", Color(0.86, 0.90, 0.96), Color(0.3, 0.3, 0.34), Vector3(0.2, 0.0, -0.35), 0.0, ""]]:
		var m := _man(s, q[0] if People.has(q[0]) else "man_shirt", q[1], q[2], q[3], q[4]); m.act = q[5]; A.append(m)
	var by := _man(s, "man_tee", Color(0.10, 0.10, 0.13), Color(0.12, 0.13, 0.18), Vector3(-6, 0, 5.4), PI / 2)
	_steps.append(func(u: float, dt: float):
		_light(1.0, Color(0.016, 0.020, 0.040), Color(0.32, 0.42, 0.72), 0.22, Color(0.5, 0.6, 1.0), 0.06, Vector3(0.3, -0.8, -0.4), 0.018); for m in A: m.animate(dt)
		by.position.x = -5.2 + u * 1.35; by.speed = 1.35; by.animate(dt); var k := u / 6.43; _see(Vector3(1.5 - k * 1.3, 0.85, 8.6 - k * 1.3), Vector3(0.05, 1.55, 0), 40))

# --- 4. a hand with a phone, very close -------------------------------------------------------------------
func _phone(s: Node3D) -> void:
	var m := _man(s, "man_tee", Color(0.14, 0.22, 0.42), Color(0.2, 0.2, 0.25), Vector3.ZERO, 0.0); m.phone_col = Color(0.05, 0.05, 0.06); m.hold("phone"); m.act = "scroll"
	var pic := _paper(Vector2i(272, 568), func(v: SubViewport):
		var bg := ColorRect.new(); bg.color = Color("10202c"); bg.size = Vector2(272, 568); v.add_child(bg); var top := Style.label("21:47", 54, Color.WHITE, true, 700); top.position = Vector2(66, 36); v.add_child(top)
		for q in [[150, "Amma", "Saapttiya? Come home.", Color("2f7d52")], [262, "Maps", "Beach Road, 1.2 km", Color("2a5f9e")], [374, "Radio Mazindi", "Marina Mela", Color("9e3a2a")]]:
			var c := ColorRect.new(); c.color = q[3]; c.position = Vector2(14, q[0]); c.size = Vector2(244, 98); v.add_child(c); var a := Style.label(q[1], 27, Color.WHITE, false, 700); a.position = Vector2(28, q[0] + 8); v.add_child(a); var d := Style.label(q[2], 20, Color(1, 1, 1, 0.9)); d.position = Vector2(28, q[0] + 50); v.add_child(d))
	var scr := QuadMesh.new(); scr.size = Vector2(0.068, 0.142); var sm := StandardMaterial3D.new(); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.albedo_texture = pic; sm.albedo_color = Color(0.92, 0.92, 0.92); var face := _mesh(m._held.get_child(0), scr, sm, Vector3(0, 0.03, 0.0085)); _omni(face, Vector3(0, 0.0, 0.16), Color(0.55, 0.75, 1.0), 0.14, 0.7)
	var r := RandomNumberGenerator.new(); r.seed = 12; var soft := HALO.replace("pow(max(0.0,1.0-d),2.4)", "(smoothstep(1.0,0.86,d)*(0.55+0.45*d))"); for i in 46:      # lights far away, out of focus: round soft discs
		var c: Color = [Color(1, 0.55, 0.2), Color(1, 0.8, 0.45), Color(0.3, 0.6, 1.0), Color(1, 0.22, 0.15), Color(0.3, 1.0, 0.5)][r.randi() % 5]; var q := QuadMesh.new(); var x := _mesh(s, q, Mats.shader(soft, {"col": Vector3(c.r, c.g, c.b) * r.randf_range(0.10, 0.34)}), Vector3(r.randf_range(-7, 7), r.randf_range(-1.6, 3.4), r.randf_range(-9.0, -5.0))); x.scale = Vector3.ONE * r.randf_range(0.5, 1.25); x.name = "bokeh%d" % i
	_omni(s, Vector3(0.9, 1.9, 0.7), Color(1.0, 0.62, 0.32), 1.5, 3.0)
	_steps.append(func(u: float, dt: float):
		_light(1.0, Color(0.022, 0.020, 0.032), Color(0.5, 0.45, 0.6), 0.35, Color(1, 0.7, 0.5), 0.15, Vector3(-0.4, -0.7, -0.5), 0.0); m.animate(dt); var X := face.global_transform; var n := X.basis.z.normalized(); var k := u / 4.29; var from := X.origin + n * lerpf(0.36, 0.27, k) + X.basis.y.normalized() * 0.035 + X.basis.x.normalized() * lerpf(0.10, 0.03, k); _cam.fov = 34; _cam.near = 0.02; _cam.position = from; _cam.look_at(X.origin - X.basis.y.normalized() * 0.012, Vector3.UP)
		for x in s.get_children(): if x.name.begins_with("bokeh"): if not x.has_meta("o"): x.set_meta("o", x.position)
		for x in s.get_children(): if x.has_meta("o"): x.position = _cam.transform * ((x.get_meta("o") as Vector3) + Vector3(k * 0.5, 0, 0)))

# --- 5. the chase ----------------------------------------------------------------------------------------------
func _chase(s: Node3D) -> void:
	var b := MeshBuilder.new(); _houses(b, -11.5, -60, 420, 1.0, 61); _houses(b, 11.5, -60, 420, -1.0, 62); for sd in [-1, 1]: b.box("paving", Vector3(sd * 9.8, 0.08, 180), Vector3(3.4, 0.16, 480), Color(0.55, 0.50, 0.46), "lrt")
	for i in 240: b.box("signpaint", Vector3(0, 0.14, -60 + i * 2.0), Vector3(0.30, 0.28, 1.98), Color(0.95, 0.75, 0.05) if i % 2 else Color(0.06, 0.06, 0.06), "fblrt")      # the middle kerb
	for i in 60: b.lathe("signpaint", Vector3(0, 0.28, -60 + i * 8.0), [Vector2(0.05, 0), Vector2(0.05, 0.75), Vector2(0, 0.76)], 8, Color(0.85, 0.1, 0.08) if i % 2 else Color(0.95, 0.95, 0.95))
	for sd in [-1, 1]: for i in 150: b.box("signpaint", Vector3(sd * 4.05, 0.012, -60 + i * 3.2), Vector3(0.10, 0.01, 1.5), Color(0.9, 0.9, 0.86), "t")
	for i in 16: _lampost(b, Vector3(8.4, 0, -50 + i * 30.0), -1.0)
	_mesh(s, b.commit()); var g := _ground(s, Vector2(80, 520), Color(0.17, 0.16, 0.155)); g.position.z = 180
	var tb := MeshBuilder.new(); var r := RandomNumberGenerator.new(); r.seed = 9; tb.lathe("bark", Vector3.ZERO, [Vector2(0.24, 0), Vector2(0.17, 3.0), Vector2(0.10, 4.4)], 8, Color(0.42, 0.32, 0.24)); for i in 110: var o := Vector3(r.randfn() * 1.5, 5.4 + r.randfn() * 0.9, r.randfn() * 1.5); var a := r.randf() * TAU; var x := Vector3(cos(a), r.randf_range(-0.3, 0.3), sin(a)) * 0.8; var y := Vector3(r.randf_range(-0.4, 0.4), 0.5, r.randf_range(-0.4, 0.4)) * 1.3; tb.card("leaf_a", o - x - y, o + x - y, o + x + y, o - x + y, (o - Vector3(0, 4.6, 0)).normalized(), Color.WHITE)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = tb.commit(); mm.instance_count = 40; for i in 40: mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.85, 1.2)), Vector3((-1 if i % 2 else 1) * 9.6, 0, -50 + i * 11.0))); 
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; s.add_child(mi)
	var red := _car(s, "sport", Color(0.72, 0.03, 0.03), Vector3.ZERO); var pol: Array[Node3D] = []; var bl: Array = []; for i in 2: var p := _car(s, "police", Color.WHITE, Vector3.ZERO); pol.append(p); bl.append([_halo(p, Vector3(0.35, 1.95, 0), Color(0.1, 0.25, 1.0) * 1.3, 2.2), _halo(p, Vector3(-0.35, 1.95, 0), Color(1.0, 0.08, 0.05) * 1.2, 2.0), _omni(p, Vector3(0, 2.6, 0.6), Color(0.2, 0.4, 1), 4.0, 8.0)])
	var tr: Array = []; var K := [["auto", Color.WHITE], ["bus", Color(0.72, 0.10, 0.08)], ["taxi", Color(0.96, 0.75, 0.1)], ["hatch", Color(0.85, 0.85, 0.88)], ["lorry", Color(0.9, 0.55, 0.12)], ["auto", Color.WHITE], ["van", Color(0.9, 0.92, 0.95)], ["bike", Color(0.1, 0.1, 0.12)], ["suv", Color(0.25, 0.3, 0.36)], ["auto", Color.WHITE], ["pickup", Color(0.2, 0.42, 0.6)], ["taxi", Color(0.96, 0.75, 0.1)], ["scooter", Color(0.7, 0.2, 0.2)], ["hatch", Color(0.6, 0.12, 0.12)], ["auto", Color.WHITE], ["hatch", Color(0.2, 0.35, 0.5)], ["scooter", Color(0.15, 0.4, 0.4)], ["taxi", Color(0.96, 0.75, 0.1)], ["auto", Color.WHITE], ["bike", Color(0.3, 0.05, 0.05)], ["suv", Color(0.8, 0.8, 0.78)], ["auto", Color.WHITE], ["bus", Color(0.15, 0.4, 0.25)], ["hatch", Color(0.8, 0.78, 0.7)]]
	for i in K.size(): var back := i % 3 == 2; var v := _car(s, K[i][0], K[i][1], Vector3.ZERO, 0.0 if back else PI); tr.append([v, (2.2 if (i / 2) % 2 else 6.1) * (1.0 if back else -1.0), 22.0 + i * 8.5, -7.0 if not back else 7.0]); if K[i][0] in ["bike", "scooter"]: var q := _man(v, "man_shirt", Color(0.3, 0.5, 0.7), Color(0.2, 0.2, 0.22), Vehicle.SPECS[K[i][0]].seat, 0.0); q.sit = 1.0; q.act = "drive"; q.animate(0.1)
	var smoke := CPUParticles3D.new(); smoke.amount = 60; smoke.lifetime = 1.3; smoke.local_coords = false; smoke.direction = Vector3(0, 0.5, -1); smoke.spread = 25; smoke.initial_velocity_min = 0.6; smoke.initial_velocity_max = 2.0; smoke.gravity = Vector3(0, 0.6, 0); smoke.scale_amount_min = 0.7; smoke.scale_amount_max = 1.8; var qm := QuadMesh.new(); var sm := StandardMaterial3D.new(); sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; var gt := GradientTexture2D.new(); gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(0.5, 0.0); gt.width = 64; gt.height = 64; var gr := Gradient.new(); gr.set_color(0, Color(0.92, 0.90, 0.88, 0.32)); gr.set_color(1, Color(0.92, 0.90, 0.88, 0.0)); gt.gradient = gr; sm.albedo_texture = gt; qm.material = sm; smoke.mesh = qm; s.add_child(smoke)
	var way := func(z: float) -> float: return 4.0 + 2.0 * sin(z * 0.052) + 0.5 * sin(z * 0.11)
	_steps.append(func(u: float, dt: float):
		_light(0.25, Color(0.80, 0.70, 0.60), Color(0.70, 0.72, 0.84), 0.62, Color(1, 0.84, 0.62), 1.7, Vector3(-0.55, -0.62, 0.45), 0.0035, Color(0.34, 0.50, 0.76)); var V := 17.0; var z := -20.0 + u * V; red.position = Vector3(way.call(z), 0, z); var dx: float = (way.call(z + 1.0) - way.call(z - 1.0)) * 0.5; red.rotation = Vector3(0, atan2(dx, 1.0) * 1.35, dx * 0.22); _roll(red, V * dt, dx * 1.2); smoke.position = red.position + Vector3(0, 0.25, -1.9); smoke.emitting = absf(dx) > 0.055
		for i in 2: var zz := z - 9.5 - i * 7.5 + sin(u * 0.9 + i) * 1.2; var p := pol[i]; var d2: float = way.call(zz + 1.0) - way.call(zz); p.position = Vector3(way.call(zz) + (0.9 if i else -0.4), 0, zz); p.rotation = Vector3(0, atan2(d2, 1.0), d2 * 0.25); _roll(p, V * dt, d2); var on := fmod(u * 3.2 + i * 0.4, 1.0) < 0.5; bl[i][0].visible = on; bl[i][1].visible = not on; bl[i][2].light_color = Color(0.2, 0.4, 1) if on else Color(1, 0.15, 0.1)
		for q in tr:
			var v: Node3D = q[0]; var zz: float = q[2] + q[3] * u; if q[1] > 0.0: zz = q[2] * 1.02 + 7.0 * u
			v.position = Vector3(q[1] if q[1] < 0.0 else (8.0 - 1.7 if way.call(zz) < 4.0 else 1.75), 0, zz); _roll(v, 7.0 * dt)
		var P := red.position; var L := BAR
		if u < L * 1.25: _see(Vector3(1.3, 1.15, P.z + 9.5), Vector3(P.x - 0.4, 0.9, P.z - 4.0), 48)      # they come towards us through the traffic
		elif u < L * 2.25: _see(P + Vector3(-1.75, 0.42, 2.9), P + Vector3(0.2, 0.45, -0.6), 62, 0.05)      # at the wheel
		elif u < L * 3.4: _see(Vector3(9.8, 13.0, P.z + 5.0), P + Vector3(0, 0, -3.0), 52)      # from above, through the leaves
		elif u < L * 4.3: _see(Vector3(pol[0].position.x + 0.3, 0.55, P.z - 5.4), P + Vector3(0, 0.75, 6), 58, -0.04)      # low behind the red car
		else: _see(Vector3(pol[0].position.x + 2.3, 1.25, pol[0].position.z + 6.0), pol[0].position + Vector3(0, 1.0, 0), 50))

# --- 6. the painted wall ------------------------------------------------------------------------------------------
func _wall(s: Node3D) -> void:
	var b := MeshBuilder.new(); b.box("plaster", Vector3(0, 2.5, -0.3), Vector3(30, 5.0, 0.6), Color(0.88, 0.80, 0.62), "flrt", true); b.box("plaster", Vector3(0, 5.12, -0.3), Vector3(30.4, 0.28, 0.9), Color(0.72, 0.42, 0.30), "fblrtd"); b.box("paving", Vector3(0, 0.10, 1.2), Vector3(40, 0.20, 2.4), Color(0.50, 0.46, 0.43), "ft"); for i in 40: b.box("signpaint", Vector3(-20 + i, 0.115, 2.44), Vector3(0.98, 0.23, 0.14), Color(0.96, 0.76, 0.05) if i % 2 else Color(0.05, 0.05, 0.05), "ft")
	for i in 5: b.box("rail", Vector3(-12 + i * 6, 5.8, -0.3), Vector3(0.06, 1.2, 0.06), Color(0.3, 0.3, 0.3)); _lampost(b, Vector3(-7.6, 0, 1.6), 1.0); var body := b.commit(); for up in [1.0, -1.0]:
		var h := Node3D.new(); h.scale.y = up; s.add_child(h); _mesh(h, body); var q := QuadMesh.new(); q.size = Vector2(13.4, 4.5)
		var pc := _paper(Vector2i(1340, 450), _mural) if up > 0 else null; if pc: _pc = pc
		_mesh(h, q, Mats.shader(PAINTED, {"tex": _pc}), Vector3(1.2, 2.55, 0.02))
	var bh := MeshBuilder.new(); _houses(bh, 0, -34, 34, 1.0, 71); var row := _mesh(s, bh.commit(), null, Vector3(0, 0, -5)); row.rotation.y = -PI / 2; var g := _ground(s, Vector2(80, 60), Color(0.075, 0.075, 0.085), 0.88); g.position.z = 32.4
	_omni(s, Vector3(-5.6, 5.6, 2.4), Color(1, 0.72, 0.42), 2.6, 12.0); _omni(s, Vector3(5, 4.6, 4.0), Color(1, 0.80, 0.55), 1.8, 11.0); _halo(s, Vector3(-6.25, 6.1, 1.6), Color(1, 0.66, 0.32), 3.0); var au := _car(s, "auto", Color.WHITE, Vector3(-16, 0, 5.4), PI / 2)
	_steps.append(func(u: float, dt: float):
		_light(0.8, Color(0.30, 0.30, 0.46), Color(0.62, 0.60, 0.80), 0.55, Color(0.75, 0.78, 1.0), 0.35, Vector3(-0.3, -0.6, -0.7), 0.008); au.position.x = -17.0 + u * 6.5; _roll(au, 6.5 * dt); var k := u / 4.29; _see(Vector3(-2.6 + k * 3.4, 1.0, 10.8 - k * 1.8), Vector3(0.7, 2.35, 0), 52))
var _pc: ViewportTexture
## What is painted on the wall: sun, sea, a temple tower, and the name of the game. Drawn here, once.
func _mural(v: SubViewport) -> void:
	var c := Control.new(); c.size = Vector2(1340, 450); v.add_child(c); c.draw.connect(_paint_it.bind(c))
	for q in [[Color("180e15"), Vector2(9, 11)], [Color("e4432d"), Vector2(4, 5)], [Color("fff3dc"), Vector2.ZERO]]: var l := Style.label("MAZINDI", 236, q[0], true, 800); v.add_child(l); l.size = Vector2(1340, 330); l.position = Vector2(0, 26) + q[1]; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
func _paint_it(c: Control) -> void:
	var o := Vector2(670, 330); c.draw_rect(Rect2(0, 0, 1340, 450), Color("f0a53a"))
	for i in 14: var a0 := PI + i * PI / 14; var a1 := a0 + PI / 28; c.draw_colored_polygon(PackedVector2Array([o, o + Vector2(cos(a0), sin(a0)) * 1000, o + Vector2(cos(a1), sin(a1)) * 1000]), Color("f7c65a"))
	c.draw_circle(o, 190, Color("e4432d"))
	for i in 5:
		var P := PackedVector2Array(); for x in 68: P.append(Vector2(x * 20.0, 330 + i * 26 + sin(x * 0.55 + i * 1.7) * 7))
		P.append(Vector2(1340, 470)); P.append(Vector2(0, 470)); c.draw_colored_polygon(P, [Color("1fa89a"), Color("17857f"), Color("126a70"), Color("0f5260"), Color("0c3e50")][i])
	for q in [[120, 1.0], [1215, 0.9]]:      # temple towers at both sides
		var f: float = q[1]; for k in 7:
			var w := (190 - k * 22) * f; var y := 330 - k * 42.0 * f; c.draw_rect(Rect2(q[0] - w / 2, y - 38 * f, w, 38 * f), [Color("35152a"), Color("7a2338")][k % 2]); var n := 5 - k / 2
			for j in n: c.draw_circle(Vector2(q[0] - w * 0.36 + j * w * 0.72 / maxf(1, n - 1), y - 18 * f), 7 * f, Color("ffb81f"))
		c.draw_circle(Vector2(q[0], 330 - 302 * f), 13 * f, Color("ffb81f"))
