extends RefCounted
## Penarik Mayat: pencuri jasad untuk meja bedah. Mantel panjang, topi lebar, celemek jagal,
## dan satu jasad terbungkus yang selalu ia gendong di punggung.
## Acuan: Resurrectionists karya Hablot Knight Browne, 1887.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")
const Jasad := preload("res://versi/3d-kota-bedah/scripts/view/jasad.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 1.03, "paha_x": 0.115, "paha_y": -0.03, "paha": 0.47, "betis": 0.47, "mata_kaki": 0.075,
	"pinggang": 0.1, "bahu_x": 0.235, "bahu_y": 0.385, "leher": Vector3(0.0, 0.55, -0.1), "lengan": 0.34, "hasta": 0.33, "genggam": 0.09, "lempar_kiri": true,
}
const TINGGI: float = 1.98
const NYALA: float = 1.0
const PANJANG_SENJATA: float = 0.8
const PAPAN: Array = [["jalan", 0.3, 180.0], ["jalan", 0.55, 100.0], ["kait", 1.0, 205.0], ["kait", 1.3, 150.0], ["sabit", 1.0, 200.0], ["sabit", 1.4, 215.0], ["sepak", 1.0, 120.0], ["sepak", 1.4, 120.0], ["limbung", 0.0, 160.0]]

const S_MANTEL: int = 29
const MANTEL: Color = Color(1.5, 1.42, 1.5, 0)
const S_KULIT: int = 33
const KULIT: Color = Color(0.86, 0.84, 0.72, 0)
const CELANA: Color = Color(0.62, 0.52, 0.46, 0)


static func buat() -> Dictionary:
	return {
		"panggul": _panggul(), "dada": _dada(), "kepala": Rangka.besarkan(_kepala(), Vector3.ONE * 1.26), "rahang": Rangka.besarkan(Jasad.rahang(_muka()).jadi(), Vector3.ONE * 1.26),
		"lengan_ka": _lengan(1.0), "lengan_ki": _lengan(-1.0), "hasta_ka": _hasta(1.0), "hasta_ki": _hasta(-1.0), "tangan_ka": _tangan(1.0), "tangan_ki": _tangan(-1.0),
		"paha_ka": _paha(1.0), "paha_ki": _paha(-1.0), "betis_ka": _betis(1.0), "betis_ki": _betis(-1.0), "telapak_ka": _telapak(), "telapak_ki": _telapak(),
		"pedang": _sabit(), "mantel": _mantel(), "celemek": _celemek(), "kaki_jasad": _kaki_jasad(), "lengan_jasad": _lengan_jasad(),
	}


static func gantung() -> Dictionary:
	return {
		"mantel": {"pada": "panggul", "di": Vector3(0, 0.02, 0.0), "ikut": 0.35, "ayun": 0.55},
		"celemek": {"pada": "panggul", "di": Vector3(0, 0.02, -0.15), "ikut": 0.2, "ayun": 0.5, "dorong": 0.8},
		"kaki_jasad": {"pada": "dada", "di": Vector3(-0.13, 0.0, 0.25), "ikut": 0.45, "ayun": 0.9},
		"lengan_jasad": {"pada": "dada", "di": Vector3(0.2, 0.47, 0.22), "ikut": 0.2, "ayun": 1.3},
	}


static func _muka() -> Dictionary:
	return {
		"sel": S_KULIT, "warna": Color(0.98, 0.92, 0.76, 0), "skala": 5.0, "mata": Color(1.0, 0.76, 0.2, 1.0), "mata_r": 0.0135, "manik": 0.3, "soket": Color(0.1, 0.05, 0.05, 0), "dalam": 0.032,
		"gigi": 7, "panjang_gigi": 0.024, "hidung": 1.5, "ompong": [1, 5, 102], "warna_gigi": Color(0.86, 0.7, 0.36, 0),
		# Pipi kempot dan dagu maju.
		"ubah": func(p: Vector3) -> Vector3:
			var kempot: float = 0.8 if p.y < -0.02 and p.y > -0.06 and absf(p.x) > 0.03 else 1.0
			return Vector3(p.x * 0.94 * kempot, p.y * 1.12, p.z - (0.022 if p.y < -0.07 and p.z < -0.05 else 0.0))}


static func _kepala() -> ArrayMesh:
	var a: Adonan = Jasad.kepala(_muka())
	# Topi lebar yang lusuh: pinggirnya melengkung tidak rata, puncaknya penyok ke samping.
	a.pakai(S_MANTEL, Color(1.15, 0.95, 0.82, 0), 4.0)
	var luar: PackedVector3Array = PackedVector3Array()
	var bawah: PackedVector3Array = PackedVector3Array()
	var dalam: PackedVector3Array = PackedVector3Array()
	for k: int in 14:
		var s: float = TAU * float(k) / 14.0
		# Pinggir depannya terangkat supaya mukanya terlihat, sampingnya yang jatuh.
		var turun: float = -0.034 * cos(s * 2.0) + 0.01 * sin(s * 5.0) - (0.03 if cos(s) > 0.6 else 0.0)
		var r: float = 0.215 + 0.02 * sin(s * 3.0 + 1.0)
		luar.append(Vector3(sin(s) * r, 0.112 - turun, 0.006 - cos(s) * r * (0.86 if cos(s) > 0.6 else 1.04)))
		bawah.append(luar[k] - Vector3(0, 0.014, 0))
		dalam.append(Vector3(sin(s) * 0.086, 0.128, 0.006 - cos(s) * 0.103))
	for k: int in 14:
		var l: int = (k + 1) % 14
		a.segiempat(luar[k], luar[l], dalam[l], dalam[k], Vector3.UP, a._redup(1.15), a._redup(1.15), a._redup(0.7), a._redup(0.7))
		a.segiempat(bawah[k], bawah[l], dalam[l], dalam[k], Vector3.DOWN, a._redup(0.4), a._redup(0.4), a._redup(0.25), a._redup(0.25))
		a.segiempat(luar[k], luar[l], bawah[l], bawah[k], luar[k] - Vector3(0, 0.1, 0), a._redup(0.8), a._redup(0.8), a._redup(0.6), a._redup(0.6))
	Jasad.badan(a, [[0.12, 0.09, 0.108, 0.108, 0.8], [0.178, 0.086, 0.1, 0.104, 1.0, 0.004], [0.225, 0.078, 0.084, 0.098, 1.1, 0.016, 0.012], [0.25, 0.05, 0.05, 0.07, 1.0, 0.03, 0.03]], 9)
	Jasad.gelang(a, 0.132, 0.096, 0.114, 0.03, Color(0.36, 0.08, 0.08, 0), 0.04, 0, 0.006)
	# Kait kecil dan tulang jari terselip di pita topinya.
	a.pakai(Adonan.Sel.TULANG, Color(1, 0.92, 0.76, 0), 5.0)
	a.tulang(Vector3(0.088, 0.11, -0.05), Vector3(0.12, 0.23, -0.03), 0.009)
	a.tulang(Vector3(0.094, 0.11, -0.022), Vector3(0.14, 0.205, 0.0), 0.008)
	# Rambut kelabu panjang di belakang telinga.
	a.pakai(37, Color(0.5, 0.62, 0.6, 0), 7.0)
	for k: int in 8:
		var s: float = deg_to_rad(lerpf(72.0, 288.0, float(k) / 7.0))
		var d: Vector3 = Vector3(sin(s), 0, -cos(s))
		a.sambung([Adonan.cincin(Vector3(d.x * 0.082, 0.1, d.z * 0.1), Vector3.UP, 0.024, 0.01, 4, d), Adonan.cincin(Vector3(d.x * 0.09, 0.0, d.z * 0.105), Vector3.UP, 0.022, 0.01, 4, d), Adonan.cincin(Vector3(d.x * 0.098, -0.1 - 0.03 * float((k * 3) % 4), d.z * 0.112), Vector3.UP, 0.005, 0.004, 4, d)], [0.7, 1.0, 1.2])
	return a.jadi()


static func _irisan() -> Array:
	return Jasad.irisan_dada(1.14, 1.12, 1.0, 1.0)


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var b: Array = _irisan()
	a.warna = MANTEL
	a.uv_khusus = Jasad.lilit(S_MANTEL, 0.5, -0.1, Rect2(0, 0, 1, 1), Vector3.ZERO, 2.0)
	Jasad.badan(a, b.slice(0, 8), 12)
	a.uv_khusus = Callable()
	# Leher keriput lalu selendang merah yang dililit longgar.
	a.pakai(S_KULIT, KULIT, 6.0)
	Jasad.badan(a, [[0.42, 0.06, 0.05, 0.07, 0.7, 0.0, -0.02], [0.5, 0.05, 0.05, 0.056, 0.9, 0.0, -0.055], [0.57, 0.046, 0.05, 0.05, 0.7, 0.0, -0.09]], 8)
	a.pakai(12, Color(0.9, 0.7, 0.7, 0), 6.0)
	for r: Array in [[0.446, 0.115, 0.108, 0.03, -0.02], [0.478, 0.1, 0.098, -0.04, -0.034], [0.505, 0.084, 0.086, 0.05, -0.05]]:
		var c: Array[PackedVector3Array] = []
		for y: float in [-0.022, 0.0, 0.022]:
			var q: PackedVector3Array = Jasad.iris(float(r[0]) + y, float(r[1]) * (1.0 if y == 0.0 else 0.88), float(r[2]) * (1.0 if y == 0.0 else 0.88), float(r[2]) * (1.0 if y == 0.0 else 0.88), 0.0, float(r[4]), 9)
			for k: int in q.size():
				q[k].y += q[k].x * float(r[3]) * 4.0
			c.append(q)
		a.sambung(c, [0.6, 1.1, 0.8], false)
	a.batang(Vector3(-0.07, 0.45, -0.1), Vector3(-0.09, 0.2, -0.16), [[0.0, 0.02, 0.012], [0.4, 0.034, 0.01], [1.0, 0.026, 0.004]], 5, [0.9, 1.05, 0.8])
	# Kerah mantel yang tegak di belakang kepala, sobek di ujungnya.
	a.pakai(S_MANTEL, MANTEL, 4.0)
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.425, 0.13, 0.12], [0.5, 0.165, 0.15], [0.575, 0.18, 0.168]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 9:
			var s: float = deg_to_rad(lerpf(52.0, 308.0, float(k) / 8.0))
			q.append(Vector3(sin(s) * float(r[1]), float(r[0]) - (0.05 if k in [0, 8] else 0.018 * float(k % 2)), -cos(s) * float(r[2]) - 0.01))
		baris.append(q)
	Jasad.kain(a, baris, [0.8, 1.0, 1.25], false, 0.014)
	# Celemek jagal di dada, penuh noda.
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(clampf(0.36 + p.x * 1.9, 0.01, 0.73), clampf((0.4 - p.y) * 1.0, 0.01, 0.6), 19.0)
	a.warna = Color(1.0, 0.92, 0.84, 0)
	baris = []
	for r: Array in [[0.37, 28.0], [0.28, 40.0], [0.16, 50.0], [0.04, 60.0], [-0.09, 66.0]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 7:
			q.append(Jasad.di(b, float(r[0]), lerpf(-float(r[1]), float(r[1]), float(k) / 6.0), 0.014))
		baris.append(q)
	Jasad.kain(a, baris, [0.9, 1.05, 1.0, 0.95, 0.8], false, 0.01)
	a.uv_khusus = Callable()
	for s: float in [-1.0, 1.0]:
		a.pakai(18, Color(0.9, 0.7, 0.56, 0), 6.0)
		a.batang(Jasad.di(b, 0.36, 27.0 * s, 0.016), Vector3(0.09 * s, 0.452, -0.02), [[0.0, 0.016], [1.0, 0.014]], 4)
	Jasad.gelang(a, 0.0, 0.142, 0.106, 0.05, Color(0.62, 0.42, 0.3, 0), 0.03, 18)
	a.pakai(Adonan.Sel.POLOS, Jasad.KUNINGAN)
	a.balok(Vector3(0.0, 0.0, -0.118), Vector3(0.06, 0.06, 0.014))
	# Tali tebal menyilang dada, menahan jasad di punggung.
	a.pakai(Adonan.Sel.POLOS, Jasad.TALI)
	for silang: Array in [[[0.42, 34.0], [0.3, 24.0], [0.16, -14.0], [0.05, -52.0], [0.0, -92.0]], [[0.4, 40.0], [0.27, 30.0], [0.12, -8.0], [0.01, -46.0], [-0.04, -92.0]]]:
		var lalu: Vector3 = Jasad.di(b, float(silang[0][0]), float(silang[0][1]), 0.03)
		for i: int in range(1, 5):
			var kini: Vector3 = Jasad.di(b, float(silang[i][0]), float(silang[i][1]), 0.03)
			a.batang(lalu, kini, [[0.0, 0.0125], [0.25, 0.015], [0.5, 0.012], [0.75, 0.015], [1.0, 0.0125]], 5, [0.8, 1.15, 0.8, 1.15, 0.8])
			lalu = kini
	_jasad(a)
	return a.jadi()


## Jasad terbungkus linen, tergantung miring di punggung. Mukanya tercetak di kainnya.
static func _jasad(a: Adonan) -> void:
	a.pakai(17, Color(0.98, 0.94, 0.84, 0), 4.0)
	var titik: Array = [[Vector3(0.23, 0.66, 0.2), 0.05], [Vector3(0.21, 0.62, 0.2), 0.082], [Vector3(0.18, 0.53, 0.21), 0.09], [Vector3(0.16, 0.47, 0.215), 0.062], [Vector3(0.12, 0.4, 0.23), 0.13], [Vector3(0.05, 0.25, 0.25), 0.145], [Vector3(-0.04, 0.1, 0.25), 0.12], [Vector3(-0.11, -0.01, 0.25), 0.128], [Vector3(-0.15, -0.09, 0.25), 0.1]]
	var c: Array[PackedVector3Array] = []
	for i: int in titik.size():
		var d: Vector3 = (titik[mini(i + 1, titik.size() - 1)][0] as Vector3) - (titik[maxi(i - 1, 0)][0] as Vector3)
		c.append(Adonan.cincin(titik[i][0], d, float(titik[i][1]), float(titik[i][1]) * 0.86, 9, Vector3.BACK))
	a.sambung(c, [0.8, 1.05, 1.0, 0.7, 1.05, 1.0, 0.9, 1.05, 0.8])
	# Lekuk mata dan mulut di kain mukanya, serta noda yang merembes.
	var muka: Vector3 = Vector3(0.205, 0.585, 0.283)
	a.pakai(Adonan.Sel.POLOS, Color(0.24, 0.14, 0.12, 0))
	for m: Array in [[Vector3(-0.026, 0.026, -0.004), 0.013, 0.015], [Vector3(0.026, 0.03, -0.004), 0.013, 0.015], [Vector3(-0.006, -0.03, 0.001), 0.013, 0.02]]:
		a._tutup(Adonan.cincin(muka + (m[0] as Vector3), Vector3.BACK, float(m[1]), float(m[2]), 6, Vector3.UP), Vector3.BACK, a.warna)
	a.pakai(Adonan.Sel.POLOS, Color(0.4, 0.07, 0.07, 0))
	a._tutup(Adonan.cincin(Vector3(0.06, 0.29, 0.378), Vector3.BACK, 0.04, 0.06, 7, Vector3.UP), Vector3(0.1, 0, 1), a.warna)
	# Tali pengikat jasad.
	a.pakai(Adonan.Sel.POLOS, Jasad.TALI)
	for i: int in [3, 5, 6, 8]:
		var o: Vector3 = titik[i][0]
		var d: Vector3 = ((titik[mini(i + 1, 8)][0] as Vector3) - (titik[i - 1][0] as Vector3)).normalized()
		a.batang(o - d * 0.014, o + d * 0.014, [[0.0, float(titik[i][1]) + 0.004], [0.5, float(titik[i][1]) + 0.014], [1.0, float(titik[i][1]) + 0.004]], 9, [0.7, 1.15, 0.7])


## Kedua kaki jasad yang keluar dari bungkusnya.
static func _kaki_jasad() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	for s: float in [-1.0, 1.0]:
		var o: Vector3 = Vector3(0.045 * s - 0.02, -0.04, 0.0)
		a.pakai(17, Color(0.92, 0.88, 0.8, 0), 5.0)
		a.batang(o, o + Vector3(-0.03, -0.2, 0.01), [[0.0, 0.062], [1.0, 0.046]], 7, [0.8, 1.0])
		a.pakai(41, Color(0.92, 0.95, 1.0, 0), 5.0)
		var lutut: Vector3 = o + Vector3(-0.03, -0.18, 0.01)
		var kaki: Vector3 = lutut + Vector3(-0.02 + 0.01 * s, -0.26, 0.02)
		a.batang(lutut, kaki, [[0.0, 0.042], [0.3, 0.046], [0.85, 0.026], [1.0, 0.028]], 7, [0.8, 1.0, 0.95, 0.9])
		a.sambung([Adonan.cincin(kaki + Vector3(0, 0.005, -0.03), Vector3.DOWN, 0.026, 0.032, 6), Adonan.cincin(kaki + Vector3(0, -0.06, 0.0), Vector3.DOWN, 0.034, 0.024, 6), Adonan.cincin(kaki + Vector3(0, -0.13, 0.012), Vector3.DOWN, 0.038, 0.014, 6)], [0.9, 1.0, 1.0])
		for i: int in 4:
			var x: float = (float(i) - 1.5) * 0.019
			a.batang(kaki + Vector3(x, -0.12, 0.012), kaki + Vector3(x, -0.165 + 0.006 * float(i), 0.016), [[0.0, 0.01], [1.0, 0.008]], 4)
	# Label meja bedah diikat di jempolnya.
	a.pakai(Adonan.Sel.POLOS, Jasad.TALI)
	a.batang(Vector3(-0.09, -0.62, 0.02), Vector3(-0.08, -0.67, 0.05), [[0.0, 0.004], [1.0, 0.004]], 3)
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3: return Vector3(clampf(0.845 + (p.x + 0.08) * (3.0 if n.z > 0.0 else -3.0), 0.7, 0.99), clampf(0.76 + (-0.67 - p.y) * 2.4, 0.76, 0.99), 45.0)
	a.warna = Color(1.1, 1.05, 0.95, 0)
	a.balok(Vector3(-0.08, -0.715, 0.055), Vector3(0.09, 0.09, 0.006))
	return a.jadi()


## Satu lengan jasad terlepas dari bungkusnya dan berayun di samping pemanggulnya.
static func _lengan_jasad() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(41, 0.05, -0.6, Rect2(0, 0, 0.98, 0.49), Vector3.ZERO, 1.0, 2.0)
	a.warna = Color(0.95, 0.98, 1.05, 0)
	Jasad.lengan(a, 1.0, 0.72, 0.25)
	var h: Adonan = Adonan.new()
	h.uv_khusus = Jasad.lilit(41, 0.05, -0.3, Rect2(0, 0, 0.98, 0.49), Vector3.ZERO, 1.0, 2.0)
	h.warna = a.warna
	Jasad.hasta(h, 1.0, 0.72, 0.23)
	h.uv_khusus = Callable()
	h.pakai(41, a.warna, 6.0)
	var g: Adonan = Adonan.new()
	g.pakai(41, a.warna, 6.0)
	Jasad.tangan(g, 1.0, 0.86, 0.2, 1.1)
	h.tempel(g.jadi(), Transform3D(Basis.IDENTITY, Vector3(0, -0.23, 0)))
	a.tempel(h.jadi(), Transform3D(Basis(Vector3.RIGHT, 0.24), Vector3(0, -0.25, 0)))
	return a.jadi()


static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = MANTEL
	a.uv_khusus = Jasad.lilit(S_MANTEL, 0.12, -0.2, Rect2(0, 0, 1, 1), Vector3.ZERO, 2.0)
	Jasad.badan(a, [[0.12, 0.136, 0.1, 0.1, 0.9], [0.05, 0.148, 0.106, 0.114, 1.0], [-0.05, 0.17, 0.118, 0.132, 0.9], [-0.14, 0.15, 0.1, 0.116, 0.5]], 10)
	a.uv_khusus = Callable()
	# Sabuk alat: tiga kait cadangan dan gulungan tali di pinggang kiri.
	Jasad.gelang(a, 0.02, 0.166, 0.13, 0.044, Color(0.5, 0.34, 0.25, 0), -0.05, 18)
	for i: int in 3:
		var o: Vector3 = Vector3(0.12 + 0.035 * float(i), 0.0, -0.105 + 0.055 * float(i))
		_kait_kecil(a, o, 0.85)
	a.pakai(Adonan.Sel.POLOS, Jasad.TALI)
	for j: int in 3:
		for k: int in 9:
			var s: float = TAU * float(k) / 9.0
			var u: float = TAU * float(k + 1) / 9.0
			var o: Vector3 = Vector3(-0.185 - 0.012 * float(j % 2), -0.1, -0.03 + 0.024 * float(j))
			a.batang(o + Vector3(0, cos(s) * 0.085, sin(s) * 0.06), o + Vector3(0, cos(u) * 0.085, sin(u) * 0.06), [[0.0, 0.0105], [1.0, 0.0105]], 4, [0.85, 1.1])
	return a.jadi()


static func _kait_kecil(a: Adonan, o: Vector3, uk: float) -> void:
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	var lalu: Vector3 = o
	for v: Vector2 in [Vector2(0, -0.09), Vector2(0.004, -0.13), Vector2(0.03, -0.155), Vector2(0.056, -0.135), Vector2(0.062, -0.1)]:
		var kini: Vector3 = o + Vector3(v.x * 0.7, v.y, -v.x * 0.7) * uk
		a.batang(lalu, kini, [[0.0, 0.0075 * uk], [1.0, (0.002 if v.y == -0.1 else 0.0075) * uk]], 4, [1.0, 1.4])
		lalu = kini


static func _mantel() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = MANTEL
	a.uv_khusus = Jasad.lilit(S_MANTEL, 0.02, -0.82, Rect2(0, 0, 1, 1), Vector3.ZERO, 3.0)
	Jasad.rok(a, [[0.02, 0.17, 0.14, 0.7], [-0.16, 0.225, 0.2, 0.95], [-0.4, 0.27, 0.255, 1.0], [-0.64, 0.31, 0.31, 0.95], [-0.8, 0.335, 0.34, 0.7]], 44.0, 316.0, 15, 0.075, 0.12)
	return a.jadi()


static func _celemek() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = Color(1.0, 0.92, 0.84, 0)
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(clampf(0.36 + p.x * 1.7, 0.01, 0.73), clampf(0.42 - p.y * 0.95, 0.01, 0.99), 19.0)
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.02, 0.13, 0.0], [-0.16, 0.165, 0.012], [-0.36, 0.18, 0.02], [-0.55, 0.186, 0.024]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 8:
			var x: float = (float(k) / 7.0 - 0.5) * 2.0
			q.append(Vector3(x * float(r[1]), float(r[0]) + (0.06 * float((k * 5) % 4) / 3.0 if float(r[0]) < -0.5 else 0.0), x * x * 0.075 + (float(r[2]) if k % 2 else -float(r[2]))))
		baris.append(q)
	Jasad.kain(a, baris, [0.8, 1.0, 1.0, 0.8], false, 0.012, Vector3(0, 0, 0.6))
	return a.jadi()


static func _lengan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = MANTEL
	a.uv_khusus = Jasad.lilit(S_MANTEL, 0.06, -0.4)
	Jasad.lengan(a, s, 1.28, 0.34)
	# Jubah pendek menutupi bahunya.
	Jasad.badan(a, [[0.075, 0.03, 0.034, 0.036, 0.9, -0.02 * s], [0.045, 0.082, 0.084, 0.088, 1.2, -0.004 * s], [-0.05, 0.1, 0.104, 0.106, 1.1, 0.006 * s], [-0.13, 0.094, 0.1, 0.102, 0.8, 0.006 * s]], 9, false)
	return a.jadi()


static func _hasta(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = MANTEL
	a.uv_khusus = Jasad.lilit(S_MANTEL, 0.05, -0.3)
	Jasad.badan(a, [[0.045, 0.04, 0.036, 0.05, 0.7], [0.0, 0.056, 0.052, 0.064, 1.0], [-0.1, 0.06, 0.058, 0.058, 1.0], [-0.22, 0.056, 0.056, 0.056, 0.95], [-0.25, 0.068, 0.068, 0.068, 1.1], [-0.262, 0.05, 0.05, 0.05, 0.4]], 9)
	a.uv_khusus = Callable()
	# Lilitan kain kotor sampai ke pergelangan.
	a.pakai(17, Color(0.82, 0.72, 0.58, 0), 6.0)
	Jasad.badan(a, [[-0.25, 0.044, 0.046, 0.046, 0.6], [-0.3, 0.037, 0.04, 0.04, 1.0], [-0.35, 0.031, 0.036, 0.036, 0.9]], 8)
	return a.jadi()


static func _tangan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(S_KULIT, Color(0.84, 0.78, 0.64, 0), 6.0)
	Jasad.kepal(a, s, 1.2)
	if s < 0.0:
		# Rantai digulung di kepalan kiri, ujungnya kait yang siap dilempar.
		a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
		for j: int in 2:
			for k: int in 11:
				var u: float = TAU * float(k) / 11.0
				var o: Vector3 = Vector3(0.0, -0.21 - 0.02 * float(j), -0.03 + 0.05 * float(j)) + Vector3(cos(u) * 0.062, sin(u) * 0.115, 0)
				var v: float = TAU * float(k + 1) / 11.0
				a.batang(o, o + Vector3((cos(v) - cos(u)) * 0.062, (sin(v) - sin(u)) * 0.115, 0), [[0.0, 0.007], [0.25, 0.0155], [0.75, 0.0155], [1.0, 0.007]], 5, [0.6, 1.1, 1.1, 0.6])
		_kait_kecil(a, Vector3(0.0, -0.32, -0.02), 1.7)
	return a.jadi()


static func _paha(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = CELANA
	a.uv_khusus = Jasad.lilit(15, 0.05, -0.5, Rect2(0, 0, 1, 0.7))
	Jasad.paha(a, s, 1.05, 0.47)
	return a.jadi()


static func _betis(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = CELANA
	a.uv_khusus = Jasad.lilit(15, 0.05, -0.2, Rect2(0, 0, 1, 0.4))
	Jasad.badan(a, [[0.05, 0.045, 0.052, 0.045, 0.7], [0.0, 0.062, 0.07, 0.062, 1.0], [-0.1, 0.062, 0.062, 0.072, 0.95], [-0.17, 0.066, 0.064, 0.074, 0.7]], 8)
	# Bot tinggi yang mulutnya melebar.
	a.uv_khusus = Jasad.lilit(18, -0.1, -0.5)
	a.warna = Color(0.72, 0.6, 0.52, 0)
	Jasad.badan(a, [[-0.125, 0.06, 0.06, 0.066, 0.3], [-0.12, 0.078, 0.076, 0.084, 1.2], [-0.17, 0.066, 0.062, 0.076, 1.0], [-0.3, 0.052, 0.05, 0.06, 0.95], [-0.42, 0.045, 0.05, 0.05, 0.95], [-0.5, 0.044, 0.05, 0.054, 0.8]], 8)
	return a.jadi()


static func _telapak() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	Jasad.bot(a, 1.16, Color(0.72, 0.6, 0.52, 0))
	return a.jadi()


## Sabit panen bergagang pendek, bilahnya sudah hitam oleh darah lama.
static func _sabit() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color(0.4, 0.25, 0.15, 0))
	a.batang(Vector3(0, 0.13, 0), Vector3(0, -0.2, 0), [[0.0, 0.024], [0.2, 0.019], [0.7, 0.018], [1.0, 0.022]], 6)
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	a.batang(Vector3(0, -0.17, 0), Vector3(0, -0.24, 0), [[0.0, 0.026], [1.0, 0.02]], 6)
	# Bilah melengkung di bidang YZ, mata pisaunya di dalam lengkung.
	var luar: Array[Vector2] = [Vector2(0.012, -0.22), Vector2(0.125, -0.33), Vector2(0.17, -0.5), Vector2(0.105, -0.67), Vector2(-0.06, -0.77), Vector2(-0.31, -0.775)]
	var dalam: Array[Vector2] = [Vector2(-0.022, -0.235), Vector2(0.05, -0.355), Vector2(0.07, -0.49), Vector2(0.015, -0.6), Vector2(-0.1, -0.685), Vector2(-0.31, -0.775)]
	for i: int in 5:
		for s: float in [-1.0, 1.0]:
			var p: Array[Vector3] = [Vector3(0.009 * s, luar[i].y, luar[i].x), Vector3(0.009 * s, luar[i + 1].y, luar[i + 1].x), Vector3(0.0, dalam[i + 1].y, dalam[i + 1].x), Vector3(0.0, dalam[i].y, dalam[i].x)]
			a.pakai(Adonan.Sel.POLOS, Color(0.6, 0.62, 0.68, 0))
			a.segiempat(p[0], p[1], p[2], p[3], Vector3(s, 0, 0), a._redup(0.42), a._redup(0.42), a._redup(1.5), a._redup(1.5))
		a.segiempat(Vector3(0.009, luar[i].y, luar[i].x), Vector3(0.009, luar[i + 1].y, luar[i + 1].x), Vector3(-0.009, luar[i + 1].y, luar[i + 1].x), Vector3(-0.009, luar[i].y, luar[i].x), Vector3(0, luar[i].y + 0.5, luar[i].x), a._redup(0.4), a._redup(0.4), a._redup(0.4), a._redup(0.4))
	a.pakai(Adonan.Sel.POLOS, Jasad.DARAH)
	for s: float in [-1.0, 1.0]:
		a._tutup(PackedVector3Array([Vector3(0.0095 * s, -0.725, -0.0), Vector3(0.005 * s, -0.65, -0.03), Vector3(0.0035 * s, -0.695, -0.11), Vector3(0.0035 * s, -0.762, -0.27), Vector3(0.0085 * s, -0.768, -0.12)]), Vector3(s, 0, 0), a.warna)
	return a.jadi()


# --- Gerak --------------------------------------------------------------------------------------

static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"datang":
			return _datang(u, t)
		"kait":
			return _kait(u, t)
		"sabit":
			return _sabit_gerak(u, t)
		"sepak":
			return _sepak(u, t)
		"limbung":
			return _limbung(t)
	return _jalan(u, t)


## Berat dan membungkuk karena beban di punggung.
static func _jalan(fase: float, t: float) -> Array[Vector3]:
	var ka: Vector3 = Jasad.langkah(fase, 0.26, 0.08)
	var ki: Vector3 = Jasad.langkah(fase + 0.5, 0.26, 0.08)
	var s: float = cos(fase * TAU)
	var n: float = sin(t * 1.8)
	return Jasad.pose({
		"pinggul": Vector3(sin(fase * TAU) * 0.035, -0.1 + absf(sin(fase * TAU)) * 0.02, -0.03), "pinggul_r": Vector3(8, s * 7.0, sin(fase * TAU) * 4.0), "badan": Vector3(20 + n, -s * 8.0, -sin(fase * TAU) * 4.0), "kepala": Vector3(6, n * 6.0, -5), "lain": Vector3(0, 0.12, 0),
		"ka": Vector3(0.2, -0.52, 0.22 - s * 0.08), "bilah": Vector3(0.2, -0.55, 0.8), "ki": Vector3(-0.2, -0.46, 0.28 + s * 0.08),
		"kaki_ka": Vector3(0.14, ka.x, ka.y), "kaki_ki": Vector3(-0.14, ki.x, ki.y), "telapak": Vector3(ka.z, ki.z, 0)})


static func _datang(u: float, t: float) -> Array[Vector3]:
	var jongkok: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.52, -0.16), "pinggul_r": Vector3(20, 14, 0), "badan": Vector3(36, 8, 0), "kepala": Vector3(46, 0, 0),
		"ka": Vector3(0.12, -0.56, 0.32), "bilah": Vector3(0.1, -0.4, 1.0), "ki": Vector3(-0.1, -0.5, 0.4),
		"kaki_ka": Vector3(0.2, 0.075, -0.12), "kaki_ki": Vector3(-0.18, 0.075, 0.2)})
	return Gerak.deret([[0.0, jongkok], [0.3, jongkok], [0.7, Rangka.campur(jongkok, _jalan(0.0, t), 0.75)], [1.0, _jalan(0.0, t)]], u)


static func _limbung(t: float) -> Array[Vector3]:
	var n: float = sin(t * 5.0)
	return Jasad.pose({
		"pinggul": Vector3(-0.04, -0.3, -0.18), "pinggul_r": Vector3(-14, -14, -6), "badan": Vector3(-20 + n * 4.0, -16, -14), "kepala": Vector3(-24, -10, -20 + n * 8.0), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(0.46, -0.2, 0.0), "bilah": Vector3(0.8, -0.5, 0.2), "ki": Vector3(-0.46, -0.1, 0.12),
		"kaki_ka": Vector3(0.2, 0.075, -0.4), "kaki_ki": Vector3(-0.2, 0.14, 0.3), "telapak": Vector3(0, -16, 0)})


## Memutar kait di samping kepala, lalu melemparnya lurus dengan tangan kiri.
static func _kait(u: float, t: float) -> Array[Vector3]:
	var putar: float = t * 15.0
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.2, -0.12), "pinggul_r": Vector3(2, 34, 0), "badan": Vector3(4, 26, 0), "kepala": Vector3(2, 4, 0), "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(0.24, -0.3, 0.4), "bilah": Vector3(0.1, -0.2, 1.0), "ki": Vector3(-0.42 + cos(putar) * 0.06, 0.34 + sin(putar) * 0.06, -0.12),
		"kaki_ka": Vector3(0.16, 0.075, 0.32), "kaki_ki": Vector3(-0.2, 0.075, -0.32)})
	var lepas: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.26, 0.12), "pinggul_r": Vector3(12, -22, 0), "badan": Vector3(18, -28, 0), "kepala": Vector3(0, 0, 0), "lain": Vector3(0, 0.45, 0),
		"ka": Vector3(0.44, -0.24, -0.14), "bilah": Vector3(0.6, -0.5, 0.2), "ki": Vector3(-0.02, 0.04, 0.64),
		"kaki_ka": Vector3(0.16, 0.13, -0.42), "kaki_ki": Vector3(-0.14, 0.075, 0.44), "telapak": Vector3(34, 0, 0)})
	var tarik: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.28, -0.14), "pinggul_r": Vector3(-6, 14, 0), "badan": Vector3(-12, 14, 0), "kepala": Vector3(0, 0, 0), "lain": Vector3(0, 0.2, 0),
		"ka": Vector3(0.3, -0.2, 0.3), "bilah": Vector3(0.3, 0.4, 0.8), "ki": Vector3(-0.2, -0.1, 0.26),
		"kaki_ka": Vector3(0.18, 0.075, 0.34), "kaki_ki": Vector3(-0.2, 0.075, -0.3)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.35, siap], [0.94, siap], [1.1, lepas], [1.8, lepas], [2.3, tarik], [3.0, _jalan(0.0, t)]], u)


static func _sabit_gerak(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0.06, -0.22, -0.1), "pinggul_r": Vector3(4, -34, 0), "badan": Vector3(4, -34, -6), "kepala": Vector3(2, -4, 4), "lain": Vector3(0, 0.35, 0),
		"ka": Vector3(0.52, 0.22, -0.2), "bilah": Vector3(0.7, 0.6, -0.4), "ki": Vector3(-0.2, -0.1, 0.46),
		"kaki_ka": Vector3(0.22, 0.075, -0.3), "kaki_ki": Vector3(-0.18, 0.075, 0.28)})
	var lewat: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.24, 0.12), "pinggul_r": Vector3(12, 12, 0), "badan": Vector3(22, 14, 0), "kepala": Vector3(0, 0, 0), "lain": Vector3(0, 0.5, 0),
		"ka": Vector3(0.08, -0.12, 0.62), "bilah": Vector3(-0.1, -0.02, 1.0), "ki": Vector3(-0.44, -0.2, -0.1),
		"kaki_ka": Vector3(0.18, 0.075, 0.42), "kaki_ki": Vector3(-0.18, 0.13, -0.34), "telapak": Vector3(0, 32, 0)})
	var habis: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.34, 0.12), "pinggul_r": Vector3(14, 34, 0), "badan": Vector3(28, 36, 4), "kepala": Vector3(0, 0, -6), "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(-0.42, -0.3, 0.34), "bilah": Vector3(-1.0, -0.1, 0.1), "ki": Vector3(-0.44, -0.1, -0.3),
		"kaki_ka": Vector3(0.18, 0.075, 0.44), "kaki_ki": Vector3(-0.2, 0.14, -0.36), "telapak": Vector3(0, 38, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.75, siap], [1.0, siap], [1.4, lewat], [1.8, habis], [2.3, habis], [3.0, _jalan(0.0, t)]], u)


static func _sepak(u: float, t: float) -> Array[Vector3]:
	var angkat: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(-0.08, -0.12, -0.12), "pinggul_r": Vector3(-6, 14, 4), "badan": Vector3(4, 10, 4), "kepala": Vector3(4, 0, 0),
		"ka": Vector3(0.4, -0.2, -0.1), "bilah": Vector3(0.7, -0.2, 0.3), "ki": Vector3(-0.34, -0.1, 0.3),
		"kaki_ka": Vector3(0.12, 0.66, 0.24), "kaki_ki": Vector3(-0.14, 0.075, -0.06), "telapak": Vector3(-20, 0, 0)})
	var hentak: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(-0.06, -0.14, 0.06), "pinggul_r": Vector3(-18, 24, 6), "badan": Vector3(-8, 10, 4), "kepala": Vector3(2, 0, 0), "lain": Vector3(0, 0.4, 0),
		"ka": Vector3(0.44, -0.06, -0.2), "bilah": Vector3(0.8, 0.2, -0.1), "ki": Vector3(-0.4, 0.0, 0.2),
		"kaki_ka": Vector3(0.06, 0.74, 0.92), "kaki_ki": Vector3(-0.14, 0.09, -0.04), "telapak": Vector3(-62, 10, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.75, angkat], [1.0, angkat], [1.3, hentak], [1.9, hentak], [2.4, angkat], [3.0, _jalan(0.0, t)]], u)
