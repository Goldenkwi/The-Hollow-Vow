extends RefCounted
## Bagian badan monster yang bisa dipasang. Tiap cangkokan kuat, tapi selalu mengambil
## sesuatu sebagai gantinya, dan mengubah cara bertarung.
##
## Yang tidak dipasang tetap tergeletak di tempatnya. Tulang asli yang dilepas juga begitu:
## selama belum ditinggal jauh, ia bisa dipasang lagi.

const SLOT: Array[String] = ["lengan", "kaki", "rusuk", "rahang"]
const NAMA_SLOT: Dictionary = {"lengan": "Lengan kanan", "kaki": "Kaki", "rusuk": "Rusuk", "rahang": "Rahang"}
## Bagian yang ditinggalkan tiap jenis monster.
const DARI: Dictionary = {
	"spesimen": "lengan_gergaji", "penarik": "lengan_kait", "penjaga": "lengan_peti",
	"penggerogot": "kaki_penggerogot", "kulit": "kaki_kulit",
	"kuli": "rusuk_balsam", "manusia_luka": "rusuk_bilah", "bengkak": "rusuk_bengkak",
	"ahli": "rahang_penjepit", "suster": "rahang_lonceng",
}

## siap, aktif, pulih (tick), luka, tabah, jangkau (m), lebar (derajat), maju (m/dtk), henti (tick)
const ALUR_GERGAJI: Array = [
	[10, 6, 12, 20, 75, 2.8, 170.0, 4.2, 5],
	[9, 6, 13, 22, 75, 2.8, 170.0, 4.2, 5],
	[14, 7, 20, 38, 140, 3.0, 200.0, 5.4, 8],
]
const ALUR_KAIT: Array = [
	[4, 5, 8, 8, 26, 2.3, 120.0, 5.5, 2],
	[3, 5, 9, 8, 26, 2.3, 120.0, 5.5, 2],
	[7, 5, 13, 16, 60, 2.7, 90.0, 8.0, 5],
]
const ALUR_PETI: Array = [
	[7, 6, 11, 13, 70, 2.3, 140.0, 5.0, 5],
	[7, 6, 11, 13, 70, 2.3, 140.0, 5.0, 5],
	[12, 6, 18, 26, 130, 2.6, 120.0, 7.0, 8],
]

const ISI: Dictionary = {
	"lengan_gergaji": {
		"slot": "lengan", "nama": "LENGAN GERGAJI", "dari": "Spesimen Jahitan",
		"untung": ["Tebasan lebar dan berat", "Klik kanan: gergaji berputar"],
		"rugi": ["Tidak bisa menangkis", "Tebasannya lambat"],
	},
	"lengan_kait": {
		"slot": "lengan", "nama": "LENGAN KAIT", "dari": "Penarik Mayat",
		"untung": ["Klik kanan: tarik musuh ke depanmu", "Yang tertarik langsung limbung"],
		"rugi": ["Tidak bisa menangkis", "Tebasannya sedikit lebih lemah"],
	},
	"lengan_peti": {
		"slot": "lengan", "nama": "PERISAI PETI", "dari": "Penjaga Peti",
		"untung": ["Klik kanan: tahan semua pukulan dari depan", "Tebasannya menggoyahkan"],
		"rugi": ["Tangkisan tidak membuat musuh limbung"],
	},
	"kaki_penggerogot": {
		"slot": "kaki", "nama": "KAKI PENGGEROGOT", "dari": "Penggerogot",
		"untung": ["Melesat lebih jauh dan melukai"],
		"rugi": ["Tidak bisa lompat dua kali"],
	},
	"kaki_kulit": {
		"slot": "kaki", "nama": "KAKI KULIT", "dari": "Kulit Kosong",
		"untung": ["Bisa melesat dua kali berturut-turut"],
		"rugi": ["Nyawa penuhmu berkurang 15"],
	},
	"rusuk_balsam": {
		"slot": "rusuk", "nama": "RUSUK BALSAM", "dari": "Kuli Lentera",
		"untung": ["Luka yang kau terima berkurang sepertiga", "Yang memukulmu tersiram balsam"],
		"rugi": ["Larimu lebih berat"],
	},
	"rusuk_bilah": {
		"slot": "rusuk", "nama": "RUSUK BERBILAH", "dari": "Manusia Luka",
		"untung": ["Tebasan ketiga melontarkan bilah"],
		"rugi": ["Luka yang kau terima bertambah seperempat"],
	},
	"rusuk_bengkak": {
		"slot": "rusuk", "nama": "PERUT BENGKAK", "dari": "Si Bengkak",
		"untung": ["Hantaman dari udara meledak lebih luas"],
		"rugi": ["Larimu lebih berat"],
	},
	"rahang_penjepit": {
		"slot": "rahang", "nama": "RAHANG PENJEPIT", "dari": "Ahli Bedah Bertopeng",
		"untung": ["Memukul musuh limbung memulihkanmu"],
		"rugi": ["Nyawa penuhmu berkurang 20"],
	},
	"rahang_lonceng": {
		"slot": "rahang", "nama": "RAHANG LONCENG", "dari": "Suster Lonceng",
		"untung": ["Tangkisanmu berdentang keras", "Dentangnya membuat musuh sekitar limbung"],
		"rugi": ["Nyawa penuhmu berkurang 20"],
	},
}

const LARI_BERAT: float = 6.0
const LUKA_BALSAM: float = 0.65
const LUKA_BILAH: float = 1.25
const SIRAM: Array = [24, 130]
const POTONG_NYAWA: Dictionary = {"rahang_penjepit": 20, "rahang_lonceng": 20, "kaki_kulit": 15}
const HISAP: int = 5
const DASH_KAKI: int = 19
const LUKA_KAKI: Array = [12, 60]
## Bilah yang terlontar: laju, luka, tabah, lama terbang (tick).
const BILAH: Array = [17.0, 15, 60, 40]
const HANTAM_LUAS: float = 1.65
const HANTAM_TAMBAH: int = 14
## Dentang rahang: jangkauan, lama limbung, jeda sampai bisa lagi (tick).
const DENTANG: Array = [5.0, 54, 150]


static func itu_asli(id: String) -> bool:
	return id.begins_with("asli_")


static func slot(id: String) -> String:
	return id.trim_prefix("asli_") if itu_asli(id) else str(ISI[id]["slot"])


static func nama(id: String) -> String:
	return ("TULANG " + slot(id).to_upper() + " MILIKMU") if itu_asli(id) else str(ISI[id]["nama"])
