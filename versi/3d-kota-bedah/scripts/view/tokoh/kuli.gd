extends RefCounted
## Kuli Lentera: pengangkut yang punggungnya tumbuh mengikuti rak obat di atasnya.
## Teksturnya sel 16 sampai 21, dibuat tools/art/bedah/sel/kuli.mjs.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 0.8, "paha_x": 0.112, "paha_y": -0.02, "paha": 0.355, "betis": 0.345, "mata_kaki": 0.1,
	"pinggang": 0.09, "bahu_x": 0.22, "bahu_y": 0.4, "leher": Vector3(0.0, 0.485, -0.19), "lengan": 0.3, "hasta": 0.285, "genggam": 0.07,
}
const TINGGI: float = 2.2
const NYALA: float = 1.0
const PANJANG_SENJATA: float = 0.32
const PAPAN: Array = [["jalan", 0.0, 180.0], ["jalan", 0.3, 98.0], ["lempar", 1.0, 212.0], ["lempar", 1.15, 118.0], ["dorong", 1.0, 146.0], ["dorong", 1.35, 205.0], ["limbung", 0.3, 160.0], ["datang", 0.58, 228.0]]

enum { MUKA = 16, LILITAN, SAMAK, CELEMEK, BARANG, BADAN }
const PENUH: Rect2 = Rect2(0, 0, 1, 1)
const K_BOTOL: Rect2 = Rect2(0, 0, 0.5, 0.5)
const K_TOPLES: Rect2 = Rect2(0.5, 0, 0.5, 0.5)
const K_NYALA: Rect2 = Rect2(0, 0.5, 0.5, 0.5)
const K_LINEN: Rect2 = Rect2(0.5, 0.5, 0.5, 0.5)
const K_KULIT: Rect2 = Rect2(0, 0, 1, 0.5)
const K_KAYU: Rect2 = Rect2(0, 0.52, 1, 0.2)
const K_CELEMEK: Rect2 = Rect2(0, 0, 0.75, 1)
const K_SELANG: Rect2 = Rect2(0.75, 0, 0.125, 1)
const K_TALI: Rect2 = Rect2(0.875, 0, 0.125, 1)
## Satu pita dari sel lilitan.
const K_PITA: Rect2 = Rect2(0, 0.045, 1, 0.13)

const GENGGAM: Vector3 = Vector3(0, -0.07, 0)
## Rak bertumpu di pinggang belakang. Bentuknya dibuat tegak, seperti saat ia berjalan
## membungkuk, lalu direbahkan sebesar bungkuknya supaya pas di punggung.
const RAK_DI: Vector3 = Vector3(0, 0.02, 0.17)
const RAK_REBAH: float = 40.0
## Irisan rak dari pangkal ke mulutnya: [setengah lebar, y dalam, z dalam, y luar, z luar].
## Melengkung mengikuti punggung, lalu menjorok di atas kepala.
const RAK: Array = [[0.2, -0.4, 0.1, -0.4, 0.4], [0.25, 0.02, 0.03, 0.04, 0.38], [0.32, 0.36, -0.12, 0.5, 0.25], [0.39, 0.5, -0.34, 0.93, -0.06], [0.45, 0.53, -0.66, 1.2, -0.62]]
const KAIT: Vector3 = Vector3(-0.05, 0.6, -0.235)
## Lentera digantung dengan rantai supaya nyalanya setinggi pinggang, bukan di depan muka.
const RANTAI: float = 0.3
const BESAR: float = 1.4

const LINEN: Color = Color(0.86, 0.8, 0.7, 0.0)
const ROMPI: Color = Color(0.36, 0.78, 0.98, 0.0)
const CELANA: Color = Color(0.23, 0.3, 0.36, 0.0)
const KULIT: Color = Color(0.86, 0.8, 0.76, 0.0)
const KAYU: Color = Color(0.86, 0.78, 0.7, 0.0)
const TALI: Color = Color(0.5, 0.36, 0.2, 0.0)
const BESI: Color = Color(0.1, 0.1, 0.12, 0.0)
const EMAS: Color = Color(0.95, 0.56, 0.14, 0.4)


static func buat() -> Dictionary:
	return {
		"panggul": _panggul(), "dada": _dada(), "kepala": _besarkan(_kepala()),
		"lengan_ka": _lengan(1.0), "lengan_ki": _lengan(-1.0), "hasta_ka": _tebal(_hasta(1.0), 1.2), "hasta_ki": _tebal(_hasta(-1.0), 1.2),
		"tangan_ka": Rangka.besarkan(_tangan(1.0), Vector3.ONE * 1.16, GENGGAM), "tangan_ki": Rangka.besarkan(_tangan(-1.0), Vector3.ONE * 1.16, GENGGAM), "paha_ka": _paha(1.0), "paha_ki": _paha(-1.0),
		"betis_ka": _tebal(_betis(1.0), 1.14), "betis_ki": _tebal(_betis(-1.0), 1.14), "telapak_ka": _kaki(1.0), "telapak_ki": _kaki(-1.0),
		"pedang": _botol_lempar(), "beban": _beban(), "celemek": _celemek(), "tongkat": _tongkat(), "lentera": _lentera(),
		"gantungan_ki": _gantungan(-1.0), "gantungan_ka": _gantungan(1.0),
	}


static func gantung() -> Dictionary:
	var rak: Basis = _rebah()
	return {
		"beban": {"pada": "dada", "di": RAK_DI, "ikut": 1.0, "ayun": 0.2},
		"celemek": {"pada": "panggul", "di": Vector3(0, 0.08, -0.15), "ikut": 0.25, "dorong": 0.55, "ayun": 0.5},
		"tongkat": {"pada": "tangan_ki", "di": GENGGAM, "ikut": 1.0, "ayun": 0.0},
		"lentera": {"pada": "tongkat", "di": _arah_tongkat() * KAIT, "ikut": 0.0, "ayun": 1.1, "lampu": [Vector3(0, -0.26 - RANTAI, 0), Color("ffb060"), 1.25, 4.0]},
		"gantungan_ki": {"pada": "beban", "di": rak * Vector3(-0.47, 0.84, -0.56), "ikut": 0.0, "ayun": 1.0},
		"gantungan_ka": {"pada": "beban", "di": rak * Vector3(0.47, 0.86, -0.5), "ikut": 0.0, "ayun": 1.0},
	}


static func _besarkan(m: ArrayMesh) -> ArrayMesh:
	return Rangka.besarkan(m, Vector3.ONE * BESAR, Vector3(0, -0.02, 0.04), 0.2)


static func _tebal(m: ArrayMesh, k: float) -> ArrayMesh:
	return Rangka.besarkan(m, Vector3(k, 1.0, k))


static func _kaki(s: float) -> ArrayMesh:
	return Rangka.besarkan(_telapak(s), Vector3(1.22, 1.1, 1.2), Vector3(0, -0.1, 0))


static func _rebah() -> Basis:
	return Basis(Vector3.RIGHT, deg_to_rad(RAK_REBAH))


static func _arah_tongkat() -> Basis:
	# Tongkat berdiri miring ke depan dan ke luar pada pose jalan; dihitung dari lengannya.
	var p: Array[Vector3] = _jalan(0.12, 0.0)
	var dada: Basis = Rangka._putar(p[Rangka.PINGGUL_R]) * Rangka._putar(p[Rangka.BADAN_R])
	var t: Array[Vector3] = Rangka.tekuk(Vector3.ZERO, dada * Rangka._balik(p[Rangka.TANGAN_KI]), float(UKURAN["lengan"]), float(UKURAN["hasta"]), dada * Vector3(-0.28, -0.5, 0.75))
	var tegak: Vector3 = Vector3(-0.1, 1.0, -0.24).normalized()
	var z: Vector3 = (Vector3.BACK - tegak * tegak.z).normalized()
	return Rangka.arah(t[0], t[1], -t[2]).transposed() * Basis(tegak.cross(z), tegak, z)


# --- Alat bentuk ------------------------------------------------------------------

static func _terang(w: Color, k: float) -> Color:
	return Color(w.r * k, w.g * k, w.b * k, w.a)


static func _tengah(r: PackedVector3Array) -> Vector3:
	var t: Vector3 = Vector3.ZERO
	for p: Vector3 in r:
		t += p
	return t / float(r.size())


static func _dari_peta(peta: Dictionary, nomor: int) -> Callable:
	return func(p: Vector3, _n: Vector3) -> Vector3:
		return peta.get(p, Vector3(0.0, 0.0, float(nomor)))


## Badan dari cincin, teksturnya melilit bolak-balik sehingga tidak ada sambungan.
## kali 0: gambar dipakai sekali dari pangkal ke ujung. datar: serat gambar mendatar.
static func _tabung(a: Adonan, c: Array[PackedVector3Array], terang: Array[float], nomor: int, kotak: Rect2, kali: float = 0.0, datar: bool = false, tutup: bool = false, awal: int = 0) -> void:
	var jarak: Array[float] = [0.0]
	for i: int in range(1, c.size()):
		jarak.append(jarak[i - 1] + (_tengah(c[i]) - _tengah(c[i - 1])).length())
	var peta: Dictionary = {}
	for i: int in c.size():
		var sepanjang: float = jarak[i] * kali if kali > 0.0 else lerpf(0.02, 0.98, jarak[i] / maxf(0.001, jarak[c.size() - 1]))
		var n: int = c[i].size()
		for k: int in n:
			var keliling: float = lerpf(0.04, 0.96, 1.0 - absf(1.0 - 2.0 * fposmod(float(k - awal), float(n)) / float(n)))
			var uv: Vector2 = Vector2(sepanjang, keliling) if datar else Vector2(keliling, sepanjang)
			peta[c[i][k]] = Vector3(kotak.position.x + kotak.size.x * uv.x, kotak.position.y + kotak.size.y * uv.y, float(nomor))
	a.uv_khusus = _dari_peta(peta, nomor)
	a.sambung(c, terang, tutup)
	a.uv_khusus = Callable()


## Anggota badan tegak. Tiap irisan: [y, lebar, dalam, geser x, geser z, terang].
static func _ruas(a: Adonan, daftar: Array, sisi: int, nomor: int, kotak: Rect2, kali: float = 0.0, kerut: float = 0.0, tutup: bool = false) -> void:
	var c: Array[PackedVector3Array] = []
	var g: Array[float] = []
	for i: int in daftar.size():
		var s: Array = daftar[i]
		var r: PackedVector3Array = Adonan.cincin(Vector3(float(s[3]), float(s[0]), float(s[4])), Vector3.UP, float(s[1]), float(s[2]), sisi)
		for k: int in r.size():
			r[k] += (r[k] - Vector3(float(s[3]), float(s[0]), float(s[4]))) * kerut * (1.0 if (k + i) % 2 == 0 else -1.0)
			r[k].y += kerut * 0.05 * (1.0 if (k * 3 + i) % 4 < 2 else -1.0)
		c.append(r)
		g.append(float(s[5]))
	_tabung(a, c, g, nomor, kotak, kali, false, tutup)


## Pipa lewat beberapa titik: tali, selang, tongkat, jari.
static func _pipa(a: Adonan, titik: Array[Vector3], jari: Array[float], sisi: int, terang: Array[float], nomor: int, kotak: Rect2, kali: float = 0.0, datar: bool = false, tutup: bool = true, acuan: Vector3 = Vector3.UP) -> void:
	var c: Array[PackedVector3Array] = []
	var g: Array[float] = []
	var z: Vector3 = acuan
	var n: int = titik.size()
	var lingkar: bool = titik[0].is_equal_approx(titik[n - 1])
	for i: int in n:
		var maju: Vector3 = titik[mini(i + 1, n - 1)] - titik[maxi(i - 1, 0)]
		if lingkar and (i == 0 or i == n - 1):
			maju = titik[1] - titik[n - 2]
		maju = maju.normalized()
		z = (z - maju * z.dot(maju)).normalized() if absf(z.dot(maju)) < 0.98 else maju.cross(Vector3.RIGHT).normalized()
		var r: float = jari[mini(i, jari.size() - 1)]
		c.append(Adonan.cincin(titik[i], maju, r, r, sisi, z))
		g.append(terang[mini(i, terang.size() - 1)])
	if lingkar:
		c[n - 1] = c[0].duplicate()
	_tabung(a, c, g, nomor, kotak, kali, datar, tutup and not lingkar)


## Lembaran bertebal: baris titik luar dan dalam. lingkar: kolom terakhir bertemu yang pertama.
## ulang lebih dari 0: gambar diulang sepanjang baris, untuk tali.
static func _lembaran(a: Adonan, luar: Array[PackedVector3Array], dalam: Array[PackedVector3Array], terang: Array[float], nomor: int, kotak: Rect2, lipat: Array[float] = [], balik: bool = true, lingkar: bool = false, ulang: float = 0.0) -> void:
	var baris: int = luar.size()
	var kolom: int = luar[0].size()
	var peta: Dictionary = {}
	var jauh: float = 0.0
	for i: int in baris:
		if i > 0:
			jauh += (luar[i][0] - luar[i - 1][0]).length()
		for k: int in kolom:
			var u: float = 1.0 - absf(1.0 - 2.0 * float(k) / float(kolom)) if lingkar else float(k) / float(kolom - 1)
			var v: float = jauh * ulang if ulang > 0.0 else lerpf(0.02, 0.98, float(i) / float(baris - 1))
			var uv: Vector3 = Vector3(kotak.position.x + kotak.size.x * lerpf(0.04, 0.96, u), kotak.position.y + kotak.size.y * v, float(nomor))
			peta[luar[i][k]] = uv
			peta[dalam[i][k]] = uv
	a.uv_khusus = _dari_peta(peta, nomor)
	var w: Callable = func(i: int, k: int, kali: float) -> Color:
		return _terang(a.warna, terang[mini(i, terang.size() - 1)] * (lipat[k % lipat.size()] if not lipat.is_empty() else 1.0) * kali)
	var banyak: int = kolom if lingkar else kolom - 1
	for i: int in baris - 1:
		for k: int in banyak:
			var l: int = (k + 1) % kolom
			var arah: Vector3 = luar[i][k] + luar[i + 1][l] - dalam[i][k] - dalam[i + 1][l]
			a.segiempat(luar[i][k], luar[i][l], luar[i + 1][l], luar[i + 1][k], arah, w.call(i, k, 1.0), w.call(i, l, 1.0), w.call(i + 1, l, 1.0), w.call(i + 1, k, 1.0))
			if balik:
				a.segiempat(dalam[i][k], dalam[i][l], dalam[i + 1][l], dalam[i + 1][k], -arah, w.call(i, k, 0.4), w.call(i, l, 0.4), w.call(i + 1, l, 0.4), w.call(i + 1, k, 0.4))
	for k: int in banyak:
		var l: int = (k + 1) % kolom
		for i: int in [0, baris - 1]:
			var j: int = 1 if i == 0 else baris - 2
			a.segiempat(luar[i][k], luar[i][l], dalam[i][l], dalam[i][k], luar[i][k] - luar[j][k], w.call(i, k, 1.0), w.call(i, l, 1.0), w.call(i, l, 0.6), w.call(i, k, 0.6))
	if not lingkar:
		for i: int in baris - 1:
			for k: int in [0, kolom - 1]:
				var j: int = 1 if k == 0 else kolom - 2
				a.segiempat(luar[i][k], luar[i + 1][k], dalam[i + 1][k], dalam[i][k], luar[i][k] - luar[i][j], w.call(i, k, 1.0), w.call(i + 1, k, 1.0), w.call(i + 1, k, 0.6), w.call(i, k, 0.6))
	a.uv_khusus = Callable()


## Tali pipih yang menempel di permukaan. muka: arah luar di tiap titik.
static func _sabuk(a: Adonan, titik: Array[Vector3], muka: Array[Vector3], lebar: float, tebal: float, terang: Array[float], nomor: int = CELEMEK, kotak: Rect2 = K_TALI, ulang: float = 5.0) -> void:
	var luar: Array[PackedVector3Array] = []
	var dalam: Array[PackedVector3Array] = []
	for i: int in titik.size():
		var maju: Vector3 = (titik[mini(i + 1, titik.size() - 1)] - titik[maxi(i - 1, 0)]).normalized()
		var o: Vector3 = muka[mini(i, muka.size() - 1)]
		o = (o - maju * o.dot(maju)).normalized()
		var s: Vector3 = maju.cross(o) * lebar * 0.5
		luar.append(PackedVector3Array([titik[i] - s * 0.9 + o * tebal, titik[i] + s * 0.9 + o * tebal]))
		dalam.append(PackedVector3Array([titik[i] - s - o * tebal * 0.6, titik[i] + s - o * tebal * 0.6]))
	_lembaran(a, luar, dalam, terang, nomor, kotak, [], false, false, ulang)


## Papan dan balok kayu: serat searah panjangnya.
static func _papan(a: Adonan, pusat: Vector3, ukuran: Vector3, putar: Basis = Basis.IDENTITY, geser: float = 0.0, serat: Vector3 = Vector3.RIGHT) -> void:
	var arah: Vector3 = putar * serat
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3:
		var d: Vector3 = p - pusat
		var silang: Vector3 = n.cross(arah)
		if silang.length() < 0.3:
			return Vector3(d.dot(putar.y) * 1.6 + geser, 0.75 + clampf(d.dot(putar.z) / 0.7, -0.24, 0.24), float(BADAN))
		return Vector3(d.dot(arah) * 1.6 + geser, 0.75 + clampf(d.dot(silang.normalized()) / 0.7 + fposmod(geser * 0.37, 0.16) - 0.08, -0.24, 0.24), float(BADAN))
	a.balok(pusat, ukuran, putar)
	a.uv_khusus = Callable()


## Benda kecil dari satu petak: gambar ditempel lurus dari enam arah.
static func _tempel(nomor: int, kotak: Rect2, pusat: Vector3, besar: float) -> Callable:
	return func(p: Vector3, n: Vector3) -> Vector3:
		var d: Vector3 = (p - pusat) / besar
		var k: Vector3 = n.abs()
		var uv: Vector2 = Vector2(d.x, -d.y)
		if k.y > k.x and k.y > k.z:
			uv = Vector2(d.x, d.z)
		elif k.x > k.z:
			uv = Vector2(d.z, -d.y)
		return Vector3(kotak.position.x + kotak.size.x * clampf(uv.x + 0.5, 0.02, 0.98), kotak.position.y + kotak.size.y * clampf(uv.y + 0.5, 0.02, 0.98), float(nomor))


# --- Badan -------------------------------------------------------------------------

const KELILING: Array[Vector2] = [Vector2(-0.36, -1), Vector2(0.36, -1), Vector2(0.82, -0.68), Vector2(1, -0.02), Vector2(0.86, 0.62), Vector2(0.42, 1), Vector2(-0.42, 1), Vector2(-0.86, 0.62), Vector2(-1, -0.02), Vector2(-0.82, -0.68)]
## [y, setengah lebar, tebal depan, tebal belakang, geser x]. Bongkoknya condong ke kiri.
const TUBUH: Array = [[-0.07, 0.148, 0.105, 0.1, 0.0], [0.08, 0.158, 0.125, 0.118, 0.0], [0.22, 0.18, 0.134, 0.155, -0.004], [0.35, 0.206, 0.135, 0.225, -0.01], [0.45, 0.19, 0.112, 0.235, -0.012], [0.525, 0.1, 0.125, 0.12, -0.004]]


static func _titik_tubuh(s: Array, u: Vector2, tebal: float) -> Vector3:
	var b: float = float(s[3]) * (1.12 if u.x < 0.0 else 0.94)
	return Vector3(float(s[4]) + u.x * (float(s[1]) + tebal), float(s[0]), u.y * ((float(s[2]) if u.y < 0.0 else b) + tebal))


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Kemeja linen, terlihat di belahan rompi.
	a.warna = Color(0.6, 0.53, 0.45, 0.0)
	var luar: Array[PackedVector3Array] = []
	var dalam: Array[PackedVector3Array] = []
	for s: Array in TUBUH:
		var l: PackedVector3Array = PackedVector3Array()
		var d: PackedVector3Array = PackedVector3Array()
		for k: int in [9, 0, 1, 2]:
			l.append(_titik_tubuh(s, KELILING[k], 0.0))
			d.append(_titik_tubuh(s, KELILING[k], -0.03))
		luar.append(l)
		dalam.append(d)
	_lembaran(a, luar, dalam, [0.5, 0.75, 0.95, 1.0, 0.8, 0.4], BARANG, K_LINEN, [0.75, 1.0, 0.9, 0.75], false)
	# Rompi kulit bertebal, terbuka di depan, meregang bersudut di atas bongkok.
	a.warna = ROMPI
	luar = []
	dalam = []
	var buka: Array[float] = [0.4, 0.46, 0.54, 0.5, 0.62, 0.8]
	for i: int in TUBUH.size():
		var s: Array = TUBUH[i]
		var l: PackedVector3Array = PackedVector3Array()
		var d: PackedVector3Array = PackedVector3Array()
		var u: Array[Vector2] = [Vector2(buka[i], -0.95), Vector2(0.84, -0.68), Vector2(1, 0.02), Vector2(0.84, 0.6), Vector2(0.4, 0.86), Vector2(0.0, 1.16), Vector2(-0.4, 0.86), Vector2(-0.84, 0.6), Vector2(-1, 0.02), Vector2(-0.84, -0.68), Vector2(-buka[i] - 0.04, -0.95)]
		for k: int in u.size():
			# Tarikan kulit: selang-seling masuk dan keluar.
			var tarik: float = 0.02 + (0.007 if (k + i) % 2 == 0 else -0.003)
			l.append(_titik_tubuh(s, u[k], tarik))
			d.append(_titik_tubuh(s, u[k], 0.002))
		luar.append(l)
		dalam.append(d)
	_lembaran(a, luar, dalam, [0.5, 0.75, 0.95, 1.0, 1.0, 0.7], SAMAK, PENUH, [1.0, 0.7, 0.95, 0.72, 0.9, 1.0, 0.72, 1.0, 0.75, 0.95, 1.0], false)
	# Tali beban: naik di depan bahu, lalu ditarik ke rak.
	for s: float in [-1.0, 1.0]:
		a.warna = Color(0.95, 0.85, 0.75, 0.0)
		_sabuk(a, [Vector3(0.2 * s, -0.05, 0.13), Vector3(0.205 * s, -0.02, 0.02), Vector3(0.166 * s, 0.03, -0.096), Vector3(0.142 * s, 0.18, -0.126), Vector3(0.136 * s, 0.34, -0.128), Vector3(0.142 * s, 0.456, -0.08), Vector3(0.152 * s, 0.497, 0.035), Vector3(0.146 * s, 0.482, 0.15), Vector3(0.18 * s, 0.428, 0.25), Vector3(0.25 * s, 0.378, 0.315)],
			[Vector3(s, 0, 0.4), Vector3(s, 0, -0.1), Vector3(0.5 * s, 0, -1), Vector3(0.35 * s, 0, -1), Vector3(0.3 * s, 0.2, -1), Vector3(0.2 * s, 0.8, -0.6), Vector3(0.35 * s, 1, 0.0), Vector3(0.4 * s, 1, 0.5), Vector3(0.6 * s, 0.8, 0.5), Vector3(0.8 * s, 0.8, 0.3)], 0.07, 0.018, [0.6, 0.7, 0.85, 1.0, 1.1, 1.15, 1.1, 1.0, 0.9, 0.8])
		a.pakai(Adonan.Sel.POLOS, Color(0.42, 0.42, 0.46, 0.0), 4.0)
		# Cincin besi tempat tali bertemu rangka, dan paku bahunya.
		a.balok(Vector3(0.262 * s, 0.38, 0.312), Vector3(0.09, 0.05, 0.05), Basis(Vector3.BACK, -0.6 * s))
		a.balok(Vector3(0.152 * s, 0.508, 0.06), Vector3(0.03, 0.02, 0.03), Basis(Vector3.BACK, -0.4 * s), 0.6)
		a.balok(Vector3(0.138 * s, 0.25, -0.147), Vector3(0.078, 0.032, 0.02), Basis(Vector3.UP, -0.3 * s))
	# Tali dada yang menahan kedua tali beban.
	a.pakai(Adonan.Sel.POLOS, TALI, 6.0)
	_pipa(a, [Vector3(-0.13, 0.25, -0.15), Vector3(-0.02, 0.224, -0.168), Vector3(0.13, 0.25, -0.15)], [0.012], 4, [0.9, 1.0, 0.9], Adonan.Sel.POLOS, PENUH, 6.0, false, false)
	_pipa(a, [Vector3(-0.015, 0.24, -0.176), Vector3(-0.012, 0.19, -0.182), Vector3(-0.022, 0.1, -0.166)], [0.02, 0.009, 0.012], 4, [1.0, 0.8, 1.0], Adonan.Sel.POLOS, PENUH, 6.0)
	# Leher dan dua lilitan kain di atas bahu.
	a.warna = LINEN
	_pipa(a, [Vector3(0, 0.43, -0.02), Vector3(0, 0.5, -0.13), Vector3(0, 0.54, -0.23)], [0.09, 0.08, 0.07], 6, [0.45, 0.7, 0.5], LILITAN, PENUH, 4.0, false, false)
	_kalung(a, Vector3(0, 0.468, -0.055), Vector3(0.05, 0.8, -0.6), 0.112, 0.105, 0.034, 0.0)
	_kalung(a, Vector3(0, 0.508, -0.1), Vector3(-0.12, 0.7, -0.75), 0.094, 0.096, 0.028, 0.5)
	return a.jadi()


## Lilitan tebal melingkari leher, tidak rata.
static func _kalung(a: Adonan, pusat: Vector3, sumbu: Vector3, rx: float, rz: float, tebal: float, acak: float) -> void:
	var t: Array[Vector3] = []
	var r: Array[float] = []
	var c: PackedVector3Array = Adonan.cincin(pusat, sumbu, rx, rz, 7)
	for k: int in 8:
		t.append(c[k % 7] + sumbu.normalized() * 0.012 * sin(float(k % 7) * 2.3 + acak))
		r.append(tebal * (1.0 + 0.16 * sin(float(k % 7) * 1.9 + acak * 5.0)))
	_pipa(a, t, r, 4, [1.0, 0.85, 0.95, 0.8, 0.9, 0.85, 0.95, 1.0], LILITAN, Rect2(0, 0, 0.42, 1), 3.4, false, false, sumbu)


static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = CELANA
	var c: Array[PackedVector3Array] = []
	for s: Array in [[0.12, 0.15, 0.112, 0.112, 0.0], [0.04, 0.182, 0.135, 0.155, 0.0], [-0.05, 0.196, 0.138, 0.172, 0.0], [-0.12, 0.17, 0.115, 0.14, 0.0], [-0.165, 0.1, 0.07, 0.08, 0.0]]:
		var r: PackedVector3Array = PackedVector3Array()
		for u: Vector2 in KELILING:
			r.append(_titik_tubuh(s, u, 0.0))
		c.append(r)
	_tabung(a, c, [0.7, 1.0, 0.9, 0.65, 0.4], BARANG, K_LINEN, 0.0, false, true)
	# Ekor rompi di bawah sabuk, terbelah dan bertakik.
	a.warna = ROMPI
	var luar: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	var dalam: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	var takik: Array[float] = [0.0, 0.02, -0.022, 0.012, -0.03, 0.03, -0.02, 0.014, -0.012]
	var u9: Array[Vector2] = [Vector2(0.72, -0.82), Vector2(0.98, -0.3), Vector2(1.0, 0.2), Vector2(0.8, 0.7), Vector2(0.0, 1.02), Vector2(-0.8, 0.7), Vector2(-1.0, 0.2), Vector2(-0.98, -0.3), Vector2(-0.72, -0.82)]
	for k: int in 9:
		for i: int in 2:
			var s: Array = [[0.08, 0.166, 0.128, 0.135, 0.0], [-0.075 + takik[k], 0.225, 0.165, 0.2, 0.0]][i]
			luar[i].append(_titik_tubuh(s, u9[k], 0.02))
			dalam[i].append(_titik_tubuh(s, u9[k], 0.004))
	_lembaran(a, luar, dalam, [0.75, 0.9], SAMAK, Rect2(0, 0.1, 1, 0.35), [1.0, 0.82, 1.0, 0.8, 1.0, 0.82, 1.0, 0.8, 1.0])
	# Sabuk lebar dengan gesper.
	a.warna = Color(0.8, 0.7, 0.62, 0.0)
	luar = [PackedVector3Array(), PackedVector3Array()]
	dalam = [PackedVector3Array(), PackedVector3Array()]
	for u: Vector2 in KELILING:
		for i: int in 2:
			var s: Array = [0.108 if i == 0 else 0.052, 0.168, 0.13, 0.136, 0.0]
			luar[i].append(_titik_tubuh(s, u, 0.03))
			dalam[i].append(_titik_tubuh(s, u, 0.004))
	_lembaran(a, luar, dalam, [1.0, 0.8], SAMAK, Rect2(0, 0.5, 1, 0.12), [], false, true)
	a.pakai(Adonan.Sel.POLOS, Color(0.72, 0.52, 0.22, 0.0), 5.0)
	a.balok(Vector3(0.112, 0.08, -0.143), Vector3(0.076, 0.086, 0.016), Basis(Vector3.UP, -0.52))
	# Gulungan tali di pinggang kiri, lap ternoda di pinggang kanan.
	a.pakai(Adonan.Sel.POLOS, TALI, 6.0)
	for i: int in 1:
		var t: Array[Vector3] = []
		for k: int in 7:
			var s: float = TAU * float(k % 6) / 6.0 + float(i) * 0.5
			t.append(Vector3(-0.232 - float(i) * 0.016, -0.02 - cos(s) * (0.085 - float(i) * 0.012), 0.03 + sin(s) * 0.06))
		_pipa(a, t, [0.017], 4, [1.0, 0.8, 0.7, 0.8], Adonan.Sel.POLOS, PENUH, 6.0, false, false, Vector3.RIGHT)
	a.warna = Color(0.6, 0.42, 0.34, 0.0)
	_lembaran(a, [PackedVector3Array([Vector3(0.222, 0.075, -0.05), Vector3(0.232, 0.075, 0.0), Vector3(0.222, 0.075, 0.05)]), PackedVector3Array([Vector3(0.262, -0.08, -0.07), Vector3(0.285, -0.08, 0.0), Vector3(0.258, -0.08, 0.075)]), PackedVector3Array([Vector3(0.262, -0.22, -0.075), Vector3(0.282, -0.25, -0.005), Vector3(0.262, -0.19, 0.08)])],
		[PackedVector3Array([Vector3(0.206, 0.075, -0.05), Vector3(0.21, 0.075, 0.0), Vector3(0.206, 0.075, 0.05)]), PackedVector3Array([Vector3(0.25, -0.08, -0.07), Vector3(0.266, -0.08, 0.0), Vector3(0.246, -0.08, 0.075)]), PackedVector3Array([Vector3(0.25, -0.22, -0.075), Vector3(0.268, -0.25, -0.005), Vector3(0.25, -0.19, 0.08)])],
		[0.7, 1.0, 0.7], LILITAN, Rect2(0, 0, 0.5, 0.6), [0.85, 1.0, 0.75])
	return a.jadi()


## Celemek bertebal yang tergantung dari sabuk. Titik nol di tengah sabuk depan.
static func _celemek() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = Color(1.25, 1.2, 1.12, 0.0)
	var luar: Array[PackedVector3Array] = []
	var dalam: Array[PackedVector3Array] = []
	var baris: Array = [[0.02, 0.15, -0.012, 0.0], [-0.12, 0.176, -0.06, 0.006], [-0.3, 0.188, -0.1, 0.014], [-0.46, 0.2, -0.1, 0.022], [-0.57, 0.206, -0.09, 0.028]]
	var sobek: Array[float] = [0.03, -0.012, 0.018, -0.03, 0.006, -0.02, 0.045]
	for i: int in baris.size():
		var l: PackedVector3Array = PackedVector3Array()
		var d: PackedVector3Array = PackedVector3Array()
		for k: int in 7:
			var u: float = float(k) / 3.0 - 1.0
			var p: Vector3 = Vector3(u * float(baris[i][1]), float(baris[i][0]) + (sobek[k] if i == 4 else 0.0), float(baris[i][2]) + u * u * 0.055 + (float(baris[i][3]) if k % 2 == 0 else -float(baris[i][3])))
			l.append(p + Vector3(0, 0, -0.008))
			d.append(p + Vector3(0, 0, 0.006))
		luar.append(l)
		dalam.append(d)
	_lembaran(a, luar, dalam, [0.7, 1.0, 1.0, 0.85, 0.7], CELEMEK, K_CELEMEK, [0.8, 1.0, 0.78, 1.0, 0.8, 1.0, 0.75])
	return a.jadi()


# --- Kepala --------------------------------------------------------------------------

const KOLOM_KEPALA: Array[Vector2] = [Vector2(-0.93, 0.17), Vector2(-0.56, 0.02), Vector2(-0.18, -0.03), Vector2(0.14, -0.03), Vector2(0.5, 0.02), Vector2(0.93, 0.17), Vector2(1.0, 0.5), Vector2(0.72, 0.88), Vector2(0.26, 1.0), Vector2(-0.26, 1.0), Vector2(-0.72, 0.88), Vector2(-1.0, 0.5)]
## [y, setengah lebar, z depan, z belakang, terang]
const IRIS_KEPALA: Array = [[-0.128, 0.034, -0.07, -0.015, 0.5], [-0.1, 0.055, -0.096, 0.03, 0.75], [-0.058, 0.069, -0.102, 0.062, 0.9], [-0.012, 0.08, -0.103, 0.088, 1.0], [0.03, 0.086, -0.1, 0.102, 1.0], [0.062, 0.087, -0.099, 0.108, 1.0], [0.098, 0.086, -0.101, 0.106, 1.0], [0.138, 0.076, -0.085, 0.092, 1.0], [0.168, 0.052, -0.05, 0.062, 0.95], [0.183, 0.02, -0.01, 0.025, 0.95]]


## Titik di permukaan kepala pada ketinggian y, tanpa lubang mata.
static func _kontur(y: float, k: int, naik: float = 0.0) -> Vector3:
	var i: int = 0
	while i < IRIS_KEPALA.size() - 2 and y > float(IRIS_KEPALA[i + 1][0]):
		i += 1
	var a: Array = IRIS_KEPALA[i]
	var b: Array = IRIS_KEPALA[i + 1]
	var t: float = clampf((y - float(a[0])) / (float(b[0]) - float(a[0])), 0.0, 1.0)
	var u: Vector2 = KOLOM_KEPALA[k]
	var p: Vector3 = Vector3(u.x * lerpf(float(a[1]), float(b[1]), t), y, lerpf(lerpf(float(a[2]), float(b[2]), t), lerpf(float(a[3]), float(b[3]), t), u.y))
	# Hidung yang remuk di balik kain, dan rahang yang menonjol.
	if k == 2 or k == 3:
		p.z -= 0.022 * clampf(1.0 - absf(y - 0.004) / 0.045, 0.0, 1.0)
	return p + Vector3(p.x, 0.0, p.z - 0.005).normalized() * naik


static func _uv_muka(p: Vector3, n: Vector3) -> Vector3:
	if n.z < -0.25 and p.z < 0.02:
		return Vector3(clampf((p.x + 0.12) / 0.24, 0.01, 0.99), clampf((0.185 - p.y) / 0.31, 0.01, 0.99), float(MUKA))
	var sn: float = atan2(n.x, -n.z)
	var s: float = sn + wrapf(atan2(p.x, -p.z) - sn, -PI, PI)
	return Vector3(s / TAU * 3.0, -p.y * 4.6, float(LILITAN))


static func _kepala() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(LILITAN, Color(1.0, 0.95, 0.86, 0.0), 4.0)
	a.uv_khusus = _uv_muka
	var c: Array[PackedVector3Array] = []
	var g: Array[float] = []
	for i: int in IRIS_KEPALA.size():
		var r: PackedVector3Array = PackedVector3Array()
		for k: int in 12:
			var p: Vector3 = _kontur(float(IRIS_KEPALA[i][0]), k)
			if k == 4:
				# Rongga mata kanan masuk ke dalam, alisnya menonjol.
				p.z += [0, 0, 0, -0.008, 0.01, 0.024, -0.014, 0, 0, 0][i]
			if i == 6 and (k == 3 or k == 5):
				p.z -= 0.008
			if k == 1:
				p.z += [0, 0, 0, 0, 0.004, 0.012, 0, 0, 0, 0][i]
			if (k == 2 or k == 3) and i == 2:
				p.z += 0.008
			r.append(p)
		c.append(r)
		g.append(float(IRIS_KEPALA[i][4]))
	a.sambung(c, g)
	# Bola mata menonjol keluar dari rongganya.
	var mata: Vector3 = Vector3(0.0465, 0.0566, -0.088)
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Color(0.035, 0.012, 0.012, 0.0), 4.0)
	a._tutup(Adonan.cincin(mata + Vector3(-0.002, 0.0, -0.012), Vector3.FORWARD, 0.041, 0.041, 9, Vector3.UP), Vector3.FORWARD, a.warna)
	a.pakai(LILITAN, Color(1.0, 1.0, 1.0, 0.4), 4.0)
	# Gambar matanya dilebarkan sedikit, karena bolanya lebih besar dari lubang di gambar.
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3:
		var q: Vector3 = mata + (p - mata) * 0.75
		return Vector3(clampf((q.x + 0.12) / 0.24, 0.01, 0.99), clampf((0.185 - q.y) / 0.31, 0.01, 0.99), float(MUKA))
	a.sambung([Adonan.cincin(mata + Vector3(0, 0, 0.0), Vector3.FORWARD, 0.0355, 0.0355, 8, Vector3.UP), Adonan.cincin(mata + Vector3(0, 0, -0.022), Vector3.FORWARD, 0.0335, 0.0335, 8, Vector3.UP), Adonan.cincin(mata + Vector3(0, 0, -0.04), Vector3.FORWARD, 0.019, 0.019, 8, Vector3.UP)], [0.5, 1.0, 1.0])
	a.uv_khusus = Callable()
	# Pita kain sungguhan di atas lilitan yang digambar.
	a.warna = Color(1.0, 0.95, 0.86, 0.0)
	_pita(a, 0.122, -0.12, 0.034, 0.009, 1.0)
	_pita(a, 0.034, -0.42, 0.032, 0.01, 0.95)
	# Ujung kain yang lepas di belakang.
	_lembaran(a, [PackedVector3Array([Vector3(-0.05, 0.07, 0.112), Vector3(-0.015, 0.075, 0.12)]), PackedVector3Array([Vector3(-0.066, -0.03, 0.145), Vector3(-0.026, -0.03, 0.155)]), PackedVector3Array([Vector3(-0.058, -0.14, 0.15), Vector3(-0.02, -0.12, 0.162)])],
		[PackedVector3Array([Vector3(-0.05, 0.07, 0.1), Vector3(-0.015, 0.075, 0.106)]), PackedVector3Array([Vector3(-0.066, -0.03, 0.137), Vector3(-0.026, -0.03, 0.147)]), PackedVector3Array([Vector3(-0.058, -0.14, 0.143), Vector3(-0.02, -0.12, 0.155)])], [0.9, 1.0, 0.75], LILITAN, K_PITA)
	# Selang dari mulut, melingkari rahang kanan, masuk ke lilitan leher.
	a.warna = Color(1.0, 0.6, 0.62, 0.0)
	_pipa(a, [Vector3(0.004, -0.05, -0.088), Vector3(0.01, -0.06, -0.146), Vector3(0.044, -0.112, -0.162), Vector3(0.096, -0.135, -0.1), Vector3(0.1, -0.085, -0.005), Vector3(0.06, -0.04, 0.04)], [0.024, 0.028, 0.027, 0.026, 0.025, 0.024], 6, [0.6, 1.0, 1.0, 0.95, 0.8, 0.6], CELEMEK, K_SELANG, 7.0, false, false)
	return a.jadi()


## Pita bertebal yang mengikuti bentuk kepala. miring: kenaikan y tiap meter ke kanan.
static func _pita(a: Adonan, y: float, miring: float, lebar: float, tebal: float, terang: float) -> void:
	var luar: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	var dalam: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	for k: int in 12:
		var tengah: float = y + _kontur(y, k).x * miring + 0.003 * sin(float(k) * 2.1 + y * 40.0)
		for i: int in 2:
			var t: float = tengah + lebar * (0.5 if i == 0 else -0.5)
			luar[i].append(_kontur(t, k, tebal))
			dalam[i].append(_kontur(t, k, -0.004))
	_lembaran(a, luar, dalam, [terang, terang * 0.82], LILITAN, K_PITA, [], false, true)


# --- Anggota badan -----------------------------------------------------------------

static func _lengan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Lengan kemeja mengembung, digulung tebal di atas siku.
	a.warna = LINEN
	_ruas(a, [[0.06, 0.036, 0.046, -0.03 * s, 0.0, 0.8], [0.035, 0.07, 0.076, -0.006 * s, 0.0, 1.0], [-0.04, 0.082, 0.082, 0.004 * s, 0.0, 1.0], [-0.12, 0.074, 0.072, 0.0, 0.0, 0.85], [-0.165, 0.066, 0.066, 0.0, 0.0, 0.6]], 7, BARANG, K_LINEN, 0.0, 0.05)
	_ruas(a, [[-0.146, 0.07, 0.07, 0.0, 0.0, 0.8], [-0.164, 0.087, 0.089, 0.0, 0.0, 1.0], [-0.204, 0.08, 0.081, 0.0, 0.0, 0.9], [-0.2, 0.05, 0.052, 0.0, 0.0, 0.35]], 6, LILITAN, Rect2(0, 0.24, 1, 0.13), 0.0, 0.03)
	# Lengan telanjang di bawah gulungan: bisep di depan, trisep di belakang.
	a.warna = KULIT
	_ruas(a, [[-0.18, 0.05, 0.056, 0.0, -0.002, 0.55], [-0.232, 0.046, 0.053, 0.0, 0.0, 0.95], [-0.285, 0.04, 0.043, 0.0, 0.004, 0.95], [-0.318, 0.036, 0.04, 0.0, 0.006, 0.8]], 6, BADAN, K_KULIT)
	return a.jadi()


static func _hasta(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = KULIT
	_ruas(a, [[0.034, 0.034, 0.036, 0.0, 0.004, 0.8], [0.004, 0.043, 0.05, 0.0, 0.01, 1.0], [-0.045, 0.054, 0.05, 0.007 * s, 0.0, 1.0], [-0.115, 0.046, 0.044, 0.004 * s, -0.002, 0.95], [-0.195, 0.031, 0.035, 0.0, 0.0, 0.88], [-0.245, 0.026, 0.034, 0.0, 0.0, 0.92], [-0.3, 0.025, 0.034, 0.0, 0.0, 0.85]], 6, BADAN, K_KULIT)
	# Lilitan kain di pergelangan kiri, gelang kulit di kanan.
	if s < 0.0:
		a.warna = LINEN
		_ruas(a, [[-0.145, 0.043, 0.044, 0.0, 0.0, 0.7], [-0.15, 0.05, 0.05, 0.0, 0.0, 1.0], [-0.2, 0.04, 0.044, 0.0, 0.0, 0.9], [-0.255, 0.036, 0.042, 0.0, 0.0, 0.95], [-0.262, 0.026, 0.032, 0.0, 0.0, 0.5]], 6, LILITAN, Rect2(0, 0.04, 1, 0.55), 0.0, 0.04)
	else:
		a.warna = Color(0.85, 0.74, 0.66, 0.0)
		_ruas(a, [[-0.19, 0.03, 0.034, 0.0, 0.0, 0.6], [-0.194, 0.04, 0.044, 0.0, 0.0, 1.0], [-0.246, 0.035, 0.043, 0.0, 0.0, 0.85], [-0.25, 0.026, 0.034, 0.0, 0.0, 0.5]], 6, SAMAK, Rect2(0, 0.2, 1, 0.2))
	return a.jadi()


## Kepalan yang menggenggam batang searah sumbu z. Ibu jari di depan (-z).
static func _tangan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(BADAN, KULIT, 4.0)
	a.uv_khusus = _tempel(BADAN, Rect2(0.1, 0.02, 0.36, 0.4), Vector3(0, -0.05, 0), 0.15)
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.012, 0.0, 0.022, 0.032], [-0.02, 0.006, 0.02, 0.036], [-0.062, 0.021, 0.0135, 0.043]]:
		c.append(Adonan.cincin(Vector3(float(r[1]) * s, float(r[0]), 0.0), Vector3.UP, float(r[2]), float(r[3]), 6))
	a.sambung(c, [0.85, 1.0, 1.0])
	for i: int in 4:
		var z: float = [-0.036, -0.0135, 0.0125, 0.0345][i]
		var r: float = [0.012, 0.0125, 0.0118, 0.0105][i]
		var t: Array[Vector3] = [Vector3(0.024 * s, -0.052, z), Vector3(0.022 * s, -0.092, z * 1.04), Vector3(-0.012 * s, -0.103, z), Vector3(-0.026 * s, -0.07, z * 0.94)]
		var cc: Array[PackedVector3Array] = []
		for k: int in 4:
			var j: float = r * [1.05, 1.0, 0.95, 0.4][k]
			cc.append(Adonan.cincin(t[k], t[mini(k + 1, 3)] - t[maxi(k - 1, 0)], j, j, 4, Vector3.BACK))
		a.sambung(cc, [0.75, 1.0, 0.85, 0.7], false)
	var ibu: Array[Vector3] = [Vector3(-0.004 * s, -0.012, -0.03), Vector3(-0.024 * s, -0.045, -0.047), Vector3(-0.012 * s, -0.086, -0.047)]
	var ci: Array[PackedVector3Array] = []
	for k: int in 3:
		var r: float = [0.018, 0.016, 0.008][k]
		ci.append(Adonan.cincin(ibu[k], ibu[mini(k + 1, 2)] - ibu[maxi(k - 1, 0)], r, r, 4, Vector3.BACK))
	a.sambung(ci, [0.85, 1.0, 0.85], false)
	a.uv_khusus = Callable()
	if s > 0.0:
		return a.jadi()
	# Tangan kiri diputar di pergelangannya sampai jarinya melingkari tongkat.
	var arah: Vector3 = _arah_tongkat().y
	var b: Adonan = Adonan.new()
	b.tempel(a.jadi(), Transform3D(Basis(Vector3.UP, atan2(-arah.x, -arah.z)), Vector3.ZERO))
	return b.jadi()


static func _paha(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Celana selutut yang longgar, menggembung lalu terkumpul di lutut.
	a.warna = CELANA
	_ruas(a, [[0.05, 0.07, 0.08, -0.012 * s, 0.0, 0.7], [-0.02, 0.098, 0.108, 0.0, 0.006, 0.9], [-0.12, 0.096, 0.106, 0.004 * s, 0.0, 1.0], [-0.22, 0.09, 0.096, 0.004 * s, 0.0, 0.95], [-0.31, 0.092, 0.098, 0.0, -0.002, 1.0], [-0.365, 0.07, 0.076, 0.0, 0.0, 0.7], [-0.385, 0.045, 0.05, 0.0, 0.0, 0.4]], 7, BARANG, K_LINEN, 0.0, 0.055)
	return a.jadi()


static func _betis(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = CELANA
	_ruas(a, [[0.05, 0.05, 0.055, 0.0, 0.0, 0.7], [0.012, 0.079, 0.088, 0.0, -0.006, 1.0], [-0.036, 0.077, 0.083, 0.0, -0.004, 0.9], [-0.062, 0.058, 0.063, 0.0, 0.0, 0.6]], 7, BARANG, K_LINEN, 0.0, 0.05)
	# Pita pengikat celana.
	a.warna = Color(0.8, 0.7, 0.6, 0.0)
	_ruas(a, [[-0.046, 0.054, 0.059, 0.0, 0.0, 0.7], [-0.06, 0.066, 0.071, 0.0, 0.0, 1.0], [-0.08, 0.052, 0.057, 0.0, 0.0, 0.7]], 6, SAMAK, Rect2(0, 0.6, 1, 0.1))
	# Betis berotot: perut otot di belakang atas, tulang kering di depan.
	a.warna = KULIT
	_ruas(a, [[-0.066, 0.05, 0.054, 0.0, 0.002, 0.6], [-0.105, 0.06, 0.066, 0.004 * s, 0.013, 1.0], [-0.165, 0.058, 0.06, 0.004 * s, 0.013, 1.0], [-0.225, 0.041, 0.044, 0.0, 0.006, 0.9], [-0.28, 0.031, 0.036, 0.0, 0.0, 0.85]], 6, BADAN, K_KULIT)
	# Kain kaki yang melorot di atas mata kaki.
	a.warna = Color(0.74, 0.66, 0.56, 0.0)
	_ruas(a, [[-0.246, 0.03, 0.036, 0.0, 0.002, 0.6], [-0.264, 0.049, 0.054, 0.0, 0.002, 1.0], [-0.31, 0.041, 0.048, 0.0, 0.002, 0.9], [-0.362, 0.045, 0.054, 0.0, 0.0, 0.7]], 6, LILITAN, Rect2(0, 0.24, 1, 0.36), 0.0, 0.07)
	return a.jadi()


## Bakiak: alas kayu dengan dua kaki, tali kulit, dan jari kaki yang bengkak.
static func _telapak(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Kaki: tumit, punggung kaki, dan bantalan jari.
	a.pakai(BADAN, KULIT, 4.0)
	a.uv_khusus = _tempel(BADAN, Rect2(0.1, 0.02, 0.4, 0.44), Vector3(0, -0.02, -0.03), 0.28)
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.066, -0.032, 0.022, 0.022], [0.028, -0.012, 0.034, 0.048], [-0.045, -0.024, 0.038, 0.036], [-0.122, -0.04, 0.04, 0.018]]:
		c.append(Adonan.cincin(Vector3(0.0, float(r[1]), float(r[0])), Vector3.FORWARD, float(r[2]), float(r[3]), 6, Vector3.UP))
	a.sambung(c, [0.7, 0.85, 1.0, 0.8])
	for i: int in 5:
		var x: float = [-0.031, -0.0125, 0.003, 0.0175, 0.031][i] * s
		var z: float = [-0.166, -0.164, -0.158, -0.15, -0.14][i]
		var r: float = [0.0125, 0.0085, 0.008, 0.0078, 0.0075][i]
		a.batang(Vector3(x * 0.92, -0.037, -0.112), Vector3(x, -0.045, z), [[0.0, r], [1.0, r * 0.85]], 4, [0.7, 1.0])
	a.uv_khusus = Callable()
	# Alas kayu dengan ujung naik.
	a.warna = KAYU
	var k: Array[PackedVector3Array] = []
	for r: Array in [[0.084, 0.03, -0.072, -0.05], [0.055, 0.041, -0.08, -0.05], [-0.04, 0.045, -0.08, -0.054], [-0.13, 0.049, -0.08, -0.054], [-0.182, 0.026, -0.068, -0.05]]:
		k.append(PackedVector3Array([Vector3(-float(r[1]), float(r[3]), float(r[0])), Vector3(float(r[1]), float(r[3]), float(r[0])), Vector3(float(r[1]) * 0.92, float(r[2]), float(r[0])), Vector3(-float(r[1]) * 0.92, float(r[2]), float(r[0]))]))
	_tabung(a, k, [0.9, 1.0, 0.95, 1.0, 1.0], BADAN, K_KAYU, 2.2, true, true)
	_papan(a, Vector3(0, -0.088, 0.045), Vector3(0.084, 0.026, 0.034), Basis.IDENTITY, 0.2)
	_papan(a, Vector3(0, -0.088, -0.098), Vector3(0.092, 0.026, 0.034), Basis.IDENTITY, 0.6)
	# Tali kulit menyilang punggung kaki.
	a.warna = Color(0.9, 0.78, 0.68, 0.0)
	_sabuk(a, [Vector3(-0.05, -0.066, -0.072), Vector3(-0.04, -0.018, -0.07), Vector3(0.002, 0.004, -0.066), Vector3(0.042, -0.02, -0.07), Vector3(0.05, -0.066, -0.072)],
		[Vector3(-1, 0.1, 0), Vector3(-1, 0.8, -0.2), Vector3(0, 1, -0.3), Vector3(1, 0.8, -0.2), Vector3(1, 0.1, 0)], 0.044, 0.007, [0.8, 1.0, 1.0, 1.0, 1.0, 0.8])
	return a.jadi()


# --- Barang bawaan ------------------------------------------------------------------

const BENTUK_BOTOL: Dictionary = {
	"tinggi": [[1.0, 0.46], [0.8, 0.4], [0.73, 0.86], [0.64, 1.0], [0.0, 0.95]],
	"labu": [[1.0, 0.32], [0.94, 0.22], [0.52, 0.24], [0.4, 0.74], [0.2, 1.0], [0.0, 0.55]],
	"kotak": [[1.0, 0.42], [0.8, 0.36], [0.72, 1.0], [0.0, 0.8]],
	"stoples": [[1.0, 0.82], [0.88, 1.0], [0.0, 0.95]],
}


## Botol berdiri di titik dasar. atas: arah dan tingginya.
static func _botol(a: Adonan, dasar: Vector3, atas: Vector3, r: float, jenis: String, w: Color, sisi: int = 6, muka: Vector3 = Vector3.BACK) -> void:
	a.warna = w
	var c: Array[PackedVector3Array] = []
	var g: Array[float] = []
	for s: Array in BENTUK_BOTOL[jenis]:
		c.append(Adonan.cincin(dasar + atas * float(s[0]), atas, r * float(s[1]), r * float(s[1]), sisi, muka, PI / float(sisi) if sisi == 6 else 0.0))
		g.append(1.0 if float(s[0]) > 0.1 else 0.7)
	_tabung(a, c, g, BARANG, K_TOPLES if jenis == "stoples" else K_BOTOL, 0.0, false, true, 2 if sisi == 6 else 0)
	var n: Vector3 = atas.normalized()
	if jenis == "stoples":
		# Penutup kain yang diikat tali.
		a.warna = Color(0.8, 0.68, 0.5, 0.0)
		_tabung(a, [Adonan.cincin(dasar + atas + n * 0.012, atas, r * 0.6, r * 0.6, sisi, muka, 0.3), Adonan.cincin(dasar + atas * 1.0 + n * 0.002, atas, r * 0.94, r * 0.94, sisi, muka, 0.3), Adonan.cincin(dasar + atas * 0.86, atas, r * 1.12, r * 1.12, sisi, muka, 0.3)], [1.0, 1.0, 0.7], LILITAN, Rect2(0, 0.45, 0.6, 0.14), 0.0, false, true)
		return
	if jenis == "tinggi":
		a.pakai(Adonan.Sel.POLOS, Color(w.r * 0.42, w.g * 0.44, w.b * 0.24, w.a), 6.0)
		a.batang(dasar + atas * 0.97, dasar + atas + n * r * 0.95, [[0.0, r * 0.26], [0.55, r * 0.56], [1.0, r * 0.28]], 5, [0.6, 1.0, 1.0])
		return
	a.pakai(Adonan.Sel.POLOS, Color(0.3, 0.19, 0.1, 0.0), 6.0)
	a.batang(dasar + atas * 0.98, dasar + atas + n * 0.03, [[0.0, r * 0.26], [1.0, r * 0.32]], 4, [0.8, 1.0])


## Botol yang dilempar: dipegang di lehernya, badannya ke arah -y. Isinya sedikit menyala.
static func _botol_lempar() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_botol(a, Vector3(0, -0.3, 0), Vector3(0, 0.36, 0), 0.075, "labu", Color(1.0, 1.0, 0.75, 0.45))
	a.pakai(Adonan.Sel.POLOS, Color(0.55, 0.42, 0.26, 0.0), 6.0)
	a.batang(Vector3(0, 0.03, 0), Vector3(0, -0.1, 0), [[0.0, 0.02], [1.0, 0.027]], 5, [1.0, 0.8])
	return a.jadi()


static func _rak(i: int, s: float, luar: bool) -> Vector3:
	var r: Array = RAK[i]
	return Vector3(float(r[0]) * s, float(r[3 if luar else 1]), float(r[4 if luar else 2]))


## Bilah kayu dari titik ke titik.
static func _bilah(a: Adonan, p: Vector3, q: Vector3, lebar: float, tebal: float, muka: Vector3, geser: float = 0.0) -> void:
	var x: Vector3 = (q - p).normalized()
	var z: Vector3 = (muka - x * muka.dot(x)).normalized()
	_papan(a, (p + q) * 0.5, Vector3((q - p).length(), lebar, tebal), Basis(x, z.cross(x), z), geser)


static func _beban() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Isi gelap di balik bilah: dinding samping, alas, dan punggung lemari depan.
	a.pakai(Adonan.Sel.PANEL, Color(0.42, 0.36, 0.32, 0.0), 2.6)
	for i: int in 3:
		for s: float in [-1.0, 1.0]:
			a.segiempat(_rak(i, s * 0.94, false), _rak(i, s * 0.94, true), _rak(i + 1, s * 0.94, true), _rak(i + 1, s * 0.94, false), Vector3(s, 0, 0))
		a.segiempat(_rak(i, 1, false), _rak(i, -1, false), _rak(i + 1, -1, false), _rak(i + 1, 1, false), Vector3(0, -0.4, -1))
	a.segiempat(_rak(0, 1, false), _rak(0, -1, false), _rak(0, -1, true), _rak(0, 1, true), Vector3.DOWN)
	a.segiempat(_rak(3, 1, false), _rak(3, -1, false), _rak(3, -1, true) - Vector3(0, 0, 0.2), _rak(3, 1, true) - Vector3(0, 0, 0.2), Vector3.FORWARD)
	# Empat batang utama yang melengkung dari paha sampai di atas kepala.
	a.warna = KAYU
	for n: int in 4:
		var s: float = -1.0 if n % 2 == 0 else 1.0
		var t: Array[Vector3] = []
		for i: int in 5:
			t.append(_rak(i, s, n > 1) + Vector3(0.006 * sin(float(i * 3 + n)), 0, 0))
		_pipa(a, t, [0.019, 0.021, 0.022, 0.021, 0.019], 4, [0.6, 0.8, 0.9, 1.0, 1.0], BADAN, Rect2(0, 0.54 + 0.06 * float(n), 1, 0.12), 1.6, true, true, Vector3.RIGHT)
	# Mulut rak: dua tiang yang tidak sama tinggi, tiga ambang, dan satu rak.
	_bilah(a, Vector3(-0.45, 0.47, -0.665), Vector3(-0.47, 1.25, -0.645), 0.05, 0.036, Vector3.FORWARD, 0.1)
	_bilah(a, Vector3(0.45, 0.48, -0.665), Vector3(0.475, 1.34, -0.63), 0.05, 0.036, Vector3.FORWARD, 0.5)
	_bilah(a, Vector3(-0.49, 0.525, -0.68), Vector3(0.49, 0.54, -0.68), 0.058, 0.03, Vector3.FORWARD, 0.2)
	_bilah(a, Vector3(-0.485, 0.87, -0.67), Vector3(0.485, 0.852, -0.67), 0.036, 0.026, Vector3.FORWARD, 0.7)
	_bilah(a, Vector3(-0.52, 1.18, -0.665), Vector3(0.53, 1.2, -0.655), 0.055, 0.032, Vector3.FORWARD, 0.4)
	_papan(a, Vector3(0, 0.525, -0.5), Vector3(0.86, 0.02, 0.34), Basis.IDENTITY, 0.4)
	_papan(a, Vector3(0, 0.853, -0.355), Vector3(0.84, 0.018, 0.6), Basis.IDENTITY, 0.8)
	for s: float in [-1.0, 1.0]:
		_bilah(a, Vector3(0.41 * s, 0.84, -0.6), Vector3(0.4 * s, 0.57, -0.36), 0.032, 0.018, Vector3(s, 0, 0), 0.4)
	# Rusuk dan silang di kedua sisi.
	for s: float in [-1.0, 1.0]:
		var sisi: Vector3 = Vector3(s, 0, 0)
		for i: int in 3:
			_bilah(a, _rak(i, s * 1.02, false), _rak(i, s * 1.02, true), 0.045, 0.022, sisi, 0.3 * float(i))
			_bilah(a, _rak(i, s, i % 2 == 0), _rak(i + 1, s, i % 2 == 1), 0.034, 0.014, sisi, 0.2 + 0.3 * float(i))
		_bilah(a, _rak(3, s * 1.02, false), _rak(3, s * 1.02, true), 0.045, 0.022, sisi, 0.9)
	# Papan luar mengikuti lengkung, lebih gelap dan dingin daripada rangkanya.
	a.warna = Color(0.44, 0.41, 0.43, 0.0)
	for n: int in 5:
		var ujung: float = [0.0, 0.05, -0.02, 0.03, -0.04][n]
		var terang: float = [1.0, 0.74, 0.9, 0.68, 0.96][n]
		var panjang: float = float(n) * 0.37
		for i: int in 4:
			var t: Array[Vector3] = []
			for r: int in [i, i + 1]:
				for k: int in 2:
					var x: float = lerpf(-0.98, 0.98, (float(n) + (0.035 if k == 0 else 0.965)) / 5.0)
					var o: Vector3 = Vector3(0, [0.0, 0.1, 0.5, 0.8, 0.95][r], [1.0, 1.0, 0.85, 0.6, 0.3][r])
					t.append(_rak(r, x, true) + o * (0.016 + 0.007 * sin(float(n) * 2.6)) + Vector3(0, ujung if r == 0 else 0.0, 0))
			var maju: float = (t[2] - t[0]).length() * 1.1
			var v: float = 0.56 + 0.075 * float(n)
			a.uv_khusus = _dari_peta({t[0]: Vector3(panjang, v, BADAN), t[1]: Vector3(panjang, v + 0.09, BADAN), t[2]: Vector3(panjang + maju, v, BADAN), t[3]: Vector3(panjang + maju, v + 0.09, BADAN)}, BADAN)
			panjang += maju
			var luar: Vector3 = Vector3(0, [0.05, 0.3, 0.65, 0.9][i], [1.0, 0.9, 0.7, 0.45][i])
			var g0: Color = _terang(a.warna, terang * [0.6, 0.85, 1.0, 1.05][i])
			var g1: Color = _terang(a.warna, terang * [0.85, 1.0, 1.05, 1.1][i])
			a.segiempat(t[0], t[1], t[3], t[2], luar, g0, g0, g1, g1)
			g0 = _terang(g0, 0.4)
			a.segiempat(t[0], t[1], t[3], t[2], -luar, g0, g0, g0, g0)
			a.uv_khusus = Callable()
	# Dua palang yang memaku kelima bilah itu, dengan kepala pakunya.
	for i: int in [1, 2]:
		var naik: Vector3 = Vector3(0, 0.05 if i == 1 else 0.02, 0.03 if i == 1 else 0.026)
		_bilah(a, _rak(i, -1.02, true) + naik, _rak(i, 1.02, true) + naik, 0.06, 0.02, Vector3(0, 0.3 * float(i), 1.0), 0.5 * float(i))
		a.pakai(Adonan.Sel.POLOS, BESI, 4.0)
		for n: int in 5:
			a.balok(_rak(i, lerpf(-0.8, 0.8, float(n) / 4.0), true) + naik + Vector3(0, 0.004 * float(i), 0.012), Vector3(0.016, 0.016, 0.012))
		a.warna = Color(0.62, 0.53, 0.46, 0.0)
	_isi_rak(a)
	var b: Adonan = Adonan.new()
	b.tempel(a.jadi(), Transform3D(_rebah(), Vector3.ZERO))
	return b.jadi()


## Botol, tutup peti, gulungan kanvas, tali, dan selang. Letaknya dalam ruang rak yang tegak.
static func _isi_rak(a: Adonan) -> void:
	var kaca: Color = Color(1.0, 1.0, 0.92, 0.14)
	var depan: Vector3 = Vector3.FORWARD
	_botol(a, Vector3(-0.335, 0.536, -0.55), Vector3(-0.012, 0.245, 0.0), 0.072, "tinggi", kaca, 6, depan)
	_botol(a, Vector3(-0.13, 0.536, -0.545), Vector3(0.0, 0.26, 0.0), 0.095, "stoples", Color(1.0, 1.0, 0.95, 0.2), 6, depan)
	_botol(a, Vector3(0.09, 0.536, -0.54), Vector3(0.012, 0.285, 0.0), 0.088, "labu", kaca, 6, depan)
	_botol(a, Vector3(0.305, 0.536, -0.545), Vector3(0.0, 0.245, 0.0), 0.09, "stoples", Color(0.95, 1.0, 0.8, 0.26), 6, depan)
	_botol(a, Vector3(-0.3, 0.864, -0.55), Vector3(0.02, 0.27, 0.0), 0.075, "labu", kaca, 6, depan)
	_botol(a, Vector3(-0.09, 0.864, -0.54), Vector3(-0.012, 0.23, 0.0), 0.062, "kotak", Color(0.75, 0.7, 0.5, 0.06), 4, depan)
	_botol(a, Vector3(0.08, 0.864, -0.56), Vector3(0.02, 0.2, 0.0), 0.05, "tinggi", kaca, 5, depan)
	_botol(a, Vector3(0.29, 0.864, -0.55), Vector3(-0.01, 0.24, 0.0), 0.078, "tinggi", Color(0.9, 0.8, 0.6, 0.1), 6, depan)
	# Tutup peti melengkung yang diikat di punggung rak.
	var miring: Basis = Basis(Vector3.RIGHT, -0.46) * Basis(Vector3.BACK, 0.09)
	for bagian: Array in [[0.0, 0.6, 0.0, 0.03], [0.19, 0.055, 0.012, 0.022], [-0.19, 0.055, 0.012, 0.022]]:
		var luar: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		var dalam: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		var kayu: bool = float(bagian[1]) > 0.1
		for k: int in 5:
			var u: float = float(k) / 2.0 - 1.0
			for i: int in 2:
				var p: Vector3 = Vector3(0.0, 0.5, 0.285) + miring * Vector3(u * 0.26, float(bagian[0]) + float(bagian[1]) * (0.5 if i == 0 else -0.5), 0.1 * (1.0 - u * u) + float(bagian[2]))
				luar[i].append(p + miring * Vector3(u * 0.012, 0, float(bagian[3])))
				dalam[i].append(p)
		a.warna = Color(0.62, 0.38, 0.33, 0.0) if kayu else Color(0.17, 0.17, 0.2, 0.0)
		_lembaran(a, luar, dalam, [1.0, 0.75], BADAN if kayu else Adonan.Sel.POLOS, Rect2(0, 0.51, 1, 0.48) if kayu else PENUH, [0.85, 1.0, 0.92, 1.0, 0.85], false)
	# Gulungan kanvas di atas mulut rak.
	a.warna = Color(0.74, 0.7, 0.6, 0.0)
	_pipa(a, [Vector3(-0.4, 1.19, -0.42), Vector3(-0.36, 1.2, -0.42), Vector3(-0.05, 1.215, -0.4), Vector3(0.24, 1.2, -0.42), Vector3(0.28, 1.195, -0.42)], [0.045, 0.08, 0.07, 0.082, 0.04], 6, [0.6, 1.0, 0.85, 1.0, 0.6], BARANG, K_LINEN, 0.0, false, true, Vector3.UP)
	a.pakai(Adonan.Sel.POLOS, TALI, 6.0)
	for t: Array in [
		[Vector3(-0.2, 1.2, -0.66), Vector3(-0.2, 1.3, -0.42), Vector3(-0.21, 1.1, -0.26)], [Vector3(0.1, 1.2, -0.66), Vector3(0.1, 1.3, -0.42), Vector3(0.1, 1.1, -0.26)],
		[Vector3(-0.35, 0.72, 0.13), Vector3(-0.02, 0.56, 0.42), Vector3(0.28, 0.24, 0.35)], [Vector3(0.36, 0.72, 0.13), Vector3(0.02, 0.48, 0.44), Vector3(-0.28, 0.24, 0.35)],
		[Vector3(-0.47, 0.7, -0.69), Vector3(0.0, 0.655, -0.69), Vector3(0.47, 0.69, -0.69)]]:
		var tt: Array[Vector3] = []
		tt.assign(t)
		_pipa(a, tt, [0.0095], 4, [0.85, 1.0, 0.85], Adonan.Sel.POLOS, PENUH, 6.0, false, false)
	# Simpul tali di sudut mulut rak.
	for p: Vector3 in [Vector3(-0.455, 0.53, -0.67), Vector3(0.455, 0.535, -0.67), Vector3(-0.468, 1.18, -0.655), Vector3(0.468, 1.2, -0.65)]:
		a.balok(p, Vector3(0.07, 0.075, 0.062), Basis(Vector3.BACK, 0.7 * signf(p.x)))
	# Selang naik di samping kepala dan menancap di stoples kanan.
	a.warna = Color(0.86, 0.5, 0.52, 0.0)
	_pipa(a, [Vector3(0.08, 0.17, -0.4), Vector3(0.185, 0.17, -0.5), Vector3(0.27, 0.34, -0.66), Vector3(0.315, 0.6, -0.755), Vector3(0.315, 0.8, -0.72), Vector3(0.305, 0.815, -0.58)], [0.026, 0.028, 0.028, 0.028, 0.027, 0.026], 6, [0.6, 0.9, 1.0, 1.0, 1.0, 0.8], CELEMEK, K_SELANG, 7.0, false, false)


## Barang kecil yang berayun dari sisi rak.
static func _gantungan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	if s < 0.0:
		a.pakai(Adonan.Sel.POLOS, _terang(TALI, 0.7), 6.0)
		_pipa(a, [Vector3(0, 0.02, 0), Vector3(0.004, -0.14, 0)], [0.008], 4, [0.8, 1.0], Adonan.Sel.POLOS, PENUH, 6.0, false, false)
		_botol(a, Vector3(0.006, -0.38, 0), Vector3(0, 0.24, 0), 0.056, "labu", Color(1.0, 1.0, 0.9, 0.12), 6, Vector3.FORWARD)
		return a.jadi()
	a.pakai(Adonan.Sel.POLOS, Color(0.24, 0.24, 0.28, 0.0), 5.0)
	# Sendok tuang dan tulang lengan.
	a.batang(Vector3(0.0, 0.02, 0), Vector3(0.012, -0.3, 0), [[0.0, 0.008], [1.0, 0.009]], 4, [0.8, 1.0])
	a.batang(Vector3(0.012, -0.28, 0), Vector3(0.014, -0.36, 0), [[0.0, 0.05], [0.6, 0.046], [1.0, 0.026]], 6, [0.6, 1.0, 0.8])
	a.pakai(Adonan.Sel.TULANG, Color(0.62, 0.56, 0.46, 0.0), 4.0)
	a.batang(Vector3(-0.03, -0.02, 0.02), Vector3(-0.05, -0.27, 0.03), [[0.0, 0.02], [0.14, 0.01], [0.86, 0.01], [1.0, 0.022]], 4, [1.0, 0.8, 0.9, 1.0])
	return a.jadi()


## Tongkat bengkok. Titik nol di genggaman; dibuat tegak lalu diputar mengikuti tangan.
static func _tongkat() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.warna = Color(0.8, 0.68, 0.58, 0.0)
	_pipa(a, [Vector3(0.0, -0.9, 0.03), Vector3(0.022, -0.45, -0.014), Vector3(-0.004, 0.0, 0.0), Vector3(0.026, 0.24, 0.02), Vector3(-0.016, 0.5, -0.004), Vector3(-0.03, 0.65, -0.06), Vector3(-0.046, 0.68, -0.16), Vector3(-0.05, 0.62, -0.25)], [0.014, 0.019, 0.02, 0.023, 0.027, 0.024, 0.02, 0.012], 5, [0.5, 0.7, 0.9, 1.0, 1.0, 1.0, 1.0, 0.9], BADAN, Rect2(0, 0.76, 1, 0.13), 1.7, true, true, Vector3.FORWARD)
	# Mata kayu dan besi ujung.
	a.pakai(Adonan.Sel.POLOS, Color(0.24, 0.24, 0.27, 0.0), 5.0)
	a.batang(Vector3(0.001, -0.86, 0.027), Vector3(0.0, -0.95, 0.034), [[0.0, 0.021], [1.0, 0.012]], 5, [1.0, 0.7])
	a.pakai(Adonan.Sel.POLOS, TALI, 7.0)
	a.batang(Vector3(0.014, 0.15, 0.013), Vector3(0.002, 0.05, 0.004), [[0.0, 0.027], [1.0, 0.029]], 5, [0.8, 1.0, 0.7])
	var b: Adonan = Adonan.new()
	b.tempel(a.jadi(), Transform3D(_arah_tongkat(), Vector3.ZERO))
	return b.jadi()


## Lentera emas. Titik nol di kait, badannya tergantung ke bawah.
static func _lentera() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Rantai dari kait tongkat.
	a.pakai(Adonan.Sel.POLOS, Color(0.24, 0.2, 0.15, 0.0), 5.0)
	for i: int in 7:
		var y: float = RANTAI + 0.012 - float(i) * 0.046
		a.balok(Vector3(0, y - 0.024, 0), Vector3(0.022, 0.05, 0.009) if i % 2 == 0 else Vector3(0.009, 0.05, 0.022))
	a.pakai(Adonan.Sel.POLOS, EMAS, 5.0)
	# Gagang ring.
	var t: Array[Vector3] = []
	for k: int in 7:
		var s: float = TAU * float(k % 6) / 6.0
		t.append(Vector3(cos(s) * 0.034, -0.032 + sin(s) * 0.038, 0))
	_pipa(a, t, [0.008], 4, [1.0], Adonan.Sel.POLOS, PENUH, 6.0, false, false, Vector3.BACK)
	# Cerobong bergelang di atas atap berkubah.
	var emas: Callable = func(y: float, r: float) -> PackedVector3Array:
		return Adonan.cincin(Vector3(0, y, 0), Vector3.UP, r, r, 6, Vector3.FORWARD, PI / 6.0)
	a.sambung([emas.call(-0.06, 0.026), emas.call(-0.078, 0.036), emas.call(-0.09, 0.024), emas.call(-0.104, 0.038), emas.call(-0.12, 0.034), emas.call(-0.142, 0.082), emas.call(-0.182, 0.118), emas.call(-0.2, 0.13), emas.call(-0.212, 0.1)], [1.0, 1.0, 0.55, 1.0, 0.6, 1.0, 0.9, 1.0, 0.5])
	# Kaca enam sisi yang menyala.
	a.warna = Color(0.9, 0.78, 0.6, 0.8)
	var atas: PackedVector3Array = emas.call(-0.206, 0.106)
	var bawah: PackedVector3Array = emas.call(-0.4, 0.1)
	for k: int in 6:
		var l: int = (k + 1) % 6
		_petak(a, atas[k], atas[l], bawah[l], bawah[k], (atas[k] + atas[l]) * Vector3(1, 0, 1), BARANG, K_NYALA)
		# Lubang asap di kubah.
		var p: Vector3 = (emas.call(-0.166, 0.106)[k] + emas.call(-0.166, 0.106)[l]) * 0.5
		var o: Vector3 = Vector3(p.x, 0.07, p.z).normalized()
		var x: Vector3 = o.cross(Vector3.UP).normalized() * 0.012
		var y: Vector3 = x.cross(o).normalized() * 0.012
		_petak(a, p + y + o * 0.004, p + x + o * 0.004, p - y + o * 0.004, p - x + o * 0.004, o, BARANG, Rect2(0.2, 0.7, 0.1, 0.1))
	# Tiang sudut dan alas.
	a.pakai(Adonan.Sel.POLOS, EMAS, 5.0)
	for k: int in 6:
		a.batang(atas[k] * Vector3(1.02, 1, 1.02), bawah[k] * Vector3(1.03, 1, 1.03), [[0.0, 0.009], [1.0, 0.009]], 3, [1.0, 0.9])
	a.sambung([emas.call(-0.394, 0.108), emas.call(-0.408, 0.124), emas.call(-0.428, 0.112), emas.call(-0.446, 0.05)], [0.9, 1.0, 0.85, 0.5])
	var b: Adonan = Adonan.new()
	b.tempel(a.jadi(), Transform3D(Basis.IDENTITY, Vector3(0, -RANTAI, 0)))
	return b.jadi()


static func _petak(a: Adonan, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, luar: Vector3, nomor: int, kotak: Rect2) -> void:
	var peta: Dictionary = {}
	var uv: Array[Vector2] = [Vector2(0.02, 0.02), Vector2(0.98, 0.02), Vector2(0.98, 0.98), Vector2(0.02, 0.98)]
	var p: Array[Vector3] = [p0, p1, p2, p3]
	for i: int in 4:
		peta[p[i]] = Vector3(kotak.position.x + kotak.size.x * uv[i].x, kotak.position.y + kotak.size.y * uv[i].y, float(nomor))
	a.uv_khusus = _dari_peta(peta, nomor)
	a.segiempat(p0, p1, p2, p3, luar)
	a.uv_khusus = Callable()


# --- Gerak ----------------------------------------------------------------------------

static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"datang":
			return _datang(u, t)
		"lempar":
			return _lempar(u, t)
		"dorong":
			return _dorong(u, t)
		"limbung":
			return _limbung(t)
	return _jalan(u, t)


## Letak satu kaki: x jinjit, y tinggi, z maju. Selama menapak bergeser rata ke belakang.
static func _langkah(fase: float) -> Vector3:
	var u: float = fposmod(fase, 1.0)
	if u < 0.6:
		var a: float = u / 0.6
		return Vector3(maxf(0.0, a - 0.75) * 110.0, 0.1 + maxf(0.0, a - 0.75) * 0.12, lerpf(0.2, -0.2, a))
	var b: float = (u - 0.6) / 0.4
	return Vector3(lerpf(27.0, -10.0, b), 0.1 + 0.03 * (1.0 - b) + sin(b * PI) * 0.085, lerpf(-0.2, 0.2, smoothstep(0.0, 1.0, b)))


static func _jalan(fase: float, t: float) -> Array[Vector3]:
	# Berat dan pendek: badan jatuh ke kaki yang menapak, rak menyusul dari belakang.
	var s: float = sin(fase * TAU)
	var k: float = cos(fase * TAU)
	var ka: Vector3 = _langkah(fase)
	var ki: Vector3 = _langkah(fase + 0.5)
	return Rangka.tulis({
		"pinggul": Vector3(s * 0.035, -0.04 - absf(k) * 0.03, 0.0), "pinggul_r": Vector3(12, k * 11.0, -s * 7.0), "badan": Vector3(30.0 + absf(k) * 4.0, -k * 12.0, s * 8.0 - 3.0), "kepala": Vector3(-42, -k * 2.0 + sin(t * 0.8) * 5.0, 6.0 - s * 6.0),
		"ka": Vector3(0.13, -0.29, 0.36 - k * 0.06), "ki": Vector3(-0.36, 0.0 + absf(k) * 0.015, 0.24), "bilah": Vector3(0.12, -0.72, 0.7),
		"kaki_ka": Vector3(0.18, ka.y, ka.z), "kaki_ki": Vector3(-0.18, ki.y, ki.z), "telapak": Vector3(ka.x, ki.x, 0)})


static func _lempar(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0.1, -0.2, -0.16), "pinggul_r": Vector3(-2, -30, -8), "badan": Vector3(4, -40, -14), "kepala": Vector3(-12, 62, 16),
		"ka": Vector3(0.5, 0.24, -0.1), "ki": Vector3(-0.5, -0.04, 0.08), "bilah": Vector3(0.35, 0.95, -0.3),
		"kaki_ka": Vector3(0.3, 0.1, -0.34), "kaki_ki": Vector3(-0.2, 0.24, 0.42), "telapak": Vector3(4, -18, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.5, Rangka.tulis({
		"pinggul": Vector3(0.03, -0.1, -0.04), "pinggul_r": Vector3(4, -18, 0), "badan": Vector3(18, -32, -4), "kepala": Vector3(-18, 44, 4),
		"ka": Vector3(0.3, 0.04, -0.3), "ki": Vector3(-0.4, -0.08, 0.14), "bilah": Vector3(0.5, 0.4, -0.7),
		"kaki_ka": Vector3(0.19, 0.1, -0.22), "kaki_ki": Vector3(-0.15, 0.1, 0.2)})], [0.85, siap], [1.0, siap], [1.15, Rangka.tulis({
		"pinggul": Vector3(0.0, -0.17, 0.18), "pinggul_r": Vector3(18, 16, 0), "badan": Vector3(30, 22, 6), "kepala": Vector3(-36, -26, 0),
		"ka": Vector3(0.08, 0.2, 0.52), "ki": Vector3(-0.44, -0.02, -0.06), "bilah": Vector3(0.0, 0.5, 1.0),
		"kaki_ka": Vector3(0.2, 0.16, -0.5), "kaki_ki": Vector3(-0.18, 0.1, 0.46), "telapak": Vector3(46, 0, 0)})], [1.6, Rangka.tulis({
		"pinggul": Vector3(-0.02, -0.17, 0.16), "pinggul_r": Vector3(22, 30, 0), "badan": Vector3(44, 34, 6), "kepala": Vector3(-46, -44, 0),
		"ka": Vector3(-0.2, -0.16, 0.42), "ki": Vector3(-0.3, 0.06, 0.1), "bilah": Vector3(-0.5, -0.3, 0.8),
		"kaki_ka": Vector3(0.16, 0.16, -0.36), "kaki_ki": Vector3(-0.15, 0.1, 0.36), "telapak": Vector3(48, 0, 0)})], [2.1, Rangka.tulis({
		"pinggul": Vector3(-0.02, -0.16, 0.13), "pinggul_r": Vector3(20, 24, 0), "badan": Vector3(42, 28, 6), "kepala": Vector3(-44, -36, 0),
		"ka": Vector3(-0.16, -0.24, 0.38), "ki": Vector3(-0.26, 0.08, 0.16), "bilah": Vector3(-0.4, -0.5, 0.7),
		"kaki_ka": Vector3(0.16, 0.14, -0.34), "kaki_ki": Vector3(-0.15, 0.1, 0.34), "telapak": Vector3(42, 0, 0)})], [3.0, _jalan(0.0, t)]], u)


static func _dorong(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(-0.04, -0.12, -0.08), "pinggul_r": Vector3(8, 34, 5), "badan": Vector3(24, 46, 8), "kepala": Vector3(-24, -66, 0),
		"ka": Vector3(0.1, -0.2, 0.34), "ki": Vector3(-0.38, -0.12, 0.12), "bilah": Vector3(0.1, -0.9, 0.3),
		"kaki_ka": Vector3(0.18, 0.1, 0.18), "kaki_ki": Vector3(-0.2, 0.1, -0.24)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.85, siap], [1.0, siap], [1.3, Rangka.tulis({
		"pinggul": Vector3(0.0, -0.13, 0.12), "pinggul_r": Vector3(14, 0, 0), "badan": Vector3(30, -6, 0), "kepala": Vector3(-34, 8, 0),
		"ka": Vector3(0.3, -0.24, 0.0), "ki": Vector3(-0.06, -0.1, 0.5), "bilah": Vector3(0.6, -0.7, -0.2),
		"kaki_ka": Vector3(0.18, 0.12, -0.2), "kaki_ki": Vector3(-0.16, 0.1, 0.36), "telapak": Vector3(20, 0, 0)})], [1.7, Rangka.tulis({
		"pinggul": Vector3(0.03, -0.14, 0.12), "pinggul_r": Vector3(14, -30, 0), "badan": Vector3(28, -46, -4), "kepala": Vector3(-30, 66, 0),
		"ka": Vector3(0.32, -0.2, -0.16), "ki": Vector3(0.08, -0.12, 0.46), "bilah": Vector3(0.7, -0.6, -0.3),
		"kaki_ka": Vector3(0.18, 0.13, -0.26), "kaki_ki": Vector3(-0.16, 0.1, 0.34), "telapak": Vector3(30, 0, 0)})], [2.2, Rangka.tulis({
		"pinggul": Vector3(0.03, -0.13, 0.1), "pinggul_r": Vector3(13, -26, 0), "badan": Vector3(30, -40, -4), "kepala": Vector3(-32, 58, 0),
		"ka": Vector3(0.28, -0.24, -0.06), "ki": Vector3(0.05, -0.08, 0.44), "bilah": Vector3(0.6, -0.7, 0.0),
		"kaki_ka": Vector3(0.18, 0.12, -0.24), "kaki_ki": Vector3(-0.16, 0.1, 0.32), "telapak": Vector3(24, 0, 0)})], [3.0, _jalan(0.0, t)]], u)


static func _limbung(t: float) -> Array[Vector3]:
	# Rak menariknya ke samping; ia bertahan dengan lutut menekuk dan lengan terbuka.
	var a: float = sin(t * 4.6)
	var b: float = sin(t * 3.1 + 0.6)
	return Rangka.tulis({
		"pinggul": Vector3(b * 0.05, -0.27 + a * 0.015, -0.12), "pinggul_r": Vector3(6, b * 9.0 - 10.0, a * 5.0 + 8.0), "badan": Vector3(20.0 + a * 6.0, b * 12.0, 18.0 + a * 9.0), "kepala": Vector3(-34.0 + a * 8.0, 10, 24.0 + 12.0 * b), "lain": Vector3.ZERO,
		"ka": Vector3(0.42, 0.1 + a * 0.05, 0.1), "ki": Vector3(-0.38, -0.04 - a * 0.05, 0.22), "bilah": Vector3(0.8, 0.5, 0.2),
		"kaki_ka": Vector3(0.3, 0.1, 0.2), "kaki_ki": Vector3(-0.26, 0.13, -0.3), "telapak": Vector3(-8, 34, 0)})


static func _datang(u: float, t: float) -> Array[Vector3]:
	# Mula-mula hanya tumpukan barang di lantai, lalu lenteranya terangkat dan ia berdiri.
	var tumpuk: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.44, -0.05), "pinggul_r": Vector3(18, 0, 0), "badan": Vector3(44, 0, 0), "kepala": Vector3(26, 0, 14),
		"ka": Vector3(0.0, -0.2, 0.34), "ki": Vector3(-0.1, 0.0, 0.4), "bilah": Vector3(0.6, -0.4, 0.5),
		"kaki_ka": Vector3(0.2, 0.1, 0.06), "kaki_ki": Vector3(-0.2, 0.1, 0.14), "telapak": Vector3(20, 10, 0)})
	var bangun: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0.05, -0.36, -0.02), "pinggul_r": Vector3(10, 10, -8), "badan": Vector3(28, 8, -10), "kepala": Vector3(-46, -14, 18),
		"ka": Vector3(0.16, -0.36, 0.26), "ki": Vector3(-0.4, 0.12, 0.3), "bilah": Vector3(0.3, -0.8, 0.4),
		"kaki_ka": Vector3(0.2, 0.16, -0.42), "kaki_ki": Vector3(-0.2, 0.1, 0.32), "telapak": Vector3(62, 0, 0)})
	return Gerak.deret([[0.0, tumpuk], [0.25, tumpuk], [0.6, bangun], [1.0, _jalan(0.0, t)]], u)
