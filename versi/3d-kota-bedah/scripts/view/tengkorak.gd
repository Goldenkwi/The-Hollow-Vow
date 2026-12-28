extends RefCounted
## Tengkorak manusia biasa: batok kepala, rongga mata yang benar-benar berlubang,
## tulang pipi, dan rahang terpisah. Titik nol di pangkal leher, depan -Z, dalam meter.
## Bentuknya mengikuti gambar anatomi di build/review/1-referensi/karakter/anatomi.
## Jangan ditambahi hiasan: pemilik proyek menolak kepala yang ada tempelannya.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")

const SKALA: float = 1.06
const GELAP: Color = Color("120c0e")
const CEKUNG: Color = Color("3a2a22")
const TENGAH: Vector3 = Vector3(0, 0.02, -0.02)


static func _t(x: float, y: float, z: float, s: float = 1.0) -> Vector3:
	return Vector3(x * s, y, z) * SKALA


static func _tulang(a: Adonan) -> void:
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.TULANG, Color.WHITE, 4.2)


## Irisan mendatar batok kepala. Dahinya sempit, dan paling lebar di atas telinga.
static func _iris(y: float, lebar: float, depan: float, belakang: float) -> PackedVector3Array:
	var r: PackedVector3Array = PackedVector3Array()
	for v: Vector2 in [Vector2(-0.36, 0.0), Vector2(0.36, 0.0), Vector2(0.7, 0.1), Vector2(0.85, 0.32), Vector2(1.0, 0.62), Vector2(0.8, 0.87), Vector2(0.38, 1.0), Vector2(-0.38, 1.0), Vector2(-0.8, 0.87), Vector2(-1.0, 0.62), Vector2(-0.85, 0.32), Vector2(-0.7, 0.1)]:
		r.append(_t(v.x * lebar, y, lerpf(depan, belakang, v.y)))
	return r


static func _bidang(a: Adonan, titik: Array[Vector3], kali: float = 1.0) -> void:
	var c: Vector3 = Vector3.ZERO
	for p: Vector3 in titik:
		c += p / float(titik.size())
	var w: Color = Color(kali, kali, kali)
	for i: int in range(1, titik.size() - 1):
		a.segitiga(titik[0], titik[i], titik[i + 1], c - TENGAH * SKALA, w, w, w)


static func kepala() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_tulang(a)
	# Bagian belakang memakai gambar yang ada garis sambungan tulangnya.
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3:
		if n.z > 0.3 and p.z > 0.0:
			return Vector3(clampf(0.5 + p.x / 0.17, 0.02, 0.98), clampf((0.15 - p.y) / 0.17, 0.02, 0.98), float(Adonan.Sel.BELAKANG))
		return Vector3(p.z * 4.2 if absf(n.x) > 0.5 else p.x * 4.2, p.z * 4.2 if absf(n.y) > 0.7 else -p.y * 4.2, float(Adonan.Sel.TULANG))
	# Bagian bawah belakang dibuat hampir tegak. Kalau miring, dari kamera main ia jadi
	# pita gelap yang tampak seperti kain diikat di kepala.
	a.sambung([
		_iris(-0.016, 0.034, -0.02, 0.05), _iris(-0.008, 0.055, -0.03, 0.074), _iris(0.012, 0.066, -0.022, 0.0885), _iris(0.045, 0.0715, -0.044, 0.095),
		_iris(0.08, 0.074, -0.087, 0.092), _iris(0.106, 0.068, -0.076, 0.079), _iris(0.127, 0.05, -0.052, 0.055), _iris(0.138, 0.022, -0.02, 0.022)],
		[0.8, 0.95, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0])
	# Sisi bawah yang menghadap lantai diberi arah cahaya lebih mendatar, supaya
	# bayangannya tidak menjadi garis gelap melingkar.
	for i: int in a._n.size():
		if a._n[i].y < -0.2 and a._v[i].z > -0.02:
			a._n[i] = Vector3(a._n[i].x, a._n[i].y * 0.35, a._n[i].z).normalized()
	_tulang(a)
	for s: float in [-1.0, 1.0]:
		var g: Vector3 = _t(0, 0.054, -0.094)
		var n: Vector3 = _t(0, 0.034, -0.088)
		var hidung: Vector3 = _t(0, 0.013, -0.101)
		var lubang: Vector3 = _t(0.0125, -0.012, -0.090, s)
		var sayap: Vector3 = _t(0, -0.021, -0.095)
		var mata: Array[Vector3] = [_t(0.013, 0.036, -0.088, s), _t(0.030, 0.0425, -0.0905, s), _t(0.049, 0.035, -0.077, s), _t(0.0505, 0.014, -0.074, s), _t(0.034, 0.003, -0.085, s), _t(0.014, 0.012, -0.089, s)]
		var alis: Array[Vector3] = [_t(0.031, 0.058, -0.093, s), _t(0.058, 0.043, -0.071, s)]
		var pipi: Array[Vector3] = [_t(0.064, 0.012, -0.060, s), _t(0.0625, -0.010, -0.060, s), _t(0.043, -0.019, -0.076, s)]
		var gusi: Array[Vector3] = [_t(0.0, -0.040, -0.096), _t(0.015, -0.040, -0.092, s), _t(0.0275, -0.040, -0.079, s), _t(0.032, -0.038, -0.056, s)]
		# Alis dan dahi.
		_bidang(a, [g, alis[0], mata[1], mata[0]], 1.04)
		_bidang(a, [g, mata[0], n], 0.95)
		_bidang(a, [alis[0], alis[1], mata[2], mata[1]], 1.04)
		# Tepi atasnya memakai titik irisan batok di y 0,08, supaya dahinya menyambung rata.
		var dahi: Array[Vector3] = [_t(0, 0.08, -0.087), _t(0.02664, 0.08, -0.087, s), _t(0.0518, 0.08, -0.0691, s), _t(0.0629, 0.08, -0.0297, s)]
		_bidang(a, [g, dahi[0], dahi[1], alis[0]], 1.0)
		_bidang(a, [alis[0], dahi[1], dahi[2], alis[1]], 1.0)
		# Pelipis: dinding di belakang tepi luar mata.
		_bidang(a, [alis[1], dahi[2], dahi[3], _t(0.062, 0.016, -0.020, s)], 0.88)
		_bidang(a, [alis[1], _t(0.062, 0.016, -0.020, s), pipi[0]], 0.7)
		# Batang hidung, lalu lubangnya.
		_bidang(a, [n, mata[0], mata[5], hidung], 1.0)
		_bidang(a, [hidung, mata[5], lubang], 0.95)
		# Pipi dan rahang atas.
		_bidang(a, [mata[2], alis[1], pipi[0], mata[3]], 0.95)
		_bidang(a, [mata[3], pipi[0], pipi[1], pipi[2]], 1.05)
		_bidang(a, [mata[4], mata[3], pipi[2]], 1.0)
		_bidang(a, [mata[5], mata[4], lubang], 0.92)
		_bidang(a, [lubang, mata[4], pipi[2], gusi[2]], 0.86)
		_bidang(a, [lubang, gusi[2], gusi[1]], 0.9)
		_bidang(a, [sayap, lubang, gusi[1], gusi[0]], 0.95)
		_bidang(a, [pipi[2], pipi[1], gusi[3], gusi[2]], 0.6)
		# Lengkung pipi ke arah telinga, dengan celah di belakangnya.
		a.batang(_t(0.063, 0.002, -0.063, s), _t(0.066, 0.004, -0.008, s), [[0.0, 0.0115], [0.45, 0.0062], [1.0, 0.009]], 4)
		a.batang(_t(0.056, 0.004, 0.012, s), _t(0.05, -0.03, 0.006, s), [[0.0, 0.017], [0.6, 0.013], [1.0, 0.004]], 5, [0.9, 0.85, 0.7])
		# Rongga mata dan hidung: kerucut ke dalam yang makin gelap.
		a.pakai(Adonan.Sel.POLOS, Color.WHITE, 1.0)
		var dalam: Vector3 = _t(0.027, 0.02, -0.052, s)
		var tengah: Vector3 = _t(0.032, 0.022, -0.13, s)
		for i: int in 6:
			var p: Vector3 = mata[i]
			var q: Vector3 = mata[(i + 1) % 6]
			var pd: Vector3 = p.lerp(dalam, 0.42)
			var qd: Vector3 = q.lerp(dalam, 0.42)
			a.segiempat(p, q, qd, pd, tengah - (p + q) * 0.5, CEKUNG, CEKUNG, GELAP, GELAP)
			a.segitiga(pd, qd, dalam, tengah - (p + q) * 0.5, GELAP, GELAP, GELAP)
		var dasar: Vector3 = _t(0, -0.006, -0.06)
		for b: Array in [[hidung, lubang], [lubang, sayap]]:
			a.segitiga(b[0], b[1], dasar, _t(0, -0.006, -0.16) - (b[0] as Vector3), CEKUNG, CEKUNG, GELAP)
		_tulang(a)
	_gigi(a, -0.0475, 0.0175, 0.098, 0.030, 1.06)
	# Langit-langit mulut, sewarna tulang yang teduh. Jangan hitam: dari belakang ia
	# terlihat di antara kedua cabang rahang.
	a.balok(_t(0, -0.033, -0.047), Vector3(0.05, 0.036, 0.046), Basis.IDENTITY, 0.72)
	return a.jadi()


## Deretan gigi di sepanjang lengkung rahang, dengan celah di antaranya.
static func _gigi(a: Adonan, y: float, tinggi: float, depan: float, lebar: float, terang: float) -> void:
	a.pakai(Adonan.Sel.POLOS, Color(0.93, 0.89, 0.76) * terang, 1.0)
	a.warna.a = 1.0
	for i: int in 10:
		var u: float = (float(i) - 4.5) / 4.5
		var s: float = u * 1.25
		var p: Vector3 = _t(sin(s) * lebar, y, -depan + (1.0 - cos(s)) * 0.045)
		a.balok(p, Vector3(0.0078, tinggi, 0.008) * SKALA, Basis(Vector3.UP, -s * 0.85))
	_tulang(a)


## Rahang bawah: lengkung dagu, lalu sepasang cabang yang naik ke depan telinga.
## geser adalah letak sendi rahang di Rangka.
static func rahang(geser: Vector3) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_tulang(a)
	var alur: Array = [
		[_t(-0.05, -0.078, -0.012), 0.030, 0.011], [_t(-0.042, -0.082, -0.048), 0.026, 0.013], [_t(-0.021, -0.084, -0.083), 0.028, 0.014], [_t(0.0, -0.085, -0.090), 0.031, 0.016],
		[_t(0.021, -0.084, -0.083), 0.028, 0.014], [_t(0.042, -0.082, -0.048), 0.026, 0.013], [_t(0.05, -0.078, -0.012), 0.030, 0.011]]
	var c: Array[PackedVector3Array] = []
	for i: int in alur.size():
		var p: Vector3 = alur[i][0]
		var maju: Vector3 = (alur[mini(i + 1, alur.size() - 1)][0] as Vector3) - (alur[maxi(i - 1, 0)][0] as Vector3)
		var luar: Vector3 = maju.cross(Vector3.UP).normalized() * float(alur[i][2]) * 0.5
		var atas: Vector3 = Vector3(0, float(alur[i][1]) * 0.5, 0)
		c.append(PackedVector3Array([p - geser + luar * 0.7 + atas, p - geser + luar * 1.25 - atas * 0.8, p - geser - luar * 0.8 - atas, p - geser - luar + atas]))
	a.sambung(c, [0.85, 0.95, 1.0, 1.02, 1.0, 0.95, 0.85])
	for s: float in [-1.0, 1.0]:
		var tepi: PackedVector3Array = PackedVector3Array()
		for p: Vector3 in [_t(0.0485, -0.093, -0.030, s), _t(0.050, -0.084, -0.002, s), _t(0.0585, 0.0, 0.004, s), _t(0.0535, -0.002, -0.026, s), _t(0.0475, -0.064, -0.040, s)]:
			tepi.append(p - geser)
		a.pelat(tepi, Vector3(0.0085, 0, 0))
	var g: Adonan = Adonan.new()
	_gigi(g, -0.0655, 0.0145, 0.0945, 0.0285, 1.0)
	a.tempel(g.jadi(), Transform3D(Basis.IDENTITY, -geser))
	return a.jadi()
