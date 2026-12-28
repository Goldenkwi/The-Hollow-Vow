extends Node3D
## Memasang potongan badan menurut pose. Siku dan lutut dihitung dari letak tangan dan
## kaki. Pose adalah sebelas Vector3; di dalam pose, z positif berarti ke depan.
##
## Sudut dalam derajat: x condong ke depan, y menoleh ke kiri, z miring ke kiri.
## LAIN.x: 1 tangan kiri ikut memegang senjata, -1 sikunya terbuka ke samping untuk bersedekap.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")

enum { PINGGUL, PINGGUL_R, BADAN_R, KEPALA_R, TANGAN_KA, TANGAN_KI, KAKI_KA, KAKI_KI, TELAPAK, BILAH, LAIN }

## Tokoh ada di lapis 1 dan 2. Lampu lapis 2 hanya menyinari tokoh.
const LAPIS: int = 3

const DASAR: Array[Vector3] = [
	Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3(0.05, -0.45, 0.08), Vector3(-0.05, -0.45, 0.08),
	Vector3(0.12, 0.075, 0.0), Vector3(-0.12, 0.075, 0.0), Vector3.ZERO, Vector3(0, -0.6, 1), Vector3.ZERO]
const NAMA: Dictionary = {
	"pinggul": PINGGUL, "pinggul_r": PINGGUL_R, "badan": BADAN_R, "kepala": KEPALA_R, "ka": TANGAN_KA, "ki": TANGAN_KI,
	"kaki_ka": KAKI_KA, "kaki_ki": KAKI_KI, "telapak": TELAPAK, "bilah": BILAH, "lain": LAIN}

var ukuran: Dictionary = {}
var bagian: Dictionary = {}
var bahan: ShaderMaterial = null
var kini: Array[Vector3] = DASAR.duplicate()
## Putaran seluruh badan di sekitar pinggul, untuk salto. Dalam radian, maju positif.
var salto: float = 0.0
## Letak pangkal dan ujung senjata di ruang dunia, untuk jejak tebasan.
var pangkal: Vector3 = Vector3.ZERO
var ujung: Vector3 = Vector3.ZERO
var panjang_senjata: float = 1.0
## Potongan tambahan yang menempel di potongan lain, misalnya lentera dan jubah.
## nama -> {"pada": potongan induk, atau "akar" bila diam di lantai, "di": Vector3 di dalam
## induk, "condong": true bila yang di akar miring ke samping sebesar TELAPAK.z derajat, "lantai": true bila tidak boleh tenggelam di bawah lantai, "angkat": true bila diputar ke depan sebesar LAIN.z derajat, "ikut": 0 tergantung
## "reaksi": [putaran derajat menurut LAIN.z, putaran menurut TELAPAK.z] untuk lengan tambahan,
## lurus ke bawah sampai 1 kaku mengikuti induk, "ayun": seberapa mudah bergoyang, "dorong": ikut
## terangkat sejauh itu oleh paha yang paling maju, "tanpa_bayangan": bayangannya tidak dibuat}
var gantung: Dictionary = {}
var _goyang: Dictionary = {}
## Tinggi lantai di bawah badan, dihitung dari titik nol sosok. Nol saat berpijak, negatif
## saat melompat. Dipakai bayangan sentuh.
var alas: float = 0.0
## nama potongan -> cakram gelap di lantai. "panggul" untuk seluruh badan.
var _sentuh: Dictionary = {}
static var _cakram: Array[ArrayMesh] = []
static var _bahan_sentuh: StandardMaterial3D = null


func siapkan(potongan: Dictionary, ukuran_badan: Dictionary, gantungan: Dictionary = {}) -> void:
	ukuran = ukuran_badan
	gantung = gantungan
	bahan = Adonan.bahan(0.0)
	bahan.set_shader_parameter("lunak", 1.0)
	for nama: String in potongan:
		var m: MeshInstance3D = MeshInstance3D.new()
		m.mesh = potongan[nama]
		m.material_override = bahan
		m.layers = LAPIS
		add_child(m)
		bagian[nama] = m
	_siapkan_sentuh()
	for nama: String in gantung:
		_goyang[nama] = [Vector2.ZERO, Vector2.ZERO, Vector3.INF]
		if (gantung[nama] as Dictionary).has("tanpa_bayangan"):
			(bagian[nama] as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if (gantung[nama] as Dictionary).has("lampu"):
			var l: Array = gantung[nama]["lampu"]
			var o: OmniLight3D = OmniLight3D.new()
			o.position = l[0]
			o.light_color = l[1]
			o.light_energy = l[2]
			o.omni_range = l[3]
			o.omni_attenuation = 1.4
			(bagian[nama] as Node3D).add_child(o)


## Cakram yang gelap di tengah dan habis di tepi. pekat: kegelapan tengahnya.
static func _buat_cakram(pekat: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cincin: Array = [[0.0, pekat], [0.45, pekat * 0.85], [0.75, pekat * 0.4], [1.0, 0.0]]
	for i: int in 12:
		var a: Vector3 = Vector3(cos(TAU * float(i) / 12.0), 0, sin(TAU * float(i) / 12.0))
		var b: Vector3 = Vector3(cos(TAU * float(i + 1) / 12.0), 0, sin(TAU * float(i + 1) / 12.0))
		for k: int in 3:
			var d: Array = [[a, cincin[k]], [b, cincin[k]], [b, cincin[k + 1]], [a, cincin[k]], [b, cincin[k + 1]], [a, cincin[k + 1]]]
			for t: Array in d:
				st.set_color(Color(0.012, 0.01, 0.014, float(t[1][1])))
				st.add_vertex((t[0] as Vector3) * float(t[1][0]))
	return st.commit()


## Bayangan sentuh: tanpa ini telapak yang tidak kena lampu utama terlihat melayang.
func _siapkan_sentuh() -> void:
	if _cakram.is_empty():
		_cakram = [_buat_cakram(0.78), _buat_cakram(0.42)]
		_bahan_sentuh = StandardMaterial3D.new()
		_bahan_sentuh.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_bahan_sentuh.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_bahan_sentuh.cull_mode = BaseMaterial3D.CULL_DISABLED
		_bahan_sentuh.vertex_color_use_as_albedo = true
		_bahan_sentuh.disable_fog = true
		_bahan_sentuh.render_priority = -1
	for nama: String in ["panggul", "telapak_ka", "telapak_ki", "tangan_ka", "tangan_ki"]:
		if not bagian.has(nama):
			continue
		var m: MeshInstance3D = MeshInstance3D.new()
		m.mesh = _cakram[1 if nama == "panggul" else 0]
		m.material_override = _bahan_sentuh
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_sentuh[nama] = m


func _taruh_sentuh() -> void:
	var besar: float = float(ukuran["paha"]) / 0.42
	for nama: String in _sentuh:
		var t: Transform3D = (bagian[nama] as Node3D).transform
		var m: MeshInstance3D = _sentuh[nama]
		var di: Vector3 = t.origin
		var ukur: Vector2 = Vector2(0.46, 0.46) * besar
		var susut: float = clampf(1.0 + alas * 0.28, 0.3, 1.0)
		if nama != "panggul":
			var kaki: bool = nama.begins_with("telapak")
			var tinggi: float = di.y - alas - 0.075
			susut = clampf(1.12 - tinggi * (1.5 if kaki else 3.6), 0.0, 1.12)
			ukur = (Vector2(0.14, 0.23) if kaki else Vector2(0.13, 0.15)) * besar
			if kaki:
				di -= t.basis.z * 0.07 * besar
		m.visible = susut > (0.3 if nama != "panggul" else 0.08)
		if m.visible:
			var z: Vector3 = Vector3(t.basis.z.x, 0, t.basis.z.z)
			z = z.normalized() if z.length() > 0.05 else Vector3.BACK
			m.transform = Transform3D(Basis(Vector3.UP.cross(z) * ukur.x * susut, Vector3.UP, z * ukur.y * susut), Vector3(di.x, alas + float(ukuran.get("sentuh", 0.046)), di.z))


## Membesarkan potongan jadi dari satu titik, misalnya kepala dari leher atau telapak dari
## lantainya. nyala: bagian terangnya ikut menyala sendiri sebanyak itu, sedangkan rongga
## dan bayangannya tetap gelap, supaya wajah terbaca di layar kasar.
static func besarkan(m: ArrayMesh, skala: Vector3, pusat: Vector3 = Vector3.ZERO, nyala: float = 0.0) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.tempel(m, Transform3D(Basis.from_scale(skala), pusat - pusat * skala))
	if nyala > 0.0:
		for i: int in a._c.size():
			var w: Color = a._c[i]
			w.a = maxf(w.a, nyala * smoothstep(0.25, 0.9, maxf(w.r, maxf(w.g, w.b))))
			a._c[i] = w
	return a.jadi()


## Tempat lemparan berangkat: tangan kiri bila ukurannya menyebut begitu.
func tempat_lempar() -> Vector3:
	return (bagian["tangan_ki"] as Node3D).global_position if ukuran.has("lempar_kiri") else pangkal


## Menulis pose dengan nama. Yang tidak disebut memakai DASAR atau pose asal.
static func tulis(isi: Dictionary, asal: Array[Vector3] = DASAR) -> Array[Vector3]:
	var p: Array[Vector3] = asal.duplicate()
	for k: String in isi:
		p[int(NAMA[k])] = isi[k]
	return p


static func campur(a: Array[Vector3], b: Array[Vector3], u: float) -> Array[Vector3]:
	var p: Array[Vector3] = []
	for i: int in a.size():
		p.append(a[i].lerp(b[i], u))
	return p


func menuju(p: Array[Vector3], cepat: float) -> void:
	kini = campur(kini, p, clampf(cepat, 0.0, 1.0))
	pasang(kini)


static func _balik(v: Vector3) -> Vector3:
	return Vector3(v.x, v.y, -v.z)


static func _putar(d: Vector3) -> Basis:
	return Basis.from_euler(Vector3(deg_to_rad(-d.x), deg_to_rad(d.y), deg_to_rad(d.z)))


## Basis potongan yang memanjang dari a ke b, dengan sisi depannya ke arah depan.
static func arah(a: Vector3, b: Vector3, depan: Vector3) -> Basis:
	var y: Vector3 = (a - b).normalized()
	var z: Vector3 = -(depan - y * depan.dot(y))
	if z.length() < 0.01:
		z = y.cross(Vector3.RIGHT) if absf(y.x) < 0.9 else y.cross(Vector3.UP)
	z = z.normalized()
	return Basis(y.cross(z), y, z)


## Titik siku atau lutut untuk dua ruas dari a menuju b.
static func tekuk(a: Vector3, b: Vector3, l1: float, l2: float, ke: Vector3) -> Array[Vector3]:
	var d: Vector3 = b - a
	var n: float = clampf(d.length(), absf(l1 - l2) + 0.02, l1 + l2 - 0.003)
	var u: Vector3 = d.normalized() if d.length() > 0.0001 else Vector3.DOWN
	var m: float = (l1 * l1 - l2 * l2 + n * n) / (2.0 * n)
	var s: Vector3 = ke - u * ke.dot(u)
	s = s.normalized() if s.length() > 0.001 else u.cross(Vector3.RIGHT).normalized()
	return [a + u * m + s * sqrt(maxf(0.0, l1 * l1 - m * m)), a + u * n, s]


func _taruh(nama: String, b: Basis, di: Vector3) -> void:
	if bagian.has(nama):
		(bagian[nama] as Node3D).transform = Transform3D(b, di)


func pasang(p: Array[Vector3]) -> void:
	kini = p
	var g: Vector3 = Vector3(0, float(ukuran["tinggi_panggul"]), 0) + _balik(p[PINGGUL])
	var luar: Transform3D = Transform3D(Basis(Vector3.RIGHT, -salto), Vector3.ZERO)
	luar.origin = g - luar.basis * g
	var panggul: Transform3D = luar * Transform3D(_putar(p[PINGGUL_R]), g)
	var dada: Transform3D = panggul * Transform3D(_putar(p[BADAN_R]), Vector3(0, float(ukuran["pinggang"]), 0))
	var kepala: Transform3D = dada * Transform3D(_putar(p[KEPALA_R]), ukuran["leher"])
	_taruh("panggul", panggul.basis, panggul.origin)
	_taruh("dada", dada.basis, dada.origin)
	_taruh("kepala", kepala.basis, kepala.origin)
	var rahang: Transform3D = kepala * Transform3D(Basis(Vector3.RIGHT, -p[LAIN].y), Vector3(0, -0.012, 0.0))
	_taruh("rahang", rahang.basis, rahang.origin)
	# Tangan kanan dan senjata dulu, karena tangan kiri bisa ikut memegang.
	var pegang: Vector3 = Vector3.ZERO
	for s: float in [1.0, -1.0]:
		var sisi: String = "_ka" if s > 0.0 else "_ki"
		var bahu_l: Vector3 = Vector3(float(ukuran["bahu_x"]) * s, float(ukuran["bahu_y"]), 0)
		var bahu: Vector3 = dada * bahu_l
		var tuju: Vector3 = dada * (bahu_l + _balik(p[TANGAN_KA] if s > 0.0 else p[TANGAN_KI]))
		if s < 0.0 and p[LAIN].x > 0.01:
			tuju = tuju.lerp(pegang, clampf(p[LAIN].x, 0.0, 1.0))
		var ke: Vector3 = dada.basis * Vector3(0.28 * s, -0.5, 0.75).lerp(Vector3(s, -0.35, -0.1), clampf(-p[LAIN].x, 0.0, 1.0))
		var t: Array[Vector3] = tekuk(bahu, tuju, float(ukuran["lengan"]), float(ukuran["hasta"]), ke)
		_taruh("lengan" + sisi, arah(bahu, t[0], -t[2]), bahu)
		var hasta: Basis = arah(t[0], t[1], -t[2])
		_taruh("hasta" + sisi, hasta, t[0])
		if s > 0.0:
			var bilah: Vector3 = (dada.basis * _balik(p[BILAH])).normalized()
			var telapak: Vector3 = t[1] - hasta.y * float(ukuran["genggam"])
			# Punggung tangan mengikuti lengan, jari melingkari gagang.
			_taruh("tangan" + sisi, arah(t[1], telapak, bilah.cross(hasta.y).cross(bilah) * 0.4 - t[2]), t[1])
			_taruh("pedang", arah(Vector3.ZERO, bilah, (dada.basis * Vector3.FORWARD).lerp(Vector3.FORWARD, float(ukuran.get("bilah_depan", 0.0))) + bilah.cross(dada.basis.y) * 0.3 + Vector3.RIGHT * float(ukuran.get("bilah_samping", 0.0)) * bilah.z * bilah.z), telapak)
			pegang = telapak - bilah * 0.1 + hasta.y * float(ukuran["genggam"])
			pangkal = global_transform * (telapak + bilah * 0.25) if is_inside_tree() else telapak
			ujung = global_transform * (telapak + bilah * panjang_senjata) if is_inside_tree() else telapak + bilah
		else:
			_taruh("tangan" + sisi, hasta, t[1])
	# Pergelangan yang bisa lurus: LAIN.z untuk tangan kanan, TELAPAK.z untuk yang kiri,
	# dari 0 menekuk seperti modelnya sampai 1 diputar sejauh ukuran["lentur"] derajat.
	if ukuran.has("lentur"):
		var l: Vector3 = ukuran["lentur"] * (PI / 180.0)
		for s: float in [1.0, -1.0]:
			var tangan: Node3D = bagian["tangan_ka" if s > 0.0 else "tangan_ki"]
			var f: float = (p[LAIN].z if s > 0.0 else p[TELAPAK].z) * s
			tangan.basis = tangan.basis * Basis(Vector3.UP, l.y * f) * Basis(Vector3.BACK, l.z * f)
	for s: float in [1.0, -1.0]:
		var sisi: String = "_ka" if s > 0.0 else "_ki"
		var pangkal_paha: Vector3 = panggul * Vector3(float(ukuran["paha_x"]) * s, float(ukuran["paha_y"]), 0)
		var kaki: Vector3 = luar * _balik(p[KAKI_KA] if s > 0.0 else p[KAKI_KI])
		var depan: Vector3 = luar.basis * (_putar(Vector3(0, p[PINGGUL_R].y * 0.6 - 10.0 * s, 0)) * Vector3.FORWARD)
		var t: Array[Vector3] = tekuk(pangkal_paha, kaki, float(ukuran["paha"]), float(ukuran["betis"]), depan + panggul.basis * Vector3.FORWARD * 0.5)
		_taruh("paha" + sisi, arah(pangkal_paha, t[0], t[2]), pangkal_paha)
		_taruh("betis" + sisi, arah(t[0], t[1], t[2]), t[0])
		var jinjit: float = p[TELAPAK].x if s > 0.0 else p[TELAPAK].y
		var z: Vector3 = -depan.normalized()
		var x: Vector3 = (luar.basis.y).cross(z).normalized()
		_taruh("telapak" + sisi, Basis(x, z.cross(x), z) * Basis(Vector3.RIGHT, deg_to_rad(-jinjit)), t[1])
	_taruh_gantungan()
	_taruh_sentuh()


func _taruh_gantungan() -> void:
	if gantung.is_empty():
		return
	var z: Vector3 = (bagian["panggul"] as Node3D).basis.z
	z = Vector3(z.x, 0, z.z).normalized()
	var tegak: Quaternion = Quaternion(Basis(Vector3.UP.cross(z), Vector3.UP, z))
	for nama: String in gantung:
		var g: Dictionary = gantung[nama]
		if g["pada"] == "akar":
			_taruh(nama, Basis(Vector3.BACK, deg_to_rad(kini[TELAPAK].z)) if g.has("condong") else Basis.IDENTITY, g["di"])
			continue
		var induk: Transform3D = (bagian[g["pada"]] as Node3D).transform
		var s: Vector2 = _goyang[nama][0]
		var b: Basis = Basis(tegak.slerp(Quaternion(induk.basis.orthonormalized()), float(g.get("ikut", 0.0))))
		if g.has("reaksi"):
			# Dua putaran penuh dalam derajat: yang pertama menurut LAIN.z, yang kedua TELAPAK.z.
			b = b * Basis.from_euler(((g["reaksi"][0] as Vector3) * kini[LAIN].z + (g["reaksi"][1] as Vector3) * kini[TELAPAK].z) * (PI / 180.0))
		elif g.has("dorong"):
			# Kain di depan pinggul terdorong oleh paha yang paling maju, lalu ruas di
			# bawahnya menggantung lagi.
			var maju: float = 0.0
			for paha: String in ["paha_ka", "paha_ki"]:
				var d: Vector3 = -(bagian[paha] as Node3D).basis.y
				maju = maxf(maju, atan2(-d.dot(z), maxf(-d.y, 0.05)))
			b = b * Basis(Vector3.RIGHT, maju * float(g["dorong"]))
		elif g.has("angkat"):
			b = b * Basis(Vector3.RIGHT, deg_to_rad(kini[LAIN].z))
		var di: Vector3 = induk * (g["di"] as Vector3)
		if g.has("lantai"):
			di.y = maxf(di.y, 0.0)
		_taruh(nama, Basis(Vector3.RIGHT, s.x) * Basis(Vector3.BACK, s.y) * b, di)


## Gantungan tertinggal saat badan bergerak, lalu berayun sampai diam lagi.
func goyang(dt: float) -> void:
	if dt <= 0.0 or not is_inside_tree():
		return
	for nama: String in gantung:
		var g: Array = _goyang[nama]
		var p: Vector3 = (bagian[nama] as Node3D).global_position
		var v: Vector3 = (p - (g[2] as Vector3)) / dt if (g[2] as Vector3).is_finite() else Vector3.ZERO
		g[2] = p
		v = (global_basis.inverse() * v).limit_length(12.0)
		var ayun: float = float(gantung[nama].get("ayun", 1.0))
		var tuju: Vector2 = Vector2(v.z, -v.x) * 0.075 * ayun
		g[1] = (g[1] as Vector2) + ((tuju - (g[0] as Vector2)) * 90.0 - (g[1] as Vector2) * 7.0) * minf(dt, 0.03)
		g[0] = ((g[0] as Vector2) + (g[1] as Vector2) * minf(dt, 0.03)).limit_length(1.1)
	_taruh_gantungan()


## Menggabung pose sekarang jadi satu model diam, tanpa bagian yang sedang disembunyikan.
func bekukan(kali: Color = Color.WHITE, tanpa: Array[String] = []) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	for nama: String in bagian:
		if not tanpa.has(nama) and (bagian[nama] as Node3D).visible:
			a.tempel((bagian[nama] as MeshInstance3D).mesh, (bagian[nama] as Node3D).transform, kali)
	return a.jadi()


func segitiga() -> int:
	var n: int = 0
	for nama: String in bagian:
		n += ((bagian[nama] as MeshInstance3D).mesh as ArrayMesh).surface_get_array_len(0) / 3
	return n
