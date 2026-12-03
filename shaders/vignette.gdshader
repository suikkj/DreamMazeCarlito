shader_type canvas_item;
// Vinheta de ameaça: quanto mais perto "Ele", mais vermelho e pulsante o quadro.

uniform float threat : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	float d = length(uv - 0.5);
	float edge = smoothstep(0.28, 0.86, d);
	float pulse = 0.82 + 0.18 * sin(TIME * 5.5);
	vec3 col = mix(vec3(0.55, 0.02, 0.02), vec3(0.0), 1.0 - threat);
	float a = edge * threat * 0.62 * pulse;
	COLOR = vec4(col, a);
}
