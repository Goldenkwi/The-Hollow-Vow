extends "res://versi/3d-kota-bedah/scripts/sim/musuh.gd"
## Kuli Lentera: menjaga jarak dan melempar botol Balsam yang melengkung. Lenteranya
## terangkat saat akan melempar. Botolnya bisa ditangkis balik ke pelemparnya.

enum { LEMPAR, DORONG }

const NYAWA: int = 150
const SERANGAN: Array = [
	[42, 10, 44, 0.0, 0.0, 0.0, 16, 4, "lempar"],
	[26, 8, 34, 3.0, 2.3, 150.0, 14, 8, "dorong"],
]
const DEKAT: float = 5.0
const JAUH: float = 8.5
## Lama botol di udara, dalam tick, sesuai jaraknya.
const TERBANG: Array = [40, 62]
## Paling cepat sekian tick di antara dua lemparan.
const JEDA_LEMPAR: Array = [70, 120]

var _tunggu: int = 40


func _init() -> void:
	jenis = "kuli"
	nama = "Kuli Lentera"
	nyawa = NYAWA
	hidup = NYAWA
	tabah = 110
	tabah_bangkit = 170
	jalan_laju = 2.7
	kejar_laju = 4.2
	limbung_tangkis = 90
	sabar = 2
	jauh = true
	jurus = SERANGAN
	jari = 0.4
	tinggi = 1.7


func melempar() -> bool:
	return serangan == LEMPAR


func tick(arena: Object) -> void:
	if state == JALAN:
		_tunggu = maxi(0, _tunggu - 1)
	super.tick(arena)


func _mau(arah: Vector2, jarak: float, beda: float) -> Vector2:
	var mau: Vector2 = arah.orthogonal() * sisi * 1.3
	if jarak < DEKAT and absf(beda) < 1.5:
		mau -= arah * jalan_laju
	elif jarak > JAUH:
		mau += arah * kejar_laju
	return mau


func _maju_siap(_jarak: float) -> float:
	return 0.0


func _pikir(arena: Object, jarak: float, beda: float) -> void:
	if jarak < 2.2 and absf(beda) < 0.9:
		_ancang(DORONG, arena)
	elif _tunggu == 0 and jarak > 2.6 and jarak < 13.0 and arena.boleh_lempar(self):
		_ancang(LEMPAR, arena)


## Dipukul dua kali, ia mengayunkan tongkat lenteranya.
func _balas(arena: Object) -> void:
	_dipukul = 0
	_ancang(DORONG, arena)


func _lepas(arena: Object, ke: Vector2, jarak: float) -> void:
	if serangan != LEMPAR:
		return
	_tunggu = arena.acak.randi_range(int(JEDA_LEMPAR[0]), int(JEDA_LEMPAR[1]))
	var kanan: Vector2 = Vector2(-depan().y, depan().x)
	var dari: Vector3 = letak + Vector3(depan().x * 0.35 + kanan.x * 0.3, 1.75, depan().y * 0.35 + kanan.y * 0.3)
	var terbang: int = int(lerpf(float(TERBANG[0]), float(TERBANG[1]), clampf((jarak - 3.0) / 8.0, 0.0, 1.0)))
	# Sedikit mendahului arah lari pemain, tapi tidak penuh, supaya tetap bisa dihindari.
	var tuju: Vector2 = datar() + ke + (arena.pemain.laju_datar() * float(terbang) / 60.0 * 0.45).limit_length(2.2)
	arena.lempar_botol(self, dari, Vector3(tuju.x, arena.pemain.letak.y, tuju.y), terbang, int(jurus[LEMPAR][6]))
