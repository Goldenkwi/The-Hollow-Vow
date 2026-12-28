extends "res://tests/suite.gd"
## Alur dunia terbuka: tiga surat keberatan membuka Aula dalam urutan apa pun, sekolahnya
## berhenti sesudah Kepala Ahli Bedah jatuh, lonceng memanggil kota, dan ceritanya baru tamat
## sesudah pemain sendiri memilih akhirnya. Denah dan monsternya diuji di test_dunia.gd.

const Dunia := preload("res://versi/3d-kota-bedah/scripts/dunia/arena_dunia.gd")
const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const Kata := preload("res://versi/3d-kota-bedah/scripts/dunia/kata.gd")
const Cangkok := preload("res://versi/3d-kota-bedah/scripts/dunia/cangkok.gd")
const PemainDunia := preload("res://versi/3d-kota-bedah/scripts/dunia/pemain_dunia.gd")
const Musuh := preload("res://versi/3d-kota-bedah/scripts/sim/musuh.gd")
const Pad3 := preload("res://versi/3d-kota-bedah/scripts/sim/pad.gd")
const Daging := preload("res://versi/3d-kota-bedah/scripts/sim/daging.gd")
const JuruSusun := preload("res://versi/3d-kota-bedah/scripts/sim/juru_susun.gd")
const Kepala := preload("res://versi/3d-kota-bedah/scripts/sim/kepala_ahli.gd")
const Kamera := preload("res://versi/3d-kota-bedah/scripts/view/kamera.gd")


## Dunia lengkap, pemain sudah berpedang.
func _dunia() -> Dunia:
	var a: Dunia = Dunia.new()
	a.acak.seed = 5
	(a.pemain as PemainDunia).pedang = true
	(a.pemain as PemainDunia).hitung()
	a.kejadian.clear()
	return a


func _jalan(a: Dunia, pad: Pad3, n: int) -> void:
	for _i: int in n:
		a.tick(pad)
		pad.lepas_tekanan()


func _ada(a: Dunia, jenis: String) -> bool:
	return a.kejadian.any(func(k: Dictionary) -> bool: return k["jenis"] == jenis)


func _benda(id: String) -> Dictionary:
	for b: Dictionary in Denah.BENDA + Denah.TOKOH:
		if b["id"] == id:
			return b
	return {}


## Berdiri di samping sebuah benda, sejauh d, lalu mengerjakan yang ditawarkan di sana.
func _datangi(a: Dunia, id: String, d: Vector2) -> String:
	var di: Vector3 = _benda(id)["letak"]
	var p: Vector2 = Vector2(di.x, di.z) + d
	a.pemain.taruh(Vector3(p.x, a.medan.lantai(p, 0.2, di.y), p.y), 0.0)
	var s: Dictionary = a.sasaran()
	equal(s.get("id", ""), id, "%s ditawarkan" % id)
	return a.kerjakan(s)


func _depan_pintu(a: Dunia, id: String, sisi: Vector2) -> Dictionary:
	var p: Dictionary = Denah.pintu(id)
	var di: Vector2 = (p["pusat"] as Vector2) + sisi * 1.1
	a.pemain.taruh(Vector3(di.x, p["y"], di.y), 0.0)
	return a.sasaran()


# --- Babak dua: lemari peraga ------------------------------------------------------------------

func test_lemari_peraga() -> bool:
	var a: Dunia = _dunia()
	var guru: Musuh = a._anggota("pembelajaran")[0]
	var k: Vector3 = Denah.KUNCI["lab"]["letak"]
	a.pemain.taruh(Vector3(k.x - 0.9, Denah.TENGAH, k.z), 0.0)
	check(a.sasaran().get("id", "") != "lab", "kuncinya masih di balik kaca")
	equal(_datangi(a, "laci_lengan", Vector2(-0.6, 0)), "laci", "lengan dulu")
	equal(_datangi(a, "laci_rusuk", Vector2(-0.6, 0)), "laci_salah", "lalu bukan rusuk")
	check(a.laci == 0 and not guru.tidur, "semuanya menutup dan gurunya menoleh")
	guru.terima(99999, 0, Vector2.ZERO, 0.0, a)
	_jalan(a, Pad3.new(), 3)
	for id: String in ["laci_lengan", "laci_kaki", "laci_rusuk", "laci_rahang"]:
		equal(_datangi(a, id, Vector2(-0.6, 0)), "laci", id)
	a.pemain.taruh(Vector3(k.x - 0.9, Denah.TENGAH, k.z), 0.0)
	equal(a.kerjakan(a.sasaran()), "ambil", "kacanya terangkat, kuncinya bisa diambil")
	check(a.kunci.has("lab"), "kunci lab di tangan")
	return true


## Urutannya benar-benar tertulis di papan gambar.
func test_petunjuk_cukup() -> bool:
	var papan: String = " ".join(Kata.BENDA["papan_gambar"]).to_lower()
	var lalu: int = -1
	for bagian: String in ["lengan", "kaki", "rusuk", "rahang"]:
		var di: int = papan.find(bagian)
		check(di > lalu, "%s sesudah yang sebelumnya" % bagian)
		equal(int(_benda("laci_" + bagian)["ke"]), ["lengan", "kaki", "rusuk", "rahang"].find(bagian), "urutan laci %s" % bagian)
		lalu = di
	for i: int in 3:
		var kata: String = Kata.CINCIN[i][Denah.CINCIN_BENAR[i]]
		check((Kata.BENDA[["gantungan", "kereta", "patung_terakhir"][i]] as Array).any(func(b: String) -> bool: return b.contains(kata)), "potongan \"%s\" ada di halaman" % kata)
		equal((Kata.CINCIN[i] as Array).size(), Denah.CINCIN_BANYAK, "pilihan cincin %d" % i)
	for id: String in Denah.SURAT:
		check(Kata.SURAT.has(id), "%s ada isinya" % id)
	return true


# --- Babak tiga: tiga surat --------------------------------------------------------------------------

## Dua surat mana pun cukup, satu tidak.
func test_dua_dari_tiga() -> bool:
	for pasang: Array in [["kesaksian", "kuitansi"], ["putusan", "kesaksian"], ["kuitansi", "putusan"]]:
		var a: Dunia = _dunia()
		equal(a.kerjakan(_depan_pintu(a, "aula", Vector2(1, 0))), "segel", "tanpa surat, segelnya dibaca")
		check(a.tahu.has("segel"), "pemain jadi tahu aturannya")
		a.beri_surat(pasang[0])
		a.beri_surat(pasang[0])
		equal(a.surat.size(), 1, "surat yang sama tidak dihitung dua kali")
		check(a.berlaku("!surat:2") and a.berlaku("surat:1"), "satu segel patah")
		equal(a.kerjakan(_depan_pintu(a, "aula", Vector2(1, 0))), "segel", "satu surat belum cukup")
		a.beri_surat(pasang[1])
		equal(a.kerjakan(_depan_pintu(a, "aula", Vector2(1, 0))), "buka", "%s membuka Aula" % str(pasang))
		a.pemain.terima(999, a.pemain.datar() + Vector2(1, 0), 1.0, a)
		a.gantung_lagi()
		equal(a.surat.size(), 2, "suratnya tidak hilang saat mati")
	return true


## Hanya satu dari 27 susunan yang membuka petinya, dan semuanya bisa dicapai dengan memutar.
func test_peti_bukti() -> bool:
	var a: Dunia = _dunia()
	var n: int = 0
	for i: int in 3:
		for j: int in 3:
			for k: int in 3:
				a.cincin.assign([i, j, k])
				a.cincin[2] = (k + 2) % 3
				a.peti_buka = false
				if a._putar_cincin(2, Vector3.ZERO) == "peti":
					n += 1
					equal([i, j, k], Array(Denah.CINCIN_BENAR), "susunan yang benar")
	equal(n, 1, "hanya satu susunan yang benar")
	a = _dunia()
	for i: int in 3:
		while a.cincin[i] != Denah.CINCIN_BENAR[i]:
			_datangi(a, "cincin_%d" % (i + 1), Vector2(0, -0.5))
	check(a.peti_buka and _ada(a, "peti"), "petinya terbuka")
	a.pemain.taruh(Vector3(-15.4, Denah.ATAS, -3.4), PI)
	equal(a.kerjakan(a.sasaran()), "surat", "Surat Putusan ada di dalamnya")
	check(a.surat.has("putusan"), "dan sampai di tangan pemain")
	return true


## Arsip dimasuki dengan memanjat perancah di luar, lalu pulangnya lewat pintu dari dalam.
func test_naik_perancah() -> bool:
	var a: Dunia = _dunia()
	var pad: Pad3 = Pad3.new()
	pad.lompat_tahan = true
	a.pemain.taruh(Vector3(-8.6, Denah.TENGAH, -12.2), 0.0)
	var singgah: Array = [[Vector2(-10.4, -12.2), Denah.TENGAH + 1.8], [Vector2(-12.0, -12.2), Denah.TENGAH + 3.6], [Vector2(-11.4, -9.6), Denah.ATAS]]
	for s: Array in singgah:
		var batas: int = 240
		while batas > 0 and not (a.pemain.di_lantai and absf(a.pemain.letak.y - float(s[1])) < 0.1 and a.pemain.datar().distance_to(s[0]) < 0.9):
			pad.gerak = ((s[0] as Vector2) - a.pemain.datar()).limit_length(1.0)
			pad.lompat = a.pemain.di_lantai and a.pemain.letak.y < float(s[1]) + 0.9 and a.pemain.dinding != Vector2.ZERO
			_jalan(a, pad, 1)
			batas -= 1
		check(batas > 0, "sampai di %s (kini %s)" % [str(s), str(a.pemain.letak)])
		pad.gerak = Vector2.ZERO
		_jalan(a, pad, 10)
	equal(Denah.ruang(a.pemain.letak), "arsip", "masuk lewat jendela")
	equal(a.kerjakan(_depan_pintu(a, "arsip_aula", Vector2(0, -1))), "terpaku", "ke Aula belum bisa")
	equal(a.kerjakan(_depan_pintu(a, "arsip_dosen", Vector2(-1, 0))), "buka", "palangnya dibuka dari dalam")
	a.bos_kalah["aula"] = true
	equal(a.kerjakan(_depan_pintu(a, "arsip_aula", Vector2(0, -1))), "buka", "sesudah Kepala Ahli Bedah jatuh, ke Aula juga bisa")
	return true


## Tiap kali limbung lengannya copot, lalu ia berjalan ke dinding tulang dan memasang yang lain.
func test_juru_susun() -> bool:
	var a: Dunia = _dunia()
	var pad: Pad3 = Pad3.new()
	var e: JuruSusun = a._anggota("tulang")[0]
	check(e.tidur and not e.bos and a._pagar.is_empty(), "mula-mula ia bekerja dan jalannya terbuka")
	a.pemain.taruh(Vector3(-3.1, 0.0, -14.95), 0.0)
	_jalan(a, pad, 5)
	check(e.tidur, "dari ambang pintu belum ketahuan")
	a.pemain.taruh(Vector3(-0.6, 0.0, -13.4), 0.0)
	e.bangun()
	_jalan(a, pad, 2)
	check(e.bos and _ada(a, "bos_kecil") and a._pagar.size() == 2, "lalu ia sadar dan jalannya tertutup")
	var dipakai: Array[String] = [e.lengan]
	for _i: int in 3:
		a.pemain.taruh(Vector3(-0.6, 0.0, -9.0), 0.0)
		a.pemain.kebal = 9999
		e.limbung(10, a)
		equal(e.lengan, "", "lengannya copot")
		var batas: int = 700
		while e.lengan == "" and batas > 0:
			_jalan(a, pad, 1)
			batas -= 1
		check(batas > 700 - 460, "%s terpasang dalam %d tick" % [e.lengan, 700 - batas])
		check(e.datar().distance_to(Denah.RAK_TULANG[JuruSusun.LENGAN.find(e.lengan)]) < 1.2, "di dinding tulangnya")
		dipakai.append(e.lengan)
	equal(dipakai, ["paha", "rusuk", "rahang", "paha"] as Array[String], "bergantian")
	e.terima(99999, 0, Vector2.ZERO, 0.0, a)
	_jalan(a, pad, 3)
	check(a.bos_kalah.has("tulang") and a._pagar.is_empty(), "jalannya terbuka lagi")
	check(a.jatuh.any(func(j: Dictionary) -> bool: return j["id"] == "kuitansi"), "kuitansinya jatuh")
	a.pemain.terima(999, a.pemain.datar() + Vector2(1, 0), 1.0, a)
	a.pemain.state = a.pemain.MATI
	a.gantung_lagi()
	equal(a._anggota("tulang").size(), 0, "ia tidak kembali sesudah pemain mati")
	check(a.jatuh.any(func(j: Dictionary) -> bool: return j["id"] == "kuitansi"), "dan kuitansinya tetap di sana")
	return true


## Dihabisi dari jauh sebelum sempat menutup jalan: tetap dihitung kalah.
func test_juru_susun_dari_jauh() -> bool:
	var a: Dunia = _dunia()
	var e: Musuh = a._anggota("tulang")[0]
	a.pemain.taruh(Vector3(-3.1, 0.0, -17.0), 0.0)
	e.terima(99999, 0, Vector2.ZERO, 0.0, a)
	_jalan(a, Pad3.new(), 3)
	check(a.bos_kalah.has("tulang") and a._pagar.is_empty(), "wilayahnya selesai")
	return true


# --- Babak empat: sekolahnya berhenti ------------------------------------------------------------------

func _kalahkan_kepala(a: Dunia) -> void:
	a.pemain.taruh(Vector3(3.0, Denah.ATAS, 5.0), PI * 0.5)
	_jalan(a, Pad3.new(), 3)
	(a._anggota("aula")[0] as Musuh).terima(99999, 0, Vector2.ZERO, 0.0, a)
	_jalan(a, Pad3.new(), 40)


func test_sekolah_berhenti() -> bool:
	var a: Dunia = _dunia()
	check(a._anggota("belajar").size() > 0 and a.berlaku(_benda("juru_bendera")["syarat"]), "mula-mula semuanya bekerja")
	_kalahkan_kepala(a)
	for ulang: int in 2:
		for id: String in ["belajar", "pembelajaran", "kakus"]:
			equal(a._anggota(id).size(), 0, "%s kosong" % id)
		check(a._anggota("dosen").size() > 0 and a._anggota("jemuran").size() > 0, "yang lain masih ada")
		check(not a.berlaku(_benda("juru_bendera")["syarat"]) and a.berlaku(_benda("juru_bendera_lobi")["syarat"]), "Juru Bendera naik ke lobi")
		a.pemain.terima(999, a.pemain.datar() + Vector2(1, 0), 1.0, a)
		a.pemain.state = a.pemain.MATI
		a.gantung_lagi()
	check(_ada(a, "pergi"), "gambarnya diberi tahu siapa yang pergi")
	# Dari bos pertama ke bos kedua sekarang ada yang harus dikerjakan.
	a.kunci["gerbang"] = true
	check(not a.menunggu_di_gerbang(), "dagingnya belum terlihat di gerbang")
	equal(a.kerjakan(_depan_pintu(a, "gerbang", Vector2(0, -1))), "rantai", "kuncinya ada, rantainya masih di luar")
	return true


func test_lonceng() -> bool:
	var a: Dunia = _dunia()
	var tali: Vector3 = _benda("tali_lonceng")["letak"]
	a.pemain.taruh(Vector3(tali.x, Denah.MAKAM, tali.z + 0.8), 0.0)
	equal(a.sasaran().get("id", ""), "lonceng", "sebelum Kepala Ahli Bedah jatuh, loncengnya cuma bisa dilihat")
	_kalahkan_kepala(a)
	a.kunci["gerbang"] = true
	equal(_datangi(a, "tali_lonceng", Vector2(0, 0.8)), "lonceng", "talinya ditarik")
	check(a.lonceng and a.menunggu_di_gerbang(), "dagingnya pulang ke gerbang")
	for ulang: int in 2:
		var n: int = 0
		for e: Musuh in a.musuh:
			if not Dunia._denah_wilayah(a.rumah[e][0]).get("luar", false):
				continue
			n += 1
			equal(e.gerak_kerja(), "dengar", "%s berhenti bekerja" % e.jenis)
			var p: Vector2 = e.datar() + e.depan() * 2.2
			a.pemain.taruh(Vector3(p.x, e.letak.y, p.y), 0.0)
			a.pemain.state = a.pemain.BEBAS
			check(not a._menyadari({"kotak": Rect2(-100, -100, 200, 200), "y": e.letak.y}, e), "%s membiarkan yang lewat di depannya" % e.jenis)
		check(n >= 8, "%d di halaman" % n)
		a.gantung_lagi()
	return true


# --- Babak lima: gerbang ----------------------------------------------------------------------------------

func _ke_gerbang(surat: Array) -> Dunia:
	var a: Dunia = _dunia()
	for id: String in surat:
		a.beri_surat(id)
	a.bos_kalah["aula"] = true
	a.kunci["gerbang"] = true
	a.lonceng = true
	a.pemain.taruh(Vector3(2.0, Denah.TENGAH, 38.0), PI)
	_jalan(a, Pad3.new(), 3)
	return a


## Membunuhnya membuka epilog, bukan langsung menamatkan. Akhirnya dipilih dengan berjalan.
func test_epilog_dan_akhir() -> bool:
	for c: Array in [["pulang", {}], ["pulang", {"kaki": "kaki_kulit"}], ["pinjaman", {"lengan": "lengan_kait"}], ["saksi", {}], ["sunyi", {}]]:
		var a: Dunia = _ke_gerbang(["kesaksian", "kuitansi"])
		var pad: Pad3 = Pad3.new()
		a.bebas = true
		a.baju = c[0] == "saksi"
		a.tulang_hilang.assign(["rusuk"])
		var d: Daging = a._anggota("gerbang")[0]
		d.terima(99999, 0, Vector2.ZERO, 0.0, a)
		_jalan(a, pad, 3)
		check(a.epilog >= 0 and not a.tamat, "epilognya mulai, ceritanya belum tamat")
		check(_depan_pintu(a, "gerbang", Vector2(0, -1)).get("id", "") != "gerbang", "gerbangnya belum ditawarkan")
		a.pemain.taruh(Vector3(d.letak.x + 1.0, Denah.TENGAH, d.letak.z), 0.0)
		equal(a.kerjakan(a.sasaran()), "sisa", "sisanya bisa didekati")
		check(a.tulang_hilang.is_empty() and a.jatuh.any(func(j: Dictionary) -> bool: return j["id"] == "asli_rusuk"), "tulang yang dibawanya kembali")
		a.pemain.taruh(Vector3(2.0, Denah.TENGAH, 30.0), PI)
		_jalan(a, pad, Dunia.HENING)
		(a.pemain as PemainDunia).cangkok = (c[1] as Dictionary).duplicate()
		equal(a.kerjakan(_depan_pintu(a, "gerbang", Vector2(0, -1))), "buka", "lalu gerbangnya bisa dibuka")
		a.pemain.taruh(Vector3(2.0, Denah.TENGAH, 50.5), PI)
		_jalan(a, pad, 30)
		check(not a.tamat and Denah.ruang(a.pemain.letak) == "kota", "melewati gerbang belum menamatkan apa-apa")
		match c[0]:
			"pinjaman":
				equal(_datangi(a, "pintu_rumah", Vector2(-0.7, 0)), "ketuk", "mengetuk pintu orang")
			"saksi":
				equal(_datangi(a, "pasien_luar", Vector2(-0.9, 0)), "genggam", "menggenggam tangannya")
				check(a.berbaju, "baju yang dibawa pemain akhirnya sampai kepadanya")
			"sunyi":
				equal(_datangi(a, "pintu_rumah", Vector2(-0.7, 0)), "sunyi", "tanpa cangkokan tidak ada yang mengenali ketukannya")
				check(not a.tamat, "dan ceritanya belum selesai")
				continue
			_:
				pad.gerak = Vector2(0, 1)
				a.pemain.taruh(Vector3(2.0, Denah.TENGAH, 62.0), PI)
				_jalan(a, pad, 170)
				check(a.tahu.has("jendela"), "jendelanya ditutup orang kota")
		equal(a.akhir, c[0], "akhirnya %s" % c[0])
		check(a.tamat, "dan ceritanya tamat")
		var kata: Array[String] = Kata.penutup(a.akhir, (a.pemain as PemainDunia).cangkok, true)
		check(kata.size() >= 3 and kata.all(func(b: String) -> bool: return b != "" and not b.contains("%")), "penutupnya lengkap")
	return true


## Dengan ketiga surat dagingnya berhenti sebelum habis. Tangannya boleh disambut atau ditolak.
func test_bersatu_atau_ditolak() -> bool:
	for sambut: bool in [true, false]:
		var a: Dunia = _ke_gerbang(["kesaksian", "kuitansi", "putusan"])
		var pad: Pad3 = Pad3.new()
		a.tulang_hilang.assign(["kaki"])
		(a.pemain as PemainDunia).pasang("lengan_gergaji")
		a.pemain.kebal = 99999
		var d: Daging = a._anggota("gerbang")[0]
		d.terima(99999, 0, Vector2.ZERO, 0.0, a)
		check(not d.hancur(), "satu pukulan besar tidak menghabisinya sebelum ia sempat berhenti")
		_jalan(a, pad, 20)
		check(d.berlutut and _ada(a, "berlutut"), "ia berlutut")
		d.terima(20, 0, Vector2.ZERO, 0.0, a)
		check(d.berlutut and not d.hancur(), "tebasan yang terlanjur lewat tidak dihitung menolak")
		_jalan(a, pad, Daging.LUTUT_KEBAL)
		a.pemain.taruh(d.letak + Vector3(0, 0, -1.5), PI)
		if sambut:
			equal(a.kerjakan(a.sasaran()), "bersatu", "tangannya disambut")
			_jalan(a, pad, 3)
			check(a.utuh and a.epilog >= 0 and a.bos_kalah.has("gerbang"), "tidak ada yang mati")
			check((a.pemain as PemainDunia).cangkok.is_empty() and a.tulang_hilang.is_empty(), "yang dipinjam terlepas semua")
			check(not a.jatuh.any(func(j: Dictionary) -> bool: return j["apa"] == "sisa"), "tidak ada sisa di gerbang")
			a._akhiri("pulang")
			equal(a.akhir, "utuh", "akhirnya kembali utuh")
		else:
			d.umur = Daging.LUTUT_KEBAL + 1
			d.terima(1, 0, Vector2.ZERO, 0.0, a)
			check(not d.berlutut and _ada(a, "ditolak"), "ditebas, ia bangkit lagi")
			_jalan(a, pad, 30)
			check(not d.berlutut, "dan tidak berlutut dua kali")
			d.terima(99999, 0, Vector2.ZERO, 0.0, a)
			_jalan(a, pad, 3)
			check(a.epilog >= 0 and not a.utuh, "habis seperti biasa")
	var b: Dunia = _ke_gerbang(["kesaksian", "kuitansi"])
	var dua: Daging = b._anggota("gerbang")[0]
	check(not dua.ingat, "dengan dua surat ia tidak ingat apa-apa")
	return true


# --- Berinteraksi selagi ada yang mengancam ----------------------------------------------------

## Yang bisa sampai ke pemain menghalangi, dan alasannya terlihat. Yang di lantai lain atau
## tertahan di wilayahnya tidak.
func test_ancaman_yang_menjangkau() -> bool:
	var a: Dunia = _dunia()
	var guru: Musuh = a._anggota("pembelajaran")[0]
	var laci: Vector3 = _benda("laci_lengan")["letak"]
	a.pemain.taruh(Vector3(laci.x - 0.6, Denah.TENGAH, laci.z), 0.0)
	equal(a.sasaran().get("id", ""), "laci_lengan", "gurunya belum tahu, lacinya bisa ditarik")
	check(a.terhalang().is_empty(), "dan tidak ada yang ditandai terhalang")
	guru.bangun()
	guru.state = Musuh.JALAN
	check(a.sedang_bertarung() and a.sasaran().is_empty(), "sesudah ia bangun di ruangan yang sama, lacinya menunggu")
	equal(a.terhalang().get("id", ""), "laci_lengan", "dan pemain diberi tahu ada yang menghalangi")
	guru.taruh(guru.letak + Vector3(0, -Denah.TENGAH, 0), 0.0)
	check(not a.sedang_bertarung() or a._di_dalam(Dunia._denah_wilayah("pembelajaran"), a.pemain.letak, 0.4), "di dalam wilayahnya ia tetap dihitung")

	# Kuli lentera bangun di lab. Tepat di bawahnya, Juru Bendera tetap mau bicara.
	a = _dunia()
	var kuli: Musuh = a._anggota("lab")[0]
	kuli.bangun()
	kuli.state = Musuh.JALAN
	kuli.taruh(Vector3(6.4, Denah.TENGAH, -3.6), 0.0)
	var juru: Vector3 = _benda("juru_bendera")["letak"]
	a.pemain.taruh(Vector3(juru.x, 0.0, juru.z - 1.2), 0.0)
	check(kuli.letak.distance_to(a.pemain.letak) < Dunia.BAHAYA, "jaraknya sebenarnya dekat")
	check(not a.sedang_bertarung() and a.sasaran().get("id", "") == "juru_bendera", "tetapi di lantai lain, jadi tidak menghalangi")

	# Suster di bangsal tidak bisa keluar dari gedungnya ke tepi kolam.
	a = _dunia()
	a.bebas = true
	var suster: Musuh = a._anggota("bangsal")[0]
	suster.bangun()
	suster.state = Musuh.JALAN
	suster.taruh(Vector3(33.0, suster.letak.y, 1.6), 0.0)
	var pasien: Vector3 = _benda("pasien")["letak"]
	a.pemain.taruh(Vector3(pasien.x - 0.9, a.medan.lantai(Vector2(pasien.x - 0.9, pasien.z), 0.2, pasien.y), pasien.z), 0.0)
	check(suster.letak.distance_to(a.pemain.letak) < Dunia.BAHAYA, "Suster juga dekat")
	check(not a.sedang_bertarung() and a.sasaran().get("id", "") == "pasien", "tetapi tertahan di wilayahnya")

	# Tali lonceng cukup sekali tarik, jadi boleh dikerjakan sambil dikejar.
	a = _dunia()
	_kalahkan_kepala(a)
	var tali: Vector3 = _benda("tali_lonceng")["letak"]
	var penarik: Musuh = a._anggota("makam")[1]
	penarik.bangun()
	penarik.state = Musuh.JALAN
	penarik.taruh(Vector3(tali.x + 5.0, Denah.MAKAM, tali.z + 0.8), 0.0)
	a.pemain.taruh(Vector3(tali.x, Denah.MAKAM, tali.z + 0.8), 0.0)
	check(a.sedang_bertarung(), "Penariknya mengejar")
	equal(a.kerjakan(a.sasaran()), "lonceng", "talinya tetap bisa ditarik")
	return true


## Di tengah pertarungan bos tidak ada benda yang ditandai: jalannya memang tertutup.
func test_bos_tidak_menandai_benda() -> bool:
	var a: Dunia = _dunia()
	a.pemain.taruh(Vector3(3.0, Denah.ATAS, 5.0), PI * 0.5)
	_jalan(a, Pad3.new(), 3)
	var k: Musuh = a._anggota("aula")[0]
	var n: int = 0
	for b: Dictionary in Denah.BENDA:
		var di: Vector3 = b["letak"]
		if Denah.ruang(di) != "aula":
			continue
		n += 1
		a.pemain.taruh(Vector3(di.x, Denah.ATAS, di.z), 0.0)
		k.taruh(Vector3(clampf(di.x, -12.0, 4.0), Denah.ATAS, 5.0), 0.0)
		check(a.sedang_bertarung(), "bosnya di dekat %s" % b["id"])
		check(a.terhalang().is_empty() and a.sasaran().get("apa", "") != "benda", "%s diam saja" % b["id"])
	check(n > 0, "ada yang bisa diperiksa di Aula (%d)" % n)
	return true


# --- Tangan yang terulur -------------------------------------------------------------------------

## Pemain sedang menebas beruntun waktu dagingnya berhenti. Itu bukan jawaban: yang dihitung
## menolak hanya tekanan baru sesudah tombolnya dilepas.
func test_menolak_harus_disengaja() -> bool:
	for bekal: Array in [[], ["lengan_gergaji", "rusuk_bilah"], ["kaki_penggerogot", "rusuk_balsam"], ["lengan_kait"], ["lengan_peti", "rahang_penjepit"]]:
		var a: Dunia = _ke_gerbang(["kesaksian", "kuitansi", "putusan"])
		var pad: Pad3 = Pad3.new()
		var d: Daging = a._anggota("gerbang")[0]
		var p: PemainDunia = a.pemain
		for id: String in bekal:
			p.pasang(id)
		d.hidup = int(float(d.nyawa) * Daging.LUTUT_NYAWA) + 40
		var batas: int = 1500
		while not d.berlutut and batas > 0:
			p.kebal = 9
			var ke: Vector2 = d.datar() - p.datar()
			pad.gerak = ke.normalized() if ke.length() > 1.6 else Vector2.ZERO
			pad.tebas = batas % 6 == 0
			_jalan(a, pad, 1)
			batas -= 1
		check(d.berlutut, "%s: ia berlutut di tengah rangkaian tebasan" % str(bekal))
		check(p.state != p.TEBAS and p.state != p.HANTAM and p.state != PemainDunia.KHUSUS, "%s: tebasan yang sedang jalan diturunkan" % str(bekal))
		equal(a.sasaran().get("apa", ""), "", "%s: tangannya belum sampai terulur" % str(bekal))
		for i: int in 400:
			# Semua tombol serang ditekan beruntun, sambil melesat bolak-balik di depannya.
			pad.gerak = (d.datar() - p.datar()).normalized() if i % 60 < 40 else Vector2(1, 0)
			pad.tebas = i % 6 == 0
			pad.tangkis = i % 40 == 3
			pad.dash = i % 50 == 7
			pad.lompat = i % 70 == 11
			_jalan(a, pad, 1)
		check(d.berlutut and not _ada(a, "ditolak"), "%s: menekan terus tidak dihitung menolak" % str(bekal))
		check(not a.boleh_menolak(), "%s: pilihannya belum terbuka selama tombolnya ditekan" % str(bekal))
		pad.gerak = Vector2.ZERO
		p.taruh(d.letak + Vector3(0, 0, -1.5), PI)
		_jalan(a, pad, Dunia.SENGAJA + 1)
		equal(a.sasaran().get("apa", ""), "daging", "%s: tangannya bisa disambut" % str(bekal))
		check(a.boleh_menolak() and d.berlutut, "%s: diam saja bukan jawaban" % str(bekal))
		p.taruh(d.letak + Vector3(0, 0, -1.5), PI)
		pad.tebas = true
		_jalan(a, pad, 30)
		check(not d.berlutut and _ada(a, "ditolak"), "%s: satu tebasan baru berarti menolak" % str(bekal))
	return true


## Waktu dagingnya berlutut, kameranya memperlihatkan keduanya: terpisah di layar dan kepalanya
## tidak tertutup. Dicoba di tengah halaman, lalu mepet gerbang, tembok, pohon, dan pojok.
func test_adegan_berdua() -> bool:
	var a: Dunia = _ke_gerbang([])
	for t: Array in [[Vector2(2.0, 40.0), Vector2(2.4, 37.8)], [Vector2(2.0, 46.9), Vector2(3.4, 45.4)], [Vector2(-11.6, 44.4), Vector2(-9.8, 45.2)],
		[Vector2(16.2, 30.0), Vector2(15.8, 32.0)], [Vector2(-12.0, 47.0), Vector2(-12.4, 45.0)], [Vector2(-4.0, 42.0), Vector2(-1.4, 41.0)]]:
		var ke: Vector2 = (t[0] as Vector2) - (t[1] as Vector2)
		var lawan: Vector3 = Vector3((t[0] as Vector2).x, a.medan.lantai(t[0], 0.2, Denah.TENGAH + 0.6), (t[0] as Vector2).y)
		var p: Vector3 = Vector3((t[1] as Vector2).x, a.medan.lantai(t[1], 0.2, Denah.TENGAH + 0.6), (t[1] as Vector2).y)
		var k: Kamera = Kamera.new()
		k.pasang_di(p, PemainDunia.sudut(ke))
		k.sorot(p, lawan, a.medan)
		k.putar(Vector2(0.4, 0.0))
		check(k.adegan, "%s: mouse yang masih bergerak dari pertarungannya tidak memotong adegannya" % str(t[0]))
		for _i: int in 150:
			k.perbarui(1.0 / 60.0, p, Vector2.ZERO, null, false, a.medan, false)
		var ke_p: Vector3 = p - k.position
		var ke_lawan: Vector3 = lawan - k.position
		var pisah: float = absf(angle_difference(atan2(ke_p.x, ke_p.z), atan2(ke_lawan.x, ke_lawan.z)))
		check(pisah > 0.3, "%s: keduanya terpisah di layar, %.2f radian" % [str(t[0]), pisah])
		for titik: Vector3 in [p + Vector3(0, 1.4, 0), lawan + Vector3(0, 1.0, 0)]:
			check(a.medan.sinar(k.position, titik) >= 0.999, "%s: tidak ada yang tertutup tembok" % str(t[0]))
		k.putar(Vector2(0.4, 0.0))
		check(not k.adegan, "%s: sesudah itu pemain boleh memutar kameranya lagi" % str(t[0]))
		k.free()
	return true


# --- Kembali sesudah tamat --------------------------------------------------------------------------

## Kembali ke malam sebelum gerbang bukan hukuman: badan yang dibawa ke sana tetap.
func test_mundur_badan_tetap() -> bool:
	for akhir: String in ["pinjaman", "pulang", "utuh"]:
		var a: Dunia = _dunia()
		var p: PemainDunia = a.pemain
		for id: String in Denah.SURAT:
			a.beri_surat(id)
		a.bos_kalah["aula"] = true
		a.kunci["gerbang"] = true
		a.lonceng = true
		p.pasang("lengan_kait")
		p.nyawa_tambah = Dunia.PIALA_NYAWA
		p.hitung()
		p.hidup = p.nyawa
		a.tulang_hilang.assign(["lengan"])
		var penuh: int = p.nyawa
		p.taruh(Vector3(2.0, Denah.TENGAH, 38.0), PI)
		_jalan(a, Pad3.new(), 3)
		var d: Daging = a._anggota("gerbang")[0]
		p.kebal = 99999
		if akhir == "utuh":
			d.terima(99999, 0, Vector2.ZERO, 0.0, a)
			_jalan(a, Pad3.new(), 20)
			d.umur = Daging.LUTUT_KEBAL
			p.taruh(d.letak + Vector3(0, 0, -1.5), PI)
			equal(a.kerjakan(a.sasaran()), "bersatu", "tangannya disambut")
			_jalan(a, Pad3.new(), 3)
			check(p.cangkok.is_empty() and a.utuh, "yang dipinjam terlepas")
		else:
			d.ingat = false
			d.terima(99999, 0, Vector2.ZERO, 0.0, a)
			_jalan(a, Pad3.new(), 3)
		a.buka_pintu("gerbang")
		a._akhiri(akhir)
		check(a.tamat, "%s: tamat" % akhir)
		a.mundur()
		p = a.pemain
		equal(p.cangkok, {"lengan": "lengan_kait"}, "%s: cangkokannya tetap di badan" % akhir)
		equal(a.tulang_hilang, ["lengan"] as Array[String], "%s: tulang yang dipegang daging tetap padanya" % akhir)
		check(p.nyawa == penuh and p.hidup == penuh, "%s: nyawa penuhnya sama seperti sebelum duel" % akhir)
		check(p.pedang and a.surat.size() == 3 and not a.utuh and a.epilog < 0 and a.akhir == "", "%s: pedang dan suratnya tetap, akhirnya belum dipilih" % akhir)
		check(not a.pintu["gerbang"]["buka"] and a.pintu["gerbang"]["balok"] != null and a.menunggu_di_gerbang(), "%s: gerbangnya tertutup dan dagingnya menunggu" % akhir)
		check(a._anggota("gerbang").is_empty(), "%s: pertarungannya belum mulai" % akhir)
		p.taruh(Vector3(2.0, Denah.TENGAH, 38.0), PI)
		_jalan(a, Pad3.new(), 3)
		equal(a._anggota("gerbang").size(), 1, "%s: dan bisa diulang" % akhir)
	# Yang mati di gerbang tetap kehilangan cangkokannya, juga sesudah mundur.
	var b: Dunia = _ke_gerbang(["kesaksian", "kuitansi"])
	(b.pemain as PemainDunia).pasang("lengan_kait")
	b.pemain.kebal = 0
	b.pemain.terima(999, b.pemain.datar() + Vector2(1, 0), 1.0, b)
	b.gantung_lagi()
	b.pemain.taruh(Vector3(2.0, Denah.TENGAH, 38.0), PI)
	_jalan(b, Pad3.new(), 3)
	(b._anggota("gerbang")[0] as Musuh).terima(99999, 0, Vector2.ZERO, 0.0, b)
	_jalan(b, Pad3.new(), 3)
	b._akhiri("pulang")
	b.mundur()
	check((b.pemain as PemainDunia).cangkok.is_empty(), "mundur tidak mengembalikan yang hilang karena mati")
	return true


# --- Surat di tengah pertarungan ----------------------------------------------------------------------

func _sampai_ditawarkan(a: Dunia, k: Kepala) -> bool:
	for _i: int in 2400:
		a.pemain.hidup = a.pemain.nyawa
		a.pemain.kebal = 9
		if a.pemain.letak.distance_to(k.letak) > Dunia.TUNJUK - 1.0:
			a.pemain.taruh(k.letak + Vector3(3.0, 0, 0), PI * 0.5)
		_jalan(a, Pad3.new(), 1)
		if a.sasaran().get("apa", "") == "bukti":
			return true
	return false


## Tiap surat membuka satu kesempatan yang berbeda, sekali dalam satu pertarungan.
func test_surat_lawan_kepala_ahli() -> bool:
	var a: Dunia = _dunia()
	for id: String in Denah.SURAT:
		a.beri_surat(id)
	var pad: Pad3 = Pad3.new()
	a.pemain.taruh(Vector3(3.0, Denah.ATAS, 5.0), PI * 0.5)
	_jalan(a, pad, 3)
	var k: Kepala = a._anggota("aula")[0]
	check(a.sasaran().is_empty(), "belum bisa selagi ia baru bangkit")
	for id: String in ["kesaksian", "kuitansi", "putusan"]:
		check(_sampai_ditawarkan(a, k), "%s ditawarkan" % id)
		check(k.umur >= 0 and k.jeda_bukti == 0, "sesudah jedanya habis")
		var s: Dictionary = a.sasaran()
		equal(s.get("id", ""), id, "urutannya tetap")
		check(str(Kata.TUNJUKKAN[id]) != "" and str(Kata.JAWABAN[id]).length() < 70, "ajakan dan jawabannya ada")
		a.kejadian.clear()
		equal(a.kerjakan(s), "bukti", "suratnya ditunjukkan")
		check(_ada(a, "bukti") and a.sasaran().get("apa", "") != "bukti", "yang berikutnya harus menunggu")
		var lama: int = 0
		match id:
			"kesaksian":
				check(k.state == Musuh.LIMBUNG and k.sikap == "gemetar", "tangannya gemetar")
				lama = Kepala.GEMETAR_TICK
			"kuitansi":
				var jarum: int = 0
				var batas: int = 600
				while k.state != Musuh.LIMBUNG and batas > 0:
					a.pemain.kebal = 9
					_jalan(a, pad, 1)
					jarum = a.kejadian.filter(func(x: Dictionary) -> bool: return x["jenis"] == "lempar").size()
					batas -= 1
				equal(jarum, Kepala.BUTA_KALI * Kepala.BUTA_JARUM, "semua jarumnya terlempar tanpa membidik")
				check(batas > 300, "lalu ia terbuka")
				lama = Kepala.TERBUKA_TICK
			"putusan":
				check(k.state == Musuh.LIMBUNG and k.sikap == "berlutut", "ia berlutut")
				lama = Kepala.LUTUT_TICK
		var n: int = 0
		while k.state == Musuh.LIMBUNG and n < 400:
			a.pemain.kebal = 9
			_jalan(a, pad, 1)
			n += 1
		check(absi(n - lama) <= 3, "%s: terbuka %d tick, seharusnya %d" % [id, n, lama])
		equal(k.sikap if k.state == Musuh.LIMBUNG else "", "", "lalu ia melawan lagi seperti biasa")
	check(not _sampai_ditawarkan(a, k), "tiap surat hanya mempan sekali")
	# Pertarungan yang diulang mulai dari nol lagi.
	a.pemain.kebal = 0
	a.pemain.terima(999, a.pemain.datar() + Vector2(1, 0), 1.0, a)
	a.gantung_lagi()
	a.pemain.taruh(Vector3(3.0, Denah.ATAS, 5.0), PI * 0.5)
	_jalan(a, pad, 3)
	check(_sampai_ditawarkan(a, a._anggota("aula")[0] as Kepala), "sesudah mati suratnya bisa ditunjukkan lagi")
	# Hanya yang dipunyai yang ditawarkan.
	var b: Dunia = _dunia()
	b.beri_surat("putusan")
	b.pemain.taruh(Vector3(3.0, Denah.ATAS, 5.0), PI * 0.5)
	_jalan(b, pad, 3)
	check(_sampai_ditawarkan(b, b._anggota("aula")[0] as Kepala) and b.sasaran()["id"] == "putusan", "satu surat, satu kesempatan")
	return true


## Dari bangun sampai tamat, hanya memakai yang benar-benar ditawarkan kepada pemain.
func test_tamat_dari_awal() -> bool:
	var a: Dunia = _dunia()
	var pad: Pad3 = Pad3.new()
	a.pemain.taruh(Vector3(-8.9, 0.0, 3.4), 0.0)
	equal(a.kerjakan(a.sasaran()), "ambil", "kunci kamar mayat")
	equal(a.kerjakan(_depan_pintu(a, "bahan", Vector2(-1, 0))), "buka", "taruh bahan")
	for id: String in ["laci_lengan", "laci_kaki", "laci_rusuk", "laci_rahang"]:
		_datangi(a, id, Vector2(-0.6, 0))
	for langkah: Array in [["lab", Vector2(0, 1)], ["depan", Vector2(0, -1)]]:
		var k: Vector3 = Denah.KUNCI[langkah[0]]["letak"]
		var di: Vector2 = Vector2(k.x - 0.9, k.z) if langkah[0] == "lab" else Vector2(k.x, k.z + 1.4)
		a.pemain.taruh(Vector3(di.x, Denah.TENGAH, di.y), 0.0)
		equal(a.kerjakan(a.sasaran()), "ambil", "kunci %s" % langkah[0])
		equal(a.kerjakan(_depan_pintu(a, langkah[0], langkah[1])), "buka", "pintu %s" % langkah[0])
	# Jalan pasien dan jalan penjual. Di atas mejanya ada botol, jadi itu yang terambil dulu.
	a.pemain.taruh(Vector3(25.4, Denah.LUAR_Y, 10.6), 0.0)
	equal(a.sasaran().get("apa", ""), "balsam", "botol di meja putar")
	a.kerjakan(a.sasaran())
	for _i: int in Dunia.PUTARAN:
		_datangi(a, "meja_putar", Vector2(-1.6, 0))
	_datangi(a, "bongkah", Vector2(0, -1.5))
	check(a.bebas, "Pasien Kedua Belas bebas")
	equal(a.temui_pasien(), "baju", "ia minta bajunya")
	equal(_datangi(a, "baju_dua_belas", Vector2(0.9, 0)), "baju", "bajunya masih tergantung")
	equal(a.temui_pasien(), "surat", "lalu ia menulis kesaksiannya")
	(a._anggota("tulang")[0] as Musuh).terima(99999, 0, Vector2.ZERO, 0.0, a)
	_jalan(a, pad, 3)
	for j: Dictionary in a.jatuh:
		if j["id"] == "kuitansi":
			a.pemain.taruh(Vector3((j["letak"] as Vector3).x - 0.6, 0.0, (j["letak"] as Vector3).z), 0.0)
	equal(a.kerjakan(a.sasaran()), "surat", "kuitansinya diambil")
	equal(a.kerjakan(_depan_pintu(a, "aula", Vector2(1, 0))), "buka", "Aula terbuka")
	_kalahkan_kepala(a)
	for j: Dictionary in a.jatuh:
		if j["id"] == "gerbang":
			a.pemain.taruh(Vector3((j["letak"] as Vector3).x + 0.6, Denah.ATAS, (j["letak"] as Vector3).z), 0.0)
	equal(a.kerjakan(a.sasaran()), "ambil", "kunci gerbang")
	_datangi(a, "tali_lonceng", Vector2(0, 0.8))
	a.pemain.taruh(Vector3(2.0, Denah.TENGAH, 38.0), PI)
	_jalan(a, pad, 3)
	(a._anggota("gerbang")[0] as Musuh).terima(99999, 0, Vector2.ZERO, 0.0, a)
	a.pemain.taruh(Vector3(2.0, Denah.TENGAH, 30.0), PI)
	_jalan(a, pad, Dunia.HENING + 3)
	equal(a.kerjakan(_depan_pintu(a, "gerbang", Vector2(0, -1))), "sisa", "yang tergeletak di depan gerbang")
	equal(a.kerjakan(a.sasaran()), "buka", "gerbang")
	equal(_datangi(a, "pasien_luar", Vector2(-0.9, 0)), "genggam", "dan satu akhir")
	check(a.tamat and a.akhir == "saksi", "tamat")
	return true
