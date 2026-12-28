shader_type spatial;
render_mode diffuse_burley;
// Parede ou teto pintado à mão: a pintura (UV) por cima do reboco ou do compensado de verdade (em metros do mundo).
// brilho: luz própria da pintura (o céu do pátio "acende" junto com o quadro de luz).
uniform sampler2D pintura : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D massa : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relevo : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float metros = 2.6;
uniform vec3 tinta : source_color = vec3(1.0);
uniform float brilho : hint_range(0.0, 4.0) = 0.0;
uniform float grao : hint_range(0.0, 1.0) = 0.75;
uniform float rug : hint_range(0.0, 1.0) = 0.82;
uniform vec3 furo = vec3(0.0);                 // x, z, raio de um buraco redondo (a claraboia no céu)
varying vec3 onde;
varying vec3 lado;

void vertex() {
	onde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lado = abs((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	if (furo.z > 0.0 && distance(onde.xz, furo.xy) < furo.z) discard;
	vec2 m = lado.y > 0.6 ? onde.xz : (lado.x > lado.z ? onde.zy : onde.xy);
	m /= metros;
	float l = dot(texture(massa, m).rgb, vec3(0.333)) / max(dot(textureLod(massa, m, 11.0).rgb, vec3(0.333)), 0.05);
	vec3 c = texture(pintura, UV).rgb * tinta;
	ALBEDO = c * mix(1.0, clamp(l, 0.35, 1.5), grao);
	NORMAL_MAP = texture(relevo, m).rgb;
	NORMAL_MAP_DEPTH = 0.8;
	ROUGHNESS = rug;
	SPECULAR = 0.3;
	EMISSION = c * brilho;
}
