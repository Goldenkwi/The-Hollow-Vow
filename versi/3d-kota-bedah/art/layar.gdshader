shader_type canvas_item;
// Warna dikurangi ke 32 tingkat per saluran dengan pola titik 4x4.

uniform float kasar = 1.0;
uniform vec2 ukuran = vec2(640.0, 360.0);

const float POLA[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	ivec2 p = ivec2(UV * ukuran) % 4;
	vec3 d = floor(c * 31.0 + (POLA[p.y * 4 + p.x] + 0.5) / 16.0) / 31.0;
	COLOR = vec4(mix(c, d, kasar), 1.0);
}
