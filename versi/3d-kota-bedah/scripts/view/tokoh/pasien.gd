extends RefCounted
## Pasien Kedua Belas: orang yang dibekukan hidup-hidup. Badannya dari mayat pelajaran, tetapi
## tidak dibelah. Kulitnya biru, rambut dan bahunya berkerak es, dan di pergelangannya masih
## ada sabuk ranjang yang ia putuskan sendiri.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Jasad := preload("res://versi/3d-kota-bedah/scripts/view/jasad.gd")
const Mayat := preload("res://versi/3d-kota-bedah/scripts/view/dunia/mayat.gd")
const Daging := preload("res://versi/3d-kota-bedah/scripts/view/tokoh/daging.gd")

## Seperti mayat pelajaran, tetapi bahunya lebih sempit karena lama kelaparan, dan kepalanya
## tenggelam di antara keduanya karena kedinginan.
const UKURAN: Dictionary = {
	"tinggi_panggul": 0.95, "paha_x": 0.09, "paha_y": -0.03, "paha": 0.43, "betis": 0.43, "mata_kaki": 0.075,
	"pinggang": 0.09, "bahu_x": 0.178, "bahu_y": 0.38, "leher": Vector3(0.0, 0.542, -0.06), "lengan": 0.3, "hasta": 0.28, "genggam": 0.085,
}
## Lebar dadanya dibanding orang dewasa yang cukup makan.
const KURUS: float = 0.9
const TINGGI: float = 1.72
const NYALA: float = 0.0
const PANJANG_SENJATA: float = 0.3
const PAPAN: Array = [["diam", 0.0, 180.0], ["diam", 0.0, 230.0], ["tawar", 0.5, 196.0], ["tawar", 1.0, 150.0], ["limbung", 0.0, 180.0]]

const P: int = Adonan.Sel.POLOS
const BEKU: Color = Color(0.7, 0.74, 0.94, 1.0)
const ES: Color = Color(0.78, 0.93, 1.0, 0.18)
const SABUK: Color = Color(0.66, 0.46, 0.3, 0)
## Letak sabuk ranjang di hastanya, dan setengah tebalnya.
const SABUK_DI: float = -0.225
const SABUK_R: float = 0.043
const RAMBUT: Color = Color(0.15, 0.13, 0.14, 0)
const BIBIR: Color = Color(0.36, 0.33, 0.5, 0)
## Kain bajunya sama dengan yang tergantung di Rumah Cuci, tetapi basah.
const KASA: int = 54
const BAJU: Color = Color(0.72, 0.76, 0.82, 0)
## Ujung otot leher dan pangkal lengan di sisi kanan badan.
const LEHER: Vector3 = Vector3(0.04, 0.492, 0.004)
const BAHU: Vector3 = Vector3(0.178, 0.398, 0.004)


## Nama tangan -> [terbuka, jarinya menutup].
static var _tangan: Dictionary = {}


## Jarinya menutup di sekeliling tangan yang digenggam, atau terbuka lagi.
static func tutup_jari(bagian: Dictionary, tutup: bool) -> void:
	for nama: String in _tangan:
		(bagian[nama] as MeshInstance3D).mesh = _tangan[nama][1 if tutup else 0]


## Nama bagian -> [tanpa baju, dengan baju].
static var _baju: Dictionary = {}


static func pakai_baju(bagian: Dictionary, ya: bool) -> void:
	for nama: String in _baju:
		(bagian[nama] as MeshInstance3D).mesh = _baju[nama][1 if ya else 0]


## Baju pasien di atas satu bagian badan.
static func _kain_baju(a: Adonan, nama: String) -> void:
	var s: float = -1.0 if nama.ends_with("_ki") else 1.0
	a.pakai(KASA, BAJU, 2.0)
	match nama:
		"dada":
			var b: Array = []
			for r: Array in Jasad.irisan_dada(KURUS, 0.94):
				if float(r[0]) < 0.43:
					# Kainnya jatuh lurus dari dada, tidak ikut mengecil di pinggang.
					b.append([r[0], maxf(float(r[1]) * 1.04 + 0.012, 0.152), maxf(float(r[2]) * 1.05 + 0.018, 0.12), maxf(float(r[3]) * 1.05 + 0.016, 0.12), r[4], r[5], r[6]])
			# Lubang lehernya lebar, jadi selangka dan lehernya kelihatan.
			b.append([0.434, 0.124, 0.08, 0.106, 0.86])
			b.append([0.43, 0.1, 0.06, 0.09, 0.55])
			Jasad.badan(a, b, 12)
			for sisi: float in [-1.0, 1.0]:
				a.batang(LEHER * Vector3(sisi, 1, 1), BAHU * Vector3(sisi, 1, 1), [[0.36, 0.048], [0.7, 0.055], [1.0, 0.057], [1.16, 0.026]], 8, [0.8, 1.0, 1.0, 0.85])
				a.batang(Vector3(0.066 * sisi, 0.33, -0.066), Vector3(0.174 * sisi, 0.362, -0.02), [[0.0, 0.028], [0.5, 0.05], [1.0, 0.053], [1.14, 0.026]], 8)
				a.pakai(P, ES)
				for i: int in 4:
					var m: float = 0.7 * sin(float(i) * 2.4 + sisi)
					a.balok((LEHER.lerp(BAHU, 0.5 + 0.17 * float(i)) + Vector3(0.01, cos(m) * 0.056, sin(m) * 0.056)) * Vector3(sisi, 1, 1), Vector3(0.05, 0.014, 0.04) * (0.7 + 0.15 * float((i * 3) % 4)), Basis(Vector3.BACK, -0.53 * sisi) * Basis(Vector3.RIGHT, m), 0.6)
				a.pakai(KASA, BAJU, 2.0)
			a.pakai(P, Color(0.34, 0.1, 0.1, 0))
			for g: Array in [[14.0, 0.33, 6.0, 0.25], [14.0, 0.25, 6.0, 0.33], [-2.0, 0.33, -2.0, 0.25], [-9.0, 0.33, -9.0, 0.25]]:
				a.batang(Jasad.di(b, float(g[1]), float(g[0]), 0.004), Jasad.di(b, float(g[3]), float(g[2]), 0.004), [[0.0, 0.007], [1.0, 0.007]], 4)
		"panggul":
			Jasad.rok(a, [[0.13, 0.15, 0.118, 0.9], [0.02, 0.164, 0.13, 1.0], [-0.14, 0.18, 0.146, 0.92], [-0.3, 0.194, 0.16, 0.74], [-0.42, 0.204, 0.17, 0.5]], 0.0, 360.0, 14, 0.08, 0.06)
			# Air yang menetes dari ujungnya sudah membeku.
			a.pakai(P, ES)
			for i: int in 9:
				var u: float = TAU * (float(i) + 0.4 * sin(float(i) * 2.4)) / 9.0
				var di: Vector3 = Vector3(sin(u) * 0.2, -0.385, -cos(u) * 0.167)
				a.batang(di, di + Vector3(0, -0.045 - 0.05 * fposmod(float(i) * 0.618, 1.0), 0), [[0.0, 0.009], [1.0, 0.001]], 4)
			# Kerak es di sepanjang ujungnya, terputus-putus.
			for i: int in 13:
				var u: float = TAU * float(i) / 13.0 + 0.2 * sin(float(i) * 1.7)
				a.balok(Vector3(sin(u) * 0.2, -0.376 - 0.012 * float(i % 3), -cos(u) * 0.167), Vector3(0.045 + 0.02 * float((i * 5) % 3), 0.026, 0.016), Basis(Vector3.UP, -u), 0.6)
		"paha_ka", "paha_ki":
			# Bagian baju yang menempel di paha, supaya kainnya ikut waktu kakinya maju.
			Jasad.badan(a, [[0.04, 0.09, 0.09, 0.11, 0.85], [-0.1, 0.103, 0.1, 0.113, 0.96, 0.004 * s], [-0.24, 0.101, 0.101, 0.11, 0.86, 0.004 * s], [-0.375, 0.1, 0.1, 0.108, 0.7, 0.003 * s]], 10, false)
		_:
			Jasad.lengan(a, s, 1.16, float(UKURAN["lengan"]))
			a.batang(Vector3(0, -float(UKURAN["lengan"]) * 0.5, 0), Vector3(0, -float(UKURAN["lengan"]) - 0.02, 0), [[0.0, 0.055], [1.0, 0.064]], 8, [1.0, 0.6])


static func buat() -> Dictionary:
	var asal: Dictionary = Mayat.buat()
	var isi: Dictionary = {}
	for nama: String in asal:
		var a: Adonan = Adonan.new()
		if nama == "dada":
			_dada(a)
		elif nama == "kepala":
			a = Jasad.kepala(_muka())
			_rambut(a)
		elif nama == "rahang":
			var m: Dictionary = _muka()
			m["ubah"] = Jasad.katup
			# Dagunya menghadap ke bawah, jadi tanpa ini terlihat seperti janggut kelabu.
			m["warna"] = (m["warna"] as Color) * Color(1.14, 1.12, 1.08, 1.0)
			a = Jasad.rahang(m)
			# Bibir bawahnya, biru karena dingin.
			a.pakai(P, BIBIR)
			for s: float in [-1.0, 1.0]:
				a.batang(Vector3(0, -0.0245, -0.097), Vector3(0.025 * s, -0.0345, -0.0895), [[0.0, 0.0052], [1.0, 0.002]], 4)
		else:
			# Telapak mayatnya lebih pucat dari lengannya, jadi di sini digelapkan sampai sama.
			a.tempel(asal[nama], Transform3D.IDENTITY, BEKU * Color(0.74, 0.86, 0.9, 1.0) if nama.begins_with("tangan") else BEKU)
		match nama:
			"kepala":
				_beku_kepala(a)
			"hasta_ka", "hasta_ki":
				_sabuk(a, SABUK_DI, SABUK_R)
			"betis_ki":
				_sabuk(a, -0.36, 0.052)
				_ujung_sabuk(a, Vector3(0, -0.375, -0.055), 0.14)
		isi[nama] = a.jadi()
	for nama: String in gantung():
		var a: Adonan = Adonan.new()
		_ujung_sabuk(a, Vector3.ZERO, 0.0)
		isi[nama] = a.jadi()
	for s: float in [1.0, -1.0]:
		var nama: String = "tangan_ka" if s > 0.0 else "tangan_ki"
		var a: Adonan = Adonan.new()
		a.pakai(Mayat.S_KULIT, Mayat.KULIT * BEKU * Color(0.82, 0.86, 0.94, 1.0), 2.0)
		Jasad.tangan(a, s, 0.98, 0.44, 0.6)
		_tangan[nama] = [isi[nama], a.jadi()]
	for nama: String in ["dada", "panggul", "lengan_ka", "lengan_ki", "paha_ka", "paha_ki"]:
		var a: Adonan = Adonan.new()
		a.tempel(isi[nama], Transform3D.IDENTITY)
		_kain_baju(a, nama)
		_baju[nama] = [isi[nama], a.jadi()]
	return isi


## Ujung sabuk yang putus menjuntai dari sisi bawah kedua hastanya, ke mana pun tangannya.
static func gantung() -> Dictionary:
	return {
		"tali_ka": {"pada": "hasta_ka", "di": Vector3(0, SABUK_DI, SABUK_R * 0.8), "ikut": 0.0, "ayun": 1.1},
		"tali_ki": {"pada": "hasta_ki", "di": Vector3(0, SABUK_DI, SABUK_R * 0.8), "ikut": 0.0, "ayun": 1.0}}


## Mukanya orang hidup, bukan mayat: matanya melihat, mulutnya tertutup, tidak menyeringai.
static func _muka() -> Dictionary:
	return {
		"sel": Mayat.S_KULIT, "warna": Color(0.9, 0.93, 0.85, 0) * BEKU, "skala": 2.6, "mata": Color(0.64, 0.69, 0.76, 0.03), "mata_r": 0.0124, "manik": 0.52, "serong": 0.0,
		"soket": Color(0.32, 0.28, 0.38, 0), "dalam": 0.011, "gigi": 0, "hidung": 1.0, "gusi": Color(0.28, 0.2, 0.28, 0), "lidah": 0.0}


## Rambut basah yang menempel di dahi dan pelipis.
static func _rambut(a: Adonan) -> void:
	a.pakai(P, RAMBUT)
	a.sambung([Adonan.cincin(Vector3(0, 0.076, 0.026), Vector3(0, 1, 0.42), 0.086, 0.095, 10), Adonan.cincin(Vector3(0, 0.128, 0.016), Vector3(0, 1, 0.24), 0.078, 0.087, 10), Adonan.cincin(Vector3(0, 0.17, 0.01), Vector3.UP, 0.046, 0.052, 10)], [0.7, 1.1, 1.25])
	# Tiga gumpal yang tidak sama panjang. Kalau helainya tipis dan rata jaraknya, dahinya seperti dijahit.
	for g: Array in [[-0.042, 0.052, 0.018], [-0.008, 0.024, 0.021], [0.03, 0.04, 0.02]]:
		var x: float = g[0]
		a.batang(Vector3(x, 0.124, -0.078 + absf(x) * 0.45), Vector3(x * 1.16 - 0.006, 0.108 - float(g[1]), -0.1 + absf(x) * 0.44), [[0.0, float(g[2])], [0.55, float(g[2]) * 0.72], [1.0, 0.002]], 5, [1.1, 1.0, 0.85])
	for s: float in [-1.0, 1.0]:
		for j: int in 3:
			var z: float = -0.034 + 0.026 * float(j)
			a.batang(Vector3(0.076 * s, 0.098, z), Vector3((0.083 + 0.003 * float(j)) * s, 0.012 - 0.02 * float(j), z + 0.008), [[0.0, 0.012], [0.6, 0.008], [1.0, 0.002]], 4)
	# Kelopak atasnya berat dan turun di ujung luarnya.
	a.pakai(P, Color(0.5, 0.49, 0.6, 0))
	for s: float in [-1.0, 1.0]:
		a.balok(Vector3(0.0375 * s, 0.0602, -0.0915), Vector3(0.042, 0.013, 0.012), Basis(Vector3.UP, -0.37 * s) * Basis(Vector3.BACK, -0.2 * s), 0.9)
	# Pipinya menutup celah rahangnya. Tanpa ini celahnya naik sampai ke telinga seperti seringai.
	a.pakai(Mayat.S_KULIT, Color(0.9, 0.93, 0.85, 0) * BEKU, 2.6)
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0.0275 * s, -0.0365, -0.079), Vector3(0.0545 * s, -0.029, -0.023), [[0.0, 0.0065], [0.45, 0.0115], [1.0, 0.0105]], 5, [0.86, 0.82, 0.74])
	# Bibir atas, ujungnya turun. Dari atas ujung yang mundur terlihat naik, jadi turunnya dilebihkan.
	a.pakai(P, BIBIR)
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0, -0.031, -0.1), Vector3(0.026 * s, -0.0445, -0.0915), [[0.0, 0.0048], [1.0, 0.002]], 4)


## Dadanya utuh, dengan nomor yang ditulis tinta. Ia belum sempat dibelah.
static func _dada(a: Adonan) -> void:
	var b: Array = Jasad.irisan_dada(KURUS, 0.94)
	a.pakai(Mayat.S_KULIT, Mayat.KULIT * BEKU, 2.0)
	Jasad.badan(a, b, 12)
	# Kurus: rusuk dan selangkanya menonjol. Otot leher dan dadanya menyambung ke pangkal lengan.
	Jasad.rusuk(a, b, 0.09, 0.27, 5)
	for s: float in [-1.0, 1.0]:
		a.batang(LEHER * Vector3(s, 1, 1), BAHU * Vector3(s, 1, 1), [[0.0, 0.034], [0.45, 0.045], [1.0, 0.05]], 7)
		a.batang(Vector3(0.07 * s, 0.335, -0.066), Vector3(0.174 * s, 0.366, -0.018), [[0.0, 0.02], [0.5, 0.042], [1.0, 0.046]], 6)
		a.batang(Vector3(0.016 * s, 0.428, -0.068), Vector3(0.148 * s, 0.434, -0.038), [[0.0, 0.0085], [0.5, 0.0065], [1.0, 0.009]], 4, [1.12, 1.12, 1.0])
	a.pakai(P, Color(0.06, 0.05, 0.09, 0))
	# Sudut positif ada di kanan tubuhnya, jadi di kiri bagi yang membacanya.
	for g: Array in [[12.0, 0.36, 5.0, 0.295], [12.0, 0.295, 5.0, 0.36], [-2.0, 0.36, -2.0, 0.295], [-9.0, 0.36, -9.0, 0.295]]:
		a.batang(Jasad.di(b, float(g[1]), float(g[0]), 0.004), Jasad.di(b, float(g[3]), float(g[2]), 0.004), [[0.0, 0.0068], [1.0, 0.0068]], 4)
	a.pakai(P, ES)
	# Kerak es hanya di puncak bahunya, tempat salju bisa menumpuk.
	for i: int in 16:
		var s: float = -1.0 if i % 2 else 1.0
		var f: float = float(i) * 2.399
		var m: float = 0.8 * sin(f)
		var p: Vector3 = (LEHER.lerp(BAHU, 0.34 + 0.09 * float(i / 2)) + Vector3(0.02, cos(m) * 0.044, sin(m) * 0.044)) * Vector3(s, 1, 1)
		a.balok(p, Vector3(0.042, 0.015, 0.034) * (0.7 + 0.6 * fposmod(f * 1.7, 1.0)), Basis(Vector3.BACK, -0.53 * s) * Basis(Vector3.RIGHT, m) * Basis(Vector3.UP, f), 0.6)


static func _beku_kepala(a: Adonan) -> void:
	a.pakai(P, ES)
	# Kerak es menempel rata di rambutnya, dan menetes beku di tengkuknya.
	for i: int in 13:
		var f: float = float(i) * 2.399
		var r: float = 0.082 * sqrt(float(i) / 13.0)
		var p: Vector3 = Vector3(cos(f) * r, 0.172 - r * r * 7.5, 0.014 + sin(f) * r)
		a.balok(p, Vector3(0.036, 0.013, 0.032) * (0.7 + 0.6 * fposmod(f * 1.3, 1.0)), Basis(Vector3(sin(f), 0, -cos(f)).normalized(), r * 7.0) * Basis(Vector3.UP, f), 0.6)
	for i: int in 5:
		var x: float = (float(i) - 2.0) * 0.028
		a.batang(Vector3(x, 0.05, 0.1 - absf(x) * 0.5), Vector3(x * 1.1, -0.03 - 0.03 * float(i % 2), 0.108 - absf(x) * 0.5), [[0.0, 0.012], [1.0, 0.002]], 4)
	# Alisnya memutih oleh es, dan naik di tengah: takut, bukan marah.
	for s: float in [-1.0, 1.0]:
		a.balok(Vector3(0.036 * s, 0.079, -0.1), Vector3(0.04, 0.01, 0.012), Basis(Vector3.BACK, -0.34 * s), 0.8)


static func _sabuk(a: Adonan, y: float, r: float) -> void:
	a.pakai(18, SABUK, 2.0)
	a.batang(Vector3(0, y - 0.024, 0), Vector3(0, y + 0.024, 0), [[0.0, r], [1.0, r]], 8)
	a.pakai(P, Color(0.46, 0.36, 0.2, 0))
	a.balok(Vector3(0, y, -r - 0.003), Vector3(0.032, 0.04, 0.008))


## Kulit sabuk yang putus, tergantung dari satu titik. condong: miringnya ke belakang (radian).
static func _ujung_sabuk(a: Adonan, di: Vector3, condong: float) -> void:
	var b: Basis = Basis(Vector3.RIGHT, condong)
	a.pakai(18, SABUK, 2.0)
	a.balok(di + b * Vector3(0, -0.035, 0.002), Vector3(0.036, 0.078, 0.009), b * Basis(Vector3.RIGHT, 0.08), 1.0)
	# Kulitnya basah dan melengkung, lalu sobekannya tinggal selebar setengahnya.
	a.balok(di + b * Vector3(0.002, -0.102, -0.008), Vector3(0.034, 0.066, 0.009), b * Basis(Vector3.RIGHT, -0.24) * Basis(Vector3.BACK, 0.08), 1.0)
	a.balok(di + b * Vector3(0.012, -0.152, -0.02), Vector3(0.016, 0.048, 0.008), b * Basis(Vector3.RIGHT, -0.4) * Basis(Vector3.BACK, 0.3), 0.8)


# --- Gerak ---------------------------------------------------------------------------------------

static func _pose(isi: Dictionary, ka: Vector3, ki: Vector3) -> Array[Vector3]:
	var p: Array[Vector3] = Rangka.tulis(isi)
	p[Rangka.TANGAN_KA] = Daging.raih(p, UKURAN, 1.0, ka)
	p[Rangka.TANGAN_KI] = Daging.raih(p, UKURAN, -1.0, ki)
	return p


## Memeluk badannya sendiri dan menggigil.
static func _diam(t: float) -> Array[Vector3]:
	var g: float = sin(t * 34.0) * 0.006 * (0.5 + 0.5 * sin(t * 1.9))
	var n: float = sin(t * 1.1)
	return _pose({
		"pinggul": Vector3(0.01 + g, -0.022, 0.0), "pinggul_r": Vector3(4, 4, 2), "badan": Vector3(13.0 + n, -4, -2), "kepala": Vector3(-1.0 + 2.0 * n, 6.0 * sin(t * 0.5), 5), "lain": Vector3(-1, 0.012 + 0.045 * absf(sin(t * 30.0)), 0),
		"kaki_ka": Vector3(0.07, 0.075, 0.04), "kaki_ki": Vector3(-0.065, 0.075, -0.05)}, Vector3(-0.03 + g, 1.165, 0.262), Vector3(0.03 - g, 1.045, 0.27))


## Tangan kanannya terulur, telapaknya terbuka seperti menunggu digenggam.
static func _ulur(u: float, t: float) -> Array[Vector3]:
	var g: float = sin(t * 34.0) * 0.005
	return _pose({
		"pinggul": Vector3(0.0, -0.05, 0.03), "pinggul_r": Vector3(4, 8, 0), "badan": Vector3(7.0 + 3.0 * u, 12, 0), "kepala": Vector3(-9.0 + 3.0 * u, -14, 7.0 - 5.0 * u), "lain": Vector3(0, 0.08 + 0.16 * absf(sin(t * 7.0)), 0),
		"kaki_ka": Vector3(0.09, 0.075, 0.12), "kaki_ki": Vector3(-0.09, 0.075, -0.1)}, Vector3(0.2 + g, 1.12 + 0.06 * u, 0.5 + 0.06 * u), Vector3(-0.21 - g, 0.98, 0.24))


## Tangannya sudah digenggam. Pergelangannya bertemu dengan yang di peraga_dunia.gd.
static func _genggam(t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.2)
	return _pose({
		"pinggul": Vector3(0.0, -0.04, 0.02), "pinggul_r": Vector3(3, 6, 0), "badan": Vector3(6.0 + n, 8, 0), "kepala": Vector3(8.0 + n, -8, 5), "lain": Vector3(0, 0.05 + 0.05 * absf(sin(t * 2.3)), 0),
		"kaki_ka": Vector3(0.09, 0.075, 0.08), "kaki_ki": Vector3(-0.09, 0.075, -0.06)}, Vector3(0.055, 1.105, 0.425), Vector3(-0.05, 1.035, 0.4))


## Langkahnya pendek dan hati-hati, tangannya masih memeluk badan. u: fase satu putaran.
static func _jalan(u: float, t: float) -> Array[Vector3]:
	var ka: Vector3 = Jasad.langkah(u, 0.2, 0.06)
	var ki: Vector3 = Jasad.langkah(u + 0.5, 0.2, 0.06)
	var s: float = sin(u * TAU)
	var g: float = sin(t * 34.0) * 0.004
	return _pose({
		"pinggul": Vector3(s * 0.022, -0.05 + absf(s) * 0.012, 0), "pinggul_r": Vector3(4, s * 5.0, s * 2.0), "badan": Vector3(9, -s * 6.0, -s * 2.0), "kepala": Vector3(-3, s * 3.0, 4), "lain": Vector3(-1, 0.05, 0),
		"kaki_ka": Vector3(0.09, ka.x, ka.y), "kaki_ki": Vector3(-0.09, ki.x, ki.y), "telapak": Vector3(ka.z, ki.z, 0)}, Vector3(-0.03 + g, 1.14, 0.25), Vector3(0.03 - g, 1.02, 0.262))


static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"jalan":
			return _jalan(u, t)
		"genggam":
			return _genggam(t)
		"tawar":
			return _ulur(u, t)
		"limbung", "datang":
			return _pose({
				"pinggul": Vector3(0, -0.5, -0.1), "pinggul_r": Vector3(20, 0, 0), "badan": Vector3(30, 0, 0), "kepala": Vector3(20, 0, 8),
				"kaki_ka": Vector3(0.12, 0.075, 0.3), "kaki_ki": Vector3(-0.12, 0.09, -0.3), "telapak": Vector3(0, 40, 0)}, Vector3(-0.1, 0.62, 0.4), Vector3(0.1, 0.56, 0.42))
	return _diam(t)
