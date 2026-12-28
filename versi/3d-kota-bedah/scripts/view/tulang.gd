extends RefCounted
## Potongan kerangka kesatria. Tiap potongan berpusat di sendinya, dan anggota badan
## memanjang ke -Y. Depan adalah -Z. Ukurannya mengikuti rangka orang dewasa, dengan
## batang tulang sedikit dipertebal supaya terbaca dari kamera belakang.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Tengkorak := preload("res://versi/3d-kota-bedah/scripts/view/tengkorak.gd")

## Letak sendi, dalam meter. Dipakai juga oleh Rangka.
const UKURAN: Dictionary = {
	"tinggi_panggul": 0.93, "paha_x": 0.095, "paha_y": -0.03, "paha": 0.42, "betis": 0.41, "mata_kaki": 0.075,
	"pinggang": 0.10, "bahu_x": 0.185, "bahu_y": 0.372, "leher": Vector3(0.0, 0.535, -0.012), "lengan": 0.29, "hasta": 0.25, "genggam": 0.075,
}
## Sama dengan letak rahang di Rangka.
const SENDI_RAHANG: Vector3 = Vector3(0, -0.012, 0)


static func buat() -> Dictionary:
	return {
		"panggul": _panggul(), "dada": _dada(), "kepala": Tengkorak.kepala(), "rahang": Tengkorak.rahang(SENDI_RAHANG),
		"lengan_ka": _lengan(1.0), "lengan_ki": _lengan(-1.0), "hasta_ka": _hasta(1.0), "hasta_ki": _hasta(-1.0),
		"tangan_ka": _tangan(1.0, true), "tangan_ki": _tangan(-1.0, false),
		"paha_ka": _paha(1.0), "paha_ki": _paha(-1.0), "betis_ka": _betis(1.0), "betis_ki": _betis(-1.0),
		"telapak_ka": _telapak(1.0), "telapak_ki": _telapak(-1.0), "pedang": _pedang(),
	}


static func _baru() -> Adonan:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.TULANG, Color.WHITE, 3.2)
	return a


static func _panggul() -> ArrayMesh:
	var a: Adonan = _baru()
	# Tulang kelangkang dan ekor.
	a.sambung([
		Adonan.cincin(Vector3(0, 0.085, 0.045), Vector3.UP, 0.048, 0.03, 5), Adonan.cincin(Vector3(0, 0.02, 0.062), Vector3.UP, 0.05, 0.022, 5),
		Adonan.cincin(Vector3(0, -0.06, 0.05), Vector3.UP, 0.014, 0.012, 5)], [1.0, 0.85, 0.7])
	for s: float in [-1.0, 1.0]:
		# Sayap panggul: pelat melengkung dari belakang ke depan.
		var luar: Array = [Vector3(0.035, 0.075, 0.07), Vector3(0.095, 0.112, 0.055), Vector3(0.142, 0.09, 0.0), Vector3(0.132, 0.045, -0.055)]
		var dalam: Array = [Vector3(0.04, 0.0, 0.06), Vector3(0.082, -0.005, 0.045), Vector3(0.098, -0.02, 0.0), Vector3(0.09, -0.015, -0.035)]
		for i: int in 3:
			var p: PackedVector3Array = PackedVector3Array()
			for v: Vector3 in [luar[i], luar[i + 1], dalam[i + 1], dalam[i]]:
				p.append(Vector3(v.x * s, v.y, v.z))
			a.pelat(p, Vector3(0.012 * s, 0.012, 0.0))
		a.batang(Vector3(0.075 * s, 0.012, -0.025), Vector3(0.012 * s, -0.045, -0.062), [[0.0, 0.026], [0.5, 0.013], [1.0, 0.017]], 4)
		a.batang(Vector3(0.09 * s, -0.02, 0.01), Vector3(0.05 * s, -0.105, 0.012), [[0.0, 0.03], [0.5, 0.017], [1.0, 0.02]], 4, [1.0, 0.85, 0.75])
		a.batang(Vector3(0.05 * s, -0.1, 0.012), Vector3(0.014 * s, -0.05, -0.058), [[0.0, 0.016], [1.0, 0.012]], 4)
	return a.jadi()


static func _dada() -> ArrayMesh:
	var a: Adonan = _baru()
	# Ruas tulang belakang: melengkung seperti huruf S.
	for i: int in 13:
		var t: float = float(i) / 12.0
		var p: Vector3 = Vector3(0, -0.025 + t * 0.44, 0.035 + sin(t * PI * 0.95) * 0.045 - t * 0.02)
		a.balok(p, Vector3(0.05 - t * 0.014, 0.026, 0.042 - t * 0.01), Basis.IDENTITY, 0.82)
		a.balok(p + Vector3(0, -0.006, 0.034), Vector3(0.012, 0.014, 0.034), Basis(Vector3.RIGHT, 0.4))
	# Tujuh pasang rusuk.
	var lebar: Array[float] = [0.078, 0.108, 0.128, 0.139, 0.143, 0.14, 0.128]
	for i: int in 7:
		var y: float = 0.378 - float(i) * 0.043
		for s: float in [-1.0, 1.0]:
			var c: Array[PackedVector3Array] = []
			var ruas: int = 6 if i < 5 else 4
			for k: int in ruas + 1:
				var u: float = float(k) / 6.0 * PI
				var maju: float = 0.086 if i > 0 else 0.066
				var q: Vector3 = Vector3(sin(u) * lebar[i] * s, y - (1.0 - cos(u)) * (0.018 + float(i) * 0.006), -0.012 + cos(u) * maju)
				var d: Vector3 = Vector3(cos(u) * lebar[i] * s, -sin(u) * 0.03, -sin(u) * maju)
				c.append(Adonan.cincin(q, d, 0.0115, 0.0085, 4, Vector3.UP, PI / 4.0))
			a.sambung(c, [0.7, 0.92, 1.0, 1.0, 1.0, 0.92, 0.8])
	# Tulang dada.
	a.sambung([
		Adonan.cincin(Vector3(0, 0.372, -0.082), Vector3.UP, 0.032, 0.013, 4, Vector3.FORWARD, PI / 4.0), Adonan.cincin(Vector3(0, 0.33, -0.1), Vector3.UP, 0.021, 0.012, 4, Vector3.FORWARD, PI / 4.0),
		Adonan.cincin(Vector3(0, 0.2, -0.108), Vector3.UP, 0.025, 0.012, 4, Vector3.FORWARD, PI / 4.0), Adonan.cincin(Vector3(0, 0.155, -0.1), Vector3.UP, 0.008, 0.007, 4, Vector3.FORWARD, PI / 4.0)])
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0.022 * s, 0.375, -0.085), Vector3(0.19 * s, 0.392, -0.01), [[0.0, 0.017], [0.35, 0.011], [0.7, 0.011], [1.0, 0.015]], 4)
		# Belikat.
		a.pelat(PackedVector3Array([Vector3(0.06 * s, 0.37, 0.088), Vector3(0.172 * s, 0.385, 0.05), Vector3(0.165 * s, 0.335, 0.06), Vector3(0.088 * s, 0.215, 0.094)]), Vector3(0, 0, 0.013))
		a.batang(Vector3(0.07 * s, 0.35, 0.1), Vector3(0.195 * s, 0.392, 0.025), [[0.0, 0.009], [1.0, 0.017]], 4)
	# Leher: tujuh ruas yang terlihat di bawah dagu, masing-masing bertaji ke belakang.
	for i: int in 7:
		var t: float = float(i) / 6.0
		var p: Vector3 = Vector3(0, 0.4 + t * 0.122, 0.028 - sin(t * PI) * 0.012 - t * 0.022)
		a.balok(p, Vector3(0.041 - t * 0.006, 0.0155, 0.032), Basis.IDENTITY, 0.86)
		a.balok(p + Vector3(0, -0.003, 0.024), Vector3(0.012, 0.009, 0.026), Basis(Vector3.RIGHT, 0.35))
	return a.jadi()


static func _lengan(s: float) -> ArrayMesh:
	var a: Adonan = _baru()
	a.tulang(Vector3.ZERO, Vector3(0, -0.29, 0), 0.0165, 1.7)
	a.balok(Vector3(-0.012 * s, 0.004, 0), Vector3(0.05, 0.046, 0.044))
	return a.jadi()


static func _hasta(s: float) -> ArrayMesh:
	var a: Adonan = _baru()
	a.tulang(Vector3(0.011 * s, 0.0, 0.0), Vector3(0.016 * s, -0.25, -0.004), 0.0105, 1.75, 4)
	a.tulang(Vector3(-0.012 * s, 0.022, 0.012), Vector3(-0.012 * s, -0.245, 0.004), 0.0095, 1.75, 4)
	return a.jadi()


## Tangan: telapak dari empat tulang, lalu jari dua ruas. Menggenggam atau terbuka.
static func _tangan(s: float, genggam: bool) -> ArrayMesh:
	var a: Adonan = _baru()
	a.balok(Vector3(0, -0.012, 0), Vector3(0.042, 0.026, 0.024))
	for i: int in 4:
		var x: float = (float(i) - 1.5) * 0.0145
		var pangkal: Vector3 = Vector3(x * 0.8, -0.022, 0)
		var buku: Vector3 = Vector3(x * 1.15, -0.078, -0.004)
		a.batang(pangkal, buku, [[0.0, 0.0065], [0.5, 0.005], [1.0, 0.0085]], 4)
		if genggam:
			a.batang(buku, buku + Vector3(0, -0.016, -0.034), [[0.0, 0.0075], [1.0, 0.0065]], 4)
			a.batang(buku + Vector3(0, -0.016, -0.034), buku + Vector3(0, 0.02, -0.044), [[0.0, 0.007], [1.0, 0.005]], 4)
		else:
			var ujung: Vector3 = buku + Vector3(x * 0.5, -0.036, -0.012)
			a.batang(buku, ujung, [[0.0, 0.0075], [0.5, 0.005], [1.0, 0.0065]], 4)
			a.batang(ujung, ujung + Vector3(x * 0.2, -0.026, -0.018), [[0.0, 0.0065], [1.0, 0.003]], 4)
	var ibu: Vector3 = Vector3(-0.026 * s, -0.02, -0.006)
	var sendi: Vector3 = ibu + Vector3(-0.018 * s, -0.034, -0.016) if not genggam else ibu + Vector3(0.0, -0.03, -0.034)
	a.batang(ibu, sendi, [[0.0, 0.008], [1.0, 0.0075]], 4)
	a.batang(sendi, sendi + (Vector3(-0.006 * s, -0.028, -0.006) if not genggam else Vector3(0.022 * s, -0.016, -0.008)), [[0.0, 0.007], [1.0, 0.004]], 4)
	return a.jadi()


static func _paha(s: float) -> ArrayMesh:
	var a: Adonan = _baru()
	a.tulang(Vector3(0.012 * s, 0.0, 0), Vector3(0, -0.42, 0), 0.0215, 1.7)
	a.balok(Vector3(-0.012 * s, 0.006, 0), Vector3(0.05, 0.044, 0.044))
	a.balok(Vector3(0, -0.412, -0.03), Vector3(0.034, 0.04, 0.018), Basis.IDENTITY, 0.75)
	return a.jadi()


static func _betis(s: float) -> ArrayMesh:
	var a: Adonan = _baru()
	a.tulang(Vector3.ZERO, Vector3(0, -0.41, 0), 0.0185, 1.8)
	a.tulang(Vector3(0.026 * s, -0.03, 0.014), Vector3(0.022 * s, -0.405, 0.006), 0.0075, 1.7, 4)
	return a.jadi()


static func _telapak(s: float) -> ArrayMesh:
	var a: Adonan = _baru()
	# Tumit, punggung kaki, lalu lima jari.
	a.sambung([
		Adonan.cincin(Vector3(0, -0.045, 0.058), Vector3.BACK, 0.016, 0.018, 5, Vector3.UP), Adonan.cincin(Vector3(0, -0.04, 0.02), Vector3.BACK, 0.025, 0.028, 5, Vector3.UP),
		Adonan.cincin(Vector3(0, -0.032, -0.03), Vector3.BACK, 0.027, 0.02, 5, Vector3.UP), Adonan.cincin(Vector3(0, -0.05, -0.085), Vector3.BACK, 0.032, 0.012, 5, Vector3.UP)], [0.85, 1.0, 1.0, 0.8])
	a.balok(Vector3(0, -0.008, 0.004), Vector3(0.044, 0.03, 0.044), Basis.IDENTITY, 0.8)
	for i: int in 5:
		var x: float = (float(i) - 2.0) * 0.0145
		var besar: float = 0.0105 if (i == 0 and s > 0.0) or (i == 4 and s < 0.0) else 0.0072
		a.batang(Vector3(x * 0.9, -0.05, -0.078), Vector3(x * 1.25, -0.063, -0.142 + absf(x) * 0.25), [[0.0, besar], [0.6, besar * 0.8], [1.0, besar * 0.7]], 4)
	return a.jadi()


## Pedang panjang kesatria. Titik nol di genggaman, bilahnya ke -Y.
static func _pedang() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color("c9ced8"))
	var c: Array[PackedVector3Array] = []
	for s: Array in [[-0.085, 0.031, 0.009], [-0.8, 0.024, 0.007], [-0.93, 0.013, 0.005], [-1.0, 0.001, 0.001]]:
		c.append(PackedVector3Array([Vector3(0, float(s[0]), -float(s[1])), Vector3(float(s[2]), float(s[0]), 0), Vector3(0, float(s[0]), float(s[1])), Vector3(-float(s[2]), float(s[0]), 0)]))
	a.sambung(c, [0.75, 1.1, 1.25, 1.4])
	a.warna = Color("8a6a35")
	a.batang(Vector3(0, -0.075, -0.12), Vector3(0, -0.075, 0.12), [[0.0, 0.014], [0.15, 0.01], [0.5, 0.015], [0.85, 0.01], [1.0, 0.014]], 4)
	a.batang(Vector3(0, 0.12, 0), Vector3(0, 0.165, 0), [[0.0, 0.012], [0.5, 0.024], [1.0, 0.012]], 6)
	a.warna = Color("3a2620")
	a.batang(Vector3(0, -0.07, 0), Vector3(0, 0.125, 0), [[0.0, 0.0125], [0.5, 0.014], [1.0, 0.0115]], 5)
	return a.jadi()
