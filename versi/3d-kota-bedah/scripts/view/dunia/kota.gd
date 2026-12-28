extends RefCounted
## Jalan kecil di luar gerbang: tembok sekolah dari sisi luar, delapan rumah yang tertutup,
## lentera, asap cerobong, dan jejak orang biasa. Bentuknya menurut Denah.KOTA_RUMAH.

const Tukang := preload("res://versi/3d-kota-bedah/scripts/view/dunia/tukang.gd")
const Perabot := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perabot.gd")
const Babak := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perabot_babak.gd")
const Perubahan := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perubahan.gd")
const Bangunan := preload("res://versi/3d-kota-bedah/scripts/view/dunia/bangunan.gd")
const Halaman := preload("res://versi/3d-kota-bedah/scripts/view/dunia/halaman.gd")
const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")

const P: int = Adonan.Sel.POLOS
const KAYU: int = Adonan.Sel.LANTAI
const Y: float = Denah.TENGAH
const BATU: Color = Color(0.82, 0.84, 0.88, 0)
const BALOK: Color = Color(0.44, 0.36, 0.32, 0)
const KAPUR: Array[Color] = [Color(0.92, 0.88, 0.8, 0), Color(0.82, 0.76, 0.68, 0), Color(0.8, 0.82, 0.84, 0), Color(0.9, 0.8, 0.68, 0)]
## Cahaya rumah yang lolos lewat celah daun jendelanya.
const CELAH: Color = Color(1.0, 0.6, 0.24, 0.85)
## Tanah yang kelihatan dari jalan. Petak halaman berhenti di z 48,3.
const TANAH: Rect2 = Rect2(-4.6, 48.3, 13.0, 37.0)
## Salju di tengah jalan yang belum dilindas gerobak. Di sinilah jejaknya terbaca.
const SALJU_JALAN: Color = Color(0.8, 0.84, 0.92, 0)
## Orang biasa yang pulang tadi malam: langkahnya rata.
const LANGKAH: Array[Vector2] = [Vector2(3.9, 56.4), Vector2(2.7, 61.0), Vector2(2.4, 66.6), Vector2(2.0, 73.0), Vector2(2.3, 83.0)]
const UJUNG: float = 84.4
## Lorong di bawah rumah yang melintang di ujung jalan: tengah mulutnya di lantai.
const LORONG: Vector3 = Vector3(2.3, Y, UJUNG)


static func bangun() -> Tukang:
	var k: Tukang = Tukang.new("kota")
	k.di_luar = true
	k.dasar = Color(0.72, 0.76, 0.82)
	for p: Array in Denah.PERABOT["kota"]:
		if p[0] == "tiang_lentera":
			var di: Vector2 = p[1]
			k.lampu.append([Vector3(di.x + 0.64, Y + 2.0, di.y), Tukang.EMAS, 0.0, 8.0, 0.0, 0.9])
	k.lampu.append([LORONG + Vector3(0, 2.2, 1.1), Tukang.EMAS, 0.0, 8.0, 0.0, 1.1])
	var gali: Array[Rect2] = []
	Halaman._tanah(k, TANAH, Y, gali)
	_ambang(k)
	_jejak(k)
	_tembok(k)
	for i: int in Denah.KOTA_RUMAH.size():
		_rumah(k, i)
	_ujung(k)
	k.x = k.benda
	for p: Array in Denah.PERABOT["kota"]:
		Perabot.buat(k, p, Y)
	k.t = Transform3D.IDENTITY
	k.x = k.benda
	Perubahan.sisipkan(k, "kota")
	k.panggang()
	return k


## Ambang batu di bawah gerbang, menutup sambungan tanah halaman dengan tanah kota.
static func _ambang(k: Tukang) -> void:
	var l: float = Denah.GERBANG_LEBAR * 0.25
	k.t = Transform3D.IDENTITY
	k.x = k.bangunan
	for j: int in 3:
		for i: int in 4:
			var f: float = float(j) * 3.7 + float(i) * 1.9 + 0.6
			k.cat(Tukang.PAHAT, Tukang.kali(BATU, 0.62 + 0.24 * Tukang.acak(f)), 0.9)
			k.blok(Vector3(Denah.GERBANG.x + l * (float(i) - 1.5), Y + 0.015 + 0.03 * Tukang.acak(f * 1.3), 47.95 + 0.46 * float(j)), Vector3(l * 0.985, 0.12, 0.45), Basis(Vector3.UP, (Tukang.acak(f * 2.1) - 0.5) * 0.04))


## Tembok sekolah dari luar. Tiang gerbangnya digambar halaman.gd.
static func _tembok(k: Tukang) -> void:
	var g: float = Denah.GERBANG_LEBAR * 0.5
	var o: Vector3 = Vector3(-9.0, Y, 48.86)
	var u: float = Denah.GERBANG.x - o.x
	var gaya: Callable = func(h: float) -> Array: return [Tukang.BATA, Color(0.86, 0.88, 0.92, 0) if h > 0.6 else Color(0.62, 0.64, 0.7, 0), 0.34]
	k.t = Transform3D.IDENTITY
	k.x = k.bangunan
	k.dinding(o, Vector3.RIGHT, Vector3.BACK, 22.0, [0.0, 0.6, 2.4, Denah.TEMBOK_TINGGI], [[u - g, u + g, 0.0, Denah.TEMBOK_TINGGI]], gaya, 3.0)
	k.timbunan(o, Vector3.RIGHT, Vector3.BACK, 22.0, [[u - g - 0.4, u + g + 0.4]], 4.0)


## Rumah berkerangka kayu. Mukanya ke jalan: empat yang pertama di barat, sisanya di timur.
static func _rumah(k: Tukang, i: int) -> void:
	var r: Rect2 = Denah.KOTA_RUMAH[i][0]
	var h: float = Denah.KOTA_RUMAH[i][1]
	var s: float = 1.0 if i < 4 else -1.0
	var muka: float = r.end.x if s > 0.0 else r.position.x
	var l: float = r.size.y
	var f: float = float(i) * 7.3 + 1.0
	var w: Color = KAPUR[i % KAPUR.size()]
	var gaya: Callable = func(t: float) -> Array: return [Tukang.PAHAT, BATU, 0.7] if t < 0.7 else [Tukang.PLESTER, w, 0.5]
	var baris: Array = [0.0, 0.7, 2.7, h]
	k.t = Transform3D.IDENTITY
	k.x = k.bangunan
	k.dinding(Vector3(muka, Y, r.position.y), Vector3.BACK, Vector3(s, 0, 0), l, baris, [], gaya, 1.5)
	for sisi: float in [-1.0, 1.0]:
		k.dinding(Vector3(r.position.x, Y, r.position.y if sisi < 0.0 else r.end.y), Vector3.RIGHT, Vector3(0, 0, sisi), r.size.x, baris, [], gaya, 2.4)
	Bangunan._atap(k, r, Y + h, l * 0.42, "pelana", [Tukang.PLESTER, w, 0.5], f)
	if i in [2, 5]:
		var c: Vector3 = Vector3(r.get_center().x + s * 0.8, Y + h + l * 0.42 - 0.9, r.get_center().y + 1.3)
		k.t = Transform3D.IDENTITY
		k.x = k.bangunan
		k.cat(Tukang.BATA, Color(0.9, 0.72, 0.66, 0), 0.6)
		k.blok(c + Vector3(0, 0.7, 0), Vector3(0.7, 2.6, 0.7), Basis.IDENTITY, 0.94)
		k.blok(c + Vector3(0, 2.0, 0), Vector3(0.84, 0.16, 0.84))
		_asap(k, c + Vector3(0, 2.1, 0), f)
	# Di dalam rumahnya: x sejajar jalan, z ke jalan.
	k.x = k.bangunan
	k.di(Vector3(muka, Y, r.get_center().y), s * PI * 0.5)
	var ruas: int = 5 if i in [2, 5] else maxi(3, roundi(l / 1.9))
	var lebar: float = l / float(ruas)
	var pintu: int = 2 if i == 5 else 3 if i == 2 else 1 + i % (ruas - 1)
	k.cat(KAYU, BALOK)
	for t: float in [0.74, 2.66, h - 0.1]:
		k.blok(Vector3(0, t, 0.04), Vector3(l, 0.2, 0.16))
	for j: int in ruas + 1:
		k.blok(Vector3(-l * 0.5 + lebar * float(j), h * 0.5 + 0.35, 0.03), Vector3(0.18, h - 0.7, 0.14))
	for j: int in ruas:
		var x: float = -l * 0.5 + lebar * (float(j) + 0.5)
		if j == pintu:
			_pintu(k, x, i == 5)
		else:
			_jendela(k, Vector3(x, 1.72, 0.0), f + float(j))
		# Jendela atas rumah ketiga dibuat perubahan.gd, karena orangnya menutupnya.
		if h > 4.7 and not (i == 2 and j == 2):
			_jendela(k, Vector3(x, 3.62, 0.0), f + float(j) * 2.7 + 5.0)
	k.t = Transform3D.IDENTITY
	var tengah: float = l * 0.5 - s * (-l * 0.5 + lebar * (float(pintu) + 0.5))
	k.timbunan(Vector3(muka, Y, r.position.y), Vector3.BACK, Vector3(s, 0, 0), l, [[tengah - 0.9, tengah + 0.9]], f)


static func _jendela(k: Tukang, p: Vector3, f: float) -> void:
	k.cat(KAYU, Tukang.kali(BALOK, 1.15))
	k.blok(p + Vector3(0, 0, 0.02), Vector3(0.98, 1.16, 0.08))
	k.blok(p + Vector3(0, -0.62, 0.1), Vector3(1.1, 0.09, 0.26))
	var hidup: bool = Tukang.acak(f * 1.9) < 0.55
	k.cat(P, CELAH if hidup else Color(0.05, 0.05, 0.06, 0))
	k.blok(p + Vector3(0, 0, 0.055), Vector3(0.84, 1.0, 0.02))
	Babak.daun_jendela(k, p, 0.05 + 0.05 * Tukang.acak(f), Babak.CAT_DAUN[int(f) % 2])
	if hidup:
		k.halo.append([k.t * (p + Vector3(0, 0, 0.2)), 0.55])
	k.cat(P, Tukang.SALJU)
	k.blok(p + Vector3(0, -0.55, 0.13), Vector3(0.96, 0.07, 0.18), Basis.IDENTITY, 0.8)


## rumahnya: pintu yang bisa diketuk, dengan sepasang sepatu yang masih menunggu pemiliknya.
static func _pintu(k: Tukang, x: float, rumahnya: bool) -> void:
	k.cat(Tukang.PAHAT, BATU, 0.8)
	k.blok(Vector3(x, 0.04, 0.2), Vector3(1.5, 0.08, 0.42))
	k.cat(KAYU, Tukang.kali(BALOK, 1.1))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(x + s * 0.6, 1.2, 0.08), Vector3(0.18, 2.4, 0.2))
	k.blok(Vector3(x, 2.42, 0.08), Vector3(1.4, 0.2, 0.22))
	k.cat(Tukang.PAPAN, Color(0.78, 0.5, 0.4, 0) if rumahnya else Color(0.56, 0.52, 0.5, 0), 0.9)
	k.blok(Vector3(x, 1.2, 0.05), Vector3(1.04, 2.24, 0.08))
	k.cat(P, Tukang.BESI)
	for y: float in [0.5, 1.9]:
		k.blok(Vector3(x - 0.1, y, 0.1), Vector3(0.8, 0.07, 0.02))
	k.batang(Vector3(x + 0.36, 1.24, 0.1), Vector3(x + 0.36, 1.08, 0.14), 0.022, 5)
	# Cahaya dari bawah pintunya: ada orang di dalam.
	k.cat(P, CELAH)
	k.blok(Vector3(x, 0.1, 0.1), Vector3(0.96, 0.035, 0.02))
	k.halo.append([k.t * Vector3(x, 0.16, 0.3), 0.6])
	if not rumahnya:
		return
	k.cat(P, Color(0.17, 0.1, 0.07, 0))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(x - 0.5 + s * 0.07, 0.12, 0.28), Vector3(0.1, 0.08, 0.26))
		k.blok(Vector3(x - 0.5 + s * 0.07, 0.2, 0.2), Vector3(0.1, 0.14, 0.1))
	k.cat(P, Tukang.BESI)
	k.batang(Vector3(x + 0.9, 2.5, 0.0), Vector3(x + 0.9, 2.5, 0.34), 0.02, 4)
	k.lentera(Vector3(x + 0.9, 1.86, 0.32), 0.14, 2.2, 6.0)


static func _asap(k: Tukang, p: Vector3, f: float) -> void:
	var lalu: Vector3 = p
	for i: int in 5:
		var u: float = float(i + 1) / 5.0
		var kini: Vector3 = p + Vector3(0.5 * u + 1.9 * u * u, 4.6 * u, 0.5 * sin(u * 4.0 + f))
		var a: float = 0.26 + 0.9 * (u - 0.2)
		var b: float = 0.26 + 0.9 * u
		for ke: Vector3 in [Vector3.RIGHT, Vector3.BACK]:
			k.berkas.append([lalu - ke * a, lalu + ke * a, kini + ke * b, kini - ke * b, Color(0.5, 0.5, 0.54, 0.2 * (1.2 - u)), Color(0.5, 0.5, 0.54, 0.2 * (1.0 - u))])
		lalu = kini


## Rumah yang melintang di ujung jalan. Jalannya menerus lewat lorong di bawahnya, ke kota
## yang lebih dalam: lentera, satu pintu lagi, dan menara gereja di atas atapnya.
static func _ujung(k: Tukang) -> void:
	var gaya: Callable = func(t: float) -> Array: return [Tukang.PAHAT, BATU, 0.7] if t < 0.7 else [Tukang.PLESTER, KAPUR[2], 0.5]
	k.t = Transform3D.IDENTITY
	k.x = k.bangunan
	k.dinding(Vector3(-6.0, Y, UJUNG), Vector3.RIGHT, Vector3.FORWARD, 16.0, [0.0, 0.7, 2.7, 5.4], [[7.0, 9.6, 0.0, 3.1]], gaya, 1.4)
	Bangunan._atap(k, Rect2(-6.0, UJUNG, 16.0, 5.0), Y + 5.4, 2.6, "pelana", [Tukang.PLESTER, KAPUR[2], 0.5], 31.0)
	# Dari sini x ke kiri orang yang menghadap ke sana, z ke arah jalan.
	k.di(Vector3(2.0, Y, UJUNG), PI)
	k.cat(KAYU, BALOK)
	for t: float in [3.3, 5.28]:
		k.blok(Vector3(0, t, 0.04), Vector3(16.0, 0.22, 0.18))
	for i: int in 9:
		k.blok(Vector3(float(i) * 2.0 - 8.0, 4.28, 0.03), Vector3(0.18, 1.9, 0.14))
	for i: int in 8:
		_jendela(k, Vector3(float(i) * 2.0 - 7.0, 4.24, 0.0), 3.0 + float(i) * 1.37)
	for x: float in [-6.4, -4.2, 3.4, 5.8]:
		_jendela(k, Vector3(x, 1.72, 0.0), 9.0 + x)
	# Lorongnya: kusen batu, dinding, balok langit-langit, dan tanah yang menerus.
	k.di(LORONG, PI)
	k.cat(Tukang.PAHAT, BATU, 0.7)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * 1.44, 1.5, 0.02), Vector3(0.36, 3.0, 0.44))
	k.blok(Vector3(0, 3.06, 0.02), Vector3(3.3, 0.34, 0.46))
	var a: Adonan = k.bangunan
	a.pakai(Tukang.BATA, Color(0.7, 0.68, 0.7, 0), 0.5)
	for s: float in [-1.0, 1.0]:
		a.segiempat(k.t * Vector3(s * 1.3, 0, 0), k.t * Vector3(s * 1.3, 0, -5.0), k.t * Vector3(s * 1.3, 3.0, -5.0), k.t * Vector3(s * 1.3, 3.0, 0), Vector3(s, 0, 0))
	a.pakai(Tukang.PAHAT, Color(0.5, 0.47, 0.46, 0), 0.55)
	a.segiempat(k.t * Vector3(-4.0, 0.01, 0), k.t * Vector3(4.0, 0.01, 0), k.t * Vector3(4.0, 0.01, -9.0), k.t * Vector3(-4.0, 0.01, -9.0), Vector3.UP)
	a.pakai(KAYU, Tukang.kali(BALOK, 0.8), 1.0)
	a.segiempat(k.t * Vector3(-1.4, 3.0, 0), k.t * Vector3(1.4, 3.0, 0), k.t * Vector3(1.4, 3.0, -5.0), k.t * Vector3(-1.4, 3.0, -5.0), Vector3.DOWN)
	k.cat(KAYU, BALOK)
	for i: int in 4:
		k.blok(Vector3(0, 2.92, -0.8 - 1.2 * float(i)), Vector3(2.6, 0.18, 0.2))
	k.lentera(Vector3(0, 2.1, -1.1), 0.3, 0.0)
	# Rumah berikutnya, kelihatan sepotong dari mulut lorong.
	k.dinding(Vector3(-2.0, Y, UJUNG + 8.6), Vector3.RIGHT, Vector3.FORWARD, 8.6, [0.0, 0.7, 2.7, 4.4], [], gaya, 1.6)
	k.di(LORONG + Vector3(0, 0, 8.6), PI)
	_pintu(k, 0.5, false)
	for x: float in [-1.1, 2.2]:
		_jendela(k, Vector3(x, 1.72, 0.0), 1.0)
	_menara_jauh(k)
	for i: int in 2:
		var z: float = 81.4 + 6.4 * float(i)
		k.berkas.append([Vector3(-4, Y, z), Vector3(8, Y, z), Vector3(8, Y + 3.4, z), Vector3(-4, Y + 3.4, z), Color(0.42, 0.48, 0.6, 0.09), Color(0.42, 0.48, 0.6, 0.0)])


## Gereja di kota yang lebih dalam, tinggal bayangan di langit. Kameranya melihat sampai 60
## meter, jadi letaknya masih terjangkau dari gerbang.
static func _menara_jauh(k: Tukang) -> void:
	k.t = Transform3D.IDENTITY
	k.x = k.bangunan
	var o: Vector3 = Vector3(0.9, Y, 97.0)
	k.cat(P, Color(0.1, 0.1, 0.15, 0))
	k.blok(o + Vector3(0, 7.0, 0), Vector3(3.4, 14.0, 3.4))
	k.blok(o + Vector3(0, 14.1, 0), Vector3(4.0, 0.4, 4.0))
	k.bubut(o + Vector3(0, 14.2, 0), [[0.0, 2.5], [1.0, 1.7], [9.0, 0.04]], 4)
	k.batang(o + Vector3(0, 23.0, 0), o + Vector3(0, 24.6, 0), 0.08, 4)
	k.blok(o + Vector3(0, 24.0, 0), Vector3(0.9, 0.13, 0.13))
	for s: float in [-1.0, 1.0]:
		k.bubut(o + Vector3(s * 1.7, 14.2, -1.7), [[0.0, 0.3], [1.6, 0.03]], 4)
	k.pelat([o + Vector3(1.0, 7.4, 2.0), o + Vector3(9.0, 7.4, 2.0), o + Vector3(9.0, 11.4, 2.0), o + Vector3(1.0, 11.4, 2.0)], Vector3(0, 0, 0.2))


## Bekas sepatu biasa: tumit dan tapak, jaraknya sama dari awal sampai akhir.
static func _jejak(k: Tukang) -> void:
	var a: Adonan = k.bangunan
	var n: int = 0
	var lalu: Array[Vector3] = []
	a.pakai(P, Color.WHITE, 0.3)
	for i: int in LANGKAH.size() - 1:
		var arah: Vector2 = (LANGKAH[i + 1] - LANGKAH[i]).normalized()
		var v: Vector2 = arah.orthogonal()
		for j: int in int(LANGKAH[i].distance_to(LANGKAH[i + 1]) / 0.8) + 1:
			n += 1
			var o: Vector2 = LANGKAH[i] + arah * 0.8 * float(j)
			var kini: Array[Vector3] = []
			for l: float in [-0.3 - 0.55 * Tukang.acak(float(n) * 1.9), 0.0, 0.3 + 0.55 * Tukang.acak(float(n) * 2.7)]:
				kini.append(Vector3(o.x + v.x * l, Y + 0.035, o.y + v.y * l))
			if not lalu.is_empty():
				for m: int in 2:
					var kiri: Color = SALJU_JALAN if m == 1 else Tukang.SALJU_TIPIS
					var kanan: Color = Tukang.SALJU_TIPIS if m == 1 else SALJU_JALAN
					a.segiempat(lalu[m], kini[m], kini[m + 1], lalu[m + 1], Vector3.UP, kiri, kiri, kanan, kanan)
			lalu = kini
	a.pakai(P, Color(0.3, 0.33, 0.41, 0), 1.0)
	n = 0
	for i: int in LANGKAH.size() - 1:
		var arah: Vector2 = (LANGKAH[i + 1] - LANGKAH[i]).normalized()
		var v: Vector2 = arah.orthogonal()
		for j: int in int(LANGKAH[i].distance_to(LANGKAH[i + 1]) / 0.7):
			n += 1
			var o: Vector2 = LANGKAH[i] + arah * 0.7 * float(j) + v * (0.11 if n % 2 else -0.11)
			for b: Vector3 in [Vector3(-0.15, -0.06, 0.036), Vector3(-0.02, 0.15, 0.048)]:
				var q: Array[Vector3] = []
				for t: Vector2 in [Vector2(b.x, -b.z), Vector2(b.y, -b.z * 0.8), Vector2(b.y, b.z * 0.8), Vector2(b.x, b.z)]:
					var d: Vector2 = o + arah * t.x + v * t.y
					q.append(Vector3(d.x, Y + 0.05, d.y))
				a.segiempat(q[0], q[1], q[2], q[3], Vector3.UP)
