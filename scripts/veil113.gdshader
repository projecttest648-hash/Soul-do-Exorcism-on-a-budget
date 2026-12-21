shader_type canvas_item;
render_mode unshaded;
void fragment(){
 vec2 q = UV - vec2(.5);
 float corners = smoothstep(.07,.55,dot(q,q));
 COLOR = vec4(mix(vec3(.018,.059,.090),vec3(.006,.016,.048),corners),.69+.21*corners);
}
