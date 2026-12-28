extends RefCounted
## Suster Lonceng: matanya dibalut sejak terlalu banyak melihat, jadi ia memanggil dengan
## lonceng besar. Kerudung linennya melebar seperti sayap, roknya menyapu lantai.
## Acuan: rok berlipat dan lonceng pada Tarian Maut karya J. E. Ridinger, abad ke-18.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")
const Jasad := preload("res://versi/3d-kota-bedah/scripts/view/jasad.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 1.0, "paha_x": 0.09, "paha_y": -0.03, "paha": 0.455, "betis": 0.455, "mata_kaki": 0.075,
	"pinggang": 0.09, "bahu_x": 0.18, "bahu_y": 0.37, "leher": Vector3(0.0, 0.565, -0.04), "lengan": 0.31, "hasta": 0.31, "genggam": 0.085,
}
const TINGGI: float = 1.85
const NYALA: float = 1.0
const PANJANG_SENJATA: float = 0.52
const PAPAN: Array = [["jalan", 0.3, 180.0], ["jalan", 0.55, 100.0], ["ayun", 1.0, 200.0], ["ayun", 1.4, 215.0], ["lonceng", 1.0, 190.0], ["lonceng", 1.6, 140.0], ["dentang", 0.8, 180.0], ["dentang", 1.5, 200.0], ["limbung", 0.0, 160.0]]

const JUBAH: Color = Color(0.72, 0.72, 0.84, 0)
const LINEN: Color = Color(1.26, 1.2, 1.1, 0)
const S_KULIT: int = 33
const KULIT: Color = Color(0.86, 0.9, 0.86, 0)


static func buat() -> Dictionary:
	return {
		"panggul": _panggul(), "dada": _dada(), "kepala": Rangka.besarkan(_kepala(), Vector3.ONE * 1.2), "rahang": Rangka.besarkan(Jasad.rahang(_muka()).jadi(), Vector3.ONE * 1.2),
		"lengan_ka": _lengan(1.0), "lengan_ki": _lengan(-1.0), "hasta_ka": _hasta(1.0), "hasta_ki": _hasta(-1.0), "tangan_ka": _tangan(1.0), "tangan_ki": _tangan(-1.0),
		"paha_ka": _paha(1.0), "paha_ki": _paha(-1.0), "betis_ka": _betis(), "betis_ki": _betis(), "telapak_ka": _telapak(), "telapak_ki": _telapak(),
		"pedang": _lonceng(), "rok": _rok(), "celemek": _celemek(), "kerudung": _kerudung(),
	}


static func gantung() -> Dictionary:
	return {
		"rok": {"pada": "panggul", "di": Vector3(0, 0.03, 0.0), "ikut": 0.1, "ayun": 0.25},
		"celemek": {"pada": "panggul", "di": Vector3(0, 0.03, -0.16), "ikut": 0.1, "ayun": 0.3},
		"kerudung": {"pada": "kepala", "di": Vector3(0, 0.05, 0.13), "ikut": 0.25, "ayun": 0.9},
	}


static func _muka() -> Dictionary:
	return {
		"sel": S_KULIT, "warna": Color(1.0, 1.0, 0.94, 0), "skala": 5.0, "soket": Color(0.1, 0.03, 0.04, 0), "dalam": 0.02,
		"gigi": 9, "panjang_gigi": 0.02, "runcing": 0.3, "hidung": 0.9, "gusi": Color(0.3, 0.06, 0.08, 0),
		# Mulutnya tertarik lebar ke bawah.
		"ubah": func(p: Vector3) -> Vector3: return Vector3(p.x * 0.93, p.y * 1.1 - (0.016 if p.y < -0.06 else 0.0), p.z)}


static func _kepala() -> ArrayMesh:
	var a: Adonan = Jasad.kepala(_muka())
	# Balutan mata yang basah oleh darah, tiga lapis miring.
	a.pakai(17, Color(1.1, 1.04, 0.94, 0), 8.0)
	for b: Array in [[0.072, 0.02, 0.05], [0.046, -0.03, 0.056], [0.022, 0.05, 0.04]]:
		var atas: PackedVector3Array = PackedVector3Array()
		var bawah: PackedVector3Array = PackedVector3Array()
		for k: int in 12:
			var s: float = TAU * float(k) / 12.0
			var p: Vector3 = Vector3(sin(s) * 0.093, float(b[0]) + sin(s) * float(b[1]), 0.002 - cos(s) * (0.117 if absf(sin(s)) < 0.3 else 0.12))
			atas.append(p + Vector3(0, float(b[2]) * 0.5, 0.004 if cos(s) > 0.0 else 0.0))
			bawah.append(p - Vector3(0, float(b[2]) * 0.5, 0))
		Jasad.kain(a, [atas, bawah], [1.05, 0.85], true, 0.012, Vector3.ZERO, false)
	a.pakai(Adonan.Sel.POLOS, Color(0.5, 0.04, 0.05, 0))
	for s: float in [-1.0, 1.0]:
		var muka: Vector3 = Vector3(0.29 * s, 0, -1)
		var noda: PackedVector3Array = PackedVector3Array()
		for k: int in 9:
			var g: float = TAU * float(k) / 9.0
			var r: float = 0.022 + 0.007 * sin(float(k) * 2.4 + s)
			var x: float = 0.038 + sin(g) * r
			noda.append(Vector3(x * s, 0.046 + cos(g) * r * 1.05, -0.1225 + 0.29 * x))
		a._tutup(noda, muka, Color(0.3, 0.025, 0.035, 0))
		a._tutup(Adonan.cincin(Vector3(0.037 * s, 0.044, -0.1128), muka, 0.013, 0.015, 7, Vector3.UP), muka, Color(0.6, 0.05, 0.06, 0))
		for i: int in 3:
			var x: float = (0.024 + 0.013 * float(i)) * s
			var z: float = -0.123 + 0.29 * absf(x)
			a.segitiga(Vector3(x - 0.005, 0.034, z), Vector3(x + 0.005, 0.034, z), Vector3(x + 0.002 * s, 0.008 - 0.013 * float((i * 2) % 3), z + 0.001), Vector3(0, 0, -1), Color(0.5, 0.04, 0.05, 0), Color(0.5, 0.04, 0.05, 0), Color(0.36, 0.03, 0.04, 0))
	# Kain kaku yang membingkai muka dari dahi sampai dagu.
	a.pakai(54, LINEN, 5.0)
	var bingkai: Array[PackedVector3Array] = []
	for r: Array in [[-0.05, 0.088, 0.002], [-0.062, 0.112, 0.012], [0.03, 0.118, 0.014], [0.09, 0.096, 0.016]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 11:
			var s: float = deg_to_rad(lerpf(-142.0, 142.0, float(k) / 10.0))
			q.append(Vector3(sin(s) * float(r[1]), 0.034 + cos(s) * float(r[1]) * 1.26, float(r[0]) + float(r[2])))
		bingkai.append(q)
	for j: int in 3:
		for k: int in 10:
			var m: Vector3 = (bingkai[j][k] + bingkai[j + 1][k + 1]) * 0.5
			a.segiempat(bingkai[j][k], bingkai[j][k + 1], bingkai[j + 1][k + 1], bingkai[j + 1][k], Vector3(m.x, m.y - 0.034, -0.3 if j == 0 else 0.1), a._redup(1.1), a._redup(1.1), a._redup(0.95), a._redup(0.95))
	a._tutup(bingkai[3], Vector3.BACK, a._redup(0.8))
	# Dua sayap kerudung yang dilipat kaku ke samping atas.
	for s: float in [-1.0, 1.0]:
		var akar: Array[Vector3] = [Vector3(0.0, 0.196, -0.06), Vector3(0.0, 0.215, 0.05), Vector3(0.07 * s, 0.12, 0.09), Vector3(0.1 * s, 0.08, -0.03)]
		var lekuk: Array[Vector3] = [Vector3(0.17 * s, 0.29, -0.12), Vector3(0.18 * s, 0.32, 0.03), Vector3(0.2 * s, 0.21, 0.1), Vector3(0.19 * s, 0.16, -0.05)]
		var ujung: Array[Vector3] = [Vector3(0.36 * s, 0.222, -0.14), Vector3(0.39 * s, 0.234, 0.0), Vector3(0.355 * s, 0.206, 0.06), Vector3(0.335 * s, 0.2, -0.09)]
		for i: int in 4:
			var l: int = (i + 1) % 4
			var luar: Vector3 = [Vector3(0, 1, -0.2), Vector3(0, 0.4, 1), Vector3(0, -1, 0.4), Vector3(0, -0.6, -1)][i]
			var g: float = [1.12, 0.9, 0.62, 0.95][i]
			a.segiempat(akar[i], akar[l], lekuk[l], lekuk[i], luar, a._redup(g * 0.86), a._redup(g * 0.86), a._redup(g * 1.05), a._redup(g * 1.05))
			a.segiempat(lekuk[i], lekuk[l], ujung[l], ujung[i], luar, a._redup(g * 1.05), a._redup(g * 1.05), a._redup(g * 0.92), a._redup(g * 0.92))
		a._tutup(PackedVector3Array(ujung), Vector3(s, 0, 0), a._redup(0.6))
	return a.jadi()


## Kain panjang yang jatuh dari belakang kepala.
static func _kerudung() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = JUBAH
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(clampf(0.5 + p.x * 1.7, 0.02, 0.98), clampf(0.1 - p.y * 1.4, 0.02, 0.98), 29.0)
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.17, 0.05, -0.08], [0.13, 0.1, -0.015], [0.02, 0.135, 0.02], [-0.1, 0.165, 0.035], [-0.24, 0.21, 0.045], [-0.42, 0.235, 0.03], [-0.56, 0.24, 0.02]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 9:
			var x: float = (float(k) / 8.0 - 0.5) * 2.0
			q.append(Vector3(x * float(r[1]), float(r[0]) + (0.09 * float((k * 5) % 4) / 3.0 if float(r[0]) < -0.5 else 0.0), float(r[2]) - x * x * (0.1 if float(r[0]) < -0.05 else 0.02) + (0.014 if k % 2 else -0.012)))
		baris.append(q)
	Jasad.kain(a, baris, [0.8, 0.95, 1.0, 1.05, 1.05, 0.95, 0.75], false, 0.012, Vector3(0, 0, -0.5))
	return a.jadi()


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var b: Array = Jasad.irisan_dada(0.9, 0.92)
	a.warna = JUBAH
	a.uv_khusus = Jasad.lilit(29, 0.5, -0.1, Rect2(0, 0, 1, 1), Vector3.ZERO, 2.0)
	Jasad.badan(a, b.slice(0, 8), 12)
	a.uv_khusus = Callable()
	a.pakai(S_KULIT, KULIT, 6.0)
	Jasad.badan(a, [[0.44, 0.05, 0.044, 0.06, 0.7, 0.0, -0.01], [0.56, 0.044, 0.044, 0.05, 0.8, 0.0, -0.036]], 8)
	# Kerah linen bundar yang menutup bahu, bernoda.
	a.pakai(54, LINEN, 4.0)
	Jasad.rok(a, [[0.49, 0.07, 0.07, 0.8], [0.46, 0.13, 0.115, 1.1], [0.4, 0.185, 0.15, 1.05], [0.32, 0.196, 0.156, 0.8]], 0.0, 360.0, 18, 0.05, 0.02)
	# Celemek dada.
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(clampf(0.5 + p.x * 2.6, 0.02, 0.98), clampf((0.34 - p.y) * 1.0, 0.02, 0.98), 43.0)
	a.warna = LINEN
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.33, 40.0], [0.2, 46.0], [0.08, 56.0], [-0.08, 66.0]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 7:
			q.append(Jasad.di(b, float(r[0]), lerpf(-float(r[1]), float(r[1]), float(k) / 6.0), 0.012))
		baris.append(q)
	Jasad.kain(a, baris, [0.9, 1.05, 1.0, 0.85], false, 0.01)
	a.uv_khusus = Callable()
	Jasad.gelang(a, 0.0, 0.118, 0.088, 0.045, Color(0.5, 0.36, 0.28, 0), 0.0, 18)
	# Tujuh lonceng kecil di seutas tali melingkari dada, satu untuk tiap bangsal.
	var tali: Array[Vector3] = []
	for k: int in 7:
		var o: Vector3 = Jasad.di(b, 0.285 - 0.03 * absf(cos(float(k) * PI / 6.0 - PI / 2.0)), lerpf(-62.0, 62.0, float(k) / 6.0), 0.024)
		tali.append(o + Vector3(0, 0.026, 0))
		_lonceng_kecil(a, o, 0.026)
	tali.push_front(Jasad.di(b, 0.33, -88.0, 0.014))
	tali.append(Jasad.di(b, 0.33, 88.0, 0.014))
	a.pakai(Adonan.Sel.POLOS, Color(0.44, 0.3, 0.2, 0))
	for k: int in tali.size() - 1:
		a.batang(tali[k], tali[k + 1], [[0.0, 0.0075], [0.5, 0.0065], [1.0, 0.0075]], 4, [1.1, 0.8, 1.1])
	return a.jadi()


static func _lonceng_kecil(a: Adonan, o: Vector3, r: float) -> void:
	a.pakai(Adonan.Sel.POLOS, Jasad.KUNINGAN)
	a.batang(o + Vector3(0, r * 0.9, 0), o - Vector3(0, r * 1.2, 0), [[0.0, r * 0.25], [0.2, r * 0.62], [0.7, r * 0.76], [1.0, r * 1.1]], 7, [0.8, 1.15, 1.0, 1.25])
	a.warna = Color(0.1, 0.06, 0.04, 0)
	a.batang(o - Vector3(0, r * 1.05, 0), o - Vector3(0, r * 1.7, 0), [[0.0, r * 0.2], [0.6, r * 0.36], [1.0, r * 0.2]], 5)


static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(29, JUBAH, 4.0)
	Jasad.badan(a, [[0.11, 0.108, 0.082, 0.084, 0.9], [0.04, 0.128, 0.1, 0.106, 1.0], [-0.06, 0.15, 0.116, 0.126, 0.8], [-0.12, 0.12, 0.1, 0.11, 0.4]], 10)
	Jasad.gelang(a, 0.035, 0.142, 0.118, 0.04, Color(0.5, 0.36, 0.28, 0), 0.03, 18)
	return a.jadi()


static func _rok() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = JUBAH
	a.uv_khusus = Jasad.lilit(29, 0.03, -0.96, Rect2(0, 0, 1, 1), Vector3.ZERO, 4.0)
	Jasad.rok(a, [[0.03, 0.14, 0.118, 0.8], [-0.1, 0.225, 0.2, 1.05], [-0.34, 0.3, 0.29, 1.0], [-0.62, 0.36, 0.35, 0.95], [-0.86, 0.41, 0.4, 0.85], [-0.96, 0.425, 0.415, 0.6]], 0.0, 360.0, 26, 0.07, 0.05)
	# Pinggiran bawah yang sudah hitam kemerahan karena menyapu lantai bangsal.
	a.uv_khusus = Callable()
	a.pakai(25, Color(0.8, 0.5, 0.5, 0), 4.0)
	Jasad.rok(a, [[-0.8, 0.402, 0.392, 0.9], [-0.955, 0.43, 0.42, 0.6]], 0.0, 360.0, 26, 0.07, 0.05)
	_tasbih(a)
	return a.jadi()


static func _celemek() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = LINEN
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(clampf(0.5 + p.x * 2.0, 0.02, 0.98), clampf(0.05 - p.y * 1.25, 0.02, 0.98), 43.0)
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.02, 0.1, 0.0, 0.03], [-0.13, 0.165, -0.07, 0.06], [-0.37, 0.2, -0.155, 0.06], [-0.6, 0.22, -0.215, 0.06], [-0.74, 0.225, -0.25, 0.06]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 9:
			var x: float = (float(k) / 8.0 - 0.5) * 2.0
			q.append(Vector3(x * float(r[1]), float(r[0]) + (0.05 * float((k * 5) % 4) / 3.0 if float(r[0]) < -0.7 else 0.0), float(r[2]) + x * x * float(r[3]) + (0.012 if k % 2 else -0.014)))
		baris.append(q)
	Jasad.kain(a, baris, [0.85, 1.05, 1.0, 0.95, 0.8], false, 0.012, Vector3(0, 0, 0.6))
	return a.jadi()


## Tasbih dari tulang jari dengan salib tulang, jatuh mengikuti lereng roknya.
static func _tasbih(a: Adonan) -> void:
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.TULANG, Color(1.0, 0.94, 0.8, 0), 6.0)
	var d: Vector3 = Vector3(sin(0.86), 0, -cos(0.86))
	var lereng: Array[Vector2] = [Vector2(0.158, 0.02), Vector2(0.24, -0.1), Vector2(0.325, -0.34), Vector2(0.37, -0.56)]
	for i: int in 13:
		var u: float = float(i) / 13.0 * 3.0
		var p: Vector2 = lereng[int(u)].lerp(lereng[mini(int(u) + 1, 3)], u - floorf(u))
		a.balok(d * p.x + Vector3(0, p.y, 0), Vector3(0.024, 0.03, 0.024), Basis(Vector3.UP, float(i)))
	var b: Basis = Basis(Vector3.UP, -0.86) * Basis(Vector3.RIGHT, -0.18)
	a.balok(d * 0.385 + Vector3(0, -0.6, 0), Vector3(0.028, 0.17, 0.018), b)
	a.balok(d * 0.382 + Vector3(0, -0.575, 0), Vector3(0.11, 0.028, 0.02), b)


static func _lengan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = JUBAH
	a.uv_khusus = Jasad.lilit(29, 0.06, -0.36)
	Jasad.lengan(a, s, 1.0, 0.31)
	return a.jadi()


## Lengan baju lebar yang terbuka, lengan pucatnya terlihat di dalam.
static func _hasta(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.04, -0.33, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 2.0)
	a.warna = KULIT
	Jasad.hasta(a, s, 0.84, 0.31)
	a.uv_khusus = Jasad.lilit(29, 0.05, -0.24)
	a.warna = JUBAH
	var baris: Array[PackedVector3Array] = [Jasad.iris(0.045, 0.042, 0.038, 0.046, 0.0, 0.0, 10), Jasad.iris(0.0, 0.056, 0.05, 0.064, 0.0, 0.0, 10), Jasad.iris(-0.09, 0.072, 0.064, 0.08, 0.0, 0.004, 10), Jasad.iris(-0.2, 0.094, 0.076, 0.112, 0.0, 0.012, 10)]
	for k: int in 10:
		baris[3][k].y += -0.03 * cos(TAU * float(k) / 10.0) * -1.0 - 0.02
	Jasad.kain(a, baris, [0.8, 1.0, 1.05, 1.0], true, 0.012)
	a.uv_khusus = Callable()
	Jasad.gelang(a, -0.27, 0.032, 0.034, 0.05, Color(1.05, 0.98, 0.88, 0), 0.08, 17)
	return a.jadi()


static func _tangan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(S_KULIT, KULIT, 6.0)
	if s > 0.0:
		Jasad.kepal(a, s, 1.0)
	else:
		Jasad.tangan(a, s, 1.02, 0.22, 1.5, 0.026, 1.25)
	return a.jadi()


static func _paha(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(15, Color(0.7, 0.62, 0.6, 0), 4.0)
	Jasad.paha(a, s, 0.85, 0.455)
	return a.jadi()


static func _betis() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(15, Color(0.7, 0.62, 0.6, 0), 4.0)
	Jasad.betis(a, 1.0, 0.9, 0.455)
	return a.jadi()


static func _telapak() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	Jasad.bot(a, 0.92, Color(0.4, 0.34, 0.34, 0))
	return a.jadi()


## Lonceng perunggu sebesar kepala, bergagang kayu. Bandulnya tulang paha.
static func _lonceng() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color(0.4, 0.24, 0.15, 0))
	a.batang(Vector3(0, 0.13, 0), Vector3(0, -0.11, 0), [[0.0, 0.014], [0.12, 0.026], [0.35, 0.017], [0.8, 0.018], [1.0, 0.024]], 6)
	a.pakai(Adonan.Sel.POLOS, Color(0.6, 0.4, 0.17, 0))
	a.batang(Vector3(0, -0.1, 0), Vector3(0, -0.5, 0), [[0.0, 0.03], [0.08, 0.075], [0.2, 0.108], [0.26, 0.114], [0.3, 0.108], [0.62, 0.124], [0.8, 0.15], [0.94, 0.19], [1.0, 0.196]], 12, [0.8, 1.05, 1.15, 0.7, 1.05, 1.0, 1.0, 1.1, 1.35])
	# Pita dan tulisan timbul di badan lonceng.
	a.warna = Jasad.KUNINGAN
	a.batang(Vector3(0, -0.36, 0), Vector3(0, -0.378, 0), [[0.0, 0.132], [1.0, 0.135]], 12, [1.2, 0.9])
	for k: int in 8:
		var s: float = TAU * float(k) / 8.0
		a.balok(Vector3(cos(s) * 0.117, -0.29, sin(s) * 0.117), Vector3(0.012, 0.06, 0.02), Basis(Vector3.UP, -s))
	# Bagian dalamnya gelap.
	a.warna = Color(0.08, 0.05, 0.04, 0)
	a._tutup(Adonan.cincin(Vector3(0, -0.503, 0), Vector3.UP, 0.168, 0.168, 12), Vector3.DOWN, a.warna)
	a.pakai(Adonan.Sel.TULANG, Color(1, 0.9, 0.72, 0), 5.0)
	a.tulang(Vector3(0, -0.42, 0), Vector3(0.02, -0.59, 0.0), 0.018, 2.0)
	a.pakai(Adonan.Sel.POLOS, Jasad.DARAH_TUA)
	for k: int in 4:
		var s: float = 0.6 + float(k) * 1.7
		var d: Vector3 = Vector3(cos(s), 0, sin(s))
		a.segitiga(d * 0.153 + Vector3(0, -0.41, 0), d.rotated(Vector3.UP, 0.4) * 0.186 + Vector3(0, -0.47, 0), d * 0.2 + Vector3(0, -0.502, 0), d)
	return a.jadi()


# --- Gerak --------------------------------------------------------------------------------------

static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"datang":
			return _datang(u, t)
		"ayun":
			return _ayun(u, t)
		"lonceng":
			return _hantam(u, t)
		"dentang":
			return _dentang(u, t)
		"limbung":
			return _limbung(t)
	return _jalan(u, t)


## Meluncur: roknya menutupi langkah pendek, dan loncengnya bergoyang di samping.
static func _jalan(fase: float, t: float) -> Array[Vector3]:
	var ka: Vector3 = Jasad.langkah(fase, 0.17, 0.05)
	var ki: Vector3 = Jasad.langkah(fase + 0.5, 0.17, 0.05)
	var s: float = sin(fase * TAU)
	var n: float = sin(t * 1.6)
	return Jasad.pose({
		"pinggul": Vector3(0, -0.04, 0), "pinggul_r": Vector3(0, s * 4.0, 0), "badan": Vector3(6, -s * 5.0, s * 2.0), "kepala": Vector3(8, n * 14.0, 10 + n * 4.0), "lain": Vector3(0, 0.22 + 0.1 * maxf(0.0, n), 0),
		"ka": Vector3(0.2, -0.42, 0.24), "bilah": Vector3(0.12 + s * 0.2, -1.0, 0.1), "ki": Vector3(-0.1, -0.18 + n * 0.02, 0.42),
		"kaki_ka": Vector3(0.08, ka.x, ka.y), "kaki_ki": Vector3(-0.08, ki.x, ki.y), "telapak": Vector3(ka.z, ki.z, 0)})


static func _datang(u: float, t: float) -> Array[Vector3]:
	var doa: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.36, 0), "pinggul_r": Vector3(8, 0, 0), "badan": Vector3(26, 0, 0), "kepala": Vector3(52, 0, 0),
		"ka": Vector3(-0.08, -0.26, 0.3), "bilah": Vector3(0, -1, 0.1), "ki": Vector3(0.06, -0.24, 0.32),
		"kaki_ka": Vector3(0.09, 0.075, -0.2), "kaki_ki": Vector3(-0.09, 0.075, 0.14), "telapak": Vector3(20, 0, 0)})
	return Gerak.deret([[0.0, doa], [0.35, doa], [1.0, _jalan(0.0, t)]], u)


static func _limbung(t: float) -> Array[Vector3]:
	var n: float = sin(t * 6.0)
	return Jasad.pose({
		"pinggul": Vector3(0, -0.2, -0.12), "pinggul_r": Vector3(-10, 14, 0), "badan": Vector3(-24 + n * 4.0, 12, -10), "kepala": Vector3(-26, 0, -26 + n * 10.0), "lain": Vector3(0, 0.75, 0),
		"ka": Vector3(0.4, -0.36, -0.06), "bilah": Vector3(0.4, -1, n * 0.3), "ki": Vector3(-0.34, 0.12, 0.2),
		"kaki_ka": Vector3(0.12, 0.075, 0.14), "kaki_ki": Vector3(-0.12, 0.075, -0.24)})


static func _ayun(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0.03, -0.12, -0.06), "pinggul_r": Vector3(2, -26, 0), "badan": Vector3(0, -36, -6), "kepala": Vector3(4, 0, 6), "lain": Vector3(0, 0.35, 0),
		"ka": Vector3(0.5, 0.06, -0.24), "bilah": Vector3(0.9, 0.1, -0.5), "ki": Vector3(-0.2, -0.04, 0.44),
		"kaki_ka": Vector3(0.12, 0.075, -0.2), "kaki_ki": Vector3(-0.12, 0.075, 0.18)})
	var lewat: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.14, 0.08), "pinggul_r": Vector3(8, 10, 0), "badan": Vector3(14, 14, 0), "kepala": Vector3(2, 0, 0), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(0.06, -0.06, 0.58), "bilah": Vector3(0.0, 0.0, 1.0), "ki": Vector3(-0.42, -0.1, -0.1),
		"kaki_ka": Vector3(0.12, 0.075, 0.26), "kaki_ki": Vector3(-0.12, 0.1, -0.22), "telapak": Vector3(0, 20, 0)})
	var habis: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.18, 0.08), "pinggul_r": Vector3(8, 30, 0), "badan": Vector3(18, 34, 6), "kepala": Vector3(2, 0, -6), "lain": Vector3(0, 0.4, 0),
		"ka": Vector3(-0.42, -0.08, 0.36), "bilah": Vector3(-1.0, 0.1, 0.1), "ki": Vector3(-0.42, 0.0, -0.24),
		"kaki_ka": Vector3(0.12, 0.075, 0.26), "kaki_ki": Vector3(-0.12, 0.11, -0.24), "telapak": Vector3(0, 24, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.75, siap], [1.0, siap], [1.4, lewat], [1.8, habis], [2.2, habis], [3.0, _jalan(0.0, t)]], u)


## Lonceng diangkat dua tangan di atas kepala lalu dihantam ke lantai.
static func _hantam(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.02, -0.06), "pinggul_r": Vector3(-8, 0, 0), "badan": Vector3(-20, 0, 0), "kepala": Vector3(-14, 0, 0), "lain": Vector3(1, 0.7, 0),
		"ka": Vector3(-0.12, 0.54, 0.0), "bilah": Vector3(0, 1.0, -0.4), "ki": Vector3(0.1, 0.5, 0.0),
		"kaki_ka": Vector3(0.12, 0.09, -0.16), "kaki_ki": Vector3(-0.12, 0.09, 0.16), "telapak": Vector3(16, 16, 0)})
	var hantam: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.42, 0.06), "pinggul_r": Vector3(24, 0, 0), "badan": Vector3(46, 0, 0), "kepala": Vector3(20, 0, 0), "lain": Vector3(1, 0.5, 0),
		"ka": Vector3(-0.12, -0.42, 0.42), "bilah": Vector3(0, -1.0, 0.25), "ki": Vector3(0.1, -0.4, 0.42),
		"kaki_ka": Vector3(0.14, 0.075, -0.22), "kaki_ki": Vector3(-0.14, 0.075, 0.24), "telapak": Vector3(24, 0, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.7, siap], [1.0, siap], [1.6, hantam], [2.4, hantam], [3.0, _jalan(0.0, t)]], u)


## Berdiri tegak membunyikan lonceng di atas kepala, badannya ikut bergetar.
static func _dentang(u: float, t: float) -> Array[Vector3]:
	var g: float = sin(t * 13.0)
	var bunyi: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, 0.0, 0), "pinggul_r": Vector3(-4, 0, 0), "badan": Vector3(-12, g * 3.0, 0), "kepala": Vector3(-18, 0, g * 6.0), "lain": Vector3(0, 0.85, 0),
		"ka": Vector3(0.12, 0.58, 0.08), "bilah": Vector3(g * 0.9, -1.0, 0.1), "ki": Vector3(-0.46, 0.2, 0.12),
		"kaki_ka": Vector3(0.09, 0.075, -0.06), "kaki_ki": Vector3(-0.09, 0.075, 0.08)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.25, bunyi], [2.0, bunyi], [3.0, _jalan(0.0, t)]], u)
