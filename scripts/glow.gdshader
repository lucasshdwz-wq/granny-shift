shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;
uniform vec4 col : source_color = vec4(1.0, 0.85, 0.35, 1.0);
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float pulse = 0.75 + 0.25 * sin(TIME * 6.0);
	ALBEDO = col.rgb;
	ALPHA = (0.12 + f * 0.9) * pulse;
}
