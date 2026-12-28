extends "res://tests/suite.gd"
## Dunia terbuka seperti yang dilihat pemain: layar pilih di awal, lalu adegan aslinya
## dijalankan tanpa jendela. Aturan mainnya sendiri diuji di test_dunia.gd.

const Mulai := preload("res://versi/3d-kota-bedah/scripts/mulai.gd")
const Utama := preload("res://versi/3d-kota-bedah/scripts/dunia/dunia_utama.gd")
const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const Cangkok := preload("res://versi/3d-kota-bedah/scripts/dunia/cangkok.gd")
const PemainDunia := preload("res://versi/3d-kota-bedah/scripts/dunia/pemain_dunia.gd")
const Musuh := preload("res://versi/3d-kota-bedah/scripts/sim/musuh.gd")
const Pad3 := preload("res://versi/3d-kota-bedah/scripts/sim/pad.gd")
const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const RangkaDunia := preload("res://versi/3d-kota-bedah/scripts/view/dunia/rangka_dunia.gd")
const PeragaDunia := preload("res://versi/3d-kota-bedah/scripts/view/dunia/peraga_dunia.gd")


func _tombol(kode: Key) -> InputEventKey:
	var e: InputEventKey = InputEventKey.new()
	e.physical_keycode = kode
	e.pressed = true
	return e


func _maju(g: Utama, pad: Pad3, n: int) -> void:
	for _i: int in n:
		g.langkah(pad)
		g.gambar(1.0 / 60.0, 1.0)
		pad.lepas_tekanan()


## Dunia terbuka adalah satu-satunya mode; simpanan menambah pilihan lanjutkan.
func test_layar_pilih() -> bool:
	for p: Array in Mulai.PILIHAN:
		check(ResourceLoader.exists(p[3]), "adegan %s ada" % p[0])
	var m: Mulai = Mulai.new()
	m.coba = true
	tree.root.add_child(m)
	m.set_anchors_preset(Control.PRESET_TOP_LEFT)
	m.size = Vector2(1280, 720)
	equal(m.pilih, 0, "mulai dari pilihan pertama")
	equal(Mulai.PILIHAN[0][0], "dunia", "pilihan pertama dunia terbuka")
	m._input(_tombol(KEY_S))
	equal(m.pilih, 0, "tetap di satu pilihan dunia terbuka")
	check(not m.memuat, "belum dibuka")
	# Klik di tulisan pertama. Layarnya dua kali ukuran gambar.
	var k: InputEventMouseButton = InputEventMouseButton.new()
	k.button_index = MOUSE_BUTTON_LEFT
	k.pressed = true
	k.position = Vector2(20, 20)
	m._input(k)
	check(not m.memuat, "klik di tempat kosong tidak membuka apa-apa")
	k.position = Vector2(640, (Mulai.BARIS_Y + 4.0) * 2.0)
	m._input(k)
	check(m.memuat and m.pilih == 0, "klik di tulisan membuka dunia terbuka")
	m._input(_tombol(KEY_W))
	equal(m.pilih, 0, "pilihan tidak bisa berubah selama memuat")
	m.free()
	# Dengan perjalanan yang tersimpan, meneruskannya jadi pilihan pertama.
	m = Mulai.new()
	m.coba = true
	tree.root.add_child(m)
	m.set_anchors_preset(Control.PRESET_TOP_LEFT)
	m.size = Vector2(1280, 720)
	m.susun({"ringkas": "Lab   2 surat   15 menit"})
	equal(m.daftar.map(func(d: Array) -> String: return d[0]), ["lanjut", "dunia"], "dua pilihan, yang tersimpan paling atas")
	equal(m.daftar[0][2], "Lab   2 surat   15 menit", "keterangannya menyebut sampai di mana")
	check(ResourceLoader.exists(m.daftar[0][3]) and Mulai.PILIHAN.size() == 1, "membuka adegan yang sama, daftar aslinya tidak berubah")
	m._input(_tombol(KEY_W))
	equal(m.pilih, 1, "berputar ke bawah")
	k.position = Vector2(640, (Mulai.BARIS_Y + Mulai.BARIS_TINGGI + 4.0) * 2.0)
	m._input(k)
	check(m.memuat and m.pilih == 1, "baris kedua juga bisa diklik")
	m.susun({})
	equal(m.daftar.size(), 1, "tanpa simpanan kembali satu pilihan")
	m.free()
	return true


## Menempelkan model tidak boleh mengubah warna model asalnya.
func test_tempel_tidak_mengubah_asal() -> bool:
	var a: Adonan = Adonan.new()
	a.pakai(1, Color(0.8, 0.6, 0.4, 0.0))
	a.balok(Vector3.ZERO, Vector3.ONE)
	var isi: Array = a.jadi().surface_get_arrays(0)
	var lalu: PackedColorArray = (isi[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()
	var b: Adonan = Adonan.new()
	var putar: Transform3D = Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(2, 1, 1)), Vector3(0, 3, 0))
	b.tempel_isi(isi, putar, Color(0.5, 0.5, 0.5, 1.0))
	b.tempel_isi(isi, putar, Color(0.5, 0.5, 0.5, 1.0))
	check(isi[Mesh.ARRAY_COLOR] == lalu, "warna asalnya tetap")
	var hasil: Array = b.jadi().surface_get_arrays(0)
	var n: int = lalu.size()
	equal((hasil[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), n * 2, "dua salinan")
	for i: int in [0, n, n * 2 - 1]:
		near((hasil[Mesh.ARRAY_COLOR] as PackedColorArray)[i].r, lalu[i % n].r * 0.5, 0.01, "warnanya dikali sekali")
		near((hasil[Mesh.ARRAY_NORMAL] as PackedVector3Array)[i].length(), 1.0, 0.01, "arah bidangnya tetap satuan")
	return true


## Adegan aslinya: pembuka, semua cangkokan di badan, dan yang tampil di layar.
func test_adegan_dunia() -> bool:
	var g: Utama = (load("res://versi/3d-kota-bedah/scenes/dunia_bedah.tscn") as PackedScene).instantiate()
	g.manual = true
	tree.root.add_child(g)
	var pad: Pad3 = Pad3.new()
	for _i: int in 300:
		if g.babak == Utama.MAIN:
			break
		g.pakai = true
		_maju(g, pad, 1)
	equal(g.babak, Utama.MAIN, "pembukanya bisa dilewati")
	var a: Utama.ArenaDunia = g._dunia_arena()
	for tingkat: int in [0, 1, 2]:
		g.grafik.tingkat = tingkat
		g.grafik.gerak = true
		g._atur_grafik()
		equal(g.layar.find_world_3d().environment.glow_enabled, tingkat > 0, "bloom sesuai tingkat")
		g.grafik.perbarui(g.kamera, 0.016, true)
		check(not g.grafik.visible, "tidak kabur saat baru dimuat")
		g.kamera.putar(Vector2(0.08, 0))
		g.grafik.perbarui(g.kamera, 0.016, true)
		equal(g.grafik.visible, tingkat > 0, "kabur ketika berputar sesuai tingkat")
		g.grafik.perbarui(g.kamera, 0.016, true)
		check(not g.grafik.visible, "tajam lagi saat berhenti")
		g.grafik.gerak = false
		g.kamera.putar(Vector2(-0.08, 0))
		g.grafik.perbarui(g.kamera, 0.016, true)
		check(not g.grafik.visible, "kabur gerak bisa dimatikan sendiri")
	# Kunci di meja terjangkau dari kaki mejanya.
	a.pemain.taruh(Vector3(-9.9, 0.0, 5.4), 0.0)
	_maju(g, pad, 2)
	equal(g._sasaran.get("id", ""), "mayat", "kunci terjangkau dari kaki meja")
	g.pakai = true
	_maju(g, pad, 2)
	check(a.kunci.has("mayat"), "kuncinya terambil")

	# Ambil pedang sesudah melewati pintu. Kematian tidak mengulang penyerahannya.
	a.pemain.taruh(Vector3(-2.6, 0, 7), -PI * 0.5)
	g.pakai = true
	_maju(g, pad, 1)
	check(a.pintu["bahan"]["buka"] and a.pintu_terakhir == "", "membuka saja belum mengubah titik bangun")
	pad.gerak = Vector2.RIGHT
	_maju(g, pad, 18)
	pad.gerak = Vector2.ZERO
	check(g.papan.tanda_pintu > 0 and a.pintu_terakhir == "bahan", "tanda muncul setelah melewati ambang")
	a.pemain.taruh(Vector3(6.8, 0, 0.2), 0)
	g.pakai = true
	_maju(g, pad, 1)
	equal(g.babak, Utama.BICARA, "pedang pertama lewat dialog")
	for _i in 60:
		if g.babak == Utama.MAIN:
			break
		g.pakai = true
		_maju(g, pad, 1)
	check(g.punya_pedang, "sudah menerima pedang")
	a.pemain.terima(500, Vector2(4, 0), 1.0, a)
	g._olah()
	_maju(g, pad, 60)
	check(a.pemain.mati() and g.papan.pesan_mati.contains("Taruh Bahan"), "layar mati menyebut tujuan")
	g.pakai = true
	_maju(g, pad, 100)
	var p: PemainDunia = a.pemain
	check(p.letak.is_equal_approx(a.titik_bangun) and p.hidup == p.nyawa, "bangun sehat di pintu")
	check(p.bersenjata and p.pedang and g.punya_pedang, "bangun dengan pedang")
	check(g.babak == Utama.MAIN and g.papan.halaman.is_empty(), "langsung main lagi")
	for id: String in Cangkok.ISI:
		p.cangkok.clear()
		p.cangkok[Cangkok.ISI[id]["slot"]] = id
		p.hitung()
		g._segarkan()
		_maju(g, pad, 1)
		var r: RangkaDunia = g.peraga.rangka
		equal(r._peti, id == "lengan_peti", "perisai hanya untuk %s" % id)
		if id == "lengan_peti":
			check((r.bagian["tangan_ka"] as Node3D).transform.is_equal_approx((r.bagian["pedang"] as Node3D).transform), "tutup petinya mengikuti genggaman")
	p.cangkok.clear()
	p.hitung()
	g._segarkan()

	# Kepala pemain menunduk ke muka yang berlutut, lalu tegak lagi.
	_maju(g, pad, 40)
	var pr: PeragaDunia = g.peraga
	var kepala: Node3D = pr.rangka.bagian["kepala"]
	var diam: Callable = func(_a: Vector3, _b: Vector3) -> void: pass
	var kiri: Node3D = pr.rangka.bagian["tangan_ki"]
	var tegak: float = kepala.global_basis.z.y
	var turun: float = kiri.position.y
	pr.tatap = kepala.global_position + pr.rangka.global_basis * Vector3(0, -0.7, -1.4)
	for _i: int in 60:
		pr.kesatria(p, 1.0, 1.0 / 60.0, diam)
	check(p.state == PemainDunia.BEBAS and kepala.global_basis.z.y > tegak + 0.2, "menunduk ke yang ditatap (%.2f dari %.2f)" % [kepala.global_basis.z.y, tegak])
	check(kiri.position.y > turun + 0.1 and kiri.position.z < -0.3, "tangannya terangkat setengah jalan (%.2f dari %.2f)" % [kiri.position.y, turun])
	# Kalau yang berlutut ada di belakangnya, tangannya tidak ikut terangkat.
	pr.tatap = kepala.global_position + pr.rangka.global_basis * Vector3(0, -0.7, 1.4)
	for _i: int in 60:
		pr.kesatria(p, 1.0, 1.0 / 60.0, diam)
	near(kiri.position.y, turun, 0.05, "membelakangi, tangannya tetap turun")
	pr.tatap = Vector3.INF
	for _i: int in 60:
		pr.kesatria(p, 1.0, 1.0 / 60.0, diam)
	near(kepala.global_basis.z.y, tegak, 0.1, "tegak lagi sesudahnya")

	# Sesudah badannya kembali, tangan kirinya menekan jahitan di perut selama ia diam.
	var rd: RangkaDunia = pr.rangka
	rd.atur({}, true, true)
	for _i: int in 90:
		pr.kesatria(p, 1.0, 1.0 / 60.0, diam)
	var perut: Vector3 = (rd.bagian["dada"] as Node3D).transform.affine_inverse() * (kiri.position - kiri.basis.y * 0.08)
	check(absf(perut.x) < 0.1 and perut.y > -0.08 and perut.y < 0.2 and perut.z < -0.08 and perut.z > -0.22, "tangannya di jahitan (%.2f, %.2f, %.2f)" % [perut.x, perut.y, perut.z])
	near(rd.ujung.y - rd.global_position.y, 0.0, 0.05, "ujung pedangnya bertumpu di lantai")
	check((rd.bagian["pedang"] as Node3D).basis.y.normalized().y > 0.97, "pedangnya tegak seperti tongkat")
	rd.atur({}, true, false)
	for _i: int in 60:
		pr.kesatria(p, 1.0, 1.0 / 60.0, diam)
	near(kiri.position.y, turun, 0.05, "kerangka biasa tidak menahan apa-apa")

	# Musuh yang badannya memenuhi kamera disembunyikan, dan Si Bengkak membesar.
	for e: Musuh in a.musuh:
		if e.jenis != "bengkak" or e.hancur():
			continue
		a.pemain.taruh(e.letak + Vector3(0, 0, 4.0), 0.0)
		_maju(g, pad, 2)
		g.kamera.position = e.letak + Vector3(0.1, 1.2, 0)
		check(not g._tampak(e), "musuh di dalam kamera tidak digambar")
		g.kamera.position = e.letak + Vector3(0, 1.2, 3.0)
		check(g._tampak(e), "musuh di depan kamera digambar")
		# Yang jauh di belakang kamera tidak digerakkan, yang jauh di depannya tetap.
		check(g._dalam_pandangan(g.kamera.global_transform * Vector3(0, -1, -30)), "titik jauh di depan masuk layar")
		check(not g._dalam_pandangan(g.kamera.global_transform * Vector3(0, -1, 14)), "titik di belakang tidak masuk layar")
		check(not g._dalam_pandangan(g.kamera.global_transform * Vector3(30, -1, -8)), "titik jauh di samping tidak masuk layar")
		_maju(g, pad, 1)
		check(g._tampil_musuh.has(e), "modelnya ada")
		if g._tampil_musuh.has(e):
			var dada: Node3D = g._peraga_musuh(e).rangka.bagian["dada"]
			var biasa: float = dada.basis.get_scale().x
			e.membesar = true
			e.state = Musuh.SIAP
			e.umur = 90
			g._gambar_bengkak()
			check(dada.basis.get_scale().x > biasa * 1.15, "perutnya membesar sebelum meledak")
		break
	g.free()
	return true
