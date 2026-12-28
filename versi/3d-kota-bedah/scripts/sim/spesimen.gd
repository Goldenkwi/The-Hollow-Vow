extends "res://versi/3d-kota-bedah/scripts/sim/musuh.gd"
## Spesimen Jahitan: berat, mengejar, dan menyerang berangkai. Tebasan biasa tidak
## menghentikannya, jadi pemain harus menangkis, melesat, atau tahu kapan berhenti.
## Tingkat kesulitannya diukur dengan tools/ukur_sulit.gd.

## Jenis serangan.
enum { GERGAJI, TERJANG, BALIK, PUTAR }

const NYAWA: int = 180
const TABAH: int = 420
## Dipukul sebanyak ini tanpa jeda, ia membalas dengan putaran penuh.
const SABAR: int = 4
const DATANG_TICK: int = 45
const SERANGAN: Array = [
	[28, 8, 28, 7.0, 2.4, 120.0, 20, 9, "gergaji"],
	[32, 14, 40, 16.0, 1.8, 140.0, 25, 9, "terjang"],
	[25, 8, 34, 7.0, 2.4, 130.0, 20, 7, "balik", false],
	[24, 8, 32, 1.5, 2.3, 360.0, 18, 0, "putar"],
]


func _init() -> void:
	jenis = "spesimen"
	nama = "Spesimen Jahitan"
	nyawa = NYAWA
	hidup = NYAWA
	tabah = TABAH
	# Sehabis limbung ia lebih waspada, jadi tidak bisa dibuat limbung terus-menerus.
	tabah_bangkit = 480
	jalan_laju = 3.3
	kejar_laju = 6.2
	datang_tick = DATANG_TICK
	sabar = SABAR
	jurus = SERANGAN
	jari = 0.38
	tinggi = 1.85


func _maju_siap(jarak: float) -> float:
	return 2.4 * galak if jarak > 1.9 and serangan != TERJANG else -0.5


func _pikir(arena: Object, jarak: float, beda: float) -> void:
	if absf(beda) >= 0.9:
		return
	if jarak < 2.9:
		_ancang(GERGAJI, arena)
	elif jarak > 3.2 and jarak < 5.5 and umur > 18 and arena.acak.randf() < 0.09 * galak:
		_ancang(TERJANG, arena)


## Iramanya berbeda, jadi menghindar sekali saja tidak cukup.
func _sambung(arena: Object, _jarak: float) -> bool:
	if serangan == GERGAJI and arena.acak.randf() < minf(0.8, 0.3 + 0.08 * float(arena.gelombang)):
		_ancang(BALIK, arena)
		return true
	if serangan == BALIK and arena.gelombang >= 4 and arena.acak.randf() < 0.35:
		_ancang(TERJANG, arena)
		return true
	return false


func _balas(arena: Object) -> void:
	_dipukul = 0
	rangkai = 0
	_ancang(PUTAR, arena)
