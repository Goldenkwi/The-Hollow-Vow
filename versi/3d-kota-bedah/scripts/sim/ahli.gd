extends "res://versi/3d-kota-bedah/scripts/sim/musuh.gd"
## Ahli Bedah Bertopeng: cepat dan sabar. Menusuk dari jauh, mengiris dua kali dari
## dekat, dan melompat mundur begitu dipukul supaya bisa menusuk lagi.

enum { TUSUK, IRIS, IRIS_BALIK }

const NYAWA: int = 270
const SERANGAN: Array = [
	[32, 13, 36, 21.0, 1.9, 70.0, 26, 9, "tusuk"],
	[24, 7, 24, 7.0, 2.4, 130.0, 16, 8, "iris"],
	[26, 8, 34, 7.0, 2.5, 140.0, 18, 7, "iris_balik", false],
]


func _init() -> void:
	jenis = "ahli"
	nama = "Ahli Bedah Bertopeng"
	nyawa = NYAWA
	hidup = NYAWA
	tabah = 330
	tabah_bangkit = 400
	jalan_laju = 3.2
	kejar_laju = 6.6
	putari_laju = 3.4
	limbung_tangkis = 78
	sabar = 3
	jurus = SERANGAN
	jari = 0.36
	tinggi = 2.05


func _maju_siap(jarak: float) -> float:
	return -1.2 if serangan == TUSUK else (2.4 * galak if jarak > 1.9 else 0.0)


func _mau(arah: Vector2, jarak: float, beda: float) -> Vector2:
	# Suka jarak menusuk: tidak terlalu dekat, tidak terlalu jauh.
	if giliran and jarak > 3.4 and jarak < 6.2 and absf(beda) < 0.9:
		return arah.orthogonal() * sisi * putari_laju
	return super._mau(arah, jarak, beda)


func _pikir(arena: Object, jarak: float, beda: float) -> void:
	if absf(beda) >= 0.9:
		return
	if jarak < 2.7:
		_ancang(IRIS, arena)
	elif jarak > 3.2 and jarak < 6.4 and umur > 10 and arena.acak.randf() < 0.12 * galak:
		_ancang(TUSUK, arena)


func _sambung(arena: Object, jarak: float) -> bool:
	if serangan == IRIS and arena.acak.randf() < 0.75:
		_ancang(IRIS_BALIK, arena)
		return true
	if serangan == IRIS_BALIK and jarak < 3.0 and arena.acak.randf() < 0.45 and _lega(arena):
		_mundur(arena)
		return true
	return false


func _balas(arena: Object) -> void:
	_dipukul = 0
	rangkai = 0
	if _lega(arena):
		_mundur(arena)
	else:
		_ancang(IRIS, arena)


## Ada tempat kosong 3 meter di belakangnya.
func _lega(arena: Object) -> bool:
	return arena.medan.halang(datar() - depan() * 1.6, jari, letak.y + 0.4, letak.y + tinggi) == null and arena.medan.halang(datar() - depan() * 3.0, jari, letak.y + 0.4, letak.y + tinggi) == null


func _mundur(arena: Object) -> void:
	geser(-depan() + depan().orthogonal() * sisi * 0.35, 13.0, 14, "hindar", TUSUK, arena)
	sisi = -sisi
