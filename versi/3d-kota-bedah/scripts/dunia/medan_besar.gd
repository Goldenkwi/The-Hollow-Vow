extends "res://versi/3d-kota-bedah/scripts/sim/medan.gd"
## Medan untuk dunia yang luas. Baloknya didaftar menurut petak, jadi yang diperiksa hanya
## yang ada di sekitar badan, bukan semuanya.

const PETAK: float = 3.0
## Balok ikut didaftar di petak sebelahnya sejauh ini, supaya cukup melihat satu petak.
const TEPI: float = 1.3
const LANGKAH_SINAR: float = 1.4

var _petak: Dictionary = {}
var _kosong: Array[Balok] = []


static func _nomor(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / PETAK), floori(p.y / PETAK))


func _wilayah(b: Balok) -> Rect2i:
	var r: Rect2 = Rect2(b.tepi[0], Vector2.ZERO)
	for p: Vector2 in b.tepi:
		r = r.expand(p)
	r = r.grow(TEPI)
	var dari: Vector2i = _nomor(r.position)
	return Rect2i(dari, _nomor(r.end) - dari + Vector2i.ONE)


func tambah(tepi: PackedVector2Array, y0: float, y1: float) -> Balok:
	var b: Balok = super.tambah(tepi, y0, y1)
	var w: Rect2i = _wilayah(b)
	for x: int in range(w.position.x, w.end.x):
		for z: int in range(w.position.y, w.end.y):
			var k: Vector2i = Vector2i(x, z)
			if not _petak.has(k):
				var baru: Array[Balok] = []
				_petak[k] = baru
			(_petak[k] as Array[Balok]).append(b)
	return b


func buang(b: Balok) -> void:
	super.buang(b)
	var w: Rect2i = _wilayah(b)
	for x: int in range(w.position.x, w.end.x):
		for z: int in range(w.position.y, w.end.y):
			(_petak[Vector2i(x, z)] as Array[Balok]).erase(b)


func dekat(p: Vector2, _r: float) -> Array[Balok]:
	return _petak.get(_nomor(p), _kosong)


func sepanjang(a: Vector3, b: Vector3, _tebal: float) -> Array[Balok]:
	var dari: Vector2 = Vector2(a.x, a.z)
	var ke: Vector2 = Vector2(b.x, b.z)
	var n: int = ceili(dari.distance_to(ke) / LANGKAH_SINAR)
	var sudah: Dictionary = {}
	var isi: Array[Balok] = []
	for i: int in n + 1:
		var k: Vector2i = _nomor(dari.lerp(ke, float(i) / float(maxi(n, 1))))
		if sudah.has(k):
			continue
		sudah[k] = true
		isi.append_array(_petak.get(k, _kosong))
	return isi
