shader_type spatial;
#include "res://materiais/cor.gdshaderinc"
// Vértice vermelho = roupa, preto = pele. INSTANCE_CUSTOM: rgb = roupa, a = tom de pele e ritmo.
varying vec4 pessoa;

void vertex() {
	pessoa = INSTANCE_CUSTOM;
	VERTEX.y += max(0.0, sin(TIME * (3.0 + pessoa.a * 3.0) + pessoa.a * 60.0)) * 0.05;
}

void fragment() {
	vec3 pele = mix(vec3(0.075, 0.035, 0.02), vec3(0.5, 0.28, 0.18), pessoa.a);
	ALBEDO = sair_cor(mix(pele, pessoa.rgb, step(0.5, COLOR.r)));
	ROUGHNESS = 0.9;
}
