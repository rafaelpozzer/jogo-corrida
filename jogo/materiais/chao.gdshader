shader_type spatial;
// Chao provisorio: quadriculado de 1 m, com linhas suavizadas pela distancia.

varying vec3 pos_mundo;

void vertex() {
	pos_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 largura = fwidth(pos_mundo.xz) * 1.5;
	vec2 grade = abs(fract(pos_mundo.xz - 0.5) - 0.5);
	vec2 linha2 = 1.0 - smoothstep(vec2(0.01), vec2(0.01) + largura, grade);
	float linha = max(linha2.x, linha2.y) * (1.0 - clamp(max(largura.x, largura.y), 0.0, 1.0));
	ALBEDO = mix(vec3(0.07, 0.075, 0.085), vec3(0.3, 0.32, 0.35), linha);
	ROUGHNESS = 0.55;
}
