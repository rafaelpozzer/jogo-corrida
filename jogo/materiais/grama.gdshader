shader_type spatial;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec2 chao;

void vertex() {
	chao = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float fino = texture(ruido, chao * 0.35).r;
	float medio = texture(ruido, chao * 0.05).r;
	float largo = texture(ruido, chao * 0.007).r;
	vec3 cor = mix(vec3(0.075, 0.115, 0.035), vec3(0.17, 0.17, 0.065), largo * 0.7 + medio * 0.4);
	ALBEDO = cor * (0.45 + 1.1 * fino);
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
}
