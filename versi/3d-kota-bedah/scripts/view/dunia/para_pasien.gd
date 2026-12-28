extends Node3D
## Dua hal yang tidak bertarung dan tidak bicara: yang bergerak di bawah es Kolam Beku, dan
## sebelas pasien yang berdiri di salju sesudah Kepala Ahli Bedah hancur.

const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Mayat := preload("res://versi/3d-kota-bedah/scripts/view/dunia/mayat.gd")
const Daging := preload("res://versi/3d-kota-bedah/scripts/view/tokoh/daging.gd")
const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")

## Tinggi permukaan es dari tanah, lihat kolam() di view/dunia/perabot.gd.
const ES_Y: float = 0.0595
## Lajunya di bawah es, dan jarak pemain dari kolam saat ia mulai mengikuti.
const LAJU: float = 2.3
const IKUT: float = 13.0
## Pasien lebih jauh dari ini tidak digambar.
const JAUH: float = 40.0
## Kulit mereka sudah kebiruan. Lebih gelap dari tulang pemain, supaya keduanya tidak tertukar.
const KULIT: Array[Color] = [Color(0.6, 0.68, 0.8, 1.0), Color(0.72, 0.68, 0.7, 1.0)]

var _bawah: Rangka = null
var _di: Vector2 = Denah.KOLAM
var _hadap: float = 0.0
var _renang: float = 0.0
var _orang: Array[MeshInstance3D] = []


func siapkan(bahan: Material) -> void:
	var asal: Dictionary = Mayat.buat()
	var gelap: Dictionary = {}
	for nama: String in asal:
		var a: Adonan = Adonan.new()
		a.tempel(asal[nama], Transform3D.IDENTITY, Color(0.4, 0.66, 0.84, 1.0))
		gelap[nama] = a.jadi()
	_bawah = Rangka.new()
	add_child(_bawah)
	_bawah.siapkan(gelap, Mayat.UKURAN)
	_bawah.bahan.set_shader_parameter("nyala", 0.22)
	for nama: String in _bawah._sentuh:
		(_bawah._sentuh[nama] as Node).queue_free()
	_bawah._sentuh.clear()
	for nama: String in _bawah.bagian:
		(_bawah.bagian[nama] as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Beberapa sikap dalam dua warna kulit, dibekukan jadi satu model tiap sikap.
	var bentuk: Array[ArrayMesh] = []
	for w: Color in KULIT:
		var isi: Dictionary = {}
		for nama: String in asal:
			var a: Adonan = Adonan.new()
			a.tempel(asal[nama], Transform3D.IDENTITY, w)
			isi[nama] = a.jadi()
		var r: Rangka = Rangka.new()
		r.siapkan(isi, Mayat.UKURAN)
		for p: Array[Vector3] in _sikap():
			r.pasang(p)
			bentuk.append(r.bekukan())
		r.free()
	for i: int in Denah.PASIEN.size():
		var m: MeshInstance3D = MeshInstance3D.new()
		m.mesh = bentuk[(i * 7) % bentuk.size()]
		m.material_override = bahan
		m.layers = Rangka.LAPIS
		var p: Vector2 = Denah.PASIEN[i]
		# Yang berlutut diangkat, supaya lututnya di atas saljunya.
		m.position = Vector3(p.x, Denah.tanah(p) + (0.1 if (i * 7) % (bentuk.size() / KULIT.size()) == 3 else 0.03), p.y)
		m.scale = Vector3(0.9 + 0.05 * float((i * 3) % 5), 0.92 + 0.035 * float((i * 5) % 5), 0.92 + 0.04 * float((i * 7) % 4))
		m.visible = false
		add_child(m)
		_orang.append(m)
	mulai()


func bahan_es() -> ShaderMaterial:
	return _bawah.bahan


## Semuanya menghadap gerbang.
func mulai() -> void:
	_di = Denah.KOLAM
	for i: int in _orang.size():
		var ke: Vector2 = Vector2(2.0, 48.0) - Denah.PASIEN[i]
		_orang[i].rotation.y = atan2(-ke.x, -ke.y) + 0.12 * sin(float(i) * 2.3)


static func _sikap() -> Array:
	var tangan: Callable = func(p: Array[Vector3], ka: Vector3, ki: Vector3) -> Array[Vector3]:
		p[Rangka.TANGAN_KA] = Daging.raih(p, Mayat.UKURAN, 1.0, ka)
		p[Rangka.TANGAN_KI] = Daging.raih(p, Mayat.UKURAN, -1.0, ki)
		return p
	return [
		tangan.call(Rangka.tulis({"pinggul_r": Vector3(2, 0, 3), "badan": Vector3(6, 0, -3), "kepala": Vector3(10, 8, 12), "lain": Vector3(0, 0.16, 0), "kaki_ka": Vector3(0.1, 0.075, 0.03), "kaki_ki": Vector3(-0.1, 0.075, -0.05)}), Vector3(0.27, 0.8, 0.08), Vector3(-0.27, 0.79, 0.1)),
		tangan.call(Rangka.tulis({"pinggul": Vector3(0, -0.02, 0), "pinggul_r": Vector3(4, 6, -3), "badan": Vector3(12, -4, 3), "kepala": Vector3(20, -6, -8), "lain": Vector3(0, 0.05, 0), "kaki_ka": Vector3(0.09, 0.075, -0.06), "kaki_ki": Vector3(-0.1, 0.075, 0.08)}), Vector3(-0.08, 0.98, 0.26), Vector3(0.06, 0.92, 0.26)),
		tangan.call(Rangka.tulis({"pinggul_r": Vector3(0, -4, 2), "badan": Vector3(3, 0, 2), "kepala": Vector3(-8, -4, -14), "lain": Vector3(0, 0.3, 0), "kaki_ka": Vector3(0.1, 0.075, 0.05), "kaki_ki": Vector3(-0.09, 0.075, 0.0)}), Vector3(0.26, 0.8, 0.02), Vector3(-0.14, 1.12, 0.2)),
		# Berlutut, kepalanya jatuh ke dada.
		tangan.call(Rangka.tulis({"pinggul": Vector3(0, -0.44, 0.02), "pinggul_r": Vector3(4, 0, 0), "badan": Vector3(16, 6, -4), "kepala": Vector3(30, 0, 6), "lain": Vector3(0, 0.2, 0), "kaki_ka": Vector3(0.11, 0.09, -0.36), "kaki_ki": Vector3(-0.11, 0.09, -0.34), "telapak": Vector3(62, 62, 0)}), Vector3(0.2, 0.5, 0.24), Vector3(-0.2, 0.5, 0.22)),
		# Menutup muka dengan kedua tangannya.
		tangan.call(Rangka.tulis({"pinggul": Vector3(0, -0.03, 0), "pinggul_r": Vector3(6, 0, 0), "badan": Vector3(14, 0, 0), "kepala": Vector3(24, 0, 0), "lain": Vector3(0, 0.1, 0), "kaki_ka": Vector3(0.08, 0.075, 0.02), "kaki_ki": Vector3(-0.08, 0.075, -0.02)}), Vector3(0.06, 1.44, 0.3), Vector3(-0.06, 1.44, 0.3)),
	]


## Telentang di bawah es, menekan ke atas dengan kedua tangan bergantian.
static func _pose_es(t: float, laju: float) -> Array[Vector3]:
	var a: float = sin(t * 2.2)
	var k: float = sin(t * 5.0) * laju
	return Rangka.tulis({
		"pinggul": Vector3(0.04 * a, 0, 0), "pinggul_r": Vector3(0, 0, 5.0 * a), "badan": Vector3(0, 0, -8.0 * a), "kepala": Vector3(0, 0, 10.0 * sin(t * 1.3)), "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(0.24 + 0.05 * a, 0.12 + 0.16 * a, 0.16), "ki": Vector3(-0.24 + 0.05 * a, 0.12 - 0.16 * a, 0.16),
		"kaki_ka": Vector3(0.16, 0.12 + 0.1 * k, 0.05), "kaki_ki": Vector3(-0.16, 0.12 - 0.1 * k, 0.05), "telapak": Vector3(60, 60, 0)})


## pandang: fungsi yang menjawab apakah satu titik masuk layar.
func gambar(arena: Object, tampak: bool, mata: Vector3, pandang: Callable, dt: float) -> void:
	visible = tampak
	if not tampak:
		return
	_gambar_es(arena, dt)
	var bangun: bool = arena.berlaku("bos:aula")
	if not bangun and not _orang[0].visible and not _orang[-1].visible:
		return
	for m: MeshInstance3D in _orang:
		var jauh: float = m.position.distance_to(mata)
		var masuk: bool = pandang.call(m.position)
		m.visible = bangun and jauh < JAUH and masuk
		if bangun and not masuk and jauh < 24.0:
			# Hanya selagi tidak dilihat, mukanya berpaling ke pemain.
			var ke: Vector3 = arena.pemain.letak - m.position
			m.rotation.y = atan2(-ke.x, -ke.z)


func _gambar_es(arena: Object, dt: float) -> void:
	var p: Vector2 = arena.pemain.datar() - Denah.KOLAM
	_bawah.visible = p.length() < 30.0 and arena.berlaku("!putar:3&!bebas")
	if not _bawah.visible:
		return
	var tuju: Vector2 = Denah.KOLAM + (p.limit_length(Denah.KOLAM_JARI - 0.9) if p.length() < IKUT else Vector2.ZERO)
	var ke: Vector2 = tuju - _di
	var laju: float = clampf(ke.length() * 1.4, 0.0, LAJU)
	if ke.length() > 0.02:
		_di += ke.normalized() * minf(laju * dt, ke.length())
	# Kepalanya selalu di sisi pemain, juga saat ia sudah berhenti.
	var arah: Vector2 = arena.pemain.datar() - _di
	if arah.length() > 0.5:
		_hadap = lerp_angle(_hadap, atan2(arah.x, arah.y), 1.0 - exp(-dt * 2.4))
	_renang += dt * (0.35 + laju)
	_bawah.menuju(_pose_es(_renang, laju / LAJU), 1.0 - exp(-dt * 8.0))
	# Direbahkan telentang dengan kepala ke arah pemain, lalu digepengkan ke bidang esnya.
	var rebah: Basis = Basis(Vector3.UP, _hadap) * Basis.from_scale(Vector3(1, 0.008, 1)) * Basis(Vector3.RIGHT, PI * 0.5)
	_bawah.transform = Transform3D(rebah, Vector3(_di.x, Denah.TENGAH + ES_Y, _di.y) - Basis(Vector3.UP, _hadap) * Vector3(0, 0, 0.95))
