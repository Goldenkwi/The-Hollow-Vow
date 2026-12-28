extends "res://versi/3d-kota-bedah/scripts/sim/musuh.gd"
## Juru Susun Tulang, bos kecil di Rumah Tulang. Ia menyusun kerangka dari tulang orang yang
## berbeda-beda, dan lengan kanannya sendiri juga pinjaman. Tiap kali dibuat limbung lengan
## itu copot. Ia harus berjalan ke dinding tulang untuk memasang yang lain, dan sampai lengan
## barunya terpasang ia hanya bisa menampar.

const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")

enum { SAPU, PUKUL, GARUK, LEMPAR, GIGIT, GIGIT_LAGI, TAMPAR }

const NYAWA: int = 800
const SERANGAN: Array = [
	[36, 10, 26, 6.0, 3.0, 170.0, 18, 9, "sapu"],
	[32, 8, 50, 5.0, 2.8, 80.0, 24, 8, "pukul", false],
	[30, 8, 26, 6.0, 2.5, 130.0, 14, 8, "garuk"],
	[36, 8, 34, 0.0, 0.0, 0.0, 11, 5, "lempar"],
	[34, 12, 24, 12.0, 2.0, 80.0, 18, 9, "gigit"],
	[28, 10, 46, 9.0, 2.0, 80.0, 18, 8, "gigit", false],
	[32, 8, 40, 5.0, 2.1, 110.0, 9, 8, "tampar"],
]
## Tulang paha dipakai memukul, rusuk untuk menggaruk dan dilempar, rahang untuk menggigit.
## Urutannya sama dengan dinding-dindingnya di RAK_TULANG, denah.gd.
const LENGAN: Array[String] = ["paha", "rusuk", "rahang"]
const CARI_LAJU: float = 4.4
## Kalau jalannya ke dinding terhalang selama ini, ia memasang yang ada di dekatnya.
const CARI_TICK: int = 300
const PASANG_TICK: int = 84
const BANYAK_RUSUK: int = 3
const SEBAR: float = 15.0
const LAJU_RUSUK: float = 11.5

## Kosong berarti lengannya baru copot.
var lengan: String = LENGAN[0]
var _rak: int = 0
var _cari: int = 0


func _init() -> void:
	jenis = "juru_susun"
	nama = "Juru Susun Tulang"
	nyawa = NYAWA
	hidup = NYAWA
	tabah = 520
	tabah_bangkit = 560
	jalan_laju = 2.5
	kejar_laju = 4.6
	putari_laju = 2.2
	datang_tick = 80
	limbung_tangkis = 64
	limbung_habis = 80
	jurus = SERANGAN
	jari = 0.5
	tinggi = 2.2


func melempar() -> bool:
	return serangan == LEMPAR


## Sedang memunggungi pemain, memilih dan memasang lengannya di dinding tulang.
func memasang() -> bool:
	return state == GESER and geser_gerak == "pasang"


func limbung(lama_tick: int, arena: Object) -> void:
	if lengan != "":
		arena.catat("lengan_lepas", letak, {"siapa": self, "lengan": lengan})
		_rak = (LENGAN.find(lengan) + 1) % LENGAN.size()
		lengan = ""
	_cari = 0
	super.limbung(lama_tick, arena)


func tick(arena: Object) -> void:
	if tidur or not memasang():
		super.tick(arena)
		return
	umur += 1
	kena += 1
	menuju_datar(Vector2.ZERO, 40.0)
	putar_ke(sudut(datar() - (Denah.RUANG["tulang"]["kotak"] as Rect2).get_center()), 0.2)
	laju.y = -0.5 if di_lantai else maxf(-16.0, laju.y - GRAVITASI * DT)
	langkah(arena.medan)
	if umur >= geser_tick:
		lengan = LENGAN[_rak]
		arena.catat("lengan_pasang", letak, {"siapa": self, "lengan": lengan})
		_masuk(JALAN)


## Tanpa lengan ia tidak mengejar. Yang berdiri di jalannya ditampar.
func _tick_jalan(arena: Object, ke: Vector2, jarak: float, beda: float) -> void:
	if lengan != "":
		super._tick_jalan(arena, ke, jarak, beda)
		return
	_cari += 1
	var ke_rak: Vector2 = Denah.RAK_TULANG[_rak] - datar()
	if ke_rak.length() < 0.45 or _cari > CARI_TICK:
		giliran = false
		geser(Vector2.ZERO, 0.0, PASANG_TICK, "pasang", -1, arena)
		return
	if giliran and _jeda == 0 and jarak < 1.8 and absf(beda) < 0.9 and arena.boleh_mulai() and not arena.pemain.mati() and absf(depan().angle_to(ke)) < 0.6:
		_ancang(TAMPAR, arena)
		return
	var mau: Vector2 = ke_rak.normalized() * CARI_LAJU * galak
	if dinding != Vector2.ZERO:
		mau += dinding.orthogonal() * sisi * 2.4
	menuju_datar(mau, 34.0)
	putar_ke(sudut(ke_rak), 0.14)


func _maju_siap(jarak: float) -> float:
	match serangan:
		LEMPAR:
			return -0.6
		GIGIT, GIGIT_LAGI:
			return -1.2
	return 3.0 * galak if jarak > 2.1 else 0.0


func _pikir(arena: Object, jarak: float, beda: float) -> void:
	var rapat: bool = absf(beda) < 0.9
	match lengan:
		"paha":
			if rapat and jarak < 3.0:
				_ancang(SAPU, arena)
		"rusuk":
			if rapat and jarak < 2.5:
				_ancang(GARUK, arena)
			elif jarak < 10.0 and umur > 26:
				_ancang(LEMPAR, arena)
		"rahang":
			if rapat and jarak < 4.8 and umur > 12:
				_ancang(GIGIT, arena)


func _sambung(arena: Object, jarak: float) -> bool:
	match serangan:
		SAPU:
			if jarak < 3.6 and arena.acak.randf() < 0.65:
				_ancang(PUKUL, arena)
				return true
		GARUK:
			if arena.acak.randf() < 0.45:
				_ancang(LEMPAR, arena)
				return true
		GIGIT:
			_ancang(GIGIT_LAGI, arena)
			return true
	return false


func _lepas(arena: Object, ke: Vector2, _jarak: float) -> void:
	if serangan != LEMPAR:
		return
	for i: int in BANYAK_RUSUK:
		var a: Vector2 = ke.normalized().rotated(deg_to_rad((float(i) - float(BANYAK_RUSUK - 1) * 0.5) * SEBAR))
		arena.lempar_jarum(self, letak + Vector3(a.x * 0.8, 1.15 + (arena.pemain.letak.y - letak.y), a.y * 0.8), a * LAJU_RUSUK, int(jurus[LEMPAR][6]))
