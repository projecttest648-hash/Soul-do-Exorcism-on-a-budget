shader_type canvas_item;
render_mode unshaded;

// One field per map, including the pieces behind paths and the road.
uniform int material_id = 0;
uniform vec2 origin;
varying vec2 local;
varying vec4 tint;
void vertex(){
	local = VERTEX;
	tint = COLOR;
}
float grain(vec2 p){
	vec3 a = fract(p.xyx * vec3(.1031,.103,.0973));
	a += dot(a,a.yzx + 33.33);
	return fract((a.x + a.y)*a.z);
}
float patch(vec2 p){
	vec2 q=floor(p);
	vec2 f=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(grain(q),grain(q+vec2(1.,0.)),f.x),
			mix(grain(q+vec2(0.,1.)),grain(q+1.),f.x),f.y);
}
vec3 lawn(vec2 p,float speck){
	vec2 uv=p*vec2(.022,.036);
	float broad=patch(uv);
	float clump=patch(uv*4.4+vec2(2.,11.));
	float fleck=patch(uv*12.);
	float height=.54*broad+.28*clump+.14*fleck+.04*speck;
	vec3 c=mix(vec3(.112,.273,.202),vec3(.35,.514,.237),smoothstep(.1,.58,height));
	c=mix(c,vec3(.608,.652,.289),smoothstep(.50,.89,height));
	c=floor(c*36.+.5)/36.;
	// Spaced tufts on the edges of the darker patches. Each blade is a pixel wide.
	vec2 cell=floor(p/vec2(8.,6.));
	float r=grain(cell+99.);
	if(r>.71 && clump<.63){
		vec2 a=mod(p,vec2(8.,6.))-vec2(2.+floor(4.*fract(r*29.)),3.+floor(2.*fract(r*37.)));
		float x=abs(a.x);
		if(a.y==1. && x<=2.)c*=.85;
		if((x<=1. && a.y==0.)||(x==2. && a.y==-1.)||(x==0. && a.y==-1.))c*=.72;
		if((a.y==-2. && ((x==2. && r>.85) || a.x==0.))||(x==1. && a.y==-1.))c+=vec3(.114,.091,.035);
	}
	if(speck>.95)c+=vec3(.059,.049,.014);
	return c;
}
vec3 trail(vec2 p,float speck){
	float earth=.75*patch(p*vec2(.024,.054))+.25*patch(p*vec2(.12,.25));
	vec3 c=mix(vec3(.49,.346,.218),vec3(.844,.676,.429),floor(earth*7.)/7.);
	vec2 q=floor(p/vec2(8.,7.));
	float pebble=grain(q+3.);
	if(pebble>.70){
		vec2 a=mod(p,vec2(8.,7.))-vec2(2.+floor(4.*fract(pebble*37.)),2.+floor(4.*fract(pebble*21.)));
		if(abs(a.x)<1.+step(.88,pebble)){
			if(a.y==0.)c*=.80;
			if(a.y==-1.)c+=vec3(.074,.067,.039);
		}
	}
	return c+(speck-.5)*.028;
}
void fragment(){
	vec2 pos=floor(local);
	vec2 p=pos+origin;
	float speck=grain(p);
	vec3 col;
	if(material_id==0){
		col=lawn(p,speck);
	}else if(material_id==1){
		col=trail(p,speck);
	}else if(material_id==2){
		float wear=patch(p*vec2(.029,.119));
		col=mix(vec3(.273,.311,.331),vec3(.38,.40,.398),floor(wear*5.)*.2);
		col+=(speck-.5)*.038+step(.982,speck)*.067;
	}else{
		vec2 step_px=vec2(23.,15.);
		vec2 t=mod(pos,step_px);
		float slab=grain(floor(pos/step_px)+origin);
		col=mix(vec3(.62,.574,.492),vec3(.726,.684,.577),slab*.67+patch(p*.13)*.33);
		if(material_id==4){
			if(t.y==1. || t.x==1.)col+=vec3(.067,.067,.059);
			if(t.x==0. || t.y==0.)col*=.795;
		}
		col+=(speck-.5)*.035;
	}
	COLOR=vec4(col,1.)*tint;
}
