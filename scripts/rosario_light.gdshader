shader_type canvas_item;
render_mode unshaded;
uniform float sunlight=0.0;
uniform bool choir=false;

float pool(vec2 p,vec2 size){
	vec2 d=p/size;
	float light=max(0.,1.-dot(d,d));
	return light*light;
}

void fragment(){
	vec2 p=floor(UV*vec2(688.,384.))+.5;
	vec2 a=vec2(abs(p.x-344.),p.y);
	float night=1.-sunlight;
	float flicker=.94+.035*sin(TIME*4.8)+.025*sin(TIME*7.4);
	float choir_lamp=choir?.48:1.;
	vec2 window=vec2(abs(a.x-162.)-36.,p.y-83.);
	float glass=pool(window,vec2(34.,59.));
	float lamp=pool(a-vec2(162.,87.),vec2(34.,48.))*.44;
	lamp+=pool(a-vec2(162.,87.),vec2(14.,17.))*.51;
	float wall_y=min(abs(p.y-163.),min(abs(p.y-237.),abs(p.y-312.)));
	vec2 wall=vec2(a.x-241.,wall_y);
	lamp+=pool(wall,vec2(48.,51.))*.42+pool(wall,vec2(15.,18.))*.63;
	float altar=pool(a-vec2(0.,104.),vec2(137.,84.))*.38;
	altar+=pool(a-vec2(0.,72.),vec2(36.,41.))*.5;
	float candles=pool(a-vec2(32.,107.),vec2(23.,24.))*.6;
	candles+=pool(a-vec2(85.,105.),vec2(28.,24.))*.7;
	candles+=pool(p-vec2(182.,117.),vec2(40.,32.))*.68;
	float warm=lamp+altar+candles*choir_lamp*flicker;
	float shadow=1.-pool(a-vec2(0.,193.),vec2(340.,244.));
	float shade=.025+.19*night+shadow*(.11+.18*night);
	shade-=warm*.43+glass*.37;
	float inside=1.-smoothstep(.0,6.,max(a.x-249.,abs(a.y-196.)-151.));
	float beam_x=abs(abs(p.x-344.-(p.y-83.)*.26)-162.)-36.;
	float shafts=(1.-smoothstep(10.,23.,abs(beam_x)))*smoothstep(83.,102.,p.y)*(1.-smoothstep(109.,268.,p.y));
	shafts*=.50+.50*smoothstep(.0,3.,abs(mod(beam_x+4.,9.)-4.));
	float rays=shafts*(.095+.12*sunlight)+glass*.105;
	float gold=warm*(.26+.12*night);
	float ink=clamp(shade,0.,.65);
	vec3 tone=mix(vec3(.23,.58,1.),vec3(.94,.91,.67),sunlight);
	float alpha=ink+gold+rays;
	vec3 total=vec3(.018,.031,.11)*ink+vec3(1.,.645,.244)*gold+tone*rays;
	COLOR=vec4(total/max(.001,alpha),clamp(alpha*inside,0.,.80));
}
