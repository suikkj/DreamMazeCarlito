shader_type canvas_item;
// Chão de azulejo molhado visto de cima, com o reflexo da água andando (fundo das janelas das Piscinas).
uniform vec2 tela = vec2(1920.0, 1080.0);
uniform float lado = 0.105;            // lado da peça em alturas de tela

float h1(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float rede(vec2 p) {
	float t = TIME * 0.35;
	mat2 m = mat2(vec2(-0.737, -0.676), vec2(0.676, -0.737));
	float c = 1.0;
	vec2 i = p;
	for (int n = 1; n < 5; n++) {
		float k = t * (1.0 - 3.5 / float(n));
		i = p + vec2(cos(k - i.x) + sin(k + i.y), sin(k - i.y) + cos(k + i.x));
		c += 1.0 / length(vec2(p.x / (sin(i.x + k) / 0.005), p.y / (cos(i.y + k) / 0.005)));
		p = m * p;
	}
	return pow(abs(1.17 - pow(c / 5.0, 1.4)), 8.0);
}

void fragment() {
	vec2 p = UV * vec2(tela.x / tela.y, 1.0);
	vec2 g = p / lado;
	vec2 id = floor(g), f = abs(fract(g) - 0.5);
	float j = smoothstep(0.468, 0.484, max(f.x, f.y));
	vec3 c = mix(vec3(0.40, 0.66, 0.68), vec3(0.50, 0.74, 0.75), h1(id));
	c *= 1.0 - 0.10 * smoothstep(0.40, 0.468, max(f.x, f.y));
	c = mix(c, vec3(0.24, 0.40, 0.42), j);
	c += rede(mod(p * 5.0, TAU) - 250.0) * vec3(0.30, 0.36, 0.33);
	vec2 v = UV - 0.5;
	c *= mix(0.62, 0.16, smoothstep(0.15, 0.75, length(v * vec2(1.05, 1.15))));
	COLOR = vec4(c, 1.0);
}
