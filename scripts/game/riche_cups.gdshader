shader_type canvas_item;
// 사람 둘레만 남기고 모두 가린다. 노드가 원점에 있어 정점의 자리가 곧 무대의 자리다.
uniform vec2 people[8];
uniform int count = 0;
uniform float lit = 24.0;
varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	for (int i = 0; i < count; i++) {
		if (distance(floor(at) + 0.5, people[i]) < lit) {
			discard;
		}
	}
}
