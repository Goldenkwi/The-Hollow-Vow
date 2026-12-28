extends "res://versi/3d-kota-bedah/scripts/sim/musuh.gd"
## Manusia Luka: gambar pelajaran yang ditiru pada orang sungguhan. Semua senjata masih
## menancap di badannya. Dari jauh ia mencabut tiga bilah dan melemparnya beruntun; tiap
## bilah bisa ditangkis balik. Dari dekat ia menebas dan menikam.

enum { TEBAS, TIKAM, LEMPAR }

const NYAWA: int = 190
const SERANGAN: Array = [
	[30, 8, 34, 6.0, 2.2, 115.0, 16, 8, "tebas"],
	[27, 9, 38, 8.0, 2.2, 70.0, 18, 8, "tikam", false],
	[36, 34, 46, 0.0, 0.0, 0.0, 11, 10, "lempar"],
]
const LAJU_BILAH: float = 11.5
## Tick lemparan di dalam serangannya.
const BERUNTUN: Array[int] = [1, 13, 25]
const JEDA_LEMPAR: Array = [110, 190]

var _tunggu: int = 50


func _init() -> void:
	jenis = "manusia_luka"
	nama = "Manusia Luka"
	nyawa = NYAWA
	hidup = NYAWA
	tabah = 230
	tabah_bangkit = 300
	jalan_laju = 2.9
	kejar_laju = 4.8
	datang_tick = 50
	sabar = 4
	jurus = SERANGAN
	jari = 0.38
	tinggi = 1.8


func melempar() -> bool:
	return serangan == LEMPAR


func tick(arena: Object) -> void:
	if state == JALAN:
		_tunggu = maxi(0, _tunggu - 1)
	super.tick(arena)


func _maju_siap(jarak: float) -> float:
	return 0.0 if serangan == LEMPAR else super._maju_siap(jarak)


func _pikir(arena: Object, jarak: float, beda: float) -> void:
	if absf(beda) >= 0.9:
		return
	if jarak < 2.8:
		_ancang(TIKAM if arena.acak.randf() < 0.35 else TEBAS, arena)
	elif _tunggu == 0 and jarak > 3.8 and jarak < 9.0 and arena.boleh_lempar(self):
		_ancang(LEMPAR, arena)


func _tick_serang(arena: Object, p: Object, ke: Vector2, jarak: float, beda: float) -> void:
	if serangan == LEMPAR:
		putar_ke(sudut(ke), 0.05)
		if BERUNTUN.has(umur) and not p.mati():
			var d: Vector2 = depan()
			arena.lempar_jarum(self, letak + Vector3(d.x * 0.6, 1.25, d.y * 0.6), d * LAJU_BILAH, int(jurus[LEMPAR][6]))
			_tunggu = arena.acak.randi_range(int(JEDA_LEMPAR[0]), int(JEDA_LEMPAR[1]))
	super._tick_serang(arena, p, ke, jarak, beda)


func _sambung(arena: Object, jarak: float) -> bool:
	if serangan == TEBAS and rangkai == 0 and jarak < 3.2 and arena.acak.randf() < 0.5:
		_ancang(TIKAM, arena)
		return true
	return false


func _balas(arena: Object) -> void:
	_dipukul = 0
	rangkai = 1
	_ancang(TEBAS, arena)
