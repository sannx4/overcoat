shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
uniform vec4 tint : source_color = vec4(.7,.6,.4,1.);
void fragment(){
	vec2 p=(UV-vec2(.5,.48))*2.;
	float fade=pow(max(0.,1.-length(p)),2.5);
	ALBEDO=tint.rgb;
	ALPHA=fade*.11;
}
