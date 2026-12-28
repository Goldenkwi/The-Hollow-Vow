extends Node3D
## Latar di luar gedung: malam bersalju, di kota yang mengunci gerbangnya dari luar.
## Ruangannya tidak diubah. Berkas ini hanya menaruh selapis kaca baru tepat di depan kaca
## lama, dan versi/3d-kota-bedah/art/latar.gdshader yang menggambar pemandangannya.
##
## Tiap tempat menghadap sisi kota yang berbeda:
##   galeri   lapangan gantungan. Satu jeratnya kosong, bekas milik pemain.
##   bangsal  kuburan di punggung bukit.
##   lorong   tanah kuburan yang sama, dilihat dari mulut parit.
##   teater   deret rumah kanal yang mengerek jasad, dan kota di balik gerbang.
##
## Dipakai satu baris sesudah panggungnya siap:
##   panggung.add_child(Latar.new().untuk(panggung))
##
## Pemandangan yang sama dipakai di balik tulisan pembuka dan penutup, lewat untuk_layar().

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Galeri := preload("res://versi/3d-kota-bedah/scripts/sim/tempat/galeri.gd")
const Bangsal := preload("res://versi/3d-kota-bedah/scripts/sim/tempat/bangsal.gd")
const Teater := preload("res://versi/3d-kota-bedah/scripts/sim/teater.gd")

## Urutannya sama dengan daftar corak di latar.gdshader.
enum Corak { PALANG, BUNDAR, TIMAH, PAPAN, PECAH, TERBUKA, SALJU }

## Kunci di sini adalah nama uniform di latar.gdshader. Letak palang harus sama dengan
## palang asli tiap jendela: tegak dari garis tengahnya, datar dari ambangnya.
const SUASANA: Dictionary = {
	# Tiang gantungannya diletakkan supaya jerat yang kosong tepat di satu petak kaca saat
	# cerita dimulai. Itu hal pertama yang terlihat di luar jendela.
	"galeri": {
		"depan": 2, "angkat": 1.9, "gantung": Vector2(-2.7, 8.0), "bulan": Vector3(-0.676, 0.225, 0.676),
		"langit_bawah": Color("6488be"), "langit_atas": Color("2c4e8c"),
		"tegak": Vector4(-0.24, 0.24, 99.0, 99.0), "datar": Vector4(0.5, 1.0, 1.5, 1.95),
		"palang": 0.025, "maju": 0.01,
	},
	"bangsal": {
		"depan": 1, "bukit": 2.9, "bulan": Vector3(0.8, 0.2, 0.17),
		"langit_bawah": Color("708ca8"), "langit_atas": Color("304a68"),
		"tegak": Vector4(0.0, 99.0, 99.0, 99.0), "datar": Vector4(0.37, 0.75, 1.15, 99.0),
		"palang": 0.024, "maju": 0.01,
	},
	"lorong": {
		"depan": 1, "bukit": 0.5, "parit": -2.8, "bulan": Vector3(-0.4, 0.3, 0.85),
		"langit_bawah": Color("46968c"), "langit_atas": Color("1a3e42"),
	},
	"teater": {
		"depan": 0, "angkat": 5.2, "bulan": Vector3(0.019, 0.1, -1.0),
		"langit_bawah": Color("589e92"), "langit_atas": Color("1c4850"),
		"tegak": Vector4(-0.36, 0.36, 99.0, 99.0), "datar": Vector4(0.4375, 1.1875, 1.9375, 2.6875),
		"palang": 0.036, "maju": 0.005,
	},
}

## Pemandangan di balik tulisan pembuka dan penutup. Waktu subuh jerat di tengah terisi, dan
## itu dia. Sesudahnya jerat itu kosong, sama seperti yang terlihat dari jendela galeri.
## Setiap baris menulis semua kunci, supaya tidak ada sisa dari pemandangan sebelumnya.
const LAYAR: Dictionary = {
	"subuh": {
		"depan": 2, "angkat": -1.5, "bukit": 2.0, "terisi": 1.0, "ramai": 1.0, "bulan": Vector3(0.25, 0.12, -0.96),
		"surya": 1.0, "langit_bawah": Color("b8846e"), "langit_atas": Color("3b4c74"),
	},
	"siang": {
		"depan": 2, "angkat": -1.5, "bukit": 2.0, "terisi": 0.0, "ramai": 0.0, "bulan": Vector3(0.0, 0.3, 0.95),
		"surya": 0.0, "langit_bawah": Color("98a3b0"), "langit_atas": Color("6a7a90"),
	},
	"kuburan": {
		"depan": 1, "angkat": -1.5, "bukit": 2.0, "terisi": 0.0, "ramai": 0.0, "bulan": Vector3(0.0, 0.3, 0.95),
		"surya": 0.0, "langit_bawah": Color("7f8f72"), "langit_atas": Color("3a5048"),
	},
	"kota": {
		"depan": 0, "angkat": 0.0, "bukit": 2.0, "terisi": 0.0, "ramai": 0.0, "bulan": Vector3(-0.33, 0.31, -0.9),
		"surya": 0.0, "langit_bawah": Color("5a78a4"), "langit_atas": Color("24406e"),
	},
	"malam": {
		"depan": 2, "angkat": -1.5, "bukit": 2.0, "terisi": 0.0, "ramai": 0.0, "bulan": Vector3(0.0, 0.269, -0.963),
		"surya": 0.0, "langit_bawah": Color("6488be"), "langit_atas": Color("2c4e8c"),
	},
	# Biru tua yang sama dengan langit di balik gerbang teater, yang baru saja dilewati.
	"kota_tidur": {
		"depan": 0, "angkat": 0.0, "bukit": 2.0, "terisi": 0.0, "ramai": 0.0, "bulan": Vector3(0.4, 0.31, -0.86),
		"surya": 0.0, "langit_bawah": Color("3a5488"), "langit_atas": Color("121c44"),
	},
	"sebelum_subuh": {
		"depan": 2, "angkat": -1.5, "bukit": 2.0, "terisi": 0.0, "ramai": 0.0, "bulan": Vector3(0.0, 0.3, 0.95),
		"surya": 0.0, "langit_bawah": Color("6a7090"), "langit_atas": Color("26345a"),
	},
	"subuh_kosong": {
		"depan": 2, "angkat": -1.5, "bukit": 2.0, "terisi": 0.0, "ramai": 0.0, "bulan": Vector3(0.25, 0.12, -0.96),
		"surya": 1.0, "langit_bawah": Color("b8846e"), "langit_atas": Color("3b4c74"),
	},
}
## Halaman penutup yang masih di dalam teater: meja yang kosong dilihat dari atas gerbang,
## lalu penonton yang kembali diam. Tiap baris berisi letak kamera di awal dan di akhir,
## lalu titik yang dilihatnya di awal dan di akhir.
const DALAM: Dictionary = {
	"meja_kosong": [Vector3(0.0, 6.2, -12.5), Vector3(0.0, 5.3, -10.0), Vector3(0.0, 1.65, 0.0), Vector3(0.0, 1.4, 0.0)],
	"penonton_diam": [Vector3(0.6, 2.25, 4.2), Vector3(0.2, 2.25, 3.6), Vector3(-10.8, 2.9, -10.8), Vector3(-10.8, 3.3, -10.8)],
}
const DALAM_FOV: float = 52.0
## Satu nama untuk tiap halaman di naskah.gd: kunci LAYAR atau DALAM. Kosong: tetap hitam.
const PEMBUKA: Array[String] = ["subuh", "siang", "kuburan", "kota", "malam"]
const PENUTUP: Array[String] = ["meja_kosong", "penonton_diam", "kota_tidur", "sebelum_subuh", "subuh_kosong"]
## Tengah lapangan gantungan yang dipakai layar itu, jauh dari semua tempat. Tiangnya
## berulang tiap 26 m, dan salah satunya tepat di sini.
const LAYAR_DI: Vector3 = Vector3(287.0, 0.0, 0.0)
const LAYAR_FOV: float = 44.0

var bahan: ShaderMaterial = null
## Tiap bukaan ke luar: {di: Transform3D, tepi: PackedVector2Array, corak: Corak}.
var jendela: Array[Dictionary] = []
var nama_tempat: String = ""

var _tempat: Node3D = null
var _kaca: Adonan = null


## Membuat latar untuk satu tempat yang sudah siap. Tempat yang tidak dikenal dibiarkan.
func untuk(tempat: Node3D) -> Node3D:
	_tempat = tempat
	name = "Latar"
	nama_tempat = (tempat.get_script() as GDScript).resource_path.get_file().get_basename()
	if nama_tempat == "panggung":
		nama_tempat = "teater"
	if not SUASANA.has(nama_tempat):
		return self
	_siapkan()
	_atur(SUASANA[nama_tempat])
	match nama_tempat:
		"galeri":
			_galeri()
		"bangsal":
			_bangsal()
		"lorong":
			_lorong()
		"teater":
			_teater()
	_pasang(_kaca, bahan)
	_samakan()
	return self


## Selembar pemandangan untuk layar pembuka dan penutup, dilihat dari mata().
func untuk_layar() -> Node3D:
	name = "LatarLayar"
	_siapkan()
	bahan.set_shader_parameter("getar", 0.0)
	_buka(LAYAR_DI + Vector3(0.0, 0.0, -1.0), Vector3.BACK, PackedVector2Array([Vector2(-2.4, 0.6), Vector2(2.4, 0.6), Vector2(2.4, 3.2), Vector2(-2.4, 3.2)]), Corak.TERBUKA, 1.0)
	_pasang(_kaca, bahan)
	return self


## Mengganti pemandangan di lembar itu. nama: salah satu kunci LAYAR.
func ganti(nama: String) -> void:
	_atur(LAYAR[nama])


## Letak kamera untuk satu halaman, t detik sejak pemandangannya muncul. Di luar gedung ia
## setinggi orang di tengah kerumunan dan sedikit mendongak. Di mana pun ia bergeser pelan
## sekali supaya jaraknya terasa. nama: kunci LAYAR atau DALAM.
static func mata(t: float, nama: String = "") -> Transform3D:
	var u: float = 1.0 - exp(-t * 0.12)
	if DALAM.has(nama):
		var isi: Array = DALAM[nama]
		var di: Vector3 = (isi[0] as Vector3).lerp(isi[1], u)
		return Transform3D(Basis.looking_at((isi[2] as Vector3).lerp(isi[3], u) - di), di)
	return Transform3D(Basis(Vector3.RIGHT, deg_to_rad(7.0)), LAYAR_DI + Vector3(lerpf(-0.2, 0.15, u), 1.65, lerpf(0.2, -0.2, u)))


func _siapkan() -> void:
	bahan = ShaderMaterial.new()
	bahan.shader = load("res://versi/3d-kota-bedah/art/latar.gdshader")
	_kaca = Adonan.new()


func _atur(isi: Dictionary) -> void:
	for k: String in isi:
		bahan.set_shader_parameter(k, isi[k])
	bahan.set_shader_parameter("bulan", (isi["bulan"] as Vector3).normalized())


func _process(_dt: float) -> void:
	_samakan()


## Ukuran petak layar mengikuti bahan ruangannya, yang diatur ulang saat jendela berubah.
func _samakan() -> void:
	if bahan == null or _tempat == null:
		return
	var b: ShaderMaterial = _tempat.get("bahan") as ShaderMaterial
	if b == null:
		return
	for k: String in ["petak", "getar"]:
		var isi: Variant = b.get_shader_parameter(k)
		if isi != null:
			bahan.set_shader_parameter(k, isi)


## Lapisan ini tidak pernah membuat bayangan. Kalau membuat, sinar bulan ikut tertutup.
func _pasang(a: Adonan, b: Material) -> void:
	if a.banyak() == 0:
		return
	var m: MeshInstance3D = MeshInstance3D.new()
	m.mesh = a.jadi()
	m.material_override = b
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)


## Ketetapan milik gambar tempatnya, supaya bentuk jendela tidak ditulis dua kali.
func _ketetapan(kunci: String, cadangan: Variant) -> Variant:
	return (_tempat.get_script() as GDScript).get_script_constant_map().get(kunci, cadangan)


## Satu bukaan. di: garis tengah jendela di bidang kaca baru, n: arah ke dalam ruangan,
## tepi: titik bingkainya di bidang itu (x ke samping, y ke atas).
func _buka(di: Vector3, n: Vector3, tepi: PackedVector2Array, corak: Corak, terang: float, lebih: float = 1.012) -> void:
	var t: Transform3D = Transform3D(Basis(Vector3.UP.cross(n), Vector3.UP, n), di)
	var pusat: Vector2 = Vector2.ZERO
	var bawah: float = INF
	for p: Vector2 in tepi:
		pusat += p / float(tepi.size())
		bawah = minf(bawah, p.y)
	# Dilebihkan sedikit supaya tepinya terbenam di kusen dan kaca lama tidak mengintip.
	var luar: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in tepi:
		luar.append(pusat + (p - pusat) * lebih)
	var w: Color = Color(terang / 1.5, float(corak) / 8.0, float(jendela.size() % 16) / 16.0)
	var balik: Transform3D = t.affine_inverse()
	_kaca.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3:
		var q: Vector3 = balik * p
		return Vector3(q.x, q.y - bawah, 1.0 if Vector2(q.x, q.y).distance_to(pusat) < 0.001 else 0.0)
	for i: int in luar.size():
		var a: Vector2 = luar[i]
		var b: Vector2 = luar[(i + 1) % luar.size()]
		_kaca.segitiga(t * Vector3(pusat.x, pusat.y, 0.0), t * Vector3(a.x, a.y, 0.0), t * Vector3(b.x, b.y, 0.0), n, w, w, w)
	_kaca.uv_khusus = Callable()
	jendela.append({"di": t, "tepi": luar, "corak": corak})


# --- Bukaan tiap tempat ----------------------------------------------------------------

## Semua jendelanya menghadap halaman di sebelah dalam belokan.
func _galeri() -> void:
	var tepi: PackedVector2Array = PackedVector2Array(_ketetapan("JENDELA", [Vector2(-0.72, 2.5), Vector2(0.72, 2.5), Vector2(0.72, 4.35), Vector2(0.5, 4.75), Vector2(0.0, 4.98), Vector2(-0.5, 4.75), Vector2(-0.72, 4.35)]))
	for i: int in 4:
		var z: float = (float(Galeri.TIANG_Z[i]) + float(Galeri.TIANG_Z[i + 1])) * 0.5
		_buka(Vector3(-Galeri.TEPI_X - 0.3, 0.0, z), Vector3.RIGHT, tepi, Corak.PALANG, 1.0)
	for i: int in range(3, Galeri.TIANG_X.size() - 1):
		var x: float = (float(Galeri.TIANG_X[i]) + float(Galeri.TIANG_X[i + 1])) * 0.5
		_buka(Vector3(x, 0.0, Galeri.BELOK + 0.3), Vector3.FORWARD, tepi, Corak.PALANG, 1.0)


func _bangsal() -> void:
	var tepi: PackedVector2Array = PackedVector2Array([Vector2(0.65, 2.25), Vector2(0.65, 3.4), Vector2(0.48, 3.8), Vector2(0.0, 4.05), Vector2(-0.48, 3.8), Vector2(-0.65, 3.4), Vector2(-0.65, 2.25)])
	var dipapan: Array = _ketetapan("DIPAPAN", [])
	for s: float in [-1.0, 1.0]:
		for i: int in roundi((Bangsal.DEPAN - Bangsal.BELAKANG) / Bangsal.RUAS):
			# Bulannya di sisi kanan, jadi jendela kiri lebih redup.
			var terang: float = 1.1 if s > 0.0 else 0.8
			_buka(Vector3(s * (Bangsal.LEBAR + 0.28), 0.0, Bangsal.tengah_ruas(i)), Vector3(-s, 0.0, 0.0), tepi, Corak.PALANG, 0.5 if dipapan.has([s, i]) else terang)
	# Jendela lancip di atas pintu ujung.
	var lancip: PackedVector2Array = PackedVector2Array([Vector2(-0.82, -0.78), Vector2(0.82, -0.78), Vector2(0.82, 0.12), Vector2(0.6, 0.62), Vector2(0.0, 1.06), Vector2(-0.6, 0.62), Vector2(-0.82, 0.12)])
	_buka(Vector3(0.0, 4.62, Bangsal.BELAKANG + 0.08), Vector3.BACK, lancip, Corak.TIMAH, 1.05)


## Lorong ada di bawah tanah. Satu-satunya jalan ke luar adalah mulut parit di belakang
## jeruji, tempat air cucian mengalir ke kuburan.
func _lorong() -> void:
	_buka(Vector3(2.8, 0.0, 0.88), Vector3.FORWARD, PackedVector2Array([Vector2(-0.4, 0.0), Vector2(0.4, 0.0), Vector2(0.4, 1.8), Vector2(-0.4, 1.8)]), Corak.TERBUKA, 1.0)


func _teater() -> void:
	var l: float = Teater.luar_dinding()
	var lubang: PackedVector2Array = _lengkung(1.25, 5.3, 7.9, 9.05, 6)
	var kaca: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in lubang:
		kaca.append(Vector2(0.0, 7.175) + (p - Vector2(0.0, 7.175)) * 0.86)
	var terang: Array[float] = [0.0, 0.75, 0.95, 1.2, 0.0, 1.15, 1.0, 0.7]
	for i: int in Teater.SISI:
		if i == Teater.PINTU or i == Teater.GERBANG:
			continue
		var k: Vector2 = Teater.arah_sisi(i)
		var corak: Corak = Corak.PALANG
		if i == 1 or i == 7:
			corak = Corak.PAPAN
		elif i == 6:
			corak = Corak.PECAH
		_buka(Vector3(k.x, 0.0, k.y) * (l + 0.455), Vector3(-k.x, 0.0, -k.y), kaca, corak, terang[i], 1.017)
	# Jendela bundar di atas gerbang.
	var bundar: PackedVector2Array = PackedVector2Array()
	for k: int in 12:
		bundar.append(Vector2.from_angle(TAU * float(k) / 12.0) * 1.12)
	_buka(Vector3(0.0, 7.8, -l + 0.05), Vector3.BACK, bundar, Corak.BUNDAR, 1.15)
	# Di mulut gerbang tidak ada kaca. Yang ditambahkan hanya salju yang jatuh di luarnya.
	_buka(Vector3(0.0, 0.0, -l - 1.12), Vector3.BACK, _lengkung(Teater.GERBANG_LUBANG * 0.5, 0.0, 3.35, Teater.GERBANG_TINGGI, 8), Corak.SALJU, 1.0, 1.02)
	_salju_gerbang()


## Lubang berpuncak lengkung, urutan titiknya sama dengan lengkung() di panggung.gd.
static func _lengkung(w: float, bawah: float, duduk: float, puncak: float, n: int) -> PackedVector2Array:
	var t: PackedVector2Array = PackedVector2Array([Vector2(-w, bawah)])
	for i: int in n + 1:
		var s: float = PI * (1.0 - float(i) / float(n))
		t.append(Vector2(cos(s) * w, duduk + sin(s) * (puncak - duduk)))
	t.append(Vector2(w, bawah))
	return t


# --- Salju di balik gerbang ---------------------------------------------------------------

static func _acak(n: float) -> float:
	return fposmod(sin(n * 12.9898 + 4.1) * 43758.5453, 1.0)


## Warna yang tampak di layar, untuk bahan yang tidak terkena cahaya. Alpha 0: tidak goyang.
static func _layar(hex: String) -> Color:
	var w: Color = Color(hex).srgb_to_linear() * 1.35
	return Color(minf(w.r, 1.0), minf(w.g, 1.0), minf(w.b, 1.0), 0.0)


## Kota di balik gerbang dibuat dari model (panggung.gd, _malam), jadi saljunya juga model:
## pelataran, dermaga, tonggak, dan atap. Letak dan ukuran rumahnya mengikuti _malam().
func _salju_gerbang() -> void:
	var nyala: Material = _tempat.get("bahan_nyala") as Material
	if nyala == null:
		return
	var a: Adonan = Adonan.new()
	# Pelatarannya rata tanpa bekas kaki. Tidak ada yang datang sejak gerbangnya dikunci.
	var salju: Color = _layar("9db2de")
	a.pakai(Adonan.Sel.POLOS, salju, 0.4)
	for i: int in range(-8, 8):
		for j: int in 6:
			var p: Array[Vector3] = []
			var w: Array[Color] = []
			for s: Vector2 in [Vector2(i, j), Vector2(i + 1, j), Vector2(i + 1, j + 1), Vector2(i, j + 1)]:
				var x: float = s.x * 0.85
				var z: float = -16.42 - s.y * 0.87
				p.append(Vector3(x, 0.015 + 0.05 * _acak(x * 3.1 + z * 7.7) + 0.05 * smoothstep(3.0, 6.5, absf(x)), z))
				var t: float = clampf(1.0 - absf(x) / 7.4, 0.16, 1.0) * (0.84 + 0.16 * _acak(x * 5.0 + z * 11.0))
				w.append(Color(salju.r * t, salju.g * t, salju.b * t, 0.0))
			a.segiempat(p[0], p[1], p[2], p[3], Vector3.UP, w[0], w[1], w[2], w[3])
	a.pakai(Adonan.Sel.POLOS, _layar("8194c4"), 0.4)
	a.balok(Vector3(0.0, 0.05, -21.6), Vector3(14.0, 0.12, 0.4))
	for x: float in [-3.2, -1.1, 1.3, 3.4]:
		a.batang(Vector3(x, 0.8, -21.3), Vector3(x, 1.0, -21.3), [[0.0, 0.17], [0.45, 0.16], [1.0, 0.04]], 6)
	for k: int in 9:
		var f: float = float(k)
		_salju_atap(a, Vector3(-13.4 + 3.25 * f + 0.5 * _acak(f), -1.2, -30.0), 2.5 + _acak(f * 2.2) * 0.7, 2.5 + _acak(f * 5.1), k + 3, _layar("7d90c2"))
	for k: int in 11:
		var f: float = float(k)
		_salju_atap(a, Vector3(-17.0 + 3.3 * f, -1.2, -35.0), 2.9 + _acak(f) * 0.8, 3.1 + 1.1 * _acak(f * 3.7), k, _layar("5a6ea2"))
	_pasang(a, nyala)


## Salju di tepi atap satu rumah. Bentuknya mengikuti _rumah() di panggung.gd: atap
## lonceng bila nomornya bersisa 2 dibagi 4, selain itu atap tangga.
func _salju_atap(a: Adonan, p: Vector3, w: float, tinggi: float, nomor: int, warna: Color) -> void:
	var h: float = w * 0.5
	var tepi: Array[Vector2] = [Vector2(1.0, 0.0), Vector2(0.86, 0.0), Vector2(0.86, 0.34), Vector2(0.64, 0.34), Vector2(0.64, 0.68), Vector2(0.42, 0.68), Vector2(0.42, 1.02), Vector2(0.2, 1.02), Vector2(0.2, 1.36), Vector2(0.0, 1.36)]
	if nomor % 4 == 2:
		tepi = [Vector2(1.0, 0.0), Vector2(0.62, 0.55), Vector2(0.5, 1.1), Vector2(0.12, 1.45), Vector2(0.0, 1.45)]
	a.pakai(Adonan.Sel.POLOS, warna, 0.4)
	for s: float in [-1.0, 1.0]:
		for i: int in tepi.size() - 1:
			var u: Vector2 = tepi[i]
			var v: Vector2 = tepi[i + 1]
			# Sisi tangga yang tegak lurus tidak menahan salju.
			if absf(u.x - v.x) < 0.01:
				continue
			var q: Vector3 = p + Vector3(s * u.x * h, tinggi + u.y, 0.06)
			var r: Vector3 = p + Vector3(s * v.x * h, tinggi + v.y, 0.06)
			a.segiempat(q + Vector3(0.0, -0.03, 0.0), r + Vector3(0.0, -0.03, 0.0), r + Vector3(0.0, 0.13, 0.0), q + Vector3(0.0, 0.13, 0.0), Vector3.BACK)
	a.balok(p + Vector3(h * 0.55, tinggi + 1.35, -0.1), Vector3(0.34, 0.12, 0.14))
