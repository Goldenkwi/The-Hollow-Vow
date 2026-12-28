extends "res://versi/3d-kota-bedah/scripts/cerita/cerita.gd"
## Dunia terbuka: rumah sakit dan sekolah bedah tiga lantai dengan halamannya yang beku.
## Percakapan, kamera bicara, dan pertarungannya sama dengan cerita. Yang ditambahkan di
## sini: menjelajah tanpa pindah layar, pintu dan kunci, dan memasang badan monster.

const ArenaDunia := preload("res://versi/3d-kota-bedah/scripts/dunia/arena_dunia.gd")
const DenahDunia := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const Kata := preload("res://versi/3d-kota-bedah/scripts/dunia/kata.gd")
const Cangkok := preload("res://versi/3d-kota-bedah/scripts/dunia/cangkok.gd")
const Dunia := preload("res://versi/3d-kota-bedah/scripts/view/dunia/dunia.gd")
const PapanDunia := preload("res://versi/3d-kota-bedah/scripts/view/dunia/papan_dunia.gd")
const RangkaDunia := preload("res://versi/3d-kota-bedah/scripts/view/dunia/rangka_dunia.gd")
const PeragaDunia := preload("res://versi/3d-kota-bedah/scripts/view/dunia/peraga_dunia.gd")
const Cangkokan := preload("res://versi/3d-kota-bedah/scripts/view/dunia/cangkokan.gd")
const PemainDunia := preload("res://versi/3d-kota-bedah/scripts/dunia/pemain_dunia.gd")
const Kegiatan := preload("res://versi/3d-kota-bedah/scripts/view/dunia/kegiatan.gd")
const TulangCurian := preload("res://versi/3d-kota-bedah/scripts/view/dunia/tulang_curian.gd")
const BayangDaging := preload("res://versi/3d-kota-bedah/scripts/view/dunia/bayang_daging.gd")
const ParaPasien := preload("res://versi/3d-kota-bedah/scripts/view/dunia/para_pasien.gd")
const Pasien := preload("res://versi/3d-kota-bedah/scripts/view/tokoh/pasien.gd")
const Perubahan := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perubahan.gd")
const Simpanan := preload("res://versi/3d-kota-bedah/scripts/dunia/simpanan.gd")

const LANTAI2: float = DenahDunia.TENGAH
## Pemandangan di balik tulisan pembuka: ruang, mata, yang dilihat, lalu geraknya.
const LAYAR_BUKA: Array = [
	["halaman", Vector3(20.5, LANTAI2 + 1.5, 23.5), Vector3(28.4, LANTAI2 + 4.7, 33.4), Vector3(0.5, 0.1, 0.3)],
	["halaman", Vector3(6.0, LANTAI2 + 2.0, 41.0), Vector3(1.0, LANTAI2 + 5.0, 11.0), Vector3(-0.3, 0.0, -0.8)],
	["pembelajaran", Vector3(-12.6, LANTAI2 + 1.9, -0.6), Vector3(-12.0, LANTAI2 + 1.1, -9.6), Vector3(0.1, 0.0, -0.5)],
	["halaman", Vector3(-3.6, LANTAI2 + 1.7, 35.6), Vector3(2.6, LANTAI2 + 3.0, 48.0), Vector3(0.4, 0.0, 0.3)],
	["mayat", Vector3(-7.6, 1.9, 9.8), Vector3(-10.4, 0.8, 1.0), Vector3(-0.3, -0.03, -0.3)],
]
## Pemandangan penutup menurut akhirnya, satu untuk tiap halaman. Yang terakhir dipakai terus.
## Angka kelima, bila ada, letak z pemain yang berjalan pergi saat pemandangannya muncul.
const LAYAR_TUTUP: Dictionary = {
	"pulang": [
		["kota", Vector3(2.4, LANTAI2 + 1.9, 61.0), Vector3(2.0, LANTAI2 + 1.6, 80.0), Vector3(0.0, 0.0, 0.6), 63.8],
		["kota", Vector3(1.9, LANTAI2 + 1.9, 66.2), Vector3(-1.0, LANTAI2 + 3.1, 70.0), Vector3(-0.2, 0.08, 0.2)],
		["kota", Vector3(2.8, LANTAI2 + 2.6, 76.4), Vector3(1.6, LANTAI2 + 1.6, 52.0), Vector3(0.0, 0.1, 0.3), 60.0],
		["kota", Vector3(2.5, LANTAI2 + 1.8, 74.4), Vector3(2.0, LANTAI2 + 1.3, 82.0), Vector3(0.0, 0.05, -0.3), 76.0],
	],
	"pinjaman": [
		["kota", Vector3(3.0, LANTAI2 + 1.75, 61.9), Vector3(4.9, LANTAI2 + 1.2, 60.2), Vector3(0.12, 0.0, -0.1)],
		["kota", Vector3(3.3, LANTAI2 + 1.8, 59.0), Vector3(5.0, LANTAI2 + 1.4, 60.3), Vector3(0.1, 0.0, 0.1)],
		["kota", Vector3(2.0, LANTAI2 + 1.8, 61.0), Vector3(5.0, LANTAI2 + 2.1, 60.0), Vector3(0.16, 0.0, -0.05)],
		["kota", Vector3(0.4, LANTAI2 + 2.6, 64.8), Vector3(5.0, LANTAI2 + 1.8, 60.2), Vector3(-0.2, 0.1, 0.2)],
	],
	"saksi": [
		["kota", Vector3(2.82, LANTAI2 + 1.42, 52.44), Vector3(3.98, LANTAI2 + 1.0, 51.92), Vector3(0.05, 0.0, -0.02)],
		["kota", Vector3(2.9, LANTAI2 + 1.72, 50.7), Vector3(4.15, LANTAI2 + 1.4, 52.3), Vector3(0.05, 0.0, 0.05)],
		["kota", Vector3(1.4, LANTAI2 + 2.4, 49.9), Vector3(2.8, LANTAI2 + 1.5, 62.0), Vector3(0.0, 0.1, -0.1), 53.2],
	],
	"utuh": [
		["halaman", Vector3(2.0, LANTAI2 + 2.2, 38.0), Vector3(2.0, LANTAI2 + 2.0, 56.0), Vector3(0.0, 0.0, 0.7), 49.8],
		["kota", Vector3(2.4, LANTAI2 + 1.8, 73.6), Vector3(2.0, LANTAI2 + 1.4, 82.0), Vector3(0.0, 0.0, 0.2), 75.6],
		["kota", Vector3(1.9, LANTAI2 + 1.9, 66.2), Vector3(-1.0, LANTAI2 + 3.1, 70.0), Vector3(-0.2, 0.08, 0.2)],
	],
}
## Pemandangan untuk kalimat tentang Pasien Kedua Belas yang ikut berjalan, di akhir mana pun.
const LAYAR_BERDUA: Array = ["kota", Vector3(3.5, LANTAI2 + 1.75, 72.6), Vector3(2.2, LANTAI2 + 1.1, 62.0), Vector3(0.0, 0.0, 0.3), 63.0]
## Kecepatan orang yang pulang, dan ujung lorong tempat ia hilang dari pandangan.
const LAJU_PULANG: float = 0.85
const LORONG_HABIS: float = 89.0
## Yang diketahui pemain sesudah membaca atau mendengar ini, lihat "tahu" di arena_dunia.gd.
const MEMBERI_TAHU: Dictionary = {"bilik_murid": "segel", "juru_kunci": "segel", "penggali": "segel", "juru_bendera_lobi": "rantai", "penggali_akhir": "rantai", "gerbang": "rantai", "buku_kepala": "rantai"}
## Langitnya berubah pelan sesudah dagingnya berhenti, selama sekian tick.
const FAJAR: float = 2700.0
## Musuh dan lampu lebih jauh dari ini tidak digambar.
const JAUH: float = 48.0
## Musuh yang masih bekerja lebih jauh dari ini digerakkan selang satu gambar.
const SELANG: float = 15.0
## Musuh sedekat ini selalu digerakkan, biar pun di belakang kamera.
const SELALU: float = 9.0
const NAMA_TERKUNCI: String = "Terkunci. Butuh %s"
## Kata di depan nama pintu yang belum bisa dibuka, menurut jenis kuncinya.
const TERTAHAN: Dictionary = {"palang": "Dipalang: ", "surat": "Disegel: ", "bos": "Dipaku: "}
const DIPALANG: String = "Dipalang dari sisi seberang"
const ES: Color = Color(0.72, 0.9, 1.0, 0.7)
## Waktu melambat sebentar saat dagingnya berlutut: lamanya dalam detik sungguhan, lajunya, lalu
## bagian akhir yang dipakai untuk kembali pelan-pelan.
const LAMBAT: Array[float] = [1.1, 0.4, 0.35]
## Lama surat terangkat waktu ditunjukkan kepada Kepala Ahli Bedah (detik).
const TUNJUK: float = 1.5
## Letak papan hitung Si Penggali, dan meja yang diputar di Rumah Es.
const PAPAN_HITUNG: Vector3 = Vector3(-7.2, 0.0, 6.86)
const MEJA_PUTAR: Vector3 = Vector3(27.0, DenahDunia.LUAR_Y, 10.6)

## Tekanan tombol biarkan, berlaku satu tick.
var biar: bool = false
var _sasaran: Dictionary = {}
## Yang ada di dekat pemain tetapi terhalang monster, lihat terhalang() di arena_dunia.gd.
var _halang: Dictionary = {}
var _buka: Dictionary = {}
## Yang tergeletak di dunia: [isi dari arena.jatuh, Node3D].
var _barang: Array = []
var _bilah: Array[MeshInstance3D] = []
var _bentuk_bilah: ArrayMesh = null
var _bentuk_rusuk: ArrayMesh = null
var _kait_pemain: Node3D = null
var _pagar_y: float = 0.0
## Bahan badan yang tergeletak, dipisah supaya tidak ikut berkedip saat pemain terluka.
var _bahan_barang: ShaderMaterial = Adonan.bahan(0.0, 0.5)
## Musuh -> benda yang ia pakai bekerja: {"gerak", "isi", "kepala"}. Yang tertinggal di lantai
## tetap ada sesudah ia sadar atau hancur.
var _benda_kerja: Dictionary = {}
var _bayang: BayangDaging = null
var _pasien: ParaPasien = null
var _garis: MeshInstance3D = null
var _garis_n: int = -1
## Sudut papan meja di Rumah Es, menyusul jumlah putarannya.
var _meja: float = 0.0
var _kabar_antre: Array = []
var _antre_t: float = 0.0
var _gambar_ke: int = 0
## Kebalikan letak kamera untuk _dalam_pandangan, dihitung ulang hanya saat kameranya pindah.
var _kamera_kini: Transform3D = Transform3D.IDENTITY
var _kamera_balik: Transform3D = Transform3D.IDENTITY
## Pemain sudah ditempatkan untuk pemandangan penutupnya.
var _akhir_siap: bool = false
## Baris LAYAR_TUTUP yang sedang dipakai, dan apakah Pasien Kedua Belas ikut berjalan di sana.
var _layar_akhir: Array = []
var _berdua: bool = false
## Sisa detik gerak lambatnya, lihat LAMBAT.
var _lambat: float = 0.0
## Surat yang sedang ditunjukkan: gambarnya, kepada siapa, dan sisa detiknya.
var _tunjuk: MeshInstance3D = null
var _tunjuk_ke: Musuh = null
var _tunjuk_t: float = 0.0
## Dipasang layar pilih sebelum adegannya masuk pohon: meneruskan perjalanan yang tersimpan.
var lanjut: bool = false
## Permainan yang dijalankan tes dan alat tidak menulis simpanan, kecuali tes yang menyalakan ini
## sesudah mengganti Simpanan.folder.
var catat_manual: bool = false
## Perjalanan ini sudah punya berkas, jadi keluar dari permainan juga menyimpannya.
var _tercatat: bool = false
## Isi simpanan yang sedang diteruskan. Kosong sesudah dipakai.
var _lanjutan: Dictionary = {}


func _ready() -> void:
	tempat = "mayat"
	# Tombol yang ditekan selagi memuat akan mencari kamera dan papan yang belum ada.
	set_process_input(false)
	super._ready()
	set_process_input(true)
	if DisplayServer.get_name() != "headless" and not manual:
		get_window().title = "The Hollow Vow: sekolah bedah"
	for a: Node in efek.get_children():
		if a is GeometryInstance3D:
			(a as GeometryInstance3D).custom_aabb = AABB(Vector3(-60, -4, -60), Vector3(120, 40, 152))
	if not _lanjutan.is_empty():
		_lanjutkan()
	elif babak == PEMBUKA:
		_mulai_halaman({"kata": Kata.PEMBUKA, "nama": "", "layar": true})


func _exit_tree() -> void:
	_atur_waktu(0.0)
	if _tercatat:
		_catat_perjalanan("")
	super._exit_tree()


func _dunia_arena() -> ArenaDunia:
	return arena as ArenaDunia


func _buat_arena() -> Arena:
	_denah = DenahDunia
	var a: ArenaDunia = ArenaDunia.new()
	if lanjut:
		lanjut = false
		_lanjutan = Simpanan.baca()
		if not _lanjutan.is_empty():
			a.pulihkan(_lanjutan["arena"])
	return a


func _buat_panggung() -> Node3D:
	return Dunia.new()


func _buat_papan() -> Papan:
	return PapanDunia.new()


func _buat_rangka() -> RangkaPemain:
	return RangkaDunia.new()


func _buat_peraga() -> Peraga:
	return PeragaDunia.new()


## Semua musuh sudah ada di arena sejak awal, jadi modelnya dibuat selagi memuat. Bos dan
## wujud keduanya menyusul saat dibutuhkan, tetapi bentuknya disiapkan di sini juga.
func _isi_tempat() -> void:
	for t: Dictionary in DenahDunia.TOKOH:
		if _tokoh.has(t["id"]):
			continue
		var p: Peraga = _ambil(t.get("model", t["id"]))
		p.rangka.position = t["letak"]
		p.rangka.rotation.y = float(t["hadap"])
		p.rangka.pasang(p.tokoh.gerak("diam", 0.0, 0.0))
		_tokoh[t["id"]] = [p, t]
		Dunia.napas()
	for nama: String in ["kepala_ahli", "daging", "daging_berdiri"]:
		_simpan(nama, _ambil(nama))
		Dunia.napas()
	for id: String in Cangkok.ISI:
		Cangkokan.bentuk(id)
	TulangCurian.siapkan()
	Dunia.napas()
	_bayang = BayangDaging.new()
	_bayang.utama = self
	_pasien = ParaPasien.new()
	_dunia.add_child(_pasien)
	_pasien.siapkan((panggung as Dunia).bahan)
	_garis = MeshInstance3D.new()
	_garis.material_override = (panggung as Dunia).bahan
	_garis.position = PAPAN_HITUNG
	_dunia.add_child(_garis)
	Dunia.napas()
	_olah()
	efek.bersihkan()
	_segarkan()


## Menyamakan gambar dengan keadaan arena: cangkokan, pedang, barang, dan tujuannya.
func _segarkan() -> void:
	var p: PemainDunia = arena.pemain
	punya_pedang = p.pedang
	_atur_titipan()
	(peraga.rangka as RangkaDunia).atur(p.cangkok, p.pedang, _dunia_arena().utuh)
	_samakan_barang()
	_samakan_ubah()
	papan.tujuan = _tujuan()


## Bagian dunia yang muncul dan hilang menurut kejadian, lihat Denah.PERUBAHAN.
func _samakan_ubah() -> void:
	var a: ArenaDunia = _dunia_arena()
	for id: String in DenahDunia.PERUBAHAN:
		(panggung as Dunia).ubah(id, a.berlaku(DenahDunia.PERUBAHAN[id]["syarat"]))
	if _garis_n != a.riwayat_mati.size():
		_garis_n = a.riwayat_mati.size()
		_garis.mesh = Perubahan.garis_hitung(_garis_n) if _garis_n > 0 else null


## Daging Lo memakai tulang pemain, bukan tulang penonton seperti di cerita empat tempat.
func _siap_musuh(e: Musuh) -> void:
	var p: Peraga = _peraga_musuh(e)
	if not e.jenis.begins_with("daging"):
		return
	TulangCurian.pasang(p.rangka, e.jenis, e.get("tulang"))
	p.semula = BayangDaging.GERBANG_HADAP
	p.rangka.pasang(p.tokoh.gerak("coba", 0.0, 0.0))


## Penampakan pertamanya terjadi sebelum ia sempat memungut apa pun.
func _tampakkan_daging() -> void:
	super._tampakkan_daging()
	if _hantu != null:
		TulangCurian.pasang(_hantu.rangka, "daging", [])


func _tujuan() -> String:
	var a: ArenaDunia = _dunia_arena()
	var k: String = "gerbang"
	if a.epilog >= 0:
		k = "bebas"
	elif not a.kunci.has("mayat"):
		k = "bangun"
	elif not (a.pemain as PemainDunia).pedang:
		k = "pedang"
	elif not a.kunci.has("lab"):
		k = "lab"
	elif not a.kunci.has("depan"):
		k = "depan"
	elif not a.bos_kalah.has("aula"):
		if a.pintu["aula"]["buka"]:
			k = "kepala"
		else:
			k = "surat_%d" % mini(a.surat.size(), ArenaDunia.SURAT_CUKUP) if a.tahu.has("segel") or not a.surat.is_empty() else "segel"
			if a.tahu.has("baju") and not a.surat.has("kesaksian") and a.surat.size() < ArenaDunia.SURAT_CUKUP:
				k = "baju_ada" if a.baju else "baju"
	elif not a.kunci.has("gerbang"):
		k = "kunci_gerbang"
	elif not a.lonceng:
		k = "lonceng_tahu" if a.tahu.has("rantai") else "lonceng"
	return Kata.TUJUAN[k]


# --- Simpanan -----------------------------------------------------------------------------

## Menyimpan ke berkas: di tiap pintu, tiap surat, sesudah perubahan besar, dan saat keluar.
## tulisan: tanda di kanan atas, kosong bila tidak perlu ditampilkan.
func _catat_perjalanan(tulisan: String) -> void:
	if manual and not catat_manual:
		return
	if not _tercatat:
		Simpanan.sisihkan()
	var berhasil: bool = Simpanan.tulis({"arena": _dunia_arena().rekam(), "pernah": _pernah.keys(), "mati_ke": mati_ke, "detik": detik, "ringkas": _ringkasan()})
	_tercatat = _tercatat or berhasil
	if tulisan == "":
		return
	papan.pesan_jeda = Kata.JEDA_TERSIMPAN if _tercatat else ""
	papan.tanda_tulisan = tulisan if berhasil else Kata.GAGAL_SIMPAN
	papan.tanda_pintu = 1.8


## Satu baris tentang perjalanannya, untuk layar pilih.
func _ringkasan() -> String:
	var a: ArenaDunia = _dunia_arena()
	return Kata.RINGKAS % [Kata.RINGKAS_TAMAT if a.tamat else DenahDunia.nama_tempat(a.titik_bangun), a.surat.size(), int(detik) / 60]


## Meneruskan perjalanan yang tersimpan: tanpa tulisan pembuka, langsung di pintu terakhir.
func _lanjutkan() -> void:
	var a: ArenaDunia = _dunia_arena()
	_bicara = {}
	papan.halaman = {}
	babak = MAIN
	_tercatat = true
	mati_ke = int(_lanjutan.get("mati_ke", 0))
	detik = float(_lanjutan.get("detik", 0.0))
	for id: Variant in _lanjutan.get("pernah", []):
		_pernah[str(id)] = true
	_lanjutan = {}
	_buka.clear()
	for id: String in DenahDunia.PINTU:
		if a.pintu[id]["buka"]:
			_buka[id] = true
			(panggung as Dunia).pintu_terbuka(id)
	_meja = float(a.putaran) * TAU / 3.0
	(panggung as Dunia).putar("meja_atas", MEJA_PUTAR, _meja)
	papan.tenang = a.epilog >= 0
	papan.pesan_jeda = Kata.JEDA_TERSIMPAN
	if a.pintu_terakhir != "":
		papan.pesan_mati = "E  Bangun di pintu terakhir: " + DenahDunia.nama_tempat(a.titik_bangun)
	kamera.pasang_di(a.pemain.letak, a.pemain.hadap)
	_kabarkan("Bangun lagi: " + DenahDunia.nama_tempat(a.pemain.letak), 2.6, true)


# --- Tombol -------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if manual:
		return
	if event is InputEventKey and event.is_pressed() and not event.is_echo() and (event as InputEventKey).physical_keycode == KEY_G:
		biar = true
	elif event is InputEventJoypadButton and event.is_pressed() and (event as InputEventJoypadButton).button_index == JOY_BUTTON_DPAD_DOWN:
		biar = true
	super._input(event)


func ulang() -> void:
	if babak != MAIN or (not arena.pemain.mati() and not jeda):
		return
	if jeda:
		_atur_jeda(false)
	_gantung_lagi()


func _gantung_lagi() -> void:
	mati_ke += 1
	pindah_ke("mayat")


## Susun badan di pintu terakhir, atau di tempat mayat sebelum melewati pintu pertama.
func _muat() -> void:
	_kabar_antre.clear()
	_antre_t = 0.0
	_sasaran = {}
	_halang = {}
	_hapus_ajakan()
	_atur_waktu(0.0)
	papan.tanda_pintu = 0.0
	papan.petunjuk = 0.0
	papan.kabar_sisa = 0.0
	_kosongkan()
	efek.bersihkan()
	_hapus_pagar()
	_bayang.lepas()
	_akhir_siap = false
	_layar_akhir = []
	_berdua = false
	(_tokoh["pasien_luar"][0] as Peraga).rangka.position = _tokoh["pasien_luar"][1]["letak"]
	papan.akhir = ""
	match tempat:
		"awal":
			_ulang_dunia()
		"mundur":
			_dunia_arena().mundur()
			_buka.erase("gerbang")
			(panggung as Dunia).tutup_pintu("gerbang")
		_:
			_dunia_arena().gantung_lagi()
	papan.tenang = _dunia_arena().epilog >= 0
	tempat = "mayat"
	papan.arena = arena
	efek.medan = arena.medan
	_olah()
	efek.bersihkan()
	_segarkan()
	peraga.rangka.visible = true
	peraga.rangka.pasang(Peraga.Gerak.siaga(0.0))
	kamera.pasang_di(arena.pemain.letak, arena.pemain.hadap)
	papan.kartu = ""
	if _dunia_arena().pintu_terakhir != "":
		_kabarkan("Bangun lagi: " + DenahDunia.nama_tempat(arena.pemain.letak), 2.0, true)
	elif mati_ke > 0:
		_kabarkan(Kata.KEMBALI[(mati_ke - 1) % Kata.KEMBALI.size()], 3.4, true)
	else:
		papan.pesan_mati = "E  Bangun di Tempat Mayat"
	babak = MAIN
	if _tercatat:
		_catat_perjalanan("")


## Mulai dari awal: arena baru, semua pintu tertutup lagi. Simpanan yang lama baru diganti di
## pintu pertama.
func _ulang_dunia() -> void:
	_tercatat = false
	papan.pesan_jeda = ""
	for b: Array in _barang:
		(b[1] as Node).queue_free()
	_barang.clear()
	_buka.clear()
	arena = _buat_arena()
	(panggung as Dunia).tutup_semua()
	_pasien.mulai()
	_meja = 0.0
	(panggung as Dunia).putar("meja_atas", MEJA_PUTAR, 0.0)


func _kosongkan() -> void:
	super._kosongkan()
	for e: Musuh in _benda_kerja:
		_buang_benda(e)
	_benda_kerja.clear()
	_tunjuk_t = 0.0
	_tunjuk_ke = null
	if _tunjuk != null:
		_tunjuk.visible = false


func pindah_ke(nama: String) -> void:
	tempat = nama
	babak = PINDAH


func _dari_awal() -> void:
	_tercatat = false
	mati_ke = 0
	detik = 0.0
	_pernah.clear()
	pindah_ke("awal")


# --- Percakapan ---------------------------------------------------------------------------------

func _periksa(b: Dictionary) -> void:
	var id: String = b["id"]
	var tokoh: bool = b["apa"] == "tokoh"
	var kata: Array = []
	var kunci: String = id
	if tokoh:
		if id == "juru_bendera" and punya_pedang and _dunia_arena().bebas and _pernah.has("pasien") and not _pernah.has("juru_bendera_dua_belas"):
			kunci = "juru_bendera_dua_belas"
		elif id == "juru_bendera" and punya_pedang and not (arena.pemain as PemainDunia).cangkok.is_empty() and not _pernah.has("juru_bendera_cangkok"):
			kunci = "juru_bendera_cangkok"
		elif id == "juru_bendera_lobi" and _dunia_arena().lonceng:
			kunci = "juru_bendera_pulang" if _dunia_arena().epilog >= 0 else "juru_bendera_lonceng"
		elif id == "penggali" and _dunia_arena().epilog >= 0:
			kunci = "penggali_pulang"
		elif id == "penggali" and _dunia_arena().lonceng:
			kunci = "penggali_lonceng"
		elif id == "penggali" and _dunia_arena().bos_kalah.has("aula"):
			kunci = "penggali_akhir"
		if id == "pasien" and _dunia_arena().surat.has("kesaksian"):
			kunci = "pasien_lagi"
		elif id == "pasien" and _dunia_arena().baju:
			kunci = "pasien_baju"
		kata = Kata.dialog(kunci, _pernah.has(kunci))
		if id == "pasien":
			if kunci == "pasien_baju" and not _pernah.has("pasien"):
				kata = Kata.dialog("pasien", false).slice(0, 4) + [Kata.ITU_BAJUKU] + kata
			if kunci != "pasien":
				kata = kata + _dari_pasien()
			_pernah["pasien"] = true
	elif id == "catatan_murid":
		kata = Kata.catatan(_dunia_arena().riwayat_mati)
	elif Kata.DIALOG.has(id):
		kata = Kata.dialog(id, _pernah.has(id))
	else:
		kata = Kata.BENDA.get(id, [])
	if kata.is_empty():
		return
	_pernah[kunci] = true
	babak = BICARA
	_mulai_halaman({"kata": kata, "nama": Kata.nama(id), "id": id, "kunci": kunci, "tokoh": tokoh, "letak": b["letak"]})


## Tulisan yang dibaca di tempat, tanpa memutar kamera.
func _baca(kata: Array, id: String, nama: String = "") -> void:
	_hapus_ajakan()
	babak = BICARA
	_mulai_halaman({"kata": kata, "nama": nama, "id": id, "tokoh": false, "letak": arena.pemain.letak})


func _baca_surat(id: String) -> void:
	_baca(Kata.SURAT[id], "surat", DenahDunia.SURAT[id]["nama"])


## Pasien Kedua Belas mengembalikan satu tulang, sekali saja.
func _dari_pasien() -> Array:
	var a: ArenaDunia = _dunia_arena()
	var slot: String = a.kembalikan_tulang()
	if slot != "":
		_olah()
		return [Kata.TULANG_KEMBALI % str(Cangkok.NAMA_SLOT[slot]).to_lower()]
	return [] if a.tulang_kembali else [Kata.TULANG_NANTI]


func _selesai_bicara(isi: Dictionary) -> void:
	if babak == PEMBUKA:
		babak = MAIN
		_kabarkan("THE HOLLOW VOW", 3.4)
		papan.petunjuk = 9.0
		return
	if babak == PENUTUP:
		babak = TAMAT
		return
	babak = MAIN
	var p: PemainDunia = arena.pemain
	var a: ArenaDunia = _dunia_arena()
	var kunci: String = isi.get("kunci", "")
	if MEMBERI_TAHU.has(kunci):
		a.tahu[MEMBERI_TAHU[kunci]] = true
		papan.tujuan = _tujuan()
	if kunci in ["pasien", "pasien_baju"]:
		# Kesaksiannya ditulis di perban, dan diserahkan sesudah bajunya ia pakai lagi.
		if a.temui_pasien() == "surat":
			_olah()
			_baca_surat("kesaksian")
			return
		papan.tujuan = _tujuan()
	if isi.get("id", "") == "juru_bendera" and not p.pedang:
		p.pedang = true
		p.hitung()
		_segarkan()
		efek.bintang(p.letak + Vector3(0, 1.1, 0), 1.0)
		papan.petunjuk = 14.0
		_kabarkan("PEDANGMU KEMBALI", 2.0)
		_tampakkan_daging()


# --- Putaran ----------------------------------------------------------------------------------------

func langkah(p: Pad) -> void:
	if babak != MAIN:
		var mundur: bool = biar and babak == TAMAT and papan.gelap > 0.95
		biar = false
		if mundur:
			pindah_ke("mundur")
			return
		super.langkah(p)
		return
	var tekan: bool = pakai
	var lepas: bool = biar
	pakai = false
	biar = false
	detik += 1.0 / 60.0
	_tick += 1
	if arena.pemain.mati():
		_sasaran = {}
		_halang = {}
		_hapus_ajakan()
		if (tekan or p.lompat) and papan.mati_sejak > 0.9:
			_gantung_lagi()
		return
	var a: ArenaDunia = _dunia_arena()
	arena.tick(p)
	_olah()
	if arena.pemain.mati():
		return
	papan.tenang = a.epilog >= 0 and not a.sedang_bertarung()
	_sasaran = a.sasaran()
	_halang = a.terhalang() if _sasaran.is_empty() else {}
	_tulis_ajakan()
	if not _sasaran.is_empty():
		if tekan:
			_kerjakan()
		elif lepas:
			a.biarkan(_sasaran)
			_olah()
	elif tekan and not _halang.is_empty():
		if papan.ajakan_redup == "":
			papan.umumkan(Kata.TERAWASI, 1.6, true)
		kamera.guncang = maxf(kamera.guncang, 0.2)
	if a.tamat and arena.pemain.di_lantai:
		babak = PENUTUP
		hancur_semua = a.hancur_semua
		_hapus_ajakan()
		papan.akhir = Kata.AKHIR[a.akhir]["nama"]
		_mulai_halaman({"kata": Kata.penutup(a.akhir, (arena.pemain as PemainDunia).cangkok, a.bebas), "nama": "", "layar": true})


func _kerjakan() -> void:
	var a: ArenaDunia = _dunia_arena()
	var s: Dictionary = _sasaran
	var ada_tulang: bool = not a.tulang_hilang.is_empty()
	var dikejar: bool = a.sedang_bertarung()
	var hasil: String = a.kerjakan(s)
	_olah()
	_sasaran = {}
	if dikejar and Kata.SAMBIL_LARI.has(hasil):
		papan.umumkan(Kata.SAMBIL_LARI[hasil], 2.6, true)
		papan.tujuan = _tujuan()
		return
	match hasil:
		"terkunci":
			papan.umumkan(NAMA_TERKUNCI % DenahDunia.KUNCI[DenahDunia.PINTU[s["id"]]["kunci"]]["nama"], 1.8, true)
			kamera.guncang = maxf(kamera.guncang, 0.2)
		"dipalang":
			papan.umumkan(DIPALANG, 1.8, true)
			kamera.guncang = maxf(kamera.guncang, 0.2)
		"terpaku":
			papan.umumkan(Kata.TERPAKU, 1.8, true)
			kamera.guncang = maxf(kamera.guncang, 0.2)
		"segel":
			_baca(Kata.segel(a.surat.size()), "segel")
			papan.tujuan = _tujuan()
		"rantai":
			kamera.guncang = maxf(kamera.guncang, 0.35)
			_baca(Kata.RANTAI, "rantai")
			papan.tujuan = _tujuan()
		"surat":
			_baca_surat(s["id"])
		"sisa":
			_baca(Kata.sisa(ada_tulang), "sisa")
		"sunyi":
			_baca(Kata.PINTU_SUNYI, "sunyi")
		"baju":
			_baca(Kata.BENDA["baju_dua_belas"], "baju")
			papan.tujuan = _tujuan()
		"":
			if arena.pemain.di_lantai:
				_hapus_ajakan()
				_periksa(s)


func _hapus_ajakan() -> void:
	papan.ajakan = ""
	papan.ajakan_dua = ""
	papan.ajakan_redup = ""


## Tulisan di dekat benda yang bisa dipakai. Cangkokan memakai kartunya sendiri. Yang terhalang
## monster hanya ditandai bila ada yang bisa dikerjakan di sana, bukan cuma dibaca.
func _tulis_ajakan() -> void:
	var layar_ini: PapanDunia = papan as PapanDunia
	layar_ini.kartu = _sasaran["id"] if _sasaran.get("apa", "") == "cangkok" else ""
	papan.ajakan_dua = ""
	papan.ajakan_di = Papan.AJAKAN_RENDAH if _sasaran.get("apa", "") == "daging" else Papan.AJAKAN_BIASA
	papan.ajakan_redup = Kata.TERAWASI if _halang.get("apa", "") == "tokoh" or (_halang.get("benda", {}) as Dictionary).has("aksi") else ""
	var a: ArenaDunia = _dunia_arena()
	var benda: Dictionary = _sasaran.get("benda", {})
	match str(_sasaran.get("apa", "")):
		"surat":
			papan.ajakan = "Ambil " + str(DenahDunia.SURAT[_sasaran["id"]]["nama"])
		"sisa":
			papan.ajakan = "Lihat yang tersisa"
		"daging":
			papan.ajakan = "Ulurkan tanganmu"
			papan.ajakan_dua = Kata.TEBAS_LAGI if a.boleh_menolak() else ""
		"bukti":
			papan.ajakan = str(Kata.TUNJUKKAN[_sasaran["id"]])
		"kunci":
			papan.ajakan = "Ambil " + str(DenahDunia.KUNCI[_sasaran["id"]]["nama"])
		"piala":
			papan.ajakan = "Minum dari piala"
		"balsam":
			papan.ajakan = "Minum Balsam Murni"
		"pintu":
			var id: String = _sasaran["id"]
			papan.ajakan = ("Buka: " if a.bisa_buka(id) else str(TERTAHAN.get(DenahDunia.PINTU[id]["kunci"], "Terkunci: "))) + str(DenahDunia.PINTU[id]["ke"])
		"tokoh":
			papan.ajakan = str(benda.get("ajakan", "Bicara"))
		"benda":
			if benda.get("aksi", "") == "cincin":
				papan.ajakan = "Putar: " + str(Kata.CINCIN[int(benda["ke"])][a.cincin[int(benda["ke"])]])
			else:
				papan.ajakan = str(benda.get("ajakan", "Periksa"))
		_:
			papan.ajakan = ""


func _kabarkan(teks: String, lama: float, kecil: bool = false) -> void:
	_kabar_antre.append([teks, lama, kecil])


## Tampil sekarang juga, mendahului yang masih mengantre.
func _kabarkan_segera(teks: String, lama: float, kecil: bool = false) -> void:
	papan.umumkan(teks, lama, kecil)
	_antre_t = lama * 0.8


func _olah() -> void:
	for k: Dictionary in arena.kejadian:
		if k["jenis"] == "kena" and k.get("siapa") != null and "tahan" in k["siapa"] and int(k["siapa"].get("tahan")) < 2:
			_percik(k)
			continue
		_tanggapi(k)
		_tanggapi_dunia(k)
	arena.kejadian.clear()


## Pukulan yang ditahan tutup peti: serpih kayu dan percikan, bukan darah.
func _percik(k: Dictionary) -> void:
	var d: Vector2 = k.get("arah", Vector2.ZERO)
	efek.bintang(k["letak"], 0.6)
	efek.hambur(k["letak"], 9, Color(0.5, 0.36, 0.24, 0.1), 3.0, Vector3(-d.x, 0.5, -d.y), 0.06, 0.5, 1.4)
	efek.hambur(k["letak"], 5, Color(1.0, 0.78, 0.35, 1.0), 4.0, Vector3(-d.x, 0.4, -d.y), 0.03, 0.3, 1.0)
	kamera.guncang = maxf(kamera.guncang, 0.22)


func _tanggapi_dunia(k: Dictionary) -> void:
	var di: Vector3 = k["letak"]
	match str(k["jenis"]):
		"ruang":
			var nama: String = DenahDunia.RUANG[k["id"]]["nama"] if DenahDunia.RUANG.has(k["id"]) else "Halaman"
			if k["baru"] and nama != "":
				_kabarkan(nama.to_upper(), 2.4)
		"daerah":
			_kabarkan(str(DenahDunia.DAERAH[k["id"]][0]).to_upper(), 2.0)
		"wilayah_beres":
			if k["id"] == "aula":
				_kabarkan(Kata.USAI, 3.4, true)
			elif k["id"] != "gerbang":
				papan.umumkan("Sunyi lagi", 1.6, true)
			_segarkan()
			if _dunia_arena().bos_kalah.has(k["id"]):
				_catat_perjalanan(Kata.TERSIMPAN)
		"bos_kecil":
			papan.umumkan((k["siapa"] as Musuh).nama.to_upper(), 2.4)
			kamera.guncang = maxf(kamera.guncang, 0.4)
		"lempar":
			var pelempar: Object = k["benda"].dari
			if pelempar != null and pelempar.jenis == "juru_susun":
				if _bentuk_rusuk == null:
					_bentuk_rusuk = _rusuk_lempar()
				(_benda[k["benda"]] as MeshInstance3D).mesh = _bentuk_rusuk
		"lengan_lepas":
			efek.hambur(di + Vector3(0, 1.3, 0), 26, Efek.TULANG, 4.2, Vector3(0, 0.8, 0), 0.08, 0.9, 1.5)
			efek.bintang(di + Vector3(0, 1.4, 0), 1.0)
			kamera.guncang = maxf(kamera.guncang, 0.45)
		"lengan_pasang":
			efek.hambur(di + Vector3(0, 1.3, 0), 14, Efek.TULANG, 2.2, Vector3(0, 0.5, 0), 0.06, 0.7, 1.2)
			efek.gelombang(di, 1.6, 0.35)
		"pergi":
			_lepas_musuh(k["siapa"])
		"surat":
			efek.bintang(di + Vector3(0, 1.1, 0), 0.9)
			_kabarkan(Kata.SURAT_KE[mini(int(k["banyak"]), Kata.SURAT_KE.size() - 1)], 3.0)
			if int(k["banyak"]) >= DenahDunia.SURAT.size():
				_kabarkan(Kata.SURAT_INGAT, 3.4, true)
			_segarkan()
			_catat_perjalanan(Kata.TERSIMPAN)
		"laci":
			papan.umumkan(Kata.LACI[int(k["ke"])], 2.4, true)
			efek.kepul(di + Vector3(-0.3, 0, 0), 4, 0.7, 0.06)
			if not k["benar"]:
				kamera.guncang = maxf(kamera.guncang, 0.4)
		"cincin":
			efek.hambur(di + Vector3(0, 0.05, -0.1), 4, Efek.PUTIH, 0.8, Vector3(0, 0.4, 0), 0.03, 0.25, 0.4)
		"peti":
			efek.kepul(di, 14, 1.6, 0.14)
			kamera.guncang = maxf(kamera.guncang, 0.35)
			_kabarkan(Kata.PETI, 2.8, true)
			_segarkan()
		"lonceng":
			for i: int in 4:
				efek.gelombang(Vector3(DenahDunia.MENARA.x, DenahDunia.MAKAM + 0.2 + 0.3 * float(i), DenahDunia.MENARA.y), 5.0 + 4.0 * float(i), 0.9 + 0.35 * float(i))
			kamera.guncang = maxf(kamera.guncang, 0.9)
			_kabarkan(Kata.LONCENG, 3.0, true)
			_kabarkan(Kata.LONCENG_HALAMAN, 3.0, true)
			_segarkan()
			_catat_perjalanan(Kata.TERSIMPAN)
		"bukti":
			_angkat_surat(k["id"], k["siapa"])
			efek.gelombang(di, 2.4, 0.45)
			efek.bintang(di + Vector3(0, 1.7, 0), 0.9)
			kamera.guncang = maxf(kamera.guncang, 0.3)
			if k["id"] == "putusan":
				_kabarkan_segera(Kata.SUMPAH, 2.4)
			if int(k["banyak"]) >= DenahDunia.SURAT.size():
				_kabarkan(Kata.MASIH_INGAT, 4.4, true)
			elif k["id"] == "putusan":
				_kabarkan(str(Kata.JAWABAN[k["id"]]), 3.4, true)
			else:
				_kabarkan_segera(str(Kata.JAWABAN[k["id"]]), 3.0, true)
		"berlutut":
			_kabarkan_segera(Kata.BERLUTUT, 3.4, true)
			arena.pemain.kunci = null
			efek.kepul(di, 12, 2.0, 0.17)
			kamera.sorot(arena.pemain.letak, di, arena.medan)
			_atur_waktu(LAMBAT[0])
		"ditolak":
			_atur_waktu(0.0)
			kamera.lepas_adegan()
			papan.umumkan(Kata.DITOLAK, 2.0, true)
			efek.gelombang(di, 2.6, 0.4)
		"bersatu":
			_atur_waktu(0.0)
			var ke: Vector3 = arena.pemain.letak - di
			for i: int in 6:
				efek.hambur(di + ke * float(i) / 6.0 + Vector3(0, 0.5 + 0.12 * float(i), 0), 16, Efek.MERAH, 1.3, ke.normalized() * 1.6, 0.09, 1.1, 0.1)
			efek.gelombang(arena.pemain.letak, 3.2, 0.9)
			efek.bintang(arena.pemain.letak + Vector3(0, 1.2, 0), 1.6)
			_lepas_musuh(k["siapa"])
			_kabarkan_segera(Kata.BERSATU, 4.4, true)
			_segarkan()
		"pagar_tutup":
			_buat_pagar(k["pagar"])
			_pagar_y = float(k["y"])
			kamera.guncang = 0.4
		"pagar_buka":
			_hapus_pagar()
		"pintu":
			_buka[k["id"]] = true
			(panggung as Dunia).ayun_pintu(k["id"], arena.pemain.letak)
			efek.kepul(di, 5, 1.0, 0.1)
		"titik_bangun":
			papan.pesan_mati = "E  Bangun di pintu terakhir: " + DenahDunia.nama_tempat(di)
			papan.tanda_tulisan = Kata.TITIK_BANGUN
			papan.tanda_pintu = 1.8
			_catat_perjalanan(Kata.TITIK_BANGUN + ", tersimpan")
		"wilayah":
			# Badan yang dibawa ke pertarungan terakhir direkam sebelum dagingnya menoleh.
			if k["id"] == "gerbang":
				_catat_perjalanan("")
		"akhir":
			_catat_perjalanan("")
		"kunci":
			efek.bintang(di, 0.9)
			_kabarkan(str(DenahDunia.KUNCI[k["id"]]["nama"]).to_upper(), 2.0)
			_segarkan()
		"piala":
			efek.bintang(di, 1.0)
			_kabarkan("NYAWA PENUHMU BERTAMBAH", 2.2)
			_segarkan()
		"balsam":
			efek.bintang(di, 0.8)
			efek.hambur(di, 16, BALSAM, 2.0, Vector3(0, 1.0, 0), 0.05, 0.8, 0.6)
			_kabarkan("BALSAM MURNI %d DARI %d" % [int(k["ke"]), DenahDunia.BALSAM.size()], 2.0)
			_kabarkan("Nyawa penuhmu bertambah sedikit, dan tidak akan hilang", 2.6, true)
			_segarkan()
		"jatuh":
			efek.gelombang(di, 1.4, 0.4)
			_samakan_barang()
		"pasang":
			_segarkan()
			efek.gelombang(di, 1.8, 0.4)
			efek.bintang(di + Vector3(0, 1.1, 0), 1.2)
			efek.hambur(di + Vector3(0, 1.0, 0), 26, Efek.MERAH, 2.8, Vector3(0, 0.6, 0), 0.06, 0.8, 1.4)
			kamera.guncang = maxf(kamera.guncang, 0.45)
			_kabarkan(Cangkok.nama(k["id"]), 1.8)
		"sadar":
			efek.bintang(di + Vector3(0, float((k["siapa"] as Musuh).tinggi) + 0.25, 0), 0.55)
		"lengah":
			efek.bintang(di + Vector3(0, 1.2, 0), 1.3)
			efek.hambur(di + Vector3(0, 1.2, 0), 18, Efek.MERAH, 3.6, Vector3(0, 0.7, 0), 0.08, 0.7, 1.4)
			kamera.guncang = maxf(kamera.guncang, 0.4)
		"biarkan":
			papan.umumkan("Dibiarkan di tempatnya", 1.2, true)
		"tulang_diambil":
			_samakan_barang()
			_kabarkan(Kata.DIAMBIL[k["slot"]], 3.4, true)
			papan.merah = 0.6
		"tulang_jauh":
			papan.umumkan(Kata.TULANG_JAUH % str(Cangkok.NAMA_SLOT[k["slot"]]), 2.6, true)
		"pemungut_datang":
			papan.umumkan(Kata.PEMUNGUT_DATANG, 2.2, true)
		"pemungut_diusir":
			papan.umumkan(Kata.PEMUNGUT_DIUSIR, 2.4, true)
		"daging_lewat":
			if _dunia_arena().tulang_hilang.has("rahang"):
				_kabarkan(Kata.TIRUAN[_tick % Kata.TIRUAN.size()], 2.6, true)
		"daging_hilang":
			efek.hambur(di + Vector3(0, 0.3, 0), 24, Efek.MERAH, 2.6, Vector3(0, 0.7, 0), 0.08, 0.8, 1.6)
			efek.kepul(di, 6, 1.6, 0.14)
		"coba_berdiri":
			papan.umumkan(Kata.COBA_BERDIRI, 2.6, true)
			efek.hambur(di + Vector3(0, 0.4, 0), 30, Efek.MERAH, 3.6, Vector3(0, 0.6, 0), 0.09, 0.8, 1.5)
			kamera.guncang = maxf(kamera.guncang, 0.5)
		"jerit":
			efek.gelombang(di + Vector3(0, 0.9, 0), 3.4, 0.4)
			papan.umumkan(Kata.TIRUAN[_tick % Kata.TIRUAN.size()], 2.2, true)
			kamera.guncang = maxf(kamera.guncang, 0.6)
		"berubah":
			_samakan_ubah()
		"putar_meja":
			papan.umumkan(Kata.PUTAR[mini(int(k["ke"]), Kata.PUTAR.size()) - 1], 2.4, true)
			efek.kepul(di, 6, 1.2, 0.1)
			kamera.guncang = maxf(kamera.guncang, 0.2 + 0.12 * float(k["ke"]))
		"bongkah_pecah":
			for i: int in 3:
				efek.hambur(di + Vector3(0, 0.6 * float(i) - 0.4, 0), 18, ES, 4.4, Vector3(0, 0.5, 0), 0.13, 0.9, 1.6)
			efek.gelombang(di - Vector3(0, 1.0, 0), 2.6, 0.45)
			efek.kepul(di, 14, 2.6, 0.2)
			kamera.guncang = maxf(kamera.guncang, 0.7)
			_kabarkan(Kata.PECAH, 2.6, true)
		"hancur":
			_samakan_barang()
			_segarkan()
		"ledakan":
			var r: float = float(k["jari"])
			efek.gelombang(di, r, 0.4)
			efek.hambur(di + Vector3(0, 0.7, 0), 34, BALSAM, 5.0, Vector3(0, 0.8, 0), 0.1, 0.8, 1.3)
			efek.hambur(di + Vector3(0, 0.7, 0), 20, Efek.MERAH, 4.4, Vector3(0, 0.8, 0), 0.09, 0.8, 1.4)
			kamera.guncang = 0.9
		"siram":
			efek.gelombang(di, 2.8, 0.36)
			efek.hambur(di + Vector3(0, 1.0, 0), 26, BALSAM, 4.4, Vector3(0, 0.5, 0), 0.08, 0.7, 1.4)
		"dentang":
			for i: int in 3:
				efek.gelombang(di + Vector3(0, 0.5 * float(i), 0), float(k["jari"]) * (1.0 - 0.18 * float(i)), 0.5 + 0.12 * float(i))
			kamera.guncang = maxf(kamera.guncang, 0.5)
		"hisap":
			efek.hambur(di + Vector3(0, 1.0, 0), 6, Efek.MERAH, 2.0, (arena.pemain.letak - di).normalized() * 2.0, 0.05, 0.5, 0.0)
		"lontar":
			efek.bintang(di + Vector3(0, 1.1, 0), 0.7)
		"tahan", "tahan_peti":
			var d: Vector2 = k.get("arah", Vector2.ZERO)
			efek.bintang(di + Vector3(d.x * 0.5, 1.2, d.y * 0.5), 0.8)
			efek.hambur(di + Vector3(d.x * 0.5, 1.2, d.y * 0.5), 12, Color(0.5, 0.36, 0.24, 0.1), 3.4, Vector3(d.x, 0.5, d.y), 0.06, 0.5, 1.4)
			kamera.guncang = maxf(kamera.guncang, 0.35)
		"pulih_musuh":
			efek.hambur(di + Vector3(0, 0.9, 0), 10, Color(0.75, 0.9, 1.0, 0.8), 1.2, Vector3(0, 1.2, 0), 0.05, 0.8, -0.4)


func _angkat_surat(id: String, kepada: Musuh) -> void:
	if _tunjuk == null:
		_tunjuk = MeshInstance3D.new()
		_tunjuk.material_override = efek.bahan_nyala
		_tunjuk.layers = Rangka.LAPIS
		_dunia.add_child(_tunjuk)
	_tunjuk.mesh = _bentuk_surat(DenahDunia.SURAT[id]["warna"])
	_tunjuk_ke = kepada
	_tunjuk_t = TUNJUK


## Suratnya terangkat di samping kiri kepala pemain, menghadap yang membacanya, lalu turun lagi.
## Tidak tepat di depannya, karena bosnya bisa sedang menyerang di sana. Pemainnya sendiri tetap
## bebas bergerak.
func _gambar_surat(dt: float) -> void:
	if _tunjuk_t <= 0.0 or _tunjuk_ke == null:
		return
	_tunjuk_t = maxf(0.0, _tunjuk_t - dt)
	var u: float = 1.0 - _tunjuk_t / TUNJUK
	var naik: float = smoothstep(0.0, 0.16, u) * (1.0 - smoothstep(0.84, 1.0, u))
	var ke: Vector3 = (_tunjuk_ke.letak - arena.pemain.letak) * Vector3(1, 0, 1)
	var arah: Vector3 = ke.normalized() if ke.length() > 0.1 else Vector3.FORWARD
	_tunjuk.visible = naik > 0.02
	_tunjuk.position = peraga.rangka.position + arah * 0.35 - kamera.basis.x * 0.72 + Vector3(0, 1.2 + 0.6 * naik, 0)
	_tunjuk.basis = Basis.looking_at(arah) * Basis.from_scale(Vector3.ONE * maxf(0.05, naik * 1.2))


## Pergi tanpa hancur: modelnya disimpan lagi dan bendanya ikut hilang.
func _lepas_musuh(e: Musuh) -> void:
	if _tampil_musuh.has(e):
		_simpan(_tampil_musuh[e][0], _tampil_musuh[e][1])
		_tampil_musuh.erase(e)
	_buang_benda(e)
	_benda_kerja.erase(e)


# --- Yang tergeletak -----------------------------------------------------------------------------------

func _samakan_barang() -> void:
	var a: ArenaDunia = _dunia_arena()
	for i: int in range(_barang.size() - 1, -1, -1):
		var masih: bool = false
		for j: Dictionary in a.jatuh:
			masih = masih or is_same(j, _barang[i][0])
		if not masih:
			(_barang[i][1] as Node).queue_free()
			_barang.remove_at(i)
	for j: Dictionary in a.jatuh:
		var ada: bool = false
		for b: Array in _barang:
			ada = ada or is_same(b[0], j)
		if ada:
			continue
		var m: MeshInstance3D = MeshInstance3D.new()
		match str(j["apa"]):
			"cangkok":
				m.mesh = Cangkokan.benda(j["id"])
				m.material_override = _bahan_barang
			"kunci":
				m.mesh = _bentuk_kunci(DenahDunia.KUNCI[j["id"]]["warna"])
				m.material_override = efek.bahan_nyala
			"balsam":
				m.mesh = _bentuk_balsam()
				m.material_override = efek.bahan_nyala
			"surat":
				m.mesh = _bentuk_surat(DenahDunia.SURAT[j["id"]]["warna"])
				m.material_override = efek.bahan_nyala
			"sisa":
				m.mesh = Perubahan.sisa_daging()
				m.material_override = _bahan_barang
			_:
				m.mesh = _bentuk_piala()
				m.material_override = efek.bahan_nyala
		m.layers = Rangka.LAPIS
		_dunia.add_child(m)
		_barang.append([j, m])


## Rusuk yang dilempar Juru Susun Tulang, terbang dengan ujung runcingnya di depan.
static func _rusuk_lempar() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.TULANG, Color(1.0, 0.95, 0.8, 0.45), 3.0)
	var titik: Array[Vector3] = []
	for i: int in 6:
		var s: float = lerpf(-1.0, 1.05, float(i) / 5.0)
		titik.append(Vector3(cos(s) * 0.42 - 0.34, 0, -sin(s) * 0.42))
	for i: int in 5:
		a.batang(titik[i], titik[i + 1], [[0.0, 0.034 - 0.004 * float(i)], [1.0, 0.03 - 0.004 * float(i) if i < 4 else 0.003]], 5)
	return a.jadi()


static func _bentuk_kunci(pita: Color) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color(0.95, 0.72, 0.3, 0.5), 1.0)
	a.batang(Vector3(0, -0.2, 0), Vector3(0, 0.12, 0), [[0.0, 0.022], [1.0, 0.022]], 5)
	for y: float in [-0.19, -0.11]:
		a.balok(Vector3(0.055, y, 0), Vector3(0.09, 0.035, 0.03))
	for i: int in 8:
		var s: float = TAU * float(i) / 8.0
		var t: float = TAU * float(i + 1) / 8.0
		a.batang(Vector3(cos(s) * 0.09, 0.2 + sin(s) * 0.09, 0), Vector3(cos(t) * 0.09, 0.2 + sin(t) * 0.09, 0), [[0.0, 0.02], [1.0, 0.02]], 4)
	a.warna = Color(pita, 0.75)
	a.balok(Vector3(0, 0.285, 0), Vector3(0.09, 0.05, 0.05))
	a.balok(Vector3(-0.045, 0.16, 0.03), Vector3(0.05, 0.26, 0.012), Basis(Vector3.BACK, -0.22))
	a.balok(Vector3(0.05, 0.18, 0.03), Vector3(0.05, 0.2, 0.012), Basis(Vector3.BACK, 0.26))
	return a.jadi()


## Surat terlipat dengan pita dan segel lilin.
static func _bentuk_surat(pita: Color) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color(0.86, 0.78, 0.6, 0.3), 1.0)
	a.balok(Vector3.ZERO, Vector3(0.3, 0.38, 0.022))
	a.warna = Color(0.62, 0.53, 0.38, 0.2)
	for y: float in [-0.065, 0.065]:
		a.balok(Vector3(0, y, 0), Vector3(0.304, 0.008, 0.026))
	a.warna = Color(0.3, 0.24, 0.18, 0.1)
	for i: int in 3:
		for s: float in [-1.0, 1.0]:
			a.balok(Vector3(-0.02 + 0.01 * float(i % 2), 0.15 - 0.03 * float(i), 0.013 * s), Vector3(0.18 - 0.04 * float(i), 0.008, 0.002))
	a.warna = Color(pita, 0.5)
	a.balok(Vector3.ZERO, Vector3(0.05, 0.386, 0.028))
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0, -0.04, 0.012 * s), Vector3(0, -0.04, 0.034 * s), [[0.0, 0.06], [0.7, 0.056], [1.0, 0.04]], 9)
	a.balok(Vector3(0.035, -0.23, 0), Vector3(0.036, 0.13, 0.01), Basis(Vector3.BACK, 0.2))
	a.balok(Vector3(-0.03, -0.24, 0), Vector3(0.036, 0.15, 0.01), Basis(Vector3.BACK, -0.14))
	return a.jadi()


## Piala dari tempurung, berisi sesuatu yang menyala.
static func _bentuk_piala() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color(0.86, 0.6, 0.26, 0.3), 1.0)
	a.batang(Vector3(0, -0.16, 0), Vector3(0, 0.02, 0), [[0.0, 0.09], [0.1, 0.085], [0.24, 0.022], [0.6, 0.028], [0.7, 0.02], [1.0, 0.05]], 8)
	a.pakai(Adonan.Sel.TULANG, Color(1, 1, 1, 0.25), 4.0)
	a.batang(Vector3(0, 0.0, 0), Vector3(0, 0.15, 0), [[0.0, 0.04], [0.4, 0.1], [1.0, 0.105]], 9)
	a.pakai(Adonan.Sel.POLOS, Color(0.85, 0.1, 0.12, 0.9), 1.0)
	a.batang(Vector3(0, 0.14, 0), Vector3(0, 0.154, 0), [[0.0, 0.09], [1.0, 0.088]], 9)
	return a.jadi()


static var _balsam: ArrayMesh = null

## Botol kecil berisi cairan hijau yang menyala, bersumbat lilin.
static func _bentuk_balsam() -> ArrayMesh:
	if _balsam == null:
		var a: Adonan = Adonan.new()
		a.pakai(Adonan.Sel.POLOS, Color(0.42, 1.0, 0.5, 0.95), 1.0)
		a.batang(Vector3(0, -0.15, 0), Vector3(0, 0.05, 0), [[0.0, 0.05], [0.12, 0.085], [0.7, 0.08], [1.0, 0.03]], 7, [0.6, 0.9, 1.1, 0.8])
		a.pakai(Adonan.Sel.POLOS, Color(0.8, 0.9, 0.8, 0.4), 1.0)
		a.batang(Vector3(0, 0.04, 0), Vector3(0, 0.12, 0), [[0.0, 0.03], [0.8, 0.028], [1.0, 0.04]], 6)
		a.pakai(Adonan.Sel.POLOS, Color(0.6, 0.14, 0.1, 0.2), 1.0)
		a.batang(Vector3(0, 0.115, 0), Vector3(0, 0.17, 0), [[0.0, 0.036], [1.0, 0.026]], 6)
		a.pakai(Adonan.Sel.POLOS, Color(0.86, 0.6, 0.26, 0.3), 1.0)
		a.batang(Vector3(0, -0.075, 0), Vector3(0, -0.055, 0), [[0.0, 0.09], [1.0, 0.09]], 7)
		_balsam = a.jadi()
	return _balsam


func _gambar_barang() -> void:
	for b: Array in _barang:
		var j: Dictionary = b[0]
		var m: Node3D = b[1]
		var o: Vector3 = j["letak"]
		var jauh: float = o.distance_to(arena.pemain.letak)
		m.visible = jauh < 26.0 and (panggung as Dunia).tampak(DenahDunia.ruang(o))
		if not m.visible:
			continue
		if j["apa"] == "sisa":
			m.position = o - Vector3(0, 0.2, 0)
			continue
		var cangkok: bool = j["apa"] == "cangkok"
		m.position = o + Vector3(0, (0.75 if cangkok else 0.0) + sin(_t * 2.4 + o.x) * 0.06, 0)
		m.rotation.y = _t * (0.9 if cangkok else 1.8)
		if cangkok:
			# Lingkaran di lantai: merah untuk badan monster, putih untuk tulang sendiri.
			var w: Color = Color(0.92, 0.88, 0.78) if Cangkok.itu_asli(j["id"]) else Color(0.95, 0.3, 0.2)
			var u: float = 0.5 + 0.5 * sin(_t * 3.0)
			efek.cakram.append([o + Vector3(0, 0.05, 0), 0.62 + 0.05 * u, 0.5 + 0.05 * u, Color(w, 0.8), Color(w, 0.4)])
			efek.cakram.append([o + Vector3(0, 0.05, 0), 0.5, 0.0, Color(w, 0.2), Color(w, 0.05)])


func _gambar_bilah(frak: float) -> void:
	var isi: Array[Dictionary] = _dunia_arena().bilah
	while _bilah.size() < isi.size():
		if _bentuk_bilah == null:
			var a: Adonan = Adonan.new()
			Cangkokan.senjata(a, Vector3(0, 0, -0.42), Vector3(0, 0, 0.3), 0)
			_bentuk_bilah = a.jadi()
		var m: MeshInstance3D = MeshInstance3D.new()
		m.mesh = _bentuk_bilah
		m.material_override = efek.bahan_nyala
		_dunia.add_child(m)
		_bilah.append(m)
	for i: int in _bilah.size():
		_bilah[i].visible = i < isi.size()
		if i < isi.size():
			_bilah[i].position = (isi[i]["lalu"] as Vector3).lerp(isi[i]["letak"], frak)
			_bilah[i].basis = Basis.looking_at(isi[i]["laju"]) * Basis(Vector3.FORWARD, _t * 22.0)


## Kait Lengan Kait: rantai dari ujung lengan ke kaitnya.
func _gambar_kait() -> void:
	var p: PemainDunia = arena.pemain
	if p.kait <= 0.2:
		if _kait_pemain != null:
			_kait_pemain.visible = false
		return
	if _kait_pemain == null:
		_kait_pemain = Node3D.new()
		_dunia.add_child(_kait_pemain)
		for b: ArrayMesh in [_kait(), _rantai_kait()]:
			var m: MeshInstance3D = MeshInstance3D.new()
			m.mesh = b
			m.material_override = efek.bahan_nyala
			_kait_pemain.add_child(m)
	_kait_pemain.visible = true
	var ujung: Vector3 = p.ujung_kait()
	var dari: Vector3 = peraga.rangka.pangkal
	_kait_pemain.position = ujung
	if ujung.distance_to(dari) > 0.1:
		_kait_pemain.basis = Basis.looking_at(ujung - dari)
		(_kait_pemain.get_child(1) as Node3D).scale = Vector3(1, 1, ujung.distance_to(dari))


func _buang_benda(e: Musuh) -> void:
	for x: Array in _benda_kerja.get(e, {"isi": []})["isi"]:
		(x[0] as Node).queue_free()


## Jarum, jasad yang diseret, peti yang didorong: mengikuti pemakainya selama ia bekerja,
## lalu tertinggal di tempat terakhirnya.
func _gambar_kerja() -> void:
	for e: Musuh in _tampil_musuh:
		if not e.tidur or e.kerja.is_empty():
			continue
		var r: Rangka = _peraga_musuh(e).rangka
		if not r.visible and _benda_kerja.has(e):
			continue
		var nama: String = "dorong_peti" if e.beban.is_finite() else e.gerak_kerja()
		var lalu: Dictionary = _benda_kerja.get(e, {"gerak": "", "isi": [], "kepala": Vector3.INF})
		if lalu["gerak"] != nama and Kegiatan.BARANG.has(nama):
			if not (Kegiatan.JASAD.has(nama) and Kegiatan.JASAD.has(lalu["gerak"])):
				_buang_benda(e)
				lalu["isi"] = Kegiatan.pasangan(nama, _bahan_barang)
				for x: Array in lalu["isi"]:
					_dunia.add_child(x[0])
			lalu["gerak"] = nama
			_benda_kerja[e] = lalu
		if not r.visible:
			continue
		if e.beban.is_finite():
			(lalu["isi"][0][0] as Node3D).transform = Transform3D(Basis(Vector3.UP, e.beban_hadap), e.beban)
		elif Kegiatan.JASAD.has(nama):
			var j: Array = Kegiatan.jasad(r.global_transform, nama, float(e.kerja_umur) / 60.0, lalu["kepala"])
			(lalu["isi"][0][0] as Node3D).transform = j[0]
			lalu["kepala"] = j[1]
			lalu["lepas"] = not j[2]
		elif Kegiatan.BARANG.has(nama):
			Kegiatan.letakkan(lalu["isi"], r, nama, _peraga_musuh(e).waktu_kerja(e))
	for e: Musuh in _benda_kerja:
		var b: Dictionary = _benda_kerja[e]
		if (b["isi"] as Array).is_empty():
			continue
		if (b["isi"][0][0] as Node3D).position.distance_to(arena.pemain.letak) > JAUH + 4.0:
			if not b.get("jauh", false):
				b["jauh"] = true
				for x: Array in b["isi"]:
					(x[0] as Node3D).visible = false
			continue
		b["jauh"] = false
		var dipakai: bool = e.tidur and (e.beban.is_finite() or e.gerak_kerja() == b["gerak"]) and _tampil_musuh.has(e) and _peraga_musuh(e).rangka.visible
		for x: Array in b["isi"]:
			var m: Node3D = x[0]
			var tetap: bool = str(x[1][1]) == "akar" and not b.get("lepas", false)
			if tetap:
				m.visible = m.position.distance_to(arena.pemain.letak) < JAUH and _dalam_pandangan(m.position) and (panggung as Dunia).tampak(DenahDunia.ruang(m.position + Vector3(0, 0.2, 0)))
			elif not dipakai:
				m.visible = false


# --- Gambar --------------------------------------------------------------------------------------------------

func _semua_bahan() -> Array[ShaderMaterial]:
	var semua: Array[ShaderMaterial] = super._semua_bahan()
	semua.append(_bahan_barang)
	if _bayang != null and _bayang.sosok != null:
		semua.append(_bayang.sosok.rangka.bahan)
	if _pasien != null:
		semua.append(_pasien.bahan_es())
	return semua


## Tokoh yang tidak terlihat tidak digerakkan.
func _gambar_tokoh(id: String, dt: float) -> void:
	var p: Peraga = _tokoh[id][0]
	if not p.rangka.visible and babak != BICARA:
		return
	var t: Dictionary = _tokoh[id][1]
	var ke: Vector3 = arena.pemain.letak - (t["letak"] as Vector3)
	var beda: float = angle_difference(float(t["hadap"]), atan2(-ke.x, -ke.z))
	if id in ["pasien", "pasien_luar"]:
		Pasien.pakai_baju(p.rangka.bagian, _dunia_arena().berbaju)
	match id:
		"juru_bendera_lobi":
			# Kakinya tidak dibaut lagi, jadi badannya ikut berputar.
			var tuju: float = float(t["hadap"]) + (clampf(beda, -1.5, 1.5) if ke.length() < 7.0 else 0.0)
			p.rangka.rotation.y = lerp_angle(p.rangka.rotation.y, tuju, 1.0 - exp(-dt * 3.0))
			(p.rangka.bagian["sepatu"] as Node3D).visible = false
			_gambar_juru_bendera(p, babak == BICARA and _bicara.get("id", "") == id, 0.0, dt)
		"pasien_luar":
			# Tangannya terulur sejak pemain kelihatan di gerbang.
			var digenggam: bool = _akhir_siap and _dunia_arena().akhir == "saksi"
			Pasien.tutup_jari(p.rangka.bagian, digenggam and _luar_t > 2.0)
			p.tokoh_diam("genggam" if digenggam else "tawar", 0.5 + 0.5 * sin(_t * 0.8), dt, 3.0 if digenggam else 8.0)
			p.rangka.rotation.y = lerp_angle(p.rangka.rotation.y, float(t["hadap"]) + (0.0 if digenggam else clampf(beda, -0.9, 0.9)), 1.0 - exp(-dt * 3.0))
		_:
			super._gambar_tokoh(id, dt)


## Menempatkan pemain untuk pemandangan penutupnya, selagi layarnya gelap.
func _siapkan_akhir() -> void:
	_akhir_siap = true
	match _dunia_arena().akhir:
		"saksi":
			var t: Dictionary = _tokoh["pasien_luar"][1]
			var h: float = t["hadap"]
			arena.pemain.taruh((t["letak"] as Vector3) + Vector3(-sin(h), 0, -cos(h)) * 1.02, h + PI)
		"pinjaman":
			arena.pemain.taruh(Vector3(4.34, LANTAI2, 60.2), -PI * 0.5)


## Pemandangan untuk halaman penutup yang sedang dibaca. Kalimat tentang Pasien Kedua Belas
## punya pemandangan sendiri, jadi tidak ikut dihitung. Di layar tamat yang terakhir tetap dipakai.
func _layar_penutup() -> Array:
	if babak == TAMAT or _bicara.is_empty():
		return _layar_akhir
	var a: ArenaDunia = _dunia_arena()
	var kata: Array = _bicara["kata"]
	var ikut: int = kata.find(Kata.AKHIR_SAKSI)
	_berdua = a.akhir == "saksi" or (ikut >= 0 and _halaman >= ikut)
	if _halaman == ikut:
		_layar_akhir = LAYAR_BERDUA
	else:
		var daftar: Array = LAYAR_TUTUP[a.akhir]
		_layar_akhir = daftar[mini(_halaman - (1 if ikut >= 0 and _halaman > ikut else 0), daftar.size() - 1)]
	return _layar_akhir


## Di sebagian halaman penutup pemainnya berjalan pergi, pelan, sampai hilang di lorong.
func _jalankan_akhir() -> void:
	if _layar_akhir.size() > 4:
		var z: float = float(_layar_akhir[4]) + _luar_t * LAJU_PULANG
		arena.pemain.taruh(Vector3(lerpf(1.95, 2.0, smoothstep(70.0, 84.0, z)), LANTAI2, z), PI)


func _gambar_akhir() -> void:
	var pr: PeragaDunia = peraga
	if _layar_akhir.size() < 5:
		pr.sikap_akhir(_dunia_arena().akhir, _luar_t if _halaman == 0 else 9.0)
		return
	var jauh: float = _luar_t * LAJU_PULANG
	var di: Vector3 = arena.pemain.letak
	pr.jalan_akhir(jauh)
	pr.rangka.visible = di.z < LORONG_HABIS
	if not _berdua:
		return
	var p: Peraga = _tokoh["pasien_luar"][0]
	p.rangka.position = di + Vector3(0.86, 0, -0.16)
	p.rangka.rotation.y = PI
	p.rangka.visible = di.z < LORONG_HABIS
	p.rangka.pasang(p.tokoh.gerak("jalan", fposmod(jauh / 0.76 + 0.3, 1.0), _t))


## Si Bengkak yang sekarat membesar sampai meledak, dan denyutnya makin cepat.
func _gambar_bengkak() -> void:
	for e: Musuh in _tampil_musuh:
		if e.jenis != "bengkak" or not e.get("membesar") or e.state != Musuh.SIAP:
			continue
		var u: float = clampf(float(e.umur) / 96.0, 0.0, 1.0)
		var dada: Node3D = _peraga_musuh(e).rangka.bagian["dada"]
		dada.basis = dada.basis.orthonormalized() * Basis.from_scale(Vector3.ONE * (1.04 + 0.3 * u * u + 0.05 * sin(u * u * 60.0)))
		_peraga_musuh(e).rangka.bahan.set_shader_parameter("putih", 0.3 * u * (0.5 + 0.5 * sin(u * u * 60.0)))


func _tampak(e: Musuh) -> bool:
	var jauh: float = e.letak.distance_to(arena.pemain.letak)
	if jauh >= JAUH:
		return false
	# Kamera yang terdesak sampai ke dalam badan musuh tidak melihat apa-apa selain dagingnya.
	var ke: Vector3 = kamera.position - e.letak
	if Vector2(ke.x, ke.z).length() < e.jari + 0.28 and ke.y > -0.2 and ke.y < e.tinggi + 0.4:
		return false
	if jauh > SELALU and e.state != Musuh.SERANG and not _dalam_pandangan(e.letak):
		return false
	return (panggung as Dunia).tampak(DenahDunia.ruang(e.letak))


## Kira-kira masuk layar atau tidak, dengan kelonggaran untuk badan, bayangan, dan kamera
## yang sedang berputar.
func _dalam_pandangan(p: Vector3) -> bool:
	if kamera.transform != _kamera_kini:
		_kamera_kini = kamera.transform
		_kamera_balik = _kamera_kini.affine_inverse()
	var di: Vector3 = _kamera_balik * (p + Vector3(0, 1, 0))
	if di.z > 3.0:
		return false
	return absf(di.x) < maxf(0.0, -di.z) * tan(deg_to_rad(kamera.fov) * 0.5) * 16.0 / 9.0 * 1.15 + 4.0


## Cakram lantai diisi ulang di sini, sesudah dikosongkan oleh putaran dasar.
func _gambar_bahaya(frak: float, dt: float) -> void:
	super._gambar_bahaya(frak, dt)
	_gambar_barang()
	_gambar_bilah(frak)
	_gambar_kait()


## Yang bekerja di kejauhan digerakkan selang satu gambar, bergantian separuh-separuh.
func _irama(e: Musuh) -> float:
	if not e.tidur or e.letak.distance_squared_to(arena.pemain.letak) < SELANG * SELANG:
		return 1.0
	return 2.0 if (_gambar_ke % 2 == 0) == (e.sisi > 0.0) else 0.0


## Memulai atau menghentikan gerak lambat. Satu tick tetap seperenam puluh detik permainan; yang
## berubah hanya berapa tick yang dijalankan tiap detik. Tes dan alat foto memanggil tick sendiri,
## jadi di sana tidak ada yang melambat.
func _atur_waktu(sisa: float) -> void:
	_lambat = 0.0 if manual else maxf(0.0, sisa)
	if not manual:
		Engine.physics_ticks_per_second = roundi(60.0 * _laju_waktu())


func _laju_waktu() -> float:
	return lerpf(1.0, LAMBAT[1], smoothstep(0.0, LAMBAT[2], _lambat))


func gambar(dt: float, frak: float) -> void:
	if _lambat > 0.0:
		_atur_waktu(_lambat - dt)
		dt *= _laju_waktu()
	_gambar_ke += 1
	_jalankan_akhir()
	var lutut: Musuh = _dunia_arena()._yang_berlutut()
	(peraga as PeragaDunia).tatap = lutut.letak + Vector3(0, 0.95, 0) if lutut != null else Vector3.INF
	super.gambar(dt, frak)
	_gambar_bengkak()
	_gambar_kerja()
	_gambar_kejadian(dt, frak)
	_gambar_surat(dt)
	if _pagar != null:
		_pagar.position.y += _pagar_y
	if papan.gelap < 1.0:
		(panggung as Dunia).lihat(arena.pemain.letak, DenahDunia.ruang(arena.pemain.letak), _buka, kamera.position, dt)
	for id: String in _tokoh:
		(_tokoh[id][0] as Peraga).rangka.visible = _dunia_arena().berlaku(str(_tokoh[id][1].get("syarat", ""))) and (panggung as Dunia).tampak(DenahDunia.ruang(_tokoh[id][1]["letak"])) and (_tokoh[id][1]["letak"] as Vector3).distance_to(kamera.position) < JAUH
	if _akhir_siap:
		_gambar_akhir()
	_antre_t = maxf(0.0, _antre_t - dt)
	if _antre_t <= 0.0 and not _kabar_antre.is_empty() and babak == MAIN and papan.gelap < 0.6:
		var k: Array = _kabar_antre.pop_front()
		papan.umumkan(k[0], k[1], k[2])
		_antre_t = float(k[1]) * 0.8


## Daging Lo yang lewat, para pasien, papan hitung, dan meja yang diputar.
func _gambar_kejadian(dt: float, frak: float) -> void:
	if _bayang == null:
		return
	var a: ArenaDunia = _dunia_arena()
	var d: Dunia = panggung
	_bayang.gambar(a, a.tulang_hilang, dt, frak)
	_pasien.gambar(a, d.tampak("halaman"), kamera.position, _dalam_pandangan, dt)
	_garis.visible = d.tampak("mayat")
	d.fajar(clampf(float(a.epilog) / FAJAR, 0.0, 1.0))
	var tuju: float = float(a.putaran) * TAU / 3.0
	if _meja != tuju:
		_meja = move_toward(_meja, tuju, dt * 1.3)
		d.putar("meja_atas", MEJA_PUTAR, _meja)


## Pemandangan di balik tulisan diambil dari dunianya sendiri.
func _gambar_luar(dt: float) -> void:
	var isi: Array = []
	if papan.gelap >= 1.0:
		if babak == PEMBUKA:
			isi = LAYAR_BUKA[mini(_halaman, LAYAR_BUKA.size() - 1)]
		elif babak == PENUTUP or babak == TAMAT:
			if not _akhir_siap:
				_siapkan_akhir()
			isi = _layar_penutup()
	if isi.is_empty():
		papan.luar = 0.0
		_luar_nama = ""
		return
	var nama: String = str(isi[1])
	if nama != _luar_nama:
		_luar_nama = nama
		_luar_t = 0.0
		papan.luar = 0.0
		(panggung as Dunia).segera()
	_luar_t += dt
	papan.luar = minf(1.0, papan.luar + dt)
	var mata: Vector3 = (isi[1] as Vector3) + (isi[3] as Vector3) * _luar_t * 0.35
	kamera.transform = Transform3D(Basis.looking_at((isi[2] as Vector3) - mata), mata)
	kamera.fov = 52.0
	(panggung as Dunia).lihat(mata, isi[0], _buka, mata, dt)
