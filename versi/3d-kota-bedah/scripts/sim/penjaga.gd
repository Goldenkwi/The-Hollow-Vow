extends "res://versi/3d-kota-bedah/scripts/sim/musuh.gd"
## Penjaga Peti: dikubur berdiri supaya bisa menjaga makam. Tutup petinya menahan setiap
## tebasan dari depan. Tangkis pukulannya, hantam dari udara, atau putari ke punggungnya.
## Saat memukul dan sesudahnya tutup itu tidak menutupi badannya.

enum { DORONG, HANTAM }

const NYAWA: int = 250
const SERANGAN: Array = [
	[33, 9, 42, 8.0, 2.0, 120.0, 17, 9, "dorong"],
	[42, 8, 58, 4.4, 2.7, 95.0, 25, 8, "hantam_peti"],
]

## Tick sejak tutup petinya terakhir menahan tebasan.
var tahan: int = 99


func _init() -> void:
	jenis = "penjaga"
	nama = "Penjaga Peti"
	nyawa = NYAWA
	hidup = NYAWA
	tabah = 260
	tabah_bangkit = 330
	jalan_laju = 2.2
	kejar_laju = 3.7
	putari_laju = 1.9
	datang_tick = 65
	limbung_tangkis = 96
	jurus = SERANGAN
	jari = 0.5
	tinggi = 1.95


func tick(arena: Object) -> void:
	tahan += 1
	super.tick(arena)


func _tertutup() -> bool:
	return state == JALAN or state == DATANG or (state == SIAP and sisa_siap() > 14)


func terima(luka: int, goyah: int, dorong: Vector2, naik: float, arena: Object) -> void:
	if not tidur and naik <= 0.0 and _tertutup() and dorong.normalized().dot(depan()) < -0.25:
		tahan = 0
		tabah -= goyah / 4
		atur_datar(dorong * 0.25)
		arena.catat("tahan_peti", letak, {"siapa": self, "arah": dorong.normalized()})
		if tabah <= 0:
			limbung(limbung_habis, arena)
		return
	super.terima(luka, goyah, dorong, naik, arena)


func _pikir(arena: Object, jarak: float, beda: float) -> void:
	if absf(beda) >= 0.9:
		return
	if jarak < 2.7:
		_ancang(HANTAM if arena.acak.randf() < 0.5 else DORONG, arena)
	elif jarak < 4.0 and arena.acak.randf() < 0.04:
		_ancang(DORONG, arena)


func _sambung(arena: Object, jarak: float) -> bool:
	if serangan == DORONG and jarak < 3.4 and arena.acak.randf() < 0.4:
		_ancang(HANTAM, arena)
		return true
	return false
