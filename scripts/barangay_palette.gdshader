shader_type canvas_item;

varying vec4 scene_tint;

void vertex() {
	scene_tint = COLOR;
}

void fragment() {
	vec4 sprite = texture(TEXTURE, UV);
	vec3 rgb = sprite.rgb;
	float value = dot(rgb, vec3(0.2126, 0.7152, 0.0722));
	// Blend yellow-green and blue-green leaves into one olive ramp.
	float foliage = smoothstep(0.025, 0.11, rgb.g - rgb.b)
		* smoothstep(-0.035, 0.09, rgb.g - rgb.r);
	vec3 olive = mix(vec3(0.18, 0.23, 0.16), vec3(0.68, 0.72, 0.44),
		smoothstep(0.10, 0.81, value));
	vec3 base = mix(rgb, vec3(value), 0.15);
	COLOR = vec4(mix(base, olive, foliage), sprite.a) * scene_tint;
}
