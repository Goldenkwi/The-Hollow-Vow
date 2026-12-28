shader_type canvas_item;
render_mode unshaded, blend_disabled;

// Gambar dunia sebelum HUD. Putaran menggeser gambar, gerak maju menyebar dari pusat.
uniform sampler2D dunia : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 geser;
uniform float maju;
uniform bool tinggi;

void fragment() {
	vec2 pusat = SCREEN_UV - vec2(0.5);
	vec2 rentang = geser + pusat * maju;
	// Sisakan pusat yang lebih tajam untuk membaca gerakan lawan.
	rentang *= mix(0.20, 1.0, smoothstep(0.12, 0.49, length(pusat)));
	vec3 c = textureLod(dunia, SCREEN_UV, 0.0).rgb * 2.0;
	for (int i = 1; i <= 4; i++) {
		if (!tinggi && i > 2) { break; }
		vec2 langkah = rentang * float(i) / (tinggi ? 8.0 : 4.0);
		c += textureLod(dunia, SCREEN_UV + langkah, 0.0).rgb;
		c += textureLod(dunia, SCREEN_UV - langkah, 0.0).rgb;
	}
	COLOR = vec4(c / (tinggi ? 10.0 : 6.0), 1.0);
}
