extends RefCounted
## Si Penggali: pencuri mayat tua yang sopan. Mantel berlapis, topi lebar yang melorot,
## sekop di punggung, dan nampan tiga toples besar di tangan kiri. Tidak bertarung.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 0.95, "paha_x": 0.1, "paha_y": -0.03, "paha": 0.45, "betis": 0.42, "mata_kaki": 0.085,
	"pinggang": 0.09, "bahu_x": 0.19, "bahu_y": 0.39, "leher": Vector3(0.0, 0.515, -0.095), "lengan": 0.31, "hasta": 0.29, "genggam": 0.08,
}
const TINGGI: float = 1.78
const NYALA: float = 1.0
const PANJANG_SENJATA: float = 0.5
const PAPAN: Array = [["diam", 0.0, 180.0], ["tawar", 0.3, 222.0], ["tawar", 1.0, 205.0], ["jalan", 0.0, 98.0], ["datang", 0.1, 206.0], ["datang", 0.6, 185.0], ["limbung", 0.0, 160.0], ["tawar", 1.0, 112.0]]

## Kepala dan topinya dibesarkan dari pangkal leher, dan kulitnya menyala sedikit sendiri
## supaya wajahnya tidak hilang di bawah topi pada layar permainan.
const BESAR: float = 1.17
const PUSAT: Vector3 = Vector3(0, -0.075, 0.0)
const S_WAJAH: float = 14.0
const S_MANTEL: float = 15.0
## Semua warna beralpha 0 kecuali toples dan mata kaca, karena NYALA 1.
const KULIT: Color = Color(1.0, 0.97, 0.93, 0.0)
const WOL: Color = Color(1.34, 1.3, 1.22, 0.0)
const TOPI: Color = Color(0.62, 0.72, 0.84, 0.0)
## Mantel bahunya dari kain lain, hijau kusam, supaya lepas dari mantel dan topinya.
const BAHU: Color = Color(0.7, 2.0, 1.5, 0.0)
const LAPIS_DALAM: Color = Color(0.25, 0.045, 0.045, 0.0)
const SARUNG: Color = Color(0.23, 0.17, 0.13, 0.0)
const KULIT_SAPI: Color = Color(0.3, 0.2, 0.13, 0.0)
const BOT: Color = Color(0.34, 0.25, 0.19, 0.0)
const BESI: Color = Color(0.4, 0.4, 0.43, 0.0)
const PERAK: Color = Color(0.56, 0.5, 0.4, 0.0)
const KUNINGAN: Color = Color(0.62, 0.45, 0.18, 0.0)
const TALI: Color = Color(0.52, 0.42, 0.27, 0.0)


static func buat() -> Dictionary:
	return {
		"panggul": _panggul(), "dada": _dada(), "kepala": Rangka.besarkan(_kepala(), Vector3.ONE * BESAR, PUSAT, 0.34), "rahang": Rangka.besarkan(_rahang(), Vector3.ONE * BESAR, PUSAT + Vector3(0, 0.012, 0), 0.34),
		"lengan_ka": _lengan(1.0), "lengan_ki": _lengan(-1.0), "hasta_ka": _hasta(1.0), "hasta_ki": _hasta(-1.0),
		"tangan_ka": Rangka.besarkan(_tangan(1.0, [[8.0, 12.0, 10.0], [22.0, 26.0, 16.0], [30.0, 32.0, 20.0], [34.0, 34.0, 20.0]], [18.0, 22.0], 35.0), Vector3.ONE * 1.14),
		"tangan_ki": _tangan(-1.0, [[1.0, 3.0, 3.0], [0.0, 3.0, 3.0], [0.0, 3.0, 3.0], [1.0, 4.0, 4.0]], [], 0.0),
		"paha_ka": _paha(), "paha_ki": _paha(), "betis_ka": _betis(), "betis_ki": _betis(), "telapak_ka": Rangka.besarkan(_telapak(1.0), Vector3(1.18, 1.1, 1.18), Vector3(0, -0.085, 0)), "telapak_ki": Rangka.besarkan(_telapak(-1.0), Vector3(1.18, 1.1, 1.18), Vector3(0, -0.085, 0)),
		"mantel": _mantel(), "kunci": _kunci(), "sekop": _sekop(), "nampan": _nampan(),
	}


static func gantung() -> Dictionary:
	return {
		"mantel": {"pada": "panggul", "di": Vector3.ZERO, "ikut": 0.35, "ayun": 0.5},
		"kunci": {"pada": "panggul", "di": Vector3(0.115, 0.045, -0.168), "ikut": 0.0, "ayun": 1.6},
		"sekop": {"pada": "dada", "di": Vector3(0.02, 0.2, 0.225), "ikut": 1.0, "ayun": 0.12},
		"nampan": {"pada": "tangan_ki", "di": Vector3(0.0, -0.196, -0.0175), "ikut": 0.0, "ayun": 0.12, "tanpa_bayangan": true, "lampu": [Vector3(0.02, 0.2, -0.12), Color("ffc070"), 1.3, 2.0]},
	}


# --- Alat bentuk ------------------------------------------------------------------

## Kain bertebal dari jala titik. Baris pertama di atas. lipat: pengali terang tiap kolom.
## mulai_dalam: baris pertama yang sisi dalamnya ikut digambar, sisanya tidak terlihat.
static func _kain(a: Adonan, baris: Array[PackedVector3Array], tebal: float, terang: Array, lipat: Array = [], lingkar: bool = false, acuan: Vector3 = Vector3.ZERO, dalam: float = 0.45, mulai_dalam: int = 0) -> void:
	var nb: int = baris.size()
	var nk: int = baris[0].size()
	var d: Array[PackedVector3Array] = []
	var arah: Array[PackedVector3Array] = []
	for r: int in nb:
		var tengah: Vector3 = Vector3.ZERO
		for p: Vector3 in baris[r]:
			tengah += p / float(nk)
		var isi: PackedVector3Array = PackedVector3Array()
		var ar: PackedVector3Array = PackedVector3Array()
		for k: int in nk:
			var kl: int = (k + nk - 1) % nk if lingkar else maxi(k - 1, 0)
			var kr: int = (k + 1) % nk if lingkar else mini(k + 1, nk - 1)
			var n: Vector3 = (baris[r][kr] - baris[r][kl]).cross(baris[mini(r + 1, nb - 1)][k] - baris[maxi(r - 1, 0)][k]).normalized()
			if n.dot(acuan if acuan != Vector3.ZERO else baris[r][k] - tengah) < 0.0:
				n = -n
			ar.append(n)
			isi.append(baris[r][k] - n * tebal)
		d.append(isi)
		arah.append(ar)
	var warna: Callable = func(r: int, k: int, kali: float) -> Color:
		return a._redup(float(terang[r]) * (float(lipat[k % lipat.size()]) if not lipat.is_empty() else 1.0) * kali)
	var kolom: int = nk if lingkar else nk - 1
	for r: int in nb - 1:
		for k: int in kolom:
			var l: int = (k + 1) % nk
			var n: Vector3 = arah[r][k] + arah[r][l] + arah[r + 1][k] + arah[r + 1][l]
			a.segiempat(baris[r][k], baris[r][l], baris[r + 1][l], baris[r + 1][k], n, warna.call(r, k, 1.0), warna.call(r, l, 1.0), warna.call(r + 1, l, 1.0), warna.call(r + 1, k, 1.0))
			if r >= mulai_dalam:
				a.segiempat(d[r][k], d[r][l], d[r + 1][l], d[r + 1][k], -n, warna.call(r, k, dalam), warna.call(r, l, dalam), warna.call(r + 1, l, dalam), warna.call(r + 1, k, dalam))
	for k: int in kolom:
		var l: int = (k + 1) % nk
		for r: int in ([0, nb - 1] if mulai_dalam == 0 else [nb - 1]):
			var keluar: Vector3 = baris[r][k] - baris[1 if r == 0 else nb - 2][k]
			a.segiempat(baris[r][k], baris[r][l], d[r][l], d[r][k], keluar, warna.call(r, k, 1.15), warna.call(r, l, 1.15), warna.call(r, l, 0.8), warna.call(r, k, 0.8))
	if not lingkar:
		for r: int in nb - 1:
			for k: int in [0, nk - 1]:
				a.segiempat(baris[r][k], baris[r + 1][k], d[r + 1][k], d[r][k], baris[r][k] - baris[r][1 if k == 0 else nk - 2], warna.call(r, k, 1.2), warna.call(r + 1, k, 1.2), warna.call(r + 1, k, 0.85), warna.call(r, k, 0.85))


## Satu baris kain yang melingkari badan dari sisi kiri depan lewat punggung ke kanan
## depan. celah: setengah lebar bukaan depan dalam derajat. kerut: naik turun jari-jari.
static func _selubung(y: float, rx: float, rz: float, cz: float, celah: float, n: int, kerut: float = 0.0, gerigi: Array = []) -> PackedVector3Array:
	var r: PackedVector3Array = PackedVector3Array()
	for k: int in n:
		var s: float = lerpf(-PI + deg_to_rad(celah), PI - deg_to_rad(celah), float(k) / float(n - 1))
		var j: float = 1.0 + (kerut if k % 2 == 0 else -kerut)
		r.append(Vector3(sin(s) * rx * j, y + (float(gerigi[k % gerigi.size()]) if not gerigi.is_empty() else 0.0), cz + cos(s) * rz * j))
	return r


## Gambar mantel: keliling badan ke samping, tinggi badan ke bawah. Sambungannya di depan.
static func _uv_mantel(y0: float, v0: float, y1: float, v1: float, ulang: float) -> Callable:
	return func(p: Vector3, _n: Vector3) -> Vector3:
		return Vector3(atan2(p.x, p.z) / TAU * ulang + 0.3, clampf(lerpf(v0, v1, (p.y - y0) / (y1 - y0)), 0.01, 0.99), S_MANTEL)


## Untuk lengan dan topi: bagian atas gambar mantel saja, tanpa lumpur.
static func _uv_wol(p: Vector3, n: Vector3) -> Vector3:
	return Vector3(0.2 + pingpong((p.z if absf(n.x) > 0.6 else p.x) * 2.2 + 0.3, 0.74), 0.02 + pingpong(p.y * 1.1 if absf(n.y) < 0.8 else p.z * 1.1, 0.31), S_MANTEL)


## Kulit polos untuk tangan, diambil dari tepi gambar wajah.
static func _uv_kulit(p: Vector3, _n: Vector3) -> Vector3:
	return Vector3(0.012 + pingpong((p.x + p.z) * 1.6, 0.07), 0.4 + pingpong(p.y * 2.2, 0.55), S_WAJAH)


const SUDUT_UV: Array = [[0.0, 0.0], [9.0, 0.11], [22.0, 0.235], [36.0, 0.33], [53.0, 0.41], [73.0, 0.46], [110.0, 0.5], [181.0, 0.5]]

## Wajah dibentang mengelilingi kepala. Bagian depan diberi tempat lebih lebar.
static func _uv_wajah(p: Vector3, _n: Vector3) -> Vector3:
	var s: float = rad_to_deg(atan2(absf(p.x), -p.z))
	var u: float = 0.0
	for i: int in SUDUT_UV.size() - 1:
		if s >= float(SUDUT_UV[i][0]):
			u = remap(minf(s, float(SUDUT_UV[i + 1][0])), float(SUDUT_UV[i][0]), float(SUDUT_UV[i + 1][0]), float(SUDUT_UV[i][1]), float(SUDUT_UV[i + 1][1]))
	return Vector3(clampf(0.5 + u * signf(p.x), 0.006, 0.994), clampf((0.085 - p.y) / 0.2, 0.006, 0.994), S_WAJAH)


static func _wol(a: Adonan, w: Color = WOL) -> void:
	a.pakai(int(S_MANTEL), w, 1.0)
	a.uv_khusus = _uv_wol


static func _polos(a: Adonan, w: Color, skala: float = 5.0) -> void:
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, w, skala)


static func _linen(a: Adonan, w: Color) -> void:
	# Separuh kanan sel KAIN, yang tidak kena darah.
	a.pakai(Adonan.Sel.KAIN, w, 1.0)
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3:
		return Vector3(0.65 + pingpong((p.z if absf(n.x) > 0.6 else p.x) * 2.0 + 0.1, 0.25), pingpong(p.y * 2.6 + 0.3, 1.0), float(Adonan.Sel.KAIN))


## Sabuk atau tali pipih yang mengikuti deretan titik. lebar searah sumbu.
static func _pita(a: Adonan, titik: Array[Vector3], pusat: Vector3, lebar: Vector3, tebal: float) -> void:
	var atas: PackedVector3Array = PackedVector3Array()
	var bawah: PackedVector3Array = PackedVector3Array()
	for p: Vector3 in titik:
		var n: Vector3 = Vector3(p.x - pusat.x, 0, p.z - pusat.z).normalized()
		atas.append(p + lebar * 0.5 + n * tebal)
		bawah.append(p - lebar * 0.5 + n * tebal)
	_kain(a, [atas, bawah], tebal * 1.6, [1.1, 0.85], [], false, Vector3.ZERO, 0.45, 9)


# --- Badan ------------------------------------------------------------------------

static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Celana di balik mantel.
	_linen(a, Color(0.34, 0.31, 0.28, 0.0))
	a.sambung([Adonan.cincin(Vector3(0, 0.14, 0), Vector3.UP, 0.15, 0.105, 8), Adonan.cincin(Vector3(0, 0.0, 0), Vector3.UP, 0.165, 0.12, 8), Adonan.cincin(Vector3(0, -0.12, 0), Vector3.UP, 0.15, 0.11, 8)], [0.7, 0.8, 0.5], false)
	# Sabuk di luar mantel, sedikit miring, dengan gesper.
	_polos(a, KULIT_SAPI)
	var c: Array[PackedVector3Array] = []
	for y: float in [0.075, 0.03]:
		var r: PackedVector3Array = Adonan.cincin(Vector3(0, y, 0.0), Vector3.UP, 0.212, 0.17, 10)
		for i: int in r.size():
			r[i].y -= r[i].x * 0.12
		c.append(r)
	_kain(a, c, 0.012, [1.15, 0.9], [], true, Vector3.ZERO, 0.45, 9)
	_polos(a, KUNINGAN)
	for s: Array in [[Vector3(0, 0.026, 0), Vector3(0.052, 0.009, 0.012)], [Vector3(0, -0.026, 0), Vector3(0.052, 0.009, 0.012)], [Vector3(0.024, 0, 0), Vector3(0.009, 0.05, 0.012)], [Vector3(-0.024, 0, 0), Vector3(0.009, 0.05, 0.012)]]:
		a.balok(Vector3(-0.012, 0.054, -0.178) + s[0], s[1])
	# Kantong kulit di pinggul kiri.
	_polos(a, Color(0.36, 0.25, 0.16, 0.0))
	a.sambung([Adonan.cincin(Vector3(-0.175, 0.05, -0.115), Vector3.UP, 0.04, 0.026, 6), Adonan.cincin(Vector3(-0.185, -0.015, -0.125), Vector3.UP, 0.056, 0.038, 6), Adonan.cincin(Vector3(-0.185, -0.075, -0.125), Vector3.UP, 0.05, 0.034, 6), Adonan.cincin(Vector3(-0.183, -0.1, -0.12), Vector3.UP, 0.026, 0.018, 6)], [0.7, 1.05, 0.9, 0.6])
	a.balok(Vector3(-0.188, 0.018, -0.158), Vector3(0.075, 0.05, 0.012), Basis(Vector3.UP, 0.85))
	return a.jadi()


## Rok mantel, dipisah dari panggul supaya bisa berayun.
static func _mantel() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(int(S_MANTEL), WOL, 1.0)
	a.uv_khusus = _uv_mantel(0.13, 0.3, -0.78, 1.0, 2.0)
	var lipat: Array = [1.1, 0.74]
	var gerigi: Array = [0.0, 0.035, -0.02, 0.05, 0.01, -0.03, 0.03, 0.0, 0.06, -0.015, 0.02, -0.035, 0.045, 0.0, 0.025]
	_kain(a, [
		_selubung(0.13, 0.186, 0.14, 0.0, 12.0, 13), _selubung(0.03, 0.2, 0.156, 0.0, 11.0, 13, 0.01), _selubung(-0.2, 0.262, 0.22, 0.01, 12.0, 13, 0.045),
		_selubung(-0.48, 0.325, 0.29, 0.015, 15.0, 13, 0.075), _selubung(-0.77, 0.385, 0.35, 0.03, 19.0, 13, 0.095, gerigi)], 0.014, [0.85, 0.8, 1.0, 1.0, 0.95], lipat)
	# Tutup saku di kedua sisi.
	_wol(a, Color(1.15, 1.12, 1.1, 0.0))
	for s: float in [-1.0, 1.0]:
		a.balok(Vector3(0.262 * s, -0.13, -0.075), Vector3(0.018, 0.075, 0.13), Basis(Vector3.UP, 0.42 * s) * Basis(Vector3.BACK, 0.2 * s))
		_polos(a, KUNINGAN)
		a.balok(Vector3(0.278 * s, -0.142, -0.08), Vector3(0.014, 0.016, 0.016), Basis(Vector3.UP, 0.42 * s))
		_wol(a, Color(1.15, 1.12, 1.1, 0.0))
	return a.jadi()


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Rompi di dalam: bergaris dan berkancing.
	_linen(a, Color(0.46, 0.4, 0.27, 0.0))
	a.sambung([
		Adonan.cincin(Vector3(0, -0.08, 0.0), Vector3.UP, 0.155, 0.115, 8), Adonan.cincin(Vector3(0, 0.06, -0.002), Vector3.UP, 0.15, 0.118, 8), Adonan.cincin(Vector3(0, 0.2, 0.0), Vector3.UP, 0.165, 0.128, 8),
		Adonan.cincin(Vector3(0, 0.33, 0.0), Vector3.UP, 0.165, 0.11, 8), Adonan.cincin(Vector3(0, 0.42, -0.02), Vector3.UP, 0.075, 0.062, 8)], [0.7, 0.95, 1.0, 0.85, 0.6], false)
	_polos(a, KUNINGAN)
	for i: int in 4:
		var kc: Vector3 = Vector3(0.012, 0.03 + float(i) * 0.062, -0.13 - sin(float(i) * 0.9) * 0.006)
		a.segiempat(kc + Vector3(0, 0.011, 0), kc + Vector3(0.011, 0, 0), kc - Vector3(0, 0.011, 0), kc - Vector3(0.011, 0, 0), Vector3.FORWARD)
	# Mantel badan: terbuka di depan, bongkok di punggung.
	a.pakai(int(S_MANTEL), WOL, 1.0)
	a.uv_khusus = _uv_mantel(0.46, 0.02, -0.08, 0.33, 3.0)
	_kain(a, [
		_selubung(0.43, 0.09, 0.08, -0.02, 34.0, 11), _selubung(0.395, 0.17, 0.11, 0.005, 30.0, 11), _selubung(0.34, 0.205, 0.145, 0.02, 24.0, 11), _selubung(0.22, 0.2, 0.17, 0.025, 20.0, 11, 0.015),
		_selubung(0.06, 0.186, 0.152, 0.01, 18.0, 11, 0.025), _selubung(-0.05, 0.2, 0.152, 0.0, 18.0, 11, 0.02)], 0.014, [0.8, 0.95, 1.0, 1.0, 0.85, 0.7], [1.05, 0.88], false, Vector3.ZERO, 0.45, 9)
	# Kelepak lebar di tepi bukaan.
	_wol(a, Color(1.25, 1.2, 1.15, 0.0))
	for s: float in [-1.0, 1.0]:
		a.pelat(PackedVector3Array([Vector3(0.045 * s, 0.43, -0.092), Vector3(0.1 * s, 0.4, -0.108), Vector3(0.128 * s, 0.27, -0.142), Vector3(0.068 * s, 0.09, -0.156), Vector3(0.05 * s, 0.09, -0.156)]), Vector3(0.004 * s, 0.0, -0.013))
	# Mantel bahu, lapisan paling luar.
	a.pakai(int(S_MANTEL), BAHU, 1.0)
	a.uv_khusus = _uv_mantel(0.46, 0.02, 0.12, 0.33, 3.0)
	var gerigi: Array = [0.02, -0.012, 0.012, -0.02, 0.018, -0.005, 0.0, -0.02, 0.022, -0.012, 0.008]
	_kain(a, [
		_selubung(0.452, 0.092, 0.088, -0.02, 40.0, 11), _selubung(0.42, 0.18, 0.125, 0.005, 36.0, 11), _selubung(0.36, 0.25, 0.17, 0.02, 33.0, 11, 0.01),
		_selubung(0.25, 0.283, 0.205, 0.03, 32.0, 11, 0.035), _selubung(0.155, 0.296, 0.222, 0.035, 33.0, 11, 0.055, gerigi)], 0.013, [0.8, 1.05, 1.2, 1.0, 1.7], [1.15, 0.72], false, Vector3.ZERO, 0.45, 3)
	# Kerah lebar yang rebah keluar, jauh dari tepi topi. Lapisan dalamnya merah tua.
	a.pakai(int(S_MANTEL), Color(1.35, 1.3, 1.25, 0.0), 1.0)
	a.uv_khusus = _uv_mantel(0.62, 0.02, 0.4, 0.3, 2.0)
	var gk: Array = [-0.045, -0.012, 0.0, 0.004, 0.006, 0.004, 0.0, -0.012, -0.045]
	_kain(a, [_selubung(0.468, 0.152, 0.142, 0.012, 58.0, 9, 0.0, gk), _selubung(0.448, 0.126, 0.118, -0.002, 52.0, 9), _selubung(0.42, 0.1, 0.092, -0.015, 44.0, 9)], 0.016, [1.2, 0.95, 0.6], [], false, Vector3.ZERO, 0.3)
	_polos(a, Color(0.21, 0.035, 0.035, 0.0))
	_kain(a, [_selubung(0.474, 0.155, 0.145, 0.012, 58.0, 9, 0.0, gk), _selubung(0.46, 0.148, 0.139, 0.01, 57.0, 9, 0.0, gk)], 0.024, [1.15, 0.8])
	# Leher berurat.
	a.pakai(int(S_WAJAH), Color(0.8, 0.74, 0.7, 0.0), 1.0)
	a.uv_khusus = _uv_kulit
	a.batang(Vector3(0, 0.37, -0.02), Vector3(0, 0.54, -0.086), [[0.0, 0.07], [0.5, 0.059], [1.0, 0.062]], 7, [0.6, 0.95, 0.7])
	# Urat leher orang tua: dua tali yang menegang dari rahang ke selangka.
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0.022 * s, 0.39, -0.088), Vector3(0.042 * s, 0.525, -0.128), [[0.0, 0.01], [0.5, 0.008], [1.0, 0.011]], 4, [0.7, 1.05, 0.8])
	# Kain penutup mulut yang ditarik turun ke leher.
	_linen(a, Color(0.56, 0.5, 0.43, 0.0))
	var k: Array[PackedVector3Array] = []
	for s: Array in [[0.482, 0.06, 0.058, -0.054], [0.468, 0.086, 0.086, -0.05], [0.43, 0.095, 0.102, -0.04], [0.395, 0.082, 0.09, -0.034]]:
		var r: PackedVector3Array = Adonan.cincin(Vector3(0, float(s[0]), float(s[3])), Vector3.UP, float(s[1]), float(s[2]), 8)
		for i: int in r.size():
			# Depannya menggantung lebih rendah, dan lipatannya tidak rata.
			r[i].y -= maxf(0.0, -r[i].z - 0.05) * 0.5 + (0.008 if i % 2 == 0 else 0.0)
		k.append(r)
	_kain(a, k, 0.01, [0.5, 1.1, 0.9, 0.5], [1.1, 0.8], true, Vector3.ZERO, 0.45, 9)
	a.pelat(PackedVector3Array([Vector3(-0.05, 0.4, -0.12), Vector3(0.056, 0.402, -0.118), Vector3(0.026, 0.33, -0.142), Vector3(-0.008, 0.275, -0.15), Vector3(-0.032, 0.34, -0.142)]), Vector3(0.0, 0.004, -0.012))
	# Tali kulit penyandang sekop, menyilang di dada.
	_polos(a, KULIT_SAPI)
	_pita(a, [Vector3(-0.19, -0.02, 0.05), Vector3(-0.165, 0.03, -0.09), Vector3(-0.09, 0.1, -0.15), Vector3(0.0, 0.19, -0.152), Vector3(0.09, 0.29, -0.142), Vector3(0.15, 0.37, -0.1)], Vector3(0, 0, 0), Vector3(-0.02, 0.026, 0), 0.007)
	return a.jadi()


# --- Kepala -----------------------------------------------------------------------

## Separuh kanan wajah dalam sentimeter: baris dari dahi ke mulut, kolom dari tengah ke telinga.
const WAJAH: Array = [
	[Vector3(0, 9.4, -8.6), Vector3(1.7, 9.4, -8.5), Vector3(3.5, 9.4, -7.9), Vector3(5.1, 9.4, -6.6), Vector3(6.2, 9.4, -4.6), Vector3(6.8, 9.4, -2.0), Vector3(7.0, 9.4, 1.2)],
	[Vector3(0, 7.2, -9.3), Vector3(1.6, 7.2, -9.2), Vector3(3.4, 7.3, -8.6), Vector3(5.1, 7.2, -7.1), Vector3(6.2, 7.0, -4.8), Vector3(6.8, 7.0, -2.0), Vector3(7.1, 7.0, 1.2)],
	[Vector3(0, 4.9, -9.7), Vector3(1.5, 5.0, -10.1), Vector3(3.4, 5.3, -9.7), Vector3(5.3, 4.9, -7.8), Vector3(6.2, 4.6, -5.0), Vector3(6.5, 4.6, -2.0), Vector3(7.0, 4.6, 1.2)],
	[Vector3(0, 3.0, -9.5), Vector3(1.3, 3.0, -8.3), Vector3(3.2, 3.2, -7.7), Vector3(5.0, 2.9, -6.9), Vector3(6.2, 2.9, -4.9), Vector3(6.4, 2.6, -2.0), Vector3(6.9, 2.6, 1.2)],
	[Vector3(0, 1.0, -11.2), Vector3(1.2, 1.1, -8.9), Vector3(3.0, 1.0, -8.4), Vector3(5.1, 1.0, -7.9), Vector3(6.7, 1.0, -5.2), Vector3(6.7, 0.6, -2.0), Vector3(6.9, 0.4, 1.2)],
	[Vector3(0, -1.1, -13.0), Vector3(1.4, -1.5, -10.3), Vector3(2.8, -1.0, -8.8), Vector3(4.8, -0.7, -7.6), Vector3(6.2, -0.9, -4.9), Vector3(6.3, -1.2, -1.8), Vector3(6.7, -1.4, 1.2)],
	[Vector3(0, -2.7, -10.5), Vector3(1.5, -2.6, -9.8), Vector3(2.9, -2.6, -8.7), Vector3(4.1, -2.9, -6.7), Vector3(5.3, -3.2, -4.1), Vector3(5.9, -3.4, -1.4), Vector3(6.3, -3.4, 1.0)],
	[Vector3(0, -4.85, -10.2), Vector3(1.6, -4.8, -9.8), Vector3(3.0, -4.2, -8.3), Vector3(4.0, -4.9, -6.2), Vector3(5.0, -5.4, -3.8), Vector3(5.7, -5.6, -1.1), Vector3(6.0, -5.4, 0.8)],
]
## Pipi dan garis rahang di samping dagu, dari kolom 2 ke telinga.
const PIPI: Array = [
	[Vector3(3.0, -4.2, -8.3), Vector3(4.0, -4.9, -6.2), Vector3(5.0, -5.4, -3.8), Vector3(5.7, -5.6, -1.1), Vector3(6.0, -5.4, 0.8)],
	[Vector3(3.05, -7.2, -7.7), Vector3(4.0, -7.2, -5.6), Vector3(4.9, -7.0, -3.2), Vector3(5.5, -6.8, -0.6), Vector3(5.4, -6.4, 1.0)],
	[Vector3(2.7, -9.6, -7.4), Vector3(3.6, -9.1, -5.0), Vector3(4.4, -8.4, -2.4), Vector3(4.7, -7.6, 0.0), Vector3(4.4, -7.0, 1.2)],
]


static func _cm(v: Vector3, s: float) -> Vector3:
	return Vector3(v.x * s, v.y, v.z) * 0.01


static func _jala_wajah(a: Adonan, tabel: Array, s: float, geser: Vector3 = Vector3.ZERO) -> void:
	for r: int in tabel.size() - 1:
		for k: int in (tabel[r] as Array).size() - 1:
			var p: Array[Vector3] = [_cm(tabel[r][k], s), _cm(tabel[r][k + 1], s), _cm(tabel[r + 1][k + 1], s), _cm(tabel[r + 1][k], s)]
			var c: Vector3 = (p[0] + p[1] + p[2] + p[3]) * 0.25
			a.segiempat(p[0] - geser, p[1] - geser, p[2] - geser, p[3] - geser, c - Vector3(0, c.y, 0.01))


static func _kepala() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(int(S_WAJAH), KULIT, 1.0)
	a.uv_khusus = _uv_wajah
	for s: float in [-1.0, 1.0]:
		_jala_wajah(a, WAJAH, s)
		_jala_wajah(a, PIPI, s)
		# Telinga orang tua yang panjang.
		a.uv_khusus = _uv_kulit
		a.warna = Color(0.95, 0.82, 0.74, 0.0)
		a.pelat(PackedVector3Array([Vector3(0.069 * s, 0.045, 0.006), Vector3(0.084 * s, 0.05, 0.022), Vector3(0.088 * s, 0.03, 0.03), Vector3(0.078 * s, -0.005, 0.022), Vector3(0.069 * s, -0.03, 0.01), Vector3(0.066 * s, -0.012, 0.0)]), Vector3(0.009 * s, 0, 0.004))
		a.warna = KULIT
		a.uv_khusus = _uv_wajah
	# Rongga mulut dan gigi atas yang kuning, terlihat saat rahangnya turun.
	_polos(a, Color(0.07, 0.03, 0.03, 0.0))
	a.balok(Vector3(0, -0.058, -0.047), Vector3(0.054, 0.056, 0.05))
	_gigi(a, -0.0425, -0.0555, -0.0935, Vector3.ZERO)
	# Mata kaca kuning di sebelah kiri.
	_polos(a, Color(1.0, 0.72, 0.14, 0.95))
	a.sambung([Adonan.cincin(Vector3(-0.0315, 0.0305, -0.0755), Vector3.FORWARD, 0.0165, 0.0135, 7, Vector3.UP), Adonan.cincin(Vector3(-0.0312, 0.0305, -0.0852), Vector3.FORWARD, 0.0125, 0.0102, 7, Vector3.UP)], [0.55, 1.0])
	_polos(a, Color(0.08, 0.05, 0.03, 0.0))
	a.segiempat(Vector3(-0.0332, 0.0375, -0.0857), Vector3(-0.0286, 0.0375, -0.0857), Vector3(-0.0286, 0.0235, -0.0857), Vector3(-0.0332, 0.0235, -0.0857), Vector3.FORWARD)
	# Rambut kelabu tipis yang jatuh dari bawah topi, dari pelipis ke belakang.
	_polos(a, Color(0.47, 0.44, 0.4, 0.0), 9.0)
	_kain(a, [
		_selubung(0.085, 0.07, 0.082, 0.004, 76.0, 10), _selubung(0.0, 0.079, 0.09, 0.008, 72.0, 10, 0.03),
		_selubung(-0.07, 0.086, 0.094, 0.012, 74.0, 10, 0.05, [0.045, 0.0, -0.035, 0.012, -0.03, 0.01, -0.04, 0.004, -0.02, 0.03])], 0.006, [0.45, 0.95, 1.1], [1.15, 0.6], false, Vector3.ZERO, 0.5, 1)
	_topi(a)
	return a.jadi()


static func _topi(a: Adonan) -> void:
	_wol(a, TOPI)
	# Mahkota topi yang sudah lemas dan rebah ke belakang.
	var c: Array[PackedVector3Array] = []
	for s: Array in [[0.076, 0.0, 0.0, 0.083, 0.104], [0.12, 0.0, 0.004, 0.08, 0.1], [0.175, 0.008, 0.014, 0.071, 0.088], [0.215, 0.02, 0.034, 0.055, 0.068], [0.226, 0.034, 0.055, 0.026, 0.032]]:
		var r: PackedVector3Array = Adonan.cincin(Vector3(float(s[1]), float(s[0]), float(s[2])), Vector3.UP, float(s[3]), float(s[4]), 8)
		for i: int in r.size():
			r[i].y += (r[i].z - float(s[2])) * -0.1
		c.append(r)
	# Lekukan di depan mahkota.
	c[3][0].z += 0.02
	c[3][7].z += 0.016
	a.sambung(c, [0.6, 0.95, 1.05, 1.1, 0.9])
	_polos(a, Color(0.17, 0.12, 0.1, 0.0))
	a.sambung([Adonan.cincin(Vector3(0, 0.084, 0.001), Vector3.UP, 0.0865, 0.108, 8), Adonan.cincin(Vector3(0, 0.108, 0.003), Vector3.UP, 0.085, 0.106, 8)], [0.8, 1.1], false)
	# Tepi lebar: depan terangkat supaya wajahnya terlihat, samping dan belakang melorot.
	_wol(a, TOPI)
	var dalam: PackedVector3Array = PackedVector3Array()
	var tengah: PackedVector3Array = PackedVector3Array()
	var luar: PackedVector3Array = PackedVector3Array()
	var turun: Array = [0.042, 0.008, -0.055, -0.066, -0.034, 0.014, 0.02, -0.024, -0.058, -0.066, -0.002, 0.046]
	for i: int in 12:
		var s: float = TAU * (float(i) + 0.5) / 12.0
		var x: float = sin(s)
		var z: float = -cos(s)
		dalam.append(Vector3(x * 0.068, 0.082, z * 0.088))
		tengah.append(Vector3(x * 0.14, 0.084 + float(turun[i]) * 0.32, z * 0.152 + 0.004))
		luar.append(Vector3(x * (0.215 if i % 3 else 0.202), 0.08 + float(turun[i]), z * (0.2 if z < 0.0 else 0.228) + 0.004))
	_kain(a, [dalam, tengah, luar], 0.009, [0.75, 1.0, 1.7], [1.0, 0.86], true, Vector3.UP, 0.5)


## Empat gigi depan yang kuning, satu di antaranya emas. Hanya sisi depannya.
static func _gigi(a: Adonan, atas: float, bawah: float, z: float, geser: Vector3) -> void:
	for i: int in 4:
		var x: float = (float(i) - 1.5) * 0.0098
		var m: float = z + absf(x) * 0.45
		_polos(a, Color(0.5, 0.41, 0.24, 0.0) if i != 1 or z > -0.09 else Color(0.7, 0.48, 0.12, 0.0))
		a.segiempat(Vector3(x - 0.0043, atas, m) - geser, Vector3(x + 0.0043, atas, m) - geser, Vector3(x + 0.0036, bawah, m) - geser, Vector3(x - 0.0036, bawah, m) - geser, Vector3.FORWARD)


static func _rahang() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var g: Vector3 = Vector3(0, -0.012, 0)
	a.pakai(int(S_WAJAH), KULIT, 1.0)
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3:
		return _uv_wajah(p + g, n)
	var dagu: Array = [
		[Vector3(0, -4.7, -8.6), Vector3(1.6, -4.6, -8.3), Vector3(2.9, -4.2, -7.2)],
		[Vector3(0, -4.95, -10.0), Vector3(1.6, -4.85, -9.6), Vector3(3.05, -4.25, -8.05)],
		[Vector3(0, -6.0, -9.9), Vector3(1.6, -6.0, -9.5), Vector3(3.1, -6.0, -7.8)],
		[Vector3(0, -7.2, -9.3), Vector3(1.6, -7.2, -9.0), Vector3(3.1, -7.3, -7.55)],
		[Vector3(0, -9.5, -10.4), Vector3(1.6, -9.5, -9.9), Vector3(2.85, -9.4, -7.7)],
		[Vector3(0, -10.4, -9.4), Vector3(1.5, -10.3, -8.9), Vector3(2.7, -9.9, -7.0)],
		[Vector3(0, -8.6, -3.6), Vector3(1.6, -8.6, -3.6), Vector3(2.6, -8.6, -3.2)],
	]
	for s: float in [-1.0, 1.0]:
		_jala_wajah(a, dagu, s, g)
	# Lidah dan dasar mulut, supaya tidak tembus ke leher.
	_polos(a, Color(0.15, 0.05, 0.045, 0.0))
	a.balok(Vector3(0, -0.066, -0.055) - g, Vector3(0.044, 0.02, 0.05))
	_gigi(a, -0.0555, -0.0435, -0.088, g)
	return a.jadi()


# --- Lengan dan tangan ------------------------------------------------------------

static func _lengan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_wol(a, Color(1.85, 1.62, 1.34, 0.0))
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.035, 0.046, 0.05, 0.0], [0.0, 0.07, 0.076, 0.0], [-0.09, 0.068, 0.076, 0.0], [-0.19, 0.056, 0.064, 0.003], [-0.25, 0.063, 0.069, 0.004], [-0.335, 0.046, 0.05, 0.002]]:
		c.append(Adonan.cincin(Vector3(0.006 * s, float(r[0]), float(r[3])), Vector3.UP, float(r[1]), float(r[2]), 7, Vector3.FORWARD, 0.3 * s))
	a.sambung(c, [0.8, 1.0, 1.05, 0.85, 1.05, 0.6], false)
	return a.jadi()


static func _hasta(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_wol(a, Color(1.85, 1.62, 1.34, 0.0))
	var c: Array[PackedVector3Array] = []
	# Siku menonjol ke belakang (+Z), lengan bawah menyempit, lalu manset lipat.
	for r: Array in [[0.04, 0.042, 0.044, 0.0], [0.012, 0.054, 0.062, 0.012], [-0.03, 0.057, 0.064, 0.008], [-0.09, 0.053, 0.058, 0.0], [-0.13, 0.057, 0.06, 0.0], [-0.17, 0.05, 0.053, 0.0]]:
		c.append(Adonan.cincin(Vector3(0, float(r[0]), float(r[3])), Vector3.UP, float(r[1]), float(r[2]), 7, Vector3.FORWARD, 0.2 * s))
	a.sambung(c, [0.65, 0.95, 1.0, 0.8, 1.1, 0.8], false)
	# Tambalan siku.
	_polos(a, Color(0.33, 0.24, 0.16, 0.0))
	a.pelat(PackedVector3Array([Vector3(-0.026, 0.016, 0.071), Vector3(0.026, 0.018, 0.071), Vector3(0.032, -0.03, 0.071), Vector3(0.0, -0.055, 0.066), Vector3(-0.032, -0.03, 0.071)]), Vector3(0, 0, 0.008))
	# Manset dilipat ke atas, tepinya miring.
	_wol(a, Color(1.25, 1.2, 1.15, 0.0))
	var m: Array[PackedVector3Array] = []
	for r: Array in [[-0.158, 0.065, 0.068], [-0.243, 0.06, 0.063]]:
		var q: PackedVector3Array = Adonan.cincin(Vector3(0, float(r[0]), 0), Vector3.UP, float(r[1]), float(r[2]), 7, Vector3.FORWARD, 0.2 * s)
		for i: int in q.size():
			q[i].y += q[i].z * 0.18
		m.append(q)
	_kain(a, m, 0.012, [1.15, 0.85], [], true, Vector3.ZERO, 0.45, 9)
	_polos(a, KUNINGAN)
	a.balok(Vector3(0.066 * s, -0.2, 0.014), Vector3(0.01, 0.016, 0.016))
	# Kemeja kotor di dalam manset, lalu pergelangan bersarung.
	_linen(a, Color(0.7, 0.64, 0.55, 0.0))
	a.sambung([Adonan.cincin(Vector3(0, -0.215, 0), Vector3.UP, 0.048, 0.044, 7), Adonan.cincin(Vector3(0, -0.262, 0), Vector3.UP, 0.041, 0.036, 7), Adonan.cincin(Vector3(0, -0.25, 0), Vector3.UP, 0.026, 0.022, 7)], [0.6, 1.05, 0.5], false)
	_polos(a, SARUNG)
	a.sambung([Adonan.cincin(Vector3(0, -0.24, 0), Vector3.UP, 0.031, 0.027, 7), Adonan.cincin(Vector3(0, -0.28, 0), Vector3.UP, 0.0275, 0.022, 7), Adonan.cincin(Vector3(0, -0.31, 0), Vector3.UP, 0.029, 0.021, 7)], [0.7, 1.0, 0.95], false)
	return a.jadi()


## Jari menyambung dari pangkal ke kuku. tekuk dalam derajat, positif menutup ke telapak.
static func _jari(a: Adonan, di: Vector3, dasar: Basis, tekuk: Array, panjang: Array, r: float) -> void:
	var b: Basis = dasar
	var p: Vector3 = di
	var titik: Array[Vector3] = [p]
	var arah: Array[Basis] = []
	for i: int in 3:
		b = b * Basis(Vector3.RIGHT, deg_to_rad(float(tekuk[i])))
		arah.append(b)
		p -= b.y * float(panjang[i])
		titik.append(p)
	var iris: Callable = func(q: Vector3, bs: Basis, jj: float, k: float = 1.0) -> PackedVector3Array:
		var hasil: PackedVector3Array = PackedVector3Array()
		for i: int in 4:
			var s: float = TAU * (float(i) + 0.5) / 4.0
			hasil.append(q + bs.x * sin(s) * jj + bs.z * cos(s) * jj * k)
		return hasil
	# Ruas pertama terbungkus sarung tangan yang ujungnya dipotong.
	_polos(a, SARUNG)
	a.sambung([iris.call(titik[0] + arah[0].y * 0.01, arah[0], r * 1.42), iris.call(titik[0].lerp(titik[1], 0.8), arah[0], r * 1.3)], [1.15, 0.95], false)
	a.pakai(int(S_WAJAH), KULIT, 1.0)
	a.uv_khusus = _uv_kulit
	var siku1: Basis = arah[0].slerp(arah[1], 0.5)
	var siku2: Basis = arah[1].slerp(arah[2], 0.5)
	a.sambung([
		iris.call(titik[0].lerp(titik[1], 0.7), arah[0], r * 0.95), iris.call(titik[1], siku1, r * 1.22), iris.call(titik[1].lerp(titik[2], 0.55), arah[1], r * 0.92),
		iris.call(titik[2], siku2, r * 1.1), iris.call(titik[2].lerp(titik[3], 0.75), arah[2], r * 0.85), iris.call(titik[3], arah[2], r * 0.12)], [0.7, 1.05, 0.85, 1.05, 1.0, 0.8], false)
	# Kuku penuh tanah.
	_polos(a, Color(0.1, 0.07, 0.05, 0.0))
	var ku: Vector3 = titik[2].lerp(titik[3], 0.78) + arah[2].z * r * 0.66
	a.segiempat(ku + (arah[2].x * 0.6 + arah[2].y * 0.7) * r, ku + (arah[2].x * -0.6 + arah[2].y * 0.7) * r, ku + (arah[2].x * -0.45 - arah[2].y * 0.95) * r, ku + (arah[2].x * 0.45 - arah[2].y * 0.95) * r, arah[2].z)


## Telapak menghadap ke depan (-Z) dengan ibu jari di sisi luar, lalu diputar ke arah
## badan sebanyak putar derajat.
static func _tangan(s: float, tekuk: Array, ibu: Array, putar: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_polos(a, SARUNG)
	# Telapak: pipih, melebar ke buku jari, dan bagian ibu jari lebih tebal.
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.02, 0.026, 0.02, 0.0], [-0.012, 0.03, 0.02, 0.0], [-0.045, 0.038, 0.018, -0.002], [-0.08, 0.041, 0.0145, 0.0], [-0.092, 0.034, 0.008, 0.0]]:
		c.append(Adonan.cincin(Vector3(0, float(r[0]), float(r[3])), Vector3.UP, float(r[1]), float(r[2]), 7))
	a.sambung(c, [0.8, 1.0, 1.1, 1.0, 0.8])
	a.batang(Vector3(0.012 * s, -0.008, -0.008), Vector3(0.034 * s, -0.045, -0.014), [[0.0, 0.017], [0.6, 0.0185], [1.0, 0.013]], 5, [0.9, 1.0, 0.8])
	var panjang: Array = [[0.036, 0.024, 0.02], [0.039, 0.028, 0.021], [0.036, 0.026, 0.02], [0.029, 0.02, 0.017]]
	for i: int in 4:
		# Telunjuk di sisi ibu jari.
		var x: float = (1.5 - float(i)) * 0.0205 * s
		_jari(a, Vector3(x, -0.082 + absf(float(i) - 1.2) * 0.004, 0.0), Basis(Vector3.BACK, deg_to_rad((1.5 - float(i)) * 5.0 * s)), tekuk[i], panjang[i], 0.0088 if i < 3 else 0.0076)
	if ibu.is_empty():
		_jari(a, Vector3(0.034 * s, -0.004, -0.014), Basis(Vector3.BACK, 0.12 * s) * Basis(Vector3.RIGHT, 1.35), [0.0, -34.0, -52.0], [0.028, 0.032, 0.024], 0.0104)
	else:
		_jari(a, Vector3(0.036 * s, -0.036, -0.012), Basis(Vector3.BACK, deg_to_rad(38.0 * s)) * Basis(Vector3.UP, 0.9 * s) * Basis(Vector3.RIGHT, 0.2), [float(ibu[0]) * 0.3, float(ibu[0]), float(ibu[1])], [0.026, 0.03, 0.022], 0.0098)
	var b: Adonan = Adonan.new()
	b.tempel(a.jadi(), Transform3D(Basis(Vector3.UP, deg_to_rad(-putar * s) * -1.0), Vector3.ZERO))
	return b.jadi()


# --- Kaki -------------------------------------------------------------------------

static func _paha() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_linen(a, Color(0.25, 0.21, 0.19, 0.0))
	a.batang(Vector3(0, 0.04, 0), Vector3(0, -0.48, 0), [[0.0, 0.07], [0.12, 0.088, 0.094], [0.5, 0.077, 0.082], [0.86, 0.064], [1.0, 0.055]], 6, [0.6, 0.8, 0.9, 0.95, 0.7])
	return a.jadi()


static func _betis() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_linen(a, Color(0.25, 0.21, 0.19, 0.0))
	a.batang(Vector3(0, 0.05, -0.004), Vector3(0, -0.12, 0), [[0.0, 0.05], [0.3, 0.066, 0.072], [1.0, 0.06]], 6, [0.7, 1.0, 0.7])
	# Bot tinggi: bibir terlipat, betis berisi di belakang, pergelangan menyempit.
	_polos(a, BOT)
	var c: Array[PackedVector3Array] = []
	for r: Array in [[-0.17, 0.063, 0.068, 0.012], [-0.25, 0.053, 0.057, 0.008], [-0.33, 0.046, 0.05, 0.0], [-0.365, 0.05, 0.056, -0.002], [-0.44, 0.045, 0.06, -0.008]]:
		c.append(Adonan.cincin(Vector3(0, float(r[0]), float(r[3])), Vector3.UP, float(r[1]), float(r[2]), 7))
	a.sambung(c, [1.0, 1.05, 0.85, 1.1, 0.85], false)
	a.warna = Color(0.46, 0.34, 0.24, 0.0)
	var b: Array[PackedVector3Array] = []
	for r: Array in [[-0.072, 0.081, 0.085], [-0.145, 0.074, 0.079]]:
		var q: PackedVector3Array = Adonan.cincin(Vector3(0, float(r[0]), 0.006), Vector3.UP, float(r[1]), float(r[2]), 7)
		for i: int in q.size():
			q[i].y += [0.0, 0.012, -0.008, 0.01, -0.012, 0.006, -0.004][i]
		b.append(q)
	_kain(a, b, 0.013, [1.15, 0.85], [], true, Vector3.ZERO, 0.45, 9)
	return a.jadi()


static func _iris_sepatu(z: float, lebar: float, tinggi: float, geser: float = 0.0) -> PackedVector3Array:
	var y: float = -0.085
	return PackedVector3Array([Vector3(geser - lebar, y + 0.012, z), Vector3(geser + lebar, y + 0.012, z), Vector3(geser + lebar * 1.05, y + 0.012 + tinggi * 0.45, z), Vector3(geser + lebar * 0.55, y + 0.012 + tinggi, z), Vector3(geser - lebar * 0.55, y + 0.012 + tinggi, z), Vector3(geser - lebar * 1.05, y + 0.012 + tinggi * 0.45, z)])


static func _telapak(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_polos(a, BOT)
	a.sambung([_iris_sepatu(0.075, 0.03, 0.07), _iris_sepatu(0.05, 0.041, 0.11), _iris_sepatu(-0.035, 0.042, 0.105), _iris_sepatu(-0.085, 0.046, 0.066, -0.002 * s), _iris_sepatu(-0.14, 0.05, 0.05, -0.004 * s), _iris_sepatu(-0.185, 0.036, 0.036, -0.008 * s)], [0.8, 0.95, 1.1, 1.0, 1.15, 0.85])
	# Sol dan hak yang berlumpur.
	_polos(a, Color(0.34, 0.27, 0.19, 0.0))
	a.balok(Vector3(0, -0.076, 0.045), Vector3(0.086, 0.018, 0.075))
	a.pelat(PackedVector3Array([Vector3(-0.044, -0.078, 0.02), Vector3(0.044, -0.078, 0.02), Vector3(0.054, -0.078, -0.13), Vector3(0.034 - 0.008 * s, -0.078, -0.194), Vector3(-0.034 - 0.008 * s, -0.078, -0.194), Vector3(-0.054, -0.078, -0.13)]), Vector3(0, 0.014, 0))
	return a.jadi()


# --- Barang bawaan ----------------------------------------------------------------

## Cincin besi berisi kunci, untaian gigi, dan cincin orang mati.
static func _kunci() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_polos(a, BESI)
	_gelang(a, Vector3(0, -0.055, -0.006), Vector3.FORWARD, 0.04, 0.0055, 7)
	for k: Array in [[-0.022, -0.3, 0.085], [0.004, 0.05, 0.1], [0.026, 0.34, 0.078]]:
		var b: Basis = Basis(Vector3.BACK, float(k[1]))
		var p: Vector3 = Vector3(float(k[0]), -0.09, -0.012)
		var q: Vector3 = p - b.y * float(k[2])
		a.warna = BESI if float(k[0]) < 0.02 else KUNINGAN
		_gelang(a, p, Vector3.FORWARD, 0.0135, 0.005, 4)
		a.batang(p - b.y * 0.012, q, [[0.0, 0.0052], [1.0, 0.0048]], 3)
		a.balok(q + b.x * 0.011 + b.y * 0.012, Vector3(0.02, 0.018, 0.005), b)
	# Untaian gigi.
	_polos(a, TALI)
	a.batang(Vector3(0.066, 0.0, -0.002), Vector3(0.07, -0.15, -0.004), [[0.0, 0.0034], [1.0, 0.0034]], 3)
	a.pakai(Adonan.Sel.TULANG, Color(0.88, 0.8, 0.62, 0.0), 6.0)
	for i: int in 5:
		a.balok(Vector3(0.069 + (0.007 if i % 2 else -0.006), -0.035 - float(i) * 0.025, -0.008), Vector3(0.015, 0.022, 0.011), Basis(Vector3.BACK, (0.5 if i % 2 else -0.4)), 1.25)
	# Cincin emas pada seutas tali.
	_polos(a, TALI)
	a.batang(Vector3(-0.058, 0.01, 0.002), Vector3(-0.062, -0.1, 0.0), [[0.0, 0.0034], [1.0, 0.0034]], 3)
	for i: int in 2:
		_polos(a, Color(0.85, 0.6, 0.2, 0.0) if i == 0 else Color(0.62, 0.6, 0.56, 0.0))
		_gelang(a, Vector3(-0.066 + float(i) * 0.012, -0.112 - float(i) * 0.012, -0.002), Vector3(float(i) * 0.9 - 0.4, 0.1, -1.0), 0.013, 0.004, 5)
	return a.jadi()


## Gelang atau gulungan: lingkaran dari batang bersisi empat.
static func _gelang(a: Adonan, pusat: Vector3, sumbu: Vector3, jari: float, tebal: float, ruas: int, gepeng: float = 1.0, sisi: int = 3) -> void:
	var y: Vector3 = sumbu.normalized()
	var x: Vector3 = (Vector3.UP if absf(y.y) < 0.9 else Vector3.RIGHT).cross(y).normalized()
	var z: Vector3 = y.cross(x)
	var c: Array[PackedVector3Array] = []
	for i: int in ruas + 1:
		var s: float = TAU * float(i) / float(ruas)
		var r: Vector3 = x * cos(s) * gepeng + z * sin(s)
		c.append(Adonan.cincin(pusat + r * jari, y.cross(r), tebal, tebal, sisi, y))
	a.sambung(c, [], false)


## Sekop bersilang di punggung, mata sekopnya di atas bahu kanan, dan gulungan tali.
static func _sekop() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var arah: Vector3 = Vector3(0.43, 0.9, 0.02).normalized()
	var pangkal: Vector3 = arah * -0.62
	var leher: Vector3 = arah * 0.44
	a.pakai(Adonan.Sel.LANTAI, Color(1.3, 1.2, 1.1, 0.0), 2.4)
	a.batang(pangkal, leher, [[0.0, 0.0165], [0.5, 0.015], [1.0, 0.017]], 4, [0.8, 1.0, 0.8])
	# Gagang melintang.
	var sisi: Vector3 = arah.cross(Vector3.BACK).normalized()
	a.batang(pangkal - sisi * 0.055, pangkal + sisi * 0.055, [[0.0, 0.013], [0.5, 0.0175], [1.0, 0.013]], 5, [0.8, 1.1, 0.8])
	# Mata sekop: cekung, bahu lurus, ujung membulat bersudut, berlumpur.
	_polos(a, BESI)
	a.batang(leher - arah * 0.09, leher + arah * 0.05, [[0.0, 0.019], [0.6, 0.021], [1.0, 0.014]], 5, [0.8, 1.0, 1.1])
	var baris: Array[PackedVector3Array] = []
	for s: Array in [[0.02, 0.086, 0.0], [0.035, 0.094, 0.004], [0.14, 0.09, 0.008], [0.21, 0.066, 0.004], [0.258, 0.02, -0.004]]:
		var r: PackedVector3Array = PackedVector3Array()
		for u: float in [-1.0, 0.0, 1.0]:
			r.append(leher + arah * float(s[0]) + sisi * u * float(s[1]) + Vector3(0, 0, float(s[2]) + 0.022 * (1.0 - u * u)))
		baris.append(r)
	_kain(a, baris, 0.008, [0.75, 0.95, 1.05, 1.0, 1.25], [1.1, 0.8, 1.05], false, Vector3.BACK, 0.9)
	a.warna = Color(0.36, 0.28, 0.19, 0.0)
	a.pelat(PackedVector3Array([leher + arah * 0.25 + Vector3(0, 0, 0.012), leher + arah * 0.2 + sisi * 0.055 + Vector3(0, 0, 0.022), leher + arah * 0.13 + sisi * 0.03 + Vector3(0, 0, 0.032), leher + arah * 0.15 - sisi * 0.02 + Vector3(0, 0, 0.034), leher + arah * 0.19 - sisi * 0.055 + Vector3(0, 0, 0.022)]), Vector3(0, 0, 0.012))
	# Gulungan tali tambang.
	_polos(a, TALI, 9.0)
	for i: int in 3:
		a.warna = TALI * [0.62, 1.0, 0.8][i]
		a.warna.a = 0.0
		_gelang(a, Vector3(-0.015 + float(i) * 0.006, -0.03 - float(i) * 0.008, 0.022 + float(i) * 0.024), Vector3(0.12 * float(i) - 0.1, 0.12, 1.0), 0.134 - float(i) * 0.013, 0.0165, 11, 0.84, 4)
	a.warna = Color(0.17, 0.11, 0.07, 0.0)
	for i: int in 4:
		var s: float = TAU * (float(i) + 0.5) / 4.0
		a.balok(Vector3(-0.012 + sin(s) * 0.122, -0.034 + cos(s) * 0.104, 0.046), Vector3(0.026, 0.044, 0.086), Basis(Vector3.BACK, -s) * Basis(Vector3.RIGHT, 0.3))
	a.warna = Color(0.44, 0.35, 0.22, 0.0)
	a.balok(Vector3(-0.012, 0.085, 0.045), Vector3(0.05, 0.042, 0.075), Basis(Vector3.BACK, 0.2))
	a.batang(Vector3(0.02, -0.13, 0.05), Vector3(0.045, -0.27, 0.05), [[0.0, 0.011], [0.85, 0.01], [1.0, 0.016]], 4, [1.0, 0.9, 1.1])
	return a.jadi()


## Nampan perak bundar dengan tiga toples. Titik nol di bawah tengah nampan.
static func _nampan() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_polos(a, PERAK)
	var n: int = 10
	var c: Array[PackedVector3Array] = []
	for s: Array in [[0.0, 0.06], [0.002, 0.15], [0.016, 0.176], [0.021, 0.172], [0.008, 0.147], [0.007, 0.0]]:
		c.append(Adonan.cincin(Vector3(0, float(s[0]), 0), Vector3.UP, maxf(float(s[1]), 0.001), maxf(float(s[1]), 0.001), n))
	for i: int in c.size() - 1:
		var w0: Color = PERAK * [0.55, 0.75, 1.25, 1.3, 0.8, 0.95][i]
		var w1: Color = PERAK * [0.55, 0.75, 1.25, 1.3, 0.8, 0.95][i + 1]
		w0.a = 0.0
		w1.a = 0.0
		for k: int in n:
			var l: int = (k + 1) % n
			var luar: Vector3 = Vector3.DOWN if i < 2 else Vector3.UP + (c[i][k] * (0.0 if i != 2 else 3.0))
			a.segiempat(c[i][k], c[i][l], c[i + 1][l], c[i + 1][k], luar, w0, w0, w1, w1)
	# Pegangan berukir di kedua ujung.
	for s: float in [-1.0, 1.0]:
		a.warna = Color(0.7, 0.62, 0.48, 0.0)
		var ruas: Array[PackedVector3Array] = []
		for g: Array in [[Vector3(0.166, 0.017, -0.05), Vector3(1, 0.2, 0.3)], [Vector3(0.198, 0.026, -0.028), Vector3(0.5, 0.1, 1)], [Vector3(0.198, 0.026, 0.028), Vector3(-0.5, -0.1, 1)], [Vector3(0.166, 0.017, 0.05), Vector3(-1, -0.2, 0.3)]]:
			ruas.append(Adonan.cincin((g[0] as Vector3) * Vector3(s, 1, 1), (g[1] as Vector3) * Vector3(s, 1, 1), 0.0075, 0.0075, 4, Vector3.UP))
		a.sambung(ruas, [0.8, 1.1, 1.1, 0.8], false)
	_toples(a, Vector3(-0.076, 0.008, -0.048), 0, 0.047, 0.115)
	_toples(a, Vector3(0.012, 0.008, 0.076), 1, 0.05, 0.185)
	_toples(a, Vector3(0.082, 0.008, -0.034), 2, 0.048, 0.142)
	# Serbet dan pisau kecil, seperti di meja makan orang kaya.
	_linen(a, Color(0.72, 0.66, 0.56, 0.0))
	a.balok(Vector3(0.0, 0.013, -0.112), Vector3(0.07, 0.01, 0.05), Basis(Vector3.UP, 0.3), 0.9)
	_polos(a, Color(0.6, 0.62, 0.66, 0.0))
	a.balok(Vector3(0.004, 0.022, -0.114), Vector3(0.095, 0.005, 0.009), Basis(Vector3.UP, 0.45))
	return a.jadi()


## Toples bening: yang digambar hanya dinding belakangnya yang menyala, jadi isinya
## selalu terlihat di depan cahaya dari arah mana pun.
static func _toples(a: Adonan, di: Vector3, isi: int, r: float, t: float) -> void:
	var n: int = 8
	var cair: Color = [Color(0.62, 0.5, 0.1), Color(0.34, 0.5, 0.12), Color(0.7, 0.34, 0.08)][isi]
	_polos(a, cair, 6.0)
	var c: Array[PackedVector3Array] = []
	var w: Array[Color] = []
	for b: Array in [[0.004, 1.0, 0.35, 0.12], [t * 0.4, 1.0, 1.15, 0.45], [t * 0.78, 1.0, 0.8, 0.3], [t * 0.8, 1.0, 0.22, 0.05], [t * 0.9, 1.0, 0.28, 0.05], [t, 0.74, 0.3, 0.05]]:
		c.append(Adonan.cincin(di + Vector3(0, float(b[0]), 0), Vector3.UP, r * float(b[1]), r * float(b[1]), n))
		w.append(Color(cair.r * float(b[2]), cair.g * float(b[2]), cair.b * float(b[2]), float(b[3])))
	for i: int in c.size() - 1:
		for k: int in n:
			var j: int = (k + 1) % n
			var ke: Vector3 = di - (c[i][k] + c[i][j]) * 0.5
			ke.y = 0.0
			a.segiempat(c[i][k], c[i][j], c[i + 1][j], c[i + 1][k], ke, w[i], w[i], w[i + 1], w[i + 1])
	# Permukaan cairannya: satu lingkaran tipis yang lebih terang.
	_polos(a, Color(cair.r * 1.5, cair.g * 1.5, cair.b * 1.5, 0.5))
	var muka: PackedVector3Array = Adonan.cincin(di + Vector3(0, t * 0.79, 0), Vector3.UP, r * 0.99, r * 0.99, n)
	var pinggir: PackedVector3Array = Adonan.cincin(di + Vector3(0, t * 0.765, 0), Vector3.UP, r * 0.99, r * 0.99, n)
	for k: int in n:
		var j: int = (k + 1) % n
		var ke: Vector3 = (muka[k] + muka[j]) * 0.5 - di
		ke.y = 0.0
		a.segiempat(muka[k], muka[j], pinggir[j], pinggir[k], ke)
	# Tutup kain berikat tali, alas besi, dan label harga.
	_polos(a, [Color(0.3, 0.22, 0.15, 0.0), Color(0.42, 0.36, 0.29, 0.0), Color(0.36, 0.08, 0.07, 0.0)][isi])
	a.sambung([Adonan.cincin(di + Vector3(0, t - 0.02, 0), Vector3.UP, r * 1.12, r * 1.12, n), Adonan.cincin(di + Vector3(0, t - 0.004, 0), Vector3.UP, r * 0.84, r * 0.84, n), Adonan.cincin(di + Vector3(0, t + 0.012, 0), Vector3.UP, r * 0.8, r * 0.8, n)], [1.3, 0.55, 1.1], false)
	a._tutup(Adonan.cincin(di + Vector3(0, t + 0.012, 0), Vector3.UP, r * 0.8, r * 0.8, n), Vector3.UP, a._redup(1.35))
	a.warna = Color(0.3, 0.26, 0.22, 0.0)
	a.sambung([Adonan.cincin(di, Vector3.UP, r * 1.1, r * 1.1, n), Adonan.cincin(di + Vector3(0, 0.012, 0), Vector3.UP, r * 1.06, r * 1.06, n)], [0.7, 1.2], false)
	var busur: Callable = func(g: float, y: float, lebih: float) -> Vector3:
		return di + Vector3(sin(g) * r * lebih, y, -cos(g) * r * lebih)
	var g0: float = [-0.95, 0.75, 0.9][isi]
	for i: int in 3:
		var g1: float = g0 + (float(i) - 1.5) * 0.24
		var g2: float = g1 + 0.24
		var keluar: Vector3 = Vector3(sin(g1 + 0.12), 0, -cos(g1 + 0.12))
		_polos(a, Color(0.8, 0.72, 0.54, 0.0) if i == 1 else Color(0.62, 0.54, 0.38, 0.0))
		a.segiempat(busur.call(g1, t * 0.6, 1.03), busur.call(g2, t * 0.6, 1.03), busur.call(g2, t * 0.28, 1.03), busur.call(g1, t * 0.28, 1.03), keluar)
		a.segiempat(busur.call(g1, t * 0.6, 1.02), busur.call(g2, t * 0.6, 1.02), busur.call(g2, t * 0.28, 1.02), busur.call(g1, t * 0.28, 1.02), -keluar)
		_polos(a, Color(0.12, 0.07, 0.06, 0.0))
		for y: float in [0.5, 0.41]:
			a.segiempat(busur.call(g1 + 0.03, t * y, 1.045), busur.call(g2, t * y, 1.045), busur.call(g2, t * (y - 0.035), 1.045), busur.call(g1 + 0.03, t * (y - 0.035), 1.045), keluar)
	var p: Vector3 = di + Vector3(0, t * 0.4, 0)
	match isi:
		0: # Bola mata yang masih menatap.
			_polos(a, Color(0.7, 0.62, 0.5, 0.06))
			var m: float = 0.03
			a.sambung([Adonan.cincin(p + Vector3(0, 0, m), Vector3.FORWARD, m * 0.35, m * 0.35, 8, Vector3.UP), Adonan.cincin(p + Vector3(0, 0, m * 0.55), Vector3.FORWARD, m * 0.85, m * 0.85, 8, Vector3.UP), Adonan.cincin(p, Vector3.FORWARD, m, m, 8, Vector3.UP), Adonan.cincin(p - Vector3(0, 0, m * 0.6), Vector3.FORWARD, m * 0.8, m * 0.8, 8, Vector3.UP), Adonan.cincin(p - Vector3(0, 0, m * 0.86), Vector3.FORWARD, m * 0.5, m * 0.5, 8, Vector3.UP)], [0.6, 0.85, 1.0, 1.0, 0.95])
			for q: Array in [[0.5, 0.88, Color(0.14, 0.4, 0.42, 0.25)], [0.24, 0.94, Color(0.015, 0.01, 0.01, 0.0)]]:
				_polos(a, q[2])
				a._tutup(Adonan.cincin(p - Vector3(0, 0, m * float(q[1])), Vector3.FORWARD, m * float(q[0]), m * float(q[0]), 7, Vector3.UP), Vector3.FORWARD, a.warna)
			_polos(a, Color(0.5, 0.1, 0.08, 0.0))
			a.batang(p + Vector3(0, -0.004, m * 0.9), p + Vector3(0.012, -0.036, m * 0.8), [[0.0, 0.007], [0.6, 0.005], [1.0, 0.002]], 4)
		1: # Tangan yang dipotong di pergelangan, jarinya ke atas.
			_polos(a, Color(0.66, 0.5, 0.4, 0.06))
			a.batang(p + Vector3(0, -0.058, 0), p + Vector3(0, 0.018, 0), [[0.0, 0.0165, 0.013], [0.35, 0.0155, 0.012], [0.75, 0.027, 0.0125], [1.0, 0.024, 0.01]], 6, [0.7, 0.9, 1.0, 1.0])
			for i: int in 4:
				var x: float = (float(i) - 1.5) * 0.0125
				var tinggi: float = [0.036, 0.05, 0.046, 0.03][i]
				a.batang(p + Vector3(x, 0.014, 0), p + Vector3(x * 1.35, 0.014 + tinggi, -0.007 * float(i % 2)), [[0.0, 0.0062], [0.5, 0.0054], [0.6, 0.0064], [1.0, 0.003]], 4, [0.8, 1.0, 1.1, 1.0])
			a.batang(p + Vector3(0.02, -0.014, -0.004), p + Vector3(0.039, 0.018, -0.006), [[0.0, 0.009], [0.5, 0.007], [1.0, 0.0035]], 4)
			_polos(a, Color(0.45, 0.05, 0.05, 0.0))
			a.batang(p + Vector3(0, -0.061, 0), p + Vector3(0, -0.054, 0), [[0.0, 0.014], [1.0, 0.0178]], 6)
		2: # Jantung dengan pangkal pembuluhnya.
			_polos(a, Color(0.52, 0.05, 0.05, 0.08))
			a.batang(p + Vector3(0.012, -0.036, -0.004), p + Vector3(-0.006, 0.022, 0), [[0.0, 0.006], [0.35, 0.022], [0.72, 0.0315, 0.027], [1.0, 0.02]], 7, [0.6, 0.95, 1.1, 0.85])
			_polos(a, Color(0.72, 0.42, 0.34, 0.05))
			a.batang(p + Vector3(-0.004, 0.012, 0), p + Vector3(0.012, 0.045, 0), [[0.0, 0.012], [1.0, 0.0095]], 6, [0.7, 1.1])
			a.batang(p + Vector3(-0.016, 0.008, 0), p + Vector3(-0.026, 0.036, 0.004), [[0.0, 0.01], [1.0, 0.007]], 5, [0.7, 1.1])
			_polos(a, Color(0.2, 0.02, 0.03, 0.0))
			a.batang(p + Vector3(-0.008, 0.012, -0.0275), p + Vector3(0.008, -0.022, -0.019), [[0.0, 0.0034], [1.0, 0.0016]], 3)


# --- Pose -------------------------------------------------------------------------

## Mengubah letak pergelangan di ruang badan (x, tinggi dari lantai, ke depan) menjadi
## nilai `ka` atau `ki`, supaya nampan tetap di tempatnya saat badan membungkuk.
static func _genggam(p: Array[Vector3], s: float, di: Vector3) -> void:
	var panggul: Transform3D = Transform3D(Rangka._putar(p[Rangka.PINGGUL_R]), Vector3(0, float(UKURAN["tinggi_panggul"]), 0) + Rangka._balik(p[Rangka.PINGGUL]))
	var dada: Transform3D = panggul * Transform3D(Rangka._putar(p[Rangka.BADAN_R]), Vector3(0, float(UKURAN["pinggang"]), 0))
	p[Rangka.TANGAN_KA if s > 0.0 else Rangka.TANGAN_KI] = Rangka._balik(dada.affine_inverse() * Rangka._balik(di) - Vector3(float(UKURAN["bahu_x"]) * s, float(UKURAN["bahu_y"]), 0))


static func _pose(isi: Dictionary, kanan: Vector3, kiri: Vector3) -> Array[Vector3]:
	var p: Array[Vector3] = Rangka.tulis(isi)
	_genggam(p, 1.0, kanan)
	_genggam(p, -1.0, kiri)
	return p


## Menunggu: kepala miring, nampan sedikit bergoyang, tangan kanan menimbang di atas toples.
static func _diam(t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.7)
	var m: float = sin(t * 0.8)
	return _pose({
		"pinggul": Vector3(-0.025, -0.04 + n * 0.005, -0.02), "pinggul_r": Vector3(6, 6, 2), "badan": Vector3(22 + n * 1.2, 4, -3), "kepala": Vector3(-20 + n * 0.8, -4 + m * 5.0, 9 + m * 3.0),
		"kaki_ka": Vector3(0.15, 0.085, -0.08), "kaki_ki": Vector3(-0.14, 0.085, 0.12), "bilah": Vector3(0.2, 0.3, 1.0)},
		Vector3(0.16, 1.17 + n * 0.01, 0.46 + m * 0.02), Vector3(-0.15 + m * 0.008, 0.95 + n * 0.012, 0.38))


static func _jalan(u: float, t: float) -> Array[Vector3]:
	# Menyelinap: lutut selalu tertekuk, langkah panjang, nampan hampir tidak bergerak.
	var kaki: Callable = func(o: float) -> Vector3:
		var f: float = fposmod(u + o, 1.0)
		if f < 0.6:
			return Vector3(0.0, 0.085, lerpf(0.27, -0.27, f / 0.6))
		var b: float = (f - 0.6) / 0.4
		return Vector3(0.0, 0.085 + sin(b * PI) * 0.12, lerpf(-0.27, 0.27, smoothstep(0.0, 1.0, b)))
	var ka: Vector3 = kaki.call(0.0)
	var ki: Vector3 = kaki.call(0.5)
	var c: float = cos((u - 0.05) * TAU)
	return _pose({
		"pinggul": Vector3(sin((u - 0.05) * TAU) * 0.03, -0.11 - cos(u * TAU * 2.0) * 0.012, 0.0), "pinggul_r": Vector3(9, c * 7.0, sin(u * TAU) * -3.0), "badan": Vector3(27, -c * 9.0, 0), "kepala": Vector3(-26, c * 3.0 + sin(t * 1.1) * 8.0, 4),
		"kaki_ka": Vector3(0.1, ka.y, ka.z), "kaki_ki": Vector3(-0.1, ki.y, ki.z), "telapak": Vector3(clampf(-ka.z * 90.0 - 8.0, -14, 26), clampf(-ki.z * 90.0 - 8.0, -14, 26), 0), "bilah": Vector3(0.2, 0.3, 1.0)},
		Vector3(0.36, 0.86 + absf(c) * 0.02, 0.2 - c * 0.1), Vector3(-0.14, 0.93, 0.4))


## Menyodorkan nampan sambil membungkuk, tangan kanan mempersilakan.
static func _tawar(u: float, t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.7)
	# Berbisik dulu: condong ke depan, tangannya menutupi sisi mulut.
	var tarik: Array[Vector3] = _pose({
		"pinggul": Vector3(-0.05, -0.2, 0.04), "pinggul_r": Vector3(12, 26, 6), "badan": Vector3(38, 24, -16), "kepala": Vector3(-34, -34, 24), "lain": Vector3(0, 0.2, 0),
		"kaki_ka": Vector3(0.17, 0.085, -0.2), "kaki_ki": Vector3(-0.14, 0.085, 0.24), "telapak": Vector3(18, 0, 0), "bilah": Vector3(0.2, 0.3, 1.0)},
		Vector3(0.12, 1.14, 0.6), Vector3(-0.38, 0.84, 0.06))
	var sodor: Array[Vector3] = _pose({
		"pinggul": Vector3(0.0, -0.2, 0.05), "pinggul_r": Vector3(14, 14, 0), "badan": Vector3(30 + n, 6, 0), "kepala": Vector3(-42, -14, 12 + n * 2.0), "lain": Vector3(0, 0.1, 0),
		"kaki_ka": Vector3(0.17, 0.085, -0.3), "kaki_ki": Vector3(-0.12, 0.085, 0.36), "telapak": Vector3(28, 0, 0), "bilah": Vector3(1.0, 0.2, 0.2)},
		Vector3(0.68, 1.06 + n * 0.01, 0.12), Vector3(-0.1, 0.84 + n * 0.008, 0.82))
	return Gerak.deret([[0.0, _diam(t)], [0.3, tarik], [0.85, sodor], [1.0, sodor]], u)


## Keluar dari bayangan: meringkuk menutupi nampan, lalu mantelnya disibak ke samping.
static func _datang(u: float, t: float) -> Array[Vector3]:
	var sembunyi: Array[Vector3] = _pose({
		"pinggul": Vector3(0.03, -0.4, -0.08), "pinggul_r": Vector3(20, 30, 0), "badan": Vector3(38, 24, 6), "kepala": Vector3(-52, -46, 8),
		"kaki_ka": Vector3(0.17, 0.085, -0.22), "kaki_ki": Vector3(-0.17, 0.085, 0.24), "telapak": Vector3(24, 0, 0), "bilah": Vector3(0.2, 0.3, 1.0)},
		Vector3(-0.16, 0.8, 0.6), Vector3(-0.2, 0.6, 0.18))
	var buka: Array[Vector3] = _pose({
		"pinggul": Vector3(0, -0.04, 0.0), "pinggul_r": Vector3(-2, -6, 0), "badan": Vector3(6, -10, 0), "kepala": Vector3(-4, 14, -6), "lain": Vector3(0, 0.08, 0),
		"kaki_ka": Vector3(0.16, 0.085, -0.1), "kaki_ki": Vector3(-0.14, 0.085, 0.16), "bilah": Vector3(1.0, 0.2, 0.2)},
		Vector3(0.68, 1.5, 0.14), Vector3(-0.2, 1.06, 0.4))
	return Gerak.deret([[0.0, sembunyi], [0.25, sembunyi], [0.6, buka], [0.75, buka], [1.0, _diam(t)]], u)


## Terbahak: badan terlempar ke belakang, tangan memegang perut, nampan bergemerincing.
static func _limbung(t: float) -> Array[Vector3]:
	var h: float = absf(sin(t * 8.5))
	return _pose({
		"pinggul": Vector3(0.0, -0.1 + h * 0.022, 0.1), "pinggul_r": Vector3(-10, 8, 0), "badan": Vector3(-9 - h * 5.0, 8, 6), "kepala": Vector3(-20 + h * 7.0, -10, 16), "lain": Vector3(0, 0.34 + h * 0.12, 0),
		"kaki_ka": Vector3(0.2, 0.085, 0.02), "kaki_ki": Vector3(-0.19, 0.085, 0.14), "bilah": Vector3(0.2, 0.3, 1.0)},
		Vector3(0.0, 1.14 + h * 0.012, 0.22), Vector3(-0.34, 1.12 + h * 0.018, 0.34))


static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"jalan":
			return _jalan(u, t)
		"datang":
			return _datang(u, t)
		"limbung":
			return _limbung(t)
		"tawar":
			return _tawar(u, t)
	return _diam(t)
