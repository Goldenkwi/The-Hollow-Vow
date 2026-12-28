extends ColorRect
## Satu lapisan setelah dunia 3D dan sebelum papan. Saat diam tak perlu menyalin layar.

const Kamera := preload("res://versi/3d-kota-bedah/scripts/view/kamera.gd")
const BERKAS := "user://grafik_bedah.cfg"
const NAMA := ["Rendah", "Menengah", "Tinggi"]
var tingkat := 1
var gerak := true
var _bahan := ShaderMaterial.new()
var _sudut := Vector2.ZERO
var _fokus := Vector3.INF


func _init() -> void:
	_bahan.shader = preload("res://versi/3d-kota-bedah/art/gerak_kamera.gdshader")
	material = _bahan
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	var cfg := ConfigFile.new()
	if cfg.load(BERKAS) == OK:
		tingkat = clampi(int(cfg.get_value("grafik", "tingkat", 1)), 0, 2)
		gerak = bool(cfg.get_value("grafik", "gerak", true))


func simpan() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("grafik", "tingkat", tingkat)
	cfg.set_value("grafik", "gerak", gerak)
	if cfg.save(BERKAS) != OK:
		push_warning("Setelan grafik hanya berlaku untuk sesi ini.")


func terapkan(suasana: Environment) -> void:
	hentikan()
	_bahan.set_shader_parameter("tinggi", tingkat == 2)
	if suasana != null:
		suasana.glow_enabled = tingkat > 0
		suasana.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
		suasana.glow_hdr_threshold = 0.83
		suasana.glow_hdr_scale = 1.6
		suasana.glow_bloom = 0.04 if tingkat == 1 else 0.07
		suasana.glow_intensity = 0.52 if tingkat == 1 else 0.75


func hentikan() -> void:
	visible = false
	_fokus = Vector3.INF


func perbarui(k: Kamera, dt: float, main: bool) -> void:
	if not main or tingkat == 0 or not gerak or dt <= 0.0:
		hentikan()
		return
	var putar := Vector2(angle_difference(_sudut.x, k.arah), k.naik - _sudut.y)
	var pindah := k.fokus - _fokus
	_fokus = k.fokus
	_sudut = Vector2(k.arah, k.naik)
	if putar.length() > 0.48 or pindah.length_squared() > 4.0:
		visible = false
		return
	var lokal := k.basis.inverse() * pindah
	var aspek: float = size.y / maxf(1.0, size.x)
	var geser := Vector2((putar.x - lokal.x / 9.0) * aspek, putar.y + lokal.y / 9.0)
	var waktu: float = (0.009 if tingkat == 1 else 0.012) / maxf(dt, 0.001)
	geser = (geser * waktu).limit_length(0.014 if tingkat == 1 else 0.019)
	var maju := clampf(-lokal.z * waktu / 7.0, -0.035, 0.035)
	visible = geser.length() + absf(maju) > 0.0015
	if visible:
		_bahan.set_shader_parameter("geser", geser)
		_bahan.set_shader_parameter("maju", maju)
