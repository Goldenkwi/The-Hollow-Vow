extends RefCounted
## Perabot yang mengisi tengah ruangan dan bangunan-bangunan di halaman. Aturannya sama
## dengan perabot.gd: nama fungsinya nama di denah.gd, titik nolnya di lantai, mukanya ke +z,
## dan u ukuran tabrakannya. Dipanggil lewat Perabot.buat.

const Tukang := preload("res://versi/3d-kota-bedah/scripts/view/dunia/tukang.gd")
const Perabot := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perabot.gd")
const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")

const P: int = Adonan.Sel.POLOS
const KAYU: int = Adonan.Sel.LANTAI
const PANEL: int = Adonan.Sel.PANEL
const TULANG: int = Adonan.Sel.TULANG
const LINEN: Color = Color(0.92, 0.9, 0.84, 0)
const NODA: Color = Color(0.36, 0.05, 0.05, 0)
const BATU: Color = Color(1.12, 1.1, 1.02, 0)
const ES: Color = Color(0.4, 0.58, 0.68, 0.3)
const ES_TEPI: Color = Color(0.86, 1.0, 1.08, 0.4)


# --- Bantu -------------------------------------------------------------------------------------

static func _geser(k: Tukang, p: Vector3, putar: float = 0.0) -> Transform3D:
	var lama: Transform3D = k.t
	k.t = k.t * Transform3D(Basis(Vector3.UP, putar), p)
	return lama


## Lembar kain yang jatuh: baris titik dari atas ke bawah, dua muka.
static func _kain(k: Tukang, p: Vector3, ke: Vector3, lebar: float, tinggi: float, ayun: float, benih: float, w: Color = LINEN) -> void:
	var a: Adonan = k.x
	var n: Vector3 = ke.cross(Vector3.UP)
	a.pakai(Tukang.KASA, w, 0.9)
	var lalu: Array[Vector3] = []
	for j: int in 4:
		var v: float = float(j) / 3.0
		var kini: Array[Vector3] = []
		for i: int in 8:
			var s: float = float(i) / 7.0
			var g: float = sin(s * 11.0 + benih) * ayun * (0.4 + v) + sin(benih * 3.0 + v * 2.0) * ayun * v
			kini.append(k.t * (p + ke * lebar * (s - 0.5) * (1.0 - 0.05 * v) - Vector3(0, tinggi * v * (1.0 + 0.07 * sin(benih + s * 5.0)), 0) + n * g))
		if j > 0:
			for i: int in 7:
				var gelap: float = 0.84 + 0.2 * cos((float(i) + 0.5) / 7.0 * 11.0 + benih) + 0.08 * Tukang.acak(benih + float(i) * 1.7 + float(j))
				var c: Color = Tukang.kali(w, gelap)
				a.segiempat(lalu[i], lalu[i + 1], kini[i + 1], kini[i], k.t.basis * n, c, c, Tukang.kali(c, 0.94), Tukang.kali(c, 0.94))
				a.segiempat(lalu[i], lalu[i + 1], kini[i + 1], kini[i], k.t.basis * -n, c, c, Tukang.kali(c, 0.94), Tukang.kali(c, 0.94))
		lalu = kini


## Noda tak beraturan di bidang tegak atau rebah.
static func _noda(k: Tukang, p: Vector3, u: Vector3, v: Vector3, r: float, benih: float, w: Color = NODA) -> void:
	var a: Adonan = k.x
	a.pakai(P, w, 1.0)
	var luar: Vector3 = k.t.basis * u.cross(v)
	# Pekat di tengah, lalu melebar tipis dan kecokelatan seperti yang meresap ke kain.
	var tepi: Color = w.lerp(Color(0.66, 0.46, 0.36, 0), 0.72)
	for i: int in 11:
		var q: Array[Vector3] = []
		for j: int in 2:
			var s: float = TAU * float(i + j) / 11.0
			var jauh: float = r * (0.7 + 0.62 * Tukang.acak(benih + float((i + j) % 11)))
			var ke: Vector3 = u * cos(s) + v * sin(s)
			q.append(k.t * (p + ke * jauh * 0.55))
			q.append(k.t * (p + ke * jauh))
		for n: Vector3 in [luar, -luar]:
			a.segitiga(k.t * p, q[0], q[2], n)
			a.segiempat(q[0], q[1], q[3], q[2], n, w, tepi, tepi, w)


## Tengkorak kecil untuk dinding tulang: jauh lebih ringan daripada yang di pustaka.
static func tengkorak_kecil(k: Tukang, p: Vector3, n: Vector3, r: float, benih: float) -> void:
	var a: Adonan = k.x
	var ke: Vector3 = Vector3.UP.cross(n).normalized()
	var g: float = 0.72 + 0.4 * Tukang.acak(benih)
	a.pakai(TULANG, Color(g, g * 0.95, g * 0.82, 0), 4.0)
	var c: Vector3 = k.t * p
	var kn: Vector3 = k.t.basis * ke
	var m: Vector3 = k.t.basis * n
	var titik: Array[Vector3] = []
	for s: Vector2 in [Vector2(-0.55, -0.95), Vector2(0.55, -0.95), Vector2(0.95, -0.1), Vector2(0.75, 0.75), Vector2(0.0, 1.05), Vector2(-0.75, 0.75), Vector2(-0.95, -0.1)]:
		titik.append(c + (kn * s.x + Vector3.UP * s.y) * r)
	var puncak: Vector3 = c + m * r * 0.95 + Vector3.UP * r * 0.2
	var pangkal: Color = Color(g * 0.42, g * 0.36, g * 0.28, 0)
	var tengah: Color = Color(g, g * 0.94, g * 0.8, 0)
	for i: int in 7:
		var p0: Vector3 = titik[i]
		var p1: Vector3 = titik[(i + 1) % 7]
		var q0: Vector3 = c + (p0 - c) * 0.74 + m * r * 0.7
		var q1: Vector3 = c + (p1 - c) * 0.74 + m * r * 0.7
		a.segiempat(p0, p1, q1, q0, (p0 + p1) * 0.5 - c + m * r * 0.3, pangkal, pangkal, tengah, tengah)
		a.segitiga(q0, q1, puncak, ((p0 + p1) * 0.5 - c) * 0.3 + m * r, tengah, tengah, Color(g * 1.1, g * 1.04, g * 0.9, 0))
	a.pakai(P, Color(0.05, 0.04, 0.04, 0), 1.0)
	for s: float in [-1.0, 1.0]:
		var o: Vector3 = c + m * r * 0.86 + (kn * 0.36 * s - Vector3.UP * 0.06) * r
		a.segitiga(o - kn * r * 0.2 + Vector3.UP * r * 0.16, o + kn * r * 0.2 + Vector3.UP * r * 0.16, o - Vector3.UP * r * 0.22, m)
	var h: Vector3 = c + m * r * 0.9 - Vector3.UP * r * 0.34
	a.segitiga(h + Vector3.UP * r * 0.12, h - kn * r * 0.1 - Vector3.UP * r * 0.08, h + kn * r * 0.1 - Vector3.UP * r * 0.08, m)


## Dinding tulang: ujung-ujung tulang paha yang disusun rapi, diselingi baris tengkorak.
static func dinding_tulang(k: Tukang, o: Vector3, ke: Vector3, n: Vector3, panjang: float, tinggi: float, benih: float) -> void:
	var a: Adonan = k.x
	a.pakai(P, Color(0.13, 0.105, 0.085, 0), 1.0)
	a.segiempat(k.t * (o + n * 0.02), k.t * (o + ke * panjang + n * 0.02), k.t * (o + ke * panjang + n * 0.02 + Vector3(0, tinggi, 0)), k.t * (o + n * 0.02 + Vector3(0, tinggi, 0)), k.t.basis * n)
	var y: float = 0.1
	var baris: int = 0
	var ceruk: Array[float] = []
	if panjang > 4.0:
		var c: float = 1.6 + 0.8 * Tukang.acak(benih)
		while c < panjang - 0.9:
			ceruk.append(c)
			c += 2.7 + 1.2 * Tukang.acak(benih + c)
	var b: Basis = Basis(ke, Vector3.UP, ke.cross(Vector3.UP))
	for c: float in ceruk:
		# Ceruk dengan ambang batu, satu kepala yang dipilih, dan lilinnya.
		var p: Vector3 = o + ke * c + n * 0.08
		k.cat(Tukang.PAHAT, Color(0.92, 0.88, 0.78, 0), 1.0)
		k.blok(p + Vector3(0, 0.98, 0), Vector3(1.04, 0.1, 0.3), b)
		k.blok(p + Vector3(0, 1.74, 0), Vector3(1.1, 0.14, 0.24), b)
		for s: float in [-1.0, 1.0]:
			k.blok(p + ke * s * 0.48 + Vector3(0, 1.36, 0), Vector3(0.1, 0.7, 0.22), b)
		tengkorak_kecil(k, p + Vector3(0, 1.21, 0) + n * 0.02, n, 0.17, benih + c)
		k.lilin(p + ke * 0.3 + Vector3(0, 1.03, 0) + n * 0.04, 0.17, 0.028)
		k.lilin(p - ke * 0.32 + Vector3(0, 1.03, 0) + n * 0.02, 0.09, 0.03)
	var lewat: Callable = func(u: float, tinggi_kini: float) -> bool:
		for c: float in ceruk:
			if absf(u - c) < 0.56 and tinggi_kini > 0.86 and tinggi_kini < 1.84:
				return true
		return sin(u * 1.5 + benih) * sin(tinggi_kini * 2.1 + benih * 1.7) + 0.22 * sin(u * 6.0 + tinggi_kini * 9.0) > 0.9
	while y < tinggi - 0.05:
		if baris % 4 == 3:
			var m: int = int(panjang / 0.27)
			for i: int in m:
				var f: float = benih + float(i) * 1.31 + float(baris) * 7.7
				if Tukang.acak(f) > 0.07 and not lewat.call((float(i) + 0.5) * panjang / float(m), y):
					tengkorak_kecil(k, o + ke * (float(i) + 0.5) * panjang / float(m) + Vector3(0, y + 0.07, 0) + n * 0.05, (n + ke * (Tukang.acak(f * 3.0) - 0.5) * 0.7).normalized(), 0.115, f)
			y += 0.25
		else:
			var m: int = int(panjang / 0.158)
			for i: int in m:
				var f: float = benih + float(i) * 2.17 + float(baris) * 3.9
				if lewat.call((float(i) + 0.5) * panjang / float(m + 1), y):
					continue
				var g: float = 0.62 + 0.5 * Tukang.acak(f)
				var terang: Color = Color(g, g * 0.93, g * 0.78, 0)
				var gelap: Color = Color(g * 0.34, g * 0.28, g * 0.21, 0)
				a.pakai(TULANG, terang, 5.0)
				var tonjol: float = 0.045 + 0.04 * Tukang.acak(f * 1.9)
				var c: Vector3 = k.t * (o + ke * (float(i) + 0.5 + 0.5 * float(baris % 2)) * panjang / float(m + 1) + Vector3(0, y, 0) + n * 0.03)
				var u: Vector3 = k.t.basis * ke * 0.09
				var v: Vector3 = Vector3(0, 0.08, 0)
				var luar: Vector3 = k.t.basis * n
				var ujung: Vector3 = c + luar * tonjol + u * (Tukang.acak(f * 2.3) - 0.5) * 0.5 + v * (Tukang.acak(f * 3.1) - 0.3) * 0.5
				# Ujung tulang paha: bonggol bersegi enam yang menonjol dari gelap.
				var tepi: Array[Vector3] = [c - u, c - v - u * 0.45, c - v + u * 0.45, c + u, c + v + u * 0.4, c + v * 0.94 - u * 0.5]
				for j: int in 6:
					a.segitiga(tepi[j], tepi[(j + 1) % 6], ujung, (tepi[j] + tepi[(j + 1) % 6]) * 0.5 - c + luar * 0.06, gelap, gelap, terang)
			y += 0.138
		baris += 1


## Peti mati sederhana, kepalanya di -z.
static func _peti(k: Tukang, p: Vector3, yaw: float, terang: float, salju: bool = false) -> void:
	var lama: Transform3D = _geser(k, p, yaw)
	var sudut: Array[Vector2] = [Vector2(-0.17, -1.0), Vector2(0.17, -1.0), Vector2(0.36, -0.45), Vector2(0.15, 1.0), Vector2(-0.15, 1.0), Vector2(-0.36, -0.45)]
	for l: Array in [[0.94, 0.21, 0.38, 0.92], [1.03, 0.425, 0.07, 1.14]]:
		var g: float = terang * float(l[3])
		k.cat(Tukang.PETI, Color(0.92 * g, 0.8 * g, 0.7 * g, 0), 1.2)
		var tepi: Array = []
		for s: Vector2 in sudut:
			tepi.append(Vector3(s.x * float(l[0]), l[1], s.y * float(l[0])))
		k.pelat(tepi, Vector3(0, l[2], 0))
	if salju:
		# Saljunya mengikuti bentuk tutup, dan salibnya menyembul.
		k.cat(P, Tukang.kali(Tukang.SALJU, 0.82))
		var tepi: Array = []
		for s: Vector2 in sudut:
			tepi.append(Vector3(s.x * 0.86, 0.48, s.y * 0.92))
		k.pelat(tepi, Vector3(0, 0.07, 0))
	k.cat(KAYU, Color(0.5 * terang, 0.4 * terang, 0.34 * terang, 0))
	var y: float = 0.53 if salju else 0.48
	k.blok(Vector3(0, y, -0.4), Vector3(0.42, 0.05, 0.09))
	k.blok(Vector3(0, y, -0.15), Vector3(0.09, 0.05, 1.05))
	k.gambar(Vector3(0, 0.22, 0.945), Vector3(0.12, 0, 0), Vector3(0, 0.07, 0), Adonan.Sel.LABEL)
	k.t = lama


# --- Dalam sekolah ---------------------------------------------------------------------------------

## Kerangka raksasa di tengah lobi, dirantai ke langit-langit di atas alas batu.
static func raksasa(k: Tukang, _u: Vector3, _f: float) -> void:
	k.cat(Tukang.PAHAT, BATU, 1.0)
	k.bubut(Vector3.ZERO, [[0.0, 0.98, 0.6], [0.17, 0.98], [0.18, 0.84, 0.9], [0.38, 0.84], [0.4, 0.68, 1.1], [0.54, 0.64]], 8, PI / 8.0)
	k.gambar(Vector3(0, 0.28, 0.79), Vector3(0.32, 0, 0), Vector3(0, 0.09, 0), Tukang.PLAKAT, Rect2(0, 0, 0.5, 0.25), Color(1.1, 1, 0.8, 0.16))
	k.tempel("kerangka", Tukang.letak(Vector3(0, 0.54, 0), PI, 0.0, 0.0, 1.66), Color(0.92, 0.84, 0.68))
	k.cat(P, Tukang.BESI)
	k.batang(Vector3(0, 0.5, -0.24), Vector3(0, 3.2, -0.24), 0.035, 6)
	k.batang(Vector3(-0.62, 2.62, -0.2), Vector3(0.62, 2.62, -0.2), 0.03, 5)
	for s: float in [-1.0, 1.0]:
		k.rantai(Vector3(s * 0.6, 2.62, -0.2), Vector3(s * 1.5, 3.9, -0.5), 0.05)
		k.rantai(Vector3(s * 0.36, 0.56, 0.1), Vector3(s * 0.7, 0.2, 0.5), 0.045)
	# Lentera di ujung rantai, dan lilin yang ditinggalkan murid di kakinya.
	k.lentera(Vector3(-1.05, 1.86, 0.3), 1.5, 3.0, 8.5)
	for i: int in 5:
		var s: float = 0.5 + float(i) * 0.55
		k.lilin(Vector3(cos(s) * 0.78, 0.4, sin(s) * 0.78), 0.08 + 0.1 * Tukang.acak(float(i) * 2.0), 0.026)
	k.terangi(Vector3(0.0, 0.8, 1.3), Tukang.EMAS, 1.9, 6.0, 1.0, 0.7)


static func tandu(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(KAYU, Tukang.KAYU)
	for s: float in [-1.0, 1.0]:
		k.batang(Vector3(s * u.x * 0.42, 0.3, -u.z * 0.56), Vector3(s * u.x * 0.42, 0.3, u.z * 0.56), 0.036, 5)
		for z: float in [-0.36, 0.36]:
			k.blok(Vector3(s * u.x * 0.42, 0.14, z * u.z), Vector3(0.07, 0.28, 0.07))
	k.cat(Tukang.KASA, Color(0.8, 0.74, 0.62, 0), 1.4)
	k.blok(Vector3(0, 0.3, 0), Vector3(u.x * 0.8, 0.04, u.z * 0.86))
	if Tukang.acak(f) < 0.6:
		k.tempel("terbungkus", Tukang.letak(Vector3(0, 0.32, 0), 0.0))
	else:
		k.tempel("mayat", Tukang.letak(Vector3(0, 0.44, 0.86), PI, PI * 0.5), Color(0.9, 0.96, 0.92))
	_noda(k, Vector3(0.2, 0.326, 0.5), Vector3.RIGHT, Vector3.FORWARD, 0.2, f)


## Bangku tunggu. Dua pasiennya masih menunggu dipanggil.
static func bangku_tunggu(k: Tukang, u: Vector3, f: float) -> void:
	Perabot.bangku(k, u, f)
	k.cat(KAYU, Tukang.KAYU)
	k.blok(Vector3(0, 0.86, -u.z * 0.44), Vector3(u.x, 0.2, 0.05), Basis(Vector3.RIGHT, -0.1))
	for s: float in [-1.0, 0.0, 1.0]:
		k.blok(Vector3(s * u.x * 0.46, 0.68, -u.z * 0.44), Vector3(0.07, 0.4, 0.05), Basis(Vector3.RIGHT, -0.1))
	k.tempel("duduk", Tukang.letak(Vector3(-0.72, 0.0, 0.0), PI), Color(1.0, 0.94, 0.8))
	k.tempel("duduk", Tukang.letak(Vector3(0.62, 0.0, 0.0), PI - 0.3), Color(0.86, 0.8, 0.68))
	# Kain perban di pangkuan yang satu, dan nomor antrean di yang lain.
	k.cat(Tukang.KASA, LINEN, 2.0)
	k.pelat([Vector3(-1.0, 0.62, 0.04), Vector3(-0.44, 0.62, 0.04), Vector3(-0.42, 0.56, 0.46), Vector3(-0.98, 0.54, 0.46)], Vector3(0, 0.03, 0))
	k.gambar(Vector3(0.62, 0.98, 0.17), Vector3(0.13, 0, 0), Vector3(0, 0.09, 0), Adonan.Sel.LABEL)


## Meja baca panjang di tengah ruang belajar, dengan bangku di kedua sisinya.
static func meja_panjang(k: Tukang, u: Vector3, f: float) -> void:
	Perabot._meja(k, Vector3(u.x, u.y, u.z * 0.72), Color(0.95, 0.78, 0.66, 0))
	for s: float in [-1.0, 1.0]:
		k.cat(KAYU, Tukang.KAYU_TUA)
		k.blok(Vector3(0, 0.44, s * u.z * 0.46), Vector3(u.x * 0.94, 0.06, 0.26))
		for x: float in [-0.4, 0.0, 0.4]:
			k.blok(Vector3(x * u.x, 0.21, s * u.z * 0.46), Vector3(0.07, 0.42, 0.22))
	for i: int in 6:
		var g: float = f + float(i) * 2.9
		var x: float = (float(i) - 2.5) * u.x * 0.155
		Perabot.lembar(k, Vector3(x, u.y + 0.012, (0.2 if i % 2 else -0.2)), PI * float(i % 2) + (Tukang.acak(g) - 0.5) * 0.7, Vector2(0.44, 0.32), [Tukang.KERTAS, Tukang.JIMAT, Tukang.LEMBAR][i % 3], Rect2(0.5 * float(i % 2), 0.0, 0.5, 0.5))
	# Kelasnya belum bubar: tiga murid masih duduk di depan bukunya.
	for p: Array in [[-0.27, 1.0, 0.12], [0.06, 1.0, -0.1], [0.27, -1.0, 0.16]]:
		k.tempel("duduk", Tukang.letak(Vector3(float(p[0]) * u.x, 0.0, float(p[1]) * u.z * 0.46), (0.0 if float(p[1]) > 0.0 else PI) + float(p[2])), Color(0.96, 0.88, 0.72))
	_susun_buku(k, Vector3(-u.x * 0.4, u.y, -0.1), 5, f)
	_susun_buku(k, Vector3(u.x * 0.16, u.y, -0.18), 3, f * 1.7)
	Perabot.tengkorak(k, Vector3(u.x * 0.16, u.y + 0.2, -0.18), 0.4, 1.05)
	Perabot.toples(k, Vector3(u.x * 0.42, u.y, 0.1), 0.12, 0.36, f * 2.0)
	k.gerombol(Vector3(-0.12, u.y, 0.0), 5, 2.4, 6.5)
	k.gerombol(Vector3(u.x * 0.34, u.y, -0.16), 3, 0.0)


static func _susun_buku(k: Tukang, p: Vector3, n: int, f: float) -> void:
	var y: float = 0.0
	for i: int in n:
		var g: float = f + float(i) * 3.3
		var h: float = 0.05 + 0.05 * Tukang.acak(g)
		var b: Basis = Basis(Vector3.UP, (Tukang.acak(g * 1.7) - 0.5) * 1.1)
		k.cat(P, [Color(0.36, 0.11, 0.1, 0), Color(0.24, 0.17, 0.11, 0), Color(0.12, 0.21, 0.19, 0), Color(0.42, 0.34, 0.21, 0)][int(Tukang.acak(g * 2.3) * 4.0) % 4])
		k.blok(p + Vector3(0, y + h * 0.5, 0), Vector3(0.34, h, 0.25), b)
		k.cat(Tukang.KERTAS, Color(0.86, 0.8, 0.66, 0), 2.0)
		k.blok(p + Vector3(0, y + h * 0.5, 0) + b * Vector3(0.012, 0, 0), Vector3(0.335, h * 0.7, 0.256), b)
		y += h


static func tumpuk_buku(k: Tukang, u: Vector3, f: float) -> void:
	_susun_buku(k, Vector3(-0.08, 0, -0.04), int(u.y / 0.08), f)
	_susun_buku(k, Vector3(0.2, 0, 0.2), 3, f * 2.1)
	k.lilin(Vector3(0.2, 0.22, 0.2), 0.12, 0.026, Tukang.acak(f) < 0.5)


static func bola_dunia(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(KAYU, Color(0.86, 0.66, 0.52, 0))
	for i: int in 3:
		var s: float = TAU * float(i) / 3.0
		k.batang(Vector3(0, 0.45, 0), Vector3(cos(s) * 0.34, 0.0, sin(s) * 0.34), 0.03, 4)
	k.bubut(Vector3(0, 0.42, 0), [[0.0, 0.07], [0.14, 0.05], [0.2, 0.08]], 6)
	k.cat(Tukang.KERTAS, Color(0.86, 0.72, 0.46, 0), 0.8)
	var o: Vector3 = Vector3(0, 0.98, 0)
	var r: float = u.x * 0.38
	k.bubut(o, [[-r * 0.98, r * 0.12, 0.6], [-r * 0.72, r * 0.7, 0.8], [-r * 0.2, r * 0.98], [r * 0.34, r * 0.94, 1.1], [r * 0.78, r * 0.6, 1.1], [r, r * 0.08]], 10)
	k.cat(P, Tukang.KUNINGAN)
	for i: int in 12:
		var s: float = TAU * float(i) / 12.0
		var t: float = TAU * float(i + 1) / 12.0
		k.batang(o + Vector3(cos(s) * r * 1.16, sin(s) * r * 1.16, 0), o + Vector3(cos(t) * r * 1.16, sin(t) * r * 1.16, 0), 0.016, 4)
		k.batang(o + Vector3(cos(s) * r * 1.2, 0, sin(s) * r * 1.2), o + Vector3(cos(t) * r * 1.2, 0, sin(t) * r * 1.2), 0.02, 4)


static func rak_ganda(k: Tukang, u: Vector3, f: float) -> void:
	for s: float in [0.0, PI]:
		var lama: Transform3D = _geser(k, Vector3(0, 0, u.z * 0.25 * (1.0 if s == 0.0 else -1.0)), s)
		Perabot.rak_buku(k, Vector3(u.x, u.y, u.z * 0.5), f + s * 3.0)
		k.t = lama


static func rak_ganda_bahan(k: Tukang, u: Vector3, f: float) -> void:
	for s: float in [0.0, PI]:
		var lama: Transform3D = _geser(k, Vector3(0, 0, u.z * 0.25 * (1.0 if s == 0.0 else -1.0)), s)
		Perabot.rak_bahan(k, Vector3(u.x, u.y, u.z * 0.5), f + s * 3.0)
		k.t = lama


## Meja bedah kayu: badan yang belum selesai dipelajari, tali pengikat, dan alatnya.
static func meja_bedah(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(KAYU, Color(0.86, 0.7, 0.6, 0))
	k.blok(Vector3(0, u.y - 0.12, 0), Vector3(u.x, 0.1, u.z))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * u.x * 0.48, u.y - 0.05, 0), Vector3(0.05, 0.1, u.z))
		k.cat(KAYU, Tukang.KAYU_TUA)
		k.blok(Vector3(0, (u.y - 0.16) * 0.5, s * u.z * 0.36), Vector3(u.x * 0.2, u.y - 0.16, 0.2), Basis.IDENTITY, 1.3)
		k.blok(Vector3(0, 0.05, s * u.z * 0.36), Vector3(u.x * 0.8, 0.1, 0.28))
		k.cat(KAYU, Color(0.86, 0.7, 0.6, 0))
	k.blok(Vector3(0, 0.42, 0), Vector3(0.12, 0.1, u.z * 0.7))
	k.tempel("mayat", Tukang.letak(Vector3(0, u.y + 0.06, 0.86), PI, PI * 0.5), Color(0.98, 1.0, 0.94))
	k.cat(P, Color(0.26, 0.15, 0.09, 0))
	for z: float in [-0.42, 0.56]:
		k.pelat([Vector3(-u.x * 0.5, u.y - 0.04, z - 0.03), Vector3(-0.24, u.y + 0.2, z - 0.03), Vector3(0.24, u.y + 0.2, z - 0.03), Vector3(u.x * 0.5, u.y - 0.04, z - 0.03)], Vector3(0, 0.012, 0.06))
	k.x = k.bangunan
	k.cat(P, Tukang.DARAH)
	k.x = k.benda
	_noda(k, Vector3(-0.36, u.y - 0.062, 0.1), Vector3.RIGHT, Vector3.FORWARD, 0.16, f)
	_noda(k, Vector3(0.34, u.y - 0.062, -0.3), Vector3.RIGHT, Vector3.FORWARD, 0.13, f * 1.7)
	Perabot.pisau(k, Vector3(0.36, u.y - 0.05, 0.3), 1.2, 0.24)
	Perabot.gergaji(k, Vector3(-0.38, u.y - 0.05, 0.66), 1.4)
	k.lilin(Vector3(-0.42, u.y - 0.07, -0.94), 0.2)
	k.lilin(Vector3(0.42, u.y - 0.07, -0.94), 0.14)
	k.terangi(Vector3(0, u.y + 1.0, 0), Tukang.EMAS, 1.8, 5.5, 0.8, 0.9)
	Perabot.ember(k, Vector3(0.44, 0.4, 0.44), f)


## Bak Balsam bundar. Yang direndam di dalamnya mengapung menghadap ke atas.
static func bak_balsam(k: Tukang, u: Vector3, _f: float) -> void:
	var r: float = u.x * 0.5
	k.cat(Tukang.PETI, Color(0.9, 0.78, 0.7, 0), 1.2)
	k.bubut(Vector3.ZERO, [[0.0, r * 0.94, 0.6], [u.y * 0.5, r, 0.95], [u.y, r * 0.98, 1.1], [u.y, r * 0.86, 0.9], [u.y - 0.16, r * 0.84, 0.5]], 14)
	k.cat(P, Color(0.7, 0.42, 0.22, 0.03))
	for y: float in [0.14, 0.5, 0.82]:
		k.bubut(Vector3(0, y, 0), [[0.0, r * 0.99], [0.02, r * 1.02], [0.06, r * 1.02], [0.08, r * 0.99]], 14)
	k.cat(Adonan.Sel.KACA, Color(0.5, 0.95, 0.48, 0.5), 1.2)
	k.bubut(Vector3(0, u.y - 0.15, 0), [[0.0, r * 0.86], [0.01, r * 0.86]], 14)
	k.tempel("mayat", Tukang.letak(Vector3(0.24, u.y - 0.14, 0.86), PI + 0.24, PI * 0.5), Color(0.72, 1.0, 0.72))
	k.tempel("mayat", Tukang.letak(Vector3(-0.5, u.y - 0.18, -0.7), 0.2, PI * 0.5), Color(0.6, 0.94, 0.66))
	k.cat(KAYU, Tukang.KAYU_TUA)
	k.batang(Vector3(-r * 0.3, u.y - 0.2, r * 0.5), Vector3(-r * 0.7, u.y + 0.9, r * 1.02), 0.026, 5)
	k.halo.append([k.t * Vector3(0, u.y + 0.1, 0), -2.0])
	k.terangi(Vector3(0, u.y + 0.7, 0), Color(0.45, 1.0, 0.5), 2.4, 7.0, 0.2, 1.1)


## Penyekat lipat dari kain, dengan bayangan orang di baliknya.
static func sekat(k: Tukang, u: Vector3, f: float) -> void:
	var l: float = u.x / 3.0
	for i: int in 3:
		var miring: float = 0.34 if i % 2 else -0.34
		var lama: Transform3D = _geser(k, Vector3((float(i) - 1.0) * l * 0.96, 0, 0), miring)
		k.cat(KAYU, Tukang.KAYU)
		for s: float in [-1.0, 1.0]:
			k.blok(Vector3(s * l * 0.48, u.y * 0.5, 0), Vector3(0.05, u.y, 0.05))
			k.blok(Vector3(0, u.y * 0.5 + s * u.y * 0.46, 0), Vector3(l, 0.06, 0.04))
		k.cat(Tukang.KASA, Color(0.84, 0.78, 0.64, 0.05), 1.2)
		k.blok(Vector3(0, u.y * 0.5, 0), Vector3(l * 0.94, u.y * 0.86, 0.015))
		if i == 1:
			_noda(k, Vector3(0.05, u.y * 0.42, 0.014), Vector3.RIGHT, Vector3.UP, 0.22, f)
		else:
			# Baju bedah yang disampirkan, masih basah di bagian dadanya.
			_kain(k, Vector3(0.03, u.y + 0.03, 0.06), Vector3.RIGHT, 0.46, 0.95 + 0.2 * float(i), 0.05, f + float(i), Color(0.62, 0.58, 0.5, 0))
			_noda(k, Vector3(0.02, u.y * 0.66, 0.13), Vector3.RIGHT, Vector3.UP, 0.15, f * 2.0 + float(i))
		k.t = lama


## Lemari kaca berisi koleksi pribadi.
static func lemari_pajang(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(PANEL, Color(0.95, 0.74, 0.6, 0), 1.0)
	k.blok(Vector3(0, 0.3, 0), Vector3(u.x, 0.6, u.z))
	k.blok(Vector3(0, u.y * 0.5, -u.z * 0.46), Vector3(u.x, u.y, 0.05))
	k.cat(KAYU, Color(0.9, 0.7, 0.56, 0))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * u.x * 0.47, u.y * 0.5, u.z * 0.44), Vector3(0.08, u.y, 0.08))
		k.blok(Vector3(s * u.x * 0.47, u.y * 0.5, 0), Vector3(0.05, u.y, u.z * 0.9))
	k.blok(Vector3(0, u.y - 0.05, 0.02), Vector3(u.x + 0.14, 0.12, u.z + 0.12))
	k.pelat([Vector3(-u.x * 0.5, u.y, 0.1), Vector3(u.x * 0.5, u.y, 0.1), Vector3(0, u.y + 0.26, 0.1)], Vector3(0, 0, 0.1))
	for y: float in [0.62, 1.12, 1.62]:
		k.cat(KAYU, Color(0.9, 0.7, 0.56, 0))
		k.blok(Vector3(0, y, 0), Vector3(u.x * 0.92, 0.04, u.z * 0.84))
		for i: int in 4:
			var g: float = f + y * 7.0 + float(i) * 2.3
			var x: float = (float(i) - 1.5) * u.x * 0.23
			if Tukang.acak(g) < 0.36:
				Perabot.tengkorak(k, Vector3(x, y + 0.02, 0.04), (Tukang.acak(g * 2.0) - 0.5) * 0.8, 1.0)
			else:
				Perabot.toples(k, Vector3(x, y + 0.02, 0.03), 0.095, 0.24 + 0.12 * Tukang.acak(g * 3.0), g)
	k.cat(P, Tukang.KUNINGAN)
	k.blok(Vector3(0, u.y * 0.58, u.z * 0.47), Vector3(0.025, u.y * 0.7, 0.025))
	k.terangi(Vector3(0, 1.4, u.z * 0.5 + 0.5), Color(0.7, 1.0, 0.62), 0.8, 3.4, 0.2, 0.6)


## Tiang kayu aula dengan penyangga miring, umpak batu, dan dua lilin.
static func pilar_kayu(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(Tukang.PAHAT, BATU, 1.0)
	k.blok(Vector3(0, 0.22, 0), Vector3(u.x * 1.5, 0.44, u.z * 1.5), Basis.IDENTITY, 0.8)
	k.cat(KAYU, Color(1.2, 0.95, 0.8, 0))
	k.blok(Vector3(0, u.y * 0.5 + 0.2, 0), Vector3(u.x * 0.86, u.y, u.z * 0.86))
	for s: float in [-1.0, 1.0]:
		k.batang(Vector3(s * 0.1, 3.3, 0), Vector3(s * 1.2, 4.5, 0), 0.09, 4)
		k.batang(Vector3(0, 3.3, s * 0.1), Vector3(0, 4.5, s * 1.1), 0.09, 4)
		k.cat(P, Tukang.KUNINGAN)
		k.batang(Vector3(0, 1.9, s * 0.18), Vector3(0, 1.86, s * 0.42), 0.02, 4)
		k.bubut(Vector3(0, 1.86, s * 0.42), [[0.0, 0.03], [0.04, 0.09]], 6)
		k.lilin(Vector3(0, 1.9, s * 0.42), 0.16, 0.028)
		k.cat(KAYU, Color(1.2, 0.95, 0.8, 0))
	# Panji pudar yang tergantung di tiangnya.
	k.cat(Adonan.Sel.TIRAI, Color(1.0, 0.92, 0.92, 0), 0.8)
	for s: float in [-1.0, 1.0]:
		k.pelat([Vector3(s * 0.21, 3.5, -0.26), Vector3(s * 0.21, 3.5, 0.26), Vector3(s * 0.21, 2.35, 0.24), Vector3(s * 0.21, 2.05, 0.0), Vector3(s * 0.21, 2.35, -0.24)], Vector3(0.02, 0, 0))


## Meja perjamuan yang ditinggalkan. Piringnya masih berisi.
static func meja_makan(k: Tukang, u: Vector3, f: float) -> void:
	var lama: Transform3D = _geser(k, Vector3(0, 0, -0.12))
	Perabot._meja(k, Vector3(u.x, u.y, u.z * 0.7), Color(0.95, 0.76, 0.64, 0))
	k.cat(Adonan.Sel.TIRAI, Color(0.95, 0.9, 0.9, 0), 1.2)
	k.blok(Vector3(0, u.y + 0.006, 0), Vector3(u.x * 0.98, 0.014, 0.28))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * (u.x * 0.5 + 0.008), u.y - 0.16, 0), Vector3(0.014, 0.34, 0.28))
	for i: int in 5:
		var g: float = f + float(i) * 1.9
		var x: float = (float(i) - 2.0) * u.x * 0.19
		k.cat(P, Color(0.5, 0.47, 0.42, 0))
		k.bubut(Vector3(x, u.y, 0.2), [[0.0, 0.08], [0.02, 0.13]], 8)
		match int(Tukang.acak(g) * 4.0):
			0:
				Perabot.tengkorak(k, Vector3(x, u.y + 0.02, 0.19), 0.2, 0.9)
			1:
				k.cat(Adonan.Sel.DAGING, Color.WHITE, 5.0)
				k.bubut(Vector3(x, u.y + 0.02, 0.2), [[0.0, 0.08], [0.05, 0.07], [0.08, 0.02]], 6)
			2:
				k.cat(TULANG, Color.WHITE, 4.0)
				k.x.tulang(k.t * Vector3(x - 0.1, u.y + 0.04, 0.22), k.t * Vector3(x + 0.1, u.y + 0.04, 0.16), 0.016)
		k.cat(P, Tukang.KUNINGAN)
		k.bubut(Vector3(x + 0.18, u.y, 0.1), [[0.0, 0.035], [0.02, 0.012], [0.07, 0.012], [0.09, 0.035], [0.15, 0.04]], 6)
	k.gerombol(Vector3(-0.4, u.y, -0.05), 4, 1.5, 5.5)
	Perabot.botol(k, Vector3(0.6, u.y, -0.12), 0.05, 0.28, f)
	k.t = lama
	k.cat(KAYU, Tukang.KAYU_TUA)
	k.blok(Vector3(0, 0.44, u.z * 0.42), Vector3(u.x * 0.92, 0.06, 0.24))
	for x: float in [-0.4, 0.4]:
		k.blok(Vector3(x * u.x, 0.21, u.z * 0.42), Vector3(0.07, 0.42, 0.2))


## Kursi untuk mengikat pasien yang belum tentu mau.
static func kursi_ikat(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(KAYU, Color(0.8, 0.66, 0.56, 0))
	k.blok(Vector3(0, 0.05, 0), Vector3(u.x, 0.1, u.z))
	k.blok(Vector3(0, 0.46, 0.04), Vector3(0.62, 0.1, 0.6))
	k.blok(Vector3(0, 1.0, -0.28), Vector3(0.6, 1.1, 0.09), Basis(Vector3.RIGHT, -0.12))
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.24, 0.3]:
			k.blok(Vector3(s * 0.28, 0.25, z), Vector3(0.09, 0.42, 0.09))
		k.blok(Vector3(s * 0.36, 0.74, 0.04), Vector3(0.12, 0.07, 0.66))
		k.blok(Vector3(s * 0.36, 0.6, 0.32), Vector3(0.08, 0.26, 0.08))
		k.cat(P, Color(0.3, 0.17, 0.1, 0))
		k.blok(Vector3(s * 0.36, 0.79, 0.2), Vector3(0.17, 0.05, 0.09))
		k.pelat([Vector3(s * 0.4, 0.78, 0.18), Vector3(s * 0.46, 0.76, 0.22), Vector3(s * 0.48, 0.42, 0.24), Vector3(s * 0.43, 0.44, 0.18)], Vector3(0.012, 0, 0))
		k.cat(KAYU, Color(0.8, 0.66, 0.56, 0))
	# Penjepit kepala dari besi.
	k.cat(P, Tukang.BESI)
	k.batang(Vector3(0, 1.5, -0.36), Vector3(0, 1.78, -0.36), 0.026, 5)
	for s: float in [-1.0, 1.0]:
		k.batang(Vector3(0, 1.72, -0.36), Vector3(s * 0.17, 1.72, -0.28), 0.018, 4)
		k.batang(Vector3(s * 0.17, 1.72, -0.28), Vector3(s * 0.15, 1.72, -0.08), 0.018, 4)
		k.batang(Vector3(s * 0.24, 1.72, -0.12), Vector3(s * 0.1, 1.72, -0.12), 0.01, 4)
	_noda(k, Vector3(0.04, 0.516, 0.1), Vector3.RIGHT, Vector3.FORWARD, 0.2, f)
	_noda(k, Vector3(0.0, 0.104, 0.36), Vector3.RIGHT, Vector3.FORWARD, 0.17, f * 2.0)


# --- Bangsal ------------------------------------------------------------------------------------------

static func _rangka_ranjang(k: Tukang, u: Vector3) -> void:
	k.cat(KAYU, Tukang.KAYU)
	for s: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.blok(Vector3(s * u.x * 0.46, 0.34 if z > 0.0 else 0.56, z * u.z * 0.48), Vector3(0.08, 0.68 if z > 0.0 else 1.12, 0.08))
		k.blok(Vector3(s * u.x * 0.46, 0.34, 0), Vector3(0.05, 0.14, u.z * 0.94))
	k.cat(PANEL, Tukang.KAYU, 1.0)
	k.blok(Vector3(0, 0.78, -u.z * 0.48), Vector3(u.x * 0.9, 0.5, 0.05))
	k.blok(Vector3(0, 0.42, u.z * 0.48), Vector3(u.x * 0.9, 0.3, 0.05))
	k.cat(43, Color(1.05, 1.03, 0.96, 0), 0.9)
	k.blok(Vector3(0, 0.46, 0), Vector3(u.x * 0.88, 0.2, u.z * 0.92), Basis.IDENTITY, 0.96)
	k.cat(Tukang.KASA, LINEN, 1.6)
	k.blok(Vector3(0, 0.6, -u.z * 0.36), Vector3(u.x * 0.66, 0.13, 0.34), Basis(Vector3.RIGHT, 0.24), 0.84)


static func ranjang_pasien(k: Tukang, u: Vector3, f: float) -> void:
	_rangka_ranjang(k, u)
	if Tukang.acak(f * 1.9) >= 0.82:
		_tersibak(k, u, f)
	k.gambar(Vector3(0, 0.44, u.z * 0.48 + 0.03), Vector3(0.13, 0, 0), Vector3(0, 0.08, 0), Adonan.Sel.LABEL)


## Selimut yang ditinggal orang yang baru saja bangun.
static func _tersibak(k: Tukang, u: Vector3, f: float) -> void:
	_noda(k, Vector3(0.05, 0.566, 0.0), Vector3.RIGHT, Vector3.FORWARD, 0.36, f)
	k.cat(Tukang.KASA, LINEN, 1.2)
	k.pelat([Vector3(-u.x * 0.46, 0.58, 0.3), Vector3(u.x * 0.2, 0.6, 0.5), Vector3(u.x * 0.6, 0.3, 0.7), Vector3(u.x * 0.66, 0.02, 1.1), Vector3(-u.x * 0.2, 0.56, 0.94)], Vector3(0.01, 0.04, 0))


## Isi ranjangnya. ada: masih dengan pasiennya, atau sudah ditinggal pergi.
static func pasien_ranjang(k: Tukang, u: Vector3, f: float, ada: bool) -> void:
	var jenis: float = Tukang.acak(f * 1.9)
	if jenis >= 0.82:
		return
	if not ada:
		_tersibak(k, u, f)
		return
	if jenis < 0.42:
		k.tempel("terbungkus", Tukang.letak(Vector3(0, 0.55, 0.04), 0.0), Color(1.0, 0.98, 0.94))
		_selimut(k, u, 0.1, 0.24, f)
	elif jenis < 0.66:
		k.tempel("mayat", Tukang.letak(Vector3(0, 0.68, 0.86), PI, PI * 0.5), Color(0.94, 0.98, 0.9))
		_selimut(k, u, -0.1, 0.26, f)
	else:
		k.tempel("kerangka_tidur", Tukang.letak(Vector3(0, 0.62, 0.86), PI, PI * 0.5), Color(0.96, 0.9, 0.78))
		_selimut(k, u, 0.24, 0.14, f)


# --- Pasien Kedua Belas --------------------------------------------------------------------------------

const TINTA: Color = Color(0.1, 0.06, 0.07, 0)
const SABUK: Color = Color(0.36, 0.22, 0.14, 0)


## Angka XII, digores di bidang mana pun. h: tingginya.
static func dua_belas(k: Tukang, c: Vector3, kanan: Vector3, atas: Vector3, h: float, w: Color = TINTA, tebal: float = 0.012) -> void:
	k.cat(P, w)
	var x: Vector3 = kanan.normalized()
	var y: Vector3 = atas.normalized()
	for g: Array in [[-0.62, 0.62, -0.02], [-0.02, -0.02, 0.0], [0.34, 0.34, 0.0], [0.7, 0.7, 0.0]]:
		if g[0] != g[1]:
			k.batang(c + (x * -0.62 - y * 0.5) * h, c + (x * -0.14 + y * 0.5) * h, tebal, 4)
			k.batang(c + (x * -0.62 + y * 0.5) * h, c + (x * -0.14 - y * 0.5) * h, tebal, 4)
		elif float(g[0]) > 0.0:
			k.batang(c + (x * float(g[0]) - y * 0.5) * h, c + (x * float(g[0]) + y * 0.5) * h, tebal, 4)


## Sabuk kulit yang putus: menjuntai dari sisi ranjang, ujungnya koyak.
static func _sabuk_putus(k: Tukang, p: Vector3, ke: Vector3, jatuh: float) -> void:
	k.cat(18, SABUK, 2.0)
	var z: Vector3 = Vector3(0, 0, 0.045)
	var a: Vector3 = p + ke * 0.16 + Vector3(0, 0.02, 0)
	var b: Vector3 = p - ke * 0.05 - Vector3(0, jatuh * 0.5, 0)
	var c: Vector3 = p + ke * 0.03 - Vector3(0, jatuh, 0)
	k.pelat([a - z, a + z, p + z, p - z], Vector3(0, 0.012, 0))
	k.pelat([p - z, p + z, b + z, b - z], ke * 0.012)
	k.pelat([b - z, b + z, c + z * 0.9, c - z * 0.2], ke * 0.012)
	k.cat(P, Tukang.KUNINGAN)
	k.blok(p - Vector3(0, jatuh * 0.24, 0) - ke * 0.04, Vector3(0.02, 0.07, 0.11))


static func ranjang_dua_belas(k: Tukang, u: Vector3, f: float) -> void:
	_rangka_ranjang(k, u)
	# Bekas badannya basah, dan airnya membeku lagi di seprai.
	_noda(k, Vector3(0.0, 0.566, 0.05), Vector3.RIGHT, Vector3.FORWARD, 0.4, f, Color(0.4, 0.44, 0.46, 0))
	k.cat(P, ES_TEPI)
	for i: int in 7:
		var g: float = f + float(i) * 2.1
		k.blok(Vector3((Tukang.acak(g) - 0.5) * 0.6, 0.575, (Tukang.acak(g * 1.7) - 0.4) * 1.2), Vector3(0.12, 0.02, 0.09), Basis(Vector3.UP, g), 0.6)
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.42, 0.1, 0.62]:
			_sabuk_putus(k, Vector3(s * u.x * 0.46, 0.57, z), Vector3(-s, 0, 0), 0.3 + 0.12 * Tukang.acak(f + z + s))
	k.cat(PANEL, Color(1.3, 1.22, 1.05, 0), 2.0)
	k.blok(Vector3(0, 0.62, u.z * 0.5), Vector3(0.5, 0.26, 0.03))
	dua_belas(k, Vector3(0, 0.62, u.z * 0.5 + 0.018), Vector3.RIGHT, Vector3.UP, 0.17)


## Papan berpaku di dinding, dan nomor pasien yang bajunya digantung di sana.
static func gantungan_baju(k: Tukang, _u: Vector3, _f: float) -> void:
	k.cat(KAYU, Tukang.KAYU_TUA)
	k.blok(Vector3(0, 1.86, 0.03), Vector3(1.5, 0.12, 0.05))
	for x: float in [-0.55, 0.0, 0.55]:
		k.batang(Vector3(x, 1.86, 0.05), Vector3(x, 1.9, 0.17), 0.016, 5)


## Baju pasien di gantungan itu, basah dan membeku lagi.
static func baju_dua_belas(k: Tukang, _u: Vector3, f: float) -> void:
	k.x.pakai(Tukang.KASA, Color(1.1, 1.12, 1.12, 0), 1.4)
	var c: Array[PackedVector3Array] = []
	for b: Array in [[1.84, 0.1, 0.03], [1.76, 0.25, 0.06], [1.5, 0.25, 0.09], [1.2, 0.27, 0.09], [0.86, 0.32, 0.1], [0.66, 0.35, 0.11]]:
		var r: PackedVector3Array = PackedVector3Array()
		for i: int in 12:
			var s: float = TAU * float(i) / 12.0
			var lipat: float = 1.0 + 0.09 * sin(s * 5.0 + f) * (1.9 - float(b[0]))
			r.append(k.t * Vector3(cos(s) * float(b[1]) * lipat, float(b[0]) - 0.04 * Tukang.acak(f + float(i)) * (1.9 - float(b[0])), 0.14 + sin(s) * float(b[2]) * lipat))
		c.append(r)
	k.x.sambung(c, [0.7, 1.0, 1.06, 1.0, 0.92, 0.7])
	for s: float in [-1.0, 1.0]:
		k.x.batang(k.t * Vector3(s * 0.2, 1.73, 0.14), k.t * Vector3(s * 0.42, 1.2, 0.16), [[0.0, 0.085], [0.6, 0.08], [1.0, 0.1]], 7, [1.0, 0.95, 0.75])
	dua_belas(k, Vector3(0.0, 1.46, 0.243), Vector3.RIGHT, Vector3.UP, 0.2, TINTA, 0.014)
	# Air yang menetes dari ujungnya jadi es.
	k.cat(P, ES_TEPI)
	for i: int in 9:
		var x: float = -0.3 + 0.075 * float(i)
		k.batang(Vector3(x, 0.67, 0.2), Vector3(x, 0.56 - 0.2 * Tukang.acak(f + float(i) * 1.9), 0.2), 0.016, 4, 0.002)
	k.cat(P, ES)
	k.bubut(Vector3(0, 0.0, 0.26), [[0.0, 0.42, 0.8], [0.02, 0.34], [0.05, 0.1], [0.12, 0.03]], 9)


## Bongkah es yang isinya sudah pergi. Cekungannya masih berbentuk orang.
static func balok_kosong(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(P, ES)
	k.blok(Vector3(0, 0.2, 0), Vector3(u.x, 0.4, u.z), Basis.IDENTITY, 0.97)
	# Bibir cekungannya: tepi es yang tinggal di sekeliling badan, patah di sisi pintu.
	for s: float in [-1.0, 1.0]:
		for i: int in 7:
			var z: float = u.z * (-0.43 + 0.144 * float(i))
			var g: float = f + float(i) * 2.3 + s
			var h: float = (0.34 if s > 0.0 else 0.12 + 0.12 * Tukang.acak(g)) * (0.8 + 0.4 * Tukang.acak(g * 1.7))
			var dalam: float = 0.13 if i in [2, 3] else 0.2 if i in [0, 1] else 0.17
			k.blok(Vector3(s * (u.x * 0.5 - dalam * 0.5), 0.38 + h * 0.5, z), Vector3(dalam, h, u.z * 0.15), Basis(Vector3.BACK, 0.08 * s), 0.8)
	k.blok(Vector3(0, 0.52, -u.z * 0.46), Vector3(u.x * 0.9, 0.3, 0.16), Basis.IDENTITY, 0.8)
	k.blok(Vector3(0, 0.47, u.z * 0.46), Vector3(u.x * 0.9, 0.2, 0.14), Basis.IDENTITY, 0.8)
	# Dasarnya gelap di tempat badannya tadi rebah: kepala, bahu, pinggul, dua kaki.
	k.cat(P, Color(0.1, 0.17, 0.23, 0.02))
	var y: float = 0.408
	for r: Array in [[Vector3(0, y, -0.72), 0.11, 0.15], [Vector3(0, y, -0.32), 0.24, 0.3], [Vector3(0, y, 0.08), 0.19, 0.2]]:
		var titik: Array = []
		for i: int in 10:
			var s: float = TAU * float(i) / 10.0
			titik.append((r[0] as Vector3) + Vector3(cos(s) * float(r[1]), 0, sin(s) * float(r[2])))
		k.pelat(titik, Vector3(0, 0.006, 0))
	for s: float in [-1.0, 1.0]:
		k.pelat([Vector3(s * 0.02, y, 0.16), Vector3(s * 0.17, y, 0.16), Vector3(s * 0.14, y, 0.82), Vector3(s * 0.05, y, 0.82)], Vector3(0, 0.007, 0))
		k.pelat([Vector3(s * 0.2, y, -0.5), Vector3(s * 0.28, y, -0.44), Vector3(s * 0.3, y, 0.12), Vector3(s * 0.22, y, 0.12)], Vector3(0, 0.008, 0))
	k.cat(P, ES_TEPI)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		k.batang(Vector3(s.x * u.x * 0.5, 0, s.y * u.z * 0.5), Vector3(s.x * u.x * 0.49, 0.42, s.y * u.z * 0.49), 0.024, 4)
	for i: int in 9:
		var g: float = f + float(i) * 1.9
		k.blok(Vector3(-u.x * (0.6 + 0.5 * Tukang.acak(g)), 0.05, u.z * (Tukang.acak(g * 2.0) - 0.5)), Vector3(0.2, 0.12, 0.15), Basis.from_euler(Vector3(g, g * 2.0, 0.3)), 0.6)
	k.cat(P, Color(0.75, 0.93, 1.0, 0.2))
	k.blok(Vector3(-u.x * 0.5 - 0.004, 0.23, 0.5), Vector3(0.012, 0.26, 0.5))
	dua_belas(k, Vector3(-u.x * 0.5 - 0.02, 0.23, 0.5), Vector3.BACK, Vector3.UP, 0.17, Color(0.06, 0.14, 0.2, 0.0), 0.014)


## Kerekan pemotong es di tepi kolam. Rantainya datang dari Rumah Es di belakangnya.
static func kerekan(k: Tukang, _u: Vector3, _f: float) -> void:
	k.cat(KAYU, Tukang.KAYU_TUA)
	for s: float in [-1.0, 1.0]:
		k.batang(Vector3(-0.5, 0, s * 0.62), Vector3(0.05, 2.9, s * 0.05), 0.075, 6)
	k.batang(Vector3(0.0, 0, 0), Vector3(0.02, 3.0, 0), 0.09, 6)
	k.batang(Vector3(-0.35, 2.5, 0), Vector3(1.75, 3.05, 0), 0.075, 6)
	k.batang(Vector3(0.02, 1.7, 0), Vector3(0.95, 2.82, 0), 0.05, 5)
	k.blok(Vector3(0.0, 0.14, 0), Vector3(0.7, 0.28, 1.0))
	k.cat(P, Tukang.SALJU)
	k.blok(Vector3(0.75, 2.88, 0), Vector3(1.9, 0.05, 0.12), Basis(Vector3.BACK, 0.256), 0.8)
	k.cat(P, Tukang.BESI)
	for p: Vector3 in [Vector3(1.6, 2.86, 0), Vector3(-0.1, 0.62, 0.0)]:
		k.x.batang(k.t * (p - Vector3(0, 0, 0.05)), k.t * (p + Vector3(0, 0, 0.05)), [[0.0, 0.15], [0.2, 0.11], [0.8, 0.11], [1.0, 0.15]], 9)
	k.rantai(Vector3(-1.7, 0.4, 0), Vector3(-0.1, 0.5, 0), 0.04)
	k.rantai(Vector3(0.02, 0.66, 0.1), Vector3(1.5, 2.94, 0.0), 0.04)


## Yang tergantung di kerekan: rantai yang masuk ke lubang es, bongkah yang sudah terangkat,
## atau pecahannya.
static func bongkah_kerek(k: Tukang, keadaan: String) -> void:
	var tinggi: float = 2.78
	# Lubang di es tempat bongkahnya dipotong.
	k.cat(P, Color(0.03, 0.07, 0.1, 0.0))
	k.pelat([Vector3(-0.62, 0.012, -0.5), Vector3(0.6, 0.012, -0.55), Vector3(0.66, 0.012, 0.52), Vector3(-0.56, 0.012, 0.56)], Vector3(0, 0.01, 0))
	k.cat(P, ES_TEPI)
	for i: int in 12:
		var g: float = 3.0 + float(i) * 2.7
		var s: float = TAU * float(i) / 12.0
		k.blok(Vector3(cos(s) * 0.74, 0.03, sin(s) * 0.66), Vector3(0.22, 0.07, 0.16), Basis(Vector3.UP, g), 0.6)
	if keadaan == "turun":
		k.rantai(Vector3(0, 0.0, 0), Vector3(0, tinggi, 0), 0.04)
		return
	if keadaan == "pecah":
		k.rantai(Vector3(0, 1.5, 0), Vector3(0, tinggi, 0), 0.04)
		k.cat(P, ES)
		for i: int in 18:
			var g: float = float(i) * 1.7 + 0.4
			var r: float = 0.5 + 0.9 * Tukang.acak(g)
			k.blok(Vector3(cos(g * 2.4) * r, 0.1, sin(g * 2.4) * r), Vector3.ONE * (0.14 + 0.26 * Tukang.acak(g * 3.0)), Basis.from_euler(Vector3(g, g * 2.0, g * 0.7)), 0.7)
		return
	var alas: float = 0.34
	k.rantai(Vector3(0, alas + 2.06, 0), Vector3(0, tinggi, 0), 0.04)
	k.cat(P, Tukang.BESI)
	k.blok(Vector3(0, alas + 1.0, 0), Vector3(0.96, 0.05, 0.64))
	k.blok(Vector3(0, alas + 2.02, 0), Vector3(0.96, 0.06, 0.64))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * 0.46, alas + 1.0, 0), Vector3(0.05, 2.0, 0.1))
	k.cat(P, Color(ES, 0.36))
	k.blok(Vector3(0, alas + 1.0, 0.1), Vector3(0.88, 1.96, 0.34), Basis.IDENTITY, 0.97)
	# Orangnya separuh tenggelam di muka bongkah, menghadap jalan.
	k.tempel("mayat", Tukang.letak(Vector3(0, alas + 0.1, -0.1), 0.0, 0.0, 0.0, 0.98), Color(0.52, 0.76, 0.96))
	k.cat(P, ES_TEPI)
	for s: float in [-1.0, 1.0]:
		k.batang(Vector3(s * 0.44, alas + 0.02, -0.08), Vector3(s * 0.43, alas + 1.98, -0.08), 0.045, 4)
	for i: int in 9:
		var g: float = 5.0 + float(i) * 1.9
		k.batang(Vector3((Tukang.acak(g) - 0.5) * 0.8, alas + 0.02, 0.1 * Tukang.acak(g * 2.0)), Vector3((Tukang.acak(g) - 0.5) * 0.8, alas - 0.08 - 0.2 * Tukang.acak(g * 3.0), 0.1 * Tukang.acak(g * 2.0)), 0.02, 4, 0.002)


# --- Tempat mayat yang mengingat ---------------------------------------------------------------------------

## Papan hitung di tiang. Garisnya sendiri dipasang dunia_utama.gd menurut jumlahnya.
static func papan_hitung(k: Tukang, _u: Vector3, _f: float) -> void:
	k.cat(KAYU, Color(1.3, 1.0, 0.72, 0.05))
	k.blok(Vector3(0, 1.62, 0.015), Vector3(0.88, 0.74, 0.05))
	# Batu tulisnya abu-abu, dengan bekas kapur yang pernah dihapus tangan.
	k.cat(P, Color(0.3, 0.34, 0.35, 0.09))
	k.blok(Vector3(0, 1.62, 0.035), Vector3(0.76, 0.62, 0.03))
	k.cat(P, Color(0.42, 0.45, 0.45, 0.1))
	for q: Array in [[Vector3(0.12, 1.5, 0.0505), 0.3, 0.09, 0.2], [Vector3(-0.1, 1.42, 0.0505), 0.36, 0.06, -0.12], [Vector3(0.2, 1.74, 0.0505), 0.2, 0.05, 0.35]]:
		k.blok(q[0], Vector3(q[1], q[2], 0.002), Basis(Vector3.BACK, q[3]))
	k.cat(P, Tukang.TALI)
	for s: float in [-1.0, 1.0]:
		k.batang(Vector3(s * 0.36, 1.94, 0.03), Vector3(s * 0.1, 2.18, 0.02), 0.012, 3)
	# Kapur dan kantong uangnya digantung di paku yang sama.
	k.batang(Vector3(0.36, 1.28, 0.05), Vector3(0.36, 1.12, 0.06), 0.007, 3)
	k.cat(P, Color(0.95, 0.94, 0.88, 0))
	k.batang(Vector3(0.36, 1.12, 0.06), Vector3(0.36, 1.04, 0.06), 0.014, 5)


static func _peti_terbuka(k: Tukang) -> void:
	k.tempel("peti_badan", Tukang.letak(Vector3(0, 0.02, 0), 0.0))
	k.tempel("peti_tutup", Tukang.letak(Vector3(0.62, 0.03, 0.05), 0.06, 0.0, 1.16))


## Peti baru seukuran pemain, dengan tali ukur yang ditinggal di dalamnya.
static func peti_ukur(k: Tukang, _u: Vector3, _f: float) -> void:
	_peti_terbuka(k)
	k.tali(Vector3(-0.05, 0.2, -0.86), Vector3(0.05, 0.2, 0.8), 0.0, 0.014)
	k.cat(P, Color(0.8, 0.16, 0.12, 0))
	for z: float in [-0.86, -0.32, 0.06, 0.44, 0.8]:
		k.blok(Vector3(0.0, 0.21, z), Vector3(0.12, 0.012, 0.03))
	Perabot.lembar(k, Vector3(0.12, 0.17, -0.3), 0.3, Vector2(0.22, 0.3), Tukang.KERTAS, Rect2(0, 0, 0.5, 0.5))


## Tulang orang lain yang disusun persis seperti tulang pemain, lengkap dengan pedang kayu.
static func peti_tiruan(k: Tukang, _u: Vector3, _f: float) -> void:
	_peti_terbuka(k)
	k.tempel("kerangka_tidur", Tukang.letak(Vector3(0, 0.17, 0.86), PI, PI * 0.5, 0.0, 0.98), Color(0.96, 0.92, 0.8))
	k.cat(KAYU, Color(1.5, 1.24, 0.9, 0), 2.0)
	k.blok(Vector3(-0.2, 0.36, 0.22), Vector3(0.055, 0.03, 0.86), Basis(Vector3.UP, 0.08), 0.9)
	k.blok(Vector3(-0.165, 0.37, -0.22), Vector3(0.24, 0.035, 0.04), Basis(Vector3.UP, 0.08))
	k.gerombol(Vector3(-0.62, 0.0, -0.7), 4, 0.0)


## Tiga sabuk yang ditambahkan ke meja pemain. Semuanya sudah putus.
static func meja_sabuk(k: Tukang, _u: Vector3, f: float) -> void:
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.62, 0.0, 0.62]:
			_sabuk_putus(k, Vector3(s * 0.5, 0.95, z), Vector3(-s, 0, 0), 0.34 + 0.14 * Tukang.acak(f + z * 3.0 + s))
	k.cat(P, Tukang.BESI)
	for s: float in [-1.0, 1.0]:
		k.bubut(Vector3(s * 0.44, 0.94, -0.95), [[0.0, 0.05], [0.05, 0.05]], 7)


## Meja kecil tempat seorang murid mencatat tiap kematian pemain. Muridnya tidak pernah ada
## di situ, tapi tintanya basah.
static func catatan_murid(k: Tukang, u: Vector3, f: float) -> void:
	Perabot._meja(k, u, Color(1.7, 1.3, 0.95, 0.07))
	k.cat(P, Color(0.3, 0.12, 0.09, 0))
	k.blok(Vector3(0.0, u.y + 0.02, 0.02), Vector3(0.5, 0.035, 0.36))
	for s: float in [-1.0, 1.0]:
		Perabot.lembar(k, Vector3(s * 0.115, u.y + 0.052, 0.02), 0.0, Vector2(0.22, 0.32), Tukang.KERTAS, Rect2(0.5 if s > 0.0 else 0.0, 0.0, 0.5, 0.5))
	k.cat(P, Color(0.06, 0.05, 0.08, 0.05))
	k.bubut(Vector3(0.3, u.y, -0.12), [[0.0, 0.04], [0.05, 0.045], [0.07, 0.025]], 7)
	k.cat(P, Color(0.9, 0.88, 0.82, 0))
	k.batang(Vector3(0.3, u.y + 0.05, -0.12), Vector3(0.4, u.y + 0.34, -0.2), 0.008, 3, 0.02)
	k.gerombol(Vector3(-0.3, u.y, -0.14), 3, 0.0)
	k.cat(KAYU, Color(1.7, 1.3, 0.95, 0.07))
	k.bubut(Vector3(0.05, 0, 0.72), [[0.0, 0.13], [0.42, 0.11], [0.44, 0.19], [0.49, 0.19]], 8)
	k.cat(P, Color(0.75, 0.56, 0.25, 0.04))
	k.bercak(k.t * Vector3(0.36, 0.03, 0.5), 0.12, f, Color(0.05, 0.05, 0.08, 0.0))


static func _selimut(k: Tukang, u: Vector3, dari: float, tinggi: float, f: float) -> void:
	k.cat([29, Adonan.Sel.TIRAI, 43][int(Tukang.acak(f * 3.7) * 3.0) % 3], Color(1.0, 0.98, 0.95, 0), 1.1)
	var c: Array[PackedVector3Array] = []
	for z: float in [dari, 0.55, u.z * 0.47]:
		var r: PackedVector3Array = PackedVector3Array()
		var h: float = tinggi * (1.0 if z < 0.5 else 0.7)
		for s: Vector2 in [Vector2(-0.52, -0.2), Vector2(-0.5, 0.03), Vector2(-0.26, h * 0.9), Vector2(0.0, h * 1.05), Vector2(0.26, h * 0.9), Vector2(0.5, 0.03), Vector2(0.52, -0.2 - 0.14 * Tukang.acak(f + z))]:
			r.append(k.t * Vector3(s.x * u.x, 0.56 + s.y, z))
		c.append(r)
	k.x.sambung(c, [0.8, 1.05, 0.9])


## Tirai antar ranjang, digantung di palang besi.
static func tirai_sekat(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(P, Tukang.BESI)
	k.batang(Vector3(-u.x * 0.5, u.y + 0.06, 0), Vector3(u.x * 0.5, u.y + 0.06, 0), 0.022, 4)
	k.batang(Vector3(u.x * 0.5, 0.0, 0), Vector3(u.x * 0.5, u.y + 0.1, 0), 0.028, 5)
	var a: Adonan = k.x
	var ragam: float = Tukang.acak(f * 7.0)
	var panjang: float = u.x * (0.34 if ragam < 0.3 else 0.72 + 0.26 * Tukang.acak(f))
	var w: Color = Tukang.kali(Color(1.16, 1.12, 1.02, 0), 0.86 + 0.24 * Tukang.acak(f * 2.0))
	a.pakai(Tukang.KASA, w, 0.7)
	var n: int = 13
	var titik: Array[Vector3] = []
	for i: int in n + 1:
		var bawah: float = 0.1 + 0.05 * Tukang.acak(f + float(i))
		if ragam > 0.68 and i > n / 2:
			# Ujungnya robek sampai setinggi pinggang.
			bawah += 0.2 + 0.75 * Tukang.acak(f * 3.0 + float(i) * 2.3)
		titik.append(Vector3(-u.x * 0.5 + panjang * (float(i) + 0.5 * (Tukang.acak(f + float(i) * 1.9) - 0.5)) / float(n), bawah, (0.05 + 0.07 * Tukang.acak(f * 1.3 + float(i))) * (1.0 if i % 2 else -1.0)))
	for i: int in n:
		var p: Vector3 = titik[i]
		var q: Vector3 = titik[i + 1]
		var g: Color = Tukang.kali(w, (0.74 if i % 2 else 1.02) + 0.1 * Tukang.acak(f + float(i) * 4.1))
		for s: float in [-1.0, 1.0]:
			a.segiempat(k.t * p, k.t * q, k.t * Vector3(q.x, u.y + 0.02, q.z * 0.5), k.t * Vector3(p.x, u.y + 0.02, p.z * 0.5), k.t.basis * Vector3(0, 0, s), Tukang.kali(g, 0.62), Tukang.kali(g, 0.62), g, g)
	if ragam > 0.3 and Tukang.acak(f * 5.0) < 0.5:
		_noda(k, Vector3(0.0, 0.8, 0.09), Vector3.RIGHT, Vector3.UP, 0.24, f)


## Altar batu berkain, lukisan tiga daun, dan banyak lilin.
static func altar(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(Tukang.PAHAT, BATU, 1.0)
	k.blok(Vector3(0, 0.08, 0.06), Vector3(u.x + 0.5, 0.16, u.z + 0.5))
	k.blok(Vector3(0, u.y * 0.5, 0), Vector3(u.x * 0.92, u.y - 0.1, u.z * 0.84))
	k.blok(Vector3(0, u.y - 0.05, 0), Vector3(u.x, 0.12, u.z))
	k.cat(Tukang.KASA, LINEN, 1.0)
	k.blok(Vector3(0, u.y + 0.015, 0.02), Vector3(u.x * 0.8, 0.02, u.z * 1.02))
	k.pelat([Vector3(-u.x * 0.4, u.y + 0.01, u.z * 0.53), Vector3(u.x * 0.4, u.y + 0.01, u.z * 0.53), Vector3(u.x * 0.4, u.y - 0.4, u.z * 0.53), Vector3(0, u.y - 0.56, u.z * 0.53), Vector3(-u.x * 0.4, u.y - 0.4, u.z * 0.53)], Vector3(0, 0, 0.02))
	k.cat(KAYU, Color(1.4, 1.0, 0.6, 0))
	for i: int in 3:
		var s: float = float(i) - 1.0
		var b: Basis = Basis(Vector3.UP, -s * 0.4)
		var h: float = 1.3 if i == 1 else 1.0
		var c: Vector3 = Vector3(s * 0.72, u.y + h * 0.5 + 0.04, -u.z * 0.22 + absf(s) * 0.12)
		k.cat(KAYU, Color(1.4, 1.0, 0.6, 0))
		k.blok(c, Vector3(0.74, h, 0.06), b)
		k.pelat([c + b * Vector3(-0.37, h * 0.5, 0), c + b * Vector3(0.37, h * 0.5, 0), c + b * Vector3(0, h * 0.5 + 0.34, 0)], b * Vector3(0, 0, 0.06))
		k.gambar(c + b * Vector3(0, 0, 0.034), b * Vector3(0.31, 0, 0), Vector3(0, h * 0.44, 0), [Tukang.LUKISAN, 14, Tukang.LUKISAN][i], Rect2(0, 0, 1, 1), Color(0.9, 0.82, 0.66, 0.12))
	for s: float in [-1.0, 1.0]:
		k.cat(P, Tukang.KUNINGAN)
		k.bubut(Vector3(s * u.x * 0.44, u.y, 0.1), [[0.0, 0.09], [0.03, 0.03], [0.4, 0.024], [0.44, 0.08]], 6)
		k.lilin(Vector3(s * u.x * 0.44, u.y + 0.44, 0.1), 0.26, 0.034)
	k.gerombol(Vector3(-0.55, u.y, 0.24), 5, 0.0)
	k.gerombol(Vector3(0.52, u.y, 0.22), 4, 0.0)
	k.halo.append([k.t * Vector3(0, u.y + 0.4, 0.3), 1.8])
	k.terangi(Vector3(0, u.y + 0.8, 0.9), Tukang.EMAS, 3.2, 8.5, 1.0, 1.0)


## Anglo besi berisi bara, tempat orang menghangatkan tangan.
static func anglo(k: Tukang, u: Vector3, f: float) -> void:
	var r: float = u.x * 0.46
	k.cat(P, Tukang.BESI)
	for i: int in 3:
		var s: float = TAU * float(i) / 3.0
		k.batang(Vector3(cos(s) * r * 0.7, 0.5, sin(s) * r * 0.7), Vector3(cos(s) * r * 1.05, 0.0, sin(s) * r * 1.05), 0.03, 4)
	k.bubut(Vector3(0, 0.46, 0), [[0.0, r * 0.3, 0.5], [0.08, r * 0.8], [0.26, r * 1.06, 1.2], [0.27, r * 0.94, 1.0], [0.2, r * 0.8, 0.5]], 9)
	k.cat(P, Color(1.0, 0.34, 0.08, 0.95))
	k.bubut(Vector3(0, 0.6, 0), [[0.0, r * 0.84], [0.07, r * 0.5], [0.09, r * 0.1]], 8)
	k.cat(P, Color(0.08, 0.06, 0.06, 0))
	for i: int in 7:
		var s: float = TAU * Tukang.acak(f + float(i))
		k.blok(Vector3(cos(s) * r * 0.5, 0.7, sin(s) * r * 0.5), Vector3(0.13, 0.09, 0.1), Basis(Vector3.UP, s), 0.7)
	for i: int in 4:
		var s: float = TAU * float(i) / 4.0
		k.nyala(Vector3(cos(s) * 0.1, 0.66, sin(s) * 0.1), 0.26 + 0.14 * Tukang.acak(float(i) * 3.0))
	k.halo.append([k.t * Vector3(0, 0.8, 0), 1.3])
	k.terangi(Vector3(0, 1.0, 0), Color(1.0, 0.54, 0.2), 2.8, 7.5, 1.3, 1.0)


static func meja_obat(k: Tukang, u: Vector3, f: float) -> void:
	Perabot._meja(k, u, Color(0.86, 0.72, 0.62, 0))
	for i: int in 7:
		var g: float = f + float(i) * 2.1
		Perabot.botol(k, Vector3((float(i) - 3.0) * 0.2, u.y, -0.2 + 0.08 * Tukang.acak(g)), 0.04 + 0.015 * Tukang.acak(g * 2.0), 0.18 + 0.14 * Tukang.acak(g * 3.0), g)
	k.cat(Tukang.KASA, LINEN, 2.0)
	for i: int in 4:
		k.batang(Vector3(0.3 + 0.12 * float(i % 3), u.y + 0.05 + (0.09 if i == 3 else 0.0), 0.08), Vector3(0.3 + 0.12 * float(i % 3), u.y + 0.05 + (0.09 if i == 3 else 0.0), 0.28), 0.05, 6)
	k.cat(P, Tukang.KUNINGAN)
	k.bubut(Vector3(-0.1, u.y, 0.14), [[0.0, 0.1], [0.02, 0.095], [0.12, 0.06], [0.16, 0.02], [0.22, 0.018]], 7)
	Perabot.lembar(k, Vector3(-0.45, u.y + 0.012, 0.12), 0.2, Vector2(0.4, 0.3), Tukang.KERTAS, Rect2(0, 0, 0.5, 0.5))
	k.gerombol(Vector3(0.0, u.y, -0.02), 3, 1.9, 6.0)


# --- Rumah cuci dan jemuran -------------------------------------------------------------------------------

## Kuali tembaga di atas tungku bata, merebus perban sampai airnya merah muda.
static func kuali(k: Tukang, u: Vector3, f: float) -> void:
	var r: float = u.x * 0.5
	k.cat(Tukang.BATA, Color(1.15, 0.95, 0.85, 0), 0.9)
	k.bubut(Vector3.ZERO, [[0.0, r, 0.6], [0.6, r * 0.98], [0.62, r * 0.8]], 9)
	k.cat(P, Color(0.03, 0.02, 0.02, 0))
	k.blok(Vector3(0, 0.28, r * 0.9), Vector3(0.5, 0.42, 0.14))
	k.cat(P, Color(1.0, 0.42, 0.1, 1.0))
	k.blok(Vector3(0, 0.16, r * 0.92), Vector3(0.4, 0.14, 0.12))
	for i: int in 5:
		k.nyala(Vector3(-0.2 + 0.1 * float(i), 0.1, r * (0.98 + 0.05 * float(i % 2))), 0.26 + 0.24 * Tukang.acak(f + float(i) * 1.7))
	# Kayu bakar yang menjulur keluar.
	k.cat(KAYU, Color(0.34, 0.26, 0.22, 0))
	for i: int in 3:
		k.batang(Vector3(-0.12 + 0.13 * float(i), 0.1, r * 0.8), Vector3(-0.2 + 0.2 * float(i), 0.05, r + 0.42), 0.045, 5)
	k.cat(P, Color(0.24, 0.16, 0.12, 0.0))
	k.bubut(Vector3(0, 0.56, 0), [[0.0, r * 0.78, 0.6], [0.24, r * 0.92, 0.9], [u.y - 0.6, r * 0.9, 1.1], [u.y - 0.55, r * 0.98, 1.2], [u.y - 0.54, r * 0.82, 0.8], [u.y - 0.66, r * 0.8, 0.5]], 11)
	k.cat(Adonan.Sel.KACA, Color(0.86, 0.5, 0.48, 0.2), 1.4)
	k.bubut(Vector3(0, u.y - 0.1, 0), [[0.0, r * 0.82], [0.01, r * 0.82]], 11)
	k.cat(Tukang.KASA, Color(0.9, 0.72, 0.68, 0), 1.6)
	for i: int in 4:
		var s: float = TAU * Tukang.acak(f + float(i) * 1.3)
		k.bubut(Vector3(cos(s) * r * 0.42, u.y - 0.12, sin(s) * r * 0.42), [[0.0, 0.22], [0.06, 0.17], [0.1, 0.05]], 6, s)
	_kain(k, Vector3(r * 0.72, u.y + 0.02, 0.1), Vector3(0, 0, 1), 0.5, 0.6, 0.03, f, Color(0.95, 0.8, 0.76, 0))
	k.cat(KAYU, Tukang.KAYU_TUA)
	k.batang(Vector3(-0.1, u.y - 0.16, 0.1), Vector3(-0.62, u.y + 0.95, -0.35), 0.03, 5)
	Perabot.tengkorak(k, Vector3(r * 0.24, u.y - 0.14, r * 0.34), 0.4, 1.3)
	# Lengan yang ikut direbus, tangannya terkulai di bibir kuali.
	k.cat(33, Color(1.0, 0.72, 0.62, 0), 5.0)
	k.x.batang(k.t * Vector3(-r * 0.2, u.y - 0.16, r * 0.42), k.t * Vector3(-r * 0.4, u.y + 0.14, r * 0.92), [[0.0, 0.055], [0.4, 0.05], [1.0, 0.034]], 6)
	k.x.batang(k.t * Vector3(-r * 0.4, u.y + 0.14, r * 0.92), k.t * Vector3(-r * 0.43, u.y + 0.02, r * 1.08), [[0.0, 0.034], [0.5, 0.055, 0.026], [1.0, 0.05, 0.02]], 6)
	for i: int in 4:
		k.batang(Vector3(-r * 0.43 - 0.036 + 0.026 * float(i), u.y + 0.03, r * 1.08), Vector3(-r * 0.43 - 0.05 + 0.034 * float(i), u.y - 0.1 - 0.02 * float(i % 2), r * 1.1), 0.012, 4, 0.008)
	# Uapnya naik dan melebar sampai ke balok atap.
	for i: int in 4:
		var s: float = f + PI * float(i) / 4.0
		var q: Vector3 = Vector3(cos(s), 0, sin(s))
		var miring: Vector3 = Vector3(0.22 * sin(f + float(i)), 0, 0.16)
		k.berkas.append([k.t * (q * r * 0.6 + Vector3(0, u.y - 0.08, 0)), k.t * (-q * r * 0.6 + Vector3(0, u.y - 0.08, 0)), k.t * (-q * r * 1.15 + miring + Vector3(0, u.y + 1.7, 0)), k.t * (q * r * 1.15 + miring + Vector3(0, u.y + 1.7, 0)), Color(0.95, 0.82, 0.7, 0.13), Color(0.8, 0.78, 0.8, 0.0)])
	k.halo.append([k.t * Vector3(0, 0.3, r + 0.1), 0.9])
	k.terangi(Vector3(0, 0.7, r + 0.9), Color(1.0, 0.54, 0.22), 2.0, 7.0, 1.4, 1.0)


static func bak_cuci(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(Tukang.PAHAT, BATU, 0.9)
	k.blok(Vector3(0, u.y * 0.3, 0), Vector3(u.x * 0.9, u.y * 0.6, u.z * 0.8))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(0, u.y * 0.8, s * u.z * 0.44), Vector3(u.x, u.y * 0.4, 0.12))
		k.blok(Vector3(s * u.x * 0.47, u.y * 0.8, 0), Vector3(0.14, u.y * 0.4, u.z))
	k.cat(Adonan.Sel.KACA, Color(0.62, 0.42, 0.44, 0.14), 1.2)
	k.blok(Vector3(0, u.y - 0.16, 0), Vector3(u.x * 0.9, 0.02, u.z * 0.8))
	k.cat(KAYU, Tukang.KAYU)
	k.blok(Vector3(0.5, u.y - 0.02, 0.0), Vector3(0.5, 0.04, 0.7), Basis(Vector3.RIGHT, 0.7))
	_kain(k, Vector3(-0.7, u.y + 0.02, u.z * 0.52), Vector3.RIGHT, 0.7, 0.55, 0.03, f)
	_noda(k, Vector3(-0.7, u.y - 0.24, u.z * 0.52 + 0.05), Vector3.RIGHT, Vector3.UP, 0.14, f)


## Gundukan kain yang belum dicuci.
static func cucian(k: Tukang, u: Vector3, f: float) -> void:
	var r: float = minf(u.x, u.z) * 0.46
	var h: float = u.y * 0.66
	# Keranjang anyam dengan bibir tebal dan dua pegangan.
	k.cat(Tukang.PETI, Color(0.86, 0.66, 0.44, 0), 2.4)
	k.bubut(Vector3.ZERO, [[0.0, r * 0.78, 0.5], [h * 0.32, r * 0.9, 0.86], [h * 0.34, r * 0.95, 1.1], [h * 0.42, r * 0.95, 0.9], [h * 0.9, r, 1.0], [h * 0.92, r * 1.09, 1.2], [h, r * 1.08, 1.1], [h, r * 0.9, 0.5]], 11)
	k.cat(KAYU, Tukang.KAYU_TUA)
	for s: float in [-1.0, 1.0]:
		k.batang(Vector3(s * r * 1.08, h * 0.9, -0.14), Vector3(s * r * 1.22, h * 1.12, 0.0), 0.022, 4)
		k.batang(Vector3(s * r * 1.22, h * 1.12, 0.0), Vector3(s * r * 1.08, h * 0.9, 0.14), 0.022, 4)
	# Kain di dalamnya, dan tiga helai yang menjuntai keluar sampai ke tanah.
	var a: Adonan = k.x
	a.pakai(Tukang.KASA, LINEN, 1.1)
	var lalu: Array = []
	for j: int in 6:
		var q: float = float(j) / 5.0
		var kini: Array = []
		for i: int in 17:
			var s: float = TAU * float(i % 16) / 16.0
			# Lipatan yang berputar ke tengah, seperti kain yang dijejalkan begitu saja.
			var lipat: float = sin(s * 3.0 + f + q * 5.0) * 0.6 + sin(s * 5.0 - f * 2.0 - q * 8.0) * 0.5
			var naik: float = h * 0.92 + u.y * 0.3 * (1.0 - q * q) + lipat * u.y * 0.075 * (0.35 + q * (1.4 - q))
			var c: Color = Tukang.kali(LINEN, 0.74 + 0.26 * lipat)
			var noda: float = Vector2(cos(s) * q - 0.35, sin(s) * q - 0.25).length() + 0.3 * (Tukang.acak(f + float(i % 16) * 1.9 + float(j) * 4.3) - 0.5)
			c = c.lerp(Color(0.62, 0.36, 0.28, 0), 1.0 - smoothstep(0.45, 0.7, noda)).lerp(Color(0.34, 0.06, 0.05, 0), 1.0 - smoothstep(0.2, 0.45, noda))
			kini.append([k.t * Vector3(cos(s) * q * r * 1.06, naik, sin(s) * q * r * 1.06), c])
		if j > 0:
			for i: int in 16:
				a.segiempat(lalu[i][0], lalu[i + 1][0], kini[i + 1][0], kini[i][0], k.t.basis * Vector3.UP, lalu[i][1], lalu[i + 1][1], kini[i + 1][1], kini[i][1])
		lalu = kini
	for i: int in 3:
		var s: float = f + TAU * float(i) / 3.0
		var ke: Vector3 = Vector3(-sin(s), 0, cos(s))
		var tepi: Vector3 = Vector3(cos(s), 0, sin(s)) * r * 1.12 + Vector3(0, h + 0.02, 0)
		_kain(k, tepi, ke, 0.4 + 0.14 * Tukang.acak(s), h * (0.72 + 0.28 * Tukang.acak(s * 2.0)), 0.05, f + float(i) * 1.9, Tukang.kali(LINEN, 0.92))
		_noda(k, tepi * Vector3(1.09, 0.62, 1.09), ke, Vector3.UP, 0.13, f + float(i))


## Seprai di tali: kendur di antara jepitannya, menggembung ditiup angin, dan darahnya
## meresap ke kain. darah: [geser dari tengah, jarak dari tali, jari-jari]. sosok: lampu di
## baliknya menjatuhkan bayangan orang.
static func _sprei(k: Tukang, p: Vector3, lebar: float, tinggi: float, benih: float, w: Color, darah: Array, sosok: bool = false, orang: bool = true) -> void:
	var a: Adonan = k.x
	a.pakai(Tukang.KASA, w, 0.9)
	var kol: int = 26 if sosok else 11
	var bar: int = 22 if sosok else 8
	var angin: float = 0.06 if sosok else 0.1 + 0.32 * Tukang.acak(benih * 1.3)
	var lipat: float = 0.35 if sosok else 1.0
	var titik: Array[Vector3] = []
	var rona: Array[Color] = []
	for j: int in bar + 1:
		var v: float = float(j) / float(bar)
		for i: int in kol + 1:
			var s: float = float(i) / float(kol)
			var g: float = s * PI * 5.0 + benih + 0.9 * sin(benih * 2.0 + v * 2.4)
			var turun: float = tinggi * v * (1.0 + 0.05 * sin(benih + s * 5.0)) + 0.08 * absf(sin(s * PI * 2.0)) * (1.0 - v) + 0.12 * v * v * sin(s * 7.0 + benih * 2.0) * lipat
			var maju: float = sin(g) * (0.02 + 0.045 * v) * lipat + angin * v * v * (0.75 + 0.35 * sin(s * 3.0 + benih))
			titik.append(k.t * (p + Vector3((s - 0.5) * lebar * (1.0 - 0.07 * v * v), -turun, maju)))
			var c: Color = Tukang.kali(w, 0.82 + 0.2 * cos(g) * lipat - 0.1 * v + 0.06 * Tukang.acak(benih + float(i * 7 + j)))
			for d: Array in darah:
				var q: Vector2 = Vector2((s - 0.5) * lebar - float(d[0]), turun - float(d[1]))
				if q.y > 0.0:
					q.y *= 0.45
				var m: float = q.length() / float(d[2]) + 0.4 * (Tukang.acak(benih + float(i) * 3.1 + float(j) * 1.7) - 0.5)
				c = c.lerp(Color(0.66, 0.38, 0.3, 0), 1.0 - smoothstep(0.8, 1.25, m))
				c = c.lerp(Color(0.34, 0.06, 0.05, 0), 1.0 - smoothstep(0.35, 0.85, m))
			if sosok:
				var q: Vector2 = Vector2((s - 0.5) * lebar, turun)
				var sinar: float = clampf(1.15 - q.distance_to(Vector2(0.12, 0.95)) / 1.1, 0.0, 1.0)
				c = c.lerp(Color(1.3, 0.8, 0.4, 0.6), sinar * 0.92)
				if orang:
					c = c.lerp(Color(0.13, 0.07, 0.06, 0.0), _bayang_orang(q))
			rona.append(c)
	for j: int in bar:
		for i: int in kol:
			var n: int = j * (kol + 1) + i
			for luar: Vector3 in [Vector3.BACK, Vector3.FORWARD]:
				a.segiempat(titik[n], titik[n + 1], titik[n + kol + 2], titik[n + kol + 1], k.t.basis * luar, rona[n], rona[n + 1], rona[n + kol + 2], rona[n + kol + 1])
	k.cat(KAYU, Tukang.KAYU)
	for s: float in [-0.48, 0.0, 0.48]:
		k.blok(p + Vector3(s * lebar, 0.0, 0.012), Vector3(0.035, 0.12, 0.05))


## Seberapa gelap bayangan orang di satu titik kain: 0 kena lampu, 1 tertutup badannya.
static func _bayang_orang(q: Vector2) -> float:
	var kepala: float = 1.0 - smoothstep(0.88, 1.2, ((q - Vector2(-0.04, 0.5)) / Vector2(0.115, 0.15)).length())
	var h: float = q.y
	var separuh: float = 0.07
	if h > 0.7:
		separuh = lerpf(0.09, 0.27, clampf((h - 0.7) / 0.1, 0.0, 1.0)) if h < 0.8 else lerpf(0.27, 0.18, clampf((h - 0.8) / 0.4, 0.0, 1.0))
	var badan: float = 1.0 - smoothstep(separuh, separuh + 0.06, absf(q.x)) if h > 0.6 else 0.0
	# Satu tangannya menempel di kain.
	var lengan: float = 0.0
	for r: Array in [[Vector2(0.24, 0.84), Vector2(0.5, 1.02), 0.06], [Vector2(0.5, 1.02), Vector2(0.52, 0.68), 0.05], [Vector2(0.52, 0.66), Vector2(0.53, 0.52), 0.075]]:
		var d: Vector2 = r[1] - r[0]
		var dekat: Vector2 = (r[0] as Vector2) + d * clampf((q - (r[0] as Vector2)).dot(d) / d.length_squared(), 0.0, 1.0)
		lengan = maxf(lengan, 1.0 - smoothstep(float(r[2]), float(r[2]) + 0.05, q.distance_to(dekat)))
	return maxf(maxf(kepala, badan), lengan)


## Tali jemuran dengan sprei yang membeku di tengah kibasannya. Yang di baliknya tidak
## kelihatan. bagian: 0 semuanya, 1 tanpa sprei yang ada bayangannya, 2 hanya sprei itu, 3
## hanya sprei itu sesudah bayangannya pergi.
static func jemuran(k: Tukang, u: Vector3, f: float, sosok: bool = false, bagian: int = 0) -> void:
	var l: float = u.x * 0.5
	if bagian < 2:
		_tiang_jemuran(k, l)
	var x: float = -l + 0.2
	var i: int = 0
	while x < l - 0.5:
		var g: float = f + float(i) * 3.1
		var orang: bool = sosok and i == 1
		var w: float = minf(1.0 + 0.7 * Tukang.acak(g) if not orang else 1.9, l - 0.12 - x)
		var h: float = 1.45 + 0.55 * Tukang.acak(g * 2.0) if not orang else 1.95
		var c: float = x + w * 0.5
		var atas: float = 2.42 - 0.07 * (1.0 - pow(c / l, 2.0))
		var darah: Array = []
		if Tukang.acak(g * 4.0) < 0.65 and not orang:
			darah.append([w * (Tukang.acak(g * 6.0) - 0.5) * 0.5, h * (0.34 + 0.2 * Tukang.acak(g * 7.0)), 0.24 + 0.2 * Tukang.acak(g * 5.0)])
			darah.append([w * (Tukang.acak(g * 9.0) - 0.5) * 0.8, h * 0.7, 0.13])
		if bagian == 0 or orang == (bagian > 1):
			_sprei(k, Vector3(c, atas, 0), w, h, g, Tukang.kali(Color(1.2, 1.2, 1.2, 0), 0.86 + 0.2 * Tukang.acak(g * 3.0)), darah, orang, bagian != 3)
		if orang and bagian < 2:
			k.lentera(Vector3(c + 0.12, 0.5, -1.0), 0.0, 2.4, 6.0)
			k.cat(KAYU, Tukang.KAYU_TUA)
			k.blok(Vector3(c + 0.12, 0.25, -1.0), Vector3(0.36, 0.5, 0.36))
		if bagian < 2:
			k.cat(P, Tukang.SALJU)
			k.blok(Vector3(c, atas + 0.03, 0), Vector3(w * 0.96, 0.04, 0.05), Basis.IDENTITY, 0.7)
		x += w + 0.1 + 0.1 * Tukang.acak(g * 7.0)
		i += 1


static func _tiang_jemuran(k: Tukang, l: float) -> void:
	k.cat(KAYU, Tukang.KAYU_TUA)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * l, 1.25, 0), Vector3(0.12, 2.5, 0.12), Basis(Vector3.BACK, -s * 0.03), 0.8)
		k.blok(Vector3(s * l, 2.42, 0), Vector3(0.08, 0.08, 0.7))
	k.tali(Vector3(-l, 2.44, 0), Vector3(l, 2.44, 0), 0.07, 0.014)


## Jemuran yang lampunya ada di balik kain, dengan bayangan orang berdiri di sana. Kain yang
## berbayangan itu dibuat perubahan.gd, supaya bayangannya bisa pergi.
static func jemuran_sosok(k: Tukang, u: Vector3, f: float) -> void:
	jemuran(k, u, f, true, 1)


## Tanah beku yang digali dari liang, sekopnya masih menancap. Ada yang ikut tergali.
static func gundukan(k: Tukang, u: Vector3, f: float) -> void:
	var a: Adonan = k.x
	a.pakai(Tukang.PAHAT, Color.WHITE, 0.7)
	var lalu: Array = []
	for j: int in 5:
		var q: float = float(j) / 4.0
		var kini: Array = []
		for i: int in 13:
			var g: float = f + float(i % 12) * 2.3 + float(j) * 5.1
			var s: float = TAU * float(i) / 12.0
			var h: float = u.y * (1.0 - pow(q, 1.6)) * (0.82 + 0.36 * Tukang.acak(g)) - 0.06
			var c: Color = Tukang.kali(Color(0.62, 0.5, 0.43, 0), 0.7 + 0.5 * Tukang.acak(g * 1.7))
			if q < 0.7 and Tukang.acak(g * 2.9) < 0.42:
				c = Color(1.25, 1.3, 1.36, 0)
			kini.append([k.t * Vector3(cos(s) * q * u.x * 0.56, h, sin(s) * q * u.z * 0.56), c])
		if j > 0:
			for i: int in 12:
				a.segiempat(lalu[i][0], lalu[i + 1][0], kini[i + 1][0], kini[i][0], k.t.basis * Vector3.UP, lalu[i][1], lalu[i + 1][1], kini[i + 1][1], kini[i][1])
		lalu = kini
	k.cat(KAYU, Tukang.KAYU)
	k.batang(Vector3(u.x * 0.2, u.y * 0.7, 0.1), Vector3(u.x * 0.26, u.y + 1.05, -0.2), 0.026, 5)
	k.batang(Vector3(u.x * 0.26 - 0.12, u.y + 1.06, -0.2), Vector3(u.x * 0.26 + 0.12, u.y + 1.04, -0.2), 0.022, 4)
	k.cat(P, Tukang.BAJA)
	k.blok(Vector3(u.x * 0.196, u.y * 0.68, 0.12), Vector3(0.24, 0.34, 0.03), Basis(Vector3.RIGHT, -0.2))
	# Lengan yang ikut terangkat bersama tanahnya.
	k.cat(33, Color(0.7, 0.8, 0.76, 0), 5.0)
	var o: Vector3 = Vector3(-u.x * 0.2, u.y * 0.5, u.z * 0.2)
	k.batang(o, o + Vector3(-0.05, 0.36, 0.12), 0.04, 6, 0.028)
	for i: int in 4:
		k.batang(o + Vector3(-0.08 + 0.024 * float(i), 0.4, 0.12), o + Vector3(-0.13 + 0.045 * float(i), 0.5, 0.2 + 0.02 * float(i % 2)), 0.012, 4, 0.007)
	k.cat(TULANG, Color(0.86, 0.8, 0.68, 0), 4.0)
	k.x.tulang(k.t * Vector3(0.1, u.y * 0.36, u.z * 0.4), k.t * Vector3(0.44, u.y * 0.26, u.z * 0.46), 0.026)


## Lubang kubur yang belum ditutup: dasarnya tidak terlihat, tanahnya menumpuk di tepi.
static func liang_kubur(k: Tukang, _u: Vector3, f: float) -> void:
	k.cat(P, Color(0.015, 0.012, 0.018, 0))
	k.pelat([Vector3(-0.55, 0.1, -1.15), Vector3(0.55, 0.1, -1.15), Vector3(0.55, 0.1, 1.15), Vector3(-0.55, 0.1, 1.15)], Vector3(0, 0.01, 0))
	for i: int in 22:
		var g: float = f + float(i) * 3.3
		var s: float = TAU * float(i) / 22.0
		var p: Vector3 = Vector3(cos(s) * 0.78, 0.08, sin(s) * 1.4) * Vector3(1.0 + 0.16 * Tukang.acak(g), 1.0, 1.0 + 0.12 * Tukang.acak(g * 1.7))
		k.cat(Tukang.PAHAT, Tukang.kali(Color(0.62, 0.5, 0.43, 0), 0.6 + 0.6 * Tukang.acak(g * 2.3)), 1.6)
		k.blok(p, Vector3(0.26, 0.14 + 0.2 * Tukang.acak(g * 3.1), 0.3), Basis.from_euler(Vector3(0.3 * Tukang.acak(g), g, 0.3)), 0.6)


# --- Rumah es, kripta, dan gubuk -----------------------------------------------------------------------------

## Balok es dengan orang di dalamnya. Separuh badannya sudah terpahat keluar.
static func balok_es(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(P, ES)
	k.blok(Vector3(0, 0.27, 0), Vector3(u.x, 0.54, u.z), Basis.IDENTITY, 0.97)
	# Sudutnya memutih, dan retakan menjalar di sisinya.
	k.cat(P, ES_TEPI)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		k.batang(Vector3(s.x * u.x * 0.5, 0, s.y * u.z * 0.5), Vector3(s.x * u.x * 0.486, 0.55, s.y * u.z * 0.486), 0.026, 4)
	for s: float in [-1.0, 1.0]:
		k.batang(Vector3(s * u.x * 0.488, 0.54, -u.z * 0.486), Vector3(s * u.x * 0.488, 0.54, u.z * 0.486), 0.022, 4)
		k.batang(Vector3(-u.x * 0.486, 0.54, s * u.z * 0.488), Vector3(u.x * 0.486, 0.54, s * u.z * 0.488), 0.022, 4)
		for i: int in 4:
			var g: float = f + float(i) * 2.7 + s
			var p: Vector3 = Vector3(s * (u.x * 0.5 + 0.002), 0.06 + 0.2 * Tukang.acak(g), u.z * (Tukang.acak(g * 1.7) - 0.5) * 0.8)
			var q: Vector3 = p + Vector3(0, 0.1 + 0.18 * Tukang.acak(g * 2.3), (Tukang.acak(g * 3.1) - 0.5) * 0.5)
			k.batang(p, q, 0.008, 3)
			k.batang(q, q + Vector3(0, 0.08, 0.16 * (Tukang.acak(g * 4.1) - 0.5)), 0.006, 3)
	k.tempel("mayat", Tukang.letak(Vector3(0, 0.6, 0.86), PI, PI * 0.5), Color(0.66, 0.84, 1.0))
	k.cat(P, Color(0.48, 0.66, 0.76, 0.32))
	for s: float in [-1.0, 1.0]:
		k.pelat([Vector3(s * u.x * 0.48, 0.52, -u.z * 0.48), Vector3(s * u.x * 0.48, 0.52, u.z * 0.48), Vector3(s * u.x * 0.46, 0.78, u.z * 0.3), Vector3(s * u.x * 0.46, 0.98, -u.z * 0.06), Vector3(s * u.x * 0.46, 0.84, -u.z * 0.4)], Vector3(0.13, 0, 0))
	k.blok(Vector3(0, 0.74, -u.z * 0.46), Vector3(u.x * 0.96, 0.44, 0.15), Basis(Vector3.RIGHT, 0.06), 0.8)
	k.blok(Vector3(0.05, 0.68, u.z * 0.24), Vector3(u.x * 0.8, 0.34, 0.5), Basis(Vector3.UP, 0.1), 0.8)
	k.cat(P, ES_TEPI)
	for s: float in [-1.0, 1.0]:
		var puncak: Array[Vector3] = [Vector3(s * u.x * 0.42, 0.52, u.z * 0.48), Vector3(s * u.x * 0.42, 0.79, u.z * 0.3), Vector3(s * u.x * 0.42, 0.99, -u.z * 0.06), Vector3(s * u.x * 0.42, 0.85, -u.z * 0.4), Vector3(s * u.x * 0.42, 0.52, -u.z * 0.48)]
		for i: int in 4:
			k.batang(puncak[i], puncak[i + 1], 0.024, 4)
	k.cat(P, Color(0.7, 0.86, 1.0, 0.2))
	for i: int in 6:
		var g: float = f + float(i) * 1.9
		k.blok(Vector3((Tukang.acak(g) - 0.5) * 1.5, 0.05, u.z * (Tukang.acak(g * 2.0) - 0.5) * 1.2), Vector3(0.16, 0.12, 0.13), Basis.from_euler(Vector3(g, g * 2.0, 0.3)), 0.6)


## Meja putar rumah mayat: jenazah baru masuk di satu sisi, yang lama digeser ke sisi lain.
static func meja_putar(k: Tukang, u: Vector3, _f: float) -> void:
	var r: float = u.x * 0.5
	k.cat(Tukang.PAHAT, BATU, 1.0)
	k.bubut(Vector3.ZERO, [[0.0, r * 0.5, 0.6], [0.1, r * 0.46], [0.36, r * 0.36]], 8)
	# Rantai penggeraknya masuk ke lubang air di lantai.
	k.rantai(Vector3(r * 0.4, 0.16, 0.0), Vector3(r * 1.25, 0.03, 0.12), 0.04)
	k.cat(P, Color(0.03, 0.05, 0.07, 0))
	k.bubut(Vector3(r * 1.3, 0.0, 0.12), [[0.0, 0.2], [0.012, 0.18]], 9)
	k.lentera(Vector3(0, u.y + 1.75, 0), 1.6, 2.4, 6.5)


## Papan yang berputar beserta isinya.
static func meja_putar_atas(k: Tukang, u: Vector3) -> void:
	var r: float = u.x * 0.5
	k.cat(KAYU, Color(0.8, 0.7, 0.62, 0))
	k.bubut(Vector3(0, 0.36, 0), [[0.0, r * 0.94, 0.6], [0.02, r, 0.9], [u.y - 0.36, r, 1.1]], 14)
	k.cat(P, Tukang.BESI)
	k.bubut(Vector3(0, 0.4, 0), [[0.0, r * 1.01], [0.07, r * 1.02], [0.1, r * 1.0]], 14)
	for i: int in 6:
		var s: float = TAU * float(i) / 6.0
		k.batang(Vector3(cos(s) * r * 1.0, 0.44, sin(s) * r), Vector3(cos(s) * r * 1.16, 0.44, sin(s) * r * 1.16), 0.024, 4)
	k.tempel("terbungkus", Tukang.letak(Vector3(-0.42, u.y, 0.0), 0.1), Color(0.9, 0.98, 1.08))
	k.tempel("terbungkus", Tukang.letak(Vector3(0.42, u.y, 0.05), PI - 0.08), Color(0.84, 0.92, 1.04))
	k.cat(P, Color(0.8, 0.92, 1.0, 0.08))
	k.bubut(Vector3(0, u.y, 0), [[0.0, r * 0.3], [0.03, r * 0.2], [0.05, r * 0.05]], 7)


static func sarkofagus(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(Tukang.PAHAT, Color(1.1, 1.08, 1.02, 0), 0.9)
	k.blok(Vector3(0, 0.07, 0), Vector3(u.x * 1.1, 0.14, u.z * 1.05))
	k.blok(Vector3(0, u.y * 0.42, 0), Vector3(u.x * 0.9, u.y * 0.6, u.z * 0.92))
	k.blok(Vector3(0, u.y * 0.78, 0), Vector3(u.x, 0.14, u.z), Basis.IDENTITY, 0.95)
	# Suster batu yang berbaring di tutupnya: bantal, kerudung, wajah, tangan berdoa, dan
	# jubah dengan lipatan yang celahnya gelap.
	var batu: Color = Color(1.36, 1.32, 1.24, 0)
	var celah: Color = Color(0.42, 0.4, 0.38, 0)
	var y: float = u.y * 0.78 + 0.07
	var z: float = -u.z * 0.34
	k.cat(Tukang.PAHAT, Tukang.kali(batu, 0.8), 1.6)
	k.blok(Vector3(0, y + 0.05, z), Vector3(u.x * 0.56, 0.1, 0.4), Basis.IDENTITY, 0.86)
	k.cat(Tukang.PAHAT, batu, 1.6)
	k.x.batang(k.t * Vector3(0, y + 0.13, z - 0.17), k.t * Vector3(0, y + 0.1, z + 0.3), [[0.0, 0.08, 0.05], [0.2, 0.16, 0.085], [0.6, 0.17, 0.08], [1.0, 0.25, 0.08]], 8, [0.7, 0.8, 0.75, 0.9])
	k.x.batang(k.t * Vector3(0, y + 0.19, z - 0.12), k.t * Vector3(0, y + 0.19, z + 0.13), [[0.0, 0.05], [0.25, 0.098], [0.65, 0.094], [1.0, 0.05]], 8, [0.9, 1.1, 1.15, 0.9])
	k.x.batang(k.t * Vector3(0, y + 0.28, z - 0.02), k.t * Vector3(0, y + 0.284, z + 0.04), [[0.0, 0.01], [0.8, 0.02], [1.0, 0.008]], 4)
	k.x.batang(k.t * Vector3(0, y + 0.1, z + 0.2), k.t * Vector3(0, y + 0.09, u.z * 0.45), [[0.0, 0.13, 0.08], [0.08, 0.27, 0.12], [0.3, 0.2, 0.12], [0.5, 0.21, 0.13], [0.95, 0.27, 0.11], [1.0, 0.24, 0.09]], 9, [0.8, 1.1, 0.95, 1.0, 1.1, 0.8])
	for s: float in [-1.0, 1.0]:
		k.x.batang(k.t * Vector3(s * 0.27, y + 0.14, z + 0.3), k.t * Vector3(s * 0.23, y + 0.17, z + 0.58), [[0.0, 0.06], [1.0, 0.062]], 6)
		k.x.batang(k.t * Vector3(s * 0.23, y + 0.17, z + 0.58), k.t * Vector3(s * 0.03, y + 0.3, z + 0.42), [[0.0, 0.062], [0.8, 0.045], [1.0, 0.034]], 6)
		k.batang(Vector3(s * 0.022, y + 0.29, z + 0.42), Vector3(s * 0.012, y + 0.48, z + 0.36), 0.032, 5, 0.012)
		k.blok(Vector3(s * 0.08, y + 0.16, u.z * 0.46), Vector3(0.1, 0.2, 0.08), Basis(Vector3.RIGHT, -0.2), 0.7)
	k.cat(P, celah)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * 0.04, y + 0.276, z - 0.015), Vector3(0.036, 0.012, 0.014))
	k.blok(Vector3(0, y + 0.274, z + 0.07), Vector3(0.045, 0.012, 0.01))
	for i: int in 5:
		var x: float = (float(i) - 2.0) * 0.07
		k.batang(Vector3(x, y + 0.232 - 0.5 * x * x * 3.0, z + 0.66), Vector3(x * 1.5, y + 0.2 - 0.5 * x * x * 4.0, u.z * 0.43), 0.012, 3)
	k.gambar(Vector3(0, u.y * 0.42, u.z * 0.46 + 0.006), Vector3(u.x * 0.3, 0, 0), Vector3(0, u.y * 0.16, 0), Tukang.PLAKAT, Rect2(0, 0, 0.5, 0.25), Color(0.9, 0.88, 0.8, 0.05))
	if Tukang.acak(f * 2.7) < 0.7:
		k.gerombol(Vector3(u.x * 0.3, y, u.z * 0.36), 3, 1.2, 4.6)


## Tiang dari tulang di tengah Rumah Tulang, dengan lilin di tiap batok.
static func pilar_tulang(k: Tukang, u: Vector3, _f: float) -> void:
	var r: float = u.x * 0.42
	k.cat(Tukang.PAHAT, BATU, 1.0)
	k.bubut(Vector3.ZERO, [[0.0, r * 1.5, 0.6], [0.2, r * 1.5], [0.24, r * 1.16]], 8, PI / 8.0)
	k.cat(TULANG, Color(0.42, 0.35, 0.27, 0), 2.0)
	k.bubut(Vector3(0, 0.2, 0), [[0.0, r * 0.84], [2.6, r * 0.72], [3.0, r * 1.0], [u.y - 0.2, r * 2.0]], 8)
	for j: int in 5:
		var y: float = 0.5 + 0.56 * float(j)
		var n: int = 9
		for i: int in n:
			var s: float = TAU * (float(i) + 0.5 * float(j % 2)) / float(n)
			var luar: Vector3 = Vector3(cos(s), 0, sin(s))
			tengkorak_kecil(k, luar * r * 0.92 + Vector3(0, y, 0), luar, 0.14, float(i) * 1.7 + float(j) * 5.0)
		for i: int in 16:
			var s: float = TAU * float(i) / 16.0
			var g: float = 0.62 + 0.4 * Tukang.acak(float(i) * 1.9 + float(j))
			k.cat(TULANG, Color(g, g * 0.94, g * 0.78, 0), 4.0)
			var p: Vector3 = Vector3(cos(s) * r * 0.92, y + 0.14, sin(s) * r * 0.92)
			k.batang(p, p + Vector3(0, 0.28, 0), 0.042, 4)
	for i: int in 16:
		var s: float = TAU * float(i) / 16.0
		k.cat(TULANG, Color(0.95, 0.88, 0.72, 0), 3.0)
		k.x.tulang(k.t * Vector3(cos(s) * r * 0.86, 2.95, sin(s) * r * 0.86), k.t * Vector3(cos(s) * r * 2.12, u.y - 0.25, sin(s) * r * 2.12), 0.036)
		if i % 2 == 0:
			tengkorak_kecil(k, Vector3(cos(s + 0.2) * r * 1.5, 3.42, sin(s + 0.2) * r * 1.5), Vector3(cos(s + 0.2), -0.3, sin(s + 0.2)), 0.13, float(i) * 2.3)
	for i: int in 4:
		var s: float = TAU * float(i) / 4.0 + 0.4
		k.gerombol(Vector3(cos(s) * r * 1.28, 0.22, sin(s) * r * 1.28), 3, 1.6 if i % 2 == 0 else 0.0, 6.0)


static func perkakas(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(KAYU, Tukang.KAYU_TUA)
	for y: float in [0.8, 1.6]:
		k.blok(Vector3(0, y, -u.z * 0.42), Vector3(u.x, 0.1, 0.06))
	for i: int in 5:
		var x: float = (float(i) - 2.0) * u.x * 0.2
		var miring: float = (Tukang.acak(f + float(i)) - 0.5) * 0.14
		k.cat(KAYU, Tukang.KAYU)
		k.batang(Vector3(x, 0.34, -0.04), Vector3(x + miring, 1.8, -0.14), 0.024, 5)
		k.cat(P, Tukang.BAJA)
		if i % 2 == 0:
			k.pelat([Vector3(x - 0.12, 0.36, -0.03), Vector3(x + 0.12, 0.36, -0.03), Vector3(x + 0.1, 0.08, 0.02), Vector3(x, 0.0, 0.03), Vector3(x - 0.1, 0.08, 0.02)], Vector3(0, 0, 0.02))
		else:
			k.batang(Vector3(x - 0.3, 0.3, 0.02), Vector3(x, 0.4, -0.03), 0.022, 4, 0.03)
			k.batang(Vector3(x, 0.4, -0.03), Vector3(x + 0.3, 0.3, 0.02), 0.03, 4, 0.006)
	k.tali(Vector3(-u.x * 0.4, 1.62, -0.06), Vector3(-u.x * 0.2, 1.62, -0.06), 0.24, 0.024)


## Meja si pencatat: buku, koin, dan label jempol yang belum dipakai.
static func meja_catat(k: Tukang, u: Vector3, f: float) -> void:
	Perabot._meja(k, u, Color(0.8, 0.66, 0.56, 0))
	Perabot.lembar(k, Vector3(-0.1, u.y + 0.014, 0.06), 0.1, Vector2(0.62, 0.42), Tukang.PLAKAT, Rect2(0, 0.5, 0.5, 0.5))
	for i: int in 5:
		var g: float = f + float(i) * 1.7
		k.gambar(Vector3(0.36 + 0.3 * Tukang.acak(g), u.y + 0.01 + 0.004 * float(i), 0.24 * (Tukang.acak(g * 2.0) - 0.3)), Vector3(0.09, 0, 0.02), Vector3(0, 0, -0.05), Adonan.Sel.LABEL)
	k.cat(P, Tukang.KUNINGAN)
	for i: int in 6:
		k.bubut(Vector3(-0.56 + 0.07 * float(i % 3), u.y + 0.012 * float(i / 3), 0.2 + 0.05 * Tukang.acak(float(i))), [[0.0, 0.034], [0.012, 0.034]], 6)
	Perabot.tengkorak(k, Vector3(-0.58, u.y, -0.16), 0.4, 1.0)
	k.gerombol(Vector3(0.1, u.y, -0.22), 3, 1.8, 6.0)


# --- Halaman ---------------------------------------------------------------------------------------------------

static func _roda(k: Tukang, p: Vector3, besar: float) -> void:
	k.tempel("roda", Tukang.letak(p, 0.0, 0.0, 0.0, besar))


## Kereta jenazah hitam. Lenteranya masih menyala, kusirnya tidak ada.
static func kereta(k: Tukang, u: Vector3, _f: float) -> void:
	var hitam: Color = Color(0.36, 0.33, 0.37, 0)
	k.cat(PANEL, hitam, 0.9)
	k.blok(Vector3(0, 1.45, -0.25), Vector3(1.34, 1.5, 2.2), Basis.IDENTITY, 1.06)
	k.cat(P, Color(0.1, 0.09, 0.11, 0))
	k.blok(Vector3(0, 0.66, 0), Vector3(1.0, 0.14, u.z * 0.96))
	k.blok(Vector3(0, 2.26, -0.25), Vector3(1.6, 0.14, 2.5))
	k.cat(P, Tukang.KUNINGAN)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * 0.8, 2.26, -0.25), Vector3(0.04, 0.07, 2.52))
		for z: float in [-1.42, 0.92]:
			k.bubut(Vector3(s * 0.72, 2.32, z), [[0.0, 0.06], [0.1, 0.03], [0.2, 0.07], [0.3, 0.01]], 6)
	# Jendela dengan tirai merah, dan jenazah yang terlihat samar.
	for s: float in [-1.0, 1.0]:
		k.gambar(Vector3(s * 0.712, 1.62, -0.25), Vector3(0, 0, -s * 0.72), Vector3(0, 0.34, 0), Adonan.Sel.TIRAI, Rect2(0, 0, 1, 1), Color(0.8, 0.6, 0.6, 0.06))
		k.cat(P, Tukang.KUNINGAN)
		k.blok(Vector3(s * 0.72, 1.98, -0.25), Vector3(0.03, 0.05, 1.5))
		k.blok(Vector3(s * 0.72, 1.26, -0.25), Vector3(0.03, 0.05, 1.5))
		for z: float in [-1.05, 1.15]:
			_roda(k, Vector3(s * 0.84, 0.55 if z > 0.0 else 0.62, z), 1.0 if z > 0.0 else 1.12)
		k.cat(P, Tukang.BESI)
		k.batang(Vector3(s * 0.74, 1.7, 0.95), Vector3(s * 0.96, 1.8, 1.05), 0.018, 4)
		k.lentera(Vector3(s * 0.96, 1.36, 1.05), 0.0, 2.6 if s > 0.0 else 0.0, 7.0)
	# Bangku kusir dan tiang tariknya.
	k.cat(PANEL, hitam, 0.9)
	k.blok(Vector3(0, 1.16, 1.2), Vector3(1.1, 0.12, 0.5))
	k.blok(Vector3(0, 0.88, 1.5), Vector3(1.0, 0.5, 0.06), Basis(Vector3.RIGHT, -0.4))
	k.cat(KAYU, Tukang.KAYU_TUA)
	for s: float in [-1.0, 1.0]:
		k.batang(Vector3(s * 0.42, 0.66, 1.5), Vector3(s * 0.46, 0.86, 4.4), 0.04, 5)
	_peti(k, Vector3(0.0, 2.33, -0.3), 0.05, 0.8)
	k.cat(P, Tukang.SALJU)
	k.blok(Vector3(0.04, 2.37, -0.25), Vector3(1.5, 0.1, 2.36), Basis.IDENTITY, 0.94)
	k.blok(Vector3(0, 2.9, -0.4), Vector3(0.5, 0.09, 1.6), Basis.IDENTITY, 0.7)
	k.blok(Vector3(0, 1.25, 1.2), Vector3(0.9, 0.08, 0.4), Basis.IDENTITY, 0.8)


## Kudanya mati berdiri di tali kekangnya, dan tinggal tulang.
static func rangka_kuda(k: Tukang, _u: Vector3, f: float) -> void:
	var gading: Color = Color(1.0, 0.94, 0.8, 0)
	k.cat(TULANG, gading, 3.0)
	var a: Adonan = k.x
	var punggung: Array[Vector3] = [Vector3(0, 0.86, -1.28), Vector3(0, 1.1, -1.05), Vector3(0, 1.32, -0.8), Vector3(0, 1.3, -0.3), Vector3(0, 1.28, 0.2), Vector3(0, 1.38, 0.55), Vector3(0, 1.6, 0.86), Vector3(0, 1.88, 1.02)]
	for i: int in punggung.size() - 1:
		var p: Vector3 = punggung[i]
		var q: Vector3 = punggung[i + 1]
		var leher: bool = i >= 5
		for j: int in 4:
			var c: Vector3 = p.lerp(q, (float(j) + 0.5) / 4.0)
			var besar: float = 0.13 if leher else 0.1 if i > 0 else 0.06
			k.blok(c, Vector3(besar, besar * 0.8, besar * 1.1), Basis(Vector3.RIGHT, -0.9 if leher else 0.0), 0.8)
			if i >= 1 and not leher:
				k.batang(c, c + Vector3(0, 0.17, -0.04), 0.022, 3, 0.01)
	# Tulang rusuk, melengkung lalu bertemu di tulang dada.
	for i: int in 10:
		var z: float = 0.46 - 0.12 * float(i)
		var r: float = 0.31 - 0.011 * absf(float(i) - 4.0)
		var dalam: float = 0.36 - 0.012 * maxf(0.0, float(i) - 5.0) * 2.0
		for s: float in [-1.0, 1.0]:
			var lalu: Vector3 = Vector3(0, 1.31, z)
			for j: int in 5:
				var g: float = lerpf(0.45, 2.75 if i < 7 else 2.1, float(j + 1) / 5.0)
				var kini: Vector3 = Vector3(s * sin(g) * r, 1.0 + cos(g) * dalam, z - 0.035 * float(j))
				k.batang(lalu, kini, 0.023 - 0.002 * float(j), 4)
				lalu = kini
	k.batang(Vector3(0, 0.7, 0.5), Vector3(0, 0.66, -0.2), 0.045, 5)
	for s: float in [-1.0, 1.0]:
		# Panggul dan tulang belikat.
		k.pelat([Vector3(s * 0.05, 1.38, -0.84), Vector3(s * 0.23, 1.28, -0.6), Vector3(s * 0.23, 1.02, -0.86), Vector3(s * 0.08, 1.1, -1.06)], Vector3(0.045, 0, 0))
		k.pelat([Vector3(s * 0.09, 1.46, 0.36), Vector3(s * 0.15, 1.42, 0.62), Vector3(s * 0.23, 0.96, 0.68), Vector3(s * 0.22, 1.0, 0.52)], Vector3(0.04, 0, 0))
		for kaki: Array in [[Vector3(s * 0.21, 1.0, 0.6), Vector3(s * 0.22, 0.7, 0.44), Vector3(s * 0.2, 0.38, 0.52), Vector3(s * 0.2, 0.09, 0.5)], [Vector3(s * 0.2, 1.08, -0.84), Vector3(s * 0.24, 0.76, -0.6), Vector3(s * 0.21, 0.44, -0.96), Vector3(s * 0.21, 0.09, -0.86)]]:
			for j: int in 3:
				a.tulang(k.t * (kaki[j] as Vector3), k.t * (kaki[j + 1] as Vector3), 0.052 - 0.007 * float(j))
				k.blok(kaki[j + 1], Vector3(0.1, 0.09, 0.1), Basis.IDENTITY, 0.8)
			k.cat(P, Color(0.2, 0.16, 0.14, 0))
			k.bubut((kaki[3] as Vector3) - Vector3(0, 0.09, -0.02), [[0.0, 0.095], [0.1, 0.06]], 6)
			k.cat(TULANG, gading, 3.0)
	# Tengkorak kuda: dahi lebar, moncong panjang, rahang segitiga yang terpisah.
	var o: Vector3 = Vector3(0, 1.98, 1.0)
	var m: Vector3 = Vector3(0, 1.5, 1.46)
	a.batang(k.t * o, k.t * m, [[0.0, 0.06, 0.08], [0.12, 0.115, 0.12], [0.34, 0.12, 0.1], [0.5, 0.082, 0.078], [0.82, 0.058, 0.06], [0.95, 0.066, 0.056], [1.0, 0.04, 0.04]], 8, [0.8, 1.05, 1.1, 1.0, 0.95, 1.0, 0.8])
	for s: float in [-1.0, 1.0]:
		k.pelat([Vector3(s * 0.075, 1.86, 0.98), Vector3(s * 0.085, 1.6, 0.94), Vector3(s * 0.06, 1.46, 1.08), Vector3(s * 0.03, 1.34, 1.38), Vector3(s * 0.035, 1.4, 1.41), Vector3(s * 0.06, 1.62, 1.18)], Vector3(0.026, 0, 0))
		for i: int in 5:
			var p: Vector3 = Vector3(s * 0.045, 1.6, 1.24).lerp(Vector3(s * 0.03, 1.44, 1.42), float(i) / 4.0)
			k.blok(p, Vector3(0.022, 0.05, 0.024), Basis(Vector3.RIGHT, 0.8))
	k.cat(P, Color(0.03, 0.02, 0.02, 0))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * 0.108, 1.86, 1.14), Vector3(0.05, 0.075, 0.095), Basis(Vector3.RIGHT, 0.8), 0.8)
		k.blok(Vector3(s * 0.045, 1.59, 1.42), Vector3(0.03, 0.03, 0.1), Basis(Vector3.RIGHT, 0.8), 0.7)
	# Surai dan ekor yang tinggal beberapa helai.
	k.cat(29, Color(0.7, 0.6, 0.55, 0), 2.0)
	for i: int in 9:
		var p: Vector3 = Vector3(0, 1.4, 0.5).lerp(Vector3(0, 2.02, 0.98), float(i) / 8.0)
		var s: float = 1.0 if i % 3 else -1.0
		var j: float = 0.24 + 0.2 * Tukang.acak(f + float(i))
		k.pelat([p + Vector3(0, 0.05, -0.05), p + Vector3(0, 0.05, 0.03), p + Vector3(s * 0.13, -j, -0.04), p + Vector3(s * 0.12, -j * 0.8, -0.09)], Vector3(0.012, 0, 0))
	for i: int in 5:
		var x: float = (float(i) - 2.0) * 0.03
		k.batang(Vector3(x, 0.92, -1.28), Vector3(x * 2.4, 0.3 + 0.1 * Tukang.acak(f + float(i) * 3.0), -1.36), 0.022, 4, 0.006)
	# Kalung kuda dan tali kekangnya, dengan salju di punggung.
	k.cat(P, Color(0.2, 0.13, 0.1, 0))
	for i: int in 9:
		var s: float = TAU * float(i) / 9.0
		var t: float = TAU * float(i + 1) / 9.0
		k.batang(Vector3(sin(s) * 0.2, 1.24 + cos(s) * 0.32, 0.72 - cos(s) * 0.08), Vector3(sin(t) * 0.2, 1.24 + cos(t) * 0.32, 0.72 - cos(t) * 0.08), 0.05, 5)
	for s: float in [-1.0, 1.0]:
		k.batang(Vector3(s * 0.2, 1.16, 0.72), Vector3(s * 0.44, 0.84, -1.2), 0.022, 4)
		k.batang(Vector3(s * 0.1, 1.66, 1.28), Vector3(s * 0.19, 1.34, 0.7), 0.012, 4)
	k.batang(Vector3(-0.09, 1.7, 1.26), Vector3(0.09, 1.7, 1.26), 0.014, 4)
	k.cat(P, Tukang.SALJU)
	for i: int in 5:
		k.blok(Vector3(0, 1.47, -0.7 + 0.28 * float(i)), Vector3(0.12, 0.05, 0.22), Basis.IDENTITY, 0.6)


static func jerami(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(Adonan.Sel.KAIN, Color(0.86, 0.7, 0.36, 0), 1.6)
	k.blok(Vector3(0, u.y * 0.5, 0), u, Basis.IDENTITY, 0.94)
	k.cat(P, Color(0.62, 0.48, 0.24, 0))
	for i: int in 16:
		var g: float = f + float(i) * 1.7
		var p: Vector3 = Vector3((Tukang.acak(g) - 0.5) * u.x, u.y * Tukang.acak(g * 2.0), (Tukang.acak(g * 3.0) - 0.5) * u.z)
		k.batang(p, p + Vector3(Tukang.acak(g * 4.0) - 0.5, Tukang.acak(g * 5.0) * 0.5, Tukang.acak(g * 6.0) - 0.5) * 0.6, 0.009, 3, 0.003)
	k.cat(P, Tukang.TALI)
	for s: float in [-0.25, 0.25]:
		k.blok(Vector3(s * u.x, u.y * 0.5, 0), Vector3(0.03, u.y * 1.02, u.z * 1.02))


## Peti yang menunggu giliran dikubur, ditumpuk sampai menutup pandangan.
static func peti_tumpuk(k: Tukang, u: Vector3, f: float) -> void:
	var lapis: int = maxi(2, roundi(u.y / 0.62))
	for j: int in lapis:
		var n: int = 3 if j < lapis - 1 else 2
		for i: int in n:
			var g: float = f + float(i) * 2.9 + float(j) * 7.1
			var geser: Vector3 = Vector3((float(i) - float(n - 1) * 0.5) * 0.76, 0.03 + 0.58 * float(j), (Tukang.acak(g) - 0.5) * 0.22)
			_peti(k, geser, (PI if Tukang.acak(g * 2.0) < 0.5 else 0.0) + (Tukang.acak(g * 3.0) - 0.5) * 0.16, 0.78 + 0.34 * Tukang.acak(g * 5.0), j == lapis - 1 or (i == n - 1 and j == lapis - 2))
		if j < lapis - 1:
			k.cat(KAYU, Tukang.KAYU_TUA)
			for z: float in [-0.6, 0.6]:
				k.blok(Vector3(0, 0.56 + 0.58 * float(j), z), Vector3(u.x, 0.07, 0.1))
	var y: float = 0.03 + 0.58 * float(lapis - 1) + 0.52
	if Tukang.acak(f * 3.0) < 0.5:
		Perabot.tengkorak(k, Vector3(0.3, y + 0.05, 0.5), 0.3, 1.1)


## Peti yang dibuka lagi. Isinya belum membusuk, tanahnya terlalu beku untuk dikubur.
static func peti_terbuka(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(KAYU, Tukang.KAYU_TUA)
	for z: float in [-0.62, 0.62]:
		k.blok(Vector3(0, 0.13, z), Vector3(1.05, 0.26, 0.16))
	k.tempel("peti_badan", Tukang.letak(Vector3(0, 0.26, 0), 0.0, 0.0, 0.0, u.z / 2.0))
	k.tempel("mayat", Tukang.letak(Vector3(0, 0.44, 0.86), PI, PI * 0.5), Color(0.86, 0.98, 1.06))
	k.tempel("peti_tutup", Tukang.letak(Vector3(0.66, 0.05, 0.1), 0.06, 0.0, 1.15, u.z / 2.0))
	k.cat(P, Tukang.kali(Tukang.SALJU, 0.8))
	k.bubut(Vector3(0.05, 0.4, 0.62), [[0.0, 0.26], [0.09, 0.18], [0.13, 0.05]], 7)
	k.lentera(Vector3(-0.78, 0.0, -0.5), 0.0, 3.2, 8.5)
	k.gerombol(Vector3(-0.7, 0.0, 0.55), 5, 0.0)
	k.gerombol(Vector3(0.1, 0.0, -1.25), 4, 0.0)
	# Linggis yang dipakai membukanya.
	k.cat(P, Tukang.BESI)
	k.batang(Vector3(-0.44, 0.62, -0.2), Vector3(-0.78, 0.03, 0.34), 0.02, 5)
	k.bercak(k.t * Vector3(-0.3, 0.02, 1.2), 0.34, f)


## Tiga peti disandarkan berdiri supaya muat. Yang di tengah masih kosong.
static func peti_tegak(k: Tukang, _u: Vector3, f: float) -> void:
	k.cat(KAYU, Tukang.KAYU_TUA)
	for s: float in [-1.3, 1.3]:
		k.blok(Vector3(s, 0.95, -0.24), Vector3(0.12, 1.9, 0.12))
	k.blok(Vector3(0, 1.72, -0.2), Vector3(2.8, 0.12, 0.1))
	for i: int in 3:
		var x: float = (float(i) - 1.0) * 0.88
		var miring: float = (Tukang.acak(f + float(i) * 2.1) - 0.5) * 0.12
		var tegak: Transform3D = Tukang.letak(Vector3(x, 1.0, -0.1), miring, PI * 0.5 - 0.1)
		k.tempel("peti_badan", tegak, Color(1.05, 0.98, 0.9))
		if i != 1:
			k.tempel("terbungkus", tegak * Transform3D(Basis.IDENTITY, Vector3(0, 0.07, 0.04)), Color(0.94, 0.98, 1.04))
		k.cat(P, Tukang.kali(Tukang.SALJU, 0.84))
		k.blok(Vector3(x, 2.03, -0.12), Vector3(0.42, 0.12, 0.36), Basis(Vector3.UP, miring), 0.7)
	k.tempel("peti_tutup", Tukang.letak(Vector3(1.62, 0.96, 0.02), -0.5, PI * 0.5 - 0.22))
	k.gerombol(Vector3(0.0, 0.0, 0.5), 6, 2.4, 7.0)


static func bangku_gereja(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(KAYU, Tukang.KAYU)
	k.blok(Vector3(0, 0.45, -0.04), Vector3(u.x, 0.06, 0.42))
	k.blok(Vector3(0, 0.76, u.z * 0.36), Vector3(u.x * (0.62 if Tukang.acak(f) < 0.5 else 1.0), 0.34, 0.05), Basis(Vector3.RIGHT, 0.12))
	k.cat(PANEL, Tukang.KAYU_TUA, 1.0)
	for s: float in [-1.0, 1.0]:
		k.pelat([Vector3(s * u.x * 0.49, 0, -u.z * 0.42), Vector3(s * u.x * 0.49, 0, u.z * 0.46), Vector3(s * u.x * 0.49, u.y, u.z * 0.48), Vector3(s * u.x * 0.49, u.y * 0.92, u.z * 0.26), Vector3(s * u.x * 0.49, 0.62, -u.z * 0.3)], Vector3(0.07, 0, 0))
	k.cat(P, Tukang.SALJU)
	k.blok(Vector3(-0.5, 0.5, -0.04), Vector3(1.4, 0.07, 0.38), Basis.IDENTITY, 0.8)
	k.blok(Vector3(0.6, 0.95, u.z * 0.38), Vector3(1.1, 0.06, 0.08))
	if Tukang.acak(f * 2.3) < 0.6:
		k.lilin(Vector3(0.7, 0.48, 0.0), 0.12, 0.028)
		k.lilin(Vector3(0.82, 0.48, 0.06), 0.07, 0.026)


static func tiang_patah(k: Tukang, u: Vector3, f: float) -> void:
	var r: float = u.x * 0.42
	k.cat(Tukang.PAHAT, Color(1.1, 1.05, 0.96, 0), 0.8)
	k.bubut(Vector3.ZERO, [[0.0, r * 1.2, 0.6], [0.3, r * 1.2], [0.4, r * 0.96], [u.y * 0.5, r * 0.88], [u.y - 0.5, r * 0.86]], 8, PI / 8.0)
	# Patahannya miring.
	var a: PackedVector3Array = PackedVector3Array()
	var b: PackedVector3Array = PackedVector3Array()
	for i: int in 8:
		var s: float = TAU * (float(i) + 0.5) / 8.0 + PI / 8.0
		a.append(k.t * Vector3(cos(s) * r * 0.86, u.y - 0.5, sin(s) * r * 0.86))
		b.append(k.t * Vector3(cos(s) * r * 0.84, u.y - 0.36 + 0.4 * sin(s + f) + 0.16 * Tukang.acak(f + float(i)), sin(s) * r * 0.84))
	k.x.sambung([a, b])
	k.cat(P, Tukang.SALJU)
	k.blok(Vector3(0, u.y - 0.28, 0), Vector3(r * 1.3, 0.2, r * 1.3), Basis.from_euler(Vector3(0.24, f, 0.2)), 0.6)
	k.bubut(Vector3.ZERO, [[0.28, r * 1.18], [0.36, r * 1.0]], 8, PI / 8.0)
	k.cat(Tukang.PAHAT, Color(1.05, 1.0, 0.94, 0), 0.9)
	for i: int in 3:
		var g: float = f + float(i) * 2.9
		k.blok(Vector3(cos(g) * r * 2.0, 0.14, sin(g) * r * 2.0), Vector3(0.4, 0.3, 0.34), Basis.from_euler(Vector3(0.2, g, 0.3)), 0.8)


## Makam batu keluarga pendiri sekolah: rumah kecil berpintu besi yang tidak dibuka lagi.
static func makam_batu(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(Tukang.PAHAT, Color(1.08, 1.06, 1.0, 0), 0.6)
	k.blok(Vector3(0, 0.15, 0.3), Vector3(u.x + 0.8, 0.3, u.z + 1.2))
	k.blok(Vector3(0, u.y * 0.36, -0.2), Vector3(u.x * 0.9, u.y * 0.72, u.z * 0.86))
	k.cat(Tukang.PAHAT, Color(1.22, 1.18, 1.1, 0), 0.8)
	k.blok(Vector3(0, u.y * 0.74, 0.1), Vector3(u.x * 1.02, 0.34, u.z * 1.04))
	var z: float = u.z * 0.46
	for s: float in [-1.0, 1.0]:
		k.bubut(Vector3(s * 1.55, 0.3, z), [[0.0, 0.34, 0.7], [0.2, 0.34], [0.28, 0.23], [u.y * 0.74 - 0.7, 0.2], [u.y * 0.74 - 0.56, 0.32], [u.y * 0.74 - 0.4, 0.34]], 8)
	k.pelat([Vector3(-u.x * 0.52, u.y * 0.77, 0), Vector3(u.x * 0.52, u.y * 0.77, 0), Vector3(0, u.y * 1.06, 0)], Vector3(0, 0, u.z * 1.02))
	k.cat(P, Tukang.SALJU)
	for s: float in [-1.0, 1.0]:
		k.pelat([Vector3(s * u.x * 0.55, u.y * 0.78, -u.z * 0.52), Vector3(0, u.y * 1.09, -u.z * 0.52), Vector3(0, u.y * 1.09, u.z * 0.54), Vector3(s * u.x * 0.55, u.y * 0.78, u.z * 0.54)], Vector3(0, 0.16, 0))
	k.blok(Vector3(1.2, 0.34, z + 0.34), Vector3(1.4, 0.1, 0.5), Basis.IDENTITY, 0.8)
	# Pintu besi dengan cahaya yang merembes di celahnya.
	var muka: float = u.z * 0.43 - 0.2
	k.cat(P, Color(0.86, 0.4, 0.12, 0.5))
	k.blok(Vector3(0, 1.45, muka), Vector3(1.24, 2.3, 0.03))
	k.cat(P, Color(0.05, 0.05, 0.06, 0))
	for i: int in 6:
		k.blok(Vector3((float(i) - 2.5) * 0.215, 1.45, muka + 0.05), Vector3(0.15, 2.34, 0.05))
	for y: float in [0.6, 1.5, 2.4]:
		k.blok(Vector3(0, y, muka + 0.09), Vector3(1.36, 0.12, 0.05))
	k.cat(Tukang.PAHAT, Color(1.22, 1.18, 1.1, 0), 0.8)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * 0.8, 1.5, muka + 0.08), Vector3(0.24, 2.5, 0.22))
	k.blok(Vector3(0, 2.82, muka + 0.08), Vector3(1.9, 0.26, 0.26))
	Perabot.tengkorak(k, Vector3(0, u.y * 0.8, u.z * 0.54), 0.0, 2.6)
	k.gambar(Vector3(0, u.y * 0.74, u.z * 0.63), Vector3(1.0, 0, 0), Vector3(0, 0.12, 0), Tukang.PLAKAT, Rect2(0, 0, 0.5, 0.25), Color(1.0, 0.95, 0.84, 0.1))
	for s: float in [-1.0, 1.0]:
		k.gerombol(Vector3(s * 0.95, 0.3, u.z * 0.56), 5, 0.0)
	k.terangi(Vector3(0, 1.3, u.z * 0.5 + 1.4), Tukang.EMAS, 2.4, 9.5, 1.0, 0.8)


## Menara lonceng kapel. Dari mana-mana kelihatan, dan lampunya masih menyala.
static func menara(k: Tukang, u: Vector3, _f: float) -> void:
	var l: float = u.x
	k.cat(Tukang.BATA, Color(1.06, 1.0, 0.95, 0), 0.4)
	k.blok(Vector3(0, 4.6, 0), Vector3(l, 9.2, l), Basis.IDENTITY, 0.96)
	k.cat(Tukang.PAHAT, Color(1.14, 1.1, 1.04, 0), 0.6)
	k.blok(Vector3(0, 0.4, 0), Vector3(l + 0.5, 0.8, l + 0.5), Basis.IDENTITY, 0.96)
	for y: float in [4.7, 9.2]:
		k.blok(Vector3(0, y, 0), Vector3(l + 0.3, 0.3, l + 0.3))
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		k.cat(Tukang.PAHAT, Color(1.05, 1.02, 0.97, 0), 0.6)
		k.blok(Vector3(s.x * l * 0.5, 3.4, s.y * l * 0.5), Vector3(0.8, 6.8, 0.8), Basis.IDENTITY, 0.7)
		k.blok(Vector3(s.x * l * 0.4, 11.2, s.y * l * 0.4), Vector3(0.7, 4.0, 0.7))
		k.cat(P, Tukang.SALJU)
		k.blok(Vector3(s.x * l * 0.5, 6.88, s.y * l * 0.5), Vector3(0.6, 0.2, 0.6), Basis.IDENTITY, 0.6)
	k.cat(Tukang.PAHAT, Color(1.14, 1.1, 1.04, 0), 0.6)
	k.blok(Vector3(0, 13.3, 0), Vector3(l + 0.1, 0.5, l + 0.1))
	# Lengkung di atas bukaan tempat lonceng, di keempat sisi.
	for i: int in 4:
		var b: Basis = Basis(Vector3.UP, TAU * float(i) / 4.0)
		for s: float in [-1.0, 1.0]:
			k.pelat([b * Vector3(s * 1.36, 11.6, l * 0.4), b * Vector3(s * 1.36, 13.1, l * 0.4), b * Vector3(0, 13.1, l * 0.4), b * Vector3(s * 0.5, 12.7, l * 0.4)], b * Vector3(0, 0, 0.5))
		k.cat(P, Color(0.05, 0.05, 0.07, 0))
		k.blok(b * Vector3(0, 6.9, l * 0.484), b * Vector3(0.5, 1.7, 0.06) if i % 2 == 0 else Vector3(0.06, 1.7, 0.5))
		k.cat(Tukang.PAHAT, Color(1.14, 1.1, 1.04, 0), 0.6)
	k.cat(P, Color(0.6, 0.44, 0.22, 0.05))
	k.bubut(Vector3(0, 10.5, 0), [[0.0, 0.95, 0.7], [0.12, 0.84], [0.6, 0.6], [1.1, 0.5], [1.3, 0.2]], 9)
	k.cat(KAYU, Tukang.KAYU_TUA)
	k.blok(Vector3(0, 12.0, 0), Vector3(l * 0.8, 0.24, 0.24))
	# Atap runcing yang sebagian sirapnya lepas.
	k.cat(Tukang.PETI, Color(0.56, 0.57, 0.66, 0), 0.7)
	k.bubut(Vector3(0, 13.5, 0), [[0.0, l * 0.78], [0.6, l * 0.6], [5.4, 0.08]], 4)
	k.cat(P, Tukang.SALJU)
	k.bubut(Vector3(0, 13.62, 0), [[0.0, l * 0.75], [0.52, l * 0.585], [2.2, l * 0.4]], 4)
	k.cat(P, Tukang.BESI)
	k.batang(Vector3(0, 18.8, 0), Vector3(0, 20.2, 0), 0.06, 4)
	k.blok(Vector3(0, 19.6, 0), Vector3(0.8, 0.1, 0.1))
	k.nyala(Vector3(1.1, 9.5, 1.1), 0.7)
	k.nyala(Vector3(-1.1, 9.5, 1.1), 0.7)
	k.halo.append([k.t * Vector3(0, 10.4, 1.6), 5.0])
	k.halo.append([k.t * Vector3(1.6, 10.4, 0), 4.0])
	# Pintunya dipaku papan, lenteranya tetap diisi minyak.
	k.cat(Tukang.PAPAN, Color(0.6, 0.48, 0.42, 0), 0.9)
	k.blok(Vector3(0, 1.5, l * 0.5), Vector3(1.3, 2.4, 0.1))
	k.cat(KAYU, Tukang.KAYU)
	for i: int in 4:
		k.blok(Vector3(0.05, 0.9 + 0.5 * float(i), l * 0.53), Vector3(1.8, 0.2, 0.07), Basis(Vector3.BACK, 0.12 - 0.08 * float(i)))
	k.cat(P, Tukang.BESI)
	k.batang(Vector3(-1.1, 2.9, l * 0.47), Vector3(-1.1, 2.9, l * 0.5 + 0.62), 0.024, 4)
	k.lentera(Vector3(-1.1, 2.24, l * 0.5 + 0.56), 0.14, 0.0)
	# Tali loncengnya turun di luar tembok. Pegangannya dibalut wol merah putih.
	var ujung: Vector3 = Vector3(0.62, 1.2, l * 0.5 + 0.44)
	k.tali(Vector3(0.9, 9.4, l * 0.5), ujung, 0.0, 0.036)
	for i: int in 6:
		k.cat(P, Color(0.7, 0.1, 0.1, 0.04) if i % 2 == 0 else Color(0.9, 0.84, 0.72, 0.02))
		k.batang(ujung + Vector3(0.012 * float(i), 0.05 + 0.17 * float(i), 0), ujung + Vector3(0.012 * float(i + 1), 0.05 + 0.17 * float(i + 1), 0), 0.066, 7)
	k.cat(P, Tukang.TALI)
	k.bubut(ujung - Vector3(0, 0.08, 0), [[0.0, 0.02], [0.05, 0.075], [0.13, 0.03]], 6)
	k.cat(Tukang.PAHAT, Color(1.14, 1.1, 1.04, 0), 0.6)
	k.blok(Vector3(0, 2.9, l * 0.52), Vector3(1.9, 0.34, 0.24))
