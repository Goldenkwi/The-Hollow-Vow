extends Node3D
## Kepulan bersudut, cipratan, jejak pedang, gelombang kejut, dan potongan badan.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Medan := preload("res://versi/3d-kota-bedah/scripts/sim/medan.gd")

const PUTIH: Color = Color(1.0, 0.97, 0.9, 1.0)
const MERAH: Color = Color(0.72, 0.09, 0.12, 0.35)
const TULANG: Color = Color(0.92, 0.88, 0.78, 0.4)
const BANYAK_BUTIR: int = 220
const BANYAK_POTONG: int = 90


class Butir extends RefCounted:
	var letak: Vector3
	var laju: Vector3
	var besar: float
	var umur: float = 0.0
	var lama: float
	var warna: Color
	var berat: float
	var putar: float


class Potong extends RefCounted:
	var node: MeshInstance3D
	var laju: Vector3
	var sumbu: Vector3
	var pusing: float
	var umur: float = 0.0
	var diam: bool = false
	var milik: String = ""


var medan: Medan = null
var butir: Array[Butir] = []
var potong: Array[Potong] = []
var bahan_nyala: ShaderMaterial = null
var _titik: MultiMesh = null
var _garis: ImmediateMesh = null
var _jejak: Array = []
var _cincin: Array = []
var _bintang: Array = []
## Diisi ulang tiap gambar: [pusat, jari luar, jari dalam, warna luar, warna dalam].
var cakram: Array = []
var _acak: RandomNumberGenerator = RandomNumberGenerator.new()


func siapkan(m: Medan) -> void:
	medan = m
	_acak.seed = 7
	var a: Adonan = Adonan.new()
	a.pakai(Adonan.Sel.POLOS, Color.WHITE, 1.0)
	a.batang(Vector3(0, -1, 0), Vector3(0, 1, 0), [[0.0, 0.35], [0.28, 0.92], [0.72, 0.92], [1.0, 0.35]], 5)
	_titik = MultiMesh.new()
	_titik.transform_format = MultiMesh.TRANSFORM_3D
	_titik.use_colors = true
	_titik.mesh = a.jadi()
	_titik.instance_count = BANYAK_BUTIR
	_titik.visible_instance_count = 0
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = _titik
	bahan_nyala = Adonan.bahan(0.0, 0.8)
	mi.material_override = bahan_nyala
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 20, 40))
	add_child(mi)
	_garis = ImmediateMesh.new()
	var gi: MeshInstance3D = MeshInstance3D.new()
	gi.mesh = _garis
	gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi.custom_aabb = mi.custom_aabb
	var b: StandardMaterial3D = StandardMaterial3D.new()
	b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	b.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	b.cull_mode = BaseMaterial3D.CULL_DISABLED
	b.vertex_color_use_as_albedo = true
	b.disable_fog = true
	gi.material_override = b
	add_child(gi)


func bersihkan() -> void:
	butir.clear()
	for p: Potong in potong:
		p.node.queue_free()
	potong.clear()
	_jejak.clear()
	_cincin.clear()
	_bintang.clear()
	cakram.clear()


func _arah_acak() -> Vector3:
	return Vector3(_acak.randf_range(-1, 1), _acak.randf_range(-1, 1), _acak.randf_range(-1, 1)).normalized()


func hambur(di: Vector3, banyak: int, warna: Color, laju: float, ke: Vector3, besar: float, lama: float, berat: float) -> void:
	for _i: int in banyak:
		if butir.size() >= BANYAK_BUTIR:
			butir.pop_front()
		var b: Butir = Butir.new()
		var a: Vector3 = _arah_acak()
		b.letak = di + a * 0.12
		b.laju = (a + ke) * laju * _acak.randf_range(0.5, 1.1)
		b.besar = besar * _acak.randf_range(0.6, 1.25)
		b.lama = lama * _acak.randf_range(0.7, 1.2)
		b.warna = warna
		b.berat = berat
		b.putar = _acak.randf_range(0, TAU)
		butir.append(b)


## Kepulan melingkar di lantai, untuk mendarat dan hantaman.
func kepul(di: Vector3, banyak: int, laju: float, besar: float) -> void:
	for i: int in banyak:
		var s: float = TAU * (float(i) + _acak.randf() * 0.5) / float(banyak)
		hambur(di + Vector3(cos(s), 0.12, sin(s)) * 0.3, 1, PUTIH, laju, Vector3(cos(s), 0.3, sin(s)) * 1.6, besar, 0.42, -0.6)


func gelombang(di: Vector3, jari: float, lama: float) -> void:
	_cincin.append([di + Vector3(0, 0.06, 0), jari, lama, 0.0])


func bintang(di: Vector3, besar: float) -> void:
	_bintang.append([di, besar, 0.0, _acak.randf_range(0, TAU)])


func jejak(pangkal: Vector3, ujung: Vector3, kuat: float) -> void:
	_jejak.append([pangkal, ujung, 0.0, kuat])


func putus_jejak() -> void:
	if not _jejak.is_empty() and _jejak[-1][3] >= 0.0:
		_jejak.append([Vector3.ZERO, Vector3.ZERO, 0.0, -1.0])


## Memecah sosok menjadi potongannya. bagian: nama -> MeshInstance3D.
func pecah(bagian: Dictionary, ke: Vector3, laju: float, milik: String) -> void:
	for nama: String in bagian:
		var asal: MeshInstance3D = bagian[nama]
		if potong.size() >= BANYAK_POTONG:
			potong[0].node.queue_free()
			potong.pop_front()
		var p: Potong = Potong.new()
		p.node = MeshInstance3D.new()
		p.node.mesh = asal.mesh
		p.node.layers = asal.layers
		p.node.material_override = asal.material_override.duplicate()
		add_child(p.node)
		p.node.global_transform = asal.global_transform
		var a: Vector3 = _arah_acak()
		p.laju = ke * laju * _acak.randf_range(0.5, 1.25) + a * laju * 0.55 + Vector3(0, _acak.randf_range(2.0, 5.5), 0)
		p.sumbu = _arah_acak()
		p.pusing = _acak.randf_range(5, 15)
		p.milik = milik
		potong.append(p)


func tarik(milik: String) -> Array[Potong]:
	var isi: Array[Potong] = []
	for p: Potong in potong:
		if p.milik == milik:
			isi.append(p)
	return isi


func buang(milik: String) -> void:
	for i: int in range(potong.size() - 1, -1, -1):
		if potong[i].milik == milik:
			potong[i].node.queue_free()
			potong.remove_at(i)


func perbarui(dt: float, kamera: Camera3D) -> void:
	var n: int = 0
	for i: int in range(butir.size() - 1, -1, -1):
		var b: Butir = butir[i]
		b.umur += dt
		if b.umur >= b.lama:
			butir.remove_at(i)
			continue
		b.laju.y -= 9.8 * b.berat * dt
		b.laju *= exp(-dt * (4.5 if b.berat <= 0.0 else 0.6))
		b.letak += b.laju * dt
		if b.letak.y < 0.03 and b.berat > 0.0:
			b.letak.y = 0.03
			b.laju *= 0.2
	for b: Butir in butir:
		var u: float = b.umur / b.lama
		var s: float = b.besar * (minf(1.0, u * 7.0 + 0.35) * (1.0 - u * u * u))
		_titik.set_instance_transform(n, Transform3D(Basis.from_euler(Vector3(b.putar, b.putar * 2.0 + b.umur * 4.0, 0)).scaled(Vector3.ONE * maxf(s, 0.001)), b.letak))
		_titik.set_instance_color(n, b.warna)
		n += 1
	_titik.visible_instance_count = n
	_gerak_potong(dt)
	_gambar_garis(dt, kamera)


func _gerak_potong(dt: float) -> void:
	for i: int in range(potong.size() - 1, -1, -1):
		var p: Potong = potong[i]
		p.umur += dt
		if p.milik != "pemain" and p.umur > 7.0:
			# Tenggelam pelan lalu hilang.
			p.node.position.y -= dt * 0.35
			if p.umur > 8.2:
				p.node.queue_free()
				potong.remove_at(i)
			continue
		if p.diam:
			continue
		p.laju.y -= 19.0 * dt
		var di: Vector3 = p.node.position + p.laju * dt
		var alas: float = medan.lantai(Vector2(di.x, di.z), 0.05, p.node.position.y + 0.2) + 0.05
		var b: Medan.Balok = medan.halang(Vector2(di.x, di.z), 0.08, di.y + 0.05, di.y + 0.1)
		if b != null:
			var d: Vector2 = Medan.pisah(b, Vector2(di.x, di.z), 0.08)
			di += Vector3(d.x, 0, d.y)
			p.laju.x *= -0.35
			p.laju.z *= -0.35
		if di.y < alas:
			di.y = alas
			if absf(p.laju.y) < 1.4:
				p.diam = true
			p.laju = Vector3(p.laju.x * 0.55, -p.laju.y * 0.36, p.laju.z * 0.55)
			p.pusing *= 0.5
		p.node.position = di
		p.node.basis = Basis(p.sumbu, p.pusing * dt) * p.node.basis


func _titik_garis(p: Vector3, w: Color) -> void:
	_garis.surface_set_color(w)
	_garis.surface_add_vertex(p)


func _bidang(a: Vector3, b: Vector3, c: Vector3, d: Vector3, wa: Color, wb: Color) -> void:
	for t: Array in [[a, wa], [b, wa], [c, wb], [a, wa], [c, wb], [d, wb]]:
		_titik_garis(t[0], t[1])


func _gambar_garis(dt: float, kamera: Camera3D) -> void:
	_garis.clear_surfaces()
	for t: Array in _jejak:
		t[2] += dt
	while not _jejak.is_empty() and _jejak[0][2] > 0.2:
		_jejak.pop_front()
	for c: Array in _cincin:
		c[3] += dt
	_cincin = _cincin.filter(func(c: Array) -> bool: return c[3] < c[2])
	for s: Array in _bintang:
		s[2] += dt
	_bintang = _bintang.filter(func(s: Array) -> bool: return s[2] < 0.12)
	if _jejak.size() < 2 and _cincin.is_empty() and _bintang.is_empty() and cakram.is_empty():
		return
	_garis.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_bidang(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Color.TRANSPARENT, Color.TRANSPARENT)
	for i: int in _jejak.size() - 1:
		var a: Array = _jejak[i]
		var b: Array = _jejak[i + 1]
		if a[3] < 0.0 or b[3] < 0.0:
			continue
		var wa: Color = Color(1.0, 0.98, 0.92, minf(1.0, (1.0 - a[2] / 0.2) * 1.9) * a[3])
		var wb: Color = Color(1.0, 0.98, 0.92, minf(1.0, (1.0 - b[2] / 0.2) * 1.9) * b[3])
		# Jejak menipis ke arah pangkal bilah.
		var pa: Vector3 = (a[1] as Vector3).lerp(a[0], 1.0 - a[2] / 0.24)
		var pb: Vector3 = (b[1] as Vector3).lerp(b[0], 1.0 - b[2] / 0.24)
		_titik_garis(a[1], wa); _titik_garis(b[1], wb); _titik_garis(pb, Color(wb, wb.a * 0.12))
		_titik_garis(a[1], wa); _titik_garis(pb, Color(wb, wb.a * 0.12)); _titik_garis(pa, Color(wa, wa.a * 0.12))
	for c: Array in cakram:
		for k: int in 12:
			var s: Vector3 = Vector3(cos(TAU * float(k) / 12.0), 0, sin(TAU * float(k) / 12.0))
			var t: Vector3 = Vector3(cos(TAU * float(k + 1) / 12.0), 0, sin(TAU * float(k + 1) / 12.0))
			_bidang(c[0] + s * float(c[1]), c[0] + t * float(c[1]), c[0] + t * float(c[2]), c[0] + s * float(c[2]), c[3], c[4])
	for c: Array in _cincin:
		var u: float = c[3] / c[2]
		var r: float = float(c[1]) * (1.0 - pow(1.0 - u, 3.0))
		var tebal: float = 0.5 * (1.0 - u)
		var w: Color = Color(1.0, 0.95, 0.85, 1.0 - u)
		for k: int in 14:
			var s: Vector3 = Vector3(cos(TAU * float(k) / 14.0), 0, sin(TAU * float(k) / 14.0))
			var t: Vector3 = Vector3(cos(TAU * float(k + 1) / 14.0), 0, sin(TAU * float(k + 1) / 14.0))
			_bidang(c[0] + s * r, c[0] + t * r, c[0] + t * maxf(0.0, r - tebal), c[0] + s * maxf(0.0, r - tebal), w, Color(w, 0.0))
			_bidang(c[0] + s * r, c[0] + t * r, c[0] + t * r + Vector3(0, tebal, 0), c[0] + s * r + Vector3(0, tebal, 0), Color(w, w.a * 0.6), Color(w, 0.0))
	for s: Array in _bintang:
		var u: float = s[2] / 0.12
		var x: Vector3 = kamera.global_basis.x
		var y: Vector3 = kamera.global_basis.y
		for k: int in 5:
			var sudut: float = float(s[3]) + TAU * float(k) / 5.0
			var d: Vector3 = x * cos(sudut) + y * sin(sudut)
			var e: Vector3 = -x * sin(sudut) + y * cos(sudut)
			var l: float = float(s[1]) * (0.7 + 0.5 * float(k % 2)) * (0.5 + u)
			_titik_garis(s[0] + e * 0.07 * (1.0 - u), PUTIH)
			_titik_garis(s[0] - e * 0.07 * (1.0 - u), PUTIH)
			_titik_garis(s[0] + d * l, PUTIH)
	_garis.surface_end()
