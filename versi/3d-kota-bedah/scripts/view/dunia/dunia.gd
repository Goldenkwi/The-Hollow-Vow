extends Node3D
## Panggung dunia terbuka. Ruangan dan halaman dibuat bersamaan saat dimuat, lalu yang
## digambar hanya ruangan yang bisa terlihat dari tempat pemain, menurut pintu yang terbuka.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Tukang := preload("res://versi/3d-kota-bedah/scripts/view/dunia/tukang.gd")
const Gedung := preload("res://versi/3d-kota-bedah/scripts/view/dunia/gedung.gd")
const Bangunan := preload("res://versi/3d-kota-bedah/scripts/view/dunia/bangunan.gd")
const Halaman := preload("res://versi/3d-kota-bedah/scripts/view/dunia/halaman.gd")
const Perabot := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perabot.gd")
const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const Kota := preload("res://versi/3d-kota-bedah/scripts/view/dunia/kota.gd")

## Dari ruangan mana ke ruangan mana, lewat pintu apa. Kosong: tidak berpintu.
const SAMBUNG: Array = [
	["mayat", "corong", ""], ["mayat", "bahan", "bahan"], ["bahan", "tangga_bawah", ""], ["tangga_bawah", "tangga", ""], ["tangga", "lobi", ""], ["tangga", "kakus", "kakus"],
	["lobi", "belajar", "belajar"], ["belajar", "pembelajaran", "pembelajaran"], ["lobi", "lab", "lab"], ["tangga", "tangga_atas", ""], ["tangga_atas", "aula", "aula"],
	["tangga_atas", "dosen", "dosen"], ["tangga_atas", "kakus_atas", "kakus_atas"], ["lobi", "halaman", "depan"], ["halaman", "corong", ""],
	["tangga", "halaman", "selasar"], ["halaman", "bangsal", "bangsal"], ["halaman", "bangsal", "bangsal_selatan"], ["halaman", "cuci", "cuci"], ["halaman", "gubuk", "gubuk"], ["halaman", "es", "es"],
	["halaman", "kapel", ""], ["kapel", "tangga_kripta", ""], ["tangga_kripta", "kripta", "kripta"], ["kripta", "lorong_a", ""], ["lorong_a", "tulang", ""], ["tulang", "lorong_b", ""], ["lorong_b", "bahan", "lorong"],
	["dosen", "arsip", "arsip_dosen"], ["arsip", "aula", "arsip_aula"], ["arsip", "halaman", ""], ["halaman", "kota", ""],
]
## Ruangan yang terlihat menyeberangi halaman, karena pintunya berhadapan.
const SEBERANG: Dictionary = {"bangsal": ["tangga", "kapel"], "tangga": ["bangsal"], "tangga_kripta": ["kapel"], "cuci": ["kapel"], "gubuk": ["kapel"], "es": ["kapel"], "arsip": ["kapel"]}
const TERBUKA: Array[String] = ["halaman", "kapel", "kota"]
## Suasana: warna dasar, kuatnya, kabut, awal kabut, akhir kabut, sinar utama, kuatnya.
const SUASANA: Dictionary = {
	"bawah": [Color("5f8f92"), 0.9, Color("10262a"), 8.0, 36.0, Color("a9c4bd"), 0.4],
	"dalam": [Color("66709a"), 0.95, Color("171d2b"), 10.0, 42.0, Color("ffe2b4"), 0.6],
	"halaman": [Color("7f8898"), 1.0, Color("6c727c"), 12.0, 70.0, Color("d6d6dc"), 0.72],
}
## Halaman sesudah dagingnya berhenti, saat fajarnya penuh. Urutannya sama dengan SUASANA.
const FAJAR: Array = [Color("a39a9c"), 1.08, Color("9a9093"), 16.0, 78.0, Color("ffd9b0"), 0.9]
const LAMPU_JAUH: float = 15.0

var bahan: ShaderMaterial = null
var _bahan_nyala: ShaderMaterial = null
var _bahan_halo: StandardMaterial3D = null
var _bahan_berkas: StandardMaterial3D = null
var _bahan_salju: ShaderMaterial = null
## ruang -> Node3D
var _ruang: Dictionary = {}
## Nama di Denah.PERUBAHAN -> Node3D yang ditampilkan atau disembunyikan.
var _ubah: Dictionary = {}
## [OmniLight3D, energi, goyang, ruang, benih]
var _lampu: Array = []
## id pintu -> {"daun": [[Node3D, arah]], "gembok": Node3D atau null, "u": float}
var _pintu: Dictionary = {}
var _langit: MeshInstance3D = null
var _salju: MeshInstance3D = null
var _env: Environment = null
var _utama: DirectionalLight3D = null
var _suasana: String = ""
var _ruang_lalu: String = ""
var _buka_lalu: int = -1
## Ruangan yang ikut digambar dari halaman karena pemain cukup dekat, lihat _sekilas().
var _intip: String = ""
## Penutup jendela arsip selama isinya tidak digambar.
var _gelap_arsip: MeshInstance3D = null
var _fajar: float = 0.0
## Waktu saljunya berjalan sendiri, supaya bisa melambat tanpa melompat.
var _salju_t: float = 0.0
var _t_lalu: float = 0.0


func siapkan() -> void:
	bahan = Adonan.bahan(0.0, 1.0)
	_bahan_nyala = ShaderMaterial.new()
	_bahan_nyala.shader = Shader.new()
	_bahan_nyala.shader.code = (load("res://versi/3d-kota-bedah/scripts/view/panggung.gd") as GDScript).SHADER_NYALA
	_bahan_nyala.set_shader_parameter("lembar", Adonan.lembar())
	_bahan_berkas = _tambah()
	_bahan_halo = _tambah()
	_bahan_halo.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_bahan_halo.billboard_keep_scale = true
	Tukang.siapkan_pustaka()
	napas()
	Perabot.siapkan()
	napas()
	# Bentuk ruangan dan halaman dihitung di beberapa inti sekaligus.
	var daftar: Array = []
	for id: String in Denah.RUANG:
		daftar.append(id)
	for i: int in Halaman.BAGIAN:
		daftar.append(i)
	daftar.append("luar")
	var hasil: Array = []
	hasil.resize(daftar.size())
	var kerja: Callable = func(i: int) -> void:
		if daftar[i] is int:
			hasil[i] = Halaman.bagian(daftar[i])
		elif daftar[i] == "luar":
			hasil[i] = Gedung.luar()
		elif daftar[i] == "kota":
			hasil[i] = Kota.bangun()
		else:
			hasil[i] = Bangunan.ruang(daftar[i]) if Bangunan.RUPA.has(daftar[i]) else Gedung.ruang(daftar[i])
	var tugas: int = WorkerThreadPool.add_group_task(kerja, daftar.size(), -1, true)
	while not WorkerThreadPool.is_group_task_completed(tugas):
		napas()
		OS.delay_msec(8)
	WorkerThreadPool.wait_for_group_task_completion(tugas)
	var luar: Node3D = Node3D.new()
	luar.name = "halaman"
	add_child(luar)
	_ruang["halaman"] = luar
	for i: int in daftar.size():
		if hasil[i] == null:
			push_error("Bagian dunia gagal dibuat: %s" % str(daftar[i]))
			continue
		var induk: Node3D = luar
		var nama: String = "halaman"
		if daftar[i] is String and daftar[i] != "luar":
			nama = daftar[i]
			induk = Node3D.new()
			induk.name = nama
			add_child(induk)
			_ruang[nama] = induk
		_pasang(hasil[i], induk, nama)
		napas()
	_buat_pintu()
	_buat_langit()
	_buat_suasana()
	_pilih("mayat", {})


## Menjawab Windows di sela pemuatan. Tanpa ini jendelanya ditandai "Not Responding" dan
## dikira rusak. Selama itu tombol game harus mati, lihat _ready di dunia_utama.gd.
static func napas() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.process_events()


func _tambah() -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.vertex_color_use_as_albedo = true
	m.disable_fog = true
	return m


func _pasang(k: Tukang, induk: Node3D, nama: String) -> void:
	var luar: bool = nama == "halaman"
	for a: Array in [[k.bangunan, false], [k.benda, true]]:
		if (a[0] as Adonan).banyak() > 0:
			var m: MeshInstance3D = _simpul((a[0] as Adonan).jadi(), bahan, induk)
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bool(a[1]) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if k.api.banyak() > 0:
		_simpul(k.api.jadi(), _bahan_nyala, induk)
	if not k.berkas.is_empty():
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for b: Array in k.berkas:
			for j: int in [0, 1, 2, 0, 2, 3]:
				st.set_color(b[4] if j < 2 else b[5])
				st.add_vertex(b[j])
		_simpul(st.commit(), _bahan_berkas, induk)
	if not k.halo.is_empty():
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = _cakram_halo()
		mm.instance_count = k.halo.size()
		for i: int in k.halo.size():
			var r: float = float(k.halo[i][1])
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * absf(r)), k.halo[i][0]))
			# Besar negatif berarti pendar hijau bejana.
			mm.set_instance_color(i, Color(1.0, 0.6, 0.24) if r > 0.0 else Color(0.35, 0.9, 0.4))
		var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = _bahan_halo
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		induk.add_child(mi)
	for l: Array in k.lampu:
		if float(l[2]) <= 0.0:
			continue
		var o: OmniLight3D = OmniLight3D.new()
		o.position = l[0]
		o.light_color = l[1]
		o.light_energy = l[2]
		o.omni_range = l[3]
		o.omni_attenuation = 1.2
		o.visible = false
		add_child(o)
		_lampu.append([o, l[2], l[4], nama, (l[0] as Vector3).x * 1.7 + (l[0] as Vector3).z])
	for id: String in k.sisipan:
		var n: Node3D = Node3D.new()
		n.name = id
		induk.add_child(n)
		_ubah[id] = n
		_pasang(k.sisipan[id], n, nama)
	if luar:
		k.lampu.clear()


func _simpul(bentuk: Mesh, b: Material, induk: Node3D) -> MeshInstance3D:
	var m: MeshInstance3D = MeshInstance3D.new()
	m.mesh = bentuk
	m.material_override = b
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	induk.add_child(m)
	return m


static var _halo_bentuk: ArrayMesh = null

static func _cakram_halo() -> ArrayMesh:
	if _halo_bentuk == null:
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for r: Array in [[1.0, 0.11], [0.42, 0.2]]:
			for i: int in 10:
				st.set_color(Color(1, 1, 1, r[1]))
				st.add_vertex(Vector3.ZERO)
				for j: int in 2:
					var s: float = TAU * float(i + j) / 10.0
					st.set_color(Color(1, 1, 1, 0.0))
					st.add_vertex(Vector3(cos(s), sin(s), 0) * float(r[0]))
		_halo_bentuk = st.commit()
	return _halo_bentuk


# --- Pintu -------------------------------------------------------------------------------------

func _buat_pintu() -> void:
	for id: String in Denah.PINTU:
		var p: Dictionary = Denah.pintu(id)
		var isi: Dictionary = Denah.PINTU[id]
		var n: int = isi["daun"]
		var w: float = float(p["lebar"]) / float(n)
		var pusat: Vector3 = Vector3((p["pusat"] as Vector2).x, p["y"], (p["pusat"] as Vector2).y)
		var ke: Vector3 = Vector3.RIGHT if p["sumbu"] == "x" else Vector3.BACK
		var bentuk: ArrayMesh = Gedung.daun(id, w, p["tinggi"], true)
		var daun: Array = []
		var akar: Node3D = Node3D.new()
		akar.name = "pintu_" + id
		add_child(akar)
		for i: int in n:
			var s: float = -1.0 if i == 0 else 1.0
			var engsel: Node3D = Node3D.new()
			engsel.position = pusat + ke * s * float(p["lebar"]) * 0.5
			# Daun pertama membuka ke arah ke, yang kedua sebaliknya.
			var tuju: Vector3 = -ke * s
			engsel.rotation.y = atan2(-tuju.z, tuju.x)
			akar.add_child(engsel)
			var m: MeshInstance3D = _simpul(bentuk, bahan, engsel)
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			m.layers = 3
			daun.append([engsel, engsel.rotation.y, -s])
		var gembok: Node3D = null
		if isi["kunci"] == "palang":
			var sisi: Vector2 = isi["sisi"]
			gembok = _simpul(Gedung.palang(p["lebar"]), bahan, akar)
			gembok.position = pusat + Vector3(0, 1.3, 0)
			gembok.rotation.y = atan2(sisi.x, sisi.y)
		elif isi["kunci"] == "bos":
			# Dipaku dari sisi Aula, di selatan dindingnya.
			gembok = _simpul(Gedung.palang(p["lebar"]), bahan, akar)
			gembok.position = pusat + Vector3(0, 1.3, 0)
		elif Denah.KUNCI.has(isi["kunci"]):
			gembok = _simpul(Gedung.gembok(Denah.KUNCI[isi["kunci"]]["warna"]), bahan, akar)
			gembok.position = pusat + Vector3(0, 1.35, 0)
			gembok.rotation.y = 0.0 if p["sumbu"] == "x" else PI * 0.5
		_pintu[id] = {"daun": daun, "gembok": gembok, "u": 0.0, "akar": akar, "arah": 1.0, "ke": Vector3(ke.z, 0, ke.x), "pusat": pusat}


## Dipanggil saat pintu dibuka. dari: letak pemain, supaya daunnya menjauh darinya.
func ayun_pintu(id: String, dari: Vector3) -> void:
	var p: Dictionary = _pintu[id]
	var sisi: float = signf((dari - (p["pusat"] as Vector3)).dot(p["ke"]))
	p["arah"] = 1.0 if sisi == 0.0 else sisi
	p["u"] = 0.001
	if p["gembok"] != null:
		(p["gembok"] as Node3D).visible = false
	_buka_lalu = -1


func pintu_terbuka(id: String) -> void:
	ayun_pintu(id, (_pintu[id]["pusat"] as Vector3) + (_pintu[id]["ke"] as Vector3))
	_pintu[id]["u"] = 0.98


func _gerak_pintu(dt: float) -> void:
	for id: String in _pintu:
		var p: Dictionary = _pintu[id]
		if float(p["u"]) <= 0.0 or float(p["u"]) >= 1.0:
			continue
		p["u"] = minf(1.0, float(p["u"]) + dt * 1.5)
		var u: float = 1.0 - pow(1.0 - float(p["u"]), 2.4)
		for d: Array in p["daun"]:
			var sumbu: float = 1.0 if absf((p["ke"] as Vector3).z) > 0.5 else -1.0
			(d[0] as Node3D).rotation.y = float(d[1]) + float(d[2]) * float(p["arah"]) * sumbu * u * 1.75


# --- Suasana --------------------------------------------------------------------------------------

func _buat_langit() -> void:
	var b: ShaderMaterial = ShaderMaterial.new()
	b.shader = Shader.new()
	b.shader.code = Halaman.SHADER_LANGIT
	_langit = _simpul(Halaman.langit(), b, self)
	_bahan_salju = ShaderMaterial.new()
	_bahan_salju.shader = Shader.new()
	_bahan_salju.shader.code = Halaman.SHADER_SALJU
	Halaman.atapi(_bahan_salju)
	_salju = _simpul(Halaman.salju(520), _bahan_salju, self)
	_salju.custom_aabb = AABB(Vector3(-60, -10, -60), Vector3(120, 60, 160))
	# Tanpa penutup ini orang di gang utara melihat tembus gedung lewat jendela arsip, karena
	# dinding yang dilihat dari belakang tidak digambar.
	var j: Rect2 = Denah.JENDELA_ARSIP
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color(0.05, 0.055, 0.07, 0), 1.0)
	a.segiempat(Vector3(j.position.x, j.position.y, -11.0), Vector3(j.end.x, j.position.y, -11.0), Vector3(j.end.x, j.end.y, -11.0), Vector3(j.position.x, j.end.y, -11.0), Vector3.FORWARD)
	_gelap_arsip = _simpul(a.jadi(), bahan, self)


func _buat_suasana() -> void:
	var we: WorldEnvironment = WorldEnvironment.new()
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.background_color = Color("0b0d12")
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.fog_enabled = true
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_density = 0.72
	we.environment = _env
	add_child(we)
	_utama = DirectionalLight3D.new()
	_utama.shadow_enabled = true
	_utama.shadow_bias = 0.04
	_utama.shadow_normal_bias = 0.8
	_utama.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_utama.directional_shadow_max_distance = 26.0
	add_child(_utama)
	# Cahaya tepi yang hanya mengenai tokoh.
	for l: Array in [[Vector3(-24, 205, 0), Color("8fd8d0"), 0.75], [Vector3(-18, 20, 0), Color("cfd4ff"), 0.4]]:
		var tepi: DirectionalLight3D = DirectionalLight3D.new()
		tepi.rotation_degrees = l[0]
		tepi.light_color = l[1]
		tepi.light_energy = l[2]
		tepi.light_cull_mask = 2
		add_child(tepi)


static func _golongan(ruang: String) -> String:
	if TERBUKA.has(ruang):
		return "halaman"
	return "bawah" if float(Denah.RUANG[ruang]["y"]) < 1.0 else "dalam"


func _atur_suasana(nama: String, u: float) -> void:
	var s: Array = SUASANA[nama]
	if nama == "halaman" and _fajar > 0.0:
		s = s.duplicate()
		for i: int in s.size():
			s[i] = lerp(s[i], FAJAR[i], _fajar)
	_env.ambient_light_color = _env.ambient_light_color.lerp(s[0], u)
	_env.ambient_light_energy = lerpf(_env.ambient_light_energy, s[1], u)
	_env.fog_light_color = _env.fog_light_color.lerp(s[2], u)
	_env.fog_depth_begin = lerpf(_env.fog_depth_begin, s[3], u)
	_env.fog_depth_end = lerpf(_env.fog_depth_end, s[4], u)
	_utama.light_color = _utama.light_color.lerp(s[5], u)
	_utama.light_energy = lerpf(_utama.light_energy, s[6], u)
	_utama.rotation_degrees = Vector3(-38, 142, 0) if nama == "halaman" else Vector3(-70, 34, 0)


# --- Yang tampil -------------------------------------------------------------------------------------

## Ruangan yang bisa terlihat dari satu ruangan, menyusuri pintu yang terbuka.
static func terlihat(dari: String, buka: Dictionary) -> Dictionary:
	var hasil: Dictionary = {dari: 0}
	var antre: Array[String] = [dari]
	while not antre.is_empty():
		var kini: String = antre.pop_front()
		if int(hasil[kini]) >= 3:
			continue
		for s: Array in SAMBUNG:
			for i: int in 2:
				var ke: String = s[1 - i]
				if s[i] != kini or hasil.has(ke) or (s[2] != "" and not buka.has(s[2])):
					continue
				# Dari dalam, halaman hanya terlihat lewat pintu depan. Corong ada langitnya sendiri.
				if ke == "halaman" and kini == "corong":
					continue
				# Kota dan isi arsip dari halaman hanya digambar saat dekat, lihat _sekilas().
				if kini == "halaman" and (ke == "kota" or ke == "arsip" or dari == "kota"):
					continue
				if kini == "arsip" and ke == "halaman" and dari != "arsip":
					continue
				if kini == "halaman" and not TERBUKA.has(dari) and not (SEBERANG.get(dari, []) as Array).has(ke):
					continue
				# Dari atas, dasar tangga kripta hanya terlihat sampai pintunya.
				if kini == "tangga_kripta" and TERBUKA.has(dari):
					continue
				hasil[ke] = int(hasil[kini]) + 1
				antre.append(ke)
	return hasil


func _pilih(ruang: String, buka: Dictionary) -> void:
	_ruang_lalu = ruang
	_buka_lalu = buka.size()
	var tampak: Dictionary = terlihat(ruang, buka)
	if _intip != "":
		tampak[_intip] = 1
	for id: String in _ruang:
		(_ruang[id] as Node3D).visible = tampak.has(id)
	_langit.visible = tampak.has("halaman")
	_salju.visible = tampak.has("halaman")
	_gelap_arsip.visible = tampak.has("halaman") and not tampak.has("arsip")
	for id: String in _pintu:
		var pakai: bool = false
		for s: Array in SAMBUNG:
			pakai = pakai or (s[2] == id and (tampak.has(s[0]) or tampak.has(s[1])))
		(_pintu[id]["akar"] as Node3D).visible = pakai or (id == "gerbang" and tampak.has("halaman"))


func ubah(id: String, tampil: bool) -> void:
	(_ubah[id] as Node3D).visible = tampil


## Memutar sepotong dunia di sekitar satu titik, misalnya papan meja di Rumah Es.
func putar(id: String, pusat: Vector3, sudut: float) -> void:
	var b: Basis = Basis(Vector3.UP, sudut)
	(_ubah[id] as Node3D).transform = Transform3D(b, pusat - b * pusat)


func tampak(ruang: String) -> bool:
	return _ruang.has(ruang) and (_ruang[ruang] as Node3D).visible


## Suasana berikutnya langsung berlaku, tanpa peralihan.
func segera() -> void:
	_suasana = ""


## Sejauh mana fajarnya sesudah dagingnya berhenti, 0 sampai 1.
func fajar(u: float) -> void:
	if u == _fajar:
		return
	_fajar = u
	(_langit.material_override as ShaderMaterial).set_shader_parameter("fajar", u)


func tutup_semua() -> void:
	for id: String in _pintu:
		tutup_pintu(id)


func tutup_pintu(id: String) -> void:
	var p: Dictionary = _pintu[id]
	p["u"] = 0.0
	if p["gembok"] != null:
		(p["gembok"] as Node3D).visible = true
	for d: Array in p["daun"]:
		(d[0] as Node3D).rotation.y = float(d[1])
	_buka_lalu = -1


## Atap kota terlihat di atas tembok dari seluruh halaman selatan, dan isi arsip terlihat dari
## gang di bawah jendelanya.
static func _sekilas(p: Vector3, ruang: String, mata: Vector3) -> String:
	if ruang != "halaman":
		return ""
	if maxf(p.z, mata.z) > 8.0:
		return "kota"
	var z: float = minf(p.z, mata.z)
	return "arsip" if z > -16.5 and z < -11.0 and absf(p.x + 11.4) < 6.0 else ""


## Dipanggil tiap gambar. ruang: tempat pemain, buka: pintu yang terbuka.
func lihat(p: Vector3, ruang: String, buka: Dictionary, mata: Vector3, dt: float) -> void:
	var intip: String = _sekilas(p, ruang, mata)
	if ruang != _ruang_lalu or buka.size() != _buka_lalu or intip != _intip:
		_intip = intip
		_pilih(ruang, buka)
	var s: String = _golongan(ruang)
	_atur_suasana(s, 1.0 if _suasana == "" else 1.0 - exp(-dt * 3.0))
	_suasana = s
	_langit.position = mata
	for l: Array in _lampu:
		var o: OmniLight3D = l[0]
		o.visible = (_ruang[l[3]] as Node3D).visible and o.position.distance_to(p) < LAMPU_JAUH + o.omni_range * 0.5
	_gerak_pintu(dt)


func perbarui(t: float) -> void:
	_bahan_nyala.set_shader_parameter("t", t)
	# Sesudah dagingnya berhenti, saljunya turun lebih pelan.
	_salju_t += maxf(0.0, t - _t_lalu) * lerpf(1.0, 0.35, minf(1.0, _fajar * 12.0))
	_t_lalu = t
	_bahan_salju.set_shader_parameter("t", _salju_t)
	var petak: Variant = bahan.get_shader_parameter("petak")
	if petak != null:
		_bahan_nyala.set_shader_parameter("petak", petak)
	for l: Array in _lampu:
		var o: OmniLight3D = l[0]
		if o.visible:
			var g: float = float(l[2])
			o.light_energy = float(l[1]) * (1.0 + g * (0.07 * sin(t * 9.1 + float(l[4])) + 0.05 * sin(t * 23.7 + float(l[4]) * 2.3)))


func segitiga() -> Dictionary:
	var isi: Dictionary = {}
	for id: String in _ruang:
		var n: int = 0
		for m: Node in (_ruang[id] as Node3D).get_children():
			if m is MeshInstance3D and (m as MeshInstance3D).mesh is ArrayMesh:
				n += ((m as MeshInstance3D).mesh as ArrayMesh).surface_get_array_len(0) / 3
		isi[id] = n
	return isi
