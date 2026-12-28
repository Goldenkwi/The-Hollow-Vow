extends "res://versi/3d-kota-bedah/scripts/view/peraga.gd"
## Pose kesatria di dunia terbuka: yang biasa, ditambah tiga kemampuan lengan cangkokan.

const PemainDunia := preload("res://versi/3d-kota-bedah/scripts/dunia/pemain_dunia.gd")
const RangkaDunia := preload("res://versi/3d-kota-bedah/scripts/view/dunia/rangka_dunia.gd")
const Jasad := preload("res://versi/3d-kota-bedah/scripts/view/jasad.gd")
const Tulang := preload("res://versi/3d-kota-bedah/scripts/view/tulang.gd")
## Satu putaran gergaji, dalam tick.
const PUTARAN: float = 11.0
## Sejauh ini lehernya bisa menoleh, lalu menunduk (derajat).
const LEHER: Vector2 = Vector2(62.0, 34.0)

## Tangan yang ragu hanya terangkat kalau yang ditatap ada di depannya (derajat) dan sedekat ini.
const RAGU_SUDUT: float = 70.0
const RAGU_JAUH: float = 4.5

## Titik yang ditatap selama pemainnya diam, misalnya muka orang yang berlutut. INF: tidak ada.
var tatap: Vector3 = Vector3.INF
var _toleh: Vector2 = Vector2.ZERO
var _ragu: float = 0.0
var _tahan_jahitan: float = 0.0


func kesatria(p: Pemain, frak: float, dt: float, sampel: Callable) -> bool:
	if p.state != PemainDunia.KHUSUS:
		var aktif: bool = super.kesatria(p, frak, dt, sampel)
		_tatap(p, dt)
		return aktif
	waktu += dt
	_tempat(p, frak)
	rangka.salto = 0.0
	var d: PemainDunia = p as PemainDunia
	var u: float = float(p.umur) + frak - 1.0
	if d.punya("lengan_gergaji"):
		return _putar(u, dt, sampel)
	if d.punya("lengan_kait"):
		rangka.menuju(_kait(u), 1.0 - exp(-dt * 40.0))
		return false
	rangka.menuju(_tahan(p.laju_datar().length()), 1.0 - exp(-dt * 34.0))
	return false


## Lapisan di atas pose biasa selama ia bebas: kepalanya menoleh ke yang ditatap, tangannya ragu di
## depan orang yang berlutut, atau menahan jahitannya. Pose dasarnya tidak ikut berubah.
func _tatap(p: Pemain, dt: float) -> void:
	var bebas: bool = p.state == Pemain.BEBAS and p.di_lantai
	var diam: bool = bebas and p.laju_datar().length() < 0.6
	var tuju: Vector2 = Vector2.ZERO
	var ragu: float = 0.0
	if tatap.is_finite() and bebas:
		var ke: Vector3 = rangka.global_basis.inverse() * (tatap - (rangka.bagian["kepala"] as Node3D).global_position)
		var datar: float = Vector2(ke.x, ke.z).length()
		var sudut: float = rad_to_deg(atan2(-ke.x, -ke.z))
		tuju = Vector2(clampf(sudut, -LEHER.x, LEHER.x), clampf(rad_to_deg(atan2(-ke.y, datar)), -10.0, LEHER.y))
		if diam and absf(sudut) < RAGU_SUDUT and datar < RAGU_JAUH:
			ragu = 1.0
	_toleh = _toleh.lerp(tuju, 1.0 - exp(-dt * 6.0))
	# Begitu ia menebas atau menghindar, lapisannya hilang seketika.
	var lepas: float = 10.0 if bebas else 30.0
	var menahan: float = 1.0 if diam and (rangka as RangkaDunia).utuh() else 0.0
	_ragu = lerpf(_ragu, ragu, 1.0 - exp(-dt * (4.0 if ragu > 0.0 else lepas)))
	_tahan_jahitan = lerpf(_tahan_jahitan, menahan, 1.0 - exp(-dt * (5.0 if menahan > 0.0 else lepas)))
	if _toleh.length() < 0.5 and _ragu < 0.01 and _tahan_jahitan < 0.01:
		return
	var asal: Array[Vector3] = rangka.kini
	var pose: Array[Vector3] = asal.duplicate()
	if _tahan_jahitan >= 0.01:
		pose = Rangka.campur(pose, _menahan(waktu), _tahan_jahitan)
	if _ragu >= 0.01:
		pose = Rangka.campur(pose, _bimbang(waktu), _ragu)
	pose[Rangka.KEPALA_R] += Vector3(_toleh.y, _toleh.x, 0)
	rangka.pasang(pose)
	rangka.kini = asal


## Tangan kirinya terangkat setengah jalan ke tangan yang terulur, pedangnya turun ke belakang.
static func _bimbang(t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.6)
	return Rangka.tulis({
		"pinggul": Vector3(0.0, -0.06 + n * 0.005, 0.03), "pinggul_r": Vector3(5, 6, 0), "badan": Vector3(15.0 + n, 10, 0), "kepala": Vector3(-6, -14, 0),
		"ka": Vector3(0.17, -0.46, -0.2), "ki": Vector3(0.0, -0.2, 0.44 + n * 0.012), "bilah": Vector3(0.2, -0.75, -0.62),
		"kaki_ka": Vector3(0.13, 0.075, -0.2), "kaki_ki": Vector3(-0.12, 0.075, 0.2), "telapak": Vector3(8, 0, 0)})


## Berdiri dengan badan yang baru kembali: beratnya di kaki kanan dan di pedang yang ditancapkan
## seperti tongkat, tangan kirinya menekan jahitan di perut.
static func _menahan(t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.5)
	var p: Array[Vector3] = Jasad.pose({
		"pinggul": Vector3(0.045, -0.05 + n * 0.006, 0.0), "pinggul_r": Vector3(5, -6, 5), "badan": Vector3(12.0 + n * 1.4, -2, -7), "kepala": Vector3(13.0 + n, 6.0 + 6.0 * sin(t * 0.4), 5),
		"lain": Vector3(-0.35, 0, 0), "bilah": Vector3(0.03, -1.0, 0.05),
		"kaki_ka": Vector3(0.13, 0.075, -0.04), "kaki_ki": Vector3(-0.17, 0.08, 0.18), "telapak": Vector3(0, 6, 0)})
	p[Rangka.TANGAN_KA] = Jasad.raih(p, Tulang.UKURAN, 1.0, Vector3(0.36, 1.03 + n * 0.004, 0.22))
	p[Rangka.TANGAN_KI] = Jasad.raih(p, Tulang.UKURAN, -1.0, Vector3(-0.09, 1.08, 0.18))
	return p


## Sikap di balik tulisan penutup: menggenggam tangan orang, atau mengetuk pintu. Tangan yang
## sudah diganti alat tidak dipakai untuk itu.
func sikap_akhir(akhir: String, t: float) -> void:
	if akhir != "saksi" and akhir != "pinjaman":
		return
	(rangka.bagian["pedang"] as Node3D).visible = false
	rangka.salto = 0.0
	var s: float = -1.0 if (rangka as RangkaDunia).senjata else 1.0
	var nafas: float = sin(t * 1.3) * 0.006
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.02 + nafas, 0), "pinggul_r": Vector3(2, 0, 0), "badan": Vector3(5, 5.0 * s, 0), "kepala": Vector3(8, 0, 0), "ka": Vector3(0.09, -0.48, 0.05), "ki": Vector3(-0.09, -0.48, 0.05),
		"kaki_ka": Vector3(0.12, 0.075, 0.05), "kaki_ki": Vector3(-0.12, 0.075, -0.05)})
	var u: float = smoothstep(0.5, 2.4, t)
	var tuju: Vector3 = Vector3(0.0, 1.085, 0.47)
	if akhir == "pinjaman":
		u = smoothstep(0.1, 0.7, t)
		tuju = Vector3(0.1 * s, 1.34, 0.4)
		for ketuk: float in [0.9, 1.3, 1.7]:
			tuju.z += 0.09 * maxf(0.0, 1.0 - absf(t - ketuk) / 0.12)
	var i: int = Rangka.TANGAN_KA if s > 0.0 else Rangka.TANGAN_KI
	p[i] = p[i].lerp(Jasad.raih(p, Tulang.UKURAN, s, tuju), u)
	rangka.pasang(p)
	if akhir == "saksi" and u > 0.9:
		(rangka as RangkaDunia).tutup_jari(i - Rangka.TANGAN_KA)


## Berjalan pelan di pemandangan penutup. jauh: meter yang sudah ditempuh sejak halamannya muncul.
func jalan_akhir(jauh: float) -> void:
	rangka.salto = 0.0
	rangka.pasang(Gerak.lari(fposmod(jauh / 1.08, 1.0), 0.0))


func _putar(u: float, dt: float, sampel: Callable) -> bool:
	var siap: float = float(PemainDunia.PUTAR_SIAP)
	var habis: float = float(PemainDunia.PUTAR_LAMA) - 4.0
	var pose: Array[Vector3]
	if u < siap:
		pose = Rangka.tulis({
			"pinggul": Vector3(0, -0.28, 0), "pinggul_r": Vector3(16, 0, 0), "badan": Vector3(30, 34, 0), "kepala": Vector3(-24, -30, 0), "ka": Vector3(-0.3, -0.1, 0.3), "ki": Vector3(-0.1, -0.2, 0.3), "bilah": Vector3(-1, 0, 0.2),
			"kaki_ka": Vector3(0.24, 0.075, 0.1), "kaki_ki": Vector3(-0.24, 0.075, -0.1)})
		rangka.menuju(pose, 1.0 - exp(-dt * 30.0))
		return false
	pose = Rangka.tulis({
		"pinggul": Vector3(0, -0.2, 0), "pinggul_r": Vector3(8, 0, 0), "badan": Vector3(14, 0, 8), "kepala": Vector3(-20, 0, 0), "lain": Vector3(0, 0.4, 0), "ka": Vector3(0.5, -0.06, 0.1), "ki": Vector3(-0.46, -0.1, 0.0), "bilah": Vector3(1, 0, 0.1),
		"kaki_ka": Vector3(0.26, 0.075, 0.06), "kaki_ki": Vector3(-0.26, 0.075, -0.06)})
	var s: float = (minf(u, habis) - siap) / PUTARAN * TAU
	rangka.rotation.y += s
	rangka.menuju(pose, 1.0 - exp(-dt * 40.0))
	if u >= habis:
		return false
	var pusat: Vector3 = rangka.global_position + Vector3(0, 1.12, 0)
	for k: int in 5:
		var a: float = rangka.rotation.y - float(4 - k) / 5.0 * dt * 60.0 / PUTARAN * TAU
		var arah: Vector3 = Vector3(cos(a), 0, -sin(a))
		sampel.call(pusat + arah * 1.05, pusat + arah * 1.7)
	return true


func _kait(u: float) -> Array[Vector3]:
	var siap: float = float(PemainDunia.KAIT_SIAP)
	return Gerak.deret([[0.0, Gerak.siaga(0.0)], [siap * 0.7, Rangka.tulis({
		"pinggul": Vector3(0, -0.1, -0.06), "pinggul_r": Vector3(-4, -30, 0), "badan": Vector3(-8, -34, 0), "kepala": Vector3(4, 50, 0), "ka": Vector3(0.24, 0.2, -0.34), "ki": Vector3(-0.1, -0.06, 0.42), "bilah": Vector3(0.3, 0.2, -1.0),
		"kaki_ka": Vector3(0.16, 0.075, -0.3), "kaki_ki": Vector3(-0.13, 0.075, 0.24)})], [siap, Rangka.tulis({
		"pinggul": Vector3(0, -0.16, 0.1), "pinggul_r": Vector3(8, 20, 0), "badan": Vector3(16, 26, 0), "kepala": Vector3(-12, -36, 0), "ka": Vector3(-0.02, 0.02, 0.54), "ki": Vector3(-0.32, -0.2, -0.16), "bilah": Vector3(0, 0, 1),
		"kaki_ka": Vector3(0.16, 0.1, -0.4), "kaki_ki": Vector3(-0.13, 0.075, 0.36), "telapak": Vector3(40, 0, 0)})], [float(PemainDunia.KAIT_LAMA) * 0.55, Rangka.tulis({
		"pinggul": Vector3(0, -0.2, -0.04), "pinggul_r": Vector3(-6, -10, 0), "badan": Vector3(-12, -20, 0), "kepala": Vector3(4, 24, 0), "ka": Vector3(0.12, -0.12, 0.2), "ki": Vector3(-0.04, -0.12, 0.4), "bilah": Vector3(0, 0, 1),
		"kaki_ka": Vector3(0.18, 0.075, -0.3), "kaki_ki": Vector3(-0.14, 0.075, 0.3)})], [float(PemainDunia.KAIT_LAMA), Gerak.siaga(0.0)]], u)


## Berlindung: tutup petinya tegak di depan dada, dari dagu sampai lutut.
func _tahan(laju: float) -> Array[Vector3]:
	var goyang: float = sin(waktu * 9.0) * 0.02 * clampf(laju, 0.0, 1.0)
	return Rangka.tulis({
		"pinggul": Vector3(0, -0.2 + goyang, -0.04), "pinggul_r": Vector3(8, -14, 0), "badan": Vector3(16, -4, 0), "kepala": Vector3(-14, 14, 0), "ka": Vector3(-0.15, -0.16, 0.42), "ki": Vector3(0.1, 0.0, 0.4), "bilah": Vector3(0.0, -1, 0.44),
		"kaki_ka": Vector3(0.2, 0.075, -0.26 + goyang * 4.0), "kaki_ki": Vector3(-0.16, 0.075, 0.24 - goyang * 4.0), "telapak": Vector3(20, 0, 0)})
