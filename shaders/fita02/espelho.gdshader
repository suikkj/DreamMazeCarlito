shader_type spatial;
render_mode cull_back, shadows_disabled;
// Espelho plano. Com camera propria (vivo = 1) mostra o reflexo exato; sem ela, um reflexo escuro de sonda.
uniform sampler2D reflexo : source_color, filter_linear, repeat_disable;
uniform float vivo : hint_range(0.0, 1.0) = 0.0;
uniform vec3 tom : source_color = vec3(0.80, 0.86, 0.84);
uniform vec3 longe : source_color = vec3(0.42, 0.45, 0.47);
uniform float sujeira : hint_range(0.0, 1.0) = 0.35;
uniform float ondula : hint_range(0.0, 0.05) = 0.0;      // espelho de parque: estica a imagem
uniform vec2 tam = vec2(2.0, 3.0);

float h2(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float ru(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }

// ---- Casa dos espelhos: vidro sem câmera calcula o labirinto inteiro (blocos espelhados numa grade), quique a quique.
uniform bool traca = false;
uniform sampler2D mapa : filter_nearest, repeat_disable;          // 1 = bloco de espelho
uniform sampler2D piso : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D figuras : filter_nearest, repeat_disable;       // 0: Mascote xyz+visível  1: yaw  2: Oribela  3: yaw
uniform vec4 grade = vec4(0.0, 0.0, 2.0, 3.1);                    // canto (x, z), célula, altura do vidro
uniform ivec2 n_cel = ivec2(19, 21);
uniform float teto_y = 4.25;
uniform vec3 piso_tinta : source_color = vec3(0.8);
uniform vec3 lona_a : source_color = vec3(0.48, 0.11, 0.19);
uniform vec3 lona_b : source_color = vec3(0.80, 0.75, 0.61);
uniform vec3 ouro : source_color = vec3(0.78, 0.63, 0.34);
uniform vec3 neon[3];
uniform vec3 ambiente = vec3(0.05, 0.045, 0.06);
uniform int n_luz = 0;
uniform vec4 luzes[18];                                           // xyz, alcance
uniform vec3 cores[18];                                           // linear x energia

vec3 ilumina(vec3 p, vec3 n) {
	vec3 s = ambiente;
	for (int i = 0; i < n_luz; i++) {
		vec3 v = luzes[i].xyz - p;
		float d = max(length(v), 0.05), q = d / luzes[i].w;
		if (q >= 1.0) continue;
		q *= q; q = 1.0 - q * q;
		s += cores[i] * max(dot(n, v) / d, 0.0) * q * q * pow(d, -1.2);
	}
	return s;
}

float capsula(vec3 ro, vec3 rd, vec3 pa, vec3 pb, float r) {
	vec3 ba = pb - pa, oa = ro - pa;
	float baba = dot(ba, ba), bard = dot(ba, rd), baoa = dot(ba, oa), rdoa = dot(rd, oa), oaoa = dot(oa, oa);
	float a = baba - bard * bard, b = baba * rdoa - baoa * bard, c = baba * oaoa - baoa * baoa - r * r * baba, h = b * b - a * c;
	if (h < 0.0) return -1.0;
	float t = (-b - sqrt(h)) / max(a, 1e-7), y = baoa + t * bard;
	if (y > 0.0 && y < baba) return t;
	vec3 oc = y <= 0.0 ? oa : ro - pb;
	b = dot(rd, oc); c = dot(oc, oc) - r * r; h = b * b - c;
	return h > 0.0 ? -b - sqrt(h) : -1.0;
}

void parte(vec3 o, vec3 d, vec3 a, vec3 b, float r, int id, inout float t, inout int qual, inout vec3 n) {
	float k = capsula(o, d, a, b, r);
	if (k > 0.0 && (t < 0.0 || k < t)) {
		t = k; qual = id;
		vec3 q = o + d * k, ba = b - a;
		n = (q - a - ba * clamp(dot(q - a, ba) / dot(ba, ba), 0.0, 1.0)) / r;
	}
}

// boneco simples: de longe, no quinto reflexo, basta a silhueta
float figura(vec3 ow, vec3 dw, vec3 onde, float yaw, bool coelho, out vec3 cor) {
	cor = vec3(0.0);
	vec3 q = ow - onde;
	float tb = -dot(q.xz, dw.xz) / max(dot(dw.xz, dw.xz), 1e-6);
	if (tb < 0.0 || length(q.xz + dw.xz * tb) > 0.62) return -1.0;
	float c = cos(yaw), s = sin(yaw), t = -1.0;
	vec3 o = vec3(c * q.x - s * q.z, q.y, s * q.x + c * q.z), d = vec3(c * dw.x - s * dw.z, dw.y, s * dw.x + c * dw.z), n = vec3(0.0, 1.0, 0.0);
	int k = 0;
	if (coelho) {
		parte(o, d, vec3(0.0, 1.55, 0.0), vec3(0.0, 1.60, 0.0), 0.262, 1, t, k, n);
		parte(o, d, vec3(0.0, 0.76, 0.0), vec3(0.0, 1.12, 0.0), 0.225, 2, t, k, n);
		for (float e = -1.0; e < 2.0; e += 2.0) {
			parte(o, d, vec3(e * 0.135, 0.10, 0.0), vec3(e * 0.125, 0.62, 0.0), 0.110, 3, t, k, n);
			parte(o, d, vec3(e * 0.13, 1.76, 0.0), vec3(e * 0.21, 2.06, -0.02), 0.058, 3, t, k, n);
		}
		parte(o, d, vec3(-0.21, 1.13, 0.0), vec3(-0.44, 0.76, 0.04), 0.066, 2, t, k, n);
		parte(o, d, vec3(0.21, 1.13, 0.0), vec3(0.46, 1.46, 0.06), 0.066, 2, t, k, n);      // acenando
		if (t < 0.0) return t;
		cor = k == 2 ? vec3(0.78, 0.75, 0.68) : vec3(0.58, 0.36, 0.27);
		if (k == 1) {
			if (n.z > 0.0 && length(vec2(abs(n.x) - 0.40, n.y - 0.10)) < 0.20) cor = vec3(0.002);
			if (n.z > 0.0 && abs(length(vec2(n.x, (n.y + 0.02) * 1.15)) - 0.50) < 0.035 && n.y < -0.22) cor = vec3(0.01);
		}
	} else {
		parte(o, d, vec3(0.0, 1.50, 0.02), vec3(0.0, 1.54, 0.02), 0.100, 1, t, k, n);
		parte(o, d, vec3(0.0, 1.55, -0.03), vec3(0.0, 1.10, -0.10), 0.122, 4, t, k, n);
		parte(o, d, vec3(0.0, 0.92, 0.0), vec3(0.0, 1.28, 0.0), 0.140, 4, t, k, n);
		for (float e = -1.0; e < 2.0; e += 2.0) {
			parte(o, d, vec3(e * 0.085, 0.08, 0.0), vec3(e * 0.075, 0.42, 0.0), 0.066, 5, t, k, n);
			parte(o, d, vec3(e * 0.075, 0.42, 0.0), vec3(e * 0.065, 0.86, 0.0), 0.072, 4, t, k, n);
			parte(o, d, vec3(e * 0.17, 1.28, 0.0), vec3(e * 0.12, 1.46, 0.18), 0.040, 4, t, k, n);
		}
		if (t < 0.0) return t;
		cor = k == 1 ? vec3(0.62, 0.40, 0.32) : (k == 5 ? vec3(0.62, 0.42, 0.10) : vec3(0.018, 0.015, 0.018));
	}
	cor *= ilumina(ow + dw * t, normalize(vec3(c * n.x + s * n.z, n.y, -s * n.x + c * n.z)));
	return t;
}

vec3 raio(vec3 p, vec3 d, float px) {
	vec3 acc = vec3(1.0);
	float cel = grade.z, H = grade.w, longe_t = 0.0;
	vec4 f0 = texelFetch(figuras, ivec2(0, 0), 0), f2 = texelFetch(figuras, ivec2(2, 0), 0);
	float y0 = texelFetch(figuras, ivec2(1, 0), 0).r, y2 = texelFetch(figuras, ivec2(3, 0), 0).r;
	for (int b = 0; b < 8; b++) {
		vec2 g = (p.xz - grade.xy) / cel, f = fract(g);
		ivec2 c = ivec2(floor(g)), s = ivec2(d.x > 0.0 ? 1 : -1, d.z > 0.0 ? 1 : -1);
		vec2 inv = cel / max(abs(d.xz), vec2(1e-5)), tm = vec2(d.x > 0.0 ? 1.0 - f.x : f.x, d.z > 0.0 ? 1.0 - f.y : f.y) * inv;
		float ty = d.y < 0.0 ? -p.y / d.y : (teto_y - p.y) / max(d.y, 1e-5), t = 0.0;
		bool em_x = true, bate = false, fora = false;
		for (int k = 0; k < 42; k++) {
			em_x = tm.x < tm.y;
			t = em_x ? tm.x : tm.y;
			if (t > ty) break;
			if (em_x) { c.x += s.x; tm.x += inv.x; } else { c.y += s.y; tm.y += inv.y; }
			if (c.x < 0 || c.y < 0 || c.x >= n_cel.x || c.y >= n_cel.y) { fora = true; break; }
			if (texelFetch(mapa, c, 0).r > 0.5 && p.y + d.y * t < H) { bate = true; break; }
		}
		float ate = (bate || fora) ? t : ty;
		vec3 cf;
		float tf = -1.0, k1 = f0.w > 0.5 ? figura(p, d, f0.xyz, y0, true, cf) : -1.0;
		vec3 cor_f = cf;
		if (k1 > 0.0 && k1 < ate) tf = k1;
		k1 = f2.w > 0.5 ? figura(p, d, f2.xyz, y2, false, cf) : -1.0;
		if (k1 > 0.0 && k1 < ate && (tf < 0.0 || k1 < tf)) { tf = k1; cor_f = cf; }
		if (tf > 0.0) return acc * cor_f;
		if (fora) return acc * 0.004;
		longe_t += ate;
		vec3 h = p + d * ate;
		if (!bate) {
			if (d.y < 0.0) {
				vec2 l = mod(h.xz - (grade.xy + vec2(-1.0, 0.0)), 4.0);          // ladrilho de 4 m; o canto sul é a origem da textura
				float lod = log2(max(longe_t * px * 512.0 / 0.6 / max(sqrt(abs(d.y)), 0.05), 1.0));
				return acc * textureLod(piso, vec2(l.x, l.y - 4.0) / 0.6, lod).rgb * piso_tinta * ilumina(h, vec3(0.0, 1.0, 0.0));
			}
			float li = mod(floor(h.x - (grade.x - 1.0)), 2.0);
			return acc * (li < 0.5 ? lona_a : lona_b) * ilumina(h, vec3(0.0, -1.0, 0.0));
		}
		vec3 n = em_x ? vec3(-float(s.x), 0.0, 0.0) : vec3(0.0, 0.0, -float(s.y));
		float u = fract(em_x ? (h.z - grade.y) / cel : (h.x - grade.x) / cel) * cel, larg = longe_t * px;
		float fw = max(0.0175, larg), nt = smoothstep(fw, fw * 0.6, abs(h.y - (H - 0.05))) * 0.0175 / fw;
		vec3 ne = (h.z < -7.0 ? neon[0] : (h.z < 7.0 ? neon[1] : neon[2])) * nt;
		if (h.y < 0.07 || min(u, cel - u) < 0.05) return acc * (ouro * ilumina(h + n * 0.02, normalize(n - d)) * 1.2 + ne);
		if (nt > 0.5) return acc * ne;
		acc *= tom * (1.0 - 0.45 * sujeira * smoothstep(0.52, 0.95, ru(vec2(u, h.y) * 2.3) * 0.6 + ru(vec2(u, h.y) * 7.0) * 0.4));
		d = em_x ? vec3(-d.x, d.y, d.z) : vec3(d.x, d.y, -d.z);
		p = h + n * 0.003;
	}
	return acc * vec3(0.02);
}

void fragment() {
	vec2 m = UV * tam;
	vec2 uv = vec2(1.0 - UV.x, UV.y);
	vec2 ond = vec2(sin(UV.y * 7.0 + 1.3), sin(UV.x * 5.0)) * ondula;
	uv += ond;
	float mancha = ru(m * 2.3) * 0.6 + ru(m * 7.0) * 0.3 + ru(m * 23.0) * 0.1;
	float borda = smoothstep(0.0, 0.05, min(min(m.x, tam.x - m.x), min(m.y, tam.y - m.y)));
	float suja = clamp(smoothstep(0.52, 0.95, mancha) * sujeira + (1.0 - borda) * 0.35 * smoothstep(0.2, 0.8, ru(m * 11.0)), 0.0, 1.0);
	float escorre = smoothstep(0.80, 1.0, ru(vec2(m.x * 9.0, m.y * 0.35))) * 0.25 * sujeira;
	vec3 r = texture(reflexo, uv).rgb * tom;
	float v = vivo;
	if (traca) {
		if (vivo < 0.999) {
			vec3 nw = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz), dr = normalize(cross(vec3(0.0, 1.0, 0.0), nw));
			vec3 pw = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz + dr * -ond.x * tam.x + vec3(0.0, -ond.y * tam.y, 0.0);
			vec3 dw = normalize(pw - CAMERA_POSITION_WORLD);
			vec3 c = raio(pw + nw * 0.004, reflect(dw, nw), 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y)) * tom;
			r = mix(c, r, vivo);
		}
		v = 1.0;
	}
	ALBEDO = mix(longe, vec3(0.0), v) + vec3(0.10, 0.10, 0.09) * suja * 0.6;
	EMISSION = r * v * (1.0 - suja * 0.65 - escorre);
	METALLIC = mix(1.0, 0.0, v);
	ROUGHNESS = mix(0.08, 0.5, max(v, suja));
	SPECULAR = mix(0.6, 0.12, v);
}
