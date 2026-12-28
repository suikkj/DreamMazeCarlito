shader_type spatial;
render_mode cull_disabled, diffuse_burley, skip_vertex_transform;
// Grama sintética em camadas. O chão (INSTANCE_CUSTOM.x = 0) é um plano comum; as outras camadas são planos que
// acompanham a câmera e guardam só o miolo de cada fio, cada vez mais fino. De longe tudo vira a cor média.
uniform vec3 cor : source_color = vec3(0.16, 0.34, 0.10);
uniform vec3 cor2 : source_color = vec3(0.40, 0.62, 0.24);
uniform float alt = 0.030;                      // altura do fio, em metros
uniform float fio = 0.010;                      // um fio a cada tantos metros
uniform float some = 7.5;                       // até onde as camadas aparecem
uniform float rolo_m = 2.0;                     // largura do rolo: cada um tem o fio penteado para um lado
uniform float base = 0.0;
uniform vec4 caixa = vec4(0.0, 0.0, 1.0, 1.0);  // x0, z0, largura, profundidade
uniform sampler2D mascara : hint_default_white, repeat_disable, filter_linear;     // 1 = fio inteiro, 0,4 = gasto, 0 = sem grama
varying vec3 onde;
varying float camada;

// Aleatório por célula com inteiros: exato. Com fract(sin()) o passe de profundidade e o de cor arredondam diferente
// no Vulkan, discordam sobre onde a folha está e abrem buracos na imagem.
float h(vec2 p) {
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
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	camada = INSTANCE_CUSTOM.x;
	onde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (camada > 0.0) {
		vec2 q = clamp(CAMERA_POSITION_WORLD.xz + VERTEX.xz, caixa.xy, caixa.xy + caixa.zw);
		onde = vec3(q.x, base + camada * alt, q.y);
	}
	VERTEX = (VIEW_MATRIX * vec4(onde, 1.0)).xyz;
	NORMAL = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
}

void fragment() {
	float dist = distance(onde, CAMERA_POSITION_WORLD);
	float perto = 1.0 - smoothstep(some * 0.45, some * 0.96, dist);
	float vivo = texture(mascara, (onde.xz - caixa.xy) / caixa.zw).r;
	float faixa = floor(onde.x / rolo_m);
	float lado = h(vec2(faixa, 377.0));
	vec2 pente = vec2(lado - 0.5, 0.55) * 1.5 + (vec2(rn(onde.xz * 5.0), rn(onde.xz * 5.0 + 411.0)) - 0.5) * 2.6;
	vec2 p = onde.xz / fio - pente * camada * camada * 1.7;
	vec2 c = floor(p);
	float tufo = h(c);
	float mancha = rn(onde.xz * 0.9) * 0.5 + rn(onde.xz * 3.1) * 0.5;
	float rel = camada;
	if (camada > 0.0) {
		float topo = (0.52 + 0.48 * h(c + vec2(977.0, 131.0))) * perto * vivo * (0.80 + 0.35 * mancha);
		vec2 l = fract(p) - 0.5 - (vec2(h(c + vec2(419.0, 733.0)), h(c + vec2(1553.0, 89.0))) - 0.5) * 0.35;
		if (camada > topo || length(l) > mix(0.70, 0.32, camada / max(topo, 0.01))) discard;
		rel = mix(clamp(camada / max(topo, 0.01), 0.0, 1.0), camada, perto);          // de longe o fio é baixo, mas a ponta continua clara
	}
	float nitido = 1.0 - smoothstep(0.35, 1.3, max(fwidth(onde.x), fwidth(onde.z)) / fio);
	float tom = mix(0.5, tufo, nitido);
	vec3 fundo = cor * 0.95;
	vec3 media = mix(cor, cor2, 0.42 + 0.20 * (tom - 0.5));
	vec3 folha = mix(cor * 0.92, cor2 * 1.02, pow(max(rel, 0.0), 0.70)) * (0.80 + 0.40 * tom);
	vec3 a = camada > 0.0 ? folha : mix(media, fundo, smoothstep(0.55, 1.0, perto) * vivo);
	a *= 0.90 + 0.16 * lado;                                                   // cada rolo reflete de um jeito
	a *= 0.86 + 0.28 * mancha;
	a = mix(mix(a, vec3(0.42, 0.44, 0.24), 0.50), a, smoothstep(0.15, 0.85, vivo));  // gasto: aparece a trama
	float emenda = abs(fract(onde.x / rolo_m) - 0.5) * 2.0;
	float larg = max(0.010, fwidth(onde.x) * 1.2) / rolo_m * 2.0;
	a *= 1.0 - 0.42 * smoothstep(1.0 - larg, 1.0, emenda) * clamp(0.030 / max(fwidth(onde.x) * 2.0, 0.010), 0.0, 1.0);
	ALBEDO = a;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3((lado - 0.5) * 0.30, 1.0, 0.16)), 0.0)).xyz);
	ROUGHNESS = 0.60;
	SPECULAR = 0.28;
	AO = camada > 0.0 ? mix(0.72, 1.0, rel) : mix(1.0, 0.72, smoothstep(0.55, 1.0, perto) * vivo);
	AO_LIGHT_AFFECT = 0.35;
}
