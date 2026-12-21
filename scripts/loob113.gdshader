shader_type canvas_item;
render_mode unshaded;
uniform float sunlight=0.0;
uniform vec3 tint=vec3(1.0,0.73,0.42);
uniform float low=0.0;
uniform float sconce_offset=85.0;
uniform float cool=0.0;
uniform float half_width=244.0;
float lamp(vec2 at,vec2 radius){
 vec2 d=at/radius;
 float z=clamp(1.0-dot(d,d),0.,1.);
 return z*z;
}
void fragment(){
 vec2 p=floor(UV*vec2(688.,384.))+.5;
 vec2 local=abs(p-vec2(344.,196.));
	float border=max(local.x-half_width,local.y-150.);
 float walk=(1.-smoothstep(0.,32.,abs(p.x-344.)))*step(341.,p.y);
 float darkness=1.-sunlight;
 float edge=1.-smoothstep(-62.,0.,border);
 float base=(.02+.175*darkness+.22*low)*(1.-.57*cool);
 float ambient=base+.29*(1.-edge);
 float outside=smoothstep(4.,10.,border)*(1.-walk);
 float fringe=1.-smoothstep(0.,120.,max(0.,border));
 if(border>4.){
  ambient=mix(ambient,.18+.52*(1.-fringe),outside);
 }
 vec2 l=vec2(abs(p.x-344.)-sconce_offset,p.y-72.);
 float sconce=lamp(l,vec2(43.,48.))*.38+lamp(l,vec2(15.,17.))*.55;
 float ceiling=lamp(vec2(local.x-140.,p.y-220.),vec2(135.,160.))*.31;
 float central=lamp(p-vec2(344.,211.),vec2(111.,175.));
 float warmth=(sconce+ceiling+central*.22)*(.66+.51*darkness+.16*low);
 float side=(p.x<344.)?182.:510.;
 float dx=p.x-side-(p.y-85.)*.24;
 float pane=step(90.,p.y)*(1.-smoothstep(96.,236.,p.y))*(1.-smoothstep(15.,40.,abs(dx)));
 pane*=.45+.55*smoothstep(1.,3.,abs(mod(dx+10.,20.)-10.));
 vec3 sun=mix(vec3(.37,.59,.92),vec3(1.,.88,.56),sunlight);
 float beam=pane*(.055+.10*sunlight)*(1.-low);
 float alpha=clamp(ambient-warmth*.32,.0,.77);
 float a=alpha+warmth*.27+beam;
 vec3 col=(vec3(.018,.041,.105)*alpha+tint*warmth*.27+sun*beam)/max(a,.001);
 COLOR=vec4(col,clamp(a,0.,.88));
}
