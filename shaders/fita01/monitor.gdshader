shader_type spatial;
render_mode unshaded;
// Monitor do controle do túnel: um filme de 48 quadros (8 x 6) da van entrando, tocado a 8 quadros por segundo como câmera de
// segurança. Cada um tem o seu atraso. vazio = o de hoje, em que a van não vem. junto >= 0 = todos no mesmo quadro.
uniform sampler2D quadros : source_color, filter_linear;
uniform float ligado = 0.0;
uniform float sem = 0.0;
uniform float vazio = 0.0;
uniform float junto = -1.0;
uniform float ruido = 0.0;

float h(vec2 p) {
	uvec2 q = uvec2(ivec2(p) + 4096) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	n ^= n >> 15u;
	return float(n & 0xffffffu) / 16777215.0;
}

vec3 le(vec2 uv, float n) {
	vec2 c = vec2(mod(n, 8.0), floor(n / 8.0));
	uv = clamp(uv, vec2(0.004), vec2(0.996));
	return texture(quadros, (c + uv) / vec2(8.0, 6.0)).rgb;
}

void fragment() {
	// vidro abaulado
	vec2 p = UV * 2.0 - 1.0;
	p *= 1.0 + 0.045 * dot(p, p);
	vec2 uv = p * 0.5 + 0.5;
	float fora = step(1.0, max(abs(p.x), abs(p.y)));
	float n;
	if (junto >= 0.0) {
		n = floor(clamp(junto, 0.0, 0.999) * 48.0);
	} else {
		float ciclo = 9.0 + 5.0 * fract(sem * 7.3);                    // seis segundos de van e uma espera que muda de tela para tela
		float t = fract(TIME / ciclo + sem) * ciclo;
		n = t < 6.0 ? floor(t * 8.0) : 0.0;
		n *= 1.0 - vazio;
	}
	float q = floor(TIME * 20.0);
	uv.x += (h(vec2(floor(uv.y * 120.0), q)) - 0.5) * (0.0015 + 0.10 * ruido);
	vec3 c = le(uv, n);
	c = pow(c, vec3(0.80)) * 1.9;                                      // o ganho automático da câmera, à noite
	float y = dot(c, vec3(0.30, 0.59, 0.11));
	c = mix(vec3(y), c, 0.25) * vec3(0.86, 1.04, 0.96);
	c *= 0.95 + 0.05 * sin(uv.y * 378.0 * 1.6);
	float g = h(floor(uv * vec2(200.0, 150.0)) + vec2(q * 3.0, q * 7.0));
	c += (g - 0.5) * 0.022;
	c = mix(c, vec3(g), ruido);
	c *= 1.0 - 0.5 * dot(p, p) * 0.35;
	ALBEDO = mix(vec3(0.012, 0.015, 0.016), c * 1.45 + 0.012, ligado) * (1.0 - fora);
}
