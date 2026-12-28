extends "res://versi/3d-kota-bedah/scripts/sim/musuh.gd"
## Kepala Ahli Bedah, bos kecil. Polanya tetap di setiap permainan: rangkaian tebasan,
## lemparan jarum berkipas, dan hantaman yang mengirim gelombang di lantai.
##
## Di dunia terbuka pemain bisa menunjukkan surat keberatannya di tengah pertarungan, lihat
## tunjukkan(). Tiap surat mengganggunya sekali, dengan cara yang berbeda.

enum { TEBAS_1, TEBAS_2, TEBAS_3, JARUM, HANTAM, BUTA }

const NYAWA: int = 1200
const SERANGAN: Array = [
	[34, 9, 22, 8.0, 3.0, 140.0, 20, 9, "tebas_1"],
	[26, 9, 22, 8.0, 3.0, 140.0, 20, 7, "tebas_2", false],
	[36, 8, 46, 9.0, 3.1, 90.0, 28, 9, "tebas_3", false],
	[38, 10, 34, 0.0, 0.0, 0.0, 12, 4, "jarum"],
	[44, 7, 54, 9.0, 2.9, 150.0, 28, 10, "hantam"],
	# Hanya sesudah kuitansinya ditunjukkan. Jarak dua lemparan lebih lama dari jeda melesat pemain.
	[26, 10, 20, 0.0, 0.0, 0.0, 9, 4, "jarum_buta", false],
]
## Urutan yang diulang terus. Yang pertama dipakai saat jaraknya cocok.
const DEKAT: Array = [[TEBAS_1, TEBAS_2, TEBAS_3], [HANTAM], [TEBAS_1, TEBAS_2], [JARUM], [TEBAS_1, TEBAS_3], [HANTAM]]
const BANYAK_JARUM: int = 5
const SEBAR: float = 11.0
const LAJU_JARUM: float = 12.5
## Lemparan tanpa melihat: berapa kali, banyak jarumnya, lalu jarak antar jarum dan melesetnya
## arah seluruh lemparan (derajat).
const BUTA_KALI: int = 3
const BUTA_JARUM: int = 6
const BUTA_SEBAR: float = 19.0
const BUTA_MELESET: float = 14.0
## Akibat tiap surat (tick): tangannya gemetar, kehabisan jarum, dan berlutut.
const GEMETAR_TICK: int = 66
const TERBUKA_TICK: int = 96
const LUTUT_TICK: int = 130
## Surat pertama baru mempan sesudah sekian tick bertarung, dan yang berikutnya sesudah sekian lagi.
const BUKTI_AWAL: int = 180
const BUKTI_JEDA: int = 420

## Surat yang sudah ditunjukkan kepadanya, dan tick sampai surat berikutnya mempan.
var ditunjukkan: Array[String] = []
var jeda_bukti: int = BUKTI_AWAL
## Sikapnya selama limbung karena sebuah surat: "gemetar" atau "berlutut". Kosong berarti ia limbung
## karena dipukul.
var sikap: String = ""

var _pola: int = 0
var _antre: Array = []
## Sisa lemparan tanpa melihat, termasuk yang sedang berjalan.
var _buta: int = 0


func _init() -> void:
	jenis = "kepala_ahli"
	nama = "Kepala Ahli Bedah"
	bos = true
	nyawa = NYAWA
	hidup = NYAWA
	tabah = 640
	tabah_bangkit = 720
	jalan_laju = 2.6
	kejar_laju = 4.6
	datang_tick = 100
	limbung_tangkis = 70
	limbung_habis = 90
	jurus = SERANGAN
	jari = 0.5
	tinggi = 2.5


func melempar() -> bool:
	return serangan == JARUM or serangan == BUTA


func tick(arena: Object) -> void:
	super.tick(arena)
	if state != DATANG:
		jeda_bukti = maxi(0, jeda_bukti - 1)
	if _buta == 0 or state != PULIH:
		return
	# Lemparannya disambung sendiri, tidak peduli pemainnya di mana.
	_buta -= 1
	if _buta > 0 and not arena.pemain.mati():
		_ancang(BUTA, arena)
	else:
		limbung(TERBUKA_TICK, arena)


func _maju_siap(jarak: float) -> float:
	if serangan == JARUM:
		return -0.8
	if serangan == BUTA:
		return 0.0
	return (4.2 if serangan == HANTAM else 2.8) * galak if jarak > 2.2 else 0.0


func _pikir(arena: Object, jarak: float, beda: float) -> void:
	if jarak > 5.2 or absf(beda) > 0.9:
		# Pemain menjauh atau naik ke tempat tinggi: jarum.
		if jarak < 14.0 and umur > 24:
			_antre = [JARUM] if jarak < 8.0 else []
			_ancang(JARUM, arena)
		return
	if jarak < 3.6:
		_antre = (DEKAT[_pola % DEKAT.size()] as Array).duplicate()
		_pola += 1
		_ancang(int(_antre.pop_front()), arena)


func _sambung(arena: Object, jarak: float) -> bool:
	if _antre.is_empty() or (jarak > 6.0 and int(_antre[0]) != JARUM):
		return false
	_ancang(int(_antre.pop_front()), arena)
	return true


func _lepas(arena: Object, ke: Vector2, _jarak: float) -> void:
	var arah: Vector2 = ke.normalized()
	if serangan == JARUM:
		for i: int in BANYAK_JARUM:
			_lempar(arena, arah.rotated(deg_to_rad((float(i) - float(BANYAK_JARUM - 1) * 0.5) * SEBAR)), LAJU_JARUM)
	elif serangan == BUTA:
		arah = arah.rotated(deg_to_rad(arena.acak.randf_range(-BUTA_MELESET, BUTA_MELESET)))
		for i: int in BUTA_JARUM:
			var s: float = (float(i) - float(BUTA_JARUM - 1) * 0.5) * BUTA_SEBAR + float(arena.acak.randf_range(-6.0, 6.0))
			_lempar(arena, arah.rotated(deg_to_rad(s)), LAJU_JARUM * float(arena.acak.randf_range(0.78, 1.0)))


func _lempar(arena: Object, a: Vector2, cepat: float) -> void:
	arena.lempar_jarum(self, letak + Vector3(a.x * 0.7, 1.15 + (arena.pemain.letak.y - letak.y), a.y * 0.7), a * cepat, int(jurus[serangan][6]))


func _selesai(arena: Object) -> void:
	if serangan == HANTAM:
		arena.gelombang_kejut(self, letak + Vector3(depan().x, 0, depan().y) * 1.4, 7.5, 16)


func limbung(lama_tick: int, arena: Object) -> void:
	_antre.clear()
	_buta = 0
	sikap = ""
	super.limbung(lama_tick, arena)


# --- Surat keberatan ------------------------------------------------------------------------

## Ia mau melihat suratnya. Tidak selama baru bangkit, selama sudah limbung, atau tepat sesudah
## surat sebelumnya.
func bisa_ditunjuk() -> bool:
	return jeda_bukti == 0 and _buta == 0 and state != DATANG and state != LIMBUNG and state != HANCUR


## Sebuah surat ditunjukkan kepadanya. Apa pun yang sedang ia lakukan terputus.
func tunjukkan(id: String, arena: Object) -> void:
	ditunjukkan.append(id)
	jeda_bukti = BUKTI_JEDA
	atur_datar(Vector2.ZERO)
	match id:
		"kesaksian":
			# Tangan yang pernah digenggam pemain gemetar, dan rangkaian tebasannya putus.
			limbung(GEMETAR_TICK, arena)
			sikap = "gemetar"
		"kuitansi":
			# Ia melempar semua jarumnya tanpa membidik, lalu tidak punya apa-apa untuk berlindung.
			_antre.clear()
			_buta = BUTA_KALI
			_ancang(BUTA, arena)
		"putusan":
			# Sumpah yang dulu ia jadikan kesalahan dibacakan lagi di depannya.
			limbung(LUTUT_TICK, arena)
			sikap = "berlutut"
