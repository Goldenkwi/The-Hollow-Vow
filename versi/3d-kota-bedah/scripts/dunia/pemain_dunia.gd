extends "res://versi/3d-kota-bedah/scripts/sim/pemain.gd"
## Kesatria di dunia terbuka. Dasarnya sama dengan gaya Cepat; yang ditambahkan hanya
## cangkokan. Tanpa cangkokan, setiap angkanya sama dengan pemain.gd.

const Cangkok := preload("res://versi/3d-kota-bedah/scripts/dunia/cangkok.gd")

## Keadaan tambahan: gergaji berputar atau kait yang sedang dilempar.
const KHUSUS: int = 8

const PUTAR_SIAP: int = 8
const PUTAR_LAMA: int = 48
const PUTAR_DETAK: int = 8
const PUTAR_LAJU: float = 5.2
const PUTAR_JEDA: int = 80
const PUTAR_LUKA: Array = [9, 50]
const KAIT_SIAP: int = 9
const KAIT_LAMA: int = 36
const KAIT_LAJU: float = 0.85
const KAIT_JAUH: float = 9.5
const KAIT_JEDA: int = 70
const KAIT_LUKA: Array = [10, 60]
const KAIT_LIMBUNG: int = 62
const TAHAN_LAMA: int = 54
const TAHAN_JEDA: int = 16
const TAHAN_LAJU: float = 2.6

## slot -> nama cangkokan. Slot yang tidak ada berarti tulangnya sendiri.
var cangkok: Dictionary = {}
var pedang: bool = false
## Tambahan batas nyawa dari piala di ruang dosen. Hilang saat mati.
var nyawa_tambah: int = 0
## Dari Balsam Murni. Tidak hilang saat mati.
var nyawa_tetap: int = 0
var jeda_khusus: int = 0
## Panjang kait yang sedang terulur, 0 berarti tidak ada.
var kait: float = 0.0

var _sudah_khusus: Array = []
## Kaki Kulit: sisa waktu untuk melesat kedua kalinya, 0 berarti yang berikutnya yang pertama.
var _dash_lagi: int = 0
var _jeda_dentang: int = 0


func pasang(id: String) -> void:
	if Cangkok.itu_asli(id):
		cangkok.erase(Cangkok.slot(id))
	else:
		cangkok[Cangkok.slot(id)] = id
	hitung()


func punya(id: String) -> bool:
	return cangkok.get(Cangkok.slot(id), "") == id


func hitung() -> void:
	var lengan: String = cangkok.get("lengan", "")
	alur = {"lengan_gergaji": Cangkok.ALUR_GERGAJI, "lengan_kait": Cangkok.ALUR_KAIT, "lengan_peti": Cangkok.ALUR_PETI}.get(lengan, TEBASAN)
	bersenjata = pedang or lengan != ""
	lari = Cangkok.LARI_BERAT if punya("rusuk_balsam") or punya("rusuk_bengkak") else LARI
	nyawa = NYAWA + nyawa_tambah + nyawa_tetap
	for id: String in cangkok.values():
		nyawa -= int(Cangkok.POTONG_NYAWA.get(id, 0))
	hidup = mini(hidup, nyawa)
	lompat_ganda = 0 if punya("kaki_penggerogot") else 1
	sisa_lompat = mini(sisa_lompat, lompat_ganda)
	dash_tick = Cangkok.DASH_KAKI if punya("kaki_penggerogot") else DASH_TICK


func tick(pad: Pad, arena: Object) -> void:
	jeda_khusus = maxi(0, jeda_khusus - 1)
	_dash_lagi = maxi(0, _dash_lagi - 1)
	_jeda_dentang = maxi(0, _jeda_dentang - 1)
	if state == KHUSUS:
		_tick_khusus(pad, arena)
	else:
		kait = 0.0
	var lalu: int = state
	super.tick(pad, arena)
	if state == DASH and punya("kaki_penggerogot"):
		if lalu != DASH:
			_sudah_khusus.clear()
		arena.tebas(self, 1.5, 240.0, int(Cangkok.LUKA_KAKI[0]), int(Cangkok.LUKA_KAKI[1]), 2, 5.0, _sudah_khusus)
	if state == TEBAS and tebasan == 2 and umur == int(alur[2][0]) + 1 and punya("rusuk_bilah"):
		arena.lontar_bilah(self)


func batalkan() -> void:
	super.batalkan()
	kait = 0.0
	if state == KHUSUS:
		_masuk(BEBAS)


## Kaki Kulit: lesatan pertama hampir tanpa jeda, jadi bisa langsung disusul yang kedua.
func _coba_dash(pad: Pad, arena: Object) -> bool:
	if not super._coba_dash(pad, arena):
		return false
	if punya("kaki_kulit"):
		if _dash_lagi == 0:
			_dash_lagi = dash_tick + 26
			jeda_dash = dash_tick + 1
			sisa_dash = 1
		else:
			_dash_lagi = 0
	return true


## Sedang berlindung di balik tutup peti.
func menahan() -> bool:
	return state == KHUSUS and punya("lengan_peti")


## Lengan cangkokan tidak bisa menangkis. Tombol yang sama memakai kemampuan khususnya.
func _mulai_tangkis(arena: Object) -> void:
	if not cangkok.has("lengan"):
		super._mulai_tangkis(arena)
		return
	_ingat_tangkis = 0
	if jeda_khusus > 0:
		return
	var lawan: RefCounted = arena.terdekat(letak, 11.0 if punya("lengan_kait") else 5.0)
	if lawan != null:
		hadap = sudut(lawan.datar() - datar())
	_sudah_khusus.clear()
	_masuk(KHUSUS)
	arena.catat("khusus", letak, {"id": cangkok["lengan"]})


func _tick_khusus(pad: Pad, arena: Object) -> void:
	# umur baru dinaikkan di tick dasar, jadi yang dipakai di sini nilai sesudahnya.
	var kini: int = umur + 1
	if punya("lengan_peti"):
		menuju_datar(pad.gerak * TAHAN_LAJU, 60.0)
		_jatuh(pad)
		if kini >= TAHAN_LAMA or (kini > 12 and _ingat_tebas > 0):
			jeda_khusus = TAHAN_JEDA
			_masuk(BEBAS)
		return
	if punya("lengan_gergaji"):
		var laju_mau: float = PUTAR_LAJU if kini > PUTAR_SIAP and kini < PUTAR_LAMA - 6 else 1.0
		menuju_datar((pad.gerak if pad.gerak.length() > 0.2 else depan()) * laju_mau, 60.0)
		if kini > PUTAR_SIAP and kini < PUTAR_LAMA - 4:
			if (kini - PUTAR_SIAP) % PUTAR_DETAK == 1:
				_sudah_khusus.clear()
				arena.catat("putar_gergaji", letak, {})
			arena.tebas(self, 2.4, 360.0, int(PUTAR_LUKA[0]), int(PUTAR_LUKA[1]), 1, 1.6, _sudah_khusus)
		_jatuh(pad)
		if kini >= PUTAR_LAMA:
			jeda_khusus = PUTAR_JEDA
			_masuk(BEBAS)
		return
	menuju_datar(Vector2.ZERO, REM)
	_jatuh(pad)
	if kini == KAIT_SIAP:
		arena.catat("lempar_kait", letak, {})
	if kini >= KAIT_SIAP and _sudah_khusus.is_empty():
		kait = minf(KAIT_JAUH, float(kini - KAIT_SIAP + 1) * KAIT_LAJU)
		_cari_kait(arena)
	elif not _sudah_khusus.is_empty():
		kait = maxf(0.0, minf(kait, (_sudah_khusus[0] as RefCounted).datar().distance_to(datar())))
	if kini >= KAIT_LAMA:
		jeda_khusus = KAIT_JEDA
		kait = 0.0
		_masuk(BEBAS)


func ujung_kait() -> Vector3:
	return letak + Vector3(depan().x * kait, 1.1, depan().y * kait)


func _cari_kait(arena: Object) -> void:
	var u: Vector3 = ujung_kait()
	if arena.medan.halang(Vector2(u.x, u.z), 0.08, u.y - 0.05, u.y + 0.05) != null:
		umur = maxi(umur, KAIT_LAMA - 8)
		return
	for e: RefCounted in arena.musuh:
		if e.hancur() or absf(e.letak.y - letak.y) > 1.6 or e.datar().distance_to(Vector2(u.x, u.z)) > e.jari + 0.55:
			continue
		_sudah_khusus.append(e)
		var ke: Vector2 = (datar() - e.datar()).normalized()
		e.terima(int(KAIT_LUKA[0]), int(KAIT_LUKA[1]), Vector2.ZERO, 0.0, arena)
		arena.catat("kena", e.letak + Vector3(0, 1.0, 0), {"siapa": e, "arah": ke, "kuat": 4, "nomor": 0})
		arena.berhenti(4)
		if not e.hancur() and not e.bos:
			e.limbung(KAIT_LIMBUNG, arena)
			# Rem saat limbung 24 m/dtk2, jadi laju ini berhenti tepat di depan pemain.
			e.atur_datar(ke * sqrt(48.0 * maxf(0.0, e.datar().distance_to(datar()) - 1.5)))
		return


func _dentang(arena: Object) -> void:
	if punya("rahang_lonceng") and _jeda_dentang == 0:
		_jeda_dentang = int(Cangkok.DENTANG[2])
		arena.dentang(self, float(Cangkok.DENTANG[0]), int(Cangkok.DENTANG[1]))


func _sesuaikan(luka: int, arena: Object) -> int:
	return roundi(float(super._sesuaikan(luka, arena)) * (Cangkok.LUKA_BALSAM if punya("rusuk_balsam") else 1.0) * (Cangkok.LUKA_BILAH if punya("rusuk_bilah") else 1.0))


func racun(luka: int, arena: Object) -> void:
	if not punya("rusuk_balsam"):
		super.racun(luka, arena)


func terima(luka: int, dari: Vector2, dorong: float, arena: Object) -> String:
	if menahan() and depan().dot((dari - datar()).normalized()) > 0.1:
		atur_datar((datar() - dari).normalized() * minf(3.0, dorong * 0.35))
		arena.catat("tahan", letak, {"arah": depan()})
		arena.berhenti(5)
		_dentang(arena)
		return "lolos"
	var hasil: String = super.terima(luka, dari, dorong, arena)
	if hasil == "tangkis":
		_dentang(arena)
	if hasil == "luka":
		kait = 0.0
		if punya("rusuk_balsam"):
			arena.siram(self)
	return hasil
