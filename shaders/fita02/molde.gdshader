shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
// Por dentro da Crisálida: cresceu em volta de alguém. O que sobrou no meio é uma vaga, e ela tem orelhas pontudas, cabelo comprido e manga bufante.
uniform float luz = 1.0;
uniform float aberta : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D contorno : filter_linear, repeat_disable;
varying vec3 q;

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
// O vão é o contorno dela, medido no modelo (tools/fita02/gerar_molde.py): distância em metros, negativa dentro.
float molde(vec2 p) {
	p = (p - vec2(0.0, 0.63)) / 1.10;
	float v = texture(contorno, clamp(vec2(p.x / 1.20 + 0.5, (2.10 - p.y) / 2.40), 0.002, 0.998)).r * 2.0 - 1.0;
	return sign(v) * v * v * 0.66;
}
void vertex() { q = VERTEX; }
void fragment() {
	vec2 p = q.xy + (vec2(n2(q.xy * 7.0), n2(q.yx * 7.0 + 5.0)) - 0.5) * 0.018;
	float d = molde(p), e = 0.009;
	vec2 g = vec2(molde(p + vec2(e, 0.0)) - d, molde(p + vec2(0.0, e)) - d) / e;
	float an = atan(g.y, g.x), fora = smoothstep(-0.004, 0.010, d);
	float tr = d * 46.0 + n2(vec2(an * 2.6, d * 9.0) + 2.0) * 2.6 + n2(q.xy * 16.0) * 0.9;              // anéis de crescimento em volta do corpo
	float anel = 0.5 + 0.5 * sin(tr), fibra = n2(vec2(an * 34.0, d * 7.0)) * 0.6 + n2(vec2(an * 80.0, d * 16.0)) * 0.4;
	float lab = exp(-pow((d - 0.012) / 0.013, 2.0));                                                       // lábio na beirada
	float pulso = 0.82 + 0.18 * sin(TIME * 0.9 - d * 5.0);
	vec3 mel = mix(vec3(1.0, 0.56, 0.13), vec3(0.72, 0.17, 0.03), smoothstep(0.02, 0.52, d + 0.10 * fibra));
	float br = (0.30 + 0.70 * anel) * (0.45 + 0.75 * fibra) * exp(-max(d, 0.0) * 2.1) * 1.5 + lab * 1.7;
	vec3 vazio = vec3(0.16, 0.035, 0.006) * exp(d * 26.0) + vec3(0.012, 0.003, 0.001);
	ALBEDO = mix(vec3(0.008, 0.003, 0.002), mel * 0.10, fora);
	EMISSION = mix(vazio * 1.6, mel * br, fora) * pulso * luz * mix(1.0, 0.62, aberta);
	vec3 t = normalize((VIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz), b = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	float inc = cos(tr) * 0.32 * fora + (1.0 - smoothstep(0.0, 0.05, abs(d))) * 0.9;
	NORMAL = normalize(NORMAL + (t * g.x + b * g.y) * inc);
	ROUGHNESS = mix(0.30, 0.24, fibra);
	SPECULAR = 0.5;
}
