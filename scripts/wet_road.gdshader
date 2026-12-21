shader_type canvas_item;
render_mode unshaded;
uniform sampler2D asphalt: repeat_disable,filter_linear;
uniform float t;
uniform float wet;
uniform float daylight;
uniform vec4 cars[11];
uniform int car_count;
uniform vec4 lights[14];
uniform int count;
float hash(vec2 p){
 vec3 v=fract(p.xyx*vec3(.137,.175,.147));
 v+=dot(v,v.yxz+19.19);
 return fract((v.x+v.z)*v.y);
}
float noise(vec2 v){
 vec2 p=floor(v),u=fract(v);
 u=u*u*(3.0-2.0*u);
 return mix(mix(hash(p),hash(p+vec2(1,0)),u.x),mix(hash(p+vec2(0,1)),hash(p+vec2(1)),u.x),u.y);
}
float ripples(vec2 p,float speed){
 vec2 cells=vec2(23,10);
 vec2 k=floor(p/cells);
 float age=fract(t*speed+hash(k));
 vec2 d=fract(p/cells)-vec2(.32+.36*hash(k+2.0),.28+.44*hash(k+6.0));
 float dist=length(d);
 return (1.0-smoothstep(.02,.085,abs(dist-.32*age)))*(1.0-age)*step(.54,hash(k+1.0));
}
void fragment(){
 vec2 p=floor(UV*vec2(688.,110.))+vec2(.5,146.5);
 float axis=texture(asphalt,vec2(UV.x,.5)).r*384.0;
 float dy=p.y-axis;
 float flood=smoothstep(1.98,3.0,wet);
 float drift=t*.62;
 float n=noise(p*vec2(.054,.15)+vec2(-drift,.0));
 float eddy=noise(p*vec2(.109,.56)-vec2(drift*1.7,drift*.3));
 float bank=20.0+7.0*flood+(n-.5)*4.0+eddy;
 float inside=1.0-smoothstep(bank-.8,bank+1.5,abs(dy));
 float puddle=noise(p*vec2(.025,.084)+vec2(drift*.03,.0));
 float water=mix(.26*wet*smoothstep(.30,.82,puddle+.18*eddy+.14*abs(dy)/23.0),.70+.16*n,flood);
 float ripple=ripples(p,1.12)+ripples(p+vec2(13,7),1.53);
 float distortion=(n-.5)*7.0+(eddy-.5)*9.0;
 vec3 pool=mix(vec3(.105,.215,.25),vec3(.27,.42,.47),puddle*.83+.17*eddy);
 pool+=vec3(.17,.23,.24)*(ripple+smoothstep(.77,.96,eddy)*.58);
 pool+=vec3(.10,.19,.21)*smoothstep(bank-2.6,bank-.5,abs(dy))*(.25+n*.64);
 for(int i=0;i<14;i++){
  if(i>=count)break;
  vec2 d=vec2(p.x+distortion-lights[i].x,dy+lights[i].y);
  float beam=1./(1.+d.x*d.x*.022+d.y*d.y*.0036);
  pool+=vec3(1.0,.69,.27)*beam*(1.0-daylight)*(.47+.61*eddy);
 }
 for(int j=0;j<11;j++){
  if(j>=car_count)break;
  vec4 car=cars[j];
  vec2 d=p-car.xy;
  if(abs(d.x)<car.z*1.4&&abs(d.y)<24.){
   float side=(abs(d.x)-car.z*.74);
   float wake=abs(d.y+1.5*sin((d.x+t*18.0)*.37))+.22*abs(side);
   pool+=vec3(.38,.49,.49)*(1.0-smoothstep(1.,6.,wake))*car.w;
   float edge=abs(d.x+distortion);
   pool*=1.0-.37*(1.0-smoothstep(car.z*.5,car.z,edge))*(1.0-smoothstep(4.,23.,abs(d.y)));
   pool+=vec3(.78,.54,.23)*(1.0-daylight)*max(0.,1.-abs(side+distortion)*.15)*smoothstep(0.,9.,d.y)*smoothstep(0.,21.,24.-d.y)*eddy;
  }
 }
 COLOR=vec4(pool,inside*water);
}
