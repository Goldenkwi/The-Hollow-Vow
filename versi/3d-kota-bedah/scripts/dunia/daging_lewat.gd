extends RefCounted
## Daging Lo di luar pertarungan. Ia memungut tulang yang ditinggalkan pemain, dan beberapa
## kali terlihat lewat dari jauh. Tidak bisa dilukai dan tidak melukai: begitu didekati ia
## kabur. Bentuknya menurut tulang yang sudah ia punya, diurus gambarnya.

enum { TIADA, LEWAT, PUNGUT, PERGI }

## Lama jatuhnya dari atas (tick), jarak tangannya sampai ke tulang, dan lama kaburnya.
const JATUH: int = 48
const JANGKAU: float = 0.8
const PERGI_TICK: int = 100
## Pemain sedekat ini membuatnya kabur.
const TERUSIK: float = 4.2
const LAJU: Dictionary = {LEWAT: 4.6, PUNGUT: 2.7, PERGI: 7.6}

var tahap: int = TIADA
var umur: int = 0
var letak: Vector3 = Vector3.ZERO
var letak_lalu: Vector3 = Vector3.ZERO
var hadap: float = 0.0
var hadap_lalu: float = 0.0
## "datang", "jalan", atau "ambil", lalu seberapa jauh gerak itu berjalan (0 sampai 1).
var gerak: String = "jalan"
var u: float = 0.0
var _jalur: Array[Vector2] = []
var _ke: int = 0


func ada() -> bool:
	return tahap != TIADA


func datar() -> Vector2:
	return Vector2(letak.x, letak.z)


func _taruh(arena: Object, p: Vector2, y: float) -> void:
	letak = Vector3(p.x, arena.medan.lantai(p, 0.2, y + 0.6), p.y)
	letak_lalu = letak


func lewat(arena: Object, jalur: Array, y: float) -> void:
	tahap = LEWAT
	umur = 0
	_jalur.assign(jalur)
	_ke = 1
	_taruh(arena, _jalur[0], y)
	hadap = _sudut(_jalur[1] - _jalur[0])
	hadap_lalu = hadap
	gerak = "jalan"
	arena.catat("daging_lewat", letak, {})


## Jatuh di dekat tulangnya, di sisi yang jauh dari pemain.
func pungut(arena: Object, di: Vector3) -> void:
	tahap = PUNGUT
	umur = 0
	_jalur = [Vector2(di.x, di.z)]
	_ke = 0
	var arah: Vector2 = _terbuka(arena, di, 2.4)
	_taruh(arena, _jalur[0] + arah * 2.2, di.y)
	hadap = _sudut(-arah)
	hadap_lalu = hadap
	gerak = "datang"
	u = 0.0


func pergi(arena: Object) -> void:
	if tahap == TIADA:
		return
	tahap = PERGI
	umur = 0
	var arah: Vector2 = _terbuka(arena, letak, 9.0)
	var jauh: float = maxf(0.4, 9.0 * arena.medan.sinar(letak + Vector3(0, 0.6, 0), letak + Vector3(arah.x * 9.0, 0.6, arah.y * 9.0)) - 0.7)
	_jalur = [datar() + arah * jauh]
	_ke = 0


func hapus() -> void:
	tahap = TIADA


func tick(arena: Object) -> void:
	letak_lalu = letak
	hadap_lalu = hadap
	if tahap == TIADA:
		return
	umur += 1
	match tahap:
		LEWAT:
			if letak.distance_to(arena.pemain.letak) < TERUSIK:
				pergi(arena)
				return
			if _melangkah(arena, LAJU[LEWAT], 0.3):
				_ke += 1
				if _ke >= _jalur.size():
					_hilang(arena)
		PUNGUT:
			if umur < JATUH:
				gerak = "datang"
				u = float(umur) / float(JATUH)
			elif gerak != "ambil":
				gerak = "jalan"
				if _melangkah(arena, LAJU[PUNGUT], JANGKAU):
					gerak = "ambil"
					u = 0.0
			else:
				u = minf(1.0, u + 1.0 / 40.0)
		PERGI:
			gerak = "jalan"
			if _melangkah(arena, LAJU[PERGI], 0.3) or umur > PERGI_TICK:
				_hilang(arena)


func _hilang(arena: Object) -> void:
	tahap = TIADA
	arena.catat("daging_hilang", letak, {})


## Selangkah ke titik berikutnya. Benar bila sudah sampai.
func _melangkah(arena: Object, laju: float, sampai: float) -> bool:
	var ke: Vector2 = _jalur[_ke] - datar()
	if ke.length() <= sampai:
		return true
	var p: Vector2 = datar() + ke.normalized() * minf(laju / 60.0, ke.length())
	letak = Vector3(p.x, arena.medan.lantai(p, 0.2, letak.y + 0.6), p.y)
	hadap = lerp_angle(hadap, _sudut(ke), 0.16)
	return false


## Arah yang paling lega dari satu titik, dan sebisanya menjauhi pemain.
func _terbuka(arena: Object, dari: Vector3, jauh: float) -> Vector2:
	var pilih: Vector2 = Vector2(0, -1)
	var nilai: float = -INF
	var usir: Vector2 = Vector2(dari.x, dari.z) - arena.pemain.datar()
	usir = usir.normalized() if usir.length() > 0.1 else Vector2(0, -1)
	for i: int in 12:
		var d: Vector2 = Vector2.from_angle(TAU * float(i) / 12.0)
		var lega: float = arena.medan.sinar(dari + Vector3(0, 0.6, 0), dari + Vector3(d.x * jauh, 0.6, d.y * jauh))
		var n: float = lega + 0.5 * d.dot(usir)
		if n > nilai:
			nilai = n
			pilih = d
	return pilih


static func _sudut(d: Vector2) -> float:
	return atan2(-d.x, -d.y)
