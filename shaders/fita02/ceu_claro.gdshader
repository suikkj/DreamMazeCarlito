shader_type sky;
render_mode use_half_res_pass;
// Céu do campo final: azul limpo, nuvens de algodão que andam devagar e sol difuso.
uniform vec3 alto : source_color = vec3(0.13, 0.33, 0.68);
uniform vec3 meio : source_color = vec3(0.38, 0.62, 0.88);
uniform vec3 horizonte : source_color = vec3(0.80, 0.88, 0.93);
uniform float nuvens : hint_range(0.0, 1.0) = 0.42;
uniform float pintado : hint_range(0.0, 1.0) = 0.0;           // 1 = pincelada parada, ainda é tinta
uniform float velocidade = 0.006;

float h(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float n3(vec3 x) {
	vec3 i = floor(x), f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h(i), h(i + vec3(1, 0, 0)), f.x), mix(h(i + vec3(0, 1, 0)), h(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(h(i + vec3(0, 0, 1)), h(i + vec3(1, 0, 1)), f.x), mix(h(i + vec3(0, 1, 1)), h(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float fbm(vec3 p) {
	float s = 0.0, a = 0.5;
	for (int i = 0; i < 6; i++) { s += a * n3(p); p = p * 2.03 + vec3(3.1, 1.7, 9.2); a *= 0.5; }
	return s;
}

void sky() {
	vec3 d = EYEDIR;
	float y = max(d.y, 0.0);
	vec3 c = mix(horizonte, meio, smoothstep(0.0, 0.22, y));
	c = mix(c, alto, smoothstep(0.15, 0.95, y));
	vec3 sol = LIGHT0_ENABLED ? LIGHT0_DIRECTION : vec3(0.0, 1.0, 0.0);
	float mu = max(dot(d, sol), 0.0);
	c += vec3(1.0, 0.86, 0.62) * (pow(mu, 6.0) * 0.10 + pow(mu, 90.0) * 0.30);
	c += vec3(1.0, 0.96, 0.88) * smoothstep(0.99955, 0.9998, mu) * 14.0 * (1.0 - pintado);
	if (AT_HALF_RES_PASS || !AT_CUBEMAP_PASS) {
		float k = 1.0 / (y + 0.09);
		float t = TIME * velocidade * (1.0 - pintado);
		vec3 p = vec3(d.xz * k * 0.72 + vec2(t * 3.0, t), t * 0.6);
		if (pintado > 0.0) p.x += sin(d.y * 90.0) * 0.02 * pintado;
		float a = fbm(p * 1.25);
		float den = smoothstep(1.0 - nuvens - 0.12, 1.0 - nuvens + 0.20, a);
		float luz = fbm(p * 1.25 + vec3(sol.x, 0.0, sol.z) * 0.22);
		vec3 nv = mix(vec3(0.70, 0.76, 0.84), vec3(1.0, 0.99, 0.965), clamp(0.55 + (a - luz) * 3.2, 0.0, 1.0));
		nv += vec3(1.0, 0.85, 0.6) * pow(mu, 8.0) * 0.18;
		c = mix(c, nv, den * smoothstep(0.015, 0.16, y) * 0.94);
	}
	if (d.y < 0.0) c = mix(horizonte, vec3(0.34, 0.42, 0.28), smoothstep(0.0, -0.12, d.y));
	COLOR = c;
}
