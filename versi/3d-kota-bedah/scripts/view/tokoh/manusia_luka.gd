extends RefCounted
## Manusia Luka: gambar pelajaran ilmu bedah lama yang ditiru pada orang sungguhan. Dadanya
## dibuka seperti lembar anatomi, dan semua senjata pelajarannya masih menancap di badan.
## Acuan: Wound Man, naskah abad ke-15 (Wellcome L0000839).

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")
const Jasad := preload("res://versi/3d-kota-bedah/scripts/view/jasad.gd")
const Tancap := preload("res://versi/3d-kota-bedah/scripts/view/dunia/cangkokan.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 0.98, "paha_x": 0.1, "paha_y": -0.03, "paha": 0.445, "betis": 0.445, "mata_kaki": 0.075,
	"pinggang": 0.09, "bahu_x": 0.205, "bahu_y": 0.375, "leher": Vector3(0.0, 0.565, -0.052), "lengan": 0.3, "hasta": 0.28, "genggam": 0.085, "sentuh": 0.021,
}
const TINGGI: float = 1.82
const NYALA: float = 1.0
const PANJANG_SENJATA: float = 0.95
const PAPAN: Array = [["jalan", 0.3, 180.0], ["jalan", 0.55, 110.0], ["tebas", 1.0, 200.0], ["tebas", 1.4, 215.0], ["tikam", 1.0, 150.0], ["tikam", 1.4, 130.0], ["lempar", 1.0, 200.0], ["lempar", 1.2, 160.0], ["limbung", 0.0, 160.0]]

const S_KULIT: int = 33
const KULIT: Color = Color(1.02, 0.86, 0.76, 0)
const KAIN: Color = Color(0.5, 0.66, 0.95, 0)

static func buat() -> Dictionary:
	return {
		"panggul": _panggul(), "dada": _dada(), "kepala": Rangka.besarkan(_kepala(), Vector3.ONE * 1.24), "rahang": Rangka.besarkan(Jasad.rahang(_muka()).jadi(), Vector3.ONE * 1.24),
		"lengan_ka": _lengan(1.0), "lengan_ki": _lengan(-1.0), "hasta_ka": _hasta(1.0), "hasta_ki": _hasta(-1.0), "tangan_ka": _tangan(1.0), "tangan_ki": _tangan(-1.0),
		"paha_ka": _paha(1.0), "paha_ki": _paha(-1.0), "betis_ka": _betis(1.0), "betis_ki": _betis(-1.0), "telapak_ka": _telapak(1.0), "telapak_ki": _telapak(-1.0),
		"pedang": _pedang(), "cawat_depan": _cawat(-1.0), "cawat_belakang": _cawat(1.0),
	}


static func gantung() -> Dictionary:
	return {
		"cawat_depan": {"pada": "panggul", "di": Vector3(0, -0.02, -0.115), "ikut": 0.3, "ayun": 0.9},
		"cawat_belakang": {"pada": "panggul", "di": Vector3(0, -0.02, 0.12), "ikut": 0.3, "ayun": 0.9},
	}


static func _muka() -> Dictionary:
	return {
		"sel": S_KULIT, "warna": Color(1.1, 0.93, 0.82, 0), "skala": 4.0, "mata": Color(1.0, 0.93, 0.7, 0.75), "mata_r": 0.017, "manik": 0.36, "soket": Color(0.36, 0.1, 0.1, 0), "dalam": 0.02,
		"gigi": 8, "panjang_gigi": 0.018, "hidung": 1.15, "ompong": [2, 105],
		# Muka panjang dan kurus, alisnya terangkat ke tengah karena menahan sakit.
		"ubah": func(p: Vector3) -> Vector3:
			var alis: float = 0.012 * clampf(1.0 - absf(p.x) / 0.04, 0.0, 1.0) if p.y > 0.05 and p.y < 0.095 and p.z < -0.06 else 0.0
			return Vector3(p.x * (0.97 if p.y > 0.0 else 0.9), p.y * 1.08 + alis, p.z)}


static func _kepala() -> ArrayMesh:
	var a: Adonan = Jasad.kepala(_muka())
	# Rambut potongan mangkuk yang lepek oleh darah.
	a.pakai(37, Color(0.42, 0.26, 0.2, 0), 7.0)
	for k: int in 11:
		var s: float = deg_to_rad(lerpf(38.0, 322.0, float(k) / 10.0))
		var d: Vector3 = Vector3(sin(s), 0, -cos(s))
		var atas: Vector3 = Vector3(d.x * 0.045, 0.166, 0.01 + d.z * 0.052)
		var tengah: Vector3 = Vector3(d.x * 0.09, 0.105, 0.006 + d.z * 0.1)
		var bawah: Vector3 = Vector3(d.x * 0.095, 0.012 - 0.026 * float((k * 3) % 4) / 3.0, 0.006 + d.z * 0.104)
		a.sambung([Adonan.cincin(atas, Vector3.UP, 0.026, 0.014, 4, d), Adonan.cincin(tengah, Vector3.UP, 0.032, 0.013, 4, d), Adonan.cincin(bawah, Vector3.UP, 0.016, 0.006, 4, d)], [1.1, 1.0, 0.6])
	for s: float in [-1.0, 1.0]:
		a.pakai(S_KULIT, KULIT, 5.0)
		a.pelat(PackedVector3Array([Vector3(0.08 * s, 0.036, -0.004), Vector3(0.097 * s, 0.046, 0.014), Vector3(0.099 * s, 0.022, 0.024), Vector3(0.087 * s, -0.012, 0.008)]), Vector3(0.007, 0, 0))
	# Satu gada berduri di ubun-ubun, darahnya turun ke muka.
	_gada(a, Vector3(-0.022, 0.13, 0.0), Vector3(-0.13, 0.43, 0.17))
	# Tengkoraknya retak di tempat gada masuk.
	a.pakai(Adonan.Sel.POLOS, Color(0.3, 0.02, 0.03, 0))
	a._tutup(Adonan.cincin(Vector3(-0.03, 0.158, -0.004), Vector3(-0.3, 1, 0), 0.05, 0.044, 7, Vector3.FORWARD, 0.3), Vector3(-0.3, 1, 0), a.warna)
	a.pakai(Adonan.Sel.POLOS, Jasad.DARAH)
	for b: Array in [[Vector3(-0.03, 0.142, -0.079), 0.1], [Vector3(-0.048, 0.13, -0.068), 0.15], [Vector3(0.06, 0.095, -0.079), 0.12], [Vector3(-0.012, 0.135, -0.083), 0.05]]:
		var p: Vector3 = b[0]
		a.segitiga(p + Vector3(-0.007, 0, 0), p + Vector3(0.007, 0, 0), p + Vector3(0.0, -float(b[1]), -0.014), Vector3(0, 0, -1))
	return a.jadi()


static func _gada(a: Adonan, p: Vector3, q: Vector3) -> void:
	a.pakai(Adonan.Sel.POLOS, Color(0.42, 0.26, 0.15, 0))
	a.batang(p, q, [[0.0, 0.026], [0.3, 0.022], [1.0, 0.012]], 6)
	a.pakai(Adonan.Sel.POLOS, Jasad.BESI)
	var d: Vector3 = (q - p).normalized()
	var x: Vector3 = d.cross(Vector3.BACK).normalized()
	for i: int in 7:
		var o: Vector3 = p + d * (0.04 + 0.018 * float(i))
		var n: Vector3 = x.rotated(d, float(i) * 2.4)
		a.batang(o + n * 0.018, o + n * 0.052, [[0.0, 0.008], [1.0, 0.001]], 4)


static func _irisan() -> Array:
	return Jasad.irisan_dada(0.98, 0.94)


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var b: Array = _irisan()
	a.pakai(S_KULIT, KULIT)
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.56, -0.08, Rect2(0, 0, 1, 1), Vector3.ZERO, 2.0, 2.0)
	# Badan dibuka dari tulang selangka sampai perut: bagian depannya diganti rongga.
	var c: Array[PackedVector3Array] = []
	for r: Array in b:
		c.append(Jasad.iris(r[0], r[1], r[2], r[3], r[5], r[6], 16))
	for j: int in c.size() - 1:
		for k: int in 16:
			var l: int = (k + 1) % 16
			if j >= 1 and j <= 5 and (k in [15, 0] or (j in [2, 3, 4] and k in [14, 1])):
				continue
			var m: Vector3 = (c[j][k] + c[j + 1][l]) * 0.5
			a.segiempat(c[j][k], c[j][l], c[j + 1][l], c[j + 1][k], Vector3(m.x, 0, m.z), a._redup(b[j][4]), a._redup(b[j][4]), a._redup(b[j + 1][4]), a._redup(b[j + 1][4]))
	a.uv_khusus = Callable()
	# Dinding belakang rongga dan tulang punggungnya.
	a.pakai(37, Color(0.34, 0.24, 0.28, 0), 5.0)
	a._tutup(PackedVector3Array([Vector3(-0.1, 0.0, -0.005), Vector3(-0.125, 0.2, -0.01), Vector3(-0.1, 0.4, 0.0), Vector3(0.1, 0.4, 0.0), Vector3(0.125, 0.2, -0.01), Vector3(0.1, 0.0, -0.005)]), Vector3(0, 0, -1), a.warna)
	# Rusuk yang dipotong di tengah, ujungnya terlihat.
	a.pakai(Adonan.Sel.TULANG, Color(1.0, 0.93, 0.76, 0), 6.0)
	for s: float in [-1.0, 1.0]:
		for i: int in 5:
			var y: float = 0.175 + 0.045 * float(i)
			var luar: Vector3 = Jasad.di(b, y + 0.02, 74.0 * s, -0.012)
			var depan: Vector3 = Jasad.di(b, y, 34.0 * s, -0.006)
			var ujung: Vector3 = Jasad.di(b, y - 0.012, (13.0 if i > 2 else 19.0) * s, -0.004)
			a.batang(luar, depan, [[0.0, 0.01], [1.0, 0.011]], 5)
			a.batang(depan, ujung, [[0.0, 0.011], [0.8, 0.01], [1.0, 0.012]], 5, [1.0, 1.0, 0.75])
	# Paru, jantung, hati, dan usus dalam warna lembar anatomi.
	for s: float in [-1.0, 1.0]:
		a.pakai(34, Color(0.92, 0.66, 0.72, 0), 6.0)
		a.batang(Vector3(0.058 * s, 0.385, -0.03), Vector3(0.066 * s, 0.2, -0.04), [[0.0, 0.018], [0.3, 0.04], [0.8, 0.05], [1.0, 0.026]], 7, [1.0, 1.0, 0.9, 0.6])
	a.pakai(5, Color(1.25, 0.8, 0.8, 0.12), 9.0)
	a.batang(Vector3(-0.01, 0.325, -0.075), Vector3(0.024, 0.23, -0.092), [[0.0, 0.024], [0.35, 0.046], [0.7, 0.038], [1.0, 0.01]], 7, [0.9, 1.15, 1.0, 0.7])
	a.pakai(Adonan.Sel.POLOS, Color(0.62, 0.68, 0.9, 0))
	a.batang(Vector3(0.0, 0.32, -0.085), Vector3(0.03, 0.4, -0.05), [[0.0, 0.014], [1.0, 0.011]], 5)
	a.pakai(Adonan.Sel.POLOS, Color(0.8, 0.2, 0.18, 0))
	a.batang(Vector3(-0.012, 0.32, -0.085), Vector3(-0.034, 0.4, -0.05), [[0.0, 0.013], [1.0, 0.01]], 5)
	a.pakai(37, Color(0.86, 0.52, 0.44, 0), 5.0)
	a.batang(Vector3(-0.09, 0.17, -0.036), Vector3(0.06, 0.182, -0.05), [[0.0, 0.03], [0.4, 0.046], [1.0, 0.014]], 7, [0.8, 1.0, 0.9])
	a.pakai(38, Color(1.0, 0.72, 0.66, 0), 8.0)
	var usus: Array[Vector3] = [Vector3(0.06, 0.13, -0.05), Vector3(-0.055, 0.118, -0.064), Vector3(0.058, 0.094, -0.072), Vector3(-0.05, 0.07, -0.074), Vector3(0.05, 0.046, -0.07), Vector3(-0.036, 0.02, -0.06)]
	for i: int in usus.size() - 1:
		a.batang(usus[i], usus[i + 1], [[0.0, 0.017], [0.25, 0.021], [0.5, 0.018], [0.75, 0.021], [1.0, 0.017]], 6, [0.8, 1.05, 0.95, 1.05, 0.8])
	# Kulit dada yang dilipat keluar seperti dua daun pintu, ditahan kait.
	for s: float in [-1.0, 1.0]:
		var dalam: PackedVector3Array = PackedVector3Array()
		var luar: PackedVector3Array = PackedVector3Array()
		for i: int in 5:
			var y: float = [0.04, 0.11, 0.2, 0.29, 0.365][i]
			dalam.append(Jasad.di(b, y, [24.0, 42.0, 46.0, 44.0, 25.0][i] * s, 0.002))
			# Tepinya sobek tidak rata, dan kedua sisinya tidak kembar.
			var sobek: float = [1.0, 0.62, 1.2, 0.74, 1.1][i] if s > 0.0 else [0.7, 1.15, 0.72, 1.18, 0.6][i]
			luar.append(dalam[i] + Vector3([0.03, 0.066, 0.078, 0.07, 0.034][i] * s * sobek, [-0.02, -0.01, 0.0, 0.006, 0.02][i] + 0.02 * (sobek - 0.9), [-0.018, -0.045, -0.05, -0.044, -0.02][i] * sobek))
		for i: int in 4:
			a.pakai(5, Color(1.0, 0.52, 0.5, 0), 5.0)
			a.segiempat(dalam[i], dalam[i + 1], luar[i + 1], luar[i], Vector3(-s, 0, -1.0), a._redup(0.7), a._redup(0.7))
			a.pakai(S_KULIT, KULIT, 4.0)
			a.segiempat(dalam[i], dalam[i + 1], luar[i + 1] + Vector3(0.006 * s, 0, 0.008), luar[i] + Vector3(0.006 * s, 0, 0.008), Vector3(s, 0, 1.0), a._redup(0.7), a._redup(0.7))
			a.segiempat(luar[i], luar[i + 1], luar[i + 1] + Vector3(0.006 * s, 0, 0.008), luar[i] + Vector3(0.006 * s, 0, 0.008), Vector3(s, 0, -1.0))
		a.pakai(Adonan.Sel.POLOS, Jasad.BAJA)
		for i: int in [1, 3]:
			a.batang(luar[i] + Vector3(0, 0, -0.008), Jasad.di(b, [0.04, 0.12, 0.2, 0.3, 0.36][i], 82.0 * s, 0.01), [[0.0, 0.004], [1.0, 0.003]], 4)
	# Senjata pelajaran: pedang menembus perut samping, tombak kecil di bahu, panah di rusuk.
	Tancap.senjata(a, Vector3(0.1, 0.14, -0.02), Vector3(0.5, 0.05, -0.34), 0)
	Tancap.senjata(a, Vector3(-0.12, 0.24, 0.0), Vector3(-0.52, 0.32, -0.2), 2)
	Tancap.senjata(a, Vector3(0.05, 0.3, 0.09), Vector3(0.2, 0.5, 0.46), 0)
	Tancap.senjata(a, Vector3(0.07, 0.41, 0.02), Vector3(0.14, 0.72, 0.16), 2)
	Jasad.luka(a, Jasad.di(b, 0.14, 86.0, 0.004), Vector3(1, 0, -0.1), Vector3.UP, 0.07, 0.03, 0.09)
	Jasad.luka(a, Jasad.di(b, 0.25, -84.0, 0.004), Vector3(-1, 0, 0), Vector3.UP, 0.05, 0.026, 0.12)
	Jasad.luka(a, Jasad.di(b, 0.3, 158.0, 0.004), Vector3(0.3, 0, 1), Vector3.UP, 0.08, 0.034, 0.14)
	Jasad.luka(a, Jasad.di(b, 0.22, 208.0, 0.004), Vector3(-0.4, 0, 1), Vector3.UP, 0.06, 0.03, 0.12)
	return a.jadi()


static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.1, -0.14, Rect2(0, 0, 1, 1), Vector3.ZERO, 2.0)
	a.pakai(S_KULIT, KULIT)
	Jasad.badan(a, [[0.11, 0.115, 0.076, 0.082, 0.9], [0.05, 0.13, 0.086, 0.092, 1.0], [-0.02, 0.15, 0.096, 0.108, 0.95], [-0.09, 0.14, 0.09, 0.104, 0.8], [-0.14, 0.09, 0.07, 0.08, 0.5]], 10)
	a.uv_khusus = Callable()
	# Kain pinggang biru yang dililit dan disimpul di samping.
	a.pakai(43, KAIN, 4.0)
	Jasad.badan(a, [[0.035, 0.148, 0.104, 0.112, 1.1], [0.012, 0.158, 0.114, 0.122, 0.9], [-0.008, 0.156, 0.112, 0.12, 1.1], [-0.034, 0.164, 0.12, 0.128, 0.85], [-0.075, 0.164, 0.118, 0.13, 1.0], [-0.13, 0.146, 0.108, 0.118, 0.7]], 10, false)
	a.batang(Vector3(0.15, 0.03, -0.04), Vector3(0.185, -0.012, -0.05), [[0.0, 0.02], [0.5, 0.034], [1.0, 0.018]], 6)
	a.sambung([Adonan.cincin(Vector3(0.18, -0.01, -0.05), Vector3.UP, 0.02, 0.01, 4), Adonan.cincin(Vector3(0.2, -0.14, -0.05), Vector3.UP, 0.034, 0.008, 4), Adonan.cincin(Vector3(0.19, -0.25, -0.04), Vector3.UP, 0.022, 0.004, 4)], [0.9, 1.1, 0.8])
	return a.jadi()


static func _cawat(muka: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(clampf(0.5 + p.x * 2.6, 0.02, 0.98), clampf(0.1 - p.y * 2.0, 0.02, 0.98), 43.0)
	a.warna = KAIN
	var baris: Array[PackedVector3Array] = []
	for r: Array in [[0.0, 0.1], [-0.12, 0.112], [-0.24, 0.112], [-0.36, 0.1]]:
		var b: PackedVector3Array = PackedVector3Array()
		for k: int in 7:
			var x: float = (float(k) / 6.0 - 0.5) * 2.0
			var lipat: float = (0.02 if k % 2 else -0.012) * (-float(r[0]) * 4.0)
			b.append(Vector3(x * float(r[1]), float(r[0]) + (0.05 * float((k * 5) % 4) / 3.0 if float(r[0]) < -0.3 else 0.0), muka * (lipat + 0.012 - x * x * 0.03)))
		baris.append(b)
	Jasad.kain(a, baris, [0.8, 1.0, 1.05, 0.8], false, 0.012, Vector3(0, 0, -muka))
	return a.jadi()


static func _lengan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.05, -0.34, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 2.0)
	a.warna = KULIT
	Jasad.lengan(a, s, 0.98, 0.3)
	a.uv_khusus = Callable()
	Jasad.luka(a, Vector3(0.052 * s, -0.09, -0.02), Vector3(s, 0, -0.4), Vector3(0.1, 1, 0), 0.085, 0.032, 0.09)
	if s > 0.0:
		Tancap.senjata(a, Vector3(0.02, -0.17, 0.02), Vector3(0.2, -0.04, 0.26), 2)
	else:
		Tancap.senjata(a, Vector3(-0.02, -0.14, 0.0), Vector3(-0.22, -0.02, -0.12), 1)
	return a.jadi()


static func _hasta(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.04, -0.3, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 2.0)
	a.warna = KULIT
	Jasad.hasta(a, s, 0.98, 0.28)
	a.uv_khusus = Callable()
	if s < 0.0:
		Jasad.luka(a, Vector3(-0.043, -0.09, -0.014), Vector3(-1, 0, -0.3), Vector3.UP, 0.1, 0.028, 0.1)
	# Pergelangan yang hampir putus, dililit kain.
	Jasad.gelang(a, -0.235, 0.037, 0.038, 0.036, Color(0.86, 0.72, 0.6, 0), 0.1, 17)
	a.pakai(Adonan.Sel.POLOS, Jasad.DARAH)
	a.batang(Vector3(0, -0.252, 0), Vector3(0, -0.268, 0), [[0.0, 0.034], [1.0, 0.032]], 8)
	return a.jadi()


static func _tangan(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(S_KULIT, Color(1.02, 0.86, 0.74, 0), 6.0)
	if s > 0.0:
		Jasad.kepal(a, s, 1.08)
	else:
		Jasad.tangan(a, s, 1.08, 0.28, 1.5)
	return a.jadi()


static func _paha(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.05, -0.48, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 2.0)
	a.warna = KULIT
	Jasad.paha(a, s, 0.94, 0.445)
	a.uv_khusus = Callable()
	if s > 0.0:
		Tancap.senjata(a, Vector3(0.02, -0.27, -0.03), Vector3(0.26, -0.18, -0.34), 1)
		Jasad.luka(a, Vector3(0.035, -0.26, -0.078), Vector3(0.4, 0, -1), Vector3.UP, 0.06, 0.03, 0.12)
	else:
		Tancap.senjata(a, Vector3(-0.03, -0.22, 0.0), Vector3(-0.4, -0.14, 0.1), 2)
		Jasad.luka(a, Vector3(-0.03, -0.33, -0.077), Vector3(-0.3, 0, -1), Vector3(0.4, 1, 0), 0.1, 0.034, 0.08)
	return a.jadi()


static func _betis(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.uv_khusus = Jasad.lilit(S_KULIT, 0.04, -0.48, Rect2(0, 0, 1, 1), Vector3.ZERO, 1.0, 3.0)
	a.warna = KULIT
	Jasad.betis(a, s, 0.96, 0.445)
	a.uv_khusus = Callable()
	if s > 0.0:
		Jasad.gelang(a, -0.2, 0.054, 0.064, 0.05, Color(0.9, 0.76, 0.64, 0), 0.12, 17, 0.014)
		Jasad.gelang(a, -0.245, 0.051, 0.062, 0.04, Color(0.8, 0.6, 0.52, 0), -0.1, 17, 0.012)
	else:
		Tancap.senjata(a, Vector3(-0.01, -0.2, 0.03), Vector3(-0.12, -0.08, 0.36), 2)
		Jasad.luka(a, Vector3(-0.02, -0.16, -0.046), Vector3(-0.4, 0, -1), Vector3.UP, 0.08, 0.026, 0.12)
	return a.jadi()


static func _telapak(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(S_KULIT, Color(1.0, 0.84, 0.72, 0), 5.0)
	Jasad.telapak(a, s, 1.08)
	return a.jadi()


## Pedang lebar algojo yang dicabut dari badannya sendiri.
static func _pedang() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color(0.36, 0.2, 0.13, 0))
	a.batang(Vector3(0, 0.12, 0), Vector3(0, -0.07, 0), [[0.0, 0.017], [0.5, 0.02], [1.0, 0.016]], 6)
	a.pakai(Adonan.Sel.POLOS, Jasad.KUNINGAN)
	a.batang(Vector3(0, 0.155, 0), Vector3(0, 0.11, 0), [[0.0, 0.014], [0.4, 0.03], [1.0, 0.018]], 6)
	a.balok(Vector3(0, -0.085, 0), Vector3(0.24, 0.03, 0.034))
	a.pakai(Adonan.Sel.POLOS, Jasad.BAJA)
	var c: Array[PackedVector3Array] = []
	for r: Array in [[-0.09, 0.036], [-0.5, 0.034], [-0.84, 0.04], [-0.95, 0.004]]:
		c.append(PackedVector3Array([Vector3(float(r[1]), float(r[0]), 0), Vector3(0, float(r[0]), -0.009), Vector3(-float(r[1]), float(r[0]), 0), Vector3(0, float(r[0]), 0.009)]))
	a.sambung(c, [0.8, 1.0, 1.1, 1.25])
	a.pakai(Adonan.Sel.POLOS, Jasad.DARAH)
	for s: float in [-1.0, 1.0]:
		a._tutup(PackedVector3Array([Vector3(-0.034, -0.8, 0.003 * s), Vector3(0.0, -0.56, 0.0105 * s), Vector3(0.03, -0.72, 0.004 * s), Vector3(0.034, -0.84, 0.003 * s), Vector3(0.0, -0.93, 0.004 * s)]), Vector3(0, 0, s), a.warna)
	return a.jadi()


# --- Gerak --------------------------------------------------------------------------------------

static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"datang":
			return _datang(u, t)
		"tebas":
			return _tebas(u, t)
		"tikam":
			return _tikam(u, t)
		"lempar":
			return _lempar(u, t)
		"limbung":
			return _limbung(t)
	return _jalan(u, t)


## Berjalan kaku dengan kedua lengan menjauh dari badan, supaya gagangnya tidak tersenggol.
static func _jalan(fase: float, t: float) -> Array[Vector3]:
	var ka: Vector3 = Jasad.langkah(fase, 0.26, 0.09)
	var ki: Vector3 = Jasad.langkah(fase + 0.5, 0.26, 0.09)
	var s: float = cos(fase * TAU)
	var n: float = sin(t * 2.2)
	return Jasad.pose({
		"pinggul": Vector3(sin(fase * TAU) * 0.02, -0.06 + absf(sin(fase * TAU)) * 0.014, 0.0), "pinggul_r": Vector3(2, s * 8.0, sin(fase * TAU) * 3.0), "badan": Vector3(7 + n, -s * 10.0, 4.0), "kepala": Vector3(-2, n * 5.0, 12.0 + n * 3.0), "lain": Vector3(0, 0.16 + n * 0.06, 0),
		"ka": Vector3(0.24, -0.45, 0.16 - s * 0.08), "bilah": Vector3(0.24, -0.72, 0.72), "ki": Vector3(-0.32, -0.36, 0.2 + s * 0.08),
		"kaki_ka": Vector3(0.12, ka.x, ka.y), "kaki_ki": Vector3(-0.12, ki.x, ki.y), "telapak": Vector3(ka.z, ki.z, 0)})


## Berdiri persis seperti gambarnya: kedua lengan terbuka, lalu kepalanya menoleh.
static func _datang(u: float, t: float) -> Array[Vector3]:
	var gambar: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.02, 0), "pinggul_r": Vector3(0, 0, 0), "badan": Vector3(0, 0, 0), "kepala": Vector3(22, 0, 22),
		"ka": Vector3(0.5, -0.24, 0.06), "bilah": Vector3(0.55, -0.8, 0.1), "ki": Vector3(-0.5, -0.24, 0.06),
		"kaki_ka": Vector3(0.18, 0.075, 0.0), "kaki_ki": Vector3(-0.18, 0.075, 0.04)})
	var jerit: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.1, -0.03), "pinggul_r": Vector3(-6, 0, 0), "badan": Vector3(-16, 0, 0), "kepala": Vector3(-22, 0, -6), "lain": Vector3(0, 0.62, 0),
		"ka": Vector3(0.48, -0.02, 0.06), "bilah": Vector3(0.7, 0.5, 0.1), "ki": Vector3(-0.48, 0.02, 0.1),
		"kaki_ka": Vector3(0.2, 0.075, -0.1), "kaki_ki": Vector3(-0.2, 0.075, 0.14)})
	return Gerak.deret([[0.0, gambar], [0.36, gambar], [0.6, jerit], [0.8, jerit], [1.0, _jalan(0.0, t)]], u)


static func _limbung(t: float) -> Array[Vector3]:
	var n: float = sin(t * 6.0)
	return Jasad.pose({
		"pinggul": Vector3(0.03, -0.26, -0.14), "pinggul_r": Vector3(-14, 16 + n * 4.0, 6), "badan": Vector3(-26 + n * 4.0, 14, 12), "kepala": Vector3(-30, 10, 26 + n * 10.0), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(0.44, -0.3, 0.1), "bilah": Vector3(0.6, -0.8, 0.2), "ki": Vector3(-0.2, -0.24, 0.3),
		"kaki_ka": Vector3(0.22, 0.12, 0.26), "kaki_ki": Vector3(-0.18, 0.075, -0.42), "telapak": Vector3(-14, 10, 0)})


static func _tebas(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0.05, -0.18, -0.1), "pinggul_r": Vector3(2, -28, 0), "badan": Vector3(-4, -30, -8), "kepala": Vector3(0, -6, 8), "lain": Vector3(0, 0.35, 0),
		"ka": Vector3(0.42, 0.3, -0.16), "bilah": Vector3(0.5, 0.75, -0.55), "ki": Vector3(-0.3, -0.06, 0.4),
		"kaki_ka": Vector3(0.2, 0.075, -0.3), "kaki_ki": Vector3(-0.16, 0.075, 0.26)})
	var lewat: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.2, 0.1), "pinggul_r": Vector3(10, 10, 0), "badan": Vector3(18, 14, 0), "kepala": Vector3(-4, 0, 0), "lain": Vector3(0, 0.5, 0),
		"ka": Vector3(0.06, -0.06, 0.56), "bilah": Vector3(0.0, -0.05, 1.0), "ki": Vector3(-0.42, -0.1, -0.1),
		"kaki_ka": Vector3(0.18, 0.075, 0.4), "kaki_ki": Vector3(-0.16, 0.12, -0.3), "telapak": Vector3(0, 30, 0)})
	var habis: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(-0.02, -0.3, 0.1), "pinggul_r": Vector3(12, 28, 0), "badan": Vector3(24, 34, 6), "kepala": Vector3(-2, 0, -8), "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(-0.36, -0.36, 0.3), "bilah": Vector3(-0.85, -0.45, 0.2), "ki": Vector3(-0.44, 0.0, -0.26),
		"kaki_ka": Vector3(0.18, 0.075, 0.42), "kaki_ki": Vector3(-0.18, 0.13, -0.34), "telapak": Vector3(0, 36, 0)})
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.75, siap], [1.0, siap], [1.4, lewat], [1.8, habis], [2.2, habis], [3.0, _jalan(0.0, t)]], u)


static func _tikam(u: float, t: float) -> Array[Vector3]:
	var siap: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0.02, -0.26, -0.18), "pinggul_r": Vector3(4, -34, 0), "badan": Vector3(10, -26, 0), "kepala": Vector3(2, 0, 0), "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(0.24, -0.14, -0.3), "bilah": Vector3(-0.1, 0.05, 1.0), "ki": Vector3(-0.12, 0.0, 0.5),
		"kaki_ka": Vector3(0.18, 0.075, -0.4), "kaki_ki": Vector3(-0.14, 0.075, 0.3)})
	var tusuk: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.3, 0.24), "pinggul_r": Vector3(16, 24, 0), "badan": Vector3(20, 28, 0), "kepala": Vector3(-2, 0, 0), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(-0.04, -0.04, 0.57), "bilah": Vector3(-0.02, -0.08, 1.0), "ki": Vector3(-0.42, 0.0, -0.36),
		"kaki_ka": Vector3(0.14, 0.14, -0.44), "kaki_ki": Vector3(-0.12, 0.075, 0.62), "telapak": Vector3(42, 0, 0)})
	return Gerak.deret([[0.0, _tebas(2.0, t) if u < 0.5 else _jalan(0.0, t)], [0.7, siap], [1.0, siap], [1.35, tusuk], [2.0, tusuk], [3.0, _jalan(0.0, t)]], u)


## Mencabut bilah dari punggungnya sendiri dengan tangan kiri, lalu melempar beruntun.
static func _lempar(u: float, t: float) -> Array[Vector3]:
	var cabut: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.14, -0.08), "pinggul_r": Vector3(-2, 26, 0), "badan": Vector3(-14, 28, 6), "kepala": Vector3(-6, -4, -10), "lain": Vector3(0, 0.65, 0),
		"ka": Vector3(0.26, -0.4, 0.24), "bilah": Vector3(0.3, -0.6, 0.7), "ki": Vector3(-0.2, 0.34, -0.26),
		"kaki_ka": Vector3(0.18, 0.075, 0.24), "kaki_ki": Vector3(-0.18, 0.075, -0.24)})
	var buang: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0, -0.18, 0.08), "pinggul_r": Vector3(8, -14, 0), "badan": Vector3(16, -20, 0), "kepala": Vector3(-4, 0, 0), "lain": Vector3(0, 0.45, 0),
		"ka": Vector3(0.36, -0.34, -0.1), "bilah": Vector3(0.4, -0.7, 0.3), "ki": Vector3(0.0, 0.04, 0.56),
		"kaki_ka": Vector3(0.18, 0.075, -0.22), "kaki_ki": Vector3(-0.16, 0.075, 0.32), "telapak": Vector3(20, 0, 0)})
	if u > 1.0 and u < 2.0:
		# Tiga lemparan di dalam satu serangan.
		var v: float = fposmod((u - 1.0) * 34.0 - 1.0, 12.0) / 12.0
		return Rangka.campur(buang, cabut, smoothstep(0.35, 0.95, v)) if (u - 1.0) * 34.0 < 25.0 else buang
	return Gerak.deret([[0.0, _jalan(0.0, t)], [0.6, cabut], [0.94, cabut], [1.0, buang], [2.0, buang], [3.0, _jalan(0.0, t)]], u)
