extends "res://versi/3d-kota-bedah/scripts/sim/musuh.gd"
## Penarik Mayat: dulu mengumpulkan jasad untuk meja bedah, dengan kait dari kejauhan.
## Dari jauh ia melempar kait berantai yang terbang lurus. Yang kena ditarik ke depannya.
## Melangkah ke samping sudah cukup untuk lolos, dan kait yang ditangkis menarik balik
## pemiliknya sampai limbung.

enum { KAIT, SABIT, SEPAK }

const NYAWA: int = 230
const SERANGAN: Array = [
	[40, 30, 44, 0.0, 0.0, 0.0, 12, 10, "kait"],
	[34, 9, 40, 6.0, 2.6, 130.0, 22, 9, "sabit"],
	[26, 8, 34, 5.0, 2.0, 110.0, 12, 8, "sepak"],
]
const LAJU_KAIT: float = 12.0
## Paling cepat sekian tick di antara dua lemparan.
const JEDA_KAIT: Array = [80, 150]

var _tunggu: int = 30


func _init() -> void:
	jenis = "penarik"
	nama = "Penarik Mayat"
	nyawa = NYAWA
	hidup = NYAWA
	tabah = 300
	tabah_bangkit = 380
	jalan_laju = 2.6
	kejar_laju = 4.4
	putari_laju = 2.2
	datang_tick = 60
	limbung_tangkis = 86
	sabar = 4
	jurus = SERANGAN
	jari = 0.42
	tinggi = 1.95


func melempar() -> bool:
	return serangan == KAIT


func tick(arena: Object) -> void:
	if state == JALAN:
		_tunggu = maxi(0, _tunggu - 1)
	super.tick(arena)


func _maju_siap(jarak: float) -> float:
	if serangan == KAIT:
		return 0.0
	return 2.0 * galak if jarak > 1.9 else -0.3


func _mau(arah: Vector2, jarak: float, beda: float) -> Vector2:
	# Menunggu kaitnya siap sambil menjaga jarak lempar.
	if giliran and _tunggu == 0 and jarak > 4.4 and jarak < 8.0 and absf(beda) < 0.9:
		return arah.orthogonal() * sisi * 1.0
	return super._mau(arah, jarak, beda)


func _pikir(arena: Object, jarak: float, beda: float) -> void:
	if absf(beda) >= 0.9:
		return
	if jarak < 1.7 and arena.acak.randf() < 0.4:
		_ancang(SEPAK, arena)
	elif jarak < 3.0:
		_ancang(SABIT, arena)
	elif _tunggu == 0 and jarak > 4.4 and jarak < 8.6 and arena.boleh_lempar(self):
		_ancang(KAIT, arena)


func _lepas(arena: Object, _ke: Vector2, _jarak: float) -> void:
	if serangan != KAIT:
		return
	_tunggu = arena.acak.randi_range(int(JEDA_KAIT[0]), int(JEDA_KAIT[1]))
	var d: Vector2 = depan()
	arena.lempar_kait(self, letak + Vector3(d.x * 0.6, 1.15, d.y * 0.6), d * LAJU_KAIT, int(jurus[KAIT][6]))


## Tendangan mendorong pemain ke jarak sabitnya.
func _sambung(arena: Object, jarak: float) -> bool:
	if serangan == SEPAK and jarak < 3.4 and arena.acak.randf() < 0.6:
		_ancang(SABIT, arena)
		return true
	return false


func _balas(arena: Object) -> void:
	_dipukul = 0
	rangkai = 0
	_ancang(SEPAK, arena)
