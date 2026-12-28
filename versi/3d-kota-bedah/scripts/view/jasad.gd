extends RefCounted
## Alat pembentuk badan orang untuk monster rumah sakit: anggota badan yang menyambung dari
## bahu sampai jari, kepala yang dipahat dengan rongga mata sungguhan, kain, luka, dan
## jahitan. Semua potongan berpusat di sendinya, memanjang ke -Y, dan menghadap -Z.
## Alfa warna adalah nyala sendiri, jadi yang tidak menyala selalu nol.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Kain := preload("res://versi/3d-kota-bedah/scripts/view/tokoh/spesimen.gd")

const DARAH: Color = Color(0.42, 0.04, 0.05, 0)
const DARAH_TUA: Color = Color(0.2, 0.02, 0.03, 0)
const BESI: Color = Color(0.34, 0.35, 0.4, 0)
const BAJA: Color = Color(0.72, 0.75, 0.82, 0)
const KUNINGAN: Color = Color(0.6, 0.42, 0.2, 0)
const BENANG: Color = Color(0.09, 0.05, 0.06, 0)
const GIGI: Color = Color(1.0, 0.92, 0.7, 0)
const TALI: Color = Color(0.52, 0.4, 0.25, 0)


# --- Irisan ------------------------------------------------------------------------------

static func iris(y: float, rx: float, depan: float, belakang: float, cx: float = 0.0, cz: float = 0.0, sisi: int = 8) -> PackedVector3Array:
	var r: PackedVector3Array = PackedVector3Array()
	for k: int in sisi:
		var s: float = TAU * float(k) / float(sisi)
		r.append(Vector3(cx + sin(s) * rx, y, cz - cos(s) * (depan if cos(s) > 0.0 else belakang)))
	return r


## Badan dari deretan irisan: [y, setengah lebar, depan, belakang, terang, cx, cz].
static func badan(a: Adonan, baris: Array, sisi: int = 8, tutup: bool = true) -> void:
	var c: Array[PackedVector3Array] = []
	var g: Array[float] = []
	for b: Array in baris:
		c.append(iris(float(b[0]), float(b[1]), float(b[2]), float(b[3]), float(b[5]) if b.size() > 5 else 0.0, float(b[6]) if b.size() > 6 else 0.0, sisi))
		g.append(float(b[4]))
	a.sambung(c, g, tutup)


## Titik di permukaan badan yang sama pada tinggi y dan sudut (derajat, 0 depan, kanan
## positif), digeser keluar sejauh lebih.
static func di(baris: Array, y: float, sudut: float, lebih: float = 0.0) -> Vector3:
	var i: int = 0
	var naik: bool = float(baris[0][0]) < float(baris[1][0])
	while i < baris.size() - 2 and (y > float(baris[i + 1][0])) == naik:
		i += 1
	var u: float = clampf((y - float(baris[i][0])) / (float(baris[i + 1][0]) - float(baris[i][0])), 0.0, 1.0)
	var n: Array[float] = []
	for k: int in [1, 2, 3, 5, 6]:
		n.append(lerpf(float(baris[i][k]) if baris[i].size() > k else 0.0, float(baris[i + 1][k]) if baris[i + 1].size() > k else 0.0, u))
	var s: float = deg_to_rad(sudut)
	return Vector3(n[3] + sin(s) * (n[0] + lebih), y, n[4] - cos(s) * ((n[1] if cos(s) > 0.0 else n[2]) + lebih))


## Gambar dililitkan setangkup: depan di u awal, punggung di u akhir. ulang dan tegak:
## banyaknya ulangan ke samping dan ke bawah, bolak-balik supaya tidak ada sambungan.
static func lilit(sel: int, atas: float, bawah: float, kotak: Rect2 = Rect2(0, 0, 1, 1), poros: Vector3 = Vector3.ZERO, ulang: float = 1.0, tegak: float = 1.0) -> Callable:
	return func(p: Vector3, n: Vector3) -> Vector3:
		var s: float = absf(Kain._sudut(p, n, poros)) / PI * ulang
		return Vector3(kotak.position.x + kotak.size.x * (0.01 + pingpong(s, 1.0) * 0.98), kotak.position.y + kotak.size.y * (0.01 + pingpong(clampf((atas - p.y) / (atas - bawah), 0.0, 1.0) * tegak, 1.0) * 0.98), float(sel))


## Lembar kain di atas badan: baris titik, sisi dalamnya gelap dan tepinya terlihat.
static func kain(a: Adonan, baris: Array[PackedVector3Array], terang: Array[float], lingkar: bool = false, tebal: float = 0.012, poros: Vector3 = Vector3.ZERO, dalam: bool = true) -> void:
	Kain._lembar(a, baris, poros, tebal, lingkar, terang, dalam)


## Rok atau jubah berlipat yang menggantung dari pinggang. gerigi: ujungnya sobek.
static func rok(a: Adonan, isi: Array, mulai: float, akhir: float, kolom: int, lipat: float, gerigi: float = 0.0) -> void:
	var baris: Array[PackedVector3Array] = []
	var terang: Array[float] = []
	var penuh: bool = akhir - mulai >= 359.0
	for j: int in isi.size():
		var r: PackedVector3Array = PackedVector3Array()
		var u: float = float(j) / float(isi.size() - 1)
		for k: int in kolom:
			var s: float = deg_to_rad(lerpf(mulai, akhir, float(k) / float(kolom if penuh else kolom - 1)))
			var l: float = 1.0 + (lipat if k % 2 else -lipat) * u
			var turun: float = gerigi * float((k * 7) % 5) / 4.0 if j == isi.size() - 1 else 0.0
			r.append(Vector3(sin(s) * float(isi[j][1]) * l, float(isi[j][0]) + turun, -cos(s) * float(isi[j][2]) * l))
		baris.append(r)
		terang.append(float(isi[j][3]))
	kain(a, baris, terang, penuh)


# --- Luka dan jahitan ------------------------------------------------------------------------

## Luka menganga: bibir yang menonjol dan isi yang gelap. n: arah keluar, atas: arah panjang.
static func luka(a: Adonan, p: Vector3, n: Vector3, atas: Vector3, panjang: float, lebar: float, tetes: float = 0.0) -> void:
	n = n.normalized()
	atas = (atas - n * atas.dot(n)).normalized()
	var x: Vector3 = atas.cross(n)
	var luar: PackedVector3Array = PackedVector3Array()
	var bibir: PackedVector3Array = PackedVector3Array()
	var isi: PackedVector3Array = PackedVector3Array()
	for k: int in 8:
		var s: float = TAU * float(k) / 8.0
		var d: Vector3 = x * sin(s) * lebar * 0.5 + atas * cos(s) * panjang * 0.5
		luar.append(p + d * 1.5 - n * 0.006)
		bibir.append(p + d * 1.12 + n * 0.01)
		isi.append(p + d * 0.72 + n * 0.0045)
	a.pakai(5, Color(0.95, 0.5, 0.48, 0), 9.0)
	for k: int in 8:
		var l: int = (k + 1) % 8
		a.segiempat(luar[k], luar[l], bibir[l], bibir[k], (luar[k] - p) + n * 0.01)
		a.segiempat(bibir[k], bibir[l], isi[l], isi[k], n - (luar[k] - p) * 2.0, a._redup(0.8), a._redup(0.8), a._redup(0.25), a._redup(0.25))
	a.pakai(35, Color(0.4, 0.2, 0.24, 0), 14.0)
	a._tutup(isi, n, a.warna)
	if tetes > 0.0:
		a.pakai(Adonan.Sel.POLOS, DARAH)
		var bawah: Vector3 = p - atas * panjang * 0.5
		for i: int in 3:
			var g: Vector3 = bawah + x * lebar * (float(i) - 1.0) * 0.32 + n * 0.004
			var h: float = tetes * [0.6, 1.0, 0.45][i]
			a.segitiga(g - x * 0.008, g + x * 0.008, g - Vector3(0, h, 0) + n * 0.004, n)


## Jahitan mengikuti beberapa titik, dengan benang melintang yang menonjol.
static func jahit(a: Adonan, titik: Array[Vector3], n: Vector3, tiap: float = 0.03, lebar: float = 0.018) -> void:
	a.pakai(Adonan.Sel.POLOS, BENANG)
	for i: int in titik.size() - 1:
		var p: Vector3 = titik[i]
		var q: Vector3 = titik[i + 1]
		var d: Vector3 = (q - p).normalized()
		var x: Vector3 = d.cross(n).normalized()
		a.batang(p, q, [[0.0, 0.0035], [1.0, 0.0035]], 3)
		for k: int in maxi(1, roundi(p.distance_to(q) / tiap)):
			var m: Vector3 = p + d * tiap * (float(k) + 0.5)
			a.batang(m - x * lebar + d * 0.004, m + x * lebar - d * 0.004, [[0.0, 0.0035], [0.5, 0.005], [1.0, 0.0035]], 3)


static func gelang(a: Adonan, y: float, rx: float, rz: float, lebar: float, w: Color, miring: float = 0.0, sel: int = 0, cz: float = 0.0) -> void:
	a.pakai(sel, w, 6.0)
	Kain._gelang(a, y, 0.0, cz, rx, rz, lebar, miring, 8, 1.0)


# --- Anggota badan -----------------------------------------------------------------------------

## Lengan atas dengan otot bahu yang masuk ke dalam dada. r: tebal, p: panjang.
static func lengan(a: Adonan, s: float, r: float, p: float) -> void:
	badan(a, [[0.05, 0.02 * r, 0.022 * r, 0.024 * r, 0.75, -0.014 * s], [0.026, 0.05 * r, 0.05 * r, 0.052 * r, 1.0, -0.006 * s], [-0.035, 0.059 * r, 0.06 * r, 0.058 * r, 1.05], [-0.3 * p, 0.05 * r, 0.058 * r, 0.05 * r, 0.95], [-0.52 * p, 0.047 * r, 0.056 * r, 0.047 * r, 1.0],
		[-0.8 * p, 0.039 * r, 0.04 * r, 0.043 * r, 0.92], [-p, 0.037 * r, 0.036 * r, 0.043 * r, 0.8], [-p - 0.03, 0.026 * r, 0.024 * r, 0.03 * r, 0.6]])


static func hasta(a: Adonan, s: float, r: float, p: float) -> void:
	badan(a, [[0.034, 0.028 * r, 0.025 * r, 0.036 * r, 0.7], [0.004, 0.041 * r, 0.038 * r, 0.05 * r, 0.95], [-0.16 * p, 0.049 * r, 0.047 * r, 0.05 * r, 1.05, 0.004 * s], [-0.4 * p, 0.044 * r, 0.044 * r, 0.042 * r, 1.0, 0.003 * s], [-0.72 * p, 0.032 * r, 0.032 * r, 0.032 * r, 0.94],
		[-0.94 * p, 0.026 * r, 0.03 * r, 0.029 * r, 0.92], [-p - 0.02, 0.022 * r, 0.029 * r, 0.029 * r, 0.8]])


static func paha(a: Adonan, s: float, r: float, p: float) -> void:
	badan(a, [[0.05, 0.05 * r, 0.06 * r, 0.07 * r, 0.7], [0.0, 0.078 * r, 0.086 * r, 0.098 * r, 0.85], [-0.24 * p, 0.084 * r, 0.094 * r, 0.092 * r, 1.0, 0.004 * s], [-0.56 * p, 0.071 * r, 0.085 * r, 0.077 * r, 1.0, 0.002 * s], [-0.86 * p, 0.055 * r, 0.064 * r, 0.06 * r, 0.95],
		[-p, 0.053 * r, 0.062 * r, 0.054 * r, 0.9], [-p - 0.035, 0.042 * r, 0.046 * r, 0.044 * r, 0.6]])


static func betis(a: Adonan, s: float, r: float, p: float) -> void:
	badan(a, [[0.04, 0.038 * r, 0.044 * r, 0.036 * r, 0.7], [0.0, 0.052 * r, 0.06 * r, 0.05 * r, 1.0], [-0.1 * p, 0.047 * r, 0.05 * r, 0.058 * r, 0.9], [-0.26 * p, 0.052 * r, 0.043 * r, 0.074 * r, 1.05, 0.003 * s], [-0.5 * p, 0.044 * r, 0.038 * r, 0.06 * r, 1.0, 0.002 * s],
		[-0.78 * p, 0.03 * r, 0.032 * r, 0.036 * r, 0.95], [-0.96 * p, 0.032 * r, 0.034 * r, 0.036 * r, 0.9], [-p - 0.03, 0.03 * r, 0.034 * r, 0.04 * r, 0.7]])


## Jari dari beberapa ruas, buku jarinya menonjol. cakar: panjang kuku runcingnya.
static func jari(a: Adonan, titik: Array[Vector3], r: float, cakar: float = 0.0, w_cakar: Color = Color(0.14, 0.11, 0.1, 0)) -> void:
	for i: int in titik.size() - 1:
		var k: float = 1.0 - 0.1 * float(i)
		a.batang(titik[i], titik[i + 1], [[0.0, r * k * 1.12], [0.35, r * k * 0.88], [0.8, r * k * 0.92], [1.0, r * k * 1.02]], 5, [1.1, 0.9, 0.95, 1.0])
	if cakar > 0.0:
		var n: int = titik.size()
		var d: Vector3 = (titik[n - 1] - titik[n - 2]).normalized()
		var lama: Array = [a.sel, a.warna, a.skala, a.uv_khusus]
		a.uv_khusus = Callable()
		a.pakai(Adonan.Sel.POLOS, w_cakar)
		var melengkung: Vector3 = Vector3(d.x, d.y - 0.35, d.z).normalized() if n > 2 else d
		a.sambung([Adonan.cincin(titik[n - 1] - d * r * 0.4, d, r * 0.8, r * 0.7, 4), Adonan.cincin(titik[n - 1] + d * cakar * 0.5, d, r * 0.56, r * 0.5, 4), Adonan.cincin(titik[n - 1] + d * cakar * 0.5 + melengkung * cakar * 0.5, melengkung, 0.0012, 0.0012, 4)], [0.9, 1.2, 1.6])
		a.pakai(lama[0], lama[1], lama[2])
		a.uv_khusus = lama[3]


## Telapak dengan lima jari. Bagian dalamnya menghadap badan, jempolnya ke depan.
## tekuk: 0 lurus sampai 1 mengepal. buka: jarak antarjari.
static func tangan(a: Adonan, s: float, uk: float, tekuk: float, buka: float = 1.0, cakar: float = 0.0, panjang: float = 1.0) -> void:
	var d: float = -s
	badan(a, [[0.022, 0.021 * uk, 0.027 * uk, 0.027 * uk, 0.8], [-0.014 * uk, 0.02 * uk, 0.03 * uk, 0.03 * uk, 0.95], [-0.052 * uk, 0.018 * uk, 0.042 * uk, 0.04 * uk, 1.05], [-0.086 * uk, 0.015 * uk, 0.043 * uk, 0.043 * uk, 1.0], [-0.1 * uk, 0.01 * uk, 0.036 * uk, 0.037 * uk, 0.85]], 6)
	for i: int in 4:
		var z: float = [-0.033, -0.011, 0.011, 0.032][i] * uk
		var l: float = [0.086, 0.094, 0.087, 0.07][i] * uk * panjang
		var sudut: float = deg_to_rad(lerpf(4.0, 62.0, tekuk) + float(i) * 3.0)
		var t: Array[Vector3] = [Vector3(0.0, [-0.09, -0.094, -0.092, -0.085][i] * uk, z)]
		for k: int in 3:
			t.append(t[k] + Vector3(d * sin(sudut), -cos(sudut), z / uk * 7.0 * (buka - 0.55) * (1.0 - tekuk)).normalized() * l * [0.46, 0.31, 0.25][k])
			sudut += deg_to_rad(lerpf(8.0, 72.0, tekuk))
		jari(a, t, 0.0108 * uk * (0.9 if i == 3 else 1.0), cakar)
	var j: Array[Vector3] = [Vector3(d * 0.004, -0.022, -0.022) * uk, Vector3(d * 0.016, -0.054, -0.05 - 0.012 * buka) * uk, Vector3(d * 0.026, -0.086, -0.062 - 0.02 * buka * (1.0 - tekuk)) * uk, Vector3(d * lerpf(0.03, 0.045, tekuk), -0.112, lerpf(-0.074 - 0.02 * buka, -0.05, tekuk)) * uk]
	jari(a, j, 0.0135 * uk, cakar)


## Kepalan di sekeliling gagang yang lewat di (0, -genggam, 0) searah Z.
static func kepal(a: Adonan, s: float, uk: float) -> void:
	badan(a, [[0.022, 0.021 * uk, 0.027 * uk, 0.027 * uk, 0.8], [-0.016 * uk, 0.02 * uk, 0.03 * uk, 0.03 * uk, 0.95, 0.004 * s], [-0.052 * uk, 0.017 * uk, 0.042 * uk, 0.041 * uk, 1.05, 0.013 * s], [-0.088 * uk, 0.016 * uk, 0.044 * uk, 0.044 * uk, 1.0, 0.021 * s], [-0.104 * uk, 0.011 * uk, 0.038 * uk, 0.039 * uk, 0.85, 0.02 * s]], 6)
	for i: int in 4:
		var z: float = [-0.034, -0.0115, 0.0112, 0.033][i] * uk
		var p: float = [0.0, 0.004, 0.002, -0.004][i] * uk
		jari(a, [Vector3(0.029 * s * uk, -0.078 * uk, z), Vector3(0.026 * s * uk, -0.118 * uk - p, z), Vector3(-0.022 * s * uk, -0.121 * uk - p, z), Vector3(-0.033 * s * uk, -0.084 * uk, z)] as Array[Vector3], 0.0112 * uk)
	jari(a, [Vector3(-0.004 * s, -0.02, -0.026) * uk, Vector3(-0.026 * s, -0.052, -0.052) * uk, Vector3(-0.036 * s, -0.086, -0.05) * uk, Vector3(-0.02 * s, -0.108, -0.05) * uk] as Array[Vector3], 0.0145 * uk)


## Telapak kaki telanjang dengan lima jari. Lantainya di -0.075.
static func telapak(a: Adonan, s: float, uk: float, cakar: float = 0.0) -> void:
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.066, 0.022, -0.012, -0.066], [0.044, 0.034, 0.014, -0.074], [0.0, 0.036, 0.028, -0.075], [-0.05, 0.04, 0.0, -0.073], [-0.105, 0.047, -0.032, -0.074], [-0.14, 0.046, -0.047, -0.074]]:
		var q: PackedVector3Array = PackedVector3Array()
		for v: Vector2 in [Vector2(-0.55, 1.0), Vector2(0.55, 1.0), Vector2(1.0, 0.45), Vector2(0.92, 0.0), Vector2(-0.92, 0.0), Vector2(-1.0, 0.45)]:
			q.append(Vector3(v.x * float(r[1]) * uk, lerpf(float(r[3]), float(r[2]), v.y), float(r[0]) * uk))
		c.append(q)
	a.sambung(c, [0.8, 0.95, 1.0, 1.0, 1.0, 0.85])
	for i: int in 5:
		var x: float = (0.034 - 0.0175 * float(i)) * -s * uk
		var l: float = [0.05, 0.044, 0.04, 0.035, 0.028][i] * uk
		var r: float = [0.0145, 0.0105, 0.01, 0.0095, 0.0092][i] * uk
		jari(a, [Vector3(x, -0.056, -0.128 * uk + 0.008 * float(i) * uk), Vector3(x * 1.06, -0.052, -0.128 * uk + 0.008 * float(i) * uk - l * 0.55), Vector3(x * 1.08, -0.063, -0.128 * uk + 0.008 * float(i) * uk - l)] as Array[Vector3], r, cakar)


## Sepatu bot berhidung persegi dengan sol tebal.
static func bot(a: Adonan, uk: float, w: Color, sel: int = 18) -> void:
	a.pakai(sel, w, 5.0)
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.074, 0.03, 0.04, -0.06], [0.05, 0.044, 0.05, -0.064], [-0.01, 0.045, 0.03, -0.064], [-0.075, 0.047, -0.008, -0.064], [-0.14, 0.05, -0.024, -0.064], [-0.195, 0.042, -0.034, -0.064]]:
		var q: PackedVector3Array = PackedVector3Array()
		for v: Vector2 in [Vector2(-0.55, 1.0), Vector2(0.55, 1.0), Vector2(1.0, 0.5), Vector2(1.0, 0.0), Vector2(-1.0, 0.0), Vector2(-1.0, 0.5)]:
			q.append(Vector3(v.x * float(r[1]) * uk, lerpf(float(r[3]), float(r[2]), v.y), float(r[0]) * uk))
		c.append(q)
	a.sambung(c, [0.8, 1.0, 1.0, 1.0, 1.1, 0.9])
	a.pakai(Adonan.Sel.POLOS, Color(w.r * 0.22, w.g * 0.18, w.b * 0.18, 0))
	a.balok(Vector3(0, -0.067, -0.09 * uk), Vector3(0.096, 0.018, 0.2) * uk)
	a.balok(Vector3(0, -0.063, 0.042 * uk), Vector3(0.082 * uk, 0.026, 0.07 * uk))


## Irisan dada orang dewasa dari pinggang ke pangkal leher.
static func irisan_dada(lebar: float, tebal: float, tinggi: float = 1.0, leher: float = 1.0) -> Array:
	var r: Array = []
	for b: Array in [[-0.08, 0.126, 0.086, 0.086, 0.6], [0.01, 0.114, 0.076, 0.082, 0.82], [0.09, 0.126, 0.088, 0.094, 0.95], [0.17, 0.148, 0.108, 0.108, 1.0], [0.26, 0.168, 0.122, 0.122, 1.05], [0.335, 0.176, 0.114, 0.126, 1.0], [0.4, 0.158, 0.088, 0.116, 1.0], [0.448, 0.098, 0.064, 0.092, 0.95]]:
		r.append([float(b[0]) * tinggi, float(b[1]) * lebar, float(b[2]) * tebal, float(b[3]) * tebal, b[4], 0.0, 0.0])
	r.append([0.485 * tinggi, 0.056 * leher, 0.052 * leher, 0.062 * leher, 0.8, 0.0, -0.012])
	r.append([0.56 * tinggi, 0.05 * leher, 0.05 * leher, 0.056 * leher, 0.65, 0.0, -0.04])
	return r


## Rusuk yang menonjol dari balik kulit: garis tipis mengikuti permukaan. sela: terangnya cekungan
## di bawah tiap rusuk, 0 tanpa cekungan.
static func rusuk(a: Adonan, baris: Array, y0: float, y1: float, n: int, r: float = 0.008, sela: float = 0.0) -> void:
	var terang: Array[float] = [1.12, 1.12]
	if sela > 0.0:
		terang = [1.03, 1.03]
	for s: float in [-1.0, 1.0]:
		for i: int in n:
			var y: float = lerpf(y0, y1, float(i) / float(n - 1))
			var lalu: Vector3 = di(baris, y - 0.022, 22.0 * s, -0.002)
			for k: int in 3:
				var kini: Vector3 = di(baris, y + [0.0, 0.016, 0.02][k], [52.0, 88.0, 128.0][k] * s, -0.001)
				if sela > 0.0:
					var turun: Vector3 = Vector3(0, -r * 1.9, 0)
					a.batang(lalu + turun, kini + turun, [[0.0, r * (0.7 if k == 0 else 1.1)], [1.0, r * (0.5 if k == 2 else 1.1)]], 4, [sela, sela])
				a.batang(lalu, kini, [[0.0, r * (0.6 if k == 0 else 1.0)], [1.0, r * (0.5 if k == 2 else 1.0)]], 4, terang)
				lalu = kini


# --- Kepala ------------------------------------------------------------------------------------------

## Separuh kanan kepala. Tiap baris tujuh titik dari depan ke belakang.
const MUKA: Array = [
	[Vector3(0, 0.162, -0.03), Vector3(0.018, 0.162, -0.026), Vector3(0.036, 0.158, -0.01), Vector3(0.04, 0.156, 0.01), Vector3(0.034, 0.154, 0.03), Vector3(0.018, 0.153, 0.046), Vector3(0, 0.153, 0.05)],
	[Vector3(0, 0.128, -0.08), Vector3(0.026, 0.127, -0.076), Vector3(0.055, 0.122, -0.05), Vector3(0.071, 0.118, -0.01), Vector3(0.067, 0.114, 0.034), Vector3(0.037, 0.112, 0.071), Vector3(0, 0.112, 0.081)],
	[Vector3(0, 0.08, -0.095), Vector3(0.022, 0.089, -0.098), Vector3(0.058, 0.09, -0.077), Vector3(0.078, 0.08, -0.03), Vector3(0.079, 0.072, 0.02), Vector3(0.049, 0.068, 0.079), Vector3(0, 0.068, 0.095)],
	[Vector3(0, 0.058, -0.094), Vector3(0.0155, 0.062, -0.101), Vector3(0.064, 0.072, -0.082), Vector3(0.08, 0.06, -0.034), Vector3(0.081, 0.052, 0.018), Vector3(0.051, 0.046, 0.081), Vector3(0, 0.046, 0.097)],
	[Vector3(0, 0.032, -0.092), Vector3(0.0135, 0.022, -0.088), Vector3(0.061, 0.02, -0.077), Vector3(0.077, 0.022, -0.034), Vector3(0.079, 0.014, 0.016), Vector3(0.049, 0.006, 0.077), Vector3(0, 0.006, 0.091)],
	[Vector3(0, 0.006, -0.092), Vector3(0.02, 0.0, -0.09), Vector3(0.066, 0.003, -0.073), Vector3(0.076, -0.002, -0.03), Vector3(0.071, -0.01, 0.014), Vector3(0.045, -0.024, 0.063), Vector3(0, -0.024, 0.075)],
	[Vector3(0, -0.032, -0.098), Vector3(0.023, -0.031, -0.091), Vector3(0.046, -0.029, -0.057), Vector3(0.062, -0.03, -0.018), Vector3(0.06, -0.036, 0.014), Vector3(0.039, -0.05, 0.048), Vector3(0, -0.052, 0.056)],
]
const TERANG: Array[float] = [0.85, 1.0, 1.08, 0.86, 0.8, 1.06, 0.82]
## Rahang bawah, titik nolnya di engselnya.
const DAGU: Array = [
	[Vector3(0, -0.036, -0.093), Vector3(0.022, -0.036, -0.086), Vector3(0.046, -0.031, -0.053), Vector3(0.06, -0.02, -0.01)],
	[Vector3(0, -0.07, -0.099), Vector3(0.021, -0.07, -0.092), Vector3(0.045, -0.062, -0.051), Vector3(0.058, -0.048, -0.008)],
	[Vector3(0, -0.096, -0.086), Vector3(0.017, -0.095, -0.078), Vector3(0.035, -0.08, -0.041), Vector3(0.045, -0.06, -0.005)],
]


static func _keliling(r: Array, k: int) -> Vector3:
	var v: Vector3 = r[k if k <= 6 else 12 - k]
	return v if k <= 6 else Vector3(-v.x, v.y, v.z)


## Kepala berahang lepas. isi: sel, warna, skala, mata (warna, alfanya nyala), mata_r,
## soket (warna rongga), gigi (banyaknya, 0 tanpa), panjang_gigi, gusi, hidung (panjang, 0
## berlubang), dalam (dalamnya rongga mata), serong (sejauh mana kedua matanya melihat ke luar, 0
## sejajar), ubah (fungsi pengubah titik).
static func kepala(isi: Dictionary) -> Adonan:
	var a: Adonan = Adonan.new()
	var f: Callable = isi.get("ubah", func(p: Vector3) -> Vector3: return p)
	var w: Color = isi["warna"]
	var sel: int = isi["sel"]
	var skala: float = isi.get("skala", 5.0)
	a.pakai(sel, w, skala)
	var t: Array[PackedVector3Array] = []
	for r: Array in MUKA:
		var c: PackedVector3Array = PackedVector3Array()
		for k: int in 12:
			c.append(f.call(_keliling(r, k)))
		t.append(c)
	for j: int in t.size() - 1:
		for k: int in 12:
			var l: int = (k + 1) % 12
			var q: Array[Vector3] = [t[j][k], t[j][l], t[j + 1][l], t[j + 1][k]]
			if j == 3 and (k == 1 or k == 10):
				_soket(a, q, isi, 1.0 if k == 1 else -1.0)
				a.pakai(sel, w, skala)
				continue
			var m: Vector3 = (q[0] + q[1] + q[2] + q[3]) * 0.25
			# Pipi di bawah tulangnya cekung dan lebih gelap.
			var pipi: float = 0.72 if j == 5 and k in [1, 2, 9, 10] else 1.0
			a.segiempat(q[0], q[1], q[2], q[3], Vector3(m.x, m.y * 0.4 - 0.01, m.z), a._redup(TERANG[j]), a._redup(TERANG[j]), a._redup(TERANG[j + 1] * pipi), a._redup(TERANG[j + 1] * pipi))
	a._tutup(t[0], Vector3.UP, a._redup(0.85))
	# Hidung: batang yang menonjol, atau lubang segitiga.
	var hidung: float = isi.get("hidung", 1.0)
	var pangkal: Vector3 = f.call(Vector3(0, 0.05, -0.095))
	var bawah: Vector3 = f.call(Vector3(0, -0.014, -0.096))
	if hidung > 0.0:
		var ujung: Vector3 = f.call(Vector3(0, -0.004, -0.096 - 0.03 * hidung))
		for s: float in [1.0, -1.0]:
			var sayap: Vector3 = f.call(Vector3(0.018 * s, -0.01, -0.09))
			a.segitiga(pangkal, ujung, sayap, Vector3(s, 0, -0.4), a._redup(1.0), a._redup(1.1), a._redup(0.75))
			a.segitiga(ujung, sayap, bawah, Vector3(0, -1, -0.1), a._redup(0.4), a._redup(0.4), a._redup(0.2))
	else:
		a.pakai(Adonan.Sel.POLOS, Color(0.05, 0.02, 0.025, 0))
		for s: float in [1.0, -1.0]:
			a._tutup(PackedVector3Array([f.call(Vector3(0.002 * s, 0.024, -0.0955)), f.call(Vector3(0.014 * s, -0.008, -0.0955)), f.call(Vector3(0.003 * s, -0.012, -0.0985))]), Vector3(0, 0, -1), a.warna)
	# Bibir atas menekuk ke dalam, lalu langit-langit yang gelap.
	var gusi: Color = isi.get("gusi", Color(0.4, 0.13, 0.13, 0))
	a.pakai(Adonan.Sel.POLOS, gusi)
	var dalam: PackedVector3Array = PackedVector3Array()
	for k: int in 12:
		var p: Vector3 = _keliling(MUKA[6], k)
		dalam.append(f.call(Vector3(p.x * 0.8, p.y + 0.001, p.z * 0.82)))
	for k: int in 12:
		var l: int = (k + 1) % 12
		a.segiempat(t[6][k], t[6][l], dalam[l], dalam[k], Vector3.DOWN, a._redup(1.0), a._redup(1.0), a._redup(0.4), a._redup(0.4))
	a.warna = Color(0.07, 0.02, 0.03, 0)
	a._tutup(dalam, Vector3.DOWN, a.warna)
	a.sambung([Adonan.cincin(f.call(Vector3(0, -0.028, 0.0)), Vector3.UP, 0.044, 0.05, 8), Adonan.cincin(f.call(Vector3(0, -0.085, 0.012)), Vector3.UP, 0.036, 0.036, 8)], [1.0, 0.5])
	gigi(a, isi, f, -1.0)
	return a


static func _soket(a: Adonan, q: Array[Vector3], isi: Dictionary, s: float) -> void:
	var c: Vector3 = (q[0] + q[1] + q[2] + q[3]) * 0.25
	var dalam: float = isi.get("dalam", 0.026)
	var ke: Vector3 = Vector3(-float(isi.get("serong", 0.16)) * s, -0.04, 1.0).normalized() * dalam
	var w: Color = isi.get("soket", Color(0.16, 0.05, 0.07, 0))
	a.pakai(Adonan.Sel.POLOS, w)
	var isi_q: Array[Vector3] = []
	for p: Vector3 in q:
		isi_q.append(c + (p - c) * 0.6 + ke)
	for i: int in 4:
		var l: int = (i + 1) % 4
		var k: float = [0.35, 1.0, 1.7, 1.0][i]
		a.segiempat(q[i], q[l], isi_q[l], isi_q[i], c - (q[i] + q[l]) * 0.5 + Vector3(0, 0, -0.01), a._redup(k), a._redup(k), a._redup(0.25), a._redup(0.25))
	a.segiempat(isi_q[0], isi_q[1], isi_q[2], isi_q[3], Vector3(0, 0, -1), a._redup(0.2), a._redup(0.2), a._redup(0.3), a._redup(0.3))
	var mata: Color = isi.get("mata", Color(0, 0, 0, 0))
	var r: float = isi.get("mata_r", 0.0)
	if r <= 0.0:
		return
	var o: Vector3 = c + ke * 0.62
	var depan: Vector3 = -ke.normalized()
	a.pakai(Adonan.Sel.POLOS, mata)
	var lingkar: PackedVector3Array = Adonan.cincin(o, depan, r, r, 7)
	var iris_mata: PackedVector3Array = Adonan.cincin(o + depan * r * 0.62, depan, r * 0.5, r * 0.5, 7)
	for k: int in 7:
		a.segiempat(lingkar[k], lingkar[(k + 1) % 7], iris_mata[(k + 1) % 7], iris_mata[k], lingkar[k] - o + depan * r, a._redup(0.55), a._redup(0.55))
	a._tutup(iris_mata, depan, a.warna)
	var hitam: float = isi.get("manik", 0.24)
	if hitam > 0.0:
		a.warna = Color(0.03, 0.01, 0.01, 0)
		a._tutup(Adonan.cincin(o + depan * (r * 0.62 + 0.001), depan, r * hitam, r * hitam, 5), depan, a.warna)


## Deretan gigi. arah -1 di kepala, 1 di rahang.
static func gigi(a: Adonan, isi: Dictionary, f: Callable, arah: float) -> void:
	var n: int = isi.get("gigi", 8)
	if n <= 0:
		return
	var panjang: float = isi.get("panjang_gigi", 0.02)
	var runcing: float = isi.get("runcing", 0.55)
	a.pakai(Adonan.Sel.TULANG, isi.get("warna_gigi", GIGI), 5.0)
	for i: int in n:
		if isi.has("ompong") and (isi["ompong"] as Array).has(i + (0 if arah < 0.0 else 100)):
			continue
		var s: float = (float(i) - float(n - 1) * 0.5) * (2.3 / float(n - 1))
		var y: float = -0.032 if arah < 0.0 else -0.04
		var g: Vector3 = Vector3(sin(s) * 0.042, y, -0.034 - cos(s) * 0.054)
		var l: float = panjang * (0.8 + 0.3 * float((i * 5 + (1 if arah > 0.0 else 0)) % 3) / 2.0)
		var u: Vector3 = g + Vector3(sin(s) * 0.002, l * arah, -0.002)
		a.batang(f.call(g), f.call(u), [[0.0, 0.0084], [0.55, 0.0078], [1.0, 0.0084 * runcing]], 4, [0.6, 1.0, 1.05])


## Rahang biasa menyisakan celah untuk gigi. Dipakai sebagai "ubah", kedua bibirnya bertemu.
static func katup(p: Vector3) -> Vector3:
	return p + Vector3(0, 0.0145 * clampf((p.y + 0.108) / 0.06, 0.0, 1.0), 0)


static func rahang(isi: Dictionary) -> Adonan:
	var a: Adonan = Adonan.new()
	var f0: Callable = isi.get("ubah", func(p: Vector3) -> Vector3: return p)
	var f: Callable = func(p: Vector3) -> Vector3: return f0.call(p - Vector3(0, 0.012, 0)) + Vector3(0, 0.012, 0)
	a.pakai(isi["sel"], isi["warna"], isi.get("skala", 5.0))
	var t: Array[PackedVector3Array] = []
	for r: Array in DAGU:
		var c: PackedVector3Array = PackedVector3Array()
		for k: int in 7:
			var v: Vector3 = r[absi(k - 3)]
			c.append(f.call(Vector3(v.x * signf(float(k) - 3.0), v.y, v.z)))
		t.append(c)
	var terang: Array[float] = [0.95, 1.05, 0.6]
	for j: int in 2:
		for k: int in 6:
			var m: Vector3 = (t[j][k] + t[j + 1][k + 1]) * 0.5
			a.segiempat(t[j][k], t[j][k + 1], t[j + 1][k + 1], t[j + 1][k], Vector3(m.x, -0.02 - 0.03 * float(j), m.z + 0.02), a._redup(terang[j]), a._redup(terang[j]), a._redup(terang[j + 1]), a._redup(terang[j + 1]))
	a._tutup(t[2], Vector3.DOWN, a._redup(0.45))
	# Dalam mulut: gusi, lantai mulut, lidah.
	a.pakai(Adonan.Sel.POLOS, isi.get("gusi", Color(0.4, 0.13, 0.13, 0)))
	var dalam: PackedVector3Array = PackedVector3Array()
	for p: Vector3 in t[0]:
		dalam.append(Vector3(p.x * 0.8, p.y - 0.012, p.z * 0.84))
	for k: int in 6:
		a.segiempat(t[0][k], t[0][k + 1], dalam[k + 1], dalam[k], Vector3.UP, a.warna, a.warna, a._redup(0.4), a._redup(0.4))
	a._tutup(dalam, Vector3.UP, Color(0.13, 0.03, 0.04, 0))
	var lidah: float = isi.get("lidah", 1.0)
	if lidah > 0.0:
		a.warna = isi.get("warna_lidah", Color(0.5, 0.14, 0.16, 0))
		a.sambung([Adonan.cincin(f.call(Vector3(0, -0.04, -0.01)), Vector3.FORWARD, 0.022, 0.009, 5, Vector3.UP), Adonan.cincin(f.call(Vector3(0.002, -0.034, -0.05)), Vector3.FORWARD, 0.02, 0.008, 5, Vector3.UP), Adonan.cincin(f.call(Vector3(0.004, -0.036, -0.05 - 0.038 * lidah)), Vector3.FORWARD, 0.01, 0.004, 5, Vector3.UP)], [0.5, 0.95, 1.15])
	gigi(a, isi, f, 1.0)
	return a


# --- Pose ---------------------------------------------------------------------------------------------

static func balik(v: Vector3) -> Vector3:
	return Vector3(v.x, v.y, -v.z)


## Menulis pose dengan arah tangan, senjata, dan kepala menurut arah tokohnya (x kanan,
## y atas, z depan), bukan menurut dada yang sedang berputar.
static func pose(isi: Dictionary) -> Array[Vector3]:
	var p: Array[Vector3] = Rangka.tulis(isi)
	var dada: Basis = Rangka._putar(p[Rangka.PINGGUL_R]) * Rangka._putar(p[Rangka.BADAN_R])
	var mundur: Basis = dada.inverse()
	for i: int in [Rangka.TANGAN_KA, Rangka.TANGAN_KI, Rangka.BILAH]:
		p[i] = balik(mundur * balik(p[i]))
	var e: Vector3 = (mundur * Rangka._putar(p[Rangka.KEPALA_R])).get_euler()
	p[Rangka.KEPALA_R] = Vector3(-rad_to_deg(e.x), rad_to_deg(e.y), rad_to_deg(e.z))
	return p


## Satu kaki berjalan. x: tinggi, y: depan, z: jinjit dalam derajat.
static func langkah(fase: float, jauh: float, angkat: float, mata_kaki: float = 0.075) -> Vector3:
	var u: float = fposmod(fase, 1.0)
	if u < 0.6:
		var t: float = u / 0.6
		var tumit: float = maxf(0.0, t - 0.72) / 0.28
		return Vector3(mata_kaki + tumit * 0.05, lerpf(jauh, -jauh, t), tumit * 26.0)
	var b: float = (u - 0.6) / 0.4
	return Vector3(mata_kaki + (1.0 - b) * (1.0 - b) * 0.05 + sin(b * PI) * angkat, lerpf(-jauh, jauh, smoothstep(0.0, 1.0, b)), lerpf(26.0, 0.0, b) + sin(b * PI) * 14.0)


## Tangan dihitung dari titik di dunia, untuk yang merangkak.
static func raih(p: Array[Vector3], u: Dictionary, s: float, dunia: Vector3) -> Vector3:
	var panggul: Transform3D = Transform3D(Rangka._putar(p[Rangka.PINGGUL_R]), Vector3(0, float(u["tinggi_panggul"]), 0) + balik(p[Rangka.PINGGUL]))
	var dada: Transform3D = panggul * Transform3D(Rangka._putar(p[Rangka.BADAN_R]), Vector3(0, float(u["pinggang"]), 0))
	return balik(dada.basis.inverse() * (balik(dunia) - dada * Vector3(float(u["bahu_x"]) * s, float(u["bahu_y"]), 0)))
