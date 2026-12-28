extends RefCounted
## Tangan dan lengan bawah kerangka pemain, seukuran tangan orang dewasa: delapan tulang
## pergelangan, lima tulang telapak, empat belas ruas jari. Ada dua macam: menggenggam
## gagang pedang dalam empat kemiringan, dan lepas dari terbuka sampai mengepal longgar.
##
## Letaknya ditulis menurut tangannya sendiri, dihitung dari pergelangan: x ke sisi ibu
## jari, y ke ujung jari, z ke sisi telapak. _di() memindahkannya ke ruang potongan badan,
## yang memanjang ke -Y dengan telapak menghadap -Z, sekaligus membalik tangan kiri.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")

## Tiap baris: pusat, ukuran, dan miringnya. Empat yang pertama menempel di lengan bawah,
## dan yang keempat benjolan kecil di pangkal kelingking.
const PERGELANGAN: Array = [
	[Vector3(0.0165, 0.0095, 0.0015), Vector3(0.015, 0.014, 0.0145), 0.35], [Vector3(0.0035, 0.0075, 0.0005), Vector3(0.0135, 0.013, 0.0155), -0.1],
	[Vector3(-0.0095, 0.0095, 0.0), Vector3(0.0125, 0.0125, 0.013), -0.4], [Vector3(-0.0135, 0.0095, 0.0115), Vector3(0.0095, 0.0115, 0.009), 0.2],
	[Vector3(0.0225, 0.0225, 0.0055), Vector3(0.0125, 0.0125, 0.0125), 0.6], [Vector3(0.0115, 0.0245, 0.0), Vector3(0.0105, 0.0115, 0.0135), 0.15],
	[Vector3(0.0, 0.0225, 0.0), Vector3(0.0125, 0.0185, 0.0155), 0.0], [Vector3(-0.0125, 0.0235, 0.002), Vector3(0.013, 0.0145, 0.0145), -0.25]]
## Telunjuk, tengah, manis, kelingking: pangkal tulang telapak, buku jari, panjang ruasnya.
const PANGKAL: Array[Vector3] = [Vector3(0.0185, 0.034, 0.0), Vector3(0.0065, 0.035, -0.002), Vector3(-0.0055, 0.034, -0.001), Vector3(-0.0165, 0.032, 0.001)]
const BUKU: Array[Vector3] = [Vector3(0.0265, 0.0905, -0.001), Vector3(0.009, 0.093, -0.003), Vector3(-0.0085, 0.088, -0.002), Vector3(-0.025, 0.081, 0.001)]
const RUAS: Array = [[0.0385, 0.022, 0.016], [0.0425, 0.0258, 0.0172], [0.0395, 0.0245, 0.017], [0.0315, 0.0178, 0.0152]]
const TEBAL: Array[float] = [0.0074, 0.0063, 0.0052]
const GEMUK: Array[float] = [1.0, 1.0, 1.0, 0.86]
## Ibu jari: pangkalnya di pergelangan, lalu tebal ketiga ruasnya.
const IBU: Vector3 = Vector3(0.0205, 0.0215, 0.0075)
const TEBAL_IBU: Array[float] = [0.0083, 0.0072, 0.006]

## Titik tengah gagang di dalam kepalan, dan jari-jari gagangnya.
const GAGANG: Vector3 = Vector3(0.0, 0.076, 0.0235)
const GAGANG_JARI: float = 0.0135
## Kemiringan gagang melintasi telapak dalam radian: nol tegak lurus deret jari, dan makin
## besar makin searah lengan, seperti orang berjabat tangan.
const MIRING: Array[float] = [-0.15, 0.1, 0.35, 0.6]
## Paling jauh buku jari menekuk saat menggenggam, dan beda terjauh dengan jari sebelahnya.
const KEPAL: Array[float] = [0.84, 0.94, 1.02, 1.06]
const BEDA: float = 0.42
const IBU_GENGGAM: Array = [Vector3(0.014, 0.0345, 0.0235), Vector3(-0.014, 0.015, 0.0195), Vector3(-0.019, 0.006, -0.001)]

## Tangan lepas dari terbuka sampai mengepal longgar. Tiap tahap berisi tekukan buku, ruas
## tengah, dan ruas ujung, lalu rentang ke samping, dalam derajat dari telunjuk ke kelingking.
const LEPAS: Array = [
	[[4, 2, 3, 6], [8, 8, 9, 10], [4, 4, 5, 6], [9, 2, -6, -15]],
	[[14, 15, 18, 22], [18, 20, 22, 24], [9, 10, 11, 12], [6, 1, -4, -10]],
	[[22, 27, 32, 38], [30, 34, 38, 42], [14, 16, 18, 20], [3, 0, -2, -5]],
	[[58, 62, 66, 70], [88, 90, 92, 92], [48, 50, 50, 48], [1, 0, -1, -2]]]
const IBU_LEPAS: Array = [
	[Vector3(0.032, 0.026, 0.012), Vector3(0.0185, 0.0225, 0.004), Vector3(0.011, 0.0175, 0.002)],
	[Vector3(0.028, 0.029, 0.0155), Vector3(0.0135, 0.0248, 0.007), Vector3(0.0055, 0.019, 0.0045)],
	[Vector3(0.024, 0.03, 0.0185), Vector3(0.008, 0.0265, 0.01), Vector3(0.0, 0.0195, 0.0065)],
	[Vector3(0.0165, 0.0335, 0.0225), Vector3(-0.006, 0.022, 0.0185), Vector3(-0.013, 0.012, 0.0095)]]

## Pilinan lengan bawah tiap tahap, dalam radian. Tahap nol telapaknya menghadap ke depan.
const PILIN: float = 0.8
const TAHAP: int = 4

## Bentuk yang sudah jadi, dipakai bersama.
static var _simpan: Dictionary = {}


## Membuat semua bentuk di awal, supaya tidak tersendat saat pertama kali dipakai.
static func siapkan() -> void:
	for s: float in [1.0, -1.0]:
		for i: int in TAHAP:
			genggam(s, i)
			lepas(s, i)
			hasta(s, i)


## Titik tengah gagang di ruang potongan tangan. s: 1 kanan, -1 kiri.
static func gagang(s: float) -> Vector3:
	return _di(s, GAGANG)


## Kepalan yang memegang gagang dengan kemiringan MIRING[miring].
static func genggam(s: float, miring: int) -> ArrayMesh:
	var kunci: String = "g%d%d" % [int(s), miring]
	if not _simpan.has(kunci):
		var a: Adonan = _baru()
		_telapak(a, s)
		var paling: float = PI
		for i: int in 4:
			var lipat: Array[float] = _lilit(i, MIRING[miring], paling)
			paling = lipat[0] + BEDA
			_jari(a, s, i, lipat, 0.0)
		_ibu_jari(a, s, IBU_GENGGAM)
		_simpan[kunci] = a.jadi()
	return _simpan[kunci]


## Tangan kosong. tahap: 0 terbuka sampai 3 mengepal longgar.
static func lepas(s: float, tahap: int) -> ArrayMesh:
	var kunci: String = "l%d%d" % [int(s), tahap]
	if not _simpan.has(kunci):
		var a: Adonan = _baru()
		_telapak(a, s)
		for i: int in 4:
			var lipat: Array[float] = []
			for k: int in 3:
				lipat.append(deg_to_rad(float(LEPAS[tahap][k][i])))
			_jari(a, s, i, lipat, deg_to_rad(float(LEPAS[tahap][3][i])))
		_ibu_jari(a, s, IBU_LEPAS[tahap])
		_simpan[kunci] = a.jadi()
	return _simpan[kunci]


## Lengan bawah. Ujung sikunya tetap, ujung pergelangannya berputar bersama tangan, jadi
## tulang pengumpil menyilang di atas tulang hasta seperti lengan sungguhan.
static func hasta(s: float, pilin: int) -> ArrayMesh:
	var kunci: String = "h%d%d" % [int(s), pilin]
	if not _simpan.has(kunci):
		var a: Adonan = _baru()
		var b: Basis = Basis(Vector3.UP, float(pilin) * PILIN * s)
		a.batang(Vector3(0.011 * s, 0.0, 0.0), b * Vector3(0.016 * s, -0.25, -0.004), [
			[0.0, 0.0115], [0.045, 0.0165], [0.13, 0.0098], [0.5, 0.0092], [0.82, 0.0108], [0.945, 0.0186], [1.0, 0.0125]], 4, [0.8, 1.0, 0.86, 1.0, 0.86, 1.0, 0.8])
		a.batang(Vector3(-0.012 * s, 0.022, 0.012), b * Vector3(-0.012 * s, -0.245, 0.004), [
			[0.0, 0.0115], [0.06, 0.0178], [0.17, 0.0112], [0.5, 0.0082], [0.85, 0.0085], [0.955, 0.0128], [1.0, 0.0085]], 4, [0.8, 1.0, 0.86, 1.0, 0.86, 1.0, 0.8])
		_simpan[kunci] = a.jadi()
	return _simpan[kunci]


static func _baru() -> Adonan:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.TULANG, Color.WHITE, 3.2)
	return a


static func _di(s: float, p: Vector3) -> Vector3:
	return Vector3(p.x * s, -p.y, -p.z)


static func _telapak(a: Adonan, s: float) -> void:
	a.warna = Color(0.9, 0.88, 0.86)
	for t: Array in PERGELANGAN:
		a.balok(_di(s, t[0]), t[1], Basis(Vector3.BACK, float(t[2]) * s), 0.82)
	a.warna = Color.WHITE
	for i: int in 4:
		var g: float = GEMUK[i]
		a.batang(_di(s, PANGKAL[i]), _di(s, BUKU[i]), [[0.0, 0.0072 * g], [0.45, 0.005 * g], [0.86, 0.0084 * g], [1.0, 0.0062 * g]], 4, [0.8, 0.9, 1.0, 0.82])


## Satu ruas jari: kedua ujungnya membulat sedikit lewat sendinya, tengahnya ramping.
static func _ruas(a: Adonan, s: float, p: Vector3, q: Vector3, t: float, ujung: float) -> void:
	a.batang(_di(s, p), _di(s, q), [[-0.06, t * 0.6], [0.07, t], [0.5, t * 0.68], [0.92, t * ujung], [1.04, t * ujung * 0.6]], 4, [0.76, 1.0, 0.88, 1.0, 0.76])


## Jari i dengan tiga lipatan dalam radian. rentang: condong ke samping, ke ibu jari positif.
static func _jari(a: Adonan, s: float, i: int, lipat: Array[float], rentang: float) -> void:
	var p: Vector3 = BUKU[i]
	var sudut: float = 0.0
	for k: int in 3:
		sudut += lipat[k]
		var q: Vector3 = p + Vector3(sin(rentang) * cos(sudut), cos(rentang) * cos(sudut), sin(sudut)) * float(RUAS[i][k])
		_ruas(a, s, p, q, TEBAL[k] * GEMUK[i], 0.92 if k < 2 else 0.6)
		p = q


## geser: perpindahan tiap ruas ibu jari dari pangkalnya.
static func _ibu_jari(a: Adonan, s: float, geser: Array) -> void:
	var p: Vector3 = IBU
	for k: int in 3:
		var q: Vector3 = p + (geser[k] as Vector3)
		_ruas(a, s, p, q, TEBAL_IBU[k], 0.92 if k < 2 else 0.6)
		p = q


## Tiga lipatan jari i saat melilit gagang yang miring sebesar m. Tiap ruas menyinggung
## gagangnya dari sisi luar, sejauh sendi jari sungguhan masih bisa menekuk.
static func _lilit(i: int, m: float, paling: float) -> Array[float]:
	var pusat: Vector2 = Vector2(GAGANG.y + BUKU[i].x * tan(m), GAGANG.z)
	var jari: float = GAGANG_JARI / cos(m)
	var batas: Array[Vector2] = [Vector2(-0.1, minf(KEPAL[i], paling)), Vector2(0.15, 1.95), Vector2(0.2, 1.2)]
	var p: Vector2 = Vector2(BUKU[i].y, BUKU[i].z)
	var lipat: Array[float] = []
	var lalu: float = 0.0
	for k: int in 3:
		var d: Vector2 = pusat - p
		var tebal: float = TEBAL[k] * GEMUK[i] * (0.6 if k == 2 else 1.0)
		var sudut: float = d.angle() - asin(clampf((jari + tebal) / maxf(d.length(), 0.001), -1.0, 1.0))
		var l: float = clampf(wrapf(sudut - lalu, -PI, PI), batas[k].x, batas[k].y)
		lipat.append(l)
		lalu += l
		p += Vector2.from_angle(lalu) * float(RUAS[i][k])
	return lipat
