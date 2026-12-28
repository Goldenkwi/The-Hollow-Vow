extends Node
## Ruang percobaan 3D: teater bedah, dilihat dari belakang badan. Tidak menyentuh save
## maupun scenes/main.tscn. Simulasi berjalan 60 kali per detik, gambar mengikutinya.

const Pad := preload("res://versi/3d-kota-bedah/scripts/sim/pad.gd")
const Arena := preload("res://versi/3d-kota-bedah/scripts/sim/arena.gd")
const Pemain := preload("res://versi/3d-kota-bedah/scripts/sim/pemain.gd")
const Musuh := preload("res://versi/3d-kota-bedah/scripts/sim/musuh.gd")
const Lemparan := preload("res://versi/3d-kota-bedah/scripts/sim/lemparan.gd")
const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Tulang := preload("res://versi/3d-kota-bedah/scripts/view/tulang.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const RangkaPemain := preload("res://versi/3d-kota-bedah/scripts/view/rangka_pemain.gd")
const Peraga := preload("res://versi/3d-kota-bedah/scripts/view/peraga.gd")
const Panggung := preload("res://versi/3d-kota-bedah/scripts/view/panggung.gd")
const Latar := preload("res://versi/3d-kota-bedah/scripts/view/latar.gd")
const Kamera := preload("res://versi/3d-kota-bedah/scripts/view/kamera.gd")
const Efek := preload("res://versi/3d-kota-bedah/scripts/view/efek.gd")
const Papan := preload("res://versi/3d-kota-bedah/scripts/view/papan.gd")
const Grafik := preload("res://versi/3d-kota-bedah/scripts/view/grafik.gd")
const PixelFont := preload("res://scripts/view/pixel_font.gd")

const MOUSE: float = 0.0032
const STIK: float = 2.9
const RAKIT: float = 0.55
const BALSAM: Color = Color(0.72, 0.9, 0.32, 0.7)

## Benar saat tes atau alat foto memanggil langkah() dan gambar() sendiri.
var manual: bool = false
var arena: Arena = null
var layar: SubViewport = null
var kamera: Kamera = null
var efek: Efek = null
var papan: Papan = null
var panggung: Node3D = null
var peraga: Peraga = null
var jeda: bool = false
var tajam: bool = false
var grafik: Grafik
var pad: Pad = Pad.new()
var _tampil: TextureRect = null
var _bahan_layar: ShaderMaterial = null
var _dunia: Node3D = null
## Musuh -> Peraga yang sedang tampil.
var _tampil_musuh: Dictionary = {}
## Nama tokoh -> [berkas, bentuk], dan nama tokoh -> Peraga yang menganggur.
var _model: Dictionary = {}
var _kolam: Dictionary = {}
## Lemparan -> MeshInstance3D.
var _benda: Dictionary = {}
var _bentuk_benda: Array[ArrayMesh] = []
var _bentuk_rantai: ArrayMesh = null
var _rakit: float = -1.0
var _tick: int = 0
## Detik sejak ruang latihan dibuka, untuk api dan benda yang berayun.
var _waktu: float = 0.0


func _ready() -> void:
	var jendela: Window = get_window()
	jendela.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	if DisplayServer.get_name() != "headless" and not manual:
		jendela.title = "The Hollow Vow: teater bedah"
		jendela.min_size = Vector2i(640, 360)
		jendela.mode = Window.MODE_MAXIMIZED
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	arena = _buat_arena()
	layar = SubViewport.new()
	layar.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	layar.positional_shadow_atlas_size = 0
	add_child(layar)
	RenderingServer.directional_shadow_atlas_set_size(2048, true)
	_dunia = Node3D.new()
	layar.add_child(_dunia)
	panggung = _buat_panggung()
	_dunia.add_child(panggung)
	panggung.siapkan()
	panggung.add_child(Latar.new().untuk(panggung))
	efek = Efek.new()
	_dunia.add_child(efek)
	efek.siapkan(arena.medan)
	peraga = _buat_peraga()
	peraga.rangka = _buat_rangka()
	_dunia.add_child(peraga.rangka)
	peraga.rangka.siapkan(Tulang.buat(), Tulang.UKURAN)
	# Kerangka tokoh sedikit menyala sendiri supaya selalu menonjol dari ruangan.
	peraga.rangka.bahan.set_shader_parameter("nyala", 0.16)
	_bentuk_benda = [_botol(), _jarum(), _kait()]
	for nama: String in _perlu():
		_simpan(nama, _ambil(nama))
	kamera = Kamera.new()
	kamera.far = 60.0
	kamera.near = 0.08
	_dunia.add_child(kamera)
	kamera.make_current()
	grafik = Grafik.new()
	layar.add_child(grafik)
	papan = _buat_papan()
	papan.arena = arena
	papan.kamera = kamera
	layar.add_child(papan)
	_atur_grafik()
	_tampil = TextureRect.new()
	_tampil.texture = layar.get_texture()
	_tampil.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tampil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tampil.stretch_mode = TextureRect.STRETCH_SCALE
	_tampil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tampil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bahan_layar = ShaderMaterial.new()
	_bahan_layar.shader = load("res://versi/3d-kota-bedah/art/layar.gdshader")
	_tampil.material = _bahan_layar
	var lapis: CanvasLayer = CanvasLayer.new()
	add_child(lapis)
	lapis.add_child(_tampil)
	jendela.size_changed.connect(_atur_layar)
	_atur_layar()
	peraga.rangka.pasang(Peraga.Gerak.siaga(0.0))
	kamera.pasang_di(arena.pemain.letak, 0.0)
	gambar(1.0 / 60.0, 1.0)


# --- Bagian yang diganti oleh ruang cerita ---------------------------------------

func _buat_arena() -> Arena:
	return Arena.new()


func _buat_panggung() -> Node3D:
	return Panggung.new()


func _buat_peraga() -> Peraga:
	return Peraga.new()


func _buat_rangka() -> RangkaPemain:
	return RangkaPemain.new()


func _buat_papan() -> Papan:
	return Papan.new()


## Musuh yang tidak terlihat dari tempat pemain tidak perlu digambar.
func _tampak(_e: Musuh) -> bool:
	return true


## Berapa kali lipat waktu yang dijalani geraknya di gambar ini. 0 berarti gambar ini dilewati.
func _irama(_e: Musuh) -> float:
	return 1.0


## Dipanggil sesudah satu musuh mendapat modelnya. Dunia terbuka menukar potongannya di sini.
func _siap_musuh(_e: Musuh) -> void:
	pass


## Tulisan saat Daging Lo berdiri. Di teater ia merebut tulang salah satu penonton.
func _kata_bangkit() -> String:
	return "IA MEREBUT TULANG PENONTON"


## Tokoh yang modelnya disiapkan di awal, supaya tidak tersendat saat muncul.
func _perlu() -> Array[String]:
	return ["spesimen", "spesimen", "kuli", "ahli", "ahli", "kepala_ahli", "daging", "daging_berdiri"]


# --- Kolam tokoh dan benda ---------------------------------------------------------

func _ambil(nama: String) -> Peraga:
	if not _kolam.has(nama):
		_kolam[nama] = []
	if not (_kolam[nama] as Array).is_empty():
		var lama: Peraga = (_kolam[nama] as Array).pop_back()
		lama.rangka.visible = true
		return lama
	if not _model.has(nama):
		var naskah: GDScript = load("res://versi/3d-kota-bedah/scripts/view/tokoh/%s.gd" % nama)
		_model[nama] = [naskah, naskah.buat()]
	var p: Peraga = Peraga.new()
	p.siapkan_tokoh(_model[nama][0], _model[nama][1], _dunia)
	_samakan_layar(p.rangka.bahan)
	return p


func _simpan(nama: String, p: Peraga) -> void:
	p.rangka.visible = false
	p.rangka.bahan.set_shader_parameter("putih", 0.0)
	(_kolam[nama] as Array).append(p)


static func _botol() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.KACA, Color(0.85, 1.0, 0.55, 0.75), 6.0)
	a.batang(Vector3(0, -0.13, 0), Vector3(0, 0.1, 0), [[0.0, 0.07], [0.12, 0.09], [0.6, 0.085], [0.85, 0.035], [1.0, 0.035]], 6)
	a.pakai(Adonan.Sel.POLOS, Color(0.4, 0.24, 0.13, 0.0), 1.0)
	a.batang(Vector3(0, 0.1, 0), Vector3(0, 0.16, 0), [[0.0, 0.045], [1.0, 0.038]], 5)
	return a.jadi()


static func _jarum() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color(0.95, 0.95, 1.0, 0.55), 1.0)
	a.batang(Vector3(0, 0, 0.26), Vector3(0, 0, -0.3), [[0.0, 0.012], [0.12, 0.026], [0.5, 0.022], [1.0, 0.003]], 4)
	a.pakai(Adonan.Sel.POLOS, Color(0.65, 0.12, 0.13, 0.3), 1.0)
	a.batang(Vector3(0, 0, 0.25), Vector3(0, -0.05, 0.62), [[0.0, 0.012], [1.0, 0.006]], 3)
	return a.jadi()


## Kait besi bermata tiga di ujung rantai. Runcingnya menghadap balik ke pelempar.
static func _kait() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color(0.5, 0.52, 0.58, 0.2), 1.0)
	a.batang(Vector3(0, 0, 0.2), Vector3(0, 0, -0.24), [[0.0, 0.02], [0.8, 0.03], [1.0, 0.012]], 5)
	for k: int in 3:
		var b: Basis = Basis(Vector3.BACK, TAU * float(k) / 3.0)
		a.batang(b * Vector3(0, 0.01, -0.2), b * Vector3(0, 0.17, -0.12), [[0.0, 0.024], [1.0, 0.02]], 4)
		a.batang(b * Vector3(0, 0.165, -0.13), b * Vector3(0, 0.19, 0.1), [[0.0, 0.022], [1.0, 0.002]], 4)
	return a.jadi()


## Rantai sepanjang 1 meter ke +Z, diregangkan dari kait ke tangan pelemparnya.
static func _rantai_kait() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color(0.42, 0.42, 0.46, 0.12), 1.0)
	for i: int in 12:
		var z: float = (float(i) + 0.5) / 12.0
		a.balok(Vector3(0, 0, z), Vector3(0.05 if i % 2 else 0.018, 0.018 if i % 2 else 0.05, 0.07))
	return a.jadi()


func _exit_tree() -> void:
	PixelFont.release()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _atur_layar() -> void:
	var u: Vector2i = get_window().size
	if u.x < 2 or u.y < 2:
		return
	var k: int = maxi(1, roundi(float(u.y) / 360.0))
	var kecil: Vector2i = Vector2i(ceili(float(u.x) / float(k)), ceili(float(u.y) / float(k)))
	layar.size = u if tajam else kecil
	layar.size_2d_override = kecil
	layar.size_2d_override_stretch = true
	_bahan_layar.set_shader_parameter("ukuran", Vector2(layar.size))
	_bahan_layar.set_shader_parameter("kasar", 0.0 if tajam else 1.0)
	for b: ShaderMaterial in _semua_bahan():
		_samakan_layar(b)


func _samakan_layar(b: ShaderMaterial) -> void:
	b.set_shader_parameter("petak", Vector2(layar.size) * 0.5)
	b.set_shader_parameter("getar", 0.0 if tajam else 1.0)


func _semua_bahan() -> Array[ShaderMaterial]:
	var isi: Array[ShaderMaterial] = [panggung.bahan, peraga.rangka.bahan]
	for nama: String in _kolam:
		for p: Peraga in _kolam[nama]:
			isi.append(p.rangka.bahan)
	for e: Musuh in _tampil_musuh:
		isi.append((_tampil_musuh[e][1] as Peraga).rangka.bahan)
	return isi


# --- Tombol ---------------------------------------------------------------------

func _atur_grafik() -> void:
	grafik.terapkan(layar.find_world_3d().environment)
	papan.grafik = Grafik.NAMA[grafik.tingkat]
	papan.kabur = "Mati" if grafik.tingkat == 0 or not grafik.gerak else "Aktif"
	papan.queue_redraw()

func _tekan(kode: Key) -> bool:
	return Input.is_physical_key_pressed(kode)


func _input(event: InputEvent) -> void:
	if manual:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not jeda:
		kamera.putar((event as InputEventMouseMotion).relative * MOUSE)
	elif event is InputEventMouseButton and event.is_pressed():
		if jeda or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			_atur_jeda(false)
			return
		match (event as InputEventMouseButton).button_index:
			MOUSE_BUTTON_LEFT:
				pad.tebas = true
			MOUSE_BUTTON_RIGHT:
				pad.tangkis = true
			MOUSE_BUTTON_MIDDLE:
				_kunci()
	elif event is InputEventKey and event.is_pressed() and not event.is_echo():
		match (event as InputEventKey).physical_keycode:
			KEY_J:
				pad.tebas = true
			KEY_K:
				pad.tangkis = true
			KEY_L, KEY_SHIFT:
				pad.dash = true
			KEY_SPACE:
				pad.lompat = true
			KEY_TAB, KEY_Q:
				_kunci()
			KEY_R:
				ulang()
			KEY_T:
				tajam = not tajam
				_atur_layar()
			KEY_F2, KEY_F3:
				if (event as InputEventKey).physical_keycode == KEY_F2:
					grafik.tingkat = (grafik.tingkat + 1) % Grafik.NAMA.size()
				elif grafik.tingkat > 0:
					grafik.gerak = not grafik.gerak
				_atur_grafik()
				grafik.simpan()
				if not jeda:
					papan.umumkan("Grafik: %s   Kabur gerak: %s" % [papan.grafik, papan.kabur], 2.2, true)
			KEY_F11:
				get_window().mode = Window.MODE_MAXIMIZED if get_window().mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			KEY_ESCAPE:
				_atur_jeda(not jeda)
			KEY_X:
				# Hanya saat jeda, supaya tidak tertekan di tengah pertarungan.
				if jeda:
					get_tree().quit()
	elif event is InputEventJoypadButton and event.is_pressed():
		match (event as InputEventJoypadButton).button_index:
			JOY_BUTTON_A:
				pad.lompat = true
			JOY_BUTTON_X:
				pad.tebas = true
			JOY_BUTTON_B:
				pad.dash = true
			JOY_BUTTON_Y, JOY_BUTTON_LEFT_SHOULDER:
				pad.tangkis = true
			JOY_BUTTON_RIGHT_SHOULDER:
				pad.tebas = true
			JOY_BUTTON_RIGHT_STICK:
				_kunci()
			JOY_BUTTON_START:
				_atur_jeda(not jeda)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not manual and arena != null:
		_atur_jeda(true)


func _atur_jeda(ya: bool) -> void:
	jeda = ya
	if grafik != null:
		grafik.hentikan()
	pad.lepas_tekanan()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if ya else Input.MOUSE_MODE_CAPTURED


func _kunci() -> void:
	if arena.pemain.kunci != null:
		arena.pemain.kunci = null
		return
	# Yang paling dekat ke tengah layar.
	var nilai: float = INF
	for e: Musuh in arena.musuh:
		if e.tidur or e.tersembunyi() or absf(e.letak.y - arena.pemain.letak.y) > 3.6:
			continue
		var d: Vector2 = e.datar() - arena.pemain.datar()
		var s: float = absf(angle_difference(kamera.arah, Pemain.sudut(d)))
		if d.length() + s * 5.0 < nilai and d.length() < 18.0:
			nilai = d.length() + s * 5.0
			arena.pemain.kunci = e


func _baca_gerak(dt: float) -> void:
	var t: Vector2 = Vector2(float(_tekan(KEY_D)) - float(_tekan(KEY_A)), float(_tekan(KEY_W)) - float(_tekan(KEY_S)))
	var k: Vector2 = Vector2(float(_tekan(KEY_RIGHT)) - float(_tekan(KEY_LEFT)), float(_tekan(KEY_DOWN)) - float(_tekan(KEY_UP))) * 0.75
	pad.lompat_tahan = _tekan(KEY_SPACE)
	for id: int in Input.get_connected_joypads():
		var s: Vector2 = Vector2(Input.get_joy_axis(id, JOY_AXIS_LEFT_X), -Input.get_joy_axis(id, JOY_AXIS_LEFT_Y))
		if s.length() > 0.25:
			t = s
		var r: Vector2 = Vector2(Input.get_joy_axis(id, JOY_AXIS_RIGHT_X), Input.get_joy_axis(id, JOY_AXIS_RIGHT_Y))
		if r.length() > 0.2:
			k = r
		pad.lompat_tahan = pad.lompat_tahan or Input.is_joy_button_pressed(id, JOY_BUTTON_A)
	pad.gerak = kamera.ke_dunia(t.limit_length(1.0))
	if k != Vector2.ZERO:
		kamera.putar(k * STIK * dt)


# --- Putaran --------------------------------------------------------------------

func _physics_process(_dt: float) -> void:
	if not manual and not jeda:
		_baca_gerak(1.0 / 60.0)
		langkah(pad)
		pad.lepas_tekanan()


func _process(dt: float) -> void:
	if not manual:
		papan.jeda = jeda
		if jeda:
			papan.queue_redraw()
		else:
			gambar(minf(dt, 0.05), Engine.get_physics_interpolation_fraction())


## Satu tick permainan.
func langkah(p: Pad) -> void:
	_tick += 1
	if _rakit >= 0.0:
		return
	if arena.pemain.mati() and p.lompat and papan.mati_sejak > 0.7:
		ulang()
		return
	arena.tick(p)
	for k: Dictionary in arena.kejadian:
		_tanggapi(k)
	arena.kejadian.clear()


func ulang() -> void:
	var berserakan: bool = arena.pemain.mati()
	_kosongkan()
	arena = _buat_arena()
	efek.medan = arena.medan
	papan.arena = arena
	if berserakan:
		_rakit = 0.0
	else:
		efek.bersihkan()
		peraga.rangka.visible = true
	kamera.pasang_di(arena.pemain.letak, 0.0)


func _kosongkan() -> void:
	for e: Musuh in _tampil_musuh:
		_simpan(_tampil_musuh[e][0], _tampil_musuh[e][1])
	_tampil_musuh.clear()
	for l: Lemparan in _benda:
		(_benda[l] as Node).queue_free()
	_benda.clear()
	efek.cakram.clear()


func _peraga_musuh(e: Musuh) -> Peraga:
	return _tampil_musuh[e][1]


func _tanggapi(k: Dictionary) -> void:
	var di: Vector3 = k["letak"]
	match str(k["jenis"]):
		"datang":
			var e: Musuh = k["siapa"]
			_tampil_musuh[e] = [e.jenis, _ambil(e.jenis)]
			_peraga_musuh(e).rangka.pasang(_peraga_musuh(e).tokoh.gerak("datang", 0.0, 0.0))
			_siap_musuh(e)
			efek.kepul(di, 14, 2.4, 0.2)
			if e.bos:
				papan.umumkan(e.nama.to_upper(), 2.4)
			elif arena.musuh.size() == 1 and not arena.cerita:
				papan.umumkan("GELOMBANG %d" % arena.gelombang, 1.6)
		"lompat":
			efek.kepul(di, 6, 1.3, 0.1)
		"lompat_dua":
			efek.gelombang(di, 0.9, 0.22)
			efek.kepul(di, 7, 1.4, 0.1)
		"mendarat":
			if float(k["kuat"]) > 0.25:
				efek.kepul(di, 5 + int(float(k["kuat"]) * 6.0), 1.6, 0.11)
				kamera.guncang = maxf(kamera.guncang, float(k["kuat"]) * 0.25)
		"dash":
			var a: Vector2 = k["arah"]
			efek.hambur(di + Vector3(0, 0.15, 0), 8, Efek.PUTIH, 2.0, Vector3(-a.x, 0.25, -a.y) * 1.4, 0.13, 0.35, -0.4)
		"kena":
			var a: Vector2 = k["arah"]
			var kuat: float = float(k["kuat"])
			efek.bintang(di, 0.5 + kuat * 0.09)
			efek.hambur(di, 7 + int(kuat), Efek.MERAH, 3.4, Vector3(a.x, 0.5, a.y), 0.055, 0.6, 1.6)
			efek.hambur(di, 4, Efek.PUTIH, 2.2, Vector3(a.x, 0.2, a.y), 0.12, 0.25, 0.0)
			kamera.guncang = maxf(kamera.guncang, 0.28 + kuat * 0.05)
		"kilat":
			efek.bintang(_peraga_musuh(k["siapa"]).rangka.ujung, 0.62)
		"lempar":
			var l: Lemparan = k["benda"]
			var m: MeshInstance3D = MeshInstance3D.new()
			m.mesh = _bentuk_benda[l.jenis]
			m.material_override = efek.bahan_nyala
			m.layers = Rangka.LAPIS
			_dunia.add_child(m)
			m.position = di
			if l.jenis == Lemparan.KAIT:
				if _bentuk_rantai == null:
					_bentuk_rantai = _rantai_kait()
				var r: MeshInstance3D = MeshInstance3D.new()
				r.name = "Rantai"
				r.mesh = _bentuk_rantai
				r.material_override = efek.bahan_nyala
				m.add_child(r)
			_benda[l] = m
		"tertarik":
			efek.hambur(di + Vector3(0, 1.0, 0), 8, Efek.PUTIH, 2.6, Vector3(0, 0.3, 0), 0.1, 0.3, 0.0)
		"kilat_lempar":
			efek.bintang(di, 0.55)
		"balik_lempar":
			efek.bintang(di, 0.9)
			efek.gelombang(arena.pemain.letak, 1.4, 0.25)
		"pecah_botol":
			efek.hambur(di + Vector3(0, 0.15, 0), 16, BALSAM, 3.6, Vector3(0, 0.9, 0), 0.07, 0.6, 1.4)
			efek.kepul(di, 8, 1.8, 0.2)
			kamera.guncang = maxf(kamera.guncang, 0.25)
		"tancap":
			efek.hambur(di, 4, Efek.PUTIH, 1.6, Vector3.UP * 0.4, 0.04, 0.25, 0.5)
		"kejut":
			efek.kepul(di, 22, 4.6, 0.3)
			efek.hambur(di + Vector3(0, 0.1, 0), 12, Color(0.45, 0.33, 0.24, 0.1), 3.4, Vector3(0, 1.0, 0), 0.1, 0.7, 1.4)
			kamera.guncang = 0.9
		"geser_musuh":
			var a: Vector2 = k["arah"]
			efek.hambur(di + Vector3(0, 0.15, 0), 7, Efek.PUTIH, 2.0, Vector3(-a.x, 0.25, -a.y) * 1.4, 0.13, 0.35, -0.4)
		"bangkit":
			efek.gelombang(di, 3.2, 0.5)
			efek.hambur(di + Vector3(0, 0.6, 0), 26, Efek.TULANG, 3.4, Vector3(0, 1.0, 0), 0.07, 0.9, 1.0)
			papan.umumkan(_kata_bangkit(), 2.6)
			kamera.guncang = 0.9
		"racun":
			papan.merah = maxf(papan.merah, 0.45)
			efek.hambur(di + Vector3(0, 0.3, 0), 5, BALSAM, 1.4, Vector3(0, 0.9, 0), 0.05, 0.5, 0.2)
		"hantam":
			efek.gelombang(di, float(k["jari"]), 0.34)
			efek.kepul(di, 20, 4.2, 0.26)
			kamera.guncang = 0.85
		"tangkis":
			var a: Vector2 = k["arah"]
			efek.bintang(di + Vector3(a.x * 0.5, 1.3, a.y * 0.5), 1.1)
			efek.hambur(di + Vector3(a.x * 0.5, 1.3, a.y * 0.5), 14, Color(1.0, 0.78, 0.35, 1.0), 5.0, Vector3(0, 0.4, 0), 0.04, 0.35, 1.0)
			arena.berhenti(9)
			kamera.guncang = 0.5
		"luka", "mati":
			var a: Vector2 = k["arah"]
			papan.merah = 1.0
			kamera.guncang = 0.8
			efek.hambur(di + Vector3(0, 1.1, 0), 12, Efek.TULANG, 3.0, Vector3(a.x, 0.4, a.y), 0.05, 0.7, 1.4)
			if k["jenis"] == "mati":
				efek.pecah(peraga.rangka.bagian, Vector3(a.x, 0.2, a.y), 3.4, "pemain")
				peraga.rangka.visible = false
		"hancur":
			var e: Musuh = k["siapa"]
			var p: Peraga = _peraga_musuh(e)
			var a: Vector2 = (k["arah"] as Vector2).normalized()
			p.rangka.bahan.set_shader_parameter("putih", 0.0)
			efek.pecah(p.rangka.bagian, Vector3(a.x, 0.25, a.y), 4.2, "musuh")
			if e.bos:
				efek.gelombang(di, 5.0, 0.6)
				efek.hambur(di + Vector3(0, 1.2, 0), 50, Efek.MERAH, 5.5, Vector3(0, 0.7, 0), 0.12, 1.1, 1.2)
				arena.berhenti(26)
			efek.hambur(di + Vector3(0, 1.1, 0), 34, Efek.MERAH, 4.2, Vector3(a.x, 0.6, a.y) * 0.6, 0.085, 0.8, 1.5)
			efek.kepul(di, 10, 2.4, 0.17)
			kamera.guncang = 0.75
			_simpan(_tampil_musuh[e][0], p)
			_tampil_musuh.erase(e)


## Tinggi lantai di bawah badan, dihitung dari kakinya.
func _alas(b: Peraga.Badan, frak: float) -> float:
	var di: Vector3 = Peraga.letak(b, frak)
	return minf(0.0, arena.medan.lantai(Vector2(di.x, di.z), 0.08, di.y + 0.3) - di.y)


## Satu gambar. frak: seberapa jauh antara tick lalu dan tick sekarang.
func gambar(dt: float, frak: float) -> void:
	var p: Pemain = arena.pemain
	var diam: bool = arena.henti > 0
	# Di cerita, tempatnya sudah digerakkan oleh cerita.gd.
	if not arena.cerita:
		_waktu += dt
		panggung.perbarui(_waktu)
	if _rakit >= 0.0:
		_gambar_rakit(dt)
	elif not p.mati():
		peraga.rangka.alas = _alas(p, frak)
		var aktif: bool = peraga.kesatria(p, frak, 0.0 if diam else dt, func(a: Vector3, b: Vector3) -> void: efek.jejak(a, b, 1.0))
		if not aktif:
			efek.putus_jejak()
		var kedip: bool = p.kebal > 0 and p.state != Pemain.LUKA and _tick % 6 < 3 and p.kebal < Pemain.KEBAL_LUKA - Pemain.LUKA_TICK
		peraga.rangka.bahan.set_shader_parameter("putih", 0.45 if kedip else 0.0)
	for e: Musuh in _tampil_musuh:
		if not _tampak(e):
			_peraga_musuh(e).rangka.visible = false
			continue
		_peraga_musuh(e).rangka.visible = true
		if _tampil_musuh[e][0] != e.jenis:
			# Berganti wujud, misalnya dari merangkak ke berdiri.
			_simpan(_tampil_musuh[e][0], _tampil_musuh[e][1])
			_tampil_musuh[e] = [e.jenis, _ambil(e.jenis)]
			_peraga_musuh(e).rangka.pasang(_peraga_musuh(e).tokoh.gerak("bangkit", 0.0, 0.0))
			_siap_musuh(e)
		var irama: float = _irama(e)
		if irama == 0.0:
			continue
		_peraga_musuh(e).rangka.alas = _alas(e, frak)
		_peraga_musuh(e).musuh(e, frak, 0.0 if diam else dt * irama)
	_gambar_bahaya(frak, 0.0 if diam else dt)
	efek.perbarui(dt * (0.25 if diam else 1.0), kamera)
	var incaran: Variant = null
	# Yang sedang di bawah tanah tidak diikuti kamera. Begitu ia muncul, kuncinya berlaku lagi.
	var dikunci: bool = p.kunci != null and not p.kunci.tersembunyi()
	if dikunci:
		incaran = Peraga.letak(p.kunci, frak)
	elif p.state == Pemain.TEBAS:
		var dekat: Musuh = arena.terdekat(p.letak, 5.0)
		if dekat != null:
			incaran = Peraga.letak(dekat, frak)
	kamera.perbarui(dt, Peraga.letak(p, frak), p.laju_datar(), incaran, dikunci, arena.medan, p.state == Pemain.DASH)
	grafik.perbarui(kamera, dt, not jeda and not p.mati() and papan.halaman.is_empty() and papan.gelap == 0.0)
	# Badan sendiri disembunyikan bila kamera terdesak sampai ke punggung.
	if _rakit < 0.0 and not p.mati():
		peraga.rangka.visible = kamera.position.distance_to(Peraga.letak(p, frak) + Vector3(0, 1.3, 0)) > 0.75
	papan.perbarui(dt)


## Botol dan jarum di udara, tempat jatuhnya, genangan, dan gelombang kejut.
func _gambar_bahaya(frak: float, dt: float) -> void:
	efek.cakram.clear()
	for l: Lemparan in _benda.keys():
		var m: MeshInstance3D = _benda[l]
		if l.habis:
			m.queue_free()
			_benda.erase(l)
			continue
		m.position = l.letak_lalu.lerp(l.letak, frak)
		if l.jenis == Lemparan.BOTOL:
			m.rotation += Vector3(9.0, 2.0, 4.0) * dt
			if not l.balik:
				# Makin dekat jatuhnya, cincin dalamnya makin rapat ke pusat.
				var u: float = clampf(float(l.sisa) / 60.0, 0.0, 1.0)
				var w: Color = Color(1, 1, 1, 0.9) if l.kilat else Color(BALSAM, 0.65)
				var di: Vector3 = l.tuju + Vector3(0, 0.05, 0)
				efek.cakram.append([di, Lemparan.PECAH, Lemparan.PECAH - 0.12, w, w])
				efek.cakram.append([di, Lemparan.PECAH * u, 0.0, Color(w, 0.28), Color(w, 0.12)])
		elif l.laju.length() > 0.1:
			m.basis = Basis.looking_at(l.laju if not l.balik else -l.laju)
			if l.jenis == Lemparan.KAIT and l.dari != null and _tampil_musuh.has(l.dari):
				var dari: Vector3 = m.to_local(_peraga_musuh(l.dari).rangka.tempat_lempar())
				var r: Node3D = m.get_child(0)
				if dari.length() > 0.1:
					r.basis = Basis.looking_at(-dari, Vector3.UP if absf(dari.normalized().y) < 0.9 else Vector3.RIGHT) * Basis.from_scale(Vector3(1, 1, dari.length()))
	for g: Dictionary in arena.genangan:
		var s: float = float(g["sisa"])
		var a: float = minf(1.0, s / 40.0) * (0.42 + 0.08 * sin(s * 0.18))
		var r: float = float(g["jari"]) * smoothstep(0.0, 1.0, (float(Arena.GENANG_TICK) - s) / 14.0)
		efek.cakram.append([(g["letak"] as Vector3) + Vector3(0, 0.04, 0), r, 0.0, Color(0.42, 0.6, 0.18, a), Color(0.7, 0.9, 0.3, a)])
	for k: Dictionary in arena.kejut:
		var di: Vector3 = (k["letak"] as Vector3) + Vector3(0, 0.07, 0)
		var r: float = float(k["jari"])
		var u: float = 1.0 - r / float(k["maks"]) * 0.6
		efek.cakram.append([di, r, maxf(0.0, r - 0.55), Color(1, 0.94, 0.8, u), Color(0.8, 0.3, 0.2, 0.0)])
		efek.cakram.append([di + Vector3(0, 0.22, 0), r - 0.08, r - 0.2, Color(1, 0.98, 0.9, u), Color(1, 0.9, 0.7, u * 0.5)])


## Setelah mati, tulang yang berserakan terbang kembali ke tempatnya.
func _gambar_rakit(dt: float) -> void:
	_rakit += dt
	var r: Rangka = peraga.rangka
	r.position = arena.pemain.letak
	r.rotation.y = arena.pemain.hadap
	r.salto = 0.0
	r.pasang(Peraga.Gerak.siaga(0.0))
	var isi: Array[Efek.Potong] = efek.tarik("pemain")
	var u: float = clampf(_rakit / RAKIT, 0.0, 1.0)
	var i: int = 0
	for nama: String in r.bagian:
		if i < isi.size():
			isi[i].diam = true
			var tuju: Transform3D = (r.bagian[nama] as Node3D).global_transform
			isi[i].node.global_transform = isi[i].node.global_transform.interpolate_with(tuju, pow(u, 2.2))
		i += 1
	if u >= 1.0:
		_rakit = -1.0
		efek.bersihkan()
		r.visible = true
		efek.kepul(arena.pemain.letak, 10, 2.0, 0.14)
