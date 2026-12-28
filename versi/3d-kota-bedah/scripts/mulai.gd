extends Control
## Layar awal dunia terbuka dan gambar pemuat selama modelnya dibuat.
## "-- dunia" langsung memulai bila belum ada simpanan. "-- lanjut" langsung meneruskannya.

const GAMBAR := preload("res://versi/3d-kota-bedah/art/pemuat.png")
const PixelFont := preload("res://scripts/view/pixel_font.gd")
const Simpanan := preload("res://versi/3d-kota-bedah/scripts/dunia/simpanan.gd")
## [argumen, tulisan, keterangan, adegan]
const PILIHAN: Array = [
	["dunia", "JELAJAHI SEKOLAH BEDAH", "Dunia terbuka: tiga lantai, halaman beku, dan badan monster yang bisa dipasang", "res://versi/3d-kota-bedah/scenes/dunia_bedah.tscn"],
]
const LANJUT: String = "LANJUTKAN PERJALANAN"
## Keterangan dunia terbuka kalau sudah ada perjalanan yang tersimpan.
const DARI_AWAL: String = "Mulai dari awal. Perjalanan yang tersimpan baru diganti sesudah pintu pertama"
const ALAS: Color = Color("121014")
const TULANG: Color = Color("e6ddc4")
const EMAS: Color = Color("d9a441")
const REDUP: Color = Color("8d8672")
## Ukuran gambar pemuat. Semua letak di bawah memakai ukuran ini.
const LEBAR: float = 640.0
const TINGGI: float = 360.0
const BARIS_Y: float = 242.0
const BARIS_TINGGI: float = 22.0

var pilih: int = 0
## Diisi begitu pilihannya diambil, sampai tempatnya terbuka.
var memuat: bool = false
## Dipasang oleh tes supaya pilihannya tidak benar-benar dibuka.
var coba: bool = false
## Yang ditampilkan, isinya sama bentuknya dengan PILIHAN.
var daftar: Array = PILIHAN


func _ready() -> void:
	var jendela: Window = get_window()
	if not coba:
		jendela.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
		jendela.title = "The Hollow Vow"
		susun(Simpanan.baca())
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)
	for a: String in OS.get_cmdline_user_args():
		for i: int in daftar.size():
			if a != daftar[i][0]:
				continue
			if a == "dunia" and i > 0:
				# Jangan sampai simpanannya terlewat.
				return
			pilih = i
			ambil()
			return


## Perjalanan yang tersimpan ditawarkan paling atas. isi: hasil Simpanan.baca().
func susun(isi: Dictionary) -> void:
	if isi.is_empty():
		daftar = PILIHAN
		return
	var dunia: Array = PILIHAN[0]
	daftar = [["lanjut", LANJUT, str(isi.get("ringkas", "")), dunia[3]], [dunia[0], dunia[1], DARI_AWAL, dunia[3]]]


## Gambarnya diperbesar utuh dan ditengahkan, sama seperti layar pemuat sebelumnya.
func _bingkai() -> Transform2D:
	var k: float = minf(size.x / LEBAR, size.y / TINGGI)
	return Transform2D(0.0, Vector2(k, k), 0.0, (size - Vector2(LEBAR, TINGGI) * k) * 0.5)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), ALAS)
	draw_set_transform_matrix(_bingkai())
	draw_texture_rect(GAMBAR, Rect2(0, 0, LEBAR, TINGGI), false)
	if memuat:
		return
	# Menutup tulisan "Menyiapkan" yang menyatu dengan gambarnya.
	draw_rect(Rect2(0, 232, LEBAR, TINGGI - 232), ALAS)
	for i: int in daftar.size():
		var y: float = BARIS_Y + BARIS_TINGGI * float(i)
		var teks: String = daftar[i][1]
		PixelFont.write_centered(self, Vector2(LEBAR * 0.5, y), teks, EMAS if i == pilih else REDUP)
		if i == pilih:
			var w: float = float(PixelFont.width_of(teks)) * 0.5 + 12.0
			for s: float in [-1.0, 1.0]:
				draw_colored_polygon(PackedVector2Array([Vector2(LEBAR * 0.5 + s * w, y + 4.0), Vector2(LEBAR * 0.5 + s * (w + 5.0), y + 0.5), Vector2(LEBAR * 0.5 + s * (w + 5.0), y + 7.5)]), EMAS)
	PixelFont.write_centered(self, Vector2(LEBAR * 0.5, BARIS_Y + BARIS_TINGGI * float(daftar.size()) + (10.0 if daftar.size() < 3 else 2.0)), daftar[pilih][2], TULANG)
	PixelFont.write_centered(self, Vector2(LEBAR * 0.5, TINGGI - 26.0), "W S atau panah memilih   Enter, spasi, atau klik mulai   Esc keluar", REDUP)


func _di_baris(p: Vector2) -> int:
	var q: Vector2 = _bingkai().affine_inverse() * p
	var i: int = floori((q.y - BARIS_Y + 7.0) / BARIS_TINGGI)
	return i if i >= 0 and i < daftar.size() and absf(q.x - LEBAR * 0.5) < 150.0 else -1


func _input(event: InputEvent) -> void:
	if memuat:
		return
	var geser: int = 0
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		match (event as InputEventKey).physical_keycode:
			KEY_W, KEY_UP:
				geser = -1
			KEY_S, KEY_DOWN:
				geser = 1
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E:
				ambil()
			KEY_ESCAPE:
				if not coba:
					get_tree().quit()
	elif event is InputEventJoypadButton and event.is_pressed():
		match (event as InputEventJoypadButton).button_index:
			JOY_BUTTON_DPAD_UP:
				geser = -1
			JOY_BUTTON_DPAD_DOWN:
				geser = 1
			JOY_BUTTON_A, JOY_BUTTON_START:
				ambil()
	elif event is InputEventMouseMotion:
		var i: int = _di_baris((event as InputEventMouseMotion).position)
		if i >= 0 and i != pilih:
			pilih = i
			queue_redraw()
	elif event is InputEventMouseButton and event.is_pressed() and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var i: int = _di_baris((event as InputEventMouseButton).position)
		if i >= 0:
			pilih = i
			ambil()
	if geser != 0:
		pilih = posmod(pilih + geser, daftar.size())
		queue_redraw()


func ambil() -> void:
	memuat = true
	queue_redraw()
	if not coba:
		_buka()


func _buka() -> void:
	# Gambarnya harus sudah tampil sebelum pemuatan menahan semuanya.
	for _i: int in 3:
		await get_tree().process_frame
	# Bukan change_scene_to_file: itu membuang layar ini lebih dulu, sehingga yang tertahan
	# selama pemuatan adalah gambar kosong.
	var tujuan: Node = (load(daftar[pilih][3]) as PackedScene).instantiate()
	if daftar[pilih][0] == "lanjut":
		tujuan.set("lanjut", true)
	get_tree().root.add_child(tujuan)
	get_tree().current_scene = tujuan
	queue_free()
