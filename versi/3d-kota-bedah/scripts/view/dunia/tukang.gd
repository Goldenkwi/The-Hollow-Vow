extends RefCounted
## Alat membangun satu ruangan dunia terbuka: dinding berlubang, perabot, api, dan cahaya
## yang dipanggang ke warna titiknya. Satu tukang untuk satu ruangan, jadi beberapa ruangan
## bisa dikerjakan bersamaan. Bentuk jadinya dipasang oleh dunia.gd.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const Noda := preload("res://versi/3d-kota-bedah/scripts/view/noda.gd")
const Huruf := preload("res://scripts/view/pixel_font.gd")

## Sel lembar tekstur yang dipakai bangunan, lihat tools/art/bedah/sel/.
enum { LUKISAN = 46, LEMBAR = 47, PLESTER_BIRU = 48, PAPAN = 49, PLAKAT = 50, PANEL_HIJAU = 51, ORGAN = 52, PLESTER = 53, KASA = 54, LACI = 55, UBIN = 56, KERTAS = 57, BATA = 58, LEMPENG = 59, PETI = 60, AIR = 61, PAHAT = 62, JIMAT = 63 }

const PUTIH: Color = Color(1, 1, 1, 0)
const KAYU: Color = Color(1.0, 0.92, 0.84, 0)
const KAYU_TUA: Color = Color(0.62, 0.55, 0.5, 0)
const BESI: Color = Color(0.2, 0.21, 0.25, 0)
const BAJA: Color = Color(0.62, 0.65, 0.7, 0)
const KUNINGAN: Color = Color(0.86, 0.6, 0.26, 0.04)
const TALI: Color = Color(0.56, 0.44, 0.28, 0)
const LILIN: Color = Color(0.9, 0.8, 0.58, 0.22)
const SALJU: Color = Color(0.94, 0.98, 1.04, 0)
const SALJU_TIPIS: Color = Color(0.4, 0.37, 0.36, 0)
const DARAH: Color = Color(0.3, 0.016, 0.022, 0.06)
const EMAS: Color = Color("ffb14a")

## Bentuk jadi yang dipakai berulang: peti, jasad berkafan, tengkorak, mayat di meja.
## Yang disimpan isinya, bukan modelnya: membaca model dari utas lain bisa macet.
static var pustaka: Dictionary = {}

## Bangunan tidak membuat bayangan, benda membuatnya.
var bangunan: Adonan = Adonan.new()
var benda: Adonan = Adonan.new()
var api: Adonan = Adonan.new()
## Letak dan besar pendar bundar di sekitar api.
var halo: Array = []
## Berkas cahaya yang menambah warna: [a, b, c, d, warna atas, warna bawah].
var berkas: Array = []
## [letak, warna, energi lampu, jangkauan, goyang, kuat panggang]
var lampu: Array = []
var dasar: Color = Color(0.62, 0.66, 0.72)
var kotak: Rect2 = Rect2()
var y: float = 0.0
var tinggi: float = 4.0
var di_luar: bool = false
## Yang muncul dan hilang menurut kejadian: nama -> Tukang, lihat perubahan.gd.
var sisipan: Dictionary = {}
## Tempat benda yang sedang dibuat. Semua fungsi benda memakai koordinat di dalamnya.
var t: Transform3D = Transform3D.IDENTITY
var x: Adonan = null


func _init(ruang: String = "") -> void:
	x = benda
	bangunan.serat = true
	benda.serat = true
	if ruang != "":
		kotak = Denah.RUANG[ruang]["kotak"]
		y = float(Denah.RUANG[ruang]["y"])


static func acak(n: float) -> float:
	return fposmod(sin(n * 12.9898 + 4.1) * 43758.5453, 1.0)


static func kali(w: Color, k: float) -> Color:
	return Color(w.r * k, w.g * k, w.b * k, w.a)


## Warna salju di tanah halaman. naik: tinggi bukitnya di situ, f: acak 0 sampai 1.
static func salju_di(p: Vector2, naik: float, f: float = 0.6) -> Color:
	# Lembah salju lebih kelabu, gundukan dan punggung bukitnya lebih terang.
	var lebar: float = 0.5 + 0.5 * sin(p.x * 0.21 + sin(p.y * 0.17) * 2.0) * cos(p.y * 0.19)
	return Color(0.6, 0.66, 0.76, 0).lerp(Color(0.9, 0.93, 0.97, 0), clampf(lebar * 0.7 + f * 0.3 + naik * 0.16, 0.0, 1.0))


## Cat gundukan kecil di tanah, sewarna dengan salju di sekitarnya. tebal: 0,5 di tepi jalan.
func cat_salju(p: Vector3, tebal: float = 1.0) -> void:
	var q: Vector2 = Vector2(p.x, p.z)
	cat(Adonan.Sel.POLOS, SALJU_TIPIS.lerp(salju_di(q, Denah.gunduk(q)), smoothstep(0.42, 0.98, tebal)))


## Pindah ke tempat baru: letak di dunia dan putarannya.
func di(p: Vector3, putar: float = 0.0, besar: float = 1.0) -> void:
	t = Transform3D(Basis(Vector3.UP, putar).scaled(Vector3.ONE * besar), p)


# --- Bentuk dasar, di dalam t -------------------------------------------------------------

func cat(sel: int, w: Color = PUTIH, skala: float = 1.0) -> void:
	x.pakai(sel, w, skala)


func blok(c: Vector3, u: Vector3, b: Basis = Basis.IDENTITY, kecil: float = 1.0) -> void:
	x.balok(t * c, u * t.basis.get_scale().x, t.basis.orthonormalized() * b, kecil)


func batang(p: Vector3, q: Vector3, r: float, sisi: int = 5, ujung: float = -1.0) -> void:
	x.batang(t * p, t * q, [[0.0, r], [1.0, r if ujung < 0.0 else ujung]], sisi)


## Badan putar tegak: profil [tinggi, jari-jari, terang].
func bubut(p: Vector3, profil: Array, sisi: int = 8, putar: float = 0.0) -> void:
	var c: Array[PackedVector3Array] = []
	var g: Array[float] = []
	for s: Array in profil:
		var r: PackedVector3Array = PackedVector3Array()
		for k: int in sisi:
			var u: float = TAU * (float(k) + 0.5) / float(sisi) + putar
			r.append(t * (p + Vector3(cos(u) * float(s[1]), float(s[0]), sin(u) * float(s[1]))))
		c.append(r)
		g.append(float(s[2]) if s.size() > 2 else 1.0)
	x.sambung(c, g)


func pelat(titik: Array, tebal: Vector3) -> void:
	var p: PackedVector3Array = PackedVector3Array()
	for v: Vector3 in titik:
		p.append(t * v)
	x.pelat(p, t.basis * tebal)


## Segi empat bergambar. petak: bagian sel yang dipakai, 0 sampai 1.
func gambar(c: Vector3, kanan: Vector3, atas: Vector3, sel: int, petak: Rect2 = Rect2(0, 0, 1, 1), w: Color = PUTIH) -> void:
	var o: Vector3 = t * c
	var k: Vector3 = t.basis * kanan
	var a: Vector3 = t.basis * atas
	var kk: float = k.length_squared()
	var aa: float = a.length_squared()
	x.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3:
		var q: Vector3 = p - o
		return Vector3(petak.position.x + petak.size.x * clampf(0.5 + q.dot(k) / kk * 0.5, 0.004, 0.996), petak.position.y + petak.size.y * clampf(0.5 - q.dot(a) / aa * 0.5, 0.004, 0.996), float(sel))
	x.segiempat(o - k - a, o + k - a, o + k + a, o - k + a, k.cross(a), w, w, w, w)
	x.uv_khusus = Callable()


func tempel(bentuk: String, letak: Transform3D, w: Color = PUTIH) -> void:
	x.tempel_isi(pustaka[bentuk], t * letak, Color(w.r, w.g, w.b, 1.0))


static func letak(p: Vector3, yaw: float = 0.0, pitch: float = 0.0, roll: float = 0.0, besar: float = 1.0) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(pitch, yaw, roll)).scaled(Vector3.ONE * besar), p)


func rantai(p: Vector3, q: Vector3, besar: float = 0.045, w: Color = BESI) -> void:
	cat(Adonan.Sel.POLOS, w)
	# Mata rantainya memanjang searah rantainya.
	var arah: Basis = Basis(Quaternion(Vector3.UP, (q - p).normalized()))
	var n: int = maxi(2, roundi(p.distance_to(q) / (besar * 2.4)))
	for i: int in n:
		var c: Vector3 = p.lerp(q, (float(i) + 0.5) / float(n))
		blok(c, Vector3(besar if i % 2 else besar * 0.35, besar * 2.6, besar * 0.35 if i % 2 else besar), arah)


func tali(p: Vector3, q: Vector3, kendur: float = 0.0, r: float = 0.016) -> void:
	cat(Adonan.Sel.POLOS, TALI)
	var lalu: Vector3 = p
	for i: int in 6:
		var u: float = float(i + 1) / 6.0
		var kini: Vector3 = p.lerp(q, u) + Vector3.DOWN * kendur * 4.0 * u * (1.0 - u)
		batang(lalu, kini, r, 3)
		lalu = kini


## Tulisan dari huruf piksel gamenya, satu bidang tipis untuk tiap deret titik. p: tengahnya.
func tulisan(p: Vector3, kanan: Vector3, atas: Vector3, teks: String, titik: float, w: Color = Color(0.1, 0.07, 0.06, 0)) -> void:
	var o: Vector3 = p - kanan * float(Huruf.width_of(teks)) * titik * 0.5 + atas * 3.5 * titik
	var n: Vector3 = t.basis * kanan.cross(atas)
	var maju: int = 0
	x.pakai(Adonan.Sel.POLOS, w, 1.0)
	for huruf: String in teks:
		if huruf == " ":
			maju += Huruf.SPACE_W + 1
			continue
		var baris: PackedStringArray = str(Huruf.GLYPHS[huruf if Huruf.GLYPHS.has(huruf) else "?"]).split("/")
		for j: int in baris.size():
			var i: int = 0
			while i < baris[j].length():
				var dari: int = i
				while i < baris[j].length() and baris[j][i] == "#":
					i += 1
				if i > dari:
					var a: Vector3 = o + kanan * float(maju + dari) * titik - atas * float(j) * titik
					var b: Vector3 = o + kanan * float(maju + i) * titik - atas * float(j) * titik
					x.segiempat(t * (a - atas * titik), t * (b - atas * titik), t * b, t * a, n)
				else:
					i += 1
		maju += baris[0].length() + 1


# --- Api ----------------------------------------------------------------------------------

## Lidah api. Alpha titiknya berarti seberapa goyang.
func nyala(p: Vector3, besar: float = 0.16) -> void:
	var o: Vector3 = t * p
	var r: float = besar * 0.26
	var kuning: Color = Color(1.0, 0.74, 0.3, 0.25)
	var jingga: Color = Color(1.0, 0.36, 0.07, 0.0)
	api.pakai(Adonan.Sel.POLOS, kuning, 1.0)
	for k: int in 5:
		var s: float = TAU * float(k) / 5.0
		var u: float = TAU * float(k + 1) / 5.0
		var q: Vector3 = o + Vector3(cos(s) * r, besar * 0.36, sin(s) * r)
		var w: Vector3 = o + Vector3(cos(u) * r, besar * 0.36, sin(u) * r)
		var luar: Vector3 = (q + w) * 0.5 - o
		api.segitiga(q, w, o, Vector3(luar.x, -0.1, luar.z), kuning, kuning, jingga)
		api.segitiga(q, w, o + Vector3(0, besar, 0), Vector3(luar.x, 0.02, luar.z), kuning, kuning, Color(1.0, 0.5, 0.14, 1.0))


func terangi(p: Vector3, w: Color, energi: float, jauh: float, goyang: float = 1.0, panggang_kuat: float = 0.7) -> void:
	lampu.append([t * p, w, energi, jauh, goyang, panggang_kuat])


func lilin(p: Vector3, h: float = 0.16, r: float = 0.028, hidup: bool = true) -> void:
	cat(Adonan.Sel.POLOS, LILIN if hidup else Color(0.55, 0.5, 0.4, 0))
	x.batang(t * p, t * (p + Vector3(0, h, 0)), [[0.0, r * 1.7], [0.2, r], [1.0, r * 0.9]], 5, [0.7, 0.9, 1.0])
	if hidup:
		nyala(p + Vector3(0, h, 0), 0.12)
		halo.append([t * (p + Vector3(0, h + 0.06, 0)), 0.36])


## Beberapa lilin yang meleleh jadi satu, dengan satu lampu.
func gerombol(p: Vector3, n: int, energi: float = 1.7, jauh: float = 5.5) -> void:
	for i: int in n:
		var f: float = float(i) + p.x * 3.1 + p.z * 1.7
		lilin(p + Vector3(acak(f) - 0.5, 0, acak(f * 2.3) - 0.5) * (0.12 + 0.05 * float(n)), 0.09 + 0.16 * acak(f * 5.7))
	if energi > 0.0:
		terangi(p + Vector3(0, 0.45, 0), EMAS, energi, jauh)


## Lentera besi. gantung: panjang rantai ke atas, 0 bila berdiri.
func lentera(p: Vector3, gantung: float = 0.0, energi: float = 2.2, jauh: float = 7.0) -> void:
	cat(Adonan.Sel.POLOS, BESI)
	blok(p + Vector3(0, 0.02, 0), Vector3(0.24, 0.04, 0.24))
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		batang(p + Vector3(s.x * 0.1, 0.02, s.y * 0.1), p + Vector3(s.x * 0.08, 0.33, s.y * 0.08), 0.012, 4)
	bubut(p, [[0.32, 0.15, 0.8], [0.35, 0.15], [0.45, 0.04], [0.5, 0.035]], 4, 0.0)
	if gantung > 0.0:
		rantai(p + Vector3(0, 0.5, 0), p + Vector3(0, 0.5 + gantung, 0), 0.034)
	cat(Adonan.Sel.POLOS, LILIN)
	batang(p + Vector3(0, 0.04, 0), p + Vector3(0, 0.14, 0), 0.035)
	nyala(p + Vector3(0, 0.13, 0), 0.17)
	halo.append([t * (p + Vector3(0, 0.2, 0)), 0.85])
	if energi > 0.0:
		terangi(p + Vector3(0, 0.1, 0), EMAS, energi, jauh)


# --- Dinding dan lantai -------------------------------------------------------------------

## Dinding dari titik o ke arah ke (panjang p), menghadap n. baris: tinggi garis-garisnya
## dari lantai. lubang: [dari, sampai, bawah, atas]. gaya(tinggi) -> [sel, warna, skala].
func dinding(o: Vector3, ke: Vector3, n: Vector3, panjang: float, baris: Array, lubang: Array, gaya: Callable, rapat: float = 1.1) -> void:
	var kolom: Array[float] = [0.0, panjang]
	for i: int in range(1, maxi(1, roundi(panjang / rapat))):
		kolom.append(panjang * float(i) / float(roundi(panjang / rapat)))
	var tegak: Array[float] = []
	for b: float in baris:
		tegak.append(b)
	for l: Array in lubang:
		kolom.append_array([float(l[0]), float(l[1])])
		tegak.append_array([float(l[2]), float(l[3])])
	kolom = _rapi(kolom, 0.0, panjang)
	tegak = _rapi(tegak, float(baris[0]), float(baris[-1]))
	for j: int in tegak.size() - 1:
		var tengah: float = (tegak[j] + tegak[j + 1]) * 0.5
		var g: Array = gaya.call(tengah)
		bangunan.pakai(g[0], g[1], g[2])
		for i: int in kolom.size() - 1:
			var s: float = (kolom[i] + kolom[i + 1]) * 0.5
			var kosong: bool = false
			for l: Array in lubang:
				kosong = kosong or (s > float(l[0]) and s < float(l[1]) and tengah > float(l[2]) and tengah < float(l[3]))
			if not kosong:
				bangunan.segiempat(o + ke * kolom[i] + Vector3.UP * tegak[j], o + ke * kolom[i + 1] + Vector3.UP * tegak[j], o + ke * kolom[i + 1] + Vector3.UP * tegak[j + 1], o + ke * kolom[i] + Vector3.UP * tegak[j + 1], n)


static func _rapi(isi: Array[float], dari: float, sampai: float) -> Array[float]:
	isi.sort()
	var jadi: Array[float] = []
	for v: float in isi:
		if v > dari - 0.001 and v < sampai + 0.001 and (jadi.is_empty() or v - jadi[-1] > 0.02):
			jadi.append(v)
	return jadi


## Bidang datar berpetak, untuk lantai dan langit-langit. tinggi(x, z) -> y.
func hampar(r: Rect2, naik: Callable, luar: Vector3, rapat: float = 1.0, kecuali: Array = []) -> void:
	var nx: int = maxi(1, roundi(r.size.x / rapat))
	var nz: int = maxi(1, roundi(r.size.y / rapat))
	var gx: Array[float] = []
	var gz: Array[float] = []
	for i: int in nx + 1:
		gx.append(r.position.x + r.size.x * float(i) / float(nx))
	for i: int in nz + 1:
		gz.append(r.position.y + r.size.y * float(i) / float(nz))
	for k: Rect2 in kecuali:
		gx.append_array([k.position.x, k.end.x])
		gz.append_array([k.position.y, k.end.y])
	gx = _rapi(gx, r.position.x, r.end.x)
	gz = _rapi(gz, r.position.y, r.end.y)
	for i: int in gx.size() - 1:
		for j: int in gz.size() - 1:
			var c: Vector2 = Vector2(gx[i] + gx[i + 1], gz[j] + gz[j + 1]) * 0.5
			var kosong: bool = false
			for k: Rect2 in kecuali:
				kosong = kosong or k.has_point(c)
			if kosong:
				continue
			var p: Array[Vector3] = []
			for s: Vector2 in [Vector2(gx[i], gz[j]), Vector2(gx[i + 1], gz[j]), Vector2(gx[i + 1], gz[j + 1]), Vector2(gx[i], gz[j + 1])]:
				p.append(Vector3(s.x, float(naik.call(s.x, s.y)), s.y))
			bangunan.segiempat(p[0], p[1], p[2], p[3], luar)


## Salju yang tertiup ke kaki dinding: satu gundukan menyambung yang menipis di dekat pintu.
## kosong: [dari, sampai] sepanjang dinding yang harus bersih.
func timbunan(o: Vector3, ke: Vector3, n: Vector3, panjang: float, kosong: Array = [], benih: float = 0.0) -> void:
	var ruas: int = maxi(2, roundi(panjang / 0.85))
	var lalu: Array[Vector3] = []
	bangunan.pakai(Adonan.Sel.POLOS, SALJU, 1.0)
	for i: int in ruas + 1:
		var u: float = panjang * float(i) / float(ruas)
		var tipis: float = 1.0
		for l: Array in kosong:
			var jauh: float = maxf(float(l[0]) - u, u - float(l[1]))
			tipis = minf(tipis, clampf((jauh - 0.25) / 1.3, 0.0, 1.0))
		var f: float = benih + float(i) * 1.73
		var h: float = (0.2 + 0.34 * acak(f) + 0.12 * sin(u * 0.7 + benih)) * tipis
		var l: float = (0.75 + 0.55 * acak(f * 1.9) + 0.2 * sin(u * 0.5 + benih)) * tipis
		var p: Vector3 = o + ke * u
		var kini: Array[Vector3] = [p + Vector3(0, h, 0) + n * 0.02, p + Vector3(0, h * 0.62, 0) + n * l * 0.42, p + Vector3(0, 0.015, 0) + n * l]
		if i > 0:
			for j: int in 2:
				bangunan.segiempat(lalu[j], kini[j], kini[j + 1], lalu[j + 1], n + Vector3.UP, kali(SALJU, 0.72 - 0.05 * float(j)), kali(SALJU, 0.72 - 0.05 * float(j)), kali(SALJU, 0.67 - 0.07 * float(j)), kali(SALJU, 0.67 - 0.07 * float(j)))
		lalu = kini


## Bekas darah yang diseret di lantai.
func seret(jalur: Array, lebar: float, tinggi_lantai: float, benih: float, kering: float = 0.2) -> void:
	# Darah lama: gelap dan menipis, supaya tidak terbaca seperti pita merah.
	var dari: int = bangunan._c.size()
	Noda.seret(bangunan, jalur, lebar, tinggi_lantai, benih, 0.56 + 0.44 * kering)
	_tuakan(dari)


## Menggelapkan darah yang baru saja dibuat. Lampu di dunia terbuka lebih kuat daripada di
## ruangan cerita, dan tanpa ini merahnya menyala seperti cat.
func _tuakan(dari: int) -> void:
	for i: int in range(dari, bangunan._c.size()):
		var w: Color = bangunan._c[i]
		bangunan._c[i] = Color(w.r * 0.56, w.g * 0.8, w.b * 0.7, w.a * 0.3)


## Genangan bertepi tidak rata.
func bercak(p: Vector3, r: float, benih: float, w: Color = DARAH, n: Vector3 = Vector3.UP) -> void:
	if w == DARAH and n == Vector3.UP:
		# Darah di lantai: tengahnya tebal, pinggirnya mengerak, dengan percikan di sekitarnya.
		var o: Vector2 = Vector2(p.x, p.z)
		var dari: int = bangunan._c.size()
		Noda.genang(bangunan, o, r * 0.85, p.y, Vector2.from_angle(benih * 2.4), benih, 0.58, 1.25)
		for i: int in 14:
			var ke: Vector2 = Vector2.from_angle(TAU * acak(benih + float(i) * 2.9))
			Noda._tetes(bangunan, o + ke * r * (1.1 + 0.9 * acak(benih + float(i) * 1.3)), ke, 0.012 + 0.045 * acak(benih + float(i) * 5.1), p.y, 0.5)
		_tuakan(dari)
		return
	var u: Vector3 = n.cross(Vector3.RIGHT if absf(n.x) < 0.8 else Vector3.UP).normalized()
	var v: Vector3 = n.cross(u)
	bangunan.pakai(Adonan.Sel.POLOS, w, 1.0)
	var lalu: Vector3 = Vector3.ZERO
	var awal: Vector3 = Vector3.ZERO
	for i: int in 10:
		var s: float = TAU * float(i) / 9.0
		var k: float = r * (0.55 + 0.6 * acak(benih + float(i % 9) * 3.7))
		var q: Vector3 = p + (u * cos(s) + v * sin(s)) * k
		if i > 0:
			bangunan.segitiga(p, lalu, q, n, w, kali(w, 0.7), kali(w, 0.7))
		else:
			awal = q
		lalu = q


## Permadani bermotif wajik dengan tepi emas dan rumbai. Motifnya mengikuti sisi panjang.
func permadani(c: Vector3, u: Vector2) -> void:
	var a: Adonan = bangunan
	var arah: Basis = t.basis.orthonormalized()
	var o: Vector3 = t * c
	var memanjang: bool = u.x >= u.y
	var ke: Vector3 = arah * (Vector3.RIGHT if memanjang else Vector3.BACK)
	var sisi: Vector3 = arah * (Vector3.BACK if memanjang else Vector3.RIGHT)
	var l: float = maxf(u.x, u.y)
	var w: float = minf(u.x, u.y)
	# Tanpa alas di bawahnya: dua bidang yang terlalu rapat saling berebut tampil dari jauh.
	var n: int = maxi(1, roundi(l / w))
	var petak: float = l / float(n)
	a.warna = Color.WHITE
	for i: int in n:
		a.uv_khusus = func(p: Vector3, _n: Vector3) -> Vector3:
			var q: Vector3 = p - o
			return Vector3(0.517 + 0.478 * clampf(q.dot(sisi) / w + 0.5, 0.0, 1.0), 0.004 + 0.488 * clampf((q.dot(ke) + l * 0.5) / petak - float(i), 0.0, 1.0), 30.0)
		for j: int in 3:
			for s: int in 4:
				var titik: Array[Vector3] = []
				var rona: Array[Color] = []
				for v: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
					var m: float = float(i) + float(j + v.x) / 3.0
					var g: float = float(s + v.y) / 4.0
					titik.append(o + ke * (m * petak - l * 0.5) + sisi * (g - 0.5) * w + Vector3(0, 0.018, 0))
					# Aus dan berdebu di tengah, tempat orang berjalan.
					var k: float = (0.52 + 0.24 * acak(m * 3.1 + g * 7.7)) * lerpf(1.0, 0.62, sin(g * PI) * acak(roundf(m * 1.5)))
					rona.append(Color(k * 0.76, k * 0.86, k * 0.94, 0))
				a.segiempat(titik[0], titik[1], titik[2], titik[3], Vector3.UP, rona[0], rona[1], rona[2], rona[3])
	a.uv_khusus = Callable()
	a.pakai(Adonan.Sel.POLOS, Color(0.5, 0.4, 0.24, 0), 1.0)
	var rumbai: int = roundi(w / 0.1)
	for i: int in rumbai:
		for s: float in [-1.0, 1.0]:
			var p: Vector3 = o + ke * s * l * 0.5 + sisi * ((float(i) + 0.5) / float(rumbai) - 0.5) * w + Vector3(0, 0.017, 0)
			var q: Vector3 = p + ke * s * (0.1 + 0.05 * acak(float(i) * 1.7 + s)) + sisi * 0.04 * (acak(float(i) * 3.3 + s) - 0.5) - Vector3(0, 0.006, 0)
			a.segiempat(p - sisi * 0.03, p + sisi * 0.03, q + sisi * 0.016, q - sisi * 0.016, Vector3.UP)


# --- Cahaya yang dipanggang ------------------------------------------------------------------

func panggang() -> void:
	for a: Adonan in [bangunan, benda]:
		var pakai_pojok: bool = a == bangunan
		for i: int in a._v.size():
			var c: Vector3 = terang(a._v[i], a._n[i], pakai_pojok)
			var w: Color = a._c[i]
			a._c[i] = Color(minf(w.r * c.x, 1.3), minf(w.g * c.y, 1.3), minf(w.b * c.z, 1.3), w.a)


func terang(p: Vector3, n: Vector3, pojok: bool) -> Vector3:
	var k: float = 1.0
	if di_luar:
		k = 0.82 + 0.18 * n.y
	else:
		var dy: float = absf(p.y - y)
		if pojok:
			var d: Array[float] = [minf(absf(p.x - kotak.position.x), absf(kotak.end.x - p.x)), minf(absf(p.z - kotak.position.y), absf(kotak.end.y - p.z)), minf(dy, absf(y + tinggi - p.y))]
			d.sort()
			k = lerpf(0.4, 1.0, smoothstep(0.0, 1.5, d[1])) * lerpf(0.62, 1.0, smoothstep(0.0, 1.7, d[2]))
			k *= 0.94 + 0.12 * acak(roundf(p.x * 3.0) + roundf(p.y * 3.0) * 7.3 + roundf(p.z * 3.0) * 3.1)
		else:
			k = lerpf(0.55, 1.0, smoothstep(0.0, 0.6, dy)) * (0.86 + 0.14 * n.y)
	var c: Vector3 = Vector3(dasar.r, dasar.g, dasar.b) * k
	for l: Array in lampu:
		var ke: Vector3 = (l[0] as Vector3) - p
		var jauh: float = ke.length()
		var r: float = float(l[3])
		if jauh < r:
			var u: float = 1.0 - jauh / r
			var w: Color = l[1]
			u = u * u * float(l[5]) * (0.35 + 0.65 * maxf(0.0, n.dot(ke) / maxf(jauh, 0.05)))
			c += Vector3(w.r, w.g, w.b) * u
	return c


## Mayat terbungkus kafan, rebah di lantai: kepalanya di -z, telapaknya mencuat di +z.
static func _terbungkus() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var kain: Color = Color(0.92, 0.86, 0.74, 0)
	# Kepala lalu badan: lehernya jauh lebih kecil daripada bahunya, supaya terbaca orang.
	for ruas: Array in [
		[[-0.91, 0.035, 0.04, 0.6], [-0.875, 0.082, 0.088, 1.0], [-0.79, 0.104, 0.114, 1.15], [-0.7, 0.088, 0.1, 1.0], [-0.63, 0.06, 0.066, 0.6]],
		[[-0.64, 0.066, 0.066, 0.5], [-0.59, 0.16, 0.08, 0.8], [-0.53, 0.255, 0.1, 1.05], [-0.4, 0.262, 0.124, 1.14], [-0.16, 0.19, 0.1, 0.86], [0.0, 0.2, 0.104, 1.05], [0.12, 0.185, 0.09, 0.7]]]:
		var c: Array[PackedVector3Array] = []
		var terang: Array[float] = []
		for r: Array in ruas:
			c.append(Adonan.cincin(Vector3(0, float(r[2]), r[0]), Vector3.BACK, r[1], r[2], 9, Vector3.UP))
			terang.append(r[3])
		a.pakai(KASA, kain, 2.0)
		a.sambung(c, terang)
	# Kedua kakinya dibalut sendiri-sendiri, dengan lutut yang menonjol.
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0.1 * s, 0.1, 0.04), Vector3(0.09 * s, 0.13, 0.42), [[0.0, 0.1], [0.5, 0.09], [0.85, 0.066], [1.0, 0.078]], 7, [0.8, 1.05, 0.85, 1.2])
		a.batang(Vector3(0.09 * s, 0.13, 0.42), Vector3(0.062 * s, 0.062, 0.78), [[0.0, 0.078], [0.2, 0.062], [0.45, 0.068], [0.9, 0.042], [1.0, 0.05]], 7, [1.2, 0.9, 1.05, 0.75, 0.9])
	# Hidung dan lengan yang terlipat di dada, terlihat di balik kainnya.
	a.batang(Vector3(0, 0.222, -0.8), Vector3(0, 0.222, -0.735), [[0.0, 0.01], [0.7, 0.022], [1.0, 0.008]], 5, [1.0, 1.3, 0.7])
	a.batang(Vector3(-0.25, 0.13, -0.5), Vector3(-0.26, 0.12, -0.2), [[0.0, 0.06], [0.5, 0.055], [1.0, 0.052]], 6, [1.0, 1.1, 0.9])
	a.batang(Vector3(-0.26, 0.13, -0.21), Vector3(0.07, 0.25, -0.34), [[0.0, 0.05], [0.5, 0.046], [0.85, 0.05, 0.034], [1.0, 0.02]], 6, [0.8, 1.2, 1.25, 1.0])
	# Mata dan mulut yang menembus kain, dan noda yang tengahnya paling pekat.
	for n: Array in [[Vector3(0.1, 0.25, -0.42), 0.075, 0.1, Color(0.62, 0.4, 0.3, 0)], [Vector3(0.1, 0.252, -0.42), 0.045, 0.062, Color(0.32, 0.07, 0.06, 0)], [Vector3(-0.04, 0.222, -0.8), 0.022, 0.017, Color(0.24, 0.12, 0.09, 0)], [Vector3(0.04, 0.222, -0.8), 0.022, 0.017, Color(0.24, 0.12, 0.09, 0)], [Vector3(0.0, 0.206, -0.695), 0.024, 0.016, Color(0.24, 0.1, 0.08, 0)]]:
		a.pakai(Adonan.Sel.POLOS, n[3])
		a._tutup(Adonan.cincin(n[0], Vector3.UP, n[1], n[2], 7, Vector3.BACK), Vector3.UP, a.warna)
	a.pakai(Adonan.Sel.POLOS, Color(0.36, 0.24, 0.15, 0))
	for r: Array in [[-0.635, 0.072, 0.078, 0.0], [-0.09, 0.2, 0.108, 0.0], [0.26, 0.108, 0.098, 0.1], [0.26, 0.108, 0.098, -0.1], [0.72, 0.13, 0.064, 0.0]]:
		a.sambung([Adonan.cincin(Vector3(float(r[3]), float(r[2]) - 0.004, float(r[0]) - 0.012), Vector3.BACK, r[1], r[2], 9, Vector3.UP), Adonan.cincin(Vector3(float(r[3]), float(r[2]) - 0.004, float(r[0]) + 0.012), Vector3.BACK, r[1], r[2], 9, Vector3.UP)], [0.8, 1.15])
	a.pakai(33, Color(0.8, 0.86, 0.76, 0), 5.0)
	for s: float in [-1.0, 1.0]:
		a.batang(Vector3(0.062 * s, 0.06, 0.76), Vector3(0.062 * s, 0.056, 0.88), [[0.0, 0.034], [1.0, 0.036]], 6)
		a.batang(Vector3(0.062 * s, 0.05, 0.9), Vector3(0.1 * s, 0.25, 0.94), [[0.0, 0.036], [0.5, 0.042, 0.03], [0.85, 0.044, 0.022], [1.0, 0.03, 0.014]], 6, [0.8, 1.0, 1.1, 0.9])
	# Satu lengannya lepas dari balutan.
	a.batang(Vector3(0.21, 0.13, -0.44), Vector3(0.35, 0.05, -0.16), [[0.0, 0.04], [0.5, 0.044], [1.0, 0.034]], 6, [0.7, 1.05, 0.95])
	a.batang(Vector3(0.35, 0.05, -0.16), Vector3(0.33, 0.035, 0.1), [[0.0, 0.034], [0.4, 0.036], [1.0, 0.022]], 6)
	a.batang(Vector3(0.33, 0.035, 0.1), Vector3(0.32, 0.02, 0.26), [[0.0, 0.022], [0.4, 0.044, 0.014], [0.7, 0.04, 0.012], [1.0, 0.016, 0.008]], 6)
	return a.jadi()


# --- Pustaka bentuk ---------------------------------------------------------------------------

## Dipanggil sekali di awal, sebelum ruangan-ruangan dikerjakan bersamaan.
static func siapkan_pustaka() -> void:
	if not pustaka.is_empty():
		return
	var l: Node3D = (load("res://versi/3d-kota-bedah/scripts/view/tempat/lorong.gd") as GDScript).new()
	l._buat_peti()
	pustaka["peti_badan"] = l._peti["badan"]
	pustaka["peti_tutup"] = l._peti["tutup"]
	pustaka["peti_kotak"] = l._peti["kotak"]
	pustaka["jasad"] = l._peti["jasad"]
	pustaka["kafan"] = l._peti["gantung"]
	var a: Adonan = Adonan.new()
	l._tengkorak(a, Vector3.ZERO, Vector3.BACK, 1.25, 0.0)
	pustaka["tengkorak"] = a.jadi()
	pustaka["terbungkus"] = _terbungkus()
	a = Adonan.new()
	l._roda(a, Vector3.ZERO, 0.55)
	pustaka["roda"] = a.jadi()
	l.free()
	var Rangka: GDScript = load("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
	var Mayat: GDScript = load("res://versi/3d-kota-bedah/scripts/view/dunia/mayat.gd")
	var Tulang: GDScript = load("res://versi/3d-kota-bedah/scripts/view/tulang.gd")
	# Telentang: badan ditidurkan ke belakang, kepalanya di -z.
	var lurus: Dictionary = {"ka": Vector3(0.06, -0.56, 0.02), "ki": Vector3(-0.06, -0.56, 0.0), "kaki_ka": Vector3(0.14, 0.09, 0.0), "kaki_ki": Vector3(-0.13, 0.09, 0.03), "telapak": Vector3(-30, -34, 0), "bilah": Vector3(0, -1, 0)}
	var tidur: Dictionary = lurus.duplicate()
	tidur["kepala"] = Vector3(-12, 24, 6)
	tidur["lain"] = Vector3(0, 0.5, 0)
	tidur["ki"] = Vector3(-0.3, -0.42, 0.1)
	for isi: Array in [["mayat", Mayat, tidur], ["kerangka_tidur", Tulang, lurus]]:
		var r: Node3D = Rangka.new()
		r.siapkan((isi[1] as GDScript).buat(), (isi[1] as GDScript).UKURAN)
		r.pasang(Rangka.tulis(isi[2]))
		pustaka[isi[0]] = r.bekukan(Color.WHITE, ["pedang"] as Array[String])
		r.free()
	# Yang digantung: lehernya patah ke samping, ujung kakinya jatuh ke bawah.
	var gantung: Node3D = Rangka.new()
	gantung.siapkan(Mayat.buat(), Mayat.UKURAN)
	gantung.pasang(Rangka.tulis({"kepala": Vector3(38, 14, 32), "ka": Vector3(0.03, -0.56, 0.03), "ki": Vector3(-0.03, -0.56, 0.0), "kaki_ka": Vector3(0.08, 0.05, 0.05), "kaki_ki": Vector3(-0.07, 0.03, -0.04), "telapak": Vector3(58, 50, 0), "bilah": Vector3(0, -1, 0)}))
	pustaka["tergantung"] = gantung.bekukan(Color.WHITE, ["pedang"] as Array[String])
	gantung.free()
	# Kerangka peraga yang berdiri di tiang.
	var k: Node3D = Rangka.new()
	k.siapkan(Tulang.buat(), Tulang.UKURAN)
	k.pasang(Rangka.tulis({"ka": Vector3(0.12, -0.5, 0.06), "ki": Vector3(-0.2, 0.1, 0.3), "kaki_ka": Vector3(0.12, 0.09, 0.02), "kaki_ki": Vector3(-0.1, 0.09, -0.04), "kepala": Vector3(4, 14, 0), "bilah": Vector3(0, -1, 0)}))
	pustaka["kerangka"] = k.bekukan(Color.WHITE, ["pedang"] as Array[String])
	k.free()
	# Kerangka yang duduk menunggu, kedua tangannya di lutut.
	k = Rangka.new()
	k.siapkan(Tulang.buat(), Tulang.UKURAN)
	k.pasang(Rangka.tulis({"pinggul": Vector3(0, -0.42, 0), "badan": Vector3(8, 0, 0), "kepala": Vector3(20, 10, 4), "ka": Vector3(0.05, -0.38, 0.3), "ki": Vector3(-0.05, -0.38, 0.3), "kaki_ka": Vector3(0.13, 0.08, 0.42), "kaki_ki": Vector3(-0.13, 0.08, 0.42), "bilah": Vector3(0, -1, 0)}))
	pustaka["duduk"] = k.bekukan(Color.WHITE, ["pedang"] as Array[String])
	k.free()
	for nama: String in pustaka:
		pustaka[nama] = (pustaka[nama] as ArrayMesh).surface_get_arrays(0)
