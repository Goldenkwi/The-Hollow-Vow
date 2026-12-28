extends RefCounted
## Denah dunia terbuka: rumah sakit dan sekolah bedah tiga tingkat, dengan halamannya yang membeku, menurut
## gambar pemilik proyek (build/review/1-referensi/dunia/sekolah/dari-lo/denah-sekolah.png).
## Semua tabrakan dan semua gambar mengambil letaknya dari berkas ini.
##
## Satuan meter, x ke timur, z ke selatan. Lantai bawah tanah di y 0, lantai tengah dan
## halaman di TENGAH, lantai atas di ATAS. Makam di utara lebih tinggi, dan halamannya
## berbukit: tinggi tanah di satu titik ditanyakan ke tanah().

const MedanBesar := preload("res://versi/3d-kota-bedah/scripts/dunia/medan_besar.gd")

const NAMA: String = "Sekolah Bedah"
const TENGAH: float = 4.4
const ATAS: float = 8.8
## Lantai bangunan-bangunan di halaman, tanah makam, dan lantai kapel di atasnya.
const LUAR_Y: float = TENGAH + 0.12
const MAKAM: float = TENGAH + 1.32
const KAPEL: float = MAKAM + 0.12
const LANGIT: float = 4.0
## Atap: tinggi tepinya dan puncaknya.
const TERITIS: float = 12.8
const BUBUNGAN: float = 20.0

const MULAI: Vector3 = Vector3(-9.9, 0.0, 7.4)
const MULAI_HADAP: float = 0.0

## Ruangan menurut lantainya. nama ditulis di layar saat pertama kali dimasuki.
const RUANG: Dictionary = {
	"mayat": {"nama": "Tempat Mayat", "kotak": Rect2(-17.7, -3.0, 15.7, 13.7), "y": 0.0},
	"bahan": {"nama": "Taruh Bahan", "kotak": Rect2(-1.4, -3.0, 15.2, 13.7), "y": 0.0},
	"corong": {"nama": "", "kotak": Rect2(-21.7, 2.0, 3.4, 4.0), "y": 0.0},
	"tangga_bawah": {"nama": "", "kotak": Rect2(14.2, 0.6, 3.5, 10.1), "y": 0.0},
	"lobi": {"nama": "Lobi", "kotak": Rect2(-5.7, -2.7, 15.4, 13.4), "y": TENGAH},
	"belajar": {"nama": "Ruang Belajar", "kotak": Rect2(-17.7, 1.3, 11.4, 9.4), "y": TENGAH},
	"pembelajaran": {"nama": "Tempat Pembelajaran", "kotak": Rect2(-17.7, -10.7, 11.4, 11.4), "y": TENGAH},
	"lab": {"nama": "Laboratorium", "kotak": Rect2(-5.7, -10.7, 15.4, 7.4), "y": TENGAH},
	"kakus": {"nama": "Kakus Murid", "kotak": Rect2(10.3, -10.7, 7.4, 5.4), "y": TENGAH},
	"tangga": {"nama": "", "kotak": Rect2(10.3, -4.7, 7.4, 12.0), "y": TENGAH},
	"aula": {"nama": "Aula", "kotak": Rect2(-17.7, -0.7, 27.4, 11.4), "y": ATAS},
	"dosen": {"nama": "Ruang Dosen", "kotak": Rect2(-7.7, -10.7, 17.4, 9.4), "y": ATAS},
	"arsip": {"nama": "Arsip Hukuman", "kotak": Rect2(-17.7, -10.7, 9.4, 9.4), "y": ATAS},
	"kakus_atas": {"nama": "Kakus Guru", "kotak": Rect2(10.3, -10.7, 7.4, 5.4), "y": ATAS},
	"tangga_atas": {"nama": "", "kotak": Rect2(10.3, -4.7, 7.4, 15.4), "y": ATAS},
	"bangsal": {"nama": "Bangsal Pasien", "kotak": Rect2(26.6, -7.0, 16.4, 9.2), "y": LUAR_Y},
	"cuci": {"nama": "Rumah Cuci", "kotak": Rect2(-42.0, -11.2, 8.4, 6.4), "y": LUAR_Y},
	"gubuk": {"nama": "Gubuk Penggali", "kotak": Rect2(-31.0, 38.4, 6.4, 5.0), "y": LUAR_Y},
	"es": {"nama": "Rumah Es", "kotak": Rect2(23.4, 7.0, 7.2, 7.2), "y": LUAR_Y, "jari": 3.6},
	"tangga_kripta": {"nama": "", "kotak": Rect2(2.7, -36.0, 2.8, 11.0), "y": 0.0},
	"kapel": {"nama": "Kapel Suster", "kotak": Rect2(-6.4, -36.4, 12.8, 14.2), "y": KAPEL},
	"kripta": {"nama": "Kripta", "kotak": Rect2(-6.0, -36.0, 8.1, 12.0), "y": 0.0},
	"lorong_a": {"nama": "Lorong Tulang", "kotak": Rect2(-4.6, -23.4, 3.0, 8.0), "y": 0.0},
	"tulang": {"nama": "Rumah Tulang", "kotak": Rect2(-6.4, -14.8, 10.4, 6.6), "y": 0.0},
	"lorong_b": {"nama": "", "kotak": Rect2(0.6, -7.6, 2.8, 4.0), "y": 0.0},
	"kota": {"nama": "", "kotak": KOTA, "y": TENGAH},
}
## Tempat bernama di halaman, ditulis di layar saat pertama kali didatangi.
const DAERAH: Dictionary = {
	"selasar": ["Selasar", Rect2(18.3, -4.6, 7.8, 4.4)],
	"depan": ["Halaman Depan", Rect2(-14.0, 11.0, 32.0, 13.6)],
	"jalan_gerbang": ["Jalan Gerbang", Rect2(-5.5, 26.0, 16.0, 22.0)],
	"liang": ["Liang Sisa", Rect2(-38.0, 22.0, 17.0, 13.0)],
	"bukit": ["Bukit Gantungan", Rect2(18.4, 23.0, 20.0, 19.0)],
	"kandang": ["Kandang Kereta", Rect2(18.4, 42.4, 11.4, 5.6)],
	"jemuran": ["Halaman Jemuran", Rect2(-44.0, -3.0, 16.0, 17.0)],
	"antrean": ["Antrean Kubur", Rect2(-45.0, -38.0, 16.6, 23.5)],
	"makam": ["Makam", Rect2(-27.6, -38.0, 50.0, 23.5)],
	"guru": ["Makam Para Guru", Rect2(24.0, -38.0, 21.0, 23.5)],
	"kolam": ["Kolam Beku", Rect2(32.0, 4.0, 13.0, 14.4)],
}
const HALAMAN: Rect2 = Rect2(-45.0, -38.0, 90.0, 86.0)
const TEMBOK_TINGGI: float = 4.6
## Dinding dan atap yang tidak boleh dipanjat diteruskan ke atas, tanpa terlihat, sampai
## setinggi ini. Loncat lalu memanjat sampai ke 4,6 m, dan ke 7 m dengan kaki yang meloncat dua
## kali, jadi atap gudang saja cukup untuk naik ke atap sekolah dan keluar lewat tembok.
const TAK_TERPANJAT: float = 60.0

## [sumbu, letak, dari, sampai, y bawah, tinggi, tebal, lubang]. Sumbu x berarti dindingnya
## membujur timur-barat di z = letak. Lubang: [tengah, lebar, tinggi, nama pintu atau ""].
const DINDING: Array = [
	["z", -1.7, -3.0, 10.7, 0.0, LANGIT, 0.6, [[7.0, 2.0, 2.7, "bahan"]]],
	["z", 14.0, -3.0, 7.3, 0.0, LANGIT, 0.4, []],
	["z", -6.0, -10.7, 10.7, TENGAH, LANGIT, 0.6, [[6.0, 2.0, 2.7, "belajar"]]],
	["x", -3.0, -5.7, 9.7, TENGAH, LANGIT, 0.6, [[2.0, 2.0, 2.7, "lab"]]],
	["z", 10.0, -10.7, 10.7, TENGAH, LANGIT, 0.6, [[-0.9, 2.6, 3.0, ""]]],
	["x", 1.0, -17.7, -6.3, TENGAH, LANGIT, 0.6, [[-12.0, 2.0, 2.7, "pembelajaran"]]],
	["x", -5.0, 10.3, 17.7, TENGAH, LANGIT, 0.6, [[14.0, 1.6, 2.5, "kakus"]]],
	["x", -1.0, -17.7, 9.7, ATAS, 9.0, 0.6, [[-11.4, 1.3, 2.5, "arsip_aula"]]],
	["z", 10.0, -10.7, 10.7, ATAS, 9.0, 0.6, [[-3.4, 1.6, 2.6, "dosen"], [9.0, 2.4, 3.0, "aula"]]],
	["z", -8.0, -10.7, -1.3, ATAS, 9.0, 0.6, [[-3.2, 1.2, 2.4, "arsip_dosen"]]],
	["x", -5.0, 10.3, 17.7, ATAS, 9.0, 0.6, [[15.9, 1.6, 2.5, "kakus_atas"]]],
	# Bangsal pasien, rumah cuci, dan gubuk penggali.
	["z", 26.3, -7.6, 2.8, LUAR_Y, 4.4, 0.6, [[-2.4, 1.8, 2.7, "bangsal"]]], ["z", 43.3, -7.6, 2.8, LUAR_Y, 4.4, 0.6, []],
	["x", -7.3, 26.6, 43.0, LUAR_Y, 4.4, 0.6, []], ["x", 2.5, 26.6, 43.0, LUAR_Y, 4.4, 0.6, [[31.0, 1.8, 2.6, "bangsal_selatan"]]],
	["x", -4.5, -42.6, -33.0, LUAR_Y, 3.6, 0.6, [[-36.0, 1.8, 2.6, "cuci"]]], ["x", -11.5, -42.6, -33.0, LUAR_Y, 3.6, 0.6, []],
	["z", -42.3, -11.2, -4.8, LUAR_Y, 3.6, 0.6, []], ["z", -33.3, -11.2, -4.8, LUAR_Y, 3.6, 0.6, []],
	["x", 38.1, -31.6, -24.0, LUAR_Y, 3.0, 0.6, [[-26.6, 1.4, 2.4, "gubuk"]]], ["x", 43.7, -31.6, -24.0, LUAR_Y, 3.0, 0.6, []],
	["z", -31.3, 38.4, 43.4, LUAR_Y, 3.0, 0.6, []], ["z", -24.3, 38.4, 43.4, LUAR_Y, 3.0, 0.6, []],
	["z", 23.1, 9.6, 11.6, LUAR_Y, 3.4, 0.6, [[10.6, 1.4, 2.4, "es"]]],
	# Kripta sampai Lorong Tulang.
	["z", 2.4, -36.0, -24.0, 0.0, LANGIT, 0.6, [[-34.4, 1.8, 2.6, "kripta"]]], ["x", -23.7, -6.0, 2.1, 0.0, LANGIT, 0.6, [[-3.1, 1.8, 2.6, ""]]],
	["x", -15.1, -6.4, 4.0, 0.0, LANGIT, 0.6, [[-3.1, 1.8, 2.6, ""]]], ["x", -7.9, -6.4, 4.0, 0.0, LANGIT, 0.6, [[2.0, 1.8, 2.6, ""]]],
	["x", -3.3, 0.6, 3.4, 0.0, LANGIT, 0.6, [[2.0, 1.8, 2.6, "lorong"]]],
]
## Sekolahnya dilihat dari atas, sampai sisi luar dindingnya.
const GEDUNG: Rect2 = Rect2(-18.3, -11.3, 36.6, 22.6)
## Dinding luar gedung, dari halaman sampai teritis.
const LUAR: Array = [
	["x", 11.0, -18.3, 18.3, TENGAH, TERITIS - TENGAH, 0.6, [[2.0, 3.0, 3.2, "depan"]]],
	# Dinding utara berlubang jendela arsip, jadi barisnya dipecah di kiri, kanan, bawah, dan atasnya.
	["x", -11.0, -18.3, -12.15, TENGAH, TERITIS - TENGAH, 0.6, []], ["x", -11.0, -10.65, 18.3, TENGAH, TERITIS - TENGAH, 0.6, []],
	["x", -11.0, -12.15, -10.65, TENGAH, ATAS + 0.75 - TENGAH, 0.6, []], ["x", -11.0, -12.15, -10.65, ATAS + 2.75, TERITIS - ATAS - 2.75, 0.6, []],
	["z", -18.0, -10.7, 10.7, TENGAH, TERITIS - TENGAH, 0.6, []],
	["z", 18.0, -10.7, 10.7, TENGAH, TERITIS - TENGAH, 0.6, [[-2.4, 1.8, 2.7, "selasar"]]],
]
## Jendela arsip di dinding utara: x dan y sudut bawahnya, lalu lebar dan tingginya. Sebelum
## Kepala Ahli Bedah jatuh, hanya lewat sini orang bisa masuk.
const JENDELA_ARSIP: Rect2 = Rect2(-12.15, ATAS + 0.75, 1.5, 2.0)
## Perancah tukang atap di gang utara: tumpukan batu, lalu papan di atas tiang. Isinya petak,
## tinggi atasnya, dan tebalnya.
const PERANCAH: Array = [[Rect2(-11.2, -13.0, 1.65, 1.7), TENGAH + 1.8, 1.8], [Rect2(-13.3, -13.0, 2.1, 1.7), TENGAH + 3.6, 0.16]]
const PEMISAH_TANGGA: Rect2 = Rect2(13.8, 0.6, 0.4, 6.7)
const ANAK: int = 20
const ANAK_NAIK: float = 0.22
const ANAK_DALAM: float = 0.335
const TANGGA_Z: float = 0.6
const TURUN_X: Vector2 = Vector2(14.2, 17.7)
const NAIK_X: Vector2 = Vector2(10.3, 13.8)

## Liang tempat sisa pembedahan dibuang: petaknya, lalu tinggi dasarnya.
const LUBANG: Rect2 = Rect2(-35.0, 24.0, 11.0, 8.0)
const LUBANG_Y: float = 3.2
## Corong mayat di sisi barat gedung. Dari halaman jatuh ke ruang bawah tanah.
const CORONG: Rect2 = Rect2(-21.7, 2.0, 3.4, 4.0)
const GERBANG: Vector2 = Vector2(2.0, 48.0)
const GERBANG_LEBAR: float = 4.4
## Kota di luar gerbang: satu jalan kecil. Rumahnya tertutup semua: [petak, tinggi dindingnya].
const KOTA: Rect2 = Rect2(-10.0, 49.0, 24.0, 35.0)
const KOTA_RUMAH: Array = [
	[Rect2(-8.0, 49.3, 6.8, 7.5), 5.0], [Rect2(-9.6, 57.2, 6.6, 8.6), 4.4], [Rect2(-8.0, 66.2, 7.0, 7.8), 5.6], [Rect2(-7.4, 74.4, 6.8, 9.6), 4.8],
	[Rect2(5.4, 49.3, 7.0, 6.5), 4.6], [Rect2(5.0, 56.2, 7.4, 8.0), 5.4], [Rect2(6.8, 64.6, 7.0, 8.2), 4.4], [Rect2(5.2, 73.2, 7.2, 10.8), 5.2],
]
## Berjalan sejauh ini berarti pulang. Jendela di rumah ketiga ditutup saat pemain mendekat.
const KOTA_UJUNG: float = 78.0
const KOTA_JENDELA: Vector3 = Vector3(-1.0, TENGAH + 3.3, 70.0)

## Makam dan kapel berdiri di atas teras. Tangganya masuk ke dalam tepinya di tiga tempat.
const TERAS_Z: float = -14.5
const TANGGA_TERAS: Array[float] = [-37.0, -14.0, 23.0]
const ANAK_TERAS: int = 6
## Bukit salju: [pusat, jari-jari puncak, jari-jari kaki, tinggi]. Bisa didaki dari mana saja,
## dan gunanya menutup pandangan supaya yang di baliknya baru terlihat saat didekati.
const BUKIT: Array = [
	[Vector2(28.0, 33.4), 5.6, 11.0, 1.7], [Vector2(-13.5, 36.0), 1.4, 7.5, 1.9], [Vector2(-28.6, 17.6), 1.0, 6.4, 1.8], [Vector2(15.6, -28.6), 1.2, 7.4, 1.7],
]
## Tangga turun ke kripta, dimulai dari lantai kapel.
const TURUN_KRIPTA: Rect2 = Rect2(2.7, -32.83, 2.8, 7.83)
const ANAK_KRIPTA: int = 27
## Tanah yang digali. Selebihnya padat.
const GALIAN: Array[Rect2] = [
	Rect2(-17.7, -3.0, 35.4, 13.7), Rect2(-21.7, 2.0, 3.4, 4.0), Rect2(-18.3, 2.6, 0.6, 2.8), Rect2(-35.0, 24.0, 11.0, 8.0),
	Rect2(2.7, -36.0, 2.8, 11.0), Rect2(2.1, -35.3, 0.6, 1.8), Rect2(-6.0, -36.0, 8.1, 12.0), Rect2(-4.0, -24.0, 1.8, 0.6), Rect2(-4.6, -23.4, 3.0, 8.0),
	Rect2(-4.0, -15.4, 1.8, 0.6), Rect2(-6.4, -14.8, 10.4, 6.6), Rect2(1.1, -8.2, 1.8, 0.6), Rect2(0.6, -7.6, 2.8, 4.0), Rect2(1.1, -3.6, 1.8, 0.6),
]
## Ruang bawah tanah yang masih bertutup tanah.
const BERTUTUP: Array[Rect2] = [
	Rect2(2.7, -36.0, 2.8, 3.17), Rect2(2.1, -35.3, 0.6, 1.8), Rect2(-6.0, -36.0, 8.1, 12.0), Rect2(-4.0, -24.0, 1.8, 0.6), Rect2(-4.6, -23.4, 3.0, 8.0),
	Rect2(-4.0, -15.4, 1.8, 0.6), Rect2(-6.4, -14.8, 10.4, 6.6), Rect2(1.1, -8.2, 1.8, 0.6), Rect2(0.6, -7.6, 2.8, 4.0), Rect2(1.1, -3.6, 1.8, 0.6),
]
## Dinding runtuh: [dari, sampai, tebal, tinggi di awal, tinggi di akhir].
const RERUNTUHAN: Array = [
	# Dinding kapel.
	[Vector2(-6.7, -37.4), Vector2(-6.7, -31.0), 0.6, 7.4, 6.2], [Vector2(-6.7, -31.0), Vector2(-6.7, -27.4), 0.6, 3.4, 2.2], [Vector2(-6.7, -27.4), Vector2(-6.7, -22.2), 0.6, 4.4, 5.8],
	[Vector2(6.7, -37.4), Vector2(6.7, -30.4), 0.6, 6.6, 4.8], [Vector2(6.7, -30.4), Vector2(6.7, -25.6), 0.6, 2.4, 1.2], [Vector2(6.7, -25.6), Vector2(6.7, -22.2), 0.6, 2.6, 4.6],
	[Vector2(-7.0, -21.9), Vector2(-1.5, -21.9), 0.6, 5.6, 8.2], [Vector2(1.5, -21.9), Vector2(7.0, -21.9), 0.6, 7.6, 4.4],
	# Tembok dalam yang memecah halaman.
	[Vector2(-13.0, 25.0), Vector2(-0.8, 25.0), 0.7, 1.6, 3.7], [Vector2(4.8, 25.0), Vector2(17.4, 25.0), 0.7, 3.7, 1.3],
	[Vector2(-30.5, -14.5), Vector2(-30.5, -4.4), 0.6, 3.0, 1.5], [Vector2(22.4, 19.6), Vector2(34.0, 19.6), 0.6, 2.8, 1.2],
	[Vector2(23.7, -38.0), Vector2(23.7, -27.4), 0.6, 3.0, 2.2], [Vector2(23.7, -23.0), Vector2(23.7, -18.4), 0.6, 2.4, 1.6],
	[Vector2(-28.0, -38.0), Vector2(-28.0, -29.0), 0.6, 2.8, 2.0], [Vector2(-28.0, -24.6), Vector2(-28.0, -14.6), 0.6, 2.2, 1.4],
]
## Gapura di tengah tembok dalam, membingkai pintu depan dari arah gerbang.
const GAPURA: Vector2 = Vector2(2.0, 25.0)
const SELASAR: Rect2 = Rect2(18.3, -4.4, 7.7, 4.0)
const TIANG_SELASAR: Array[float] = [19.2, 21.0, 22.9, 24.8]
const KANDANG: Rect2 = Rect2(18.6, 43.0, 11.0, 4.9)
const MENARA: Vector2 = Vector2(-9.6, -34.2)

## kunci: nama kunci yang dibutuhkan, kosong bila terbuka sendiri saat didekati. "surat": disegel
## sampai cukup surat keberatan. "bos": baru terbuka sesudah Kepala Ahli Bedah jatuh.
## daun: banyak daun pintunya. sisi: arah tempat palangnya, untuk pintu yang "palang": hanya
## bisa dibuka dari sana, lalu jadi jalan pintas.
const PINTU: Dictionary = {
	"bahan": {"kunci": "mayat", "daun": 2, "ke": "Taruh Bahan"},
	"belajar": {"kunci": "", "daun": 2, "ke": "Ruang Belajar"},
	"pembelajaran": {"kunci": "", "daun": 2, "ke": "Tempat Pembelajaran"},
	"lab": {"kunci": "lab", "daun": 2, "ke": "Laboratorium"},
	"kakus": {"kunci": "", "daun": 1, "ke": "Kakus"},
	"depan": {"kunci": "depan", "daun": 2, "ke": "Halaman"},
	"aula": {"kunci": "surat", "daun": 2, "ke": "Aula"},
	"dosen": {"kunci": "dosen", "daun": 1, "ke": "Ruang Dosen"},
	"kakus_atas": {"kunci": "", "daun": 1, "ke": "Kakus"},
	"gerbang": {"kunci": "gerbang", "daun": 2, "ke": "Kota"},
	"bangsal": {"kunci": "", "daun": 2, "ke": "Bangsal Pasien"},
	"bangsal_selatan": {"kunci": "", "daun": 2, "ke": "Kolam Beku"},
	"cuci": {"kunci": "", "daun": 2, "ke": "Rumah Cuci"},
	"gubuk": {"kunci": "", "daun": 1, "ke": "Gubuk Penggali"},
	"es": {"kunci": "", "daun": 1, "ke": "Rumah Es"},
	"kripta": {"kunci": "", "daun": 2, "ke": "Kripta"},
	"selasar": {"kunci": "palang", "daun": 2, "ke": "Sekolah dan Selasar", "sisi": Vector2(1, 0)},
	"lorong": {"kunci": "palang", "daun": 2, "ke": "Taruh Bahan dan Lorong Tulang", "sisi": Vector2(0, -1)},
	"arsip_dosen": {"kunci": "palang", "daun": 1, "ke": "Arsip dan Ruang Dosen", "sisi": Vector2(-1, 0)},
	"arsip_aula": {"kunci": "bos", "daun": 1, "ke": "Arsip dan Aula"},
}
## Warna pita tiap kunci sama dengan warna pita di gembok dan di papan kunci. "letak" tidak
## ada berarti kuncinya dijatuhkan musuh. "syarat": baru bisa diambil sesudah itu terpenuhi.
const KUNCI: Dictionary = {
	"mayat": {"nama": "Kunci Kamar Mayat", "letak": Vector3(-9.9, 1.12, 3.15), "warna": Color("8fa6b8"), "singkat": "Mayat"},
	"lab": {"nama": "Kunci Laboratorium", "letak": Vector3(-6.55, TENGAH + 1.28, -8.6), "syarat": "laci:4", "warna": Color("6fae52"), "singkat": "Lab"},
	"depan": {"nama": "Kunci Pintu Depan", "letak": Vector3(2.0, 5.42, -9.6), "warna": Color("c8a23c"), "singkat": "Depan"},
	"dosen": {"nama": "Kunci Ruang Dosen", "letak": Vector3(16.4, 5.3, -9.9), "warna": Color("8a5ab0"), "singkat": "Dosen"},
	"gerbang": {"nama": "Kunci Gerbang", "warna": Color("e6e0cc"), "singkat": "Gerbang"},
}
## Surat keberatan atas ujian terakhir. Dua membatalkannya dan membuka Aula, dalam urutan
## apa pun. Ketiganya membuka akhir yang lain. Isinya ada di kata.gd.
const SURAT: Dictionary = {
	"kesaksian": {"nama": "Surat Kesaksian", "warna": Color("8fc4d8")},
	"kuitansi": {"nama": "Kuitansi", "warna": Color("d8b25c")},
	"putusan": {"nama": "Surat Putusan", "warna": Color("b8323a")},
}
## Tiga cincin kata di peti bukti: banyak pilihannya, yang tampil mula-mula, dan yang benar.
## Kata yang benar tertulis di tiga potong papan dakwaan di halaman.
const CINCIN_BANYAK: int = 3
const CINCIN_AWAL: Array[int] = [1, 0, 1]
const CINCIN_BENAR: Array[int] = [2, 1, 2]

## Tempat berkumpulnya musuh. kotak: batas mereka mengejar. isi: [jenis, letak, hadap].
## syarat "pedang": tidak bangun sebelum pemain punya senjata. bos: datang saat pemain masuk.
## luar: berdiri di tanah halaman, jadi tingginya mengikuti bukit. kecil: bos kecil yang sudah
## ada di sana dan sedang bekerja; jalan keluarnya baru tertutup saat ia sadar. usai: sesudah
## syarat ini terpenuhi penghuninya berhenti bekerja dan pergi.
const WILAYAH: Array = [
	{"id": "bahan", "kotak": Rect2(-1.4, -3.0, 15.2, 13.7), "y": 0.0, "tingkat": 0, "syarat": "pedang", "isi": [["spesimen", Vector2(9.6, 9.0), 0.5]]},
	{"id": "belajar", "kotak": Rect2(-17.7, 1.3, 11.4, 9.4), "y": TENGAH, "tingkat": 1, "usai": "bos:aula", "isi": [["kulit", Vector2(-13.6, 4.7), -1.2], ["spesimen", Vector2(-15.2, 9.0), PI]]},
	{"id": "pembelajaran", "kotak": Rect2(-17.7, -10.7, 11.4, 11.4), "y": TENGAH, "tingkat": 2, "usai": "bos:aula", "isi": [["ahli", Vector2(-12.6, -6.65), PI]]},
	{"id": "kakus", "kotak": Rect2(10.3, -10.7, 7.4, 5.4), "y": TENGAH, "tingkat": 1, "usai": "bos:aula", "isi": [["penggerogot", Vector2(12.4, -8.6), 2.6]]},
	{"id": "lab", "kotak": Rect2(-5.7, -10.7, 15.4, 7.4), "y": TENGAH, "tingkat": 2, "isi": [["kuli", Vector2(6.4, -7.6), 0.35], ["suster", Vector2(-2.35, -6.4), -PI * 0.5]]},
	{"id": "jemuran", "kotak": Rect2(-44.0, -3.6, 20.0, 22.0), "y": TENGAH, "luar": true, "tingkat": 2, "isi": [["penggerogot", Vector2(-33.6, 6.0), -1.4], ["penggerogot", Vector2(-38.4, 9.4), -2.0]]},
	{"id": "lubang", "kotak": Rect2(-42.0, 20.0, 27.0, 17.0), "y": TENGAH, "luar": true, "tingkat": 3, "isi": [["penarik", Vector2(-19.7, 30.5), -2.27], ["bengkak", Vector2(-27.6, 34.6), -1.0]]},
	{"id": "gantungan", "kotak": Rect2(17.0, 20.4, 26.0, 21.6), "y": TENGAH, "luar": true, "tingkat": 3, "isi": [["manusia_luka", Vector2(28.0, 28.4), 1.4], ["spesimen", Vector2(35.0, 30.5), 1.2]]},
	{"id": "makam", "kotak": Rect2(-27.4, -36.0, 50.6, 21.4), "y": MAKAM, "luar": true, "tingkat": 3, "isi": [["penjaga", Vector2(3.6, -18.9), PI * 0.5], ["penarik", Vector2(-10.6, -22.9), -PI * 0.5]]},
	{"id": "cuci", "kotak": Rect2(-42.0, -11.2, 8.4, 6.4), "y": LUAR_Y, "tingkat": 2, "isi": [["kulit", Vector2(-37.6, -7.6), -2.8]]},
	{"id": "bangsal", "kotak": Rect2(26.6, -7.0, 16.4, 9.2), "y": LUAR_Y, "tingkat": 2, "isi": [["suster", Vector2(38.2, -4.0), 0.0], ["spesimen", Vector2(30.7, -4.05), 0.0]]},
	{"id": "antrean", "kotak": Rect2(-45.0, -37.6, 16.6, 22.6), "y": MAKAM, "luar": true, "tingkat": 3, "isi": [["bengkak", Vector2(-36.6, -28.2), PI], ["spesimen", Vector2(-33.3, -21.6), 0.62]]},
	{"id": "guru", "kotak": Rect2(24.2, -37.4, 20.4, 22.0), "y": MAKAM, "luar": true, "tingkat": 3, "isi": [["manusia_luka", Vector2(34.0, -28.6), PI]]},
	{"id": "kripta", "kotak": Rect2(-6.0, -36.0, 8.1, 12.0), "y": 0.0, "tingkat": 3, "isi": [["penjaga", Vector2(-2.0, -24.88), 0.0]]},
	{"id": "tulang", "kotak": Rect2(-6.4, -14.8, 10.4, 6.6), "y": 0.0, "tingkat": 3, "kecil": true, "pagar": [[Vector2(-3.1, -15.1), Vector2(1.8, 0.3)], [Vector2(2.0, -7.9), Vector2(1.8, 0.3)]], "pagar_tinggi": 3.9, "isi": [["juru_susun", Vector2(2.2, -12.4), -PI * 0.5]]},
	{"id": "dosen", "kotak": Rect2(-7.7, -10.7, 17.4, 9.4), "y": ATAS, "tingkat": 4, "isi": [["ahli", Vector2(3.6, -4.8), -PI * 0.5], ["suster", Vector2(5.62, -4.6), PI * 0.5]]},
	{"id": "aula", "kotak": Rect2(-17.7, -0.7, 27.4, 11.4), "y": ATAS, "tingkat": 4, "bos": true, "pemicu": Rect2(-17.0, -0.7, 22.5, 11.4), "pagar": [[Vector2(9.55, 9.0), Vector2(0.3, 2.6)]], "isi": [["kepala_ahli", Vector2(-9.0, 5.0), -PI * 0.5]]},
	{"id": "gerbang", "kotak": Rect2(-13.0, 26.0, 30.0, 21.4), "y": TENGAH, "tingkat": 5, "bos": true, "syarat": "gerbang", "pemicu": Rect2(-13.0, 34.0, 30.0, 13.4), "isi": [["daging", Vector2(2.0, 47.0), 0.0]]},
]

## Yang dikerjakan tiap monster sebelum tahu ada pemain, urutannya sama dengan "isi" di
## WILAYAH: [gerak, letak, hadap, lama (tick), gerak saat berjalan ke sana]. Gerak dan
## bendanya ada di view/dunia/kegiatan.gd. Letak yang pertama sama dengan letaknya di "isi".
const KERJA: Dictionary = {
	"bahan": [[["jahit", Vector2(9.6, 9.0), 0.5, 0]]],
	"belajar": [[["gantung", Vector2(-13.6, 4.7), -1.2, 0]], [["baca", Vector2(-15.2, 9.0), PI, 700], ["cari", Vector2(-16.7, 6.7), PI * 0.5, 420]]],
	"pembelajaran": [[["bedah", Vector2(-12.6, -6.65), PI, 760], ["ajar", Vector2(-11.3, -6.75), PI, 420]]],
	"kakus": [[["gerogot", Vector2(12.4, -8.6), 2.6, 0]]],
	"lab": [
		[["periksa", Vector2(6.4, -7.6), 0.35, 420], ["", Vector2(6.4, -5.3), 0.0, 1], ["periksa", Vector2(4.6, -5.3), 0.0, 420], ["periksa", Vector2(0.15, -6.2), PI * 0.5, 420], ["", Vector2(1.4, -5.2), -PI * 0.5, 1], ["", Vector2(6.4, -5.3), 0.0, 1]],
		[["rawat", Vector2(-2.35, -6.4), -PI * 0.5, 520], ["doa", Vector2(-3.7, -8.7), 0.4, 520]],
	],
	"jemuran": [[["gerogot", Vector2(-33.6, 6.0), -1.4, 0]], [["gerogot", Vector2(-38.4, 9.4), -2.0, 620], ["endus", Vector2(-36.9, 6.1), -0.4, 200], ["endus", Vector2(-40.4, 9.0), 1.2, 200]]],
	"lubang": [[["angkut", Vector2(-19.7, 30.5), -2.27, 150], ["buang", Vector2(-23.1, 31.5), PI * 0.5, 230, "seret"]], [["minum", Vector2(-27.6, 34.6), -1.0, 0]]],
	"gantungan": [[["cabut", Vector2(28.0, 28.4), 1.4, 0]], [["jahit", Vector2(35.0, 30.5), 1.2, 0]]],
	# Petinya didorong ke barat, dikitari, lalu didorong balik dari sisi seberangnya.
	"makam": [[["jaga", Vector2(3.6, -18.9), PI * 0.5, 300], ["jaga", Vector2(-9.6, -18.9), PI * 0.5, 200, "dorong_peti"], ["", Vector2(-9.9, -20.3), 0.0, 1], ["", Vector2(-13.4, -20.2), 0.0, 1],
			["jaga", Vector2(-13.44, -18.9), -PI * 0.5, 240], ["jaga", Vector2(-0.24, -18.9), -PI * 0.5, 200, "dorong_peti"], ["", Vector2(0.0, -17.7), 0.0, 1], ["", Vector2(3.5, -17.7), 0.0, 1]],
		[["angkut", Vector2(-10.6, -22.9), -PI * 0.5, 150], ["buang", Vector2(-19.0, -22.7), PI * 0.5, 230, "seret"]]],
	"cuci": [[["gantung", Vector2(-37.6, -7.6), -2.8, 0]]],
	"bangsal": [
		[["rawat", Vector2(38.2, -4.0), 0.0, 330], ["rawat", Vector2(35.7, -4.0), 0.0, 330], ["rawat", Vector2(33.2, -4.0), 0.0, 330], ["rawat", Vector2(36.1, -0.75), PI, 330], ["doa", Vector2(38.6, -0.75), PI, 460], ["", Vector2(38.4, -1.3), 0.0, 1]],
		[["cari", Vector2(30.7, -4.05), 0.0, 520], ["jahit", Vector2(30.4, -2.0), -0.7, 900], ["cari", Vector2(28.2, -0.75), PI, 520], ["", Vector2(30.4, -2.0), 0.0, 1]],
	],
	"antrean": [[["minum", Vector2(-36.6, -28.2), PI, 0]], [["cari", Vector2(-33.3, -21.6), 0.62, 520], ["jahit", Vector2(-31.6, -21.4), 2.2, 800]]],
	"guru": [[["cabut", Vector2(34.0, -28.6), PI, 0]]],
	"kripta": [[["jaga", Vector2(-2.0, -24.88), 0.0, 300], ["jaga", Vector2(-2.0, -30.0), 0.0, 200, "dorong_peti"], ["", Vector2(-2.92, -31.7), 0.0, 1], ["", Vector2(-2.92, -33.7), 0.0, 1],
		["jaga", Vector2(-2.0, -33.84), PI, 240], ["jaga", Vector2(-2.0, -28.72), PI, 200, "dorong_peti"], ["", Vector2(-2.92, -26.3), 0.0, 1], ["", Vector2(-2.92, -25.0), 0.0, 1]]],
	"tulang": [[["susun", Vector2(2.2, -12.4), -PI * 0.5, 0]]],
	"dosen": [[["bedah", Vector2(3.6, -4.8), -PI * 0.5, 0]], [["rawat", Vector2(5.62, -4.6), PI * 0.5, 560], ["", Vector2(5.4, -6.6), 0.4, 1], ["doa", Vector2(1.9, -6.2), 0.9, 420], ["", Vector2(5.4, -6.6), 0.4, 1]]],
}
## Kecepatan berjalan selama bekerja (m per detik).
const KERJA_LAJU: Dictionary = {"penarik": 0.75, "penjaga": 0.6, "suster": 0.85, "penggerogot": 0.9}
## Yang indranya lain dari biasa, lihat "indra" di musuh.gd. Kulit Kosong berpura-pura jadi
## kulit yang digantung sampai didekati. Si Bengkak tidak peduli selama tidak diganggu.
const INDRA: Dictionary = {
	"kulit": [0.0, 0.0, 2.5, 3.0], "bengkak": [2.6, 50.0, 1.7, 2.6], "penjaga": [5.5, 55.0, 2.6, 6.0],
	"ahli": [5.4, 60.0, 2.8, 7.0], "penggerogot": [5.0, 45.0, 2.8, 7.0], "suster": [6.0, 55.0, 2.8, 9.0], "juru_susun": [5.0, 60.0, 2.4, 7.0],
}
## Tempat Juru Susun Tulang mengambil lengan baru, di depan dinding-dinding tulang.
const RAK_TULANG: Array[Vector2] = [Vector2(-5.7, -10.8), Vector2(3.2, -9.7), Vector2(0.3, -14.1)]

## Tokoh yang bisa diajak bicara.
const TOKOH: Array = [
	{"id": "juru_bendera", "letak": Vector3(6.8, 0.0, -1.7), "hadap": PI, "syarat": "!bos:aula"},
	# Sesudah Kepala Ahli Bedah jatuh ia melepas bautnya sendiri dan naik ke lobi.
	{"id": "juru_bendera_lobi", "model": "juru_bendera", "letak": Vector3(-0.4, TENGAH, 8.2), "hadap": -0.85, "syarat": "bos:aula"},
	{"id": "penggali", "letak": Vector3(-20.8, TENGAH, 34.6), "hadap": -0.9},
	{"id": "pasien", "letak": Vector3(33.0, TENGAH, 7.9), "hadap": -2.7, "toleh": PI, "syarat": "bebas&!bos:gerbang"},
	# Ia menunggu di luar gerbang, dengan tangan terulur.
	{"id": "pasien_luar", "model": "pasien", "letak": Vector3(4.2, TENGAH, 52.4), "hadap": 0.42, "syarat": "bebas&bos:gerbang", "aksi": "genggam", "ajakan": "Genggam tangannya"},
]
## Yang bisa diperiksa. Katanya ada di kata.gd. aksi: dikerjakan, bukan dibaca, lihat _lakukan()
## di arena_dunia.gd.
const BENDA: Array = [
	{"id": "ranjang_batu", "letak": Vector3(-11.9, 0.6, 9.0)},
	{"id": "tumpukan", "letak": Vector3(-15.6, 0.6, 8.6)},
	{"id": "ceruk", "letak": Vector3(-7.2, 1.2, -2.6)},
	{"id": "corong", "letak": Vector3(-18.0, 1.0, 4.0)},
	{"id": "tong", "letak": Vector3(12.9, 0.8, 1.0)},
	{"id": "papan_kunci", "letak": Vector3(-2.6, 5.9, -2.5)},
	{"id": "maklumat", "letak": Vector3(6.4, 5.9, -2.5)},
	{"id": "pintu_depan", "letak": Vector3(4.4, 5.8, 10.3)},
	{"id": "buku_murid", "letak": Vector3(-12.0, 5.4, 9.6)},
	{"id": "papan_gambar", "letak": Vector3(-13.6, 5.9, -10.4)},
	{"id": "bejana", "letak": Vector3(-4.2, 5.4, -9.4)},
	{"id": "lubang_kakus", "letak": Vector3(13.4, 5.0, -9.8)},
	{"id": "liang", "letak": Vector3(-23.4, 4.9, 26.2)},
	{"id": "gantungan", "letak": Vector3(28.0, 6.9, 30.4)},
	{"id": "sumur", "letak": Vector3(-8.0, 5.0, 16.4)},
	{"id": "dinding_biara", "letak": Vector3(0.0, KAPEL + 1.0, -34.6)},
	{"id": "nisan_sendiri", "letak": Vector3(-6.2, MAKAM + 0.5, -17.4)},
	{"id": "pohon_lonceng", "letak": Vector3(-27.0, 5.4, -4.0)},
	{"id": "raksasa", "letak": Vector3(2.0, 5.6, 4.0)},
	{"id": "ruang_tunggu", "letak": Vector3(-4.3, 5.0, 0.4)},
	{"id": "bak_balsam", "letak": Vector3(6.9, 1.0, 4.0)},
	{"id": "meja_kuliah", "letak": Vector3(-12.0, 5.4, -5.6)},
	{"id": "kursi_ikat", "letak": Vector3(4.6, 5.2, -6.4)},
	{"id": "pasien_dosen", "letak": Vector3(4.6, 9.8, -4.8)},
	{"id": "meja_ujian", "letak": Vector3(-2.4, 9.7, 0.3)},
	{"id": "ranjang_pasien", "letak": Vector3(33.2, LUAR_Y + 0.9, -5.4)},
	{"id": "altar_bangsal", "letak": Vector3(42.3, LUAR_Y + 1.2, -2.4)},
	{"id": "kuali", "letak": Vector3(-40.2, LUAR_Y + 1.2, -9.4)},
	{"id": "jemuran", "letak": Vector3(-31.6, 5.6, 3.6)},
	{"id": "balok_es", "letak": Vector3(27.0, LUAR_Y + 0.8, 7.9)},
	{"id": "buku_penggali", "letak": Vector3(-27.6, LUAR_Y + 0.9, 42.9)},
	{"id": "kuda", "letak": Vector3(26.4, 5.4, 45.2)},
	{"id": "daftar_antre", "letak": Vector3(-31.2, MAKAM + 1.0, -26.6)},
	{"id": "patung_guru", "letak": Vector3(30.0, MAKAM + 1.0, -24.0)},
	{"id": "sarkofagus", "letak": Vector3(-4.5, 1.0, -27.4)},
	{"id": "pilar_tulang", "letak": Vector3(-1.2, 1.2, -11.5)},
	{"id": "kolam", "letak": Vector3(36.0, 4.9, 7.4), "syarat": "!putar:3&!bebas"},
	{"id": "lonceng", "letak": Vector3(-9.6, MAKAM + 1.2, -31.8), "syarat": "!bos:aula"},
	{"id": "tali_lonceng", "letak": Vector3(-9.6, MAKAM + 1.2, -31.8), "aksi": "lonceng", "ajakan": "Tarik tali loncengnya", "syarat": "bos:aula&!lonceng"},
	{"id": "lonceng_diam", "letak": Vector3(-9.6, MAKAM + 1.2, -31.8), "syarat": "lonceng"},
	{"id": "surat_dosen", "letak": Vector3(-4.6, 9.8, -8.6)},
	{"id": "potret", "letak": Vector3(5.0, 10.4, -10.4)},
	{"id": "kursi_aula", "letak": Vector3(-15.4, 9.6, 5.0)},
	{"id": "kakus_guru", "letak": Vector3(13.4, 9.4, -9.8)},
	{"id": "gerbang", "letak": Vector3(5.2, 5.4, 46.6), "syarat": "!bos:gerbang"},
	{"id": "ranjang_dua_belas", "letak": Vector3(38.9, LUAR_Y + 0.7, -2.4)},
	{"id": "baju_dua_belas", "letak": Vector3(-41.6, LUAR_Y + 1.3, -7.3), "aksi": "baju", "ajakan": "Ambil bajunya", "syarat": "!baju"},
	{"id": "balok_kosong", "letak": Vector3(29.5, LUAR_Y + 0.8, 11.4)},
	{"id": "meja_putar", "letak": Vector3(27.0, LUAR_Y + 0.8, 10.6), "aksi": "putar", "ajakan": "Putar mejanya", "syarat": "!putar:3"},
	{"id": "bongkah", "letak": Vector3(34.2, TENGAH + 1.2, 10.7), "aksi": "pecah", "ajakan": "Pecahkan esnya", "syarat": "putar:3&!bebas"},
	{"id": "papan_hitung", "letak": Vector3(-7.2, 1.4, 6.9), "syarat": "mati:1"},
	{"id": "peti_ukur", "letak": Vector3(-11.5, 0.6, 6.0), "syarat": "mati:2&!mati:5"},
	{"id": "peti_tiruan", "letak": Vector3(-11.5, 0.6, 6.0), "syarat": "mati:5"},
	{"id": "catatan_murid", "letak": Vector3(-7.7, 0.9, 8.3), "syarat": "mati:4"},
	{"id": "buku_beli", "letak": Vector3(-0.2, 1.0, 10.1)},
	{"id": "alas_kosong", "letak": Vector3(6.8, 0.7, -1.7), "syarat": "bos:aula"},
	# Lemari peraga guru anatomi. ke: urutannya di papan gambar, dihitung dari nol.
	{"id": "laci_kaki", "letak": Vector3(-6.8, TENGAH + 0.7, -9.6), "aksi": "laci", "ke": 1, "ajakan": "Tarik laci: Kaki", "syarat": "!laci:2"},
	{"id": "laci_rahang", "letak": Vector3(-6.8, TENGAH + 0.7, -8.95), "aksi": "laci", "ke": 3, "ajakan": "Tarik laci: Rahang", "syarat": "!laci:4"},
	{"id": "laci_lengan", "letak": Vector3(-6.8, TENGAH + 0.7, -8.3), "aksi": "laci", "ke": 0, "ajakan": "Tarik laci: Lengan", "syarat": "!laci:1"},
	{"id": "laci_rusuk", "letak": Vector3(-6.8, TENGAH + 0.7, -7.65), "aksi": "laci", "ke": 2, "ajakan": "Tarik laci: Rusuk", "syarat": "!laci:3"},
	# Murid yang bersembunyi. Hanya suaranya yang keluar.
	{"id": "bilik_murid", "letak": Vector3(15.9, TENGAH + 1.2, -6.3), "ajakan": "Ketuk biliknya", "syarat": "!bos:aula"},
	{"id": "bilik_kosong", "letak": Vector3(15.9, TENGAH + 1.2, -6.3), "syarat": "bos:aula"},
	{"id": "juru_kunci", "letak": Vector3(-20.6, 5.6, 27.0)},
	# Tiga potong papan dakwaan: yang pertama di tiang gantungan, dua lagi di sini.
	{"id": "kereta", "letak": Vector3(22.4, 5.7, 44.5)},
	{"id": "patung_terakhir", "letak": Vector3(37.4, MAKAM + 0.8, -28.8)},
	{"id": "perancah", "letak": Vector3(-10.4, TENGAH + 1.0, -13.1)},
	{"id": "daftar_hukuman", "letak": Vector3(-17.1, ATAS + 1.2, -5.6)},
	{"id": "buku_kepala", "letak": Vector3(-9.3, ATAS + 1.1, -7.6)},
	# Cincinnya dibaca dari sisi utara peti, jadi yang pertama ada di timur.
	{"id": "cincin_1", "letak": Vector3(-14.6, ATAS + 1.0, -2.9), "aksi": "cincin", "ke": 0, "syarat": "!peti"},
	{"id": "cincin_2", "letak": Vector3(-15.4, ATAS + 1.0, -2.9), "aksi": "cincin", "ke": 1, "syarat": "!peti"},
	{"id": "cincin_3", "letak": Vector3(-16.2, ATAS + 1.0, -2.9), "aksi": "cincin", "ke": 2, "syarat": "!peti"},
	{"id": "zirah_ksatria", "letak": Vector3(-15.4, ATAS + 1.2, -2.6), "syarat": "peti"},
	{"id": "para_pasien", "letak": Vector3(-1.6, TENGAH + 1.0, 19.7), "syarat": "bos:aula&!bos:gerbang"},
	{"id": "para_pasien_akhir", "letak": Vector3(-1.6, TENGAH + 1.0, 19.7), "syarat": "bos:gerbang"},
	{"id": "pintu_rumah", "letak": Vector3(4.9, TENGAH + 1.2, 60.2), "aksi": "ketuk", "ajakan": "Ketuk pintunya", "syarat": "bos:gerbang"},
	{"id": "gerobak_kota", "letak": Vector3(-1.5, TENGAH + 0.9, 61.6)},
	{"id": "jejak_kota", "letak": Vector3(2.4, TENGAH + 0.1, 66.6)},
]
const PIALA: Vector3 = Vector3(-4.4, 9.86, -2.0)
## Botol Balsam Murni, hadiah untuk yang menjelajah.
const BALSAM: Array[Vector3] = [
	Vector3(-1.3, 1.36, -35.2), Vector3(27.0, LUAR_Y + 0.92, 10.6), Vector3(30.2, 8.0, 34.4), Vector3(-26.9, LUAR_Y + 1.12, 42.95),
	Vector3(42.2, LUAR_Y + 1.42, -1.7), Vector3(34.0, MAKAM + 0.62, -32.4), Vector3(28.8, TENGAH + 0.5, 46.4), Vector3(-34.3, LUAR_Y + 1.16, -9.4),
]
## Dagingnya terlihat sekali sesudah pedang kembali: jatuh dari langit-langit, lalu merangkak
## ke tangga.
const PENAMPAKAN: Array = [Vector3(9.0, 0, 4.0), Vector3(15.6, 0, 8.6)]
## Sesudah itu ia terlihat lewat beberapa kali di tempat yang memang dilalui pemain, masing-
## masing sekali. pemicu: petak yang diinjak pemain. jalur: lintasan dagingnya.
const LEWAT: Array = [
	# Dari pintu depan yang masih terkunci, turun ke bawah tanah.
	{"id": "lobi", "syarat": "kunci:lab&!bos:aula", "pemicu": Rect2(-5.7, 3.4, 3.6, 5.8), "y": TENGAH, "jalur": [Vector2(2.4, 9.4), Vector2(4.2, 7.0), Vector2(4.5, 1.6), Vector2(8.0, -0.7), Vector2(12.4, -1.0), Vector2(15.9, -0.4), Vector2(15.9, 5.4)]},
	# Pertama kali keluar gedung: ia melewati gapura, lalu hilang di balik tembok.
	{"id": "depan", "syarat": "!bos:aula", "pemicu": Rect2(-0.4, 11.4, 4.8, 2.6), "y": TENGAH, "jalur": [Vector2(-3.4, 19.4), Vector2(1.4, 23.0), Vector2(1.8, 26.4), Vector2(-1.8, 28.2), Vector2(-8.0, 27.6)]},
	# Dari pintu selatan bangsal, ia mengitari kolam sampai ke belakang Rumah Es.
	{"id": "kolam", "syarat": "!bos:aula", "pemicu": Rect2(29.4, 2.9, 3.4, 2.4), "y": TENGAH, "jalur": [Vector2(42.6, 15.4), Vector2(38.6, 17.9), Vector2(34.2, 18.7), Vector2(30.6, 17.2), Vector2(26.4, 16.4)]},
]
## Jejaknya dari pintu depan ke gerbang. Ia lewat sini lebih dulu daripada pemain.
const JEJAK_DAGING: Array = [Vector2(2.4, 12.6), Vector2(0.6, 15.6), Vector2(3.4, 19.2), Vector2(1.9, 22.6), Vector2(1.5, 26.0), Vector2(3.5, 29.6), Vector2(0.4, 33.0), Vector2(2.9, 36.6), Vector2(1.2, 40.4), Vector2(2.0, 43.0)]
## Sprei yang ada bayangan orangnya di Halaman Jemuran.
const SPREI: Vector2 = Vector2(-31.6, 3.6)
const KOLAM: Vector2 = Vector2(37.5, 11.5)
const KOLAM_JARI: float = 4.4
## Bongkah yang diangkat dari kolam, tergantung di kerekannya.
const BONGKAH: Vector2 = Vector2(34.2, 10.7)

## Yang ada di dunia hanya selama syaratnya terpenuhi, lihat berlaku() di arena_dunia.gd.
## benda: seperti di PERABOT. Yang tanpa "benda" dibuat khusus di view/dunia/perubahan.gd.
const PERUBAHAN: Dictionary = {
	# Tempat mayat mengingat berapa kali pemain diantar pulang.
	"papan_hitung": {"ruang": "mayat", "syarat": "mati:1", "benda": ["papan_hitung", Vector2(-7.2, 6.86), 0.0, Vector3.ZERO]},
	"peti_ukur": {"ruang": "mayat", "syarat": "mati:2&!mati:5", "benda": ["peti_ukur", Vector2(-11.5, 6.0), 0.1, Vector3(0.75, 0.5, 2.0)]},
	"meja_sabuk": {"ruang": "mayat", "syarat": "mati:3", "benda": ["meja_sabuk", Vector2(-12.1, 9.3), 1.5708, Vector3.ZERO]},
	"catatan_murid": {"ruang": "mayat", "syarat": "mati:4", "benda": ["catatan_murid", Vector2(-7.7, 8.3), -1.9, Vector3(0.8, 0.8, 0.6)]},
	"peti_tiruan": {"ruang": "mayat", "syarat": "mati:5", "benda": ["peti_tiruan", Vector2(-11.5, 6.0), 0.1, Vector3(0.75, 0.5, 2.0)]},
	# Pasiennya bangun sesudah Kepala Ahli Bedah hancur.
	"pasien_rebah": {"ruang": "bangsal", "syarat": "!bos:aula"},
	"pasien_pergi": {"ruang": "bangsal", "syarat": "bos:aula"},
	# Jejak Daging menurut tulang yang ia punya.
	"jejak_seret": {"ruang": "halaman", "syarat": "!tulang:kaki"},
	"jejak_kaki": {"ruang": "halaman", "syarat": "tulang:kaki"},
	"jejak_pedang": {"ruang": "halaman", "syarat": "tulang:lengan"},
	# Pasien Kedua Belas.
	"sprei_bayangan": {"ruang": "halaman", "syarat": "bayangan"},
	"sprei_kosong": {"ruang": "halaman", "syarat": "!bayangan"},
	"kerek_turun": {"ruang": "halaman", "syarat": "!putar:3&!bebas"},
	"kerek_naik": {"ruang": "halaman", "syarat": "putar:3&!bebas"},
	"kerek_pecah": {"ruang": "halaman", "syarat": "bebas"},
	"baju_dua_belas": {"ruang": "cuci", "syarat": "!baju", "benda": ["baju_dua_belas", Vector2(-41.96, -7.3), 1.5708, Vector3.ZERO]},
	# Lemari peraga guru anatomi: laci yang benar tetap terbuka, lalu kacanya terangkat.
	"laci_1": {"ruang": "pembelajaran", "syarat": "laci:1"}, "laci_2": {"ruang": "pembelajaran", "syarat": "laci:2"},
	"laci_3": {"ruang": "pembelajaran", "syarat": "laci:3"}, "laci_4": {"ruang": "pembelajaran", "syarat": "laci:4"},
	"kaca_tutup": {"ruang": "pembelajaran", "syarat": "!laci:4"}, "kaca_buka": {"ruang": "pembelajaran", "syarat": "laci:4"},
	# Tiap surat keberatan mematahkan satu segel di pintu Aula.
	"segel_1": {"ruang": "tangga_atas", "syarat": "!surat:1&!pintu:aula"}, "segel_2": {"ruang": "tangga_atas", "syarat": "!surat:2&!pintu:aula"},
	"segel_3": {"ruang": "tangga_atas", "syarat": "!surat:3&!pintu:aula"},
	"bilik_tutup": {"ruang": "kakus", "syarat": "!bos:aula"}, "bilik_buka": {"ruang": "kakus", "syarat": "bos:aula"},
	"peti_tutup": {"ruang": "arsip", "syarat": "!peti"}, "peti_buka": {"ruang": "arsip", "syarat": "peti"},
	# Rantai di sisi luar gerbang jatuh saat lonceng kapel berbunyi.
	"rantai_gerbang": {"ruang": "halaman", "syarat": "!lonceng"}, "rantai_jatuh": {"ruang": "halaman", "syarat": "lonceng"},
	"jendela_buka": {"ruang": "kota", "syarat": "!tahu:jendela"}, "jendela_tutup": {"ruang": "kota", "syarat": "tahu:jendela"},
}
## Tempat berdiri para pasien di luar, di kedua sisi jalan ke gerbang: [letak].
const PASIEN: Array[Vector2] = [
	Vector2(-1.9, 15.0), Vector2(-1.8, 18.0), Vector2(-1.4, 19.7), Vector2(-1.8, 21.3), Vector2(-1.5, 22.8), Vector2(-2.1, 24.0),
	Vector2(5.4, 14.4), Vector2(5.8, 16.6), Vector2(5.4, 18.8), Vector2(5.7, 21.0), Vector2(5.5, 23.2),
]

## Perabot yang bisa ditabrak: [jenis, letak x z, putaran, ukuran x tinggi z]. Gambarnya ada
## di view/dunia/ dengan nama yang sama.
const PERABOT: Dictionary = {
	"mayat": [
		["pilar", Vector2(-12.6, 1.2), 0.0, Vector3(0.84, LANGIT, 0.84)], ["pilar", Vector2(-7.2, 1.2), 0.0, Vector3(0.84, LANGIT, 0.84)],
		["pilar", Vector2(-12.6, 6.4), 0.0, Vector3(0.84, LANGIT, 0.84)], ["pilar", Vector2(-7.2, 6.4), 0.0, Vector3(0.84, LANGIT, 0.84)],
		["meja_mayat", Vector2(-9.9, 3.9), 0.0, Vector3(0.95, 0.92, 2.1)], ["meja_mayat", Vector2(-4.7, 2.4), 0.12, Vector3(0.95, 0.92, 2.1)],
		["meja_mayat", Vector2(-9.9, -0.8), -0.08, Vector3(0.95, 0.92, 2.1)], ["meja_mayat", Vector2(-14.9, 1.6), 1.5, Vector3(0.95, 0.92, 2.1)],
		["meja_kosong", Vector2(-12.1, 9.3), 1.5708, Vector3(0.95, 0.92, 2.1)],
		["tumpuk", Vector2(-16.0, 9.2), 0.1, Vector3(2.8, 1.15, 2.4)], ["tumpuk", Vector2(-5.4, 9.7), -0.05, Vector3(3.0, 0.95, 1.6)],
		["peti_mati", Vector2(-16.8, -1.8), 1.5708, Vector3(0.75, 0.62, 2.0)], ["peti_mati", Vector2(-14.2, -2.3), 1.62, Vector3(0.75, 0.62, 2.0)],
		["tong", Vector2(-2.7, 0.2), 0.0, Vector3(0.8, 1.05, 0.8)], ["tong", Vector2(-2.6, -0.9), 0.0, Vector3(0.8, 1.05, 0.8)],
	],
	"corong": [["tumpuk", Vector2(-20.7, 4.0), 1.5, Vector3(2.6, 0.7, 1.5)]],
	"bahan": [
		["pilar", Vector2(4.2, 1.6), 0.0, Vector3(0.84, LANGIT, 0.84)], ["pilar", Vector2(9.6, 1.6), 0.0, Vector3(0.84, LANGIT, 0.84)],
		["pilar", Vector2(4.2, 6.4), 0.0, Vector3(0.84, LANGIT, 0.84)], ["pilar", Vector2(9.6, 6.4), 0.0, Vector3(0.84, LANGIT, 0.84)],
		["bak_balsam", Vector2(6.9, 4.0), 0.0, Vector3(2.6, 0.95, 2.6)], ["rak_ganda_bahan", Vector2(1.2, 3.7), 1.5708, Vector3(2.6, 2.3, 0.7)], ["rak_bahan", Vector2(11.5, -2.72), 0.0, Vector3(2.6, 2.5, 0.5)],
		["rak_bahan", Vector2(2.4, 10.42), PI, Vector3(2.6, 2.5, 0.5)], ["rak_bahan", Vector2(6.8, 10.42), PI, Vector3(2.6, 2.5, 0.5)], ["rak_bahan", Vector2(11.2, 10.42), PI, Vector3(2.6, 2.5, 0.5)],
		["tong", Vector2(13.2, 0.4), 0.0, Vector3(0.8, 1.05, 0.8)], ["tong", Vector2(13.1, 1.4), 0.0, Vector3(0.8, 1.05, 0.8)], ["tong", Vector2(12.4, 0.9), 0.0, Vector3(0.8, 1.05, 0.8)],
		["peti_kayu", Vector2(-0.6, -2.2), 0.1, Vector3(1.1, 0.8, 0.9)], ["peti_kayu", Vector2(-0.7, 1.2), 1.4, Vector3(1.1, 0.8, 0.9)], ["karung", Vector2(-0.6, 2.7), 0.2, Vector3(1.2, 0.7, 1.0)],
		["gerobak", Vector2(12.3, 4.4), 1.2, Vector3(1.3, 1.1, 2.4)], ["alas_bendera", Vector2(6.8, -1.7), 0.0, Vector3(0.6, 1.8, 0.6)], ["meja_catat", Vector2(-0.2, 10.2), PI, Vector3(1.6, 0.8, 0.8)],
	],
	"lobi": [
		["pilar", Vector2(-1.9, 4.0), 0.0, Vector3(0.8, LANGIT, 0.8)], ["pilar", Vector2(5.9, 4.0), 0.0, Vector3(0.8, LANGIT, 0.8)],
		["meja_jaga", Vector2(7.7, 7.6), -1.5708, Vector3(2.2, 1.05, 0.8)], ["bangku", Vector2(-5.2, 1.2), 1.5708, Vector3(2.4, 0.5, 0.45)],
		["bangku", Vector2(-3.0, 10.3), 0.0, Vector3(2.4, 0.5, 0.45)], ["patung", Vector2(9.0, -2.0), 0.0, Vector3(0.9, 2.6, 0.9)],
		["raksasa", Vector2(2.0, 4.0), 2.14, Vector3(1.9, 3.7, 1.9)], ["bangku_tunggu", Vector2(-3.5, 0.6), 1.5708, Vector3(2.6, 0.5, 0.45)],
		["bangku_tunggu", Vector2(-1.7, 4.6), 1.5708, Vector3(2.6, 0.5, 0.45)], ["bangku", Vector2(-3.3, 4.6), 1.5708, Vector3(2.8, 0.5, 0.45)], ["gerobak_mayat", Vector2(7.6, 5.4), 0.5, Vector3(1.6, 1.3, 3.0)],
		["tandu", Vector2(8.8, 3.4), 0.06, Vector3(0.8, 0.5, 2.1)], ["tandu", Vector2(6.4, 10.0), 1.62, Vector3(0.8, 0.5, 2.1)], ["peti_kayu", Vector2(-0.4, -2.1), 0.2, Vector3(1.0, 0.8, 0.8)],
	],
	"belajar": [
		["rak_buku", Vector2(-17.42, 3.6), 1.5708, Vector3(2.6, 2.7, 0.5)], ["rak_buku", Vector2(-17.42, 6.6), 1.5708, Vector3(2.6, 2.7, 0.5)], ["rak_buku", Vector2(-8.6, 1.58), 0.0, Vector3(2.6, 2.7, 0.5)], ["rak_buku", Vector2(-15.2, 1.58), 0.0, Vector3(2.6, 2.7, 0.5)],
		["rak_ganda", Vector2(-15.2, 3.5), 0.0, Vector3(2.4, 2.4, 0.7)], ["meja_panjang", Vector2(-11.7, 6.2), 0.0, Vector3(4.4, 0.82, 1.2)], ["bola_dunia", Vector2(-8.0, 3.7), 0.0, Vector3(0.9, 1.35, 0.9)],
		["tumpuk_buku", Vector2(-16.9, 9.0), 0.4, Vector3(0.7, 0.8, 0.6)], ["tumpuk_buku", Vector2(-13.5, 3.2), 1.2, Vector3(0.6, 0.6, 0.6)], ["tumpuk_buku", Vector2(-7.0, 2.6), 2.2, Vector3(0.7, 0.9, 0.6)],
		["meja_tulis", Vector2(-15.2, 9.9), 0.0, Vector3(1.7, 1.15, 0.9)], ["meja_tulis", Vector2(-12.0, 9.9), 0.0, Vector3(1.7, 1.15, 0.9)], ["meja_tulis", Vector2(-8.8, 9.9), 0.0, Vector3(1.7, 1.15, 0.9)],
	],
	"pembelajaran": [
		["mimbar", Vector2(-12.0, -9.7), 0.0, Vector3(1.1, 1.35, 0.9)], ["meja_guru", Vector2(-9.0, -9.6), 0.0, Vector3(2.0, 0.95, 0.9)],
		["bangku_kuliah", Vector2(-15.6, -2.4), 0.0, Vector3(3.4, 0.85, 0.8)], ["bangku_kuliah", Vector2(-8.4, -2.4), 0.0, Vector3(3.4, 0.85, 0.8)],
		["kerangka", Vector2(-16.7, -9.7), 0.0, Vector3(0.7, 2.0, 0.7)], ["bangku_kuliah", Vector2(-16.9, -5.8), 1.5708, Vector3(3.0, 0.85, 0.8)],
		["meja_bedah", Vector2(-12.0, -5.6), 1.5708, Vector3(1.0, 0.95, 2.2)], ["bangku_kuliah", Vector2(-7.1, -5.4), -1.5708, Vector3(3.0, 0.85, 0.8)],
		["bangku_kuliah", Vector2(-15.6, -0.5), 0.0, Vector3(3.4, 0.85, 0.8)], ["bangku_kuliah", Vector2(-8.4, -0.5), 0.0, Vector3(3.4, 0.85, 0.8)],
		["lemari_peraga", Vector2(-6.55, -8.6), -1.5708, Vector3(2.7, 1.0, 0.5)],
	],
	"lab": [
		["meja_lab", Vector2(2.0, -9.8), 0.0, Vector3(2.6, 0.98, 1.0)], ["meja_lab", Vector2(6.0, -8.9), 0.35, Vector3(2.4, 0.98, 1.0)],
		["bejana", Vector2(-4.7, -9.9), 0.0, Vector3(1.1, 2.4, 1.1)], ["bejana", Vector2(-3.1, -10.0), 0.0, Vector3(1.1, 2.4, 1.1)],
		["tungku", Vector2(9.0, -9.8), 0.0, Vector3(1.3, 1.5, 1.3)], ["rak_bahan", Vector2(-3.6, -3.58), PI, Vector3(2.6, 2.5, 0.5)], ["rak_bahan", Vector2(7.2, -3.58), PI, Vector3(2.6, 2.5, 0.5)],
		["kursi_ikat", Vector2(4.6, -6.5), 0.3, Vector3(0.9, 1.5, 0.9)], ["meja_lab", Vector2(-1.2, -6.4), 1.5708, Vector3(2.4, 0.98, 1.0)], ["bejana", Vector2(9.0, -7.4), -1.5708, Vector3(1.1, 2.4, 1.1)],
	],
	"kakus": [["bangku_kakus", Vector2(14.0, -10.2), 0.0, Vector3(7.2, 0.55, 0.95)], ["ember", Vector2(10.8, -6.0), 0.0, Vector3(0.5, 0.5, 0.5)], ["bilik", Vector2(16.85, -6.3), 0.0, Vector3(1.7, 2.3, 1.8)]],
	"aula": [
		["panggung_kecil", Vector2(-15.6, 5.0), 0.0, Vector3(4.2, 0.3, 7.0)], ["kursi_besar", Vector2(-16.6, 5.0), -1.5708, Vector3(1.2, 2.4, 1.0)],
		["pilar_kayu", Vector2(-10.0, 1.6), 0.0, Vector3(0.44, 5.0, 0.44)], ["pilar_kayu", Vector2(-5.0, 1.6), 0.0, Vector3(0.44, 5.0, 0.44)], ["pilar_kayu", Vector2(0.0, 1.6), 0.0, Vector3(0.44, 5.0, 0.44)], ["pilar_kayu", Vector2(5.0, 1.6), 0.0, Vector3(0.44, 5.0, 0.44)],
		["pilar_kayu", Vector2(-10.0, 8.4), 0.0, Vector3(0.44, 5.0, 0.44)], ["pilar_kayu", Vector2(-5.0, 8.4), 0.0, Vector3(0.44, 5.0, 0.44)], ["pilar_kayu", Vector2(0.0, 8.4), 0.0, Vector3(0.44, 5.0, 0.44)], ["pilar_kayu", Vector2(5.0, 8.4), 0.0, Vector3(0.44, 5.0, 0.44)],
		["meja_makan", Vector2(-7.5, 0.25), 0.0, Vector3(3.6, 0.85, 0.9)], ["meja_makan", Vector2(-2.5, 0.25), 0.0, Vector3(3.6, 0.85, 0.9)], ["meja_makan", Vector2(2.5, 0.25), 0.0, Vector3(3.6, 0.85, 0.9)],
		["meja_makan", Vector2(-7.5, 9.9), PI, Vector3(3.6, 0.85, 0.9)], ["meja_makan", Vector2(-2.5, 9.9), PI, Vector3(3.6, 0.85, 0.9)], ["meja_makan", Vector2(2.5, 9.9), PI, Vector3(3.6, 0.85, 0.9)],
		["lilin_tinggi", Vector2(-13.0, 1.0), 0.0, Vector3(0.4, 1.9, 0.4)], ["lilin_tinggi", Vector2(-13.0, 9.0), 0.0, Vector3(0.4, 1.9, 0.4)],
	],
	"dosen": [
		["meja_guru", Vector2(-4.6, -8.9), 0.0, Vector3(2.2, 0.95, 1.0)], ["perapian", Vector2(1.0, -10.35), 0.0, Vector3(2.6, 2.6, 0.7)],
		["rak_buku", Vector2(-7.42, -5.2), 1.5708, Vector3(2.6, 2.7, 0.5)], ["rak_buku", Vector2(6.8, -1.58), PI, Vector3(2.6, 2.7, 0.5)], ["rak_buku", Vector2(3.6, -1.58), PI, Vector3(2.6, 2.7, 0.5)],
		["ranjang", Vector2(8.6, -9.3), 0.0, Vector3(1.2, 0.7, 2.2)], ["meja_kecil", Vector2(-4.6, -2.0), 0.0, Vector3(1.2, 0.95, 0.7)],
		["kursi_baca", Vector2(-0.8, -7.7), 2.6, Vector3(0.95, 1.25, 0.95)], ["kursi_baca", Vector2(2.8, -7.6), -2.6, Vector3(0.95, 1.25, 0.95)], ["meja_teh", Vector2(1.0, -6.9), 0.0, Vector3(0.8, 0.6, 0.8)],
		["meja_bedah", Vector2(4.6, -4.9), 0.24, Vector3(1.0, 0.95, 2.2)], ["sekat", Vector2(8.3, -7.4), 0.08, Vector3(2.2, 1.9, 0.24)], ["lemari_pajang", Vector2(-1.7, -10.35), 0.0, Vector3(1.3, 2.3, 0.6)],
		["lemari_pajang", Vector2(-7.3, -9.0), 1.5708, Vector3(1.3, 2.3, 0.6)], ["bola_dunia", Vector2(-2.2, -2.2), 0.0, Vector3(0.9, 1.35, 0.9)], ["tumpuk_buku", Vector2(-6.7, -2.2), 0.3, Vector3(0.7, 0.9, 0.6)],
		["meja_tulis", Vector2(0.8, -3.0), 0.12, Vector3(1.7, 1.15, 0.9)], ["tumpuk_buku", Vector2(2.4, -3.2), 1.1, Vector3(0.7, 0.8, 0.6)], ["kerangka", Vector2(6.9, -10.0), 0.0, Vector3(0.7, 2.0, 0.7)],
		["meja_kecil", Vector2(3.5, -10.1), 0.0, Vector3(1.2, 0.95, 0.7)], ["tumpuk_buku", Vector2(6.3, -5.9), 0.7, Vector3(0.6, 0.6, 0.6)],
	],
	"kakus_atas": [["bangku_kakus", Vector2(14.0, -10.2), 0.0, Vector3(7.2, 0.55, 0.95)], ["ember", Vector2(11.0, -6.0), 0.0, Vector3(0.5, 0.5, 0.5)]],
	"bangsal": [
		["ranjang_pasien", Vector2(28.2, -5.8), 0.0, Vector3(1.0, 0.75, 2.1)], ["ranjang_pasien", Vector2(30.7, -5.8), 0.0, Vector3(1.0, 0.75, 2.1)], ["ranjang_pasien", Vector2(33.2, -5.8), 0.0, Vector3(1.0, 0.75, 2.1)],
		["ranjang_pasien", Vector2(35.7, -5.8), 0.0, Vector3(1.0, 0.75, 2.1)], ["ranjang_pasien", Vector2(38.2, -5.8), 0.0, Vector3(1.0, 0.75, 2.1)], ["ranjang_pasien", Vector2(40.9, -5.8), 0.0, Vector3(1.0, 0.75, 2.1)],
		["ranjang_pasien", Vector2(28.2, 1.0), PI, Vector3(1.0, 0.75, 2.1)], ["ranjang_pasien", Vector2(33.6, 1.0), PI, Vector3(1.0, 0.75, 2.1)], ["ranjang_pasien", Vector2(36.1, 1.0), PI, Vector3(1.0, 0.75, 2.1)],
		["ranjang_pasien", Vector2(38.6, 1.0), PI, Vector3(1.0, 0.75, 2.1)], ["ranjang_pasien", Vector2(41.1, 1.0), PI, Vector3(1.0, 0.75, 2.1)],
		["tirai_sekat", Vector2(29.45, -5.9), 1.5708, Vector3(2.0, 2.2, 0.1)], ["tirai_sekat", Vector2(31.95, -5.9), 1.5708, Vector3(2.0, 2.2, 0.1)], ["tirai_sekat", Vector2(34.45, -5.9), 1.5708, Vector3(2.0, 2.2, 0.1)],
		["tirai_sekat", Vector2(36.95, -5.9), 1.5708, Vector3(2.0, 2.2, 0.1)], ["tirai_sekat", Vector2(39.55, -5.9), 1.5708, Vector3(2.0, 2.2, 0.1)],
		["tirai_sekat", Vector2(29.5, 1.1), 1.5708, Vector3(2.0, 2.2, 0.1)], ["tirai_sekat", Vector2(32.5, 1.1), 1.5708, Vector3(2.0, 2.2, 0.1)], ["tirai_sekat", Vector2(34.85, 1.1), 1.5708, Vector3(2.0, 2.2, 0.1)],
		["tirai_sekat", Vector2(37.35, 1.1), 1.5708, Vector3(2.0, 2.2, 0.1)], ["tirai_sekat", Vector2(39.85, 1.1), 1.5708, Vector3(2.0, 2.2, 0.1)],
		["altar", Vector2(42.4, -2.4), -1.5708, Vector3(2.4, 1.1, 0.8)], ["anglo", Vector2(32.4, -2.4), 0.0, Vector3(0.9, 0.9, 0.9)], ["meja_obat", Vector2(37.4, -2.4), 1.5708, Vector3(1.6, 0.9, 0.8)],
		["ranjang_dua_belas", Vector2(39.95, -2.4), -1.5708, Vector3(1.0, 0.75, 2.1)],
	],
	"cuci": [
		["kuali", Vector2(-40.3, -9.5), 0.0, Vector3(1.7, 1.1, 1.7)], ["kuali", Vector2(-37.9, -9.8), 0.0, Vector3(1.6, 1.1, 1.6)], ["bak_cuci", Vector2(-34.2, -8.6), -1.5708, Vector3(2.8, 0.85, 0.9)],
		["cucian", Vector2(-41.0, -5.8), 0.3, Vector3(1.5, 0.9, 1.3)], ["cucian", Vector2(-34.4, -5.7), 1.2, Vector3(1.2, 0.7, 1.1)], ["tong", Vector2(-35.6, -10.7), 0.0, Vector3(0.8, 1.05, 0.8)],
		["gantungan_baju", Vector2(-41.96, -7.3), 1.5708, Vector3.ZERO],
	],
	"gubuk": [
		["ranjang", Vector2(-30.2, 42.1), 0.0, Vector3(1.1, 0.7, 2.2)], ["meja_catat", Vector2(-27.4, 42.95), PI, Vector3(1.6, 0.8, 0.8)], ["perkakas", Vector2(-24.95, 41.2), -1.5708, Vector3(2.0, 2.0, 0.4)],
		["anglo", Vector2(-30.3, 39.2), 0.0, Vector3(0.8, 0.9, 0.8)], ["peti_kayu", Vector2(-25.2, 43.0), 0.1, Vector3(0.8, 0.6, 0.6)],
	],
	"es": [
		["meja_putar", Vector2(27.0, 10.6), 0.0, Vector3(2.2, 0.56, 2.2)], ["balok_es", Vector2(27.0, 7.75), 1.5708, Vector3(0.9, 1.0, 2.0)], ["balok_es", Vector2(27.0, 13.45), 1.5708, Vector3(0.9, 1.0, 2.0)],
		["balok_kosong", Vector2(29.85, 10.6), 0.0, Vector3(0.9, 0.7, 2.0)],
	],
	"kapel": [
		["dinding_biara", Vector2(0.0, -36.9), 0.0, Vector3(13.0, 11.0, 0.9)], ["altar", Vector2(0.0, -34.7), 0.0, Vector3(2.4, 1.1, 0.8)],
		["bangku_gereja", Vector2(-3.5, -31.0), 0.03, Vector3(3.4, 0.95, 0.7)], ["bangku_gereja", Vector2(-3.4, -28.7), -0.05, Vector3(3.4, 0.95, 0.7)], ["bangku_gereja", Vector2(-3.8, -26.2), 0.22, Vector3(3.2, 0.95, 0.7)],
		["tiang_patah", Vector2(-5.6, -33.6), 0.0, Vector3(0.9, 5.4, 0.9)], ["tiang_patah", Vector2(-5.6, -23.6), 0.0, Vector3(0.9, 3.2, 0.9)], ["tiang_patah", Vector2(1.4, -23.8), 0.0, Vector3(0.9, 2.2, 0.9)], ["tiang_patah", Vector2(5.4, -34.4), 0.0, Vector3(0.9, 4.4, 0.9)],
	],
	"kripta": [
		["sarkofagus", Vector2(-4.5, -27.4), 1.5708, Vector3(1.1, 0.95, 2.3)], ["sarkofagus", Vector2(-4.5, -30.6), 1.5708, Vector3(1.1, 0.95, 2.3)], ["sarkofagus", Vector2(0.6, -27.4), -1.5708, Vector3(1.1, 0.95, 2.3)],
		["sarkofagus", Vector2(0.6, -30.6), -1.5708, Vector3(1.1, 0.95, 2.3)], ["altar", Vector2(-2.0, -35.4), 0.0, Vector3(2.4, 1.1, 0.8)],
	],
	"tulang": [["pilar_tulang", Vector2(-1.2, -11.5), 0.0, Vector3(1.1, LANGIT, 1.1)], ["peti_mati", Vector2(-5.6, -13.4), 0.1, Vector3(0.75, 0.62, 2.0)], ["susunan", Vector2(3.62, -12.4), -1.5708, Vector3(1.8, 2.3, 0.7)]],
	"arsip": [
		["rak_arsip", Vector2(-17.42, -8.9), 1.5708, Vector3(2.8, 2.9, 0.5)], ["rak_arsip", Vector2(-17.42, -5.6), 1.5708, Vector3(2.8, 2.9, 0.5)], ["rak_arsip", Vector2(-15.2, -10.42), 0.0, Vector3(2.8, 2.9, 0.5)],
		["rak_arsip_ganda", Vector2(-13.5, -6.4), 0.0, Vector3(2.8, 2.6, 0.7)], ["meja_tulis", Vector2(-8.95, -7.6), -1.5708, Vector3(1.7, 1.15, 0.9)],
		["peti_bukti", Vector2(-15.4, -2.5), PI, Vector3(2.4, 0.95, 0.8)], ["zirah", Vector2(-15.4, -1.68), PI, Vector3(0.9, 2.0, 0.7)],
		["peti_kayu", Vector2(-9.0, -10.1), 0.12, Vector3(1.1, 0.8, 0.9)], ["tumpuk_buku", Vector2(-13.2, -1.8), 0.5, Vector3(0.7, 0.9, 0.6)],
	],
	"kota": [
		["gerobak_kosong", Vector2(-1.5, 61.6), 0.42, Vector3(1.3, 1.1, 2.4)], ["tiang_lentera", Vector2(-0.8, 55.4), 0.0, Vector3(0.3, 2.8, 0.3)], ["tiang_lentera", Vector2(6.0, 66.2), 0.0, Vector3(0.3, 2.8, 0.3)],
		["kayu_bakar", Vector2(6.3, 69.2), 1.5708, Vector3(3.0, 1.2, 0.9)], ["tong", Vector2(-0.7, 67.4), 0.0, Vector3(0.8, 1.05, 0.8)],
	],
}

## Benda di halaman, bentuknya sama dengan PERABOT.
const LUAR_BENDA: Array = [
	["sumur", Vector2(-8.0, 16.4), 0.0, Vector3(2.0, 0.95, 2.0)],
	["gerobak_mayat", Vector2(-20.6, 27.0), 0.35, Vector3(1.6, 1.3, 3.0)], ["gerobak_mayat", Vector2(-24.6, 6.6), 1.9, Vector3(1.6, 1.3, 3.0)],
	["tiang_gantung", Vector2(28.0, 33.4), 0.0, Vector3(6.4, 1.5, 3.6)],
	["roda_hukum", Vector2(-13.5, 36.0), 0.0, Vector3(0.36, 6.5, 0.36)], ["roda_hukum", Vector2(13.5, 34.0), 0.0, Vector3(0.36, 7.2, 0.36)],
	["unggun", Vector2(11.5, 21.0), 0.0, Vector3(2.4, 0.9, 2.4)],
	["peti_mati", Vector2(-18.4, 31.4), 0.5, Vector3(0.75, 0.62, 2.0)], ["peti_mati", Vector2(-17.2, 30.6), 0.62, Vector3(0.75, 0.62, 2.0)],
	["tiang_lentera", Vector2(-0.9, 16.5), 0.0, Vector3(0.3, 2.8, 0.3)], ["tiang_lentera", Vector2(5.4, 29.4), 0.0, Vector3(0.3, 2.8, 0.3)], ["tiang_lentera", Vector2(-0.9, 36.0), 0.0, Vector3(0.3, 2.8, 0.3)],
	["tiang_lentera", Vector2(-22.4, 12.6), 0.0, Vector3(0.3, 2.8, 0.3)], ["tiang_lentera", Vector2(-27.0, -10.4), 0.0, Vector3(0.3, 2.8, 0.3)], ["tiang_lentera", Vector2(20.2, 16.6), 0.0, Vector3(0.3, 2.8, 0.3)],
	["tiang_lentera", Vector2(33.0, 4.6), 0.0, Vector3(0.3, 2.8, 0.3)], ["tiang_lentera", Vector2(-33.8, -2.6), 0.0, Vector3(0.3, 2.8, 0.3)], ["tiang_lentera", Vector2(-4.2, -20.4), 0.0, Vector3(0.3, 2.8, 0.3)],
	["tiang_lentera", Vector2(25.6, -17.6), 0.0, Vector3(0.3, 2.8, 0.3)], ["tiang_lentera", Vector2(-34.6, -17.4), 0.0, Vector3(0.3, 2.8, 0.3)], ["tiang_lentera", Vector2(-28.8, 36.6), 0.0, Vector3(0.3, 2.8, 0.3)],
	["kayu_bakar", Vector2(15.4, 12.6), 0.0, Vector3(3.0, 1.2, 0.9)], ["tumpuk", Vector2(-19.4, 24.2), 0.8, Vector3(2.4, 0.9, 1.8)],
	["gerobak_mayat", Vector2(7.6, 38.0), 1.1, Vector3(1.6, 1.3, 3.0)], ["tandu", Vector2(-2.6, 13.4), 1.3, Vector3(0.8, 0.5, 2.1)], ["tandu", Vector2(-4.0, 14.6), 1.5, Vector3(0.8, 0.5, 2.1)],
	["gundukan", Vector2(-36.9, 28.4), 1.5708, Vector3(3.2, 1.0, 1.7)], ["gundukan", Vector2(-29.6, 22.6), 0.1, Vector3(3.2, 0.9, 1.6)],
	# Halaman jemuran.
	["jemuran", Vector2(-40.0, 1.0), 0.1, Vector3(4.6, 2.1, 0.12)], ["jemuran", Vector2(-34.4, 0.2), -0.08, Vector3(4.6, 2.1, 0.12)], ["jemuran", Vector2(-37.4, 4.2), 0.05, Vector3(4.6, 2.1, 0.12)], ["jemuran_sosok", Vector2(-31.6, 3.6), 0.12, Vector3(4.2, 2.1, 0.12)],
	["jemuran", Vector2(-41.2, 7.4), -0.06, Vector3(4.2, 2.1, 0.12)], ["jemuran", Vector2(-35.4, 7.9), 0.08, Vector3(4.6, 2.1, 0.12)], ["jemuran", Vector2(-39.6, 11.4), 0.04, Vector3(4.6, 2.1, 0.12)], ["jemuran", Vector2(-33.4, 11.8), -0.12, Vector3(4.2, 2.1, 0.12)],
	["cucian", Vector2(-37.8, -2.4), 0.4, Vector3(1.5, 0.9, 1.3)], ["cucian", Vector2(-29.6, 7.4), 1.1, Vector3(1.2, 0.7, 1.1)],
	# Kandang kereta.
	["kereta", Vector2(22.4, 45.5), 1.5708, Vector3(1.8, 2.5, 3.4)], ["rangka_kuda", Vector2(26.4, 45.6), 1.62, Vector3(0.8, 1.7, 2.2)], ["jerami", Vector2(19.5, 43.9), 0.3, Vector3(1.0, 0.6, 0.7)], ["jerami", Vector2(28.9, 44.6), 1.4, Vector3(1.0, 0.6, 0.7)],
	# Antrean kubur: peti yang menunggu tanahnya mencair.
	["peti_tumpuk", Vector2(-42.4, -21.8), 0.04, Vector3(2.3, 1.9, 2.1)], ["peti_tumpuk", Vector2(-39.0, -20.4), -0.06, Vector3(2.3, 1.3, 2.1)], ["peti_tumpuk", Vector2(-34.6, -23.6), 1.5, Vector3(2.3, 1.9, 2.1)], ["peti_tumpuk", Vector2(-40.0, -25.6), 1.62, Vector3(2.3, 1.3, 2.1)],
	["peti_tumpuk", Vector2(-42.6, -29.6), 0.1, Vector3(2.3, 1.9, 2.1)], ["peti_tumpuk", Vector2(-39.0, -31.8), -0.04, Vector3(2.3, 1.9, 2.1)], ["peti_tumpuk", Vector2(-33.6, -30.8), 0.08, Vector3(2.3, 1.9, 2.1)], ["peti_tumpuk", Vector2(-36.4, -35.4), 1.55, Vector3(2.3, 1.3, 2.1)],
	["peti_tumpuk", Vector2(-31.0, -34.6), 0.0, Vector3(2.3, 1.9, 2.1)], ["meja_catat", Vector2(-31.2, -26.6), -1.4, Vector3(1.6, 0.8, 0.8)], ["peti_terbuka", Vector2(-36.5, -22.6), 0.5, Vector3(1.1, 0.8, 2.0)], ["peti_tegak", Vector2(-36.6, -32.4), 0.0, Vector3(2.9, 2.0, 0.7)],
	# Makam para guru.
	["patung", Vector2(30.0, -20.0), 1.5708, Vector3(0.9, 2.6, 0.9)], ["patung", Vector2(30.0, -24.4), 1.5708, Vector3(0.9, 2.6, 0.9)], ["patung", Vector2(30.0, -28.8), 1.5708, Vector3(0.9, 2.6, 0.9)],
	["patung", Vector2(38.0, -20.0), -1.5708, Vector3(0.9, 2.6, 0.9)], ["patung", Vector2(38.0, -24.4), -1.5708, Vector3(0.9, 2.6, 0.9)], ["patung", Vector2(38.0, -28.8), -1.5708, Vector3(0.9, 2.6, 0.9)],
	["makam_batu", Vector2(34.0, -35.2), 0.0, Vector3(5.0, 4.6, 3.6)], ["sarkofagus", Vector2(28.4, -34.2), 0.0, Vector3(1.1, 0.95, 2.3)], ["sarkofagus", Vector2(39.6, -34.2), 0.0, Vector3(1.1, 0.95, 2.3)],
	# Kolam beku dan sekitarnya.
	["kolam", Vector2(37.5, 11.5), 0.0, Vector3.ZERO], ["balok_es", Vector2(33.0, 16.4), 0.7, Vector3(0.9, 1.0, 2.0)], ["balok_es", Vector2(34.6, 17.4), 0.5, Vector3(0.9, 1.0, 2.0)], ["gerobak", Vector2(32.0, 13.0), 0.4, Vector3(1.3, 1.1, 2.4)],
	["kerekan", Vector2(32.6, 10.7), 0.0, Vector3(0.6, 3.0, 0.6)],
	["tumpuk", Vector2(-8.4, -22.9), 0.2, Vector3(2.4, 0.9, 1.8)], ["liang_kubur", Vector2(-20.7, -22.7), 1.5708, Vector3.ZERO],
	["menara", MENARA, 0.0, Vector3(4.2, 16.0, 4.2)], ["peti_tumpuk", Vector2(-35.2, 41.0), 1.5708, Vector3(2.3, 1.3, 2.1)], ["kayu_bakar", Vector2(-22.4, 41.6), 1.5708, Vector3(3.0, 1.2, 0.9)],
]
## Pohon mati: [x, z, besar, benih].
const POHON: Array = [
	[-27.0, -4.0, 1.25, 1], [-43.6, -1.6, 1.0, 2], [-43.4, 15.0, 1.15, 3], [-28.6, 17.6, 1.2, 4], [-37.5, 16.6, 1.0, 5], [-43.4, -17.6, 1.2, 6],
	[-13.0, 18.5, 1.05, 7], [16.0, 29.5, 1.1, 8], [43.2, 18.0, 1.2, 9], [23.6, 4.8, 0.9, 10], [40.0, -11.4, 1.1, 11], [27.6, -11.6, 1.1, 12],
	[15.6, -28.6, 1.3, 13], [-16.0, -30.5, 1.25, 14], [-31.4, -18.0, 1.0, 15], [42.6, -19.0, 1.15, 16], [41.0, 38.0, 1.1, 17], [-40.5, 41.0, 1.2, 18],
	[-7.0, 44.0, 0.9, 19], [15.4, 45.0, 0.95, 20],
]
## Nisan: [x, z, putaran, bentuk]. Bentuk 0 papan batu, 1 salib kayu, 2 tiang pendek.
const NISAN: Array = [
	[-24.0, -16.5, 0.06, 1], [-20.5, -16.8, -0.1, 0], [-17.0, -16.4, 0.05, 1], [-10.4, -17.0, 0.14, 1], [-6.2, -17.6, 0.0, 0], [-2.0, -16.6, -0.12, 1], [6.0, -16.9, 0.08, 1], [9.6, -16.4, -0.05, 0], [13.5, -17.0, 0.1, 1], [18.0, -16.5, -0.14, 1],
	[-22.5, -20.6, -0.12, 1], [-18.5, -20.2, 0.09, 1], [-14.6, -20.8, 0.02, 2], [-4.6, -20.9, 0.16, 1], [7.4, -20.7, -0.08, 0], [11.6, -20.4, 0.11, 1], [16.2, -20.4, -0.04, 1], [19.4, -20.3, 0.13, 0],
	[-24.4, -24.8, 0.05, 0], [-20.2, -24.4, -0.09, 1], [-16.4, -25.0, 0.12, 1], [8.2, -25.0, 0.1, 1], [21.0, -24.2, 0.07, 1],
	# Yang digantung dikubur di kaki bukitnya, tanpa nama.
	[21.4, 26.2, 0.1, 1], [23.8, 25.4, -0.08, 1], [26.4, 25.0, 0.05, 1], [20.0, 34.6, -0.12, 1], [22.4, 35.6, 0.07, 1],
	[-22.0, -29.0, 0.09, 1], [-9.8, -28.6, -0.06, 1], [-13.0, -27.0, 0.06, 0], [-19.0, -33.4, 0.1, 1], [-24.0, -33.0, -0.05, 2], [21.0, -33.6, -0.1, 0], [10.0, -34.4, 0.08, 1],
]
## Tangga kecil keluar dari liang.
const TANJAKAN: Array = [Vector2(-24.0, 29.6), 4]


## Dinding beserta lubangnya menjadi balok.
static func _tembok(m: MedanBesar, d: Array) -> void:
	var lubang: Array = (d[7] as Array).duplicate()
	lubang.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var y: float = float(d[4])
	var puncak: float = y + float(d[5])
	var mulai: float = float(d[2])
	for l: Array in lubang:
		var a: float = float(l[0]) - float(l[1]) * 0.5
		_ruas(m, d, mulai, a, y, puncak)
		mulai = float(l[0]) + float(l[1]) * 0.5
		_ruas(m, d, a, mulai, y + float(l[2]), puncak)
	_ruas(m, d, mulai, float(d[3]), y, puncak)


static func _ruas(m: MedanBesar, d: Array, dari: float, sampai: float, y0: float, y1: float) -> void:
	if sampai - dari < 0.02:
		return
	var tengah: float = (dari + sampai) * 0.5
	if d[0] == "x":
		m.kotak(Vector2(tengah, float(d[1])), Vector2(sampai - dari, float(d[6])), y0, y1)
	else:
		m.kotak(Vector2(float(d[1]), tengah), Vector2(float(d[6]), sampai - dari), y0, y1)


static func _petak(m: MedanBesar, r: Rect2, y0: float, y1: float) -> void:
	if r.size.x > 0.01 and r.size.y > 0.01:
		m.kotak(r.get_center(), r.size, y0, y1)


## Sepetak tanah dikurangi lubang-lubangnya.
static func _ukir(m: MedanBesar, r: Rect2, y0: float, y1: float, lubang: Array) -> void:
	var isi: Array[Rect2] = [r]
	for h: Rect2 in lubang:
		var baru: Array[Rect2] = []
		for a: Rect2 in isi:
			var i: Rect2 = a.intersection(h)
			if not i.has_area():
				baru.append(a)
				continue
			for s: Rect2 in [Rect2(a.position, Vector2(a.size.x, i.position.y - a.position.y)), Rect2(a.position.x, i.end.y, a.size.x, a.end.y - i.end.y),
					Rect2(a.position.x, i.position.y, i.position.x - a.position.x, i.size.y), Rect2(i.end.x, i.position.y, a.end.x - i.end.x, i.size.y)]:
				if s.size.x > 0.001 and s.size.y > 0.001:
					baru.append(s)
		isi = baru
	for a: Rect2 in isi:
		_petak(m, a, y0, y1)


## Tinggi bukit di satu titik, di atas tanah sekitarnya.
static func gunduk(p: Vector2) -> float:
	var y: float = 0.0
	for b: Array in BUKIT:
		y = maxf(y, float(b[3]) * clampf((float(b[2]) - p.distance_to(b[0])) / (float(b[2]) - float(b[1])), 0.0, 1.0))
	return y


## Tinggi tanah halaman di satu titik.
static func tanah(p: Vector2) -> float:
	return (MAKAM if p.y < TERAS_Z else TENGAH) + gunduk(p)


## Celah tangga di tepi teras.
static func celah_teras() -> Array[Rect2]:
	var r: Array[Rect2] = []
	var dalam: float = float(ANAK_TERAS - 1) * ANAK_DALAM
	for x: float in TANGGA_TERAS:
		r.append(Rect2(x - 1.5, TERAS_Z - dalam, 3.0, dalam))
	return r


## Tempat bernama di halaman, atau kosong.
static func daerah(p: Vector2) -> String:
	for id: String in DAERAH:
		if (DAERAH[id][1] as Rect2).has_point(p):
			return id
	return ""


## Letak pintu: {pusat, sumbu, lebar, tinggi, y, tebal}.
static func pintu(id: String) -> Dictionary:
	if id == "gerbang":
		return {"pusat": GERBANG, "sumbu": "x", "lebar": GERBANG_LEBAR, "tinggi": 3.9, "y": TENGAH, "tebal": 1.0}
	for daftar: Array in [DINDING, LUAR]:
		for d: Array in daftar:
			for l: Array in d[7]:
				if l[3] == id:
					return {"pusat": Vector2(float(l[0]), float(d[1])) if d[0] == "x" else Vector2(float(d[1]), float(l[0])), "sumbu": d[0], "lebar": float(l[1]), "tinggi": float(l[2]), "y": float(d[4]), "tebal": float(d[6])}
	return {}


static func bangun() -> MedanBesar:
	var m: MedanBesar = MedanBesar.new()
	# Tanah halaman dengan ruang bawah tanah, corong, dan liangnya digali.
	var h: Rect2 = HALAMAN.grow(2.0)
	_ukir(m, h, -1.0, TENGAH, GALIAN)
	for r: Rect2 in BERTUTUP:
		_petak(m, r, LANGIT, TENGAH)
	# Lubang antara corong dan kamar mayat hanya setinggi 2,6 m.
	_petak(m, Rect2(-18.3, 2.6, 0.6, 2.8), 2.6, TENGAH)
	_petak(m, Rect2(14.2, -3.0, 3.5, 3.6), -1.0, TENGAH)
	_petak(m, LUBANG, -1.0, LUBANG_Y)
	_teras(m, h)
	_bangunan_luar(m)
	for i: int in int(TANJAKAN[1]):
		var o: Vector2 = TANJAKAN[0]
		_petak(m, Rect2(o.x - 0.5 * float(i + 1), o.y - 0.9, 0.5, 1.8), LUBANG_Y, TENGAH - 0.24 * float(i + 1))
	# Lantai tengah dan lantai atas, dengan lubang tangganya.
	for l: Array in [[TENGAH, TURUN_X], [ATAS, NAIK_X]]:
		var y: float = l[0]
		var x: Vector2 = l[1]
		var akhir: float = TANGGA_Z + float(ANAK) * ANAK_DALAM
		_petak(m, Rect2(-17.7, -10.7 if y > 5.0 else -3.0, x.x + 17.7, 21.4 if y > 5.0 else 13.7), y - 0.4, y)
		_petak(m, Rect2(x.y, -10.7 if y > 5.0 else -3.0, 17.7 - x.y, 21.4 if y > 5.0 else 13.7), y - 0.4, y)
		_petak(m, Rect2(x.x, -10.7, x.y - x.x, TANGGA_Z + 10.7), y - 0.4, y)
		_petak(m, Rect2(x.x, akhir, x.y - x.x, 10.7 - akhir), y - 0.4, y)
	for i: int in ANAK:
		var z: float = TANGGA_Z + float(i) * ANAK_DALAM
		_petak(m, Rect2(TURUN_X.x, z, TURUN_X.y - TURUN_X.x, ANAK_DALAM), -1.0, TENGAH - ANAK_NAIK * float(i + 1))
		_petak(m, Rect2(NAIK_X.x, z, NAIK_X.y - NAIK_X.x, ANAK_DALAM), TENGAH, TENGAH + ANAK_NAIK * float(i + 1))
	_petak(m, PEMISAH_TANGGA, TENGAH - 0.5, ATAS + 1.0)
	_petak(m, Rect2(NAIK_X.x, TANGGA_Z - 0.2, NAIK_X.y - NAIK_X.x, 0.2), ATAS, ATAS + 1.0)
	# Di bawah bordes atas.
	_petak(m, Rect2(10.3, 7.3, 7.4, 3.4), TENGAH, TENGAH + LANGIT)
	for p: Array in PERANCAH:
		_petak(m, p[0], float(p[1]) - float(p[2]), p[1])
	_kota(m)
	for d: Array in DINDING:
		_tembok(m, d)
	for d: Array in LUAR:
		_tembok(m, d)
	_ukir(m, GEDUNG, TERITIS, TAK_TERPANJAT, [GEDUNG.grow(-0.6)])
	# Langit-langit ruangan atas yang tidak setinggi atap, supaya kamera tidak menembusnya.
	for id: String in ["dosen", "arsip", "kakus_atas", "tangga_atas"]:
		_petak(m, RUANG[id]["kotak"], TERITIS - 0.2, TERITIS + 0.1)
	# Atap miring dianggap bertingkat.
	for i: int in 3:
		var y: float = TERITIS + 0.4 + 2.4 * float(i)
		for s: float in [-1.0, 1.0]:
			_petak(m, Rect2(-18.3, minf(s * (11.0 - 3.7 * float(i)), s * (7.3 - 3.7 * float(i))), 36.6, 3.7), y, y + 0.6)
	# Tembok halaman.
	var g: float = GERBANG_LEBAR * 0.5
	for r: Rect2 in [Rect2(-46, -39, 92, 1), Rect2(-46, 48, 46.0 + GERBANG.x - g, 1), Rect2(GERBANG.x + g, 48, 46.0 - GERBANG.x - g, 1), Rect2(-46, -39, 1, 88), Rect2(45, -39, 1, 88)]:
		_petak(m, r, TENGAH, TAK_TERPANJAT)
	_petak(m, Rect2(GERBANG.x - g, 48, GERBANG_LEBAR, 1), TENGAH + 3.9, TAK_TERPANJAT)
	for id: String in PERABOT:
		for p: Array in PERABOT[id]:
			_perabot(m, p, float(RUANG[id]["y"]))
	for p: Array in LUAR_BENDA:
		_perabot(m, p, tanah(p[1]))
	for p: Array in POHON:
		var y: float = tanah(Vector2(p[0], p[1]))
		_segi(m, Vector2(p[0], p[1]), 0.36 * float(p[2]), y, y + 5.0)
	for n: Array in NISAN:
		var y: float = tanah(Vector2(n[0], n[1]))
		m.kotak(Vector2(n[0], n[1]), Vector2(0.7, 0.24), y, y + 0.95, float(n[2]))
	return m


## Teras makam, bukit salju, lantai kapel, dan tangga turun ke kripta.
static func _teras(m: MedanBesar, h: Rect2) -> void:
	var celah: Array = celah_teras()
	celah.append(TURUN_KRIPTA)
	_ukir(m, Rect2(h.position, Vector2(h.size.x, TERAS_Z - h.position.y)), TENGAH, MAKAM, celah)
	for r: Rect2 in celah_teras():
		for i: int in ANAK_TERAS - 1:
			_petak(m, Rect2(r.position.x, TERAS_Z - float(i + 1) * ANAK_DALAM, r.size.x, ANAK_DALAM), TENGAH, TENGAH + ANAK_NAIK * float(i + 1))
	_ukir(m, RUANG["kapel"]["kotak"], MAKAM, KAPEL, [TURUN_KRIPTA])
	var dalam: float = TURUN_KRIPTA.size.y / float(ANAK_KRIPTA)
	for i: int in ANAK_KRIPTA - 1:
		_petak(m, Rect2(TURUN_KRIPTA.position.x, TURUN_KRIPTA.end.y - float(i + 1) * dalam, TURUN_KRIPTA.size.x, dalam), -1.0, KAPEL * (1.0 - float(i + 1) / float(ANAK_KRIPTA)))
	# Pagar batu di tiga sisi lubang tangganya.
	_petak(m, Rect2(TURUN_KRIPTA.position.x - 0.24, TURUN_KRIPTA.position.y - 0.24, 0.24, TURUN_KRIPTA.size.y + 0.24), MAKAM, KAPEL + 0.95)
	_petak(m, Rect2(TURUN_KRIPTA.end.x, TURUN_KRIPTA.position.y - 0.24, 0.24, TURUN_KRIPTA.size.y + 0.24), MAKAM, KAPEL + 0.95)
	_petak(m, Rect2(TURUN_KRIPTA.position.x, TURUN_KRIPTA.position.y - 0.24, TURUN_KRIPTA.size.x, 0.24), MAKAM, KAPEL + 0.95)
	for b: Array in BUKIT:
		var alas: float = MAKAM if (b[0] as Vector2).y < TERAS_Z else TENGAH
		var n: int = ceili(float(b[3]) / 0.1)
		for i: int in n:
			_segi(m, b[0], lerpf(float(b[2]), float(b[1]), (float(i) + 0.5) / float(n)), alas, alas + float(b[3]) * float(i + 1) / float(n), 14)


## Lantai, atap, dan dinding bangunan di halaman yang tidak tertulis di DINDING.
static func _bangunan_luar(m: MedanBesar) -> void:
	for isi: Array in [["bangsal", 4.4, 7.8], ["cuci", 3.6, 5.8], ["gubuk", 3.0, 5.0], ["es", 3.4, 5.4]]:
		var r: Rect2 = RUANG[isi[0]]["kotak"]
		_petak(m, r.grow(0.6), TENGAH - 0.2, LUAR_Y)
		_petak(m, r.grow(0.6), LUAR_Y + float(isi[2]) - 0.3, LUAR_Y + float(isi[2]))
		_ukir(m, r.grow(0.6), LUAR_Y + float(isi[1]) - 0.1, TAK_TERPANJAT, [r])
	# Rumah es: dindingnya melingkar, kecuali di pintunya.
	var pusat: Vector2 = (RUANG["es"]["kotak"] as Rect2).get_center()
	var jari: float = float(RUANG["es"]["jari"]) + 0.3
	for i: int in 18:
		var s: float = PI + TAU * (float(i) + 0.5) / 18.0
		if absf(angle_difference(s, PI)) > 0.25:
			m.kotak(pusat + Vector2.from_angle(s) * jari, Vector2(0.6, TAU * jari / 18.0 + 0.24), LUAR_Y, TAK_TERPANJAT, s)
	for w: Array in RERUNTUHAN:
		var a: Vector2 = w[0]
		var b: Vector2 = w[1]
		for i: int in 3:
			var p: Vector2 = a.lerp(b, (float(i) + 0.5) / 3.0)
			var y: float = tanah(p)
			m.kotak(p, Vector2(a.distance_to(b) / 3.0, float(w[2])), y - 0.2, y + lerpf(float(w[3]), float(w[4]), (float(i) + 0.5) / 3.0), (b - a).angle())
	# Kepala pintu kapel, lalu gapura.
	_petak(m, Rect2(-1.5, -22.2, 3.0, 0.6), KAPEL + 3.4, KAPEL + 8.0)
	for s: float in [-1.0, 1.0]:
		_petak(m, Rect2(GAPURA.x + s * 2.35 - 0.55, GAPURA.y - 0.55, 1.1, 1.1), TENGAH, TENGAH + 4.6)
	_petak(m, Rect2(GAPURA.x - 1.8, GAPURA.y - 0.45, 3.6, 0.9), TENGAH + 3.5, TENGAH + 5.0)
	# Selasar: tiang, dinding pendek, dan atapnya.
	for x: float in TIANG_SELASAR:
		for z: float in [SELASAR.position.y + 0.2, SELASAR.end.y - 0.2]:
			m.kotak(Vector2(x, z), Vector2(0.44, 0.44), TENGAH, TENGAH + 3.2)
	for z: float in [SELASAR.position.y + 0.2, SELASAR.end.y - 0.2]:
		for i: int in [0, 2]:
			_petak(m, Rect2(TIANG_SELASAR[i], z - 0.13, TIANG_SELASAR[i + 1] - TIANG_SELASAR[i], 0.26), TENGAH, TENGAH + 0.8)
	_petak(m, SELASAR.grow_individual(0.0, 0.4, 0.0, 0.4), TENGAH + 3.2, TENGAH + 3.6)
	# Kandang kereta: tiang depan, dinding samping, dan atap.
	for i: int in 4:
		m.kotak(Vector2(lerpf(KANDANG.position.x + 0.2, KANDANG.end.x - 0.2, float(i) / 3.0), KANDANG.position.y + 0.2), Vector2(0.3, 0.3), TENGAH, TENGAH + 3.6)
	for x: float in [KANDANG.position.x, KANDANG.end.x]:
		_petak(m, Rect2(x - 0.1, KANDANG.position.y, 0.2, KANDANG.size.y), TENGAH, TENGAH + 3.0)
	_petak(m, KANDANG.grow_individual(0.4, 0.5, 0.4, 0.0), TENGAH + 3.2, TENGAH + 3.6)


## Jalan kecil di luar gerbang. Celah di antara rumahnya lebih sempit dari badan.
static func _kota(m: MedanBesar) -> void:
	_petak(m, KOTA.grow(2.0), -1.0, TENGAH)
	for r: Array in KOTA_RUMAH:
		_petak(m, r[0], TENGAH, TAK_TERPANJAT)
	_petak(m, Rect2(KOTA.position.x - 2.0, KOTA.end.y, KOTA.size.x + 4.0, 1.0), TENGAH, TAK_TERPANJAT)


static func _segi(m: MedanBesar, p: Vector2, r: float, y0: float, y1: float, sisi: int = 8) -> void:
	var t: PackedVector2Array = PackedVector2Array()
	for k: int in sisi:
		t.append(p + Vector2.from_angle(TAU * (float(k) + 0.5) / float(sisi)) * r)
	m.tambah(t, y0, y1)


static func _perabot(m: MedanBesar, p: Array, y: float) -> void:
	var u: Vector3 = p[3]
	if u == Vector3.ZERO:
		return
	if p[0] in ["pilar", "tong", "bejana", "sumur", "tungku", "ember", "alas_bendera", "roda_hukum", "tiang_lentera", "lilin_tinggi", "unggun", "patung", "raksasa", "bak_balsam", "kuali", "anglo", "meja_putar", "pilar_tulang", "tiang_patah", "bola_dunia"]:
		_segi(m, p[1], u.x * 0.5, y, y + u.y)
		return
	# Putaran di dunia berlawanan arah dengan putaran di bidang x z.
	m.kotak(p[1], Vector2(u.x, u.z), y, y + u.y, -float(p[2]))
	if p[0] == "tiang_gantung":
		for i: int in 5:
			var kiri: Vector2 = (p[1] as Vector2) + Vector2(-u.x * 0.5 - 0.17 - 0.34 * float(i), 0.0)
			m.kotak(kiri, Vector2(0.34, 1.6), y, y + u.y - 0.25 * float(i + 1))


## Nama tempatnya untuk ditulis di catatan murid.
static func nama_tempat(p: Vector3) -> String:
	var r: String = ruang(p)
	if r != "halaman":
		var n: String = RUANG[r]["nama"]
		return n if n != "" else ("Corong mayat" if r == "corong" else "Kota" if r == "kota" else "Lorong" if r.begins_with("lorong") else "Tangga")
	var d: String = daerah(Vector2(p.x, p.z))
	return str(DAERAH[d][0]) if d != "" else "Halaman"


## Ruangan tempat sebuah titik berada, atau "halaman".
static func ruang(p: Vector3) -> String:
	for id: String in RUANG:
		var r: Dictionary = RUANG[id]
		var y: float = float(r["y"])
		if not (r["kotak"] as Rect2).grow(0.31).has_point(Vector2(p.x, p.z)):
			continue
		if id == "tangga_bawah":
			if p.y < TENGAH - 0.1:
				return id
		elif id == "tangga":
			if p.y > TENGAH - 0.12 and p.y < ATAS - 0.1:
				return id
		elif id == "corong":
			if p.y < TENGAH - 0.1:
				return id
		elif id == "tangga_kripta":
			if p.y < KAPEL - 0.05:
				return id
		elif r.has("jari"):
			if absf(p.y - y) < 3.0 and Vector2(p.x, p.z).distance_to((r["kotak"] as Rect2).get_center()) < float(r["jari"]) + 0.31:
				return id
		elif p.y > y - 0.6 and p.y < y + (3.9 if y < ATAS else 9.0):
			return id
	return "halaman"
