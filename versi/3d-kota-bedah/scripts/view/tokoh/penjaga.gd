extends RefCounted
## Penjaga Peti: dikubur berdiri supaya bisa menjaga ruang mayat. Peti matinya masih ia
## pakai di punggung, dan tutupnya menjadi perisai. Koin penutup matanya tidak pernah jatuh.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")
const Jasad := preload("res://versi/3d-kota-bedah/scripts/view/jasad.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 1.02, "paha_x": 0.13, "paha_y": -0.03, "paha": 0.465, "betis": 0.465, "mata_kaki": 0.075,
	"pinggang": 0.1, "bahu_x": 0.27, "bahu_y": 0.42, "leher": Vector3(0.0, 0.6, -0.07), "lengan": 0.35, "hasta": 0.33, "genggam": 0.1, "sentuh": 0.021,
}
const TINGGI: float = 2.0
const NYALA: float = 1.0
const PANJANG_SENJATA: float = 1.0
const PAPAN: Array = [["jalan", 0.3, 180.0], ["jalan", 0.3, 140.0], ["jalan", 0.55, 90.0], ["jalan", 0.3, 0.0], ["dorong", 1.0, 200.0], ["dorong", 1.4, 120.0], ["hantam_peti", 1.0, 190.0], ["hantam_peti", 1.5, 130.0], ["limbung", 0.0, 160.0]]

const KAFAN: Color = Color(1.0, 0.94, 0.84, 0)
const S_KULIT: int = 33
const KULIT: Color = Color(0.86, 0.9, 0.8, 0)
const PETI: Color = Color(1.12, 1.02, 0.98, 0)


static func buat() -> Dictionary:
	return {
		"panggul": _panggul(), "dada": _dada(), "kepala": Rangka.besarkan(_kepala(), Vector3.ONE * 1.26), "rahang": Rangka.besarkan(Jasad.rahang(_muka()).jadi(), Vector3.ONE * 1.26),
		"lengan_ka": _lengan(1.0), "lengan_ki": _lengan(-1.0), "hasta_ka": _hasta(1.0), "hasta_ki": _hasta(-1.0), "tangan_ka": _tangan(1.0), "tangan_ki": _tangan(-1.0),
		"paha_ka": _paha(1.0), "paha_ki": _paha(-1.0), "betis_ka": _betis(1.0), "betis_ki": _betis(-1.0), "telapak_ka": _telapak(1.0), "telapak_ki": _telapak(-1.0),
		"pedang": _tutup(), "kafan": _kafan(), "rantai": _rantai(),
	}


static func gantung() -> Dictionary:
	return {
		"kafan": {"pada": "panggul", "di": Vector3(0, 0.02, -0.14), "ikut": 0.25, "ayun": 0.7},
		"rantai": {"pada": "panggul", "di": Vector3(-0.19, 0.0, -0.05), "ikut": 0.0, "ayun": 1.2},
	}


static func _muka() -> Dictionary:
	return {
		"sel": S_KULIT, "warna": Color(0.98, 1.0, 0.86, 0), "skala": 5.0, "mata": Color(1.0, 0.74, 0.24, 0.8), "mata_r": 0.021, "manik": 0.0, "soket": Color(0.12, 0.08, 0.07, 0), "dalam": 0.014,
		"gigi": 9, "panjang_gigi": 0.02, "runcing": 0.8, "hidung": 0.0, "lidah": 0.0,
		# Rahang persegi yang lebar.
		"ubah": func(p: Vector3) -> Vector3: return Vector3(p.x * (1.16 if p.y < -0.02 else 1.02), p.y * 1.06, p.z)}


static func _kepala() -> ArrayMesh:
	var a: Adonan = Jasad.kepala(_muka())
	# Kain pengikat rahang: dari dagu ke ubun-ubun, disimpul di atas.
	a.pakai(17, KAFAN, 7.0)
	for s: float in [-1.0, 1.0]:
		var jalur: Array[Vector3] = [Vector3(0.0, -0.118, -0.05), Vector3(0.062 * s, -0.082, -0.03), Vector3(0.09 * s, -0.01, -0.012), Vector3(0.09 * s, 0.075, 0.0), Vector3(0.054 * s, 0.158, 0.002), Vector3(0.0, 0.185, 0.0)]
		for i: int in 5:
			var d: Vector3 = (jalur[i + 1] - jalur[i]).normalized()
			a.sambung([Adonan.cincin(jalur[i], d, 0.007, 0.026, 4, Vector3.FORWARD), Adonan.cincin(jalur[i + 1], d, 0.007, 0.026, 4, Vector3.FORWARD)], [0.85, 1.05])
	a.batang(Vector3(-0.026, 0.19, 0.0), Vector3(0.026, 0.19, 0.0), [[0.0, 0.012], [0.5, 0.026], [1.0, 0.012]], 6)
	for s: float in [-1.0, 1.0]:
		a.sambung([Adonan.cincin(Vector3(0.012 * s, 0.195, 0.0), Vector3(s, 0.6, 0), 0.008, 0.016, 4, Vector3.FORWARD), Adonan.cincin(Vector3(0.06 * s, 0.232, 0.01), Vector3(s, 0.2, 0), 0.006, 0.024, 4, Vector3.FORWARD), Adonan.cincin(Vector3(0.105 * s, 0.205, 0.02), Vector3(s, -0.6, 0), 0.003, 0.014, 4, Vector3.FORWARD)], [0.8, 1.1, 0.9])
	# Gambar di koin matanya.
	a.pakai(Adonan.Sel.POLOS, Color(0.5, 0.3, 0.08, 0.3))
	for s: float in [-1.0, 1.0]:
		var o: Vector3 = Vector3(0.0385 * s, 0.047, -0.0925)
		a.balok(o, Vector3(0.005, 0.02, 0.004))
		a.balok(o + Vector3(0, 0.002, 0), Vector3(0.015, 0.005, 0.004))
	# Retak panjang di dahi dan paku peti yang masih tertancap.
	a.pakai(Adonan.Sel.POLOS, Color(0.08, 0.04, 0.04, 0))
	a._tutup(PackedVector3Array([Vector3(0.03, 0.13, -0.077), Vector3(0.036, 0.108, -0.088), Vector3(0.028, 0.092, -0.0985), Vector3(0.023, 0.108, -0.09)]), Vector3(0.1, 0.3, -1), a.warna)
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	a.batang(Vector3(-0.04, 0.11, -0.07), Vector3(-0.062, 0.145, -0.135), [[0.0, 0.007], [0.86, 0.007], [0.87, 0.016], [1.0, 0.016]], 5)
	# Kafan yang menutup belakang kepala seperti tudung.
	a.pakai(43, Color(0.94, 0.9, 0.84, 0), 4.0)
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.182, 0.05, 0.05], [0.12, 0.1, 0.108], [0.02, 0.112, 0.126], [-0.08, 0.13, 0.13]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 9:
			var s: float = deg_to_rad(lerpf(72.0, 288.0, float(k) / 8.0))
			q.append(Vector3(sin(s) * float(r[1]), float(r[0]) - 0.012 * float(k % 2), 0.012 - cos(s) * float(r[2])))
		baris.append(q)
	Jasad.kain(a, baris, [1.0, 1.05, 0.95, 0.8], false, 0.012)
	return a.jadi()


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var b: Array = Jasad.irisan_dada(1.34, 1.2, 1.08, 1.3)
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.6, -0.1, Rect2(0, 0, 1, 1), Vector3.ZERO, 2.0, 2.0)
	a.warna = KULIT
	Jasad.badan(a, b, 12)
	a.uv_khusus = Callable()
	# Kafan dililit menyilang, dada kanannya terbuka dan jahitan bedahnya terlihat.
	a.pakai(17, KAFAN, 4.0)
	for r: Array in [[-0.03, 0.02], [0.05, -0.03], [0.13, 0.03]]:
		var c: Array[PackedVector3Array] = []
		for g: Array in [[-0.05, 0.004], [-0.035, 0.016], [0.035, 0.018], [0.05, 0.005]]:
			var q: PackedVector3Array = PackedVector3Array()
			for k: int in 12:
				var s: float = 360.0 * float(k) / 12.0
				var p: Vector3 = Jasad.di(b, float(r[0]) + float(g[0]), s, float(g[1]))
				q.append(p + Vector3(0, p.x * float(r[1]) * 6.0, 0))
			c.append(q)
		a.sambung(c, [0.6, 1.0, 1.05, 0.65], false)
	for i: int in 3:
		var baris: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		for k: int in 8:
			var s: float = lerpf(-100.0, 62.0, float(k) / 7.0)
			var y: float = lerpf(0.2, 0.47, float(k) / 7.0) + 0.052 * float(i) - 0.03
			baris[0].append(Jasad.di(b, minf(y + 0.03, 0.5), s, 0.014))
			baris[1].append(Jasad.di(b, minf(y - 0.03, 0.47), s, 0.016))
		Jasad.kain(a, baris, [1.05, 0.8], false, 0.012)
	Jasad.jahit(a, [Jasad.di(b, 0.42, 34.0, 0.003), Jasad.di(b, 0.32, 24.0, 0.003), Jasad.di(b, 0.2, 18.0, 0.003)], Vector3(0.3, 0, -1), 0.035, 0.022)
	# Rantai pemikul peti di kedua bahu.
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	for s: float in [-1.0, 1.0]:
		var jalur: Array[Vector3] = [Vector3(0.15 * s, 0.4, 0.2), Vector3(0.16 * s, 0.505, 0.03), Jasad.di(b, 0.4, 40.0 * s, 0.03), Jasad.di(b, 0.24, 62.0 * s, 0.036), Jasad.di(b, 0.1, 96.0 * s, 0.04), Vector3(0.18 * s, 0.05, 0.18)]
		_untai(a, jalur, 0.024)
	_peti(a)
	return a.jadi()


## Rantai dari mata-mata yang bergantian tegak dan rebah.
static func _untai(a: Adonan, jalur: Array[Vector3], r: float) -> void:
	var ke: int = 0
	for i: int in jalur.size() - 1:
		var d: Vector3 = jalur[i + 1] - jalur[i]
		var n: int = maxi(1, roundi(d.length() / (r * 1.9)))
		var y: Vector3 = d.normalized()
		var x: Vector3 = y.cross(Vector3.UP if absf(y.y) < 0.9 else Vector3.RIGHT).normalized()
		for k: int in n:
			var o: Vector3 = jalur[i] + d * (float(k) + 0.5) / float(n)
			var z: Vector3 = x.cross(y)
			a.balok(o, Vector3(r * (1.25 if ke % 2 else 0.55), r * 2.3, r * (0.55 if ke % 2 else 1.25)), Basis(x, y, z))
			ke += 1


const TEPI: Array[Vector2] = [Vector2(-0.19, 0.62), Vector2(0.19, 0.62), Vector2(0.37, 0.24), Vector2(0.23, -0.72), Vector2(-0.23, -0.72), Vector2(-0.37, 0.24)]


## Badan peti di punggung: dinding miring, dasar, lis besi, dan tiga paku besar.
static func _peti(a: Adonan) -> void:
	var o: Vector3 = Vector3(0, 0.2, 0.19)
	var luar: PackedVector3Array = PackedVector3Array()
	var dasar: PackedVector3Array = PackedVector3Array()
	var dalam: PackedVector3Array = PackedVector3Array()
	for v: Vector2 in TEPI:
		luar.append(o + Vector3(v.x, v.y, 0.0))
		dasar.append(o + Vector3(v.x * 0.9, v.y * 0.94, 0.25))
		dalam.append(o + Vector3(v.x * 0.88, v.y * 0.93, 0.0))
	a.pakai(60, PETI, 1.8)
	for k: int in 6:
		var l: int = (k + 1) % 6
		a.segiempat(luar[k], luar[l], dasar[l], dasar[k], (luar[k] + luar[l]) * 0.5 - o, a._redup(1.0), a._redup(1.0), a._redup(0.75), a._redup(0.75))
		a.segiempat(luar[k], luar[l], dalam[l], dalam[k], Vector3(0, 0, -1), a._redup(1.15), a._redup(1.15), a._redup(0.8), a._redup(0.8))
		a.segiempat(dalam[k], dalam[l], dasar[l], dasar[k], o - (luar[k] + luar[l]) * 0.5, a._redup(0.5), a._redup(0.5), a._redup(0.2), a._redup(0.2))
	a._tutup(dasar, Vector3.BACK, a._redup(0.95))
	a._tutup(PackedVector3Array([dasar[0] - Vector3(0, 0, 0.02), dasar[1] - Vector3(0, 0, 0.02), dasar[2] - Vector3(0, 0, 0.02), dasar[3] - Vector3(0, 0, 0.02), dasar[4] - Vector3(0, 0, 0.02), dasar[5] - Vector3(0, 0, 0.02)]), Vector3.FORWARD, a._redup(0.22))
	# Lis besi melintang, tanda salib, dan nomor laci di dasarnya.
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	for y: float in [0.4, -0.2, -0.56]:
		var l: float = lerpf(0.33, 0.21, clampf((0.24 - y) / 0.96, 0.0, 1.0)) if y < 0.24 else 0.28
		a.balok(o + Vector3(0, y * 0.94, 0.256), Vector3(l * 1.86, 0.045, 0.016))
		for s: float in [-1.0, 1.0]:
			a.batang(o + Vector3(l * 0.8 * s, y * 0.94, 0.25), o + Vector3(l * 0.8 * s, y * 0.94, 0.285), [[0.0, 0.018], [1.0, 0.01]], 5)
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(clampf(0.75 + p.x * 2.2, 0.51, 0.99), clampf(0.13 - (p.y - 0.32) * 2.6, 0.01, 0.24), 63.0)
	a.warna = Color(1, 1, 1, 0)
	a.balok(o + Vector3(0, 0.13, 0.258), Vector3(0.2, 0.09, 0.012))
	a.uv_khusus = Callable()


## Tutup peti. Gagangnya di titik nol, mukanya menghadap depan.
static func _tutup() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var o: Vector3 = Vector3(-0.1, -0.02, -0.12)
	var depan: PackedVector3Array = PackedVector3Array()
	var luar: PackedVector3Array = PackedVector3Array()
	var belakang: PackedVector3Array = PackedVector3Array()
	for v: Vector2 in TEPI:
		depan.append(o + Vector3(v.x * 0.86, v.y * 0.93, -0.045))
		luar.append(o + Vector3(v.x, v.y, -0.012))
		belakang.append(o + Vector3(v.x, v.y, 0.022))
	a.pakai(60, PETI, 1.8)
	a.sambung([depan, luar, belakang], [1.05, 0.9, 0.55])
	# Lis besi di tepi, salib besar, dan paku-pakunya.
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	for k: int in 6:
		var l: int = (k + 1) % 6
		var d: Vector3 = (luar[l] - luar[k]).normalized()
		a.balok((luar[k] + luar[l]) * 0.5 + Vector3(0, 0, 0.002), Vector3(0.03, luar[k].distance_to(luar[l]) + 0.02, 0.05), Basis(d.cross(Vector3.BACK), d, Vector3.BACK))
	a.pakai(Adonan.Sel.POLOS, Jasad.KUNINGAN)
	a.balok(o + Vector3(0, 0.02, -0.052), Vector3(0.06, 0.8, 0.026))
	a.balok(o + Vector3(0, 0.22, -0.053), Vector3(0.36, 0.06, 0.026))
	a.balok(o + Vector3(0, 0.22, -0.06), Vector3(0.1, 0.1, 0.03), Basis(Vector3.BACK, PI / 4.0))
	# Bekas tebasan dan percikan.
	a.pakai(Adonan.Sel.POLOS, Color(0.1, 0.05, 0.04, 0))
	for g: Array in [[Vector3(-0.17, 0.02, 0), Vector3(-0.04, 0.12, 0)], [Vector3(0.06, -0.2, 0), Vector3(0.17, -0.34, 0)], [Vector3(-0.15, -0.36, 0), Vector3(-0.03, -0.46, 0)], [Vector3(0.09, 0.44, 0), Vector3(0.2, 0.34, 0)]]:
		var p: Vector3 = o + (g[0] as Vector3) + Vector3(0, 0, -0.0465)
		var q: Vector3 = o + (g[1] as Vector3) + Vector3(0, 0, -0.0465)
		var x: Vector3 = (q - p).cross(Vector3.BACK).normalized() * 0.011
		a._tutup(PackedVector3Array([p, (p + q) * 0.5 + x, q, (p + q) * 0.5 - x]), Vector3.FORWARD, a.warna)
	# Pegangan di sisi dalam.
	a.pakai(18, Color(0.9, 0.7, 0.56, 0), 6.0)
	a.batang(Vector3(0, 0.16, 0.0), Vector3(0, -0.16, 0.0), [[0.0, 0.018], [0.5, 0.022], [1.0, 0.018]], 6)
	for y: float in [0.15, -0.15]:
		a.balok(Vector3(0, y, -0.05), Vector3(0.05, 0.034, 0.11))
	var sabuk: Array[Vector3] = [Vector3(-0.35, 0.36, -0.094), Vector3(-0.355, 0.31, -0.04), Vector3(-0.36, 0.2, -0.018), Vector3(-0.355, 0.09, -0.04), Vector3(-0.35, 0.04, -0.094)]
	for i: int in 4:
		var d: Vector3 = (sabuk[i + 1] - sabuk[i]).normalized()
		a.sambung([Adonan.cincin(sabuk[i], d, 0.007, 0.03, 4, Vector3.RIGHT), Adonan.cincin(sabuk[i + 1], d, 0.007, 0.03, 4, Vector3.RIGHT)], [0.9, 1.1])
	return a.jadi()


static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(17, 0.12, -0.2, Rect2(0, 0, 1, 1), Vector3.ZERO, 2.0)
	a.warna = KAFAN
	Jasad.badan(a, [[0.12, 0.158, 0.106, 0.11, 0.85], [0.06, 0.166, 0.112, 0.12, 1.05], [-0.02, 0.19, 0.124, 0.138, 0.95], [-0.09, 0.184, 0.118, 0.136, 1.0], [-0.17, 0.12, 0.09, 0.1, 0.5]], 10)
	a.uv_khusus = Callable()
	Jasad.gelang(a, 0.03, 0.186, 0.134, 0.055, Color(0.62, 0.44, 0.34, 0), 0.0, 18)
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	a.batang(Vector3(0, 0.03, -0.12), Vector3(0, 0.03, -0.158), [[0.0, 0.05], [0.7, 0.046], [1.0, 0.03]], 8)
	return a.jadi()


static func _kafan() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(clampf(0.5 + p.x * 2.0, 0.02, 0.98), clampf(0.05 - p.y * 1.4, 0.02, 0.98), 43.0)
	a.warna = Color(0.98, 0.92, 0.86, 0)
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.0, 0.12], [-0.2, 0.15], [-0.42, 0.16], [-0.6, 0.15]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 7:
			var x: float = (float(k) / 6.0 - 0.5) * 2.0
			q.append(Vector3(x * float(r[1]), float(r[0]) + (0.14 * float((k * 4) % 5) / 4.0 if float(r[0]) < -0.5 else 0.0), x * x * 0.05 + (0.016 if k % 2 else -0.016)))
		baris.append(q)
	Jasad.kain(a, baris, [0.8, 1.0, 1.0, 0.75], false, 0.012, Vector3(0, 0, 0.6))
	return a.jadi()


static func _rantai() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	_untai(a, [Vector3(0, 0, 0), Vector3(-0.02, -0.4, 0.0)] as Array[Vector3], 0.022)
	a.batang(Vector3(-0.02, -0.39, 0), Vector3(-0.02, -0.52, 0), [[0.0, 0.012], [0.3, 0.05], [0.9, 0.05], [1.0, 0.03]], 4)
	return a.jadi()


static func _lengan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.07, -0.4, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 2.0)
	a.warna = KULIT
	Jasad.lengan(a, s, 1.5, 0.35)
	a.uv_khusus = Callable()
	Jasad.gelang(a, -0.17, 0.082, 0.09, 0.05, KAFAN, 0.05, 17)
	Jasad.gelang(a, -0.22, 0.076, 0.084, 0.045, Color(0.9, 0.82, 0.7, 0), -0.06, 17)
	return a.jadi()


static func _hasta(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.05, -0.36, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 2.0)
	a.warna = KULIT
	Jasad.hasta(a, s, 1.42, 0.33)
	a.uv_khusus = Jasad.lilit(17, -0.1, -0.34, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 2.0)
	a.warna = KAFAN
	Jasad.badan(a, [[-0.1, 0.07, 0.068, 0.07, 0.7], [-0.13, 0.072, 0.07, 0.07, 1.1], [-0.2, 0.062, 0.062, 0.06, 0.9], [-0.27, 0.05, 0.054, 0.052, 1.1], [-0.33, 0.042, 0.05, 0.048, 0.8]], 8)
	a.uv_khusus = Callable()
	# Belenggu besi yang putus.
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	a.batang(Vector3(0, -0.255, 0), Vector3(0, -0.3, 0), [[0.0, 0.056], [0.15, 0.066], [0.85, 0.064], [1.0, 0.054]], 9, [0.8, 1.2, 1.0, 0.7])
	_untai(a, [Vector3(0.05 * s, -0.28, 0.03), Vector3(0.07 * s, -0.39, 0.05)] as Array[Vector3], 0.018)
	return a.jadi()


static func _tangan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(S_KULIT, Color(0.84, 0.86, 0.74, 0), 5.0)
	if s > 0.0:
		Jasad.kepal(a, s, 1.42)
	else:
		Jasad.tangan(a, s, 1.42, 0.8, 1.0)
	return a.jadi()


static func _paha(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(17, 0.05, -0.5, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 3.0)
	a.warna = KAFAN
	Jasad.paha(a, s, 1.2, 0.465)
	return a.jadi()


static func _betis(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.05, -0.5, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 2.0)
	a.warna = KULIT
	Jasad.betis(a, s, 1.2, 0.465)
	a.uv_khusus = Callable()
	for r: Array in [[-0.05, 0.068, 0.084, 0.06], [-0.11, 0.069, 0.086, -0.05], [-0.17, 0.067, 0.084, 0.07]]:
		Jasad.gelang(a, float(r[0]), float(r[1]), float(r[2]), 0.055, Color(1.0, 0.94, 0.84, 0) * (1.0 if float(r[3]) > 0.0 else 0.86), float(r[3]), 17, 0.012)
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	a.batang(Vector3(0, -0.4, 0.004), Vector3(0, -0.44, 0.004), [[0.0, 0.046], [0.2, 0.056], [0.8, 0.054], [1.0, 0.044]], 8, [0.8, 1.2, 1.0, 0.7])
	return a.jadi()


static func _telapak(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(S_KULIT, Color(0.84, 0.86, 0.74, 0), 5.0)
	Jasad.telapak(a, s, 1.3)
	return a.jadi()


# --- Gerak --------------------------------------------------------------------------------------

static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"datang":
			return _datang(u, t)
		"dorong":
			return _dorong(u, t)
		"hantam_peti":
			return _hantam(u, t)
		"limbung":
			return _limbung(t)
	return _jalan(u, t)


## Maju selangkah demi selangkah, tutup petinya menutup badan dari dagu sampai lutut.
static func _jalan(fase: float, t: float) -> Array[Vector3]:
	var ka: Vector3 = Jasad.langkah(fase, 0.22, 0.07)
	var ki: Vector3 = Jasad.langkah(fase + 0.5, 0.22, 0.07)
	var s: float = sin(fase * TAU)
	var n: float = sin(t * 1.7)
	return Jasad.pose({
		"pinggul": Vector3(s * 0.03, -0.1 + absf(s) * 0.018, 0), "pinggul_r": Vector3(4, 8, s * 4.0), "badan": Vector3(10 + n, 6, -s * 3.0), "kepala": Vector3(6, -4, n * 3.0), "lain": Vector3(0, 0.05, 0),
		"ka": Vector3(-0.12, -0.46, 0.4 + n * 0.01), "bilah": Vector3(-0.04, -1, 0.06), "ki": Vector3(0.02, -0.24, 0.475),
		"kaki_ka": Vector3(0.17, ka.x, ka.y), "kaki_ki": Vector3(-0.17, ki.x, ki.y), "telapak": Vector3(ka.z, ki.z, 0)})


static func _datang(u: float, t: float) -> Array[Vector3]:
	var tegak: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.02, 0), "pinggul_r": Vector3(0, 0, 0), "badan": Vector3(0, 0, 0), "kepala": Vector3(26, 0, 0),
		"ka": Vector3(-0.17, -0.4, 0.3), "bilah": Vector3(0, -1, 0), "ki": Vector3(0.1, -0.24, 0.3),
		"kaki_ka": Vector3(0.12, 0.075, 0), "kaki_ki": Vector3(-0.12, 0.075, 0)})
	var hentak: Array[Vector3] = Rangka.campur(_jalan(0.0, t), tegak, 0.3)
	return Gerak.deret([[0.0, tegak], [0.45, tegak], [0.8, hentak], [1.0, _jalan(0.0, t)]], u)


static func _limbung(t: float) -> Array[Vector3]:
	var n: float = sin(t * 5.0)
	return Jasad.pose({
		"pinggul": Vector3(0, -0.28, -0.16), "pinggul_r": Vector3(-10, -16, 0), "badan": Vector3(-22 + n * 4.0, -18, 8), "kepala": Vector3(-20, 0, 18 + n * 8.0), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(0.5, -0.24, 0.04), "bilah": Vector3(0.7, -0.8, 0.1), "ki": Vector3(-0.48, -0.06, 0.16),
		"kaki_ka": Vector3(0.22, 0.075, -0.36), "kaki_ki": Vector3(-0.2, 0.13, 0.28), "telapak": Vector3(0, -14, 0)})


## Menurunkan bahu, lalu menabrakkan tutup petinya dengan seluruh badan.
static func _dorong(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.32, -0.2), "pinggul_r": Vector3(6, 26, 0), "badan": Vector3(16, 20, 0), "kepala": Vector3(6, 0, 0), "lain": Vector3(0, 0.15, 0),
		"ka": Vector3(-0.02, -0.42, 0.24), "bilah": Vector3(-0.1, -1, 0.0), "ki": Vector3(0.0, -0.22, 0.32),
		"kaki_ka": Vector3(0.2, 0.075, -0.42), "kaki_ki": Vector3(-0.18, 0.075, 0.24)})
	var tabrak: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.28, 0.22), "pinggul_r": Vector3(18, -6, 0), "badan": Vector3(24, -8, 0), "kepala": Vector3(-8, 0, 0), "lain": Vector3(0, 0.75, 0),
		"ka": Vector3(-0.16, -0.36, 0.56), "bilah": Vector3(0, -1, 0.3), "ki": Vector3(0.06, -0.14, 0.56),
		"kaki_ka": Vector3(0.18, 0.13, -0.46), "kaki_ki": Vector3(-0.18, 0.075, 0.46), "telapak": Vector3(38, 0, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.75, siap], [1.0, siap], [1.4, tabrak], [2.0, tabrak], [3.0, _jalan(0.0, t)]], u)


## Tutup peti diangkat lurus ke atas dengan dua tangan, lalu dijatuhkan ke depan.
static func _hantam(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.06, -0.12), "pinggul_r": Vector3(-8, 0, 0), "badan": Vector3(-18, 0, 0), "kepala": Vector3(-4, 0, 0), "lain": Vector3(0, 0.5, 0),
		"ka": Vector3(-0.1, 0.58, 0.12), "bilah": Vector3(0, 1, -0.35), "ki": Vector3(0.12, 0.56, 0.14),
		"kaki_ka": Vector3(0.18, 0.075, -0.24), "kaki_ki": Vector3(-0.18, 0.075, 0.2)})
	var jatuh: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.4, 0.14), "pinggul_r": Vector3(22, 0, 0), "badan": Vector3(44, 0, 0), "kepala": Vector3(10, 0, 0), "lain": Vector3(0, 0.4, 0),
		"ka": Vector3(-0.1, -0.44, 0.48), "bilah": Vector3(0, -0.3, 1.0), "ki": Vector3(0.12, -0.42, 0.46),
		"kaki_ka": Vector3(0.2, 0.12, -0.34), "kaki_ki": Vector3(-0.2, 0.075, 0.42), "telapak": Vector3(30, 0, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.7, siap], [1.0, siap], [1.5, jatuh], [2.4, jatuh], [3.0, _jalan(0.0, t)]], u)
