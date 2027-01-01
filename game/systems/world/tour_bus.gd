class_name TourBus
## The holiday coaches of the south: a dark screen over the windscreen with two glowing eyes that look about and blink, a row of chrome lamps on the roof,
## neon lines and a lotus of light behind the glass, waves of colour along the side and a name. All of it is our own drawing.
const EYES := [Color(1.0, 0.10, 0.06), Color(0.10, 1.0, 0.30), Color(0.15, 0.60, 1.0), Color(1.0, 0.62, 0.05), Color(0.85, 0.20, 1.0)]
const NAMES := {"Kerala": ["കാറ്റ്", "നിലാവ്", "പൂമ്പാറ്റ"], "Tamil Nadu": ["சூறாவளி", "நிலா", "வானவில்"], "Karnataka": ["ಬೆಳದಿಂಗಳು", "ಮಿಂಚು"], "Andhra Pradesh": ["మెరుపు", "వెన్నెల"], "Telangana": ["మెరుపు", "వెన్నెల"], "": ["तूफ़ान", "चाँदनी", "बिजली"]}
static var _c := {}
static func is_tour(k: String, _sd: int) -> bool: return k == "tourer"
static func put(m: Node3D, sd: int) -> void:
	var S: Vector3 = Vehicle.SPECS.tourer.size; var c: Color = EYES[absi(sd) % EYES.size()]; var L: Array = m.get_meta("boards"); var f: Node3D = L[0].get_parent(); f.position = Vector3(0, 1.55, 5.17); f.scale = Vector3(0.72, 0.8, 1)
	if not _c.has("body"): _c["body"] = _body(S)
	var b := MeshInstance3D.new(); b.mesh = _c.body; b.visibility_range_end = 200; m.add_child(b); b.name = "tour"
	_pane(m, Vector2(2.24, 0.46), Vector3(0, 2.99, 5.07), _eyes(c), 190); _pane(m, Vector2(1.9, 0.80), Vector3(0, 2.14, 5.03), _neon(c), 90).rotation.x = -0.13
	for q in [-1.0, 1.0]: var w := _pane(m, Vector2(S.z - 0.9, 0.52), Vector3(q * (S.x / 2 + 0.014), 1.37, -0.2), _wave(c), 160); w.rotation.y = q * PI / 2
	var st: String = World.P.head.state if World.P else ""; var N: Array = NAMES.get(st, NAMES[""]); var n: String = N[absi(sd / 7) % N.size()]
	for q in [-1.0, 1.0]: var l := Label3D.new(); l.text = n; l.font = Style.font(false, 800); l.font_size = 72; l.pixel_size = 0.0058; l.modulate = Color(1, 1, 1); l.outline_size = 14; l.outline_modulate = c.darkened(0.55); l.position = Vector3(q * (S.x / 2 + 0.03), 0.72, 0.9); l.rotation.y = q * PI / 2; l.visibility_range_end = 90; m.add_child(l)
	m.set_meta("tour", n)
static func _pane(m: Node3D, size: Vector2, at: Vector3, mat: Material, far: float) -> MeshInstance3D:
	var q := QuadMesh.new(); q.size = size; var i := MeshInstance3D.new(); i.mesh = q; i.material_override = mat; i.position = at; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.visibility_range_end = far; m.add_child(i); return i
static func _mat(k: String, c: Color, code: String) -> Material:
	var id := k + c.to_html(); if not _c.has(id): var s := Mats.shader(code); s = s.duplicate(); s.set_shader_parameter("col", Vector3(c.r, c.g, c.b)); _c[id] = s
	return _c[id]
## Two slanted eyes of small lamps; the pupils wander, and now and then they close.
static func _eyes(c: Color) -> Material:
	return _mat("eyes", c, "shader_type spatial; render_mode unshaded, shadows_disabled; uniform vec3 col; void fragment(){ vec2 g=UV*vec2(108.0,25.0); vec2 u=(floor(g)+0.5)/vec2(108.0,25.0); float side=sign(u.x-0.5); float x=abs(u.x-0.5)*2.0; float y=1.0-u.y; float a=clamp((x-0.10)/0.82,0.0,1.0); float blink=smoothstep(0.0,0.06,abs(fract(TIME*0.19)-0.5)); float lo=0.14+a*0.44; float up=lo+sin(pow(a,0.75)*3.1416)*0.52*blink; float inx=step(0.10,x)*step(x,0.92); float e=inx*step(lo,y)*step(y,up+0.02); float rim=e*(1.0-step(lo+0.10,y)*step(y,up-0.10)); float px=0.50+0.16*sin(floor(TIME*0.5)*2.3)*side; float pup=e*(1.0-smoothstep(0.10,0.13,length(vec2((a-px)*1.25,(y-lo-0.24)*0.8)))); float dotm=smoothstep(0.52,0.30,length(fract(g)-0.5)); vec3 k=mix(col,vec3(1.0),0.28)*e*0.8; k=mix(k,col*1.6+0.12,rim); k=mix(k,vec3(0.02),pup*(1.0-rim)); ALBEDO=vec3(0.012)+k*dotm*1.5; }")
## Lines of neon and a lotus behind the glass: faint by day, bright after dark.
static func _neon(c: Color) -> Material:
	return _mat("neon", c, "shader_type spatial; render_mode unshaded, blend_add, shadows_disabled, depth_draw_never; global uniform float night; uniform vec3 col; float ln(float d,float w){ return smoothstep(w,0.0,abs(d)); } void fragment(){ vec2 p=(UV-0.5)*vec2(2.44,-1.0); float v=0.0; float r=length(p*vec2(0.9,1.0)-vec2(0.0,-0.14)); float an=atan(p.x*0.9,p.y+0.14); float pet=0.20+0.13*abs(cos(an*3.5)); float l=step(-0.14,p.y)*ln(r-pet,0.022)+step(-0.14,p.y)*ln(r-pet*0.55,0.016); float box=max(abs(p.x)-1.06,abs(p.y)-0.38); v+=ln(box,0.018); v+=ln(max(abs(p.x)-0.62,abs(p.y)-0.30)+0.10*step(0.48,abs(p.x)),0.014)*0.8; float run=0.55+0.45*sin(p.x*5.0-TIME*3.0); vec3 k=col*v*run+mix(vec3(0.4,0.9,1.0),vec3(1.0),0.3)*l; ALBEDO=k*(0.28+night*1.5); }")
static func _wave(c: Color) -> Material:
	return _mat("wave", c, "shader_type spatial; render_mode cull_disabled, shadows_disabled; uniform vec3 col; void fragment(){ float y=1.0-UV.y; float x=UV.x; float w=0.30+0.20*sin(x*6.0+0.6); float a=smoothstep(0.015,0.0,abs(y-w)-0.17*(0.4+x)); float b=smoothstep(0.015,0.0,abs(y-w-0.30*(0.5+0.5*x))-0.045); if(a+b<0.5) discard; vec3 k=mix(col*0.75,col*0.18,clamp((y-w)*3.0+0.5,0.0,1.0)); ALBEDO=mix(k,vec3(0.9),step(0.5,b)*step(a,0.5)); ROUGHNESS=0.3; METALLIC=0.1; }")
## Seven chrome lamps on a rail above the windscreen.
static func _body(S: Vector3) -> ArrayMesh:
	var b := MeshBuilder.new(); b.box("metal", Vector3(0, S.y + 0.08, 4.28), Vector3(2.0, 0.04, 0.04), Color(0.8, 0.8, 0.82), "fblrtd")
	for i in 7:
		var x := (i - 3) * 0.30; b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(x, S.y + 0.15, 4.24)); b.lathe("metal", Vector3.ZERO, [Vector2(0.0, 0.0), Vector2(0.10, 0.02), Vector2(0.125, 0.11), Vector2(0.125, 0.14), Vector2(0.105, 0.15)], 12, Color(0.86, 0.87, 0.90)); b.lathe("lampw", Vector3.ZERO, [Vector2(0.105, 0.135), Vector2(0.0, 0.16)], 12, Color(0.96, 0.96, 0.92))
	b.xf = Transform3D.IDENTITY; return b.commit()
