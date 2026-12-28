extends RefCounted
## Denah Galeri Pajangan, zona 1. Bentuknya huruf L terbalik: lorong panjang ke -Z, lalu
## belok kiri ke -X menuju pintu keluar. Gambarnya di view/tempat/galeri.gd.
## Semua jendela menghadap halaman di sebelah dalam belokan, jadi selalu ada di kiri.

const Medan := preload("res://versi/3d-kota-bedah/scripts/sim/medan.gd")

const NAMA: String = "Galeri Pajangan"
const MULAI: Vector3 = Vector3(0.0, 0.0, -5.3)
const MULAI_HADAP: float = 0.0
const KELUAR: Vector3 = Vector3(-16.75, 0.0, -16.0)
const KELUAR_LEBAR: float = 2.8
const PERTEMUAN: Array = []

## Lorong pertama: x -4,5 sampai 4,5 dan z -20,5 sampai 0. Lorong kedua: x -17 sampai -4,5
## dan z -20,5 sampai -11,5.
const TEPI_X: float = 4.5
const UTARA: float = -20.5
const BELOK: float = -11.5
const UJUNG: float = -17.0
const TINGGI: float = 6.0
## Letak tiang sepanjang tiap dinding. Balok langit-langit mengikutinya.
const TIANG_Z: Array = [0.0, -2.9, -5.5, -9.0, -11.5, -14.5, -17.5, -20.5]
const TIANG_X: Array = [4.5, 1.5, -1.5, -4.5, -7.625, -10.75, -13.875, -17.0]
## Kepala dan kamera berhenti di bawah balok langit-langit.
const BALOK_Y: float = 5.2
const LANGIT: float = 40.0

## Alas pajangan. id, letak, ukuran, tinggi, hadap, dan tinggi benda di atasnya.
const ALAS: Array = [
	{"id": "doa", "di": Vector2(3.45, -4.2), "ukuran": Vector2(1.25, 1.6), "tinggi": 0.42, "hadap": PI / 2.0, "isi": 1.3},
	{"id": "baca", "di": Vector2(-3.45, -7.25), "ukuran": Vector2(1.35, 1.5), "tinggi": 0.42, "hadap": -PI / 2.0, "isi": 1.7},
	{"id": "gali", "di": Vector2(3.4, -10.25), "ukuran": Vector2(1.5, 1.8), "tinggi": 0.42, "hadap": PI / 2.0, "isi": 1.8},
	{"id": "tong", "di": Vector2(0.0, -18.55), "ukuran": Vector2(1.7, 2.5), "tinggi": 0.62, "hadap": PI - 0.8, "isi": 2.4},
	{"id": "dadu", "di": Vector2(3.45, -16.8), "ukuran": Vector2(2.3, 1.45), "tinggi": 0.42, "hadap": PI / 2.0, "isi": 1.4},
	{"id": "cermin", "di": Vector2(-5.75, -19.35), "ukuran": Vector2(1.3, 1.3), "tinggi": 0.42, "hadap": PI, "isi": 1.8},
	{"id": "kain", "di": Vector2(-12.3, -12.55), "ukuran": Vector2(1.25, 1.25), "tinggi": 0.42, "hadap": 0.0, "isi": 1.85},
	{"id": "lentera", "di": Vector2(-15.55, -19.1), "ukuran": Vector2(1.2, 1.2), "tinggi": 0.42, "hadap": PI - 0.55, "isi": 1.9},
]
## Alas milik tokoh pemain. Cukup rendah untuk dipijak tanpa melompat.
const ALAS_KOSONG: Vector2 = Vector2(-0.5, -4.02)
const ALAS_KOSONG_UKURAN: Vector2 = Vector2(1.3, 1.1)
const ALAS_KOSONG_TINGGI: float = 0.32
const BENDERA: Vector2 = Vector2(-3.05, -12.75)
const BENDERA_HADAP: float = PI + 0.42
const BENDERA_TINGGI: float = 0.5
const BENDERA_JARI: float = 0.98

## Lemari kaca: letak, lebar, dalam, tinggi, hadap.
const LEMARI: Array = [
	[Vector2(-4.12, -4.2), 2.1, 0.62, 2.3, -PI / 2.0],
	[Vector2(-4.12, -10.25), 2.1, 0.62, 2.3, -PI / 2.0],
	[Vector2(4.12, -13.0), 2.1, 0.62, 2.3, PI / 2.0],
	[Vector2(-15.4, -11.88), 2.1, 0.62, 2.3, 0.0],
]
## Lemari yang roboh ke depan. Rebah, jadi tingginya sama dengan dalamnya.
const ROBOH: Array = [Vector2(-9.15, -13.25), Vector2(2.1, 2.3), 0.62, 0.2]
## Peti kiriman mayat: letak, ukuran, tinggi, putar.
const PETI: Array = [
	[Vector2(-9.35, -19.55), Vector2(1.9, 0.85), 0.62, 0.04],
	[Vector2(-10.95, -19.4), Vector2(0.95, 0.95), 0.95, -0.22],
	[Vector2(-8.05, -18.75), Vector2(0.8, 0.7), 0.55, 0.5],
]
const MEJA: Array = [Vector2(-3.55, -1.35), Vector2(1.0, 1.6), 0.8, 0.0]
const BANGKU: Array = [Vector2(3.35, -7.25), Vector2(0.46, 1.9), 0.48, 0.0]

const BENDA: Array = [
	{"id": "alas_kosong", "letak": Vector3(-0.5, 0.6, -4.02)},
	{"id": "papan_nama", "letak": Vector3(1.45, 0.25, -8.7)},
	{"id": "lukisan", "letak": Vector3(4.1, 1.5, -7.25)},
	{"id": "pintu_galeri", "letak": Vector3(-16.7, 1.3, -16.0)},
]
const TOKOH: Array = [{"id": "juru_bendera", "letak": Vector3(-3.05, 0.5, -12.75), "hadap": PI + 0.42}]
## Dagingnya sendiri lewat sekali di sini: dari mana ia jatuh, lalu ke mana ia merangkak.
const PENAMPAKAN: Array = [Vector3(-7.0, 0, -16.4), Vector3(-16.2, 0, -16.0)]
const PANDANG: Array = [
	[Vector3(0.42, 1.9, -1.55), Vector3(0.0, 0.95, -10.0)],
	[Vector3(1.9, 1.9, -8.6), Vector3(-2.6, 1.35, -14.6)],
	[Vector3(-3.2, 2.1, -17.6), Vector3(-15.0, 1.3, -15.6)],
	[Vector3(-12.6, 2.6, -14.2), Vector3(0.5, 0.9, -17.4)],
]


static func bangun() -> Medan:
	var m: Medan = Medan.new()
	var d: float = 0.1
	# Dinding: barat, timur, utara, selatan, dan sisi dalam belokan.
	m.kotak(Vector2(TEPI_X + 1.0 - d, UTARA * 0.5), Vector2(2.0, -UTARA + 4.0), -1.0, LANGIT)
	m.kotak(Vector2(-TEPI_X * 0.5 - 2.0, 1.0 - d), Vector2(TEPI_X * 3.0 + 4.0, 2.0), -1.0, LANGIT)
	m.kotak(Vector2((UJUNG + TEPI_X) * 0.5, UTARA - 1.0 + d), Vector2(TEPI_X - UJUNG + 4.0, 2.0), -1.0, LANGIT)
	m.kotak(Vector2((UJUNG - TEPI_X) * 0.5 - 2.0 + d * 0.5, BELOK * 0.5), Vector2(-UJUNG - TEPI_X + 4.0 + d, -BELOK + d * 2.0), -1.0, LANGIT)
	# Dinding ujung, dengan ceruk sedalam 0,6 m di pintu keluar.
	var tepi: float = KELUAR_LEBAR * 0.5
	for s: float in [-1.0, 1.0]:
		m.kotak(Vector2(UJUNG - 1.0 + d, KELUAR.z + s * (tepi + 2.5)), Vector2(2.0, 5.0), -1.0, LANGIT)
	m.kotak(Vector2(UJUNG - 1.6, KELUAR.z), Vector2(2.0, 4.0), -1.0, LANGIT)
	m.kotak(Vector2((UJUNG + TEPI_X) * 0.5, UTARA * 0.5), Vector2(TEPI_X - UJUNG + 4.0, -UTARA + 4.0), BALOK_Y, LANGIT)
	for a: Dictionary in ALAS:
		var u: Vector2 = a["ukuran"]
		m.kotak(a["di"], u, 0.0, float(a["tinggi"]), -float(a["hadap"]))
		m.kotak(a["di"], u * 0.66, float(a["tinggi"]), float(a["tinggi"]) + float(a["isi"]), -float(a["hadap"]))
	m.kotak(ALAS_KOSONG, ALAS_KOSONG_UKURAN, 0.0, ALAS_KOSONG_TINGGI)
	for i: int in 2:
		var r: PackedVector2Array = PackedVector2Array()
		for k: int in 8:
			r.append(BENDERA + Vector2.from_angle(TAU * (float(k) + 0.5) / 8.0) * (BENDERA_JARI - 0.24 * float(i)))
		m.tambah(r, 0.0, BENDERA_TINGGI * (0.5 if i == 0 else 1.0))
	# Penjaganya diteruskan ke atas, supaya kepalanya tidak bisa dipanjat.
	m.kotak(BENDERA, Vector2(0.6, 0.6), BENDERA_TINGGI, LANGIT, -BENDERA_HADAP)
	for l: Array in LEMARI:
		m.kotak(l[0], Vector2(l[1], l[2]), 0.0, float(l[3]), -float(l[4]))
	m.kotak(ROBOH[0], ROBOH[1], 0.0, float(ROBOH[2]), -float(ROBOH[3]))
	for p: Array in PETI:
		m.kotak(p[0], p[1], 0.0, float(p[2]), -float(p[3]))
	m.kotak(MEJA[0], MEJA[1], 0.0, float(MEJA[2]), -float(MEJA[3]))
	m.kotak(BANGKU[0], BANGKU[1], 0.0, float(BANGKU[2]))
	return m
