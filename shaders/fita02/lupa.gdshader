shader_type canvas_item;
// Lente de aumento: mostra a foto ampliada em volta de um ponto, com aro de latão e a curvatura do vidro.
uniform sampler2D foto : source_color, filter_linear_mipmap;
uniform vec2 centro = vec2(0.5);
uniform vec2 raio = vec2(0.1);            // raio da lente em UV da foto (sem aumento)
uniform float vezes = 2.4;

void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float r = length(d);
	if (r > 1.0) discard;
	float curva = 1.0 - 0.10 * smoothstep(0.55, 0.95, r) * r;
	vec2 uv = centro + d * raio / vezes / curva;
	vec3 c = textureLod(foto, uv, 0.0).rgb;
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) c = vec3(0.16, 0.10, 0.07);
	c *= 1.0 - 0.22 * smoothstep(0.62, 0.92, r);
	c += vec3(0.10) * smoothstep(0.30, 0.0, length(d - vec2(-0.45, -0.52)));
	float aro = smoothstep(0.915, 0.930, r);
	float l = 0.5 + 0.5 * dot(normalize(d + 1e-4), normalize(vec2(-0.6, -0.8)));
	vec3 lat = mix(vec3(0.26, 0.17, 0.06), vec3(0.95, 0.78, 0.40), l) * (0.75 + 0.35 * sin((r - 0.93) * 60.0));
	COLOR = vec4(mix(c, lat, aro), 1.0 - smoothstep(0.985, 1.0, r));
}
