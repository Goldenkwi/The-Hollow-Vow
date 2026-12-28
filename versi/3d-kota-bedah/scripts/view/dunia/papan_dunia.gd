extends "res://versi/3d-kota-bedah/scripts/view/papan.gd"
## Tulisan di layar untuk dunia terbuka: kunci yang dibawa, cangkokan yang terpasang, dan
## kartu bagian badan yang bisa dipasang atau dibiarkan.

const Cangkok := preload("res://versi/3d-kota-bedah/scripts/dunia/cangkok.gd")
const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")

const HIJAU: Color = Color("93b65c")
const JINGGA: Color = Color("d0694a")

## Cangkokan yang sedang ditawarkan, kosong bila tidak ada.
var kartu: String = ""
## Sedikit bergeser naik saat baru muncul.
var _kartu_u: float = 0.0
var _kartu_lalu: String = ""


func _init() -> void:
	super._init()
	tombol = TOMBOL.duplicate()
	tombol[7] = ["E / G", "periksa, bicara, pasang / biarkan"]
	pesan_mati = "E  Bangun di Tempat Mayat"
	pesan_tamat = "E  Mulai lagi dari awal        G  Kembali ke malam sebelum gerbangnya terbuka"
	pesan_akhir = "Satu dari empat akhir"


func perbarui(dt: float) -> void:
	super.perbarui(dt)
	if kartu != _kartu_lalu:
		_kartu_lalu = kartu
		_kartu_u = 0.0
	_kartu_u = minf(1.0, _kartu_u + dt * 6.0)


func _draw_main() -> void:
	super._draw_main()
	_draw_kunci()
	_draw_cangkokan()
	if kartu != "" and halaman.is_empty() and not jeda and not arena.pemain.mati():
		_draw_kartu()


func _gambar_kunci(di: Vector2, w: Color) -> void:
	for g: Array in [[Rect2(-1, -1, 7, 7), TINTA], [Rect2(1, 5, 3, 11), TINTA], [Rect2(1, 10, 6, 6), TINTA], [Rect2(0, 0, 5, 5), w], [Rect2(1.5, 1.5, 2, 2), TINTA], [Rect2(2, 5, 1, 10), w], [Rect2(3, 11, 3, 1), w], [Rect2(3, 14, 3, 1), w]]:
		var r: Rect2 = g[0]
		draw_rect(Rect2(r.position + di, r.size), g[1])


func _draw_kunci() -> void:
	if tenang:
		return
	var x: float = size.x - 22.0
	for id: String in Denah.KUNCI:
		if not (arena.kunci as Dictionary).has(id):
			continue
		_gambar_kunci(Vector2(x, 14), Denah.KUNCI[id]["warna"])
		x -= 14.0
	if arena.baju and not arena.berbaju:
		_gambar_baju(Vector2(x - 3.0, 14))
		x -= 20.0
	# Surat keberatan. Yang belum ada tampak sebagai tempat kosong sesudah pemain tahu.
	var surat: Dictionary = arena.surat
	if surat.is_empty() and not (arena.tahu as Dictionary).has("segel"):
		return
	x -= 4.0
	for id: String in Denah.SURAT:
		_gambar_surat(Vector2(x, 15), Denah.SURAT[id]["warna"], surat.has(id))
		x -= 16.0


## Baju pasien yang sedang dibawa pemiliknya: lengan pendek, dua garis untuk nomornya.
func _gambar_baju(di: Vector2) -> void:
	draw_rect(Rect2(di - Vector2(9, 0), Vector2(18, 7)), TINTA)
	draw_rect(Rect2(di - Vector2(6, 0), Vector2(12, 15)), TINTA)
	draw_rect(Rect2(di + Vector2(-8, 1), Vector2(16, 5)), Color("c9cec6"))
	draw_rect(Rect2(di + Vector2(-5, 1), Vector2(10, 13)), Color("dfe3da"))
	draw_rect(Rect2(di + Vector2(-2, 1), Vector2(4, 2)), TINTA)
	for i: int in 3:
		draw_rect(Rect2(di + Vector2(-3 + 2 * i, 6), Vector2(1, 3)), Color("8c3b34"))


## Kertas terlipat dengan segel sewarna suratnya.
func _gambar_surat(di: Vector2, w: Color, ada: bool) -> void:
	draw_rect(Rect2(di - Vector2(7, 1), Vector2(13, 15)), Color(TINTA, 1.0 if ada else 0.5))
	if not ada:
		draw_rect(Rect2(di - Vector2(5.5, -0.5), Vector2(10, 12)), Color(w.darkened(0.5), 0.8), false, 1.0)
		return
	draw_rect(Rect2(di - Vector2(6, 0), Vector2(11, 13)), Color("d8c9a4"))
	for y: int in [2, 4]:
		draw_rect(Rect2(di + Vector2(-4, y), Vector2(7, 1)), Color("8d7a58"))
	draw_rect(Rect2(di + Vector2(-3, 7), Vector2(5, 4)), w)
	draw_rect(Rect2(di + Vector2(-2, 6), Vector2(3, 6)), w)


func _draw_cangkokan() -> void:
	var y: float = 42.0
	for s: String in Cangkok.SLOT:
		var id: String = arena.pemain.cangkok.get(s, "")
		if id != "":
			PixelFont.write_shadowed(self, Vector2(14, y), str(Cangkok.ISI[id]["nama"]).capitalize(), JINGGA.lightened(0.2))
			y += 12.0


func _draw_kartu() -> void:
	var asli: bool = Cangkok.itu_asli(kartu)
	var slot: String = Cangkok.slot(kartu)
	var isi: Dictionary = {} if asli else Cangkok.ISI[kartu]
	var untung: Array = ["Badanmu kembali seperti semula"] if asli else isi["untung"]
	var rugi: Array = [] if asli else isi["rugi"]
	var lama: String = arena.pemain.cangkok.get(slot, "")
	var ganti: String = "Mengganti %s" % (str(Cangkok.ISI[lama]["nama"]).capitalize() if lama != "" else str(Cangkok.NAMA_SLOT[slot]).to_lower() + " milikmu")
	if lama == "" and arena.tulang_hilang.has(slot):
		ganti = "%s, tempatnya kosong" % Cangkok.NAMA_SLOT[slot]
	var lebar: float = 250.0
	for t: String in untung + rugi:
		lebar = maxf(lebar, float(PixelFont.width_of(t)) + 44.0)
	var tinggi: float = 62.0 + 12.0 * float(untung.size() + rugi.size())
	var di: Vector2 = Vector2(roundf((size.x - lebar) * 0.5), roundf(size.y - tinggi - 14.0 + 10.0 * (1.0 - _kartu_u)))
	draw_rect(Rect2(di - Vector2(1, 1), Vector2(lebar + 2, tinggi + 2)), Color(EMAS, 0.6 * _kartu_u))
	draw_rect(Rect2(di, Vector2(lebar, tinggi)), Color(TINTA, 0.93 * _kartu_u))
	PixelFont.write(self, di + Vector2(12, 8), Cangkok.nama(kartu), TULANG)
	PixelFont.write(self, di + Vector2(12, 21), ganti, REDUP.lightened(0.3))
	var y: float = di.y + 37.0
	for t: String in untung:
		PixelFont.write(self, Vector2(di.x + 12, y), "+", HIJAU)
		PixelFont.write(self, Vector2(di.x + 24, y), t, TULANG)
		y += 12.0
	for t: String in rugi:
		PixelFont.write(self, Vector2(di.x + 12, y), "-", JINGGA)
		PixelFont.write(self, Vector2(di.x + 24, y), t, JINGGA.lightened(0.25))
		y += 12.0
	PixelFont.write(self, Vector2(di.x + 12, y + 7), "E  Pasang", EMAS)
	PixelFont.write_right(self, Vector2(di.x + lebar - 12, y + 7), "G  Biarkan", REDUP.lightened(0.4))
