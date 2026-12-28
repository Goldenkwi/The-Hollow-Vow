extends RefCounted
## Juru Bendera: kerangka pajangan yang kakinya dibaut ke kayu, dan sudah begitu lama
## berdiri di sana sampai mengira dirinya penjaga. Bentuk tulangnya sama dengan kerangka
## pemain, hanya lebih tua, lebih kuning, retak, dan disambung kawat kuningan. Ia lelah:
## beratnya di kaki kanan, bersandar ke tiang. Sepatu besi dan kaki tiangnya diam di lantai,
## tetapi tiangnya ikut miring bila ia bergantung di situ.
##
## Tangan kanannya selalu menggenggam tiang panji. Tangan kirinya bertumpu di pedang milik
## pemain (potongan "titipan"), yang disembunyikan cerita setelah pedangnya diserahkan.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")
const Tulang := preload("res://versi/3d-kota-bedah/scripts/view/tulang.gd")
## Hanya dipakai alat gambarnya: tiga, empat, kali, dan lembaran.
const Daging := preload("res://versi/3d-kota-bedah/scripts/view/tokoh/daging.gd")

## Sama dengan kerangka pemain, karena potongan tulangnya juga sama.
const UKURAN: Dictionary = {
	"tinggi_panggul": 0.93, "paha_x": 0.095, "paha_y": -0.03, "paha": 0.42, "betis": 0.41, "mata_kaki": 0.075,
	"pinggang": 0.10, "bahu_x": 0.185, "bahu_y": 0.372, "leher": Vector3(0.0, 0.535, -0.012), "lengan": 0.29, "hasta": 0.25, "genggam": 0.075,
}
## Badannya 1,7 m. Angka ini ikut menghitung panjinya, supaya masuk ke foto periksa.
const TINGGI: float = 2.4
const NYALA: float = 1.0
const PANJANG_SENJATA: float = 0.5
const PAPAN: Array = [["diam", 0.0, 180.0], ["bicara", 0.25, 196.0], ["beri", 0.2, 206.0], ["beri", 0.34, 216.0], ["beri", 0.62, 186.0], ["beri", 1.0, 226.0], ["diam_lepas", 0.0, 192.0], ["limbung", 0.0, 164.0]]

const S_SELEMPANG: int = 30
const S_GAMBAR: int = 47
## Semua warna beralpha 0 kecuali nyala lilin di matanya, karena NYALA 1.
const GADING: Color = Color(0.74, 0.67, 0.53, 0.0)
const TENGKORAK: Color = Color(0.8, 0.73, 0.59, 0.0)
const KUSAM: Color = Color(0.5, 0.42, 0.3, 0.0)
const ARANG: Color = Color(0.14, 0.11, 0.09, 0.0)
const HITAM: Color = Color(0.07, 0.05, 0.045, 0.0)
const KUNINGAN: Color = Color(0.74, 0.52, 0.2, 0.0)
const BESI: Color = Color(0.24, 0.23, 0.25, 0.0)
const KAYU: Color = Color(0.44, 0.3, 0.19, 0.0)
const KULIT: Color = Color(0.25, 0.16, 0.1, 0.0)
const KAIN: Color = Color(0.86, 0.74, 0.7, 0.0)
const PUDAR: Color = Color(0.8, 0.68, 0.6, 0.0)
const BENANG: Color = Color(0.92, 0.82, 0.6, 0.0)
const PERKAMEN: Color = Color(0.82, 0.74, 0.6, 0.0)
const LILIN: Color = Color(0.33, 0.045, 0.035, 0.12)
## Warna di sela tulang: debu dan jelaga yang tidak pernah dibersihkan.
const SELA: Color = Color(0.3, 0.19, 0.14, 0.0)

## Pinggul saat berdiri: bergeser ke tiang, dan sisi yang memikul berat lebih tinggi.
const PINGGUL: Vector3 = Vector3(0.05, -0.012, 0.0)
const PINGGUL_R: Vector3 = Vector3(2.0, 0.0, 6.5)
## Panjinya diputar sedikit ke arah penonton, supaya terbaca dari samping juga.
const PANJI_PUTAR: float = 0.42
## Kaki tiang di atas alas, dan titik yang digenggam tangan kanan.
const TIANG: Vector3 = Vector3(0.47, 0.0, -0.14)
const PEGANG: Vector3 = Vector3(0.47, 1.28, -0.14)
## Titik gagang pedang yang digenggam, di dalam ruang tangan kiri.
const GAGANG: Vector3 = Vector3(0.0, -0.072, 0.0)
## Letak genggamannya saat ujung pedangnya bertumpu di alas.
const TUMPU: Vector3 = Vector3(-0.34, 0.99, -0.26)
## Puntung lilin di rongga mata kiri, dihitung dari pusat kepala.
const MATA: Vector3 = Vector3(-0.0345, 0.005, -0.082)


static func buat() -> Dictionary:
	var asal: Dictionary = Tulang.buat()
	var isi: Dictionary = {}
	for nama: String in asal:
		if nama in ["pedang", "tangan_ka", "tangan_ki"]:
			continue
		var a: Adonan = Adonan.new()
		# Tengkoraknya sedikit lebih lebar, supaya wajahnya terbaca di bawah panji.
		a.tempel(asal[nama], Transform3D(Basis.from_scale(Vector3(1.07, 1.0, 1.0)) if nama in ["kepala", "rahang"] else Basis.IDENTITY, Vector3.ZERO), TENGKORAK if nama in ["kepala", "rahang"] else GADING)
		_usang(a, nama)
		var s: float = -1.0 if nama.ends_with("_ki") else 1.0
		match nama.get_slice("_", 0):
			"kepala":
				_muka(a)
			"rahang":
				_kawat_rahang(a)
			"dada":
				_kawat(a, Vector3(0, 0.475, 0.008), Vector3(0, 1, -0.2), 0.03, 0.034)
				for k: float in [-1.0, 1.0]:
					_kawat(a, Vector3(0.034 * k, 0.377, -0.08), Vector3(1, 0.1 * k, 0.3), 0.017, 0.017)
				_selempang(a)
				_pangkat(a, 1.0)
				_pangkat(a, -1.0)
				_lelehan_bahu(a)
			"lengan":
				_kawat(a, Vector3(-0.004 * s, -0.016, 0), Vector3(0.35 * s, 1, 0), 0.035, 0.034)
			"hasta":
				_kawat(a, Vector3(0, -0.014, 0.003), Vector3(0.1, 1, 0.25), 0.034, 0.029)
				_kawat(a, Vector3(0.002 * s, -0.238, 0), Vector3(-0.15, 1, 0), 0.031, 0.022)
			"paha":
				_kawat(a, Vector3(0, -0.024, 0), Vector3(-0.4 * s, 1, 0.1), 0.041, 0.038)
			"betis":
				_kawat(a, Vector3(0.004 * s, -0.02, 0), Vector3(0.12, 1, 0.1), 0.043, 0.039)
				_kawat(a, Vector3(0.006 * s, -0.385, 0.002), Vector3(-0.1, 1, 0.1), 0.039, 0.032)
		_besarkan(a, nama)
		isi[nama] = a.jadi()
	isi["tangan_ka"] = _tangan_tiang()
	isi["tangan_ki"] = _tangan_gagang()
	isi["panji"] = _panji()
	isi["kain"] = _kain_gantung()
	isi["lilin"] = _lilin()
	isi["label"] = _label()
	isi["ekor"] = _ekor()
	isi["sepatu"] = _sepatu()
	var p: Adonan = Adonan.new()
	# Pedangnya diputar supaya palangnya terlihat dari depan, dan berkilau sedikit.
	p.tempel(asal["pedang"], Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0.012, 0)), Color(1, 1, 1, 0.08))
	isi["titipan"] = p.jadi()
	return isi


static func gantung() -> Dictionary:
	return {
		"panji": {"pada": "akar", "di": TIANG, "condong": true}, "kain": {"pada": "panji", "di": palang(), "ikut": 1.0, "ayun": 0.35, "reaksi": [Vector3.ZERO, Vector3(0.0, 0.0, -0.3)]}, "sepatu": {"pada": "akar", "di": Vector3.ZERO},
		"titipan": {"pada": "tangan_ki", "di": GAGANG, "ikut": 0.0, "ayun": 0.5, "angkat": true},
		"lilin": {"pada": "kepala", "di": MATA * BESAR, "ikut": 1.0, "ayun": 0.0, "lampu": [Vector3(-0.05, 0.05, -0.2), Color("ffb060"), 0.16, 0.7]},
		"label": {"pada": "dada", "di": Vector3(-0.072, 0.118, -0.106), "ikut": 0.0, "ayun": 0.8},
		"ekor": {"pada": "dada", "di": Vector3(0.152, 0.02, -0.05), "ikut": 0.0, "ayun": 1.0},
	}


## Tengkorak lebih besar dan tulang panjang lebih tebal, supaya tidak putus di layar kasar.
const BESAR: float = 1.24


static func _besarkan(a: Adonan, nama: String) -> void:
	var k: Vector3 = Vector3.ONE
	if nama in ["kepala", "rahang"]:
		k = Vector3.ONE * BESAR
	elif nama.get_slice("_", 0) in ["lengan", "hasta", "paha", "betis"]:
		k = Vector3(1.2, 1.0, 1.2)
	elif nama.begins_with("telapak"):
		k = Vector3(1.22, 1.0, 1.2)
	for i: int in a._v.size():
		if nama == "kepala":
			# Rongga matanya dilebarkan, dan bagian dalamnya hitam penuh.
			for s: float in [-1.0, 1.0]:
				var d: Vector2 = Vector2(a._v[i].x - 0.036 * s, a._v[i].y - 0.011)
				if a._v[i].z < -0.04 and d.length() < 0.052:
					d *= 0.32 * (1.0 - smoothstep(0.022, 0.052, d.length()))
					a._v[i] += Vector3(d.x, d.y, 0.0)
		a._v[i] = a._v[i] * k
		if nama in ["kepala", "rahang"]:
			var w: Color = a._c[i]
			w.a = maxf(w.a, 0.16 * smoothstep(0.35, 0.8, w.r))
			a._c[i] = w


# --- Kerangka tua -----------------------------------------------------------------

## Menggelapkan sisi dalam rusuk dan bagian bawah tiap potongan, supaya tulangnya tidak
## menyatu menjadi satu bidang pucat.
static func _usang(a: Adonan, nama: String) -> void:
	var batas: Array = {"dada": [-0.05, 0.34], "panggul": [-0.12, 0.1], "kepala": [-0.06, 0.06], "rahang": [-0.1, 0.0]}.get(nama, [-0.42, 0.02])
	for i: int in a._v.size():
		var p: Vector3 = a._v[i]
		var g: float = 1.0 - smoothstep(float(batas[0]), float(batas[1]), p.y)
		var k: float = 0.5 * g
		if nama == "dada" and p.y < 0.4:
			# Rusuk: sisi yang menghadap ke tulang belakang.
			var o: Vector3 = Vector3(p.x, 0, p.z)
			if a._n[i].dot(o.normalized()) < -0.1 and o.length() > 0.045:
				k = 0.92
		var w: Color = a._c[i]
		var s: Color = w.lerp(Color(w.r * SELA.r, w.g * SELA.g, w.b * SELA.b, 0.0), k)
		a._c[i] = Color(s.r, s.g, s.b, w.a)


## Tanda pangkat kuningan berjumbai di bahu. Yang kiri separuh jumbainya sudah rontok.
static func _pangkat(a: Adonan, s: float) -> void:
	var c: Vector3 = Vector3(0.192 * s, 0.398, 0.0)
	var b: Basis = Basis(Vector3.BACK, -0.5 * s)
	# Tali bahunya: pita kain dari pangkal leher, menyusuri selangka, masuk ke bawah pelatnya.
	var pita: Array = []
	for k: Array in [[0.052, 0.424, 0.016], [0.1, 0.43, 0.014], [0.146, 0.425, 0.02], [0.18, 0.412, 0.026]]:
		pita.append([Vector3(float(k[0]) * s, k[1], -float(k[2])), Vector3(float(k[0]) * s, float(k[1]) + 0.006, 0.0), Vector3(float(k[0]) * s, k[1], k[2])])
	Daging.lembaran(a, pita, Vector3.UP, S_SELEMPANG, PUDAR, S_SELEMPANG, Daging.kali(PUDAR, 0.4), Rect2(0.515, 0.01, 0.47, 0.3))
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
	a.batang(Vector3(0.082 * s, 0.431, 0), Vector3(0.082 * s, 0.442, 0), [[0.0, 0.01], [1.0, 0.006]], 5, [0.7, 1.15])
	# Pelatnya cembung dan duduk di ujung bahu, tepinya menekuk ke bawah.
	a.warna = Daging.kali(KUNINGAN, 0.85)
	var cincin: Array[PackedVector3Array] = []
	for r: Array in [[-0.02, 0.066, 0.058], [-0.004, 0.069, 0.061], [0.006, 0.06, 0.053], [0.013, 0.047, 0.041]]:
		cincin.append(Adonan.cincin(c + b.y * float(r[0]), b.y, float(r[1]), float(r[2]), 9, b.z))
	a.sambung(cincin, [0.35, 0.95, 1.2, 0.5])
	# Bidang tengahnya kain merah tua dengan satu kancing.
	a.pakai(Adonan.Sel.TIRAI, Color(0.8, 0.5, 0.45, 0.0), 6.0)
	a.batang(c + b.y * 0.011, c + b.y * 0.021, [[0.0, 0.045, 0.039], [1.0, 0.032, 0.027]], 9, [0.7, 1.1])
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
	a.batang(c + b.y * 0.019, c + b.y * 0.031, [[0.0, 0.013], [0.6, 0.011], [1.0, 0.005]], 5, [0.6, 1.0, 1.2])
	# Jumbainya benang tipis dan rapat, jatuh lurus, tidak ada yang sama panjang.
	for i: int in 23:
		if s < 0.0 and i in [3, 4, 5, 9, 14, 15, 16, 20]:
			continue
		var g: float = PI * (float(i) / 22.0 - 0.5) * 1.55
		var u: Vector3 = Vector3(cos(g) * 0.064 * s, -0.016, sin(g) * 0.056)
		var atas: Vector3 = c + b * u
		var h: float = absf(sin(float(i) * 2.3 + s))
		var panjang: float = (0.062 + 0.03 * h) if s > 0.0 else (0.034 + 0.05 * h)
		a.pakai(Adonan.Sel.POLOS, [Color(0.36, 0.22, 0.08, 0.0), Color(0.55, 0.38, 0.16, 0.0), Color(0.46, 0.3, 0.12, 0.0)][i % 3], 1.0)
		a.batang(atas, atas + Vector3(0.008 * s + 0.004 * sin(float(i) * 1.9), -panjang, 0.004 * cos(float(i) * 2.9)), [[0.0, 0.0044], [0.85, 0.0052], [1.0, 0.0015]], 3, [0.6, 1.0, 0.7])


## Lilin di matanya sudah menetes bertahun-tahun: ke tulang dada, selangka, dan rusuk.
static func _lelehan_bahu(a: Adonan) -> void:
	a.pakai(Adonan.Sel.POLOS, LILIN, 2.0)
	for l: Array in [[Vector3(-0.045, 0.4, -0.094), 0.075, 0.017], [Vector3(-0.022, 0.392, -0.1), 0.12, 0.013], [Vector3(-0.07, 0.402, -0.082), 0.05, 0.014], [Vector3(0.004, 0.374, -0.105), 0.06, 0.011]]:
		var p: Vector3 = l[0]
		a.batang(p + Vector3(0, 0.012, 0.004), p - Vector3(0, float(l[1]), 0.004), [[0.0, float(l[2]) * 1.1, 0.009], [0.3, float(l[2]) * 0.8, 0.009], [0.8, float(l[2]) * 0.42, 0.007], [0.92, float(l[2]) * 0.6, 0.009], [1.0, 0.002, 0.002]], 5, [1.1, 1.0, 0.85, 1.2, 1.0])


## Sepatu besi: kakinya dibaut ke kayu, empat baut besar tiap kaki.
static func _sepatu() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	for s: float in [-1.0, 1.0]:
		var c: Vector3 = Vector3(0.125 * s, 0, -0.03)
		a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
		a.balok(c + Vector3(0, 0.008, 0), Vector3(0.19, 0.016, 0.34))
		for z: float in [-0.07, 0.07]:
			for x: float in [-0.075, 0.075]:
				a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
				a.balok(c + Vector3(x, 0.05, z), Vector3(0.022, 0.1, 0.05))
				a.pakai(Adonan.Sel.POLOS, Color(0.5, 0.38, 0.26, 0.0), 1.0)
				a.batang(c + Vector3(x * 1.32, 0.012, z * 1.9), c + Vector3(x * 1.32, 0.045, z * 1.9), [[0.0, 0.026], [1.0, 0.022]], 6, [0.7, 1.1])
			a.pakai(Adonan.Sel.POLOS, Color(0.34, 0.31, 0.32, 0.0), 1.0)
			a.balok(c + Vector3(0, 0.105, z), Vector3(0.172, 0.02, 0.05))
	return a.jadi()


## Lilitan kawat kuningan di sendi, dengan ujung yang dipuntir keluar.
static func _kawat(a: Adonan, pusat: Vector3, sumbu: Vector3, rx: float, rz: float) -> void:
	var y: Vector3 = sumbu.normalized()
	var x: Vector3 = (Vector3.BACK if absf(y.z) < 0.8 else Vector3.UP).cross(y).normalized()
	var z: Vector3 = y.cross(x)
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
	var c: Array[PackedVector3Array] = []
	for i: int in 8:
		var s: float = TAU * float(i) / 7.0
		var r: Vector3 = x * cos(s) * rx + z * sin(s) * rz
		c.append(Adonan.cincin(pusat + r + y * 0.004 * sin(s * 2.0), y.cross(r), 0.0036, 0.0036, 3, y))
	a.sambung(c, [], false)
	a.batang(pusat + z * -rz, pusat + z * -(rz + 0.017) + y * 0.012, [[0.0, 0.0042], [1.0, 0.0018]], 3)


## Garis retak yang menempel di permukaan tulang dan menipis di ujungnya.
static func _retak(a: Adonan, titik: Array, lebar: float, luar: Vector3) -> void:
	for i: int in titik.size() - 1:
		var p: Vector3 = titik[i]
		var q: Vector3 = titik[i + 1]
		var x: Vector3 = (q - p).cross(luar).normalized() * lebar
		var ujung: float = 0.2 if i == titik.size() - 2 else 1.0
		Daging.empat(a, [p - x, p + x, q + x * ujung, q - x * ujung], luar, [HITAM, HITAM, HITAM, HITAM], [Vector2(0.4, 0.4), Vector2(0.6, 0.4), Vector2(0.6, 0.6), Vector2(0.4, 0.6)], Adonan.Sel.POLOS)


## Retak di dahi kanan, satu gigi tanggal, dan bekas lilin di rongga mata kiri. Angkanya
## mengikuti titik wajah di tengkorak.gd, dikali 1,06.
static func _muka(a: Adonan) -> void:
	var jalur: Array = []
	for v: Vector3 in [Vector3(0.027, 0.061, -0.0925), Vector3(0.02, 0.08, -0.087), Vector3(0.024, 0.094, -0.0811), Vector3(0.014, 0.106, -0.076), Vector3(0.016, 0.127, -0.052)]:
		jalur.append(v * 1.06 + Vector3(0, 0.0008, -0.0022))
	_retak(a, jalur, 0.0026, Vector3(0, 0.25, -1))
	_retak(a, [jalur[2], Vector3(0.046, 0.099, -0.0646) * 1.06 + Vector3(0.0012, 0.0008, -0.002)], 0.0022, Vector3(0.5, 0.2, -0.8))
	# Jelaga di atas mata kiri, tempat lilinnya menyala bertahun-tahun. Titiknya mengikuti
	# tonjolan alis, karena bidang yang lurus akan terbenam di tengahnya.
	var j: Array[Vector3] = []
	for v: Vector3 in [Vector3(-0.018, 0.0379, -0.0887), Vector3(-0.03, 0.0425, -0.0905), Vector3(-0.043, 0.0374, -0.0813), Vector3(-0.042, 0.0519, -0.084), Vector3(-0.031, 0.058, -0.093), Vector3(-0.02, 0.0566, -0.0934), Vector3(-0.03, 0.082, -0.0846)]:
		j.append(v * 1.06 + Vector3(-0.0006, 0.0008, -0.0022))
	var uv: Array[Vector2] = [Vector2(0.1, 0.6), Vector2(0.4, 0.6), Vector2(0.4, 0.4), Vector2(0.1, 0.4)]
	Daging.empat(a, [j[0], j[1], j[4], j[5]], Vector3(-0.1, 0, -1), [ARANG, ARANG, KUSAM, KUSAM], uv, Adonan.Sel.TULANG)
	Daging.empat(a, [j[1], j[2], j[3], j[4]], Vector3(-0.4, 0, -1), [ARANG, ARANG, KUSAM, KUSAM], uv, Adonan.Sel.TULANG)
	for i: int in 2:
		Daging.tiga(a, [j[5 - i], j[4 - i], j[6]], Vector3(-0.3, 0.2, -1), [KUSAM, KUSAM, GADING], [Vector2(0.1, 0.4), Vector2(0.4, 0.4), Vector2(0.25, 0.1)], Adonan.Sel.TULANG)
	a.pakai(Adonan.Sel.POLOS, HITAM, 1.0)
	a.balok(Vector3(-0.0129, -0.0503, -0.1002), Vector3(0.0094, 0.0196, 0.0094), Basis(Vector3.UP, 0.354))
	# Lelehan lilin merah yang mengalir lewat tulang pipi sampai ke gigi, seperti air mata.
	a.pakai(Adonan.Sel.POLOS, LILIN, 2.0)
	a.batang(Vector3(-0.036, 0.01, -0.0915), Vector3(-0.035, -0.045, -0.0905), [[0.0, 0.0105], [0.4, 0.0085], [0.8, 0.0065], [0.92, 0.0088], [1.0, 0.003]], 5, [1.0, 1.0, 0.9, 1.3, 1.1])
	a.batang(Vector3(-0.05, 0.014, -0.0845), Vector3(-0.054, -0.026, -0.0805), [[0.0, 0.007], [0.6, 0.0042], [0.88, 0.006], [1.0, 0.002]], 5, [1.0, 0.9, 1.3, 1.1])
	a.batang(Vector3(-0.022, 0.006, -0.0935), Vector3(-0.021, -0.016, -0.0965), [[0.0, 0.006], [0.8, 0.0045], [1.0, 0.002]], 4)


## Rahangnya digantung dua kawat dari tulang pipi, seperti kerangka alat peraga.
static func _kawat_rahang(a: Adonan) -> void:
	for s: float in [-1.0, 1.0]:
		_kawat(a, Vector3(0.0495 * s, -0.0725, -0.03), Vector3(-0.22 * s, 0, 1), 0.0135, 0.022)
		a.batang(Vector3(0.0585 * s, -0.052, -0.026), Vector3(0.0745 * s, 0.014, -0.03), [[0.0, 0.0038], [0.5, 0.0032], [1.0, 0.0038]], 3)


## Jalur selempang: bahu kiri, turun menyilang dada, ke pinggul kanan, lalu naik di punggung.
const SELEMPANG: Array = [
	Vector3(-0.1, 0.418, 0.01), Vector3(-0.093, 0.374, -0.084), Vector3(-0.05, 0.29, -0.124), Vector3(0.012, 0.205, -0.14), Vector3(0.075, 0.125, -0.125), Vector3(0.132, 0.05, -0.07),
	Vector3(0.152, 0.018, -0.005), Vector3(0.13, 0.048, 0.064), Vector3(0.062, 0.135, 0.11), Vector3(-0.005, 0.24, 0.13), Vector3(-0.062, 0.335, 0.117), Vector3(-0.098, 0.395, 0.068)]


## Selempangnya bertumpu di rusuk: tiap titik ditarik ke tulang terluar di dekatnya.
static func _jalur_selempang(a: Adonan) -> Array[Vector3]:
	var isi: Array[Vector3] = []
	var n: int = SELEMPANG.size()
	for i: int in n * 2:
		var j: int = i / 2
		var p: Vector3 = SELEMPANG[j]
		if i % 2:
			p = p.cubic_interpolate(SELEMPANG[(j + 1) % n], SELEMPANG[(j + n - 1) % n], SELEMPANG[(j + 2) % n], 0.5)
		var d: Vector2 = Vector2(p.x, p.z)
		if p.y < 0.385 and d.length() > 0.03:
			var jauh: float = 0.0
			for v: Vector3 in a._v:
				if absf(v.y - p.y) < 0.045 and absf(d.angle_to(Vector2(v.x, v.z))) < 0.22:
					jauh = maxf(jauh, Vector2(v.x, v.z).length())
			if jauh > 0.05:
				d = d.normalized() * minf(d.length() + 0.004, jauh + 0.008)
		isi.append(Vector3(d.x, p.y, d.y))
	return isi


static func _selempang(a: Adonan) -> void:
	var titik: Array[Vector3] = _jalur_selempang(a)
	var n: int = titik.size()
	var baris: Array = []
	var arah: Array[Vector3] = []
	for i: int in n + 1:
		var p: Vector3 = titik[i % n]
		var maju: Vector3 = (titik[(i + 1) % n] - titik[(i + n - 1) % n]).normalized()
		var luar: Vector3 = Vector3(p.x, 0, p.z) if i % n > 0 else Vector3(-0.2, 1, 0)
		luar = (luar - maju * luar.dot(maju)).normalized()
		var x: Vector3 = maju.cross(luar) * 0.036
		baris.append([p - x, p + luar * 0.008, p + x])
		arah.append(luar)
	for i: int in n:
		var v0: float = 0.01 + 0.47 * pingpong(float(i) * 0.2, 1.0)
		var v1: float = 0.01 + 0.47 * pingpong(float(i + 1) * 0.2, 1.0)
		for j: int in 2:
			var p: Array[Vector3] = [baris[i][j], baris[i][j + 1], baris[i + 1][j + 1], baris[i + 1][j]]
			var uv: Array[Vector2] = [Vector2(0.515 + 0.235 * float(j), v0), Vector2(0.75 + 0.235 * float(j), v0), Vector2(0.75 + 0.235 * float(j), v1), Vector2(0.515 + 0.235 * float(j), v1)]
			var w: Color = Daging.kali(PUDAR, (1.0 if j == 1 else 0.8) * (0.9 if (i / 2) % 2 else 1.0))
			var d: Color = Daging.kali(PUDAR, 0.45)
			Daging.empat(a, p, arah[i] + arah[i + 1], [w, w, w, w], uv, S_SELEMPANG)
			Daging.empat(a, p, -arah[i] - arah[i + 1], [d, d, d, d], uv, S_SELEMPANG)


## Ujung selempang yang disimpul di pinggul dan sudah compang-camping.
static func _ekor() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var x: Vector3 = Vector3(0.8, 0, 0.6)
	var luar: Vector3 = Vector3(0.6, 0, -0.8)
	Daging.lembaran(a, [
		[x * -0.018, luar * 0.012, x * 0.018], [x * -0.036 + Vector3(0, -0.07, 0), luar * 0.016 + Vector3(0, -0.075, 0), x * 0.03 + Vector3(0, -0.065, 0)],
		[x * -0.04 + Vector3(0, -0.17, 0), luar * 0.004 + Vector3(0, -0.18, 0), x * 0.038 + Vector3(0, -0.165, 0)], [x * -0.046 + Vector3(0, -0.31, 0), luar * 0.012 + Vector3(0, -0.24, 0), x * 0.03 + Vector3(0, -0.285, 0)]],
		luar, S_SELEMPANG, PUDAR, S_SELEMPANG, Daging.kali(PUDAR, 0.45), Rect2(0.515, 0.01, 0.47, 0.47))
	# Simpulnya dua lilitan kain yang saling menindih, dengan satu sisa ujung pendek.
	a.pakai(S_SELEMPANG, Daging.kali(PUDAR, 0.8), 6.0)
	a.balok(Vector3(0, 0.004, 0) + luar * 0.012, Vector3(0.058, 0.03, 0.03), Basis(Vector3.BACK, 0.75), 0.72)
	a.warna = Daging.kali(PUDAR, 1.1)
	a.balok(Vector3(0, -0.004, 0) + luar * 0.022, Vector3(0.05, 0.026, 0.026), Basis(Vector3.BACK, -0.6), 0.72)
	Daging.lembaran(a, [[x * 0.006 + luar * 0.018, x * 0.034 + luar * 0.02 + Vector3(0, 0.01, 0)], [x * 0.044 + luar * 0.03 + Vector3(0, -0.075, 0), x * 0.082 + luar * 0.022 + Vector3(0, -0.05, 0)]],
		luar, S_SELEMPANG, PUDAR, S_SELEMPANG, Daging.kali(PUDAR, 0.45), Rect2(0.515, 0.01, 0.47, 0.2))
	return a.jadi()


## Kartu museum yang masih tergantung di rusuknya.
static func _label() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color(0.5, 0.4, 0.26, 0.0), 1.0)
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0.004 * s, 0.014, 0.01), Vector3(0.034 * s, -0.052, -0.006), [[0.0, 0.0042], [1.0, 0.0036]], 3)
	var p: Array[Vector3] = [Vector3(0.05, -0.046, -0.006), Vector3(-0.05, -0.05, -0.006), Vector3(-0.047, -0.122, -0.011), Vector3(0.051, -0.118, -0.011)]
	var uv: Array[Vector2] = [Vector2(0.02, 0.03), Vector2(0.98, 0.03), Vector2(0.98, 0.97), Vector2(0.02, 0.97)]
	Daging.empat(a, p, Vector3.FORWARD, [PERKAMEN, PERKAMEN, PERKAMEN, PERKAMEN], uv, Adonan.Sel.LABEL)
	Daging.empat(a, p, Vector3.BACK, [KUSAM, KUSAM, KUSAM, KUSAM], uv, Adonan.Sel.POLOS)
	return a.jadi()


## Puntung lilin yang ditaruh orang di matanya. Nyalanya menjilat keluar lewat alis.
static func _lilin() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, LILIN, 2.0)
	a.batang(Vector3(0, -0.012, 0), Vector3(0.001, 0.021, -0.006), [[0.0, 0.0215], [0.25, 0.0165], [0.85, 0.0145], [1.0, 0.01]], 7, [0.6, 0.9, 1.25, 1.5])
	a.pakai(Adonan.Sel.POLOS, HITAM, 1.0)
	a.batang(Vector3(0.001, 0.018, -0.006), Vector3(0.001, 0.032, -0.01), [[0.0, 0.002], [1.0, 0.0016]], 3)
	# Nyalanya dua lapis: jingga di luar, kuning di pangkal.
	a.pakai(Adonan.Sel.POLOS, Color(1.0, 0.62, 0.14, 1.0), 1.0)
	a.batang(Vector3(0.001, 0.026, -0.01), Vector3(0.004, 0.105, -0.04), [[0.0, 0.004], [0.24, 0.0165], [0.55, 0.0115], [1.0, 0.001]], 6, [1.1, 1.0, 0.95, 0.9])
	a.pakai(Adonan.Sel.POLOS, Color(1.0, 0.95, 0.66, 1.0), 1.0)
	a.batang(Vector3(0.001, 0.026, -0.02), Vector3(0.002, 0.08, -0.041), [[0.0, 0.004], [0.35, 0.0125], [1.0, 0.001]], 5)
	for i: int in a._v.size():
		a._v[i] = a._v[i] * Vector3(1.2, 1.55, 1.25)
	return a.jadi()


# --- Tangan -----------------------------------------------------------------------

## Kepalan di tiang. Rangka tidak memuntir lengan bawah, jadi arah tiang dihitung lebih
## dulu di ruang tangannya, lalu jari-jarinya dibuat melingkar ke arah itu.
static func _tangan_tiang() -> ArrayMesh:
	var p: Array[Vector3] = _diam(0.0)
	var dada: Transform3D = _dada_di(p)
	var g: Vector3 = Vector3(0, -float(UKURAN["genggam"]), 0)
	var bahu: Vector3 = dada * Vector3(float(UKURAN["bahu_x"]), float(UKURAN["bahu_y"]), 0)
	var t: Array[Vector3] = Rangka.tekuk(bahu, _pergelangan(dada, 1.0, PEGANG, g), float(UKURAN["lengan"]), float(UKURAN["hasta"]), dada.basis * Vector3(0.28, -0.5, 0.75))
	# Rumus yang sama dengan Rangka.pasang untuk tangan kanan.
	var lengan: Basis = Rangka.arah(t[0], t[1], -t[2])
	var bilah: Vector3 = (dada.basis * Rangka._balik(p[Rangka.BILAH])).normalized()
	return _kepalan(g, Rangka.arah(Vector3.ZERO, -lengan.y, bilah.cross(lengan.y).cross(bilah) * 0.4 - t[2]).inverse(), 1.0, 0.0)


## Empat jari dan ibu jari melingkari batang tegak yang lewat di g. b: dari ruang dunia ke
## ruang tangan. kurus: seberapa dekat jarinya ke batang yang lebih tipis.
static func _kepalan(g: Vector3, b: Basis, sisi: float, kurus: float) -> ArrayMesh:
	var tegak: Vector3 = (b * Vector3.UP).normalized()
	var maju: Vector3 = (Vector3.DOWN - tegak * Vector3.DOWN.dot(tegak)).normalized()
	var luar: Vector3 = tegak.cross(maju)
	if luar.dot(b * Vector3(sisi, 0, 0)) < 0.0:
		luar = -luar
	var r: float = 1.0 - kurus
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.TULANG, GADING, 3.2)
	a.balok(Vector3(0, -0.012, 0), Vector3(0.044, 0.032, 0.03))
	for i: int in 4:
		var h: Vector3 = tegak * ((1.5 - float(i)) * 0.019)
		var buku: Vector3 = g + (luar * 0.029 + maju * 0.004) * r + h
		var satu: Vector3 = g + (luar * 0.016 + maju * 0.036) * r + h
		var dua: Vector3 = g + (luar * -0.02 + maju * 0.03) * r + h * 0.96
		var tiga: Vector3 = g + (luar * -0.03 + maju * 0.002) * r + h * 0.92
		a.batang(Vector3(0, -0.02, 0) + luar * 0.008 + h * 0.6, buku, [[0.0, 0.0076], [0.5, 0.0062], [1.0, 0.0102]], 4)
		a.batang(buku, satu, [[0.0, 0.0098], [0.5, 0.0072], [1.0, 0.009]], 4)
		a.batang(satu, dua, [[0.0, 0.009], [0.5, 0.0066], [1.0, 0.0083]], 4)
		a.batang(dua, tiga, [[0.0, 0.0083], [1.0, 0.0046]], 4)
	var ibu: Array[Vector3] = [Vector3(0, -0.02, 0) - luar * 0.006 + tegak * 0.012, g + (maju * -0.034 - luar * 0.017) * r + tegak * 0.03, g + (maju * -0.005 - luar * 0.031) * r + tegak * 0.035, g + (maju * 0.022 - luar * 0.021) * r + tegak * 0.032]
	a.batang(ibu[0], ibu[1], [[0.0, 0.0094], [0.5, 0.0074], [1.0, 0.0098]], 4)
	a.batang(ibu[1], ibu[2], [[0.0, 0.0096], [0.5, 0.0074], [1.0, 0.009]], 4)
	a.batang(ibu[2], ibu[3], [[0.0, 0.0086], [1.0, 0.0048]], 4)
	return a.jadi()


## Tangan kiri menggenggam gagang pedang yang berdiri tegak di alasnya.
static func _tangan_gagang() -> ArrayMesh:
	var dada: Transform3D = _dada_di(_diam(0.0))
	var bahu: Vector3 = dada * Vector3(-float(UKURAN["bahu_x"]), float(UKURAN["bahu_y"]), 0)
	var t: Array[Vector3] = Rangka.tekuk(bahu, _pergelangan(dada, -1.0, TUMPU, GAGANG), float(UKURAN["lengan"]), float(UKURAN["hasta"]), dada.basis * Vector3(-0.28, -0.5, 0.75))
	return _kepalan(GAGANG, Rangka.arah(t[0], t[1], -t[2]).inverse(), -1.0, 0.16)


# --- Panji ------------------------------------------------------------------------

const KOLOM: int = 8
const BARIS: int = 7
const LEBAR: float = 0.96
const ATAS: float = 2.44
## Kainnya tergantung lebih jauh ke luar daripada ke arah kepalanya.
const GESER: float = 0.2
## Panjang kain di tiap batas kolom, dari kiri penonton. Yang dekat kepala paling pendek.
const PANJANG: Array = [1.12, 1.0, 1.14, 0.9, 0.98, 0.84, 0.72, 0.8, 0.62]
## Keadaan tiap petak: "." utuh, "#" hilang, "a" dan "b" tinggal separuh.
const ROBEK: Array[String] = ["........", "........", "........", "........", "......b.", ".#......", "ababaaba"]
const PIKSEL: float = 0.0215
const HURUF: Dictionary = {
	"M": ["10001", "11011", "10101", "10001", "10001"], "E": ["111", "100", "110", "100", "111"], "N": ["1001", "1101", "1011", "1001", "1001"],
	"T": ["111", "010", "010", "010", "010"], "O": ["111", "101", "101", "101", "111"], "R": ["110", "101", "110", "101", "101"], "I": ["111", "010", "010", "010", "111"]}


## Titik di permukaan kain. k: kolom dari kiri penonton, v: 0 di palang sampai 1 di bawah.
static func _kain(k: float, v: float) -> Vector3:
	var i: int = clampi(int(k), 0, KOLOM - 1)
	var f: float = k - float(i)
	var panjang: float = lerpf(float(PANJANG[i]), float(PANJANG[i + 1]), f)
	var tepi: float = 1.0 if i % 2 == 0 else -1.0
	return Vector3(LEBAR * (0.5 - k / float(KOLOM)) + GESER, ATAS - v * panjang, -0.037 - lerpf(tepi, -tepi, f) * (0.004 + 0.034 * v * v))


## Titik di atas kain menurut letak mendatar dan tingginya, untuk jahitan dan huruf.
static func _di_kain(x: float, y: float, naik: float) -> Vector3:
	var k: float = clampf((0.5 - x / LEBAR) * float(KOLOM), 0.0, float(KOLOM) - 0.001)
	var i: int = int(k)
	var panjang: float = lerpf(float(PANJANG[i]), float(PANJANG[i + 1]), k - float(i))
	return _kain(k, (ATAS - y) / panjang) - Vector3(0, 0, naik)


static func _panji() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, KAYU, 1.0)
	a.batang(Vector3(0, 0.02, 0), Vector3(0, ATAS + 0.18, 0), [[0.0, 0.0195], [0.45, 0.018], [1.0, 0.0155]], 6, [0.55, 1.0, 0.85])
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	a.batang(Vector3.ZERO, Vector3(0, 0.11, 0), [[0.0, 0.032], [0.25, 0.028], [1.0, 0.0215]], 6, [0.7, 1.0, 1.3])
	# Lilitan kulit di tempat tangannya, sudah licin.
	a.pakai(Adonan.Sel.POLOS, KULIT, 1.0)
	a.batang(Vector3(0, PEGANG.y - 0.13, 0), Vector3(0, PEGANG.y + 0.11, 0), [[0.0, 0.0185], [0.08, 0.0205], [0.5, 0.0195], [0.92, 0.0205], [1.0, 0.0185]], 6, [0.7, 1.2, 0.9, 1.2, 0.7])
	# Palang dengan ikatan tali di persilangannya.
	var y: float = ATAS + 0.03
	a.pakai(Adonan.Sel.POLOS, KAYU, 1.0)
	a.batang(Vector3(GESER - 0.54, y, -0.022), Vector3(GESER + 0.54, y, -0.022), [[0.0, 0.013], [0.5, 0.016], [1.0, 0.013]], 5)
	a.pakai(Adonan.Sel.POLOS, Color(0.5, 0.4, 0.26, 0.0), 1.0)
	a.balok(Vector3(0, y, -0.01), Vector3(0.052, 0.052, 0.058), Basis(Vector3.BACK, PI * 0.25))
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
	a.batang(Vector3(0, ATAS + 0.14, 0), Vector3(0, ATAS + 0.23, 0), [[0.0, 0.0195], [0.5, 0.031], [1.0, 0.014]], 6, [0.8, 1.1, 0.9])
	a.batang(Vector3(0, ATAS + 0.21, 0), Vector3(0, ATAS + 0.4, 0), [[0.0, 0.011, 0.007], [0.3, 0.036, 0.011], [1.0, 0.002, 0.002]], 4, [0.8, 1.0, 1.2])
	for s: float in [-1.0, 1.0]:
		a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
		a.batang(Vector3(GESER + 0.53 * s, y, -0.022), Vector3(GESER + 0.6 * s, y, -0.022), [[0.0, 0.012], [0.35, 0.026], [0.7, 0.022], [1.0, 0.004]], 5)
		# Tali berjumbai di kedua ujung palang, panjangnya tidak sama.
		var turun: float = 0.3 if s > 0.0 else 0.17
		a.pakai(Adonan.Sel.POLOS, BENANG, 1.0)
		a.batang(Vector3(GESER + 0.515 * s, y, -0.022), Vector3(GESER + 0.522 * s, y - turun, -0.03), [[0.0, 0.0045], [1.0, 0.0045]], 3, [0.8, 0.7])
		a.batang(Vector3(GESER + 0.522 * s, y - turun + 0.01, -0.03), Vector3(GESER + 0.524 * s, y - turun - 0.09, -0.031), [[0.0, 0.006], [0.18, 0.015], [0.3, 0.009], [1.0, 0.019]], 5, [0.8, 1.0, 0.7, 0.9])
	# Simpul kain yang mengikat panji ke palangnya.
	a.pakai(Adonan.Sel.POLOS, Color(0.4, 0.12, 0.11, 0.0), 1.0)
	for i: int in 5:
		a.balok(Vector3((float(i) - 2.0) * 0.215 + 0.02 + GESER, y - 0.006, -0.024), Vector3(0.034, 0.05, 0.046), Basis.IDENTITY, 0.85)
	_putar_panji(a, Vector3.ZERO)
	return a.jadi()


static func _putar_panji(a: Adonan, pusat: Vector3) -> void:
	var b: Basis = Basis(Vector3.UP, PANJI_PUTAR)
	for i: int in a._v.size():
		a._v[i] = b * a._v[i] - pusat
		a._n[i] = b * a._n[i]


## Letak palang di ruang tiangnya: poros ayunan kain.
static func palang() -> Vector3:
	return Basis(Vector3.UP, PANJI_PUTAR) * Vector3(0, ATAS + 0.03, -0.022)


static func _kain_gantung() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	_kain_panji(a)
	_tulisan(a, "MEMENTO", ATAS - 0.16)
	_lambang(a)
	_tulisan(a, "MORI", ATAS - 0.61)
	# Bagian bawahnya condong ke depan, supaya tiangnya tidak menembus kain.
	for i: int in a._v.size():
		a._v[i].z -= (ATAS - a._v[i].y) * 0.055
	_putar_panji(a, palang())
	return a.jadi()


static func _kain_panji(a: Adonan) -> void:
	for r: int in BARIS:
		for k: int in KOLOM:
			var keadaan: String = ROBEK[r][k]
			var p: Array[Vector3] = []
			var uv: Array[Vector2] = []
			var w: Array[Color] = []
			var d: Array[Color] = []
			for q: Vector2i in [Vector2i(k, r), Vector2i(k + 1, r), Vector2i(k + 1, r + 1), Vector2i(k, r + 1)]:
				var v: float = float(q.y) / float(BARIS)
				# Punggung lipatan terang, lembahnya gelap, dan makin ke bawah makin kotor.
				var terang: float = (1.12 if q.x % 2 == 0 else 0.84) * lerpf(1.0, 0.5, v * v)
				p.append(_kain(float(q.x), v))
				uv.append(Vector2(float(q.x) / float(KOLOM), v * float(PANJANG[q.x]) / 1.32))
				w.append(Daging.kali(KAIN, terang))
				d.append(Daging.kali(KAIN, terang * 0.85))
			var sudut: Array = []
			match keadaan:
				".":
					sudut = [[0, 1, 2], [0, 2, 3]]
				"a":
					sudut = [[0, 1, 3]]
				"b":
					sudut = [[0, 1, 2]]
			for s: Array in sudut:
				var i: int = s[0]
				var j: int = s[1]
				var l: int = s[2]
				Daging.tiga(a, [p[i], p[j], p[l]], Vector3.FORWARD, [w[i], w[j], w[l]], [uv[i], uv[j], uv[l]], Adonan.Sel.TIRAI)
				Daging.tiga(a, [p[i], p[j], p[l]], Vector3.BACK, [d[i], d[j], d[l]], [uv[i], uv[j], uv[l]], Adonan.Sel.TIRAI)
	# Pita bertepi emas di bawah palang.
	for k: int in KOLOM:
		var x0: float = LEBAR * (0.5 - float(k) / float(KOLOM))
		var x1: float = LEBAR * (0.5 - float(k + 1) / float(KOLOM))
		var v0: float = 0.01 + 0.47 * pingpong(float(k) * 0.25, 1.0)
		var v1: float = 0.01 + 0.47 * pingpong(float(k + 1) * 0.25, 1.0)
		var w0: Color = Daging.kali(PUDAR, 1.15 if k % 2 == 0 else 0.8)
		var w1: Color = Daging.kali(PUDAR, 0.8 if k % 2 == 0 else 1.15)
		Daging.empat(a, [_di_kain(x0, ATAS, 0.005), _di_kain(x1, ATAS, 0.005), _di_kain(x1, ATAS - 0.115, 0.005), _di_kain(x0, ATAS - 0.115, 0.005)], Vector3.FORWARD, [w0, w1, w1, w0], [Vector2(0.515, v0), Vector2(0.515, v1), Vector2(0.985, v1), Vector2(0.985, v0)], S_SELEMPANG)


## Huruf kain yang dijahit satu per satu. Kiri penonton adalah +X, karena panjinya
## menghadap ke -Z.
static func _tulisan(a: Adonan, kata: String, atas: float) -> void:
	var lebar: int = -1
	for h: String in kata:
		lebar += (HURUF[h][0] as String).length() + 1
	var kiri: float = float(lebar) * 0.5
	for h: String in kata:
		var baris: Array = HURUF[h]
		for r: int in baris.size():
			var isi: String = baris[r]
			for c: int in isi.length():
				if isi[c] != "1":
					continue
				var x: float = (kiri - float(c)) * PIKSEL
				var y: float = atas - float(r) * PIKSEL
				var w: Color = Daging.kali(BENANG, 0.8 if (r + c) % 3 else 0.68)
				Daging.empat(a, [_di_kain(x, y, 0.0075), _di_kain(x - PIKSEL, y, 0.0075), _di_kain(x - PIKSEL, y - PIKSEL, 0.0075), _di_kain(x, y - PIKSEL, 0.0075)], Vector3.FORWARD, [w, w, w, w], [Vector2(0.2, 0.2), Vector2(0.4, 0.2), Vector2(0.4, 0.4), Vector2(0.2, 0.4)], Adonan.Sel.POLOS)
		kiri -= float((baris[0] as String).length() + 1)


## Gambar tengkorak di atas perkamen, dijahit di tengah panji.
static func _lambang(a: Adonan) -> void:
	var u: Vector2 = Vector2(0.28, 0.3)
	var c: Vector2 = Vector2(0.0, ATAS - 0.445)
	for i: int in 4:
		for j: int in 4:
			var p: Array[Vector3] = []
			var uv: Array[Vector2] = []
			for q: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
				var f: Vector2 = Vector2(q) / 4.0
				p.append(_di_kain(c.x + u.x * (0.5 - f.x), c.y + u.y * (0.5 - f.y), 0.0065))
				uv.append(Vector2(0.015 + 0.47 * f.x, 0.515 + 0.47 * f.y))
			Daging.empat(a, p, Vector3.FORWARD, [PERKAMEN, PERKAMEN, PERKAMEN, PERKAMEN], uv, S_GAMBAR)
	for i: int in 4:
		var g: float = (float(i) - 1.5) * 0.084
		for s: float in [-1.0, 1.0]:
			_jahit(a, c + Vector2(u.x * 0.5 * s - 0.013, g + 0.004), c + Vector2(u.x * 0.5 * s + 0.013, g - 0.004))
			_jahit(a, c + Vector2(g * 0.92, u.y * 0.5 * s - 0.013), c + Vector2(g * 0.92 + 0.004, u.y * 0.5 * s + 0.013))


static func _jahit(a: Adonan, dari: Vector2, ke: Vector2) -> void:
	var n: Vector2 = (ke - dari).normalized().orthogonal() * 0.003
	Daging.empat(a, [_di_kain(dari.x + n.x, dari.y + n.y, 0.01), _di_kain(ke.x + n.x, ke.y + n.y, 0.01), _di_kain(ke.x - n.x, ke.y - n.y, 0.01), _di_kain(dari.x - n.x, dari.y - n.y, 0.01)], Vector3.FORWARD, [HITAM, HITAM, HITAM, HITAM], [Vector2(0.4, 0.4), Vector2(0.6, 0.4), Vector2(0.6, 0.6), Vector2(0.4, 0.6)], Adonan.Sel.POLOS)


# --- Pose -------------------------------------------------------------------------

static func _dada_di(p: Array[Vector3]) -> Transform3D:
	var panggul: Transform3D = Transform3D(Rangka._putar(p[Rangka.PINGGUL_R]), Vector3(0, float(UKURAN["tinggi_panggul"]), 0) + Rangka._balik(p[Rangka.PINGGUL]))
	return panggul * Transform3D(Rangka._putar(p[Rangka.BADAN_R]), Vector3(0, float(UKURAN["pinggang"]), 0))


## Letak pergelangan supaya satu titik di tangannya jatuh tepat di tujuan. Arah tangan
## bergantung pada letak pergelangan itu sendiri, jadi dicari beberapa kali.
static func _pergelangan(dada: Transform3D, s: float, tujuan: Vector3, di_tangan: Vector3) -> Vector3:
	var bahu: Vector3 = dada * Vector3(float(UKURAN["bahu_x"]) * s, float(UKURAN["bahu_y"]), 0)
	var ke: Vector3 = dada.basis * Vector3(0.28 * s, -0.5, 0.75)
	var w: Vector3 = tujuan
	for _i: int in 20:
		var t: Array[Vector3] = Rangka.tekuk(bahu, w, float(UKURAN["lengan"]), float(UKURAN["hasta"]), ke)
		# Setengah langkah: bila lengannya hampir lurus, langkah penuh hanya bolak-balik.
		w = w.lerp(tujuan - Rangka.arah(t[0], t[1], -t[2]) * di_tangan, 0.5)
	return w


## Kaki tidak pernah berpindah, dan tangan kanan selalu di titik yang sama pada tiangnya.
## tiang: miringnya tiang dalam derajat, positif ke arahnya. gagang: letak pangkal gagang pedang.
## angkat: putaran pedangnya ke depan, 0 bertumpu ke bawah dan 180 tegak ke atas.
static func _pose(badan: Vector3, kepala: Vector3, rahang: float, gagang: Vector3, angkat: float = 0.0, geser: Vector3 = Vector3.ZERO, miring: Vector3 = PINGGUL_R, tiang: float = 0.0) -> Array[Vector3]:
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": PINGGUL + geser, "pinggul_r": miring, "badan": badan, "kepala": kepala, "lain": Vector3(0, rahang, angkat), "bilah": Vector3(0, -1, 0), "telapak": Vector3(0, 0, tiang),
		"kaki_ka": Vector3(0.125, 0.091, 0.03), "kaki_ki": Vector3(-0.125, 0.091, 0.03)})
	var dada: Transform3D = _dada_di(p)
	var balik: Transform3D = dada.affine_inverse()
	_pegang_tiang(p)
	p[Rangka.TANGAN_KI] = Rangka._balik(balik * _pergelangan(dada, -1.0, gagang, GAGANG) - Vector3(-float(UKURAN["bahu_x"]), float(UKURAN["bahu_y"]), 0))
	return p


## Menaruh kepalan kanan tepat di tiangnya. Dihitung ulang juga untuk pose hasil campuran,
## karena campuran dua letak tangan tidak jatuh di tiang yang sedang miring.
static func _pegang_tiang(p: Array[Vector3]) -> Array[Vector3]:
	var dada: Transform3D = _dada_di(p)
	p[Rangka.TANGAN_KA] = Rangka._balik(dada.affine_inverse() * _pergelangan(dada, 1.0, _di_tiang(PEGANG.y, p[Rangka.TELAPAK].z), Vector3(0, -float(UKURAN["genggam"]), 0)) - Vector3(float(UKURAN["bahu_x"]), float(UKURAN["bahu_y"]), 0))
	return p


## Bernapas dari kebiasaan. Sesekali kepalanya terkulai, lalu ia ingat sedang berjaga.
## Tiangnya condong menjauh sedikit: bila terlalu dekat ke bahu, tangannya tidak bisa menggenggamnya.
static func _diam(t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.25)
	var kantuk: float = smoothstep(0.86, 1.0, sin(t * 0.37))
	return _pose(Vector3(10.0 + n * 0.9 + kantuk * 3.0, 8.0, -17.0), Vector3(-9.0 - n * 0.8 + kantuk * 26.0, -14.0, 15.0 + sin(t * 0.6) * 2.0), 0.05 + kantuk * 0.06, TUMPU, 0.0, Vector3(0.05, -0.045, 0.02), Vector3(2.0, 12.0, 11.0), -2.0 + n * 0.3)


## Titik di tiang setinggi y, bila tiangnya miring sekian derajat di kakinya.
static func _di_tiang(y: float, tiang: float) -> Vector3:
	return TIANG + Basis(Vector3.BACK, deg_to_rad(tiang)) * Vector3(0, y, 0)


## Rahangnya berderak, dan ujung pedangnya diketukkan ke kayu mengikuti kata-katanya.
static func _bicara(u: float, t: float) -> Array[Vector3]:
	var s: float = sin(u * TAU)
	var k: float = absf(s)
	# Satu kata pedangnya diangkat menunjuk lawan bicaranya, kata berikutnya diketukkan ke kayu
	# sambil ia mencondongkan muka.
	var tunjuk: float = smoothstep(0.0, 1.0, maxf(0.0, s))
	var ketuk: float = smoothstep(0.0, 1.0, maxf(0.0, -s))
	return _pose(Vector3(8.0 + sin(t * 1.25) * 0.9 - tunjuk * 14.0 + ketuk * 20.0, 4.0 + tunjuk * 22.0 - ketuk * 14.0, -8.0 + tunjuk * 6.0 - ketuk * 6.0), Vector3(-10.0 + tunjuk * 4.0 - ketuk * 16.0, sin(t * 0.8) * 5.0 - tunjuk * 14.0 + ketuk * 6.0, 9.0 - tunjuk * 5.0 + ketuk * 4.0), 0.03 + k * 0.42,
		TUMPU.lerp(Vector3(-0.44, 1.36, -0.4), tunjuk).lerp(TUMPU + Vector3(0.02, 0.0, -0.1), ketuk), 78.0 * tunjuk, Vector3(-0.05 * tunjuk, -0.05 * ketuk - 0.05 * tunjuk, -0.02), PINGGUL_R.lerp(Vector3(0, 16, -5), tunjuk), 2.0 - 9.0 * tunjuk - 5.0 * ketuk)


## Tebasan terakhirnya: ditarik jauh ke belakang bahu, lalu membelah sampai melewati lutut.
## Sesudah itu ia memberi hormat dengan pedang tegak, dan membungkuk menyodorkannya.
static func _beri(u: float, t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.25)
	var siap: Array[Vector3] = _pose(Vector3(-16, 34, 10), Vector3(4, -30, -8), 0.12, Vector3(-0.36, 1.62, 0.16), 238.0, Vector3(-0.08, -0.07, 0.05), Vector3(-6, 22, -8), -13.0)
	var tebas: Array[Vector3] = _pose(Vector3(34, -34, -8), Vector3(-26, 26, 6), 0.4, Vector3(-0.1, 0.98, -0.62), 66.0, Vector3(0.0, -0.13, -0.03), Vector3(14, -18, 5), -6.0)
	var hormat: Array[Vector3] = _pose(Vector3(-10, 6, 4), Vector3(-6, -8, 2), 0.02, Vector3(-0.17, 1.2, -0.36), 180.0, Vector3(-0.05, -0.02, 0.0), Vector3(0, 8, -5), -5.0)
	return _pegang_tiang(Gerak.deret([
		[0.0, _diam(t)], [0.17, siap], [0.25, siap], [0.31, tebas], [0.42, tebas], [0.56, hormat], [0.68, hormat],
		[1.0, _pose(Vector3(44.0 + n * 0.6, -30, -3), Vector3(-32, 20, 8), 0.05, Vector3(-0.2, 1.0 + n * 0.004, -0.72), 0.0, Vector3(-0.05, -0.1, -0.06), Vector3(12, -10, 2), -11.0)]], u))


## Sesudah pedangnya diserahkan: kepalannya di dada seperti bersumpah. Saat bicara tangan itu
## terangkat menunjuk panjinya.
static func _lepas(u: float, t: float) -> Array[Vector3]:
	if u > 0.0:
		var a: float = sin(t * 0.9)
		var p: Array[Vector3] = _pose(Vector3(20.0 + a * 2.0, -20.0 + a * 4.0, -8.0), Vector3(-26.0, 12.0 + sin(t * 0.8) * 5.0, 8.0), 0.1 + absf(sin(u * TAU)) * 0.36, TUMPU, 0.0, Vector3(-0.02, -0.03, 0.0), Vector3(4, -6, 3), -9.0)
		p[Rangka.TANGAN_KI] = Vector3(-0.1, 0.08 + sin(t * 2.3) * 0.04, 0.5)
		return p
	# Tanpa pedang ia bergantung di tiangnya dengan dua tangan, dahinya hampir menyentuh kayu.
	var n: float = sin(t * 1.1)
	var q: Array[Vector3] = _pose(Vector3(12.0 + n, -16.0, -22.0), Vector3(-6.0 + n * 1.5, 4.0, 2.0), 0.14, TUMPU, 0.0, Vector3(0.1, -0.05, 0.02), Vector3(4, -8, 12), 5.0)
	var dada: Transform3D = _dada_di(q)
	q[Rangka.TANGAN_KI] = Rangka._balik(dada.affine_inverse() * _pergelangan(dada, -1.0, _di_tiang(1.12, 5.0) + Vector3(-0.02, 0, -0.02), Vector3(0, -0.08, 0.02)) - Vector3(-float(UKURAN["bahu_x"]), float(UKURAN["bahu_y"]), 0))
	return q


static func _tunduk(t: float) -> Array[Vector3]:
	# Pedangnya jadi tongkat: miring ke depan, dan ujungnya tetap di kayu.
	var miring: float = 20.0
	return _pose(Vector3(36.0 + sin(t * 0.9), 12, -10), Vector3(34, 6, -12.0 + sin(t * 0.7) * 2.0), 0.34, Vector3(-0.33, 0.96 * cos(deg_to_rad(miring)) + 0.03, -0.14), miring, Vector3(0.04, -0.17, -0.04), Vector3(10, 0, 6), 8.0)


static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"bicara":
			return _bicara(u, t)
		"beri":
			return _beri(u, t)
		"diam_lepas":
			return _lepas(0.0, t)
		"bicara_lepas":
			return _lepas(u, t)
		"datang":
			return _pegang_tiang(Gerak.deret([[0.0, _tunduk(t)], [0.35, _tunduk(t)], [1.0, _diam(t)]], u))
		"limbung":
			return _tunduk(t)
	return _diam(t)
