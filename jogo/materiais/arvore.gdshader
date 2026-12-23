shader_type spatial;
#include "res://materiais/cor.gdshaderinc"
// Sem receber sombra: uma foto riscaria a outra com uma emenda escura.
render_mode cull_disabled, shadows_disabled;
// Duas fotos cruzadas por árvore. INSTANCE_CUSTOM: x = coluna do atlas, y = variação de tom.
uniform sampler2D cor : source_color, filter_linear_mipmap;
uniform sampler2D relevo : hint_normal, filter_linear_mipmap;
varying vec3 direita;
varying vec3 cima;
varying vec3 frente;
varying float variacao;

void vertex() {
	UV.x = (UV.x + INSTANCE_CUSTOM.x) * 0.25;
	variacao = INSTANCE_CUSTOM.y;
	mat3 m = mat3(MODELVIEW_MATRIX);
	direita = normalize(m * vec3(NORMAL.z, 0.0, -NORMAL.x));
	cima = normalize(m * vec3(0.0, 1.0, 0.0));
	frente = normalize(m * NORMAL);
}

void fragment() {
	vec4 c = texture(cor, UV);
	// De longe a média apagaria os galhos finos: o recorte compensa conforme a distância.
	vec2 px = UV * vec2(textureSize(cor, 0));
	vec2 dx = dFdx(px);
	vec2 dy = dFdy(px);
	float nivel = max(0.0, 0.5 * log2(max(dot(dx, dx), dot(dy, dy))));
	float perfil = dot(normalize(frente), VIEW);
	ALPHA = c.a * (1.0 + nivel * 0.3) * smoothstep(0.04, 0.3, abs(perfil));
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	vec2 r = texture(relevo, UV).rg * 2.0 - 1.0;
	float z = sqrt(max(0.0, 1.0 - dot(r, r)));
	// Puxada para cima: as duas fotos ficam com luz parecida, como uma copa cheia.
	NORMAL = normalize(direita * r.x + cima * (r.y + 0.75) + frente * z * sign(perfil) * 0.6);
	// Mais escura perto do chão e no miolo, onde a luz não chega.
	float altura = 1.0 - fract(UV.y * 2.0);
	vec3 folha = ler_cor(c.rgb) * mix(0.55, 1.05, smoothstep(0.05, 0.6, altura)) * mix(vec3(0.8, 0.85, 0.8), vec3(1.3, 1.2, 0.95), variacao);
	ALBEDO = sair_cor(folha);
	BACKLIGHT = sair_cor(folha * 0.35);
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
}
