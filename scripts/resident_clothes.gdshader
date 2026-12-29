shader_type canvas_item;
render_mode unshaded;
uniform vec4 shirt : source_color;
uniform vec4 natural_shirt : source_color = vec4(0.0);
void fragment() {
 vec4 pixel = texture(TEXTURE,UV);
 vec2 local = mod(UV/TEXTURE_PIXEL_SIZE,64.0);
 // Limit the dye to the torso, preserving the ink outlines and hands.
 float light = dot(pixel.rgb,vec3(0.3,0.57,0.13));
 bool hand = abs(local.x-32.0)>8.0 && local.y>35.0 && pixel.r>pixel.b*1.4;
 if (shirt != natural_shirt && !hand && local.y>28.0 && local.y<43.0 && light>0.16) {
  pixel.rgb = mix(pixel.rgb,shirt.rgb*(0.47+light*0.83),0.86);
 }
 COLOR.rgb = pixel.rgb;
}
