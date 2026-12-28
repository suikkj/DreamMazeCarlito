shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Cacho de folhas recortado de ramo.png (sebe, árvore, trepadeira). INSTANCE_CUSTOM: x = mistura de cor, y = fase do vento, z = flor (0/1).
// ramo.png: metade esquerda só folhas, direita com flores. R = tom, G = pétala, B = miolo, A = recorte.
uniform sampler2D ramo : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 cor : source_color = vec4(0.16, 0.30, 0.10, 1.0);
uniform vec4 cor2 : source_color = vec4(0.36, 0.46, 0.16, 1.0);
uniform vec4 flor : source_color = vec4(0.9, 0.6, 0.8, 1.0);
uniform float vento = 0.05;
uniform float luz_atravessa : hint_range(0.0, 1.0) = 0.45;
uniform float rug : hint_range(0.0, 1.0) = 0.62;
varying vec4 v;

void vertex() {
	v = INSTANCE_CUSTOM;
	vec3 m = MODEL_MATRIX[3].xyz;
	float a = sin(TIME * 1.2 + m.x * 0.55 + m.z * 0.75) * 0.6 + sin(TIME * 2.7 + m.y * 1.6 + v.y * 6.283) * 0.4;
	VERTEX += vec3(a, a * 0.35, a * 0.6) * vento * (0.35 + UV.y);
}

void fragment() {
	vec2 uv = clamp(UV, 0.004, 0.996);
	vec4 t = texture(ramo, vec2(uv.x * 0.5 + (v.z > 0.5 ? 0.5 : 0.0), uv.y));
	vec2 dx = dFdx(UV) * 512.0, dy = dFdy(UV) * 512.0;
	float lod = max(0.0, 0.5 * log2(max(dot(dx, dx), dot(dy, dy))));
	ALPHA = t.a * (1.0 + lod * 0.32);               // de longe o recorte não some
	ALPHA_SCISSOR_THRESHOLD = 0.42;
	vec3 folha = mix(cor.rgb, cor2.rgb, clamp(v.x * 0.75 + t.r * 0.35, 0.0, 1.0)) * (0.30 + 1.02 * t.r);
	vec3 petala = flor.rgb * (0.35 + 0.72 * t.r);
	vec3 c = mix(folha, petala, t.g);
	c = mix(c, vec3(0.78, 0.50, 0.05), t.b);
	ALBEDO = c;
	ROUGHNESS = mix(rug, 0.8, t.g);
	SPECULAR = 0.32;
	BACKLIGHT = c * luz_atravessa;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
