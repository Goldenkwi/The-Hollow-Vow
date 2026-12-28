extends "res://versi/3d-kota-bedah/scripts/sim/arena.gd"
## Aturan dunia terbuka: monster yang tidur di wilayahnya, kunci dan pintu, bagian badan
## yang tergeletak, dan tulang yang diambil daging. Bertarungnya sama dengan arena biasa.

const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const Cangkok := preload("res://versi/3d-kota-bedah/scripts/dunia/cangkok.gd")
const PemainDunia := preload("res://versi/3d-kota-bedah/scripts/dunia/pemain_dunia.gd")
const Daging := preload("res://versi/3d-kota-bedah/scripts/sim/daging.gd")
const KepalaAhli := preload("res://versi/3d-kota-bedah/scripts/sim/kepala_ahli.gd")
const DagingLewat := preload("res://versi/3d-kota-bedah/scripts/dunia/daging_lewat.gd")
const JENIS_BARU: Dictionary = {
	"penarik": preload("res://versi/3d-kota-bedah/scripts/sim/penarik.gd"),
	"penggerogot": preload("res://versi/3d-kota-bedah/scripts/sim/penggerogot.gd"),
	"manusia_luka": preload("res://versi/3d-kota-bedah/scripts/sim/manusia_luka.gd"),
	"suster": preload("res://versi/3d-kota-bedah/scripts/sim/suster.gd"),
	"bengkak": preload("res://versi/3d-kota-bedah/scripts/sim/bengkak.gd"),
	"kulit": preload("res://versi/3d-kota-bedah/scripts/sim/kulit.gd"),
	"penjaga": preload("res://versi/3d-kota-bedah/scripts/sim/penjaga.gd"),
	"juru_susun": preload("res://versi/3d-kota-bedah/scripts/sim/juru_susun.gd"),
}
## Kesulitan menurut "tingkat" di denah: galak, giliran, luka ke pemain, nyawa musuh.
const TINGKAT: Array = [[0.9, 1, 0.65, 0.75], [0.95, 1, 0.75, 0.85], [1.0, 1, 0.8, 0.9], [1.0, 1, 0.85, 0.95], [1.05, 1, 0.85, 1.0], [1.05, 1, 0.85, 0.85]]
const RAIH: float = 1.9
## Kunci sering tergeletak di tengah meja, jadi tangannya dianggap lebih panjang untuk itu.
const RAIH_KUNCI: float = 0.7
## Tiap botol Balsam Murni menambah nyawa penuh sebanyak ini, dan tidak hilang saat mati.
const BALSAM_NYAWA: int = 4
## Yang mendengar temannya bertarung sedekat ini menyusul sesudah sekian tick.
const RIBUT: Array = [10.0, 70]
## Pemain di luar wilayah selama ini membuat monsternya kembali tidur.
const LUPA: int = 300
## Tulang asli yang ditinggal sejauh ini didatangi daging. Sebelum itu pemain diingatkan.
const DITINGGAL: float = 17.0
const INGATKAN: float = 12.5
## Dagingnya jatuh di dekat tulang itu, memungutnya, lalu pergi. Pemain yang kembali cukup
## dekat sebelum tulangnya terangkat bisa mengusirnya.
const PUNGUT: int = 150
const USIR: float = 6.5
## Sesudah yang pertama, satu jenis monster menjatuhkan bagiannya sekali dalam sekian.
const JATUH_LAGI: float = 0.4
const PULIH_WILAYAH: int = 30
const PIALA_NYAWA: int = 20
## Meja di Rumah Es diputar sebanyak ini supaya bongkah di kolam terangkat.
const PUTARAN: int = 3
## Bayangan di balik sprei hilang begitu pemain sedekat ini.
const BAYANGAN: float = 4.6
## Sedikit lebih jauh dari yang digambar, lihat JAUH di dunia_utama.gd.
const KERJA_JAUH: float = 50.0
## Banyak surat keberatan yang membatalkan ujian terakhir, lihat SURAT di denah.gd.
const SURAT_CUKUP: int = 2
## Bos kecil baru tahu sesudah pemain masuk sedalam ini, supaya jalan yang tertutup tidak
## menimpa badannya.
const MASUK_DALAM: float = -0.5
## Sesudah lonceng kapel berbunyi, yang di halaman hanya peduli kalau disentuh.
const INDRA_LONCENG: Array = [0.0, 0.0, 1.0, 2.5]
## Sesudah dagingnya berhenti, gerbangnya baru bisa dibuka sekian tick kemudian.
const HENING: int = 420
## Orang kota menutup jendelanya begitu pemain sedekat ini.
const JENDELA: float = 9.0
## Jarak tangan pemain ke dagingnya yang berlutut.
const ULUR: float = 2.6
## Yang sadar sedekat ini dihitung mengancam, asal ia memang bisa sampai ke pemain.
const BAHAYA: float = 12.0
## Sejauh ini pukulannya masih sampai ke luar batas wilayahnya.
const LENGAN: float = 3.0
## Sekali tarik atau sekali ambil, jadi boleh dikerjakan sambil dikejar. Yang lain menunggu aman.
const SEKALI_TEKAN: Array[String] = ["baju", "lonceng", "pecah"]
## Selama dagingnya berlutut, tombol serang harus dilepas sekian tick dulu. Baru sesudah itu
## satu tekanan baru berarti menolak tangannya.
const SENGAJA: int = 45
## Dari sejauh ini Kepala Ahli Bedah masih bisa membaca surat yang ditunjukkan pemain.
const TUNJUK: float = 8.0
## Keadaan dunia yang ikut disimpan menurut bentuknya: himpunan nama, angka, dan tanda. Lihat
## rekam(). Yang baru ditambahkan di atas harus ditulis di sini juga supaya tidak hilang.
const REKAM_HIMPUNAN: Array[String] = ["kunci", "surat", "tahu", "pernah_lewat", "pernah_jatuh", "bos_kalah", "pernah_masuk"]
const REKAM_ANGKA: Array[String] = ["putaran", "laci", "epilog", "balsam", "hancur_semua"]
const REKAM_TANDA: Array[String] = ["bebas", "baju", "berbaju", "bayangan_pergi", "tulang_kembali", "peti_buka", "lonceng", "utuh", "tamat"]

## id -> {"sadar", "beres", "lupa", "musuh"}
var wilayah: Dictionary = {}
## Musuh -> [id wilayah, letak rumah, hadap rumah].
var rumah: Dictionary = {}
var kunci: Dictionary = {}
## id -> {"buka": bool, "balok": Balok atau null}
var pintu: Dictionary = {}
## id -> letak dan ukuran pintunya, supaya tidak dicari ulang tiap tick.
var _letak_pintu: Dictionary = {}
var pintu_terakhir := ""
var titik_bangun := Denah.MULAI
var arah_bangun := Denah.MULAI_HADAP
## Yang tergeletak: {"apa": "cangkok"/"kunci"/"piala"/"balsam"/"surat"/"sisa", "id", "letak", "biar"}.
var jatuh: Array[Dictionary] = []
## Bilah dari Rusuk Berbilah: {"letak", "laju", "sisa", "sudah"}.
var bilah: Array[Dictionary] = []
var tulang_hilang: Array[String] = []
## Daging yang sedang mendatangi sebuah tulang: {"benda", "umur"}. Kosong bila tidak ada.
var pemungut: Dictionary = {}
var daging: DagingLewat = DagingLewat.new()
## Penampakan di denah.gd yang sudah terjadi.
var pernah_lewat: Dictionary = {}
## Tiap kali pemain mati: {"ruang", "oleh"}. Dunia mencatatnya dan berubah karenanya.
var riwayat_mati: Array[Dictionary] = []
## Pasien Kedua Belas: berapa kali mejanya diputar, sudah bebas, bayangannya sudah pergi, dan
## sudah mengembalikan satu tulang.
var putaran: int = 0
var bebas: bool = false
## Baju Pasien Kedua Belas: sudah diambil dari Rumah Cuci, lalu sudah dipakainya lagi.
var baju: bool = false
var berbaju: bool = false
var bayangan_pergi: bool = false
var tulang_kembali: bool = false
## Surat keberatan yang sudah di tangan, laci lemari peraga yang sudah terbuka, dan kata yang
## tampil di tiga cincin peti bukti.
var surat: Dictionary = {}
var laci: int = 0
var cincin: Array[int] = Denah.CINCIN_AWAL.duplicate()
var peti_buka: bool = false
## Lonceng kapel sudah berbunyi, jadi orang kota melepas rantai gerbangnya.
var lonceng: bool = false
## Yang sudah dilihat pemain: "segel", "rantai", "jendela".
var tahu: Dictionary = {}
## Tick sejak dagingnya berhenti, -1 berarti belum. akhir: akhir yang dipilih pemain. utuh:
## daging dan tulangnya bersatu lagi, jadi tidak ada yang dibunuh di gerbang.
var epilog: int = -1
var akhir: String = ""
var utuh: bool = false
## Nama di Denah.PERUBAHAN -> balok tabrakannya, untuk yang bisa ditabrak.
var _ubah: Dictionary = {}
## Musuh -> balok peti yang ia dorong.
var _beban: Dictionary = {}
var pernah_jatuh: Dictionary = {}
var bos_kalah: Dictionary = {}
var pernah_masuk: Dictionary = {}
var ruang_kini: String = ""
var daerah_kini: String = ""
## Botol Balsam Murni yang sudah diminum.
var balsam: int = 0
var tamat: bool = false
var hancur_semua: int = 0
var _wilayah_kini: String = ""
## Tick sejak tombol serang terakhir ditekan selama dagingnya berlutut.
var _sejak_serang: int = 0
## Badan pemain tepat sebelum dagingnya menoleh di gerbang, lihat _rekam_badan() dan mundur().
var sebelum_gerbang: Dictionary = {}


func _init() -> void:
	super(Denah)
	kerja_jauh = KERJA_JAUH
	for id: String in Denah.PINTU:
		_letak_pintu[id] = Denah.pintu(id)
		pintu[id] = {"buka": false, "balok": _balok_pintu(id)}
	for id: String in Denah.KUNCI:
		if Denah.KUNCI[id].has("letak"):
			jatuh.append({"apa": "kunci", "id": id, "letak": Denah.KUNCI[id]["letak"], "biar": false})
	jatuh.append({"apa": "piala", "id": "piala", "letak": Denah.PIALA, "biar": false})
	for p: Vector3 in Denah.BALSAM:
		jatuh.append({"apa": "balsam", "id": "balsam", "letak": p, "biar": false})
	_mulai(false)


## Pintu yang tertutup. Gerbang menonjol di depan ambangnya, jadi atasnya tidak boleh jadi pijakan.
func _balok_pintu(id: String) -> Medan.Balok:
	var p: Dictionary = _letak_pintu[id]
	var u: Vector2 = Vector2(p["lebar"], 0.24) if p["sumbu"] == "x" else Vector2(0.24, p["lebar"])
	return medan.kotak(p["pusat"], u, p["y"], Denah.TAK_TERPANJAT if id == "gerbang" else float(p["y"]) + float(p["tinggi"]))


func naskah(jenis: String) -> GDScript:
	return JENIS_BARU[jenis] if JENIS_BARU.has(jenis) else super.naskah(jenis)


## Pedang, kunci, dan pintu tetap; cangkokan dan piala hilang.
func _mulai(pedang: bool) -> void:
	var p: PemainDunia = PemainDunia.new()
	p.pedang = pedang
	p.nyawa_tetap = balsam * BALSAM_NYAWA
	p.hitung()
	p.hidup = p.nyawa
	p.taruh(titik_bangun, arah_bangun)
	if pintu_terakhir != "":
		p.kebal = 90
	pemain = p
	musuh.clear()
	rumah.clear()
	lemparan.clear()
	genangan.clear()
	kejut.clear()
	bilah.clear()
	for e: Musuh in _beban:
		medan.buang(_beban[e])
	_beban.clear()
	_buka_pagar()
	bertarung = -1
	henti = 0
	_wilayah_kini = ""
	pemungut = {}
	daging.hapus()
	for i: int in range(jatuh.size() - 1, -1, -1):
		if jatuh[i]["apa"] == "cangkok":
			jatuh.remove_at(i)
	for w: Dictionary in Denah.WILAYAH:
		var beres: bool = ((w.get("bos", false) or w.get("kecil", false)) and bos_kalah.has(w["id"])) or _usai(w)
		wilayah[w["id"]] = {"sadar": false, "beres": beres, "lupa": 0, "ribut": 0}
		if not beres and not w.get("bos", false):
			_isi(w)
	_samakan_ubah()


## Benar bila syaratnya terpenuhi. Beberapa syarat disambung "&", dan "!" di depan berarti
## kebalikannya: "mati:2", "bos:aula", "tulang:kaki", "kunci:gerbang", "putar:3", "bebas",
## "bayangan", "surat:2", "surat:kuitansi", "laci:4", "peti", "pintu:aula", "lonceng",
## "tahu:jendela", "utuh".
func berlaku(syarat: String) -> bool:
	if syarat == "":
		return true
	for s: String in syarat.split("&"):
		var balik: bool = s.begins_with("!")
		var isi: PackedStringArray = s.trim_prefix("!").split(":")
		var ya: bool = false
		match isi[0]:
			"mati":
				ya = riwayat_mati.size() >= int(isi[1])
			"bos":
				ya = bos_kalah.has(isi[1])
			"tulang":
				ya = tulang_hilang.has(isi[1])
			"kunci":
				ya = kunci.has(isi[1])
			"putar":
				ya = putaran >= int(isi[1])
			"bebas":
				ya = bebas
			"baju":
				ya = baju
			"bayangan":
				ya = not bayangan_pergi and not bebas
			"surat":
				ya = surat.size() >= int(isi[1]) if isi[1].is_valid_int() else surat.has(isi[1])
			"laci":
				ya = laci >= int(isi[1])
			"peti":
				ya = peti_buka
			"pintu":
				ya = pintu[isi[1]]["buka"]
			"lonceng":
				ya = lonceng
			"tahu":
				ya = tahu.has(isi[1])
			"utuh":
				ya = utuh
		if ya == balik:
			return false
	return true


## Tabrakan benda yang muncul dan hilang menurut kejadian. Gambarnya menyusul lewat "berubah".
func _samakan_ubah() -> void:
	for id: String in Denah.PERUBAHAN:
		var b: Array = Denah.PERUBAHAN[id].get("benda", [])
		if b.is_empty() or b[3] == Vector3.ZERO:
			continue
		var ada: bool = berlaku(Denah.PERUBAHAN[id]["syarat"])
		if ada and not _ubah.has(id):
			var r: String = Denah.PERUBAHAN[id]["ruang"]
			var y: float = Denah.tanah(b[1]) if r == "halaman" else float(Denah.RUANG[r]["y"])
			_ubah[id] = medan.kotak(b[1], Vector2((b[3] as Vector3).x, (b[3] as Vector3).z), y, y + (b[3] as Vector3).y, -float(b[2]))
		elif not ada and _ubah.has(id):
			medan.buang(_ubah[id])
			_ubah.erase(id)
	super.catat("berubah", pemain.letak, {})


## Dagingnya berdiri di gerbang sejak rantainya dilepas orang kota, sampai ia menoleh.
func menunggu_di_gerbang() -> bool:
	return kunci.has("gerbang") and lonceng and not bos_kalah.has("gerbang") and not wilayah["gerbang"]["sadar"]


## Penghuninya sudah berhenti bekerja dan pergi, lihat "usai" di denah.gd.
func _usai(w: Dictionary) -> bool:
	return w.has("usai") and berlaku(w["usai"])


func gantung_lagi() -> void:
	_mulai((pemain as PemainDunia).pedang)
	catat("bangun_lagi", pemain.letak, {})


func _isi(w: Dictionary) -> void:
	var tk: Array = TINGKAT[int(w["tingkat"])]
	var nomor: int = 0
	for m: Array in w["isi"]:
		var e: Musuh = naskah(str(m[0])).new()
		var di: Vector2 = m[1]
		var y: float = Denah.tanah(di) if w.get("luar", false) else float(w["y"])
		e.taruh(Vector3(di.x, medan.lantai(di, 0.2, y + 0.6), di.y), float(m[2]))
		e.galak = float(tk[0])
		if e.jenis == "daging":
			(e as Daging).rakit(tulang_hilang)
			(e as Daging).ingat = surat.size() >= Denah.SURAT.size()
		e.nyawa = roundi(float(e.nyawa) * float(tk[3]))
		e.hidup = e.nyawa
		e.sisi = 1.0 if musuh.size() % 2 == 0 else -1.0
		e.tidur = not w.get("bos", false)
		if e.tidur:
			e.kerja = Denah.KERJA[w["id"]][nomor]
			e.kerja_laju = float(Denah.KERJA_LAJU.get(e.jenis, 1.0))
			e.indra = Denah.INDRA.get(e.jenis, e.indra)
			if lonceng and w.get("luar", false):
				_dengar_lonceng(e)
		nomor += 1
		musuh.append(e)
		rumah[e] = [w["id"], e.letak, e.hadap]
		catat("datang", e.letak, {"siapa": e})


## Sesudah tamat pemain boleh kembali ke malam sebelum gerbangnya terbuka, dengan semua yang
## sudah ia kumpulkan dan badan yang sama, supaya akhir yang lain tidak menuntut perjalanan dari
## awal.
func mundur() -> void:
	bos_kalah.erase("gerbang")
	tahu.erase("jendela")
	epilog = -1
	akhir = ""
	tamat = false
	utuh = false
	for i: int in range(jatuh.size() - 1, -1, -1):
		if jatuh[i]["apa"] == "sisa":
			jatuh.remove_at(i)
	if pintu["gerbang"]["buka"]:
		pintu["gerbang"] = {"buka": false, "balok": _balok_pintu("gerbang")}
	gantung_lagi()
	_pasang_badan(sebelum_gerbang)


# --- Merekam perjalanan ---------------------------------------------------------------------

## Semua yang perlu diingat kalau permainannya ditutup, dalam bentuk yang bisa ditulis sebagai
## JSON. Monster tidak ikut: seperti sesudah mati, mereka kembali ke tempatnya.
func rekam() -> Dictionary:
	var isi: Dictionary = {
		"pedang": (pemain as PemainDunia).pedang, "akhir": akhir, "cincin": cincin.duplicate(), "riwayat_mati": riwayat_mati.duplicate(true),
		"pintu_terakhir": pintu_terakhir, "bangun": [titik_bangun.x, titik_bangun.y, titik_bangun.z, arah_bangun],
		"badan": _rekam_badan(), "sebelum_gerbang": sebelum_gerbang.duplicate(true)}
	for nama: String in REKAM_HIMPUNAN:
		isi[nama] = (get(nama) as Dictionary).keys()
	for nama: String in REKAM_ANGKA:
		isi[nama] = get(nama)
	for nama: String in REKAM_TANDA:
		isi[nama] = get(nama)
	var terbuka: Array = []
	for id: String in pintu:
		if pintu[id]["buka"]:
			terbuka.append(id)
	isi["pintu"] = terbuka
	var barang: Array = []
	for j: Dictionary in jatuh:
		if j["apa"] != "cangkok":
			var di: Vector3 = j["letak"]
			barang.append([j["apa"], j["id"], di.x, di.y, di.z, j.has("sudah")])
	isi["jatuh"] = barang
	return isi


## Dipanggil sekali di arena yang baru dibuat, sebelum kejadiannya dibaca gambar. Yang sudah tamat
## diteruskan dari malam sebelum gerbangnya terbuka.
func pulihkan(isi: Dictionary) -> void:
	kejadian.clear()
	for nama: String in REKAM_HIMPUNAN:
		var himpunan: Dictionary = get(nama)
		himpunan.clear()
		for id: Variant in isi.get(nama, []):
			himpunan[str(id)] = true
	for nama: String in REKAM_ANGKA:
		set(nama, int(isi.get(nama, get(nama))))
	for nama: String in REKAM_TANDA:
		set(nama, bool(isi.get(nama, get(nama))))
	akhir = str(isi.get("akhir", ""))
	var kata: Array = isi.get("cincin", [])
	for i: int in mini(kata.size(), cincin.size()):
		cincin[i] = posmod(int(kata[i]), Denah.CINCIN_BANYAK)
	riwayat_mati.clear()
	for m: Dictionary in isi.get("riwayat_mati", []):
		riwayat_mati.append({"ruang": str(m.get("ruang", "")), "oleh": str(m.get("oleh", ""))})
	for id: Variant in isi.get("pintu", []):
		if pintu.has(id) and not pintu[id]["buka"]:
			medan.buang(pintu[id]["balok"])
			pintu[id] = {"buka": true, "balok": null}
	jatuh.clear()
	for b: Array in isi.get("jatuh", []):
		if b.size() < 6 or (b[0] == "kunci" and not Denah.KUNCI.has(b[1])) or (b[0] == "surat" and not Denah.SURAT.has(b[1])):
			continue
		var j: Dictionary = {"apa": str(b[0]), "id": str(b[1]), "letak": Vector3(float(b[2]), float(b[3]), float(b[4])), "biar": false}
		if bool(b[5]):
			j["sudah"] = true
		jatuh.append(j)
	var di: Array = isi.get("bangun", [])
	if di.size() == 4 and pintu.has(isi.get("pintu_terakhir", "")):
		pintu_terakhir = str(isi["pintu_terakhir"])
		titik_bangun = Vector3(float(di[0]), float(di[1]), float(di[2]))
		arah_bangun = float(di[3])
	_mulai(bool(isi.get("pedang", false)))
	_pasang_badan(isi.get("badan", {}))
	sebelum_gerbang = isi.get("sebelum_gerbang", {})
	if tamat:
		mundur()


## Badan pemain saat ini: cangkokannya, tulang yang dipegang daging, dan bagian badan yang
## tergeletak di lantai.
func _rekam_badan() -> Dictionary:
	var p: PemainDunia = pemain
	var isi: Dictionary = {"cangkok": {}, "nyawa_tambah": 0, "hilang": tulang_hilang.duplicate(), "lantai": []}
	if p.mati():
		# Yang mati bangun lagi dengan tulangnya sendiri, lihat _mulai().
		return isi
	isi["cangkok"] = p.cangkok.duplicate()
	isi["nyawa_tambah"] = p.nyawa_tambah
	for j: Dictionary in jatuh:
		if j["apa"] == "cangkok":
			var di: Vector3 = j["letak"]
			(isi["lantai"] as Array).append([j["id"], di.x, di.y, di.z])
	return isi


## Memasang lagi badan yang direkam. Tulang pemain yang tergeletak jauh dari tempat ia bangun
## ditaruh di depannya. Kalau tidak, daging sudah membawanya pergi sebelum ia sempat apa-apa.
func _pasang_badan(isi: Dictionary) -> void:
	if isi.is_empty():
		return
	var p: PemainDunia = pemain
	tulang_hilang.clear()
	for s: Variant in isi.get("hilang", []):
		if Cangkok.SLOT.has(str(s)):
			tulang_hilang.append(str(s))
	p.nyawa_tambah = int(isi.get("nyawa_tambah", 0))
	p.cangkok.clear()
	var dipasang: Dictionary = isi.get("cangkok", {})
	for slot: String in Cangkok.SLOT:
		var id: String = str(dipasang.get(slot, ""))
		if Cangkok.ISI.has(id) and Cangkok.slot(id) == slot:
			p.cangkok[slot] = id
	p.hitung()
	p.hidup = p.nyawa
	for i: int in range(jatuh.size() - 1, -1, -1):
		if jatuh[i]["apa"] == "cangkok":
			jatuh.remove_at(i)
	var n: int = 0
	for b: Array in isi.get("lantai", []):
		var id: String = str(b[0])
		var asli: bool = Cangkok.itu_asli(id) and Cangkok.SLOT.has(id.trim_prefix("asli_"))
		if b.size() < 4 or not (asli or Cangkok.ISI.has(id)):
			continue
		var di: Vector3 = Vector3(float(b[1]), float(b[2]), float(b[3]))
		if asli and di.distance_to(p.letak) > INGATKAN:
			var ke: Vector2 = p.depan().rotated([0.0, 0.9, -0.9, 0.0][n % 4]) * (1.1 if n < 3 else 1.9)
			di = _alas(p.letak + Vector3(ke.x, 0, ke.y))
			n += 1
		jatuh.append({"apa": "cangkok", "id": id, "letak": di, "biar": false})
	_samakan_ubah()


static func _denah_wilayah(id: String) -> Dictionary:
	for w: Dictionary in Denah.WILAYAH:
		if w["id"] == id:
			return w
	return {}


# --- Satu tick ------------------------------------------------------------------------

## Selama dagingnya berlutut, tombol serang yang masih ditekan beruntun tidak dijalankan. Yang lain
## tetap: pemain boleh berjalan, melompat, dan melesat.
func tick(pad: Pad) -> void:
	if _yang_berlutut() == null or boleh_menolak():
		super.tick(pad)
		return
	_sejak_serang = 0 if pad.tebas or pad.tangkis else _sejak_serang + 1
	var tenang: Pad = Pad.new()
	tenang.gerak = pad.gerak
	tenang.lompat = pad.lompat
	tenang.lompat_tahan = pad.lompat_tahan
	tenang.dash = pad.dash
	super.tick(tenang)


func _tick_cerita() -> void:
	_tick_wilayah()
	_tick_beban()
	_batasi()
	_tick_bilah()
	_tick_pintu()
	_tick_jatuh()
	_tick_daging()
	var r: String = Denah.ruang(pemain.letak)
	if r != ruang_kini:
		ruang_kini = r
		var baru: bool = not pernah_masuk.has(r)
		pernah_masuk[r] = true
		catat("ruang", pemain.letak, {"id": r, "baru": baru})
	var d: String = Denah.daerah(pemain.datar()) if r == "halaman" else ""
	if d != daerah_kini:
		daerah_kini = d
		if d != "" and not pernah_masuk.has("daerah_" + d):
			pernah_masuk["daerah_" + d] = true
			catat("daerah", pemain.letak, {"id": d})
	_tick_epilog()


static func _di_dalam(w: Dictionary, p: Vector3, lebih: float) -> bool:
	return (w["kotak"] as Rect2).grow(lebih).has_point(Vector2(p.x, p.z)) and absf(p.y - float(w["y"])) < 2.2


## Penampakan yang pemicunya diinjak pemain, dan bayangan yang pergi saat didekati.
func _tick_daging() -> void:
	daging.tick(self)
	if not bayangan_pergi and pemain.letak.y < Denah.TENGAH + 1.0 and pemain.datar().distance_to(Denah.SPREI) < BAYANGAN:
		bayangan_pergi = true
		super.catat("berubah", pemain.letak, {})
	if daging.ada() or sedang_bertarung() or pemain.mati():
		return
	for l: Dictionary in Denah.LEWAT:
		if pernah_lewat.has(l["id"]) or absf(pemain.letak.y - float(l["y"])) > 1.6 or not (l["pemicu"] as Rect2).has_point(pemain.datar()) or not berlaku(l["syarat"]):
			continue
		pernah_lewat[l["id"]] = true
		daging.lewat(self, l["jalur"], float(l["y"]))
		return


func _syarat(w: Dictionary) -> bool:
	match str(w.get("syarat", "")):
		"pedang":
			return pemain.bersenjata
		"gerbang":
			return kunci.has("gerbang") and lonceng
	return true


## Sejauh apa pemain harus masuk supaya bisa diketahui.
static func _tepi(w: Dictionary) -> float:
	return MASUK_DALAM if w.get("kecil", false) else 0.4


func _anggota(id: String) -> Array[Musuh]:
	var isi: Array[Musuh] = []
	for e: Musuh in musuh:
		if rumah.has(e) and rumah[e][0] == id and not e.hancur():
			isi.append(e)
	return isi


func _tick_wilayah() -> void:
	for w: Dictionary in Denah.WILAYAH:
		var id: String = w["id"]
		var k: Dictionary = wilayah[id]
		if k["beres"]:
			continue
		if k["sadar"]:
			var isi: Array[Musuh] = _anggota(id)
			if isi.is_empty():
				_beres(w)
			elif w.get("bos", false) or w.get("kecil", false) or _di_dalam(w, pemain.letak, 3.0):
				k["lupa"] = 0
				k["ribut"] = int(k["ribut"]) + 1
				_bangunkan(w, isi, int(k["ribut"]) > int(RIBUT[1]))
			else:
				k["lupa"] = int(k["lupa"]) + 1
				if int(k["lupa"]) > LUPA:
					_tidurkan(w, isi)
			continue
		if not _syarat(w):
			continue
		if w.get("bos", false):
			if absf(pemain.letak.y - float(w["y"])) < 1.2 and (w["pemicu"] as Rect2).has_point(pemain.datar()):
				if id == "gerbang":
					sebelum_gerbang = _rekam_badan()
				_sadarkan(w)
				_isi(w)
				_tutup_pagar(w)
			continue
		if w.get("kecil", false) and _anggota(id).is_empty():
			# Dihancurkan dari ambang pintu sebelum ia sempat menutup jalannya.
			_beres(w)
			continue
		# Pemain di luar wilayahnya tidak mungkin diketahui, jadi isinya tidak perlu dicari.
		if _di_dalam(w, pemain.letak, _tepi(w)) and _bangunkan(w, _anggota(id), false):
			_sadarkan(w)
			if w.get("kecil", false):
				_tutup_pagar(w)
				for e: Musuh in _anggota(id):
					e.bos = true
					catat("bos_kecil", e.letak, {"siapa": e})


func _tutup_pagar(w: Dictionary) -> void:
	if not w.has("pagar"):
		return
	var tinggi: float = float(w.get("pagar_tinggi", 9.0))
	for g: Array in w["pagar"]:
		_pagar.append(medan.kotak(g[0], g[1], float(w["y"]), float(w["y"]) + tinggi))
	catat("pagar_tutup", pemain.letak, {"nomor": 0, "pagar": w["pagar"], "y": w["y"], "tinggi": tinggi})


## Membangunkan yang tahu ada pemain. ribut: temannya sudah cukup lama bertarung untuk
## terdengar. Benar bila ada yang bangun.
func _bangunkan(w: Dictionary, isi: Array[Musuh], ribut: bool) -> bool:
	var ada: bool = false
	for e: Musuh in isi:
		if e.tidur and (_menyadari(w, e) or (ribut and _mendengar_teman(e, isi))):
			e.bangun()
			catat("sadar", e.letak, {"siapa": e})
		ada = ada or not e.tidur
	return ada


## Peti yang didorong bisa ditabrak, dan baloknya ikut pindah.
func _tick_beban() -> void:
	for e: Musuh in musuh:
		if not e.beban.is_finite():
			continue
		var di: Vector2 = Vector2(e.beban.x, e.beban.z)
		var lama: Medan.Balok = _beban.get(e)
		if lama != null and lama.pusat.distance_to(di) < 0.04:
			continue
		if lama != null:
			medan.buang(lama)
		_beban[e] = medan.kotak(di, Vector2(0.68, 2.0), e.beban.y, e.beban.y + 0.55, -e.beban_hadap)


## Pemain hanya diketahui dari dalam wilayahnya, jadi dinding tetap menutupi. Dari belakang
## ia bisa didekati sampai beberapa langkah, asal tidak menebas.
func _menyadari(w: Dictionary, e: Musuh) -> bool:
	if pemain.mati() or absf(pemain.letak.y - e.letak.y) > 2.2 or not _di_dalam(w, pemain.letak, _tepi(w)):
		return false
	var ke: Vector2 = pemain.datar() - e.datar()
	var jauh: float = ke.length()
	if jauh < float(e.indra[2]):
		return true
	if jauh < float(e.indra[3]) * (1.0 if pemain.state == Pemain.TEBAS or pemain.state == Pemain.HANTAM else 0.6 if pemain.state == Pemain.DASH else 0.0):
		return true
	if jauh > float(e.indra[0]) or absf(e.depan().angle_to(ke)) > deg_to_rad(float(e.indra[1])):
		return false
	return medan.sinar(e.letak + Vector3(0, 1.4, 0), pemain.letak + Vector3(0, 1.3, 0)) >= 0.999


func _mendengar_teman(e: Musuh, isi: Array[Musuh]) -> bool:
	if float(e.indra[3]) < 5.0:
		return false
	for t: Musuh in isi:
		if not t.tidur and t.letak.distance_to(e.letak) < float(RIBUT[0]):
			return true
	return false


func _sadarkan(w: Dictionary) -> void:
	var tk: Array = TINGKAT[int(w["tingkat"])]
	wilayah[w["id"]]["sadar"] = true
	wilayah[w["id"]]["lupa"] = 0
	wilayah[w["id"]]["ribut"] = 0
	_wilayah_kini = w["id"]
	galak_dasar = float(tk[0])
	giliran_dasar = int(tk[1])
	luka_dasar = float(tk[2])
	catat("wilayah", pemain.letak, {"id": w["id"]})


func _tidurkan(w: Dictionary, isi: Array[Musuh]) -> void:
	wilayah[w["id"]]["sadar"] = false
	wilayah[w["id"]]["lupa"] = 0
	for e: Musuh in isi:
		e.taruh(rumah[e][1], rumah[e][2])
		e.hidup = e.nyawa
		e.tabah = e.tabah_bangkit
		e.giliran = false
		e.state = Musuh.DATANG
		e.umur = 0
		e.tidur = true
		e.mulai_kerja()
		if lonceng and w.get("luar", false):
			_dengar_lonceng(e)
		if pemain.kunci == e:
			pemain.kunci = null


func _beres(w: Dictionary) -> void:
	wilayah[w["id"]]["beres"] = true
	pemain.hidup = mini((pemain as PemainDunia).nyawa, pemain.hidup + PULIH_WILAYAH)
	catat("wilayah_beres", pemain.letak, {"id": w["id"]})
	if w.get("bos", false) or w.get("kecil", false):
		bos_kalah[w["id"]] = true
		if w["id"] == "gerbang":
			epilog = 0
		_usaikan()
		_samakan_ubah()
	if w.has("pagar"):
		_buka_pagar()
		catat("pagar_buka", pemain.letak, {"nomor": 0})


## Yang pekerjaannya selesai pergi selagi pemain tidak melihat.
func _usaikan() -> void:
	for w: Dictionary in Denah.WILAYAH:
		if wilayah[w["id"]]["beres"] or not _usai(w):
			continue
		for e: Musuh in _anggota(w["id"]):
			catat("pergi", e.letak, {"siapa": e})
			if _beban.has(e):
				medan.buang(_beban[e])
				_beban.erase(e)
			if pemain.kunci == e:
				pemain.kunci = null
			rumah.erase(e)
			musuh.erase(e)
		wilayah[w["id"]]["beres"] = true


## Berhenti bekerja dan menghadap menara lonceng.
func _dengar_lonceng(e: Musuh) -> void:
	e.kerja = [["dengar", e.datar(), Musuh.sudut(Denah.MENARA - e.datar()), 0]]
	e.indra = INDRA_LONCENG
	e.mulai_kerja()


# --- Sesudah dagingnya berhenti ------------------------------------------------------------

func _tick_epilog() -> void:
	if epilog < 0:
		return
	epilog += 1
	if ruang_kini != "kota":
		return
	if not utuh and not tahu.has("jendela") and pemain.datar().distance_to(Vector2(Denah.KOTA_JENDELA.x, Denah.KOTA_JENDELA.z)) < JENDELA:
		tahu["jendela"] = true
		catat("jendela", Denah.KOTA_JENDELA, {})
		_samakan_ubah()
	if pemain.letak.z > Denah.KOTA_UJUNG:
		_akhiri("pulang")


func _akhiri(id: String) -> void:
	if akhir != "":
		return
	akhir = "utuh" if utuh else id
	tamat = true
	catat("akhir", pemain.letak, {"id": akhir})


func _yang_berlutut() -> Daging:
	if not wilayah["gerbang"]["sadar"] or wilayah["gerbang"]["beres"]:
		return null
	for e: Musuh in musuh:
		if e is Daging and (e as Daging).berlutut:
			return e
	return null


## Tangannya sudah terulur dan tombol serangnya sudah dilepas cukup lama, jadi tebasan berikutnya
## memang disengaja.
func boleh_menolak() -> bool:
	var d: Daging = _yang_berlutut()
	return d != null and d.umur >= Daging.LUTUT_KEBAL and _sejak_serang >= SENGAJA


## Daging dan tulangnya jadi satu orang lagi. Semua yang dipinjam terlepas.
func _bersatu() -> void:
	var d: Daging = _yang_berlutut()
	var p: PemainDunia = pemain
	utuh = true
	tulang_hilang.clear()
	for i: int in range(jatuh.size() - 1, -1, -1):
		if jatuh[i]["apa"] == "cangkok":
			jatuh.remove_at(i)
	p.cangkok.clear()
	p.hitung()
	p.hidup = p.nyawa
	d.menyerah()
	catat("bersatu", d.letak, {"siapa": d})
	_samakan_ubah()


## Membaca sisa dagingnya. Tulang yang sempat ia bawa kembali ke kaki pemain.
func _baca_sisa(j: Dictionary) -> void:
	j["sudah"] = true
	var n: int = 0
	for slot: String in tulang_hilang:
		var di: Vector3 = _alas(pemain.letak + Vector3(cos(float(n) * 1.7), 0, sin(float(n) * 1.7)) * 1.1)
		jatuh.append({"apa": "cangkok", "id": "asli_" + slot, "letak": di, "biar": false})
		super.catat("jatuh", di, {"id": "asli_" + slot})
		n += 1
	tulang_hilang.clear()
	_samakan_ubah()


func _buka_pagar() -> void:
	for b: Medan.Balok in _pagar:
		medan.buang(b)
	_pagar.clear()


## Monster tidak keluar dari wilayahnya.
func _batasi() -> void:
	for e: Musuh in musuh:
		if e.tidur or not rumah.has(e):
			continue
		var w: Dictionary = _denah_wilayah(rumah[e][0])
		var r: Rect2 = (w["kotak"] as Rect2).grow(-e.jari * 0.6)
		var p: Vector2 = e.datar().clamp(r.position, r.end)
		if p != e.datar():
			e.letak.x = p.x
			e.letak.z = p.y


## Yang tidur tidak ikut giliran dan tidak dikunci.
func terdekat(dari: Vector3, jauh: float) -> Musuh:
	var pilih: Musuh = null
	for e: Musuh in musuh:
		if not e.hancur() and not e.tidur and e.letak.distance_to(dari) < jauh:
			jauh = e.letak.distance_to(dari)
			pilih = e
	return pilih


func sedang_bertarung() -> bool:
	for e: Musuh in musuh:
		if not e.tidur and not e.hancur() and e.letak.distance_to(pemain.letak) < BAHAYA and _bisa_sampai(e):
			return true
	return false


## Monster tidak keluar dari wilayahnya. Yang di lantai lain, di balik tembok, atau tertahan jauh
## di dalam batasnya tidak menghalangi apa-apa, kecuali ia sedang menyerang dan jalannya terbuka.
func _bisa_sampai(e: Musuh) -> bool:
	if not rumah.has(e):
		return true
	var w: Dictionary = _denah_wilayah(rumah[e][0])
	if _di_dalam(w, pemain.letak, 0.4):
		return true
	var r: Rect2 = w["kotak"]
	var p: Vector2 = pemain.datar()
	if p.distance_to(p.clamp(r.position, r.end)) > LENGAN and not e.menyerang():
		return false
	return absf(e.letak.y - pemain.letak.y) < 2.6 and medan.sinar(e.letak + Vector3(0, 1.4, 0), pemain.letak + Vector3(0, 1.3, 0)) >= 0.999


# --- Pintu, kunci, dan yang tergeletak ---------------------------------------------------

func _tick_pintu() -> void:
	for id: String in pintu:
		if not pintu[id]["buka"] and Denah.PINTU[id]["kunci"] == "" and _dekat_pintu(id) < 1.5:
			buka_pintu(id)
		if id == "gerbang" or not pintu[id]["buka"]:
			continue
		var d: Dictionary = _letak_pintu[id]
		var y: float = d["y"]
		if pemain.letak.y < y - 0.4 or pemain.letak.y > y + float(d["tinggi"]) - 0.3:
			continue
		# Harus melintasi ambang, termasuk saat melesat atau kembali dari arah lain.
		var pusat: Vector2 = d["pusat"]
		var normal := Vector2.DOWN if d["sumbu"] == "x" else Vector2.RIGHT
		var lalu := Vector2(pemain.letak_lalu.x, pemain.letak_lalu.z) - pusat
		var kini := pemain.datar() - pusat
		var awal := lalu.dot(normal)
		var akhir := kini.dot(normal)
		if akhir == 0.0 or awal * akhir > 0.0:
			continue
		var ambang := lalu.lerp(kini, awal / (awal - akhir))
		if ambang.length() > float(d["lebar"]) * 0.5:
			continue
		var arah := normal * signf(akhir)
		var tujuan := pusat + arah * (float(d["tebal"]) * 0.5 + 0.55)
		var alas := medan.lantai(tujuan, pemain.jari, y + 0.35)
		if absf(alas - y) > 0.4 or medan.halang(tujuan, pemain.jari, alas, alas + pemain.tinggi) != null:
			tujuan = pusat
			alas = y
		var titik := Vector3(tujuan.x, alas, tujuan.y)
		if pintu_terakhir == id and titik_bangun == titik and arah_bangun == Pemain.sudut(arah):
			continue
		pintu_terakhir = id
		titik_bangun = titik
		arah_bangun = Pemain.sudut(arah)
		catat("titik_bangun", titik, {"id": id})


func _dekat_pintu(id: String) -> float:
	var p: Dictionary = _letak_pintu[id]
	if absf(pemain.letak.y - float(p["y"])) > 1.0:
		return INF
	var d: Vector2 = pemain.datar() - (p["pusat"] as Vector2)
	var sejajar: float = absf(d.x) if p["sumbu"] == "x" else absf(d.y)
	var tegak: float = absf(d.y) if p["sumbu"] == "x" else absf(d.x)
	return tegak if sejajar < float(p["lebar"]) * 0.5 + 0.5 else INF


## Pemain berdiri di sisi tempat palangnya terpasang.
func sisi_palang(id: String) -> bool:
	return (pemain.datar() - (Denah.pintu(id)["pusat"] as Vector2)).dot(Denah.PINTU[id]["sisi"]) > 0.0


## Pintu yang palangnya di sisi lain dianggap belum bisa, lihat sisi_palang().
func bisa_buka(id: String) -> bool:
	var k: String = Denah.PINTU[id]["kunci"]
	match k:
		"":
			return true
		"palang":
			return sisi_palang(id)
		"surat":
			return surat.size() >= SURAT_CUKUP
		"bos":
			return bos_kalah.has("aula")
		"gerbang":
			return kunci.has("gerbang") and lonceng and bos_kalah.has("gerbang")
	return kunci.has(k)


## Kenapa pintunya belum bisa dibuka.
func _alasan(id: String) -> String:
	match str(Denah.PINTU[id]["kunci"]):
		"palang":
			return "dipalang"
		"surat":
			tahu["segel"] = true
			return "segel"
		"bos":
			return "terpaku"
		"gerbang":
			if kunci.has("gerbang"):
				tahu["rantai"] = true
				return "rantai"
	return "terkunci"


func buka_pintu(id: String) -> void:
	if pintu[id]["buka"]:
		return
	medan.buang(pintu[id]["balok"])
	pintu[id] = {"buka": true, "balok": null}
	var p: Dictionary = Denah.pintu(id)
	catat("pintu", Vector3((p["pusat"] as Vector2).x, p["y"], (p["pusat"] as Vector2).y), {"id": id})
	if id == "aula":
		_samakan_ubah()


func _tick_jatuh() -> void:
	for i: int in range(jatuh.size() - 1, -1, -1):
		var j: Dictionary = jatuh[i]
		var d: float = (j["letak"] as Vector3).distance_to(pemain.letak)
		if j["biar"] and d > RAIH + 1.4:
			j["biar"] = false
		if j["apa"] != "cangkok" or not Cangkok.itu_asli(j["id"]) or bos_kalah.has("gerbang"):
			continue
		if d < RAIH + 1.4:
			j.erase("ingat")
		elif d > INGATKAN and not j.has("ingat"):
			j["ingat"] = true
			catat("tulang_jauh", j["letak"], {"slot": Cangkok.slot(j["id"])})
		if d > DITINGGAL and pemungut.is_empty() and not wilayah["gerbang"]["sadar"]:
			pemungut = {"benda": j, "umur": 0}
			daging.pungut(self, j["letak"])
			catat("pemungut_datang", j["letak"], {"slot": Cangkok.slot(j["id"])})
	_tick_pemungut()


func _tick_pemungut() -> void:
	if pemungut.is_empty():
		return
	var j: Dictionary = pemungut["benda"]
	pemungut["umur"] = int(pemungut["umur"]) + 1
	if (j["letak"] as Vector3).distance_to(pemain.letak) < USIR:
		pemungut = {}
		j.erase("ingat")
		daging.pergi(self)
		catat("pemungut_diusir", j["letak"], {"slot": Cangkok.slot(j["id"])})
	elif int(pemungut["umur"]) >= PUNGUT:
		pemungut = {}
		tulang_hilang.append(Cangkok.slot(j["id"]))
		jatuh.erase(j)
		daging.pergi(self)
		catat("tulang_diambil", pemain.letak, {"slot": tulang_hilang[-1], "letak_tulang": j["letak"]})
		_samakan_ubah()


## Pasien Kedua Belas mengambil satu tulang dari Daging dan menaruhnya di kaki pemain. Hanya
## sekali. Mengembalikan slotnya, atau kosong bila tidak ada yang hilang.
func kembalikan_tulang() -> String:
	if tulang_kembali or tulang_hilang.is_empty():
		return ""
	tulang_kembali = true
	var slot: String = tulang_hilang.pop_back()
	jatuh.append({"apa": "cangkok", "id": "asli_" + slot, "letak": _alas(pemain.letak), "biar": false})
	super.catat("jatuh", _alas(pemain.letak), {"id": "asli_" + slot})
	_samakan_ubah()
	return slot


func _alas(p: Vector3) -> Vector3:
	return Vector3(p.x, medan.lantai(Vector2(p.x, p.z), 0.2, p.y + 0.5), p.z)


func catat(jenis: String, letak: Vector3, isi: Dictionary) -> void:
	super.catat(jenis, letak, isi)
	if jenis == "hancur":
		_jatuhkan(isi["siapa"])
	elif jenis == "berlutut":
		_sejak_serang = 0
		# Jeritan yang masih menjalar di lantai ikut berhenti.
		kejut.clear()
	elif jenis == "mati":
		var e: Musuh = terdekat(letak, 14.0)
		riwayat_mati.append({"ruang": Denah.nama_tempat(letak), "oleh": e.nama if e != null else ""})


func _jatuhkan(e: Musuh) -> void:
	hancur_semua += 1
	if e.jenis == "kepala_ahli":
		jatuh.append({"apa": "kunci", "id": "gerbang", "letak": _alas(e.letak) + Vector3(0, 0.6, 0), "biar": false})
	elif e.jenis == "juru_susun":
		jatuh.append({"apa": "surat", "id": "kuitansi", "letak": _alas(e.letak) + Vector3(0, 0.7, 0), "biar": false})
	elif e is Daging:
		jatuh.append({"apa": "sisa", "id": "sisa", "letak": _alas(e.letak) + Vector3(0, 0.2, 0), "biar": false})
	if not Cangkok.DARI.has(e.jenis):
		return
	var id: String = Cangkok.DARI[e.jenis]
	if pernah_jatuh.has(id) and acak.randf() > JATUH_LAGI:
		return
	pernah_jatuh[id] = true
	jatuh.append({"apa": "cangkok", "id": id, "letak": _alas(e.letak), "biar": false})
	super.catat("jatuh", _alas(e.letak), {"id": id})


## Yang bisa dilakukan pemain di tempat ia berdiri: {apa, id, letak, benda}, atau kosong. Selagi
## ada yang mengancam, benda yang butuh waktu tidak ditawarkan, lihat terhalang().
func sasaran() -> Dictionary:
	var pilih: Dictionary = {}
	if pemain.mati():
		return pilih
	var berlutut: Daging = _yang_berlutut()
	if berlutut != null and berlutut.letak.distance_to(pemain.letak) < ULUR:
		if berlutut.umur < Daging.LUTUT_KEBAL:
			# Tangannya belum sampai terulur.
			return pilih
		return {"apa": "daging", "id": "daging", "letak": berlutut.letak + Vector3(0, 1.0, 0), "benda": {}}
	var dekat: float = RAIH
	for j: Dictionary in jatuh:
		if j.has("sudah") or (j["apa"] == "kunci" and not berlaku(str(Denah.KUNCI[j["id"]].get("syarat", "")))):
			continue
		var di: Vector3 = j["letak"]
		var d: float = Vector2(di.x, di.z).distance_to(pemain.datar()) - (0.0 if j["apa"] == "cangkok" else RAIH_KUNCI)
		if not j["biar"] and d < dekat and di.y > pemain.letak.y - 0.8 and di.y < pemain.letak.y + 2.2:
			dekat = d
			pilih = {"apa": j["apa"], "id": j["id"], "letak": di, "benda": j}
	if pilih.is_empty():
		pilih = _bukti()
	if not pilih.is_empty():
		return pilih
	for id: String in pintu:
		if id == "gerbang" and ((epilog >= 0 and epilog < HENING) or (wilayah["gerbang"]["sadar"] and not wilayah["gerbang"]["beres"])):
			continue
		if not pintu[id]["buka"] and Denah.PINTU[id]["kunci"] != "" and _dekat_pintu(id) < 1.5:
			var p: Dictionary = Denah.pintu(id)
			return {"apa": "pintu", "id": id, "letak": Vector3((p["pusat"] as Vector2).x, float(p["y"]) + 1.2, (p["pusat"] as Vector2).y), "benda": {}}
	return _benda_dekat(sedang_bertarung())


## Surat yang bisa ditunjukkan kepada Kepala Ahli Bedah di tengah pertarungannya, atau kosong.
## Urutannya menurut SURAT di denah.gd, dan tiap surat hanya sekali dalam satu pertarungan.
func _bukti() -> Dictionary:
	if surat.is_empty() or not wilayah["aula"]["sadar"] or wilayah["aula"]["beres"]:
		return {}
	for e: Musuh in _anggota("aula"):
		var k: KepalaAhli = e as KepalaAhli
		if k == null or not k.bisa_ditunjuk() or k.letak.distance_to(pemain.letak) > TUNJUK:
			continue
		for id: String in Denah.SURAT:
			if surat.has(id) and not k.ditunjukkan.has(id):
				return {"apa": "bukti", "id": id, "letak": k.letak + Vector3(0, 1.6, 0), "benda": {}}
	return {}


func _tunjukkan(id: String) -> void:
	for e: Musuh in _anggota("aula"):
		var k: KepalaAhli = e as KepalaAhli
		if k != null:
			k.tunjukkan(id, self)
			catat("bukti", k.letak, {"siapa": k, "id": id, "banyak": k.ditunjukkan.size()})
			return


## Yang ada di dekat pemain tetapi baru bisa dikerjakan sesudah keadaannya aman, atau kosong.
## Selama melawan bos tidak ada yang ditandai, karena jalannya memang sedang tertutup.
func terhalang() -> Dictionary:
	if pemain.mati() or not sedang_bertarung():
		return {}
	for e: Musuh in musuh:
		if e.bos and not e.tidur and not e.hancur():
			return {}
	return _benda_dekat(false)


## Tokoh atau benda terdekat yang terjangkau. sekali: hanya yang ada di SEKALI_TEKAN.
func _benda_dekat(sekali: bool) -> Dictionary:
	var pilih: Dictionary = {}
	var dekat: float = RAIH
	for daftar: Array in [["tokoh", Denah.TOKOH], ["benda", Denah.BENDA]]:
		for b: Dictionary in daftar[1]:
			if sekali and not SEKALI_TEKAN.has(str(b.get("aksi", ""))):
				continue
			if b.has("syarat") and not berlaku(b["syarat"]):
				continue
			var di: Vector3 = b["letak"]
			var d: float = Vector2(di.x, di.z).distance_to(pemain.datar()) - (0.6 if daftar[0] == "tokoh" else 0.0)
			if d < dekat and di.y > pemain.letak.y - 0.8 and di.y < pemain.letak.y + 2.4:
				dekat = d
				pilih = {"apa": daftar[0], "id": b["id"], "letak": di, "benda": b}
	return pilih


## Mengerjakan sasaran. Mengembalikan "ambil", "pasang", "buka", nama aksinya, alasan pintunya
## belum terbuka, atau "" bila sasarannya untuk dibaca atau diajak bicara.
func kerjakan(s: Dictionary) -> String:
	match str(s.get("apa", "")):
		"kunci":
			kunci[s["id"]] = true
			jatuh.erase(s["benda"])
			catat("kunci", s["letak"], {"id": s["id"]})
			return "ambil"
		"piala":
			(pemain as PemainDunia).nyawa_tambah = PIALA_NYAWA
			(pemain as PemainDunia).hitung()
			pemain.hidup = (pemain as PemainDunia).nyawa
			jatuh.erase(s["benda"])
			catat("piala", s["letak"], {})
			return "ambil"
		"balsam":
			balsam += 1
			(pemain as PemainDunia).nyawa_tetap = balsam * BALSAM_NYAWA
			(pemain as PemainDunia).hitung()
			pemain.hidup = (pemain as PemainDunia).nyawa
			jatuh.erase(s["benda"])
			catat("balsam", s["letak"], {"ke": balsam})
			return "ambil"
		"cangkok":
			_pasang(s)
			return "pasang"
		"pintu":
			if not bisa_buka(s["id"]):
				return _alasan(s["id"])
			buka_pintu(s["id"])
			return "buka"
		"surat":
			jatuh.erase(s["benda"])
			beri_surat(s["id"])
			return "surat"
		"sisa":
			_baca_sisa(s["benda"])
			return "sisa"
		"daging":
			_bersatu()
			return "bersatu"
		"bukti":
			_tunjukkan(s["id"])
			return "bukti"
		"tokoh", "benda":
			return _lakukan(s)
	return ""


## Mengerjakan "aksi" satu benda atau tokoh. Kosong bila ia hanya untuk dibaca.
func _lakukan(s: Dictionary) -> String:
	var b: Dictionary = s["benda"]
	var aksi: String = str(b.get("aksi", ""))
	match aksi:
		"putar":
			putaran += 1
			catat("putar_meja", s["letak"], {"ke": putaran})
			_samakan_ubah()
		"pecah":
			bebas = true
			catat("bongkah_pecah", s["letak"], {})
			_samakan_ubah()
		"baju":
			baju = true
			catat("baju", s["letak"], {})
			_samakan_ubah()
		"laci":
			return _tarik_laci(int(b["ke"]), s["letak"])
		"cincin":
			return _putar_cincin(int(b["ke"]), s["letak"])
		"lonceng":
			lonceng = true
			catat("lonceng", s["letak"], {})
			for e: Musuh in musuh:
				if e.tidur and rumah.has(e) and _denah_wilayah(rumah[e][0]).get("luar", false):
					_dengar_lonceng(e)
			_samakan_ubah()
		"ketuk":
			if (pemain as PemainDunia).cangkok.is_empty() and not utuh:
				return "sunyi"
			_akhiri("pinjaman")
		"genggam":
			# Bajunya baru sampai sekarang kalau pemain membawanya tanpa pernah menemuinya di kolam.
			berbaju = berbaju or baju
			_akhiri("saksi")
	return aksi


## Sesudah berbicara dengan Pasien Kedua Belas. Jarinya beku, jadi ia baru bisa menulis
## kesaksiannya kalau bajunya dibawakan: "baju" bila ia memintanya, "surat" bila sudah ditulis.
func temui_pasien() -> String:
	if surat.has("kesaksian"):
		return ""
	if not baju:
		tahu["baju"] = true
		return "baju"
	berbaju = true
	beri_surat("kesaksian")
	return "surat"


## Surat keberatan sampai di tangan pemain, dan satu segel di pintu Aula patah.
func beri_surat(id: String) -> void:
	if surat.has(id):
		return
	surat[id] = true
	catat("surat", pemain.letak, {"id": id, "banyak": surat.size()})
	_samakan_ubah()


## Laci yang salah menutup semuanya lagi, dan bunyinya didengar guru yang sedang mengajar.
func _tarik_laci(ke: int, di: Vector3) -> String:
	var benar: bool = ke == laci
	laci = laci + 1 if benar else 0
	catat("laci", di, {"ke": laci, "benar": benar})
	_samakan_ubah()
	if benar:
		return "laci"
	if not wilayah["pembelajaran"]["beres"] and not wilayah["pembelajaran"]["sadar"]:
		for e: Musuh in _anggota("pembelajaran"):
			e.bangun()
			catat("sadar", e.letak, {"siapa": e})
		_sadarkan(_denah_wilayah("pembelajaran"))
	return "laci_salah"


func _putar_cincin(ke: int, di: Vector3) -> String:
	cincin[ke] = (cincin[ke] + 1) % Denah.CINCIN_BANYAK
	catat("cincin", di, {"ke": ke, "isi": cincin[ke]})
	if cincin != Denah.CINCIN_BENAR:
		return "cincin"
	peti_buka = true
	jatuh.append({"apa": "surat", "id": "putusan", "letak": Vector3(-15.4, Denah.ATAS + 1.15, -2.6), "biar": false})
	catat("peti", di, {})
	_samakan_ubah()
	return "peti"


## Yang dilepas jatuh di tempat yang baru dipasang.
func _pasang(s: Dictionary) -> void:
	var p: PemainDunia = pemain
	var slot: String = Cangkok.slot(s["id"])
	jatuh.erase(s["benda"])
	var lama: String = p.cangkok.get(slot, "")
	if lama == "" and not tulang_hilang.has(slot):
		lama = "asli_" + slot
	p.pasang(s["id"])
	if lama != "" and lama != s["id"]:
		jatuh.append({"apa": "cangkok", "id": lama, "letak": s["letak"], "biar": true})
	catat("pasang", p.letak, {"id": s["id"], "lepas": lama})


func biarkan(s: Dictionary) -> void:
	if s.get("apa", "") == "cangkok":
		s["benda"]["biar"] = true
		catat("biarkan", s["letak"], {"id": s["id"]})


# --- Dipanggil cangkokan dan monster -----------------------------------------------------

func hantam(siapa: Pemain, jari: float, luka: int) -> void:
	if (siapa as PemainDunia).punya("rusuk_bengkak"):
		jari *= Cangkok.HANTAM_LUAS
		luka += Cangkok.HANTAM_TAMBAH
		catat("ledakan", siapa.letak, {"jari": jari})
	super.hantam(siapa, jari, luka)


func tebas(siapa: Pemain, jangkau: float, lebar: float, luka: int, goyah: int, lama: int, dorong: float, sudah: Array) -> void:
	# Melesat lewat di dekat dagingnya yang berlutut bukan menolaknya, biar pun kakinya bergerigi.
	var berlutut: Daging = _yang_berlutut() if siapa.state == Pemain.DASH else null
	if berlutut != null and not sudah.has(berlutut):
		sudah.append(berlutut)
	var banyak: int = sudah.size()
	var limbung: Array = []
	for e: Musuh in musuh:
		if e.state == Musuh.LIMBUNG:
			limbung.append(e)
	super.tebas(siapa, jangkau, lebar, luka, goyah, lama, dorong, sudah)
	var p: PemainDunia = siapa
	if p.punya("rahang_penjepit") and not p.mati():
		for i: int in range(banyak, sudah.size()):
			if limbung.has(sudah[i]):
				p.hidup = mini(p.nyawa, p.hidup + Cangkok.HISAP)
				catat("hisap", (sudah[i] as Musuh).letak, {})


## Balsam menyembur ke semua yang menempel di badan pemain.
func siram(p: Pemain) -> void:
	catat("siram", p.letak, {})
	var berlutut: Daging = _yang_berlutut()
	for e: Musuh in musuh:
		if e != berlutut and not e.hancur() and e.letak.distance_to(p.letak) < 2.8 + e.jari:
			e.terima(int(Cangkok.SIRAM[0]), int(Cangkok.SIRAM[1]), (e.datar() - p.datar()).normalized() * 4.0, 0.0, self)


func dentang(p: Pemain, jari: float, lama: int) -> void:
	catat("dentang", p.letak, {"siapa": null, "jari": jari})
	for e: Musuh in musuh:
		if not e.hancur() and not e.tidur and not e.bos and e.letak.distance_to(p.letak) < jari:
			e.limbung(lama, self)


func ledakan(dari: Musuh, di: Vector3, jari: float, luka: int) -> void:
	catat("ledakan", di, {"jari": jari})
	berhenti(8)
	if pemain.datar().distance_to(Vector2(di.x, di.z)) < jari and absf(pemain.letak.y - di.y) < 1.8:
		pemain.terima(luka, Vector2(di.x, di.z), 11.0, self)
	for e: Musuh in musuh:
		if e != dari and not e.hancur() and e.letak.distance_to(di) < jari + e.jari:
			e.terima(luka * 2, 200, (e.datar() - Vector2(di.x, di.z)).normalized() * 6.0, 5.0, self)


func lontar_bilah(p: Pemain) -> void:
	var d: Vector2 = p.depan()
	bilah.append({"letak": p.letak + Vector3(d.x * 0.7, 1.1, d.y * 0.7), "lalu": p.letak + Vector3(d.x * 0.7, 1.1, d.y * 0.7), "laju": Vector3(d.x, 0, d.y) * float(Cangkok.BILAH[0]), "sisa": int(Cangkok.BILAH[3]), "sudah": []})
	catat("lontar", p.letak, {"arah": d})


func _tick_bilah() -> void:
	# Bilah yang dilontarkan sebelum dagingnya berlutut lewat begitu saja.
	var lindung: Daging = null if boleh_menolak() else _yang_berlutut()
	for i: int in range(bilah.size() - 1, -1, -1):
		var b: Dictionary = bilah[i]
		b["lalu"] = b["letak"]
		b["letak"] = (b["letak"] as Vector3) + (b["laju"] as Vector3) / 60.0
		b["sisa"] = int(b["sisa"]) - 1
		var q: Vector3 = b["letak"]
		var datar: Vector2 = Vector2(q.x, q.z)
		if int(b["sisa"]) <= 0 or medan.halang(datar, 0.08, q.y - 0.05, q.y + 0.05) != null:
			bilah.remove_at(i)
			continue
		for e: Musuh in musuh:
			if e == lindung or e.hancur() or (b["sudah"] as Array).has(e) or absf(e.letak.y + e.tinggi * 0.5 - q.y) > 1.2 or e.datar().distance_to(datar) > e.jari + 0.5:
				continue
			(b["sudah"] as Array).append(e)
			var ke: Vector2 = Vector2((b["laju"] as Vector3).x, (b["laju"] as Vector3).z).normalized()
			e.terima(int(Cangkok.BILAH[1]), int(Cangkok.BILAH[2]), ke * 2.0, 0.0, self)
			catat("kena", Vector3(e.letak.x, q.y, e.letak.z), {"siapa": e, "arah": ke, "kuat": 3, "nomor": 0})
