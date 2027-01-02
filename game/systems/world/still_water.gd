class_name StillWater
## What lakes and rivers mirror: a small map of the town, one cell every few metres, with the colour and the height of the house or tree that stands there.
## The water follows the mirrored look across this map, so houses, palms, lit windows and lamps lie upside down in it. No second picture of the world is drawn, so it costs little.
const M := 512
static func map(P: Place) -> ImageTexture:
	var d := PackedByteArray(); d.resize(M * M * 4); var k := M / (2.0 * P.R)
	if not P.water.is_empty():
		var wet := PackedByteArray(); wet.resize(64 * 64); for i in range(0, P.water.size(), 3):      # only what stands within sight of water is needed
			var v := P.water[i]; var cx := int((v.x + P.R) / (2.0 * P.R) * 64.0); var cz := int((v.z + P.R) / (2.0 * P.R) * 64.0); var r := int(ceilf(220.0 / (2.0 * P.R / 64.0)))
			if cx < 0 or cz < 0 or cx > 63 or cz > 63 or wet[cz * 64 + cx] == 2: continue
			wet[cz * 64 + cx] = 2; for z in range(maxi(cz - r, 0), mini(cz + r, 63) + 1): for x in range(maxi(cx - r, 0), mini(cx + r, 63) + 1): if wet[z * 64 + x] == 0: wet[z * 64 + x] = 1
		var pal: Array = ChunkBuilder.PAL.get(P.id, ChunkBuilder.PAL.get(P.head.state, ChunkBuilder.NORTH)); var s64 := 64.0 / (2.0 * P.R)
		for t in range(0, P.trees.size(), 5):
			if P.trees[t + 4] <= 0.0: continue
			var x := P.trees[t] + P.R; var z := P.trees[t + 2] + P.R; var a := int(z * s64) * 64 + int(x * s64); if a < 0 or a >= 4096 or wet[a] == 0: continue
			var i := (int(z * k) * M + int(x * k)) * 4; if i < 0 or i >= d.size(): continue
			d[i] = 20; d[i + 1] = 34; d[i + 2] = 14; d[i + 3] = maxi(d[i + 3], int(clampf(7.0 * P.trees[t + 4], 4.0, 12.0) * 4.0))
		for q in P.bi.size() / 6:
			var o := q * 6; var v0 := P.bi[o]; var n := P.bi[o + 1]; var v := P.bv[v0]; var a := int((v.y + P.R) * s64) * 64 + int((v.x + P.R) * s64); if a < 0 or a >= 4096 or wet[a] == 0: continue
			var lo := v; var hi := v; for i in range(v0 + 1, v0 + n): lo = lo.min(P.bv[i]); hi = hi.max(P.bv[i])
			var c: Color = pal[P.bi[o + 4] % pal.size()]; c = c.srgb_to_linear(); var h := int(clampf(P.bf[q * 4 + 1] + 1.0, 3.0, 63.0) * 4.0)
			for z in range(maxi(int((lo.y + P.R) * k), 0), mini(int((hi.y + P.R) * k), M - 1) + 1): for x in range(maxi(int((lo.x + P.R) * k), 0), mini(int((hi.x + P.R) * k), M - 1) + 1):
				var i := (z * M + x) * 4; if d[i + 3] < h: d[i] = int(c.r * 200); d[i + 1] = int(c.g * 200); d[i + 2] = int(c.b * 200); d[i + 3] = h
	return ImageTexture.create_from_image(Image.create_from_data(M, M, false, Image.FORMAT_RGBA8, d))
## The light of the hour for all still water.
static var _now := []
static func light(hor: Color, day: float, sun: Vector3, sc: Color) -> void:
	_now = [hor, day, sun, sc]
	for n in ["water", "far_water"]:
		if not Mats._m.has(n): continue
		var m := Mats._m[n] as ShaderMaterial
		m.set_shader_parameter("hor", Vector3(hor.r, hor.g, hor.b)); m.set_shader_parameter("day", day); m.set_shader_parameter("sun", sun); m.set_shader_parameter("sunc", Vector3(sc.r, sc.g, sc.b))
static func again() -> void: if _now.size() > 0: light(_now[0], _now[1], _now[2], _now[3])
const LAKE := "shader_type spatial; render_mode specular_schlick_ggx, diffuse_burley, ambient_light_disabled; " + Shaders.COMMON + "uniform sampler2D noise : filter_linear_mipmap, repeat_enable; uniform sampler2D town : filter_linear, repeat_disable; uniform vec3 deep : source_color=vec3(0.15,0.25,0.22); uniform vec3 shallow : source_color=vec3(0.36,0.38,0.27); uniform vec3 hor=vec3(0.6,0.68,0.74); uniform float day=1.0; uniform vec3 sun=vec3(0.3,0.7,0.4); uniform vec3 sunc=vec3(1.0); uniform sampler2D mask : filter_nearest, repeat_disable; uniform bool is_far=false; uniform float half_size=1000.0; uniform float chunks=20.0; varying highp vec3 w;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; if(is_far){ vec2 c=(UV+half_size)/(chunks*100.0); if(texelFetch(mask,ivec2(c*chunks),0).r>0.5) VERTEX=vec3(0.0,-500.0,0.0); } }
void fragment(){ highp vec2 p=w.xz; vec3 e=CAMERA_POSITION_WORLD-w; float d=length(e); e/=d; float k=1.0/(1.0+d*0.016); float T=TIME;
 float gust=smoothstep(0.34,0.66,texture(noise,p*0.0045+vec2(T*0.004,-T*0.003)).r); float am=mix(0.45,1.15,gust)+rain*0.5;
 vec2 a=texture(noise,p*0.043+vec2(T*0.016,T*0.011)).rg-0.5; vec2 b=texture(noise,p*0.17-vec2(T*0.032,T*0.019)).gr-0.5; vec2 c=texture(noise,p*0.61+vec2(T*0.07,-T*0.055)).rg-0.5; float s1=texture(noise,p*vec2(0.62,1.5)+vec2(T*0.050,T*0.020)).r-0.5; float s2=texture(noise,p*vec2(2.4,4.6)-vec2(T*0.10,T*0.14)).g-0.5; vec2 g=(a*0.20+b*0.30*k+c*0.34*k*k+vec2(s1*0.16+s2*0.16*k,s1*0.30*mix(k,1.0,0.3)+s2*0.42*k*k))*am;
 vec3 n=normalize(vec3(-g.x,1.0,-g.y)); NORMAL=normalize((VIEW_MATRIX*vec4(n,0.0)).xyz);
 bool in_=max(abs(p.x),abs(p.y))<place.x; float dp=in_?max(0.0,w.y-hgt(p)):5.0; vec3 body=mix(shallow,deep,1.0-exp(-dp*0.9)); body=mix(vec3(0.16,0.12,0.075),body,smoothstep(0.0,0.55,dp+a.x*0.3)); body*=0.85+0.5*(texture(noise,p*0.011).g);
 vec3 r=reflect(-e,normalize(vec3(-g.x*0.55,1.0,-g.y*0.55))); r.y=abs(r.y)+0.012; r=normalize(r); float up=pow(clamp(r.y,0.0,1.0),0.55);
 vec3 zen=mix(vec3(0.010,0.016,0.036),vec3(0.20,0.37,0.60),day)*mix(1.0,0.45,rain); vec3 sky=mix(hor*hor*mix(1.0,0.80,day),zen,up); float cl=smoothstep(0.50,0.72,texture(noise,r.xz/(r.y+0.25)*0.05+vec2(T*0.0008,0.0)).r); sky=mix(sky,vec3(0.80,0.82,0.84)*mix(0.03,0.85,day),cl*0.35*smoothstep(0.05,0.3,r.y));
 float cov=0.0; vec3 seen=vec3(0.0); vec3 lit=vec3(0.0); float t=3.0; float wob=(s1+b.x*0.6)*7.0; if(in_&&d<900.0){ for(int i=0;i<15;i++){ vec2 q=p+r.xz*t; float y=r.y*t+wob*min(t*0.012,1.0); vec4 m=textureLod(town,(q+place.x)/(2.0*place.x),0.0); float h=m.a*63.75; float sf=1.4+t*0.05; float s=smoothstep(y-sf,y+sf,h)*smoothstep(0.02,0.10,m.a)*(1.0-cov)*0.92; h=h; vec3 wc=mix(vec3(dot(m.rgb,vec3(0.33))),m.rgb,0.7)*1.05; float fl=fract(y/3.1); vec2 ce=floor(q/4.3); float rn=fract(sin(dot(ce+floor(y/3.1)*7.0,vec2(12.9898,78.233)))*43758.5);
   if(m.r>0.10){ wc*=mix(1.0,0.45,step(0.35,fl)*step(fl,0.78)*step(0.35,rn)); lit+=s*step(0.66,rn)*step(0.35,fl)*step(fl,0.78)*vec3(1.0,0.70,0.36)*0.55; } seen+=wc*s; cov+=s; lit+=pool(q)*smoothstep(9.0,1.0,y)*0.26*(1.0-cov); t*=1.36; } }
 vec3 refl=sky*(1.0-cov)+seen*(0.05+0.90*day)*mix(vec3(0.5,0.6,0.9),vec3(1.0),day)+lit*(1.0-day);
 float F=0.07+0.84*pow(1.0-clamp(dot(e,n),0.0,1.0),3.4); F=min(F,0.80)*mix(1.0,0.82,rain);
 float gl=pow(max(dot(r,sun),0.0),420.0)*6.0+pow(max(dot(r,sun),0.0),60.0)*0.22; refl+=sunc*gl*day*(1.0-cov)*(1.0-rain);
 float lap=sin(dp*9.0-T*1.1+(a.x+b.x)*6.0); float foam=smoothstep(0.55,1.0,lap)*smoothstep(0.42,0.02,dp)*smoothstep(0.40,0.62,texture(noise,p*0.9).g); foam=max(foam,smoothstep(0.06,0.0,dp)*0.35); 
 float weed=in_?smoothstep(0.60,0.66,texture(noise,p*0.019+0.37).b+0.10*(texture(noise,p*0.35).r-0.5))*smoothstep(1.9,0.5,dp)*smoothstep(0.02,0.25,dp):0.0; float leaf=texture(noise,p*1.7).r; weed*=smoothstep(0.30,0.42,leaf); 
 float drop=rain*smoothstep(0.66,0.80,texture(noise,p*1.3+vec2(floor(T*9.0)*0.37,floor(T*9.0)*0.71)).g)*k;
 body*=1.0+clamp(dot(g,vec2(0.35,0.94))*1.5*k,-0.22,0.30); vec3 am3=(hor*hor*0.55+zen*0.5); vec3 col=mix(body,vec3(0.72,0.76,0.74),clamp(foam*0.75+drop*0.35,0.0,1.0)); col=mix(col,mix(vec3(0.035,0.10,0.022),vec3(0.13,0.26,0.05),leaf),weed); F*=1.0-max(weed*0.93,foam*0.6);
 ALBEDO=col*(1.0-F); EMISSION=refl*F+col*am3*(1.0-F)+col*pool(p)*0.10; ROUGHNESS=mix(0.24,0.85,max(weed,foam)); SPECULAR=0.0; }"
