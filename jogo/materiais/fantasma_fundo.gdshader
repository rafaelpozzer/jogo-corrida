shader_type spatial;
// Primeira passada do fantasma: invisível, só marca a profundidade.
render_mode unshaded, depth_draw_always, shadows_disabled, fog_disabled;

void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = 0.0;
}
