shader_type spatial;
#include "res://materiais/cor.gdshaderinc"
// A foto cobre 2 x 2 m; duas escalas misturadas escondem a repetição.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform sampler2D foto : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relevo : hint_normal, repeat_enable, filter_linear_mipmap;
// 1 na faixa ao lado do asfalto, onde UV.x é a distância do centro da pista.
uniform float beira = 0.0;
varying vec2 chao;

void vertex() {
	chao = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	NORMAL = normalize(NORMAL);
	TANGENT = vec3(1.0, 0.0, 0.0);
	BINORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float medio = texture(ruido, chao * 0.05).r;
	float largo = texture(ruido, chao * 0.007).r;
	vec3 perto = ler_cor(texture(foto, chao * 0.5).rgb);
	vec3 longe = texture(foto, mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * chao * 0.13).rgb;
	longe = ler_cor(longe);
	vec3 cor = mix(perto, longe, 0.35);
	// A foto tem folhas secas: a maior parte vira grama verde, e o resto aparece em manchas.
	float luz = dot(cor, vec3(0.3, 0.6, 0.1));
	vec3 verde = luz * mix(vec3(0.6, 0.78, 0.3), vec3(0.92, 0.86, 0.44), smoothstep(0.35, 0.7, largo));
	float seca = smoothstep(0.52, 0.75, medio * 0.6 + largo * 0.5);
	cor = mix(verde, cor * 0.8, 0.12 + 0.6 * seca);
	// Terra batida encostada no asfalto.
	float terra = beira * (1.0 - smoothstep(6.0, 7.6, abs(UV.x) + (medio - 0.5) * 2.4));
	cor = mix(cor, vec3(0.3, 0.235, 0.16) * (0.35 + luz * 2.6), terra * 0.8);
	ALBEDO = sair_cor(cor * (0.75 + 0.5 * medio));
	NORMAL_MAP = texture(relevo, chao * 0.5).rgb;
	NORMAL_MAP_DEPTH = 0.8;
	ROUGHNESS = 0.95;
	SPECULAR = 0.15;
}
