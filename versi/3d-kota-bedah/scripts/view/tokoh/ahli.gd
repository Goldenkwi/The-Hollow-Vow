extends RefCounted
## Ahli Bedah Bertopeng: terlalu rapi. Hanya sarung tangannya yang kena darah.
## Garis tegak dengan dua piring: tepi topi dan kerah ruff, wajahnya di antara keduanya.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 1.12, "paha_x": 0.09, "paha_y": -0.02, "paha": 0.51, "betis": 0.5, "mata_kaki": 0.085,
	"pinggang": 0.1, "bahu_x": 0.178, "bahu_y": 0.392, "leher": Vector3(0.0, 0.578, -0.022), "lengan": 0.335, "hasta": 0.3, "genggam": 0.088, "bilah_depan": 0.7,
}
const TINGGI: float = 2.25
const NYALA: float = 1.0
const PANJANG_SENJATA: float = 0.95
const PAPAN: Array = [["jalan", 0.05, 180.0], ["jalan", 0.55, 118.0], ["tusuk", 1.0, 188.0], ["tusuk", 1.3, 230.0], ["iris", 1.6, 196.0], ["iris_balik", 1.0, 180.0], ["iris_balik", 1.6, 182.0], ["hindar", 0.45, 140.0], ["limbung", 0.0, 165.0]]
## Kepala dan topinya sedikit dibesarkan supaya wajahnya terbaca dari kamera main.
const BESAR: float = 1.22

## Sel tekstur milik tokoh ini, lihat tools/art/bedah/sel/ahli.mjs.
enum { TOPENG = 22, DOUBLET, CELEMEK, LENGAN, KAKI, KECIL }

const MATA_KAKI: float = 0.085


static func _w(kode: String, k: float = 1.0, nyala: float = 0.0) -> Color:
	var c: Color = Color(kode)
	return Color(c.r * k, c.g * k, c.b * k, nyala)


static func _abu(k: float) -> Color:
	return Color(k, k, k, 0.0)


# --- Alat bentuk ------------------------------------------------------------------

## Irisan mendatar dengan tonjolan depan dan belakang yang berbeda. Titik pertama
## tepat di samping depan, jadi ada bidang rata menghadap ke depan.
static func _iris(y: float, x: float, depan: float, belakang: float, sisi: int = 8, cx: float = 0.0, cz: float = 0.0) -> PackedVector3Array:
	var r: PackedVector3Array = PackedVector3Array()
	for k: int in sisi:
		var s: float = TAU * (float(k) + 0.5) / float(sisi)
		var c: float = -cos(s)
		r.append(Vector3(cx + sin(s) * x, y, cz + c * (depan if c < 0.0 else belakang)))
	return r


## Menempel tekstur melingkari sumbu tegak. u = 0,5 di depan, v dari v0 sampai v1.
static func _lilit(sel: int, v0: float, v1: float, atas: float, bawah: float, ulang: float = 1.0, cz: float = 0.0) -> Callable:
	return func(p: Vector3, n: Vector3) -> Vector3:
		var s: float = atan2(p.x, -(p.z - cz))
		if absf(n.y) < 0.95:
			var t: float = atan2(n.x, -n.z)
			while s - t > PI:
				s -= TAU
			while t - s > PI:
				s += TAU
		return Vector3(0.5 + s / TAU * ulang, lerpf(v0, v1, clampf((atas - p.y) / (atas - bawah), 0.02, 0.98)), float(sel))


## Lembaran bertebal dari baris-baris titik: sisi luar, sisi dalam, dan keempat tepinya.
static func _lembar(a: Adonan, baris: Array[PackedVector3Array], tebal: Vector3, terang: Array[float], dalam: float = 0.4, belakang: bool = true, petak: Rect2 = Rect2(), sel: int = CELEMEK) -> void:
	var luar: Vector3 = -tebal.normalized()
	var w: Color = a.warna
	var n: int = baris[0].size()
	if petak.size.x != 0.0:
		# Gambar mengikuti lembarannya, jadi kelim tergambar tepat di tepi kain.
		var peta: Dictionary = {}
		for i: int in baris.size():
			for k: int in n:
				var uv: Vector2 = petak.position + petak.size * Vector2(lerpf(0.02, 0.98, float(k) / float(n - 1)), lerpf(0.01, 0.99, float(i) / float(baris.size() - 1)))
				peta[baris[i][k]] = Vector3(uv.x, uv.y, float(sel))
				peta[baris[i][k] + tebal] = peta[baris[i][k]]
		a.uv_khusus = func(p: Vector3, _m: Vector3) -> Vector3: return peta[p]
	for i: int in baris.size() - 1:
		var wa: Color = Color(w.r * terang[i], w.g * terang[i], w.b * terang[i], w.a)
		var wb: Color = Color(w.r * terang[i + 1], w.g * terang[i + 1], w.b * terang[i + 1], w.a)
		var wd: Color = Color(w.r * dalam, w.g * dalam, w.b * dalam, w.a)
		for k: int in n - 1:
			var p: PackedVector3Array = PackedVector3Array([baris[i][k], baris[i][k + 1], baris[i + 1][k + 1], baris[i + 1][k]])
			a.segiempat(p[0], p[1], p[2], p[3], luar, wa, wa, wb, wb)
			if belakang:
				a.segiempat(p[0] + tebal, p[1] + tebal, p[2] + tebal, p[3] + tebal, -luar, wd, wd, wd, wd)
		for k: int in [0, n - 1]:
			var keluar: Vector3 = baris[i][k] - baris[i][n - 1 - k]
			a.segiempat(baris[i][k], baris[i + 1][k], baris[i + 1][k] + tebal, baris[i][k] + tebal, keluar, wa, wb, wb, wa)
	for i: int in [0, baris.size() - 1]:
		var keluar: Vector3 = baris[i][0] - baris[baris.size() - 1 - i][0]
		var wa: Color = Color(minf(1.0, w.r * terang[i] * 1.15), minf(1.0, w.g * terang[i] * 1.15), minf(1.0, w.b * terang[i] * 1.15), w.a)
		for k: int in n - 1:
			a.segiempat(baris[i][k], baris[i][k + 1], baris[i][k + 1] + tebal, baris[i][k] + tebal, keluar, wa, wa, wa, wa)


## Badan pipih dari cincin, tiap titik diputar menurut basis.
static func _geser(r: PackedVector3Array, b: Basis, di: Vector3) -> PackedVector3Array:
	var h: PackedVector3Array = PackedVector3Array()
	for p: Vector3 in r:
		h.append(b * p + di)
	return h


# --- Potongan ---------------------------------------------------------------------

static func buat() -> Dictionary:
	var isi: Dictionary = {"panggul": _panggul(), "dada": _dada(), "kepala": _besarkan(_kepala()), "rahang": _besarkan(_rahang()), "pedang": _gergaji(), "celemek": _celemek_tengah(), "ujung": _celemek_ujung(), "ekor_ka": _ekor(1.0), "ekor_ki": _ekor(-1.0)}
	for s: float in [1.0, -1.0]:
		var sisi: String = "_ka" if s > 0.0 else "_ki"
		isi["lengan" + sisi] = _lengan(s)
		isi["hasta" + sisi] = _hasta(s)
		isi["tangan" + sisi] = Rangka.besarkan(_kepal() if s > 0.0 else _tangan_bebas(), Vector3.ONE * 1.12, Vector3(0, -0.088, 0) if s > 0.0 else Vector3.ZERO)
		isi["paha" + sisi] = _paha(s)
		isi["betis" + sisi] = _betis(s)
		isi["telapak" + sisi] = Rangka.besarkan(_sepatu(s), Vector3(1.24, 1.16, 1.22), Vector3(0, -MATA_KAKI, 0))
	return isi


## Bagian tengah celemek tergantung sendiri, jadi tidak ikut terangkat bersama paha.
static func gantung() -> Dictionary:
	return {
		"celemek": {"pada": "panggul", "di": Vector3(0, -0.06, -0.128), "ikut": 0.12, "dorong": 0.86, "ayun": 0.5},
		"ujung": {"pada": "celemek", "di": Vector3(0, -0.31, -0.004), "ikut": 0.3, "ayun": 0.9},
		"ekor_ka": {"pada": "panggul", "di": Vector3(0.012, 0.04, 0.105), "ikut": 0.2, "ayun": 1.0},
		"ekor_ki": {"pada": "panggul", "di": Vector3(-0.012, 0.04, 0.105), "ikut": 0.26, "ayun": 0.8},
	}


static func _besarkan(m: ArrayMesh) -> ArrayMesh:
	return Rangka.besarkan(m, Vector3.ONE * BESAR, Vector3(0, -0.06, 0), 0.34)


## Ekor jaket panjang yang terbelah di tengah, ujungnya runcing dan lapisannya merah tua.
static func _ekor(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = Color(1.25, 1.25, 1.3, 0.0)
	var luar: Array[PackedVector3Array] = []
	var dalam: Array[PackedVector3Array] = []
	for r: Array in [[0.05, 0.118, 0.0], [-0.12, 0.128, 0.03], [-0.32, 0.132, 0.055], [-0.5, 0.118, 0.07], [-0.66, 0.085, 0.085]]:
		var b: PackedVector3Array = PackedVector3Array()
		var d: PackedVector3Array = PackedVector3Array()
		for k: int in 5:
			var t: float = float(k) / 4.0
			var y: float = float(r[0]) + (0.0 if float(r[0]) > -0.45 else (t - 0.35) * 0.16)
			var p: Vector3 = Vector3(t * float(r[1]) * s, y, float(r[2]) - t * t * 0.075 + (0.012 if k % 2 == 0 else -0.01) * clampf(-float(r[0]) * 3.0, 0.0, 1.0))
			b.append(p)
			d.append(p - Vector3(0, 0, 0.011))
		luar.append(b)
		dalam.append(d)
	_lembar(a, luar, Vector3(0, 0, -0.01), [0.8, 1.0, 1.05, 1.1, 1.3], 0.4, false, Rect2(0.02, 0.64, 0.46, 0.34), DOUBLET)
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, _w("5e1519"), 4.0)
	for i: int in 4:
		for k: int in 4:
			var w: Color = a.warna * ([0.5, 0.75, 0.9, 1.0][i] as float)
			a.segiempat(dalam[i][k], dalam[i][k + 1], dalam[i + 1][k + 1], dalam[i + 1][k], Vector3(0, 0, -1), w, w, w, w)
	# Kelim terang di belahannya, dan satu kancing kuningan di pangkal.
	a.warna = _w("7d788c")
	for i: int in 4:
		a.batang(luar[i][0], luar[i + 1][0], [[0.0, 0.006], [1.0, 0.006]], 3)
	a.warna = _w("d9aa56")
	a.balok(Vector3(0.05 * s, 0.015, 0.012), Vector3(0.024, 0.024, 0.014), Basis(Vector3.BACK, PI / 4.0))
	return a.jadi()


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _abu(1.0)
	a.uv_khusus = _lilit(DOUBLET, 0.0, 1.0, 0.44, -0.07)
	a.sambung([
		_iris(-0.07, 0.122, 0.1, 0.082, 10), _iris(0.02, 0.112, 0.1, 0.078, 10), _iris(0.11, 0.128, 0.118, 0.088, 10), _iris(0.22, 0.152, 0.122, 0.104, 10),
		_iris(0.32, 0.17, 0.108, 0.114, 10), _iris(0.39, 0.158, 0.082, 0.102, 10), _iris(0.44, 0.1, 0.064, 0.08, 10)], [0.65, 0.75, 0.9, 1.0, 1.0, 1.0, 0.8], false)
	# Kerah tegak di bawah ruff.
	a.sambung([_iris(0.42, 0.075, 0.066, 0.07), _iris(0.53, 0.054, 0.05, 0.058)], [0.6, 0.5])
	a.uv_khusus = Callable()
	# Kancing rapat dari ruff sampai celemek.
	a.pakai(Adonan.Sel.POLOS, _w("c79a4c"))
	for i: int in 5:
		var y: float = 0.41 - float(i) * 0.031
		var p: Vector3 = Vector3(0.002, y, -0.082 - float(i) * 0.0075)
		for k: int in 4:
			var s: float = TAU * float(k) / 4.0
			a.segitiga(p + Vector3(cos(s), sin(s), 0) * 0.013, p + Vector3(-sin(s), cos(s), 0) * 0.013, p + Vector3(0, 0, -0.012), Vector3(cos(s + PI / 4.0), sin(s + PI / 4.0), -1))
	_dada_celemek(a)
	_ruff(a)
	return a.jadi()


## Bagian atas celemek disematkan ke satu kancing, lalu melebar sampai pinggang.
static func _dada_celemek(a: Adonan) -> void:
	a.warna = _abu(1.0)
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.275, 0.05, 0.123, 0.004], [0.24, 0.078, 0.129, 0.014], [0.15, 0.1, 0.133, 0.022], [0.05, 0.112, 0.122, 0.034], [-0.05, 0.122, 0.118, 0.045]]:
		var b: PackedVector3Array = PackedVector3Array()
		for k: int in 5:
			var t: float = float(k - 2) * 0.5
			b.append(Vector3(t * float(r[1]), float(r[0]) - absf(t) * 0.012, -float(r[2]) + t * t * float(r[3])))
		baris.append(b)
	_lembar(a, baris, Vector3(0, 0, 0.012), [1.12, 1.05, 1.0, 0.95, 0.8], 0.4, false, Rect2(0.0, 0.0, 0.5, 0.375))
	a.uv_khusus = Callable()
	# Tali celemek dari sudut atas ke tengkuk.
	a.pakai(Adonan.Sel.POLOS, _w("8f7a62"))
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0.07 * s, 0.24, -0.124), Vector3(0.088 * s, 0.43, -0.07), [[0.0, 0.009, 0.005], [1.0, 0.009, 0.005]], 4)
		# Di punggung kedua talinya menyilang di atas deretan ruas yang menonjol dari kain.
		a.warna = _w("a89272")
		var q: Array[Vector3] = [Vector3(0.09 * s, 0.415, 0.082), Vector3(0.062 * s, 0.33, 0.121), Vector3(0.0, 0.215, 0.115 + 0.006 * s), Vector3(-0.062 * s, 0.11, 0.092), Vector3(-0.084 * s, 0.03, 0.074)]
		for k: int in 4:
			a.batang(q[k], q[k + 1], [[0.0, 0.0135, 0.006], [1.0, 0.0135, 0.006]], 4, [1.0, 0.9])
		a.warna = _w("8f7a62")
	a.warna = _w("d9aa56")
	a.balok(Vector3(0, 0.215, 0.124), Vector3(0.036, 0.036, 0.012), Basis(Vector3.BACK, PI / 4.0))
	for k: int in 6:
		var y: float = 0.39 - float(k) * 0.036 - (0.05 if k > 3 else 0.0)
		a.warna = _w("6a6578") if k % 2 == 0 else _w("575265")
		a.balok(Vector3(0, y, 0.112 - absf(y - 0.3) * 0.12), Vector3(0.034, 0.024, 0.026), Basis(Vector3.RIGHT, 0.3), 0.6)


## Kerah ruff: dua lembar berlipat yang bertemu berselang-seling, sehingga tepinya
## membentuk deretan lubang belah ketupat.
static func _ruff(a: Adonan) -> void:
	const LIPAT: int = 16
	var n: int = LIPAT * 2
	var b: Basis = Basis(Vector3.RIGHT, -0.4)
	var di: Vector3 = Vector3(0, 0.462, 0.0)
	var balik: Basis = b.inverse()
	a.warna = _abu(1.0)
	a.uv_khusus = func(p: Vector3, m: Vector3) -> Vector3:
		var q: Vector3 = balik * (p - di)
		var s: float = atan2(q.x, -q.z)
		var arah: Vector3 = balik * m
		if Vector2(arah.x, arah.z).length() > 0.7:
			return Vector3(0.05, 0.03, float(KECIL))
		return Vector3(0.5 + s / TAU * 4.0 if absf(s) < 3.05 else 0.5, clampf(Vector2(q.x / 0.232, q.z / 0.212).length(), 0.05, 0.98) * 0.375, float(KECIL))
	var titik: Callable = func(k: int, r: float, h: float) -> Vector3:
		var s: float = TAU * float(posmod(k, n)) / float(n)
		var g: float = 1.0 + 0.025 * sin(float(posmod(k, n)) * 2.3)
		return b * Vector3(sin(s) * 0.232 * r * g, h, -cos(s) * 0.212 * r * g) + di
	for k: int in n:
		var puncak: bool = k % 2 == 0
		var ha: float = 0.04 if puncak else 0.004
		var hb: float = 0.004 if puncak else 0.04
		var ga: Color = _abu(1.0 if puncak else 0.62)
		var gb: Color = _abu(0.62 if puncak else 1.0)
		var dalam: Color = _abu(0.5)
		for t: float in [1.0, -1.0]:
			var m: float = 1.0 if t > 0.0 else 0.6
			var luar: Vector3 = b * Vector3(0, t, 0)
			a.segiempat(titik.call(k, 0.3, 0.016 * t), titik.call(k + 1, 0.3, 0.016 * t), titik.call(k + 1, 1.0, hb * t), titik.call(k, 1.0, ha * t), luar, dalam * m, dalam * m, gb * m, ga * m)
		var p: Vector3 = titik.call(k, 0.95, 0.0) - di
		a.segiempat(titik.call(k, 0.95, ha), titik.call(k + 1, 0.95, hb), titik.call(k + 1, 0.95, -hb), titik.call(k, 0.95, -ha), p, _abu(0.5), _abu(0.5), _abu(0.4), _abu(0.4))


static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _abu(1.0)
	a.uv_khusus = _lilit(KAKI, 0.0, 0.36, 0.1, -0.13)
	a.sambung([_iris(0.1, 0.113, 0.09, 0.08), _iris(0.03, 0.142, 0.1, 0.108), _iris(-0.05, 0.15, 0.098, 0.114), _iris(-0.12, 0.115, 0.07, 0.085)], [0.7, 0.85, 0.75, 0.45], false)
	# Rumbai doublet: lembar-lembar bersudut yang bertumpuk di sekeliling pinggang.
	a.uv_khusus = _lilit(DOUBLET, 0.62, 0.98, 0.12, -0.08)
	for i: int in 7:
		var s: float = lerpf(0.72, TAU - 0.72, float(i) / 6.0)
		var turun: float = -0.05 - 0.016 * float(i % 2) - 0.02 * absf(cos(s * 0.5))
		var baris: Array[PackedVector3Array] = []
		for r: Array in [[0.125, 0.117, 0.092, 0.36], [0.05, 0.15, 0.12, 0.4], [turun, 0.186, 0.152, 0.36]]:
			var b: PackedVector3Array = PackedVector3Array()
			for t: float in [-1.0, 1.0]:
				b.append(Vector3(sin(s + t * float(r[3])) * float(r[1]), float(r[0]) - (0.014 if t > 0.0 and float(r[0]) < 0.0 else 0.0), -cos(s + t * float(r[3])) * float(r[2])))
			baris.append(b)
		_lembar(a, baris, -Vector3(sin(s), 0, -cos(s)) * 0.011, [0.8, 1.05, 1.25], 0.3, false)
	# Celemek di depan pinggul, membungkus sampai ke samping.
	var kain: Array[PackedVector3Array] = []
	for r: Array in [[0.125, 0.122, 0.125], [0.06, 0.158, 0.138], [-0.03, 0.188, 0.146], [-0.115, 0.2, 0.147]]:
		var b: PackedVector3Array = PackedVector3Array()
		for k: int in 7:
			var s: float = (float(k) - 3.0) / 3.0 * 1.3
			b.append(Vector3(sin(s) * float(r[1]), float(r[0]), -cos(s) * float(r[2]) - (0.008 if k % 2 else 0.0) * (0.13 - float(r[0])) * 6.0))
		kain.append(b)
	_lembar(a, kain, Vector3(0, 0, 0.011), [0.85, 1.0, 1.0, 0.9], 0.4, false, Rect2(0.5, 0.0, 0.5, 0.375))
	a.uv_khusus = Callable()
	# Tali pinggang, simpul di belakang, dan dua ekor pita.
	a.pakai(Adonan.Sel.POLOS, _w("4a3024"))
	a.sambung([_iris(0.096, 0.14, 0.14, 0.104, 10), _iris(0.13, 0.132, 0.136, 0.099, 10)], [0.85, 1.2], false)
	a.warna = _w("d9aa56")
	a.balok(Vector3(0.0, 0.113, -0.14), Vector3(0.05, 0.044, 0.008))
	a.warna = _w("2a1b15")
	a.balok(Vector3(0.0, 0.113, -0.144), Vector3(0.028, 0.024, 0.006))
	a.warna = _w("a08a6c")
	for s: float in [-1.0, 1.0]:
		a.sambung([_geser(Adonan.cincin(Vector3.ZERO, Vector3.RIGHT, 0.008, 0.012, 4), Basis.IDENTITY, Vector3(0.005 * s, 0.112, 0.108)), Adonan.cincin(Vector3(0.05 * s, 0.13, 0.125), Vector3.RIGHT, 0.028, 0.01, 4), Adonan.cincin(Vector3(0.082 * s, 0.112, 0.116), Vector3.RIGHT, 0.016, 0.006, 4)], [0.7, 1.0, 1.1])
		a.batang(Vector3(0.008 * s, 0.11, 0.115), Vector3(0.042 * s, -0.17, 0.165), [[0.0, 0.008, 0.005], [0.5, 0.014, 0.004], [1.0, 0.017, 0.004]], 4, [0.8, 1.0, 1.1])
	a.balok(Vector3(0, 0.112, 0.115), Vector3(0.026, 0.03, 0.02))
	# Saku alat di pinggang kiri depan: penjepit, pisau kecil, kait, dan gunting.
	a.pakai(Adonan.Sel.POLOS, _w("6e5644"))
	var saku: Basis = Basis(Vector3.UP, 0.42) * Basis(Vector3.BACK, 0.05)
	a.balok(saku * Vector3(0, 0.0, 0) + Vector3(-0.088, -0.045, -0.142), Vector3(0.11, 0.09, 0.03), saku, 1.06)
	a.warna = _w("ab9475")
	a.balok(Vector3(-0.0885, -0.003, -0.143), Vector3(0.118, 0.014, 0.036), saku)
	for t: Array in [[-0.034, 0.078, "c79a4c", 0.008], [-0.002, 0.108, "d5dae4", 0.007], [0.032, 0.066, "4a3226", 0.01]]:
		a.warna = _w(str(t[2]))
		var p: Vector3 = saku * Vector3(float(t[0]), 0, 0) + Vector3(-0.088, 0.0, -0.143)
		a.batang(p, p + Vector3(float(t[0]) * 0.25, float(t[1]), -0.012), [[0.0, float(t[3]) * 0.8], [0.62, float(t[3]) * 0.9], [1.0, float(t[3]) * 1.8]], 4)
	return a.jadi()


static func _celemek_tengah() -> ArrayMesh:
	return _tirai_celemek([[0.03, 0.1, 0.0], [-0.09, 0.118, 0.4], [-0.2, 0.13, 0.7], [-0.31, 0.138, 0.9]], 0.375, 0.29, false)


## Separuh bawah celemek, tergantung di ujung separuh atasnya.
static func _celemek_ujung() -> ArrayMesh:
	return _tirai_celemek([[0.006, 0.138, 0.9], [-0.1, 0.142, 1.0], [-0.21, 0.146, 1.15], [-0.32, 0.15, 1.3]], 0.665, 0.335, true)


static func _tirai_celemek(ukur: Array, v0: float, v: float, robek: bool) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = Color(1.12, 1.08, 1.02, 0.05)
	var baris: Array[PackedVector3Array] = []
	for i: int in ukur.size():
		var r: Array = ukur[i]
		var b: PackedVector3Array = PackedVector3Array()
		for k: int in 7:
			var t: float = (float(k) - 3.0) / 3.0
			var tepi: float = ([0.02, -0.03, 0.016, -0.012, -0.034, 0.01, -0.016][k] if robek and i == ukur.size() - 1 else 0.0)
			b.append(Vector3(t * float(r[1]), float(r[0]) + tepi, t * t * 0.045 + ([0.012, -0.022, 0.016, -0.02, 0.014, -0.026, 0.014][k] as float) * float(r[2])))
		baris.append(b)
	_lembar(a, baris, Vector3(0, 0, 0.01), [0.9, 1.0, 1.0, 0.92], 0.35, true, Rect2(0.0, v0, 0.5, v))
	return a.jadi()


static func _uv_topeng(p: Vector3, n: Vector3) -> Vector3:
	if absf(n.x) > 0.86 or n.z > -0.1:
		return Vector3(clampf(0.5 + p.z * 4.0, 0.02, 0.98), clampf(0.8 + (0.13 - p.y) * 0.22, 0.79, 0.85), float(TOPENG))
	return Vector3(clampf(0.5 + p.x / 0.168, 0.01, 0.99), clampf((0.13 - p.y) / 0.2, 0.01, 0.985) * 0.74, float(TOPENG))


static func _kepala() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Tengkuk dan belakang kepala: rambut pendek gelap yang disisir rapi.
	a.pakai(Adonan.Sel.POLOS, _w("3a3640"), 5.0)
	a.sambung([_iris(-0.075, 0.046, 0.03, 0.058), _iris(-0.03, 0.068, 0.05, 0.088), _iris(0.04, 0.076, 0.06, 0.103), _iris(0.13, 0.07, 0.07, 0.096)], [0.5, 0.8, 1.0, 0.75])
	a.pakai(Adonan.Sel.POLOS, _w("9c8c7e"), 5.0)
	a.sambung([_iris(-0.16, 0.044, 0.044, 0.048, 7), _iris(-0.05, 0.048, 0.05, 0.06, 7)], [0.5, 0.75], false)
	_topeng(a)
	_kaca(a)
	_topi(a)
	return a.jadi()


static func _topeng(a: Adonan) -> void:
	a.warna = _abu(1.0)
	a.uv_khusus = _uv_topeng
	# [y, setengah lebar, letak depan di 0, 1/4, 1/2, 3/4, dan tepi].
	var baris: Array[PackedVector3Array] = []
	for r: Array in [
		[0.128, 0.066, 0.09, 0.089, 0.083, 0.066, 0.028], [0.092, 0.076, 0.108, 0.108, 0.105, 0.084, 0.03], [0.07, 0.078, 0.1, 0.092, 0.09, 0.076, 0.028],
		[0.042, 0.079, 0.1, 0.082, 0.08, 0.072, 0.024], [0.014, 0.079, 0.106, 0.094, 0.1, 0.086, 0.02], [-0.016, 0.071, 0.108, 0.103, 0.096, 0.072, 0.016], [-0.05, 0.057, 0.106, 0.101, 0.088, 0.058, 0.012]]:
		var b: PackedVector3Array = PackedVector3Array()
		for k: int in 9:
			var t: float = float(k - 4) * 0.25
			var z: float = float(r[2 + absi(k - 4)])
			# Alis kanan lebih tinggi, dan tepi bawahnya naik ke samping.
			var y: float = float(r[0]) + (0.007 * t if float(r[0]) > 0.05 else 0.0) + (absf(t) * 0.014 if float(r[0]) < -0.04 else 0.0)
			b.append(Vector3(t * float(r[1]), y, -z))
		baris.append(b)
	_lembar(a, baris, Vector3(0, 0, 0.011), [0.8, 1.0, 0.78, 0.85, 1.0, 0.95, 0.85], 0.25, false)
	# Paruh pendek yang menunduk. Punggungnya tajam, sisinya dijahit.
	var paruh: Callable = func(p: Vector3, n: Vector3) -> Vector3:
		return Vector3(clampf((-0.085 - p.z) / 0.15, 0.02, 0.98), 0.77 + clampf(0.5 - n.y * 0.5 if absf(n.y) > 0.8 else (0.05 - p.y + (-0.1 - p.z) * -0.62) / 0.11, 0.02, 0.98) * 0.21, float(TOPENG))
	a.uv_khusus = paruh
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.012, 0.086, 0.046, 0.056, 0.048, 0.0], [0.002, 0.13, 0.036, 0.045, 0.037, 0.25], [-0.022, 0.178, 0.024, 0.032, 0.026, 0.55], [-0.052, 0.21, 0.011, 0.017, 0.015, 0.9], [-0.078, 0.225, 0.003, 0.004, 0.004, 1.1]]:
		var b: Basis = Basis(Vector3.RIGHT, -float(r[5]))
		var q: PackedVector3Array = PackedVector3Array()
		for v: Vector2 in [Vector2(-0.22, 1.0), Vector2(0.22, 1.0), Vector2(1.0, 0.05), Vector2(0.62, -0.9), Vector2(-0.62, -0.9), Vector2(-1.0, 0.05)]:
			q.append(Vector3(0, float(r[0]), -float(r[1])) + b * Vector3(v.x * float(r[2]), v.y * (float(r[3]) if v.y > 0.0 else float(r[4])), 0))
		c.append(q)
	a.sambung(c, [0.8, 1.0, 1.0, 0.95, 0.8])
	a.uv_khusus = Callable()
	# Gigi atas yang terlalu rata, mengintip dari bawah topeng.
	a.pakai(Adonan.Sel.POLOS, _w("bcae9c"), 6.0)
	a.sambung([_iris(-0.05, 0.055, 0.0965, 0.045, 8), _iris(-0.018, 0.066, 0.09, 0.06, 8)], [0.75, 0.45], false)
	a.warna = _w("260d10")
	a.sambung([_iris(-0.086, 0.044, 0.084, 0.02, 8), _iris(-0.048, 0.051, 0.095, 0.02, 8)], [0.7, 1.0], false)
	_gigi(a, -0.05, -0.068, 0.052, 0.098, 0.004)
	# Dua tali topeng dan gespernya di belakang kepala.
	a.pakai(Adonan.Sel.POLOS, _w("b39a78"))
	for t: Array in [[0.05, 0.0], [-0.01, -0.35]]:
		var atas: PackedVector3Array = PackedVector3Array()
		var bawah: PackedVector3Array = PackedVector3Array()
		for k: int in 7:
			var s: float = lerpf(1.45, TAU - 1.45, float(k) / 6.0)
			var q: Vector3 = Vector3(sin(s) * 0.083, float(t[0]) + (0.107 * -cos(s)) * float(t[1]) * 0.0 - (0.02 if float(t[1]) < 0.0 else 0.0) * maxf(0.0, -cos(s)), -cos(s) * 0.111)
			atas.append(q + Vector3(0, 0.009, 0))
			bawah.append(q - Vector3(0, 0.009, 0))
		for k: int in 6:
			a.segiempat(atas[k], atas[k + 1], bawah[k + 1], bawah[k], (atas[k] + atas[k + 1]) * Vector3(1, 0, 1))
	a.warna = _w("c79a4c")
	a.balok(Vector3(0, 0.05, 0.112), Vector3(0.03, 0.03, 0.01))


## Deretan gigi pada busur rahang.
static func _gigi(a: Adonan, atas: float, bawah: float, lebar: float, depan: float, sela: float) -> void:
	for i: int in 10:
		var w: Color = _w("e6dcc2", 1.0 - 0.06 * float(i % 3) - 0.35 * absf(float(i) - 4.5) / 4.5)
		var s0: float = (float(i) - 5.0) / 5.0 * 1.25
		var s1: float = s0 + 0.25 - sela * 12.0
		var p: Vector3 = Vector3(sin(s0) * lebar, 0, -cos(s0) * 0.05 - (depan - 0.05))
		var q: Vector3 = Vector3(sin(s1) * lebar, 0, -cos(s1) * 0.05 - (depan - 0.05))
		a.segiempat(p + Vector3(0, atas, 0), q + Vector3(0, atas, 0), q + Vector3(0, bawah, 0.002), p + Vector3(0, bawah, 0.002), Vector3((p.x + q.x) * 6.0, 0, -1), w, w, w.darkened(0.3), w.darkened(0.3))


## Kaca kanan besar dan memantulkan cahaya. Kaca kiri kecil, dan matanya melotot.
static func _kaca(a: Adonan) -> void:
	for m: Array in [[Vector3(0.0425, 0.046, -0.084), 0.032, Vector3(0.14, 0.03, -1.0), true], [Vector3(-0.0405, 0.042, -0.08), 0.0275, Vector3(-0.2, -0.05, -1.0), false]]:
		var p: Vector3 = m[0]
		var r: float = m[1]
		var d: Vector3 = (m[2] as Vector3).normalized()
		var ujung: Vector3 = p + d * (0.042 if m[3] else 0.05)
		a.pakai(Adonan.Sel.POLOS, _w("8d6a32"))
		a.sambung([Adonan.cincin(p, d, r * 1.3, r * 1.3, 8), Adonan.cincin(ujung - d * 0.012, d, r * 1.1, r * 1.1, 8)], [0.45, 0.9], false)
		a.warna = _w("d9aa56")
		a.sambung([Adonan.cincin(ujung - d * 0.013, d, r * 1.3, r * 1.3, 8), Adonan.cincin(ujung, d, r * 1.24, r * 1.24, 8)], [0.75, 1.0], false)
		var tepi: PackedVector3Array = Adonan.cincin(ujung, d, r * 1.24, r * 1.24, 8)
		var kaca: PackedVector3Array = Adonan.cincin(ujung + d * 0.0005, d, r * 0.96, r * 0.96, 8)
		for k: int in 8:
			var l: int = (k + 1) % 8
			a.segiempat(tepi[k], tepi[l], kaca[l], kaca[k], d)
		if m[3]:
			for k: int in 8:
				var terang: bool = kaca[k].y + kaca[(k + 1) % 8].y > ujung.y * 2.0 + 0.008
				var w: Color = _w("f4fff2", 1.0, 0.85) if terang else _w("8fbfae", 1.0, 0.45)
				a.segitiga(ujung + d * 0.001, kaca[k], kaca[(k + 1) % 8], d, w, w, w)
		else:
			for k: int in 8:
				a.segitiga(ujung + d * 0.001, kaca[k], kaca[(k + 1) % 8], d, _w("fff0dc", 1.0, 0.6), _w("e0402e", 1.0, 0.55), _w("e0402e", 1.0, 0.55))
			var biji: PackedVector3Array = Adonan.cincin(ujung + d * 0.003, d, r * 0.36, r * 0.36, 6)
			for k: int in range(1, 5):
				a.segitiga(biji[0], biji[k], biji[k + 1], d, _w("0c0a0c"), _w("0c0a0c"), _w("0c0a0c"))


static func _topi(a: Adonan) -> void:
	a.warna = _abu(1.0)
	a.uv_khusus = _lilit(KECIL, 0.76, 0.99, 0.47, 0.12)
	# Batok tinggi yang sedikit penyok dan condong ke belakang.
	a.sambung([
		_iris(0.112, 0.088, 0.096, 0.108, 9), _iris(0.17, 0.085, 0.092, 0.1, 9, 0.001, 0.006), _iris(0.31, 0.072, 0.077, 0.079, 9, 0.008, 0.018),
		_geser(_iris(0.0, 0.064, 0.068, 0.07, 9), Basis(Vector3.BACK, 0.1), Vector3(0.017, 0.43, 0.03))], [0.8, 1.0, 1.2, 1.5])
	a.uv_khusus = Callable()
	# Tepi lebar, melengkung sedikit di kedua sisi.
	a.pakai(Adonan.Sel.POLOS, _w("33303c"), 4.0)
	var n: int = 11
	var pinggir: Callable = func(k: int, r: float) -> Vector3:
		var s: float = TAU * (float(posmod(k, n)) + 0.5) / float(n)
		return Vector3(sin(s) * 0.205 * r, 0.122 + (0.03 * sin(s) * sin(s) - 0.014 * cos(s) * cos(s)) * r * r, -cos(s) * (0.185 if cos(s) > 0.0 else 0.2) * r)
	for k: int in n:
		var p: Vector3 = pinggir.call(k, 1.0)
		var q: Vector3 = pinggir.call(k + 1, 1.0)
		var pd: Vector3 = pinggir.call(k, 0.42)
		var qd: Vector3 = pinggir.call(k + 1, 0.42)
		var t: Vector3 = Vector3(0, 0.012, 0)
		a.segiempat(p + t, q + t, qd + t, pd + t, Vector3.UP, _w("66617a"), _w("66617a"), _w("2b2834"), _w("2b2834"))
		a.segiempat(p, q, qd, pd, Vector3.DOWN, _w("2c2934"), _w("2c2934"), _w("141219"), _w("141219"))
		a.segiempat(p, q, q + t, p + t, p + q, _w("aaa5b8"), _w("aaa5b8"), _w("cfcad9"), _w("cfcad9"))
	# Pita topi dan gesper kuningan.
	a.warna = _w("77727f")
	a.sambung([_iris(0.128, 0.09, 0.098, 0.109, 9, 0.0, 0.001), _iris(0.166, 0.0875, 0.0955, 0.104, 9, 0.001, 0.005)], [0.75, 1.0], false)
	a.warna = _w("d9aa56")
	a.balok(Vector3(0.0, 0.148, -0.095), Vector3(0.044, 0.036, 0.01))
	a.warna = _w("2a2630")
	a.balok(Vector3(0.0, 0.148, -0.099), Vector3(0.024, 0.018, 0.01))


## Rahang telanjang di bawah topeng. Kulitnya pucat dan giginya terlalu rata.
static func _rahang() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, _w("bcae9c"), 6.0)
	a.sambung([_iris(-0.106, 0.024, 0.088, -0.02, 8), _iris(-0.09, 0.043, 0.099, 0.02, 8), _iris(-0.072, 0.054, 0.094, 0.04, 8), _iris(-0.036, 0.064, 0.05, 0.05, 8)], [0.6, 0.9, 1.0, 0.7])
	# Bibirnya tidak ada: gusi gelap, lalu deretan gigi.
	a.warna = _w("3d1517")
	a.sambung([_iris(-0.074, 0.0515, 0.0968, 0.0, 8), _iris(-0.054, 0.0515, 0.0958, 0.0, 8)], [1.0, 1.0], false)
	_gigi(a, -0.056, -0.071, 0.0515, 0.0975, 0.005)
	return a.jadi()


static func _lengan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _abu(1.0)
	a.uv_khusus = _lilit(LENGAN, 0.0, 0.37, 0.05, -0.36, 2.0)
	# Bahu bersudut, otot depan, lalu menyempit ke siku.
	a.sambung([
		_iris(0.053, 0.014, 0.014, 0.014, 8, -0.014 * s), _iris(0.025, 0.05, 0.05, 0.052, 8, -0.004 * s), _iris(-0.045, 0.054, 0.056, 0.056), _iris(-0.13, 0.048, 0.056, 0.05, 8, 0.0, -0.002),
		_iris(-0.23, 0.041, 0.044, 0.046), _iris(-0.31, 0.039, 0.039, 0.046), _iris(-0.355, 0.033, 0.03, 0.04)], [0.9, 1.05, 1.0, 1.0, 0.9, 0.8, 0.5], false)
	# Sayap bahu: lembar kaku bergerigi yang menutup sambungan lengan.
	a.uv_khusus = _lilit(DOUBLET, 0.0, 0.2, 0.05, -0.06)
	for i: int in 5:
		var t: float = (PI * 0.5 + (float(i) - 2.0) * 0.62) * s
		var baris: Array[PackedVector3Array] = []
		for r: Array in [[0.056, 0.03, 0.34], [0.03, 0.062, 0.33], [-0.036 - 0.012 * float(i % 2), 0.082, 0.27]]:
			var b: PackedVector3Array = PackedVector3Array()
			for k: float in [-1.0, 1.0]:
				b.append(Vector3(sin(t + k * float(r[2])) * float(r[1]), float(r[0]), -cos(t + k * float(r[2])) * float(r[1])))
			baris.append(b)
		_lembar(a, baris, -Vector3(sin(t), 0, -cos(t)) * 0.009, [0.9, 1.25, 1.5], 0.3, false)
	return a.jadi()


static func _hasta(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _abu(1.0)
	# Siku: kain hitam yang berkerut keluar dari mulut sarung tangan.
	a.uv_khusus = _lilit(LENGAN, 0.02, 0.36, 0.06, -0.04, 2.0)
	a.sambung([_iris(0.045, 0.03, 0.024, 0.036), _iris(0.015, 0.042, 0.036, 0.052), _iris(-0.04, 0.042, 0.042, 0.046)], [0.7, 0.9, 0.5], false)
	a.uv_khusus = _lilit(LENGAN, 0.38, 0.745, 0.02, -0.31)
	# Mulut sarung tangan melebar: tinggi di sisi siku, rendah di lipatan dalam.
	var mulut: PackedVector3Array = _iris(0.0, 0.066, 0.056, 0.066)
	for i: int in mulut.size():
		mulut[i].y = -0.022 + mulut[i].z * 0.5
	var leher: PackedVector3Array = _iris(-0.07, 0.048, 0.046, 0.05)
	a.sambung([mulut, leher], [1.1, 0.85], false)
	var dalam: PackedVector3Array = PackedVector3Array()
	for p: Vector3 in mulut:
		dalam.append(Vector3(p.x * 0.62, p.y - 0.03, p.z * 0.62))
	for k: int in mulut.size():
		var l: int = (k + 1) % mulut.size()
		a.segiempat(mulut[k], mulut[l], dalam[l], dalam[k], Vector3.UP * 1.0 - (mulut[k] + mulut[l]) * 3.0, _abu(0.5), _abu(0.5), _abu(0.2), _abu(0.2))
	a.sambung([leher, _iris(-0.11, 0.047, 0.05, 0.047, 8, 0.002 * s), _iris(-0.18, 0.039, 0.042, 0.037), _iris(-0.25, 0.029, 0.027, 0.028), _iris(-0.32, 0.027, 0.022, 0.024)], [0.85, 1.05, 1.0, 0.95, 0.85], false)
	a.uv_khusus = Callable()
	# Tali pengikat dan gesper kecil di atas pergelangan.
	a.pakai(Adonan.Sel.POLOS, _w("3a2418"))
	a.sambung([_iris(-0.222, 0.037, 0.037, 0.036), _iris(-0.242, 0.035, 0.034, 0.034)], [1.2, 0.8], false)
	a.warna = _w("d9aa56")
	a.balok(Vector3(0.037 * s, -0.232, -0.006), Vector3(0.008, 0.028, 0.024))
	return a.jadi()


static func _uv_basah(p: Vector3, n: Vector3) -> Vector3:
	var k: Vector3 = n.abs()
	return Vector3((p.z if k.x > k.z else p.x) * 5.0 + 0.3, 0.77 + clampf(-p.y / 0.2, 0.0, 1.0) * 0.21, float(LENGAN))


## Jari dari beberapa ruas dengan sendi yang sedikit menonjol.
static func _jari(a: Adonan, titik: Array[Vector3], r: float) -> void:
	var c: Array[PackedVector3Array] = []
	var terang: Array[float] = []
	for i: int in titik.size():
		var d: Vector3 = (titik[mini(i + 1, titik.size() - 1)] - titik[maxi(i - 1, 0)])
		var k: float = [1.0, 1.06, 0.92, 0.6][i + (4 - titik.size())]
		c.append(Adonan.cincin(titik[i], d, r * k, r * k, 4, Vector3.RIGHT, PI / 4.0 * 0.0))
		terang.append([0.7, 1.1, 0.95, 1.2][i + (4 - titik.size())])
	a.sambung(c, terang)


## Tangan kiri: telunjuk lurus, jari lain melengkung halus seperti sedang menunjuk urat.
static func _tangan_bebas() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _abu(1.0)
	a.uv_khusus = _uv_basah
	# Telapak menghadap ke +X (dalam) lalu diputar setengah menengadah.
	var b: Basis = Basis(Vector3.UP, 0.75)
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.018, 0.021, 0.024, 0.0], [-0.012, 0.018, 0.027, 0.0], [-0.05, 0.016, 0.039, 0.0], [-0.084, 0.014, 0.041, -0.001], [-0.096, 0.01, 0.036, -0.001]]:
		c.append(_geser(_iris(float(r[0]), float(r[1]), float(r[2]), float(r[2]), 6, 0.0, float(r[3])), b, Vector3.ZERO))
	a.sambung(c, [0.75, 0.9, 1.05, 1.0, 0.8])
	for i: int in 4:
		var z: float = [-0.03, -0.0105, 0.0095, 0.0285][i]
		var l: float = [0.082, 0.088, 0.081, 0.064][i]
		var tekuk: Array = [[4.0, 8.0, 8.0], [16.0, 26.0, 18.0], [34.0, 44.0, 26.0], [44.0, 50.0, 30.0]][i]
		var t: Array[Vector3] = [Vector3(0.0, [-0.086, -0.09, -0.088, -0.081][i], z)]
		var s: float = 0.0
		for k: int in 3:
			s += deg_to_rad(float(tekuk[k]))
			t.append(t[k] + Vector3(sin(s), -cos(s), z * 0.9) .normalized() * l * [0.46, 0.31, 0.23][k])
		for k: int in 4:
			t[k] = b * t[k]
		_jari(a, t, 0.0104 - 0.0012 * float(i / 3))
	var jempol: Array[Vector3] = [b * Vector3(0.006, -0.018, -0.022), b * Vector3(0.014, -0.05, -0.05), b * Vector3(0.018, -0.08, -0.06), b * Vector3(0.018, -0.102, -0.06)]
	_jari(a, jempol, 0.013)
	return a.jadi()


## Tangan kanan mengepal di gagang gergaji. Gagang lewat di (0, -genggam, 0).
static func _kepal() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _abu(1.0)
	a.uv_khusus = _uv_basah
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.018, 0.021, 0.024, 0.0], [-0.014, 0.019, 0.028, 0.004], [-0.05, 0.017, 0.04, 0.012], [-0.084, 0.016, 0.043, 0.019], [-0.1, 0.012, 0.039, 0.018]]:
		c.append(_iris(float(r[0]), float(r[1]), float(r[2]), float(r[2]), 6, float(r[3]), 0.0))
	a.sambung(c, [0.75, 0.9, 1.05, 1.0, 0.8])
	for i: int in 4:
		var z: float = [-0.032, -0.0108, 0.0105, 0.031][i]
		var p: float = [0.0, 0.004, 0.002, -0.003][i]
		_jari(a, [Vector3(0.027, -0.076, z * 1.06), Vector3(0.024, -0.112 - p, z * 1.06), Vector3(-0.02, -0.116 - p, z * 1.04), Vector3(-0.03, -0.08, z)] as Array[Vector3], 0.0102)
	_jari(a, [Vector3(-0.004, -0.02, -0.026), Vector3(-0.024, -0.05, -0.05), Vector3(-0.032, -0.082, -0.05), Vector3(-0.016, -0.106, -0.05)] as Array[Vector3], 0.015)
	return a.jadi()


static func _paha(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _abu(1.0)
	a.uv_khusus = _lilit(KAKI, 0.0, 0.37, 0.06, -0.53)
	a.sambung([
		_iris(0.06, 0.05, 0.06, 0.07), _iris(0.01, 0.076, 0.084, 0.094), _iris(-0.1, 0.082, 0.092, 0.092, 8, 0.004 * s), _iris(-0.25, 0.072, 0.086, 0.079, 8, 0.002 * s), _iris(-0.43, 0.058, 0.066, 0.065),
		_iris(-0.53, 0.05, 0.056, 0.05)], [0.6, 0.8, 0.95, 1.0, 0.95, 0.5], false)
	# Sisi celemek yang ikut terangkat bersama paha.
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[-0.03, 0.098, 0.108, 1.5], [-0.13, 0.108, 0.118, 1.5], [-0.24, 0.114, 0.124, 1.45], [-0.33, 0.118, 0.13, 1.4]]:
		var b: PackedVector3Array = PackedVector3Array()
		for k: int in 5:
			var t: float = (lerpf(0.22, float(r[3]), float(k) / 4.0)) * s
			var g: float = 1.0 + (0.07 if k % 2 else -0.02) * clampf(-float(r[0]) * 2.2, 0.0, 1.0)
			b.append(Vector3(sin(t) * float(r[1]) * g, float(r[0]), -cos(t) * float(r[2]) * g))
		baris.append(b)
	_lembar(a, baris, Vector3(-0.004 * s, 0, 0.01), [0.8, 1.0, 1.0, 0.95], 0.35, true, Rect2(0.5, 0.375, 0.5, 0.46))
	return a.jadi()


## Ujung celemek yang lepas dari paha. Titik nolnya di tepi depan lutut.
const LUTUT: Vector3 = Vector3(0, -0.45, -0.112)

static func _kelepak(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _abu(1.0)
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.012, 0.104, 0.0], [-0.06, 0.112, 0.01], [-0.135, 0.118, 0.018], [-0.2, 0.122, 0.026]]:
		var b: PackedVector3Array = PackedVector3Array()
		for k: int in 5:
			var t: float = lerpf(-0.66, 1.3, float(k) / 4.0) * s
			b.append(Vector3(sin(t) * float(r[1]), float(r[0]) + ([0.0, -0.03, 0.012, -0.016, 0.04][k] if float(r[0]) < -0.19 else 0.0), (1.0 - cos(t)) * 0.112 + (float(r[2]) if k % 2 else -float(r[2]))))
		baris.append(b)
	_lembar(a, baris, Vector3(0, 0, 0.01), [0.95, 1.05, 0.95, 0.82], 0.35, true, Rect2(0.5, 0.8, 0.5, 0.2))
	return a.jadi()


static func _betis(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _abu(1.0)
	# Ujung celana berkerut tepat di bawah lutut.
	a.uv_khusus = _lilit(KAKI, 0.12, 0.37, 0.05, -0.075)
	a.sambung([_iris(0.045, 0.036, 0.042, 0.036), _iris(0.012, 0.055, 0.066, 0.05), _iris(-0.04, 0.057, 0.063, 0.056), _iris(-0.075, 0.047, 0.05, 0.048)], [0.85, 1.05, 1.0, 0.6], false)
	# Betis: tulang kering tajam di depan, otot tinggi di belakang, pergelangan ramping.
	a.uv_khusus = _lilit(KAKI, 0.38, 0.745, -0.06, -0.5)
	a.sambung([
		_iris(-0.06, 0.043, 0.047, 0.05), _iris(-0.12, 0.05, 0.043, 0.073, 8, 0.003 * s), _iris(-0.19, 0.047, 0.041, 0.071, 8, 0.003 * s), _iris(-0.3, 0.033, 0.034, 0.045),
		_iris(-0.42, 0.025, 0.029, 0.029), _iris(-0.52, 0.03, 0.034, 0.036)], [0.6, 0.95, 1.05, 1.0, 1.0, 0.75], false)
	a.uv_khusus = Callable()
	# Pita lutut dengan simpul di sisi luar.
	a.pakai(Adonan.Sel.POLOS, _w("8f8b99"))
	a.sambung([_iris(-0.062, 0.053, 0.056, 0.054), _iris(-0.082, 0.052, 0.055, 0.054)], [1.1, 0.8], false)
	var p: Vector3 = Vector3(0.054 * s, -0.072, -0.01)
	a.balok(p, Vector3(0.016, 0.022, 0.02))
	for t: float in [-1.0, 1.0]:
		a.sambung([Adonan.cincin(p, Vector3.BACK, 0.006, 0.006, 4), Adonan.cincin(p + Vector3(0.012 * s, 0.012, 0.03 * t), Vector3.BACK, 0.006, 0.017, 4), Adonan.cincin(p + Vector3(0.008 * s, 0.0, 0.046 * t), Vector3.BACK, 0.004, 0.008, 4)], [0.8, 1.1, 1.2])
	a.batang(p, p + Vector3(0.014 * s, -0.09, 0.016), [[0.0, 0.004, 0.006], [1.0, 0.004, 0.015]], 4, [0.8, 1.1])
	return a.jadi()


static func _sepatu(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = _abu(1.0)
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3:
		return Vector3(0.5 + clampf(p.x * 5.0, -0.45, 0.45) if n.y > 0.4 else 0.5 + p.z * 2.0, 0.76 + clampf((0.02 - p.y) / 0.1, 0.02, 0.95) * 0.23, float(KAKI))
	# Irisan dari tumit ke ujung persegi: [z, setengah lebar, atas, bawah].
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.062, 0.024, 0.012, -0.052], [0.04, 0.034, 0.02, -0.056], [-0.02, 0.036, 0.006, -0.062], [-0.075, 0.039, -0.026, -0.078], [-0.14, 0.043, -0.046, -0.082], [-0.2, 0.034, -0.056, -0.08]]:
		var q: PackedVector3Array = PackedVector3Array()
		for v: Vector2 in [Vector2(-0.5, 1.0), Vector2(0.5, 1.0), Vector2(1.0, 0.45), Vector2(1.0, 0.0), Vector2(-1.0, 0.0), Vector2(-1.0, 0.45)]:
			q.append(Vector3(v.x * float(r[1]) + (0.006 * s if float(r[0]) < -0.1 else 0.0), lerpf(float(r[3]), float(r[2]), v.y), float(r[0])))
		c.append(q)
	a.sambung(c, [0.8, 0.9, 1.0, 1.0, 1.05, 1.1])
	a.uv_khusus = Callable()
	# Hak kayu dan sol.
	a.pakai(Adonan.Sel.POLOS, _w("6b4630"))
	a.balok(Vector3(0, -0.068, 0.032), Vector3(0.05, 0.034, 0.05), Basis.IDENTITY, 1.15)
	# Lidah sepatu dan gesper kuningan persegi.
	a.warna = _w("3d3a47")
	a.pelat(PackedVector3Array([Vector3(-0.024, 0.036, -0.044), Vector3(0.024, 0.036, -0.044), Vector3(0.021, -0.012, -0.07), Vector3(-0.021, -0.012, -0.07)]), Vector3(0, 0.004, -0.007))
	a.warna = _w("e0b35e")
	var b: Basis = Basis(Vector3.RIGHT, 0.52)
	a.balok(Vector3(0, -0.008, -0.066), Vector3(0.05, 0.01, 0.036), b)
	a.warna = _w("1b1920")
	a.balok(Vector3(0, -0.006, -0.0665), Vector3(0.028, 0.01, 0.018), b)
	return a.jadi()


## Gergaji amputasi berbingkai. Rangka dan mata gergajinya ada di bidang XY, supaya
## bentuknya terbaca dari depan saat dipegang ke bawah.
static func _gergaji() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Gagang kayu bersegi dengan pangkal bengkok dan cincin kuningan.
	a.pakai(Adonan.Sel.POLOS, _w("d8a468"))
	a.batang(Vector3(0, 0.11, 0), Vector3(0, -0.062, 0), [[0.0, 0.023], [0.5, 0.018], [1.0, 0.018]], 6, [0.9, 1.0, 0.9])
	a.batang(Vector3(0, 0.105, 0), Vector3(-0.052, 0.175, 0), [[0.0, 0.023], [0.55, 0.034], [1.0, 0.017]], 6, [0.85, 1.1, 1.0])
	a.warna = _w("4a2c1c")
	a.batang(Vector3(0, 0.1, 0), Vector3(0, 0.086, 0), [[0.0, 0.0255], [1.0, 0.0255]], 6)
	# Pelat pelindung jari dari kuningan, lebih lebar daripada kepalannya.
	a.warna = _w("d9aa56")
	a.batang(Vector3(0, -0.056, 0), Vector3(0, -0.08, 0), [[0.0, 0.024], [0.4, 0.038], [0.7, 0.036], [1.0, 0.022]], 7, [0.8, 1.15, 1.0, 0.8])
	# Bingkai besi: lengan dekat, punggung melengkung, lengan jauh, lalu ujung tusuk.
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(-p.y * 1.4, 0.4 + absf(p.x) * 0.4, float(KECIL))
	a.warna = _w("9fa4b4")
	var jalur: Array[Vector3] = [Vector3(0.036, -0.104, 0), Vector3(0.0, -0.08, 0), Vector3(-0.045, -0.1, 0), Vector3(-0.09, -0.15, 0), Vector3(-0.086, -0.665, 0), Vector3(-0.045, -0.722, 0), Vector3(-0.034, -0.79, 0), Vector3(0.036, -0.846, 0)]
	var c: Array[PackedVector3Array] = []
	for i: int in jalur.size():
		var d: Vector3 = (jalur[mini(i + 1, jalur.size() - 1)] - jalur[maxi(i - 1, 0)]).normalized()
		var r: float = [0.015, 0.018, 0.016, 0.017, 0.017, 0.014, 0.017, 0.014][i]
		var x: Vector3 = d.cross(Vector3.BACK).normalized()
		c.append(PackedVector3Array([jalur[i] + x * r, jalur[i] + Vector3(0, 0, r * 0.85), jalur[i] - x * r, jalur[i] - Vector3(0, 0, r * 0.85)]))
	a.sambung(c, [0.8, 0.9, 1.1, 1.0, 1.0, 1.0, 1.1, 0.9])
	a.sambung([Adonan.cincin(Vector3(0.026, -0.835, 0), Vector3.DOWN, 0.02, 0.011, 4), Adonan.cincin(Vector3(0.026, -0.866, 0), Vector3.DOWN, 0.017, 0.01, 4), Adonan.cincin(Vector3(0.012, -0.95, 0), Vector3.DOWN, 0.001, 0.001, 4)], [0.9, 1.2, 1.3])
	# Mata gergaji: pita baja mengilap, giginya menghadap keluar.
	a.warna = _abu(1.0)
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(-p.y * 1.1, lerpf(0.385, 0.615, clampf((p.x - 0.014) / 0.062, 0.0, 1.0)), float(KECIL))
	a.warna = Color(0.82, 0.84, 0.9, 0.06)
	a.balok(Vector3(0.036, -0.472, 0), Vector3(0.052, 0.745, 0.011))
	for i: int in 13:
		var y: float = -0.1 - float(i) * 0.0573
		for z: float in [-0.005, 0.005]:
			a.segitiga(Vector3(0.06, y, z), Vector3(0.06, y - 0.056, z), Vector3(0.096, y - 0.042, 0), Vector3(0, 0, z))
	a.uv_khusus = Callable()
	# Sekrup penegang dan paku penahan dari kuningan.
	a.pakai(Adonan.Sel.POLOS, _w("d9aa56"))
	a.balok(Vector3(0.034, -0.846, 0), Vector3(0.024, 0.024, 0.026), Basis(Vector3.BACK, PI / 4.0))
	a.balok(Vector3(0.036, -0.1, 0), Vector3(0.026, 0.026, 0.026), Basis(Vector3.BACK, PI / 4.0))
	a.batang(Vector3(-0.088, -0.355, 0), Vector3(-0.087, -0.455, 0), [[0.0, 0.013], [0.3, 0.024], [0.7, 0.024], [1.0, 0.013]], 5, [0.7, 1.0, 1.0, 0.7])
	a.batang(Vector3(-0.088, -0.146, 0), Vector3(-0.118, -0.13, 0), [[0.0, 0.012], [0.6, 0.016], [1.0, 0.005]], 4)
	return a.jadi()


# --- Pose -------------------------------------------------------------------------

static func _balik(v: Vector3) -> Vector3:
	return Vector3(v.x, v.y, -v.z)


## Menulis pose dengan arah tangan, gergaji, dan kepala menurut arah tokoh (x kanan,
## y atas, z depan), bukan menurut dada yang sedang berputar. Diubah di sini ke bentuk
## yang dimengerti Rangka.
static func _pose(isi: Dictionary) -> Array[Vector3]:
	var p: Array[Vector3] = Rangka.tulis(isi)
	var dada: Basis = Rangka._putar(p[Rangka.PINGGUL_R]) * Rangka._putar(p[Rangka.BADAN_R])
	var balik: Basis = dada.inverse()
	for i: int in [Rangka.TANGAN_KA, Rangka.TANGAN_KI, Rangka.BILAH]:
		p[i] = _balik(balik * _balik(p[i]))
	var e: Vector3 = (balik * Rangka._putar(p[Rangka.KEPALA_R])).get_euler()
	p[Rangka.KEPALA_R] = Vector3(-rad_to_deg(e.x), rad_to_deg(e.y), rad_to_deg(e.z))
	return p


static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"datang":
			return _datang(u, t)
		"tusuk":
			return _tusuk(u, t)
		"iris":
			return _iris_gerak(u, t)
		"iris_balik":
			return _iris_balik(u, t)
		"hindar":
			return _hindar(u, t)
		"limbung":
			return _limbung(t)
	return _jalan(u, t)


## Satu kaki. 0..0,6 menapak dan bergeser rata ke belakang, sisanya melangkah dengan
## ujung kaki menunjuk ke bawah seperti penari. x: tinggi, y: depan, z: jinjit.
static func _langkah(fase: float) -> Vector3:
	var u: float = fposmod(fase, 1.0)
	if u < 0.6:
		var a: float = u / 0.6
		var tumit: float = maxf(0.0, a - 0.72) / 0.28
		return Vector3(MATA_KAKI + tumit * 0.055, lerpf(0.3, -0.3, a) + tumit * 0.012, tumit * 26.0)
	var b: float = (u - 0.6) / 0.4
	var jauh: float = smoothstep(0.0, 1.0, b)
	return Vector3(MATA_KAKI + (1.0 - b) * 0.055 * (1.0 - b) + sin(b * PI) * 0.12, lerpf(-0.288, 0.3, jauh), lerpf(26.0, 0.0, b) + sin(b * PI) * 14.0)


## Melangkah di satu garis lurus, kepala tidak ikut naik turun, tangan kiri terangkat
## seperti baru dicuci. Satu putaran = 1,0 meter.
static func _jalan(fase: float, t: float) -> Array[Vector3]:
	var ka: Vector3 = _langkah(fase)
	var ki: Vector3 = _langkah(fase + 0.5)
	var s: float = cos(fase * TAU)
	var n: float = sin(t * 1.4)
	return _pose({
		"pinggul": Vector3(0, -0.05 - absf(sin(fase * TAU)) * -0.012, 0.0), "pinggul_r": Vector3(0, s * 8.0, sin(fase * TAU) * 2.0), "badan": Vector3(-3, -s * 13.0, 5.0 - s * 3.0), "kepala": Vector3(5, 14.0 + n * 6.0, 9),
		"ka": Vector3(0.15, -0.56, 0.1 - s * 0.05), "bilah": Vector3(0.34, -0.8, 0.52 - s * 0.06),
		"ki": Vector3(0.02, -0.13 + n * 0.008, 0.25), "lain": Vector3(0, 0.02, 0),
		"kaki_ka": Vector3(0.06, ka.x, ka.y), "kaki_ki": Vector3(-0.06, ki.x, ki.y), "telapak": Vector3(ka.z, ki.z, 0)})


## Muncul dari hormat yang dalam: punggung lurus terlipat, topi menutup wajah, lalu
## kepala naik paling akhir.
static func _datang(u: float, t: float) -> Array[Vector3]:
	var hormat: Array[Vector3] = _pose({
		"pinggul": Vector3(0, -0.2, -0.2), "pinggul_r": Vector3(34, 8, 0), "badan": Vector3(38, 6, 0), "kepala": Vector3(70, 0, 0),
		"ka": Vector3(0.44, -0.12, -0.34), "bilah": Vector3(0.55, 0.12, -0.9), "ki": Vector3(0.2, -0.3, 0.12),
		"kaki_ka": Vector3(0.1, MATA_KAKI, -0.3), "kaki_ki": Vector3(-0.08, MATA_KAKI, 0.36), "telapak": Vector3(0, -6, 0)})
	var tegak: Array[Vector3] = _pose({
		"pinggul": Vector3(0, -0.04, -0.02), "pinggul_r": Vector3(0, 4, 0), "badan": Vector3(-6, 0, 0), "kepala": Vector3(38, 0, 0),
		"ka": Vector3(0.2, -0.55, 0.0), "bilah": Vector3(0.45, -0.85, 0.2), "ki": Vector3(0.02, -0.2, 0.26),
		"kaki_ka": Vector3(0.07, MATA_KAKI, -0.12), "kaki_ki": Vector3(-0.07, MATA_KAKI, 0.16)})
	return Gerak.deret([[0.0, hormat], [0.25, hormat], [0.7, tegak], [1.0, _jalan(0.0, t)]], u)


static func _limbung(t: float) -> Array[Vector3]:
	return _pose({
		"pinggul": Vector3(sin(t * 5.0) * 0.03 - 0.06, -0.3, -0.2), "pinggul_r": Vector3(-20, 22 + sin(t * 4.0) * 6.0, 8), "badan": Vector3(-34 + sin(t * 6.0) * 4.0, 20, 20 + sin(t * 5.0) * 5.0), "kepala": Vector3(-46, 14, 26 + sin(t * 7.0) * 9.0), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(0.36, -0.42, 0.12), "bilah": Vector3(0.55, -0.8, 0.35), "ki": Vector3(-0.5, 0.14, 0.24),
		"kaki_ka": Vector3(0.24, 0.17, 0.4), "kaki_ki": Vector3(-0.18, MATA_KAKI, -0.5), "telapak": Vector3(-24, 0, 0)})


## Tusukan jauh. Puncak ancang-ancang: badan menyamping, gergaji mendatar di samping
## telinga, tangan kiri membidik. Lalu seluruh badan menjadi satu garis lurus.
static func _tusuk(u: float, t: float) -> Array[Vector3]:
	var bidik: Array[Vector3] = _pose({
		"pinggul": Vector3(0.05, -0.27, -0.2), "pinggul_r": Vector3(2, -34, 0), "badan": Vector3(6, -20, -8), "kepala": Vector3(4, -4, 8), "lain": Vector3(0, 0.2, 0),
		"ka": Vector3(0.46, 0.14, -0.2), "bilah": Vector3(0.86, 0.42, 0.3), "ki": Vector3(-0.12, 0.02, 0.6),
		"kaki_ka": Vector3(0.24, MATA_KAKI, -0.44), "kaki_ki": Vector3(-0.1, MATA_KAKI + 0.02, 0.42), "telapak": Vector3(0, -8, 0)})
	var tusuk: Array[Vector3] = _pose({
		"pinggul": Vector3(0, -0.4, 0.3), "pinggul_r": Vector3(14, 26, 0), "badan": Vector3(18, 34, 0), "kepala": Vector3(2, 0, 4), "lain": Vector3(0, 0.4, 0),
		"ka": Vector3(-0.05, -0.02, 0.63), "bilah": Vector3(-0.04, -0.14, 1.0), "ki": Vector3(-0.4, 0.1, -0.42),
		"kaki_ka": Vector3(0.12, 0.17, -0.5), "kaki_ki": Vector3(-0.08, MATA_KAKI, 0.84), "telapak": Vector3(48, 0, 0)})
	var tahan: Array[Vector3] = Rangka.campur(tusuk, bidik, 0.06)
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.7, bidik], [1.0, bidik], [1.3, tusuk], [2.0, tahan], [3.0, _jalan(0.0, t)]], u)


## Sabetan cepat dari kiri bawah ke kanan atas.
static func _iris_gerak(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = _pose({
		"pinggul": Vector3(0, -0.24, -0.08), "pinggul_r": Vector3(8, 34, 0), "badan": Vector3(16, 38, 0), "kepala": Vector3(4, 0, -6), "lain": Vector3(0, 0.1, 0),
		"ka": Vector3(-0.4, -0.34, 0.12), "bilah": Vector3(-0.8, -0.5, -0.25), "ki": Vector3(-0.3, -0.06, -0.3),
		"kaki_ka": Vector3(0.16, MATA_KAKI, 0.24), "kaki_ki": Vector3(-0.14, MATA_KAKI, -0.32), "telapak": Vector3(0, 8, 0)})
	var lewat: Array[Vector3] = _pose({
		"pinggul": Vector3(0, -0.2, 0.14), "pinggul_r": Vector3(8, -4, 0), "badan": Vector3(10, -6, 0), "kepala": Vector3(2, 0, 0), "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(0.02, -0.06, 0.62), "bilah": Vector3(0.12, 0.06, 1.0), "ki": Vector3(-0.42, -0.16, -0.2),
		"kaki_ka": Vector3(0.13, MATA_KAKI, 0.48), "kaki_ki": Vector3(-0.12, 0.14, -0.36), "telapak": Vector3(0, 36, 0)})
	var lepas: Array[Vector3] = _pose({
		"pinggul": Vector3(0.06, -0.3, 0.08), "pinggul_r": Vector3(6, -30, -4), "badan": Vector3(-20, -38, -14), "kepala": Vector3(8, -8, -10), "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(0.44, 0.38, 0.12), "bilah": Vector3(0.8, 0.7, -0.15), "ki": Vector3(-0.4, -0.26, 0.2),
		"kaki_ka": Vector3(0.36, MATA_KAKI, 0.34), "kaki_ki": Vector3(-0.36, 0.14, -0.38), "telapak": Vector3(0, 38, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.75, siap], [1.0, siap], [1.25, lewat], [1.6, lepas], [2.0, lepas], [3.0, _jalan(0.0, t)]], u)


## Sabetan balik dari kanan ke kiri bawah.
static func _iris_balik(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = _pose({
		"pinggul": Vector3(0.12, -0.36, -0.04), "pinggul_r": Vector3(6, -26, -4), "badan": Vector3(14, -24, -16), "kepala": Vector3(4, 0, 12), "lain": Vector3(0, 0.25, 0),
		"ka": Vector3(0.58, 0.02, -0.06), "bilah": Vector3(1.0, -0.12, 0.05), "ki": Vector3(-0.38, 0.22, 0.3),
		"kaki_ka": Vector3(0.36, MATA_KAKI, -0.16), "kaki_ki": Vector3(-0.38, MATA_KAKI, 0.2), "telapak": Vector3(0, 0, 0)})
	var lewat: Array[Vector3] = _pose({
		"pinggul": Vector3(0, -0.22, 0.12), "pinggul_r": Vector3(8, 6, 0), "badan": Vector3(12, 10, 0), "kepala": Vector3(2, 0, 0), "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(0.02, 0.0, 0.62), "bilah": Vector3(-0.1, 0.02, 1.0), "ki": Vector3(-0.42, -0.1, -0.1),
		"kaki_ka": Vector3(0.14, 0.15, -0.4), "kaki_ki": Vector3(-0.12, MATA_KAKI, 0.46), "telapak": Vector3(40, 0, 0)})
	var lepas: Array[Vector3] = _pose({
		"pinggul": Vector3(-0.02, -0.5, 0.1), "pinggul_r": Vector3(8, 28, 0), "badan": Vector3(12, 34, 6), "kepala": Vector3(-6, 0, -8), "lain": Vector3(0, 0.45, 0),
		"ka": Vector3(-0.38, -0.12, 0.42), "bilah": Vector3(-1.0, 0.22, 0.3), "ki": Vector3(-0.3, 0.4, -0.34),
		"kaki_ka": Vector3(0.48, 0.14, -0.4), "kaki_ki": Vector3(-0.18, MATA_KAKI, 0.4), "telapak": Vector3(44, 0, 0)})
	return Gerak.deret([[0.0, _iris_gerak(2.0, t)], [0.75, siap], [1.0, siap], [1.25, lewat], [1.6, lepas], [2.0, lepas], [3.0, _jalan(0.0, t)]], u)


## Lompat mundur ringan. Gergaji disilangkan di depan badan, kedua kaki lepas dari lantai.
static func _hindar(u: float, t: float) -> Array[Vector3]:
	var tekuk: Array[Vector3] = _pose({
		"pinggul": Vector3(0, -0.28, 0.02), "pinggul_r": Vector3(14, -10, 0), "badan": Vector3(16, -10, 0), "kepala": Vector3(0, 0, 0),
		"ka": Vector3(0.18, -0.4, 0.3), "bilah": Vector3(-0.3, 0.3, 0.9), "ki": Vector3(-0.2, -0.4, 0.2),
		"kaki_ka": Vector3(0.12, MATA_KAKI, -0.16), "kaki_ki": Vector3(-0.1, MATA_KAKI, 0.2)})
	var terbang: Array[Vector3] = _pose({
		"pinggul": Vector3(0, 0.24, -0.14), "pinggul_r": Vector3(22, -14, 0), "badan": Vector3(16, -10, 0), "kepala": Vector3(4, 0, 6), "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(0.44, -0.06, 0.34), "bilah": Vector3(0.75, 0.3, 0.6), "ki": Vector3(-0.52, 0.24, -0.14),
		"kaki_ka": Vector3(0.12, 0.74, 0.3), "kaki_ki": Vector3(-0.1, 0.42, 0.66), "telapak": Vector3(34, 10, 0)})
	var tapak: Array[Vector3] = _pose({
		"pinggul": Vector3(0, -0.26, -0.08), "pinggul_r": Vector3(10, -26, 0), "badan": Vector3(12, -16, 0), "kepala": Vector3(2, 0, 4),
		"ka": Vector3(0.12, -0.24, 0.42), "bilah": Vector3(-0.4, 0.35, 0.85), "ki": Vector3(-0.36, -0.1, -0.3),
		"kaki_ka": Vector3(0.14, MATA_KAKI, -0.34), "kaki_ki": Vector3(-0.1, MATA_KAKI, 0.26)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.14, tekuk], [0.4, terbang], [0.6, terbang], [0.8, tapak], [1.0, _jalan(0.0, t)]], u)
