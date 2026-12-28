extends RefCounted
## Penggerogot: murid yang dijahit supaya merangkak, lalu dibesarkan dari sisa meja bedah.
## Punggungnya penuh duri tulang belakang, moncongnya tumbuh dari muka manusia, dan ia
## masih memakai kerah serta topi muridnya.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")
const Jasad := preload("res://versi/3d-kota-bedah/scripts/view/jasad.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 0.78, "paha_x": 0.125, "paha_y": -0.02, "paha": 0.39, "betis": 0.38, "mata_kaki": 0.075,
	"pinggang": 0.1, "bahu_x": 0.2, "bahu_y": 0.43, "leher": Vector3(0.0, 0.6, -0.03), "lengan": 0.35, "hasta": 0.4, "genggam": 0.06, "sentuh": 0.021, "lentur": Vector3(-0.0, 0, -70),
}
const TINGGI: float = 1.25
const NYALA: float = 1.0
const PANJANG_SENJATA: float = 0.3
const LANGKAH: float = 1.5
const PAPAN: Array = [["jalan", 0.1, 180.0], ["jalan", 0.55, 100.0], ["gigit", 1.0, 200.0], ["gigit", 1.4, 140.0], ["koyak", 1.0, 190.0], ["koyak", 1.4, 215.0], ["terjang", 1.0, 120.0], ["terjang", 1.5, 130.0], ["mundur", 0.5, 120.0], ["limbung", 0.0, 160.0]]

const KULIT: Color = Color(1.0, 0.94, 0.9, 0)
const HIJAU: Rect2 = Rect2(0.0, 0.0, 0.49, 0.49)
const JAHIT_HIJAU: Rect2 = Rect2(0.51, 0.0, 0.48, 0.49)
const UNGU: Rect2 = Rect2(0.0, 0.51, 0.49, 0.48)
const KUKU: Color = Color(0.12, 0.09, 0.08, 0)


static func buat() -> Dictionary:
	return {
		"panggul": _panggul(), "dada": _dada(), "kepala": Rangka.besarkan(_kepala(), Vector3.ONE * 1.3), "rahang": Rangka.besarkan(Jasad.rahang(_muka()).jadi(), Vector3.ONE * 1.3),
		"lengan_ka": _lengan(1.0), "lengan_ki": _lengan(-1.0), "hasta_ka": _hasta(1.0), "hasta_ki": _hasta(-1.0), "tangan_ka": _tangan(1.0), "tangan_ki": _tangan(-1.0),
		"paha_ka": _paha(1.0), "paha_ki": _paha(-1.0), "betis_ka": _betis(1.0), "betis_ki": _betis(-1.0), "telapak_ka": _telapak(1.0), "telapak_ki": _telapak(-1.0),
		"rantai": _rantai(), "sobekan": _sobekan(),
	}


static func gantung() -> Dictionary:
	return {
		"rantai": {"pada": "dada", "di": Vector3(0.02, 0.475, -0.085), "ikut": 0.0, "ayun": 1.3},
		"sobekan": {"pada": "dada", "di": Vector3(0.0, 0.3, 0.1), "ikut": 0.75, "ayun": 0.8},
	}


static func _muka() -> Dictionary:
	return {
		"sel": 33, "warna": Color(0.96, 0.9, 0.84, 0), "skala": 5.0, "mata": Color(1.0, 0.86, 0.36, 1.0), "mata_r": 0.0145, "manik": 0.26, "soket": Color(0.32, 0.06, 0.08, 0), "dalam": 0.022,
		"gigi": 9, "panjang_gigi": 0.036, "runcing": 0.12, "hidung": 0.0, "lidah": 1.7, "gusi": Color(0.52, 0.1, 0.12, 0),
		# Moncong: muka bawahnya ditarik maju, dahinya miring ke belakang.
		"ubah": func(p: Vector3) -> Vector3:
			var bawah: float = clampf((0.05 - p.y) / 0.05, 0.0, 1.0) * clampf((-p.z - 0.03) / 0.05, 0.0, 1.0)
			var atas: float = clampf((p.y - 0.09) / 0.07, 0.0, 1.0)
			return Vector3(p.x * lerpf(1.0, 0.9, bawah), p.y * lerpf(1.0, 0.86, atas), p.z - 0.062 * bawah + 0.03 * atas)}


static func _kepala() -> ArrayMesh:
	var a: Adonan = Jasad.kepala(_muka())
	# Jahitan dari sudut mulut ke pelipis: bekas tempat moncongnya ditarik.
	for s: float in [-1.0, 1.0]:
		Jasad.jahit(a, [Vector3(0.05 * s, -0.022, -0.098), Vector3(0.069 * s, 0.004, -0.066), Vector3(0.081 * s, 0.03, -0.02), Vector3(0.08 * s, 0.07, 0.02)] as Array[Vector3], Vector3(s, 0, -0.2), 0.022, 0.014)
		# Telinga sobek yang runcing.
		a.pakai(33, Color(0.9, 0.8, 0.74, 0), 5.0)
		a.pelat(PackedVector3Array([Vector3(0.078 * s, 0.04, -0.01), Vector3(0.12 * s, 0.1, 0.05), Vector3(0.104 * s, 0.06, 0.05), Vector3(0.112 * s, 0.03, 0.045), Vector3(0.08 * s, 0.0, 0.018)]), Vector3(0.007, 0, 0))
	# Topi murid persegi yang dijahit ke kulit kepala, miring.
	var b: Basis = Basis(Vector3.BACK, -0.2) * Basis(Vector3.RIGHT, 0.24)
	var o: Vector3 = Vector3(0.012, 0.126, 0.04)
	a.pakai(29, Color(0.72, 0.68, 0.8, 0), 6.0)
	a.sambung([Adonan.cincin(o + b * Vector3(0, -0.02, 0), b.y, 0.072, 0.08, 8, b.z), Adonan.cincin(o + b * Vector3(0, 0.034, 0), b.y, 0.068, 0.076, 8, b.z)], [0.7, 1.0])
	a.balok(o + b * Vector3(0, 0.044, 0), Vector3(0.27, 0.018, 0.27), b)
	a.pakai(Adonan.Sel.POLOS, Jasad.KUNINGAN)
	for s: float in [-1.0, 1.0]:
		a.balok(o + b * Vector3(0.132 * s, 0.045, 0), Vector3(0.012, 0.022, 0.276), b)
		a.balok(o + b * Vector3(0, 0.045, 0.132 * s), Vector3(0.276, 0.022, 0.012), b)
	a.balok(o + b * Vector3(0, 0.056, 0), Vector3(0.022, 0.012, 0.022), b)
	a.batang(o + b * Vector3(0, 0.056, 0), o + b * Vector3(0.138, 0.058, -0.05), [[0.0, 0.005], [1.0, 0.005]], 4)
	a.batang(o + b * Vector3(0.14, 0.056, -0.05), o + b * Vector3(0.147, -0.06, -0.05), [[0.0, 0.006], [0.3, 0.006], [0.34, 0.015], [1.0, 0.021]], 5)
	Jasad.jahit(a, [o + b * Vector3(-0.07, -0.026, -0.045), o + b * Vector3(-0.02, -0.03, -0.083), o + b * Vector3(0.04, -0.028, -0.075)] as Array[Vector3], Vector3(0, 0.3, -1), 0.024, 0.014)
	return a.jadi()


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var b: Array = Jasad.irisan_dada(0.92, 1.05, 1.06, 1.25)
	a.uv_khusus = Jasad.lilit(42, 0.6, -0.1, HIJAU, Vector3.ZERO, 2.0, 2.0)
	a.warna = KULIT
	Jasad.badan(a, b, 12)
	Jasad.rusuk(a, b, 0.12, 0.34, 5, 0.012)
	a.uv_khusus = Callable()
	# Tulang belakang yang menembus kulit, tiap ruas dengan durinya.
	a.pakai(Adonan.Sel.TULANG, Color(1.0, 0.93, 0.78, 0), 6.0)
	for i: int in 9:
		var y: float = -0.05 + 0.063 * float(i)
		var p: Vector3 = Jasad.di(b, minf(y, 0.44), 180.0, -0.008)
		p.y = y
		var l: float = 0.05 + 0.055 * sin(PI * float(i) / 8.0)
		a.batang(p, p + Vector3(0, 0.018, 0.04), [[0.0, 0.026], [0.6, 0.022], [1.0, 0.014]], 5, [0.8, 1.05, 1.0])
		a.batang(p + Vector3(0, 0.012, 0.028), p + Vector3(0, 0.03 + l * 0.2, 0.03 + l), [[0.0, 0.0145], [1.0, 0.0015]], 4, [1.0, 1.25])
	Jasad.jahit(a, [Jasad.di(b, 0.4, 118.0, 0.003), Jasad.di(b, 0.28, 128.0, 0.003), Jasad.di(b, 0.14, 118.0, 0.003), Jasad.di(b, 0.02, 128.0, 0.003)], Vector3(0.7, 0, 0.7), 0.036, 0.022)
	Jasad.luka(a, Jasad.di(b, 0.24, -112.0, 0.003), Vector3(-1, 0, 0.3), Vector3(0.2, 1, 0), 0.13, 0.05, 0.05)
	# Sabuk tali kekang, dan kerah murid putih yang sudah kotor.
	a.pakai(18, Color(0.86, 0.66, 0.54, 0), 6.0)
	for r: Array in [[0.09, 0.016], [0.36, 0.014]]:
		var baris: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		for k: int in 12:
			baris[0].append(Jasad.di(b, float(r[0]) + 0.02, 30.0 * float(k), float(r[1])))
			baris[1].append(Jasad.di(b, float(r[0]) - 0.02, 30.0 * float(k), float(r[1])))
		Jasad.kain(a, baris, [1.1, 0.8], true, 0.014, Vector3.ZERO, false)
	a.pakai(Adonan.Sel.POLOS, Jasad.KUNINGAN)
	for s: float in [-1.0, 1.0]:
		var p: Vector3 = Jasad.di(b, 0.36, 60.0 * s, 0.03)
		a.balok(p, Vector3(0.04, 0.05, 0.04))
	a.pakai(54, Color(1.2, 1.12, 0.98, 0), 5.0)
	var kerah: Array[PackedVector3Array] = []
	for r: Array in [[0.5, 0.075, 0.0], [0.52, 0.15, 0.03], [0.55, 0.19, 0.036]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 20:
			var s: float = TAU * float(k) / 20.0
			q.append(Vector3(sin(s) * float(r[1]), float(r[0]) + (float(r[2]) if k % 2 else -float(r[2])), -0.02 - cos(s) * float(r[1])))
		kerah.append(q)
	for j: int in 2:
		for k: int in 20:
			var l: int = (k + 1) % 20
			for sisi: float in [1.0, -1.0]:
				a.segiempat(kerah[j][k], kerah[j][l], kerah[j + 1][l], kerah[j + 1][k], Vector3(0, sisi, 0), a._redup(0.7 if sisi < 0.0 else 0.95), a._redup(0.7 if sisi < 0.0 else 0.95), a._redup(0.8 if sisi < 0.0 else 1.15), a._redup(0.8 if sisi < 0.0 else 1.15))
	return a.jadi()


## Sisa jubah murid yang tersangkut di duri punggungnya.
static func _sobekan() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(clampf(0.5 + p.x * 1.8, 0.02, 0.98), clampf(0.2 - p.y * 1.4, 0.02, 0.98), 29.0)
	a.warna = Color(0.8, 0.74, 0.88, 0)
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.16, 0.12, 0.0], [0.04, 0.2, 0.03], [-0.14, 0.24, 0.06], [-0.32, 0.24, 0.07], [-0.46, 0.2, 0.06]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 9:
			var x: float = (float(k) / 8.0 - 0.5) * 2.0
			q.append(Vector3(x * float(r[1]), float(r[0]) + (0.2 * float((k * 4) % 5) / 4.0 if float(r[0]) < -0.4 else 0.0), float(r[2]) - x * x * 0.12 + (0.014 if k % 2 else -0.014)))
		baris.append(q)
	Jasad.kain(a, baris, [0.8, 1.05, 1.0, 0.95, 0.75], false, 0.012, Vector3(0, 0, -0.5))
	return a.jadi()


static func _rantai() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Sisa rantai kekangnya: mata rantai lonjong yang saling mengait, ujungnya terbuka.
	a.pakai(Adonan.Sel.POLOS, Color(0.42, 0.42, 0.48, 0))
	for i: int in 6:
		var o: Vector3 = Vector3(0, -0.02 - 0.042 * float(i), 0)
		var x: Vector3 = Vector3.RIGHT if i % 2 else Vector3.BACK
		for j: int in 6 if i < 5 else 4:
			var p: float = TAU * float(j) / 6.0
			var q: float = TAU * float(j + 1) / 6.0
			a.batang(o + x * sin(p) * 0.018 + Vector3.UP * cos(p) * 0.03, o + x * sin(q) * 0.018 + Vector3.UP * cos(q) * 0.03, [[0.0, 0.0062], [1.0, 0.0062]], 4, [1.15, 0.8])
	return a.jadi()


static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(42, 0.12, -0.16, UNGU, Vector3.ZERO, 2.0)
	a.warna = Color(1.1, 1.0, 1.0, 0)
	Jasad.badan(a, [[0.12, 0.108, 0.078, 0.084, 0.8], [0.05, 0.12, 0.084, 0.098, 1.0], [-0.03, 0.142, 0.096, 0.12, 1.0], [-0.1, 0.12, 0.09, 0.11, 0.7], [-0.14, 0.07, 0.06, 0.07, 0.5]], 10)
	a.uv_khusus = Callable()
	a.pakai(15, Color(0.8, 0.7, 0.66, 0), 5.0)
	Jasad.badan(a, [[0.01, 0.15, 0.106, 0.128, 0.9], [-0.04, 0.158, 0.112, 0.136, 1.0], [-0.1, 0.142, 0.108, 0.13, 0.95], [-0.15, 0.1, 0.09, 0.1, 0.5]], 10, false)
	a.pakai(Adonan.Sel.TULANG, Color(1.0, 0.93, 0.78, 0), 6.0)
	for i: int in 3:
		var p: Vector3 = Vector3(0, 0.08 - 0.06 * float(i), 0.09 + 0.012 * float(i))
		a.batang(p, p + Vector3(0, -0.004, 0.075 - 0.014 * float(i)), [[0.0, 0.022], [0.4, 0.013], [1.0, 0.002]], 4)
	return a.jadi()


static func _lengan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(42, 0.06, -0.4, HIJAU if s > 0.0 else JAHIT_HIJAU, Vector3.ZERO, 1.0, 2.0)
	a.warna = KULIT
	Jasad.lengan(a, s, 1.12, 0.35)
	return a.jadi()


## Hasta kanan milik orang lain: kulitnya biru, dan sambungannya terlihat.
static func _hasta(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(41 if s > 0.0 else 42, 0.05, -0.42, HIJAU if s > 0.0 else UNGU, Vector3.ZERO, 1.0, 2.0)
	a.warna = Color(1.05, 1.0, 1.0, 0)
	Jasad.hasta(a, s, 1.14, 0.4)
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Jasad.BENANG)
	for k: int in 9:
		var u: float = TAU * float(k) / 9.0
		var d: Vector3 = Vector3(sin(u), 0, -cos(u))
		a.batang(d * 0.056 + Vector3(0, -0.014, 0), d.rotated(Vector3.UP, 0.12) * 0.06 + Vector3(0, -0.056, 0), [[0.0, 0.004], [0.5, 0.0055], [1.0, 0.004]], 3)
	# Duri siku.
	a.pakai(Adonan.Sel.TULANG, Color(1.0, 0.93, 0.78, 0), 6.0)
	a.batang(Vector3(0, 0.0, 0.04), Vector3(0, 0.06, 0.13), [[0.0, 0.02], [1.0, 0.002]], 5)
	return a.jadi()


## Telapak rata di lantai, jari menunjuk ke depan dengan kuku panjang.
static func _tangan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(33, Color(0.86, 0.8, 0.78, 0), 5.0)
	Jasad.tangan(a, s, 1.3, 0.12, 1.6, 0.06, 1.1)
	var d: float = -s
	return _putar(a.jadi(), Basis(Vector3(0, -d, 0), Vector3(0, 0, 1), Vector3(-d, 0, 0)), Vector3(0, -0.012, 0.012))


static func _putar(m: ArrayMesh, b: Basis, di: Vector3) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.tempel(m, Transform3D(b, di))
	return a.jadi()


static func _paha(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(42, 0.05, -0.42, HIJAU if s < 0.0 else JAHIT_HIJAU, Vector3.ZERO, 1.0, 2.0)
	a.warna = KULIT
	Jasad.paha(a, s, 1.02, 0.39)
	return a.jadi()


static func _betis(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(42, 0.05, -0.42, HIJAU, Vector3.ZERO, 1.0, 2.0)
	a.warna = KULIT
	Jasad.betis(a, s, 0.96, 0.38)
	a.uv_khusus = Callable()
	if s < 0.0:
		Jasad.gelang(a, -0.2, 0.05, 0.062, 0.05, Color(0.9, 0.76, 0.62, 0), 0.1, 17, 0.012)
		Jasad.gelang(a, -0.25, 0.046, 0.056, 0.045, Color(0.96, 0.82, 0.68, 0), -0.1, 17, 0.01)
	else:
		a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
		a.batang(Vector3(0, -0.31, 0.004), Vector3(0, -0.35, 0.004), [[0.0, 0.036], [0.2, 0.047], [0.8, 0.046], [1.0, 0.036]], 8, [0.8, 1.2, 1.0, 0.7])
	return a.jadi()


static func _telapak(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(33, Color(0.86, 0.8, 0.78, 0), 5.0)
	Jasad.telapak(a, s, 1.22, 0.05)
	return a.jadi()


# --- Gerak --------------------------------------------------------------------------------------

static func _rangkak(isi: Dictionary, ka: Vector3, ki: Vector3) -> Array[Vector3]:
	isi["bilah"] = Vector3(0, -1, 0)
	var p: Array[Vector3] = Rangka.tulis(isi)
	p[Rangka.TANGAN_KA] = Jasad.raih(p, UKURAN, 1.0, ka)
	p[Rangka.TANGAN_KI] = Jasad.raih(p, UKURAN, -1.0, ki)
	return p


static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"datang":
			return _datang(u, t)
		"gigit":
			return _gigit(u, t)
		"koyak":
			return _koyak(u, t)
		"terjang":
			return _terjang(u, t)
		"mundur":
			return _mundur(u, t)
		"limbung":
			return _limbung(t)
	return _jalan(u, t)


## Berderap: kedua tangan hampir bersamaan, lalu kedua kaki, punggungnya melenting.
static func _jalan(fase: float, t: float) -> Array[Vector3]:
	var kaki: Callable = func(o: float, jauh: float, angkat: float) -> Vector2:
		var f: float = fposmod(fase + o, 1.0)
		if f < 0.5:
			return Vector2(jauh * (0.5 - f / 0.5), 0.0)
		var b: float = (f - 0.5) / 0.5
		return Vector2(jauh * lerpf(-0.5, 0.5, smoothstep(0.0, 1.0, b)), sin(b * PI) * angkat)
	var ka: Vector2 = kaki.call(0.0, 0.6, 0.2)
	var ki: Vector2 = kaki.call(0.86, 0.6, 0.2)
	var kk: Vector2 = kaki.call(0.5, 0.56, 0.18)
	var kl: Vector2 = kaki.call(0.4, 0.56, 0.18)
	var s: float = sin(fase * TAU)
	var c: float = cos(fase * TAU)
	return _rangkak({
		"pinggul": Vector3(0, -0.11 + 0.04 * s, -0.12), "pinggul_r": Vector3(60 + 6.0 * c, 0, s * 3.0), "badan": Vector3(35 - 7.0 * c, 0, -s * 3.0),
		"kepala": Vector3(-97 + 3.0 * s, sin(t * 1.7) * 8.0, sin(t * 2.3) * 6.0), "lain": Vector3(0, 0.22 + 0.12 * absf(sin(t * 3.0)), 0),
		"kaki_ka": Vector3(0.2, 0.17 + kk.y, -0.3 + kk.x), "kaki_ki": Vector3(-0.2, 0.17 + kl.y, -0.3 + kl.x), "telapak": Vector3(36.0 + clampf(-kk.x * 60.0, -8, 24), 36.0 + clampf(-kl.x * 60.0, -8, 24), 0)},
		Vector3(0.25, 0.06 + ka.y, 0.46 + ka.x), Vector3(-0.25, 0.06 + ki.y, 0.46 + ki.x))


static func _datang(u: float, t: float) -> Array[Vector3]:
	var makan: Array[Vector3] = _rangkak({
		"pinggul": Vector3(0, -0.3, -0.16), "pinggul_r": Vector3(46, 0, 0), "badan": Vector3(56, 0, 0), "kepala": Vector3(-24 + sin(t * 14.0) * 8.0, 0, sin(t * 9.0) * 10.0), "lain": Vector3(0, 0.3, 0),
		"kaki_ka": Vector3(0.24, 0.09, -0.34), "kaki_ki": Vector3(-0.24, 0.09, -0.28), "telapak": Vector3(30, 26, 0)}, Vector3(0.26, 0.06, 0.4), Vector3(-0.24, 0.06, 0.44))
	var toleh: Array[Vector3] = _rangkak({
		"pinggul": Vector3(0, -0.22, -0.14), "pinggul_r": Vector3(44, 0, 0), "badan": Vector3(34, 0, 0), "kepala": Vector3(-88, 0, 26), "lain": Vector3(0, 0.5, 0),
		"kaki_ka": Vector3(0.22, 0.09, -0.32), "kaki_ki": Vector3(-0.22, 0.09, -0.26), "telapak": Vector3(28, 24, 0)}, Vector3(0.26, 0.06, 0.46), Vector3(-0.26, 0.06, 0.5))
	return Gerak.deret([[0.0, makan], [0.4, makan], [0.56, toleh], [0.76, toleh], [1.0, _jalan(0.0, t)]], u)


static func _gigit(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = _rangkak({
		"pinggul": Vector3(0, -0.14, -0.3), "pinggul_r": Vector3(62, 0, 0), "badan": Vector3(40, 0, 0), "kepala": Vector3(-104, 0, -12), "lain": Vector3(0, 0.95, 0),
		"kaki_ka": Vector3(0.24, 0.17, -0.44), "kaki_ki": Vector3(-0.24, 0.17, -0.38), "telapak": Vector3(40, 36, 0)}, Vector3(0.36, 0.06, 0.3), Vector3(-0.36, 0.06, 0.34))
	var gigit: Array[Vector3] = _rangkak({
		"pinggul": Vector3(0, -0.12, 0.16), "pinggul_r": Vector3(52, 0, 0), "badan": Vector3(24, 0, 0), "kepala": Vector3(-68, 0, 16), "lain": Vector3(0, 0.0, 0),
		"kaki_ka": Vector3(0.2, 0.14, -0.42), "kaki_ki": Vector3(-0.2, 0.1, -0.3), "telapak": Vector3(52, 34, 0)}, Vector3(0.24, 0.06, 0.66), Vector3(-0.24, 0.06, 0.7))
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.75, siap], [1.0, siap], [1.4, gigit], [2.0, gigit], [3.0, _jalan(0.0, t)]], u)


## Berdiri di kaki belakang, lalu menyapu dengan kedua cakar.
static func _koyak(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = _rangkak({
		"pinggul": Vector3(0, -0.06, -0.06), "pinggul_r": Vector3(6, 0, 0), "badan": Vector3(-14, -16, 0), "kepala": Vector3(-6, 12, 0), "lain": Vector3(0, 0.8, 1),
		"kaki_ka": Vector3(0.24, 0.12, -0.22), "kaki_ki": Vector3(-0.24, 0.09, 0.14), "telapak": Vector3(26, 4, 1)}, Vector3(0.66, 1.72, 0.12), Vector3(-0.62, 1.5, 0.3))
	var sapu: Array[Vector3] = _rangkak({
		"pinggul": Vector3(0, -0.2, 0.12), "pinggul_r": Vector3(36, 8, 0), "badan": Vector3(30, 18, 0), "kepala": Vector3(-64, -16, 0), "lain": Vector3(0, 0.5, 1),
		"kaki_ka": Vector3(0.22, 0.13, -0.32), "kaki_ki": Vector3(-0.22, 0.09, 0.16), "telapak": Vector3(44, 6, 1)}, Vector3(-0.16, 0.6, 1.0), Vector3(-0.44, 0.5, 0.86))
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.75, siap], [1.0, siap], [1.45, sapu], [2.0, sapu], [3.0, _jalan(0.0, t)]], u)


static func _terjang(u: float, t: float) -> Array[Vector3]:
	var rendah: Array[Vector3] = _rangkak({
		"pinggul": Vector3(0, -0.3, -0.32), "pinggul_r": Vector3(54, 0, 0), "badan": Vector3(34, 0, 0), "kepala": Vector3(-96, 0, sin(t * 30.0) * 3.0), "lain": Vector3(0, 0.6, 0),
		"kaki_ka": Vector3(0.24, 0.1, -0.42), "kaki_ki": Vector3(-0.24, 0.1, -0.38), "telapak": Vector3(34, 34, 0)}, Vector3(0.34, 0.06, 0.26), Vector3(-0.34, 0.06, 0.28))
	var lompat: Array[Vector3] = _rangkak({
		"pinggul": Vector3(0, 0.16, 0.12), "pinggul_r": Vector3(72, 0, 0), "badan": Vector3(12, 0, 0), "kepala": Vector3(-78, 0, 0), "lain": Vector3(0, 0.9, 1),
		"kaki_ka": Vector3(0.18, 0.5, -0.62), "kaki_ki": Vector3(-0.18, 0.62, -0.56), "telapak": Vector3(76, 76, 1)}, Vector3(0.3, 1.02, 1.24), Vector3(-0.3, 0.92, 1.28))
	var mendarat: Array[Vector3] = _rangkak({
		"pinggul": Vector3(0, -0.2, 0.06), "pinggul_r": Vector3(56, 0, 0), "badan": Vector3(38, 0, 0), "kepala": Vector3(-90, 0, 8), "lain": Vector3(0, 0.2, 0),
		"kaki_ka": Vector3(0.22, 0.1, -0.2), "kaki_ki": Vector3(-0.22, 0.1, -0.14), "telapak": Vector3(30, 26, 0)}, Vector3(0.3, 0.06, 0.62), Vector3(-0.3, 0.06, 0.66))
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.6, rendah], [1.0, rendah], [1.2, lompat], [1.8, lompat], [2.2, mendarat], [3.0, _jalan(0.0, t)]], u)


static func _mundur(u: float, t: float) -> Array[Vector3]:
	var loncat: Array[Vector3] = _rangkak({
		"pinggul": Vector3(0, 0.02, -0.2), "pinggul_r": Vector3(30, 0, 0), "badan": Vector3(20, 0, 0), "kepala": Vector3(-56, 0, 0), "lain": Vector3(0, 0.5, 0.6),
		"kaki_ka": Vector3(0.2, 0.4, 0.06), "kaki_ki": Vector3(-0.2, 0.34, 0.0), "telapak": Vector3(30, 30, 0.6)}, Vector3(0.34, 0.6, 0.6), Vector3(-0.34, 0.54, 0.64))
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.3, loncat], [0.75, loncat], [1.0, _jalan(0.0, t)]], u)


static func _limbung(t: float) -> Array[Vector3]:
	var n: float = sin(t * 6.0)
	return _rangkak({
		"pinggul": Vector3(0.06, -0.34, -0.14), "pinggul_r": Vector3(38, 16, 18), "badan": Vector3(36, 8, 14 + n * 5.0), "kepala": Vector3(-52, 0, 38 + n * 14.0), "lain": Vector3(0, 0.75, 0),
		"kaki_ka": Vector3(0.36, 0.09, -0.12), "kaki_ki": Vector3(-0.2, 0.09, -0.36), "telapak": Vector3(10, 34, 0)}, Vector3(0.5, 0.36 + n * 0.05, 0.46), Vector3(-0.34, 0.06, 0.36))
