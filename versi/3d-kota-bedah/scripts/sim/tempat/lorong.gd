extends RefCounted
## Denah Lorong Pencuri Mayat: saluran berkubah tempat jasad diselundupkan, lalu ruang
## kubah tempat para ahli bedah menerimanya dan mengereknya ke teater di atas.
## Pemain masuk dari +Z dan berjalan ke -Z. Gambarnya di view/tempat/lorong.gd memakai
## angka yang sama.

const Medan := preload("res://versi/3d-kota-bedah/scripts/sim/medan.gd")

const NAMA: String = "Lorong Pencuri Mayat"
const LANGIT: float = 40.0

## Saluran: z 0 sampai UJUNG. Jalannya 0,2 m di atas dasar parit, dan paritnya di kanan.
const KIRI: float = -2.7
const KANAN: float = 3.3
const JALAN: float = 0.2
const PARIT: float = 2.3
const UJUNG: float = -14.0
const RUAS: float = 2.8
const DUDUK: float = 2.3
const PUNCAK: float = 4.7
## Relung pintu masuk di belakang pemain.
const MASUK_LEBAR: float = 1.5
const MASUK_DALAM: float = 1.5
## Gerbang di antara saluran dan ruang kubah: setengah lebar, kaki lengkung, puncak.
const TEBAL: float = 0.8
const GERBANG: float = 2.3
const GERBANG_DUDUK: float = 2.6
const GERBANG_PUNCAK: float = 4.2

## Ruang kubah: bujur sangkar 15 x 15 m dengan empat tiang.
const PUSAT: Vector2 = Vector2(0, -22.3)
const SETENGAH: float = 7.5
const TIANG: float = 3.7
const TIANG_JARI: float = 0.55
const BAHU: float = 3.2
const PUNCAK_TEPI: float = 5.4
## Kubah tengah bagian dari bola: tinggi pusatnya dan jari-jarinya.
const BOLA_Y: float = 1.5
const BOLA: float = 5.5
const LUBANG: float = 1.15

## Tangga keluar di dinding belakang.
const BELAKANG: float = -29.8
const TANGGA: float = 2.4
const TANGGA_DUDUK: float = 3.4
const TANGGA_PUNCAK: float = 5.0
const ANAK: int = 4
const ANAK_NAIK: float = 0.3
const ANAK_DALAM: float = 0.45
const ANAK_MULAI: float = -30.3
const DAUN: float = -33.6
const DAUN_LEBAR: float = 1.3
const DAUN_TINGGI: float = 2.9

## Benda berbalok: [letak, ukuran, tinggi atas, putar]. Yang di saluran tingginya
## dihitung dari dasar parit, sama seperti baloknya.
const GEROBAK: Array = [Vector2(-1.98, -4.6), Vector2(1.05, 2.3), 1.2, 0.05]
const TUMPUK_A: Array = [Vector2(-2.26, -9.3), Vector2(0.8, 2.15), 1.2, 0.0]
const PETI_TEGAK: Array = [Vector2(-2.4, -12.45), Vector2(0.6, 1.7), 40.0, 0.0]
const MEJA: Array = [Vector2(-5.3, -17.5), Vector2(0.95, 2.2), 0.88, 0.1]
const RAK: Array = [Vector2(-7.2, -17.6), Vector2(0.6, 2.4), 40.0, 0.0]
const TUMPUK_B: Array = [Vector2(-5.0, -15.35), Vector2(2.2, 0.85), 1.0, -0.04]
const CUCI: Array = [Vector2(6.0, -17.3), Vector2(1.05, 2.3), 0.85, 0.0]
const KEREK: Array = [Vector2(6.55, -22.3), Vector2(1.15, 1.7), 1.15, 0.0]
const TUMPUK_C: Array = [Vector2(6.45, -28.0), Vector2(0.85, 2.2), 1.0, 0.16]
const TONG: Array = [Vector2(-6.75, -20.9), Vector2(1.0, 1.75), 1.05, 0.0]
## Peti yang dijadikan meja dagang oleh Si Penggali. Ia berdiri di belakangnya.
const LAPAK: Array = [Vector2(-4.55, -28.5), Vector2(2.05, 0.72), 0.5, -0.24]
## Peti yang tergantung tepat di bawah lubang: letak alas dan tinggi baloknya.
const GANTUNG_Y: float = 2.75
## Peti makam yang ditarik turun lewat kubah saluran: letak dan tinggi ujung bawahnya.
const JEBOL: Vector3 = Vector3(-1.75, 2.85, -7.0)

const MULAI: Vector3 = Vector3(0, JALAN, -2.6)
const MULAI_HADAP: float = 0.0
const KELUAR: Vector3 = Vector3(0, ANAK_NAIK * float(ANAK), -33.2)
const KELUAR_LEBAR: float = 2.6

const PAGAR_GERBANG: Array = [Vector2(0, -14.4), Vector2(4.6, 0.3)]
const PAGAR_TANGGA: Array = [Vector2(0, -30.0), Vector2(4.8, 0.3)]

const PERTEMUAN: Array = [
	{
		"pemicu": Rect2(KIRI, -13.8, 6.0, 7.2),
		"gelombang": [[["ahli", Vector2(0.3, -12.7)]]],
		"pagar": [PAGAR_GERBANG],
	},
	{
		"pemicu": Rect2(-7.5, -28.2, 15.0, 10.4),
		"gelombang": [
			[["ahli", Vector2(0, -26.6)], ["kuli", Vector2(5.6, -25.2)]],
			[["ahli", Vector2(-5.4, -25.0)], ["ahli", Vector2(5.4, -19.9)]],
		],
		"pagar": [PAGAR_GERBANG, PAGAR_TANGGA],
	},
	{
		"pemicu": Rect2(-2.6, -29.6, 5.2, 2.4),
		"gelombang": [[["kepala_ahli", Vector2(0, -19.6)]]],
		"pagar": [PAGAR_GERBANG, PAGAR_TANGGA],
	},
]
const BENDA: Array = [
	{"id": "peti_bernama", "letak": Vector3(-2.05, 1.4, -12.1)},
	{"id": "buku_catatan", "letak": Vector3(-5.2, 0.95, -17.7)},
	{"id": "katrol", "letak": Vector3(5.95, 0.95, -22.3)},
	{"id": "pintu_teater", "letak": Vector3(0, 2.2, -33.4)},
]
## Berdiri 0,8 m di belakang tengah petinya: mantelnya tidak menembus peti maupun dinding.
const TOKOH: Array = [{"id": "penggali", "letak": Vector3(-4.74, 0, -29.28), "hadap": -PI + 0.24}]
const PANDANG: Array = [
	[Vector3(0.42, 2.1, 0.9), Vector3(0, 1.75, -13.0)],
	[Vector3(-0.6, 2.05, -14.9), Vector3(0.1, 2.35, -28.0)],
	[Vector3(-4.7, 2.1, -23.9), Vector3(-5.4, 1.75, -16.0)],
	[Vector3(4.6, 2.2, -20.6), Vector3(-1.9, 1.5, -29.8)],
]


## Tinggi lengkung lonjong. t: jarak dari tengah, 0 sampai 1.
static func lengkung(t: float, duduk: float, puncak: float) -> float:
	return duduk + (puncak - duduk) * sqrt(maxf(0.0, 1.0 - t * t))


static func kubah_saluran(x: float) -> float:
	return lengkung((x - (KIRI + KANAN) * 0.5) / ((KANAN - KIRI) * 0.5), DUDUK, PUNCAK)


## Tinggi langit-langit ruang kubah: bola di tengah, kubah silang di delapan petak tepi.
static func langit(x: float, z: float) -> float:
	var dx: float = absf(x - PUSAT.x)
	var dz: float = absf(z - PUSAT.y)
	if dx <= TIANG and dz <= TIANG:
		return BOLA_Y + sqrt(maxf(0.0, BOLA * BOLA - dx * dx - dz * dz))
	var tepi: float = (SETENGAH - TIANG) * 0.5
	var tx: float = dx / TIANG if dx <= TIANG else (dx - TIANG - tepi) / tepi
	var tz: float = dz / TIANG if dz <= TIANG else (dz - TIANG - tepi) / tepi
	return maxf(lengkung(tx, BAHU, PUNCAK_TEPI), lengkung(tz, BAHU, PUNCAK_TEPI))


static func bangun() -> Medan:
	var m: Medan = Medan.new()
	var tengah: float = (KIRI + KANAN) * 0.5
	# Saluran.
	m.kotak(Vector2(KIRI - 1.0, UJUNG * 0.5 + 1.0), Vector2(2.0, 16.0), -1.0, LANGIT)
	m.kotak(Vector2(KANAN + 1.0, UJUNG * 0.5 + 1.0), Vector2(2.0, 16.0), -1.0, LANGIT)
	m.kotak(Vector2(-MASUK_LEBAR - 1.0, 1.25), Vector2(2.0, 2.5), -1.0, LANGIT)
	m.kotak(Vector2(MASUK_LEBAR + 1.0, 1.25), Vector2(2.0, 2.5), -1.0, LANGIT)
	m.kotak(Vector2(0, MASUK_DALAM + 0.5), Vector2(4.0, 1.0), -1.0, LANGIT)
	m.kotak(Vector2((KIRI + PARIT) * 0.5, (UJUNG + MASUK_DALAM) * 0.5), Vector2(PARIT - KIRI, MASUK_DALAM - UJUNG), -1.0, JALAN)
	for k: Array in [[0.0, 3.2, 4.3], [1.95, 0.7, 3.95], [2.65, 0.7, 3.0]]:
		for s: float in [-1.0, 1.0]:
			m.kotak(Vector2(tengah + s * float(k[0]), UJUNG * 0.5), Vector2(k[1], 14.0), k[2], LANGIT)
			if float(k[0]) == 0.0:
				break
	m.kotak(Vector2(0, 0.75), Vector2(3.2, 1.5), 3.6, LANGIT)
	m.kotak(Vector2(JEBOL.x, JEBOL.z), Vector2(1.0, 1.0), JEBOL.y, LANGIT)
	# Gerbang: kaki kiri dan kanan sekaligus menjadi dinding depan ruang kubah.
	var g: float = UJUNG - TEBAL * 0.5
	for s: float in [-1.0, 1.0]:
		m.kotak(Vector2(s * (GERBANG + 3.1), g), Vector2(6.2, TEBAL), -1.0, LANGIT)
	m.kotak(Vector2(0, g), Vector2(GERBANG * 2.0, TEBAL), 3.8, LANGIT)
	# Ruang kubah.
	for s: float in [-1.0, 1.0]:
		m.kotak(Vector2(PUSAT.x + s * (SETENGAH + 1.0), PUSAT.y), Vector2(2.0, SETENGAH * 2.0 + 2.0), -1.0, LANGIT)
		m.kotak(Vector2(s * (TANGGA + 3.1), (BELAKANG + DAUN) * 0.5 - 0.5), Vector2(6.2, BELAKANG - DAUN + 1.0), -1.0, LANGIT)
		var tepi: float = (SETENGAH + TIANG) * 0.5
		m.kotak(PUSAT + Vector2(s * tepi, 0), Vector2(SETENGAH - TIANG, SETENGAH * 2.0), 4.95, LANGIT)
		m.kotak(PUSAT + Vector2(0, s * tepi), Vector2(TIANG * 2.0, SETENGAH - TIANG), 4.95, LANGIT)
		for t: float in [-1.0, 1.0]:
			m.tambah(segi(PUSAT + Vector2(s, t) * TIANG, TIANG_JARI, 8), -1.0, LANGIT)
	m.kotak(PUSAT, Vector2(TIANG, TIANG) * 2.0, 5.6, LANGIT)
	# Tangga dan pintu keluar.
	for i: int in ANAK:
		var z: float = ANAK_MULAI - ANAK_DALAM * float(i)
		m.kotak(Vector2(0, (z + DAUN) * 0.5), Vector2(TANGGA * 2.0, z - DAUN), -1.0, ANAK_NAIK * float(i + 1))
	m.kotak(Vector2(0, DAUN - 0.5), Vector2(TANGGA * 2.0, 1.0), -1.0, LANGIT)
	m.kotak(Vector2(0, (BELAKANG + DAUN) * 0.5), Vector2(TANGGA * 2.0, BELAKANG - DAUN), 4.6, LANGIT)
	# Benda. Yang tergantung tidak bisa dipijak, jadi baloknya diteruskan ke atas.
	for b: Array in [GEROBAK, TUMPUK_A, PETI_TEGAK, MEJA, RAK, TUMPUK_B, CUCI, KEREK, TUMPUK_C, TONG, LAPAK]:
		m.kotak(b[0], b[1], 0.0, float(b[2]), float(b[3]))
	m.kotak(PUSAT, Vector2(0.9, 2.2), GANTUNG_Y, LANGIT)
	# Tokohnya padat, supaya pemain dan musuh tidak berjalan menembusnya. Baloknya
	# diteruskan ke atas, supaya kepalanya tidak bisa dipanjat.
	for t: Dictionary in TOKOH:
		m.tambah(segi(Vector2(t["letak"].x, t["letak"].z), 0.3, 8), 0.0, LANGIT)
	return m


static func segi(p: Vector2, r: float, sisi: int) -> PackedVector2Array:
	var t: PackedVector2Array = PackedVector2Array()
	for i: int in sisi:
		t.append(p + Vector2.from_angle(TAU * (float(i) + 0.5) / float(sisi)) * r)
	return t
