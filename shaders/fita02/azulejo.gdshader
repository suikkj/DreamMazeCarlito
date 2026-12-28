shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Azulejo por conta, sem textura: cada peça tem cor, brilho e inclinação próprios, e o rejunte some de longe sem serrilhar.
// Face plana usa a posição no mundo; malha curva traz o UV em metros (usa_uv = 1). Medidas em metros.

uniform vec2 peca = vec2(0.10, 0.10);
uniform float junta = 0.004;
uniform float amarra = 0.0;                                   // 0.5 = tijolinho
uniform vec3 cor : source_color = vec3(0.94, 0.95, 0.93);
uniform vec3 cor2 : source_color = vec3(0.36, 0.66, 0.70);
uniform vec3 cor3 : source_color = vec3(0.10, 0.24, 0.46);              // faixa por cima da pastilha
uniform vec3 rejunte : source_color = vec3(0.66, 0.68, 0.65);
uniform int desenho = 0;                                      // 0 liso, 1 xadrez, 2 faixas de altura, 3 pastilha misturada
uniform vec4 faixa = vec4(-99.0, -99.0, -99.0, -99.0);        // y0, y1 da primeira faixa; y0, y1 da segunda
uniform float regua = 0.0;                                    // > 0: uma fiada de cor3 a cada tantos metros de altura
uniform float varia = 0.045;
uniform float inclina = 0.010;
uniform float rug = 0.16;
uniform float suja = 0.30;
uniform float usa_uv = 0.0;
uniform float nivel = -99.0;                                  // altura da água
uniform float caustica = 0.0;                                 // reflexo da água nas paredes de cima
uniform float alcance = 3.0;
uniform float luz_agua = 1.0;
uniform float molhado = 0.0;
uniform sampler2D mosaico : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec2 mosaico_n = vec2(0.0);                           // > 0: um pixel do desenho = uma peça (UV 0..1)

varying vec3 mundo;
varying vec3 nm;

vec3 h3(vec2 p) {
	vec3 q = vec3(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)), dot(p, vec2(419.2, 371.9)));
	return fract(sin(q) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p), f = fract(p), u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h3(i).x, h3(i + vec2(1, 0)).x, u.x), mix(h3(i + vec2(0, 1)).x, h3(i + vec2(1, 1)).x, u.x), u.y);
}

// mancha de contorno torto (a de ruído puro sai com cara de polígono)
float mancha(vec2 p) {
	vec2 w = vec2(ruido(p * 1.7 + 11.0), ruido(p * 1.7 + 29.0)) - 0.5;
	return ruido(p + w * 1.1) * 0.56 + ruido(p * 2.6 + w * 1.6 + 5.0) * 0.29 + ruido(p * 6.3 + 17.0) * 0.15;
}

float rede(vec2 p) {
	float t = TIME * 0.42;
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

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 a = abs(nm);
	vec2 p;
	vec3 U, V;
	if (usa_uv > 0.5) {
		p = UV;
		vec3 dx = dFdx(VERTEX), dy = dFdy(VERTEX);
		vec2 ux = dFdx(UV), uy = dFdy(UV);
		float d = ux.x * uy.y - uy.x * ux.y;
		d = abs(d) < 1e-14 ? 1e-14 : d;
		U = normalize((dx * uy.y - dy * ux.y) / d + vec3(1e-9));
		V = normalize((dy * ux.x - dx * uy.x) / d + vec3(1e-9));
	} else if (a.y > 0.7) {
		p = mundo.xz;
		U = (VIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz;
		V = (VIEW_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz;
	} else if (a.x > a.z) {
		p = mundo.zy;
		U = (VIEW_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz;
		V = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	} else {
		p = mundo.xy;
		U = (VIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz;
		V = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	}
	bool quadro = mosaico_n.x > 0.0;
	vec2 g = quadro ? UV * mosaico_n : p / peca;
	vec2 der = vec2(length(vec2(dFdx(g.x), dFdy(g.x))), length(vec2(dFdx(g.y), dFdy(g.y)))) + 1e-5;
	g.x += amarra * mod(floor(g.y), 2.0);
	vec2 id = floor(g);
	float perto = 1.0 - smoothstep(0.10, 0.55, max(der.x, der.y));
	// rejunte com largura mínima de um pixel, que vai virando média quando a peça fica menor que o pixel
	vec2 lw = junta / peca;
	vec2 dw = clamp(lw, der, vec2(0.5));
	vec2 gu = 1.0 - abs(fract(g) * 2.0 - 1.0);
	vec2 gr = 1.0 - smoothstep(dw - der * 1.5, dw + der * 1.5, gu);
	gr *= clamp(lw / dw, 0.0, 1.0);
	gr = mix(gr, lw, clamp(der * 2.0 - 1.0, 0.0, 1.0));
	float jt = mix(gr.x, 1.0, gr.y);

	vec3 h = h3(id);
	vec3 c = cor;
	if (quadro) {
		c = textureGrad(mosaico, (id + 0.5) / mosaico_n, dFdx(UV), dFdy(UV)).rgb;
	} else if (desenho == 1) {
		c = mix(mix(cor, cor2, 0.5), mix(cor, cor2, mod(id.x + id.y, 2.0)), 1.0 - smoothstep(0.35, 0.95, max(der.x, der.y)));
	} else if (desenho == 2) {
		float y = usa_uv > 0.5 ? mundo.y : (id.y + 0.5) * peca.y;
		float e = max(der.y * peca.y, 0.001) * step(0.5, der.y);
		float f = max(smoothstep(faixa.x - e, faixa.x + e + 1e-4, y) * (1.0 - smoothstep(faixa.y - e - 1e-4, faixa.y + e, y)),
				smoothstep(faixa.z - e, faixa.z + e + 1e-4, y) * (1.0 - smoothstep(faixa.w - e - 1e-4, faixa.w + e, y)));
		c = mix(cor, cor2, f);
	} else if (desenho == 3) {
		c = mix(cor, cor2, mix(0.40, h.x * h.x * 1.15, perto));
		if (faixa.x > -90.0) {
			float ym = usa_uv > 0.5 ? mundo.y : (id.y + 0.5) * peca.y;
			c = mix(c, cor3 * (0.86 + 0.28 * h.y), step(faixa.x, ym) * step(ym, faixa.y));
		}
	}
	if (regua > 0.0 && a.y < 0.5) {
		float yr = abs(fract(mundo.y / regua + 0.5) - 0.5) * regua;
		float e = max(fwidth(mundo.y), 0.004);
		c = mix(c, cor3, 0.75 * (1.0 - smoothstep(0.05 - e, 0.05 + e, yr)) * clamp(0.10 / e, 0.0, 1.0));
	}
	c *= 1.0 + (h.y - 0.5) * 2.0 * varia * perto;
	float s = mancha(p * 0.45);
	c *= 1.0 - suja * 0.22 * smoothstep(0.35, 0.9, s);
	vec3 rj = rejunte * mix(1.0, 0.42, suja * s);
	if (nivel > -90.0) {
		float fundo = step(mundo.y, nivel);
		c *= mix(vec3(1.0), vec3(0.88, 0.99, 0.97), fundo);
		float lodo = exp(-pow((mundo.y - nivel + 0.02) / 0.035, 2.0));
		c *= 1.0 - 0.28 * lodo * (0.5 + 0.5 * ruido(p * 5.0));
	}
	vec3 cf = mix(c, rj, jt);

	// beirada abaulada + peça assentada levemente torta. O chanfro tem 6,5 mm; quando o pixel é maior que isso ele alarga e
	// perde força na mesma conta, senão vira uma trama de riscos soltos.
	vec2 f = fract(g) - 0.5;
	vec2 dm = (0.5 - abs(f)) * peca - junta * 0.5;
	vec2 lb = max(vec2(0.0065), der * peca * 1.8);
	vec2 inc = sign(f) * (1.0 - smoothstep(vec2(0.0), lb, dm)) * 0.50 * (0.0065 / lb) + (h.yz - 0.5) * 2.0 * inclina;
	inc *= perto * (1.0 - jt);
	NORMAL = normalize(NORMAL + U * inc.x + V * inc.y);

	float poca = molhado * smoothstep(0.46, 0.60, mancha(p * 0.55 + 3.0));
	ALBEDO = cf * (1.0 - 0.10 * poca);
	ROUGHNESS = max(0.10, mix(mix(rug + h.z * 0.07 + (1.0 - perto) * 0.05, 0.10, poca), mix(0.85, 0.25, poca), jt));
	SPECULAR = 0.5;
	METALLIC = 0.0;
	if (caustica > 0.0) {
		float al = max(0.0, mundo.y - nivel);
		vec2 q = a.y > 0.7 ? mundo.xz * 1.25 : vec2(p.x * 0.95, mundo.y * 0.62);
		float k = a.y > 0.7 ? 0.75 : 1.0;
		float r = rede(mod(q, TAU) - 250.0) * exp(-al / alcance) * caustica * luz_agua * k;
		EMISSION = cf * r * vec3(0.86, 1.0, 0.96);
	}
}
