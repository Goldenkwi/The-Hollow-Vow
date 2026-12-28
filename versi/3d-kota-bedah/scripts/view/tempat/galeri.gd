extends Node3D
## Galeri Pajangan. Tiap terpidana dipajang memeragakan perbuatan yang membuatnya dihukum
## mati: pencuri mayat menggali, pencuri kuda menunggang tong. Alas nomor satu kosong.
## Dagingnya masuk lewat pintu yang jebol, mencopot papan nama kesatria itu, mencoba
## tulang orang lain, lalu merembes lewat celah pintu keluar.
## Letak semua benda besar diambil dari denah tabrakan di sim/tempat/galeri.gd.
## Alpha pada warna titik berarti menyala sendiri, jadi 0 untuk benda biasa.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Noda := preload("res://versi/3d-kota-bedah/scripts/view/noda.gd")
const Tulang := preload("res://versi/3d-kota-bedah/scripts/view/tulang.gd")
const Tengkorak := preload("res://versi/3d-kota-bedah/scripts/view/tengkorak.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const G := preload("res://versi/3d-kota-bedah/scripts/sim/tempat/galeri.gd")

## Sel tekstur milik tempat ini, lihat tools/art/bedah/sel/galeri.mjs.
enum { LUKISAN = 46, LEMBAR, PLESTER, PAPAN, CAMPUR, PANEL }

const KAYU: Color = Color(0.92, 0.88, 0.84, 0.0)
## Peti kiriman dari kayu murah yang pucat, supaya tidak menyatu dengan lantainya.
const PINUS: Color = Color(1.32, 1.1, 0.78, 0.03)
const GELAP: Color = Color(0.5, 0.45, 0.44, 0.0)
const TERANG: Color = Color(1.0, 0.98, 0.94, 0.0)
const BESI: Color = Color(0.17, 0.18, 0.21, 0.0)
const KUNINGAN: Color = Color(0.62, 0.42, 0.14, 0.0)
const PERNIS: Color = Color(0.6, 0.52, 0.4, 0.0)
const LILIN: Color = Color(0.86, 0.78, 0.6, 0.22)
## Lampu pantul di dinding, satu untuk tiap pajangan yang harus terlihat dari jauh.
## [letak nyala, arah keluar dinding, jari-jari terang di plester, kuat]
const SOROT: Array = [
	[Vector3(4.2, 2.25, -3.42), Vector3(-1, 0, 0), 2.3, 0.75],
	[Vector3(4.2, 2.3, -9.45), Vector3(-1, 0, 0), 2.4, 0.85],
	[Vector3(4.2, 2.3, -14.95), Vector3(-1, 0, 0), 2.1, 0.7],
	[Vector3(-1.12, 2.75, -20.2), Vector3(0, 0, 1), 2.6, 0.9],
	[Vector3(1.12, 2.75, -20.2), Vector3(0, 0, 1), 2.6, 0.9],
	[Vector3(-5.1, 2.4, -20.2), Vector3(0, 0, 1), 2.4, 0.85],
	[Vector3(-10.75, 2.35, -11.98), Vector3(0, 0, -1), 2.4, 0.8],
	[Vector3(-16.7, 2.45, -13.85), Vector3(1, 0, 0), 2.6, 1.0],
	[Vector3(-16.7, 2.45, -18.15), Vector3(1, 0, 0), 2.6, 1.0],
]
const KARAT: Color = Color(0.3, 0.2, 0.14, 0.01)
const API: Color = Color(1.0, 0.74, 0.34, 1.0)
const LANGIT_MALAM: Color = Color(0.24, 0.4, 0.62, 0.9)
## Arah sinar bulan. Turun 1 m, maju 1,15 m di kedua sumbu.
const BULAN: Vector3 = Vector3(1.15, -1.0, -1.15)
const AMBANG: float = 2.5
const JENDELA: PackedVector2Array = [Vector2(-0.72, 2.5), Vector2(0.72, 2.5), Vector2(0.72, 4.35), Vector2(0.5, 4.75), Vector2(0.0, 4.98), Vector2(-0.5, 4.75), Vector2(-0.72, 4.35)]

var bahan: ShaderMaterial = null

var _bak: Dictionary = {}
var _tembus: Adonan = null
var _nyala: MultiMeshInstance3D = null
var _api: Array[Transform3D] = []
var _lampu: Array[Array] = []
var _daun: Array[Node3D] = []


func siapkan() -> void:
	bahan = Adonan.bahan(0.0, 1.0)
	_tembus = Adonan.new()
	_lantai()
	_dinding()
	_langit()
	_pintu_masuk()
	_pintu_keluar()
	_lemari_semua()
	_pajangan()
	_alas_kosong()
	_alas_bendera()
	_perabot()
	_lampu_dinding()
	_jejak()
	_selesai()
	_cahaya()


func perbarui(t: float) -> void:
	for l: Array in _lampu:
		var g: float = 0.9 + 0.07 * sin(t * 9.0 + float(l[2])) + 0.05 * sin(t * 23.0 + float(l[2]) * 3.0)
		(l[0] as OmniLight3D).light_energy = float(l[1]) * g
	for i: int in _api.size():
		var k: float = float(i) * 1.7
		var b: Basis = Basis(Vector3(1, 0, 0), Vector3(sin(t * 7.0 + k) * 0.12, 0.92 + 0.14 * sin(t * 11.0 + k * 2.0), cos(t * 5.0 + k) * 0.1), Vector3(0, 0, 1))
		_nyala.multimesh.set_instance_transform(i, _api[i] * Transform3D(b, Vector3.ZERO))


func buka_pintu(u: float) -> void:
	for i: int in _daun.size():
		_daun[i].rotation.y = (1.0 if i == 0 else -1.0) * smoothstep(0.0, 1.0, u) * 1.75


# --- Alat bantu -----------------------------------------------------------------

static func v3(p: Vector2, y: float = 0.0) -> Vector3:
	return Vector3(p.x, y, p.y)


static func _acak(i: float) -> float:
	return fposmod(sin(i * 12.9898 + 4.1) * 43758.5453, 1.0)


static func _kabur(x: float, z: float) -> float:
	var a: Vector2 = Vector2(floorf(x), floorf(z))
	var u: Vector2 = Vector2(smoothstep(0.0, 1.0, x - a.x), smoothstep(0.0, 1.0, z - a.y))
	var n: Callable = func(p: Vector2) -> float: return _acak(p.x * 7.0 + p.y * 131.0)
	return lerpf(lerpf(n.call(a), n.call(a + Vector2(1, 0)), u.x), lerpf(n.call(a + Vector2(0, 1)), n.call(a + Vector2.ONE), u.x), u.y)


static func _kali(w: Color, k: float) -> Color:
	return Color(w.r * k, w.g * k, w.b * k, w.a)


## Potongan sekitar 8 m, supaya tiap mesh kena paling banyak delapan lampu.
static func _potong(p: Vector3) -> int:
	if p.z > -6.4:
		return 0
	if p.z > G.BELOK:
		return 1
	if p.x > -G.TEPI_X:
		return 2
	return 3 if p.x > -11.0 else 4


## Benda memakai bayangan, dinding tidak.
func _di(p: Vector3, benda: bool = true) -> Adonan:
	var k: String = "%d%s" % [_potong(p), "b" if benda else "d"]
	if not _bak.has(k):
		_bak[k] = Adonan.new()
	return _bak[k]


## Isi alas pajangan punya mesh sendiri, supaya kena cahaya tepi seperti tokoh.
func _di_pajangan(p: Vector3) -> Adonan:
	var k: String = "%dp" % _potong(p)
	if not _bak.has(k):
		_bak[k] = Adonan.new()
	return _bak[k]


## Balok kayu. Seratnya mengikuti sisi terpanjang, dan bidang sempit selalu satu papan utuh.
func _kayu(a: Adonan, pusat: Vector3, ukuran: Vector3, w: Color = KAYU, putar: Basis = Basis.IDENTITY, kecil: float = 1.0, bawah: float = 1.0) -> void:
	var balik: Basis = putar.inverse()
	var g: int = ukuran.max_axis_index()
	var geser: float = _acak(pusat.x * 0.73 + pusat.z * 1.31 + pusat.y * 0.57)
	var papan: Vector2 = Vector2(2.0, 19.0) if geser < 0.5 else Vector2(68.0, 15.0)
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3:
		var q: Vector3 = balik * (p - pusat)
		var k: int = (balik * n).abs().max_axis_index()
		var l: int = 3 - g - k if k != g else (g + 1) % 3
		var v: float = q[g] if k != g else q[(g + 2) % 3]
		if ukuran[l] > 0.4:
			return Vector3(q[l] * 0.8 + geser, v * 0.55 + geser, PAPAN)
		return Vector3((papan.x + papan.y * clampf(q[l] / ukuran[l] + 0.5, 0.0, 1.0)) / 128.0, v * 0.55 + geser, PAPAN)
	a.warna = w
	var h: Vector3 = ukuran * 0.5
	var c: Array[PackedVector3Array] = []
	for y: float in [-1.0, 1.0]:
		var m: float = kecil if y > 0.0 else 1.0
		c.append(PackedVector3Array([pusat + putar * Vector3(-h.x * m, y * h.y, -h.z * m), pusat + putar * Vector3(h.x * m, y * h.y, -h.z * m), pusat + putar * Vector3(h.x * m, y * h.y, h.z * m), pusat + putar * Vector3(-h.x * m, y * h.y, h.z * m)]))
	a.sambung(c, [bawah, 1.0])
	a.uv_khusus = Callable()


func _besi(a: Adonan, w: Color = BESI) -> void:
	a.pakai(Adonan.Sel.POLOS, w, 1.5)


## Satu gambar datar. b.x ke kanan gambar, b.y ke atas, b.z ke arah penonton.
func _gambar(a: Adonan, pusat: Vector3, b: Basis, ukuran: Vector2, sel: int, petak: Rect2 = Rect2(0, 0, 1, 1), w: Color = Color(1, 1, 1, 0)) -> void:
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3:
		var q: Vector3 = p - pusat
		return Vector3(petak.position.x + petak.size.x * clampf(q.dot(b.x) / ukuran.x + 0.5, 0.012, 0.988), petak.position.y + petak.size.y * clampf(0.5 - q.dot(b.y) / ukuran.y, 0.012, 0.988), float(sel))
	var x: Vector3 = b.x * ukuran.x * 0.5
	var y: Vector3 = b.y * ukuran.y * 0.5
	a.segiempat(pusat - x - y, pusat + x - y, pusat + x + y, pusat - x + y, b.z, w, w, w, w)
	a.uv_khusus = Callable()


func _bingkai(a: Adonan, pusat: Vector3, b: Basis, ukuran: Vector2, tebal: float, w: Color) -> void:
	for s: float in [-1.0, 1.0]:
		_kayu(a, pusat + b.y * s * (ukuran.y + tebal) * 0.5 + b.z * 0.03, Vector3(ukuran.x + tebal * 2.0, tebal, 0.09), w, b)
		_kayu(a, pusat + b.x * s * (ukuran.x + tebal) * 0.5 + b.z * 0.03, Vector3(tebal, ukuran.y, 0.09), w, b)


## Bidang bertepi bebas pada dinding. petak dan lubang memakai (geser sepanjang dinding, tinggi).
func _bidang(a: Adonan, asal: Vector3, s: Vector3, n: Vector3, petak: Rect2, lubang: PackedVector2Array, uv: Callable, warna: Callable) -> void:
	var sudut: PackedVector2Array = PackedVector2Array([petak.position, petak.position + Vector2(petak.size.x, 0), petak.end, petak.position + Vector2(0, petak.size.y)])
	var isi: Array[PackedVector2Array] = [sudut]
	if not lubang.is_empty():
		isi = Geometry2D.clip_polygons(sudut, lubang)
	for p: PackedVector2Array in isi:
		var u: PackedInt32Array = Geometry2D.triangulate_polygon(p)
		for i: int in range(0, u.size(), 3):
			var t: Array[Vector3] = []
			var w: Array[Color] = []
			for k: int in 3:
				var q: Vector2 = p[u[i + k]]
				t.append(asal + s * q.x + Vector3(0, q.y, 0))
				w.append(warna.call(q))
			a.uv_khusus = func(v: Vector3, _m: Vector3) -> Vector3:
				var d: Vector3 = v - asal
				return uv.call(Vector2(d.dot(s), d.y))
			a.segitiga(t[0], t[1], t[2], n, w[0], w[1], w[2])
	a.uv_khusus = Callable()


## Cahaya tembus: warnanya ditambahkan ke gambar di belakangnya, untuk sinar dan kaca.
func _kaca(p: Array[Vector3], w: Array[Color]) -> void:
	_tembus.segiempat(p[0], p[1], p[2], p[3], Vector3.UP, w[0], w[1], w[2], w[3])


# --- Ruangan --------------------------------------------------------------------

## Jarak ke dinding terdekat dari dalam huruf L.
static func _ke_dinding(p: Vector2) -> float:
	var d: float = minf(G.TEPI_X - p.x, minf(p.y - G.UTARA, minf(-p.y, p.x - G.UJUNG)))
	if p.x < -G.TEPI_X:
		return minf(d, G.BELOK - p.y)
	if p.y > G.BELOK:
		return minf(d, p.x + G.TEPI_X)
	return minf(d, p.distance_to(Vector2(-G.TEPI_X, G.BELOK)))


static func _ke_kotak(p: Vector2, di: Vector2, ukuran: Vector2, hadap: float) -> float:
	var q: Vector2 = (p - di).rotated(hadap).abs() - ukuran * 0.5
	return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length()


## Bayangan lembut di kaki dinding dan di sekeliling benda berat.
func _redup_lantai(p: Vector2) -> float:
	var g: float = lerpf(0.34, 1.0, smoothstep(-0.1, 1.5, _ke_dinding(p)))
	var d: float = 9.0
	for a: Dictionary in G.ALAS:
		d = minf(d, _ke_kotak(p, a["di"], a["ukuran"], a["hadap"]))
	for l: Array in G.LEMARI:
		d = minf(d, _ke_kotak(p, l[0], Vector2(l[1], l[2]), l[4]))
	for k: Array in [G.ROBOH, G.MEJA] + G.PETI:
		d = minf(d, _ke_kotak(p, k[0], k[1], k[3]))
	d = minf(d, _ke_kotak(p, G.ALAS_KOSONG, G.ALAS_KOSONG_UKURAN, 0.0))
	d = minf(d, maxf(0.0, p.distance_to(G.BENDERA) - G.BENDERA_JARI))
	return g * lerpf(0.42, 1.0, smoothstep(-0.05, 0.6, d)) * lerpf(0.8, 1.06, _kabur(p.x * 0.7 + 31.0, p.y * 0.5 + 60.0))


func _lantai() -> void:
	var w: Callable = func(p: Vector2) -> Color:
		var k: float = _redup_lantai(p)
		return Color(minf(k, 1.0), minf(k * 0.97, 1.0), minf(k * 0.95, 1.0), 0.0)
	var titik: Dictionary = {}
	var ambil: Callable = func(p: Vector2) -> Color:
		if not titik.has(p):
			titik[p] = w.call(p)
		return titik[p]
	for i: int in 43:
		for j: int in 41:
			var p: Vector2 = Vector2(-17.0 + float(i) * 0.5, -20.5 + float(j) * 0.5)
			var barat: bool = p.x < -G.TEPI_X
			if barat and p.y >= G.BELOK:
				continue
			var a: Adonan = _di(v3(p + Vector2(0.25, 0.25)), false)
			# Di lorong kedua papannya ikut berbelok, jadi seratnya selalu menunjuk jalan.
			if barat:
				a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3: return Vector3(v.z * 0.46 + 0.13, v.x * 0.46, PAPAN)
			else:
				a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3: return Vector3(v.x * 0.46, v.z * 0.46, PAPAN)
			var q: Array[Vector2] = [p, p + Vector2(0.5, 0), p + Vector2(0.5, 0.5), p + Vector2(0, 0.5)]
			a.segiempat(v3(q[0]), v3(q[1]), v3(q[2]), v3(q[3]), Vector3.UP, ambil.call(q[0]), ambil.call(q[1]), ambil.call(q[2]), ambil.call(q[3]))
			a.uv_khusus = Callable()
	# Balok ambang di tempat kedua lantai bertemu.
	_kayu(_di(Vector3(-5, 0, -16), false), Vector3(-G.TEPI_X, 0.002, -16.0), Vector3(0.24, 0.02, 9.0), _kali(KAYU, 0.7))


## Satu ruas dinding di antara dua tiang. lubang: jendela atau pintu, dalam (geser, tinggi).
func _ruas(p: Vector2, q: Vector2, n2: Vector2, lubang: PackedVector2Array, jendela: bool) -> void:
	var n: Vector3 = v3(n2)
	var l: float = p.distance_to(q)
	var s: Vector3 = v3((q - p) / l)
	var asal: Vector3 = v3(p)
	var a: Adonan = _di(v3((p + q) * 0.5 + n2), false)
	var b: Basis = Basis(s, Vector3.UP, n) if s.cross(Vector3.UP).dot(n) > 0.0 else Basis(-s, Vector3.UP, n)
	var bebas: Array[Vector2] = [Vector2(0, l)]
	if not lubang.is_empty() and not jendela:
		var x0: float = lubang[0].x
		var x1: float = lubang[1].x
		bebas = [Vector2(0, x0), Vector2(x1, l)]
	# Papan bercat di bawah, empat bidang tiap ruas.
	var banyak: float = maxf(1.0, roundf(l / 0.74))
	var acak: float = _acak(p.x * 3.1 + p.y * 7.7)
	var kolom: int = int(banyak)
	for i: int in kolom:
		var undi: float = _acak(acak * 90.0 + float(i))
		var tona: float = 0.78 + 0.3 * undi
		var balik: bool = _acak(acak * 51.0 + float(i) * 3.0) > 0.5
		var separuh: float = 0.5 if _acak(acak * 33.0 + float(i) * 7.0) > 0.5 else 0.0
		var rona: Color = [Color(1, 1, 1), Color(1.16, 1.02, 0.8), Color(0.78, 0.94, 1.08), Color(0.94, 0.88, 0.8)][int(_acak(acak * 71.0 + float(i) * 5.0) * 3.99)]
		var copot: bool = undi > 0.87 and lubang.is_empty()
		_bidang(a, asal, s, n, Rect2(l * float(i) / banyak, 0.2, l / banyak, 1.42), lubang if not jendela else PackedVector2Array(),
			func(u: Vector2) -> Vector3:
				var e: float = clampf(u.x / l * banyak - float(i), 0.004, 0.996)
				if copot:
					return Vector3(u.x * 0.9, u.y * 0.9, Adonan.Sel.BATU)
				return Vector3((1.0 - e if balik else e) * 0.5 + separuh, 1.0 - (u.y - 0.2) / 1.42, PANEL),
			func(u: Vector2) -> Color:
				var g: float = tona * lerpf(0.42, 1.0, smoothstep(0.1, 0.9, u.y)) * lerpf(0.55, 1.0, smoothstep(0.0, 0.7, minf(u.x, l - u.x)))
				var h: float = _hangat(asal + s * u.x + Vector3(0, u.y, 0))
				if copot:
					return Color(g * 0.34 + h * 0.4, g * 0.28 + h * 0.26, g * 0.24 + h * 0.12, h * 0.2)
				return Color((g + h * 0.7) * rona.r, (g + h * 0.5) * rona.g, (g + h * 0.25) * rona.b, h * 0.3))
		if copot:
			# Papannya lepas: tinggal rangka dan satu bilah yang masih tergantung miring.
			var o: Vector3 = asal + s * l * (float(i) + 0.5) / banyak + n * 0.03
			for y: float in [0.5, 1.2]:
				_kayu(a, o + Vector3(0, y, 0), Vector3(l / banyak, 0.07, 0.04), _kali(GELAP, 0.8), b)
			_kayu(a, o + n * 0.03 + Vector3(0.0, 0.92, 0) + s * 0.1, Vector3(0.19, 1.15, 0.03), KAYU, b * Basis(Vector3.BACK, 0.16))
		elif undi < 0.1 and lubang.is_empty():
			# Papannya pernah jebol dan ditambal seadanya: dua bilah kayu mentah disilang.
			var o: Vector3 = asal + s * l * (float(i) + 0.5) / banyak + n * 0.03
			for y: float in [0.55, 0.95, 1.3]:
				_kayu(a, o + n * 0.012 + Vector3(0, y, 0), Vector3(l / banyak * 1.12, 0.17, 0.03), _kali(PINUS, 0.6 + 0.25 * _acak(y * 7.0 + acak)), b * Basis(Vector3.BACK, 0.16 * (_acak(y * 3.0 + undi * 90.0) - 0.5)))
	for e: Vector2 in bebas:
		if e.y - e.x < 0.05:
			continue
		var m: Vector3 = asal + s * (e.x + e.y) * 0.5
		_kayu(a, m + n * 0.03 + Vector3(0, 0.1, 0), Vector3(e.y - e.x, 0.2, 0.07), _kali(GELAP, 0.8), b)
		_kayu(a, m + n * 0.04 + Vector3(0, 1.66, 0), Vector3(e.y - e.x, 0.1, 0.1), KAYU, b)
		_kayu(a, m + n * 0.06 + Vector3(0, 1.73, 0), Vector3(e.y - e.x, 0.035, 0.15), TERANG, b)
	# Plester. Gelap di dekat langit-langit dan di samping tiang, bernoda di bawah jendela.
	var baris: Array[float] = [1.74, 2.4, 3.1, 3.8, 4.5, 5.2, G.TINGGI]
	var uv: Callable = func(u: Vector2) -> Vector3: return Vector3((u.x + acak * 9.0) * 0.36, (acak * 5.0 - u.y) * 0.36, PLESTER)
	var warna: Callable = func(u: Vector2) -> Color:
		var g: float = lerpf(0.28, 1.0, smoothstep(0.0, 1.9, G.TINGGI - u.y)) * lerpf(0.5, 1.0, smoothstep(0.0, 0.65, minf(u.x, l - u.x))) * lerpf(0.72, 1.0, smoothstep(1.7, 2.3, u.y))
		g *= lerpf(0.72, 1.12, _kabur(u.x * 0.9 + acak * 40.0, u.y * 0.8 + 9.0))
		if jendela and u.y < 2.55 and absf(u.x - l * 0.5) < 0.9:
			g *= 0.62
		g = minf(g, 1.0)
		var h: float = _hangat(asal + s * u.x + Vector3(0, u.y, 0))
		return Color(minf(g + h, 1.3), g * 0.985 + h * 0.66, g * 0.95 + h * 0.3, h * 0.5)
	for j: int in baris.size() - 1:
		for i: int in 4:
			_bidang(a, asal, s, n, Rect2(l * float(i) * 0.25, baris[j], l * 0.25, baris[j + 1] - baris[j]), lubang, uv, warna)
	# Plester yang rontok memperlihatkan bata, retaknya berpangkal di situ.
	if lubang.is_empty() or jendela:
		for k: int in 2:
			var h: float = _acak(acak * 17.0 + float(k) * 3.7)
			if h > 0.62:
				continue
			var di: Vector2 = Vector2(l * (0.16 if h < 0.3 else 0.84), 4.55 + h * 0.7) if k == 0 else Vector2(l * (0.2 + 0.6 * h), 1.95 + h * 0.5)
			if jendela and k == 1:
				di.x = l * (0.12 if h < 0.3 else 0.88)
			_rontok(a, asal, s, n, di, 0.3 + 0.35 * h, acak * 40.0 + float(k) * 9.0, warna)
	# Balok penutup di bawah langit-langit.
	_kayu(a, asal + s * l * 0.5 + n * 0.07 + Vector3(0, 5.36, 0), Vector3(l, 0.22, 0.16), GELAP, b)
	if jendela:
		_jendela(a, asal + s * l * 0.5, s, n)


## Satu petak plester yang rontok: bata di dalamnya, bibir plester yang tebal, dan dua
## sampai tiga retak yang menjalar dari sudutnya.
func _rontok(a: Adonan, asal: Vector3, s: Vector3, n: Vector3, c: Vector2, r: float, benih: float, warna: Callable) -> void:
	const N: int = 11
	var tepi: Array[Vector2] = []
	for i: int in N:
		var g: float = TAU * float(i) / float(N)
		tepi.append(c + Vector2(cos(g) * 1.25, sin(g) * 0.85) * r * (0.66 + 0.5 * _acak(benih + float(i) * 1.7)))
	var di: Callable = func(p: Vector2, luar: float) -> Vector3: return asal + s * p.x + Vector3(0, p.y, 0) + n * luar
	var w: Color = warna.call(c)
	a.uv_khusus = func(v: Vector3, _m: Vector3) -> Vector3: return Vector3((v - asal).dot(s) * 1.05, -v.y * 1.05, Adonan.Sel.BATU)
	var bata: Color = Color(minf(w.r * 1.9, 1.0), minf(w.g * 1.12, 1.0), minf(w.b * 0.84, 1.0), w.a * 0.6)
	for i: int in N:
		a.segitiga(di.call(c, 0.004), di.call(tepi[i], 0.004), di.call(tepi[(i + 1) % N], 0.004), n, bata, _kali(bata, 0.75), _kali(bata, 0.75))
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Color.WHITE, 1.0)
	for i: int in N:
		var p: Vector2 = tepi[i]
		var q: Vector2 = tepi[(i + 1) % N]
		# Bibir atas menjatuhkan bayangan ke bata, bibir bawahnya menangkap cahaya.
		var atas: bool = (p.y + q.y) * 0.5 > c.y
		var k: Color = Color(w.r * 0.03, w.g * 0.028, w.b * 0.03, 0) if atas else Color(w.r * 0.3, w.g * 0.3, w.b * 0.27, w.a * 0.5)
		a.segiempat(di.call(p, 0.009), di.call(q, 0.009), di.call(q.lerp(c, 0.1), 0.009), di.call(p.lerp(c, 0.1), 0.009), n, k, k, k, k)
	var hitam: Color = Color(w.r * 0.035, w.g * 0.035, w.b * 0.04, 0)
	for j: int in 2 + int(_acak(benih) * 1.99):
		var i: int = int(_acak(benih + float(j) * 5.0) * float(N))
		var p: Vector2 = tepi[i]
		var ke: Vector2 = (p - c).normalized()
		for m: int in 5:
			var q: Vector2 = p + ke.rotated((_acak(benih + float(j * 7 + m)) - 0.5) * 1.5) * r * 0.34
			if q.y > G.TINGGI - 0.7 or q.y < 1.8:
				break
			var o: Vector2 = (q - p).orthogonal().normalized() * 0.013 * (1.0 - 0.17 * float(m))
			a.segiempat(di.call(p - o, 0.006), di.call(q - o * 0.7, 0.006), di.call(q + o * 0.7, 0.006), di.call(p + o, 0.006), n, hitam, hitam, hitam, hitam)
			p = q


func _jendela(a: Adonan, tengah: Vector3, s: Vector3, n: Vector3) -> void:
	var titik: Callable = func(u: Vector2, dalam: float) -> Vector3: return tengah + s * u.x + Vector3(0, u.y, 0) - n * dalam
	var m: int = JENDELA.size()
	var pusat: Vector2 = Vector2(0, 3.7)
	for i: int in m:
		var p: Vector2 = JENDELA[i]
		var q: Vector2 = JENDELA[(i + 1) % m]
		a.pakai(PLESTER, Color(0.85, 0.88, 0.92, 0), 0.5)
		var ke: Vector2 = pusat - (p + q) * 0.5
		a.segiempat(titik.call(p, 0.0), titik.call(q, 0.0), titik.call(q, 0.36), titik.call(p, 0.36), s * ke.x + Vector3(0, ke.y, 0), _kali(a.warna, 0.7), _kali(a.warna, 0.7), a.warna, a.warna)
		# Kaca: langit malam yang lebih terang di dekat bulan.
		a.pakai(Adonan.Sel.POLOS, LANGIT_MALAM, 0.8)
		var t: Callable = func(u: Vector2) -> Color: return Color(0.17 + 0.07 * (u.y - 2.5), 0.31 + 0.1 * (u.y - 2.5), 0.52 + 0.13 * (u.y - 2.5), 0.95)
		a.segitiga(titik.call(pusat, 0.33), titik.call(p, 0.33), titik.call(q, 0.33), n, t.call(pusat), t.call(p), t.call(q))
	var b: Basis = Basis(s, Vector3.UP, n) if s.cross(Vector3.UP).dot(n) > 0.0 else Basis(-s, Vector3.UP, n)
	for x: float in [-0.24, 0.24]:
		_kayu(a, titik.call(Vector2(x, 3.68), 0.29), Vector3(0.055, 2.5, 0.07), GELAP, b)
	for y: float in [3.0, 3.5, 4.0, 4.45]:
		_kayu(a, titik.call(Vector2(0, y), 0.29), Vector3(1.44, 0.045, 0.07), GELAP, b)
	# Ambang batu yang menangkap sinar.
	a.pakai(PLESTER, Color(1, 1, 1, 0), 0.8)
	a.balok(tengah + n * 0.05 + Vector3(0, AMBANG - 0.05, 0), Vector3(1.75, 0.1, 0.2), b)


## Bidang yang hanya membuat bayangan: dinding luar berlubang jendela, dan atap.
func _cangkang(a: Adonan, p: Vector2, q: Vector2, n2: Vector2, jendela: bool) -> void:
	var l: float = p.distance_to(q)
	var s: Vector3 = v3((q - p) / l)
	var n: Vector3 = v3(n2)
	var asal: Vector3 = v3(p) - n * 0.2
	var lubang: PackedVector2Array = PackedVector2Array()
	if jendela:
		for u: Vector2 in JENDELA:
			lubang.append(u + Vector2(l * 0.5, 0))
	var uv: Callable = func(_u: Vector2) -> Vector3: return Vector3.ZERO
	var w: Callable = func(_u: Vector2) -> Color: return Color.WHITE
	for sisi: float in [-1.0, 1.0]:
		for i: int in 2:
			_bidang(a, asal, s, n * sisi, Rect2(l * 0.5 * float(i), -0.2, l * 0.5, G.TINGGI + 0.9), lubang, uv, w)
		if jendela:
			var c: Vector3 = asal + s * l * 0.5
			for x: float in [-0.24, 0.24]:
				a.segiempat(c + s * (x - 0.035) + Vector3(0, 2.4, 0), c + s * (x + 0.035) + Vector3(0, 2.4, 0), c + s * (x + 0.035) + Vector3(0, 5, 0), c + s * (x - 0.035) + Vector3(0, 5, 0), n * sisi)
			for y: float in [3.0, 3.5, 4.0, 4.45]:
				a.segiempat(c - s * 0.75 + Vector3(0, y - 0.03, 0), c + s * 0.75 + Vector3(0, y - 0.03, 0), c + s * 0.75 + Vector3(0, y + 0.03, 0), c - s * 0.75 + Vector3(0, y + 0.03, 0), n * sisi)


## Berkas sinar dari satu jendela sampai lantai.
func _berkas(tengah: Vector3, s: Vector3, kuat: float) -> void:
	var atas: Color = Color(0.3, 0.42, 0.6) * kuat
	var bawah: Color = Color(0.3, 0.42, 0.6) * kuat * 0.12
	for i: int in JENDELA.size():
		var p: Vector2 = JENDELA[i]
		var q: Vector2 = JENDELA[(i + 1) % JENDELA.size()]
		if i == 0:
			continue
		var a: Vector3 = tengah + s * p.x + Vector3(0, p.y, 0)
		var b: Vector3 = tengah + s * q.x + Vector3(0, q.y, 0)
		_kaca([a, b, b + BULAN * (b.y - 0.03), a + BULAN * (a.y - 0.03)], [atas, atas, bawah, bawah])


func _dinding() -> void:
	var b: float = G.TEPI_X
	var kulit: Adonan = Adonan.new()
	var tiang: Array = []
	for i: int in G.TIANG_Z.size() - 1:
		var z0: float = G.TIANG_Z[i]
		var z1: float = G.TIANG_Z[i + 1]
		_ruas(Vector2(b, z0), Vector2(b, z1), Vector2(-1, 0), PackedVector2Array(), false)
		if i > 0:
			tiang.append([Vector2(b, z0), Vector2(-1, 0)])
		if i < 4:
			_buka_jendela(kulit, Vector2(-b, z0), Vector2(-b, z1), Vector2(1, 0))
			if i > 0:
				tiang.append([Vector2(-b, z0), Vector2(1, 0)])
	for i: int in G.TIANG_X.size() - 1:
		var x0: float = G.TIANG_X[i]
		var x1: float = G.TIANG_X[i + 1]
		_ruas(Vector2(x0, G.UTARA), Vector2(x1, G.UTARA), Vector2(0, 1), PackedVector2Array(), false)
		if i > 0:
			tiang.append([Vector2(x0, G.UTARA), Vector2(0, 1)])
		if i > 2:
			_buka_jendela(kulit, Vector2(x0, G.BELOK), Vector2(x1, G.BELOK), Vector2(0, -1))
			if i > 3:
				tiang.append([Vector2(x0, G.BELOK), Vector2(0, -1)])
	# Dinding belakang dengan pintu masuk, dan dinding ujung dengan pintu keluar.
	_ruas(Vector2(-b, 0), Vector2(-1.4, 0), Vector2(0, -1), PackedVector2Array(), false)
	_ruas(Vector2(-1.4, 0), Vector2(1.1, 0), Vector2(0, -1), PackedVector2Array(), false)
	_ruas(Vector2(1.1, 0), Vector2(b, 0), Vector2(0, -1), _lubang(1.7, 1.8, 2.9), false)
	_ruas(Vector2(G.UJUNG, G.BELOK), Vector2(G.UJUNG, G.UTARA), Vector2(1, 0), _lubang(4.5, G.KELUAR_LEBAR, 3.5), false)
	tiang.append_array([[Vector2(-1.4, 0), Vector2(0, -1)], [Vector2(1.1, 0), Vector2(0, -1)]])
	_cangkang(kulit, Vector2(-b, 0), Vector2(b, 0), Vector2(0, -1), false)
	_cangkang(kulit, Vector2(G.UJUNG, G.BELOK), Vector2(G.UJUNG, G.UTARA), Vector2(1, 0), false)
	for s: Vector3 in [Vector3.UP, Vector3.DOWN]:
		# Atapnya hanya di atas kedua lorong. Halaman di dalam belokan terbuka ke bulan.
		kulit.segiempat(Vector3(-4.75, 6.1, 1), Vector3(5.5, 6.1, 1), Vector3(5.5, 6.1, -21.5), Vector3(-4.75, 6.1, -21.5), s)
		kulit.segiempat(Vector3(-18, 6.1, -11.25), Vector3(-4.7, 6.1, -11.25), Vector3(-4.7, 6.1, -21.5), Vector3(-18, 6.1, -21.5), s)
	var m: MeshInstance3D = MeshInstance3D.new()
	m.mesh = kulit.jadi()
	m.material_override = bahan
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(m)
	# Tiang kayu dengan penopang miring ke balok langit-langit.
	for t: Array in tiang:
		var n: Vector3 = v3(t[1])
		var p: Vector3 = v3(t[0]) + n * 0.09
		var a: Adonan = _di(p + n, false)
		var g: Basis = Basis(n.cross(Vector3.UP), Vector3.UP, -n)
		_kayu(a, p + Vector3(0, 2.7, 0), Vector3(0.27, 5.4, 0.2), KAYU, g, 1.0, 0.45)
		_kayu(a, p + Vector3(0, 0.16, 0), Vector3(0.38, 0.32, 0.3), _kali(KAYU, 0.75), g, 0.94, 0.6)
		_kayu(a, p + n * 0.42 + Vector3(0, 4.86, 0), Vector3(0.17, 1.35, 0.17), _kali(KAYU, 0.8), g * Basis(Vector3.RIGHT, -0.72))
	for t: Vector2 in [Vector2(-b, 0), Vector2(b, 0), Vector2(b, G.UTARA), Vector2(G.UJUNG, G.UTARA), Vector2(G.UJUNG, G.BELOK)]:
		_kayu(_di(v3(t) * 0.95, false), v3(t) + Vector3(0, 2.7, 0), Vector3(0.34, 5.4, 0.34), _kali(KAYU, 0.7), Basis.IDENTITY, 1.0, 0.4)
	# Tiang sudut dalam belokan, lebih besar karena memikul dua balok induk.
	var c: Vector3 = Vector3(-b, 0, G.BELOK)
	_kayu(_di(c + Vector3(1, 0, -1), false), c + Vector3(0, 2.7, 0), Vector3(0.44, 5.4, 0.44), KAYU, Basis.IDENTITY, 1.0, 0.45)
	_kayu(_di(c + Vector3(1, 0, -1), false), c + Vector3(0, 0.2, 0), Vector3(0.58, 0.4, 0.58), _kali(KAYU, 0.75), Basis.IDENTITY, 0.94, 0.6)


static func _lubang(tengah: float, lebar: float, tinggi: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(tengah - lebar * 0.5, -0.1), Vector2(tengah + lebar * 0.5, -0.1), Vector2(tengah + lebar * 0.5, tinggi), Vector2(tengah - lebar * 0.5, tinggi)])


func _buka_jendela(kulit: Adonan, p: Vector2, q: Vector2, n: Vector2) -> void:
	var lubang: PackedVector2Array = PackedVector2Array()
	for u: Vector2 in JENDELA:
		lubang.append(u + Vector2(p.distance_to(q) * 0.5, 0))
	_ruas(p, q, n, lubang, true)
	_cangkang(kulit, p, q, n, true)
	_berkas(v3((p + q) * 0.5), v3((q - p).normalized()), 0.2)


func _langit() -> void:
	# Papan langit-langit, dipecah supaya sudutnya bisa digelapkan.
	for i: int in 15:
		for j: int in 14:
			var p: Vector2 = Vector2(-17.0 + float(i) * 1.4333, -20.5 + float(j) * 1.4643)
			var q: Vector2 = p + Vector2(1.4333, 1.4643)
			if q.x < -G.TEPI_X + 0.1 and p.y > G.BELOK - 0.1:
				continue
			var a: Adonan = _di(v3((p + q) * 0.5), false)
			a.pakai(PAPAN, Color(0.5, 0.47, 0.5, 0), 0.5)
			var w: Callable = func(u: Vector2) -> Color: return _kali(a.warna, lerpf(0.45, 1.0, smoothstep(0.0, 1.8, _ke_dinding(u))) * lerpf(0.75, 1.1, _kabur(u.x + 50.0, u.y + 50.0)))
			a.segiempat(v3(p, 6), v3(Vector2(q.x, p.y), 6), v3(q, 6), v3(Vector2(p.x, q.y), 6), Vector3.DOWN, w.call(p), w.call(Vector2(q.x, p.y)), w.call(q), w.call(Vector2(p.x, q.y)))
	# Balok melintang di tiap pasang tiang, dan kasau di atasnya.
	for i: int in range(1, G.TIANG_Z.size() - 1):
		var z: float = G.TIANG_Z[i]
		_kayu(_di(Vector3(0, 0, z), false), Vector3(0, 5.47, z), Vector3(9.0, 0.36, 0.3), _kali(KAYU, 0.85))
	for i: int in range(3, G.TIANG_X.size() - 1):
		var x: float = G.TIANG_X[i]
		_kayu(_di(Vector3(x - 0.1, 0, -16), false), Vector3(x, 5.45, -16.0), Vector3(0.3 if i > 3 else 0.42, 0.36 if i > 3 else 0.46, 9.0), _kali(KAYU, 0.85))
	for k: int in 9:
		var x: float = -4.0 + float(k)
		for r: Vector2 in [Vector2(0, -6.4), Vector2(-6.4, -11.5), Vector2(-11.5, -20.5)]:
			_kayu(_di(Vector3(x, 0, (r.x + r.y) * 0.5), false), Vector3(x, 5.74, (r.x + r.y) * 0.5), Vector3(0.13, 0.18, r.x - r.y), _kali(GELAP, 0.95))
		var z: float = -20.0 + float(k)
		for r: Vector2 in [Vector2(-4.5, -11.0), Vector2(-11.0, -17.0)]:
			_kayu(_di(Vector3((r.x + r.y) * 0.5, 0, z), false), Vector3((r.x + r.y) * 0.5, 5.74, z), Vector3(r.x - r.y, 0.18, 0.13), _kali(GELAP, 0.95))


# --- Pintu ----------------------------------------------------------------------

func _papan_pintu(a: Adonan, asal: Vector3, b: Basis, lebar: float, tinggi: float, bawah: float) -> void:
	var n: int = int(roundf(lebar / 0.28))
	for i: int in n:
		var x: float = lebar * (float(i) + 0.5) / float(n)
		var y0: float = bawah * (0.6 + 0.8 * _acak(float(i) * 3.3)) if bawah > 0.0 else 0.03
		_kayu(a, asal + b * Vector3(x, (tinggi + y0) * 0.5, 0), Vector3(lebar / float(n) - 0.012, tinggi - y0, 0.07), _kali(KAYU, 0.75 + 0.2 * _acak(float(i) + asal.x)), b, 1.0, 0.6)
	_besi(a)
	for y: float in [0.34, 0.62, 0.9] if bawah <= 0.0 else [0.62, 0.9]:
		a.balok(asal + b * Vector3(lebar * 0.47, tinggi * y, 0.045), Vector3(lebar * 0.9, 0.09, 0.03), b)
		for k: int in 4:
			a.balok(asal + b * Vector3(lebar * (0.12 + 0.24 * float(k)), tinggi * y, 0.065), Vector3(0.045, 0.045, 0.03), b, 0.5)


## Pintu masuk. Panel bawahnya jebol ke dalam: dari sinilah dagingnya datang.
func _pintu_masuk() -> void:
	var a: Adonan = _di(Vector3(2.8, 0, -0.5))
	var b: Basis = Basis(Vector3.UP, PI)
	_besi(a, Color(0.012, 0.01, 0.014, 0))
	a.balok(Vector3(2.8, 1.45, 0.25), Vector3(1.9, 3.0, 0.04))
	_papan_pintu(a, Vector3(3.7, 0, 0.06), b, 0.89, 2.86, 0.0)
	_papan_pintu(a, Vector3(2.79, 0, 0.06), b, 0.89, 2.86, 0.75)
	for s: float in [-1.0, 1.0]:
		_kayu(a, Vector3(2.8 + s * 1.0, 1.5, -0.05), Vector3(0.2, 3.0, 0.22), KAYU, Basis.IDENTITY, 1.0, 0.5)
	_kayu(a, Vector3(2.8, 3.06, -0.06), Vector3(2.4, 0.26, 0.26))
	# Palang yang dipasang orang dari dalam, dan serpihan papan di lantai.
	_kayu(a, Vector3(2.75, 1.42, -0.13), Vector3(2.5, 0.17, 0.09), TERANG, Basis(Vector3.BACK, 0.07))
	for i: int in 9:
		var p: Vector3 = Vector3(2.1 + _acak(float(i)) * 1.1, 0.03, -0.35 - _acak(float(i) + 9.0) * 1.3)
		_kayu(a, p, Vector3(0.05 + 0.05 * _acak(float(i) + 3.0), 0.03, 0.2 + 0.3 * _acak(float(i) + 5.0)), TERANG, Basis(Vector3.UP, _acak(float(i) + 7.0) * 3.0) * Basis(Vector3.RIGHT, 0.1))


func _pintu_keluar() -> void:
	var a: Adonan = _di(Vector3(-16.5, 0, -16))
	var x: float = G.UJUNG
	var z: float = G.KELUAR.z
	var w: float = G.KELUAR_LEBAR * 0.5
	# Ceruk gelap di balik pintu. Lantainya menerus, dinding batunya menghilang ke hitam.
	var h: Color = Color(0.0, 0.0, 0.0, 0.0)
	a.pakai(Adonan.Sel.BATU, Color(0.5, 0.5, 0.55, 0), 0.5)
	for s: float in [-1.0, 1.0]:
		a.segiempat(Vector3(x, 0, z + w * s), Vector3(x - 2.4, 0, z + w * s), Vector3(x - 2.4, 3.5, z + w * s), Vector3(x, 3.5, z + w * s), Vector3(0, 0, -s), a.warna, h, h, a.warna)
	a.segiempat(Vector3(x, 0.0, z - w), Vector3(x - 2.4, 0.0, z - w), Vector3(x - 2.4, 0.0, z + w), Vector3(x, 0.0, z + w), Vector3.UP, a.warna, h, h, a.warna)
	a.segiempat(Vector3(x, 3.5, z - w), Vector3(x - 2.4, 3.5, z - w), Vector3(x - 2.4, 3.5, z + w), Vector3(x, 3.5, z + w), Vector3.DOWN, a.warna, h, h, a.warna)
	a.segiempat(Vector3(x - 2.4, 0, z - w), Vector3(x - 2.4, 0, z + w), Vector3(x - 2.4, 3.5, z + w), Vector3(x - 2.4, 3.5, z - w), Vector3.RIGHT, h, h, h, h)
	# Kusen besar: tiang beralas, ambang atas, dan mahkota segitiga bertengkorak.
	for s: float in [-1.0, 1.0]:
		var c: Vector3 = Vector3(x + 0.12, 0, z + s * (w + 0.22))
		_kayu(a, c + Vector3(0, 1.95, 0), Vector3(0.24, 3.4, 0.36), KAYU, Basis.IDENTITY, 0.94, 0.6)
		_kayu(a, c + Vector3(0.03, 0.2, 0), Vector3(0.36, 0.4, 0.5), _kali(KAYU, 0.8), Basis.IDENTITY, 0.94, 0.6)
		_kayu(a, c + Vector3(0.03, 3.62, 0), Vector3(0.34, 0.14, 0.5), TERANG)
	_kayu(a, Vector3(x + 0.13, 3.83, z), Vector3(0.28, 0.3, G.KELUAR_LEBAR + 0.9))
	_kayu(a, Vector3(x + 0.18, 4.02, z), Vector3(0.42, 0.09, G.KELUAR_LEBAR + 1.2), TERANG)
	for s: float in [-1.0, 1.0]:
		_kayu(a, Vector3(x + 0.17, 4.42, z + s * 1.0), Vector3(0.38, 0.12, 2.2), TERANG, Basis(Vector3.RIGHT, s * 0.36))
	a.pakai(Adonan.Sel.POLOS, Color(0.07, 0.05, 0.045, 0), 1.0)
	a.segitiga(Vector3(x + 0.04, 4.06, z - 1.95), Vector3(x + 0.04, 4.06, z + 1.95), Vector3(x + 0.04, 4.78, z), Vector3.RIGHT)
	a.tempel(Tengkorak.kepala(), Transform3D(Basis(Vector3.UP, -PI / 2.0).scaled(Vector3.ONE * 1.55), Vector3(x + 0.16, 4.16, z)), PERNIS)
	for i: int in 2:
		var s: float = -1.0 if i == 0 else 1.0
		var d: Adonan = Adonan.new()
		_daun_keluar(d, s)
		var m: MeshInstance3D = MeshInstance3D.new()
		m.mesh = d.jadi()
		m.material_override = bahan
		m.position = Vector3(x - 0.06, 0, z + s * w)
		add_child(m)
		_daun.append(m)


## Satu daun pintu keluar. Engselnya di titik nol, daunnya memanjang ke tengah ambang.
func _daun_keluar(a: Adonan, s: float) -> void:
	var l: float = G.KELUAR_LEBAR * 0.5 - 0.01
	var n: int = 5
	for i: int in n:
		_kayu(a, Vector3(0, 1.78, -s * l * (float(i) + 0.5) / float(n)), Vector3(0.08, 3.42, l / float(n) - 0.012), _kali(TERANG, 0.72 + 0.22 * _acak(float(i) + s * 5.0)), Basis.IDENTITY, 1.0, 0.6)
	_kayu(a, Vector3(0.05, 0.42, -s * l * 0.5), Vector3(0.06, 0.24, l * 0.97), KAYU)
	_kayu(a, Vector3(0.05, 3.2, -s * l * 0.5), Vector3(0.06, 0.24, l * 0.97), KAYU)
	_besi(a, Color(0.2, 0.21, 0.24, 0))
	for y: float in [0.95, 1.95, 2.85]:
		a.balok(Vector3(0.055, y, -s * l * 0.44), Vector3(0.035, 0.1, l * 0.86))
		for k: int in 4:
			a.balok(Vector3(0.08, y, -s * l * (0.1 + 0.22 * float(k))), Vector3(0.035, 0.05, 0.05))
	# Ia merembes lewat celah bawahnya, sesudah mendorong dan menggaruk daunnya.
	a.uv_khusus = Callable()
	for k: int in 7:
		var h: float = _acak(float(k) * 2.7 + s * 9.0)
		var za: float = -s * l * (0.34 + 0.1 * float(k))
		var zb: float = -s * l * (0.34 + 0.1 * float(k + 1))
		var tinggi: float = 0.12 + 0.3 * h * (float(k) + 2.0) / 8.0
		a.pakai(Adonan.Sel.POLOS, Color.WHITE, 1.0)
		a.segiempat(Vector3(0.086, 0.07, za), Vector3(0.086, 0.07, zb), Vector3(0.086, tinggi * 0.8, zb), Vector3(0.086, tinggi, lerpf(za, zb, 0.3)), Vector3.RIGHT, Noda.warna(0.0), Noda.warna(0.0), Noda.warna(0.7), Noda.warna(0.9))
	for g: Array in [[1.55, 0.62, 0.95], [1.05, 0.8, 1.1], [0.72, 0.5, 0.9]]:
		_telapak(a, Vector3(0.048 if float(g[0]) > 1.1 else 0.05, g[0], -s * l * (float(g[1]) + 0.05 * s)), Basis(Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, -1, 0)), g[2], s, float(g[0]) * 7.0 + s)
	# Gelang pintu.
	var p: Vector3 = Vector3(0.1, 1.32, -s * (l - 0.16))
	_besi(a, KUNINGAN)
	for k: int in 6:
		var u: float = TAU * float(k) / 6.0
		var v: float = TAU * float(k + 1) / 6.0
		a.batang(p + Vector3(0, cos(u), sin(u)) * 0.1, p + Vector3(0, cos(v), sin(v)) * 0.1, [[0.0, 0.016], [1.0, 0.016]], 4)


# --- Lemari kaca ------------------------------------------------------------------

## Tengkorak kecil untuk rak: wajahnya gambar, tempurungnya enam sisi.
func _tengkorak(a: Adonan, t: Transform3D, w: Color) -> void:
	var c: Array[PackedVector3Array] = []
	for r: Array in [[0.0, 0.034, -0.062, 0.0], [0.045, 0.052, -0.078, 0.03], [0.1, 0.064, -0.078, 0.082], [0.15, 0.062, -0.07, 0.092], [0.188, 0.036, -0.03, 0.055]]:
		var x: float = r[1]
		var y: float = r[0]
		c.append(PackedVector3Array([t * Vector3(-x * 0.72, y, r[2]), t * Vector3(x * 0.72, y, r[2]), t * Vector3(x, y, lerpf(r[2], r[3], 0.4)), t * Vector3(x * 0.6, y, r[3]), t * Vector3(-x * 0.6, y, r[3]), t * Vector3(-x, y, lerpf(r[2], r[3], 0.4))]))
	var balik: Transform3D = t.affine_inverse()
	a.warna = w
	a.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3:
		var q: Vector3 = balik * p
		if (balik.basis * n).normalized().z < -0.72:
			return Vector3(0.5 + q.x / 0.125, clampf(0.96 - q.y / 0.2, 0.02, 0.98), float(Adonan.Sel.MUKA))
		return Vector3(q.x * 4.0 + q.z * 3.0, q.y * 4.0, float(Adonan.Sel.TULANG))
	a.sambung(c, [0.6, 0.9, 1.0, 1.0, 0.95])
	a.uv_khusus = Callable()


func _tulang(a: Adonan, dari: Vector3, ke: Vector3, r: float, w: Color) -> void:
	a.pakai(Adonan.Sel.TULANG, w, 3.0)
	a.batang(dari, ke, [[0.0, r * 1.3], [0.07, r * 1.75], [0.2, r * 0.9], [0.8, r * 0.9], [0.93, r * 1.75], [1.0, r * 1.2]], 4, [0.8, 1.0, 0.85, 0.85, 1.0, 0.8])


## Isi satu rak. jenis 0 tengkorak, 1 tumpukan tulang panjang, 2 tangan berdiri, 3 rusuk.
func _isi_rak(a: Adonan, t: Transform3D, lebar: float, jenis: int, benih: float) -> void:
	var w: Color = PERNIS
	match jenis:
		0:
			for k: int in 5:
				# Selalu ada satu yang hilang: sudah dicoba oleh dagingnya.
				if k == int(benih) % 5:
					continue
				var h: float = _acak(benih + float(k) * 3.0)
				_tengkorak(a, t * Transform3D(Basis(Vector3.UP, (h - 0.5) * 0.9).scaled(Vector3.ONE * (1.0 + h * 0.16)), Vector3(lebar * (float(k) - 2.0) * 0.195, 0.0, 0.02)), _kali(w, 0.85 + h * 0.4))
		1:
			for k: int in 7:
				var y: float = 0.045 + 0.075 * float(0 if k < 4 else (1 if k < 6 else 2))
				var z: float = [-0.13, -0.045, 0.045, 0.13, -0.085, 0.01, -0.04][k]
				var h: float = _acak(benih + float(k))
				_tulang(a, t * Vector3(-lebar * 0.32 + h * 0.12, y, z), t * Vector3(lebar * 0.2 + h * 0.2, y, z + (h - 0.5) * 0.05), 0.02 + 0.007 * h, _kali(w, 0.8 + 0.4 * h))
			_tengkorak(a, t * Transform3D(Basis(Vector3.UP, 0.5), Vector3(lebar * 0.4, 0, 0)), w)
		2:
			for k: int in 4:
				var h: float = _acak(benih + float(k) * 5.0)
				var p: Vector3 = Vector3(lebar * (float(k) - 1.5) * 0.24, 0, 0)
				_kayu(a, t * (p + Vector3(0, 0.03, 0)), Vector3(0.14, 0.06, 0.14), GELAP, t.basis)
				_tulang(a, t * (p + Vector3(0, 0.05, 0)), t * (p + Vector3(0, 0.22, 0)), 0.016, w)
				a.tempel(_potongan["tangan_ki"], t * Transform3D(Basis(Vector3.UP, h * 2.0) * Basis(Vector3.RIGHT, PI), p + Vector3(0, 0.2, 0)), _kali(w, 0.9 + h * 0.3))
		3:
			for k: int in 6:
				var x: float = lebar * (float(k) - 2.5) * 0.15
				a.pakai(Adonan.Sel.TULANG, _kali(w, 0.8 + 0.4 * _acak(benih + float(k))), 3.0)
				var c: Array[PackedVector3Array] = []
				for i: int in 5:
					var u: float = PI * (0.08 + 0.21 * float(i))
					c.append(Adonan.cincin(t * Vector3(x + 0.02 * float(i), 0.02 + sin(u) * 0.24, cos(u) * 0.14), t.basis * Vector3(0, cos(u), -sin(u)), 0.014, 0.01, 4, t.basis.x))
				a.sambung(c)


## Lemari kaca berdiri dengan muka ke -Z. pecah: kacanya hilang dan isinya tinggal sedikit.
func _lemari(t: Transform3D, lebar: float, dalam: float, tinggi: float, isi: Array, pecah: bool = false) -> void:
	var a: Adonan = _di(t.origin)
	var b: Basis = t.basis
	var x: float = lebar * 0.5
	var z: float = dalam * 0.5
	_kayu(a, t * Vector3(0, 0.05, 0), Vector3(lebar, 0.1, dalam), _kali(GELAP, 0.7), b)
	_kayu(a, t * Vector3(0, 0.32, 0.01), Vector3(lebar - 0.06, 0.46, dalam - 0.06), _kali(KAYU, 0.8), b, 1.0, 0.6)
	_kayu(a, t * Vector3(0, 0.57, 0), Vector3(lebar, 0.05, dalam), KAYU, b)
	for s: float in [-1.0, 1.0]:
		# Muka laci dengan tarikan kuningan.
		_kayu(a, t * Vector3(s * x * 0.48, 0.32, -z + 0.025), Vector3(lebar * 0.42, 0.34, 0.03), KAYU, b)
		_besi(a, KUNINGAN)
		a.balok(t * Vector3(s * x * 0.48, 0.34, -z - 0.005), Vector3(0.13, 0.03, 0.04), b)
		_kayu(a, t * Vector3(s * (x - 0.035), 1.35, 0), Vector3(0.07, 1.52, dalam - 0.02), KAYU, b, 1.0, 0.75)
	if pecah:
		_punggung_jebol(a, t, lebar, z)
	else:
		_kayu(a, t * Vector3(0, 1.35, z - 0.03), Vector3(lebar - 0.1, 1.52, 0.04), _kali(GELAP, 0.5), b)
	_kayu(a, t * Vector3(0, tinggi - 0.14, 0), Vector3(lebar, 0.14, dalam), KAYU, b)
	_kayu(a, t * Vector3(0, tinggi - 0.035, -0.02), Vector3(lebar + 0.12, 0.07, dalam + 0.1), TERANG, b)
	_kayu(a, t * Vector3(0, 1.35, -z + 0.025), Vector3(0.055, 1.52, 0.05), KAYU, b)
	for i: int in 3:
		var y: float = 0.6 + 0.5 * float(i)
		if i > 0:
			_kayu(a, t * Vector3(0, y - 0.015, 0.01), Vector3(lebar - 0.12, 0.03, dalam - 0.1), _kali(KAYU, 0.85), b)
		if i < isi.size() and int(isi[i]) >= 0:
			_isi_rak(a, t * Transform3D(Basis.IDENTITY, Vector3(0, y, 0.03)), lebar - 0.14, isi[i], float(i) * 7.0 + absf(t.origin.x * 3.0 + t.origin.z * 5.0))
	if pecah:
		return
	# Kaca: selapis tipis dengan dua pantulan miring.
	for s: float in [-1.0, 1.0]:
		var o: Vector3 = Vector3(s * x * 0.5, 1.35, -z + 0.012)
		var u: float = x * 0.5 - 0.06
		var pudar: Color = Color(0.02, 0.028, 0.036)
		_kaca([t * (o + Vector3(-u, -0.74, 0)), t * (o + Vector3(u, -0.74, 0)), t * (o + Vector3(u, 0.74, 0)), t * (o + Vector3(-u, 0.74, 0))], [pudar, pudar, pudar * 2.0, pudar * 2.0])
		for k: int in 2:
			var g: float = -0.25 + 0.3 * float(k)
			var l: float = 0.13 - 0.07 * float(k)
			var c: Color = Color(0.1, 0.14, 0.19)
			_kaca([t * (o + Vector3(g - 0.12, -0.74, -0.002)), t * (o + Vector3(g - 0.12 + l, -0.74, -0.002)), t * (o + Vector3(g + 0.2 + l, 0.74, -0.002)), t * (o + Vector3(g + 0.2, 0.74, -0.002))], [c * 0.25, c * 0.25, c, c])


## Punggung lemari yang roboh menghadap ke atas. Dagingnya masuk lewat sini, dari belakang.
func _punggung_jebol(a: Adonan, t: Transform3D, lebar: float, z: float) -> void:
	var b: Basis = t.basis
	_besi(a, Color(0.035, 0.026, 0.026, 0))
	a.balok(t * Vector3(0, 1.35, z - 0.42), Vector3(lebar - 0.12, 1.5, 0.02), b)
	var n: int = 7
	var w: float = (lebar - 0.12) / float(n)
	for i: int in n:
		var x: float = -(lebar - 0.12) * 0.5 + w * (float(i) + 0.5)
		var h: float = _acak(float(i) * 3.1 + 7.0)
		var c: Color = _kali(KAYU, 0.8 + 0.3 * h)
		if i == 3 or i == 4:
			# Papan yang patah: sisa atas dan bawah, ujungnya terungkit ke luar.
			var l: float = 0.3 + 0.25 * h
			_kayu(a, t * Vector3(x, 0.6 + l * 0.5, z - 0.03), Vector3(w - 0.02, l, 0.075), c, b * Basis(Vector3.RIGHT, 0.16 + 0.2 * h))
			_kayu(a, t * Vector3(x, 2.1 - l * 0.35, z - 0.03), Vector3(w - 0.02, l * 0.7, 0.075), c, b * Basis(Vector3.RIGHT, -0.2))
			# Serpih patahannya: kayu mentah yang pucat, mencuat ke atas.
			a.pakai(Adonan.Sel.POLOS, Color(0.78, 0.56, 0.32, 0.05), 1.0)
			for m: int in 5:
				var r: float = _acak(float(m) * 2.3 + float(i) * 5.0)
				var kx: float = x + (float(m) - 2.0) * w * 0.19
				var y0: float = 0.6 + l * 0.97
				a.segitiga(t * Vector3(kx - w * 0.1, y0, z + 0.05), t * Vector3(kx + w * 0.1, y0, z + 0.05), t * Vector3(kx + (r - 0.5) * 0.04, y0 + 0.07 + 0.14 * r, z + 0.09), b * Vector3(0, 0, 1))
				var y1: float = 2.1 - l * 0.69
				a.segitiga(t * Vector3(kx - w * 0.1, y1, z + 0.02), t * Vector3(kx + w * 0.1, y1, z + 0.02), t * Vector3(kx + (r - 0.5) * 0.04, y1 - 0.06 - 0.12 * r, z + 0.05), b * Vector3(0, 0, 1))
			continue
		# Tepi lubangnya kena cahaya, jadi tebal papannya terbaca.
		if i == 2 or i == 5:
			a.pakai(Adonan.Sel.POLOS, Color(0.5, 0.36, 0.22, 0.03), 1.0)
			a.balok(t * Vector3(x + (w * 0.5 - 0.006) * (1.0 if i == 2 else -1.0), 1.35, z - 0.03), Vector3(0.012, 1.3, 0.07), b)
		_kayu(a, t * Vector3(x, 1.35, z - 0.035 + 0.012 * h), Vector3(w - 0.018, 1.52, 0.075), c, b)
	for y: float in [0.72, 1.98]:
		_kayu(a, t * Vector3(0, y, z + 0.0), Vector3(lebar - 0.02, 0.13, 0.045), KAYU, b)
	for s: float in [-1.0, 1.0]:
		_kayu(a, t * Vector3(s * (lebar * 0.5 - 0.05), 1.35, z - 0.005), Vector3(0.1, 1.6, 0.05), TERANG, b)
	# Yang tidak jadi ia bawa: tulang rusuk dan tengkorak, tersangkut di lubangnya.
	for k: int in 5:
		var h: float = _acak(float(k) + 11.0)
		_tulang(a, t * Vector3(-0.2 + 0.1 * float(k), 1.05 + 0.3 * h, z - 0.3), t * Vector3(-0.1 + 0.12 * float(k) * h, 1.5 + 0.2 * h, z - 0.1 + 0.12 * h), 0.02, PERNIS)
	_tengkorak(a, t * Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.BACK, 0.5), Vector3(0.05, 1.52, z - 0.16)), Color(0.72, 0.62, 0.48, 0.08))


func _lemari_semua() -> void:
	var isi: Array = [[1, 0, 2], [3, 0, 1], [0, 2, 0], [1, 3, 0]]
	for i: int in G.LEMARI.size():
		var l: Array = G.LEMARI[i]
		_lemari(Transform3D(Basis(Vector3.UP, float(l[4])), v3(l[0])), l[1], l[2], l[3], isi[i % isi.size()])
	# Yang satu ini roboh ke depan. Kacanya di bawah, isinya tumpah.
	var r: Array = G.ROBOH
	var b: Basis = Basis(Vector3.UP, float(r[3])) * Basis(Vector3.RIGHT, -PI / 2.0)
	var di: Vector3 = v3(r[0], 0.31)
	_lemari(Transform3D(b, di - b * Vector3(0, 1.15, 0)), 2.1, 0.62, 2.3, [1, -1, -1], true)
	var a: Adonan = _di(di)
	for k: int in 14:
		var h: float = _acak(float(k) + 40.0)
		var p: Vector3 = di + Basis(Vector3.UP, float(r[3])) * Vector3((h - 0.5) * 3.0, 0, -1.1 - _acak(float(k) + 60.0) * 1.0)
		p.y = 0.03
		var arah: Vector3 = Vector3(cos(h * 40.0), 0, sin(h * 40.0))
		if k % 5 == 0:
			_tengkorak(a, Transform3D(Basis(Vector3.UP, h * 6.0) * Basis(Vector3.BACK, 1.2 * (h - 0.5)), Vector3(p.x, 0.0, p.z)), PERNIS)
		else:
			_tulang(a, p, p + arah * (0.22 + 0.2 * h), 0.016 + 0.008 * h, _kali(PERNIS, 0.9 + 0.3 * h))
	# Pecahan kaca memantulkan bulan.
	# Sedikit dan besar-besar: tiap keping punya tebal yang menangkap cahaya.
	for k: int in 13:
		var p: Vector3 = di + Basis(Vector3.UP, float(r[3])) * Vector3((_acak(float(k) + 0.3) - 0.5) * 3.2, 0, -0.9 - _acak(float(k) + 0.7) * 1.5)
		var g: float = _acak(float(k)) * 6.0
		var u: float = 0.12 + 0.2 * _acak(float(k) + 2.0)
		p.y = 0.014
		var ka: Vector3 = p + Vector3(cos(g) * u, 0.004, sin(g) * u)
		var kb: Vector3 = p + Vector3(cos(g + 0.55) * u * 1.7, 0.03, sin(g + 0.55) * u * 1.7)
		a.pakai(Adonan.Sel.POLOS, Color(0.17, 0.22, 0.26, 0.06), 2.0)
		a.segitiga(p, ka, kb, Vector3.UP)
		a.pakai(Adonan.Sel.POLOS, Color(0.62, 0.74, 0.82, 0.3), 2.0)
		var tebal: Vector3 = Vector3(0, 0.012, 0)
		a.segiempat(ka, kb, kb + tebal, ka + tebal, Vector3(cos(g + 0.2), 0.6, sin(g + 0.2)))
		a.segitiga(p + tebal * 0.4, p + (ka - p) * 0.16 + tebal * 0.4, kb + tebal * 0.4, Vector3.UP)


# --- Pajangan ---------------------------------------------------------------------

## Dipakai lemari dan pajangan, jadi sudah dibuat sejak awal.
var _potongan: Dictionary = Tulang.buat()


## Alas kayu berpelipit. Muka depannya, tempat papan nama, menghadap -Z sebelum diputar.
func _alas(di: Vector2, ukuran: Vector2, tinggi: float, hadap: float, papan: int) -> Transform3D:
	var t: Transform3D = Transform3D(Basis(Vector3.UP, hadap), v3(di))
	var a: Adonan = _di(t.origin)
	_kayu(a, t * Vector3(0, 0.05, 0), Vector3(ukuran.x + 0.08, 0.1, ukuran.y + 0.08), _kali(GELAP, 0.8), t.basis, 1.0, 0.6)
	_kayu(a, t * Vector3(0, tinggi * 0.5, 0), Vector3(ukuran.x - 0.08, tinggi, ukuran.y - 0.08), _kali(KAYU, 0.8), t.basis, 1.0, 0.55)
	_kayu(a, t * Vector3(0, tinggi - 0.04, 0), Vector3(ukuran.x + 0.04, 0.08, ukuran.y + 0.04), KAYU, t.basis)
	# Pelipit terang di tepi yang bisa dipijak.
	for s: Array in [[Vector3(0, tinggi - 0.005, -ukuran.y * 0.5 - 0.015), Vector3(ukuran.x + 0.07, 0.03, 0.03)], [Vector3(-ukuran.x * 0.5 - 0.015, tinggi - 0.005, 0), Vector3(0.03, 0.03, ukuran.y + 0.04)], [Vector3(ukuran.x * 0.5 + 0.015, tinggi - 0.005, 0), Vector3(0.03, 0.03, ukuran.y + 0.04)]]:
		a.pakai(Adonan.Sel.POLOS, Color(0.5, 0.36, 0.23, 0), 1.0)
		a.balok(t * (s[0] as Vector3), s[1], t.basis)
	if papan >= 0:
		_papan_nama(a, t * Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.12), Vector3(0, tinggi * 0.52, -ukuran.y * 0.5 - 0.005)), papan)
	return t * Transform3D(Basis.IDENTITY, Vector3(0, tinggi, 0))


## Papan kuningan 44 x 22 cm. t.basis.z menghadap penonton.
func _papan_nama(a: Adonan, t: Transform3D, nomor: int, besar: float = 1.0) -> void:
	_besi(a, KUNINGAN)
	a.balok(t * Vector3(0, 0, -0.008), Vector3(0.46, 0.24, 0.016) * besar, t.basis)
	_gambar(a, t * Vector3(0, 0, 0.003), t.basis, Vector2(0.44, 0.22) * besar, CAMPUR, Rect2(0.5 * float(nomor % 2), 0.25 * float(nomor / 2), 0.5, 0.25))


func _pajangan() -> void:
	var r: Rangka = Rangka.new()
	add_child(r)
	r.siapkan(_potongan, Tulang.UKURAN)
	var nomor: int = 0
	for a: Dictionary in G.ALAS:
		var t: Transform3D = _alas(a["di"], a["ukuran"], a["tinggi"], a["hadap"], nomor % 3)
		nomor += 1
		call("_isi_" + String(a["id"]), _di_pajangan(t.origin), t, r)
	r.queue_free()


func _beku(a: Adonan, t: Transform3D, r: Rangka, pose: Dictionary, terang: float = 1.0) -> void:
	r.pasang(Rangka.tulis(pose))
	a.tempel(r.bekukan(Color(minf(0.8 * terang, 1.0), minf(0.65 * terang, 1.0), 0.42 * terang, 0.17), ["pedang"]), t)


## Tiang besi penyangga di belakang punggung, dengan gelang di pinggang.
func _tiang(a: Adonan, t: Transform3D, tinggi: float, z: float) -> void:
	_besi(a)
	a.batang(t * Vector3(0, 0, z), t * Vector3(0, tinggi, z), [[0.0, 0.05], [0.03, 0.02], [1.0, 0.016]], 5)
	a.batang(t * Vector3(0, tinggi - 0.02, z), t * Vector3(0, tinggi, z - 0.12), [[0.0, 0.016], [1.0, 0.012]], 4)


## Berlutut berdoa, padahal lilin di depannya sudah lama mati.
func _isi_doa(a: Adonan, t: Transform3D, r: Rangka) -> void:
	_beku(a, t * Transform3D(Basis.IDENTITY, Vector3(0, 0.07, 0.3)), r, {"pinggul": Vector3(0, -0.42, 0), "badan": Vector3(14, 0, 0), "kepala": Vector3(26, 0, 6), "lain": Vector3(0, 0.12, 0),
		"ka": Vector3(-0.16, -0.12, 0.3), "ki": Vector3(0.16, -0.12, 0.3), "bilah": Vector3(0, 1, 0.5), "kaki_ka": Vector3(0.1, 0.08, -0.46), "kaki_ki": Vector3(-0.1, 0.08, -0.46), "telapak": Vector3(60, 60, 0)})
	a.pakai(Adonan.Sel.TIRAI, Color(0.9, 0.8, 0.8, 0), 1.6)
	a.balok(t * Vector3(0, 0.04, 0.42), Vector3(0.62, 0.08, 0.78), t.basis, 0.9)
	_tiang(a, t * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.62)), 0.75, 0.0)
	_kayu(a, t * Vector3(0, 0.3, -0.5), Vector3(0.7, 0.6, 0.1), _kali(KAYU, 0.8), t.basis, 1.0, 0.6)
	_kayu(a, t * Vector3(0, 0.62, -0.46), Vector3(0.8, 0.05, 0.3), KAYU, t.basis * Basis(Vector3.RIGHT, -0.2))
	_lilin(a, t * Vector3(0.28, 0.64, -0.47), 0.1, false)
	_lilin(a, t * Vector3(-0.27, 0.64, -0.47), 0.05, false)


## Duduk membaca buku yang halamannya gambar tengkorak.
func _isi_baca(a: Adonan, t: Transform3D, r: Rangka) -> void:
	_beku(a, t * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.22)), r, {"pinggul": Vector3(0, -0.4, 0), "pinggul_r": Vector3(-6, 0, 0), "badan": Vector3(16, 0, 0), "kepala": Vector3(20, 6, 0),
		"ka": Vector3(-0.05, -0.27, 0.32), "ki": Vector3(0.05, -0.27, 0.32), "bilah": Vector3(0, 0.6, 1), "kaki_ka": Vector3(0.02, 0.42, 0.52), "kaki_ki": Vector3(-0.12, 0.075, 0.4), "telapak": Vector3(-20, 0, 0)})
	var ka: Vector3 = t * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.22)) * (r.bagian["tangan_ka"] as Node3D).position
	var ki: Vector3 = t * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.22)) * (r.bagian["tangan_ki"] as Node3D).position
	var m: Vector3 = (ka + ki) * 0.5 + t.basis * Vector3(0, 0.02, -0.1)
	var b: Basis = t.basis * Basis(Vector3.RIGHT, -1.05)
	_besi(a, Color(0.2, 0.05, 0.05, 0))
	a.balok(m - b.z * 0.02, Vector3(0.44, 0.31, 0.03), b)
	_gambar(a, m + b.z * 0.002, b, Vector2(0.41, 0.29), CAMPUR, Rect2(0, 0.5, 0.5, 0.5))
	# Kursi.
	_kayu(a, t * Vector3(0, 0.42, 0.24), Vector3(0.52, 0.06, 0.48), KAYU, t.basis)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_kayu(a, t * Vector3(s.x * 0.23, 0.2 if s.y < 0.0 else 0.6, 0.24 + s.y * 0.21), Vector3(0.055, 0.4 if s.y < 0.0 else 1.2, 0.055), _kali(KAYU, 0.8), t.basis)
	for y: float in [0.74, 0.95, 1.14]:
		_kayu(a, t * Vector3(0, y, 0.45), Vector3(0.44, 0.08, 0.03), KAYU, t.basis)
	# Buku-buku yang sudah ia habiskan.
	for k: int in 4:
		_besi(a, [Color(0.16, 0.05, 0.04, 0), Color(0.06, 0.09, 0.07, 0), Color(0.14, 0.1, 0.05, 0), Color(0.05, 0.06, 0.1, 0)][k])
		a.balok(t * Vector3(0.45, 0.035 + 0.07 * float(k), -0.42), Vector3(0.24, 0.065, 0.32), t.basis * Basis(Vector3.UP, 0.25 * float(k) - 0.3))


## Pencuri mayat, dipajang menggali seumur mati.
func _isi_gali(a: Adonan, t: Transform3D, r: Rangka) -> void:
	var g: Transform3D = t * Transform3D(Basis(Vector3.UP, 0.35), Vector3(0.05, 0, 0.4))
	_beku(a, g, r, {"pinggul": Vector3(0, -0.12, -0.05), "pinggul_r": Vector3(16, 12, 0), "badan": Vector3(26, -8, 0), "kepala": Vector3(-4, 10, 0), "lain": Vector3(1, 0.2, 0),
		"ka": Vector3(-0.05, -0.3, 0.34), "bilah": Vector3(-0.12, -1, 0.35), "kaki_ka": Vector3(0.14, 0.26, 0.36), "kaki_ki": Vector3(-0.15, 0.075, -0.18), "telapak": Vector3(10, 0, 0)})
	var s: Transform3D = g * (r.bagian["pedang"] as Node3D).transform
	_kayu(a, s * Vector3(0, -0.06, 0), Vector3(0.034, 0.98, 0.034), TERANG, s.basis)
	_kayu(a, s * Vector3(0, 0.44, 0), Vector3(0.034, 0.034, 0.17), TERANG, s.basis)
	_besi(a, Color(0.26, 0.26, 0.28, 0))
	a.sambung([PackedVector3Array([s * Vector3(-0.012, -0.5, -0.1), s * Vector3(0.012, -0.5, -0.1), s * Vector3(0.012, -0.5, 0.1), s * Vector3(-0.012, -0.5, 0.1)]), PackedVector3Array([s * Vector3(-0.008, -0.68, -0.1), s * Vector3(0.008, -0.68, -0.1), s * Vector3(0.008, -0.68, 0.1), s * Vector3(-0.008, -0.68, 0.1)]), PackedVector3Array([s * Vector3(-0.003, -0.8, -0.03), s * Vector3(0.003, -0.8, -0.03), s * Vector3(0.003, -0.8, 0.03), s * Vector3(-0.003, -0.8, 0.03)])])
	# Gundukan tanah dan sudut peti yang mulai kelihatan.
	a.pakai(PLESTER, Color(0.42, 0.3, 0.22, 0), 1.2)
	_gundukan(a, t * Vector3(-0.12, 0, -0.42), Vector2(0.52, 0.36), 0.2, 3.0)
	_gundukan(a, t * Vector3(0.5, 0, -0.1), Vector2(0.24, 0.42), 0.26, 8.0)
	_kayu(a, t * Vector3(-0.3, 0.14, -0.5), Vector3(0.34, 0.26, 0.5), TERANG, t.basis * Basis(Vector3.BACK, 0.3) * Basis(Vector3.UP, 0.3))
	_tiang(a, g, 0.86, 0.24)


func _gundukan(a: Adonan, p: Vector3, u: Vector2, tinggi: float, benih: float) -> void:
	var c: Array[PackedVector3Array] = []
	for k: int in 3:
		var s: PackedVector3Array = PackedVector3Array()
		for i: int in 8:
			var g: float = TAU * float(i) / 8.0
			var j: float = [1.0, 0.62, 0.15][k] * (0.8 + 0.4 * _acak(benih + float(i) + float(k) * 11.0))
			s.append(p + Vector3(cos(g) * u.x * j, tinggi * [0.0, 0.7, 1.0][k], sin(g) * u.y * j))
		c.append(s)
	a.sambung(c, [0.6, 0.9, 1.1], true)


## Pencuri kuda. Kudanya diganti tong, kepalanya tengkorak kuda yang diikat tali.
func _isi_tong(a: Adonan, t: Transform3D, r: Rangka) -> void:
	var tong: Vector3 = Vector3(0, 0.82, 0.1)
	var g: Transform3D = t * Transform3D(Basis.IDENTITY, Vector3(0, 0.42, 0.16))
	_beku(a, g, r, {"pinggul": Vector3(0, -0.02, 0), "pinggul_r": Vector3(-4, 0, 0), "badan": Vector3(-6, 10, -4), "kepala": Vector3(-4, 14, 8), "lain": Vector3(0, 0.45, 0),
		"ka": Vector3(0.2, 0.18, 0.2), "ki": Vector3(0.02, -0.26, 0.36), "bilah": Vector3(0.32, 1, 0.5), "kaki_ka": Vector3(0.44, 0.22, 0.22), "kaki_ki": Vector3(-0.44, 0.26, 0.16), "telapak": Vector3(-25, -15, 0)}, 1.15)
	# Tombaknya sapu.
	var s: Transform3D = g * (r.bagian["pedang"] as Node3D).transform
	_kayu(a, s * Vector3(0, -0.25, 0), Vector3(0.034, 1.75, 0.034), TERANG, s.basis)
	a.pakai(Adonan.Sel.KAIN, Color(0.62, 0.45, 0.24, 0), 5.0)
	a.batang(s * Vector3(0, -1.08, 0), s * Vector3(0, -1.5, 0), [[0.0, 0.035], [0.2, 0.06], [1.0, 0.13]], 6, [0.7, 0.9, 1.1])
	# Tong rebah di atas dua kaki silang.
	for z: float in [-0.48, 0.5]:
		for k: float in [-1.0, 1.0]:
			_kayu(a, t * (Vector3(0, 0.36, z + 0.1)), Vector3(0.08, 1.12, 0.08), _kali(KAYU, 0.8), t.basis * Basis(Vector3.BACK, k * 0.78))
	a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3:
		var q: Vector3 = t.affine_inverse() * p - tong
		return Vector3(atan2(q.y, q.x) / TAU * 3.0, q.z * 0.6, PAPAN)
	a.warna = Color(1.0, 0.86, 0.66, 0.16)
	a.batang(t * (tong + Vector3(0, 0, -0.62)), t * (tong + Vector3(0, 0, 0.62)), [[0.0, 0.29], [0.25, 0.36], [0.5, 0.385], [0.75, 0.36], [1.0, 0.29]], 10, [0.7, 0.95, 1.0, 0.95, 0.7])
	a.uv_khusus = Callable()
	_besi(a)
	for z: float in [-0.5, -0.22, 0.22, 0.5]:
		var j: float = 0.33 if absf(z) > 0.3 else 0.383
		a.batang(t * (tong + Vector3(0, 0, z - 0.03)), t * (tong + Vector3(0, 0, z + 0.03)), [[0.0, j], [1.0, j]], 10)
	# Kepala kuda di ujung tongkat, menghadap ke depan.
	_kepala_kuda(a, t * Transform3D(Basis(Vector3.RIGHT, -0.35).scaled(Vector3.ONE * 1.15), Vector3(0, 1.42, -0.86)))
	_kayu(a, t * Vector3(0, 1.12, -0.7), Vector3(0.07, 0.86, 0.07), _kali(KAYU, 0.7), t.basis * Basis(Vector3.RIGHT, -0.34))
	# Tulang leher kuda yang tebal diikat di sepanjang tongkat itu.
	for k: int in 5:
		var u0: float = float(k) / 5.0
		var u1: float = float(k + 1) / 5.0
		var e0: Vector3 = Vector3(0, 0.98, -0.46).lerp(Vector3(0, 1.4, -0.8), u0) + Vector3(0, 0.06 * sin(u0 * PI), 0)
		var e1: Vector3 = Vector3(0, 0.98, -0.46).lerp(Vector3(0, 1.4, -0.8), u1) + Vector3(0, 0.06 * sin(u1 * PI), 0)
		var tebal: float = lerpf(0.13, 0.1, u0)
		a.pakai(Adonan.Sel.TULANG, Color(0.86, 0.72, 0.5, 0.18), 3.0)
		a.batang(t * e0, t * e1, [[0.0, tebal * 0.72], [0.2, tebal], [0.6, tebal * 0.66], [0.92, tebal * 0.98], [1.0, tebal * 0.7]], 6, [0.5, 1.0, 0.8, 1.0, 0.45])
		a.batang(t * (e0.lerp(e1, 0.3) + Vector3(0, tebal * 0.8, tebal * 0.4)), t * (e0.lerp(e1, 0.5) + Vector3(0, tebal * 1.75, tebal * 1.1)), [[0.0, 0.03], [1.0, 0.012]], 4)
	# Tali kekang dari moncong ke tangan kiri.
	a.pakai(Adonan.Sel.KAIN, Color(0.4, 0.3, 0.2, 0), 6.0)
	var ki: Vector3 = g * ((r.bagian["tangan_ki"] as Node3D).transform * Vector3(0, -0.07, 0))
	for k: float in [-1.0, 1.0]:
		var moncong: Vector3 = t * Vector3(0.09 * k, 1.32, -1.22)
		var tengah: Vector3 = (moncong + ki) * 0.5 - Vector3(0, 0.1, 0) + t.basis * Vector3(0.1 * k, 0, 0)
		a.batang(moncong, tengah, [[0.0, 0.012], [1.0, 0.012]], 3)
		a.batang(tengah, ki, [[0.0, 0.012], [1.0, 0.012]], 3)


## Tengkorak kuda, moncong ke -Z.
func _kepala_kuda(a: Adonan, t: Transform3D) -> void:
	var w: Color = Color(0.95, 0.86, 0.68, 0.24)
	a.pakai(Adonan.Sel.TULANG, w, 3.0)
	var c: Array[PackedVector3Array] = []
	for s: Array in [[0.12, 0.07, 0.08, 0.0], [0.02, 0.12, 0.13, 0.0], [-0.12, 0.11, 0.12, -0.01], [-0.28, 0.07, 0.085, -0.03], [-0.45, 0.05, 0.06, -0.05], [-0.56, 0.045, 0.04, -0.07]]:
		c.append(Adonan.cincin(t * Vector3(0, s[3], s[0]), t.basis * Vector3.FORWARD, float(s[1]) * 1.15, float(s[2]) * 1.15, 6, t.basis * Vector3.UP))
	a.sambung(c, [0.6, 0.95, 1.0, 0.95, 1.0, 0.8])
	_besi(a, Color(0.02, 0.014, 0.012, 0))
	for k: float in [-1.0, 1.0]:
		a.balok(t * Vector3(0.105 * k, 0.035, -0.08), Vector3(0.05, 0.085, 0.1), t.basis.orthonormalized() * Basis(Vector3.UP, 0.25 * k))
		a.balok(t * Vector3(0.035 * k, -0.015, -0.53), Vector3(0.03, 0.03, 0.1), t.basis.orthonormalized())
	a.pakai(Adonan.Sel.TULANG, w, 3.0)
	for k: float in [-1.0, 1.0]:
		a.batang(t * Vector3(0.08 * k, -0.08, 0.08), t * Vector3(0.03 * k, -0.17, -0.5), [[0.0, 0.05], [0.3, 0.035], [1.0, 0.02]], 4, [0.7, 0.9, 0.9])


## Dua penjudi curang. Dadunya tidak pernah jatuh.
func _isi_dadu(a: Adonan, t: Transform3D, r: Rangka) -> void:
	for s: float in [-1.0, 1.0]:
		var g: Transform3D = t * Transform3D(Basis(Vector3.UP, s * PI / 2.0), Vector3(0.72 * s, 0, 0.12))
		_beku(a, g, r, {"pinggul": Vector3(0, -0.44, 0), "badan": Vector3(20 if s > 0.0 else 4, 0, 0), "kepala": Vector3(8 if s > 0.0 else -8, -18.0 * s, 5), "lain": Vector3(0, 0.1 if s > 0.0 else 0.5, 0),
			"ka": Vector3(0.02, -0.22, 0.4) if s > 0.0 else Vector3(0.24, -0.38, -0.1), "ki": Vector3(-0.02, -0.34, 0.34) if s > 0.0 else Vector3(0.05, -0.12, 0.42), "bilah": Vector3(0, 0, 1),
			"kaki_ka": Vector3(0.18, 0.075, 0.3), "kaki_ki": Vector3(-0.16, 0.075, 0.2)})
		_kayu(a, g * Vector3(0, 0.22, 0.02), Vector3(0.38, 0.4, 0.38), _kali(KAYU, 0.8), g.basis, 0.9, 0.6)
	_kayu(a, t * Vector3(0, 0.62, 0.05), Vector3(0.72, 0.05, 0.72), TERANG, t.basis)
	_kayu(a, t * Vector3(0, 0.3, 0.05), Vector3(0.12, 0.6, 0.12), _kali(KAYU, 0.7), t.basis)
	_kayu(a, t * Vector3(0, 0.03, 0.05), Vector3(0.46, 0.06, 0.46), _kali(KAYU, 0.7), t.basis)
	a.pakai(Adonan.Sel.TULANG, Color(0.9, 0.86, 0.76, 0), 3.0)
	for k: int in 3:
		a.balok(t * Vector3(-0.12 + 0.13 * float(k), 0.672, 0.02 + 0.08 * float(k % 2)), Vector3.ONE * 0.055, t.basis * Basis(Vector3.UP, float(k)))
	_besi(a, KUNINGAN)
	for k: int in 6:
		var p: Vector3 = t * Vector3(0.2 + 0.05 * float(k % 2), 0.65 + 0.014 * float(k % 3), 0.2 - 0.07 * float(k / 3))
		a.batang(p, p + Vector3(0, 0.012, 0), [[0.0, 0.03], [1.0, 0.03]], 6)


## Perempuan penipu yang masih berdandan. Rambutnya palsu, cerminnya kosong.
func _isi_cermin(a: Adonan, t: Transform3D, r: Rangka) -> void:
	_beku(a, t, r, {"pinggul": Vector3(0.02, -0.02, 0), "pinggul_r": Vector3(0, 10, 4), "badan": Vector3(-2, -14, -6), "kepala": Vector3(4, 26, 12), "ka": Vector3(0.12, 0.2, 0.14), "ki": Vector3(-0.02, -0.02, 0.4), "bilah": Vector3(-1, 0.3, 0),
		"kaki_ka": Vector3(0.12, 0.075, 0.08), "kaki_ki": Vector3(-0.12, 0.075, -0.06)})
	_tiang(a, t, 0.98, 0.2)
	var kepala: Transform3D = t * (r.bagian["kepala"] as Node3D).transform
	a.pakai(Adonan.Sel.POLOS, Color(0.66, 0.65, 0.66, 0.04), 7.0)
	a.sambung([Adonan.cincin(kepala * Vector3(0, -0.2, 0.09), kepala.basis.y, 0.12, 0.06, 7, kepala.basis.z), Adonan.cincin(kepala * Vector3(0, 0.02, 0.07), kepala.basis.y, 0.125, 0.085, 7, kepala.basis.z), Adonan.cincin(kepala * Vector3(0, 0.16, 0.045), kepala.basis.y, 0.108, 0.1, 7, kepala.basis.z), Adonan.cincin(kepala * Vector3(0, 0.235, 0.02), kepala.basis.y, 0.05, 0.05, 7, kepala.basis.z)], [0.6, 0.9, 1.1, 1.2])
	for s: float in [-1.0, 1.0]:
		for k: int in 3:
			var di: Vector3 = Vector3(0.098 * s, 0.05 - 0.062 * float(k), 0.045 + 0.012 * float(k))
			a.batang(kepala * (di + Vector3(0, 0, -0.045)), kepala * (di + Vector3(0, 0, 0.05)), [[0.0, 0.026], [0.5, 0.031], [1.0, 0.026]], 6, [0.55, 1.05, 0.7])
	# Pita hitam di tengkuknya.
	a.pakai(Adonan.Sel.POLOS, Color(0.05, 0.04, 0.05, 0), 1.0)
	a.batang(kepala * Vector3(-0.08, -0.12, 0.13), kepala * Vector3(0.08, -0.12, 0.13), [[0.0, 0.035], [0.5, 0.012], [1.0, 0.035]], 4)
	var m: Transform3D = t * (r.bagian["tangan_ki"] as Node3D).transform
	var p: Vector3 = m * Vector3(0, -0.08, 0) + Vector3(0, 0.2, 0)
	var ke: Vector3 = (kepala.origin - p).normalized()
	_besi(a, KUNINGAN)
	a.batang(p - Vector3(0, 0.26, 0), p - Vector3(0, 0.1, 0), [[0.0, 0.018], [1.0, 0.012]], 4)
	a.pakai(Adonan.Sel.POLOS, Color(0.92, 0.66, 0.26, 0.2), 1.0)
	a.batang(p - ke * 0.014, p + ke * 0.014, [[0.0, 0.155], [0.5, 0.17], [1.0, 0.155]], 10)
	# Kacanya di kedua muka, dengan pantulan langit yang miring.
	var kn: Vector3 = ke.cross(Vector3.UP).normalized()
	var at: Vector3 = kn.cross(ke)
	for sisi: float in [-1.0, 1.0]:
		var muka: Vector3 = p + ke * sisi * 0.016
		for k: int in 10:
			var u0: Vector2 = Vector2.from_angle(TAU * float(k) / 10.0) * 0.128
			var u1: Vector2 = Vector2.from_angle(TAU * float(k + 1) / 10.0) * 0.128
			a.segitiga(muka, muka + kn * u0.x + at * u0.y, muka + kn * u1.x + at * u1.y, ke * sisi, Color(0.13, 0.2, 0.32, 0.5), Color(0.07, 0.1, 0.17, 0.4), Color(0.07, 0.1, 0.17, 0.4))
		for g: Array in [[-0.03, 0.022, 0.1], [0.035, 0.01, 0.085]]:
			var arah: Vector3 = (kn + at).normalized()
			var lebar: Vector3 = (kn - at).normalized()
			var o: Vector3 = muka + ke * sisi * 0.002 + lebar * float(g[0])
			a.segiempat(o - arah * float(g[2]) - lebar * float(g[1]), o - arah * float(g[2]) + lebar * float(g[1]), o + arah * float(g[2]) + lebar * float(g[1]), o + arah * float(g[2]) - lebar * float(g[1]), ke * sisi, Color(0.4, 0.58, 0.85, 0.7), Color(0.4, 0.58, 0.85, 0.7), Color(0.7, 0.85, 1.0, 0.9), Color(0.7, 0.85, 1.0, 0.9))


## Pajangan berikutnya, masih tertutup kain. Papannya sudah disiapkan.
func _isi_kain(a: Adonan, t: Transform3D, r: Rangka) -> void:
	r.pasang(Rangka.tulis({"kaki_ka": Vector3(0.1, 0.075, 0.03), "kaki_ki": Vector3(-0.1, 0.075, -0.02)}))
	for k: String in ["telapak_ka", "telapak_ki", "betis_ka", "betis_ki"]:
		a.tempel((r.bagian[k] as MeshInstance3D).mesh, t * (r.bagian[k] as Node3D).transform, PERNIS)
	a.pakai(Adonan.Sel.KAIN, Color(0.92, 0.88, 0.82, 0.14), 1.1)
	var c: Array[PackedVector3Array] = []
	var g: Array[float] = []
	for s: Array in [[0.16, 0.4, 0.3], [0.5, 0.33, 0.25], [0.95, 0.3, 0.22], [1.3, 0.29, 0.2], [1.44, 0.25, 0.17], [1.53, 0.12, 0.13], [1.66, 0.125, 0.14], [1.76, 0.07, 0.08]]:
		var k: PackedVector3Array = PackedVector3Array()
		var lipat: float = clampf(1.0 - (float(s[0]) - 0.2) / 1.3, 0.0, 1.0)
		for i: int in 14:
			var u: float = TAU * float(i) / 14.0
			var j: float = 1.0 + (0.17 if i % 2 else -0.13) * lipat
			k.append(t * Vector3(cos(u) * float(s[1]) * j, float(s[0]) + 0.05 * lipat * _acak(float(i)), sin(u) * float(s[2]) * j))
		c.append(k)
		g.append([0.5, 0.75, 0.9, 1.0, 1.0, 0.7, 1.0, 1.05][c.size() - 1])
	a.sambung(c, g)
	a.pakai(Adonan.Sel.KAIN, Color(0.35, 0.26, 0.18, 0), 6.0)
	for y: float in [0.98, 1.5]:
		var j: float = 0.31 if y < 1.2 else 0.14
		a.batang(t * Vector3(0, y - 0.02, 0), t * Vector3(0, y + 0.02, 0), [[0.0, j, j * 0.8], [1.0, j, j * 0.8]], 10)


## Penyelundup yang memberi tanda dengan lentera. Lenteranya masih menyala.
func _isi_lentera(a: Adonan, t: Transform3D, r: Rangka) -> void:
	_beku(a, t, r, {"pinggul_r": Vector3(0, -6, 0), "badan": Vector3(6, 8, 0), "kepala": Vector3(0, -8, -6), "lain": Vector3(0, 0.35, 0), "ka": Vector3(0.1, 0.12, 0.44), "ki": Vector3(-0.12, -0.44, 0.06), "bilah": Vector3(0, 0.1, 1),
		"kaki_ka": Vector3(0.11, 0.075, 0.16), "kaki_ki": Vector3(-0.12, 0.075, -0.08)}, 1.1)
	_tiang(a, t, 0.98, 0.2)
	var m: Vector3 = t * ((r.bagian["tangan_ka"] as Node3D).transform * Vector3(0, -0.09, 0))
	_lentera(a, m - Vector3(0, 0.42, 0), 1.1)


## Lentera besi bergantung. p di alasnya.
func _lentera(a: Adonan, p: Vector3, k: float) -> void:
	_besi(a)
	a.batang(p, p + Vector3(0, 0.05, 0) * k, [[0.0, 0.11 * k], [1.0, 0.1 * k]], 6)
	a.batang(p + Vector3(0, 0.27, 0) * k, p + Vector3(0, 0.37, 0) * k, [[0.0, 0.12 * k], [1.0, 0.03 * k]], 6)
	for i: int in 6:
		var u: Vector3 = Vector3(cos(TAU * (float(i) + 0.5) / 6.0), 0, sin(TAU * (float(i) + 0.5) / 6.0)) * 0.095 * k
		a.batang(p + u, p + u + Vector3(0, 0.3 * k, 0), [[0.0, 0.007], [1.0, 0.007]], 3)
	a.batang(p + Vector3(0, 0.36, 0) * k, p + Vector3(0, 0.44, 0) * k, [[0.0, 0.01], [1.0, 0.01]], 3)
	_lilin(a, p + Vector3(0, 0.05 * k, 0), 0.08 * k, true)


# --- Benda cerita -------------------------------------------------------------------

func _lilin(a: Adonan, p: Vector3, tinggi: float, nyala: bool, r: float = 0.028) -> void:
	a.pakai(Adonan.Sel.POLOS, LILIN if nyala else Color(0.5, 0.45, 0.36, 0), 2.0)
	a.batang(p, p + Vector3(0, tinggi, 0), [[0.0, r * 1.9], [0.12, r * 1.15], [1.0, r]], 5, [0.7, 0.85, 1.0])
	if nyala:
		_api.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * r / 0.028), p + Vector3(0, tinggi, 0)))


## Alas nomor satu. Tiangnya patah, gelangnya terbuka, papan namanya dicopot.
func _alas_kosong() -> void:
	var u: Vector2 = G.ALAS_KOSONG_UKURAN
	var h: float = G.ALAS_KOSONG_TINGGI
	var t: Transform3D = _alas(G.ALAS_KOSONG, u, h, 0.0, -1)
	var a: Adonan = _di(t.origin)
	# Beludru merah yang memudar, kecuali di bawah telapak yang bertahun-tahun menutupinya.
	a.pakai(Adonan.Sel.TIRAI, Color(0.95, 0.8, 0.78, 0.06), 1.3)
	a.balok(t * Vector3(0, 0.008, 0), Vector3(u.x - 0.14, 0.016, u.y - 0.14), t.basis)
	a.pakai(Adonan.Sel.POLOS, Color(0.72, 0.5, 0.22, 0.05), 1.0)
	for s: float in [-1.0, 1.0]:
		a.balok(t * Vector3(0, 0.012, s * (u.y * 0.5 - 0.07)), Vector3(u.x - 0.12, 0.022, 0.018), t.basis)
		a.balok(t * Vector3(s * (u.x * 0.5 - 0.07), 0.012, 0), Vector3(0.018, 0.022, u.y - 0.12), t.basis)
	# Bekas dua telapak kaki tulang: di situ beludrunya masih semerah dulu, sekelilingnya berdebu.
	for s: float in [-1.0, 1.0]:
		var m: Transform3D = t * Transform3D(Basis(Vector3.UP, -0.14 * s), Vector3(0.15 * s, 0.018, 0.0))
		a.pakai(Adonan.Sel.POLOS, Color(0.045, 0.008, 0.012, 0.0), 1.0)
		for j: Array in [[0.0, 0.13, 0.03, 0.045], [0.004 * s, 0.05, 0.022, 0.06], [0.0, -0.05, 0.045, 0.04]]:
			_bercak(a, m * Vector3(j[0], 0, j[1]), Vector2(j[2], j[3]) * 1.25, 0.0, 8)
		for j: int in 5:
			var x: float = (float(j) - 2.0) * 0.024
			a.balok(m * Vector3(x, 0.001, -0.135 + 0.012 * absf(float(j) - 1.5)), Vector3(0.013, 0.003, 0.085 - 0.008 * absf(float(j) - 1.5)), m.basis)
	_besi(a, KARAT)
	a.batang(t * Vector3(0, 0, 0.34), t * Vector3(0, 0.03, 0.34), [[0.0, 0.1], [1.0, 0.08]], 6)
	a.batang(t * Vector3(0, 0, 0.34), t * Vector3(0.0, 0.94, 0.34), [[0.0, 0.03], [1.0, 0.026]], 5)
	a.batang(t * Vector3(0, 0.92, 0.34), t * Vector3(0, 0.92, 0.2), [[0.0, 0.022], [1.0, 0.02]], 4)
	# Gelang pinggangnya terbuka paksa: satu lengannya masih melengkung, satunya bengkok ke luar.
	for s: float in [-1.0, 1.0]:
		for k: int in 4:
			var g0: float = float(k) * (0.62 if s > 0.0 else 0.3)
			var g1: float = float(k + 1) * (0.62 if s > 0.0 else 0.3)
			var r0: float = 0.15 if s > 0.0 else 0.15 + 0.07 * float(k)
			var r1: float = 0.15 if s > 0.0 else 0.15 + 0.07 * float(k + 1)
			a.batang(t * Vector3(s * sin(g0) * r0, 0.92, 0.05 + cos(g0) * 0.15), t * Vector3(s * sin(g1) * r1, 0.92 - 0.02 * float(k) * (1.0 - s) * 0.5, 0.05 + cos(g1) * 0.15), [[0.0, 0.02], [1.0, 0.02]], 4)
	# Rantai pergelangan yang diputus, jatuh di samping.
	var j: Vector3 = Vector3(-1.45, 0.03, -4.55)
	a.batang(j, j + Vector3(0.24, 0, 0.72), [[0.0, 0.006], [0.1, 0.022], [1.0, 0.02]], 5)
	for k: int in 6:
		var g0: float = 0.5 + float(k) * 0.72
		var g1: float = g0 + 0.72
		a.batang(j + Vector3(0.24 + cos(g0) * 0.13, 0.0, 0.88 + sin(g0) * 0.13), j + Vector3(0.24 + cos(g1) * 0.13, 0.0, 0.88 + sin(g1) * 0.13), [[0.0, 0.013], [1.0, 0.013]], 4)
	# Dua lubang paku dan bidang pucat bekas papan nama.
	a.pakai(Adonan.Sel.POLOS, Color(0.3, 0.2, 0.13, 0), 1.0)
	var muka: float = -u.y * 0.5 + 0.03
	a.balok(t * Vector3(0, -0.15, muka), Vector3(0.44, 0.16, 0.02), t.basis)
	_besi(a, Color(0.02, 0.02, 0.02, 0))
	for s: float in [-1.0, 1.0]:
		a.balok(t * Vector3(0.18 * s, -0.15, muka - 0.01), Vector3(0.025, 0.025, 0.012), t.basis)
	# Paku besar berserakan.
	_besi(a, _kali(KARAT, 1.5))
	for k: int in 9:
		var p: Vector3 = Vector3(G.ALAS_KOSONG.x + (_acak(float(k)) - 0.5) * 2.6, 0.018, G.ALAS_KOSONG.y - 0.7 - _acak(float(k) + 20.0) * 0.9)
		if k < 4:
			p = t * Vector3((_acak(float(k) + 3.0) - 0.5) * 0.9, 0.034, (_acak(float(k) + 6.0) - 0.5) * 0.7)
		var d: Vector3 = Vector3(cos(float(k) * 2.4), 0.0, sin(float(k) * 2.4))
		a.batang(p, p + d * 0.13, [[0.0, 0.022], [0.12, 0.022], [0.14, 0.009], [1.0, 0.002]], 4)


## Alas Juru Bendera: dua undak segi delapan dan lilin. Sepatu besinya ikut modelnya.
func _alas_bendera() -> void:
	var t: Transform3D = Transform3D(Basis(Vector3.UP, G.BENDERA_HADAP), v3(G.BENDERA))
	var a: Adonan = _di(t.origin)
	var h: float = G.BENDERA_TINGGI
	for i: int in 2:
		var r: float = G.BENDERA_JARI - 0.24 * float(i)
		var y: float = h * 0.5 * float(i)
		for k: int in 8:
			var g0: float = TAU * (float(k) + 0.5) / 8.0
			var g1: float = TAU * (float(k) + 1.5) / 8.0
			var p: Vector3 = v3(G.BENDERA + Vector2.from_angle(g0) * r)
			var q: Vector3 = v3(G.BENDERA + Vector2.from_angle(g1) * r)
			var n: Vector3 = v3(Vector2.from_angle((g0 + g1) * 0.5))
			a.uv_khusus = func(v: Vector3, m: Vector3) -> Vector3:
				if m.y > 0.5:
					return Vector3(v.x * 0.8, v.z * 0.8, PAPAN)
				return Vector3((2.0 + 19.0 * clampf((v.y - y) / (h * 0.5), 0.0, 1.0)) / 128.0, v.dot(n.cross(Vector3.UP)) * 0.6 + float(k) * 0.3, PAPAN)
			var w: Color = KAYU
			a.segiempat(p + Vector3(0, y, 0), q + Vector3(0, y, 0), q + Vector3(0, y + h * 0.5, 0), p + Vector3(0, y + h * 0.5, 0), n, _kali(w, 0.5), _kali(w, 0.5), w, w)
			a.segitiga(v3(G.BENDERA, y + h * 0.5), p + Vector3(0, y + h * 0.5, 0), q + Vector3(0, y + h * 0.5, 0), Vector3.UP, w, w, w)
			a.uv_khusus = Callable()
			a.pakai(Adonan.Sel.POLOS, Color(0.55, 0.4, 0.25, 0), 1.0)
			a.batang(p + Vector3(0, y + h * 0.5 - 0.012, 0), q + Vector3(0, y + h * 0.5 - 0.012, 0), [[0.0, 0.022], [1.0, 0.022]], 4)
	var muka: float = -(G.BENDERA_JARI - 0.24) * cos(PI / 8.0)
	_papan_nama(a, t * Transform3D(Basis(Vector3.UP, PI), Vector3(0, h * 0.75, muka - 0.012)), 1, 0.95)
	# Lilin yang ditaruh orang di undak bawah. Lelehannya sudah berlapis-lapis.
	for k: int in 7:
		var g: float = -PI / 2.0 + [-1.25, -0.95, -0.72, 0.7, 0.98, 1.3, 1.75][k]
		var p: Vector3 = t * Vector3(cos(g) * 0.84, h * 0.5, sin(g) * 0.84)
		a.pakai(Adonan.Sel.POLOS, Color(0.6, 0.52, 0.38, 0.06), 2.0)
		_bercak(a, p + Vector3(0, 0.004, 0), Vector2(0.07, 0.06), float(k), 6)
		_lilin(a, p, 0.07 + 0.13 * _acak(float(k) + 2.0), k != 3)
	# Lampu gantung di atasnya.
	var o: Vector3 = v3(G.BENDERA, 4.15)
	_besi(a)
	a.batang(o + Vector3(0, 0.6, 0), v3(G.BENDERA, 5.75), [[0.0, 0.014], [1.0, 0.014]], 3)
	for k: int in 8:
		var p: Vector3 = o + v3(Vector2.from_angle(TAU * float(k) / 8.0) * 0.46)
		var q: Vector3 = o + v3(Vector2.from_angle(TAU * float(k + 1) / 8.0) * 0.46)
		_besi(a)
		a.batang(p, q, [[0.0, 0.025], [1.0, 0.025]], 4)
		if k % 2 == 0:
			a.batang(p, o + Vector3(0, 0.62, 0), [[0.0, 0.01], [1.0, 0.01]], 3)
			_lilin(a, p + Vector3(0, 0.02, 0), 0.13, true)


func _bercak(a: Adonan, p: Vector3, u: Vector2, putar: float, sisi: int) -> void:
	var c: Array[Vector3] = []
	for i: int in sisi:
		var g: float = TAU * float(i) / float(sisi)
		c.append(p + v3((Vector2.from_angle(g) * u * (0.82 + 0.36 * _acak(float(i) + putar * 7.0 + p.x))).rotated(putar)))
	for i: int in sisi:
		a.segitiga(p, c[i], c[(i + 1) % sisi], Vector3.UP)


## Seberapa hangat titik di dinding karena lampu pantul terdekat.
static func _hangat(p: Vector3) -> float:
	var h: float = 0.0
	for l: Array in SOROT:
		var u: float = maxf(0.0, 1.0 - p.distance_to(l[0]) / float(l[2]))
		h += u * u * float(l[3])
	return h


## Lampu dinding kuningan dengan piring pemantul di belakang lilinnya.
func _lampu_dinding() -> void:
	for l: Array in SOROT:
		var n: Vector3 = l[1]
		var p: Vector3 = (l[0] as Vector3) - n * 0.11
		var s: Vector3 = n.cross(Vector3.UP)
		var a: Adonan = _di(p + n)
		var d: Vector3 = p - n * 0.13 + Vector3(0, 0.05, 0)
		_besi(a, Color(0.78, 0.55, 0.2, 0.3))
		var tepi: Array[Vector3] = []
		for k: int in 10:
			var g: float = TAU * float(k) / 10.0
			tepi.append(d + (s * cos(g) + Vector3.UP * sin(g)) * (0.2 if k % 2 else 0.175) + n * 0.045)
		for k: int in 10:
			a.segitiga(d, tepi[k], tepi[(k + 1) % 10], n, Color(1.0, 0.78, 0.36, 0.75), Color(0.6, 0.38, 0.12, 0.2), Color(0.6, 0.38, 0.12, 0.2))
		_besi(a, KUNINGAN)
		a.batang(d - Vector3(0, 0.2, 0), p - Vector3(0, 0.17, 0), [[0.0, 0.017], [1.0, 0.014]], 4)
		a.batang(p - Vector3(0, 0.18, 0), p - Vector3(0, 0.13, 0), [[0.0, 0.03], [1.0, 0.07]], 6)
		_lilin(a, p - Vector3(0, 0.13, 0), 0.13, true)
		# Pendar tipis di sekitar nyala.
		var o: Vector3 = p + n * 0.03 + Vector3(0, 0.07, 0)
		for k: int in 10:
			var g0: float = TAU * float(k) / 10.0
			var g1: float = TAU * float(k + 1) / 10.0
			_tembus.segitiga(o, o + (s * cos(g0) + Vector3.UP * sin(g0)) * 0.62, o + (s * cos(g1) + Vector3.UP * sin(g1)) * 0.62, n, Color(0.34, 0.18, 0.06), Color(0, 0, 0), Color(0, 0, 0))


func _perabot() -> void:
	var bz: Basis = Basis(Vector3.UP, -PI / 2.0)
	# Lukisan besar di dinding timur.
	var a: Adonan = _di(Vector3(4, 0, -7.25))
	var b: Basis = bz * Basis(Vector3.RIGHT, 0.06)
	var p: Vector3 = Vector3(4.36, 3.1, -7.25)
	_gambar(a, p, b, Vector2(2.75, 1.85), LUKISAN, Rect2(0, 0, 1, 1), Color(0.62, 0.58, 0.54, 0))
	_bingkai(a, p, b, Vector2(2.75, 1.85), 0.15, Color(0.7, 0.5, 0.24, 0))
	_kayu(a, p - b.z * 0.03, Vector3(2.9, 2.0, 0.03), GELAP, b)
	# Bangku tempat murid duduk memandangnya.
	var k: Array = G.BANGKU
	_kayu(a, v3(k[0], float(k[2]) - 0.035), Vector3((k[1] as Vector2).x, 0.07, (k[1] as Vector2).y), TERANG)
	for s: float in [-1.0, 1.0]:
		_kayu(a, v3(k[0], 0.21) + Vector3(0, 0, s * 0.72), Vector3(0.36, 0.42, 0.08), _kali(KAYU, 0.8), Basis.IDENTITY, 0.85, 0.6)
	# Lembar pelajaran di dinding utara dan timur.
	for l: Array in [[Vector3(3.0, 2.75, G.UTARA + 0.06), 0.0, 0], [Vector3(-2.55, 2.9, G.UTARA + 0.06), 0.0, 2], [Vector3(-3.5, 2.55, G.UTARA + 0.06), 0.0, 3], [Vector3(-9.2, 2.85, G.UTARA + 0.06), 0.0, 1], [Vector3(-12.3, 2.8, G.UTARA + 0.06), 0.0, 0], [Vector3(4.44, 2.85, -4.2), -PI / 2.0, 3], [Vector3(4.44, 2.9, -16.0), -PI / 2.0, 1]]:
		var d: Basis = Basis(Vector3.UP, float(l[1])) * Basis(Vector3.BACK, 0.03 * float(int(l[2]) - 1))
		var m: Adonan = _di((l[0] as Vector3) + d.z)
		var n: int = l[2]
		_gambar(m, l[0], d, Vector2(0.86, 0.86), LEMBAR, Rect2(0.5 * float(n % 2), 0.5 * float(n / 2), 0.5, 0.5), Color(0.8, 0.8, 0.8, 0))
		_bingkai(m, l[0], d, Vector2(0.86, 0.86), 0.07, GELAP)
	_meja_penjaga()
	# Peti kiriman mayat, tutup yang satu sudah dicongkel.
	for i: int in G.PETI.size():
		var q: Array = G.PETI[i]
		var u: Vector2 = q[1]
		var h: float = q[2]
		var t: Transform3D = Transform3D(Basis(Vector3.UP, float(q[3])), v3(q[0]))
		var e: Adonan = _di(t.origin)
		_kayu(e, t * Vector3(0, h * 0.5, 0), Vector3(u.x - 0.06, h - 0.02, u.y - 0.06), PINUS, t.basis, 1.0, 0.45)
		for x: float in [-1.0, 1.0]:
			for y: float in [0.05, h - 0.05]:
				_kayu(e, t * Vector3(0, y, x * (u.y * 0.5 - 0.02)), Vector3(u.x, 0.1, 0.04), _kali(PINUS, 1.2), t.basis)
				_kayu(e, t * Vector3(x * (u.x * 0.5 - 0.02), y, 0), Vector3(0.04, 0.1, u.y), _kali(PINUS, 1.2), t.basis)
			for z: float in [-1.0, 1.0]:
				_kayu(e, t * Vector3(x * (u.x * 0.5 - 0.05), h * 0.5, z * (u.y * 0.5 - 0.01)), Vector3(0.1, h, 0.03), _kali(PINUS, 1.05), t.basis)
		# Tali tambang yang mengikat peti, dan jerami yang keluar dari celah tutupnya.
		e.pakai(Adonan.Sel.KAIN, Color(0.7, 0.55, 0.32, 0.02), 6.0)
		for x: float in [-0.27, 0.27]:
			for s: float in [-1.0, 1.0]:
				e.balok(t * Vector3(x * u.x, h * 0.5, s * (u.y * 0.5 + 0.018)), Vector3(0.04, h, 0.02), t.basis)
			e.balok(t * Vector3(x * u.x, h + 0.008, 0), Vector3(0.04, 0.02, u.y + 0.05), t.basis)
		e.pakai(Adonan.Sel.POLOS, Color(0.62, 0.48, 0.2, 0.03), 1.0)
		for j: int in 9:
			var x0: float = (_acak(float(j) + float(i) * 13.0) - 0.5) * u.x * 0.8
			var p0: Vector3 = t * Vector3(x0, h - 0.09, u.y * 0.5 + 0.03)
			var p1: Vector3 = p0 + t.basis * Vector3((_acak(float(j) * 3.0 + 1.0) - 0.5) * 0.12, -0.06 - 0.09 * _acak(float(j) * 5.0), 0.03)
			e.batang(p0, p1, [[0.0, 0.007], [1.0, 0.002]], 3)
		_gambar(e, t * Vector3(0.1, h * 0.52, u.y * 0.5 + 0.004), t.basis, Vector2(0.3, 0.26), Adonan.Sel.LABEL, Rect2(0, 0, 1, 1), Color(0.6, 0.55, 0.46, 0))


## Meja penjaga malam: buku daftar pajangan terbuka, kursinya terguling.
func _meja_penjaga() -> void:
	var q: Array = G.MEJA
	var u: Vector2 = q[1]
	var h: float = q[2]
	var o: Vector3 = v3(q[0])
	var a: Adonan = _di(o)
	_kayu(a, o + Vector3(0, h - 0.035, 0), Vector3(u.x, 0.07, u.y), TERANG)
	_kayu(a, o + Vector3(0, h - 0.13, 0), Vector3(u.x - 0.1, 0.13, u.y - 0.1), _kali(KAYU, 0.8))
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_kayu(a, o + Vector3(s.x * (u.x * 0.5 - 0.08), h * 0.5 - 0.04, s.y * (u.y * 0.5 - 0.08)), Vector3(0.09, h - 0.08, 0.09), KAYU, Basis.IDENTITY, 1.0, 0.6)
	var b: Basis = Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, -PI / 2.0)
	_besi(a, Color(0.14, 0.06, 0.04, 0))
	a.balok(o + Vector3(0.12, h + 0.015, -0.2), Vector3(0.5, 0.36, 0.03), b)
	_gambar(a, o + Vector3(0.12, h + 0.032, -0.2), b, Vector2(0.47, 0.33), CAMPUR, Rect2(0, 0.5, 0.5, 0.5))
	_lilin(a, o + Vector3(-0.25, h, 0.25), 0.05, true, 0.034)
	_lilin(a, o + Vector3(-0.3, h, 0.42), 0.16, false)
	# Kursi terguling dan lentera yang dijatuhkan waktu lari.
	var t: Transform3D = Transform3D(Basis(Vector3.UP, 0.7) * Basis(Vector3.BACK, PI / 2.0), Vector3(-2.25, 0.24, -1.7))
	_kayu(a, t * Vector3(0, 0.45, 0), Vector3(0.42, 0.05, 0.42), KAYU, t.basis)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_kayu(a, t * Vector3(s.x * 0.17, 0.22, s.y * 0.17), Vector3(0.045, 0.44, 0.045), _kali(KAYU, 0.85), t.basis)


# --- Jejak daging ------------------------------------------------------------------

const JALUR: Array = [Vector2(2.35, 0.05), Vector2(2.0, -1.2), Vector2(1.15, -2.6), Vector2(0.62, -3.7), Vector2(0.95, -5.0), Vector2(1.35, -6.8), Vector2(1.05, -8.9), Vector2(0.35, -11.2), Vector2(-0.6, -13.6), Vector2(-2.4, -15.5), Vector2(-5.0, -16.1), Vector2(-7.6, -15.75), Vector2(-9.6, -15.6), Vector2(-12.2, -16.3), Vector2(-14.6, -16.1), Vector2(-17.6, -16.0)]


## Potongan seretan menurut nomor titik JALUR: [dari, sampai, setengah lebar, kering].
const SERET: Array = [[0.0, 2.7, 0.28, 0.1], [3.3, 5.3, 0.36, 0.0], [5.75, 7.6, 0.2, 0.15], [7.55, 9.6, 0.38, 0.0], [10.05, 11.0, 0.18, 0.2], [11.3, 13.1, 0.34, 0.0], [13.5, 14.95, 0.4, 0.0]]


static func _di_jalur(u: float) -> Vector2:
	var i: int = clampi(int(u), 0, JALUR.size() - 2)
	return (JALUR[i] as Vector2).cubic_interpolate(JALUR[i + 1], JALUR[maxi(i - 1, 0)], JALUR[mini(i + 2, JALUR.size() - 1)], u - float(i))


func _jejak() -> void:
	# Seretannya terputus: ia menarik badan, terangkat, berhenti sampai menggenang, lalu
	# menarik lagi dengan lebar yang lain. [dari, sampai, lebar, kering]
	for k: int in SERET.size():
		var r: Array = SERET[k]
		var bagian: Array = []
		var banyak: int = maxi(3, int((float(r[1]) - float(r[0])) / 0.4))
		for i: int in banyak + 1:
			bagian.append(_di_jalur(lerpf(r[0], r[1], float(i) / float(banyak))))
		Noda.seret(_di(v3(bagian[banyak / 2]), false), bagian, r[2], 0.008, 5.0 + float(k) * 13.7, r[3])
	for g: Array in [[2.95, 0.36], [7.65, 0.4], [11.05, 0.36], [14.25, 0.66]]:
		var q: Vector2 = _di_jalur(g[0])
		Noda.genang(_di(v3(q), false), q, g[1], 0.007, (_di_jalur(float(g[0]) + 0.1) - q).normalized(), float(g[0]) * 3.0, 0.0, 1.7)
	# Telapak tangan tanpa tulang, bergantian kiri dan kanan, merayap ke arah pintu keluar.
	var n: int = 0
	var u: float = 0.35
	while u < float(JALUR.size()) - 1.45:
		var p: Vector2 = _di_jalur(u)
		var maju: Vector2 = (_di_jalur(u + 0.05) - p).normalized()
		var s: float = 1.0 if n % 2 == 0 else -1.0
		var di: Vector2 = p - maju.orthogonal() * s * (0.3 + 0.26 * _acak(float(n)))
		_telapak(_di(v3(di), false), v3(di, 0.015), Basis(Vector3.UP, atan2(-maju.x, -maju.y) + s * 0.95 * (_acak(float(n) + 4.0) - 0.35)), 0.52 + 0.24 * _acak(float(n) + 8.0), s, float(n))
		n += 1
		u += 0.34 + 0.42 * _acak(float(n) + 2.0)
	# Telapak di alas kosong, di pintu masuk, dan di pintu keluar.
	var a: Adonan = _di(Vector3(-0.5, 0, -4))
	_telapak(a, Vector3(-0.12, G.ALAS_KOSONG_TINGGI + 0.024, -3.82), Basis(Vector3.UP, 1.25), 0.72, 1.0, 51.0)
	_telapak(a, Vector3(0.158, 0.17, -4.1), Basis(Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, -1, 0)), 0.62, -1.0, 52.0)
	# Papan nama milik alas kosong, dibawa sampai sini lalu dijatuhkan.
	var d: Vector3 = Vector3(1.45, 0.1, -8.7)
	_papan_nama(_di(d), Transform3D(Basis(Vector3.UP, 0.35) * Basis(Vector3.RIGHT, -1.15), d), 3, 1.25)
	# Tulang orang lain yang dicoba lalu dibuang di sepanjang jejak.
	for t: Array in [[Vector2(-1.5, -14.1), 0.5, 0.42], [Vector2(-4.6, -16.7), 1.9, 0.4], [Vector2(-11.2, -15.6), 0.2, 0.3], [Vector2(-12.9, -16.9), 2.4, 0.42]]:
		var p: Vector3 = v3(t[0], 0.035)
		var e: Adonan = _di(p)
		_tulang(e, p, p + Vector3(cos(float(t[1])), 0, sin(float(t[1]))) * float(t[2]), 0.021, Color(0.8, 0.42, 0.34, 0))


## Satu telapak: jari terlalu panjang dan melengkung ke mana-mana. b.y keluar dari bidang,
## -b.z ke arah jari.
func _telapak(a: Adonan, p: Vector3, b: Basis, k: float, sisi: float, benih: float) -> void:
	var pudar: float = 0.34 + 0.4 * _acak(benih * 1.7)
	a.warna = Color(pudar, pudar * 0.8, pudar * 0.8, 0.07)
	a.uv_khusus = func(v: Vector3, _n: Vector3) -> Vector3:
		var q: Vector3 = b.inverse() * (v - p)
		return Vector3(0.75 + clampf(q.x * 0.9, -0.22, 0.22), 0.75 + clampf(q.z * 0.8, -0.23, 0.23), CAMPUR)
	var t: Callable = func(x: float, z: float) -> Vector3: return p + b * (Vector3(x * sisi, 0, z) * k)
	var tepi: Array[Vector2] = [Vector2(-0.075, -0.05), Vector2(-0.03, -0.075), Vector2(0.035, -0.07), Vector2(0.075, -0.035), Vector2(0.07, 0.04), Vector2(0.03, 0.11), Vector2(-0.02, 0.17), Vector2(-0.055, 0.08)]
	for i: int in tepi.size():
		var q: Vector2 = tepi[i]
		var r: Vector2 = tepi[(i + 1) % tepi.size()]
		a.segitiga(t.call(0, 0), t.call(q.x, q.y), t.call(r.x, r.y), b.y)
	# pangkal, arah, panjang, lebar
	for j: Array in [[Vector2(-0.06, -0.045), -0.5, 0.2, 0.021], [Vector2(-0.025, -0.065), -0.14, 0.25, 0.022], [Vector2(0.015, -0.068), 0.1, 0.26, 0.022], [Vector2(0.052, -0.05), 0.42, 0.21, 0.02], [Vector2(0.068, 0.03), 1.25, 0.17, 0.024]]:
		var c: Vector2 = j[0]
		var g: float = j[1]
		var lentur: float = (_acak(benih * 3.0 + float(j[2]) * 50.0) - 0.5) * 1.5
		var l: float = float(j[2]) / 4.0
		var w: float = j[3]
		for i: int in 4:
			var h: Vector2 = Vector2(sin(g), -cos(g))
			var e: Vector2 = c + h * l
			var g1: float = g + lentur * 0.4
			var o0: Vector2 = Vector2(cos(g), sin(g)) * w * [1.0, 0.8, 0.85, 1.05][i]
			var o1: Vector2 = Vector2(cos(g1), sin(g1)) * w * [0.8, 0.85, 1.05, 0.3][i]
			a.segiempat(t.call(c.x - o0.x, c.y - o0.y), t.call(c.x + o0.x, c.y + o0.y), t.call(e.x + o1.x, e.y + o1.y), t.call(e.x - o1.x, e.y - o1.y), b.y)
			c = e
			g = g1
	a.uv_khusus = Callable()


# --- Penutup -----------------------------------------------------------------------

func _selesai() -> void:
	for k: String in _bak:
		var m: MeshInstance3D = MeshInstance3D.new()
		m.name = "Bak" + k
		m.mesh = (_bak[k] as Adonan).jadi()
		m.material_override = bahan
		if k.ends_with("d"):
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if k.ends_with("p"):
			m.layers = Rangka.LAPIS
		add_child(m)
	_bak.clear()
	# Sinar dan kaca memakai bahan sendiri yang menambah terang.
	var s: StandardMaterial3D = StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.vertex_color_use_as_albedo = true
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	s.disable_fog = true
	var t: MeshInstance3D = MeshInstance3D.new()
	t.mesh = _tembus.jadi()
	t.material_override = s
	t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(t)
	# Semua nyala lilin dalam satu mesh berulang.
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, API, 1.0)
	a.batang(Vector3(0, 0.012, 0), Vector3(0, 0.13, 0), [[0.0, 0.012], [0.3, 0.03], [1.0, 0.003]], 5, [0.9, 1.0, 1.0])
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = a.jadi()
	mm.instance_count = _api.size()
	for i: int in _api.size():
		mm.set_instance_transform(i, _api[i])
	_nyala = MultiMeshInstance3D.new()
	_nyala.multimesh = mm
	_nyala.material_override = bahan
	_nyala.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_nyala)


func _cahaya() -> void:
	var we: WorldEnvironment = WorldEnvironment.new()
	var e: Environment = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("0a0c12")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("5a6a92")
	e.ambient_light_energy = 1.22
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_light_color = Color("131a26")
	e.fog_depth_begin = 8.0
	e.fog_depth_end = 34.0
	e.fog_density = 0.7
	we.environment = e
	add_child(we)
	var bulan: DirectionalLight3D = DirectionalLight3D.new()
	bulan.look_at_from_position(Vector3.ZERO, BULAN)
	bulan.light_color = Color("a9c8ff")
	bulan.light_energy = 1.55
	bulan.shadow_enabled = true
	bulan.shadow_bias = 0.04
	bulan.shadow_normal_bias = 0.8
	bulan.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	bulan.directional_shadow_max_distance = 26.0
	add_child(bulan)
	# Cahaya tepi yang hanya mengenai tokoh, supaya lepas dari warna kayu.
	for l: Array in [[Vector3(-24, 205, 0), Color("9cc4ff"), 0.7], [Vector3(-18, 20, 0), Color("cfd4ff"), 0.4]]:
		var tepi: DirectionalLight3D = DirectionalLight3D.new()
		tepi.rotation_degrees = l[0]
		tepi.light_color = l[1]
		tepi.light_energy = l[2]
		tepi.light_cull_mask = 2
		add_child(tepi)
	# Lilin hangat berkedip, lalu pantulan bulan yang diam.
	var b: Vector3 = v3(G.BENDERA)
	for l: Array in [
		[b + Vector3(0.35, 3.55, 0.45), Color("ffb45e"), 3.2, 7.5, true], [b + Vector3(0.5, 0.85, 1.3), Color("ff9a44"), 1.3, 4.0, true],
		[Vector3(-15.2, 2.2, -18.2), Color("ffae55"), 3.4, 8.5, true], [Vector3(-3.7, 1.3, -1.3), Color("ffa24c"), 1.3, 4.5, true],
		[Vector3(0.6, 3.6, -5.6), Color("7fa6e8"), 1.5, 8.0, false], [Vector3(1.2, 3.4, -10.4), Color("7fa6e8"), 1.2, 8.0, false],
		[Vector3(4.0, 2.2, -4.0), Color("ffb060"), 1.7, 3.8, true], [Vector3(3.9, 2.2, -10.0), Color("ffb060"), 2.0, 4.0, true], [Vector3(0.0, 2.7, -19.3), Color("ffb060"), 2.6, 4.8, true],
		[Vector3(-5.6, 2.2, -19.5), Color("ffb060"), 1.9, 3.8, true], [Vector3(-15.7, 2.4, -14.6), Color("ffb060"), 3.2, 5.5, true],
		[Vector3(0.9, 3.4, -16.2), Color("86a8e0"), 1.5, 7.5, false], [Vector3(-9.0, 3.6, -16.6), Color("7fa6e8"), 1.5, 8.5, false]]:
		var o: OmniLight3D = OmniLight3D.new()
		o.position = l[0]
		o.light_color = l[1]
		o.light_energy = l[2]
		o.omni_range = l[3]
		o.omni_attenuation = 1.2
		add_child(o)
		if l[4]:
			_lampu.append([o, l[2], o.position.x])
