shader_type spatial;
// Parede de televisões e monitores. INSTANCE_CUSTOM: x = programa, y = semente (ou quadro do atlas).
// 0 chuvisco, 1 barras, 2 propaganda, 3 sem sinal, 4 quadro do atlas
uniform sampler2D quadros : source_color, filter_linear_mipmap, hint_default_black;
uniform vec2 grade = vec2(6.0, 5.0);
uniform float ligado = 0.0;
uniform float forca = 1.5;
varying flat float modo;
varying flat float sem;

float sorte(uvec2 q) {
	q = q * uvec2(1597334673u, 3812015801u);
	uint h = (q.x ^ q.y) * 1597334673u;
	h ^= h >> 15u;
	return float(h & 0xffffffu) / 16777215.0;
}

void vertex() {
	modo = INSTANCE_CUSTOM.x;
	sem = INSTANCE_CUSTOM.y;
}

void fragment() {
	vec2 p = UV;
	float t = TIME;
	vec3 c = vec3(0.0);
	float linha = 0.86 + 0.14 * sin(p.y * 640.0);
	float ruido = sorte(uvec2(uint(p.x * 150.0), uint(p.y * 112.0)) + uvec2(uint(mod(t * 24.0, 4096.0)) * 37u, uint(sem * 91.0)));
	if (modo < 0.5) {
		c = vec3(ruido * ruido) * vec3(0.80, 0.90, 1.0);
		c *= 0.72 + 0.5 * smoothstep(0.10, 0.0, abs(fract(p.y - t * 0.16 + sem * 0.37) - 0.5));
	} else if (modo < 1.5) {
		int k = int(p.x * 7.0);
		vec3 b[7] = { vec3(0.75), vec3(0.75, 0.75, 0.05), vec3(0.05, 0.75, 0.75), vec3(0.05, 0.75, 0.05), vec3(0.75, 0.05, 0.75), vec3(0.75, 0.05, 0.05), vec3(0.05, 0.05, 0.75) };
		c = b[clamp(k, 0, 6)] * (p.y < 0.74 ? 1.0 : 0.18);
	} else if (modo < 2.5) {
		float f = fract(t * 0.05 + sem * 0.31);
		vec3 c0 = 0.5 + 0.5 * cos(6.283 * (f + vec3(0.0, 0.33, 0.62)));
		float o = 0.5 + 0.5 * sin(p.x * 5.0 + t * 0.7 + sem * 3.0) * cos(p.y * 4.0 - t * 0.5);
		c = mix(c0 * 0.35, vec3(0.95, 0.86, 0.66), o * o * 0.8);
		vec2 q = (p - vec2(0.5, 0.52)) * vec2(1.33, 1.0);
		float cab = length(q - vec2(0.0, -0.13)) - 0.115;                      // um busto parado, sem rosto
		float omb = max(length((q - vec2(0.0, 0.34)) * vec2(0.72, 1.0)) - 0.27, -(q.y - 0.06));
		c = mix(c, vec3(0.06, 0.05, 0.07), 1.0 - smoothstep(-0.004, 0.006, min(cab, omb)));
	} else if (modo < 3.5) {
		c = vec3(0.03, 0.09, 0.62);
		vec2 q = abs(p - vec2(0.5 + 0.26 * sin(t * 0.31 + sem), 0.5 + 0.30 * sin(t * 0.23 + sem * 2.0)));
		if (q.x < 0.15 && q.y < 0.05) { c = vec3(0.80, 0.84, 0.95); }
	} else {
		vec2 cel = vec2(mod(sem, grade.x), floor(sem / grade.x));
		float pulo = step(0.985, sorte(uvec2(uint(mod(t * 9.0, 4096.0)), uint(sem)))) * 0.03;
		c = textureLod(quadros, (cel + clamp(p + vec2(pulo, 0.0), 0.004, 0.996)) / grade, 0.0).rgb;
		c *= 1.15;
		c += (ruido - 0.5) * 0.10;
	}
	vec2 v = p - 0.5;
	c *= linha * (1.0 - 0.95 * dot(v, v));
	ALBEDO = vec3(0.015, 0.018, 0.02);
	ROUGHNESS = 0.10;
	EMISSION = max(c, vec3(0.0)) * forca * ligado;
}
