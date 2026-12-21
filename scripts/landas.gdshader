shader_type canvas_item;
render_mode unshaded;
uniform vec4 lamp;
uniform float seconds;
uniform bool estate = false;

float h(vec2 p){
	vec3 a=fract(p.xyx*vec3(.1031,.103,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float cloud(vec2 p){
	vec2 f=smoothstep(vec2(0.),vec2(1.),fract(p));
	vec2 i=floor(p);
	return mix(mix(h(i),h(i+vec2(1.,0.)),f.x),mix(h(i+vec2(0.,1.)),h(i+1.),f.x),f.y);
}
float glow(vec2 delta,float radius){
	float d=length(delta);
	return (1.-smoothstep(2.,radius,d))*.44+(1.-smoothstep(2.,12.,d))*.64;
}
void fragment(){
	vec2 p=floor(UV*vec2(688.,384.));
	float t=floor(seconds*12.)/12.;
	vec3 base=texture(TEXTURE,UV).rgb;
	if(!estate && p.y>238. && p.y<310. && (p.x<303.||p.x>350.) && base.b>base.r+.10 && base.b>base.g-.02){
		// Current and moving silver highlights stay within the stream.
		float crest=cloud(vec2(p.x*.115-t*1.07,p.y*.9+.17*sin(t*1.4+p.x*.1)));
		base+=vec3(.14,.26,.26)*smoothstep(.71,.87,crest);
	}
	vec2 delta=p-lamp.xy;
	float d=length(delta);
	float beam=smoothstep(.79,.978,dot(delta/max(d,1.),lamp.zw));
	float hand=max(1.-smoothstep(4.,62.,d),beam*(1.-smoothstep(16.,172.,d)));
	// Cold moonlight preserves the steps of the pixel palette. Bleach live
	// greens into a muted teal, keeping the weathered boards and brick warm.
	float gray=dot(base,vec3(.29,.57,.14));
	float leaves=smoothstep(.0,.08,base.g-base.r);
	float water=smoothstep(.0,.13,base.b-base.r);
	vec3 material=mix(base,vec3(gray),.29+leaves*.5+water*.15);
	vec3 moon=estate?vec3(.56,.59,.77):vec3(.40,.61,.77);
	float falloff=1.-.41*smoothstep(.32,.7,length(UV-.5));
	vec3 color=material*moon+vec3(.004,.024,.05);
	color+=vec3(-.015,.022,.005)*leaves;
	color*=falloff*(.76+.35*smoothstep(.15,.55,gray));
	float fire=0.;
	if(estate){
		float blink=smoothstep(.92,.995,sin(t*2.4+.4*cos(t*4.)));
		fire=glow(p-vec2(393.,128.),42.)*.52;
		fire=max(fire,glow(p-vec2(359.,74.),45.)*(.74-.7*blink));
	}else{
		fire=glow(p-vec2(292.,213.),40.)*(.6-.37*smoothstep(.86,.98,sin(t*2.)));
	}
	fire*=.88+.06*sin(t*5.)+.06*sin(t*11.);
	color=mix(color,material*vec3(1.23,.83,.59)+vec3(.18,.085,.022),fire);
	// Two banks of ground mist drift through the grove and around the gate.
	vec2 uv=p*vec2(.010,.049)+vec2(-t*.078,t*.013);
	float fog=smoothstep(.35,.86,.68*cloud(uv)+.32*cloud(uv*2.6+5.));
	float low=cloud(vec2(p.x*.006+t*.056,p.y*.059));
	float bank=1.-smoothstep(5.,60.,abs(p.y-(estate?248.:266.)+sin(p.x*.024+t*.23)*11.));
	float haze=fog*(.23+.48*bank)+low*low*bank*.44;
	color+=mix(vec3(.118,.196,.214),vec3(.16,.16,.203),float(estate))*haze;
	vec3 torch=material*vec3(1.03,1.,.80)+vec3(.095,.088,.052);
	COLOR=vec4(mix(color,torch,hand*(.97+.02*sin(seconds*4.))),1.);
}
