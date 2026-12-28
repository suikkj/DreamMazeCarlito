shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Touceira de capim de duna e trigo seco: UV.y = 0 na raiz, 1 na ponta. Vento em rajadas; abre em volta de quem passa.
uniform vec3 raiz : source_color = vec3(0.16, 0.15, 0.08);
uniform vec3 ponta : source_color = vec3(0.52, 0.50, 0.28);
uniform float vento = 0.16;
uniform vec3 quem = vec3(0.0, -99.0, 0.0);
varying float tom;
void vertex() {
	vec3 b = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	tom = fract(sin(dot(b.xz, vec2(12.9, 78.2))) * 43758.5);
	float k = UV.y * UV.y;
	float raj = 0.5 + 0.5 * sin(TIME * 0.55 + b.x * 0.10 + b.z * 0.14);
	vec3 w = vec3(sin(TIME * 1.7 + b.x * 0.9 + b.z * 0.7) * 0.4 + 0.7, 0.0, cos(TIME * 1.3 + b.z * 0.8) * 0.35 + 0.25) * vento * (0.35 + raj) * k;
	vec2 f = b.xz - quem.xz;
	float d = length(f);
	float p = smoothstep(1.0, 0.25, d) * step(abs(b.y - quem.y), 2.0);
	w += vec3(f.x, 0.0, f.y) / max(d, 0.05) * p * 0.62 * k;
	w.y -= dot(w.xz, w.xz) * 0.55;
	VERTEX += (inverse(MODEL_MATRIX) * vec4(w, 0.0)).xyz;
	NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), 0.65));
}
void fragment() {
	ALBEDO = mix(raiz, ponta, UV.y) * mix(0.72, 1.22, tom) * (UV.x > 1.5 ? vec3(1.30, 1.12, 0.72) : vec3(1.0));
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
	BACKLIGHT = ponta * 0.35;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
