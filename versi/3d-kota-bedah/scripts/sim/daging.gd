extends "res://versi/3d-kota-bedah/scripts/sim/musuh.gd"
## Daging Lo, bos akhir: tubuh kesatria tanpa tulang. Mulanya merangkak dan menerkam.
## Setelah punya tulang kaki ia berdiri, melesat, dan memakai rangkaian tebasan yang
## sama dengan pemain.
##
## Di dunia terbuka bentuknya dirakit dari tulang yang ditinggalkan pemain, lihat rakit():
## tiap tulang mengubah satu hal yang terlihat. Di cerita empat tempat dan di latihan ia
## merebut tulang penonton saat darahnya tinggal setengah.

enum { CAKAR, CAKAR_BALIK, TERKAM, TEBAS_1, TEBAS_2, TUSUK, SAPU, PUKUL_1, PUKUL_2, TERJANG, JERIT }

const NYAWA: int = 1450
const SERANGAN: Array = [
	[26, 8, 26, 6.5, 2.3, 140.0, 16, 8, "cakar"],
	[26, 8, 34, 6.5, 2.3, 140.0, 18, 7, "cakar_balik", false],
	[32, 17, 40, 15.0, 1.7, 160.0, 24, 9, "terkam"],
	[28, 8, 24, 7.5, 2.5, 130.0, 18, 8, "tebas_1"],
	[26, 8, 24, 7.5, 2.5, 130.0, 18, 7, "tebas_2", false],
	[34, 12, 44, 18.0, 2.1, 80.0, 28, 9, "tusuk", false],
	# Punya lengan tapi tidak punya kaki: menyapu rendah dengan pedang. Bisa dilompati.
	[32, 9, 36, 5.0, 2.9, 170.0, 22, 8, "sapu", false],
	# Punya kaki tapi tidak punya lengan: berdiri, memukul dengan tangan kosong.
	[28, 8, 26, 7.0, 2.0, 120.0, 14, 8, "tebas_1"],
	[26, 8, 28, 7.0, 2.0, 120.0, 14, 7, "tebas_2", false],
	[34, 12, 46, 16.0, 1.8, 90.0, 22, 9, "tusuk", false],
	# Punya rahang: menjerit. Lukanya dari gelombang di lantai, bukan dari badannya.
	[46, 6, 44, 0.0, 0.0, 10.0, 0, 8, "jerit", false],
]
const BANGKIT_TICK: int = 110
## Sapuannya setinggi betis. Lompatan yang baru saja lepas dari lantai sudah melewatinya.
const SAPU_CAPAI: float = 0.3
## Jangkauan, luka, dan jeda jeritan (tick).
const JERITAN: Array = [8.5, 14, 400]
## Tulang rusuk membuatnya lebih tahan, dan hanya itu yang menambah nyawanya.
const RUSUK_NYAWA: float = 1.2
const RUSUK_TABAH: int = 180
## Berlutut saat nyawanya tinggal sebagian ini, dan tebasan yang terlanjur lewat tidak melukai
## selama sekian tick. Selama itu tangannya juga belum sampai terulur. Kapan tebasan sesudahnya
## dihitung menolak diatur boleh_menolak() di arena_dunia.gd.
const LUTUT_NYAWA: float = 0.25
const LUTUT_KEBAL: int = 50

var berdiri: bool = false
## Sedang merebut tulang: tidak bisa dilukai dan tidak menyerang.
var bangkit: int = 0
## Tulang pemain yang ia pegang, dan apakah ia masih boleh merebut tulang orang lain.
var tulang: Array[String] = []
var merebut: bool = true
var bersenjata: bool = true
## Tanpa tulang kaki ia mencoba berdiri sekali, lalu jatuh.
var pernah_coba: bool = false
var mencoba: bool = false
## Ketiga surat sudah dibaca: sekali, menjelang habis, ia berhenti dan berlutut. Pemain boleh
## mengulurkan tangan, atau menebasnya dan meneruskan pertarungannya.
var ingat: bool = false
var berlutut: bool = false
var _lompatan: int = 0
var _tunggu_jerit: int = 150


func _init() -> void:
	jenis = "daging"
	nama = "Daging Lo"
	bos = true
	nyawa = NYAWA
	hidup = NYAWA
	tabah = 520
	tabah_bangkit = 620
	jalan_laju = 4.6
	kejar_laju = 7.4
	putari_laju = 4.8
	datang_tick = 90
	limbung_tangkis = 76
	limbung_habis = 90
	sabar = 5
	jurus = SERANGAN
	jari = 0.45
	tinggi = 1.1


## Dipakai bila pemain sudah membuang tulang kakinya sebelum sampai ke sini.
func mulai_berdiri() -> void:
	berdiri = true
	jenis = "daging_berdiri"
	tinggi = 1.8
	jalan_laju = 3.6
	kejar_laju = 6.8
	putari_laju = 3.0


## Merakit dirinya dari tulang yang ditinggalkan pemain. Dipanggil sebelum nyawanya dikali
## menurut tempatnya.
func rakit(punya: Array[String]) -> void:
	merebut = false
	tulang = punya.duplicate()
	bersenjata = tulang.has("lengan")
	if tulang.has("kaki"):
		mulai_berdiri()
	if tulang.has("rusuk"):
		nyawa = roundi(float(nyawa) * RUSUK_NYAWA)
		tabah += RUSUK_TABAH
		tabah_bangkit += RUSUK_TABAH
	if utuh():
		# Semua tulangnya sudah kembali: ia membalas secepat pemain sendiri.
		sabar = 3


func utuh() -> bool:
	return tulang.size() >= 4


func _ancang(jurus_ke: int, arena: Object) -> void:
	capai = SAPU_CAPAI if jurus_ke == SAPU else 1.5
	super._ancang(jurus_ke, arena)


## Pertarungannya selesai tanpa ada yang mati.
func menyerah() -> void:
	giliran = false
	_masuk(HANCUR)


func _berhenti(arena: Object) -> void:
	ingat = false
	berlutut = true
	giliran = false
	_masuk(LIMBUNG)
	arena.pemain.batalkan()
	arena.catat("berlutut", letak, {"siapa": self})


func tick(arena: Object) -> void:
	_tunggu_jerit = maxi(0, _tunggu_jerit - 1)
	mencoba = mencoba and state == LIMBUNG
	if ingat and hidup <= int(float(nyawa) * LUTUT_NYAWA) and state != HANCUR and state != SERANG and di_lantai:
		_berhenti(arena)
	if berlutut:
		umur += 1
		kena += 1
		atur_datar(Vector2.ZERO)
		putar_ke(sudut(arena.pemain.datar() - datar()), 0.03)
		laju.y = -0.5
		langkah(arena.medan)
		return
	if bangkit > 0:
		bangkit -= 1
		umur += 1
		kena += 1
		atur_datar(Vector2.ZERO)
		laju.y = -0.5
		langkah(arena.medan)
		if bangkit == 0:
			tabah = tabah_bangkit
			_masuk(JALAN)
		return
	if not merebut and not berdiri and not pernah_coba and hidup <= nyawa / 2 and state != HANCUR and di_lantai:
		pernah_coba = true
		galak += 0.1
		limbung(limbung_habis + 20, arena)
		mencoba = true
		arena.catat("coba_berdiri", letak, {"siapa": self})
	if merebut and not berdiri and hidup <= nyawa / 2 and state != HANCUR and di_lantai:
		mulai_berdiri()
		bangkit = BANGKIT_TICK
		_masuk(DATANG)
		arena.catat("bangkit", letak, {"siapa": self})
		return
	super.tick(arena)


func terima(luka: int, goyah: int, dorong: Vector2, naik: float, arena: Object) -> void:
	if bangkit > 0:
		return
	if berlutut:
		if umur < LUTUT_KEBAL:
			return
		# Tangannya ditolak. Ia tidak akan berlutut lagi.
		berlutut = false
		tabah = tabah_bangkit
		_masuk(JALAN)
		arena.catat("ditolak", letak, {"siapa": self})
	# Selama ia masih akan merebut tulang, ia tidak bisa mati sebelum sempat berdiri.
	if merebut and not berdiri:
		luka = mini(luka, maxi(0, (hidup - 1) / (lemah if state == LIMBUNG else 1)))
	# Yang akan berlutut juga tidak boleh habis oleh satu pukulan besar.
	if ingat:
		luka = mini(luka, maxi(0, (hidup - 1) / (lemah if state == LIMBUNG else 1)))
	super.terima(luka, goyah, dorong, naik, arena)


func _mau(arah: Vector2, jarak: float, beda: float) -> Vector2:
	if not berdiri:
		# Merayap menyamping seperti laba-laba, dan ganti arah tiap beberapa saat.
		if umur % 70 == 0:
			sisi = -sisi
		if jarak < 5.4 and umur < 50:
			return arah.orthogonal() * sisi * putari_laju + arah * clampf(jarak - 4.2, -1.0, 1.0) * 3.0
	return super._mau(arah, jarak, beda)


func _maju_siap(jarak: float) -> float:
	if serangan == TERKAM:
		return -1.6
	return 3.0 * galak if jarak > 1.9 else 0.0


func _pikir(arena: Object, jarak: float, beda: float) -> void:
	if tulang.has("rahang") and _tunggu_jerit == 0 and jarak < 6.5:
		_tunggu_jerit = int(JERITAN[2])
		_ancang(JERIT, arena)
		return
	if not berdiri:
		if jarak < 2.6 and absf(beda) < 0.9:
			_ancang(SAPU if merebut == false and bersenjata and arena.acak.randf() < 0.55 else CAKAR, arena)
		elif jarak > 3.2 and jarak < 6.4 and absf(beda) < 1.4 and umur > 40:
			_lompatan = 2 if arena.acak.randf() < 0.5 else 1
			_ancang(TERKAM, arena)
		return
	if absf(beda) >= 0.9:
		return
	if jarak < (2.8 if bersenjata else 2.3):
		_ancang(TEBAS_1 if bersenjata else PUKUL_1, arena)
	elif jarak > 3.4 and jarak < 6.5 and umur > 14:
		# Melesat mendekat seperti pemain, atau langsung menusuk.
		if arena.acak.randf() < 0.5:
			var arah: Vector2 = (arena.pemain.datar() - datar()).normalized()
			geser(arah.rotated(0.5 * sisi), 12.0, clampi(int((jarak - 2.2) / 12.0 * 60.0), 6, 18), "dash", TEBAS_1 if bersenjata else PUKUL_1, arena)
			sisi = -sisi
		else:
			_ancang(TUSUK if bersenjata else TERJANG, arena)


func _sambung(arena: Object, _jarak: float) -> bool:
	match serangan:
		CAKAR:
			if arena.acak.randf() < 0.7:
				_ancang(CAKAR_BALIK, arena)
				return true
		TERKAM:
			_lompatan -= 1
			if _lompatan > 0:
				_ancang(TERKAM, arena)
				return true
		TEBAS_1:
			_ancang(TEBAS_2, arena)
			return true
		TEBAS_2:
			if utuh() or arena.acak.randf() < 0.7:
				_ancang(TUSUK, arena)
				return true
		PUKUL_1:
			_ancang(PUKUL_2, arena)
			return true
	return false


func _selesai(arena: Object) -> void:
	if serangan == JERIT:
		arena.gelombang_kejut(self, letak, float(JERITAN[0]), int(JERITAN[1]))
		arena.catat("jerit", letak, {"siapa": self})


func _balas(arena: Object) -> void:
	_dipukul = 0
	rangkai = 0
	var mundur: Vector2 = -depan() + depan().orthogonal() * sisi * 0.6
	if arena.medan.halang(datar() + mundur.normalized() * 2.4, jari, letak.y + 0.4, letak.y + tinggi) == null:
		geser(mundur, 12.0, 12, "dash" if berdiri else "jalan", (TUSUK if bersenjata else TERJANG) if berdiri else TERKAM, arena)
		_lompatan = 1
		sisi = -sisi
	else:
		_ancang((TEBAS_1 if bersenjata else PUKUL_1) if berdiri else CAKAR, arena)
