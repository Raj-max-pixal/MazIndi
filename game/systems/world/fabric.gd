class_name Fabric
## Cloth that looks like cloth: long folds that fall from where it hangs, a weave you see from close by, light that shines through, and wind.
## Three materials share it: "fabric" (plain, in the colour of the corner), "banner" and "signcloth" (printed). COLOR.a below 1 lets that corner swing.
const HEAD := "shader_type spatial; render_mode cull_back, diffuse_burley; global uniform float night; global uniform float wind; uniform sampler2D weave : filter_linear_mipmap_anisotropic, repeat_enable; varying vec4 c; varying highp vec2 f; varying float z;
float folds(highp vec2 p){ float s=sin(p.x*1.7+p.y*0.6)*1.3; return 0.50*sin(p.x*7.3+s+sin(p.y*1.9+p.x)*0.7)+0.28*sin(p.x*13.1-p.y*2.3+s*1.7)+0.22*sin(p.x*3.1+p.y*4.7+TIME*1.6); }
void vertex(){ c=COLOR; highp vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 t=normalize((MODEL_MATRIX*vec4(TANGENT,0.0)).xyz); float s=(t.x+t.z*0.71)<0.0?-1.0:1.0; z=s; f=vec2(dot(w,t)*s,w.y); float a=1.0-COLOR.a; VERTEX+=vec3(0.6,0.0,0.8)*a*(sin(TIME*1.5+w.x*0.8+w.z*0.9)+0.4*sin(TIME*3.7+w.x*2.1))*(0.10+0.35*wind); }
"
const TAIL := " float far=length(VERTEX); float k=smoothstep(60.0,12.0,far); highp float h=folds(f); vec2 d=vec2(folds(f+vec2(0.015,0.0))-h,folds(f+vec2(0.0,0.015))-h)/0.015; vec3 n=vec3(-d.x*0.11*z,-d.y*0.11,1.0); vec3 g=texture(weave,f*11.0).rgb*2.0-1.0; n.xy+=g.xy*0.55*smoothstep(9.0,2.0,far); ALBEDO=t*(0.86+0.38*h*(0.45+0.55*k)); NORMAL=normalize(TANGENT*n.x+BINORMAL*n.y+NORMAL*n.z); ROUGHNESS=0.93; SPECULAR=0.2; BACKLIGHT=t*0.38; EMISSION=t*night*GLOW; }"
static func code(kind: String) -> String:
	if kind == "fabric": return HEAD + "void fragment(){ vec3 t=c.rgb*c.rgb*0.7+c.rgb*0.3;" + TAIL.replace("GLOW", "0.0")
	return HEAD.replace("uniform sampler2D weave", "uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D weave") + "void fragment(){ vec3 t=texture(tex,UV).rgb*0.95;" + TAIL.replace("GLOW", "0.40")
## Hanging cloth from a to b (left to right as seen), h high, printed on both sides if asked. swing: how much its lower edge moves.
static func hang(m: MeshBuilder, a: Vector3, b: Vector3, h: float, col: Color, swing := 0.3) -> void:
	var lo := Color(col, 1.0 - swing); m.quad("fabric", a - Vector3.UP * h, b - Vector3.UP * h, b, a, col, lo); m.quad("fabric", b - Vector3.UP * h, a - Vector3.UP * h, a, b, col, lo)
