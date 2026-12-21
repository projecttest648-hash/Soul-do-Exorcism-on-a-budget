shader_type canvas_item;
render_mode unshaded;
uniform float fade;
uniform float seconds;
void fragment() {
	vec2 local = fract(UV*vec2(4.,32.));
	vec4 src = texture(TEXTURE,UV);
	float grain = fract(52.982 * fract(dot(floor(local*56.),vec2(.06711,.005837))));
	float luma = dot(src.rgb,vec3(.299,.587,.114));
	vec3 pale = mix(vec3(.045,.16,.22),vec3(.94,1.,.9),smoothstep(.085,.66,luma));
	float vapor = (1.-smoothstep(.53,.98,local.y))*(.83+.08*sin(seconds*3.));
	float amount = .46*grain+.54*(1.-local.y);
	COLOR = vec4(pale, src.a*vapor*smoothstep(fade-.05,fade+.04,amount));
}
