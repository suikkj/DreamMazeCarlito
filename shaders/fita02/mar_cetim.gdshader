shader_type spatial;
render_mode diffuse_burley, cull_disabled;
// O mar: um pano de cetim azul costurado em faixas, sacudido pelas pontas. Na beira, uma barra de tule branco faz a espuma.
uniform sampler2D trama : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float beira = 46.0;
uniform float forca = 1.0;
varying vec3 pm;
varying float alto;
float on(vec2 p, float t) {
	float a = sin(p.y * 0.62 + t * 1.15 + 0.9 * sin(p.x * 0.11 + t * 0.23)) * 0.16;
	a += sin(p.y * 1.55 + p.x * 0.24 + t * 1.7 + 1.3 * sin(p.x * 0.19)) * 0.060;
	a += sin(p.x * 0.92 - p.y * 0.35 + t * 0.9) * 0.045;
	a += sin(p.x * 2.7 + p.y * 1.9 - t * 1.4 + 2.0 * sin(p.y * 0.3)) * 0.020;
	return a;
}
void vertex() {
	pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float k = smoothstep(beira - 0.2, beira + 5.0, pm.z) * 0.8 + 0.2;
	float t = TIME;
	float vai = 0.55 * sin(t * 0.55 + pm.x * 0.045) * (1.0 - smoothstep(beira, beira + 7.0, pm.z));
	VERTEX.z += vai;
	pm.z += vai;
	alto = on(pm.xz, t);
	VERTEX.y += alto * k * forca + 0.03;
	pm.y += alto * k * forca;
	vec2 e = vec2(0.08, 0.0);
	NORMAL = normalize(vec3((on(pm.xz - e.xy, t) - on(pm.xz + e.xy, t)) * k * forca, 0.16, (on(pm.xz - e.yx, t) - on(pm.xz + e.yx, t)) * k * forca));
}
void fragment() {
	vec2 p = pm.xz;
	float dist = length(VERTEX);
	// dobra fina do cetim
	float t = TIME;
	vec2 g = vec2(0.0);
	float f1 = p.x * 5.1 + 2.2 * sin(p.y * 0.8 + t * 0.6) + p.y * 1.7;
	float f2 = p.y * 7.3 + 1.7 * sin(p.x * 0.9 - t * 0.5);
	g += vec2(5.1, 1.7) * cos(f1) * 0.010 + vec2(0.0, 7.3) * cos(f2) * 0.006;
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	n = normalize(n - vec3(g.x, 0.0, g.y) * (1.0 - smoothstep(12.0, 40.0, dist)));
	float tr = dot(texture(trama, p * 1.8).rgb, vec3(0.333));
	vec3 c = mix(vec3(0.012, 0.050, 0.115), vec3(0.045, 0.165, 0.255), smoothstep(-0.18, 0.24, alto)) * mix(1.0, tr * 1.8, 0.35);
	// costura a cada 6 m
	float s = abs(fract(p.x / 6.0) - 0.5) * 6.0;
	float cost = 1.0 - smoothstep(0.02, 0.05 + dist * 0.0012, 3.0 - s);
	c *= 1.0 - 0.45 * cost;
	// tule da espuma
	float bb = 1.0 - smoothstep(beira + 0.5, beira + 2.6 + 0.5 * sin(p.x * 0.7) + 0.35 * sin(p.x * 1.9 + 1.0), p.y);
	float furo = smoothstep(0.25, 0.75, sin(p.x * 34.0 + 3.0 * sin(p.y * 3.0)) * sin(p.y * 34.0 + 3.0 * sin(p.x * 2.6)) * 0.5 + 0.6);
	float cr = smoothstep(0.17, 0.25, alto) * (0.35 + 0.65 * furo) * 0.55 * (1.0 - smoothstep(24.0, 60.0, p.y - beira));
	c = mix(c, vec3(0.62, 0.68, 0.68), clamp(bb * (0.45 + 0.55 * furo) + cr, 0.0, 1.0));
	ALBEDO = c;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz) * (FRONT_FACING ? 1.0 : -1.0);
	ROUGHNESS = mix(0.30, 0.85, clamp(bb + cr, 0.0, 1.0));
	SPECULAR = 0.62;
	RIM = 0.55; RIM_TINT = 0.4;
}
