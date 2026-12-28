extends RefCounted
## Kulit Kosong: orang yang dikuliti hidup-hidup untuk pelajaran. Badannya tinggal otot dan
## urat, sedangkan kulitnya sendiri, yang sekarang kosong, ia ikatkan di leher seperti jubah.
## Mukanya yang lama tergantung di punggung, dan cambuknya dari kulit yang dipilin.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")
const Jasad := preload("res://versi/3d-kota-bedah/scripts/view/jasad.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 0.98, "paha_x": 0.085, "paha_y": -0.03, "paha": 0.445, "betis": 0.445, "mata_kaki": 0.07,
	"pinggang": 0.09, "bahu_x": 0.19, "bahu_y": 0.385, "leher": Vector3(0.0, 0.54, -0.07), "lengan": 0.33, "hasta": 0.34, "genggam": 0.085, "sentuh": 0.021,
}
const TINGGI: float = 1.78
const NYALA: float = 1.0
const PANJANG_SENJATA: float = 1.0
const PAPAN: Array = [["jalan", 0.3, 180.0], ["jalan", 0.55, 100.0], ["sabet", 1.0, 200.0], ["sabet", 1.4, 215.0], ["lilit", 1.0, 200.0], ["lilit", 1.4, 140.0], ["elak", 0.5, 170.0], ["datang", 0.1, 180.0], ["limbung", 0.0, 160.0]]

const S_OTOT: int = 34
const S_PUNGGUNG: int = 35
const S_KULIT: int = 39
const OTOT: Color = Color(1.0, 0.8, 0.77, 0)
## Dasar anggota badan: daging tua di sela-sela ototnya.
const SELA: Color = Color(0.5, 0.32, 0.36, 0)
const OTOT_TERANG: Color = Color(1.12, 0.84, 0.78, 0)
const OTOT_TUA: Color = Color(0.8, 0.5, 0.52, 0)
const URAT: Color = Color(0.92, 0.78, 0.66, 0)
## Kulit yang sudah lepas: pucat, supaya jelas beda dari badannya.
const KULIT: Color = Color(1.14, 0.96, 0.84, 0)
const TULANG: Color = Color(1.0, 0.9, 0.78, 0)


static func buat() -> Dictionary:
	return {
		"panggul": _panggul(), "dada": _dada(), "kepala": Rangka.besarkan(_kepala(), Vector3.ONE * 1.22), "rahang": Rangka.besarkan(_rahang(), Vector3.ONE * 1.22),
		"lengan_ka": _lengan(1.0), "lengan_ki": _lengan(-1.0), "hasta_ka": _hasta(1.0), "hasta_ki": _hasta(-1.0), "tangan_ka": _tangan(1.0), "tangan_ki": _tangan(-1.0),
		"paha_ka": _paha(1.0), "paha_ki": _paha(-1.0), "betis_ka": _betis(1.0), "betis_ki": _betis(-1.0), "telapak_ka": _telapak(1.0), "telapak_ki": _telapak(-1.0),
		"pedang": _cambuk(), "jubah": _jubah(), "rambut": _rambut(), "sarung_ka": _sarung(1.0), "sarung_ki": _sarung(-1.0),
	}


static func gantung() -> Dictionary:
	return {
		"jubah": {"pada": "dada", "di": Vector3(0, 0.43, 0.09), "ikut": 0.3, "ayun": 1.5},
		"rambut": {"pada": "dada", "di": Vector3(0.0, 0.36, 0.19), "ikut": 0.3, "ayun": 1.3},
		"sarung_ka": {"pada": "dada", "di": Vector3(0.028, 0.32, -0.15), "ikut": 0.15, "ayun": 1.5},
		"sarung_ki": {"pada": "dada", "di": Vector3(-0.03, 0.32, -0.15), "ikut": 0.15, "ayun": 1.5},
	}


## Serat otot dililitkan di satu ruas: urat putihnya jatuh tepat di kedua sendi.
static func _serat(atas: float, bawah: float, sel: int = S_OTOT) -> Callable:
	return Jasad.lilit(sel, atas, bawah, Rect2(0.04, 0.02, 0.92, 0.96))


## Satu gumpal otot: gemuk di tengah, menyempit ke kedua uratnya.
static func _otot(a: Adonan, p: Vector3, q: Vector3, r: float, w: Color) -> void:
	a.uv_khusus = _serat(maxf(p.y, q.y), minf(p.y, q.y))
	a.warna = w
	a.batang(p, q, [[0.0, r * 0.35], [0.2, r * 0.82], [0.45, r], [0.72, r * 0.78], [1.0, r * 0.3]], 7, [0.8, 1.0, 1.08, 0.95, 0.8])


## Urat atau tendon putih yang menonjol di atas otot.
static func _urat(a: Adonan, titik: Array, r: float) -> void:
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, URAT)
	for i: int in titik.size() - 1:
		a.batang(titik[i], titik[i + 1], [[0.0, r * (0.5 if i == 0 else 1.0)], [0.5, r * 1.1], [1.0, r * (0.5 if i == titik.size() - 2 else 1.0)]], 4, [0.85, 1.1, 0.9])


static func _muka() -> Dictionary:
	return {
		"sel": 5, "warna": Color(0.98, 0.74, 0.7, 0), "skala": 5.0, "mata": Color(1.0, 0.97, 0.86, 0.7), "mata_r": 0.0175, "manik": 0.3, "soket": Color(0.2, 0.02, 0.03, 0), "dalam": 0.013,
		"gigi": 10, "panjang_gigi": 0.023, "runcing": 0.7, "hidung": 0.0, "lidah": 0.8, "gusi": Color(0.5, 0.1, 0.12, 0),
		"ubah": func(p: Vector3) -> Vector3: return Vector3(p.x * 0.93, p.y * 1.06, p.z)}


## Muka tanpa kulit: mata tanpa kelopak, gigi tanpa bibir, dan batok yang mulai terlihat.
static func _kepala() -> ArrayMesh:
	var a: Adonan = Jasad.kepala(_muka())
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.TULANG, Color(0.86, 0.62, 0.52, 0), 5.0)
	a.sambung([Adonan.cincin(Vector3(0.022, 0.124, 0.012), Vector3(0.34, 1, 0.16), 0.056, 0.068, 9), Adonan.cincin(Vector3(0.024, 0.154, 0.012), Vector3(0.34, 1, 0.16), 0.044, 0.053, 9), Adonan.cincin(Vector3(0.024, 0.174, 0.013), Vector3(0.34, 1, 0.16), 0.018, 0.022, 9)], [0.6, 1.0, 1.1])
	for s: float in [-1.0, 1.0]:
		_urat(a, [Vector3(0.06 * s, 0.012, -0.076), Vector3(0.052 * s, -0.018, -0.082), Vector3(0.036 * s, -0.036, -0.09)], 0.0055)
		_urat(a, [Vector3(0.071 * s, 0.006, -0.05), Vector3(0.063 * s, -0.026, -0.056), Vector3(0.05 * s, -0.04, -0.066)], 0.005)
		_urat(a, [Vector3(0.012 * s, 0.075, -0.102), Vector3(0.026 * s, 0.108, -0.09), Vector3(0.03 * s, 0.13, -0.072)], 0.004)
		# Lubang telinga.
		a.pakai(Adonan.Sel.POLOS, Color(0.1, 0.02, 0.03, 0))
		a._tutup(Adonan.cincin(Vector3(0.0755 * s, 0.026, 0.006), Vector3(s, 0, 0), 0.012, 0.016, 6, Vector3.UP), Vector3(s, 0, 0), a.warna)
	return a.jadi()


static func _rahang() -> ArrayMesh:
	var a: Adonan = Jasad.rahang(_muka())
	for s: float in [-1.0, 1.0]:
		_urat(a, [Vector3(0.05 * s, -0.026, -0.03), Vector3(0.044 * s, -0.054, -0.05), Vector3(0.024 * s, -0.082, -0.084)], 0.005)
	return a.jadi()


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var b: Array = Jasad.irisan_dada(0.98, 0.86)
	# Depan dan punggung sama-sama berurat putih di tengah: tulang dada dan tulang belakang.
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3:
		if n.z < 0.0:
			return Vector3(clampf(0.5 + p.x * 2.5, 0.01, 0.99), clampf(0.06 + (p.y + 0.08) * 1.6, 0.01, 0.99), float(S_PUNGGUNG))
		return Vector3(clampf(0.5 - p.x * 2.5, 0.01, 0.99), clampf(0.98 - (p.y + 0.08) * 1.7, 0.01, 0.99), float(S_PUNGGUNG))
	a.warna = OTOT
	Jasad.badan(a, b, 12)
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.TULANG, TULANG, 4.0)
	Jasad.rusuk(a, b, 0.09, 0.29, 5, 0.0095)
	for s: float in [-1.0, 1.0]:
		a.tulang(Vector3(0.016 * s, 0.43, -0.062), Vector3(0.158 * s, 0.424, -0.022), 0.0105)
		# Urat leher yang tegang.
		_urat(a, [Vector3(0.018 * s, 0.43, -0.066), Vector3(0.04 * s, 0.49, -0.066), Vector3(0.05 * s, 0.55, -0.07)], 0.009)
	# Dua lengan kulitnya melingkari leher dan diikat di dada.
	a.pakai(33, Color(1.12, 0.86, 0.72, 0), 4.0)
	for s: float in [-1.0, 1.0]:
		var c: Array[PackedVector3Array] = []
		var jalur: Array[Vector3] = [Vector3(0.12 * s, 0.4, 0.13), Vector3(0.135 * s, 0.47, 0.05), Vector3(0.115 * s, 0.468, -0.04), Vector3(0.07 * s, 0.405, -0.112), Vector3(0.018 * s, 0.335, -0.138)]
		for i: int in jalur.size():
			var arah: Vector3 = jalur[mini(i + 1, jalur.size() - 1)] - jalur[maxi(i - 1, 0)]
			c.append(Adonan.cincin(jalur[i], arah, [0.05, 0.046, 0.04, 0.034, 0.022][i], 0.016, 6, Vector3(0.3 * s, 1, -0.6)))
		a.sambung(c, [0.8, 1.05, 0.9, 1.05, 0.8])
	a.batang(Vector3(-0.034, 0.338, -0.146), Vector3(0.034, 0.326, -0.146), [[0.0, 0.018], [0.3, 0.032], [0.7, 0.034], [1.0, 0.018]], 7, [0.75, 1.1, 1.05, 0.75])
	return a.jadi()


## Ujung lengan kulit yang menggantung dari ikatannya: sarung tangan kosong yang pipih.
static func _sarung(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(33, Color(1.14, 0.88, 0.74, 0), 4.0)
	var l: float = 0.19 if s > 0.0 else 0.12
	a.sambung([Adonan.cincin(Vector3.ZERO, Vector3.DOWN, 0.02, 0.012, 6), Adonan.cincin(Vector3(0.012 * s, -l * 0.45, -0.006), Vector3.DOWN, 0.034, 0.011, 6), Adonan.cincin(Vector3(0.016 * s, -l, 0.004), Vector3.DOWN, 0.024, 0.01, 6), Adonan.cincin(Vector3(0.018 * s, -l - 0.05, -0.004), Vector3.DOWN, 0.042, 0.009, 6), Adonan.cincin(Vector3(0.018 * s, -l - 0.09, 0.0), Vector3.DOWN, 0.038, 0.008, 6)], [0.75, 1.05, 0.8, 1.08, 0.95])
	for i: int in 5:
		var x: float = 0.018 * s + (float(i) - 2.0) * 0.018
		var p: Vector3 = Vector3(x, -l - (0.085 if i > 0 else 0.055), 0.0)
		var q: Vector3 = p + Vector3((float(i) - 2.0) * 0.007, -[0.05, 0.08, 0.09, 0.082, 0.064][i], 0.012 if i % 2 else -0.01)
		a.batang(p, q, [[0.0, 0.0085, 0.006], [0.5, 0.0095, 0.005], [1.0, 0.004, 0.003]], 4, [0.95, 1.05, 0.8])
	return a.jadi()


## Kulit badannya yang mengembang di punggung, lengkap dengan mukanya yang kempis.
static func _jubah() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var atas: float = 0.02
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(clampf(0.5 + p.x / (0.36 + clampf(atas - p.y, 0.0, 1.0) * 0.5), 0.01, 0.99), clampf((atas - p.y) / 1.0, 0.01, 0.99), float(S_KULIT))
	a.warna = KULIT
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.02, 0.17, 0.0], [-0.16, 0.22, 0.05], [-0.36, 0.27, 0.11], [-0.56, 0.31, 0.14], [-0.76, 0.34, 0.18], [-0.92, 0.36, 0.25]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 11:
			var x: float = (float(k) / 10.0 - 0.5) * 2.0
			var lipat: float = (0.022 if k % 2 else -0.018) * clampf(-float(r[0]) * 2.4, 0.2, 1.0)
			q.append(Vector3(x * float(r[1]), float(r[0]) + (0.16 * float((k * 4) % 7) / 6.0 if float(r[0]) < -0.9 else 0.0), float(r[2]) - x * x * 0.06 + lipat))
		baris.append(q)
	Jasad.kain(a, baris, [0.85, 1.0, 1.05, 1.0, 0.95, 0.85], false, 0.006, Vector3(0, 0, -0.6), false)
	# Sisi dalamnya basah dan merah muda.
	a.uv_khusus = Callable()
	a.pakai(37, Color(0.62, 0.46, 0.56, 0), 4.0)
	var balik: Array[PackedVector3Array] = []
	for q: PackedVector3Array in baris:
		var r: PackedVector3Array = PackedVector3Array()
		for v: Vector3 in q:
			r.append(v - Vector3(0, 0, 0.012))
		balik.append(r)
	Jasad.kain(a, balik, [0.6, 0.8, 0.95, 1.0, 1.0, 0.9], false, 0.004, Vector3(0, 0, 3.0), false)
	# Mukanya: cembung sedikit, lubang mata dan mulutnya melorot.
	a.uv_khusus = Callable()
	a.pakai(33, Color(1.18, 0.92, 0.78, 0), 5.0)
	var tepi: Array[Vector3] = []
	for v: Vector2 in [Vector2(0, -0.04), Vector2(0.06, -0.052), Vector2(0.092, -0.11), Vector2(0.09, -0.19), Vector2(0.066, -0.27), Vector2(0.034, -0.325), Vector2(0, -0.34), Vector2(-0.04, -0.318), Vector2(-0.07, -0.26), Vector2(-0.09, -0.19), Vector2(-0.092, -0.11), Vector2(-0.06, -0.052)]:
		tepi.append(Vector3(v.x, v.y, 0.05 - v.y * 0.3))
	var isi: Array[Vector3] = []
	for v: Vector3 in tepi:
		isi.append(Vector3(v.x * 0.72, -0.185 + (v.y + 0.185) * 0.78, v.z * 0.4 + 0.106))
	for i: int in 12:
		var l: int = (i + 1) % 12
		a.segiempat(tepi[i], tepi[l], isi[l], isi[i], Vector3(tepi[i].x, tepi[i].y + 0.185, 0.12), a._redup(0.78), a._redup(0.78), a._redup(1.0), a._redup(1.0))
		a.segitiga(isi[i], isi[l], Vector3(0.0, -0.19, 0.16), Vector3.BACK, a._redup(1.0), a._redup(1.0), a._redup(1.12))
	a.pakai(Adonan.Sel.POLOS, Color(0.1, 0.025, 0.03, 0))
	for h: Array in [[0.034, -0.15, 0.019, 0.026], [-0.036, -0.158, 0.02, 0.032], [0.002, -0.265, 0.026, 0.042]]:
		a._tutup(Adonan.cincin(Vector3(h[0], h[1], 0.166 if float(h[1]) > -0.2 else 0.163), Vector3(0, 0, 1), h[2], h[3], 8, Vector3.UP), Vector3.BACK, a.warna)
	return a.jadi()


## Rambut di kulit kepala yang ikut lepas, terurai di kiri kanan muka kosongnya.
static func _rambut() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(37, Color(0.3, 0.27, 0.3, 0), 7.0)
	for i: int in 8:
		var s: float = -1.0 if i < 4 else 1.0
		var x: float = s * (0.05 + 0.018 * float(i % 4))
		var l: float = 0.3 + 0.07 * float((i * 3) % 4)
		a.sambung([Adonan.cincin(Vector3(x * 0.3, 0.03, -0.012), Vector3.UP, 0.02, 0.009, 4), Adonan.cincin(Vector3(x * 1.1, -0.03, 0.006), Vector3.UP, 0.018, 0.009, 4), Adonan.cincin(Vector3(x * 1.25, -l * 0.7, 0.04), Vector3.UP, 0.013, 0.007, 4), Adonan.cincin(Vector3(x * 1.35, -l, 0.05), Vector3.UP, 0.002, 0.002, 4)], [0.8, 1.2, 1.0, 0.8])
	return a.jadi()


static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _serat(0.12, -0.16)
	a.warna = OTOT
	Jasad.badan(a, [[0.11, 0.108, 0.066, 0.07, 0.8], [0.05, 0.12, 0.072, 0.08, 0.95], [-0.03, 0.138, 0.082, 0.096, 1.0], [-0.09, 0.124, 0.07, 0.086, 0.85], [-0.13, 0.07, 0.05, 0.056, 0.5]], 12)
	a.uv_khusus = Callable()
	# Kain mayat yang masih tersangkut di pinggang.
	a.pakai(43, Color(0.92, 0.86, 0.8, 0), 4.0)
	Jasad.rok(a, [[0.03, 0.138, 0.092, 0.9], [-0.05, 0.158, 0.112, 1.05], [-0.18, 0.172, 0.13, 0.95], [-0.3, 0.178, 0.138, 0.75]], 0.0, 360.0, 14, 0.07, 0.1)
	a.pakai(Adonan.Sel.POLOS, Jasad.TALI)
	Jasad.badan(a, [[0.024, 0.142, 0.094, 0.1, 0.7], [0.01, 0.154, 0.104, 0.11, 1.2], [-0.006, 0.146, 0.098, 0.104, 0.7]], 12, false)
	return a.jadi()


static func _lengan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _serat(0.06, -0.37)
	a.warna = SELA
	Jasad.lengan(a, s, 0.94, 0.33)
	_otot(a, Vector3(0.006 * s, 0.056, 0.0), Vector3(0.022 * s, -0.15, 0.0), 0.054, OTOT_TERANG)
	_otot(a, Vector3(0, -0.07, -0.02), Vector3(0, -0.31, -0.02), 0.035, OTOT_TERANG)
	_otot(a, Vector3(0, -0.06, 0.022), Vector3(0, -0.3, 0.018), 0.034, OTOT_TUA)
	_urat(a, [Vector3(0.03 * s, -0.17, -0.044), Vector3(0.022 * s, -0.26, -0.043), Vector3(0.006 * s, -0.335, -0.034)], 0.0065)
	return a.jadi()


static func _hasta(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _serat(0.04, -0.37)
	a.warna = SELA
	Jasad.hasta(a, s, 0.9, 0.34)
	_otot(a, Vector3(0.016 * s, 0.02, -0.01), Vector3(0.008 * s, -0.25, -0.012), 0.037, OTOT_TERANG)
	_otot(a, Vector3(-0.016 * s, 0.0, 0.006), Vector3(-0.008 * s, -0.24, 0.004), 0.034, OTOT_TUA)
	for i: int in 3:
		var x: float = (float(i) - 1.0) * 0.014
		_urat(a, [Vector3(x * 1.8 + 0.01 * s, -0.17, -0.044 + absf(x) * 0.5), Vector3(x * 1.3, -0.26, -0.034), Vector3(x, -0.35, -0.03)], 0.0045)
	return a.jadi()


static func _tangan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(5, Color(0.78, 0.56, 0.54, 0), 7.0)
	if s > 0.0:
		Jasad.kepal(a, s, 1.0)
	else:
		Jasad.tangan(a, s, 1.04, 0.16, 1.4, 0.026, 1.25)
	return a.jadi()


static func _paha(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _serat(0.06, -0.5)
	a.warna = SELA
	Jasad.paha(a, s, 0.86, 0.445)
	_otot(a, Vector3(0.008 * s, -0.02, -0.036), Vector3(0.004 * s, -0.42, -0.034), 0.05, OTOT_TERANG)
	_otot(a, Vector3(0.036 * s, -0.04, -0.004), Vector3(0.026 * s, -0.41, -0.014), 0.05, OTOT_TUA)
	_otot(a, Vector3(-0.034 * s, -0.06, -0.012), Vector3(-0.02 * s, -0.4, -0.018), 0.046, OTOT_TUA)
	_otot(a, Vector3(0.0, -0.04, 0.032), Vector3(0.0, -0.4, 0.02), 0.05, OTOT_TERANG)
	_urat(a, [Vector3(0.028 * s, -0.27, -0.074), Vector3(0.018 * s, -0.36, -0.066), Vector3(0.004 * s, -0.44, -0.06)], 0.007)
	return a.jadi()


static func _betis(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _serat(0.05, -0.49)
	a.warna = SELA
	Jasad.betis(a, s, 0.88, 0.445)
	_otot(a, Vector3(-0.02 * s, 0.0, 0.022), Vector3(-0.008 * s, -0.29, 0.024), 0.043, OTOT_TERANG)
	_otot(a, Vector3(0.024 * s, 0.0, 0.02), Vector3(0.008 * s, -0.26, 0.024), 0.04, OTOT_TUA)
	_otot(a, Vector3(0.026 * s, -0.04, -0.012), Vector3(0.014 * s, -0.33, -0.012), 0.032, OTOT_TERANG)
	_urat(a, [Vector3(0, -0.25, 0.046), Vector3(0, -0.34, 0.036), Vector3(0, -0.42, 0.034)], 0.01)
	# Tempurung lutut dan tulang kering yang muncul dari ototnya.
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.TULANG, TULANG, 5.0)
	a.batang(Vector3(0, 0.034, -0.05), Vector3(0, -0.04, -0.056), [[0.0, 0.012], [0.45, 0.03], [1.0, 0.012]], 6, [0.8, 1.1, 0.8])
	a.batang(Vector3(0.004 * s, -0.09, -0.046), Vector3(0.0, -0.4, -0.029), [[0.0, 0.004], [0.3, 0.011], [0.75, 0.0095], [1.0, 0.005]], 4, [0.8, 1.05, 1.0, 0.8])
	return a.jadi()


static func _telapak(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(5, Color(0.7, 0.48, 0.48, 0), 7.0)
	Jasad.telapak(a, s, 1.05)
	return a.jadi()


## Cambuk dari kulit lengannya sendiri yang dipilin, ujungnya tiga pisau kecil.
static func _cambuk() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(18, Color(0.7, 0.46, 0.36, 0), 6.0)
	a.batang(Vector3(0, 0.1, 0), Vector3(0, -0.1, 0), [[0.0, 0.022], [0.15, 0.016], [0.85, 0.017], [1.0, 0.024]], 6)
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3: return Vector3(clampf(0.5 + n.x * 0.34, 0.14, 0.86), 0.1 + pingpong(-p.y * 2.4, 0.7), float(S_KULIT))
	a.warna = Color(1.2, 1.02, 0.9, 0)
	var lalu: Vector3 = Vector3(0, -0.09, 0)
	for i: int in 12:
		var u: float = float(i + 1) / 12.0
		var kini: Vector3 = Vector3(sin(u * 9.0) * 0.045 * u, -0.09 - 0.76 * u, cos(u * 7.0) * 0.04 * u)
		a.batang(lalu, kini, [[0.0, 0.019 - 0.006 * u], [0.5, 0.028 - 0.008 * u], [1.0, 0.019 - 0.006 * u]], 5, [0.7, 1.1, 0.7])
		lalu = kini
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Jasad.BAJA)
	for i: int in 3:
		var s: float = (float(i) - 1.0) * 0.5
		var d: Vector3 = Vector3(sin(s), -cos(s), 0.12 * float(i - 1))
		var x: Vector3 = d.cross(Vector3.BACK).normalized()
		a.sambung([Adonan.cincin(lalu, d, 0.006, 0.006, 4, Vector3.BACK), Adonan.cincin(lalu + d * 0.05, d, 0.006, 0.005, 4, Vector3.BACK), Adonan.cincin(lalu + d * 0.075, d, 0.024, 0.004, 4, Vector3.BACK), Adonan.cincin(lalu + d * 0.18 + x * 0.012, d, 0.001, 0.001, 4, Vector3.BACK)], [0.7, 0.8, 1.0, 1.3])
	return a.jadi()


# --- Gerak --------------------------------------------------------------------------------------

static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"datang":
			return _datang(u, t)
		"sabet":
			return _sabet(u, t)
		"lilit":
			return _lilit(u, t)
		"elak":
			return _elak(u, t)
		"limbung":
			return _limbung(t)
	return _jalan(u, t)


## Berjinjit dan terayun: telapaknya tanpa kulit, jadi ia tidak mau menapak penuh.
static func _jalan(fase: float, t: float) -> Array[Vector3]:
	var ka: Vector3 = Jasad.langkah(fase, 0.28, 0.12, 0.085)
	var ki: Vector3 = Jasad.langkah(fase + 0.5, 0.28, 0.12, 0.085)
	var s: float = sin(fase * TAU)
	var c: float = cos(fase * TAU)
	var n: float = sin(t * 2.6)
	var m: float = sin(t * 1.9 + 1.0)
	return Jasad.pose({
		"pinggul": Vector3(s * 0.04, -0.04 + n * 0.03, 0.03), "pinggul_r": Vector3(8, c * 12.0, s * 6.0), "badan": Vector3(14 + n * 6.0, -c * 18.0, -s * 8.0 + m * 5.0), "kepala": Vector3(2 + n * 4.0, m * 9.0, 9 + n * 8.0), "lain": Vector3(0, 0.5 + m * 0.12, 0),
		"ka": Vector3(0.22, -0.36 + n * 0.03, -0.1 - c * 0.12), "bilah": Vector3(0.3, -0.9, -0.3), "ki": Vector3(-0.2 + m * 0.03, -0.16, 0.44 + c * 0.1),
		"kaki_ka": Vector3(0.09, ka.x, ka.y), "kaki_ki": Vector3(-0.09, ki.x, ki.y), "telapak": Vector3(ka.z + 12.0, ki.z + 12.0, 0)})


## Tergeletak seperti sudah habis, lalu tertarik bangun dari dadanya.
static func _datang(u: float, t: float) -> Array[Vector3]:
	var kempis: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.84, 0.0), "pinggul_r": Vector3(6, 0, 0), "badan": Vector3(76, 14, 0), "kepala": Vector3(100, 0, 30), "lain": Vector3(0, 0.4, 0),
		"ka": Vector3(0.36, -0.2, 0.3), "bilah": Vector3(0.7, -0.3, 0.6), "ki": Vector3(-0.4, -0.2, 0.34),
		"kaki_ka": Vector3(0.3, 0.08, 0.5), "kaki_ki": Vector3(-0.34, 0.08, 0.42), "telapak": Vector3(20, 20, 0)})
	var isi: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, 0.06, 0), "pinggul_r": Vector3(-6, 0, 0), "badan": Vector3(-20, 0, 8), "kepala": Vector3(-24, 0, -20), "lain": Vector3(0, 0.8, 0),
		"ka": Vector3(0.48, 0.14, 0.04), "bilah": Vector3(0.6, -0.8, 0.0), "ki": Vector3(-0.48, 0.18, 0.04),
		"kaki_ka": Vector3(0.1, 0.12, 0.0), "kaki_ki": Vector3(-0.1, 0.16, 0.04), "telapak": Vector3(46, 46, 0)})
	return Gerak.deret([[0.0, kempis], [0.3, kempis], [0.72, isi], [1.0, _jalan(0.0, t)]], u)


static func _limbung(t: float) -> Array[Vector3]:
	var n: float = sin(t * 7.0)
	return Jasad.pose({
		"pinggul": Vector3(0.04, -0.34, -0.1), "pinggul_r": Vector3(-6, 20, 12), "badan": Vector3(30 + n * 8.0, 20, 26), "kepala": Vector3(60, 0, 50 + n * 14.0), "lain": Vector3(0, 0.8, 0),
		"ka": Vector3(0.34, -0.5, 0.16), "bilah": Vector3(0.4, -1, 0.1), "ki": Vector3(-0.36, -0.44, -0.1),
		"kaki_ka": Vector3(0.24, 0.08, 0.2), "kaki_ki": Vector3(-0.1, 0.08, -0.34), "telapak": Vector3(0, 20, 0)})


static func _sabet(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0.05, -0.12, -0.1), "pinggul_r": Vector3(-4, -40, 0), "badan": Vector3(-14, -46, -12), "kepala": Vector3(4, 0, 24), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(0.5, 0.3, -0.28), "bilah": Vector3(0.6, 0.6, -0.8), "ki": Vector3(-0.2, 0.02, 0.5),
		"kaki_ka": Vector3(0.18, 0.08, -0.3), "kaki_ki": Vector3(-0.14, 0.09, 0.28), "telapak": Vector3(10, 10, 0)})
	var lewat: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.12, 0.14), "pinggul_r": Vector3(12, 12, 0), "badan": Vector3(20, 18, 0), "kepala": Vector3(6, 0, 16), "lain": Vector3(0, 0.9, 0),
		"ka": Vector3(0.02, 0.0, 0.66), "bilah": Vector3(0.0, 0.0, 1.0), "ki": Vector3(-0.5, 0.0, -0.16),
		"kaki_ka": Vector3(0.14, 0.09, 0.4), "kaki_ki": Vector3(-0.14, 0.18, -0.4), "telapak": Vector3(0, 46, 0)})
	var habis: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.2, 0.14), "pinggul_r": Vector3(12, 40, 0), "badan": Vector3(24, 46, 8), "kepala": Vector3(10, 0, 6), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(-0.5, -0.24, 0.28), "bilah": Vector3(-1.0, -0.2, -0.2), "ki": Vector3(-0.5, 0.1, -0.3),
		"kaki_ka": Vector3(0.14, 0.08, 0.42), "kaki_ki": Vector3(-0.16, 0.16, -0.42), "telapak": Vector3(0, 46, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.72, siap], [1.0, siap], [1.35, lewat], [1.8, habis], [2.2, habis], [3.0, _jalan(0.0, t)]], u)


## Balasan sesudah mengelak: cambuknya datang dari sisi sebaliknya, rendah lalu naik.
static func _lilit(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.3, -0.06), "pinggul_r": Vector3(10, 44, 0), "badan": Vector3(24, 44, 10), "kepala": Vector3(8, 0, -20), "lain": Vector3(0, 0.5, 0),
		"ka": Vector3(-0.44, -0.3, 0.1), "bilah": Vector3(-1.0, -0.3, -0.5), "ki": Vector3(-0.44, 0.1, -0.2),
		"kaki_ka": Vector3(0.18, 0.08, 0.26), "kaki_ki": Vector3(-0.18, 0.08, -0.28)})
	var lewat: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.06, 0.12), "pinggul_r": Vector3(4, -14, 0), "badan": Vector3(0, -18, -6), "kepala": Vector3(0, 0, 14), "lain": Vector3(0, 0.9, 0),
		"ka": Vector3(0.18, 0.1, 0.6), "bilah": Vector3(0.3, 0.2, 1.0), "ki": Vector3(-0.46, -0.1, 0.0),
		"kaki_ka": Vector3(0.16, 0.16, -0.34), "kaki_ki": Vector3(-0.14, 0.08, 0.42), "telapak": Vector3(40, 0, 0)})
	var habis: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.06, 0.1), "pinggul_r": Vector3(-2, -36, 0), "badan": Vector3(-14, -40, -12), "kepala": Vector3(0, 0, 24), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(0.5, 0.36, -0.06), "bilah": Vector3(0.9, 0.6, -0.4), "ki": Vector3(-0.4, -0.2, 0.2),
		"kaki_ka": Vector3(0.18, 0.14, -0.34), "kaki_ki": Vector3(-0.14, 0.08, 0.4), "telapak": Vector3(36, 0, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.7, siap], [1.0, siap], [1.35, lewat], [1.8, habis], [2.2, habis], [3.0, _jalan(0.0, t)]], u)


## Melipat badan ke samping sampai hampir dua, lalu berdiri lagi.
static func _elak(u: float, t: float) -> Array[Vector3]:
	var lipat: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.34, 0), "pinggul_r": Vector3(0, 20, 26), "badan": Vector3(10, 10, 48), "kepala": Vector3(20, 0, 70), "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(0.36, 0.3, 0.1), "bilah": Vector3(0.8, 0.5, -0.3), "ki": Vector3(-0.3, -0.5, 0.2),
		"kaki_ka": Vector3(0.36, 0.16, 0.0), "kaki_ki": Vector3(-0.22, 0.08, 0.06), "telapak": Vector3(30, 20, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.35, lipat], [0.7, lipat], [1.0, _jalan(0.0, t)]], u)
