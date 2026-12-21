shader_type canvas_item;
render_mode unshaded;

uniform sampler2D world_image : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 lamps[40];
uniform float lamp_power : hint_range(0.0, 1.0) = 1.0;
uniform int lamp_count = 0;
uniform bool haunted = false;
uniform float daylight : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flashlight = vec4(0.0);

void fragment() {
	vec2 point = UV * vec2(688.0, 384.0);
	vec3 day = texture(world_image, SCREEN_UV).rgb;
	float warm = 0.0;
	float glow = 0.0;
	for (int i = 0; i < lamp_count; i++) {
		vec4 lamp = lamps[i];
		vec2 delta = point - lamp.xy;
		if (lamp.w > 1.0) {
			glow = max(glow, 1.0 - smoothstep(1.5, lamp.z, length(delta)));
		} else {
			float distance = length(delta * vec2(1.0, 1.42));
			warm = max(warm, (1.0 - smoothstep(0.0, lamp.z, distance)) * lamp.w);
		}
	}
	// A court outage leaves the handheld flashlight independent of the grid.
	warm *= lamp_power;
	glow *= lamp_power;
	vec3 night = day * vec3(0.39, 0.51, 0.73) + vec3(0.012, 0.021, 0.043);
	if (haunted) {
		night = day * vec3(0.33, 0.50, 0.65) + vec3(0.010, 0.021, 0.047);
		vec2 ray = point - flashlight.xy;
		float reach = length(ray);
		float facing = dot(ray / max(1.0, reach), flashlight.zw);
		float beam = smoothstep(0.78, 0.97, facing) * (1.0 - smoothstep(8.0, 88.0, reach));
		warm = max(warm, beam * 0.73);
	}
	vec3 lamplit = day * vec3(1.0, 0.86, 0.63) + vec3(0.19, 0.11, 0.04);
	vec3 bulb = vec3(1.0, 0.79, 0.48);
	vec3 street = mix(mix(night, lamplit, warm), bulb, glow * 0.77);
	float twilight = 4.0 * daylight * (1.0 - daylight);
	vec3 sky = mix(street, day, daylight) + twilight * vec3(0.095, 0.038, 0.012);
	// Cloud shade sweeps across the roofs. Keep the outage and flashlight separate.
	vec2 d = floor(UV*vec2(688.,384.))/vec2(688.,384.);
	float cloud = sin(d.x*6.4+d.y*2.7+TIME*.11)+sin(d.y*8.8-d.x*4.2-TIME*.17);
	float shade = smoothstep(.4,1.9,cloud)*.057;
	float rim = smoothstep(.26,.68,length(d-vec2(.5,.49)));
	sky *= vec3(1.034,1.013,1.0)-daylight*shade-rim*(.065+.075*(1.-daylight));
	sky += vec3(.012,.009,.028)*(1.-daylight)*(1.-d.y)*(1.-warm);
	sky += vec3(.019,.011,.003)*warm*(1.-daylight);
	COLOR = vec4(sky, 1.0);
}
