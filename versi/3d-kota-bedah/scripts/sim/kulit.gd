extends "res://versi/3d-kota-bedah/scripts/sim/musuh.gd"
## Kulit Kosong: orang yang dikuliti dan sekarang memakai kulitnya sendiri. Begitu
## pemain menebas ia menyelinap ke samping lalu membalas. Sesudah itu ia lengah beberapa
## saat, jadi pancing dulu dengan satu tebasan, baru serang sungguhan.

enum { SABET, LILIT }

const NYAWA: int = 120
const SERANGAN: Array = [
	[24, 7, 30, 8.0, 2.3, 130.0, 13, 7, "sabet"],
	[27, 8, 34, 9.0, 2.1, 120.0, 15, 7, "lilit", false],
]
const JEDA_ELAK: int = 150

var elak: int = 0


func _init() -> void:
	jenis = "kulit"
	nama = "Kulit Kosong"
	nyawa = NYAWA
	hidup = NYAWA
	tabah = 110
	tabah_bangkit = 150
	jalan_laju = 3.6
	kejar_laju = 6.2
	putari_laju = 3.8
	datang_tick = 45
	limbung_tangkis = 90
	jurus = SERANGAN
	jari = 0.34
	tinggi = 1.75


func tick(arena: Object) -> void:
	elak = maxi(0, elak - 1)
	var p: Object = arena.pemain
	if state == JALAN and elak == 0 and di_lantai and p.state == p.TEBAS and p.umur <= 4 and p.datar().distance_to(datar()) < 3.4 and absf(p.letak.y - letak.y) < 1.0:
		var ke: Vector2 = (p.datar() - datar()).normalized()
		for s: float in [sisi, -sisi]:
			var arah: Vector2 = ke.orthogonal() * s - ke * 0.25
			if arena.medan.halang(datar() + arah.normalized() * 2.0, jari, letak.y + 0.4, letak.y + tinggi) == null:
				elak = JEDA_ELAK
				geser(arah, 10.5, 12, "elak", LILIT, arena)
				break
	super.tick(arena)


func _pikir(arena: Object, jarak: float, beda: float) -> void:
	if absf(beda) < 0.9 and jarak < 2.9:
		_ancang(SABET, arena)


func _sambung(arena: Object, jarak: float) -> bool:
	if serangan == SABET and jarak < 3.2 and arena.acak.randf() < 0.45:
		_ancang(LILIT, arena)
		return true
	return false
