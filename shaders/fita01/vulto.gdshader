shader_type spatial;
render_mode cull_back, shadows_disabled;
// Quem só existe na gravação: um vulto escuro. A luz do lugar quase não pega nele, a borda acende um nada e as linhas falham.
instance uniform float vida : hint_range(0.0, 1.0) = 1.0;
varying vec3 w;

float h(vec2 p) {
	uvec2 q = uvec2(ivec2(p) + 4096) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	n ^= n >> 15u;
	return float(n & 0xffffffu) / 16777215.0;
}

void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float l = floor(w.y * 40.0);
	float k = step(0.955, h(vec2(l, floor(TIME * 8.0))));
	VERTEX.x += k * 0.035 * (h(vec2(l + 7.0, floor(TIME * 8.0))) - 0.5);
}

void fragment() {
	float linha = h(vec2(floor(w.y * 120.0), floor(TIME * 12.0)));
	if (linha > 0.985 || linha > vida * 1.02) {
		discard;
	}
	float borda = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	ALBEDO = vec3(0.050, 0.052, 0.060);
	ROUGHNESS = 1.0;
	SPECULAR = 0.08;
	EMISSION = vec3(0.34, 0.42, 0.55) * borda * 0.10 * (0.7 + 0.3 * linha);
}
