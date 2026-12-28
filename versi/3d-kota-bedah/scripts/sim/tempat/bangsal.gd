extends RefCounted
## Denah Ruang Toples dan Bangsal: lorong rak toples, lalu bangsal panjang berisi dua
## deret ranjang. Pemain masuk dari +Z dan berjalan ke -Z. Gambarnya di
## view/tempat/bangsal.gd memakai angka yang sama.

const Medan := preload("res://versi/3d-kota-bedah/scripts/sim/medan.gd")

const NAMA: String = "Ruang Toples dan Bangsal"
const LANGIT: float = 40.0

## Lorong toples: dari z 0 ke -10. SELA adalah jarak dari tengah ke muka rak.
const SELA: float = 2.6
const RAK_DALAM: float = 0.5
const LORONG: float = 10.0
const LORONG_TINGGI: float = 3.8
## Relung pintu masuk di belakang pemain.
const MASUK_LEBAR: float = 1.5
const MASUK_DALAM: float = 1.5

## Bangsal: dari z -10.5 ke -34.5.
const DEPAN: float = -10.5
const BELAKANG: float = -34.5
const LEBAR: float = 6.5
const RUAS: float = 3.0
const DINDING: float = 4.4
const PUNCAK: float = 6.2
const PINTU_LEBAR: float = 1.5
const PINTU_TINGGI: float = 3.1
const PINTU_DALAM: float = 1.7

## Toples setinggi orang: [letak, jari-jari alas].
const TOPLES: Vector2 = Vector2(-2.5, -8.85)
const TOPLES_JARI: float = 0.54
## Rak kiri berhenti di sini supaya toples besar mendapat relung sendiri.
const RAK_KIRI: float = 7.9
const TANGGA: Vector2 = Vector2(2.42, -4.6)

const RANJANG_PANJANG: float = 2.05
const RANJANG_LEBAR: float = 1.0
const RANJANG_TINGGI: float = 0.62
const TIANG: float = 2.15
## [sisi, ruas ke-, tirai, geser keluar dari dinding, putar]. Tirai: "buka", "tutup",
## "robek", "seret", atau "terbalik" untuk ranjang yang terguling.
const RANJANG: Array = [
	[-1.0, 0, "buka", 0.0, 0.0], [-1.0, 1, "tutup", 0.0, 0.0], [-1.0, 2, "robek", 0.0, 0.03], [-1.0, 3, "seret", 0.05, -0.05],
	[-1.0, 4, "buka", 0.0, 0.0], [-1.0, 5, "tutup", 0.0, 0.0], [-1.0, 6, "terbalik", 0.45, 0.3],
	[1.0, 0, "tutup", 0.0, 0.0], [1.0, 1, "buka", 0.0, -0.02], [1.0, 2, "robek", 0.0, 0.0], [1.0, 3, "tutup", 0.0, 0.0],
	[1.0, 5, "robek", 0.12, 0.05], [1.0, 6, "buka", 0.0, 0.0],
]
## Perabot yang bisa dipijak atau menghalangi: [letak, ukuran, tinggi, putar].
const MEJA_PERAWAT: Array = [Vector2(5.35, -24.1), Vector2(0.72, 1.35), 0.92, 0.0]
const KURSI: Array = [Vector2(4.35, -24.75), Vector2(0.95, 0.5), 0.44, 0.5]
const LEMARI: Array = [Vector2(6.12, -22.9), Vector2(0.62, 0.95), 2.1, 0.0]
const PETI: Array = [Vector2(-2.95, -33.05), Vector2(1.45, 0.62), 0.74, 0.12]
const TUMPUKAN: Array = [Vector2(-5.85, -33.75), Vector2(1.1, 1.2), 1.1, 0.0]
const USUNGAN: Array = [Vector2(-5.1, -32.0), Vector2(2.0, 0.62), 0.5, 0.08]
## Meja kecil di samping ranjang.
const SAMPING: Array = [Vector2(-6.05, -13.85), Vector2(6.05, -16.15), Vector2(-6.05, -25.15), Vector2(6.05, -28.85), Vector2(6.05, -19.15)]
const SAMPING_UKURAN: Vector3 = Vector3(0.44, 0.62, 0.44)
const GEROBAK: Array = [Vector2(4.75, -33.3), Vector2(2.1, 1.05), 0.75, 0.06]

## Yang ditinggalkan orang lari di tengah aula: [jenis, letak, ukuran, tinggi, putar].
## Letaknya di luar jalur darah dan jalur jalan, supaya tidak pernah menutup jalan.
const TENGAH: Array = [
	["brankar", Vector2(2.75, -14.5), Vector2(1.9, 0.72), 0.66, 0.55],
	["meja", Vector2(-2.75, -17.0), Vector2(0.9, 0.62), 0.56, -0.45],
	["kursi_roda", Vector2(-2.15, -30.1), Vector2(0.72, 0.78), 0.95, 0.95],
]
## Tirai yang roboh bersama tiangnya. Rendah, jadi bisa dilangkahi.
const TIRAI_ROBOH: Vector2 = Vector2(2.6, -23.3)
## Bangku rebah yang masih menahan satu ujung rel tirai itu: [letak, ukuran, tinggi, putar].
const BANGKU: Array = [Vector2(1.62, -23.11), Vector2(0.42, 0.4), 0.46, -0.5]
## Lentera yang dijatuhkan orang lari, masih menyala di lantai.
const LENTERA_LANTAI: Vector2 = Vector2(-2.3, -26.2)

const MULAI: Vector3 = Vector3(0, 0, -2.4)
const MULAI_HADAP: float = 0.0
const KELUAR: Vector3 = Vector3(0, 0, -34.5)
const KELUAR_LEBAR: float = 3.0

const PERTEMUAN: Array = [
	{
		"pemicu": Rect2(-6.5, -21.5, 13.0, 7.5),
		"gelombang": [[["spesimen", Vector2(-4.9, -19.5)]], [["spesimen", Vector2(4.9, -13.5)], ["kuli", Vector2(4.9, -19.6)]]],
		"pagar": [[Vector2(0, -10.25), Vector2(5.2, 0.4)], [Vector2(0, -22.2), Vector2(13.0, 0.4)]],
	},
	{
		"pemicu": Rect2(-6.5, -31.0, 13.0, 7.0),
		"gelombang": [[["spesimen", Vector2(-4.9, -25.5)], ["spesimen", Vector2(4.9, -28.5)], ["kuli", Vector2(-3.0, -31.2)]]],
		"pagar": [[Vector2(0, -22.2), Vector2(13.0, 0.4)], [Vector2(0, -32.55), Vector2(13.0, 0.4)]],
	},
]
const BENDA: Array = [
	{"id": "toples_pecah", "letak": Vector3(-1.3, 0.9, -8.6)},
	{"id": "ranjang_kosong", "letak": Vector3(-4.2, 0.7, -24.0)},
	{"id": "catatan_perawat", "letak": Vector3(4.95, 1.0, -24.1)},
	{"id": "pintu_bangsal", "letak": Vector3(0.0, 1.1, -34.3)},
]
const TOKOH: Array = [{"id": "penggali", "letak": Vector3(-3.05, 0, -33.85), "hadap": PI + 0.35}]
## Dagingnya sendiri lewat sekali di sini: dari mana ia jatuh, lalu ke mana ia merangkak.
const PENAMPAKAN: Array = [Vector3(1.2, 0, -25.6), Vector3(0, 0, -34.2)]
const PANDANG: Array = [
	[Vector3(0.3, 1.9, -0.75), Vector3(-0.35, 1.4, -9.0)],
	[Vector3(0.6, 1.95, -9.6), Vector3(-0.2, 1.5, -26.0)],
	[Vector3(3.3, 2.1, -18.6), Vector3(-3.6, 0.9, -26.5)],
	[Vector3(1.5, 2.1, -26.6), Vector3(-1.2, 1.35, -34.5)],
]


static func tengah_ruas(i: int) -> float:
	return DEPAN - RUAS * (float(i) + 0.5)


## Letak ranjang di lantai: titik tengahnya, dan putarannya untuk Medan.kotak.
static func letak_ranjang(r: Array) -> Vector2:
	return Vector2(float(r[0]) * (LEBAR - 0.12 - RANJANG_PANJANG * 0.5 - float(r[3])), tengah_ruas(int(r[1])))


static func bangun() -> Medan:
	var m: Medan = Medan.new()
	# Lorong toples: rak menutup dinding dari lantai sampai langit-langit.
	m.kotak(Vector2(SELA + 1.0, -LORONG * 0.5 - 0.25), Vector2(2.0, LORONG + 0.5), -1.0, LANGIT)
	m.kotak(Vector2(-SELA - 1.0, -RAK_KIRI * 0.5), Vector2(2.0, RAK_KIRI), -1.0, LANGIT)
	m.kotak(Vector2(-SELA - RAK_DALAM - 1.0, -LORONG * 0.5 - 0.25), Vector2(2.0, LORONG + 0.5), -1.0, LANGIT)
	for s: float in [-1.0, 1.0]:
		m.kotak(Vector2(s * (MASUK_LEBAR + 1.5), 1.0), Vector2(3.0, 2.0), -1.0, LANGIT)
	m.kotak(Vector2(0, MASUK_DALAM + 0.5), Vector2(6, 1), -1.0, LANGIT)
	m.kotak(Vector2(0, 0.75), Vector2(3, 1.5), 3.0, LANGIT)
	m.kotak(Vector2(0, -LORONG * 0.5), Vector2(7, LORONG + 1.0), LORONG_TINGGI - 0.05, LANGIT)
	m.tambah(_segi(TOPLES, TOPLES_JARI + 0.06, 8), 0.0, LANGIT)
	m.kotak(TANGGA, Vector2(0.42, 0.5), 0.0, LANGIT)
	# Dinding bangsal.
	for s: float in [-1.0, 1.0]:
		m.kotak(Vector2(s * (LEBAR + 1.0), (DEPAN + BELAKANG) * 0.5), Vector2(2.0, 28.0), -1.0, LANGIT)
		m.kotak(Vector2(s * (SELA + 2.5), DEPAN + 0.25), Vector2(5.0, 0.5), -1.0, LANGIT)
		m.kotak(Vector2(s * (PINTU_LEBAR + 3.0), BELAKANG - 1.0), Vector2(6.0, 2.0), -1.0, LANGIT)
		m.kotak(Vector2(s * 6.05, (DEPAN + BELAKANG) * 0.5), Vector2(0.9, 24.0), DINDING + 0.35, LANGIT)
	m.kotak(Vector2(0, BELAKANG - PINTU_DALAM - 0.5), Vector2(5, 1), -1.0, LANGIT)
	m.kotak(Vector2(0, BELAKANG - PINTU_DALAM * 0.5), Vector2(3, PINTU_DALAM), PINTU_TINGGI, LANGIT)
	m.kotak(Vector2(0, (DEPAN + BELAKANG) * 0.5), Vector2(13, 25), PUNCAK - 0.25, LANGIT)
	# Ranjang. Kepala ranjang di dinding, jadi tirainya ikut menghalangi di sana.
	for r: Array in RANJANG:
		var p: Vector2 = letak_ranjang(r)
		var s: float = float(r[0])
		var putar: float = float(r[4])
		match String(r[2]):
			"terbalik":
				m.kotak(p, Vector2(RANJANG_PANJANG, 1.3), 0.0, 1.02, putar)
			"tutup":
				m.kotak(p, Vector2(RANJANG_PANJANG + 0.16, RANJANG_LEBAR + 0.24), 0.0, 5.0, putar)
			_:
				m.kotak(p, Vector2(RANJANG_PANJANG, RANJANG_LEBAR), 0.0, RANJANG_TINGGI, putar)
				m.kotak(Vector2(s * (LEBAR - 0.25), p.y), Vector2(0.5, 1.3), 0.0, 5.0)
	for p: Vector2 in SAMPING:
		m.kotak(p, Vector2(SAMPING_UKURAN.x, SAMPING_UKURAN.z), 0.0, SAMPING_UKURAN.y)
	for k: Array in [MEJA_PERAWAT, KURSI, LEMARI, PETI, TUMPUKAN, USUNGAN, GEROBAK, BANGKU]:
		m.kotak(k[0], k[1], 0.0, float(k[2]), float(k[3]))
	for k: Array in TENGAH:
		m.kotak(k[1], k[2], 0.0, float(k[3]), float(k[4]))
	# Tokohnya padat, supaya pemain tidak berjalan menembusnya. Baloknya diteruskan ke
	# atas, supaya kepalanya tidak bisa dipanjat.
	for t: Dictionary in TOKOH:
		m.tambah(_segi(Vector2(t["letak"].x, t["letak"].z), 0.3, 8), 0.0, LANGIT)
	return m


static func _segi(p: Vector2, r: float, sisi: int) -> PackedVector2Array:
	var t: PackedVector2Array = PackedVector2Array()
	for i: int in sisi:
		t.append(p + Vector2.from_angle(TAU * (float(i) + 0.5) / float(sisi)) * r)
	return t
