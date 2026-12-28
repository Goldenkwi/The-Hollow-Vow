extends RefCounted
## Denah teater bedah: arena segi delapan, bangku bertingkat, meja di tengah.
## Pemain naik dari bawah tanah di sisi PINTU, dan gerbang keluar gedung ada di
## seberangnya. Dipakai bersama oleh tabrakan dan gambar supaya keduanya selalu cocok.

const Medan := preload("res://versi/3d-kota-bedah/scripts/sim/medan.gd")

const NAMA: String = "Teater Bedah Utama"

const SISI: int = 8
const APOTEMA: float = 8.5
const TINGKAT: int = 4
const DALAM: float = 1.7
const NAIK: float = 1.1
const TEMBOK: float = 9.5
## Batas atas tabrakan. Dari bangku teratas, lompat dua kali hampir menyamai tinggi
## tembok, jadi temboknya diteruskan dan ruangannya diberi atap.
const LANGIT: float = 40.0
## Sisi tanpa bangku: mulut tangga dari bawah tanah dan dua lemari. Sisi 0 menghadap +Z.
const PINTU: int = 0
## Sisi gerbang keluar. Bangkunya terbelah oleh jalan lurus selebar GERBANG_JALAN.
const GERBANG: int = 4
const GERBANG_JALAN: float = 5.0
const GERBANG_LUBANG: float = 4.4
const GERBANG_TINGGI: float = 5.0
const MEJA: Vector3 = Vector3(1.2, 0.86, 2.64)
const MEJA_PUTAR: float = 0.5
## [letak x z, lebar, dalam, tinggi, putar] untuk perabot yang bisa dipijak.
const PERABOT: Array = [
	[Vector2(-4.6, -3.4), Vector2(0.95, 0.6), 0.9, 0.7],
	[Vector2(5.2, 2.6), Vector2(0.9, 0.9), 0.75, 0.3],
	[Vector2(5.6, 1.6), Vector2(0.75, 0.75), 1.4, 0.9],
]
const TIANG: float = 0.34
## Papan tulis bersandar di muka bangku sisi ini, sejauh ini dari tengah arena.
const PAPAN_SISI: int = 3
const PAPAN_JAUH: float = 8.0
const PAPAN: Vector3 = Vector3(3.0, 3.15, 0.7)
## Mimbar buku pelajaran, menghadap ke meja bedah.
const MIMBAR: Vector2 = Vector2(-3.3, -6.7)
const MIMBAR_UKURAN: Vector3 = Vector3(0.95, 1.15, 0.75)
## Lubang tangga di lantai: setengah lebar, lalu z tepi depannya. Temboknya setinggi
## TANGGA_PAGAR, lebih rendah dari kamera supaya pandangan saat mulai tidak terdesak.
const TANGGA: float = 1.35
const TANGGA_DEPAN: float = 13.25
const TANGGA_TEBAL: float = 0.32
const TANGGA_PAGAR: float = 0.95

const MULAI: Vector3 = Vector3(0, 0, 11.0)
const MULAI_HADAP: float = 0.0
const KELUAR: Vector3 = Vector3(0, 0, -14.4)
const KELUAR_LEBAR: float = 4.4
const PERTEMUAN: Array = [
	{
		"pemicu": Rect2(-4.5, 1.6, 9.0, 6.0),
		"gelombang": [[["daging", Vector2(0, -4)]]],
		"pagar": [[Vector2(0, 12.3), Vector2(10.6, 0.5)]],
	},
]
const BENDA: Array = [
	{"id": "meja_bedah", "letak": Vector3(0, 0.95, 0)},
	{"id": "penonton", "letak": Vector3(8.2, 1.5, -1.6)},
	{"id": "buku_pelajaran", "letak": Vector3(-3.3, 1.25, -6.7)},
	{"id": "gerbang", "letak": Vector3(0, 1.4, -15.2)},
]
## Tidak ada yang bisa diajak bicara di sini. Yang duduk di bangku hanya menonton.
const TOKOH: Array = []
const PANDANG: Array = [
	[Vector3(0.4, 1.9, 14.4), Vector3(0, 1.4, 0)],
	[Vector3(-6.5, 2.2, 5.5), Vector3(3, 1.2, -4)],
	[Vector3(5.5, 2.0, -5.0), Vector3(-2, 1.6, 9)],
	[Vector3(0, 6.2, -12.5), Vector3(0, 0.5, 2)],
]


static func luar_dinding() -> float:
	return APOTEMA + DALAM * float(TINGKAT)


## Titik sudut segi delapan pada jarak apotema tertentu.
static func sudut(apotema: float, i: int) -> Vector2:
	var r: float = apotema / cos(PI / float(SISI))
	return Vector2(0, r).rotated(TAU * (float(i) - 0.5) / float(SISI))


static func arah_sisi(i: int) -> Vector2:
	return Vector2(0, 1).rotated(TAU * float(i) / float(SISI))


## Arah mendatar sepanjang satu sisi, dari sudut i ke sudut i + 1.
static func samping(i: int) -> Vector2:
	return arah_sisi(i).rotated(PI * 0.5)


## Potongan bangku di satu sisi pada jarak tertentu dari tengah: [dari, sampai] diukur
## sepanjang sisi. Sisi gerbang punya dua potong, sisi pintu tidak punya.
static func potongan(i: int, jarak: float) -> Array[Vector2]:
	var h: float = jarak * tan(PI / float(SISI))
	if i == PINTU:
		return []
	if i == GERBANG:
		return [Vector2(-h, -GERBANG_JALAN * 0.5), Vector2(GERBANG_JALAN * 0.5, h)]
	return [Vector2(-h, h)]


static func bangun() -> Medan:
	var m: Medan = Medan.new()
	for i: int in SISI:
		var ke: Vector2 = arah_sisi(i)
		var kanan: Vector2 = samping(i)
		for t: int in TINGKAT:
			var a0: float = APOTEMA + DALAM * float(t)
			var dekat: Array[Vector2] = potongan(i, a0)
			var jauh: Array[Vector2] = potongan(i, a0 + DALAM)
			for k: int in dekat.size():
				m.tambah(PackedVector2Array([ke * a0 + kanan * dekat[k].x, ke * a0 + kanan * dekat[k].y, ke * (a0 + DALAM) + kanan * jauh[k].y, ke * (a0 + DALAM) + kanan * jauh[k].x]), 0.0, NAIK * float(t + 1))
		var l: float = luar_dinding()
		m.tambah(PackedVector2Array([sudut(l, i), sudut(l, i + 1), sudut(l + 1.5, i + 1), sudut(l + 1.5, i)]), -1.0, LANGIT)
	var atap: PackedVector2Array = PackedVector2Array()
	for i: int in SISI:
		atap.append(sudut(luar_dinding() + 1.0, i))
	m.tambah(atap, TEMBOK - 0.15, LANGIT)
	m.kotak(Vector2.ZERO, Vector2(MEJA.x, MEJA.z), 0.0, MEJA.y, MEJA_PUTAR)
	for p: Array in PERABOT:
		m.kotak(p[0], p[1], 0.0, float(p[2]), float(p[3]))
	m.kotak(arah_sisi(PAPAN_SISI) * PAPAN_JAUH, Vector2(PAPAN.x, PAPAN.z), 0.0, PAPAN.y, samping(PAPAN_SISI).angle())
	m.kotak(MIMBAR, Vector2(MIMBAR_UKURAN.x, MIMBAR_UKURAN.z), 0.0, MIMBAR_UKURAN.y, MIMBAR.rotated(PI * 0.5).angle())
	# Lemari di kiri dan kanan mulut tangga, lalu tembok rendah yang memagari lubangnya.
	for s: float in [-1.0, 1.0]:
		m.kotak(Vector2(3.4 * s, luar_dinding() - 0.35), Vector2(3.4, 0.7), 0.0, 3.0)
	m.kotak(Vector2(0, (TANGGA_DEPAN + luar_dinding()) * 0.5), Vector2((TANGGA + TANGGA_TEBAL) * 2.0, luar_dinding() - TANGGA_DEPAN), 0.0, TANGGA_PAGAR)
	return m
