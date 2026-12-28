extends RefCounted
## Pembuat model low poly lewat kode. Semua bidang rata, dan satu model satu gambar.
## Sisi luar tiap segitiga ditentukan dari petunjuk arah, jadi urutan titik tidak penting.

## Sel 0 sampai 15. Sesudahnya milik tiap tokoh dan tempat, lihat tools/art/bedah/sel/.
enum Sel { POLOS, TULANG, MUKA, LANTAI, PANEL, DAGING, KULIT, WAJAH, KAIN, BATU, LABEL, KACA, TIRAI, BELAKANG }

var sel: int = Sel.POLOS
var warna: Color = Color.WHITE
## Banyaknya ulangan tekstur tiap meter.
var skala: float = 3.0
## Bila diisi: fungsi (titik, arah bidang) -> UV, dan sel diganti sel_khusus saat berlaku.
var uv_khusus: Callable = Callable()

var _v: PackedVector3Array = PackedVector3Array()
var _n: PackedVector3Array = PackedVector3Array()
var _c: PackedColorArray = PackedColorArray()
var _uv: PackedVector2Array = PackedVector2Array()
var _s: PackedVector2Array = PackedVector2Array()


func pakai(sel_baru: int, warna_baru: Color = Color.WHITE, skala_baru: float = 3.0) -> void:
	sel = sel_baru
	warna = warna_baru
	skala = skala_baru


func segitiga(a: Vector3, b: Vector3, c: Vector3, luar: Vector3, wa: Color = warna, wb: Color = warna, wc: Color = warna) -> void:
	var n: Vector3 = (b - a).cross(c - a)
	if n.length_squared() < 1e-14:
		return
	n = n.normalized()
	if n.dot(luar) < 0.0:
		var t: Vector3 = b
		b = c
		c = t
		var w: Color = wb
		wb = wc
		wc = w
		n = -n
	# Godot menganggap urutan searah jarum jam sebagai sisi depan.
	_titik(a, n, wa)
	_titik(c, n, wc)
	_titik(b, n, wb)


func _titik(p: Vector3, n: Vector3, w: Color) -> void:
	_v.append(p)
	_n.append(n)
	_c.append(w)
	if uv_khusus.is_valid():
		var u: Vector3 = uv_khusus.call(p, n)
		_uv.append(Vector2(u.x, u.y))
		_s.append(Vector2(u.z, 0.0))
		return
	var k: Vector3 = n.abs()
	var uv: Vector2 = Vector2(p.x, -p.y)
	if k.y > k.x and k.y > k.z:
		uv = Vector2(p.x, p.z)
	elif k.x > k.z:
		uv = Vector2(p.z, -p.y)
	_uv.append(uv * skala)
	_s.append(Vector2(float(sel), 0.0))


func segiempat(a: Vector3, b: Vector3, c: Vector3, d: Vector3, luar: Vector3, wa: Color = warna, wb: Color = warna, wc: Color = warna, wd: Color = warna) -> void:
	segitiga(a, b, c, luar, wa, wb, wc)
	segitiga(a, c, d, luar, wa, wc, wd)


func _tengah(r: PackedVector3Array) -> Vector3:
	var t: Vector3 = Vector3.ZERO
	for p: Vector3 in r:
		t += p
	return t / float(r.size())


## Menyambung deretan cincin titik menjadi satu badan. gelap: pengali terang tiap cincin.
func sambung(cincin: Array[PackedVector3Array], gelap: Array[float] = [], tutup: bool = true) -> void:
	for i: int in cincin.size() - 1:
		var a: PackedVector3Array = cincin[i]
		var b: PackedVector3Array = cincin[i + 1]
		var pusat: Vector3 = (_tengah(a) + _tengah(b)) * 0.5
		var wa: Color = _redup(gelap[i] if i < gelap.size() else 1.0)
		var wb: Color = _redup(gelap[i + 1] if i + 1 < gelap.size() else 1.0)
		var n: int = a.size()
		for k: int in n:
			var l: int = (k + 1) % n
			segiempat(a[k], a[l], b[l], b[k], (a[k] + a[l] + b[l] + b[k]) * 0.25 - pusat, wa, wa, wb, wb)
	if tutup:
		var t: int = cincin.size() - 1
		_tutup(cincin[0], _tengah(cincin[0]) - _tengah(cincin[1]), _redup(gelap[0] if not gelap.is_empty() else 1.0))
		_tutup(cincin[t], _tengah(cincin[t]) - _tengah(cincin[t - 1]), _redup(gelap[t] if t < gelap.size() else 1.0))


func _tutup(r: PackedVector3Array, luar: Vector3, w: Color) -> void:
	for k: int in range(1, r.size() - 1):
		segitiga(r[0], r[k], r[k + 1], luar, w, w, w)


func _redup(k: float) -> Color:
	return Color(warna.r * k, warna.g * k, warna.b * k, warna.a)


static func cincin(pusat: Vector3, sumbu: Vector3, rx: float, rz: float, sisi: int, acuan: Vector3 = Vector3.FORWARD, putar: float = 0.0) -> PackedVector3Array:
	var y: Vector3 = sumbu.normalized()
	var z: Vector3 = acuan - y * acuan.dot(y)
	z = z.normalized() if z.length() > 0.05 else y.cross(Vector3.RIGHT).normalized()
	var x: Vector3 = y.cross(z)
	var r: PackedVector3Array = PackedVector3Array()
	for k: int in sisi:
		var s: float = TAU * (float(k) + 0.5) / float(sisi) + putar
		r.append(pusat + x * cos(s) * rx + z * sin(s) * rz)
	return r


## Batang dari a ke b. bentuk berisi [letak 0..1, jari-jari].
func batang(a: Vector3, b: Vector3, bentuk: Array, sisi: int = 5, gelap: Array[float] = []) -> void:
	var c: Array[PackedVector3Array] = []
	for s: Array in bentuk:
		c.append(cincin(a.lerp(b, float(s[0])), b - a, float(s[1]), float(s[2]) if s.size() > 2 else float(s[1]), sisi))
	var kayu: bool = false
	if serat and a.distance_squared_to(b) > 1e-8:
		var y: Vector3 = (b - a).normalized()
		var x: Vector3 = y.cross(Vector3.BACK if absf(y.z) < 0.8 else Vector3.RIGHT).normalized()
		var r: float = float(bentuk[0][1]) * 2.0
		kayu = _serat((a + b) * 0.5, Basis(x, y, x.cross(y)).inverse(), Vector3(r, maxf(a.distance_to(b), r * 1.1), r))
	sambung(c, gelap)
	if kayu:
		uv_khusus = Callable()


## Tulang panjang: kedua ujung membesar, tengahnya ramping.
func tulang(a: Vector3, b: Vector3, r: float, ujung: float = 1.75, sisi: int = 5) -> void:
	batang(a, b, [[0.0, r * ujung * 0.7], [0.06, r * ujung], [0.17, r * 1.05], [0.5, r * 0.82], [0.83, r * 1.05], [0.94, r * ujung * 0.95], [1.0, r * ujung * 0.65]], sisi, [0.8, 1.0, 0.86, 1.0, 0.86, 1.0, 0.8])


## Bila true, balok dan batang kayu (sel LANTAI atau PANEL) memakai papan polos di sel 49:
## seratnya searah panjang dan tanpa sambungan melintang. Sambungan melintang di sebuah
## balok terbaca sebagai bata.
var serat: bool = false

func _serat(pusat: Vector3, balik: Basis, ukuran: Vector3) -> bool:
	if not serat or uv_khusus.is_valid() or not (sel == Sel.LANTAI or sel == Sel.PANEL):
		return false
	var g: int = ukuran.max_axis_index()
	var geser: float = fposmod(sin(pusat.x * 12.7 + pusat.y * 7.3 + pusat.z * 31.1) * 437.5, 1.0)
	var papan: Vector2 = Vector2(2.0, 19.0) if geser < 0.5 else Vector2(68.0, 15.0)
	uv_khusus = func(p: Vector3, n: Vector3) -> Vector3:
		var q: Vector3 = balik * (p - pusat)
		var k: int = (balik * n).abs().max_axis_index()
		var l: int = 3 - g - k if k != g else (g + 1) % 3
		var v: float = (q[g] if k != g else q[(g + 2) % 3]) * 0.55 + geser
		if ukuran[l] > 0.4:
			return Vector3(q[l] * 0.8 + geser, v, 49.0)
		return Vector3((papan.x + papan.y * clampf(q[l] / ukuran[l] + 0.5, 0.0, 1.0)) / 128.0, v, 49.0)
	return true


func balok(pusat: Vector3, ukuran: Vector3, putar: Basis = Basis.IDENTITY, kecil: float = 1.0) -> void:
	var kayu: bool = _serat(pusat, putar.inverse(), ukuran)
	var h: Vector3 = ukuran * 0.5
	var c: Array[PackedVector3Array] = []
	for y: float in [-1.0, 1.0]:
		var k: float = kecil if y > 0.0 else 1.0
		var r: PackedVector3Array = PackedVector3Array()
		for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			r.append(pusat + putar * Vector3(s.x * h.x * k, y * h.y, s.y * h.z * k))
		c.append(r)
	sambung(c)
	if kayu:
		uv_khusus = Callable()


## Pelat cembung tipis dari titik tepi, ditebalkan ke dua arah.
func pelat(tepi: PackedVector3Array, tebal: Vector3) -> void:
	var a: PackedVector3Array = PackedVector3Array()
	var b: PackedVector3Array = PackedVector3Array()
	for p: Vector3 in tepi:
		a.append(p - tebal * 0.5)
		b.append(p + tebal * 0.5)
	sambung([a, b])


## Menempelkan model lain, misalnya untuk membekukan satu pose.
func tempel(lain: ArrayMesh, t: Transform3D, kali: Color = Color.WHITE) -> void:
	tempel_isi(lain.surface_get_arrays(0), t, kali)


## Sama, dari isi model yang sudah dibaca. Aman dipakai di luar utas utama.
func tempel_isi(isi: Array, t: Transform3D, kali: Color = Color.WHITE) -> void:
	_v.append_array(t * (isi[Mesh.ARRAY_VERTEX] as PackedVector3Array))
	_n.append_array(Transform3D(t.basis.orthonormalized(), Vector3.ZERO) * (isi[Mesh.ARRAY_NORMAL] as PackedVector3Array))
	_uv.append_array(isi[Mesh.ARRAY_TEX_UV])
	_s.append_array(isi[Mesh.ARRAY_TEX_UV2])
	var w: PackedColorArray = isi[Mesh.ARRAY_COLOR]
	if kali != Color.WHITE:
		# Disalin dulu: tanpa ini warna model asalnya ikut berubah.
		w = w.duplicate()
		for i: int in w.size():
			w[i] *= kali
	_c.append_array(w)


func banyak() -> int:
	return _v.size() / 3


func jadi() -> ArrayMesh:
	var isi: Array = []
	isi.resize(Mesh.ARRAY_MAX)
	isi[Mesh.ARRAY_VERTEX] = _v
	isi[Mesh.ARRAY_NORMAL] = _n
	isi[Mesh.ARRAY_COLOR] = _c
	isi[Mesh.ARRAY_TEX_UV] = _uv
	isi[Mesh.ARRAY_TEX_UV2] = _s
	var m: ArrayMesh = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, isi)
	return m


static var _lembar: Texture2D = null
## Alat periksa membaca gambarnya langsung dari berkas, tanpa menunggu impor.
static var langsung: bool = false


## Lembar tekstur beserta versi kecilnya untuk benda yang jauh.
static func lembar() -> Texture2D:
	if _lembar == null:
		var g: Image = Image.load_from_file(ProjectSettings.globalize_path("res://versi/3d-kota-bedah/art/tekstur.png")) if langsung else (load("res://versi/3d-kota-bedah/art/tekstur.png") as Texture2D).get_image()
		if g.is_compressed():
			g.decompress()
		g.generate_mipmaps()
		_lembar = ImageTexture.create_from_image(g)
	return _lembar


static func bahan(leleh: float = 0.35, nyala: float = 0.0) -> ShaderMaterial:
	var b: ShaderMaterial = ShaderMaterial.new()
	b.shader = load("res://versi/3d-kota-bedah/art/ps1.gdshader")
	b.set_shader_parameter("lembar", lembar())
	b.set_shader_parameter("leleh", leleh)
	b.set_shader_parameter("nyala", nyala)
	return b
