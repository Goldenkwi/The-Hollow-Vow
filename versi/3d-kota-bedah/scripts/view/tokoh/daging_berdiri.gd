extends RefCounted
## Daging Lo, bentuk berdiri: daging yang sama, tetapi sekarang ditopang tulang curian
## yang diikat di luar ototnya dengan urat. Tulangnya hampir benar letaknya: kaki kirinya
## dibidai dari dua tulang patah, dan separuh tengkoraknya menonjol keluar dari muka.
## Kulitnya sendiri dipakai sebagai jubah, lengkap dengan muka dan lengan yang kosong.
##
## Pose serangannya ditulis menurut dunia lewat _pose, supaya letak bilahnya mudah dibaca.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")
const Tulang := preload("res://versi/3d-kota-bedah/scripts/view/tulang.gd")
const Tengkorak := preload("res://versi/3d-kota-bedah/scripts/view/tengkorak.gd")
const Daging := preload("res://versi/3d-kota-bedah/scripts/view/tokoh/daging.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 0.98, "paha_x": 0.105, "paha_y": -0.03, "paha": 0.45, "betis": 0.45, "mata_kaki": 0.07,
	"pinggang": 0.09, "bahu_x": 0.2, "bahu_y": 0.4, "leher": Vector3(0.0, 0.585, -0.055), "lengan": 0.34, "hasta": 0.34, "genggam": 0.085,
}
const TINGGI: float = 1.9
const LANGKAH: float = 1.6
const NYALA: float = 0.0
const PANJANG_SENJATA: float = 1.0
const PAPAN: Array = [["jalan", 0.0, 180.0], ["jalan", 0.25, 20.0], ["tebas_1", 1.0, 200.0], ["tebas_1", 1.75, 215.0], ["tebas_2", 1.0, 165.0], ["tusuk", 1.0, 232.0], ["tusuk", 1.35, 215.0], ["bangkit", 0.8, 194.0], ["limbung", 0.0, 150.0]]

const POLOS: Color = Color(1, 1, 1, 0)
## Pinggul dan paha lebih redup dari dada, supaya mata jatuh ke muka dan lengan pedangnya.
const TENGAH: Color = Color(0.68, 0.54, 0.6)
const BESAR: float = 1.13
## Dua warna tulang, karena pemiliknya bukan orang yang sama.
const GADING: Color = Color(1.0, 0.97, 0.9, 0.0)
const TUA: Color = Color(0.93, 0.82, 0.62, 0.0)
## Tulang kaki satu tingkat lebih redup, supaya tengkorak dan tangan pedangnya paling terang.
const GADING_KAKI: Color = Color(0.64, 0.6, 0.56, 0.0)
const TUA_KAKI: Color = Color(0.56, 0.48, 0.37, 0.0)
## Mulutnya mulai tepat di bawah gigi tengkorak, dan dagunya maju.
const MULUT: Dictionary = {
	"m0": Vector3(0, -0.066, -0.1), "m1": Vector3(0.03, -0.07, -0.095), "m2": Vector3(0.05, -0.108, -0.084), "m3": Vector3(0.047, -0.19, -0.084), "m4": Vector3(0.024, -0.236, -0.098), "m5": Vector3(0, -0.243, -0.103),
	"n2": Vector3(0, -0.058, -0.102), "r1": Vector3(0.053, -0.222, -0.058), "r2": Vector3(0.033, -0.276, -0.086), "r3": Vector3(0, -0.288, -0.095)}

## Tulang yang diikat di luar otot: [pangkal, ujung, jari-jari, warna, ikatan]. Pangkal dan
## ujung berisi [derajat keliling, tinggi, jarak dari sumbu]; 0 derajat depan, 90 sisi luar.
## Ikatan berisi [tinggi, jarak permukaan otot di sana].
const PAHA_KA: Array = [[[66.0, 0.02, 0.088], [40.0, -0.45, 0.06], 0.0205, GADING_KAKI, [[-0.12, 0.086]]]]
const PAHA_KI: Array = [
	[[50.0, -0.02, 0.085], [42.0, -0.27, 0.087], 0.0195, TUA_KAKI, []],
	[[24.0, -0.19, 0.092], [14.0, -0.46, 0.058], 0.0185, GADING_KAKI, [[-0.235, 0.09]]]]
const BETIS_KA: Array = [[[-26.0, 0.012, 0.044], [-10.0, -0.455, 0.036], 0.0165, GADING_KAKI, [[-0.14, 0.046]]]]
const BETIS_KI: Array = [
	[[-36.0, -0.02, 0.045], [-22.0, -0.43, 0.036], 0.0115, TUA_KAKI, [[-0.2, 0.045]]],
	[[4.0, -0.03, 0.048], [-2.0, -0.4, 0.039], 0.0105, GADING_KAKI, []]]
const LENGAN_KA: Array = [[[98.0, -0.01, 0.091], [84.0, -0.335, 0.062], 0.0165, GADING, [[-0.16, 0.076]]]]
const HASTA_KA: Array = [
	[[78.0, -0.015, 0.071], [60.0, -0.335, 0.036], 0.0105, GADING, [[-0.12, 0.054]]],
	[[128.0, 0.012, 0.065], [116.0, -0.33, 0.033], 0.0095, TUA, []]]


static func buat() -> Dictionary:
	var lengan: float = float(UKURAN["lengan"])
	var kaki: float = float(UKURAN["paha"])
	return {
		"panggul": Daging.nada(Daging._panggul(), TENGAH), "dada": _dada(), "kepala": Rangka.besarkan(_kepala(), Vector3.ONE * BESAR, Vector3.ZERO, 0.14), "rahang": Rangka.besarkan(_rahang(), Vector3.ONE * BESAR, -Daging.ENGSEL, 0.14),
		"lengan_ka": _bidai(Daging.lengan(1.0, lengan), 1.0, lengan, LENGAN_KA), "lengan_ki": Daging.lengan(-1.0, lengan, 1.04),
		"hasta_ka": _bidai(Daging.hasta(1.0, lengan), 1.0, lengan, HASTA_KA), "hasta_ki": Daging.hasta(-1.0, lengan, 1.04),
		"tangan_ka": _tangan_ka(), "tangan_ki": Daging.tangan(-1.0, Vector3(0.12, -1, -0.1), Vector3(-0.5, 0, -0.85), 1.35),
		"paha_ka": _bidai(Daging.nada(Daging.paha(1.0, kaki), TENGAH), 1.0, kaki, PAHA_KA), "paha_ki": _bidai(Daging.nada(Daging.paha(-1.0, kaki), TENGAH), -1.0, kaki, PAHA_KI),
		"betis_ka": _bidai(Daging.nada(Daging.betis(1.0, kaki, 1.0, true), Daging.JAUH), 1.0, kaki, BETIS_KA), "betis_ki": _bidai(Daging.nada(Daging.betis(-1.0, kaki, 1.0, true), Daging.JAUH), -1.0, kaki, BETIS_KI),
		"telapak_ka": Daging.nada(Rangka.besarkan(Daging.telapak(1.0), Vector3(1.24, 1.05, 1.22), Daging.TAPAK), Daging.BELAKANG), "telapak_ki": Daging.nada(Rangka.besarkan(Daging.telapak(-1.0), Vector3(1.24, 1.05, 1.22), Daging.TAPAK), Daging.BELAKANG),
		"pedang": _pedang(), "jubah": _jubah(false), "jubah_bawah": _jubah(true), "ikatan": _ikatan(),
	}


## Jubahnya hampir sejajar punggung, karena badannya membungkuk. Kalau digantung lurus ke
## bawah, ia menembus pinggul.
static func gantung() -> Dictionary:
	return {
		"jubah": {"pada": "dada", "di": Vector3(0, 0.4, 0.1), "ikut": 0.8, "ayun": 0.5},
		"jubah_bawah": {"pada": "jubah", "di": Vector3(0, PATAH, LIPAT_Z), "ikut": 0.62, "ayun": 1.2, "reaksi": [Vector3(-42, 0, 0), Vector3.ZERO]},
		"ikatan": {"pada": "dada", "di": Vector3(-0.012, 0.272, -0.214), "ikut": 0.45, "ayun": 0.9}}


# --- Tulang curian ----------------------------------------------------------------

static func _titik(s: float, derajat: float, y: float, jarak: float) -> Vector3:
	var k: float = deg_to_rad(derajat)
	return Vector3(sin(k) * s * jarak, y, -cos(k) * jarak)


## Mengikat tulang di luar satu ruas anggota badan.
static func _bidai(ruas: ArrayMesh, s: float, panjang: float, daftar: Array) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.tempel(ruas, Transform3D.IDENTITY)
	for t: Array in daftar:
		var dari: Array = t[0]
		var ke: Array = t[1]
		var r: float = float(t[2])
		a.pakai(Adonan.Sel.TULANG, t[3], 3.2)
		a.tulang(_titik(s, float(dari[0]), float(dari[1]), float(dari[2])), _titik(s, float(ke[0]), float(ke[1]), float(ke[2])), r)
		for i: Array in t[4]:
			var f: float = inverse_lerp(float(dari[1]), float(ke[1]), float(i[0]))
			var k: float = lerpf(float(dari[0]), float(ke[0]), f)
			var luar: float = lerpf(float(dari[2]), float(ke[2]), f) + r
			var l: float = -float(i[0]) / panjang
			var m: float = float(i[1])
			Daging.melingkar(a, s, panjang, [[k - 82.0, l + 0.04, m, 0.009, 0.005], [k - 36.0, l + 0.012, m + 0.004, 0.013, 0.007], [k, l, luar, 0.019, 0.008], [k + 36.0, l - 0.012, m + 0.004, 0.017, 0.007], [k + 82.0, l - 0.04, m, 0.009, 0.005]],
				Daging.URAT, Daging.LEMAK, 0, Daging.TENDON_UV)
	return a.jadi()


const RUSUK_Y: Array[float] = [0.345, 0.29, 0.235, 0.175, 0.32, 0.262]
const RUSUK_RUAS: Array[int] = [7, 7, 7, 6, 7, 7]
const RUSUK_NAIK: Array[float] = [0.012, 0.034, 0.038, 0.038, 0.042, 0.038, 0.03]


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	Daging.batang_badan(a)
	# Saat berdiri, kantong perutnya jatuh ke atas pinggul.
	var perut: Adonan = Adonan.new()
	Daging._perut(perut)
	a.tempel(perut.jadi(), Transform3D(Basis.from_scale(Vector3(1.0, 0.92, 0.72)), Vector3(0, -0.05, 0.016)))
	for i: int in a._v.size():
		var gelap: float = lerpf(1.0, 0.42, smoothstep(0.24, 0.16, a._v[i].y) * smoothstep(0.0, -0.06, a._v[i].z))
		gelap *= lerpf(1.0, 0.46, smoothstep(0.19, 0.1, absf(a._v[i].x)) * smoothstep(-0.02, -0.08, a._v[i].z)) * 0.84
		a._c[i] = Color(a._c[i].r * gelap, a._c[i].g * gelap, a._c[i].b * gelap, a._c[i].a)
	# Empat rusuk di kiri dan dua di kanan, melengkung dari punggung sampai ke tulang dada.
	for i: int in 6:
		var s: float = -1.0 if i < 4 else 1.0
		var titik: Array = []
		var jari: Array = []
		for k: int in RUSUK_RUAS[i]:
			titik.append(Daging.di_badan(Daging.BADAN, 162.0 - 26.0 * float(k), RUSUK_Y[i] - 0.05 * sin(float(k) / 6.0 * PI * 0.72), RUSUK_NAIK[k], s)[0])
			jari.append(Vector2(0.0096, 0.0128) * (0.45 if i == 3 and k == 5 else 1.0))
		# Acuannya ke atas: rusuk di sisi badan sejajar arah depan, jadi acuan biasa memuntirnya.
		Daging.pipa(a, titik, jari, 4, [GADING if i % 2 == 0 else TUA], Adonan.Sel.TULANG, Rect2(0, 0, 0.3, 1), Vector3.UP, PI * 0.25)
	a.pakai(Adonan.Sel.TULANG, GADING, 3.2)
	a.batang(Vector3(0.0, 0.345, -0.166), Vector3(0.0, 0.135, -0.18), [[0.0, 0.026, 0.01], [0.16, 0.021, 0.01], [0.32, 0.016, 0.009], [0.8, 0.021, 0.01], [0.88, 0.009, 0.007], [1.0, 0.005, 0.005]], 5)
	# Urat yang menjahit rusuk itu ke badannya.
	Daging.di_dada(a, Daging.BADAN, -1.0, [[70, 0.33, 0.028, 0.011, 0.006], [72, 0.265, 0.05, 0.014, 0.007], [75, 0.2, 0.048, 0.013, 0.007], [77, 0.13, 0.047, 0.013, 0.007], [80, 0.06, 0.02, 0.01, 0.006]], Daging.URAT, Daging.LEMAK, 0, Daging.TENDON_UV)
	Daging.di_dada(a, Daging.BADAN, -1.0, [[124, 0.34, 0.03, 0.01, 0.006], [126, 0.28, 0.052, 0.012, 0.007], [128, 0.22, 0.05, 0.012, 0.007], [131, 0.12, 0.022, 0.009, 0.006]], Daging.URAT, Daging.LEMAK, 0, Daging.TENDON_UV)
	Daging.di_dada(a, Daging.BADAN, 1.0, [[104, 0.32, 0.03, 0.01, 0.006], [106, 0.25, 0.051, 0.013, 0.007], [108, 0.18, 0.05, 0.012, 0.007], [111, 0.1, 0.022, 0.009, 0.006]], Daging.URAT, Daging.LEMAK, 0, Daging.TENDON_UV)
	# Tiga ruas leher yang mencuat dari tengkuk.
	a.pakai(Adonan.Sel.TULANG, TUA, 3.2)
	for i: int in 3:
		a.balok(Vector3(0, 0.555 + 0.036 * float(i), 0.04 - 0.008 * float(i)), Vector3(0.036, 0.021, 0.04), Basis(Vector3.RIGHT, 0.35), 0.75)
	# Kerah dari kulit yang tergulung, ditarik menyilang dada, dan disemat tulang selangka.
	Daging.pipa(a, [Vector3(-0.222, 0.405, -0.075), Vector3(-0.158, 0.468, -0.02), Vector3(-0.08, 0.5, 0.055), Vector3(0, 0.508, 0.08), Vector3(0.08, 0.5, 0.055), Vector3(0.158, 0.468, -0.02), Vector3(0.222, 0.405, -0.075)],
		[Vector2(0.022, 0.012), Vector2(0.034, 0.02), Vector2(0.038, 0.022), Vector2(0.034, 0.022), Vector2(0.038, 0.022), Vector2(0.034, 0.02), Vector2(0.022, 0.012)], 5, [Daging.KULIT_NADA], Daging.KULIT, Rect2(0, 0, 1, 0.5), Vector3.UP)
	# Dua lengan kulitnya ditarik ke depan dan disimpul di dada, seperti tali jubah.
	for s: float in [-1.0, 1.0]:
		var baris: Array = []
		for b: Array in [[0.232, 0.41, -0.06, 0.03], [0.17, 0.4, -0.135, 0.032], [0.1, 0.335, -0.195, 0.027], [0.012, 0.272, -0.21, 0.016]]:
			var p: Vector3 = Vector3(float(b[0]) * s, float(b[1]), float(b[2]))
			var x: Vector3 = Vector3(0.45 * s, 1, 0).normalized() * float(b[3])
			baris.append([p + x, p + Vector3(0.25 * s, 0, -1).normalized() * 0.013, p - x])
		Daging.kulit_tebal(a, baris, Vector3(0.3 * s, 0.1, -1), Daging.KULIT_NADA, Rect2(0.1, 0.05, 0.8, 0.7), 0.007)
	return a.jadi()


## Menyalin segitiga yang memenuhi syarat dari model lain. syarat menerima titik tengahnya.
static func _salin(a: Adonan, mesh: ArrayMesh, t: Transform3D, nada: Color, syarat: Callable) -> void:
	var isi: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = isi[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = isi[Mesh.ARRAY_NORMAL]
	var c: PackedColorArray = isi[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = isi[Mesh.ARRAY_TEX_UV]
	var sel: PackedVector2Array = isi[Mesh.ARRAY_TEX_UV2]
	var b: Basis = t.basis.orthonormalized()
	for i: int in v.size() / 3:
		if not syarat.call((v[i * 3] + v[i * 3 + 1] + v[i * 3 + 2]) / 3.0):
			continue
		for k: int in range(i * 3, i * 3 + 3):
			a._v.append(t * v[k])
			a._n.append(b * n[k])
			a._c.append(c[k] * nada)
			a._uv.append(uv[k])
			a._s.append(sel[k])


## Muka yang sama dengan bentuk merangkak, tetapi seperempat kanan atasnya sudah robek:
## tengkorak orang lain mendorongnya dari dalam.
static func _kepala() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var titik: Dictionary = Daging.MUKA.merged(MULUT, true)
	for k: String in ["m3", "m4", "m5"]:
		titik[k] = (Daging.MUKA[k] as Vector3) + Vector3(0, 0.012, 0.012)
	# Di sisi tengkorak tidak ada bibir atas: rongga mulutnya langsung mulai dari giginya.
	_salin(a, Daging.kepala(titik), Transform3D.IDENTITY, POLOS, func(p: Vector3) -> bool:
		if p.x > 0.0 and p.z < -0.076 and p.y > -0.125:
			return false
		return p.x < 0.012 or p.y < -0.062 or (p.z > 0.02 and p.y < 0.01))
	a.pakai(Adonan.Sel.POLOS, Daging.HITAM, 1.0)
	a.balok(Vector3(0.012, -0.088, -0.055), Vector3(0.07, 0.07, 0.028))
	_salin(a, Tengkorak.kepala(), Transform3D(Basis.from_scale(Vector3.ONE * 1.05), Vector3(-0.002, 0.004, -0.008)), GADING, func(p: Vector3) -> bool: return p.x > -0.012)
	# Tengkoraknya hanya separuh, jadi bekas potongannya ditutup daging. Tanpa ini,
	# dari samping terlihat celah kosong di bawah ubun-ubun.
	var tepi: PackedVector2Array = PackedVector2Array()
	var isi: Array = Tengkorak.kepala().surface_get_arrays(0)
	for v: Vector3 in isi[Mesh.ARRAY_VERTEX]:
		var p: Vector3 = v * 1.05 + Vector3(-0.002, 0.004, -0.008)
		if absf(p.x) < 0.03 and p.y > 0.02:
			tepi.append(Vector2(p.z, p.y))
	tepi = Geometry2D.convex_hull(tepi)
	var tutup: PackedVector3Array = PackedVector3Array()
	for i: int in tepi.size() - 1:
		tutup.append(Vector3(-0.009, tepi[i].y, tepi[i].x))
	a.pakai(Adonan.Sel.DAGING, Color(0.85, 0.5, 0.5, 0.0), 6.0)
	a._tutup(tutup, Vector3.LEFT, Color(0.72, 0.4, 0.4, 0.0))
	# Kantong mata kiri menutup separuh bawah lubangnya, supaya mulut tetap lubang terbesar.
	for h: Array in [[Vector3(-0.072, 0.012, -0.072), Vector3(-0.042, -0.014, -0.088), Vector3(-0.012, -0.03, -0.106), 0.016], [Vector3(-0.07, -0.02, -0.07), Vector3(-0.044, -0.046, -0.084), Vector3(-0.018, -0.062, -0.1), 0.022]]:
		Daging.otot(a, [[Daging.lorot(h[0]), h[3], 0.007, Vector3(-0.7, 0, -1)], [Daging.lorot(h[1]), h[3], 0.006, Vector3(-0.3, 0, -1)], [Daging.lorot(h[2]), float(h[3]) * 0.8, 0.004, Vector3(0, 0, -1)]], Daging.SEDANG, Daging.OTOT, 0)
	# Helai muka yang masih menahan tengkoraknya.
	Daging.otot(a, [[Vector3(-0.03, 0.106, -0.094), 0.013, 0.007, Vector3(0, 0.3, -1)], [Vector3(0.018, 0.1, -0.108), 0.011, 0.006, Vector3(0.1, 0.2, -1)], [Vector3(0.056, 0.084, -0.09), 0.008, 0.006, Vector3(0.6, 0.1, -0.8)], [Vector3(0.074, 0.062, -0.052), 0.004, 0.004, Vector3(1, 0, -0.2)]], Daging.TERANG)
	Daging.otot(a, [[Vector3(-0.02, 0.066, -0.108), 0.008, 0.006, Vector3(-0.2, 0, -1)], [Vector3(0.012, 0.074, -0.115), 0.006, 0.005, Vector3(0.1, 0, -1)], [Vector3(0.04, 0.072, -0.11), 0.003, 0.004, Vector3(0.3, 0, -1)]], Daging.SEDANG)
	Daging.otot(a, [[Vector3(-0.012, -0.036, -0.122), 0.011, 0.007, Vector3(-0.1, 0, -1)], [Vector3(0.024, -0.024, -0.114), 0.009, 0.007, Vector3(0.2, 0, -1)], [Vector3(0.056, -0.012, -0.094), 0.007, 0.006, Vector3(0.6, 0, -0.8)], [Vector3(0.078, 0.004, -0.05), 0.005, 0.005, Vector3(1, 0, -0.2)]], Daging.TERANG)
	Daging.otot(a, [[Vector3(0.074, 0.008, -0.062), 0.01, 0.006, Vector3(1, 0, -0.3)], [Vector3(0.082, -0.036, -0.056), 0.012, 0.009, Vector3(1, 0, -0.3)], [Vector3(0.09, -0.084, -0.05), 0.014, 0.01, Vector3(1, 0, -0.2)]], Daging.SEDANG)
	return a.jadi()


## Rahangnya tetap daging yang melorot. Separuh giginya menembus keluar.
static func _rahang() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.tempel(Daging.rahang(Daging.MUKA.merged(MULUT, true)), Transform3D.IDENTITY)
	# Di sisi tengkorak rahangnya tulang: naik dari dagu ke sudutnya, lalu ke engselnya.
	var tulang: Array = []
	for p: Vector3 in [Vector3(-0.02, -0.274, -0.098), Vector3(0.018, -0.274, -0.096), Vector3(0.044, -0.248, -0.072), Vector3(0.062, -0.185, -0.036), Vector3(0.07, -0.1, -0.026), Vector3(0.076, -0.014, -0.02)]:
		tulang.append(Daging.lorot(p) - Daging.ENGSEL)
	Daging.pipa(a, tulang, [Vector2(0.006, 0.008), Vector2(0.013, 0.014), Vector2(0.012, 0.016), Vector2(0.01, 0.019), Vector2(0.008, 0.016), Vector2(0.01, 0.01)], 5, [GADING], Adonan.Sel.TULANG, Rect2(0, 0, 0.4, 1), Vector3.RIGHT)
	# Lidah yang terkulai di dalamnya memberi rongga itu kedalaman.
	Daging.pipa(a, [Daging.lorot(Vector3(0.0, -0.17, -0.03)) - Daging.ENGSEL, Daging.lorot(Vector3(0.0, -0.205, -0.062)) - Daging.ENGSEL, Daging.lorot(Vector3(0.008, -0.232, -0.09)) - Daging.ENGSEL, Daging.lorot(Vector3(0.014, -0.25, -0.112)) - Daging.ENGSEL], [Vector2(0.02, 0.008), Vector2(0.021, 0.009), Vector2(0.017, 0.008), Vector2(0.006, 0.004)], 5, [Daging.GELAP, Daging.SEDANG, Daging.SEDANG, Daging.TERANG], Daging.OTOT, Rect2(0.2, 0, 0.4, 1), Vector3.UP)
	a.pakai(Adonan.Sel.POLOS, Color(0.96, 0.88, 0.7, 0.0), 1.0)
	for i: int in 6:
		var x: float = 0.0152 * (float(i) - 2.5)
		var p: Vector3 = Vector3(x, -0.222 + 19.0 * x * x, -0.115 + 0.2 * absf(x))
		a.balok(Daging.lorot(p) - Daging.ENGSEL, Vector3(0.0138, 0.04 if i % 3 == 0 else 0.03, 0.011), Basis(Vector3.UP, -13.0 * x), 0.7)
	return a.jadi()


## Tangan kanan tinggal tulang. Dagingnya hanya sampai telapak dan merambat ke jari.
static func _tangan_ka() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.tempel(Tulang._tangan(1.0, true), Transform3D(Basis.from_scale(Vector3.ONE * 1.22), Vector3.ZERO), GADING)
	Daging.pipa(a, [Vector3(0, 0.014, 0), Vector3(0, -0.014, 0), Vector3(0, -0.05, 0.008), Vector3(0, -0.084, 0.008)], [Vector2(0.02, 0.018), Vector2(0.029, 0.021), Vector2(0.032, 0.014), Vector2(0.024, 0.006)], 6, [Daging.SEDANG, Daging.TERANG, Daging.SEDANG, Daging.GELAP], Daging.OTOT)
	return a.jadi()


## Pedang kesatria yang kusam. Uratnya merambat dari tangan ke pangkal bilah.
static func _pedang() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.tempel(Tulang._pedang(), Transform3D(Basis.from_scale(Vector3(1.2, 1.0, 1.42)), Vector3.ZERO), Color(1.08, 0.94, 0.92, 0.0))
	for i: int in a._c.size():
		# Bilahnya memantulkan sedikit cahaya, supaya tetap terbaca di lantai yang gelap.
		if a._v[i].y < -0.12:
			a._c[i].a = 0.07
	for s: float in [-1.0, 1.0]:
		Daging.otot(a, [[Vector3(0.012 * s, 0.02, -0.004 * s), 0.014, 0.008, Vector3(s, 0, 0)], [Vector3(0.017 * s, -0.09, 0.008 * s), 0.015, 0.009, Vector3(s, 0, 0)], [Vector3(0.011 * s, -0.2, -0.009 * s), 0.01, 0.007, Vector3(s, 0, 0)], [Vector3(0.0095 * s, -0.31 - 0.05 * s, 0.006 * s), 0.002, 0.003, Vector3(s, 0, 0)]], Daging.TERANG if s > 0.0 else Daging.SEDANG)
	return a.jadi()


# --- Jubah dari kulitnya sendiri --------------------------------------------------

## Baris jubah dari bahu ke bawah: [tinggi, setengah lebar, jarak ke belakang, dalam
## lipatan, seberapa jauh sisinya melingkar ke depan].
const JUBAH: Array = [
	[0.08, 0.2, -0.012, 0.006, 0.075], [-0.06, 0.216, 0.058, 0.014, 0.085], [-0.21, 0.208, 0.098, 0.024, 0.08], [-0.37, 0.224, 0.112, 0.034, 0.085], [-0.52, 0.246, 0.14, 0.044, 0.085],
	[-0.66, 0.276, 0.146, 0.052, 0.11], [-0.8, 0.31, 0.182, 0.064, 0.12], [-0.93, 0.35, 0.196, 0.072, 0.13], [-1.08, 0.4, 0.25, 0.078, 0.12]]
## Baris tempat jubahnya patah di pinggul, dan tingginya.
const BARIS_PATAH: int = 4
const PATAH: float = -0.52
const LIPAT_Z: float = 0.1
const JUBAH_KOLOM: int = 6
const JUBAH_TEPI: Array[float] = [0.17, -0.02, 0.1, -0.06, 0.05, -0.03, 0.22]


## Titik di permukaan jubah. u: -1 sisi kiri sampai 1 sisi kanan, y dihitung dari bahu.
static func _di_jubah(u: float, y: float) -> Vector3:
	var i: int = 0
	while i < JUBAH.size() - 2 and y < float(JUBAH[i + 1][0]):
		i += 1
	var f: float = clampf(inverse_lerp(float(JUBAH[i][0]), float(JUBAH[i + 1][0]), y), 0.0, 1.0)
	var b: Array[float] = []
	for k: int in 5:
		b.append(lerpf(float(JUBAH[i][k]), float(JUBAH[i + 1][k]), f))
	var kolom: float = clampf((u + 1.0) * 0.5 * float(JUBAH_KOLOM), 0.0, float(JUBAH_KOLOM))
	var genap: float = 1.0 if int(kolom) % 2 == 0 else -1.0
	return Vector3(u * b[1], y, b[2] + b[3] * lerpf(genap, -genap, kolom - floorf(kolom)) - b[4] * u * u)


static func _jubah(bawah: bool) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var baris: Array = []
	for i: int in range(BARIS_PATAH if bawah else 0, JUBAH.size() if bawah else BARIS_PATAH + 1):
		var r: Array = []
		for k: int in JUBAH_KOLOM + 1:
			var u: float = 2.0 * float(k) / float(JUBAH_KOLOM) - 1.0
			var p: Vector3 = _di_jubah(u, float(JUBAH[i][0]))
			if i == 0:
				p.y -= 0.015 * u * u
			elif i == JUBAH.size() - 1:
				p.y += JUBAH_TEPI[k]
			r.append(p - (Vector3(0, PATAH, LIPAT_Z) if bawah else Vector3.ZERO))
		baris.append(r)
	# Bagian atas turun sedikit melewati patahannya, di sebelah dalam, supaya tidak ada celah.
	if not bawah:
		var sisa: Array = []
		for p: Vector3 in baris.back():
			sisa.append(p + Vector3(0, -0.075, -0.02))
		baris.append(sisa)
	else:
		var naik: Array = []
		for p: Vector3 in baris[0]:
			naik.append(p + Vector3(0, 0.05, 0.004))
		baris.push_front(naik)
	var belah: float = inverse_lerp(float(JUBAH[0][0]), float(JUBAH.back()[0]), PATAH)
	var uv: Rect2 = Rect2(0, belah, 1, 1.0 - belah) if bawah else Rect2(0, 0, 1, belah)
	Daging.lembaran(a, baris, Vector3(0, 0, 1), Daging.KULIT, Daging.KULIT_NADA, Daging.DALAM, Color(0.4, 0.2, 0.3), uv)
	# Lipatan yang masuk ke dalam lebih gelap, dari bahu sampai ke ujungnya.
	for i: int in a._v.size():
		var y: float = a._v[i].y + (PATAH if bawah else 0.0)
		var j: int = 0
		while j < JUBAH.size() - 2 and y < float(JUBAH[j + 1][0]):
			j += 1
		var lebar: float = lerpf(float(JUBAH[j][1]), float(JUBAH[j + 1][1]), clampf(inverse_lerp(float(JUBAH[j][0]), float(JUBAH[j + 1][0]), y), 0.0, 1.0))
		var g: float = 1.14 if roundi((a._v[i].x / lebar + 1.0) * 0.5 * float(JUBAH_KOLOM)) % 2 == 0 else 0.74
		a._c[i] = Color(a._c[i].r * g, a._c[i].g * g, a._c[i].b * g, a._c[i].a)
	# Kedua tepinya terlipat keluar, jadi dari depan kulit pucatnya terlihat di kiri kanan kaki.
	for s: float in [-1.0, 1.0]:
		var lipat: Array = []
		for i: int in baris.size():
			var r: Array = baris[i]
			var tepi: Vector3 = r[0] if s < 0.0 else r.back()
			var lebar: float = (0.05 + 0.1 * float(i + (BARIS_PATAH - 1 if bawah else 0)) / 8.0) * (1.25 if s < 0.0 else 0.85)
			lipat.append([tepi, tepi + Vector3(-s * lebar * 0.55, -0.012, -0.03), tepi + Vector3(-s * lebar, 0.02 if i % 2 else -0.02, -0.014)])
		Daging.lembaran(a, lipat, Vector3(0, 0, -1), Daging.KULIT, Daging.kali(Daging.KULIT_NADA, 0.94), -1, Daging.SEDANG, Rect2(0.3, uv.position.y, 0.4, uv.size.y * 0.8))
	if bawah:
		return a.jadi()
	# Muka lama yang kosong, melar di antara tulang belikatnya.
	for s: float in [-1.0, 1.0]:
		var m: float = 0.022 if s > 0.0 else 0.0
		_lubang_kulit(a, [Vector2(0.024 * s, -0.13 - m), Vector2(0.05 * s, -0.121 - m), Vector2(0.088 * s, -0.148 - m), Vector2(0.092 * s, -0.176 - m * 1.6), Vector2(0.062 * s, -0.17 - m), Vector2(0.03 * s, -0.15 - m)])
	_lubang_kulit(a, [Vector2(-0.044, -0.284), Vector2(-0.014, -0.268), Vector2(0.026, -0.28), Vector2(0.048, -0.32), Vector2(0.05, -0.38), Vector2(0.03, -0.446), Vector2(0.002, -0.45), Vector2(-0.022, -0.4), Vector2(-0.04, -0.34)])
	for x: float in [-0.012, 0.014]:
		_lubang_kulit(a, [Vector2(x - 0.006, -0.236), Vector2(x + 0.005, -0.234), Vector2(x + 0.008, -0.25), Vector2(x - 0.007, -0.251)])
	return a.jadi()


## Lubang di sisi luar jubah: bibir pucat, lalu gelap.
static func _lubang_kulit(a: Adonan, tepi: Array) -> void:
	var c: Vector2 = Vector2.ZERO
	for p: Vector2 in tepi:
		c += p / float(tepi.size())
	var titik: Callable = func(p: Vector2, naik: float) -> Vector3:
		var f: float = clampf(inverse_lerp(-0.1, -0.3, p.y), 0.0, 1.0)
		return _di_jubah(p.x / lerpf(0.215, 0.212, f), p.y) + Vector3(0, 0, naik)
	for i: int in tepi.size():
		var p: Vector2 = tepi[i]
		var q: Vector2 = tepi[(i + 1) % tepi.size()]
		var pl: Vector2 = c + (p - c) * 1.22
		var ql: Vector2 = c + (q - c) * 1.22
		Daging.empat(a, [titik.call(pl, 0.006), titik.call(ql, 0.006), titik.call(q, 0.011), titik.call(p, 0.011)], Vector3.BACK, [Daging.KULIT_NADA, Daging.KULIT_NADA, Daging.PUCAT, Daging.PUCAT], [Vector2(0.2, 0.2), Vector2(0.4, 0.2), Vector2(0.4, 0.4), Vector2(0.2, 0.4)], Daging.LEMAK)
		Daging.tiga(a, [titik.call(p, 0.01), titik.call(q, 0.01), titik.call(c, 0.01)], Vector3.BACK, [Daging.HITAM, Daging.HITAM, Daging.HITAM], [Vector2(0.4, 0.4), Vector2(0.6, 0.4), Vector2(0.5, 0.6)], Adonan.Sel.POLOS)


## Simpul di dada: kedua lengan kulitnya masih utuh sampai ke ujung jari.
static func _ikatan() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	# Simpul tebal, lalu dua telapak kosong yang menjuntai dengan jari menghadap ke bawah.
	Daging.pipa(a, [Vector3(-0.03, 0.018, 0.004), Vector3(-0.012, 0.006, -0.012), Vector3(0.012, -0.006, -0.012), Vector3(0.03, -0.02, 0.004)], [Vector2(0.014, 0.012), Vector2(0.024, 0.02), Vector2(0.024, 0.02), Vector2(0.014, 0.012)], 6, [Daging.kali(Daging.KULIT_NADA, 1.15)], Daging.KULIT, Rect2(0.2, 0.05, 0.5, 0.4))
	for s: float in [-1.0, 1.0]:
		var luar: Vector3 = Vector3(0.25 * s, 0, -1).normalized()
		var arah: Vector3 = Vector3(0.34 * s + 0.05, -1, -0.05).normalized()
		var x: Vector3 = arah.cross(luar).normalized()
		var p0: Vector3 = Vector3(0.006 * s, -0.008, -0.01 - 0.006 * s)
		var n: float = 0.085 if s > 0.0 else 0.13
		Daging.kulit_tebal(a, [
			[p0 + x * 0.013, p0 + luar * 0.01, p0 - x * 0.013], [p0 + arah * n * 0.55 + x * 0.026, p0 + arah * n * 0.55 + luar * 0.012, p0 + arah * n * 0.55 - x * 0.026],
			[p0 + arah * n + x * 0.021, p0 + arah * n + luar * 0.008, p0 + arah * n - x * 0.021], [p0 + arah * (n + 0.05) + x * 0.036, p0 + arah * (n + 0.05) + luar * 0.012, p0 + arah * (n + 0.05) - x * 0.036]], luar, Daging.KULIT_NADA, Rect2(0.2, 0.1, 0.6, 0.6), 0.006)
		for i: int in 5:
			var k: float = float(i) - 2.0
			var p: Vector3 = p0 + arah * (n + (0.045 if i > 0 else 0.015)) + x * k * 0.0155
			var ke: Vector3 = (arah + x * (k * 0.14 - (0.6 if i == 0 else 0.0)) - luar * 0.1 * float(i % 2)).normalized()
			var j: float = 0.088 - absf(k - 0.4) * 0.011
			var w: Vector3 = x * 0.0078
			Daging.lembaran(a, [[p - w, p + w], [p + ke * j * 0.55 - w + luar * 0.008, p + ke * j * 0.55 + w * 0.9 + luar * 0.008], [p + ke * j - w * 0.4, p + ke * j + w * 0.5]], luar, Daging.KULIT, Daging.KULIT_NADA, Daging.DALAM, Daging.SEDANG, Rect2(0.3, 0.1, 0.3, 0.6))
	var besar: Adonan = Adonan.new()
	besar.tempel(a.jadi(), Transform3D(Basis.from_scale(Vector3.ONE * 1.26), Vector3.ZERO), Color(1.62, 1.5, 1.36, 1.0))
	return besar.jadi()


# --- Gerak ------------------------------------------------------------------------

## ka dan ki letak pergelangan di dunia, bilah arahnya di dunia. z positif ke depan.
static func _pose(isi: Dictionary, ka: Vector3, ki: Vector3, bilah: Vector3) -> Array[Vector3]:
	var p: Array[Vector3] = Rangka.tulis(isi)
	p[Rangka.TANGAN_KA] = Daging.raih(p, UKURAN, 1.0, ka)
	p[Rangka.TANGAN_KI] = Daging.raih(p, UKURAN, -1.0, ki)
	p[Rangka.BILAH] = Rangka._balik((Rangka._putar(p[Rangka.PINGGUL_R]) * Rangka._putar(p[Rangka.BADAN_R])).inverse() * Rangka._balik(bilah))
	return p


## Langkah panjang yang pincang: badannya jatuh tiap kali bertumpu di kaki kiri yang
## patah, kepalanya menyusul terlambat, dan pedangnya hampir terseret di belakang.
static func _jalan(u: float, t: float) -> Array[Vector3]:
	var kaki: Callable = func(o: float, angkat: float) -> Vector3:
		var f: float = fposmod(u + o, 1.0)
		if f < 0.58:
			var a: float = f / 0.58
			return Vector3(maxf(0.0, a - 0.72) * 0.16, 0.84 * (0.5 - a), maxf(0.0, a - 0.72) * 90.0 - 12.0 * maxf(0.0, 1.0 - a * 6.0))
		var b: float = (f - 0.58) / 0.42
		return Vector3(0.045 * (1.0 - b) + sin(b * PI) * angkat, 0.84 * lerpf(-0.5, 0.5, smoothstep(0.0, 1.0, b)), lerpf(25.0, -12.0, b))
	var ka: Vector3 = kaki.call(0.0, 0.12)
	var ki: Vector3 = kaki.call(0.5, 0.05)
	var s: float = sin(u * TAU)
	var c: float = cos(u * TAU)
	var telat: float = sin(u * TAU - 0.9)
	return Rangka.tulis({
		"pinggul": Vector3(s * 0.025, -0.12 - 0.045 * maxf(0.0, -s), 0.0), "pinggul_r": Vector3(8, c * 12.0, s * 5.0), "badan": Vector3(16.0 + maxf(0.0, -s) * 6.0, -c * 16.0, 4.0 - s * 8.0),
		"kepala": Vector3(-17, c * 5.0 + sin(t * 1.3) * 5.0, 13.0 + telat * 9.0 + sin(t * 2.1) * 3.0), "lain": Vector3(0, 0.1 + absf(sin(t * 1.9)) * 0.12, 0),
		"ka": Vector3(0.16, -0.5, -0.06 - c * 0.1), "ki": Vector3(-0.08, -0.57, 0.1 + c * 0.24), "bilah": Vector3(0.25, -1.0, -0.35),
		"kaki_ka": Vector3(0.12, 0.07 + ka.x, ka.y), "kaki_ki": Vector3(-0.13, 0.07 + ki.x, ki.y), "telapak": Vector3(ka.z, ki.z, 0)})


## Bilah di atas bahu kanan, lalu menyapu turun ke kiri.
static func _tebas_1(u: float, t: float) -> Array[Vector3]:
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.7, _pose({
		"pinggul": Vector3(0, -0.14, -0.06), "pinggul_r": Vector3(4, -30, 0), "badan": Vector3(4, -28, -4), "kepala": Vector3(-6, 50, 10), "lain": Vector3(0, 0.3, 0),
		"kaki_ka": Vector3(0.2, 0.07, -0.4), "kaki_ki": Vector3(-0.14, 0.07, 0.28)}, Vector3(0.44, 1.52, -0.42), Vector3(-0.14, 1.16, 0.62), Vector3(0.45, 0.85, -0.25))], [1.0, _pose({
		"pinggul": Vector3(0, -0.17, -0.12), "pinggul_r": Vector3(4, -36, 0), "badan": Vector3(6, -36, -5), "kepala": Vector3(-6, 62, 14), "lain": Vector3(0, 0.6, 0),
		"kaki_ka": Vector3(0.2, 0.07, -0.42), "kaki_ki": Vector3(-0.14, 0.07, 0.3)}, Vector3(0.42, 1.58, -0.52), Vector3(-0.1, 1.22, 0.66), Vector3(0.45, 0.8, -0.45))], [1.45, _pose({
		"pinggul": Vector3(0, -0.14, 0.12), "pinggul_r": Vector3(8, -4, 0), "badan": Vector3(18, 2, 0), "kepala": Vector3(-20, 4, 6), "lain": Vector3(0, 0.8, 0.8),
		"kaki_ka": Vector3(0.16, 0.09, -0.3), "kaki_ki": Vector3(-0.15, 0.07, 0.42), "telapak": Vector3(20, 0, 0)}, Vector3(0.2, 1.12, 0.9), Vector3(-0.34, 1.0, 0.1), Vector3(0.55, -0.05, 0.85))], [2.0, _pose({
		"pinggul": Vector3(0, -0.2, 0.16), "pinggul_r": Vector3(10, 30, 0), "badan": Vector3(24, 38, 6), "kepala": Vector3(-14, -56, 0), "lain": Vector3(0, 0.5, 0),
		"kaki_ka": Vector3(0.18, 0.12, -0.2), "kaki_ki": Vector3(-0.16, 0.07, 0.5), "telapak": Vector3(30, 0, 0)}, Vector3(-0.52, 0.86, 0.7), Vector3(-0.5, 0.95, -0.28), Vector3(-0.85, -0.3, -0.35))], [2.35, _pose({
		"pinggul": Vector3(0, -0.21, 0.15), "pinggul_r": Vector3(10, 28, 0), "badan": Vector3(26, 36, 8), "kepala": Vector3(-12, -52, 10), "lain": Vector3(0, 0.3, 0),
		"kaki_ka": Vector3(0.18, 0.11, -0.2), "kaki_ki": Vector3(-0.16, 0.07, 0.5), "telapak": Vector3(26, 0, 0)}, Vector3(-0.5, 0.8, 0.66), Vector3(-0.5, 0.92, -0.24), Vector3(-0.85, -0.4, -0.3))], [3.0, _jalan(0.0, t)]], u)


## Sambungannya dari kiri: tangan melewati bahu kiri, lalu menyapu balik ke kanan.
static func _tebas_2(u: float, t: float) -> Array[Vector3]:
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.65, _pose({
		"pinggul": Vector3(0, -0.18, -0.02), "pinggul_r": Vector3(6, 30, 0), "badan": Vector3(10, 34, 0), "kepala": Vector3(-8, -54, -6), "lain": Vector3(0, 0.3, 0),
		"kaki_ka": Vector3(0.14, 0.07, 0.32), "kaki_ki": Vector3(-0.18, 0.08, -0.34), "telapak": Vector3(0, 14, 0)}, Vector3(-0.38, 1.28, 0.16), Vector3(-0.44, 0.92, -0.3), Vector3(-0.6, 0.55, -0.5))], [1.0, _pose({
		"pinggul": Vector3(0, -0.2, -0.05), "pinggul_r": Vector3(6, 34, 0), "badan": Vector3(10, 40, 0), "kepala": Vector3(-8, -64, -10), "lain": Vector3(0, 0.6, 0),
		"kaki_ka": Vector3(0.14, 0.07, 0.34), "kaki_ki": Vector3(-0.18, 0.09, -0.36), "telapak": Vector3(0, 18, 0)}, Vector3(-0.4, 1.33, 0.09), Vector3(-0.42, 0.9, -0.36), Vector3(-0.5, 0.6, -0.62))], [1.45, _pose({
		"pinggul": Vector3(0, -0.16, 0.14), "pinggul_r": Vector3(8, 6, 0), "badan": Vector3(16, 4, 0), "kepala": Vector3(-20, -6, 0), "lain": Vector3(0, 0.8, 0.8),
		"kaki_ka": Vector3(0.16, 0.07, 0.42), "kaki_ki": Vector3(-0.18, 0.1, -0.28), "telapak": Vector3(0, 24, 0)}, Vector3(0.02, 1.16, 0.92), Vector3(-0.42, 1.0, 0.1), Vector3(-0.5, 0.1, 0.86))], [2.0, _pose({
		"pinggul": Vector3(0, -0.16, 0.1), "pinggul_r": Vector3(8, -30, 0), "badan": Vector3(12, -40, -4), "kepala": Vector3(-10, 58, 6), "lain": Vector3(0, 0.5, 0),
		"kaki_ka": Vector3(0.16, 0.07, 0.4), "kaki_ki": Vector3(-0.18, 0.12, -0.3), "telapak": Vector3(0, 30, 0)}, Vector3(0.76, 1.32, 0.08), Vector3(-0.2, 1.0, 0.6), Vector3(0.8, 0.3, -0.5))], [2.35, _pose({
		"pinggul": Vector3(0, -0.17, 0.09), "pinggul_r": Vector3(8, -28, 0), "badan": Vector3(14, -38, -6), "kepala": Vector3(-8, 54, 14), "lain": Vector3(0, 0.3, 0),
		"kaki_ka": Vector3(0.16, 0.07, 0.4), "kaki_ki": Vector3(-0.18, 0.11, -0.3), "telapak": Vector3(0, 26, 0)}, Vector3(0.74, 1.2, 0.04), Vector3(-0.22, 0.94, 0.56), Vector3(0.8, 0.1, -0.55))], [3.0, _jalan(0.0, t)]], u)


## Merendah dengan ujung pedang terarah ke pemain dan tangan kiri di bilahnya, lalu
## menerjang lurus. Pedangnya tersangkut, jadi ia harus menariknya dengan dua tangan.
static func _tusuk(u: float, t: float) -> Array[Vector3]:
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.6, _pose({
		"pinggul": Vector3(0, -0.24, -0.14), "pinggul_r": Vector3(6, -40, 0), "badan": Vector3(8, -32, 0), "kepala": Vector3(-8, 58, 6), "lain": Vector3(0, 0.15, 0),
		"kaki_ka": Vector3(0.22, 0.07, -0.48), "kaki_ki": Vector3(-0.14, 0.07, 0.3)}, Vector3(0.4, 1.66, -0.2), Vector3(0.2, 1.24, 0.56), Vector3(-0.06, -0.16, 1.0))], [1.0, _pose({
		"pinggul": Vector3(0, -0.29, -0.22), "pinggul_r": Vector3(6, -44, 0), "badan": Vector3(8, -36, 0), "kepala": Vector3(-8, 66, 10), "lain": Vector3(0, 0.1, 0),
		"kaki_ka": Vector3(0.22, 0.07, -0.52), "kaki_ki": Vector3(-0.14, 0.07, 0.3)}, Vector3(0.38, 1.74, -0.34), Vector3(0.16, 1.2, 0.6), Vector3(-0.06, -0.2, 1.0))], [1.3, _pose({
		"pinggul": Vector3(0, -0.3, 0.34), "pinggul_r": Vector3(16, 24, 0), "badan": Vector3(22, 22, 0), "kepala": Vector3(-26, -40, 0), "lain": Vector3(0, 0.9, 1),
		"kaki_ka": Vector3(0.16, 0.14, -0.28), "kaki_ki": Vector3(-0.16, 0.07, 0.72), "telapak": Vector3(45, 0, 0)}, Vector3(0.06, 1.06, 1.3), Vector3(-0.62, 0.92, -0.02), Vector3(0.02, -0.06, 1.0))], [2.1, _pose({
		"pinggul": Vector3(0, -0.34, 0.36), "pinggul_r": Vector3(18, 24, 0), "badan": Vector3(24, 20, 4), "kepala": Vector3(-26, -38, 8), "lain": Vector3(0, 0.6, 0),
		"kaki_ka": Vector3(0.16, 0.14, -0.26), "kaki_ki": Vector3(-0.16, 0.07, 0.72), "telapak": Vector3(45, 0, 0)}, Vector3(0.06, 0.98, 1.3), Vector3(-0.6, 0.84, 0.0), Vector3(0.02, -0.16, 1.0))], [2.55, _pose({
		"pinggul": Vector3(0, -0.24, 0.12), "pinggul_r": Vector3(4, -6, 0), "badan": Vector3(-6, -10, 0), "kepala": Vector3(-4, 14, 18), "lain": Vector3(1, 0.7, 0),
		"kaki_ka": Vector3(0.18, 0.07, -0.2), "kaki_ki": Vector3(-0.16, 0.07, 0.56)}, Vector3(0.14, 1.0, 0.62), Vector3(0.0, 1.0, 0.56), Vector3(-0.02, -0.2, 0.98))], [3.0, _jalan(0.0, t)]], u)


static func _dash(t: float) -> Array[Vector3]:
	return _pose({
		"pinggul": Vector3(0, -0.24, 0.1), "pinggul_r": Vector3(26, -18, 0), "badan": Vector3(28, -14, 6), "kepala": Vector3(-46, 26, -8 + sin(t * 30.0) * 4.0), "lain": Vector3(0, 0.7, 1.1 + sin(t * 23.0) * 0.12),
		"kaki_ka": Vector3(0.12, 0.3, -0.5), "kaki_ki": Vector3(-0.12, 0.16, 0.42), "telapak": Vector3(60, -10, 0)}, Vector3(0.5, 0.86, -0.24), Vector3(-0.2, 0.95, 0.96), Vector3(0.15, 0.02, -1.0))


## Berlutut dan bertumpu pada pedang yang menancap. Tangan kirinya terkulai.
static func _limbung(t: float) -> Array[Vector3]:
	var n: float = sin(t * 2.4)
	return _pose({
		"pinggul": Vector3(0.03 + n * 0.008, -0.46, -0.06), "pinggul_r": Vector3(10, -6, 0), "badan": Vector3(32.0 + n * 3.0, 8, 6), "kepala": Vector3(24.0 - n * 4.0, 0, 16.0 + sin(t * 1.7) * 7.0), "lain": Vector3(0, 0.45 + n * 0.12, 0),
		"kaki_ka": Vector3(0.16, 0.07, 0.3), "kaki_ki": Vector3(-0.16, 0.12, -0.42), "telapak": Vector3(0, 60, 0)}, Vector3(0.3, 0.78, 0.5), Vector3(-0.25 + n * 0.02, 0.29, 0.3), Vector3(0.1, -0.72, 0.68))


## Tersentak di atas keempat kakinya, lalu pinggulnya naik lebih dulu sementara badannya
## masih terlipat. Baru sesudah itu tulang punggungnya melenting, dan ia menjerit ke atas.
static func _bangkit(u: float, t: float) -> Array[Vector3]:
	var getar: float = sin(t * 41.0) * 2.0
	return Gerak.deret([[0.0, _pose({
		"pinggul": Vector3(0, -0.42, 0), "pinggul_r": Vector3(54, 0, 0), "badan": Vector3(56, 0, 0), "kepala": Vector3(-96, 0, 10), "lain": Vector3(0, 0.2, 0),
		"kaki_ka": Vector3(0.24, 0.11, -0.42), "kaki_ki": Vector3(-0.27, 0.07, -0.12), "telapak": Vector3(44, 0, 0)}, Vector3(0.42, 0.1, 0.62), Vector3(-0.42, 0.08, 0.66), Vector3(0.5, 0.0, 0.86))], [0.13, _pose({
		"pinggul": Vector3(0, -0.3, -0.05), "pinggul_r": Vector3(70, 10, 8), "badan": Vector3(40, -16, -10), "kepala": Vector3(-56, 40, 30), "lain": Vector3(0, 0.7, 0),
		"kaki_ka": Vector3(0.24, 0.09, -0.36), "kaki_ki": Vector3(-0.27, 0.07, -0.14), "telapak": Vector3(30, 0, 0)}, Vector3(0.4, 0.1, 0.5), Vector3(-0.4, 0.08, 0.5), Vector3(0.6, 0.0, 0.8))], [0.24, _pose({
		"pinggul": Vector3(0, -0.4, -0.08), "pinggul_r": Vector3(64, -8, -8), "badan": Vector3(52, 12, 10), "kepala": Vector3(-20, -30, -26), "lain": Vector3(0, 0.4, 0),
		"kaki_ka": Vector3(0.22, 0.08, -0.26), "kaki_ki": Vector3(-0.24, 0.07, -0.1), "telapak": Vector3(20, 0, 0)}, Vector3(0.38, 0.1, 0.46), Vector3(-0.38, 0.08, 0.44), Vector3(0.6, 0.0, 0.8))], [0.42, _pose({
		"pinggul": Vector3(0, -0.12, -0.16), "pinggul_r": Vector3(78, 0, 0), "badan": Vector3(62, 0, 0), "kepala": Vector3(20, 10, 20), "lain": Vector3(0, 0.6, 0),
		"kaki_ka": Vector3(0.17, 0.07, -0.08), "kaki_ki": Vector3(-0.18, 0.07, 0.06)}, Vector3(0.27, 0.1, 0.3), Vector3(-0.27, 0.09, 0.28), Vector3(0.6, 0.0, 0.8))], [0.5, _pose({
		"pinggul": Vector3(0, -0.12, -0.14), "pinggul_r": Vector3(76, 0, 0), "badan": Vector3(60, 0, 6), "kepala": Vector3(26, -14, -10), "lain": Vector3(0, 0.6, 0),
		"kaki_ka": Vector3(0.17, 0.07, -0.08), "kaki_ki": Vector3(-0.18, 0.07, 0.06)}, Vector3(0.27, 0.1, 0.3), Vector3(-0.29, 0.12, 0.26), Vector3(0.6, 0.0, 0.8))], [0.64, _pose({
		"pinggul": Vector3(0, -0.1, 0), "pinggul_r": Vector3(10, 0, 0), "badan": Vector3(30, 0, 10), "kepala": Vector3(50, 0, 0), "lain": Vector3(0, 0.5, 0),
		"kaki_ka": Vector3(0.17, 0.07, -0.08), "kaki_ki": Vector3(-0.18, 0.07, 0.08)}, Vector3(0.28, 0.66, 0.34), Vector3(-0.28, 0.66, 0.34), Vector3(0.35, -0.5, 0.78))], [0.74, _pose({
		"pinggul": Vector3(-0.03, -0.1, 0.14), "pinggul_r": Vector3(-16, -10, -4), "badan": Vector3(-30, -8, -8), "kepala": Vector3(-20 + getar, 12 + getar, 6), "lain": Vector3(0, 1.0, 0),
		"kaki_ka": Vector3(0.19, 0.07, -0.08), "kaki_ki": Vector3(-0.2, 0.07, 0.1)}, Vector3(0.68, 1.62, -0.1), Vector3(-0.68, 0.84, -0.16), Vector3(0.72, 0.7, -0.1))], [0.88, _pose({
		"pinggul": Vector3(-0.03, -0.11, 0.14), "pinggul_r": Vector3(-16, -10, -4), "badan": Vector3(-32, -8, -8), "kepala": Vector3(-24 - getar, 12 - getar, 10), "lain": Vector3(0, 1.05, 0),
		"kaki_ka": Vector3(0.19, 0.07, -0.08), "kaki_ki": Vector3(-0.2, 0.07, 0.1)}, Vector3(0.7, 1.66, -0.1), Vector3(-0.7, 0.86, -0.14), Vector3(0.72, 0.72, -0.1))], [1.0, _jalan(0.0, t)]], u)


## Sikap berdiri tegak dengan mulut menganga, sama dengan puncak bangkitnya.
static func _jerit(u: float, t: float) -> Array[Vector3]:
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.6, _bangkit(0.64, t)], [1.0, _bangkit(0.76, t)], [2.3, _bangkit(0.86, t)], [3.0, _jalan(0.0, t)]], u)


## Menunggu: badannya tegak tapi miring, ujung pedangnya bertumpu di tanah.
static func _diam(t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.2)
	return _pose({
		"pinggul": Vector3(0.03, -0.05 + 0.006 * n, 0.0), "pinggul_r": Vector3(2, -4, 4), "badan": Vector3(9.0 + n, 6, -5), "kepala": Vector3(-4.0 + n, -8, 15.0 + 4.0 * sin(t * 0.6)), "lain": Vector3(0, 0.1 + 0.06 * absf(sin(t * 0.9)), 0),
		"kaki_ka": Vector3(0.15, 0.07, 0.02), "kaki_ki": Vector3(-0.14, 0.07, -0.08)}, Vector3(0.36, 0.98, 0.12), Vector3(-0.32, 0.8, 0.04 + 0.02 * n), Vector3(0.16, -1.0, 0.12))


## Menarik jeruji gerbang dengan seluruh berat badannya, lalu bersandar lagi di sana.
static func _coba(t: float) -> Array[Vector3]:
	var s: float = Daging.tarikan(t)
	var g: float = sin(t * 31.0) * 0.012 * s
	return _pose({
		"pinggul": Vector3(0, -0.08 - 0.1 * s, 0.08 - 0.26 * s), "pinggul_r": Vector3(6.0 - 8.0 * s, 0, 0), "badan": Vector3(20.0 - 30.0 * s, 0, 3), "kepala": Vector3(10.0 - 24.0 * s, 0, 12), "lain": Vector3(0, 0.1 + 0.6 * s, 0),
		"kaki_ka": Vector3(0.17, 0.07, 0.24), "kaki_ki": Vector3(-0.16, 0.08, -0.24), "telapak": Vector3(0, 14, 0)}, Vector3(0.26 + g, 1.28, 0.74), Vector3(-0.22 + g, 1.12, 0.76), Vector3(0.24, -0.96, 0.12))


## Berhenti bertarung: jatuh ke satu lutut dengan kepala tertunduk dan tangan kiri di pahanya,
## lalu tangan itu terulur dan gemetar, sedangkan pedangnya tertancap tegak di sampingnya. u: 0 baru
## turun, 1 tangannya sudah sampai.
static func _berlutut(u: float, t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.4)
	var turun: Array[Vector3] = _pose({
		"pinggul": Vector3(0.02, -0.47, -0.06), "pinggul_r": Vector3(10, -6, 0), "badan": Vector3(34.0 + n, 6, 4), "kepala": Vector3(22.0 + n, 0, 12), "lain": Vector3(0, 0.3, 0),
		"kaki_ka": Vector3(0.16, 0.07, 0.3), "kaki_ki": Vector3(-0.16, 0.12, -0.42), "telapak": Vector3(0, 60, 0)}, Vector3(0.36, 0.56, 0.3), Vector3(-0.24, 0.42, 0.34), Vector3(0.24, -0.62, 0.75))
	var ulur: Array[Vector3] = _pose({
		"pinggul": Vector3(0.02, -0.46, -0.04), "pinggul_r": Vector3(6, -6, 0), "badan": Vector3(15.0 + n, 4, 2), "kepala": Vector3(-16.0 + n, 0, 8), "lain": Vector3(0, 0.08 + 0.05 * maxf(0.0, n), 0),
		"kaki_ka": Vector3(0.16, 0.07, 0.3), "kaki_ki": Vector3(-0.16, 0.12, -0.42), "telapak": Vector3(0, 60, 0)}, Vector3(0.33, 0.98, 0.42), Vector3(-0.3, 0.93 + 0.015 * n, 0.8) + Daging.gemetar(t), Vector3(0.03, -1.0, 0.05))
	return Rangka.campur(turun, ulur, smoothstep(0.0, 1.0, u))


static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"coba":
			return _coba(t)
		"berlutut":
			return _berlutut(u, t)
		"diam":
			return _diam(t)
		"jerit":
			return _jerit(u, t)
		"ambil":
			return _bangkit(lerpf(0.4, 0.5, u), t)
		"bangkit":
			return _bangkit(u, t)
		"datang":
			return _bangkit(lerpf(0.42, 1.0, u), t)
		"tebas_1":
			return _tebas_1(u, t)
		"tebas_2":
			return _tebas_2(u, t)
		"tusuk":
			return _tusuk(u, t)
		"dash":
			return _dash(t)
		"limbung":
			return _limbung(t)
	return _jalan(u, t)
