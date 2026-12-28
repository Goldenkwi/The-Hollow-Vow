extends RefCounted
## Badan yang bergerak: tabung tegak dengan letak di telapak kaki. Satuan meter dan detik.

const Medan := preload("res://versi/3d-kota-bedah/scripts/sim/medan.gd")
const DT: float = 1.0 / 60.0

var letak: Vector3 = Vector3.ZERO
var letak_lalu: Vector3 = Vector3.ZERO
var laju: Vector3 = Vector3.ZERO
var jari: float = 0.32
var tinggi: float = 1.7
## Arah hadap: putaran terhadap sumbu Y, 0 menghadap -Z.
var hadap: float = 0.0
var hadap_lalu: float = 0.0
var di_lantai: bool = true
## Arah keluar dari dinding yang sedang ditekan, nol bila tidak ada.
var dinding: Vector2 = Vector2.ZERO


func taruh(di: Vector3, arah: float) -> void:
	letak = di
	letak_lalu = di
	hadap = arah
	hadap_lalu = arah
	laju = Vector3.ZERO


func datar() -> Vector2:
	return Vector2(letak.x, letak.z)


func depan() -> Vector2:
	return Vector2(-sin(hadap), -cos(hadap))


static func sudut(arah: Vector2) -> float:
	return atan2(-arah.x, -arah.y)


func putar_ke(tuju: float, cepat: float) -> void:
	hadap = rotate_toward(hadap, tuju, cepat)


func laju_datar() -> Vector2:
	return Vector2(laju.x, laju.z)


func atur_datar(v: Vector2) -> void:
	laju.x = v.x
	laju.z = v.y


func menuju_datar(v: Vector2, gas: float) -> void:
	atur_datar(laju_datar().move_toward(v, gas * DT))


## Memajukan satu tick. Badan yang di lantai menempel saat menuruni undakan kecil.
func langkah(m: Medan) -> void:
	letak_lalu = letak
	hadap_lalu = hadap
	var p: Vector2 = datar() + laju_datar() * DT
	dinding = Vector2.ZERO
	for _i: int in 3:
		var bersih: bool = true
		for b: Medan.Balok in m.dekat(p, jari):
			if b.y1 <= letak.y + Medan.LANGKAH or b.y0 >= letak.y + tinggi:
				continue
			var d: Vector2 = Medan.pisah(b, p, jari)
			if d == Vector2.ZERO:
				continue
			bersih = false
			p += d * 1.0001
			dinding = d.normalized()
			var v: Vector2 = laju_datar()
			var masuk: float = v.dot(dinding)
			if masuk < 0.0:
				atur_datar(v - dinding * masuk)
		if bersih:
			break
	letak.x = p.x
	letak.z = p.y
	var y: float = letak.y + laju.y * DT
	if laju.y > 0.0:
		var atap: float = m.langit(p, jari * 0.8, letak.y + tinggi - 0.01)
		if y + tinggi > atap:
			y = atap - tinggi - 0.002
			laju.y = 0.0
	var alas: float = m.lantai(p, jari * 0.7, letak.y + Medan.LANGKAH)
	if laju.y <= 0.0 and (y <= alas or (di_lantai and y - alas <= Medan.LANGKAH)):
		letak.y = alas
		laju.y = 0.0
		di_lantai = true
	else:
		letak.y = y
		di_lantai = false
