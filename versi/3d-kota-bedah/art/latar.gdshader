shader_type spatial;
render_mode unshaded, cull_back;
// Malam bersalju di balik jendela. Tidak ada gambar dan tidak ada model jauh: tiap titik
// kaca menarik garis dari mata ke luar, lalu melihat bidang apa saja yang dilewatinya.
// Letaknya dihitung di dunia, jadi kota di luar bergeser wajar saat pemain berjalan dan
// menyambung dari satu jendela ke jendela berikutnya. Yang menaruh kacanya: latar.gd.
//
// UV: meter dari garis tengah jendela, lalu meter dari titik terbawahnya.
// UV2.x: 0 di kusen, 1 di tengah jendela.
// COLOR.r: terang dibagi 1,5. COLOR.g: corak dibagi 8. COLOR.b: nomor jendela dibagi 16.
// Corak: 0 palang biasa, 1 bundar, 2 timah menyilang, 3 dipaku papan, 4 satu petak pecah,
// 5 lubang tanpa kaca, 6 hanya salju yang jatuh.

uniform float getar = 1.0;
uniform vec2 petak = vec2(320.0, 180.0);
// Yang berdiri di antara gedung dan kota: 0 deret rumah, 1 kuburan, 2 lapangan gantungan.
uniform int depan = 0;
uniform vec3 bulan = vec3(0.0, 0.2, -0.98);
uniform vec3 langit_bawah : source_color = vec3(0.39, 0.53, 0.74);
uniform vec3 langit_atas : source_color = vec3(0.17, 0.3, 0.55);
// Tinggi tanah kota, dan tinggi bukit kuburan.
uniform float angkat = 0.0;
uniform float bukit = 2.9;
// Letak palang jendela: tegak dari garis tengah, datar dari titik terbawah. 99: tidak ada.
uniform vec4 tegak = vec4(99.0, 99.0, 99.0, 99.0);
uniform vec4 datar = vec4(99.0, 99.0, 99.0, 99.0);
uniform float palang = 0.03;
uniform float maju = 0.01;
// Letak parit di tanah luar, diukur sepanjang dinding. 999: tidak ada.
uniform float parit = 999.0;
// Hanya di layar pembuka dan penutup: 1 bila jerat tengahnya terisi, 1 bila ada penontonnya.
uniform float terisi = 0.0;
uniform float ramai = 0.0;
// Cakram di langit: 0 bulan, 1 matahari yang baru terbit.
uniform float surya = 0.0;
// Tiang gantungan: letaknya di sepanjang dinding, lalu jauhnya di luar kaca.
uniform vec2 gantung = vec2(1.0, 11.0);

varying vec3 dunia;
varying vec3 keluar;
varying float tepi;

void vertex() {
	dunia = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	keluar = -(MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	tepi = UV2.x;
	// Titik dibulatkan ke petak layar seperti benda lain. Makin miring dilihat, makin besar
	// salah kedalamannya, jadi kacanya didekatkan ke mata di sepanjang garis pandang.
	// Letaknya di layar tidak berubah, dan kaca lama di belakangnya tidak pernah tembus.
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec3 n = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float c = clamp(abs(dot(normalize(v.xyz), n)), 0.05, 1.0);
	v.xyz *= 1.0 - min(0.0006 + 0.0045 * sqrt(1.0 - c * c) / c, 0.03);
	vec4 p = PROJECTION_MATRIX * v;
	if (getar > 0.0 && p.w > 0.2) {
		vec2 s = p.xy / p.w;
		p.xy = mix(s, floor(s * petak + 0.5) / petak, getar) * p.w;
	}
	POSITION = p;
}

// --- Alat bantu ---------------------------------------------------------------------

float acak(vec2 p) {
	vec3 q = fract(p.xyx * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

// Bercak lembut, 0 sampai 1.
float gumpal(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(acak(i), acak(i + vec2(1.0, 0.0)), f.x);
	float b = mix(acak(i + vec2(0.0, 1.0)), acak(i + vec2(1.0, 1.0)), f.x);
	return mix(a, b, f.y);
}

// Jarak ke satu ruas garis.
float ruas(vec2 p, vec2 a, vec2 b) {
	vec2 d = b - a;
	return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0));
}

// Kotak dengan setengah ukuran h. Semua bentuk di bawah ini bernilai negatif di dalamnya.
float kotak(vec2 p, vec2 h) {
	vec2 d = abs(p) - h;
	return max(d.x, d.y);
}

vec2 putar(vec2 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(p.x * c - p.y * s, p.x * s + p.y * c);
}

// Salju yang kena bulan, dan benda gelap. Keduanya mengikuti warna langit tempat itu.
vec3 putih(float k) {
	return mix(langit_bawah, vec3(0.42, 0.55, 0.76), 0.45) * k;
}

vec3 kelam(float k) {
	return (langit_atas * 0.2 + vec3(0.003, 0.004, 0.006)) * k;
}

// --- Yang ada di luar ---------------------------------------------------------------

vec3 langit(vec3 d, float waktu) {
	float naik = clamp(d.y, 0.0, 1.0);
	vec3 w = mix(langit_bawah, langit_atas, smoothstep(0.03, 0.5, naik));
	float jauh = length(cross(d, bulan));
	float searah = step(0.0, dot(d, bulan));
	float pendar = exp(-jauh * 6.0) * searah;
	w += langit_bawah * pendar * 0.9;
	if (searah > 0.5 && jauh < 0.041) {
		vec3 kanan = normalize(cross(bulan, vec3(0.0, 1.0, 0.0)));
		vec2 q = vec2(dot(d, kanan), d.y - bulan.y) / 0.04;
		vec3 muka = vec3(0.95, 0.9, 0.74) * (0.7 + 0.3 * smoothstep(0.35, 0.6, gumpal(q * 1.6 + 7.0)));
		// Matahari polos dan lebih terang dari langit subuh di sekitarnya.
		muka = mix(muka, vec3(1.0, 0.88, 0.62), surya);
		w = mix(muka, w, smoothstep(0.037, 0.041, jauh));
	}
	// Awan salju rendah lewat di depan bulan.
	vec2 a = d.xz / (naik + 0.2);
	float awan = gumpal(a * 1.7 + vec2(waktu * 0.015, 0.0)) * 0.62 + gumpal(a * 4.1 + vec2(0.0, waktu * 0.022)) * 0.38;
	return mix(w, langit_bawah * (0.74 + 0.9 * pendar), smoothstep(0.42, 0.75, awan) * 0.6);
}

// Jasad terbungkus kain yang tergantung. q: meter dari simpul di lehernya.
float jasad(vec2 q) {
	float kepala = length(vec2(q.x - 0.06, (q.y - 0.1) * 0.82)) - 0.125;
	float u = clamp(-q.y / 1.6, 0.0, 1.0);
	float lebar = 0.07 + 0.16 * smoothstep(0.0, 0.13, u) * (1.0 - 0.6 * u);
	return min(kepala, max(abs(q.x) - lebar, max(q.y, -q.y - 1.6)));
}

// Atap rumah kanal: tangga, segitiga, atau lonceng. u: -1 sampai 1 melintang rumah.
float puncak(float u, float jenis) {
	float s = 1.0 - abs(u);
	if (jenis < 0.45) {
		return ceil(s * 5.0) / 5.0;
	}
	if (jenis < 0.75) {
		return s;
	}
	return 0.72 * smoothstep(0.0, 0.5, s) + 0.28 * smoothstep(0.66, 0.92, s);
}

// Sederet rumah. p: meter sepanjang deret, lalu meter dari tanahnya. dekat: 1 bila isinya
// cukup dekat untuk dilihat. px: lebar satu piksel di sana. Hasil: warna, lalu 1 bila kena.
vec4 deret(vec2 p, float benih, vec2 tinggi, float dekat, float waktu, float px) {
	float n = floor(p.x / 4.6);
	float x = p.x - (n + 0.5) * 4.6;
	float h = acak(vec2(n, benih));
	float badan = mix(tinggi.x, tinggi.y, h);
	float atas = badan + 2.1 * puncak(x / 2.3, acak(vec2(n, benih + 3.0)));
	if (h > 0.25 && abs(x - 1.05) < 0.24) {
		atas = max(atas, badan + 1.9);
	}
	if (dekat < 0.5) {
		// Menara gereja, satu tiap 52 m.
		float m = abs(p.x - 52.0 * floor(p.x / 52.0) - 44.0);
		if (m < 1.1) {
			atas = 14.6 - m * 2.9;
		} else if (m < 1.5) {
			atas = 10.4;
		}
	}
	if (p.y > atas) {
		return vec4(0.0, 0.0, 0.0, 0.0);
	}
	if (p.y < 0.25 * gumpal(vec2(p.x * 0.7, benih))) {
		return vec4(putih(0.6), 1.0);
	}
	if (dekat > 0.5 && acak(vec2(n, benih + 8.0)) > 0.5) {
		// Balok kerek di bawah puncak rumah. Kota ini mengerek jasad seperti barang dagangan.
		vec2 g = putar(vec2(x, p.y - badan - 1.1), 0.05 * sin(waktu * 0.9 + n * 2.3));
		if (jasad(g + vec2(0.0, 0.75)) < 0.0) {
			float ikat = step(0.82, fract(g.y * 2.6));
			return vec4(putih((0.3 + 0.35 * smoothstep(-0.16, 0.16, g.x)) * (1.0 - 0.6 * ikat)), 1.0);
		}
		if (g.y < 0.0 && g.y > -0.75 && abs(g.x) < max(0.025, px * 0.5)) {
			return vec4(putih(0.35), 1.0);
		}
		if (kotak(vec2(x, p.y - badan - 1.16), vec2(0.11, 0.1)) < 0.0) {
			return vec4(kelam(0.3), 1.0);
		}
	}
	// Salju di sepanjang tepi atap.
	if (atas - p.y < max(0.16 + 0.12 * gumpal(vec2(p.x * 1.9, benih)), px * 1.2)) {
		return vec4(putih(0.95), 1.0);
	}
	vec3 w = kelam(0.8 + 0.7 * acak(vec2(n, benih + 5.0))) * (0.85 + 0.3 * gumpal(p * vec2(2.0, 5.0)));
	if (dekat < 0.5) {
		// Dari jauh hanya beberapa jendela yang masih menyala.
		vec2 e = vec2(x / 1.5, p.y / 1.8);
		vec2 f = e - floor(e) - 0.5;
		if (p.y < badan && abs(f.x) < 0.16 && abs(f.y) < 0.18 && acak(floor(e) + vec2(n * 5.0, benih)) > 0.94) {
			w = vec3(0.8, 0.46, 0.17);
		}
		return vec4(w, 1.0);
	}
	vec2 r = vec2(floor(x / 1.35 + 0.5), floor((p.y - 0.35) / 1.9));
	vec2 c = vec2(x - r.x * 1.35, p.y - 0.35 - (r.y + 0.55) * 1.9);
	bool ada = abs(r.x) < 1.5 && r.y > -0.5 && (r.y + 1.0) * 1.9 < badan;
	if (p.y > badan) {
		// Jendela loteng, satu utuh, jadi nomor barisnya tetap.
		r = vec2(0.0, 9.0);
		c = vec2(x, (p.y - badan - 0.55) * 1.7);
		ada = true;
	}
	if (ada && kotak(c, vec2(0.34, 0.56)) < 0.0) {
		w = kelam(0.4);
		if (acak(vec2(n * 3.0 + r.x, r.y * 5.0 + benih)) > 0.84) {
			w = vec3(0.78, 0.42, 0.14) * (0.85 + 0.15 * sin(waktu * 2.1 + n));
		}
		if (abs(c.x) < 0.04 || abs(c.y - 0.1) < 0.04) {
			w *= 0.3;
		}
	} else if (ada && abs(c.x) < 0.46 && c.y < -0.56 && c.y > -0.72) {
		w = putih(0.75);
	}
	return vec4(w, 1.0);
}

// Kincir angin yang tetap berputar. p: meter dari kakinya.
float kincir(vec2 p, float waktu) {
	float menara = max(abs(p.x) - 1.5 + p.y * 0.1, max(-p.y, p.y - 8.2));
	float topi = length(vec2(p.x, (p.y - 8.2) * 1.2)) - 0.85;
	vec2 q = putar(p - vec2(0.0, 8.4), waktu * 0.16);
	if (abs(q.x) > abs(q.y)) {
		q = vec2(-q.y, q.x);
	}
	if (q.y < 0.0) {
		q = -q;
	}
	float lengan = min(kotak(q - vec2(0.0, 2.7), vec2(0.1, 2.7)), kotak(q - vec2(0.42, 3.2), vec2(0.34, 2.1)));
	return min(min(menara, topi), lengan);
}

// Kayu tiang gantungan: dua tiang, palang, penopang miring, dan lantai papannya.
float tiang(vec2 p) {
	float a = abs(p.x);
	float d = kotak(vec2(a - 2.35, p.y - 3.3), vec2(0.12, 3.3));
	d = min(d, kotak(vec2(a, p.y - 6.5), vec2(2.75, 0.13)));
	d = min(d, ruas(vec2(a, p.y), vec2(2.35, 5.6), vec2(1.5, 6.5)) - 0.08);
	d = min(d, kotak(vec2(a, p.y - 3.2), vec2(3.2, 0.14)));
	return min(d, kotak(vec2(a - 1.2, p.y - 1.6), vec2(0.1, 1.6)));
}

// Kepala dan bahu orang yang membelakangi kita: bertopi lebar, berkerudung runcing, atau
// tanpa tutup kepala. p: meter sepanjang barisannya, lalu tinggi dari tanah.
float orang(vec2 p, float benih) {
	float n = floor(p.x / 0.74);
	float a = acak(vec2(n, benih + 83.0));
	vec2 q = vec2(p.x - (n + 0.4 + 0.2 * a) * 0.74, p.y - 1.46 - 0.2 * acak(vec2(n, benih + 97.0)));
	float d = max(q.y, abs(q.x) - 0.06 - 0.22 * smoothstep(0.0, 0.2, -q.y));
	d = min(d, length(q * vec2(1.0, 0.8) - vec2(0.0, 0.1)) - 0.11);
	if (a < 0.45) {
		d = min(d, kotak(q - vec2(0.0, 0.2), vec2(0.21, 0.02)));
		return min(d, kotak(q - vec2(0.0, 0.29), vec2(0.1, 0.09)));
	}
	if (a < 0.75) {
		return min(d, max(abs(q.x) + (q.y - 0.36) * 0.5, -q.y));
	}
	return d;
}

float bumi(float x) {
	return bukit + 0.4 * sin(x * 0.33 + 1.7) + 0.16 * sin(x * 0.91 + 0.4);
}

// Salib miring dan batu nisan di punggung bukit.
float nisan(vec2 p) {
	float m = floor(p.x / 2.1);
	float b = acak(vec2(m, 31.0));
	float c = (m + 0.3 + 0.4 * b) * 2.1;
	float t = 1.15 + 0.7 * acak(vec2(m, 47.0));
	vec2 q = putar(p - vec2(c, bumi(c)), (acak(vec2(m, 59.0)) - 0.5) * 0.55);
	if (b > 0.68) {
		// Badannya tegak sampai terbenam di salju, dan hanya kepalanya yang membulat.
		return min(kotak(q - vec2(0.0, 0.18), vec2(0.33, 0.42)), length(q - vec2(0.0, 0.6)) - 0.33);
	}
	return min(kotak(q - vec2(0.0, t * 0.5 - 0.1), vec2(0.085, t * 0.5 + 0.1)), kotak(q - vec2(0.0, t * 0.7), vec2(0.36, 0.075)));
}

// Pohon gundul: tiap cabang membelah dua, makin ke ujung makin pendek dan kurus.
float pohon(vec2 p, float benih, float px) {
	vec2 q = p;
	float d = 100.0;
	float l = 1.7;
	float t = 0.17;
	for (int i = 0; i < 6; i++) {
		d = min(d, ruas(q, vec2(0.0, 0.0), vec2(0.0, l)) - max(t, px * 0.5));
		float a = acak(vec2(benih, float(i) * 3.0));
		q = putar(q - vec2(0.0, l), (a - 0.5) * 0.5);
		q = putar(vec2(abs(q.x), q.y), 0.38 + 0.25 * a);
		l *= 0.74;
		t *= 0.6;
	}
	return d;
}

// Papan miring yang dipaku dari luar. Hasil: 0 bukan papan, 1 kayu, 2 salju di atasnya.
float papan(vec2 p, float y, float a) {
	vec2 q = putar(p - vec2(0.0, y), -a);
	if (abs(q.y) > 0.17 || abs(q.x) > 1.3) {
		return 0.0;
	}
	return (q.y > 0.13) ? 2.0 : 1.0;
}

// Selapis salju jatuh. p: meter di bidangnya, lebar: jarak antarbutir. Hasil 0 sampai 1.
float serpih(vec2 p, float lebar, float jari, float laju, float benih, float waktu, float px) {
	vec2 q = p + vec2(waktu * 0.28 + 0.2 * sin(waktu * 0.31 + benih), waktu * laju);
	vec2 k = floor(q / lebar);
	float a = acak(k + benih);
	float b = acak(k.yx + benih + 23.0);
	if (a > 0.66) {
		return 0.0;
	}
	vec2 c = vec2(a / 0.66 - 0.5, b - 0.5) * 0.66;
	c.x += 0.12 * sin(waktu * (0.9 + b) + a * 30.0);
	float r = jari * (0.6 + 0.8 * b);
	// Butir yang lebih kecil dari satu piksel dibesarkan dan diredupkan, supaya tidak berkedip.
	float besar = max(r, px * 0.6);
	float d = length(q - (k + 0.5 + c) * lebar);
	return (1.0 - smoothstep(besar * 0.5, besar, d)) * min(1.0, 1.6 * r * r / (besar * besar));
}

void fragment() {
	vec3 mata = INV_VIEW_MATRIX[3].xyz;
	vec3 luar = normalize(keluar);
	vec3 samping = normalize(cross(luar, vec3(0.0, 1.0, 0.0)));
	vec3 ke = normalize(dunia - mata);
	float tembus = max(dot(ke, luar), 0.08);
	int corak = int(COLOR.g * 8.0 + 0.5);
	float nomor = floor(COLOR.b * 16.0 + 0.5);
	// Satu piksel di layar 360 baris kira-kira 0,0031 radian.
	float titik = length(dunia - mata) * 0.0031;
	vec3 w = vec3(0.0, 0.0, 0.0);
	float garis = 99.0;
	float batas = palang;
	float lubang = 0.0;

	if (corak < 5) {
		// Palang dilihat di bidangnya sendiri, sedikit di depan kaca.
		vec2 b = UV - vec2(dot(ke, samping), ke.y) * (maju / tembus);
		vec2 id = vec2(0.0, 0.0);
		if (corak == 1) {
			vec2 q = b - vec2(0.0, 1.12);
			float s = atan(q.y, q.x) / (PI * 0.25) + 8.0;
			float f = fract(s) * PI * 0.25;
			garis = length(q) * min(sin(f), sin(PI * 0.25 - f));
			batas = 0.04;
			id = vec2(floor(s), 5.0);
		} else if (corak == 2) {
			vec2 g = vec2(b.y - 0.78 - b.x, b.y - 0.78 + b.x) / 0.42;
			vec2 f = abs(fract(g + 0.5) - 0.5) * 0.297;
			garis = min(min(f.x, f.y), max(abs(b.x) - 0.021, 0.0));
			batas = 0.014;
			id = floor(g);
			lubang = step(min(abs(UV.x - 0.42) + abs(UV.y - 0.78), abs(UV.x + 0.21) + abs(UV.y - 1.41)), 0.19);
		} else {
			vec4 x = abs(vec4(b.x, b.x, b.x, b.x) - tegak);
			vec4 y = abs(vec4(b.y, b.y, b.y, b.y) - datar);
			garis = min(min(min(x.x, x.y), min(x.z, x.w)), min(min(y.x, y.y), min(y.z, y.w)));
			id = vec2(step(tegak.x, UV.x) + step(tegak.y, UV.x), step(datar.x, UV.y) + step(datar.y, UV.y) + step(datar.z, UV.y) + step(datar.w, UV.y));
			if (corak == 4 && UV.x > tegak.y + 0.02 && UV.y > datar.y + 0.04) {
				lubang = step(UV.y, datar.y + 0.36 + 0.34 * abs(fract(UV.x * 3.1 + 0.2) * 2.0 - 1.0));
			}
		}
		// Kaca tua: tiap petak membelokkan pandangan sedikit berbeda.
		float bias_x = acak(id + nomor * 7.0) - 0.5 + 0.12 * sin(UV.y * 17.0 + nomor);
		float bias_y = acak(id.yx + nomor * 3.0 + 9.0) - 0.5;
		ke = normalize(ke + (samping * bias_x * 0.03 + vec3(0.0, bias_y * 0.02, 0.0)) * (1.0 - lubang));
		tembus = max(dot(ke, luar), 0.08);
	}

	if (corak < 6) {
		w = langit(ke, TIME);
		// Kota jauh: deret rumah, menara, dan kincir yang setengah tenggelam di udara malam.
		vec3 h = dunia + ke * (34.0 / tembus);
		vec2 p = vec2(dot(h, samping), h.y - angkat);
		float px = length(h - mata) * 0.0031;
		if (kincir(vec2(p.x - 5.0 - 52.0 * floor((p.x - 5.0) / 52.0 + 0.5), p.y), TIME) < 0.0) {
			w = mix(kelam(1.0), langit_bawah, 0.4);
		}
		vec4 r = deret(p, 11.0, vec2(4.6, 7.0), 0.0, TIME, px);
		w = mix(w, mix(r.rgb, langit_bawah, 0.38), r.a);

		if (depan == 0) {
			h = dunia + ke * (16.0 / tembus);
			px = length(h - mata) * 0.0031;
			r = deret(vec2(dot(h, samping), h.y - angkat), 29.0, vec2(2.6, 4.4), 1.0, TIME, px);
			w = mix(w, mix(r.rgb, langit_bawah, 0.08), r.a);
		}

		if (depan == 1) {
			h = dunia + ke * (9.0 / tembus);
			px = length(h - mata) * 0.0031;
			p = vec2(dot(h, samping), h.y);
			float n = floor(p.x / 8.5);
			float a = acak(vec2(n, 71.0));
			float c = (n + 0.32 + 0.36 * a) * 8.5;
			if (a > 0.2 && pohon(p - vec2(c, bumi(c) - 0.15), n, px) < 0.0) {
				w = kelam(0.7);
			}
			if (nisan(p) < 0.0) {
				w = (nisan(p + vec2(0.0, max(0.1, px * 1.2))) > 0.0) ? putih(0.95) : kelam(0.6);
			}
			float d = bumi(p.x) - p.y;
			if (d > 0.0) {
				w = putih((0.92 - 0.45 * smoothstep(0.0, 1.8, d)) * (0.86 + 0.24 * gumpal(p * vec2(0.8, 2.6))));
			}
			// Lentera yang ditinggalkan di kaki satu makam: rangka besi, gagang, kaca menyala.
			float k = 19.0 * floor(p.x / 19.0) + 6.2;
			vec2 l = vec2(p.x - k, p.y - bumi(k) - 0.17);
			w += vec3(0.55, 0.26, 0.07) * exp(-length(l) * 2.2) * (0.8 + 0.2 * sin(TIME * 7.0));
			if (min(kotak(l, vec2(0.13, 0.2)), abs(length(l - vec2(0.0, 0.28)) - 0.08) - max(0.016, px * 0.45)) < 0.0) {
				w = kelam(0.4);
			}
			if (kotak(l, vec2(max(0.075, px * 0.7), max(0.12, px * 0.9))) < 0.0) {
				w = vec3(1.0, 0.72, 0.34);
			}
			// Menatap ke bawah: tanah di kaki dinding, dan parit yang keluar dari gedung.
			float s = -dunia.y / min(ke.y, -0.0001);
			if (ke.y < -0.002 && s * tembus < 9.0) {
				vec3 g = dunia + ke * s;
				vec2 u = vec2(dot(g, samping), dot(g, luar));
				w = putih(0.5 + 0.35 * gumpal(u * 1.9));
				float air = abs(u.x - parit + 0.3 * sin(u.y * 0.6));
				if (air < 0.5) {
					w = mix(kelam(0.8), putih(0.8), step(0.8, gumpal(vec2(u.x * 5.0, u.y * 2.0 - TIME * 1.2))));
				} else if (air < 0.62) {
					w *= 0.6;
				}
			}
		}

		if (depan == 2) {
			// Lapangan gantungan di halaman. Jerat yang di tengah kosong: itu miliknya.
			h = dunia + ke * (gantung.y / tembus);
			px = length(h - mata) * 0.0031;
			float n = floor((dot(h, samping) - gantung.x) / 26.0 + 0.5);
			float o = gantung.x + 26.0 * n;
			p = vec2(dot(h, samping) - o, h.y);
			// Letak cakram langit di bidang tiangnya. Jasad di kiri dan kanannya sama-sama
			// terang di sisi yang menghadap ke sana. Bila cakramnya di belakang kita: kanan.
			float b = dot(bulan, luar);
			float m = (b > 0.05) ? dot(mata, samping) + dot(bulan, samping) / b * dot(h - mata, luar) - o : 99.0;
			for (int i = 0; i < 3; i++) {
				float j = float(i) - 1.0;
				vec2 q = putar(p - vec2(j * 1.45, 6.4), 0.05 * sin(TIME * (0.8 + 0.1 * j) + j * 2.0 + n));
				float t = (i == 1) ? 1.2 : 0.9;
				float tali = kotak(q + vec2(0.0, t * 0.5), vec2(max(0.024, px * 0.5), t * 0.5));
				if (i == 1 && terisi < 0.5) {
					tali = min(tali, abs(length((q + vec2(0.0, t + 0.2)) * vec2(1.4, 1.0)) - 0.2) - max(0.03, px * 0.5));
				} else if (jasad(q + vec2(0.0, t)) < 0.0) {
					w = (jasad(q + vec2((m > j * 1.45) ? 0.07 : -0.07, t)) > 0.0) ? putih(0.6) : kelam(0.7);
				}
				if (tali < 0.0) {
					w = kelam(0.5);
				}
			}
			if (tiang(p) < 0.0) {
				w = (tiang(p + vec2(0.0, max(0.12, px * 1.2))) > 0.0) ? putih(0.95) : kelam(0.55);
			}
			// Gagak yang menunggu di atas palangnya.
			if (min(length((p - vec2(0.74, 6.78)) * vec2(0.7, 1.25)) - 0.13, length(p - vec2(0.9, 6.9)) - 0.075) < 0.0) {
				w = kelam(0.3);
			}
			if (p.y < 1.1 + 0.2 * sin(p.x * 0.7) + 0.2 * gumpal(vec2(p.x * 1.3, n))) {
				w = putih(0.55 + 0.25 * gumpal(p * vec2(0.9, 2.2)));
			}
			if (ramai > 0.5) {
				// Dua baris penonton, dilihat dari tengah kerumunannya.
				for (int i = 0; i < 2; i++) {
					float j = float(i);
					h = dunia + ke * ((4.2 - 1.9 * j) / tembus);
					px = length(h - mata) * 0.0031;
					p = vec2(dot(h, samping), h.y);
					if (orang(p, j) < 0.0) {
						w = (orang(p + vec2(0.0, max(0.035, px * 1.2)), j) > 0.0) ? putih(0.6) : kelam(0.75 - 0.4 * j);
					}
				}
			}
		}
	}

	// Tiga lapis salju: yang jauh pelan dan rapat, yang dekat besar dan jarang.
	float turun = 0.0;
	for (int i = 0; i < 3; i++) {
		float j = float(i);
		vec3 g = dunia + ke * ((8.0 - 3.4 * j) / tembus);
		turun = max(turun, serpih(vec2(dot(g, samping), g.y), 1.5 - 0.55 * j, 0.034 - 0.0095 * j, 1.05 - 0.1 * j, 37.0 * j + 3.0, TIME, length(g - mata) * 0.0031));
	}
	if (corak == 6) {
		if (turun < 0.35) {
			discard;
		}
		w = vec3(0.52, 0.65, 0.88);
	} else {
		w = mix(w, putih(1.35), turun);
	}

	if (corak < 5) {
		float n = gumpal(UV * 8.0 + nomor * 11.0);
		if (corak == 3) {
			// Dipaku papan dari luar: kota mengurung gedung ini.
			float k = max(papan(UV, datar.x + 0.3, 0.34), max(papan(UV, datar.z - 0.15, -0.22), papan(UV, datar.w - 0.05, 0.12)));
			if (k > 1.5) {
				w = putih(0.8);
			} else if (k > 0.5) {
				w = kelam(0.5) * (0.7 + 0.6 * gumpal(UV * vec2(3.0, 26.0)));
			}
		}
		// Embun beku merambat dari kusen dan palang. Petak yang kacanya hilang tetap gelap.
		float beku = 1.0 - smoothstep(0.0, 0.3, tepi + (n - 0.5) * 0.3);
		beku = max(beku, (1.0 - smoothstep(0.0, 0.09, garis)) * n * 0.8);
		w = mix(w, putih(0.5 + 0.4 * n), beku * 0.55 * (1.0 - lubang));
		w *= 1.0 - 0.45 * lubang;
		// Salju menumpuk di ambang luar dan di atas tiap palang datar.
		if (UV.y < 0.06 + 0.07 * gumpal(vec2(UV.x * 3.2 + nomor * 5.0, 2.0))) {
			w = putih(0.9);
		}
		if (corak == 0 || corak > 2) {
			vec4 y = vec4(UV.y, UV.y, UV.y, UV.y) - datar;
			float tebal = palang + 0.02 + 0.03 * n;
			if ((y.x > 0.0 && y.x < tebal) || (y.y > 0.0 && y.y < tebal) || (y.z > 0.0 && y.z < tebal) || (y.w > 0.0 && y.w < tebal)) {
				w = putih(0.85);
			}
		}
		float tutup = clamp((batas - garis) / titik + 0.5, 0.0, 1.0) - clamp((-batas - garis) / titik + 0.5, 0.0, 1.0);
		w = mix(w, vec3(0.01, 0.011, 0.015), tutup);
	}
	ALBEDO = w * (COLOR.r * 1.5);
}
