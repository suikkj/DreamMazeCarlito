shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, blend_mix;
// O mesmo vidro visto de dentro do relógio: fosco na borda, limpo no meio, onde alguém passou a manga.
uniform vec3 cor : source_color = vec3(0.42, 0.40, 0.34);
float h1(ivec2 p) { uint x = uint(p.x + 32768) * 1664525u ^ uint(p.y + 32768) * 1013904223u; x ^= x >> 13u; x *= 1274126177u; x ^= x >> 16u; return float(x & 65535u) / 65535.0; }
float rv(vec2 p) { ivec2 i = ivec2(floor(p)); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + ivec2(1, 0)), f.x), mix(h1(i + ivec2(0, 1)), h1(i + ivec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	if (d > 0.985) { discard; }
	float n = rv(UV * 7.0) * 0.55 + rv(UV * 23.0) * 0.45;
	float limpo = smoothstep(0.42, 0.95, length((p - vec2(0.0, 0.42)) * vec2(0.72, 1.0)) + (n - 0.5) * 0.35);
	ALBEDO = cor * (0.7 + 0.5 * n);
	ALPHA = clamp(0.03 + 0.55 * limpo * (0.55 + 0.6 * n), 0.0, 0.8);
}
