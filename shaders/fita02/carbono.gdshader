shader_type canvas_item;
// Página esfregada com papel carbono: onde o papel sobe, o carbono pega mais.
uniform sampler2D relevo : filter_linear;
uniform sampler2D risco : filter_linear;

float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec4 p = texture(TEXTURE, UV);
	float r = texture(risco, UV).r;
	float d = texture(relevo, UV).r;
	float fibra = n(UV * vec2(620.0, 190.0)) * 0.6 + n(UV * vec2(1500.0, 420.0)) * 0.4;
	float traco = 0.5 + 0.5 * n(vec2(UV.x * 90.0 + UV.y * 260.0, UV.y * 40.0));
	float c = r * clamp((0.20 + 0.30 * fibra) * traco + d * 0.74, 0.0, 0.96);
	COLOR = vec4(mix(p.rgb, vec3(0.075, 0.082, 0.150), c), p.a);
}
