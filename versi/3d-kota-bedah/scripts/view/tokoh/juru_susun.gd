extends RefCounted
## Juru Susun Tulang: dulu ia memasang rangka pajangan untuk kelas anatomi. Sekarang ia
## menyusun satu orang raksasa dari tulang yang tidak diakui siapa-siapa. Lengan kanannya
## sendiri juga pinjaman, bisa copot dan diganti, lihat pasang_lengan().

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")
const Jasad := preload("res://versi/3d-kota-bedah/scripts/view/jasad.gd")
const Tengkorak := preload("res://versi/3d-kota-bedah/scripts/view/tengkorak.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 1.1, "paha_x": 0.11, "paha_y": -0.03, "paha": 0.5, "betis": 0.5, "mata_kaki": 0.075,
	"pinggang": 0.12, "bahu_x": 0.25, "bahu_y": 0.5, "leher": Vector3(0.0, 0.65, -0.1), "lengan": 0.42, "hasta": 0.4, "genggam": 0.1, "sentuh": 0.021,
}
const TINGGI: float = 2.2
const NYALA: float = 1.0
const PANJANG_SENJATA: float = 1.25
const LENGAN_AWAL: String = "paha"
## Yang keempat: lengan yang terpasang saat itu.
const PAPAN: Array = [["jalan", 0.3, 160.0, "paha"], ["sapu", 1.0, 200.0, "paha"], ["pukul", 1.0, 150.0, "paha"], ["pukul", 1.45, 130.0, "paha"], ["susun", 4.0, 120.0, "paha"], ["garuk", 1.0, 160.0, "rusuk"],
	["lempar", 1.0, 150.0, "rusuk"], ["gigit", 1.0, 120.0, "rahang"], ["gigit", 1.4, 120.0, "rahang"], ["tampar", 1.35, 170.0, ""], ["pasang", 0.6, 150.0, ""], ["limbung", 0.0, 160.0, ""]]

const S_KULIT: int = 33
const KULIT: Color = Color(0.84, 0.82, 0.68, 0)
const TULANG: Color = Color(0.96, 0.9, 0.74, 0)
const SAPI: Color = Color(0.66, 0.44, 0.32, 0)
const KAWAT: Color = Color(0.62, 0.5, 0.3, 0.03)
const KAIN: Color = Color(0.58, 0.52, 0.46, 0)


static func buat() -> Dictionary:
	return {
		"panggul": _panggul(), "dada": _dada(), "kepala": Rangka.besarkan(_kepala(), Vector3.ONE * 1.3), "rahang": Rangka.besarkan(Jasad.rahang(_muka()).jadi(), Vector3.ONE * 1.3),
		"lengan_ka": _lengan(1.0), "lengan_ki": _lengan(-1.0), "hasta_ka": _hasta_pinjaman(), "hasta_ki": _hasta(), "tangan_ka": _cengkam(), "tangan_ki": _tangan(),
		"paha_ka": _paha(1.0), "paha_ki": _paha(-1.0), "betis_ka": _betis(1.0), "betis_ki": _betis(-1.0), "telapak_ka": _telapak(), "telapak_ki": _telapak(),
		"pedang": _pemukul(), "garu": _garu(), "catut": _catut(1.0), "catut_bawah": _catut(-1.0), "celemek": _celemek(), "kawat": _kawat(),
	}


static func gantung() -> Dictionary:
	return {
		"garu": {"pada": "pedang", "di": Vector3.ZERO, "ikut": 1.0, "ayun": 0.0},
		"catut": {"pada": "pedang", "di": Vector3(0, -0.06, 0), "ikut": 1.0, "ayun": 0.0},
		"catut_bawah": {"pada": "pedang", "di": Vector3(0, -0.06, 0), "ikut": 1.0, "ayun": 0.0, "reaksi": [Vector3(58, 0, 0), Vector3.ZERO]},
		"celemek": {"pada": "panggul", "di": Vector3(0, 0.05, -0.13), "ikut": 0.3, "ayun": 0.6, "dorong": 0.85},
		"kawat": {"pada": "panggul", "di": Vector3(-0.19, 0.04, 0.02), "ikut": 0.0, "ayun": 1.1},
	}


## Lengan kanan yang sedang terpasang. Kosong: hanya pangkal lengannya yang tersisa.
static func pasang_lengan(r: Rangka, lengan: String) -> void:
	for b: Array in [["pedang", lengan == "paha"], ["garu", lengan == "rusuk"], ["catut", lengan == "rahang"], ["catut_bawah", lengan == "rahang"], ["hasta_ka", lengan != ""], ["tangan_ka", lengan != ""]]:
		(r.bagian[b[0]] as Node3D).visible = b[1]


static func _tulang() -> Adonan:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.TULANG, TULANG, 3.2)
	return a


static func _muka() -> Dictionary:
	return {
		"sel": S_KULIT, "warna": Color(0.96, 0.92, 0.78, 0), "skala": 4.0, "mata": Color(1.0, 0.72, 0.34, 0.8), "mata_r": 0.015, "manik": 0.0, "soket": Color(0.1, 0.06, 0.06, 0), "dalam": 0.022,
		"gigi": 10, "panjang_gigi": 0.022, "runcing": 0.8, "hidung": 0.0, "lidah": 0.0,
		# Muka panjang dan sempit, dagunya maju.
		"ubah": func(p: Vector3) -> Vector3: return Vector3(p.x * 0.9, p.y * 1.16, p.z - (0.012 if p.y < -0.03 else 0.0))}


static func _kepala() -> ArrayMesh:
	var a: Adonan = Jasad.kepala(_muka())
	# Topi kulit tukang, penutup telinganya turun sampai rahang.
	a.pakai(18, SAPI, 5.0)
	a.sambung([Adonan.cincin(Vector3(0, 0.1, 0.012), Vector3(0, 1, 0.3), 0.088, 0.1, 10), Adonan.cincin(Vector3(0, 0.155, 0.012), Vector3(0, 1, 0.2), 0.08, 0.088, 10), Adonan.cincin(Vector3(0, 0.2, 0.01), Vector3.UP, 0.04, 0.046, 10)], [0.75, 1.1, 1.2])
	for s: float in [-1.0, 1.0]:
		a.pelat(PackedVector3Array([Vector3(0.08 * s, 0.12, -0.03), Vector3(0.082 * s, 0.12, 0.05), Vector3(0.078 * s, -0.05, 0.04), Vector3(0.076 * s, -0.07, 0.0)]), Vector3(0.014, 0, 0))
	# Kaca pembesar di mata kanannya, talinya melingkari kepala.
	a.pakai(Adonan.Sel.POLOS, Jasad.KUNINGAN)
	var o: Vector3 = Vector3(0.035, 0.054, -0.084)
	var maju: Vector3 = Vector3(0.004, -0.006, -0.085)
	a.batang(o, o + maju, [[0.0, 0.027], [0.3, 0.024], [0.32, 0.029], [0.86, 0.031], [0.88, 0.036], [1.0, 0.036]], 9, [0.7, 1.0, 1.2, 1.0, 1.3, 1.0])
	a.pakai(Adonan.Sel.POLOS, Color(0.6, 0.92, 1.0, 0.95))
	a.batang(o + maju, o + maju * 1.06, [[0.0, 0.03], [1.0, 0.024]], 9)
	a.pakai(18, Color(0.3, 0.2, 0.15, 0), 6.0)
	a.sambung([Adonan.cincin(Vector3(0, 0.058, 0.002), Vector3(0, 1, 0.1), 0.08, 0.106, 10), Adonan.cincin(Vector3(0, 0.08, 0.002), Vector3(0, 1, 0.1), 0.08, 0.106, 10)], [0.8, 1.1], false)
	return a.jadi()


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var b: Array = Jasad.irisan_dada(1.16, 0.94, 1.18, 0.9)
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.66, -0.1, Rect2(0, 0, 1, 1), Vector3.ZERO, 2.0, 2.0)
	a.warna = KULIT
	Jasad.badan(a, b, 12)
	a.uv_khusus = Callable()
	a.pakai(S_KULIT, Color(0.96, 0.92, 0.76, 0), 4.0)
	Jasad.rusuk(a, b, 0.16, 0.4, 6, 0.011)
	# Lehernya terlalu panjang: ada ruas tulang orang lain di dalamnya.
	a.pakai(Adonan.Sel.TULANG, TULANG, 3.2)
	for i: int in 5:
		var u: float = float(i) / 4.0
		a.balok(Vector3(0, lerpf(0.54, 0.66, u), lerpf(0.02, -0.09, u)), Vector3(0.08, 0.032, 0.085), Basis(Vector3.RIGHT, -0.6 * u), 0.85)
	# Dada celemeknya, digantung di leher.
	a.pakai(18, SAPI, 4.0)
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.44, 26.0], [0.3, 44.0], [0.1, 62.0], [-0.07, 70.0]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 7:
			q.append(Jasad.di(b, float(r[0]), lerpf(-float(r[1]), float(r[1]), float(k) / 6.0), 0.018))
		baris.append(q)
	Jasad.kain(a, baris, [1.1, 1.0, 0.95, 0.8], false, 0.014)
	for s: float in [-1.0, 1.0]:
		a.batang(Jasad.di(b, 0.44, 24.0 * s, 0.02), Vector3(0.07 * s, 0.6, 0.03), [[0.0, 0.012], [1.0, 0.012]], 4)
	_rak_punggung(a)
	return a.jadi()


## Rak pikul di punggung: tulang panjang yang belum dapat tempat, menjulang di atas kepalanya.
static func _rak_punggung(a: Adonan) -> void:
	a.pakai(49, Color(0.62, 0.5, 0.42, 0), 2.0)
	for s: float in [-1.0, 1.0]:
		a.balok(Vector3(0.18 * s, 0.32, 0.22), Vector3(0.05, 0.96, 0.05), Basis(Vector3.RIGHT, 0.1))
		a.balok(Vector3(0.18 * s, -0.12, 0.3), Vector3(0.045, 0.05, 0.24))
	for y: float in [-0.08, 0.28, 0.66]:
		a.balok(Vector3(0, y, 0.2 + 0.1 * y), Vector3(0.44, 0.06, 0.035))
	a.balok(Vector3(0, -0.12, 0.33), Vector3(0.42, 0.03, 0.2))
	a.pakai(18, SAPI, 5.0)
	for s: float in [-1.0, 1.0]:
		var t: Array[Vector3] = [Vector3(0.14 * s, 0.5, 0.2), Vector3(0.15 * s, 0.56, 0.02), Vector3(0.15 * s, 0.4, -0.12), Vector3(0.18 * s, 0.1, -0.06), Vector3(0.17 * s, 0.0, 0.18)]
		for i: int in 4:
			a.batang(t[i], t[i + 1], [[0.0, 0.016], [1.0, 0.016]], 4)
	for i: int in 9:
		var x: float = (float(i) - 4.0) * 0.042
		var tinggi: float = 0.92 + 0.24 * absf(sin(float(i) * 2.3))
		var gelap: float = 0.82 + 0.2 * absf(sin(float(i) * 1.7))
		a.pakai(Adonan.Sel.TULANG, Color(TULANG.r * gelap, TULANG.g * gelap, TULANG.b * gelap, 0), 3.2)
		a.tulang(Vector3(x * 0.8, -0.08, 0.29 + 0.03 * float(i % 3)), Vector3(x * 2.4, tinggi, 0.35 + 0.05 * float(i % 3)), 0.024 + 0.006 * float(i % 2))
	for o: Vector3 in [Vector3(-0.12, 0.36, 0.4), Vector3(0.12, 0.06, 0.4)]:
		a.tempel(Tengkorak.kepala(), Transform3D(Basis(Vector3.UP, PI), o), Color(0.74, 0.68, 0.54, 0.0))


static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(17, 0.14, -0.2, Rect2(0, 0, 1, 1), Vector3.ZERO, 2.0)
	a.warna = KAIN
	Jasad.badan(a, [[0.14, 0.13, 0.086, 0.09, 0.85], [0.06, 0.138, 0.094, 0.104, 1.0], [-0.03, 0.166, 0.108, 0.124, 0.95], [-0.1, 0.16, 0.104, 0.122, 1.0], [-0.18, 0.1, 0.08, 0.09, 0.5]], 10)
	a.uv_khusus = Callable()
	Jasad.gelang(a, 0.06, 0.156, 0.116, 0.055, SAPI, 0.0, 18)
	# Alat kerjanya terselip di sabuk.
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	for i: int in 3:
		var s: float = deg_to_rad(58.0 + 22.0 * float(i))
		var p: Vector3 = Vector3(sin(s) * 0.17, 0.07, -cos(s) * 0.128)
		a.batang(p + Vector3(0, 0.05, 0), p + Vector3(sin(s) * 0.02, -0.16 - 0.03 * float(i % 2), -cos(s) * 0.02), [[0.0, 0.012], [0.5, 0.01], [0.55, 0.018], [1.0, 0.008]], 5)
	return a.jadi()


static func _celemek() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(18, SAPI, 3.0)
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.0, 0.15], [-0.22, 0.2], [-0.48, 0.215], [-0.72, 0.2]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 7:
			var x: float = (float(k) / 6.0 - 0.5) * 2.0
			q.append(Vector3(x * float(r[1]), float(r[0]) + (0.05 * float((k * 4) % 5) / 4.0 if float(r[0]) < -0.6 else 0.0), x * x * 0.07))
		baris.append(q)
	Jasad.kain(a, baris, [0.9, 1.05, 1.0, 0.72], false, 0.014, Vector3(0, 0, 0.6))
	return a.jadi()


static func _kawat() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, KAWAT)
	for j: int in 3:
		var r: float = 0.085 + 0.008 * float(j)
		for i: int in 9:
			var s: float = TAU * float(i) / 9.0
			var e: float = TAU * float(i + 1) / 9.0
			a.batang(Vector3(-0.012 * float(j), -0.11 + cos(s) * r, sin(s) * r), Vector3(-0.012 * float(j), -0.11 + cos(e) * r, sin(e) * r), [[0.0, 0.006], [1.0, 0.006]], 3)
	return a.jadi()


static func _lengan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.07, -0.46, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 2.0)
	a.warna = KULIT
	Jasad.lengan(a, s, 1.16, 0.42)
	a.uv_khusus = Callable()
	# Lengan bajunya digulung.
	Jasad.gelang(a, -0.08, 0.074, 0.078, 0.08, KAIN, 0.04, 17)
	Jasad.gelang(a, -0.15, 0.068, 0.074, 0.05, KAIN * 0.85, -0.05, 17)
	if s > 0.0:
		# Soket kuningan di sikunya, tempat lengan pinjaman dibaut.
		a.pakai(Adonan.Sel.POLOS, Jasad.KUNINGAN)
		a.batang(Vector3(0, -0.35, 0), Vector3(0, -0.46, 0), [[0.0, 0.05], [0.12, 0.062], [0.85, 0.064], [1.0, 0.05]], 9, [0.8, 1.2, 1.0, 0.7])
		a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
		for i: int in 4:
			var d: Vector3 = Vector3(cos(TAU * float(i) / 4.0), 0, sin(TAU * float(i) / 4.0))
			a.batang(d * 0.05 + Vector3(0, -0.41, 0), d * 0.085 + Vector3(0, -0.41, 0), [[0.0, 0.012], [1.0, 0.012]], 5)
	return a.jadi()


static func _hasta() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.05, -0.44, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 2.0)
	a.warna = KULIT
	Jasad.hasta(a, -1.0, 1.12, 0.4)
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, KAWAT)
	for i: int in 5:
		a.batang(Vector3(0, -0.3 - 0.018 * float(i), 0), Vector3(0, -0.309 - 0.018 * float(i), 0), [[0.0, 0.041], [1.0, 0.041]], 7)
	return a.jadi()


static func _hasta_pinjaman() -> ArrayMesh:
	var a: Adonan = _tulang()
	a.tulang(Vector3(0.022, 0.01, 0.006), Vector3(0.022, -0.41, 0.0), 0.024)
	a.tulang(Vector3(-0.024, -0.02, -0.006), Vector3(-0.02, -0.41, 0.0), 0.02)
	a.pakai(18, SAPI, 6.0)
	for y: float in [-0.1, -0.3]:
		a.batang(Vector3(0, y + 0.022, 0), Vector3(0, y - 0.022, 0), [[0.0, 0.05], [1.0, 0.05]], 8, [1.1, 0.8])
	return a.jadi()


## Ragum di ujung lengannya. Yang dijepit bisa apa saja.
static func _cengkam() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	a.batang(Vector3(0, 0.02, 0), Vector3(0, -0.06, 0), [[0.0, 0.05], [0.5, 0.058], [1.0, 0.05]], 8, [0.8, 1.2, 0.9])
	for s: float in [-1.0, 1.0]:
		a.balok(Vector3(0.062 * s, -0.1, 0), Vector3(0.03, 0.13, 0.1))
	a.pakai(Adonan.Sel.POLOS, Jasad.KUNINGAN)
	a.batang(Vector3(0.06, -0.1, 0), Vector3(0.16, -0.1, 0), [[0.0, 0.014], [0.7, 0.014], [0.72, 0.034], [1.0, 0.034]], 6)
	return a.jadi()


static func _tangan() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(S_KULIT, Color(0.78, 0.74, 0.6, 0), 5.0)
	Jasad.tangan(a, -1.0, 1.36, 0.25, 1.0, 0.03, 1.2)
	return a.jadi()


static func _paha(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(17, 0.05, -0.54, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 3.0)
	a.warna = KAIN
	Jasad.paha(a, s, 0.98, 0.5)
	return a.jadi()


static func _betis(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(17, 0.05, -0.54, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 3.0)
	a.warna = KAIN * 0.86
	Jasad.betis(a, s, 1.0, 0.5)
	a.uv_khusus = Callable()
	for i: int in 3:
		Jasad.gelang(a, -0.2 - 0.09 * float(i), 0.052 - 0.006 * float(i), 0.066 - 0.009 * float(i), 0.04, SAPI, 0.05 if i % 2 else -0.05, 18, 0.01)
	return a.jadi()


static func _telapak() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	Jasad.bot(a, 1.16, Color(0.6, 0.42, 0.32, 0))
	return a.jadi()


# --- Tiga lengan pinjaman. Gagangnya di titik nol, ujungnya ke -Y ---------------------------

static func _pemukul() -> ArrayMesh:
	var a: Adonan = _tulang()
	a.batang(Vector3(0, 0.16, 0), Vector3(0, -1.02, 0), [[0.0, 0.05], [0.08, 0.066], [0.2, 0.046], [0.55, 0.044], [0.82, 0.058], [0.94, 0.1], [1.0, 0.085]], 8, [0.8, 1.0, 0.85, 1.0, 0.95, 1.1, 0.9])
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0.055 * s, -0.94, 0.04), Vector3(0.075 * s, -1.16, -0.04), [[0.0, 0.05], [0.5, 0.086], [1.0, 0.04]], 7, [0.9, 1.1, 0.9])
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	for y: float in [-0.08, -0.74]:
		a.batang(Vector3(0, y + 0.03, 0), Vector3(0, y - 0.03, 0), [[0.0, 0.062], [1.0, 0.062]], 8, [1.1, 0.8])
	for i: int in 7:
		var s: float = TAU * float(i) / 7.0
		var d: Vector3 = Vector3(cos(s), 0, sin(s))
		var p: Vector3 = Vector3(0, -0.9 - 0.07 * float(i % 3), 0)
		a.batang(p + d * 0.06, p + d * 0.19, [[0.0, 0.014], [1.0, 0.002]], 4)
	return a.jadi()


static func _garu() -> ArrayMesh:
	var a: Adonan = _tulang()
	# Tulang belikat jadi telapaknya, lima rusuk jadi jarinya.
	a.pelat(PackedVector3Array([Vector3(-0.05, 0.06, 0), Vector3(0.05, 0.06, 0), Vector3(0.18, -0.2, 0), Vector3(0.1, -0.32, 0), Vector3(-0.1, -0.32, 0), Vector3(-0.18, -0.2, 0)]), Vector3(0, 0, 0.034))
	for i: int in 5:
		var x: float = (float(i) - 2.0) * 0.075
		var t: Array[Vector3] = [Vector3(x, -0.22, 0.0), Vector3(x * 1.9, -0.5, 0.035), Vector3(x * 2.3, -0.76, -0.03), Vector3(x * 2.1, -0.96, -0.2)]
		for j: int in 3:
			a.batang(t[j], t[j + 1], [[0.0, 0.03 - 0.006 * float(j)], [1.0, 0.024 - 0.006 * float(j) if j < 2 else 0.003]], 5)
	a.pakai(Adonan.Sel.POLOS, KAWAT)
	for y: float in [-0.25, -0.29]:
		a.batang(Vector3(-0.17, y, -0.024), Vector3(0.17, y, -0.024), [[0.0, 0.007], [1.0, 0.007]], 4)
	return a.jadi()


## Rahang lembu. depan 1: yang tetap, -1: yang membuka ke depan. Engselnya di titik nol.
static func _catut(depan: float) -> ArrayMesh:
	var a: Adonan = _tulang()
	for s: float in [-1.0, 1.0]:
		var t: Array[Vector3] = [Vector3(0.13 * s, 0.03, 0.02 * depan), Vector3(0.14 * s, -0.2, 0.075 * depan), Vector3(0.1 * s, -0.5, 0.08 * depan), Vector3(0.03 * s, -0.74, 0.065 * depan)]
		a.pakai(Adonan.Sel.TULANG, TULANG, 3.2)
		for j: int in 3:
			a.batang(t[j], t[j + 1], [[0.0, 0.05 - 0.007 * float(j)], [1.0, 0.043 - 0.007 * float(j)]], 6)
		a.pakai(Adonan.Sel.TULANG, Jasad.GIGI, 5.0)
		for i: int in 8:
			var u: float = float(i) / 7.0 * 2.0
			var p: Vector3 = t[1].lerp(t[2], u) if u < 1.0 else t[2].lerp(t[3], u - 1.0)
			a.batang(p, p + Vector3(0, -0.01, -0.085 * depan), [[0.0, 0.024], [0.6, 0.021], [1.0, 0.007]], 4, [0.7, 1.0, 1.05])
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	a.batang(Vector3(-0.17, 0.0, 0), Vector3(0.17, 0.0, 0), [[0.0, 0.02], [1.0, 0.02]], 6)
	return a.jadi()


# --- Gerak -----------------------------------------------------------------------------------

static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"datang":
			return _datang(u, t)
		"diam":
			return _diam(t)
		"susun":
			return _susun(t)
		"dengar":
			return _dengar(t)
		"sapu":
			return _sapu(u, t)
		"pukul":
			return _pukul(u, t)
		"garuk":
			return _garuk(u, t)
		"lempar":
			return _lempar(u, t)
		"gigit":
			return _gigit(u, t)
		"tampar":
			return _tampar(u, t)
		"pasang":
			return _pasang(u, t)
		"limbung":
			return _limbung(t)
	return _jalan(u, t)


## Bungkuk oleh beban di punggungnya, lengan pinjamannya terseret di belakang.
static func _jalan(fase: float, t: float) -> Array[Vector3]:
	var ka: Vector3 = Jasad.langkah(fase, 0.3, 0.09)
	var ki: Vector3 = Jasad.langkah(fase + 0.5, 0.3, 0.09)
	var s: float = sin(fase * TAU)
	var n: float = sin(t * 1.9)
	return Jasad.pose({
		"pinggul": Vector3(s * 0.03, -0.1 + absf(s) * 0.02, 0), "pinggul_r": Vector3(8, s * 6.0, s * 3.0), "badan": Vector3(24 + n * 1.5, -s * 8.0, -s * 3.0), "kepala": Vector3(4, s * 4.0, n * 5.0), "lain": Vector3(0, 0.12 + 0.08 * maxf(0.0, n), 0.12),
		"ka": Vector3(0.16, -0.7 + 0.02 * n, 0.12 + s * 0.06), "bilah": Vector3(0.1, -0.5, -0.86), "ki": Vector3(-0.1, -0.52, 0.42 - s * 0.08),
		"kaki_ka": Vector3(0.15, ka.x, ka.y), "kaki_ki": Vector3(-0.15, ki.x, ki.y), "telapak": Vector3(ka.z, ki.z, 0)})


static func _diam(t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.4)
	return Jasad.pose({
		"pinggul": Vector3(0, -0.08 + n * 0.008, 0), "pinggul_r": Vector3(6, 0, 0), "badan": Vector3(20 + n * 1.5, 0, 0), "kepala": Vector3(8, 0, 6.0 * sin(t * 0.7)), "lain": Vector3(0, 0.1, 0.12),
		"ka": Vector3(0.18, -0.72, 0.1), "bilah": Vector3(0.12, -0.6, -0.8), "ki": Vector3(-0.08, -0.5, 0.46),
		"kaki_ka": Vector3(0.17, 0.075, -0.1), "kaki_ki": Vector3(-0.15, 0.075, 0.1)})


## Berhenti bekerja dan memiringkan kepala ke atas.
static func _dengar(t: float) -> Array[Vector3]:
	return Jasad.pose({
		"pinggul": Vector3(0, -0.04, 0), "pinggul_r": Vector3(2, 0, 0), "badan": Vector3(8, 6, 0), "kepala": Vector3(-20, 14, 18.0 + 2.0 * sin(t * 1.1)), "lain": Vector3(0, 0.25, 0),
		"ka": Vector3(0.18, -0.74, 0.06), "bilah": Vector3(0.12, -0.8, -0.5), "ki": Vector3(-0.12, -0.5, 0.42),
		"kaki_ka": Vector3(0.17, 0.075, -0.08), "kaki_ki": Vector3(-0.15, 0.075, 0.08)})


## Menimbang sepotong tulang, lalu menaruhnya di susunan di depannya.
static func _susun(t: float) -> Array[Vector3]:
	var timbang: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.08, -0.02), "pinggul_r": Vector3(6, 4, 0), "badan": Vector3(22, 6, 0), "kepala": Vector3(20, 10, -8), "lain": Vector3(0, 0.05, 0),
		"ka": Vector3(0.2, -0.72, 0.04), "bilah": Vector3(0.1, -0.8, -0.5), "ki": Vector3(-0.02, -0.3, 0.5),
		"kaki_ka": Vector3(0.17, 0.075, -0.14), "kaki_ki": Vector3(-0.16, 0.075, 0.12)})
	var taruh: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.06, 0.06), "pinggul_r": Vector3(6, -6, 0), "badan": Vector3(14, -8, 0), "kepala": Vector3(2, 4, 10), "lain": Vector3(0, 0.1, 0),
		"ka": Vector3(0.22, -0.7, 0.0), "bilah": Vector3(0.1, -0.8, -0.5), "ki": Vector3(0.12, 0.02, 0.76),
		"kaki_ka": Vector3(0.17, 0.075, -0.14), "kaki_ki": Vector3(-0.16, 0.075, 0.12), "telapak": Vector3(10, 0, 0)})
	return Gerak.deret([[0.0, timbang], [2.2, timbang], [3.2, taruh], [5.4, taruh], [7.0, timbang]], fposmod(t, 7.0))


static func _datang(u: float, t: float) -> Array[Vector3]:
	var kaget: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.02, -0.06), "pinggul_r": Vector3(-2, -10, 0), "badan": Vector3(-6, -12, 0), "kepala": Vector3(-8, 0, 14), "lain": Vector3(0, 0.8, 0.6),
		"ka": Vector3(0.6, 0.1, 0.1), "bilah": Vector3(0.7, 0.6, 0.2), "ki": Vector3(-0.6, -0.1, 0.2),
		"kaki_ka": Vector3(0.22, 0.075, -0.2), "kaki_ki": Vector3(-0.2, 0.075, 0.16)})
	return Gerak.deret([[0.0, _susun(0.0)], [0.35, _susun(0.0)], [0.62, kaget], [0.84, kaget], [1.0, _jalan(0.0, t)]], u)


static func _limbung(t: float) -> Array[Vector3]:
	var n: float = sin(t * 5.0)
	return Jasad.pose({
		"pinggul": Vector3(0, -0.34, -0.14), "pinggul_r": Vector3(-4, 14, 0), "badan": Vector3(30 + n * 4.0, 20, -10), "kepala": Vector3(26, 0, -14 + n * 8.0), "lain": Vector3(0, 0.7, 0.4),
		"ka": Vector3(0.34, -0.3, -0.1), "bilah": Vector3(0.4, -0.8, -0.2), "ki": Vector3(0.36, -0.34, 0.24),
		"kaki_ka": Vector3(0.24, 0.075, -0.3), "kaki_ki": Vector3(-0.22, 0.075, 0.26)})


static func _sapu(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0.04, -0.2, -0.1), "pinggul_r": Vector3(8, -34, 0), "badan": Vector3(20, -42, 4), "kepala": Vector3(4, -6, 0), "lain": Vector3(0, 0.35, 0),
		"ka": Vector3(0.6, -0.2, -0.36), "bilah": Vector3(0.7, 0.12, -0.7), "ki": Vector3(-0.02, -0.3, 0.5),
		"kaki_ka": Vector3(0.24, 0.075, -0.34), "kaki_ki": Vector3(-0.2, 0.075, 0.26)})
	var tengah: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.24, 0.06), "pinggul_r": Vector3(12, -4, 0), "badan": Vector3(26, -6, 0), "kepala": Vector3(-4, 0, 0), "lain": Vector3(0, 0.7, 0),
		"ka": Vector3(0.24, -0.34, 0.66), "bilah": Vector3(0.3, -0.1, 1.0), "ki": Vector3(-0.46, -0.36, 0.1),
		"kaki_ka": Vector3(0.24, 0.075, -0.34), "kaki_ki": Vector3(-0.2, 0.075, 0.34), "telapak": Vector3(16, 0, 0)})
	var habis: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(-0.04, -0.22, 0.08), "pinggul_r": Vector3(10, 34, 0), "badan": Vector3(24, 44, -4), "kepala": Vector3(0, 10, 0), "lain": Vector3(0, 0.5, 0),
		"ka": Vector3(-0.5, -0.3, 0.46), "bilah": Vector3(-0.96, -0.06, -0.2), "ki": Vector3(-0.5, -0.4, -0.3),
		"kaki_ka": Vector3(0.22, 0.1, -0.34), "kaki_ki": Vector3(-0.22, 0.075, 0.34), "telapak": Vector3(26, 0, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.75, siap], [1.0, siap], [1.4, tengah], [1.9, habis], [2.4, habis], [3.0, _jalan(0.0, t)]], u)


static func _pukul(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.04, -0.14), "pinggul_r": Vector3(-8, -10, 0), "badan": Vector3(-14, -12, 0), "kepala": Vector3(-6, 0, 0), "lain": Vector3(0, 0.55, 0),
		"ka": Vector3(0.1, 0.72, -0.06), "bilah": Vector3(0.05, 0.62, -0.78), "ki": Vector3(-0.2, 0.42, 0.46),
		"kaki_ka": Vector3(0.18, 0.075, -0.3), "kaki_ki": Vector3(-0.17, 0.075, 0.22)})
	var jatuh: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.44, 0.18), "pinggul_r": Vector3(20, 6, 0), "badan": Vector3(46, 4, 0), "kepala": Vector3(-4, 0, 0), "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(-0.02, -0.46, 0.62), "bilah": Vector3(0, -0.36, 0.94), "ki": Vector3(-0.4, -0.5, 0.2),
		"kaki_ka": Vector3(0.2, 0.13, -0.42), "kaki_ki": Vector3(-0.2, 0.075, 0.44), "telapak": Vector3(34, 0, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.7, siap], [1.0, siap], [1.45, jatuh], [2.5, jatuh], [3.0, _jalan(0.0, t)]], u)


static func _garuk(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0.03, -0.16, -0.1), "pinggul_r": Vector3(4, -26, 0), "badan": Vector3(6, -30, 6), "kepala": Vector3(0, 0, -6), "lain": Vector3(0, 0.5, 0),
		"ka": Vector3(0.46, 0.46, -0.2), "bilah": Vector3(0.35, 0.86, 0.1), "ki": Vector3(-0.06, -0.3, 0.52),
		"kaki_ka": Vector3(0.22, 0.075, -0.32), "kaki_ki": Vector3(-0.2, 0.075, 0.24)})
	var tebas: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.28, 0.1), "pinggul_r": Vector3(14, 6, 0), "badan": Vector3(30, 10, 0), "kepala": Vector3(-6, 0, 0), "lain": Vector3(0, 0.7, 0),
		"ka": Vector3(0.1, -0.24, 0.74), "bilah": Vector3(-0.1, -0.34, 0.92), "ki": Vector3(-0.46, -0.4, -0.1),
		"kaki_ka": Vector3(0.22, 0.1, -0.36), "kaki_ki": Vector3(-0.2, 0.075, 0.36), "telapak": Vector3(24, 0, 0)})
	var habis: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(-0.03, -0.26, 0.1), "pinggul_r": Vector3(12, 30, 0), "badan": Vector3(30, 36, -4), "kepala": Vector3(-2, 8, 0), "lain": Vector3(0, 0.4, 0),
		"ka": Vector3(-0.42, -0.52, 0.42), "bilah": Vector3(-0.72, -0.66, 0.1), "ki": Vector3(-0.46, -0.4, -0.3),
		"kaki_ka": Vector3(0.22, 0.1, -0.36), "kaki_ki": Vector3(-0.2, 0.075, 0.36), "telapak": Vector3(24, 0, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.7, siap], [1.0, siap], [1.35, tebas], [1.8, habis], [2.3, habis], [3.0, _jalan(0.0, t)]], u)


static func _lempar(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0.03, -0.12, -0.14), "pinggul_r": Vector3(0, -34, 0), "badan": Vector3(-4, -40, 4), "kepala": Vector3.ZERO, "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(0.44, 0.34, -0.46), "bilah": Vector3(0.3, 0.72, -0.62), "ki": Vector3(-0.1, -0.08, 0.78),
		"kaki_ka": Vector3(0.22, 0.075, -0.36), "kaki_ki": Vector3(-0.18, 0.075, 0.26)})
	var lepas: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.22, 0.14), "pinggul_r": Vector3(12, 16, 0), "badan": Vector3(26, 22, 0), "kepala": Vector3(-6, 0, 0), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(-0.06, -0.02, 0.8), "bilah": Vector3(-0.12, 0.1, 1.0), "ki": Vector3(-0.44, -0.46, -0.2),
		"kaki_ka": Vector3(0.2, 0.12, -0.4), "kaki_ki": Vector3(-0.18, 0.075, 0.38), "telapak": Vector3(30, 0, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.6, siap], [1.0, siap], [1.3, lepas], [2.1, lepas], [3.0, _jalan(0.0, t)]], u)


## Rahangnya menganga selama ancang-ancang, lalu mengatup di ujung terkaman.
static func _gigit(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0.02, -0.3, -0.2), "pinggul_r": Vector3(10, -24, 0), "badan": Vector3(22, -26, 0), "kepala": Vector3(-4, 0, 0), "lain": Vector3(0, 0.2, 1),
		"ka": Vector3(0.3, -0.4, -0.38), "bilah": Vector3(0.0, 0.06, 1.0), "ki": Vector3(-0.16, -0.34, 0.5),
		"kaki_ka": Vector3(0.2, 0.075, -0.42), "kaki_ki": Vector3(-0.18, 0.075, 0.26)})
	var terkam: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.28, 0.24), "pinggul_r": Vector3(16, 8, 0), "badan": Vector3(30, 16, 0), "kepala": Vector3(-8, 0, 0), "lain": Vector3(0, 0.6, 1),
		"ka": Vector3(-0.04, -0.12, 0.8), "bilah": Vector3(0, -0.02, 1), "ki": Vector3(-0.44, -0.3, -0.2),
		"kaki_ka": Vector3(0.18, 0.15, -0.46), "kaki_ki": Vector3(-0.18, 0.075, 0.48), "telapak": Vector3(38, 0, 0)})
	var katup: Array[Vector3] = terkam.duplicate()
	katup[Rangka.LAIN] = Vector3(0, 0.2, 0)
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.6, siap], [1.0, siap], [1.3, terkam], [1.55, katup], [2.2, katup], [3.0, _jalan(0.0, t)]], u)


static func _tampar(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(-0.03, -0.14, -0.06), "pinggul_r": Vector3(6, 30, 0), "badan": Vector3(14, 36, 0), "kepala": Vector3(0, -6, 0), "lain": Vector3(0, 0.5, 0),
		"ka": Vector3(0.2, -0.3, 0.1), "ki": Vector3(-0.62, 0.06, -0.32),
		"kaki_ka": Vector3(0.2, 0.075, 0.2), "kaki_ki": Vector3(-0.2, 0.075, -0.28)})
	var kena: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.2, 0.08), "pinggul_r": Vector3(10, -20, 0), "badan": Vector3(26, -30, 0), "kepala": Vector3(-4, 0, 0), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(0.24, -0.34, -0.1), "ki": Vector3(0.16, -0.16, 0.76),
		"kaki_ka": Vector3(0.2, 0.075, 0.26), "kaki_ki": Vector3(-0.2, 0.1, -0.32), "telapak": Vector3(0, 24, 0)})
	var habis: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0.03, -0.2, 0.08), "pinggul_r": Vector3(10, -34, 0), "badan": Vector3(24, -46, 0), "kepala": Vector3(0, -6, 0), "lain": Vector3(0, 0.4, 0),
		"ka": Vector3(0.24, -0.34, -0.1), "ki": Vector3(0.5, -0.3, 0.42),
		"kaki_ka": Vector3(0.2, 0.075, 0.26), "kaki_ki": Vector3(-0.2, 0.1, -0.32), "telapak": Vector3(0, 24, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.7, siap], [1.0, siap], [1.35, kena], [1.8, habis], [2.3, habis], [3.0, _jalan(0.0, t)]], u)


## Menghadap dinding tulang: mengambil, membaut, lalu mengencangkan dua kali.
static func _pasang(u: float, t: float) -> Array[Vector3]:
	var ambil: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.02, 0.06), "pinggul_r": Vector3(-4, -10, 0), "badan": Vector3(-6, -14, 0), "kepala": Vector3(-16, 10, 0), "lain": Vector3(0, 0.1, 0),
		"ka": Vector3(0.3, -0.1, 0.2), "ki": Vector3(0.1, 0.5, 0.6), "kaki_ka": Vector3(0.17, 0.075, -0.1), "kaki_ki": Vector3(-0.15, 0.075, 0.1), "telapak": Vector3(14, 14, 0)})
	var sambung: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.14, 0), "pinggul_r": Vector3(6, -16, 0), "badan": Vector3(20, -20, 8), "kepala": Vector3(14, -26, 0), "lain": Vector3(0, 0.1, 0),
		"ka": Vector3(0.36, -0.26, 0.2), "bilah": Vector3(0.3, -0.4, 0.86), "ki": Vector3(0.44, -0.3, 0.42), "kaki_ka": Vector3(0.19, 0.075, -0.12), "kaki_ki": Vector3(-0.17, 0.075, 0.12)})
	var kencang: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.18, 0), "pinggul_r": Vector3(8, -20, 0), "badan": Vector3(28, -26, 10), "kepala": Vector3(16, -28, 0), "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(0.36, -0.28, 0.16), "bilah": Vector3(0.3, -0.4, 0.86), "ki": Vector3(0.5, -0.38, 0.32), "kaki_ka": Vector3(0.19, 0.075, -0.12), "kaki_ki": Vector3(-0.17, 0.075, 0.12)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.22, ambil], [0.42, ambil], [0.6, sambung], [0.72, kencang], [0.82, sambung], [0.92, kencang], [1.0, _jalan(0.0, t)]], u)
