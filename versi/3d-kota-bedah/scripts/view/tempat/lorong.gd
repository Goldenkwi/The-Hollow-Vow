extends Node3D
## Gambar Lorong Pencuri Mayat. Semua letak diambil dari sim/tempat/lorong.gd.
## Bayangan sudut dan pendar lampu dimasukkan ke warna titik (_w), lalu lampu sungguhan
## menambah di atasnya. Alpha warna titik berarti menyala sendiri.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Noda := preload("res://versi/3d-kota-bedah/scripts/view/noda.gd")
const D := preload("res://versi/3d-kota-bedah/scripts/sim/tempat/lorong.gd")

## Sel tekstur dari tools/art/bedah/sel/lorong.mjs.
const TEMBOK: int = 58
const LEMPENG: int = 59
const PAPAN: int = 60
const BASAH: int = 61
const PAHAT: int = 62
const GAMBAR: int = 63

const PUTIH: Color = Color(1, 1, 1, 0)
const BESI: Color = Color(0.17, 0.19, 0.22, 0)
const KUNINGAN: Color = Color(0.85, 0.55, 0.2, 0)
const KAYU: Color = Color(0.85, 0.8, 0.75, 0)
const KAYU_TUA: Color = Color(0.5, 0.45, 0.42, 0)
const TALI: Color = Color(0.6, 0.47, 0.3, 0)
const KAFAN: Color = Color(0.9, 0.9, 0.85, 0)
const TANAH: Color = Color(0.17, 0.12, 0.09, 0)
const GELAP: Color = Color(0.015, 0.018, 0.02, 0)
const DARAH: Color = Color(0.46, 0.02, 0.03, 0.1)
const API: Color = Color(1.0, 0.76, 0.32, 1.0)
const EMAS: Color = Color("ffb14a")
const TEAL: Color = Color("6b9d97")

## [letak, warna, energi, jarak, goyang api]
const LAMPU: Array = [
	[Vector3(2.2, 1.95, -4.2), EMAS, 2.6, 7.0, 1.0],
	[Vector3(-1.5, 2.0, -10.5), EMAS, 2.4, 7.0, 1.0],
	[Vector3(1.4, 2.0, 0.2), Color("8fa79c"), 0.85, 7.5, 0.0],
	[Vector3(-4.6, 1.9, -16.9), EMAS, 2.6, 7.5, 1.0],
	[Vector3(0, 5.4, -22.3), Color("ff3322"), 2.6, 9.0, 0.0],
	[Vector3(-3.0, 2.5, -28.9), EMAS, 2.6, 7.5, 1.0],
	[Vector3(0, 3.9, -32.2), EMAS, 2.6, 6.0, 0.6],
	[Vector3(6.0, 2.1, -22.6), EMAS, 2.3, 6.5, 1.0],
	[Vector3(5.4, 3.6, -17.6), TEAL, 1.2, 8.0, 0.0],
	[Vector3(-6.3, 3.4, -24.4), TEAL, 1.7, 8.0, 0.0],
	[Vector3(5.2, 0.8, -28.8), EMAS, 1.7, 4.2, 1.0],
	[Vector3(-6.7, 0.8, -23.9), EMAS, 1.5, 3.8, 1.0],
	[Vector3(-1.75, 1.35, -3.3), EMAS, 1.5, 3.6, 1.0],
]
## Pendar yang dilukis ke warna titik: [letak, jari-jari, tambahan].
const PENDAR: Array = [
	[Vector3(3.2, 1.6, -4.2), 3.6, Vector3(0.75, 0.5, 0.2)],
	[Vector3(-2.6, 1.8, -10.6), 3.4, Vector3(0.75, 0.5, 0.2)],
	[Vector3(2.8, 0.8, 0.0), 3.4, Vector3(0.0, 0.35, 0.33)],
	[Vector3(-5.3, 1.0, -16.9), 3.6, Vector3(0.7, 0.45, 0.18)],
	[Vector3(0, 7.2, -22.3), 3.4, Vector3(0.9, 0.05, 0.03)],
	[Vector3(0, 0, -22.3), 2.9, Vector3(0.65, 0.0, 0.0)],
	[Vector3(-3.1, 2.3, -29.7), 3.4, Vector3(0.75, 0.5, 0.2)],
	[Vector3(0, 3.6, -33.0), 2.8, Vector3(0.6, 0.38, 0.14)],
	[Vector3(-2.0, 2.4, -33.2), 2.6, Vector3(0.5, 0.36, 0.18)], [Vector3(2.0, 2.4, -33.2), 2.6, Vector3(0.5, 0.36, 0.18)],
	[Vector3(6.9, 1.9, -22.6), 3.0, Vector3(0.7, 0.45, 0.18)],
	[Vector3(5.3, 0.4, -29.6), 2.3, Vector3(0.62, 0.38, 0.14)],
	[Vector3(-7.2, 0.4, -23.9), 2.0, Vector3(0.6, 0.38, 0.14)],
	[Vector3(-2.3, 0.9, -3.5), 1.9, Vector3(0.6, 0.38, 0.14)],
	# Jelaga di atas lampu.
	[Vector3(3.3, 2.7, -4.2), 1.0, Vector3(-0.9, -0.8, -0.7)],
	[Vector3(-2.7, 2.9, -10.6), 1.0, Vector3(-0.9, -0.8, -0.7)],
	[Vector3(-3.1, 3.3, -29.8), 0.9, Vector3(-0.9, -0.8, -0.7)],
]
## Kolom lengkung: rapat di dekat kaki, supaya lengkungnya mulus.
const IRIS: Array[float] = [-1.0, -0.95, -0.82, -0.6, -0.3, 0.0, 0.3, 0.6, 0.82, 0.95, 1.0]

var bahan: ShaderMaterial = null

var _tengah: float = (D.KIRI + D.KANAN) * 0.5
var _lampu: Array[OmniLight3D] = []
var _daun: Array[Node3D] = []
var _rantai: Node3D = null
var _gantung: Node3D = null
var _jasad: Array[Node3D] = []
var _air: MeshInstance3D = null
var _air_mesh: Array[ArrayMesh] = []
var _tetes: Array[MeshInstance3D] = []
var _berkas: StandardMaterial3D = null
var _peti: Dictionary = {}


func siapkan() -> void:
	bahan = Adonan.bahan(0.0, 1.0)
	_buat_peti()
	_saluran(0.0, -7.0)
	_saluran(-7.0, -14.0)
	_ujung_masuk()
	_gerbang()
	_ruang_kubah()
	_kubah()
	_tiang()
	_tangga()
	_pintu()
	_isi_saluran()
	_rel()
	_isi_depan()
	_isi_samping()
	_isi_belakang()
	_dinding_tulang()
	_gantungan()
	_jejak()
	_cahaya()


# --- Alat ------------------------------------------------------------------------

func _pasang(a: Adonan, bayang: bool = true, induk: Node3D = null) -> MeshInstance3D:
	var m: MeshInstance3D = MeshInstance3D.new()
	m.mesh = a.jadi()
	m.material_override = bahan
	if not bayang:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		m.layers = 3
	(self if induk == null else induk).add_child(m)
	return m


static func _acak(p: Vector3) -> float:
	return fposmod(sin(p.dot(Vector3(12.9898, 78.233, 37.719))) * 43758.5453, 1.0)


## Makin dekat ke bidang kedua dan ketiga, makin gelap. Bidang tempat titik itu sendiri
## menempel tidak dihitung.
func _pojok(p: Vector3) -> float:
	var d: Array[float] = []
	if p.z > D.UJUNG - 0.4:
		d = [absf(p.y - (D.JALAN if p.x < D.PARIT + 0.01 else 0.1)), absf(p.x - D.KIRI), absf(D.KANAN - p.x), absf(D.kubah_saluran(p.x) - p.y), absf(p.z - D.UJUNG) + 0.4]
	elif p.z > D.BELAKANG - 0.05:
		var dx: float = D.SETENGAH - absf(p.x)
		d = [absf(p.y), absf(dx), absf(p.z - D.BELAKANG), absf(D.UJUNG - D.TEBAL - p.z), absf(D.langit(p.x, p.z) - p.y), maxf(0.0, Vector2(absf(p.x), absf(p.z - D.PUSAT.y)).distance_to(Vector2.ONE * D.TIANG) - 0.5)]
	else:
		var n: int = clampi(ceili((D.ANAK_MULAI - p.z) / D.ANAK_DALAM), 0, D.ANAK)
		d = [absf(p.y - D.ANAK_NAIK * float(n)), absf(D.TANGGA - absf(p.x)), absf(p.z - D.DAUN), absf(D.lengkung(p.x / D.TANGGA, D.TANGGA_DUDUK, D.TANGGA_PUNCAK) - p.y)]
	d.sort()
	return lerpf(0.42, 1.0, smoothstep(0.0, 1.5, d[1])) * lerpf(0.6, 1.0, smoothstep(0.0, 1.6, d[2]))


func _pendar(p: Vector3, c: Vector3) -> Vector3:
	for l: Array in PENDAR:
		var d: float = p.distance_to(l[0]) / float(l[1])
		if d < 1.0:
			c += (l[2] as Vector3) * (1.0 - d) * (1.0 - d)
	return c


## Warna titik untuk bangunan.
func _w(p: Vector3, tinta: Color = PUTIH) -> Color:
	var k: float = _pojok(p) * (0.94 + 0.12 * _acak((p * 4.0).round()))
	var c: Vector3 = _pendar(p, Vector3(0.6, 0.66, 0.66) * k)
	return Color(clampf(c.x, 0.03, 1.0) * tinta.r, clampf(c.y, 0.03, 1.0) * tinta.g, clampf(c.z, 0.03, 1.0) * tinta.b, tinta.a)


## Warna titik untuk benda: tidak ikut digelapkan oleh dinding, hanya oleh lantai.
func _wb(p: Vector3, tinta: Color = PUTIH) -> Color:
	var alas: float = D.JALAN if p.z > D.UJUNG and p.x < D.PARIT else 0.0
	var k: float = lerpf(0.55, 1.0, smoothstep(0.0, 0.55, p.y - alas))
	var c: Vector3 = _pendar(p, Vector3(0.74, 0.78, 0.76) * k)
	return Color(clampf(c.x, 0.03, 1.0) * tinta.r, clampf(c.y, 0.03, 1.0) * tinta.g, clampf(c.z, 0.03, 1.0) * tinta.b, tinta.a)


func _bidang(a: Adonan, p: Vector3, q: Vector3, r: Vector3, s: Vector3, luar: Vector3, tinta: Color = PUTIH) -> void:
	a.segiempat(p, q, r, s, luar, _w(p, tinta), _w(q, tinta), _w(r, tinta), _w(s, tinta))


## Balok yang tiap titiknya kena bayangan dan pendar.
func _blok(a: Adonan, pusat: Vector3, ukuran: Vector3, b: Basis = Basis.IDENTITY, tinta: Color = PUTIH, kecil: float = 1.0, sela: float = 1.0) -> void:
	var h: Vector3 = ukuran * 0.5
	var t: PackedVector3Array = PackedVector3Array()
	var w: PackedColorArray = PackedColorArray()
	for y: float in [-1.0, 1.0]:
		for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var k: float = kecil if y > 0.0 else 1.0
			t.append(pusat + b * Vector3(s.x * h.x * k, y * h.y, s.y * h.z * k))
			w.append(_wb(t[-1], tinta))
	for f: Array in [[0, 1, 2, 3, Vector3.DOWN], [4, 5, 6, 7, Vector3.UP], [0, 1, 5, 4, Vector3.FORWARD], [2, 3, 7, 6, Vector3.BACK], [1, 2, 6, 5, Vector3.RIGHT], [3, 0, 4, 7, Vector3.LEFT]]:
		var k: float = sela if absf((f[4] as Vector3).y) > 0.5 else 1.0
		a.segiempat(t[f[0]], t[f[1]], t[f[2]], t[f[3]], b * (f[4] as Vector3), _kali(w[f[0]], k), _kali(w[f[1]], k), _kali(w[f[2]], k), _kali(w[f[3]], k))


static func _kali(w: Color, k: float) -> Color:
	return Color(w.r * k, w.g * k, w.b * k, w.a)


## Kulit plester yang masih bertahan di pojok: utuh di samping tiang (jangkar), makin habis
## ke arah ujung. tinggi positif naik dari alas dinding, negatif menggantung dari alurnya.
func _sisa_plester(a: Adonan, o: Vector3, ke: Vector3, n: Vector3, jangkar: float, ujung: float, dasar: float, tinggi: float, benih: float) -> void:
	const N: int = 14
	var di: Callable = func(q: Vector2) -> Vector3: return o + ke * q.x + Vector3.UP * q.y
	var w: Callable = func(q: Vector2, k: float) -> Color: return _w(di.call(q), Color(k * 1.06, k * 1.08, k, 0))
	var tebal: Vector3 = n * 0.026
	var naik: float = signf(tinggi)
	var puncak: Array[Vector2] = []
	for i: int in N + 1:
		var u: float = float(i) / float(N)
		var h: float = pow(1.0 - u, 0.6) * (0.86 + 0.14 * sin(u * 9.0 + benih)) + (0.2 * _acak(Vector3(i, benih, 3)) - 0.1) * (1.0 - u * 0.6)
		puncak.append(Vector2(lerpf(jangkar, ujung, u), dasar + tinggi * maxf(h, 0.015)))
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3((p - o).dot(ke) * 0.6, -p.y * 0.6, float(PAHAT))
	for i: int in N:
		var p: Vector2 = puncak[i]
		var q: Vector2 = puncak[i + 1]
		var p0: Vector2 = Vector2(p.x, dasar)
		var q0: Vector2 = Vector2(q.x, dasar)
		var pm: Vector2 = p0.lerp(p, 0.55)
		var qm: Vector2 = q0.lerp(q, 0.55)
		a.segiempat(di.call(p0) + tebal, di.call(q0) + tebal, di.call(qm) + tebal, di.call(pm) + tebal, n, w.call(p0, 0.7), w.call(q0, 0.7), w.call(qm, 0.95), w.call(pm, 0.95))
		a.segiempat(di.call(pm) + tebal, di.call(qm) + tebal, di.call(q) + tebal, di.call(p) + tebal, n, w.call(pm, 0.95), w.call(qm, 0.95), w.call(q, 1.05), w.call(p, 1.05))
		# Tebal bibirnya, lalu bayangannya di batu kalau ia menggantung.
		var k: float = 1.3 if naik > 0.0 else 0.35
		a.segiempat(di.call(p), di.call(q), di.call(q) + tebal, di.call(p) + tebal, Vector3.UP * naik, w.call(p, k), w.call(q, k), w.call(q, k), w.call(p, k))
		if naik < 0.0:
			var turun: Vector2 = Vector2(0, -0.045)
			a.segiempat(di.call(p) + n * 0.006, di.call(q) + n * 0.006, di.call(q + turun) + n * 0.006, di.call(p + turun) + n * 0.006, n, w.call(p, 0.2), w.call(q, 0.2), w.call(q, 0.45), w.call(p, 0.45))
	a.uv_khusus = Callable()


## Rembesan air: gambar batunya sama, hanya lebih gelap dan kehijauan, melebar ke bawah.
func _rembes(a: Adonan, o: Vector3, ke: Vector3, n: Vector3, s: float, atas: float, bawah: float, lebar: float, benih: float) -> void:
	a.pakai(TEMBOK, PUTIH, 0.42)
	var lalu: Array = []
	for i: int in 8:
		var u: float = float(i) / 7.0
		var l: float = lebar * (0.3 + 0.7 * u) * (0.7 + 0.6 * _acak(Vector3(i, benih, 1)))
		var t: float = s + (_acak(Vector3(i, benih, 2)) - 0.5) * 0.14
		var k: float = lerpf(0.85, 0.36, sin(minf(u * 1.4, 1.0) * PI * 0.5))
		var kini: Array = []
		for j: Array in [[-1.0, 0.92], [-0.5, k], [0.45, k], [1.0, 0.92]]:
			var p: Vector3 = o + ke * (t + l * float(j[0])) + Vector3.UP * lerpf(atas, bawah, u) + n * 0.012
			kini.append([p, _w(p, Color(float(j[1]) * 0.82, float(j[1]), float(j[1]) * 0.9, 0))])
		if not lalu.is_empty():
			for j: int in 3:
				a.segiempat(lalu[j][0], lalu[j + 1][0], kini[j + 1][0], kini[j][0], n, lalu[j][1], lalu[j + 1][1], kini[j + 1][1], kini[j][1])
		lalu = kini


## Relung yang ditutup bata dari luar. Beberapa batanya sudah didorong dari dalam.
func _relung_bata(a: Adonan, o: Vector3, ke: Vector3, n: Vector3, s: float, lebar: float, duduk: float, puncak: float) -> void:
	var b: Basis = Basis(Vector3.UP, atan2(n.x, n.z))
	_lengkung(a, o + ke * s + Vector3.UP * duduk + n * 0.03, ke, Vector2(lebar, puncak - duduk), Vector2(lebar + 0.26, puncak - duduk + 0.26), 0.34, 9)
	for t: float in [-1.0, 1.0]:
		_pilar(a, o + ke * (s + t * (lebar + 0.13)), n, 0.26, 0.2, 0.0, duduk)
	a.pakai(Adonan.Sel.POLOS, GELAP, 1.0)
	for i: int in 8:
		var t0: float = lerpf(-1.0, 1.0, float(i) / 8.0)
		var t1: float = lerpf(-1.0, 1.0, float(i + 1) / 8.0)
		a.segiempat(o + ke * (s + t0 * lebar) + n * 0.012, o + ke * (s + t1 * lebar) + n * 0.012, o + ke * (s + t1 * lebar) + n * 0.012 + Vector3.UP * D.lengkung(t1, duduk, puncak), o + ke * (s + t0 * lebar) + n * 0.012 + Vector3.UP * D.lengkung(t0, duduk, puncak), n)
	var lubang: Vector2 = Vector2(0.12, duduk - 0.12)
	var baris: int = 0
	var y: float = 0.08
	while y < puncak - 0.04:
		var x: float = -lebar - (0.17 if baris % 2 else 0.0)
		while x < lebar:
			var x0: float = maxf(x, -lebar)
			var x1: float = minf(x + 0.34, lebar)
			var m: Vector2 = Vector2((x0 + x1) * 0.5, y)
			x += 0.34
			if x1 - x0 < 0.06 or m.y + 0.06 > D.lengkung(clampf(m.x / lebar, -1.0, 1.0), duduk, puncak) or (m - lubang).length() < 0.24:
				continue
			var h: float = _acak(Vector3(m.x * 9.0, baris, 5))
			var k: float = 0.7 + 0.45 * h
			a.pakai(PAHAT, PUTIH, 0.9)
			_blok(a, o + ke * (s + m.x) + Vector3.UP * y + n * (0.035 + 0.035 * h), Vector3(x1 - x0 - 0.028, 0.132, 0.09), b * Basis(Vector3.BACK, (h - 0.5) * 0.06), Color(k, k * 0.6, k * 0.47, 0), 1.0, 0.35)
		y += 0.158
		baris += 1
	# Bata yang jatuh, dan jari yang mencengkeram bibir lubangnya.
	a.pakai(PAHAT, PUTIH, 0.9)
	for i: int in 4:
		var h: Vector3 = Vector3(_acak(Vector3(i, 1, 15)), _acak(Vector3(i, 2, 15)), _acak(Vector3(i, 3, 15)))
		_blok(a, o + ke * (s - 0.5 + h.x * 1.1) + n * (0.3 + 0.5 * h.y) + Vector3.UP * 0.07, Vector3(0.3, 0.13, 0.15), Basis.from_euler(Vector3(0.1 * h.x, h.z * 3.0, 0.12)), Color(0.85, 0.52, 0.42, 0))
	a.pakai(Adonan.Sel.TULANG, Color(0.86, 0.8, 0.62, 0.08), 4.0)
	for i: int in 4:
		var p: Vector3 = o + ke * (s + lubang.x - 0.12 + 0.07 * float(i)) + Vector3.UP * (lubang.y - 0.17 + 0.016 * float(i % 2)) + n * 0.05
		var q: Vector3 = p + n * 0.12 + Vector3.UP * 0.07
		var r: Vector3 = q + n * 0.03 - Vector3.UP * (0.13 + 0.03 * float(i % 2))
		a.tulang(p, q, 0.017)
		a.tulang(q, r, 0.015)
		a.tulang(r, r - n * 0.02 - Vector3.UP * 0.075, 0.012)


## Lilin yang ditinggalkan di lantai.
func _lilin(a: Adonan, p: Vector3, tinggi: float) -> void:
	a.pakai(Adonan.Sel.POLOS, Color(0.86, 0.72, 0.46, 0.3), 1.0)
	a.batang(p, p + Vector3.UP * tinggi, [[0.0, 0.07], [0.15, 0.04], [1.0, 0.032]], 6, [0.6, 0.9, 1.1])
	a.pakai(Adonan.Sel.POLOS, API, 1.0)
	a.batang(p + Vector3.UP * (tinggi + 0.01), p + Vector3.UP * (tinggi + 0.14), [[0.0, 0.012], [0.35, 0.03], [1.0, 0.003]], 5)


## Badan putar tegak. profil: [tinggi, jari-jari].
func _putaran(a: Adonan, di: Vector3, profil: Array, sisi: int, tinta: Color = PUTIH, putar: float = 0.0, tutup: bool = true) -> void:
	for i: int in profil.size() - 1:
		for k: int in sisi:
			var s: Vector3 = Vector3(cos(TAU * (float(k) + 0.5) / float(sisi) + putar), 0, sin(TAU * (float(k) + 0.5) / float(sisi) + putar))
			var t: Vector3 = Vector3(cos(TAU * (float(k) + 1.5) / float(sisi) + putar), 0, sin(TAU * (float(k) + 1.5) / float(sisi) + putar))
			var b: Array = profil[i]
			var c: Array = profil[i + 1]
			var luar: Vector3 = s + t + Vector3.UP * (float(b[1]) - float(c[1])) * 3.0 / maxf(absf(float(c[0]) - float(b[0])), 0.01)
			var p: Array[Vector3] = [di + s * float(b[1]) + Vector3.UP * float(b[0]), di + t * float(b[1]) + Vector3.UP * float(b[0]), di + t * float(c[1]) + Vector3.UP * float(c[0]), di + s * float(c[1]) + Vector3.UP * float(c[0])]
			a.segiempat(p[0], p[1], p[2], p[3], luar, _wb(p[0], tinta), _wb(p[1], tinta), _wb(p[2], tinta), _wb(p[3], tinta))
	if tutup:
		var u: Array = profil[-1]
		var o: Vector3 = di + Vector3.UP * float(u[0])
		for k: int in sisi:
			var s: Vector3 = o + Vector3(cos(TAU * (float(k) + 0.5) / float(sisi) + putar), 0, sin(TAU * (float(k) + 0.5) / float(sisi) + putar)) * float(u[1])
			var t: Vector3 = o + Vector3(cos(TAU * (float(k) + 1.5) / float(sisi) + putar), 0, sin(TAU * (float(k) + 1.5) / float(sisi) + putar)) * float(u[1])
			a.segitiga(o, s, t, Vector3.UP, _wb(o, tinta), _wb(s, tinta), _wb(t, tinta))


func _batang(a: Adonan, p: Vector3, q: Vector3, r: float, sisi: int = 4, tinta: Color = PUTIH, ujung: float = -1.0) -> void:
	a.warna = _wb((p + q) * 0.5, tinta)
	a.batang(p, q, [[0.0, r], [1.0, r if ujung < 0.0 else ujung]], sisi)


## Tali kendur dari p ke q.
func _tali(a: Adonan, p: Vector3, q: Vector3, kendur: float, r: float = 0.018, ruas: int = 6, tinta: Color = TALI) -> void:
	a.pakai(Adonan.Sel.POLOS, tinta, 2.0)
	var lalu: Vector3 = p
	for i: int in ruas:
		var u: float = float(i + 1) / float(ruas)
		var kini: Vector3 = p.lerp(q, u) + Vector3.DOWN * kendur * 4.0 * u * (1.0 - u)
		_batang(a, lalu, kini, r, 3, tinta)
		lalu = kini


func _rantai_lurus(a: Adonan, p: Vector3, q: Vector3, besar: float = 0.05, tinta: Color = BESI) -> void:
	a.pakai(Adonan.Sel.POLOS, tinta, 2.0)
	var n: int = maxi(1, roundi(p.distance_to(q) / (besar * 2.6)))
	var arah: Vector3 = (q - p).normalized()
	var x: Vector3 = arah.cross(Vector3.RIGHT if absf(arah.x) < 0.8 else Vector3.UP).normalized()
	var b: Basis = Basis(x, arah, x.cross(arah))
	for i: int in n:
		var o: Vector3 = p.lerp(q, (float(i) + 0.5) / float(n))
		_blok(a, o, Vector3(besar if i % 2 else besar * 0.35, besar * 3.0, besar * 0.35 if i % 2 else besar), b, tinta)


## Menempelkan bentuk jadi sambil menghitung ulang bayangan tiap titiknya.
func _tempel(a: Adonan, bentuk: ArrayMesh, t: Transform3D, tinta: Color = PUTIH) -> void:
	var isi: Array = bentuk.surface_get_arrays(0)
	var b: Basis = t.basis.orthonormalized()
	var v: PackedVector3Array = isi[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = isi[Mesh.ARRAY_NORMAL]
	var c: PackedColorArray = isi[Mesh.ARRAY_COLOR]
	var u: PackedVector2Array = isi[Mesh.ARRAY_TEX_UV]
	var s: PackedVector2Array = isi[Mesh.ARRAY_TEX_UV2]
	for i: int in v.size():
		var p: Vector3 = t * v[i]
		a._v.append(p)
		a._n.append(b * n[i])
		a._c.append(c[i] * _wb(p, Color(tinta.r, tinta.g, tinta.b, 1.0)))
		a._uv.append(u[i])
		a._s.append(s[i])


static func _di(p: Vector3, yaw: float = 0.0, pitch: float = 0.0, roll: float = 0.0, besar: float = 1.0) -> Transform3D:
	return Transform3D((Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch) * Basis(Vector3.BACK, roll)).scaled(Vector3.ONE * besar), p)


## Gambar dari sel 63 pada bidang datar. kotak: bagian selnya dalam 0..1.
func _tempel_gambar(a: Adonan, pusat: Vector3, kanan: Vector3, atas: Vector3, kotak: Rect2, tinta: Color = PUTIH) -> void:
	var luar: Vector3 = kanan.cross(atas)
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3:
		var d: Vector3 = p - pusat
		var u: float = clampf(d.dot(kanan) / kanan.length_squared() * 0.5 + 0.5, 0.01, 0.99)
		var v: float = clampf(0.5 - d.dot(atas) / atas.length_squared() * 0.5, 0.01, 0.99)
		return Vector3(kotak.position.x + u * kotak.size.x, kotak.position.y + v * kotak.size.y, float(GAMBAR))
	var t: Array[Vector3] = [pusat - kanan - atas, pusat + kanan - atas, pusat + kanan + atas, pusat - kanan + atas]
	a.segiempat(t[0], t[1], t[2], t[3], luar, _wb(t[0], tinta), _wb(t[1], tinta), _wb(t[2], tinta), _wb(t[3], tinta))
	a.uv_khusus = Callable()


## Dinding tegak sepanjang ke, dari petak kolom x baris. atas dan bawah: (letak, letak
## tengah petak) -> tinggi. lubang: [awal, akhir, bawah, atas] yang tidak digambar.
func _dinding(a: Adonan, o: Vector3, ke: Vector3, n: Vector3, kolom: Array[float], baris: Array[float], atas: Callable, bawah: Callable, lubang: Array = [], tinta: Color = PUTIH) -> void:
	kolom.sort()
	for i: int in kolom.size() - 1:
		var s0: float = kolom[i]
		var s1: float = kolom[i + 1]
		if s1 - s0 < 0.001:
			continue
		var m: float = (s0 + s1) * 0.5
		var b0: float = bawah.call(s0, m)
		var b1: float = bawah.call(s1, m)
		var a0: float = atas.call(s0, m)
		var a1: float = atas.call(s1, m)
		for j: int in baris.size() - 1:
			var lewat: bool = false
			for l: Array in lubang:
				if m > float(l[0]) and m < float(l[1]) and (baris[j] + baris[j + 1]) * 0.5 > float(l[2]) and (baris[j] + baris[j + 1]) * 0.5 < float(l[3]):
					lewat = true
			if lewat:
				continue
			var y: Array[float] = [clampf(baris[j], b0, maxf(a0, b0)), clampf(baris[j], b1, maxf(a1, b1)), clampf(baris[j + 1], b1, maxf(a1, b1)), clampf(baris[j + 1], b0, maxf(a0, b0))]
			if y[3] - y[0] < 0.001 and y[2] - y[1] < 0.001:
				continue
			var k: float = 0.93 + 0.14 * _acak(Vector3(m, baris[j], o.x + o.z))
			_bidang(a, o + ke * s0 + Vector3.UP * y[0], o + ke * s1 + Vector3.UP * y[1], o + ke * s1 + Vector3.UP * y[2], o + ke * s0 + Vector3.UP * y[3], n, Color(tinta.r * k, tinta.g * k, tinta.b * k, 0))


## Ceruk persegi di dinding: lima sisi dalam. terang: pengali warna di mulut dan di dasar.
func _ceruk(a: Adonan, o: Vector3, ke: Vector3, n: Vector3, l: Array, dalam: float, mulut: Color, dasar: Color) -> void:
	var p: Array[Vector3] = [o + ke * float(l[0]) + Vector3.UP * float(l[2]), o + ke * float(l[1]) + Vector3.UP * float(l[2]), o + ke * float(l[1]) + Vector3.UP * float(l[3]), o + ke * float(l[0]) + Vector3.UP * float(l[3])]
	var tengah: Vector3 = (p[0] + p[2]) * 0.5 - n * dalam * 0.5
	for i: int in 4:
		var q: Vector3 = p[i]
		var r: Vector3 = p[(i + 1) % 4]
		a.segiempat(q, r, r - n * dalam, q - n * dalam, tengah - (q + r) * 0.5 + n * dalam * 0.5, mulut, mulut, dasar, dasar)
	a.segiempat(p[0] - n * dalam, p[1] - n * dalam, p[2] - n * dalam, p[3] - n * dalam, n, dasar, dasar, dasar, dasar)


## Lengkung dari balok batu pahat. pusat di kaki lengkung, ke searah bentangnya.
func _lengkung(a: Adonan, pusat: Vector3, ke: Vector3, dalam: Vector2, luar: Vector2, lebar: float, ruas: int, tinta: Color = PUTIH) -> void:
	var s: Vector3 = Vector3.UP.cross(ke).normalized() * lebar * 0.5
	a.pakai(PAHAT, tinta, 0.85)
	for i: int in ruas:
		var t0: float = PI * (float(i) + 0.014) / float(ruas)
		var t1: float = PI * (float(i) + 0.986) / float(ruas)
		var g: float = (_acak(Vector3(i, pusat.z, pusat.x)) - 0.5) * 0.035
		var k: float = 0.86 + 0.24 * _acak(Vector3(i * 3, pusat.x, pusat.z))
		var w: Color = Color(tinta.r * k, tinta.g * k, tinta.b * k, 0)
		var e: Array[Vector3] = [ke * cos(t0) * (dalam.x + g) + Vector3.UP * sin(t0) * (dalam.y + g), ke * cos(t1) * (dalam.x + g) + Vector3.UP * sin(t1) * (dalam.y + g), ke * cos(t1) * luar.x + Vector3.UP * sin(t1) * luar.y, ke * cos(t0) * luar.x + Vector3.UP * sin(t0) * luar.y]
		var m: Vector3 = (e[0] + e[1] + e[2] + e[3]) * 0.25
		for f: Vector2i in [Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 3), Vector2i(3, 0)]:
			var q: Vector3 = e[f.x]
			var r: Vector3 = e[f.y]
			_bidang(a, pusat + q - s, pusat + r - s, pusat + r + s, pusat + q + s, (q + r) * 0.5 - m, w if f.x % 2 == 0 else _kali(w, 0.4))
		for t: float in [-1.0, 1.0]:
			_bidang(a, pusat + e[0] + s * t, pusat + e[1] + s * t, pusat + e[2] + s * t, pusat + e[3] + s * t, s * t, w)


## Pilar yang menempel di dinding, dari beberapa balok yang tidak persis sama.
func _pilar(a: Adonan, di: Vector3, n: Vector3, lebar: float, maju: float, dari: float, sampai: float, tinta: Color = PUTIH) -> void:
	a.pakai(PAHAT, tinta, 0.85)
	var b: Basis = Basis(Vector3.UP, atan2(n.x, n.z))
	var y: float = dari
	var i: int = 0
	while y < sampai - 0.01:
		var h: float = minf(sampai - y, 0.42 + 0.22 * _acak(di + Vector3(i, 0, 0)))
		if sampai - y - h < 0.2:
			h = sampai - y
		var k: float = 0.84 + 0.26 * _acak(di + Vector3(0, i, 0))
		var g: float = (_acak(di + Vector3(0, 0, i)) - 0.5) * 0.04
		var kaki: float = 0.09 if i == 0 or y + h > sampai - 0.01 else 0.0
		_blok(a, Vector3(di.x, y + h * 0.5, di.z) + n * (maju + kaki * 0.7) * 0.5, Vector3(lebar + kaki + g, h - 0.014, maju + kaki * 0.7), b, Color(tinta.r * k, tinta.g * k, tinta.b * k, 0), 1.0, 1.0 if i == 0 else 0.2)
		y += h
		i += 1


func _lantai(a: Adonan, dari: Vector2, sampai: Vector2, y: float, petak: Vector2i, tinta: Color = PUTIH) -> void:
	# Kotornya mengikuti letak di ruangan, bukan ulangan gambarnya.
	var warna: Callable = func(p: Vector3) -> Color:
		var k: float = 0.76 + 0.34 * _acak((p * 2.0).round())
		return _w(p, Color(tinta.r * k, tinta.g * k, tinta.b * k, 0))
	for i: int in petak.x:
		for j: int in petak.y:
			var t: Array[Vector3] = []
			for s: Vector2 in [Vector2(i, j), Vector2(i + 1, j), Vector2(i + 1, j + 1), Vector2(i, j + 1)]:
				t.append(Vector3(lerpf(dari.x, sampai.x, s.x / float(petak.x)), y, lerpf(dari.y, sampai.y, s.y / float(petak.y))))
			a.segiempat(t[0], t[1], t[2], t[3], Vector3.UP, warna.call(t[0]), warna.call(t[1]), warna.call(t[2]), warna.call(t[3]))


# --- Saluran ---------------------------------------------------------------------

## Setengah saluran dari z dari ke sampai: lantai, parit, dua dinding, kubah, dan rusuk.
func _saluran(dari: float, sampai: float) -> void:
	var a: Adonan = Adonan.new()
	var n: int = roundi((dari - sampai) / 0.7)
	a.pakai(LEMPENG, PUTIH, 0.42)
	_lantai(a, Vector2(D.KIRI, sampai), Vector2(D.PARIT - 0.3, dari), D.JALAN, Vector2i(5, 7))
	# Bibir parit: batu pahat yang tepinya terang, supaya undakannya terbaca.
	for i: int in n / 2 + 1:
		var z0: float = lerpf(dari, sampai, float(i) / float(n / 2 + 1))
		var z1: float = lerpf(dari, sampai, float(i + 1) / float(n / 2 + 1))
		var k: float = 0.95 + 0.3 * _acak(Vector3(z0, 5, 0))
		a.pakai(PAHAT, PUTIH, 0.9)
		_blok(a, Vector3(D.PARIT - 0.15, D.JALAN - 0.13, (z0 + z1) * 0.5), Vector3(0.3, 0.29, absf(z1 - z0) - 0.02), Basis.IDENTITY, Color(k, k, k * 0.96, 0))
	a.pakai(TEMBOK, PUTIH, 0.42)
	var kolom: Array[float] = []
	for i: int in n + 1:
		kolom.append(-lerpf(dari, sampai, float(i) / float(n)))
	var kanan: Array = []
	var kiri: Array = []
	for z: float in [4.2, 9.8]:
		if z > -dari and z < -sampai:
			kanan.append([z - 0.3, z + 0.3, 1.4, 2.05])
	for z: float in [1.4, 10.6]:
		if z > -dari and z < -sampai:
			kiri.append([z - 0.3, z + 0.3, 1.55, 2.15])
	for l: Array in kanan + kiri:
		kolom.append_array([float(l[0]), float(l[1])])
	var baris: Array[float] = [0.0, 0.2, 0.5, 0.95, 1.4, 1.55, 2.05, 2.15, D.DUDUK]
	var datar: Callable = func(_s: float, _m: float) -> float: return D.DUDUK
	var nol: Callable = func(_s: float, _m: float) -> float: return 0.0
	_dinding(a, Vector3(D.KANAN, 0, 0), Vector3.FORWARD, Vector3.LEFT, kolom, baris, datar, nol, kanan)
	_dinding(a, Vector3(D.KIRI, 0, 0), Vector3.FORWARD, Vector3.RIGHT, kolom, baris, datar, nol, kiri)
	for l: Array in kanan:
		_ceruk_lampu(a, Vector3(D.KANAN, 0, 0), Vector3.LEFT, l, absf(float(l[0]) - 3.9) < 0.1)
	for l: Array in kiri:
		_ceruk_lampu(a, Vector3(D.KIRI, 0, 0), Vector3.RIGHT, l, absf(float(l[0]) - 10.3) < 0.1)
	# Kubah tong.
	var rx: float = (D.KANAN - D.KIRI) * 0.5
	var ry: float = D.PUNCAK - D.DUDUK
	a.uv_khusus = func(p: Vector3, _m: Vector3) -> Vector3:
		return Vector3(p.z * 0.46, atan2((p.y - D.DUDUK) / ry, (p.x - _tengah) / rx) * 2.7 * 0.46, float(TEMBOK))
	for i: int in n:
		var z0: float = lerpf(dari, sampai, float(i) / float(n))
		var z1: float = lerpf(dari, sampai, float(i + 1) / float(n))
		for k: int in 12:
			var t0: float = PI * float(k) / 12.0
			var t1: float = PI * float(k + 1) / 12.0
			var p: Vector3 = Vector3(_tengah + cos(t0) * rx, D.DUDUK + sin(t0) * ry, 0)
			var q: Vector3 = Vector3(_tengah + cos(t1) * rx, D.DUDUK + sin(t1) * ry, 0)
			var g: float = 0.94 + 0.13 * _acak(Vector3(i, k, dari))
			_bidang(a, p + Vector3(0, 0, z0), q + Vector3(0, 0, z0), q + Vector3(0, 0, z1), p + Vector3(0, 0, z1), Vector3(_tengah, D.DUDUK, (z0 + z1) * 0.5) - (p + q) * 0.5 - Vector3(0, 0, (z0 + z1) * 0.5), Color(g, g, g, 0))
	a.uv_khusus = Callable()
	# Alur batu di kaki kubah.
	a.pakai(PAHAT, PUTIH, 0.85)
	for i: int in 5:
		var z: float = -D.RUAS * (float(i) + 0.5)
		if z < dari and z > sampai:
			for s: float in [-1.0, 1.0]:
				_blok(a, Vector3(_tengah + s * (rx - 0.05), D.DUDUK + 0.02, z), Vector3(0.14, 0.17, D.RUAS - 0.4))
	for i: int in range(1, 5):
		var z: float = -D.RUAS * float(i)
		if z <= dari and z > sampai:
			_lengkung(a, Vector3(_tengah, D.DUDUK, z), Vector3.RIGHT, Vector2(rx - 0.2, ry - 0.18), Vector2(rx + 0.05, ry + 0.05), 0.44, 11)
			_pilar(a, Vector3(D.KIRI, 0, z), Vector3.RIGHT, 0.46, 0.24, D.JALAN, D.DUDUK)
			_pilar(a, Vector3(D.KANAN, 0, z), Vector3.LEFT, 0.46, 0.24, 0.0, D.DUDUK)
			# Cincin besi di puncak lengkung, bekas tempat lampu gantung.
			a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
			_blok(a, Vector3(_tengah, D.PUNCAK - 0.26, z), Vector3(0.05, 0.18, 0.05), Basis.IDENTITY, BESI)
			_blok(a, Vector3(_tengah, D.PUNCAK - 0.38, z), Vector3(0.18, 0.05, 0.05), Basis.IDENTITY, BESI)
	# Dindingnya pernah diplester. Yang tersisa hanya beberapa petak, sisanya rembesan.
	for q: Array in [[-1.0, 2.57, 1.1, 2.24, -0.95, 1.0], [1.0, 2.57, 1.3, 0.05, 1.25, 2.0], [1.0, 8.63, 9.9, 0.05, 1.15, 5.0], [-1.0, 14.0, 12.9, 2.24, -0.85, 7.0]]:
		if float(q[2]) > -dari and float(q[2]) < -sampai:
			_sisa_plester(a, Vector3(D.KANAN if float(q[0]) > 0.0 else D.KIRI, 0, 0), Vector3.FORWARD, Vector3(-float(q[0]), 0, 0), q[1], q[2], q[3], q[4], q[5])
	for q: Array in [[1.0, 3.25, 0.32, 1.0], [-1.0, 3.3, 0.34, 2.0], [1.0, 7.8, 0.42, 3.0], [-1.0, 9.3, 0.4, 4.0], [-1.0, 0.8, 0.26, 5.0], [1.0, 11.0, 0.3, 6.0]]:
		if float(q[1]) > -dari and float(q[1]) < -sampai:
			_rembes(a, Vector3(D.KANAN if float(q[0]) > 0.0 else D.KIRI, 0, 0), Vector3.FORWARD, Vector3(-float(q[0]), 0, 0), q[1], D.DUDUK - 0.08, 0.05, q[2], q[3])
	# Batu yang menonjol dari dinding, supaya sinar lampu menangkap tepinya.
	a.pakai(TEMBOK, PUTIH, 0.42)
	for i: int in 9:
		var h: Vector3 = Vector3(_acak(Vector3(i, 1, dari)), _acak(Vector3(i, 2, dari)), _acak(Vector3(i, 3, dari)))
		var z: float = lerpf(dari - 0.4, sampai + 0.4, h.x)
		var s: float = 1.0 if i % 2 else -1.0
		var k: float = 0.54 + 0.22 * h.z
		_blok(a, Vector3(D.KANAN if s > 0.0 else D.KIRI, 0.45 + h.y * 1.5, z), Vector3(0.05 + 0.09 * h.z, 0.14 + 0.16 * h.y, 0.24 + 0.42 * _acak(h)), Basis(Vector3.RIGHT, (h.x - 0.5) * 0.07), Color(k, k, k, 0), 0.95)
	_pasang(a, false)


## Ceruk berisi lampu minyak dengan pelat pemantul kuningan. Yang mati hanya menyisakan wadah.
func _ceruk_lampu(a: Adonan, o: Vector3, n: Vector3, l: Array, nyala: bool) -> void:
	var m: Vector3 = o + Vector3.FORWARD * (float(l[0]) + float(l[1])) * 0.5 + Vector3.UP * float(l[2])
	a.pakai(PAHAT, PUTIH, 0.9)
	if nyala:
		_ceruk(a, o, Vector3.FORWARD, n, l, 0.34, Color(1.0, 0.72, 0.34, 0.5), Color(1.0, 0.66, 0.26, 0.95))
	else:
		_ceruk(a, o, Vector3.FORWARD, n, l, 0.34, _w(m, Color(0.6, 0.6, 0.6, 0)), Color(0.05, 0.055, 0.06, 0))
	# Ambang batu di bawah dan di atasnya.
	a.pakai(PAHAT, PUTIH, 0.9)
	_blok(a, m + n * 0.02 - Vector3.UP * 0.05, Vector3(0.16, 0.12, 0.82))
	_blok(a, m + n * 0.01 + Vector3.UP * (float(l[3]) - float(l[2]) + 0.07), Vector3(0.12, 0.16, 0.86))
	_lampu_minyak(a, m - n * 0.1 + Vector3.UP * 0.01, nyala, -n)


func _lampu_minyak(a: Adonan, p: Vector3, nyala: bool, belakang: Vector3 = Vector3.ZERO) -> void:
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 2.0)
	_putaran(a, p, [[0.0, 0.07], [0.03, 0.045], [0.07, 0.05], [0.11, 0.095], [0.16, 0.085], [0.19, 0.03], [0.22, 0.03]], 7, KUNINGAN)
	if belakang != Vector3.ZERO and nyala:
		a.pakai(Adonan.Sel.POLOS, Color(1.0, 0.74, 0.32, 0.55), 2.0)
		a.pelat(Adonan.cincin(p + belakang * 0.12 + Vector3.UP * 0.33, belakang, 0.15, 0.2, 9, Vector3.UP), belakang * 0.02)
	if nyala:
		a.pakai(Adonan.Sel.POLOS, API, 2.0)
		a.batang(p + Vector3.UP * 0.21, p + Vector3.UP * 0.42, [[0.0, 0.02], [0.3, 0.045], [0.65, 0.026], [1.0, 0.003]], 5)


## Dinding di belakang pemain: pintu dari bangsal, dan jeruji tempat air keluar ke kuburan.
func _ujung_masuk() -> void:
	var a: Adonan = Adonan.new()
	a.pakai(TEMBOK, PUTIH, 0.42)
	var rx: float = (D.KANAN - D.KIRI) * 0.5
	var kolom: Array[float] = [-1.5, -1.3, -0.8, 0.0, 0.8, 1.3, 1.5, 1.95, 2.42, 2.8, 3.18]
	for t: float in IRIS:
		kolom.append(_tengah + rx * t)
	var atas: Callable = func(s: float, _m: float) -> float: return D.kubah_saluran(s)
	var bawah: Callable = func(s: float, m: float) -> float: return D.lengkung(s / D.MASUK_LEBAR, 2.7, 3.7) if absf(m) < D.MASUK_LEBAR else 0.0
	_dinding(a, Vector3.ZERO, Vector3.RIGHT, Vector3.FORWARD, kolom, [0.0, 0.6, 1.2, 1.8, 2.4, 3.1, 3.9, 4.8], atas, bawah, [[2.42, 3.18, 0.0, 1.8]])
	_lengkung(a, Vector3(0, 2.7, 0.0), Vector3.RIGHT, Vector2(1.5, 1.0), Vector2(1.8, 1.3), 0.16, 9)
	for s: float in [-1.0, 1.0]:
		_pilar(a, Vector3(s * 1.65, 0, 0.0), Vector3.FORWARD, 0.3, 0.08, D.JALAN, 2.7)
	# Relung dan pintu kayu yang sudah tertutup di belakang pemain.
	a.pakai(TEMBOK, Color(0.7, 0.7, 0.7, 0), 0.42)
	for s: float in [-1.0, 1.0]:
		_bidang(a, Vector3(s * 1.5, 0.2, 0), Vector3(s * 1.5, 0.2, 1.5), Vector3(s * 1.5, 2.7, 1.5), Vector3(s * 1.5, 2.7, 0), Vector3(-s, 0, 0), Color(0.7, 0.7, 0.7, 0))
	for i: int in 8:
		var t0: float = PI * float(i) / 8.0
		var t1: float = PI * float(i + 1) / 8.0
		var p: Vector3 = Vector3(cos(t0) * 1.5, 2.7 + sin(t0), 0)
		var q: Vector3 = Vector3(cos(t1) * 1.5, 2.7 + sin(t1), 0)
		_bidang(a, p, q, q + Vector3(0, 0, 1.5), p + Vector3(0, 0, 1.5), Vector3(0, 2.7, 0) - (p + q) * 0.5, Color(0.6, 0.6, 0.6, 0))
	a.pakai(LEMPENG, PUTIH, 0.42)
	_lantai(a, Vector2(-1.5, 0), Vector2(1.5, 1.5), D.JALAN, Vector2i(2, 1), Color(0.8, 0.8, 0.8, 0))
	a.pakai(PAPAN, KAYU_TUA, 1.0)
	_blok(a, Vector3(0, 1.95, 1.47), Vector3(3.0, 3.5, 0.1), Basis.IDENTITY, KAYU_TUA)
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for y: float in [0.8, 2.3]:
		_blok(a, Vector3(0, y, 1.41), Vector3(2.8, 0.1, 0.03), Basis.IDENTITY, BESI)
	# Mulut parit: cahaya bulan dari kuburan, lewat jeruji yang tidak bisa dilewati siapa pun.
	a.pakai(Adonan.Sel.POLOS, Color(0.16, 0.5, 0.47, 0.75), 1.0)
	a.segiempat(Vector3(2.4, 0, 0.9), Vector3(3.2, 0, 0.9), Vector3(3.2, 1.8, 0.9), Vector3(2.4, 1.8, 0.9), Vector3.FORWARD, Color(0.05, 0.2, 0.2, 0.5), Color(0.05, 0.2, 0.2, 0.5), Color(0.22, 0.62, 0.58, 0.9), Color(0.22, 0.62, 0.58, 0.9))
	a.pakai(TEMBOK, PUTIH, 0.42)
	for x: float in [2.42, 3.18]:
		a.segiempat(Vector3(x, 0, 0), Vector3(x, 0, 0.9), Vector3(x, 1.8, 0.9), Vector3(x, 1.8, 0), Vector3(2.8 - x, 0, 0), Color(0.3, 0.5, 0.5, 0), Color(0.5, 1, 1, 0.1), Color(0.5, 1, 1, 0.1), Color(0.3, 0.5, 0.5, 0))
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for i: int in 5:
		_blok(a, Vector3(2.5 + 0.15 * float(i), 0.9, 0.05), Vector3(0.035, 1.8, 0.035), Basis.IDENTITY, BESI)
	for y: float in [0.6, 1.3]:
		_blok(a, Vector3(2.8, y, 0.05), Vector3(0.78, 0.05, 0.05), Basis.IDENTITY, BESI)
	# Kain kafan yang hanyut dan tersangkut di jeruji.
	a.pakai(Adonan.Sel.KAIN, KAFAN, 1.4)
	a.segiempat(Vector3(2.5, 0.7, -0.03), Vector3(2.8, 0.55, -0.05), Vector3(2.88, 0.08, -0.6), Vector3(2.45, 0.08, -0.45), Vector3(0, 0.6, -1), _wb(Vector3(2.5, 0.7, 0)), _wb(Vector3(2.8, 0.6, 0)), Color(0.35, 0.42, 0.4, 0), Color(0.35, 0.42, 0.4, 0))
	_pasang(a, false)
	_buat_air()


## Air mengalir dari ruang kubah ke kuburan. Bergerak bertahap, seperti kaset lama.
func _buat_air() -> void:
	for f: int in 16:
		var a: Adonan = Adonan.new()
		a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3((p.x - D.PARIT) * 0.9, (p.z - float(f) * 0.125) * 0.5, float(BASAH))
		for i: int in 10:
			var z0: float = 0.9 - 1.5 * float(i)
			var z1: float = z0 - 1.5
			for k: int in 4:
				var x0: float = D.PARIT + 0.25 * float(k)
				var w: Array[Color] = []
				for p: Vector2 in [Vector2(x0, z0), Vector2(x0 + 0.25, z0), Vector2(x0 + 0.25, z1), Vector2(x0, z1)]:
					# Benang merah: air bekas mencuci jasad, makin pudar makin jauh.
					var merah: float = smoothstep(-2.0, -13.0, p.y) * (1.0 if absf(p.x - D.PARIT - 0.5) < 0.1 else 0.25)
					var c: Vector3 = _pendar(Vector3(p.x, 0.1, p.y), Vector3(0.16, 0.42, 0.4).lerp(Vector3(0.6, 0.06, 0.06), merah))
					w.append(Color(minf(c.x, 1.0), minf(c.y, 1.0), minf(c.z, 1.0), 0.06))
				a.segiempat(Vector3(x0, 0.1, z0), Vector3(x0 + 0.25, 0.1, z0), Vector3(x0 + 0.25, 0.1, z1), Vector3(x0, 0.1, z1), Vector3.UP, w[0], w[1], w[2], w[3])
		_air_mesh.append(a.jadi())
	_air = MeshInstance3D.new()
	_air.mesh = _air_mesh[0]
	_air.material_override = bahan
	_air.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_air)


## Gerbang di antara saluran dan ruang kubah, dilihat dari sisi saluran.
func _gerbang() -> void:
	var a: Adonan = Adonan.new()
	a.pakai(TEMBOK, PUTIH, 0.42)
	var rx: float = (D.KANAN - D.KIRI) * 0.5
	var kolom: Array[float] = [-2.3, -2.15, -1.7, -1.0, 0.0, 1.0, 1.7, 2.15, 2.3, 2.42, 3.2]
	for t: float in IRIS:
		kolom.append(_tengah + rx * t)
	var atas: Callable = func(s: float, _m: float) -> float: return D.kubah_saluran(s)
	var bawah: Callable = func(s: float, m: float) -> float: return D.lengkung(s / D.GERBANG, D.GERBANG_DUDUK, D.GERBANG_PUNCAK) if absf(m) < D.GERBANG else 0.0
	_dinding(a, Vector3(0, 0, D.UJUNG), Vector3.RIGHT, Vector3.BACK, kolom, [0.0, 0.5, 1.2, 1.9, 2.6, 3.4, 4.2, 4.8], atas, bawah, [[2.42, 3.2, 0.0, 0.5]])
	# Lubang bawah tempat air cucian masuk ke parit.
	a.pakai(TEMBOK, PUTIH, 0.42)
	_ceruk(a, Vector3(0, 0, D.UJUNG), Vector3.RIGHT, Vector3.BACK, [2.42, 3.2, 0.0, 0.5], 0.7, Color(0.5, 0.16, 0.15, 0), Color(0.12, 0.01, 0.01, 0))
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for i: int in 5:
		_blok(a, Vector3(2.5 + 0.155 * float(i), 0.27, D.UJUNG - 0.05), Vector3(0.035, 0.5, 0.035), Basis.IDENTITY, BESI)
	# Kulit yang tersangkut di jeruji.
	a.pakai(Adonan.Sel.KULIT, Color(0.9, 0.55, 0.5, 0), 3.0)
	a.pelat(PackedVector3Array([Vector3(2.62, 0.42, -13.96), Vector3(2.84, 0.38, -13.95), Vector3(2.9, 0.12, -13.7), Vector3(2.76, 0.09, -13.5), Vector3(2.66, 0.13, -13.74)]), Vector3(0, 0.02, 0.01))
	var g: Vector3 = Vector3(0, 0, D.UJUNG - D.TEBAL * 0.5)
	_lengkung(a, g + Vector3.UP * D.GERBANG_DUDUK, Vector3.RIGHT, Vector2(D.GERBANG, D.GERBANG_PUNCAK - D.GERBANG_DUDUK), Vector2(D.GERBANG + 0.36, D.GERBANG_PUNCAK - D.GERBANG_DUDUK + 0.36), D.TEBAL + 0.2, 13)
	for s: float in [-1.0, 1.0]:
		a.pakai(PAHAT, PUTIH, 0.85)
		var y: float = 0.0 if s < 0.0 else 0.5
		var i: int = 0
		while y < D.GERBANG_DUDUK - 0.01:
			var h: float = minf(D.GERBANG_DUDUK - y, 0.44 + 0.2 * _acak(Vector3(i, s, 4)))
			if D.GERBANG_DUDUK - y - h < 0.2:
				h = D.GERBANG_DUDUK - y
			var k: float = 0.86 + 0.26 * _acak(Vector3(i, s, 9))
			_blok(a, g + Vector3(s * (D.GERBANG + (0.18 if i % 2 else 0.24)), y + h * 0.5, 0), Vector3(0.36 if i % 2 else 0.48, h - 0.015, D.TEBAL + 0.2), Basis.IDENTITY, Color(k, k, k, 0), 1.0, 0.25)
			y += h
			i += 1
	_blok(a, g + Vector3(2.75, 0.25, 0.08), Vector3(0.9, 0.0, 0.0))
	# Lantai ambang dan undakan turunnya.
	a.pakai(PAHAT, PUTIH, 0.7)
	_blok(a, g + Vector3(0, 0.0, 0.0), Vector3(D.GERBANG * 2.0, 0.02, D.TEBAL), Basis.IDENTITY, Color(0.85, 0.85, 0.85, 0))
	_blok(a, Vector3((D.KIRI + D.PARIT) * 0.5, D.JALAN * 0.5 + 0.003, D.UJUNG + 0.1), Vector3(D.PARIT - D.KIRI, D.JALAN, 0.24), Basis.IDENTITY, Color(1.15, 1.15, 1.1, 0))
	# Pagar besi yang terangkat: hanya ujung runcingnya yang menggantung dari lengkung.
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for i: int in 11:
		var x: float = -1.9 + 0.38 * float(i)
		var y: float = D.lengkung(x / D.GERBANG, D.GERBANG_DUDUK, D.GERBANG_PUNCAK)
		a.warna = _wb(g + Vector3(x, y, 0), BESI)
		a.batang(g + Vector3(x, y + 0.1, 0), g + Vector3(x, y - 0.34, 0), [[0.0, 0.032], [0.7, 0.032], [0.74, 0.05], [1.0, 0.004]], 4)
	_pasang(a, false)


# --- Ruang kubah -----------------------------------------------------------------

static func _tinggi_bahu(s: float, m: float) -> float:
	var tepi: float = (D.SETENGAH - D.TIANG) * 0.5
	var t: float = s / D.TIANG if absf(m) < D.TIANG else (absf(s) - D.TIANG - tepi) / tepi
	return D.lengkung(clampf(t, -1.0, 1.0), D.BAHU, D.PUNCAK_TEPI)


func _kolom_kubah() -> Array[float]:
	var k: Array[float] = []
	var tepi: float = (D.SETENGAH - D.TIANG) * 0.5
	for t: float in IRIS:
		k.append(t * D.TIANG)
		for s: float in [-1.0, 1.0]:
			k.append(s * (D.TIANG + tepi) + t * tepi)
	return k


func _ruang_kubah() -> void:
	var nol: Callable = func(_s: float, _m: float) -> float: return 0.0
	var baris: Array[float] = [0.0, 0.3, 0.75, 1.05, 1.4, 1.75, 2.4, D.BAHU, 3.8, 4.5, 5.4]
	# Lantai dan langit-langit dibagi empat, supaya tiap mesh kena sedikit lampu.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var a: Adonan = Adonan.new()
			a.pakai(LEMPENG, PUTIH, 0.36)
			var x: Array[float] = [0.0, D.SETENGAH * sx]
			var z: Array[float] = [D.PUSAT.y, D.PUSAT.y + D.SETENGAH * sz]
			x.sort()
			z.sort()
			_lantai(a, Vector2(x[0], z[0]), Vector2(x[1], z[1]), 0.0, Vector2i(8, 8))
			for p: Vector2 in [Vector2(sx, sz), Vector2(sx, 0), Vector2(0, sz)]:
				_silang(a, p, Vector2(sx, sz))
			_pasang(a, false)
	# Kiri dan kanan.
	for s: float in [-1.0, 1.0]:
		var a: Adonan = Adonan.new()
		a.pakai(TEMBOK, PUTIH, 0.42)
		var o: Vector3 = Vector3(D.SETENGAH * s, 0, D.PUSAT.y)
		var liang: Array = []
		if s < 0.0:
			for i: int in 4:
				for j: int in 2:
					liang.append([-0.05 + float(i) * 0.92, 0.65 + float(i) * 0.92, 0.75 if j == 0 else 1.75, 1.4 if j == 0 else 2.4])
		var kolom: Array[float] = _kolom_kubah()
		for l: Array in liang:
			kolom.append_array([float(l[0]), float(l[1])])
		_dinding(a, o, Vector3.FORWARD, Vector3(-s, 0, 0), kolom, baris, _tinggi_bahu, nol, liang)
		for i: int in liang.size():
			_isi_liang(a, o, Vector3(-s, 0, 0), liang[i], i)
		_kaki_dinding(a, o, Vector3.FORWARD, Vector3(-s, 0, 0), [])
		for q: Array in ([[-3.42, -1.2, 0.28, 1.7, 11.0], [3.98, 5.9, 0.28, 1.5, 13.0]] if s < 0.0 else [[7.5, 4.9, 0.28, 1.7, 14.0]]):
			_sisa_plester(a, o, Vector3.FORWARD, Vector3(-s, 0, 0), q[0], q[1], q[2], q[3], q[4])
		for q: Array in ([[-2.75, 3.6, 0.5, 21.0], [6.6, 3.0, 0.4, 22.0]] if s < 0.0 else [[-0.2, 3.4, 0.35, 23.0], [6.7, 3.2, 0.42, 24.0]]):
			_rembes(a, o, Vector3.FORWARD, Vector3(-s, 0, 0), q[0], q[1], 0.05, q[2], q[3])
		_pasang(a, false)
	# Depan dan belakang, masing-masing dengan bukaannya.
	for f: Array in [[D.UJUNG - D.TEBAL, Vector3.FORWARD, D.GERBANG, D.GERBANG_DUDUK, D.GERBANG_PUNCAK], [D.BELAKANG, Vector3.BACK, D.TANGGA, D.TANGGA_DUDUK, D.TANGGA_PUNCAK]]:
		var a: Adonan = Adonan.new()
		a.pakai(TEMBOK, PUTIH, 0.42)
		var lebar: float = f[2]
		var kolom: Array[float] = _kolom_kubah()
		for t: float in IRIS:
			kolom.append(t * lebar)
		var bawah: Callable = func(q: float, m: float) -> float: return D.lengkung(q / lebar, f[3], f[4]) if absf(m) < lebar else 0.0
		_dinding(a, Vector3(0, 0, f[0]), Vector3.RIGHT, f[1], kolom, baris, _tinggi_bahu, bawah)
		_kaki_dinding(a, Vector3(0, 0, f[0]), Vector3.RIGHT, f[1], [-lebar - 0.4, lebar + 0.4])
		var belakang: bool = float(f[0]) < -20.0
		var pangkal: Vector3 = Vector3(0, 0, f[0])
		for q: Array in ([[-7.5, -5.3, 0.28, 1.8, 31.0]] if belakang else [[7.5, 5.2, 0.28, 1.6, 34.0]]):
			_sisa_plester(a, pangkal, Vector3.RIGHT, f[1], q[0], q[1], q[2], q[3], q[4])
		for q: Array in ([[4.25, 3.4, 0.26, 41.0]] if belakang else [[6.7, 3.2, 0.4, 42.0], [-6.8, 3.2, 0.4, 43.0]]):
			_rembes(a, pangkal, Vector3.RIGHT, f[1], q[0], q[1], 0.05, q[2], q[3])
		if belakang:
			_relung_bata(a, pangkal, Vector3.RIGHT, f[1], 5.45, 0.72, 1.55, 2.25)
			_lilin(a, Vector3(4.92, 0, -29.2), 0.16)
			_lilin(a, Vector3(5.08, 0, -29.02), 0.08)
			_lilin(a, Vector3(5.62, 0, -29.12), 0.12)
		_pasang(a, false)


## Alas batu, alur di bahu dinding, dan tiang tempel di bawah rusuk.
func _kaki_dinding(a: Adonan, o: Vector3, ke: Vector3, n: Vector3, bukaan: Array) -> void:
	var b: Basis = Basis(Vector3.UP, atan2(n.x, n.z))
	a.pakai(PAHAT, PUTIH, 0.85)
	for i: int in 15:
		var s: float = -D.SETENGAH + 0.5 + float(i)
		if not bukaan.is_empty() and s > float(bukaan[0]) - 0.45 and s < float(bukaan[1]) + 0.45:
			continue
		var k: float = 0.8 + 0.25 * _acak(Vector3(s, o.x, o.z))
		_blok(a, o + ke * s + n * 0.05 + Vector3.UP * 0.14, Vector3(0.98, 0.28, 0.12), b, Color(k, k, k, 0))
	for s: float in [-D.TIANG, D.TIANG]:
		_pilar(a, o + ke * s, n, 0.56, 0.28, 0.0, D.BAHU)
	a.pakai(TEMBOK, PUTIH, 0.42)
	for i: int in 7:
		var s: float = lerpf(-7.0, 7.0, _acak(Vector3(i, o.x, o.z)))
		if absf(s) < 3.0 and not bukaan.is_empty():
			continue
		var g: float = _acak(Vector3(o.x, i, o.z))
		var k: float = 0.56 + 0.2 * _acak(Vector3(i, 3, o.x))
		_blok(a, o + ke * s + Vector3.UP * (0.6 + 2.2 * _acak(Vector3(o.z, i, o.x))), Vector3(0.26 + 0.42 * g, 0.15 + 0.16 * _acak(Vector3(i, 8, o.z)), 0.07 + 0.09 * g), b * Basis(Vector3.BACK, (g - 0.5) * 0.06), Color(k, k, k, 0), 0.94)


## Satu petak kubah silang. petak: -1, 0, atau 1 di tiap arah. Bila petaknya melintasi
## tengah ruangan, hanya belahan di sisi yang diminta yang digambar.
func _silang(a: Adonan, petak: Vector2, sisi: Vector2) -> void:
	var tepi: float = (D.SETENGAH - D.TIANG) * 0.5
	var pusat: Vector2 = D.PUSAT + petak * (D.TIANG + tepi)
	var h: Vector2 = Vector2(D.TIANG if petak.x == 0.0 else tepi, D.TIANG if petak.y == 0.0 else tepi)
	for sumbu: int in 2:
		# sumbu 0: tong memanjang di z, lengkungnya di x.
		var hx: float = h.x if sumbu == 0 else h.y
		var hz: float = h.y if sumbu == 0 else h.x
		var jari: float = (hx + 2.2) * 0.5
		a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3:
			var u: float = (p.x - pusat.x) if sumbu == 0 else (p.z - pusat.y)
			return Vector3((p.z if sumbu == 0 else p.x) * 0.46, asin(clampf(u / hx, -1.0, 1.0)) * jari * 0.46, float(TEMBOK))
		for arah: float in [-1.0, 1.0]:
			for i: int in IRIS.size() - 1:
				var t0: float = IRIS[i]
				var t1: float = IRIS[i + 1]
				var m: Vector2 = Vector2((t0 + t1) * 0.5 * hx, arah)
				if sumbu == 1:
					m = Vector2(m.y, m.x)
				if (petak.x == 0.0 and m.x * sisi.x < 0.0) or (petak.y == 0.0 and m.y * sisi.y < 0.0):
					continue
				for j: int in 3:
					var p: Array[Vector3] = []
					for q: Vector2 in [Vector2(t0, float(j) / 3.0), Vector2(t1, float(j) / 3.0), Vector2(t1, float(j + 1) / 3.0), Vector2(t0, float(j + 1) / 3.0)]:
						var u: float = q.x * hx
						var v: float = arah * hz * lerpf(absf(q.x), 1.0, q.y)
						p.append(Vector3(pusat.x + (u if sumbu == 0 else v), D.lengkung(q.x, D.BAHU, D.PUNCAK_TEPI), pusat.y + (v if sumbu == 0 else u)))
					var k: float = 0.94 + 0.12 * _acak(p[0])
					_bidang(a, p[0], p[1], p[2], p[3], Vector3.DOWN + (Vector3(pusat.x, 0, pusat.y) - Vector3(p[0].x, 0, p[0].z)) * 0.01, Color(k, k, k, 0))
	a.uv_khusus = Callable()


## Kubah tengah, lubang ke teater, dan rusuk-rusuknya.
func _kubah() -> void:
	var a: Adonan = Adonan.new()
	var o: Vector3 = Vector3(D.PUSAT.x, 0, D.PUSAT.y)
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3:
		var d: Vector3 = p - o
		return Vector3(atan2(d.z, d.x) / TAU * 10.0, Vector2(d.x, d.z).length() * 0.48, float(TEMBOK))
	for i: int in 48:
		var s0: float = TAU * float(i) / 48.0
		var s1: float = TAU * float(i + 1) / 48.0
		var r0: float = D.TIANG / maxf(absf(cos(s0)), absf(sin(s0)))
		var r1: float = D.TIANG / maxf(absf(cos(s1)), absf(sin(s1)))
		for j: int in 5:
			var p: Array[Vector3] = []
			for q: Vector3 in [Vector3(s0, r0, float(j) / 5.0), Vector3(s1, r1, float(j) / 5.0), Vector3(s1, r1, float(j + 1) / 5.0), Vector3(s0, r0, float(j + 1) / 5.0)]:
				var r: float = lerpf(D.LUBANG, q.y, q.z)
				p.append(o + Vector3(cos(q.x) * r, D.BOLA_Y + sqrt(D.BOLA * D.BOLA - r * r), sin(q.x) * r))
			# Sudut petak di jahitan kiri dan kanan tidak boleh melompat balik satu putaran.
			var lama: Callable = a.uv_khusus
			if i == 23:
				a.uv_khusus = func(v: Vector3, m: Vector3) -> Vector3:
					var u: Vector3 = lama.call(v, m)
					return Vector3(u.x + 10.0 if u.x < 0.0 else u.x, u.y, u.z)
			_bidang(a, p[0], p[1], p[2], p[3], Vector3.DOWN)
			a.uv_khusus = lama
	a.uv_khusus = Callable()
	# Rusuk: empat di antara tiang, delapan dari tiang ke dinding.
	var ry: float = D.PUNCAK_TEPI - D.BAHU
	var tepi: float = (D.SETENGAH - D.TIANG) * 0.5
	for s: float in [-1.0, 1.0]:
		_lengkung(a, o + Vector3(0, D.BAHU, s * D.TIANG), Vector3.RIGHT, Vector2(D.TIANG - 0.24, ry - 0.2), Vector2(D.TIANG + 0.25, ry + 0.3), 0.54, 15)
		_lengkung(a, o + Vector3(s * D.TIANG, D.BAHU, 0), Vector3.BACK, Vector2(D.TIANG - 0.24, ry - 0.2), Vector2(D.TIANG + 0.25, ry + 0.3), 0.54, 15)
		for t: float in [-1.0, 1.0]:
			_lengkung(a, o + Vector3(s * (D.TIANG + tepi), D.BAHU, t * D.TIANG), Vector3.RIGHT, Vector2(tepi - 0.22, ry - 0.2), Vector2(tepi + 0.05, ry + 0.05), 0.5, 9)
			_lengkung(a, o + Vector3(s * D.TIANG, D.BAHU, t * (D.TIANG + tepi)), Vector3.BACK, Vector2(tepi - 0.22, ry - 0.2), Vector2(tepi + 0.05, ry + 0.05), 0.5, 9)
	_pasang(a, false)
	_lubang_atas()


## Cerobong kayu dari kubah ke lantai teater. Cahayanya merah karena turun lewat meja bedah.
func _lubang_atas() -> void:
	var a: Adonan = Adonan.new()
	var o: Vector3 = Vector3(D.PUSAT.x, 0, D.PUSAT.y)
	var y0: float = D.BOLA_Y + sqrt(D.BOLA * D.BOLA - D.LUBANG * D.LUBANG)
	var y1: float = y0 + 1.9
	# Bibir batu yang remuk di satu sisi.
	a.pakai(PAHAT, PUTIH, 0.9)
	for i: int in 14:
		if i == 4 or i == 9:
			continue
		var s: float = TAU * (float(i) + 0.5) / 14.0
		var k: float = 0.8 + 0.3 * _acak(Vector3(i, 7, 7))
		_blok(a, o + Vector3(cos(s) * (D.LUBANG + 0.1), y0 - 0.03 - 0.04 * _acak(Vector3(i, 1, 1)), sin(s) * (D.LUBANG + 0.1)), Vector3(0.3, 0.24, 0.5), Basis(Vector3.UP, -s), Color(k, k * 0.8, k * 0.78, 0))
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3: return Vector3(atan2(p.z - o.z, p.x) / TAU * 6.0, p.y * 0.8, float(PAPAN))
	for i: int in 12:
		var s0: Vector3 = Vector3(cos(TAU * float(i) / 12.0), 0, sin(TAU * float(i) / 12.0)) * D.LUBANG
		var s1: Vector3 = Vector3(cos(TAU * float(i + 1) / 12.0), 0, sin(TAU * float(i + 1) / 12.0)) * D.LUBANG
		var bawah: Color = Color(0.55, 0.06, 0.04, 0.35)
		var atas: Color = Color(1.0, 0.2, 0.1, 0.9)
		a.segiempat(o + s0 + Vector3.UP * y0, o + s1 + Vector3.UP * y0, o + s1 + Vector3.UP * y1, o + s0 + Vector3.UP * y1, -(s0 + s1), bawah, bawah, atas, atas)
	a.uv_khusus = Callable()
	# Papan lantai teater dilihat dari bawah, dengan celah yang menyala.
	a.pakai(Adonan.Sel.POLOS, Color(1.0, 0.36, 0.2, 1.0), 1.0)
	a.segiempat(o + Vector3(-1.2, y1, -1.2), o + Vector3(1.2, y1, -1.2), o + Vector3(1.2, y1, 1.2), o + Vector3(-1.2, y1, 1.2), Vector3.DOWN)
	a.pakai(PAPAN, Color(0.12, 0.06, 0.05, 0), 1.0)
	for x: float in [-0.95, -0.6, 0.62, 0.98]:
		a.balok(o + Vector3(x, y1 - 0.08, 0), Vector3(0.3, 0.08, 2.3))
	a.balok(o + Vector3(-0.1, y1 - 0.2, -0.8), Vector3(2.2, 0.16, 0.16))
	# Papan patah yang masih menggantung.
	a.balok(o + Vector3(0.45, y1 - 0.45, 0.7), Vector3(0.2, 0.05, 0.9), Basis(Vector3.RIGHT, 0.9))
	# Balok kerek melintang di mulut lubang, tempat rol tali utama.
	a.pakai(PAPAN, KAYU_TUA, 1.0)
	_blok(a, o + Vector3(0, y0 + 0.35, 0), Vector3(2.3, 0.18, 0.18), Basis.IDENTITY, Color(0.5, 0.3, 0.28, 0))
	_pasang(a, false)


func _tiang() -> void:
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var a: Adonan = Adonan.new()
		var p: Vector3 = Vector3(D.PUSAT.x + s.x * D.TIANG, 0, D.PUSAT.y + s.y * D.TIANG)
		a.pakai(PAHAT, PUTIH, 0.85)
		_blok(a, p + Vector3.UP * 0.1, Vector3(1.06, 0.2, 1.06))
		_putaran(a, p, [[0.2, 0.53], [0.3, 0.55], [0.4, 0.5], [0.46, 0.45], [1.16, 0.44], [1.18, 0.42], [1.2, 0.44], [2.02, 0.425], [2.04, 0.405], [2.06, 0.425], [2.68, 0.41], [2.7, 0.47], [2.78, 0.47], [2.82, 0.42], [3.02, 0.62]], 8, PUTIH, 0.0, false)
		_blok(a, p + Vector3.UP * 3.13, Vector3(1.36, 0.24, 1.36))
		# Sudut yang gompal oleh peti yang terbentur saat dikerek.
		a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
		if s == Vector2(-1, 1):
			# Papan harga jasad menghadap saluran, supaya pemasok langsung membacanya.
			a.pakai(PAPAN, KAYU, 1.0)
			_blok(a, p + Vector3(0.0, 1.72, 0.47), Vector3(0.66, 0.78, 0.05), Basis.IDENTITY, KAYU_TUA)
			_tempel_gambar(a, p + Vector3(0.0, 1.72, 0.505), Vector3(0.27, 0.01, 0), Vector3(-0.01, 0.33, 0), Rect2(0.5, 0.5, 0.5, 0.5))
			a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
			_putaran(a, p, [[2.2, 0.44], [2.28, 0.44]], 8, BESI, 0.0, false)
		else:
			_putaran(a, p, [[0.85, 0.455], [0.93, 0.455]], 8, BESI, 0.0, false)
		if s.y < 0.0 or s.x > 0.0:
			# Rantai pengikat gerobak, melilit miring.
			var lalu: Vector3 = p + Vector3(0.47, 1.0, 0)
			for i: int in 8:
				var t: float = TAU * float(i + 1) / 8.0
				var kini: Vector3 = p + Vector3(cos(t) * 0.47, 1.0 + sin(t) * 0.22, sin(t) * 0.47)
				if s.x < 0.0:
					_rantai_lurus(a, lalu, kini, 0.045)
				lalu = kini
		_pasang(a).layers = 1


# --- Tangga dan pintu keluar -----------------------------------------------------

func _tangga() -> void:
	var a: Adonan = Adonan.new()
	var rx: float = D.TANGGA
	var ry: float = D.TANGGA_PUNCAK - D.TANGGA_DUDUK
	_lengkung(a, Vector3(0, D.TANGGA_DUDUK, D.BELAKANG - 0.1), Vector3.RIGHT, Vector2(rx, ry), Vector2(rx + 0.34, ry + 0.34), 0.44, 13)
	for s: float in [-1.0, 1.0]:
		_pilar(a, Vector3(s * (rx + 0.18), 0, D.BELAKANG - 0.3), Vector3.BACK, 0.36, 0.42, 0.0, D.TANGGA_DUDUK)
	a.pakai(LEMPENG, PUTIH, 0.4)
	_lantai(a, Vector2(-rx, D.ANAK_MULAI), Vector2(rx, D.BELAKANG), 0.0, Vector2i(5, 1))
	for i: int in D.ANAK:
		var z: float = D.ANAK_MULAI - D.ANAK_DALAM * float(i)
		var y: float = D.ANAK_NAIK * float(i + 1)
		var z1: float = z - D.ANAK_DALAM if i < D.ANAK - 1 else D.DAUN
		# Tiap anak tangga dari tiga balok, tengahnya aus oleh kaki pengusung.
		for k: int in 3:
			var g: float = 0.82 + 0.24 * _acak(Vector3(i, k, 3))
			var x: float = rx * (float(k) - 1.0) * 0.6667
			a.pakai(PAHAT, PUTIH, 0.8)
			_blok(a, Vector3(x, y * 0.5, (z + z1) * 0.5), Vector3(rx * 0.6667 - 0.015, y, z - z1), Basis.IDENTITY, Color(g, g, g, 0))
			a.pakai(PAHAT, PUTIH, 0.8)
			_blok(a, Vector3(x, y - 0.02, z + 0.012), Vector3(rx * 0.6667 - 0.02, 0.05, 0.05), Basis.IDENTITY, Color(1.45, 1.35, 1.15, 0))
	a.pakai(TEMBOK, PUTIH, 0.42)
	var nol: Callable = func(_s: float, _m: float) -> float: return 0.0
	var datar: Callable = func(_s: float, _m: float) -> float: return D.TANGGA_DUDUK
	for s: float in [-1.0, 1.0]:
		_dinding(a, Vector3(s * rx, 0, 0), Vector3.FORWARD, Vector3(-s, 0, 0), [29.9, 30.6, 31.3, 32.0, 32.8, 33.6], [0.0, 0.6, 1.2, 1.7, 2.3, 2.9, 3.4], datar, nol)
	a.uv_khusus = func(p: Vector3, _m: Vector3) -> Vector3: return Vector3(p.z * 0.46, atan2((p.y - D.TANGGA_DUDUK) / ry, p.x / rx) * 2.0 * 0.46, float(TEMBOK))
	for i: int in 10:
		var t0: float = PI * float(i) / 10.0
		var t1: float = PI * float(i + 1) / 10.0
		var p: Vector3 = Vector3(cos(t0) * rx, D.TANGGA_DUDUK + sin(t0) * ry, 0)
		var q: Vector3 = Vector3(cos(t1) * rx, D.TANGGA_DUDUK + sin(t1) * ry, 0)
		for z: float in [-29.9, -31.1, -32.3]:
			_bidang(a, p + Vector3(0, 0, z), q + Vector3(0, 0, z), q + Vector3(0, 0, z - 1.3), p + Vector3(0, 0, z - 1.3), Vector3(0, 3.0, 0) - (p + q) * 0.5)
	a.uv_khusus = Callable()
	# Dinding tempat pintunya duduk.
	var kolom: Array[float] = [-D.DAUN_LEBAR, D.DAUN_LEBAR]
	for t: float in IRIS:
		kolom.append(t * rx)
	var atas: Callable = func(q: float, _m: float) -> float: return D.lengkung(q / rx, D.TANGGA_DUDUK, D.TANGGA_PUNCAK)
	var y2: float = D.KELUAR.y + D.DAUN_TINGGI
	_dinding(a, Vector3(0, 0, D.DAUN), Vector3.RIGHT, Vector3.BACK, kolom, [1.2, 1.9, 2.6, 3.4, y2, 4.6, 5.0], atas, nol, [[-D.DAUN_LEBAR, D.DAUN_LEBAR, 0.0, y2]])
	# Kusen batu.
	a.pakai(PAHAT, PUTIH, 0.8)
	for s: float in [-1.0, 1.0]:
		for i: int in 4:
			var h: float = D.DAUN_TINGGI / 4.0
			var g: float = 0.9 + 0.25 * _acak(Vector3(s, i, 6))
			_blok(a, Vector3(s * (D.DAUN_LEBAR + 0.13), D.KELUAR.y + h * (float(i) + 0.5), D.DAUN + 0.06), Vector3(0.26 if i % 2 else 0.34, h - 0.015, 0.2), Basis.IDENTITY, Color(g, g, g, 0))
	_blok(a, Vector3(0, y2 + 0.14, D.DAUN + 0.07), Vector3(D.DAUN_LEBAR * 2.0 + 0.7, 0.28, 0.24), Basis.IDENTITY, Color(1.05, 1.05, 1.0, 0))
	# Di balik pintu: tangga ke teater, diterangi merah dari atas.
	a.pakai(PAHAT, PUTIH, 0.8)
	var dekat: Color = Color(0.25, 0.03, 0.02, 0.2)
	var jauh: Color = Color(1.0, 0.18, 0.08, 0.8)
	var l: float = D.DAUN_LEBAR
	for i: int in 5:
		var z: float = D.DAUN - 0.5 - 0.3 * float(i)
		var y: float = D.KELUAR.y + 0.3 * float(i)
		a.segiempat(Vector3(-l, y, z), Vector3(l, y, z), Vector3(l, y + 0.3, z), Vector3(-l, y + 0.3, z), Vector3.BACK, dekat, dekat, dekat.lerp(jauh, float(i) / 5.0), dekat.lerp(jauh, float(i) / 5.0))
		a.segiempat(Vector3(-l, y, z + 0.5), Vector3(l, y, z + 0.5), Vector3(l, y, z), Vector3(-l, y, z), Vector3.UP, dekat, dekat, dekat, dekat)
	a.segiempat(Vector3(-l, D.KELUAR.y + 1.5, D.DAUN - 2.0), Vector3(l, D.KELUAR.y + 1.5, D.DAUN - 2.0), Vector3(l, y2, D.DAUN - 2.0), Vector3(-l, y2, D.DAUN - 2.0), Vector3.BACK, jauh, jauh, jauh, jauh)
	for s: float in [-1.0, 1.0]:
		a.segiempat(Vector3(s * l, D.KELUAR.y, D.DAUN), Vector3(s * l, D.KELUAR.y, D.DAUN - 2.0), Vector3(s * l, y2, D.DAUN - 2.0), Vector3(s * l, y2, D.DAUN), Vector3(-s, 0, 0), dekat, jauh, jauh, dekat)
	_pasang(a, false)


func _pintu() -> void:
	var y0: float = D.KELUAR.y
	var h: float = D.DAUN_TINGGI
	for s: float in [-1.0, 1.0]:
		var engsel: Node3D = Node3D.new()
		engsel.position = Vector3(s * D.DAUN_LEBAR, y0, D.DAUN - 0.02)
		add_child(engsel)
		_daun.append(engsel)
		var a: Adonan = Adonan.new()
		var l: float = D.DAUN_LEBAR
		var kayu: Color = Color(0.8, 0.66, 0.58, 0)
		a.pakai(PAPAN, kayu, 1.15)
		for i: int in 4:
			var k: float = 0.78 + 0.3 * _acak(Vector3(i, s, 2))
			a.warna = Color(kayu.r * k, kayu.g * k, kayu.b * k, 0)
			a.balok(Vector3(-s * l * (float(i) + 0.5) / 4.0, h * 0.5, 0.012 * float(i % 2)), Vector3(l / 4.0 - 0.014, h - 0.03, 0.09))
		a.pakai(Adonan.Sel.POLOS, Color(0.24, 0.25, 0.28, 0), 1.0)
		for y: float in [0.34, 2.55]:
			a.balok(Vector3(-s * l * 0.46, y, 0.065), Vector3(l * 0.9, 0.11, 0.035))
			for i: int in 4:
				a.balok(Vector3(-s * l * (0.14 + 0.24 * float(i)), y, 0.09), Vector3(0.05, 0.05, 0.03))
		# Gagang cincin.
		a.warna = Color(0.7, 0.48, 0.2, 0)
		a.balok(Vector3(-s * (l - 0.17), 1.12, 0.09), Vector3(0.09, 0.2, 0.05))
		for i: int in 6:
			var t0: float = TAU * float(i) / 6.0
			var t1: float = TAU * float(i + 1) / 6.0
			var c: Vector3 = Vector3(-s * (l - 0.17), 1.0, 0.13)
			a.batang(c + Vector3(cos(t0), sin(t0), 0) * 0.095, c + Vector3(cos(t1), sin(t1), 0) * 0.095, [[0.0, 0.018], [1.0, 0.018]], 4)
		# Setengah lambang teater di tiap daun, jadi terbelah saat pintunya dibuka.
		var tepi: float = -s * l
		a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3:
			return Vector3(clampf(0.25 + (p.x - tepi) / 1.04 * 0.5, 0.005, 0.495), clampf(0.75 - (p.y - 1.82) / 1.04 * 0.5, 0.505, 0.995), float(GAMBAR))
		var w: Color = Color(1.0, 0.92, 0.8, 0.12)
		for i: int in 8:
			var t0: float = PI * float(i) / 8.0 - PI * 0.5
			var t1: float = PI * float(i + 1) / 8.0 - PI * 0.5
			a.segitiga(Vector3(tepi, 1.82, 0.1), Vector3(tepi + s * cos(t0) * 0.5, 1.82 + sin(t0) * 0.5, 0.075), Vector3(tepi + s * cos(t1) * 0.5, 1.82 + sin(t1) * 0.5, 0.075), Vector3.BACK, w, w, w)
		a.uv_khusus = Callable()
		_pasang(a, true, engsel)
	# Rantai dan gembok. Hilang begitu pintu mulai terbuka.
	var r: Adonan = Adonan.new()
	_rantai = Node3D.new()
	add_child(_rantai)
	var g: Vector3 = Vector3(0, y0 + 0.95, D.DAUN + 0.13)
	_rantai_lurus(r, g + Vector3(-0.2, 0.0, 0), g + Vector3(-0.02, -0.17, 0.02), 0.055, Color(0.5, 0.5, 0.52, 0))
	_rantai_lurus(r, g + Vector3(0.2, 0.0, 0), g + Vector3(0.02, -0.17, 0.02), 0.055, Color(0.5, 0.5, 0.52, 0))
	_rantai_lurus(r, g + Vector3(-0.2, 0.02, 0), g + Vector3(0.2, 0.02, 0), 0.055, Color(0.42, 0.42, 0.45, 0))
	r.pakai(Adonan.Sel.POLOS, KUNINGAN, 2.0)
	r.balok(g + Vector3(0, -0.33, 0.03), Vector3(0.22, 0.24, 0.08))
	r.warna = GELAP
	r.balok(g + Vector3(0, -0.34, 0.075), Vector3(0.035, 0.09, 0.01))
	r.pakai(Adonan.Sel.POLOS, Color(0.5, 0.5, 0.52, 0), 1.0)
	r.balok(g + Vector3(0, -0.18, 0.03), Vector3(0.15, 0.05, 0.03))
	_pasang(r, false, _rantai)


# --- Benda -----------------------------------------------------------------------

## Peti jenazah, memanjang di z dengan kepala di -z. Titik nol di alasnya.
func _buat_peti() -> void:
	var bentuk: Callable = func(k: float, y: float) -> PackedVector3Array:
		return PackedVector3Array([Vector3(-0.23 * k, y, -1.0 * lerpf(1.0, k, 0.4)), Vector3(0.23 * k, y, -1.0 * lerpf(1.0, k, 0.4)), Vector3(0.34 * k, y, -0.42), Vector3(0.2 * k, y, 1.0 * lerpf(1.0, k, 0.4)), Vector3(-0.2 * k, y, 1.0 * lerpf(1.0, k, 0.4)), Vector3(-0.34 * k, y, -0.42)])
	var serat: Callable = func(p: Vector3, n: Vector3) -> Vector3:
		if absf(n.z) > 0.8:
			return Vector3(p.x * 1.2, p.y * 1.2, float(PAPAN))
		return Vector3((p.x if absf(n.y) > absf(n.x) else p.y + p.x * 0.4) * 1.2 + 0.03, p.z * 0.9, float(PAPAN))
	var a: Adonan = Adonan.new()
	a.uv_khusus = serat
	a.warna = PUTIH
	var badan: Array[PackedVector3Array] = [bentuk.call(0.88, 0.0), bentuk.call(1.0, 0.38)]
	a.sambung(badan, [0.6, 1.0], false)
	var dalam: PackedVector3Array = bentuk.call(0.86, 0.38)
	var dasar: PackedVector3Array = bentuk.call(0.76, 0.06)
	for i: int in 6:
		var j: int = (i + 1) % 6
		a.segiempat(badan[1][i], badan[1][j], dalam[j], dalam[i], Vector3.UP, Color(1.2, 1.15, 1.05, 0), Color(1.2, 1.15, 1.05, 0), PUTIH, PUTIH)
		a.segiempat(dalam[i], dalam[j], dasar[j], dasar[i], Vector3(0, 0.3, -0.1) - (dalam[i] + dalam[j]) * 0.5, Color(0.6, 0.6, 0.6, 0), Color(0.6, 0.6, 0.6, 0), Color(0.2, 0.2, 0.2, 0), Color(0.2, 0.2, 0.2, 0))
	a.warna = Color(0.24, 0.23, 0.22, 0)
	a._tutup(dasar, Vector3.UP, a.warna)
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.4, 0.45]:
			var x: float = s * (0.335 if z < 0.0 else 0.255)
			a.balok(Vector3(x, 0.24, z), Vector3(0.03, 0.05, 0.24))
			a.balok(Vector3(x + s * 0.02, 0.2, z), Vector3(0.025, 0.03, 0.17))
	_peti["badan"] = a.jadi()
	a = Adonan.new()
	a.uv_khusus = serat
	a.warna = PUTIH
	a.sambung([bentuk.call(1.07, 0.0), bentuk.call(1.07, 0.05), bentuk.call(0.78, 0.13)], [0.7, 1.15, 1.0], true)
	a.uv_khusus = Callable()
	a.pakai(PAPAN, Color(0.55, 0.5, 0.48, 0), 1.2)
	a.balok(Vector3(0, 0.14, -0.05), Vector3(0.1, 0.03, 1.5))
	a.balok(Vector3(0, 0.143, -0.42), Vector3(0.4, 0.03, 0.1))
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for z: float in [-0.75, 0.1, 0.75]:
		for s: float in [-1.0, 1.0]:
			a.balok(Vector3(s * (0.3 - absf(z + 0.35) * 0.1), 0.07, z), Vector3(0.04, 0.04, 0.04))
	_peti["tutup"] = a.jadi()
	# Peti kotak bertutup atap miring, lebih murah.
	a = Adonan.new()
	a.uv_khusus = serat
	a.warna = Color(0.8, 0.86, 0.86, 0)
	var kotak: Callable = func(kx: float, y: float) -> PackedVector3Array: return PackedVector3Array([Vector3(-kx, y, -0.93), Vector3(kx, y, -0.93), Vector3(kx, y, 0.93), Vector3(-kx, y, 0.93)])
	a.sambung([kotak.call(0.29, 0.0), kotak.call(0.29, 0.36)], [0.6, 1.0], false)
	a.sambung([kotak.call(0.32, 0.36), kotak.call(0.32, 0.4), kotak.call(0.07, 0.52)], [0.7, 1.15, 1.05], true)
	a.uv_khusus = Callable()
	a.pakai(PAPAN, Color(0.5, 0.45, 0.42, 0), 1.2)
	for z: float in [-0.6, 0.6]:
		a.balok(Vector3(0, 0.18, z), Vector3(0.62, 0.36, 0.09))
	_peti["kotak"] = a.jadi()
	# Jasad berkafan, telentang dengan kepala di -z.
	a = Adonan.new()
	a.pakai(Adonan.Sel.KAIN, KAFAN, 1.3)
	var iris: Array[PackedVector3Array] = []
	var badan_gantung: Array = [[-0.58, 0.075, 0.07, 0.11], [-0.53, 0.17, 0.085, 0.108], [-0.46, 0.225, 0.1, 0.11], [-0.34, 0.2, 0.125, 0.125], [-0.18, 0.155, 0.095, 0.11], [-0.1, 0.145, 0.085, 0.105], [0.0, 0.18, 0.115, 0.11], [0.12, 0.172, 0.105, 0.112], [0.3, 0.128, 0.085, 0.118], [0.4, 0.12, 0.098, 0.135], [0.5, 0.098, 0.075, 0.108], [0.62, 0.105, 0.082, 0.095], [0.74, 0.072, 0.062, 0.1], [0.82, 0.075, 0.1, 0.13], [0.88, 0.05, 0.06, 0.15]]
	var gelap: Array[float] = []
	for k: Array in badan_gantung:
		iris.append(Adonan.cincin(Vector3(0, k[3], k[0]), Vector3.BACK, k[1], k[2], 8, Vector3.UP))
		gelap.append(0.62 + 2.2 * (float(k[2]) - 0.06) + 1.2 * (float(k[3]) - 0.1))
	a.sambung(iris, gelap)
	# Lilitan kain yang saling menindih, miringnya bergantian dan tidak sama lebar.
	for i: int in 11:
		var z0: float = -0.42 + 0.112 * float(i) + 0.03 * _acak(Vector3(i, 3, 71))
		var lebar: float = 0.045 + 0.035 * _acak(Vector3(i, 4, 71))
		var condong: float = (0.28 + 0.22 * _acak(Vector3(i, 5, 71))) * (1.0 if i % 2 else -1.0)
		var pasang: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		for j: int in 2:
			for m: int in 8:
				var g: float = TAU * float(m) / 8.0
				var z: float = clampf(z0 + lebar * float(j) + condong * sin(g) * 0.16, -0.56, 0.86)
				var di: int = 0
				while di < badan_gantung.size() - 2 and float(badan_gantung[di + 1][0]) < z:
					di += 1
				var u: float = clampf(inverse_lerp(badan_gantung[di][0], badan_gantung[di + 1][0], z), 0.0, 1.0)
				var tambah: float = 0.007 + 0.006 * float(j)
				pasang[j].append(Vector3(sin(g) * (lerpf(badan_gantung[di][1], badan_gantung[di + 1][1], u) * 1.04 + tambah), lerpf(badan_gantung[di][3], badan_gantung[di + 1][3], u) + cos(g) * (lerpf(badan_gantung[di][2], badan_gantung[di + 1][2], u) * 1.04 + tambah), z))
		var tona: float = 0.72 + 0.36 * _acak(Vector3(i, 6, 71))
		a.pakai(Adonan.Sel.KAIN, _kali(KAFAN, tona), 2.4)
		a.sambung(pasang, [0.55, 1.1], false)
	a.pakai(Adonan.Sel.POLOS, TALI, 1.0)
	for z: Array in [[-0.15, 0.165, 0.108], [0.5, 0.115, 0.092]]:
		a.sambung([Adonan.cincin(Vector3(0, 0.11, float(z[0])), Vector3.BACK, z[1], z[2], 8, Vector3.UP), Adonan.cincin(Vector3(0, 0.11, float(z[0]) + 0.04), Vector3.BACK, z[1], z[2], 8, Vector3.UP)], [], false)
	# Yang digantung kafannya sudah dibuka dari kepala, jadi mukanya terlihat.
	_peti["gantung"] = a.jadi()
	a = Adonan.new()
	a.pakai(Adonan.Sel.KAIN, KAFAN, 1.3)
	iris = []
	for k: Array in [[-0.86, 0.05, 0.05, 0.1], [-0.8, 0.1, 0.1, 0.12], [-0.68, 0.115, 0.115, 0.13], [-0.58, 0.075, 0.08, 0.1], [-0.5, 0.2, 0.1, 0.11], [-0.2, 0.21, 0.12, 0.13], [0.05, 0.18, 0.1, 0.11], [0.4, 0.13, 0.085, 0.1], [0.7, 0.09, 0.07, 0.08], [0.82, 0.1, 0.12, 0.12], [0.88, 0.05, 0.06, 0.13]]:
		iris.append(Adonan.cincin(Vector3(0, k[3], k[0]), Vector3.BACK, k[1], k[2], 7, Vector3.UP))
	a.sambung(iris, [0.8, 1.0, 1.05, 0.7, 1.0, 1.05, 0.95, 1.0, 0.8, 1.0, 0.9])
	a.pakai(Adonan.Sel.POLOS, TALI, 1.0)
	for z: Array in [[-0.55, 0.1, 0.1], [-0.08, 0.215, 0.13], [0.62, 0.115, 0.09]]:
		a.sambung([Adonan.cincin(Vector3(0, 0.11, float(z[0])), Vector3.BACK, z[1], z[2], 7, Vector3.UP), Adonan.cincin(Vector3(0, 0.11, float(z[0]) + 0.05), Vector3.BACK, z[1], z[2], 7, Vector3.UP)], [], false)
	_peti["jasad"] = a.jadi()


func _peti_utuh(a: Adonan, t: Transform3D, tinta: Color = PUTIH, geser: Transform3D = Transform3D.IDENTITY) -> void:
	_tempel(a, _peti["badan"], t, tinta)
	_tempel(a, _peti["tutup"], t * Transform3D(Basis.IDENTITY, Vector3(0, 0.38, 0)) * geser, tinta)


func _sekop(a: Adonan, bawah: Vector3, atas: Vector3) -> void:
	a.pakai(PAPAN, KAYU, 1.5)
	_batang(a, bawah.lerp(atas, 0.24), atas, 0.024, 5, KAYU)
	var y: Vector3 = (atas - bawah).normalized()
	var x: Vector3 = y.cross(Vector3.BACK if absf(y.z) < 0.7 else Vector3.RIGHT).normalized()
	_batang(a, atas - x * 0.09, atas + x * 0.09, 0.022, 4, KAYU)
	a.pakai(Adonan.Sel.POLOS, Color(0.34, 0.33, 0.33, 0), 2.0)
	a.warna = _wb(bawah + y * 0.2, Color(0.4, 0.38, 0.36, 0))
	var z: Vector3 = x.cross(y)
	a.pelat(PackedVector3Array([bawah, bawah + y * 0.1 + x * 0.09, bawah + y * 0.32 + x * 0.11, bawah + y * 0.33 - x * 0.11, bawah + y * 0.1 - x * 0.09]), z * 0.022)
	_batang(a, bawah + y * 0.28, bawah + y * 0.5, 0.032, 5, Color(0.34, 0.33, 0.33, 0))


func _gulungan(a: Adonan, di: Vector3, r: float, lapis: int = 3, tegak: bool = false) -> void:
	a.pakai(Adonan.Sel.POLOS, TALI, 3.0)
	for j: int in lapis:
		for i: int in 9:
			var t0: float = TAU * float(i) / 9.0
			var t1: float = TAU * float(i + 1) / 9.0
			var g: float = r * (1.0 - 0.06 * float(j % 2))
			var p: Vector3 = Vector3(cos(t0) * g, 0.045 + 0.07 * float(j), sin(t0) * g)
			var q: Vector3 = Vector3(cos(t1) * g, 0.045 + 0.07 * float(j), sin(t1) * g)
			if tegak:
				p = Vector3(p.y, p.x, p.z)
				q = Vector3(q.y, q.x, q.z)
			_batang(a, di + p, di + q, 0.042, 4, TALI.darkened(0.12 * float(j % 2)))


func _roda(a: Adonan, di: Vector3, r: float) -> void:
	for i: int in 10:
		var t0: float = TAU * float(i) / 10.0
		var t1: float = TAU * float(i + 1) / 10.0
		var p: Vector3 = Vector3(0, sin(t0), cos(t0))
		var q: Vector3 = Vector3(0, sin(t1), cos(t1))
		for j: Array in [[r, r - 0.07, PAPAN, KAYU_TUA], [r + 0.02, r, Adonan.Sel.POLOS, BESI]]:
			a.pakai(j[2], j[3], 1.5)
			var w: Color = _wb(di + p * r, j[3])
			var x: Vector3 = Vector3(0.035, 0, 0)
			a.segiempat(di + p * float(j[0]) - x, di + q * float(j[0]) - x, di + q * float(j[0]) + x, di + p * float(j[0]) + x, p + q, w, w, w, w)
			for s: float in [-1.0, 1.0]:
				a.segiempat(di + p * float(j[0]) + x * s, di + q * float(j[0]) + x * s, di + q * float(j[1]) + x * s, di + p * float(j[1]) + x * s, x * s, w, w, w, w)
		a.pakai(PAPAN, KAYU_TUA, 1.5)
		var w2: Color = _wb(di, KAYU_TUA)
		a.segiempat(di + p * (r - 0.07) - Vector3(0.035, 0, 0), di + q * (r - 0.07) - Vector3(0.035, 0, 0), di + q * (r - 0.07) + Vector3(0.035, 0, 0), di + p * (r - 0.07) + Vector3(0.035, 0, 0), -(p + q), w2, w2, w2, w2)
		if i % 5 != 4:
			_batang(a, di + p * 0.05, di + p * (r - 0.05), 0.022, 4, KAYU)
	a.pakai(PAPAN, KAYU_TUA, 1.5)
	a.warna = _wb(di, KAYU_TUA)
	a.batang(di - Vector3(0.09, 0, 0), di + Vector3(0.09, 0, 0), [[0.0, 0.06], [0.5, 0.085], [1.0, 0.06]], 6)


func _isi_saluran() -> void:
	var a: Adonan = Adonan.new()
	var lantai: float = D.JALAN
	# Gerobak: peti baru saja dibawa masuk dan belum sempat diturunkan.
	var g: Transform3D = _di(Vector3((D.GEROBAK[0] as Vector2).x, lantai, (D.GEROBAK[0] as Vector2).y), -float(D.GEROBAK[3]))
	var b: Basis = g.basis
	a.pakai(PAPAN, KAYU, 1.2)
	for i: int in 4:
		var k: float = 0.8 + 0.3 * _acak(Vector3(i, 4, 4))
		_blok(a, g * Vector3(-0.27 + 0.18 * float(i), 0.5, -0.1 + 0.05 * float(i % 2)), Vector3(0.17, 0.05, 1.75), b, Color(KAYU.r * k, KAYU.g * k, KAYU.b * k, 0))
	for z: float in [-0.75, 0.0, 0.7]:
		_blok(a, g * Vector3(0, 0.44, z), Vector3(0.78, 0.08, 0.09), b, KAYU_TUA)
	for s: float in [-1.0, 1.0]:
		_batang(a, g * Vector3(s * 0.3, 0.45, 0.6), g * Vector3(s * 0.34, 0.62, 1.2), 0.035, 5, KAYU)
		_batang(a, g * Vector3(s * 0.3, 0.42, 0.72), g * Vector3(s * 0.32, 0.0, 0.8), 0.03, 4, KAYU_TUA)
		_roda(a, g * Vector3(s * 0.46, 0.42, -0.1), 0.42)
	_batang(a, g * Vector3(-0.46, 0.42, -0.1), g * Vector3(0.46, 0.42, -0.1), 0.035, 5, BESI)
	_peti_utuh(a, g * _di(Vector3(0.0, 0.525, -0.12), 0.03), Color(1, 0.95, 0.9, 0))
	for z: float in [-0.5, 0.4]:
		var q: Array[Vector3] = [Vector3(-0.38, 0.5, z), Vector3(-0.36, 0.95, z), Vector3(-0.2, 1.05, z), Vector3(0.2, 1.05, z), Vector3(0.36, 0.95, z), Vector3(0.38, 0.5, z)]
		a.pakai(Adonan.Sel.POLOS, TALI, 1.0)
		for i: int in 5:
			_batang(a, g * q[i], g * q[i + 1], 0.017, 3, TALI)
	_sekop(a, g * Vector3(0.62, 0.02, 0.75), g * Vector3(0.36, 1.35, 0.3))
	_lampu_minyak(a, g * Vector3(-0.27, 0.53, 0.72), true)
	# Tanah galian di bawah lubang kubah, dengan sekop yang masih tertancap.
	var t: Vector3 = Vector3(-2.05, lantai, -7.0)
	a.pakai(Adonan.Sel.POLOS, TANAH, 2.0)
	var gunduk: Array[PackedVector3Array] = []
	for k: Array in [[0.0, 0.85, 0.7], [0.12, 0.62, 0.52], [0.24, 0.34, 0.3], [0.31, 0.1, 0.1]]:
		var c: PackedVector3Array = Adonan.cincin(t + Vector3.UP * float(k[0]), Vector3.UP, k[1], k[2], 9)
		for i: int in c.size():
			c[i] += Vector3(_acak(c[i]) - 0.5, 0, _acak(c[i] * 2.0) - 0.5) * 0.2
			c[i].x = maxf(c[i].x, D.KIRI + 0.02)
		gunduk.append(c)
	a.sambung(gunduk, [0.6, 0.9, 1.2, 1.4], true)
	for i: int in 14:
		var h: Vector3 = Vector3(_acak(Vector3(i, 0, 1)), _acak(Vector3(i, 1, 1)), _acak(Vector3(i, 2, 1)))
		a.pakai(TEMBOK if i % 3 == 0 else Adonan.Sel.POLOS, PUTIH, 0.6)
		_blok(a, t + Vector3(-0.4 + h.x * 1.9, 0.05, -1.1 + h.y * 2.2), Vector3(0.12 + 0.12 * h.z, 0.1, 0.1 + 0.1 * h.x), Basis.from_euler(h * 3.0), Color(0.9, 0.9, 0.9, 0) if i % 3 == 0 else TANAH)
	_sekop(a, t + Vector3(0.12, 0.12, 0.1), t + Vector3(0.36, 1.35, 0.42))
	_pasang(a)

	a = Adonan.new()
	_jebol(a)
	_pasang(a, false)

	a = Adonan.new()
	# Tumpukan yang menunggu dibeli: satu tutupnya bergeser, kosong.
	var p: Vector2 = D.TUMPUK_A[0]
	_peti_utuh(a, _di(Vector3(p.x, lantai, p.y), 0.02), Color(0.86, 0.86, 0.84, 0))
	_tempel(a, _peti["kotak"], _di(Vector3(p.x - 0.04, lantai + 0.52, p.y - 0.05), PI - 0.05), Color(1, 1, 1, 0))
	a.pakai(GAMBAR, PUTIH, 1.0)
	_tempel_gambar(a, Vector3(p.x + 0.255, lantai + 0.72, p.y + 0.25), Vector3(0, 0, -0.12), Vector3(0, 0.065, 0), Rect2(0.5, 0.25, 0.5, 0.25))
	_sekop(a, Vector3(-2.2, lantai + 0.01, -8.05), Vector3(-2.62, lantai + 1.4, -8.0))
	_gulungan(a, Vector3(-1.72, lantai, -10.75), 0.24)
	# Peti bernama: berdiri terbuka di bawah lampu, tutupnya bersandar di sebelahnya.
	var c: Vector2 = D.PETI_TEGAK[0]
	var tegak: Basis = Basis(Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, -1, 0))
	var miring: Basis = Basis(Vector3.UP, -0.16) * Basis(Vector3.BACK, 0.07) * tegak
	_tempel(a, _peti["badan"], Transform3D(miring, Vector3(-2.66, lantai + 1.0, c.y - 0.42)))
	# Lapisan kain di dalamnya masih bersih: belum pernah dipakai.
	a.pakai(Adonan.Sel.KAIN, KAFAN, 1.0)
	var u: Transform3D = Transform3D(miring, Vector3(-2.66, lantai + 1.0, c.y - 0.42))
	a.warna = _wb(Vector3(-2.4, 1.4, c.y), Color(0.95, 0.9, 0.8, 0))
	a._tutup(PackedVector3Array([u * Vector3(-0.17, 0.075, -0.92), u * Vector3(0.17, 0.075, -0.92), u * Vector3(0.25, 0.075, -0.42), u * Vector3(0.15, 0.075, 0.9), u * Vector3(-0.15, 0.075, 0.9), u * Vector3(-0.25, 0.075, -0.42)]), Vector3.RIGHT, a.warna)
	a.warna = _wb(Vector3(-2.4, 1.7, c.y), Color(0.85, 0.82, 0.75, 0))
	a.batang(u * Vector3(-0.14, 0.12, -0.8), u * Vector3(0.14, 0.12, -0.8), [[0.0, 0.05], [0.5, 0.085], [1.0, 0.05]], 6)
	var v: Transform3D = Transform3D(Basis(Vector3.UP, 0.22) * Basis(Vector3.BACK, 0.13) * tegak, Vector3(-2.54, lantai + 1.06, c.y + 0.42))
	_tempel(a, _peti["tutup"], v, Color(1.0, 0.96, 0.9, 0))
	_tempel_gambar(a, v * Vector3(0, 0.166, -0.12), v.basis * Vector3(-0.23, 0, 0), v.basis * Vector3(0, 0, -0.115), Rect2(0.5, 0.0, 0.5, 0.25), Color(1, 1, 1, 0.12))
	# Tutup peti yang hanyut di parit, dan kait-kait pengusung di dinding seberang.
	_tempel(a, _peti["tutup"], _di(Vector3(2.82, 0.03, -7.3), 0.16, 0.05, 0.12), Color(0.55, 0.62, 0.6, 0))
	a.pakai(PAPAN, KAYU, 1.2)
	_blok(a, Vector3(D.KANAN - 0.05, 1.75, -7.0), Vector3(0.07, 0.14, 1.7), Basis.IDENTITY, KAYU_TUA)
	for i: int in 4:
		a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
		var z: float = -6.35 - 0.43 * float(i)
		_batang(a, Vector3(D.KANAN - 0.08, 1.76, z), Vector3(D.KANAN - 0.2, 1.72, z), 0.016, 4, BESI)
		_batang(a, Vector3(D.KANAN - 0.2, 1.72, z), Vector3(D.KANAN - 0.22, 1.8, z), 0.016, 4, BESI, 0.006)
	_gulungan(a, Vector3(D.KANAN - 0.24, 1.55, -6.35), 0.2, 2, true)
	# Jubah pengusung di kait ketiga; kait kedua kosong.
	a.pakai(Adonan.Sel.POLOS, Color(0.2, 0.19, 0.2, 0), 1.0)
	var jubah: Array[PackedVector3Array] = []
	for k: Array in [[1.74, 0.05, 0.05], [1.62, 0.09, 0.17], [1.1, 0.09, 0.22], [0.62, 0.11, 0.27]]:
		var s: PackedVector3Array = Adonan.cincin(Vector3(D.KANAN - 0.17, k[0], -7.21), Vector3.UP, k[1], k[2], 8)
		for i: int in s.size():
			s[i].x += 0.035 * (1.0 if i % 2 else -1.0) * (1.8 - float(k[0]))
		jubah.append(s)
	a.sambung(jubah, [0.7, 1.4, 1.1, 0.7])
	# Papan titian di atas parit menuju ceruk lampu.
	a.pakai(PAPAN, KAYU, 1.0)
	for i: int in 2:
		_blok(a, Vector3(2.75, 0.235, -4.05 - 0.29 * float(i)), Vector3(1.12, 0.05, 0.27), Basis(Vector3.UP, 0.05 * float(i)), KAYU)
	_pasang(a)


## Kubah yang dijebol dari bawah: peti makam di atasnya sedang ditarik turun.
func _jebol(a: Adonan) -> void:
	var o: Vector3 = Vector3(D.JEBOL.x - 0.1, 0, D.JEBOL.z)
	var tepi: Array[Vector3] = []
	for i: int in 13:
		var s: float = TAU * float(i) / 13.0
		var r: float = 0.78 + 0.34 * _acak(Vector3(i, 8, 2))
		var x: float = clampf(o.x + cos(s) * r * 0.85, D.KIRI + 0.12, 1.0)
		tepi.append(Vector3(x, D.kubah_saluran(x), o.z + sin(s) * r * 1.15))
	var pusat: Vector3 = Vector3(o.x, D.kubah_saluran(o.x) - 0.05, o.z)
	var masuk: Vector3 = Vector3(0.62, -0.78, 0)
	a.pakai(Adonan.Sel.POLOS, TANAH, 1.6)
	for i: int in 13:
		var p: Vector3 = tepi[i] + masuk * 0.05
		var q: Vector3 = tepi[(i + 1) % 13] + masuk * 0.05
		var m: Vector3 = pusat + masuk * (0.1 + 0.16 * _acak(Vector3(i, 3, 3)))
		a.segitiga(p, q, m, masuk, _wb(p, TANAH), _wb(q, TANAH), Color(0.05, 0.035, 0.03, 0))
		a.pakai(TEMBOK, PUTIH, 0.5)
		var k: float = 0.8 + 0.4 * _acak(Vector3(i, 9, 9))
		_blok(a, tepi[i] + masuk * 0.07, Vector3(0.24 + 0.1 * k, 0.15, 0.3), Basis.from_euler(Vector3(_acak(p) * 1.4, _acak(q) * 3.0, 0.6)), Color(k, k, k, 0))
		a.pakai(Adonan.Sel.POLOS, TANAH, 1.6)
	# Akar pohon kuburan.
	for i: int in 9:
		var h: float = _acak(Vector3(i, 5, 1))
		var p: Vector3 = pusat + Vector3((h - 0.4) * 1.1, 0.05, (_acak(Vector3(i, 5, 2)) - 0.5) * 1.7)
		p.y = D.kubah_saluran(p.x)
		var q: Vector3 = p + Vector3(0.12 * (h - 0.5), -0.3 - 0.35 * h, 0.2 * (h - 0.5))
		_batang(a, p, q, 0.022, 3, Color(0.34, 0.26, 0.19, 0), 0.014)
		_batang(a, q, q + Vector3(-0.1, -0.16 - 0.25 * h, 0.09), 0.014, 3, Color(0.34, 0.26, 0.19, 0), 0.003)
	# Petinya: kaki lebih dulu, separuhnya masih di dalam tanah, ditahan dua tali.
	var sumbu: Vector3 = Vector3(0.56, -0.8, 0.12).normalized()
	var x: Vector3 = Vector3.BACK.cross(sumbu).cross(sumbu).normalized()
	var b: Basis = Basis(x, sumbu.cross(x), sumbu)
	var t: Transform3D = Transform3D(b, pusat + sumbu * 0.08)
	_peti_utuh(a, t, Color(0.72, 0.66, 0.6, 0))
	var ujung: Vector3 = t * Vector3(0, 0.3, 0.7)
	for s: float in [-1.0, 1.0]:
		_tali(a, t * Vector3(0.22 * s, 0.2, -0.1), Vector3(D.KIRI + 0.05, 2.02, D.JEBOL.z + s * 0.62), 0.06, 0.013, 4)
		_batang(a, ujung + Vector3(0, 0, s * 0.12), ujung + Vector3(0.02 * s, -0.42 - 0.12 * s, s * 0.14), 0.013, 4, TALI, 0.017)
		a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
		_blok(a, Vector3(D.KIRI + 0.06, 2.02, D.JEBOL.z + s * 0.62), Vector3(0.14, 0.06, 0.06), Basis.IDENTITY, BESI)


## Rel katrol: dua balok dari dinding depan sampai lengkung belakang, dengan peti yang
## berhenti tepat di bawah lubang.
func _rel() -> void:
	var a: Adonan = Adonan.new()
	var y: float = 4.78
	var z0: float = D.UJUNG - D.TEBAL
	var z1: float = D.PUSAT.y - D.TIANG
	for s: float in [-1.0, 1.0]:
		for i: int in 4:
			var p: float = lerpf(z0, z1, (float(i) + 0.5) / 4.0)
			var k: float = 0.85 + 0.25 * _acak(Vector3(i, s, 0))
			a.pakai(PAPAN, KAYU, 0.9)
			a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3: return Vector3((v.x + v.y) * 1.2, v.z * 0.6, float(PAPAN))
			_blok(a, Vector3(s * 0.72, y, p), Vector3(0.17, 0.24, (z0 - z1) / 4.0 - 0.01), Basis.IDENTITY, Color(KAYU.r * k, KAYU.g * k, KAYU.b * k, 0))
			a.uv_khusus = Callable()
		a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
		_blok(a, Vector3(s * 0.72, y + 0.14, (z0 + z1) * 0.5), Vector3(0.07, 0.04, z0 - z1), Basis.IDENTITY, Color(0.4, 0.42, 0.45, 0))
		# Sabuk besi yang menggantung relnya ke rusuk.
		for z: float in [D.PUSAT.y + D.TIANG, D.PUSAT.y - D.TIANG + 0.05]:
			_blok(a, Vector3(s * 0.72, y - 0.14, z), Vector3(0.24, 0.04, 0.16), Basis.IDENTITY, BESI)
			for t: float in [-1.0, 1.0]:
				_blok(a, Vector3(s * 0.72 + t * 0.105, y + 0.14, z), Vector3(0.03, 0.62, 0.12), Basis.IDENTITY, BESI)
		_blok(a, Vector3(s * 0.72, y + 0.24, z1 + 0.1), Vector3(0.16, 0.2, 0.08), Basis.IDENTITY, BESI)
	a.pakai(PAPAN, KAYU_TUA, 1.0)
	for z: float in [-16.2, -20.0, -24.8]:
		_blok(a, Vector3(0, y - 0.02, z), Vector3(1.3, 0.12, 0.14), Basis.IDENTITY, KAYU_TUA)
	# Kereta katrol di atas lubang.
	var c: Vector3 = Vector3(D.PUSAT.x, y, D.PUSAT.y)
	a.pakai(PAPAN, KAYU, 1.0)
	_blok(a, c + Vector3(0, 0.33, 0), Vector3(1.66, 0.16, 0.2), Basis.IDENTITY, KAYU)
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			a.warna = _wb(c, Color(0.4, 0.42, 0.45, 0))
			a.batang(c + Vector3(s * 0.67, 0.24, t * 0.16), c + Vector3(s * 0.77, 0.24, t * 0.16), [[0.0, 0.09], [1.0, 0.09]], 8)
		_blok(a, c + Vector3(s * 0.72, 0.3, 0), Vector3(0.14, 0.14, 0.42), Basis.IDENTITY, BESI)
	a.warna = _wb(c, KUNINGAN)
	a.batang(c + Vector3(-0.05, 0.16, 0), c + Vector3(0.05, 0.16, 0), [[0.0, 0.17], [0.25, 0.13], [0.75, 0.13], [1.0, 0.17]], 9)
	_blok(a, c + Vector3(0, 0.2, 0), Vector3(0.16, 0.16, 0.07), Basis.IDENTITY, BESI)
	# Tali tarik: dari kereta ke rol di dinding kanan, lalu turun ke mesin kerek.
	var rol: Vector3 = Vector3(6.95, 4.35, D.PUSAT.y)
	_tali(a, c + Vector3(0.05, 0.28, 0.02), rol + Vector3(-0.13, 0.05, 0), 0.1, 0.022, 8)
	_tali(a, rol + Vector3(-0.12, -0.05, 0), Vector3((D.KEREK[0] as Vector2).x + 0.1, 1.06, D.PUSAT.y), 0.0, 0.022, 2)
	a.pakai(PAPAN, KAYU_TUA, 1.0)
	_blok(a, rol + Vector3(0.28, 0.0, 0), Vector3(0.6, 0.16, 0.18), Basis.IDENTITY, KAYU_TUA)
	_blok(a, rol + Vector3(0.5, -0.4, 0), Vector3(0.12, 1.0, 0.18), Basis.IDENTITY, KAYU_TUA)
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
	a.warna = _wb(rol, KUNINGAN)
	a.batang(rol - Vector3(0, 0, 0.13), rol + Vector3(0, 0, 0.13), [[0.0, 0.15], [0.3, 0.12], [0.7, 0.12], [1.0, 0.15]], 8)
	_pasang(a)

	# Bagian yang berayun: tali, palang, dan petinya. Porosnya di roda katrol.
	_gantung = Node3D.new()
	_gantung.position = c + Vector3(0, 0.1, 0)
	add_child(_gantung)
	a = Adonan.new()
	var dasar: float = D.GANTUNG_Y - _gantung.position.y
	var w: Color = Color(0.85, 0.5, 0.42, 0)
	a.pakai(Adonan.Sel.POLOS, TALI, 1.0)
	a.batang(Vector3.ZERO, Vector3(0, dasar + 1.45, 0), [[0.0, 0.026], [1.0, 0.026]], 4)
	a.pakai(Adonan.Sel.POLOS, Color(0.3, 0.26, 0.27, 0), 1.0)
	a.balok(Vector3(0, dasar + 1.4, 0), Vector3(0.12, 0.2, 0.12))
	a.pakai(PAPAN, w, 1.0)
	a.balok(Vector3(0, dasar + 1.27, 0), Vector3(0.1, 0.1, 1.5))
	var t: Transform3D = Transform3D(Basis(Vector3.RIGHT, 0.13) * Basis(Vector3.BACK, 0.05), Vector3(0, dasar + 0.16, 0))
	for m: Array in [["badan", Vector3.ZERO, 0.0], ["tutup", Vector3(0.05, 0.38, 0.03), 0.07]]:
		a.tempel(_peti[m[0]], t * Transform3D(Basis(Vector3.UP, float(m[2])), m[1]), w)
	for z: float in [-0.62, 0.62]:
		for s: float in [-1.0, 1.0]:
			var x: float = 0.34 if z < 0.0 else 0.26
			a.pakai(Adonan.Sel.POLOS, TALI, 1.0)
			a.batang(Vector3(0, dasar + 1.24, z), t * Vector3(s * x, 0.34, z), [[0.0, 0.018], [1.0, 0.018]], 3)
			a.batang(t * Vector3(s * x, 0.34, z), t * Vector3(0, -0.02, z), [[0.0, 0.018], [1.0, 0.018]], 3)
	# Lengan jasad yang terjulur dari celah tutupnya.
	a.pakai(Adonan.Sel.KULIT, Color(0.85, 0.6, 0.55, 0), 4.0)
	var siku: Vector3 = t * Vector3(0.4, 0.4, 0.05)
	a.batang(t * Vector3(0.2, 0.42, -0.1), siku, [[0.0, 0.05], [1.0, 0.045]], 5)
	a.batang(siku, siku + Vector3(0.03, -0.3, 0.02), [[0.0, 0.045], [0.4, 0.045], [1.0, 0.028]], 5)
	a.batang(siku + Vector3(0.03, -0.3, 0.02), siku + Vector3(0.02, -0.43, 0.02), [[0.0, 0.028], [0.35, 0.05], [1.0, 0.03]], 5)
	for i: int in 4:
		a.batang(siku + Vector3(0.0 + 0.02 * float(i % 2), -0.42, -0.02 + 0.026 * float(i)), siku + Vector3(-0.01, -0.52 - 0.02 * float(i % 3), -0.03 + 0.032 * float(i)), [[0.0, 0.012], [1.0, 0.007]], 3)
	_pasang(a, true, _gantung)


func _botol(a: Adonan, p: Vector3, r: float, t: float, isi: Color) -> void:
	a.pakai(Adonan.Sel.KACA, isi, 3.0)
	a.batang(p, p + Vector3(0, t, 0), [[0.0, r * 0.92], [0.05, r], [0.68, r], [0.8, r * 0.45], [1.0, r * 0.4]], 6)
	a.pakai(Adonan.Sel.POLOS, Color(0.4, 0.28, 0.18, 0), 1.0)
	a.batang(p + Vector3(0, t, 0), p + Vector3(0, t * 1.12, 0), [[0.0, r * 0.42], [1.0, r * 0.36]], 5)


## Sudut penerimaan: meja, buku, bayaran, rak botol balsam, dan peti yang mengantre.
func _isi_depan() -> void:
	var a: Adonan = Adonan.new()
	var m: Transform3D = _di(Vector3((D.MEJA[0] as Vector2).x, 0, (D.MEJA[0] as Vector2).y), -float(D.MEJA[3]))
	var b: Basis = m.basis
	var h: float = D.MEJA[2]
	a.pakai(PAPAN, KAYU, 1.1)
	for i: int in 4:
		var k: float = 0.85 + 0.25 * _acak(Vector3(i, 6, 1))
		_blok(a, m * Vector3(-0.35 + 0.235 * float(i), h - 0.035, 0), Vector3(0.23, 0.07, 2.2), b, Color(k, k * 0.94, k * 0.88, 0))
	for x: float in [-0.38, 0.38]:
		for z: float in [-0.95, 0.95]:
			_putaran(a, m * Vector3(x, 0, z), [[0.0, 0.05], [0.08, 0.075], [0.16, 0.045], [0.4, 0.06], [0.62, 0.045], [0.7, 0.07], [0.82, 0.07]], 6, KAYU_TUA, 0.0, false)
		_blok(a, m * Vector3(x, 0.72, 0), Vector3(0.05, 0.16, 1.9), b, KAYU_TUA)
	_blok(a, m * Vector3(0, 0.12, 0), Vector3(0.07, 0.08, 1.85), b, KAYU_TUA)
	# Buku catatan terbuka menghadap juru tulisnya.
	var l: Vector3 = m * Vector3(0.04, h, 0.05)
	var kanan: Vector3 = b * Vector3(0, 0, -0.31)
	var atas: Vector3 = b * Vector3(-0.23, 0.05, 0)
	a.pakai(Adonan.Sel.POLOS, Color(0.3, 0.15, 0.1, 0), 1.0)
	_blok(a, l + Vector3.UP * 0.025, Vector3(0.5, 0.035, 0.68), b, Color(0.34, 0.17, 0.11, 0))
	_blok(a, l + Vector3.UP * 0.055, Vector3(0.45, 0.04, 0.61), b, Color(0.55, 0.48, 0.36, 0))
	# Gergaji tulang dan pisau yang belum dibersihkan, tergeletak di ujung meja.
	a.warna = _wb(l, Color(0.6, 0.62, 0.66, 0.02))
	a.pelat(PackedVector3Array([m * Vector3(-0.3, h + 0.012, 0.35), m * Vector3(-0.18, h + 0.012, 0.35), m * Vector3(-0.2, h + 0.012, -0.12), m * Vector3(-0.28, h + 0.012, -0.12)]), Vector3.UP * 0.012)
	a.pakai(PAPAN, KAYU, 2.0)
	_blok(a, m * Vector3(-0.24, h + 0.02, 0.44), Vector3(0.13, 0.035, 0.18), b, KAYU)
	a.pakai(Adonan.Sel.POLOS, Color.WHITE, 1.0)
	_tempel_gambar(a, l + Vector3.UP * 0.12, kanan, atas, Rect2(0.0, 0.0, 0.5, 0.5), Color(0.62, 0.58, 0.5, 0.02))
	# Tinta yang tumpah, pena, dan lampu meja.
	a.pakai(Adonan.Sel.POLOS, GELAP, 1.0)
	_noda(a, m * Vector3(0.1, h + 0.006, -0.48), Vector3.UP, 0.13, GELAP)
	a.warna = Color(0.14, 0.14, 0.17, 0)
	a.batang(m * Vector3(0.02, h + 0.045, -0.44), m * Vector3(0.13, h + 0.045, -0.5), [[0.0, 0.045], [0.6, 0.045], [1.0, 0.025]], 6)
	a.warna = Color(0.95, 0.9, 0.8, 0)
	a.batang(m * Vector3(-0.1, h + 0.12, 0.38), m * Vector3(0.18, h + 0.02, 0.45), [[0.0, 0.002], [0.4, 0.022], [1.0, 0.004]], 4)
	_lampu_minyak(a, m * Vector3(-0.2, h, -0.8), true)
	# Bayaran: tumpukan koin yang sudah dihitung dan kantong yang belum diambil.
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 3.0)
	for i: int in 6:
		var q: Vector3 = m * Vector3(0.18 + 0.1 * float(i % 3), h, 0.62 + 0.11 * float(i / 3))
		var t: float = [0.09, 0.05, 0.11, 0.03, 0.07, 0.015][i]
		a.warna = Color(1.0, 0.68, 0.25, 0.1)
		a.batang(q, q + Vector3(0, t, 0), [[0.0, 0.034], [1.0, 0.034]], 7)
	a.warna = Color(0.42, 0.28, 0.18, 0)
	a.batang(m * Vector3(-0.12, h, 0.72), m * Vector3(-0.12, h + 0.2, 0.72), [[0.0, 0.08], [0.35, 0.11], [0.75, 0.045], [1.0, 0.07]], 7)
	# Bangku juru tulis terguling: ia pergi tergesa.
	var s: Transform3D = _di(Vector3(-6.15, 0.205, -19.15), -0.35, 0.0, PI * 0.5)
	a.pakai(PAPAN, KAYU, 1.3)
	a.warna = Color(1.15, 1.0, 0.82, 0)
	a.pelat(Adonan.cincin(s * Vector3(0, 0.24, 0), s.basis.y, 0.205, 0.205, 10, s.basis.x), s.basis.y * 0.055)
	var kaki: Array[Vector3] = []
	for k: int in 3:
		var g: float = TAU * float(k) / 3.0 + 0.5
		_batang(a, s * Vector3(cos(g) * 0.11, 0.24, sin(g) * 0.11), s * Vector3(cos(g) * 0.2, -0.27, sin(g) * 0.2), 0.027, 5, KAYU)
		kaki.append(s * Vector3(cos(g) * 0.16, -0.05, sin(g) * 0.16))
	for k: int in 3:
		_batang(a, kaki[k], kaki[(k + 1) % 3], 0.014, 4, KAYU_TUA)
	_pasang(a)

	# Rak di belakang meja.
	a = Adonan.new()
	var r: Vector3 = Vector3((D.RAK[0] as Vector2).x, 0, (D.RAK[0] as Vector2).y)
	a.pakai(PAPAN, KAYU_TUA, 1.0)
	_blok(a, r + Vector3(-0.27, 1.25, 0), Vector3(0.05, 2.5, 2.4), Basis.IDENTITY, KAYU_TUA)
	for z: float in [-1.17, 0.0, 1.17]:
		_blok(a, r + Vector3(0, 1.25, z), Vector3(0.58, 2.5, 0.06), Basis.IDENTITY, KAYU_TUA)
	for y: float in [0.08, 0.7, 1.32, 1.94, 2.48]:
		_blok(a, r + Vector3(0, y, 0), Vector3(0.6, 0.06, 2.4), Basis.IDENTITY, KAYU)
	for baris: int in 4:
		var y: float = [0.11, 0.73, 1.35, 1.97][baris]
		for k: int in 8:
			var z: float = -1.02 + 0.29 * float(k)
			var g: float = _acak(Vector3(k, baris, 11))
			if absf(z) < 0.08 or (k * 5 + baris * 3) % 7 == 0:
				continue
			if baris == 0 or (baris == 2 and k > 4):
				# Kafan yang terlipat, siap dipakai.
				a.pakai(Adonan.Sel.KAIN, KAFAN, 1.6)
				for i: int in 2 + int(g * 2.0):
					_blok(a, r + Vector3(0.02, y + 0.05 + 0.09 * float(i), z), Vector3(0.4, 0.08, 0.25), Basis(Vector3.UP, (g - 0.5) * 0.2), KAFAN.darkened(0.12 * float(i % 2)))
			elif g > 0.82:
				# Tengkorak penahan kertas.
				a.pakai(Adonan.Sel.TULANG, Color(0.8, 0.78, 0.7, 0), 5.0)
				_blok(a, r + Vector3(0.08, y + 0.14, z), Vector3(0.19, 0.15, 0.15), Basis.IDENTITY, Color(0.8, 0.78, 0.7, 0), 0.75)
				_blok(a, r + Vector3(0.14, y + 0.04, z), Vector3(0.11, 0.08, 0.1), Basis.IDENTITY, Color(0.7, 0.68, 0.6, 0))
				a.pakai(Adonan.Sel.POLOS, GELAP, 1.0)
				for t: float in [-1.0, 1.0]:
					a.balok(r + Vector3(0.176, y + 0.13, z + t * 0.035), Vector3(0.012, 0.04, 0.04))
			else:
				_botol(a, r + Vector3(0.05 + 0.08 * g, y, z), 0.075 + 0.03 * g, 0.3 + 0.12 * g, Color(0.62, 0.85, 0.62, 0.12) if k % 3 else Color(0.7, 0.55, 0.35, 0.06))
	# Peti mengantre di kiri gerbang.
	var p: Vector2 = D.TUMPUK_B[0]
	var yaw: float = PI * 0.5 - float(D.TUMPUK_B[3])
	_tempel(a, _peti["kotak"], _di(Vector3(p.x, 0, p.y), yaw), Color(0.95, 0.95, 0.95, 0))
	_peti_utuh(a, _di(Vector3(p.x + 0.05, 0.46, p.y - 0.02), yaw + 0.06), Color(1, 0.94, 0.88, 0))
	_tempel_gambar(a, Vector3(p.x + 0.3, 0.68, p.y - 0.36), Vector3(-0.13, 0, 0.005), Vector3(0, 0.07, 0), Rect2(0.5, 0.25, 0.5, 0.25))
	_pasang(a)


## Noda datar bersudut di bidang apa pun.
func _noda(a: Adonan, p: Vector3, n: Vector3, r: float, w: Color, lonjong: float = 1.0, putar: float = 0.0) -> void:
	var x: Vector3 = n.cross(Vector3.FORWARD if absf(n.z) < 0.8 else Vector3.UP).normalized()
	x = x.rotated(n, putar)
	var y: Vector3 = n.cross(x)
	var t: Array[Vector3] = []
	for i: int in 8:
		var s: float = TAU * float(i) / 8.0
		var g: float = r * (0.75 + 0.45 * _acak(p + Vector3(i, 0, 0)))
		t.append(p + x * cos(s) * g + y * sin(s) * g * lonjong)
	for i: int in 8:
		a.segitiga(p + n * minf(r * 0.12, 0.02), t[i], t[(i + 1) % 8], n, w, w.darkened(0.35), w.darkened(0.35))


## Liang di dinding kiri: tempat jasad menunggu giliran. Satu sudah kosong.
func _isi_liang(a: Adonan, o: Vector3, n: Vector3, l: Array, nomor: int) -> void:
	a.pakai(TEMBOK, PUTIH, 0.5)
	var m: Vector3 = o + Vector3.FORWARD * (float(l[0]) + float(l[1])) * 0.5 + Vector3.UP * float(l[2])
	_ceruk(a, o, Vector3.FORWARD, n, l, 1.1, _w(m, Color(0.95, 0.95, 0.95, 0)), Color(0.13, 0.14, 0.14, 0))
	a.pakai(PAHAT, PUTIH, 0.9)
	_blok(a, m + n * 0.03 - Vector3.UP * 0.05, Vector3(0.16, 0.12, 0.8))
	match nomor:
		0, 3, 5, 6:
			var masuk: float = 0.72 + 0.1 * float(nomor % 3)
			_tempel(a, _peti["jasad"], _di(m - n * masuk, PI * 0.5, 0.0, 0.0), Color(0.95, 0.95, 0.92, 0))
			# Label di ujung kaki.
			_tempel_gambar(a, m - n * (masuk - 0.93) + Vector3(0, 0.13, 0.03), Vector3(0, 0.02, -0.1), Vector3(0, 0.055, 0.01), Rect2(0.5, 0.25, 0.5, 0.25))
		1, 7:
			_peti_utuh(a, _di(m - n * 0.85, PI * 0.5, 0.0, 0.0, 0.9), Color(0.85, 0.85, 0.85, 0))
		2:
			# Kafan kosong terseret keluar: yang ini tidak menunggu.
			a.pakai(Adonan.Sel.KAIN, KAFAN, 1.2)
			var q: Array[Vector3] = [m - n * 0.5 + Vector3(0, 0.04, 0), m + n * 0.1 + Vector3(0, 0.05, 0), m + n * 0.16 + Vector3(0, -0.45, 0.05), m + n * 0.13 + Vector3(0, -0.72, 0.1), m + n * 0.55 + Vector3(0, -0.745, 0.2)]
			for i: int in 4:
				for j: int in 3:
					var x0: Vector3 = Vector3(0, 0.03 * float(j % 2), -0.27 + 0.18 * float(j))
					var x1: Vector3 = Vector3(0, 0.03 * float((j + 1) % 2), -0.27 + 0.18 * float(j + 1))
					var k: Vector3 = n * (0.05 if j == 1 else 0.0)
					a.segiempat(q[i] + x0, q[i] + x1 + k, q[i + 1] + x1 + k, q[i + 1] + x0, n + Vector3.UP, _wb(q[i], KAFAN), _wb(q[i], KAFAN), _wb(q[i + 1], KAFAN), _wb(q[i + 1], KAFAN))


## Kiri: tong balsam. Kanan: meja cuci dan mesin kerek.
func _isi_samping() -> void:
	var a: Adonan = Adonan.new()
	var p: Vector2 = D.TONG[0]
	for z: float in [-0.42, 0.42]:
		var o: Vector3 = Vector3(p.x, 0, p.y + z)
		a.pakai(PAPAN, KAYU, 1.2)
		_putaran(a, o, [[0.0, 0.33], [0.3, 0.4], [0.55, 0.42], [0.8, 0.4], [1.05, 0.33]], 10, Color(0.78, 0.74, 0.7, 0) if z < 0.0 else Color(0.95, 0.88, 0.8, 0))
		a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
		for y: Array in [[0.14, 0.38], [0.4, 0.418], [0.68, 0.42], [0.92, 0.378]]:
			_putaran(a, o, [[float(y[0]), float(y[1])], [float(y[0]) + 0.05, float(y[1]) + 0.002]], 10, BESI, 0.0, false)
	# Keran dan balsam abu yang menetes ke ember.
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
	var ker: Vector3 = Vector3(p.x + 0.36, 0.5, p.y + 0.42)
	_batang(a, ker, ker + Vector3(0.24, 0, 0), 0.03, 6, KUNINGAN)
	_batang(a, ker + Vector3(0.21, 0.01, 0), ker + Vector3(0.21, -0.1, 0), 0.026, 6, KUNINGAN)
	_batang(a, ker + Vector3(0.12, 0.0, 0), ker + Vector3(0.12, 0.09, 0), 0.016, 5, KUNINGAN)
	_batang(a, ker + Vector3(0.12, 0.09, -0.06), ker + Vector3(0.12, 0.09, 0.06), 0.014, 5, KUNINGAN)
	a.pakai(Adonan.Sel.POLOS, Color(0.3, 0.72, 0.42, 0.5), 1.0)
	a.batang(ker + Vector3(0.21, -0.1, 0), Vector3(p.x + 0.58, 0.24, p.y + 0.42), [[0.0, 0.01], [1.0, 0.006]], 4)
	_ember(a, Vector3(p.x + 0.6, 0.0, p.y + 0.42), Color(0.45, 0.9, 0.55, 0.45))
	_pasang(a)

	a = Adonan.new()
	# Meja cuci: palung batu, jasad berkafan, dan air merah yang mengalir ke parit.
	p = D.CUCI[0]
	var c: Vector3 = Vector3(p.x, 0, p.y)
	a.pakai(PAHAT, PUTIH, 0.8)
	for z: float in [-0.75, 0.75]:
		_blok(a, c + Vector3(0, 0.33, z), Vector3(0.8, 0.66, 0.34), Basis.IDENTITY, Color(0.85, 0.85, 0.85, 0), 0.9)
	_blok(a, c + Vector3(0, 0.74, 0), Vector3(1.05, 0.17, 2.3))
	for x: float in [-0.48, 0.48]:
		_blok(a, c + Vector3(x, 0.845, 0), Vector3(0.09, 0.05, 2.3), Basis.IDENTITY, Color(1.15, 1.15, 1.1, 0))
	_blok(a, c + Vector3(0, 0.845, -1.1), Vector3(1.05, 0.05, 0.09), Basis.IDENTITY, Color(1.15, 1.15, 1.1, 0))
	_tempel(a, _peti["jasad"], _di(c + Vector3(0.02, 0.83, 0.05), 0.04), Color(1, 1, 0.96, 0))
	_tempel_gambar(a, c + Vector3(-0.03, 0.98, 1.0), Vector3(0.1, 0.01, 0), Vector3(0, 0.05, -0.02), Rect2(0.5, 0.25, 0.5, 0.25))
	var tempuh: float = Noda.alir(a, [[c + Vector3(-0.05, 0.832, -0.2), Vector3.UP, 0.05], [c + Vector3(-0.16, 0.832, 0.5), Vector3.UP, 0.12], [c + Vector3(-0.05, 0.832, 1.155), Vector3.UP, 0.13]], 41.0)
	Noda.alir(a, [[c + Vector3(-0.05, 0.835, 1.155), Vector3.BACK, 0.13], [c + Vector3(-0.05, 0.0, 1.155), Vector3.BACK, 0.17]], 41.0, 0.0, tempuh)
	_ember(a, c + Vector3(-0.72, 0, 0.55), Color(0.6, 0.06, 0.06, 0.05))
	# Celemek dan gergaji di dinding, satu kait kosong.
	a.pakai(PAPAN, KAYU, 1.2)
	_blok(a, Vector3(7.44, 2.0, p.y), Vector3(0.08, 0.16, 2.2), Basis.IDENTITY, KAYU_TUA)
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for i: int in 5:
		_batang(a, Vector3(7.4, 2.0, p.y - 0.9 + 0.45 * float(i)), Vector3(7.26, 2.03, p.y - 0.9 + 0.45 * float(i)), 0.016, 4, BESI)
	for i: Array in [[-0.9, KAFAN], [0.45, Color(0.7, 0.6, 0.52, 0)]]:
		a.pakai(Adonan.Sel.KAIN, i[1], 1.0)
		var z: float = p.y + float(i[0])
		for j: int in 4:
			var u0: float = -0.24 + 0.12 * float(j)
			var g0: float = 0.05 * float(j % 2)
			var g1: float = 0.05 * float((j + 1) % 2)
			var w: Color = _wb(Vector3(7.3, 1.6, z), i[1])
			a.segiempat(Vector3(7.3 - g0 * 0.4, 1.98, z + u0 * 0.35), Vector3(7.3 - g1 * 0.4, 1.98, z + (u0 + 0.12) * 0.35), Vector3(7.36 - g1, 1.05 - 0.05 * float(j % 2), z + u0 + 0.12), Vector3(7.36 - g0, 1.05, z + u0), Vector3.LEFT, w, w, w.darkened(0.3), w.darkened(0.3))
	# Gergaji tulang tergantung.
	a.pakai(Adonan.Sel.POLOS, Color(0.62, 0.64, 0.68, 0), 1.0)
	a.warna = _wb(Vector3(7.3, 1.7, p.y), Color(0.62, 0.64, 0.68, 0))
	a.pelat(PackedVector3Array([Vector3(7.33, 1.98, p.y - 0.03), Vector3(7.33, 1.98, p.y + 0.05), Vector3(7.33, 1.45, p.y + 0.07), Vector3(7.33, 1.45, p.y - 0.09)]), Vector3(0.015, 0, 0))
	a.pakai(PAPAN, KAYU, 2.0)
	_blok(a, Vector3(7.33, 1.37, p.y), Vector3(0.05, 0.17, 0.16), Basis.IDENTITY, KAYU)
	_pasang(a)

	a = Adonan.new()
	_mesin_kerek(a)
	_pasang(a)


func _ember(a: Adonan, p: Vector3, isi: Color) -> void:
	a.pakai(PAPAN, KAYU, 1.6)
	_putaran(a, p, [[0.0, 0.13], [0.34, 0.19]], 10, KAYU, 0.0, false)
	_putaran(a, p, [[0.32, 0.2], [0.355, 0.2], [0.355, 0.17], [0.27, 0.165]], 10, Color(1.1, 1.0, 0.88, 0), 0.0, false)
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	for y: float in [0.05, 0.22]:
		_putaran(a, p, [[y, 0.14 + 0.177 * y], [y + 0.035, 0.146 + 0.177 * y]], 10, BESI, 0.0, false)
	# Gagang ember yang rebah ke samping.
	for i: int in 6:
		var g0: float = PI * float(i) / 6.0
		var g1: float = PI * float(i + 1) / 6.0
		_batang(a, p + Vector3(0.07 * sin(g0), 0.34 + 0.19 * sin(g0), cos(g0) * 0.195), p + Vector3(0.07 * sin(g1), 0.34 + 0.19 * sin(g1), cos(g1) * 0.195), 0.009, 4, Color(0.3, 0.32, 0.35, 0))
	a.pakai(BASAH, isi, 2.0)
	a._tutup(Adonan.cincin(p + Vector3.UP * 0.29, Vector3.UP, 0.172, 0.172, 10), Vector3.UP, isi)
	a.pakai(PAPAN, KAYU_TUA, 1.6)
	a._tutup(Adonan.cincin(p + Vector3.UP * 0.25, Vector3.UP, 0.165, 0.165, 10), Vector3.UP, a.warna)


func _mesin_kerek(a: Adonan) -> void:
	var p: Vector2 = D.KEREK[0]
	var c: Vector3 = Vector3(p.x, 0, p.y)
	a.pakai(PAPAN, KAYU, 1.1)
	for z: float in [-0.62, 0.62]:
		_blok(a, c + Vector3(0, 0.07, z), Vector3(1.1, 0.14, 0.16), Basis.IDENTITY, KAYU_TUA)
		for s: float in [-1.0, 1.0]:
			_blok(a, c + Vector3(s * 0.24, 0.5, z), Vector3(0.12, 0.92, 0.13), Basis(Vector3.BACK, s * 0.42), KAYU)
		_blok(a, c + Vector3(0, 0.9, z), Vector3(0.3, 0.2, 0.17), Basis.IDENTITY, KAYU)
	for x: float in [-0.46, 0.46]:
		_blok(a, c + Vector3(x, 0.16, 0), Vector3(0.12, 0.1, 1.3), Basis.IDENTITY, KAYU_TUA)
	# Gelondong dengan lilitan tali.
	var g: Vector3 = c + Vector3(0, 0.9, 0)
	a.pakai(PAPAN, KAYU, 1.4)
	a.warna = _wb(g, KAYU)
	a.batang(g - Vector3(0, 0, 0.78), g + Vector3(0, 0, 0.78), [[0.0, 0.05], [0.12, 0.05], [0.13, 0.11], [0.87, 0.11], [0.88, 0.05], [1.0, 0.05]], 8)
	a.pakai(Adonan.Sel.POLOS, TALI, 1.0)
	for i: int in 7:
		a.warna = _wb(g, TALI.darkened(0.2 * float(i % 2)))
		var z: float = -0.24 + 0.075 * float(i)
		a.batang(g + Vector3(0, 0, z), g + Vector3(0, 0, z + 0.07), [[0.0, 0.135], [0.5, 0.155], [1.0, 0.135]], 8)
	# Engkol di ujung depan, giginya terkunci oleh pasak.
	a.pakai(PAPAN, KAYU_TUA, 1.4)
	for i: int in 4:
		var t: float = TAU * float(i) / 4.0 + 0.4
		_batang(a, g + Vector3(0, 0, 0.74), g + Vector3(cos(t) * 0.42, sin(t) * 0.42, 0.74), 0.028, 4, KAYU)
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	a.warna = _wb(g, Color(0.4, 0.42, 0.45, 0))
	a.batang(g - Vector3(0, 0, 0.52), g - Vector3(0, 0, 0.46), [[0.0, 0.2], [1.0, 0.2]], 10)
	for i: int in 10:
		var t: float = TAU * float(i) / 10.0
		_blok(a, g + Vector3(cos(t) * 0.215, sin(t) * 0.215, -0.49), Vector3(0.05, 0.05, 0.05), Basis(Vector3.BACK, t), Color(0.4, 0.42, 0.45, 0))
	_blok(a, g + Vector3(-0.3, 0.12, -0.49), Vector3(0.26, 0.05, 0.05), Basis(Vector3.BACK, -0.35), BESI)
	_gulungan(a, c + Vector3(-0.35, 0.0, 1.15), 0.23, 2)
	# Lentera di dinding, penerang si pengerek.
	_lampu_dinding(a, Vector3(7.5, 1.75, -22.6), Vector3.LEFT, true)


## Lampu dinding berpelat lonjong, seperti lampu di ruang makam lama.
func _lampu_dinding(a: Adonan, p: Vector3, n: Vector3, nyala: bool) -> void:
	a.pakai(Adonan.Sel.POLOS, KUNINGAN, 1.0)
	var w: Color = Color(1.0, 0.72, 0.3, 0.6) if nyala else Color(0.3, 0.26, 0.2, 0)
	a.warna = w
	a.pelat(Adonan.cincin(p + n * 0.05 + Vector3.UP * 0.3, n, 0.2, 0.3, 10, Vector3.UP), n * 0.03)
	a.warna = Color(0.5, 0.32, 0.12, 0.15) if nyala else Color(0.2, 0.17, 0.13, 0)
	a.pelat(Adonan.cincin(p + n * 0.035 + Vector3.UP * 0.3, n, 0.24, 0.34, 10, Vector3.UP), n * 0.02)
	_blok(a, p + n * 0.13, Vector3(0.05, 0.05, 0.05) + n.abs() * 0.24, Basis.IDENTITY, BESI)
	_lampu_minyak(a, p + n * 0.2 + Vector3.UP * 0.02, nyala)


## Sudut Si Penggali di kiri tangga, dan peti-peti hancur di kanan.
func _isi_belakang() -> void:
	var a: Adonan = Adonan.new()
	var p: Vector2 = D.LAPAK[0]
	var yaw: float = PI * 0.5 - float(D.LAPAK[3])
	_peti_utuh(a, _di(Vector3(p.x, 0, p.y), yaw), Color(0.92, 0.9, 0.86, 0))
	_sekop(a, Vector3(-3.35, 0.01, -29.25), Vector3(-3.5, 1.42, -29.66))
	# Karung hasil galian, botol, dan alas tidur: ia sudah lama menunggu di sini.
	a.pakai(Adonan.Sel.KAIN, Color(0.62, 0.52, 0.4, 0), 1.4)
	var k: Vector3 = Vector3(-6.2, 0, -29.2)
	var w: Color = Color(0.6, 0.5, 0.38, 0)
	_putaran(a, k, [[0.0, 0.3], [0.15, 0.36], [0.4, 0.31], [0.55, 0.14], [0.6, 0.09], [0.68, 0.16]], 8, w)
	_putaran(a, k + Vector3(0.62, 0, 0.12), [[0.0, 0.24], [0.13, 0.29], [0.3, 0.24], [0.42, 0.1], [0.5, 0.13]], 7, w.darkened(0.15))
	a.pakai(Adonan.Sel.TULANG, Color(0.85, 0.82, 0.74, 0), 4.0)
	a.tulang(k + Vector3(0.05, 0.5, 0), k + Vector3(0.24, 0.92, 0.1), 0.026)
	a.tulang(k + Vector3(-0.05, 0.5, 0.02), k + Vector3(-0.16, 0.86, 0.12), 0.022)
	_botol(a, Vector3(-3.55, 0.0, -28.25), 0.06, 0.27, Color(0.5, 0.8, 0.5, 0.05))
	_botol(a, Vector3(-3.4, 0.0, -28.4), 0.055, 0.24, Color(0.55, 0.7, 0.4, 0.0))
	_lampu_dinding(a, Vector3(-3.1, 2.0, D.BELAKANG), Vector3.BACK, true)
	# Pasangannya di kanan mati, tertutup lendir yang memanjat lewat situ.
	_lampu_dinding(a, Vector3(3.1, 2.0, D.BELAKANG), Vector3.BACK, false)
	# Lentera gantung di depan pintu.
	a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
	var o: Vector3 = Vector3(0, 0, -32.2)
	_rantai_lurus(a, o + Vector3(0, 5.0, 0), o + Vector3(0, 4.62, 0), 0.03)
	a.warna = BESI
	a.batang(o + Vector3(0, 4.62, 0), o + Vector3(0, 4.5, 0), [[0.0, 0.03], [1.0, 0.13]], 6)
	a.batang(o + Vector3(0, 4.18, 0), o + Vector3(0, 4.22, 0), [[0.0, 0.1], [1.0, 0.13]], 6)
	for i: int in 6:
		var s: Vector3 = Vector3(cos(TAU * float(i) / 6.0), 0, sin(TAU * float(i) / 6.0)) * 0.115
		a.batang(o + s + Vector3(0, 4.2, 0), o + s + Vector3(0, 4.52, 0), [[0.0, 0.012], [1.0, 0.012]], 3)
	a.pakai(Adonan.Sel.POLOS, API, 1.0)
	a.batang(o + Vector3(0, 4.22, 0), o + Vector3(0, 4.46, 0), [[0.0, 0.05], [0.5, 0.075], [1.0, 0.03]], 6)
	_pasang(a)

	a = Adonan.new()
	# Peti yang jatuh saat dikerek: retak, papannya berserakan.
	p = D.TUMPUK_C[0]
	yaw = -float(D.TUMPUK_C[3])
	_peti_utuh(a, _di(Vector3(p.x, 0, p.y), yaw), Color(0.8, 0.82, 0.8, 0))
	_tempel(a, _peti["badan"], _di(Vector3(p.x + 0.02, 0.51, p.y + 0.03), yaw + 0.1), Color(0.95, 0.9, 0.86, 0))
	_tempel(a, _peti["tutup"], _di(Vector3(p.x - 0.62, 0.08, p.y + 0.3), yaw + 0.25, 0.0, -1.1), Color(0.9, 0.86, 0.8, 0))
	a.pakai(PAPAN, KAYU, 1.2)
	for i: Array in [[Vector3(4.9, 0.03, -28.6), 0.5, 0.95], [Vector3(5.2, 0.05, -28.2), 1.3, 0.7], [Vector3(5.15, 0.025, -29.1), -0.3, 0.8], [Vector3(4.55, 0.02, -29.2), 0.9, 0.5]]:
		_blok(a, i[0], Vector3(0.15, 0.035, i[2]), Basis(Vector3.UP, i[1]) * Basis(Vector3.BACK, 0.08), KAYU)
	_pasang(a)


## Dinding tulang di kanan: tulang yang tidak laku, disusun rapi di dalam lengkung buta.
func _dinding_tulang() -> void:
	var a: Adonan = Adonan.new()
	var z0: float = -24.4
	var x: float = D.SETENGAH
	var lebar: float = 1.18
	var duduk: float = 1.75
	var puncak: float = 2.95
	_lengkung(a, Vector3(x - 0.13, duduk, z0), Vector3.BACK, Vector2(lebar, puncak - duduk), Vector2(lebar + 0.3, puncak - duduk + 0.3), 0.44, 11)
	for s: float in [-1.0, 1.0]:
		_pilar(a, Vector3(x, 0.0, z0 + s * (lebar + 0.15)), Vector3.LEFT, 0.3, 0.35, 0.0, duduk)
	a.pakai(PAHAT, PUTIH, 0.8)
	_blok(a, Vector3(x - 0.16, 0.2, z0), Vector3(0.44, 0.4, lebar * 2.0), Basis.IDENTITY, Color(0.95, 0.95, 0.92, 0))
	# Dasarnya tanah gelap, supaya tiap tulang terbaca terpisah.
	a.pakai(Adonan.Sel.POLOS, Color(0.05, 0.04, 0.035, 0), 1.0)
	for i: int in 10:
		var t0: float = lerpf(-1.0, 1.0, float(i) / 10.0)
		var t1: float = lerpf(-1.0, 1.0, float(i + 1) / 10.0)
		a.segiempat(Vector3(x - 0.012, 0.4, z0 + t0 * lebar), Vector3(x - 0.012, 0.4, z0 + t1 * lebar), Vector3(x - 0.012, D.lengkung(t1, duduk, puncak), z0 + t1 * lebar), Vector3(x - 0.012, D.lengkung(t0, duduk, puncak), z0 + t0 * lebar), Vector3.LEFT)
	# Baris tengkorak diselang tiga lapis ujung tulang paha.
	var y: float = 0.4
	var baris: int = 0
	while y < puncak - 0.16:
		var isi: bool = baris % 3 == 1
		var tinggi: float = 0.285 if isi else 0.135
		var muat: float = lebar - 0.05
		var atas: float = y + tinggi * 0.8
		if atas > duduk:
			muat = lebar * sqrt(maxf(0.0, 1.0 - pow((atas - duduk) / (puncak - duduk), 2.0))) - 0.05
		var jarak: float = 0.245 if isi else 0.15
		var n: int = int(muat * 2.0 / jarak)
		for k: int in n:
			var h: float = _acak(Vector3(k, baris, 21))
			var z: float = z0 + (float(k) - float(n - 1) * 0.5) * jarak
			if isi:
				# Dua sudah diambil. Lubangnya masih hitam.
				if (baris == 4 and k == n - 3) or (baris == 7 and k == 2):
					continue
				_tengkorak(a, Vector3(x - 0.1 - 0.12 * h * h, y - 0.01, z), Vector3.LEFT.rotated(Vector3.UP, (h - 0.5) * 0.7), 0.85 + 0.6 * _acak(Vector3(baris, k, 5)), (h - 0.5) * 0.3, 1.5)
			else:
				var g: float = 0.36 + 0.34 * h
				a.pakai(Adonan.Sel.TULANG, Color(0.72 * g, 0.66 * g, 0.5 * g, 0), 5.0)
				a.warna = _wb(Vector3(x - 0.2, y, z), Color(0.8 * g, 0.74 * g, 0.58 * g, 0))
				var c: Vector3 = Vector3(x, y + 0.066 + 0.016 * (h - 0.5), z)
				a.batang(c, c + Vector3(-0.08 - 0.09 * h, 0, 0), [[0.0, 0.036], [0.55, 0.038], [0.75, 0.066], [1.0, 0.044]], 5)
		y += tinggi
		baris += 1
	# Yang jatuh, dan lilin mati di ambangnya.
	_tengkorak(a, Vector3(x - 0.62, 0.02, z0 + 0.66), Vector3(-0.8, 0, 0.6), 1.0, 0.5, 1.2)
	a.pakai(Adonan.Sel.TULANG, Color(0.7, 0.64, 0.5, 0), 4.0)
	a.tulang(Vector3(x - 0.55, 0.03, z0 - 0.5), Vector3(x - 0.8, 0.03, z0 - 0.12), 0.024)
	a.tulang(Vector3(x - 0.72, 0.03, z0 + 0.1), Vector3(x - 0.5, 0.04, z0 + 0.42), 0.022)
	for i: int in 4:
		var c: Vector3 = Vector3(x - 0.33, 0.4, z0 - 0.75 + 0.42 * float(i) + 0.1 * _acak(Vector3(i, 2, 2)))
		a.pakai(Adonan.Sel.POLOS, Color(0.62, 0.55, 0.4, 0.02), 1.0)
		a.batang(c, c + Vector3(0, 0.05 + 0.1 * _acak(Vector3(i, 2, 3)), 0), [[0.0, 0.045], [0.2, 0.024], [1.0, 0.021]], 6)
	_pasang(a, false)


func _tengkorak(a: Adonan, p: Vector3, n: Vector3, terang: float, miring: float, besar: float = 1.0) -> void:
	n = n.normalized()
	var t: Transform3D = Transform3D(Basis(Vector3.UP.cross(n), Vector3.UP, n) * Basis(Vector3.BACK, miring).scaled(Vector3.ONE * besar), p)
	var w: Color = _wb(p + Vector3.UP * 0.3, Color(0.86 * terang, 0.8 * terang, 0.62 * terang, 0))
	a.pakai(Adonan.Sel.TULANG, w, 5.0)
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.0, 0.034, -0.06, 0.05], [0.045, 0.05, -0.075, 0.062], [0.075, 0.068, -0.08, 0.07], [0.135, 0.072, -0.08, 0.072], [0.18, 0.056, -0.06, 0.048], [0.2, 0.03, -0.03, 0.02]]:
		var l: float = r[1]
		c.append(PackedVector3Array([t * Vector3(-l * 0.7, r[0], r[2]), t * Vector3(l * 0.7, r[0], r[2]), t * Vector3(l, r[0], lerpf(r[2], r[3], 0.45)), t * Vector3(l * 0.62, r[0], r[3]), t * Vector3(-l * 0.62, r[0], r[3]), t * Vector3(-l, r[0], lerpf(r[2], r[3], 0.45))]))
	a.sambung(c, [0.55, 0.85, 0.95, 1.05, 1.0, 0.9])
	# Rongga mata miring ke luar, lubang hidung, dan celah gigi.
	a.pakai(Adonan.Sel.POLOS, Color(0.025, 0.02, 0.018, 0), 1.0)
	for s: float in [-1.0, 1.0]:
		a.segiempat(t * Vector3(s * 0.008, 0.112, 0.076), t * Vector3(s * 0.043, 0.12, 0.075), t * Vector3(s * 0.046, 0.082, 0.074), t * Vector3(s * 0.014, 0.078, 0.076), n)
	a.segitiga(t * Vector3(0, 0.076, 0.076), t * Vector3(0.012, 0.052, 0.072), t * Vector3(-0.012, 0.052, 0.072), n)
	for i: int in 4:
		var u: float = -0.0195 + 0.013 * float(i)
		a.segiempat(t * Vector3(u - 0.002, 0.034, 0.066), t * Vector3(u + 0.002, 0.034, 0.066), t * Vector3(u + 0.002, 0.008, 0.059), t * Vector3(u - 0.002, 0.008, 0.059), n)


## Kepala jasad yang tergantung terbalik: kurus, pipinya cekung, mulutnya menganga, dan
## rambutnya jatuh ke bawah. leher: pangkal leher. Mukanya menghadap -Z.
func _kepala_gantung(a: Adonan, leher: Vector3, benih: float) -> void:
	var t: Transform3D = Transform3D(Basis(Vector3.BACK, PI) * Basis(Vector3.UP, 0.12 * (benih - 1.0)) * Basis(Vector3.RIGHT, 0.14).scaled(Vector3.ONE * 1.2), leher - Vector3(0, 0.12, 0.0))
	var kulit: Color = Color(0.78, 0.76, 0.6, 0.06)
	a.pakai(Adonan.Sel.KULIT, _kali(kulit, 0.75), 4.0)
	a.batang(leher + Vector3(0, 0.06, 0.01), t * Vector3(0, 0.05, 0.05), [[0.0, 0.062], [0.5, 0.05], [1.0, 0.052]], 6)
	a.pakai(Adonan.Sel.KULIT, kulit, 4.0)
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.0, 0.026, 0.0, -0.074], [0.026, 0.046, 0.03, -0.086], [0.066, 0.05, 0.07, -0.076], [0.1, 0.08, 0.09, -0.088], [0.128, 0.066, 0.1, -0.064], [0.156, 0.08, 0.105, -0.09], [0.2, 0.076, 0.1, -0.076], [0.24, 0.045, 0.05, -0.03]]:
		var l: float = r[1]
		var m: float = lerpf(r[2], r[3], 0.45)
		c.append(PackedVector3Array([t * Vector3(-l * 0.7, r[0], r[2]), t * Vector3(l * 0.7, r[0], r[2]), t * Vector3(l, r[0], m), t * Vector3(l * 0.62, r[0], r[3]), t * Vector3(0, r[0], float(r[3]) - 0.012), t * Vector3(-l * 0.62, r[0], r[3]), t * Vector3(-l, r[0], m)]))
	a.sambung(c, [0.8, 1.0, 0.6, 1.1, 0.5, 1.1, 0.95, 0.7])
	# Rongga mata, hidung yang sudah hilang, dan mulut yang menganga.
	a.pakai(Adonan.Sel.POLOS, Color(0.03, 0.008, 0.01, 0), 1.0)
	for s: float in [-1.0, 1.0]:
		a.segiempat(t * Vector3(s * 0.01, 0.112, -0.09), t * Vector3(s * 0.048, 0.106, -0.082), t * Vector3(s * 0.05, 0.142, -0.08), t * Vector3(s * 0.014, 0.148, -0.092), Vector3.FORWARD)
	a.segitiga(t * Vector3(-0.013, 0.076, -0.099), t * Vector3(0.013, 0.076, -0.099), t * Vector3(0, 0.105, -0.106), Vector3.FORWARD)
	a.segiempat(t * Vector3(-0.026, 0.058, -0.097), t * Vector3(0.026, 0.058, -0.097), t * Vector3(0.02, 0.014, -0.101), t * Vector3(-0.02, 0.014, -0.101), Vector3.FORWARD)
	a.warna = Color(0.8, 0.74, 0.55, 0.06)
	for k: int in 5:
		var x: float = (float(k) - 2.0) * 0.0095
		a.segiempat(t * Vector3(x - 0.0036, 0.058, -0.1), t * Vector3(x + 0.0036, 0.058, -0.1), t * Vector3(x + 0.003, 0.046, -0.101), t * Vector3(x - 0.003, 0.046, -0.101), Vector3.FORWARD)
	# Darahnya mengalir dari mulut ke dahi, karena kepalanya di bawah.
	for r: Array in [[-0.018, 0.05, -0.036, 0.165, 0.007], [0.012, 0.055, 0.02, 0.185, 0.009], [0.034, 0.12, 0.04, 0.2, 0.006]]:
		a.warna = Noda.warna(0.15)
		var l: float = r[4]
		a.segiempat(t * Vector3(float(r[0]) - l, r[1], -0.102), t * Vector3(float(r[0]) + l, r[1], -0.102), t * Vector3(float(r[2]) + l * 0.6, r[3], -0.098), t * Vector3(float(r[2]) - l * 0.6, r[3], -0.098), Vector3.FORWARD)
	# Rambut basah.
	a.pakai(Adonan.Sel.POLOS, Color(0.075, 0.05, 0.04, 0), 1.0)
	for k: int in 13:
		var g: float = TAU * float(k) / 13.0
		var h: float = _acak(Vector3(k, benih, 51))
		var p: Vector3 = t * Vector3(cos(g) * 0.066, 0.2, 0.012 + sin(g) * 0.084)
		var q: Vector3 = t * Vector3(cos(g) * 0.045, 0.245, 0.012 + sin(g) * 0.055)
		a.batang(p, q, [[0.0, 0.008], [1.0, 0.024]], 4)
		a.batang(q, q + Vector3(0.02 * cos(g), -0.07 - 0.17 * h, 0.0), [[0.0, 0.024], [0.5, 0.016], [1.0, 0.002]], 4)


## Rel kait di kiri: jasad yang sudah dibungkus menunggu giliran naik ke teater, kaki di atas.
## Kepalanya di atas kepala pemain, jadi tidak menghalangi jalan.
func _gantungan() -> void:
	var a: Adonan = Adonan.new()
	var x: float = -5.9
	var y: float = 4.72
	a.pakai(PAPAN, KAYU_TUA, 0.9)
	a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3: return Vector3((v.x + v.y) * 1.2, v.z * 0.6, float(PAPAN))
	_blok(a, Vector3(x, y, D.PUSAT.y), Vector3(0.2, 0.22, 6.6), Basis.IDENTITY, Color(0.62, 0.56, 0.5, 0))
	a.uv_khusus = Callable()
	for z: float in [-19.4, -22.3, -25.2]:
		_rantai_lurus(a, Vector3(x, D.langit(x, z), z), Vector3(x, y + 0.1, z), 0.045)
		a.pakai(Adonan.Sel.POLOS, BESI, 1.0)
		_blok(a, Vector3(x, y, z), Vector3(0.25, 0.27, 0.1), Basis.IDENTITY, BESI)
	# Kait kosong. Yang satu masih memegang sobekan kafan.
	for i: int in 4:
		var z: float = [-20.95, -22.95, -23.45, -25.0][i]
		var turun: float = 0.35 + 0.4 * _acak(Vector3(i, 1, 31))
		var p: Vector3 = Vector3(x, y - 0.1 - turun, z)
		_rantai_lurus(a, Vector3(x, y - 0.1, z), p, 0.04)
		a.pakai(Adonan.Sel.POLOS, Color(0.36, 0.38, 0.42, 0), 1.0)
		var lalu: Vector3 = p
		for k: int in 5:
			var s: float = PI * float(k + 1) / 5.0
			var kini: Vector3 = p + Vector3(0, -0.1 - 0.13 * sin(s * 0.5) - 0.02 * float(k == 0), 0.09 * sin(s * 1.1)) + Vector3(0, 0.12 * maxf(0.0, float(k) - 2.0) * 0.5, 0.045 * maxf(0.0, float(k) - 2.0))
			_batang(a, lalu, kini, 0.016 if k < 4 else 0.012, 4, Color(0.4, 0.42, 0.46, 0), 0.002 if k == 4 else -1.0)
			lalu = kini
		if i == 1:
			a.pakai(Adonan.Sel.KAIN, KAFAN, 1.4)
			var w: Color = _wb(p, KAFAN)
			for s: Array in [[-0.09, 0.02, 0.62], [0.02, 0.1, 0.4]]:
				a.segiempat(p + Vector3(0.01, -0.2, s[0]), p + Vector3(0.01, -0.2, s[1]), p + Vector3(0.05, -0.2 - float(s[2]), float(s[1]) + 0.03), p + Vector3(0.03, -0.12 - float(s[2]), float(s[0]) + 0.02), Vector3.RIGHT, w, w, Noda.SEDANG, w.darkened(0.4))
				a.segiempat(p + Vector3(0.0, -0.2, s[0]), p + Vector3(0.0, -0.2, s[1]), p + Vector3(0.04, -0.2 - float(s[2]), float(s[1]) + 0.03), p + Vector3(0.02, -0.12 - float(s[2]), float(s[0]) + 0.02), Vector3.LEFT, w, w, Noda.SEDANG, w.darkened(0.4))
	_pasang(a)
	for i: int in 3:
		var z: float = [-20.1, -21.9, -24.3][i]
		var tali: float = [0.3, 0.72, 0.42][i]
		var s: Node3D = Node3D.new()
		s.position = Vector3(x, y - 0.1, z)
		add_child(s)
		_jasad.append(s)
		a = Adonan.new()
		a.pakai(Adonan.Sel.POLOS, TALI, 1.0)
		a.batang(Vector3.ZERO, Vector3(0, -tali - 0.05, 0), [[0.0, 0.02], [1.0, 0.02]], 4)
		var b: Basis = Basis(Vector3.RIGHT, -PI * 0.5) * Basis(Vector3.BACK, 0.08 * float(i - 1))
		a.tempel(_peti["gantung"], Transform3D(b, Vector3(0, -tali - 0.85, 0.11)), Color(0.78, 0.76, 0.66, 0))
		# Lilitan di pergelangan kaki, dan kepala yang sudah lama merembes.
		a.batang(Vector3(0, -tali - 0.02, 0), Vector3(0, -tali - 0.14, 0), [[0.0, 0.05], [0.4, 0.1], [1.0, 0.09]], 6)
		_kepala_gantung(a, Vector3(0, -tali - 1.36, 0.0), float(i))
		if i != 1:
			var luar: float = 1.0 if i == 0 else -1.0
			a.pakai(Adonan.Sel.KULIT, Color(0.72, 0.7, 0.56, 0.03), 4.0)
			var bahu: Vector3 = Vector3(luar * 0.17, -tali - 1.3, 0)
			var siku: Vector3 = Vector3(luar * 0.33, -tali - 1.6, -0.08)
			var gelang: Vector3 = Vector3(luar * 0.3, -tali - 1.88, -0.13)
			a.batang(bahu, siku, [[0.0, 0.058], [0.4, 0.052], [1.0, 0.04]], 6)
			a.batang(siku, gelang, [[0.0, 0.043], [0.3, 0.046], [1.0, 0.025]], 6)
			a.batang(gelang, gelang + Vector3(0, -0.1, -0.01), [[0.0, 0.024], [0.5, 0.044, 0.022], [1.0, 0.038, 0.018]], 5)
			for k: int in 4:
				var ruas: Vector3 = gelang + Vector3(-0.03 + 0.02 * float(k), -0.095, -0.01)
				a.batang(ruas, ruas + Vector3((float(k) - 1.5) * 0.008, -0.085 - 0.012 * float(k % 3), 0.02), [[0.0, 0.011], [1.0, 0.006]], 3)
			a.batang(gelang + Vector3(luar * -0.03, -0.03, 0), gelang + Vector3(luar * -0.065, -0.1, -0.02), [[0.0, 0.013], [1.0, 0.007]], 3)
		a.pakai(Adonan.Sel.POLOS, Noda.warna(0.2), 1.0)
		a.batang(Vector3(0, -tali - 1.74, 0), Vector3(0, -tali - 1.99 - 0.1 * float(i), 0), [[0.0, 0.03], [0.4, 0.008], [0.85, 0.018], [1.0, 0.002]], 4)
		_pasang(a, true, s)
	# Yang menetes dari ketiganya, di lantai.
	a = Adonan.new()
	for i: int in 3:
		_lilin(a, Vector3([-7.15, -7.0, -7.2][i], 0, [-23.75, -23.95, -24.1][i]), [0.13, 0.07, 0.2][i])
	for i: int in 3:
		Noda.genang(a, Vector2(x + 0.05, [-20.1, -21.9, -24.3][i]), [0.2, 0.3, 0.24][i], 0.014, Vector2(0.6, 0.8), 14.0 + float(i) * 7.0, 0.35, 1.2)
	_pasang(a, false)


# --- Jejak daging ----------------------------------------------------------------

## Pita lendir menonjol di atas permukaan. jalur: [letak, arah permukaan, setengah lebar].
func _lendir(a: Adonan, jalur: Array, benih: float, mulai: float = 0.0, rapat: Callable = Callable()) -> float:
	return Noda.alir(a, jalur, benih, 0.0, mulai, rapat)


## Bekas telapak tangan yang menyeret ke arah tarik.
func _telapak(a: Adonan, p: Vector3, n: Vector3, atas: Vector3, cermin: float, tarik: float) -> void:
	a.pakai(Adonan.Sel.POLOS, DARAH, 1.6)
	var x: Vector3 = atas.cross(n).normalized() * cermin
	var o: Vector3 = p + n * 0.016
	var w: Color = Noda.warna(0.1 + 0.4 * _acak(p))
	var g: Color = Noda.warna(1.0)
	a._tutup(PackedVector3Array([o + x * 0.045 - atas * 0.06, o + x * 0.06 + atas * 0.03, o + x * 0.03 + atas * 0.055, o - x * 0.05 + atas * 0.05, o - x * 0.06 - atas * 0.01, o - x * 0.03 - atas * 0.06]), n, w)
	for j: Array in [[-0.05, 0.1, -0.012], [-0.018, 0.125, -0.004], [0.015, 0.115, 0.004], [0.047, 0.085, 0.014]]:
		var q: Vector3 = o + x * float(j[0]) + atas * 0.05
		var r: Vector3 = q + x * float(j[2]) + atas * float(j[1])
		a.segiempat(q - x * 0.012, q + x * 0.012, r + x * 0.009, r - x * 0.009, n, w, w, w, w)
	a.segiempat(o + x * 0.05 - atas * 0.03, o + x * 0.055, o + x * 0.12 + atas * 0.055, o + x * 0.105 + atas * 0.03, n, w, w, w, w)
	if tarik > 0.0:
		a.segiempat(o - x * 0.05 - atas * 0.05, o + x * 0.045 - atas * 0.05, o + x * 0.02 - atas * (0.05 + tarik), o - x * 0.015 - atas * (0.05 + tarik * 0.8), n, w, w, g, g)


static func _arah_langit(x: float, z: float) -> Vector3:
	var e: float = 0.12
	return Vector3((D.langit(x + e, z) - D.langit(x - e, z)) / (2.0 * e), -1.0, (D.langit(x, z + e) - D.langit(x, z - e)) / (2.0 * e)).normalized()


static func _datar(jalur: Array) -> Array[Vector2]:
	var isi: Array[Vector2] = []
	for i: int in range(0, jalur.size(), 2):
		isi.append(Vector2((jalur[i][0] as Vector3).x, (jalur[i][0] as Vector3).z))
	if jalur.size() % 2 == 0:
		isi.append(Vector2((jalur[-1][0] as Vector3).x, (jalur[-1][0] as Vector3).z))
	return isi


func _jejak() -> void:
	var a: Adonan = Adonan.new()
	# Di saluran: datang dari pintu yang sama dengan pemain, menyeret diri di tengah jalan.
	var liku: Callable = func(z: float) -> float: return -0.15 + sin(z * 0.62) * 0.55 + sin(z * 1.7) * 0.12
	var jalan: Array = []
	for i: int in 31:
		var z: float = lerpf(1.35, D.UJUNG - 0.02, float(i) / 30.0)
		jalan.append(Vector2(liku.call(z), z))
	Noda.seret(a, jalan, 0.29, D.JALAN + 0.01, 2.0, 0.08)
	for i: int in 9:
		var z: float = -1.1 - 1.42 * float(i) - 0.5 * _acak(Vector3(i, 4, 4))
		var ki: bool = i % 2 == 0
		var h: float = _acak(Vector3(i, 5, 4))
		Noda.cap(a, Vector2(float(liku.call(z)) + (0.36 + 0.2 * h) * (-1.0 if ki else 1.0), z), Vector2((0.7 if ki else -0.7) * (h - 0.3), -1), D.JALAN + 0.026, ki, 1.1 + 0.3 * h, float(i) + 3.0, 0.3 + 0.7 * h, 0.1 + 0.4 * _acak(Vector3(i, 6, 4)))
	# Turun dari undakan ke lantai ruang kubah.
	var x0: float = liku.call(D.UJUNG)
	_lendir(a, [[Vector3(x0, D.JALAN + 0.005, D.UJUNG - 0.021), Vector3.FORWARD, 0.24], [Vector3(x0, 0.012, D.UJUNG - 0.021), Vector3.FORWARD, 0.28]], 2.0)
	_pasang(a, false)

	a = Adonan.new()
	# Di ruang kubah: melewati kolam cahaya, lalu ke kaki tangga.
	var lintas: Callable = func(u: float) -> Vector2: return Vector2(sin(u * 5.4) * 1.25 + sin(u * 13.0) * 0.18 + u * 1.5 + x0 * pow(1.0 - u, 4.0), lerpf(D.UJUNG - 0.02, -29.2, u))
	jalan = []
	for i: int in 32:
		jalan.append(lintas.call(float(i) / 31.0))
	jalan.append_array([Vector2(0.78, -29.75), Vector2(0.95, D.ANAK_MULAI + 0.05)])
	Noda.seret(a, jalan, 0.33, 0.014, 71.0)
	for i: int in 8:
		var u: float = 0.07 + 0.112 * float(i)
		var ki: bool = i % 2 == 0
		var h: float = _acak(Vector3(i, 5, 6))
		var p: Vector2 = lintas.call(u)
		var maju: Vector2 = ((lintas.call(u + 0.03) as Vector2) - p).normalized()
		Noda.cap(a, p + maju.orthogonal() * (0.4 + 0.2 * h) * (-1.0 if ki else 1.0), maju.rotated((0.8 if ki else -0.8) * (h - 0.3)), 0.03, ki, 1.1 + 0.3 * h, float(i) + 20.0, 0.3 + 0.7 * h, 0.05 + 0.4 * _acak(Vector3(i, 7, 6)))
	# Darah yang menetes dari lubang menggenang di tengah kolam cahaya.
	Noda.genang(a, Vector2(0.12, D.PUSAT.y + 0.1), 0.52, 0.03, Vector2(1, 0.3).normalized(), 5.0, 0.0, 1.25)
	for i: int in 13:
		var s: float = TAU * _acak(Vector3(i, 0, 9))
		Noda.genang(a, D.PUSAT + Vector2.from_angle(s) * (0.6 + 1.0 * _acak(Vector3(i, 1, 9))), 0.02 + 0.07 * pow(_acak(Vector3(i, 2, 9)), 2.0), 0.029, Vector2.from_angle(s), float(i) * 3.0, 0.5, 1.3)
	# Air cucian dari meja kanan ke lubang parit.
	_lendir(a, [[Vector3(5.95, 0.0, -16.13), Vector3.UP, 0.17], [Vector3(5.8, 0.0, -15.75), Vector3.UP, 0.15], [Vector3(5.1, 0.0, -15.4), Vector3.UP, 0.12], [Vector3(4.2, 0.0, -15.22), Vector3.UP, 0.14], [Vector3(3.3, 0.0, -15.08), Vector3.UP, 0.11], [Vector3(2.95, 0.0, -14.86), Vector3.UP, 0.1]], 41.0, 1.4)
	_pasang(a, false)

	a = Adonan.new()
	# Naik tangga: tapak dan tegaknya satu jejak yang ditekuk, tidak ada yang terputus.
	var tempuh: float = 0.0
	for i: int in D.ANAK:
		var z: float = D.ANAK_MULAI - D.ANAK_DALAM * float(i)
		var y: float = D.ANAK_NAIK * float(i)
		var x: float = 0.95 - 0.2 * float(i)
		var ke: float = z - D.ANAK_DALAM if i < D.ANAK - 1 else D.DAUN + 0.3
		var l: float = 0.25 + 0.02 * float(i)
		tempuh = _lendir(a, [[Vector3(x, y, z + 0.04), Vector3.BACK, l], [Vector3(x - 0.05, y + D.ANAK_NAIK + 0.008, z + 0.04), Vector3.BACK, l]], 63.0, tempuh)
		Noda.genang(a, Vector2(x - 0.08, lerpf(z, ke, 0.45)), 0.27 + 0.05 * float(i % 2), y + D.ANAK_NAIK + 0.006, Vector2(1, 0.1).normalized(), 17.0 + float(i) * 5.0, 0.1, 1.5)
		# Yang tumpah lewat bibir anak tangga, tidak sama panjang.
		for k: int in 4:
			var h: float = _acak(Vector3(i, k, 61))
			var tx: float = x - 0.05 + (float(k) - 1.5) * 0.17 + 0.05 * h
			var tl: float = 0.07 + 0.2 * h
			var ty: float = y + D.ANAK_NAIK + 0.006
			a.pakai(Adonan.Sel.POLOS, Color.WHITE, 1.0)
			a.segiempat(Vector3(tx - 0.035, ty, z + 0.052), Vector3(tx + 0.03, ty, z + 0.052), Vector3(tx + 0.012, ty - tl, z + 0.052), Vector3(tx - 0.01, ty - tl, z + 0.052), Vector3.BACK, Noda.warna(0.1), Noda.warna(0.1), Noda.warna(0.4), Noda.warna(0.4))
		tempuh = _lendir(a, [[Vector3(x - 0.05, y + D.ANAK_NAIK + 0.004, z + 0.05), Vector3.UP, l], [Vector3(x - 0.2 if i < D.ANAK - 1 else 0.05, y + D.ANAK_NAIK + 0.004, ke + 0.04), Vector3.UP, l + 0.02]], 63.0, tempuh)
	# Lama menunggu di depan pintu yang terkunci.
	Noda.genang(a, Vector2(0.0, D.DAUN + 0.34), 0.45, D.KELUAR.y + 0.026, Vector2(1, 0), 8.0, 0.0, 1.7)
	# Lalu berbalik, memanjat dinding di kanan tangga, dan menyusuri langit-langit ke lubang.
	Noda.seret(a, [Vector2(0.72, -29.2), Vector2(1.4, -29.32), Vector2(2.3, -29.36), Vector2(2.95, -29.45), Vector2(3.14, D.BELAKANG + 0.12)], 0.33, 0.013, 90.0)
	var kaki: float = D.BELAKANG + 0.112
	tempuh = _lendir(a, [[Vector3(3.14, 0.01, kaki), Vector3.BACK, 0.3], [Vector3(3.15, 0.285, kaki), Vector3.BACK, 0.3]], 33.0)
	tempuh = _lendir(a, [[Vector3(3.15, 0.281, kaki), Vector3.UP, 0.3], [Vector3(3.15, 0.281, D.BELAKANG), Vector3.UP, 0.3]], 33.0, tempuh)
	var naik: Array = []
	for i: int in 9:
		var u: float = float(i) / 8.0
		naik.append([Vector3(3.15 + 0.07 * sin(float(i) * 1.3), lerpf(0.281, D.langit(3.15, D.BELAKANG + 0.05), u), D.BELAKANG), Vector3.BACK, 0.29 + 0.07 * sin(float(i) * 1.7)])
	tempuh = _lendir(a, naik, 33.0, tempuh)
	for i: int in 6:
		_telapak(a, Vector3(3.15 + (0.36 if i % 2 else -0.33), 0.75 + 0.5 * float(i), D.BELAKANG + 0.004), Vector3.BACK, Vector3(0.12 * (1.0 if i % 2 else -1.0), 1, 0).normalized(), 1.0 if i % 2 else -1.0, 0.24)
	var rusuk: float = D.PUSAT.y - D.TIANG
	var atap: Callable = func(p: Vector3) -> Vector3: return Vector3(p.x, D.langit(p.x, p.z) - 0.03, p.z)
	var bawah: Callable = func(x: float) -> float: return D.lengkung(x / (D.TIANG - 0.24), D.BAHU, D.PUNCAK_TEPI - 0.2) - 0.025
	var letak: Callable = func(u: float) -> Vector2: return Vector2(3.1, D.BELAKANG + 0.05).lerp(Vector2(0.5, D.PUSAT.y - 0.95), u) + Vector2(sin(u * 7.0) * 0.28, 0)
	var untai: Array[Vector3] = []
	for bagian: Vector2 in [Vector2(D.BELAKANG + 0.05, rusuk - 0.29), Vector2(rusuk + 0.29, D.PUSAT.y - 0.98)]:
		var jalur: Array = []
		for i: int in 9:
			var z: float = lerpf(bagian.x, bagian.y, float(i) / 8.0)
			var q: Vector2 = letak.call(inverse_lerp(D.BELAKANG + 0.05, D.PUSAT.y - 0.95, z))
			var p: Vector3 = Vector3(q.x, D.langit(q.x, z), z)
			jalur.append([p, _arah_langit(q.x, z), 0.27 + 0.08 * _acak(Vector3(i, 6, 5))])
			untai.append(p)
		if bagian.x > rusuk:
			# Lewat bawah rusuk: turun di satu sisi, naik lagi di sisi lainnya.
			var x: float = (letak.call(inverse_lerp(D.BELAKANG + 0.05, D.PUSAT.y - 0.95, rusuk)) as Vector2).x
			for tekuk: Array in [[rusuk - 0.285, D.langit(x, rusuk - 0.29), rusuk - 0.285, bawah.call(x), Vector3.FORWARD], [rusuk - 0.285, bawah.call(x), rusuk + 0.285, bawah.call(x), Vector3.DOWN], [rusuk + 0.285, bawah.call(x), rusuk + 0.285, D.langit(x, rusuk + 0.29), Vector3.BACK]]:
				tempuh = _lendir(a, [[Vector3(x, tekuk[1], tekuk[0]), tekuk[4], 0.3], [Vector3(x, tekuk[3], tekuk[2]), tekuk[4], 0.3]], 33.0, tempuh)
			untai.append(Vector3(x, bawah.call(x), rusuk))
			for k: int in 9:
				var h: float = _acak(Vector3(k, 9, 5))
				var tp: Vector3 = Vector3(x + (float(k) - 4.0) * 0.075, 0, rusuk + (0.28 if k % 2 else -0.28))
				tp.y = float(bawah.call(tp.x)) + 0.05
				a.pakai(Adonan.Sel.POLOS, Noda.warna(0.15 + 0.4 * h), 2.0)
				a.batang(tp, tp + Vector3(0, -0.16 - 0.55 * h * h, 0), [[0.0, 0.036], [0.25, 0.017], [0.8, 0.008], [0.93, 0.017], [1.0, 0.002]], 4)
		tempuh = _lendir(a, jalur, 33.0, tempuh, atap)
	# Untai yang menggantung dari langit-langit.
	for i: int in range(1, untai.size(), 2):
		var p: Vector3 = untai[i] + Vector3(0.16 * sin(float(i) * 2.3), 0.02, 0)
		var l: float = 0.14 + 0.75 * pow(_acak(Vector3(i, 7, 5)), 2.0)
		a.pakai(Adonan.Sel.POLOS, Noda.warna(0.2), 2.0)
		a.batang(p, p + Vector3(0, -l, 0), [[0.0, 0.04], [0.2, 0.013], [0.8, 0.007], [0.92, 0.02], [1.0, 0.003]], 4)
	# Lendir di bibir lubang dan robekan kulit yang tertinggal di papannya.
	a.pakai(Adonan.Sel.POLOS, Noda.warna(0.0), 2.0)
	for i: int in 9:
		var s: float = -PI * 0.5 + 0.4 + (float(i) - 4.0) * 0.17
		var r: Vector3 = Vector3(cos(s) * 1.02, 6.72, D.PUSAT.y + sin(s) * 1.02)
		var l: float = 0.25 + 0.85 * pow(_acak(Vector3(i, 8, 5)), 1.6)
		a.batang(r + Vector3(0, 0.3, 0), r + Vector3(0, -l, 0), [[0.0, 0.1], [0.3, 0.05], [0.75, 0.011], [0.92, 0.026], [1.0, 0.004]], 4)
	a.pakai(Adonan.Sel.KULIT, Color(0.7, 0.36, 0.32, 0.05), 3.0)
	a.pelat(PackedVector3Array([Vector3(0.9, 6.8, -23.15), Vector3(1.05, 6.8, -22.85), Vector3(1.02, 6.2, -22.9), Vector3(0.92, 5.95, -22.97), Vector3(0.86, 6.3, -23.1)]), Vector3(0.012, 0, 0.012))
	_pasang(a, false)

	# Bekas tangan di daun pintu, ikut bergerak bersama daunnya.
	for s: int in 2:
		a = Adonan.new()
		var sisi: float = -1.0 if s == 0 else 1.0
		for q: Array in [[0.32, 1.3, 0.2, 0.5], [0.62, 0.86, -0.25, 0.3], [0.85, 1.42, 0.1, 0.7]] if s == 0 else [[0.4, 0.8, -0.15, 0.4], [0.72, 1.28, 0.2, 0.55]]:
			_telapak(a, Vector3(-sisi * (D.DAUN_LEBAR - float(q[0])), float(q[1]), 0.066), Vector3.BACK, Vector3(float(q[2]), 1, 0).normalized(), sisi, float(q[3]))
		_pasang(a, false, _daun[s])


# --- Cahaya ----------------------------------------------------------------------

func _cahaya() -> void:
	var we: WorldEnvironment = WorldEnvironment.new()
	var e: Environment = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("070c0e")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("5f8f92")
	e.ambient_light_energy = 0.95
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_light_color = Color("12282b")
	e.fog_depth_begin = 8.0
	e.fog_depth_end = 38.0
	e.fog_density = 0.7
	we.environment = e
	add_child(we)
	var utama: DirectionalLight3D = DirectionalLight3D.new()
	utama.rotation_degrees = Vector3(-72, 24, 0)
	utama.light_color = Color("a9c4bd")
	utama.light_energy = 0.5
	utama.shadow_enabled = true
	utama.shadow_bias = 0.04
	utama.shadow_normal_bias = 0.8
	utama.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	utama.directional_shadow_max_distance = 24.0
	add_child(utama)
	# Cahaya tepi yang hanya mengenai tokoh.
	for l: Array in [[Vector3(-24, 205, 0), Color("8fd8d0"), 0.75], [Vector3(-18, 20, 0), Color("ffd9a8"), 0.35]]:
		var tepi: DirectionalLight3D = DirectionalLight3D.new()
		tepi.rotation_degrees = l[0]
		tepi.light_color = l[1]
		tepi.light_energy = l[2]
		tepi.light_cull_mask = 2
		add_child(tepi)
	for l: Array in LAMPU:
		var o: OmniLight3D = OmniLight3D.new()
		o.position = l[0]
		o.light_color = l[1]
		o.light_energy = l[2]
		o.omni_range = l[3]
		o.omni_attenuation = 1.1
		add_child(o)
		_lampu.append(o)
	_buat_berkas()
	# Tetesan merah dari lubang.
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color(0.9, 0.06, 0.06, 0.4), 1.0)
	a.batang(Vector3(0, 0.09, 0), Vector3(0, -0.02, 0), [[0.0, 0.002], [0.6, 0.016], [0.85, 0.017], [1.0, 0.006]], 5)
	for i: int in 3:
		_tetes.append(_pasang(a, false))


## Kerucut cahaya merah dan halo lampu. Bahannya menambah warna, tanpa menutup apa pun.
func _buat_berkas() -> void:
	_berkas = StandardMaterial3D.new()
	_berkas.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_berkas.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_berkas.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_berkas.cull_mode = BaseMaterial3D.CULL_DISABLED
	_berkas.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_berkas.vertex_color_use_as_albedo = true
	_berkas.disable_fog = true
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var o: Vector3 = Vector3(D.PUSAT.x, 0, D.PUSAT.y)
	for lapis: Array in [[0.95, 1.95, 0.075], [0.5, 1.15, 0.07]]:
		for i: int in 10:
			var s: Vector3 = Vector3(cos(TAU * float(i) / 10.0), 0, sin(TAU * float(i) / 10.0))
			var t: Vector3 = Vector3(cos(TAU * float(i + 1) / 10.0), 0, sin(TAU * float(i + 1) / 10.0))
			var k: float = float(lapis[2]) * (0.7 + 0.6 * _acak(Vector3(i, 3, 8)))
			var w: Color = Color(1.0, 0.2, 0.12, k)
			var b: Color = Color(1.0, 0.12, 0.08, 0.0)
			var p: Array = [[o + s * float(lapis[0]) + Vector3.UP * 7.2, w], [o + t * float(lapis[0]) + Vector3.UP * 7.2, w], [o + t * float(lapis[1]) + Vector3.UP * 0.05, b], [o + s * float(lapis[1]) + Vector3.UP * 0.05, b]]
			for j: int in [0, 1, 2, 0, 2, 3]:
				st.set_color(p[j][1])
				st.add_vertex(p[j][0])
	var m: MeshInstance3D = MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = _berkas
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	# Halo: cakram bersudut yang selalu menghadap kamera, satu untuk tiap nyala api.
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r: Array in [[1.0, 0.13], [0.42, 0.22]]:
		for i: int in 10:
			st.set_color(Color(1.0, 0.62, 0.24, r[1]))
			st.add_vertex(Vector3.ZERO)
			for j: int in 2:
				var s: float = TAU * float(i + j) / 10.0
				st.set_color(Color(1.0, 0.5, 0.15, 0.0))
				st.add_vertex(Vector3(cos(s), sin(s), 0) * float(r[0]))
	var halo: MultiMesh = MultiMesh.new()
	halo.transform_format = MultiMesh.TRANSFORM_3D
	halo.mesh = st.commit()
	var api: Array[Vector3] = [Vector3(3.35, 1.75, -4.2), Vector3(-2.75, 1.9, -10.6), Vector3(-5.5, 1.25, -16.7), Vector3(-3.1, 2.35, -29.5), Vector3(7.2, 2.1, -22.6), Vector3(0, 4.35, -32.2), Vector3(5.25, 0.2, -29.1), Vector3(-7.1, 0.2, -23.9), Vector3(-2.24, 1.05, -3.9)]
	halo.instance_count = api.size()
	for i: int in api.size():
		halo.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (0.95 if i < 5 else 0.75)), api[i]))
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = halo
	var bh: StandardMaterial3D = _berkas.duplicate()
	bh.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	bh.billboard_keep_scale = true
	mi.material_override = bh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


# --- Gerak -----------------------------------------------------------------------

func perbarui(t: float) -> void:
	for i: int in _lampu.size():
		var g: float = float(LAMPU[i][4])
		var k: float = 1.0
		if g > 0.0:
			k = 1.0 + g * (0.07 * sin(t * 9.0 + float(i) * 2.1) + 0.05 * sin(t * 23.0 + float(i) * 5.3))
		_lampu[i].light_energy = float(LAMPU[i][2]) * k
	# Sesekali sesuatu melintas di atas lubang dan menutup cahayanya sekejap.
	var lewat: float = fmod(t + 6.0, 11.0)
	var redup: float = 1.0 - 0.75 * smoothstep(0.0, 0.25, lewat) * (1.0 - smoothstep(0.7, 1.15, lewat))
	_lampu[4].light_energy = float(LAMPU[4][2]) * redup
	_berkas.albedo_color = Color(1, 1, 1, redup)
	_gantung.rotation = Vector3(sin(t * 0.9) * 0.022, sin(t * 0.37) * 0.06, sin(t * 1.1 + 0.6) * 0.03)
	for i: int in _jasad.size():
		var f: float = float(i) * 1.9
		_jasad[i].rotation = Vector3(sin(t * 0.8 + f) * 0.02, sin(t * 0.23 + f) * 0.35 + float([0.0, -0.5, 3.8][i]), sin(t * 0.7 + f * 1.3) * 0.025)
	_air.mesh = _air_mesh[posmod(floori(t * 5.0), _air_mesh.size())]
	for i: int in _tetes.size():
		var u: float = fmod(t + float(i) * 0.83, 2.5)
		# Sampai di lantai tetesnya pecah melebar, lalu hilang.
		var pecah: bool = u > 1.14
		_tetes[i].visible = u < 1.26
		_tetes[i].scale = Vector3(1.0 + 26.0 * (u - 1.14), 0.12, 1.0 + 26.0 * (u - 1.14)) if pecah else Vector3.ONE
		_tetes[i].position = Vector3(0.35 - 0.3 * float(i), 0.034 if pecah else 6.5 - 4.9 * u * u, D.PUSAT.y - 0.9 + 0.75 * float(i))


func buka_pintu(u: float) -> void:
	_rantai.visible = u < 0.02
	var k: float = smoothstep(0.0, 1.0, u)
	_daun[0].rotation.y = 1.75 * k
	_daun[1].rotation.y = -1.75 * k
