extends RefCounted
## Kepala Ahli Bedah: menara berjubah hitam, kepala porselen di atas ruff raksasa, mahkota
## lilin menyala, dan dua pasang lengan pasien yang dicangkokkan ke rusuknya.
##
## Semua warna beralpha 0 karena NYALA 1.0. Alpha hanya dipakai nyala lilin dan lilinnya.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 1.28, "paha_x": 0.115, "paha_y": -0.04, "paha": 0.6, "betis": 0.58, "mata_kaki": 0.085,
	"pinggang": 0.1, "bahu_x": 0.235, "bahu_y": 0.43, "leher": Vector3(0.0, 0.815, -0.065), "lengan": 0.41, "hasta": 0.39, "genggam": 0.098,
	# Sisi lebar gergajinya lebih banyak menghadap ke depan daripada mengikuti dada.
	"bilah_depan": 0.75,
	# Saat menghantam ke depan, sisi lebarnya menghadap ke samping seperti orang membelah kayu.
	"bilah_samping": 1.3,
}
const TINGGI: float = 2.75
const NYALA: float = 1.0
const PANJANG_SENJATA: float = 1.3
const PAPAN: Array = [["jalan", 0.25, 180.0], ["jalan", 0.7, 125.0], ["tebas_1", 1.0, 185.0], ["tebas_1", 1.3, 196.0], ["jarum", 1.26, 205.0], ["hantam", 1.0, 188.0], ["hantam", 1.35, 122.0], ["marah", 1.0, 180.0]]
## Kepala, dagu, dan mahkotanya dibesarkan supaya wajahnya tidak tenggelam di atas ruff.
const BESAR: float = 1.32

## Bagian di dalam sel tekstur: [nomor sel, kiri, atas, lebar, tinggi].
const DAERAH: Dictionary = {
	"topeng": [28, 0.0, 0.0, 1.0, 1.0], "jubah": [29, 0.0, 0.0, 1.0, 1.0], "merah": [30, 0.0, 0.0, 0.5, 1.0], "klep": [30, 0.5, 0.0, 0.5, 0.5], "sarung": [30, 0.5, 0.5, 0.5, 0.5],
	"doblet": [31, 0.0, 0.0, 0.5, 1.0], "baja": [31, 0.5, 0.0, 0.25, 1.0], "besi": [31, 0.75, 0.0, 0.25, 0.375], "sabuk": [31, 0.75, 0.375, 0.25, 0.25], "lilin": [31, 0.75, 0.625, 0.25, 0.375],
	"ruff": [32, 0.0, 0.0, 1.0, 0.75], "bibir": [32, 0.0, 0.75, 1.0, 0.25], "kulit": [33, 0.0, 0.0, 1.0, 1.0],
}
const KULIT: int = 33

const PUTIH: Color = Color(1, 1, 1, 0)
const NYALA_BAWAH: Color = Color(1.0, 0.42, 0.1, 1.0)
const NYALA_TENGAH: Color = Color(1.0, 0.86, 0.46, 1.0)
const NYALA_UJUNG: Color = Color(1.0, 0.55, 0.14, 1.0)

## Baris topeng: [y, setengah lebar, tonjolan di tengah, sisi hidung, mata, pipi, tepi].
const WAJAH: Array = [
	[0.205, 0.070, 0.085, 0.084, 0.078, 0.062, 0.030], [0.160, 0.097, 0.113, 0.112, 0.106, 0.086, 0.035], [0.112, 0.107, 0.123, 0.122, 0.119, 0.100, 0.036],
	[0.088, 0.109, 0.125, 0.128, 0.130, 0.107, 0.035], [0.072, 0.108, 0.117, 0.112, 0.106, 0.099, 0.033], [0.058, 0.108, 0.117, 0.106, 0.090, 0.094, 0.032],
	[0.043, 0.109, 0.123, 0.108, 0.101, 0.099, 0.032], [0.020, 0.110, 0.134, 0.113, 0.113, 0.106, 0.030], [-0.008, 0.104, 0.149, 0.123, 0.112, 0.099, 0.026],
	[-0.023, 0.100, 0.127, 0.121, 0.109, 0.090, 0.022], [-0.042, 0.095, 0.127, 0.125, 0.106, 0.080, 0.018], [-0.057, 0.090, 0.121, 0.118, 0.102, 0.074, 0.014],
	[-0.072, 0.084, 0.126, 0.123, 0.099, 0.069, 0.012], [-0.088, 0.077, 0.117, 0.114, 0.094, 0.063, 0.010], [-0.110, 0.063, 0.125, 0.122, 0.096, 0.058, 0.010], [-0.129, 0.045, 0.108, 0.104, 0.082, 0.050, 0.008]]
const WAJAH_X: Array = [0.0, 0.17, 0.42, 0.73, 1.0]
## Kolom tempat topeng terbelah pada tiap baris. 4 tepat di tengah, makin besar makin kanan.
const BELAH: Array = [2, 2, 3, 3, 4, 4, 4, 4, 5, 5, 6, 6]

## Bentuk jubah: [y dari pinggul, jari-jari samping, depan, belakang, dalam lipatan].
const JUBAH: Array = [
	[0.08, 0.150, 0.115, 0.115, 0.0], [-0.06, 0.190, 0.155, 0.155, 0.008], [-0.32, 0.235, 0.200, 0.225, 0.022],
	[-0.66, 0.288, 0.255, 0.310, 0.038], [-0.98, 0.340, 0.305, 0.400, 0.052], [-1.235, 0.392, 0.350, 0.500, 0.064]]
## Badan atas: [y dari pinggang, jari-jari samping, depan, belakang].
const BADAN: Array = [
	[-0.07, 0.142, 0.108, 0.108], [0.03, 0.138, 0.108, 0.106], [0.15, 0.162, 0.124, 0.122], [0.27, 0.196, 0.138, 0.142],
	[0.37, 0.222, 0.132, 0.146], [0.44, 0.214, 0.112, 0.128], [0.49, 0.135, 0.085, 0.100], [0.54, 0.078, 0.070, 0.074]]


static func buat() -> Dictionary:
	var isi: Dictionary = {
		"panggul": _panggul(), "dada": _dada(), "kepala": _besarkan(_kepala()), "rahang": _besarkan(_rahang()),
		"lengan_ka": _lengan(1.0), "lengan_ki": _lengan(-1.0), "hasta_ka": _hasta(1.0), "hasta_ki": _hasta(-1.0),
		"tangan_ka": _tangan_ka(), "tangan_ki": _tangan_ki(),
		"paha_ka": _paha(1.0), "paha_ki": _paha(-1.0), "betis_ka": _betis(1.0), "betis_ki": _betis(-1.0), "telapak_ka": Rangka.besarkan(_telapak(1.0), Vector3(1.2, 1.1, 1.2), Vector3(0, -0.085, 0)), "telapak_ki": Rangka.besarkan(_telapak(-1.0), Vector3(1.2, 1.1, 1.2), Vector3(0, -0.085, 0)),
		"pedang": _gergaji(),
		"mahkota": _besarkan(_mahkota()), "jubah_blk": _jubah_belakang(), "jubah_ka": _jubah_depan(1.0), "jubah_ki": _jubah_depan(-1.0), "kunci": _kunci(),
		"lengan_kain_ka": _lengan_kain(1.0), "lengan_kain_ki": _lengan_kain(-1.0),
	}
	for nama: String in CANGKOK:
		isi[nama] = _cangkok(nama)
	return isi


static func _besarkan(m: ArrayMesh) -> ArrayMesh:
	return Rangka.besarkan(m, Vector3.ONE * BESAR, Vector3.ZERO, 0.24)


static func gantung() -> Dictionary:
	var isi: Dictionary = {
		"mahkota": {"pada": "kepala", "di": Vector3(0, 0.185, -0.005) * BESAR, "ikut": 1.0, "ayun": 0.0, "lampu": [Vector3(0, 0.3, -0.34), Color("ffb45e"), 1.0, 2.6]},
		"jubah_blk": {"pada": "panggul", "di": Vector3(0, 0.05, 0), "ikut": 0.3, "ayun": 0.8},
		"jubah_ka": {"pada": "paha_ka", "di": Vector3.ZERO, "ikut": 0.62, "ayun": 0.35},
		"jubah_ki": {"pada": "paha_ki", "di": Vector3.ZERO, "ikut": 0.62, "ayun": 0.35},
		"kunci": {"pada": "panggul", "di": Vector3(-0.15, 0.06, -0.125), "ikut": 0.15, "ayun": 1.3},
		"lengan_kain_ka": {"pada": "hasta_ka", "di": Vector3(0, 0.0, 0), "ikut": 0.0, "ayun": 1.0},
		"lengan_kain_ki": {"pada": "hasta_ki", "di": Vector3(0, 0.0, 0), "ikut": 0.0, "ayun": 1.0},
	}
	for nama: String in CANGKOK:
		isi[nama] = {"pada": "dada", "di": CANGKOK[nama][0], "ikut": 0.8, "ayun": 0.3, "reaksi": REAKSI[nama]}
	return isi


# --- Alat bantu -----------------------------------------------------------------------

static func _c(kode: String, terang: float = 1.0) -> Color:
	var w: Color = Color(kode)
	return Color(w.r * terang, w.g * terang, w.b * terang, 0.0)


static func _abu(terang: float) -> Color:
	return Color(terang, terang, terang, 0.0)


static func _acak(i: int, j: int = 0) -> float:
	return fposmod(sin(float(i) * 12.9898 + float(j) * 78.233) * 43758.5453, 1.0)


## Letak di lembar tekstur dari letak 0..1 di dalam satu bagian. z = nomor sel.
static func _di(daerah: String, u: float, v: float) -> Vector3:
	var d: Array = DAERAH[daerah]
	return Vector3(float(d[1]) + clampf(u, 0.01, 0.99) * float(d[3]), float(d[2]) + clampf(v, 0.01, 0.99) * float(d[4]), float(d[0]))


## Membungkus anggota badan: u dari sisi depan ke belakang, sama di kiri dan kanan supaya
## tidak ada sambungan, v dari y0 ke y1. letak: kerangka anggota badan itu.
static func _bungkus(daerah: String, y0: float, y1: float, letak: Transform3D = Transform3D.IDENTITY) -> Callable:
	var balik: Transform3D = letak.affine_inverse()
	return func(p: Vector3, _n: Vector3) -> Vector3:
		var q: Vector3 = balik * p
		return _di(daerah, absf(atan2(q.x, -q.z)) / PI, inverse_lerp(y0, y1, q.y))


## Menempel rata dari depan.
static func _rata(daerah: String, pusat: Vector3, lebar: float, tinggi: float) -> Callable:
	return func(p: Vector3, _n: Vector3) -> Vector3:
		return _di(daerah, (p.x - pusat.x) / lebar + 0.5, 0.5 - (p.y - pusat.y) / tinggi)


static func _tiga(a: Adonan, p: Array, u: Array, w: Array, luar: Vector3) -> void:
	var n: Vector3 = ((p[1] as Vector3) - p[0]).cross((p[2] as Vector3) - p[0])
	if n.length_squared() < 1e-14:
		return
	n = n.normalized()
	var urut: Array = [0, 2, 1]
	if n.dot(luar) < 0.0:
		n = -n
		urut = [0, 1, 2]
	for i: int in urut:
		var t: Vector3 = u[i]
		a._v.append(p[i])
		a._n.append(n)
		a._c.append(w[i])
		a._uv.append(Vector2(t.x, t.y))
		a._s.append(Vector2(t.z, 0.0))


static func _empat(a: Adonan, p: Array, u: Array, w: Array, luar: Vector3) -> void:
	_tiga(a, [p[0], p[1], p[2]], [u[0], u[1], u[2]], [w[0], w[1], w[2]], luar)
	_tiga(a, [p[0], p[2], p[3]], [u[0], u[2], u[3]], [w[0], w[2], w[3]], luar)


## Kain lembaran dari baris titik. uv(i, k) -> _di(...), warna(i, k) -> Color.
## Sisi luar menjauhi sumbu tegak, atau mendekatinya bila dalam.
static func _jala(a: Adonan, baris: Array, uv: Callable, warna: Callable, dalam: bool = false, pusat: Vector3 = Vector3.ZERO) -> void:
	for i: int in baris.size() - 1:
		for k: int in (baris[i] as PackedVector3Array).size() - 1:
			var p: Array = [baris[i][k], baris[i][k + 1], baris[i + 1][k + 1], baris[i + 1][k]]
			var t: Vector3 = ((p[0] as Vector3) + p[1] + p[2] + p[3]) * 0.25 - pusat
			t.y = 0.0
			_empat(a, p, [uv.call(i, k), uv.call(i, k + 1), uv.call(i + 1, k + 1), uv.call(i + 1, k)], [warna.call(i, k), warna.call(i, k + 1), warna.call(i + 1, k + 1), warna.call(i + 1, k)], -t if dalam else t)


## Deretan pita yang menutup tebal kain di antara dua garis titik.
static func _tepi(a: Adonan, luar_t: PackedVector3Array, dalam_t: PackedVector3Array, arah: Vector3, daerah: String, warna: Color) -> void:
	for k: int in luar_t.size() - 1:
		var s: float = float(k) / float(luar_t.size() - 1)
		var u: Vector3 = _di(daerah, 0.5, s)
		var v: Vector3 = _di(daerah, 0.62, s)
		_empat(a, [luar_t[k], luar_t[k + 1], dalam_t[k + 1], dalam_t[k]], [u, u, v, v], [warna, warna, warna, warna], arah)


# --- Jubah --------------------------------------------------------------------------------

## Titik jubah pada sudut s (derajat, 0 depan, 90 kanan) di baris i.
static func _titik_jubah(i: int, s: float, k: int, geser: float) -> Vector3:
	var b: Array = JUBAH[i]
	var r: float = deg_to_rad(s)
	var z: float = float(b[2]) if cos(r) > 0.0 else float(b[3])
	var l: float = 1.0 + (float(b[4]) * (1.0 if k % 2 == 0 else -1.0) + (_acak(k, i) - 0.5) * float(b[4]) * 0.8) / float(b[1]) + geser / float(b[1])
	return Vector3(sin(r) * float(b[1]) * l, float(b[0]), -cos(r) * z * l)


## Satu lembar jubah bertebal: luar hitam, dalam merah, tepi bawah robek.
static func _lembar_jubah(a: Adonan, dari: float, ke: float, kolom: int, pangkal: Vector3, geser: float, benih: int) -> Array:
	var luar: Array = []
	var dalam: Array = []
	for i: int in JUBAH.size():
		var l: PackedVector3Array = PackedVector3Array()
		var d: PackedVector3Array = PackedVector3Array()
		for k: int in kolom + 1:
			var s: float = lerpf(dari, ke, float(k) / float(kolom))
			var p: Vector3 = _titik_jubah(i, s, k, geser) - pangkal
			var q: Vector3 = _titik_jubah(i, s, k, geser - 0.014) - pangkal
			if i == JUBAH.size() - 1:
				var robek: float = [0.0, 0.075, 0.015, 0.05, 0.0, 0.1, 0.03][(k + benih) % 7]
				p.y += robek
				q.y += robek
			l.append(p)
			d.append(q)
		luar.append(l)
		dalam.append(d)
	var n: int = JUBAH.size() - 1
	var v: Callable = func(i: int) -> float: return inverse_lerp(float(JUBAH[0][0]), float(JUBAH[n][0]), float(JUBAH[i][0]))
	_jala(a, luar, func(i: int, k: int) -> Vector3: return _di("jubah", float(k) / float(kolom), v.call(i)),
		func(i: int, k: int) -> Color: return _abu(lerpf(1.0, 1.12, float(i) / float(n)) if k % 2 == 0 else 0.72), false, -Vector3(pangkal.x, 0, pangkal.z))
	_jala(a, dalam, func(i: int, k: int) -> Vector3: return _di("merah", float(k) / float(kolom), v.call(i)),
		func(i: int, k: int) -> Color: return _abu(lerpf(0.35, 0.95, float(i) / float(n)) * (1.0 if k % 2 == 0 else 0.8)), true, -Vector3(pangkal.x, 0, pangkal.z))
	_tepi(a, luar[n], dalam[n], Vector3.DOWN, "merah", _abu(0.8))
	return [luar, dalam]


static func _jubah_belakang() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_lembar_jubah(a, 96.0, 264.0, 12, Vector3(0, 0.05, 0), -0.012, 0)
	return a.jadi()


## Lembar depan bergantung di paha, jadi lutut mendorongnya saat melangkah.
static func _jubah_depan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var pangkal: Vector3 = Vector3(0.115 * s, -0.04, 0)
	var dua: Array = _lembar_jubah(a, 27.0 * s, 124.0 * s, 7, pangkal, 0.0, 3 if s > 0.0 else 5)
	# Kelepak merah berpita kuningan, terlipat keluar di sepanjang belahan.
	var pinggir: Array = []
	var luar: PackedVector3Array = PackedVector3Array()
	var dalam: PackedVector3Array = PackedVector3Array()
	for i: int in JUBAH.size():
		var naik: float = 0.0 if i < JUBAH.size() - 1 else 0.05
		var t: Array = []
		for x: float in [24.0, 33.0, 43.0]:
			t.append(_titik_jubah(i, x * s, 0, [0.006, 0.026, 0.012][t.size()]) - pangkal + Vector3(0, naik * (0.4 + _acak(i, t.size())), 0))
		pinggir.append(PackedVector3Array(t))
		luar.append(t[0])
		dalam.append((dua[1][i] as PackedVector3Array)[0])
	_jala(a, pinggir, func(i: int, k: int) -> Vector3: return _di("klep", float(k) / 2.0, fposmod(float(i) * 0.5, 1.001)),
		func(i: int, _k: int) -> Color: return _abu(1.0 if i < 5 else 0.75), false, -Vector3(pangkal.x, 0, pangkal.z))
	_tepi(a, luar, dalam, Vector3(-s, 0, -0.4), "klep", _abu(0.85))
	return a.jadi()


# --- Badan --------------------------------------------------------------------------------

static func _titik_badan(i: int, s: float, geser: float) -> Vector3:
	var b: Array = BADAN[i]
	var r: float = deg_to_rad(s)
	return Vector3(sin(r) * (float(b[1]) + geser), float(b[0]), -cos(r) * ((float(b[2]) if cos(r) > 0.0 else float(b[3])) + geser))


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var tinggi: Callable = func(i: int) -> float: return inverse_lerp(0.54, -0.07, float(BADAN[i][0]))
	# Doblet di dalam.
	var isi: Array = []
	for b: int in BADAN.size():
		var r: PackedVector3Array = PackedVector3Array()
		for k: int in 7:
			r.append(_titik_badan(b, lerpf(-66.0, 66.0, float(k) / 6.0), 0.0))
		isi.append(r)
	_jala(a, isi, func(i: int, k: int) -> Vector3: return _di("doblet", 1.0 - float(k) / 6.0, tinggi.call(i)), func(i: int, _k: int) -> Color: return _abu([0.75, 0.9, 1.0, 1.15, 1.1, 0.85, 0.55, 0.45][i]))
	# Jubah luar terbuka di depan, makin ke atas makin lebar.
	var bukaan: Array = [27.0, 27.0, 31.0, 37.0, 44.0, 52.0, 58.0, 60.0]
	var kain: Array = []
	for b: int in BADAN.size():
		var r: PackedVector3Array = PackedVector3Array()
		for k: int in 13:
			r.append(_titik_badan(b, lerpf(float(bukaan[b]), 360.0 - float(bukaan[b]), float(k) / 12.0), 0.02 + (0.008 if k % 2 == 0 else 0.0)))
		kain.append(r)
	_jala(a, kain, func(i: int, k: int) -> Vector3: return _di("jubah", float(k) / 12.0, tinggi.call(i) * 0.5), func(i: int, k: int) -> Color: return _abu([0.7, 0.85, 1.0, 1.15, 1.25, 1.1, 0.7, 0.5][i] * (1.0 if k % 2 == 0 else 0.8)))
	for s: float in [1.0, -1.0]:
		var klep: Array = []
		var luar: PackedVector3Array = PackedVector3Array()
		var dalam: PackedVector3Array = PackedVector3Array()
		for b: int in BADAN.size() - 1:
			var lebar: float = [9.0, 11.0, 14.0, 17.0, 18.0, 16.0, 14.0][b]
			var r: PackedVector3Array = PackedVector3Array([_titik_badan(b, (float(bukaan[b]) - 3.0) * s, 0.018), _titik_badan(b, (float(bukaan[b]) + lebar * 0.5) * s, 0.044), _titik_badan(b, (float(bukaan[b]) + lebar) * s, 0.034)])
			klep.append(r)
			luar.append(r[0])
			dalam.append(_titik_badan(b, (float(bukaan[b]) - 3.0) * s, -0.004))
		_jala(a, klep, func(i: int, k: int) -> Vector3: return _di("klep", float(k) / 2.0, fposmod(float(i) * 0.25, 1.001)), func(i: int, _k: int) -> Color: return _abu([0.8, 0.9, 1.0, 1.1, 1.1, 0.95, 0.6][i]))
		_tepi(a, luar, dalam, Vector3(-s, 0, -0.5), "klep", _abu(0.7))
	# Tulang punggung orang lain dijahit di luar jubah, dari tengkuk sampai pinggang.
	for i: int in 8:
		var y: float = 0.4 - float(i) * 0.058
		var z: float = 0.176 - 0.05 * absf(y - 0.32) - (0.03 if i > 5 else 0.0)
		var besar: float = 1.0 - absf(float(i) - 3.0) * 0.06
		a.pakai(Adonan.Sel.TULANG, Color(0.6, 0.52, 0.42, 0.0) * [0.95, 0.8, 1.0, 0.85, 0.95, 0.8, 0.9, 0.75][i], 8.0)
		a.balok(Vector3(0.004 * (1.0 if i % 2 == 0 else -1.0), y, z), Vector3(0.045, 0.036, 0.05) * besar, Basis(Vector3.RIGHT, 0.35), 0.6)
		a.balok(Vector3(0, y + 0.006, z - 0.008), Vector3(0.125 * besar, 0.017, 0.022), Basis(Vector3.BACK, 0.12 * (1.0 if i % 2 == 0 else -1.0)), 0.7)
	_jarum_dada(a)
	_leher(a)
	_ruff(a)
	return a.jadi()


## Tali kulit melintang di dada dengan deretan jarum panjang.
static func _jarum_dada(a: Adonan) -> void:
	var p: Vector3 = Vector3(0.108, 0.365, -0.138)
	var q: Vector3 = Vector3(-0.098, 0.265, -0.148)
	a.warna = PUTIH
	a.uv_khusus = func(t: Vector3, _n: Vector3) -> Vector3: return _di("sabuk", (t.x + 0.12) / 0.24, clampf((lerpf(q.y, p.y, inverse_lerp(q.x, p.x, t.x)) + 0.022 - t.y) / 0.044, 0.0, 1.0))
	a.pelat(PackedVector3Array([p + Vector3(0, 0.022, 0), q + Vector3(0, 0.022, 0), q - Vector3(0, 0.022, 0), p - Vector3(0, 0.022, 0)]), Vector3(0, 0, 0.012))
	a.uv_khusus = Callable()
	for i: int in 3:
		var t: Vector3 = p.lerp(q, (float(i) + 0.5) / 3.0) + Vector3(0, 0, -0.012)
		var miring: float = (_acak(i, 4) - 0.5) * 0.022
		a.pakai(Adonan.Sel.POLOS, _c("dfe6ee"), 3.0)
		a.batang(t + Vector3(miring, 0.058, 0.0), t + Vector3(-miring, -0.1 - _acak(i, 9) * 0.02, 0.012), [[0.0, 0.013], [0.3, 0.0105], [1.0, 0.002]], 4)
		a.pakai(Adonan.Sel.POLOS, _c("b8893e"), 3.0)
		a.balok(t + Vector3(miring, 0.066, 0.0), Vector3(0.028, 0.024, 0.02))


## Leher kurus dan terlalu panjang, dengan urat menonjol dan bekas jahitan.
static func _leher(a: Adonan) -> void:
	a.pakai(KULIT, _c("cbbfae"), 5.0)
	a.sambung([
		Adonan.cincin(Vector3(0, 0.46, 0.0), Vector3.UP, 0.075, 0.07, 7), Adonan.cincin(Vector3(0, 0.58, -0.012), Vector3.UP, 0.056, 0.055, 7),
		Adonan.cincin(Vector3(0, 0.68, -0.03), Vector3.UP, 0.049, 0.05, 7), Adonan.cincin(Vector3(0, 0.8, -0.045), Vector3.UP, 0.055, 0.055, 7)], [0.5, 0.75, 1.0, 0.6])
	for s: float in [1.0, -1.0]:
		a.batang(Vector3(0.024 * s, 0.6, -0.066), Vector3(0.05 * s, 0.81, -0.06), [[0.0, 0.008], [0.5, 0.013], [1.0, 0.01]], 4, [0.8, 1.1, 0.7])
	a.balok(Vector3(0, 0.7, -0.082), Vector3(0.024, 0.032, 0.022), Basis(Vector3.RIGHT, 0.3), 0.7)


## Tiga tingkat kerah berlipat yang condong ke depan seperti piring saji.
static func _ruff(a: Adonan) -> void:
	var miring: Transform3D = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-11.0)), Vector3(0, 0.575, -0.005))
	var n: int = 40
	for t: int in 3:
		var jari: float = [0.5, 0.45, 0.385][t]
		var y: float = [-0.05, 0.0, 0.05][t]
		var leher: PackedVector3Array = PackedVector3Array()
		var atas: PackedVector3Array = PackedVector3Array()
		var bawah: PackedVector3Array = PackedVector3Array()
		for k: int in n + 1:
			var s: float = TAU * (float(k % n) + 0.5 * float(t)) / float(n)
			var naik: float = 0.015 if k % 2 == 0 else -0.015
			var r: float = jari + (0.0 if k % 2 == 0 else -0.022) + (_acak(k % n, t) - 0.5) * 0.014
			var arah: Vector3 = Vector3(sin(s), 0, -cos(s))
			leher.append(miring * (arah * 0.07 + Vector3(0, y * 0.8 + 0.01, 0)))
			atas.append(miring * (arah * r + Vector3(0, y + naik + 0.021, 0)))
			bawah.append(miring * (arah * (r - 0.004) + Vector3(0, y + naik - 0.021, 0)))
		for k: int in n:
			# Noda darah lama di satu sisi depan, lelehan lilin di sisi lain.
			var noda: float = clampf(1.0 - absf(float(k) - 4.0) / 3.0, 0.0, 1.0) * (0.75 if t == 1 else 0.35)
			var w: Color = Color(1, 1, 1, 0).lerp(Color(0.62, 0.22, 0.18, 0), noda) * [0.86, 0.94, 1.0][t]
			w.a = 0.0
			var g: Color = Color(w.r * 0.42, w.g * 0.42, w.b * 0.42, 0)
			var u0: float = float(k % 8) / 8.0
			var u1: float = u0 + 0.125
			var luar: Vector3 = (atas[k] + atas[k + 1]) * 0.5 - miring.origin
			_tiga(a, [leher[k], atas[k], atas[k + 1]], [_di("ruff", (u0 + u1) * 0.5, 0.0), _di("ruff", u0, 1.0), _di("ruff", u1, 1.0)], [g, w, w], miring.basis.y)
			var h: float = _acak(k * 3 + 1, t + 5)
			var b0: float = u0 if h > 0.5 else u0 + 0.002
			var b1: float = lerpf(u0 + 0.07, u1, h) if h > 0.5 else u0 + 0.01
			var v1: float = 1.0 if h > 0.72 else 0.8
			_empat(a, [atas[k], atas[k + 1], bawah[k + 1], bawah[k]], [_di("bibir", b0, 0.0), _di("bibir", b1, 0.0), _di("bibir", b1, v1), _di("bibir", b0, v1)], [w, w, w * lerpf(0.6, 0.95, h), w * lerpf(0.6, 0.95, h)], luar)
			if t == 0 or k % 2 == 0:
				_tiga(a, [leher[k], bawah[k], bawah[k + 1]], [_di("ruff", (u0 + u1) * 0.5, 0.0), _di("ruff", u0, 1.0), _di("ruff", u1, 1.0)], [g * 0.6, w * 0.6, w * 0.6], -miring.basis.y)


static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = PUTIH
	# Celana dan badan bawah di balik jubah.
	a.uv_khusus = _bungkus("jubah", 0.15, -0.6)
	a.sambung([Adonan.cincin(Vector3(0, -0.14, 0), Vector3.UP, 0.15, 0.115, 8), Adonan.cincin(Vector3(0, -0.02, 0), Vector3.UP, 0.172, 0.13, 8), Adonan.cincin(Vector3(0, 0.12, 0), Vector3.UP, 0.138, 0.104, 8)], [0.5, 0.8, 0.9])
	# Sabuk lebar menutup pangkal jubah.
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return _di("sabuk", pingpong(atan2(p.x, -p.z) * 0.9, 1.0), inverse_lerp(0.115, 0.045, p.y))
	a.sambung([Adonan.cincin(Vector3(0, 0.04, 0), Vector3.UP, 0.18, 0.15, 10), Adonan.cincin(Vector3(0, 0.08, 0), Vector3.UP, 0.186, 0.156, 10), Adonan.cincin(Vector3(0, 0.12, 0), Vector3.UP, 0.172, 0.142, 10)], [0.9, 1.25, 1.0])
	# Gesper besi besar.
	a.uv_khusus = _rata("besi", Vector3(0, 0.08, 0), 0.12, 0.1)
	for t: Array in [[Vector3(0, 0.112, -0.16), Vector3(0.088, 0.014, 0.018)], [Vector3(0, 0.048, -0.16), Vector3(0.088, 0.014, 0.018)], [Vector3(0.037, 0.08, -0.16), Vector3(0.014, 0.052, 0.018)], [Vector3(-0.037, 0.08, -0.16), Vector3(0.014, 0.052, 0.018)], [Vector3(-0.004, 0.08, -0.168), Vector3(0.06, 0.01, 0.012)]]:
		a.warna = _c("ffe2a6", 1.3)
		a.balok(t[0], t[1])
	# Lidah kulit di bawah sabuk, sebagian bersarung alat.
	for i: int in 7:
		var s: float = deg_to_rad([32.0, 60.0, 92.0, 180.0, 268.0, 300.0, 328.0][i])
		var arah: Vector3 = Vector3(sin(s), 0, -cos(s))
		var b: Basis = Basis(Vector3.UP, -s) * Basis(Vector3.RIGHT, 0.2)
		var pusat: Vector3 = Vector3(arah.x * 0.196, -0.015 - _acak(i, 2) * 0.012, arah.z * 0.172)
		a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return _di("sabuk", ((p - pusat).dot(b.x)) / 0.09 + 0.5, 0.5 - (p.y - pusat.y) / 0.15)
		a.warna = _abu([0.6, 0.45, 0.5, 0.45, 0.5, 0.45, 0.6][i])
		a.balok(pusat, Vector3(0.07, 0.13, 0.014), b, 0.92)
	# Pengait kuningan terselip di sabuk kanan.
	a.uv_khusus = Callable()
	for i: int in [1]:
		var t: Vector3 = [Vector3(0.115, 0.06, -0.17), Vector3(0.148, 0.05, -0.15), Vector3(0.175, 0.04, -0.12)][i]
		a.pakai(Adonan.Sel.POLOS, _c(["6b4a30", "c39a4c", "b9bec8"][i]))
		a.batang(t + Vector3(0, 0.02, 0), t + Vector3(0.006, 0.115, -0.012), [[0.0, 0.011], [0.7, 0.013], [1.0, 0.009]], 4)
		a.pakai(Adonan.Sel.POLOS, _c("a9afba"))
		a.batang(t + Vector3(0, -0.05, -0.012), t + Vector3(0.004, -0.15 - float(i) * 0.02, -0.018), [[0.0, 0.009], [0.8, 0.011], [1.0, 0.002]], 4)
	return a.jadi()


## Gelang besi dengan dua kunci besar yang berayun di pinggang kiri.
static func _kunci() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _c("fff0d0", 1.35)
	a.uv_khusus = _rata("besi", Vector3(0, -0.17, 0), 0.2, 0.36)
	for k: int in 6:
		var s: float = TAU * float(k) / 6.0
		var r: float = TAU * float(k + 1) / 6.0
		a.batang(Vector3(cos(s) * 0.034, -0.03 + sin(s) * 0.034, 0), Vector3(cos(r) * 0.034, -0.03 + sin(r) * 0.034, 0), [[0.0, 0.006], [1.0, 0.006]], 3)
	for i: int in 2:
		var p: Vector3 = Vector3([-0.012, 0.022][i], -0.06, [-0.008, 0.012][i])
		var q: Vector3 = p + Vector3([-0.03, 0.045][i], [-0.27, -0.2][i], 0)
		var x: Vector3 = (q - p).cross(Vector3.BACK).normalized()
		a.batang(p, q, [[0.0, 0.022], [0.09, 0.024], [0.13, 0.008], [0.2, 0.0085], [1.0, 0.0085]], 4)
		for j: int in 2:
			a.balok(p.lerp(q, 0.8 + float(j) * 0.14) + x * 0.026 * [1.0, -1.0][i], Vector3(0.042, 0.018, 0.012), Basis(Vector3.BACK, atan2(x.y, x.x)))
	return a.jadi()


# --- Kepala -------------------------------------------------------------------------------

static func _titik_topeng(i: int, j: int) -> Vector3:
	var b: Array = WAJAH[i]
	var k: int = absi(j - 4)
	return Vector3(signf(float(j - 4)) * float(WAJAH_X[k]) * float(b[1]), float(b[0]), -float(b[2 + k]))


static func _uv_topeng(p: Vector3) -> Vector3:
	return _di("topeng", 0.5 - p.x / 0.25, (0.215 - p.y) / 0.365)


## Sepotong topeng. sisi: -1 kolom kiri belahan, 1 kanan, 0 semuanya.
static func _pecahan(a: Adonan, i0: int, i1: int, sisi: int, letak: Transform3D) -> void:
	for i: int in range(i0, i1):
		for j: int in 8:
			var t: Array = [_titik_topeng(i, j), _titik_topeng(i, j + 1), _titik_topeng(i + 1, j + 1), _titik_topeng(i + 1, j)]
			var pakai: Array = [[0, 1, 2], [0, 2, 3]]
			if sisi != 0:
				var a0: int = BELAH[i]
				var a1: int = BELAH[i + 1]
				var kiri: bool = j + 1 <= mini(a0, a1)
				var kanan: bool = j >= maxi(a0, a1)
				if kiri or kanan:
					if kiri != (sisi < 0):
						continue
				elif a1 < a0:
					# Belahan dari kanan atas ke kiri bawah.
					pakai = [[0, 1, 3]] if sisi < 0 else [[1, 2, 3]]
				else:
					pakai = [[0, 2, 3]] if sisi < 0 else [[0, 1, 2]]
			for s: Array in pakai:
				var p: Array = []
				var u: Array = []
				var w: Array = []
				for n: int in s:
					p.append(letak * (t[n] as Vector3))
					u.append(_uv_topeng(t[n]))
					w.append(_abu(0.8 if absf((t[n] as Vector3).x) > float(WAJAH[i][1]) * 0.95 else [0.68, 0.9, 0.98][clampi(int((t[n] as Vector3).y * -40.0) * -1 + 5, 0, 2)] if (t[n] as Vector3).y < -0.09 or (t[n] as Vector3).y > 0.18 else 0.98))
				_tiga(a, p, u, w, Vector3(0, 0, -1) + Vector3((t[0] as Vector3).x, 0, 0) * 4.0)
				if j == 0 or j == 7:
					for n: int in 3:
						var arah: Vector3 = a._n[a._n.size() - 1 - n]
						a._n[a._n.size() - 1 - n] = Vector3(arah.x, arah.y * 0.12, arah.z).normalized()
	if sisi == 0:
		return
	# Tebal porselen di sepanjang retakan.
	var luar: PackedVector3Array = PackedVector3Array()
	var dalam: PackedVector3Array = PackedVector3Array()
	for i: int in range(i0, i1 + 1):
		luar.append(letak * _titik_topeng(i, int(BELAH[i])))
		dalam.append(letak * (_titik_topeng(i, int(BELAH[i])) + Vector3(0, 0, 0.02)))
	_tepi(a, luar, dalam, Vector3(-float(sisi), 0, 0), "lilin", _c("f2d6c4"))


static func _kepala() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Tudung kain hitam rapat di belakang topeng.
	a.warna = PUTIH
	a.uv_khusus = _bungkus("jubah", 0.4, -0.25)
	var c: Array[PackedVector3Array] = []
	for s: Array in [[-0.1, 0.05, -0.02, 0.04], [-0.04, 0.084, -0.02, 0.082], [0.05, 0.104, -0.025, 0.116], [0.13, 0.104, -0.045, 0.118], [0.2, 0.082, -0.05, 0.092], [0.25, 0.046, -0.03, 0.05], [0.264, 0.012, -0.01, 0.014]]:
		var r: PackedVector3Array = PackedVector3Array()
		for v: Vector2 in [Vector2(-0.6, 0.0), Vector2(0.6, 0.0), Vector2(1.0, 0.3), Vector2(0.95, 0.65), Vector2(0.45, 1.0), Vector2(-0.45, 1.0), Vector2(-0.95, 0.65), Vector2(-1.0, 0.3)]:
			r.append(Vector3(v.x * float(s[1]), float(s[0]), lerpf(float(s[2]), float(s[3]), v.y)))
		c.append(r)
	a.sambung(c, [0.6, 0.9, 1.1, 1.2, 1.2, 1.1, 1.0])
	# Daging merah di celah retakan dan di balik mulut.
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.DAGING, Color(1.0, 0.72, 0.68, 0), 9.0)
	for i: int in 11:
		for j: int in range(maxi(mini(BELAH[i], BELAH[i + 1]) - 1, 0), mini(maxi(BELAH[i], BELAH[i + 1]) + 1, 8)):
			var m: Vector3 = Vector3(0, 0, 0.013)
			a.segiempat(_titik_topeng(i, j) + m, _titik_topeng(i, j + 1) + m, _titik_topeng(i + 1, j + 1) + m, _titik_topeng(i + 1, j) + m, Vector3(0, 0, -1))
	a.pakai(Adonan.Sel.DAGING, Color(0.4, 0.3, 0.3, 0), 9.0)
	a.sambung([Adonan.cincin(Vector3(0, -0.125, -0.045), Vector3.UP, 0.04, 0.038, 6), Adonan.cincin(Vector3(0, -0.05, -0.05), Vector3.UP, 0.062, 0.052, 6)])
	# Bola mata sungguhan yang terlalu lebar terbuka di rongga topeng.
	var depan: Vector3 = Vector3(0.28, 0.0, -1.0).normalized()
	a.pakai(Adonan.Sel.POLOS, Color(0.012, 0.006, 0.008, 0.0), 4.0)
	a._tutup(Adonan.cincin(Vector3(0.045, 0.057, -0.113), depan, 0.029, 0.022, 9, Vector3.UP), depan, a.warna)
	a._tutup(Adonan.cincin(Vector3(-0.045, 0.053, -0.113), depan * Vector3(-1, 1, 1), 0.026, 0.017, 9, Vector3.UP), depan * Vector3(-1, 1, 1), a.warna)
	a.pakai(Adonan.Sel.POLOS, Color(0.8, 0.74, 0.58, 0.12), 4.0)
	a.sambung([Adonan.cincin(Vector3(0.0445, 0.057, -0.112), depan, 0.0145, 0.0145, 8, Vector3.UP), Adonan.cincin(Vector3(0.0465, 0.057, -0.1185), depan, 0.0085, 0.0085, 8, Vector3.UP)], [0.7, 1.0])
	a.pakai(Adonan.Sel.POLOS, Color(0.3, 0.012, 0.012, 0.0), 4.0)
	a._tutup(Adonan.cincin(Vector3(0.0465, 0.057, -0.1192), depan, 0.0058, 0.0058, 6, Vector3.UP), depan, a.warna)
	a.pakai(Adonan.Sel.TULANG, _abu(0.85), 8.0)
	for k: int in 6:
		a.balok(Vector3((float(k) - 2.5) * 0.0155, -0.066, -0.1 + absf(float(k) - 2.5) * 0.007), Vector3(0.0125, 0.026, 0.01), Basis.IDENTITY)
	# Dua belahan topeng. Yang kiri merosot dan sedikit terputar.
	_pecahan(a, 0, 11, 1, Transform3D(Basis(Vector3.BACK, deg_to_rad(-1.5)), Vector3(0.008, 0.002, 0)))
	_pecahan(a, 0, 11, -1, Transform3D(Basis(Vector3.BACK, deg_to_rad(4.0)) * Basis(Vector3.UP, deg_to_rad(4.0)), Vector3(-0.013, -0.007, 0.003)))
	# Lelehan lilin menutup mata kirinya.
	a.warna = Color(1, 1, 1, 0.12)
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return _di("lilin", (p.x + 0.11) / 0.12, (0.22 - p.y) / 0.32)
	for s: Array in [
		[[-0.03, 0.2, 0.018], [-0.036, 0.155, 0.017], [-0.037, 0.12, 0.014], [-0.038, 0.098, 0.015], [-0.038, 0.086, 0.004]],
		[[-0.074, 0.19, 0.014], [-0.08, 0.13, 0.013], [-0.083, 0.07, 0.012], [-0.082, 0.02, 0.01], [-0.078, -0.01, 0.012], [-0.077, -0.024, 0.004]],
		[[0.05, 0.195, 0.012], [0.054, 0.15, 0.011], [0.056, 0.12, 0.012], [0.056, 0.105, 0.003]]]:
		var r: Array[PackedVector3Array] = []
		for t: Array in s:
			r.append(Adonan.cincin(Vector3(float(t[0]), float(t[1]), _muka(float(t[0]), float(t[1]))), Vector3.UP, float(t[2]), minf(float(t[2]) * 0.75, 0.014), 6))
		a.sambung(r, [0.9, 1.0, 1.0, 1.0, 1.0, 1.05, 0.9])
	a.uv_khusus = Callable()
	# Tali kulit pengikat topeng.
	a.warna = _abu(1.0)
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return _di("sabuk", pingpong(p.z * 5.0, 1.0), inverse_lerp(0.052, 0.02, p.y))
	a.sambung([Adonan.cincin(Vector3(0, 0.02, 0.045), Vector3.UP, 0.112, 0.085, 8), Adonan.cincin(Vector3(0, 0.05, 0.045), Vector3.UP, 0.114, 0.088, 8)], [], false)
	return a.jadi()


## Kedalaman permukaan topeng di (x, y).
static func _muka(x: float, y: float) -> float:
	for i: int in WAJAH.size() - 1:
		var t: Array = WAJAH[i]
		var b: Array = WAJAH[i + 1]
		if y >= float(b[0]):
			var m: float = clampf(inverse_lerp(float(t[0]), float(b[0]), y), 0.0, 1.0)
			var s: float = absf(x) / lerpf(float(t[1]), float(b[1]), m)
			for k: int in 4:
				if s <= float(WAJAH_X[k + 1]) or k == 3:
					var n: float = clampf(inverse_lerp(float(WAJAH_X[k]), float(WAJAH_X[k + 1]), s), 0.0, 1.0)
					return -lerpf(lerpf(float(t[2 + k]), float(t[3 + k]), n), lerpf(float(b[2 + k]), float(b[3 + k]), n), m)
	return 0.0


## Dagu topeng. Saat mengamuk ia jatuh dan memperlihatkan gigi di baliknya.
static func _rahang() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_pecahan(a, 11, 15, 0, Transform3D(Basis.IDENTITY, Vector3(0, 0.012, 0)))
	a.pakai(Adonan.Sel.DAGING, Color(0.55, 0.4, 0.4, 0), 9.0)
	a.sambung([Adonan.cincin(Vector3(0, -0.105, -0.05), Vector3.UP, 0.036, 0.036, 6), Adonan.cincin(Vector3(0, -0.05, -0.05), Vector3.UP, 0.058, 0.05, 6)])
	a.pakai(Adonan.Sel.TULANG, _abu(0.75), 8.0)
	for k: int in 6:
		a.balok(Vector3((float(k) - 2.5) * 0.0145, -0.052, -0.092 + absf(float(k) - 2.5) * 0.007), Vector3(0.0115, 0.02, 0.01), Basis.IDENTITY)
	return a.jadi()


## Gelang besi dengan delapan lilin yang tingginya berbeda.
static func _mahkota() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var bulat: Callable = func(r: float, y: float) -> PackedVector3Array: return Adonan.cincin(Vector3(0, y, 0.0), Vector3.UP, 0.112 * r, 0.126 * r, 10)
	a.warna = _c("ffe9c8", 1.2)
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return _di("besi", pingpong(atan2(p.x, -p.z) * 1.4, 1.0), inverse_lerp(0.02, -0.03, p.y))
	a.sambung([bulat.call(0.98, -0.022), bulat.call(1.08, -0.018), bulat.call(1.1, 0.014), bulat.call(0.98, 0.018)], [0.7, 1.0, 1.2, 0.9], false)
	for i: int in 8:
		var s: float = deg_to_rad([0.0, 40.0, 82.0, 128.0, 180.0, 232.0, 278.0, 320.0][i])
		var tinggi: float = [0.2, 0.12, 0.165, 0.1, 0.17, 0.13, 0.095, 0.15][i]
		var arah: Vector3 = Vector3(sin(s) * 0.112, 0, -cos(s) * 0.126)
		var p: Vector3 = arah * 1.14
		# Cawan besi berduri ke bawah.
		a.warna = _c("ffe9c8", 1.2)
		a.uv_khusus = _rata("besi", p, 0.09, 0.08)
		a.sambung([Adonan.cincin(p + Vector3(0, -0.045, 0), Vector3.UP, 0.003, 0.003, 4), Adonan.cincin(p + Vector3(0, 0.006, 0), Vector3.UP, 0.024, 0.024, 4), Adonan.cincin(p + Vector3(0, 0.028, 0), Vector3.UP, 0.036, 0.036, 4)], [0.7, 1.0, 1.3], false)
		# Batang lilin yang melengkung keluar, ujungnya ikut bercahaya.
		var ujung: Vector3 = p + Vector3(arah.x * 0.12, 0.02 + tinggi, arah.z * 0.12)
		a.uv_khusus = func(t: Vector3, _n: Vector3) -> Vector3: return _di("lilin", (t.x - p.x + t.z - p.z) / 0.09 + 0.5, inverse_lerp(ujung.y, p.y, t.y))
		var r: Array[PackedVector3Array] = [Adonan.cincin(p + Vector3(0, 0.012, 0), Vector3.UP, 0.031, 0.031, 5), Adonan.cincin(p.lerp(ujung, 0.35), Vector3.UP, 0.021, 0.021, 5), Adonan.cincin(ujung, Vector3.UP, 0.019, 0.019, 5)]
		a.warna = Color(1, 1, 1, 0.3)
		a.sambung(r, [0.75, 0.95, 1.1], false)
		# Lelehan di satu sisi batang.
		if i % 2 == 0:
			var l: Vector3 = Vector3(arah.z, 0, -arah.x).normalized() * 0.02 - arah * 0.02
			a.batang(p.lerp(ujung, 0.85) + l, p + Vector3(0, -0.03 - _acak(i) * 0.04, 0) + l * 1.4, [[0.0, 0.004], [0.5, 0.009], [0.9, 0.011], [1.0, 0.003]], 4)
		_nyala(a, ujung, 0.026 + _acak(i, 3) * 0.006, 0.1 + _acak(i, 5) * 0.03)
	return a.jadi()


static func _nyala(a: Adonan, di: Vector3, lebar: float, tinggi: float) -> void:
	# Sumbu hangus dan genangan lilin di mulut batang; nyalanya membungkus sumbu itu.
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Color(1.0, 0.74, 0.36, 0.55), 4.0)
	a._tutup(Adonan.cincin(di + Vector3(0, -0.005, 0), Vector3.UP, 0.0185, 0.0185, 5), Vector3.UP, a.warna)
	a.pakai(Adonan.Sel.POLOS, Color(0.03, 0.02, 0.02, 0.0), 4.0)
	a.batang(di + Vector3(0, -0.01, 0), di + Vector3(0.002, 0.034, 0), [[0.0, 0.0045], [1.0, 0.004]], 3)
	var p: Vector3 = di + Vector3(0, 0.006, 0)
	var tengah: PackedVector3Array = Adonan.cincin(p + Vector3(0, tinggi * 0.3, 0), Vector3.UP, lebar, lebar, 4)
	var u: Vector3 = Vector3(0.5, 0.5, float(Adonan.Sel.POLOS))
	for k: int in 4:
		var t: Vector3 = tengah[k]
		var s: Vector3 = tengah[(k + 1) % 4]
		var luar: Vector3 = (t + s) * 0.5 - p - Vector3(0, tinggi * 0.3, 0)
		_tiga(a, [p, t, s], [u, u, u], [NYALA_BAWAH, NYALA_TENGAH, NYALA_TENGAH], luar)
		_tiga(a, [p + Vector3(0, tinggi, 0), t, s], [u, u, u], [NYALA_UJUNG, NYALA_TENGAH, NYALA_TENGAH], luar)


# --- Lengan sendiri -----------------------------------------------------------------------

## Lengan baju lebar: menggembung di bahu, menyempit, lalu terbuka lebar di siku.
static func _lengan(_s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = PUTIH
	a.uv_khusus = _bungkus("jubah", 0.07, -0.72)
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.055, 0.03, 0.03], [0.045, 0.08, 0.075], [-0.01, 0.105, 0.1], [-0.09, 0.103, 0.1], [-0.155, 0.078, 0.076], [-0.27, 0.075, 0.076], [-0.35, 0.09, 0.092], [-0.425, 0.115, 0.118]]:
		var t: PackedVector3Array = Adonan.cincin(Vector3(0, float(r[0]), 0), Vector3.UP, float(r[1]), float(r[2]), 8)
		for k: int in 8:
			t[k] = Vector3(t[k].x, t[k].y, t[k].z) * Vector3(1.05 if k % 2 == 0 else 0.93, 1.0, 1.05 if k % 2 == 0 else 0.93)
		c.append(t)
	a.sambung(c, [1.1, 1.3, 1.35, 1.0, 0.75, 1.0, 1.15, 1.25], false)
	# Pita kuningan mengikat bahu yang menggembung.
	a.uv_khusus = _bungkus("klep", -0.13, -0.18)
	a.warna = _abu(0.95)
	a.sambung([Adonan.cincin(Vector3(0, -0.138, 0), Vector3.UP, 0.088, 0.086, 8), Adonan.cincin(Vector3(0, -0.172, 0), Vector3.UP, 0.086, 0.084, 8)], [], false)
	# Bagian dalam yang merah terlihat saat lengan diangkat.
	a.warna = PUTIH
	var lapis: Array = []
	for r: Array in [[-0.425, 0.113], [-0.33, 0.06]]:
		var t: PackedVector3Array = Adonan.cincin(Vector3(0, float(r[0]), 0), Vector3.UP, float(r[1]), float(r[1]), 8)
		t.append(t[0])
		lapis.append(t)
	_jala(a, lapis, func(i: int, k: int) -> Vector3: return _di("merah", float(k) / 8.0, 0.1 + float(i) * 0.3), func(i: int, _k: int) -> Color: return _abu(1.1 - float(i) * 0.7), true)
	return a.jadi()


## Kain panjang yang menjuntai dari siku, selalu jatuh lurus ke bawah.
static func _lengan_kain(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var luar: Array = []
	var dalam: Array = []
	for b: Array in [[0.05, 0.088, 0.03], [-0.08, 0.098, 0.05], [-0.22, 0.082, 0.07], [-0.36, 0.05, 0.085], [-0.45, 0.02, 0.09]]:
		var l: PackedVector3Array = PackedVector3Array()
		var d: PackedVector3Array = PackedVector3Array()
		for k: int in 5:
			var x: float = (float(k) - 2.0) * 0.5
			var p: Vector3 = Vector3(x * float(b[1]), float(b[0]) + (_acak(k, int(s) + 3) - 0.5) * 0.05 * (1.0 if float(b[0]) < -0.3 else 0.0), float(b[2]) + (1.0 - x * x) * 0.055 + (0.012 if k % 2 == 0 else 0.0))
			l.append(p)
			d.append(p - Vector3(0, 0, 0.009))
		luar.append(l)
		dalam.append(d)
	_jala(a, luar, func(i: int, k: int) -> Vector3: return _di("jubah", 0.1 + float(k) * 0.12, 0.3 + float(i) * 0.12), func(i: int, k: int) -> Color: return _abu((1.2 if k % 2 == 0 else 0.85) - float(i) * 0.03), false, Vector3(0, 0, -0.4))
	_jala(a, dalam, func(i: int, k: int) -> Vector3: return _di("merah", 0.1 + float(k) * 0.18, 0.2 + float(i) * 0.14), func(i: int, _k: int) -> Color: return _abu(1.1 - float(i) * 0.06), true, Vector3(0, 0, -0.4))
	return a.jadi()


## Sarung tangan kulit panjang dengan pangkal lebar bertepi.
static func _hasta(_s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Sikunya terbungkus lengan jubah yang masuk ke dalam pangkal sarung tangan.
	a.warna = PUTIH
	a.uv_khusus = _bungkus("jubah", 0.12, -0.3)
	a.batang(Vector3(0, 0.1, 0.004), Vector3(0, -0.075, 0), [[0.0, 0.058], [0.3, 0.088, 0.092], [0.7, 0.09, 0.093], [1.0, 0.076]], 8, [0.9, 1.2, 1.0, 0.35])
	a.warna = _abu(0.72)
	a.uv_khusus = _bungkus("sarung", -0.05, -0.42)
	a.sambung([
		Adonan.cincin(Vector3(0, -0.055, 0), Vector3.UP, 0.086, 0.088, 8), Adonan.cincin(Vector3(0, -0.12, 0.002), Vector3.UP, 0.068, 0.072, 8), Adonan.cincin(Vector3(0, -0.18, 0.004), Vector3.UP, 0.056, 0.062, 8),
		Adonan.cincin(Vector3(0, -0.27, 0.002), Vector3.UP, 0.047, 0.05, 8), Adonan.cincin(Vector3(0, -0.35, 0), Vector3.UP, 0.037, 0.034, 8), Adonan.cincin(Vector3(0, -0.415, 0), Vector3.UP, 0.04, 0.032, 8)], [1.2, 0.95, 1.05, 1.0, 0.85, 0.9], false)
	a.uv_khusus = _bungkus("sabuk", -0.04, -0.085)
	a.warna = _abu(1.2)
	a.sambung([Adonan.cincin(Vector3(0, -0.05, 0), Vector3.UP, 0.07, 0.072, 8), Adonan.cincin(Vector3(0, -0.046, 0), Vector3.UP, 0.092, 0.094, 8), Adonan.cincin(Vector3(0, -0.078, 0), Vector3.UP, 0.088, 0.09, 8)], [0.5, 1.2, 1.0], false)
	return a.jadi()


## Telapak dan jari. letak: pergelangan di titik nol, jari ke -Y, telapak menghadap -Z.
## Lengkung dalam derajat untuk tiap ruas jari.
static func _tangan(a: Adonan, letak: Transform3D, s: float, lebar: float, panjang: float, lengkung: Array, mundur: float, jempol: Array) -> void:
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.02, 0.36, 0.3, 0.0], [-0.02, 0.4, 0.27, 0.3], [-0.055, 0.5, 0.26, 0.8], [-0.092, 0.48, 0.2, 1.0]]:
		c.append(letak * Adonan.cincin(Vector3(0, float(r[0]) * panjang, mundur * float(r[3])), Vector3.UP, float(r[1]) * lebar, float(r[2]) * lebar, 6))
	a.sambung(c, [0.8, 0.95, 1.05, 0.95])
	for i: int in 4:
		var p: Vector3 = Vector3((float(i) - 1.5) * lebar * 0.25, (-0.086 + absf(float(i) - 1.4) * 0.005) * panjang, mundur)
		var arah: float = 0.0
		var sebar: float = (float(i) - 1.5) * float(lengkung[4])
		var jari: float = lebar * 0.13
		for j: int in 3:
			arah += deg_to_rad(float(lengkung[j]) + (float(i) - 1.5) * float(lengkung[3]) * -s)
			var ruas: float = [0.042, 0.032, 0.026][j] * panjang * [0.92, 1.05, 1.0, 0.82][i if s < 0.0 else 3 - i]
			var q: Vector3 = p + Vector3(sebar * ruas, -cos(arah) * ruas, -sin(arah) * ruas)
			a.batang(letak * p, letak * q, [[0.0, jari], [0.85, jari * 0.86], [1.0, jari * (0.75 if j < 2 else 0.4)]], 4, [0.85, 1.05, 0.85 if j < 2 else 0.7])
			p = q
			jari *= 0.86
	var t: Vector3 = Vector3(-0.36 * lebar * s, -0.022 * panjang, mundur * 0.5 - 0.004)
	for j: int in jempol.size():
		var q: Vector3 = Vector3(float(jempol[j].x) * -s, jempol[j].y, jempol[j].z)
		a.batang(letak * t, letak * q, [[0.0, lebar * (0.17 - 0.03 * j)], [1.0, lebar * (0.14 - 0.05 * j)]], 4, [0.9, 1.0])
		t = q


static func _tangan_ka() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _abu(1.05)
	a.uv_khusus = _bungkus("sarung", 0.08, -0.15)
	_tangan(a, Transform3D.IDENTITY, 1.0, 0.088, 0.95, [28.0, 78.0, 84.0, 0.0, 0.0], 0.026, [Vector3(0.05, -0.07, -0.02), Vector3(0.022, -0.1, -0.048)])
	return a.jadi()


## Tangan kiri menjepit tiga jarum di sela jari, seperti cakar.
static func _tangan_ki() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _abu(1.05)
	a.uv_khusus = _bungkus("sarung", 0.08, -0.15)
	_tangan(a, Transform3D.IDENTITY, -1.0, 0.088, 1.0, [22.0, 58.0, 62.0, 4.0, 0.25], 0.012, [Vector3(0.058, -0.066, -0.026), Vector3(0.038, -0.104, -0.05)])
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, _c("e6edf4"))
	for i: int in 3:
		var p: Vector3 = Vector3((float(i) - 1.0) * 0.023, -0.1, -0.016)
		var arah: Vector3 = Vector3((float(i) - 1.0) * 0.32, -1.0, -0.42).normalized()
		a.batang(p - arah * 0.05, p + arah * 0.21, [[0.0, 0.012], [0.25, 0.0105], [1.0, 0.0018]], 4)
	return a.jadi()


# --- Lengan cangkokan ---------------------------------------------------------------------

## nama -> [pangkal di dada, siku, pergelangan, warna, alat]. Siku dan pergelangan dihitung
## dari pangkalnya. Pasangan atas terangkat di samping ruff, pasangan bawah bekerja di depan.
const CANGKOK: Dictionary = {
	"cangkok_1ka": [Vector3(0.165, 0.26, 0.075), Vector3(0.38, 0.06, 0.05), Vector3(0.6, 0.43, -0.05), "dfe2d2", "pisau"],
	"cangkok_1ki": [Vector3(-0.165, 0.27, 0.075), Vector3(-0.42, 0.0, 0.1), Vector3(-0.6, 0.38, 0.14), "c6cbd8", "kaca"],
	"cangkok_2ka": [Vector3(0.145, 0.06, -0.06), Vector3(0.36, -0.17, -0.03), Vector3(0.53, -0.1, -0.36), "e6d9b0", "penjepit"],
	"cangkok_2ki": [Vector3(-0.145, 0.08, -0.06), Vector3(-0.4, -0.09, 0.02), Vector3(-0.58, -0.27, -0.28), "d9b9b9", "jarum"],
}
## Putaran tiap lengan saat ia membentang (pertama) dan saat menjulur ke korban (kedua).
## Angkanya sengaja berbeda supaya keempatnya tidak pernah bergerak bersamaan.
const REAKSI: Dictionary = {
	"cangkok_1ka": [Vector3(0, 10, 34), Vector3(-34, 58, -18)], "cangkok_1ki": [Vector3(12, -8, -20), Vector3(-20, -74, 26)],
	"cangkok_2ka": [Vector3(34, -52, 0), Vector3(-26, 22, 0)], "cangkok_2ki": [Vector3(-14, 66, 0), Vector3(30, -30, 0)],
}


static func _cangkok(nama: String) -> ArrayMesh:
	var d: Array = CANGKOK[nama]
	var siku: Vector3 = d[1]
	var ujung: Vector3 = d[2]
	var s: float = signf(siku.x)
	var w: Color = _c(str(d[3]))
	var gelap: Color = Color(w.r * 0.8, w.g * 0.72, w.b * 0.76, 0)
	var a: Adonan = Adonan.new()
	var atas: Basis = Rangka.arah(Vector3.ZERO, siku, Vector3.FORWARD)
	var bawah: Basis = Rangka.arah(siku, ujung, Vector3.FORWARD if absf(ujung.z) < 0.2 else Vector3.UP)
	# Lubang robek di jubah: daging merah dan jahitan besar.
	a.pakai(Adonan.Sel.DAGING, _abu(0.95), 7.0)
	a.sambung([letak_cincin(atas, Vector3(0, 0.06, 0), 0.07, 0.06, 7), letak_cincin(atas, Vector3(0, -0.005, 0), 0.088, 0.08, 7), letak_cincin(atas, Vector3(0, -0.07, 0), 0.058, 0.056, 7)], [0.5, 0.9, 1.0], false)
	a.pakai(Adonan.Sel.POLOS, _c("d6c9a8"))
	for k: int in 5:
		var t: float = TAU * (float(k) + 0.3) / 5.0
		var arah: Vector3 = Vector3(cos(t), 0, sin(t))
		a.batang(atas * (arah * 0.094 + Vector3(0, 0.022, 0)), atas * (arah * 0.062 + Vector3(0, -0.095, 0)), [[0.0, 0.006], [0.5, 0.009], [1.0, 0.005]], 3)
	# Lengan atas kurus: otot kecil, tulang siku menonjol.
	var pa: float = siku.length()
	a.pakai(KULIT, w, 3.6)
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.02, 0.05, 0.0], [-0.22, 0.06, -0.008], [-0.45, 0.056, -0.014], [-0.72, 0.036, 0.0], [-0.92, 0.042, 0.006], [-1.04, 0.036, 0.01]]:
		c.append(letak_cincin(atas, Vector3(0, float(r[0]) * pa, float(r[2])), float(r[1]), float(r[1]) * 0.92, 6))
	a.sambung(c, [0.7, 0.95, 1.0, 0.85, 1.0, 0.85])
	a.batang(siku - bawah.y * -0.03 + bawah.z * 0.012, siku + bawah.y * -0.05 + bawah.z * 0.026, [[0.0, 0.022], [0.5, 0.03], [1.0, 0.014]], 5, [0.9, 1.15, 0.9])
	# Lengan bawah: gemuk di dekat siku, pipih di pergelangan.
	var pb: float = (ujung - siku).length()
	c = []
	for r: Array in [[0.03, 0.03, 0.03], [-0.12, 0.041, 0.037], [-0.32, 0.039, 0.034], [-0.65, 0.028, 0.023], [-0.9, 0.024, 0.018], [-1.02, 0.027, 0.018]]:
		var t: PackedVector3Array = letak_cincin(bawah, Vector3(0, float(r[0]) * pb, 0), float(r[1]), float(r[2]), 6)
		for k: int in t.size():
			t[k] += siku
		c.append(t)
	a.warna = gelap if nama.begins_with("cangkok_1") else w
	a.sambung(c, [0.8, 1.0, 1.05, 0.95, 0.85, 0.95])
	# Bekas jahitan di tempat dua orang yang berbeda disambung.
	a.pakai(Adonan.Sel.DAGING, _abu(0.75), 7.0)
	a.batang(siku.lerp(ujung, 0.2), siku.lerp(ujung, 0.25), [[0.0, 0.043], [1.0, 0.0425]], 6)
	# Tangan memegang alat.
	var alat: String = d[4]
	var tangan: Transform3D = Transform3D(bawah, ujung)
	if alat == "pisau" or alat == "kaca":
		tangan.basis = bawah * Basis(Vector3.BACK, deg_to_rad(-14.0 * s))
	else:
		tangan.basis = bawah * Basis(Vector3.RIGHT, deg_to_rad(-28.0))
	a.pakai(KULIT, Color(w.r * 0.98, w.g * 0.92, w.b * 0.9, 0), 6.0)
	_tangan(a, tangan, s, 0.07, 0.95, [30.0, 52.0, 48.0, 9.0, 0.14], 0.012, [Vector3(0.04, -0.062, -0.024), Vector3(0.016, -0.098, -0.044)])
	# Alatnya sepertiga lebih besar dari ukuran aslinya, supaya terbaca dari jarak main.
	var b: Adonan = Adonan.new()
	_alat(b, alat, Transform3D.IDENTITY, s)
	a.tempel(b.jadi(), tangan * Transform3D(Basis.from_scale(Vector3.ONE * 1.35), Vector3(0, -0.1, -0.03)))
	return a.jadi()


static func letak_cincin(b: Basis, di: Vector3, rx: float, rz: float, sisi: int) -> PackedVector3Array:
	var r: PackedVector3Array = Adonan.cincin(di, Vector3.UP, rx, rz, sisi)
	for k: int in r.size():
		r[k] = b * r[k]
	return r


## Alat bedah yang dibesarkan supaya terbaca dari jauh. t: titik jepit jari, -Y ke depan jari.
static func _alat(a: Adonan, nama: String, t: Transform3D, s: float) -> void:
	var baja: Color = _c("ccd3dc")
	var kuningan: Color = _c("c39a4c")
	match nama:
		"pisau":
			a.pakai(Adonan.Sel.POLOS, kuningan)
			a.batang(t * Vector3(0, 0.05, 0.012), t * Vector3(0, -0.06, -0.012), [[0.0, 0.008], [0.5, 0.0105], [1.0, 0.009]], 4)
			a.pakai(Adonan.Sel.POLOS, baja)
			a.pelat(PackedVector3Array([t * Vector3(-0.012, -0.05, -0.01), t * Vector3(-0.026, -0.15, -0.032), t * Vector3(-0.004, -0.25, -0.052), t * Vector3(0.014, -0.17, -0.036), t * Vector3(0.012, -0.05, -0.01)]), t.basis.z * 0.006)
			a.pakai(Adonan.Sel.POLOS, _c("8e1d1f"))
			a.pelat(PackedVector3Array([t * Vector3(-0.022, -0.17, -0.036), t * Vector3(-0.003, -0.253, -0.053), t * Vector3(0.006, -0.215, -0.045)]), t.basis.z * 0.009)
		"kaca":
			a.pakai(Adonan.Sel.POLOS, kuningan)
			a.batang(t * Vector3(0, 0.06, 0.014), t * Vector3(0, -0.075, -0.014), [[0.0, 0.009], [0.6, 0.0125], [1.0, 0.007]], 4)
			var pusat: Vector3 = Vector3(0, -0.155, -0.03)
			for k: int in 9:
				var p: float = TAU * float(k) / 9.0
				var q: float = TAU * float(k + 1) / 9.0
				a.batang(t * (pusat + Vector3(sin(p), cos(p), cos(p) * 0.2) * 0.082), t * (pusat + Vector3(sin(q), cos(q), cos(q) * 0.2) * 0.082), [[0.0, 0.0105], [1.0, 0.0105]], 4)
			var kaca: PackedVector3Array = PackedVector3Array()
			for k: int in 9:
				var p: float = TAU * float(k) / 9.0
				kaca.append(t * (pusat + Vector3(sin(p), cos(p), cos(p) * 0.2) * 0.078))
			a.pakai(Adonan.Sel.POLOS, Color(0.5, 0.78, 0.72, 0.22))
			a.pelat(kaca, t.basis.z * 0.006)
		"penjepit":
			a.pakai(Adonan.Sel.POLOS, baja)
			for k: float in [1.0, -1.0]:
				a.batang(t * Vector3(0.006 * k, 0.05, 0.02), t * Vector3(0.022 * k, -0.08, -0.01), [[0.0, 0.007], [1.0, 0.008]], 4)
				a.batang(t * Vector3(0.022 * k, -0.075, -0.01), t * Vector3(0.004 * k, -0.2, -0.03), [[0.0, 0.0085], [1.0, 0.004]], 4)
			a.pakai(Adonan.Sel.DAGING, _abu(1.0), 9.0)
			a.sambung([Adonan.cincin(t * Vector3(0, -0.18, -0.028), t.basis.y, 0.008, 0.008, 5), Adonan.cincin(t * Vector3(0.004, -0.215, -0.034), t.basis.y, 0.026, 0.02, 5), Adonan.cincin(t * Vector3(-0.004, -0.255, -0.03), t.basis.y, 0.012, 0.01, 5)])
		"jarum":
			a.pakai(Adonan.Sel.POLOS, _c("e6edf4"))
			var lalu: Vector3 = t * Vector3(0.0, 0.03, 0.01)
			for k: int in 6:
				var p: float = lerpf(-0.6, 2.5, float(k + 1) / 6.0)
				var kini: Vector3 = t * Vector3(-s * (0.075 - cos(p) * 0.09), -0.07 - sin(p) * 0.09, -0.02)
				a.batang(lalu, kini, [[0.0, 0.0165 - float(k) * 0.0021], [1.0, 0.0144 - float(k) * 0.0021]], 4)
				lalu = kini
			a.pakai(Adonan.Sel.POLOS, _c("8e2b2f"))
			a.batang(t * Vector3(0, 0.03, 0.01), t * Vector3(0.03 * s, -0.12, 0.03), [[0.0, 0.003], [1.0, 0.003]], 3)


# --- Kaki ---------------------------------------------------------------------------------

static func _paha(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.KAIN, _c("857f8c"), 3.2)
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.05, 0.06, 0.07], [-0.03, 0.09, 0.1], [-0.16, 0.098, 0.108], [-0.32, 0.092, 0.1], [-0.46, 0.082, 0.088], [-0.54, 0.07, 0.074], [-0.6, 0.058, 0.062], [-0.635, 0.045, 0.05]]:
		var t: PackedVector3Array = Adonan.cincin(Vector3(0.004 * s, float(r[0]), 0), Vector3.UP, float(r[1]), float(r[2]), 8)
		for k: int in 8:
			var m: float = 1.05 if k % 2 == 0 else 0.93
			t[k] = Vector3(t[k].x * m, t[k].y, t[k].z * m)
		c.append(t)
	a.sambung(c, [0.6, 0.8, 1.0, 1.05, 1.1, 0.9, 0.8, 0.6])
	return a.jadi()


## Stoking kelabu gading: tempurung lutut, betis di belakang, pergelangan sempit.
static func _betis(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.KAIN, _c("b9b3ab"), 3.2)
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.045, 0.046, 0.046, 0.0], [0.0, 0.06, 0.062, -0.004], [-0.06, 0.056, 0.056, 0.002], [-0.14, 0.062, 0.066, 0.016], [-0.22, 0.062, 0.067, 0.02], [-0.32, 0.05, 0.053, 0.012], [-0.44, 0.036, 0.04, 0.004], [-0.53, 0.032, 0.036, 0.0], [-0.6, 0.038, 0.042, 0.0]]:
		c.append(Adonan.cincin(Vector3(0.0, float(r[0]), float(r[3])), Vector3.UP, float(r[1]), float(r[2]), 7))
	a.sambung(c, [0.6, 0.95, 0.8, 1.0, 1.0, 0.95, 0.85, 0.85, 0.6])
	# Tempurung lutut dan pita pengikat berumbai.
	a.sambung([Adonan.cincin(Vector3(0, 0.035, -0.05), Vector3.UP, 0.026, 0.014, 5), Adonan.cincin(Vector3(0, 0.005, -0.058), Vector3.UP, 0.034, 0.02, 5), Adonan.cincin(Vector3(0, -0.03, -0.05), Vector3.UP, 0.022, 0.014, 5)], [0.9, 1.2, 0.9])
	a.warna = _abu(0.9)
	a.uv_khusus = _bungkus("merah", 0.0, -0.3)
	a.sambung([Adonan.cincin(Vector3(0, -0.055, 0.002), Vector3.UP, 0.064, 0.066, 7), Adonan.cincin(Vector3(0, -0.09, 0.004), Vector3.UP, 0.064, 0.067, 7)])
	for k: float in [1.0, -1.0]:
		a.pelat(PackedVector3Array([Vector3(0.062 * s, -0.06, -0.01), Vector3(0.082 * s, -0.09 - k * 0.012, -0.03 * k - 0.01), Vector3(0.076 * s, -0.16, -0.026 * k - 0.01), Vector3(0.066 * s, -0.1, -0.01)]), Vector3(0.008, 0, 0))
	return a.jadi()


## Sepatu bertumit dengan ujung persegi dan gesper besar.
static func _telapak(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _abu(0.85)
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3: return _di("sabuk", clampf((p.x if absf(n.z) > 0.5 else p.z) * 3.0 + 0.6, 0.1, 0.9), clampf(0.5 - p.y * 5.0, 0.12, 0.88))
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.075, -0.012, 0.034, 0.03], [0.04, 0.0, 0.043, 0.045], [-0.02, -0.008, 0.045, 0.044], [-0.08, -0.03, 0.047, 0.036], [-0.15, -0.045, 0.053, 0.027], [-0.215, -0.053, 0.046, 0.018]]:
		var y: float = float(r[1])
		var x: float = float(r[2])
		var t: float = float(r[3])
		var miring: float = -0.012 * s * clampf(-float(r[0]) * 5.0, 0.0, 1.0)
		c.append(PackedVector3Array([Vector3(-x + miring, y - t, float(r[0])), Vector3(-x * 0.96 + miring, y + t * 0.3, float(r[0])), Vector3(-x * 0.45 + miring, y + t, float(r[0])), Vector3(x * 0.45 + miring, y + t, float(r[0])), Vector3(x * 0.96 + miring, y + t * 0.3, float(r[0])), Vector3(x + miring, y - t, float(r[0]))]))
	a.sambung(c, [0.8, 1.0, 1.0, 1.05, 1.1, 0.85])
	a.warna = _abu(0.5)
	a.balok(Vector3(0, -0.062, 0.05), Vector3(0.066, 0.046, 0.05))
	a.balok(Vector3(-0.008 * s, -0.077, -0.1), Vector3(0.102, 0.014, 0.23))
	# Lidah sepatu dan gesper kuningan.
	a.warna = _abu(1.1)
	a.balok(Vector3(0, 0.032, -0.052), Vector3(0.056, 0.07, 0.012), Basis(Vector3.RIGHT, -0.5), 1.15)
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, _c("c39a4c"))
	for k: float in [1.0, -1.0]:
		a.balok(Vector3(0.026 * k, 0.012, -0.075), Vector3(0.009, 0.05, 0.014), Basis(Vector3.RIGHT, -0.75))
		a.balok(Vector3(0, 0.012 + 0.018 * k, -0.075 + 0.019 * k), Vector3(0.06, 0.009, 0.014), Basis(Vector3.RIGHT, -0.75))
	return a.jadi()


# --- Gergaji pembelah ---------------------------------------------------------------------

## Gagang dua tangan di titik nol, bilah lebar bergigi di kedua sisi sepanjang -Y. Bidang
## bilahnya diputar supaya sisi lebarnya terlihat dari depan.
static func _gergaji() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Gagang kayu berlilit kulit dan gelang besi di pangkalnya.
	a.warna = _abu(0.95)
	a.uv_khusus = _bungkus("sabuk", 0.26, -0.12)
	a.batang(Vector3(0, 0.25, 0), Vector3(0, -0.12, 0), [[0.0, 0.021], [0.12, 0.019], [0.4, 0.017], [0.66, 0.0175], [1.0, 0.023]], 6, [0.8, 1.0, 1.15, 1.0, 0.9])
	a.warna = _c("ffe9c8", 1.25)
	a.uv_khusus = _rata("besi", Vector3(0, 0.1, 0), 0.24, 0.5)
	a.batang(Vector3(0, 0.3, 0), Vector3(0, 0.235, 0), [[0.0, 0.012], [0.35, 0.034], [0.75, 0.031], [1.0, 0.023]], 6)
	# Rahang besi yang menjepit bilah.
	a.balok(Vector3(0, -0.125, 0), Vector3(0.23, 0.034, 0.05))
	a.balok(Vector3(0, -0.175, 0), Vector3(0.1, 0.09, 0.036), Basis.IDENTITY, 1.3)
	for k: float in [1.0, -1.0]:
		a.batang(Vector3(0.1 * k, -0.115, 0), Vector3(0.135 * k, -0.06, 0), [[0.0, 0.016], [0.7, 0.012], [1.0, 0.003]], 4)
	# Bilah.
	a.warna = _abu(1.1)
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return _di("baja", p.x / 0.23 + 0.5, (-p.y - 0.14) / 1.16)
	var lebar: Callable = func(y: float) -> float: return lerpf(0.058, 0.088, clampf((y - 0.14) / 1.0, 0.0, 1.0))
	var tepi: PackedVector3Array = PackedVector3Array()
	for p: Vector2 in [Vector2(-0.058, -0.14), Vector2(-0.088, -1.16), Vector2(-0.075, -1.22), Vector2(0.05, -1.3), Vector2(0.088, -1.2), Vector2(0.088, -1.14), Vector2(0.058, -0.14)]:
		tepi.append(Vector3(p.x, p.y, 0))
	a.pelat(tepi, Vector3(0, 0, 0.012))
	for i: int in 13:
		for k: float in [1.0, -1.0]:
			var y: float = 0.225 + float(i) * 0.071
			var x: float = lebar.call(y) - 0.006
			if (i * 3 + int(k)) % 11 == 4:
				continue
			a.warna = _abu(1.25)
			a.pelat(PackedVector3Array([Vector3(x * k, -y, 0), Vector3((x + 0.004) * k, -y - 0.066, 0), Vector3((x + 0.05) * k, -y - 0.052, 0)]), Vector3(0, 0, 0.01))
	# Paku keling dan lubang persegi di tengah bilah.
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, _c("14100f"))
	for y: float in [-0.44, -0.72, -1.0]:
		a.balok(Vector3(0, y, 0), Vector3(0.032, 0.12, 0.0145))
	var putar: Basis = Basis(Vector3.UP, deg_to_rad(28.0))
	for i: int in a._v.size():
		a._v[i] = putar * a._v[i]
		a._n[i] = putar * a._n[i]
	return a.jadi()


# --- Gerak --------------------------------------------------------------------------------

static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"datang":
			return _datang(u, t)
		"tebas_1":
			return _tebas_1(u, t)
		"tebas_2":
			return _tebas_2(u, t)
		"tebas_3":
			return _tebas_3(u, t)
		"jarum":
			return _jarum(u, t)
		"jarum_buta":
			return _jarum_buta(u, t)
		"hantam":
			return _hantam(u, t)
		"marah":
			return _marah(u, t)
		"limbung":
			return _limbung(t)
		"gemetar":
			return _gemetar(u, t)
		"berlutut":
			return _berlutut(u, t)
	return _jalan(u, t)


## Langkah upacara: kaki menapak lama, badan berat berpindah ke kaki yang menapak.
static func _jalan(fase: float, t: float) -> Array[Vector3]:
	var kaki: Callable = func(o: float) -> Vector3:
		var u: float = fposmod(fase + o, 1.0)
		if u < 0.62:
			var a: float = u / 0.62
			var jinjit: float = smoothstep(0.78, 1.0, a) * 28.0 - smoothstep(0.12, 0.0, a) * 14.0
			return Vector3(jinjit, 0.085 + maxf(jinjit, 0.0) * 0.0026, lerpf(0.27, -0.27, a))
		var b: float = (u - 0.62) / 0.38
		return Vector3(lerpf(28.0, -14.0, smoothstep(0.1, 0.9, b)), 0.085 + 0.073 * (1.0 - b) + sin(b * PI) * 0.1, lerpf(-0.27, 0.27, smoothstep(0.0, 1.0, b)))
	var ka: Vector3 = kaki.call(0.0)
	var ki: Vector3 = kaki.call(0.5)
	var s: float = sin(TAU * (fase - 0.06))
	var k: float = cos(TAU * fase)
	var napas: float = sin(t * 1.5)
	return Rangka.tulis({
		"pinggul": Vector3(s * 0.035, -0.055 - cos(TAU * 2.0 * (fase - 0.05)) * 0.02, 0.0), "pinggul_r": Vector3(2, k * 8.0, s * 3.0), "badan": Vector3(5 + napas * 0.8, -k * 11.0, -s * 4.5), "kepala": Vector3(12 + napas, k * 5.0 + sin(t * 0.7) * 5.0, 5.0 + sin(t * 0.55) * 5.0),
		"ka": Vector3(0.2, -0.6, 0.08 - k * 0.05), "ki": Vector3(-0.24, -0.4, 0.32 + k * 0.05), "bilah": Vector3(0.5, -1.0, 0.42 - k * 0.06), "lain": Vector3(0, 0, sin(t * 1.1) * 0.16),
		"kaki_ka": Vector3(0.125, ka.y, ka.z), "kaki_ki": Vector3(-0.125, ki.y, ki.z), "telapak": Vector3(ka.x, ki.x, 0.08 + sin(t * 0.8 + 1.0) * 0.14)})


## Berlutut di depan gergajinya seperti berdoa. napas: -1..1, menggerakkan badannya sedikit.
static func _doa(napas: float = 0.0) -> Array[Vector3]:
	return Rangka.tulis({
		"pinggul": Vector3(0, -0.62, -0.05), "pinggul_r": Vector3(6, 0, 0), "badan": Vector3(24.0 + napas * 2.0, 0, 0), "kepala": Vector3(34.0 + napas * 2.5, 0, 0), "lain": Vector3(1.0, 0, napas * 0.1),
		"ka": Vector3(-0.2, -0.22, 0.46), "bilah": Vector3(0, -1.0, 0.3), "kaki_ka": Vector3(0.14, 0.16, -0.52), "kaki_ki": Vector3(-0.17, 0.085, 0.3), "telapak": Vector3(58, 0, 0)})


## Bangkit dari doanya setinggi menara.
static func _datang(u: float, t: float) -> Array[Vector3]:
	var doa: Array[Vector3] = _doa()
	var bangkit: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.16, 0.0), "pinggul_r": Vector3(0, 0, 0), "badan": Vector3(-12, 0, 0), "kepala": Vector3(-10, 0, 0), "lain": Vector3(0.4, 0.15, 0.8),
		"ka": Vector3(0.14, -0.36, 0.44), "ki": Vector3(-0.34, -0.2, 0.3), "bilah": Vector3(0.25, -1.0, 0.5), "kaki_ka": Vector3(0.15, 0.085, -0.16), "kaki_ki": Vector3(-0.15, 0.085, 0.2), "telapak": Vector3(6, 0, 0)})
	return Gerak.deret([[0.0, doa], [0.3, doa], [0.75, bangkit], [1.0, _jalan(0.12, t)]], u)


static func _tebas_1(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0.1, -0.26, -0.16), "pinggul_r": Vector3(2, -26, -5), "badan": Vector3(4, -30, -10), "kepala": Vector3(4, 50, 10), "lain": Vector3(0, 0, 1.0),
		"ka": Vector3(0.52, 0.34, -0.02), "ki": Vector3(-0.1, -0.1, 0.56), "bilah": Vector3(1.0, 0.95, 0.1),
		"kaki_ka": Vector3(0.36, 0.085, -0.34), "kaki_ki": Vector3(-0.24, 0.085, 0.4), "telapak": Vector3(4, 0, -0.7)})
	return Gerak.deret([[0.0, _jalan(0.12, t)], [0.75, siap], [1.0, Rangka.campur(_jalan(0.12, t), siap, 1.07)], [1.14, Rangka.tulis({
		"pinggul": Vector3(0, -0.24, 0.1), "pinggul_r": Vector3(8, 0, 0), "badan": Vector3(16, 0, 0), "kepala": Vector3(0, 2, 0),
		"ka": Vector3(0.02, 0.02, 0.76), "ki": Vector3(-0.36, -0.16, 0.1), "bilah": Vector3(0.2, 0.1, 1.0),
		"kaki_ka": Vector3(0.22, 0.13, -0.46), "kaki_ki": Vector3(-0.17, 0.085, 0.46), "telapak": Vector3(26, 0, 0)})], [1.3, _akhir_1()], [1.75, Rangka.campur(_akhir_1(), siap, -0.05)], [2.2, _akhir_1()], [3.0, _jalan(0.12, t)]], u)


static func _akhir_1() -> Array[Vector3]:
	return Rangka.tulis({
		"pinggul": Vector3(-0.05, -0.27, 0.18), "pinggul_r": Vector3(10, 34, 0), "badan": Vector3(18, 46, -6), "kepala": Vector3(0, -66, 0),
		"ka": Vector3(-0.34, -0.2, 0.56), "ki": Vector3(-0.42, -0.06, -0.26), "bilah": Vector3(-0.72, -0.25, 1.0), "lain": Vector3(0, 0.12, 0.7),
		"kaki_ka": Vector3(0.18, 0.17, -0.52), "kaki_ki": Vector3(-0.19, 0.085, 0.5), "telapak": Vector3(42, 0, -0.5)})


static func _tebas_2(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(-0.08, -0.26, -0.04), "pinggul_r": Vector3(4, 40, 0), "badan": Vector3(8, 52, -8), "kepala": Vector3(6, -78, 0),
		"ka": Vector3(-0.36, 0.06, 0.52), "ki": Vector3(-0.4, -0.2, -0.24), "bilah": Vector3(-0.7, 0.7, 0.35), "lain": Vector3(0, 0, -0.35),
		"kaki_ka": Vector3(0.2, 0.085, 0.24), "kaki_ki": Vector3(-0.26, 0.085, -0.26), "telapak": Vector3(0, 6, 0.8)})
	var akhir: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0.06, -0.24, 0.16), "pinggul_r": Vector3(6, -34, 0), "badan": Vector3(6, -46, 6), "kepala": Vector3(4, 66, 0),
		"ka": Vector3(0.5, 0.1, 0.26), "ki": Vector3(-0.12, -0.26, 0.42), "bilah": Vector3(1.0, 0.25, -0.15), "lain": Vector3(0, 0.1, 0.9),
		"kaki_ka": Vector3(0.22, 0.085, 0.5), "kaki_ki": Vector3(-0.17, 0.17, -0.46), "telapak": Vector3(0, 42, 0)})
	return Gerak.deret([[0.0, _akhir_1()], [0.7, siap], [1.0, Rangka.campur(_akhir_1(), siap, 1.08)], [1.14, Rangka.tulis({
		"pinggul": Vector3(0, -0.24, 0.12), "pinggul_r": Vector3(8, 0, 0), "badan": Vector3(16, 4, 0), "kepala": Vector3(0, 0, 0),
		"ka": Vector3(-0.06, -0.04, 0.77), "ki": Vector3(-0.4, -0.16, 0.06), "bilah": Vector3(-0.2, 0.0, 1.0),
		"kaki_ka": Vector3(0.22, 0.085, 0.46), "kaki_ki": Vector3(-0.2, 0.13, -0.42), "telapak": Vector3(0, 26, 0)})], [1.3, akhir], [2.2, akhir], [3.0, _jalan(0.12, t)]], u)


static func _tebas_3(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0.02, -0.12, -0.18), "pinggul_r": Vector3(-8, -14, 0), "badan": Vector3(-14, -20, -10), "kepala": Vector3(20, 32, 8), "lain": Vector3(1.0, 0.2, -0.4),
		"ka": Vector3(0.16, 0.44, 0.24), "bilah": Vector3(0.8, 0.9, -0.3),
		"kaki_ka": Vector3(0.24, 0.085, -0.36), "kaki_ki": Vector3(-0.16, 0.24, 0.38), "telapak": Vector3(10, -12, 0)})
	var akhir: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.4, 0.24), "pinggul_r": Vector3(20, 0, 0), "badan": Vector3(34, 0, 0), "kepala": Vector3(-30, 0, 0), "lain": Vector3(1.0, 0.1, 0),
		"ka": Vector3(-0.2, -0.3, 0.52), "bilah": Vector3(0, -0.2, 1.0),
		"kaki_ka": Vector3(0.2, 0.17, -0.5), "kaki_ki": Vector3(-0.17, 0.085, 0.58), "telapak": Vector3(44, 0, 0)})
	return Gerak.deret([[0.0, _jalan(0.12, t)], [0.75, siap], [1.0, Rangka.campur(_jalan(0.12, t), siap, 1.06)], [1.13, Rangka.tulis({
		"pinggul": Vector3(0, -0.2, 0.12), "pinggul_r": Vector3(8, 0, 0), "badan": Vector3(12, 0, 0), "kepala": Vector3(-8, 0, 0), "lain": Vector3(1.0, 0.3, 0),
		"ka": Vector3(-0.2, 0.12, 0.72), "bilah": Vector3(0, 0.7, 1.0),
		"kaki_ka": Vector3(0.22, 0.13, -0.46), "kaki_ki": Vector3(-0.17, 0.085, 0.52), "telapak": Vector3(26, 0, 0)})], [1.28, akhir], [2.2, akhir], [3.0, _jalan(0.12, t)]], u)


## Tangan kiri mencabut jarum dari dada, ditarik jauh ke belakang, lalu dilempar berkipas.
static func _jarum(u: float, t: float) -> Array[Vector3]:
	var cabut: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.1, -0.02), "pinggul_r": Vector3(2, -10, 0), "badan": Vector3(10, -14, 0), "kepala": Vector3(20, 16, 6),
		"ka": Vector3(0.3, -0.5, 0.02), "ki": Vector3(0.24, -0.16, 0.24), "bilah": Vector3(0.8, -0.8, 0.1), "lain": Vector3(0, 0, -0.5),
		"kaki_ka": Vector3(0.18, 0.085, -0.14), "kaki_ki": Vector3(-0.17, 0.085, 0.16)})
	var siap: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(-0.07, -0.18, -0.14), "pinggul_r": Vector3(0, 32, 0), "badan": Vector3(-8, 40, -8), "kepala": Vector3(12, -62, 0),
		"ka": Vector3(0.36, -0.3, 0.4), "ki": Vector3(-0.5, 0.36, -0.02), "bilah": Vector3(0.9, -0.7, 0.5), "lain": Vector3(0, 0, 0.5),
		"kaki_ka": Vector3(0.18, 0.085, 0.34), "kaki_ki": Vector3(-0.26, 0.085, -0.32), "telapak": Vector3(0, 6, 0)})
	var lepas: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0.03, -0.24, 0.18), "pinggul_r": Vector3(10, -26, 0), "badan": Vector3(20, -40, 6), "kepala": Vector3(-4, 58, 0),
		"ka": Vector3(0.56, -0.12, 0.0), "ki": Vector3(0.02, -0.02, 0.76), "bilah": Vector3(1.0, 0.1, 0.55),
		"kaki_ka": Vector3(0.18, 0.085, 0.48), "kaki_ki": Vector3(-0.2, 0.17, -0.48), "telapak": Vector3(0, 42, 0.9)})
	return Gerak.deret([[0.0, _jalan(0.12, t)], [0.4, cabut], [0.52, cabut], [0.88, siap], [1.0, Rangka.campur(cabut, siap, 1.06)], [1.24, lepas], [2.1, lepas], [3.0, _jalan(0.12, t)]], u)


## Lemparan yang sama tanpa melihat: kepalanya berpaling, dagunya terbuka, dan badannya goyah.
static func _jarum_buta(u: float, t: float) -> Array[Vector3]:
	var pose: Array[Vector3] = _jarum(u, t)
	pose[Rangka.KEPALA_R] += Vector3(sin(t * 19.0) * 8.0, 20.0 + sin(t * 13.0) * 14.0, sin(t * 23.0) * 8.0)
	pose[Rangka.BADAN_R] += Vector3(sin(t * 17.0) * 4.0, sin(t * 11.0) * 6.0, 0.0)
	pose[Rangka.LAIN] += Vector3(0.0, 0.45 + 0.15 * sin(t * 15.0), 0.3 * sin(t * 12.0))
	return pose


## Tangan yang dulu digenggam pemain terangkat sendiri dan tidak mau diam. Ia menatapnya seperti
## menatap tangan orang lain.
static func _gemetar(u: float, t: float) -> Array[Vector3]:
	var kuat: float = smoothstep(0.0, 0.1, u) * (1.0 - smoothstep(0.85, 1.0, u))
	var goyang: Vector3 = Vector3(sin(t * 47.0) + 0.6 * sin(t * 71.0), sin(t * 53.0 + 1.0), 0.7 * sin(t * 61.0 + 2.0)) * 0.022 * kuat
	return Rangka.tulis({
		"pinggul": Vector3(0, -0.12, -0.1), "pinggul_r": Vector3(-2, 8, 0), "badan": Vector3(12, 10, -3), "kepala": Vector3(28, 12, 4), "lain": Vector3(0, 0.3, 0.25 * sin(t * 43.0) * kuat),
		"ka": Vector3(0.26, -0.6, 0.04), "ki": Vector3(-0.14, -0.04, 0.46) + goyang, "bilah": Vector3(0.5, -1.0, 0.3),
		"kaki_ka": Vector3(0.18, 0.085, -0.22), "kaki_ki": Vector3(-0.17, 0.085, 0.14), "telapak": Vector3(8, 0, 0.35 * sin(t * 37.0) * kuat)})


## Lututnya jatuh, gergajinya yang menahan badannya, lalu ia bangkit dengan berat.
static func _berlutut(u: float, t: float) -> Array[Vector3]:
	var doa: Array[Vector3] = _doa(sin(t * 2.4))
	return Gerak.deret([[0.0, _jalan(0.12, t)], [0.1, doa], [0.84, doa], [1.0, _jalan(0.12, t)]], u)


## Gergaji diangkat tegak setinggi mungkin, berhenti, lalu seluruh badan jatuh bersamanya.
static func _hantam(u: float, t: float) -> Array[Vector3]:
	var angkat: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0.02, -0.24, -0.16), "pinggul_r": Vector3(-8, -16, 0), "badan": Vector3(-20, -14, 0), "kepala": Vector3(34, 26, 6), "lain": Vector3(1.0, 0.5, -0.55),
		"ka": Vector3(0.06, 0.6, 0.14), "bilah": Vector3(0.9, 0.6, -0.1),
		"kaki_ka": Vector3(0.44, 0.085, -0.26), "kaki_ki": Vector3(-0.34, 0.085, 0.34), "telapak": Vector3(4, 0, 0.0)})
	var jatuh: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.56, 0.2), "pinggul_r": Vector3(26, 0, 0), "badan": Vector3(46, 0, 0), "kepala": Vector3(-44, 0, 0), "lain": Vector3(1.0, 0.55, 0.35),
		"ka": Vector3(-0.2, 0.12, 0.5), "bilah": Vector3(0.1, 0.8, 0.6),
		"kaki_ka": Vector3(0.24, 0.17, -0.44), "kaki_ki": Vector3(-0.24, 0.085, 0.46), "telapak": Vector3(52, 0, -0.8)})
	return Gerak.deret([[0.0, _jalan(0.12, t)], [0.35, Rangka.tulis({
		"pinggul": Vector3(0, -0.3, 0.0), "pinggul_r": Vector3(12, 0, 0), "badan": Vector3(26, 0, 0), "kepala": Vector3(-4, 0, 0), "lain": Vector3(1.0, 0, 0),
		"ka": Vector3(-0.17, -0.5, 0.36), "bilah": Vector3(0.1, -0.7, 0.9), "kaki_ka": Vector3(0.26, 0.085, -0.12), "kaki_ki": Vector3(-0.26, 0.085, 0.12)})], [0.85, angkat], [1.0, angkat], [1.14, Rangka.tulis({
		"pinggul": Vector3(0, -0.2, 0.12), "pinggul_r": Vector3(12, 0, 0), "badan": Vector3(16, 0, 0), "kepala": Vector3(-10, 0, 0), "lain": Vector3(1.0, 0.6, 0),
		"ka": Vector3(-0.2, 0.14, 0.72), "bilah": Vector3(0, 0.75, 1.0),
		"kaki_ka": Vector3(0.25, 0.13, -0.34), "kaki_ki": Vector3(-0.25, 0.085, 0.36), "telapak": Vector3(30, 0, 0)})], [1.28, jatuh], [2.3, jatuh], [3.0, _jalan(0.12, t)]], u)


## Meringkuk, lalu semua lengan terbuka dan dagu porselennya jatuh.
static func _marah(u: float, t: float) -> Array[Vector3]:
	var ringkuk: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.32, -0.02), "pinggul_r": Vector3(14, 0, 0), "badan": Vector3(34, 0, 0), "kepala": Vector3(30, 0, 0),
		"ka": Vector3(-0.06, -0.34, 0.42), "ki": Vector3(0.06, -0.3, 0.42), "bilah": Vector3(0.6, -0.8, 0.5), "lain": Vector3(0, 0, -0.8),
		"kaki_ka": Vector3(0.24, 0.085, -0.1), "kaki_ki": Vector3(-0.24, 0.085, 0.12)})
	var buka: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.14, 0.04), "pinggul_r": Vector3(-4, 0, 0), "badan": Vector3(-16, 0, 0), "kepala": Vector3(8, sin(t * 21.0) * 4.0, sin(t * 17.0) * 5.0), "lain": Vector3(0, 0.62, 1.0),
		"ka": Vector3(0.62, -0.3, 0.24), "ki": Vector3(-0.62, -0.06, 0.3), "bilah": Vector3(1.0, -0.42, 0.3),
		"kaki_ka": Vector3(0.3, 0.085, -0.08), "kaki_ki": Vector3(-0.3, 0.085, 0.14)})
	return Gerak.deret([[0.0, _jalan(0.12, t)], [0.35, ringkuk], [0.5, ringkuk], [0.68, buka], [1.0, buka]], u)


static func _limbung(t: float) -> Array[Vector3]:
	return Rangka.tulis({
		"pinggul": Vector3(sin(t * 3.0) * 0.04, -0.2, -0.16), "pinggul_r": Vector3(-10, 10 + sin(t * 2.5) * 6.0, 4), "badan": Vector3(-20 + sin(t * 3.6) * 4.0, 16, 8 + sin(t * 3.0) * 6.0), "kepala": Vector3(-18, -14, 16 + sin(t * 4.2) * 8.0), "lain": Vector3(0, 0.45, 0.6 + sin(t * 3.4) * 0.5),
		"ka": Vector3(0.5, -0.36, 0.0), "ki": Vector3(-0.36, 0.16, 0.36), "bilah": Vector3(0.7, -0.9, 0.1),
		"kaki_ka": Vector3(0.24, 0.085, -0.42), "kaki_ki": Vector3(-0.2, 0.085, 0.16), "telapak": Vector3(14, -10, 0)})
