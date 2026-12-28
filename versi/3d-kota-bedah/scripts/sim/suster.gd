extends "res://versi/3d-kota-bedah/scripts/sim/musuh.gd"
## Suster Lonceng: dulu membunyikan lonceng tiap kali ada pasien yang mati. Lonceng besarnya
## dihantam ke lantai dan gelombangnya harus dilompati. Dentangnya memulihkan teman-temannya,
## jadi ia yang harus dijatuhkan lebih dulu. Memukulnya sampai limbung menghentikan dentang.

enum { AYUN, LONCENG, DENTANG }

const NYAWA: int = 150
const SERANGAN: Array = [
	[29, 8, 36, 5.0, 2.4, 125.0, 15, 8, "ayun"],
	[40, 6, 46, 0.0, 1.9, 120.0, 16, 8, "lonceng"],
	[62, 10, 40, 0.0, 0.0, 0.0, 0, 0, "dentang"],
]
const JARI_KEJUT: float = 5.6
const LUKA_KEJUT: int = 12
const JARI_PULIH: float = 9.0
## Bagian nyawa penuh yang dikembalikan ke tiap teman.
const PULIH_BAGI: float = 0.2
const JEDA_DENTANG: int = 420

var _tunggu: int = 150


func _init() -> void:
	jenis = "suster"
	nama = "Suster Lonceng"
	nyawa = NYAWA
	hidup = NYAWA
	tabah = 150
	tabah_bangkit = 220
	jalan_laju = 2.5
	kejar_laju = 4.0
	putari_laju = 2.0
	datang_tick = 55
	sabar = 4
	jurus = SERANGAN
	jari = 0.4
	tinggi = 1.85


## Dentangnya tidak mengenai siapa pun, jadi tidak berkilat.
func melempar() -> bool:
	return serangan == DENTANG


func tick(arena: Object) -> void:
	if not tidur:
		_tunggu = maxi(0, _tunggu - 1)
		if state == JALAN and _tunggu == 0 and di_lantai and not arena.pemain.mati() and _ada_yang_luka(arena):
			_ancang(DENTANG, arena)
	super.tick(arena)


func _ada_yang_luka(arena: Object) -> bool:
	for e: RefCounted in arena.musuh:
		if e != self and not e.hancur() and not e.tidur and not e.bos and e.hidup < e.nyawa * 7 / 10 and e.datar().distance_to(datar()) < JARI_PULIH and absf(e.letak.y - letak.y) < 1.5:
			return true
	return false


func _maju_siap(jarak: float) -> float:
	return super._maju_siap(jarak) if serangan == AYUN else 0.0


func _mau(arah: Vector2, jarak: float, beda: float) -> Vector2:
	# Selama belum gilirannya ia berdiri di belakang temannya.
	if not giliran and jarak < 6.5:
		return arah.orthogonal() * sisi * putari_laju + arah * clampf(jarak - 5.4, -1.0, 1.0) * 2.4
	return super._mau(arah, jarak, beda)


func _pikir(arena: Object, jarak: float, beda: float) -> void:
	if absf(beda) >= 0.9:
		return
	if jarak < 2.6:
		_ancang(AYUN if arena.acak.randf() < 0.55 else LONCENG, arena)
	elif jarak < 4.2 and arena.acak.randf() < 0.06:
		_ancang(LONCENG, arena)


func _lepas(arena: Object, _ke: Vector2, _jarak: float) -> void:
	if serangan != DENTANG:
		return
	_tunggu = JEDA_DENTANG
	arena.catat("dentang", letak, {"siapa": self, "jari": JARI_PULIH})
	for e: RefCounted in arena.musuh:
		if e != self and not e.hancur() and not e.tidur and not e.bos and e.datar().distance_to(datar()) < JARI_PULIH and absf(e.letak.y - letak.y) < 1.5:
			e.hidup = mini(e.nyawa, e.hidup + roundi(float(e.nyawa) * PULIH_BAGI))
			arena.catat("pulih_musuh", e.letak, {"siapa": e})


func _selesai(arena: Object) -> void:
	if serangan == LONCENG:
		arena.gelombang_kejut(self, letak, JARI_KEJUT, LUKA_KEJUT)


func _balas(arena: Object) -> void:
	_dipukul = 0
	_ancang(LONCENG, arena)
