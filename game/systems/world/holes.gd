class_name Holes
## How a pothole looks: broken edge, stones, depth that shifts with the eye, brown water in some. Where they are and what they do to wheels: Potholes.
static func draw(b: ChunkBuilder, e: int) -> void:
	for h in Potholes.of(b.P, e):
		var c: Vector3 = h[0] - b.O; if not b._in(c): continue
		var k: float = float(h[1]) * 1.75; var q := [c + Vector3(-k, 0, k), c + Vector3(k, 0, k), c + Vector3(k, 0, -k), c + Vector3(-k, 0, -k)]; for i in 4: q[i].y = b.H(q[i].x, q[i].z) + 0.066
		b.base.quad("hole", q[0], q[1], q[2], q[3], Color(1.0 if h[3] else 0.0, fposmod(c.x * 0.37 + c.z * 0.73, 1.0), h[1]))
		if planted(b.P, e, h): plant(b.base, c + Vector3(0, b.H(c.x, c.z) - c.y + 0.04, 0), h)
## The people of the street got tired of waiting: one large dry hole in about thirty has a banana plant in it, with a sign and a red cloth.
static func planted(P: Place, e: int, h: Array) -> bool: return h[1] > 0.46 and P.ewidth(e) >= 4.5 and P.ecls(e) > 4 and absi(hash("banana%d%d" % [int(h[0].x * 10), int(h[0].z * 10)])) % 30 == 0
const SAY := ["Welcome to\nour pond", "Planted by\nthe street", "Harvest\nin June", "Free swimming\nafter rain"]
static func plant(m: MeshBuilder, c: Vector3, h: Array) -> void:
	var r := RandomNumberGenerator.new(); r.seed = hash(h[0]); for i in 11: var a := i * TAU / 11; m.lathe("concrete", c + Vector3(cos(a), 0, sin(a)) * (float(h[1]) * 0.85), [Vector2(0.11, -0.04), Vector2(0.12, 0.06), Vector2(0.07, 0.12), Vector2(0, 0.14)], 6, Color(0.56, 0.52, 0.47).darkened(0.3 * r.randf()))
	m.lathe("flat", c, [Vector2(float(h[1]) * 0.8, 0.0), Vector2(float(h[1]) * 0.5, 0.09), Vector2(0, 0.13)], 12, Color(0.27, 0.17, 0.10)); var H := 1.15; m.lathe("cloth", c, [Vector2(0.09, 0), Vector2(0.075, 0.5), Vector2(0.045, H)], 9, Color(0.36, 0.44, 0.17))
	for i in 7: var a := i * 2.4 + r.randf() * 0.5; FishFarm.leaf(m, c + Vector3.UP * (H - 0.08), Vector3(cos(a), 0, sin(a)) * r.randf_range(0.65, 0.95), r.randf_range(0.45, 0.85), 0.13, Color(0.22, 0.47, 0.10).lightened(0.10 * r.randf()), 0.75)
	m.box("wood", c + Vector3(0.38, 0.45, 0.12), Vector3(0.045, 0.95, 0.045), Color(0.44, 0.30, 0.18), "fblr"); m.box("signpaint", c + Vector3(0.38, 0.92, 0.15), Vector3(0.62, 0.40, 0.025), Color(0.90, 0.88, 0.80), "fblrtd"); m.quad("cloth", c + Vector3(0.0, 0.72, 0.09), c + Vector3(0.20, 0.66, 0.10), c + Vector3(0.20, 0.86, 0.10), c + Vector3(0.0, 0.92, 0.09), Color(0.74, 0.07, 0.06)); m.quad("cloth", c + Vector3(0.20, 0.66, 0.09), c + Vector3(0.0, 0.72, 0.08), c + Vector3(0.0, 0.92, 0.08), c + Vector3(0.20, 0.86, 0.09), Color(0.62, 0.06, 0.05))
const CODE := "shader_type spatial; render_mode diffuse_burley; global uniform float rain; uniform sampler2D noise : filter_linear_mipmap, repeat_enable; uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable; varying vec3 c; varying highp vec3 w;
float edge(vec2 u,vec2 s){ vec2 n=texture(noise,s+u*0.10).rg; return length(u)*(1.0+0.75*(n.x-0.5)+0.45*(n.y-0.5)); }
void vertex(){ c=COLOR.rgb; w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){ vec2 u=(UV*2.0-1.0)*1.75; vec2 s=vec2(c.g,c.g*3.7); vec3 v=normalize(CAMERA_POSITION_WORLD-w); vec3 r=normalize((INV_VIEW_MATRIX*vec4(TANGENT,0.0)).xyz); vec3 f=normalize((INV_VIEW_MATRIX*vec4(BINORMAL,0.0)).xyz); vec2 sl=vec2(dot(v,r),dot(v,f))/max(v.y,0.22);
 float e0=edge(u,s); if(e0>1.18) discard; vec2 k=u-sl*0.16*(1.0-smoothstep(0.75,1.0,e0)); float e=edge(k,s); float d=1.0-smoothstep(0.55,1.0,e); vec3 st=texture(alb,w.xz*1.3+k*0.1).rgb; vec4 n=texture(noise,w.xz*1.7);
 vec3 a=mix(st*vec3(0.62,0.58,0.54),vec3(0.30,0.24,0.18)*(0.45+0.9*n.r),d); a*=mix(1.0,0.50,smoothstep(0.80,0.98,e)*step(e0,1.0)*smoothstep(-0.1,0.5,e-e0+0.12)); a=mix(a,st*vec3(1.05,1.0,0.94),smoothstep(0.98,1.10,e0));
 float rough=0.95; float wt=max(step(0.5,c.r),smoothstep(0.2,0.5,rain))*smoothstep(0.86,0.74,e); a=mix(a,vec3(0.17,0.13,0.09),wt*0.85); rough=mix(rough,0.05,wt); ALBEDO=a; ROUGHNESS=rough; SPECULAR=mix(0.3,0.6,wt);
 if(wt<0.5){ vec2 g=vec2(texture(noise,w.xz*1.7+vec2(0.01,0.0)).r-n.r,texture(noise,w.xz*1.7+vec2(0.0,0.01)).r-n.r)*3.0; NORMAL_MAP=normalize(vec3(g,1.0))*0.5+0.5; } }"
