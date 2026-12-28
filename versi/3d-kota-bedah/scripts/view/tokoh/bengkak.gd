extends RefCounted
## Si Bengkak: jasad yang terlalu lama direndam di bak pengawet. Perutnya sudah pernah
## dibuka dan dijahit lagi, dan sekarang jahitannya mulai lepas.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")
const Jasad := preload("res://versi/3d-kota-bedah/scripts/view/jasad.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 0.86, "paha_x": 0.17, "paha_y": -0.04, "paha": 0.37, "betis": 0.37, "mata_kaki": 0.08,
	"pinggang": 0.12, "bahu_x": 0.33, "bahu_y": 0.44, "leher": Vector3(0.0, 0.645, -0.17), "lengan": 0.33, "hasta": 0.31, "genggam": 0.1, "sentuh": 0.021,
}
const TINGGI: float = 1.76
const NYALA: float = 1.0
const PANJANG_SENJATA: float = 0.4
const PAPAN: Array = [["jalan", 0.3, 180.0], ["jalan", 0.55, 100.0], ["gebuk", 1.0, 200.0], ["gebuk", 1.5, 140.0], ["muntah", 0.9, 120.0], ["muntah", 1.3, 200.0], ["ledak", 0.9, 180.0], ["limbung", 0.0, 160.0]]

const KULIT: Color = Color(1.02, 1.04, 0.9, 0)
const BISUL: Color = Color(0.88, 0.74, 0.42, 0.14)
const EMPEDU: Color = Color(0.6, 0.85, 0.16, 0.6)


static func buat() -> Dictionary:
	return {
		"panggul": _panggul(), "dada": _dada(), "kepala": Rangka.besarkan(_kepala(), Vector3.ONE * 1.22), "rahang": Rangka.besarkan(_rahang(), Vector3.ONE * 1.22),
		"lengan_ka": _lengan(1.0), "lengan_ki": _lengan(-1.0), "hasta_ka": _hasta(1.0), "hasta_ki": _hasta(-1.0), "tangan_ka": _tangan(1.0), "tangan_ki": _tangan(-1.0),
		"paha_ka": _paha(1.0), "paha_ki": _paha(-1.0), "betis_ka": _betis(1.0), "betis_ki": _betis(-1.0), "telapak_ka": _telapak(1.0), "telapak_ki": _telapak(-1.0),
		"pedang": _label(), "cawat": _cawat(),
	}


static func gantung() -> Dictionary:
	return {"cawat": {"pada": "panggul", "di": Vector3(0, -0.06, -0.2), "ikut": 0.2, "ayun": 0.7}}


## Kulit hijau lebam dari gambar spesimen, dililitkan.
static func _kulit(atas: float, bawah: float, tegak: float = 1.0, kotak: Rect2 = Rect2(0.0, 0.0, 0.49, 0.49)) -> Callable:
	return Jasad.lilit(42, atas, bawah, kotak, Vector3.ZERO, 1.0, tegak)


static func _muka() -> Dictionary:
	return {
		"sel": 33, "warna": Color(0.92, 1.0, 0.8, 0), "skala": 5.0, "mata": Color(1.0, 0.95, 0.75, 0.85), "mata_r": 0.0125, "manik": 0.34, "soket": Color(0.3, 0.12, 0.2, 0), "dalam": 0.018,
		"gigi": 6, "panjang_gigi": 0.015, "hidung": 0.75, "ompong": [2, 104], "gusi": Color(0.34, 0.2, 0.26, 0),
		# Pipi dan rahang membengkak, dahinya tetap sempit.
		"ubah": func(p: Vector3) -> Vector3:
			var u: float = clampf((0.07 - p.y) / 0.12, 0.0, 1.0)
			return Vector3(p.x * lerpf(0.96, 1.5, u), p.y * 0.96, p.z * lerpf(1.0, 1.12, u) if p.z < 0.0 else p.z)}


static func _kepala() -> ArrayMesh:
	var a: Adonan = Jasad.kepala(_muka())
	# Rambut basah yang tinggal beberapa helai.
	a.pakai(Adonan.Sel.POLOS, Color(0.14, 0.13, 0.1, 0))
	for h: Array in [[40.0, 0.12], [64.0, 0.18], [96.0, 0.15], [140.0, 0.2], [180.0, 0.17], [218.0, 0.21], [262.0, 0.14], [300.0, 0.19], [326.0, 0.1]]:
		var s: float = deg_to_rad(float(h[0]))
		var d: Vector3 = Vector3(sin(s), 0, -cos(s))
		a.sambung([Adonan.cincin(Vector3(d.x * 0.03, 0.166, d.z * 0.034 + 0.01), Vector3.UP, 0.014, 0.006, 4, d), Adonan.cincin(Vector3(d.x * 0.08, 0.11, d.z * 0.09 + 0.004), Vector3.UP, 0.014, 0.006, 4, d), Adonan.cincin(Vector3(d.x * 0.094, 0.11 - float(h[1]) * 0.6, d.z * 0.108), Vector3.UP, 0.01, 0.005, 4, d), Adonan.cincin(Vector3(d.x * 0.1, 0.11 - float(h[1]), d.z * 0.11), Vector3.UP, 0.002, 0.002, 4, d)], [0.9, 1.3, 1.0, 0.8])
	for s: float in [-1.0, 1.0]:
		a.pakai(33, Color(0.86, 0.92, 0.74, 0), 5.0)
		a.pelat(PackedVector3Array([Vector3(0.082 * s, 0.03, -0.004), Vector3(0.102 * s, 0.04, 0.014), Vector3(0.106 * s, 0.01, 0.024), Vector3(0.1 * s, -0.022, 0.008)]), Vector3(0.008, 0, 0))
	_bisul(a, Vector3(0.062, 0.105, -0.05), Vector3(0.7, 0.4, -0.6), 0.02)
	_bisul(a, Vector3(-0.096, -0.02, -0.05), Vector3(-1, 0, -0.5), 0.017)
	return a.jadi()


static func _rahang() -> ArrayMesh:
	var a: Adonan = Jasad.rahang(_muka())
	# Cairan bak pengawet yang terus menetes dari mulutnya.
	a.pakai(Adonan.Sel.POLOS, EMPEDU)
	a._tutup(PackedVector3Array([Vector3(-0.05, -0.042, -0.09), Vector3(0.05, -0.042, -0.09), Vector3(0.056, -0.05, -0.02), Vector3(-0.056, -0.05, -0.02)]), Vector3.UP, a.warna)
	for t: Array in [[-0.038, 0.06, 0.009], [-0.024, 0.15, 0.012], [-0.002, 0.045, 0.008], [0.019, 0.1, 0.01], [0.034, 0.03, 0.007]]:
		var x: float = t[0]
		var l: float = t[1]
		var r: float = t[2]
		a.sambung([Adonan.cincin(Vector3(x, -0.034, -0.104), Vector3.UP, r, 0.005, 5), Adonan.cincin(Vector3(x * 0.97, -0.034 - l * 0.35, -0.112), Vector3.UP, r * 0.5, 0.0045, 5), Adonan.cincin(Vector3(x * 0.95, -0.034 - l * 0.8, -0.11), Vector3.UP, r * 0.3, 0.003, 5), Adonan.cincin(Vector3(x * 0.95, -0.034 - l * 0.92, -0.11), Vector3.UP, r * 0.55, 0.005, 5), Adonan.cincin(Vector3(x * 0.95, -0.034 - l, -0.11), Vector3.UP, 0.001, 0.001, 5)], [1.0, 0.8, 0.9, 1.25, 1.0])
	return a.jadi()


## Bisul: pangkalnya merah, ujungnya kuning dan menyala dari dalam.
static func _bisul(a: Adonan, p: Vector3, n: Vector3, r: float) -> void:
	n = n.normalized()
	var f: float = absf(sin(p.x * 91.0 + p.y * 57.0 + p.z * 33.0))
	r *= 0.85 + 0.35 * f
	a.pakai(33, Color(0.78, 0.42, 0.4, 0), 6.0)
	a.sambung([Adonan.cincin(p - n * r * 0.4, n, r * 1.75, r * 1.75, 7), Adonan.cincin(p + n * r * 0.26, n, r * 1.14, r * 1.14, 7)], [0.85, 0.95], false)
	a.pakai(Adonan.Sel.POLOS, BISUL)
	if f < 0.4:
		# Yang ini sudah pecah: tinggal lubang, dan isinya mengalir ke bawah.
		a._tutup(Adonan.cincin(p + n * r * 0.2, n, r * 1.05, r * 1.05, 7), n, Color(0.26, 0.05, 0.07, 0))
		var x: Vector3 = n.cross(Vector3.UP).normalized() * r * 0.42
		var o: Vector3 = p + n * r * 0.3
		a.segitiga(o - x, o + x, o - Vector3(0, r * 3.4, 0) - n * r * 0.12, n)
		return
	a.sambung([Adonan.cincin(p + n * r * 0.24, n, r * 1.14, r * 1.14, 7), Adonan.cincin(p + n * r * 0.62, n, r * 0.8, r * 0.8, 7), Adonan.cincin(p + n * r * 0.82, n, r * 0.28, r * 0.28, 7)], [0.6, 0.95, 1.2])


static func _irisan() -> Array:
	return [[-0.27, 0.12, 0.13, 0.05, 0.35, 0.0, -0.17], [-0.235, 0.2, 0.24, 0.12, 0.6, 0.0, -0.11], [-0.15, 0.28, 0.345, 0.2, 0.86, 0.0, -0.05], [-0.04, 0.33, 0.4, 0.23, 1.0, 0.0, -0.035], [0.11, 0.34, 0.4, 0.23, 1.05, 0.0, -0.03], [0.22, 0.315, 0.335, 0.225, 1.0, 0.0, -0.02], [0.32, 0.3, 0.25, 0.22, 0.96, 0.0, -0.01], [0.42, 0.275, 0.19, 0.2, 1.0, 0.0, 0.0], [0.49, 0.205, 0.165, 0.18, 0.95, 0.0, -0.03], [0.55, 0.14, 0.125, 0.14, 0.8, 0.0, -0.07], [0.6, 0.11, 0.1, 0.12, 0.6, 0.0, -0.1]]


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var b: Array = _irisan()
	# Muka perutnya memakai gambar dada terbuka berjahit, sisanya kulit lebam.
	var samping: Callable = _kulit(0.56, -0.17, 1.0)
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3:
		if n.z < -0.55 and p.z < -0.12:
			return Vector3(clampf(0.5 + p.x * 1.46, 0.01, 0.99), clampf(0.5 - (p.y - 0.13) * 1.46, 0.01, 0.99), 44.0)
		return samping.call(p, n)
	a.warna = KULIT
	Jasad.badan(a, b, 14)
	a.uv_khusus = Callable()
	# Jahitan besar yang mulai lepas; isi perutnya menyembul di dua tempat.
	var garis: Array[Vector3] = []
	for y: float in [0.43, 0.33, 0.22, 0.11, 0.0, -0.09]:
		garis.append(Jasad.di(b, y, 7.0 * sin(y * 9.0), 0.004))
	Jasad.jahit(a, garis, Vector3(0, 0.1, -1), 0.05, 0.04)
	Jasad.luka(a, Jasad.di(b, 0.11, 2.0, 0.0), Vector3(0, 0, -1), Vector3(0.12, 1, 0), 0.17, 0.08, 0.16)
	a.pakai(38, Color(1.05, 0.74, 0.7, 0), 7.0)
	for i: int in 4:
		var y: float = 0.155 - 0.036 * float(i)
		var o: Vector3 = Jasad.di(b, y, 2.0, 0.006)
		a.batang(o + Vector3(-0.03, 0.01, 0), o + Vector3(0.03, -0.01, 0), [[0.0, 0.012], [0.3, 0.024], [0.7, 0.024], [1.0, 0.012]], 6, [0.7, 1.1, 1.0, 0.7])
	# Dagu berlipat yang melorot ke dada, lalu lemak di pinggang.
	a.pakai(33, Color(0.88, 0.97, 0.77, 0), 5.0)
	for d: Array in [[Vector3(0.16, 0.55, -0.05), Vector3(0.12, 0.485, -0.185), Vector3(0.0, 0.44, -0.215), 0.044], [Vector3(0.22, 0.5, -0.03), Vector3(0.155, 0.43, -0.165), Vector3(0.012, 0.38, -0.2), 0.04]]:
		for s: float in [-1.0, 1.0]:
			var p: Array[Vector3] = [d[0], d[1], d[2]]
			for i: int in 2:
				p[i].x *= s
			a.batang(p[0], p[1], [[0.0, float(d[3]) * 0.5], [0.5, float(d[3]) * 0.95], [1.0, float(d[3])]], 10, [0.7, 1.0, 1.05])
			a.batang(p[1], p[2], [[0.0, float(d[3])], [0.6, float(d[3]) * 1.12], [1.0, float(d[3]) * 1.02]], 10, [1.05, 1.0, 0.92])
	a.uv_khusus = samping
	a.warna = KULIT
	for s: float in [-1.0, 1.0]:
		# Daging bahu yang menyambung leher ke lengan.
		a.batang(Vector3(0.1 * s, 0.5, 0.0), Vector3(0.36 * s, 0.415, 0.0), [[0.0, 0.07], [0.4, 0.105], [0.8, 0.112], [1.0, 0.08]], 8, [0.9, 1.05, 1.0, 0.8])
		for y: float in [0.05, 0.16]:
			a.batang(Jasad.di(b, y, 80.0 * s, -0.03), Jasad.di(b, y - 0.01, 152.0 * s, -0.03), [[0.0, 0.02], [0.4, 0.052], [0.8, 0.046], [1.0, 0.02]], 7, [0.8, 1.08, 1.0, 0.8])
	a.uv_khusus = Callable()
	for v: Array in [[0.02, 44.0, 0.046], [0.1, 51.0, 0.027], [-0.05, 36.0, 0.03], [0.04, 60.0, 0.02], [0.38, -36.0, 0.03], [0.33, -47.0, 0.019], [0.4, -50.0, 0.016], [0.3, 150.0, 0.05], [0.37, 164.0, 0.03], [0.24, 160.0, 0.024], [0.32, 136.0, 0.026], [0.16, -112.0, 0.036], [0.22, -120.0, 0.02]]:
		var p: Vector3 = Jasad.di(b, float(v[0]), float(v[1]), -0.004)
		_bisul(a, p, Vector3(p.x, 0, p.z), float(v[2]))
	# Selang bak pengawet yang masih tertancap di punggung.
	a.pakai(Adonan.Sel.POLOS, Jasad.KUNINGAN)
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0.08 * s, 0.38, 0.16), Vector3(0.1 * s, 0.42, 0.26), [[0.0, 0.034], [0.5, 0.034], [0.51, 0.026], [1.0, 0.026]], 7)
	a.pakai(Adonan.Sel.POLOS, Color(0.36, 0.17, 0.12, 0))
	var selang: Array[Vector3] = [Vector3(0.1, 0.42, 0.25), Vector3(0.13, 0.47, 0.34), Vector3(0.16, 0.38, 0.4), Vector3(0.15, 0.2, 0.37), Vector3(0.1, 0.02, 0.34)]
	for i: int in 4:
		a.batang(selang[i], selang[i + 1], [[0.0, 0.02], [1.0, 0.02]], 6, [0.8, 1.15])
	a.pakai(Adonan.Sel.POLOS, EMPEDU)
	a.batang(Vector3(0.1, 0.03, 0.34), Vector3(0.094, -0.09, 0.34), [[0.0, 0.016], [0.6, 0.009], [0.9, 0.013], [1.0, 0.003]], 5)
	return a.jadi()


static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _kulit(0.12, -0.22)
	a.warna = KULIT
	Jasad.badan(a, [[0.1, 0.25, 0.26, 0.2, 0.7], [0.0, 0.27, 0.24, 0.23, 0.95], [-0.09, 0.265, 0.2, 0.23, 0.95], [-0.18, 0.2, 0.15, 0.18, 0.6]], 12)
	a.uv_khusus = Callable()
	a.pakai(43, Color(1.05, 1.0, 0.94, 0), 4.0)
	Jasad.badan(a, [[-0.02, 0.283, 0.25, 0.245, 1.0], [-0.05, 0.296, 0.25, 0.255, 0.85], [-0.08, 0.284, 0.226, 0.246, 1.1], [-0.13, 0.27, 0.2, 0.236, 0.9], [-0.19, 0.22, 0.165, 0.2, 0.6]], 12, false)
	a.pakai(Adonan.Sel.POLOS, Jasad.TALI)
	Jasad.badan(a, [[-0.03, 0.29, 0.25, 0.25, 0.7], [-0.048, 0.3, 0.256, 0.26, 1.2], [-0.066, 0.288, 0.24, 0.25, 0.7]], 12, false)
	return a.jadi()


static func _cawat() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(clampf(0.5 + p.x * 1.9, 0.02, 0.98), clampf(0.1 - p.y * 2.0, 0.02, 0.98), 43.0)
	a.warna = Color(1.05, 1.0, 0.94, 0)
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.0, 0.17], [-0.13, 0.19], [-0.26, 0.19], [-0.37, 0.17]]:
		var q: PackedVector3Array = PackedVector3Array()
		for k: int in 8:
			var x: float = (float(k) / 7.0 - 0.5) * 2.0
			q.append(Vector3(x * float(r[1]), float(r[0]) + (0.06 * float((k * 5) % 4) / 3.0 if float(r[0]) < -0.3 else 0.0), x * x * 0.05 + (0.014 if k % 2 else -0.014) * (-float(r[0]) * 5.0)))
		baris.append(q)
	Jasad.kain(a, baris, [0.8, 1.0, 1.0, 0.75], false, 0.012, Vector3(0, 0, 0.6))
	return a.jadi()


static func _lengan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _kulit(0.09, -0.4, 2.0)
	a.warna = KULIT
	Jasad.badan(a, [[0.105, 0.074, 0.078, 0.084, 0.85, -0.05 * s], [0.05, 0.114, 0.114, 0.118, 1.0, -0.02 * s], [-0.04, 0.12, 0.122, 0.12, 1.06], [-0.14, 0.108, 0.116, 0.112, 1.0], [-0.24, 0.092, 0.096, 0.1, 0.92], [-0.32, 0.08, 0.08, 0.088, 0.8], [-0.36, 0.05, 0.05, 0.056, 0.55]], 9)
	a.uv_khusus = Callable()
	_bisul(a, Vector3(0.11 * s, -0.09, -0.03), Vector3(s, 0, -0.3), 0.026)
	if s > 0.0:
		_bisul(a, Vector3(0.05, -0.17, 0.1), Vector3(0.4, 0, 1), 0.03)
	return a.jadi()


static func _hasta(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _kulit(0.05, -0.34, 2.0)
	a.warna = KULIT
	Jasad.badan(a, [[0.05, 0.05, 0.046, 0.06, 0.7], [0.0, 0.086, 0.08, 0.094, 0.95], [-0.08, 0.1, 0.098, 0.1, 1.05], [-0.17, 0.09, 0.09, 0.09, 1.0], [-0.25, 0.064, 0.066, 0.066, 0.9], [-0.29, 0.05, 0.056, 0.056, 0.7], [-0.33, 0.04, 0.048, 0.048, 0.6]], 9)
	a.uv_khusus = Callable()
	# Tali yang mencekik pergelangannya, bekas diikat ke bak.
	a.pakai(Adonan.Sel.POLOS, Jasad.TALI)
	for y: float in [-0.262, -0.282]:
		a.batang(Vector3(0, y + 0.01, 0), Vector3(0, y - 0.01, 0), [[0.0, 0.056], [0.5, 0.067], [1.0, 0.056]], 9, [0.7, 1.2, 0.7])
	if s < 0.0:
		_bisul(a, Vector3(-0.09, -0.1, 0.02), Vector3(-1, 0, 0.2), 0.03)
	return a.jadi()


static func _tangan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(33, Color(0.8, 0.9, 0.7, 0), 5.0)
	Jasad.tangan(a, s, 1.5, 0.38, 1.35, 0.012, 0.78)
	return a.jadi()


static func _paha(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _kulit(0.05, -0.42, 2.0)
	a.warna = KULIT
	Jasad.badan(a, [[0.06, 0.1, 0.1, 0.11, 0.7], [0.0, 0.142, 0.15, 0.156, 0.9], [-0.12, 0.146, 0.156, 0.15, 1.02, 0.006 * s], [-0.25, 0.12, 0.132, 0.12, 1.0], [-0.34, 0.1, 0.108, 0.1, 0.9], [-0.4, 0.07, 0.076, 0.07, 0.6]], 10)
	return a.jadi()


static func _betis(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _kulit(0.05, -0.42, 2.0)
	a.warna = KULIT
	Jasad.badan(a, [[0.05, 0.066, 0.07, 0.06, 0.7], [0.0, 0.096, 0.104, 0.09, 1.0], [-0.1, 0.1, 0.092, 0.114, 1.04, 0.003 * s], [-0.22, 0.09, 0.086, 0.1, 1.0], [-0.31, 0.084, 0.084, 0.088, 0.95], [-0.36, 0.07, 0.072, 0.074, 0.8], [-0.41, 0.05, 0.056, 0.06, 0.6]], 10)
	a.uv_khusus = Callable()
	_bisul(a, Vector3(0.082 * s, -0.17, -0.05), Vector3(s, 0, -0.5), 0.026)
	if s > 0.0:
		Jasad.gelang(a, -0.25, 0.092, 0.098, 0.05, Color(0.86, 0.72, 0.58, 0), 0.06, 17)
		Jasad.gelang(a, -0.2, 0.096, 0.104, 0.045, Color(0.92, 0.78, 0.64, 0), -0.08, 17)
	return a.jadi()


static func _telapak(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(33, Color(0.8, 0.9, 0.7, 0), 5.0)
	Jasad.telapak(a, s, 1.5)
	return a.jadi()


## Tidak bersenjata: yang dipegangnya label nomor dari mejanya sendiri.
static func _label() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Jasad.TALI)
	a.batang(Vector3(0, 0.0, 0), Vector3(0, -0.09, 0), [[0.0, 0.005], [1.0, 0.005]], 4)
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3: return Vector3(clampf(0.845 + p.x * (2.2 if n.z > 0.0 else -2.2), 0.7, 0.99), clampf(0.76 + (-0.09 - p.y) * 1.8, 0.76, 0.99), 45.0)
	a.warna = Color(1.1, 1.05, 0.95, 0)
	a.balok(Vector3(0, -0.15, 0), Vector3(0.12, 0.12, 0.008))
	return a.jadi()


# --- Gerak --------------------------------------------------------------------------------------

static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"datang":
			return _datang(u, t)
		"gebuk":
			return _gebuk(u, t)
		"muntah":
			return _muntah(u, t)
		"ledak":
			return _ledak(u, t)
		"limbung":
			return _limbung(t)
	return _jalan(u, t)


## Terhuyung dari satu kaki ke kaki lain, perutnya tertinggal di belakang geraknya.
static func _jalan(fase: float, t: float) -> Array[Vector3]:
	var ka: Vector3 = Jasad.langkah(fase, 0.19, 0.07, 0.08)
	var ki: Vector3 = Jasad.langkah(fase + 0.5, 0.19, 0.07, 0.08)
	var s: float = sin(fase * TAU)
	var c: float = cos(fase * TAU)
	var n: float = sin(t * 2.0)
	return Jasad.pose({
		"pinggul": Vector3(-s * 0.06, -0.05 + absf(s) * 0.02, 0.0), "pinggul_r": Vector3(-4, c * 7.0, s * 7.0), "badan": Vector3(4 + n * 1.5, -c * 8.0, -s * 5.0), "kepala": Vector3(12, n * 6.0, -s * 6.0), "lain": Vector3(0, 0.3 + n * 0.08, 0),
		"ka": Vector3(0.3, -0.42, 0.16 - c * 0.1), "bilah": Vector3(0, -1, 0.1), "ki": Vector3(-0.3, -0.42, 0.16 + c * 0.1),
		"kaki_ka": Vector3(0.2, ka.x, ka.y), "kaki_ki": Vector3(-0.2, ki.x, ki.y), "telapak": Vector3(ka.z * 0.6, ki.z * 0.6, 0)})


static func _datang(u: float, t: float) -> Array[Vector3]:
	var duduk: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.6, -0.1), "pinggul_r": Vector3(-14, 0, 0), "badan": Vector3(10, 0, 6), "kepala": Vector3(56, 0, 14),
		"ka": Vector3(0.26, -0.54, 0.1), "bilah": Vector3(0, -1, 0.1), "ki": Vector3(-0.26, -0.54, 0.14),
		"kaki_ka": Vector3(0.3, 0.09, 0.5), "kaki_ki": Vector3(-0.28, 0.09, 0.46), "telapak": Vector3(-50, -50, 0)})
	var bangun: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.36, -0.06), "pinggul_r": Vector3(16, 0, 0), "badan": Vector3(26, 0, 0), "kepala": Vector3(10, 0, 0), "lain": Vector3(0, 0.5, 0),
		"ka": Vector3(0.24, -0.48, 0.36), "bilah": Vector3(0, -1, 0.1), "ki": Vector3(-0.24, -0.48, 0.36),
		"kaki_ka": Vector3(0.26, 0.08, 0.14), "kaki_ki": Vector3(-0.26, 0.08, 0.1)})
	return Gerak.deret([[0.0, duduk], [0.25, duduk], [0.65, bangun], [1.0, _jalan(0.0, t)]], u)


static func _limbung(t: float) -> Array[Vector3]:
	var n: float = sin(t * 5.0)
	return Jasad.pose({
		"pinggul": Vector3(0.04, -0.16, -0.12), "pinggul_r": Vector3(-12, 10, 6), "badan": Vector3(-18 + n * 4.0, 8, 8), "kepala": Vector3(-16, 0, 22 + n * 8.0), "lain": Vector3(0, 0.7, 0),
		"ka": Vector3(0.5, -0.1, 0.0), "bilah": Vector3(0, -1, 0), "ki": Vector3(-0.3, -0.36, 0.34),
		"kaki_ka": Vector3(0.26, 0.12, 0.2), "kaki_ki": Vector3(-0.24, 0.08, -0.26), "telapak": Vector3(-14, 8, 0)})


## Menarik badan ke belakang, lalu menghantamkan perut dan kedua lengannya.
static func _gebuk(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.12, -0.16), "pinggul_r": Vector3(-10, 0, 0), "badan": Vector3(-26, 0, 0), "kepala": Vector3(-6, 0, 0), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(0.36, 0.46, -0.1), "bilah": Vector3(0, 1, 0), "ki": Vector3(-0.36, 0.46, -0.1),
		"kaki_ka": Vector3(0.22, 0.08, -0.2), "kaki_ki": Vector3(-0.22, 0.08, 0.2)})
	var hantam: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.26, 0.16), "pinggul_r": Vector3(22, 0, 0), "badan": Vector3(40, 0, 0), "kepala": Vector3(4, 0, 0), "lain": Vector3(0, 0.5, 0),
		"ka": Vector3(-0.06, -0.3, 0.52), "bilah": Vector3(0, -1, 0.3), "ki": Vector3(0.06, -0.3, 0.52),
		"kaki_ka": Vector3(0.22, 0.12, -0.3), "kaki_ki": Vector3(-0.22, 0.08, 0.36), "telapak": Vector3(26, 0, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.75, siap], [1.0, siap], [1.5, hantam], [2.4, hantam], [3.0, _jalan(0.0, t)]], u)


static func _muntah(u: float, t: float) -> Array[Vector3]:
	var g: float = sin(t * 22.0)
	var mual: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.14, -0.14), "pinggul_r": Vector3(-8, 0, 0), "badan": Vector3(-22 + g * 1.5, 0, 0), "kepala": Vector3(-36, 0, g * 3.0), "lain": Vector3(0, 0.15, 0),
		"ka": Vector3(-0.06, -0.3, 0.42), "bilah": Vector3(0, -1, 0), "ki": Vector3(0.06, -0.34, 0.42),
		"kaki_ka": Vector3(0.24, 0.08, -0.1), "kaki_ki": Vector3(-0.24, 0.08, 0.14)})
	var buang: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.2, 0.1), "pinggul_r": Vector3(12, 0, 0), "badan": Vector3(26, 0, 0), "kepala": Vector3(-6, 0, 0), "lain": Vector3(0, 1.0, 0),
		"ka": Vector3(0.34, -0.34, -0.1), "bilah": Vector3(0, -1, 0), "ki": Vector3(-0.34, -0.34, -0.1),
		"kaki_ka": Vector3(0.24, 0.08, -0.14), "kaki_ki": Vector3(-0.24, 0.08, 0.24)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.5, mual], [0.92, mual], [1.1, buang], [2.0, buang], [3.0, _jalan(0.0, t)]], u)


## Memeluk perutnya yang membesar; makin lama makin gemetar.
static func _ledak(u: float, t: float) -> Array[Vector3]:
	var g: float = sin(t * 34.0) * clampf(u, 0.0, 1.0)
	var tahan: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(g * 0.02, -0.16, 0), "pinggul_r": Vector3(-4, 0, g * 3.0), "badan": Vector3(-14 + g * 3.0, 0, g * 4.0), "kepala": Vector3(-34, 0, g * 9.0), "lain": Vector3(0, 0.95, 0),
		"ka": Vector3(-0.02, -0.34, 0.5), "bilah": Vector3(0, -1, 0), "ki": Vector3(0.02, -0.26, 0.5),
		"kaki_ka": Vector3(0.28, 0.08, -0.04), "kaki_ki": Vector3(-0.28, 0.08, 0.08)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.2, tahan], [3.0, tahan]], u)
