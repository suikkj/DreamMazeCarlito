shader_type canvas_item;
// A gravação tocando de volta. rebobina: 0 = PLAY, 1 = REW. calmo = fotossensibilidade (faixas lentas e fracas).
uniform sampler2D tela : hint_screen_texture, repeat_disable, filter_linear;
uniform float rebobina : hint_range(0.0, 1.0) = 0.0;
uniform float calmo : hint_range(0.0, 1.0) = 0.0;

float h(vec2 p) {
	uvec2 q = uvec2(ivec2(p) + 4096) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	n ^= n >> 15u;
	return float(n & 0xffffffu) / 16777215.0;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float anda = mix(1.0, 0.25, calmo);
	float q = floor(TIME * mix(24.0, 8.0, calmo));
	float lin = floor(uv.y * 270.0);
	// faixas de ruído: uma fina que passa de vez em quando no PLAY, várias correndo no REW
	float faixa = 0.0;
	for (int i = 0; i < 5; i++) {
		float f = float(i);
		float y = fract(f * 0.217 + TIME * mix(0.045, 1.15 + 0.13 * f, rebobina) * anda);
		float larg = mix(0.006, 0.030, rebobina);
		float liga = i == 0 ? 1.0 : rebobina;
		faixa = max(faixa, liga * smoothstep(larg, 0.0, abs(uv.y - y)));
	}
	float treme = (h(vec2(lin, q)) - 0.5) * mix(0.0014, 0.011, rebobina);
	uv.x += treme + faixa * (h(vec2(lin, q + 3.0)) - 0.5) * 0.07;
	uv.x += smoothstep(0.965, 1.0, uv.y) * 0.030 * sin(TIME * 3.0 * anda + uv.y * 90.0);      // cabeçote, embaixo
	float ab = mix(0.0016, 0.0042, rebobina);
	vec3 c = vec3(texture(tela, uv + vec2(ab, 0.0)).r, texture(tela, uv).g, texture(tela, uv - vec2(ab * 1.3, 0.0)).b);
	float y = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(y), c, 0.50);
	c *= 0.90 + 0.10 * sin(SCREEN_UV.y * 1080.0 * 1.57);
	float g = h(floor(SCREEN_UV * vec2(480.0, 270.0)) + vec2(q * 7.0, q * 3.0));
	c += (g - 0.5) * mix(0.035, 0.085, rebobina);
	c = mix(c, vec3(g * g * 1.15), faixa * mix(0.55, 0.85, rebobina) * mix(1.0, 0.45, calmo));
	c = pow(max(c, vec3(0.0)), vec3(0.86)) * 1.10;                                             // a gravação abre a íris: o vulto é que é escuro
	COLOR = vec4(c + vec3(0.010, 0.014, 0.022), 1.0);
}
