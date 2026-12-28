extends RefCounted
## Bekas badan basah yang diseret di lantai. Dipakai di keempat tempat, supaya jejak
## dagingnya terbaca sebagai satu cerita yang sama: melebar saat ia berhenti, menipis dan
## terputus saat ia terangkat, dan makin kering di tempat yang lapisannya tipis.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")

const BASAH: Color = Color(0.28, 0.013, 0.021, 0.09)
const SEDANG: Color = Color(0.17, 0.01, 0.015, 0.07)
const KERING: Color = Color(0.15, 0.015, 0.018, 0.07)
## Pantulan lampu di darah yang masih tebal.
const KILAP: Color = Color(0.4, 0.13, 0.15, 0.14)
const RAPAT: float = 0.17
## [geseran dari tengah, setengah lebar, peluang terputus]. Yang di tepi tipis dan sering
## putus, jadi pinggirnya koyak dan lantainya masih terlihat di sela-selanya.
const LAJUR: Array = [[0.0, 0.4, 0.08], [-0.34, 0.3, 0.16], [0.36, 0.28, 0.18], [-0.64, 0.17, 0.34], [0.68, 0.16, 0.36], [-0.92, 0.055, 0.6], [0.98, 0.05, 0.62], [0.2, 0.1, 0.4]]


static func _acak(v: float) -> float:
	return fposmod(sin(v * 12.9898 + 4.137) * 43758.5453, 1.0)


## Acakan yang berubah pelan di sepanjang jejak, 0 sampai 1.
static func _halus(v: float) -> float:
	var i: float = floorf(v)
	return lerpf(_acak(i), _acak(i + 1.0), smoothstep(0.0, 1.0, v - i))


static func warna(k: float) -> Color:
	return BASAH.lerp(SEDANG, k * 2.0) if k < 0.5 else SEDANG.lerp(KERING, minf(k * 2.0 - 1.0, 1.0))


## Titik berjarak rata di sepanjang lengkung yang melewati semua titik jalur.
static func _rata(jalur: Array) -> Array[Vector2]:
	var isi: Array[Vector2] = []
	for i: int in jalur.size() - 1:
		var n: int = maxi(1, int((jalur[i] as Vector2).distance_to(jalur[i + 1]) / RAPAT))
		for k: int in n:
			isi.append((jalur[i] as Vector2).cubic_interpolate(jalur[i + 1], jalur[maxi(i - 1, 0)], jalur[mini(i + 2, jalur.size() - 1)], float(k) / float(n)))
	isi.append(jalur[-1])
	return isi


## Tebal darah di titik ke-i: 0 hampir habis, 1 ia lama berhenti di situ.
static func _tebal(i: int, benih: float) -> float:
	return clampf(0.16 + 1.05 * _halus(float(i) * 0.085 + benih * 1.7) - 0.28 * _halus(float(i) * 0.31 + benih * 3.1), 0.0, 1.0)


## lebar: setengah lebar jejak di bagian yang paling tebal. kering 0 segar, 1 sudah lama.
static func seret(a: Adonan, jalur: Array, lebar: float, y: float, benih: float = 0.0, kering: float = 0.0) -> void:
	var titik: Array[Vector2] = _rata(jalur)
	var n: int = titik.size()
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Color.WHITE, 1.0)
	for l: int in LAJUR.size():
		var b: float = benih + float(l) * 17.3
		var tinggi: float = y + 0.004 + 0.0014 * float(LAJUR.size() - l)
		var i: int = int(_acak(b) * 3.0)
		while i < n - 2:
			var panjang: int = mini(n - 1 - i, 4 + int(_acak(b + float(i)) * 11.0))
			_goresan(a, titik, i, panjang, LAJUR[l], lebar, tinggi, b + float(i) * 0.7, benih, kering)
			# Di bagian yang tipis semua lajurnya lebih sering putus.
			var putus: float = float(LAJUR[l][2]) + 0.45 * (1.0 - _tebal(mini(i + panjang, n - 1), benih))
			i += panjang - (1 if _acak(b + float(i) * 3.1) > putus else -int(1.0 + _acak(b + float(i) * 5.3) * 4.0))
	# Percikan di kiri kanannya.
	for i: int in range(2, n - 1, 3):
		var h: float = _acak(benih + float(i) * 2.7)
		if h > 0.42:
			continue
		var maju: Vector2 = (titik[i + 1] - titik[i]).normalized()
		var p: Vector2 = titik[i] + maju.orthogonal() * lebar * (0.9 + h * 2.4) * (1.0 if i % 2 else -1.0)
		_tetes(a, p, maju, 0.014 + 0.05 * h, y, kering)
	# Tempat ia berhenti sebentar: darahnya sempat menggenang.
	var terakhir: int = -20
	for i: int in range(4, n - 4):
		var t: float = _tebal(i, benih)
		if t > 0.8 and i - terakhir > 16 and t >= _tebal(i + 1, benih) and t >= _tebal(i - 1, benih):
			terakhir = i
			var maju: Vector2 = (titik[i + 1] - titik[i - 1]).normalized()
			genang(a, titik[i] + maju.orthogonal() * lebar * (_acak(benih + float(i)) - 0.5), lebar * (0.9 + 0.5 * _acak(benih + float(i) * 1.3)), y, maju, benih + float(i), kering, 1.9)


static func _goresan(a: Adonan, titik: Array[Vector2], dari: int, panjang: int, lajur: Array, lebar: float, y: float, benih: float, jejak: float, kering: float) -> void:
	var kiri: Vector3 = Vector3.ZERO
	var kanan: Vector3 = Vector3.ZERO
	var lalu: Color = Color.WHITE
	for k: int in panjang + 1:
		var i: int = mini(dari + k, titik.size() - 1)
		var maju: Vector2 = (titik[mini(i + 1, titik.size() - 1)] - titik[maxi(i - 1, 0)]).normalized()
		var s: Vector2 = maju.orthogonal()
		var u: float = float(k) / float(maxi(panjang, 1))
		var tebal: float = _tebal(i, jejak)
		var l: float = lebar * lerpf(0.5, 1.12, tebal)
		# Meruncing di kedua ujung, dan tidak pernah selebar yang sama.
		var w: float = l * float(lajur[1]) * pow(sin(PI * clampf(u, 0.02, 0.98)), 0.55) * (0.72 + 0.56 * _acak(benih + float(k) * 1.9))
		var o: float = l * (float(lajur[0]) + 0.1 * (_acak(benih + float(k) * 0.9) - 0.5))
		var p: Vector2 = titik[i] + s * o
		var ka: Vector3 = Vector3(p.x + s.x * w, y, p.y + s.y * w)
		var ki: Vector3 = Vector3(p.x - s.x * w, y, p.y - s.y * w)
		var c: Color = warna(clampf(kering + 0.7 * (1.0 - tebal) + absf(float(lajur[0])) * 0.3 + 0.35 * (_acak(benih + float(k) * 4.3) - 0.5), 0.0, 1.0))
		if k > 0:
			a.segiempat(kiri, kanan, ka, ki, Vector3.UP, lalu, lalu, c, c)
		kiri = ki
		kanan = ka
		lalu = c


static func _tetes(a: Adonan, p: Vector2, maju: Vector2, r: float, y: float, kering: float) -> void:
	var c: Color = warna(clampf(kering + 0.45, 0.0, 1.0))
	var s: Vector2 = maju.orthogonal() * r
	var m: Vector2 = maju * r * 1.7
	a.segiempat(Vector3(p.x - m.x, y, p.y - m.y), Vector3(p.x + s.x, y, p.y + s.y), Vector3(p.x + m.x, y, p.y + m.y), Vector3(p.x - s.x, y, p.y - s.y), Vector3.UP, c, c, c, c)


## Genangan bertepi tidak rata: tengahnya paling tebal, pinggirnya sudah mengerak, dan
## goresan pantulan lampu supaya terbaca basah.
static func genang(a: Adonan, p: Vector2, r: float, y: float, maju: Vector2, benih: float, kering: float = 0.0, lonjong: float = 1.5) -> void:
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Color.WHITE, 1.0)
	var n: int = 22
	var s: Vector2 = maju.orthogonal()
	var dalam: Color = warna(clampf(kering + 0.1, 0.0, 1.0))
	var tengah: Color = warna(clampf(kering + 0.4, 0.0, 1.0))
	# Pinggir genangan mengerak lebih gelap daripada tengahnya.
	var tepi: Color = warna(clampf(kering + 0.7, 0.0, 1.0)).lerp(Color(0.06, 0.005, 0.008, 0.03), 0.3)
	var luar: Array[Vector3] = []
	var isi: Array[Vector3] = []
	for i: int in n:
		var arah: Vector2 = Vector2.from_angle(TAU * float(i) / float(n))
		# Dua ukuran lekuk: besar yang pelan, kecil yang tajam.
		var ragam: float = _halus(float(i) * 0.7 + benih) * sin(PI * float(i) / float(n)) + _halus(benih) * (1.0 - sin(PI * float(i) / float(n)))
		var g: float = r * (0.52 + 0.72 * ragam + 0.24 * (_acak(benih + float(i) * 2.1) - 0.5))
		var q: Vector2 = maju * arah.x * g * lonjong + s * arah.y * g
		luar.append(Vector3(p.x + q.x, y, p.y + q.y))
		isi.append(Vector3(p.x + q.x * 0.9, y, p.y + q.y * 0.9))
	var pusat: Vector3 = Vector3(p.x, y, p.y)
	for i: int in n:
		var j: int = (i + 1) % n
		a.segitiga(pusat, isi[i], isi[j], Vector3.UP, dalam, tengah, tengah)
		a.segiempat(isi[i], isi[j], luar[j], luar[i], Vector3.UP, tengah, tengah, tepi, tepi)
	if kering < 0.5:
		for k: int in 3:
			var c: Vector2 = p + maju * r * (0.3 - 0.5 * float(k)) + s * r * (0.36 - 0.6 * _acak(benih + float(k)))
			var m: Vector2 = maju * r * (0.36 - 0.1 * float(k))
			var t: Vector2 = s * r * 0.07
			a.segiempat(Vector3(c.x - m.x, y + 0.018, c.y - m.y), Vector3(c.x + t.x, y + 0.018, c.y + t.y), Vector3(c.x + m.x, y + 0.018, c.y + m.y), Vector3(c.x - t.x, y + 0.018, c.y - t.y), Vector3.UP, tengah, KILAP, tengah, KILAP)


## Cap telapak di lantai: ujung jarinya paling pekat, lalu terseret ke belakang. Ukurannya
## sebesar tangan orang (besar 1 = 19 cm). seretan 0 cap bersih, 1 jarinya tertarik jauh.
static func cap(a: Adonan, p: Vector2, ke: Vector2, y: float, kiri: bool, besar: float, benih: float, seretan: float = 0.4, kering: float = 0.3) -> void:
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Color.WHITE, 1.0)
	var maju: Vector2 = ke.normalized()
	var s: Vector2 = maju.orthogonal() * (-1.0 if kiri else 1.0)
	var f: Callable = func(x: float, z: float) -> Vector3:
		var q: Vector2 = p + (s * x + maju * z) * besar
		return Vector3(q.x, y, q.y)
	var pekat: Color = warna(clampf(kering, 0.0, 1.0))
	var pudar: Color = warna(clampf(kering + 0.55, 0.0, 1.0))
	# Bantalan telapak: tiga gumpalan, tengahnya kosong seperti cap sungguhan.
	for b: Array in [[-0.022, -0.028, 0.02, 0.034], [0.022, -0.026, 0.017, 0.036], [0.0, 0.026, 0.044, 0.014]]:
		if _acak(benih + float(b[0]) * 40.0 + float(b[1]) * 9.0) < 0.16:
			continue
		for i: int in 6:
			var u: float = TAU * float(i) / 6.0
			var v: float = TAU * float(i + 1) / 6.0
			a.segitiga(f.call(b[0], b[1]), f.call(float(b[0]) + cos(u) * float(b[2]), float(b[1]) + sin(u) * float(b[3])), f.call(float(b[0]) + cos(v) * float(b[2]), float(b[1]) + sin(v) * float(b[3])), Vector3.UP, pekat, pudar, pudar)
	for i: int in 5:
		var j: Array = [[-0.036, 0.05, -0.052, 0.098], [-0.013, 0.055, -0.018, 0.118], [0.012, 0.055, 0.016, 0.114], [0.034, 0.048, 0.05, 0.088], [0.044, -0.012, 0.088, 0.026]][i]
		var pangkal: Vector2 = Vector2(j[0], j[1])
		var ujung: Vector2 = Vector2(j[2], j[3]) * (0.94 + 0.12 * _acak(benih + float(i) * 3.3))
		var n: Vector2 = (ujung - pangkal).orthogonal().normalized() * 0.0085
		a.segiempat(f.call(pangkal.x - n.x * 0.6, pangkal.y - n.y * 0.6), f.call(pangkal.x + n.x * 0.6, pangkal.y + n.y * 0.6), f.call(ujung.x + n.x, ujung.y + n.y), f.call(ujung.x - n.x, ujung.y - n.y), Vector3.UP, pudar, pudar, pekat, pekat)
		# Jari yang tertarik mundur meninggalkan garis tipis yang tidak sama panjang.
		var tarik: float = seretan * (0.08 + 0.2 * _acak(benih + float(i) * 7.7))
		if i < 4 and tarik > 0.05:
			var akhir: Vector2 = Vector2(pangkal.x * 1.1, pangkal.y - 0.05 - tarik)
			a.segiempat(f.call(pangkal.x - 0.0055, pangkal.y), f.call(pangkal.x + 0.0055, pangkal.y), f.call(akhir.x + 0.002, akhir.y), f.call(akhir.x - 0.002, akhir.y), Vector3.UP, pudar, pudar, warna(1.0), warna(1.0))


## Lajur untuk bidang apa pun: [geseran, setengah lebar, ambang putus].
const LAJUR_ALIR: Array = [[0.0, 0.34, -1.0], [-0.34, 0.24, 0.12], [0.36, 0.22, 0.18], [-0.62, 0.15, 0.3], [0.64, 0.14, 0.34], [0.17, 0.13, 0.36], [-0.86, 0.07, 0.42], [0.9, 0.06, 0.45], [-0.18, 0.1, 0.4]]


## Jejak yang memanjat: dinding, anak tangga, langit-langit. jalur: [letak, arah permukaan,
## setengah lebar]. mulai: jarak yang sudah ditempuh, supaya potongan yang ditekuk di sudut
## tetap menyambung. rapat: (letak) -> letak di permukaan, untuk bidang yang melengkung.
static func alir(a: Adonan, jalur: Array, benih: float, kering: float = 0.0, mulai: float = 0.0, rapat: Callable = Callable()) -> float:
	var titik: Array[Vector3] = []
	var arah: Array[Vector3] = []
	var lebar: Array[float] = []
	for i: int in jalur.size() - 1:
		var p: Vector3 = jalur[i][0]
		var q: Vector3 = jalur[i + 1][0]
		var n: int = maxi(1, ceili(p.distance_to(q) / 0.15))
		for k: int in n + (1 if i == jalur.size() - 2 else 0):
			var u: float = float(k) / float(n)
			titik.append(p.cubic_interpolate(q, jalur[maxi(i - 1, 0)][0], jalur[mini(i + 2, jalur.size() - 1)][0], u) if jalur.size() > 2 else p.lerp(q, u))
			arah.append((jalur[i][1] as Vector3).lerp(jalur[i + 1][1], u).normalized())
			lebar.append(lerpf(jalur[i][2], jalur[i + 1][2], u))
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Color.WHITE, 1.0)
	var jarak: float = mulai
	for l: int in LAJUR_ALIR.size():
		var b: float = benih + float(l) * 11.7
		var lalu: Array = []
		jarak = mulai
		for i: int in titik.size():
			if i > 0:
				jarak += titik[i].distance_to(titik[i - 1])
			var maju: Vector3 = (titik[mini(i + 1, titik.size() - 1)] - titik[maxi(i - 1, 0)]).normalized()
			var s: Vector3 = arah[i].cross(maju).normalized()
			var tebal: float = _halus(jarak * 0.8 + benih)
			var ada: float = smoothstep(float(LAJUR_ALIR[l][2]), float(LAJUR_ALIR[l][2]) + 0.2, _halus(jarak * 1.9 + b))
			var w: float = lebar[i] * float(LAJUR_ALIR[l][1]) * ada * (0.5 + 0.6 * tebal + 0.9 * (_halus(jarak * 5.3 + b) - 0.5))
			var o: float = lebar[i] * (float(LAJUR_ALIR[l][0]) + 0.22 * (_halus(jarak * 2.7 + b) - 0.5))
			var angkat: Vector3 = arah[i] * (0.009 + 0.0016 * float(LAJUR_ALIR.size() - l))
			var kini: Array = []
			for t: float in [-1.0, 0.0, 1.0]:
				var v: Vector3 = titik[i] + s * (o + w * t)
				kini.append((rapat.call(v) if rapat.is_valid() else v) + angkat)
			var c: Color = warna(clampf(kering + 0.55 * (1.0 - tebal) + 0.3 * absf(float(LAJUR_ALIR[l][0])) + 0.3 * (_halus(jarak * 3.7 + b) - 0.5), 0.0, 1.0))
			var tepi: Color = c.lerp(warna(1.0), 0.6)
			kini.append_array([tepi, c, w])
			if i > 0 and (w > 0.003 or float(lalu[5]) > 0.003):
				a.segiempat(lalu[0], lalu[1], kini[1], kini[0], arah[i], lalu[3], lalu[4], c, tepi)
				a.segiempat(lalu[1], lalu[2], kini[2], kini[1], arah[i], lalu[4], lalu[3], tepi, c)
			lalu = kini
	return jarak
