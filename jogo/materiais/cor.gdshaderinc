// O renderizador da web lê e espera cores em sRGB; o do Android, em luz linear.
// Os shaders calculam sempre em linear: passe por ler_cor() o que vem de source_color e por sair_cor() o que vai para ALBEDO.
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
vec3 ler_cor(vec3 c) {
	return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}
vec3 sair_cor(vec3 c) {
	c = max(c, vec3(0.0));
	return mix(1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, c * 12.92, lessThan(c, vec3(0.0031308)));
}
#else
vec3 ler_cor(vec3 c) {
	return c;
}
vec3 sair_cor(vec3 c) {
	return c;
}
#endif
