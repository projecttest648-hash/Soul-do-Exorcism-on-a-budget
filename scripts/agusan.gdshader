shader_type canvas_item;
render_mode unshaded;
// UV is the interpolated distance in pixels to either bank.
uniform bool river=false;
uniform bool beach=false;
uniform bool pond=false;
uniform bool bridge=false;
uniform float clock_s=0.;
uniform float dusk=0.;
uniform vec4 lamps=vec4(-500.);
uniform float lamp_y=0.;
varying vec2 pos;
void vertex(){pos=VERTEX;}
float hash(vec2 p){
 vec3 a=fract(p.xyx*vec3(.1031,.103,.0973));
 a+=dot(a,a.yzx+33.33);
 return fract((a.x+a.y)*a.z);
}
float n(vec2 p){
 vec2 i=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void fragment(){
 vec2 p=floor(pos);
 float t=clock_s;
 float d=pond?46.:min(UV.x,UV.y);
 float v=(river?-7.:-3.5)*t;
 float rock=n(p*vec2(.039,.066));
 float swell=n((p+vec2(t*2.2,v))*vec2(.033,.15));
 float ripple=n(vec2(p.x*.105-t*.6,(p.y+swell*3.+v*.6)*.52));
 float fleck=n(vec2(p.x*.21+t,p.y*.95-t*1.7));
 float bank=1.-smoothstep(0.,river?27.:48.,d+9.*(rock-.5));
 vec3 deep=river?vec3(.087,.255,.31):vec3(.048,.23,.36);
 vec3 surf=river?vec3(.24,.52,.47):vec3(.095,.63,.63);
 vec3 c=mix(deep,surf,.16+bank*.74+floor(5.*(.4*rock+.44*swell+.16*ripple))*.044);
 c+=vec3(.019,.04,.048)*floor((swell*.52+ripple*.48-.5)*5.);
 if(beach){
  float band=d+swell*3.5+rock*4.+t*6.5;
  float wash=(1.-smoothstep(0.,21.,d))*step(.42,fleck+swell*.45);
  c=mix(c,vec3(.48,.81,.72),wash*.46);
  float crest=step(fract(band*.056),.077)*step(.41,swell+.21*ripple);
  c=mix(c,vec3(.81,.97,.87),crest*(.58-.52*smoothstep(5.,44.,d)));
 }
 float shine=ripple*.48+swell*.3+fleck*.22;
 c+=step(.65,shine)*vec3(.055,.12,.115);
 c+=step(.768,shine)*vec3(.23,.3,.26);
 float sun=1.-smoothstep(0.,river?24.:61.,abs(p.x-344.+22.*(swell-.5)+p.y*.09));
 c+=step(.641,shine)*sun*vec3(.28,.255,.17)*(1.-dusk);
 if(bridge)c*=.57+.43*smoothstep(0.,40.,(p.y<190.?143.-p.y:p.y-267.)-swell*5.);
 vec4 paths=abs(vec4(p.x+18.*(ripple-.5)+6.*(swell-.5))-lamps);
 float nearest=min(min(paths.x,paths.y),min(paths.z,paths.w));
 float ray=(1.-smoothstep(4.,96.,abs(p.y-lamp_y)))*(1.-smoothstep(2.,14.,nearest));
 c=mix(c,vec3(1.,.81,.38),ray*(.11+.86*dusk)*(.17+.64*step(.52,shine)+.18*step(.64,shine)));
 if(d<2.+swell*1.6)c*=.75;
 if(beach && d<.6+1.8*ripple)c=mix(c,vec3(.79,.94,.83),.78);
 COLOR=vec4(c,1.);
}
