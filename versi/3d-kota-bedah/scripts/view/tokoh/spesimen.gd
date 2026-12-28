extends RefCounted
## Spesimen Jahitan: satu badan yang dirakit dari beberapa jasad, dan tiap bagian ingat
## pemilik yang berbeda. Lengan kirinya milik kuli yang jauh lebih besar, lengan kanannya
## kurus dan diikat ke gergaji, kaki kanannya sudah mati dan hanya diseret.
## Teksturnya di tools/art/bedah/sel/spesimen.mjs, sel 40 sampai 45.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 0.97, "paha_x": 0.1, "paha_y": -0.03, "paha": 0.44, "betis": 0.44, "mata_kaki": 0.075,
	"pinggang": 0.09, "bahu_x": 0.2, "bahu_y": 0.395, "leher": Vector3(-0.012, 0.535, -0.172), "lengan": 0.32, "hasta": 0.29, "genggam": 0.08,
}
const TINGGI: float = 1.78
const NYALA: float = 0.0
const PANJANG_SENJATA: float = 0.8
const PAPAN: Array = [
	["jalan", 0.3, 180.0], ["jalan", 0.55, 124.0], ["gergaji", 1.0, 200.0], ["gergaji", 1.3, 215.0], ["terjang", 1.0, 196.0],
	["balik", 1.0, 190.0], ["putar", 1.4, 180.0], ["limbung", 0.0, 160.0]]

## Hasta kiri lebih panjang dari sendinya. Tangannya digeser sejauh ini supaya menyambung.
const LEBIH: float = 0.09
## Kepala dibesarkan supaya mukanya terbaca dari kamera main.
const BESAR: float = 1.3
const KAKI: Vector3 = Vector3(1.26, 1.1, 1.22)

# Petak gambar: [sel, x, y, lebar, tinggi] dalam titik.
const P_LENGAN_KI: Array = [41, 0, 0, 64, 64]
const P_HASTA_KI: Array = [41, 64, 0, 64, 64]
const P_LENGAN_KA: Array = [41, 0, 64, 64, 64]
const P_HASTA_KA: Array = [41, 64, 64, 64, 64]
const P_PAHA_KI: Array = [42, 0, 0, 64, 64]
const P_BETIS_KI: Array = [42, 64, 0, 64, 64]
const P_BETIS_KA: Array = [42, 0, 64, 64, 64]
const P_KULIT: Array = [42, 64, 64, 64, 64]
const P_DADA: Array = [44, 0, 0, 128, 128]
const P_PUNGGUNG: Array = [45, 0, 0, 88, 88]
const P_PERBAN: Array = [45, 88, 0, 40, 64]
const P_SABUK: Array = [45, 88, 64, 40, 32]
const P_LABEL: Array = [45, 88, 96, 40, 32]
const P_BILAH: Array = [45, 0, 88, 88, 24]
const P_BESI: Array = [45, 0, 112, 88, 16]
const LINEN: int = 43
const WAJAH: int = 40

const W_LEBAM: Color = Color("6c7682")
const W_KUNING: Color = Color("a8935a")
const W_PUCAT: Color = Color("8a9478")
const W_MATI: Color = Color("4c3c4a")
const W_LILIN: Color = Color("a89f86")
const W_BENANG: Color = Color("1b1214")
const W_TULANG: Color = Color("d8caa4")


static func buat() -> Dictionary:
	return {
		"panggul": _panggul(), "dada": _dada(), "kepala": Rangka.besarkan(_kepala(), Vector3.ONE * BESAR, Vector3.ZERO, 0.2), "rahang": Rangka.besarkan(_rahang(), Vector3.ONE * BESAR, Vector3.ZERO, 0.2),
		"lengan_ki": _lengan_ki(), "hasta_ki": _hasta_ki(), "tangan_ki": _tangan_ki(),
		"lengan_ka": _lengan_ka(), "hasta_ka": _hasta_ka(), "tangan_ka": _tangan_ka(),
		"paha_ki": _paha_ki(), "betis_ki": _betis_ki(), "telapak_ki": Rangka.besarkan(_telapak(-1.0, W_PUCAT, 0.0), KAKI, Vector3(0, -0.075, 0)),
		"paha_ka": _paha_ka(), "betis_ka": _betis_ka(), "telapak_ka": Rangka.besarkan(_telapak(1.0, W_MATI, 0.3), KAKI, Vector3(0, -0.075, 0)),
		"pedang": _gergaji(),
		"kain_depan": _kain_depan(), "kain_belakang": _kain_belakang(), "lengan_baju": _lengan_baju(), "ujung_perban": _ujung_perban(),
	}


static func gantung() -> Dictionary:
	return {
		"kain_depan": {"pada": "panggul", "di": Vector3(0.03, -0.03, -0.128), "ikut": 0.35, "ayun": 0.8},
		"kain_belakang": {"pada": "panggul", "di": Vector3(0.0, -0.03, 0.128), "ikut": 0.35, "ayun": 0.8},
		"lengan_baju": {"pada": "panggul", "di": Vector3(-0.165, -0.0, -0.045), "ikut": 0.25, "ayun": 1.3},
		"ujung_perban": {"pada": "kepala", "di": Vector3(-0.082, 0.035, 0.064), "ikut": 0.15, "ayun": 1.6},
	}


# --- Alat bentuk ----------------------------------------------------------------------

## Tulang melengkung lewat beberapa titik.
static func _lengkung(a: Adonan, titik: Array[Vector3], jari: Array[float], gelap: Array[float]) -> void:
	var c: Array[PackedVector3Array] = []
	for i: int in titik.size():
		c.append(Adonan.cincin(titik[i], titik[mini(i + 1, titik.size() - 1)] - titik[maxi(i - 1, 0)], jari[i], jari[i] * 0.8, 5, Vector3.UP))
	a.sambung(c, gelap)


## Titik gambar di dalam petak, 0..1, sedikit masuk dari tepinya.
static func _di(petak: Array, u: float, v: float) -> Vector3:
	return Vector3(
		(float(petak[1]) + 0.8 + clampf(u, 0.0, 1.0) * (float(petak[3]) - 1.6)) / 128.0,
		(float(petak[2]) + 0.8 + clampf(v, 0.0, 1.0) * (float(petak[4]) - 1.6)) / 128.0, float(petak[0]))


## Sudut titik di sekitar sumbu tegak, 0 di depan, tidak terbelah di punggung.
static func _sudut(p: Vector3, n: Vector3, poros: Vector3) -> float:
	var hadap: float = atan2(n.x, -n.z)
	return hadap + wrapf(atan2(p.x - poros.x, -(p.z - poros.z)) - hadap, -PI, PI)


## Gambar yang dililitkan ke anggota badan: depan di tengah, v dari y atas ke y bawah.
static func _lilit(petak: Array, atas: float, bawah: float) -> Callable:
	return func(p: Vector3, n: Vector3) -> Vector3:
		return _di(petak, _sudut(p, n, Vector3.ZERO) / TAU + 0.5, (atas - p.y) / (atas - bawah))


## Gambar yang ditempel menurut dua sumbu. Dipakai benda kecil.
static func _rata(petak: Array, sumbu_u: Vector3, sumbu_v: Vector3, u0: float = 0.5, v0: float = 0.0) -> Callable:
	return func(p: Vector3, _n: Vector3) -> Vector3:
		return _di(petak, u0 + p.dot(sumbu_u), v0 + p.dot(sumbu_v))


## Linen dibentang mengelilingi poros, berulang ke samping.
static func _linen(poros: Vector3, atas: float, panjang: float, geser: float = 0.0) -> Callable:
	return func(p: Vector3, n: Vector3) -> Vector3:
		return Vector3(geser + _sudut(p, n, poros) / TAU * 2.0, clampf((atas - p.y) / panjang, 0.01, 0.985), float(LINEN))


## Satu irisan anggota badan: [y, x, z, lebar, depan, belakang, terang].
static func _iris(b: Array, sisi: int) -> PackedVector3Array:
	var r: PackedVector3Array = PackedVector3Array()
	for k: int in sisi:
		var s: float = TAU * float(k) / float(sisi)
		r.append(Vector3(float(b[1]) + sin(s) * float(b[3]), float(b[0]), float(b[2]) - cos(s) * (float(b[4]) if cos(s) > 0.0 else float(b[5]))))
	return r


static func _daging(a: Adonan, baris: Array, sisi: int) -> void:
	var c: Array[PackedVector3Array] = []
	var g: Array[float] = []
	for b: Array in baris:
		c.append(_iris(b, sisi))
		g.append(float(b[6]))
	a.sambung(c, g)


## Kain atau sabuk bertebal dari deretan titik. Sisi dalamnya gelap dan tepinya terlihat.
static func _lembar(a: Adonan, baris: Array[PackedVector3Array], poros: Vector3, tebal: float, lingkar: bool, terang: Array[float], dalam: bool = true) -> void:
	var n: int = baris[0].size()
	var isi: Array[PackedVector3Array] = []
	for b: PackedVector3Array in baris:
		var i: PackedVector3Array = PackedVector3Array()
		for p: Vector3 in b:
			i.append(p - Vector3(p.x - poros.x, 0, p.z - poros.z).normalized() * tebal)
		isi.append(i)
	var akhir: int = n if lingkar else n - 1
	for j: int in baris.size() - 1:
		var wa: Color = a._redup(terang[j])
		var wb: Color = a._redup(terang[j + 1])
		var da: Color = a._redup(terang[j] * 0.38)
		var db: Color = a._redup(terang[j + 1] * 0.38)
		for k: int in akhir:
			var l: int = (k + 1) % n
			var luar: Vector3 = (baris[j][k] + baris[j][l]) * 0.5 - poros
			luar.y = 0.0
			a.segiempat(baris[j][k], baris[j][l], baris[j + 1][l], baris[j + 1][k], luar, wa, wa, wb, wb)
			if dalam:
				a.segiempat(isi[j][k], isi[j][l], isi[j + 1][l], isi[j + 1][k], -luar, da, da, db, db)
	for j: int in [0, baris.size() - 1]:
		var w: Color = a._redup(terang[j] * (0.95 if j == 0 else 0.7))
		for k: int in akhir:
			var l: int = (k + 1) % n
			a.segiempat(baris[j][k], baris[j][l], isi[j][l], isi[j][k], Vector3.UP if j == 0 else Vector3.DOWN, w, w, w, w)
	if not lingkar:
		for k: int in [0, n - 1]:
			for j: int in baris.size() - 1:
				var w: Color = a._redup(terang[j] * 0.8)
				a.segiempat(baris[j][k], baris[j + 1][k], isi[j + 1][k], isi[j][k], baris[j][k] - baris[j][1 if k == 0 else n - 2], w, w, w, w)


## Sabuk melingkari anggota badan, miring sedikit supaya terlihat dililit dengan tangan.
static func _gelang(a: Adonan, y: float, x: float, z: float, rx: float, rz: float, lebar: float, miring: float, sisi: int = 8, terang: float = 1.0) -> void:
	var atas: PackedVector3Array = PackedVector3Array()
	var bawah: PackedVector3Array = PackedVector3Array()
	for k: int in sisi:
		var s: float = TAU * float(k) / float(sisi)
		var p: Vector3 = Vector3(x + sin(s) * rx, y + sin(s) * miring, z - cos(s) * rz)
		atas.append(p + Vector3(0, lebar * 0.5, 0))
		bawah.append(p - Vector3(0, lebar * 0.5, 0))
	_lembar(a, [atas, bawah], Vector3(x, 0, z), 0.012, true, [terang, terang * 0.86], false)


## Benang jahitan tebal yang benar-benar menonjol dari kulit.
static func _simpul(a: Adonan, dari: Vector3, ke: Vector3, r: float = 0.004) -> void:
	a.batang(dari, ke, [[0.0, r], [1.0, r]], 3)


# --- Kepala ---------------------------------------------------------------------------

## Irisan tengkorak: y, z tengah depan, empat titik kanan (x, z), z belakang.
const BATOK: Array = [
	[0.160, -0.012, 0.016, -0.010, 0.032, 0.004, 0.036, 0.024, 0.024, 0.044, 0.052],
	[0.138, -0.058, 0.026, -0.054, 0.050, -0.034, 0.062, 0.012, 0.044, 0.062, 0.080],
	[0.098, -0.086, 0.031, -0.082, 0.060, -0.060, 0.075, 0.000, 0.056, 0.074, 0.096],
	[0.060, -0.092, 0.034, -0.099, 0.066, -0.076, 0.078, -0.004, 0.060, 0.076, 0.098],
	[0.044, -0.090, 0.032, -0.074, 0.060, -0.062, 0.077, -0.004, 0.060, 0.074, 0.096],
	[0.018, -0.094, 0.028, -0.076, 0.062, -0.066, 0.076, 0.000, 0.058, 0.068, 0.088],
	[0.000, -0.096, 0.030, -0.092, 0.067, -0.072, 0.073, 0.002, 0.052, 0.058, 0.074],
	[-0.024, -0.096, 0.027, -0.089, 0.050, -0.062, 0.062, 0.004, 0.046, 0.046, 0.060],
	[-0.050, -0.092, 0.025, -0.086, 0.043, -0.060, 0.055, 0.004, 0.040, 0.040, 0.050],
]


static func _titik_batok(b: Array, k: int) -> Vector3:
	if k == 0:
		return Vector3(0, float(b[0]), float(b[1]))
	if k == 5:
		return Vector3(0, float(b[0]), float(b[10]))
	var i: int = k if k < 5 else 10 - k
	return Vector3(float(b[i * 2]) * (1.0 if k < 5 else -1.0), float(b[0]), float(b[i * 2 + 1]))


## Kulit kepala di kolom k pada ketinggian y, digeser keluar sejauh lebih.
static func _kulit_batok(k: int, y: float, lebih: float) -> Vector3:
	var i: int = 0
	while i < BATOK.size() - 2 and y < float(BATOK[i + 1][0]):
		i += 1
	var a: Vector3 = _titik_batok(BATOK[i], k)
	var b: Vector3 = _titik_batok(BATOK[i + 1], k)
	var p: Vector3 = a.lerp(b, clampf((a.y - y) / (a.y - b.y), 0.0, 1.0))
	return p + Vector3(p.x, 0, p.z - 0.01).normalized() * lebih


static func _uv_kepala(p: Vector3, n: Vector3) -> Vector3:
	var v: float = (0.165 - p.y) / 0.3
	if n.z < -0.28 and p.z < 0.03:
		return _di([WAJAH, 0, 0, 80, 128], 0.5 + p.x / 0.176, v)
	if n.z > 0.75:
		return _di([WAJAH, 80, 0, 48, 128], 0.75 + p.x * 2.5, v)
	return _di([WAJAH, 80, 0, 48, 128], (p.z + 0.09) / 0.19, v)


static func _uv_rahang(p: Vector3, n: Vector3) -> Vector3:
	return _uv_kepala(p + Vector3(0, -0.012, 0), n)


static func _lilitan(a: Adonan, tinggi: float, miring: float, condong: float, lebar: float, lebih: float, terang: float = 1.0) -> void:
	var atas: PackedVector3Array = PackedVector3Array()
	var bawah: PackedVector3Array = PackedVector3Array()
	for k: int in 10:
		var p: Vector3 = _kulit_batok(k, tinggi, 0.0)
		var y: float = tinggi + p.x * miring + p.z * condong
		atas.append(_kulit_batok(k, minf(y + lebar * 0.5, 0.15), lebih))
		bawah.append(_kulit_batok(k, y - lebar * 0.5, lebih + 0.002))
	_lembar(a, [atas, bawah], Vector3(0, 0, 0.01), 0.012, true, [terang, terang * 0.85], false)


static func _kepala() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _uv_kepala
	a.warna = Color(1.34, 1.27, 1.12)
	var c: Array[PackedVector3Array] = []
	for b: Array in BATOK:
		var r: PackedVector3Array = PackedVector3Array()
		for k: int in 10:
			r.append(_titik_batok(b, k))
		c.append(r)
	a.sambung(c, [0.9, 1.0, 1.0, 1.0, 0.72, 0.8, 1.0, 0.95, 0.85], false)
	a._tutup(c[0], Vector3.UP, a._redup(0.9))
	# Hidung patah: pangkalnya di tengah, ujungnya bengkok ke kiri.
	var pangkal: Vector3 = Vector3(0.001, 0.05, -0.09)
	var ujung: Vector3 = Vector3(-0.005, -0.009, -0.124)
	var bawah: Vector3 = Vector3(-0.001, -0.02, -0.094)
	for s: float in [1.0, -1.0]:
		var sayap: Vector3 = Vector3(0.018 * s, -0.017, -0.09)
		a.segitiga(pangkal, ujung, sayap, Vector3(s, 0, -0.4), a._redup(0.95), a._redup(1.0), a._redup(0.7))
		a.segitiga(ujung, sayap, bawah, Vector3(0, -1, 0), a._redup(0.4), a._redup(0.4), a._redup(0.2))
	# Telinga kiri. Yang kanan sudah tidak ada.
	a.uv_khusus = _rata(P_KULIT, Vector3(0, 0, 6), Vector3(0, -6, 0), 0.5, 0.5)
	a.warna = W_LILIN * 0.95
	a.pelat(PackedVector3Array([Vector3(-0.074, 0.034, -0.002), Vector3(-0.09, 0.046, 0.022), Vector3(-0.092, 0.024, 0.034), Vector3(-0.082, -0.014, 0.014), Vector3(-0.074, -0.012, 0.0)]), Vector3(0.008, 0, 0.003))
	# Langit-langit mulut dan kerongkongan yang gelap.
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Color("1a0608"))
	a.sambung([Adonan.cincin(Vector3(0, -0.044, -0.025), Vector3.UP, 0.05, 0.062, 8), Adonan.cincin(Vector3(0, -0.125, -0.012), Vector3.UP, 0.036, 0.036, 8)], [1.0, 0.5])
	# Gigi atas: tidak rata, dan dua sudah tanggal.
	a.pakai(Adonan.Sel.TULANG, Color("c9b88a"), 5.0)
	for i: int in 7:
		if i == 4:
			continue
		var s: float = (float(i) - 3.0) * 0.36
		var g: Vector3 = Vector3(sin(s) * 0.042, -0.045, -0.034 - cos(s) * 0.054)
		a.batang(g, g + Vector3(sin(s) * 0.001, -0.02 - 0.007 * float((i * 5) % 3), -0.001), [[0.0, 0.0088], [0.7, 0.0078], [1.0, 0.0044]], 4, [0.6, 1.0, 0.9])
	# Kawat: dua kait menarik bibir atas, lalu melingkar ke belakang tengkorak.
	a.pakai(Adonan.Sel.POLOS, Color("8f939b"))
	for s: float in [-1.0, 1.0]:
		var kait: Vector3 = Vector3(0.028 * s, -0.052, -0.088)
		var pipi: Vector3 = Vector3(0.066 * s, -0.012, -0.056)
		var simpul: Vector3 = Vector3(0.076 * s, -0.012, 0.006)
		_simpul(a, kait + Vector3(0, -0.004, 0.012), kait + Vector3(0, 0.004, -0.004), 0.0032)
		_simpul(a, kait + Vector3(0, 0.004, -0.004), pipi, 0.0026)
		_simpul(a, pipi, simpul, 0.0026)
		_simpul(a, simpul, Vector3(0.05 * s, -0.004, 0.068), 0.0026)
		a.batang(simpul - Vector3(0.004 * s, 0, 0), simpul + Vector3(0.006 * s, 0, 0), [[0.0, 0.011], [1.0, 0.011]], 5)
	_simpul(a, Vector3(-0.05, -0.004, 0.068), Vector3(0.05, -0.004, 0.068), 0.0026)
	# Kelopak yang cekung dan menghitam, dijahit tiga benang besar yang menonjol.
	for s: float in [-1.0, 1.0]:
		var kelopak: PackedVector3Array = PackedVector3Array()
		for v: Vector2 in [Vector2(0.008, 0.03), Vector2(0.018, 0.05), Vector2(0.044, 0.05), Vector2(0.064, 0.032), Vector2(0.054, 0.007), Vector2(0.02, 0.004)]:
			kelopak.append(Vector3(v.x * s, v.y, -0.0865 + v.x * 0.13))
		a.pakai(Adonan.Sel.POLOS, Color("0c0406"))
		a._tutup(kelopak, Vector3(0.2 * s, 0, -1), a.warna)
		a.warna = Color("8c7a5e")
		for i: int in 2:
			var x: float = (0.024 + float(i) * 0.022) * s
			var z: float = -0.09 + absf(x) * 0.12
			_simpul(a, Vector3(x - 0.004 * s, 0.056, z - 0.003), Vector3(x + 0.005 * s, -0.002, z - 0.002), 0.0032)
	# Rambut lepek yang tersisa di belakang dan sisi kiri.
	a.pakai(Adonan.Sel.POLOS, Color("2a201a"))
	for h: Array in [[4, 0.07, 0.17, 0.012], [5, 0.075, 0.2, -0.01], [6, 0.07, 0.19, 0.014], [7, 0.066, 0.2, -0.006], [3, 0.062, 0.1, 0.004]]:
		var akar: Vector3 = _kulit_batok(int(h[0]), float(h[1]), 0.0)
		var luar: Vector3 = Vector3(akar.x, 0, akar.z).normalized()
		var tengah: Vector3 = _kulit_batok(int(h[0]), float(h[1]) - float(h[2]) * 0.45, 0.012) + Vector3(float(h[3]), 0, 0)
		var akhir: Vector3 = Vector3(tengah.x + float(h[3]), float(h[1]) - float(h[2]), tengah.z) + luar * 0.008
		a.sambung([Adonan.cincin(akar, akar - tengah, 0.026, 0.009, 4, luar), Adonan.cincin(tengah, akar - akhir, 0.02, 0.009, 4, luar), Adonan.cincin(akhir, Vector3.UP, 0.004, 0.003, 4, luar)], [0.9, 1.1, 0.6])
	# Perban yang melorot: tiga lilitan dengan kemiringan berbeda.
	a.warna = Color(0.56, 0.47, 0.4)
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3: return _di(P_PERBAN, fposmod(_sudut(p, n, Vector3.ZERO) / TAU * 2.0 + 3.0, 1.0) * 0.98, (0.16 - p.y) * 5.0)
	_lilitan(a, 0.122, 0.16, 0.12, 0.03, 0.006, 0.85)
	_lilitan(a, 0.112, -0.24, -0.06, 0.028, 0.011, 1.0)
	_lilitan(a, 0.102, 0.26, 0.2, 0.022, 0.015, 0.95)
	a.uv_khusus = Callable()
	return a.jadi()


static func _rahang() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _uv_rahang
	var c: Array[PackedVector3Array] = []
	for b: Array in [
		[-0.076, -0.086, 0.022, -0.081, 0.039, -0.060, 0.050, -0.012, 0.040, 0.012, 0.014],
		[-0.098, -0.090, 0.023, -0.084, 0.041, -0.058, 0.050, -0.010, 0.038, 0.014, 0.016],
		[-0.120, -0.086, 0.020, -0.080, 0.033, -0.056, 0.038, -0.012, 0.028, 0.008, 0.010]]:
		var r: PackedVector3Array = PackedVector3Array()
		for k: int in 10:
			r.append(_titik_batok(b, k))
		c.append(r)
	a.sambung(c, [1.0, 0.95, 0.5], false)
	a._tutup(c[2], Vector3.DOWN, a._redup(0.4))
	# Lantai mulut dan lidah kering.
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Color("2a0a0c"))
	a._tutup(c[0], Vector3.UP, a.warna)
	a.warna = Color("6b2226")
	a.sambung([Adonan.cincin(Vector3(0.004, -0.07, -0.01), Vector3.FORWARD, 0.02, 0.008, 5, Vector3.UP), Adonan.cincin(Vector3(0.007, -0.066, -0.05), Vector3.FORWARD, 0.018, 0.007, 5, Vector3.UP), Adonan.cincin(Vector3(0.012, -0.072, -0.084), Vector3.FORWARD, 0.009, 0.004, 5, Vector3.UP)], [0.5, 0.9, 1.1])
	# Kulit pipi yang tertarik di antara kedua rahang.
	a.uv_khusus = _uv_rahang
	a.warna = Color.WHITE
	for s: float in [-1.0, 1.0]:
		var p: Array[Vector3] = [Vector3(0.054 * s, -0.024, -0.022), Vector3(0.055 * s, -0.02, 0.022), Vector3(0.05 * s, -0.08, 0.012), Vector3(0.049 * s, -0.08, -0.03)]
		a.segiempat(p[0], p[1], p[2], p[3], Vector3(s, 0, 0), a._redup(0.7), a._redup(0.6), a._redup(0.6), a._redup(0.7))
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.TULANG, Color("bda977"), 5.0)
	for i: int in 5:
		if i == 3:
			continue
		var s: float = (float(i) - 2.0) * 0.4
		var g: Vector3 = Vector3(sin(s) * 0.036, -0.08, -0.034 - cos(s) * 0.046)
		a.batang(g, g + Vector3(0, 0.02 + 0.005 * float((i * 4) % 3), 0.001), [[0.0, 0.0082], [0.7, 0.0072], [1.0, 0.004]], 4, [0.6, 1.0, 0.9])
	a.pakai(Adonan.Sel.POLOS, Color("8f939b"))
	for s: float in [-1.0, 1.0]:
		_simpul(a, Vector3(0.026 * s, -0.07, -0.086), Vector3(0.05 * s, -0.062, -0.05), 0.0026)
		_simpul(a, Vector3(0.05 * s, -0.062, -0.05), Vector3(0.074 * s, 0.0, 0.004), 0.0026)
	return a.jadi()


static func _ujung_perban() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = Color(0.86, 0.82, 0.74)
	a.uv_khusus = _rata(P_PERBAN, Vector3(9, 0, 9), Vector3(0, -3, 0))
	var kiri: PackedVector3Array = PackedVector3Array([Vector3(-0.004, 0.02, -0.014), Vector3(-0.022, -0.09, -0.012), Vector3(-0.018, -0.2, -0.018), Vector3(-0.034, -0.31, -0.004)])
	var kanan: PackedVector3Array = PackedVector3Array([Vector3(-0.004, 0.02, 0.016), Vector3(-0.012, -0.09, 0.018), Vector3(-0.026, -0.2, 0.012), Vector3(-0.022, -0.27, 0.014)])
	var g: Array[float] = [0.8, 1.0, 0.9, 0.6]
	for i: int in 3:
		for s: float in [-1.0, 1.0]:
			a.segiempat(kiri[i], kanan[i], kanan[i + 1], kiri[i + 1], Vector3(s, 0, 0), a._redup(g[i]), a._redup(g[i]), a._redup(g[i + 1]), a._redup(g[i + 1]))
	return a.jadi()


# --- Dada -----------------------------------------------------------------------------

const SUDUT: Array = [-21.0, 21.0, 45.0, 68.0, 90.0, 125.0, 158.0, 202.0, 235.0, 270.0, 292.0, 315.0]
## y, x, z, lebar kanan, lebar kiri, depan, belakang, terang.
const IRIS_DADA: Array = [
	[-0.07, 0.0, 0.005, 0.128, 0.128, 0.084, 0.085, 0.6],
	[0.02, 0.0, 0.004, 0.118, 0.122, 0.068, 0.086, 0.8],
	[0.10, 0.0, 0.002, 0.132, 0.137, 0.088, 0.100, 0.92],
	[0.18, 0.0, 0.002, 0.153, 0.160, 0.118, 0.114, 1.0],
	[0.27, -0.002, 0.006, 0.165, 0.178, 0.126, 0.126, 1.0],
	[0.35, -0.004, 0.012, 0.170, 0.190, 0.114, 0.130, 1.0],
	[0.405, -0.006, 0.016, 0.155, 0.186, 0.086, 0.118, 1.0],
	[0.45, -0.010, 0.010, 0.092, 0.142, 0.060, 0.092, 0.95],
	[0.478, -0.012, 0.0, 0.052, 0.066, 0.048, 0.062, 0.8],
]
## Bongkok di punggung kanan: [baris, kolom, geseran].
const BONGKOK: Array = [
	[3, 5, Vector3(0.0, 0.0, 0.012)], [3, 6, Vector3(0.0, 0.0, 0.02)],
	[4, 4, Vector3(0.006, 0.0, 0.01)], [4, 5, Vector3(0.012, 0.0, 0.04)], [4, 6, Vector3(0.0, 0.0, 0.062)], [4, 7, Vector3(0.0, 0.0, 0.014)],
	[5, 4, Vector3(0.004, 0.01, 0.016)], [5, 5, Vector3(0.022, 0.012, 0.072)], [5, 6, Vector3(0.006, 0.014, 0.102)], [5, 7, Vector3(0.01, 0.0, 0.034)],
	[6, 4, Vector3(0.0, 0.026, 0.02)], [6, 5, Vector3(0.006, 0.05, 0.07)], [6, 6, Vector3(0.004, 0.062, 0.098)], [6, 7, Vector3(0.01, 0.02, 0.04)],
	[7, 4, Vector3(0.02, 0.02, 0.01)], [7, 5, Vector3(0.036, 0.062, 0.03)], [7, 6, Vector3(0.02, 0.078, 0.042)], [7, 7, Vector3(0.01, 0.024, 0.014)],
]
## Tepi luka: x kiri dan kanan pada baris 2 sampai 5.
const TEPI_LUKA: Dictionary = {2: [-0.010, 0.014], 3: [-0.046, 0.054], 4: [-0.060, 0.070], 5: [-0.040, 0.040]}


static func _cincin_dada() -> Array[PackedVector3Array]:
	var c: Array[PackedVector3Array] = []
	for j: int in IRIS_DADA.size():
		var b: Array = IRIS_DADA[j]
		var r: PackedVector3Array = PackedVector3Array()
		for k: int in SUDUT.size():
			var s: float = deg_to_rad(float(SUDUT[k]))
			var x: float = signf(sin(s)) * pow(absf(sin(s)), 0.86) * (float(b[3]) if sin(s) > 0.0 else float(b[4]))
			var z: float = -signf(cos(s)) * pow(absf(cos(s)), 0.86) * (float(b[5]) if cos(s) > 0.0 else float(b[6]))
			if TEPI_LUKA.has(j) and k < 2:
				x = float(TEPI_LUKA[j][k])
				z = -float(b[5]) * sqrt(1.0 - pow(x / float(b[3]), 2.0))
			r.append(Vector3(float(b[1]) + x, float(b[0]), float(b[2]) + z))
		c.append(r)
	for g: Array in BONGKOK:
		c[int(g[0])][int(g[1])] += g[2] as Vector3
	return c


static func _uv_dada(p: Vector3, n: Vector3) -> Vector3:
	if n.z > 0.12:
		return _di(P_PUNGGUNG, 0.5 + atan2(p.x, maxf(p.z, 0.001) * 1.3) / PI, (0.5 - p.y) / 0.56)
	return _di(P_DADA, 0.5 + atan2(p.x, maxf(-p.z, 0.001) * 1.45) / PI, (0.5 - p.y) / 0.56)


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var c: Array[PackedVector3Array] = _cincin_dada()
	a.uv_khusus = _uv_dada
	for j: int in c.size() - 1:
		var pusat: Vector3 = (a._tengah(c[j]) + a._tengah(c[j + 1])) * 0.5
		var wa: Color = a._redup(float(IRIS_DADA[j][7]))
		var wb: Color = a._redup(float(IRIS_DADA[j + 1][7]))
		for k: int in SUDUT.size():
			if k == 0 and j >= 2 and j <= 4:
				continue
			var l: int = (k + 1) % SUDUT.size()
			var luar: Vector3 = (c[j][k] + c[j][l] + c[j + 1][l] + c[j + 1][k]) * 0.25 - pusat
			# Muka depan bongkoknya turun ke leher, jadi menghadap ke atas dan ke depan.
			if j == c.size() - 2 and k >= 3 and k <= 8:
				luar = Vector3(luar.x * 4.0, 1.0, -0.5)
			# Punuk dan bahu lebih gelap dari kepala di depannya, supaya kepalanya tidak melebur.
			var ga: float = _surut(j, k)
			var gb: float = _surut(j, l)
			var gc: float = _surut(j + 1, k)
			var gd: float = _surut(j + 1, l)
			a.segiempat(c[j][k], c[j][l], c[j + 1][l], c[j + 1][k], luar, wa * ga, wa * gb, wb * gd, wb * gc)
	# Leher orang lain: ototnya terlihat, dan jahitannya melingkar.
	a.uv_khusus = _rata(P_KULIT, Vector3(4, 0, 2), Vector3(0, -5, 0), 0.5, 2.6)
	a.warna = W_LILIN * 1.05
	var pangkal: Vector3 = Vector3(-0.008, 0.40, 0.012)
	var puncak: Vector3 = Vector3(-0.012, 0.575, -0.18)
	a.batang(pangkal, puncak, [[0.0, 0.082, 0.086], [0.35, 0.064, 0.07], [0.7, 0.055, 0.06], [1.0, 0.052, 0.058]], 8, [0.5, 0.85, 0.95, 0.6])
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(-0.01 + 0.024 * s, 0.42, -0.07), Vector3(-0.012 + 0.06 * s, 0.56, -0.15), [[0.0, 0.011], [0.5, 0.017], [1.0, 0.012]], 4, [0.8, 1.1, 0.8])
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, W_BENANG)
	var lingkar: Basis = Basis(Quaternion(Vector3.UP, (puncak - pangkal).normalized()))
	for k: int in 7:
		var s: float = float(k) / 6.0 * 4.6 - 2.3
		var r: Vector3 = lingkar * Vector3(sin(s) * 0.064, 0, -cos(s) * 0.07)
		var di: Vector3 = pangkal.lerp(puncak, 0.4) + r
		_simpul(a, di - lingkar.y * 0.024, di + lingkar.y * 0.024 + r * -0.06, 0.0046)
	_rongga(a, c)
	_rusuk(a)
	_kelopak(a, c)
	_punggung(a, c)
	return a.jadi()


## Dalamnya dada: dinding yang turun ke dalam gelap, dan satu gumpalan yang masih menggantung.
static func _rongga(a: Adonan, c: Array[PackedVector3Array]) -> void:
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return _di(P_DADA, 0.5 + p.x * 1.35, (0.5 - p.y) / 0.56)
	a.warna = Color.WHITE
	var tepi: Array[Vector3] = [c[2][1], c[3][1], c[4][1], c[5][1], c[5][0], c[4][0], c[3][0], c[2][0]]
	var dasar: PackedVector3Array = PackedVector3Array()
	for p: Vector3 in tepi:
		dasar.append(Vector3(p.x * 1.18, lerpf(p.y, 0.25, 0.06), 0.03))
	for k: int in tepi.size():
		var l: int = (k + 1) % tepi.size()
		var tengah: Vector3 = (tepi[k] + tepi[l]) * 0.5
		a.segiempat(tepi[k], tepi[l], dasar[l], dasar[k], Vector3(0.004 - tengah.x, 0.235 - tengah.y, -0.02), a._redup(0.4), a._redup(0.4), a._redup(0.05), a._redup(0.05))
	a._tutup(dasar, Vector3.FORWARD, a._redup(0.04))
	a.uv_khusus = Callable()
	# Bibir luka yang tebal: lemak kuning di luar, daging di dalam.
	var maju: Vector3 = Vector3(0, 0, -0.006)
	for b: Array in [[Color(0.72, 0.6, 0.34), 1.1, 0.0105], [Color(0.42, 0.07, 0.07), 0.93, 0.0095]]:
		a.pakai(Adonan.Sel.POLOS, b[0])
		for k: int in tepi.size():
			var p: Vector3 = tepi[k]
			var q: Vector3 = tepi[(k + 1) % tepi.size()]
			p = Vector3(p.x * float(b[1]), 0.235 + (p.y - 0.235) * lerpf(1.0, float(b[1]), 0.6), p.z) + maju
			q = Vector3(q.x * float(b[1]), 0.235 + (q.y - 0.235) * lerpf(1.0, float(b[1]), 0.6), q.z) + maju
			a.batang(p, q, [[-0.04, float(b[2]) * 0.8], [0.5, float(b[2]) * (1.15 if k % 2 else 0.9)], [1.04, float(b[2]) * 0.8]], 5, [0.8, 1.05, 0.85])
	a.pakai(Adonan.Sel.DAGING, Color(0.6, 0.42, 0.44), 5.0)
	a.sambung([Adonan.cincin(Vector3(-0.014, 0.29, -0.04), Vector3.UP, 0.016, 0.016, 6), Adonan.cincin(Vector3(-0.022, 0.25, -0.052), Vector3.UP, 0.034, 0.03, 6), Adonan.cincin(Vector3(-0.012, 0.19, -0.056), Vector3.UP, 0.026, 0.028, 6), Adonan.cincin(Vector3(0.0, 0.155, -0.05), Vector3.UP, 0.008, 0.01, 6)], [0.6, 1.0, 1.0, 0.7])


## Rusuk kiri masih melengkung ke tengah, yang kanan sudah dibengkokkan keluar.
static func _rusuk(a: Adonan) -> void:
	a.pakai(Adonan.Sel.TULANG, W_TULANG, 4.0)
	for i: int in 3:
		var y: float = 0.33 - float(i) * 0.062
		var lebar: float = [0.054, 0.07, 0.062][i]
		var r: Array[float] = [0.017, 0.0145, 0.013, 0.013, 0.0135]
		var g: Array[float] = [0.55, 0.9, 1.0, 1.05, 0.9]
		# Kiri: utuh, dari bibir luka sampai tulang dada yang terbelah.
		_lengkung(a, [Vector3(-lebar - 0.034, y + 0.026, -0.082), Vector3(-lebar * 0.98, y + 0.012, -0.124), Vector3(-lebar * 0.66, y, -0.142), Vector3(-lebar * 0.34, y - 0.012, -0.148), Vector3(-0.004, y - 0.016, -0.144)] as Array[Vector3], r, g)
		# Kanan: dipatahkan dan dibengkokkan keluar, ujungnya runcing.
		var maju: float = [0.014, 0.04, 0.03][i]
		_lengkung(a, [Vector3(lebar * 0.4, y + 0.03, -0.02), Vector3(lebar * 0.62, y + 0.022, -0.09), Vector3(lebar * 0.82, y + 0.014, -0.15 - maju * 0.5), Vector3(lebar * 1.2, y + 0.008, -0.166 - maju), Vector3(lebar * 1.66, y + 0.018, -0.17 - maju)] as Array[Vector3], [0.017, 0.0145, 0.013, 0.012, 0.0026] as Array[float], g)
	# Separuh tulang dada yang masih menempel di rusuk kiri.
	a.batang(Vector3(0.0, 0.352, -0.136), Vector3(0.004, 0.152, -0.146), [[0.0, 0.016, 0.008], [0.2, 0.012, 0.008], [0.6, 0.0135, 0.008], [0.86, 0.011, 0.007], [1.0, 0.004, 0.004]], 5, [0.9, 1.0, 1.0, 0.95, 0.8])


## Seberapa terang titik badan di baris j kolom k. Punuk dan pundak di belakang kepala redup.
static func _surut(j: int, k: int) -> float:
	k = k % SUDUT.size()
	if j >= 6:
		return 0.5
	if j == 5:
		return 0.55 if k >= 3 and k <= 9 else 0.85
	return 0.72 if j == 4 and k >= 4 and k <= 8 else 1.0


## Kulit yang dibuka dan ditahan kait besi. Kaitnya ditarik sabuk yang melingkari badan.
static func _kelopak(a: Adonan, c: Array[PackedVector3Array]) -> void:
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return _di(P_DADA, 0.5 + (absf(p.x) - 0.075) * 0.9, (0.5 - p.y) / 0.56)
	a.warna = Color(0.95, 0.85, 0.82)
	var kanan: PackedVector3Array = PackedVector3Array([c[3][1], c[4][1], c[5][1], Vector3(0.085, 0.352, -0.122), Vector3(0.122, 0.292, -0.125), Vector3(0.112, 0.21, -0.128)])
	var kiri: PackedVector3Array = PackedVector3Array([c[3][0], c[4][0], c[5][0], Vector3(-0.08, 0.35, -0.124), Vector3(-0.108, 0.3, -0.132), Vector3(-0.094, 0.205, -0.132)])
	for f: PackedVector3Array in [kanan, kiri]:
		for i: int in f.size():
			f[i].z -= 0.007
		a.pelat(f, Vector3(0, 0, 0.01))
	# Sabuk di sekeliling badan, dari kait ke kait lewat punggung.
	a.warna = Color.WHITE
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3: return _di(P_SABUK, fposmod(_sudut(p, n, Vector3.ZERO) / TAU * 4.0 + 8.0, 1.0) * 0.98, 0.5 + (0.24 + p.x * 0.12 - p.y) * 26.0)
	var atas: PackedVector3Array = PackedVector3Array()
	var bawah: PackedVector3Array = PackedVector3Array()
	for k: int in range(3, 11):
		var y: float = 0.24 + c[4][k].x * 0.12
		var p: Vector3 = c[3][k].lerp(c[4][k], clampf((y - 0.18) / 0.09, 0.0, 1.0))
		p.y = y
		p += Vector3(p.x, 0, p.z).normalized() * 0.008
		atas.append(p + Vector3(0, 0.017, 0))
		bawah.append(p - Vector3(0, 0.017, 0))
	_lembar(a, [atas, bawah], Vector3.ZERO, 0.012, false, [1.0, 0.85], false)
	a.uv_khusus = _rata(P_BESI, Vector3(8, 0, 0), Vector3(0, -12, 0), 0.5, 3.0)
	for s: float in [-1.0, 1.0]:
		var ujung: Vector3 = Vector3(0.106 * s, 0.25, -0.147)
		var pegas: Vector3 = (atas[0] + bawah[0]) * 0.5 if s > 0.0 else (atas[7] + bawah[7]) * 0.5
		for g: float in [-0.018, 0.018]:
			a.batang(ujung + Vector3(-0.012 * s, g, 0.012), ujung + Vector3(0, g, -0.004), [[0.0, 0.004], [1.0, 0.005]], 4)
			a.batang(ujung + Vector3(0, g, -0.004), pegas + Vector3(0, g * 0.4, -0.006), [[0.0, 0.005], [1.0, 0.006]], 4)
		a.balok(pegas + Vector3(0.002 * s, 0, -0.004), Vector3(0.012, 0.044, 0.026), Basis(Vector3.UP, 0.7 * -s))


## Ruas tulang belakang menekan kulit dari dalam.
static func _punggung(a: Adonan, c: Array[PackedVector3Array]) -> void:
	a.uv_khusus = _uv_dada
	a.warna = Color.WHITE
	for i: int in 7:
		var y: float = 0.03 + float(i) * 0.062
		var j: int = 1
		while j < c.size() - 2 and y > c[j + 1][6].lerp(c[j + 1][7], 0.55).y:
			j += 1
		var a0: Vector3 = c[j][6].lerp(c[j][7], 0.55)
		var b0: Vector3 = c[j + 1][6].lerp(c[j + 1][7], 0.55)
		var p: Vector3 = a0.lerp(b0, clampf((y - a0.y) / maxf(0.001, b0.y - a0.y), 0.0, 1.0))
		var puncak: Vector3 = p + Vector3(0, -0.006, 0.02)
		var k: Array[Vector3] = [p + Vector3(0.017, 0.004, -0.004), p + Vector3(0, 0.024, -0.004), p + Vector3(-0.017, 0.004, -0.004), p + Vector3(0, -0.024, -0.004)]
		for m: int in 4:
			var l: int = (m + 1) % 4
			a.segitiga(k[m], k[l], puncak, (k[m] + k[l]) * 0.5 - p + Vector3(0, 0, 0.02), a._redup(0.75), a._redup(0.75), a._redup(1.1))


# --- Lengan ---------------------------------------------------------------------------

static func _lengan_ki() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _lilit(P_LENGAN_KI, 0.085, -0.345)
	_daging(a, [
		[0.082, 0.034, 0.004, 0.040, 0.042, 0.042, 0.85], [0.052, 0.008, 0.002, 0.076, 0.068, 0.068, 0.95], [-0.015, -0.010, 0.0, 0.090, 0.082, 0.080, 1.0],
		[-0.095, -0.006, -0.002, 0.078, 0.078, 0.070, 1.0], [-0.165, 0.0, -0.008, 0.066, 0.078, 0.064, 1.0], [-0.24, 0.0, -0.002, 0.058, 0.058, 0.057, 1.0],
		[-0.305, 0.0, 0.004, 0.059, 0.052, 0.057, 0.98], [-0.348, 0.0, 0.004, 0.046, 0.040, 0.044, 0.9]], 8)
	# Jahitan besar di bahu, karena sambungannya memang tidak cocok ukurannya.
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, W_BENANG)
	for k: int in 7:
		var s: float = -2.5 + float(k) * 0.62
		var r: Vector3 = Vector3(sin(s), 0, -cos(s))
		var y: float = 0.012 + 0.012 * sin(float(k) * 1.7)
		_simpul(a, Vector3(0.008, y + 0.026, 0.002) + r * Vector3(0.077, 0, 0.069), Vector3(-0.010, y - 0.026, 0.0) + r * Vector3(0.092, 0, 0.083), 0.0045)
	return a.jadi()


static func _hasta_ki() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _lilit(P_HASTA_KI, 0.035, -0.39)
	_daging(a, [
		[0.036, 0.0, 0.008, 0.046, 0.040, 0.046, 0.95], [0.0, 0.0, 0.010, 0.059, 0.051, 0.060, 1.0], [-0.055, -0.004, -0.002, 0.065, 0.058, 0.056, 1.0],
		[-0.125, -0.006, -0.004, 0.064, 0.059, 0.050, 1.0], [-0.225, 0.0, 0.0, 0.049, 0.046, 0.042, 0.97], [-0.325, 0.0, 0.0, 0.040, 0.034, 0.034, 0.9], [-0.392, 0.0, 0.0, 0.043, 0.036, 0.036, 0.85]], 8)
	# Perban menutup siku, tempat dua ukuran lengan bertemu.
	a.warna = Color(0.86, 0.82, 0.74)
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3: return _di(P_PERBAN, fposmod(_sudut(p, n, Vector3.ZERO) / TAU + 1.5, 1.0), 0.3 - p.y * 2.6)
	_gelang(a, 0.012, 0.0, 0.007, 0.071, 0.069, 0.04, 0.012)
	_gelang(a, -0.024, -0.002, 0.003, 0.073, 0.069, 0.038, -0.014)
	return a.jadi()


static func _lengan_ka() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _lilit(P_LENGAN_KA, 0.06, -0.34)
	_daging(a, [
		[0.066, -0.022, 0.004, 0.030, 0.032, 0.034, 0.8], [0.040, -0.002, 0.0, 0.054, 0.046, 0.048, 0.95], [-0.020, 0.004, 0.0, 0.058, 0.047, 0.046, 1.0], [-0.095, 0.0, 0.0, 0.044, 0.042, 0.040, 1.0],
		[-0.18, 0.0, -0.003, 0.040, 0.043, 0.036, 1.0], [-0.265, 0.0, 0.0, 0.034, 0.031, 0.033, 0.92], [-0.312, 0.0, 0.003, 0.042, 0.030, 0.037, 0.88], [-0.342, 0.0, 0.003, 0.030, 0.024, 0.028, 0.65]], 6)
	return a.jadi()


static func _hasta_ka() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _lilit(P_HASTA_KA, 0.03, -0.31)
	_daging(a, [
		[0.032, 0.0, 0.008, 0.030, 0.024, 0.032, 0.7], [0.0, 0.0, 0.010, 0.041, 0.030, 0.044, 0.95], [-0.050, 0.0, 0.0, 0.043, 0.037, 0.033, 1.0], [-0.12, 0.0, 0.0, 0.037, 0.031, 0.027, 1.0],
		[-0.21, 0.0, 0.0, 0.028, 0.023, 0.022, 0.95], [-0.268, 0.0, 0.0, 0.031, 0.021, 0.024, 0.95], [-0.312, 0.0, 0.0, 0.028, 0.022, 0.022, 0.85]], 6)
	# Pembalut di siku: di sinilah lengan bawahnya dijahitkan.
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3: return _di(P_PERBAN, fposmod(_sudut(p, n, Vector3.ZERO) / TAU + 1.5, 1.0), 0.3 - p.y * 2.6)
	_gelang(a, 0.016, 0.0, 0.008, 0.049, 0.043, 0.036, 0.012)
	_gelang(a, -0.016, 0.0, 0.004, 0.051, 0.045, 0.034, -0.014)
	# Sabuk pengikat gergaji mulai dari lengan bawah.
	a.uv_khusus = _lilit([P_SABUK[0], P_SABUK[1], P_SABUK[2], 40, 32], 0.0, -0.3)
	_sabuk_uv(a, -0.185)
	_gelang(a, -0.185, 0.0, 0.0, 0.041, 0.034, 0.03, 0.01)
	_sabuk_uv(a, -0.268)
	_gelang(a, -0.268, 0.0, 0.0, 0.039, 0.033, 0.032, -0.012)
	return a.jadi()


static func _sabuk_uv(a: Adonan, y: float) -> void:
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3: return _di(P_SABUK, fposmod(_sudut(p, n, Vector3.ZERO) / TAU + 1.5, 1.0), 0.5 + (y - p.y) * 24.0)


## Tangan. Rangka dasarnya tangan kanan: telapak menghadap ke badan, jempol di depan.
## putar memutar punggung tangan ke depan, seperti lengan yang terkulai.
static func _tangan(a: Adonan, s: float, uk: float, di: Vector3, putar: float, genggam: bool) -> void:
	var b: Basis = Basis(Vector3.UP, putar)
	var t: Callable = func(v: Vector3) -> Vector3:
		var p: Vector3 = b * v
		return di + Vector3(p.x * s, p.y, p.z) * uk
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.016, 0.7, 0.9], [-0.018, 0.84, 1.0], [-0.055, 1.0, 1.0], [-0.09, 0.98, 0.78]]:
		var i: PackedVector3Array = PackedVector3Array()
		for v: Vector2 in [Vector2(0.014, -0.032), Vector2(0.019, 0.0), Vector2(0.013, 0.032), Vector2(-0.011, 0.034), Vector2(-0.014, 0.0), Vector2(-0.013, -0.034)]:
			i.append(t.call(Vector3(v.x * float(r[2]), float(r[0]), v.y * float(r[1]))))
		c.append(i)
	a.sambung(c, [0.8, 0.9, 1.0, 0.95])
	for i: int in 4:
		var z: float = [-0.026, -0.009, 0.009, 0.026][i]
		var l: float = [0.92, 1.05, 0.98, 0.76][i]
		var p: Vector3 = Vector3(0.003, [-0.082, -0.087, -0.085, -0.077][i], z)
		var q: Vector3
		var r: Vector3
		if genggam:
			q = p + Vector3(-0.012, -0.034, 0.0) * l
			r = q + Vector3(-0.034, 0.012, 0.0) * l
		else:
			q = p + Vector3(-0.010 - 0.004 * float(i % 2), -0.046, z * 0.22) * l
			r = q + Vector3(-0.022 + 0.005 * float(i % 3), -0.036, z * 0.08) * l
		a.batang(t.call(p), t.call(q), [[0.0, 0.0098 * uk], [0.8, 0.0088 * uk], [1.0, 0.0098 * uk]], 4, [0.8, 1.0, 1.05])
		a.batang(t.call(q), t.call(r), [[0.0, 0.0092 * uk], [0.75, 0.0075 * uk], [1.0, 0.004 * uk]], 4, [1.0, 0.95, 0.6])
	var j: Array[Vector3] = [Vector3(-0.002, -0.02, -0.024), Vector3(-0.012, -0.052, -0.048), Vector3(-0.02, -0.088, -0.052)]
	if genggam:
		j[2] = Vector3(-0.04, -0.08, -0.034)
	a.batang(t.call(j[0]), t.call(j[1]), [[0.0, 0.014 * uk], [1.0, 0.0115 * uk]], 4, [0.85, 1.0])
	a.batang(t.call(j[1]), t.call(j[2]), [[0.0, 0.0115 * uk], [0.7, 0.009 * uk], [1.0, 0.0045 * uk]], 4, [1.0, 0.95, 0.6])


static func _tangan_ki() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = W_LEBAM
	a.uv_khusus = _rata(P_KULIT, Vector3(3, 0, 3), Vector3(0, -3.2, 0), 0.5, -0.1)
	_tangan(a, -1.0, 1.22, Vector3(0, -LEBIH - 0.005, 0), 0.9, false)
	return a.jadi()


static func _tangan_ka() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = W_KUNING
	a.uv_khusus = _rata(P_KULIT, Vector3(3, 0, 3), Vector3(0, -3.2, 0), 0.5, 0.2)
	_tangan(a, 1.0, 1.22, Vector3(0, 0.012, 0), 0.35, true)
	# Tangannya sudah tidak bisa menggenggam, jadi gergajinya diikat.
	a.warna = Color.WHITE
	_sabuk_uv(a, -0.028)
	_gelang(a, -0.028, 0.0, 0.0, 0.036, 0.044, 0.024, 0.012)
	_sabuk_uv(a, -0.066)
	_gelang(a, -0.066, -0.002, 0.0, 0.036, 0.048, 0.02, -0.014)
	return a.jadi()


# --- Kaki -----------------------------------------------------------------------------

static func _paha_ki() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _lilit(P_PAHA_KI, 0.06, -0.478)
	_daging(a, [
		[0.06, 0.012, 0.006, 0.066, 0.058, 0.072, 0.6], [0.0, -0.005, 0.006, 0.086, 0.080, 0.094, 0.75], [-0.08, -0.006, 0.0, 0.087, 0.090, 0.084, 0.92], [-0.20, -0.002, -0.005, 0.074, 0.083, 0.070, 1.0],
		[-0.315, 0.002, -0.002, 0.058, 0.064, 0.056, 1.0], [-0.395, 0.0, -0.002, 0.055, 0.054, 0.048, 0.95], [-0.44, 0.0, -0.005, 0.054, 0.060, 0.046, 1.0], [-0.478, 0.0, -0.002, 0.042, 0.046, 0.038, 0.7]], 8)
	return a.jadi()


static func _betis_ki() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _lilit(P_BETIS_KI, 0.035, -0.46)
	_daging(a, [
		[0.036, 0.0, 0.0, 0.042, 0.040, 0.044, 0.7], [-0.012, 0.0, -0.002, 0.051, 0.047, 0.050, 0.95], [-0.060, 0.0, 0.002, 0.051, 0.048, 0.056, 1.0], [-0.130, -0.003, 0.008, 0.055, 0.042, 0.070, 1.0],
		[-0.205, -0.003, 0.006, 0.048, 0.038, 0.062, 1.0], [-0.300, 0.0, 0.002, 0.035, 0.032, 0.038, 0.95], [-0.385, 0.0, 0.002, 0.030, 0.028, 0.032, 0.88], [-0.425, 0.0, 0.002, 0.037, 0.030, 0.034, 0.9], [-0.462, 0.0, 0.002, 0.031, 0.030, 0.034, 0.75]], 8)
	return a.jadi()


## Paha kanan tertutup sisa baju yang masih membungkusnya, robek sampai di atas lutut.
static func _paha_ka() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _lilit(P_BETIS_KA, 0.3, -0.5)
	_daging(a, [
		[-0.16, 0.0, 0.0, 0.062, 0.064, 0.060, 0.5], [-0.30, 0.0, -0.002, 0.050, 0.054, 0.048, 0.8], [-0.39, 0.0, -0.002, 0.047, 0.047, 0.042, 1.0], [-0.44, 0.0, -0.005, 0.049, 0.054, 0.041, 1.05], [-0.478, 0.0, -0.002, 0.038, 0.042, 0.036, 0.95]], 8)
	var b: Array[PackedVector3Array] = []
	for r: Array in [[0.07, 0.074, 0.078, 0.0], [0.0, 0.094, 0.098, 0.004], [-0.13, 0.092, 0.096, 0.009], [-0.25, 0.086, 0.090, 0.012], [-0.35, 0.088, 0.094, 0.015]]:
		var i: PackedVector3Array = PackedVector3Array()
		for k: int in 12:
			var s: float = TAU * float(k) / 12.0
			var l: float = float(r[3]) * (1.0 if k % 2 == 0 else -1.0)
			i.append(Vector3(0.006 + sin(s) * (float(r[1]) + l), float(r[0]), -cos(s) * (float(r[2]) + l)))
		b.append(i)
	for k: int in 12:
		b[4][k].y += [0.0, 0.05, -0.02, 0.03, -0.045, 0.02, -0.03, 0.04, -0.01, 0.06, 0.10, 0.03][k]
	a.warna = Color.WHITE
	a.uv_khusus = _linen(Vector3.ZERO, 0.1, 0.5, 0.35)
	_lembar(a, b, Vector3(0.006, 0, 0), 0.01, true, [0.7, 0.85, 1.0, 0.95, 0.75])
	return a.jadi()


static func _betis_ka() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = _lilit(P_BETIS_KA, 0.035, -0.46)
	_daging(a, [
		[0.036, 0.0, 0.0, 0.040, 0.040, 0.041, 1.0], [-0.012, 0.0, -0.002, 0.048, 0.046, 0.046, 1.05], [-0.060, 0.0, 0.002, 0.044, 0.043, 0.046, 1.05], [-0.140, 0.0, 0.004, 0.041, 0.036, 0.050, 1.0],
		[-0.240, 0.0, 0.004, 0.034, 0.031, 0.040, 0.95], [-0.340, 0.0, 0.002, 0.028, 0.028, 0.030, 0.9], [-0.425, 0.0, 0.002, 0.033, 0.028, 0.031, 0.85], [-0.462, 0.0, 0.002, 0.028, 0.028, 0.031, 0.7]], 8)
	# Bidai: dua papan yang diikat perban, karena tulangnya patah dan tidak pernah sembuh.
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.PANEL, Color(1.35, 1.2, 1.05), 5.0)
	a.balok(Vector3(0.052, -0.215, -0.004), Vector3(0.013, 0.40, 0.036), Basis(Vector3.BACK, -0.035))
	a.balok(Vector3(-0.050, -0.235, 0.002), Vector3(0.013, 0.36, 0.034), Basis(Vector3.BACK, 0.04))
	a.warna = Color(0.85, 0.8, 0.72)
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3: return _di(P_PERBAN, fposmod(_sudut(p, n, Vector3.ZERO) / TAU + 1.5, 1.0), -p.y * 2.6)
	for g: Array in [[0.012, 0.06, 0.062, 0.036, 0.012], [-0.022, 0.06, 0.06, 0.03, -0.01], [-0.085, 0.066, 0.054, 0.034, 0.012], [-0.125, 0.064, 0.054, 0.03, -0.014], [-0.255, 0.059, 0.046, 0.034, -0.012], [-0.355, 0.055, 0.040, 0.04, 0.012], [-0.385, 0.056, 0.041, 0.026, -0.012]]:
		_gelang(a, float(g[0]), 0.001, 0.0, float(g[1]), float(g[2]), float(g[3]), float(g[4]), 8, 1.0)
	return a.jadi()


## Kaki telanjang dengan jari terpisah. lipat memutar kaki ke dalam.
static func _telapak(s: float, w: Color, lipat: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var b: Basis = Basis(Vector3.UP, lipat * s)
	a.warna = w
	a.uv_khusus = _rata(P_KULIT, Vector3(4, 0, 0), Vector3(0, -1.5, 3.4), 0.5, 0.55)
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.060, 0.021, -0.044, 0.0], [0.036, 0.029, -0.012, 0.0], [-0.012, 0.031, 0.012, 0.001], [-0.055, 0.035, -0.022, 0.002], [-0.100, 0.043, -0.044, 0.002], [-0.128, 0.041, -0.053, 0.0]]:
		var i: PackedVector3Array = PackedVector3Array()
		for v: Vector2 in [Vector2(-0.9, 0.0), Vector2(-1.0, 0.35), Vector2(-0.45, 1.0), Vector2(0.35, 1.0), Vector2(1.0, 0.3), Vector2(0.9, 0.0)]:
			i.append(b * Vector3((v.x * float(r[1]) + float(r[3])) * s, lerpf(-0.075, float(r[2]), v.y), float(r[0])))
		c.append(i)
	a.sambung(c, [0.7, 0.9, 1.0, 1.0, 0.95, 0.85])
	for i: int in 5:
		var x: float = (-0.030 + float(i) * 0.0165) * s
		var l: float = [0.050, 0.044, 0.038, 0.032, 0.026][i]
		var r: float = 0.0125 if i == 0 else 0.0085
		a.batang(b * Vector3(x, -0.062, -0.118 + 0.004 * float(i)), b * Vector3(x * 1.08, -0.068, -0.122 - l + 0.004 * float(i)), [[0.0, r], [0.7, r * 0.95], [1.0, r * 0.45]], 4, [0.8, 1.0, 0.6])
	if s > 0.0:
		# Label nomor di jempol, ikut terseret.
		a.warna = Color.WHITE
		a.uv_khusus = Callable()
		a.pakai(Adonan.Sel.POLOS, Color("7d6a48"))
		_simpul(a, b * Vector3(-0.030, -0.052, -0.135), b * Vector3(-0.062, -0.064, -0.150), 0.003)
		a.warna = Color.WHITE
		a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return _di(P_LABEL, (-p.x - 0.05) * 13.0, (p.z + 0.19) * 16.0)
		a.pelat(PackedVector3Array([Vector3(-0.056, -0.070, -0.176), Vector3(-0.056, -0.070, -0.126), Vector3(-0.122, -0.068, -0.120), Vector3(-0.126, -0.068, -0.182)]), Vector3(0, 0.005, 0))
	return a.jadi()


# --- Baju rumah sakit -------------------------------------------------------------------

static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Atasan yang melorot dan menumpuk di pinggang, lalu rok pendek yang robek.
	var kolom: int = 14
	var robek: Array = [0.0, 0.03, -0.03, 0.02, -0.05, 0.0, -0.02, 0.03, -0.04, 0.02, 0.05, 0.075, 0.03, 0.06]
	var c: Array[PackedVector3Array] = []
	var t: Array[float] = []
	for r: Array in [[0.105, 0.128, 0.094, 0.0, 0.7], [0.088, 0.158, 0.122, 0.006, 1.0], [0.048, 0.170, 0.134, 0.009, 0.95], [0.012, 0.150, 0.114, 0.003, 0.5], [-0.05, 0.172, 0.134, 0.008, 0.95], [-0.135, 0.190, 0.152, 0.014, 0.8]]:
		var i: PackedVector3Array = PackedVector3Array()
		for k: int in kolom:
			var s: float = TAU * float(k) / float(kolom)
			var l: float = float(r[3]) * (1.0 if k % 2 == 0 else -1.0)
			var y: float = float(r[0]) + (float(robek[k]) if float(r[0]) < -0.1 else 0.012 * sin(s * 2.0 + 1.0) if float(r[0]) > 0.03 else 0.0)
			i.append(Vector3(sin(s) * (float(r[1]) + l), y, 0.004 - cos(s) * (float(r[2]) + l)))
		c.append(i)
		t.append(float(r[4]))
	a.uv_khusus = _linen(Vector3.ZERO, 0.11, 0.42)
	_lembar(a, c, Vector3(0, 0, 0.004), 0.011, true, t)
	# Tali pinggang dua lilit dengan simpul di kanan depan.
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Color("6a543a"))
	for g: Array in [[0.02, 0.008], [0.002, -0.009]]:
		_gelang(a, float(g[0]), 0.0, 0.004, 0.162, 0.127, 0.015, float(g[1]), 14)
	a.balok(Vector3(0.062, 0.006, -0.128), Vector3(0.036, 0.034, 0.028), Basis(Vector3.BACK, 0.5))
	a.batang(Vector3(0.056, -0.004, -0.136), Vector3(0.044, -0.15, -0.166), [[0.0, 0.007], [0.9, 0.006], [1.0, 0.010]], 4, [0.8, 1.0, 0.9])
	a.batang(Vector3(0.070, -0.004, -0.134), Vector3(0.082, -0.11, -0.164), [[0.0, 0.007], [0.88, 0.006], [1.0, 0.010]], 4, [0.8, 1.0, 0.9])
	return a.jadi()


## Lembar kain bergelombang yang menggantung. Titik nolnya di tengah tepi atas.
static func _tirai(a: Adonan, lebar0: float, lebar1: float, panjang: float, ke: float, maju: float, kolom: int, robek: Array) -> void:
	var c: Array[PackedVector3Array] = []
	for j: int in 5:
		var v: float = float(j) / 4.0
		var i: PackedVector3Array = PackedVector3Array()
		for k: int in kolom:
			var u: float = float(k) / float(kolom - 1) * 2.0 - 1.0
			var l: float = lerpf(0.004, 0.017, v) * (1.0 if k % 2 == 0 else -1.0)
			var y: float = 0.03 - panjang * v + (float(robek[k]) * v * v)
			i.append(Vector3(u * lerpf(lebar0, lebar1, v) * 0.5, y, ke * (0.004 + maju * v + l - absf(u) * absf(u) * 0.045)))
		c.append(i)
	_lembar(a, c, Vector3(0, 0, -ke * 0.4), 0.009, false, [0.6, 0.9, 1.0, 0.92, 0.7])


static func _kain_depan() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(0.36 + p.x * 2.5, clampf((0.06 - p.y) / 0.5, 0.01, 0.985), float(LINEN))
	_tirai(a, 0.20, 0.23, 0.44, -1.0, 0.035, 7, [0.10, -0.02, 0.05, -0.05, 0.03, -0.03, 0.09])
	return a.jadi()


static func _kain_belakang() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(0.8 + p.x * 2.5, clampf((0.06 - p.y) / 0.56, 0.01, 0.985), float(LINEN))
	_tirai(a, 0.29, 0.36, 0.50, 1.0, 0.075, 9, [0.12, 0.02, 0.08, -0.03, 0.05, -0.05, 0.02, -0.02, 0.07])
	return a.jadi()


## Lengan baju kosong yang terkulai di pinggul kiri.
static func _lengan_baju() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.05, 0.02, 0.008, 0.006], [0.015, 0.0, 0.03, 0.018], [-0.05, -0.012, 0.04, 0.015], [-0.13, -0.022, 0.034, 0.013], [-0.21, -0.012, 0.045, 0.015], [-0.29, -0.02, 0.054, 0.014]]:
		var i: PackedVector3Array = PackedVector3Array()
		for k: int in 6:
			var s: float = TAU * float(k) / 6.0
			i.append(Vector3(float(r[1]) + sin(s) * float(r[3]), float(r[0]) + (0.03 * sin(float(k) * 2.4) if float(r[0]) < -0.25 else 0.0), -cos(s) * float(r[2])))
		c.append(i)
	a.uv_khusus = _linen(Vector3(-0.014, 0, 0), 0.06, 0.42, 0.6)
	_lembar(a, c, Vector3(-0.014, 0, 0), 0.008, true, [0.5, 0.95, 1.0, 0.8, 1.0, 0.7])
	return a.jadi()


# --- Gergaji --------------------------------------------------------------------------

## Gergaji amputasi berbingkai lengkung. Genggaman di titik nol, bilah ke -Y, gigi di depan.
static func _gergaji() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.PANEL, Color(1.25, 1.0, 0.85), 7.0)
	a.batang(Vector3(0, 0.085, 0.018), Vector3(0, -0.075, 0.0), [[0.0, 0.014], [0.08, 0.023], [0.25, 0.018], [0.55, 0.021], [0.85, 0.016], [1.0, 0.022]], 6, [0.8, 1.0, 0.9, 1.0, 0.9, 1.0])
	a.warna = Color.WHITE
	_sabuk_uv(a, 0.012)
	_gelang(a, 0.012, 0.0, 0.008, 0.026, 0.028, 0.022, 0.008, 6)
	_sabuk_uv(a, -0.03)
	_gelang(a, -0.03, 0.0, 0.004, 0.026, 0.028, 0.024, -0.008, 6)
	# Bingkai besi: punggungnya melengkung menjauh dari bilah.
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return _di(P_BESI, -p.y * 1.25, 0.5 + p.x * 20.0 + p.z * 4.0)
	a.balok(Vector3(0, -0.088, 0.008), Vector3(0.026, 0.026, 0.124))
	var lengkung: Array[Vector3] = [Vector3(0, -0.085, 0.066), Vector3(0, -0.20, 0.096), Vector3(0, -0.42, 0.104), Vector3(0, -0.62, 0.086), Vector3(0, -0.752, 0.038), Vector3(0, -0.772, -0.030)]
	for i: int in lengkung.size() - 1:
		var arah: Vector3 = (lengkung[i + 1] - lengkung[i]).normalized() * 0.006
		a.batang(lengkung[i] - arah, lengkung[i + 1] + arah, [[0.0, 0.022, 0.022], [1.0, 0.022, 0.022]], 4, [1.15, 1.35])
	# Mur bersayap yang menegangkan bilahnya.
	a.batang(Vector3(0, -0.765, -0.040), Vector3(0, -0.80, -0.040), [[0.0, 0.013], [1.0, 0.009]], 5)
	a.balok(Vector3(0, -0.786, -0.040), Vector3(0.050, 0.014, 0.008))
	# Bilah lebar dengan gigi kasar, dan dua giginya patah.
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return _di(P_BILAH, (-p.y - 0.09) / 0.68, (p.z + 0.088) / 0.075)
	a.warna = Color(1.2, 1.2, 1.25)
	a.balok(Vector3(0, -0.43, -0.034), Vector3(0.013, 0.665, 0.074))
	a.uv_khusus = func(_p: Vector3, _n: Vector3) -> Vector3: return _di(P_BESI, 0.5, 0.5)
	a.warna = Color(1.9, 1.9, 2.0)
	for i: int in 12:
		if i == 4 or i == 9:
			continue
		var y: float = -0.103 - float(i) * 0.0545
		for s: float in [-1.0, 1.0]:
			a.segitiga(Vector3(0.006 * s, y, -0.069), Vector3(0.006 * s, y - 0.0545, -0.069), Vector3(0, y - 0.039, -0.122), Vector3(s, 0, 0), a.warna, a.warna, Color(1.5, 0.3, 0.26) if i % 3 != 1 else a.warna * 1.3)
	var putar: Basis = Basis(Vector3.UP, 0.66)
	for i: int in a._v.size():
		a._v[i] = putar * a._v[i]
		a._n[i] = putar * a._n[i]
	return a.jadi()


# --- Gerak ----------------------------------------------------------------------------

## Menulis pose dengan tangan dan senjata dihitung dari badan yang tegak, supaya tetap
## menggantung ke bawah walaupun dadanya condong.
static func _pose(isi: Dictionary) -> Array[Vector3]:
	var miring: float = deg_to_rad((isi.get("pinggul_r", Vector3.ZERO) as Vector3).x + (isi.get("badan", Vector3.ZERO) as Vector3).x)
	var hasil: Dictionary = isi.duplicate()
	for k: String in ["ka", "ki", "bilah"]:
		if hasil.has(k):
			var v: Vector3 = hasil[k]
			hasil[k] = Vector3(v.x, v.y * cos(miring) + v.z * sin(miring), v.z * cos(miring) - v.y * sin(miring))
	return Rangka.tulis(hasil)


static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"datang":
			return _datang(u, t)
		"gergaji":
			return _serang_gergaji(u, t)
		"terjang":
			return _serang_terjang(u, t)
		"balik":
			return _serang_balik(u, t)
		"putar":
			return _serang_putar(u, t)
		"limbung":
			return _limbung(t)
	return _jalan(u, t)


## Kaki kiri melangkah jauh, lalu kaki kanan diseret menyusul dengan jarinya menggores lantai.
static func _jalan(fase: float, t: float) -> Array[Vector3]:
	fase = fposmod(fase, 1.0)
	var kiri: Vector3
	var kanan: Vector3
	var jinjit: Vector3 = Vector3.ZERO
	if fase < 0.6:
		var a: float = fase / 0.6
		kiri = Vector3(-0.11, 0.075, lerpf(0.34, -0.34, a))
		jinjit.y = smoothstep(0.75, 1.0, a) * 28.0
		kiri.y += smoothstep(0.75, 1.0, a) * 0.05
		var b: float = smoothstep(0.1, 1.0, a)
		kanan = Vector3(0.15, 0.075 + 0.062 * sin(PI * clampf(a * 1.15, 0.0, 1.0)), lerpf(-0.36, 0.08, b))
		jinjit.x = 42.0 * sin(PI * clampf(a * 1.15, 0.0, 1.0)) + 6.0
	else:
		var a: float = (fase - 0.6) / 0.4
		kiri = Vector3(-0.11, 0.075 + 0.05 * (1.0 - a) + sin(a * PI) * 0.13, lerpf(-0.34, 0.34, smoothstep(0.0, 1.0, a)))
		jinjit.y = lerpf(28.0, -12.0, a)
		kanan = Vector3(0.15, 0.075, lerpf(0.08, -0.36, a))
		jinjit.x = smoothstep(0.6, 1.0, a) * 6.0
	var s: float = sin(fase * TAU)
	var k: float = cos(fase * TAU)
	# Badan jatuh ke lengan yang berat, lalu ditarik tegak lagi saat bertumpu di kaki mati.
	var jatuh: float = 0.5 + 0.5 * sin((fase - 0.05) * TAU)
	return _pose({
		"pinggul": Vector3(lerpf(0.03, -0.035, jatuh), -0.085 - 0.045 * (1.0 - jatuh), 0.0), "pinggul_r": Vector3(8, k * 11.0, lerpf(-7.0, 5.0, jatuh)),
		"badan": Vector3(27.0 + 6.0 * (1.0 - jatuh), -k * 18.0 - 4.0, lerpf(3.0, 17.0, jatuh)),
		"kepala": Vector3(-47.0 + sin(t * 1.9) * 3.0, sin(t * 1.3) * 7.0 + 6.0, 14.0 + s * 6.0 + sin(t * 2.3) * 3.0), "lain": Vector3(0, 0.3 + absf(sin(t * 3.0)) * 0.12, 0),
		"ka": Vector3(0.24, -0.44, -0.14 + k * 0.08), "ki": Vector3(-0.12 - 0.04 * jatuh, -0.52, 0.14 - k * 0.27), "bilah": Vector3(0.62, -0.7, -0.22 + k * 0.12),
		"kaki_ka": kanan, "kaki_ki": kiri, "telapak": jinjit})


## Tergeletak, tangan besarnya mendorong lantai, lalu badannya diangkat dan kepala menyusul.
static func _datang(u: float, t: float) -> Array[Vector3]:
	return Gerak.deret([
		[0.0, _pose({"pinggul": Vector3(0, -0.80, -0.1), "pinggul_r": Vector3(62, 0, 6), "badan": Vector3(28, -8, 10), "kepala": Vector3(34, 0, 34), "lain": Vector3(0, 0.3, 0),
			"ka": Vector3(0.3, -0.12, 0.3), "ki": Vector3(-0.3, -0.12, 0.34), "bilah": Vector3(1.0, -0.05, 0.4), "kaki_ka": Vector3(0.22, 0.10, -0.62), "kaki_ki": Vector3(-0.2, 0.08, -0.34), "telapak": Vector3(70, 50, 0)})],
		[0.4, _pose({"pinggul": Vector3(0.02, -0.44, -0.16), "pinggul_r": Vector3(48, 10, 0), "badan": Vector3(34, 14, 14), "kepala": Vector3(38, 0, 38), "lain": Vector3(0, 0.4, 0),
			"ka": Vector3(0.24, -0.34, -0.1), "ki": Vector3(-0.14, -0.42, 0.24), "bilah": Vector3(0.9, -0.35, -0.3), "kaki_ka": Vector3(0.2, 0.13, -0.5), "kaki_ki": Vector3(-0.16, 0.075, 0.12), "telapak": Vector3(45, 0, 0)})],
		[0.72, _pose({"pinggul": Vector3(-0.02, -0.16, 0.0), "pinggul_r": Vector3(22, 6, 4), "badan": Vector3(44, 4, 16), "kepala": Vector3(36, 0, 40), "lain": Vector3(0, 0.1, 0),
			"ka": Vector3(0.14, -0.5, 0.0), "ki": Vector3(-0.08, -0.56, 0.1), "bilah": Vector3(0.5, -0.8, 0.1), "kaki_ka": Vector3(0.16, 0.1, -0.3), "kaki_ki": Vector3(-0.12, 0.075, 0.2), "telapak": Vector3(25, 0, 0)})],
		[0.86, _pose({"pinggul": Vector3(0, -0.06, -0.05), "pinggul_r": Vector3(-4, 0, 0), "badan": Vector3(4, 0, 4), "kepala": Vector3(-30, 0, 26), "lain": Vector3(0, 0.55, 0),
			"ka": Vector3(0.22, -0.44, -0.1), "ki": Vector3(-0.22, -0.5, -0.06), "bilah": Vector3(0.6, -0.7, -0.1), "kaki_ka": Vector3(0.15, 0.08, -0.25), "kaki_ki": Vector3(-0.12, 0.075, 0.26)})],
		[1.0, _jalan(0.0, t)]], u)


## Ayunan dari atas: gergaji ditarik ke belakang kepala, lengan besar menunjuk ke korban.
static func _serang_gergaji(u: float, t: float) -> Array[Vector3]:
	return Gerak.deret([
		[0.0, _jalan(0.0, t)],
		[0.45, _pose({"pinggul": Vector3(0.02, -0.20, -0.06), "pinggul_r": Vector3(12, -22, 0), "badan": Vector3(26, -26, -6), "kepala": Vector3(-26, 40, 10), "lain": Vector3(0, 0.25, 0),
			"ka": Vector3(0.30, -0.22, -0.30), "ki": Vector3(-0.06, -0.44, 0.34), "bilah": Vector3(0.7, -0.2, -0.8), "kaki_ka": Vector3(0.18, 0.09, -0.36), "kaki_ki": Vector3(-0.13, 0.075, 0.22), "telapak": Vector3(18, 0, 0)})],
		[0.85, _pose({"pinggul": Vector3(0.05, -0.04, -0.12), "pinggul_r": Vector3(-10, -32, -6), "badan": Vector3(-16, -32, -10), "kepala": Vector3(6, 56, 16), "lain": Vector3(0, 0.5, 0),
			"ka": Vector3(0.24, 0.46, -0.10), "ki": Vector3(-0.42, -0.34, 0.26), "bilah": Vector3(0.45, 0.85, -0.5), "kaki_ka": Vector3(0.18, 0.075, -0.30), "kaki_ki": Vector3(-0.13, 0.20, 0.26), "telapak": Vector3(6, -14, 0)})],
		[1.0, _pose({"pinggul": Vector3(0.06, -0.03, -0.15), "pinggul_r": Vector3(-13, -36, -8), "badan": Vector3(-20, -36, -12), "kepala": Vector3(8, 62, 18), "lain": Vector3(0, 0.6, 0),
			"ka": Vector3(0.24, 0.49, -0.12), "ki": Vector3(-0.46, -0.30, 0.24), "bilah": Vector3(0.72, 0.8, -0.4), "kaki_ka": Vector3(0.18, 0.075, -0.32), "kaki_ki": Vector3(-0.13, 0.26, 0.28), "telapak": Vector3(6, -18, 0)})],
		[1.28, _pose({"pinggul": Vector3(0, -0.17, 0.18), "pinggul_r": Vector3(16, 10, 0), "badan": Vector3(30, 20, 4), "kepala": Vector3(-32, -22, 14), "lain": Vector3(0, 0.5, 0),
			"ka": Vector3(-0.02, 0.02, 0.58), "ki": Vector3(-0.30, -0.42, -0.16), "bilah": Vector3(0.0, 0.05, 1.0), "kaki_ka": Vector3(0.17, 0.15, -0.44), "kaki_ki": Vector3(-0.14, 0.075, 0.48), "telapak": Vector3(48, 0, 0)})],
		[1.6, _pose({"pinggul": Vector3(-0.02, -0.29, 0.20), "pinggul_r": Vector3(24, 26, 4), "badan": Vector3(44, 34, 8), "kepala": Vector3(-44, -40, 16), "lain": Vector3(0, 0.35, 0),
			"ka": Vector3(-0.22, -0.40, 0.36), "ki": Vector3(-0.34, -0.30, -0.36), "bilah": Vector3(-0.55, -0.42, 0.75), "kaki_ka": Vector3(0.17, 0.17, -0.48), "kaki_ki": Vector3(-0.14, 0.075, 0.48), "telapak": Vector3(56, 0, 0)})],
		[2.0, _pose({"pinggul": Vector3(-0.02, -0.29, 0.20), "pinggul_r": Vector3(24, 30, 4), "badan": Vector3(46, 40, 8), "kepala": Vector3(-44, -46, 20), "lain": Vector3(0, 0.25, 0),
			"ka": Vector3(-0.26, -0.44, 0.24), "ki": Vector3(-0.34, -0.36, -0.30), "bilah": Vector3(-0.8, -0.42, 0.4), "kaki_ka": Vector3(0.17, 0.17, -0.48), "kaki_ki": Vector3(-0.14, 0.075, 0.48), "telapak": Vector3(56, 0, 0)})],
		[2.5, _pose({"pinggul": Vector3(-0.02, -0.22, 0.10), "pinggul_r": Vector3(18, 14, 4), "badan": Vector3(44, 18, 12), "kepala": Vector3(-10, -16, 28), "lain": Vector3(0, 0.15, 0),
			"ka": Vector3(0.0, -0.52, 0.12), "ki": Vector3(-0.12, -0.55, 0.05), "bilah": Vector3(0.1, -0.75, 0.55), "kaki_ka": Vector3(0.16, 0.13, -0.40), "kaki_ki": Vector3(-0.12, 0.075, 0.40), "telapak": Vector3(38, 0, 0)})],
		[3.0, _jalan(0.0, t)]], u)


## Terjangan: merendah bertumpu pada tangan besar, lalu melesat dengan bahu kiri di depan.
static func _serang_terjang(u: float, t: float) -> Array[Vector3]:
	return Gerak.deret([
		[0.0, _jalan(0.0, t)],
		[0.7, _pose({"pinggul": Vector3(0.04, -0.34, -0.16), "pinggul_r": Vector3(26, -26, 0), "badan": Vector3(32, -30, 6), "kepala": Vector3(-46, 50, 10), "lain": Vector3(0, 0.3, 0),
			"ka": Vector3(0.40, -0.10, -0.30), "ki": Vector3(-0.20, -0.52, 0.22), "bilah": Vector3(0.8, 0.12, -0.75), "kaki_ka": Vector3(0.22, 0.15, -0.52), "kaki_ki": Vector3(-0.17, 0.075, 0.16), "telapak": Vector3(48, 0, 0)})],
		[1.0, _pose({"pinggul": Vector3(0.05, -0.42, -0.22), "pinggul_r": Vector3(30, -30, 0), "badan": Vector3(34, -36, 6), "kepala": Vector3(-52, 58, 14), "lain": Vector3(0, 0.55, 0),
			"ka": Vector3(0.44, 0.16, -0.26), "ki": Vector3(-0.24, -0.50, 0.28), "bilah": Vector3(1.0, 0.5, -0.35), "kaki_ka": Vector3(0.24, 0.16, -0.58), "kaki_ki": Vector3(-0.18, 0.075, 0.12), "telapak": Vector3(52, 0, 0)})],
		[1.2, _pose({"pinggul": Vector3(0, -0.24, 0.24), "pinggul_r": Vector3(34, -14, 0), "badan": Vector3(30, -12, 10), "kepala": Vector3(-50, 26, 16), "lain": Vector3(0, 0.6, 0),
			"ka": Vector3(0.40, -0.02, 0.24), "ki": Vector3(-0.18, -0.20, 0.44), "bilah": Vector3(0.9, 0.0, 0.5), "kaki_ka": Vector3(0.16, 0.24, -0.62), "kaki_ki": Vector3(-0.14, 0.075, 0.50), "telapak": Vector3(64, 0, 0)})],
		[1.45, _pose({"pinggul": Vector3(0, -0.20, 0.26), "pinggul_r": Vector3(28, 14, 0), "badan": Vector3(30, 22, 6), "kepala": Vector3(-46, -28, 14), "lain": Vector3(0, 0.55, 0),
			"ka": Vector3(0.02, -0.04, 0.58), "ki": Vector3(-0.38, -0.26, -0.20), "bilah": Vector3(-0.1, 0.0, 1.0), "kaki_ka": Vector3(0.15, 0.10, 0.38), "kaki_ki": Vector3(-0.14, 0.16, -0.46), "telapak": Vector3(0, 55, 0)})],
		[2.0, _pose({"pinggul": Vector3(-0.02, -0.28, 0.20), "pinggul_r": Vector3(26, 30, 2), "badan": Vector3(38, 44, 6), "kepala": Vector3(-42, -56, 18), "lain": Vector3(0, 0.35, 0),
			"ka": Vector3(-0.32, -0.26, 0.30), "ki": Vector3(-0.36, -0.24, -0.32), "bilah": Vector3(-1.0, -0.2, 0.12), "kaki_ka": Vector3(0.18, 0.09, 0.30), "kaki_ki": Vector3(-0.15, 0.14, -0.44), "telapak": Vector3(0, 48, 0)})],
		[2.45, _pose({"pinggul": Vector3(-0.02, -0.26, 0.08), "pinggul_r": Vector3(22, 14, 4), "badan": Vector3(46, 16, 12), "kepala": Vector3(0, -10, 30), "lain": Vector3(0, 0.15, 0),
			"ka": Vector3(0.0, -0.50, 0.16), "ki": Vector3(-0.12, -0.54, 0.08), "bilah": Vector3(0.0, -0.7, 0.6), "kaki_ka": Vector3(0.18, 0.09, 0.14), "kaki_ki": Vector3(-0.14, 0.10, -0.24), "telapak": Vector3(0, 24, 0)})],
		[3.0, _jalan(0.0, t)]], u)


## Tarikan balik: badan memilin ke kiri sampai gergaji di belakang pinggul, lalu disentak.
static func _serang_balik(u: float, t: float) -> Array[Vector3]:
	return Gerak.deret([
		[0.0, _serang_gergaji(2.0, t)],
		[0.7, _pose({"pinggul": Vector3(-0.05, -0.27, 0.0), "pinggul_r": Vector3(14, 36, 6), "badan": Vector3(26, 52, 12), "kepala": Vector3(-28, -74, 8), "lain": Vector3(0, 0.45, 0),
			"ka": Vector3(-0.22, -0.20, 0.44), "ki": Vector3(-0.36, -0.30, -0.26), "bilah": Vector3(-0.35, 0.15, 1.0), "kaki_ka": Vector3(0.17, 0.12, -0.34), "kaki_ki": Vector3(-0.16, 0.075, 0.34), "telapak": Vector3(32, 0, 0)})],
		[1.0, _pose({"pinggul": Vector3(-0.07, -0.30, -0.03), "pinggul_r": Vector3(14, 42, 8), "badan": Vector3(24, 52, 14), "kepala": Vector3(-34, -82, 6), "lain": Vector3(0, 0.6, 0),
			"ka": Vector3(-0.26, -0.12, 0.44), "ki": Vector3(-0.36, -0.28, -0.32), "bilah": Vector3(-0.4, 0.4, 1.0), "kaki_ka": Vector3(0.18, 0.13, -0.34), "kaki_ki": Vector3(-0.17, 0.075, 0.32), "telapak": Vector3(34, 0, 0)})],
		[1.3, _pose({"pinggul": Vector3(0.02, -0.18, 0.16), "pinggul_r": Vector3(10, 0, 0), "badan": Vector3(16, -4, 0), "kepala": Vector3(-20, 4, 12), "lain": Vector3(0, 0.6, 0),
			"ka": Vector3(0.10, -0.06, 0.56), "ki": Vector3(-0.44, -0.12, 0.14), "bilah": Vector3(0.15, 0.05, 1.0), "kaki_ka": Vector3(0.17, 0.09, 0.34), "kaki_ki": Vector3(-0.14, 0.15, -0.40), "telapak": Vector3(0, 48, 0)})],
		[1.65, _pose({"pinggul": Vector3(0.05, -0.13, 0.14), "pinggul_r": Vector3(2, -32, -4), "badan": Vector3(0, -44, -8), "kepala": Vector3(-8, 62, 16), "lain": Vector3(0, 0.45, 0),
			"ka": Vector3(0.44, 0.24, 0.12), "ki": Vector3(-0.22, -0.36, 0.34), "bilah": Vector3(1.0, 0.55, -0.05), "kaki_ka": Vector3(0.18, 0.09, 0.34), "kaki_ki": Vector3(-0.14, 0.15, -0.40), "telapak": Vector3(0, 52, 0)})],
		[2.0, _pose({"pinggul": Vector3(0.06, -0.12, 0.12), "pinggul_r": Vector3(0, -38, -6), "badan": Vector3(-4, -52, -10), "kepala": Vector3(-6, 70, 20), "lain": Vector3(0, 0.3, 0),
			"ka": Vector3(0.44, 0.32, -0.08), "ki": Vector3(-0.16, -0.40, 0.36), "bilah": Vector3(0.85, 0.6, -0.55), "kaki_ka": Vector3(0.18, 0.09, 0.34), "kaki_ki": Vector3(-0.14, 0.15, -0.40), "telapak": Vector3(0, 52, 0)})],
		[3.0, _jalan(0.0, t)]], u)


## Balasan: meringkuk memeluk gergajinya, lalu kedua lengan direntang. Putaran badannya
## dikerjakan program pada u 1 sampai 2.
static func _serang_putar(u: float, t: float) -> Array[Vector3]:
	var ringkuk: Array[Vector3] = _pose({"pinggul": Vector3(-0.02, -0.40, -0.04), "pinggul_r": Vector3(24, 14, 4), "badan": Vector3(44, 30, 8), "kepala": Vector3(10, -14, 22), "lain": Vector3(0, 0.05, 0),
		"ka": Vector3(-0.34, -0.22, 0.24), "ki": Vector3(0.26, -0.34, 0.34), "bilah": Vector3(-1.0, 0.15, -0.25), "kaki_ka": Vector3(0.24, 0.10, -0.24), "kaki_ki": Vector3(-0.22, 0.075, 0.16), "telapak": Vector3(26, 0, 0)})
	var rentang: Array[Vector3] = _pose({"pinggul": Vector3(-0.06, -0.33, 0.0), "pinggul_r": Vector3(-6, -10, -10), "badan": Vector3(-8, -24, -16), "kepala": Vector3(-26, 26, 18), "lain": Vector3(0, 0.62, 0),
		"ka": Vector3(0.56, 0.2, 0.0), "ki": Vector3(-0.48, -0.28, -0.1), "bilah": Vector3(1.0, 0.32, 0.05), "kaki_ka": Vector3(0.5, 0.1, -0.2), "kaki_ki": Vector3(-0.42, 0.075, 0.2), "telapak": Vector3(22, 0, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.5, ringkuk], [1.0, ringkuk], [1.22, rentang], [2.0, rentang], [3.0, _jalan(0.0, t)]], u)


static func _limbung(t: float) -> Array[Vector3]:
	return _pose({
		"pinggul": Vector3(0.05 + sin(t * 5.0) * 0.03, -0.17, -0.14), "pinggul_r": Vector3(-14, sin(t * 4.0) * 8.0, -4), "badan": Vector3(-22 + sin(t * 6.0) * 5.0, 12, 12 + sin(t * 5.0) * 7.0),
		"kepala": Vector3(-30, 0, 28 + sin(t * 7.0) * 12.0), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(0.42, -0.08, -0.10), "ki": Vector3(-0.34, -0.42, -0.18 + sin(t * 5.0) * 0.08), "bilah": Vector3(0.9, -0.35, 0.3),
		"kaki_ka": Vector3(0.24, 0.10, 0.22), "kaki_ki": Vector3(-0.18, 0.075, -0.24), "telapak": Vector3(-16, 14, 0)})
