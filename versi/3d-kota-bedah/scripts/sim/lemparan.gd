extends RefCounted
## Botol Balsam yang melengkung dan jarum bedah yang lurus. Keduanya berkilat sebelum
## sampai, dan bisa ditangkis balik ke pelemparnya.

const Medan := preload("res://versi/3d-kota-bedah/scripts/sim/medan.gd")

enum { BOTOL, JARUM, KAIT }

const DT: float = 1.0 / 60.0
const GRAVITASI: float = 17.0
const KILAT: int = 18
## Jari-jari pecahan botol di lantai.
const PECAH: float = 1.35
const BALIK_TICK: int = 22
## Botol pecah di badan bila sedekat ini dari dadanya.
const SENTUH: float = 0.75
const BADAN: Vector3 = Vector3(0, 0.9, 0)
const LUKA_BALIK: Array = [50, 26, 30]
const GOYAH_BALIK: Array = [260, 70, 900]
## Laju pemain saat kaitnya kena, ke arah pelemparnya.
const TARIK: float = 13.0
## Rantainya sepanjang ini, dalam tick terbang.
const KAIT_TICK: int = 46

var jenis: int = BOTOL
var letak: Vector3 = Vector3.ZERO
var letak_lalu: Vector3 = Vector3.ZERO
var laju: Vector3 = Vector3.ZERO
var luka: int = 10
var dari: RefCounted = null
## Tick sampai mendarat, khusus botol.
var sisa: int = 0
var tuju: Vector3 = Vector3.ZERO
var umur: int = 0
var kilat: bool = false
var balik: bool = false
var habis: bool = false
var _sudah: bool = false


func datar() -> Vector2:
	return Vector2(letak.x, letak.z)


func arahkan(ke: Vector3, tick_terbang: int) -> void:
	tuju = ke
	sisa = tick_terbang
	var t: float = float(tick_terbang) * DT
	laju = (ke - letak) / t
	laju.y = (ke.y - letak.y) / t + 0.5 * GRAVITASI * t


## Berapa tick lagi sampai ke pemain, atau 999 bila tidak mengarah ke sana.
func sisa_kena(p: Object) -> int:
	if balik or habis:
		return 999
	if jenis == BOTOL:
		if Vector2(tuju.x, tuju.z).distance_to(p.datar()) > PECAH + 0.9:
			return 999
		# Dicoba maju: botolnya bisa mengenai badan sebelum sampai ke lantai.
		var q: Vector3 = letak
		var v: Vector3 = laju
		for i: int in sisa:
			v.y -= GRAVITASI * DT
			q += v * DT
			if q.distance_to(p.letak + BADAN) < SENTUH:
				return i + 1
		return sisa
	var ke: Vector2 = p.datar() - datar()
	var arah: Vector2 = Vector2(laju.x, laju.z)
	if ke.dot(arah) <= 0.0 or absf(ke.cross(arah.normalized())) > 0.9:
		return 999
	return int((ke.length() - 0.5) / arah.length() * 60.0)


func tick(arena: Object) -> void:
	umur += 1
	letak_lalu = letak
	var p: Object = arena.pemain
	if balik:
		_tick_balik(arena)
		return
	if not kilat and sisa_kena(p) <= KILAT:
		kilat = true
		arena.catat("kilat_lempar", letak, {"benda": self})
	if jenis == BOTOL:
		laju.y -= GRAVITASI * DT
		letak += laju * DT
		sisa -= 1
		if letak.distance_to(p.letak + BADAN) < SENTUH and _kena(arena, p):
			return
		var alas: float = arena.medan.lantai(datar(), 0.08, letak_lalu.y + 0.1)
		if letak.y <= alas + 0.05 or sisa <= 0 or arena.medan.halang(datar(), 0.06, letak.y, letak.y + 0.05) != null:
			letak.y = maxf(letak.y, alas)
			_pecah(arena, p)
		return
	letak += laju * DT
	if not _sudah and datar().distance_to(p.datar()) < 0.55 and letak.y > p.letak.y - 0.1 and letak.y < p.letak.y + p.tinggi:
		if _kena(arena, p):
			return
	if umur > (KAIT_TICK if jenis == KAIT else 100) or arena.medan.halang(datar(), 0.05, letak.y - 0.03, letak.y + 0.03) != null:
		habis = true
		arena.catat("tancap", letak, {"benda": self})


## Benar bila lemparannya selesai atau berbalik arah.
func _kena(arena: Object, p: Object) -> bool:
	var asal: Vector2 = datar() - Vector2(laju.x, laju.z).normalized() * 1.5
	match p.terima(luka, asal, 6.0, arena):
		"tangkis":
			_balikkan(arena)
			return true
		"lolos":
			if p.menahan():
				# Tertahan perisai: pecah atau jatuh di situ, tidak menembus orangnya.
				habis = true
				arena.catat("pecah_botol" if jenis == BOTOL else "tancap", letak, {"benda": self})
				return true
			if jenis == BOTOL:
				return false
			_sudah = true
			return false
	arena.berhenti(5)
	habis = true
	if jenis == BOTOL:
		arena.catat("pecah_botol", letak, {"benda": self})
	elif jenis == KAIT and dari != null and not p.mati():
		var ke: Vector2 = dari.datar() - p.datar()
		p.atur_datar(ke.normalized() * minf(TARIK, maxf(0.0, ke.length() - 1.6) * 3.6))
		arena.catat("tertarik", p.letak, {"siapa": dari})
	return true


func _pecah(arena: Object, p: Object) -> void:
	if datar().distance_to(p.datar()) < PECAH and absf(p.letak.y - letak.y) < 0.9:
		if p.terima(luka, datar(), 6.0, arena) == "tangkis":
			letak.y += 0.6
			_balikkan(arena)
			return
	habis = true
	arena.catat("pecah_botol", letak, {"benda": self})
	arena.genang(letak, PECAH + 0.15)


func _balikkan(arena: Object) -> void:
	balik = true
	umur = 0
	arena.catat("balik_lempar", letak, {"benda": self})
	if dari == null or dari.hancur():
		habis = true
		return
	arahkan(dari.letak + Vector3(0, 1.1, 0), BALIK_TICK)


func _tick_balik(arena: Object) -> void:
	# Mengejar pelemparnya, jadi pasti kena.
	sisa -= 1
	if dari == null or dari.hancur():
		habis = true
		return
	var u: float = 1.0 - float(maxi(0, sisa)) / float(BALIK_TICK)
	letak = letak.lerp(dari.letak + Vector3(0, 1.1 + sin(u * PI) * 0.3, 0), 1.0 / float(maxi(1, sisa + 1)))
	if sisa <= 0:
		habis = true
		var ke: Vector2 = (dari.datar() - arena.pemain.datar()).normalized()
		dari.terima(int(LUKA_BALIK[jenis]), int(GOYAH_BALIK[jenis]), ke * 4.0, 0.0, arena)
		arena.catat("kena", dari.letak + Vector3(0, 1.1, 0), {"siapa": dari, "arah": ke, "kuat": 5, "nomor": 0})
		arena.berhenti(5)
		if jenis == BOTOL:
			arena.catat("pecah_botol", letak, {"benda": self})
