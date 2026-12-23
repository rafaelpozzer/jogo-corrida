shader_type spatial;
// Fantasma da melhor volta: miolo quase transparente e contorno claro.
render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled;

#include "res://materiais/cor.gdshaderinc"

uniform vec3 miolo = vec3(0.10, 0.42, 0.80);
uniform vec3 borda = vec3(0.55, 0.90, 1.0);
uniform float forca = 1.0;

void fragment() {
	float contorno = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.2);
	ALBEDO = sair_cor(mix(miolo, borda, contorno));
	ALPHA = clamp(mix(0.30, 0.85, contorno), 0.0, 1.0) * forca;
}
