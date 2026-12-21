shader_type canvas_item;
render_mode unshaded;
uniform vec4 lamp;
uniform float seconds;
uniform int room;
uniform vec4 candles=vec4(289.,83.,399.,83.);
uniform vec4 room_bounds=vec4(0.,0.,1.,1.);
varying float energy;
varying vec2 moved;
void vertex(){
	energy=max(COLOR.g-COLOR.r,0.);
	moved=((MODEL_MATRIX*vec4(VERTEX,0.,1.)).xy-room_bounds.xy)/room_bounds.zw;
}

float hash(vec2 p) {
	return fract(52.982 * fract(dot(p,vec2(0.06711,0.005837))));
}
float fog(vec2 p) {
	vec2 f = smoothstep(vec2(0.),vec2(1.), fract(p));
	vec2 i = floor(p);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
float light_at(vec2 p,vec2 origin){
	float d=length(p-origin);
	float veil=1.-smoothstep(9.,94.,d);
	return (.68/(1.+d*d*.0014)+.32*(1.-smoothstep(1.,15.,d)))*veil;
}
void fragment(){
	// Both layer UVs map to the same room and share the same flashlight.
	vec2 p=floor(UV/TEXTURE_PIXEL_SIZE);
	p.y=mod(p.y,384.);
	if(energy>0.)p=floor(moved);
	vec4 texel=texture(TEXTURE,UV);
	vec3 base=texel.rgb;
	float gray=dot(base,vec3(.27,.6,.13));
	float falloff=1.-.48*smoothstep(.29,.69,length(p/vec2(688.,384.)-.5));
	vec3 wood=mix(base,vec3(gray),.33);
	vec3 shade=wood*vec3(.52,.57,.74)+vec3(.003,.018,.048);
	shade*=falloff*(.83+.24*smoothstep(.12,.6,gray));
	float sky=smoothstep(.05,.25,base.b-base.r);
	shade+=sky*base*vec3(.12,.19,.24);
	float t=floor(seconds*15.)/15.;
	float glow=0.;
	if(room==0)glow=light_at(p,vec2(617,180));
	if(room==1)glow=light_at(p,vec2(579,219));
	if(room==2)glow=light_at(p,vec2(539,95));
	if(room==3)glow=light_at(p,vec2(544,182));
	if(room==4)glow=max(light_at(p,vec2(136,270)),light_at(p,vec2(547,270)));
	if(room==5)glow=max(light_at(p,candles.xy),light_at(p,candles.zw));
	float flutter=.78+.055*sin(8.*t)+.026*cos(14.6*t)+.095*(fog(vec2(t*2.4,float(room)))-.5);
	// Warm pool against cool light from the capiz windows.
	float pool=1.-smoothstep(28.,135.,abs(p.x-344.));
	shade+=vec3(.012,.028,.048)*pool*(1.-smoothstep(130.,290.,p.y))*(.85+.15*sin(t*1.6));
	shade*=1.-.17*(1.-smoothstep(.0,12.,abs(p.y-139.)));
	shade=mix(shade,wood*vec3(1.37,.93,.53)+vec3(.22,.085,.03),glow*flutter);
	vec2 wind=p*vec2(.011,.038)-vec2(.067*t,0.);
	shade+=vec3(.035,.059,.073)*smoothstep(.37,.91,fog(wind)*.66+fog(2.3*wind)*.34);
	vec2 rel=p-lamp.xy;
	float dist=length(rel);
	float beam=smoothstep(.78,.978,dot(rel/max(1.,dist),lamp.zw));
	float lit=max(1.-smoothstep(3.,62.,dist),beam*(1.-smoothstep(9.,190.,dist)));
	vec3 warm=wood*vec3(1.10,1.02,.83)+vec3(.105,.091,.051);
	vec3 final_color=mix(shade,warm,lit*(.92+.018*sin(5.*t))*(1.-.67*glow));
	vec3 cold=base*vec3(.73,1.04,1.07)+vec3(.048,.19,.19);
	COLOR=vec4(mix(final_color,cold,energy*(.75+.08*sin(t*4.))),texel.a);
}
