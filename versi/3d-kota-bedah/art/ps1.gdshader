shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_back;
// Tampilan ala PS1: letak titik dibulatkan ke petak layar, dan tekstur sedikit meleset.
// Satu tekstur berisi 8x8 sel. UV2.x menyimpan nomor selnya.

uniform sampler2D lembar : source_color, filter_nearest_mipmap, repeat_disable;
uniform float putih = 0.0;
uniform vec3 kilat : source_color = vec3(1.0);
uniform float nyala = 0.0;
uniform float getar = 1.0;
uniform float leleh = 0.35;
uniform vec2 petak = vec2(320.0, 180.0);
// Untuk tokoh: cahaya yang berlebih dilunakkan, supaya wajah dan kain pucat tidak jadi
// bercak putih saat beberapa lampu bertemu.
uniform float lunak = 0.0;

varying vec2 uv_w;
varying float w;
varying flat float sel;

void vertex() {
	vec4 p = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	uv_w = UV * max(p.w, 0.01);
	w = max(p.w, 0.01);
	sel = UV2.x;
	if (getar > 0.0 && p.w > 0.2 && !IN_SHADOW_PASS) {
		vec2 s = p.xy / p.w;
		p.xy = mix(s, floor(s * petak + 0.5) / petak, getar) * p.w;
	}
	POSITION = p;
}

void fragment() {
	vec2 uv = clamp(fract(mix(UV, uv_w / w, leleh)), 0.002, 0.998);
	vec2 asal = vec2(mod(sel + 0.5, 8.0) - 0.5, floor((sel + 0.5) / 8.0));
	vec2 rapat = max(abs(dFdx(UV)), abs(dFdy(UV))) * 128.0;
	float jauh = clamp(floor(log2(max(max(rapat.x, rapat.y), 0.001)) + 0.35), 0.0, 5.0);
	vec3 warna = textureLod(lembar, (floor(asal + 0.25) + uv) / 8.0, jauh).rgb * COLOR.rgb;
	ALBEDO = mix(warna, vec3(0.0), putih);
	EMISSION = mix(warna * nyala * COLOR.a, kilat, putih);
	ROUGHNESS = 1.0;
}

void light() {
	vec3 c = DIFFUSE_LIGHT + clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI;
	float m = max(c.r, max(c.g, c.b));
	float batas = 0.5;
	if (lunak > 0.0 && m > batas) {
		c *= mix(1.0, (batas + (m - batas) * 0.24) / m, lunak);
	}
	DIFFUSE_LIGHT = c;
}
