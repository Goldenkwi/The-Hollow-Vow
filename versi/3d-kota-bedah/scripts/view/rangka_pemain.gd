extends "res://versi/3d-kota-bedah/scripts/view/rangka.gd"
## Rangka pemain. Posenya sama dengan Rangka biasa, tetapi tangannya sungguh memegang:
## kepalan mengikuti gagang, pergelangan menekuk sewajarnya, lengan bawah ikut terpilin,
## dan tangan yang kosong membuka atau mengepal menurut geraknya.
##
## Potongannya tidak bertambah. Yang berganti hanya bentuk tangan dan lengan bawahnya.

const Tangan := preload("res://versi/3d-kota-bedah/scripts/view/tangan.gd")

## Letak tengah kepalan di gagang, dari titik nol pedang ke arah bola gagangnya.
const PEGANG_KA: float = -0.012
const PEGANG_KI: float = 0.068
## Sejauh ini gerak menuju dua tangan sebelum tangan kiri mengepal di gagang.
const MULAI_KEPAL: float = 0.6
## Sebuah tahap baru diganti setelah lewat sedikit dari tengah-tengahnya, supaya tidak
## berkedip di perbatasan.
const LEWAT: float = 0.62

## Tahap bentuk yang sedang tampil, kanan lalu kiri.
var _miring: Array[int] = [2, 2]
var _buka: Array[int] = [2, 2]
var _pilin: Array[int] = [2, 2]


func siapkan(potongan: Dictionary, ukuran_badan: Dictionary, gantungan: Dictionary = {}) -> void:
	super.siapkan(potongan, ukuran_badan, gantungan)
	Tangan.siapkan()


func pasang(p: Array[Vector3]) -> void:
	super.pasang(p)
	var pedang: Node3D = bagian["pedang"]
	var bilah: Vector3 = -pedang.basis.y
	var ikut: float = 0.0
	if pedang.visible:
		var tangan: Node3D = bagian["tangan_ka"]
		tangan.basis = _kepal(0, (bagian["hasta_ka"] as Node3D).basis, bilah)
		_pilin_hasta(0)
		# Pergelangannya tetap di ujung lengan; pedangnya yang pindah ke dalam kepalan.
		pedang.position = tangan.transform * Tangan.gagang(1.0) + bilah * PEGANG_KA
		var dunia: Transform3D = global_transform if is_inside_tree() else transform
		pangkal = dunia * (pedang.position + bilah * 0.25)
		ujung = dunia * (pedang.position + bilah * panjang_senjata)
		ikut = clampf(p[LAIN].x, 0.0, 1.0)
	else:
		_santai(0, p)
	if ikut > 0.01:
		_dua_tangan(p, ikut, bilah)
	else:
		_santai(1, p)
	_taruh_sentuh()


static func _sisi(i: int) -> String:
	return "_ka" if i == 0 else "_ki"


static func _tanda(i: int) -> float:
	return 1.0 if i == 0 else -1.0


## Tangan kiri di belakang tangan kanan. Lengannya dicari ulang, karena letak
## pergelangannya bergantung pada arah kepalannya, dan sebaliknya.
func _dua_tangan(p: Array[Vector3], ikut: float, bilah: Vector3) -> void:
	var dada: Transform3D = (bagian["dada"] as Node3D).transform
	var atas: float = float(ukuran["lengan"])
	var bawah: float = float(ukuran["hasta"])
	var bahu_l: Vector3 = Vector3(-float(ukuran["bahu_x"]), float(ukuran["bahu_y"]), 0)
	var bahu: Vector3 = dada * bahu_l
	var ke: Vector3 = dada.basis * Vector3(-0.28, -0.5, 0.75)
	var sasaran: Vector3 = (bagian["pedang"] as Node3D).position - bilah * PEGANG_KI
	var tuju: Vector3 = sasaran + (bahu - sasaran).normalized() * 0.08
	var kepalan: Basis = Basis.IDENTITY
	for _i: int in 4:
		var coba: Array[Vector3] = tekuk(bahu, tuju, atas, bawah, ke)
		kepalan = _kepal(1, arah(coba[0], coba[1], -coba[2]), bilah)
		tuju = sasaran - kepalan * Tangan.gagang(-1.0)
	var bebas: Vector3 = dada * (bahu_l + _balik(p[TANGAN_KI]))
	var t: Array[Vector3] = tekuk(bahu, bebas.lerp(tuju, ikut), atas, bawah, ke)
	_taruh("lengan_ki", arah(bahu, t[0], -t[2]), bahu)
	_taruh("hasta_ki", arah(t[0], t[1], -t[2]), t[0])
	_taruh("tangan_ki", kepalan, t[1])
	if ikut > MULAI_KEPAL:
		_pilin_hasta(1)
	else:
		_santai(1, p)


## Arah kepalan yang memegang gagang searah bilah. Tangan sebisanya segaris dengan lengan
## bawahnya: makin searah pedang dengan lengannya, makin miring gagang melintasi telapak.
func _kepal(i: int, hasta: Basis, bilah: Vector3) -> Basis:
	var lengan: Vector3 = -hasta.y
	var sudut: float = lengan.angle_to(bilah)
	var ideal: float = PI / 2.0 - clampf(1.25, sudut - 0.38, sudut + 0.58)
	var jarak: float = Tangan.MIRING[1] - Tangan.MIRING[0]
	if absf(ideal - Tangan.MIRING[_miring[i]]) > jarak * LEWAT:
		_miring[i] = clampi(roundi((ideal - Tangan.MIRING[0]) / jarak), 0, Tangan.TAHAP - 1)
	(bagian["tangan" + _sisi(i)] as MeshInstance3D).mesh = Tangan.genggam(_tanda(i), _miring[i])
	# Saat pedangnya hampir segaris dengan lengan, punggung tangannya condong ke arah siku.
	var condong: float = 0.1 + 0.6 * (1.0 - sin(sudut)) if sudut < PI / 2.0 else 0.1
	var luar: Vector3 = lengan + hasta.z * condong
	luar -= bilah * luar.dot(bilah)
	if luar.length() < 0.03:
		luar = hasta.z - bilah * hasta.z.dot(bilah)
	var m: float = Tangan.MIRING[_miring[i]]
	return _hadap(_tanda(i), bilah * sin(m) + luar.normalized() * cos(m), bilah)


## Basis tangan dengan jari ke arah jari dan ibu jarinya di sisi ibu.
static func _hadap(s: float, jari: Vector3, ibu: Vector3) -> Basis:
	var x: Vector3 = (ibu - jari * ibu.dot(jari)).normalized() * s
	return Basis(x, -jari, x.cross(-jari))


## Tangan kosong: telapak ke badan. Membuka saat terulur tinggi, jauh ke depan, atau saat
## badan merendah ke lantai, dan mengepal longgar saat berlari.
func _santai(i: int, p: Array[Vector3]) -> void:
	var ulur: Vector3 = p[TANGAN_KA + i]
	var rendah: float = smoothstep(0.22, 0.32, -p[PINGGUL].y)
	var lari: float = smoothstep(8.0, 13.0, p[PINGGUL_R].x) * (1.0 - rendah)
	var buka: float = maxf(smoothstep(-0.2, 0.15, ulur.y), 0.8 * rendah)
	buka = maxf(buka, 0.7 * smoothstep(0.34, 0.46, ulur.z) * (1.0 - lari))
	var ideal: float = 2.0 - 2.0 * buka + (1.0 - buka) * lari
	if absf(ideal - float(_buka[i])) > LEWAT:
		_buka[i] = clampi(roundi(ideal), 0, Tangan.TAHAP - 1)
	var tangan: MeshInstance3D = bagian["tangan" + _sisi(i)]
	tangan.mesh = Tangan.lepas(_tanda(i), _buka[i])
	tangan.basis = (bagian["hasta" + _sisi(i)] as Node3D).basis * Basis(Vector3.UP, 1.75 * _tanda(i)) * Basis(Vector3.RIGHT, lerpf(0.12, -0.35, buka))
	_pilin_hasta(i)


## Memilin lengan bawah sampai ujungnya searah dengan ibu jari.
func _pilin_hasta(i: int) -> void:
	var s: float = _tanda(i)
	var hasta: MeshInstance3D = bagian["hasta" + _sisi(i)]
	var ibu: Vector3 = hasta.basis.inverse() * ((bagian["tangan" + _sisi(i)] as Node3D).basis.x * s)
	# Nol saat telapaknya ke depan, seperempat putaran saat ibu jarinya menjauhi siku.
	var putar: float = PI / 2.0 + wrapf(atan2(-ibu.z, ibu.x * s) - PI / 2.0, -PI, PI)
	var ideal: float = putar / Tangan.PILIN
	if absf(ideal - float(_pilin[i])) > LEWAT:
		_pilin[i] = clampi(roundi(ideal), 0, Tangan.TAHAP - 1)
	hasta.mesh = Tangan.hasta(s, _pilin[i])
