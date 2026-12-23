shader_type spatial;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;

void fragment() {
	float desgaste = texture(ruido, UV * vec2(0.4, 0.3)).r;
	float s = sin(UV.y * PI / 1.2);
	float b = fwidth(UV.y) * 2.6 + 0.02;
	vec3 cor = mix(vec3(0.5, 0.045, 0.03), vec3(0.68), smoothstep(-b, b, s));
	ALBEDO = cor * (0.65 + 0.5 * desgaste);
	ROUGHNESS = 0.7;
}
