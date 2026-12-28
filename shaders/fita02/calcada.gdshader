shader_type spatial;
// Calçada portuguesa: a imagem do chão (RAM-510) vira pedrinha. Fundo claro = pedra branca; traço = pedra escura, na cor do traço.
// Cada pedra (6 cm, torta) pega a cor do desenho no próprio centro. De longe, volta a ser a imagem, para não cintilar.
uniform sampler2D desenho : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D pedra : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tam_m = vec2(30.0, 15.625);       // metros
uniform float lado = 0.062;                    // metros por pedrinha
uniform float traco_m = 0.034;                 // quanto o traço engrossa

float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
vec2 h2(vec2 p) { return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453); }

vec3 traco(vec2 uv, float lod) {
	vec3 d = textureLod(desenho, uv, lod).rgb;
	vec2 e = vec2(traco_m) / tam_m;
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.7854;
		d = min(d, textureLod(desenho, uv + vec2(cos(a), sin(a)) * e, lod).rgb);
	}
	return d;
}

void fragment() {
	vec2 m = UV * tam_m;
	vec2 g = m / lado;
	vec2 c0 = floor(g);
	float d1 = 9.0;
	float d2 = 9.0;
	vec2 ce = g;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 c = c0 + vec2(float(i), float(j));
			vec2 o = c + 0.5 + (h2(c) - 0.5) * 0.46;
			vec2 v = abs(g - o);
			float d = mix(max(v.x, v.y), length(v), 0.35);
			if (d < d1) {
				d2 = d1;
				d1 = d;
				ce = o;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	float pix = max(length(dFdx(g)), length(dFdy(g)));          // pedrinhas por pixel
	float longe = smoothstep(0.35, 1.1, pix);
	float lod = max(0.0, log2(max(length(dFdx(UV) * vec2(2400.0, 1250.0)), length(dFdy(UV) * vec2(2400.0, 1250.0)))) - 1.0);
	vec3 d = mix(traco(ce * lado / tam_m, 0.0), traco(UV, lod), longe);
	float claro = smoothstep(0.08, 0.36, dot(d, vec3(0.333)));
	claro = mix(step(0.5, claro), claro, max(longe, 0.15));
	float junta = mix(smoothstep(0.02, 0.17, d2 - d1), 0.86, longe);
	float sorte = mix(h(ce), 0.5, longe);
	float grao = clamp(dot(texture(pedra, m * 1.7).rgb, vec3(0.333)) * 2.6, 0.55, 1.25);
	float uso = clamp(dot(texture(pedra, m / 9.0).rgb, vec3(0.333)) * 2.4, 0.7, 1.15);          // manchas largas de pisada
	vec3 branca = mix(vec3(0.60, 0.565, 0.47), vec3(0.66, 0.60, 0.46), step(0.80, sorte)) * (0.80 + 0.36 * sorte);
	vec3 escura = (d * d * 0.55 + vec3(0.024, 0.030, 0.027)) * (0.75 + 0.6 * sorte);
	vec3 terra = mix(vec3(0.115, 0.095, 0.065), vec3(0.085, 0.120, 0.045), smoothstep(0.92, 1.10, uso));      // musgo na junta onde pisam menos
	ALBEDO = mix(terra, mix(escura, branca, claro) * grao * uso, junta);
	vec2 tomba = (h2(ce) - 0.5) * 0.22 + (g - ce) * 0.55 * (1.0 - smoothstep(0.0, 0.30, d2 - d1));
	NORMAL_MAP = vec3(clamp(tomba * vec2(1.0, -1.0) * (1.0 - longe), -0.7, 0.7) * 0.5 + 0.5, 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = mix(0.95, mix(0.42, 0.66, claro), junta);
	SPECULAR = 0.4;
}
