extends RefCounted
## Mayat pelajaran untuk meja, laci, gerobak, dan liang: kulit pucat polos, dada dijahit lagi
## bentuk Y, nomor di jempol kaki. Dilihat dari jauh ia harus langsung terbaca sebagai orang,
## jadi warnanya sedikit dan jarinya sederhana.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Jasad := preload("res://versi/3d-kota-bedah/scripts/view/jasad.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 0.95, "paha_x": 0.09, "paha_y": -0.03, "paha": 0.43, "betis": 0.43, "mata_kaki": 0.075,
	"pinggang": 0.09, "bahu_x": 0.2, "bahu_y": 0.38, "leher": Vector3(0.0, 0.56, -0.045), "lengan": 0.3, "hasta": 0.28, "genggam": 0.085,
}
const S_KULIT: int = 33
const KULIT: Color = Color(0.82, 0.87, 0.78, 0)
## Darah yang turun ke ujung badan sesudah mati membuat tangan dan kakinya lebam.
const LEBAM: Color = Color(0.68, 0.66, 0.72, 0)
const SAYAT: Color = Color(0.3, 0.06, 0.07, 0)


static func buat() -> Dictionary:
	var isi: Dictionary = {"panggul": _panggul(), "dada": _dada(), "kepala": _kepala(), "rahang": Jasad.rahang(_muka()).jadi()}
	for s: float in [-1.0, 1.0]:
		var n: String = "_ka" if s > 0.0 else "_ki"
		isi["lengan" + n] = _ruas(func(a: Adonan) -> void: Jasad.lengan(a, s, 1.02, 0.3), KULIT)
		isi["hasta" + n] = _ruas(func(a: Adonan) -> void: Jasad.hasta(a, s, 1.0, 0.28), KULIT.lerp(LEBAM, 0.4))
		isi["paha" + n] = _ruas(func(a: Adonan) -> void: Jasad.paha(a, s, 1.0, 0.43), KULIT)
		isi["betis" + n] = _ruas(func(a: Adonan) -> void: Jasad.betis(a, s, 1.0, 0.43), KULIT.lerp(LEBAM, 0.35))
		isi["tangan" + n] = _tangan(s)
		isi["telapak" + n] = _telapak(s)
	return isi


static func _ruas(isi: Callable, w: Color) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(S_KULIT, w, 2.0)
	isi.call(a)
	return a.jadi()


static func _muka() -> Dictionary:
	return {
		"sel": S_KULIT, "warna": Color(0.9, 0.93, 0.85, 0), "skala": 2.6, "mata": Color(0.74, 0.77, 0.74, 0), "mata_r": 0.0125, "manik": 0.0,
		"soket": Color(0.26, 0.17, 0.22, 0), "dalam": 0.013, "gigi": 6, "panjang_gigi": 0.013, "hidung": 1.0, "gusi": Color(0.3, 0.16, 0.2, 0)}


static func _kepala() -> ArrayMesh:
	var a: Adonan = Jasad.kepala(_muka())
	# Rambut pendek, dengan bekas gergaji melingkar di batoknya.
	a.pakai(Adonan.Sel.POLOS, Color(0.17, 0.13, 0.11, 0))
	a.sambung([Adonan.cincin(Vector3(0, 0.082, 0.022), Vector3(0, 1, 0.34), 0.084, 0.092, 10), Adonan.cincin(Vector3(0, 0.128, 0.018), Vector3(0, 1, 0.24), 0.076, 0.084, 10), Adonan.cincin(Vector3(0, 0.166, 0.012), Vector3.UP, 0.044, 0.05, 10)], [0.7, 1.1, 1.2])
	return a.jadi()


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var b: Array = Jasad.irisan_dada(1.0, 0.94)
	a.pakai(S_KULIT, KULIT, 2.0)
	Jasad.badan(a, b, 12)
	# Sayatan pelajaran: dari kedua bahu ke tulang dada, lalu lurus ke perut.
	var tengah: Vector3 = Jasad.di(b, 0.27, 0.0, 0.003)
	var garis: Array = [[Jasad.di(b, 0.42, 44.0, 0.003), Jasad.di(b, 0.345, 24.0, 0.003), tengah], [Jasad.di(b, 0.42, -44.0, 0.003), Jasad.di(b, 0.345, -24.0, 0.003), tengah], [tengah, Jasad.di(b, 0.13, 0.0, 0.003), Jasad.di(b, -0.06, 0.0, 0.003)]]
	for g: Array in garis:
		var titik: Array[Vector3] = []
		titik.assign(g)
		a.pakai(Adonan.Sel.POLOS, SAYAT)
		for i: int in 2:
			a.batang(titik[i], titik[i + 1], [[0.0, 0.011], [1.0, 0.011]], 4)
		Jasad.jahit(a, titik, Vector3(0, 0, -1), 0.05, 0.034)
	return a.jadi()


static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(S_KULIT, KULIT, 2.0)
	Jasad.badan(a, [[0.11, 0.115, 0.078, 0.084, 0.9], [0.04, 0.13, 0.086, 0.094, 1.0], [-0.04, 0.148, 0.094, 0.108, 0.95], [-0.13, 0.09, 0.07, 0.08, 0.6]], 10)
	# Kain penutup yang dililitkan sebelum pelajaran dimulai.
	a.pakai(54, Color(0.95, 0.9, 0.8, 0), 2.6)
	Jasad.rok(a, [[0.03, 0.15, 0.108, 0.8], [-0.02, 0.166, 0.124, 1.1], [-0.12, 0.178, 0.136, 1.0], [-0.24, 0.186, 0.142, 0.8]], 0.0, 360.0, 12, 0.05, 0.05)
	return a.jadi()


static func _tangan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(S_KULIT, LEBAM, 3.0)
	Jasad.badan(a, [[0.02, 0.02, 0.026, 0.026, 0.8], [-0.05, 0.018, 0.042, 0.04, 1.05], [-0.095, 0.013, 0.04, 0.04, 0.95]], 6)
	for i: int in 4:
		var z: float = -0.031 + 0.021 * float(i)
		a.batang(Vector3(0, -0.088, z), Vector3(-0.03 * s, -0.168 - 0.012 * float(i % 3), z * 1.1), [[0.0, 0.0105], [0.5, 0.0105], [1.0, 0.007]], 4, [0.8, 1.05, 1.0])
	a.batang(Vector3(-0.004 * s, -0.03, -0.028), Vector3(-0.024 * s, -0.1, -0.066), [[0.0, 0.012], [0.5, 0.012], [1.0, 0.008]], 4, [0.8, 1.05, 1.0])
	return a.jadi()


static func _telapak(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(S_KULIT, LEBAM, 3.0)
	Jasad.telapak(a, s, 1.02)
	if s > 0.0:
		# Nomor mayat diikat di jempolnya.
		a.pakai(Adonan.Sel.POLOS, Color(0.9, 0.84, 0.66, 0))
		a.balok(Vector3(-0.03, -0.02, -0.2), Vector3(0.056, 0.09, 0.006), Basis(Vector3.BACK, 0.2))
		a.pakai(Adonan.Sel.POLOS, Color(0.16, 0.1, 0.08, 0))
		for i: int in 2:
			a.balok(Vector3(-0.03, -0.012 - 0.022 * float(i), -0.2045), Vector3(0.036, 0.008, 0.002), Basis(Vector3.BACK, 0.2))
	return a.jadi()
