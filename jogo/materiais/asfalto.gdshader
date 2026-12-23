shader_type spatial;
#include "res://materiais/cor.gdshaderinc"
// UV em metros: x = distância do centro, y = distância percorrida. A foto cobre 2 x 2 m.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform sampler2D tom_foto : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relevo : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float meia_largura = 5.5;

float faixa(float x, float centro, float largura) {
	float borda = fwidth(x) + 0.01;
	return 1.0 - smoothstep(largura * 0.5 - borda, largura * 0.5 + borda, abs(x - centro));
}

void fragment() {
	float grao = texture(tom_foto, UV * 0.5).r * 2.16;
	float medio = texture(ruido, UV * vec2(0.13, 0.05)).r - 0.5;
	float largo = texture(ruido, UV * vec2(0.03, 0.009)).r - 0.5;
	float tom = 0.1 * mix(1.0, grao, 0.85) * (1.0 + medio * 0.35 + largo * 0.6);
	// Borracha acumulada nos dois trilhos do meio da pista.
	float trilhos = exp(-pow((abs(UV.x) - 0.8) / 0.8, 2.0)) * (0.8 + medio * 0.8);
	tom *= 1.0 - 0.38 * trilhos;
	// Emenda da massa no centro e poeira clara junto da borda.
	tom *= 1.0 - 0.35 * faixa(UV.x, 0.05 + largo * 0.05, 0.03);
	vec3 cor = vec3(tom, tom * 0.985, tom * 0.96);
	float poeira = smoothstep(4.3, 5.5, abs(UV.x) + medio * 0.9);
	cor = mix(cor, vec3(0.17, 0.15, 0.115) * grao, poeira * 0.35);
	float gasta = smoothstep(0.35, 0.8, grao + medio * 0.6);
	float linha = faixa(abs(UV.x), meia_largura - 0.3, 0.14) * gasta;
	cor = mix(cor, vec3(0.6), linha);
	if (UV.y < 1.6) {
		cor = mix(cor, vec3(mix(0.03, 0.62, mod(floor(UV.x / 0.8) + floor(UV.y / 0.8), 2.0))), gasta);
	}
	ALBEDO = sair_cor(cor);
	NORMAL_MAP = texture(relevo, UV * 0.5).rgb;
	NORMAL_MAP_DEPTH = 0.9;
	ROUGHNESS = 0.84 - 0.16 * trilhos - 0.1 * linha;
	SPECULAR = 0.4;
}
