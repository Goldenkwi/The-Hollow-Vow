extends "res://tests/suite.gd"
## Dunia terbuka: bisa dijelajahi dari tempat mayat sampai gerbang, monster-monster baru adil
## dan punya cara melawan sendiri, dan sepuluh cangkokan bekerja serta selalu ada harganya.
## Alur dari surat keberatan sampai akhir ceritanya diuji di test_babak.gd.

const Dunia := preload("res://versi/3d-kota-bedah/scripts/dunia/arena_dunia.gd")
const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const Cangkok := preload("res://versi/3d-kota-bedah/scripts/dunia/cangkok.gd")
const PemainDunia := preload("res://versi/3d-kota-bedah/scripts/dunia/pemain_dunia.gd")
const Medan := preload("res://versi/3d-kota-bedah/scripts/sim/medan.gd")
const Musuh := preload("res://versi/3d-kota-bedah/scripts/sim/musuh.gd")
const Lemparan := preload("res://versi/3d-kota-bedah/scripts/sim/lemparan.gd")
const Pad3 := preload("res://versi/3d-kota-bedah/scripts/sim/pad.gd")
const Penarik := preload("res://versi/3d-kota-bedah/scripts/sim/penarik.gd")
const Penggerogot := preload("res://versi/3d-kota-bedah/scripts/sim/penggerogot.gd")
const Luka := preload("res://versi/3d-kota-bedah/scripts/sim/manusia_luka.gd")
const Suster := preload("res://versi/3d-kota-bedah/scripts/sim/suster.gd")
const Bengkak := preload("res://versi/3d-kota-bedah/scripts/sim/bengkak.gd")
const Kulit := preload("res://versi/3d-kota-bedah/scripts/sim/kulit.gd")
const Penjaga := preload("res://versi/3d-kota-bedah/scripts/sim/penjaga.gd")
const Daging := preload("res://versi/3d-kota-bedah/scripts/sim/daging.gd")
const Kata := preload("res://versi/3d-kota-bedah/scripts/dunia/kata.gd")

const SEPULUH: Array[String] = ["spesimen", "kuli", "ahli", "penarik", "penggerogot", "manusia_luka", "suster", "bengkak", "kulit", "penjaga"]
## Lapangan kosong di halaman, dipakai untuk mencoba satu lawan satu.
const LAPANG: Vector2 = Vector2(4.0, 19.0)


## Dunia tanpa monster lain, pemain berpedang di halaman.
func _sepi() -> Dunia:
	var a: Dunia = Dunia.new()
	a.acak.seed = 5
	a.musuh.clear()
	a.rumah.clear()
	for id: String in a.wilayah:
		a.wilayah[id]["beres"] = true
	(a.pemain as PemainDunia).pedang = true
	(a.pemain as PemainDunia).hitung()
	a.pemain.taruh(Vector3(LAPANG.x, Denah.TENGAH, LAPANG.y), 0.0)
	a.kejadian.clear()
	return a


func _musuh(a: Dunia, jenis: String, jauh: float) -> Musuh:
	var e: Musuh = a.naskah(jenis).new()
	e.taruh(Vector3(LAPANG.x, Denah.TENGAH, LAPANG.y - jauh), PI)
	e.state = Musuh.JALAN
	a.musuh.append(e)
	return e


func _jalan(a: Dunia, pad: Pad3, n: int) -> void:
	for _i: int in n:
		a.tick(pad)
		pad.lepas_tekanan()


func _ada(a: Dunia, jenis: String) -> bool:
	return a.kejadian.any(func(k: Dictionary) -> bool: return k["jenis"] == jenis)


# --- Denah ---------------------------------------------------------------------------------

## Menjelajah dengan berjalan kaki saja: tangga dan undakan boleh, lompat tidak. Dipanggil
## lagi sesudah pintu terbuka, ia melanjutkan dari titik-titik di dekat pintu itu.
func _jelajah(a: Dunia, sudah: Dictionary, antre: Array[Vector3]) -> void:
	var g: float = 0.3
	var i: int = 0
	while i < antre.size():
		var p: Vector3 = antre[i]
		i += 1
		# Di halaman yang luas langkahnya dua kali lebih lebar supaya cepat.
		# Tangga dan bangunan tetap dilangkahi rapat, karena satu anak tangganya 0,3 m.
		var luar: bool = (absf(p.x) > 24.0 or absf(p.z) > 14.0) and p.y > 3.0 and Denah.ruang(p) == "halaman" and not (p.z > Denah.TERAS_Z - 2.4 and p.z < Denah.TERAS_Z + 0.7)
		var l: float = g * (2.0 if luar and roundi(p.x / g) % 2 == 0 and roundi(p.z / g) % 2 == 0 else 1.0)
		for d: Vector2 in [Vector2(l, 0), Vector2(-l, 0), Vector2(0, l), Vector2(0, -l)]:
			var q: Vector2 = Vector2(p.x, p.z) + d
			var y: float = a.medan.lantai(q, 0.22, p.y + Medan.LANGKAH)
			var k: Vector3i = Vector3i(roundi(q.x / g), roundi(y * 4.0), roundi(q.y / g))
			if sudah.has(k) or a.medan.halang(q, 0.3, maxf(y, p.y) + Medan.LANGKAH, maxf(y, p.y) + 1.65) != null:
				continue
			sudah[k] = true
			antre.append(Vector3(q.x, y, q.y))


func _buka(a: Dunia, sudah: Dictionary, id: String) -> void:
	a.buka_pintu(id)
	var p: Dictionary = Denah.pintu(id)
	var antre: Array[Vector3] = []
	for k: Vector3i in sudah:
		var q: Vector2 = Vector2(float(k.x), float(k.z)) * 0.3
		if q.distance_to(p["pusat"]) < 3.0:
			antre.append(Vector3(q.x, a.medan.lantai(q, 0.22, float(k.y) * 0.25 + 0.2), q.y))
	_jelajah(a, sudah, antre)


func _terjangkau(peta: Dictionary, di: Vector3, raih: float) -> bool:
	for k: Vector3i in peta:
		if Vector2(float(k.x) * 0.3 - di.x, float(k.z) * 0.3 - di.z).length() < raih and di.y > float(k.y) * 0.25 - 0.8 and di.y < float(k.y) * 0.25 + 2.2:
			return true
	return false


## Tanpa kunci hanya tempat mayat. Tiap kunci membuka bagian berikutnya, sampai gerbang, lalu
## jalan kecil di kota. Arsip tidak bisa dimasuki sambil berjalan sebelum pintunya dibuka.
func test_bisa_dijelajahi() -> bool:
	var a: Dunia = Dunia.new()
	var peta: Dictionary = {}
	var mulai: Vector3 = Denah.MULAI.snapped(Vector3(0.3, 0.001, 0.3))
	peta[Vector3i(roundi(mulai.x / 0.3), 0, roundi(mulai.z / 0.3))] = true
	_jelajah(a, peta, [mulai])
	check(not _terjangkau(peta, Vector3(6.8, 0, 0.0), 1.0), "taruh bahan tertutup sebelum ada kunci")
	for langkah: Array in [["mayat", ["bahan"]], ["", ["belajar", "pembelajaran", "kakus", "kakus_atas"]], ["lab", ["lab"]], ["depan", ["depan", "bangsal", "bangsal_selatan", "cuci", "gubuk", "es", "kripta"]], ["dosen", ["dosen"]], ["", ["aula"]]]:
		if langkah[0] != "":
			check(_terjangkau(peta, Denah.KUNCI[langkah[0]]["letak"], Dunia.RAIH - 0.2), "kunci %s terjangkau sebelum pintunya dibuka" % langkah[0])
		for id: String in langkah[1]:
			_buka(a, peta, id)
	var arsip: Vector2 = (Denah.RUANG["arsip"]["kotak"] as Rect2).get_center()
	check(not _terjangkau(peta, Vector3(arsip.x, Denah.ATAS, arsip.y), 3.4), "arsip tertutup dari dalam sekolah")
	_buka(a, peta, "arsip_dosen")
	for w: Dictionary in Denah.WILAYAH:
		for m: Array in w["isi"]:
			var y: float = Denah.tanah(m[1]) if w.get("luar", false) else float(w["y"])
			check(_terjangkau(peta, Vector3((m[1] as Vector2).x, y, (m[1] as Vector2).y), 0.7), "%s di %s terjangkau" % [m[0], w["id"]])
	for p: Vector3 in Denah.BALSAM:
		check(_terjangkau(peta, p, Dunia.RAIH - 0.2), "balsam di %s terjangkau" % str(p))
	check(not _terjangkau(peta, Vector3(Denah.GERBANG.x, Denah.TENGAH, Denah.GERBANG.y + 1.0), 0.6), "gerbang masih tertutup")
	_buka(a, peta, "gerbang")
	for id: String in Denah.RUANG:
		var r: Dictionary = Denah.RUANG[id]
		var c: Vector2 = (r["kotak"] as Rect2).get_center()
		check(_terjangkau(peta, Vector3(c.x, r["y"], c.y), 3.4), "ruang %s bisa dimasuki" % id)
	for id: String in Denah.DAERAH:
		var c: Vector2 = (Denah.DAERAH[id][1] as Rect2).get_center()
		check(_terjangkau(peta, Vector3(c.x, Denah.tanah(c), c.y), 2.6), "%s bisa didatangi" % id)
	for daftar: Array in [Denah.BENDA, Denah.TOKOH]:
		for b: Dictionary in daftar:
			check(_terjangkau(peta, b["letak"], Dunia.RAIH - 0.2), "%s bisa didekati" % b["id"])
			# Catatan murid disusun dari kematian pemain, jadi tulisannya tidak tetap.
			check(daftar == Denah.TOKOH or b.has("aksi") or b["id"] == "catatan_murid" or Kata.BENDA.has(b["id"]) or Kata.DIALOG.has(b["id"]), "%s ada tulisannya" % b["id"])
	for l: Dictionary in Denah.LEWAT:
		var c: Vector2 = (l["pemicu"] as Rect2).get_center()
		check(_terjangkau(peta, Vector3(c.x, l["y"], c.y), 1.0), "penampakan %s bisa terpicu" % l["id"])
	check(_terjangkau(peta, Denah.PIALA, Dunia.RAIH - 0.2), "piala terjangkau")
	check(_terjangkau(peta, Vector3(2.0, Denah.TENGAH, Denah.KOTA_UJUNG + 0.6), 1.2), "jalan di kota bisa ditempuh sampai ujungnya")
	return true


## Loncatan ditambah panjatan mencapai 4,6 m. Di sepanjang tembok halaman, gedung, dan
## bangunan di halaman harus selalu ada yang menghalangi, dari tempat setinggi apa pun.
func test_atap_tidak_bisa_dipanjat() -> bool:
	var a: Dunia = Dunia.new()
	var garis: Array = [["tembok halaman", Rect2(-45.5, -38.5, 91.0, 87.0), Denah.TENGAH + 1.0], ["sekolah", Denah.GEDUNG.grow(-0.3), Denah.ATAS + 3.0]]
	for id: String in ["bangsal", "cuci", "gubuk"]:
		garis.append([id, (Denah.RUANG[id]["kotak"] as Rect2).grow(0.3), Denah.LUAR_Y + 3.4])
	for g: Array in garis:
		var r: Rect2 = g[1]
		var bolong: Array = []
		var n: int = ceili((r.size.x + r.size.y) * 2.0 / 0.5)
		for i: int in n:
			var s: float = (r.size.x + r.size.y) * 2.0 * float(i) / float(n)
			var q: Vector2 = r.position + Vector2(minf(s, r.size.x), 0)
			if s > r.size.x * 2.0 + r.size.y:
				q = Vector2(r.position.x, r.end.y - (s - r.size.x * 2.0 - r.size.y))
			elif s > r.size.x + r.size.y:
				q = Vector2(r.end.x - (s - r.size.x - r.size.y), r.end.y)
			elif s > r.size.x:
				q = Vector2(r.end.x, r.position.y + s - r.size.x)
			var y: float = g[2]
			while y < 30.0:
				if a.medan.halang(q, 0.3, y, y + 1.4) == null and not (g[0] == "tembok halaman" and absf(q.x - Denah.GERBANG.x) < Denah.GERBANG_LEBAR * 0.5 and y < Denah.TENGAH + 3.0):
					bolong.append(Vector3(q.x, y, q.y))
				y += 1.0
		equal(bolong.slice(0, 3), [], "%s tertutup dari bawah sampai atas" % g[0])
	return true


## Dari lorong bawah tanah tidak bisa memanjat menembus langit-langit, dengan kaki apa pun.
func test_tidak_menembus_langit_langit() -> bool:
	var a: Dunia = _sepi()
	a.pemain.lompat_ganda = 1
	a.pemain.nyawa = 100000
	a.pemain.hidup = 100000
	var pad: Pad3 = Pad3.new()
	pad.lompat_tahan = true
	var tinggi: float = -INF
	for id: String in ["lorong_a", "lorong_b", "tulang", "kripta"]:
		var r: Rect2 = (Denah.RUANG[id]["kotak"] as Rect2).grow(-0.6)
		for sisi: Vector2 in [Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0)]:
			var q: Vector2 = r.get_center() + sisi * r.size * 0.5
			a.pemain.taruh(Vector3(q.x, float(Denah.RUANG[id]["y"]), q.y), 0.0)
			pad.gerak = sisi
			for i: int in 60:
				pad.lompat = i % 28 == 4 or i % 28 in range(9, 9 + int(q.x) % 7 + 8, 3)
				a.tick(pad)
				tinggi = maxf(tinggi, a.pemain.letak.y)
	check(tinggi < 2.5, "paling tinggi %.2f, langit-langitnya di 4" % tinggi)
	return true


## Meloncat dan memanjat ke tembok dari halaman, tepat seperti pemain, tidak sampai ke mana-mana.
func test_tidak_bisa_keluar_dengan_memanjat() -> bool:
	for asal: Array in [[Vector2(21.0, 11.2), Vector2(1, 0)], [Vector2(24.8, 26.6), Vector2(0, -1)], [Vector2(-33.0, 47.0), Vector2(0, 1)], [Vector2(8.0, 47.0), Vector2(0, 1)]]:
		var a: Dunia = _sepi()
		var d: Vector2 = asal[0]
		a.pemain.taruh(Vector3(d.x, Denah.tanah(d), d.y), 0.0)
		var pad: Pad3 = Pad3.new()
		pad.lompat_tahan = true
		pad.gerak = asal[1]
		var tinggi: float = -INF
		for i: int in 420:
			pad.lompat = i % 26 == 25
			a.tick(pad)
			a.pemain.hidup = a.pemain.nyawa
			if a.pemain.di_lantai:
				tinggi = maxf(tinggi, a.pemain.letak.y)
		check(tinggi < Denah.ATAS, "dari %s paling tinggi berdiri di %.2f" % [str(d), tinggi])
	return true


func test_isi_dunia() -> bool:
	var ada: Dictionary = {}
	for w: Dictionary in Denah.WILAYAH:
		for m: Array in w["isi"]:
			ada[m[0]] = true
	for jenis: String in SEPULUH:
		check(ada.has(jenis), "%s ada di dunia" % jenis)
		check(Cangkok.ISI.has(Cangkok.DARI.get(jenis, "")), "%s punya cangkokan" % jenis)
	equal(Cangkok.DARI.size(), 10, "sepuluh cangkokan")
	for id: String in Cangkok.ISI:
		check((Cangkok.ISI[id]["untung"] as Array).size() > 0 and (Cangkok.ISI[id]["rugi"] as Array).size() > 0, "%s ada untung dan ruginya" % id)
	var a: Dunia = Dunia.new()
	for e: Musuh in a.musuh:
		check(e.tidur and not e.kerja.is_empty(), "%s belum sadar dan punya kegiatan" % e.jenis)
		check(a.medan.halang(e.datar(), e.jari, e.letak.y + 0.4, e.letak.y + e.tinggi) == null, "%s tidak di dalam perabot (%s)" % [e.jenis, a.rumah[e][0]])
	return true


## Dunia yang luas tidak boleh kosong: dari titik mana pun di halaman, sesuatu yang bisa
## dikerjakan ada dalam jarak beberapa detik lari.
func test_tidak_kosong() -> bool:
	var titik: Array[Vector2] = []
	for b: Dictionary in Denah.BENDA + Denah.TOKOH:
		titik.append(Vector2((b["letak"] as Vector3).x, (b["letak"] as Vector3).z))
	for p: Vector3 in Denah.BALSAM:
		titik.append(Vector2(p.x, p.z))
	for w: Dictionary in Denah.WILAYAH:
		for m: Array in w["isi"]:
			titik.append(m[1])
	var terjauh: float = 0.0
	for x: int in range(-44, 45, 4):
		for z: int in range(-37, 48, 4):
			var dekat: float = INF
			for t: Vector2 in titik:
				dekat = minf(dekat, t.distance_to(Vector2(x, z)))
			terjauh = maxf(terjauh, dekat)
	check(terjauh < 21.0, "yang terdekat paling jauh %.1f m" % terjauh)
	check(Denah.RUANG.size() + Denah.DAERAH.size() >= 30, "banyak tempat yang berbeda")
	return true


## Pintu berpalang hanya terbuka dari sisi palangnya, lalu jadi jalan pintas dua arah.
func test_jalan_pintas() -> bool:
	for id: String in ["selasar", "lorong", "arsip_dosen"]:
		var a: Dunia = _sepi()
		var p: Dictionary = Denah.pintu(id)
		var sisi: Vector2 = Denah.PINTU[id]["sisi"]
		for arah: float in [-1.0, 1.0]:
			var di: Vector2 = (p["pusat"] as Vector2) + sisi * arah * 1.1
			a.pemain.taruh(Vector3(di.x, p["y"], di.y), 0.0)
			var s: Dictionary = a.sasaran()
			equal(s.get("id", ""), id, "%s ditawarkan dari kedua sisi" % id)
			equal(a.kerjakan(s), "dipalang" if arah < 0.0 else "buka", "%s dari sisi %d" % [id, int(arah)])
		check(a.pintu[id]["buka"], "%s tetap terbuka" % id)
	return true


## Balsam Murni menambah nyawa penuh dan tetap ada sesudah mati, tidak seperti piala.
func test_balsam_tetap() -> bool:
	var a: Dunia = Dunia.new()
	var botol: Array = a.jatuh.filter(func(j: Dictionary) -> bool: return j["apa"] == "balsam")
	equal(botol.size(), Denah.BALSAM.size(), "semua botol ada di dunia")
	var b: Dictionary = botol[1]
	a.pemain.taruh(Vector3((b["letak"] as Vector3).x - 1.5, Denah.LUAR_Y, (b["letak"] as Vector3).z), 0.0)
	equal(a.sasaran().get("apa", ""), "balsam", "botolnya bisa diraih")
	a.kerjakan(a.sasaran())
	equal(a.pemain.nyawa, 100 + Dunia.BALSAM_NYAWA, "nyawa penuhnya bertambah")
	a.pemain.terima(999, a.pemain.datar() + Vector2(1, 0), 1.0, a)
	a.gantung_lagi()
	equal(a.pemain.nyawa, 100 + Dunia.BALSAM_NYAWA, "tidak hilang saat mati")
	equal(a.pemain.hidup, a.pemain.nyawa, "bangun dengan nyawa penuh")
	equal(a.jatuh.filter(func(j: Dictionary) -> bool: return j["apa"] == "balsam").size(), Denah.BALSAM.size() - 1, "botol yang sudah diminum tidak kembali")
	return true


## Bukit dan teras yang terlihat sama tingginya dengan yang diinjak.
func test_tinggi_tanah() -> bool:
	var a: Dunia = _sepi()
	for b: Array in Denah.BUKIT:
		for i: int in 9:
			var p: Vector2 = (b[0] as Vector2) + Vector2(0, float(b[2]) * float(i) / 8.0)
			var y: float = a.medan.lantai(p, 0.05, Denah.tanah(p) + 0.5)
			check(absf(y - Denah.tanah(p)) < 0.13, "bukit %s di %.1f m: %.2f, seharusnya %.2f" % [str(b[0]), p.distance_to(b[0]), y, Denah.tanah(p)])
	equal(Denah.tanah(Vector2(0.0, -20.0)), Denah.MAKAM, "makam di atas teras")
	return true


# --- Monster -------------------------------------------------------------------------------

func test_kilat_adil() -> bool:
	for c: Array in [
		["penarik", Penarik.SABIT, 2.0], ["penarik", Penarik.SEPAK, 1.6], ["penggerogot", Penggerogot.GIGIT, 1.7], ["penggerogot", Penggerogot.TERJANG, 4.6],
		["manusia_luka", Luka.TEBAS, 1.8], ["manusia_luka", Luka.TIKAM, 2.6], ["suster", Suster.AYUN, 2.0], ["suster", Suster.LONCENG, 1.5], ["bengkak", Bengkak.GEBUK, 2.0],
		["kulit", Kulit.SABET, 2.4], ["kulit", Kulit.LILIT, 2.4], ["penjaga", Penjaga.DORONG, 2.4], ["penjaga", Penjaga.HANTAM, 2.2]]:
		for reaksi: int in [9, 15]:
			for cara: String in ["tangkis", "dash"]:
				var a: Dunia = _sepi()
				var e: Musuh = _musuh(a, c[0], c[2])
				e.galak = 1.05
				e._ancang(int(c[1]), a)
				var pad: Pad3 = Pad3.new()
				var batas: int = 130
				while not e.kilat and batas > 0:
					_jalan(a, pad, 1)
					batas -= 1
				check(e.kilat, "%s jurus %d berkilat" % [c[0], c[1]])
				_jalan(a, pad, reaksi)
				pad.gerak = Vector2(1, 0) if cara == "dash" else Vector2.ZERO
				pad.set(cara, true)
				_jalan(a, pad, 1)
				var ayunan: int = e.ayunan
				while e.ayunan == ayunan and e.menyerang() and batas > 0:
					_jalan(a, pad, 1)
					batas -= 1
				equal(a.pemain.hidup, 100, "%s jurus %d, reaksi %d, %s" % [c[0], c[1], reaksi, cara])
	return true


func test_ancang_dan_rangkaian() -> bool:
	for jenis: String in Dunia.JENIS_BARU:
		var e: Musuh = (Dunia.JENIS_BARU[jenis] as GDScript).new()
		e.galak = 1.05
		for i: int in e.jurus.size():
			e.serangan = i
			check(e.lama(0) >= Musuh.KILAT, "%s jurus %d memberi tanda %d tick" % [jenis, i, e.lama(0)])
	return true


## Dibiarkan sendiri, tiap monster baru benar-benar menyerang dan melukai pemain yang diam.
func test_semua_menyerang() -> bool:
	for jenis: String in Dunia.JENIS_BARU:
		var a: Dunia = _sepi()
		_musuh(a, jenis, 5.5)
		var pad: Pad3 = Pad3.new()
		var n: int = 0
		while a.pemain.hidup == 100 and n < 900:
			_jalan(a, pad, 1)
			n += 1
		check(a.pemain.hidup < 100, "%s melukai pemain yang diam" % jenis)
	return true


func test_penjaga_menahan_dari_depan() -> bool:
	var a: Dunia = _sepi()
	var e: Musuh = _musuh(a, "penjaga", 2.0)
	var pad: Pad3 = Pad3.new()
	pad.tebas = true
	_jalan(a, pad, 14)
	equal(e.hidup, e.nyawa, "tebasan dari depan ditahan tutup peti")
	check(_ada(a, "tahan_peti"), "tahanannya tercatat")
	e.state = Musuh.JALAN
	e.terima(10, 10, e.depan() * 2.0, 0.0, a)
	equal(e.hidup, e.nyawa - 10, "dari punggung ia terluka")
	e.state = Musuh.JALAN
	e.terima(10, 10, -e.depan() * 2.0, 7.0, a)
	equal(e.hidup, e.nyawa - 20, "hantaman dari udara menembus")
	return true


func test_bengkak_meledak() -> bool:
	var a: Dunia = _sepi()
	var e: Musuh = _musuh(a, "bengkak", 1.8)
	var teman: Musuh = _musuh(a, "kulit", 3.4)
	teman.tidur = true
	teman.hidup = 300
	teman.nyawa = 300
	e.terima(e.hidup - 30, 0, Vector2.ZERO, 0.0, a)
	check((e as Bengkak).membesar, "membesar saat hampir hancur")
	var pad: Pad3 = Pad3.new()
	_jalan(a, pad, 130)
	check(e.hancur() and _ada(a, "ledakan"), "ia meledak sendiri")
	check(a.pemain.hidup < 100, "ledakannya melukai pemain yang tidak menjauh")
	check(teman.hidup < 300, "ledakannya juga mengenai temannya")
	check(_ada(a, "jatuh"), "bagiannya tetap jatuh")
	return true


func test_kulit_menghindar() -> bool:
	var a: Dunia = _sepi()
	var e: Musuh = _musuh(a, "kulit", 2.6)
	var pad: Pad3 = Pad3.new()
	pad.tebas = true
	_jalan(a, pad, 4)
	equal(e.state, Musuh.GESER, "menyelinap begitu ditebas")
	check((e as Kulit).elak > 0, "lalu lengah beberapa saat")
	return true


func test_suster_memulihkan() -> bool:
	var a: Dunia = _sepi()
	var s: Musuh = _musuh(a, "suster", 6.0)
	var e: Musuh = _musuh(a, "penjaga", 7.0)
	e.letak.x += 2.0
	e.hidup = 60
	(s as Suster)._tunggu = 0
	var pad: Pad3 = Pad3.new()
	_jalan(a, pad, 90)
	check(e.hidup > 60, "temannya pulih")
	check(_ada(a, "dentang"), "dentangnya terdengar di gambar")
	return true


func test_luka_melempar_tiga() -> bool:
	var a: Dunia = _sepi()
	var e: Musuh = _musuh(a, "manusia_luka", 6.5)
	e._ancang(Luka.LEMPAR, a)
	var pad: Pad3 = Pad3.new()
	pad.gerak = Vector2(1, 0)
	_jalan(a, pad, 80)
	var n: int = a.kejadian.filter(func(k: Dictionary) -> bool: return k["jenis"] == "lempar").size()
	equal(n, 3, "tiga bilah beruntun")
	return true


func test_penarik_menarik() -> bool:
	var a: Dunia = _sepi()
	var e: Musuh = _musuh(a, "penarik", 6.5)
	e._ancang(Penarik.KAIT, a)
	var pad: Pad3 = Pad3.new()
	var dekat: float = 99.0
	for _i: int in 110:
		_jalan(a, pad, 1)
		dekat = minf(dekat, e.datar().distance_to(a.pemain.datar()))
	check(_ada(a, "tertarik"), "kaitnya kena")
	check(dekat < 3.6, "pemain tertarik ke dekatnya (%.1f m)" % dekat)
	return true


# --- Cangkokan -------------------------------------------------------------------------------

func _taruh(a: Dunia, id: String) -> Dictionary:
	a.jatuh.append({"apa": "cangkok", "id": id, "letak": a.pemain.letak + Vector3(0.4, 0, 0), "biar": false})
	return a.sasaran()


## Boleh dipasang atau dibiarkan. Tulang aslinya jatuh dan bisa dipasang lagi.
func test_pasang_atau_biarkan() -> bool:
	for id: String in Cangkok.ISI:
		var a: Dunia = _sepi()
		var p: PemainDunia = a.pemain
		var s: Dictionary = _taruh(a, id)
		equal(s.get("id", ""), id, "%s ditawarkan" % id)
		a.biarkan(s)
		check(a.sasaran().get("id", "") != id, "%s dibiarkan, tidak ditawarkan terus" % id)
		check(not p.punya(id), "%s tidak terpasang" % id)
		s["benda"]["biar"] = false
		equal(a.kerjakan(a.sasaran()), "pasang", "%s dipasang" % id)
		check(p.punya(id), "%s terpasang" % id)
		var asli: String = "asli_" + Cangkok.slot(id)
		var tulang: Array = a.jatuh.filter(func(j: Dictionary) -> bool: return j["id"] == asli)
		equal(tulang.size(), 1, "%s: tulang aslinya jatuh" % id)
		tulang[0]["biar"] = false
		a.kerjakan({"apa": "cangkok", "id": asli, "letak": p.letak, "benda": tulang[0]})
		check(p.cangkok.is_empty(), "%s: tulang sendiri dipasang lagi" % id)
		equal(p.nyawa, 100, "%s: nyawa penuhnya kembali" % id)
	return true


## Tulang yang ditinggal diingatkan dulu, lalu didatangi Daging. Pemain yang kembali sempat
## mengusirnya, dan yang tidak kembali kehilangan tulangnya.
func test_tulang_diambil_daging() -> bool:
	for kembali: bool in [true, false]:
		var a: Dunia = _sepi()
		var pad: Pad3 = Pad3.new()
		a.kerjakan(_taruh(a, "kaki_kulit"))
		var tulang: Vector3 = a.pemain.letak
		a.pemain.taruh(tulang - Vector3(14.0, 0, 0), 0.0)
		_jalan(a, pad, 200)
		check(_ada(a, "tulang_jauh") and not _ada(a, "pemungut_datang"), "diingatkan sebelum ada yang datang")
		a.pemain.taruh(tulang - Vector3(25.0, 0, 0), 0.0)
		_jalan(a, pad, 60)
		check(_ada(a, "pemungut_datang") and a.daging.ada(), "Dagingnya datang")
		equal(a.tulang_hilang.size(), 0, "tapi tulangnya belum terangkat")
		if kembali:
			a.pemain.taruh(tulang - Vector3(5.0, 0, 0), 0.0)
			_jalan(a, pad, 150)
			check(_ada(a, "pemungut_diusir"), "Dagingnya terusir")
			check(not a.daging.ada() and a.tulang_hilang.is_empty(), "ia pergi tanpa membawa apa-apa")
			check(a.jatuh.any(func(j: Dictionary) -> bool: return j["id"] == "asli_kaki"), "tulangnya masih di sana")
		else:
			_jalan(a, pad, Dunia.PUNGUT)
			equal(a.tulang_hilang, ["kaki"] as Array[String], "tulangnya jadi milik Daging")
			check(_ada(a, "tulang_diambil"), "pemain diberi tahu")
			_jalan(a, pad, 120)
			check(not a.daging.ada(), "sesudah itu ia pergi")
	return true


## Pasien Kedua Belas mengembalikan satu tulang, sekali saja.
func test_tulang_kembali() -> bool:
	var a: Dunia = _sepi()
	equal(a.kembalikan_tulang(), "", "tidak ada yang hilang, tidak ada yang kembali")
	a.tulang_hilang.assign(["kaki", "lengan"])
	equal(a.kembalikan_tulang(), "lengan", "yang terakhir diambil dikembalikan")
	equal(a.tulang_hilang, ["kaki"] as Array[String], "yang lain tetap di Daging")
	equal(a.sasaran().get("id", ""), "asli_lengan", "tulangnya tergeletak di dekat pemain")
	equal(a.kembalikan_tulang(), "", "hanya sekali")
	return true


## Tiap susunan tulangnya benar-benar berbahaya, dan pukulan barunya sempat dihindari.
func test_daging_adil() -> bool:
	for punya: Array in [[], ["lengan"], ["kaki"], ["rahang"], ["kaki", "lengan"], ["kaki", "lengan", "rusuk", "rahang"]]:
		var a: Dunia = _sepi()
		var e: Daging = _musuh(a, "daging", 5.0)
		e.rakit(Array(punya, TYPE_STRING, "", null))
		var pad: Pad3 = Pad3.new()
		var n: int = 0
		while a.pemain.hidup == 100 and n < 900:
			_jalan(a, pad, 1)
			n += 1
		check(a.pemain.hidup < 100, "%s: melukai pemain yang diam" % str(punya))
	for c: Array in [[["lengan"], Daging.SAPU, 2.2], [["kaki"], Daging.PUKUL_1, 1.8], [["kaki"], Daging.PUKUL_2, 1.8], [["kaki"], Daging.TERJANG, 4.6]]:
		for reaksi: int in [9, 15]:
			for cara: String in ["tangkis", "dash"] + (["lompat"] if c[1] == Daging.SAPU else []):
				var a: Dunia = _sepi()
				var e: Daging = _musuh(a, "daging", c[2])
				e.rakit(Array(c[0], TYPE_STRING, "", null))
				e._ancang(int(c[1]), a)
				var pad: Pad3 = Pad3.new()
				var batas: int = 130
				while not e.kilat and batas > 0:
					_jalan(a, pad, 1)
					batas -= 1
				check(e.kilat, "jurus %d berkilat" % c[1])
				_jalan(a, pad, reaksi)
				pad.gerak = Vector2(1, 0) if cara == "dash" else Vector2.ZERO
				pad.set(cara, true)
				_jalan(a, pad, 1)
				var ayunan: int = e.ayunan
				while e.ayunan == ayunan and e.menyerang() and batas > 0:
					_jalan(a, pad, 1)
					batas -= 1
				equal(a.pemain.hidup, 100, "jurus %d, reaksi %d, %s" % [c[1], reaksi, cara])
	return true


## Bentuk dan jurus Daging menurut tulang yang ia punya.
func test_daging_menurut_tulang() -> bool:
	for c: Array in [[[], false, false], [["lengan"], true, false], [["kaki"], false, true], [["kaki", "lengan", "rusuk", "rahang"], true, true]]:
		var d: Daging = Daging.new()
		d.rakit(Array(c[0], TYPE_STRING, "", null))
		equal(d.bersenjata, c[1], "%s: memegang pedang" % str(c[0]))
		equal(d.berdiri, c[2], "%s: berdiri" % str(c[0]))
		equal(d.utuh(), (c[0] as Array).size() == 4, "%s: utuh" % str(c[0]))
	var kosong: Daging = Daging.new()
	kosong.rakit([] as Array[String])
	var rusuk: Daging = Daging.new()
	rusuk.rakit(["rusuk"] as Array[String])
	check(rusuk.nyawa > kosong.nyawa, "dengan rusuk ia lebih tahan")
	return true


func test_harga_dan_untung() -> bool:
	var a: Dunia = _sepi()
	var p: PemainDunia = a.pemain
	for id: String in Cangkok.POTONG_NYAWA:
		p.pasang(id)
		equal(p.nyawa, 100 - int(Cangkok.POTONG_NYAWA[id]), "%s mengurangi nyawa penuh" % id)
		p.pasang("asli_" + Cangkok.slot(id))
	p.pasang("rusuk_balsam")
	check(p.lari < 7.0, "rusuk balsam membuat lari lebih berat")
	equal(p._sesuaikan(100, a), roundi(100.0 * a.luka_dasar * 0.65), "tapi lukanya berkurang")
	p.pasang("rusuk_bilah")
	equal(p._sesuaikan(100, a), roundi(100.0 * a.luka_dasar * 1.25), "rusuk berbilah menambah luka")
	p.pasang("kaki_penggerogot")
	equal(p.lompat_ganda, 0, "kaki penggerogot menghilangkan lompat kedua")
	return true


func test_lengan_gergaji_dan_kait() -> bool:
	var a: Dunia = _sepi()
	(a.pemain as PemainDunia).pasang("lengan_gergaji")
	var e: Musuh = _musuh(a, "bengkak", 1.8)
	var pad: Pad3 = Pad3.new()
	pad.tangkis = true
	_jalan(a, pad, 1)
	check(not a.pemain.menangkis(), "lengan gergaji tidak menangkis")
	_jalan(a, pad, 40)
	check(e.hidup < e.nyawa - 20, "gergajinya berputar dan mengenai berkali-kali")
	a = _sepi()
	(a.pemain as PemainDunia).pasang("lengan_kait")
	e = _musuh(a, "suster", 6.0)
	e.state = Musuh.PULIH
	pad.tangkis = true
	_jalan(a, pad, 60)
	check(e.datar().distance_to(a.pemain.datar()) < 3.2, "kait menarik musuh (%.1f m)" % e.datar().distance_to(a.pemain.datar()))
	return true


func test_perisai_peti() -> bool:
	var a: Dunia = _sepi()
	var p: PemainDunia = a.pemain
	p.pasang("lengan_peti")
	var pad: Pad3 = Pad3.new()
	pad.tangkis = true
	_jalan(a, pad, 3)
	check(p.menahan(), "klik kanan menahan")
	equal(p.terima(30, p.datar() + p.depan() * 2.0, 8.0, a), "lolos", "dari depan tertahan")
	equal(p.hidup, 100, "tanpa luka")
	check(p.terima(30, p.datar() - p.depan() * 2.0, 8.0, a) == "luka", "dari belakang tetap kena")
	return true


func test_kaki_dan_rusuk() -> bool:
	var a: Dunia = _sepi()
	var p: PemainDunia = a.pemain
	p.pasang("kaki_kulit")
	var pad: Pad3 = Pad3.new()
	pad.gerak = Vector2(0, -1)
	var n: int = 0
	var lalu: int = p.state
	for _i: int in 40:
		pad.dash = true
		_jalan(a, pad, 1)
		if p.state == p.DASH and (lalu != p.DASH or p.umur == 0):
			n += 1
		lalu = p.state
	equal(n, 2, "melesat dua kali dalam 40 tick")
	a = _sepi()
	p = a.pemain
	p.pasang("rusuk_bilah")
	var e: Musuh = _musuh(a, "bengkak", 7.0)
	e.tidur = true
	pad = Pad3.new()
	for _i: int in 90:
		pad.tebas = p.umur > 5 or p.state != p.TEBAS
		_jalan(a, pad, 1)
	check(_ada(a, "lontar"), "tebasan ketiga melontarkan bilah")
	check(e.hidup < e.nyawa, "bilahnya mengenai yang jauh")
	a = _sepi()
	p = a.pemain
	p.pasang("rusuk_bengkak")
	e = _musuh(a, "penjaga", 4.6)
	e.tidur = true
	p.taruh(p.letak + Vector3(0, 2.4, 0), 0.0)
	p.di_lantai = false
	pad = Pad3.new()
	pad.tangkis = true
	_jalan(a, pad, 40)
	check(e.hidup < e.nyawa, "hantamannya sampai 4,6 m")
	return true


func test_rahang() -> bool:
	var a: Dunia = _sepi()
	var p: PemainDunia = a.pemain
	p.pasang("rahang_penjepit")
	p.hidup = 40
	var e: Musuh = _musuh(a, "bengkak", 1.8)
	e.limbung(200, a)
	var pad: Pad3 = Pad3.new()
	pad.tebas = true
	_jalan(a, pad, 14)
	equal(p.hidup, 40 + Cangkok.HISAP, "memukul yang limbung memulihkan")
	a = _sepi()
	p = a.pemain
	p.pasang("rahang_lonceng")
	e = _musuh(a, "suster", 1.7)
	var jauh: Musuh = _musuh(a, "kulit", 3.6)
	p.state = p.TANGKIS
	p.umur = 1
	p.hadap = 0.0
	equal(p.terima(10, e.datar(), 6.0, a), "tangkis", "tangkisannya kena")
	equal(jauh.state, Musuh.LIMBUNG, "yang di sekitar ikut limbung")
	return true


# --- Aturan dunia --------------------------------------------------------------------------------

## Pemain di depan monster, menghadap punggungnya bila arah negatif.
func _hadapi(a: Dunia, e: Musuh, jauh: float) -> void:
	var p: Vector2 = e.datar() + e.depan() * jauh
	a.pemain.taruh(Vector3(p.x, e.letak.y, p.y), 0.0)


func test_wilayah_bangun_dan_tidur() -> bool:
	var a: Dunia = Dunia.new()
	(a.pemain as PemainDunia).pedang = true
	(a.pemain as PemainDunia).hitung()
	var e: Musuh = a._anggota("belajar")[0]
	_hadapi(a, e, 1.6)
	var pad: Pad3 = Pad3.new()
	_jalan(a, pad, 2)
	check(a.wilayah["belajar"]["sadar"] and not e.tidur, "yang melihat pemain bangun")
	check(not a.wilayah["lab"]["sadar"], "yang di laboratorium belum tahu")
	e.hidup -= 30
	a.pemain.taruh(Vector3(2.0, Denah.TENGAH, 9.0), 0.0)
	_jalan(a, pad, Dunia.LUPA + 5)
	check(e.tidur and e.hidup == e.nyawa, "ditinggal pergi, ia pulang dan pulih")
	return true


## Yang sedang bekerja bisa didekati dari belakang, tapi tebasan di dekatnya terdengar.
func test_menyadari() -> bool:
	var a: Dunia = Dunia.new()
	for w: Dictionary in Denah.WILAYAH:
		for e: Musuh in a._anggota(w["id"]):
			var lapang: Dictionary = {"kotak": Rect2(-100, -100, 200, 200), "y": e.letak.y}
			_hadapi(a, e, -(float(e.indra[2]) + 0.4))
			a.pemain.state = a.pemain.BEBAS
			check(not a._menyadari(lapang, e), "%s di %s tidak tahu ada yang di belakangnya" % [e.jenis, w["id"]])
			if float(e.indra[3]) > float(e.indra[2]) + 0.4:
				a.pemain.state = a.pemain.TEBAS
				check(a._menyadari(lapang, e), "%s mendengar tebasan" % e.jenis)
				a.pemain.state = a.pemain.BEBAS
			_hadapi(a, e, float(e.indra[2]) - 0.2)
			check(a._menyadari(lapang, e), "%s tahu yang tepat di depannya" % e.jenis)
	return true


## Dibiarkan bekerja setengah menit, tidak ada monster yang tersangkut di perabot atau keluar.
func test_kegiatan() -> bool:
	var a: Dunia = Dunia.new()
	a.kerja_jauh = INF
	a.pemain.taruh(Vector3(2.0, Denah.TENGAH, 9.0), 0.0)
	var pindah: Dictionary = {}
	var pad: Pad3 = Pad3.new()
	for _i: int in 1800:
		a.tick(pad)
		a.kejadian.clear()
		if _i % 30 != 0:
			continue
		for e: Musuh in a.musuh:
			pindah[e] = maxf(pindah.get(e, 0.0), e.letak.distance_to(a.rumah[e][1]))
	var bergerak: int = 0
	for e: Musuh in a.musuh:
		check(e.tidur, "%s belum sadar" % e.jenis)
		check(Dunia._di_dalam(Dunia._denah_wilayah(a.rumah[e][0]), e.letak, 0.6), "%s tetap di %s" % [e.jenis, a.rumah[e][0]])
		bergerak += 1 if float(pindah[e]) > 0.8 else 0
	check(bergerak >= 6, "%d monster berpindah selama bekerja" % bergerak)
	return true


## Daging terlihat sekali di tiap tempat, dan tidak menghentikan pemain.
func test_penampakan() -> bool:
	for l: Dictionary in Denah.LEWAT:
		var a: Dunia = _sepi()
		var c: Vector2 = (l["pemicu"] as Rect2).get_center()
		a.kunci["lab"] = true
		a.pemain.taruh(Vector3(c.x, l["y"], c.y), 0.0)
		var pad: Pad3 = Pad3.new()
		_jalan(a, pad, 2)
		check(a.daging.ada(), "Dagingnya lewat di %s" % l["id"])
		var dari: Vector3 = a.pemain.letak
		pad.gerak = Vector2(0, 1)
		_jalan(a, pad, 20)
		check(a.pemain.letak.distance_to(dari) > 0.5, "pemain tetap bisa jalan")
		pad.gerak = Vector2.ZERO
		_jalan(a, pad, 900)
		check(not a.daging.ada(), "lalu hilang")
		a.pemain.taruh(Vector3(c.x, l["y"], c.y), 0.0)
		_jalan(a, pad, 5)
		check(not a.daging.ada(), "dan tidak terulang")
	return true


## Tiap kematian dicatat, dan tempat mayat berubah karenanya.
func test_dunia_mengingat() -> bool:
	var a: Dunia = _sepi()
	check(not a.berlaku("mati:1") and a.berlaku("!mati:1"), "belum pernah mati")
	for i: int in 5:
		a.pemain.terima(999, a.pemain.datar() + Vector2(1, 0), 1.0, a)
		equal(a.riwayat_mati.size(), i + 1, "kematian ke-%d dicatat" % (i + 1))
		a.gantung_lagi()
		check(a.medan.halang(a.pemain.datar(), 0.3, a.pemain.letak.y + 0.4, a.pemain.letak.y + 1.6) == null, "benda barunya tidak menutupi tempat bangun")
	check(a.berlaku("mati:5&!bebas") and not a.berlaku("mati:5&bebas"), "syarat bisa digabung")
	equal(Kata.catatan(a.riwayat_mati).size() >= 3, true, "murid mencatatnya")
	for id: String in Denah.PERUBAHAN:
		var b: Array = Denah.PERUBAHAN[id].get("benda", [])
		if b.is_empty() or b[3] == Vector3.ZERO:
			continue
		equal(a._ubah.has(id), a.berlaku(Denah.PERUBAHAN[id]["syarat"]), "%s bisa ditabrak hanya saat terlihat" % id)
	return true


## Meja di Rumah Es diputar tiga kali, bongkah di kolam terangkat, lalu dipecahkan.
func test_pasien_kedua_belas() -> bool:
	var a: Dunia = _sepi()
	a.jatuh.clear()
	var di: Dictionary = {}
	for b: Dictionary in Denah.BENDA:
		di[b["id"]] = b["letak"]
	var bongkah: Vector3 = di["bongkah"]
	a.pemain.taruh(Vector3(bongkah.x, Denah.TENGAH, bongkah.z - 1.6), PI)
	check(a.sasaran().get("id", "") != "bongkah", "bongkahnya belum ada")
	var meja: Vector3 = di["meja_putar"]
	for i: int in Dunia.PUTARAN:
		a.pemain.taruh(Vector3(meja.x - 1.6, Denah.LUAR_Y, meja.z), 0.0)
		equal(a.kerjakan(a.sasaran()), "putar", "putaran ke-%d" % (i + 1))
	check(a.sasaran().get("id", "") != "meja_putar", "sesudah itu mejanya tidak bisa diputar lagi")
	a.pemain.taruh(Vector3(bongkah.x, Denah.TENGAH, bongkah.z - 1.6), PI)
	equal(a.kerjakan(a.sasaran()), "pecah", "esnya dipecahkan")
	check(a.bebas and _ada(a, "bongkah_pecah"), "Pasien Kedua Belas bebas")
	for t: Dictionary in Denah.TOKOH:
		if t["id"] == "pasien":
			a.pemain.taruh((t["letak"] as Vector3) + Vector3(-0.6, 0, -1.2), 0.0)
	equal(a.sasaran().get("id", ""), "pasien", "dan bisa diajak bicara")
	equal(a.temui_pasien(), "baju", "ia belum bisa menulis, dan minta bajunya")
	check(a.tahu.has("baju") and a.surat.is_empty(), "pemain jadi tahu, tetapi belum dapat surat")
	var baju: Vector3 = di["baju_dua_belas"]
	a.pemain.taruh(Vector3(baju.x + 0.9, Denah.LUAR_Y, baju.z), 0.0)
	equal(a.kerjakan(a.sasaran()), "baju", "bajunya diambil dari Rumah Cuci")
	check(a.baju and a.sasaran().get("id", "") != "baju_dua_belas", "dan tidak bisa diambil dua kali")
	a.gantung_lagi()
	check(a.bebas and a.baju, "keduanya tetap sesudah pemain mati")
	equal(a.temui_pasien(), "surat", "bajunya dipakai, kesaksiannya ditulis")
	check(a.berbaju and a.surat.has("kesaksian"), "suratnya di tangan pemain")
	equal(a.temui_pasien(), "", "sesudah itu ia hanya bercerita")
	return true


func test_pintu_dua_arah() -> bool:
	var a := _sepi()
	var pad := Pad3.new()
	for id: String in Denah.PINTU:
		if id == "gerbang":
			continue
		var d := Denah.pintu(id)
		var pusat: Vector2 = d["pusat"]
		var normal := Vector2.DOWN if d["sumbu"] == "x" else Vector2.RIGHT
		a.buka_pintu(id)
		for arah: Vector2 in [normal, -normal]:
			var awal := pusat - arah * 0.65
			a.pemain.taruh(Vector3(awal.x, d["y"], awal.y), 0)
			pad.gerak = arah
			for i: int in 12:
				a.tick(pad)
			equal(a.pintu_terakhir, id, "melewati %s" % id)
			check(Vector2(a.titik_bangun.x, a.titik_bangun.z).distance_to(pusat) < 1.5, "dekat %s" % id)
			check(Vector2(-sin(a.arah_bangun), -cos(a.arah_bangun)).dot(arah) > 0.99, "arah lewat %s" % id)
			var t := a.titik_bangun
			var kaki := Vector2(t.x, t.z)
			# Ketinggian Vector3 membulatkan 4,52 m sedikit ke bawah.
			var lantai := a.medan.lantai(kaki, a.pemain.jari, t.y + 0.1)
			check(is_equal_approx(lantai, t.y), "menapak %s" % id)
			check(a.medan.halang(kaki, a.pemain.jari, lantai, lantai + a.pemain.tinggi) == null, "ruang bebas %s" % id)
	return true


func test_mati_lalu_bangun() -> bool:
	var a: Dunia = Dunia.new()
	var p: PemainDunia = a.pemain
	p.pedang = true
	a.kunci["lab"] = true
	a.buka_pintu("lab")
	p.pasang("kaki_kulit")
	p.terima(999, p.datar() + Vector2(1, 0), 1.0, a)
	check(p.mati(), "mati")
	a.gantung_lagi()
	p = a.pemain
	check(p.letak == Denah.MULAI and p.hidup == 100, "bangun lagi di tempat mayat")
	check(p.pedang and a.kunci.has("lab") and a.pintu["lab"]["buka"], "pedang, kunci, dan pintu tetap")
	check(p.cangkok.is_empty(), "cangkokannya hilang")
	check(a._anggota("belajar").size() == 2, "monsternya kembali")
	p.taruh(Vector3(2, Denah.TENGAH, -2), 0)
	var pad := Pad3.new()
	pad.gerak = Vector2.UP
	for i: int in 18:
		a.tick(pad)
	equal(a.pintu_terakhir, "lab", "melewati pintu lab")
	p.terima(999, p.datar() + Vector2(1, 0), 1.0, a)
	check(p.mati(), "mati di lab")
	a.gantung_lagi()
	equal(Denah.ruang(a.pemain.letak), "lab", "bangun di dalam lab")
	check(a.pemain.bersenjata and a.pemain.kebal > 0, "langsung siap dan aman sejenak")
	return true


## Kedua bos muncul pada waktunya, menjatuhkan kuncinya, dan pagarnya membuka.
func test_bos_dan_gerbang() -> bool:
	var a: Dunia = Dunia.new()
	(a.pemain as PemainDunia).pedang = true
	(a.pemain as PemainDunia).hitung()
	a.pemain.taruh(Vector3(3.0, Denah.ATAS, 5.0), PI * 0.5)
	var pad: Pad3 = Pad3.new()
	_jalan(a, pad, 3)
	var bos: Array[Musuh] = a._anggota("aula")
	equal(bos.size(), 1, "Kepala Ahli Bedah datang")
	check(not a._pagar.is_empty(), "jalan keluarnya tertutup")
	bos[0].terima(99999, 0, Vector2.ZERO, 0.0, a)
	_jalan(a, pad, 40)
	check(a._pagar.is_empty() and a.bos_kalah.has("aula"), "jalannya terbuka lagi")
	a.pemain.taruh(Vector3(2.0, Denah.TENGAH, 38.0), PI)
	_jalan(a, pad, 3)
	equal(a._anggota("gerbang").size(), 0, "tanpa kunci gerbang, dagingnya belum datang")
	a.kunci["gerbang"] = true
	_jalan(a, pad, 3)
	equal(a._anggota("gerbang").size(), 0, "selama gerbangnya masih dirantai kota, ia juga belum datang")
	a.lonceng = true
	_jalan(a, pad, 3)
	bos = a._anggota("gerbang")
	equal(bos.size(), 1, "Daging Lo menunggu di gerbang")
	return true


func test_kunci_dan_pintu() -> bool:
	var a: Dunia = Dunia.new()
	a.pemain.taruh(Vector3(-8.9, 0.0, 3.4), 0.0)
	var s: Dictionary = a.sasaran()
	equal(s.get("id", ""), "mayat", "kunci di leher mayat bisa diambil")
	a.pemain.taruh(Vector3(-2.8, 0.0, 7.0), 0.0)
	equal(a.kerjakan(a.sasaran()), "terkunci", "pintu menolak tanpa kunci")
	a.kunci["mayat"] = true
	equal(a.kerjakan(a.sasaran()), "buka", "dan terbuka dengan kunci")
	return true
