extends RefCounted
## Rupa cangkokan di badan kesatria, dan rupanya saat tergeletak. Tiap cangkokan mengganti
## beberapa potongan rangkanya; tulang aslinya masih mengintip di sambungannya.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Tulang := preload("res://versi/3d-kota-bedah/scripts/view/tulang.gd")
const Tengkorak := preload("res://versi/3d-kota-bedah/scripts/view/tengkorak.gd")
const Cangkok := preload("res://versi/3d-kota-bedah/scripts/dunia/cangkok.gd")
const Jasad := preload("res://versi/3d-kota-bedah/scripts/view/jasad.gd")

const P: int = Adonan.Sel.POLOS
const OTOT: int = 34
const KULIT: int = 33
const LEMAK: int = 38
const SABUK: int = 18
const PETI: int = 60
const BESI: Color = Color(0.36, 0.37, 0.43, 0.04)
const BAJA: Color = Color(0.74, 0.77, 0.83, 0.06)
const KARAT: Color = Color(0.5, 0.2, 0.14, 0.03)
const KUNINGAN: Color = Color(0.8, 0.56, 0.24, 0.08)
const PERUNGGU: Color = Color(0.52, 0.35, 0.16, 0.04)
const BENANG: Color = Color(0.1, 0.05, 0.06, 0)
const DARAH: Color = Color(0.5, 0.05, 0.06, 0.1)
const KACA: Color = Color(0.62, 1.0, 0.45, 0.72)
const GAGANG: Color = Color(0.34, 0.2, 0.13, 0)

static var _simpan: Dictionary = {}


## Potongan yang diganti: nama potongan -> bentuk.
static func bentuk(id: String) -> Dictionary:
	if not _simpan.has(id):
		_simpan[id] = _buat(id)
	return _simpan[id]


static func _buat(id: String) -> Dictionary:
	match id:
		"lengan_gergaji":
			return {"lengan_ka": _lengan(), "hasta_ka": _hasta_gergaji(), "tangan_ka": _kosong()}
		"lengan_kait":
			return {"lengan_ka": _lengan(), "hasta_ka": _hasta_kait(), "tangan_ka": _kosong()}
		"lengan_peti":
			return {"lengan_ka": _lengan(), "hasta_ka": _hasta_peti(), "tangan_ka": _tutup_peti()}
		"kaki_penggerogot":
			return {"paha_ka": _paha_buas(1.0), "paha_ki": _paha_buas(-1.0), "betis_ka": _betis_buas(), "betis_ki": _betis_buas(), "telapak_ka": _cakar(), "telapak_ki": _cakar()}
		"kaki_kulit":
			return {"paha_ka": _paha_kulit(1.0), "paha_ki": _paha_kulit(-1.0), "betis_ka": _betis_kulit(1.0), "betis_ki": _betis_kulit(-1.0), "telapak_ka": _telapak_kulit(1.0), "telapak_ki": _telapak_kulit(-1.0)}
		"rusuk_balsam":
			return {"dada": _dada_balsam()}
		"rusuk_bilah":
			return {"dada": _dada_bilah()}
		"rusuk_bengkak":
			return {"dada": _dada_bengkak()}
		"rahang_penjepit":
			return {"rahang": _rahang_penjepit(), "kepala": _kepala_sekrup()}
		"rahang_lonceng":
			return {"rahang": _rahang_lonceng(), "kepala": _kepala_sabuk()}
	return {}


## Satu benda utuh untuk yang tergeletak, berpusat di titik nol.
static func benda(id: String) -> ArrayMesh:
	var kunci: String = "benda_" + id
	if _simpan.has(kunci):
		return _simpan[kunci]
	var a: Adonan = Adonan.new()
	var b: Dictionary = bentuk(id)
	match Cangkok.slot(id):
		"lengan":
			if b.is_empty():
				b = {"lengan_ka": Tulang._lengan(1.0), "hasta_ka": Tulang._hasta(1.0), "tangan_ka": Tulang._tangan(1.0, false)}
			var miring: Basis = Basis(Vector3.BACK, 0.7)
			var o: Vector3 = miring * Vector3(0, 0.34, 0)
			a.tempel(b["lengan_ka"], Transform3D(miring, o))
			var siku: Vector3 = o + miring * Vector3(0, -0.29, 0)
			var tekuk: Basis = miring * Basis(Vector3.BACK, 0.35)
			a.tempel(b["hasta_ka"], Transform3D(tekuk, siku))
			a.tempel(b["tangan_ka"], Transform3D(tekuk, siku + tekuk * Vector3(0, 0.0 if id == "lengan_peti" else -0.25, 0)))
		"kaki":
			if b.is_empty():
				b = {"betis_ka": Tulang._betis(1.0), "telapak_ka": Tulang._telapak(1.0), "betis_ki": Tulang._betis(-1.0), "telapak_ki": Tulang._telapak(-1.0)}
			for s: float in [1.0, -1.0]:
				var sisi: String = "_ka" if s > 0.0 else "_ki"
				var t: Transform3D = Transform3D(Basis(Vector3.BACK, 0.5 * s), Vector3(-0.1 * s, 0.24, 0.04 * s))
				a.tempel(b["betis" + sisi], t)
				a.tempel(b["telapak" + sisi], t * Transform3D(Basis.IDENTITY, Vector3(0, -0.41, 0)))
		"rusuk":
			a.tempel(b.get("dada", Tulang._dada()), Transform3D(Basis(Vector3.RIGHT, 0.2), Vector3(0, -0.2, 0)))
		"rahang":
			a.tempel(b.get("rahang", Tengkorak.rahang(Tulang.SENDI_RAHANG)), Transform3D(Basis.from_scale(Vector3.ONE * 1.9), Vector3(0, 0.12, 0.05)))
	_simpan[kunci] = a.jadi()
	return _simpan[kunci]


# --- Badan utuh -------------------------------------------------------------------------------

## Kulitnya polos: gambar kulit pasien penuh lebam dan bercak, dan di badan sebesar ini jadinya
## kotak-kotak.
const HANGAT: Color = Color(0.65, 0.56, 0.5, 0)
## Tangan dan kakinya merah keunguan, karena darahnya baru saja jalan lagi di udara beku.
const BARU: Color = Color(0.58, 0.41, 0.42, 0)
## Pinggir sayatannya masih bengkak dan lebam.
const LEBAM: Color = Color(0.4, 0.26, 0.31, 0)
const KAFAN: Color = Color(1.02, 0.96, 0.86, 0)
## Kafan yang jadi mantel dan cawatnya lebih tua, supaya terpisah dari kulitnya yang pucat.
const MANTEL: Color = Color(0.56, 0.5, 0.48, 0)
const RAMBUT: Color = Color(0.15, 0.095, 0.07, 0)
const BIBIR: Color = Color(0.6, 0.33, 0.29, 0)


## Sesudah dagingnya kembali. Panjang tulangnya tetap, jadi rangkanya tidak berubah. Dari
## belakang yang terlihat adalah kafannya, dipakai sebagai mantel.
static func badan_utuh() -> Dictionary:
	if _simpan.has("utuh"):
		return _simpan["utuh"]
	var isi: Dictionary = {"panggul": _panggul_utuh(), "dada": _dada_utuh(), "kepala": _kepala_utuh(), "rahang": _rahang_utuh()}
	var u: Dictionary = Tulang.UKURAN
	for s: float in [1.0, -1.0]:
		var sisi: String = "_ka" if s > 0.0 else "_ki"
		isi["lengan" + sisi] = _kulit_utuh(func(a: Adonan) -> void: Jasad.lengan(a, s, 0.88, u["lengan"]), HANGAT)
		isi["hasta" + sisi] = _kulit_utuh(func(a: Adonan) -> void: Jasad.hasta(a, s, 0.88, u["hasta"]), HANGAT.lerp(BARU, 0.5))
		isi["paha" + sisi] = _kulit_utuh(func(a: Adonan) -> void: Jasad.paha(a, s, 0.98, u["paha"]), HANGAT.lerp(BARU, 0.25) * Color(0.94, 0.92, 0.92, 1))
		isi["betis" + sisi] = _betis_utuh(s, u["betis"])
		isi["telapak" + sisi] = _kulit_utuh(func(a: Adonan) -> void: Jasad.telapak(a, s, 1.0), BARU)
		isi["tangan" + sisi] = tangan_utuh(s, false)
	_simpan["utuh"] = isi
	return isi


static func _kulit_utuh(isi: Callable, w: Color) -> ArrayMesh:
	var a: Adonan = _baru()
	a.pakai(P, w, 2.0)
	isi.call(a)
	return a.jadi()


## Kerangka tangan pemain memakai sumbu x untuk ibu jari, sedangkan Jasad memakai -z.
static func tangan_utuh(s: float, kepal: bool) -> ArrayMesh:
	var kunci: String = "tangan_utuh_%d_%d" % [int(s), int(kepal)]
	if not _simpan.has(kunci):
		var mentah: ArrayMesh = _kulit_utuh(func(a: Adonan) -> void:
			if kepal:
				Jasad.kepal(a, s, 0.94)
			else:
				Jasad.tangan(a, s, 0.92, 0.36, 0.8), BARU)
		var a: Adonan = _baru()
		a.tempel(mentah, Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3.ZERO))
		_simpan[kunci] = a.jadi()
	return _simpan[kunci]


static func _muka_utuh() -> Dictionary:
	return {
		"sel": P, "warna": HANGAT, "skala": 2.6, "mata": Color(0.68, 0.64, 0.56, 0), "mata_r": 0.0116, "manik": 0.54, "serong": 0.0,
		"soket": Color(0.4, 0.26, 0.25, 0), "dalam": 0.01, "gigi": 0, "hidung": 1.0, "gusi": Color(0.5, 0.24, 0.24, 0), "lidah": 0.0}


static func _kepala_utuh() -> ArrayMesh:
	var a: Adonan = Jasad.kepala(_muka_utuh())
	a.pakai(P, RAMBUT)
	a.sambung([Adonan.cincin(Vector3(0, -0.012, 0.05), Vector3(0, 1, 0.5), 0.062, 0.05, 10), Adonan.cincin(Vector3(0, 0.04, 0.036), Vector3(0, 1, 0.42), 0.086, 0.078, 10), Adonan.cincin(Vector3(0, 0.084, 0.02), Vector3(0, 1, 0.34), 0.086, 0.095, 10), Adonan.cincin(Vector3(0, 0.13, 0.016), Vector3(0, 1, 0.24), 0.078, 0.088, 10), Adonan.cincin(Vector3(0, 0.17, 0.01), Vector3.UP, 0.044, 0.052, 10)], [0.6, 0.85, 1.0, 1.25, 1.4])
	# Rambutnya disibakkan ke satu sisi, dan turun di depan telinga.
	for i: int in 7:
		var x: float = (float(i) - 3.0) * 0.02
		a.batang(Vector3(x - 0.012, 0.142, -0.064 + absf(x) * 0.4), Vector3(x * 1.1 + 0.016, [0.092, 0.1, 0.103, 0.108, 0.104, 0.096, 0.082][i], -0.098 + absf(x) * 0.46), [[0.0, 0.013], [0.6, 0.0095], [1.0, 0.003]], 4, [1.2, 1.05, 0.9])
	for s: float in [-1.0, 1.0]:
		for j: int in 3:
			var z: float = -0.036 + 0.026 * float(j)
			a.batang(Vector3(0.078 * s, 0.1, z), Vector3(0.081 * s, 0.006 - 0.014 * float(j), z + 0.006), [[0.0, 0.013], [0.6, 0.009], [1.0, 0.004]], 4)
		a.balok(Vector3(0.036 * s, 0.079, -0.1), Vector3(0.044, 0.011, 0.013), Basis(Vector3.BACK, -0.1 * s), 0.85)
	# Kelopaknya setengah turun, seperti orang yang baru bangun.
	a.pakai(P, HANGAT * Color(0.93, 0.86, 0.86, 1), 2.0)
	for s: float in [-1.0, 1.0]:
		a.balok(Vector3(0.0375 * s, 0.0598, -0.0915), Vector3(0.042, 0.014, 0.012), Basis(Vector3.UP, -0.37 * s) * Basis(Vector3.BACK, -0.1 * s), 0.95)
	a.pakai(P, BIBIR)
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0, -0.031, -0.1), Vector3(0.025 * s, -0.0325, -0.0895), [[0.0, 0.005], [1.0, 0.002]], 4)
	return a.jadi()


## Dagunya sudah lama tidak dicukur.
static func _rahang_utuh() -> ArrayMesh:
	var m: Dictionary = _muka_utuh()
	m["ubah"] = Jasad.katup
	m["warna"] = Color(0.44, 0.365, 0.33, 0)
	var a: Adonan = Jasad.rahang(m)
	a.pakai(P, BIBIR * 0.92)
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0, -0.0245, -0.097), Vector3(0.024 * s, -0.0235, -0.087), [[0.0, 0.0055], [1.0, 0.002]], 4)
	return a.jadi()


static func _dada_utuh() -> ArrayMesh:
	var a: Adonan = _baru()
	var b: Array = Jasad.irisan_dada(1.0, 0.94)
	b[b.size() - 2] = [0.485, 0.056, 0.052, 0.062, 0.85, 0.0, -0.002]
	b[b.size() - 1] = [0.545, 0.05, 0.05, 0.056, 0.7, 0.0, -0.012]
	a.pakai(P, HANGAT, 2.0)
	Jasad.badan(a, b, 12)
	# Leher di bawah dagunya, ketiaknya, dan sisi perutnya lebih gelap.
	for i: int in a._v.size():
		var v: Vector3 = a._v[i]
		var g: float = 1.0 - 0.34 * smoothstep(0.43, 0.5, v.y) - 0.26 * smoothstep(0.09, 0.16, absf(v.x)) * smoothstep(0.34, 0.24, v.y)
		a._c[i] = Color(a._c[i].r * g, a._c[i].g * g * lerpf(0.93, 1.0, g), a._c[i].b * g, a._c[i].a)
	# Lama tidak makan: rusuknya menonjol di balik kulit.
	Jasad.rusuk(a, b, 0.07, 0.262, 5, 0.0078, 0.66)
	# Sayatan pelajarannya sudah menutup, tetapi jahitannya belum dicabut.
	for g: Array in [[[0.42, 44.0], [0.345, 24.0], [0.27, 0.0]], [[0.42, -44.0], [0.345, -24.0], [0.27, 0.0]], [[0.27, 0.0], [0.13, 0.0], [-0.06, 0.0]]]:
		for lapis: Array in [[LEBAM, 0.0165, -0.0085], [Color(0.55, 0.17, 0.17, 0), 0.0058, 0.0062]]:
			a.pakai(P, lapis[0])
			for i: int in 2:
				a.batang(Jasad.di(b, float(g[i][0]), float(g[i][1]), float(lapis[2])), Jasad.di(b, float(g[i + 1][0]), float(g[i + 1][1]), float(lapis[2])), [[0.0, lapis[1]], [1.0, lapis[1]]], 6 if lapis[0] == LEBAM else 4)
		var titik: Array[Vector3] = []
		for t: Array in g:
			titik.append(Jasad.di(b, float(t[0]), float(t[1]), 0.008))
		Jasad.jahit(a, titik, Vector3(0, 0, -1), 0.05, 0.025)
	# Kafan di bahu, disimpul di depan leher dan jatuh sampai atas lutut.
	a.pakai(54, MANTEL, 2.2)
	var kain: Array[PackedVector3Array] = []
	for r: Array in [[0.476, 0.092, 0.088, 48.0], [0.436, 0.172, 0.122, 52.0], [0.36, 0.236, 0.152, 82.0], [0.16, 0.232, 0.172, 100.0], [-0.12, 0.244, 0.214, 106.0], [-0.42, 0.272, 0.276, 108.0]]:
		var q: PackedVector3Array = PackedVector3Array()
		for i: int in 13:
			var s: float = deg_to_rad(lerpf(float(r[3]), 360.0 - float(r[3]), float(i) / 12.0))
			var l: float = 1.0 + (0.11 if i % 2 else -0.11) * clampf(0.5 - float(r[0]), 0.0, 1.0)
			q.append(Vector3(sin(s) * float(r[1]) * l, float(r[0]) + (0.05 * float((i * 7) % 5) / 4.0 if float(r[0]) < -0.4 else 0.0), -cos(s) * float(r[2]) * l))
		kain.append(q)
	Jasad.kain(a, kain, [0.8, 1.05, 1.1, 1.0, 0.92, 0.75], false, 0.014)
	a.balok(Vector3(0, 0.432, -0.118), Vector3(0.075, 0.05, 0.045), Basis(Vector3.BACK, 0.3), 0.8)
	return a.jadi()


static func _panggul_utuh() -> ArrayMesh:
	var a: Adonan = _baru()
	a.pakai(P, HANGAT, 2.0)
	Jasad.badan(a, [[0.12, 0.112, 0.076, 0.082, 0.9], [0.04, 0.13, 0.086, 0.094, 1.0], [-0.04, 0.146, 0.094, 0.106, 0.95], [-0.13, 0.09, 0.07, 0.08, 0.6]], 10)
	a.pakai(54, MANTEL * 0.86, 2.6)
	Jasad.rok(a, [[0.05, 0.146, 0.106, 0.85], [0.0, 0.162, 0.122, 1.1], [-0.12, 0.178, 0.138, 1.0], [-0.27, 0.192, 0.152, 0.8]], 0.0, 360.0, 14, 0.12, 0.05)
	Jasad.gelang(a, 0.03, 0.164, 0.124, 0.04, Color(0.7, 0.5, 0.36, 0), 0.0, SABUK)
	return a.jadi()


## Betisnya dibebat, seperti semua orang yang berjalan jauh di musim dingin.
static func _betis_utuh(s: float, p: float) -> ArrayMesh:
	var a: Adonan = _baru()
	a.pakai(P, HANGAT.lerp(BARU, 0.4), 2.0)
	Jasad.betis(a, s, 0.98, p)
	for i: int in 5:
		var y: float = -0.1 - 0.062 * float(i)
		var r: float = [0.062, 0.062, 0.055, 0.046, 0.041][i]
		Jasad.gelang(a, y, r, r * 1.16, 0.052, KAFAN * (1.0 if i % 2 else 0.88), 0.06 if i % 2 else -0.06, 17, 0.01)
	return a.jadi()


# --- Alat -----------------------------------------------------------------------------------

static func _baru() -> Adonan:
	return Adonan.new()


static func _kosong() -> ArrayMesh:
	var a: Adonan = _baru()
	a.pakai(P, BESI)
	a.balok(Vector3.ZERO, Vector3.ONE * 0.004)
	return a.jadi()


## Tubuh berdaging lewat beberapa irisan: [y, x, z, setengah lebar, setengah tebal, terang].
static func _isi(a: Adonan, baris: Array, sisi: int = 8) -> void:
	var c: Array[PackedVector3Array] = []
	var g: Array[float] = []
	for b: Array in baris:
		var r: PackedVector3Array = PackedVector3Array()
		for k: int in sisi:
			var s: float = TAU * (float(k) + 0.5) / float(sisi)
			r.append(Vector3(float(b[1]) + cos(s) * float(b[3]), float(b[0]), float(b[2]) + sin(s) * float(b[4])))
		c.append(r)
		g.append(float(b[5]))
	a.sambung(c, g)


## Jahitan melingkar: benang miring di sekeliling anggota badan.
static func _jahit(a: Adonan, y: float, r: float, n: int = 7) -> void:
	a.pakai(P, BENANG)
	for i: int in n:
		var s: float = TAU * float(i) / float(n)
		var d: Vector3 = Vector3(cos(s), 0, sin(s))
		a.batang(d * r + Vector3(0, y + 0.018, 0), d.rotated(Vector3.UP, 0.12) * r + Vector3(0, y - 0.018, 0), [[0.0, 0.004], [1.0, 0.004]], 3)


static func _sabuk(a: Adonan, y: float, r: float, lebar: float, w: Color = Color(1.1, 0.95, 0.85, 0)) -> void:
	a.pakai(SABUK, w, 6.0)
	a.batang(Vector3(0, y + lebar * 0.5, 0), Vector3(0, y - lebar * 0.5, 0), [[0.0, r], [1.0, r * 0.97]], 8, [1.0, 0.8])
	a.pakai(P, KUNINGAN)
	a.balok(Vector3(0, y, -r - 0.004), Vector3(0.03, lebar * 0.8, 0.012))


# --- Lengan ----------------------------------------------------------------------------------

static func _lengan() -> ArrayMesh:
	var a: Adonan = _baru()
	a.tempel(Tulang._lengan(1.0), Transform3D.IDENTITY)
	a.pakai(OTOT, Color(1.0, 0.94, 0.92, 0.04), 5.0)
	_isi(a, [[-0.085, 0.0, 0.0, 0.026, 0.026, 0.7], [-0.12, 0.004, -0.004, 0.044, 0.046, 0.95], [-0.19, 0.004, -0.008, 0.055, 0.06, 1.05], [-0.26, 0.0, 0.0, 0.044, 0.046, 0.9], [-0.3, 0.0, 0.0, 0.034, 0.034, 0.7]])
	_jahit(a, -0.115, 0.047)
	return a.jadi()


static func _hasta_dasar(a: Adonan) -> void:
	a.pakai(KULIT, Color(1.05, 1.0, 0.92, 0.03), 5.0)
	_isi(a, [[0.03, 0.0, 0.006, 0.036, 0.036, 0.8], [-0.03, 0.004, 0.0, 0.052, 0.05, 1.0], [-0.09, 0.0, 0.0, 0.05, 0.045, 1.0], [-0.17, 0.0, 0.0, 0.036, 0.034, 0.9], [-0.22, 0.0, 0.0, 0.033, 0.031, 0.8]])
	_jahit(a, 0.002, 0.046)


static func _hasta_gergaji() -> ArrayMesh:
	var a: Adonan = _baru()
	_hasta_dasar(a)
	_sabuk(a, -0.08, 0.055, 0.034)
	_sabuk(a, -0.17, 0.043, 0.034)
	# Rangka busur dari punggung lengan, lalu bilah bergigi di depannya.
	a.pakai(P, BESI)
	a.batang(Vector3(0, -0.05, 0.062), Vector3(0, -0.9, 0.08), [[0.0, 0.016], [1.0, 0.013]], 5)
	a.balok(Vector3(0, -0.215, 0.02), Vector3(0.032, 0.034, 0.15))
	a.balok(Vector3(0, -0.89, 0.015), Vector3(0.026, 0.03, 0.15))
	a.pakai(P, BAJA)
	a.balok(Vector3(0, -0.55, -0.045), Vector3(0.01, 0.68, 0.075))
	for i: int in 13:
		var y: float = -0.235 - float(i) * 0.0505
		a.warna = DARAH if i % 5 == 2 or i > 10 else BAJA
		a.pelat(PackedVector3Array([Vector3(0, y, -0.08), Vector3(0, y - 0.047, -0.08), Vector3(0, y - 0.034, -0.128)]), Vector3(0.01, 0, 0))
	return a.jadi()


static func _hasta_kait() -> ArrayMesh:
	var a: Adonan = _baru()
	_hasta_dasar(a)
	_sabuk(a, -0.17, 0.043, 0.05)
	# Rantai dililitkan di lengan bawah.
	a.pakai(P, BESI)
	for i: int in 26:
		var s: float = float(i) * 0.62
		var y: float = -0.02 - float(i) * 0.0045
		var d: Vector3 = Vector3(cos(s), 0, sin(s)) * 0.06
		a.balok(d + Vector3(0, y, 0), Vector3(0.014 if i % 2 else 0.028, 0.022, 0.03), Basis(Vector3.UP, -s))
	a.pakai(P, BAJA)
	a.batang(Vector3(0, -0.2, 0), Vector3(0, -0.36, 0), [[0.0, 0.024], [0.3, 0.017], [1.0, 0.018]], 6)
	var lalu: Vector3 = Vector3(0, -0.35, 0)
	for i: int in 7:
		var s: float = lerpf(0.0, 3.7, float(i + 1) / 7.0)
		var kini: Vector3 = Vector3(0, -0.36 - sin(s) * 0.1, -0.1 + cos(s) * 0.1)
		a.batang(lalu, kini, [[0.0, 0.02 - float(i) * 0.0024], [1.0, 0.018 - float(i) * 0.0024]], 5)
		lalu = kini
	a.warna = DARAH
	a.batang(lalu, lalu + Vector3(0, 0.045, -0.012), [[0.0, 0.0045], [1.0, 0.001]], 4)
	return a.jadi()


static func _hasta_peti() -> ArrayMesh:
	var a: Adonan = _baru()
	_hasta_dasar(a)
	_sabuk(a, -0.07, 0.057, 0.04)
	_sabuk(a, -0.18, 0.043, 0.04)
	return a.jadi()


## Tutup peti mati. Titik nolnya di genggaman, mukanya menghadap ke depan.
static func _tutup_peti() -> ArrayMesh:
	var a: Adonan = _baru()
	a.pakai(KULIT, Color(1.05, 1.0, 0.92, 0.03), 5.0)
	a.balok(Vector3(0, 0.0, -0.01), Vector3(0.06, 0.09, 0.07))
	a.pakai(SABUK, Color(1.1, 0.95, 0.85, 0), 6.0)
	a.batang(Vector3(0, 0.12, -0.02), Vector3(0, -0.12, -0.02), [[0.0, 0.016], [1.0, 0.016]], 6)
	for y: float in [0.11, -0.11]:
		a.balok(Vector3(0, y, -0.05), Vector3(0.04, 0.03, 0.08))
	var tepi: Array[Vector2] = [Vector2(-0.12, 0.44), Vector2(0.12, 0.44), Vector2(0.235, 0.16), Vector2(0.15, -0.68), Vector2(-0.15, -0.68), Vector2(-0.235, 0.16)]
	var p: PackedVector3Array = PackedVector3Array()
	for v: Vector2 in tepi:
		p.append(Vector3(v.x, v.y, -0.085))
	a.pakai(PETI, Color(1.15, 1.1, 1.05, 0.02), 2.6)
	a.pelat(p, Vector3(0, 0, 0.04))
	a.pakai(P, BESI)
	for y: float in [0.1, -0.42]:
		a.balok(Vector3(0, y, -0.11), Vector3(0.44 if y > 0.0 else 0.36, 0.035, 0.012))
	# Salib di mukanya.
	a.pakai(P, PERUNGGU)
	a.balok(Vector3(0, -0.12, -0.113), Vector3(0.036, 0.4, 0.014))
	a.balok(Vector3(0, -0.02, -0.114), Vector3(0.2, 0.036, 0.014))
	for v: Vector2 in tepi:
		a.balok(Vector3(v.x * 0.86, v.y * 0.92, -0.108), Vector3(0.018, 0.018, 0.014))
	return a.jadi()


# --- Kaki ----------------------------------------------------------------------------------

static func _paha_buas(s: float) -> ArrayMesh:
	var a: Adonan = _baru()
	a.tempel(Tulang._paha(s), Transform3D.IDENTITY)
	a.pakai(OTOT, Color(0.94, 0.9, 0.9, 0.03), 4.0)
	_isi(a, [[-0.1, 0.0, 0.0, 0.04, 0.042, 0.7], [-0.15, 0.0, -0.01, 0.07, 0.078, 1.0], [-0.24, 0.0, -0.012, 0.076, 0.082, 1.05], [-0.36, 0.0, -0.004, 0.058, 0.06, 0.95], [-0.42, 0.0, 0.0, 0.05, 0.054, 0.75]])
	_jahit(a, -0.14, 0.072, 9)
	return a.jadi()


static func _betis_buas() -> ArrayMesh:
	var a: Adonan = _baru()
	a.pakai(KULIT, Color(0.76, 0.86, 0.68, 0.02), 4.0)
	_isi(a, [[0.03, 0.0, 0.0, 0.05, 0.054, 0.8], [-0.06, 0.0, 0.02, 0.062, 0.068, 1.0], [-0.16, 0.0, 0.028, 0.056, 0.066, 1.0], [-0.3, 0.0, 0.006, 0.034, 0.036, 0.9], [-0.41, 0.0, 0.0, 0.032, 0.034, 0.8]])
	# Duri tulang yang tumbuh keluar dari betisnya.
	a.pakai(Adonan.Sel.TULANG, Color.WHITE, 5.0)
	for i: int in 3:
		a.batang(Vector3(0, -0.08 - 0.09 * float(i), 0.07 - 0.01 * float(i)), Vector3(0, -0.02 - 0.09 * float(i), 0.17 - 0.02 * float(i)), [[0.0, 0.017], [1.0, 0.002]], 4)
	return a.jadi()


static func _cakar() -> ArrayMesh:
	var a: Adonan = _baru()
	a.pakai(KULIT, Color(0.74, 0.7, 0.68, 0.02), 4.0)
	a.sambung([Adonan.cincin(Vector3(0, -0.03, 0.08), Vector3.BACK, 0.03, 0.036, 6, Vector3.UP), Adonan.cincin(Vector3(0, -0.022, 0.0), Vector3.BACK, 0.046, 0.05, 6, Vector3.UP), Adonan.cincin(Vector3(0, -0.045, -0.1), Vector3.BACK, 0.06, 0.028, 6, Vector3.UP)], [0.8, 1.0, 0.9])
	for i: int in 4:
		var x: float = (float(i) - 1.5) * 0.032
		var buku: Vector3 = Vector3(x * 1.3, -0.036, -0.15 + absf(x) * 0.4)
		a.pakai(KULIT, Color(0.74, 0.7, 0.68, 0.02), 4.0)
		a.batang(Vector3(x, -0.046, -0.08), buku, [[0.0, 0.017], [1.0, 0.015]], 5)
		a.pakai(P, Color(0.16, 0.13, 0.12, 0.02))
		a.batang(buku, buku + Vector3(x * 0.3, -0.038, -0.075), [[0.0, 0.015], [0.5, 0.011], [1.0, 0.001]], 4)
	return a.jadi()


## Kulit kosong yang dipakai seperti celana kebesaran: berkerut dan melambai.
static func _lembar_kulit(a: Adonan, y0: float, y1: float, r0: float, r1: float, gerigi: float) -> void:
	a.pakai(KULIT, Color(1.14, 0.86, 0.74, 0.03), 4.0)
	var atas: PackedVector3Array = PackedVector3Array()
	var tengah: PackedVector3Array = PackedVector3Array()
	var bawah: PackedVector3Array = PackedVector3Array()
	for k: int in 10:
		var s: float = TAU * float(k) / 10.0
		var d: Vector3 = Vector3(cos(s), 0, sin(s))
		var lipat: float = 1.0 if k % 2 else 0.78
		atas.append(d * r0 * lerpf(1.0, lipat, 0.4) + Vector3(0, y0, 0))
		tengah.append(d * lerpf(r0, r1, 0.55) * lipat * 1.08 + Vector3(0, lerpf(y0, y1, 0.55), 0.01))
		bawah.append(d * r1 * lipat + Vector3(0, y1 + gerigi * (0.0 if k % 3 else 1.0), 0.016))
	a.sambung([atas, tengah, bawah], [0.85, 1.05, 0.8], false)


static func _paha_kulit(s: float) -> ArrayMesh:
	var a: Adonan = _baru()
	a.tempel(Tulang._paha(s), Transform3D.IDENTITY)
	_lembar_kulit(a, -0.08, -0.45, 0.05, 0.075, 0.05)
	_jahit(a, -0.09, 0.05, 8)
	return a.jadi()


static func _betis_kulit(s: float) -> ArrayMesh:
	var a: Adonan = _baru()
	a.tempel(Tulang._betis(s), Transform3D.IDENTITY)
	_lembar_kulit(a, 0.0, -0.4, 0.052, 0.07, 0.07)
	# Tali di bawah lutut, ujungnya terurai.
	a.pakai(P, Color(0.5, 0.36, 0.24, 0))
	a.batang(Vector3(0, -0.055, 0), Vector3(0, -0.085, 0), [[0.0, 0.06], [1.0, 0.06]], 8)
	a.batang(Vector3(0.05 * s, -0.07, 0.03), Vector3(0.09 * s, -0.2, 0.06), [[0.0, 0.006], [1.0, 0.003]], 3)
	return a.jadi()


static func _telapak_kulit(s: float) -> ArrayMesh:
	var a: Adonan = _baru()
	a.tempel(Tulang._telapak(s), Transform3D.IDENTITY)
	a.pakai(KULIT, Color(1.08, 0.82, 0.7, 0.03), 4.0)
	a.sambung([Adonan.cincin(Vector3(0, -0.034, 0.07), Vector3.BACK, 0.032, 0.034, 6, Vector3.UP), Adonan.cincin(Vector3(0, -0.026, 0.0), Vector3.BACK, 0.042, 0.046, 6, Vector3.UP), Adonan.cincin(Vector3(0, -0.046, -0.09), Vector3.BACK, 0.05, 0.022, 6, Vector3.UP)], [0.8, 1.0, 0.85])
	return a.jadi()


# --- Rusuk ---------------------------------------------------------------------------------

static func _dada_balsam() -> ArrayMesh:
	var a: Adonan = _baru()
	a.tempel(Tulang._dada(), Transform3D.IDENTITY)
	# Toples balsam di rongga dada, menyala dari sela rusuk.
	a.pakai(Adonan.Sel.KACA, KACA, 5.0)
	a.batang(Vector3(0, 0.08, 0.0), Vector3(0, 0.33, 0.0), [[0.0, 0.07], [0.1, 0.092], [0.8, 0.088], [1.0, 0.05]], 8, [0.7, 1.0, 1.1, 0.9])
	a.pakai(P, KUNINGAN)
	a.batang(Vector3(0, 0.055, 0), Vector3(0, 0.085, 0), [[0.0, 0.088], [1.0, 0.088]], 8)
	a.batang(Vector3(0, 0.325, 0), Vector3(0, 0.355, 0), [[0.0, 0.056], [1.0, 0.044]], 8)
	# Dua pipa ke punggung, dengan katup yang terlihat dari belakang.
	for s: float in [-1.0, 1.0]:
		a.pakai(P, KUNINGAN)
		a.batang(Vector3(0.03 * s, 0.34, 0.02), Vector3(0.075 * s, 0.4, 0.12), [[0.0, 0.014], [1.0, 0.014]], 5)
		a.batang(Vector3(0.075 * s, 0.4, 0.12), Vector3(0.075 * s, 0.18, 0.145), [[0.0, 0.014], [1.0, 0.012]], 5)
		a.pakai(Adonan.Sel.KACA, KACA, 7.0)
		a.batang(Vector3(0.075 * s, 0.2, 0.145), Vector3(0.075 * s, 0.08, 0.14), [[0.0, 0.02], [0.2, 0.032], [0.85, 0.032], [1.0, 0.016]], 6)
	_sabuk_dada(a, 0.12)
	return a.jadi()


static func _sabuk_dada(a: Adonan, y: float) -> void:
	a.pakai(SABUK, Color(1.0, 0.86, 0.76, 0), 5.0)
	a.sambung([Adonan.cincin(Vector3(0, y + 0.02, 0.012), Vector3.UP, 0.15, 0.112, 10), Adonan.cincin(Vector3(0, y - 0.02, 0.012), Vector3.UP, 0.148, 0.11, 10)], [1.0, 0.8], false)


static func _dada_bilah() -> ArrayMesh:
	var a: Adonan = _baru()
	a.tempel(Tulang._dada(), Transform3D.IDENTITY)
	# Daging tipis di sela rusuk, tempat senjata-senjata itu tertancap.
	a.pakai(OTOT, Color(0.86, 0.8, 0.8, 0.03), 4.0)
	_isi(a, [[0.1, 0.0, 0.01, 0.092, 0.06, 0.7], [0.22, 0.0, 0.01, 0.12, 0.076, 1.0], [0.34, 0.0, 0.01, 0.1, 0.064, 0.8]], 8)
	for b: Array in [[Vector3(0.06, 0.32, 0.07), Vector3(0.34, 0.62, 0.44), 0], [Vector3(-0.07, 0.3, 0.07), Vector3(-0.42, 0.5, 0.36), 1], [Vector3(0.02, 0.2, 0.09), Vector3(0.14, 0.3, 0.6), 2], [Vector3(-0.05, 0.14, 0.08), Vector3(-0.3, 0.1, 0.5), 0], [Vector3(0.1, 0.2, 0.03), Vector3(0.5, 0.16, 0.2), 2], [Vector3(-0.02, 0.36, 0.06), Vector3(-0.12, 0.76, 0.34), 1]]:
		senjata(a, b[0], b[1], int(b[2]))
	return a.jadi()


## Senjata yang tertancap. macam: 0 pedang, 1 belati, 2 anak panah. Ujungnya di p.
static func senjata(a: Adonan, p: Vector3, q: Vector3, macam: int) -> void:
	var d: Vector3 = (q - p).normalized()
	var s: Vector3 = d.cross(Vector3.UP if absf(d.y) < 0.8 else Vector3.RIGHT).normalized()
	var l: float = p.distance_to(q)
	if macam == 2:
		a.pakai(P, Color(0.62, 0.44, 0.26, 0.03))
		a.batang(p, q, [[0.0, 0.0135], [1.0, 0.012]], 4)
		a.pakai(P, Color(0.82, 0.8, 0.72, 0.05))
		var n: Vector3 = d.cross(s)
		for k: Vector3 in [s, -s, n]:
			a.pelat(PackedVector3Array([q - d * 0.13, q - d * 0.1 + k * 0.034, q - d * 0.01 + k * 0.034, q]), k.cross(d) * 0.004)
		return
	var bilah: float = l * (0.62 if macam == 0 else 0.5)
	a.pakai(P, BAJA)
	a.balok(p + d * bilah * 0.5, Vector3(0.036, bilah, 0.008), Basis(s, d, s.cross(d)))
	a.pakai(P, KUNINGAN if macam == 0 else BESI)
	a.balok(p + d * bilah, Vector3(0.16 if macam == 0 else 0.07, 0.022, 0.022), Basis(s, d, s.cross(d)))
	a.pakai(P, GAGANG)
	a.batang(p + d * bilah, q, [[0.0, 0.013], [1.0, 0.012]], 5)
	a.pakai(P, KUNINGAN)
	a.batang(q, q + d * 0.03, [[0.0, 0.018], [1.0, 0.014]], 5)


static func _dada_bengkak() -> ArrayMesh:
	var a: Adonan = _baru()
	a.tempel(Tulang._dada(), Transform3D.IDENTITY)
	# Karung perut yang dijejalkan ke rusuk dan meluber ke depan dan ke punggung.
	a.pakai(KULIT, Color(1.05, 1.02, 0.86, 0.06), 3.0)
	_isi(a, [[-0.06, 0.0, -0.02, 0.08, 0.08, 0.6], [0.0, 0.0, -0.03, 0.135, 0.15, 0.9], [0.08, 0.0, -0.03, 0.155, 0.185, 1.05], [0.17, 0.0, -0.015, 0.14, 0.165, 1.05], [0.26, 0.0, 0.0, 0.104, 0.115, 0.9], [0.32, 0.0, 0.0, 0.05, 0.05, 0.7]], 9)
	for b: Array in [[Vector3(0.06, 0.16, 0.145), 0.05], [Vector3(-0.075, 0.08, 0.135), 0.062], [Vector3(0.03, 0.03, 0.12), 0.036], [Vector3(-0.09, 0.12, -0.15), 0.045]]:
		a.pakai(LEMAK, Color(1.1, 0.96, 0.6, 0.35), 8.0)
		var o: Vector3 = b[0]
		var r: float = b[1]
		a.batang(o - Vector3(0, r, 0), o + Vector3(0, r, 0), [[0.0, r * 0.3], [0.25, r * 0.85], [0.6, r], [1.0, r * 0.35]], 7, [0.7, 1.0, 1.15, 0.9])
	a.pakai(P, BENANG)
	for i: int in 7:
		var y: float = -0.02 + 0.035 * float(i)
		a.batang(Vector3(-0.026, y, -0.205 + 0.06 * absf(y - 0.08)), Vector3(0.026, y + 0.012, -0.205 + 0.06 * absf(y - 0.08)), [[0.0, 0.005], [1.0, 0.005]], 3)
	return a.jadi()


# --- Rahang ---------------------------------------------------------------------------------

static func _kepala_sekrup() -> ArrayMesh:
	var a: Adonan = _baru()
	a.tempel(Tengkorak.kepala(), Transform3D.IDENTITY)
	a.pakai(P, BESI)
	a.sambung([Adonan.cincin(Vector3(0, 0.086, 0.012), Vector3.UP, 0.094, 0.116, 10), Adonan.cincin(Vector3(0, 0.062, 0.012), Vector3.UP, 0.095, 0.117, 10)], [1.0, 0.8], false)
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0.09 * s, 0.074, 0.01), Vector3(0.14 * s, 0.074, 0.01), [[0.0, 0.012], [0.6, 0.012], [0.61, 0.024], [1.0, 0.024]], 6)
		a.batang(Vector3(0.088 * s, 0.06, 0.01), Vector3(0.07 * s, -0.03, 0.0), [[0.0, 0.011], [1.0, 0.011]], 4)
	return a.jadi()


static func _rahang_penjepit() -> ArrayMesh:
	var a: Adonan = _baru()
	a.pakai(P, BAJA)
	for s: float in [-1.0, 1.0]:
		var titik: Array[Vector3] = [Vector3(0.066 * s, 0.0, 0.0), Vector3(0.08 * s, -0.06, -0.04), Vector3(0.074 * s, -0.09, -0.11), Vector3(0.036 * s, -0.08, -0.18), Vector3(0.008 * s, -0.052, -0.205)]
		for i: int in 4:
			a.batang(titik[i], titik[i + 1], [[0.0, 0.017 - 0.0028 * float(i)], [1.0, 0.0145 - 0.0028 * float(i)]], 5)
		for i: int in 5:
			var p: Vector3 = titik[1].lerp(titik[3], 0.12 + 0.2 * float(i))
			a.batang(p, p + Vector3(-0.014 * s, 0.044, 0.0), [[0.0, 0.009], [1.0, 0.001]], 4)
	a.pakai(P, KUNINGAN)
	a.batang(Vector3(-0.092, 0.0, 0.0), Vector3(0.092, 0.0, 0.0), [[0.0, 0.015], [0.12, 0.015], [0.13, 0.008], [0.87, 0.008], [0.88, 0.015], [1.0, 0.015]], 6)
	return a.jadi()


static func _kepala_sabuk() -> ArrayMesh:
	var a: Adonan = _baru()
	a.tempel(Tengkorak.kepala(), Transform3D.IDENTITY)
	# Sabuk kulit dari dagu ke ubun-ubun, tempat loncengnya digantung.
	a.pakai(SABUK, Color(1.1, 0.9, 0.8, 0), 6.0)
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0.074 * s, -0.05, 0.0), Vector3(0.088 * s, 0.07, 0.01), [[0.0, 0.014], [1.0, 0.014]], 4)
		a.batang(Vector3(0.088 * s, 0.07, 0.01), Vector3(0.0, 0.168, 0.014), [[0.0, 0.014], [1.0, 0.014]], 4)
	return a.jadi()


static func _rahang_lonceng() -> ArrayMesh:
	var a: Adonan = _baru()
	a.tempel(Tengkorak.rahang(Tulang.SENDI_RAHANG), Transform3D.IDENTITY)
	a.pakai(P, BESI)
	a.batang(Vector3(0, -0.08, -0.07), Vector3(0, -0.13, -0.085), [[0.0, 0.008], [1.0, 0.008]], 4)
	a.pakai(P, PERUNGGU)
	a.batang(Vector3(0, -0.12, -0.085), Vector3(0, -0.25, -0.085), [[0.0, 0.016], [0.1, 0.034], [0.2, 0.044], [0.24, 0.05], [0.3, 0.045], [0.62, 0.049], [0.66, 0.056], [0.72, 0.052], [0.88, 0.066], [1.0, 0.078]], 9, [0.9, 1.1, 0.8, 1.45, 0.7, 1.0, 1.45, 0.7, 0.95, 1.4])
	a.pakai(P, Color(0.16, 0.1, 0.05, 0))
	a.batang(Vector3(0, -0.248, -0.085), Vector3(0, -0.253, -0.085), [[0.0, 0.066], [1.0, 0.06]], 9)
	a.pakai(P, BESI)
	a.batang(Vector3(0, -0.22, -0.085), Vector3(0, -0.278, -0.085), [[0.0, 0.006], [0.6, 0.017], [1.0, 0.012]], 5)
	return a.jadi()
