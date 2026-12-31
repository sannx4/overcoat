shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float strength : hint_range(0.0, 1.0) = 0.36;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
void fragment(){
	vec2 uv=SCREEN_UV;
	vec3 c=texture(screen_texture,uv).rgb;
	float vignette=smoothstep(.28,.83,length((uv-.5)*vec2(1.,.82)));
	float grain=(hash(floor(uv/SCREEN_PIXEL_SIZE)+vec2(floor(TIME*12.0)))-.5)*.072;
	float lum=dot(c,vec3(.2126,.7152,.0722));
	vec3 grade=mix(c,vec3(lum)*vec3(.94,1.0,1.06),.15);
	COLOR=vec4(max(vec3(0.),grade*(1.-vignette*.35*strength)+grain*strength),1.);
}
