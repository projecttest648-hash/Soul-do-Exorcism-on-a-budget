shader_type canvas_item;
render_mode unshaded;

// Positions use the game's logical frame. The cover bleeds past the viewport.
const vec2 COVER = vec2(1404.,792.);
const vec2 BLEED = vec2(14.,12.);
uniform float tick = 0.;
uniform float mist_phase = 0.;
uniform vec3 lamps = vec3(1.);
uniform vec4 lady;
uniform vec4 roof;
uniform vec4 sky;
uniform vec4 green;
uniform vec4 alley;

float noise1(float n) {
 return fract(52.982 * fract(n * .06711056 + floor(n*.147)*.00583715));
}
float halo(vec2 p, vec2 center, vec2 size) {
 return 1. - smoothstep(.29,1.,length((p-center)/size));
}
float area(vec2 p, vec2 c, vec2 r, float edge) {
 vec2 d=abs(p-c)-r;
 return 1.-smoothstep(-edge,edge,max(d.x,d.y));
}
float shape(vec2 p,int kind) {
 if (kind==0) {
  // Hair, raised hand and the train of the dress overlap different parts of the shop.
  float a=halo(p,vec2(433.,498.),vec2(65.,78.));
  float b=halo(p,vec2(420.,570.),vec2(87.,122.));
  float c=halo(p,vec2(401.,630.),vec2(95.,85.));
  float outline=max(max(a,b),c);
  return smoothstep(.015,.44,outline)*(1.-smoothstep(680.,701.,p.y))*(1.-smoothstep(462.,493.,p.x));
 }
 if (kind==1) {
  float a=halo(p,vec2(186.,164.),vec2(73.,63.));
  float b=halo(p,vec2(157.,198.),vec2(34.,57.));
  return smoothstep(.015,.46,max(a,b));
 }
 if (kind==2) {
  float a=halo(p,vec2(984.,150.),vec2(69.,75.));
  float b=halo(p,vec2(1029.,186.),vec2(35.,91.));
  return smoothstep(.015,.41,max(a,b))*smoothstep(94.,111.,p.y);
 }
 if (kind==3) {
  return smoothstep(.01,.5,halo(p,vec2(932.,420.),vec2(47.,53.)))*smoothstep(377.,389.,p.y);
 }
 return smoothstep(.01,.45,halo(p,vec2(1252.,447.),vec2(48.,50.)))*(1.-smoothstep(465.,484.,p.y));
}

// Pixel-aligned scenery hidden by the figure on the painted cover.
vec3 doorway(vec2 p) {
 vec2 q=floor(p/3.)*3.;
 float x=q.x;
 float y=q.y;
 vec3 ink=vec3(.006,.027,.069);
 vec3 wall=vec3(.027,.104,.146);
 vec3 col=wall;
 if(x<357.) {
  col=vec3(.048,.174,.208);
  if(y<561.) col=vec3(.096,.106,.135);
  if(y>=561. && y<597.) col=y<567.?vec3(.137,.198,.203):ink;
  if(y>=597. && y<603.) col=wall;
  if(x>=351. && y>=594.) col=ink;
 } else if(x<456.) {
  // Steel security gate and wooden panels behind the White Lady.
  col=ink;
  if(x>=366. && x<447. && y<564.) {
   vec2 cell=mod(q-vec2(366.,411.),vec2(12.,15.));
   if(cell.x>0. && cell.y>0.) {
    col=vec3(.032,.085,.121)+vec3(.014,.025,.028)*noise1(floor(x/12.)+floor(y/15.)*31.);
    if(cell.x==3.) col+=vec3(.008,.023,.024);
   }
  }
  if(y>=564. && y<681. && x>=366. && x<447.) {
   col=wall*.8;
   if(y>=573. && y<675. && x>=372. && x<441.) {
    col=ink*.93;
    if(y>=579. && y<672. && x>=378. && x<438.) col=vec3(.026,.077,.106);
    if(y>=579. && y<591. && x>=378. && x<438.) col*=.73;
   }
   if(y==564. || x==366.) col=vec3(.047,.151,.168);
  }
  if(x==360. || x==450.) col=vec3(.052,.165,.18);
  if(x==357. || x==447.) col=vec3(.022,.075,.113);
  if(y>=684.) col=ink;
 } else {
  col=y<535.?ink:vec3(.026,.133,.162);
  if(x<468.) col=vec3(.009,.051,.088);
  if(x==471.) col=vec3(.043,.18,.201);
 }
 return col*(.93+.075*noise1(q.x+q.y*67.));
}

vec3 empty_scene(vec2 p, int kind, vec3 original) {
 if(kind==0) return doorway(p);
 if(kind==1) {
  vec2 q=floor(p/3.)*3.;
  float edge=q.y-183.-floor((q.x-138.)*.105)*3.;
  vec3 night=mix(vec3(.001,.077,.134),vec3(.002,.105,.161),smoothstep(105.,187.,p.y));
  // Continue the roofline on the far side of the alley.
  if(q.x>190. && q.y>204.-floor((q.x-190.)*.088)*3.) night=vec3(.006,.039,.107);
  if(q.x<138.) return original*vec3(.98,.91,.93);
  if(edge<-3.) return night;
  if(edge<0.) return vec3(.025,.132,.148);
  if(edge<4.) return vec3(.01,.054,.073);
  return mod(q.x-floor(q.y*.05)*3.,27.)==0.?vec3(.046,.144,.14):vec3(.06,.224,.219);
 }
 if(kind==2) {
  vec3 air=mix(vec3(.002,.079,.135),vec3(.003,.132,.177),smoothstep(108.,233.,p.y));
  return air+vec3(.015,.136,.074)*halo(p,vec2(989.,213.),vec2(51.,63.));
 }
 if(kind==3) return vec3(.001,.043,.111)+vec3(.0,.036,.032)*(1.-smoothstep(888.,936.,p.x));
 // Retain the overhead cables where they cross the far wisp.
 float wire=smoothstep(.070,.178,original.g);
 float edge=1.-smoothstep(1230.,1284.,p.x);
 vec3 sky_color=vec3(.012,.25,.25)+edge*vec3(.12,.112,.088);
 return mix(vec3(.002,.056,.091),sky_color,wire);
}

float protect(vec2 p, int kind, vec3 col) {
 if(kind==2) {
  // The green O and its rim are in front of the turquoise spirit.
  float logo=1.-smoothstep(.73,.99,length((p-vec2(966.,242.))/vec2(49.,72.)));
  float wire=1.-smoothstep(.044,.085,col.g);
  return max(wire,max(logo,smoothstep(.071,.20,col.g-col.b)*smoothstep(166.,175.,p.y)));
 }
 if(kind==0) return max(1.-smoothstep(439.,456.,p.y),1.-smoothstep(333.,347.,p.x));
 return 0.;
}

vec3 lighting(float average,vec2 p,vec3 art) {
 // Lower the bulb, pool of light and lit surfaces together.
 if(lamps.x<1. && p.x<366. && p.y>186.) {
  float amber=smoothstep(.012,.19,art.r-art.b);
  float pool=halo(p,vec2(169.,394.),vec2(205.,194.));
  pool=max(pool,.7*halo(p,vec2(171.,482.),vec2(246.,163.)));
  float bulb=area(p,vec2(167.,377.),vec2(11.,15.),4.);
  float strength=max(pool*(.72+.28*amber),bulb);
  vec3 dark=art*vec3(.139,.215,.34);
  dark=mix(dark,vec3(.044,.073,.094),bulb*.84);
  art=mix(art,dark,strength*(1.-lamps.x));
 }
 if(lamps.y<1. && p.x>1035.) {
  float dy=max(0.,p.y-185.);
  float beam=(1.-smoothstep(23.+dy*.36,63.+dy*.38,abs(p.x-1172.+dy*.041)));
  beam*=smoothstep(164.,206.,p.y)*(1.-smoothstep(417.,507.,p.y));
  float bulb=area(p,vec2(1172.,193.),vec2(22.,6.),5.);
  float pool=halo(p,vec2(1170.,204.),vec2(118.,102.));
  float amount=clamp(max(max(pool,beam),bulb),0.,1.);
  vec3 air=mix(vec3(.001,.114,.157),vec3(.012,.243,.251),smoothstep(195.,423.,p.y));
  // Remove the warm cone without leaving a dark cone in the unlit sky.
  vec3 night=min(art,air);
  // Keep the silhouette of the wires and street pole across the lamp cone.
  float wire=clamp((average-art.g)*11.,0.,.95);
  float detail=smoothstep(.213,.34,art.g);
  night=mix(night,vec3(.001,.032,.078),wire*detail);
  if(p.y>411.) night*=mix(.64,1.,smoothstep(.141,.36,art.g));
  if(p.x>1225. && p.y>398.) night=mix(night,art,smoothstep(.10,.25,art.b-art.g));
  night=mix(night,vec3(.04,.077,.096),bulb*.9);
  float ground=.68*halo(p,vec2(1216.,743.),vec2(180.,94.));
  float dim=amount*(1.-smoothstep(452.,473.,p.y));
  art=mix(art,night,dim*(1.-lamps.y));
  art*=1.-ground*(1.-lamps.y);
 }
 if(lamps.z<1. && p.y>529.) {
  vec2 pair=vec2(abs(p.x-919.)-49.,p.y-604.);
  float bulb=area(pair,vec2(0.),vec2(13.,11.),2.);
  float power=max(bulb,halo(pair,vec2(0.),vec2(42.,37.))*.69);
  art=mix(art,art*vec3(.117,.166,.241),power*(1.-lamps.z));
 }
 return art;
}
// Coherent turbulence breaks up the moving silhouettes without distorting the street.
float hash21(vec2 cell) {
 vec3 h=fract(vec3(cell.xyx)*vec3(.1031,.1030,.0973));
 h+=dot(h,h.yzx+33.33);
 return fract((h.x+h.y)*h.z);
}
float vapor(vec2 st) {
 vec2 cell=floor(st);
 vec2 f=fract(st);
 f=f*f*(3.-2.*f);
 return mix(mix(hash21(cell),hash21(cell+vec2(1,0)),f.x),
            mix(hash21(cell+vec2(0,1)),hash21(cell+vec2(1,1)),f.x),f.y);
}
float billow(vec2 st) {
 mat2 turn=mat2(vec2(1.65,1.21),vec2(-1.21,1.65));
 float n=.55*vapor(st);
 st=turn*st+4.7;
 n+=.27*vapor(st);
 st=turn*st+12.1;
 return n+.13*vapor(st)+.05*vapor(turn*st);
}

vec3 dissipate(vec2 p, vec3 art, vec3 vacant, float cut, int kind, vec2 cue, vec2 screen) {
 float u=cue.x;
 if(u>=1.) return vacant;

 vec2 center=vec2(416.,566.);
 vec2 radius=vec2(53.,108.);
 vec3 tint=vec3(.52,1.,.84);
 float wind=-.47;
 if(kind==1) {
  center=vec2(179.,178.); radius=vec2(32.,43.); tint=vec3(.29,.96,.61); wind=.53;
 } else if(kind==2) {
  center=vec2(991.,159.); radius=vec2(35.,50.); tint=vec3(.31,.86,1.); wind=.54;
 } else if(kind==3) {
  center=vec2(930.,422.); radius=vec2(21.,30.); tint=vec3(.32,1.,.72);
 } else if(kind==4) {
  center=vec2(1250.,448.); radius=vec2(17.,25.); tint=vec3(.37,.76,1.);
 }
 // Biased towards the hem. The face is the last part of the figure to fade.
 vec2 pixel=2.*floor(p*.5)+1.;
 vec2 local=(pixel-center)/radius;
 float life=cue.y;
 vec2 field=local*vec2(1.2,1.75)+float(kind)*7.31;
 // The second breath follows a different path without ever jumping at a cue.
 field+=vec2(.004,.002)*tick;
 vec2 rising=field+vec2(-wind*life,life*2.45);
 vec2 eddy=vec2(billow(rising*.84+vec2(0.,life*.39)),
                billow(rising*.97+vec2(4.1,-life*.27)))-.5;
 vec2 flow=rising+vec2(1.46,1.06)*eddy;
 float cloud=billow(flow*1.81+vec2(life*.28,.0));
 float filament=billow(flow*3.5+cloud*1.53);
 float turbulence=cloud*.66+filament*.34;

 float y=clamp(.5-local.y*.45,.0,1.);
 float threshold=.10+.43*y+.54*(turbulence-.5)+.14*(1.-min(1.,abs(local.x)));
 float gone=smoothstep(threshold-.16,threshold+.16,u);
 gone*=smoothstep(0.,.14,u);
 gone=mix(gone,1.,smoothstep(.62,.79,u));
 vec3 result=mix(art,vacant,gone);

 // Several rising lobes take different paths. Their outer edges curl and
 // thin into threads before the last trace of light fades out.
 float drift=cue.y<1.?u:(cue.y-1.);
 vec2 air=local+vec2(-wind*drift,drift*.88);
 air+=eddy*vec2(.94,.55);
 float spread=.59+u*.92;
 float lower=halo(air,vec2(-.31,.48),vec2(spread,.92));
 float upper=halo(air,vec2(.19,-.38),vec2(spread*.94,1.03));
 float trail=halo(air,vec2(wind*.6,-.91),vec2(.7*spread,1.04));
 float envelope=max(lower,max(upper,trail*.78));
 float break_up=smoothstep(.45,1.,u);
 float density=smoothstep(.28+.245*break_up,.73+.16*break_up,turbulence+.1*envelope);
 float ribbon=1.-smoothstep(.015,.136,abs(cloud-.54-break_up*.13));
 float haze=envelope*(density*.58+ribbon*density*.34+.09*filament);
 float intensity=smoothstep(.01,.46,u)*(1.-smoothstep(.58,1.,u));
 float fresh=gone*(1.-gone)*4.*cut;
 float material=smoothstep(.09,.81,max(art.g,art.b)-vacant.b*.4);
 float release=smoothstep(.09,.40,u+.12*local.y);
 haze=haze*intensity*release+fresh*material*.28;
 haze*=smoothstep(0.,26.,screen.y);
 vec3 glow=mix(tint*.65,tint,filament);
 result+=glow*haze*(vec3(1.)-result*.74);
 return result;
}

// Lift only the coloured apparition from the cover. Subtracting the
// stationary backdrop keeps the bars, cables and windows in their places.
vec2 anchor(int kind) {
 if(kind==0) return vec2(416.,566.);
 if(kind==1) return vec2(179.,178.);
 if(kind==2) return vec2(991.,159.);
 if(kind==3) return vec2(930.,422.);
 return vec2(1250.,448.);
}

vec3 plate(vec2 p,vec3 src,int kind) {
 float mask=shape(p,kind)*(1.-protect(p,kind,src));
 return mix(src,empty_scene(p,kind,src),mask);
}

vec3 materialize(vec2 pos,vec3 src,int kind,vec4 flight,vec3 back,vec2 screen) {
 float age=flight.w;
 float u=1.-abs(1.-age);
 if(u>=1.) return back;
 float chroma=max(src.g,src.b)-src.r;
 float lit=max(src.g,src.b);
 float key=smoothstep(.16,.48,lit)*smoothstep(.054,.145,chroma);
 float cut=shape(pos,kind)*(1.-protect(pos,kind,src));
 if(kind==0) {
  // The face, eyes and white dress have very little colour of their own.
  float skin=halo(pos,vec2(438.,492.),vec2(21.,23.));
  float hair=halo(pos,vec2(437.,488.),vec2(28.,34.));
  key*=smoothstep(.20,.43,lit);
  key=max(key,max(hair*.85,skin));
  key=max(key,smoothstep(.36,.7,src.g));
 } else if(kind==2) {
  key*=smoothstep(-.04,.08,src.b-src.g+.064);
  key*=smoothstep(92.,114.,pos.y);
  // End the tail before the bright painted outline of the letter O.
  float taper=smoothstep(943.,954.,pos.x);
  float hem=167.+max(0.,pos.x-979.)*.93;
  taper*=max(smoothstep(1004.,1014.,pos.x),1.-smoothstep(hem,hem+6.,pos.y));
  cut*=taper*(1.-smoothstep(1042.,1050.,pos.x));
 } else if(kind==4) {
  key*=smoothstep(.046,.16,src.b-src.g);
 }
 float density=cut*key;
 vec3 ink=mix(back,src,density);
 // Light in the translucent edges adds to, instead of darkening, the scenery.
 float glow=max(0.,lit-.21)*cut*(1.-key);
 if(kind==2) glow*=smoothstep(.015,.13,src.b-src.g);
 ink+=vec3(.12,.59,.51)*glow;
 if(u<.0001) return ink;
 return dissipate(pos,ink,back,cut,kind,vec2(u,age),screen);
}

// Tile only along the wind. An integer number of cells travels past in
// one title loop, so even the fine curls are continuous at the cut.
float drift_noise(vec2 st, float period) {
 vec2 cell=floor(st);
 vec2 f=fract(st);
 f=f*f*(3.-2.*f);
 vec2 a=vec2(mod(cell.x,period),cell.y);
 vec2 b=vec2(mod(cell.x+1.,period),cell.y);
 vec2 up=vec2(0.,1.);
 return mix(mix(hash21(a),hash21(b),f.x),
            mix(hash21(a+up),hash21(b+up),f.x),f.y);
}

// Two depths of damp night air. The far bank curls out of the alley;
// faster, denser mist spills over the curb and around the wheels.
vec3 street_mist(vec2 p,vec3 scene) {
 if(p.y<276. || (p.y<401. && p.x<1024.)) return scene;
 vec2 q=floor(p*.5)*2.+1.;
 float x=q.x;
 float y=q.y;
 float beam=halo(q,vec2(1173.,401.),vec2(144.,125.));
 float gate=halo(q,vec2(648.,588.),vec2(340.,154.));
 float side=halo(q,vec2(1291.,583.),vec2(108.,155.));
 float far_mask=max(max(gate,side),beam);
 if(y<510. && far_mask==0.) return scene;

 // Wind shear folds the smaller ripples over the edges of each bank.
 vec2 air=vec2(x/160.-4.*mist_phase,y/82.);
 float swell=drift_noise(air+vec2(3.4,17.2),4.)-.5;
 vec2 ground=vec2(x/112.-9.*mist_phase,y/52.);
 float roll=drift_noise(ground+vec2(.58*swell,1.13*swell),9.)-.5;
 vec2 bend=vec2(1.22*roll-.83*swell,1.29*swell+.94*roll);
 vec2 curl=ground*2.+bend+vec2(6.3,13.7);
 float eddy=drift_noise(curl,18.)-.5;
 vec2 thread=ground*4.+2.*bend+vec2(1.96,-1.72)*eddy;
 float fine=drift_noise(thread,36.)-.5;
 float fiber=drift_noise(thread*2.+vec2(.4,1.2)*fine,72.)-.5;

 float billows=.51+roll*.52+eddy*.26+fine*.15+fiber*.07;
 float height=y+74.*swell+48.*roll+25.*eddy+12.*fine+5.*fiber;
 float edge=1.-smoothstep(0.,88.,abs(height-678.));
 float low=1.-smoothstep(0.,47.,abs(height-715.));
 float curl_top=1.-smoothstep(2.,31.,abs(height-631.));
 float density=smoothstep(.23,.72,billows+.13*swell);
 float floor_mask=smoothstep(510.,650.,y);
 float close=(.53*edge+.76*low+.34*curl_top)*density*floor_mask;
 float plume=billows+.23*eddy+.12*fine;
 float vein=1.-smoothstep(.005,.11,abs(plume-.54));
 float wisp=1.-smoothstep(.5,12.,abs(height-650.-26.*eddy));
 close=close*(.75+.25*vein)+.26*wisp*(.24+.76*density)*floor_mask;
 // The far layer moves more slowly, with filaments lit by the streetlamp.
 float veil=drift_noise(air*vec2(2.,3.7)+vec2(roll,1.6*swell+.38*eddy),8.);
 float distant=far_mask*smoothstep(.27,.8,.51*veil+.25*(swell+.5)+.24*plume);
 distant*=.75+.25*vein;
 vec3 fog=vec3(.37,.69,.75);
 fog+=lamps.x*vec3(.31,.10,.0)*halo(q,vec2(167.,570.),vec2(227.,164.));
 fog+=lamps.y*vec3(.35,.18,.065)*beam;
 float headlights=halo(q,vec2(829.,638.),vec2(212.,78.));
 fog+=lamps.z*vec3(.43,.21,.11)*headlights;
 float spirit=halo(q,lady.xy+vec2(0.,83.),vec2(162.,124.));
 fog+=vec3(.07,.29,.13)*spirit*smoothstep(.15,.86,abs(lady.w-1.));
 float amount=.48*close+.23*distant;
 return mix(scene,fog,amount);
}

uniform sampler2D lettering : source_color, filter_linear, repeat_disable;
uniform float smoke_gain=1.;

// Scene lighting behind the title. The pole continues into the shop below.
vec3 night_sky(vec2 p, vec3 behind) {
 float cover=max(area(p,vec2(701.,231.),vec2(335.,110.),27.),
                 area(p,vec2(677.,345.),vec2(360.,55.),28.));
 float old_tail=halo(p,vec2(414.,371.),vec2(119.,74.));
 cover=max(cover,smoothstep(.001,.52,old_tail));
 if(cover<=0.) return behind;
 vec2 q=floor(p/3.)*3.;
 vec3 ink=vec3(.003,.029,.070);
 vec3 night=mix(vec3(.0,.053,.099),vec3(.0,.140,.169),smoothstep(100.,385.,q.y));
 night*=.78+.12*vapor(q/63.);
 if(q.y>min(157.+abs(q.x-376.)*.37,298.-(q.x-778.)*.16)) night=ink;
 if(q.x>=585. && q.x<=612.) {
  night=vec3(.012,.060,.089);
  if(q.x==591. || q.x==597.) night=vec3(.017,.10,.123);
  if(q.x==585. || q.x==612.) night=ink;
 }
 if(q.y>=285.) night*=.72;
 if(q.y>366. && q.x<491.) {
  float roof_edge=q.y-381.-floor((q.x-312.)*.07)*3.;
  night=vec3(.004,.021,.052);
  if(roof_edge>=-15. && roof_edge<-9.) night=vec3(.04,.106,.139);
  if(roof_edge>=-6. && roof_edge<=0.) night=vec3(.067,.145,.158);
  if(roof_edge>=6. && q.x>=363. && q.x<453.) {
   if(mod(q.x,12.)!=0. && mod(q.y-411.,15.)!=0.) night=vec3(.032,.091,.124);
  }
  if(q.x>=456. && q.x<468.) night=vec3(.015,.062,.090);
 }
 float shadow=halo(q,vec2(711.,342.),vec2(448.,77.));
 return mix(behind,mix(night,vec3(.003,.032,.060),.89*shadow),cover);
}

// Thin curls carried up from the paint, fading to transparent at both ends.
// Each has its own origin, lift and lifetime. No movement of the letterforms.
float plume(vec2 p,vec2 base,float phase,float spread,float lean) {
 vec2 rel=vec2(p.x-base.x,base.y-p.y);
 float h=rel.y/spread;
 if(h<-.15 || h>1. || abs(rel.x)>spread*.9) return 0.;
 float cycle=phase*6.2831853;
 float radius=4.8+17.*h;
 float x=rel.x-lean*h-8.*sin(5.*h-cycle)*h;
 vec2 rising=vec2(x/27.,h*2.05-1.38*phase);
 float swirl=billow(rising+vec2(.51,4.62));
 float strand=billow(rising*1.39+swirl*1.63+vec2(4.4,1.2));
 float d=abs(x+radius*((swirl-.5)*2.66+(strand-.5)*1.4));
 float veil=1.-smoothstep(.04,1.37,d/radius);
 float core=1.-smoothstep(.03,.42,d/radius);
 float lift=smoothstep(-.14,.07,h)*(1.-smoothstep(.23,1.,h));
 float opacity=smoothstep(0.,.23,phase)*(1.-smoothstep(.6,1.,phase));
 return (veil*.65+core*.35)*lift*opacity*smoothstep(.12,.66,strand);
}

vec3 sign_light(vec2 p,vec3 col) {
 if(p.x<251. || p.x>1124. || p.y>438.) return col;
 float seconds=mist_phase*24.;
 vec2 origin=vec2(324.,116.);
 vec2 size=vec2(728.,244.);
 vec2 pix=floor(p*.5)*2.+1.;
 vec2 st=(pix-origin)/size;
 vec3 gold=vec3(1.,.69,.31);
 vec3 jade=vec3(.40,1.,.85);
 float moon=(.5+.5*sin(seconds*1.570796-1.));
 float glimmer=.037+.033*moon;
 col+=halo(p,vec2(551.,225.),vec2(330.,166.))*gold*(.027+.007*lamps.x);
 col+=halo(p,vec2(927.,225.),vec2(219.,160.))*jade*glimmer;
 // A warm pinprick in the S, and two quiet wisps of cold air at the O and D.
 float a=fract(seconds/6.+.16);
 float b=fract(seconds/8.+.42);
 float c=fract(seconds/4.8+.72);
 float d=fract(seconds/8.+.85);
 float jade_haze=plume(pix,vec2(994.,156.),b,86.,-29.)
               +.81*plume(pix,vec2(858.,151.),d,70.,-22.);
 float ochre_haze=plume(pix,vec2(448.,136.),a,89.,-24.)+.65*plume(pix,vec2(690.,149.),c,60.,-27.);
 // A breath trails the unravelling lower terminal of the S.
 float feather=fract(seconds/6.+.31);
 jade_haze+=.69*plume(pix,vec2(455.,340.),feather,52.,-15.);
 vec3 vapor_light=vec3(.61,.92,.84)*jade_haze+vec3(.89,.79,.58)*ochre_haze;
 col+=smoke_gain*.32*vapor_light;
 if(st.x<0. || st.x>=1. || st.y<0. || st.y>=1.) return col;
 vec4 paint=texture(lettering,st);
 // The little soul in the last O closes its eyes for two beats.
 float close_time=abs(mod(seconds+2.3,6.)-3.);
 if(close_time<.13 && abs(pix.x-991.)<6.5 && abs(pix.y-219.)<5.1) {
  float row=abs(pix.y-219.);
  if(row>1. && (row>2. || close_time<.08)) paint=texture(lettering,vec2(st.x,(211.-origin.y)/size.y));
 }
 float brass=1.-smoothstep(-.04,.11,paint.g-paint.r);
 vec3 tint=mix(jade,gold,brass);
 // Let only a few clustered flakes of the outer paint fade with each breath.
 float edge=max(halo(p,vec2(448.,140.),vec2(50.,30.))*sin(a*3.14159),
                halo(p,vec2(994.,162.),vec2(48.,34.))*sin(b*3.14159));
 edge=max(edge,halo(p,vec2(861.,149.),vec2(61.,36.))*sin(d*3.14159));
 float flake=vapor(pix/5.2)*.57+hash21(floor(pix/2.))*.43;
 float ash=smoothstep(.70,.94,flake)*edge*edge;
 float wisp=halo(p,vec2(992.,231.),vec2(21.,37.));
 vec3 dyed=paint.rgb;
 dyed*=mix(vec3(.85,1.,1.03),vec3(.98,.99,1.02),brass);
 dyed+=jade*wisp*(.17+.14*moon)*smoothstep(.23,.74,paint.g);
 dyed+=tint*.055*edge*smoothstep(.26,.85,paint.g);
 float alpha=smoothstep(.08,.94,paint.a)*(1.-ash*.81);
 vec3 final_ink=mix(col,dyed,alpha)+vapor_light*smoke_gain*.19;
 // Three grains escape from the tail of the sign and drift upward.
 if(pix.x>363. && pix.x<474. && pix.y>287. && pix.y<362.) {
  for(int i=0;i<3;i++) {
   float id=float(i);
   float k=fract(seconds/4.+id*.33);
   vec2 grain=vec2(448.-(22.+6.*id)*k+4.*sin(k*7.+id),340.-(31.+11.*id)*k);
   float sparkle=(1.-smoothstep(.5,2.2,distance(pix,grain)))*sin(k*3.14159);
   final_ink+=jade*.5*sparkle;
  }
 }
 return final_ink;
}


void fragment() {
 vec2 p=UV*COVER-BLEED;
 vec4 frame=texture(TEXTURE,UV);
 vec3 col=frame.rgb;
 if(p.x>300. && p.x<506. && p.y>394. && p.y<721.) col=plate(p,col,0);
 else if(p.x<281. && p.y<278.) col=plate(p,col,1);
 else if(p.x>894. && p.x<1071. && p.y<282.) col=plate(p,col,2);
 else if(p.x>882. && p.x<984. && p.y>376. && p.y<480.) col=plate(p,col,3);
 else if(p.x>1204. && p.x<1302. && p.y>393. && p.y<495.) col=plate(p,col,4);
 // Dim the printed reflection before laying down the moving pool of light.
 col*=vec3(1.)-vec3(.63,.73,.57)*halo(p,vec2(409.,726.),vec2(139.,44.));
 float average=0.;
 if(lamps.y<1. && p.x>1035.) {
  vec2 step_y=vec2(0.,5./COVER.y);
  average=.5*(texture(TEXTURE,UV-step_y).g+texture(TEXTURE,UV+step_y).g);
 }
 col=night_sky(p,lighting(average,p,col));
 // The faces watching from the alley blink independently.
 float beat=tick/30.;
 float eyes=0.;
 if(beat>2.77 && beat<4.12) eyes=halo(p,vec2(536.,501.),vec2(26.,18.));
 if(beat>1.11 && beat<2.51) eyes=halo(p,vec2(303.,149.),vec2(32.,19.));
 if(beat>7.68 && beat<8.87) eyes=halo(p,vec2(337.,211.),vec2(37.,19.));
 if(beat>9.77 && beat<10.71) eyes=halo(p,vec2(490.,660.),vec2(19.,13.));
 col=mix(col,(beat>1.11 && beat<2.51)?vec3(.005,.101,.15):vec3(.006,.025,.054),eyes);
 // The streetlights affect the street, while the spirits emit their own light.
 float pool=halo(p,vec2(lady.x-8.,722.+.15*(lady.y-566.)),vec2(121.,29.));
 float streak=.53+.47*noise1(floor((p.y+p.x*.095)/4.));
 col+=vec3(.031,.24,.174)*pool*streak*smoothstep(.14,.88,abs(lady.w-1.));
 col=street_mist(p,col);
 // Keep the expensive smoke calculation local to each moving figure.
 for(int i=0;i<5;i++) {
  vec4 path=lady;
  if(i==1) path=roof;
  else if(i==2) path=sky;
  else if(i==3) path=green;
  else if(i==4) path=alley;
  vec2 d=p-path.xy;
  vec2 bounds=vec2(118.,162.);
  if(i==0) bounds=vec2(177.,362.);
  if(i==3 || i==4) bounds=vec2(74.,104.);
  if(abs(d.x)<bounds.x && abs(d.y)<bounds.y && path.w!=1.) {
   vec2 source=anchor(i)+d*vec2(path.z,1.);
   vec3 sprite=texture(TEXTURE,(source+BLEED)/COVER).rgb;
   col=materialize(source,sprite,i,path,col,p);
  }
 }
 COLOR=vec4(sign_light(p,col),frame.a);
}
