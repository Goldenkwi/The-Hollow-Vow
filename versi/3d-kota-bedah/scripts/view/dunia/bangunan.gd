extends RefCounted
## Bangunan-bangunan di halaman: bangsal pasien, rumah cuci, gubuk penggali, rumah es, kapel
## yang runtuh, dan ruang tulang di bawahnya. Bagian dalamnya lewat ruang(), bagian luarnya
## lewat luar(), dipanggil halaman.gd menurut petaknya. Letaknya semua dari denah.gd.

const Tukang := preload("res://versi/3d-kota-bedah/scripts/view/dunia/tukang.gd")
const Perabot := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perabot.gd")
const Perubahan := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perubahan.gd")
const Isi := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perabot_isi.gd")
const Gedung := preload("res://versi/3d-kota-bedah/scripts/view/dunia/gedung.gd")
const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const P: int = Adonan.Sel.POLOS
const KAYU: int = Adonan.Sel.LANTAI
const T: float = Denah.TENGAH
const L: float = Denah.LUAR_Y
const M: float = Denah.MAKAM
const K: float = Denah.KAPEL
const BATU: Color = Color(1.12, 1.1, 1.06, 0)

## Sama dengan RUPA di gedung.gd, ditambah kulit langit-langitnya dan setinggi apa ia naik.
const RUPA: Dictionary = {
	"bangsal": {"dasar": Color(0.56, 0.55, 0.58), "lantai": [56, Color(1.8, 1.55, 1.35, 0), 0.5], "bawah": [4, Color(1.15, 1.0, 0.9, 0), 0.8], "atas": [53, Color(1.3, 1.26, 1.16, 0), 0.5], "panel": 1.2, "langit": "kapal", "tinggi": 4.4, "naik": 3.2, "kulit": [49, Color(1.05, 0.88, 0.78, 0), 0.5]},
	"cuci": {"dasar": Color(0.52, 0.56, 0.58), "lantai": [59, Color(1.05, 1.02, 1.0, 0), 0.5], "bawah": [58, Color(1.05, 0.96, 0.9, 0), 0.45], "atas": [53, Color(1.15, 1.1, 1.02, 0), 0.5], "panel": 1.6, "langit": "pelana", "tinggi": 3.6, "naik": 2.0, "kulit": [49, Color(0.85, 0.76, 0.7, 0), 0.6]},
	"gubuk": {"dasar": Color(0.52, 0.48, 0.46), "lantai": [3, Color(1.1, 0.98, 0.9, 0), 0.5], "bawah": [49, Color(1.0, 0.88, 0.8, 0), 0.6], "atas": [49, Color(1.1, 0.96, 0.86, 0), 0.6], "panel": 1.0, "langit": "pelana", "tinggi": 3.0, "naik": 1.8, "kulit": [49, Color(0.8, 0.7, 0.64, 0), 0.6]},
	"es": {"dasar": Color(0.5, 0.62, 0.74), "tinggi": 3.4},
	"tangga_kripta": {"dasar": Color(0.5, 0.58, 0.64), "tinggi": 4.4},
	"kapel": {"dasar": Color(0.6, 0.63, 0.69), "tinggi": 6.0},
	"kripta": {"dasar": Color(0.44, 0.5, 0.52), "lantai": [59, Color(1.02, 1.0, 0.96, 0), 0.5], "bawah": [62, Color(0.92, 0.9, 0.86, 0), 0.6], "atas": [58, Color(1.0, 0.98, 0.94, 0), 0.42], "panel": 1.2, "langit": "barel", "tinggi": 4.0, "naik": 1.05, "kulit": [58, Color(0.88, 0.9, 0.88, 0), 0.42]},
	"lorong_a": {"dasar": Color(0.42, 0.44, 0.44), "lantai": [59, Color(0.98, 0.94, 0.88, 0), 0.6], "bawah": [58, Color(0.8, 0.76, 0.7, 0), 0.42], "atas": [58, Color(0.8, 0.76, 0.7, 0), 0.42], "panel": 1.0, "langit": "barel", "tinggi": 4.0, "naik": 1.05, "kulit": [58, Color(0.8, 0.8, 0.76, 0), 0.42]},
	"tulang": {"dasar": Color(0.46, 0.46, 0.44), "lantai": [59, Color(1.0, 0.96, 0.9, 0), 0.5], "bawah": [58, Color(0.8, 0.76, 0.7, 0), 0.42], "atas": [58, Color(0.8, 0.76, 0.7, 0), 0.42], "panel": 1.0, "langit": "barel", "tinggi": 4.0, "naik": 1.05, "kulit": [58, Color(0.84, 0.82, 0.78, 0), 0.42]},
	"lorong_b": {"dasar": Color(0.42, 0.46, 0.46), "lantai": [59, Color(1, 0.98, 0.94, 0), 0.6], "bawah": [58, Color(1, 1, 0.96, 0), 0.42], "atas": [58, Color(1, 1, 0.96, 0), 0.42], "panel": 1.0, "langit": "barel", "tinggi": 4.0, "naik": 1.05, "kulit": [58, Color(0.88, 0.9, 0.88, 0), 0.42]},
}


static func ruang(id: String) -> Tukang:
	var k: Tukang = Tukang.new(id)
	var g: Dictionary = RUPA[id]
	k.dasar = Tukang.kali(g["dasar"], 1.2)
	k.tinggi = float(g["tinggi"])
	match id:
		"es":
			_dalam_es(k)
		"tangga_kripta":
			_dalam_tangga(k)
		"kapel":
			k.di_luar = true
			_lantai_kapel(k)
		_:
			Gedung._lantai(k, id, g)
			Gedung._dinding(k, id, g)
			_langit(k, g)
	k.x = k.benda
	for p: Array in Denah.PERABOT.get(id, []):
		Perabot.buat(k, p, k.y)
	k.t = Transform3D.IDENTITY
	_hias(k, id)
	Perubahan.sisipkan(k, id)
	k.panggang()
	return k


# --- Langit-langit ---------------------------------------------------------------------------------

## barel: kubah batu memanjang. kapal: kayu melengkung seperti lambung kapal terbalik.
## pelana: miring dua sisi. Bubungannya sejajar sisi panjang ruangan.
static func _langit(k: Tukang, g: Dictionary) -> void:
	var r: Rect2 = k.kotak
	var pusat: Vector2 = r.get_center()
	var ke_x: bool = r.size.x >= r.size.y
	var setengah: float = minf(r.size.x, r.size.y) * 0.5
	var panjang: float = maxf(r.size.x, r.size.y)
	var jenis: String = g["langit"]
	var kaki: float = k.y + (2.9 if jenis == "barel" else k.tinggi)
	var naik: float = g["naik"]
	var titik: Callable = func(u: float, v: float, turun: float) -> Vector3:
		var h: float = 1.0 - absf(u)
		if jenis == "barel":
			h = sqrt(maxf(0.0, 1.0 - u * u))
		elif jenis == "kapal":
			h = 1.0 - pow(absf(u), 1.7)
		var y: float = kaki + naik * h - turun
		if ke_x:
			return Vector3(r.position.x + r.size.x * v, y, pusat.y + u * setengah)
		return Vector3(pusat.x + u * setengah, y, r.position.y + r.size.y * v)
	k.x = k.bangunan
	k.t = Transform3D.IDENTITY
	var a: Adonan = k.bangunan
	a.pakai(g["kulit"][0], g["kulit"][1], g["kulit"][2])
	var nu: int = 6 if jenis == "pelana" else 10
	var nv: int = maxi(2, roundi(panjang / 1.2))
	for i: int in nu:
		var u0: float = -1.0 + 2.0 * float(i) / float(nu)
		var u1: float = -1.0 + 2.0 * float(i + 1) / float(nu)
		for j: int in nv:
			var v0: float = float(j) / float(nv)
			var v1: float = float(j + 1) / float(nv)
			a.segiempat(titik.call(u0, v0, 0.0), titik.call(u1, v0, 0.0), titik.call(u1, v1, 0.0), titik.call(u0, v1, 0.0), Vector3.DOWN)
	if jenis != "barel":
		# Dinding di atas kedua ujungnya, sampai menyentuh atap.
		a.pakai(g["atas"][0], g["atas"][1], g["atas"][2])
		for v: float in [0.0, 1.0]:
			var n: Vector3 = (Vector3.RIGHT if ke_x else Vector3.BACK) * (1.0 if v == 0.0 else -1.0)
			for i: int in nu:
				var p: Vector3 = titik.call(-1.0 + 2.0 * float(i) / float(nu), v, 0.0)
				var q: Vector3 = titik.call(-1.0 + 2.0 * float(i + 1) / float(nu), v, 0.0)
				a.segiempat(Vector3(p.x, kaki, p.z), Vector3(q.x, kaki, q.z), q, p, n)
	var jarak: float = {"barel": 2.4, "kapal": 1.7, "pelana": 1.5}[jenis]
	var rusuk: int = maxi(1, roundi(panjang / jarak))
	k.cat(Tukang.PAHAT if jenis == "barel" else KAYU, Color(1.12, 1.08, 1.0, 0) if jenis == "barel" else Color(1.2, 0.98, 0.84, 0), 0.9)
	for i: int in rusuk + 1:
		var v: float = clampf(float(i) / float(rusuk), 0.12 / panjang, 1.0 - 0.12 / panjang)
		var ruas: int = 2 if jenis == "pelana" else 10
		for j: int in ruas:
			k.batang(titik.call(-1.0 + 2.0 * float(j) / float(ruas), v, 0.05), titik.call(-1.0 + 2.0 * float(j + 1) / float(ruas), v, 0.05), 0.13 if jenis == "barel" else 0.09, 4)
		if jenis != "barel" and i % 2 == 0:
			var o: Vector3 = titik.call(0.0, v, 0.0)
			k.blok(Vector3(o.x, kaki - 0.06, o.z), Vector3(0.22, 0.26, setengah * 2.0) if ke_x else Vector3(setengah * 2.0, 0.26, 0.22))
			k.blok(Vector3(o.x, (kaki + o.y) * 0.5, o.z), Vector3(0.14, o.y - kaki, 0.14))
	k.x = k.benda


# --- Bagian dalam yang tidak persegi -------------------------------------------------------------------

## Rumah es: bundar, berkubah, dengan lubang di puncaknya.
static func _dalam_es(k: Tukang) -> void:
	var c: Vector2 = k.kotak.get_center()
	var jari: float = Denah.RUANG["es"]["jari"]
	var o: Vector3 = Vector3(c.x, L, c.y)
	var a: Adonan = k.bangunan
	var n: int = 22
	var celah: float = asin(1.0 / jari)
	var gaya: Callable = func(h: float) -> Array: return [Tukang.BATA, Color(1.06, 1.2, 1.34, 0) if h < 0.5 else Color(0.88, 0.98, 1.08, 0) if h < 2.2 else Color(0.78, 0.86, 0.95, 0), 0.4]
	for i: int in n:
		var s: float = PI + celah + (TAU - 2.0 * celah) * float(i) / float(n)
		var e: float = PI + celah + (TAU - 2.0 * celah) * float(i + 1) / float(n)
		var p: Vector3 = o + Vector3(cos(s), 0, sin(s)) * jari
		var q: Vector3 = o + Vector3(cos(e), 0, sin(e)) * jari
		k.dinding(p, (q - p).normalized(), (o - (p + q) * 0.5).normalized(), p.distance_to(q), [0.0, 0.5, 1.2, 2.2, 3.4], [], gaya, 2.0)
	var muka: Vector3 = Vector3(23.5, L, c.y - 1.0)
	k.dinding(muka, Vector3.BACK, Vector3.RIGHT, 2.0, [0.0, 1.2, 2.4, 3.4], [[0.3, 1.7, 0.0, 2.4]], gaya)
	Gedung._kusen(k, muka, Vector3.BACK, Vector3.RIGHT, [0.3, 1.7, 2.4, "batu"])
	# Lantai dan kubah, dalam cincin-cincin.
	for m: int in 4:
		var r0: float = jari * 1.03 * float(m) / 4.0
		var r1: float = jari * 1.03 * float(m + 1) / 4.0
		for i: int in n:
			var s: float = TAU * float(i) / float(n)
			var e: float = TAU * float(i + 1) / float(n)
			var p: Vector3 = Vector3(cos(s), 0, sin(s))
			var q: Vector3 = Vector3(cos(e), 0, sin(e))
			a.pakai(Tukang.LEMPENG, Color(0.98, 1.08, 1.2, 0), 0.5)
			a.segiempat(o + p * r0, o + q * r0, o + q * r1, o + p * r1, Vector3.UP)
			a.pakai(Tukang.BATA, Color(0.84, 0.9, 1.0, 0), 0.45)
			var h0: float = 3.4 + 2.0 * sqrt(maxf(0.0, 1.0 - pow(maxf(float(m) / 4.0, 0.14), 2.0)))
			var h1: float = 3.4 + 2.0 * sqrt(maxf(0.0, 1.0 - pow(float(m + 1) / 4.0, 2.0)))
			r0 = maxf(r0, jari * 0.14)
			a.segiempat(o + p * r0 + Vector3(0, h0, 0), o + q * r0 + Vector3(0, h0, 0), o + q * r1 + Vector3(0, h1, 0), o + p * r1 + Vector3(0, h1, 0), Vector3.DOWN)
			r0 = jari * 1.03 * float(m) / 4.0
	k.x = a
	k.cat(P, Color(0.62, 0.78, 1.0, 0.9))
	k.bubut(o + Vector3(0, 5.5, 0), [[0.0, 0.6], [0.02, 0.6]], 10)
	k.berkas.append([o + Vector3(-0.4, 5.4, 0), o + Vector3(0.4, 5.4, 0), o + Vector3(1.0, 0.6, 0), o + Vector3(-1.0, 0.6, 0), Color(0.6, 0.78, 1.0, 0.2), Color(0.5, 0.7, 1.0, 0.03)])
	k.berkas.append([o + Vector3(0, 5.4, -0.4), o + Vector3(0, 5.4, 0.4), o + Vector3(0, 0.6, 1.0), o + Vector3(0, 0.6, -1.0), Color(0.6, 0.78, 1.0, 0.2), Color(0.5, 0.7, 1.0, 0.03)])
	k.lampu.append([o + Vector3(0, 3.2, 0), Color(0.6, 0.8, 1.0), 1.4, 6.5, 0.0, 0.8])
	k.x = k.benda
	# Rak jenazah bertingkat di atas balok-balok es, telapaknya mencuat dengan nomornya.
	for i: int in 3:
		var s: float = PI * 0.5 * float(i - 1)
		k.di(o + Vector3(cos(s), 0, sin(s)) * (jari - 0.42), -s)
		k.cat(KAYU, Tukang.KAYU_TUA)
		for z: float in [-1.0, 1.0]:
			for x: float in [-0.24, 0.24]:
				k.blok(Vector3(x, 1.5, z), Vector3(0.09, 3.0, 0.09))
		for h: float in [1.42, 2.26]:
			k.cat(KAYU, Tukang.KAYU_TUA)
			k.blok(Vector3(0, h, 0), Vector3(0.62, 0.07, 2.2))
			var balik: bool = (h > 2.0) == (i % 2 == 0)
			k.tempel("terbungkus", Tukang.letak(Vector3(0, h + 0.035, 0), PI if balik else 0.0), Color(0.86, 0.95, 1.06))
			k.gambar(Vector3(-0.32, h, 0.5 - float(i) * 0.4), Vector3(0, 0, 0.13), Vector3(0, 0.08, 0), Adonan.Sel.LABEL)
			k.cat(P, Color(0.8, 0.92, 1.05, 0.12))
			for j: int in 7:
				var x: float = -1.0 + 0.32 * float(j)
				k.batang(Vector3(-0.3, h - 0.03, x), Vector3(-0.3, h - 0.12 - 0.22 * Tukang.acak(float(i * 9 + j) + h), x), 0.02, 3, 0.002)
	k.t = Transform3D.IDENTITY


## Lubang tangga dari kapel ke kripta, terbuka ke langit kecuali di dasarnya.
static func _dalam_tangga(k: Tukang) -> void:
	var r: Rect2 = Denah.RUANG["tangga_kripta"]["kotak"]
	var turun: Rect2 = Denah.TURUN_KRIPTA
	var a: Adonan = k.bangunan
	var gaya: Callable = func(h: float) -> Array: return [Tukang.PAHAT, Color(0.9, 0.9, 0.88, 0), 0.6] if h < 1.0 else [Tukang.BATA, Color(0.98, 0.98, 0.96, 0), 0.42]
	var baris: Array = [0.0, 0.16, 1.0, 2.6, 4.0, K]
	k.dinding(Vector3(r.position.x, 0, r.position.y), Vector3.BACK, Vector3.RIGHT, r.size.y, baris, [[0.7, 2.5, 0.0, 2.6]], gaya)
	k.dinding(Vector3(r.end.x, 0, r.position.y), Vector3.BACK, Vector3.LEFT, r.size.y, baris, [], gaya)
	k.dinding(Vector3(r.position.x, 0, r.position.y), Vector3.RIGHT, Vector3.BACK, r.size.x, [0.0, 0.16, 1.0, 2.6, 4.0], [], gaya)
	k.dinding(Vector3(r.position.x, 4.0, turun.position.y), Vector3.RIGHT, Vector3.BACK, r.size.x, [0.0, K - 4.0], [], func(_h: float) -> Array: return [Tukang.PAHAT, Color(1.0, 1.0, 0.98, 0), 0.7])
	Gedung._kusen(k, Vector3(r.position.x, 0, r.position.y), Vector3.BACK, Vector3.RIGHT, [0.7, 2.5, 2.6, "batu"])
	a.pakai(Tukang.LEMPENG, Color(1, 1, 0.98, 0), 0.5)
	k.hampar(Rect2(r.position.x, r.position.y, r.size.x, turun.position.y - r.position.y), func(_x: float, _z: float) -> float: return 0.0, Vector3.UP, 0.95)
	a.pakai(Tukang.BATA, Color(0.86, 0.9, 0.88, 0), 0.42)
	k.hampar(Rect2(r.position.x, r.position.y, r.size.x, turun.position.y - r.position.y), func(_x: float, _z: float) -> float: return 4.0, Vector3.DOWN, 1.1)
	var dalam: float = turun.size.y / float(Denah.ANAK_KRIPTA)
	for i: int in Denah.ANAK_KRIPTA:
		var y0: float = K * (1.0 - float(i) / float(Denah.ANAK_KRIPTA))
		var y1: float = K * (1.0 - float(i + 1) / float(Denah.ANAK_KRIPTA))
		var z0: float = turun.end.y - float(i) * dalam
		var gelap: float = 0.94 + 0.16 * Tukang.acak(float(i) * 2.3)
		a.pakai(Tukang.LEMPENG, Color(1.1 * gelap, 1.1 * gelap, 1.08 * gelap, 0), 0.7)
		if i < Denah.ANAK_KRIPTA - 1:
			a.segiempat(Vector3(r.position.x, y1, z0), Vector3(r.end.x, y1, z0), Vector3(r.end.x, y1, z0 - dalam), Vector3(r.position.x, y1, z0 - dalam), Vector3.UP)
		a.warna = Color(0.72, 0.72, 0.72, 0)
		a.segiempat(Vector3(r.position.x, y1, z0), Vector3(r.end.x, y1, z0), Vector3(r.end.x, y0, z0), Vector3(r.position.x, y0, z0), Vector3.FORWARD)
		# Salju masuk sampai belasan anak tangga pertama.
		if i < 12:
			a.pakai(P, Tukang.SALJU, 1.0)
			var w: float = 0.9 - 0.07 * float(i)
			for s: float in [0.0, 1.0]:
				var x: float = r.position.x if s == 0.0 else r.end.x
				var q: float = x + (w if s == 0.0 else -w) * (0.7 + 0.5 * Tukang.acak(float(i) + s * 9.0))
				a.segiempat(Vector3(x, y1 + 0.012, z0), Vector3(q, y1 + 0.012, z0), Vector3(q, y1 + 0.012, z0 - dalam), Vector3(x, y1 + 0.012, z0 - dalam), Vector3.UP)
	k.x = k.benda


static func _lantai_kapel(k: Tukang) -> void:
	var r: Rect2 = k.kotak
	var a: Adonan = k.bangunan
	a.pakai(Tukang.UBIN, Color(1.5, 1.45, 1.35, 0), 0.5)
	k.hampar(r, func(_x: float, _z: float) -> float: return K, Vector3.UP, 0.95, [Denah.TURUN_KRIPTA])
	k.x = a
	k.cat(Tukang.PAHAT, BATU, 0.8)
	k.blok(Vector3(0, M + 0.05, r.end.y), Vector3(r.size.x, 0.16, 0.3))
	# Pagar batu di sekeliling lubang tangga.
	var t: Rect2 = Denah.TURUN_KRIPTA
	for s: Array in [[Vector3(t.position.x - 0.12, K + 0.45, t.get_center().y - 0.12), Vector3(0.24, 0.9, t.size.y + 0.24)], [Vector3(t.end.x + 0.12, K + 0.45, t.get_center().y - 0.12), Vector3(0.24, 0.9, t.size.y + 0.24)], [Vector3(t.get_center().x, K + 0.45, t.position.y - 0.12), Vector3(t.size.x, 0.9, 0.24)]]:
		k.cat(Tukang.BATA, Color(0.98, 0.98, 0.96, 0), 0.62)
		k.blok(s[0], s[1])
		k.cat(Tukang.PAHAT, Color(0.86, 0.86, 0.82, 0), 0.8)
		k.blok((s[0] as Vector3) + Vector3(0, 0.48, 0), (s[1] as Vector3) * Vector3(1, 0, 1) + Vector3(0.12, 0.12, 0.12))
		k.cat(P, Tukang.SALJU)
		k.blok((s[0] as Vector3) + Vector3(0, 0.57, 0), (s[1] as Vector3) * Vector3(1, 0, 1) + Vector3(0.04, 0.08, 0.04), Basis.IDENTITY, 0.9)
	k.x = k.benda


# --- Hiasan ------------------------------------------------------------------------------------------------

static func _hias(k: Tukang, id: String) -> void:
	match id:
		"bangsal":
			for x: float in [29.6, 35.0, 40.2]:
				Gedung._lampu_gantung(k, Vector3(x, L + 7.2, -2.4), 3.5, 8.0)
			# Kepala-kepala di kedua ujung balok, seperti menggigitnya.
			for i: int in 5:
				var x: float = lerpf(26.72, 42.88, float(i) / 5.0) if i > 0 else 26.9
				for s: float in [-1.0, 1.0]:
					Perabot.tengkorak(k, Vector3(x, L + 4.1, -2.4 + s * 4.36), 0.0 if s < 0.0 else PI, 1.9)
			for p: Array in Denah.PERABOT["bangsal"]:
				if p[0] == "ranjang_pasien":
					var s: float = -1.0 if (p[1] as Vector2).y < 0.0 else 1.0
					var o: Vector3 = Vector3((p[1] as Vector2).x, L + 1.56, -2.4 + s * 4.57)
					k.gambar(o, Vector3(-0.2 * s, 0, 0), Vector3(0, 0.12, 0), Adonan.Sel.LABEL)
			Gedung._bingkai(k, Vector3(26.6, L + 2.6, -5.0), Vector3.BACK, Vector3.RIGHT, Vector2(1.6, 1.6), Tukang.LUKISAN)
			Gedung._bingkai(k, Vector3(26.6, L + 2.6, 0.4), Vector3.BACK, Vector3.RIGHT, Vector2(1.6, 1.6), Tukang.LEMBAR)
			Gedung._tirai(k, Vector3(42.9, L + 0.1, -4.6), Vector3.BACK, 0.9, 3.6, Color(1.2, 0.9, 0.9, 0))
			Gedung._tirai(k, Vector3(42.9, L + 0.1, -1.1), Vector3.BACK, 0.9, 3.6, Color(1.2, 0.9, 0.9, 0))
			k.permadani(Vector3(40.4, L, -2.4), Vector2(2.6, 1.6))
			k.seret([Vector2(38.2, -4.2), Vector2(36.6, -3.0), Vector2(33.4, -3.6), Vector2(29.4, -2.6), Vector2(27.0, -2.4)], 0.32, L + 0.004, 12.0)
			for b: Array in [[Vector3(30.8, L + 0.008, -4.2), 0.5], [Vector3(36.2, L + 0.008, -0.8), 0.6], [Vector3(41.0, L + 0.008, -0.6), 0.4]]:
				k.bercak(b[0], b[1], (b[0] as Vector3).x)
			for i: int in 8:
				var f: float = float(i) * 2.9 + 1.0
				k.di(Vector3(28.0 + 13.0 * Tukang.acak(f), L + 0.014, -3.8 + 2.8 * Tukang.acak(f * 1.7)), f)
				Perabot.lembar(k, Vector3.ZERO, 0.0, Vector2(0.3, 0.4), [Tukang.KERTAS, Tukang.KASA][i % 2], Rect2(0.5 * float(i % 2), 0, 0.5, 0.5))
		"cuci":
			for z: float in [-9.0, -7.0]:
				k.tali(Vector3(-41.9, L + 3.1, z), Vector3(-33.7, L + 3.1, z), 0.12, 0.014)
				for i: int in 6:
					var f: float = float(i) * 1.7 + z
					if Tukang.acak(f) < 0.8:
						# Yang di tali depan digantung di ujung kiri, supaya kualinya tidak tertutup.
						var x: float = -36.0 + 0.62 * float(i) if z < -8.0 else -41.4 + 0.5 * float(i)
						var h: float = 0.7 + 0.5 * Tukang.acak(f * 3.0)
						Isi._sprei(k, Vector3(minf(x, -34.0), L + 3.0, z), 0.36 + 0.2 * Tukang.acak(f * 2.0), h, f, Color(1.0, 0.9, 0.8, 0), [[0.0, h * 0.6, 0.2]] if i % 2 else [])
			for p: Vector3 in [Vector3(-36.0, L + 3.4, -8.0), Vector3(-39.4, L + 3.4, -6.4)]:
				k.di(p - Vector3(0, 1.0, 0))
				k.lentera(Vector3.ZERO, 0.6, 2.4, 7.5)
			k.t = Transform3D.IDENTITY
			k.x = k.bangunan
			k.cat(Tukang.BATA, Color(1.0, 0.9, 0.84, 0), 0.5)
			k.pelat([Vector3(-41.4, L + 2.5, -11.15), Vector3(-36.9, L + 2.5, -11.15), Vector3(-38.2, L + 4.2, -11.15), Vector3(-40.1, L + 4.2, -11.15)], Vector3(0, 0, 0.9))
			k.x = k.benda
			# Darahnya menetes dari keranjang sampai ke kuali.
			k.x = k.bangunan
			k.seret([Vector2(-40.4, -6.4), Vector2(-39.4, -7.2), Vector2(-38.8, -7.8), Vector2(-38.3, -8.6)], 0.2, L + 0.006, 8.0, 0.3)
			k.bercak(Vector3(-38.2, L + 0.01, -8.5), 0.36, 3.0)
			k.x = k.benda
			Gedung._bingkai(k, Vector3(-33.6, L + 2.2, -6.2), Vector3.BACK, Vector3.LEFT, Vector2(0.8, 1.0), Adonan.Sel.LABEL)
		"gubuk":
			k.di(Vector3(-27.8, L + 1.9, 40.8))
			k.lentera(Vector3.ZERO, 1.6, 1.5, 6.0)
			k.t = Transform3D.IDENTITY
			k.permadani(Vector3(-28.4, L, 40.7), Vector2(2.4, 1.5))
			Gedung._bingkai(k, Vector3(-26.0, L + 1.9, 43.4), Vector3.RIGHT, Vector3.FORWARD, Vector2(1.0, 0.8), Tukang.LEMBAR)
			# Mantel dan topinya di paku, dan daftar hitungan yang digores di papan.
			k.cat(29, Color(1.0, 0.94, 0.9, 0), 1.2)
			k.pelat([Vector3(-31.0 + 0.04, L + 1.9, 40.0), Vector3(-30.96, L + 1.9, 40.5), Vector3(-30.96, L + 0.7, 40.7), Vector3(-30.96, L + 0.6, 39.85)], Vector3(0.12, 0, 0))
			k.cat(P, Color(0.62, 0.56, 0.46, 0))
			for i: int in 22:
				var z: float = 40.9 + 0.075 * float(i % 11) + 0.05 * float(i % 11 / 5)
				k.blok(Vector3(-30.985, L + 1.75 - 0.34 * float(i / 11), z), Vector3(0.012, 0.2, 0.014), Basis(Vector3.RIGHT, 0.12 if i % 5 < 4 else 0.9))
		"kapel":
			k.permadani(Vector3(0.0, K, -28.6), Vector2(1.7, 9.0))
			k.x = k.bangunan
			for b: Array in [[Vector3(-4.6, K + 0.01, -25.0), 1.5], [Vector3(-5.2, K + 0.012, -32.6), 1.2], [Vector3(1.6, K + 0.01, -30.0), 1.1], [Vector3(-1.4, K + 0.014, -23.4), 1.3], [Vector3(4.0, K + 0.01, -23.6), 1.5], [Vector3(3.4, K + 0.012, -34.4), 1.2]]:
				k.bercak(b[0], b[1], (b[0] as Vector3).x, Color(0.86, 0.9, 0.96, 0))
			# Balok atap yang jatuh melintang di dinding timur.
			k.x = k.benda
			k.cat(KAYU, Tukang.KAYU_TUA)
			k.batang(Vector3(-6.3, K + 4.4, -29.0), Vector3(-2.6, K + 0.05, -24.6), 0.17, 4)
			for p: Array in [[Vector3(-1.5, K, -33.4), 5, 2.0], [Vector3(1.6, K, -33.6), 4, 0.0], [Vector3(-1.1, K, -26.6), 3, 0.0], [Vector3(1.15, K, -29.8), 3, 1.6], [Vector3(2.0, K, -25.2), 5, 2.2]]:
				k.di(p[0])
				k.gerombol(Vector3.ZERO, p[1], p[2], 6.0)
			k.t = Transform3D.IDENTITY
			k.berkas.append([Vector3(-0.7, K + 8.6, -36.6), Vector3(0.7, K + 8.6, -36.6), Vector3(2.0, K + 0.05, -26.0), Vector3(-2.0, K + 0.05, -26.0), Color(0.62, 0.76, 1.0, 0.13), Color(0.5, 0.68, 1.0, 0.0)])
		"tangga_kripta":
			Gedung._lampu_dinding(k, Vector3(5.5, 2.1, -34.4), Vector3.LEFT, 2.0)
			k.di(Vector3(3.0, 0, -33.4))
			k.gerombol(Vector3.ZERO, 5, 1.5, 5.0)
			k.t = Transform3D.IDENTITY
			for i: int in 5:
				var g: int = 4 + i * 5
				k.di(Vector3(5.2, K * (1.0 - float(g + 1) / float(Denah.ANAK_KRIPTA)), -25.0 - (float(g) + 0.5) * 0.29))
				k.lilin(Vector3.ZERO, 0.14, 0.03)
				k.lilin(Vector3(-0.1, 0, 0.05), 0.08, 0.028)
			k.t = Transform3D.IDENTITY
		"kripta":
			for i: int in 3:
				var z: float = -35.4 + 3.9 * float(i)
				Isi.dinding_tulang(k, Vector3(-5.98, 0.0, z), Vector3.BACK, Vector3.RIGHT, 3.2, 2.5, float(i) * 31.0)
				k.cat(Tukang.PAHAT, Color(1.12, 1.08, 1.0, 0), 0.8)
				k.blok(Vector3(-5.86, 1.45, z + 3.55), Vector3(0.36, 2.9, 0.5))
				k.blok(Vector3(1.96, 1.45, z + 3.55), Vector3(0.36, 2.9, 0.5))
			for s: float in [-1.0, 1.0]:
				Isi.dinding_tulang(k, Vector3(-2.0 + s * 2.6 - 0.9, 0.0, -35.98), Vector3.RIGHT, Vector3.BACK, 1.8, 2.5, 90.0 + s)
			# Lingkaran batok kepala di atas altarnya.
			for i: int in 15:
				var s: float = PI * (float(i) + 0.5) / 15.0
				Isi.tengkorak_kecil(k, Vector3(-2.0 + cos(s) * 1.35, 1.75 + sin(s) * 1.6, -35.94), Vector3.BACK, 0.15, float(i) * 3.1)
			for p: Array in [[Vector3(-2.0, 2.4, -30.2), 1.0], [Vector3(-2.0, 2.4, -26.0), 1.0]]:
				k.di(p[0])
				k.lentera(Vector3.ZERO, p[1], 2.6, 7.5)
			for p: Array in [[Vector3(-3.1, 0, -29.0), 4, 0.0], [Vector3(-0.8, 0, -28.9), 5, 1.4], [Vector3(-5.3, 0, -25.0), 5, 1.6]]:
				k.di(p[0])
				k.gerombol(Vector3.ZERO, p[1], p[2], 5.0)
			k.t = Transform3D.IDENTITY
			k.permadani(Vector3(-2.0, 0.0, -30.4), Vector2(1.5, 7.4))
			k.bercak(Vector3(-1.6, 0.03, -33.0), 0.6, 4.0)
		"lorong_a":
			for s: float in [-1.0, 1.0]:
				Isi.dinding_tulang(k, Vector3(-3.1 + s * 1.48, 0.0, -23.3), Vector3.BACK, Vector3(-s, 0, 0), 7.8, 2.7, 200.0 + s * 40.0)
			for z: float in [-21.4, -17.4]:
				k.di(Vector3(-3.1, 2.5, z))
				k.lentera(Vector3.ZERO, 0.9, 2.2, 6.0)
			k.t = Transform3D.IDENTITY
			for i: int in 9:
				var f: float = float(i) * 2.3
				k.cat(Adonan.Sel.TULANG, Color(0.8, 0.74, 0.62, 0), 4.0)
				var p: Vector3 = Vector3(-4.2 + 2.2 * Tukang.acak(f), 0.04, -23.0 + 7.4 * Tukang.acak(f * 1.9))
				k.x.tulang(p, p + Vector3(cos(f), 0, sin(f)) * 0.34, 0.022)
		"tulang":
			for d: Array in [[Vector3(-6.4, 0, -14.78), Vector3.RIGHT, Vector3.BACK, 2.1], [Vector3(-1.9, 0, -14.78), Vector3.RIGHT, Vector3.BACK, 5.9], [Vector3(-6.4, 0, -8.22), Vector3.RIGHT, Vector3.FORWARD, 7.2], [Vector3(3.2, 0, -8.22), Vector3.RIGHT, Vector3.FORWARD, 0.8], [Vector3(-6.38, 0, -14.8), Vector3.BACK, Vector3.RIGHT, 6.6], [Vector3(3.98, 0, -14.8), Vector3.BACK, Vector3.LEFT, 6.6]]:
				Isi.dinding_tulang(k, d[0], d[1], d[2], d[3], 2.7, (d[0] as Vector3).x * 7.0 + (d[0] as Vector3).z)
			# Lampu gantung dari tulang.
			for x: float in [-4.4, 1.9]:
				var o: Vector3 = Vector3(x, 2.55, -11.5)
				k.rantai(o + Vector3(0, 0.3, 0), Vector3(x, 3.9, -11.5), 0.04)
				for i: int in 8:
					var s: float = TAU * float(i) / 8.0
					var e: float = TAU * float(i + 1) / 8.0
					k.cat(Adonan.Sel.TULANG, Color(0.5, 0.45, 0.37, 0), 4.0)
					k.x.tulang(o + Vector3(cos(s), 0, sin(s)) * 0.6, o + Vector3(cos(e), 0, sin(e)) * 0.6, 0.026)
					if i % 2 == 0:
						k.x.tulang(o + Vector3(cos(s), 0, sin(s)) * 0.6, o + Vector3(0, 0.32, 0), 0.02)
						Isi.tengkorak_kecil(k, o + Vector3(cos(s), 0.06, sin(s)) * 0.64, Vector3(cos(s), 0, sin(s)), 0.11, float(i))
						k.lilin(o + Vector3(cos(s) * 0.56, 0.16, sin(s) * 0.56), 0.12, 0.024)
				k.halo.append([o, 1.2])
				k.terangi(o + Vector3(0, -0.2, 0), Tukang.EMAS, 2.6, 7.5, 0.8, 0.9)
			k.bercak(Vector3(1.4, 0.008, -10.0), 0.7, 6.0)
			for i: int in 14:
				var f: float = float(i) * 3.1
				var p: Vector3 = Vector3(-6.0 + 9.6 * Tukang.acak(f), 0.04, -14.4 + 5.8 * Tukang.acak(f * 1.7))
				k.cat(Adonan.Sel.TULANG, Color(0.8, 0.74, 0.62, 0), 4.0)
				k.x.tulang(p, p + Vector3(cos(f), 0, sin(f)) * 0.36, 0.022)
		"lorong_b":
			k.di(Vector3(2.0, 2.4, -5.6))
			k.lentera(Vector3.ZERO, 1.0, 2.2, 6.0)
			k.t = Transform3D.IDENTITY
			k.seret([Vector2(2.0, -3.4), Vector2(1.9, -5.4), Vector2(2.1, -7.8)], 0.3, 0.004, 17.0)
		"es":
			for i: int in 14:
				var s: float = PI + 0.5 + (TAU - 1.0) * float(i) / 13.0
				k.cat(P, Color(0.72, 0.88, 1.0, 0.14))
				var p: Vector3 = Vector3(27.0 + cos(s) * 3.4, L + 3.7, 10.6 + sin(s) * 3.4)
				k.batang(p, p - Vector3(0, 0.4 + 0.7 * Tukang.acak(float(i) * 1.9), 0), 0.05, 4, 0.004)
			for i: int in 6:
				var s: float = PI + 0.8 + (TAU - 1.6) * (float(i) + 0.5) / 6.0
				k.di(Vector3(27.0 + cos(s) * 3.1, L, 10.6 + sin(s) * 3.1), s)
				k.cat(P, Tukang.SALJU)
				k.bubut(Vector3.ZERO, [[0.0, 0.6], [0.12, 0.42], [0.2, 0.12]], 7)
			k.t = Transform3D.IDENTITY
			Gedung._kait(k, Vector3(25.4, L + 4.6, 12.6), 1.5)
			Gedung._kait(k, Vector3(28.6, L + 4.6, 8.8), 1.3)


# --- Dari luar ------------------------------------------------------------------------------------------------

## Semua yang dibangun orang di satu petak halaman.
static func luar(k: Tukang, petak: int) -> void:
	match petak:
		0:
			_rumah(k, "gubuk", 3.0, 1.8, "pelana", [Tukang.PAPAN, Color(0.92, 0.84, 0.78, 0), 0.5])
			_cerobong(k, Vector3(-30.4, L + 4.2, 39.4), 2.6)
		1:
			_gapura(k)
		2:
			_kandang(k)
		3:
			_rumah(k, "cuci", 3.6, 2.0, "pelana", [Tukang.BATA, Color(1.02, 0.95, 0.9, 0), 0.4])
			_cerobong(k, Vector3(-39.2, L + 5.4, -10.6), 4.0)
		4:
			_rumah(k, "bangsal", 4.4, 3.2, "kapal", [Tukang.BATA, Color(1.06, 1.0, 0.94, 0), 0.38])
			_selasar(k)
			_luar_es(k)
		5:
			teras(k, -45.0, -28.0)
		6:
			teras(k, -28.0, 25.0)
			_muka_kapel(k)
		7:
			teras(k, 25.0, 45.0)
	k.t = Transform3D.IDENTITY
	k.x = k.benda


static func _kali_arah(o: Vector3, ke: Vector3, u: float, h: float, n: Vector3 = Vector3.ZERO) -> Vector3:
	return o + ke * u + Vector3(0, h, 0) + n


## Dinding luar satu bangunan persegi, pintunya menurut DINDING dan jendelanya menurut JENDELA.
static func _rumah(k: Tukang, id: String, h: float, naik: float, bentuk: String, kulit: Array) -> void:
	var r: Rect2 = (Denah.RUANG[id]["kotak"] as Rect2).grow(0.6)
	var a: Rect2 = r
	k.x = k.bangunan
	k.t = Transform3D.IDENTITY
	for s: Array in [[Vector3(a.position.x, T, a.end.y), Vector3.RIGHT, Vector3.BACK, a.size.x, "x", a.end.y - 0.3, a.position.x], [Vector3(a.position.x, T, a.position.y), Vector3.RIGHT, Vector3.FORWARD, a.size.x, "x", a.position.y + 0.3, a.position.x], [Vector3(a.position.x, T, a.position.y), Vector3.BACK, Vector3.LEFT, a.size.y, "z", a.position.x + 0.3, a.position.y], [Vector3(a.end.x, T, a.position.y), Vector3.BACK, Vector3.RIGHT, a.size.y, "z", a.end.x - 0.3, a.position.y]]:
		var o: Vector3 = s[0]
		var ke: Vector3 = s[1]
		var n: Vector3 = s[2]
		var b: Basis = Basis(ke, Vector3.UP, ke.cross(Vector3.UP))
		var lubang: Array = []
		var pintu: Array = []
		var kaca: Array = []
		for w: Array in Denah.DINDING:
			if w[0] == s[4] and absf(float(w[1]) - float(s[5])) < 0.05 and float(w[4]) == L:
				for d: Array in w[7]:
					var u: float = float(d[0]) - float(d[1]) * 0.5 - float(s[6])
					if u > 0.0 and u < float(s[3]):
						lubang.append([u, u + float(d[1]), 0.0, 0.12 + float(d[2])])
						pintu.append([u, u + float(d[1]), float(d[2]), d[3]])
		for j: Array in Gedung.JENDELA:
			var c: float = float(j[2]) - float(s[6])
			if j[0] == s[4] and absf(float(j[1]) - float(s[5])) < 0.05 and c > 0.4 and c < float(s[3]) - 0.4:
				lubang.append([c - float(j[3]), c + float(j[3]), float(j[4]) - T, float(j[5]) - T])
				kaca.append([c, float(j[3]), float(j[4]) - T, float(j[5]) - T])
		k.dinding(o, ke, n, float(s[3]), [0.0, 0.5, 1.4, 2.6, h + 0.12], lubang, func(y: float) -> Array: return [Tukang.PAHAT, Color(0.95, 0.98, 1.0, 0), 0.6] if y < 0.5 else kulit, 1.7)
		for j: Array in kaca:
			Gedung._jendela_luar(k, o, ke, n, j, b)
		for p: Array in pintu:
			Gedung._kusen(k, o + Vector3(0, 0.12, 0), ke, n, p)
			k.x = k.bangunan
			var c: float = (float(p[0]) + float(p[1])) * 0.5
			k.cat(Tukang.LEMPENG, Color(1.1, 1.14, 1.16, 0), 0.6)
			k.blok(_kali_arah(o, ke, c, 0.03, n * 0.6), Vector3(float(p[1]) - float(p[0]) + 0.8, 0.14, 1.3), b)
			# Atap kecil di atas pintu dan lentera di sampingnya.
			k.cat(KAYU, Tukang.KAYU_TUA)
			for t: float in [-1.0, 1.0]:
				k.batang(_kali_arah(o, ke, c + t * 0.95, float(p[2]) - 0.2), _kali_arah(o, ke, c + t * 0.95, float(p[2]) + 0.5, n * 0.85), 0.05, 4)
			k.pelat([_kali_arah(o, ke, c - 1.25, float(p[2]) + 0.95), _kali_arah(o, ke, c + 1.25, float(p[2]) + 0.95), _kali_arah(o, ke, c + 1.25, float(p[2]) + 0.5, n * 1.0), _kali_arah(o, ke, c - 1.25, float(p[2]) + 0.5, n * 1.0)], Vector3(0, 0.07, 0))
			k.cat(P, Tukang.SALJU)
			k.pelat([_kali_arah(o, ke, c - 1.2, float(p[2]) + 1.03), _kali_arah(o, ke, c + 1.2, float(p[2]) + 1.03), _kali_arah(o, ke, c + 1.2, float(p[2]) + 0.59, n * 0.94), _kali_arah(o, ke, c - 1.2, float(p[2]) + 0.59, n * 0.94)], Vector3(0, 0.12, 0))
			k.di(_kali_arah(o, ke, float(p[1]) + 0.55, 1.75, n * 0.3))
			k.lentera(Vector3.ZERO, 0.4, 2.4, 7.0)
			k.t = Transform3D.IDENTITY
		k.x = k.bangunan
		# Penguat sudut, dan salju di kaki dinding.
		k.cat(Tukang.PAHAT, Color(1.08, 1.07, 1.05, 0), 0.7)
		if id != "gubuk":
			for u: float in [0.0, float(s[3])]:
				k.blok(_kali_arah(o, ke, u, h * 0.42), Vector3(0.6, h * 0.84, 0.6), b, 0.86)
			if float(s[3]) > 12.0:
				for i: int in 5:
					var u: float = float(s[3]) * (float(i) + 0.5) / 5.0
					var jauh: bool = true
					for l: Array in lubang:
						jauh = jauh and (u < float(l[0]) - 0.7 or u > float(l[1]) + 0.7)
					if jauh:
						k.blok(_kali_arah(o, ke, u, 1.7, n * 0.2), Vector3(0.6, 3.4, 0.5), b, 0.86)
		k.timbunan(o, ke, n, float(s[3]), pintu, float(s[5]))
	_atap(k, r, L + h, naik, bentuk, kulit, r.position.x)
	if id == "bangsal":
		# Menara kecil di bubungannya.
		k.di(Vector3(r.get_center().x + 3.0, L + h + naik + 0.1, r.get_center().y))
		k.cat(Tukang.PAPAN, Color(0.9, 0.86, 0.84, 0), 0.7)
		k.blok(Vector3(0, 0.7, 0), Vector3(1.1, 1.8, 1.1))
		k.cat(Tukang.PETI, Color(0.55, 0.56, 0.64, 0), 0.8)
		k.bubut(Vector3(0, 1.6, 0), [[0.0, 1.0], [0.4, 0.62], [3.4, 0.05]], 4)
		k.cat(P, Tukang.SALJU)
		k.bubut(Vector3(0, 1.7, 0), [[0.0, 0.94], [0.32, 0.6], [1.2, 0.4]], 4)
		k.cat(P, Tukang.BESI)
		k.batang(Vector3(0, 4.8, 0), Vector3(0, 5.9, 0), 0.04, 4)
		k.blok(Vector3(0, 5.5, 0), Vector3(0.5, 0.07, 0.07))
		k.t = Transform3D.IDENTITY


## Atap bersalju dengan bubungan sejajar x, dinding ujungnya, teritis, dan tetes esnya.
static func _atap(k: Tukang, r: Rect2, y0: float, naik: float, bentuk: String, kulit: Array, benih: float) -> void:
	var a: Adonan = k.bangunan
	var c: Vector2 = r.get_center()
	var d: float = r.size.y * 0.5
	var h: Callable = func(u: float) -> float:
		if bentuk == "kapal":
			return y0 + 0.4 + naik * (1.0 - pow(minf(u, 1.0), 1.7)) - maxf(0.0, u - 1.0) * naik * 1.4
		return y0 + 0.25 + naik * (1.0 - u)
	var garis: Array[float] = [0.0, 0.2, 0.4, 0.6, 0.8, 1.0, 1.0 + 0.5 / d]
	var nx: int = maxi(3, roundi((r.size.x + 0.8) / 1.2))
	for s: float in [-1.0, 1.0]:
		for j: int in garis.size() - 1:
			for i: int in nx:
				var p: Array[Vector3] = []
				for q: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
					var x: float = r.position.x - 0.4 + (r.size.x + 0.8) * float(q.x) / float(nx)
					p.append(Vector3(x, float(h.call(garis[q.y])) + 0.09 * Tukang.acak(float(q.x) * 3.1 + float(q.y) * 7.7 + benih + s), c.y + s * d * garis[q.y]))
				var longsor: bool = Tukang.acak(float(i) * 5.3 + float(j) * 2.9 + s * 3.0 + benih) + 0.5 * sin(float(i) * 1.1 + float(j) * 0.7 + benih) > (0.86 if j > 2 else 1.14)
				a.pakai(Tukang.PETI if longsor else P, Color(0.62, 0.62, 0.68, 0) if longsor else Color(0.87, 0.9, 0.95, 0), 0.8)
				a.segiempat(p[0], p[1], p[2], p[3], Vector3(0, 1, s))
		var z: float = c.y + s * (d + 0.46)
		var yt: float = float(h.call(garis[-1]))
		k.cat(KAYU, Tukang.KAYU_TUA)
		k.blok(Vector3(c.x, yt - 0.06, z), Vector3(r.size.x + 0.8, 0.16, 0.14))
		k.cat(P, Color(0.72, 0.86, 1.0, 0.1))
		var es: int = int(r.size.x * 1.5)
		for i: int in es:
			var x: float = r.position.x + r.size.x * (float(i) + 0.5) / float(es)
			k.batang(Vector3(x, yt - 0.12, z), Vector3(x, yt - 0.22 - 0.5 * Tukang.acak(float(i) * 3.3 + s + benih), z), 0.032, 3, 0.002)
	a.pakai(kulit[0], kulit[1], kulit[2])
	for s: float in [-1.0, 1.0]:
		var x: float = r.position.x if s < 0.0 else r.end.x
		for t: float in [-1.0, 1.0]:
			for j: int in 5:
				var z0: float = c.y + t * d * garis[j]
				var z1: float = c.y + t * d * garis[j + 1]
				a.segiempat(Vector3(x, y0, z0), Vector3(x, y0, z1), Vector3(x, float(h.call(garis[j + 1])), z1), Vector3(x, float(h.call(garis[j])), z0), Vector3(s, 0, 0))
	for s: float in [-1.0, 1.0]:
		var x: float = r.position.x - 0.02 if s < 0.0 else r.end.x + 0.02
		k.cat(P, Color(1.0, 0.62, 0.26, 0.7))
		k.batang(Vector3(x, y0 + naik * 0.45, c.y), Vector3(x + s * 0.03, y0 + naik * 0.45, c.y), naik * 0.13, 8)
		k.cat(P, Color(0.12, 0.11, 0.13, 0))
		k.blok(Vector3(x + s * 0.04, y0 + naik * 0.45, c.y), Vector3(0.04, naik * 0.26, 0.05))
		k.blok(Vector3(x + s * 0.04, y0 + naik * 0.45, c.y), Vector3(0.04, 0.05, naik * 0.26))


static func _cerobong(k: Tukang, p: Vector3, h: float) -> void:
	k.x = k.bangunan
	k.cat(Tukang.BATA, Color(0.95, 0.86, 0.82, 0), 0.6)
	k.blok(p, Vector3(0.9, h, 0.9))
	k.blok(p + Vector3(0, h * 0.5, 0), Vector3(1.1, 0.22, 1.1))
	k.cat(P, Color(1.0, 0.5, 0.16, 0.7))
	k.blok(p + Vector3(0, h * 0.5 + 0.12, 0), Vector3(0.5, 0.04, 0.5))
	k.cat(P, Tukang.SALJU)
	for s: float in [-1.0, 1.0]:
		k.blok(p + Vector3(s * 0.42, h * 0.5 + 0.16, 0), Vector3(0.24, 0.12, 1.06), Basis.IDENTITY, 0.7)


## Lengkung lancip dari batu, titik tengah kakinya di c.
static func _lengkung(k: Tukang, c: Vector3, ke: Vector3, lebar: float, tinggi: float, r: float, sisi: int = 4) -> void:
	for s: float in [-1.0, 1.0]:
		for j: int in 5:
			var titik: Array[Vector3] = []
			for m: int in 2:
				var u: float = PI / 3.0 * float(j + m) / 5.0
				titik.append(c + ke * s * (cos(u) - 0.5) * lebar + Vector3(0, sin(u) / 0.866 * tinggi, 0))
			k.batang(titik[0], titik[1], r, sisi)


static func _gapura(k: Tukang) -> void:
	k.x = k.bangunan
	var c: Vector3 = Vector3(Denah.GAPURA.x, T, Denah.GAPURA.y)
	for s: float in [-1.0, 1.0]:
		k.cat(Tukang.PAHAT, BATU, 0.6)
		k.blok(c + Vector3(s * 2.35, 2.3, 0), Vector3(1.1, 4.6, 1.1))
		k.blok(c + Vector3(s * 2.35, 0.3, 0), Vector3(1.4, 0.6, 1.4), Basis.IDENTITY, 0.9)
		k.blok(c + Vector3(s * 2.35, 2.5, 0), Vector3(1.26, 0.2, 1.26))
		# Ruang di antara lengkung dan ambangnya.
		k.pelat([c + Vector3(s * 1.8, 2.5, -0.4), c + Vector3(s * 1.8, 4.3, -0.4), c + Vector3(s * 0.2, 4.3, -0.4), c + Vector3(s * 0.9, 3.72, -0.4)], Vector3(0, 0, 0.8))
		k.cat(P, Tukang.SALJU)
		k.blok(c + Vector3(s * 2.35, 6.02, 0), Vector3(0.7, 0.2, 0.7), Basis.IDENTITY, 0.6)
		k.cat(Tukang.PAHAT, BATU, 0.8)
		k.bubut(c + Vector3(s * 2.35, 4.6, 0), [[0.0, 0.62], [0.3, 0.6], [1.4, 0.06]], 4)
	k.cat(Tukang.PAHAT, Color(1.2, 1.17, 1.12, 0), 0.8)
	_lengkung(k, c + Vector3(0, 2.5, 0), Vector3.RIGHT, 3.6, 1.6, 0.2)
	k.cat(Tukang.BATA, Color(1.0, 0.98, 0.96, 0), 0.4)
	k.blok(c + Vector3(0, 4.66, 0), Vector3(3.7, 0.8, 0.86))
	k.pelat([c + Vector3(-1.9, 5.06, -0.35), c + Vector3(1.9, 5.06, -0.35), c + Vector3(0, 6.5, -0.35)], Vector3(0, 0, 0.7))
	k.cat(P, Tukang.SALJU)
	for s: float in [-1.0, 1.0]:
		k.pelat([c + Vector3(s * 2.0, 5.06, -0.44), c + Vector3(0, 6.56, -0.44), c + Vector3(0, 6.74, -0.44), c + Vector3(s * 2.0, 5.24, -0.44)], Vector3(0, 0, 0.88))
	k.x = k.benda
	for s: float in [-1.0, 1.0]:
		k.di(c, 0.0 if s > 0.0 else PI)
		Perabot.tengkorak(k, Vector3(0, 5.2, 0.34), 0.0, 2.4)
		k.gambar(Vector3(0, 4.66, 0.44), Vector3(1.0, 0, 0), Vector3(0, 0.24, 0), Tukang.PLAKAT, Rect2(0, 0, 0.5, 0.25), Color(1.0, 0.94, 0.82, 0.1))
	k.di(c + Vector3(0, 2.7, 0))
	k.lentera(Vector3.ZERO, 0.8, 3.0, 9.0)
	k.t = Transform3D.IDENTITY


## Gang beratap dari pintu tangga ke bangsal.
static func _selasar(k: Tukang) -> void:
	var r: Rect2 = Denah.SELASAR
	var c: Vector2 = r.get_center()
	k.x = k.bangunan
	k.cat(Tukang.LEMPENG, Color(1.1, 1.14, 1.16, 0), 0.6)
	for i: int in 6:
		k.blok(Vector3(lerpf(r.position.x, r.end.x, (float(i) + 0.5) / 6.0), T + 0.02, c.y), Vector3(r.size.x / 6.0 - 0.03, 0.1, 2.6))
	for z: float in [r.position.y + 0.2, r.end.y - 0.2]:
		for i: int in Denah.TIANG_SELASAR.size():
			var x: float = Denah.TIANG_SELASAR[i]
			k.cat(Tukang.PAHAT, BATU, 0.9)
			k.bubut(Vector3(x, T, z), [[0.0, 0.3, 0.7], [0.26, 0.3], [0.34, 0.19], [2.5, 0.17], [2.6, 0.28], [2.86, 0.32]], 8, PI / 8.0)
			if i < Denah.TIANG_SELASAR.size() - 1:
				var x1: float = Denah.TIANG_SELASAR[i + 1]
				_lengkung(k, Vector3((x + x1) * 0.5, T + 2.4, z), Vector3.RIGHT, x1 - x - 0.2, 0.78, 0.1)
				if i % 2 == 0:
					k.blok(Vector3((x + x1) * 0.5, T + 0.36, z), Vector3(x1 - x - 0.3, 0.72, 0.24))
					k.blok(Vector3((x + x1) * 0.5, T + 0.76, z), Vector3(x1 - x - 0.3, 0.1, 0.36))
					k.cat(P, Tukang.SALJU)
					k.blok(Vector3((x + x1) * 0.5, T + 0.84, z), Vector3(x1 - x - 0.4, 0.09, 0.3), Basis.IDENTITY, 0.8)
		k.cat(Tukang.PAHAT, BATU, 0.7)
		k.blok(Vector3(c.x, T + 3.3, z), Vector3(r.size.x, 0.32, 0.4))
	# Atapnya, dengan kasau yang terlihat dari bawah.
	k.cat(KAYU, Color(1.0, 0.86, 0.76, 0))
	for i: int in 7:
		var x: float = lerpf(r.position.x + 0.2, r.end.x - 0.2, float(i) / 6.0)
		k.blok(Vector3(x, T + 3.5, c.y), Vector3(0.14, 0.16, r.size.y))
		for s: float in [-1.0, 1.0]:
			k.batang(Vector3(x, T + 3.46, c.y + s * 2.2), Vector3(x, T + 4.72, c.y), 0.07, 4)
	for s: float in [-1.0, 1.0]:
		k.cat(Tukang.PAPAN, Color(0.75, 0.7, 0.68, 0), 0.6)
		k.pelat([Vector3(r.position.x, T + 3.4, c.y + s * 2.4), Vector3(r.end.x, T + 3.4, c.y + s * 2.4), Vector3(r.end.x, T + 4.84, c.y), Vector3(r.position.x, T + 4.84, c.y)], Vector3(0, 0.06, 0))
		k.cat(P, Color(0.88, 0.91, 0.96, 0))
		k.pelat([Vector3(r.position.x, T + 3.48, c.y + s * 2.42), Vector3(r.end.x, T + 3.48, c.y + s * 2.42), Vector3(r.end.x, T + 4.92, c.y), Vector3(r.position.x, T + 4.92, c.y)], Vector3(0, 0.12, 0))
		k.cat(P, Color(0.72, 0.86, 1.0, 0.1))
		for i: int in 14:
			var x: float = lerpf(r.position.x + 0.2, r.end.x - 0.2, float(i) / 13.0)
			k.batang(Vector3(x, T + 3.4, c.y + s * 2.4), Vector3(x, T + 3.3 - 0.4 * Tukang.acak(float(i) * 2.7 + s), c.y + s * 2.4), 0.03, 3, 0.002)
	k.x = k.benda
	for x: float in [20.1, 23.9]:
		k.di(Vector3(x, T + 2.3, c.y))
		k.lentera(Vector3.ZERO, 0.75, 2.4, 7.0)
	k.t = Transform3D.IDENTITY


static func _luar_es(k: Tukang) -> void:
	var c: Vector2 = (Denah.RUANG["es"]["kotak"] as Rect2).get_center()
	var o: Vector3 = Vector3(c.x, T, c.y)
	var gaya: Callable = func(h: float) -> Array: return [Tukang.BATA, Color(0.98, 1.0, 1.04, 0), 0.42] if h > 0.6 else [Tukang.PAHAT, Color(0.82, 0.86, 0.94, 0), 0.6]
	var a: Adonan = k.bangunan
	k.x = k.bangunan
	k.t = Transform3D.IDENTITY
	var n: int = 20
	var celah: float = asin(1.0 / 4.2)
	for i: int in n:
		var s: float = PI + celah + (TAU - 2.0 * celah) * float(i) / float(n)
		var e: float = PI + celah + (TAU - 2.0 * celah) * float(i + 1) / float(n)
		var p: Vector3 = o + Vector3(cos(s), 0, sin(s)) * 4.2
		var q: Vector3 = o + Vector3(cos(e), 0, sin(e)) * 4.2
		var luar_n: Vector3 = ((p + q) * 0.5 - o).normalized()
		k.dinding(p, (q - p).normalized(), luar_n, p.distance_to(q), [0.0, 0.6, 2.0, 3.6], [], gaya, 2.0)
		if i % 3 == 1:
			k.cat(Tukang.PAHAT, BATU, 0.7)
			k.blok(p + Vector3(0, 1.3, 0), Vector3(0.6, 2.6, 0.6), Basis(Vector3.UP, -s), 0.8)
		if i > 0 and i < n - 1:
			var lebar: Array[float] = [0.8 + 0.5 * Tukang.acak(float(i) * 1.7), 0.8 + 0.5 * Tukang.acak(float(i + 1) * 1.7)]
			var naik: Array[float] = [0.3 + 0.36 * Tukang.acak(float(i) * 2.9), 0.3 + 0.36 * Tukang.acak(float(i + 1) * 2.9)]
			a.pakai(P, Tukang.SALJU, 1.0)
			var np: Vector3 = Vector3(cos(s), 0, sin(s))
			var nq: Vector3 = Vector3(cos(e), 0, sin(e))
			a.segiempat(p + Vector3(0, naik[0], 0), q + Vector3(0, naik[1], 0), q + nq * lebar[1] * 0.45 + Vector3(0, naik[1] * 0.6, 0), p + np * lebar[0] * 0.45 + Vector3(0, naik[0] * 0.6, 0), luar_n + Vector3.UP)
			a.segiempat(p + np * lebar[0] * 0.45 + Vector3(0, naik[0] * 0.6, 0), q + nq * lebar[1] * 0.45 + Vector3(0, naik[1] * 0.6, 0), q + nq * lebar[1] + Vector3(0, 0.02, 0), p + np * lebar[0] + Vector3(0, 0.02, 0), luar_n + Vector3.UP)
	# Pintunya menjorok sedikit, supaya udara dingin tidak lari.
	var muka: Vector3 = Vector3(22.8, T, c.y - 1.0)
	k.dinding(muka, Vector3.BACK, Vector3.LEFT, 2.0, [0.0, 0.6, 2.0, 3.6], [[0.3, 1.7, 0.0, 2.52]], gaya)
	Gedung._kusen(k, muka + Vector3(0, 0.12, 0), Vector3.BACK, Vector3.LEFT, [0.3, 1.7, 2.4, "batu"])
	k.x = k.bangunan
	k.cat(Tukang.PETI, Color(0.6, 0.6, 0.66, 0), 0.7)
	k.bubut(o, [[3.5, 4.75, 0.7], [3.62, 4.75], [5.2, 2.6], [6.3, 0.75], [6.32, 0.5]], 14)
	k.cat(P, Color(0.88, 0.91, 0.96, 0))
	k.bubut(o + Vector3(0, 0.12, 0), [[3.6, 4.6], [5.2, 2.56], [6.2, 0.86]], 11)
	k.cat(Tukang.PAPAN, Color(0.8, 0.76, 0.74, 0), 0.7)
	k.bubut(o, [[6.1, 0.7], [6.9, 0.7], [6.9, 1.0], [7.7, 0.06]], 8)
	k.cat(P, Tukang.SALJU)
	k.bubut(o, [[6.98, 0.98], [7.5, 0.3]], 8)
	k.di(Vector3(22.5, T + 1.8, 12.2))
	k.lentera(Vector3.ZERO, 0.4, 2.4, 7.0)
	k.t = Transform3D.IDENTITY
	k.x = k.benda


static func _kandang(k: Tukang) -> void:
	var r: Rect2 = Denah.KANDANG
	k.x = k.bangunan
	k.cat(Tukang.PAHAT, Color(0.6, 0.55, 0.52, 0), 0.6)
	k.blok(Vector3(r.get_center().x, T + 0.02, r.get_center().y), Vector3(r.size.x, 0.12, r.size.y))
	k.cat(KAYU, Tukang.KAYU)
	for i: int in 4:
		var x: float = lerpf(r.position.x + 0.2, r.end.x - 0.2, float(i) / 3.0)
		k.blok(Vector3(x, T + 1.7, r.position.y + 0.2), Vector3(0.28, 3.4, 0.28))
		k.batang(Vector3(x, T + 2.6, r.position.y + 0.2), Vector3(x + (0.8 if i < 3 else -0.8), T + 3.3, r.position.y + 0.2), 0.07, 4)
		k.batang(Vector3(x, T + 3.3, r.position.y - 0.4), Vector3(x, T + 4.3, r.end.y), 0.1, 4)
	k.blok(Vector3(r.get_center().x, T + 3.36, r.position.y + 0.2), Vector3(r.size.x + 0.4, 0.24, 0.24))
	k.cat(Tukang.PAPAN, Color(0.86, 0.78, 0.72, 0), 0.6)
	for x: float in [r.position.x, r.end.x]:
		for i: int in 7:
			if Tukang.acak(x + float(i) * 1.9) < 0.86:
				k.blok(Vector3(x, T + 1.6, r.position.y + 0.5 + 0.66 * float(i)), Vector3(0.1, 3.2, 0.58), Basis(Vector3.RIGHT, (Tukang.acak(float(i) + x) - 0.5) * 0.05))
	k.pelat([Vector3(r.position.x - 0.4, T + 3.4, r.position.y - 0.6), Vector3(r.end.x + 0.4, T + 3.4, r.position.y - 0.6), Vector3(r.end.x + 0.4, T + 4.42, r.end.y), Vector3(r.position.x - 0.4, T + 4.42, r.end.y)], Vector3(0, 0.08, 0))
	k.cat(P, Color(0.88, 0.91, 0.96, 0))
	k.pelat([Vector3(r.position.x - 0.42, T + 3.5, r.position.y - 0.62), Vector3(r.end.x + 0.42, T + 3.5, r.position.y - 0.62), Vector3(r.end.x + 0.42, T + 4.52, r.end.y), Vector3(r.position.x - 0.42, T + 4.52, r.end.y)], Vector3(0, 0.16, 0))
	k.cat(P, Color(0.72, 0.86, 1.0, 0.1))
	for i: int in 18:
		var x: float = lerpf(r.position.x - 0.3, r.end.x + 0.3, float(i) / 17.0)
		k.batang(Vector3(x, T + 3.42, r.position.y - 0.6), Vector3(x, T + 3.3 - 0.45 * Tukang.acak(float(i) * 2.1), r.position.y - 0.6), 0.03, 3, 0.002)
	k.x = k.benda
	k.cat(P, Color(0.6, 0.47, 0.24, 0))
	for i: int in 60:
		var f: float = float(i) * 1.37
		var p: Vector3 = Vector3(lerpf(r.position.x + 0.3, r.end.x - 0.3, Tukang.acak(f)), T + 0.1, lerpf(r.position.y + 0.3, r.end.y - 0.3, Tukang.acak(f * 1.9)))
		k.batang(p, p + Vector3(cos(f), 0.04, sin(f)) * 0.4, 0.012, 3, 0.004)
	for x: float in [20.4, 27.6]:
		k.di(Vector3(x, T + 2.2, r.position.y + 0.9))
		k.lentera(Vector3.ZERO, 0.8, 2.6, 8.0)
	k.t = Transform3D.IDENTITY


# --- Teras makam dan reruntuhan ------------------------------------------------------------------------------

## Dinding penahan teras dan tangganya, dari x0 sampai x1.
static func teras(k: Tukang, x0: float, x1: float) -> void:
	var h: float = M - T
	var z: float = Denah.TERAS_Z
	var lubang: Array = []
	k.x = k.bangunan
	k.t = Transform3D.IDENTITY
	for r: Rect2 in Denah.celah_teras():
		if r.position.x < x0 or r.end.x > x1:
			continue
		lubang.append([r.position.x - x0, r.end.x - x0, 0.0, h])
		for s: float in [0.0, 1.0]:
			var x: float = r.position.x if s == 0.0 else r.end.x
			k.bangunan.pakai(Tukang.PAHAT, Color(0.86, 0.88, 0.92, 0), 0.6)
			k.bangunan.segiempat(Vector3(x, T, r.end.y), Vector3(x, T, r.position.y), Vector3(x, M, r.position.y), Vector3(x, M, r.end.y), Vector3(1.0 if s == 0.0 else -1.0, 0, 0))
			# Tiang di kanan kiri tangganya, dengan lentera.
			var tepi: float = x + (-0.4 if s == 0.0 else 0.4)
			k.cat(Tukang.PAHAT, BATU, 0.8)
			k.blok(Vector3(tepi, T + 1.15, z + 0.02), Vector3(0.7, 2.3, 0.7))
			k.blok(Vector3(tepi, T + 2.34, z + 0.02), Vector3(0.9, 0.16, 0.9))
			k.di(Vector3(tepi, T + 2.42, z + 0.02))
			k.lentera(Vector3.ZERO, 0.0, 2.4 if s == 1.0 else 0.0, 8.0)
			k.t = Transform3D.IDENTITY
		for i: int in Denah.ANAK_TERAS:
			var y: float = T + Denah.ANAK_NAIK * float(i + 1)
			var z1: float = z - Denah.ANAK_DALAM * float(i)
			k.bangunan.pakai(Tukang.LEMPENG, Color(0.92, 0.95, 1.0, 0), 0.6)
			k.bangunan.segiempat(Vector3(r.position.x, y - Denah.ANAK_NAIK, z1), Vector3(r.end.x, y - Denah.ANAK_NAIK, z1), Vector3(r.end.x, y, z1), Vector3(r.position.x, y, z1), Vector3.BACK)
			if i < Denah.ANAK_TERAS - 1:
				k.bangunan.warna = Color(1.2, 1.24, 1.3, 0)
				k.bangunan.segiempat(Vector3(r.position.x, y, z1), Vector3(r.end.x, y, z1), Vector3(r.end.x, y, z1 - Denah.ANAK_DALAM), Vector3(r.position.x, y, z1 - Denah.ANAK_DALAM), Vector3.UP)
				k.bangunan.pakai(P, Tukang.SALJU, 1.0)
				for s: float in [0.0, 1.0]:
					var x: float = r.position.x if s == 0.0 else r.end.x
					var q: float = x + (0.7 if s == 0.0 else -0.7) * (0.6 + 0.8 * Tukang.acak(float(i) + s * 5.0 + r.position.x))
					k.bangunan.segiempat(Vector3(x, y + 0.012, z1), Vector3(q, y + 0.012, z1), Vector3(q, y + 0.012, z1 - Denah.ANAK_DALAM), Vector3(x, y + 0.012, z1 - Denah.ANAK_DALAM), Vector3.UP)
	k.dinding(Vector3(x0, T, z), Vector3.RIGHT, Vector3.BACK, x1 - x0, [0.0, 0.45, h], lubang, func(y: float) -> Array: return [Tukang.PAHAT, Color(0.8, 0.84, 0.9, 0) if y < 0.45 else Color(1.0, 1.02, 1.05, 0), 0.55], 1.6)
	k.timbunan(Vector3(x0, T, z), Vector3.RIGHT, Vector3.BACK, x1 - x0, lubang.map(func(d: Array) -> Array: return [float(d[0]) - 0.8, float(d[1]) + 0.8]), x0)
	var n: int = roundi((x1 - x0) / 1.9)
	var l: float = (x1 - x0) / float(n)
	for i: int in n:
		var x: float = x0 + (float(i) + 0.5) * l
		var kosong: bool = false
		for r: Rect2 in Denah.celah_teras():
			kosong = kosong or (x > r.position.x - l * 0.5 - 0.5 and x < r.end.x + l * 0.5 + 0.5)
		if not kosong:
			k.cat(Tukang.PAHAT, BATU, 0.8)
			k.blok(Vector3(x, M + 0.03, z - 0.12), Vector3(l - 0.03, 0.18, 0.46), Basis(Vector3.UP, (Tukang.acak(x * 3.0) - 0.5) * 0.03))
			k.cat(P, Tukang.SALJU)
			k.blok(Vector3(x, M + 0.15, z - 0.14), Vector3(l * 0.94, 0.09, 0.4), Basis.IDENTITY, 0.82)
			# Pagar besi di atasnya, sebagian sudah hilang.
			if Tukang.acak(x * 1.7) < 0.74:
				k.x = k.benda
				k.di(Vector3(x, M + 0.12, z - 0.12), (Tukang.acak(x) - 0.5) * 0.06)
				k.cat(P, Tukang.BESI)
				for j: int in 5:
					k.batang(Vector3((float(j) - 2.0) * l * 0.2, 0, 0), Vector3((float(j) - 2.0) * l * 0.2, 0.86 + 0.12 * float(j % 2), 0), 0.018, 4, 0.006)
				k.blok(Vector3(0, 0.7, 0), Vector3(l, 0.04, 0.03))
				k.blok(Vector3(0, 0.2, 0), Vector3(l, 0.04, 0.03))
				k.t = Transform3D.IDENTITY
				k.x = k.bangunan
	k.x = k.benda


## Dinding yang tinggal separuh. Puncaknya bergerigi, yang tinggi masih punya jendela.
static func runtuh(k: Tukang, w: Array, benih: float) -> void:
	var a: Vector2 = w[0]
	var b: Vector2 = w[1]
	var tebal: float = float(w[2]) * 0.5
	var h0: float = w[3]
	var h1: float = w[4]
	var l: float = a.distance_to(b)
	var ke: Vector3 = Vector3(b.x - a.x, 0, b.y - a.y) / l
	var n: Vector3 = ke.cross(Vector3.UP)
	var jendela: Array = []
	if minf(h0, h1) > 3.9:
		var banyak: int = maxi(1, int(l / 2.9))
		for i: int in banyak:
			var c: float = l * (float(i) + 0.5) / float(banyak)
			jendela.append([c, 0.52, 1.7, minf(lerpf(h0, h1, c / l) - 1.3, 4.9)])
	var garis: Array[float] = []
	var potong: int = maxi(2, roundi(l / 0.6))
	for i: int in potong + 1:
		garis.append(l * float(i) / float(potong))
	for j: Array in jendela:
		garis.append_array([float(j[0]) - float(j[1]), float(j[0]) + float(j[1])])
	garis = Tukang._rapi(garis, 0.0, l)
	var alas: Callable = func(s: float) -> Vector3:
		var p: Vector2 = a.lerp(b, s / l)
		return Vector3(p.x, Denah.tanah(p) - 0.05, p.y)
	var puncak: Callable = func(s: float) -> float:
		return lerpf(h0, h1, s / l) + (Tukang.acak(roundf(s * 1.6) * 2.7 + benih) - 0.55) * 0.8
	k.x = k.bangunan
	k.t = Transform3D.IDENTITY
	var g: Adonan = k.bangunan
	for i: int in garis.size() - 1:
		var s0: float = garis[i]
		var s1: float = garis[i + 1]
		var p: Vector3 = alas.call(s0)
		var q: Vector3 = alas.call(s1)
		var t0: float = puncak.call(s0 + 0.01)
		var t1: float = puncak.call(s1 - 0.01)
		var baris: Array = [[0.0, 0.0, 0.55, 0.55], [0.55, 0.55, t0 * 0.6, t1 * 0.6], [t0 * 0.6, t1 * 0.6, t0, t1]]
		for j: Array in jendela:
			if (s0 + s1) * 0.5 > float(j[0]) - float(j[1]) and (s0 + s1) * 0.5 < float(j[0]) + float(j[1]):
				baris = [[0.0, 0.0, 0.55, 0.55], [0.55, 0.55, j[2], j[2]], [j[3], j[3], t0, t1]]
				g.pakai(Tukang.PAHAT, BATU, 0.8)
				g.segiempat(p + n * tebal + Vector3(0, j[2], 0), q + n * tebal + Vector3(0, j[2], 0), q - n * tebal + Vector3(0, j[2], 0), p - n * tebal + Vector3(0, j[2], 0), Vector3.UP)
				g.segiempat(p + n * tebal + Vector3(0, j[3], 0), q + n * tebal + Vector3(0, j[3], 0), q - n * tebal + Vector3(0, j[3], 0), p - n * tebal + Vector3(0, j[3], 0), Vector3.DOWN)
		for m: int in baris.size():
			var r: Array = baris[m]
			g.pakai(Tukang.PAHAT if m == 0 else Tukang.BATA, Color(0.9, 0.93, 0.98, 0) if m == 0 else Color(1.02, 0.99, 0.95, 0), 0.6 if m == 0 else 0.4)
			for s: float in [-1.0, 1.0]:
				var d: Vector3 = n * s * tebal
				g.segiempat(p + d + Vector3(0, r[0], 0), q + d + Vector3(0, r[1], 0), q + d + Vector3(0, r[3], 0), p + d + Vector3(0, r[2], 0), n * s)
		g.pakai(P, Tukang.SALJU, 1.0)
		g.segiempat(p + n * tebal + Vector3(0, t0, 0), q + n * tebal + Vector3(0, t1, 0), q - n * tebal + Vector3(0, t1, 0), p - n * tebal + Vector3(0, t0, 0), Vector3.UP)
		k.blok((p + q) * 0.5 + Vector3(0, (t0 + t1) * 0.5 + 0.05, 0), Vector3(s1 - s0, 0.16, tebal * 1.9), Basis(ke, Vector3.UP, ke.cross(Vector3.UP)) * Basis(Vector3.BACK, atan2(t1 - t0, s1 - s0)), 0.76)
	for s: float in [0.0, l]:
		var p: Vector3 = alas.call(s)
		var t: float = puncak.call(clampf(s, 0.01, l - 0.01))
		g.pakai(Tukang.BATA, Color(0.96, 0.94, 0.9, 0), 0.4)
		g.segiempat(p + n * tebal, p - n * tebal, p - n * tebal + Vector3(0, t, 0), p + n * tebal + Vector3(0, t, 0), -ke if s == 0.0 else ke)
	var b3: Basis = Basis(ke, Vector3.UP, ke.cross(Vector3.UP))
	for j: Array in jendela:
		var c: Vector3 = alas.call(float(j[0]))
		k.cat(Tukang.PAHAT, BATU, 0.8)
		for s: float in [-1.0, 1.0]:
			var x: float = s * float(j[1])
			g.pakai(Tukang.PAHAT, BATU, 0.8)
			g.segiempat(c + ke * x + n * tebal + Vector3(0, j[2], 0), c + ke * x - n * tebal + Vector3(0, j[2], 0), c + ke * x - n * tebal + Vector3(0, j[3], 0), c + ke * x + n * tebal + Vector3(0, j[3], 0), -ke * s)
			k.pelat([c + ke * x - n * tebal * 0.7 + Vector3(0, float(j[3]) - 0.7, 0), c + ke * x - n * tebal * 0.7 + Vector3(0, j[3], 0), c - n * tebal * 0.7 + Vector3(0, j[3], 0), c + ke * x * 0.62 - n * tebal * 0.7 + Vector3(0, float(j[3]) - 0.26, 0)], n * tebal * 1.4)
		k.blok(c + Vector3(0, float(j[2]) + (float(j[3]) - float(j[2])) * 0.42, 0), Vector3(0.1, (float(j[3]) - float(j[2])) * 0.84, 0.14), b3)
	# Batu yang rontok di kakinya.
	for i: int in int(l * 0.8):
		var f: float = benih + float(i) * 2.3
		var s: float = l * Tukang.acak(f)
		var p: Vector3 = (alas.call(s) as Vector3) + n * (0.7 + 0.9 * Tukang.acak(f * 1.7)) * (1.0 if Tukang.acak(f * 2.9) < 0.5 else -1.0)
		p.y = Denah.tanah(Vector2(p.x, p.z)) + 0.1
		k.cat(Tukang.BATA, Color(1.0, 0.95, 0.9, 0), 0.8)
		k.blok(p, Vector3(0.3 + 0.4 * Tukang.acak(f * 3.0), 0.26, 0.34), Basis.from_euler(Vector3(0.3 * Tukang.acak(f), f, 0.2)), 0.8)
		k.cat(P, Tukang.SALJU)
		k.blok(p + Vector3(0, 0.15, 0), Vector3(0.32, 0.07, 0.28), Basis(Vector3.UP, f), 0.6)
	k.x = k.benda


## Muka kapel: pintu lancip di antara dua dinding runtuh, dengan jendela bundar di atasnya.
static func _muka_kapel(k: Tukang) -> void:
	var c: Vector3 = Vector3(0, K, -21.9)
	k.x = k.bangunan
	for s: float in [-1.0, 1.0]:
		k.cat(Tukang.PAHAT, BATU, 0.8)
		k.blok(c + Vector3(s * 1.78, 1.7, 0.0), Vector3(0.6, 3.5, 1.0))
		k.bubut(c + Vector3(s * 1.55, -0.12, 0.5), [[0.0, 0.24], [0.3, 0.24], [0.36, 0.14], [2.3, 0.13], [2.4, 0.22], [2.6, 0.24]], 7)
		k.pelat([c + Vector3(s * 1.5, 2.3, -0.3), c + Vector3(s * 1.5, 4.3, -0.3), c + Vector3(s * 0.1, 4.3, -0.3), c + Vector3(s * 0.8, 3.5, -0.3)], Vector3(0, 0, 0.6))
	k.cat(Tukang.PAHAT, Color(1.22, 1.18, 1.12, 0), 0.8)
	_lengkung(k, c + Vector3(0, 2.3, 0.36), Vector3.RIGHT, 3.0, 1.7, 0.15)
	_lengkung(k, c + Vector3(0, 2.3, 0.18), Vector3.RIGHT, 3.5, 2.05, 0.13)
	# Dinding di atasnya, bolong bundar di tengah.
	var o: Vector3 = c + Vector3(0, 6.1, 0)
	for i: int in 16:
		var s: float = TAU * float(i) / 16.0
		var e: float = TAU * float(i + 1) / 16.0
		var dalam: Array[Vector3] = [Vector3(cos(s), sin(s), 0) * 1.05, Vector3(cos(e), sin(e), 0) * 1.05]
		var tepi: Array[Vector3] = []
		for u: float in [s, e]:
			var m: float = minf(1.72 / maxf(absf(cos(u)), 0.01), 1.86 / maxf(absf(sin(u)), 0.01))
			tepi.append(Vector3(cos(u), sin(u), 0) * m)
		k.cat(Tukang.BATA, Color(1.02, 0.99, 0.95, 0), 0.4)
		k.pelat([o + dalam[0] - Vector3(0, 0, 0.3), o + dalam[1] - Vector3(0, 0, 0.3), o + tepi[1] - Vector3(0, 0, 0.3), o + tepi[0] - Vector3(0, 0, 0.3)], Vector3(0, 0, 0.6))
		k.cat(Tukang.PAHAT, Color(1.22, 1.18, 1.12, 0), 0.8)
		k.batang(o + dalam[0] + Vector3(0, 0, 0.3), o + dalam[1] + Vector3(0, 0, 0.3), 0.12, 4)
		if i % 2 == 0 and i != 6:
			k.batang(o, o + dalam[0], 0.05, 4)
	k.batang(o - Vector3(0, 0, 0.12), o + Vector3(0, 0, 0.12), 0.22, 8)
	k.cat(Tukang.BATA, Color(1.02, 0.99, 0.95, 0), 0.4)
	k.pelat([o + Vector3(-1.72, 1.8, -0.3), o + Vector3(1.72, 1.8, -0.3), o + Vector3(0.9, 2.5, -0.3), o + Vector3(-0.2, 2.9, -0.3), o + Vector3(-1.3, 2.4, -0.3)], Vector3(0, 0, 0.6))
	k.cat(P, Tukang.SALJU)
	k.blok(o + Vector3(-0.8, 2.72, 0), Vector3(1.3, 0.16, 0.6), Basis(Vector3.BACK, 0.42), 0.7)
	k.blok(o + Vector3(0.4, 2.78, 0), Vector3(1.2, 0.16, 0.6), Basis(Vector3.BACK, -0.34), 0.7)
	k.x = k.benda
	for s: float in [-1.0, 1.0]:
		k.di(Vector3(s * 1.95, K + 1.9, -21.2))
		k.cat(P, Tukang.BESI)
		k.batang(Vector3(0, 1.0, -0.3), Vector3(0, 1.0, 0.08), 0.026, 4)
		k.batang(Vector3(0, 0.76, -0.24), Vector3(0, 0.98, 0.0), 0.018, 4)
		k.lentera(Vector3.ZERO, 0.5, 2.6 if s > 0.0 else 0.0, 8.5)
	k.t = Transform3D.IDENTITY
