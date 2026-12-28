extends "res://versi/3d-kota-bedah/scripts/sim/musuh.gd"
## Si Bengkak: jasad yang terlalu lama direndam. Lambat, dan perutnya yang memukul. Begitu
## nyawanya tinggal seperempat ia membesar lalu meledak: hancurkan sebelum itu, atau menjauh.
## Ledakannya juga mengenai teman-temannya.

enum { GEBUK, MUNTAH, LEDAK }

const NYAWA: int = 240
const SERANGAN: Array = [
	[42, 9, 48, 4.6, 2.3, 150.0, 22, 8, "gebuk"],
	[46, 10, 50, 0.0, 0.0, 0.0, 10, 10, "muntah"],
	[96, 2, 2, 0.0, 0.0, 0.0, 0, 0, "ledak", false],
]
const BATAS: float = 0.26
const JARI_LEDAK: float = 3.3
const LUKA_LEDAK: int = 30
const JEDA_MUNTAH: Array = [150, 240]

var membesar: bool = false
var _tunggu: int = 70


func _init() -> void:
	jenis = "bengkak"
	nama = "Si Bengkak"
	nyawa = NYAWA
	hidup = NYAWA
	tabah = 340
	tabah_bangkit = 380
	jalan_laju = 1.9
	kejar_laju = 3.0
	putari_laju = 1.6
	datang_tick = 60
	limbung_tangkis = 80
	jurus = SERANGAN
	jari = 0.55
	tinggi = 1.8


func melempar() -> bool:
	return serangan == MUNTAH


## Kempis lagi. Tanpa ini ia bangun dengan nyawa penuh lalu langsung meledak.
func lupa() -> void:
	membesar = false
	_tunggu = 70


func tick(arena: Object) -> void:
	if state == JALAN:
		_tunggu = maxi(0, _tunggu - 1)
		if membesar and di_lantai:
			_ancang(LEDAK, arena)
	super.tick(arena)


func _maju_siap(jarak: float) -> float:
	if serangan == LEDAK:
		return 1.7 if jarak > 1.6 else 0.0
	return 0.0 if serangan == MUNTAH else super._maju_siap(jarak)


func _pikir(arena: Object, jarak: float, beda: float) -> void:
	if absf(beda) >= 0.9:
		return
	if jarak < 2.6:
		_ancang(GEBUK, arena)
	elif _tunggu == 0 and jarak > 3.6 and jarak < 8.0 and arena.boleh_lempar(self):
		_ancang(MUNTAH, arena)


func _lepas(arena: Object, _ke: Vector2, _jarak: float) -> void:
	if serangan == MUNTAH:
		_tunggu = arena.acak.randi_range(int(JEDA_MUNTAH[0]), int(JEDA_MUNTAH[1]))
		var d: Vector2 = depan()
		arena.lempar_botol(self, letak + Vector3(d.x * 0.5, 1.35, d.y * 0.5), arena.pemain.letak, 46, int(jurus[MUNTAH][6]))
	elif serangan == LEDAK:
		meledak(arena)


func meledak(arena: Object) -> void:
	hidup = 0
	_habis(Vector2.ZERO, arena)
	arena.ledakan(self, letak, JARI_LEDAK, LUKA_LEDAK)


func terima(luka: int, goyah: int, dorong: Vector2, naik: float, arena: Object) -> void:
	super.terima(luka, goyah, dorong, naik, arena)
	if state != HANCUR and not membesar and hidup <= roundi(float(nyawa) * BATAS):
		membesar = true
		if state != LIMBUNG:
			giliran = false
			_ancang(LEDAK, arena)
