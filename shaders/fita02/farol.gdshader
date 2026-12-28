shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;
// A lâmina de luz do farol, em tela cheia (o quadro só carrega a posição da lanterna: o facho sai em -Z dele). Cada pixel anda
// pelo raio do olho e soma a luz dentro da cunha |x| < abre·(-z), |y| < alto·(-z), até bater no que estiver na frente.
// Dentro da lâmina a tela inteira clareia.
uniform sampler2D fundo : hint_depth_texture, filter_nearest;
uniform vec3 cor : source_color = vec3(1.0, 0.93, 0.74);
uniform float forca = 1.0;
uniform float abre = 0.079;
uniform float alto = 0.84;
uniform float alcance = 150.0;
varying flat mat4 inv;
float rv(vec3 p) { return 0.5 + 0.22 * sin(p.x * 0.35 + TIME * 0.21) + 0.20 * sin(p.y * 0.62 - TIME * 0.17 + p.z * 0.11) + 0.10 * sin(p.z * 1.3 + p.y * 1.1); }
void vertex() { POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0); inv = inverse(MODEL_MATRIX); }
void fragment() {
	float z = textureLod(fundo, SCREEN_UV, 0.0).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, max(z, 1e-6), 1.0);
	vec3 pv = v.xyz / v.w;
	float t1 = min(length(pv), 400.0);
	vec3 o = (inv * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	vec3 d = normalize((inv * (INV_VIEW_MATRIX * vec4(normalize(pv), 0.0))).xyz);
	float t0 = 0.0;
	vec3 ns[4] = { vec3(1.0, 0.0, abre), vec3(-1.0, 0.0, abre), vec3(0.0, 1.0, alto), vec3(0.0, -1.0, alto) };   // n·p <= 0 é dentro
	for (int i = 0; i < 4; i++) {
		float a = dot(ns[i], d);
		float b = dot(ns[i], o);
		if (abs(a) < 1e-6) { if (b > 0.0) t1 = -1.0; }
		else if (a > 0.0) t1 = min(t1, -b / a);
		else t0 = max(t0, -b / a);
	}
	float s = 0.0;
	if (t1 > t0) {
		float gr = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		float dt = (t1 - t0) / 8.0;
		for (int i = 0; i < 8; i++) {
			vec3 p = o + d * (t0 + (float(i) + gr) * dt);
			float q = -p.z;
			float borda = 1.0 - abs(p.x) / max(q * abre, 0.001);
			s += smoothstep(0.0, 0.45, borda) * (1.0 - smoothstep(alcance * 0.55, alcance, q)) * smoothstep(0.35, 1.2, q) * (6.0 / (6.0 + q)) * rv(p) * dt;
		}
	}
	ALBEDO = cor * forca * min(s, 9.0);
}
