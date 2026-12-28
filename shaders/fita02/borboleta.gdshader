shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
// Duas asas; UV.x vai do corpo (0) à ponta (1). Bate e plana.
uniform sampler2D asa : source_color, filter_linear_mipmap, repeat_disable;
uniform float bate = 9.0;
uniform float fase = 0.0;
uniform float abre = 1.0;                                        // 0 = pousada, fechada
void vertex() {
	float t = TIME * bate + fase, plana = smoothstep(0.35, 0.8, sin(TIME * 0.9 + fase * 1.7));
	float a = mix(1.35, mix(sin(t) * 0.95 + 0.25, 0.20 + 0.06 * sin(t * 0.4), plana), abre), x = abs(VERTEX.x), s = sign(VERTEX.x);
	VERTEX = vec3(s * x * cos(a), VERTEX.y + x * sin(a), VERTEX.z);
	NORMAL = normalize(vec3(-s * sin(a), cos(a), 0.0));
}
void fragment() {
	vec4 c = texture(asa, UV);
	ALBEDO = c.rgb;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 0.55;
	SPECULAR = 0.3;
	BACKLIGHT = c.rgb * 0.35;
}
