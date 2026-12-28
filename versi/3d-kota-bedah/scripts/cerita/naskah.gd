extends RefCounted
## Semua kata di dalam cerita, dan aturan pindah tempat. Tidak ada tulisan cerita di
## berkas lain, supaya mudah dibaca dan diubah.

## Urutan tempat. Isi: berkas denah, berkas gambar, lalu kesulitannya: pengali kecepatan
## musuh, banyak musuh jarak dekat yang boleh menyerang bersamaan, pengali luka yang
## diterima pemain, dan pengali nyawa musuh. Dipasang oleh setel() di arena.gd. Kesulitan
## cerita diubah di sini, bukan di berkas musuhnya, supaya ruang latihan tidak ikut berubah.
const TEMPAT: Array = ["galeri", "bangsal", "lorong", "teater"]
const ISI: Dictionary = {
	"galeri": ["res://versi/3d-kota-bedah/scripts/sim/tempat/galeri.gd", "res://versi/3d-kota-bedah/scripts/view/tempat/galeri.gd", 1.0, 1, 1.0, 1.0],
	"bangsal": ["res://versi/3d-kota-bedah/scripts/sim/tempat/bangsal.gd", "res://versi/3d-kota-bedah/scripts/view/tempat/bangsal.gd", 1.0, 1, 0.85, 1.0],
	"lorong": ["res://versi/3d-kota-bedah/scripts/sim/tempat/lorong.gd", "res://versi/3d-kota-bedah/scripts/view/tempat/lorong.gd", 1.0, 1, 0.85, 0.85],
	"teater": ["res://versi/3d-kota-bedah/scripts/sim/teater.gd", "res://versi/3d-kota-bedah/scripts/view/panggung.gd", 1.05, 1, 0.85, 0.85],
}

const PEMBUKA: Array[String] = [
	"Musim dingin. Mereka menggantungmu waktu subuh.",
	"Siangnya kau sudah jadi bahan pelajaran. Dagingmu dilepas dari tulang di depan empat ratus penonton.",
	"Mereka memakai cairan baru, supaya kau tidak busuk dan bisa dipakai lagi besok.",
	"Lalu gerbang gedung dikunci dari luar, dan tidak ada yang datang lagi.",
	"Malam ini kau bangun.",
]

## Yang bisa diperiksa. Tiap baris satu halaman.
const BENDA: Dictionary = {
	"alas_kosong": ["Alas pajanganmu. Pakunya tercabut dari dalam.", "Di debunya ada bekas dua telapak kakimu, dan di sebelahnya jejak basah. Bentuknya tanganmu juga, tapi tanpa tulang."],
	"papan_nama": ["KSATRIA. Umur kira-kira tiga puluh. Digantung karena mengkhianati sumpahnya. Tulang lengkap.", "Namanya digores orang sampai hilang. Kau tidak ingat apakah itu perbuatanmu."],
	"lukisan": ["Pelajaran anatomi. Semua dokter menatap pelukisnya. Tidak ada yang menatap mayatnya.", "Yang terbaring di meja itu kau. Pelukisnya memberimu wajah yang tenang. Baik sekali dia."],
	"pintu_galeri": ["Gagangnya basah dan hangat. Sesuatu lewat sini sebelum kau."],
	"toples_pecah": ["Toples setinggi orang. Labelnya: DAGING KSATRIA. JANGAN DIBUKA.", "Pecahannya terlempar keluar. Kacanya dipukul dari dalam."],
	"ranjang_kosong": ["Sabuk pengikatnya masih terkunci semua.", "Yang diikat di sini tidak membukanya. Ia mengalir lewat sela-selanya."],
	"catatan_perawat": ["\"Hari ke-9. Uapnya membuat pasien tenang.\"", "\"Hari ke-20. Uapnya membuat pasien tertawa.\"", "\"Hari ke-31. Aku juga.\""],
	"pintu_bangsal": ["Ada bekas telapak tangan di setiap papan pintunya, makin ke atas makin tinggi. Ia sedang belajar berdiri."],
	"peti_bernama": ["Peti ini sudah diberi nama, tapi masih kosong. Tanggalnya minggu depan.", "Para pencuri mayat tidak menunggu orang mati. Mereka memesan."],
	"buku_catatan": ["\"Diterima: satu ksatria, utuh. Dibayar: dua belas keping.\"", "\"Dipecah menjadi tulang dan daging. Dicatat sebagai DUA barang.\"", "\"Barang kedua hilang dari toplesnya. Jangan beri tahu yang lain.\""],
	"katrol": ["Lewat lubang ini jasad dinaikkan langsung ke meja bedah, supaya penonton tidak melihat dari mana datangnya.", "Talinya masih basah. Ada yang memanjatnya."],
	"pintu_teater": ["Pintu ke teater. Kuncinya selalu dibawa Kepala Ahli Bedah."],
	"meja_bedah": ["Di sinilah kau dipisah. Kayunya masih menyimpan bentuk punggungmu."],
	"penonton": ["Kerangka-kerangka itu dipasang supaya penonton ingat mati. Tulisan di benderanya: PULVIS ET UMBRA SUMUS. Kita cuma debu dan bayangan.", "Beberapa sudah kehilangan tulang kakinya. Belum lama."],
	"buku_pelajaran": ["\"Tulang memberi bentuk. Daging memberi kehendak.\"", "\"Pertanyaan untuk murid: kalau keduanya dipisah, yang mana orangnya?\""],
	"gerbang": ["Gerbang keluar. Di baliknya turun salju."],
}

## Dialog tokoh. Kunci "id_tempat" lebih dulu, lalu "id". Isi: [pertama kali, berikutnya].
const DIALOG: Dictionary = {
	"juru_bendera": [
		["Akhirnya. Ada juga yang turun sendiri.", "Aku penjaga bendera. Kakiku dibaut ke kayu ini, jadi jangan minta aku ikut.",
			"Cairan mereka namanya Balsam Abu. Gunanya supaya mayat tidak busuk. Ternyata yang tidak busuk juga tidak lupa.",
			"Dagingmu bangun duluan. Ia merangkak lewat sini, masih mencari bentuknya. Aku panggil, ia tidak menoleh. Telinganya sudah turun ke leher.",
			"Ini pedangmu. Mereka memajangnya supaya kau kelihatan gagah. Sekarang pakailah.",
			"Kalau senjata mereka berkilat, tangkis saat itu juga. Atau melesat. Kau sudah pernah mati karena terlambat."],
		["Gerbang keluarnya ada di teater, di seberang meja tempat kau dibelah.", "Hati-hati di bangsal. Pasiennya sudah lama tidak dijenguk."],
	],
	"penggali_bangsal": [
		["Tenang. Aku tidak memukul barang yang pernah kujual.", "Ya, kau. Tulang dan daging, satu harga. Belakangan ternyata kalian dua barang. Rugi besar aku.",
			"Dagingmu lewat tadi. Sopan sekali. Setiap gagang pintu disentuhnya dulu, seperti orang yang ingat caranya tapi lupa untuk apa.",
			"Di bawah itu lorongku. Para ahli bedah menunggu kiriman di sana, dan sudah lama tidak ada kiriman. Kau paham maksudku.",
			"Nampanku boleh dilihat, jangan disentuh. Semuanya sudah dipesan. Lain kali kita main."],
		["Lorongnya di balik pintu itu. Jangan sentuh petinya. Sudah ada yang punya."],
	],
	"penggali_lorong": [
		["Jadi ia mati juga. Kepala Ahli Bedah bilang tangan cuma alat, makanya ia terus menambah alat.",
			"Di atas sana teaternya. Dagingmu sudah sampai. Dari tadi aku dengar ia jatuh, lalu bangun lagi.",
			"Satu hal, gratis. Ia tidak merasa mencuri badanmu. Menurutnya, kau yang membawa lari tulangnya."],
		["Naik saja. Aku tunggu di sini. Apa pun yang turun nanti, pasti laku."],
	],
	"penggali_belum": [["Ssst. Kepala Ahli Bedah belum pulang. Kunci teaternya selalu di pinggangnya.", "Begitu kau dekati tangga itu, ia pasti datang. Dari belakangmu. Aku menonton dari sini saja."], ["Kuncinya di pinggangnya. Ia datang kalau tangganya kau dekati."]],
}

## Kata pertama Juru Bendera sesudah pemain mati dan digantung lagi.
const KEMBALI: Array = [
	["Kembali lagi. Mereka menggantungmu lebih rapi kali ini.", "Pedangmu kusimpan. Ambil."],
	["Kau tahu apa bedanya kau dengan yang lain di sini? Yang lain sudah berhenti mencoba.", "Ini pedangmu."],
	["Aku mulai hafal bunyi tulangmu jatuh.", "Ayo. Sekali lagi."],
	["Dagingmu tadi berhenti di depanku. Lama. Kurasa ia menunggumu.", "Ini pedangmu."],
]

const PENUTUP: Array[String] = [
	"Dagingmu berhenti mencari bentuk.",
	"Tulang yang dipinjamnya jatuh satu per satu, dan penonton di atas kembali diam.",
	"Gerbangnya terbuka. Di luar turun salju, dan kota masih tidur.",
	"Tidak ada lagi di dalam sana yang ingat seperti apa wajahmu.",
	"Termasuk kau.",
]

const TERKUNCI: Dictionary = {
	"galeri": "Tanganmu kosong. Jangan keluar tanpa pedang.",
	"bangsal": "Masih ada yang bergerak di belakangmu.",
	"lorong": "Terkunci. Kuncinya ada di Kepala Ahli Bedah.",
	"teater": "Gerbangnya tidak akan terbuka selama ia masih berdiri.",
}

const TUJUAN: Dictionary = {
	"galeri": "Temui penjaga bendera",
	"galeri_pedang": "Cari pintu keluar",
	"bangsal": "Tembus bangsal sampai pintu di ujung",
	"lorong": "Rebut kunci teater",
	"lorong_kunci": "Naik ke teater",
	"teater": "Ambil kembali jalan keluarmu",
	"teater_bebas": "Keluar lewat gerbang",
}


static func dialog(id: String, tempat: String, sudah_pernah: bool) -> Array:
	var kunci: String = "%s_%s" % [id, tempat] if DIALOG.has("%s_%s" % [id, tempat]) else id
	return DIALOG[kunci][1 if sudah_pernah else 0] if DIALOG.has(kunci) else []


static func nama(id: String) -> String:
	return {"juru_bendera": "Juru Bendera", "penggali": "Si Penggali"}.get(id, "")
