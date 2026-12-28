shader_type spatial;
render_mode unshaded;
// Tela de tubo/monitor: imagem, varredura, chuvisco e canal que falha.
uniform sampler2D imagem : source_color, hint_default_black, filter_linear_mipmap;
uniform float brilho = 1.2;
uniform float chuvisco : hint_range(0.0, 1.0) = 0.08;
uniform float falha : hint_range(0.0, 1.0) = 0.05;
uniform vec3 tom : source_color = vec3(1.0);
uniform float linhas = 240.0;
uniform bool mono = false;

float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 uv = UV;
	float q = floor(TIME * 24.0);
	float b = step(1.0 - falha * 0.25, h(vec2(floor(uv.y * 18.0), q)));
	uv.x += b * (h(vec2(q, floor(uv.y * 18.0))) - 0.5) * 0.12;
	vec3 c = texture(imagem, uv).rgb;
	c.r = texture(imagem, uv + vec2(0.002, 0.0)).r;
	if (mono) c = vec3(dot(c, vec3(0.3, 0.6, 0.1)));
	c = mix(c, vec3(h(uv * vec2(380.0, 240.0) + q)), chuvisco);
	c *= 0.82 + 0.18 * sin(uv.y * linhas * 6.283);
	vec2 v = UV * (1.0 - UV);
	c *= pow(clamp(v.x * v.y * 18.0, 0.0, 1.0), 0.25);
	ALBEDO = c * tom * brilho;
}
