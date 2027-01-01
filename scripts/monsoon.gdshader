shader_type canvas_item;
render_mode unshaded;
uniform float t;
uniform float cloud;
uniform float sunbreak;
uniform float mist;
uniform float flash;
uniform bool outdoors;
uniform vec2 player;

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
void fragment(){
 vec2 p=floor(UV*vec2(688,384))+.5;
 float opacity=0.0;
 if(mist>.001){
  vec2 flow=p*vec2(.009,.032)+vec2(-t*.078,t*.021);
  float veil=noise(flow)*.55+noise(flow*1.83+vec2(t*.19,.3))*.31+noise(flow*3.07-vec2(t*.1,.7))*.14;
  float band=1.0-smoothstep(35.0,210.0,abs(p.y-223.0+sin(p.x*.017+t*.23)*29.0));
  float haze=(.035+.295*smoothstep(.23,.86,veil)*band)*mist;
  opacity=haze*mix(.4,1.,smoothstep(5.,70.,length(p-player)));
 }
 float flare=outdoors?flash*(1.0-.55*UV.y):0.0;
 vec3 color=mix(vec3(.56,.715,.705),vec3(.78,.89,1.),min(1.,flare*8.));
 float alpha=opacity+flare;
 if(outdoors && cloud>.001){
  vec2 uv=(p+vec2(34.*t,12.*t))*vec2(.0051,.009);
  float mass=noise(uv)*.61+noise(uv*1.96)*.26+noise(uv*4.02)*.13;
  float edge=smoothstep(-.15,.38,cloud*1.62+mass*.41-.23-UV.x*.83-UV.y*.18);
  float shadow=edge*cloud*(.25+.34*mass);
  vec3 tint=vec3(.033,.095,.209);
  vec3 rgb=mix(tint*shadow,color,alpha);
  alpha=shadow+(1.-shadow)*alpha;
  float shaft=UV.x+.44*UV.y-.033*t;
  float light=sunbreak*(.045+.11*smoothstep(.46,.84,noise(vec2(shaft*6.,1.6))))*(1.-.4*UV.y);
  rgb=mix(rgb,vec3(1.,.81,.46),light);
  alpha+=light*(1.-alpha);
  color=rgb/max(.00001,alpha);
 }
 COLOR=vec4(color,alpha);
}
