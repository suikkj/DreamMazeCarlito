shader_type sky;
// O único céu de verdade da fita. Azul limpo, quatro ou cinco nuvens pequenas perto do chão. Elas andam.
uniform vec3 alto : source_color = vec3(0.07, 0.44, 0.76);
uniform vec3 meio : source_color = vec3(0.20, 0.64, 0.90);
uniform vec3 baixo : source_color = vec3(0.50, 0.84, 0.98);
uniform float deriva = 0.0011;                                   // radianos por segundo

float h(vec2 p) { p = fract(p * vec2(0.1031, 0.1137)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 17.0); }
float n2(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 6; i++) { s += a * n2(p); p = mat2(vec2(1.62, 1.18), vec2(-1.18, 1.62)) * p + 3.7; a *= 0.5; } return s; }
// novelo: base reta, topo em bolas. u, v em unidades da própria nuvem
float novelo(vec2 p, float se, float t) {
	float cor = 1.0 - pow(abs(p.x), 2.2) - pow(max(p.y, 0.0) / (0.62 + 0.30 * n2(vec2(p.x * 2.1 + se, se))), 1.7) - pow(max(-p.y, 0.0) / 0.20, 1.5);
	return cor * 0.95 + (fbm(p * vec2(2.6, 3.2) + vec2(se * 7.3 + t, se)) - 0.52) * 1.85;
}
void sky() {
	vec3 d = EYEDIR;
	float y = max(d.y, 0.0);
	vec3 c = mix(meio, alto, smoothstep(0.10, 0.85, pow(y, 0.80)));
	c = mix(baixo, c, smoothstep(0.0, 0.34, y));
	vec3 sol = LIGHT0_ENABLED ? LIGHT0_DIRECTION : vec3(0.0, 1.0, 0.0);
	float mu = max(dot(d, sol), 0.0);
	c += vec3(1.0, 0.93, 0.76) * (pow(mu, 8.0) * 0.10 + pow(mu, 160.0) * 0.55);
	c += vec3(1.0, 0.97, 0.90) * smoothstep(0.99930, 0.99972, mu) * 16.0;
	if (!AT_CUBEMAP_PASS && d.y > -0.02) {
		float az = atan(d.x, -d.z), el = asin(clamp(d.y, -1.0, 1.0));
		//            azimute, altura, meia-largura, semente
		vec4 nv[7] = { vec4(-0.52, 0.060, 0.090, 1.0), vec4(-0.30, 0.036, 0.040, 2.3), vec4(0.60, 0.075, 0.120, 3.1), vec4(0.34, 0.030, 0.034, 4.7), vec4(1.75, 0.095, 0.170, 5.9), vec4(-2.05, 0.110, 0.200, 7.2), vec4(2.95, 0.070, 0.110, 8.8) };
		for (int i = 0; i < 7; i++) {
			float a = az - (nv[i].x + TIME * deriva * (0.7 + 0.12 * float(i)));
			a = mod(a + PI, TAU) - PI;
			vec2 p = vec2(a, el - nv[i].y) / nv[i].z;
			if (abs(p.x) < 1.6 && p.y > -0.6 && p.y < 1.6) {
				float t = TIME * 0.006, k = novelo(p, nv[i].w, t), k2 = novelo(p + vec2(0.10 * sign(dot(sol.xz, vec2(cos(az), sin(az)))), 0.15), nv[i].w, t);
				float cob = smoothstep(0.02, 0.42, k);
				float luz = clamp(0.62 + (k - k2) * 1.15 + p.y * 0.18, 0.0, 1.0);
				c = mix(c, mix(vec3(0.62, 0.78, 0.90), vec3(1.0, 0.995, 0.98) * 1.06, luz), cob * 0.96);
			}
		}
	}
	if (d.y < 0.0) c = mix(baixo, vec3(0.16, 0.30, 0.05), smoothstep(0.0, -0.05, d.y));
	COLOR = c;
}
