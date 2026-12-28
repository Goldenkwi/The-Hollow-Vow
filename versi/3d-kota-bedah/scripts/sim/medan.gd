extends RefCounted
## Bentuk ruangan untuk tabrakan: lantai di y 0 dan balok-balok tegak bertapak cembung.
## Tidak memakai mesin fisika, jadi hasilnya sama di setiap putaran.

## Beda tinggi yang bisa dilangkahi tanpa melompat.
const LANGKAH: float = 0.35


class Balok extends RefCounted:
	var tepi: PackedVector2Array
	var luar: PackedVector2Array
	var y0: float
	var y1: float
	var pusat: Vector2
	var jari: float


var balok: Array[Balok] = []


func tambah(tepi: PackedVector2Array, y0: float, y1: float) -> Balok:
	var b: Balok = Balok.new()
	var luas: float = 0.0
	for i: int in tepi.size():
		luas += tepi[i].cross(tepi[(i + 1) % tepi.size()])
		b.pusat += tepi[i] / float(tepi.size())
	if luas < 0.0:
		tepi.reverse()
	b.tepi = tepi
	for i: int in tepi.size():
		var e: Vector2 = (tepi[(i + 1) % tepi.size()] - tepi[i]).normalized()
		b.luar.append(Vector2(e.y, -e.x))
		b.jari = maxf(b.jari, tepi[i].distance_to(b.pusat))
	b.y0 = y0
	b.y1 = y1
	balok.append(b)
	return b


func buang(b: Balok) -> void:
	balok.erase(b)


## Balok yang mungkin menyentuh lingkaran di titik ini. Medan besar menggantinya dengan petak.
func dekat(_p: Vector2, _r: float) -> Array[Balok]:
	return balok


## Balok yang mungkin dilewati garis ini.
func sepanjang(_a: Vector3, _b: Vector3, _tebal: float) -> Array[Balok]:
	return balok


func kotak(pusat: Vector2, ukuran: Vector2, y0: float, y1: float, putar: float = 0.0) -> Balok:
	var t: PackedVector2Array = PackedVector2Array()
	for s: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
		t.append(pusat + (s * ukuran).rotated(putar))
	return tambah(t, y0, y1)


## Dorongan terpendek supaya lingkaran keluar dari balok. Nol bila tidak bersentuhan.
static func pisah(b: Balok, p: Vector2, r: float) -> Vector2:
	if p.distance_squared_to(b.pusat) > (b.jari + r) * (b.jari + r):
		return Vector2.ZERO
	var jauh: float = -INF
	var n: Vector2 = Vector2.ZERO
	for i: int in b.tepi.size():
		var d: float = (p - b.tepi[i]).dot(b.luar[i])
		if d > jauh:
			jauh = d
			n = b.luar[i]
	if jauh >= r:
		return Vector2.ZERO
	if jauh <= 0.0:
		return n * (r - jauh)
	var dekat: Vector2 = b.tepi[0]
	for i: int in b.tepi.size():
		var q: Vector2 = Geometry2D.get_closest_point_to_segment(p, b.tepi[i], b.tepi[(i + 1) % b.tepi.size()])
		if q.distance_squared_to(p) < dekat.distance_squared_to(p):
			dekat = q
	var v: Vector2 = p - dekat
	var l: float = v.length()
	if l >= r:
		return Vector2.ZERO
	return v / l * (r - l) if l > 0.00001 else n * r


## Tinggi pijakan tertinggi di bawah lingkaran yang tidak melewati batas.
func lantai(p: Vector2, r: float, batas: float) -> float:
	var y: float = 0.0
	for b: Balok in dekat(p, r):
		if b.y1 > y and b.y1 <= batas and pisah(b, p, r) != Vector2.ZERO:
			y = b.y1
	return y


func langit(p: Vector2, r: float, dari: float) -> float:
	var y: float = INF
	for b: Balok in dekat(p, r):
		if b.y0 >= dari and b.y0 < y and pisah(b, p, r) != Vector2.ZERO:
			y = b.y0
	return y


## Balok yang menghalangi badan setinggi ini di tempat ini.
func halang(p: Vector2, r: float, bawah: float, atas: float) -> Balok:
	for b: Balok in dekat(p, r):
		if b.y1 > bawah and b.y0 < atas and pisah(b, p, r) != Vector2.ZERO:
			return b
	return null


## Bagian garis a-b (0..1) yang bebas sebelum menyentuh balok yang ditebalkan.
func sinar(a: Vector3, b: Vector3, tebal: float = 0.0) -> float:
	var bebas: float = 1.0
	var d: Vector3 = b - a
	var a2: Vector2 = Vector2(a.x, a.z)
	var d2: Vector2 = Vector2(d.x, d.z)
	var panjang2: float = d2.length_squared()
	for k: Balok in sepanjang(a, b, tebal):
		# Yang jelas-jelas jauh dari garisnya tidak perlu dihitung sisi demi sisi.
		var ke: Vector2 = k.pusat - a2
		var u: float = clampf(ke.dot(d2) / panjang2, 0.0, 1.0) if panjang2 > 0.000001 else 0.0
		var batas: float = k.jari + tebal * 4.0
		if ke.distance_squared_to(d2 * u) > batas * batas:
			continue
		var masuk: float = 0.0
		var keluar: float = bebas
		var kena: bool = true
		for i: int in k.tepi.size() + 2:
			var jarak: float
			var laju: float
			if i < k.tepi.size():
				jarak = (Vector2(a.x, a.z) - k.tepi[i]).dot(k.luar[i]) - tebal
				laju = Vector2(d.x, d.z).dot(k.luar[i])
			elif i == k.tepi.size():
				jarak = a.y - k.y1 - tebal
				laju = d.y
			else:
				jarak = k.y0 - a.y - tebal
				laju = -d.y
			if absf(laju) < 0.000001:
				if jarak > 0.0:
					kena = false
					break
			elif laju < 0.0:
				masuk = maxf(masuk, -jarak / laju)
			else:
				keluar = minf(keluar, -jarak / laju)
			if masuk > keluar:
				kena = false
				break
		if kena and keluar >= 0.0:
			bebas = minf(bebas, masuk)
	return bebas
