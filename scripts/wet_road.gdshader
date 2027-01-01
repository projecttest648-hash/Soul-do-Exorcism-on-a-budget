shader_type canvas_item;
render_mode unshaded;
uniform sampler2D asphalt: repeat_disable,filter_linear;
uniform float t;
uniform float wet;
uniform float curb;
uniform sampler2D mirrored : hint_screen_texture,repeat_disable,filter_nearest;
uniform float daylight;
uniform vec4 cars[11];
uniform vec4 vehicle_info[11];
uniform sampler2D fleet: source_color,repeat_disable,filter_nearest;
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
 if(abs(dy)>curb+5.+6.*flood){discard;}
 float drift=t*.62;
 float n=noise(p*vec2(.054,.15)+vec2(-drift,.0));
 float eddy=noise(p*vec2(.109,.56)-vec2(drift*1.7,drift*.3));
 float bank=curb+1.0+6.0*flood+(n-.5)*4.0+eddy;
 float inside=1.0-smoothstep(bank-.8,bank+1.5,abs(dy));
 float puddle=noise(p*vec2(.025,.084)+vec2(drift*.03,.0));
 float water=mix(.26*wet*smoothstep(.30,.82,puddle+.18*eddy+.14*abs(dy)/23.0),.70+.16*n,flood);
 // Both gutters receive water first. When full, their flow reverses.
 float to_edge=curb-abs(dy);
 float grate_x=(p.x<160.?87.:(p.x<344.?233.:(p.x<528.?455.:601.)));
 vec2 inlet=vec2((p.x-grate_x)*.51,to_edge);
 float radius=length(inlet);
 float run=mix(1.,-1.,smoothstep(.28,.87,flood));
 float streak=noise(vec2((radius+t*run*9.)*.23,inlet.y*.36+inlet.x*.16));
 float ring=fract(radius*.148 + run*1.21*t + .32*eddy+.36*streak);
 float current=(1.-smoothstep(3.,14.+11.*flood,radius))*smoothstep(.1,1.3,wet);
 float swirl=(1.-smoothstep(.035,.19,abs(ring-.57)))*current*smoothstep(.22,.64,streak);
 float stream=(1.-smoothstep(0.,5.,abs(to_edge-1.)))*smoothstep(.1,1.8,wet);
 water=max(water,.63*stream+.36*current);
 float ripple=ripples(p,1.12)+ripples(p+vec2(13,7),1.53);
 float distortion=(n-.5)*7.0+(eddy-.5)*9.0;
 vec2 above=SCREEN_UV+vec2(distortion*.76,-2.*(dy+curb)-10.+(eddy-.5)*5.)*SCREEN_PIXEL_SIZE*2.;
 vec3 reflection=textureLod(mirrored,above,0.).rgb;
 vec3 pool=mix(vec3(.085,.155,.207),vec3(.25,.39,.42),puddle*.66+.34*eddy);
 pool=mix(pool,reflection*vec3(.77,.94,1.),.14+.27*flood);
 pool+=vec3(.42,.64,.68)*swirl*(.37+.38*flood);
 pool+=vec3(.16,.26,.28)*stream*noise(vec2((p.x+sign(inlet.x)*t*25.*run)*.14,p.y*1.7));
 float foam=(1.-smoothstep(0.,2.,abs(radius-4.-n*3.-streak*5.)))*flood*smoothstep(.36,.74,streak);
 pool+=vec3(.3,.48,.48)*foam*eddy;
 pool+=vec3(.17,.23,.24)*(ripple+smoothstep(.77,.96,eddy)*.58);
 pool+=vec3(.10,.19,.21)*smoothstep(bank-2.6,bank-.5,abs(dy))*(.25+n*.64);
 for(int i=0;i<14;i++){
  if(i>=count || daylight>=1.0)break;
  vec2 d=vec2(p.x+distortion-lights[i].x,dy+lights[i].y);
  float beam=1./(1.+d.x*d.x*.022+d.y*d.y*.0036);
  pool+=vec3(1.0,.69,.27)*beam*(1.0-daylight)*(.47+.61*eddy);
 }
 float sheen=0.;
 for(int j=0;j<11;j++){
  if(j>=car_count)break;
  vec4 car=cars[j];
  vec2 d=p-car.xy;
  float along=d.x*vehicle_info[j].x;
  if(along<car.z+16. && along> -car.z-62. && abs(d.y)<29. && car.w>.01){
   float aft=car.z*.68-along;
   float aft2=-car.z*.65-along;
   float trail=1.-smoothstep(0.,48.,max(0.,aft2));
   float front=abs(length(vec2((aft+2.)*.9,d.y*1.5))-8.-eddy*2.);
   float wake_line=abs(abs(d.y)-3.-.265*max(0.,aft)-1.75*n);
   float rear=abs(abs(d.y)-1.-.31*max(0.,aft2)-eddy);
   float crest=(1.-smoothstep(.35,2.9,wake_line))*step(-3.,aft);
   crest+=(1.-smoothstep(.45,2.7,rear))*step(0.,aft2);
   crest+=1.-smoothstep(.2,2.9,front);
   float waves=cos(length(vec2(aft2*.64,d.y))*1.03-6.*t+1.6*n);
   pool+=vec3(.50,.68,.67)*car.w*trail*(.22+.78*flood)*(crest*(.18+.62*eddy)+.1*waves);
  }
  if(abs(d.x)<car.z*1.4&&abs(d.y)<24.){
   float side=(abs(d.x)-car.z*.74);
   float wake=abs(d.y+1.5*sin((d.x+t*18.0)*.37))+.22*abs(side);
   pool+=vec3(.38,.49,.49)*(1.0-smoothstep(1.,6.,wake))*car.w;
   float edge=abs(d.x+distortion);
   pool*=1.0-.37*(1.0-smoothstep(car.z*.5,car.z,edge))*(1.0-smoothstep(4.,23.,abs(d.y)));
   vec4 info=vehicle_info[j];
   float lateral=(d.x+distortion*.52)*info.x/car.z;
   float depth=d.y+eddy*2.;
   float broken=.32+.68*eddy;
   float fade=smoothstep(0.,3.,depth)*(1.-smoothstep(6.,23.,depth))*broken;
   if(depth>0. && abs(lateral)<1. && depth<23.){
    float model=info.w;
    float span=model==0.?184.:(model==1.?120.:(model==2.?252.:(model==3.||model==4.?96.:(model==5.||model==8.?150.:194.))));
    vec2 uv=vec2(144.+span*.5*lateral,125.-depth*3.+model*144.);
    vec4 body=texture(fleet,uv/vec2(2304.,1296.));
    pool=mix(pool,body.rgb*.72,fade*body.a*.88);
    sheen=max(sheen,fade*body.a*.42);
   }
   float front=(lateral-.85)*car.z;
   float back=(lateral+.86)*car.z;
   float beam=1./(1.+front*front*.12+depth*depth*.007);
   float stop=1./(1.+back*back*.19+depth*depth*.012);
   float glow=(1.-daylight)*beam;
   float tail=stop*max(.36*(1.-daylight),info.z);
   pool+=(vec3(1.,.81,.45)*glow*2.2+vec3(1.,.08,.02)*tail*1.6)*broken;
   sheen=max(sheen,(glow+tail)*broken);
  }
 }
 COLOR=vec4(pool,inside*max(water,sheen*smoothstep(.0,.85,wet)));
}
