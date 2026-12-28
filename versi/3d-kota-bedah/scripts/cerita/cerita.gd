extends "res://versi/3d-kota-bedah/scripts/latihan3.gd"
## Permainan cerita: empat tempat berurutan, dari alas pajangan sampai gerbang keluar.
## Bertarung, kamera, dan efeknya sama dengan ruang latihan. Berkas ini hanya mengurus
## perpindahan tempat, percakapan, pintu, dan akhir cerita.

const Naskah := preload("res://versi/3d-kota-bedah/scripts/cerita/naskah.gd")

enum { PEMBUKA, MAIN, BICARA, PINDAH, PENUTUP, TAMAT }

const RAIH: float = 2.0
const GELAP_LAJU: float = 1.9
const HURUF: float = 46.0
## Penampakan daging: lama jatuhnya dari langit-langit, lalu laju merangkaknya.
const HANTU_JATUH: float = 1.4
const HANTU_LAJU: float = 3.4

## Diisi sebelum masuk pohon simpul bila ingin mulai dari tempat lain.
var tempat: String = "galeri"
var babak: int = PEMBUKA
## Tekanan tombol periksa, berlaku satu tick.
var pakai: bool = false
var punya_pedang: bool = false
var punya_kunci: bool = false
var mati_ke: int = 0
var detik: float = 0.0
var hancur_semua: int = 0
var _denah: GDScript = null
var _tuju: String = ""
var _pudar: float = 0.0
var _bicara: Dictionary = {}
var _halaman: int = 0
var _huruf: float = 0.0
var _pernah: Dictionary = {}
var _tokoh: Dictionary = {}
var _kunci_di: Vector3 = Vector3.INF
var _kunci_benda: MeshInstance3D = null
var _pintu: float = 0.0
var _pagar: Node3D = null
var _pagar_u: float = 0.0
var _hantu: Peraga = null
## Detik sejak penampakannya mulai. -1: belum pernah di tempat ini.
var _hantu_t: float = -1.0
var _hantu_dari: Vector3 = Vector3.ZERO
var _hantu_ke: Vector3 = Vector3.ZERO
var _t: float = 0.0
var _kamera_u: float = 0.0
var _kamera_untuk: String = ""
var _kamera_kepala: float = 1.52
## Pemandangan di balik tulisan pembuka dan penutup, namanya, dan lama tampilnya.
var _luar: Latar = null
var _luar_nama: String = ""
var _luar_t: float = 0.0


func _ready() -> void:
	super._ready()
	if not manual and DisplayServer.get_name() != "headless":
		get_window().title = "The Hollow Vow"
	papan.cerita = true
	papan.tombol = papan.tombol.duplicate()
	papan.tombol[8] = ["R", "ulang dari titik bangun saat jeda atau mati"]
	papan.petunjuk = 0.0
	papan.gelap = 1.0
	_isi_tempat()
	if babak == PEMBUKA:
		_mulai_halaman({"kata": Naskah.PEMBUKA, "nama": "", "layar": true})


# --- Tempat ------------------------------------------------------------------------

func _buat_arena() -> Arena:
	_denah = load(Naskah.ISI[tempat][0])
	var a: Arena = Arena.new(_denah)
	a.setel(Naskah.ISI[tempat])
	# Musuh di tempat yang lebih jauh lebih sering merangkai serangannya.
	a.gelombang = Naskah.TEMPAT.find(tempat) * 2
	a.pemain.bersenjata = punya_pedang
	return a


func _buat_panggung() -> Node3D:
	return (load(Naskah.ISI[tempat][1]) as GDScript).new()


func _perlu() -> Array[String]:
	return []


## Yang ada di tempat ini selain bangunannya: tokoh cerita dan musuh yang akan datang.
func _isi_tempat() -> void:
	for id: String in _tokoh:
		_simpan(id, _tokoh[id][0])
	_tokoh.clear()
	# Pemain bisa pindah tempat sebelum penampakannya selesai.
	if _hantu != null:
		_simpan("daging", _hantu)
		_hantu = null
	_hantu_t = -1.0
	var isi: Dictionary = _denah.get_script_constant_map()
	for t: Dictionary in isi.get("TOKOH", []):
		var p: Peraga = _ambil(t["id"])
		p.rangka.position = t["letak"]
		p.rangka.rotation.y = float(t["hadap"])
		p.rangka.pasang(p.tokoh.gerak("diam", 0.0, 0.0))
		_tokoh[t["id"]] = [p, t]
	_atur_titipan()
	# Model disiapkan selagi layar masih gelap, supaya tidak tersendat saat bertarung.
	var perlu: Dictionary = {}
	for k: Dictionary in isi.get("PERTEMUAN", []):
		for g: Array in k["gelombang"]:
			var hitung: Dictionary = {}
			for m: Array in g:
				hitung[m[0]] = int(hitung.get(m[0], 0)) + 1
				perlu[m[0]] = maxi(int(perlu.get(m[0], 0)), int(hitung[m[0]]))
	if perlu.has("daging"):
		perlu["daging_berdiri"] = 1
	if isi.has("PENAMPAKAN"):
		perlu["daging"] = maxi(1, int(perlu.get("daging", 0)))
	for nama: String in perlu:
		var siap: Array[Peraga] = []
		for _i: int in int(perlu[nama]):
			siap.append(_ambil(nama))
		for p: Peraga in siap:
			_simpan(nama, p)
	_pintu = 0.0
	_kunci_di = Vector3.INF
	if _kunci_benda != null:
		_kunci_benda.queue_free()
		_kunci_benda = null
	_hapus_pagar()
	peraga.rangka.bagian["pedang"].visible = punya_pedang
	papan.tujuan = _tujuan()
	_t = 0.0


## Pedang pemain dititipkan ke Juru Bendera sampai diserahkan, jadi tidak pernah ada dua.
func _atur_titipan() -> void:
	for id: String in _tokoh:
		var bagian: Dictionary = (_tokoh[id][0] as Peraga).rangka.bagian
		if bagian.has("titipan"):
			(bagian["titipan"] as Node3D).visible = not punya_pedang


## Tokoh cerita dan penampakan tidak ada di kolam, jadi ditambahkan di sini supaya ikut
## menyesuaikan saat ukuran jendela berubah.
func _semua_bahan() -> Array[ShaderMaterial]:
	var semua: Array[ShaderMaterial] = super._semua_bahan()
	for id: String in _tokoh:
		semua.append((_tokoh[id][0] as Peraga).rangka.bahan)
	if _hantu != null:
		semua.append(_hantu.rangka.bahan)
	return semua


func pindah_ke(nama: String) -> void:
	_tuju = nama
	babak = PINDAH


func _muat() -> void:
	var hidup: int = Pemain.NYAWA if _tuju == tempat or _tuju == "galeri" else arena.pemain.hidup
	tempat = _tuju
	_kosongkan()
	efek.bersihkan()
	panggung.free()
	arena = _buat_arena()
	arena.pemain.hidup = mini(Pemain.NYAWA, hidup + 30)
	efek.medan = arena.medan
	papan.arena = arena
	panggung = _buat_panggung()
	_dunia.add_child(panggung)
	_dunia.move_child(panggung, 0)
	panggung.siapkan()
	panggung.add_child(Latar.new().untuk(panggung))
	_atur_grafik()
	_isi_tempat()
	_atur_layar()
	peraga.rangka.visible = true
	peraga.rangka.pasang(Peraga.Gerak.siaga(0.0))
	kamera.pasang_di(arena.pemain.letak, arena.pemain.hadap)
	papan.umumkan(str(_denah.get_script_constant_map()["NAMA"]).to_upper(), 3.2)
	babak = MAIN


func _tujuan() -> String:
	var k: String = tempat
	if tempat == "galeri" and punya_pedang:
		k = "galeri_pedang"
	elif tempat == "lorong" and punya_kunci:
		k = "lorong_kunci"
	elif tempat == "teater" and arena.beres():
		k = "teater_bebas"
	return Naskah.TUJUAN[k]


## Pintu keluar boleh dilewati.
func terbuka() -> bool:
	match tempat:
		"galeri":
			return punya_pedang
		"lorong":
			return arena.beres() and punya_kunci
	return arena.beres()


# --- Tombol --------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if manual:
		return
	if event is InputEventKey and event.is_pressed() and not event.is_echo() and (event as InputEventKey).physical_keycode in [KEY_E, KEY_ENTER, KEY_F]:
		pakai = true
	elif event is InputEventJoypadButton and event.is_pressed() and (event as InputEventJoypadButton).button_index in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_LEFT_STICK]:
		pakai = true
	super._input(event)


## R hanya berlaku saat mati atau jeda, supaya tidak menghapus perjalanan tanpa sengaja.
func ulang() -> void:
	if babak != MAIN or (not arena.pemain.mati() and not jeda):
		return
	if jeda:
		_atur_jeda(false)
	_gantung_lagi()


## Ulang pertemuan di ruang ini saja, dengan pedang dan ingatan percakapan tetap.
func _gantung_lagi() -> void:
	mati_ke += 1
	papan.petunjuk = 0.0
	papan.ajakan = ""
	pindah_ke(tempat)


# --- Percakapan ------------------------------------------------------------------------

## Selama membaca, permainannya berhenti. Pemain yang datang sambil berlari ikut dihentikan.
## Kalau tidak, ia terus berlari di tempat dan bergetar di antara dua tick terakhirnya.
func _diamkan_pemain() -> void:
	var p: Pemain = arena.pemain
	if p.mati():
		return
	p.taruh(p.letak, p.hadap)
	p.state = Pemain.BEBAS
	p.mendarat = 99


func _mulai_halaman(isi: Dictionary) -> void:
	_diamkan_pemain()
	_bicara = isi
	_kamera_untuk = ""
	_halaman = 0
	_huruf = 0.0
	papan.halaman = {"nama": isi["nama"], "teks": isi["kata"][0], "layar": isi.get("layar", false), "tampak": 0}


func _lanjut_halaman() -> void:
	var kata: String = _bicara["kata"][_halaman]
	if _huruf < float(kata.length()):
		_huruf = float(kata.length())
		return
	_halaman += 1
	_huruf = 0.0
	if _halaman < (_bicara["kata"] as Array).size():
		papan.halaman["teks"] = _bicara["kata"][_halaman]
		papan.halaman["tampak"] = 0
		return
	var selesai: Dictionary = _bicara
	_bicara = {}
	papan.halaman = {}
	_selesai_bicara(selesai)


func _selesai_bicara(isi: Dictionary) -> void:
	if babak == PEMBUKA:
		babak = MAIN
		papan.umumkan("THE HOLLOW VOW", 3.4)
		papan.petunjuk = 9.0
		return
	if babak == PENUTUP:
		babak = TAMAT
		return
	babak = MAIN
	if isi.get("id", "") == "juru_bendera" and not punya_pedang:
		punya_pedang = true
		arena.pemain.bersenjata = true
		peraga.rangka.bagian["pedang"].visible = true
		_atur_titipan()
		efek.bintang(arena.pemain.letak + Vector3(0, 1.1, 0), 1.0)
		papan.petunjuk = 14.0
		papan.umumkan("PEDANGMU KEMBALI", 2.0)
		_tampakkan_daging()
	papan.tujuan = _tujuan()


## Benda atau tokoh terdekat yang bisa diperiksa: {id, letak, tokoh}.
func sasaran() -> Dictionary:
	var pilih: Dictionary = {}
	var dekat: float = RAIH
	var isi: Dictionary = _denah.get_script_constant_map()
	for daftar: String in ["BENDA", "TOKOH"]:
		for b: Dictionary in isi.get(daftar, []):
			var di: Vector3 = b["letak"]
			var d: float = Vector2(di.x, di.z).distance_to(arena.pemain.datar()) - (0.6 if daftar == "TOKOH" else 0.0)
			if d < dekat and absf(di.y - arena.pemain.letak.y) < 2.4:
				dekat = d
				pilih = {"id": b["id"], "letak": di, "tokoh": daftar == "TOKOH"}
	return pilih


func _periksa(b: Dictionary) -> void:
	var id: String = b["id"]
	var kunci: String = "%s_%s" % [id, tempat]
	var kata: Array = []
	if b["tokoh"]:
		if id == "juru_bendera" and mati_ke > 0 and not punya_pedang:
			kata = Naskah.KEMBALI[(mati_ke - 1) % Naskah.KEMBALI.size()]
		elif id == "penggali" and tempat == "lorong" and not arena.beres():
			kata = Naskah.dialog("penggali", "belum", _pernah.has("penggali_belum"))
			kunci = "penggali_belum"
		else:
			kata = Naskah.dialog(id, tempat, _pernah.has(kunci))
	else:
		kata = Naskah.BENDA.get(id, [])
	if kata.is_empty():
		return
	_pernah[kunci] = true
	babak = BICARA
	_mulai_halaman({"kata": kata, "nama": Naskah.nama(id), "id": id, "tokoh": b["tokoh"], "letak": b["letak"]})


# --- Putaran -----------------------------------------------------------------------------

func langkah(p: Pad) -> void:
	var tekan: bool = pakai
	pakai = false
	match babak:
		PEMBUKA, PENUTUP:
			if tekan or p.lompat or p.tebas:
				_lanjut_halaman()
			return
		BICARA:
			if tekan or p.lompat or p.tebas:
				_lanjut_halaman()
			return
		TAMAT:
			if (tekan or p.lompat or p.tebas) and papan.gelap > 0.95:
				_dari_awal()
			return
		PINDAH:
			return
	detik += 1.0 / 60.0
	_tick += 1
	if arena.pemain.mati():
		if (tekan or p.lompat) and papan.mati_sejak > 0.9:
			_gantung_lagi()
			return
	arena.tick(p)
	for k: Dictionary in arena.kejadian:
		_tanggapi(k)
		_tanggapi_cerita(k)
	arena.kejadian.clear()
	if arena.pemain.mati():
		return
	var b: Dictionary = sasaran() if arena.bertarung < 0 and arena.musuh.is_empty() else {}
	papan.ajakan = "" if b.is_empty() else ("Bicara" if b["tokoh"] else "Periksa")
	if tekan and not b.is_empty() and arena.pemain.di_lantai:
		_periksa(b)
		papan.ajakan = ""
		return
	if _kunci_di.is_finite() and arena.pemain.letak.distance_to(_kunci_di) < 1.3:
		punya_kunci = true
		_kunci_di = Vector3.INF
		_kunci_benda.queue_free()
		_kunci_benda = null
		efek.bintang(arena.pemain.letak + Vector3(0, 1.2, 0), 0.9)
		papan.umumkan("KUNCI TEATER", 2.2)
		papan.tujuan = _tujuan()
	_cek_pintu()


func _cek_pintu() -> void:
	var isi: Dictionary = _denah.get_script_constant_map()
	var di: Vector3 = isi["KELUAR"]
	var d: float = Vector2(di.x, di.z).distance_to(arena.pemain.datar())
	if d > float(isi["KELUAR_LEBAR"]) * 0.5 + 0.7:
		return
	if not terbuka():
		papan.umumkan(Naskah.TERKUNCI[tempat], 1.2, true)
		return
	if d > 1.5:
		return
	var ke: int = Naskah.TEMPAT.find(tempat) + 1
	if ke < Naskah.TEMPAT.size():
		pindah_ke(Naskah.TEMPAT[ke])
	elif arena.pemain.di_lantai:
		# Yang masuk gerbang sambil melompat ditunggu menapak dulu. Kalau tidak, ia
		# menggantung di udara selama layarnya menggelap.
		babak = PENUTUP
		_mulai_halaman({"kata": Naskah.PENUTUP, "nama": "", "layar": true})


func _tanggapi_cerita(k: Dictionary) -> void:
	match str(k["jenis"]):
		"pagar_tutup":
			_buat_pagar(k["pagar"])
			kamera.guncang = 0.4
		"pagar_buka":
			_hapus_pagar()
			papan.umumkan("Jalannya terbuka", 1.6, true)
			papan.tujuan = _tujuan()
			if tempat == "bangsal" and int(k["nomor"]) == 0:
				_tampakkan_daging()
		"hancur":
			hancur_semua += 1
			if (k["siapa"] as Musuh).jenis == "kepala_ahli" and not punya_kunci:
				_jatuhkan_kunci(k["letak"])


func _dari_awal() -> void:
	mati_ke = 0
	detik = 0.0
	hancur_semua = 0
	punya_pedang = false
	punya_kunci = false
	_pernah.clear()
	pindah_ke("galeri")


# --- Benda yang dibuat program ----------------------------------------------------------

## Jeruji besi yang naik dari lantai selama bertarung.
func _buat_pagar(isi: Array) -> void:
	_hapus_pagar()
	_pagar = Node3D.new()
	_dunia.add_child(_pagar)
	for g: Array in isi:
		var u: Vector2 = g[1]
		var a: Adonan = Adonan.new()
		var panjang: bool = u.x >= u.y
		var lebar: float = maxf(u.x, u.y)
		var n: int = maxi(3, roundi(lebar / 0.42))
		for i: int in n + 1:
			var t: float = (float(i) / float(n) - 0.5) * lebar
			var p: Vector3 = Vector3(t, 0, 0) if panjang else Vector3(0, 0, t)
			a.pakai(Adonan.Sel.POLOS, Color(0.3, 0.31, 0.36, 0.0), 1.0)
			a.batang(p, p + Vector3(0, 2.7 + 0.12 * float(i % 2), 0), [[0.0, 0.035], [0.86, 0.032], [0.89, 0.06], [1.0, 0.003]], 4, [0.5, 1.0, 1.2, 1.3])
		for y: float in [0.5, 1.5, 2.3]:
			var s: Vector3 = Vector3(lebar * 0.5, 0, 0) if panjang else Vector3(0, 0, lebar * 0.5)
			a.pakai(Adonan.Sel.POLOS, Color(0.24, 0.24, 0.29, 0.0), 1.0)
			a.batang(Vector3(0, y, 0) - s, Vector3(0, y, 0) + s, [[0.0, 0.03], [1.0, 0.03]], 4)
		var m: MeshInstance3D = MeshInstance3D.new()
		m.mesh = a.jadi()
		m.material_override = panggung.bahan
		m.position = Vector3((g[0] as Vector2).x, 0, (g[0] as Vector2).y)
		_pagar.add_child(m)
	_pagar_u = 0.0


func _hapus_pagar() -> void:
	if _pagar != null:
		_pagar.queue_free()
		_pagar = null


func _jatuhkan_kunci(di: Vector3) -> void:
	_kunci_di = di + Vector3(0, 0.7, 0)
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color(0.95, 0.72, 0.3, 0.5), 1.0)
	a.batang(Vector3(0, -0.2, 0), Vector3(0, 0.12, 0), [[0.0, 0.022], [1.0, 0.022]], 5)
	for y: float in [-0.19, -0.11]:
		a.balok(Vector3(0.055, y, 0), Vector3(0.09, 0.035, 0.03))
	for i: int in 8:
		var s: float = TAU * float(i) / 8.0
		var t: float = TAU * float(i + 1) / 8.0
		a.batang(Vector3(cos(s) * 0.09, 0.2 + sin(s) * 0.09, 0), Vector3(cos(t) * 0.09, 0.2 + sin(t) * 0.09, 0), [[0.0, 0.02], [1.0, 0.02]], 4)
	_kunci_benda = MeshInstance3D.new()
	_kunci_benda.mesh = a.jadi()
	_kunci_benda.material_override = efek.bahan_nyala
	_dunia.add_child(_kunci_benda)
	_kunci_benda.position = _kunci_di


## Dagingnya jatuh dari langit-langit seperti kain basah, lalu merangkak pergi lewat
## celah pintu keluar. Hanya sekali per tempat.
func _tampakkan_daging() -> void:
	var isi: Dictionary = _denah.get_script_constant_map()
	if not isi.has("PENAMPAKAN") or _hantu_t >= 0.0:
		return
	_hantu_dari = isi["PENAMPAKAN"][0]
	_hantu_ke = isi["PENAMPAKAN"][1]
	_hantu = _ambil("daging")
	_hantu_t = 0.0
	_gambar_hantu(0.0)


# --- Gambar --------------------------------------------------------------------------------

func gambar(dt: float, frak: float) -> void:
	_t += dt
	if panggung.has_method("perbarui"):
		panggung.perbarui(_t)
	_gambar_pudar(dt)
	_gambar_halaman(dt)
	for id: String in _tokoh:
		_gambar_tokoh(id, dt)
	_gambar_hantu(dt)
	if _pagar != null:
		_pagar_u = minf(1.0, _pagar_u + dt * 3.4)
		_pagar.position.y = -2.9 * (1.0 - _pagar_u) * (1.0 - _pagar_u)
	if _kunci_benda != null:
		_kunci_benda.position = _kunci_di + Vector3(0, sin(_t * 2.6) * 0.08, 0)
		_kunci_benda.rotation.y = _t * 1.8
	if panggung.has_method("buka_pintu"):
		var dekat: bool = terbuka() and arena.pemain.letak.distance_to(_denah.get_script_constant_map()["KELUAR"]) < 6.5
		var lalu: float = _pintu
		_pintu = move_toward(_pintu, 1.0 if dekat else 0.0, dt * 1.1)
		if _pintu != lalu:
			panggung.buka_pintu(smoothstep(0.0, 1.0, _pintu))
	super.gambar(dt, frak)
	if babak == BICARA and _bicara.get("tokoh", false):
		_kamera_bicara(dt)
	_gambar_luar(dt)


func _gambar_pudar(dt: float) -> void:
	match babak:
		PEMBUKA:
			papan.gelap = 1.0
		PINDAH:
			papan.gelap = minf(1.0, papan.gelap + dt * GELAP_LAJU)
			if papan.gelap >= 1.0:
				_muat()
		PENUTUP:
			papan.gelap = minf(1.0, papan.gelap + dt * 0.5)
		TAMAT:
			papan.gelap = 1.0
			papan.tamat = "%d menit %02d detik   Dibongkar %d   Bangun lagi %d kali" % [int(detik) / 60, int(detik) % 60, hancur_semua, mati_ke]
			return
		_:
			papan.gelap = maxf(0.0, papan.gelap - dt * GELAP_LAJU * 0.6)
	papan.tamat = ""


func _gambar_halaman(dt: float) -> void:
	if _bicara.is_empty():
		return
	_huruf += dt * HURUF
	papan.halaman["tampak"] = int(_huruf)


## Di balik tulisan pembuka dan penutup ada pemandangan: di luar gedung, atau di teater yang
## baru saja ditinggalkan. Kameranya dipinjam selama layarnya gelap. Begitu bermain lagi,
## kamera.perbarui() mengembalikannya sendiri.
func _gambar_luar(dt: float) -> void:
	var nama: String = ""
	if papan.gelap >= 1.0:
		if babak == PEMBUKA:
			nama = Latar.PEMBUKA[mini(_halaman, Latar.PEMBUKA.size() - 1)]
		elif babak == PENUTUP or babak == TAMAT:
			nama = Latar.PENUTUP[mini(_halaman, Latar.PENUTUP.size() - 1)]
	if nama == "":
		papan.luar = 0.0
		_luar_nama = ""
		if _luar != null:
			_luar.visible = false
		return
	if _luar == null:
		_luar = Latar.new()
		_dunia.add_child(_luar)
		_luar.untuk_layar()
	if nama != _luar_nama:
		# Berganti pemandangan selalu lewat hitam.
		_luar_nama = nama
		_luar_t = 0.0
		papan.luar = 0.0
		_luar.visible = Latar.LAYAR.has(nama)
		if _luar.visible:
			_luar.ganti(nama)
	_luar_t += dt
	papan.luar = minf(1.0, papan.luar + dt)
	kamera.transform = Latar.mata(_luar_t, nama)
	kamera.fov = Latar.DALAM_FOV if Latar.DALAM.has(nama) else Latar.LAYAR_FOV


func _gambar_tokoh(id: String, dt: float) -> void:
	var p: Peraga = _tokoh[id][0]
	var t: Dictionary = _tokoh[id][1]
	var bicara: bool = babak == BICARA and _bicara.get("id", "") == id
	var ke: Vector3 = arena.pemain.letak - (t["letak"] as Vector3)
	var jauh: float = Vector2(ke.x, ke.z).length()
	var tuju: float = float(t["hadap"])
	var beda: float = angle_difference(tuju, atan2(-ke.x, -ke.z))
	if id == "juru_bendera":
		_gambar_juru_bendera(p, bicara, rad_to_deg(beda) if jauh < 7.0 else 0.0, dt)
		return
	p.tokoh_diam("tawar" if bicara else "diam", 0.5 + 0.5 * sin(_t * 1.2) if bicara else 0.0, dt)
	if jauh < 6.0:
		var toleh: float = t.get("toleh", 1.2)
		tuju += clampf(beda, -toleh, toleh)
	p.rangka.rotation.y = lerp_angle(p.rangka.rotation.y, tuju, 1.0 - exp(-dt * 4.0))


## Kakinya dibaut, jadi hanya kepalanya yang mengikuti pemain. Pedangnya disodorkan di
## dua halaman terakhir, atau di halaman terakhir bila ucapannya pendek.
func _gambar_juru_bendera(p: Peraga, bicara: bool, toleh: float, dt: float) -> void:
	var gerak: String = "diam"
	var u: float = 0.0
	if bicara:
		var banyak: int = (_bicara["kata"] as Array).size()
		var beri: int = banyak - (2 if banyak > 2 else 1)
		if punya_pedang or _halaman < beri:
			gerak = "bicara"
			u = fposmod(_t * 1.4, 1.0) if _huruf < float((_bicara["kata"][_halaman] as String).length()) else 0.0
		else:
			gerak = "beri"
			u = minf(1.0, _huruf / 92.0) if _halaman == beri else 1.0
	p.tokoh_diam(gerak + ("_lepas" if punya_pedang else ""), u, dt, 8.0, clampf(toleh, -62.0, 62.0))


func _gambar_hantu(dt: float) -> void:
	if _hantu == null:
		return
	var r: Rangka = _hantu.rangka
	var ke: Vector3 = _hantu_ke - _hantu_dari
	var lalu: float = _hantu_t / HANTU_JATUH
	_hantu_t += dt
	var u: float = _hantu_t / HANTU_JATUH
	r.rotation.y = atan2(-ke.x, -ke.z)
	if u < 1.0:
		r.position = _hantu_dari + Vector3(0, 3.4 * (1.0 - smoothstep(0.0, 0.26, u)), 0)
		r.pasang(_hantu.tokoh.gerak("datang", u, _t))
		r.goyang(dt)
		if lalu < 0.36 and u >= 0.36:
			efek.hambur(_hantu_dari + Vector3(0, 0.15, 0), 26, Efek.MERAH, 3.0, Vector3(0, 0.5, 0), 0.07, 0.7, 1.6)
			efek.kepul(_hantu_dari, 8, 1.8, 0.15)
		return
	var maju: float = (_hantu_t - HANTU_JATUH) * HANTU_LAJU / ke.length()
	if maju >= 1.0:
		efek.hambur(_hantu_ke + Vector3(0, 0.25, 0), 22, Efek.MERAH, 2.4, Vector3(0, 0.6, 0), 0.07, 0.8, 1.6)
		_simpan("daging", _hantu)
		_hantu = null
		return
	r.position = _hantu_dari + ke * maju
	_hantu.fase = fposmod(_hantu.fase + dt * HANTU_LAJU / _hantu.panjang_langkah, 1.0)
	_hantu.tokoh_diam("jalan", _hantu.fase, dt, 30.0)


## Saat bicara kamera turun ke samping bahu pemain dan menatap lawan bicaranya.
func _kamera_bicara(dt: float) -> void:
	var o: Vector3 = _bicara["letak"]
	var p: Vector3 = arena.pemain.letak
	var ke: Vector3 = Vector3(o.x - p.x, 0, o.z - p.z).normalized()
	var samping: Vector3 = ke.cross(Vector3.UP)
	if _kamera_untuk != _bicara["id"]:
		# Setinggi kepala lawan bicaranya, supaya muka yang bungkuk tidak tertutup kotak
		# dialog. Diukur sekali saja, supaya kameranya tidak ikut mengangguk.
		var kepala: Node3D = (_tokoh[_bicara["id"]][0] as Peraga).rangka.bagian["kepala"]
		_kamera_kepala = clampf(kepala.global_position.y - o.y, 0.9, 1.7)
	var mata: Vector3 = o - ke * 1.75 + samping * 0.55 + Vector3(0, _kamera_kepala + 0.1, 0)
	var lihat: Vector3 = o + Vector3(0, _kamera_kepala - 0.16, 0) - samping * 0.12
	_kamera_u = minf(1.0, _kamera_u + dt * 1.8) if _kamera_untuk == _bicara["id"] else 0.0
	_kamera_untuk = _bicara["id"]
	var tuju: Transform3D = Transform3D(Basis.looking_at(lihat - mata), mata)
	kamera.transform = kamera.transform.interpolate_with(tuju, smoothstep(0.0, 1.0, _kamera_u))
	kamera.fov = lerpf(kamera.fov, 48.0, smoothstep(0.0, 1.0, _kamera_u))
