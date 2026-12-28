extends "res://tests/suite.gd"
## Simpanan perjalanan dunia terbuka: berkasnya tahan rusak, semua yang dikumpulkan pemain ikut
## tersimpan, dan adegannya diteruskan dari pintu terakhir. Berkasnya selalu di folder tes,
## tidak pernah di folder simpanan pemain.

const Simpanan := preload("res://versi/3d-kota-bedah/scripts/dunia/simpanan.gd")
const Utama := preload("res://versi/3d-kota-bedah/scripts/dunia/dunia_utama.gd")
const Dunia := preload("res://versi/3d-kota-bedah/scripts/dunia/arena_dunia.gd")
const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const PemainDunia := preload("res://versi/3d-kota-bedah/scripts/dunia/pemain_dunia.gd")
const Musuh := preload("res://versi/3d-kota-bedah/scripts/sim/musuh.gd")
const Pad3 := preload("res://versi/3d-kota-bedah/scripts/sim/pad.gd")

## Keadaan arena yang memang tidak disimpan: monster kembali ke tempatnya, dan sisanya dihitung
## ulang dari denahnya. Yang baru di arena_dunia.gd harus masuk rekam() atau daftar ini.
const TIDAK_DISIMPAN: Array[String] = [
	"wilayah", "rumah", "_letak_pintu", "bilah", "pemungut", "daging", "_ubah", "_beban", "ruang_kini", "daerah_kini",
	"_wilayah_kini", "_sejak_serang"]


func _jalan(a: Dunia, pad: Pad3, n: int) -> void:
	for _i: int in n:
		a.tick(pad)
		pad.lepas_tekanan()


func _tulis(nama: String, isi: String) -> void:
	var f: FileAccess = FileAccess.open(nama, FileAccess.WRITE)
	f.store_string(isi)
	f.close()


## Lewat teks JSON, seperti yang benar-benar terjadi di berkasnya.
func _lewat_json(isi: Dictionary) -> Dictionary:
	return JSON.parse_string(JSON.stringify(isi))


## Perjalanan yang sudah jauh: pedang, empat kunci, tiga surat, satu cangkokan, satu tulang yang
## dibawa daging, dan pintu lab sebagai titik bangunnya.
func _perjalanan() -> Dunia:
	var a: Dunia = Dunia.new()
	a.acak.seed = 5
	var p: PemainDunia = a.pemain
	p.pedang = true
	p.hitung()
	for id: String in ["mayat", "lab", "depan", "gerbang"]:
		a.kunci[id] = true
		for j: Dictionary in a.jatuh.duplicate():
			if j["apa"] == "kunci" and j["id"] == id:
				a.jatuh.erase(j)
	for id: String in ["bahan", "lab", "depan", "aula"]:
		a.buka_pintu(id)
	for id: String in Denah.SURAT:
		a.beri_surat(id)
	a.laci = 4
	a.cincin.assign(Denah.CINCIN_BENAR)
	a.peti_buka = true
	a.putaran = Dunia.PUTARAN
	a.bebas = true
	a.baju = true
	a.berbaju = true
	a.lonceng = true
	a.tahu["segel"] = true
	a.bos_kalah["aula"] = true
	a.bos_kalah["tulang"] = true
	a.riwayat_mati.append({"ruang": "Lab", "oleh": "Kuli Lentera"})
	for j: Dictionary in a.jatuh.duplicate():
		if j["apa"] == "balsam" and a.balsam < 2:
			a.kerjakan({"apa": "balsam", "id": "balsam", "letak": j["letak"], "benda": j})
	# Melewati pintu lab dengan kaki sendiri, jadi titik bangunnya pindah ke sana.
	var d: Dictionary = Denah.pintu("lab")
	var pusat: Vector2 = d["pusat"]
	var pad: Pad3 = Pad3.new()
	var lurus: Vector2 = Vector2(0, -1) if d["sumbu"] == "x" else Vector2(-1, 0)
	a.pemain.taruh(Vector3(pusat.x - lurus.x * 1.2, d["y"], pusat.y - lurus.y * 1.2), 0.0)
	pad.gerak = lurus
	_jalan(a, pad, 30)
	p.pasang("kaki_kulit")
	p.pasang("lengan_kait")
	a.tulang_hilang.assign(["kaki"])
	a.jatuh.append({"apa": "cangkok", "id": "asli_lengan", "letak": p.letak + Vector3(0.6, 0, 0), "biar": true})
	a.hancur_semua = 7
	return a


# --- Berkasnya ---------------------------------------------------------------------------------

func test_berkas_tahan_rusak() -> bool:
	Simpanan.folder = sandbox
	check(not Simpanan.ada(), "mula-mula tidak ada simpanan, dan foldernya pun belum ada")
	check(Simpanan.tulis({"arena": {"laci": 1}, "ringkas": "satu"}), "yang pertama tertulis")
	equal(Simpanan.baca().get("ringkas", ""), "satu", "dan bisa dibaca lagi")
	check(Simpanan.tulis({"arena": {"laci": 2}, "ringkas": "dua"}), "yang kedua tertulis")
	equal(Simpanan._isi(Simpanan.jalur(".lama")).get("ringkas", ""), "satu", "yang pertama jadi cadangan")
	for rusak: String in ["", "{\"versi\": 1, \"arena\": {\"laci\"", "[1, 2]", "{\"versi\": 1}", "{\"versi\": 99, \"arena\": {}}", "{\"versi\": \"1\", \"arena\": {}}"]:
		_tulis(Simpanan.jalur(), rusak)
		equal(Simpanan.baca().get("ringkas", ""), "satu", "berkas rusak memakai cadangan: %s" % rusak)
	check(Simpanan.tulis({"arena": {"laci": 3}, "ringkas": "tiga"}), "menulis di atas yang rusak")
	equal(Simpanan.baca().get("ringkas", ""), "tiga", "yang baru dipakai")
	equal(Simpanan._isi(Simpanan.jalur(".lama")).get("ringkas", ""), "satu", "cadangan sehat tidak tertimpa berkas rusak")
	check(FileAccess.file_exists(Simpanan.jalur(".rusak")), "yang rusak disisihkan, bukan dihapus")
	# Listrik mati di tengah menulis: berkas sementaranya tertinggal separuh.
	_tulis(Simpanan.jalur(".baru"), "{\"versi\": 1, \"are")
	equal(Simpanan.baca().get("ringkas", ""), "tiga", "sisa tulisan separuh tidak dibaca")
	check(Simpanan.tulis({"arena": {"laci": 4}, "ringkas": "empat"}), "dan tidak menghalangi yang berikutnya")
	# Listrik mati di antara dua penggantian nama: yang utama tidak ada, cadangannya ada.
	DirAccess.remove_absolute(Simpanan.jalur())
	equal(Simpanan.baca().get("ringkas", ""), "tiga", "tanpa berkas utama, cadangannya yang dibuka")
	Simpanan.sisihkan()
	equal(Simpanan._isi(Simpanan.jalur(".sebelumnya")).get("ringkas", ""), "tiga", "perjalanan baru menyalin yang lama dulu")
	for nama: String in DirAccess.get_files_at(sandbox):
		check(nama.begins_with(Simpanan.NAMA + "."), "%s hanya menyentuh berkasnya sendiri" % nama)
	Simpanan.folder = "user://"
	return true


# --- Isinya ------------------------------------------------------------------------------------

## Disimpan, dibuka di arena baru, lalu disimpan lagi: isinya harus sama persis.
func test_semua_ikut_tersimpan() -> bool:
	var a: Dunia = _perjalanan()
	equal(a.pintu_terakhir, "lab", "titik bangunnya di pintu lab")
	var isi: Dictionary = _lewat_json(a.rekam())
	var b: Dunia = Dunia.new()
	b.pulihkan(isi)
	var lagi: Dictionary = _lewat_json(b.rekam())
	for nama: String in isi:
		equal(JSON.stringify(lagi.get(nama)), JSON.stringify(isi[nama]), "%s tetap" % nama)
	var p: PemainDunia = b.pemain
	check(p.pedang and p.bersenjata, "pedangnya ikut")
	equal(p.cangkok, {"kaki": "kaki_kulit", "lengan": "lengan_kait"}, "cangkokannya ikut")
	check(p.hidup == p.nyawa and p.nyawa_tetap == 2 * Dunia.BALSAM_NYAWA, "bangun sehat dengan tambahan dari dua botol")
	check(p.letak.is_equal_approx(a.titik_bangun), "bangun di pintu terakhir")
	for id: String in ["bahan", "lab", "depan", "aula"]:
		check(b.pintu[id]["buka"] and b.pintu[id]["balok"] == null, "%s tetap terbuka" % id)
	check(not b.pintu["gerbang"]["buka"] and b.pintu["gerbang"]["balok"] != null, "gerbangnya tetap tertutup")
	check(b.medan.halang(Denah.pintu("lab")["pusat"], 0.2, Denah.TENGAH + 0.3, Denah.TENGAH + 1.6) == null, "pintu yang terbuka benar-benar bisa dilewati")
	check(b.wilayah["aula"]["beres"] and b.wilayah["tulang"]["beres"] and b._anggota("tulang").is_empty(), "bos yang jatuh tidak kembali")
	check(b._anggota("belajar").is_empty() and not b._anggota("jemuran").is_empty(), "yang sudah pergi tetap pergi, yang lain masih bekerja")
	check(b.musuh.all(func(e: Musuh) -> bool: return e.tidur), "tidak ada yang langsung tahu")
	check(b.menunggu_di_gerbang(), "dagingnya menunggu di gerbang")
	var datang: int = b.kejadian.filter(func(k: Dictionary) -> bool: return k["jenis"] == "datang").size()
	equal(datang, b.musuh.size(), "gambarnya diberi tahu tiap monster sekali")
	_jalan(b, Pad3.new(), 300)
	check(b.jatuh.any(func(j: Dictionary) -> bool: return j["id"] == "asli_lengan") and b.tulang_hilang == (["kaki"] as Array[String]), "tulangnya masih di dekat kaki, tidak langsung dibawa pergi")
	return true


## Tulang asli yang tergeletak jauh dari pintu terakhir ikut dibawa ke sana. Kalau tidak, daging
## mengambilnya begitu permainannya dibuka lagi.
func test_tulang_jauh_ikut_ke_pintu() -> bool:
	var a: Dunia = _perjalanan()
	for j: Dictionary in a.jatuh:
		if j["id"] == "asli_lengan":
			j["letak"] = a.titik_bangun + Vector3(-Dunia.DITINGGAL - 4.0, 0, 0)
	var b: Dunia = Dunia.new()
	b.pulihkan(_lewat_json(a.rekam()))
	var dekat: bool = false
	for j: Dictionary in b.jatuh:
		if j["id"] == "asli_lengan":
			dekat = (j["letak"] as Vector3).distance_to(b.pemain.letak) < 2.5
	check(dekat, "tulangnya ada di dekat pemain")
	_jalan(b, Pad3.new(), 400)
	check(not b.tulang_hilang.has("lengan"), "dan daging tidak sempat mengambilnya")
	return true


## Mati lalu keluar: yang tersimpan sama dengan bangun lagi, tanpa cangkokan.
func test_mati_lalu_keluar() -> bool:
	var a: Dunia = _perjalanan()
	a.pemain.kebal = 0
	a.pemain.terima(999, a.pemain.datar() + Vector2(1, 0), 1.0, a)
	check(a.pemain.mati(), "pemainnya mati")
	var b: Dunia = Dunia.new()
	b.pulihkan(_lewat_json(a.rekam()))
	check((b.pemain as PemainDunia).cangkok.is_empty() and not b.jatuh.any(func(j: Dictionary) -> bool: return j["apa"] == "cangkok"), "keluar dari permainan bukan jalan pintas menyelamatkan cangkokan")
	check((b.pemain as PemainDunia).pedang and b.surat.size() == 3 and b.pemain.hidup == b.pemain.nyawa, "yang lain tetap, seperti bangun biasa")
	equal(b.riwayat_mati.size(), a.riwayat_mati.size(), "kematiannya tetap dicatat")
	return true


## Keadaan baru di arena yang lupa ditulis ke simpanan ketahuan di sini, bukan oleh pemain.
func test_tidak_ada_yang_terlupa() -> bool:
	var a: Dunia = Dunia.new()
	var dasar: Array[String] = []
	for v: Dictionary in (a.get_script() as GDScript).get_base_script().get_script_property_list():
		dasar.append(str(v["name"]))
	var isi: Dictionary = a.rekam()
	# Namanya di berkas berbeda untuk dua ini.
	var lain: Dictionary = {"titik_bangun": "bangun", "arah_bangun": "bangun", "tulang_hilang": "badan"}
	var n: int = 0
	for v: Dictionary in (a.get_script() as GDScript).get_script_property_list():
		var nama: String = str(v["name"])
		if int(v["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE == 0 or dasar.has(nama):
			continue
		n += 1
		check(isi.has(str(lain.get(nama, nama))) != TIDAK_DISIMPAN.has(nama), "%s harus disimpan, atau dicatat memang tidak perlu" % nama)
	check(n > 30, "keadaan arenanya terbaca (%d)" % n)
	return true


## Yang sudah tamat diteruskan dari malam sebelum gerbangnya terbuka. Yang keluar di tengah
## epilog diteruskan di epilognya.
func test_sesudah_gerbang() -> bool:
	for tamat: bool in [true, false]:
		var a: Dunia = _perjalanan()
		var pad: Pad3 = Pad3.new()
		a.pemain.taruh(Vector3(2.0, Denah.TENGAH, 38.0), PI)
		_jalan(a, pad, 3)
		check(not a.sebelum_gerbang.is_empty(), "badannya direkam sebelum dagingnya menoleh")
		(a._anggota("gerbang")[0] as Musuh).terima(99999, 0, Vector2.ZERO, 0.0, a)
		a._yang_berlutut()
		a.surat.erase("putusan")
		var d: Musuh = a._anggota("gerbang")[0]
		d.set("ingat", false)
		d.terima(99999, 0, Vector2.ZERO, 0.0, a)
		_jalan(a, pad, Dunia.HENING + 5)
		a.surat["putusan"] = true
		check(a.epilog > Dunia.HENING, "epilognya sudah jalan")
		a.buka_pintu("gerbang")
		if tamat:
			a._akhiri("pinjaman")
		var b: Dunia = Dunia.new()
		b.pulihkan(_lewat_json(a.rekam()))
		equal(b.epilog < 0, tamat, "epilog sesudah dibuka lagi, tamat %s" % tamat)
		check(not b.tamat and b.akhir == "", "ceritanya bisa ditamatkan lagi")
		equal(b.pintu["gerbang"]["buka"], not tamat, "gerbangnya")
		equal(b.menunggu_di_gerbang(), tamat, "dagingnya menunggu lagi hanya kalau sudah tamat")
		equal(b.jatuh.any(func(j: Dictionary) -> bool: return j["apa"] == "sisa"), not tamat, "sisa dagingnya")
		if tamat:
			equal((b.pemain as PemainDunia).cangkok, {"kaki": "kaki_kulit", "lengan": "lengan_kait"}, "dengan badan yang ia bawa ke gerbang")
	return true


# --- Adegannya ---------------------------------------------------------------------------------

func _maju(g: Utama, pad: Pad3, n: int) -> void:
	for _i: int in n:
		g.langkah(pad)
		g.gambar(1.0 / 60.0, 1.0)
		pad.lepas_tekanan()


## Dari berkas sampai ke layar: tanpa pembuka, di pintu terakhir, lalu menyimpan lagi sendiri.
func test_adegan_diteruskan() -> bool:
	Simpanan.folder = sandbox + "adegan/"
	var a: Dunia = _perjalanan()
	check(Simpanan.tulis({"arena": a.rekam(), "pernah": ["pasien", "juru_bendera"], "mati_ke": 1, "detik": 900.0, "ringkas": "Lab"}), "simpanannya siap")
	var g: Utama = (load("res://versi/3d-kota-bedah/scenes/dunia_bedah.tscn") as PackedScene).instantiate()
	g.manual = true
	g.catat_manual = true
	g.lanjut = true
	tree.root.add_child(g)
	var pad: Pad3 = Pad3.new()
	equal(g.babak, Utama.MAIN, "langsung main, tanpa pembuka")
	check(g.papan.halaman.is_empty() and g.punya_pedang, "tanpa tulisan, dengan pedang")
	var p: PemainDunia = g.arena.pemain
	check(p.letak.is_equal_approx(a.titik_bangun), "berdiri di pintu terakhir")
	check(g._buka.has("lab") and not g._buka.has("gerbang"), "gambar pintunya ikut terbuka")
	check(g._pernah.has("pasien") and g.mati_ke == 1, "yang pernah dibicarakan diingat")
	equal(g.papan.tujuan, g._tujuan(), "tujuannya langsung benar")
	_maju(g, pad, 30)
	equal((g.peraga.rangka as Node3D).position.snapped(Vector3.ONE * 0.01), p.letak.snapped(Vector3.ONE * 0.01), "kesatrianya digambar di sana")
	check(g._barang.size() == g._dunia_arena().jatuh.size(), "yang tergeletak digambar semua")
	# Melewati pintu depan menyimpan lagi, dan tandanya muncul.
	var d: Dictionary = Denah.pintu("depan")
	var pusat: Vector2 = d["pusat"]
	var lurus: Vector2 = Vector2(0, 1) if d["sumbu"] == "x" else Vector2(1, 0)
	p.taruh(Vector3(pusat.x - lurus.x * 1.2, d["y"], pusat.y - lurus.y * 1.2), 0.0)
	pad.gerak = lurus
	var jam: int = Time.get_ticks_usec()
	_maju(g, pad, 30)
	pad.gerak = Vector2.ZERO
	var isi: Dictionary = Simpanan.baca()
	equal((isi["arena"] as Dictionary)["pintu_terakhir"], "depan", "pintu yang baru dilewati tersimpan")
	check(float(isi["detik"]) > 900.0 and g.papan.tanda_pintu > 0.0 and g.papan.tanda_tulisan.contains("tersimpan"), "tandanya terlihat")
	jam = Time.get_ticks_usec()
	for _i: int in 10:
		g._catat_perjalanan("")
	jam = (Time.get_ticks_usec() - jam) / 10
	check(jam < 60000, "menyimpan tidak menahan permainannya (%.1f ms)" % (float(jam) / 1000.0))
	print("        sekali menyimpan %.2f ms, %d huruf" % [float(jam) / 1000.0, FileAccess.get_file_as_string(Simpanan.jalur()).length()])
	# Mati lalu bangun: berkasnya mengikuti badan yang baru.
	p.kebal = 0
	p.terima(999, p.datar() + Vector2(1, 0), 1.0, g.arena)
	g._olah()
	_maju(g, pad, 60)
	g.pakai = true
	_maju(g, pad, 100)
	check(not g.arena.pemain.mati() and (Simpanan.baca()["arena"]["badan"]["cangkok"] as Dictionary).is_empty(), "sesudah mati, cangkokannya hilang juga dari berkas")
	# Keluar kapan saja menyimpan keadaan terakhir.
	(g.arena.pemain as PemainDunia).pasang("rahang_lonceng")
	g.free()
	equal(Simpanan.baca()["arena"]["badan"]["cangkok"], {"rahang": "rahang_lonceng"}, "keluar dari permainan ikut menyimpan")
	equal(Engine.physics_ticks_per_second, 60, "laju waktunya biasa lagi")
	Simpanan.folder = "user://"
	return true
