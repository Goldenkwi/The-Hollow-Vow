extends "res://versi/3d-kota-bedah/scripts/sim/badan.gd"
## Kesatria kerangka. Angkanya berasal dari gaya Cepat di ruang latihan samping,
## dengan 1 meter kira-kira 33 titik.

const Pad := preload("res://versi/3d-kota-bedah/scripts/sim/pad.gd")

enum { BEBAS, TEBAS, HANTAM, DASH, TANGKIS, PANJAT, LUKA, MATI }

const NYAWA: int = 100
const LARI: float = 7.0
const GAS: float = 78.0
const REM: float = 90.0
const GAS_UDARA: float = 52.0
const TINGGI_LOMPAT: float = 2.6
const TICK_NAIK: float = 20.0
const LOMPAT_DUA: float = 2.2
const TURUN: float = 1.25
const PUNCAK: float = 0.55
const JATUH_MAKS: float = 17.0
const POTONG: float = 0.45
const COYOTE: int = 7
const INGAT: int = 8
const DASH_LAJU: float = 13.5
const DASH_TICK: int = 13
const DASH_JEDA: int = 18
const DASH_KEBAL: int = 11
const TANGKIS_TICK: int = 13
const TANGKIS_SISA: int = 9
const LUKA_TICK: int = 18
const KEBAL_LUKA: int = 55
const PANJAT_TICK: int = 13
const PANJAT_RAIH: float = 2.15
## siap, aktif, pulih (tick), luka, tabah, jangkau (m), lebar (derajat), maju (m/dtk), henti (tick)
const TEBASAN: Array = [
	[4, 5, 8, 9, 30, 2.35, 125.0, 5.0, 3],
	[3, 5, 9, 9, 30, 2.35, 125.0, 5.0, 3],
	[7, 5, 14, 18, 60, 2.75, 80.0, 7.5, 6],
]
const HANTAM_SIAP: int = 9
const HANTAM_LAJU: float = 27.0
const HANTAM_PULIH: int = 16
const HANTAM_JARI: float = 3.1
const HANTAM_LUKA: int = 20

## Di awal cerita ia belum memegang pedang.
var bersenjata: bool = true

## Sifat badan. Di dunia terbuka berubah menurut cangkokan yang dipasang.
var nyawa: int = NYAWA
var lari: float = LARI
var alur: Array = TEBASAN
var lompat_ganda: int = 1
var dash_tick: int = DASH_TICK

var hidup: int = NYAWA
var state: int = BEBAS
## Tick sejak masuk keadaan sekarang.
var umur: int = 0
var tebasan: int = 0
## Hantaman: 0 mengangkat, 1 meluncur, 2 sudah di lantai.
var tahap: int = 0
var kebal: int = 0
var sisa_lompat: int = 1
var sisa_dash: int = 1
var jeda_dash: int = 0
var tebas_udara: int = 0
## Tick sejak lompatan kedua, dipakai gambar untuk salto. -1 berarti tidak sedang salto.
var salto: int = -1
var mendarat: int = 99
var kunci: RefCounted = null

var _ingat_lompat: int = 0
var _ingat_tebas: int = 0
var _ingat_dash: int = 0
var _ingat_tangkis: int = 0
var _lepas_lantai: int = 0
var _sudah: Array = []
var _arah: Vector2 = Vector2.ZERO
var _dari: Vector3 = Vector3.ZERO
var _ke: Vector3 = Vector3.ZERO
var _potong: bool = false


static func gravitasi() -> float:
	var t: float = TICK_NAIK * DT
	return 2.0 * TINGGI_LOMPAT / (t * t)


static func dorong_lompat(naik: float) -> float:
	# Titik puncak bergravitasi lebih ringan, jadi dorongannya dihitung dengan mencoba.
	var bawah: float = 1.0
	var atas: float = 40.0
	for _i: int in 24:
		var v0: float = (bawah + atas) * 0.5
		var v: float = v0
		var y: float = 0.0
		while v > 0.0:
			v -= gravitasi() * (PUNCAK if v < 2.6 else 1.0) * DT
			y += maxf(0.0, v) * DT
		if y < naik:
			bawah = v0
		else:
			atas = v0
	return atas


static var _v1: float = dorong_lompat(TINGGI_LOMPAT)
static var _v2: float = dorong_lompat(LOMPAT_DUA)


func mati() -> bool:
	return state == MATI


func kebal_kini() -> bool:
	return kebal > 0 or state == MATI or state == PANJAT or (state == DASH and umur <= DASH_KEBAL) or (state == HANTAM and tahap == 2 and umur < 6)


func menangkis() -> bool:
	return state == TANGKIS and umur <= TANGKIS_TICK


## Sedang berlindung. Yang tertahan selesai di situ, tidak menembus badan.
func menahan() -> bool:
	return false


## Bagian tebasan sebagai 0..1 ancang-ancang, 1..2 kena, 2..3 pulih.
func alur_tebas(lebih: float = 0.0) -> float:
	var d: Array = alur[tebasan]
	var t: float = float(umur) + lebih
	if t < float(d[0]):
		return t / float(d[0])
	if t < float(d[0] + d[1]):
		return 1.0 + (t - float(d[0])) / float(d[1])
	return 2.0 + minf(1.0, (t - float(d[0] + d[1])) / float(d[2]))


func _masuk(s: int) -> void:
	state = s
	umur = 0


## Menurunkan pedang: tebasan yang sedang berjalan dan yang sudah ditekan tidak jadi. Dipakai saat
## lawannya berhenti melawan.
func batalkan() -> void:
	_ingat_tebas = 0
	_ingat_tangkis = 0
	if state == TEBAS or state == HANTAM:
		_masuk(BEBAS)


func tick(pad: Pad, arena: Object) -> void:
	umur += 1
	kebal = maxi(0, kebal - 1)
	jeda_dash = maxi(0, jeda_dash - 1)
	mendarat += 1
	if salto >= 0:
		salto += 1
	_ingat_lompat = INGAT if pad.lompat else maxi(0, _ingat_lompat - 1)
	_ingat_tebas = INGAT if pad.tebas else maxi(0, _ingat_tebas - 1)
	_ingat_dash = INGAT if pad.dash else maxi(0, _ingat_dash - 1)
	_ingat_tangkis = INGAT if pad.tangkis else maxi(0, _ingat_tangkis - 1)
	if state == PANJAT:
		_tick_panjat()
		return
	if state != MATI and state != LUKA and not (state == HANTAM and (tahap < 2 or umur < 5)) and _coba_dash(pad, arena):
		pass
	match state:
		BEBAS:
			_tick_bebas(pad, arena)
		TEBAS:
			_tick_tebas(pad, arena)
		HANTAM:
			_tick_hantam(arena)
		DASH:
			atur_datar(_arah * DASH_LAJU)
			laju.y = 0.0
			if umur >= dash_tick:
				atur_datar(_arah * lari)
				_masuk(BEBAS)
		TANGKIS:
			menuju_datar(Vector2.ZERO, REM)
			_jatuh(pad)
			if umur >= TANGKIS_TICK + TANGKIS_SISA:
				_masuk(BEBAS)
		LUKA:
			menuju_datar(Vector2.ZERO, REM * 0.25)
			_jatuh(pad)
			if umur >= LUKA_TICK:
				_masuk(BEBAS)
		MATI:
			menuju_datar(Vector2.ZERO, REM * 0.3)
			_jatuh(pad)
	var jatuh: float = laju.y
	var di_udara: bool = not di_lantai
	langkah(arena.medan)
	if di_lantai:
		_lepas_lantai = 0
		sisa_lompat = lompat_ganda
		sisa_dash = 1
		tebas_udara = 0
		salto = -1
		if di_udara:
			mendarat = 0
			if state != HANTAM:
				arena.catat("mendarat", letak, {"kuat": clampf(-jatuh / JATUH_MAKS, 0.0, 1.0)})
	else:
		_lepas_lantai += 1
		if state == BEBAS and dinding != Vector2.ZERO and pad.gerak.dot(-dinding) > 0.5 and laju.y < 6.0:
			_coba_panjat(arena)


func _coba_dash(pad: Pad, arena: Object) -> bool:
	if _ingat_dash == 0 or jeda_dash > 0 or state == DASH or (not di_lantai and sisa_dash == 0):
		return false
	_ingat_dash = 0
	if not di_lantai:
		sisa_dash -= 1
	_arah = pad.gerak.normalized() if pad.gerak.length() > 0.2 else depan()
	hadap = sudut(_arah)
	jeda_dash = dash_tick + DASH_JEDA
	salto = -1
	_masuk(DASH)
	arena.catat("dash", letak, {"arah": _arah})
	return true


func _tick_bebas(pad: Pad, arena: Object) -> void:
	if _coba_serang(pad, arena):
		return
	if _ingat_tangkis > 0 and di_lantai:
		_mulai_tangkis(arena)
		return
	_coba_lompat(arena)
	var mau: Vector2 = pad.gerak * lari
	menuju_datar(mau, (GAS if mau.length() > 0.1 else REM) if di_lantai else GAS_UDARA)
	if mau.length() > 0.5:
		putar_ke(sudut(mau), 0.32)
	_jatuh(pad)


## Menangkis selalu menghadap yang sedang menyerang, bukan sekadar yang terdekat.
func _mulai_tangkis(arena: Object) -> void:
	_ingat_tangkis = 0
	var lawan: RefCounted = arena.pengancam(letak, 6.0)
	if lawan != null:
		hadap = sudut(lawan.datar() - datar())
	_masuk(TANGKIS)


func _coba_lompat(arena: Object) -> bool:
	if _ingat_lompat == 0:
		return false
	if di_lantai or _lepas_lantai <= COYOTE and laju.y <= 0.0:
		laju.y = _v1
		_lepas_lantai = 99
		arena.catat("lompat", letak, {})
	elif sisa_lompat > 0:
		sisa_lompat -= 1
		laju.y = _v2
		salto = 0
		arena.catat("lompat_dua", letak, {})
	else:
		return false
	_ingat_lompat = 0
	_potong = false
	di_lantai = false
	return true


func _jatuh(pad: Pad) -> void:
	if di_lantai and laju.y <= 0.0:
		laju.y = -0.5
		return
	if laju.y > 0.0 and not pad.lompat_tahan and not _potong:
		_potong = true
		laju.y *= POTONG
	var k: float = PUNCAK if absf(laju.y) < 2.6 else (TURUN if laju.y < 0.0 else 1.0)
	laju.y = maxf(-JATUH_MAKS, laju.y - gravitasi() * k * DT)


func _coba_serang(pad: Pad, arena: Object, nomor: int = 0) -> bool:
	if not bersenjata:
		_ingat_tebas = 0
		_ingat_tangkis = 0
		return false
	if not di_lantai and _ingat_tangkis > 0:
		_ingat_tangkis = 0
		tahap = 0
		salto = -1
		_masuk(HANTAM)
		var bawah: RefCounted = _sasaran(pad, arena, 5.0)
		if bawah != null:
			hadap = sudut(bawah.datar() - datar())
		return true
	if _ingat_tebas == 0 or (not di_lantai and tebas_udara >= 3):
		return false
	_ingat_tebas = 0
	tebasan = nomor
	if not di_lantai:
		tebas_udara += 1
	salto = -1
	var lawan: RefCounted = _sasaran(pad, arena, 4.6)
	if lawan != null:
		hadap = sudut(lawan.datar() - datar())
	elif pad.gerak.length() > 0.2:
		hadap = sudut(pad.gerak)
	_sudah.clear()
	_masuk(TEBAS)
	return true


## Musuh yang dituju: yang dikunci, atau yang terdekat ke arah tombol gerak.
func _sasaran(pad: Pad, arena: Object, jauh: float) -> RefCounted:
	if kunci != null and not kunci.hancur() and not kunci.tersembunyi() and kunci.datar().distance_to(datar()) < jauh and absf(kunci.letak.y - letak.y) < 3.6:
		return kunci
	var arah: Vector2 = pad.gerak.normalized() if pad.gerak.length() > 0.2 else depan()
	var pilih: RefCounted = null
	var nilai: float = INF
	for e: RefCounted in arena.musuh:
		var d: Vector2 = e.datar() - datar()
		if e.hancur() or e.tersembunyi() or d.length() > jauh or absf(e.letak.y - letak.y) > 2.4:
			continue
		var s: float = absf(arah.angle_to(d))
		if s > deg_to_rad(105) and d.length() > 1.6:
			continue
		if d.length() + s * 1.6 < nilai:
			nilai = d.length() + s * 1.6
			pilih = e
	return pilih


func _tick_tebas(pad: Pad, arena: Object) -> void:
	var d: Array = alur[tebasan]
	# Tangkis memotong tebasan, sama seperti melesat, kecuali saat bilahnya sedang lewat.
	if _ingat_tangkis > 0 and di_lantai and (umur <= int(d[0]) or umur > int(d[0]) + int(d[1])):
		_mulai_tangkis(arena)
		return
	var lawan: RefCounted = _sasaran(pad, arena, 4.6)
	var jarak: float = lawan.datar().distance_to(datar()) if lawan != null else INF
	if lawan != null and umur <= d[0]:
		putar_ke(sudut(lawan.datar() - datar()), 0.3)
	# Maju selama bilah lewat, tapi berhenti sebelum menembus lawan.
	var maju: float = float(d[7]) * (1.7 if jarak < INF and jarak > 2.4 else 1.0) if umur <= d[0] + d[1] and jarak > 1.25 else 0.0
	menuju_datar(depan() * maju, 160.0)
	if di_lantai:
		laju.y = -0.5
	else:
		laju.y = maxf(laju.y - gravitasi() * 0.28 * DT, -2.2)
	if umur == int(d[0]):
		arena.catat("ayun", letak, {"nomor": tebasan})
	if umur > int(d[0]) and umur <= int(d[0]) + int(d[1]):
		arena.tebas(self, float(d[5]), float(d[6]), int(d[3]), int(d[4]), int(d[8]), 3.2 + 2.6 * float(tebasan / 2), _sudah)
	elif umur > int(d[0]) + int(d[1]):
		if _ingat_tebas > 0 and _coba_serang(pad, arena, (tebasan + 1) % 3):
			return
		if not di_lantai and _ingat_tangkis > 0 and _coba_serang(pad, arena):
			return
		if _coba_lompat(arena):
			_masuk(BEBAS)
			return
		if umur >= int(d[0]) + int(d[1]) + int(d[2]) or (pad.gerak.length() > 0.5 and umur > int(d[0]) + int(d[1]) + 4):
			_masuk(BEBAS)


func _tick_hantam(arena: Object) -> void:
	match tahap:
		0:
			atur_datar(laju_datar() * 0.8)
			laju.y = 2.4 * (1.0 - float(umur) / float(HANTAM_SIAP))
			if umur >= HANTAM_SIAP:
				tahap = 1
				umur = 0
		1:
			atur_datar(depan() * 3.0)
			laju.y = -HANTAM_LAJU
			if di_lantai:
				tahap = 2
				umur = 0
				laju.y = 0.0
				arena.hantam(self, HANTAM_JARI, HANTAM_LUKA)
		2:
			atur_datar(Vector2.ZERO)
			laju.y = -0.5
			if umur >= HANTAM_PULIH:
				_masuk(BEBAS)
			elif umur > 5 and _coba_lompat(arena):
				_masuk(BEBAS)


func _coba_panjat(arena: Object) -> void:
	var b: RefCounted = arena.medan.halang(datar() - dinding * 0.12, jari, letak.y + 0.35, letak.y + tinggi)
	if b == null or b.y1 > letak.y + PANJAT_RAIH or b.y1 < letak.y + 0.5:
		return
	var ke: Vector2 = datar() - dinding * (jari + 0.22)
	if arena.medan.halang(ke, jari * 0.8, b.y1 + 0.05, b.y1 + tinggi) != null:
		return
	# Badannya naik dulu baru maju, jadi di atas kepalanya juga harus kosong. Tanpa ini ia bisa
	# menembus langit-langit lorong bawah tanah ke lantai di atasnya.
	if arena.medan.langit(datar(), jari * 0.6, letak.y + tinggi * 0.5) < b.y1 + tinggi:
		return
	_dari = letak
	_ke = Vector3(ke.x, b.y1, ke.y)
	hadap = sudut(-dinding)
	laju = Vector3.ZERO
	salto = -1
	_masuk(PANJAT)


func _tick_panjat() -> void:
	letak_lalu = letak
	hadap_lalu = hadap
	var u: float = float(umur) / float(PANJAT_TICK)
	var naik: float = smoothstep(0.0, 0.75, u)
	var maju: float = smoothstep(0.45, 1.0, u)
	letak = Vector3(lerpf(_dari.x, _ke.x, maju), lerpf(_dari.y, _ke.y, naik), lerpf(_dari.z, _ke.z, maju))
	if umur >= PANJAT_TICK:
		letak = _ke
		di_lantai = true
		sisa_lompat = lompat_ganda
		sisa_dash = 1
		atur_datar(depan() * lari * 0.7)
		_masuk(BEBAS)


## Luka sesudah disesuaikan dengan kesulitan tempatnya.
func _sesuaikan(luka: int, arena: Object) -> int:
	return roundi(float(luka) * float(arena.luka_dasar))


## Racun di lantai: mengurangi nyawa tanpa menjatuhkan.
func racun(luka: int, arena: Object) -> void:
	if state == MATI or state == DASH:
		return
	hidup = maxi(0, hidup - _sesuaikan(luka, arena))
	if hidup == 0:
		_masuk(MATI)
		arena.catat("mati", letak, {"arah": -depan()})
	else:
		arena.catat("racun", letak, {})


## Terkena serangan. Mengembalikan "lolos", "tangkis", "luka", atau "mati".
func terima(luka: int, dari: Vector2, dorong: float, arena: Object) -> String:
	var ke: Vector2 = (datar() - dari).normalized()
	if menangkis() and depan().dot(-ke) > -0.2:
		_masuk(TANGKIS)
		umur = TANGKIS_TICK
		kebal = 14
		arena.catat("tangkis", letak, {"arah": -ke})
		return "tangkis"
	if kebal_kini():
		return "lolos"
	hidup = maxi(0, hidup - _sesuaikan(luka, arena))
	hadap = sudut(-ke)
	atur_datar(ke * dorong)
	laju.y = 4.0
	di_lantai = false
	salto = -1
	kebal = KEBAL_LUKA
	_masuk(MATI if hidup == 0 else LUKA)
	arena.catat("mati" if hidup == 0 else "luka", letak, {"arah": ke})
	return "mati" if hidup == 0 else "luka"
