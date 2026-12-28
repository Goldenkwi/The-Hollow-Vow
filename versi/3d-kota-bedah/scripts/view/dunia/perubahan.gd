extends RefCounted
## Bagian dunia yang muncul dan hilang menurut kejadian, didaftar di Denah.PERUBAHAN. Dibuat
## bersama ruangannya di utas yang sama, kena cahaya yang sama, tetapi dipasang terpisah
## supaya bisa disembunyikan. Cahayanya sendiri tidak boleh punya lampu.

const Tukang := preload("res://versi/3d-kota-bedah/scripts/view/dunia/tukang.gd")
const Perabot := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perabot.gd")
const Isi := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perabot_isi.gd")
const Babak := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perabot_babak.gd")
const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")

const P: int = Adonan.Sel.POLOS
const Y: float = Denah.TENGAH
## Darah lama di atas salju.
const MERAH: Color = Color(0.2, 0.038, 0.034, 0)
const MERAH_TEPI: Color = Color(0.27, 0.1, 0.085, 0)
## Telapaknya sedikit lebih besar dari kaki pemain, supaya terbaca dari punggung kamera.
const BESAR_KAKI: float = 1.15
## Tanah beku yang tersibak ujung pedang.
const SIBAK: Color = Color(0.44, 0.41, 0.42, 0)


## Membuat semua yang berubah di satu ruangan. induk: tukang ruangannya, sebelum dipanggang.
static func sisipkan(induk: Tukang, ruang: String) -> void:
	for id: String in Denah.PERUBAHAN:
		var isi: Dictionary = Denah.PERUBAHAN[id]
		if isi["ruang"] == ruang:
			induk.sisipan[id] = _buat(induk, id, isi)
	if ruang == "es":
		# Papan meja putarnya terpisah, karena ia benar-benar berputar.
		induk.sisipan["meja_atas"] = _buat(induk, "meja_atas", {})


static func _buat(induk: Tukang, id: String, isi: Dictionary) -> Tukang:
	var k: Tukang = Tukang.new()
	k.kotak = induk.kotak
	k.y = induk.y
	k.tinggi = induk.tinggi
	k.dasar = induk.dasar
	k.di_luar = induk.di_luar
	k.lampu = induk.lampu.duplicate()
	if isi.has("benda"):
		var b: Array = isi["benda"]
		Perabot.buat(k, b, Denah.tanah(b[1]) if isi["ruang"] == "halaman" else k.y)
	else:
		match id:
			"meja_atas":
				var m: Array = _cari(Denah.PERABOT["es"], "meja_putar")
				k.di(Vector3((m[1] as Vector2).x, k.y, (m[1] as Vector2).y))
				Isi.meja_putar_atas(k, m[3])
			"pasien_rebah", "pasien_pergi":
				for p: Array in Denah.PERABOT["bangsal"]:
					if p[0] == "ranjang_pasien":
						k.di(Vector3((p[1] as Vector2).x, k.y, (p[1] as Vector2).y), float(p[2]))
						Isi.pasien_ranjang(k, p[3], _benih(p, k.y), id == "pasien_rebah")
			"sprei_bayangan", "sprei_kosong":
				var s: Array = _cari(Denah.LUAR_BENDA, "jemuran_sosok")
				k.di(Vector3((s[1] as Vector2).x, Y, (s[1] as Vector2).y), float(s[2]))
				Isi.jemuran(k, s[3], _benih(s, Y), true, 2 if id == "sprei_bayangan" else 3)
			"kerek_turun", "kerek_naik", "kerek_pecah":
				k.di(Vector3(Denah.BONGKAH.x, Y + 0.055, Denah.BONGKAH.y))
				Isi.bongkah_kerek(k, id.trim_prefix("kerek_"))
			"jejak_seret":
				# Kedua lutut dan perutnya meninggalkan garis sendiri-sendiri, jadi tanahnya masih
				# terlihat di sela-selanya dan jejaknya tidak terbaca sebagai pita.
				k.seret(_geser(-0.19, 1.3), 0.085, Y + 0.095, 3.0, 0.8)
				k.seret(_geser(0.17, 4.1), 0.1, Y + 0.0955, 8.0, 0.8)
				k.seret(_geser(0.0, 2.2), 0.05, Y + 0.096, 5.0, 0.95)
				# Tetesan dan bekas tangan yang menarik badannya maju, di kiri dan kanan.
				var n: int = 0
				for t: Array in _susuri(0.95):
					n += 1
					var v: Vector2 = (t[1] as Vector2).orthogonal() * (1.0 if n % 2 else -1.0)
					var p: Vector2 = (t[0] as Vector2) + v * (0.4 + 0.14 * Tukang.acak(float(n) * 1.9))
					if Tukang.acak(float(n) * 2.7) > 0.45:
						_bekas_tangan(k, p, (t[1] as Vector2) * 1.0, v.normalized())
					else:
						k.bercak(_lantai(p), 0.06 + 0.07 * Tukang.acak(float(n) * 3.3), float(n), MERAH)
			"jejak_kaki":
				_telapak(k)
			"jejak_pedang":
				_gores(k)
			"laci_1", "laci_2", "laci_3", "laci_4":
				_di_perabot(k, "pembelajaran", "lemari_peraga")
				Babak.laci_terbuka(k, int(id.trim_prefix("laci_")) - 1)
			"kaca_tutup", "kaca_buka":
				_di_perabot(k, "pembelajaran", "lemari_peraga")
				Babak.kubah(k, id == "kaca_buka")
			"segel_1", "segel_2", "segel_3":
				_segel(k, int(id.trim_prefix("segel_")))
			"bilik_tutup", "bilik_buka":
				_di_perabot(k, "kakus", "bilik")
				Babak.pintu_bilik(k, id == "bilik_buka")
			"peti_tutup", "peti_buka":
				_di_perabot(k, "arsip", "peti_bukti")
				Babak.tutup_peti(k, id == "peti_buka")
			"rantai_gerbang", "rantai_jatuh":
				_rantai(k, id == "rantai_jatuh")
			"jendela_buka", "jendela_tutup":
				_jendela_kota(k, id == "jendela_buka")
	k.t = Transform3D.IDENTITY
	k.panggang()
	if id == "jejak_seret":
		# Di atas salju darah lama harus tetap terbaca merah, bukan bayangan hitam.
		for a: Adonan in [k.bangunan, k.benda]:
			for i: int in a._c.size():
				var w: Color = a._c[i]
				a._c[i] = Color(minf(1.0, w.r * 2.1), w.g * 1.5, w.b * 1.3, w.a)
	# Lampunya milik ruangan, bukan miliknya.
	k.lampu.clear()
	return k


## Pindah ke tempat satu perabot, supaya bagiannya yang berubah menempel tepat di sana.
static func _di_perabot(k: Tukang, ruang: String, nama: String) -> void:
	var p: Array = _cari(Denah.PERABOT[ruang], nama)
	k.di(Vector3((p[1] as Vector2).x, k.y, (p[1] as Vector2).y), float(p[2]))


const RANTAI_BEKU: Color = Color(0.86, 0.92, 1.0, 0.13)


## Pita dan segel lilin yang menahan pintu Aula. Tiap surat keberatan mematahkan satu.
static func _segel(k: Tukang, ke: int) -> void:
	k.di(Vector3(10.0, k.y, 9.0), PI * 0.5)
	var y: float = [2.05, 1.5, 0.95][ke - 1]
	var miring: float = [0.1, -0.08, 0.06][ke - 1]
	k.cat(P, Color(0.46, 0.07, 0.08, 0))
	k.blok(Vector3(0, y, 0.15), Vector3(2.36, 0.09, 0.012), Basis(Vector3.BACK, miring))
	k.cat(P, Color(0.86, 0.78, 0.6, 0.05))
	k.blok(Vector3(0, y - 0.03, 0.16), Vector3(0.36, 0.28, 0.01), Basis(Vector3.BACK, -miring))
	k.cat(P, Color(0.62, 0.05, 0.06, 0.1))
	k.x.batang(k.t * Vector3(0, y, 0.162), k.t * Vector3(0, y, 0.2), [[0.0, 0.105], [0.6, 0.1], [1.0, 0.07]], 9)
	k.tulisan(Vector3(0, y, 0.206), Vector3.RIGHT, Vector3.UP, ["I", "II", "III"][ke - 1], 0.012, Color(0.3, 0.02, 0.03, 0))


## Rantai yang dipasang orang kota di sisi luar gerbang, bersilang dari tiang ke tiang dan
## berembun beku supaya terbaca dari jauh.
static func _rantai(k: Tukang, jatuh: bool) -> void:
	k.di(Vector3(Denah.GERBANG.x, Y, Denah.GERBANG.y))
	if jatuh:
		# Satu ujungnya masih tergantung di tiang, sisanya menumpuk di ambang.
		k.rantai(Vector3(-2.2, 2.4, 0.5), Vector3(-2.02, 0.16, 0.66), 0.085, RANTAI_BEKU)
		var ekor: Vector3 = Vector3(-2.02, 0.14, 0.66)
		for i: int in 11:
			var s: float = float(i) * 1.15
			var kini: Vector3 = Vector3(-1.62 + cos(s) * (0.18 + 0.035 * float(i)), 0.13 + 0.05 * float(i % 3 == 0), 0.78 + sin(s) * (0.14 + 0.02 * float(i)))
			k.rantai(ekor, kini, 0.085, RANTAI_BEKU)
			ekor = kini
		return
	for s: float in [-1.0, 1.0]:
		for y: float in [1.0, -1.0]:
			k.rantai(Vector3(2.24 * s, 2.25 + 0.95 * y, 0.32), Vector3(0.16 * s, 2.25 + 0.1 * y, 0.36), 0.1, RANTAI_BEKU)
	# Gembok kotanya: peti kayu kecil berpelat besi, tanpa lubang kunci dari sisi ini.
	k.cat(Tukang.PAPAN, Color(1.1, 0.84, 0.56, 0.06), 1.6)
	k.blok(Vector3(0, 2.25, 0.4), Vector3(0.46, 0.5, 0.18))
	k.cat(P, Color(0.36, 0.38, 0.44, 0.04))
	for y: float in [2.08, 2.42]:
		k.blok(Vector3(0, y, 0.4), Vector3(0.49, 0.07, 0.21))


## Jendela atas rumah ketiga. Orangnya menutupnya begitu pemain mendekat.
static func _jendela_kota(k: Tukang, buka: bool) -> void:
	k.di(Denah.KOTA_JENDELA + Vector3(0, 0.3, 0), PI * 0.5)
	k.cat(Adonan.Sel.LANTAI, Color(0.5, 0.41, 0.37, 0))
	k.blok(Vector3(0, 0, 0.02), Vector3(0.98, 1.16, 0.08))
	k.blok(Vector3(0, -0.62, 0.1), Vector3(1.1, 0.09, 0.26))
	k.cat(P, Color(1.0, 0.64, 0.3, 0.9) if buka else Color(0.05, 0.05, 0.06, 0))
	k.blok(Vector3(0, 0, 0.055), Vector3(0.84, 1.0, 0.02))
	if not buka:
		Babak.daun_jendela(k, Vector3.ZERO, 0.02, Babak.CAT_DAUN[0])
		return
	# Seseorang berdiri memandang ke jalan.
	k.cat(P, Color(0.14, 0.07, 0.05, 0))
	k.pelat([Vector3(-0.2, -0.5, 0.07), Vector3(0.2, -0.5, 0.07), Vector3(0.17, -0.12, 0.07), Vector3(0.06, -0.04, 0.07), Vector3(-0.06, -0.04, 0.07), Vector3(-0.17, -0.12, 0.07)], Vector3(0, 0, 0.01))
	k.x.batang(k.t * Vector3(0, 0.09, 0.07), k.t * Vector3(0, 0.09, 0.085), [[0.0, 0.1], [1.0, 0.1]], 8)
	for s: float in [-1.0, 1.0]:
		k.cat(Tukang.PAPAN, Babak.CAT_DAUN[0], 1.2)
		k.blok(Vector3(s * 0.7, 0, 0.1), Vector3(0.42, 1.02, 0.045), Basis(Vector3.UP, s * 0.25))
	k.halo.append([k.t * Vector3(0, 0, 0.3), 1.1])


## Yang tersisa dari Daging: gundukan otot yang sudah diam, dengan satu tangan terulur.
static func sisa_daging() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	for g: Array in [[Vector3.ZERO, 0.62, 0.34, 34], [Vector3(0.42, 0, 0.3), 0.4, 0.22, 34], [Vector3(-0.44, 0, 0.18), 0.44, 0.26, 33]]:
		a.pakai(g[3], Color(0.62, 0.34, 0.34, 0), 3.0)
		var c: Array[PackedVector3Array] = []
		for r: Vector2 in [Vector2(0.0, 1.0), Vector2(0.35, 0.92), Vector2(0.75, 0.6), Vector2(1.0, 0.12)]:
			c.append(Adonan.cincin((g[0] as Vector3) + Vector3(0, float(g[2]) * r.x, 0), Vector3.UP, float(g[1]) * r.y, float(g[1]) * r.y * 0.8, 9))
		a.sambung(c, [0.6, 1.0, 1.1, 0.9] as Array[float])
	a.pakai(34, Color(0.5, 0.2, 0.22, 0), 4.0)
	for i: int in 7:
		var d: Vector3 = Vector3(cos(TAU * float(i) / 7.0), 0, sin(TAU * float(i) / 7.0))
		a.batang(d * 0.3 + Vector3(0, 0.2, 0), d * (0.8 + 0.3 * Tukang.acak(float(i) * 1.7)) + Vector3(0, 0.02, 0), [[0.0, 0.07], [0.6, 0.045], [1.0, 0.012]], 5)
	a.pakai(33, Color(0.8, 0.62, 0.58, 0), 5.0)
	a.batang(Vector3(0.1, 0.24, 0.3), Vector3(0.24, 0.2, 0.78), [[0.0, 0.07], [0.5, 0.055], [1.0, 0.034]], 7)
	for i: int in 4:
		var x: float = 0.2 + 0.03 * float(i)
		a.batang(Vector3(x, 0.19, 0.78), Vector3(x + 0.02 * (float(i) - 1.5), 0.1, 0.96), [[0.0, 0.015], [1.0, 0.008]], 4)
	return a.jadi()


static func _cari(daftar: Array, nama: String) -> Array:
	for p: Array in daftar:
		if p[0] == nama:
			return p
	return []


static func _benih(p: Array, y: float) -> float:
	return (p[1] as Vector2).x * 1.37 + (p[1] as Vector2).y * 3.11 + y


## Jejak yang digeser ke samping sejauh d, dan goyah sendiri di sepanjang jalannya.
static func _geser(d: float, benih: float) -> Array:
	var kasar: Array = Denah.JEJAK_DAGING
	var isi: Array = []
	for i: int in kasar.size():
		var arah: Vector2 = ((kasar[mini(i + 1, kasar.size() - 1)] as Vector2) - (kasar[maxi(i - 1, 0)] as Vector2)).normalized()
		isi.append((kasar[i] as Vector2) + arah.orthogonal() * (d + 0.07 * sin(float(i) * 1.7 + benih)))
	return isi


## Titik berjarak rata di sepanjang jejak, dengan arahnya.
static func _susuri(jarak: float) -> Array:
	var isi: Array = []
	var kasar: Array = Denah.JEJAK_DAGING
	var jalur: Array = []
	# Titik denahnya dilengkungkan dulu, supaya jejaknya tidak patah di tiap belokan.
	for i: int in kasar.size() - 1:
		for j: int in 6:
			jalur.append((kasar[i] as Vector2).cubic_interpolate(kasar[i + 1], kasar[maxi(0, i - 1)], kasar[mini(kasar.size() - 1, i + 2)], float(j) / 6.0))
	jalur.append(kasar.back())
	var sisa: float = 0.0
	for i: int in jalur.size() - 1:
		var a: Vector2 = jalur[i]
		var b: Vector2 = jalur[i + 1]
		var arah: Vector2 = (b - a).normalized()
		var s: float = sisa
		while s < a.distance_to(b):
			isi.append([a + arah * s, arah])
			s += jarak
		sisa = s - a.distance_to(b)
	return isi


## Telapak kaki telanjang yang basah, satu lebih dalam dari yang lain karena pincang.
static func _telapak(k: Tukang) -> void:
	var a: Adonan = k.bangunan
	var n: int = 0
	for t: Array in _susuri(0.74):
		n += 1
		var kiri: float = 1.0 if n % 2 else -1.0
		var u: Vector2 = (t[1] as Vector2).rotated(-0.16 * kiri + 0.2 * (Tukang.acak(float(n) * 1.7) - 0.5))
		var v: Vector2 = u.orthogonal() * kiri
		var p: Vector2 = (t[0] as Vector2) + v * 0.13
		var w: Color = MERAH.lerp(MERAH_TEPI, 0.25 + 0.6 * Tukang.acak(float(n) * 3.1))
		a.pakai(P, w, 1.0)
		var tepi: Array[Vector3] = []
		for q: Vector2 in [Vector2(-0.15, -0.035), Vector2(-0.16, 0.03), Vector2(-0.04, 0.036), Vector2(0.06, 0.062), Vector2(0.12, 0.05), Vector2(0.125, -0.045), Vector2(0.04, -0.048), Vector2(-0.05, -0.022)]:
			tepi.append(_lantai(p + (u * q.x + v * q.y) * BESAR_KAKI))
		for m: int in tepi.size() - 2:
			a.segitiga(tepi[0], tepi[m + 1], tepi[m + 2], Vector3.UP)
		for j: int in 5:
			var o: Vector2 = p + (u * (0.17 - 0.014 * absf(float(j) - 1.0)) + v * (-0.044 + 0.024 * float(j))) * BESAR_KAKI
			var r: float = 0.017 if j > 0 else 0.028
			a.segiempat(_lantai(o - u * r - v * r), _lantai(o + u * r - v * r), _lantai(o + u * r + v * r), _lantai(o - u * r + v * r), Vector3.UP)
		if kiri < 0.0:
			# Kaki yang diseret meninggalkan garis di belakang tumitnya.
			var g: Vector2 = p - u * 0.21
			a.segiempat(_lantai(g - v * 0.02), _lantai(g - u * 0.16 - v * 0.006), _lantai(g - u * 0.16 + v * 0.006), _lantai(g + v * 0.02), Vector3.UP, MERAH_TEPI, MERAH_TEPI, MERAH_TEPI, MERAH_TEPI)


## Telapak tangan yang mencengkeram tanah, jarinya terseret ke belakang.
static func _bekas_tangan(k: Tukang, p: Vector2, u: Vector2, v: Vector2) -> void:
	var a: Adonan = k.bangunan
	a.pakai(P, Color(MERAH.r * 0.66, MERAH.g * 0.7, MERAH.b * 0.7, 0), 1.0)
	a.segiempat(_lantai(p - u * 0.05 - v * 0.035), _lantai(p + u * 0.04 - v * 0.045), _lantai(p + u * 0.05 + v * 0.04), _lantai(p - u * 0.04 + v * 0.035), Vector3.UP)
	for j: int in 5:
		var arah: Vector2 = u.rotated((float(j) - 2.0) * 0.3)
		var o: Vector2 = p + u * 0.03 + v * (0.02 * (float(j) - 2.0))
		var s: Vector2 = arah.orthogonal() * 0.009
		a.segiempat(_lantai(o - s), _lantai(o + arah * 0.11 - s), _lantai(o + arah * 0.11 + s), _lantai(o + s), Vector3.UP)
	# Bekas seretnya, memudar ke arah datangnya.
	for j: int in 3:
		var o: Vector2 = p - u * 0.06 + v * 0.024 * (float(j) - 1.0)
		a.segiempat(_lantai(o - v * 0.008), _lantai(o - u * (0.16 + 0.05 * float(j)) - v * 0.002), _lantai(o - u * (0.16 + 0.05 * float(j)) + v * 0.002), _lantai(o + v * 0.008), Vector3.UP, MERAH_TEPI, MERAH_TEPI, MERAH_TEPI, MERAH_TEPI)


## Ujung pedang yang menggores tanah di sebelah kanan jejaknya.
static func _gores(k: Tukang) -> void:
	var a: Adonan = k.bangunan
	a.pakai(P, Color(0.13, 0.12, 0.14, 0), 1.0)
	var lalu: Vector2 = Vector2.INF
	var n: int = 0
	for t: Array in _susuri(0.34):
		n += 1
		var v: Vector2 = -(t[1] as Vector2).orthogonal()
		var p: Vector2 = (t[0] as Vector2) - v * (0.62 + 0.09 * sin(float(n) * 0.7) + 0.05 * Tukang.acak(float(n)))
		if lalu.is_finite() and Tukang.acak(float(n) * 2.3) > 0.16:
			var l: Vector2 = (p - lalu).orthogonal().normalized() * 0.026
			a.segiempat(_lantai(lalu - l), _lantai(p - l), _lantai(p + l), _lantai(lalu + l), Vector3.UP)
			# Tanah yang tersibak di satu sisinya.
			a.segiempat(_lantai(lalu + l), _lantai(p + l), _lantai(p + l * 1.7), _lantai(lalu + l * 1.7), Vector3.UP, SIBAK, SIBAK, SIBAK, SIBAK)
		lalu = p


static func _lantai(p: Vector2) -> Vector3:
	return Vector3(p.x, Denah.tanah(p) + 0.1, p.y)


## Garis hitungan di papan Si Penggali, di koordinat papannya. Tiap lima dicoret.
static func garis_hitung(n: int) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(P, Color(0.95, 0.93, 0.84, 0.1), 1.0)
	for i: int in mini(n, 45):
		var ikat: int = i / 5
		var o: Vector3 = Vector3(-0.31 + 0.235 * float(ikat % 3), 1.79 - 0.2 * float(ikat / 3), 0.055)
		if i % 5 == 4:
			a.balok(o + Vector3(0.068, 0, 0.004), Vector3(0.23, 0.018, 0.006), Basis(Vector3.BACK, 0.56))
		else:
			a.balok(o + Vector3(0.045 * float(i % 5), 0.01 * Tukang.acak(float(i)), 0), Vector3(0.018, 0.16, 0.006), Basis(Vector3.BACK, 0.16 * (Tukang.acak(float(i) * 1.7) - 0.5)))
	return a.jadi()
