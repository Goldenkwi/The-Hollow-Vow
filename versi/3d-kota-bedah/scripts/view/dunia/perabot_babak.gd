extends RefCounted
## Perabot untuk babak tengah: lemari peraga guru anatomi, bilik tempat murid bersembunyi,
## susunan tulang yang belum jadi, dan isi Arsip Hukuman. Aturannya sama dengan perabot.gd.

const Tukang := preload("res://versi/3d-kota-bedah/scripts/view/dunia/tukang.gd")
const Perabot := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perabot.gd")
const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")

const P: int = Adonan.Sel.POLOS
const KAYU: int = Adonan.Sel.LANTAI
const PANEL: int = Adonan.Sel.PANEL
const TULANG: int = Adonan.Sel.TULANG
## Laci lemari peraga menurut urutan yang benar: letaknya dari tengah lemari, lalu labelnya.
const LACI: Array = [[0.3, "LENGAN"], [-1.0, "KAKI"], [0.95, "RUSUK"], [-0.35, "RAHANG"]]
const CAT_DAUN: Array[Color] = [Color(0.6, 0.66, 0.62, 0), Color(0.7, 0.5, 0.42, 0)]


## Dua daun kayu jendela. celah: lebar yang tersisa di antaranya.
static func daun_jendela(k: Tukang, p: Vector3, celah: float, w: Color) -> void:
	var lebar: float = 0.43 - celah * 0.5
	for s: float in [-1.0, 1.0]:
		var c: Vector3 = p + Vector3(s * (0.43 - lebar * 0.5), 0, 0.09)
		k.cat(Tukang.PAPAN, w, 1.2)
		k.blok(c, Vector3(lebar, 1.02, 0.045))
		k.cat(P, Tukang.BESI)
		for y: float in [-0.34, 0.34]:
			k.blok(c + Vector3(s * 0.03, y, 0.03), Vector3(lebar * 0.86, 0.05, 0.02))


# --- Lemari peraga -----------------------------------------------------------------------------

static func lemari_peraga(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(PANEL, Color(0.95, 0.74, 0.6, 0), 1.0)
	k.blok(Vector3(0, 0.46, -0.02), Vector3(u.x, 0.92, u.z * 0.84))
	k.cat(KAYU, Color(0.9, 0.7, 0.56, 0))
	k.blok(Vector3(0, u.y - 0.03, 0), Vector3(u.x + 0.1, 0.07, u.z + 0.06))
	k.blok(Vector3(0, 0.05, 0), Vector3(u.x + 0.06, 0.1, u.z + 0.02))
	for l: Array in LACI:
		_muka_laci(k, float(l[0]), 0.21, l[1])
	k.gambar(Vector3(0, 1.9, -u.z * 0.5 + 0.03), Vector3(0.4, 0, 0), Vector3(0, 0.55, 0), Tukang.LEMBAR, Rect2(0, 0, 0.5, 0.5), Color(1.0, 0.94, 0.84, 0.04))
	Perabot.tengkorak(k, Vector3(-1.1, u.y, 0.0), 0.3)
	Perabot.toples(k, Vector3(1.12, u.y, -0.04), 0.1, 0.32, f)
	k.lilin(Vector3(0.66, u.y, 0.08), 0.16)


static func _muka_laci(k: Tukang, x: float, z: float, nama: String) -> void:
	k.cat(KAYU, Color(0.78, 0.6, 0.48, 0))
	k.blok(Vector3(x, 0.7, z), Vector3(0.58, 0.4, 0.04))
	k.cat(P, Tukang.KUNINGAN)
	k.batang(Vector3(x - 0.07, 0.59, z + 0.036), Vector3(x + 0.07, 0.59, z + 0.036), 0.014, 5)
	k.cat(P, Color(0.86, 0.78, 0.6, 0.06))
	k.blok(Vector3(x, 0.77, z + 0.022), Vector3(0.38, 0.13, 0.008))
	k.tulisan(Vector3(x, 0.77, z + 0.028), Vector3.RIGHT, Vector3.UP, nama, 0.0088)


## Laci yang sudah ditarik, dengan contoh tulangnya. ke: nomornya di LACI.
static func laci_terbuka(k: Tukang, ke: int) -> void:
	var x: float = LACI[ke][0]
	k.cat(P, Color(0.04, 0.03, 0.03, 0))
	k.blok(Vector3(x, 0.7, 0.238), Vector3(0.56, 0.38, 0.012))
	k.cat(KAYU, Color(0.7, 0.54, 0.44, 0))
	k.blok(Vector3(x, 0.53, 0.38), Vector3(0.54, 0.03, 0.3))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(x + s * 0.265, 0.64, 0.38), Vector3(0.03, 0.24, 0.3))
	_muka_laci(k, x, 0.54, LACI[ke][1])
	k.cat(TULANG, Color(0.95, 0.9, 0.76, 0), 4.0)
	match ke:
		0, 1:
			for i: int in 2:
				k.x.tulang(k.t * Vector3(x - 0.2, 0.59 + 0.05 * float(i), 0.32 + 0.08 * float(i)), k.t * Vector3(x + 0.2, 0.6 + 0.05 * float(i), 0.4 + 0.03 * float(i)), 0.018 + 0.008 * float(ke))
		2:
			for i: int in 5:
				var z: float = 0.28 + 0.045 * float(i)
				k.batang(Vector3(x - 0.18, 0.57, z), Vector3(x, 0.7, z + 0.01), 0.012, 4)
				k.batang(Vector3(x, 0.7, z + 0.01), Vector3(x + 0.18, 0.57, z), 0.012, 4)
		_:
			Perabot.tengkorak(k, Vector3(x, 0.56, 0.38), 0.2, 0.95)


## Kubah kaca berangka kuningan di atas lemari. Sesudah empat laci benar, ia terangkat.
static func kubah(k: Tukang, buka: bool) -> void:
	var o: Vector3 = Vector3(0, 1.46 if buka else 1.03, 0)
	k.cat(P, Tukang.KUNINGAN)
	k.bubut(Vector3(0, 0.99, 0), [[0.0, 0.27], [0.035, 0.25], [0.04, 0.05]], 10)
	if buka:
		k.batang(Vector3(0, 1.0, -0.21), Vector3(0, 1.98, -0.21), 0.016, 5)
		k.batang(Vector3(0, 1.98, -0.21), Vector3(0, 1.93, 0.0), 0.014, 4)
	for i: int in 6:
		var a: Vector3 = Vector3(cos(TAU * float(i) / 6.0), 0, sin(TAU * float(i) / 6.0)) * 0.2
		var b: Vector3 = Vector3(cos(TAU * float(i + 1) / 6.0), 0, sin(TAU * float(i + 1) / 6.0)) * 0.2
		k.batang(o + a, o + a + Vector3(0, 0.32, 0), 0.007, 3)
		k.batang(o + a + Vector3(0, 0.32, 0), o + Vector3(0, 0.46, 0), 0.007, 3)
		k.batang(o + a, o + b, 0.009, 3)
		var w: Color = Color(0.6, 0.9, 0.86, 0.1)
		k.berkas.append([k.t * (o + a), k.t * (o + b), k.t * (o + b + Vector3(0, 0.32, 0)), k.t * (o + a + Vector3(0, 0.32, 0)), w, w])


# --- Bilik murid ---------------------------------------------------------------------------------

## Bilik kakus di pojok. Pintunya di sisi barat, lihat pintu_bilik().
static func bilik(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(Tukang.PAPAN, Color(0.7, 0.62, 0.56, 0), 0.8)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(0, u.y * 0.5 + 0.07, s * u.z * 0.48), Vector3(u.x, u.y - 0.14, 0.07))
	k.blok(Vector3(-u.x * 0.48, u.y - 0.12, 0), Vector3(0.08, 0.24, u.z))
	k.cat(KAYU, Tukang.KAYU_TUA)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(-u.x * 0.48, u.y * 0.5, s * u.z * 0.47), Vector3(0.12, u.y, 0.12))
	k.cat(KAYU, Tukang.KAYU)
	k.blok(Vector3(u.x * 0.3, 0.26, 0), Vector3(u.x * 0.36, 0.52, u.z * 0.9))
	k.cat(P, Color(0.05, 0.05, 0.05, 0))
	k.bubut(Vector3(u.x * 0.3, 0.525, 0), [[0.0, 0.19], [0.006, 0.19]], 9)


static func pintu_bilik(k: Tukang, buka: bool) -> void:
	var b: Basis = Basis(Vector3.UP, -1.25 if buka else 0.0)
	var engsel: Vector3 = Vector3(-0.82, 0.2, -0.8)
	for i: int in 5:
		k.cat(Tukang.PAPAN, Tukang.kali(Color(1.25, 1.02, 0.86, 0), 0.86 + 0.24 * Tukang.acak(float(i) * 2.3)), 0.8)
		k.blok(engsel + b * Vector3(0, 0.92, 0.166 + 0.312 * float(i)), Vector3(0.05, 1.84, 0.298), b)
	k.cat(KAYU, Tukang.KAYU)
	for y: float in [0.36, 1.5]:
		k.blok(engsel + b * Vector3(-0.045, y, 0.79), Vector3(0.04, 0.13, 1.5), b)
	k.cat(P, Tukang.BESI)
	k.batang(engsel + b * Vector3(-0.07, 0.86, 1.4), engsel + b * Vector3(-0.07, 1.04, 1.4), 0.016, 4)
	if not buka:
		# Lilin murid itu terlihat dari celah bawahnya.
		k.cat(P, Color(1.0, 0.62, 0.26, 0.7))
		k.blok(Vector3(-0.8, 0.12, 0), Vector3(0.02, 0.05, 1.46))
		for i: int in 4:
			k.blok(engsel + Vector3(0.012, 0.92, 0.322 + 0.312 * float(i)), Vector3(0.02, 1.7, 0.012))
		k.halo.append([k.t * Vector3(-0.95, 0.16, 0), 0.6])
		k.halo.append([k.t * Vector3(-0.95, 1.0, 0), 0.8])
		# Ditulis dengan kapur supaya guru yang lewat tidak salah ambil.
		for i: int in 2:
			k.tulisan(Vector3(-0.853, 1.24 - 0.2 * float(i), 0), Vector3.BACK, Vector3.UP, ["JANGAN", "DIBUKA"][i], 0.026, Color(0.92, 0.9, 0.84, 0.16))
		return
	k.lilin(Vector3(0.1, 0.0, 0.5), 0.05, 0.03, false)
	Perabot.lembar(k, Vector3(0.0, 0.012, 0.1), 0.5, Vector2(0.4, 0.28), Tukang.KERTAS, Rect2(0, 0, 0.5, 0.5))


# --- Rumah Tulang ----------------------------------------------------------------------------------

## Rangka raksasa yang belum jadi milik Juru Susun Tulang, terikat di kuda-kuda kayu.
static func susunan(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(KAYU, Tukang.KAYU_TUA)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * u.x * 0.46, u.y * 0.5, -0.12), Vector3(0.12, u.y, 0.12))
		k.batang(Vector3(s * u.x * 0.46, 0.9, -0.1), Vector3(s * u.x * 0.46, 0.0, 0.32), 0.05, 4)
	k.blok(Vector3(0, u.y - 0.08, -0.12), Vector3(u.x * 1.04, 0.14, 0.14))
	k.cat(TULANG, Color(0.95, 0.9, 0.78, 0), 3.0)
	for i: int in 9:
		k.blok(Vector3(0, 0.7 + 0.14 * float(i), -0.03), Vector3(0.16 - 0.006 * float(i), 0.1, 0.14), Basis(Vector3.UP, 0.3 * (Tukang.acak(f + float(i)) - 0.5)), 0.8)
	for s: float in [-1.0, 1.0]:
		for i: int in 6:
			# Sisi kanannya belum selesai.
			if s > 0.0 and i < 3:
				continue
			var y: float = 1.1 + 0.13 * float(i)
			var r: float = 0.42 - 0.035 * absf(float(i) - 2.0)
			k.batang(Vector3(s * 0.06, y + 0.05, -0.04), Vector3(s * r, y, 0.06), 0.024, 5)
			k.batang(Vector3(s * r, y, 0.06), Vector3(s * r * 0.55, y - 0.1, 0.27), 0.022, 5, 0.013)
	k.x.tulang(k.t * Vector3(-0.4, 1.86, 0.0), k.t * Vector3(-0.62, 1.24, 0.06), 0.05)
	k.x.tulang(k.t * Vector3(-0.62, 1.2, 0.06), k.t * Vector3(-0.56, 0.62, 0.2), 0.042)
	k.x.tulang(k.t * Vector3(-0.14, 0.66, 0.0), k.t * Vector3(-0.2, 0.06, 0.08), 0.06)
	Perabot.tengkorak(k, Vector3(0, 1.9, 0.02), 0.0, 1.9)
	k.tali(Vector3(-0.5, u.y - 0.1, -0.1), Vector3(-0.4, 1.86, 0.0), 0.02)
	k.tali(Vector3(0.4, u.y - 0.1, -0.1), Vector3(0.1, 1.8, 0.0), 0.03)
	# Tulang yang belum kebagian tempat, tersusun menurut panjangnya.
	k.cat(TULANG, Color(0.8, 0.75, 0.62, 0), 4.0)
	for i: int in 5:
		k.x.tulang(k.t * Vector3(0.3, 0.05 + 0.02 * float(i % 2), 0.3 - 0.13 * float(i)), k.t * Vector3(0.52 + 0.05 * float(i), 0.05, 0.3 - 0.13 * float(i)), 0.026)


# --- Arsip Hukuman ------------------------------------------------------------------------------------

static func rak_arsip(k: Tukang, u: Vector3, f: float) -> void:
	Perabot._rak(k, u, 5, Color(0.8, 0.68, 0.6, 0))
	for j: int in 5:
		var y: float = 0.115 + float(j) * (u.y - 0.2) / 5.0
		var g: float = f + float(j) * 2.3
		match int(Tukang.acak(g) * 3.0):
			0:
				Perabot.buku(k, Vector3(0, y, 0.03), u.x - 0.24, 0.38, g * 3.0)
			1:
				# Gulungan perkara yang diikat pita.
				for i: int in 9:
					var x: float = (float(i) - 4.0) * u.x * 0.1
					var naik: float = 0.055 + 0.1 * float(int(Tukang.acak(g + float(i)) * 2.0))
					k.cat(Tukang.KERTAS, Color(0.86, 0.78, 0.62, 0), 2.0)
					k.batang(Vector3(x, y + naik, -0.19), Vector3(x, y + naik, 0.2), 0.05, 6)
					k.cat(P, Color(0.46, 0.08, 0.08, 0))
					k.batang(Vector3(x, y + naik, 0.08), Vector3(x, y + naik, 0.11), 0.054, 6)
			_:
				for i: int in 4:
					var x: float = (float(i) - 1.5) * u.x * 0.22
					k.cat(Tukang.PETI, Color(0.74, 0.64, 0.56, 0), 1.6)
					k.blok(Vector3(x, y + 0.17, 0.0), Vector3(0.52, 0.32, 0.38))
					k.gambar(Vector3(x, y + 0.17, 0.195), Vector3(0.13, 0, 0), Vector3(0, 0.07, 0), Adonan.Sel.LABEL)


static func rak_arsip_ganda(k: Tukang, u: Vector3, f: float) -> void:
	var lama: Transform3D = k.t
	for s: float in [0.0, PI]:
		k.t = lama * Transform3D(Basis(Vector3.UP, s), Vector3(0, 0, u.z * 0.25 * (1.0 if s == 0.0 else -1.0)))
		rak_arsip(k, Vector3(u.x, u.y, u.z * 0.5), f + s * 3.0)
	k.t = lama


## Peti bukti perkara Bahan Nomor XVII, dengan tiga cincin kata di bibir depannya.
static func peti_bukti(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(Tukang.PETI, Color(0.72, 0.6, 0.54, 0), 1.2)
	k.blok(Vector3(0, 0.38, 0), Vector3(u.x, 0.76, u.z))
	k.cat(P, Tukang.BESI)
	for x: float in [-1.12, -0.4, 0.4, 1.12]:
		k.blok(Vector3(x, 0.38, 0), Vector3(0.09, 0.78, u.z + 0.03))
	k.blok(Vector3(0, 0.05, 0), Vector3(u.x + 0.06, 0.1, u.z + 0.06))
	var z: float = u.z * 0.5 + 0.07
	for x: float in [-0.8, 0.0, 0.8]:
		k.cat(P, Tukang.KUNINGAN)
		k.x.batang(k.t * Vector3(x - 0.2, 0.62, z), k.t * Vector3(x + 0.2, 0.62, z), [[0.0, 0.1], [0.04, 0.115], [0.96, 0.115], [1.0, 0.1]], 8)
		k.cat(P, Color(0.16, 0.09, 0.04, 0))
		for i: int in 4:
			k.blok(Vector3(x - 0.12 + 0.08 * float(i), 0.62, z + 0.112), Vector3(0.05, 0.07, 0.012))
		k.cat(P, Tukang.BESI)
		for s: float in [-1.0, 1.0]:
			k.blok(Vector3(x + s * 0.235, 0.62, z - 0.01), Vector3(0.05, 0.26, 0.16))
	k.cat(P, Color(0.86, 0.78, 0.6, 0.05))
	k.blok(Vector3(0, 0.3, u.z * 0.5 + 0.02), Vector3(0.5, 0.2, 0.01))
	k.tulisan(Vector3(0, 0.3, u.z * 0.5 + 0.027), Vector3.RIGHT, Vector3.UP, "XVII", 0.017)


static func tutup_peti(k: Tukang, buka: bool) -> void:
	var b: Basis = Basis(Vector3.RIGHT, -1.25 if buka else 0.0)
	var engsel: Vector3 = Vector3(0, 0.76, -0.4)
	k.cat(Tukang.PETI, Color(0.78, 0.64, 0.56, 0), 1.2)
	k.blok(engsel + b * Vector3(0, 0.08, 0.4), Vector3(2.44, 0.16, 0.84), b, 0.96)
	k.cat(P, Tukang.BESI)
	for x: float in [-1.12, -0.4, 0.4, 1.12]:
		k.blok(engsel + b * Vector3(x, 0.085, 0.4), Vector3(0.1, 0.18, 0.87), b)
	if buka:
		k.cat(Adonan.Sel.TIRAI, Color(0.9, 0.8, 0.8, 0), 1.2)
		k.blok(Vector3(0, 0.765, 0), Vector3(2.2, 0.02, 0.66))


## Zirah kesatria di tiang bukti: dadanya penyok, sabuk sumpahnya masih terikat, helmnya
## tidak ada.
static func zirah(k: Tukang, _u: Vector3, _f: float) -> void:
	k.cat(KAYU, Tukang.KAYU_TUA)
	k.bubut(Vector3.ZERO, [[0.0, 0.36], [0.08, 0.34], [0.1, 0.08]], 8)
	k.batang(Vector3(0, 0.08, 0), Vector3(0, 1.74, 0), 0.04, 6)
	k.batang(Vector3(-0.36, 1.48, 0), Vector3(0.36, 1.48, 0), 0.035, 5)
	var baja: Color = Color(0.5, 0.52, 0.58, 0)
	k.cat(P, baja)
	var c: Array[PackedVector3Array] = []
	var g: Array[float] = []
	for r: Array in [[0.98, 0.22, 0.17, 0.7], [1.08, 0.19, 0.15, 0.9], [1.28, 0.24, 0.2, 1.1], [1.44, 0.25, 0.17, 1.0], [1.55, 0.15, 0.11, 0.8]]:
		c.append(Adonan.cincin(k.t * Vector3(0, r[0], 0), Vector3.UP, r[1], r[2], 10, k.t.basis.z))
		g.append(r[3])
	k.x.sambung(c, g)
	for s: float in [-1.0, 1.0]:
		k.cat(P, baja)
		k.bubut(Vector3(s * 0.32, 1.4, 0), [[0.0, 0.14, 0.7], [0.08, 0.13, 1.0], [0.15, 0.05, 1.1]], 8)
		k.pelat([Vector3(s * 0.04, 0.98, 0.17), Vector3(s * 0.22, 0.98, 0.1), Vector3(s * 0.24, 0.66, 0.14), Vector3(s * 0.07, 0.62, 0.21)], Vector3(0, 0, 0.02))
		k.cat(P, Color(0.32, 0.2, 0.13, 0))
		k.blok(Vector3(s * 0.12, 1.5, 0.12), Vector3(0.05, 0.16, 0.02))
	# Sabuk sumpah, dan bekas tusukan di dadanya.
	k.cat(P, Color(0.5, 0.08, 0.09, 0))
	k.bubut(Vector3(0, 1.0, 0), [[0.0, 0.225], [0.09, 0.215]], 10)
	k.blok(Vector3(0.1, 0.84, 0.2), Vector3(0.09, 0.34, 0.015), Basis(Vector3.BACK, 0.12))
	k.cat(P, Color(0.04, 0.03, 0.03, 0))
	k.blok(Vector3(-0.05, 1.3, 0.2), Vector3(0.09, 0.022, 0.02), Basis(Vector3.BACK, 0.4))
