shader_type canvas_item;

// Repaint the red side panels only. Leave neutral highlights and the cabin intact.
void fragment() {
	vec3 rgb = COLOR.rgb;
	float red = smoothstep(0.055, 0.19, rgb.r - max(rgb.g, rgb.b));
	vec3 blue_green = vec3(rgb.g * 0.82, rgb.r * 0.91, rgb.r * 0.90);
	COLOR.rgb = mix(rgb, blue_green, red);
}
