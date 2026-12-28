extends Node3D
## Ruang Toples dan Bangsal. Lorong rak toples yang menyala, satu toples setinggi orang yang
## pecah dari dalam, lalu bangsal panjang dengan dua deret ranjang di bawah kubah kayu.
## Letaknya diambil dari denah di sim/tempat/bangsal.gd.
## Alpha warna titik berarti menyala sendiri, jadi 0 untuk benda biasa.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Noda := preload("res://versi/3d-kota-bedah/scripts/view/noda.gd")
const D := preload("res://versi/3d-kota-bedah/scripts/sim/tempat/bangsal.gd")

## Sel tekstur milik tempat ini, lihat tools/art/bedah/sel/bangsal.mjs.
const TOPLES: int = 52
const PLESTER: int = 53
const KASA: int = 54
const LACI: int = 55
const UBIN: int = 56
const KERTAS: int = 57
## Papan berserat memanjang dari galeri. Papan pertamanya tanpa sambungan ujung.
const PAPAN: int = 49

const BIASA: Color = Color(1, 1, 1, 0)
const KAYU: Color = Color(0.86, 0.8, 0.76, 0)
const KAYU_TUA: Color = Color(0.56, 0.52, 0.52, 0)
const BESI: Color = Color(0.27, 0.29, 0.33, 0)
const KUNINGAN: Color = Color(0.66, 0.47, 0.19, 0)
const API: Color = Color(1.0, 0.76, 0.38, 1.0)
const BULAN: Color = Color(0.6, 0.76, 0.92, 0.9)
const LENDIR: Color = Color(0.36, 0.018, 0.03, 0.1)
const LENDIR_TUA: Color = Color(0.2, 0.03, 0.035, 0.02)
const KILAP: Color = Color(0.95, 0.38, 0.34, 0.35)
## Warna cairan pengawet: hijau, kuning kunyit, hijau laut, karat, bening keruh, hijau tua.
const CAIRAN: Array[Color] = [Color(0.66, 0.88, 0.3), Color(1.0, 0.68, 0.24), Color(0.4, 0.8, 0.7), Color(0.92, 0.44, 0.24), Color(0.86, 0.88, 0.74), Color(0.42, 0.62, 0.26)]
## Laci rak yang tertarik keluar: [sisi, ruas, kolom, baris, sejauh apa].
const LACI_BUKA: Array = [[-1.0, 1, 1, 0, 0.3], [-1.0, 2, 0, 1, 0.2], [1.0, 1, 0, 0, 0.24], [1.0, 3, 1, 1, 0.32], [1.0, 5, 0, 0, 0.2], [-1.0, 4, 1, 0, 0.24]]
## Papan rak yang sudah dijarah: ruas * 10 + baris, dan 100 lebih untuk sisi kanan.
const PAPAN_KOSONG: Array = [2, 13, 31, 102, 124, 133, 151]
## Arah sinar bulan: masuk dari jendela di sisi kanan.
const SINAR: Vector3 = Vector3(-0.8, -0.58, -0.17)
## Jendela yang ditutup papan sejak karantina: [sisi, ruas].
const DIPAPAN: Array = [[1.0, 2], [1.0, 6], [-1.0, 3], [-1.0, 5], [-1.0, 0]]
## Ranjang yang tiangnya digantungi lentera menyala: [sisi, ruas].
const BERLENTERA: Array = [[-1.0, 0], [1.0, 1], [-1.0, 4], [1.0, 6]]

const KODE_KASA: String = "shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled, blend_mix, depth_draw_never;
uniform sampler2D lembar : source_color, filter_nearest_mipmap, repeat_disable;
uniform float pekat = 0.9;
uniform float goyang = 1.0;
uniform float waktu = 0.0;
uniform vec2 petak = vec2(320.0, 180.0);
varying flat float sel;
void vertex() {
	float b = clamp((2.0 - VERTEX.y) / 1.8, 0.0, 1.0) * goyang;
	VERTEX.x += sin(waktu * 1.1 + VERTEX.z * 2.3) * 0.035 * b * b;
	VERTEX.z += sin(waktu * 0.8 + VERTEX.x * 3.1) * 0.03 * b * b;
	vec4 p = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	sel = UV2.x;
	if (p.w > 0.2) { vec2 s = p.xy / p.w; p.xy = floor(s * petak + 0.5) / petak * p.w; }
	POSITION = p;
}
void fragment() {
	vec2 uv = clamp(fract(UV), 0.002, 0.998);
	vec2 asal = vec2(mod(sel + 0.5, 8.0) - 0.5, floor((sel + 0.5) / 8.0));
	vec2 rapat = max(abs(dFdx(UV)), abs(dFdy(UV))) * 128.0;
	float jauh = clamp(floor(log2(max(max(rapat.x, rapat.y), 0.001)) + 0.35), 0.0, 5.0);
	vec3 w = textureLod(lembar, (floor(asal + 0.25) + uv) / 8.0, jauh).rgb * COLOR.rgb;
	ALBEDO = w;
	BACKLIGHT = w * 0.7;
	EMISSION = w * COLOR.a;
	ALPHA = pekat;
	ROUGHNESS = 1.0;
}"
const KODE_BERKAS: String = "shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
void fragment() { ALBEDO = COLOR.rgb; ALPHA = COLOR.a; }"
const KODE_HALO: String = "shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
void vertex() { VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz + vec3(UV, 0.12); NORMAL = vec3(0.0, 0.0, 1.0); }
void fragment() { ALBEDO = COLOR.rgb; ALPHA = COLOR.a; }"

var bahan: ShaderMaterial = null
var _kasa: ShaderMaterial = null
var _kaca: ShaderMaterial = null
var _sosok: ShaderMaterial = null
var _daun: Array[Node3D] = []
var _palang: Node3D = null
## [lampu, energi dasar, irama]
var _lampu: Array = []
## [letak, jari-jari, warna]
var _halo: Array = []


static func v3(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


static func kali(c: Color, k: float) -> Color:
	return Color(c.r * k, c.g * k, c.b * k, c.a)


static func nyala(c: Color, e: float) -> Color:
	return Color(c.r, c.g, c.b, e)


static func acak(n: int) -> float:
	return fposmod(sin(float(n) * 12.9898 + 4.1) * 43758.5453, 1.0)


## Terang gelap yang bergelombang pelan, supaya ulangan tekstur tidak terlihat.
static func gumpal(p: Vector3) -> float:
	return 0.5 + 0.25 * sin(p.x * 1.31 + p.z * 0.77 + p.y * 0.6) + 0.25 * sin(p.z * 1.13 - p.y * 1.9 + p.x * 0.41 + 2.0)


func siapkan() -> void:
	bahan = Adonan.bahan(0.0, 1.0)
	_kasa = _bahan_tembus(0.9, 1.0)
	_kaca = _bahan_tembus(0.45, 0.0)
	_sosok = _bahan_tembus(0.62, 1.0)
	_lorong()
	_toples_besar()
	for k: int in 3:
		_cangkang(k)
	_tembok_depan()
	_tembok_ujung()
	_bayangan()
	for s: float in [-1.0, 1.0]:
		for k: int in 3:
			_deret(s, k)
	_perawat()
	_tengah()
	_sudut_penggali()
	_pintu()
	_jejak()
	_cahaya()


func perbarui(t: float) -> void:
	for l: Array in _lampu:
		var r: float = float(l[2])
		(l[0] as OmniLight3D).light_energy = float(l[1]) * (1.0 + 0.07 * sin(t * 9.0 + r) + 0.05 * sin(t * 23.0 + r * 2.7))
	for b: ShaderMaterial in [_kasa, _sosok]:
		b.set_shader_parameter("waktu", t)
	for b: ShaderMaterial in [_kasa, _sosok, _kaca]:
		b.set_shader_parameter("petak", bahan.get_shader_parameter("petak"))


## Palangnya terangkat dulu, lalu dua daun pintu membuka menjauhi pemain.
func buka_pintu(u: float) -> void:
	_palang.rotation.z = smoothstep(0.0, 0.4, u) * 1.5
	for i: int in 2:
		_daun[i].rotation.y = smoothstep(0.3, 1.0, u) * 1.5 * (1.0 if i == 0 else -1.0)


# ------------------------------------------------------------------ alat bersama

## Semua kayu di ruangan ini berserat memanjang, tanpa sambungan melintang.
static func _adonan() -> Adonan:
	var a: Adonan = Adonan.new()
	a.serat = true
	return a


func _bahan_tembus(pekat: float, goyang: float) -> ShaderMaterial:
	var b: ShaderMaterial = ShaderMaterial.new()
	b.shader = Shader.new()
	b.shader.code = KODE_KASA
	b.set_shader_parameter("lembar", Adonan.lembar())
	b.set_shader_parameter("pekat", pekat)
	b.set_shader_parameter("goyang", goyang)
	b.set_shader_parameter("petak", Vector2(320, 180))
	return b


func _pasang(a: Adonan, bayang: bool = true, b: Material = null, induk: Node3D = null) -> MeshInstance3D:
	if a.banyak() == 0:
		return null
	var m: MeshInstance3D = MeshInstance3D.new()
	m.mesh = a.jadi()
	m.material_override = b if b != null else bahan
	if not bayang:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(induk if induk != null else self).add_child(m)
	return m


## Bidang yang dipecah jadi petak, dengan warna yang dihitung di tiap titik.
func _bidang(a: Adonan, o: Vector3, u: Vector3, v: Vector3, nu: int, nv: int, luar: Vector3, w: Callable) -> void:
	for i: int in nu:
		for j: int in nv:
			var p: Array[Vector3] = []
			for k: Vector2 in [Vector2(i, j), Vector2(i + 1, j), Vector2(i + 1, j + 1), Vector2(i, j + 1)]:
				p.append(o + u * (k.x / float(nu)) + v * (k.y / float(nv)))
			a.segiempat(p[0], p[1], p[2], p[3], luar, w.call(p[0]), w.call(p[1]), w.call(p[2]), w.call(p[3]))


## Menempel satu gambar dari sel kertas. petak: kolom dan baris di dalam sel 2x2.
func _gambar(a: Adonan, c: Vector3, kanan: Vector3, atas: Vector3, petak: Vector2, w: Color, sel: int = KERTAS, bagi: float = 2.0) -> void:
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3:
		var d: Vector3 = p - c
		var u: float = 0.5 + 0.5 * d.dot(kanan) / kanan.length_squared()
		var v: float = 0.5 - 0.5 * d.dot(atas) / atas.length_squared()
		return Vector3((petak.x + clampf(u, 0.015, 0.985)) / bagi, (petak.y + clampf(v, 0.015, 0.985)) / bagi, float(sel))
	a.segiempat(c - kanan - atas, c + kanan - atas, c + kanan + atas, c - kanan + atas, kanan.cross(atas), kali(w, 0.8), kali(w, 0.8), w, w)
	a.uv_khusus = Callable()


## Bercak bersudut di bidang apa saja. n: arah bidang.
func _bercak(a: Adonan, c: Vector3, kanan: Vector3, atas: Vector3, benih: int, sisi: int = 8, tepi: float = 0.75) -> void:
	var n: Vector3 = kanan.cross(atas)
	if n.y < -0.01:
		n = -n
	var t: PackedVector3Array = PackedVector3Array()
	for i: int in sisi:
		var s: float = TAU * float(i) / float(sisi)
		var r: float = 0.68 + 0.42 * acak(benih * 31 + i)
		t.append(c + (kanan * cos(s) + atas * sin(s)) * r)
	for i: int in sisi:
		a.segitiga(c, t[i], t[(i + 1) % sisi], n, a.warna, kali(a.warna, tepi), kali(a.warna, tepi))


## Bekas telapak tangan: telapak dan lima jari yang terseret.
func _telapak(a: Adonan, c: Vector3, kanan: Vector3, atas: Vector3, w: Color, seret: float = 0.0) -> void:
	var n: Vector3 = kanan.cross(atas)
	if n.y < -0.01:
		n = -n
	var t: Array[Vector3] = []
	for p: Vector2 in [Vector2(-0.34, -0.5 - seret), Vector2(0.3, -0.5 - seret * 0.7), Vector2(0.42, 0.05), Vector2(0.2, 0.22), Vector2(-0.25, 0.22), Vector2(-0.44, -0.05)]:
		t.append(c + kanan * p.x + atas * p.y)
	for i: int in range(1, 5):
		a.segitiga(t[0], t[i], t[i + 1], n, kali(w, 0.7), w, w)
	for j: Array in [[-0.36, 0.2, -0.5, 0.75], [-0.13, 0.24, -0.17, 0.95], [0.08, 0.24, 0.12, 0.92], [0.27, 0.18, 0.4, 0.72], [0.4, -0.05, 0.75, 0.2]]:
		var p: Vector2 = Vector2(j[0], j[1])
		var q: Vector2 = Vector2(j[2], j[3])
		var g: Vector2 = (q - p).orthogonal().normalized() * 0.085
		a.segiempat(c + kanan * (p.x - g.x) + atas * (p.y - g.y), c + kanan * (p.x + g.x) + atas * (p.y + g.y), c + kanan * (q.x + g.x * 0.8) + atas * (q.y + g.y * 0.8), c + kanan * (q.x - g.x * 0.8) + atas * (q.y - g.y * 0.8), n, w, w, w, w)


func _lentera(a: Adonan, p: Vector3) -> void:
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	a.batang(p + Vector3(0, 0.17, 0), p + Vector3(0, 0.3, 0), [[0.0, 0.014], [1.0, 0.014]], 3)
	a.batang(p + Vector3(0, 0.08, 0), p + Vector3(0, 0.19, 0), [[0.0, 0.1], [1.0, 0.025]], 4)
	a.batang(p + Vector3(0, -0.15, 0), p + Vector3(0, -0.11, 0), [[0.0, 0.085], [1.0, 0.085]], 4)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		a.balok(p + Vector3(s.x * 0.053, -0.015, s.y * 0.053), Vector3(0.015, 0.2, 0.015))
	a.pakai(Adonan.Sel.POLOS, API, 1.0)
	a.batang(p + Vector3(0, -0.11, 0), p + Vector3(0, 0.08, 0), [[0.0, 0.05], [0.5, 0.062], [1.0, 0.045]], 4)
	_halo.append([p, 0.62, Color(1.0, 0.6, 0.22, 0.34)])


func _lilin(a: Adonan, p: Vector3, tinggi: float) -> void:
	a.pakai(Adonan.Sel.TULANG, Color(0.95, 0.86, 0.66, 0.12), 4.0)
	a.batang(p, p + Vector3(0, tinggi, 0), [[0.0, 0.042], [0.12, 0.028], [1.0, 0.023]], 5)
	a.pakai(Adonan.Sel.POLOS, API, 1.0)
	a.batang(p + Vector3(0, tinggi + 0.005, 0), p + Vector3(0, tinggi + 0.085, 0), [[0.0, 0.008], [0.35, 0.019], [1.0, 0.003]], 4)
	_halo.append([p + Vector3(0, tinggi + 0.04, 0), 0.34, Color(1.0, 0.6, 0.22, 0.3)])


# ------------------------------------------------------------------ lorong toples

func _lorong() -> void:
	var a: Adonan = _adonan()
	var lebar: float = D.SELA + D.RAK_DALAM
	a.pakai(Adonan.Sel.LANTAI, KAYU, 0.5)
	_bidang(a, Vector3(-lebar, 0, 0), Vector3(lebar * 2.0, 0, 0), Vector3(0, 0, -D.LORONG - 0.5), 6, 8, Vector3.UP, func(p: Vector3) -> Color:
		return kali(KAYU, (0.42 + 0.5 * smoothstep(0.0, 1.5, D.SELA - absf(p.x))) * (0.86 + 0.2 * gumpal(p))))
	_bidang(a, Vector3(-D.MASUK_LEBAR, 0, D.MASUK_DALAM), Vector3(D.MASUK_LEBAR * 2.0, 0, 0), Vector3(0, 0, -D.MASUK_DALAM), 2, 1, Vector3.UP, func(_p: Vector3) -> Color: return kali(KAYU, 0.5))
	# Langit-langit papan dan baloknya.
	a.pakai(Adonan.Sel.LANTAI, KAYU_TUA, 0.55)
	_bidang(a, Vector3(-lebar, D.LORONG_TINGGI, 0), Vector3(lebar * 2.0, 0, 0), Vector3(0, 0, -D.LORONG), 3, 8, Vector3.DOWN, func(p: Vector3) -> Color:
		return kali(KAYU_TUA, 0.5 + 0.35 * gumpal(p)))
	a.pakai(Adonan.Sel.LANTAI, KAYU, 0.34)
	for i: int in 9:
		a.balok(Vector3(0, D.LORONG_TINGGI - 0.1, -0.12 - float(i) * 1.22), Vector3(lebar * 2.0, 0.2, 0.2))
	# Dinding di sekitar pintu masuk.
	a.pakai(PAPAN, KAYU_TUA, 0.7)
	for s: float in [-1.0, 1.0]:
		a.pakai(PAPAN, KAYU_TUA, 0.7)
		_bidang(a, Vector3(s * D.MASUK_LEBAR, 0, 0), Vector3(s * (lebar - D.MASUK_LEBAR), 0, 0), Vector3(0, D.LORONG_TINGGI, 0), 1, 3, Vector3.FORWARD, func(p: Vector3) -> Color: return kali(KAYU_TUA, 0.5 + p.y * 0.12))
		_bidang(a, Vector3(s * D.MASUK_LEBAR, 0, 0), Vector3(0, 0, D.MASUK_DALAM), Vector3(0, 3, 0), 1, 2, Vector3(-s, 0, 0), func(_p: Vector3) -> Color: return kali(KAYU_TUA, 0.55))
		a.pakai(Adonan.Sel.LANTAI, KAYU_TUA, 0.8)
		a.balok(Vector3(s * (D.MASUK_LEBAR + 0.06), 1.5, -0.02), Vector3(0.24, 3.0, 0.2))
		_gambar(a, Vector3(s * 2.05, 1.75, -0.03), Vector3(-0.27, 0, 0), Vector3(0, 0.4, 0), Vector2(1, 0), Color(0.72, 0.7, 0.66, 0.05))
	a.pakai(PAPAN, KAYU_TUA, 0.7)
	_bidang(a, Vector3(-D.MASUK_LEBAR, 3, 0), Vector3(D.MASUK_LEBAR * 2.0, 0, 0), Vector3(0, 0.8, 0), 2, 1, Vector3.FORWARD, func(_p: Vector3) -> Color: return kali(KAYU_TUA, 0.6))
	_bidang(a, Vector3(-D.MASUK_LEBAR, 3, 0), Vector3(D.MASUK_LEBAR * 2.0, 0, 0), Vector3(0, 0, D.MASUK_DALAM), 1, 1, Vector3.DOWN, func(_p: Vector3) -> Color: return kali(KAYU_TUA, 0.3))
	a.pakai(Adonan.Sel.LANTAI, KAYU_TUA, 0.8)
	a.balok(Vector3(0, 3.06, -0.04), Vector3(3.5, 0.26, 0.26))
	# Pintu masuk dari galeri, sudah menutup di belakang pemain.
	a.pakai(Adonan.Sel.PANEL, KAYU, 0.67)
	for s: float in [-1.0, 1.0]:
		a.balok(Vector3(s * 0.75, 1.5, D.MASUK_DALAM - 0.05), Vector3(1.48, 3.0, 0.1))
		a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
		a.batang(Vector3(s * 0.13, 1.1, D.MASUK_DALAM - 0.16), Vector3(s * 0.13, 1.1, D.MASUK_DALAM - 0.1), [[0.0, 0.05], [1.0, 0.03]], 6)
		a.pakai(Adonan.Sel.PANEL, KAYU, 0.67)
	_pasang(a, false)
	_rak(1.0, 0.0, -D.LORONG, 8)
	_rak(-1.0, 0.0, -D.RAK_KIRI, 6)
	_tangga()


## Rak dari lantai sampai langit-langit: laci di bawah, enam baris toples di atasnya.
func _rak(s: float, z0: float, z1: float, bagian: int) -> void:
	var muka: float = s * D.SELA
	var dinding: float = s * (D.SELA + D.RAK_DALAM)
	var n: Vector3 = Vector3(-s, 0, 0)
	var ruas: float = (z0 - z1) / float(bagian)
	var baris: Array[float] = [0.92, 1.38, 1.83, 2.27, 2.7, 3.12]
	for paruh: int in 2:
		var a: Adonan = _adonan()
		var g: Adonan = _adonan()
		for i: int in range(paruh * bagian / 2, (paruh + 1) * bagian / 2):
			var za: float = z0 - ruas * float(i)
			var zc: float = za - ruas * 0.5
			# Laci apotek, dua kolom tiap ruas.
			a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3((za - p.z) / ruas * 0.998 + 0.001, 1.0 - clampf(p.y / 0.86, 0.002, 0.998), float(LACI))
			a.segiempat(Vector3(muka, 0, za), Vector3(muka, 0, za - ruas), Vector3(muka, 0.86, za - ruas), Vector3(muka, 0.86, za), n, kali(KAYU, 0.55), kali(KAYU, 0.55), kali(KAYU, 1.05), kali(KAYU, 1.05))
			a.uv_khusus = Callable()
			# Papan belakang memantulkan nyala toples.
			a.pakai(Adonan.Sel.LANTAI, BIASA, 1.0)
			_bidang(a, Vector3(dinding, 0.86, za), Vector3(0, 0, -ruas), Vector3(0, 2.94, 0), 2, 6, n, func(p: Vector3) -> Color:
				return Color(0.5, 0.56, 0.3, 0.12 + 0.2 * gumpal(p * 1.7)))
			# Tiang rak.
			a.pakai(Adonan.Sel.PANEL, kali(KAYU, 0.8), 1.4)
			a.balok(Vector3(s * (D.SELA + 0.26), 2.36, za - 0.03), Vector3(0.44, 2.9, 0.055))
			for b: int in baris.size():
				var y: float = baris[b]
				a.pakai(Adonan.Sel.LANTAI, kali(KAYU, 0.95 if b == 0 else 0.75), 1.2)
				if b == 0:
					a.balok(Vector3(s * (D.SELA + 0.22), 0.89, zc), Vector3(0.52, 0.06, ruas))
				else:
					a.balok(Vector3(s * (D.SELA + 0.3), y - 0.02, zc), Vector3(0.38, 0.04, ruas))
					# Tepi papan yang kena cahaya.
					a.pakai(Adonan.Sel.POLOS, Color(0.42, 0.33, 0.2, 0.05), 1.0)
					a.segiempat(Vector3(s * (D.SELA + 0.105), y - 0.035, za), Vector3(s * (D.SELA + 0.105), y - 0.035, za - ruas), Vector3(s * (D.SELA + 0.105), y, za - ruas), Vector3(s * (D.SELA + 0.105), y, za), n)
				_isi_rak(g, s, y, za - 0.06, ruas - 0.06, i * 10 + b + (100 if s > 0.0 else 0))
			# Beberapa laci ditarik orang yang tergesa mencari sesuatu, dan tidak ditutup lagi.
			for q: Array in LACI_BUKA:
				if float(q[0]) == s and int(q[1]) == i:
					_laci_buka(a, s, za, ruas, int(q[2]), int(q[3]), float(q[4]))
		a.pakai(Adonan.Sel.PANEL, kali(KAYU, 0.85), 1.4)
		if paruh == 1:
			a.balok(Vector3(s * (D.SELA + 0.25), 1.9, z1 + 0.03), Vector3(0.5, 3.8, 0.06))
		# Lis atas.
		var zt: float = z0 - ruas * float(bagian) * (0.25 + 0.5 * float(paruh))
		a.balok(Vector3(s * (D.SELA + 0.24), 3.62, zt), Vector3(0.52, 0.16, ruas * float(bagian) * 0.5))
		_pasang(a, false)
		_pasang(g, false)


## Satu laci yang tertarik keluar. kolom dan baris dihitung dari pojok kiri atas sel laci.
func _laci_buka(a: Adonan, s: float, za: float, ruas: float, kolom: int, baris: int, keluar: float) -> void:
	var n: Vector3 = Vector3(-s, 0, 0)
	var lebar: float = ruas * 0.43
	var c: Vector3 = Vector3(s * D.SELA, 0.63 - 0.4 * float(baris), za - ruas * (0.26 + 0.48 * float(kolom)))
	# Lubangnya gelap, lalu dua sisi, alas, dan muka lacinya.
	a.pakai(Adonan.Sel.POLOS, Color(0.025, 0.02, 0.018, 0), 1.0)
	a.balok(c + n * 0.004, Vector3(0.01, 0.33, lebar))
	a.pakai(Adonan.Sel.LANTAI, kali(KAYU, 0.75), 1.6)
	for z: float in [-1.0, 1.0]:
		a.balok(c + n * keluar * 0.5 + Vector3(0, -0.03, z * (lebar * 0.5 - 0.02)), Vector3(keluar, 0.2, 0.02))
	a.balok(c + n * keluar * 0.5 + Vector3(0, -0.12, 0), Vector3(keluar, 0.02, lebar - 0.04))
	a.pakai(Adonan.Sel.LANTAI, kali(KAYU, 1.1), 1.3)
	a.balok(c + n * keluar, Vector3(0.035, 0.32, lebar))
	a.pakai(Adonan.Sel.POLOS, Color(0.6, 0.54, 0.4, 0), 1.0)
	a.balok(c + n * (keluar + 0.02) + Vector3(0, 0.07, 0), Vector3(0.008, 0.075, lebar * 0.45))
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
	a.batang(c + n * (keluar + 0.015) + Vector3(0, -0.06, 0), c + n * (keluar + 0.055) + Vector3(0, -0.06, 0), [[0.0, 0.018], [1.0, 0.026]], 6)
	# Isinya kertas dan perban, sebagian terjuntai ke luar.
	a.pakai(KASA, Color(0.78, 0.74, 0.62, 0), 2.4)
	a.balok(c + n * keluar * 0.45 + Vector3(0, -0.02, 0.03), Vector3(keluar * 0.6, 0.12, lebar * 0.55), Basis(Vector3.UP, 0.3))
	if baris == 0:
		a.balok(c + n * (keluar + 0.022) + Vector3(0, 0.02, -lebar * 0.3), Vector3(0.012, 0.34, 0.07), Basis(Vector3.RIGHT, 0.12))


## Satu papan rak: kebanyakan toples organ, sesekali buku, tengkorak, atau tempat kosong.
func _isi_rak(g: Adonan, s: float, y: float, z0: float, lebar: float, benih: int) -> void:
	var x: float = s * (D.SELA + 0.29)
	var n: Vector3 = Vector3(-s, 0, 0)
	var jenis: float = acak(benih)
	var redup: float = 0.25 + 0.85 * pow(acak(benih + 3), 1.4)
	# Satu papan satu keluarga: bentuk kaca dan cairannya sama, seperti koleksi sungguhan.
	var bentuk: int = int(acak(benih + 17) * 3.99)
	var cairan: int = int(acak(benih + 23) * 5.99)
	var banyak: int = [4, 6, 3, 3][bentuk]
	var isi_ini: int = int(acak(benih + 41) * 3.99)
	if jenis < 0.08 or PAPAN_KOSONG.has(benih):
		# Kosong. Tinggal lingkar debu dan satu tutup.
		g.pakai(Adonan.Sel.POLOS, Color(0.09, 0.085, 0.06, 0), 1.0)
		for k: int in 3:
			_bercak(g, Vector3(x, y + 0.003, z0 - lebar * (0.2 + 0.3 * float(k))), Vector3(0.09, 0, 0), Vector3(0, 0, 0.09), k + benih, 8, 1.6)
		return
	if jenis < 0.2:
		# Buku catatan: berdiri, bersandar, dan tertumpuk.
		for b: int in 9:
			var h: float = acak(benih * 7 + b)
			var z: float = z0 - 0.07 - float(b) * 0.062
			if z < z0 - lebar * 0.72:
				break
			g.pakai(Adonan.Sel.POLOS, [Color(0.3, 0.13, 0.1, 0), Color(0.17, 0.2, 0.15, 0), Color(0.36, 0.27, 0.15, 0), Color(0.13, 0.13, 0.2, 0), Color(0.24, 0.17, 0.11, 0)][int(h * 4.99)], 1.0)
			g.balok(Vector3(x, y + 0.12 + 0.03 * h, z), Vector3(0.21, 0.24 + 0.06 * h, 0.05), Basis(Vector3.RIGHT, 0.24 if h > 0.86 else 0.0))
			g.pakai(Adonan.Sel.POLOS, Color(0.42, 0.33, 0.16, 0.02), 1.0)
			g.balok(Vector3(x + n.x * 0.1, y + 0.18 + 0.03 * h, z), Vector3(0.016, 0.02, 0.052))
		_toples(g, Vector3(x, y, z0 - lebar * 0.86), n, 0.1, 0.27, isi_ini, redup, 1, 0, cairan, benih)
		return
	if jenis < 0.3:
		# Tengkorak bernomor yang menunggu gilirannya.
		for k: int in 3:
			if acak(benih * 3 + k) > 0.2:
				_tengkorak(g, Vector3(x + n.x * 0.02 * float(k % 2), y, z0 - lebar * (0.2 + 0.3 * float(k))), n.rotated(Vector3.UP, (acak(benih + k * 3) - 0.5) * (4.6 if k == 1 else 1.5)))
		return
	for k: int in banyak:
		var h: float = acak(benih * 13 + k)
		if h > 0.9:
			continue
		var z: float = z0 - lebar * (float(k) + 0.5) / float(banyak) + (h - 0.45) * 0.05
		# Sesekali ada satu yang salah tempat.
		var asing: bool = h < 0.12
		var b: int = 1 if asing else bentuk
		var r: float = [0.105 + 0.025 * h, 0.066 + 0.008 * h, 0.125, 0.135 + 0.015 * h][b]
		var t: float = [0.27 + 0.07 * h, 0.33 + 0.06 * h, 0.31, 0.19 + 0.03 * h][b]
		var i: int = isi_ini if h < 0.62 else (isi_ini + int(h * 40.0)) % 4
		_toples(g, Vector3(x + s * (h - 0.5) * 0.06, y, z), n, r, t, i, redup * (0.55 + 0.6 * h), int(acak(benih + 51) * 2.99), b, (cairan + 2) % 6 if asing else cairan, benih * 7 + k)


## Toples di rak. Hanya sisi depan yang dibuat, karena belakangnya menempel ke dinding.
func _toples(a: Adonan, p: Vector3, n: Vector3, r: float, t: float, isi: int, terang: float, tutup: int, bentuk: int = 0, cairan: int = 0, benih: int = 0) -> void:
	var samping: Vector3 = Vector3.UP.cross(n)
	var c0: Color = CAIRAN[cairan]
	var w: Color = Color(c0.r, c0.g, c0.b, 0.62 * terang)
	var titik: Callable = func(sudut: float, jari: float, y: float) -> Vector3: return p + (n * cos(sudut) + samping * sin(sudut)) * jari + Vector3(0, y, 0)
	# Isinya menghadap ke mana saja: digeser, dicerminkan, dan tenggelam tidak sama dalam.
	var cermin: float = 1.0 if acak(benih + 5) > 0.5 else -1.0
	var geser: float = (acak(benih + 6) - 0.5) * 0.34
	var dalam: float = 0.92 + 0.2 * acak(benih + 8)
	a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3:
		var d: Vector3 = v - p
		return Vector3((float(isi % 2) + clampf(0.5 + 0.5 * cermin * d.dot(samping) / r + geser, 0.03, 0.97)) * 0.5, (float(isi / 2) + clampf(1.0 - d.y / (t * dalam), 0.03, 0.97)) * 0.5, float(TOPLES))
	var profil: Array = [[[0.0, 0.93], [0.78, 1.0], [0.93, 0.72]], [[0.0, 1.0], [0.86, 1.0], [0.95, 0.66]], [[0.0, 0.66], [0.2, 0.98], [0.5, 1.04], [0.76, 0.76], [0.95, 0.4]], [[0.0, 0.96], [0.72, 1.0], [0.93, 0.84]]][bentuk]
	for k: int in 5:
		var s0: float = -1.75 + 0.7 * float(k)
		for b: int in profil.size() - 1:
			var y0: float = float(profil[b][0]) * t
			var y1: float = float(profil[b + 1][0]) * t
			var g0: Color = kali(w, lerpf(0.68, 1.0, float(b) / float(profil.size() - 1)))
			var g1: Color = kali(w, lerpf(0.68, 1.0, float(b + 1) / float(profil.size() - 1)))
			a.segiempat(titik.call(s0, r * float(profil[b][1]), y0), titik.call(s0 + 0.7, r * float(profil[b][1]), y0), titik.call(s0 + 0.7, r * float(profil[b + 1][1]), y1), titik.call(s0, r * float(profil[b + 1][1]), y1), titik.call(s0 + 0.35, 1.0, y0) - p, g0, g0, g1, g1)
	a.uv_khusus = Callable()
	# Tutup: kain diikat, gabus, atau timah.
	a.pakai(KASA if tutup == 0 else Adonan.Sel.POLOS, [Color(0.75, 0.68, 0.5, 0.03), Color(0.3, 0.2, 0.13, 0), Color(0.3, 0.32, 0.36, 0)][tutup], 3.0)
	var leher: float = float(profil[profil.size() - 1][1])
	var rt: float = r * leher * (1.17 if tutup == 0 else 0.98)
	for k: int in 5:
		var s0: float = -1.75 + 0.7 * float(k)
		var bawah: float = t * (0.88 if tutup == 0 and k % 2 else 0.92)
		a.segiempat(titik.call(s0, rt, bawah), titik.call(s0 + 0.7, rt, bawah), titik.call(s0 + 0.7, rt * 0.92, t * 1.02), titik.call(s0, rt * 0.92, t * 1.02), titik.call(s0 + 0.35, 1.0, 0.0) - p, kali(a.warna, 0.6), kali(a.warna, 0.6))
		a.segitiga(p + Vector3(0, t * 1.03, 0), titik.call(s0, rt * 0.92, t * 1.02), titik.call(s0 + 0.7, rt * 0.92, t * 1.02), Vector3.UP)
	# Warna cairannya jatuh ke papan di depannya.
	if n.y == 0.0:
		var f: Vector3 = p + n * r * 0.9 + Vector3(0, 0.004, 0)
		var jatuh: Color = Color(c0.r * 0.42, c0.g * 0.42, c0.b * 0.42, 0.45 * terang)
		a.pakai(Adonan.Sel.POLOS, jatuh, 1.0)
		a.segiempat(f - samping * r * 0.8, f + samping * r * 0.8, f + samping * r * 1.0 + n * 0.07, f - samping * r * 1.0 + n * 0.07, Vector3.UP, jatuh, jatuh, kali(jatuh, 0.3), kali(jatuh, 0.3))


func _tengkorak(a: Adonan, p: Vector3, n: Vector3) -> void:
	a.pakai(Adonan.Sel.TULANG, Color(0.72, 0.7, 0.58, 0.05), 5.0)
	a.batang(p + Vector3(0, 0.06, 0) - n * 0.02, p + Vector3(0, 0.23, 0) - n * 0.04, [[0.0, 0.06], [0.35, 0.088], [0.75, 0.085], [1.0, 0.045]], 7)
	a.balok(p + Vector3(0, 0.04, 0) + n * 0.03, Vector3(0.09, 0.08, 0.09))
	a.pakai(Adonan.Sel.POLOS, Color(0.03, 0.025, 0.02, 0), 1.0)
	var samping: Vector3 = Vector3.UP.cross(n)
	for s: float in [-1.0, 1.0]:
		var c: Vector3 = p + Vector3(0, 0.115, 0) + n * 0.078 + samping * s * 0.034
		a.segiempat(c + samping * 0.024 + Vector3(0, 0.02, 0), c - samping * 0.024 + Vector3(0, 0.02, 0), c - samping * 0.02 - Vector3(0, 0.024, 0), c + samping * 0.02 - Vector3(0, 0.024, 0), n)


## Tangga penjaga toples, ditinggalkan dengan keranjang masih tergantung.
func _tangga() -> void:
	var a: Adonan = _adonan()
	var z: float = D.TANGGA.y
	a.pakai(Adonan.Sel.LANTAI, KAYU, 1.4)
	for s: float in [-0.21, 0.21]:
		a.batang(Vector3(2.24, 0, z + s), Vector3(2.62, 3.45, z + s * 0.85), [[0.0, 0.04], [1.0, 0.035]], 4)
	for k: int in 9:
		var u: float = (float(k) + 0.7) / 9.5
		a.balok(Vector3(lerpf(2.24, 2.62, u), 3.45 * u, z), Vector3(0.06, 0.035, 0.42))
	a.pakai(Adonan.Sel.LANTAI, Color(0.95, 0.75, 0.5, 0), 3.0)
	a.batang(Vector3(2.2, 1.0, z + 0.32), Vector3(2.2, 1.26, z + 0.32), [[0.0, 0.1], [1.0, 0.14]], 7)
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	a.batang(Vector3(2.2, 1.24, z + 0.2), Vector3(2.33, 1.5, z + 0.24), [[0.0, 0.01], [1.0, 0.01]], 3)
	_toples(a, Vector3(2.2, 1.08, z + 0.32), Vector3(-0.6, 0, 0.8), 0.07, 0.24, 2, 0.6, 1)
	_pasang(a)


## Toples setinggi orang. Kaca, ruji sangkar, dan pecahannya semua terdorong ke luar.
func _toples_besar() -> void:
	var a: Adonan = _adonan()
	var k: Adonan = _adonan()
	var c: Vector3 = v3(D.TOPLES, 0)
	var b: Vector3 = Vector3(0.93, 0, 0.36).normalized()
	var sb: float = atan2(b.z, b.x)
	var arah: Callable = func(d: float) -> Vector3: return Vector3(cos(sb + d), 0, sin(sb + d))
	# Relung di belakangnya.
	a.pakai(PLESTER, BIASA, 0.5)
	_bidang(a, Vector3(-3.1, 0, -D.RAK_KIRI), Vector3(0, 0, -2.1), Vector3(0, 3.8, 0), 2, 4, Vector3.RIGHT, func(p: Vector3) -> Color: return Color(0.62, 0.7, 0.5, 0.0) * (0.45 + 0.3 * gumpal(p)))
	# Alas kayu, sabuk kuningan, dan pelat bergambar sosok utuh.
	a.pakai(Adonan.Sel.PANEL, KAYU, 1.4)
	a.batang(c, c + Vector3(0, 0.36, 0), [[0.0, 0.62], [0.2, 0.62], [0.24, 0.56], [1.0, 0.56]], 10, [0.6, 0.8, 0.9, 1.0])
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
	a.batang(c + Vector3(0, 0.36, 0), c + Vector3(0, 0.47, 0), [[0.0, 0.56], [1.0, 0.55]], 12)
	_gambar(a, c + b * 0.585 + Vector3(0, 0.215, 0), Vector3.UP.cross(b) * 0.15, Vector3(0, 0.13, 0), Vector2(1, 1), Color(0.95, 0.9, 0.8, 0.12))
	# Sisa balsam di dasar.
	a.pakai(Adonan.Sel.KACA, Color(0.8, 0.95, 0.5, 0.6), 1.6)
	a.batang(c + Vector3(0, 0.47, 0), c + Vector3(0, 0.6, 0), [[0.0, 0.46], [1.0, 0.46]], 12)
	# Ruji sangkar: yang di depan melengkung keluar, dua di antaranya patah.
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for i: int in 8:
		var d: float = wrapf(TAU * float(i) / 8.0 + 0.2, -PI, PI)
		var u: Vector3 = arah.call(d)
		var dorong: float = maxf(0.0, cos(d * 1.1)) * 0.42 if absf(d) < 1.3 else 0.0
		var lalu: Vector3 = c + u * 0.55 + Vector3(0, 0.42, 0)
		var patah: bool = i == 0 or i == 7
		for j: int in range(1, 7):
			var t: float = float(j) / 6.0
			var q: Vector3 = c + u * (0.55 + dorong * sin(t * PI * (0.75 if patah else 1.0))) + Vector3(0, lerpf(0.42, 2.3, t), 0)
			if patah and j > 3:
				break
			a.batang(lalu, q, [[0.0, 0.022], [1.0, 0.022 if not (patah and j == 3) else 0.008]], 4)
			lalu = q
	# Gelang atas dan tutup kubah yang terlempar miring.
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
	for i: int in 12:
		a.batang(c + (arah.call(TAU * float(i) / 12.0) as Vector3) * 0.55 + Vector3(0, 2.3, 0), c + (arah.call(TAU * float(i + 1) / 12.0) as Vector3) * 0.55 + Vector3(0, 2.3, 0), [[0.0, 0.04], [1.0, 0.04]], 4)
	var miring: Vector3 = (Vector3.UP * 1.0 - b * 0.42).normalized()
	var ct: Vector3 = c - b * 0.14 + Vector3(0, 2.42, 0)
	a.batang(ct, ct + miring * 0.42, [[0.0, 0.55], [0.12, 0.55], [0.4, 0.44], [0.62, 0.2], [0.72, 0.05], [0.8, 0.07], [1.0, 0.03]], 10, [0.6, 1.0, 0.9, 0.8, 0.6, 1.0, 1.0])
	# Pipa pengisi balsam dari langit-langit.
	a.pakai(Adonan.Sel.POLOS, Color(0.36, 0.2, 0.12, 0), 1.0)
	a.batang(Vector3(-3.0, 3.8, -8.6), Vector3(-3.0, 0.3, -8.45), [[0.0, 0.045], [1.0, 0.045]], 5)
	a.batang(Vector3(-3.0, 3.15, -8.57), ct + miring * 0.2 + Vector3(-0.2, 0.3, 0), [[0.0, 0.04], [1.0, 0.035]], 5)
	# Kaca: utuh di belakang, tinggal gerigi di depan.
	var tinggi: Array[float] = []
	for i: int in 16:
		var d: float = absf(wrapf(TAU * float(i) / 16.0, -PI, PI))
		tinggi.append(2.28 if d > 2.0 else (1.15 + acak(i + 5) * 0.8 if d > 1.3 else 0.66 + acak(i + 40) * 0.42 * (1.0 + d)))
	k.pakai(Adonan.Sel.KACA, Color(0.3, 0.42, 0.27, 0.1), 0.7)
	for i: int in 16:
		var u0: Vector3 = arah.call(TAU * float(i) / 16.0)
		var u1: Vector3 = arah.call(TAU * float(i + 1) / 16.0)
		var y0: float = tinggi[i]
		var y1: float = tinggi[(i + 1) % 16]
		var um: Vector3 = (u0 + u1).normalized()
		k.segiempat(c + u0 * 0.51 + Vector3(0, 0.46, 0), c + u1 * 0.51 + Vector3(0, 0.46, 0), c + u1 * 0.51 + Vector3(0, y1, 0), c + u0 * 0.51 + Vector3(0, y0, 0), um)
		if y0 < 2.2 and y1 < 2.2 and i % 2 == 0:
			k.segitiga(c + u0 * 0.51 + Vector3(0, y0, 0), c + u1 * 0.51 + Vector3(0, y1, 0), c + um * 0.56 + Vector3(0, maxf(y0, y1) + 0.18 + acak(i) * 0.2, 0), um)
	_pasang(k, false, _kaca)
	# Genangan balsam dan pecahan yang menyebar menjauhi toples.
	a.pakai(Adonan.Sel.KACA, Color(0.42, 0.55, 0.26, 0.3), 0.8)
	_bercak(a, c + b * 1.2 + Vector3(0, 0.013, 0), Vector3(1.15, 0, 0.1), Vector3(-0.1, 0, 0.85), 3, 11, 0.5)
	_bercak(a, c + b * 2.5 + Vector3(0, 0.013, -0.35), Vector3(0.45, 0, 0), Vector3(0, 0, 0.3), 4, 8, 0.5)
	for i: int in 34:
		var d: float = (acak(i + 60) - 0.5) * 2.0
		var jauh: float = 0.75 + 2.3 * pow(acak(i + 160), 1.4)
		var p: Vector3 = c + (arah.call(d) as Vector3) * jauh + Vector3(0, 0.022, 0)
		if p.x < -2.55:
			continue
		var u: float = 0.05 + 0.11 * acak(i + 260)
		var put: Vector3 = Vector3(cos(float(i) * 2.4), 0, sin(float(i) * 2.4))
		var naik: float = 0.12 * acak(i + 360)
		a.pakai(Adonan.Sel.POLOS, Color(0.62, 0.78, 0.42, 0.4), 1.0)
		var q: Array[Vector3] = [p + put * u, p + put.rotated(Vector3.UP, 2.3) * u * 0.7, p + put.rotated(Vector3.UP, 4.0) * u * 0.55 + Vector3(0, naik, 0)]
		a.segitiga(q[0], q[1], q[2], Vector3.UP, a.warna, kali(a.warna, 0.6), a.warna)
		a.segitiga(q[0], q[1], q[2], Vector3.DOWN, kali(a.warna, 0.5), kali(a.warna, 0.5), kali(a.warna, 0.5))
	# Daging merayap keluar lewat bibir kaca: lendir di gerigi dan alasnya.
	a.pakai(Adonan.Sel.POLOS, Color.WHITE, 1.0)
	for i: int in 5:
		var d: float = -0.5 + 0.25 * float(i)
		var u: Vector3 = arah.call(d)
		var sm: Vector3 = Vector3.UP.cross(u)
		var bawah: float = 0.02 + 0.3 * acak(i + 9) * float(i % 2)
		for r: float in [0.525, 0.575, 0.635]:
			var y1: float = {0.525: 0.75, 0.575: 0.47, 0.635: 0.1}[r]
			var y0: float = {0.525: 0.46, 0.575: maxf(bawah, 0.1), 0.635: 0.0}[r]
			var g0: Color = Noda.warna(0.25 + 0.5 * acak(i + 3))
			a.segiempat(c + u * r - sm * (0.02 + 0.05 * acak(i + 21)) + Vector3(0, y0, 0), c + u * r + sm * (0.02 + 0.05 * acak(i + 22)) + Vector3(0, y0, 0), c + u * r + sm * 0.08 + Vector3(0, y1, 0), c + u * r - sm * 0.075 + Vector3(0, y1, 0), u, g0, g0, Noda.warna(0.1), Noda.warna(0.1))
	_pasang(a)


# ------------------------------------------------------------------ cangkang bangsal

static func lengkung(k: float, susut: float = 0.0) -> Vector3:
	var s: float = PI * k
	return Vector3(cos(s) * (D.LEBAR - susut), D.DINDING + sin(s) * (D.PUNCAK - D.DINDING - susut), 0)


## Tiga potong sepanjang bangsal: lantai, dua dinding, kubah papan, dan rusuk kayunya.
func _cangkang(bagian: int) -> void:
	var a: Adonan = _adonan()
	var l: Adonan = _adonan()
	var dari: int = bagian * 3
	var sampai: int = mini(dari + 3, 8)
	for i: int in range(dari, sampai):
		var z0: float = D.DEPAN - D.RUAS * float(i)
		# Ubin miring yang aus, dengan jalur batu gelap di tiap rusuk.
		l.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3((p.x + p.z) * 0.56, (p.x - p.z) * 0.56, float(UBIN))
		_bidang(l, Vector3(-D.LEBAR, 0, z0), Vector3(D.LEBAR * 2.0, 0, 0), Vector3(0, 0, -D.RUAS), 14, 4, Vector3.UP, func(p: Vector3) -> Color:
			var tepi: float = smoothstep(0.0, 2.6, D.LEBAR - absf(p.x))
			# Jalur yang diinjak ratusan kali lebih terang dan lebih hangat dari sisinya.
			var aus: float = 1.0 - smoothstep(0.55, 1.75, absf(p.x - 0.35 * sin(p.z * 0.42)))
			var k: float = (0.5 + 0.42 * tepi) * (0.8 + 0.28 * gumpal(p * 1.2))
			return Color(k * (1.0 + 0.44 * aus), k * (1.0 + 0.36 * aus), k * (1.0 + 0.24 * aus), 0.0))
		_ubin_rusak(l, i)
		l.uv_khusus = Callable()
		l.pakai(Adonan.Sel.BATU, Color(0.62, 0.62, 0.64, 0), 0.5)
		_bidang(l, Vector3(-D.LEBAR, 0.008, z0 + 0.15), Vector3(D.LEBAR * 2.0, 0, 0), Vector3(0, 0, -0.3), 8, 1, Vector3.UP, func(p: Vector3) -> Color:
			return kali(l.warna, 0.5 + 0.6 * smoothstep(0.0, 2.6, D.LEBAR - absf(p.x))))
		for s: float in [-1.0, 1.0]:
			_dinding(a, s, i)
		# Kubah papan.
		for k: int in 10:
			var p0: Vector3 = lengkung(float(k) / 10.0)
			var p1: Vector3 = lengkung(float(k + 1) / 10.0)
			a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3:
				var u: float = float(k) * 0.9 + p0.distance_to(Vector3(p.x, p.y, 0))
				return Vector3(u * 0.7, p.z * 0.4 + float(k) * 0.37, float(PAPAN))
			_bidang(a, p0 + Vector3(0, 0, z0), p1 - p0, Vector3(0, 0, -D.RUAS), 1, 2, Vector3(0, 3.5, 0) - (p0 + p1) * 0.5, func(p: Vector3) -> Color:
				var dekat: float = 0.0 if absf(p.z - z0 + 1.5) < 0.1 else 0.22
				return kali(KAYU, 0.92 - dekat - 0.3 * smoothstep(5.0, 6.2, p.y)))
			a.uv_khusus = Callable()
	for i: int in range(dari, sampai + (1 if bagian == 2 else 0)):
		_rusuk(a, D.DEPAN - D.RUAS * float(i), i)
	_pasang(l, false)
	_pasang(a, false)


## Satu ruas dinding: papan di bawah, plester di atas, satu jendela melengkung.
func _dinding(a: Adonan, s: float, i: int) -> void:
	var x: float = s * D.LEBAR
	var n: Vector3 = Vector3(-s, 0, 0)
	var z0: float = D.DEPAN - D.RUAS * float(i)
	var zc: float = z0 - D.RUAS * 0.5
	a.pakai(Adonan.Sel.PANEL, KAYU, 0.87)
	_bidang(a, Vector3(x, 0, z0), Vector3(0, 0, -D.RUAS), Vector3(0, 1.15, 0), 3, 2, n, func(p: Vector3) -> Color: return kali(KAYU, 0.36 + 0.42 * p.y))
	a.balok(Vector3(x - s * 0.04, 1.18, zc), Vector3(0.1, 0.09, D.RUAS))
	var plester: Callable = func(p: Vector3) -> Color:
		var pojok: float = smoothstep(0.0, 0.8, minf(absf(p.z - z0), absf(p.z - z0 + D.RUAS)))
		var k: float = (0.62 + 0.38 * smoothstep(1.1, 2.3, p.y)) * (0.68 + 0.32 * pojok) * (1.0 - 0.35 * smoothstep(3.4, 4.4, p.y))
		return Color(0.96, 1.0, 0.97, 0) * k * (0.82 + 0.3 * gumpal(p))
	a.pakai(PLESTER, BIASA, 0.42)
	_bidang(a, Vector3(x, 1.2, z0), Vector3(0, 0, -0.85), Vector3(0, 3.2, 0), 1, 4, n, plester)
	_bidang(a, Vector3(x, 1.2, zc - 0.65), Vector3(0, 0, -0.85), Vector3(0, 3.2, 0), 1, 4, n, plester)
	_bidang(a, Vector3(x, 1.2, zc + 0.65), Vector3(0, 0, -1.3), Vector3(0, 1.05, 0), 2, 1, n, plester)
	var busur: Array[Vector2] = [Vector2(0.65, 3.4), Vector2(0.48, 3.8), Vector2(0, 4.05), Vector2(-0.48, 3.8), Vector2(-0.65, 3.4)]
	for k: int in 4:
		var p: Vector2 = busur[k]
		var q: Vector2 = busur[k + 1]
		var t: Array[Vector3] = [Vector3(x, p.y, zc + p.x), Vector3(x, q.y, zc + q.x), Vector3(x, D.DINDING, zc + q.x), Vector3(x, D.DINDING, zc + p.x)]
		a.segiempat(t[0], t[1], t[2], t[3], n, plester.call(t[0]), plester.call(t[1]), plester.call(t[2]), plester.call(t[3]))
	# Bata yang tersingkap di tempat plesternya rontok.
	var h: float = acak(i * 7 + (3 if s > 0.0 else 0))
	if h > 0.35:
		a.pakai(Adonan.Sel.BATU, Color(0.85, 0.6, 0.52, 0), 1.1)
		_bercak(a, Vector3(x - s * 0.012, 1.55 + h * 1.5, z0 - 0.42 if h > 0.7 else z0 - D.RUAS + 0.45), Vector3(0, 0, -s * 0.3), Vector3(0, 0.42, 0), i + 11, 8, 0.8)
	# Lekuk jendela sedalam tembok.
	var tepi: Array[Vector2] = [Vector2(0.65, 2.25)]
	tepi.append_array(busur)
	tepi.append(Vector2(-0.65, 2.25))
	var luar: float = x + s * 0.3
	var papan: bool = DIPAPAN.has([s, i])
	var terang: float = 0.35 if papan else (1.25 if s > 0.0 else 0.7)
	a.pakai(PLESTER, Color(0.8, 0.95, 1.1, 0) * terang, 0.6)
	for k: int in tepi.size():
		var p: Vector2 = tepi[k]
		var q: Vector2 = tepi[(k + 1) % tepi.size()]
		a.segiempat(Vector3(x, p.y, zc + p.x), Vector3(x, q.y, zc + q.x), Vector3(luar, q.y, zc + q.x), Vector3(luar, p.y, zc + p.x), Vector3(0, 3.1 - (p.y + q.y) * 0.5, -(p.x + q.x) * 0.5), kali(a.warna, 0.6), kali(a.warna, 0.6))
	a.pakai(Adonan.Sel.POLOS, BULAN if s > 0.0 else Color(0.3, 0.42, 0.52, 0.7), 1.0)
	for k: int in range(1, tepi.size() - 1):
		a.segitiga(Vector3(luar, tepi[0].y, zc + tepi[0].x), Vector3(luar, tepi[k].y, zc + tepi[k].x), Vector3(luar, tepi[k + 1].y, zc + tepi[k + 1].x), n, kali(a.warna, 0.75), a.warna, a.warna)
	a.pakai(Adonan.Sel.POLOS, Color(0.1, 0.1, 0.12, 0), 1.0)
	a.balok(Vector3(luar - s * 0.03, 3.1, zc), Vector3(0.05, 1.8, 0.06))
	for y: float in [2.62, 3.0, 3.4]:
		a.balok(Vector3(luar - s * 0.03, y, zc), Vector3(0.04, 0.045, 1.3))
	# Ambang kayu.
	a.pakai(Adonan.Sel.PANEL, KAYU, 1.2)
	a.balok(Vector3(x - s * 0.03, 2.2, zc), Vector3(0.16, 0.1, 1.5))
	if papan:
		a.pakai(Adonan.Sel.LANTAI, kali(KAYU, 0.55), 1.1)
		for sz: float in [-0.76, 0.76]:
			a.balok(Vector3(x - s * 0.025, 3.12, zc + sz), Vector3(0.05, 1.86, 0.13))
		for k: int in 5:
			var putar: Basis = Basis(Vector3.RIGHT, (acak(k * 3 + i) - 0.5) * 0.22)
			var pusat: Vector3 = Vector3(x - s * 0.075, 2.4 + 0.36 * float(k), zc + 0.05 * float(k % 2))
			var pj: float = 1.72 - 0.16 * acak(k * 7 + i)
			# Bayangannya jatuh ke bawah papan, di tembok dan di dua tiang tegaknya.
			a.pakai(Adonan.Sel.POLOS, Color(0.03, 0.035, 0.04, 0), 1.0)
			for sz: float in [-1.0, 1.0]:
				a.balok(Vector3(x - s * 0.006, pusat.y - 0.05, pusat.z) + putar * Vector3(0, 0, sz * (pj * 0.5 - 0.1)), Vector3(0.012, 0.25, 0.26), putar)
			a.pakai(Adonan.Sel.LANTAI, kali(KAYU, 0.75 + 0.35 * acak(k + i * 3)), 1.3)
			a.balok(pusat, Vector3(0.05, 0.25, pj), putar)
			a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
			for sz: float in [-0.76, 0.76]:
				for sy: float in [-0.055, 0.055]:
					a.balok(pusat + putar * Vector3(-s * 0.03, sy, sz + 0.03 * sy), Vector3(0.016, 0.034, 0.034), putar)


## Tiang dinding, rusuk melengkung, dan penyangga silang.
func _rusuk(a: Adonan, z: float, i: int) -> void:
	for s: float in [-1.0, 1.0]:
		a.pakai(Adonan.Sel.LANTAI, KAYU, 0.31)
		a.balok(Vector3(s * (D.LEBAR - 0.1), 2.2, z), Vector3(0.26, 4.4, 0.28))
		a.warna = kali(KAYU, 0.8)
		a.balok(Vector3(s * (D.LEBAR - 0.12), 0.12, z), Vector3(0.34, 0.24, 0.36))
		a.warna = KAYU
		a.balok(Vector3(s * (D.LEBAR - 0.26), 4.3, z), Vector3(0.55, 0.2, 0.26))
		# Penopang siku melengkung.
		var p: Array[Vector3] = [Vector3(s * 6.3, 3.2, z), Vector3(s * 6.05, 4.1, z), Vector3(s * 5.45, 4.85, z), Vector3(s * 4.5, 5.42, z)]
		for k: int in 3:
			a.batang(p[k], p[k + 1], [[0.0, 0.11], [1.0, 0.11]], 4, [0.8, 1.0])
		# Pelat besi dan pasak di tiap sambungan, tempat gayanya berpindah.
		a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
		a.balok(Vector3(s * (D.LEBAR - 0.1), 4.06, z), Vector3(0.3, 0.09, 0.32))
		a.balok(Vector3(s * (D.LEBAR - 0.1), 3.24, z), Vector3(0.3, 0.07, 0.32))
		for sz: float in [-0.15, 0.15]:
			a.warna = Color(0.4, 0.42, 0.46, 0)
			a.balok(Vector3(s * (D.LEBAR - 0.38), 4.3, z + sz), Vector3(0.05, 0.05, 0.03))
			a.balok(Vector3(s * 5.45, 4.85, z + sz * 0.8), Vector3(0.05, 0.05, 0.03))
	a.pakai(Adonan.Sel.LANTAI, KAYU, 0.31)
	for k: int in 10:
		var p0: Vector3 = lengkung(float(k) / 10.0, 0.08)
		var p1: Vector3 = lengkung(float(k + 1) / 10.0, 0.08)
		a.batang(p0 + Vector3(0, 0, z), p1 + Vector3(0, 0, z), [[0.0, 0.15], [1.0, 0.15]], 4, [0.95, 0.95])
	# Rusuk bawah menangkap cahaya di tepinya, jadi lengkungnya terbaca dari ujung ke ujung.
	a.pakai(Adonan.Sel.LANTAI, kali(KAYU, 1.45), 0.31)
	for k: int in 10:
		var p0: Vector3 = lengkung(float(k) / 10.0, 0.225)
		var p1: Vector3 = lengkung(float(k + 1) / 10.0, 0.225)
		a.batang(p0 + Vector3(0, 0, z), p1 + Vector3(0, 0, z), [[0.0, 0.036], [1.0, 0.036]], 4, [1.0, 1.0])
	a.pakai(Adonan.Sel.LANTAI, KAYU, 0.31)
	if i % 2 == 0:
		a.balok(Vector3(0, 5.42, z), Vector3(9.2, 0.2, 0.2))
		a.balok(Vector3(0, 5.8, z), Vector3(0.2, 0.7, 0.2))
	# Gording memanjang.
	if i < 8:
		for k: float in [0.18, 0.34, 0.66, 0.82]:
			var p: Vector3 = lengkung(k, 0.05)
			a.batang(Vector3(p.x, p.y, z), Vector3(p.x, p.y, z - D.RUAS), [[0.0, 0.08], [1.0, 0.08]], 4, [0.8, 0.8])


## Ubin yang copot dan pecah. Petaknya dihitung dari gambar ubinnya, jadi lubangnya tepat
## selebar satu ubin miring.
func _ubin_rusak(a: Adonan, i: int) -> void:
	a.uv_khusus = Callable()
	for n: int in 5:
		var h: float = acak(i * 17 + n * 5)
		var p: Vector2 = Vector2((h - 0.5) * 8.4, D.DEPAN - D.RUAS * (float(i) + acak(i * 13 + n * 3 + 2)))
		var u: float = floorf((p.x + p.y) * 1.12) * 0.5
		var v: float = floorf((p.x - p.y) * 1.12) * 0.5
		var sudut: Array[Vector3] = []
		for k: Vector2 in [Vector2(0.02, 0.02), Vector2(0.48, 0.02), Vector2(0.48, 0.48), Vector2(0.02, 0.48)]:
			sudut.append(Vector3((u + k.x + v + k.y) / 1.12, 0.005, (u + k.x - v - k.y) / 1.12))
		var c: Vector3 = (sudut[0] + sudut[2]) * 0.5
		if c.z > D.DEPAN - 0.5 or c.z < D.BELAKANG + 0.5:
			continue
		if n < 2:
			# Copot: tinggal adukannya, dengan bayangan di dua tepinya.
			a.pakai(Adonan.Sel.BATU, Color(0.46, 0.42, 0.38, 0), 1.7)
			a.segiempat(sudut[0], sudut[1], sudut[2], sudut[3], Vector3.UP, kali(a.warna, 0.5), kali(a.warna, 0.9), a.warna, kali(a.warna, 0.6))
			a.pakai(Adonan.Sel.POLOS, Color(0.02, 0.02, 0.025, 0), 1.0)
			for e: int in [0, 3]:
				var e0: Vector3 = sudut[e] + Vector3(0, 0.002, 0)
				var e1: Vector3 = sudut[(e + 1) % 4] + Vector3(0, 0.002, 0)
				a.segiempat(e0, e1, e1.lerp(c, 0.13), e0.lerp(c, 0.13), Vector3.UP)
			# Ubinnya terlempar ke sebelah.
			a.pakai(UBIN, Color(0.7, 0.7, 0.68, 0), 1.0)
			var b: Basis = Basis(Vector3.UP, h * 6.0) * Basis(Vector3.RIGHT, 0.09)
			a.balok(c + Vector3(0.5 - h, 0.04, 0.42), Vector3(0.4, 0.035, 0.42), b)
		else:
			# Retak: satu sudutnya turun, dan serpihnya bertebaran.
			a.pakai(Adonan.Sel.POLOS, Color(0.03, 0.03, 0.035, 0), 1.0)
			var m: Vector3 = sudut[0].lerp(sudut[1], 0.3 + 0.4 * h)
			var q: Vector3 = sudut[3].lerp(sudut[2], 0.2 + 0.5 * acak(n + i * 3))
			var t: Vector3 = c + Vector3(0.05, 0, -0.04)
			for g: Array in [[m, t], [t, q], [t, sudut[1].lerp(sudut[2], 0.6)]]:
				var o: Vector3 = ((g[1] as Vector3) - (g[0] as Vector3)).cross(Vector3.UP).normalized() * 0.011
				a.segiempat((g[0] as Vector3) - o, (g[0] as Vector3) + o, (g[1] as Vector3) + o * 0.5, (g[1] as Vector3) - o * 0.5, Vector3.UP)
			a.pakai(Adonan.Sel.BATU, Color(0.7, 0.68, 0.64, 0), 1.2)
			for k: int in 3:
				var s: Vector3 = c + Vector3(acak(k + n * 7 + i) - 0.5, 0, acak(k * 3 + n + i * 5) - 0.5) * 0.8
				a.segitiga(s + Vector3(0.05, 0.006, 0), s + Vector3(-0.03, 0.006, 0.045), s + Vector3(-0.02, 0.035, -0.04), Vector3.UP)


func _sopi(a: Adonan, z: float, n: Vector3, lubang: float, tinggi: float) -> void:
	var w: Callable = func(p: Vector3) -> Color:
		return Color(0.96, 1.0, 0.97, 0) * (0.5 + 0.4 * smoothstep(0.8, 2.4, p.y)) * (1.0 - 0.45 * smoothstep(3.6, 6.0, p.y)) * (0.8 + 0.3 * gumpal(p)) * (0.7 + 0.3 * smoothstep(0.0, 1.2, D.LEBAR - absf(p.x)))
	for s: float in [-1.0, 1.0]:
		a.pakai(Adonan.Sel.PANEL, KAYU, 0.87)
		_bidang(a, Vector3(s * lubang, 0, z), Vector3(s * (D.LEBAR - lubang), 0, 0), Vector3(0, 1.15, 0), 3, 2, n, func(p: Vector3) -> Color: return kali(KAYU, 0.36 + 0.42 * p.y))
		a.balok(Vector3(s * (D.LEBAR + lubang) * 0.5, 1.18, z) + n * 0.04, Vector3(D.LEBAR - lubang, 0.09, 0.1))
		a.pakai(PLESTER, BIASA, 0.42)
		_bidang(a, Vector3(s * lubang, 1.2, z), Vector3(s * (D.LEBAR - lubang), 0, 0), Vector3(0, D.DINDING - 1.2, 0), 3, 3, n, w)
	a.pakai(PLESTER, BIASA, 0.42)
	_bidang(a, Vector3(-lubang, tinggi, z), Vector3(lubang * 2.0, 0, 0), Vector3(0, D.DINDING - tinggi, 0), 3, 1, n, w)
	for k: int in 10:
		var p0: Vector3 = lengkung(float(k) / 10.0) + Vector3(0, 0, z)
		var p1: Vector3 = lengkung(float(k + 1) / 10.0) + Vector3(0, 0, z)
		var q0: Vector3 = Vector3(p0.x, D.DINDING, z)
		var q1: Vector3 = Vector3(p1.x, D.DINDING, z)
		a.segiempat(p0, p1, q1, q0, n, w.call(p0), w.call(p1), w.call(q1), w.call(q0))


func _tembok_depan() -> void:
	var a: Adonan = _adonan()
	_sopi(a, D.DEPAN, Vector3.FORWARD, D.SELA, 3.35)
	# Gerbang antara lorong dan bangsal.
	a.pakai(Adonan.Sel.LANTAI, KAYU, 0.34)
	for s: float in [-1.0, 1.0]:
		a.balok(Vector3(s * (D.SELA + 0.08), 1.68, -10.25), Vector3(0.24, 3.36, 0.62))
		a.batang(Vector3(s * 2.55, 2.55, -10.25), Vector3(s * 1.75, 3.36, -10.25), [[0.0, 0.12], [1.0, 0.12]], 4)
	a.balok(Vector3(0, 3.48, -10.25), Vector3(5.6, 0.3, 0.66))
	a.pakai(Adonan.Sel.LANTAI, KAYU_TUA, 0.8)
	_bidang(a, Vector3(-3.1, 3.3, -9.95), Vector3(6.2, 0, 0), Vector3(0, 0.5, 0), 3, 1, Vector3.BACK, func(_p: Vector3) -> Color: return kali(KAYU_TUA, 0.7))
	# Dua bagan tubuh yang dipakai mengajar, di sisi bangsal.
	for s: float in [-1.0, 1.0]:
		a.pakai(Adonan.Sel.PANEL, KAYU_TUA, 1.5)
		a.balok(Vector3(s * 4.4, 2.4, D.DEPAN - 0.03), Vector3(1.12, 1.62, 0.05))
		_gambar(a, Vector3(s * 4.4, 2.4, D.DEPAN - 0.065), Vector3(-0.5, 0, 0), Vector3(0, 0.75, 0), Vector2(1, 0), Color(0.8, 0.78, 0.72, 0.03))
	_pasang(a, false)


func _tembok_ujung() -> void:
	var a: Adonan = _adonan()
	var z: float = D.BELAKANG
	_sopi(a, z, Vector3.BACK, D.PINTU_LEBAR, D.PINTU_TINGGI)
	# Kusen berat dan jendela bundar di atasnya.
	a.pakai(Adonan.Sel.LANTAI, KAYU, 0.34)
	for s: float in [-1.0, 1.0]:
		a.balok(Vector3(s * (D.PINTU_LEBAR + 0.16), 1.6, z + 0.06), Vector3(0.36, 3.2, 0.34))
		a.balok(Vector3(s * (D.PINTU_LEBAR + 0.16), 0.18, z + 0.09), Vector3(0.48, 0.36, 0.44))
	a.balok(Vector3(0, 3.28, z + 0.08), Vector3(4.0, 0.36, 0.4))
	a.balok(Vector3(0, 3.5, z + 0.1), Vector3(4.4, 0.1, 0.52))
	var c: Vector3 = Vector3(0, 4.62, z + 0.05)
	var lancip: Array[Vector2] = [Vector2(-0.82, -0.78), Vector2(0.82, -0.78), Vector2(0.82, 0.12), Vector2(0.6, 0.62), Vector2(0.0, 1.06), Vector2(-0.6, 0.62), Vector2(-0.82, 0.12)]
	for i: int in 7:
		var u0: Vector3 = Vector3(lancip[i].x, lancip[i].y, 0)
		var u1: Vector3 = Vector3(lancip[(i + 1) % 7].x, lancip[(i + 1) % 7].y, 0)
		a.pakai(Adonan.Sel.POLOS, Color(0.36, 0.52, 0.66, 0.8), 1.0)
		a.segitiga(c, c + u0, c + u1, Vector3.BACK, kali(a.warna, 1.2), kali(a.warna, 0.7), kali(a.warna, 0.7))
		a.pakai(Adonan.Sel.LANTAI, KAYU, 0.5)
		a.batang(c + u0 * 1.07, c + u1 * 1.07, [[0.0, 0.1], [1.0, 0.1]], 4)
	a.pakai(Adonan.Sel.POLOS, Color(0.07, 0.07, 0.09, 0), 1.0)
	a.balok(c + Vector3(0, 0.12, 0.02), Vector3(0.07, 1.86, 0.05))
	# Timah kaca menyilang: tiap garisnya dipotong tepat di kusennya.
	var poligon: PackedVector2Array = PackedVector2Array(lancip)
	for miring: float in [-1.0, 1.0]:
		for g: int in range(-4, 5):
			var garis: PackedVector2Array = PackedVector2Array([Vector2(-1.4, float(g) * 0.42 - 1.4 * miring), Vector2(1.4, float(g) * 0.42 + 1.4 * miring)])
			for r: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(garis, poligon):
				a.batang(c + Vector3(r[0].x, r[0].y, 0.012), c + Vector3(r[r.size() - 1].x, r[r.size() - 1].y, 0.012), [[0.0, 0.014], [1.0, 0.014]], 3)
	# Dua kaca yang pecah.
	a.pakai(Adonan.Sel.POLOS, Color(0.04, 0.05, 0.08, 0), 1.0)
	for g: Vector2 in [Vector2(0.42, 0.0), Vector2(-0.21, 0.63)]:
		for w: Array in [[Vector2(0, -0.2), Vector2(0.2, 0)], [Vector2(0.2, 0), Vector2(0.03, 0.19)], [Vector2(0.03, 0.19), Vector2(-0.19, 0.02)], [Vector2(-0.19, 0.02), Vector2(0, -0.2)]]:
			a.segitiga(c + Vector3(g.x, g.y, 0.008), c + Vector3(g.x + w[0].x, g.y + w[0].y, 0.008), c + Vector3(g.x + w[1].x, g.y + w[1].y, 0.008), Vector3.BACK)
	# Lorong batu di balik pintu, menurun ke bawah tanah.
	a.pakai(Adonan.Sel.BATU, BIASA, 0.6)
	for s: float in [-1.0, 1.0]:
		_bidang(a, Vector3(s * D.PINTU_LEBAR, 0, z), Vector3(0, 0, -D.PINTU_DALAM), Vector3(0, D.PINTU_TINGGI, 0), 1, 2, Vector3(-s, 0, 0), func(p: Vector3) -> Color: return kali(BIASA, 0.8 - 0.12 * p.y))
	_bidang(a, Vector3(-D.PINTU_LEBAR, 0, z), Vector3(D.PINTU_LEBAR * 2.0, 0, 0), Vector3(0, 0, -D.PINTU_DALAM), 2, 1, Vector3.UP, func(_p: Vector3) -> Color: return kali(BIASA, 0.8))
	_bidang(a, Vector3(-D.PINTU_LEBAR, D.PINTU_TINGGI, z), Vector3(D.PINTU_LEBAR * 2.0, 0, 0), Vector3(0, 0, -D.PINTU_DALAM), 1, 1, Vector3.DOWN, func(_p: Vector3) -> Color: return kali(BIASA, 0.4))
	_bidang(a, Vector3(-D.PINTU_LEBAR, 0, z - D.PINTU_DALAM), Vector3(D.PINTU_LEBAR * 2.0, 0, 0), Vector3(0, D.PINTU_TINGGI, 0), 2, 2, Vector3.BACK, func(_p: Vector3) -> Color: return Color(0.12, 0.08, 0.06, 0.0))
	# Lentera besar di samping pintu: satu-satunya cahaya hangat yang besar di sini.
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	a.balok(Vector3(2.2, 2.78, z + 0.03), Vector3(0.13, 0.5, 0.05))
	a.batang(Vector3(2.2, 2.96, z + 0.05), Vector3(2.72, 2.96, z + 0.34), [[0.0, 0.032], [1.0, 0.024]], 4)
	a.batang(Vector3(2.2, 2.62, z + 0.05), Vector3(2.55, 2.94, z + 0.25), [[0.0, 0.024], [1.0, 0.02]], 4)
	a.batang(Vector3(2.68, 2.96, z + 0.32), Vector3(2.68, 2.74, z + 0.32), [[0.0, 0.014], [1.0, 0.014]], 3)
	_lentera(a, Vector3(2.68, 2.46, z + 0.32))
	_papan_nama(a, Vector3(4.55, 2.3, z + 0.035))
	_pasang(a, false)


## Papan bernomor ranjang: satu kepingan untuk satu pasien. Hampir semuanya sudah dicoret
## merah, dua jatuh ke lantai, dan satu masih bersih.
func _papan_nama(a: Adonan, c: Vector3) -> void:
	a.pakai(Adonan.Sel.LANTAI, KAYU_TUA, 0.8)
	a.balok(c, Vector3(1.95, 1.2, 0.05))
	a.pakai(Adonan.Sel.LANTAI, KAYU, 0.7)
	for s: float in [-1.0, 1.0]:
		a.balok(c + Vector3(0, s * 0.6, 0.02), Vector3(2.1, 0.1, 0.1))
		a.balok(c + Vector3(s * 1.0, 0, 0.02), Vector3(0.1, 1.2, 0.1))
	for i: int in 15:
		var p: Vector3 = c + Vector3(-0.76 + 0.38 * float(i % 5), 0.35 - 0.36 * float(i / 5), 0.045)
		a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
		a.balok(p + Vector3(0, 0.12, 0), Vector3(0.03, 0.03, 0.05))
		if i == 3 or i == 11:
			continue
		var b: Basis = Basis(Vector3.BACK, (acak(i + 5) - 0.5) * (0.9 if i == 9 else 0.24))
		a.pakai(Adonan.Sel.POLOS, kali(Color(0.74, 0.68, 0.52, 0.03), 0.8 + 0.25 * acak(i + 15)), 1.0)
		a.balok(p + b * Vector3(0, -0.02, 0.012), Vector3(0.23, 0.24, 0.018), b)
		if i == 7:
			continue
		a.pakai(Adonan.Sel.POLOS, LENDIR, 1.0)
		for s: float in [-1.0, 1.0]:
			a.balok(p + b * Vector3(0, -0.02, 0.024), Vector3(0.24, 0.032, 0.006), b * Basis(Vector3.BACK, s * (0.7 + 0.2 * acak(i))))
	a.pakai(Adonan.Sel.POLOS, Color(0.66, 0.6, 0.46, 0.02), 1.0)
	for u: Array in [[-0.5, 0.35, 0.4], [0.3, 0.6, 1.2]]:
		a.balok(Vector3(c.x + float(u[0]), 0.016, c.z + float(u[1])), Vector3(0.23, 0.018, 0.24), Basis(Vector3.UP, u[2]))


## Cangkang luar yang hanya membuat bayangan, supaya sinar bulan jatuh lewat jendela saja.
func _bayangan() -> void:
	var a: Adonan = _adonan()
	var x: float = D.LEBAR + 0.05
	for i: int in 8:
		var z0: float = D.DEPAN - D.RUAS * float(i)
		var zc: float = z0 - 1.5
		if DIPAPAN.has([1.0, i]):
			a.segiempat(Vector3(x, 0, z0), Vector3(x, 0, z0 - 3.0), Vector3(x, 5, z0 - 3.0), Vector3(x, 5, z0), Vector3.RIGHT)
			continue
		for k: Array in [[z0, z0 - 0.85, 0.0, 5.0], [z0 - 2.15, z0 - 3.0, 0.0, 5.0], [z0 - 0.85, z0 - 2.15, 0.0, 2.25], [z0 - 0.85, z0 - 2.15, 3.95, 5.0], [zc + 0.05, zc - 0.05, 2.25, 4.0], [z0 - 0.85, z0 - 2.15, 2.97, 3.06]]:
			a.segiempat(Vector3(x, k[2], k[0]), Vector3(x, k[2], k[1]), Vector3(x, k[3], k[1]), Vector3(x, k[3], k[0]), Vector3.RIGHT)
	for k: int in 10:
		var p0: Vector3 = lengkung(float(k) / 10.0, -0.25)
		var p1: Vector3 = lengkung(float(k + 1) / 10.0, -0.25)
		a.segiempat(p0 + Vector3(0, 0, -10), p1 + Vector3(0, 0, -10), p1 + Vector3(0, 0, -35), p0 + Vector3(0, 0, -35), p0 + p1 - Vector3(0, 8, 0))
	a.segiempat(Vector3(-7, 0, -10.2), Vector3(7, 0, -10.2), Vector3(7, 7, -10.2), Vector3(-7, 7, -10.2), Vector3.BACK)
	# Kotak penutup di atas lorong dan di samping kanannya.
	a.segiempat(Vector3(-4, 4.0, 2), Vector3(4, 4.0, 2), Vector3(4, 4.0, -10.6), Vector3(-4, 4.0, -10.6), Vector3.UP)
	a.segiempat(Vector3(3.3, 0, 2), Vector3(3.3, 0, -10.6), Vector3(3.3, 4.1, -10.6), Vector3(3.3, 4.1, 2), Vector3.RIGHT)
	a.segiempat(Vector3(-4, 0, 1.7), Vector3(4, 0, 1.7), Vector3(4, 4.1, 1.7), Vector3(-4, 4.1, 1.7), Vector3.BACK)
	a.segiempat(Vector3(2, 0, -34.4), Vector3(2, 0, -37), Vector3(2, 4, -37), Vector3(2, 4, -34.4), Vector3.RIGHT)
	a.segiempat(Vector3(-3, 3.6, -34.6), Vector3(3, 3.6, -34.6), Vector3(3, 3.6, -37), Vector3(-3, 3.6, -37), Vector3.UP)
	var m: MeshInstance3D = _pasang(a)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY


# ------------------------------------------------------------------ ranjang dan tirai

## Dari ruang ranjang (x dari kepala ke kaki, z melintang) ke ruangan.
static func bidang_ranjang(r: Array) -> Transform3D:
	var b: Basis = Basis(Vector3.UP, -float(r[4]) + (PI if float(r[0]) > 0.0 else 0.0))
	var t: Transform3D = Transform3D(b, v3(D.letak_ranjang(r), 0))
	t.origin -= b * Vector3(D.RANJANG_PANJANG * 0.5, 0, 0)
	if String(r[2]) == "terbalik":
		t = t * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.52, -0.42))
	return t


func _deret(s: float, bagian: int) -> void:
	var a: Adonan = _adonan()
	var k: Adonan = _adonan()
	for n: int in D.RANJANG.size():
		var r: Array = D.RANJANG[n]
		if float(r[0]) != s or int(r[1]) / 3 != bagian:
			continue
		var t: Transform3D = bidang_ranjang(r)
		var b: Adonan = _adonan()
		_ranjang(b, n, String(r[2]))
		if BERLENTERA.has([s, int(r[1])]):
			var di: Vector3 = Vector3(D.RANJANG_PANJANG + 0.1, 1.62, 0.47)
			b.pakai(Adonan.Sel.POLOS, BESI, 1.0)
			b.batang(Vector3(D.RANJANG_PANJANG - 0.04, 1.96, 0.47), di + Vector3(0, 0.34, 0), [[0.0, 0.014], [1.0, 0.012]], 3)
			_lentera(b, di)
			(_halo[-1] as Array)[0] = t * di
		a.tempel(b.jadi(), t)
		if String(r[2]) in ["tutup", "robek"]:
			var g: Adonan = _adonan()
			_tirai(g, n, String(r[2]))
			k.tempel(g.jadi(), t)
		if n == 1:
			_sosok_duduk(t)
	for n: int in D.SAMPING.size():
		var p: Vector2 = D.SAMPING[n]
		if signf(p.x) == s and int((D.DEPAN - p.y) / 9.0) == bagian:
			_meja_kecil(a, p, n)
	if s < 0.0 and bagian == 1:
		_tirai_terseret(a)
	if s > 0.0 and bagian == 1:
		_kulit_tersangkut(a)
	_pasang(a)
	_pasang(k, false, _kasa)


## Rangka besi bertiang empat, kasur, bantal, selimut, dan tali pengikat.
func _ranjang(a: Adonan, n: int, tirai: String) -> void:
	var l: float = D.RANJANG_PANJANG
	var guling: bool = tirai == "terbalik"
	var tiang: float = 0.95 if guling else D.TIANG
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for x: float in [0.06, l - 0.04]:
		for z: float in [-0.47, 0.47]:
			a.batang(Vector3(x, 0, z), Vector3(x, tiang, z), [[0.0, 0.045], [0.03, 0.04], [0.05, 0.026], [1.0, 0.024]], 5, [0.7, 0.7, 0.8, 1.15])
			if not guling:
				a.warna = Color(0.33, 0.26, 0.15, 0)
				a.batang(Vector3(x, tiang, z), Vector3(x, tiang + 0.15, z), [[0.0, 0.022], [0.3, 0.043], [0.62, 0.038], [1.0, 0.008]], 5)
				a.warna = BESI
	for z: float in [-0.47, 0.47]:
		a.balok(Vector3(l * 0.5, 0.36, z), Vector3(l - 0.1, 0.08, 0.035))
	# Kepala dan kaki ranjang: jeruji dengan lengkung di atasnya.
	for u: Array in [[0.06, 1.12, 0.2], [l - 0.04, 0.8, 0.08]]:
		var x: float = u[0]
		var y: float = u[1]
		var lalu: Vector3 = Vector3(x, y, -0.47)
		for i: int in range(1, 7):
			var z: float = -0.47 + 0.94 * float(i) / 6.0
			var q: Vector3 = Vector3(x, y + float(u[2]) * sin(PI * float(i) / 6.0), z)
			a.batang(lalu, q, [[0.0, 0.019], [1.0, 0.019]], 4)
			if i < 6 and not (guling and i % 2 == 0):
				a.batang(Vector3(x, 0.34, z), q, [[0.0, 0.012], [1.0, 0.012]], 3)
			lalu = q
		a.balok(Vector3(x, 0.36, 0), Vector3(0.035, 0.07, 0.94))
	if guling:
		# Kasurnya merosot dari bilahnya: separuh masih bersandar, separuh sudah di lantai.
		for i: int in 6:
			a.balok(Vector3(0.25 + float(i) * 0.31, 0.36, 0), Vector3(0.07, 0.02, 0.92))
		var alur: Array[Vector2] = [Vector2(1.12, 0.09), Vector2(0.7, 0.1), Vector2(0.34, 0.17), Vector2(0.14, 0.4), Vector2(0.07, 0.7), Vector2(0.03, 0.98)]
		var titik: Callable = func(x: float, k: int, sisi: float) -> Vector3:
			var maju: Vector2 = (alur[mini(k + 1, 5)] - alur[maxi(k - 1, 0)]).normalized().orthogonal()
			var q: Vector2 = alur[k] - maju * sisi * 0.075 + Vector2(0.03 * sin(x * 4.0 + float(k)), 0.0)
			return Vector3(x + 0.05 * float(5 - k) * 0.3, q.x + 0.42, 0.52 - q.y)
		var warna: Callable = func(x: float, k: int) -> Color:
			var noda: float = clampf(1.25 - Vector2((x - 1.15) * 1.7, float(k) - 2.2).length() * 0.75, 0.0, 1.0)
			return kali(Color(0.82, 0.8, 0.68, 0).lerp(Color(0.42, 0.06, 0.05, 0), noda), 0.8 + 0.3 * acak(k * 7 + int(x * 10.0)))
		a.pakai(KASA, BIASA, 1.0)
		for m: int in 6:
			var x0: float = 0.2 + 0.28 * float(m)
			for k: int in 5:
				for sisi: float in [1.0, -1.0]:
					var q0: Vector3 = titik.call(x0, k, sisi)
					var q1: Vector3 = titik.call(x0 + 0.28, k, sisi)
					var q2: Vector3 = titik.call(x0 + 0.28, k + 1, sisi)
					var q3: Vector3 = titik.call(x0, k + 1, sisi)
					var keluar: Vector3 = q0 - (titik.call(x0, k, -sisi) as Vector3)
					a.segiempat(q0, q1, q2, q3, keluar, warna.call(x0, k), warna.call(x0 + 0.28, k), warna.call(x0 + 0.28, k + 1), warna.call(x0, k + 1))
				if m in [0, 5]:
					var xs: float = x0 if m == 0 else x0 + 0.28
					a.segiempat(titik.call(xs, k, 1.0), titik.call(xs, k + 1, 1.0), titik.call(xs, k + 1, -1.0), titik.call(xs, k, -1.0), Vector3(-1.0 if m == 0 else 1.0, 0, 0), Color(0.4, 0.38, 0.32, 0), Color(0.4, 0.38, 0.32, 0), Color(0.3, 0.28, 0.24, 0), Color(0.3, 0.28, 0.24, 0))
			a.segiempat(titik.call(x0, 0, 1.0), titik.call(x0 + 0.28, 0, 1.0), titik.call(x0 + 0.28, 0, -1.0), titik.call(x0, 0, -1.0), Vector3(0, 1, 0), Color(0.5, 0.48, 0.4, 0), Color(0.5, 0.48, 0.4, 0), Color(0.3, 0.28, 0.24, 0), Color(0.3, 0.28, 0.24, 0))
		return
	for z: float in [-0.47, 0.47]:
		a.batang(Vector3(0.06, D.TIANG - 0.03, z), Vector3(l - 0.04, D.TIANG - 0.03, z), [[0.0, 0.014], [1.0, 0.014]], 4)
	for x: float in [0.06, l - 0.04]:
		if tirai != "seret" or x < 1.0:
			a.batang(Vector3(x, D.TIANG - 0.03, -0.47), Vector3(x, D.TIANG - 0.03, 0.47), [[0.0, 0.014], [1.0, 0.014]], 4)
	_kasur(a, n)
	# Kartu di kaki ranjang: hitungan hari yang berhenti pada satu garis merah.
	a.pakai(Adonan.Sel.PANEL, KAYU_TUA, 2.0)
	a.balok(Vector3(l + 0.0, 0.66, 0.12), Vector3(0.025, 0.27, 0.23))
	_gambar(a, Vector3(l + 0.016, 0.66, 0.12), Vector3(0, 0, -0.1), Vector3(0, 0.12, 0), Vector2(0, 1), Color(0.85, 0.82, 0.75, 0.04))
	# Lambrekin: kain pendek di sekeliling atas.
	if tirai != "seret":
		var w: Color = [Color(0.3, 0.37, 0.4, 0), Color(0.36, 0.38, 0.33, 0), Color(0.28, 0.33, 0.4, 0)][n % 3]
		a.pakai(KASA, w, 1.1)
		for u: Array in [[Vector3(0.06, 0, 0.5), Vector3(l, 0, 0.5)], [Vector3(l, 0, 0.5), Vector3(l, 0, -0.5)], [Vector3(l, 0, -0.5), Vector3(0.06, 0, -0.5)]]:
			var p: Vector3 = u[0]
			var q: Vector3 = u[1]
			var keluar: Vector3 = (q - p).cross(Vector3.UP).normalized()
			if keluar.dot((p + q) * 0.5 - Vector3(l * 0.5, 0, 0)) < 0.0:
				keluar = -keluar
			var ruas: int = int(p.distance_to(q) / 0.13)
			for i: int in ruas:
				var pa: Vector3 = p.lerp(q, float(i) / float(ruas)) + keluar * (0.035 if i % 2 else 0.0)
				var pb: Vector3 = p.lerp(q, float(i + 1) / float(ruas)) + keluar * (0.0 if i % 2 else 0.035)
				var ya: float = D.TIANG - 0.24 - (0.05 if i % 2 else 0.0)
				var yb: float = D.TIANG - 0.24 - (0.0 if i % 2 else 0.05)
				for m: float in [1.0, -1.0]:
					a.segiempat(pa + Vector3(0, D.TIANG, 0), pb + Vector3(0, D.TIANG, 0), pb + Vector3(0, yb, 0), pa + Vector3(0, ya, 0), keluar * m, kali(w, 1.05 * (1.0 if m > 0.0 else 0.6)), kali(w, 0.95 * (1.0 if m > 0.0 else 0.6)), kali(w, 0.7), kali(w, 0.8))
	# Tirai terbuka diikat di kedua tiang kepala.
	if tirai in ["buka", "robek", "seret"]:
		for z: float in [-0.52, 0.52]:
			if tirai == "seret" and z > 0.0:
				continue
			a.pakai(KASA, Color(0.72, 0.76, 0.7, 0), 1.6)
			var c: Array[PackedVector3Array] = []
			for u: Array in [[2.1, 0.19, 0.075], [1.5, 0.12, 0.07], [1.22, 0.055, 0.05], [1.05, 0.08, 0.06], [0.3, 0.15, 0.085]]:
				var g: PackedVector3Array = Adonan.cincin(Vector3(0.24, u[0], z), Vector3.UP, u[1], u[2], 10)
				for i: int in range(0, 10, 2):
					g[i] = g[i].lerp(Vector3(0.24, u[0], z), 0.35)
				c.append(g)
			a.sambung(c, [0.55, 0.8, 0.6, 0.95, 0.55])
			a.pakai(Adonan.Sel.POLOS, Color(0.24, 0.17, 0.11, 0), 1.0)
			a.batang(Vector3(0.24, 1.19, z), Vector3(0.24, 1.25, z), [[0.0, 0.066], [1.0, 0.066]], 6)
	# Yang ditinggalkan penghuninya: sepatu kayu, dan pispot di kolong.
	if n % 3 == 0:
		for z: float in [0.62, 0.78]:
			a.pakai(Adonan.Sel.LANTAI, Color(1.2, 1.0, 0.75, 0), 3.0)
			a.batang(Vector3(1.32, 0.05, z), Vector3(1.62, 0.045, z + 0.03), [[0.0, 0.045], [0.4, 0.055], [0.8, 0.05], [1.0, 0.012]], 6)
			a.pakai(Adonan.Sel.POLOS, Color(0.05, 0.04, 0.03, 0), 1.0)
			_bercak(a, Vector3(1.41, 0.101, z), Vector3(0.06, 0, 0), Vector3(0, 0, 0.033), 3, 6, 1.0)
	if n % 3 == 1:
		a.pakai(Adonan.Sel.POLOS, Color(0.5, 0.5, 0.46, 0), 1.0)
		a.batang(Vector3(1.0, 0, -0.1), Vector3(1.0, 0.19, -0.1), [[0.0, 0.1], [0.4, 0.145], [0.8, 0.12], [1.0, 0.15]], 8)


## Kasur berlekuk bekas badan, seprai, bantal, dan selimut yang keadaannya berbeda-beda.
func _kasur(a: Adonan, n: int) -> void:
	var l: float = D.RANJANG_PANJANG
	var kosong: bool = float(D.RANJANG[n][0]) < 0.0 and int(D.RANJANG[n][1]) == 4
	a.pakai(KASA, Color(0.5, 0.5, 0.46, 0), 1.2)
	a.balok(Vector3(l * 0.5, 0.46, 0), Vector3(l - 0.14, 0.17, 0.92))
	var lekuk: Callable = func(x: float, z: float) -> float:
		var badan: float = maxf(0.0, 1.0 - pow(absf(z) / 0.24, 2.0)) * smoothstep(0.3, 0.6, x) * (1.0 - smoothstep(1.6, 1.95, x))
		return D.RANJANG_TINGGI - 0.03 - badan * (0.055 if kosong else 0.03) + 0.018 * sin(x * 9.0 + float(n)) * sin(z * 7.0 + float(n) * 2.0)
	# Seprai: permukaan 8x6 petak, sisinya jatuh melewati rangka.
	a.pakai(KASA, Color(0.86, 0.86, 0.78, 0), 0.9)
	_kain(a, 0.1, l - 0.1, lekuk, 0.0, Color(0.84, 0.86, 0.79, 0), 0.3, n)
	# Bantal.
	a.pakai(KASA, Color(0.92, 0.9, 0.82, 0), 1.4)
	var pb: Vector3 = Vector3(0.3, 0.68, 0.03 * float(n % 3 - 1))
	if n % 4 == 2:
		pb = Vector3(0.42, 0.7, 0.16)
	a.batang(pb + Vector3(0.03, 0, -0.36), pb + Vector3(0, 0, 0.36), [[0.0, 0.05, 0.1], [0.14, 0.085, 0.17], [0.5, 0.07, 0.16], [0.86, 0.085, 0.17], [1.0, 0.045, 0.1]], 8, [0.7, 1.0, 0.86, 1.0, 0.7])
	if kosong:
		# Ranjang sang kesatria: tali kulitnya putus dan badannya sudah tidak ada.
		a.pakai(KASA, Color(0.5, 0.36, 0.26, 0), 0.8)
		for u: Array in [[0.62, 0.17, 0.2], [0.95, 0.22, 0.23], [1.3, 0.2, 0.15], [1.62, 0.17, 0.12]]:
			_bercak(a, Vector3(u[0], 0.62, 0), Vector3(u[1], 0, 0), Vector3(0, 0, u[2]), int(float(u[0]) * 10.0), 8, 1.25)
	else:
		# Selimut wol: rapi, tersingkap, atau tertarik ke satu sisi.
		var w: Color = [Color(0.3, 0.34, 0.32, 0), Color(0.36, 0.29, 0.2, 0), Color(0.22, 0.29, 0.36, 0), Color(0.33, 0.3, 0.32, 0)][n % 4]
		var dari: float = [0.72, 1.12, 0.86, 1.3][(n * 3) % 4]
		var tebal: Callable = func(x: float, z: float) -> float: return float(lekuk.call(x, z)) + 0.035 + (0.05 if x < dari + 0.1 else 0.0) + 0.02 * sin(x * 13.0 + z * 6.0 + float(n))
		a.pakai(KASA, w, 0.7)
		_kain(a, dari, l - 0.09, tebal, 0.18 * (1.0 if n % 2 else -1.0) if n % 4 != 0 else 0.0, w, 0.17, n + 20)
	# Tali pengikat: dua sabuk melintang. Pasien di sini tidak boleh pergi.
	a.pakai(Adonan.Sel.POLOS, Color(0.22, 0.13, 0.08, 0), 1.0)
	for x: float in [0.78, 1.52]:
		var y: float = 0.68
		if kosong:
			for z: float in [-1.0, 1.0]:
				a.balok(Vector3(x, 0.625, z * 0.36), Vector3(0.075, 0.018, 0.24), Basis(Vector3.UP, z * 0.3))
				a.balok(Vector3(x + 0.02, 0.44, z * 0.525), Vector3(0.07, 0.36, 0.018), Basis(Vector3.RIGHT, -z * 0.06))
				a.warna = KUNINGAN
				a.balok(Vector3(x + 0.02, 0.3, z * 0.535), Vector3(0.095, 0.075, 0.02))
				a.warna = Color(0.22, 0.13, 0.08, 0)
		elif n % 2 == 0 or x > 1.0:
			a.balok(Vector3(x, y, 0), Vector3(0.07, 0.02, 0.98))
			for z: float in [-1.0, 1.0]:
				a.balok(Vector3(x, y - 0.17, z * 0.545), Vector3(0.07, 0.36, 0.02), Basis(Vector3.RIGHT, -z * 0.08))
			a.warna = KUNINGAN
			a.balok(Vector3(x, y + 0.012, 0.2), Vector3(0.1, 0.022, 0.08))
			a.warna = Color(0.22, 0.13, 0.08, 0)


## Kain di atas ranjang: atasnya mengikuti kasur, sisinya jatuh berlipat.
func _kain(a: Adonan, x0: float, x1: float, tinggi: Callable, geser: float, w: Color, bawah: float, benih: int) -> void:
	var kolom: int = int((x1 - x0) / 0.16)
	var potong: Array[float] = [-0.44, -0.24, 0.0, 0.24, 0.44]
	var lalu: Array[Vector3] = []
	var wl: Array[Color] = []
	for i: int in kolom + 1:
		var x: float = lerpf(x0, x1, float(i) / float(kolom))
		var g: float = 0.03 if i % 2 else 0.0
		var kini: Array[Vector3] = []
		var wk: Array[Color] = []
		for s: float in [-1.0, 1.0]:
			var yb: float = bawah + 0.1 * acak(benih * 17 + i + (50 if s > 0.0 else 0)) - geser * s
			var sisi: Array[Vector3] = [Vector3(x, clampf(yb, 0.09, 0.55), s * (0.545 + g)), Vector3(x, 0.56, s * (0.515 + g * 0.6))]
			var ws: Array[Color] = [kali(w, 0.5 + g * 5.0), kali(w, 0.82 + g * 5.0)]
			if s < 0.0:
				kini.append_array(sisi)
				wk.append_array(ws)
				for z: float in potong:
					var y: float = tinggi.call(x, z)
					kini.append(Vector3(x, y, z))
					wk.append(kali(w, clampf(0.94 + (y - 0.62) * 5.0, 0.6, 1.12)))
			else:
				kini.append(sisi[1])
				kini.append(sisi[0])
				wk.append(ws[1])
				wk.append(ws[0])
		if i > 0:
			for k: int in kini.size() - 1:
				var t: Vector3 = (kini[k] + kini[k + 1]) * 0.5
				a.segiempat(lalu[k], kini[k], kini[k + 1], lalu[k + 1], Vector3(0, maxf(0.05, t.y - 0.5), t.z), wl[k], wk[k], wk[k + 1], wl[k + 1])
		lalu = kini
		wl = wk


## Kain kasa yang menggantung. bawah: fungsi u 0..1 -> tinggi tepi bawahnya.
func _gorden(a: Adonan, p: Vector3, q: Vector3, bawah: Callable, warna: Callable) -> void:
	var arah: Vector3 = (q - p).normalized()
	var keluar: Vector3 = arah.cross(Vector3.UP)
	var kolom: int = maxi(2, int(p.distance_to(q) / 0.085))
	var atas: float = D.TIANG - 0.05
	a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3: return Vector3((v - p).dot(arah) * 0.9, -v.y * 0.75, float(KASA))
	var letak: Callable = func(i: int, v: float) -> Vector3:
		var u: float = float(i) / float(kolom)
		var y: float = lerpf(atas, float(bawah.call(u)), v)
		return p.lerp(q, u) + keluar * (0.042 * (1.0 if i % 2 else -1.0) * (0.35 + 0.65 * v) + 0.03 * sin(u * 9.0 + 1.0) * v) + Vector3(0, y, 0)
	for i: int in kolom:
		for j: int in 4:
			var v0: float = [0.0, 0.25, 0.55, 0.85][j]
			var v1: float = [0.25, 0.55, 0.85, 1.0][j]
			var t: Array[Vector3] = [letak.call(i, v0), letak.call(i + 1, v0), letak.call(i + 1, v1), letak.call(i, v1)]
			a.segiempat(t[0], t[1], t[2], t[3], keluar, warna.call(t[0], i % 2 == 1), warna.call(t[1], i % 2 == 0), warna.call(t[2], i % 2 == 0), warna.call(t[3], i % 2 == 1))
	a.uv_khusus = Callable()


func _tirai(a: Adonan, n: int, jenis: String) -> void:
	var l: float = D.RANJANG_PANJANG
	var hidup: bool = n == 1
	var w: Callable = func(p: Vector3, puncak: bool) -> Color:
		var kotor: float = smoothstep(0.9, 0.1, p.y)
		var c: Color = Color(0.92, 0.95, 0.86, 0).lerp(Color(0.5, 0.44, 0.32, 0), kotor * 0.75) * (1.0 if puncak else 0.66)
		c.a = 0.0
		if hidup:
			# Ada lentera menyala di dalamnya.
			var e: float = clampf(1.25 - p.distance_to(Vector3(1.15, 1.05, 0)), 0.0, 1.0)
			c = c.lerp(Color(1.0, 0.74, 0.4, 0), e * 0.8)
			c.a = e * 0.75
		return c
	if jenis == "tutup":
		var rata: Callable = func(u: float) -> float: return 0.13 + 0.05 * sin(u * 11.0 + float(n))
		_gorden(a, Vector3(0.08, 0, 0.54), Vector3(l + 0.03, 0, 0.54), rata, w)
		_gorden(a, Vector3(l + 0.05, 0, 0.54), Vector3(l + 0.05, 0, -0.54), rata, w)
		_gorden(a, Vector3(l + 0.03, 0, -0.54), Vector3(0.08, 0, -0.54), rata, w)
		return
	# Robek: gerigi tajam di tepi bawah, dan beberapa lembar yang tinggal sempit.
	var gerigi: Callable = func(u: float) -> float: return 0.72 + 0.85 * acak(int(u * 40.0) + n * 7) * (0.35 + 0.65 * absf(sin(u * 5.0 + float(n))))
	_gorden(a, Vector3(0.95, 0, 0.52), Vector3(l, 0, 0.52), gerigi, w)
	_gorden(a, Vector3(l + 0.04, 0, 0.5), Vector3(l + 0.04, 0, 0.22), func(u: float) -> float: return 0.5 + 1.1 * u, w)
	_gorden(a, Vector3(l + 0.04, 0, -0.12), Vector3(l + 0.04, 0, -0.34), func(u: float) -> float: return 1.55 - 0.9 * u, w)
	_gorden(a, Vector3(1.75, 0, -0.52), Vector3(0.7, 0, -0.52), func(u: float) -> float: return 0.3 + 1.35 * absf(u - 0.4) + 0.3 * acak(int(u * 30.0) + n), w)


## Bayangan orang duduk membungkuk di balik tirai yang menyala. Ia tidak pernah bergerak.
func _sosok_duduk(t: Transform3D) -> void:
	var a: Adonan = _adonan()
	var l: float = D.RANJANG_PANJANG
	a.pakai(Adonan.Sel.POLOS, Color(0.05, 0.03, 0.02, 0), 1.0)
	var depan: Array[Vector2] = [Vector2(-0.3, 0.6), Vector2(-0.29, 0.95), Vector2(-0.21, 1.17), Vector2(-0.07, 1.25), Vector2(0.1, 1.24), Vector2(0.23, 1.12), Vector2(0.28, 0.9), Vector2(0.3, 0.6)]
	var kepala: Array[Vector2] = [Vector2(0.0, 1.2), Vector2(0.1, 1.17), Vector2(0.2, 1.26), Vector2(0.22, 1.4), Vector2(0.13, 1.5), Vector2(0.01, 1.47), Vector2(-0.03, 1.33)]
	for bentuk: Array[Vector2] in [depan, kepala]:
		for i: int in range(1, bentuk.size() - 1):
			var p: Array[Vector2] = [bentuk[0], bentuk[i], bentuk[i + 1]]
			a.segitiga(Vector3(l + 0.14, p[0].y, p[0].x), Vector3(l + 0.14, p[1].y, p[1].x), Vector3(l + 0.14, p[2].y, p[2].x), Vector3.RIGHT)
	# Dari samping: punggung bungkuk, kepala menunduk, lutut terlipat.
	var samping: Array[Vector2] = [Vector2(0.82, 0.6), Vector2(0.78, 0.9), Vector2(0.86, 1.16), Vector2(1.02, 1.28), Vector2(1.14, 1.2), Vector2(1.16, 0.95), Vector2(1.5, 0.98), Vector2(1.56, 0.6)]
	var tunduk: Array[Vector2] = [Vector2(1.04, 1.22), Vector2(1.16, 1.15), Vector2(1.3, 1.18), Vector2(1.34, 1.32), Vector2(1.25, 1.43), Vector2(1.11, 1.42), Vector2(1.03, 1.33)]
	for bentuk: Array[Vector2] in [samping, tunduk]:
		var c: Vector2 = Vector2.ZERO
		for p: Vector2 in bentuk:
			c += p / float(bentuk.size())
		for i: int in bentuk.size():
			var p: Vector2 = bentuk[i]
			var q: Vector2 = bentuk[(i + 1) % bentuk.size()]
			for z: float in [0.64, -0.64]:
				a.segitiga(Vector3(c.x, c.y, z), Vector3(p.x, p.y, z), Vector3(q.x, q.y, z), Vector3(0, 0, z))
	var m: MeshInstance3D = _pasang(a, false, _sosok)
	m.transform = t
	m.sorting_offset = 0.5


## Tirai yang ditarik lepas dan ditinggalkan di jalur lendir, lalu kasur ranjang terguling.
func _tirai_terseret(a: Adonan) -> void:
	var t: Transform3D = bidang_ranjang(D.RANJANG[3])
	var jalur: Array[Vector3] = []
	for p: Vector3 in [Vector3(2.0, 2.1, 0.4), Vector3(2.07, 1.3, 0.44), Vector3(2.16, 0.5, 0.46), Vector3(2.32, 0.08, 0.42)]:
		jalur.append(t * p)
	for p: Vector3 in [Vector3(-3.55, 0.07, -21.25), Vector3(-3.0, 0.1, -21.6), Vector3(-2.45, 0.05, -21.75), Vector3(-1.95, 0.08, -22.1), Vector3(-1.45, 0.025, -22.55)]:
		jalur.append(p)
	var lebar: Array[float] = [0.12, 0.2, 0.3, 0.42, 0.55, 0.62, 0.6, 0.52, 0.36]
	var lalu: Array[Vector3] = []
	var wl: Array[Color] = []
	a.pakai(KASA, BIASA, 0.9)
	for i: int in jalur.size():
		var maju: Vector3 = jalur[mini(i + 1, jalur.size() - 1)] - jalur[maxi(i - 1, 0)]
		var datar: Vector3 = Vector3(maju.x, 0, maju.z).normalized()
		var sm: Vector3 = datar.cross(Vector3.UP)
		var tegak: bool = i < 3
		var kini: Array[Vector3] = []
		var wk: Array[Color] = []
		for k: int in 9:
			var u: float = float(k) / 4.0 - 1.0
			var lipat: float = (0.05 if k % 2 else 0.0) * (1.0 if i > 2 else 1.4)
			kini.append(jalur[i] + sm * u * lebar[i] + (datar * lipat if tegak else Vector3(0, lipat * (0.6 + acak(i * 9 + k)) + 0.012, 0)) + (datar * 0.12 * acak(i + k * 5) if i > 6 else Vector3.ZERO))
			var merah: float = smoothstep(4.5, 8.0, float(i) + 1.6 * (1.0 - absf(u)))
			wk.append(kali(Color(0.8, 0.82, 0.74, 0).lerp(Color(0.62, 0.1, 0.1, 0.06), merah * 0.95), 1.0 if k % 2 else 0.62))
		if i > 0:
			for k: int in 8:
				for m: float in ([1.0, -1.0] if i < 4 else [1.0]):
					a.segiempat(lalu[k], lalu[k + 1], kini[k + 1], kini[k], (datar if i < 4 else Vector3.UP) * m, wl[k], wl[k + 1], wk[k + 1], wk[k])
		lalu = kini
		wl = wk


## Robekan kulit yang tersangkut di sudut kaki ranjang, persis di tepi jalur lendir.
func _kulit_tersangkut(a: Adonan) -> void:
	var r: Array = []
	for u: Array in D.RANJANG:
		if float(u[0]) > 0.0 and int(u[1]) == 5:
			r = u
	var t: Transform3D = bidang_ranjang(r)
	var l: float = D.RANJANG_PANJANG
	# Menyampir di sandaran kaki ranjang, lalu menjuntai sampai hampir ke lantai.
	var alur: Array = [[0.86, l - 0.12, 0.09], [0.97, l - 0.08, 0.12], [1.0, l - 0.02, 0.15], [0.88, l + 0.06, 0.18], [0.66, l + 0.08, 0.2], [0.44, l + 0.075, 0.17], [0.24, l + 0.1, 0.14], [0.05, l + 0.15, 0.1]]
	var lalu: Array[Vector3] = []
	for i: int in alur.size():
		var kini: Array[Vector3] = []
		for k: int in 6:
			var u: float = float(k) / 2.5 - 1.0
			var robek: float = 0.16 * acak(k * 3 + 2) if i == alur.size() - 1 else 0.0
			kini.append(Vector3(float(alur[i][1]) + (0.025 if k % 2 else 0.0), float(alur[i][0]) + robek, -0.3 + u * float(alur[i][2]) * (0.85 + 0.35 * acak(i * 7 + k))))
		if i > 0:
			for k: int in 5:
				if i > 5 and k == 2:
					continue
				var luar: Vector3 = Vector3(1, 0.25, 0) if i > 2 else Vector3(-0.4, 1, 0)
				var g: float = 0.75 if k % 2 else 1.05
				a.pakai(Adonan.Sel.KULIT, Color(1.05, 0.86, 0.78, 0.1) * Color(g, g, g, 1), 2.2)
				a.segiempat(t * lalu[k], t * lalu[k + 1], t * kini[k + 1], t * kini[k], t.basis * luar)
				a.pakai(Adonan.Sel.DAGING, Color(0.8, 0.7, 0.7, 0.1), 3.0)
				a.segiempat(t * (lalu[k] - luar * 0.012), t * (lalu[k + 1] - luar * 0.012), t * (kini[k + 1] - luar * 0.012), t * (kini[k] - luar * 0.012), -(t.basis * luar))
		lalu = kini
	a.pakai(Adonan.Sel.POLOS, LENDIR, 1.0)
	_bercak(a, t * Vector3(l + 0.2, 0.02, -0.3), Vector3(0.3, 0, 0), Vector3(0, 0, 0.34), 21, 9, 0.7)


func _meja_kecil(a: Adonan, p: Vector2, n: int) -> void:
	var u: Vector3 = D.SAMPING_UKURAN
	var c: Vector3 = v3(p, 0)
	a.pakai(Adonan.Sel.LANTAI, KAYU, 1.6)
	a.balok(c + Vector3(0, u.y - 0.02, 0), Vector3(u.x, 0.04, u.z))
	a.balok(c + Vector3(0, u.y - 0.1, 0), Vector3(u.x - 0.06, 0.12, u.z - 0.06))
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		a.balok(c + Vector3(s.x * (u.x * 0.5 - 0.05), (u.y - 0.04) * 0.5, s.y * (u.z * 0.5 - 0.05)), Vector3(0.045, u.y - 0.04, 0.045))
	var y: Vector3 = c + Vector3(0, u.y, 0)
	# Kendi timah dan mangkuk; satu meja masih berlilin.
	a.pakai(Adonan.Sel.POLOS, Color(0.42, 0.44, 0.47, 0), 1.0)
	a.batang(y + Vector3(-0.08, 0, -0.08), y + Vector3(-0.08, 0.24, -0.08), [[0.0, 0.05], [0.3, 0.07], [0.65, 0.045], [0.9, 0.04], [1.0, 0.052]], 7, [0.7, 1.0, 0.9, 0.9, 1.1])
	a.pakai(Adonan.Sel.POLOS, Color(0.5, 0.46, 0.36, 0), 1.0)
	a.batang(y + Vector3(0.09, 0, 0.07), y + Vector3(0.09, 0.05, 0.07), [[0.0, 0.05], [1.0, 0.095]], 8)
	if n % 2 == 0:
		a.pakai(KASA, Color(0.75, 0.72, 0.62, 0), 2.0)
		a.balok(y + Vector3(0.1, 0.02, -0.12), Vector3(0.18, 0.04, 0.1), Basis(Vector3.UP, 0.4))


# ------------------------------------------------------------------ meja perawat

func _perawat() -> void:
	var a: Adonan = _adonan()
	var p: Array = D.MEJA_PERAWAT
	var c: Vector3 = v3(p[0], 0)
	var u: Vector2 = p[1]
	var y: float = p[2]
	a.pakai(Adonan.Sel.PANEL, KAYU, 1.35)
	a.balok(c + Vector3(0.02, y * 0.5 - 0.05, 0), Vector3(u.x - 0.12, y - 0.1, u.y - 0.14))
	a.pakai(Adonan.Sel.LANTAI, KAYU, 1.3)
	a.balok(c + Vector3(0, y - 0.04, 0), Vector3(u.x, 0.07, u.y))
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
	for z: float in [-0.3, 0.3]:
		a.batang(c + Vector3(-0.3, y - 0.22, z), c + Vector3(-0.35, y - 0.22, z), [[0.0, 0.03], [1.0, 0.02]], 5)
	# Buku catatan terbuka di tatakan miring, menghadap orang yang berdiri di lorong.
	var b: Basis = Basis(Vector3.BACK, 0.32)
	var o: Vector3 = c + Vector3(-0.06, y + 0.1, 0.02)
	a.pakai(Adonan.Sel.LANTAI, KAYU_TUA, 1.5)
	a.balok(o + b * Vector3(0, -0.03, 0), Vector3(0.44, 0.03, 0.66), b)
	a.balok(o + b * Vector3(0.12, -0.08, 0), Vector3(0.06, 0.1, 0.5), b)
	a.pakai(Adonan.Sel.POLOS, Color(0.62, 0.55, 0.4, 0), 1.0)
	a.balok(o + b * Vector3(0, 0.005, 0), Vector3(0.36, 0.045, 0.58), b)
	_gambar(a, o + b * Vector3(0, 0.032, 0), b * Vector3(0, 0, -0.28), b * Vector3(0.17, 0, 0), Vector2(0, 0), Color(0.95, 0.92, 0.85, 0.12))
	# Tinta tumpah, pena, kacamata, lonceng tangan, dan lilin yang masih menyala.
	a.pakai(Adonan.Sel.POLOS, Color(0.05, 0.05, 0.07, 0), 1.0)
	_bercak(a, c + Vector3(-0.2, y + 0.002, -0.47), Vector3(0.1, 0, 0), Vector3(0, 0, 0.12), 5, 7, 1.0)
	a.batang(c + Vector3(-0.12, y + 0.03, -0.44), c + Vector3(-0.2, y + 0.03, -0.45), [[0.0, 0.032], [0.7, 0.032], [1.0, 0.018]], 6)
	a.pakai(Adonan.Sel.TULANG, Color(0.9, 0.9, 0.85, 0), 3.0)
	a.batang(c + Vector3(-0.27, y + 0.012, -0.28), c + Vector3(-0.1, y + 0.02, -0.38), [[0.0, 0.004], [0.4, 0.012], [1.0, 0.004]], 3)
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
	a.batang(c + Vector3(0.18, y, -0.5), c + Vector3(0.18, y + 0.19, -0.5), [[0.0, 0.07], [0.3, 0.05], [0.5, 0.02], [0.55, 0.016], [1.0, 0.022]], 7)
	a.batang(c + Vector3(-0.15, y, 0.52), c + Vector3(-0.15, y + 0.03, 0.52), [[0.0, 0.08], [1.0, 0.09]], 8)
	_lilin(a, c + Vector3(-0.15, y + 0.03, 0.52), 0.13)
	_lilin(a, c + Vector3(0.12, y, 0.56), 0.21)
	# Kursi yang terguling saat ia lari.
	var k: Array = D.KURSI
	var t: Transform3D = Transform3D(Basis(Vector3.UP, -float(k[3])) * Basis(Vector3.BACK, PI * 0.5), v3(k[0], 0.22))
	a.pakai(Adonan.Sel.LANTAI, KAYU, 1.6)
	a.balok(t * Vector3(0, 0.0, 0), Vector3(0.42, 0.045, 0.42), t.basis)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		a.balok(t * Vector3(s.x * 0.18, 0.24, s.y * 0.18), Vector3(0.045, 0.46, 0.045), t.basis)
	for s: float in [-0.18, 0.18]:
		a.balok(t * Vector3(-0.19, -0.27, s), Vector3(0.04, 0.52, 0.045), t.basis)
	for h: float in [-0.2, -0.34, -0.48]:
		a.balok(t * Vector3(-0.19, h, 0), Vector3(0.025, 0.07, 0.36), t.basis)
	# Lemari kain: pintunya terbuka, perban habis diambil terburu-buru.
	var m: Array = D.LEMARI
	var q: Vector3 = v3(m[0], 0)
	var mu: Vector2 = m[1]
	var mt: float = m[2]
	a.pakai(Adonan.Sel.PANEL, KAYU, 0.95)
	a.balok(q + Vector3(mu.x * 0.5 - 0.03, mt * 0.5, 0), Vector3(0.05, mt, mu.y))
	for z: float in [-0.5, 0.5]:
		a.balok(q + Vector3(0, mt * 0.5, z * (mu.y - 0.05)), Vector3(mu.x, mt, 0.05))
	for h: float in [0.05, 0.52, 1.0, 1.5, mt - 0.03]:
		a.balok(q + Vector3(0, h, 0), Vector3(mu.x - 0.02, 0.05, mu.y - 0.05))
	a.balok(q + Vector3(-0.02, mt + 0.04, 0), Vector3(mu.x + 0.1, 0.1, mu.y + 0.1))
	a.balok(q + Vector3(-mu.x * 0.5 - 0.17, mt * 0.5, mu.y * 0.5 + 0.12), Vector3(0.04, mt - 0.1, 0.46), Basis(Vector3.UP, -0.95))
	for i: int in 9:
		a.pakai(KASA, [Color(0.9, 0.88, 0.8, 0), Color(0.62, 0.66, 0.66, 0), Color(0.8, 0.76, 0.64, 0)][i % 3], 2.0)
		if i == 4 or i == 7:
			continue
		a.balok(q + Vector3(0.02, [0.12, 0.59, 1.07][i / 3] + 0.03, -0.27 + 0.27 * float(i % 3)), Vector3(0.42, 0.13 + 0.05 * float(i % 2), 0.23), Basis(Vector3.UP, 0.1 * float(i % 3 - 1)))
	# Gulungan perban yang jatuh dan terurai ke lorong.
	a.pakai(KASA, Color(0.88, 0.86, 0.76, 0), 2.0)
	var lalu: Vector3 = Vector3(5.6, 0.02, -23.1)
	for i: int in 7:
		var kini: Vector3 = Vector3(5.6 - 0.24 * float(i + 1), 0.02, -23.1 + 0.16 * sin(float(i) * 1.3))
		var g: Vector3 = (kini - lalu).cross(Vector3.UP).normalized() * 0.055
		a.segiempat(lalu - g, lalu + g, kini + g, kini - g, Vector3.UP)
		lalu = kini
	a.batang(lalu + Vector3(0, 0.05, -0.06), lalu + Vector3(0, 0.05, 0.06), [[0.0, 0.055], [1.0, 0.055]], 8)
	_pasang(a)


# ------------------------------------------------------------------ tengah aula

## Cincin roda berjeruji di bidang XY milik t.
func _roda(a: Adonan, t: Transform3D, r: float, tebal: float, jeruji: int) -> void:
	for i: int in 12:
		var d0: Vector3 = Vector3(cos(TAU * float(i) / 12.0), sin(TAU * float(i) / 12.0), 0) * r
		var d1: Vector3 = Vector3(cos(TAU * float(i + 1) / 12.0), sin(TAU * float(i + 1) / 12.0), 0) * r
		a.batang(t * d0, t * d1, [[0.0, tebal], [1.0, tebal]], 4)
	for i: int in jeruji:
		a.batang(t.origin, t * (Vector3(cos(TAU * float(i) / float(jeruji)), sin(TAU * float(i) / float(jeruji)), 0) * r), [[0.0, tebal * 0.7], [1.0, tebal * 0.5]], 3)
	a.batang(t * Vector3(0, 0, -tebal * 1.8), t * Vector3(0, 0, tebal * 1.8), [[0.0, tebal * 1.7], [1.0, tebal * 1.7]], 6)


## Tiga kelompok benda yang ditinggalkan orang yang lari, supaya aulanya tidak kosong:
## brankar terguling, meja alat yang tumpah, dan kursi roda yang menghadap pintu.
func _tengah() -> void:
	var a: Adonan = _adonan()
	for k: Array in D.TENGAH:
		var p: Vector3 = v3(k[1], 0)
		var b: Basis = Basis(Vector3.UP, -float(k[4]))
		match String(k[0]):
			"brankar":
				_brankar(a, Transform3D(b, p))
			"meja":
				_meja_alat(a, Transform3D(b, p))
			"kursi_roda":
				_kursi_roda(a, Transform3D(b, p))
	_tirai_roboh(a)
	_lentera_jatuh(a)
	_pasang(a)


func _brankar(a: Adonan, t: Transform3D) -> void:
	# Masih berdiri di rodanya, serong, seolah dilepas di tengah lari. Seprainya tertarik ke
	# lantai bersama penumpangnya, ke arah pemain datang.
	a.pakai(Adonan.Sel.LANTAI, Color(1.0, 0.82, 0.64, 0.08), 1.2)
	for z: float in [-0.3, 0.3]:
		a.balok(t * Vector3(0, 0.56, z), Vector3(1.96, 0.075, 0.05), t.basis)
	for x: float in [-0.96, 0.96]:
		a.balok(t * Vector3(x, 0.56, 0), Vector3(0.05, 0.075, 0.62), t.basis)
	for x: float in [-0.78, 0.78]:
		for z: float in [-0.27, 0.27]:
			a.balok(t * Vector3(x, 0.36, z), Vector3(0.055, 0.36, 0.055), t.basis)
		a.balok(t * Vector3(x, 0.24, 0), Vector3(0.045, 0.045, 0.52), t.basis)
	for z: float in [-0.27, 0.27]:
		a.balok(t * Vector3(0, 0.24, z), Vector3(1.56, 0.045, 0.04), t.basis)
	# Pegangan dorong di ujung kepala.
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for z: float in [-0.27, 0.27]:
		a.batang(t * Vector3(-0.96, 0.58, z), t * Vector3(-1.12, 0.86, z), [[0.0, 0.022], [1.0, 0.02]], 4)
	a.batang(t * Vector3(-1.12, 0.86, -0.3), t * Vector3(-1.12, 0.86, 0.3), [[0.0, 0.024], [1.0, 0.024]], 5)
	for x: float in [-0.78, 0.78]:
		for z: float in [-0.27, 0.27]:
			_roda(a, t * Transform3D(Basis(Vector3.UP, 0.7 if x * z > 0.0 else -0.25), Vector3(x, 0.125, z)), 0.115, 0.02, 4)
	# Kasur tipis, bantal, dan noda berbentuk punggung.
	a.pakai(KASA, Color(0.56, 0.55, 0.48, 0), 1.0)
	a.balok(t * Vector3(0, 0.64, 0), Vector3(1.88, 0.09, 0.58), t.basis)
	a.pakai(KASA, Color(0.84, 0.82, 0.72, 0), 1.4)
	a.batang(t * Vector3(-0.72, 0.73, -0.24), t * Vector3(-0.68, 0.73, 0.22), [[0.0, 0.03, 0.08], [0.15, 0.055, 0.14], [0.5, 0.04, 0.13], [0.85, 0.055, 0.14], [1.0, 0.03, 0.08]], 8, [0.7, 1.0, 0.85, 1.0, 0.7])
	a.pakai(Adonan.Sel.POLOS, Noda.warna(0.25), 1.0)
	_bercak(a, t * Vector3(-0.2, 0.688, 0.0), t.basis * Vector3(0.36, 0, 0), t.basis * Vector3(0, 0, 0.2), 14, 10, 0.8)
	_bercak(a, t * Vector3(0.35, 0.69, 0.08), t.basis * Vector3(0.26, 0, 0), t.basis * Vector3(0, 0, 0.17), 19, 9, 0.8)
	# Seprainya: dari kasur, melewati rel, jatuh berlipat, lalu terseret di lantai.
	var alur: Array = [[0.0, 0.7], [0.3, 0.7], [0.36, 0.5], [0.4, 0.22], [0.52, 0.035], [0.86, 0.03], [1.3, 0.025]]
	a.pakai(KASA, BIASA, 1.2)
	var titik: Callable = func(i: int, j: int) -> Vector3:
		var u: float = float(i) / 11.0
		var lipat: float = 1.0 if i % 2 else 0.0
		var turun: float = smoothstep(1.0, 3.0, float(j))
		var x: float = lerpf(-0.42, 0.86, u) + (0.16 * float(j - 4) * (0.6 - u) if j > 4 else 0.0)
		return t * Vector3(x, float(alur[j][1]) + (lipat * 0.09 * (0.7 + 0.6 * acak(i * 5 + j)) if j > 3 else lipat * 0.012), float(alur[j][0]) + (0.055 * lipat * turun if j < 5 else 0.12 * acak(i * 3 + 40) * float(j - 4)))
	var warna: Callable = func(i: int, j: int) -> Color:
		var merah: float = smoothstep(2.0, 6.0, float(j) + 2.6 * sin(float(i) * 0.55 - 0.4))
		return kali(Color(0.95, 0.94, 0.85, 0).lerp(Color(0.5, 0.05, 0.05, 0.03), merah), 1.0 if i % 2 else 0.6)
	for i: int in 11:
		for j: int in alur.size() - 1:
			var q: Array[Vector3] = [titik.call(i, j), titik.call(i + 1, j), titik.call(i + 1, j + 1), titik.call(i, j + 1)]
			for m: float in ([1.0, -1.0] if j in [2, 3] else [1.0]):
				a.segiempat(q[0], q[1], q[2], q[3], (t.basis.z * 0.8 + Vector3.UP) * m, warna.call(i, j), warna.call(i + 1, j), warna.call(i + 1, j + 1), warna.call(i, j + 1))
	# Sabuk pengikat yang putus menjuntai di sisi kaki.
	a.pakai(Adonan.Sel.POLOS, Color(0.26, 0.14, 0.08, 0), 1.0)
	for x: float in [-0.52, 0.9]:
		a.balok(t * Vector3(x, 0.695, 0.1), Vector3(0.075, 0.018, 0.42), t.basis)
		a.balok(t * Vector3(x, 0.52, 0.335), Vector3(0.075, 0.36, 0.018), t.basis * Basis(Vector3.RIGHT, -0.08))
	a.warna = KUNINGAN
	for x: float in [-0.52, 0.9]:
		a.balok(t * Vector3(x, 0.35, 0.35), Vector3(0.1, 0.08, 0.025), t.basis)
	var o: Vector3 = t * Vector3(0.1, 0, 1.35)
	Noda.genang(a, Vector2(o.x, o.z), 0.34, 0.016, Vector2(1, 0.3), 71.0, 0.3)


## Kain yang tergeletak kusut. ukuran di bidang XZ milik t, tinggi puncak lipatannya.
func _hamparan(a: Adonan, t: Transform3D, ukuran: Vector2, tinggi: float, w: Color, benih: int, noda: float = 0.0) -> void:
	const NX: int = 9
	const NZ: int = 6
	a.pakai(KASA, w, 1.1)
	var titik: Callable = func(i: int, j: int) -> Vector3:
		var u: Vector2 = Vector2(float(i) / float(NX), float(j) / float(NZ))
		var tepi: float = minf(minf(u.x, 1.0 - u.x) * 4.0, minf(u.y, 1.0 - u.y) * 4.0)
		var y: float = 0.018 + tinggi * clampf(tepi, 0.0, 1.0) * absf(sin(u.x * 11.0 + float(benih) + u.y * 3.0)) * (0.4 + 0.6 * acak(benih * 31 + i * 7 + j))
		var g: Vector2 = Vector2(acak(benih + i * 5 + j * 11) - 0.5, acak(benih + i * 3 + j * 17) - 0.5) * (0.16 if tepi < 0.1 else 0.05)
		return t * Vector3((u.x - 0.5) * ukuran.x + g.x, y, (u.y - 0.5) * ukuran.y + g.y)
	var warna: Callable = func(p: Vector3, i: int) -> Color:
		var k: float = clampf(0.52 + (p.y - 0.018) / tinggi * 0.75, 0.4, 1.15)
		return kali(w, k).lerp(Color(0.32, 0.03, 0.03, 0), noda * smoothstep(0.3, 0.8, float(i) / float(NX)))
	for i: int in NX:
		for j: int in NZ:
			var q: Array[Vector3] = [titik.call(i, j), titik.call(i + 1, j), titik.call(i + 1, j + 1), titik.call(i, j + 1)]
			a.segiempat(q[0], q[1], q[2], q[3], Vector3.UP, warna.call(q[0], i), warna.call(q[1], i + 1), warna.call(q[2], i + 1), warna.call(q[3], i))


func _meja_alat(a: Adonan, t: Transform3D) -> void:
	# Meja kecil rebah: daun mejanya tegak menghadap jalan.
	var g: Transform3D = t * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.1), Vector3(0, 0.3, 0.2))
	a.pakai(Adonan.Sel.LANTAI, KAYU, 1.2)
	a.balok(g * Vector3(0, 0, 0), Vector3(0.88, 0.05, 0.56), g.basis)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		a.balok(g * Vector3(s.x * 0.37, -0.31, s.y * 0.22), Vector3(0.055, 0.6, 0.055), g.basis)
	a.balok(g * Vector3(0, -0.42, 0), Vector3(0.7, 0.03, 0.4), g.basis)
	# Baki dan isinya terlempar ke jalan: pisau, gunting, gergaji, dan mangkuk.
	a.pakai(Adonan.Sel.POLOS, Color(0.46, 0.5, 0.54, 0.03), 1.0)
	var baki: Basis = t.basis * Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 0.14)
	a.balok(t * Vector3(0.2, 0.05, 0.86), Vector3(0.56, 0.02, 0.36), baki)
	for s: float in [-1.0, 1.0]:
		a.balok(t * Vector3(0.2, 0.065, 0.86) + baki * Vector3(0, 0, s * 0.18), Vector3(0.56, 0.05, 0.015), baki)
		a.balok(t * Vector3(0.2, 0.065, 0.86) + baki * Vector3(s * 0.28, 0, 0), Vector3(0.015, 0.05, 0.36), baki)
	a.pakai(Adonan.Sel.POLOS, Color(0.72, 0.78, 0.84, 0.06), 1.0)
	for i: int in 9:
		var p: Vector3 = t * Vector3(-0.62 + 0.19 * float(i) + 0.1 * acak(i + 3), 0.017, 1.16 + 0.42 * (acak(i + 13) - 0.4))
		var b: Basis = Basis(Vector3.UP, acak(i + 23) * 6.0)
		a.balok(p, Vector3(0.2 + 0.08 * acak(i), 0.012, 0.022), b)
		if i % 3 == 0:
			a.balok(p + b * Vector3(0.03, 0, 0.0), Vector3(0.2, 0.012, 0.02), b * Basis(Vector3.UP, 0.35))
		elif i % 3 == 1:
			a.warna = Color(0.3, 0.2, 0.12, 0)
			a.balok(p + b * Vector3(-0.13, 0, 0), Vector3(0.09, 0.02, 0.03), b)
			a.warna = Color(0.72, 0.78, 0.84, 0.06)
	a.pakai(Adonan.Sel.POLOS, Color(0.55, 0.52, 0.44, 0), 1.0)
	a.batang(t * Vector3(-0.66, 0.09, 0.62), t * Vector3(-0.56, 0.14, 0.68), [[0.0, 0.05], [0.4, 0.1], [1.0, 0.13]], 8, [0.6, 0.9, 1.1])
	var o: Vector3 = t * Vector3(-0.35, 0, 1.0)
	Noda.genang(a, Vector2(o.x, o.z), 0.24, 0.012, Vector2(0.4, 1), 88.0, 0.4)


func _kursi_roda(a: Adonan, t: Transform3D) -> void:
	# Punggung kursinya ke pemain, -Z menghadap pintu.
	a.pakai(Adonan.Sel.LANTAI, kali(KAYU, 1.2), 1.0)
	a.balok(t * Vector3(0, 0.47, 0), Vector3(0.52, 0.045, 0.5), t.basis)
	for x: float in [-0.25, 0.25]:
		a.balok(t * Vector3(x, 0.78, 0.25), Vector3(0.05, 0.66, 0.05), t.basis * Basis(Vector3.RIGHT, 0.12))
		a.balok(t * Vector3(x, 0.7, -0.02), Vector3(0.06, 0.04, 0.52), t.basis)
		a.balok(t * Vector3(x, 0.58, -0.24), Vector3(0.045, 0.26, 0.045), t.basis)
		a.balok(t * Vector3(x, 0.28, -0.26), Vector3(0.045, 0.4, 0.045), t.basis * Basis(Vector3.RIGHT, 0.3))
	for y: float in [0.68, 0.82, 0.96, 1.07]:
		a.balok(t * Vector3(0, y, 0.24 + (y - 0.78) * 0.12), Vector3(0.5, 0.07, 0.025), t.basis)
	a.balok(t * Vector3(0, 0.12, -0.36), Vector3(0.46, 0.03, 0.18), t.basis)
	for s: float in [-1.0, 1.0]:
		_roda(a, t * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.33, 0.34, 0.1)), 0.33, 0.026, 8)
	a.batang(t * Vector3(-0.36, 0.34, 0.1), t * Vector3(0.36, 0.34, 0.1), [[0.0, 0.022], [1.0, 0.022]], 4)
	_roda(a, t * Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.5), Vector3(0, 0.1, -0.24)), 0.09, 0.018, 4)
	# Selimut di dudukannya, dan sabuk pergelangan yang sudah terbuka.
	a.pakai(KASA, Color(0.42, 0.3, 0.24, 0), 1.2)
	a.balok(t * Vector3(0.02, 0.51, 0.0), Vector3(0.46, 0.05, 0.44), t.basis)
	a.segiempat(t * Vector3(-0.2, 0.53, -0.23), t * Vector3(0.22, 0.53, -0.23), t * Vector3(0.26, 0.14, -0.3), t * Vector3(-0.1, 0.06, -0.33), -t.basis.z, a.warna, a.warna, kali(a.warna, 0.6), kali(a.warna, 0.6))
	a.segiempat(t * Vector3(-0.2, 0.53, -0.23), t * Vector3(0.22, 0.53, -0.23), t * Vector3(0.26, 0.14, -0.3), t * Vector3(-0.1, 0.06, -0.33), t.basis.z, kali(a.warna, 0.5), kali(a.warna, 0.5), kali(a.warna, 0.4), kali(a.warna, 0.4))
	a.pakai(Adonan.Sel.POLOS, Color(0.24, 0.13, 0.08, 0), 1.0)
	for s: float in [-1.0, 1.0]:
		a.balok(t * Vector3(s * 0.25, 0.73, -0.1), Vector3(0.09, 0.025, 0.06), t.basis)
		a.balok(t * Vector3(s * 0.31, 0.62, -0.1), Vector3(0.015, 0.22, 0.05), t.basis * Basis(Vector3.BACK, s * 0.2))


## Rangka tirai yang roboh dengan kainnya masih terpasang.
func _tirai_roboh(a: Adonan) -> void:
	var t: Transform3D = Transform3D(Basis(Vector3.UP, 0.5), v3(D.TIRAI_ROBOH, 0))
	# Rel atasnya masih tersangkut di bangku yang rebah, jadi kainnya menggantung miring dari
	# sana sebelum menumpuk di lantai. Dua tiangnya rebah ke belakang.
	var kiri: Vector3 = Vector3(-1.2, 0.54, -0.32)
	var kanan: Vector3 = Vector3(1.35, 0.07, -0.5)
	a.pakai(Adonan.Sel.POLOS, Color(0.36, 0.38, 0.43, 0), 1.0)
	a.batang(t * kiri, t * kanan, [[0.0, 0.036], [1.0, 0.036]], 5)
	a.batang(t * kiri, t * Vector3(-1.5, 0.05, -1.95), [[0.0, 0.036], [1.0, 0.036]], 5)
	a.batang(t * kanan, t * Vector3(1.05, 0.05, -2.2), [[0.0, 0.036], [1.0, 0.036]], 5)
	for u: Vector3 in [Vector3(-1.5, 0.05, -1.95), Vector3(1.05, 0.05, -2.2)]:
		a.batang(t * (u + Vector3(-0.3, 0, 0.05)), t * (u + Vector3(0.3, 0, -0.05)), [[0.0, 0.03], [1.0, 0.03]], 5)
	a.pakai(Adonan.Sel.POLOS, Color(0.36, 0.28, 0.16, 0), 1.0)
	for u: Vector3 in [kiri, kanan]:
		var luar: Vector3 = (kanan - kiri).normalized() * (1.0 if u == kanan else -1.0)
		a.batang(t * u, t * (u + luar * 0.17), [[0.0, 0.03], [0.35, 0.062], [0.7, 0.052], [1.0, 0.01]], 5)
	# Bangkunya.
	var b: Transform3D = Transform3D(Basis(Vector3.UP, -float(D.BANGKU[3])) * Basis(Vector3.BACK, PI * 0.5), v3(D.BANGKU[0], 0.21))
	a.pakai(Adonan.Sel.LANTAI, kali(KAYU, 1.1), 1.6)
	a.balok(b * Vector3(0, 0, 0), Vector3(0.4, 0.05, 0.4), b.basis)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		a.balok(b * Vector3(s.x * 0.16, 0.24, s.y * 0.16), Vector3(0.045, 0.44, 0.045), b.basis)
	# Kainnya: lipatan tegak dari rel, dan setumpuk lipatan lebar di lantai.
	const N: int = 18
	var titik: Callable = func(i: int, j: int) -> Vector3:
		var u: float = float(i) / float(N)
		var r: Vector3 = (kiri as Vector3).lerp(kanan, 0.05 + 0.9 * u)
		var lipat: float = 1.0 if i % 2 else 0.0
		match j:
			0:
				return t * (r + Vector3(0, 0.045, 0.0))
			1:
				return t * (r + Vector3(0, 0.0, 0.05 + 0.05 * lipat))
			2:
				return t * Vector3(r.x, r.y * 0.45 + 0.03, r.z + 0.1 + 0.11 * lipat)
			3:
				return t * Vector3(r.x + 0.03, 0.03 + 0.1 * lipat, r.z + 0.26 + 0.1 * lipat)
			4:
				return t * Vector3(r.x + 0.1 * u, 0.13 + 0.07 * lipat - 0.04 * u, r.z + 0.48 + 0.08 * acak(i))
			5:
				return t * Vector3(r.x * 1.03 + 0.12, 0.03 + 0.08 * lipat, r.z + 0.72 + 0.16 * acak(i + 7))
		return t * Vector3(r.x * 1.05 + 0.16, 0.02, r.z + 1.0 + 0.3 * acak(i + 3) + 0.2 * sin(u * 5.0))
	var warna: Callable = func(i: int, j: int) -> Color:
		var u: float = float(i) / float(N)
		var merah: float = smoothstep(0.35, 0.8, u + 0.09 * float(j) - 0.12 + 0.12 * (acak(i * 3 + j) - 0.5))
		var k: float = [1.0, 0.85, 0.8, 0.6, 1.0, 0.75, 0.5][j] * (1.05 if i % 2 else 0.5)
		return kali(Color(0.9, 0.93, 0.84, 0).lerp(Color(0.6, 0.07, 0.07, 0.03), merah), k)
	a.pakai(KASA, BIASA, 1.1)
	for i: int in N:
		for j: int in 6:
			var q: Array[Vector3] = [titik.call(i, j), titik.call(i + 1, j), titik.call(i + 1, j + 1), titik.call(i, j + 1)]
			for m: float in ([1.0, -1.0] if j < 3 else [1.0]):
				a.segiempat(q[0], q[1], q[2], q[3], (t.basis.z * (1.0 if j < 3 else 0.2) + Vector3.UP * 0.7) * m, warna.call(i, j), warna.call(i + 1, j), warna.call(i + 1, j + 1), warna.call(i, j + 1))


## Lentera yang terlepas dari tangan orang yang lari, tongkat ketiaknya, dan sebelah sepatunya.
func _lentera_jatuh(a: Adonan) -> void:
	var p: Vector3 = v3(D.LENTERA_LANTAI, 0)
	_lentera(a, p + Vector3(0, 0.155, 0))
	# Tongkat ketiak: dua batang yang menyatu, dengan sandaran di ujungnya.
	a.pakai(Adonan.Sel.LANTAI, Color(1.0, 0.8, 0.58, 0.03), 1.4)
	for u: Array in [[Vector3(0.75, 0.03, 0.5), 0.7], [Vector3(0.25, 0.05, 0.85), -0.35]]:
		var b: Basis = Basis(Vector3.UP, u[1])
		var c: Vector3 = p + (u[0] as Vector3)
		for z: float in [-1.0, 1.0]:
			a.batang(c + b * Vector3(-0.1, 0, z * 0.02), c + b * Vector3(0.62, 0, z * 0.09), [[0.0, 0.02], [1.0, 0.018]], 4)
		a.batang(c + b * Vector3(-0.62, 0, 0), c + b * Vector3(-0.08, 0, 0), [[0.0, 0.024], [1.0, 0.026]], 4)
		a.balok(c + b * Vector3(0.24, 0, 0), Vector3(0.035, 0.03, 0.13), b)
		a.balok(c + b * Vector3(0.64, 0, 0), Vector3(0.06, 0.05, 0.27), b)
	a.pakai(Adonan.Sel.LANTAI, Color(1.1, 0.92, 0.7, 0), 3.0)
	a.batang(p + Vector3(-0.35, 0.05, 0.4), p + Vector3(-0.08, 0.045, 0.52), [[0.0, 0.045], [0.4, 0.055], [0.8, 0.05], [1.0, 0.012]], 6)
	a.pakai(Adonan.Sel.POLOS, Noda.warna(0.3), 1.0)
	_bercak(a, p + Vector3(0.45, 0.014, 0.1), Vector3(0.2, 0, 0), Vector3(0, 0, 0.12), 41, 8, 0.8)
	for i: int in 3:
		Noda.cap(a, Vector2(p.x + 0.7 + 0.34 * float(i), p.z - 0.25 - 0.3 * float(i)), Vector2(-0.6, 0.6), 0.02, i % 2 == 0, 1.15, float(i) + 51.0, 0.8, 0.2)


# ------------------------------------------------------------------ sudut Si Penggali

## Mayat terbungkus kain dan diikat tali.
func _mayat(a: Adonan, t: Transform3D, w: Color) -> void:
	a.pakai(KASA, w, 1.3)
	a.batang(t * Vector3(-0.88, 0, 0), t * Vector3(0.9, 0.01, 0), [[0.0, 0.05, 0.08], [0.06, 0.12, 0.1], [0.3, 0.1, 0.12], [0.48, 0.12, 0.17], [0.62, 0.13, 0.19], [0.78, 0.13, 0.22], [0.85, 0.07, 0.09], [0.9, 0.1, 0.1], [0.96, 0.1, 0.09], [1.0, 0.04, 0.04]], 7, [0.7, 0.95, 0.8, 0.95, 0.85, 1.0, 0.7, 1.0, 1.0, 0.8])
	a.pakai(Adonan.Sel.POLOS, Color(0.33, 0.25, 0.16, 0), 1.0)
	for u: Array in [[-0.62, 0.125], [-0.25, 0.14], [0.2, 0.17], [0.62, 0.1]]:
		var x: float = u[0]
		a.batang(t * Vector3(x - 0.018, 0, 0), t * Vector3(x + 0.018, 0, 0), [[0.0, float(u[1]) * 0.98, float(u[1]) * 1.32], [1.0, float(u[1]) * 0.98, float(u[1]) * 1.32]], 7)


func _peti(a: Adonan, c: Vector3, u: Vector3, b: Basis, w: Color = KAYU) -> void:
	a.pakai(Adonan.Sel.LANTAI, w, 1.25)
	a.balok(c + Vector3(0, u.y * 0.5, 0), u - Vector3(0.03, 0, 0.03), b)
	a.pakai(Adonan.Sel.LANTAI, kali(w, 1.25), 1.7)
	for y: float in [0.05, u.y - 0.05]:
		a.balok(c + Vector3(0, y, 0), Vector3(u.x + 0.01, 0.09, u.z + 0.01), b)
	for x: float in [-1.0, 1.0]:
		a.balok(c + b * Vector3(x * (u.x * 0.5 - 0.05), u.y * 0.5, 0), Vector3(0.09, u.y, u.z + 0.015), b)


func _sudut_penggali() -> void:
	var a: Adonan = _adonan()
	# Meja gelar: dua peti, papan, dan kain lusuh. Dagangannya sudah ditata.
	var p: Array = D.PETI
	var c: Vector3 = v3(p[0], 0)
	var b: Basis = Basis(Vector3.UP, -float(p[3]))
	var u: Vector2 = p[1]
	var y: float = p[2]
	for s: float in [-1.0, 1.0]:
		_peti(a, c + b * Vector3(s * 0.42, 0, 0), Vector3(0.52, y - 0.06, 0.52), b * Basis(Vector3.UP, s * 0.05), Color(0.78, 0.66, 0.52, 0))
	a.pakai(Adonan.Sel.LANTAI, KAYU, 1.2)
	a.balok(c + Vector3(0, y - 0.03, 0), Vector3(u.x, 0.05, u.y), b)
	a.pakai(KASA, Color(0.42, 0.16, 0.14, 0), 1.0)
	a.balok(c + Vector3(0, y + 0.003, 0), Vector3(u.x * 0.86, 0.016, u.y + 0.03), b)
	for i: int in 8:
		var x: float = (float(i) - 3.5) * u.x * 0.86 / 8.0
		a.segiempat(c + b * Vector3(x - 0.078, y, u.y * 0.5 + 0.018), c + b * Vector3(x + 0.078, y, u.y * 0.5 + 0.018), c + b * Vector3(x + 0.078, y - 0.26 - 0.1 * acak(i), u.y * 0.5 + 0.03), c + b * Vector3(x - 0.078, y - 0.26 - 0.1 * acak(i + 1), u.y * 0.5 + (0.045 if i % 2 else 0.02)), b.z, a.warna, a.warna, kali(a.warna, 0.6), kali(a.warna, 0.5))
	var o: Vector3 = c + Vector3(0, y + 0.012, 0)
	for i: int in 3:
		_toples(a, o + b * Vector3(-0.42 + 0.2 * float(i), 0, -0.1 + 0.06 * float(i % 2)), b.z, 0.07 + 0.012 * float(i % 2), 0.2 + 0.05 * float(i % 2), i + 1, 0.9, i % 3)
	_tengkorak(a, o + b * Vector3(0.22, 0, -0.06), (b.z + b.x * 0.3).normalized())
	a.pakai(Adonan.Sel.POLOS, Color(0.62, 0.65, 0.72, 0.05), 1.0)
	for i: int in 4:
		a.balok(o + b * Vector3(0.02 + 0.06 * float(i), 0.008, 0.17), Vector3(0.016, 0.012, 0.2 - 0.03 * float(i % 3)), b * Basis(Vector3.UP, 0.15 * float(i % 3 - 1)))
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
	for i: int in 5:
		a.batang(o + b * Vector3(0.38 + 0.05 * float(i % 3), 0.0, 0.14 + 0.05 * float(i / 3)), o + b * Vector3(0.38 + 0.05 * float(i % 3), 0.012 * float(1 + i % 2), 0.14 + 0.05 * float(i / 3)), [[0.0, 0.022], [1.0, 0.022]], 6)
	_lilin(a, o + b * Vector3(0.58, 0, -0.14), 0.2)
	_lilin(a, o + b * Vector3(0.5, 0, -0.2), 0.12)
	_lilin(a, o + b * Vector3(-0.6, 0, 0.12), 0.16)
	# Tumpukan peti, karung, dan sekop bertanah: jalurnya memang lewat pintu ini.
	var k: Array = D.TUMPUKAN
	var kc: Vector3 = v3(k[0], 0)
	_peti(a, kc, Vector3(1.08, 0.58, 1.1), Basis.IDENTITY, Color(0.7, 0.62, 0.55, 0))
	_peti(a, kc + Vector3(-0.08, 0.58, 0.05), Vector3(0.8, 0.5, 0.72), Basis(Vector3.UP, 0.22), Color(0.8, 0.68, 0.55, 0))
	a.pakai(Adonan.Sel.LANTAI, KAYU, 1.6)
	a.batang(Vector3(-4.85, 0.3, -33.75), Vector3(-4.95, 1.75, -34.38), [[0.0, 0.02], [1.0, 0.018]], 5)
	a.balok(Vector3(-4.955, 1.76, -34.38), Vector3(0.22, 0.045, 0.045))
	a.pakai(Adonan.Sel.POLOS, Color(0.3, 0.27, 0.25, 0), 1.0)
	a.pelat(PackedVector3Array([Vector3(-4.96, 0.34, -33.74), Vector3(-4.74, 0.34, -33.74), Vector3(-4.75, 0.1, -33.66), Vector3(-4.85, 0.0, -33.62), Vector3(-4.95, 0.1, -33.66)]), Vector3(0, 0.01, 0.025))
	# Usungan dengan satu kiriman.
	var s: Array = D.USUNGAN
	var sc: Vector3 = v3(s[0], 0)
	var sb: Basis = Basis(Vector3.UP, -float(s[3]))
	a.pakai(Adonan.Sel.LANTAI, KAYU, 1.5)
	for z: float in [-0.25, 0.25]:
		a.balok(sc + sb * Vector3(0, 0.2, z), Vector3(2.0, 0.055, 0.055), sb)
		for x: float in [-0.7, 0.7]:
			a.balok(sc + sb * Vector3(x, 0.09, z), Vector3(0.055, 0.18, 0.055), sb)
	a.pakai(KASA, Color(0.5, 0.46, 0.36, 0), 1.0)
	a.balok(sc + Vector3(0, 0.22, 0), Vector3(1.7, 0.03, 0.52), sb)
	_mayat(a, Transform3D(sb, sc + Vector3(0, 0.35, 0)), Color(0.8, 0.77, 0.66, 0))
	_pasang(a)
	# Gerobak dengan dua kiriman lagi di sisi seberang.
	var g: Adonan = _adonan()
	var gr: Array = D.GEROBAK
	var gc: Vector3 = v3(gr[0], 0)
	var gb: Basis = Basis(Vector3.UP, -float(gr[3]))
	g.pakai(Adonan.Sel.LANTAI, KAYU, 1.2)
	g.balok(gc + Vector3(0, 0.5, 0), Vector3(1.75, 0.07, 0.74), gb)
	for z: float in [-0.37, 0.37]:
		g.balok(gc + gb * Vector3(-0.15, 0.46, z), Vector3(2.4, 0.08, 0.06), gb)
		g.balok(gc + gb * Vector3(0, 0.66, z), Vector3(1.75, 0.07, 0.04), gb)
		for x: float in [-0.8, -0.27, 0.27, 0.8]:
			g.balok(gc + gb * Vector3(x, 0.58, z), Vector3(0.045, 0.2, 0.045), gb)
	g.balok(gc + gb * Vector3(-1.05, 0.22, 0.0), Vector3(0.06, 0.44, 0.06), gb)
	for z: float in [-0.47, 0.47]:
		var w: Vector3 = gc + gb * Vector3(0.25, 0.4, z)
		for i: int in 12:
			var d0: Vector3 = gb * Vector3(cos(TAU * float(i) / 12.0), sin(TAU * float(i) / 12.0), 0)
			var d1: Vector3 = gb * Vector3(cos(TAU * float(i + 1) / 12.0), sin(TAU * float(i + 1) / 12.0), 0)
			g.batang(w + d0 * 0.37, w + d1 * 0.37, [[0.0, 0.035], [1.0, 0.035]], 4)
			if i % 2 == 0:
				g.batang(w, w + d0 * 0.37, [[0.0, 0.025], [1.0, 0.018]], 3)
		g.batang(w - gb.z * 0.07, w + gb.z * 0.07, [[0.0, 0.07], [1.0, 0.07]], 6)
	_mayat(g, Transform3D(gb, gc + gb * Vector3(0, 0.66, -0.17)), Color(0.74, 0.74, 0.68, 0))
	_mayat(g, Transform3D(gb * Basis(Vector3.UP, PI + 0.06), gc + gb * Vector3(-0.03, 0.68, 0.17)), Color(0.82, 0.76, 0.62, 0))
	_pasang(g)


# ------------------------------------------------------------------ pintu keluar

func _pintu() -> void:
	for i: int in 2:
		var s: float = -1.0 if i == 0 else 1.0
		var engsel: Node3D = Node3D.new()
		engsel.position = Vector3(s * D.PINTU_LEBAR, 0, D.BELAKANG - 0.12)
		add_child(engsel)
		_daun.append(engsel)
		var a: Adonan = _adonan()
		var x: float = -s * 0.75
		# Celah selebar telapak di bawah pintu: cukup untuk sesuatu yang tidak bertulang.
		a.pakai(Adonan.Sel.LANTAI, Color(0.5, 0.45, 0.42, 0), 0.75)
		a.balok(Vector3(x, 1.59, -0.01), Vector3(1.48, 2.98, 0.07))
		for k: int in 5:
			a.pakai(Adonan.Sel.LANTAI, kali(Color(1.05, 0.95, 0.88, 0), 0.82 + 0.3 * acak(k + i * 7)), 0.75)
			a.balok(Vector3(x - 0.592 + 0.296 * float(k), 1.59, 0.032 + 0.008 * float(k % 2)), Vector3(0.28, 2.98 - 0.03 * float(k % 3), 0.03))
		a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
		for y: float in [0.45, 1.75, 2.75]:
			a.balok(Vector3(x - s * -0.05, y, 0.065), Vector3(1.36, 0.1, 0.03))
			for k: int in 4:
				a.batang(Vector3(x - 0.5 + 0.33 * float(k), y, 0.075), Vector3(x - 0.5 + 0.33 * float(k), y, 0.105), [[0.0, 0.032], [1.0, 0.014]], 5)
		a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
		a.batang(Vector3(-s * 1.33, 1.12, 0.06), Vector3(-s * 1.33, 1.12, 0.12), [[0.0, 0.06], [1.0, 0.035]], 6)
		a.pakai(Adonan.Sel.POLOS, Color(1.0, 0.52, 0.18, 0.95), 1.0)
		a.segiempat(Vector3(-s * 1.5, 0.0, 0.052), Vector3(0, 0.0, 0.052), Vector3(0, 0.1, 0.052), Vector3(-s * 1.5, 0.1, 0.052), Vector3.BACK, a.warna, a.warna, Color(0.9, 0.36, 0.1, 0.7), Color(0.9, 0.36, 0.1, 0.7))
		# Telapak tangan merah: didorong dulu, baru merayap lewat bawah.
		a.pakai(Adonan.Sel.POLOS, LENDIR, 1.0)
		_telapak(a, Vector3(x - s * 0.35, 1.45 + 0.12 * float(i), 0.085), Vector3(0.12, 0.02 * s, 0), Vector3(-0.02 * s, 0.12, 0), LENDIR, 1.6)
		_telapak(a, Vector3(x - s * 0.1, 0.72 - 0.1 * float(i), 0.085), Vector3(0.12, 0.03, 0), Vector3(-0.03, 0.12, 0), LENDIR, 2.4)
		_pasang(a, false, null, engsel)
	# Cahaya bocor lewat celah bawah.
	var c: Adonan = _adonan()
	c.pakai(Adonan.Sel.POLOS, Color(1.0, 0.55, 0.2, 0.9), 1.0)
	c.segiempat(Vector3(-1.45, 0.012, D.BELAKANG - 0.3), Vector3(1.45, 0.012, D.BELAKANG - 0.3), Vector3(1.45, 0.095, D.BELAKANG - 0.3), Vector3(-1.45, 0.095, D.BELAKANG - 0.3), Vector3.BACK)
	c.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for x: float in [-1.72, 1.72]:
		c.balok(Vector3(x, 1.28, D.BELAKANG + 0.29), Vector3(0.1, 0.3, 0.14))
	_pasang(c, false)
	# Palang kayu dipasang dari sisi ini: seseorang menahan pintu supaya tidak dibuka dari dalam.
	_palang = Node3D.new()
	_palang.position = Vector3(-1.8, 1.28, D.BELAKANG + 0.33)
	add_child(_palang)
	var p: Adonan = _adonan()
	p.pakai(Adonan.Sel.LANTAI, Color(1.15, 1.0, 0.85, 0), 1.1)
	p.balok(Vector3(1.8, 0, 0), Vector3(3.9, 0.19, 0.12))
	_pasang(p, false, null, _palang)


# ------------------------------------------------------------------ jejak daging

## Titik-titik halus di sepanjang jalur, berjarak rata.
static func alur(titik: Array[Vector2], jarak: float) -> Array[Vector2]:
	var isi: Array[Vector2] = []
	for i: int in titik.size() - 1:
		var n: int = maxi(1, int(titik[i].distance_to(titik[i + 1]) / jarak))
		for k: int in n:
			isi.append(titik[i].cubic_interpolate(titik[i + 1], titik[maxi(i - 1, 0)], titik[mini(i + 2, titik.size() - 1)], float(k) / float(n)))
	isi.append(titik[-1])
	return isi


func _jejak() -> void:
	# Dari galeri: sudah kering. Ia masuk ke toples besar untuk berendam.
	var tua: Adonan = _adonan()
	tua.pakai(Adonan.Sel.POLOS, LENDIR_TUA, 1.0)
	var kering: Array[Vector2] = alur([Vector2(0.35, 1.3), Vector2(0.55, -1.2), Vector2(-0.35, -3.6), Vector2(-0.75, -5.6), Vector2(-1.3, -7.2), Vector2(-1.85, -8.3)], 0.5)
	Noda.seret(tua, kering, 0.24, 0.014, 5.0, 0.4)
	for i: int in range(1, kering.size() - 1, 2):
		var m: Vector2 = (kering[i + 1] - kering[i]).normalized()
		var sm: Vector2 = m.orthogonal() * (0.34 if i % 4 == 1 else -0.34)
		Noda.cap(tua, kering[i] + sm * (0.8 + 0.5 * acak(i)), m.rotated((acak(i + 5) - 0.5) * 1.1), 0.026, i % 4 == 1, 1.05 + 0.25 * acak(i + 9), float(i), 0.5 * acak(i + 2), 0.55)
	# Dari toples ke pintu: basah dan segar.
	var a: Adonan = _adonan()
	var b: Adonan = _adonan()
	var titik: Array[Vector2] = [Vector2(-1.9, -8.7), Vector2(-1.1, -9.3), Vector2(0.3, -10.6), Vector2(1.0, -13.0), Vector2(0.5, -16.0), Vector2(-0.9, -19.0), Vector2(-1.7, -21.4), Vector2(-1.3, -23.2), Vector2(0.9, -25.2), Vector2(3.1, -26.4), Vector2(3.55, -27.6), Vector2(2.3, -29.6), Vector2(0.7, -31.6), Vector2(0.1, -33.4), Vector2(0.0, -34.95)]
	var basah: Array[Vector2] = alur(titik, 0.42)
	var tengah: int = basah.size() / 2
	for k: int in 2:
		var g: Adonan = a if k == 0 else b
		var potong: Array[Vector2] = basah.slice(0, tengah + 1) if k == 0 else basah.slice(tengah)
		# Seretannya tidak pernah sama lebar: ia menarik diri, berhenti, lalu terangkat. Di
		# sela-selanya hanya tersisa cap telapak.
		var ke: int = 0
		var giliran: int = k
		while ke < potong.size() - 2:
			var ukur: Array = [[0.4, 8], [0.22, 4], [0.34, 6], [0.17, 5], [0.44, 7], [0.26, 4]][giliran % 6]
			Noda.seret(g, potong.slice(ke, mini(ke + int(ukur[1]) + 1, potong.size())), float(ukur[0]), 0.014, 40.0 + float(k) * 7.0 + float(giliran) * 3.1, 0.12 * float(giliran % 2))
			ke += int(ukur[1]) + (1 if giliran % 2 and giliran > 2 else 0)
			giliran += 1
		for i: int in range(0, potong.size() - 1):
			var m: Vector2 = (potong[i + 1] - potong[i]).normalized()
			var o: Vector2 = m.orthogonal()
			var h: float = acak(i * 5 + k * 77)
			# Kilap basah yang pendek.
			if i % 5 == 0:
				g.pakai(Adonan.Sel.POLOS, Noda.KILAP, 1.0)
				var c: Vector2 = potong[i] + o * (h - 0.5) * 0.16
				g.segiempat(v3(c, 0.027), v3(c + m * 0.1 + o * 0.022, 0.027), v3(c + m * 0.26, 0.027), v3(c + m * 0.12 - o * 0.018, 0.027), Vector3.UP)
			# Telapak yang menarik badan, bergantian kiri dan kanan.
			if i % 3 == 1:
				var ki: bool = (i / 3) % 2 == 0
				Noda.cap(g, potong[i] + o * (0.34 + 0.24 * h) * (-1.0 if ki else 1.0), m.rotated((0.8 if ki else -0.8) * (h - 0.3)), 0.028, ki, 1.1 + 0.3 * h, float(i) + 9.0, 0.3 + 0.7 * h, 0.05 + 0.35 * acak(i + 31))
			if h > 0.55:
				g.pakai(Adonan.Sel.POLOS, Noda.warna(0.3 + 0.4 * acak(i + 77)), 1.0)
				_bercak(g, v3(potong[i] + o * (h - 0.75) * 3.2, 0.016), v3(o, 0) * (0.05 + 0.06 * h), v3(m, 0) * 0.08, i, 6, 0.8)
	# Genangan di tempat ia berhenti: di depan ranjang yang kosong, dan di kaki pintu.
	for u: Array in [[Vector2(-1.5, -23.0), 0.5], [Vector2(0.05, -34.0), 0.62]]:
		Noda.genang(b, u[0], u[1], 0.028, Vector2(1, 0.12), float(u[1]) * 21.0, 0.0, 1.5)
	_pasang(tua, false)
	_pasang(a, false)
	_pasang(b, false)


# ------------------------------------------------------------------ cahaya

func _cahaya() -> void:
	var we: WorldEnvironment = WorldEnvironment.new()
	var e: Environment = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("0a0c10")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("5f7488")
	e.ambient_light_energy = 1.16
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_light_color = Color("18242c")
	e.fog_depth_begin = 10.0
	e.fog_depth_end = 42.0
	e.fog_density = 0.72
	we.environment = e
	add_child(we)
	var bulan: DirectionalLight3D = DirectionalLight3D.new()
	bulan.basis = Basis.looking_at(SINAR)
	bulan.light_color = Color("a9ccf0")
	bulan.light_energy = 1.9
	bulan.shadow_enabled = true
	bulan.shadow_bias = 0.05
	bulan.shadow_normal_bias = 0.8
	bulan.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	bulan.directional_shadow_max_distance = 38.0
	bulan.directional_shadow_fade_start = 1.0
	add_child(bulan)
	# Cahaya tepi yang hanya mengenai tokoh.
	for l: Array in [[Vector3(-24, 205, 0), Color("9fd8c8"), 0.7], [Vector3(-20, 20, 0), Color("cfd8ff"), 0.45]]:
		var tepi: DirectionalLight3D = DirectionalLight3D.new()
		tepi.rotation_degrees = l[0]
		tepi.light_color = l[1]
		tepi.light_energy = l[2]
		tepi.light_cull_mask = 2
		add_child(tepi)
	var hijau: Color = Color("b8d060")
	var hangat: Color = Color("ffab58")
	var dingin: Color = Color("7fb0d8")
	# letak, warna, energi, jarak, berkedip
	for l: Array in [
		[Vector3(0.3, 2.3, -3.2), Color("d8d08a"), 3.3, 8.0, false], [Vector3(-0.9, 1.5, -8.0), hijau, 2.0, 6.5, false],
		[Vector3(-3.6, 1.7, -12.4), hangat, 2.0, 6.5, true], [Vector3(3.7, 1.75, -15.4), hangat, 2.0, 6.5, true],
		[Vector3(-3.6, 1.7, -24.4), hangat, 2.1, 6.5, true], [Vector3(4.6, 1.5, -23.6), hangat, 1.7, 5.0, true],
		[Vector3(3.6, 1.7, -30.4), hangat, 1.8, 6.0, true], [Vector3(-2.4, 1.6, -32.6), hangat, 2.3, 6.5, true],
		[Vector3(1.6, 2.4, -33.3), hangat, 2.4, 7.5, true], [Vector3(D.LENTERA_LANTAI.x + 0.2, 0.7, D.LENTERA_LANTAI.y + 0.2), hangat, 1.7, 4.6, true], [Vector3(0.8, 4.2, -19.5), dingin, 1.3, 11.0, false],
	]:
		var o: OmniLight3D = OmniLight3D.new()
		o.position = l[0]
		o.light_color = l[1]
		o.light_energy = l[2]
		o.omni_range = l[3]
		o.omni_attenuation = 1.2
		add_child(o)
		if l[4]:
			_lampu.append([o, l[2], float(_lampu.size()) * 2.1])
	_berkas()


## Berkas sinar bulan dan lingkar cahaya di sekitar api.
func _berkas() -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad: Callable = func(p: Array, w: Array) -> void:
		for k: int in [0, 1, 2, 0, 2, 3]:
			st.set_color(w[k])
			st.add_vertex(p[k])
	# Ruas terakhir tidak diberi berkas: sinarnya akan menembus tembok ujung.
	for i: int in 7:
		if DIPAPAN.has([1.0, i]):
			continue
		var zc: float = D.tengah_ruas(i)
		var x: float = D.LEBAR - 0.02
		var titik: Callable = func(z: float, v: float, u: float) -> Vector3:
			var p: Vector3 = Vector3(x, lerpf(2.2, 3.95, v), zc + z)
			return p + SINAR * ((p.y - 0.05) / -SINAR.y) * u
		var pekat: Callable = func(z: float, v: float, u: float) -> Color:
			# Palang jendela membelah sinarnya menjadi empat pita.
			var pita: float = 0.62 + 0.38 * cos(v * TAU * 4.0)
			var k: float = 0.05 * (1.0 - pow(absf(z) / 0.62, 2.0)) * pow(sin(PI * v), 0.7) * pow(1.0 - u, 0.85) * lerpf(pita, 1.0, u)
			return Color(0.5, 0.7, 0.95, maxf(k, 0.0))
		for m: int in 6:
			var z: float = -0.5 + 0.2 * float(m)
			for j: int in 8:
				for l: int in 4:
					var v0: float = float(j) / 8.0
					var v1: float = float(j + 1) / 8.0
					var u0: float = float(l) / 4.0
					var u1: float = float(l + 1) / 4.0
					quad.call([titik.call(z, v0, u0), titik.call(z, v1, u0), titik.call(z, v1, u1), titik.call(z, v0, u1)], [pekat.call(z, v0, u0), pekat.call(z, v1, u0), pekat.call(z, v1, u1), pekat.call(z, v0, u1)])
	# Bentuk jendelanya sendiri di lantai: lancip, terbelah palang dan kisi.
	var separuh: Callable = func(y: float) -> float:
		return 0.63 if y < 3.4 else (lerpf(0.63, 0.47, (y - 3.4) / 0.4) if y < 3.8 else lerpf(0.47, 0.0, (y - 3.8) / 0.25))
	for i: int in 8:
		if DIPAPAN.has([1.0, i]):
			continue
		var zc: float = D.tengah_ruas(i)
		var jatuh: Callable = func(z: float, y: float) -> Vector3:
			return Vector3(D.LEBAR, y, zc + z) + SINAR * ((y - 0.026) / -SINAR.y)
		for b: Array in [[2.3, 2.59], [2.65, 2.97], [3.03, 3.37], [3.43, 3.8], [3.8, 4.04]]:
			for s: float in [-1.0, 1.0]:
				var p: Array = [jatuh.call(s * 0.045, b[0]), jatuh.call(s * maxf(float(separuh.call(b[0])), 0.045), b[0]), jatuh.call(s * maxf(float(separuh.call(b[1])), 0.045), b[1]), jatuh.call(s * 0.045, b[1])]
				var w: Color = Color(0.5, 0.72, 1.0, 0.17 + 0.05 * acak(i * 11 + int(float(b[0]) * 10.0) + int(s)))
				var redup: Color = Color(w.r, w.g, w.b, w.a * 0.6)
				quad.call(p, [w, redup, redup, w])
	# Cahaya jingga yang merayap keluar dari bawah pintu, ke arah yang datang.
	var tepi: float = D.BELAKANG - 0.06
	for k: int in 6:
		var x0: float = lerpf(-1.48, 1.48, float(k) / 6.0)
		var x1: float = lerpf(-1.48, 1.48, float(k + 1) / 6.0)
		var c0: Color = Color(1.0, 0.45, 0.13, 0.5 * (1.0 - pow(absf(x0) / 1.7, 3.0)))
		var c1: Color = Color(1.0, 0.45, 0.13, 0.5 * (1.0 - pow(absf(x1) / 1.7, 3.0)))
		quad.call([Vector3(x0, 0.05, tepi), Vector3(x1, 0.05, tepi), Vector3(x1 * 1.15, 0.05, tepi + 0.45), Vector3(x0 * 1.15, 0.05, tepi + 0.45)], [c0, c1, Color(1.0, 0.42, 0.12, 0.16), Color(1.0, 0.42, 0.12, 0.16)])
		quad.call([Vector3(x0 * 1.15, 0.05, tepi + 0.45), Vector3(x1 * 1.15, 0.05, tepi + 0.45), Vector3(x1 * 1.5, 0.05, tepi + 1.7), Vector3(x0 * 1.5, 0.05, tepi + 1.7)], [Color(1.0, 0.42, 0.12, 0.16), Color(1.0, 0.42, 0.12, 0.16), Color(1, 0.4, 0.1, 0), Color(1, 0.4, 0.1, 0)])
	var m: MeshInstance3D = MeshInstance3D.new()
	m.mesh = st.commit()
	var b: ShaderMaterial = ShaderMaterial.new()
	b.shader = Shader.new()
	b.shader.code = KODE_BERKAS
	m.material_override = b
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	var h: SurfaceTool = SurfaceTool.new()
	h.begin(Mesh.PRIMITIVE_TRIANGLES)
	for l: Array in _halo:
		var w: Color = l[2]
		for i: int in 10:
			for k: Vector2 in [Vector2.ZERO, Vector2.from_angle(TAU * float(i) / 10.0), Vector2.from_angle(TAU * float(i + 1) / 10.0)]:
				h.set_color(w if k == Vector2.ZERO else Color(w.r, w.g, w.b, 0))
				h.set_uv(k * float(l[1]))
				h.add_vertex(l[0])
	var n: MeshInstance3D = MeshInstance3D.new()
	n.mesh = h.commit()
	var c: ShaderMaterial = ShaderMaterial.new()
	c.shader = Shader.new()
	c.shader.code = KODE_HALO
	n.material_override = c
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
