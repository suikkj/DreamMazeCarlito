shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// O vidro que ninguém vê no fim do campo: embaça em volta da palma dela e onde a respiração bate. Visto de fora.

uniform float mao : hint_range(0.0, 1.0) = 0.0;
uniform float sopro : hint_range(0.0, 1.0) = 0.0;
uniform vec2 onde_mao = vec2(-0.165, 0.10);      // metros a partir do centro, já do lado de quem vê
uniform vec2 onde_boca = vec2(0.0, -0.09);
uniform vec4 cor : source_color = vec4(0.86, 0.90, 0.92, 1.0);

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.6, -1.6);
	float g = n(p * 46.0) * 0.5 + n(p * 120.0) * 0.3 + n(p * 9.0) * 0.4;
	float dm = length((p - onde_mao) * vec2(1.0, 0.80)) + (g - 0.6) * 0.03;
	float a = smoothstep(0.125, 0.075, dm) * smoothstep(0.02, 0.07, dm) * mao * 0.20;      // só o contorno: a pele aperta e aquece em volta
	float b = smoothstep(0.03 + 0.055 * sopro, 0.0, length((p - onde_boca) * vec2(0.80, 1.0)) + (g - 0.6) * 0.025) * sopro * 0.42;
	float gota = smoothstep(0.80, 0.86, n(p * 190.0)) * (a + b) * 0.5;
	ALBEDO = cor.rgb;
	ALPHA = clamp(a + b + gota, 0.0, 0.55);
}
