shader_type canvas_item;

uniform float intensidad : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 centro = UV - vec2(0.5);
	float distancia = length(centro);

	float borde = smoothstep(0.18, 0.65, distancia);

	COLOR = vec4(0.0, 0.0, 0.0, borde * intensidad);
}
