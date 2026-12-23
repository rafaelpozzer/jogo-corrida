shader_type spatial;
// UV em metros: x = distância do centro, y = distância percorrida.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float meia_largura = 5.5;

float faixa(float x, float centro, float largura) {
	float borda = fwidth(x) + 0.01;
	return 1.0 - smoothstep(largura * 0.5 - borda, largura * 0.5 + borda, abs(x - centro));
}

void fragment() {
	float fino = texture(ruido, UV * 0.9).r;
	float medio = texture(ruido, UV * vec2(0.13, 0.11)).r;
	float largo = texture(ruido, UV * vec2(0.03, 0.017)).r;
	float tom = 0.115 + (fino - 0.5) * 0.09 + (medio - 0.5) * 0.05 + (largo - 0.5) * 0.05;
	// Borracha acumulada nos dois trilhos do meio da pista.
	float trilhos = exp(-pow((abs(UV.x) - 0.8) / 0.8, 2.0));
	tom *= 1.0 - 0.28 * trilhos;
	float linha = faixa(abs(UV.x), meia_largura - 0.3, 0.14) * smoothstep(0.2, 0.45, fino + 0.15);
	vec3 cor = mix(vec3(tom, tom, tom * 1.04), vec3(0.62), linha);
	if (UV.y < 1.6) {
		cor = vec3(mix(0.03, 0.7, mod(floor(UV.x / 0.8) + floor(UV.y / 0.8), 2.0)));
	}
	ALBEDO = cor;
	ROUGHNESS = 0.82 - 0.12 * trilhos;
	SPECULAR = 0.35;
}
