shader_type canvas_item;
render_mode unshaded;

uniform float age = 0.0;
uniform vec2 origin = vec2(0.50,0.586);

float hash21(vec2 p) {
 vec3 k=fract(vec3(p.xyx)*vec3(0.1031,0.1030,0.0973));
 k+=dot(k,k.yzx+33.33);
 return fract((k.x+k.y)*k.z);
}
float noise(vec2 v) {
 vec2 cell=floor(v);
 vec2 a=fract(v);
 a=a*a*(3.0-2.0*a);
 return mix(mix(hash21(cell),hash21(cell+vec2(1,0)),a.x),
            mix(hash21(cell+vec2(0,1)),hash21(cell+vec2(1,1)),a.x),a.y);
}
float vapor(vec2 p){
 mat2 m=mat2(vec2(1.62,1.28),vec2(-1.28,1.62));
 float amount=noise(p)*0.52;
 p=m*p;
 amount+=noise(p)*0.275;
 p=m*p;
 amount+=noise(p)*0.136;
 return amount+noise(m*p)*0.069;
}

void fragment(){
 vec2 uv=(floor(UV*vec2(688,384))+0.5)/vec2(688,384);
 vec2 d=(uv-origin)*vec2(1.0,1.46);
 float dist=length(d);
 float burst=1.0-exp(-age*3.0);
 vec2 flow=d*vec2(6.7,12.0)/(0.57+0.56*burst);
 flow.y+=age*0.66;
 vec2 eddy=vec2(vapor(flow*0.74+vec2(age*0.29,2.9)),vapor(flow*0.69-vec2(age*0.30,0.0)));
 float a=vapor(flow+3.5*(eddy-0.5)-vec2(age*0.5,0.0));
 float b=vapor(flow*1.8+eddy*2.2+vec2(age*0.55,age*0.50));
 float cloud=0.57*a+0.30*b+0.13*eddy.x;
 float reach=0.56*burst;
 float ring=dist+(0.54-cloud)*0.43;
 float roll=1.0-smoothstep(reach-0.11,reach+0.04,ring);
 float near_floor=1.0-smoothstep(0.23,0.56,abs(d.y)+0.19*(0.5-a));
 float density=smoothstep(0.22,0.69,cloud);
 float veil=smoothstep(0.0,0.15,age)*(1.0-smoothstep(1.1,3.85,age));
 float alpha=roll*near_floor*veil*(0.31+0.66*density);
 // A little space in the middle leaves a readable silhouette.
 alpha*=0.64+0.36*smoothstep(0.015,0.13,dist);
 float steps=floor(16.0*clamp(0.85*density+0.13*b,0.0,1.0))/16.0;
 vec3 mist=mix(vec3(0.20,0.36,0.43),vec3(0.79,0.94,0.87),steps);
 COLOR=vec4(mist,alpha);
}
