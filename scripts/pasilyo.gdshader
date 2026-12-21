shader_type canvas_item;
render_mode unshaded;
// A faint amber flutter on the glass, anchored to the post in world space.
uniform float darkness = 0.0;
void fragment() {
	vec2 point = floor(UV * 40.) + .5 - 20.;
	float d = length(point*vec2(1.,.9));
	float flicker = .12 + .025*sin(TIME*2.7) + .012*sin(TIME*6.6);
	float glow = (1.-smoothstep(3.,19.,d))*darkness*flicker;
	COLOR = vec4(1.,.78,.42,glow);
}
