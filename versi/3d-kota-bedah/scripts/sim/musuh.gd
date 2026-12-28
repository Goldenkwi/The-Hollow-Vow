extends "res://versi/3d-kota-bedah/scripts/sim/badan.gd"
## Dasar semua musuh: datang, jalan, mengancang, menyerang, pulih, limbung, hancur.
## Tiap jenis mengisi angkanya di _init dan menentukan sendiri kapan menyerang.

enum { DATANG, JALAN, SIAP, SERANG, PULIH, LIMBUNG, HANCUR, GESER }

const GRAVITASI: float = 34.0
## Senjatanya berkilat sekian tick sebelum pukulannya sampai. Orang butuh 12 sampai 15
## tick untuk bereaksi, jadi siapa pun yang menekan begitu melihat kilatan pasti sempat.
const KILAT: int = 18
const SABAR_TICK: int = 48
const BEBAN_JAUH: float = 1.92

# --- Sifat, diisi tiap jenis -----------------------------------------------------
## Nama berkas modelnya di view/tokoh/.
var jenis: String = ""
var nama: String = ""
## Bos punya bilah darah besar di layar.
var bos: bool = false
var nyawa: int = 100
## Pengali luka selama limbung. Yang menang adalah yang menangkis, bukan yang paling
## cepat menekan tombol.
var lemah: int = 2
var tabah_bangkit: int = 100
var jalan_laju: float = 3.0
var kejar_laju: float = 5.0
var putari_laju: float = 2.6
var datang_tick: int = 45
var limbung_tangkis: int = 84
var limbung_habis: int = 60
## Dipukul sebanyak ini tanpa jeda, ia membalas. 0 berarti tidak pernah.
var sabar: int = 0
## Tiap serangan: siap, serang, pulih (tick), laju maju, jangkau (m), lebar (derajat),
## luka, tick arah dikunci sebelum turun, nama pose, ikut dipercepat galak.
var jurus: Array = []
## Penyerang jarak jauh tidak memakai giliran.
var jauh: bool = false

# --- Keadaan ---------------------------------------------------------------------
var hidup: int = 100
var tabah: int = 100
var state: int = DATANG
var umur: int = 0
var lama_limbung: int = 0
var serangan: int = 0
var kena: int = 99
var giliran: bool = false
var sisi: float = 1.0
var jarak_tempuh: float = 0.0
## Naik tiap kali ancang-ancang baru dimulai.
var ayunan: int = 0
## Pengali kecepatan dan pemendek ancang-ancang, naik tiap gelombang.
var galak: float = 1.0
var rangkai: int = 0
## Sudah berkilat pada ancang-ancang yang sekarang.
var kilat: bool = false
var geser_tick: int = 0
var geser_laju: Vector2 = Vector2.ZERO
var geser_gerak: String = ""

## Belum tahu ada pemain. Hanya dipakai di dunia terbuka.
var tidur: bool = false
## Pekerjaannya selama belum tahu: [gerak, letak, hadap, lama (tick), gerak saat berjalan ke
## sana]. Dikerjakan berputar. Kosong berarti ia diam di tempatnya.
var kerja: Array = []
var kerja_ke: int = 0
var kerja_umur: int = 0
var kerja_jalan: bool = false
var kerja_laju: float = 1.0
## Letak dan arah peti yang ia dorong. INF bila tidak ada.
var beban: Vector3 = Vector3.INF
var beban_hadap: float = 0.0
## Caranya tahu ada pemain: jarak pandang, separuh sudut pandang (derajat), jarak yang terasa
## dari arah mana pun, dan jarak terdengarnya tebasan.
var indra: Array = [7.5, 62.0, 2.8, 7.0]
## Beda tinggi yang masih kena. Yang rendah bisa dilompati.
var capai: float = 1.5

var _sudah: bool = false
var _selang: bool = false
var _jeda: int = 0
var _dipukul: int = 0
var _sesudah_geser: int = -1


func hancur() -> bool:
	return state == HANCUR


func _masuk(s: int) -> void:
	state = s
	umur = 0


## Lama satu bagian serangan. Yang bertanda tetap tidak ikut dipercepat: jaraknya dari
## pukulan sebelumnya harus lebih lama dari jeda melesat pemain.
func lama(bagian: int) -> int:
	var d: Array = jurus[serangan]
	if bagian == 1 or (bagian == 0 and d.size() > 9 and not bool(d[9])):
		return int(d[bagian])
	return roundi(float(d[bagian]) / galak)


## Berapa tick lagi pukulannya turun.
func sisa_siap() -> int:
	return lama(0) - umur if state == SIAP else 0


## Berapa tick sesudah dilepas pukulannya mencapai sasaran sejauh ini.
func tiba(jarak: float) -> int:
	var d: Array = jurus[serangan]
	return int(clampf((jarak - float(d[4])) / maxf(0.1, float(d[3])) * 60.0, 0.0, float(d[1])))


## 0..1 ancang-ancang, 1..2 pukulan lewat, 2..3 pulih.
func alur_serang(lebih: float = 0.0) -> float:
	return float(state - SIAP) + clampf((float(umur) + lebih) / float(lama(state - SIAP)), 0.0, 1.0)


func gerak_serang() -> String:
	return str(jurus[serangan][8])


func menyerang() -> bool:
	return state == SIAP or state == SERANG


## Lemparan berkilat di bendanya, bukan di tangan pelemparnya.
func melempar() -> bool:
	return false


## Sedang di bawah tanah: tidak kena tebas, tidak bisa dikunci, dan tidak mendorong pemain.
## Hantaman dari udara tetap mengenainya.
func tersembunyi() -> bool:
	return false


func _ancang(jurus_ke: int, arena: Object) -> void:
	serangan = jurus_ke
	ayunan += 1
	kilat = false
	_masuk(SIAP)
	arena.catat("siap_musuh", letak, {"siapa": self})


## Melompat atau melesat ke satu arah, lalu langsung mengancang serangan berikutnya.
func geser(arah: Vector2, laju_geser: float, tick_geser: int, pose: String, sesudah: int, arena: Object) -> void:
	geser_laju = arah.normalized() * laju_geser
	geser_tick = tick_geser
	geser_gerak = pose
	_sesudah_geser = sesudah
	_masuk(GESER)
	arena.catat("geser_musuh", letak, {"siapa": self, "arah": arah.normalized()})


func bangun() -> void:
	tidur = false
	atur_datar(Vector2.ZERO)
	_masuk(DATANG)


## Kembali ke pekerjaan pertamanya.
func mulai_kerja() -> void:
	kerja_ke = 0
	kerja_umur = 0
	kerja_jalan = false


## Nama gerak yang digambar selama ia bekerja.
func gerak_kerja() -> String:
	var k: Array = kerja[kerja_ke]
	if kerja_jalan:
		return str(k[4]) if k.size() > 4 else "jalan"
	return str(k[0])


func _tick_kerja(arena: Object) -> void:
	letak_lalu = letak
	hadap_lalu = hadap
	if kerja.is_empty():
		return
	kerja_umur += 1
	var k: Array = kerja[kerja_ke]
	if gerak_kerja() in ["dorong_peti", "jaga"]:
		beban = letak + Vector3(depan().x, 0, depan().y) * BEBAN_JAUH
		beban_hadap = hadap
	if not kerja_jalan:
		putar_ke(float(k[2]), 0.06)
		if kerja.size() > 1 and kerja_umur >= int(k[3]):
			kerja_ke = (kerja_ke + 1) % kerja.size()
			kerja_umur = 0
			kerja_jalan = true
		return
	var ke: Vector2 = (k[1] as Vector2) - datar()
	# Kalau jalannya terhalang terlalu lama, ia bekerja di tempatnya berdiri.
	if ke.length() < 0.1 or kerja_umur > 1500:
		kerja_jalan = false
		kerja_umur = 0
		atur_datar(Vector2.ZERO)
		return
	putar_ke(sudut(ke), 0.05)
	atur_datar(ke.normalized() * minf(kerja_laju * maxf(0.0, depan().dot(ke.normalized())), ke.length() * 60.0))
	laju.y = -0.5 if di_lantai else maxf(-16.0, laju.y - GRAVITASI * DT)
	langkah(arena.medan)
	jarak_tempuh += Vector2(letak.x - letak_lalu.x, letak.z - letak_lalu.z).length()


## Ditidurkan lagi karena pemain pergi. Jenis yang menyimpan keadaan sendiri, misalnya sudah
## membesar atau sudah mendengar, mengembalikannya di sini.
func lupa() -> void:
	pass


func tick(arena: Object) -> void:
	if tidur:
		var dari: Vector3 = letak - arena.pemain.letak
		var sejauh: float = Vector2(dari.x, dari.z).length()
		# Yang agak jauh bekerja selang satu tick. Dari sana bedanya tidak terlihat.
		_selang = not _selang and sejauh > arena.kerja_jauh * 0.5
		if absf(dari.y) < 4.2 and sejauh < arena.kerja_jauh and not _selang:
			_tick_kerja(arena)
		else:
			letak_lalu = letak
			hadap_lalu = hadap
		return
	umur += 1
	kena += 1
	_jeda = maxi(0, _jeda - 1)
	if kena > SABAR_TICK:
		_dipukul = 0
	var p: Object = arena.pemain
	var ke: Vector2 = p.datar() - datar()
	var jarak: float = ke.length()
	var beda: float = p.letak.y - letak.y
	match state:
		DATANG:
			atur_datar(Vector2.ZERO)
			if not kerja.is_empty():
				putar_ke(sudut(ke), 0.09)
			if umur >= datang_tick:
				_masuk(JALAN)
		JALAN:
			_tick_jalan(arena, ke, jarak, beda)
		SIAP:
			_tick_siap(arena, ke, jarak)
		SERANG:
			_tick_serang(arena, p, ke, jarak, beda)
		PULIH:
			menuju_datar(Vector2.ZERO, 40.0)
			if _kesal():
				_balas(arena)
			elif umur >= lama(2):
				_jeda = arena.acak.randi_range(6, 22)
				giliran = false
				_masuk(JALAN)
		LIMBUNG:
			menuju_datar(Vector2.ZERO, 24.0)
			if umur >= lama_limbung:
				tabah = tabah_bangkit
				_dipukul = 0
				_masuk(JALAN)
		GESER:
			atur_datar(geser_laju)
			putar_ke(sudut(ke), 0.3)
			if umur >= geser_tick:
				atur_datar(Vector2.ZERO)
				if _sesudah_geser >= 0 and not p.mati():
					_ancang(_sesudah_geser, arena)
				else:
					_masuk(JALAN)
	if state == HANCUR:
		return
	if di_lantai and laju.y <= 0.0:
		laju.y = -0.5
	else:
		laju.y = maxf(-16.0, laju.y - GRAVITASI * DT)
	langkah(arena.medan)
	jarak_tempuh += Vector2(letak.x - letak_lalu.x, letak.z - letak_lalu.z).length()


func _tick_siap(arena: Object, ke: Vector2, jarak: float) -> void:
	menuju_datar(depan() * _maju_siap(jarak), 30.0)
	# Arah dikunci di akhir ancang-ancang, jadi serangannya bisa dihindari.
	if sisa_siap() > int(jurus[serangan][7]):
		putar_ke(sudut(ke), 0.11 * galak)
	if not kilat and not melempar() and sisa_siap() + tiba(jarak) <= KILAT:
		kilat = true
		arena.catat("kilat", letak, {"siapa": self})
	if sisa_siap() <= 0:
		_sudah = false
		_masuk(SERANG)
		arena.catat("ayun_musuh", letak, {"siapa": self})
		_lepas(arena, ke, jarak)


func _tick_serang(arena: Object, p: Object, ke: Vector2, jarak: float, beda: float) -> void:
	var d: Array = jurus[serangan]
	atur_datar(depan() * float(d[3]) * (1.0 if jarak > 1.0 else 0.2))
	if not melempar() and not _sudah and jarak < float(d[4]) and absf(beda) < capai and (jarak < 0.8 or absf(depan().angle_to(ke)) <= deg_to_rad(float(d[5]) * 0.5)):
		_sudah = true
		var hasil: String = p.terima(int(d[6]), datar(), 8.0, arena)
		if hasil == "tangkis":
			limbung(limbung_tangkis, arena)
			atur_datar(-depan() * 6.0)
		elif hasil == "lolos":
			_sudah = p.state != p.DASH
		else:
			arena.berhenti(7)
	if state != SERANG or umur < int(d[1]):
		return
	_selesai(arena)
	if not p.mati() and jarak < 4.4 and _sambung(arena, jarak):
		rangkai += 1
		return
	rangkai = 0
	_masuk(PULIH)


func _tick_jalan(arena: Object, ke: Vector2, jarak: float, beda: float) -> void:
	if _kesal() and di_lantai:
		_balas(arena)
		return
	var arah: Vector2 = ke.normalized()
	var mau: Vector2 = _mau(arah, jarak, beda)
	for e: RefCounted in arena.musuh:
		# Teman di lantai lain tidak mendorong.
		if e != self and not e.hancur() and absf(e.letak.y - letak.y) < 3.0:
			var d: Vector2 = datar() - e.datar()
			if d.length() < 1.7:
				mau += d.normalized() * (1.7 - d.length()) * 3.0
	if dinding != Vector2.ZERO and di_lantai:
		if beda > 0.5 and arah.dot(-dinding) > 0.2:
			laju.y = sqrt(2.0 * GRAVITASI * 1.5)
			di_lantai = false
		else:
			mau += dinding.orthogonal() * sisi * 2.4
	menuju_datar(mau, 34.0 if di_lantai else 14.0)
	putar_ke(sudut(ke), 0.12)
	if (giliran or jauh) and di_lantai and _jeda == 0 and arena.boleh_mulai() and not arena.pemain.mati() and absf(depan().angle_to(ke)) < 0.4:
		_pikir(arena, jarak, beda)


func _kesal() -> bool:
	return sabar > 0 and _dipukul >= sabar


# --- Bagian yang boleh diganti tiap jenis ------------------------------------------

## Ke mana ia ingin berjalan.
func _mau(arah: Vector2, jarak: float, beda: float) -> Vector2:
	if not giliran and jarak < 5.0:
		# Belum giliran: memutari pemain sambil menjaga jarak.
		return arah.orthogonal() * sisi * putari_laju + arah * clampf(jarak - 3.4, -1.0, 1.0) * 2.4
	if jarak < 1.3 and absf(beda) < 0.9:
		return Vector2.ZERO
	return arah * (kejar_laju if jarak > 3.6 else jalan_laju) * galak


## Memilih serangan. Dipanggil saat gilirannya dan ia menghadap pemain.
func _pikir(_arena: Object, _jarak: float, _beda: float) -> void:
	pass


## Laju maju selama mengancang.
func _maju_siap(jarak: float) -> float:
	return 2.4 * galak if jarak > 1.9 else -0.5


## Saat serangannya dilepas, misalnya untuk melempar.
func _lepas(_arena: Object, _ke: Vector2, _jarak: float) -> void:
	pass


## Saat pukulannya selesai lewat tanpa ditangkis, misalnya untuk gelombang kejut.
func _selesai(_arena: Object) -> void:
	pass


## Melanjutkan ke pukulan berikutnya. Benar bila rangkaiannya berlanjut.
func _sambung(_arena: Object, _jarak: float) -> bool:
	return false


func _balas(_arena: Object) -> void:
	_dipukul = 0


# --- Terkena -------------------------------------------------------------------------

func limbung(lama_tick: int, arena: Object) -> void:
	lama_limbung = lama_tick
	giliran = false
	rangkai = 0
	_masuk(LIMBUNG)
	arena.catat("limbung", letak, {"siapa": self})


func terima(luka: int, goyah: int, dorong: Vector2, naik: float, arena: Object) -> void:
	if state == HANCUR:
		return
	if tidur:
		# Dipukul selagi belum tahu: ia langsung bangun, tanpa sempat berdiri pelan. Yang
		# sedang sibuk bekerja kena lebih dalam.
		tidur = false
		_masuk(JALAN)
		if not kerja.is_empty():
			luka *= lemah
			goyah *= lemah
			arena.catat("lengah", letak, {"siapa": self})
	hidup -= luka * (lemah if state == LIMBUNG else 1)
	kena = 0
	if state != LIMBUNG:
		_dipukul += 1
	# Saat menyerang badannya tidak bergeser banyak. Bos hampir tidak bergeser sama sekali.
	atur_datar(laju_datar() * 0.3 + dorong * (0.4 if menyerang() else 1.0) * (0.35 if bos else 1.0))
	if naik > 0.0 and not bos:
		laju.y = naik
		di_lantai = false
	if hidup <= 0:
		_habis(dorong, arena)
		return
	if state != LIMBUNG:
		tabah -= goyah
		if tabah <= 0:
			limbung(limbung_habis, arena)


func _habis(dorong: Vector2, arena: Object) -> void:
	giliran = false
	_masuk(HANCUR)
	arena.catat("hancur", letak, {"siapa": self, "arah": dorong})
