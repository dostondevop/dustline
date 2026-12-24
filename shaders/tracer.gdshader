shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
void vertex() { }
void fragment() {
	float a = 1.0 - abs(UV.x * 2.0 - 1.0);
	ALBEDO = COLOR.rgb * 2.5 * a * UV.y; ALPHA = a;
}
