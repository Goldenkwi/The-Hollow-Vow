extends RefCounted
## Bentuk Daging Lo di dunia terbuka: daging polos yang memasang tulang pemain satu per
## satu. Tulangnya putih bersih seperti tulang pemain, supaya terbaca milik siapa.
##
## Di cerita empat tempat ia memakai tulang orang lain (tokoh/daging_berdiri.gd), jadi
## bentuk asalnya tidak diubah. Di sini hanya potongannya yang ditukar.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Tulang := preload("res://versi/3d-kota-bedah/scripts/view/tulang.gd")
const Tengkorak := preload("res://versi/3d-kota-bedah/scripts/view/tengkorak.gd")
const Daging := preload("res://versi/3d-kota-bedah/scripts/view/tokoh/daging.gd")
const Berdiri := preload("res://versi/3d-kota-bedah/scripts/view/tokoh/daging_berdiri.gd")

const BERSIH: Color = Color(1.0, 0.99, 0.95, 0.2)
const S_TULANG: int = Adonan.Sel.TULANG

## jenis -> {slot, atau "!slot" bila tulangnya belum ada: {potongan: bentuk}}
static var _siap: Dictionary = {}
static var _bilah: ArrayMesh = null


static func siapkan() -> void:
	if not _siap.is_empty():
		return
	_bilah = Berdiri._pedang()
	_siap = {"daging": _merangkak(), "daging_berdiri": _tegak()}


# --- Merangkak ------------------------------------------------------------------------------

static func _merangkak() -> Dictionary:
	return {
		"lengan": {"lengan_ka": _lengan_tulang(0.42), "hasta_ka": _hasta_tulang(0.61), "tangan_ka": _genggam(1.62)},
		"rusuk": {"dada": _kurung(Daging._dada())},
		"rahang": {"rahang": _rahang(1.24)},
	}


## Lengan atas pemain, dililit helai daging yang memegangnya di bahu.
static func _lengan_tulang(l: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	Daging.pipa(a, [Vector3(0, 0.05, 0), Vector3(0, -0.02, 0), Vector3(0, -0.09, 0.004), Vector3(0, -0.15, 0.006)], [Vector2(0.05, 0.05), Vector2(0.068, 0.064), Vector2(0.05, 0.046), Vector2(0.026, 0.026)], 7, [Daging.SEDANG, Daging.TERANG, Daging.SEDANG, Daging.GELAP], Daging.OTOT)
	a.pakai(S_TULANG, BERSIH, 3.2)
	a.tulang(Vector3(0, -0.02, 0), Vector3(0, -l, 0), 0.029, 1.6, 6)
	_lilit(a, l, 0.036, 20.0, 0.12, 0.98)
	return a.jadi()


static func _hasta_tulang(l: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.pakai(S_TULANG, BERSIH, 3.2)
	a.tulang(Vector3(0.018, 0.01, 0.0), Vector3(0.024, -l, -0.004), 0.0195, 1.7, 5)
	a.tulang(Vector3(-0.022, 0.034, 0.012), Vector3(-0.02, -l + 0.01, 0.004), 0.017, 1.7, 5)
	_lilit(a, l, 0.05, 200.0, 0.02, 0.8)
	return a.jadi()


## Satu helai daging yang memanjat tulangnya.
static func _lilit(a: Adonan, l: float, r: float, mulai: float, dari: float, sampai: float) -> void:
	for j: int in 2:
		var isi: Array = []
		for i: int in 7:
			var u: float = float(i) / 6.0
			isi.append([mulai + 180.0 * float(j) + 330.0 * u, lerpf(dari, sampai, u), r, lerpf(0.017, 0.007, u), lerpf(0.011, 0.005, u)])
		Daging.melingkar(a, 1.0, l, isi, Daging.TERANG if j == 0 else Daging.SEDANG)


static func _genggam(besar: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.tempel(Tulang._tangan(1.0, true), Transform3D(Basis.from_scale(Vector3.ONE * besar), Vector3.ZERO), BERSIH)
	return a.jadi()


## Rusuk pemain dipasang di luar dagingnya, seperti kurungan. Dagingnya menonjol di selanya.
static func _kurung(badan: ArrayMesh) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.tempel(badan, Transform3D.IDENTITY, Color(0.82, 0.78, 0.8))
	_rusuk(a)
	return a.jadi()


static func _rusuk(a: Adonan) -> void:
	a.pakai(S_TULANG, BERSIH, 3.2)
	for i: int in 7:
		var y: float = 0.36 - 0.052 * float(i)
		for s: float in [-1.0, 1.0]:
			var titik: Array = []
			var jari: Array = []
			var ruas: int = 7 if i < 5 else 5
			for k: int in ruas:
				var u: float = float(k) / 6.0
				titik.append(Daging.di_badan(Daging.BADAN, 170.0 - 162.0 * u, y - 0.055 * sin(u * PI * 0.75) + 0.012 * u, 0.024 + 0.016 * sin(u * PI), s)[0])
				jari.append(Vector2(0.0105, 0.0145) * (0.55 if ruas == 5 and k == 4 else 1.0))
			Daging.pipa(a, titik, jari, 4, [BERSIH], S_TULANG, Rect2(0, 0, 0.3, 1), Vector3.UP, PI * 0.25)
	var atas: Vector3 = Daging.di_badan(Daging.BADAN, 0.0, 0.35, 0.03, 1.0)[0]
	var bawah: Vector3 = Daging.di_badan(Daging.BADAN, 0.0, 0.13, 0.034, 1.0)[0]
	a.batang(atas, bawah, [[0.0, 0.034, 0.012], [0.2, 0.024, 0.012], [0.8, 0.028, 0.012], [1.0, 0.007, 0.006]], 5)
	# Tulang belakangnya, dari pinggang sampai tengkuk.
	for i: int in 9:
		var p: Vector3 = Daging.di_badan(Daging.BADAN, 180.0, -0.04 + 0.052 * float(i), 0.022, 1.0)[0]
		a.balok(p, Vector3(0.044, 0.03, 0.036), Basis.IDENTITY, 0.8)
		a.balok(p + Vector3(0, -0.006, 0.026), Vector3(0.013, 0.016, 0.034), Basis(Vector3.RIGHT, 0.4))


## Rahang pemain disangkutkan di pipinya. Lidahnya tetap daging.
static func _rahang(besar: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.tempel(Tengkorak.rahang(Tulang.SENDI_RAHANG), Transform3D(Basis.from_scale(Vector3(besar * 1.04, besar * 1.5, besar * 1.02)), Vector3(0, -0.02, 0.004)), BERSIH)
	Daging.pipa(a, [Vector3(0.0, -0.1, -0.02), Vector3(0.0, -0.14, -0.055), Vector3(0.006, -0.15, -0.09), Vector3(0.012, -0.142, -0.126)], [Vector2(0.024, 0.012), Vector2(0.026, 0.012), Vector2(0.02, 0.01), Vector2(0.007, 0.005)], 5, [Daging.GELAP, Daging.SEDANG, Daging.SEDANG, Daging.TERANG], Daging.OTOT, Rect2(0.2, 0, 0.4, 1), Vector3.UP)
	for s: float in [-1.0, 1.0]:
		Daging.otot(a, [[Vector3(0.082 * s, 0.03, -0.02), 0.02, 0.009, Vector3(s, 0, 0)], [Vector3(0.086 * s, -0.05, -0.024), 0.026, 0.012, Vector3(s, 0, 0)], [Vector3(0.076 * s, -0.12, -0.034), 0.012, 0.007, Vector3(s, 0, 0)]], Daging.SEDANG)
	return a.jadi()


# --- Berdiri ------------------------------------------------------------------------------------

static func _warnai(daftar: Array, w: Color) -> Array:
	var isi: Array = []
	for t: Array in daftar:
		isi.append([t[0], t[1], float(t[2]) * 1.12, w, t[4]])
	return isi


static func _tegak() -> Dictionary:
	var l: float = float(Berdiri.UKURAN["lengan"])
	var k: float = float(Berdiri.UKURAN["paha"])
	var kaki: Color = Color(0.94, 0.92, 0.87, 0.1)
	var isi: Dictionary = {
		# Berdiri berarti kakinya selalu kaki pemain: lurus dan utuh, bukan tulang patah.
		"kaki": {
			"paha_ka": Berdiri._bidai(Daging.nada(Daging.paha(1.0, k), Berdiri.TENGAH), 1.0, k, _warnai(Berdiri.PAHA_KA, kaki)), "paha_ki": Berdiri._bidai(Daging.nada(Daging.paha(-1.0, k), Berdiri.TENGAH), -1.0, k, _warnai(Berdiri.PAHA_KA, kaki)),
			"betis_ka": Berdiri._bidai(Daging.nada(Daging.betis(1.0, k, 1.0, true), Daging.JAUH), 1.0, k, _warnai(Berdiri.BETIS_KA, kaki)), "betis_ki": Berdiri._bidai(Daging.nada(Daging.betis(-1.0, k, 1.0, true), Daging.JAUH), -1.0, k, _warnai(Berdiri.BETIS_KA, kaki))},
		"lengan": {"lengan_ka": _lengan_tulang(l), "hasta_ka": _hasta_tulang(l), "tangan_ka": _genggam(1.3)},
		"!lengan": {"lengan_ka": Daging.lengan(1.0, l, 1.04), "hasta_ka": Daging.hasta(1.0, l, 1.04), "tangan_ka": Daging.tangan(1.0, Vector3(-0.12, -1, -0.1), Vector3(0.5, 0, -0.85), 1.35)},
		"rusuk": {"dada": _badan_tegak(true)}, "!rusuk": {"dada": _badan_tegak(false)},
	}
	var muka: ArrayMesh = Rangka.besarkan(Daging.kepala(), Vector3.ONE * Berdiri.BESAR, Vector3.ZERO, 0.14)
	isi["rahang"] = {"kepala": muka, "rahang": _rahang(1.28)}
	isi["!rahang"] = {"kepala": muka, "rahang": Rangka.besarkan(Daging.rahang(), Vector3.ONE * Berdiri.BESAR, -Daging.ENGSEL, 0.14)}
	return isi


## Tanpa rusuk dadanya melorot ke perut. Dengan rusuk ia tegap seperti pemiliknya.
static func _badan_tegak(rusuk: bool) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	Daging.batang_badan(a)
	var perut: Adonan = Adonan.new()
	Daging._perut(perut)
	a.tempel(perut.jadi(), Transform3D(Basis.from_scale(Vector3(1.0, 0.92, 0.6) if rusuk else Vector3(1.16, 1.08, 1.02)), Vector3(0, -0.05, 0.016) if rusuk else Vector3(0, -0.07, 0.01)))
	for i: int in a._v.size():
		var g: float = lerpf(1.0, 0.46, smoothstep(0.24, 0.16, a._v[i].y) * smoothstep(0.0, -0.06, a._v[i].z))
		a._c[i] = Color(a._c[i].r * g, a._c[i].g * g, a._c[i].b * g, a._c[i].a)
	if rusuk:
		_rusuk(a)
	Daging.pipa(a, [Vector3(-0.222, 0.405, -0.075), Vector3(-0.158, 0.468, -0.02), Vector3(-0.08, 0.5, 0.055), Vector3(0, 0.508, 0.08), Vector3(0.08, 0.5, 0.055), Vector3(0.158, 0.468, -0.02), Vector3(0.222, 0.405, -0.075)],
		[Vector2(0.022, 0.012), Vector2(0.034, 0.02), Vector2(0.038, 0.022), Vector2(0.034, 0.022), Vector2(0.038, 0.022), Vector2(0.034, 0.02), Vector2(0.022, 0.012)], 5, [Daging.KULIT_NADA], Daging.KULIT, Rect2(0, 0, 1, 0.5), Vector3.UP)
	return a.jadi()


# --- Pemasangan ------------------------------------------------------------------------------------

## Menukar potongan satu sosok menurut tulang yang ia punya. Aman dipanggil berulang pada
## sosok yang sama, karena bentuk asalnya disimpan di sosok itu.
static func pasang(r: Rangka, jenis: String, tulang: Array) -> void:
	siapkan()
	if not r.has_meta("asal"):
		var asal: Dictionary = {}
		for nama: String in r.bagian:
			asal[nama] = (r.bagian[nama] as MeshInstance3D).mesh
		r.set_meta("asal", asal)
		if not r.bagian.has("pedang"):
			var m: MeshInstance3D = MeshInstance3D.new()
			m.mesh = _bilah
			m.material_override = r.bahan
			m.layers = Rangka.LAPIS
			r.add_child(m)
			r.bagian["pedang"] = m
		r.set_meta("pedang", r.bagian["pedang"])
	var asal: Dictionary = r.get_meta("asal")
	for nama: String in asal:
		if r.bagian.has(nama):
			(r.bagian[nama] as MeshInstance3D).mesh = asal[nama]
	for syarat: String in _siap[jenis]:
		if tulang.has(syarat.trim_prefix("!")) == syarat.begins_with("!"):
			continue
		for nama: String in _siap[jenis][syarat]:
			(r.bagian[nama] as MeshInstance3D).mesh = _siap[jenis][syarat][nama]
	# Pedang yang tidak dipegang dikeluarkan dari potongannya, supaya tidak ikut pecah.
	var pedang: MeshInstance3D = r.get_meta("pedang")
	pedang.visible = tulang.has("lengan")
	if pedang.visible:
		r.bagian["pedang"] = pedang
	else:
		r.bagian.erase("pedang")
