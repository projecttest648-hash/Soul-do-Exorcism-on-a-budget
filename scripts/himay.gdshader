shader_type canvas_item;

// Dissolve on the local pixel grid so walking frames never reshuffle the ash.
uniform vec2 cell;
uniform float reveal = 1.0;
uniform float disperse = 0.0;
void fragment() {
	vec2 p = floor(mod(UV / TEXTURE_PIXEL_SIZE, cell));
	float grain = fract(52.982 * fract(dot(p, vec2(.06711, .00584))));
	float f = .07+.65*(1.-p.y/cell.y)+.1*grain+.09*sin(p.x*.41+p.y*.18)
		+.07*sin(p.y*.6-p.x*.21)+.04*cos(p.x*.91-p.y*.7);
	float edge = min(reveal-f, f-disperse);
	float front = disperse>0. ? f-disperse : reveal-f;
	float alpha = smoothstep(-.08,.1,edge);
	if (reveal >= 1. && disperse <= 0.) { alpha = 1.; }
	else { COLOR.rgb = mix(COLOR.rgb,vec3(.73,.91,.87),1.-smoothstep(.015,.09,abs(front))); }
	COLOR.a *= alpha*smoothstep(.0,.33,reveal)*(1.-smoothstep(.85,1.,disperse));
}
