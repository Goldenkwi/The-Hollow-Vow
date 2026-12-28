extends Control
## Tulisan dan tanda di layar: tengkorak sebagai nyawa, darah musuh, dan petunjuk.

const PixelFont := preload("res://scripts/view/pixel_font.gd")
const Arena := preload("res://versi/3d-kota-bedah/scripts/sim/arena.gd")
const Musuh := preload("res://versi/3d-kota-bedah/scripts/sim/musuh.gd")
const Pemain := preload("res://versi/3d-kota-bedah/scripts/sim/pemain.gd")

const TULANG: Color = Color("ebe1c8")
const REDUP: Color = Color("7a6b5d")
const TINTA: Color = Color("121014")
const MERAH: Color = Color("b8282f")
const EMAS: Color = Color("d9a441")
const TOMBOL: Array = [
	["WASD", "lari"], ["Mouse / panah", "putar kamera"], ["Klik kiri / J", "tebas, tekan berulang untuk rangkaian 3"],
	["Klik kanan / K", "tangkis; di udara jadi hantaman"], ["Spasi", "lompat, dua kali untuk salto"], ["Shift / L", "melesat, bisa memotong apa saja"],
	["Tab / Q", "kunci musuh"], ["E", "periksa, bicara, lanjut"], ["R", "mulai lagi"], ["T", "gambar kasar atau tajam"], ["F11", "layar penuh"], ["Esc", "jeda"], ["X", "keluar dari game, hanya saat jeda"]]

const TANDA: String = "Senjatanya berkilat? Saat itu juga tangkis atau melesat."
## Tinggi ajakan di layar. Yang rendah dipakai saat dua orang sedang diperlihatkan sekaligus.
const AJAKAN_BIASA: float = 0.66
const AJAKAN_RENDAH: float = 0.83

var arena: Arena = null
var kamera: Camera3D = null
var jeda: bool = false
var grafik: String = ""
var kabur: String = ""
var _tengkorak: Array[ImageTexture] = []
var mati_sejak: float = 0.0
var petunjuk: float = 14.0
var merah: float = 0.0
var kabar: String = ""
var kabar_sisa: float = 0.0
var _lama: float = 100.0
var _kabar_kecil: bool = false

# --- Cerita -----------------------------------------------------------------------
var cerita: bool = false
## 0 terang, 1 gelap penuh.
var gelap: float = 0.0
## Seberapa jelas pemandangan di balik tulisan pembuka dan penutup. 0: tetap hitam.
var luar: float = 0.0
var tujuan: String = ""
## Kata kerja untuk benda di dekat pemain, kosong bila tidak ada.
var ajakan: String = ""
## Tinggi ajakannya di layar, 0 paling atas.
var ajakan_di: float = AJAKAN_BIASA
## Pilihan kedua di bawah ajakannya, lengkap dengan tombolnya.
var ajakan_dua: String = ""
## Tulisan redup di tempat yang sama, saat bendanya ada tetapi belum bisa dikerjakan.
var ajakan_redup: String = ""
## Halaman percakapan: nama, teks, layar (di tengah layar gelap), tampak (banyak huruf).
var halaman: Dictionary = {}
## Ringkasan perjalanan di layar terakhir.
var tamat: String = ""
var tombol: Array = TOMBOL
var pesan_mati: String = "E  Bangun di pintu masuk ruangan ini"
## Tanda kecil di kanan atas selama sekian detik, dan tulisannya.
var tanda_pintu := 0.0
var tanda_tulisan: String = "Titik bangun baru"
## Baris tambahan di bawah layar jeda.
var pesan_jeda: String = ""
var pesan_tamat: String = "Tekan E untuk mengulang dari alas pajanganmu"
## Benar selama tidak ada lagi yang mengancam: nyawanya tidak ditampilkan.
var tenang: bool = false
## Nama akhir ceritanya di layar terakhir, dan keterangan kecil di bawahnya.
var akhir: String = ""
var pesan_akhir: String = ""


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Tepi gelap, tulang berbayang dan rongga mata tetap terbaca di atas salju.
	for warna: Array in [
		["100e14", "413943", "514651", "655762"],
		["100e14", "92222d", "e34440", "ff9480"],
		["100e14", "98816a", "dfcfad", "fff5dc"],
	]:
		_tengkorak.append(_buat_tengkorak(warna))


func umumkan(teks: String, lama: float, kecil: bool = false) -> void:
	kabar = teks
	kabar_sisa = lama
	_kabar_kecil = kecil


func perbarui(dt: float) -> void:
	tanda_pintu = maxf(0.0, tanda_pintu - dt)
	petunjuk = maxf(0.0, petunjuk - dt)
	merah = maxf(0.0, merah - dt * 2.2)
	kabar_sisa = maxf(0.0, kabar_sisa - dt)
	_lama = maxf(float(arena.pemain.hidup), _lama - dt * (260.0 if arena.pemain.mati() else 55.0))
	mati_sejak = mati_sejak + dt if arena.pemain.mati() else 0.0
	queue_redraw()


static func _buat_tengkorak(warna: Array) -> ImageTexture:
	var pola: Array[String] = [
		"....0000000....",
		"..00333333300..",
		".0333333333220.",
		".0333333333220.",
		"033333333332210",
		"033322333222210",
		"030000232000010",
		"030000232000010",
		"020002303200010",
		".0222300032210.",
		".0123333332110.",
		"..00323232300..",
		"...032030210...",
		"...021020110...",
		"....0000000....",
	]
	var img := Image.create(15, 15, false, Image.FORMAT_RGBA8)
	for y: int in pola.size():
		for x: int in 15:
			var c: String = pola[y][x]
			if c != ".":
				img.set_pixel(x, y, Color(warna[int(c)]))
	return ImageTexture.create_from_image(img)


func _nyawa(p: Pemain) -> void:
	var n: int = ceili(p.nyawa / 10.0)
	var x: int = 13
	for i: int in n:
		var pos := Vector2(x, 10)
		var kapasitas: int = mini(10, p.nyawa - i * 10)
		var isi: int = clampi(p.hidup - i * 10, 0, kapasitas)
		if isi == kapasitas:
			draw_texture(_tengkorak[2], pos)
		else:
			draw_texture(_tengkorak[0], pos)
			# Merah tertinggal sebentar setelah terluka. Isi surut dari atas.
			for lapis: int in [1, 2]:
				var hp: float = _lama - i * 10 if lapis == 1 else float(isi)
				if hp <= 0.0 or (lapis == 1 and hp <= isi):
					continue
				var atas: int = 14 - clampi(roundi(13.0 * hp / kapasitas), 2, 13)
				var r := Rect2(0, atas, 15, 14 - atas)
				draw_texture_rect_region(_tengkorak[lapis], Rect2(pos + r.position, r.size), r)
		x += 20 if i % 5 == 4 else 16
	if x + 52 < size.x - 106:
		PixelFont.write_shadowed(self, Vector2(x + 3, 13), "%d/%d" % [maxi(p.hidup, 0), p.nyawa], TULANG)


func _draw() -> void:
	if jeda:
		_panel()
		return
	if gelap < 1.0:
		_draw_main()
	if not cerita:
		return
	if gelap > 0.0:
		# Di layar terakhir pemandangannya diredupkan, supaya tulisannya terbaca.
		draw_rect(Rect2(Vector2.ZERO, size), Color(TINTA, gelap * (1.0 - luar * (1.0 if tamat == "" else 0.45))))
	if tamat != "":
		var x: float = size.x * 0.5
		var y: float = size.y * (0.36 if akhir == "" else 0.28)
		PixelFont.write_centered(self, Vector2(x, y), "THE HOLLOW VOW", TULANG, 3)
		if akhir != "":
			PixelFont.write_centered(self, Vector2(x, y + 42), akhir, EMAS, 2)
			PixelFont.write_centered(self, Vector2(x, y + 64), pesan_akhir, REDUP.lightened(0.3))
			y += 42.0
		PixelFont.write_centered(self, Vector2(x, y + 44), tamat, EMAS if akhir == "" else TULANG)
		PixelFont.write_centered(self, Vector2(x, y + 74), pesan_tamat, REDUP.lightened(0.3))
	elif not halaman.is_empty():
		_draw_halaman()


func _draw_halaman() -> void:
	var teks: String = halaman["teks"]
	var tampak: int = int(halaman["tampak"])
	var lebar: int = mini(430, int(size.x) - 60)
	var baris: Array[String] = PixelFont.split_lines(teks, lebar)
	var di: Vector2 = Vector2(roundf((size.x - float(lebar)) * 0.5), size.y - 74.0)
	if halaman["layar"]:
		# Pemandangannya diapit dua bilah gelap, dan tulisannya di bilah bawah.
		draw_rect(Rect2(0, 0, size.x, 30), Color(TINTA, gelap))
		draw_rect(Rect2(0, size.y - 92, size.x, 92), Color(TINTA, gelap))
		di.y = size.y - 78.0
	else:
		draw_rect(Rect2(di - Vector2(14, 20), Vector2(lebar + 28, 76)), Color(TINTA, 0.86))
		draw_rect(Rect2(di - Vector2(14, 20), Vector2(lebar + 28, 1)), Color(EMAS, 0.7))
		if str(halaman["nama"]) != "":
			PixelFont.write(self, di - Vector2(0, 13), halaman["nama"], EMAS)
	var sisa: int = tampak
	for i: int in baris.size():
		var isi: String = baris[i].substr(0, maxi(0, sisa))
		sisa -= baris[i].length() + 1
		var x: float = di.x + (roundf((float(lebar) - float(PixelFont.width_of(baris[i]))) * 0.5) if halaman["layar"] else 0.0)
		PixelFont.write(self, Vector2(x, di.y + float(i) * 13.0), isi, TULANG)
	if tampak >= teks.length() and Time.get_ticks_msec() % 900 < 600:
		PixelFont.write_right(self, Vector2(di.x + float(lebar), di.y + (58.0 if halaman["layar"] else 42.0)), "E lanjut", REDUP.lightened(0.35))


func _draw_main() -> void:
	var p: Pemain = arena.pemain
	if merah > 0.0:
		var t: float = 26.0
		for i: int in 5:
			var w: Color = Color(MERAH, merah * 0.3)
			var g: float = t * float(5 - i) / 5.0
			draw_rect(Rect2(0, 0, size.x, g), w)
			draw_rect(Rect2(0, size.y - g, size.x, g), w)
			draw_rect(Rect2(0, 0, g, size.y), w)
			draw_rect(Rect2(size.x - g, 0, g, size.y), w)
	if not tenang:
		_nyawa(p)
	if tanda_pintu > 0.0 and halaman.is_empty() and not p.mati():
		PixelFont.write_shadowed(self, Vector2(size.x - 13 - PixelFont.width_of(tanda_tulisan), 36), tanda_tulisan, EMAS)
	if arena.cerita and tujuan != "":
		PixelFont.write_shadowed(self, Vector2(14, 28), tujuan, REDUP.lightened(0.3))
	if halaman.is_empty() and not p.mati():
		var tengah: Vector2 = Vector2(size.x * 0.5, size.y * ajakan_di)
		if ajakan != "":
			PixelFont.write_centered(self, tengah + Vector2(1, 1), "E  " + ajakan, TINTA)
			PixelFont.write_centered(self, tengah, "E  " + ajakan, EMAS)
			if ajakan_dua != "":
				PixelFont.write_centered(self, tengah + Vector2(1, 15), ajakan_dua, TINTA)
				PixelFont.write_centered(self, tengah + Vector2(0, 14), ajakan_dua, REDUP.lightened(0.4))
		elif ajakan_redup != "":
			PixelFont.write_centered(self, tengah + Vector2(1, 1), ajakan_redup, TINTA)
			PixelFont.write_centered(self, tengah, ajakan_redup, REDUP.lightened(0.3))
	if arena.gelombang > 0 and not arena.cerita:
		PixelFont.write_shadowed(self, Vector2(14, 28), "Gelombang %d   Dibongkar %d" % [arena.gelombang, arena.kalah], REDUP.lightened(0.25))
	for e: Musuh in arena.musuh:
		# Yang sudah berlutut bukan lawan lagi, jadi darahnya tidak ditampilkan.
		if e.bos and not e.hancur() and not e.get("berlutut"):
			_bilah_bos(e)
		var di: Vector3 = e.letak_lalu.lerp(e.letak, 1.0) + Vector3(0, e.tinggi + 0.4, 0)
		if e.hancur() or kamera.is_position_behind(di):
			continue
		var s: Vector2 = kamera.unproject_position(di).round()
		# Yang di lantai lain atau di bawah tanah tidak menampilkan darahnya.
		if not e.bos and (e.hidup < e.nyawa or p.kunci == e) and not e.tersembunyi() and absf(e.letak.y - p.letak.y) < 3.6:
			draw_rect(Rect2(s + Vector2(-17, -2), Vector2(34, 5)), TINTA)
			draw_rect(Rect2(s + Vector2(-16, -1), Vector2(roundf(32.0 * maxf(0.0, float(e.hidup)) / float(e.nyawa)), 3)), MERAH)
		if e.state == Musuh.SIAP and (e.kilat or e.umur % 8 < 5):
			# Kuning berarti mengancang. Putih dan membesar berarti tekan sekarang.
			var b: float = 1.5 if e.kilat else 1.0
			draw_colored_polygon(PackedVector2Array([s + Vector2(-4 * b, -6 - 10 * b), s + Vector2(4 * b, -6 - 10 * b), s + Vector2(0, -6)]), Color.WHITE if e.kilat else EMAS)
		if e.state == Musuh.LIMBUNG and not e.get("berlutut"):
			PixelFont.write_centered(self, s + Vector2(0, -15), "LIMBUNG", EMAS)
		if p.kunci == e and not e.tersembunyi():
			var c: Vector2 = kamera.unproject_position(e.letak + Vector3(0, e.tinggi * 0.6, 0)).round()
			for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				draw_line(c + k * 12.0, c + k * Vector2(6, 12), TULANG)
				draw_line(c + k * 12.0, c + k * Vector2(12, 6), TULANG)
	if kabar_sisa > 0.0 and not p.mati():
		var besar: int = 1 if _kabar_kecil else 2
		PixelFont.write_centered(self, Vector2(size.x * 0.5, size.y * 0.24) + Vector2(1, 1), kabar, TINTA, besar)
		PixelFont.write_centered(self, Vector2(size.x * 0.5, size.y * 0.24), kabar, TULANG, besar)
	if p.mati() and mati_sejak > 0.7:
		draw_rect(Rect2(0, size.y * 0.4, size.x, 74), Color(TINTA, 0.85))
		for dy: int in [0, 73]:
			draw_rect(Rect2(roundf(size.x * 0.5) - 152, roundf(size.y * 0.4) + dy, 304, 1), Color(EMAS, 0.55))
		PixelFont.write_centered(self, Vector2(size.x * 0.5, size.y * 0.4 + 10), "TULANGMU BERSERAKAN", TULANG, 2)
		PixelFont.write_centered(self, Vector2(size.x * 0.5, size.y * 0.4 + 38), pesan_mati if arena.cerita else "Tekan R atau lompat untuk merakit diri lagi", REDUP.lightened(0.4))
		PixelFont.write_centered(self, Vector2(size.x * 0.5, size.y * 0.4 + 54), TANDA, EMAS)
	elif petunjuk > 0.0 and halaman.is_empty() and not p.mati():
		var a: float = minf(1.0, petunjuk)
		var y: float = size.y - 47.0
		draw_rect(Rect2(0, y - 6, size.x, 53), Color(TINTA, 0.55 * a))
		PixelFont.write_centered(self, Vector2(size.x * 0.5, y + 26), TANDA, Color(EMAS, a))
		PixelFont.write_centered(self, Vector2(size.x * 0.5, y), "WASD lari   Spasi lompat   Shift melesat   Klik kiri tebas   Klik kanan tangkis", Color(TULANG, a))
		PixelFont.write_centered(self, Vector2(size.x * 0.5, y + 13), "Mouse putar kamera   Tab kunci musuh   Esc jeda dan daftar tombol", Color(REDUP.lightened(0.3), a))


func _bilah_bos(e: Musuh) -> void:
	var lebar: float = minf(360.0, size.x - 80.0)
	var di: Vector2 = Vector2(roundf((size.x - lebar) * 0.5), size.y - 26.0)
	PixelFont.write_centered(self, di + Vector2(lebar * 0.5, -13), e.nama, TULANG)
	draw_rect(Rect2(di - Vector2(2, 2), Vector2(lebar + 4, 9)), TINTA)
	draw_rect(Rect2(di, Vector2(lebar, 5)), Color("2b2428"))
	draw_rect(Rect2(di, Vector2(roundf(lebar * clampf(float(e.hidup) / float(e.nyawa), 0.0, 1.0)), 5)), MERAH)
	# Ketahanan: penuh berarti sebentar lagi ia limbung.
	var goyah: float = 1.0 - clampf(float(e.tabah) / float(maxi(1, e.tabah_bangkit)), 0.0, 1.0)
	draw_rect(Rect2(di + Vector2(0, 7), Vector2(roundf(lebar * goyah), 2)), EMAS)


func _panel() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(TINTA, 0.83))
	var x: float = roundf(size.x * 0.5)
	var y: float = roundf((size.y - 245.0) * 0.5)
	PixelFont.write_centered(self, Vector2(x, y), "JEDA", TULANG, 2)
	draw_rect(Rect2(x - 180, y + 26, 360, 1), Color(EMAS, 0.55))
	PixelFont.write_centered(self, Vector2(x, y + 34), "F2  Grafik: %s       F3  Kabur gerak: %s" % [grafik, kabur], EMAS)
	draw_rect(Rect2(x - 180, y + 49, 360, 1), Color(EMAS, 0.55))
	y += 26
	for i: int in tombol.size():
		PixelFont.write_right(self, Vector2(x - 12, y + 32 + float(i) * 13), str(tombol[i][0]), EMAS)
		PixelFont.write(self, Vector2(x + 2, y + 32 + float(i) * 13), str(tombol[i][1]), TULANG)
	PixelFont.write_centered(self, Vector2(x, y + 42 + float(tombol.size()) * 13), "Klik atau Esc untuk lanjut", REDUP.lightened(0.3))
	if pesan_jeda != "":
		PixelFont.write_centered(self, Vector2(x, y + 56 + float(tombol.size()) * 13), pesan_jeda, REDUP.lightened(0.15))
