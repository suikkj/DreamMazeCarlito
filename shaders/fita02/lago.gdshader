shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_disabled, specular_schlick_ggx;
// Lago do Jardim: a água do agua.gdshader, mas o reflexo é de um céu que não é o do teto (nuvem que anda, sol,
// um morro com uma coisa pendurada em cima). Água de piscina, poça e lago. A cor vem da profundidade real (o fundo aparece e some), com refração,
// ondinhas em duas escalas, espuma na borda, cáustica no fundo e anéis onde algo toca a superfície.
uniform vec3 cor : source_color = vec3(0.32, 0.62, 0.62);     // tom raso
uniform vec3 funda : source_color = vec3(0.02, 0.10, 0.12);   // tom fundo
uniform float turva : hint_range(0.0, 4.0) = 0.35;            // quanto cada metro escurece
uniform float onda : hint_range(0.0, 2.0) = 0.35;
uniform float brilho : hint_range(0.0, 2.0) = 0.0;            // luz própria (piscina iluminada por dentro)
uniform float caustica : hint_range(0.0, 2.0) = 0.5;
uniform float refracao : hint_range(0.0, 0.2) = 0.035;
uniform vec4 pingos[16];                                      // xz do mundo, instante, força (Fita02Andar.onda_em)
uniform sampler2D tela : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D fundo_z : hint_depth_texture, repeat_disable, filter_nearest;

global uniform float f02_tempo;
varying vec3 mundo;

vec2 h2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return -1.0 + 2.0 * fract(sin(p) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p), f = fract(p), u = f * f * (3.0 - 2.0 * f);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x),
			mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}

float altura(vec2 p) {
	float t = TIME;
	float a = ruido(p * 0.55 + vec2(t * 0.10, t * 0.07)) * 0.65;
	a += ruido(p * 1.7 - vec2(t * 0.22, -t * 0.16)) * 0.28;
	a += ruido(p * 4.6 + vec2(-t * 0.4, t * 0.33)) * 0.09;
	float s = a * onda * 0.09;
	for (int i = 0; i < 16; i++) {
		vec4 g = pingos[i];
		float idade = f02_tempo - g.z;
		if (g.w <= 0.0 || idade > 5.0 || idade < 0.0) continue;
		float d = distance(p, g.xy);
		float frente = idade * 1.9;
		s += sin((d - frente) * 7.0) * exp(-abs(d - frente) * 1.5) * exp(-idade * 0.9) * g.w * 0.05;
	}
	return s;
}

float rede(vec2 p) {
	float t = TIME * 0.55;
	mat2 m = mat2(vec2(-0.737, -0.676), vec2(0.676, -0.737));
	float c = 1.0;
	vec2 i = p;
	for (int n = 1; n < 5; n++) {
		float k = t * (1.0 - 3.5 / float(n));
		i = p + vec2(cos(k - i.x) + sin(k + i.y), sin(k - i.y) + cos(k + i.x));
		c += 1.0 / length(vec2(p.x / (sin(i.x + k) / 0.005), p.y / (cos(i.y + k) / 0.005)));
		p = m * p;
	}
	c = 1.17 - pow(c / 5.0, 1.4);
	return pow(abs(c), 8.0);
}

uniform float rumo_morro = 0.0;                                // azimute (rad) onde o morro aparece no reflexo
uniform float outro : hint_range(0.0, 1.0) = 1.0;              // quanto do outro céu se vê

float hn(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hn(i), hn(i + vec2(1, 0)), f.x), mix(hn(i + vec2(0, 1)), hn(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) {
	float s = 0.0, a = 0.5;
	for (int i = 0; i < 5; i++) { s += a * vn(p); p = p * 2.03 + 7.1; a *= 0.5; }
	return s;
}

vec3 ceu_de_fora(vec3 d) {
	float el = max(d.y, 0.0);
	vec3 c = mix(vec3(0.78, 0.86, 0.90), vec3(0.16, 0.40, 0.78), pow(el, 0.55));
	vec2 p = d.xz / (el + 0.18) * 1.5 + vec2(TIME * 0.020, TIME * 0.007);
	float n = smoothstep(0.50, 0.78, fbm(p * 1.25));
	c = mix(c, vec3(1.0, 0.98, 0.95), n * 0.92 * smoothstep(0.02, 0.22, el));
	float s = max(dot(d, normalize(vec3(0.45, 0.62, 0.52))), 0.0);
	c += vec3(1.0, 0.86, 0.6) * (pow(s, 900.0) * 6.0 + pow(s, 26.0) * 0.22);
	// bando de pássaros: três vês que passam
	for (int i = 0; i < 5; i++) {
		float t = fract(TIME * 0.016 + float(i) * 0.013);
		float az = rumo_morro - 1.5 + t * 3.0;
		vec3 q = normalize(vec3(sin(az), 0.52 + 0.05 * sin(float(i) * 2.4) + t * 0.08, -cos(az)));
		vec2 v = vec2(dot(d - q, vec3(cos(az), 0.0, sin(az))), d.y - q.y);
		float asa = abs(v.y - abs(v.x) * (0.5 + 0.35 * sin(TIME * 9.0 + float(i)))) ;
		c = mix(c, vec3(0.10, 0.12, 0.16), smoothstep(0.0035, 0.0012, asa) * step(abs(v.x), 0.016));
	}
	// o morro e o que está pendurado nele
	float az = atan(d.x, -d.z) - rumo_morro;
	az = mod(az + PI, TAU) - PI;
	float topo = 0.080 + 0.190 * exp(-az * az / 0.22) + 0.008 * sin(az * 9.0);
	vec3 campo = mix(vec3(0.10, 0.20, 0.05), vec3(0.30, 0.44, 0.14), smoothstep(0.0, 0.27, d.y)) * (0.85 + 0.3 * vn(vec2(az * 60.0, d.y * 190.0)));
	c = mix(c, campo, 1.0 - smoothstep(topo - 0.004, topo + 0.004, d.y));
	vec2 k = vec2(az, d.y - 0.395) / vec2(0.052 * (1.0 + 0.45 * (0.395 - d.y) / 0.125), 0.125);
	float casulo = 1.0 - smoothstep(0.92, 1.05, length(k));
	c = mix(c, mix(vec3(0.42, 0.33, 0.22), vec3(0.98, 0.90, 0.72), smoothstep(-0.9, 0.9, k.x + 0.3 * k.y)) * (0.86 + 0.14 * sin(d.y * 300.0 + az * 60.0)), casulo);
	return c;
}

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += altura(mundo.xz);
}

void fragment() {
	float e = 0.06;
	float a0 = altura(mundo.xz);
	vec3 nm = normalize(vec3(a0 - altura(mundo.xz + vec2(e, 0.0)), e, a0 - altura(mundo.xz + vec2(0.0, e))));
	vec3 nv = normalize((VIEW_MATRIX * vec4(nm, 0.0)).xyz);
	if (!FRONT_FACING) nv = -nv;
	vec2 uv = SCREEN_UV + nm.xz * refracao / max(1.0, -VERTEX.z * 0.35);
	float z = textureLod(fundo_z, uv, 0.0).r;
	vec4 p = INV_PROJECTION_MATRIX * vec4(uv * 2.0 - 1.0, z, 1.0);
	float dist = length(p.xyz / p.w) - length(VERTEX);
	if (dist < 0.0) {                                     // o que refratou estava na frente da água
		uv = SCREEN_UV;
		z = textureLod(fundo_z, uv, 0.0).r;
		p = INV_PROJECTION_MATRIX * vec4(uv * 2.0 - 1.0, z, 1.0);
		dist = max(0.0, length(p.xyz / p.w) - length(VERTEX));
	}
	vec3 atras = textureLod(tela, uv, 0.0).rgb;
	vec3 chao = (INV_VIEW_MATRIX * vec4(p.xyz / p.w, 1.0)).xyz;
	float abs_ = 1.0 - exp(-dist * turva);
	float c = rede(mod(chao.xz * 1.6, TAU) - 250.0) * caustica * exp(-dist * 0.25);
	vec3 agua = mix(cor, funda, smoothstep(0.0, 1.0, abs_));
	vec3 fundo = atras * mix(vec3(1.0), cor * 1.3, clamp(dist * 0.6, 0.0, 1.0)) * (1.0 + c * 1.6);
	float fres = pow(1.0 - clamp(dot(nv, VIEW), 0.0, 1.0), 5.0);
	float espuma = smoothstep(0.10, 0.0, dist) * 0.25;
	vec3 rv = normalize((INV_VIEW_MATRIX * vec4(reflect(-VIEW, nv), 0.0)).xyz);
	rv.y = abs(rv.y);
	float espelho = clamp(0.30 + 0.70 * pow(1.0 - clamp(dot(nv, VIEW), 0.0, 1.0), 2.2), 0.0, 1.0) * outro;
	ALBEDO = (agua * abs_ * 0.55 + espuma) * (1.0 - espelho);
	EMISSION = fundo * (1.0 - abs_) * (1.0 - fres * 0.7) * (1.0 - espelho) + agua * brilho * (0.35 + 0.65 * abs_) * (1.0 - espelho) + ceu_de_fora(rv) * espelho * 0.92;
	NORMAL = nv;
	ROUGHNESS = 0.30;
	SPECULAR = 0.15;
	METALLIC = 0.0;
	ALPHA = 1.0;
}
