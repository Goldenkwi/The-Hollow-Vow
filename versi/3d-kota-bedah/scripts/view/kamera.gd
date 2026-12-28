extends Camera3D
## Kamera di belakang badan. Bisa diputar mouse atau stik; bila dibiarkan, ia pelan-pelan
## mengikuti arah lari supaya tetap enak dimainkan tanpa mouse.

const JARAK: float = 3.75
const TINGGI: float = 1.36
const DIAM: float = 1.1
const BAHU: float = 0.42
## Adegan berdua, lihat sorot(): lamanya, tunduknya, dan sudut yang dicoba dari garis lurus ke
## lawannya, dalam radian.
const ADEGAN_LAMA: float = 5.0
const ADEGAN_NAIK: float = -0.16
const ADEGAN_SUDUT: Array[float] = [0.5, -0.5, 0.8, -0.8, 1.1, -1.1, 1.4, -1.4]
## Jarak keduanya di layar, dalam radian. Lebih dari ini tidak lagi menambah nilai.
const ADEGAN_PISAH: float = 0.42

var arah: float = 0.0
var naik: float = -0.24
var jauh: float = JARAK
var guncang: float = 0.0
var fokus: Vector3 = Vector3.ZERO
## Sedang memperlihatkan dua orang sekaligus.
var adegan: bool = false
var _sejak_diputar: float = 9.0
var _fov: float = 64.0
var _adegan_arah: float = 0.0
var _adegan_lawan: Vector3 = Vector3.ZERO
var _adegan_jauh: float = 0.0
var _adegan_t: float = 0.0
## 0 mengikuti pemain, 1 menatap titik di antara keduanya.
var _adegan_u: float = 0.0
var _tahan: float = 0.0


func putar(d: Vector2) -> void:
	if adegan and d.length() > 0.0005:
		if _tahan > 0.0:
			return
		lepas_adegan()
	arah = wrapf(arah - d.x, -PI, PI)
	naik = clampf(naik - d.y, -1.15, 0.55)
	if d.length() > 0.0005:
		_sejak_diputar = 0.0


func pasang_di(p: Vector3, hadap: float) -> void:
	arah = hadap
	naik = -0.24
	jauh = JARAK
	fokus = p + Vector3(0, TINGGI, 0)
	_sejak_diputar = 9.0
	adegan = false
	_adegan_u = 0.0
	_tahan = 0.0


## Mengubah arah tombol (kanan, maju) menjadi arah dunia (x, z).
func ke_dunia(t: Vector2) -> Vector2:
	return Vector2(cos(arah), -sin(arah)) * t.x + Vector2(-sin(arah), -cos(arah)) * t.y


# --- Adegan berdua ------------------------------------------------------------------

## Bergeser ke samping supaya pemain dan lawannya terlihat sekaligus, di sisi yang paling lapang.
## Selama tahan detik pertama gerakan mouse belum melepaskannya, karena tangan pemain masih
## memutar kamera dari pertarungannya. Sesudah itu ia lepas begitu kameranya diputar.
func sorot(p: Vector3, lawan: Vector3, medan: RefCounted, tahan: float = 1.2) -> void:
	adegan = true
	_tahan = tahan
	_adegan_t = 0.0
	_adegan_lawan = lawan
	_adegan_jauh = maxf(4.6, p.distance_to(lawan) + 2.0)
	var lurus: float = atan2(p.x - lawan.x, p.z - lawan.z)
	var terbaik: float = -INF
	for s: float in ADEGAN_SUDUT:
		var nilai: float = _nilai_sudut(p, lawan, lurus + s, medan)
		if nilai > terbaik:
			terbaik = nilai
			_adegan_arah = wrapf(lurus + s, -PI, PI)


func lepas_adegan() -> void:
	adegan = false
	_sejak_diputar = 0.0


## Sejauh mana titik tengahnya bergeser dari pemain ke lawannya.
static func _antara(p: Vector3, lawan: Vector3) -> Vector3:
	return Vector3(lawan.x - p.x, 0, lawan.z - p.z).limit_length(4.0) * 0.5


## Makin besar makin baik: kameranya tidak terdesak, kedua kepalanya tidak tertutup, tidak ada
## tembok yang memenuhi pinggir layar, putarannya tidak jauh dari yang sekarang, dan keduanya
## terpisah di layar, supaya tangan yang terulur di antaranya tidak tertutup badan pemain.
func _nilai_sudut(p: Vector3, lawan: Vector3, sudut: float, medan: RefCounted) -> float:
	var b: Basis = Basis.from_euler(Vector3(ADEGAN_NAIK, sudut, 0))
	var tengah: Vector3 = p + Vector3(0, TINGGI, 0) + _antara(p, lawan)
	var pangkal: Vector3 = Vector3(p.x, tengah.y, p.z)
	var ujung: Vector3 = tengah + b.z * JARAK + b.x * BAHU
	var bebas: float = float(medan.sinar(pangkal, ujung, 0.24))
	var di: Vector3 = pangkal.lerp(ujung, bebas)
	var nilai: float = 1.6 * bebas - 0.25 * absf(angle_difference(arah, sudut))
	for q: Vector3 in [p + Vector3(0, 1.4, 0), lawan + Vector3(0, 1.0, 0)]:
		if float(medan.sinar(di, q)) >= 0.999:
			nilai += 1.0
	for s: float in [-0.7, -0.35, 0.35, 0.7]:
		nilai += 0.125 * float(medan.sinar(di, di - Basis(Vector3.UP, s) * b.z * 4.0))
	nilai += 3.0 * minf(absf(angle_difference(atan2(p.x - di.x, p.z - di.z), atan2(lawan.x - di.x, lawan.z - di.z))), ADEGAN_PISAH)
	return nilai


func perbarui(dt: float, p: Vector3, laju: Vector2, incaran: Variant, dikunci: bool, medan: RefCounted, cepat: bool) -> void:
	_sejak_diputar += dt
	var tuju: Vector3 = p + Vector3(0, TINGGI, 0)
	if adegan:
		_adegan_t += dt
		_tahan = maxf(0.0, _tahan - dt)
		if dikunci or _adegan_t > ADEGAN_LAMA or p.distance_to(_adegan_lawan) > _adegan_jauh:
			lepas_adegan()
	_adegan_u = move_toward(_adegan_u, 1.0 if adegan else 0.0, dt * 1.8)
	if _adegan_u > 0.0:
		tuju += _antara(p, _adegan_lawan) * smoothstep(0.0, 1.0, _adegan_u)
	if adegan:
		arah = lerp_angle(arah, _adegan_arah, 1.0 - exp(-dt * 3.0))
		naik = lerpf(naik, ADEGAN_NAIK, 1.0 - exp(-dt * 3.0))
	elif incaran != null and dikunci:
		var ke: Vector3 = (incaran as Vector3) - p
		tuju += Vector3(ke.x, 0, ke.z).limit_length(4.0) * 0.28
		arah = lerp_angle(arah, atan2(-ke.x, -ke.z), 1.0 - exp(-dt * 7.0))
		naik = lerpf(naik, -0.3, 1.0 - exp(-dt * 3.0))
	elif _sejak_diputar > DIAM:
		var k: float = smoothstep(DIAM, DIAM + 0.8, _sejak_diputar)
		if incaran != null:
			var ke: Vector3 = (incaran as Vector3) - p
			arah += clampf(angle_difference(arah, atan2(-ke.x, -ke.z)), -1.0, 1.0) * k * 1.5 * dt
		elif laju.length() > 1.5:
			arah += sin(angle_difference(arah, atan2(-laju.x, -laju.y))) * k * 1.7 * dt
		naik = lerpf(naik, -0.24, k * dt * 0.8)
	var datar: float = 1.0 - exp(-dt * 16.0)
	fokus.x = lerpf(fokus.x, tuju.x, datar)
	fokus.z = lerpf(fokus.z, tuju.z, datar)
	fokus.y = lerpf(fokus.y, tuju.y, 1.0 - exp(-dt * 9.0))
	var b: Basis = Basis.from_euler(Vector3(naik, arah, 0))
	var ujung: Vector3 = fokus + b.z * JARAK + b.x * BAHU
	# Pangkal sinar diambil dari badan pemain, yang pasti tidak di dalam tembok.
	var pangkal: Vector3 = Vector3(p.x, fokus.y, p.z)
	var bebas: float = float(medan.sinar(pangkal, ujung, 0.24))
	# Saat melihat ke atas, kamera mendekat ke badan begitu menyentuh lantai.
	if ujung.y < 0.22:
		bebas = minf(bebas, (pangkal.y - 0.22) / (pangkal.y - ujung.y))
	jauh = minf(lerpf(jauh, 1.0, 1.0 - exp(-dt * 4.0)), bebas) if jauh <= 1.0 else bebas
	var di: Vector3 = pangkal.lerp(ujung, clampf(jauh, 0.06, 1.0))
	di.y = maxf(di.y, 0.22)
	guncang = maxf(0.0, guncang - dt * 2.6)
	var g: float = guncang * guncang
	position = di + b * Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * g * 0.22
	basis = b * Basis(Vector3.BACK, randf_range(-1, 1) * g * 0.03)
	_fov = lerpf(_fov, 74.0 if cepat else 64.0, 1.0 - exp(-dt * 9.0))
	fov = _fov
