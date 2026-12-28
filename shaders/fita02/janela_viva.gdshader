shader_type spatial;
render_mode cull_back;
// Janela viva: atrás do vidro há um quarto que não existe. O raio do olhar entra pela janela e bate numa caixa (parede do
// fundo, laterais, chão, forro), com móvel em silhueta, quadro, abajur e cortina. Cada janela sorteia o seu quarto pela
// posição no mapa (só x e z: a casa pode afundar no chão que o quarto continua o mesmo). Todas acesas. Nenhuma com gente.
uniform vec2 tam = vec2(0.75, 1.3);          // vão, em metros
uniform float forca = 1.0;
uniform float acesa : hint_range(0.0, 1.0) = 1.0;
uniform float vulto : hint_range(0.0, 1.0) = 0.0;   // o Magrelo atrás do vidro
uniform float suja = 0.35;
uniform float semente = 0.0;                 // pavimento e face: duas janelas na mesma prumada não têm o mesmo quarto
varying flat vec4 sorte;
varying flat vec2 outra;

float h1(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rv(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}
float ret(vec2 p, vec2 a, vec2 b) { vec2 q = step(a, p) * step(p, b); return q.x * q.y; }

void vertex() {
	vec2 o = floor(MODEL_MATRIX[3].xz * 20.0 + 0.5) + semente * vec2(17.0, 5.0);
	sorte = vec4(h1(o + 0.3), h1(o + 7.7), h1(o + 13.1), h1(o + 29.9));
	outra = vec2(h1(o + 41.3), h1(o + 57.9));
}

// papel de parede: listra, losango, florzinha ou meia-parede de madeira
vec3 papel(vec2 p, vec3 base, float tipo) {
	vec3 c = base;
	if (tipo < 0.28) c *= 0.88 + 0.20 * step(0.5, fract(p.x * 5.0));
	else if (tipo < 0.55) { vec2 q = abs(fract(p * vec2(4.0, 3.0)) - 0.5); c *= 0.90 + 0.22 * smoothstep(0.05, 0.02, abs(q.x + q.y - 0.42)); }
	else if (tipo < 0.80) { vec2 g = p * 5.5; g.x += 0.5 * mod(floor(g.y), 2.0); vec2 q = fract(g) - 0.5; c = mix(c, c * vec3(1.35, 0.72, 0.62), smoothstep(0.17, 0.12, length(q))); }
	if (tipo > 0.62 && p.y < 0.95) { c = vec3(0.30, 0.19, 0.11) * (0.8 + 0.3 * step(0.06, fract(p.x * 3.2))); if (p.y > 0.88) c *= 1.35; }
	return c;
}

void fragment() {
	vec2 q = (vec2(UV.x, 1.0 - UV.y) - vec2(0.5, 0.0)) * tam;             // ponto no vidro; y a partir do peitoril
	vec3 v = -VIEW;                                                      // para dentro
	vec3 d = vec3(dot(v, normalize(TANGENT)), dot(v, normalize(BINORMAL)), -dot(v, normalize(NORMAL)));
	d.z = max(d.z, 0.05);
	float larg = 2.1 + 1.5 * sorte.x, alt = 2.45, fundo = 1.7 + 1.5 * sorte.y, peit = 0.85;
	vec3 o = vec3(q.x + (sorte.z - 0.5) * (larg - tam.x) * 0.55, q.y + peit, 0.0);
	vec3 r = 1.0 / (abs(d) + 1e-4);
	float tx = (larg * 0.5 - o.x * sign(d.x)) * r.x;
	float ty = (d.y > 0.0 ? alt - o.y : o.y) * r.y;
	float tz = fundo * r.z;
	float t = min(tx, min(ty, tz));
	vec3 p = o + d * t;
	// tinta de cada quarto: creme, verde-água, rosa velho, mostarda, azul
	vec3 base = sorte.w < 0.24 ? vec3(0.80, 0.70, 0.50) : sorte.w < 0.44 ? vec3(0.50, 0.64, 0.54) : sorte.w < 0.62 ? vec3(0.76, 0.50, 0.44) : sorte.w < 0.82 ? vec3(0.78, 0.58, 0.26) : vec3(0.44, 0.54, 0.66);
	vec3 c;
	vec3 lamp = vec3((outra.x - 0.5) * larg * 0.5, outra.y < 0.5 ? 1.95 : 1.22, fundo * (outra.y < 0.5 ? 0.5 : 0.82));
	if (t == tz) {
		c = papel(p.xy, base, outra.x);
		vec2 w = p.xy;
		float qx = (sorte.y - 0.5) * larg * 0.5;                           // quadro
		c = mix(c, vec3(0.20, 0.12, 0.07), ret(w, vec2(qx - 0.29, 1.42), vec2(qx + 0.29, 1.86)));
		c = mix(c, mix(vec3(0.42, 0.50, 0.46), vec3(0.62, 0.40, 0.22), rv(w * 6.0 + sorte.xy * 40.0)), ret(w, vec2(qx - 0.24, 1.47), vec2(qx + 0.24, 1.81)));
		float mx = (sorte.z - 0.5) * larg * 0.7;                           // armário ou porta aberta para o corredor
		if (sorte.x < 0.5) { c = mix(c, vec3(0.24, 0.14, 0.08) * (0.8 + 0.4 * step(0.03, abs(w.x - mx))), ret(w, vec2(mx - 0.45, 0.0), vec2(mx + 0.45, 1.92))); }
		else { c = mix(c, vec3(0.86, 0.80, 0.68), ret(w, vec2(mx - 0.50, 0.0), vec2(mx + 0.50, 2.10))); c = mix(c, vec3(0.05, 0.04, 0.035), ret(w, vec2(mx - 0.42, 0.0), vec2(mx + 0.42, 2.02))); }
	} else if (t == ty) {
		c = d.y > 0.0 ? vec3(0.78, 0.72, 0.60) : vec3(0.36, 0.22, 0.12) * (0.75 + 0.35 * step(0.05, fract(p.x * 7.0))) * (0.8 + 0.4 * h1(vec2(floor(p.x * 7.0), 3.0)));
	} else c = papel(p.zy, base * 0.92, outra.x);
	// luz do quarto: um ponto só, quente, e o canto que ela não alcança
	float dl = distance(p, lamp);
	c *= vec3(1.0, 0.80, 0.52) * (0.16 + 1.55 / (1.0 + dl * dl * 1.15));
	// móveis em silhueta no meio do quarto: mesa com vaso ou espaldar de cadeira
	float tm = fundo * 0.52 * r.z;
	if (tm < t) {
		vec2 w = (o + d * tm).xy; w.x -= (outra.y - 0.5) * larg * 0.45; float s = 0.0;
		if (sorte.z < 0.55) { s = max(ret(w, vec2(-0.50, 0.70), vec2(0.50, 0.77)), max(ret(w, vec2(-0.46, 0.0), vec2(-0.40, 0.72)), ret(w, vec2(0.40, 0.0), vec2(0.46, 0.72)))); s = max(s, smoothstep(0.105, 0.095, length((w - vec2(0.12, 0.88)) * vec2(1.0, 0.85)))); s = max(s, smoothstep(0.17, 0.15, length((w - vec2(0.12, 1.12)) * vec2(1.0, 0.9)) + 0.05 * sin(atan(w.y - 1.12, w.x - 0.12) * 7.0))); }
		else { s = max(ret(w, vec2(-0.22, 0.45), vec2(0.22, 0.50)), max(ret(w, vec2(-0.22, 0.0), vec2(-0.18, 1.02)), ret(w, vec2(0.18, 0.0), vec2(0.22, 1.02)))); s = max(s, ret(w, vec2(-0.20, 0.82), vec2(0.20, 0.98))); s = max(s, ret(w, vec2(-0.20, 0.62), vec2(0.20, 0.70))); }
		c = mix(c, vec3(0.055, 0.035, 0.022), s);
	}
	// a lâmpada: cúpula de abajur ou bulbo pendurado
	float ta = lamp.z * r.z;
	if (ta < t) {
		vec2 w = (o + d * ta).xy - lamp.xy;
		if (outra.y < 0.5) { c = mix(c, vec3(0.08, 0.06, 0.05), ret(w, vec2(-0.006, 0.0), vec2(0.006, 0.6))); c += vec3(1.0, 0.86, 0.60) * (smoothstep(0.075, 0.055, length(w)) * 2.6 + 0.35 * exp(-length(w) * 5.0)); }
		else { float hw = 0.17 - 0.30 * w.y; c = mix(c, vec3(1.0, 0.70, 0.36) * 1.9, step(abs(w.x), hw) * step(-0.12, w.y) * step(w.y, 0.13)); c = mix(c, vec3(0.10, 0.07, 0.05), ret(w, vec2(-0.014, -0.42), vec2(0.014, -0.12))); }
	}
	// o Magrelo: branco, comprido demais, colado no vidro de um quarto quase apagado
	if (vulto > 0.0) {
		c = mix(c, vec3(dot(c, vec3(0.33))) * vec3(0.16, 0.13, 0.10), vulto);
		vec2 w = (o + d * 0.22 * r.z).xy; w.x += 0.06;
		float corpo = smoothstep(0.012, 0.0, abs(w.x) - mix(0.25, 0.11, smoothstep(1.35, 1.72, w.y))) * step(w.y, 1.76);
		float cab = smoothstep(0.150, 0.138, length((w - vec2(0.03, 1.87)) * vec2(1.0, 0.72)));
		float s = max(corpo, cab);
		c = mix(c, vec3(0.98, 0.95, 0.88) * mix(0.42, 1.0, cab), s * vulto);
		c = mix(c, vec3(0.01), vulto * (smoothstep(0.046, 0.034, length(w - vec2(-0.030, 1.90))) + smoothstep(0.046, 0.034, length(w - vec2(0.088, 1.90)))));
		c = mix(c, vec3(0.01), vulto * smoothstep(0.030, 0.020, length((w - vec2(0.03, 1.785)) * vec2(0.55, 1.5))));
	}
	// cortina: dois panos com pregas; algumas janelas quase fechadas
	float ab = sorte.y < 0.22 ? 0.47 : 0.14 + 0.18 * sorte.w;
	float cx = abs(q.x + d.x / d.z * 0.07) / tam.x;
	float franja = 0.02 * sin(q.y * 9.0 + sorte.x * 20.0);
	float cob = smoothstep(0.5 - ab - 0.008 + franja, 0.5 - ab + 0.008 + franja, cx) * step(0.12, outra.x) * (1.0 - vulto);
	float prega = 0.62 + 0.38 * sin((q.x + 0.012 * sin(q.y * 5.0)) * 74.0 + sorte.z * 9.0);
	vec3 pano = mix(vec3(0.86, 0.72, 0.50), sorte.z < 0.5 ? vec3(0.74, 0.34, 0.24) : vec3(0.88, 0.80, 0.62), step(0.4, sorte.w));
	c = mix(c, pano * vec3(1.0, 0.80, 0.55) * (0.30 + 0.42 * prega) * (0.65 + 0.35 * smoothstep(0.0, tam.y, q.y)), cob * 0.94);
	// vidro velho: canto sujo e pó escorrido
	vec2 e = min(UV, 1.0 - UV) * tam;
	float s = suja * (1.0 - smoothstep(0.0, 0.16, min(e.x, e.y))) * (0.5 + 0.5 * rv(q * 22.0)) + suja * 0.25 * rv(vec2(q.x * 40.0, q.y * 2.0));
	c *= 1.0 - 0.6 * s;
	float pisca = 1.0;
	if (outra.y > 0.93) pisca = 0.72 + 0.28 * step(0.12, h1(vec2(floor(TIME * 9.0), sorte.x)));
	EMISSION = c * forca * acesa * pisca;
	ALBEDO = mix(vec3(0.015, 0.018, 0.022), vec3(0.16, 0.14, 0.11), s * 0.7);
	ROUGHNESS = 0.10 + 0.45 * s;
	SPECULAR = 0.55;
}
