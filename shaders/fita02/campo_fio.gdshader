shader_type spatial;
render_mode cull_disabled, diffuse_burley, skip_vertex_transform;
// Tufos de grama que acompanham a câmera: a posição sai do número da instância, então são centenas de milhares sem custo no processador.
#include "campo.gdshaderinc"
uniform int por_lado = 256;
uniform float lado = 14.0;                                       // metros cobertos em volta da câmera
uniform vec4 faixa = vec4(-1.0, 0.0, 5.0, 7.0);                  // nasce de/até, some de/até
uniform float comp = 0.10;
uniform float engrossa = 1.0;
varying float topo;
varying vec3 tom;
void vertex() {
	ivec2 id = ivec2(INSTANCE_ID % por_lado, INSTANCE_ID / por_lado);
	vec2 b = (vec2(id) + vec2(h01(id), h01(id + ivec2(7919, 104)))) * lado / float(por_lado);
	vec2 cam = CAMERA_POSITION_WORLD.xz;
	vec2 q = b + floor((cam - b) / lado + 0.5) * lado;
	float dist = distance(q, cam), s = smoothstep(faixa.x, faixa.y, dist) * (1.0 - smoothstep(faixa.z, faixa.w, dist)) * sobra(q);
	vec3 base = vec3(q.x, altura(q), q.y);
	topo = 0.0; tom = vec3(0.0);
	if ((VIEW_MATRIX * vec4(base, 1.0)).z > 0.5 || s < 0.03) {
		VERTEX = vec3(0.0, 0.0, 9000.0);                         // atrás da câmera ou sumido: nem rasteriza
		NORMAL = vec3(0.0, 0.0, 1.0);
	} else {
		float r1 = h01(id + ivec2(31, 977)), r2 = h01(id + ivec2(613, 41)), an = r1 * TAU, k = VERTEX.y;
		mat2 g = mat2(vec2(cos(an), sin(an)), vec2(-sin(an), cos(an)));
		float a = comp * mix(0.62, 1.30, r2) * mix(0.72, 1.28, rv(q * 0.7 + 2.0)) * s, raj = rajada(q);
		vec2 v = g * VERTEX.xz * engrossa;
		vec2 de = vec2(0.86, 0.51) * (0.16 * vento + 0.95 * raj + 0.20 * sin(f02_tempo * (4.0 + 3.0 * r1) + r2 * 40.0) * (0.25 * vento + raj)) * k * k * a;
		vec2 f = q - f02_pisada.xz;
		float pe = (1.0 - smoothstep(f02_pisada.w * 0.35, f02_pisada.w, length(f))) * step(abs(base.y - f02_pisada.y), 1.0);
		de += normalize(f + vec2(0.001)) * pe * a * 0.9 * k;
		vec3 p = base + vec3(v.x + de.x, k * a * (1.0 - 0.55 * pe) - dot(de, de) / (a * 2.4 + 0.001), v.y + de.y);
		VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
		vec2 nn = g * NORMAL.xz;
		NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(nn.x * 0.34 - de.x * 2.0, 1.0, nn.y * 0.34 - de.y * 2.0)), 0.0)).xyz);
		topo = k;
		tom = cor_do_gramado(q) * mix(0.84, 1.18, r1) * sol_nuvem(q) * (1.0 + raj * 0.22 * k);
	}
}
void fragment() {
	float k = clamp(topo, 0.0, 1.0);
	vec3 c = tom * mix(0.40, 1.24, pow(k, 0.80));
	c = mix(c, c * vec3(1.32, 1.08, 0.70), k * k * 0.45);
	ALBEDO = c;
	BACKLIGHT = c * 0.55 * k;
	ROUGHNESS = 0.72;
	SPECULAR = 0.16 * k;
	if (!FRONT_FACING) NORMAL = -NORMAL;                         // a normal é a do gramado, dos dois lados da folha
}
