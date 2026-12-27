shader_type canvas_item;

uniform vec4 hole; // x, y, ширина, высота
varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 p = world_pos - hole.xy;
	if (p.x >= 0.0 && p.y >= 0.0 && p.x <= hole.z && p.y <= hole.w) {
		discard;
	}
}
