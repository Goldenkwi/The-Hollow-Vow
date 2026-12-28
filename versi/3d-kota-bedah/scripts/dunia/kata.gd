extends RefCounted
## Semua kata di dunia terbuka: pembuka, penutup, benda yang bisa diperiksa, dan tokohnya.
## Nama ruangan, pintu, dan kunci ada di denah.gd, sedangkan cangkokan di cangkok.gd.

const PEMBUKA: Array[String] = [
	"Musim dingin tahun ketiga sejak tanahnya tidak mau mencair. Mereka menggantungmu waktu subuh.",
	"Sekolah bedah membeli badanmu sebelum talinya dipotong. Dua belas keping, tulang dan daging jadi satu.",
	"Siangnya dagingmu dilepas di depan para murid. Tulangnya disimpan di bawah tanah, untuk pelajaran besok.",
	"Besoknya tidak ada pelajaran. Gerbang dikunci dari luar, dan guru-gurunya mulai saling membedah.",
	"Malam ini kau bangun di tempat mayat.",
]

## Empat akhir, dipilih pemain dengan berjalan sendiri: sampai ke ujung jalan, mengetuk pintu
## orang, menggenggam tangan Pasien Kedua Belas, atau tidak membunuh siapa-siapa di gerbang.
const AKHIR: Dictionary = {
	"pulang": {"nama": "YANG PULANG TANPA WAJAH", "kata": [
		"Jalannya lurus, dan tidak ada yang keluar rumah.",
		"Satu jendela terbuka sebentar. Orang di dalamnya melihatmu, lalu menutupnya pelan-pelan, supaya tidak berbunyi.",
		"Rumahmu ada di jalan ini, atau di jalan sesudahnya. Kau belum ingat yang mana.",
		"Tidak apa-apa. Kau tidak kedinginan, dan kau tidak capek.",
	]},
	"pinjaman": {"nama": "TUBUH PINJAMAN", "kata": [
		"Kau tidak kenal rumah ini. Badanmu yang kenal.",
		"Di dalam ada langkah kaki yang berhenti tepat di balik pintu.",
		"\"Pieter? Kau pulang?\"",
		"Kau tidak punya suara untuk bilang bukan.",
	]},
	"saksi": {"nama": "SAKSI TERAKHIR", "kata": [
		"Tangannya dingin, tapi ia menggenggam lebih dulu.",
		"\"Kali ini,\" katanya, \"mereka tidak bisa bilang kau sudah mati.\"",
		"Kalian jalan berdua. Dua pasang jejak di salju. Yang satu telapak kaki, yang satu tulang.",
	]},
	"utuh": {"nama": "KEMBALI UTUH", "kata": [
		"Kau ingat malam itu. Dua belas selimut, satu kereta, dan gerbang yang kau buka sendiri.",
		"Kau tidak mengkhianati siapa-siapa.",
		"Di ujung jalan ada jendela yang terbuka. Orang di dalamnya melihatmu.",
		"Ia tidak menutupnya.",
	]},
}
## Ditambahkan di depan menurut bagian badan yang dipakai mengetuk.
const KETUKAN: Dictionary = {
	"lengan": "Tanganmu mengetuk tiga kali sebelum kau sempat memutuskan.",
	"kaki": "Kakimu berhenti di depan pintu ini sendiri, seperti kaki orang yang pulang tiap malam.",
	"rusuk": "Ada yang mengetuk dari dalam dadamu, tiga kali. Pintunya menjawab.",
	"rahang": "Rahangmu menyebut satu nama. Kau tidak kenal nama itu.",
	"rahang_lonceng": "Lonceng di rahangmu berbunyi. Dulu ada murid yang minta lonceng itu, supaya ibunya bisa mendengar kalau ia pulang.",
}
## Ditambahkan bila Pasien Kedua Belas ikut melihat, dan bila badannya bukan semua miliknya.
const AKHIR_SAKSI: String = "Yang kedua belas berjalan di sebelahmu. Ia menghitung langkahmu keras-keras, supaya ada yang mencatat."
const AKHIR_CANGKOK: String = "Yang berjalan keluar tidak utuh satu orang. Ada %s di badanmu yang masih ingat pemilik lamanya."
const ANGKA: Array[String] = ["", "satu bagian", "dua bagian", "tiga bagian", "empat bagian"]

## Yang bisa diperiksa. Tiap baris satu halaman.
const BENDA: Dictionary = {
	"ranjang_batu": ["Mejamu. Batunya masih menyimpan garis punggungmu.", "Ada tali kecil di jempol kakimu tadi. Tulisannya: BAHAN No. 17. Tulang saja."],
	"tumpukan": ["Tanah di luar terlalu keras untuk menggali. Jadi mereka menumpuknya di sini, dan bilang sementara.", "Yang paling bawah sudah tiga musim dingin menunggu."],
	"ceruk": ["Ceruk untuk guru-guru lama. Nama mereka dipahat rapi.", "Di sebelahnya ada ceruk kosong. Namanya sudah dipahat juga, tapi orangnya masih hidup. Kepala Ahli Bedah."],
	"corong": ["Corong mayat. Kiriman malam diluncurkan dari halaman, supaya murid tidak melihat dari mana datangnya.", "Papannya licin oleh es. Naik lewat sini tidak bisa. Turun gampang sekali."],
	"tong": ["Balsam Abu. Gunanya supaya mayat tidak busuk.", "Satu tong bocor ke tanah, dan sejak itu tidak ada yang tumbuh di halaman. Yang mati di sana juga tidak selesai mati."],
	"papan_kunci": ["Papan kunci penjaga. Setiap kunci punya pita sendiri, dan warnanya sama dengan pita di gemboknya.", "Semua pakunya kosong. Lab: \"dipinjam guru anatomi\". Depan: \"tertinggal di meja lab\". Aula: \"tidak dipakai lagi. Disegel\"."],
	"maklumat": ["\"Murid dilarang keluar sesudah lonceng malam. Murid dilarang menamai bahan. Murid dilarang menjadi bahan.\"", "Baris terakhir ditambahkan belakangan, dengan tangan yang gemetar."],
	"pintu_depan": ["Pintu depan. Goresan di papannya semua dari dalam."],
	"buku_murid": ["\"Hari ke-9. Guru bilang tangan cuma alat. Alat yang rusak boleh diganti.\"", "\"Hari ke-20. Tangan Pieter diganti. Ia bisa mengangkat meja sendirian. Ia tidak lagi menyahut kalau dipanggil Pieter.\"", "\"Hari ke-31. Besok giliranku. Aku minta yang berlonceng, supaya ibuku bisa mendengar kalau aku pulang.\""],
	"papan_gambar": ["Pelajaran terakhir masih tergambar di papan. Bagian yang boleh ditukar diberi angka. Satu lengan, dua kaki, tiga rusuk, empat rahang.", "Di bawahnya ada pertanyaan untuk murid. \"Kalau semuanya sudah diganti, siapa yang pulang?\""],
	"bejana": ["Bejana Balsam. Yang mengapung di dalamnya menoleh waktu kau lewat.", "Labelnya: MURID TAHUN KEDUA. JANGAN DIBERI NAMA."],
	"lubang_kakus": ["Lubangnya jatuh langsung ke ruang bawah tanah. Dari bawah terdengar kunyahan."],
	"liang": ["Liang tempat sekolah membuang sisa pelajaran. Waktu tanahnya masih mau digali, liang ini tiga kali lebih dalam.", "Sekarang isinya sudah hampir setinggi bibirnya."],
	"gantungan": ["Dua tali. Yang kiri punyamu. Simpulnya masih rapi.", "Papan dakwaanmu dipatahkan jadi tiga, lalu kayunya dipakai lagi. Yang tersisa di sini berbunyi: BERDIRI DI ANTARA.", "Dari atas sini sekolahnya kelihatan jelas. Kau ingat sempat berpikir bangunannya indah."],
	"sumur": ["Airnya beku sampai dasar. Di bawah esnya ada wajah yang menghadap ke atas.", "Embernya diikat rantai, bukan tali. Ada yang pernah memanjat keluar."],
	"dinding_biara": ["Sisa biara. Dulu tempat ini rumah sakit untuk orang miskin, dirawat para suster.", "Lalu sekolah membeli tanahnya, bangunannya, dan pasien-pasiennya. Para suster tidak ikut dijual. Mereka menolak pergi."],
	"nisan_sendiri": ["Namanya digores sampai hilang. Di bawahnya terbaca: KSATRIA. DIGANTUNG KARENA MENGKHIANATI SUMPAHNYA.", "Kuburnya kosong. Mereka tidak pernah berniat mengisinya."],
	"pohon_lonceng": ["Lonceng kecil di dahan mati. Suster menggantungnya di dekat orang sakit, supaya yang masih hidup bisa memanggil.", "Tidak ada angin. Loncengnya baru saja berhenti bergoyang."],
	"surat_dosen": ["\"Rekan-rekan. Dagingnya kabur dari toplesnya. Dua hari ini ia mengambil tulang siapa saja yang tidak dijaga.\"", "\"Kalau kalian melepas bagian badan, jangan ditinggal. Ia akan memakainya, dan ia akan lebih kuat.\""],
	"potret": ["Kepala Ahli Bedah, dilukis sebelum ia menambah tangannya. Senyumnya dijahit belakangan, di kanvasnya."],
	"kursi_aula": ["Kursi untuk menilai ujian. Sandarannya dari tulang belakang tiga puluh murid terbaik.", "Dudukannya masih hangat."],
	"kakus_guru": ["Kakus guru. Lubangnya sama saja, tapi papannya dihaluskan."],
	"gerbang": ["Gerbang sekolah. Rantainya dipasang dari luar oleh orang kota.", "Kuncinya disimpan orang yang paling tidak ingin keluar.", "Ada tulisan arang di batunya: KAMI BUKA KALAU LONCENG KAPEL BERBUNYI."],
	"raksasa": ["Tulang orang tertinggi di kota. Ia minta dikubur di laut, supaya tidak ada yang bisa membelinya.", "Sekolah membeli orang yang disuruh menguburnya."],
	"ruang_tunggu": ["Dua pasien yang disuruh menunggu. Yang satu memegang nomor antrean.", "Nomor empat belas. Papan di dinding berhenti di nomor sebelas."],
	"bak_balsam": ["Bak perendam. Tiga hari di sini, dan badan tidak akan busuk sampai kiamat.", "Yang di dalam sudah direndam tiga tahun. Kulitnya jadi seperti sepatu. Matanya masih basah."],
	"meja_kuliah": ["Meja untuk pelajaran umum. Penonton duduk melingkar, yang paling depan membawa sapu tangan.", "Di pinggirnya ada goresan jari, dari orang yang katanya sudah mati."],
	"kursi_ikat": ["Kursi untuk pasien yang berubah pikiran.", "Sabuknya aus di bagian dalam."],
	"pasien_dosen": ["Pekerjaan yang dibawa pulang. Dibelah dari dagu sampai pusar, lalu ditinggal makan malam.", "Makan malamnya juga masih di sini."],
	"meja_ujian": ["Perjamuan untuk murid yang lulus. Tahun itu tidak ada yang lulus.", "Piringnya tetap diisi."],
	"ranjang_pasien": ["Dua belas ranjang, sebelas pasien. Papan namanya hanya berisi nomor dan bagian yang bagus.", "\"No. 7. Lengan kanan.\" \"No. 9. Kedua mata.\" \"No. 10. Tidak ada. Pulangkan.\""],
	"altar_bangsal": ["Altarnya sengaja ditaruh di ujung ranjang, supaya yang sakit bisa ikut berdoa tanpa bangun.", "Para suster masih menyalakan lilinnya. Pasiennya tidak mati, jadi doanya juga tidak pernah selesai."],
	"kuali": ["Perban direbus supaya bisa dipakai lagi. Airnya sudah tidak diganti sejak musim dingin pertama.", "Apinya kecil, tapi ada yang rajin menambah kayu.", "Di dinding, daftar cucian: \"Nomor dua belas. Cuci terpisah. Cuci lagi. Jangan dikembalikan.\""],
	"jemuran": ["Sprei yang membeku sebelum sempat kering. Kalau disentuh, bunyinya seperti papan.", "Ada bekas tangan di baliknya. Setinggi dada, dan masih basah."],
	"balok_es": ["Es dari kolam, untuk menyimpan mayat selama tanahnya beku. Yang datang duluan ada di bongkah paling dalam.", "Mejanya bisa diputar. Yang baru masuk dari pintu, yang lama digeser ke belakang. Tertib sekali."],
	"buku_penggali": ["\"Titipan tahun ini: dua ratus tiga belas. Dikubur: nol. Dijual lagi: seratus enam puluh.\"", "\"Satu ksatria, dua belas keping. Kuitansinya kutinggal di Rumah Tulang. Yang menyusun di sana tidak suka diganggu.\""],
	"kuda": ["Kuda penarik kereta jenazah. Tidak ada yang melepas talinya, jadi ia mati sambil berdiri menunggu.", "Mangkuk makannya diisi salju."],
	"daftar_antre": ["Antrean kubur. Tiap peti diberi nomor, dan keluarganya disuruh kembali musim semi.", "Musim seminya tidak datang. Beberapa peti sudah membuka tutupnya sendiri untuk bertanya."],
	"patung_guru": ["Guru-guru besar sekolah bedah. Pahatannya jujur: setiap tangan yang ditambahkan ikut dipahat.", "Makin ke dalam makin banyak. Guru terakhir punya lima."],
	"sarkofagus": ["Kepala suster pertama. Di batunya terpahat: DI SINI ORANG MISKIN TIDAK DIJUAL.", "Tutupnya bergeser, dan isinya sudah diambil. Ada bekas seretan ke arah Rumah Tulang."],
	"pilar_tulang": ["Waktu makamnya penuh, para suster menyusun tulang yang lama di sini. Yang panjang di bawah, kepalanya di atas, tidak ada yang dibedakan.", "Kau berdiri di antara orang-orang sebentukmu. Tidak ada yang menoleh. Rasanya hampir sopan."],
	"kolam": ["Kolam tempat memotong es. Balok yang tergores angka dipotong dari sini.", "Di bawahnya ada yang bergerak. Ia berhenti kalau kau berhenti."],
	"ranjang_dua_belas": ["Ranjang kedua belas. Ditaruh sendirian di depan altar, jauh dari yang lain.", "Sabuknya putus. Bukan dipotong. Ditarik dari dalam.", "Papan namanya: \"No. 12. Jangan diajak bicara. Ia mengaku melihat sesuatu.\"", "Bajunya tidak ada. Orang yang dipulangkan dibawakan bajunya. Yang ini dikirim ke Rumah Cuci."],
	"baju_dua_belas": ["Baju pasien, nomor XII. Digantung sendiri, tidak dicampur dengan cucian lain.", "Basah dan membeku lagi. Airnya bukan air kuali. Baunya seperti kolam.", "Nomornya sudah digosok berkali-kali, tapi tidak mau hilang.", "Kau melepasnya dari paku. Kainnya tetap berbentuk orang."],
	"balok_kosong": ["Bongkah ini kosong. Bentuk orang yang tidur di dalamnya masih tercetak, lengkap dengan jarinya.", "Di sisinya tergores XII. Esnya pecah dari dalam.", "Rantai meja putar turun ke lubang yang sama dengan air lelehannya. Arahnya ke kolam."],
	"papan_hitung": ["Papan hitung Si Penggali. Satu garis untuk satu kali mengantar.", "Garisnya sama banyak dengan jumlah kau mati."],
	"peti_ukur": ["Peti baru. Panjangnya pas, lebarnya pas. Seseorang mengukurmu waktu kau tidur.", "Belum dipaku. Mereka sabar."],
	"peti_tiruan": ["Petinya sudah terisi. Tulang orang lain, disusun persis seperti tulangmu, sampai pedang kayunya.", "Rupanya mereka mulai berlatih tanpa kau."],
	"lonceng": ["Menara lonceng para suster. Pintunya dipaku dari dalam, dan lampunya tidak pernah padam.", "Talinya baru saja bergerak. Loncengnya tidak berbunyi, seperti ada yang memegangi lidahnya."],
	"lonceng_diam": ["Loncengnya masih bergetar. Satu suara itu terdengar sampai ke kota.", "Di selatan, ada rantai yang jatuh ke salju."],
	"buku_beli": ["Buku pembelian. Ditulis rapi, seperti belanja dapur.", "\"No. 17. Ksatria. Dua belas keping. Dibayar hari Kamis. Kuitansi di Rumah Tulang.\"", "Kau digantung hari Jumat."],
	"alas_kosong": ["Alasnya kosong. Empat bautnya tergeletak rapi di lantai.", "Tidak ada yang dipotong. Cuma diputar."],
	"bilik_kosong": ["Biliknya terbuka. Di dalamnya ada selimut, remah roti, dan satu halaman buku catatan.", "\"Guru-gurunya berhenti mengajar di tengah kalimat. Aku keluar lewat selasar. Semua bagianku ikut.\""],
	"juru_kunci": ["Juru kunci sekolah, dibuang bersama sisa pelajaran tadi pagi. Kunci aulanya tidak ada.", "Di sarung tangannya menempel lilin merah. Sesudah ujian terakhir, aula tidak dikunci lagi. Disegel.", "Di sakunya ada salinan aturan. Satu baris ia garis dua kali: \"Ujian yang tidak sah wajib diulang. Dua surat keberatan cukup.\""],
	"kereta": ["Kereta jenazah. Di dalamnya bukan peti.", "Dua belas selimut, dilipat rapi, masing-masing diberi nomor. Ada yang menyiapkannya untuk orang hidup.", "Pintunya ditambal dengan sepotong papan dakwaan. Yang masih terbaca: YANG LEMAH."],
	"patung_terakhir": ["Guru terakhir. Lima tangan, dan semuanya menunjuk ke sekolah.", "Alasnya diganjal sepotong papan dakwaan supaya tidak miring. Bunyinya: DAN YANG MEMOTONG."],
	"perancah": ["Perancah tukang atap. Ia berhenti kerja waktu tahu apa yang disimpan di bawah atapnya.", "Jendela di atas papan itu tidak pernah diberi kaca. Arsipnya harus tetap dingin."],
	"daftar_hukuman": ["Daftar hukuman. Tiga ratus nama, dan yang menulis selalu tangan yang sama.", "Di sebelah tiap nama ada kolom kecil: bagian mana yang dipesan.", "Kolom punyamu diisi lebih dulu daripada kolom kesalahannya."],
	"buku_kepala": ["Buku pribadi Kepala Ahli Bedah. Tidak ditulis untuk dibaca orang.", "\"Ksatria itu belum mati waktu kubuka. Dagingnya kulepas hidup-hidup, jadi dagingnya ingat. Tiap malam ia berdiri di gerbang dan menarik rantainya.\"",
		"\"Orang kota cuma melepas rantai itu kalau lonceng kapel berbunyi. Jadi kusuruh seseorang memegangi lidahnya.\""],
	"zirah_ksatria": ["Zirahmu. Disita, diberi nomor, lalu dilupakan.", "Penyoknya semua di depan. Malam itu kau berdiri menghadap mereka, dan tidak mundur."],
	"para_pasien": ["Sebelas orang berdiri di salju. Tidak ada yang bicara. Semuanya menghadap gerbang.", "Yang paling dekat menghitung dengan jarinya. Ia berhenti di sebelas, lalu mengulang dari awal."],
	"para_pasien_akhir": ["Mereka bergeser sedikit, memberimu jalan.", "\"Kami belum,\" kata salah satunya. \"Kami cuma mau lihat pintunya terbuka.\""],
	"gerobak_kota": ["Gerobak kosong. Rodanya bersih dari salju, jadi baru dipakai sore ini.", "Di papannya ada tulisan kapur. SEKOLAH. DUA. HARI KAMIS."],
	"jejak_kota": ["Jejak orang. Dua kaki, langkahnya sama panjang, tidak ada yang diseret.", "Sudah lama kau tidak melihat yang begini."],
}
## Segel di pintu Aula. Baris terakhirnya menurut jumlah surat yang sudah di tangan.
const SEGEL: Array[String] = [
	"Pintu Aula disegel lilin merah di tiga tempat. \"UJIAN AKHIR. BAHAN No. 17. SAH.\"",
	"\"Ujian yang tidak sah wajib diulang. Keberatan diterima dari pasien, penjual, atau hakim. Dua surat cukup.\"",
]
const SEGEL_SISA: Array[String] = [
	"Tiga segel masih utuh. Kau belum membawa satu surat pun.",
	"Satu segel sudah patah sendiri. Satu surat lagi, dan ujianmu batal.",
]
const RANTAI: Array[String] = ["Kuncinya berputar. Gerbangnya cuma bergerak sejengkal, lalu tertahan.", "Rantainya di luar. Orang kota memasangnya, dan orang kota yang harus melepasnya.", "Di batunya ada tulisan arang: KAMI BUKA KALAU LONCENG KAPEL BERBUNYI."]
## Isi surat keberatan, dibaca saat diterima.
const SURAT: Dictionary = {
	"kesaksian": ["Kesaksian Pasien Kedua Belas, ditulis di perban.", "\"Dia dibawa masuk sesudah digantung. Tangannya menggenggam tangan dokter. Dia belum mati waktu mereka mulai.\""],
	"kuitansi": ["Kuitansi. Lilinnya masih merah.", "\"Diterima dari Sekolah Bedah, dua belas keping, untuk satu ksatria. Hari Kamis.\"", "Kau digantung hari Jumat. Badanmu sudah laku waktu kau masih memakainya."],
	"putusan": ["Putusan atas namamu.", "\"Terdakwa membuka gerbang malam-malam untuk dua belas pasien. Katanya sumpahnya menyuruh begitu. Hukuman: gantung.\"", "\"Hakim: Kepala Ahli Bedah. Saksi: Kepala Ahli Bedah. Pembeli: Kepala Ahli Bedah.\""],
}
const SURAT_KE: Array[String] = ["", "SURAT KEBERATAN: SATU DARI DUA", "DUA SURAT CUKUP. SEGEL AULA PATAH", "KETIGA SURATNYA LENGKAP"]
const SURAT_INGAT: String = "Kau ingat kenapa kau digantung. Mungkin dagingmu juga"
## Surat yang ditunjukkan kepada Kepala Ahli Bedah di tengah pertarungan, dan jawabannya. Yang
## terakhir diucapkan sesudah ketiganya. Akibatnya diatur tunjukkan() di kepala_ahli.gd.
const TUNJUKKAN: Dictionary = {"kesaksian": "Tunjukkan Surat Kesaksian", "kuitansi": "Tunjukkan Kuitansi", "putusan": "Bacakan sumpahmu"}
const SUMPAH: String = "Berdiri di antara yang lemah dan yang memotong"
const JAWABAN: Dictionary = {
	"kesaksian": "\"Tanganku masih ingat genggamannya.\"",
	"kuitansi": "\"Salah tulis. Itu cuma salah tulis!\"",
	"putusan": "\"Cukup. Aku sudah mendengarnya waktu menulis hukumanmu.\"",
}
const MASIH_INGAT: String = "\"Aku membeli mayat. Bagaimana kau masih bisa mengingatnya?\""
## Kata di tiga cincin peti bukti, urutannya sama dengan CINCIN_AWAL dan CINCIN_BENAR di denah.gd.
const CINCIN: Array = [["BERSUMPAH KEPADA", "MENUNDUK KEPADA", "BERDIRI DI ANTARA"], ["YANG KAYA", "YANG LEMAH", "YANG MATI"], ["DAN YANG BERDOA", "DAN YANG MEMBAYAR", "DAN YANG MEMOTONG"]]
const PETI: String = "Petinya terbuka. Bunyinya seperti orang menghela napas"
const LACI: Array[String] = ["Semua lacinya menutup lagi. Gurunya berhenti mengajar", "Ada bunyi klik di balik kaca", "Klik. Kacanya bergeser sedikit", "Klik. Tinggal satu", "Kacanya terangkat"]
const LONCENG: String = "Loncengnya berbunyi. Di selatan, rantai jatuh ke salju"
const LONCENG_HALAMAN: String = "Di seluruh halaman, semuanya berhenti bekerja"
const TERPAKU: String = "Dipaku dari sisi Aula"
## Di dekat benda yang butuh waktu, selagi ada yang bisa sampai ke pemain.
const TERAWASI: String = "Ada sesuatu yang mengawasimu"
## Pengganti tulisan panjangnya kalau dikerjakan sambil dikejar, supaya larinya tidak terputus.
const SAMBIL_LARI: Dictionary = {
	"baju": "Baju nomor XII. Basah, beku, dan masih berbentuk orang",
	"segel": "Disegel lilin merah. Tidak sempat dibaca sekarang",
	"rantai": "Gerbangnya tertahan rantai dari luar",
}
## Tanda kecil di kanan atas, baris di layar jeda, dan ringkasan perjalanan di layar pilih.
const TITIK_BANGUN: String = "Titik bangun baru"
const TERSIMPAN: String = "Perjalananmu tersimpan"
const GAGAL_SIMPAN: String = "Perjalananmu tidak bisa disimpan"
const JEDA_TERSIMPAN: String = "Perjalananmu tersimpan di tiap pintu, tiap surat, dan saat keluar"
const RINGKAS: String = "%s   %d surat   %d menit"
const RINGKAS_TAMAT: String = "Malam sebelum gerbangnya terbuka"
const PINTU_SUNYI: Array[String] = ["Kau mengetuk. Di dalam, seseorang meniup lilinnya.", "Kau juga tidak tahu ini rumah siapa."]
const USAI: String = "Di bawah, bunyi orang mengajar berhenti di tengah kalimat"
## Sisa dagingnya, menurut tulang yang sempat ia bawa.
const SISA: Array[String] = ["Dagingmu berhenti mencari bentuk.", "Tidak ada lagi yang ingat seperti apa wajahmu. Yang ini juga cuma ingat jalan pulang."]
const SISA_TULANG: String = "Tulangmu masih ada di dalamnya. Kau mengambilnya kembali. Mau dipakai atau tidak, terserah kau."
const BERLUTUT: String = "Ia berhenti. Tangannya terulur"
const DITOLAK: String = "Ia menarik tangannya lagi"
## Pilihan yang satunya, di bawah ajakan mengulurkan tangan.
const TEBAS_LAGI: String = "Klik kiri  Tebas lagi"
const BERSATU: String = "Dingin, lalu hangat, lalu berat. Begini rupanya rasanya punya badan"


const DIALOG: Dictionary = {
	"juru_bendera": [
		["Akhirnya. Ada juga yang bangun sendiri.", "Aku penjaga bendera sekolah. Kakiku dibaut ke kayu ini, jadi jangan minta aku ikut.",
			"Lihat pasien-pasien itu? Mereka dijahit dari sisa. Lengan yang ini dari tukang kayu, rahang yang itu dari guru. Semuanya bisa dilepas.",
			"Kalau kau menjatuhkan mereka dan suka salah satu bagiannya, pasang saja. Atau biarkan. Tapi setiap bagian minta bayaran, jadi baca dulu.",
			"Dan jangan tinggalkan tulangmu sendiri terlalu lama. Dagingmu juga sedang berkeliling. Apa yang kau buang, ia pakai.",
			"Ini pedangmu. Mereka memajangnya di atas mejamu. Kalau senjata lawan berkilat, tangkis saat itu juga."],
		["Naik tangga, cari ruang pembelajaran. Kunci lab disimpan di lemari peraga, di balik kaca.", "Lacinya harus ditarik berurutan, seperti yang tergambar di papan. Salah satu, dan gurunya menoleh.", "Warna pita di kunci sama dengan warna pita di gemboknya. Itu satu-satunya hal yang masih rapi di sekolah ini."],
	],
	"juru_bendera_lobi": [
		["Ternyata bautnya cuma diputar dengan tangan. Tiga tahun aku tidak pernah mencoba.", "Di sini sepi sekali. Guru-gurunya berhenti di tengah kalimat, lalu pergi, seperti ada yang meniup lilinnya.",
			"Kau pegang kunci gerbangnya? Rantainya ada di luar, dipegang orang kota. Mereka cuma membukanya kalau lonceng kapel berbunyi."],
		["Kapelnya di utara, di atas makam. Tarik talinya keras-keras, biar kota dengar.", "Dan lihat-lihat dulu sebelum pergi. Tidak ada lagi yang menjaga apa-apa di sini."],
	],
	"juru_bendera_lonceng": [
		["Aku dengar loncengnya. Semua orang dengar.", "Dagingmu juga. Ia sudah di gerbang. Kurasa ia bukan menunggu kau. Ia mau pulang."],
	],
	"juru_bendera_pulang": [
		["Pergilah. Aku jaga benderanya sampai saljunya berhenti.", "Kalau ada yang tanya siapa kau, jawab saja. Kau masih ingat, kan?"],
	],
	"bilik_murid": [
		["\"Jangan dibuka. Aku masih punya semua bagianku.\"", "\"Kau yang nomor tujuh belas, ya? Aku kenal bunyi langkahnya. Tidak ada dagingnya.\"",
			"\"Kalau kau cari Kepala Ahli Bedah, aulanya disegel. Ujianmu sudah dicatat sah, jadi menurut mereka kau sudah selesai.\"",
			"\"Tapi ada aturannya. Ujian yang tidak sah wajib diulang di depan dia. Dua surat keberatan cukup. Yang boleh menulis cuma pasien, penjual, atau hakim.\""],
		["\"Pasiennya nomor dua belas. Dulu ia menjerit tiap malam, lalu dipindah ke Rumah Es supaya diam.\"", "\"Penjualnya menyimpan kuitansi di Rumah Tulang, di bawah kapel. Yang menyusun tulang di sana suka mengganti lengannya sendiri.\"",
			"\"Berkas hakimnya di arsip, di atas ruang pembelajaran. Pintunya dipalang dari dalam. Tukang atap dulu naik lewat perancah di belakang sekolah.\""],
	],
	"juru_bendera_cangkok": [
		["Itu bukan bagianmu waktu kau turun tadi.", "Cocok, sebenarnya. Asal kau masih ingat mana yang asli."],
	],
	"penggali": [
		["Tenang. Aku tidak memukul barang yang pernah kujual.", "Ya, kau. Dua belas keping. Sekarang lihat, barangnya jalan sendiri.",
			"Kau mau ujianmu diulang? Bisa. Aku penjualnya, jadi suratku laku. Kuitansinya kutinggal di Rumah Tulang, di bawah kapel. Ambil sendiri, yang di sana tidak suka aku.",
			"Tanahnya sudah tiga tahun beku. Tidak ada yang bisa dikubur, jadi tidak ada yang selesai. Kau dengar yang di makam itu? Peti yang berjalan. Ia menjaga orang yang belum sempat masuk."],
		["Dua surat cukup untuk membuka aula. Pasien, penjual, hakim, pilih saja. Yang duduk di sana tidak suka tamu.", "Kalau kau jatuh nanti, jangan khawatir. Aku yang mengantarmu balik ke meja batu itu. Langganan."],
	],
	"penggali_akhir": [
		["Kunci gerbang. Jadi Kepala Ahli Bedah akhirnya dibedah juga.", "Aku berhenti menggali. Kalau tidak ada yang membeli, tidak ada yang perlu kukubur.",
			"Rantai gerbangnya di luar. Orang kota baru mau melepasnya kalau lonceng kapel berbunyi. Yang memegangi lidahnya tadi sudah turun."],
		["Loncengnya di utara, di sebelah kapel. Aku tidak ikut. Kupingku masih kupakai."],
	],
	"penggali_lonceng": [
		["Dagingmu menunggu di depan gerbang. Dari tadi ia di sana, menghadap ke luar, seperti orang menunggu dijemput.", "Aku tidak ambil upah untuk yang ini."],
	],
	"penggali_pulang": [
		["Dua belas keping. Kubeli lagi kalau kau mau.", "Tidak, bercanda. Jalan sana. Jangan pulang lewat sini lagi."],
	],
	"juru_bendera_dua_belas": [
		["Kau melepaskan yang nomor dua belas? Aku dulu mendengarnya berteriak tiap malam. Satu kalimat, diulang terus.", "\"Tangannya masih menggenggam.\" Kami kira ia mengigau."],
	],
	"pasien": [
		["Dingin. Tapi setidaknya sekarang ada anginnya.", "Aku yang nomor dua belas. Mereka menaruhku jauh dari yang lain, supaya aku tidak cerita.",
			"Mereka bilang kau sudah mati sebelum dibelah.", "Padahal aku melihatmu menggenggam tangan dokter itu.",
			"Aku mau menulis semuanya. Tapi jariku tidak mau menekuk.", "Bajuku masih digantung di Rumah Cuci. Mereka mencucinya terus, supaya nomornya hilang."],
		["Rumah Cuci. Paling barat, dekat jemuran. Bajunya nomor dua belas.", "Kalau nomornya sudah hilang, bawa saja yang paling sering dicuci."],
	],
	"pasien_baju": [
		["Nomornya masih ada. Bagus. Berarti aku masih tercatat.", "Pegang ujung perbannya. Aku yang menulis."],
	],
	"pasien_lagi": [
		["Kau menggenggamnya lama. Mereka harus menunggu sampai jarimu lepas sendiri.", "Sesudah itu mereka mencatat jamnya. Jam yang salah."],
	],
}
## Kalau bajunya sudah di tangan pemain saat pertama kali bertemu.
const ITU_BAJUKU: String = "Itu bajuku?"
## Halaman tambahan Pasien Kedua Belas: ada tulang yang ia rebut dari Daging, atau belum ada.
const TULANG_KEMBALI: String = "Ini %s milikmu. Dagingmu melepasnya kalau tidur, dan ia tidur di balik Rumah Es. Kuambil satu. Jangan ditinggal lagi."
const TULANG_NANTI: String = "Kalau ada tulangmu yang ia bawa, datang ke sini. Aku tahu di mana ia tidur."

## Ditulis murid yang duduk di tempat mayat, satu baris untuk tiap kematian.
const CATATAN_AWAL: String = "Ada yang mencatat. Tulisannya kecil dan rapi, tangan murid."
const CATATAN_BARIS: String = "Percobaan ke-%d. Tempat: %s. %s"
const CATATAN_OLEH: String = "Oleh: %s."
const CATATAN_SENDIRI: String = "Sebab: tidak ada yang menyentuhnya."
const CATATAN_AKHIR: String = "Di baris paling bawah: \"Bahannya tidak rusak. Bahannya belajar.\""

## Yang ditulis di layar tentang Daging.
const TULANG_JAUH: String = "%s milikmu tertinggal. Ada yang merayap mendekatinya"
const PEMUNGUT_DATANG: String = "Dagingmu menemukannya"
const PEMUNGUT_DIUSIR: String = "Dagingmu kabur. Tulangmu masih di sana"
const DIAMBIL: Dictionary = {
	"kaki": "Dagingmu mengambil kakimu. Sekarang ia bisa berdiri", "lengan": "Dagingmu mengambil lenganmu. Sekarang ia bisa memegang pedang",
	"rusuk": "Dagingmu mengambil rusukmu. Badannya tidak gampang runtuh lagi", "rahang": "Dagingmu mengambil rahangmu. Sekarang ia bisa bicara",
}
const COBA_BERDIRI: String = "Ia mencoba berdiri. Tidak ada tulang yang menahannya"
## Dengan rahang pemain ia mengulang kata orang, persis dan tanpa tahu artinya.
const TIRUAN: Array[String] = [
	"\"Akhirnya. Ada juga yang bangun sendiri.\"", "\"Tenang. Aku tidak memukul barang yang pernah kujual.\"", "\"Kalau semuanya sudah diganti, siapa yang pulang?\"", "\"Ini pedangmu. Ini pedangmu. Ini pedangmu.\"",
]
const PUTAR: Array[String] = ["Mejanya bergeser. Di luar ada rantai yang berderit", "Lebih berat. Ada yang ikut tertarik", "Rantainya tegang. Di kolam, sesuatu terangkat"]
const PECAH: String = "Esnya pecah, dan yang di dalamnya menarik napas"

## Muncul sebentar setelah pemain bangun lagi di tempat mayat.
const KEMBALI: Array[String] = [
	"Si Penggali mengantarmu kembali ke meja yang sama",
	"Tulangmu disusun lagi. Cangkokannya tidak ikut",
	"Mereka hafal urutan tulangmu sekarang",
	"Meja batu yang sama. Mulai terasa seperti rumah",
]

const TUJUAN: Dictionary = {
	"bangun": "Kuncinya masih dipakai salah satu mayat",
	"pedang": "Ada yang menjaga pedangmu di Taruh Bahan",
	"lab": "Di atas, guru anatomi menyimpan kunci lab di balik kaca",
	"depan": "Kunci pintu depan tertinggal di meja lab",
	"kepala": "Kursi di aula masih ada yang menduduki", "kunci_gerbang": "Kunci gerbangnya jatuh di lantai Aula",
	"gerbang": "Dagingmu menunggu di gerbang",
	"bebas": "",
	"segel": "Kepala Ahli Bedah ada di Aula, di lantai paling atas",
	"surat_0": "Ujianmu bisa dibatalkan. Butuh dua surat dari pasien, penjual, atau hakim",
	"surat_1": "Satu surat lagi, lalu segel Aula patah",
	"baju": "Baju Pasien Kedua Belas ada di Rumah Cuci, di ujung barat halaman",
	"baju_ada": "Bawa bajunya ke Pasien Kedua Belas",
	"surat_2": "Dua surat cukup. Aula sudah bisa dibuka",
	"lonceng": "Sekolahnya sudah berhenti. Gerbangnya masih dirantai dari luar",
	"lonceng_tahu": "Orang kota melepas rantainya kalau lonceng kapel berbunyi",
}


static func dialog(kunci: String, sudah_pernah: bool) -> Array:
	if not DIALOG.has(kunci):
		return []
	var isi: Array = DIALOG[kunci]
	return isi[mini(1 if sudah_pernah else 0, isi.size() - 1)]


static func nama(id: String) -> String:
	return {"juru_bendera": "Juru Bendera", "juru_bendera_lobi": "Juru Bendera", "penggali": "Si Penggali", "pasien": "Pasien Kedua Belas", "pasien_luar": "Pasien Kedua Belas", "bilik_murid": "Suara di balik bilik"}.get(id, "")


## Tulisan di segel pintu Aula, menurut jumlah surat yang sudah di tangan.
static func segel(surat: int) -> Array:
	var isi: Array = Array(SEGEL)
	isi.append(SEGEL_SISA[mini(surat, SEGEL_SISA.size() - 1)])
	return isi


static func sisa(ada_tulang: bool) -> Array:
	return Array(SISA) + ([SISA_TULANG] if ada_tulang else [])


## Empat kematian terakhir, lalu kesimpulan muridnya.
static func catatan(riwayat: Array) -> Array:
	var isi: Array = [CATATAN_AWAL]
	for i: int in range(maxi(0, riwayat.size() - 4), riwayat.size()):
		isi.append(CATATAN_BARIS % [i + 1, riwayat[i]["ruang"], CATATAN_OLEH % riwayat[i]["oleh"] if riwayat[i]["oleh"] != "" else CATATAN_SENDIRI])
	isi.append(CATATAN_AKHIR)
	return isi


## akhir: kunci di AKHIR. cangkok: slot -> nama cangkokan yang masih dipakai pemain.
static func penutup(akhir: String, cangkok: Dictionary, kedua_belas: bool = false) -> Array[String]:
	var isi: Array[String] = []
	isi.assign(AKHIR[akhir]["kata"])
	if akhir == "pinjaman":
		for slot: String in ["rahang", "lengan", "kaki", "rusuk"]:
			if cangkok.has(slot):
				isi.push_front(KETUKAN[cangkok[slot]] if KETUKAN.has(cangkok[slot]) else KETUKAN[slot])
				break
	elif akhir != "utuh" and not cangkok.is_empty():
		isi.insert(isi.size() - 1, AKHIR_CANGKOK % ANGKA[mini(cangkok.size(), 4)])
	if kedua_belas and akhir in ["pulang", "utuh"]:
		isi.insert(isi.size() - 1, AKHIR_SAKSI)
	return isi
