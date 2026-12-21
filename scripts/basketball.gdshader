shader_type canvas_item;
render_mode unshaded;

// The same leather panels turn in all the sprites. Lighting stays over the court.
uniform float turn = 0.0;
uniform float cells = 28.0;
uniform float accent = 0.0;

void fragment() {
 vec2 p = ((floor(UV*cells)+0.5)/cells)*2.0-1.0;
 float r=length(p);
 if(r>0.99){discard;}
 vec3 n=vec3(p,sqrt(max(0.0,1.0-r*r)));
 vec3 q=n;
 float c=cos(turn), s=sin(turn);
 q.xy=mat2(vec2(c,-s),vec2(s,c))*p;
 float tilt=0.24*sin(turn+0.62)-0.16;
 q.xz=mat2(vec2(cos(tilt),sin(tilt)),vec2(-sin(tilt),cos(tilt)))*q.xz;
 q.yz=mat2(vec2(0.985,0.172),vec2(-0.172,0.985))*q.yz;
 float edge=min(abs(q.x),abs(q.y));
 float outer=abs(abs(q.x)-0.49-0.38*q.y*q.y);
 float seam=min(edge,outer);
 float grain=fract(0.5+q.x*18.0+floor(q.y*18.0)*0.5);
 float pebble=length(vec2(grain-0.5,fract(q.y*18.0)-0.5));
 vec3 key=normalize(vec3(-0.52,-0.72,0.61));
 float l=dot(n,key)*0.76+0.27;
 float noise=step(0.31,pebble)*step(35.0,cells);
 float band=l-noise*0.078+sign(q.x*q.y)*0.037;
 vec3 paint=vec3(0.30,0.092,0.088);
 if(band>-0.22){paint=vec3(0.51,0.14,0.082);}
 if(band>0.02){paint=vec3(0.69,0.205,0.080);}
 if(band>0.25){paint=vec3(0.86,0.289,0.086);}
 if(band>0.51){paint=vec3(0.95,0.409,0.115);}
 if(band>0.75){paint=vec3(1.0,0.555,0.186);}
 if(band>0.91){paint=vec3(1.0,0.685,0.30);}
 if(l>0.994 && pebble<0.43){paint=vec3(1.0,0.888,0.55);}
 if(r>0.85 && n.y>0.14){paint=mix(paint,vec3(0.98,0.47,0.24),0.43);}
 float width=max(0.037,1.06/cells);
 if(seam<width+0.041){paint*=0.68;}
 if(seam<width+0.022 && seam>width && l>0.1){paint=vec3(1.,0.66,0.30);}
 if(seam<width){paint=mix(vec3(0.068,0.05,0.078),vec3(0.266,0.126,0.081),clamp(l,0.0,1.0));}
 float border=1.0-max(0.046,1.77/cells);
 if(r>border-0.042 && dot(n.xy,vec2(0.92,-0.35))>0.64){paint=mix(paint,vec3(0.74,0.985,0.832),accent);}
 if(r>border){paint=vec3(0.081,0.062,0.087);}
 COLOR=vec4(paint,COLOR.a);
}
