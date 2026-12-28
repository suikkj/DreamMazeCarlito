shader_type canvas_item;
// A pedra dos glifos: recolore o traço das casas acesas (iguais) e das pintadas a lápis; anel em volta da escolhida.
uniform vec4 casas[72];                // centro em UV, brilho, pintada
uniform vec4 cores[72] : source_color; // a = 1 na escolhida
uniform int n = 0;
uniform vec2 meia = vec2(0.05, 0.04);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float traco = 1.0 - smoothstep(0.30, 0.56, dot(c.rgb, vec3(0.3333)));
	for (int i = 0; i < n; i++) {
		vec2 d = (UV - casas[i].xy) / meia;
		if (abs(d.x) < 1.0 && abs(d.y) < 1.0) {
			float k = max(casas[i].z, casas[i].w * 0.85);
			c.rgb = mix(c.rgb, cores[i].rgb, traco * k);
			float halo = 1.0 - smoothstep(0.35, 1.0, length(d));
			c.rgb = mix(c.rgb, vec3(1.0, 0.95, 0.72), halo * casas[i].z * 0.45 * (1.0 - traco));
			float r = length(d * vec2(1.0, 1.06)) + 0.03 * sin(atan(d.y, d.x) * 3.0 + 1.0);
			c.rgb = mix(c.rgb, cores[i].rgb, cores[i].a * (1.0 - smoothstep(0.030, 0.065, abs(r - 0.86))) * 0.9);
			break;
		}
	}
	COLOR = c;
}
