shader_type sky;
// Céu de fim de tarde com nuvens finas. Não usa TIME: o reflexo é calculado uma vez só.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 topo : source_color = vec3(0.2, 0.36, 0.6);
uniform vec3 meio : source_color = vec3(0.56, 0.66, 0.76);
uniform vec3 horizonte : source_color = vec3(0.95, 0.77, 0.58);
uniform vec3 brilho : source_color = vec3(1.0, 0.74, 0.42);
uniform vec3 chao : source_color = vec3(0.3, 0.29, 0.22);
uniform float nuvens : hint_range(0.0, 1.0) = 0.6;
uniform float energia = 1.0;

void sky() {
	vec3 d = EYEDIR;
	float y = max(d.y, 0.0);
	float sol = max(dot(d, LIGHT0_DIRECTION), 0.0);
	vec3 cor = mix(horizonte, meio, smoothstep(0.0, 0.22, y));
	cor = mix(cor, topo, smoothstep(0.12, 0.85, y));
	// O lado do sol é mais quente e claro que o lado oposto.
	cor += brilho * (0.22 * pow(sol, 5.0) + 0.55 * pow(sol, 60.0)) * (1.0 - 0.6 * y);
	// Nuvens num plano alto, esticadas pelo vento.
	vec2 p = d.xz / (y + 0.12);
	float n = texture(ruido, p * vec2(0.05, 0.13)).r * 0.6 + texture(ruido, p * vec2(0.17, 0.31) + 0.37).r * 0.28
			+ texture(ruido, p * vec2(0.55, 0.8) + 0.71).r * 0.12;
	float densa = smoothstep(0.5, 0.78, n) * smoothstep(0.02, 0.2, y) * nuvens;
	vec3 nuvem = mix(vec3(0.86, 0.76, 0.74), vec3(1.15, 0.9, 0.68), pow(sol, 3.0));
	cor = mix(cor, nuvem, densa);
	if (!AT_CUBEMAP_PASS) {
		cor += vec3(6.0, 4.6, 3.0) * smoothstep(0.99965, 0.99985, sol);
	}
	COLOR = mix(cor, mix(horizonte * 0.7, chao, smoothstep(0.0, 0.25, -d.y)), smoothstep(0.0, 0.02, -d.y)) * energia;
}
