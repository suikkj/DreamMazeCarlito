shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley, specular_disabled;
// Folha de grama em MultiMesh: cor varia por folha, vento em rajadas que atravessam o campo e a folha se afasta
// de quem pisa. INSTANCE_CUSTOM: x = tom, y = altura relativa, z = fase, w = curvatura.
uniform vec3 raiz : source_color = vec3(0.045, 0.085, 0.025);
uniform vec3 ponta : source_color = vec3(0.30, 0.46, 0.13);
uniform vec3 seca : source_color = vec3(0.52, 0.47, 0.22);
uniform float quanto_seca : hint_range(0.0, 1.0) = 0.22;
uniform float vento : hint_range(0.0, 2.0) = 0.6;
uniform vec2 rumo = vec2(0.8, 0.35);
uniform float sintetica : hint_range(0.0, 1.0) = 0.0;        // 1 = plástico: sem vento, sem luz atravessando
uniform float some_de = 40.0;
uniform float some_ate = 60.0;
uniform vec4 caixa = vec4(0.0, 0.0, 1.0, 1.0);               // x0, z0, largura, profundidade
uniform sampler2D mascara : hint_default_white, repeat_disable, filter_linear;
uniform sampler2D relevo : hint_default_black, repeat_disable, filter_linear;
uniform float relevo_alt = 0.0;
global uniform vec4 f02_pisada;                              // xyz do jogador, w = raio
varying float topo;
varying float tom;

// Aleatório por célula com inteiros: exato. Com fract(sin()) o passe de profundidade e o de cor arredondam diferente
// no Vulkan, discordam sobre onde a folha está e abrem buracos na imagem.
float h1(vec2 p) {
	ivec2 k = ivec2(floor(p)) + 65536;
	uint n = uint(k.x) * 1597334677u ^ uint(k.y) * 3812015801u;
	n = (n ^ (n >> 15u)) * 2246822519u;
	n = (n ^ (n >> 13u)) * 3266489917u;
	n = n ^ (n >> 16u);
	return float(n & 16777215u) / 16777216.0;
}
float rn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	topo = UV.y;
	tom = INSTANCE_CUSTOM.x;
	vec3 base = MODEL_MATRIX[3].xyz;
	vec2 lugar = (base.xz - caixa.xy) / caixa.zw;
	float nasce = textureLod(mascara, lugar, 0.0).r * step(0.0, lugar.x) * step(lugar.x, 1.0) * step(0.0, lugar.y) * step(lugar.y, 1.0);
	float sobe = textureLod(relevo, lugar, 0.0).r * relevo_alt;
	base.y += sobe;
	float k = topo * topo;
	VERTEX.y *= mix(0.6, 1.35, INSTANCE_CUSTOM.y);
	VERTEX.z += k * INSTANCE_CUSTOM.w * VERTEX.y * 0.9;
	float longe = smoothstep(some_ate, some_de, distance(base, CAMERA_POSITION_WORLD));
	VERTEX *= vec3(1.0, longe, 1.0) * step(0.5, nasce);
	vec3 mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	mundo.y += sobe;
	float t = TIME;
	float raj = rn(base.xz * 0.055 - rumo * t * 0.75) * 0.75 + rn(base.xz * 0.19 - rumo * t * 1.3) * 0.25;
	float tr = sin(t * 5.0 + INSTANCE_CUSTOM.z * 6.283 + base.x) * 0.07;
	vec2 emp = rumo * (raj * raj * 1.3 + tr) * vento * (1.0 - sintetica) * k * VERTEX.y;
	vec2 fora = base.xz - f02_pisada.xz;
	float perto = 1.0 - smoothstep(0.0, max(f02_pisada.w, 0.01), length(fora));
	perto *= 1.0 - smoothstep(0.4, 1.2, abs(base.y - f02_pisada.y));
	emp += normalize(fora + 0.001) * perto * k * 0.42 * VERTEX.y * 2.0;
	mundo.xz += emp;
	mundo.y -= length(emp) * 0.45 + perto * k * VERTEX.y * 0.35;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(mundo, 1.0)).xyz;
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(normalize(vec3(emp.x * 0.5, 1.0, emp.y * 0.5) + (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz * 0.35), 0.0)).xyz);
}

void fragment() {
	vec3 c = mix(raiz, ponta * mix(0.72, 1.25, tom), pow(clamp(topo, 0.0, 1.0), 0.8));
	c = mix(c, seca * mix(0.5, 1.0, topo), step(1.0 - quanto_seca, fract(tom * 7.31)) * 0.75);
	ALBEDO = c;
	ROUGHNESS = mix(0.85, 0.45, sintetica);
	BACKLIGHT = c * 0.9 * topo * (1.0 - sintetica);
	AO = mix(0.35, 1.0, topo);
	AO_LIGHT_AFFECT = 0.6;
}
