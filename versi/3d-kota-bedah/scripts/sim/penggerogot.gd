extends "res://versi/3d-kota-bedah/scripts/sim/musuh.gd"
## Penggerogot: murid yang dijahit merangkak dan dibesarkan dari sisa meja bedah. Larinya
## paling cepat, badannya paling rapuh. Ia mengitari, menerjang, lalu mundur lagi.
## Semua gigitannya rendah, jadi bisa dilompati.

enum { GIGIT, KOYAK, TERJANG }

const NYAWA: int = 140
const SERANGAN: Array = [
	[26, 8, 26, 8.0, 1.9, 100.0, 14, 8, "gigit"],
	[27, 9, 36, 7.0, 2.0, 120.0, 16, 8, "koyak", false],
	[34, 18, 40, 14.5, 1.5, 150.0, 20, 9, "terjang"],
]


func _init() -> void:
	jenis = "penggerogot"
	nama = "Penggerogot"
	nyawa = NYAWA
	hidup = NYAWA
	tabah = 150
	tabah_bangkit = 220
	jalan_laju = 4.0
	kejar_laju = 7.6
	putari_laju = 5.0
	datang_tick = 40
	limbung_tangkis = 80
	sabar = 2
	jurus = SERANGAN
	jari = 0.42
	tinggi = 1.0
	capai = 0.8


func _mau(arah: Vector2, jarak: float, beda: float) -> Vector2:
	# Berputar lebar, dan berganti arah supaya tidak mudah ditebak.
	if umur % 90 == 0:
		sisi = -sisi
	if jarak < 6.0 and (not giliran or umur < 34):
		return arah.orthogonal() * sisi * putari_laju + arah * clampf(jarak - 4.4, -1.0, 1.0) * 3.2
	return super._mau(arah, jarak, beda)


func _maju_siap(jarak: float) -> float:
	return -1.4 if serangan == TERJANG else (3.0 * galak if jarak > 1.6 else 0.0)


func _pikir(arena: Object, jarak: float, beda: float) -> void:
	if absf(beda) >= 0.9:
		return
	if jarak < 2.3:
		_ancang(GIGIT, arena)
	elif jarak > 3.2 and jarak < 6.4 and umur > 34 and arena.acak.randf() < 0.14 * galak:
		_ancang(TERJANG, arena)


func _sambung(arena: Object, jarak: float) -> bool:
	if serangan == GIGIT and jarak < 2.8 and arena.acak.randf() < 0.6:
		_ancang(KOYAK, arena)
		return true
	return false


## Dipukul dua kali, ia melompat mundur lalu menerjang lagi.
func _balas(arena: Object) -> void:
	_dipukul = 0
	rangkai = 0
	var mundur: Vector2 = -depan() + depan().orthogonal() * sisi * 0.7
	if arena.medan.halang(datar() + mundur.normalized() * 2.6, jari, letak.y + 0.4, letak.y + tinggi) == null:
		geser(mundur, 11.0, 14, "mundur", TERJANG, arena)
		sisi = -sisi
	else:
		_ancang(GIGIT, arena)
