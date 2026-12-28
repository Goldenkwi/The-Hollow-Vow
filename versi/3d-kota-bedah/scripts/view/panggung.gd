extends Node3D
## Teater bedah, zona 4: bangku bertingkat berpagar, meja di tengah, dan penonton yang
## semuanya kerangka bekas meja itu. Pemain naik dari tangga bawah tanah, dan gerbang
## keluar gedung ada di seberangnya. Ukurannya diambil dari denah tabrakan di sim/teater.gd.
##
## Alpha pada warna titik berarti menyala sendiri, jadi 0 untuk benda biasa.
## Tiap sisi segi delapan digambar dalam acuan yang sama lalu diputar ke tempatnya:
## x sepanjang sisi, y ke atas, -z ke luar. Acuan sisi gerbang sama dengan dunia.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Noda := preload("res://versi/3d-kota-bedah/scripts/view/noda.gd")
const Tulang := preload("res://versi/3d-kota-bedah/scripts/view/tulang.gd")
const Tengkorak := preload("res://versi/3d-kota-bedah/scripts/view/tengkorak.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const T := preload("res://versi/3d-kota-bedah/scripts/sim/teater.gd")

const KAYU: Color = Color(1.0, 1.0, 1.0, 0.0)
const TUA: Color = Color(0.62, 0.6, 0.62, 0.0)
const UKIR: Color = Color(0.3, 0.175, 0.095, 0.0)
const UKIR_TUA: Color = Color(0.15, 0.088, 0.055, 0.0)
const BIBIR: Color = Color(0.56, 0.42, 0.3, 0.0)
const BESI: Color = Color(0.34, 0.35, 0.4, 0.0)
const BESI_TUA: Color = Color(0.1, 0.105, 0.13, 0.0)
const BAJA: Color = Color(0.72, 0.75, 0.82, 0.04)
const EMAS: Color = Color(0.85, 0.64, 0.25, 0.0)
const JENDELA: Color = Color(0.32, 0.62, 0.6, 0.85)
const DARAH: Color = Color(0.2, 0.014, 0.02, 0.0)
const DARAH_TUA: Color = Color(0.075, 0.01, 0.013, 0.0)
const KAPUR: Color = Color(0.62, 0.6, 0.52, 0.12)
const LILIN: Color = Color(0.8, 0.72, 0.55, 0.12)

## Sisi yang pagarnya terputus di tengah: di sini penonton dulu naik ke bangku.
const LORONG: Array[int] = [2, 5, 7]
const LORONG_LEBAR: float = 1.25
## Pagar yang jebol saat penonton berebut keluar: sisi * 10 + tingkat -> tengah lubangnya.
const JEBOL: Dictionary = {12: 1.7, 31: -2.4, 61: 2.6}

## Tanpa cahaya dan tanpa kabut: malam di luar gerbang dan semua nyala api. Alpha di sini
## berarti seberapa jauh titik itu bergoyang.
const SHADER_NYALA: String = """
shader_type spatial;
render_mode unshaded, fog_disabled, cull_back;
uniform sampler2D lembar : source_color, filter_nearest_mipmap, repeat_disable;
uniform float t = 0.0;
uniform vec2 petak = vec2(320.0, 180.0);
varying flat float sel;
void vertex() {
	vec3 v = VERTEX;
	float f = v.x * 3.1 + v.z * 5.7;
	v.y += COLOR.a * (sin(t * 11.0 + f * 7.0) * 0.03 + sin(t * 17.3 + f * 3.0) * 0.022);
	v.x += COLOR.a * sin(t * 7.0 + f * 5.0) * 0.018;
	vec4 p = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(v, 1.0);
	sel = UV2.x;
	if (p.w > 0.2) {
		p.xy = floor(p.xy / p.w * petak + 0.5) / petak * p.w;
	}
	POSITION = p;
}
void fragment() {
	vec2 uv = clamp(fract(UV), 0.002, 0.998);
	vec2 asal = vec2(mod(sel + 0.5, 8.0) - 0.5, floor((sel + 0.5) / 8.0));
	ALBEDO = textureLod(lembar, (floor(asal + 0.25) + uv) / 8.0, 1.0).rgb * COLOR.rgb;
}
"""

var bahan: ShaderMaterial = null
var bahan_nyala: ShaderMaterial = null
var bahan_sinar: StandardMaterial3D = null

var _api_semua: Adonan = null
var _sinar_semua: Adonan = null
var _bahan_bulan: StandardMaterial3D = null
var _daun: Array[MeshInstance3D] = []
var _rantai: MeshInstance3D = null
var _gantung: Node3D = null
var _tetes: MeshInstance3D = null
var _bulan: OmniLight3D = null
var _suasana: Environment = null
## [lampu, terang, fase] yang ikut berkedip bersama lilin.
var _kedip: Array = []
## [pagar, sisi, jarak dari tengah] yang disembunyikan saat kamera ada di belakangnya.
var _pagar_mesh: Array = []


static func v3(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


static func acak(n: float) -> float:
	return fposmod(sin(n * 12.9898 + 4.1) * 43758.5453, 1.0)


## Setengah panjang satu sisi segi delapan pada jarak tertentu dari tengah.
static func lebar(jarak: float) -> float:
	return jarak * tan(PI / float(T.SISI))


static func sisi(i: int) -> Transform3D:
	var k: Vector2 = T.arah_sisi(i)
	return Transform3D(Basis(Vector3.UP, atan2(-k.x, -k.y)), Vector3.ZERO)


static func abu(k: float, a: float = 0.0) -> Color:
	return Color(k, k, k, a)


static func gelap(w: Color, k: float) -> Color:
	return Color(w.r * k, w.g * k, w.b * k, w.a)


## Warna yang tampak di layar, untuk bahan yang tidak terkena cahaya.
static func layar(hex: String, a: float = 0.0) -> Color:
	var w: Color = Color(hex).srgb_to_linear() * 1.35
	return Color(minf(w.r, 1.0), minf(w.g, 1.0), minf(w.b, 1.0), a)


func siapkan() -> void:
	bahan = Adonan.bahan(0.0, 1.0)
	bahan_nyala = ShaderMaterial.new()
	bahan_nyala.shader = Shader.new()
	bahan_nyala.shader.code = SHADER_NYALA
	bahan_nyala.set_shader_parameter("lembar", Adonan.lembar())
	bahan_sinar = _bahan_tambah()
	_bahan_bulan = _bahan_tambah()
	_api_semua = Adonan.new()
	_sinar_semua = Adonan.new()
	_lantai()
	for i: int in T.SISI:
		if i != T.PINTU:
			_bangku(i)
			_pagar(i)
		if i != T.PINTU and i != T.GERBANG:
			_tembok(i)
	_atap()
	_lampu_gantung()
	_meja()
	_perabot()
	_papan_tulis()
	_mimbar()
	_tangga()
	_gerbang()
	_malam()
	_penonton()
	_cahaya()
	_pasang(_api_semua, false, Transform3D.IDENTITY, bahan_nyala)
	_pasang(_sinar_semua, false, Transform3D.IDENTITY, bahan_sinar)
	buka_pintu(0.0)
	perbarui(0.0)


func _bahan_tambah() -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.disable_fog = true
	return m


func _pasang(a: Adonan, bayang: bool = true, di: Transform3D = Transform3D.IDENTITY, b: Material = null) -> MeshInstance3D:
	var m: MeshInstance3D = MeshInstance3D.new()
	if a.banyak() > 0:
		m.mesh = a.jadi()
	m.material_override = bahan if b == null else b
	m.transform = di
	if not bayang:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


# --- Yang bergerak ----------------------------------------------------------------

func perbarui(t: float) -> void:
	bahan_nyala.set_shader_parameter("t", t)
	for l: Array in _kedip:
		(l[0] as OmniLight3D).light_energy = float(l[1]) * (1.0 + 0.07 * sin(t * 9.1 + float(l[2])) + 0.05 * sin(t * 23.7 + float(l[2]) * 2.3))
	_gantung.rotation = Vector3(sin(t * 0.6) * 0.012, 0, cos(t * 0.47) * 0.015)
	# Meja masih menetes ke ember di bawahnya.
	var u: float = fposmod(t, 2.4)
	_tetes.position.y = 0.76 - 4.9 * u * u
	_tetes.visible = _tetes.position.y > 0.24
	_sembunyikan_pagar()


## Pagar di antara kamera dan arena tidak digambar, supaya tidak menutupi pemain.
func _sembunyikan_pagar() -> void:
	var k: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	for p: Array in _pagar_mesh:
		var di: Vector3 = Vector3.ZERO
		if k != null:
			di = sisi(int(p[1])).affine_inverse() * k.global_position
		var di_belakang: bool = -di.z > float(p[2]) - 0.35 and absf(di.x) < lebar(-di.z) + 0.6
		if int(p[1]) == T.GERBANG and absf(di.x) < T.GERBANG_JALAN * 0.5 - 0.1:
			di_belakang = false
		(p[0] as MeshInstance3D).visible = not di_belakang


## Rantai lepas dulu, lalu kedua daun terayun ke luar dan cahaya bulan masuk.
func buka_pintu(u: float) -> void:
	var lepas: float = clampf(u / 0.18, 0.0, 1.0)
	_rantai.position.y = -1.42 * lepas * lepas
	_rantai.scale = Vector3(1.0 + 0.2 * lepas, 1.0 - 0.8 * lepas, 1.0)
	var buka: float = smoothstep(0.12, 1.0, u)
	_daun[0].rotation.y = buka * 1.62
	_daun[1].rotation.y = -buka * 1.5
	_bulan.light_energy = lerpf(2.7, 5.2, buka)
	_bahan_bulan.albedo_color = Color(1, 1, 1, lerpf(0.8, 1.0, buka))
	_suasana.ambient_light_energy = lerpf(0.95, 1.12, buka)


# --- Alat bantu gambar --------------------------------------------------------------

## Dinding tegak menghadap +z, dipecah petak supaya terang tiap titiknya bisa berbeda.
func _dinding(a: Adonan, x0: float, x1: float, y0: float, y1: float, z: float, cat: Callable, petak: float = 1.35) -> void:
	if x1 - x0 < 0.01 or y1 - y0 < 0.01:
		return
	var nx: int = maxi(1, roundi((x1 - x0) / petak))
	var ny: int = maxi(1, roundi((y1 - y0) / petak))
	for i: int in nx:
		for j: int in ny:
			var xa: float = lerpf(x0, x1, float(i) / float(nx))
			var xb: float = lerpf(x0, x1, float(i + 1) / float(nx))
			var ya: float = lerpf(y0, y1, float(j) / float(ny))
			var yb: float = lerpf(y0, y1, float(j + 1) / float(ny))
			a.segiempat(Vector3(xa, ya, z), Vector3(xb, ya, z), Vector3(xb, yb, z), Vector3(xa, yb, z), Vector3.BACK, cat.call(xa, ya), cat.call(xb, ya), cat.call(xb, yb), cat.call(xa, yb))


## Lubang berpuncak lengkung: titiknya dari kiri bawah, lewat atas, ke kanan bawah.
static func lengkung(w: float, bawah: float, duduk: float, puncak: float, n: int) -> Array[Vector2]:
	var t: Array[Vector2] = [Vector2(-w, bawah)]
	for i: int in n + 1:
		var s: float = PI * (1.0 - float(i) / float(n))
		t.append(Vector2(cos(s) * w, duduk + sin(s) * (puncak - duduk)))
	t.append(Vector2(w, bawah))
	return t


## Dinding yang berlubang satu, tanpa celah di tepinya.
func _dinding_lubang(a: Adonan, h: float, y0: float, y1: float, z: float, lubang: Array[Vector2], cat: Callable) -> void:
	var kiri: float = lubang[0].x
	var kanan: float = lubang[lubang.size() - 1].x
	_dinding(a, -h, kiri, y0, y1, z, cat)
	_dinding(a, kanan, h, y0, y1, z, cat)
	_dinding(a, kiri, kanan, y0, lubang[0].y, z, cat)
	for k: int in lubang.size() - 1:
		var p: Vector2 = lubang[k]
		var q: Vector2 = lubang[k + 1]
		if q.x > p.x + 0.001:
			a.segiempat(Vector3(p.x, p.y, z), Vector3(q.x, q.y, z), Vector3(q.x, y1, z), Vector3(p.x, y1, z), Vector3.BACK, cat.call(p.x, p.y), cat.call(q.x, q.y), cat.call(q.x, y1), cat.call(p.x, y1))


## Tebal dinding di dalam lubang, dari muka z0 ke belakang z1.
func _tebal_lubang(a: Adonan, lubang: Array[Vector2], z0: float, z1: float, kecil: float, muka: Color, dalam: Color, ambang: bool = true) -> void:
	var pusat: Vector2 = Vector2(0, (lubang[0].y + lubang[lubang.size() / 2].y) * 0.5)
	var n: int = lubang.size()
	for k: int in n if ambang else n - 1:
		var p: Vector2 = lubang[k]
		var q: Vector2 = lubang[(k + 1) % n]
		var pd: Vector2 = pusat + (p - pusat) * kecil
		var qd: Vector2 = pusat + (q - pusat) * kecil
		# Semua sisinya menghadap ke tengah lubang, termasuk ambang di bawahnya.
		var luar: Vector2 = pusat - (p + q) * 0.5
		a.segiempat(Vector3(p.x, p.y, z0), Vector3(q.x, q.y, z0), Vector3(qd.x, qd.y, z1), Vector3(pd.x, pd.y, z1), Vector3(luar.x, luar.y, 0.0), muka, muka, dalam, dalam)


## Bingkai menonjol di sekeliling lubang: satu balok tiap ruas.
func _bingkai_lubang(a: Adonan, lubang: Array[Vector2], z: float, w: float, tebal: float, selang: bool = false) -> void:
	for k: int in lubang.size() - 1:
		var p: Vector2 = lubang[k]
		var q: Vector2 = lubang[k + 1]
		var n: int = maxi(1, roundi(p.distance_to(q) / 0.62)) if selang else 1
		for j: int in n:
			var a0: Vector2 = p.lerp(q, float(j) / float(n))
			var a1: Vector2 = p.lerp(q, float(j + 1) / float(n))
			var d: Vector2 = (a1 - a0).normalized()
			var keluar: Vector2 = Vector2(-d.y, d.x)
			var lebar_ini: float = w * (1.28 if selang and j % 2 == 0 else 1.0)
			var simpan: Color = a.warna
			a.warna = gelap(simpan, 0.86 + 0.22 * acak(float(k * 7 + j) + z))
			a.balok(Vector3(0, 0, z) + _dua((a0 + a1) * 0.5 + keluar * lebar_ini * 0.5), Vector3(a0.distance_to(a1) + (0.0 if selang else w * 0.3), lebar_ini, tebal), Basis(Vector3.BACK, d.angle()))
			a.warna = simpan


static func _dua(p: Vector2, z: float = 0.0) -> Vector3:
	return Vector3(p.x, p.y, z)


## Garis kapur rata yang menghadap +z.
func _garis(a: Adonan, p: Vector2, q: Vector2, tebal: float, z: float) -> void:
	var n: Vector2 = (q - p).orthogonal().normalized() * tebal * 0.5
	a.segiempat(_dua(p - n, z), _dua(q - n, z), _dua(q + n, z), _dua(p + n, z), Vector3.BACK)


## Bidang rata menghadap +z dari titik tepi yang boleh cekung.
func _isi(a: Adonan, tepi: PackedVector2Array, z: float) -> void:
	var t: PackedInt32Array = Geometry2D.triangulate_polygon(tepi)
	for k: int in range(0, t.size(), 3):
		a.segitiga(_dua(tepi[t[k]], z), _dua(tepi[t[k + 1]], z), _dua(tepi[t[k + 2]], z), Vector3.BACK)


## Papan panel berbingkai, satu gambar utuh per papan.
func _panel(a: Adonan, asal: Vector3, kanan: Vector3, tinggi: float, luar: Vector3, bawah: Color, atas: Color, nomor: int) -> void:
	var l: float = kanan.length()
	var arah: Vector3 = kanan / l
	var mulai: float = 0.5 if nomor % 2 else 0.0
	a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3: return Vector3(mulai + clampf((v - asal).dot(arah) / l, 0.0, 1.0) * 0.5, 1.0 - (v.y - asal.y) / tinggi, float(Adonan.Sel.PANEL))
	var naik: Vector3 = Vector3(0, tinggi, 0)
	a.segiempat(asal, asal + kanan, asal + kanan + naik, asal + naik, luar, bawah, bawah, atas, atas)
	a.uv_khusus = Callable()


## Limas pipih, hiasan ukir di tengah papan.
func _permata(a: Adonan, p: Vector3, rx: float, ry: float, tebal: float) -> void:
	var t: Array[Vector3] = [p + Vector3(-rx, 0, 0), p + Vector3(0, -ry, 0), p + Vector3(rx, 0, 0), p + Vector3(0, ry, 0)]
	for k: int in 4:
		var q: Vector3 = t[k]
		var r: Vector3 = t[(k + 1) % 4]
		a.segitiga(q, r, p + Vector3(0, 0, tebal), (q + r) * 0.5 - p + Vector3(0, 0, 0.1))


## Tiang bubut: badan yang menggembung lalu mengecil. bentuk berisi [letak, pengali].
func _bubut(a: Adonan, p: Vector3, tinggi: float, r: float, bentuk: Array, segi: int = 4, bawah: float = 0.6) -> void:
	var c: Array[PackedVector3Array] = []
	var g: Array[float] = []
	for s: Array in bentuk:
		c.append(Adonan.cincin(p + Vector3(0, tinggi * float(s[0]), 0), Vector3.UP, r * float(s[1]), r * float(s[1]), segi))
		g.append(lerpf(bawah, 1.0, float(s[0])))
	a.sambung(c, g, false)


func _noda(a: Adonan, p: Vector2, u: Vector2, y: float, putar: float) -> void:
	var t: Array[Vector2] = []
	for i: int in 8:
		t.append(p + (Vector2.from_angle(TAU * float(i) / 8.0) * u * (0.72 + 0.5 * acak(float(i) + putar * 3.0 + p.x))).rotated(putar))
	var tepi: Color = gelap(a.warna, 0.55)
	for i: int in 8:
		a.segitiga(v3(p, y), v3(t[i], y), v3(t[(i + 1) % 8], y), Vector3.UP, a.warna, tepi, tepi)


## Bekas telapak tangan di bidang yang menghadap +z menurut t.
func _tapak(a: Adonan, t: Transform3D, kiri: bool) -> void:
	var s: float = -1.0 if kiri else 1.0
	var arah: Vector3 = t.basis.z
	var telapak: Array[Vector2] = [Vector2(-0.045, -0.06), Vector2(0.038, -0.065), Vector2(0.055, 0.0), Vector2(0.045, 0.042), Vector2(-0.045, 0.045), Vector2(-0.055, -0.01)]
	for k: int in range(1, 5):
		a.segitiga(t * _dua(telapak[0] * Vector2(s, 1)), t * _dua(telapak[k] * Vector2(s, 1)), t * _dua(telapak[k + 1] * Vector2(s, 1)), arah)
	for f: Array in [[-0.038, -0.052, 0.12], [-0.013, -0.018, 0.142], [0.013, 0.017, 0.138], [0.037, 0.054, 0.112], [0.05, 0.115, 0.03]]:
		var p: Vector2 = Vector2(float(f[0]) * s, 0.05 if float(f[2]) > 0.05 else -0.02)
		var q: Vector2 = Vector2(float(f[1]) * s, f[2])
		var n: Vector2 = (q - p).orthogonal().normalized() * 0.0095
		a.segiempat(t * _dua(p - n), t * _dua(q - n), t * _dua(q + n), t * _dua(p + n), arah)


static func _di_lantai(p: Vector2, ke: Vector2, y: float, besar: float) -> Transform3D:
	var d: Vector3 = v3(ke.normalized(), 0)
	return Transform3D(Basis(d.cross(Vector3.UP) * besar, d * besar, Vector3.UP * besar), v3(p, y))


## Bekas telapak kaki tulang: tumit, tepi luar, dan lima ruas jari yang terpisah. u 0..1 makin kering.
func _jejak_kaki(a: Adonan, t: Transform3D, kiri: bool, u: float) -> void:
	var s: float = -1.0 if kiri else 1.0
	a.pakai(Adonan.Sel.POLOS, Color(0.24, 0.02, 0.025, 0.05).lerp(Color(0.11, 0.045, 0.03, 0.0), u), 1.0)
	for f: Array in [[Vector2(0.0, -0.1), Vector2(0.006, -0.045), 0.021], [Vector2(0.018, -0.04), Vector2(0.026, 0.03), 0.009], [Vector2(-0.03, 0.03), Vector2(-0.034, 0.115), 0.011], [Vector2(-0.01, 0.036), Vector2(-0.01, 0.118), 0.007], [Vector2(0.007, 0.036), Vector2(0.01, 0.11), 0.007], [Vector2(0.023, 0.034), Vector2(0.029, 0.098), 0.007], [Vector2(0.037, 0.03), Vector2(0.046, 0.08), 0.007]]:
		var p: Vector2 = (f[0] as Vector2) * Vector2(s, 1)
		var q: Vector2 = (f[1] as Vector2) * Vector2(s, 1)
		var n: Vector2 = (q - p).orthogonal().normalized() * float(f[2])
		a.segiempat(t * _dua(p - n), t * _dua(q - n), t * _dua(q + n), t * _dua(p + n), t.basis.z)


## Nyala api di ruang dunia, atau di dalam a bila diisi.
func _api(p: Vector3, tinggi: float = 0.16, tujuan: Adonan = null) -> void:
	var a: Adonan = _api_semua if tujuan == null else tujuan
	var r: float = tinggi * 0.26
	var kuning: Color = Color(1.0, 0.74, 0.3, 0.25)
	var jingga: Color = Color(1.0, 0.36, 0.07, 0.0)
	a.pakai(Adonan.Sel.POLOS, kuning, 1.0)
	for k: int in 5:
		var s: float = TAU * float(k) / 5.0
		var u: float = TAU * float(k + 1) / 5.0
		var q: Vector3 = p + Vector3(cos(s) * r, tinggi * 0.36, sin(s) * r)
		var w: Vector3 = p + Vector3(cos(u) * r, tinggi * 0.36, sin(u) * r)
		var luar: Vector3 = (q + w) * 0.5 - p
		a.segitiga(q, w, p, Vector3(luar.x, -0.1, luar.z), kuning, kuning, jingga)
		a.segitiga(q, w, p + Vector3(0, tinggi, 0), Vector3(luar.x, 0.02, luar.z), kuning, kuning, Color(1.0, 0.5, 0.14, 1.0))


## Pendar hangat di sekitar api, menghadap ke +z menurut di.
func _pendar(di: Transform3D, r: float, w: Color, tujuan: Adonan = null) -> void:
	var a: Adonan = _sinar_semua if tujuan == null else tujuan
	var kosong: Color = Color(w.r, w.g, w.b, 0.0)
	for k: int in 10:
		var s: float = TAU * float(k) / 10.0
		var u: float = TAU * float(k + 1) / 10.0
		a.segitiga(di.origin, di * Vector3(cos(s) * r, sin(s) * r, 0), di * Vector3(cos(u) * r, sin(u) * r, 0), di.basis.z, w, kosong, kosong)


func _batang_lilin(a: Adonan, p: Vector3, tinggi: float, r: float = 0.032) -> void:
	a.pakai(Adonan.Sel.POLOS, LILIN, 1.0)
	a.batang(p, p + Vector3(0, tinggi, 0), [[0.0, r * 1.35], [0.25, r], [1.0, r * 0.92]], 5, [0.7, 0.9, 1.0])


## Tali dari titik ke titik.
func _tali(a: Adonan, titik: Array[Vector3], r: float = 0.018) -> void:
	a.pakai(Adonan.Sel.POLOS, Color(0.36, 0.26, 0.15, 0), 6.0)
	for k: int in titik.size() - 1:
		a.batang(titik[k], titik[k + 1], [[0.0, r], [1.0, r]], 3, [0.8 if k % 2 else 1.0, 1.0 if k % 2 else 0.8])


func _gulungan(a: Adonan, p: Vector3, r: float, lapis: int, tebal: float = 0.02) -> void:
	for j: int in lapis:
		var t: Array[Vector3] = []
		for k: int in 9:
			var s: float = TAU * float(k) / 8.0 + float(j) * 0.5
			t.append(p + Vector3(cos(s) * r * (1.0 - 0.09 * float(j % 2)), float(j) * tebal * 1.5, sin(s) * r * (1.0 - 0.09 * float(j % 2))))
		_tali(a, t, tebal)


# --- Lantai ------------------------------------------------------------------------

func _kurangi(p: PackedVector2Array, potong: PackedVector2Array) -> Array[PackedVector2Array]:
	if Geometry2D.intersect_polygons(p, potong).is_empty():
		return [p]
	return Geometry2D.clip_polygons(p, potong)


## Lantai menggelap menuju kaki bangku, dan paling terang di sekitar meja.
func _cat_lantai(p: Vector2) -> Color:
	var tepi: float = INF
	if p.y < -T.APOTEMA + 0.01:
		tepi = T.GERBANG_JALAN * 0.5 - absf(p.x)
	elif p.y > T.APOTEMA - 0.01:
		tepi = (lebar(p.y) - absf(p.x)) * 0.92
	else:
		for i: int in T.SISI:
			if i != T.PINTU and i != T.GERBANG:
				tepi = minf(tepi, T.APOTEMA - p.dot(T.arah_sisi(i)))
	var k: float = lerpf(0.42, 1.0, smoothstep(-0.05, 1.5, tepi)) * lerpf(1.06, 0.6, smoothstep(2.5, 8.5, p.length()))
	k *= 0.84 + 0.24 * acak(p.x * 1.3 + p.y * 7.7)
	return Color(k, k * 0.98, k * 0.97, 0.0)


func _lantai() -> void:
	var bagian: Array[Adonan] = [Adonan.new(), Adonan.new(), Adonan.new(), Adonan.new()]
	var l: float = T.luar_dinding()
	var g: float = T.GERBANG_JALAN * 0.5
	var arena: PackedVector2Array = PackedVector2Array()
	for i: int in T.SISI:
		arena.append(T.sudut(T.APOTEMA, i))
	var masuk: PackedVector2Array = PackedVector2Array([T.sudut(T.APOTEMA, T.PINTU), T.sudut(T.APOTEMA, T.PINTU + 1), T.sudut(l, T.PINTU + 1), T.sudut(l, T.PINTU)])
	var pergi: PackedVector2Array = PackedVector2Array([Vector2(-g, -T.APOTEMA), Vector2(g, -T.APOTEMA), Vector2(g, -l), Vector2(-g, -l)])
	var batu: PackedVector2Array = PackedVector2Array()
	for i: int in 16:
		batu.append(Vector2.from_angle(TAU * float(i) / 16.0) * 2.9)
	var lubang: PackedVector2Array = PackedVector2Array([Vector2(-T.TANGGA, T.TANGGA_DEPAN), Vector2(T.TANGGA, T.TANGGA_DEPAN), Vector2(T.TANGGA, l + 1.0), Vector2(-T.TANGGA, l + 1.0)])
	for x: int in range(-6, 6):
		for z: int in range(-10, 10):
			var petak: PackedVector2Array = PackedVector2Array([Vector2(x, z) * 1.6, Vector2(x + 1, z) * 1.6, Vector2(x + 1, z + 1) * 1.6, Vector2(x, z + 1) * 1.6])
			var a: Adonan = bagian[(1 if x >= 0 else 0) + (2 if z >= 0 else 0)]
			a.pakai(Adonan.Sel.LANTAI, KAYU, 0.5)
			for bidang: PackedVector2Array in [arena, masuk, pergi]:
				for p: PackedVector2Array in Geometry2D.intersect_polygons(petak, bidang):
					for q: PackedVector2Array in _kurangi(p, batu):
						for r: PackedVector2Array in _kurangi(q, lubang):
							var t: PackedInt32Array = Geometry2D.triangulate_polygon(r)
							for k: int in range(0, t.size(), 3):
								a.segitiga(v3(r[t[k]], 0), v3(r[t[k + 1]], 0), v3(r[t[k + 2]], 0), Vector3.UP, _cat_lantai(r[t[k]]), _cat_lantai(r[t[k + 1]]), _cat_lantai(r[t[k + 2]]))
	for a: Adonan in bagian:
		_pasang(a, false)
	_pelataran()


## Lingkaran batu di bawah meja, parit pembuangannya, dan jejak daging yang lewat.
func _pelataran() -> void:
	var a: Adonan = Adonan.new()
	var n: int = 24
	for i: int in n:
		var s: Vector2 = Vector2.from_angle(TAU * float(i) / float(n))
		var t: Vector2 = Vector2.from_angle(TAU * float(i + 1) / float(n))
		var g: float = 0.86 + 0.24 * acak(float(i) * 1.7)
		for c: Array in [[0.0, 0.9, 0.55, 0.62], [0.9, 2.0, 0.62, 0.92]]:
			a.pakai(Adonan.Sel.BATU, Color.WHITE, 0.6)
			var w0: Color = Color(float(c[2]), float(c[2]) * 0.88, float(c[2]) * 0.86, 0)
			var w1: Color = Color(float(c[3]), float(c[3]) * 0.94, float(c[3]) * 0.92, 0)
			a.segiempat(v3(s * float(c[0]), 0.004), v3(t * float(c[0]), 0.004), v3(t * float(c[1]), 0.004), v3(s * float(c[1]), 0.004), Vector3.UP, w0, w0, w1, w1)
		# Bibir dalam parit: miring dan lebih terang karena sering terinjak.
		a.pakai(Adonan.Sel.BATU, Color(1.1, 1.04, 1.0, 0.02), 1.1)
		a.segiempat(v3(s * 2.0, 0.004), v3(t * 2.0, 0.004), v3(t * 2.06, 0.022), v3(s * 2.06, 0.022), Vector3.UP, abu(0.8), abu(0.8), abu(1.15), abu(1.15))
		a.segiempat(v3(s * 2.06, 0.022), v3(t * 2.06, 0.022), v3(t * 2.12, 0.004), v3(s * 2.12, 0.004), Vector3.UP, abu(1.1), abu(1.1), abu(0.7), abu(0.7))
		# Parit: dinding batunya masih terlihat, dasarnya cairan yang mengental.
		a.pakai(Adonan.Sel.BATU, Color.WHITE, 1.4)
		a.segiempat(v3(s * 2.34, -0.1), v3(t * 2.34, -0.1), v3(t * 2.34, 0.01), v3(s * 2.34, 0.01), -v3(s, 0), abu(0.2), abu(0.2), abu(0.85), abu(0.85))
		a.segiempat(v3(s * 2.12, -0.1), v3(t * 2.12, -0.1), v3(t * 2.12, 0.004), v3(s * 2.12, 0.004), v3(s, 0), abu(0.2), abu(0.2), abu(0.6), abu(0.6))
		a.pakai(Adonan.Sel.POLOS, Color.WHITE, 1.0)
		var basah: float = 0.3 + 0.6 * acak(float(i) * 2.9)
		a.segiempat(v3(s * 2.12, -0.09), v3(t * 2.12, -0.09), v3(t * 2.34, -0.09), v3(s * 2.34, -0.09), Vector3.UP, Noda.warna(1.0), Noda.warna(1.0), Noda.warna(basah), Noda.warna(basah))
		# Ring luar: balok batu lengkung satu per satu, bertepi miring ke lantai kayu.
		a.pakai(Adonan.Sel.BATU, Color.WHITE, 0.9)
		var w: Color = Color(g, g * 0.96, g * 0.95, 0.01)
		a.segiempat(v3(s * 2.34, 0.01), v3(t * 2.34, 0.01), v3(t * 2.4, 0.034), v3(s * 2.4, 0.034), Vector3.UP, gelap(w, 0.8), gelap(w, 0.8), gelap(w, 1.25), gelap(w, 1.25))
		a.segiempat(v3(s * 2.4, 0.034), v3(t * 2.4, 0.034), v3(t * 2.84, 0.034), v3(s * 2.84, 0.034), Vector3.UP, w, w, gelap(w, 1.1), gelap(w, 1.1))
		a.segiempat(v3(s * 2.84, 0.034), v3(t * 2.84, 0.034), v3(t * 2.93, 0.0), v3(s * 2.93, 0.0), v3(s, 0.6), gelap(w, 0.75), gelap(w, 0.75), gelap(w, 0.3), gelap(w, 0.3))
		# Nat antar balok ring.
		a.pakai(Adonan.Sel.POLOS, Color(0.03, 0.026, 0.028, 0), 1.0)
		var k0: Vector2 = s.orthogonal() * 0.009
		a.segiempat(v3(s * 2.38 - k0, 0.0355), v3(s * 2.38 + k0, 0.0355), v3(s * 2.86 + k0, 0.0355), v3(s * 2.86 - k0, 0.0355), Vector3.UP)
		if i % 6 == 2:
			# Jeruji besi di empat tempat, menonjol sedikit di atas bibirnya.
			a.pakai(Adonan.Sel.POLOS, Color(0.2, 0.2, 0.23, 0), 1.0)
			for k: int in 5:
				var m: Vector2 = s.lerp(t, 0.1 + 0.2 * float(k)).normalized()
				a.balok(v3(m * 2.23, 0.016), Vector3(0.34, 0.022, 0.034), Basis(Vector3.UP, -m.angle()))
	# Yang lama sudah menghitam dan meresap, yang baru masih tebal di kaki meja.
	for q: Array in [[Vector2(-0.75, 1.5), 0.3, 0.55], [Vector2(-1.35, -0.7), 0.22, 0.6]]:
		Noda.genang(a, q[0], q[1], 0.012, Vector2.from_angle(float(q[1]) * 20.0), float(q[1]) * 9.0, q[2], 1.2)
	Noda.genang(a, Vector2(0.72, -1.0), 0.46, 0.0405, Vector2(0.3, -1.0).normalized(), 5.0, 0.05, 1.3)
	Noda.genang(a, Vector2(0.95, 0.95), 0.4, 0.0405, Vector2(-0.3, -1.0).normalized(), 14.0, 0.3, 1.25)
	# Ia naik lewat tangga yang sama, mampir ke meja, lalu pergi ke gerbang.
	var datang: Array[Vector2] = [Vector2(0.35, 13.2), Vector2(0.85, 11.2), Vector2(0.2, 8.4), Vector2(1.15, 5.6), Vector2(0.75, 3.1), Vector2(1.05, 0.9)]
	var pergi: Array[Vector2] = [Vector2(0.62, -1.0), Vector2(0.9, -2.6), Vector2(-0.35, -5.2), Vector2(0.55, -8.6), Vector2(-0.25, -11.8), Vector2(0.15, -15.2)]
	Noda.seret(a, datang, 0.27, 0.04, 3.0, 0.18)
	Noda.seret(a, pergi, 0.36, 0.04, 9.0)
	# Ia merayap dengan tangan: capnya berpasangan, tidak pernah sama jauh atau sama arah.
	var ke: int = 0
	for j: Array[Vector2] in [datang, pergi]:
		for k: int in j.size() - 1:
			var arah: Vector2 = j[k + 1] - j[k]
			for u: float in [0.16, 0.42, 0.74]:
				ke += 1
				var h: float = acak(float(ke) * 2.17)
				if h < 0.3:
					continue
				var ki: bool = ke % 2 == 0
				var p: Vector2 = j[k].lerp(j[k + 1], u) + arah.orthogonal().normalized() * (0.3 + 0.16 * h) * (1.0 if ki else -1.0)
				Noda.cap(a, p, arah.rotated((0.5 if ki else -0.5) * h), 0.041, ki, 1.15 + 0.2 * h, float(ke), acak(float(ke) * 5.1), 0.05 + 0.3 * acak(float(ke) * 3.3))
	# Mereka bangun dari meja satu per satu, lalu berjalan ke bangku dengan kaki tulang yang basah.
	for j: Array in [[Vector2(-1.0, 0.7), Vector2(-7.6, 2.4), 0.5], [Vector2(1.1, 0.6), Vector2(7.7, 1.2), -0.6], [Vector2(-0.9, -0.9), Vector2(-5.4, -5.6), -0.4], [Vector2(1.3, -0.5), Vector2(6.0, -5.2), 0.5], [Vector2(1.0, 1.4), Vector2(5.6, 5.8), 0.4]]:
		var maju: Vector2 = (j[1] as Vector2) - (j[0] as Vector2)
		var n_langkah: int = int(maju.length() / 0.46)
		for k: int in n_langkah:
			var u: float = float(k) / float(n_langkah)
			var lurus: Vector2 = maju.normalized()
			var tepi: float = 0.13 if k % 2 else -0.13
			var p: Vector2 = (j[0] as Vector2) + maju * u + lurus.orthogonal() * (tepi + sin(u * PI) * float(j[2]))
			_jejak_kaki(a, _di_lantai(p, lurus.rotated(0.12 * signf(tepi)), 0.037 if p.length() < 2.9 else 0.012, 1.25), k % 2 == 0, u)
	_pasang(a, false)


# --- Bangku -------------------------------------------------------------------------

func _bangku(i: int) -> void:
	var a: Adonan = Adonan.new()
	for t: int in T.TINGKAT:
		var d0: float = T.APOTEMA + T.DALAM * float(t)
		var y0: float = T.NAIK * float(t)
		var y1: float = y0 + T.NAIK
		var terang: float = [1.0, 0.86, 0.74, 0.64][t]
		var dekat: Array[Vector2] = T.potongan(i, d0)
		var jauh: Array[Vector2] = T.potongan(i, d0 + T.DALAM)
		for k: int in dekat.size():
			_muka_bangku(a, dekat[k], y0, -d0, terang, t, i)
			_injakan(a, dekat[k], jauh[k], y1, -d0, terang)
			# Bibir yang lebih terang, supaya tepinya terbaca saat melompat.
			a.pakai(Adonan.Sel.POLOS, Color(BIBIR.r, BIBIR.g, BIBIR.b, 0.1) * Color(1, 1, 1, 1), 1.0)
			a.balok(Vector3((dekat[k].x + dekat[k].y) * 0.5, y1 - 0.04, -d0 + 0.035), Vector3(dekat[k].y - dekat[k].x + 0.05, 0.12, 0.09))
			if t < T.TINGKAT - 1:
				var z: float = -(d0 + T.DALAM - 0.24)
				var tepi: Vector2 = Vector2(lerpf(dekat[k].x, jauh[k].x, 0.72) + 0.06, lerpf(dekat[k].y, jauh[k].y, 0.72) - 0.06)
				if LORONG.has(i):
					_kursi(a, tepi.x, -LORONG_LEBAR - 0.1, y1, z)
					_kursi(a, LORONG_LEBAR + 0.1, tepi.y, y1, z)
				else:
					_kursi(a, tepi.x, tepi.y, y1, z)
		if LORONG.has(i):
			# Palang pijakan di muka papan: di sini penonton biasa memanjat.
			for y: float in [0.33, 0.68]:
				a.pakai(Adonan.Sel.POLOS, gelap(UKIR, terang * 0.8), 1.0)
				a.balok(Vector3(0, y0 + y - 0.09, -d0 + 0.07), Vector3(1.5, 0.12, 0.14))
				a.pakai(Adonan.Sel.POLOS, gelap(BIBIR, 0.5 * terang), 1.0)
				a.balok(Vector3(0, y0 + y, -d0 + 0.1), Vector3(1.6, 0.06, 0.2))
		if i == T.GERBANG:
			for s: float in [-1.0, 1.0]:
				_ujung_bangku(a, Vector2(T.GERBANG_JALAN * 0.5 * s, -d0), Vector2(T.GERBANG_JALAN * 0.5 * s, -d0 - T.DALAM), t, Vector3(-s, 0, 0))
		elif i == T.PINTU + 1 or i == T.SISI - 1:
			var s: float = -1.0 if i == T.PINTU + 1 else 1.0
			_ujung_bangku(a, Vector2(lebar(d0) * s, -d0), Vector2(lebar(d0 + T.DALAM) * s, -d0 - T.DALAM), t, Vector3(s, 0, lebar(1.0)).normalized())
	if i != T.GERBANG:
		_tertinggal(a, i)
	_pasang(a, false, sisi(i))


func _muka_bangku(a: Adonan, r: Vector2, y0: float, z: float, terang: float, t: int, i: int) -> void:
	var n: int = maxi(1, roundi((r.y - r.x) / 1.17))
	var w: float = (r.y - r.x) / float(n)
	for k: int in n:
		var x: float = r.x + w * float(k)
		var g: float = terang * (0.84 + 0.2 * acak(float(i * 31 + t * 7 + k)))
		_panel(a, Vector3(x, y0, z), Vector3(w, 0, 0), T.NAIK, Vector3.BACK, abu(g * 0.42), abu(g), k + t)
		a.pakai(Adonan.Sel.POLOS, gelap(UKIR, terang * 0.8), 1.0)
		if t < 2:
			_permata(a, Vector3(x + w * 0.5, y0 + 0.52, z), 0.13, 0.2, 0.05)
		a.balok(Vector3(x, y0 + 0.5, z + 0.025), Vector3(0.11, 1.0, 0.06))
	a.balok(Vector3(r.y, y0 + 0.5, z + 0.025), Vector3(0.11, 1.0, 0.06))
	a.pakai(Adonan.Sel.POLOS, gelap(UKIR_TUA, terang * 0.8), 1.0)
	a.balok(Vector3((r.x + r.y) * 0.5, y0 + 0.07, z + 0.03), Vector3(r.y - r.x, 0.14, 0.07))


## Lantai satu tingkat. Papannya memanjang mengikuti sisi.
func _injakan(a: Adonan, p: Vector2, q: Vector2, y: float, z: float, terang: float) -> void:
	var n: int = maxi(1, roundi((q.y - q.x) / 1.8))
	a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3: return Vector3(v.z * 0.5, v.x * 0.5 + y * 0.37, float(Adonan.Sel.LANTAI))
	for k: int in n:
		var u0: float = float(k) / float(n)
		var u1: float = float(k + 1) / float(n)
		for j: int in 2:
			var e0: float = 0.62 * float(j)
			var e1: float = 0.62 if j == 0 else 1.0
			var g0: Color = abu(terang * (0.96 if j == 0 else 0.7))
			var g1: Color = abu(terang * (0.7 if j == 0 else 0.34))
			var titik: Array[Vector3] = []
			for c: Vector2 in [Vector2(u0, e0), Vector2(u1, e0), Vector2(u1, e1), Vector2(u0, e1)]:
				titik.append(Vector3(lerpf(lerpf(p.x, p.y, c.x), lerpf(q.x, q.y, c.x), c.y), y, z - T.DALAM * c.y))
			a.segiempat(titik[0], titik[1], titik[2], titik[3], Vector3.UP, g0, g0, g1, g1)
	a.uv_khusus = Callable()


## Bangku panjang di belakang tiap tingkat, setinggi lutut supaya bisa dilangkahi.
func _kursi(a: Adonan, x0: float, x1: float, y: float, z: float) -> void:
	if x1 - x0 < 0.5:
		return
	# Bibir depannya terang, supaya jelas siapa pun yang di situ sedang duduk di atas sesuatu.
	a.pakai(Adonan.Sel.POLOS, Color(BIBIR.r * 0.8, BIBIR.g * 0.8, BIBIR.b * 0.8, 0.06), 1.0)
	a.balok(Vector3((x0 + x1) * 0.5, y + 0.315, z + 0.185), Vector3(x1 - x0, 0.06, 0.03))
	a.pakai(Adonan.Sel.LANTAI, Color(0.86, 0.76, 0.66, 0.04), 0.9)
	a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3: return Vector3((v.z + v.y) * 0.9, v.x * 0.55, float(Adonan.Sel.LANTAI))
	a.balok(Vector3((x0 + x1) * 0.5, y + 0.315, z), Vector3(x1 - x0, 0.05, 0.36))
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, UKIR_TUA, 1.0)
	var n: int = maxi(2, roundi((x1 - x0) / 1.7) + 1)
	for k: int in n:
		a.balok(Vector3(lerpf(x0 + 0.1, x1 - 0.1, float(k) / float(n - 1)), y + 0.145, z), Vector3(0.07, 0.29, 0.28))


## Penutup samping bangku yang terlihat dari lorong pintu dan dari jalan ke gerbang.
func _ujung_bangku(a: Adonan, p: Vector2, q: Vector2, t: int, luar: Vector3) -> void:
	for j: int in t + 1:
		for k: int in 2:
			var c: Vector2 = p.lerp(q, float(k) * 0.5)
			var d: Vector2 = p.lerp(q, float(k + 1) * 0.5)
			var g: float = 0.88 + 0.14 * acak(float(t * 5 + j * 3 + k))
			_panel(a, Vector3(c.x, T.NAIK * float(j), c.y), Vector3(d.x - c.x, 0, d.y - c.y), T.NAIK, luar, abu(g * (0.4 if j == 0 else 0.7)), abu(g * (0.75 if j < t else 1.0)), k + j)
	a.pakai(Adonan.Sel.POLOS, gelap(UKIR, 0.85), 1.0)
	var b: Basis = Basis(Vector3.UP, atan2(luar.x, luar.z))
	var tinggi: float = T.NAIK * float(t + 1)
	a.balok(Vector3(p.x, tinggi * 0.5, p.y) + luar * 0.02, Vector3(0.17, tinggi, 0.12), b)
	var m: Vector2 = (p + q) * 0.5
	a.pakai(Adonan.Sel.POLOS, gelap(BIBIR, 0.7), 1.0)
	a.balok(Vector3(m.x, tinggi - 0.03, m.y) + luar * 0.03, Vector3(p.distance_to(q), 0.1, 0.08), b)


## Barang penonton hidup yang tertinggal saat mereka lari: topi, tongkat, mantel, buku.
func _tertinggal(a: Adonan, i: int) -> void:
	var isi: Dictionary = {
		1: [["topi", 0, -1.6], ["tongkat", 0, -0.9], ["mantel", 1, 2.4]],
		2: [["topi", 1, 2.6], ["buku", 0, -2.5]],
		3: [["mantel", 0, 2.5], ["topi", 1, 0.9], ["tongkat", 1, 1.6]],
		5: [["topi", 0, 2.3], ["tongkat", 0, 2.8], ["buku", 1, -2.2]],
		6: [["mantel", 0, -2.7], ["topi", 0, 2.7], ["topi", 1, -0.6]],
		7: [["topi", 0, -2.2], ["buku", 0, 2.4], ["mantel", 1, -2.9], ["tongkat", 0, -2.7]],
	}
	for b: Array in isi.get(i, []):
		var t: int = int(b[1])
		var p: Vector3 = Vector3(float(b[2]), T.NAIK * float(t + 1) + 0.34, -(T.APOTEMA + T.DALAM * float(t + 1) - 0.24))
		var putar: float = acak(float(b[2]) * 3.3 + float(i)) * TAU
		match String(b[0]):
			"topi":
				_topi(a, Transform3D(Basis(Vector3.UP, putar), p))
			"tongkat":
				# Bersandar di bangku, ujungnya di lantai tingkat itu.
				a.pakai(Adonan.Sel.POLOS, Color(0.1, 0.05, 0.03, 0), 1.0)
				a.batang(p + Vector3(0.1, -0.33, 0.55), p + Vector3(-0.02, 0.42, 0.1), [[0.0, 0.012], [1.0, 0.015]], 4)
				a.pakai(Adonan.Sel.POLOS, EMAS, 1.0)
				a.batang(p + Vector3(-0.02, 0.42, 0.1), p + Vector3(-0.034, 0.5, 0.05), [[0.0, 0.02], [0.5, 0.032], [1.0, 0.012]], 5)
			"mantel":
				a.pakai(Adonan.Sel.KAIN, Color(0.13, 0.12, 0.17, 0), 1.4)
				a.sambung([Adonan.cincin(p + Vector3(0, 0.005, 0), Vector3.UP, 0.38, 0.17, 7), Adonan.cincin(p + Vector3(0.05, 0.09, 0.0), Vector3.UP, 0.3, 0.13, 7), Adonan.cincin(p + Vector3(-0.05, 0.13, 0.02), Vector3.UP, 0.12, 0.06, 7)], [0.7, 1.0, 1.1])
				a.segiempat(p + Vector3(-0.3, 0.05, 0.16), p + Vector3(0.22, 0.05, 0.16), p + Vector3(0.14, -0.3, 0.24), p + Vector3(-0.2, -0.24, 0.22), Vector3.BACK)
			"buku":
				_buku_kecil(a, Transform3D(Basis(Vector3.UP, putar), p))


func _topi(a: Adonan, t: Transform3D, w: Color = Color(0.1, 0.09, 0.105, 0.01)) -> void:
	a.pakai(Adonan.Sel.POLOS, w, 2.0)
	var y: Vector3 = t.basis.y.normalized()
	var acuan: Vector3 = -t.basis.z.normalized()
	a.sambung([Adonan.cincin(t * Vector3(0, 0.012, 0), y, 0.215, 0.2, 9, acuan), Adonan.cincin(t * Vector3(0, 0.035, 0), y, 0.205, 0.19, 9, acuan)], [0.7, 1.35])
	a.sambung([Adonan.cincin(t * Vector3(0, 0.03, 0), y, 0.108, 0.115, 7, acuan), Adonan.cincin(t * Vector3(0, 0.19, 0), y, 0.085, 0.09, 7, acuan)], [0.9, 1.7])
	a.pakai(Adonan.Sel.POLOS, Color(0.42, 0.1, 0.07, 0.03), 2.0)
	a.sambung([Adonan.cincin(t * Vector3(0, 0.036, 0), y, 0.112, 0.119, 7, acuan), Adonan.cincin(t * Vector3(0, 0.07, 0), y, 0.107, 0.114, 7, acuan)], [], false)


func _buku_kecil(a: Adonan, t: Transform3D) -> void:
	a.pakai(Adonan.Sel.POLOS, Color(0.14, 0.06, 0.04, 0), 2.0)
	a.balok(t * Vector3(0, 0.035, 0), Vector3(0.2, 0.07, 0.27), t.basis)
	a.pakai(Adonan.Sel.POLOS, Color(0.6, 0.52, 0.38, 0), 2.0)
	a.balok(t * Vector3(0.012, 0.035, 0), Vector3(0.19, 0.045, 0.274), t.basis)


# --- Pagar --------------------------------------------------------------------------

const BUBUT_KAYA: Array = [[0.0, 1.0], [0.24, 1.7], [0.58, 0.65], [1.0, 1.05]]
const BUBUT_RAMPING: Array = [[0.0, 1.0], [0.4, 1.35], [1.0, 0.75]]


## Pagar ukir di bibir tiap tingkat. Hanya hiasan: pemain dan musuh melewatinya.
func _pagar(i: int) -> void:
	for kelompok: Array in [[0], [1, 2, 3]]:
		var a: Adonan = Adonan.new()
		for t: int in kelompok:
			var d: float = T.APOTEMA + T.DALAM * float(t) + 0.1
			var y: float = T.NAIK * float(t + 1)
			var isi: Array[Vector2] = T.potongan(i, d)
			if LORONG.has(i):
				isi = [Vector2(isi[0].x, -LORONG_LEBAR), Vector2(LORONG_LEBAR, isi[0].y)]
			var jebol: float = float(JEBOL.get(i * 10 + t, INF))
			for r: Vector2 in isi:
				if jebol > r.x and jebol < r.y:
					_ruas_pagar(a, Vector3(r.x, y, -d), Vector3(jebol - 0.75, y, -d), t)
					_ruas_pagar(a, Vector3(jebol + 0.75, y, -d), Vector3(r.y, y, -d), t)
					# Pegangan yang patah menjuntai ke tingkat di bawahnya.
					a.pakai(Adonan.Sel.POLOS, UKIR, 1.0)
					a.balok(Vector3(jebol - 0.42, y + 0.36, -d + 0.05), Vector3(0.85, 0.07, 0.11), Basis(Vector3.BACK, -0.62))
					a.balok(Vector3(jebol + 0.3, y - T.NAIK + 0.06, -d + 0.75), Vector3(0.8, 0.07, 0.11), Basis(Vector3.UP, 0.7))
				else:
					_ruas_pagar(a, Vector3(r.x, y, -d), Vector3(r.y, y, -d), t)
			var ujung: float = d + T.DALAM - 0.2
			if i == T.GERBANG:
				for s: float in [-1.0, 1.0]:
					_ruas_pagar(a, Vector3(T.GERBANG_JALAN * 0.5 * s + 0.1 * s, y, -d), Vector3(T.GERBANG_JALAN * 0.5 * s + 0.1 * s, y, -ujung), t)
			elif i == T.PINTU + 1 or i == T.SISI - 1:
				var s: float = -1.0 if i == T.PINTU + 1 else 1.0
				_ruas_pagar(a, Vector3(lebar(d) * s, y, -d), Vector3(lebar(ujung) * s, y, -ujung), t)
		_pagar_mesh.append([_pasang(a, false, sisi(i)), i, T.APOTEMA + T.DALAM * float(kelompok[0])])


func _ruas_pagar(a: Adonan, p: Vector3, q: Vector3, corak: int) -> void:
	var l: float = p.distance_to(q)
	if l < 0.35:
		return
	var d: Vector3 = (q - p) / l
	var b: Basis = Basis(Vector3.UP, atan2(-d.z, d.x))
	var k: float = 1.0 - float(corak) * 0.06
	a.pakai(Adonan.Sel.POLOS, gelap(UKIR, 1.18 * k), 1.0)
	a.balok((p + q) * 0.5 + Vector3(0, 0.61, 0), Vector3(l, 0.095, 0.15), b)
	a.pakai(Adonan.Sel.POLOS, gelap(UKIR, 0.75 * k), 1.0)
	a.balok((p + q) * 0.5 + Vector3(0, 0.1, 0), Vector3(l, 0.07, 0.08), b)
	# Tiang besar tiap dua meter lebih, berkepala bulat bersudut.
	var tiang: int = maxi(1, roundi(l / 2.3))
	for j: int in tiang + 1:
		var c: Vector3 = p.lerp(q, float(j) / float(tiang))
		a.pakai(Adonan.Sel.POLOS, gelap(UKIR, 0.95 * k), 1.0)
		a.balok(c + Vector3(0, 0.34, 0), Vector3(0.125, 0.68, 0.125), b)
		a.batang(c + Vector3(0, 0.68, 0), c + Vector3(0, 0.88, 0), [[0.0, 0.05], [0.18, 0.04], [0.55, 0.085], [1.0, 0.02]], 5, [0.7, 0.8, 1.1, 1.2])
	a.pakai(Adonan.Sel.POLOS, gelap(UKIR, k), 1.0)
	for j: int in tiang:
		var c0: Vector3 = p.lerp(q, float(j) / float(tiang))
		var c1: Vector3 = p.lerp(q, float(j + 1) / float(tiang))
		var petak: float = l / float(tiang)
		match corak:
			0, 2:
				var n: int = maxi(1, roundi(petak / (0.76 if corak == 0 else 1.15)))
				for m: int in range(1, n):
					_bubut(a, c0.lerp(c1, float(m) / float(n)) + Vector3(0, 0.12, 0), 0.45, 0.048, BUBUT_KAYA)
			1:
				# Palang bersilang dengan ukiran di tengahnya.
				var n: int = maxi(1, roundi(petak / 2.4))
				for m: int in n:
					var e0: Vector3 = c0.lerp(c1, (float(m) + 0.04) / float(n))
					var e1: Vector3 = c0.lerp(c1, (float(m) + 0.96) / float(n))
					a.batang(e0 + Vector3(0, 0.12, 0), e1 + Vector3(0, 0.57, 0), [[0.0, 0.045], [1.0, 0.045]], 4, [0.65, 1.0])
					a.batang(e0 + Vector3(0, 0.57, 0), e1 + Vector3(0, 0.12, 0), [[0.0, 0.045], [1.0, 0.045]], 4, [1.0, 0.65])
			_:
				var n: int = maxi(1, roundi(petak / 2.2))
				for m: int in range(1, n):
					_bubut(a, c0.lerp(c1, float(m) / float(n)) + Vector3(0, 0.12, 0), 0.45, 0.026, BUBUT_RAMPING)


# --- Tembok --------------------------------------------------------------------------

func _cat_batu(h: float, benih: float, dasar: float = 0.0) -> Callable:
	return func(x: float, y: float) -> Color:
		var g: float = lerpf(1.0, 0.5, smoothstep(h - 2.4, h, absf(x))) * lerpf(1.0, 0.45, smoothstep(7.4, T.TEMBOK, y)) * lerpf(0.5, 1.0, smoothstep(dasar, dasar + 1.4, y))
		g *= 0.82 + 0.3 * acak(floorf(x * 1.7) * 3.1 + floorf(y * 1.3) * 7.3 + benih)
		return Color(g, g, g * 1.04, 0.035)


## Satu dinding: papan panel di bawah, batu di atas, dan satu jendela tinggi.
func _tembok(i: int) -> void:
	var a: Adonan = Adonan.new()
	var l: float = T.luar_dinding()
	var h: float = lebar(l)
	var lubang: Array[Vector2] = lengkung(1.25, 5.3, 7.9, 9.05, 6)
	a.pakai(Adonan.Sel.BATU, KAYU, 0.42)
	_dinding_lubang(a, h, 4.3, T.TEMBOK, -l, lubang, _cat_batu(h, float(i) * 11.0, 4.0))
	_tebal_lubang(a, lubang, -l, -l - 0.55, 0.84, Color(0.8, 0.85, 0.86, 0.05), Color(0.62, 0.95, 0.92, 0.18))
	a.pakai(Adonan.Sel.BATU, Color(1, 1, 1, 0.03), 0.42)
	_bingkai_lubang(a, lubang, -l + 0.05, 0.24, 0.16)
	a.balok(Vector3(0, 5.22, -l + 0.12), Vector3(3.1, 0.16, 0.4))
	# Papan panel di belakang barisan teratas, dengan pelipit di atasnya.
	for s: float in [-1.0, 1.0]:
		for k: int in 5:
			var x: float = s * (1.52 + float(k) * 0.96)
			var g: float = (0.72 + 0.2 * acak(float(i * 13 + k) + s)) * (1.0 - 0.08 * float(k))
			_panel(a, Vector3(minf(x, x + s * 0.96), 4.4, -l + 0.08), Vector3(0.96, 0, 0), 1.75, Vector3.BACK, abu(g * 0.5), abu(g, 0.03), k)
		a.pakai(Adonan.Sel.POLOS, gelap(UKIR, 0.9), 1.0)
		a.balok(Vector3(s * 3.93, 6.2, -l + 0.12), Vector3(4.85, 0.12, 0.22))
		a.balok(Vector3(s * 3.93, 4.48, -l + 0.12), Vector3(4.85, 0.16, 0.1))
		a.balok(Vector3(s * 1.5, 5.3, -l + 0.12), Vector3(0.14, 1.75, 0.16))
	_jendela(a, i, lubang, -l - 0.5)
	# Kepala rusa dan gambar anatomi di antara jendela, seperti teater Leiden.
	for s: float in [-1.0, 1.0]:
		var jenis: int = (i * 2 + (0 if s < 0.0 else 1)) % 3
		var p: Vector3 = Vector3(3.95 * s, 7.55, -l + 0.02)
		match jenis:
			0:
				_rusa(a, p)
			1:
				_lembar_anatomi(a, p, i)
			_:
				_rak_tengkorak(a, p + Vector3(0, -0.35, 0))
		# Lilin dinding di samping jendela.
		var q: Vector3 = Vector3(2.35 * s, 6.55, -l + 0.2)
		a.pakai(Adonan.Sel.POLOS, BESI_TUA, 1.0)
		a.batang(q + Vector3(0, -0.12, -0.2), q, [[0.0, 0.02], [1.0, 0.02]], 4)
		a.batang(q, q + Vector3(0, 0.03, 0), [[0.0, 0.05], [1.0, 0.085]], 6)
		if (i + (1 if s > 0.0 else 0)) % 3 != 0:
			_batang_lilin(a, q + Vector3(0, 0.03, 0), 0.17)
			_api(sisi(i) * (q + Vector3(0, 0.2, 0)), 0.17)
			_pendar(sisi(i) * Transform3D(Basis.IDENTITY, q + Vector3(0, 0.26, -0.16)), 0.95, Color(1.0, 0.55, 0.2, 0.3))
		else:
			_batang_lilin(a, q + Vector3(0, 0.03, 0), 0.05)
	_pasang(a, false, sisi(i))


func _jendela(a: Adonan, i: int, lubang: Array[Vector2], z: float) -> void:
	var pusat: Vector2 = Vector2(0, (lubang[0].y + lubang[lubang.size() / 2].y) * 0.5)
	var kaca: Array[Vector2] = []
	for p: Vector2 in lubang:
		kaca.append(pusat + (p - pusat) * 0.86)
	# Jendela yang dekat gerbang lebih terang karena bulan ada di sisi itu.
	var k: float = [0.0, 0.62, 0.8, 1.05, 0.0, 1.0, 0.85, 0.6][i]
	a.pakai(Adonan.Sel.POLOS, JENDELA, 0.7)
	for j: int in kaca.size():
		var p: Vector2 = kaca[j]
		var q: Vector2 = kaca[(j + 1) % kaca.size()]
		a.segitiga(_dua(pusat, z), _dua(p, z), _dua(q, z), Vector3.BACK, gelap(JENDELA, k * 1.12), gelap(JENDELA, k * (0.62 if p.y < pusat.y else 0.95)), gelap(JENDELA, k * (0.62 if q.y < pusat.y else 0.95)))
	a.pakai(Adonan.Sel.POLOS, Color(0.03, 0.035, 0.04, 0), 1.0)
	for x: float in [-0.36, 0.36]:
		a.balok(Vector3(x, 7.1, z + 0.05), Vector3(0.09, 3.6, 0.08))
	for y: float in [6.0, 6.75, 7.5, 8.25]:
		a.balok(Vector3(0, y, z + 0.05), Vector3(2.2, 0.07, 0.07))
	match i:
		1, 7:
			# Dipaku papan dari luar: kota mengurung gedung ini.
			for b: Array in [[6.3, 0.34], [7.35, -0.22], [8.2, 0.12]]:
				a.balok(Vector3(0, b[0], z + 0.025), Vector3(2.5, 0.3, 0.03), Basis(Vector3.BACK, b[1]))
		6:
			# Satu petak pecah.
			a.pakai(Adonan.Sel.POLOS, Color(0.01, 0.014, 0.03, 0), 1.0)
			_isi(a, PackedVector2Array([Vector2(0.38, 6.8), Vector2(0.98, 6.78), Vector2(1.0, 7.3), Vector2(0.8, 7.08), Vector2(0.66, 7.45), Vector2(0.5, 7.12), Vector2(0.4, 7.2)]), z + 0.02)
		2:
			# Tirai yang tersangkut separuh.
			a.pakai(Adonan.Sel.TIRAI, Color(0.55, 0.5, 0.55, 0.05), 0.8)
			for c: int in 3:
				var x: float = -1.2 + 0.36 * float(c)
				a.segiempat(Vector3(x, 8.9 - absf(x + 0.6) * 0.5, z + 0.5 - 0.06 * float(c % 2)), Vector3(x + 0.36, 8.95 - absf(x + 0.24) * 0.5, z + 0.5 - 0.06 * float((c + 1) % 2)), Vector3(x + 0.2, 5.9 + 0.25 * float(c), z + 0.5 - 0.06 * float((c + 1) % 2)), Vector3(x - 0.02, 5.75 + 0.2 * float(c), z + 0.5 - 0.06 * float(c % 2)), Vector3.BACK)


## Kepala rusa: tengkorak panjang dan sepasang tanduk bercabang di papan perisai.
func _rusa(a: Adonan, p: Vector3) -> void:
	a.pakai(Adonan.Sel.POLOS, UKIR_TUA, 1.0)
	a.sambung([PackedVector3Array([p + Vector3(-0.3, 0.32, 0.0), p + Vector3(0.3, 0.32, 0.0), p + Vector3(0.24, -0.25, 0.0), p + Vector3(0, -0.5, 0.0), p + Vector3(-0.24, -0.25, 0.0)]), PackedVector3Array([p + Vector3(-0.27, 0.29, 0.07), p + Vector3(0.27, 0.29, 0.07), p + Vector3(0.21, -0.23, 0.07), p + Vector3(0, -0.45, 0.07), p + Vector3(-0.21, -0.23, 0.07)])], [0.7, 1.2])
	a.pakai(Adonan.Sel.TULANG, Color(0.62, 0.6, 0.56, 0.06), 2.0)
	a.batang(p + Vector3(0, 0.12, 0.08), p + Vector3(0, -0.3, 0.42), [[0.0, 0.12, 0.1], [0.35, 0.13, 0.1], [0.6, 0.075, 0.075], [1.0, 0.045, 0.04]], 6, [0.7, 1.0, 0.9, 1.0])
	for s: float in [-1.0, 1.0]:
		var t: Array[Vector3] = [p + Vector3(0.07 * s, 0.16, 0.14), p + Vector3(0.3 * s, 0.5, 0.2), p + Vector3(0.5 * s, 0.82, 0.18), p + Vector3(0.46 * s, 1.18, 0.24)]
		for k: int in 3:
			a.batang(t[k], t[k + 1], [[0.0, 0.032 - 0.007 * float(k)], [1.0, 0.026 - 0.008 * float(k)]], 3)
		for c: Array in [[0, 0.7, Vector3(0.02, 0.24, 0.2)], [1, 0.45, Vector3(-0.08, 0.28, 0.12)], [2, 0.3, Vector3(0.26, 0.24, 0.08)]]:
			var q: Vector3 = t[int(c[0])].lerp(t[int(c[0]) + 1], float(c[1]))
			var r: Vector3 = c[2]
			a.batang(q, q + Vector3(r.x * s, r.y, r.z), [[0.0, 0.02], [1.0, 0.005]], 3)
		a.pakai(Adonan.Sel.POLOS, Color(0.02, 0.015, 0.015, 0), 1.0)
		a.balok(p + Vector3(0.075 * s, 0.02, 0.2), Vector3(0.05, 0.06, 0.07))
		a.pakai(Adonan.Sel.TULANG, Color(0.62, 0.6, 0.56, 0.06), 2.0)


## Lembar anatomi berbingkai: badan yang separuhnya tinggal tulang.
func _lembar_anatomi(a: Adonan, p: Vector3, benih: int) -> void:
	a.pakai(Adonan.Sel.POLOS, UKIR_TUA, 1.0)
	a.balok(p + Vector3(0, 0, 0.03), Vector3(1.2, 1.7, 0.07))
	a.pakai(Adonan.Sel.POLOS, Color(0.42, 0.35, 0.24, 0.06), 1.0)
	a.segiempat(p + Vector3(-0.52, -0.77, 0.08), p + Vector3(0.52, -0.77, 0.08), p + Vector3(0.52, 0.77, 0.08), p + Vector3(-0.52, 0.77, 0.08), Vector3.BACK)
	_badan_terbelah(a, p + Vector3(0, -0.68, 0.085), 0.8, 0.0, false)
	a.pakai(Adonan.Sel.POLOS, Color(0.07, 0.045, 0.035, 0), 1.0)
	for k: int in 3:
		for s: float in [-1.0, 1.0]:
			var y: float = 0.45 - 0.42 * float(k) + 0.07 * float(benih % 2)
			a.segiempat(p + Vector3(0.36 * s - 0.09, y, 0.086), p + Vector3(0.36 * s + 0.09, y, 0.086), p + Vector3(0.36 * s + 0.09, y + 0.03, 0.086), p + Vector3(0.36 * s - 0.09, y + 0.03, 0.086), Vector3.BACK)


func _rak_tengkorak(a: Adonan, p: Vector3) -> void:
	a.pakai(Adonan.Sel.POLOS, gelap(UKIR, 0.7), 1.0)
	a.balok(p + Vector3(0, 0, 0.17), Vector3(1.5, 0.07, 0.36))
	for x: float in [-0.55, 0.55]:
		a.balok(p + Vector3(x, -0.16, 0.1), Vector3(0.07, 0.26, 0.2))
	var kepala: ArrayMesh = _ringkas()["kepala"]
	for k: int in 4:
		if k == 2:
			continue
		a.tempel(kepala, Transform3D(Basis(Vector3.UP, PI + (acak(float(k) + p.x) - 0.5) * 0.9).scaled(Vector3.ONE * 1.35), p + Vector3(-0.52 + 0.35 * float(k), 0.17, 0.17)), Color(0.6, 0.58, 0.55, 0.05))


# --- Atap -----------------------------------------------------------------------------

## Satu juring atap di acuan sisi, beserta tiang dan kuda-kuda di sudut kirinya.
func _juring() -> Adonan:
	var a: Adonan = Adonan.new()
	var luar: float = T.luar_dinding() + 0.35
	var dalam: float = 2.5
	var yl: float = T.TEMBOK
	var yd: float = 14.2
	a.pakai(Adonan.Sel.LANTAI, KAYU, 0.42)
	for j: int in 6:
		for k: int in 4:
			var titik: Array[Vector3] = []
			var w: Array[Color] = []
			for c: Vector2 in [Vector2(k, j), Vector2(k + 1, j), Vector2(k + 1, j + 1), Vector2(k, j + 1)]:
				var u: float = c.y / 6.0
				var d: float = lerpf(luar, dalam, u)
				titik.append(Vector3(lerpf(-1.0, 1.0, c.x / 4.0) * lebar(d), lerpf(yl, yd, u), -d))
				var g: float = lerpf(0.5, 1.0, u) * (0.8 + 0.3 * acak(c.x * 3.0 + c.y * 5.0))
				w.append(Color(g, g * 0.96, g * 0.95, lerpf(0.05, 0.16, u)))
			a.segiempat(titik[0], titik[1], titik[2], titik[3], Vector3(0, -1, 0.3), w[0], w[1], w[2], w[3])
	# Kasau dan gording.
	a.pakai(Adonan.Sel.POLOS, Color(UKIR.r * 0.85, UKIR.g * 0.8, UKIR.b * 0.75, 0.2), 1.0)
	for x: float in [-0.5, 0.0, 0.5]:
		a.batang(Vector3(x * 2.0 * lebar(luar) * 0.5, yl - 0.05, -luar), Vector3(x * lebar(dalam), yd - 0.1, -dalam), [[0.0, 0.1], [1.0, 0.09]], 4, [0.7, 1.2])
	for d: float in [12.2, 8.6, 5.4]:
		var y: float = lerpf(yl, yd, (luar - d) / (luar - dalam)) - 0.2
		a.batang(Vector3(-lebar(d) - 0.05, y, -d), Vector3(lebar(d) + 0.05, y, -d), [[0.0, 0.14], [1.0, 0.14]], 4)
	# Balok keliling di ujung kuda-kuda.
	var arah: Vector3 = Vector3(-sin(PI / 8.0), 0, -cos(PI / 8.0))
	var kanan: Vector3 = Vector3(-arah.x, 0, arah.z)
	var ujung: float = 12.7
	a.pakai(Adonan.Sel.POLOS, Color(UKIR.r * 1.25, UKIR.g * 1.15, UKIR.b * 1.0, 0.2), 1.0)
	a.batang(arah * ujung + Vector3(0, 8.75, 0), kanan * ujung + Vector3(0, 8.75, 0), [[0.0, 0.15], [1.0, 0.15]], 4)
	# Tiang sudut, balok dinding, sokong lengkung, dan kaki kuda-kuda sampai puncak.
	var r: float = T.luar_dinding() / cos(PI / 8.0) - 0.28
	a.batang(arah * r + Vector3(0, 0, 0), arah * r + Vector3(0, T.TEMBOK, 0), [[0.0, 0.34], [0.46, 0.34], [0.47, 0.42], [0.5, 0.42], [0.51, 0.27], [0.76, 0.25], [0.78, 0.4], [0.82, 0.42], [0.83, 0.3], [1.0, 0.3]], 6, [0.4, 0.8, 1.0, 1.0, 0.8, 1.0, 1.2, 1.2, 0.8, 0.5])
	a.batang(arah * (r + 0.2) + Vector3(0, 8.95, 0), arah * (ujung - 0.35) + Vector3(0, 8.95, 0), [[0.0, 0.21], [1.0, 0.19]], 4, [0.7, 1.1])
	var lalu: Vector3 = arah * (r - 0.15) + Vector3(0, 6.7, 0)
	for k: int in 4:
		var u: float = float(k + 1) / 4.0
		var kini: Vector3 = arah * lerpf(r - 0.15, ujung + 0.15, 1.0 - cos(u * PI * 0.5)) + Vector3(0, lerpf(6.7, 8.8, sin(u * PI * 0.5)), 0)
		a.batang(lalu, kini, [[0.0, 0.13], [1.0, 0.13]], 4)
		lalu = kini
	a.batang(arah * ujung + Vector3(0, 8.35, 0), arah * ujung + Vector3(0, 10.35, 0), [[0.0, 0.02], [0.08, 0.13], [0.16, 0.07], [0.24, 0.15], [1.0, 0.13]], 5, [1.3, 1.2, 0.9, 1.0, 0.8])
	a.batang(arah * (r + 0.3) + Vector3(0, T.TEMBOK - 0.1, 0), arah * (dalam / cos(PI / 8.0)) + Vector3(0, yd - 0.12, 0), [[0.0, 0.2], [1.0, 0.16]], 4, [0.7, 1.2])
	# Kubah kaca di puncak: dulu satu-satunya cahaya siang untuk meja bedah.
	a.balok(Vector3(0, yd - 0.05, -dalam), Vector3(lebar(dalam) * 2.0 + 0.2, 0.34, 0.24))
	a.pakai(Adonan.Sel.POLOS, JENDELA, 0.7)
	var kecil: float = 1.5
	a.segiempat(Vector3(-lebar(dalam), yd + 0.1, -dalam), Vector3(lebar(dalam), yd + 0.1, -dalam), Vector3(lebar(kecil), yd + 1.5, -kecil), Vector3(-lebar(kecil), yd + 1.5, -kecil), Vector3(0, -0.5, 1), gelap(JENDELA, 0.7), gelap(JENDELA, 0.7), gelap(JENDELA, 1.1), gelap(JENDELA, 1.1))
	a.segitiga(Vector3(-lebar(kecil), yd + 1.5, -kecil), Vector3(lebar(kecil), yd + 1.5, -kecil), Vector3(0, yd + 1.9, 0), Vector3.DOWN, gelap(JENDELA, 1.1), gelap(JENDELA, 1.1), gelap(JENDELA, 0.8))
	a.pakai(Adonan.Sel.POLOS, Color(0.03, 0.03, 0.035, 0), 1.0)
	a.batang(arah * (dalam / cos(PI / 8.0)) + Vector3(0, yd, 0), arah * (kecil / cos(PI / 8.0)) + Vector3(0, yd + 1.5, 0), [[0.0, 0.07], [1.0, 0.06]], 4)
	a.batang(Vector3(0, yd + 0.05, -dalam + 0.03), Vector3(0, yd + 1.5, -kecil + 0.03), [[0.0, 0.05], [1.0, 0.04]], 4)
	return a


func _atap() -> void:
	var juring: ArrayMesh = _juring().jadi()
	for k: int in 4:
		var a: Adonan = Adonan.new()
		a.tempel(juring, sisi(k * 2))
		a.tempel(juring, sisi(k * 2 + 1))
		_pasang(a, false)


## Dua lingkar lilin tepat di atas meja, berayun pelan dari puncak atap.
func _lampu_gantung() -> void:
	_gantung = Node3D.new()
	_gantung.position = Vector3(0, 14.0, 0)
	add_child(_gantung)
	var a: Adonan = Adonan.new()
	var api: Adonan = Adonan.new()
	var atas: Vector3 = Vector3(0, -14.0, 0)
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	a.batang(Vector3.ZERO, atas + Vector3(0, 7.3, 0), [[0.0, 0.035], [1.0, 0.035]], 4)
	a.batang(atas + Vector3(0, 7.4, 0), atas + Vector3(0, 5.35, 0), [[0.0, 0.03], [0.1, 0.12], [0.2, 0.05], [0.62, 0.05], [0.74, 0.16], [0.86, 0.09], [1.0, 0.01]], 6, [0.8, 1.1, 0.8, 0.9, 1.2, 1.1, 1.3])
	for lingkar: Array in [[1.55, 5.62, 10], [0.8, 6.45, 6]]:
		var n: int = int(lingkar[2])
		var r: float = lingkar[0]
		var y: float = lingkar[1]
		for i: int in n:
			var p: Vector3 = atas + v3(Vector2.from_angle(TAU * float(i) / float(n)) * r, y)
			var q: Vector3 = atas + v3(Vector2.from_angle(TAU * float(i + 1) / float(n)) * r, y)
			a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
			a.batang(p, q, [[0.0, 0.05], [1.0, 0.05]], 4)
			if i % 2 == 0:
				a.batang(p, atas + Vector3(0, y + 0.95, 0), [[0.0, 0.022], [1.0, 0.022]], 3)
			a.batang(p, p + Vector3(0, 0.07, 0), [[0.0, 0.04], [1.0, 0.09]], 6)
			_batang_lilin(a, p + Vector3(0, 0.07, 0), 0.13 + 0.09 * acak(float(i) + r))
			_api(p + Vector3(0, 0.2 + 0.09 * acak(float(i) + r), 0), 0.24, api)
	for m: MeshInstance3D in [_pasang(a, false), _pasang(api, false, Transform3D.IDENTITY, bahan_nyala)]:
		m.reparent(_gantung, false)


# --- Meja dan perabot ---------------------------------------------------------------

## Mejanya dan semua yang berserakan di sekitarnya dibesarkan sekaligus, tingginya tetap.
const MEJA_SKALA: float = 1.2


func _meja() -> void:
	var a: Adonan = Adonan.new()
	var b: Basis = Basis(Vector3.UP, -T.MEJA_PUTAR)
	var y: float = T.MEJA.y
	a.pakai(Adonan.Sel.LANTAI, Color(1, 0.95, 0.9, 0), 0.9)
	a.balok(Vector3(0, y - 0.05, 0), Vector3(T.MEJA.x / MEJA_SKALA, 0.1, T.MEJA.z / MEJA_SKALA), b)
	a.pakai(Adonan.Sel.PANEL, KAYU, 1.2)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		a.balok(b * Vector3(s.x * 0.4, 0.4, s.y * 0.95), Vector3(0.13, 0.8, 0.13), b)
	a.pakai(Adonan.Sel.LANTAI, Color(0.8, 0.76, 0.72, 0), 0.9)
	a.balok(b * Vector3(0, 0.3, 0.48), Vector3(0.74, 0.06, 0.9), b)
	a.balok(b * Vector3(0, 0.66, -0.95), Vector3(0.74, 0.12, 0.06), b)
	# Bantalan kepala dari kayu yang sudah cekung.
	a.pakai(Adonan.Sel.POLOS, gelap(UKIR, 0.8), 1.0)
	a.balok(b * Vector3(0, y + 0.05, 0.88), Vector3(0.42, 0.1, 0.16), b)
	# Kain alasnya ikut terseret ke arah gerbang, jatuh dari ujung meja sampai ke lantai.
	a.pakai(Adonan.Sel.KAIN, Color(0.92, 0.9, 0.88, 0), 0.9)
	var jatuh: Array = [[0.62, y + 0.012, 0.45, 0.0], [-0.2, y + 0.014, 0.44, 0.04], [-1.09, y + 0.014, 0.4, 0.1], [-1.16, y - 0.16, 0.38, 0.13], [-1.2, 0.3, 0.32, 0.17], [-1.32, 0.05, 0.31, 0.2], [-1.75, 0.035, 0.24, 0.3], [-2.05, 0.03, 0.1, 0.42]]
	for k: int in jatuh.size() - 1:
		var p: Array = jatuh[k]
		var q: Array = jatuh[k + 1]
		for j: int in 9:
			var batas: Array[float] = [-1.0, -0.86, -0.55, -0.42, -0.08, 0.1, 0.44, 0.58, 0.82, 1.0]
			var e0: float = batas[j]
			var e1: float = batas[j + 1]
			var lipat: float = (0.02 + 0.055 * acak(float(j / 2) * 3.7)) if k > 1 else 0.0
			var luar: Vector3 = b * (Vector3.UP if k < 2 or k > 4 else Vector3(0, 0.1, -1))
			var turun: float = 1.0 - 0.11 * float(k)
			var g0: float = turun * (0.62 if j % 2 else 1.0)
			var g1: float = turun * (1.0 if j % 2 else 0.62)
			if k < 2:
				g0 = lerpf(g0, 1.0, 0.7)
				g1 = lerpf(g1, 1.0, 0.7)
			# Ujung bawahnya sudah mengisap darah dari lantai.
			var isap0: Color = Color(g0, g0 * lerpf(1.0, 0.16, smoothstep(2.0, 6.0, float(k))), g0 * lerpf(1.0, 0.16, smoothstep(2.0, 6.0, float(k))), 0)
			var isap1: Color = Color(g1, g1 * lerpf(1.0, 0.16, smoothstep(2.0, 6.0, float(k))), g1 * lerpf(1.0, 0.16, smoothstep(2.0, 6.0, float(k))), 0)
			var isap2: Color = Color(g1 * 0.92, g1 * lerpf(1.0, 0.16, smoothstep(2.0, 6.0, float(k + 1))), g1 * lerpf(1.0, 0.16, smoothstep(2.0, 6.0, float(k + 1))), 0)
			var isap3: Color = Color(g0 * 0.92, g0 * lerpf(1.0, 0.16, smoothstep(2.0, 6.0, float(k + 1))), g0 * lerpf(1.0, 0.16, smoothstep(2.0, 6.0, float(k + 1))), 0)
			a.segiempat(b * Vector3(float(p[3]) + e0 * float(p[2]), float(p[1]), float(p[0]) + lipat * float(j % 2)), b * Vector3(float(p[3]) + e1 * float(p[2]), float(p[1]), float(p[0]) + lipat * float((j + 1) % 2)), b * Vector3(float(q[3]) + e1 * float(q[2]), float(q[1]), float(q[0]) - lipat * float((j + 1) % 2)), b * Vector3(float(q[3]) + e0 * float(q[2]), float(q[1]), float(q[0]) - lipat * float(j % 2)), luar, isap0, isap1, isap2, isap3)
	# Bekas badan yang ditarik lepas: bentuk orangnya masih tercetak di kain.
	var cetak: Array = [[Vector2(0, 0.68), Vector2(0.1, 0.13)], [Vector2(0.01, 0.42), Vector2(0.06, 0.1)], [Vector2(0, 0.16), Vector2(0.17, 0.26)], [Vector2(0.01, -0.16), Vector2(0.14, 0.15)], [Vector2(-0.3, 0.08), Vector2(0.048, 0.3)], [Vector2(0.3, 0.04), Vector2(0.048, 0.3)], [Vector2(-0.11, -0.62), Vector2(0.062, 0.38)], [Vector2(0.13, -0.64), Vector2(0.062, 0.36)]]
	for n: int in cetak.size():
		a.pakai(Adonan.Sel.POLOS, Color(0.3, 0.018, 0.022, 0.06), 1.0)
		var c: Vector3 = b * v3(cetak[n][0], 0)
		var u: Vector2 = cetak[n][1]
		var tepi: Array[Vector3] = []
		for k: int in 8:
			var s: float = TAU * float(k) / 8.0
			tepi.append(c + b * Vector3(cos(s) * u.x, 0, sin(s) * u.y) * (0.93 + 0.12 * acak(float(k + n * 5))) + Vector3(0, y + 0.03 + 0.001 * float(n), 0))
		for k: int in 8:
			a.segitiga(c + Vector3(0, y + 0.03 + 0.001 * float(n), 0), tepi[k], tepi[(k + 1) % 8], Vector3.UP)
	# Sabuk pengikat yang diputus, bukan dibuka.
	a.pakai(Adonan.Sel.POLOS, Color(0.17, 0.085, 0.05, 0), 1.0)
	for z: float in [-0.62, 0.05, 0.55]:
		for s: float in [-1.0, 1.0]:
			a.balok(b * Vector3(0.51 * s, 0.62, z), Vector3(0.02, 0.44, 0.085), b * Basis(Vector3.RIGHT, 0.12 * s))
			a.balok(b * Vector3(0.44 * s, y + 0.035, z + 0.02 * s), Vector3(0.16, 0.014, 0.085), b * Basis(Vector3.UP, 0.25 * s))
	a.pakai(Adonan.Sel.POLOS, EMAS, 1.0)
	for z: float in [-0.62, 0.05, 0.55]:
		a.balok(b * Vector3(0.527, 0.44, z), Vector3(0.012, 0.06, 0.11), b)
	# Alat yang ditinggal di tengah pekerjaan: gergaji masih tertancap di tepi meja.
	var g: Transform3D = Transform3D(b * Basis(Vector3.BACK, 0.62) * Basis(Vector3.UP, 0.2), b * Vector3(-0.5, y + 0.1, 0.3))
	_gergaji(a, g)
	_pisau(a, Transform3D(b * Basis(Vector3.UP, 0.7), b * Vector3(0.33, y + 0.035, 0.66)), 0.26)
	_pisau(a, Transform3D(b * Basis(Vector3.UP, -0.3), b * Vector3(-0.36, y + 0.035, -0.52)), 0.18)
	_pisau(a, Transform3D(Basis(Vector3.UP, 2.1), Vector3(-1.1, 0.03, 0.75)), 0.24)
	_tang(a, Transform3D(Basis(Vector3.UP, 0.5), Vector3(1.55, 0.03, 0.45)))
	_tang(a, Transform3D(b * Basis(Vector3.UP, 1.9), b * Vector3(0.3, y + 0.035, 0.36)))
	# Ember dan tali di bawah meja. Talinya dipotong.
	var e: Vector3 = b * Vector3(0.05, 0, -0.5)
	a.pakai(Adonan.Sel.LANTAI, Color(0.9, 0.82, 0.74, 0), 2.2)
	a.sambung([Adonan.cincin(e + Vector3(0, 0.012, 0), Vector3.UP, 0.145, 0.145, 9), Adonan.cincin(e + Vector3(0, 0.29, 0), Vector3.UP, 0.19, 0.19, 9)], [0.6, 1.0], false)
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for h: Array in [[0.07, 0.158], [0.22, 0.183]]:
		a.sambung([Adonan.cincin(e + Vector3(0, h[0], 0), Vector3.UP, h[1], h[1], 9), Adonan.cincin(e + Vector3(0, float(h[0]) + 0.035, 0), Vector3.UP, float(h[1]) + 0.005, float(h[1]) + 0.005, 9)], [], false)
	a.pakai(Adonan.Sel.POLOS, DARAH, 1.0)
	a.sambung([Adonan.cincin(e + Vector3(0, 0.02, 0), Vector3.UP, 0.12, 0.12, 9), Adonan.cincin(e + Vector3(0, 0.25, 0), Vector3.UP, 0.18, 0.18, 9)], [0.5, 1.0])
	_gulungan(a, b * Vector3(-0.1, 0.35, 0.45), 0.19, 3)
	var ujung: Vector3 = b * Vector3(-0.29, 0.36, 0.5)
	_tali(a, [ujung, b * Vector3(-0.42, 0.33, 0.6), b * Vector3(-0.5, 0.06, 0.66), b * Vector3(-0.78, 0.03, 0.5), b * Vector3(-1.0, 0.03, 0.78), b * Vector3(-1.3, 0.03, 0.7)])
	# Bangku pembantu bedah yang terguling.
	var k0: Transform3D = Transform3D(Basis(Vector3.UP, 0.9) * Basis(Vector3.BACK, PI * 0.5 + 0.12), Vector3(-1.75, 0.19, -0.85))
	a.pakai(Adonan.Sel.LANTAI, Color(1, 0.9, 0.8, 0), 1.6)
	a.batang(k0 * Vector3(0, 0.36, 0), k0 * Vector3(0, 0.42, 0), [[0.0, 0.19], [1.0, 0.19]], 8)
	a.pakai(Adonan.Sel.POLOS, UKIR, 1.0)
	for s: int in 3:
		var arah: Vector2 = Vector2.from_angle(TAU * float(s) / 3.0 + 0.5)
		a.batang(k0 * Vector3(arah.x * 0.11, 0.37, arah.y * 0.11), k0 * Vector3(arah.x * 0.19, -0.02, arah.y * 0.19), [[0.0, 0.024], [1.0, 0.018]], 4)
	var besar: Transform3D = Transform3D(Basis.from_scale(Vector3(MEJA_SKALA, 1.0, MEJA_SKALA)), Vector3.ZERO)
	_pasang(a, true, besar)
	var tetes: Adonan = Adonan.new()
	tetes.pakai(Adonan.Sel.POLOS, Color(0.32, 0.02, 0.03, 0.2), 1.0)
	tetes.batang(Vector3(0, -0.02, 0), Vector3(0, 0.035, 0), [[0.0, 0.006], [0.35, 0.014], [1.0, 0.002]], 4)
	_tetes = _pasang(tetes, false, Transform3D(Basis.IDENTITY, besar * e))


func _gergaji(a: Adonan, t: Transform3D) -> void:
	a.pakai(Adonan.Sel.POLOS, BAJA, 1.0)
	a.sambung([PackedVector3Array([t * Vector3(-0.3, -0.04, -0.004), t * Vector3(-0.3, 0.02, -0.004), t * Vector3(-0.3, 0.02, 0.004), t * Vector3(-0.3, -0.04, 0.004)]), PackedVector3Array([t * Vector3(0.22, -0.06, -0.004), t * Vector3(0.22, 0.05, -0.004), t * Vector3(0.22, 0.05, 0.004), t * Vector3(0.22, -0.06, 0.004)])], [0.7, 1.0])
	a.pakai(Adonan.Sel.POLOS, Color(0.2, 0.1, 0.05, 0), 1.0)
	a.batang(t * Vector3(0.21, -0.05, 0), t * Vector3(0.36, -0.05, 0), [[0.0, 0.022], [1.0, 0.026]], 5)
	a.batang(t * Vector3(0.36, -0.06, 0), t * Vector3(0.35, 0.08, 0), [[0.0, 0.024], [1.0, 0.02]], 5)
	a.batang(t * Vector3(0.35, 0.08, 0), t * Vector3(0.21, 0.045, 0), [[0.0, 0.02], [1.0, 0.022]], 5)


func _pisau(a: Adonan, t: Transform3D, panjang: float) -> void:
	a.pakai(Adonan.Sel.POLOS, BAJA, 1.0)
	a.pelat(PackedVector3Array([t * Vector3(0, 0, 0), t * Vector3(panjang * 0.8, 0, 0.0), t * Vector3(panjang, 0, 0.018), t * Vector3(panjang * 0.7, 0, 0.035), t * Vector3(0, 0, 0.03)]), t.basis.y * 0.007)
	a.pakai(Adonan.Sel.POLOS, Color(0.12, 0.07, 0.045, 0), 1.0)
	a.balok(t * Vector3(-0.065, 0, 0.015), Vector3(0.14, 0.022, 0.032), t.basis)


func _tang(a: Adonan, t: Transform3D) -> void:
	a.pakai(Adonan.Sel.POLOS, gelap(BAJA, 0.7), 1.0)
	for s: float in [-1.0, 1.0]:
		a.batang(t * Vector3(-0.2, 0, 0.07 * s), t * Vector3(0, 0.0, 0), [[0.0, 0.011], [1.0, 0.012]], 4)
		a.batang(t * Vector3(0, 0, 0), t * Vector3(0.12, 0, -0.035 * s), [[0.0, 0.012], [0.6, 0.014], [1.0, 0.004]], 4)


## Toples kaca. jenis: 0 organ, 1 tulang, 2 kosong.
func _toples(a: Adonan, p: Vector3, r: float, t: float, isi: int, jenis: int = -1, nyala: float = 0.3) -> void:
	var j: int = jenis if jenis >= 0 else (0 if isi % 3 else 1)
	var cairan: Color = [Color(0.8, 0.95, 0.75), Color(0.95, 0.72, 0.38), Color(0.62, 0.72, 0.66), Color(0.8, 0.62, 0.5)][0 if nyala > 0.25 else isi % 4]
	a.pakai(Adonan.Sel.KACA, Color(cairan.r, cairan.g, cairan.b, nyala) if j != 2 else Color(0.2, 0.25, 0.22, 0.08), 3.0)
	a.batang(p, p + Vector3(0, t, 0), [[0.0, r * 0.9], [0.06, r], [0.8, r], [0.92, r * 0.72], [1.0, r * 0.72]], 6, [0.6, 0.8, 1.0, 1.1, 1.1])
	if isi % 2:
		a.pakai(Adonan.Sel.POLOS, Color(0.35, 0.24, 0.17, 0), 1.0)
		a.batang(p + Vector3(0, t, 0), p + Vector3(0, t * 1.12, 0), [[0.0, r * 0.8], [1.0, r * 0.74]], 6)
	else:
		# Tutup kain yang diikat.
		a.pakai(Adonan.Sel.POLOS, Color(0.42, 0.37, 0.28, 0), 1.0)
		a.batang(p + Vector3(0, t * 0.95, 0), p + Vector3(0, t * 1.08, 0), [[0.0, r * 0.95], [0.35, r * 0.76], [1.0, r * 0.7]], 6)
	if j == 2:
		return
	# Isi yang menempel ke kaca, jadi terlihat walau kacanya tidak tembus.
	a.pakai(Adonan.Sel.DAGING if j == 0 else Adonan.Sel.TULANG, Color(0.9, 0.8, 0.7, nyala * 0.8), 5.0)
	for k: int in 2:
		var s: float = TAU * (float(k) + float(isi) * 0.37) / 2.0
		var q: Vector3 = p + Vector3(cos(s) * r * 0.62, t * (0.36 + 0.12 * float(k)), sin(s) * r * 0.62)
		a.batang(q - Vector3(0, t * 0.18, 0), q + Vector3(0, t * 0.22, 0), [[0.0, r * 0.2], [0.4, r * 0.48], [1.0, r * 0.16]], 5)


func _perabot() -> void:
	var a: Adonan = Adonan.new()
	# Meja alat, peti, dan tong. Ukurannya sama dengan daftar PERABOT.
	var p: Array = T.PERABOT[0]
	var o: Vector3 = v3(p[0], 0)
	var b: Basis = Basis(Vector3.UP, -float(p[3]))
	a.pakai(Adonan.Sel.LANTAI, KAYU, 1.2)
	a.balok(o + Vector3(0, 0.86, 0), Vector3(0.95, 0.07, 0.6), b)
	a.balok(o + Vector3(0, 0.3, 0), Vector3(0.88, 0.05, 0.54), b)
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		a.balok(o + b * Vector3(s.x * 0.42, 0.44, s.y * 0.25), Vector3(0.05, 0.84, 0.05), b)
	# Kain alas alat. Satu alat hilang dari barisannya: ada di lantai dekat meja bedah.
	a.pakai(Adonan.Sel.KAIN, Color(0.75, 0.74, 0.7, 0), 1.3)
	a.balok(o + b * Vector3(-0.1, 0.9, 0), Vector3(0.66, 0.015, 0.5), b)
	a.balok(o + b * Vector3(-0.1, 0.8, 0.31), Vector3(0.6, 0.2, 0.015), b)
	for k: int in 5:
		if k != 3:
			_pisau(a, Transform3D(b * Basis(Vector3.UP, PI * 0.5 + 0.1 * float(k % 3 - 1)), o + b * Vector3(-0.36 + float(k) * 0.13, 0.917, 0.12)), 0.26 - 0.04 * float(k % 3))
	_toples(a, o + b * Vector3(0.36, 0.895, 0.1), 0.085, 0.24, 1)
	_toples(a, o + b * Vector3(-0.2, 0.325, 0.02), 0.1, 0.3, 4)
	_toples(a, o + b * Vector3(0.12, 0.325, -0.04), 0.085, 0.24, 3)
	# Peti kiriman: tempat badan datang.
	p = T.PERABOT[1]
	b = Basis(Vector3.UP, -float(p[3]))
	o = v3(p[0], 0)
	var u: Vector2 = p[1]
	a.pakai(Adonan.Sel.LANTAI, Color(1.0, 0.92, 0.82, 0), 1.0)
	a.balok(o + Vector3(0, float(p[2]) * 0.5, 0), Vector3(u.x - 0.06, float(p[2]) - 0.02, u.y - 0.06), b)
	a.pakai(Adonan.Sel.POLOS, UKIR, 1.0)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		a.balok(o + b * Vector3(s.x * (u.x * 0.5 - 0.04), float(p[2]) * 0.5, s.y * (u.y * 0.5 - 0.04)), Vector3(0.1, float(p[2]), 0.1), b)
	for y: float in [0.07, float(p[2]) - 0.05]:
		for s: float in [-1.0, 1.0]:
			a.balok(o + b * Vector3(0, y, s * (u.y * 0.5 - 0.03)), Vector3(u.x, 0.09, 0.07), b)
			a.balok(o + b * Vector3(s * (u.x * 0.5 - 0.03), y, 0), Vector3(0.07, 0.09, u.y), b)
	_gulungan(a, o + b * Vector3(0.1, float(p[2]) + 0.01, -0.08), 0.2, 2)
	# Tong Balsam Abu, cairan yang membuat jasad tidak membusuk. Sumbatnya merembes.
	p = T.PERABOT[2]
	o = v3(p[0], 0)
	a.pakai(Adonan.Sel.LANTAI, Color(1.0, 0.9, 0.8, 0), 1.1)
	a.batang(o, o + Vector3(0, float(p[2]), 0), [[0.0, 0.36], [0.5, 0.45], [1.0, 0.36]], 9, [0.55, 1.0, 1.0])
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for y: float in [0.2, 0.5, 0.86, 1.14]:
		var r: float = lerpf(0.45, 0.36, pow(absf(y + 0.04 - 0.7) / 0.7, 1.0)) + 0.01
		a.sambung([Adonan.cincin(o + Vector3(0, y, 0), Vector3.UP, r, r, 9), Adonan.cincin(o + Vector3(0, y + 0.08, 0), Vector3.UP, r, r, 9)], [], false)
	b = Basis(Vector3.UP, atan2(-(p[0] as Vector2).x, 0.6))
	a.pakai(Adonan.Sel.LABEL, Color(0.8, 0.78, 0.72, 0.03), 1.0)
	var tl: Transform3D = Transform3D(b, o + Vector3(0, 0.78, 0) + b.z * 0.462)
	a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3:
		var q: Vector3 = tl.affine_inverse() * v
		return Vector3(clampf(0.5 + q.x / 0.34, 0.01, 0.99), clampf(0.5 - q.y / 0.26, 0.01, 0.99), float(Adonan.Sel.LABEL))
	a.segiempat(tl * Vector3(-0.17, -0.13, 0), tl * Vector3(0.17, -0.13, 0), tl * Vector3(0.17, 0.13, 0), tl * Vector3(-0.17, 0.13, 0), b.z)
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, UKIR, 1.0)
	a.batang(o + Vector3(0, 0.34, 0) + b.z * 0.36, o + Vector3(0, 0.34, 0) + b.z * 0.56, [[0.0, 0.035], [1.0, 0.03]], 5)
	a.pakai(Adonan.Sel.POLOS, Color(0.12, 0.13, 0.06, 0.03), 1.0)
	a.balok(o + Vector3(0, 0.17, 0) + b.z * 0.425, Vector3(0.05, 0.3, 0.012), b)
	var g: Vector3 = o + b.z * 0.72
	_noda(a, Vector2(g.x, g.z), Vector2(0.46, 0.34), 0.02, 1.0)
	a.pakai(Adonan.Sel.POLOS, Color(0.19, 0.2, 0.09, 0.05), 1.0)
	_noda(a, Vector2(g.x - 0.05, g.z - 0.04), Vector2(0.2, 0.09), 0.024, 0.4)
	_pasang(a)


# --- Papan tulis dan mimbar -----------------------------------------------------------

## Badan yang dibelah dua: kiri tinggal tulang, kanan tinggal daging. p di tengah telapak
## kaki, s pengali ukuran (tinggi asal 1,72 m), celah jarak belahnya.
func _badan_terbelah(a: Adonan, p: Vector3, s: float, celah: float, kapur: bool) -> void:
	var tulang: Color = KAPUR if kapur else Color(0.09, 0.06, 0.045, 0)
	var f: Callable = func(x: float, y: float, sisi_ini: float) -> Vector2: return Vector2(p.x + (x + celah) * sisi_ini * s, p.y + y * s)
	# Daging di kanan.
	a.pakai(Adonan.Sel.DAGING, Color(0.62, 0.42, 0.42, 0.1 if kapur else 0.0), 2.2)
	for bentuk: Array in [
		[Vector2(0, 1.72), Vector2(0.07, 1.71), Vector2(0.115, 1.63), Vector2(0.115, 1.54), Vector2(0.08, 1.46), Vector2(0.06, 1.42), Vector2(0, 1.42)],
		[Vector2(0, 1.43), Vector2(0.07, 1.42), Vector2(0.21, 1.37), Vector2(0.2, 1.16), Vector2(0.14, 0.98), Vector2(0.175, 0.84), Vector2(0, 0.78)],
		[Vector2(0.2, 1.38), Vector2(0.28, 1.33), Vector2(0.32, 1.08), Vector2(0.37, 0.84), Vector2(0.38, 0.72), Vector2(0.31, 0.74), Vector2(0.27, 1.02), Vector2(0.21, 1.18)],
		[Vector2(0.01, 0.8), Vector2(0.175, 0.86), Vector2(0.18, 0.52), Vector2(0.165, 0.3), Vector2(0.14, 0.09), Vector2(0.24, 0.02), Vector2(0.08, 0.0), Vector2(0.07, 0.46)]]:
		var t: PackedVector2Array = PackedVector2Array()
		for v: Vector2 in bentuk:
			t.append(f.call(v.x, v.y, 1.0))
		_isi(a, t, p.z)
	# Tulang di kiri.
	a.pakai(Adonan.Sel.POLOS, tulang, 1.0)
	var kepala: PackedVector2Array = PackedVector2Array()
	for v: Vector2 in [Vector2(0, 1.72), Vector2(0.07, 1.71), Vector2(0.115, 1.63), Vector2(0.105, 1.54), Vector2(0.065, 1.5), Vector2(0.055, 1.44), Vector2(0, 1.43)]:
		kepala.append(f.call(v.x, v.y, -1.0))
	_isi(a, kepala, p.z)
	var garis: Array = [[0.016, 1.42, 0.016, 0.92, 0.036], [0.0, 1.38, 0.21, 1.36, 0.026], [0.225, 1.36, 0.27, 1.08, 0.032], [0.27, 1.06, 0.31, 0.82, 0.028], [0.31, 0.8, 0.33, 0.7, 0.045], [0.0, 0.86, 0.14, 0.95, 0.07], [0.14, 0.95, 0.12, 0.82, 0.04], [0.12, 0.84, 0.125, 0.47, 0.036], [0.125, 0.44, 0.12, 0.08, 0.032], [0.1, 0.04, 0.24, 0.02, 0.034], [0.1, 0.455, 0.15, 0.455, 0.05]]
	for k: int in 6:
		var y: float = 1.32 - 0.058 * float(k)
		garis.append([0.02, y, 0.13 + 0.01 * float(k % 3), y - 0.012, 0.018])
		garis.append([0.13 + 0.01 * float(k % 3), y - 0.012, 0.1, y - 0.05, 0.018])
	for g: Array in garis:
		_garis(a, f.call(g[0], g[1], -1.0), f.call(g[2], g[3], -1.0), float(g[4]) * s, p.z)
	a.pakai(Adonan.Sel.POLOS, Color(0.02, 0.02, 0.02, 0), 1.0)
	_isi(a, PackedVector2Array([f.call(0.02, 1.6, -1.0), f.call(0.085, 1.61, -1.0), f.call(0.075, 1.55, -1.0), f.call(0.03, 1.55, -1.0)]), p.z + 0.002)


## Huruf dari goresan kapur. Tiap huruf di petak 1 x 1.
const HURUF: Dictionary = {
	"O": [[0.04, 0.36, 0.04, 0.64], [0.04, 0.64, 0.24, 1.0], [0.24, 1.0, 0.46, 1.0], [0.46, 1.0, 0.66, 0.64], [0.66, 0.64, 0.66, 0.36], [0.66, 0.36, 0.46, 0.0], [0.46, 0.0, 0.24, 0.0], [0.24, 0.0, 0.04, 0.36]],
	"S": [[0.6, 0.85, 0.3, 1.0], [0.3, 1.0, 0.1, 0.75], [0.1, 0.75, 0.6, 0.3], [0.6, 0.3, 0.35, 0.0], [0.35, 0.0, 0.1, 0.15]],
	"A": [[0.05, 0.0, 0.35, 1.0], [0.35, 1.0, 0.65, 0.0], [0.17, 0.35, 0.53, 0.35]],
	"C": [[0.6, 0.85, 0.35, 1.0], [0.35, 1.0, 0.1, 0.75], [0.1, 0.75, 0.1, 0.25], [0.1, 0.25, 0.35, 0.0], [0.35, 0.0, 0.6, 0.15]],
	"R": [[0.06, 0.0, 0.06, 1.0], [0.06, 1.0, 0.46, 1.0], [0.46, 1.0, 0.6, 0.86], [0.6, 0.86, 0.6, 0.7], [0.6, 0.7, 0.46, 0.55], [0.46, 0.55, 0.06, 0.55], [0.3, 0.55, 0.68, 0.0], [0.24, 0.55, 0.62, 0.0]],
}


func _tulis(a: Adonan, kata: String, di: Vector3, besar: float) -> void:
	for k: int in kata.length():
		for g: Array in HURUF[kata[k]]:
			_garis(a, Vector2(di.x + (float(k) * 0.82 + float(g[0])) * besar, di.y + float(g[1]) * besar), Vector2(di.x + (float(k) * 0.82 + float(g[2])) * besar, di.y + float(g[3]) * besar), besar * 0.125, di.z)


## Papan pelajaran: tulang dan daging sebagai dua orang yang berbeda.
func _papan_tulis() -> void:
	var a: Adonan = Adonan.new()
	var w: float = 1.42
	a.pakai(Adonan.Sel.POLOS, Color(0.035, 0.045, 0.042, 0.03), 0.8)
	var debu: Callable = func(x: float, y: float) -> Color:
		var g: float = 0.8 + 0.7 * acak(x * 3.0 + y * 5.0)
		return Color(0.034 * g, 0.045 * g, 0.042 * g, 0.03)
	_dinding(a, -w, w, 0.95, 3.0, 0.0, debu, 0.5)
	a.pakai(Adonan.Sel.LANTAI, Color(0.9, 0.85, 0.8, 0), 1.0)
	a.balok(Vector3(0, 1.97, -0.05), Vector3(w * 2.0, 2.1, 0.06))
	# Punggungnya papan yang lebih terang, dengan daftar sisa kapur dari pelajaran sebelumnya.
	a.pakai(Adonan.Sel.LANTAI, Color(1.0, 0.86, 0.72, 0.1), 0.8)
	a.segiempat(Vector3(-w, 0.98, -0.084), Vector3(w, 0.98, -0.084), Vector3(w, 2.98, -0.084), Vector3(-w, 2.98, -0.084), Vector3.FORWARD)
	a.pakai(Adonan.Sel.POLOS, Color(0.42, 0.27, 0.16, 0.05), 1.0)
	for s: float in [-1.0, 1.0]:
		a.balok(Vector3(s * (w + 0.03), 1.97, 0.0), Vector3(0.12, 2.2, 0.1))
		a.balok(Vector3(s * (w - 0.1), 0.6, 0.0), Vector3(0.1, 1.2, 0.1))
		a.batang(Vector3(s * (w - 0.1), 0.02, 0.3), Vector3(s * (w - 0.1), 1.1, -0.02), [[0.0, 0.05], [1.0, 0.045]], 4)
		a.batang(Vector3(s * (w + 0.03), 3.05, 0), Vector3(s * (w + 0.03), 3.24, 0), [[0.0, 0.05], [0.5, 0.08], [1.0, 0.01]], 5)
	for y: float in [0.92, 3.03]:
		a.balok(Vector3(0, y, 0.0), Vector3(w * 2.0 + 0.16, 0.12, 0.11))
	a.balok(Vector3(0, 0.96, 0.09), Vector3(w * 1.7, 0.03, 0.12))
	for y: float in [1.2, 1.97, 2.74]:
		a.balok(Vector3(0, y, -0.11), Vector3(w * 1.94, 0.13, 0.06))
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(s * w * 0.9, 1.24, -0.13), Vector3(0, 2.7, -0.13), [[0.0, 0.05], [1.0, 0.05]], 4)
	_badan_terbelah(a, Vector3(0, 1.03, 0.012), 1.02, 0.12, true)
	# Garis potong, dua panah ke luar, nama tiap belahan, dan catatan pengajar.
	a.pakai(Adonan.Sel.POLOS, KAPUR, 1.0)
	for k: int in 11:
		_garis(a, Vector2(0.0, 1.06 + 0.17 * float(k)), Vector2(0.0, 1.15 + 0.17 * float(k)), 0.018, 0.012)
	for s: float in [-1.0, 1.0]:
		_garis(a, Vector2(0.5 * s, 2.02), Vector2(0.74 * s, 2.02), 0.022, 0.012)
		_garis(a, Vector2(0.66 * s, 2.09), Vector2(0.75 * s, 2.02), 0.022, 0.012)
		_garis(a, Vector2(0.66 * s, 1.95), Vector2(0.75 * s, 2.02), 0.022, 0.012)
		for k: int in 7:
			var y: float = 1.78 - 0.1 * float(k)
			var x0: float = 0.62 + 0.05 * acak(float(k) + s)
			var x1: float = x0 + 0.22 + 0.42 * acak(float(k) * 1.9 + s * 3.0)
			_garis(a, Vector2(x0 * s, y), Vector2(minf(x1, 1.3) * s, y + 0.01), 0.022, 0.012)
	_tulis(a, "OSSA", Vector3(-1.33, 2.58, 0.012), 0.3)
	_tulis(a, "CARO", Vector3(0.36, 2.58, 0.012), 0.3)
	# Kapur dan kain penghapus di palangnya.
	for x: float in [-0.7, -0.52, 0.35]:
		a.balok(Vector3(x, 0.985, 0.1), Vector3(0.09, 0.02, 0.02), Basis(Vector3.UP, x))
	a.pakai(Adonan.Sel.KAIN, Color(0.6, 0.6, 0.6, 0), 2.0)
	a.balok(Vector3(0.9, 1.0, 0.1), Vector3(0.2, 0.05, 0.11), Basis(Vector3.UP, 0.3))
	_pasang(a, true, sisi(T.PAPAN_SISI) * Transform3D(Basis(Vector3.RIGHT, -0.05), Vector3(0, 0, -T.PAPAN_JAUH + 0.12)))


## Mimbar dengan buku pelajaran besar, terbuka ke arah meja bedah.
func _mimbar() -> void:
	var a: Adonan = Adonan.new()
	var u: Vector3 = T.MIMBAR_UKURAN
	a.pakai(Adonan.Sel.POLOS, UKIR_TUA, 1.0)
	a.balok(Vector3(0, 0.06, 0), Vector3(u.x, 0.12, u.z))
	for s: Array in [[Vector3(0, 0.12, 0.29), Vector3(0.72, 0, 0), Vector3.BACK], [Vector3(0, 0.12, -0.29), Vector3(-0.72, 0, 0), Vector3.FORWARD], [Vector3(0.36, 0.12, 0), Vector3(0, 0, -0.58), Vector3.RIGHT], [Vector3(-0.36, 0.12, 0), Vector3(0, 0, 0.58), Vector3.LEFT]]:
		_panel(a, (s[0] as Vector3) - (s[1] as Vector3) * 0.5, s[1], 0.82, s[2], abu(0.6), KAYU, 0)
	a.pakai(Adonan.Sel.POLOS, UKIR, 1.0)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_bubut(a, Vector3(s.x * 0.38, 0.12, s.y * 0.31), 0.84, 0.04, BUBUT_KAYA, 5)
	a.balok(Vector3(0, 0.98, 0), Vector3(0.9, 0.06, 0.7))
	# Meja miring: sisi pembaca (+z) lebih rendah.
	var m: Transform3D = Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 1.12, 0.0))
	a.pakai(Adonan.Sel.LANTAI, KAYU, 1.2)
	a.balok(m * Vector3(0, 0, 0), Vector3(1.06, 0.05, 0.72), m.basis)
	a.pakai(Adonan.Sel.POLOS, UKIR, 1.0)
	a.balok(m * Vector3(0, 0.045, 0.34), Vector3(1.06, 0.06, 0.05), m.basis)
	a.balok(Vector3(0, 1.08, -0.2), Vector3(0.7, 0.26, 0.08))
	a.pakai(Adonan.Sel.POLOS, Color(0.11, 0.04, 0.025, 0), 1.0)
	a.balok(m * Vector3(0, 0.04, -0.03), Vector3(0.98, 0.03, 0.62), m.basis)
	for s: float in [-1.0, 1.0]:
		# Lembaran yang melengkung ke lipatan tengah.
		var tepi: Array = [[0.01, 0.055], [0.1, 0.105], [0.27, 0.1], [0.46, 0.06]]
		for k: int in 3:
			var x0: float = float(tepi[k][0]) * s
			var x1: float = float(tepi[k + 1][0]) * s
			var y0: float = tepi[k][1]
			var y1: float = tepi[k + 1][1]
			a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3:
				var q: Vector3 = m.affine_inverse() * v
				return Vector3(lerpf(0.1, 0.9, clampf(absf(q.x) / 0.46, 0.0, 1.0)), lerpf(0.1, 0.9, clampf((q.z + 0.32) / 0.58, 0.0, 1.0)), float(Adonan.Sel.LABEL))
			if s < 0.0:
				a.uv_khusus = Callable()
				a.pakai(Adonan.Sel.TULANG, Color(0.86, 0.8, 0.68, 0.05), 1.5)
			else:
				a.pakai(Adonan.Sel.LABEL, Color(0.95, 0.92, 0.85, 0.05), 1.0)
			a.segiempat(m * Vector3(x0, y0, -0.32), m * Vector3(x1, y1, -0.32), m * Vector3(x1, y1, 0.26), m * Vector3(x0, y0, 0.26), m.basis.y, gelap(a.warna, 0.6 if k == 0 else 1.0), a.warna, a.warna, gelap(a.warna, 0.6 if k == 0 else 1.0))
			a.uv_khusus = Callable()
			a.pakai(Adonan.Sel.POLOS, Color(0.5, 0.43, 0.31, 0), 1.0)
			a.segiempat(m * Vector3(x0, 0.05, 0.26), m * Vector3(x1, 0.05, 0.26), m * Vector3(x1, y1, 0.26), m * Vector3(x0, y0, 0.26), m.basis.z)
			a.segiempat(m * Vector3(x0, 0.05, -0.32), m * Vector3(x1, 0.05, -0.32), m * Vector3(x1, y1, -0.32), m * Vector3(x0, y0, -0.32), -m.basis.z)
		a.segiempat(m * Vector3(0.46 * s, 0.05, -0.32), m * Vector3(0.46 * s, 0.05, 0.26), m * Vector3(0.46 * s, 0.06, 0.26), m * Vector3(0.46 * s, 0.06, -0.32), m.basis.x * s)
	# Halaman kiri: gambar yang sama dengan di papan tulis. Digambar di bidang buku.
	var g: Adonan = Adonan.new()
	_badan_terbelah(g, Vector3(0, 0, 0), 0.3, 0.06, false)
	a.tempel(g.jadi(), m * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(-0.24, 0.112, 0.235)))
	# Pita pembatas dan lilin yang meleleh di sudutnya.
	a.pakai(Adonan.Sel.POLOS, Color(0.3, 0.03, 0.04, 0), 1.0)
	a.balok(m * Vector3(0.02, 0.07, 0.3), Vector3(0.035, 0.01, 0.2), m.basis)
	a.balok(Vector3(0.02, 0.88, 0.375), Vector3(0.035, 0.26, 0.01))
	a.pakai(Adonan.Sel.POLOS, EMAS, 1.0)
	var c: Vector3 = Vector3(0.44, 1.26, -0.28)
	a.batang(c + Vector3(0, -0.06, 0), c, [[0.0, 0.035], [0.6, 0.03], [1.0, 0.07]], 6)
	_batang_lilin(a, c, 0.15)
	var di: Transform3D = Transform3D(Basis(Vector3.UP, atan2(-T.MIMBAR.x, -T.MIMBAR.y)), v3(T.MIMBAR, 0))
	_api(di * (c + Vector3(0, 0.15, 0)), 0.17)
	_pendar(di * Transform3D(Basis.IDENTITY, c + Vector3(0, 0.22, -0.03)), 0.6, Color(1.0, 0.55, 0.2, 0.35))
	_pasang(a, true, di)
	# Lembar catatan murid yang berserakan sampai ke arah gerbang.
	var k: Adonan = Adonan.new()
	for n: Array in [[Vector2(-2.3, -5.2), 0.4], [Vector2(-1.6, -7.6), 1.9], [Vector2(-3.9, -4.9), 2.6], [Vector2(1.7, -9.8), 0.9], [Vector2(-1.9, -11.4), 2.2], [Vector2(-2.1, 2.4), 1.2]]:
		_kertas(k, n[0], n[1])
	_pasang(k, false)


func _kertas(a: Adonan, p: Vector2, putar: float) -> void:
	a.pakai(Adonan.Sel.LABEL, Color(0.72, 0.69, 0.62, 0.02), 1.0)
	var x: Vector3 = v3(Vector2.from_angle(putar) * 0.13, 0)
	var z: Vector3 = v3(Vector2.from_angle(putar).orthogonal() * 0.18, 0)
	var o: Vector3 = v3(p, 0.032)
	a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3:
		var q: Vector3 = v - o
		return Vector3(lerpf(0.1, 0.9, 0.5 + 0.5 * q.dot(x) / x.length_squared()), lerpf(0.1, 0.9, 0.5 - 0.5 * q.dot(z) / z.length_squared()), float(Adonan.Sel.LABEL))
	a.segiempat(o - x - z, o + x - z + Vector3(0, 0.03, 0), o + x + z, o - x + z, Vector3.UP)
	a.uv_khusus = Callable()


# --- Mulut tangga -----------------------------------------------------------------------

## Sisi masuk: tangga naik dari lorong bawah tanah, diapit lemari alat dan rak toples.
func _tangga() -> void:
	var l: float = T.luar_dinding()
	var h: float = lebar(l)
	var g: float = T.TANGGA
	var a: Adonan = Adonan.new()
	var lubang: Array[Vector2] = lengkung(g, 0.0, 1.95, 3.0, 6)
	a.pakai(Adonan.Sel.BATU, KAYU, 0.42)
	_dinding_lubang(a, h, 0.0, T.TEMBOK, -l, lubang, _cat_batu(h, 3.0, -1.0))
	a.pakai(Adonan.Sel.BATU, Color(1.0, 0.97, 0.94, 0.03), 0.6)
	_bingkai_lubang(a, lubang, -l + 0.1, 0.34, 0.26, true)
	# Anak tangga turun ke luar, makin ke bawah makin kena cahaya lampu minyak dari lorong.
	var anak: int = 15
	for k: int in anak:
		var z: float = -T.TANGGA_DEPAN - 0.32 * float(k)
		var y: float = -0.24 * float(k + 1)
		var panas: float = smoothstep(3.0, 14.0, float(k))
		var w: Color = Color(lerpf(0.62, 1.0, panas), lerpf(0.6, 0.78, panas), lerpf(0.62, 0.5, panas), 0.05 + 0.4 * panas)
		a.segiempat(Vector3(-g, y + 0.24, z), Vector3(g, y + 0.24, z), Vector3(g, y, z), Vector3(-g, y, z), Vector3.FORWARD, w, w, w, w)
		a.segiempat(Vector3(-g, y, z), Vector3(g, y, z), Vector3(g, y, z - 0.32), Vector3(-g, y, z - 0.32), Vector3.UP, gelap(w, 0.9), gelap(w, 0.9), gelap(w, 0.55), gelap(w, 0.55))
	var ujung: float = -T.TANGGA_DEPAN - 0.32 * float(anak)
	var dasar: float = -0.24 * float(anak)
	for s: float in [-1.0, 1.0]:
		for k: int in 5:
			var z0: float = lerpf(-T.TANGGA_DEPAN, ujung, float(k) / 5.0)
			var z1: float = lerpf(-T.TANGGA_DEPAN, ujung, float(k + 1) / 5.0)
			var p0: float = float(k) / 5.0
			var p1: float = float(k + 1) / 5.0
			var w0: Color = Color(0.8 + 0.2 * p0, 0.62 + 0.12 * p0, 0.46 - 0.04 * p0, 0.1 + 0.6 * p0)
			var w1: Color = Color(0.8 + 0.2 * p1, 0.62 + 0.12 * p1, 0.46 - 0.04 * p1, 0.1 + 0.6 * p1)
			var atas0: float = 0.0 if z0 > -l else lerpf(3.0, 3.0 + dasar + 0.8, (-l - z0) / (-l - ujung))
			var atas1: float = 0.0 if z1 > -l - 0.3 else lerpf(3.0, 3.0 + dasar + 0.8, (-l - z1) / (-l - ujung))
			a.segiempat(Vector3(g * s, dasar - 0.3, z0), Vector3(g * s, dasar - 0.3, z1), Vector3(g * s, maxf(atas1, 0.0), z1), Vector3(g * s, maxf(atas0, 0.0), z0), Vector3(-s, 0, 0), w0, w1, w1, w0)
	# Langit-langit lorong tangga yang ikut turun, lalu dinding ujungnya.
	a.segiempat(Vector3(-g, 3.0, -l), Vector3(g, 3.0, -l), Vector3(g, 3.0 + dasar + 0.8, ujung), Vector3(-g, 3.0 + dasar + 0.8, ujung), Vector3.DOWN, Color(0.34, 0.2, 0.12, 0.05), Color(0.34, 0.2, 0.12, 0.05), Color(1.25, 0.82, 0.42, 1.0), Color(1.25, 0.82, 0.42, 1.0))
	a.segiempat(Vector3(-g, dasar - 0.3, ujung), Vector3(g, dasar - 0.3, ujung), Vector3(g, 3.2 + dasar + 0.8, ujung), Vector3(-g, 3.2 + dasar + 0.8, ujung), Vector3.BACK, Color(1.0, 0.72, 0.4, 0.9), Color(1.0, 0.72, 0.4, 0.9), Color(0.8, 0.5, 0.3, 0.3), Color(0.8, 0.5, 0.3, 0.3))
	# Daging itu naik lewat sini: tiap anak tangganya kena, makin ke atas makin habis.
	a.pakai(Adonan.Sel.POLOS, Color.WHITE, 1.0)
	for k: int in anak:
		var z: float = -T.TANGGA_DEPAN - 0.32 * float(k)
		var y: float = -0.24 * float(k + 1)
		var x: float = -0.35 + 0.16 * sin(float(k) * 0.9)
		var w: float = 0.16 + 0.17 * acak(float(k) * 2.3)
		var c: Color = Noda.warna(0.15 + 0.5 * acak(float(k) * 1.1))
		a.segiempat(Vector3(x - w, y + 0.003, z + 0.002), Vector3(x + w, y + 0.003, z + 0.002), Vector3(x + w * 0.8, y + 0.003, z - 0.32), Vector3(x - w * 0.7, y + 0.003, z - 0.32), Vector3.UP, c, c, Noda.warna(0.8), Noda.warna(0.8))
		var j: float = 0.08 + 0.15 * acak(float(k) * 3.7)
		a.segiempat(Vector3(x - w * 0.5, y + 0.24, z - 0.004), Vector3(x + w * 0.6, y + 0.24, z - 0.004), Vector3(x + w * 0.35, y + 0.24 - j, z - 0.004), Vector3(x - w * 0.3, y + 0.24 - j * 0.7, z - 0.004), Vector3.FORWARD, c, c, Noda.warna(1.0), Noda.warna(1.0))
	# Tembok rendah di kiri dan kanan lubang.
	for s: float in [-1.0, 1.0]:
		var x: float = s * (g + T.TANGGA_TEBAL * 0.5)
		var pj: float = l - T.TANGGA_DEPAN
		a.pakai(Adonan.Sel.BATU, Color(0.92, 0.9, 0.9, 0.02), 0.62)
		a.balok(Vector3(x, 0.41, -T.TANGGA_DEPAN - pj * 0.5), Vector3(T.TANGGA_TEBAL, 0.86, pj))
		a.pakai(Adonan.Sel.BATU, Color(1, 1, 1, 0.05), 0.9)
		a.balok(Vector3(x, 0.89, -T.TANGGA_DEPAN - pj * 0.5 + 0.03), Vector3(T.TANGGA_TEBAL + 0.1, 0.12, pj + 0.1))
		a.balok(Vector3(x, 0.5, -T.TANGGA_DEPAN - 0.02), Vector3(T.TANGGA_TEBAL + 0.1, 1.0, 0.34))
	# Usungan mayat ditaruh melintang di atas temboknya: semua badan naik lewat sini.
	a.pakai(Adonan.Sel.POLOS, gelap(UKIR, 0.9), 1.0)
	for z: float in [-14.02, -14.62]:
		a.batang(Vector3(-1.95, 0.99, z), Vector3(2.0, 0.99, z + 0.08), [[0.0, 0.035], [0.1, 0.028], [0.9, 0.028], [1.0, 0.035]], 5)
	a.pakai(Adonan.Sel.KAIN, Color(0.8, 0.78, 0.74, 0), 0.8)
	for k: int in 5:
		var x0: float = -1.15 + 0.46 * float(k)
		var turun: Array[float] = [0.0, -0.05, -0.085, -0.09, -0.05, 0.0]
		a.segiempat(Vector3(x0, 0.99 + turun[k], -14.0), Vector3(x0 + 0.46, 0.99 + turun[k + 1], -14.0), Vector3(x0 + 0.46, 0.99 + turun[k + 1], -14.6), Vector3(x0, 0.99 + turun[k], -14.6), Vector3.UP, abu(1.0), abu(0.9), abu(0.8), abu(0.9))
		a.segiempat(Vector3(x0, 0.99 + turun[k], -13.98), Vector3(x0 + 0.46, 0.99 + turun[k + 1], -13.98), Vector3(x0 + 0.46, 0.84, -13.98), Vector3(x0, 0.84 - 0.06 * float(k % 2), -13.98), Vector3.BACK, abu(0.8), abu(0.7), abu(0.55), abu(0.6))
	a.pakai(Adonan.Sel.POLOS, Color(0.17, 0.085, 0.05, 0), 1.0)
	for x: float in [-0.6, 0.5]:
		a.balok(Vector3(x, 0.97, -14.3), Vector3(0.07, 0.02, 0.72))
	# Lengan kerekan di atas lubang, dengan tali dan kait kosong.
	a.pakai(Adonan.Sel.POLOS, UKIR, 1.0)
	a.balok(Vector3(-1.0, 3.9, -l + 0.2), Vector3(0.2, 0.2, 0.8))
	a.batang(Vector3(-1.0, 3.35, -l + 0.02), Vector3(-1.0, 3.85, -l + 0.45), [[0.0, 0.06], [1.0, 0.06]], 4)
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	a.batang(Vector3(-1.05, 3.68, -l + 0.45), Vector3(-0.95, 3.68, -l + 0.45), [[0.0, 0.12], [0.3, 0.09], [0.7, 0.09], [1.0, 0.12]], 8)
	_tali(a, [Vector3(-1.0, 3.6, -l + 0.52), Vector3(-1.0, 1.75, -l + 0.52)])
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	a.batang(Vector3(-1.0, 1.77, -l + 0.52), Vector3(-1.0, 1.58, -l + 0.52), [[0.0, 0.015], [1.0, 0.022]], 4)
	a.batang(Vector3(-1.0, 1.58, -l + 0.52), Vector3(-0.92, 1.5, -l + 0.52), [[0.0, 0.022], [1.0, 0.018]], 4)
	a.batang(Vector3(-0.92, 1.5, -l + 0.52), Vector3(-0.86, 1.62, -l + 0.52), [[0.0, 0.018], [1.0, 0.004]], 4)
	_tirai_masuk(a, l)
	_pasang(a, false, sisi(T.PINTU))
	var pintu: Transform3D = sisi(T.PINTU)
	var bara: Color = Color(1.0, 0.42, 0.12, 0.15)
	for k: int in 8:
		var u0: float = lerpf(-1.0, 1.0, float(k) / 8.0)
		var u1: float = lerpf(-1.0, 1.0, float(k + 1) / 8.0)
		var x0: float = u0 * (g + 0.5)
		var x1: float = u1 * (g + 0.5)
		var habis: Color = Color(bara.r, bara.g, bara.b, 0.0)
		# Habis di kedua sisinya juga, supaya tidak ada garis di lantai.
		var w0: Color = Color(bara.r, bara.g, bara.b, bara.a * (1.0 - u0 * u0))
		var w1: Color = Color(bara.r, bara.g, bara.b, bara.a * (1.0 - u1 * u1))
		_sinar_semua.segiempat(pintu * Vector3(x0, 0.045, -T.TANGGA_DEPAN + 0.02), pintu * Vector3(x1, 0.045, -T.TANGGA_DEPAN + 0.02), pintu * Vector3(x1 * 1.35, 0.045, -T.TANGGA_DEPAN + 1.6), pintu * Vector3(x0 * 1.35, 0.045, -T.TANGGA_DEPAN + 1.6), Vector3.UP, w0, w1, Color(w1, w1.a * 0.4), Color(w0, w0.a * 0.4))
		_sinar_semua.segiempat(pintu * Vector3(x0 * 1.35, 0.045, -T.TANGGA_DEPAN + 1.6), pintu * Vector3(x1 * 1.35, 0.045, -T.TANGGA_DEPAN + 1.6), pintu * Vector3(x1 * 2.0, 0.045, -T.TANGGA_DEPAN + 4.6), pintu * Vector3(x0 * 2.0, 0.045, -T.TANGGA_DEPAN + 4.6), Vector3.UP, Color(w0, w0.a * 0.4), Color(w1, w1.a * 0.4), habis, habis)
	# Kolam cahaya lampu gantung di lingkaran batunya: mata pertama kali jatuh ke meja.
	for k: int in 16:
		var e0: Vector2 = Vector2.from_angle(TAU * float(k) / 16.0)
		var e1: Vector2 = Vector2.from_angle(TAU * float(k + 1) / 16.0)
		var hangat: Color = Color(1.0, 0.62, 0.26, 0.2)
		var luntur: Color = Color(1.0, 0.62, 0.26, 0.0)
		_sinar_semua.segiempat(v3(e0 * 0.1, 0.046), v3(e1 * 0.1, 0.046), v3(e1 * 1.9, 0.046), v3(e0 * 1.9, 0.046), Vector3.UP, hangat, hangat, Color(hangat, 0.14), Color(hangat, 0.14))
		_sinar_semua.segiempat(v3(e0 * 1.9, 0.046), v3(e1 * 1.9, 0.046), v3(e1 * 3.7, 0.046), v3(e0 * 3.7, 0.046), Vector3.UP, Color(hangat, 0.14), Color(hangat, 0.14), luntur, luntur)
	_pendar(pintu * Transform3D(Basis.IDENTITY, Vector3(0, 0.9, -l + 0.5)), 2.6, Color(1.0, 0.45, 0.14, 0.16))
	var b: Adonan = Adonan.new()
	_rak_toples(b, Vector3(3.4, 0, -l + 0.35))
	_lemari_alat(b, Vector3(-3.4, 0, -l + 0.35))
	_pasang(b, false, sisi(T.PINTU))
	# Lentera di kedua tiang tembok rendah.
	var c: Adonan = Adonan.new()
	for s: float in [-1.0, 1.0]:
		_lentera(c, sisi(T.PINTU) * Transform3D(Basis.IDENTITY, Vector3(1.93 * s, 3.45, -l + 0.32)), s > 0.0)
	_pasang(c, false)


## Tirai panggung: lambrekin berlekuk di atas, dua helai panjang di pinggir.
func _tirai_masuk(a: Adonan, l: float) -> void:
	a.pakai(Adonan.Sel.TIRAI, Color(0.9, 0.85, 0.85, 0.05), 0.5)
	var n: int = 24
	for k: int in n:
		var x0: float = lerpf(-6.0, 6.0, float(k) / float(n))
		var x1: float = lerpf(-6.0, 6.0, float(k + 1) / float(n))
		var y0: float = 4.6 + 0.42 * absf(sin(x0 * PI / 3.0))
		var y1: float = 4.6 + 0.42 * absf(sin(x1 * PI / 3.0))
		var z0: float = -l + 0.3 + 0.07 * float(k % 2)
		var z1: float = -l + 0.3 + 0.07 * float((k + 1) % 2)
		a.segiempat(Vector3(x0, y0, z0), Vector3(x1, y1, z1), Vector3(x1, 5.75, z1 - 0.1), Vector3(x0, 5.75, z0 - 0.1), Vector3.BACK, abu(0.95, 0.05), abu(0.8, 0.05), abu(0.4), abu(0.45))
	for s: float in [-1.0, 1.0]:
		for k: int in 4:
			var x0: float = s * (5.12 + 0.24 * float(k))
			var x1: float = s * (5.12 + 0.24 * float(k + 1))
			var z0: float = -l + 0.3 + 0.12 * float(k % 2)
			var z1: float = -l + 0.3 + 0.12 * float((k + 1) % 2)
			a.segiempat(Vector3(x0, 0.03, z0), Vector3(x1, 0.03, z1), Vector3(x1, 4.8, z1), Vector3(x0, 4.8, z0), Vector3(0, 0, 1), abu(0.45), abu(0.35), abu(0.8), abu(0.7))
	a.pakai(Adonan.Sel.POLOS, UKIR, 1.0)
	a.balok(Vector3(0, 5.82, -l + 0.24), Vector3(12.3, 0.2, 0.34))
	a.balok(Vector3(0, 5.98, -l + 0.28), Vector3(12.4, 0.1, 0.46))
	# Papan nama gedung di atas pintu masuk, dengan tengkorak pahatan di puncaknya.
	a.balok(Vector3(0, 7.2, -l + 0.08), Vector3(4.4, 1.7, 0.16))
	a.pakai(Adonan.Sel.LABEL, Color(0.6, 0.56, 0.48, 0.05), 1.0)
	for k: int in 2:
		var x0: float = -1.98 + 2.0 * float(k)
		a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3: return Vector3(clampf((v.x - x0) / 1.96, 0.005, 0.995), clampf((7.9 - v.y) / 1.4, 0.005, 0.995), float(Adonan.Sel.LABEL))
		a.segiempat(Vector3(x0, 6.5, -l + 0.17), Vector3(x0 + 1.96, 6.5, -l + 0.17), Vector3(x0 + 1.96, 7.9, -l + 0.17), Vector3(x0, 7.9, -l + 0.17), Vector3.BACK)
	a.uv_khusus = Callable()
	_lambang(a, Vector3(0, 8.45, -l + 0.12), 2.6)
	for s: float in [-1.0, 1.0]:
		_rusa(a, Vector3(4.1 * s, 7.3, -l + 0.02))


## Tengkorak di atas dua tulang bersilang.
func _lambang(a: Adonan, p: Vector3, besar: float) -> void:
	a.pakai(Adonan.Sel.TULANG, Color(0.52, 0.5, 0.46, 0.05), 2.0)
	for s: float in [-1.0, 1.0]:
		a.tulang(p + Vector3(-0.27 * s, -0.17, 0.02) * besar, p + Vector3(0.27 * s, 0.1, 0.02) * besar, 0.024 * besar, 1.75, 4)
	a.tempel(_ringkas()["kepala"], Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * besar), p + Vector3(0, 0, 0.09 * besar)), Color(0.56, 0.54, 0.5, 0.06))


func _rangka_lemari(a: Adonan, c: Vector3, papan: Array) -> void:
	a.pakai(Adonan.Sel.LANTAI, Color(0.55, 0.52, 0.52, 0), 0.8)
	a.balok(c + Vector3(0, 1.5, -0.3), Vector3(3.4, 3.0, 0.08))
	a.pakai(Adonan.Sel.POLOS, gelap(UKIR, 0.72), 1.0)
	for x: float in [-1.65, 1.65]:
		a.balok(c + Vector3(x, 1.5, 0), Vector3(0.1, 3.0, 0.68))
	a.balok(c + Vector3(0, 2.97, 0.02), Vector3(3.5, 0.12, 0.76))
	a.balok(c + Vector3(0, 0.08, 0.02), Vector3(3.44, 0.16, 0.72))
	for y: float in papan:
		a.balok(c + Vector3(0, y, 0), Vector3(3.3, 0.06, 0.64))


func _rak_toples(a: Adonan, c: Vector3) -> void:
	_rangka_lemari(a, c, [0.8, 1.55, 2.28])
	a.pakai(Adonan.Sel.POLOS, gelap(UKIR, 0.72), 1.0)
	a.balok(c + Vector3(0, 1.5, 0), Vector3(0.08, 3.0, 0.64))
	for baris: int in 4:
		for k: int in 8:
			var n: int = k * 7 + baris * 3
			if n % 6 == 0 or n % 7 == 3:
				continue
			var y: float = [0.16, 0.83, 1.58, 2.31][baris]
			var r: float = 0.13 + 0.03 * acak(float(n))
			_toples(a, c + Vector3(-1.42 + float(k) * 0.405, y, 0.08 + 0.08 * acak(float(n) * 2.0)), r, 0.3 + 0.24 * acak(float(n) * 3.0), n, 2 if n % 11 == 5 else -1, 0.07)


## Lemari alat seperti di teater Leiden. Yang kosong bekas alat yang sedang dipakai.
func _lemari_alat(a: Adonan, c: Vector3) -> void:
	_rangka_lemari(a, c, [0.95])
	for k: int in 4:
		var x: float = -1.2 + 0.8 * float(k)
		_panel(a, c + Vector3(x - 0.4, 0.16, 0.3), Vector3(0.8, 0, 0), 0.76, Vector3.BACK, abu(0.55), abu(0.95), k)
		a.pakai(Adonan.Sel.POLOS, EMAS, 1.0)
		a.balok(c + Vector3(x + 0.26, 0.55, 0.32), Vector3(0.05, 0.05, 0.05))
	var m: float = -0.22
	for k: int in 3:
		_gergaji(a, Transform3D(Basis(Vector3.BACK, 0.05 - 0.05 * float(k)).scaled(Vector3.ONE * (1.35 - 0.2 * float(k))), c + Vector3(-1.05, 2.62 - 0.33 * float(k), m)))
	for k: int in 7:
		if k != 4:
			_pisau(a, Transform3D(Basis(Vector3.BACK, -PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5), c + Vector3(-0.42 + 0.16 * float(k), 2.62, m)), 0.44 - 0.04 * float(k % 3))
	for k: int in 3:
		_tang(a, Transform3D(Basis(Vector3.BACK, -PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5).scaled(Vector3.ONE * 1.5), c + Vector3(-1.25 + 0.4 * float(k), 1.42, m)))
	# Jangka besar dan bor tengkorak.
	a.pakai(Adonan.Sel.POLOS, EMAS, 1.0)
	for s: float in [-1.0, 1.0]:
		a.batang(c + Vector3(1.05, 2.7, m), c + Vector3(1.05 + 0.33 * s, 1.55, m), [[0.0, 0.03], [0.8, 0.022], [1.0, 0.004]], 4)
	a.balok(c + Vector3(1.05, 2.1, m), Vector3(0.36, 0.035, 0.03))
	a.pakai(Adonan.Sel.POLOS, BAJA, 1.0)
	a.batang(c + Vector3(0.2, 1.95, m), c + Vector3(0.2, 1.12, m), [[0.0, 0.05], [0.12, 0.05], [0.16, 0.02], [0.8, 0.02], [0.84, 0.05], [1.0, 0.045]], 6)
	a.pakai(Adonan.Sel.POLOS, UKIR, 1.0)
	a.balok(c + Vector3(0.2, 1.98, m), Vector3(0.36, 0.06, 0.06))
	a.tempel(_ringkas()["kepala"], Transform3D(Basis(Vector3.UP, PI + 0.5).scaled(Vector3.ONE * 1.25), c + Vector3(-0.7, 1.1, 0.1)), Color(0.7, 0.68, 0.62, 0.06))


## Lentera gantung di ruang dunia. t di titik kaitnya.
func _lentera(a: Adonan, t: Transform3D, menyala: bool = true) -> void:
	a.pakai(Adonan.Sel.POLOS, BESI_TUA, 1.0)
	a.batang(t * Vector3(0, 0, -0.32), t * Vector3(0, 0, 0.02), [[0.0, 0.025], [1.0, 0.02]], 4)
	a.batang(t.origin, t * Vector3(0, -0.2, 0), [[0.0, 0.01], [1.0, 0.01]], 3)
	a.batang(t * Vector3(0, -0.2, 0), t * Vector3(0, -0.32, 0), [[0.0, 0.03], [1.0, 0.15]], 6)
	a.batang(t * Vector3(0, -0.66, 0), t * Vector3(0, -0.72, 0), [[0.0, 0.14], [1.0, 0.1]], 6)
	for k: int in 3:
		var s: float = TAU * float(k) / 3.0 + 0.4
		a.batang(t * Vector3(cos(s) * 0.125, -0.32, sin(s) * 0.125), t * Vector3(cos(s) * 0.125, -0.66, sin(s) * 0.125), [[0.0, 0.012], [1.0, 0.012]], 3)
	_batang_lilin(a, t * Vector3(0, -0.66, 0), 0.12)
	if menyala:
		_api(t * Vector3(0, -0.54, 0), 0.19)
		_pendar(t * Transform3D(Basis.IDENTITY, Vector3(0, -0.47, 0.02)), 0.8, Color(1.0, 0.6, 0.24, 0.42))


# --- Gerbang dan malam di luar --------------------------------------------------------------

static func _atas_gerbang(x: float) -> float:
	var w: float = T.GERBANG_LUBANG * 0.5
	return 3.35 + (T.GERBANG_TINGGI - 3.35) * sqrt(maxf(0.0, 1.0 - x * x / (w * w)))


func _gerbang() -> void:
	var a: Adonan = Adonan.new()
	var l: float = T.luar_dinding()
	var h: float = lebar(l)
	var w: float = T.GERBANG_LUBANG * 0.5
	var lubang: Array[Vector2] = lengkung(w, 0.0, 3.35, T.GERBANG_TINGGI, 8)
	a.pakai(Adonan.Sel.BATU, KAYU, 0.42)
	_dinding_lubang(a, h, 0.0, T.TEMBOK, -l, lubang, _cat_batu(h, 40.0, -1.0))
	# Tebal temboknya kena cahaya bulan dari luar.
	_tebal_lubang(a, lubang, -l, -l - 1.1, 1.0, Color(0.62, 0.68, 0.8, 0.06), Color(0.8, 0.95, 1.0, 0.55), false)
	a.pakai(Adonan.Sel.BATU, Color(1, 1, 1, 0.05), 0.6)
	_bingkai_lubang(a, lubang, -l + 0.1, 0.42, 0.28, true)
	a.balok(Vector3(0, 0.02, -l - 0.5), Vector3(w * 2.0 + 0.3, 0.08, 1.3))
	# Batu kunci bertengkorak, lalu piagam gedung di atasnya.
	a.balok(Vector3(0, 5.35, -l + 0.16), Vector3(0.72, 0.95, 0.4), Basis.IDENTITY, 1.15)
	_lambang(a, Vector3(0, 5.42, -l + 0.3), 2.5)
	a.pakai(Adonan.Sel.POLOS, gelap(UKIR, 0.9), 1.0)
	a.balok(Vector3(0, 6.2, -l + 0.16), Vector3(h * 2.0, 0.2, 0.34))
	for s: float in [-1.0, 1.0]:
		for k: int in 3:
			_panel(a, Vector3(s * (3.35 + float(k) * 0.98) - 0.49, 4.4, -l + 0.08), Vector3(0.98, 0, 0), 1.75, Vector3.BACK, abu(0.45), abu(0.85, 0.03), k)
		a.balok(Vector3(s * 2.86, 5.3, -l + 0.12), Vector3(0.14, 1.75, 0.18))
	# Jendela bundar tepat di atas gerbang.
	var bundar: Array[Vector2] = []
	for k: int in 12:
		bundar.append(Vector2(0, 7.8) + Vector2.from_angle(TAU * float(k) / 12.0) * 1.12)
	a.pakai(Adonan.Sel.POLOS, Color(0.42, 0.72, 0.82, 0.9), 0.7)
	for k: int in 12:
		a.segitiga(Vector3(0, 7.8, -l + 0.03), _dua(bundar[k], -l + 0.03), _dua(bundar[(k + 1) % 12], -l + 0.03), Vector3.BACK, Color(0.55, 0.85, 0.95, 0.95), gelap(a.warna, 0.75), gelap(a.warna, 0.75))
	a.pakai(Adonan.Sel.POLOS, Color(0.03, 0.035, 0.04, 0), 1.0)
	for k: int in 4:
		a.balok(Vector3(0, 7.8, -l + 0.07), Vector3(2.2, 0.08, 0.07), Basis(Vector3.BACK, PI * float(k) / 4.0))
	a.pakai(Adonan.Sel.BATU, Color(1, 1, 1, 0.04), 0.6)
	for k: int in 12:
		var p: Vector2 = (bundar[k] + bundar[(k + 1) % 12]) * 0.5
		var arah: float = (bundar[(k + 1) % 12] - bundar[k]).angle()
		a.balok(_dua(p + (p - Vector2(0, 7.8)).normalized() * 0.1, -l + 0.08), Vector3(0.66, 0.24, 0.24), Basis(Vector3.BACK, arah))
	for s: float in [-1.0, 1.0]:
		_rusa(a, Vector3(4.2 * s, 7.45, -l + 0.02))
		# Tali lonceng tutup gedung tidak ada lagi. Tinggal pelat besinya.
		a.pakai(Adonan.Sel.POLOS, BESI_TUA, 1.0)
		for y: float in [0.75, 2.75]:
			a.balok(Vector3(s * (w - 0.02), y, -l - 0.55), Vector3(0.12, 0.22, 0.3))
	# Telapak merah di kusen, setinggi orang yang belajar berdiri.
	a.pakai(Adonan.Sel.POLOS, DARAH, 1.0)
	_tapak(a, Transform3D(Basis(Vector3.BACK, 0.25).scaled(Vector3.ONE * 1.5), Vector3(-2.45, 1.05, -l + 0.255)), true)
	_tapak(a, Transform3D(Basis(Vector3.BACK, -0.2).scaled(Vector3.ONE * 1.5), Vector3(-2.5, 1.5, -l + 0.255)), true)
	_tapak(a, Transform3D(Basis(Vector3.BACK, 0.5).scaled(Vector3.ONE * 1.5), Vector3(2.44, 0.75, -l + 0.255)), false)
	_pasang(a, false)
	for s: float in [1.0, -1.0]:
		var d: Adonan = Adonan.new()
		_daun_gerbang(d, s)
		_daun.append(_pasang(d, false, Transform3D(Basis.IDENTITY, Vector3(-w * s, 0, -l - 0.55))))
	var r: Adonan = Adonan.new()
	_rantai_gerbang(r)
	_rantai = _pasang(r, false, Transform3D(Basis.IDENTITY, Vector3(0, 0, -l - 0.55)))
	# Lentera hangat di mulut jalan: tanda ke mana harus pergi.
	var c: Adonan = Adonan.new()
	for s: float in [-1.0, 1.0]:
		_lentera(c, Transform3D(Basis(Vector3.UP, -PI * 0.5 * s), Vector3(s * (T.GERBANG_JALAN * 0.5 - 0.3), 3.05, -11.1)))
		_lentera(c, Transform3D(Basis.IDENTITY, Vector3(s * 2.92, 3.9, -l + 0.4)))
		# Daftar nama yang pernah masuk gedung ini, berjajar di papan jalan keluar.
		for k: int in 5:
			var o: Vector3 = Vector3(s * (T.GERBANG_JALAN * 0.5 - 0.03), 1.62, -10.9 - 0.8 * float(k))
			c.pakai(Adonan.Sel.LABEL, Color(0.55, 0.5, 0.42, 0.03), 1.0)
			c.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3: return Vector3(clampf(0.5 + (v.z - o.z) * s / 0.5, 0.01, 0.99), clampf(0.5 - (v.y - o.y) / 0.62, 0.01, 0.99), float(Adonan.Sel.LABEL))
			if k % 2 == 0:
				c.segiempat(o + Vector3(0, -0.31, -0.25), o + Vector3(0, -0.31, 0.25), o + Vector3(0, 0.31, 0.25), o + Vector3(0, 0.31, -0.25), Vector3(-s, 0, 0))
			c.uv_khusus = Callable()
	_pasang(c, false)


## Satu daun gerbang. Titik nolnya di engsel, dan s menentukan arah memanjangnya.
func _daun_gerbang(a: Adonan, s: float) -> void:
	var w: float = T.GERBANG_LUBANG * 0.5
	var p: float = w - 0.03
	a.pakai(Adonan.Sel.POLOS, BESI_TUA, 1.0)
	# Rangka luar.
	a.balok(Vector3(s * 0.08, 1.72, 0), Vector3(0.14, 3.4, 0.14))
	a.balok(Vector3(s * (p - 0.05), 2.42, 0), Vector3(0.13, 4.8, 0.13))
	for y: float in [0.1, 0.98, 1.72, 3.3]:
		a.balok(Vector3(s * w * 0.5, y, 0), Vector3(w - 0.1, 0.12, 0.1))
	var lalu: Vector3 = Vector3(s * 0.06, _atas_gerbang(w - 0.04) - 0.1, 0)
	for k: int in 5:
		var x: float = lerpf(0.2, p, float(k + 1) / 5.0)
		var kini: Vector3 = Vector3(s * x, _atas_gerbang(w - x) - 0.1, 0)
		a.batang(lalu, kini, [[0.0, 0.08], [1.0, 0.08]], 4)
		lalu = kini
	# Pelat bawah berpaku, lalu jeruji sampai ke lengkungnya.
	a.pakai(Adonan.Sel.POLOS, gelap(BESI_TUA, 0.8), 1.0)
	a.balok(Vector3(s * w * 0.5, 0.54, 0), Vector3(w - 0.16, 0.8, 0.04))
	a.pakai(Adonan.Sel.POLOS, gelap(BESI_TUA, 1.5), 1.0)
	for k: int in 5:
		for y: float in [0.24, 0.84]:
			_permata(a, Vector3(s * (0.3 + 0.38 * float(k)), y, 0.02), 0.04, 0.04, 0.03)
	a.pakai(Adonan.Sel.POLOS, BESI_TUA, 1.0)
	for k: int in 6:
		var x: float = 0.36 + 0.29 * float(k)
		var atas: float = _atas_gerbang(w - x) - 0.12
		a.batang(Vector3(s * x, 1.0, 0), Vector3(s * x, atas, 0), [[0.0, 0.045], [1.0, 0.045]], 4)
		if k < 5:
			# Sulur besi di antara dua palang tengah.
			var c: Vector3 = Vector3(s * (x + 0.145), 1.35, 0)
			for j: int in 6:
				var u: float = TAU * float(j) / 6.0
				var v: float = TAU * float(j + 1) / 6.0
				a.batang(c + Vector3(cos(u) * 0.13, sin(u) * 0.24, 0), c + Vector3(cos(v) * 0.13, sin(v) * 0.24, 0), [[0.0, 0.022], [1.0, 0.022]], 3)
	# Pelat kunci, surat segel karantina, dan bekas tangan yang gagal membukanya.
	a.pakai(Adonan.Sel.POLOS, gelap(BESI_TUA, 1.9), 1.0)
	a.balok(Vector3(s * (p - 0.2), 1.72, 0.03), Vector3(0.36, 0.5, 0.1))
	if s > 0.0:
		_surat_segel(a, Vector3(0.95, 2.3, 0.06), 0.66, 0.05)
	a.pakai(Adonan.Sel.POLOS, DARAH, 1.0)
	_tapak(a, Transform3D(Basis(Vector3.BACK, 0.3 * s).scaled(Vector3.ONE * 1.5), Vector3(s * (p - 0.2), 1.7, 0.085)), s < 0.0)
	_tapak(a, Transform3D(Basis(Vector3.BACK, -0.35 * s).scaled(Vector3.ONE * 1.6), Vector3(s * 1.25, 0.62, 0.026)), s > 0.0)
	_tapak(a, Transform3D(Basis(Vector3.BACK, 0.1).scaled(Vector3.ONE * 1.6), Vector3(s * 0.8, 0.45, 0.026)), s < 0.0)
	if s < 0.0:
		# Kulit yang tersangkut di ujung jeruji.
		a.pakai(Adonan.Sel.KULIT, Color(0.8, 0.6, 0.58, 0.03), 2.0)
		a.pelat(PackedVector3Array([Vector3(-0.6, 1.8, 0.07), Vector3(-0.42, 1.8, 0.08), Vector3(-0.4, 1.4, 0.09), Vector3(-0.5, 1.02, 0.08), Vector3(-0.58, 1.3, 0.1)]), Vector3(0, 0, 0.014))


func _surat_segel(a: Adonan, p: Vector3, besar: float, putar: float) -> void:
	var t: Transform3D = Transform3D(Basis(Vector3.BACK, putar), p)
	a.pakai(Adonan.Sel.LABEL, Color(0.95, 0.92, 0.84, 0.1), 1.0)
	a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3:
		var q: Vector3 = t.affine_inverse() * v
		return Vector3(lerpf(0.08, 0.92, clampf(0.5 + q.x / (besar * 0.76), 0.0, 1.0)), lerpf(0.08, 0.92, clampf(0.5 - q.y / besar, 0.0, 1.0)), float(Adonan.Sel.LABEL))
	a.segiempat(t * Vector3(-besar * 0.38, -besar * 0.5, 0), t * Vector3(besar * 0.38, -besar * 0.5, 0), t * Vector3(besar * 0.38, besar * 0.5, 0), t * Vector3(-besar * 0.38, besar * 0.5, 0), Vector3.BACK)
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Color(0.34, 0.03, 0.03, 0.05), 1.0)
	a.batang(t * Vector3(besar * 0.18, -besar * 0.36, -0.005), t * Vector3(besar * 0.18, -besar * 0.36, 0.02), [[0.0, besar * 0.09], [1.0, besar * 0.075]], 7)


## Rantai dari luar: gedung ini dikunci oleh kota, bukan oleh penghuninya.
func _rantai_gerbang(a: Adonan) -> void:
	for baris: Array in [[1.72, 0.12, 0.2], [2.7, -0.1, 0.34]]:
		var n: int = 15
		for k: int in n:
			var u: float = (float(k) + 0.5) / float(n)
			var x: float = lerpf(-1.05, 1.05, u)
			var y: float = float(baris[0]) + float(baris[1]) * (u - 0.5) * 2.0 - sin(u * PI) * float(baris[2])
			a.pakai(Adonan.Sel.POLOS, gelap(BESI, 0.8 + 0.4 * float(k % 2)), 1.0)
			a.balok(Vector3(x, y, 0.12), Vector3(0.16, 0.075, 0.03) if k % 2 else Vector3(0.16, 0.03, 0.075), Basis(Vector3.BACK, float(baris[1]) - cos(u * PI) * float(baris[2]) * 1.4))
	a.pakai(Adonan.Sel.POLOS, EMAS, 1.0)
	a.balok(Vector3(0, 1.36, 0.15), Vector3(0.26, 0.28, 0.1))
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for s: float in [-1.0, 1.0]:
		a.balok(Vector3(0.08 * s, 1.56, 0.15), Vector3(0.035, 0.16, 0.035))
	a.balok(Vector3(0, 1.64, 0.15), Vector3(0.195, 0.035, 0.035))
	a.pakai(Adonan.Sel.POLOS, Color(0.02, 0.02, 0.02, 0), 1.0)
	a.balok(Vector3(0, 1.34, 0.205), Vector3(0.035, 0.09, 0.006))


## Kota yang tidur di seberang air: rumah bertangga, menara gereja, kincir, dan bulan.
func _malam() -> void:
	var a: Adonan = Adonan.new()
	var warna_langit: Array[Color] = [layar("22355f"), layar("1b2b55"), layar("101c42"), layar("080e26")]
	var tinggi: Array[float] = [-3.0, 5.0, 12.0, 26.0]
	a.pakai(Adonan.Sel.POLOS, Color.WHITE, 0.06)
	for k: int in 6:
		var s0: float = lerpf(-1.15, 1.15, float(k) / 6.0)
		var s1: float = lerpf(-1.15, 1.15, float(k + 1) / 6.0)
		var p: Vector3 = Vector3(sin(s0) * 30.0, 0, -11.0 - cos(s0) * 30.0)
		var q: Vector3 = Vector3(sin(s1) * 30.0, 0, -11.0 - cos(s1) * 30.0)
		for j: int in 3:
			a.segiempat(p + Vector3(0, tinggi[j], 0), q + Vector3(0, tinggi[j], 0), q + Vector3(0, tinggi[j + 1], 0), p + Vector3(0, tinggi[j + 1], 0), Vector3(0, 0, 1), warna_langit[j], warna_langit[j], warna_langit[j + 1], warna_langit[j + 1])
	a.pakai(Adonan.Sel.POLOS, layar("c4d2ee"), 1.0)
	for k: int in 34:
		var s: float = lerpf(-0.75, 0.75, acak(float(k) * 1.3))
		var y: float = lerpf(5.0, 17.0, acak(float(k) * 2.7))
		var r: float = 0.05 + 0.05 * acak(float(k) * 4.1)
		var p: Vector3 = Vector3(sin(s) * 29.4, y, -11.0 - cos(s) * 29.4)
		a.segiempat(p + Vector3(-r, 0, 0), p + Vector3(0, -r, 0), p + Vector3(r, 0, 0), p + Vector3(0, r, 0), Vector3.BACK)
	# Bulan, dengan bercak dan awan tipis yang lewat di depannya.
	var m: Vector3 = Vector3(0.75, 6.1, -39.0)
	a.pakai(Adonan.Sel.POLOS, layar("f2efd6"), 0.5)
	for k: int in 16:
		var s: Vector3 = Vector3(cos(TAU * float(k) / 16.0), sin(TAU * float(k) / 16.0), 0) * 1.55
		var t: Vector3 = Vector3(cos(TAU * float(k + 1) / 16.0), sin(TAU * float(k + 1) / 16.0), 0) * 1.55
		a.segitiga(m, m + s, m + t, Vector3.BACK, layar("fffbe6"), layar("dfe2d6"), layar("dfe2d6"))
	a.pakai(Adonan.Sel.POLOS, layar("b9bdb8"), 1.0)
	for c: Array in [[Vector2(-0.5, 0.45), 0.36], [Vector2(0.42, 0.1), 0.26], [Vector2(-0.2, -0.55), 0.3], [Vector2(0.62, 0.75), 0.18]]:
		for k: int in 6:
			var u: Vector2 = c[0]
			a.segitiga(m + _dua(u, 0.04), m + _dua(u + Vector2.from_angle(TAU * float(k) / 6.0) * float(c[1]), 0.04), m + _dua(u + Vector2.from_angle(TAU * float(k + 1) / 6.0) * float(c[1]), 0.04), Vector3.BACK)
	for c: Array in [[Vector3(-3.4, 5.1, -38.2), 5.2, 0.34], [Vector3(3.6, 7.3, -38.4), 4.4, 0.26], [Vector3(-6.0, 8.2, -38.0), 4.0, 0.3]]:
		a.pakai(Adonan.Sel.POLOS, layar("2c3d66"), 0.4)
		var o: Vector3 = c[0]
		a.segiempat(o + Vector3(-float(c[1]), 0, 0), o + Vector3(0, -float(c[2]), 0), o + Vector3(float(c[1]), 0, 0), o + Vector3(0, float(c[2]), 0), Vector3.BACK)
	# Tiga lapis atap, makin jauh makin menyatu dengan langit.
	var jauh: Color = layar("16224a")
	_menara(a, Vector3(-4.6, -1.0, -36.5), 6.4, 1.3, jauh)
	_kincir(a, Vector3(8.6, -1.0, -36.0), jauh)
	for k: int in 11:
		_rumah(a, Vector3(-17.0 + 3.3 * float(k), -1.2, -35.0), 2.9 + acak(float(k)) * 0.8, 3.1 + 1.1 * acak(float(k) * 3.7), jauh, k, false)
	for k: int in 9:
		_rumah(a, Vector3(-13.4 + 3.25 * float(k) + 0.5 * acak(float(k)), -1.2, -30.0), 2.5 + acak(float(k) * 2.2) * 0.7, 2.5 + 1.0 * acak(float(k) * 5.1), layar("0b1230"), k + 3, true)
	# Air gracht dan jalan bulan di atasnya, lalu pelataran batu di depan gerbang.
	a.pakai(Adonan.Sel.POLOS, Color.WHITE, 0.3)
	a.segiempat(Vector3(-26, -1.15, -21.5), Vector3(26, -1.15, -21.5), Vector3(26, -1.15, -31.0), Vector3(-26, -1.15, -31.0), Vector3.UP, layar("0c1433"), layar("0c1433"), layar("1c2b58"), layar("1c2b58"))
	for k: int in 9:
		var z: float = -22.4 - 0.85 * float(k)
		var r: float = 0.35 + 0.55 * acak(float(k) * 1.9) + 0.06 * float(k)
		var x: float = 0.45 + 0.35 * (acak(float(k) * 3.1) - 0.5)
		a.pakai(Adonan.Sel.POLOS, layar("9fb2d6" if k % 2 else "c9d3dc"), 1.0)
		a.segiempat(Vector3(x - r, -1.12, z), Vector3(x, -1.12, z + 0.12), Vector3(x + r, -1.12, z), Vector3(x, -1.12, z - 0.12), Vector3.UP)
	a.pakai(Adonan.Sel.BATU, Color.WHITE, 0.55)
	for x: int in range(-4, 4):
		for z: int in 3:
			var g: Array[Color] = []
			for c: Vector2 in [Vector2(x, z), Vector2(x + 1, z), Vector2(x + 1, z + 1), Vector2(x, z + 1)]:
				var t: float = clampf(1.0 - absf(c.x) / 4.0, 0.12, 1.0)
				g.append(Color(0.5 * t, 0.66 * t, 1.0 * t, 0))
			var o: Vector3 = Vector3(float(x) * 1.7, -0.02, -16.3 - 1.75 * float(z))
			a.segiempat(o, o + Vector3(1.7, 0, 0), o + Vector3(1.7, 0, -1.75), o + Vector3(0, 0, -1.75), Vector3.UP, g[0], g[1], g[2], g[3])
	# Tepi dermaga, tonggak, dan dua pohon gundul yang membingkai pemandangan.
	a.pakai(Adonan.Sel.POLOS, layar("0a0f24"), 1.0)
	a.balok(Vector3(0, -0.6, -21.6), Vector3(14, 1.2, 0.3))
	for x: float in [-3.2, -1.1, 1.3, 3.4]:
		a.batang(Vector3(x, 0, -21.3), Vector3(x, 0.85, -21.3), [[0.0, 0.14], [0.8, 0.11], [0.85, 0.16], [1.0, 0.1]], 6)
	for s: float in [-1.0, 1.0]:
		_pohon(a, Vector3(4.3 * s, 0, -20.4), s)
	_pasang(a, false, Transform3D.IDENTITY, bahan_nyala)
	_cahaya_bulan(m)


## Rumah kanal beratap tangga.
func _rumah(a: Adonan, p: Vector3, w: float, tinggi: float, warna: Color, nomor: int, jendela: bool) -> void:
	a.pakai(Adonan.Sel.POLOS, warna, 0.2)
	var h: float = w * 0.5
	a.segiempat(p + Vector3(-h, 0, 0), p + Vector3(h, 0, 0), p + Vector3(h, tinggi, 0), p + Vector3(-h, tinggi, 0), Vector3.BACK)
	if nomor % 4 == 2:
		# Atap lonceng.
		for t: Array in [[1.0, 0.62, 0.0, 0.55], [0.62, 0.5, 0.55, 1.1], [0.5, 0.12, 1.1, 1.45]]:
			a.segiempat(p + Vector3(-h * float(t[0]), tinggi + float(t[2]), 0), p + Vector3(h * float(t[0]), tinggi + float(t[2]), 0), p + Vector3(h * float(t[1]), tinggi + float(t[3]), 0), p + Vector3(-h * float(t[1]), tinggi + float(t[3]), 0), Vector3.BACK)
	else:
		for k: int in 4:
			var r: float = h * (0.86 - 0.22 * float(k))
			a.segiempat(p + Vector3(-r, tinggi + 0.34 * float(k), 0), p + Vector3(r, tinggi + 0.34 * float(k), 0), p + Vector3(r, tinggi + 0.34 * float(k + 1), 0), p + Vector3(-r, tinggi + 0.34 * float(k + 1), 0), Vector3.BACK)
	a.balok(p + Vector3(h * 0.55, tinggi + 0.75, -0.1), Vector3(0.26, 1.1, 0.1))
	if jendela:
		for k: int in 6:
			var nyala: bool = acak(float(nomor * 9 + k)) > 0.76
			a.pakai(Adonan.Sel.POLOS, layar("ffb648") if nyala else layar("16214a"), 1.0)
			var c: Vector3 = p + Vector3((float(k % 3) - 1.0) * w * 0.28, tinggi * (0.42 + 0.34 * float(k / 3)), 0.05)
			a.segiempat(c + Vector3(-0.13, -0.2, 0), c + Vector3(0.13, -0.2, 0), c + Vector3(0.13, 0.2, 0), c + Vector3(-0.13, 0.2, 0), Vector3.BACK)


func _menara(a: Adonan, p: Vector3, tinggi: float, w: float, warna: Color) -> void:
	a.pakai(Adonan.Sel.POLOS, warna, 0.2)
	for t: Array in [[1.0, 1.0, 0.0, 0.62], [1.2, 1.2, 0.62, 0.65], [0.72, 0.66, 0.65, 0.78], [0.9, 0.4, 0.78, 0.86], [0.42, 0.4, 0.86, 0.94], [0.5, 0.02, 0.94, 1.3]]:
		var h: float = w * 0.5
		a.segiempat(p + Vector3(-h * float(t[0]), tinggi * float(t[2]), 0), p + Vector3(h * float(t[0]), tinggi * float(t[2]), 0), p + Vector3(h * float(t[1]), tinggi * float(t[3]), 0), p + Vector3(-h * float(t[1]), tinggi * float(t[3]), 0), Vector3.BACK)


func _kincir(a: Adonan, p: Vector3, warna: Color) -> void:
	a.pakai(Adonan.Sel.POLOS, warna, 0.2)
	a.segiempat(p + Vector3(-1.1, 0, 0), p + Vector3(1.1, 0, 0), p + Vector3(0.62, 4.7, 0), p + Vector3(-0.62, 4.7, 0), Vector3.BACK)
	a.segiempat(p + Vector3(-0.7, 4.7, 0), p + Vector3(0.7, 4.7, 0), p + Vector3(0.35, 5.4, 0), p + Vector3(-0.4, 5.4, 0), Vector3.BACK)
	for k: int in 4:
		var b: Basis = Basis(Vector3.BACK, PI * 0.5 * float(k) + 0.42)
		a.balok(p + Vector3(0, 4.8, 0.1) + b * Vector3(0, 1.45, 0), Vector3(0.1, 2.9, 0.05), b)
		a.balok(p + Vector3(0, 4.8, 0.1) + b * Vector3(0.24, 1.7, 0), Vector3(0.4, 2.2, 0.03), b)


func _pohon(a: Adonan, p: Vector3, s: float) -> void:
	a.pakai(Adonan.Sel.POLOS, layar("080c1e"), 1.0)
	var titik: Array[Vector3] = [p, p + Vector3(-0.15 * s, 1.7, 0), p + Vector3(-0.5 * s, 3.0, 0.1), p + Vector3(-0.75 * s, 4.4, 0)]
	for k: int in 3:
		a.batang(titik[k], titik[k + 1], [[0.0, 0.2 - 0.05 * float(k)], [1.0, 0.15 - 0.05 * float(k)]], 5)
	for c: Array in [[1, Vector3(-1.5, 1.3, 0)], [1, Vector3(1.2, 1.7, 0.2)], [2, Vector3(-1.7, 0.9, 0.1)], [2, Vector3(0.9, 1.5, 0)], [3, Vector3(-0.9, 0.9, 0)], [3, Vector3(0.3, 1.2, 0)]]:
		var q: Vector3 = titik[int(c[0])]
		var d: Vector3 = Vector3((c[1] as Vector3).x * s, (c[1] as Vector3).y, (c[1] as Vector3).z)
		a.batang(q, q + d, [[0.0, 0.065], [1.0, 0.015]], 3)
		a.batang(q + d * 0.55, q + d * 0.55 + Vector3(d.x * 0.1, 0.7, 0), [[0.0, 0.035], [1.0, 0.01]], 3)


## Cahaya bulan: pendar di langit, sorot lewat jeruji, dan bekasnya di lantai.
func _cahaya_bulan(m: Vector3) -> void:
	_pendar(Transform3D(Basis.IDENTITY, m + Vector3(0, 0, -0.1)), 5.2, Color(0.5, 0.62, 0.9, 0.4))
	var a: Adonan = Adonan.new()
	var l: float = T.luar_dinding()
	var w: float = T.GERBANG_LUBANG * 0.5
	var biru: Color = Color(0.42, 0.58, 0.95, 0.3)
	var habis: Color = Color(biru.r, biru.g, biru.b, 0.0)
	# Bekas terang di lantai, terpotong bayangan jeruji.
	for k: int in 14:
		var x0: float = lerpf(-w + 0.1, w - 0.1, (float(k) + 0.16) / 14.0)
		var x1: float = lerpf(-w + 0.1, w - 0.1, (float(k) + 0.84) / 14.0)
		a.segiempat(Vector3(x0, 0.04, -l - 0.3), Vector3(x1, 0.04, -l - 0.3), Vector3(x1 * 1.12, 0.04, -11.8), Vector3(x0 * 1.12, 0.04, -11.8), Vector3.UP, biru, biru, Color(biru.r, biru.g, biru.b, 0.2), Color(biru.r, biru.g, biru.b, 0.2))
		a.segiempat(Vector3(x0 * 1.12, 0.04, -11.8), Vector3(x1 * 1.12, 0.04, -11.8), Vector3(x1 * 1.3, 0.04, -6.8), Vector3(x0 * 1.3, 0.04, -6.8), Vector3.UP, Color(biru.r, biru.g, biru.b, 0.2), Color(biru.r, biru.g, biru.b, 0.2), habis, habis)
	# Sorot yang miring dari atas gerbang ke lantai.
	var sorot: Color = Color(biru.r, biru.g, biru.b, 0.1)
	for x: float in [-1.7, -0.6, 0.5, 1.6]:
		a.segiempat(Vector3(x - 0.34, 4.5, -l - 0.4), Vector3(x + 0.34, 4.5, -l - 0.4), Vector3(x * 1.2 + 0.5, 0.05, -9.2), Vector3(x * 1.2 - 0.5, 0.05, -9.2), Vector3(0, 1, 1), sorot, sorot, habis, habis)
	_pasang(a, false, Transform3D.IDENTITY, _bahan_bulan)


# --- Penonton ----------------------------------------------------------------------------

## Kerangka ringkas untuk bangku: sendinya sama dengan kerangka pemain, bentuknya jauh
## lebih hemat, dan wajahnya digambar.
static var _simpan_ringkas: Dictionary = {}


static func _ringkas() -> Dictionary:
	if not _simpan_ringkas.is_empty():
		return _simpan_ringkas
	var isi: Dictionary = {}
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.TULANG, Color.WHITE, 3.2)
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3:
		if n.z < -0.55:
			return Vector3(clampf(0.5 - p.x / 0.17, 0.03, 0.97), clampf((0.115 - p.y) / 0.215, 0.03, 0.97), float(Adonan.Sel.MUKA))
		return Vector3((p.z if absf(n.x) > 0.5 else p.x) * 4.0, -p.y * 4.0, float(Adonan.Sel.TULANG))
	var c: Array[PackedVector3Array] = []
	for r: Array in [[-0.095, 0.036, 0.034, -0.05], [-0.045, 0.054, 0.062, -0.028], [0.03, 0.074, 0.096, 0.004], [0.09, 0.074, 0.094, 0.004], [0.135, 0.036, 0.046, 0.008]]:
		c.append(Adonan.cincin(Vector3(0, r[0], r[3]), Vector3.UP, r[1], r[2], 6, Vector3.FORWARD, PI / 6.0))
	a.sambung(c, [0.8, 0.9, 1.0, 1.0, 1.0])
	isi["kepala"] = a.jadi()
	a = _baru_tulang()
	a.batang(Vector3(0, -0.03, 0.05), Vector3(0, 0.55, 0.005), [[0.0, 0.032], [0.5, 0.03], [1.0, 0.022]], 4, [0.8, 0.9, 1.0])
	for i: int in 5:
		var y: float = 0.365 - 0.062 * float(i)
		var rx: float = [0.095, 0.125, 0.142, 0.14, 0.12][i]
		var lalu: Vector3 = Vector3.ZERO
		for k: int in 9:
			var s: float = lerpf(0.42, TAU - 0.42, float(k) / 8.0)
			var q: Vector3 = Vector3(sin(s) * rx, y - cos(s) * -0.022, -cos(s) * 0.098 - 0.005)
			if k > 0:
				var luar: Vector3 = Vector3(q.x + lalu.x, 0, q.z + lalu.z)
				var t: Vector3 = Vector3(0, 0.015, 0)
				a.segiempat(lalu - t, q - t, q + t, lalu + t, luar)
				a.segiempat(lalu - t, q - t, q + t, lalu + t, -luar, abu(0.45, 1), abu(0.45, 1), abu(0.45, 1), abu(0.45, 1))
			lalu = q
	a.batang(Vector3(0, 0.375, -0.098), Vector3(0, 0.14, -0.106), [[0.0, 0.026, 0.01], [0.6, 0.02, 0.01], [1.0, 0.008]], 4)
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0.015 * s, 0.378, -0.085), Vector3(0.195 * s, 0.39, 0.0), [[0.0, 0.014], [1.0, 0.017]], 3)
		a.pelat(PackedVector3Array([Vector3(0.06 * s, 0.37, 0.098), Vector3(0.17 * s, 0.38, 0.06), Vector3(0.09 * s, 0.21, 0.102)]), Vector3(0, 0, 0.012))
	isi["dada"] = a.jadi()
	a = _baru_tulang()
	for s: float in [-1.0, 1.0]:
		a.pelat(PackedVector3Array([Vector3(0.02 * s, 0.07, 0.06), Vector3(0.12 * s, 0.1, 0.03), Vector3(0.14 * s, 0.04, -0.05), Vector3(0.07 * s, -0.05, -0.02)]), Vector3(0.0, 0.0, 0.03))
	a.batang(Vector3(-0.08, -0.03, -0.03), Vector3(0.08, -0.03, -0.03), [[0.0, 0.026], [0.5, 0.018], [1.0, 0.026]], 4)
	isi["panggul"] = a.jadi()
	for u: Array in [["lengan", 0.29, 0.021], ["hasta", 0.25, 0.02], ["paha", 0.42, 0.026], ["betis", 0.41, 0.024]]:
		a = _baru_tulang()
		var r: float = u[2]
		a.batang(Vector3(0, 0.012, 0), Vector3(0, -float(u[1]) - 0.012, 0), [[0.0, r * 1.45], [0.14, r * 0.85], [0.86, r * 0.8], [1.0, r * 1.35]], 4, [1.0, 0.9, 0.9, 1.0])
		isi[String(u[0]) + "_ka"] = a.jadi()
		isi[String(u[0]) + "_ki"] = isi[String(u[0]) + "_ka"]
	a = _baru_tulang()
	a.sambung([Adonan.cincin(Vector3(0, 0, 0), Vector3.UP, 0.018, 0.013, 4), Adonan.cincin(Vector3(0, -0.075, 0), Vector3.UP, 0.036, 0.014, 4), Adonan.cincin(Vector3(0, -0.15, -0.025), Vector3.UP, 0.022, 0.008, 4)])
	isi["tangan_ka"] = a.jadi()
	isi["tangan_ki"] = isi["tangan_ka"]
	a = _baru_tulang()
	a.balok(Vector3(0, -0.045, -0.035), Vector3(0.07, 0.05, 0.2), Basis.IDENTITY, 0.75)
	isi["telapak_ka"] = a.jadi()
	isi["telapak_ki"] = isi["telapak_ka"]
	_simpan_ringkas = isi
	return isi


static func _baru_tulang() -> Adonan:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.TULANG, Color.WHITE, 3.2)
	return a


## Mengubah geseran tangan menurut dunia menjadi menurut dada yang sedang condong.
static func _ke_dada(condong: float, v: Vector3) -> Vector3:
	var m: float = deg_to_rad(condong)
	return Vector3(v.x, v.y * cos(m) + v.z * sin(m), -v.y * sin(m) + v.z * cos(m))


static func _duduk(condong: float, kepala: Vector3, ka: Vector3, ki: Vector3, miring: float = 0.0, putar: float = 0.0) -> Dictionary:
	return {"pinggul": Vector3(0, -0.485, 0.0), "badan": Vector3(condong, putar, miring), "kepala": kepala, "ka": _ke_dada(condong, ka), "ki": _ke_dada(condong, ki), "kaki_ka": Vector3(0.13, 0.075, 0.36), "kaki_ki": Vector3(-0.13, 0.075, 0.4)}


## Pose penonton. Yang duduk, pinggulnya setinggi bangku panjang.
static func _pose(nama: String) -> Array[Vector3]:
	match nama:
		"tegak":
			return Rangka.tulis(_duduk(4.0, Vector3(6, 0, 0), Vector3(0.0, -0.36, 0.28), Vector3(0.0, -0.36, 0.28)))
		"condong":
			return Rangka.tulis(_duduk(40.0, Vector3(-26, 0, 0), Vector3(-0.12, -0.32, 0.16), Vector3(0.12, -0.32, 0.18)))
		"dagu":
			return Rangka.tulis(_duduk(32.0, Vector3(-18, -8, -10), Vector3(-0.16, -0.02, 0.2), Vector3(0.06, -0.38, 0.12)))
		"bisik":
			return Rangka.tulis(_duduk(10.0, Vector3(0, 30, 16), Vector3(-0.1, 0.02, 0.24), Vector3(0.0, -0.36, 0.26), 15.0))
		"sandar":
			return Rangka.tulis(_duduk(-14.0, Vector3(16, 0, 8), Vector3(0.1, -0.42, 0.05), Vector3(-0.08, -0.4, 0.12), -5.0))
		"tunjuk":
			return Rangka.tulis(_duduk(16.0, Vector3(-8, 0, 0), Vector3(-0.02, 0.0, 0.53), Vector3(0.0, -0.36, 0.24)))
		"tepuk":
			return Rangka.tulis(_duduk(12.0, Vector3(-4, 0, -6), Vector3(-0.15, -0.08, 0.34), Vector3(0.15, -0.05, 0.34)))
		"kulai":
			return Rangka.tulis(_duduk(62.0, Vector3(34, 14, 8), Vector3(0.02, -0.5, 0.08), Vector3(-0.02, -0.5, 0.12), 6.0))
		"pagar":
			# Berdiri dan bertumpu di pegangan.
			return Rangka.tulis({"pinggul": Vector3(0, -0.08, -0.12), "badan": Vector3(50, 0, 0), "kepala": Vector3(-38, 0, 0), "ka": _ke_dada(50.0, Vector3(0.06, -0.47, 0.1)), "ki": _ke_dada(50.0, Vector3(-0.06, -0.47, 0.1)), "kaki_ka": Vector3(0.11, 0.075, -0.1), "kaki_ki": Vector3(-0.11, 0.075, 0.02)})
		"tongkat2":
			return Rangka.tulis({"badan": Vector3(6, 10, -4), "kepala": Vector3(-2, -10, 6), "ka": Vector3(0.05, 0.02, 0.4), "ki": Vector3(0.16, -0.16, 0.36), "kaki_ka": Vector3(0.14, 0.075, -0.1), "kaki_ki": Vector3(-0.12, 0.075, 0.12)})
	# "tongkat": satu tangan memegang tongkat bendera, satu lagi di pinggang.
	return Rangka.tulis({"badan": Vector3(3, -8, 3), "kepala": Vector3(4, 8, -5), "ka": Vector3(0.12, -0.02, 0.36), "ki": Vector3(-0.1, -0.32, 0.06), "kaki_ka": Vector3(0.12, 0.075, 0.06), "kaki_ki": Vector3(-0.13, 0.075, -0.05)})


## [sisi, tingkat, letak sepanjang sisi, pose, tambahan]. Semuanya menghadap ke meja.
const PENONTON: Array = [
	[1, 3, -2.6, "tongkat2", ""], [1, 3, 0.7, "tongkat", "bendera"], [1, 2, -2.9, "bisik", ""], [1, 2, -2.2, "condong", ""], [1, 2, -0.9, "dagu", "kafan"], [1, 1, -2.5, "tegak", "plakat"], [1, 1, -1.8, "tunjuk", ""], [1, 0, 1.3, "condong", "plakat"], [1, 0, 2.05, "dagu", ""],
	[2, 3, 2.4, "tongkat", ""], [2, 3, 3.3, "tongkat2", ""], [2, 2, 1.5, "tegak", "kafan"], [2, 2, 2.9, "bisik", ""], [2, 1, 2.1, "sandar", ""], [2, 1, 2.8, "condong", "plakat"], [2, 0, -2.3, "dagu", "plakat"],
	[3, 3, 0.5, "tongkat", "bendera"], [3, 2, -3.1, "tepuk", ""], [3, 2, -2.4, "condong", "plakat"], [3, 2, -0.9, "tegak", "kafan"], [3, 1, -2.8, "tunjuk", ""], [3, 1, -2.1, "dagu", ""], [3, 0, -2.6, "condong", "plakat"],
	[4, 3, -3.05, "tongkat2", "bendera"], [4, 3, 3.05, "tongkat", "bendera"], [4, 2, -3.6, "tegak", "plakat"], [4, 2, 3.7, "dagu", "kafan"], [4, 1, 3.3, "condong", ""],
	[5, 3, -0.5, "tongkat", "bendera"], [5, 2, -3.2, "bisik", ""], [5, 2, -2.5, "tegak", "plakat"], [5, 2, -0.7, "dagu", ""], [5, 1, -2.7, "tepuk", ""], [5, 1, -2.0, "condong", "kafan"], [5, 0, 2.4, "kulai", ""],
	[6, 3, -1.9, "tongkat", ""], [6, 3, 2.6, "tongkat2", ""], [6, 2, 0.5, "dagu", ""], [6, 2, 2.1, "tegak", "kafan"], [6, 2, 2.8, "bisik", ""], [6, 1, 1.6, "condong", ""], [6, 1, 2.3, "sandar", "plakat"], [6, 0, -1.6, "condong", "utama"], [6, 0, -0.75, "pagar", "topi"], [6, 0, 1.9, "tegak", "plakat"],
	[7, 3, -0.6, "tongkat", "bendera"], [7, 2, -3.0, "condong", ""], [7, 2, -2.3, "kulai", "kafan"], [7, 2, -0.6, "tegak", ""], [7, 1, -2.4, "tunjuk", ""], [7, 1, -1.7, "dagu", "plakat"], [7, 0, 2.3, "bisik", "plakat"],
]


## Yang tidak diberi tambahan sendiri memakai barang yang ditinggalkan penonton hidup.
const PAKAIAN: Array[String] = ["jas topi", "jas", "topi", "kafan", "jas", "", "jas topi"]


## Yang duduk di sini semuanya pernah berbaring di meja itu.
func _penonton() -> void:
	var biasa: Rangka = Rangka.new()
	add_child(biasa)
	biasa.siapkan(_ringkas(), Tulang.UKURAN)
	# Yang di barisan depan dilihat dari dekat, jadi tengkoraknya yang sungguhan.
	var isi: Dictionary = _ringkas().duplicate()
	isi["kepala"] = Tengkorak.kepala()
	isi["rahang"] = Tengkorak.rahang(Tulang.SENDI_RAHANG)
	var dekat: Rangka = Rangka.new()
	add_child(dekat)
	dekat.siapkan(isi, Tulang.UKURAN)
	for i: int in T.SISI:
		var a: Adonan = Adonan.new()
		var nomor: int = 0
		for p: Array in PENONTON:
			nomor += 1
			if int(p[0]) != i:
				continue
			var t: int = int(p[1])
			var h: float = acak(float(nomor) * 1.7)
			var r: Rangka = dekat if t == 0 else biasa
			var pose: Array[Vector3] = _pose(p[3])
			pose[Rangka.KEPALA_R] += Vector3((h - 0.5) * 10.0, 0, (acak(float(nomor) * 3.1) - 0.5) * 16.0)
			pose[Rangka.LAIN] = Vector3(0, 0.05 + 0.3 * acak(float(nomor) * 5.3), 0)
			r.pasang(pose)
			for n: String in ["kepala", "rahang"]:
				if r.bagian.has(n):
					(r.bagian[n] as Node3D).scale = Vector3.ONE * (1.1 if t == 0 else 1.28)
			var jarak: float = T.APOTEMA + T.DALAM * float(t + 1) - (0.25 if t < 3 else 0.72)
			if p[3] == "pagar":
				jarak = T.APOTEMA + 0.62
			var di: Vector3 = sisi(i) * Vector3(float(p[2]) + (0.0 if t == 0 else 0.26 * (acak(float(nomor) * 7.7) - 0.5)), T.NAIK * float(t + 1), -jarak)
			if t == 3:
				di.y += 0.16
			var tr: Transform3D = Transform3D(Basis(Vector3.UP, atan2(di.x, di.z)).scaled(Vector3.ONE * (0.97 + h * 0.1)), di)
			# Makin ke atas makin tenggelam dalam gelap, jadi matanya dituntun ke barisan depan.
			var k: float = 0.92 + h * 0.14 - 0.14 * float(t)
			a.tempel(r.bekukan(Color(k, k * 0.96, k * 0.86, 0.13 - 0.025 * float(t))), tr)
			for apa: String in (String(p[4]) if p[4] != "" else String(PAKAIAN[nomor % PAKAIAN.size()])).split(" ", false):
				_hias_penonton(a, r, tr, apa, nomor)
		if a.banyak() > 0:
			# Tidak ikut cahaya tepi milik petarung, supaya tidak jadi bintik putih di kejauhan.
			_pasang(a, false)
	biasa.free()
	dekat.free()
	_kuda()


func _hias_penonton(a: Adonan, r: Rangka, t: Transform3D, apa: String, nomor: int) -> void:
	var dada: Transform3D = t * (r.bagian["dada"] as Node3D).transform
	var kepala: Transform3D = t * (r.bagian["kepala"] as Node3D).transform
	match apa:
		"plakat", "utama":
			# Papan nama terpidana yang masih tergantung di leher.
			a.pakai(Adonan.Sel.LABEL, Color(0.72, 0.68, 0.58, 0.05), 1.0)
			var g: Transform3D = dada * Transform3D(Basis.IDENTITY, Vector3(0, 0.24, -0.125))
			a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3:
				var q: Vector3 = g.affine_inverse() * v
				return Vector3(clampf(0.5 - q.x / 0.3, 0.01, 0.99), clampf(0.5 - q.y / 0.2, 0.01, 0.99), float(Adonan.Sel.LABEL))
			a.segiempat(g * Vector3(-0.15, -0.1, 0), g * Vector3(0.15, -0.1, 0), g * Vector3(0.15, 0.1, 0), g * Vector3(-0.15, 0.1, 0), -g.basis.z)
			a.uv_khusus = Callable()
			_tali(a, [g * Vector3(-0.12, 0.09, 0), dada * Vector3(-0.07, 0.43, -0.03)], 0.007)
			_tali(a, [g * Vector3(0.12, 0.09, 0), dada * Vector3(0.07, 0.43, -0.03)], 0.007)
		"kafan":
			# Kain kafan yang tersampir di bahu.
			a.pakai(Adonan.Sel.KAIN, Color(0.5, 0.49, 0.47, 0.03), 1.6)
			var y: Vector3 = dada.basis.y.normalized()
			var z: Vector3 = -dada.basis.z.normalized()
			a.sambung([Adonan.cincin(dada * Vector3(0, 0.44, 0.0), y, 0.1, 0.085, 7, z), Adonan.cincin(dada * Vector3(0, 0.37, 0.0), y, 0.245, 0.135, 7, z), Adonan.cincin(dada * Vector3(0.01, 0.12, 0.01), y, 0.27, 0.18, 7, z), Adonan.cincin(dada * Vector3(0.0, -0.08, 0.02), y, 0.25, 0.21, 7, z)], [0.7, 1.0, 0.8, 0.5], false)
		"jas":
			# Jas orang hidup yang kebesaran di bahu tulang, terbuka di depan.
			var j: Color = [Color(0.2, 0.1, 0.09, 0.03), Color(0.12, 0.14, 0.2, 0.03), Color(0.24, 0.17, 0.09, 0.03), Color(0.11, 0.15, 0.12, 0.03)][nomor % 4]
			var atas: Vector3 = dada.basis.y.normalized()
			var muka: Vector3 = -dada.basis.z.normalized()
			a.pakai(Adonan.Sel.KAIN, j, 1.6)
			var lapis: Array = [[0.42, 0.13, 0.1], [0.37, 0.25, 0.14], [0.12, 0.235, 0.17], [-0.1, 0.25, 0.2]]
			for n: int in 3:
				for m: int in 8:
					# Dari sisi depan kiri memutar lewat punggung ke depan kanan.
					var s0: float = lerpf(0.42, TAU - 0.42, float(m) / 8.0)
					var s1: float = lerpf(0.42, TAU - 0.42, float(m + 1) / 8.0)
					var q: Array[Vector3] = []
					for u: Array in [[n, s0], [n, s1], [n + 1, s1], [n + 1, s0]]:
						var l: Array = lapis[u[0]]
						q.append(dada * Vector3(sin(float(u[1])) * float(l[1]), l[0], -cos(float(u[1])) * float(l[2])))
					var luar: Vector3 = (q[0] + q[2]) * 0.5 - dada * Vector3(0, 0.2, 0)
					var g: float = 1.0 if m % 2 else 0.72
					a.segiempat(q[0], q[1], q[2], q[3], luar, gelap(j, g * 1.2), gelap(j, g * 1.2), gelap(j, g * 0.8), gelap(j, g * 0.8))
			for s: float in [-1.0, 1.0]:
				a.pakai(Adonan.Sel.POLOS, gelap(j, 1.7), 1.0)
				a.segiempat(dada * Vector3(0.05 * s, 0.42, -0.1), dada * Vector3(0.16 * s, 0.37, -0.135), dada * Vector3(0.115 * s, 0.14, -0.175), dada * Vector3(0.09 * s, 0.14, -0.175), muka + atas * 0.2)
		"topi":
			_topi(a, kepala * Transform3D(Basis(Vector3.RIGHT, 0.12) * Basis(Vector3.BACK, 0.14), Vector3(0, 0.085, 0.0)))
		"bendera":
			_bendera(a, r, t, nomor)
	if apa == "utama":
		# Tongkat penonton hidup yang ia ambil dari bangku.
		var tangan: Vector3 = t * (r.bagian["tangan_ka"] as Node3D).transform * Vector3(0, -0.07, 0)
		a.pakai(Adonan.Sel.POLOS, Color(0.1, 0.05, 0.03, 0), 1.0)
		a.batang(Vector3(tangan.x, T.NAIK + 0.01, tangan.z), tangan + Vector3(0, 0.1, 0), [[0.0, 0.014], [1.0, 0.017]], 4)
		a.pakai(Adonan.Sel.POLOS, EMAS, 1.0)
		a.batang(tangan + Vector3(0, 0.08, 0), tangan + Vector3(0, 0.16, 0), [[0.0, 0.022], [0.5, 0.036], [1.0, 0.014]], 5)


## Papan persegi di ujung tongkat panjang yang condong ke arah meja, seperti di Leiden.
func _bendera(a: Adonan, r: Rangka, t: Transform3D, nomor: int) -> void:
	a.pakai(Adonan.Sel.PANEL, TUA, 1.5)
	a.balok(t * Vector3(0, -0.08, 0), Vector3(0.75, 0.16, 0.7), t.basis.orthonormalized())
	var pegang: Vector3 = (r.bagian["tangan_ka"] as Node3D).transform * Vector3(0, -0.06, -0.01)
	var condong: Vector3 = Vector3(0.05 * (1.0 if nomor % 2 else -1.0), 1.0, -0.2).normalized()
	var bawah: Vector3 = pegang - condong * (pegang.y - 0.04) / condong.y
	var atas: Vector3 = pegang + condong * 1.95
	a.pakai(Adonan.Sel.POLOS, Color(0.42, 0.27, 0.16, 0.02), 1.0)
	a.batang(t * bawah, t * atas, [[0.0, 0.024], [1.0, 0.019]], 5)
	a.batang(t * (atas - condong * 0.1 + Vector3(-0.42, 0.0, -0.03)), t * (atas - condong * 0.1 + Vector3(0.42, 0.0, -0.03)), [[0.0, 0.026], [0.08, 0.017], [0.92, 0.017], [1.0, 0.026]], 5)
	a.pakai(Adonan.Sel.POLOS, EMAS, 1.0)
	a.batang(t * atas, t * (atas + condong * 0.17), [[0.0, 0.02], [0.35, 0.05], [1.0, 0.004]], 5)
	# Kain berlipat dengan ekor robek. Tiap kain robeknya lain.
	var dasar: Color = Color(0.3, 0.035, 0.045, 0.05) if nomor % 2 else Color(0.44, 0.39, 0.3, 0.05)
	var cat: Color = Color(0.5, 0.45, 0.35, 0.07) if nomor % 2 else Color(0.05, 0.03, 0.03, 0.0)
	var o: Vector3 = atas - condong * 0.12 + Vector3(0, 0, -0.045)
	a.pakai(Adonan.Sel.POLOS, dasar, 1.0)
	var lipat: Array[float] = [0.0, -0.05, 0.01, -0.045, 0.0]
	for k: int in 4:
		var x0: float = -0.36 + 0.18 * float(k)
		var x1: float = x0 + 0.18
		var j0: float = 0.86 + (0.24 if k == 0 or k == 4 else 0.12 * acak(float(nomor * 5 + k)))
		var j1: float = 0.86 + (0.24 if k == 3 else 0.12 * acak(float(nomor * 5 + k + 1)))
		if k == 1:
			j1 -= 0.2
		if k == 2:
			j0 -= 0.2
		for m: float in [-1.0, 1.0]:
			a.segiempat(t * (o + Vector3(x0, 0, 0.0)), t * (o + Vector3(x1, 0, 0.0)), t * (o + Vector3(x1, -j1, lipat[k + 1])), t * (o + Vector3(x0, -j0, lipat[k])), t.basis.z * m, gelap(dasar, 1.0 if k % 2 else 0.78), gelap(dasar, 0.78 if k % 2 else 1.0), gelap(dasar, 0.4), gelap(dasar, 0.5))
	# Tengkorak di atas dua tulang bersilang, dicat tangan. Terlihat dari arah meja.
	a.pakai(Adonan.Sel.POLOS, cat, 1.0)
	var titik: Callable = func(x: float, y: float) -> Vector3: return t * (o + Vector3(x, y, -0.062))
	var kepala: Array = [[-0.05, -0.47], [0.05, -0.47], [0.06, -0.38], [0.115, -0.33], [0.12, -0.23], [0.06, -0.16], [-0.06, -0.16], [-0.12, -0.23], [-0.115, -0.33], [-0.06, -0.38]]
	for k: int in range(1, kepala.size() - 1):
		a.segitiga(titik.call(kepala[0][0], kepala[0][1]), titik.call(kepala[k][0], kepala[k][1]), titik.call(kepala[k + 1][0], kepala[k + 1][1]), -t.basis.z)
	for s: float in [-1.0, 1.0]:
		a.segiempat(titik.call(-0.17 * s, -0.7), titik.call(-0.15 * s, -0.735), titik.call(0.17 * s, -0.53), titik.call(0.15 * s, -0.495), -t.basis.z)
	a.pakai(Adonan.Sel.POLOS, gelap(dasar, 0.6), 1.0)
	var lubang: Callable = func(x: float, y: float) -> Vector3: return t * (o + Vector3(x, y, -0.066))
	for s: float in [-1.0, 1.0]:
		a.segiempat(lubang.call(0.025 * s, -0.33), lubang.call(0.085 * s, -0.32), lubang.call(0.085 * s, -0.255), lubang.call(0.03 * s, -0.265), -t.basis.z)
	a.segitiga(lubang.call(-0.02, -0.385), lubang.call(0.02, -0.385), lubang.call(0.0, -0.34), -t.basis.z)


## Rangka kuda di bangku teratas, ditopang satu tiang seperti di etsa Leiden. Pelananya
## masih terpasang dan kosong.
func _kuda() -> void:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.TULANG, Color(0.6, 0.6, 0.6, 0.06), 2.4)
	# Punggung dari ekor ke pangkal leher, lalu leher ke kepala.
	var punggung: Array[Vector3] = [Vector3(-0.78, 1.34, 0), Vector3(-0.5, 1.46, 0), Vector3(-0.1, 1.4, 0), Vector3(0.3, 1.42, 0), Vector3(0.62, 1.5, 0), Vector3(0.86, 1.78, 0), Vector3(1.05, 2.02, 0)]
	for k: int in punggung.size() - 1:
		a.batang(punggung[k], punggung[k + 1], [[0.0, 0.05], [1.0, 0.05]], 4)
		for j: int in 2:
			var p: Vector3 = punggung[k].lerp(punggung[k + 1], 0.25 + 0.5 * float(j))
			a.balok(p + Vector3(0, 0.07, 0), Vector3(0.03, 0.12, 0.025))
	for k: int in 9:
		var x: float = -0.32 + 0.105 * float(k)
		var r: float = 0.2 + 0.05 * sin(float(k) / 8.0 * PI)
		for s: float in [-1.0, 1.0]:
			var lalu: Vector3 = Vector3(x, 1.39, 0.03 * s)
			for j: int in 3:
				var u: float = float(j + 1) / 3.0 * PI * 0.86
				var q: Vector3 = Vector3(x + 0.04 * u, 1.39 - (1.0 - cos(u)) * 0.27, (0.03 + sin(u) * r) * s)
				a.batang(lalu, q, [[0.0, 0.016], [1.0, 0.014]], 3)
				lalu = q
	# Kepala panjang dengan rahangnya.
	var kp: Vector3 = Vector3(1.05, 2.05, 0)
	a.batang(kp, kp + Vector3(0.46, -0.36, 0), [[0.0, 0.07, 0.09], [0.25, 0.1, 0.09], [0.6, 0.06, 0.055], [1.0, 0.045, 0.045]], 6, [0.9, 1.0, 1.0, 0.9])
	a.batang(kp + Vector3(0.02, -0.14, 0), kp + Vector3(0.4, -0.42, 0), [[0.0, 0.06, 0.03], [1.0, 0.03, 0.03]], 4, [0.7, 0.9])
	a.pakai(Adonan.Sel.POLOS, Color(0.02, 0.018, 0.02, 0), 1.0)
	for s: float in [-1.0, 1.0]:
		a.balok(kp + Vector3(0.12, -0.05, 0.085 * s), Vector3(0.07, 0.06, 0.03))
	a.pakai(Adonan.Sel.TULANG, Color(0.6, 0.6, 0.6, 0.06), 2.4)
	# Kaki: satu depan terangkat.
	for s: float in [-1.0, 1.0]:
		var z: float = 0.15 * s
		var depan: Array[Vector3] = [Vector3(0.58, 1.4, z), Vector3(0.72, 1.02, z), Vector3(0.6, 0.62, z), Vector3(0.62, 0.12, z)]
		if s > 0.0:
			depan = [Vector3(0.58, 1.4, z), Vector3(0.86, 1.08, z), Vector3(1.02, 0.74, z), Vector3(0.72, 0.46, z)]
		for kaki: Array[Vector3] in [depan, [Vector3(-0.62, 1.36, z), Vector3(-0.42, 0.96, z), Vector3(-0.74, 0.6, z), Vector3(-0.66, 0.12, z)] as Array[Vector3]]:
			for k: int in 3:
				a.tulang(kaki[k], kaki[k + 1], 0.042 - 0.007 * float(k), 1.6, 4)
			a.batang(kaki[3] + Vector3(0, 0.02, 0), kaki[3] + Vector3(0.05, -0.12, 0), [[0.0, 0.04], [1.0, 0.065]], 5, [0.6, 0.4])
	var ekor: Vector3 = Vector3(-0.78, 1.34, 0)
	a.batang(ekor, ekor + Vector3(-0.22, -0.34, 0), [[0.0, 0.035], [1.0, 0.012]], 4)
	# Tiang penopang dan alasnya.
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	a.batang(Vector3(0.05, 0.1, 0), Vector3(0.05, 1.36, 0), [[0.0, 0.03], [1.0, 0.025]], 5)
	a.pakai(Adonan.Sel.PANEL, Color(0.8, 0.75, 0.72, 0), 0.9)
	a.balok(Vector3(0.05, 0.05, 0), Vector3(2.1, 0.12, 0.72))
	# Pelana, tali kekang yang putus, dan papan nama.
	a.pakai(Adonan.Sel.POLOS, Color(0.17, 0.07, 0.04, 0.03), 1.0)
	a.sambung([PackedVector3Array([Vector3(-0.22, 1.5, -0.17), Vector3(-0.22, 1.56, 0), Vector3(-0.22, 1.5, 0.17), Vector3(-0.18, 1.14, 0.3), Vector3(-0.18, 1.14, -0.3)]), PackedVector3Array([Vector3(0.02, 1.46, -0.18), Vector3(0.02, 1.49, 0), Vector3(0.02, 1.46, 0.18), Vector3(0.04, 1.1, 0.31), Vector3(0.04, 1.1, -0.31)]), PackedVector3Array([Vector3(0.24, 1.54, -0.15), Vector3(0.24, 1.62, 0), Vector3(0.24, 1.54, 0.15), Vector3(0.2, 1.16, 0.29), Vector3(0.2, 1.16, -0.29)])], [1.2, 0.8, 1.2])
	_tali(a, [kp + Vector3(0.3, -0.22, 0.07), Vector3(1.02, 1.5, 0.12), Vector3(0.98, 1.15, 0.13)], 0.012)
	for s: float in [-1.0, 1.0]:
		_tali(a, [Vector3(0.06, 1.14, 0.3 * s), Vector3(0.08, 0.84, 0.31 * s)], 0.012)
		a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
		a.balok(Vector3(0.08, 0.78, 0.31 * s), Vector3(0.14, 0.03, 0.09))
	_pasang(a, false, sisi(3) * Transform3D(Basis(Vector3.UP, 0.12), Vector3(-0.35, T.NAIK * 4.0, -(T.luar_dinding() - 0.85))))


# --- Cahaya -------------------------------------------------------------------------------

func _cahaya() -> void:
	var we: WorldEnvironment = WorldEnvironment.new()
	var e: Environment = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("0c0b10")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("5c6690")
	e.ambient_light_energy = 0.95
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_light_color = Color("151d2a")
	e.fog_depth_begin = 10.0
	e.fog_depth_end = 44.0
	e.fog_density = 0.72
	we.environment = e
	_suasana = e
	add_child(we)
	var utama: DirectionalLight3D = DirectionalLight3D.new()
	utama.rotation_degrees = Vector3(-68, 38, 0)
	utama.light_color = Color("ffe2b4")
	utama.light_energy = 1.1
	utama.shadow_enabled = true
	utama.shadow_bias = 0.04
	utama.shadow_normal_bias = 0.8
	utama.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	utama.directional_shadow_max_distance = 26.0
	add_child(utama)
	# Cahaya tepi dingin yang hanya mengenai tokoh, supaya lepas dari warna kayu.
	for l: Array in [[Vector3(-24, 205, 0), Color("8fd8d0"), 0.75], [Vector3(-18, 20, 0), Color("cfd4ff"), 0.4]]:
		var tepi: DirectionalLight3D = DirectionalLight3D.new()
		tepi.rotation_degrees = l[0]
		tepi.light_color = l[1]
		tepi.light_energy = l[2]
		tepi.light_cull_mask = 2
		add_child(tepi)
	# [letak, warna, terang, jangkauan, berkedip]
	for l: Array in [
		[Vector3(0, 4.4, 0), Color("ffb765"), 4.6, 10.0, true],
		[Vector3(0, 1.1, 14.6), Color("ff8a38"), 2.6, 7.5, true],
		[Vector3(0, 3.2, 12.2), Color("e0a045"), 1.3, 8.0, true],
		[Vector3(-9.5, 7.0, -8.5), Color("4fb0a8"), 2.2, 13.0, false],
		[Vector3(10.5, 7.0, -5.5), Color("4fb0a8"), 2.0, 13.0, false],
		[Vector3(0, 2.6, -9.6), Color("ffa850"), 1.9, 7.5, true],
		[Vector3(-3.6, 2.5, -5.4), Color("ffb765"), 1.3, 5.5, true],
		[Vector3(-11.4, 6.6, 5.0), Color("ff9d4a"), 1.7, 9.5, true],
		[Vector3(11.4, 6.6, 5.0), Color("ff9d4a"), 1.7, 9.5, true],
		[Vector3(0, 7.6, 0), Color("e0a060"), 2.6, 15.0, true]]:
		var o: OmniLight3D = _lampu(l[0], l[1], l[2], l[3])
		if bool(l[4]):
			_kedip.append([o, l[2], (l[0] as Vector3).x * 1.7 + (l[0] as Vector3).z])
	_bulan = _lampu(Vector3(0, 3.4, -13.2), Color("9dbcff"), 3.4, 10.0)


func _lampu(di: Vector3, warna: Color, terang: float, jauh: float) -> OmniLight3D:
	var o: OmniLight3D = OmniLight3D.new()
	o.position = di
	o.light_color = warna
	o.light_energy = terang
	o.omni_range = jauh
	o.omni_attenuation = 1.2
	add_child(o)
	return o
