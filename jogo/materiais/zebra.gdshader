shader_type spatial;
#include "res://materiais/cor.gdshaderinc"
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform sampler2D tom_foto : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relevo : hint_normal, repeat_enable, filter_linear_mipmap;

void fragment() {
	float grao = texture(tom_foto, UV * 0.7).r * 2.16;
	float mancha = texture(ruido, UV * vec2(0.4, 0.12)).r;
	float b = fwidth(UV.y) * 2.6 + 0.02;
	vec3 cor = mix(vec3(0.42, 0.03, 0.022), vec3(0.6, 0.59, 0.56), smoothstep(-b, b, sin(UV.y * PI / 1.2)));
	// A tinta gasta deixa ver o concreto; os pneus escurecem o lado de dentro.
	float gasta = smoothstep(0.55, 0.72, mancha * 0.75 + (1.0 - grao * 0.5) * 0.4);
	cor = mix(cor, vec3(0.27, 0.26, 0.24), gasta * 0.7);
	float borracha = (1.0 - smoothstep(5.5, 6.25, abs(UV.x))) * smoothstep(0.3, 0.65, mancha);
	ALBEDO = sair_cor(cor * mix(1.0, grao, 0.45) * (1.0 - 0.55 * borracha));
	NORMAL_MAP = texture(relevo, UV * 0.7).rgb;
	NORMAL_MAP_DEPTH = 0.6;
	ROUGHNESS = 0.62 + 0.25 * gasta;
}
