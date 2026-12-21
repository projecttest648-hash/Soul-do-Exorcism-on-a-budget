shader_type canvas_item;
render_mode unshaded;

// Reuse the title cover's lettering and wisps. The chapter below is localized.
void fragment() {
 vec2 point = vec2(323.0, 92.0) + UV * vec2(745.0, 318.0);
 vec3 ink = texture(TEXTURE, (point + vec2(14.0, 12.0)) / vec2(1404.0, 792.0)).rgb;
 float alpha = smoothstep(0.19, 0.44, max(ink.r, ink.g));
 if ((point.y < 162.0 && point.x > 500.0 && point.x < 896.0) ||
     (point.x < 374.0 && (point.y < 260.0 || point.y > 382.0)) ||
     (point.x > 485.0 && point.y > 320.0)) {
  alpha = 0.0;
 }
 alpha *= smoothstep(0.0, 0.036, min(UV.x, 1.0 - UV.x));
 alpha *= smoothstep(0.0, 0.05, min(UV.y, 1.0 - UV.y));
 COLOR = vec4(ink, alpha);
}
