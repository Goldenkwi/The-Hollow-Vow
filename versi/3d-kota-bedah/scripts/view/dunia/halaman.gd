extends RefCounted
## Halaman yang membeku di sekeliling gedung: tanah bersalju dan bukitnya, pohon mati,
## kuburan, liang tempat sisa pembedahan dibuang, tembok, gerbang, dan langitnya. Bangunan
## di halaman digambar bangunan.gd.

const Tukang := preload("res://versi/3d-kota-bedah/scripts/view/dunia/tukang.gd")
const Perabot := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perabot.gd")
const Perubahan := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perubahan.gd")
const Bangunan := preload("res://versi/3d-kota-bedah/scripts/view/dunia/bangunan.gd")
const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Y: float = Denah.TENGAH
const P: int = Adonan.Sel.POLOS

## Jalan tanah yang sering diinjak, saljunya habis.
const JALAN: Array = [
	[Vector2(2, 11), Vector2(2.4, 18), Vector2(2.0, 28), Vector2(2.0, 48)], [Vector2(2.2, 20), Vector2(-8, 22), Vector2(-20, 25.6), Vector2(-23, 30), Vector2(-22.4, 35.6), Vector2(-26.6, 37.4)],
	[Vector2(2, 28), Vector2(12, 28.5), Vector2(20, 31), Vector2(27, 31)], [Vector2(-9, 22), Vector2(-19, 15), Vector2(-23, 6), Vector2(-22, 4)],
	[Vector2(-23, 6), Vector2(-25, -8), Vector2(-25.4, -12.4), Vector2(-14, -13), Vector2(-14, -17), Vector2(-4, -20.4), Vector2(0, -21.6)],
	[Vector2(-23, 4), Vector2(-29, -1.4), Vector2(-36, -3.4)], [Vector2(-31.6, -2.6), Vector2(-31.9, -12.8), Vector2(-37, -13.2), Vector2(-37, -18), Vector2(-36, -28)],
	[Vector2(12, 20), Vector2(19.4, 16.4), Vector2(21.4, 8), Vector2(21.9, -1), Vector2(22, -12), Vector2(23, -13.6), Vector2(23, -17), Vector2(12, -20), Vector2(0, -21.4)],
	[Vector2(21.2, 10.6), Vector2(22.6, 10.6)], [Vector2(21.8, 4.6), Vector2(30.4, 4.6), Vector2(34, 8)], [Vector2(31, 4.6), Vector2(31, 3)],
	[Vector2(23, -16.6), Vector2(34, -17.6), Vector2(34, -32)], [Vector2(2, 40), Vector2(12, 40.6), Vector2(20, 41), Vector2(24, 43)],
	# Jalan kota di luar gerbang, lihat kota.gd.
	[Vector2(2, 47), Vector2(2.3, 57), Vector2(2.0, 67), Vector2(2.5, 76), Vector2(2.2, 88)],
]
## Petak-petak halaman, supaya bisa dikerjakan bersamaan dan disaring kamera. Tiap petak
## dua bagian: tanah dengan bangunannya, lalu benda dan tumbuhannya. Bagian terakhir temboknya.
const PETAK: Array[Rect2] = [
	Rect2(-46, 11.3, 26, 37), Rect2(-20, 11.3, 36, 37), Rect2(16, 11.3, 30, 37), Rect2(-46, -14.5, 27.7, 25.8), Rect2(18.3, -14.5, 27.7, 25.8),
	Rect2(-46, -39, 18, 24.5), Rect2(-28, -39, 53, 24.5), Rect2(25, -39, 21, 24.5),
]
## Jejak kaki di salju, dari mana ke mana. Yang melintasi jalan tanah tidak kelihatan.
const JEJAK: Array = [
	[Vector2(20, 30), Vector2(23, 27.8), Vector2(27, 28.2), Vector2(31, 30), Vector2(33.6, 33.4)], [Vector2(27.6, 36.4), Vector2(24, 38), Vector2(21, 41)], [Vector2(18.4, 27.0), Vector2(23, 30), Vector2(25.4, 32.4)],
	[Vector2(3, 38), Vector2(8, 33.4), Vector2(13, 35), Vector2(15.6, 41)], [Vector2(0, 33), Vector2(-6, 31), Vector2(-11, 34), Vector2(-13.4, 35)], [Vector2(3, 23), Vector2(7, 24.4), Vector2(10, 22.4)], [Vector2(0, 26), Vector2(-5, 19.4), Vector2(-7, 17.6)],
	[Vector2(-18, 24.6), Vector2(-14, 28), Vector2(-17, 29.4)], [Vector2(-26, 33.6), Vector2(-33, 34.6), Vector2(-40, 30), Vector2(-40.4, 21)], [Vector2(-21, 21), Vector2(-28, 21.2), Vector2(-35, 20.4)],
	[Vector2(-24, 8), Vector2(-30, 9.6), Vector2(-36, 9.8), Vector2(-42.6, 9.2)], [Vector2(-29, 2), Vector2(-36, 2.2), Vector2(-42, 4)], [Vector2(-27, 13.6), Vector2(-33, 14.2), Vector2(-39, 13.2)],
	[Vector2(-36, -17), Vector2(-39.4, -23.6), Vector2(-41, -27.2), Vector2(-36, -29.6)], [Vector2(-35, -26.6), Vector2(-32.4, -26.2), Vector2(-31.6, -30)],
	[Vector2(-20, -18.6), Vector2(-12, -19), Vector2(-8, -23), Vector2(-8.6, -31)], [Vector2(5, -19), Vector2(13.6, -23), Vector2(18.6, -30)], [Vector2(34, -24), Vector2(31.2, -24.4)], [Vector2(35.6, -31), Vector2(40.4, -31.6)],
	[Vector2(33.6, 5.6), Vector2(31.6, 12), Vector2(33.6, 18.4)], [Vector2(14, 41), Vector2(16.6, 44.6), Vector2(19, 44.4)], [Vector2(5, 14), Vector2(11, 15), Vector2(16, 14)],
]
## Jalan yang dilewati gerobak, nomornya di JALAN.
const RODA: Array[int] = [0, 1, 3, 11]
const ALUR: Color = Color(0.3, 0.27, 0.27, 0)
const ALUR_TEPI: Color = Color(0.47, 0.43, 0.42, 0)
## Tebal bibir salju di tepi jalan, dan sejauh apa ia melandai ke tanah.
const BIBIR_SALJU: float = 0.055
const LANDAI: float = 0.16
## Salju setengah cair yang terinjak di antara salju dan tanah. Gambarnya sama dengan tanah, jadi
## peralihannya berbintik, bukan garis.
const LUMPUR_SALJU: Color = Color(1.0, 1.0, 1.06, 0)
## Lantai batu di depan pintu, lihat _serambi di gedung.gd. Alur rodanya berhenti di tepinya.
const SERAMBI: Rect2 = Rect2(-0.3, 11.3, 4.6, 2.7)
## Bekas mayat yang diseret Penarik Mayat ke tempat buangannya: [jalur, setengah lebar].
const SERETAN: Array = [
	[[Vector2(-20.2, 30.6), Vector2(-21.4, 31.2), Vector2(-22.9, 31.3), Vector2(-23.8, 31.0)], 0.3],
	[[Vector2(-11.0, -22.8), Vector2(-13.6, -23.1), Vector2(-16.6, -22.5), Vector2(-19.8, -22.7)], 0.32],
]
const SEMAK: Array[int] = [34, 30, 34, 26, 16, 14, 40, 18]
const BAGIAN: int = 17


static func petak(p: Vector2) -> int:
	for i: int in PETAK.size():
		if PETAK[i].has_point(p):
			return i
	return 6


static func bagian(nomor: int) -> Tukang:
	var k: Tukang = Tukang.new()
	k.di_luar = true
	k.dasar = Color(0.72, 0.76, 0.82)
	var n: int = nomor % 8
	var luas: Rect2 = Rect2(-60, -60, 120, 120) if nomor == 16 else PETAK[n]
	# Api dan lentera ikut memanggang tanah di sekitarnya.
	if luas.grow(10.0).has_point(Vector2(11.5, 21.0)):
		k.lampu.append([Vector3(11.5, Y + 1.2, 21.0), Color(1.0, 0.56, 0.22), 0.0, 11.0, 0.0, 1.2])
	for p: Array in Denah.LUAR_BENDA:
		if p[0] == "tiang_lentera" and luas.grow(8.0).has_point(p[1]):
			k.lampu.append([Vector3((p[1] as Vector2).x + 0.64, Denah.tanah(p[1]) + 2.0, (p[1] as Vector2).y), Tukang.EMAS, 0.0, 8.0, 0.0, 0.9])
		elif p[0] == "menara" and luas.grow(8.0).has_point(p[1]):
			k.lampu.append([Vector3((p[1] as Vector2).x - 1.1, Denah.tanah(p[1]) + 2.5, (p[1] as Vector2).y + 2.9), Tukang.EMAS, 0.0, 7.5, 0.0, 1.1])
	if n == 1:
		for s: float in [-1.0, 1.0]:
			k.lampu.append([Vector3(2.0 + 2.05 * s, Y + 2.3, 12.4), Tukang.EMAS, 0.0, 7.0, 0.0, 0.8])
	if nomor == 16:
		_tembok(k)
		_gerbang(k)
		_gagak(k)
		Perubahan.sisipkan(k, "halaman")
	elif nomor < 8:
		_alas(k, n)
		_jejak(k, n)
		_seretan(k, n)
		Bangunan.luar(k, n)
		for i: int in Denah.RERUNTUHAN.size():
			var w: Array = Denah.RERUNTUHAN[i]
			if petak(((w[0] as Vector2) + (w[1] as Vector2)) * 0.5) == n:
				Bangunan.runtuh(k, w, float(i) * 13.0)
		if n == 0:
			_liang(k)
		elif n == 3:
			_lonceng(k)
		elif n == 6:
			_perancah(k)
	else:
		for p: Array in Denah.LUAR_BENDA:
			if petak(p[1]) == n:
				Perabot.buat(k, p, Denah.tanah(p[1]))
		for p: Array in PAPAN_DAKWAAN:
			if petak(p[0]) == n:
				_papan_dakwaan(k, p)
		k.t = Transform3D.IDENTITY
		k.x = k.benda
		for p: Array in Denah.POHON:
			if petak(Vector2(p[0], p[1])) == n:
				_pohon(k, p)
		for i: int in Denah.NISAN.size():
			if petak(Vector2(Denah.NISAN[i][0], Denah.NISAN[i][1])) == n:
				_nisan(k, Denah.NISAN[i], float(i) * 4.3)
		k.t = Transform3D.IDENTITY
		_semak(k, SEMAK[n], PETAK[n].grow(-1.4).intersection(Rect2(-44, -37, 88, 84)), 2.0 + float(n) * 17.0)
	k.x = k.benda
	k.panggang()
	return k


## Papan dakwaan pemain, dipatahkan jadi tiga lalu dipakai sebagai kayu biasa: [letak, tinggi
## dari tanah, hadap, miring, isinya]. Katanya sama dengan jawaban cincin di denah.gd.
const PAPAN_DAKWAAN: Array = [
	[Vector2(27.2, 31.32), 0.02, PI, -0.22, ["BERDIRI", "DI ANTARA"]], [Vector2(22.5, 44.5), 0.92, PI, 0.0, ["YANG", "LEMAH"]], [Vector2(37.16, -28.6), 0.03, -1.4, -0.86, ["DAN YANG", "MEMOTONG"]],
]


static func _papan_dakwaan(k: Tukang, p: Array) -> void:
	k.di(Vector3((p[0] as Vector2).x, Denah.tanah(p[0]) + float(p[1]), (p[0] as Vector2).y), p[2])
	var b: Basis = Basis(Vector3.RIGHT, p[3])
	k.cat(Adonan.Sel.PANEL, Color(1.3, 1.12, 0.94, 0), 0.9)
	k.blok(b * Vector3(0, 0.25, 0), Vector3(1.22, 0.48, 0.05), b)
	# Ujung patahnya, dan dua paku yang menahannya.
	for i: int in 4:
		k.blok(b * Vector3(0.62 + 0.03 * float(i % 2), 0.08 + 0.11 * float(i), 0), Vector3(0.1 + 0.05 * float((i * 3) % 4), 0.09, 0.04), b * Basis(Vector3.BACK, 0.12 * float(i - 1)))
	k.cat(P, Tukang.BESI)
	for s: float in [-0.52, 0.5]:
		k.batang(b * Vector3(s, 0.43, 0.02), b * Vector3(s, 0.43, 0.05), 0.022, 5)
	for i: int in 2:
		k.tulisan(b * Vector3(-0.02, 0.36 - 0.2 * float(i), 0.032), Vector3.RIGHT, b * Vector3.UP, p[4][i], 0.0185, Color(0.09, 0.035, 0.035, 0))
	k.t = Transform3D.IDENTITY


static func _alas(k: Tukang, n: int) -> void:
	var gali: Array[Rect2] = []
	for id: String in ["bangsal", "cuci", "gubuk"]:
		gali.append((Denah.RUANG[id]["kotak"] as Rect2).grow(0.3))
	gali.append((Denah.RUANG["es"]["kotak"] as Rect2).grow(-1.0))
	gali.append(Denah.RUANG["kapel"]["kotak"])
	gali.append(Denah.LUBANG)
	gali.append(Denah.CORONG)
	gali.append_array(Denah.celah_teras())
	_tanah(k, PETAK[n], Denah.MAKAM if n >= 5 else Y, gali)
	if n == 6:
		_tanah(k, Rect2(-18.3, -14.5, 36.6, 3.2), Y, gali)


## Bekas langkah di salju dan alur roda gerobak di jalan.
static func _jejak(k: Tukang, n: int) -> void:
	var a: Adonan = k.bangunan
	a.pakai(P, Color(0.5, 0.56, 0.67, 0), 1.0)
	for i: int in JEJAK.size():
		var kaki: int = 0
		for s: int in (JEJAK[i] as Array).size() - 1:
			var dari: Vector2 = JEJAK[i][s]
			var ke: Vector2 = JEJAK[i][s + 1]
			var arah: Vector2 = (ke - dari).normalized()
			for j: int in int(dari.distance_to(ke) / 0.44):
				kaki += 1
				var f: float = float(i) * 9.1 + float(kaki) * 1.37
				var p: Vector2 = dari + arah * 0.44 * float(j) + arah.orthogonal() * (0.13 * (1.0 if kaki % 2 else -1.0) + 0.3 * sin(float(kaki) * 0.31 + float(i)))
				if not PETAK[n].has_point(p) or petak(p) != n or _jarak_jalan(p) < 1.5 or not _bebas(p):
					continue
				var u: Vector2 = arah.rotated((Tukang.acak(f) - 0.5) * 0.5)
				var v: Vector2 = u.orthogonal() * 0.062
				var titik: Array[Vector3] = []
				for q: Vector2 in [p - u * 0.15 - v * 0.8, p - u * 0.15 + v * 0.8, p + u * 0.06 + v * 1.25, p + u * 0.17, p + u * 0.06 - v * 1.25]:
					titik.append(Vector3(q.x, Denah.tanah(q) + 0.085, q.y))
				for m: int in 3:
					a.segitiga(titik[0], titik[m + 1], titik[m + 2], Vector3.UP)
	# Tanah yang sama, tetapi terlindas: gelap di dasar, lebih terang di bibirnya.
	a.pakai(Tukang.PAHAT, Color.WHITE, 0.55)
	for i: int in RODA:
		var j: Array = JALAN[i]
		for s: float in [-0.62, 0.62]:
			var lalu: Array[Vector3] = []
			for m: int in j.size() - 1:
				var arah: Vector2 = ((j[m + 1] as Vector2) - (j[m] as Vector2)).normalized()
				var ruas: int = maxi(1, int((j[m] as Vector2).distance_to(j[m + 1]) / 0.9))
				for r: int in ruas + 1:
					var f: float = float(r) * 2.3 + float(m) * 7.0 + s
					# Menipis lalu hilang di tempat yang keras, bukan terpotong.
					var tebal: float = (0.035 + 0.035 * Tukang.acak(f + 1.7)) * clampf(Tukang.acak(f) * 4.0 - 0.4, 0.0, 1.0)
					var c: Vector2 = (j[m] as Vector2).lerp(j[m + 1], float(r) / float(ruas)) + arah.orthogonal() * (s + 0.12 * sin(float(r) * 0.9 + float(i) + s))
					var kini: Array[Vector3] = []
					for w: float in [-tebal, tebal]:
						var q: Vector2 = c + arah.orthogonal() * w
						kini.append(Vector3(q.x, Denah.tanah(q) + 0.05, q.y))
					if not lalu.is_empty() and petak(c) == n and PETAK[n].has_point(c) and not SERAMBI.has_point(c):
						a.segiempat(lalu[0], kini[0], kini[1], lalu[1], Vector3.UP, ALUR, ALUR, ALUR_TEPI, ALUR_TEPI)
					lalu = kini


static func _seretan(k: Tukang, n: int) -> void:
	for s: Array in SERETAN:
		var o: Vector2 = s[0][0]
		if petak(o) == n:
			k.seret(s[0], float(s[1]), Denah.tanah(o) + 0.095, o.x, 0.3)


static func _jarak_jalan(p: Vector2) -> float:
	var d: float = INF
	for j: Array in JALAN:
		for i: int in j.size() - 1:
			d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, j[i], j[i + 1])))
	return d


## Jarak ke tepi jalan yang berkelok pelan. f: acak 0 sampai 1, hanya sedikit, supaya tepi
## saljunya tidak bergerigi seperti kertas sobek.
static func _jarak_tepi(p: Vector2, f: float) -> float:
	return _jarak_jalan(p) + 0.6 * sin(p.x * 0.83 + 1.7 * sin(p.y * 0.41)) * cos(p.y * 0.71 + 0.9 * sin(p.x * 0.37)) + 0.18 * sin(p.x * 2.1 + p.y * 1.7) + 0.24 * (f - 0.5)


## Bibir saljunya naik turun, dan di beberapa tempat habis sama sekali, supaya tidak seperti
## guntingan kertas dengan garis setebal sama.
static func _bibir(p: Vector3) -> float:
	return BIBIR_SALJU * clampf(0.75 + 1.1 * sin(p.x * 1.3 + 1.6 * sin(p.z * 0.9)) * cos(p.z * 1.1 + 0.8 * sin(p.x * 0.7)), 0.0, 1.7)


static func _tanah(k: Tukang, r: Rect2, alas: float, gali: Array[Rect2]) -> void:
	var a: Adonan = k.bangunan
	var l: float = 1.15
	var gx: Array[float] = []
	var gz: Array[float] = []
	for i: int in ceili(r.size.x / l) + 1:
		gx.append(minf(r.position.x + float(i) * l, r.end.x))
	for i: int in ceili(r.size.y / l) + 1:
		gz.append(minf(r.position.y + float(i) * l, r.end.y))
	for g: Rect2 in gali:
		if g.intersects(r):
			gx.append_array([g.position.x, g.end.x])
			gz.append_array([g.position.y, g.end.y])
	gx = Tukang._rapi(gx, r.position.x, r.end.x)
	gz = Tukang._rapi(gz, r.position.y, r.end.y)
	var titik: Array = []
	var warna: Array = []
	for x: float in gx:
		var baris: Array[Vector3] = []
		var cat: Array[Color] = []
		for z: float in gz:
			var p: Vector2 = Vector2(x, z)
			var f: float = Tukang.acak(roundf(p.x * 2.0) * 1.7 + roundf(p.y * 2.0) * 5.3)
			var u: float = smoothstep(0.1, 3.5, _jarak_tepi(p, f))
			var naik: float = Denah.gunduk(p)
			# Di bawah kolam tanahnya turun, supaya tidak menembus esnya.
			var dasar: float = 0.12 * (1.0 - smoothstep(Denah.KOLAM_JARI - 0.4, Denah.KOLAM_JARI + 0.8, p.distance_to(Denah.KOLAM)))
			baris.append(Vector3(p.x, alas + naik - 0.03 * (1.0 - u) + 0.05 * f * u - dasar, p.y))
			cat.append(Color(Tukang.salju_di(p, naik, f), u))
		titik.append(baris)
		warna.append(cat)
	for i: int in gx.size() - 1:
		for j: int in gz.size() - 1:
			var c: Vector2 = Vector2(gx[i] + gx[i + 1], gz[j] + gz[j + 1]) * 0.5
			var kosong: bool = false
			for g: Rect2 in gali:
				kosong = kosong or g.has_point(c)
			if kosong:
				continue
			var p: Array = [titik[i][j], titik[i + 1][j], titik[i + 1][j + 1], titik[i][j + 1]]
			var w: Array = [warna[i][j], warna[i + 1][j], warna[i + 1][j + 1], warna[i][j + 1]]
			_potong(a, p, w, true)
			_potong(a, p, w, false)


## Bagian salju atau bagian tanah dari satu petak. Alpha warnanya menyimpan tebal salju,
## dan batasnya dipotong miring supaya tepi jalan tidak berbentuk kotak. Tepi saljunya terangkat
## sedikit lalu melandai, jadi terlihat tebal tanpa garis gelap di pinggirnya.
static func _potong(a: Adonan, p: Array, w: Array, salju: bool) -> void:
	var titik: Array[Vector3] = []
	var warna: Array[Color] = []
	var tepi: Array[bool] = []
	for i: int in 4:
		var u: float = (w[i] as Color).a - 0.5
		var v: float = (w[(i + 1) % 4] as Color).a - 0.5
		if (u >= 0.0) == salju:
			titik.append(p[i])
			warna.append(w[i])
			tepi.append(false)
		if (u >= 0.0) != (v >= 0.0):
			var batas: Vector3 = (p[i] as Vector3).lerp(p[(i + 1) % 4], u / (u - v))
			titik.append(batas + Vector3(0, _bibir(batas) if salju else 0.0, 0))
			warna.append((w[i] as Color).lerp(w[(i + 1) % 4], u / (u - v)))
			tepi.append(true)
	if titik.size() < 3:
		return
	a.pakai(P if salju else Tukang.PAHAT, Color.WHITE, 0.3 if salju else 0.55)
	for i: int in warna.size():
		var tebal: float = warna[i].a
		# Di tepi jalan saljunya tipis dan kotor, tanahnya basah, dan di batasnya setengah cair.
		warna[i] = Tukang.SALJU_TIPIS.lerp(Color(warna[i], 0), smoothstep(0.42, 0.98, tebal)) if salju else Color(0.62, 0.57, 0.55, 0).lerp(Color(0.46, 0.43, 0.43, 0), minf(1.0, tebal * 2.4)).lerp(LUMPUR_SALJU, smoothstep(0.28, 0.52, tebal))
	for i: int in range(1, titik.size() - 1):
		a.segitiga(titik[0], titik[i], titik[i + 1], Vector3.UP, warna[0], warna[i], warna[i + 1])
	if not salju:
		return
	var tengah: Vector3 = Vector3.ZERO
	for q: Vector3 in titik:
		tengah += q / float(titik.size())
	for i: int in titik.size():
		var j: int = (i + 1) % titik.size()
		if not (tepi[i] and tepi[j]):
			continue
		var c: Vector3 = (titik[i] + titik[j]) * 0.5
		var luar: Vector3 = ((c - tengah) * Vector3(1, 0, 1)).normalized()
		var kaki: Array[Vector3] = []
		for q: Vector3 in [titik[j], titik[i]]:
			kaki.append(q + luar * (LANDAI * (0.7 + 0.6 * Tukang.acak(roundf(q.x * 4.0) + roundf(q.z * 4.0) * 3.3))) - Vector3(0, _bibir(q) + 0.012, 0))
		a.pakai(Tukang.PAHAT, Color.WHITE, 0.55)
		a.segiempat(titik[i], titik[j], kaki[0], kaki[1], luar + Vector3(0, 0.8, 0), Color(1.3, 1.3, 1.36, 0), Color(1.3, 1.3, 1.36, 0), LUMPUR_SALJU, LUMPUR_SALJU)
		a.pakai(P, Color.WHITE, 0.3)
		# Gumpalan yang lepas dari tepinya.
		var f: float = Tukang.acak(roundf(c.x * 3.0) * 1.9 + roundf(c.z * 3.0) * 4.7)
		if f < 0.34:
			var o: Vector3 = c + luar * (0.1 + 1.1 * f) - Vector3(0, _bibir(c) + 0.015, 0)
			var r: float = 0.06 + 0.3 * absf(f - 0.17)
			a.pakai(P, Tukang.salju_di(Vector2(o.x, o.z), 0.0, f) * Color(0.86, 0.86, 0.88, 1), 0.3)
			a.batang(o, o + Vector3(0.02, 0.03 + r * 0.45, 0.0), [[0.0, r, r * 0.8], [0.6, r * 0.74, r * 0.6], [1.0, r * 0.3, r * 0.24]], 5, [0.62, 0.95, 1.05])
			a.pakai(P, Color.WHITE, 0.3)


# --- Tumbuhan mati ---------------------------------------------------------------------------

## Pohon ek mati: batang berbonggol, dahan patah-patah, salju di sisi atasnya.
static func _pohon(k: Tukang, d: Array) -> void:
	var acak: RandomNumberGenerator = RandomNumberGenerator.new()
	acak.seed = int(d[3]) * 7919
	var b: float = d[2]
	var o: Vector3 = Vector3(d[0], Denah.tanah(Vector2(d[0], d[1])), d[1])
	k.t = Transform3D.IDENTITY
	k.cat(18, Color(0.62, 0.62, 0.7, 0), 0.7)
	for i: int in 5:
		var s: float = TAU * float(i) / 5.0 + acak.randf()
		k.batang(o + Vector3(0, 0.6 * b, 0), o + Vector3(cos(s), -0.05, sin(s)) * 1.0 * b, 0.2 * b, 4, 0.05)
	var p: Vector3 = o
	var arah: Vector3 = Vector3(acak.randf_range(-0.12, 0.12), 1, acak.randf_range(-0.12, 0.12)).normalized()
	var r: float = 0.36 * b
	for i: int in 6:
		var q: Vector3 = p + arah * 1.05 * b
		k.cat(18, Color(0.62, 0.62, 0.7, 0), 0.7)
		k.x.batang(p, q, [[0.0, r], [0.3, r * 0.92], [0.5, r * 1.06], [1.0, r * 0.86]], 6)
		if i >= 1:
			for n: int in 1 if i < 3 else 2:
				var s: float = acak.randf() * TAU
				_dahan(k, q - arah * 0.3, Vector3(cos(s), acak.randf_range(0.15, 0.6), sin(s)).normalized(), r * 0.6, 1.0 * b, 1, acak)
		p = q
		r *= 0.86
		arah = (arah + Vector3(acak.randf_range(-0.26, 0.26), 0.1, acak.randf_range(-0.26, 0.26))).normalized()
	_dahan(k, p, arah, r, 0.9 * b, 1, acak)


static func _dahan(k: Tukang, p: Vector3, arah: Vector3, r: float, l: float, tingkat: int, acak: RandomNumberGenerator) -> void:
	var ruas: int = [0, 4, 3, 2][tingkat]
	for i: int in ruas:
		var q: Vector3 = p + arah * l * acak.randf_range(0.75, 1.15)
		k.cat(18, Color(0.55, 0.55, 0.64, 0), 0.8)
		k.batang(p, q, r, 4 if tingkat < 2 else 3, r * 0.74)
		if tingkat < 3 and absf(arah.y) < 0.75 and r > 0.03:
			k.cat(P, Tukang.SALJU)
			k.batang(p + Vector3(0, r * 0.62, 0), q + Vector3(0, r * 0.5, 0), r * 0.62, 3, r * 0.46)
		if tingkat < 3:
			for n: int in 1 if tingkat == 1 or i == ruas - 1 else 0:
				var s: Vector3 = Vector3(acak.randf_range(-1, 1), acak.randf_range(-0.2, 0.9), acak.randf_range(-1, 1)).normalized()
				_dahan(k, q, (arah * 0.7 + s).normalized(), r * 0.56, l * 0.66, tingkat + 1, acak)
		p = q
		r *= 0.74
		# Tiap ruas membelok tajam, seperti tumbuh menahan angin.
		arah = (arah + Vector3(acak.randf_range(-0.7, 0.7), acak.randf_range(-0.25, 0.5), acak.randf_range(-0.7, 0.7))).normalized()


## Semak kering dan rumput beku yang patah.
static func _semak(k: Tukang, banyak: int, r: Rect2, benih: float) -> void:
	k.t = Transform3D.IDENTITY
	for i: int in banyak:
		var f: float = benih + float(i) * 3.71
		var p: Vector2 = r.position + Vector2(Tukang.acak(f), Tukang.acak(f * 1.7)) * r.size
		var jauh: float = _jarak_jalan(p)
		if jauh < 1.6 or not _bebas(p):
			continue
		var o: Vector3 = Vector3(p.x, Denah.tanah(p), p.y)
		var tinggi: float = 0.3 + 0.7 * Tukang.acak(f * 2.3)
		k.cat(P, Color(0.32, 0.26, 0.2, 0) if i % 3 else Color(0.46, 0.4, 0.28, 0))
		for j: int in 6:
			var s: float = TAU * float(j) / 6.0 + f
			var q: Vector3 = o + Vector3(cos(s) * 0.26, tinggi * (0.6 + 0.4 * Tukang.acak(f + float(j))), sin(s) * 0.26)
			k.batang(o, q, 0.018, 3, 0.006)
			if i % 3 == 0:
				k.batang(q, q + Vector3(cos(s + 1.0) * 0.18, 0.05, sin(s + 1.0) * 0.18), 0.008, 3, 0.002)
		k.cat_salju(o, smoothstep(0.1, 3.5, jauh))
		k.bubut(o, [[0.0, 0.4], [0.07, 0.26, 1.06], [0.12, 0.06, 1.12]], 6)


## Tidak di dalam bangunan, liang, tangga, atau di atas es kolam.
static func _bebas(p: Vector2) -> bool:
	for id: String in ["bangsal", "cuci", "gubuk", "es", "kapel"]:
		if (Denah.RUANG[id]["kotak"] as Rect2).grow(1.2).has_point(p):
			return false
	for r: Rect2 in Denah.celah_teras():
		if r.grow(1.0).has_point(p):
			return false
	return not (Denah.LUBANG.grow(0.6).has_point(p) or Denah.CORONG.grow(0.4).has_point(p) or Denah.SELASAR.grow(0.6).has_point(p) or Denah.KANDANG.grow(0.6).has_point(p) or p.distance_to(Vector2(37.5, 11.5)) < 5.6)


## Lonceng tua di dahan pohon, dan jejak seretan dari corong mayat ke rumah cuci.
static func _lonceng(k: Tukang) -> void:
	k.t = Transform3D.IDENTITY
	k.tali(Vector3(-26.6, Y + 3.2, -3.4), Vector3(-26.6, Y + 2.3, -3.4))
	k.cat(P, Tukang.KUNINGAN)
	k.bubut(Vector3(-26.6, Y + 1.9, -3.4), [[0.0, 0.26], [0.1, 0.2], [0.34, 0.14], [0.42, 0.04]], 8)
	k.x = k.bangunan
	k.seret([Vector2(-23.0, 4.4), Vector2(-27.0, 1.0), Vector2(-32.0, -1.6), Vector2(-35.6, -3.2)], 0.3, Y + 0.05, 31.0, 0.5)
	k.x = k.benda


# --- Kuburan, liang, tembok ------------------------------------------------------------------------

## Perancah tukang atap di gang utara: tumpukan batu, lalu papan di atas tiang. Dari papannya
## ambang jendela arsip terjangkau tangan.
static func _perancah(k: Tukang) -> void:
	var b: Rect2 = Denah.PERANCAH[0][0]
	var t: Rect2 = Denah.PERANCAH[1][0]
	var batu: float = float(Denah.PERANCAH[0][1]) - Y
	var papan: float = float(Denah.PERANCAH[1][1]) - Y
	k.t = Transform3D.IDENTITY
	k.x = k.bangunan
	for j: int in 4:
		for i: int in 4:
			var f: float = float(j) * 5.1 + float(i) * 2.3
			k.cat(Tukang.PAHAT, Tukang.kali(Color(0.95, 0.96, 1.0, 0), 0.8 + 0.3 * Tukang.acak(f)), 0.8)
			k.blok(Vector3(b.position.x + b.size.x * (0.25 + 0.5 * float(i % 2)), Y + batu * (float(j) + 0.5) / 4.0, b.position.y + b.size.y * (0.25 + 0.5 * float(i / 2))), Vector3(b.size.x * 0.49, batu * 0.245, b.size.y * 0.49), Basis(Vector3.UP, (Tukang.acak(f * 1.7) - 0.5) * 0.07))
	k.cat(P, Tukang.SALJU)
	k.blok(Vector3(b.get_center().x, Y + batu + 0.02, b.get_center().y), Vector3(b.size.x * 0.9, 0.05, b.size.y * 0.9), Basis.IDENTITY, 0.9)
	k.cat(Adonan.Sel.LANTAI, Tukang.KAYU)
	for x: float in [t.position.x + 0.1, t.end.x - 0.1]:
		for z: float in [t.position.y + 0.1, t.end.y - 0.1]:
			k.batang(Vector3(x, Y, z), Vector3(x, Y + papan + (0.9 if z < -12.0 else 0.0), z), 0.07, 5)
	k.batang(Vector3(t.position.x + 0.1, Y + 0.3, t.position.y + 0.06), Vector3(t.end.x - 0.1, Y + papan - 0.2, t.position.y + 0.06), 0.05, 4)
	k.batang(Vector3(t.position.x, Y + papan + 0.8, t.position.y + 0.1), Vector3(t.end.x, Y + papan + 0.8, t.position.y + 0.1), 0.045, 4)
	for i: int in 4:
		k.blok(Vector3(t.get_center().x, Y + papan - 0.05, t.position.y + t.size.y * (float(i) + 0.5) / 4.0), Vector3(t.size.x + 0.24, 0.09, t.size.y * 0.235), Basis(Vector3.UP, (Tukang.acak(float(i) * 3.0) - 0.5) * 0.04))
	k.tali(Vector3(t.position.x + 0.1, Y + papan + 0.8, t.position.y + 0.1), Vector3(t.position.x - 0.1, Y + 1.2, t.position.y - 0.1))
	k.cat(Tukang.PETI, Tukang.KAYU, 2.0)
	k.bubut(Vector3(t.position.x + 0.36, Y + papan, t.position.y + 0.4), [[0.0, 0.14, 0.6], [0.26, 0.18], [0.24, 0.15, 0.4]], 8)
	k.x = k.benda


static func _nisan(k: Tukang, n: Array, f: float) -> void:
	k.di(Vector3(n[0], Denah.tanah(Vector2(n[0], n[1])), n[1]), float(n[2]))
	var miring: Basis = Basis.from_euler(Vector3((Tukang.acak(f) - 0.5) * 0.24, 0, (Tukang.acak(f * 2.0) - 0.5) * 0.36))
	match int(n[3]):
		0:
			k.cat(Tukang.PAHAT, Color(1.05, 1.05, 1.02, 0), 1.0)
			k.blok(miring * Vector3(0, 0.45, 0), Vector3(0.72, 0.9, 0.18), miring)
			k.pelat([miring * Vector3(-0.36, 0.9, 0), miring * Vector3(0.36, 0.9, 0), miring * Vector3(0.24, 1.12, 0), miring * Vector3(0, 1.22, 0), miring * Vector3(-0.24, 1.12, 0)], miring * Vector3(0, 0, 0.18))
			Perabot.tengkorak(k, miring * Vector3(0, 0.78, 0.06), 0.0, 1.1)
			k.cat(P, Tukang.SALJU)
			k.blok(miring * Vector3(0, 1.2, 0), Vector3(0.42, 0.1, 0.2), miring, 0.6)
		1:
			k.cat(Adonan.Sel.LANTAI, Color(0.66, 0.58, 0.54, 0))
			k.blok(miring * Vector3(0, 0.75, 0), Vector3(0.14, 1.5, 0.1), miring)
			k.blok(miring * Vector3(0, 1.08, 0.02), Vector3(0.8, 0.13, 0.1), miring * Basis(Vector3.BACK, (Tukang.acak(f * 3.0) - 0.5) * 0.4))
			k.cat(P, Tukang.SALJU)
			k.blok(miring * Vector3(0, 1.17, 0.02), Vector3(0.74, 0.07, 0.12), miring, 0.8)
			k.blok(miring * Vector3(0, 1.53, 0), Vector3(0.16, 0.08, 0.13), miring, 0.6)
		_:
			k.cat(Tukang.PAHAT, Color(1.05, 1.05, 1.02, 0), 1.0)
			k.blok(miring * Vector3(0, 0.42, 0), Vector3(0.4, 0.84, 0.4), miring, 0.7)
			k.cat(P, Tukang.SALJU)
			k.blok(miring * Vector3(0, 0.88, 0), Vector3(0.32, 0.12, 0.32), miring, 0.6)
	# Gundukan kuburnya. Beberapa sudah digali dan petinya kosong.
	if Tukang.acak(f * 5.0) < 0.22 and int(n[3]) == 1:
		k.cat(P, Color(0.06, 0.06, 0.08, 0))
		k.blok(Vector3(0, 0.03, 1.4), Vector3(0.86, 0.06, 1.9))
		k.cat(Tukang.PAHAT, Color(0.5, 0.45, 0.42, 0), 0.9)
		for j: int in 4:
			k.bubut(Vector3(0.95, 0, 0.7 + 0.45 * float(j)), [[0.0, 0.42], [0.2, 0.26], [0.32, 0.06]], 6, float(j))
		k.tempel("peti_tutup", Tukang.letak(Vector3(-0.8, 0.1, 1.4), 0.2, 0.0, 0.5))
	else:
		k.cat_salju(k.t.origin, smoothstep(0.1, 3.5, _jarak_jalan(Vector2(n[0], n[1]))))
		k.x.sambung([_oval(k.t, 0.52, 1.1, 0.0), _oval(k.t, 0.4, 0.95, 0.13), _oval(k.t, 0.14, 0.6, 0.2)], [1.0, 1.08, 1.14])


static func _oval(t: Transform3D, rx: float, rz: float, y: float) -> PackedVector3Array:
	var r: PackedVector3Array = PackedVector3Array()
	for i: int in 8:
		var s: float = TAU * float(i) / 8.0
		r.append(t * Vector3(cos(s) * rx, y, 1.35 + sin(s) * rz))
	return r


## Liang tempat rumah sakit membuang sisa pembedahannya.
static func _liang(k: Tukang) -> void:
	var r: Rect2 = Denah.LUBANG
	var a: Adonan = k.bangunan
	var y0: float = Denah.LUBANG_Y
	a.pakai(Tukang.PAHAT, Color(0.42, 0.36, 0.36, 0), 0.6)
	k.hampar(r, func(x: float, z: float) -> float: return y0 + 0.05 * Tukang.acak(x * 3.0 + z * 7.0), Vector3.UP, 1.2)
	a.pakai(Tukang.PAHAT, Color(0.5, 0.42, 0.4, 0), 0.6)
	for s: Array in [[Vector3(r.position.x, y0, r.position.y), Vector3.RIGHT, Vector3.BACK, r.size.x], [Vector3(r.position.x, y0, r.end.y), Vector3.RIGHT, Vector3.FORWARD, r.size.x], [Vector3(r.position.x, y0, r.position.y), Vector3.BACK, Vector3.RIGHT, r.size.y], [Vector3(r.end.x, y0, r.position.y), Vector3.BACK, Vector3.LEFT, r.size.y]]:
		# Lapisan tanahnya terlihat: gelap di dasar, kemerahan, pucat, lalu tanah hitam di atas.
		var d: float = Y - y0 + 0.02
		k.dinding(s[0], s[1], s[2], s[3], [0.0, d * 0.3, d * 0.52, d * 0.6, d * 0.86, d], [], func(h: float) -> Array: return [Tukang.PAHAT, Color(0.5, 0.42, 0.4, 0) if h < d * 0.3 else Color(0.86, 0.62, 0.5, 0) if h < d * 0.52 else Color(1.1, 1.0, 0.88, 0) if h < d * 0.6 else Color(0.76, 0.6, 0.5, 0) if h < d * 0.86 else Color(0.34, 0.28, 0.26, 0), 0.6], 1.2)
	k.x = k.bangunan
	for i: int in int(Denah.TANJAKAN[1]):
		var o: Vector2 = Denah.TANJAKAN[0]
		var h: float = Y - 0.24 * float(i + 1) - y0
		k.cat(Adonan.Sel.LANTAI, Tukang.KAYU_TUA)
		k.blok(Vector3(o.x - 0.5 * float(i) - 0.25, y0 + h * 0.5, o.y), Vector3(0.5, h, 1.8))
	k.x = k.benda
	for p: Array in [[Vector3(-32.6, y0, 26.2), 0.4], [Vector3(-29.4, y0, 25.8), -0.3], [Vector3(-31.4, y0, 29.6), 1.3], [Vector3(-28.0, y0, 30.2), 0.1]]:
		k.di(p[0], p[1])
		Perabot.tumpuk(k, Vector3(2.2, 0.62, 2.0), (p[0] as Vector3).x * 3.0)
		k.cat(P, Color(0.86, 0.9, 0.92, 0))
		k.bubut(Vector3(0.3, 0.42, 0.1), [[0.0, 0.7], [0.12, 0.4], [0.16, 0.1]], 7)
	k.t = Transform3D.IDENTITY
	k.x = k.bangunan
	for p: Array in [[Vector3(-31.0, y0 + 0.07, 28.0), 2.2], [Vector3(-27.0, y0 + 0.07, 27.4), 1.3]]:
		k.bercak(p[0], p[1], (p[0] as Vector3).x)
	k.x = k.benda
	# Lentera yang dibiarkan menyala di dasarnya, dan tangga untuk turun.
	for p: Vector3 in [Vector3(-28.0, y0 + 0.02, 27.8), Vector3(-33.2, y0 + 0.02, 28.0)]:
		k.di(p, 0.4)
		k.lentera(Vector3.ZERO, 0.0, 2.6, 7.0)
	k.t = Transform3D.IDENTITY
	k.cat(Adonan.Sel.LANTAI, Tukang.KAYU)
	for s: float in [-0.22, 0.22]:
		k.batang(Vector3(-34.2, y0, 26.6 + s), Vector3(-35.1, Y + 0.9, 26.6 + s), 0.035, 5)
	for i: int in 6:
		var v: float = (float(i) + 0.6) / 6.0
		k.batang(Vector3(-34.2, y0, 26.38).lerp(Vector3(-35.1, Y + 0.9, 26.38), v), Vector3(-34.2, y0, 26.82).lerp(Vector3(-35.1, Y + 0.9, 26.82), v), 0.024, 4)
	# Sekop dan pengungkit yang ditinggalkan di bibirnya.
	for i: int in 3:
		var p: Vector3 = Vector3(-23.4 + 0.3 * float(i), Y, 24.6 + 0.9 * float(i))
		k.cat(Adonan.Sel.LANTAI, Tukang.KAYU)
		k.batang(p, p + Vector3(0.1, 1.5, 0.2), 0.024, 5)
		k.cat(P, Tukang.BAJA)
		k.blok(p + Vector3(0, 0.12, 0), Vector3(0.22, 0.32, 0.03))
	for i: int in 10:
		var f: float = float(i) * 2.9
		k.di(Vector3(-36.4 + 1.4 * float(i), Y, 33.0 + 0.7 * Tukang.acak(f)), f)
		k.cat(Tukang.PAHAT, Color(0.6, 0.54, 0.52, 0), 0.7)
		k.bubut(Vector3.ZERO, [[0.0, 0.8], [0.2, 0.55], [0.36, 0.16]], 7)
		k.cat(P, Tukang.SALJU)
		k.bubut(Vector3(0, 0.05, 0), [[0.14, 0.56], [0.3, 0.3], [0.38, 0.06]], 7)
	k.t = Transform3D.IDENTITY


static func _tembok(k: Tukang) -> void:
	var y1: float = Denah.TEMBOK_TINGGI
	var g: float = Denah.GERBANG_LEBAR * 0.5
	var gaya: Callable = func(h: float) -> Array: return [Tukang.BATA, Color(0.86, 0.88, 0.92, 0) if h > 0.6 else Color(0.62, 0.64, 0.7, 0), 0.34]
	for s: Array in [[Vector3(-45, Y, -38), Vector3.RIGHT, Vector3.BACK, 90.0, []], [Vector3(-45, Y, 48), Vector3.RIGHT, Vector3.FORWARD, 90.0, [[45.0 + 2.0 - g, 45.0 + 2.0 + g, 0.0, 3.9]]], [Vector3(-45, Y, -38), Vector3.BACK, Vector3.RIGHT, 86.0, []], [Vector3(45, Y, -38), Vector3.BACK, Vector3.LEFT, 86.0, []]]:
		k.dinding(s[0], s[1], s[2], s[3], [0.0, 0.6, 2.4, y1], s[4], gaya, 3.0)
		var b: Basis = Basis(s[1], Vector3.UP, (s[1] as Vector3).cross(Vector3.UP))
		var n: int = int(float(s[3]) / 6.0)
		for i: int in n + 1:
			var u: float = float(s[3]) * float(i) / float(n)
			if not (s[4] as Array).is_empty() and absf(u - 47.0) < 3.4:
				continue
			var p: Vector3 = (s[0] as Vector3) + (s[1] as Vector3) * u
			k.x = k.bangunan
			k.cat(Tukang.PAHAT, Color(0.95, 0.97, 1.0, 0), 0.6)
			k.blok(p + Vector3(0, y1 * 0.52, 0) + (s[2] as Vector3) * 0.1, Vector3(0.9, y1 * 1.04, 0.6), b)
			k.cat(P, Tukang.SALJU)
			k.blok(p + Vector3(0, y1 * 1.04 + 0.1, 0) + (s[2] as Vector3) * 0.1, Vector3(0.9, 0.22, 0.6), b, 0.6)
			if i < n:
				k.blok(p + (s[1] as Vector3) * 3.0 + Vector3(0, y1 + 0.08, 0) - (s[2] as Vector3) * 0.3, Vector3(5.4, 0.22, 0.9), b, 0.7)
				k.cat(P, Tukang.BESI)
				for j: int in 6:
					k.batang(p + (s[1] as Vector3) * (0.8 + 0.85 * float(j)) + Vector3(0, y1, 0) - (s[2] as Vector3) * 0.2, p + (s[1] as Vector3) * (0.8 + 0.85 * float(j)) + Vector3(0, y1 + 0.8, 0) - (s[2] as Vector3) * 0.2, 0.03, 3, 0.004)
				# Salju yang tertiup ke kaki tembok, tidak sampai menutup jalan di gerbang.
				if not (s[4] as Array).is_empty() and u > 34.0 and u < 56.0:
					continue
				k.cat(P, Tukang.kali(Tukang.SALJU, 0.92))
				k.pelat([p + (s[2] as Vector3) * 1.5, p + (s[1] as Vector3) * 6.0 + (s[2] as Vector3) * 1.2, p + (s[1] as Vector3) * 6.0 + Vector3(0, 0.6, 0), p + Vector3(0, 0.4 + 0.4 * Tukang.acak(u), 0)], Vector3(0, 0.05, 0))
	k.x = k.benda


static func _gerbang(k: Tukang) -> void:
	k.di(Vector3(Denah.GERBANG.x, Y, Denah.GERBANG.y))
	for s: float in [-1.0, 1.0]:
		k.cat(Tukang.PAHAT, Color(1.1, 1.08, 1.06, 0), 0.6)
		k.blok(Vector3(s * 2.9, 2.7, 0.2), Vector3(1.4, 5.4, 1.5), Basis.IDENTITY, 0.94)
		k.blok(Vector3(s * 2.9, 5.5, 0.2), Vector3(1.7, 0.3, 1.8))
		k.cat(P, Tukang.SALJU)
		k.blok(Vector3(s * 2.9, 5.74, 0.2), Vector3(1.6, 0.22, 1.7), Basis.IDENTITY, 0.7)
		# Malaikat bertengkorak yang menunduk di atas tiap tiang.
		k.cat(Tukang.PAHAT, Color(1.2, 1.18, 1.14, 0), 1.2)
		k.bubut(Vector3(s * 2.9, 5.8, 0.2), [[0.0, 0.5], [0.7, 0.32], [1.2, 0.36], [1.4, 0.16]], 7)
		for w: float in [-1.0, 1.0]:
			k.pelat([Vector3(s * 2.9 + w * 0.2, 6.9, 0.4), Vector3(s * 2.9 + w * 0.9, 7.6, 0.6), Vector3(s * 2.9 + w * 0.8, 6.5, 0.6), Vector3(s * 2.9 + w * 0.4, 5.9, 0.4)], Vector3(0, 0, 0.12))
		Perabot.tengkorak(k, Vector3(s * 2.9, 7.1, 0.04), PI, 2.2)
	k.cat(Tukang.PAHAT, Color(1.05, 1.03, 1.0, 0), 0.6)
	k.blok(Vector3(0, 4.3, 0.2), Vector3(5.0, 0.8, 1.2))
	k.cat(P, Tukang.SALJU)
	k.blok(Vector3(0, 4.78, 0.2), Vector3(4.8, 0.2, 1.1), Basis.IDENTITY, 0.8)
	k.gambar(Vector3(0, 4.3, -0.42), Vector3(-1.2, 0, 0), Vector3(0, 0.3, 0), Tukang.PLAKAT, Rect2(0, 0.0, 0.5, 0.25), Color(0.6, 0.52, 0.42, 0.04))
	for s: float in [-1.0, 1.0]:
		k.di(Vector3(Denah.GERBANG.x + s * 2.9, Y + 2.5, Denah.GERBANG.y - 0.8))
		k.lentera(Vector3.ZERO, 0.5, 3.0, 9.0)
	k.t = Transform3D.IDENTITY
	# Tulisan arang orang kota, lihat "gerbang" di kata.gd.
	for i: int in 3:
		k.tulisan(Vector3(Denah.GERBANG.x + 2.9, Y + 1.78 - 0.2 * float(i), Denah.GERBANG.y - 0.56), Vector3.LEFT, Vector3.UP, ["KAMI BUKA", "KALAU LONCENG", "KAPEL BERBUNYI"][i], 0.0165, Color(0.06, 0.05, 0.06, 0))
	k.x = k.benda


## Gagak di tiang gantungan, atap, dan nisan.
static func _gagak(k: Tukang) -> void:
	for g: Array in [[Vector3(26.4, Y + 7.12, 32.8), 0.4], [Vector3(29.6, Y + 7.12, 32.8), -0.8], [Vector3(-2.9, Denah.KAPEL + 9.72, -36.9), 0.2], [Vector3(5.4, Y + 2.74, 29.4), 2.0], [Vector3(-20.4, Denah.MAKAM + 1.3, -16.8), 1.0], [Vector3(-23.6, Y + 1.0, 6.0), 2.6], [Vector3(4.6, Y + 4.86, 48.0), 3.0]]:
		k.di(g[0], g[1])
		k.cat(P, Color(0.055, 0.055, 0.08, 0))
		k.x.batang(k.t * Vector3(0, 0.06, 0.16), k.t * Vector3(0, 0.2, -0.12), [[0.0, 0.02], [0.35, 0.085], [0.75, 0.08], [1.0, 0.05]], 5)
		k.bubut(Vector3(0, 0.2, -0.15), [[-0.03, 0.03], [0.04, 0.055], [0.09, 0.02]], 5)
		k.batang(Vector3(0, 0.23, -0.18), Vector3(0, 0.2, -0.3), 0.022, 4, 0.003)
		k.pelat([Vector3(-0.03, 0.09, 0.12), Vector3(0.03, 0.09, 0.12), Vector3(0.045, 0.03, 0.34), Vector3(-0.045, 0.03, 0.34)], Vector3(0, 0.014, 0))
	k.t = Transform3D.IDENTITY


# --- Langit ---------------------------------------------------------------------------------------------

const SHADER_LANGIT: String = """
shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;
uniform float fajar = 0.0;
varying vec3 arah;
void vertex() { arah = VERTEX; }
void fragment() {
	vec3 d = normalize(arah);
	float dekat = pow(max(dot(d, normalize(vec3(0.5, 0.06, 0.86))), 0.0), 5.0) * (1.0 - smoothstep(0.02, 0.62, d.y));
	vec3 terang = mix(COLOR.rgb * vec3(1.16, 1.1, 1.08), vec3(0.95, 0.62, 0.42), dekat * 0.85);
	ALBEDO = mix(COLOR.rgb, terang, fajar);
}
"""
## Butir salju jatuh di kotak yang selalu mengelilingi kamera.
const SHADER_SALJU: String = """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float t = 0.0;
uniform vec4 kecil[8];
uniform vec4 besar[8];
uniform vec4 lubang_kecil;
uniform vec4 lubang_besar;
const vec3 KOTAK = vec3(26.0, 12.0, 26.0);
void vertex() {
	vec3 p = VERTEX * KOTAK + vec3(t * 0.7 + sin(t * 0.8 + VERTEX.x * 40.0) * 0.4, -t * (1.1 + 0.8 * COLOR.r), t * 0.25 + cos(t * 0.6 + VERTEX.z * 31.0) * 0.4);
	p = mod(p - CAMERA_POSITION_WORLD + KOTAK * 0.5, KOTAK) - KOTAK * 0.5 + CAMERA_POSITION_WORLD;
	float tutup = 0.0;
	for (int i = 0; i < 8; i++) {
		if (all(greaterThan(p, kecil[i].xyz)) && all(lessThan(p, besar[i].xyz))) { tutup = 1.0; }
	}
	if (all(greaterThan(p, lubang_kecil.xyz)) && all(lessThan(p, lubang_besar.xyz))) { tutup = 0.0; }
	vec4 v = VIEW_MATRIX * vec4(p, 1.0);
	v.xy += (UV - 0.5) * (0.035 + 0.03 * COLOR.g) * clamp(-v.z / 4.0, 0.1, 1.0);
	POSITION = tutup > 0.5 ? vec4(2.0, 2.0, 2.0, 1.0) : PROJECTION_MATRIX * v;
}
void fragment() { ALBEDO = vec3(0.82, 0.88, 0.98); }
"""


static func warna_langit(arah: Vector3) -> Color:
	var naik: float = clampf(arah.y, 0.0, 1.0)
	# Senja yang tidak jadi terang: kuning kotor di selatan, abu kebiruan di atas.
	var hangat: float = clampf(arah.z * 0.7 + 0.45 + arah.x * 0.2, 0.0, 1.0)
	var kaki: Color = Color("6b7380").lerp(Color("a48b70"), hangat)
	var tengah: Color = Color("525b69").lerp(Color("75686c"), hangat * 0.8)
	var w: Color = kaki.lerp(tengah, smoothstep(0.0, 0.22, naik)).lerp(Color("28324a"), smoothstep(0.16, 0.75, naik))
	var awan: float = sin(arah.x * 7.0 + arah.z * 3.0 + sin(naik * 19.0) * 0.8) * sin(naik * 26.0 + arah.x * 4.0)
	return w.lightened(0.07 * maxf(0.0, awan)).darkened(0.2 * maxf(0.0, -awan))


## Kubah langit, kota di kejauhan, dan hutan mati di cakrawala. Selalu ikut kamera.
static func langit() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var r: float = 57.0
	var titik: Callable = func(i: int, j: int) -> Vector3:
		var s: float = TAU * float(i) / 40.0
		var n: float = [-0.12, 0.0, 0.05, 0.11, 0.18, 0.27, 0.39, 0.56, 0.8, 1.2, PI * 0.5][j]
		return Vector3(cos(s) * cos(n), sin(n), sin(s) * cos(n))
	for i: int in 40:
		for j: int in 10:
			var p: Array[Vector3] = [titik.call(i, j), titik.call(i + 1, j), titik.call(i + 1, j + 1), titik.call(i, j + 1)]
			a.segiempat(p[0] * r, p[1] * r, p[2] * r, p[3] * r, -p[0], _linear(warna_langit(p[0])), _linear(warna_langit(p[1])), _linear(warna_langit(p[2])), _linear(warna_langit(p[3])))
	# Bukit dan atap kota: dua lapis, yang jauh lebih pucat.
	for lapis: int in 2:
		var jauh: float = 55.0 - 2.0 * float(lapis)
		for i: int in 120:
			var s: float = TAU * float(i) / 120.0
			var e: float = TAU * float(i + 1) / 120.0
			var f: float = float(i) * 1.9 + float(lapis) * 50.0
			var kota: bool = sin(s) > 0.55
			var h: float = 1.6 + 1.4 * sin(s * 3.0 + float(lapis)) + (0.0 if kota else 1.4 * Tukang.acak(f))
			var w: Color = _linear(warna_langit(Vector3(cos(s), 0.03, sin(s))).darkened(0.34 + 0.2 * float(lapis)))
			var p: Vector3 = Vector3(cos(s), 0, sin(s)) * jauh
			var q: Vector3 = Vector3(cos(e), 0, sin(e)) * jauh
			a.segiempat(p + Vector3(0, -8, 0), q + Vector3(0, -8, 0), q + Vector3(0, h, 0), p + Vector3(0, h, 0), -p, w, w, w, w)
			if kota:
				var t: float = h + 1.2 + 2.2 * Tukang.acak(f * 1.3)
				var c: Vector3 = (p + q) * 0.5
				a.segiempat(p + Vector3(0, h, 0), p.lerp(q, 0.86) + Vector3(0, h, 0), p.lerp(q, 0.86) + Vector3(0, t, 0), p + Vector3(0, t, 0), -p, w, w, w, w)
				a.segitiga(p + Vector3(0, t, 0), p.lerp(q, 0.86) + Vector3(0, t, 0), c + Vector3(0, t + 1.3, 0), -p, w, w, w)
				if Tukang.acak(f * 7.0) < 0.12:
					a.segiempat(p.lerp(q, 0.3) + Vector3(0, t, 0), p.lerp(q, 0.55) + Vector3(0, t, 0), p.lerp(q, 0.55) + Vector3(0, t + 3.0, 0), p.lerp(q, 0.3) + Vector3(0, t + 3.0, 0), -p, w, w, w, w)
					a.segitiga(p.lerp(q, 0.22) + Vector3(0, t + 3.0, 0), p.lerp(q, 0.63) + Vector3(0, t + 3.0, 0), p.lerp(q, 0.42) + Vector3(0, t + 7.0, 0), -p, w, w, w)
				if lapis == 1 and Tukang.acak(f * 3.0) < 0.3:
					var l: Color = _linear(Color("e0a050"))
					a.segiempat(p.lerp(q, 0.3) * 0.995 + Vector3(0, h + 0.5, 0), p.lerp(q, 0.4) * 0.995 + Vector3(0, h + 0.5, 0), p.lerp(q, 0.4) * 0.995 + Vector3(0, h + 0.9, 0), p.lerp(q, 0.3) * 0.995 + Vector3(0, h + 0.9, 0), -p, l, l, l, l)
			elif Tukang.acak(f * 2.7) < 0.5:
				# Pohon gundul di punggung bukit.
				var c: Vector3 = p + Vector3(0, h - 0.3, 0)
				for m: int in 5:
					var g: float = (float(m) - 2.0) * 0.5
					var u: Vector3 = Vector3(-sin(s), 0, cos(s)) * g + Vector3(0, 2.2 - absf(g) * 0.5, 0)
					a.segitiga(c + Vector3(-sin(s), 0, cos(s)) * 0.09, c - Vector3(-sin(s), 0, cos(s)) * 0.09, c + u, -p, w, w, w)
	return a.jadi()


static func _linear(w: Color) -> Color:
	return w


## Memberi tahu bahan salju tempat mana saja yang beratap, supaya butirnya tidak ikut turun di
## dalam ruangan waktu pintu atau jendelanya memperlihatkan halaman. Di dekat jendela arsip yang
## tidak berkaca sebagian tetap tertiup masuk.
static func atapi(b: ShaderMaterial) -> void:
	var daftar: Array = [[Denah.GEDUNG, 0.0, Denah.TERITIS], [(Denah.RUANG["kapel"]["kotak"] as Rect2).grow(0.3), Denah.KAPEL, Denah.KAPEL + 8.0],
		[Denah.SELASAR.grow(-0.7), Y, Y + 3.0], [Denah.KANDANG.grow(-0.7), Y, Y + 3.0]]
	for r: Array in [["bangsal", 7.8], ["cuci", 5.8], ["gubuk", 5.0], ["es", 5.4]]:
		daftar.append([(Denah.RUANG[r[0]]["kotak"] as Rect2).grow(0.3), Denah.LUAR_Y, Denah.LUAR_Y + float(r[1])])
	var kecil: PackedVector4Array = PackedVector4Array()
	var besar: PackedVector4Array = PackedVector4Array()
	for d: Array in daftar:
		var r: Rect2 = d[0]
		kecil.append(Vector4(r.position.x, d[1], r.position.y, 0.0))
		besar.append(Vector4(r.end.x, d[2], r.end.y, 0.0))
	b.set_shader_parameter("kecil", kecil)
	b.set_shader_parameter("besar", besar)
	var j: Rect2 = Denah.JENDELA_ARSIP
	b.set_shader_parameter("lubang_kecil", Vector4(j.position.x - 0.4, Denah.ATAS + 0.1, Denah.GEDUNG.position.y, 0.0))
	b.set_shader_parameter("lubang_besar", Vector4(j.end.x + 0.4, Denah.ATAS + 2.9, Denah.GEDUNG.position.y + 2.3, 0.0))


static func salju(banyak: int) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in banyak:
		var f: float = float(i) * 1.37
		var p: Vector3 = Vector3(Tukang.acak(f), Tukang.acak(f * 2.1), Tukang.acak(f * 3.7))
		for u: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0.5, 1)]:
			st.set_color(Color(Tukang.acak(f * 5.0), Tukang.acak(f * 7.0), 0))
			st.set_uv(u)
			st.add_vertex(p)
	return st.commit()
