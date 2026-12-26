shader_type canvas_item;
render_mode unshaded;
uniform vec2 phone_reader = vec2(-1.0);
void fragment(){
 vec2 q = UV - vec2(.5);
 float corners = smoothstep(.07,.55,dot(q,q));
 COLOR = vec4(mix(vec3(.018,.059,.090),vec3(.006,.016,.048),corners),.69+.21*corners);
 if (phone_reader.x >= 0.0) {
  float r = length((UV - phone_reader) * vec2(1.792, 1.0));
  COLOR.a *= mix(.08, 1.0, smoothstep(.05, .21, r));
 }
}
