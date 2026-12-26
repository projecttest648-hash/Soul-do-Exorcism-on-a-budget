shader_type canvas_item;
render_mode unshaded;
uniform bool foliage;
uniform float variant=0.0;
varying vec4 tint;
varying vec2 here;
void vertex(){
	tint=COLOR;
	here=VERTEX;
}
void fragment(){
	vec4 px=texture(TEXTURE,UV);
	vec3 rgb=px.rgb;
	float l=dot(rgb,vec3(.24,.62,.14));
	float green=smoothstep(.00,.095,rgb.g-rgb.b)*smoothstep(-.074,.052,rgb.g-rgb.r);
	if(foliage){
		// Cool shadows, avocado mid-tones and a small light-facing highlight.
		float v=clamp(l-.05-here.x*.0013+variant*.015,0.,1.);
		vec3 leaf=mix(vec3(.083,.198,.182),vec3(.238,.438,.251),smoothstep(.13,.485,v));
		leaf=mix(leaf,vec3(.589,.725,.317),smoothstep(.42,.73,v));
		leaf=mix(leaf,vec3(.859,.844,.423),smoothstep(.68,.9,v));
		leaf+=vec3(.053,.004,-.047)*variant;
		// A few golden crowns among the deep mango greens.
		float ochre=smoothstep(.52,.96,variant)*smoothstep(.25,.65,v);
		vec3 yellow=mix(vec3(.41,.38,.126),vec3(1.,.796,.297),smoothstep(.22,.81,v));
		leaf=mix(leaf,yellow,ochre*.8);
		leaf+=vec3(.053,.046,.004)*smoothstep(.44,.87,v);
		rgb=mix(rgb,leaf,green);
	}else{
		rgb=(mix(vec3(l),rgb,1.18)-.43)*1.08+.43;
		rgb+=vec3(.04,.021,-.021)*variant*smoothstep(.12,.56,l);
		rgb=mix(rgb,vec3(.29,.456,.228)*l*1.85,green*.35);
	}
	rgb+=vec3(.018,.041,.075)*(1.-smoothstep(.02,.27,l));
	COLOR=vec4(floor(clamp(rgb,0.,1.)*36.+.5)/36.,px.a)*tint;
}
