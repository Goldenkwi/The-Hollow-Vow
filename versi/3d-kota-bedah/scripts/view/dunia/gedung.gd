extends RefCounted
## Dinding, lantai, langit-langit, tangga, dan hiasan tiap ruangan rumah sakit dan sekolah
## bedah, lalu gedungnya dilihat dari halaman. Letaknya semua dari denah.gd.

const Tukang := preload("res://versi/3d-kota-bedah/scripts/view/dunia/tukang.gd")
const Perabot := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perabot.gd")
const Perubahan := preload("res://versi/3d-kota-bedah/scripts/view/dunia/perubahan.gd")
const Denah := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const T: float = Denah.TENGAH
const A: float = Denah.ATAS

## Jendela: [sumbu, letak dinding, tengah, setengah lebar, y bawah, y atas].
const JENDELA: Array = [
	["x", 11.0, -15.2, 0.55, T + 1.5, T + 3.3], ["x", 11.0, -12.0, 0.55, T + 1.5, T + 3.3], ["x", 11.0, -8.8, 0.55, T + 1.5, T + 3.3], ["x", 11.0, -3.0, 0.6, T + 1.3, T + 3.4], ["x", 11.0, 7.0, 0.6, T + 1.3, T + 3.4],
	["x", 11.0, 12.2, 0.5, T + 1.5, T + 3.2], ["x", 11.0, 15.8, 0.5, T + 1.5, T + 3.2],
	["x", -11.0, -15.4, 0.55, T + 1.6, T + 3.3], ["x", -11.0, -8.2, 0.55, T + 1.6, T + 3.3], ["x", -11.0, 0.2, 0.55, T + 1.6, T + 3.3], ["x", -11.0, 3.9, 0.55, T + 1.6, T + 3.3], ["x", -11.0, 7.0, 0.5, T + 1.6, T + 3.3],
	["x", -11.0, 12.2, 0.32, T + 2.1, T + 3.1], ["x", -11.0, 15.8, 0.32, T + 2.1, T + 3.1],
	["z", -18.0, 9.2, 0.55, T + 1.5, T + 3.3], ["z", -18.0, -8.4, 0.55, T + 1.6, T + 3.3], ["z", -18.0, -2.4, 0.55, T + 1.6, T + 3.3],
	["z", 18.0, 4.0, 0.5, T + 1.6, T + 3.4],
	["x", 11.0, -15.2, 0.7, A + 1.3, A + 3.7], ["x", 11.0, -11.0, 0.7, A + 1.3, A + 3.7], ["x", 11.0, -6.8, 0.7, A + 1.3, A + 3.7], ["x", 11.0, -2.6, 0.7, A + 1.3, A + 3.7], ["x", 11.0, 1.6, 0.7, A + 1.3, A + 3.7], ["x", 11.0, 5.8, 0.7, A + 1.3, A + 3.7],
	["x", 11.0, 12.2, 0.5, A + 1.4, A + 3.3], ["x", 11.0, 15.8, 0.5, A + 1.4, A + 3.3],
	["z", -18.0, 1.4, 0.6, A + 1.3, A + 3.7], ["z", -18.0, 8.6, 0.6, A + 1.3, A + 3.7],
	["x", -11.0, -6.6, 0.5, A + 1.5, A + 3.3], ["x", -11.0, -2.6, 0.5, A + 1.5, A + 3.3], ["x", -11.0, 7.4, 0.5, A + 1.5, A + 3.3], ["x", -11.0, 12.2, 0.32, A + 2.0, A + 3.1], ["x", -11.0, 15.8, 0.32, A + 2.0, A + 3.1],
	["z", 18.0, -2.4, 0.5, A + 1.4, A + 3.3], ["z", 18.0, 3.2, 0.5, A + 1.4, A + 3.3], ["z", 18.0, 8.4, 0.5, A + 1.4, A + 3.3],
	# Bangunan di halaman.
	["x", -7.3, 30.7, 0.42, T + 1.9, T + 3.7], ["x", -7.3, 35.7, 0.42, T + 1.9, T + 3.7], ["x", -7.3, 40.9, 0.42, T + 1.9, T + 3.7], ["x", 2.5, 28.2, 0.42, T + 1.9, T + 3.7], ["x", 2.5, 36.1, 0.42, T + 1.9, T + 3.7], ["x", 2.5, 41.1, 0.42, T + 1.9, T + 3.7],
	["z", 43.3, -5.4, 0.42, T + 1.7, T + 3.7], ["z", 43.3, 0.6, 0.42, T + 1.7, T + 3.7],
	["x", -4.5, -40.0, 0.4, T + 1.5, T + 2.8], ["z", -33.3, -8.4, 0.4, T + 1.7, T + 3.0], ["x", 43.7, -28.6, 0.4, T + 1.5, T + 2.5], ["z", -31.3, 40.4, 0.36, T + 1.5, T + 2.5],
]
## Bukaan tanpa pintu yang tidak tertulis di DINDING: ruang -> sisi -> [dari, sampai, atas].
const TERBUKA: Dictionary = {
	"mayat": {"W": [[2.6, 5.4, 2.6]]}, "corong": {"E": [[2.6, 5.4, 2.6]]}, "bahan": {"E": [[7.3, 10.7, 4.0]]},
	"tangga_bawah": {"W": [[7.3, 10.7, 4.0]], "N": [[14.2, 17.7, 4.6]]},
}
## Rupa tiap ruangan: warna dasar cahaya, lantai, dinding bawah, dinding atas, tinggi
## panel bawah, langit-langit, dan tingginya. Tiap bidang: [sel, warna, ulangan].
const RUPA: Dictionary = {
	"mayat": {"dasar": Color(0.44, 0.58, 0.6), "lantai": [59, Color(1.0, 1.05, 1.02, 0), 0.5], "bawah": [58, Color(0.95, 1.0, 0.98, 0), 0.42], "atas": [58, Color(1, 1, 1, 0), 0.42], "panel": 1.0, "langit": "kubah", "tinggi": 4.0},
	"bahan": {"dasar": Color(0.46, 0.56, 0.52), "lantai": [59, Color(1.02, 1.0, 0.94, 0), 0.5], "bawah": [58, Color(1.0, 0.98, 0.9, 0), 0.42], "atas": [58, Color(1.02, 1, 0.94, 0), 0.42], "panel": 1.0, "langit": "kubah", "tinggi": 4.0},
	"corong": {"dasar": Color(0.66, 0.76, 0.86), "lantai": [62, Color(1, 1, 1, 0), 0.6], "bawah": [58, Color(1, 1, 1, 0), 0.42], "atas": [58, Color(1, 1, 1, 0), 0.42], "panel": 1.0, "langit": "", "tinggi": 4.4},
	"tangga_bawah": {"dasar": Color(0.46, 0.56, 0.58), "lantai": [59, Color(1, 1, 1, 0), 0.5], "bawah": [58, Color(1, 1, 1, 0), 0.42], "atas": [58, Color(1, 1, 1, 0), 0.42], "panel": 1.0, "langit": "papan", "tinggi": 4.4},
	"lobi": {"dasar": Color(0.56, 0.62, 0.66), "lantai": [56, Color(1.7, 1.75, 1.7, 0), 0.42], "bawah": [51, Color(1.15, 1.15, 1.1, 0), 0.8], "atas": [53, Color(1.3, 1.3, 1.22, 0), 0.5], "panel": 1.25, "langit": "balok", "tinggi": 4.0},
	"belajar": {"dasar": Color(0.56, 0.54, 0.56), "lantai": [3, Color(1.3, 1.2, 1.1, 0), 0.5], "bawah": [4, Color(1.25, 1.1, 1.0, 0), 0.8], "atas": [53, Color(1.15, 1.1, 1.0, 0), 0.5], "panel": 1.25, "langit": "balok", "tinggi": 4.0},
	"pembelajaran": {"dasar": Color(0.54, 0.58, 0.62), "lantai": [3, Color(1.25, 1.2, 1.12, 0), 0.5], "bawah": [4, Color(1.2, 1.1, 1.0, 0), 0.8], "atas": [48, Color(1.35, 1.3, 1.25, 0), 0.5], "panel": 1.25, "langit": "balok", "tinggi": 4.0},
	"lab": {"dasar": Color(0.5, 0.64, 0.58), "lantai": [56, Color(1.6, 1.75, 1.6, 0), 0.6], "bawah": [56, Color(1.9, 2.0, 1.85, 0), 1.3], "atas": [53, Color(1.2, 1.3, 1.2, 0), 0.5], "panel": 1.6, "langit": "balok", "tinggi": 4.0},
	"kakus": {"dasar": Color(0.5, 0.58, 0.54), "lantai": [59, Color(1, 1, 1, 0), 0.6], "bawah": [58, Color(1, 1, 1, 0), 0.5], "atas": [53, Color(1.05, 1.1, 1.0, 0), 0.5], "panel": 1.4, "langit": "balok", "tinggi": 4.0},
	"tangga": {"dasar": Color(0.54, 0.6, 0.66), "lantai": [56, Color(1.6, 1.65, 1.6, 0), 0.42], "bawah": [51, Color(1.1, 1.1, 1.05, 0), 0.8], "atas": [53, Color(1.25, 1.25, 1.18, 0), 0.5], "panel": 1.25, "langit": "papan", "tinggi": 4.4},
	"tangga_atas": {"dasar": Color(0.56, 0.6, 0.66), "lantai": [3, Color(1.3, 1.2, 1.12, 0), 0.5], "bawah": [4, Color(1.2, 1.1, 1.0, 0), 0.8], "atas": [53, Color(1.25, 1.2, 1.12, 0), 0.5], "panel": 1.25, "langit": "balok", "tinggi": 3.8},
	"aula": {"dasar": Color(0.52, 0.52, 0.6), "lantai": [3, Color(1.35, 1.15, 1.05, 0), 0.5], "bawah": [4, Color(1.3, 1.05, 0.95, 0), 0.7], "atas": [48, Color(1.3, 1.15, 1.15, 0), 0.4], "panel": 1.5, "langit": "aula", "tinggi": 8.4},
	"dosen": {"dasar": Color(0.56, 0.5, 0.48), "lantai": [3, Color(1.3, 1.15, 1.05, 0), 0.5], "bawah": [4, Color(1.3, 1.1, 0.95, 0), 0.7], "atas": [53, Color(1.25, 1.1, 1.0, 0), 0.5], "panel": 2.0, "langit": "balok", "tinggi": 3.8},
	"arsip": {"dasar": Color(0.5, 0.53, 0.6), "lantai": [3, Color(1.15, 1.08, 1.02, 0), 0.5], "bawah": [4, Color(1.0, 0.9, 0.84, 0), 0.8], "atas": [53, Color(1.05, 1.02, 0.98, 0), 0.5], "panel": 1.25, "langit": "balok", "tinggi": 3.8},
	"kakus_atas": {"dasar": Color(0.52, 0.58, 0.56), "lantai": [59, Color(1, 1, 1, 0), 0.6], "bawah": [56, Color(1.7, 1.8, 1.7, 0), 1.2], "atas": [53, Color(1.1, 1.1, 1.05, 0), 0.5], "panel": 1.4, "langit": "balok", "tinggi": 3.8},
}
## Garis tiang kubah bawah tanah.
const TIANG_Z: Array[float] = [-3.0, 1.2, 6.4, 10.7]


static func ruang(id: String) -> Tukang:
	var k: Tukang = Tukang.new(id)
	var g: Dictionary = RUPA[id]
	k.dasar = Tukang.kali(g["dasar"], 1.2)
	k.tinggi = float(g["tinggi"])
	_lantai(k, id, g)
	_dinding(k, id, g)
	_langit(k, id, g)
	if id == "tangga_bawah" or id == "tangga":
		_tangga(k, id)
	for p: Array in Denah.PERABOT.get(id, []):
		Perabot.buat(k, p, k.y)
	k.t = Transform3D.IDENTITY
	_hias(k, id)
	Perubahan.sisipkan(k, id)
	k.panggang()
	return k


# --- Cangkang ------------------------------------------------------------------------------

static func _sisi(r: Rect2) -> Dictionary:
	return {
		"N": [Vector3(r.position.x, 0, r.position.y), Vector3.RIGHT, Vector3.BACK, r.size.x, "x", r.position.y - 0.3, r.position.x],
		"S": [Vector3(r.position.x, 0, r.end.y), Vector3.RIGHT, Vector3.FORWARD, r.size.x, "x", r.end.y + 0.3, r.position.x],
		"W": [Vector3(r.position.x, 0, r.position.y), Vector3.BACK, Vector3.RIGHT, r.size.y, "z", r.position.x - 0.3, r.position.y],
		"E": [Vector3(r.end.x, 0, r.position.y), Vector3.BACK, Vector3.LEFT, r.size.y, "z", r.end.x + 0.3, r.position.y],
	}


static func _dinding(k: Tukang, id: String, g: Dictionary) -> void:
	var sisi: Dictionary = _sisi(k.kotak)
	for s: String in sisi:
		var d: Array = sisi[s]
		var o: Vector3 = (d[0] as Vector3) + Vector3(0, k.y, 0)
		var ke: Vector3 = d[1]
		var n: Vector3 = d[2]
		var lubang: Array = []
		var pintu: Array = []
		for daftar: Array in [Denah.DINDING, Denah.LUAR]:
			for w: Array in daftar:
				if w[0] != d[4] or absf(float(w[1]) - float(d[5])) > 0.16 or k.y < float(w[4]) - 0.1 or k.y > float(w[4]) + 1.0:
					continue
				for l: Array in w[7]:
					var a: float = float(l[0]) - float(l[1]) * 0.5 - float(d[6])
					if a > -0.1 and a + float(l[1]) < float(d[3]) + 0.1:
						lubang.append([a, a + float(l[1]), 0.0, float(l[2])])
						pintu.append([a, a + float(l[1]), float(l[2]), l[3]])
		for l: Array in (TERBUKA.get(id, {}) as Dictionary).get(s, []):
			lubang.append([float(l[0]) - float(d[6]), float(l[1]) - float(d[6]), 0.0, l[2]])
			if float(l[2]) < 3.0:
				pintu.append([float(l[0]) - float(d[6]), float(l[1]) - float(d[6]), l[2], "batu"])
		var kaca: Array = []
		for j: Array in JENDELA:
			var c: float = float(j[2]) - float(d[6])
			if j[0] == d[4] and absf(float(j[1]) - float(d[5])) < 0.16 and c > 0.3 and c < float(d[3]) - 0.3 and float(j[4]) > k.y and float(j[4]) < k.y + 3.9:
				if id == "tangga" and s == "S":
					continue
				kaca.append([c, float(j[3]), float(j[4]) - k.y, float(j[5]) - k.y])
				lubang.append([c - float(j[3]), c + float(j[3]), float(j[4]) - k.y, float(j[5]) - k.y])
		var tanpa_kaca: bool = id == "arsip" and s == "N"
		if tanpa_kaca:
			var j: Rect2 = Denah.JENDELA_ARSIP
			lubang.append([j.position.x - float(d[6]), j.end.x - float(d[6]), j.position.y - k.y, j.end.y - k.y])
		var panel: float = float(g["panel"])
		var atas: float = k.tinggi
		if id == "aula":
			atas = 4.2 if s == "S" else 8.4
		var baris: Array = [0.0, 0.16, panel * 0.55, panel, 2.0, 2.9, minf(3.5, atas)]
		if atas > 4.0:
			baris.append_array([5.2, 6.8] if atas > 5.0 else [])
		if not baris.has(atas):
			baris.append(atas)
		baris.sort()
		k.dinding(o, ke, n, float(d[3]), baris, lubang, func(h: float) -> Array: return g["bawah"] if h < panel else g["atas"])
		_lis(k, o, ke, n, float(d[3]), lubang, panel, g)
		for p: Array in pintu:
			_kusen(k, o, ke, n, p)
		for j: Array in kaca:
			_jendela(k, o, ke, n, j)
		if tanpa_kaca:
			_jendela_kosong(k)


## Papan alas di kaki dinding dan lis di atas panelnya.
static func _lis(k: Tukang, o: Vector3, ke: Vector3, n: Vector3, panjang: float, lubang: Array, panel: float, g: Dictionary) -> void:
	var batu: bool = int(g["bawah"][0]) in [Tukang.BATA, Tukang.PAHAT]
	k.x = k.bangunan
	k.t = Transform3D.IDENTITY
	k.cat(Tukang.PAHAT if batu else Adonan.Sel.LANTAI, Color(1.0, 1.0, 0.96, 0) if batu else Color(1.2, 1.05, 0.95, 0), 1.0)
	var b: Basis = Basis(ke, Vector3.UP, ke.cross(Vector3.UP))
	for h: Array in [[0.09, 0.18, 0.06], [panel, 0.09, 0.07]]:
		var potong: Array[float] = [0.0]
		var tutup: Array = []
		for l: Array in lubang:
			if float(l[2]) < float(h[0]) and float(l[3]) > float(h[0]):
				tutup.append(l)
		tutup.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
		for l: Array in tutup:
			potong.append(float(l[0]))
			potong.append(float(l[1]))
		potong.append(panjang)
		for i: int in potong.size() / 2:
			var dari: float = potong[i * 2]
			var sampai: float = potong[i * 2 + 1]
			var ruas: int = maxi(1, roundi((sampai - dari) / 2.4))
			for m: int in ruas:
				var lebar: float = (sampai - dari) / float(ruas)
				if lebar > 0.05:
					k.blok(o + ke * (dari + lebar * (float(m) + 0.5)) + Vector3(0, h[0], 0) + n * float(h[2]) * 0.4, Vector3(lebar, h[1], h[2]), b)
	k.x = k.benda


## Bingkai pintu, tebal dindingnya, dan ambang di bawahnya.
static func _kusen(k: Tukang, o: Vector3, ke: Vector3, n: Vector3, p: Array) -> void:
	var a: float = p[0]
	var z: float = p[1]
	var h: float = p[2]
	var batu: bool = p[3] == "batu" or k.y < 1.0
	k.x = k.bangunan
	k.t = Transform3D.IDENTITY
	var b: Basis = Basis(ke, Vector3.UP, ke.cross(Vector3.UP))
	k.cat(Tukang.PAHAT if batu else Adonan.Sel.LANTAI, Color(1.15, 1.1, 1.0, 0) if batu else Color(1.35, 1.15, 1.0, 0), 0.9)
	# Kusennya di luar bukaan, jadi tidak menyempitkan jalan.
	for s: Array in [[a - 0.1, -1.0], [z + 0.1, 1.0]]:
		k.blok(o + ke * float(s[0]) + Vector3(0, h * 0.5 + 0.06, 0) + n * 0.02, Vector3(0.22, h + 0.12, 0.14), b)
	k.blok(o + ke * (a + z) * 0.5 + Vector3(0, h + 0.13, 0) + n * 0.03, Vector3(z - a + 0.56, 0.26, 0.18), b)
	k.blok(o + ke * (a + z) * 0.5 + Vector3(0, h + 0.29, 0) + n * 0.05, Vector3(z - a + 0.7, 0.07, 0.26), b)
	k.bangunan.pakai(Tukang.PAHAT if batu else Adonan.Sel.PANEL, Color(0.7, 0.68, 0.64, 0), 0.8)
	var d: Vector3 = -n * 0.31
	for s: Array in [[a, ke], [z, -ke]]:
		var q: Vector3 = o + ke * float(s[0])
		k.bangunan.segiempat(q, q + d, q + d + Vector3(0, h, 0), q + Vector3(0, h, 0), s[1])
	k.bangunan.segiempat(o + ke * a + Vector3(0, h, 0), o + ke * z + Vector3(0, h, 0), o + ke * z + Vector3(0, h, 0) + d, o + ke * a + Vector3(0, h, 0) + d, Vector3.DOWN)
	k.bangunan.segiempat(o + ke * a + Vector3(0, 0.004, 0), o + ke * z + Vector3(0, 0.004, 0), o + ke * z + Vector3(0, 0.004, 0) + d, o + ke * a + Vector3(0, 0.004, 0) + d, Vector3.UP)
	k.x = k.benda


## Jendela lancip berkaca beku. Cahayanya jatuh ke lantai di dalam.
static func _jendela(k: Tukang, o: Vector3, ke: Vector3, n: Vector3, j: Array) -> void:
	var c: Vector3 = o + ke * float(j[0])
	var l: float = j[1]
	var bawah: float = j[2]
	var atas: float = j[3]
	var d: Vector3 = -n * 0.24
	var a: Adonan = k.bangunan
	a.pakai(Tukang.PAHAT if k.y < 1.0 else Tukang.PLESTER, Color(1.05, 1.08, 1.1, 0), 0.6)
	for s: float in [-1.0, 1.0]:
		var q: Vector3 = c + ke * l * s
		a.segiempat(q + Vector3(0, bawah, 0), q + d + Vector3(0, bawah, 0), q + d + Vector3(0, atas, 0), q + Vector3(0, atas, 0), -ke * s)
		# Sudut atasnya ditutup miring supaya puncaknya lancip.
		var naik: float = l * 1.05
		a.segitiga(c + ke * l * s + Vector3(0, atas - naik, 0) + n * 0.002, c + ke * l * s + Vector3(0, atas, 0) + n * 0.002, c + ke * l * 0.62 * s + Vector3(0, atas - naik * 0.34, 0) + n * 0.002, n)
		a.segitiga(c + ke * l * s + Vector3(0, atas, 0) + n * 0.002, c + ke * l * 0.62 * s + Vector3(0, atas - naik * 0.34, 0) + n * 0.002, c + Vector3(0, atas, 0) + n * 0.002, n)
	a.segiempat(c - ke * l + Vector3(0, bawah, 0), c + ke * l + Vector3(0, bawah, 0), c + ke * l + d + Vector3(0, bawah, 0), c - ke * l + d + Vector3(0, bawah, 0), Vector3.UP)
	a.pakai(Tukang.KASA, Color(0.5, 0.72, 0.98, 0.95), 0.6)
	a.segiempat(c - ke * l + d + Vector3(0, bawah, 0), c + ke * l + d + Vector3(0, bawah, 0), c + ke * l + d + Vector3(0, atas, 0), c - ke * l + d + Vector3(0, atas, 0), n, Color(0.6, 0.84, 1.1, 0.95), Color(0.5, 0.7, 0.95, 0.95), Color(0.4, 0.58, 0.86, 0.95), Color(0.46, 0.66, 0.92, 0.95))
	k.x = a
	k.t = Transform3D.IDENTITY
	var b: Basis = Basis(ke, Vector3.UP, ke.cross(Vector3.UP))
	k.cat(Adonan.Sel.POLOS, Color(0.16, 0.14, 0.15, 0))
	k.blok(c + d * 0.86 + Vector3(0, (bawah + atas) * 0.5, 0), Vector3(0.05, atas - bawah, 0.04), b)
	for i: int in 3:
		k.blok(c + d * 0.86 + Vector3(0, lerpf(bawah, atas, (float(i) + 1.0) / 4.0), 0), Vector3(l * 2.0, 0.04, 0.04), b)
	k.cat(Tukang.PAHAT if k.y < 1.0 else Adonan.Sel.LANTAI, Color(1.2, 1.1, 1.0, 0), 1.0)
	k.blok(c + Vector3(0, bawah - 0.05, 0) + n * 0.06, Vector3(l * 2.0 + 0.24, 0.09, 0.2), b)
	k.x = k.benda
	k.lampu.append([c + n * 0.7 + Vector3(0, (bawah + atas) * 0.5, 0), Color(0.5, 0.7, 1.0), 0.0, 4.6, 0.0, 0.55])
	var jatuh: Vector3 = n * (atas * 0.72)
	k.berkas.append([c - ke * l * 0.9 + d + Vector3(0, atas, 0), c + ke * l * 0.9 + d + Vector3(0, atas, 0), c + ke * l * 1.3 + jatuh + Vector3(0, 0.05, 0), c - ke * l * 1.3 + jatuh + Vector3(0, 0.05, 0), Color(0.5, 0.7, 1.0, 0.13), Color(0.4, 0.6, 1.0, 0.0)])


## Keempat sisi dalam lubang jendela arsip, dari z dari sampai z ke.
static func _tebal_jendela(k: Tukang, dari: float, ke: float, w: Color) -> void:
	var j: Rect2 = Denah.JENDELA_ARSIP
	var a: Adonan = k.bangunan
	a.pakai(Tukang.PAHAT, w, 0.8)
	for s: Array in [[j.position.x, Vector3.RIGHT], [j.end.x, Vector3.LEFT]]:
		var x: float = s[0]
		a.segiempat(Vector3(x, j.position.y, dari), Vector3(x, j.position.y, ke), Vector3(x, j.end.y, ke), Vector3(x, j.end.y, dari), s[1])
	for s: Array in [[j.position.y, Vector3.UP], [j.end.y, Vector3.DOWN]]:
		var y: float = s[0]
		a.segiempat(Vector3(j.position.x, y, dari), Vector3(j.end.x, y, dari), Vector3(j.end.x, y, ke), Vector3(j.position.x, y, ke), s[1])


## Jendela arsip dari dalam. Ia tidak pernah diberi kaca, jadi salju dan cahayanya masuk.
static func _jendela_kosong(k: Tukang) -> void:
	var j: Rect2 = Denah.JENDELA_ARSIP
	var c: Vector2 = j.get_center()
	_tebal_jendela(k, -10.7, -11.0, Color(0.96, 0.98, 1.02, 0))
	k.x = k.bangunan
	k.t = Transform3D.IDENTITY
	k.cat(Adonan.Sel.LANTAI, Color(1.1, 0.98, 0.9, 0))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(c.x + s * (j.size.x * 0.5 + 0.07), c.y, -10.67), Vector3(0.14, j.size.y + 0.24, 0.1))
	k.blok(Vector3(c.x, j.end.y + 0.07, -10.66), Vector3(j.size.x + 0.4, 0.14, 0.12))
	k.blok(Vector3(c.x, j.position.y - 0.06, -10.62), Vector3(j.size.x + 0.4, 0.1, 0.2))
	k.cat(Adonan.Sel.POLOS, Tukang.SALJU)
	k.blok(Vector3(c.x + 0.1, j.position.y + 0.04, -10.86), Vector3(j.size.x * 0.86, 0.09, 0.3), Basis.IDENTITY, 0.8)
	k.x = k.benda
	k.lampu.append([Vector3(c.x, c.y + 0.3, -9.7), Color(0.56, 0.74, 1.0), 1.0, 6.5, 0.0, 0.9])
	k.berkas.append([Vector3(j.position.x, j.end.y, -10.9), Vector3(j.end.x, j.end.y, -10.9), Vector3(j.end.x + 0.5, A + 0.05, -7.4), Vector3(j.position.x - 0.5, A + 0.05, -7.4), Color(0.56, 0.74, 1.0, 0.09), Color(0.46, 0.66, 1.0, 0.0)])


## Jendela yang sama dari gang di utara gedung.
static func _jendela_kosong_luar(k: Tukang) -> void:
	var j: Rect2 = Denah.JENDELA_ARSIP
	var c: Vector2 = j.get_center()
	_tebal_jendela(k, -11.3, -11.0, Color(0.86, 0.88, 0.92, 0))
	k.x = k.bangunan
	k.t = Transform3D.IDENTITY
	k.cat(Tukang.PAHAT, Color(1.1, 1.08, 1.04, 0), 0.9)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(c.x + s * (j.size.x * 0.5 + 0.1), c.y, -11.34), Vector3(0.2, j.size.y + 0.3, 0.14))
	k.blok(Vector3(c.x, j.end.y + 0.14, -11.35), Vector3(j.size.x + 0.6, 0.24, 0.2))
	k.blok(Vector3(c.x, j.position.y - 0.08, -11.39), Vector3(j.size.x + 0.5, 0.14, 0.28))
	k.cat(Adonan.Sel.POLOS, Tukang.SALJU)
	k.blok(Vector3(c.x, j.position.y + 0.03, -11.36), Vector3(j.size.x + 0.36, 0.08, 0.24), Basis.IDENTITY, 0.8)
	k.blok(Vector3(c.x, j.end.y + 0.29, -11.35), Vector3(j.size.x + 0.5, 0.08, 0.18), Basis.IDENTITY, 0.8)
	k.cat(Adonan.Sel.POLOS, Color(0.7, 0.84, 1.0, 0.1))
	for i: int in 6:
		var x: float = c.x + (float(i) - 2.5) * 0.28
		k.batang(Vector3(x, j.end.y + 0.02, -11.4), Vector3(x, j.end.y - 0.1 - 0.3 * Tukang.acak(float(i) * 2.7), -11.4), 0.026, 4, 0.002)


static func _lantai(k: Tukang, id: String, g: Dictionary) -> void:
	k.bangunan.pakai(g["lantai"][0], g["lantai"][1], g["lantai"][2])
	var kecuali: Array = []
	var z1: float = Denah.TANGGA_Z + float(Denah.ANAK) * Denah.ANAK_DALAM
	if id == "tangga":
		kecuali = [Rect2(Denah.TURUN_X.x - 0.4, Denah.TANGGA_Z, Denah.TURUN_X.y - Denah.TURUN_X.x + 0.4, z1), Rect2(Denah.NAIK_X.x, Denah.TANGGA_Z, Denah.NAIK_X.y - Denah.NAIK_X.x, z1)]
	elif id == "tangga_atas":
		kecuali = [Rect2(Denah.NAIK_X.x, Denah.TANGGA_Z, Denah.NAIK_X.y - Denah.NAIK_X.x, z1 - Denah.TANGGA_Z)]
	elif id == "tangga_bawah":
		kecuali = [Rect2(14.0, 0.0, 4.0, z1)]
	k.hampar(k.kotak, func(_x: float, _z: float) -> float: return k.y, Vector3.UP, 0.95, kecuali)


static func _langit(k: Tukang, id: String, g: Dictionary) -> void:
	var r: Rect2 = k.kotak
	var h: float = k.y + k.tinggi
	k.x = k.bangunan
	k.t = Transform3D.IDENTITY
	match str(g["langit"]):
		"kubah":
			var tx: Array[float] = [-17.7, -12.6, -7.2, -2.0]
			if id == "bahan":
				tx = [-1.4, 4.2, 9.6, 13.8]
			var lengkung: Callable = func(v: float, garis: Array[float]) -> float:
				for i: int in garis.size() - 1:
					if v <= garis[i + 1] + 0.001:
						var u: float = (v - garis[i]) / (garis[i + 1] - garis[i]) * 2.0 - 1.0
						return sqrt(maxf(0.0, 1.0 - u * u))
				return 0.0
			var naik: Callable = func(x: float, z: float) -> float: return k.y + 2.95 + 1.0 * maxf(float(lengkung.call(x, tx)), float(lengkung.call(z, TIANG_Z)))
			k.bangunan.pakai(Tukang.BATA, Color(0.86, 0.9, 0.88, 0), 0.42)
			k.hampar(r, naik, Vector3.DOWN, 0.62)
			# Rusuk batu di atas garis tiang.
			k.cat(Tukang.PAHAT, Color(1.15, 1.12, 1.02, 0), 0.9)
			for arah: int in 2:
				var garis: Array[float] = tx if arah == 0 else TIANG_Z
				var lintas: Array[float] = TIANG_Z if arah == 0 else tx
				for a: float in [garis[1], garis[2]]:
					for i: int in lintas.size() - 1:
						for j: int in 8:
							var u0: float = lerpf(lintas[i], lintas[i + 1], float(j) / 8.0)
							var u1: float = lerpf(lintas[i], lintas[i + 1], float(j + 1) / 8.0)
							var p: Vector3 = Vector3(a, k.y + 2.93 + float(lengkung.call(u0, lintas)), u0) if arah == 0 else Vector3(u0, k.y + 2.93 + float(lengkung.call(u0, lintas)), a)
							var q: Vector3 = Vector3(a, k.y + 2.93 + float(lengkung.call(u1, lintas)), u1) if arah == 0 else Vector3(u1, k.y + 2.93 + float(lengkung.call(u1, lintas)), a)
							k.batang(p, q, 0.13, 4)
		"papan":
			var kecuali: Array = []
			if id == "tangga":
				kecuali = [Rect2(Denah.NAIK_X.x, Denah.TANGGA_Z, 3.5, 6.7)]
			elif id == "tangga_bawah":
				kecuali = [Rect2(14.0, 0.0, 4.0, 7.3)]
			k.bangunan.pakai(Tukang.PAPAN, Color(0.85, 0.8, 0.76, 0), 0.6)
			k.hampar(r, func(_x: float, _z: float) -> float: return h - 0.4, Vector3.DOWN, 1.1, kecuali)
			k.cat(Adonan.Sel.LANTAI, Color(1.1, 0.95, 0.85, 0))
			if id == "tangga":
				for z: float in [-3.4, -1.6, 0.35]:
					k.blok(Vector3(r.get_center().x, h - 0.5, z), Vector3(r.size.x, 0.24, 0.24))
				k.blok(Vector3(12.05, h - 0.2, Denah.TANGGA_Z - 0.03), Vector3(3.5, 0.44, 0.06))
		"balok":
			k.bangunan.pakai(Tukang.PAPAN, Color(0.85, 0.8, 0.76, 0), 0.6)
			k.hampar(r, func(_x: float, _z: float) -> float: return h, Vector3.DOWN, 1.2)
			k.cat(Adonan.Sel.LANTAI, Color(1.2, 1.02, 0.9, 0))
			var panjang_x: bool = r.size.x <= r.size.y
			var n: int = maxi(2, roundi(maxf(r.size.x, r.size.y) / 1.9))
			for i: int in n + 1:
				var u: float = float(i) / float(n)
				if panjang_x:
					k.blok(Vector3(r.get_center().x, h - 0.12, lerpf(r.position.y + 0.12, r.end.y - 0.12, u)), Vector3(r.size.x, 0.26, 0.24))
				else:
					k.blok(Vector3(lerpf(r.position.x + 0.12, r.end.x - 0.12, u), h - 0.12, r.get_center().y), Vector3(0.24, 0.26, r.size.y))
			# Dua sisi lainnya diberi lis, supaya langit tidak mengintip di sela dinding dan papannya.
			for u: float in [0.0, 1.0]:
				if panjang_x:
					k.blok(Vector3(lerpf(r.position.x + 0.07, r.end.x - 0.07, u), h - 0.08, r.get_center().y), Vector3(0.14, 0.17, r.size.y))
				else:
					k.blok(Vector3(r.get_center().x, h - 0.08, lerpf(r.position.y + 0.07, r.end.y - 0.07, u)), Vector3(r.size.x, 0.17, 0.14))
		"aula":
			# Kuda-kuda atap terbuka, miring mengikuti atap ke arah jendela.
			var naik: Callable = func(_x: float, z: float) -> float: return k.y + minf(8.4, 4.1 + (10.7 - z) * 0.72)
			k.bangunan.pakai(Tukang.PAPAN, Color(0.75, 0.68, 0.66, 0), 0.6)
			k.hampar(r, naik, Vector3.DOWN, 1.4)
			k.cat(Adonan.Sel.LANTAI, Color(1.25, 1.0, 0.86, 0))
			for i: int in 7:
				var x: float = lerpf(r.position.x + 0.2, r.end.x - 0.2, float(i) / 6.0)
				k.blok(Vector3(x, k.y + 4.6, 5.0), Vector3(0.3, 0.34, 11.4))
				k.batang(Vector3(x, k.y + 4.0, 10.7), Vector3(x, k.y + 8.3, 4.6), 0.17, 4)
				k.batang(Vector3(x, k.y + 4.6, 3.6), Vector3(x, k.y + 8.3, 3.6), 0.14, 4)
				k.batang(Vector3(x, k.y + 4.6, 0.2), Vector3(x, k.y + 7.0, 3.5), 0.11, 4)
				for s: float in [-0.7, 10.7]:
					k.batang(Vector3(x, k.y + 3.3, s), Vector3(x, k.y + 4.5, 5.0 + (s - 5.0) * 0.78), 0.11, 4)
	k.x = k.benda


static func _tangga(k: Tukang, id: String) -> void:
	var a: Adonan = k.bangunan
	var turun: bool = id == "tangga_bawah"
	var lebar: Vector2 = Denah.TURUN_X if turun else Denah.NAIK_X
	for i: int in Denah.ANAK:
		var z0: float = Denah.TANGGA_Z + float(i) * Denah.ANAK_DALAM
		var z1: float = z0 + Denah.ANAK_DALAM
		var y: float = T - Denah.ANAK_NAIK * float(i + 1) if turun else T + Denah.ANAK_NAIK * float(i + 1)
		a.pakai(Tukang.LEMPENG if turun else Adonan.Sel.LANTAI, Color(1.15, 1.15, 1.1, 0) if turun else Color(1.35, 1.2, 1.1, 0), 0.8)
		a.segiempat(Vector3(lebar.x, y, z0), Vector3(lebar.y, y, z0), Vector3(lebar.y, y, z1), Vector3(lebar.x, y, z1), Vector3.UP)
		var zr: float = z0
		a.warna = Color(0.85, 0.82, 0.8, 0)
		if turun:
			a.segiempat(Vector3(lebar.x, y, zr), Vector3(lebar.y, y, zr), Vector3(lebar.y, y + Denah.ANAK_NAIK, zr), Vector3(lebar.x, y + Denah.ANAK_NAIK, zr), Vector3.BACK)
		else:
			a.segiempat(Vector3(lebar.x, y - Denah.ANAK_NAIK, zr), Vector3(lebar.y, y - Denah.ANAK_NAIK, zr), Vector3(lebar.y, y, zr), Vector3(lebar.x, y, zr), Vector3.FORWARD)
	k.t = Transform3D.IDENTITY
	k.x = k.bangunan
	if not turun:
		# Dinding pemisah kedua tangga beserta pegangannya.
		var p: Rect2 = Denah.PEMISAH_TANGGA
		k.cat(Adonan.Sel.PANEL, Color(1.15, 1.05, 0.95, 0), 0.8)
		k.blok(Vector3(p.get_center().x, T + 2.45, p.get_center().y), Vector3(p.size.x, 5.8, p.size.y))
		k.cat(Adonan.Sel.LANTAI, Color(1.4, 1.15, 1.0, 0))
		k.blok(Vector3(p.get_center().x, T + 1.3, p.position.y - 0.04), Vector3(0.52, 2.6, 0.12))
		for s: float in [-1.0, 1.0]:
			var x: float = p.get_center().x + s * 0.29
			var naik: float = 1.0 if s < 0.0 else -1.0
			k.batang(Vector3(x, T + 0.95, Denah.TANGGA_Z), Vector3(x, T + 0.95 + naik * 4.4, 7.3), 0.045, 5)
	k.x = k.benda


# --- Hiasan dan lampu tiap ruangan --------------------------------------------------------------

static func _bingkai(k: Tukang, c: Vector3, ke: Vector3, n: Vector3, u: Vector2, sel: int, petak: Rect2 = Rect2(0, 0, 1, 1), tepi: Color = Color(1.1, 0.8, 0.5, 0)) -> void:
	k.x = k.bangunan
	k.cat(Adonan.Sel.LANTAI, tepi)
	var b: Basis = Basis(ke, Vector3.UP, ke.cross(Vector3.UP))
	for s: float in [-1.0, 1.0]:
		k.blok(c + Vector3(0, s * (u.y * 0.5 + 0.03), 0) + n * 0.04, Vector3(u.x + 0.2, 0.09, 0.08), b)
		k.blok(c + ke * s * (u.x * 0.5 + 0.04) + n * 0.04, Vector3(0.09, u.y, 0.08), b)
	k.gambar(c + n * 0.03, Vector3.UP.cross(n) * u.x * 0.5, Vector3(0, u.y * 0.5, 0), sel, petak, Color(0.62, 0.56, 0.48, 0.02) if sel in [14, 28, Tukang.LUKISAN] else Color(1.15, 1.1, 1.0, 0.06))
	k.x = k.benda


static func _kait(k: Tukang, p: Vector3, turun: float, isi: String = "") -> void:
	k.rantai(p, p + Vector3(0, -turun, 0), 0.04)
	var q: Vector3 = p + Vector3(0, -turun, 0)
	k.cat(Adonan.Sel.POLOS, Tukang.BAJA)
	k.batang(q, q + Vector3(0, -0.14, 0), 0.016, 4)
	k.batang(q + Vector3(0, -0.14, 0), q + Vector3(0.08, -0.24, 0), 0.016, 4)
	k.batang(q + Vector3(0.08, -0.24, 0), q + Vector3(0.14, -0.1, 0), 0.014, 4, 0.002)
	if isi != "":
		k.tempel(isi, Tukang.letak(q + Vector3(0.08, -1.1, 0.0), turun * 9.0, PI * 0.5, 0.0), Color(1.3, 1.2, 1.02))


static func _tirai(k: Tukang, o: Vector3, ke: Vector3, lebar: float, h: float, w: Color = Color(1.1, 1, 1, 0)) -> void:
	k.x = k.bangunan
	k.bangunan.pakai(Adonan.Sel.TIRAI, w, 0.7)
	var n: Vector3 = ke.cross(Vector3.UP)
	var ruas: int = maxi(3, roundi(lebar / 0.22))
	for i: int in ruas:
		var z0: float = 0.1 if i % 2 else 0.0
		var z1: float = 0.0 if i % 2 else 0.1
		var p: Vector3 = o + ke * lebar * float(i) / float(ruas) + n * z0
		var q: Vector3 = o + ke * lebar * float(i + 1) / float(ruas) + n * z1
		for s: float in [-1.0, 1.0]:
			k.bangunan.segiempat(p, q, q + Vector3(0, h, 0), p + Vector3(0, h, 0), n * s, Color(0.6, 0.55, 0.55, 0), Color(0.6, 0.55, 0.55, 0), w, w)
	k.x = k.benda


## Lampu dinding: piring kuningan dengan dua lilin.
static func _lampu_dinding(k: Tukang, p: Vector3, n: Vector3, energi: float = 1.7) -> void:
	k.x = k.bangunan
	k.cat(Adonan.Sel.POLOS, Tukang.KUNINGAN)
	k.batang(p, p + n * 0.05, 0.15, 8)
	k.batang(p + n * 0.05, p + n * 0.24 + Vector3(0, -0.05, 0), 0.02, 4)
	k.bubut(p + n * 0.24 + Vector3(0, -0.06, 0), [[0.0, 0.03], [0.05, 0.09]], 6)
	k.lilin(p + n * 0.24, 0.18, 0.03)
	k.x = k.benda
	k.halo.append([p + n * 0.3 + Vector3(0, 0.24, 0), 0.7])
	k.terangi(p + n * 0.55 + Vector3(0, 0.3, 0), Tukang.EMAS, energi, 6.5)


static func _hias(k: Tukang, id: String) -> void:
	match id:
		"mayat":
			for r: Array in [[Vector3(-9.9, 3.96, 4.0), 1.4], [Vector3(-4.7, 3.9, 2.2), 1.3], [Vector3(-14.9, 3.9, 3.6), 1.5]]:
				k.di(r[0] - Vector3(0, float(r[1]) + 0.5, 0))
				k.lentera(Vector3.ZERO, r[1], 2.4, 7.5)
			k.t = Transform3D.IDENTITY
			_kait(k, Vector3(-11.6, 3.8, 3.0), 1.0)
			_kait(k, Vector3(-8.4, 3.8, -0.6), 1.2, "terbungkus")
			_kait(k, Vector3(-6.0, 3.8, 5.0), 0.9)
			_kait(k, Vector3(-16.4, 3.6, 5.8), 0.9, "terbungkus")
			# Ceruk jenazah di dinding utara, tiga di antaranya terisi.
			for i: int in 5:
				var x: float = -11.4 + 1.9 * float(i)
				_ceruk(k, Vector3(x, 0.7, -3.0), i != 2, float(i))
			k.di(Vector3(-2.35, 0, 3.4))
			k.gerombol(Vector3(0, 0, 0), 5, 1.6, 5.0)
			k.di(Vector3(-16.9, 0, 6.9))
			k.gerombol(Vector3.ZERO, 4, 1.4, 5.0)
			k.t = Transform3D.IDENTITY
			for b: Array in [[Vector3(-9.9, 0.008, 5.3), 0.7], [Vector3(-4.6, 0.008, 3.9), 0.55], [Vector3(-14.0, 0.008, 1.4), 0.6], [Vector3(-9.4, 0.008, -2.0), 0.5]]:
				k.bercak(b[0], b[1], (b[0] as Vector3).x)
			k.seret([Vector2(-9.2, 5.2), Vector2(-7.0, 7.6), Vector2(-3.6, 7.2), Vector2(-1.2, 7.0)], 0.34, 0.004, 3.0)
		"corong":
			k.lampu.append([Vector3(-20.0, 4.6, 4.0), Color(0.62, 0.78, 1.0), 1.6, 7.0, 0.0, 0.9])
			k.berkas.append([Vector3(-21.4, 4.4, 2.6), Vector3(-21.4, 4.4, 5.4), Vector3(-17.4, 0.05, 5.8), Vector3(-17.4, 0.05, 2.2), Color(0.6, 0.76, 1.0, 0.2), Color(0.5, 0.7, 1.0, 0.0)])
			k.cat(Adonan.Sel.POLOS, Tukang.SALJU)
			for i: int in 5:
				k.di(Vector3(-20.9 + 0.55 * float(i), 0, 2.7 + 0.6 * float(i % 3)), float(i))
				k.cat(Adonan.Sel.POLOS, Tukang.SALJU)
				k.bubut(Vector3.ZERO, [[0.0, 0.8], [0.12, 0.55], [0.22, 0.2]], 7)
			k.t = Transform3D.IDENTITY
			# Papan luncur untuk menurunkan jasad.
			k.cat(Adonan.Sel.LANTAI, Tukang.KAYU_TUA)
			k.pelat([Vector3(-21.6, 4.3, 3.2), Vector3(-21.6, 4.3, 4.8), Vector3(-20.6, 1.0, 4.8), Vector3(-20.6, 1.0, 3.2)], Vector3(0.05, 0.03, 0))
		"bahan":
			for r: Vector3 in [Vector3(6.9, 3.9, 4.0), Vector3(1.4, 3.8, 4.4), Vector3(12.0, 3.8, 8.4)]:
				k.di(r - Vector3(0, 1.8, 0))
				k.lentera(Vector3.ZERO, 1.3, 2.4, 7.5)
			k.t = Transform3D.IDENTITY
			_kait(k, Vector3(3.0, 3.7, 3.8), 1.0)
			_kait(k, Vector3(8.4, 3.7, 0.2), 1.1, "terbungkus")
			_kait(k, Vector3(10.8, 3.7, 4.0), 0.9)
			_bingkai(k, Vector3(6.8, 2.5, -3.0), Vector3.RIGHT, Vector3.BACK, Vector2(1.6, 1.2), Tukang.LEMBAR)
			k.di(Vector3(6.1, 0, -2.4))
			k.gerombol(Vector3.ZERO, 5, 1.7, 5.5)
			k.di(Vector3(7.6, 0, -2.3))
			k.gerombol(Vector3.ZERO, 4, 0.0)
			k.t = Transform3D.IDENTITY
			k.seret([Vector2(-1.2, 7.0), Vector2(2.6, 7.9), Vector2(7.0, 7.0), Vector2(9.6, 6.2), Vector2(12.0, 7.4), Vector2(15.8, 8.8)], 0.36, 0.004, 9.0)
			k.bercak(Vector3(9.4, 0.008, 5.4), 0.9, 2.0)
			k.bercak(Vector3(5.2, 0.006, 5.6), 0.8, 5.0, Color(0.14, 0.34, 0.13, 0.25))
		"tangga_bawah":
			_lampu_dinding(k, Vector3(17.7, 2.2, 9.0), Vector3.LEFT, 2.0)
			k.seret([Vector2(14.2, 8.5), Vector2(15.8, 8.8), Vector2(16.0, 7.5)], 0.32, 0.004, 5.0)
		"lobi":
			_lampu_gantung(k, Vector3(6.4, T + 3.75, 7.2), 0.55)
			_lampu_gantung(k, Vector3(-3.0, T + 3.75, 6.4), 0.55)
			_lampu_dinding(k, Vector3(-5.7, T + 2.1, 8.6), Vector3.RIGHT)
			_lampu_dinding(k, Vector3(0.2, T + 2.2, -2.7), Vector3.BACK, 1.5)
			# Papan kunci: paku kosong menurut warna pitanya.
			_bingkai(k, Vector3(-2.6, T + 1.75, -2.7), Vector3.RIGHT, Vector3.BACK, Vector2(1.9, 1.1), Tukang.PAPAN, Rect2(0, 0, 0.9, 0.5), Color(1.3, 0.9, 0.55, 0))
			var i: int = 0
			for id_kunci: String in Denah.KUNCI:
				var p: Vector3 = Vector3(-3.3 + 0.29 * float(i), T + 1.95, -2.62)
				k.cat(Adonan.Sel.POLOS, Tukang.KUNINGAN)
				k.batang(p, p + Vector3(0, 0, 0.08), 0.018, 5)
				k.cat(Adonan.Sel.POLOS, Color(Denah.KUNCI[id_kunci]["warna"], 0.2))
				k.blok(p + Vector3(0, 0.17, 0.0), Vector3(0.18, 0.08, 0.02))
				k.blok(p + Vector3(0, -0.12, 0.05), Vector3(0.045, 0.22, 0.012))
				i += 1
			# Aula tidak punya kunci lagi. Di pakunya menempel lilin merah.
			var paku: Vector3 = Vector3(-3.3 + 0.29 * float(i), T + 1.95, -2.62)
			k.cat(Adonan.Sel.POLOS, Tukang.KUNINGAN)
			k.batang(paku, paku + Vector3(0, 0, 0.08), 0.018, 5)
			k.cat(Adonan.Sel.POLOS, Color(0.62, 0.05, 0.06, 0.16))
			k.batang(paku + Vector3(0, -0.02, 0.0), paku + Vector3(0, -0.02, 0.045), 0.085, 9)
			k.blok(paku + Vector3(0.03, -0.17, 0.02), Vector3(0.05, 0.2, 0.012), Basis(Vector3.BACK, 0.14))
			_bingkai(k, Vector3(6.4, T + 1.9, -2.7), Vector3.RIGHT, Vector3.BACK, Vector2(1.0, 1.3), Adonan.Sel.LABEL)
			_bingkai(k, Vector3(-5.7, T + 2.3, 1.2), Vector3.BACK, Vector3.RIGHT, Vector2(1.5, 1.5), Tukang.LUKISAN)
			_bingkai(k, Vector3(9.7, T + 2.0, 3.0), Vector3.BACK, Vector3.LEFT, Vector2(1.5, 1.5), Tukang.LEMBAR)
			# Permadani dari pintu depan.
			k.permadani(Vector3(2.0, T, 7.9), Vector2(2.2, 5.0))
			# Ia sempat berdiri, jatuh, lalu merayap: jejaknya terputus dengan cap tangan di antaranya.
			k.seret([Vector2(9.6, -0.9), Vector2(8.2, -0.5), Vector2(6.9, 0.2)], 0.3, T + 0.006, 14.0, 0.35)
			k.seret([Vector2(5.4, 1.5), Vector2(4.4, 2.6), Vector2(3.6, 3.9)], 0.26, T + 0.008, 27.0, 0.45)
			k.seret([Vector2(2.7, 6.2), Vector2(2.2, 8.0), Vector2(2.0, 10.6)], 0.3, T + 0.034, 41.0, 0.3)
			for c: int in 9:
				var u: float = float(c) / 8.0
				var jalan: Vector2 = Vector2(6.6, 0.4).bezier_interpolate(Vector2(5.0, 1.8), Vector2(3.0, 4.2), Vector2(2.4, 7.4), u)
				var ki: bool = c % 2 == 0
				Tukang.Noda.cap(k.bangunan, jalan + Vector2(0.24 if ki else -0.24, 0.1), Vector2(-0.6, 0.8).rotated((Tukang.acak(float(c)) - 0.5) * 0.8), T + 0.034, ki, 1.25, float(c) + 3.0, 0.6, 0.2 + 0.05 * float(c))
		"belajar":
			_lampu_gantung(k, Vector3(-11.7, T + 3.7, 6.2), 0.6)
			k.di(Vector3(-11.7, T, 6.2))
			_meja_baca(k)
			k.di(Vector3(-6.9, T, 9.9))
			Perabot.karung(k, Vector3.ONE, 3.0)
			k.t = Transform3D.IDENTITY
			_bingkai(k, Vector3(-11.9, T + 2.9, 1.3), Vector3.RIGHT, Vector3.BACK, Vector2(1.2, 1.2), Tukang.LEMBAR)
			for i: int in 14:
				var f: float = float(i) * 3.7
				k.di(Vector3(-17.0 + 10.0 * Tukang.acak(f), T + 0.012, 2.2 + 7.0 * Tukang.acak(f * 1.9)), f)
				Perabot.lembar(k, Vector3.ZERO, 0.0, Vector2(0.3, 0.4), [Tukang.KERTAS, Tukang.JIMAT][i % 2], Rect2(0.5 * float(i % 2), 0, 0.5, 0.5))
			k.t = Transform3D.IDENTITY
		"pembelajaran":
			# Papan pelajaran: badan terbuka, dan lembar anatomi di kiri kanannya.
			_bingkai(k, Vector3(-13.6, T + 2.05, -10.7), Vector3.RIGHT, Vector3.BACK, Vector2(2.0, 1.7), Tukang.JIMAT, Rect2(0.5, 0.5, 0.5, 0.5), Color(1.2, 0.95, 0.75, 0))
			_bingkai(k, Vector3(-10.9, T + 2.3, -10.7), Vector3.RIGHT, Vector3.BACK, Vector2(1.5, 1.5), Tukang.LEMBAR)
			_bingkai(k, Vector3(-17.7, T + 2.3, -5.4), Vector3.BACK, Vector3.RIGHT, Vector2(1.5, 1.5), Tukang.LUKISAN)
			_lampu_gantung(k, Vector3(-12.0, T + 3.7, -5.4), 0.7)
			_lampu_dinding(k, Vector3(-6.3, T + 2.2, -6.0), Vector3.LEFT)
			# Lingkaran kapur di sekeliling meja bedahnya: batas yang tidak boleh dilewati murid.
			k.bercak(Vector3(-11.4, T + 0.008, -5.0), 0.8, 7.0)
			# Digores dengan tangan, dan sebagian sudah terinjak.
			for i: int in 44:
				if Tukang.acak(float(i) * 2.3 + 0.4) < 0.2:
					continue
				var s: float = TAU * float(i) / 44.0
				var e: float = TAU * float(i + 1) / 44.0
				var pudar: float = 0.2 + 0.3 * Tukang.acak(float(i) * 1.7)
				k.bangunan.pakai(Adonan.Sel.POLOS, Color(pudar, pudar, pudar * 0.94, 0), 1.0)
				var r0: float = 1.7 + 0.05 * sin(s * 3.0)
				var r1: float = 1.7 + 0.05 * sin(e * 3.0)
				var tebal: float = 0.02 + 0.035 * Tukang.acak(float(i) * 4.1)
				var o: Vector3 = Vector3(-12.0, T + 0.007, -5.6)
				k.bangunan.segiempat(o + Vector3(cos(s) * r0, 0, sin(s) * r0), o + Vector3(cos(e) * r1, 0, sin(e) * r1), o + Vector3(cos(e) * (r1 + tebal), 0, sin(e) * (r1 + tebal)), o + Vector3(cos(s) * (r0 + tebal), 0, sin(s) * (r0 + tebal)), Vector3.UP)
		"lab":
			_lampu_gantung(k, Vector3(1.4, T + 3.7, -6.4), 0.8)
			_kait(k, Vector3(-1.2, T + 3.8, -8.6), 0.9)
			_kait(k, Vector3(4.4, T + 3.8, -5.0), 1.0, "terbungkus")
			_bingkai(k, Vector3(-5.7, T + 2.0, -7.0), Vector3.BACK, Vector3.RIGHT, Vector2(1.5, 1.5), Tukang.LEMBAR)
			_bingkai(k, Vector3(9.7, T + 2.2, -6.6), Vector3.BACK, Vector3.LEFT, Vector2(1.2, 1.2), Tukang.KERTAS)
			k.bercak(Vector3(2.6, T + 0.008, -8.2), 0.7, 3.0)
			k.bercak(Vector3(6.4, T + 0.008, -7.2), 0.5, 5.0)
			k.bercak(Vector3(-3.8, T + 0.008, -8.6), 0.8, 9.0, Color(0.14, 0.32, 0.12, 0.2))
		"kakus", "kakus_atas":
			_lampu_dinding(k, Vector3(17.7, k.y + 2.0, -7.6), Vector3.LEFT, 1.6)
			k.bercak(Vector3(13.4, k.y + 0.008, -8.4), 0.8, 4.0 if id == "kakus" else 8.0)
			k.x = k.bangunan
			k.cat(Tukang.JIMAT, Color.WHITE)
			k.x = k.benda
			_bingkai(k, Vector3(10.3, k.y + 2.0, -7.6), Vector3.BACK, Vector3.RIGHT, Vector2(0.7, 0.9), Adonan.Sel.LABEL)
		"tangga":
			_lampu_dinding(k, Vector3(10.3, T + 2.2, -3.0), Vector3.RIGHT)
			_bingkai(k, Vector3(12.0, T + 2.2, -4.7), Vector3.RIGHT, Vector3.BACK, Vector2(1.4, 1.4), Tukang.LUKISAN)
			k.seret([Vector2(16.0, 0.5), Vector2(15.4, -1.2), Vector2(12.4, -1.2), Vector2(10.2, -0.9)], 0.34, T + 0.004, 21.0)
			k.lampu.append([Vector3(12.0, T + 5.6, 5.0), Tukang.EMAS, 0.0, 7.0, 0.0, 0.9])
		"tangga_atas":
			_lampu_dinding(k, Vector3(10.3, A + 2.2, 5.0), Vector3.RIGHT, 1.8)
			_lampu_dinding(k, Vector3(10.3, A + 2.2, -1.0), Vector3.RIGHT, 1.6)
			_bingkai(k, Vector3(12.6, A + 2.2, -4.7), Vector3.RIGHT, Vector3.BACK, Vector2(1.6, 1.6), Tukang.LUKISAN)
			# Pagar di sekeliling lubang tangga.
			k.x = k.bangunan
			k.cat(Adonan.Sel.PANEL, Color(1.2, 1.05, 0.95, 0), 0.9)
			k.blok(Vector3(12.05, A + 0.5, 0.5), Vector3(3.5, 1.0, 0.2))
			k.blok(Vector3(14.0, A + 0.5, 3.95), Vector3(0.4, 1.0, 6.7))
			k.cat(Adonan.Sel.LANTAI, Color(1.4, 1.15, 1.0, 0))
			k.blok(Vector3(12.05, A + 1.03, 0.5), Vector3(3.6, 0.08, 0.3))
			k.blok(Vector3(14.0, A + 1.03, 3.95), Vector3(0.5, 0.08, 6.9))
			k.x = k.benda
		"aula":
			for x: float in [-10.0, -1.4, 6.0]:
				_lampu_gantung(k, Vector3(x, A + 4.4, 5.0), 0.8, 10.0)
			_tirai(k, Vector3(-17.55, A + 0.2, 3.2), Vector3.BACK, 1.2, 4.0)
			_tirai(k, Vector3(-17.55, A + 0.2, 5.6), Vector3.BACK, 1.2, 4.0)
			_bingkai(k, Vector3(-17.68, A + 3.1, 5.0), Vector3.BACK, Vector3.RIGHT, Vector2(1.8, 1.8), Tukang.LUKISAN, Rect2(0, 0, 1, 1), Color(1.5, 1.05, 0.5, 0))
			for i: int in 5:
				var x: float = -14.0 + 5.0 * float(i)
				_bingkai(k, Vector3(x, A + 2.7, -0.7), Vector3.RIGHT, Vector3.BACK, Vector2(1.4, 1.8), [Tukang.LUKISAN, 14, Tukang.LUKISAN, 28, Tukang.LEMBAR][i])
				# Di sebelah gambar pertama ada pintu ke arsip.
				_tirai(k, Vector3(x + (1.5 if i > 0 else -1.9), A + 0.1, -0.62), Vector3.RIGHT, 1.0, 4.2)
			k.permadani(Vector3(-1.6, A, 5.0), Vector2(22.0, 1.9))
			k.bercak(Vector3(-9.0, A + 0.02, 5.0), 1.1, 3.0)
			k.bercak(Vector3(-4.0, A + 0.012, 7.0), 0.6, 6.0)
		"arsip":
			_lampu_gantung(k, Vector3(-11.8, A + 3.5, -5.2), 0.6, 7.5)
			_lampu_dinding(k, Vector3(-17.7, A + 2.2, -2.8), Vector3.RIGHT, 1.6)
			_lampu_dinding(k, Vector3(-13.1, A + 2.2, -10.7), Vector3.BACK, 1.3)
			# Di atas ujung rak tengah, supaya rak barat dan sudutnya tidak hitam.
			k.gerombol(Vector3(-14.5, A + 2.62, -6.4), 4, 2.4, 6.8)
			_bingkai(k, Vector3(-9.4, A + 2.1, -1.3), Vector3.RIGHT, Vector3.FORWARD, Vector2(0.9, 1.1), Adonan.Sel.LABEL)
			_bingkai(k, Vector3(-17.7, A + 2.2, -3.8), Vector3.BACK, Vector3.RIGHT, Vector2(0.9, 1.1), Adonan.Sel.LABEL)
			# Salju yang tertiup masuk lewat jendela tanpa kaca.
			for i: int in 5:
				k.di(Vector3(-12.1 + 0.36 * float(i), A, -10.36 + 0.3 * float(i % 2)), float(i))
				k.cat(Adonan.Sel.POLOS, Tukang.SALJU)
				k.bubut(Vector3.ZERO, [[0.0, 0.62 - 0.1 * float(i % 2)], [0.08, 0.42], [0.15, 0.14]], 7)
			# Berkas perkara yang ikut tertiup.
			for i: int in 18:
				var f: float = float(i) * 2.3 + 0.7
				var s: float = lerpf(-0.85, 0.35, Tukang.acak(f * 1.9))
				var r: float = 0.9 + 8.0 * pow(Tukang.acak(f), 1.6)
				k.di(Vector3(clampf(-11.4 + sin(s) * r, -16.9, -8.9), A + 0.012 + 0.0015 * float(i), minf(-10.0 + cos(s) * r, -1.8)), f)
				Perabot.lembar(k, Vector3.ZERO, 0.0, Vector2(0.3, 0.4) * (0.62 + 0.55 * Tukang.acak(f * 3.1)), [Tukang.KERTAS, Tukang.JIMAT][i % 2], Rect2(0.5 * float(i % 2), 0, 0.5, 0.5), 0.42 + 0.5 * Tukang.acak(f * 5.3))
			k.t = Transform3D.IDENTITY
			k.permadani(Vector3(-15.4, A, -3.7), Vector2(2.6, 1.4))
		"dosen":
			_lampu_gantung(k, Vector3(4.6, A + 3.5, -5.6), 0.7)
			_bingkai(k, Vector3(5.0, A + 2.85, -10.7), Vector3.RIGHT, Vector3.BACK, Vector2(1.1, 1.4), 14, Rect2(0, 0, 1, 1), Color(1.5, 1.05, 0.5, 0))
			# Senyumnya dijahit di atas kanvasnya.
			k.cat(Adonan.Sel.POLOS, Color(0.05, 0.03, 0.03, 0))
			for i: int in 7:
				var u: float = (float(i) - 3.0) * 0.1
				k.blok(Vector3(5.0 + u, A + 2.56 + u * u * 0.9, -10.6), Vector3(0.02, 0.13, 0.02), Basis(Vector3.BACK, 0.25 if i % 2 else -0.2))
			k.batang(Vector3(5.32, A + 2.66, -10.59), Vector3(5.42, A + 2.3, -10.56), 0.008, 3)
			k.permadani(Vector3(1.0, A, -7.1), Vector2(5.0, 3.2))
			k.permadani(Vector3(6.2, A, -3.6), Vector2(3.4, 1.8))
			k.seret([Vector2(4.4, -4.6), Vector2(5.6, -6.4), Vector2(7.4, -8.4)], 0.3, A + 0.006, 9.0)
			k.bercak(Vector3(4.2, A + 0.01, -5.2), 0.8, 5.0)
			# Buku dan kertas yang jatuh di sekitar kursi baca.
			for i: int in 9:
				var f: float = float(i) * 2.7 + 0.6
				k.di(Vector3(-2.6 + 7.4 * Tukang.acak(f), A + 0.016, -8.6 + 4.4 * Tukang.acak(f * 1.9)), f)
				Perabot.lembar(k, Vector3.ZERO, 0.0, Vector2(0.3, 0.4), [Tukang.KERTAS, Tukang.JIMAT][i % 2], Rect2(0.5 * float(i % 2), 0, 0.5, 0.5))
			k.t = Transform3D.IDENTITY
			_bingkai(k, Vector3(-3.0, A + 2.1, -1.3), Vector3.RIGHT, Vector3.FORWARD, Vector2(1.5, 1.5), Tukang.LEMBAR)


## Ceruk jenazah di dinding batu.
static func _ceruk(k: Tukang, p: Vector3, terisi: bool, f: float) -> void:
	k.x = k.bangunan
	k.cat(Tukang.PAHAT, Color(1.1, 1.06, 0.98, 0), 1.0)
	for s: float in [-1.0, 1.0]:
		k.blok(p + Vector3(s * 0.8, 0.42, 0.06), Vector3(0.16, 1.0, 0.16))
	k.blok(p + Vector3(0, 0.98, 0.07), Vector3(1.8, 0.16, 0.2))
	k.blok(p + Vector3(0, -0.06, 0.1), Vector3(1.8, 0.12, 0.26))
	k.cat(Adonan.Sel.POLOS, Color(0.05, 0.06, 0.06, 0))
	k.blok(p + Vector3(0, 0.44, 0.0), Vector3(1.5, 0.9, 0.03))
	k.x = k.benda
	if terisi:
		k.cat(Adonan.Sel.KAIN, Color(0.86, 0.86, 0.78, 0), 1.6)
		k.x.batang(p + Vector3(-0.66, 0.16, 0.05), p + Vector3(0.62, 0.14, 0.05), [[0.0, 0.07], [0.16, 0.11], [0.26, 0.08], [0.4, 0.15], [0.8, 0.1], [1.0, 0.09]], 6)
		Perabot.tengkorak(k, p + Vector3(0.56, 0.0, 0.14), 0.5, 1.1)
	else:
		k.di(p + Vector3(0.1, 0, 0.12))
		k.gerombol(Vector3.ZERO, 4, 1.3, 4.5)
		k.t = Transform3D.IDENTITY
	if f > 1e6:
		return


## Lampu gantung dari roda gerobak berisi lilin.
static func _lampu_gantung(k: Tukang, p: Vector3, turun: float, jauh: float = 8.5) -> void:
	k.rantai(p, p + Vector3(0, -turun, 0), 0.04)
	var o: Vector3 = p + Vector3(0, -turun - 0.35, 0)
	var r: float = 0.62
	for i: int in 10:
		var a: float = TAU * float(i) / 10.0
		var b: float = TAU * float(i + 1) / 10.0
		k.cat(Adonan.Sel.LANTAI, Tukang.KAYU)
		k.batang(o + Vector3(cos(a), 0, sin(a)) * r, o + Vector3(cos(b), 0, sin(b)) * r, 0.045, 4)
		if i % 2 == 0:
			k.batang(o, o + Vector3(cos(a), 0, sin(a)) * r, 0.026, 4)
			k.lilin(o + Vector3(cos(a), 0.04, sin(a)) * Vector3(r, 1, r), 0.15, 0.026)
		if i % 5 == 0 or i == 3 or i == 8:
			k.cat(Adonan.Sel.POLOS, Tukang.BESI)
			k.batang(o + Vector3(cos(a), 0, sin(a)) * r, p + Vector3(0, -turun, 0), 0.01, 3)
	k.halo.append([o + Vector3(0, 0.2, 0), 1.3])
	k.terangi(o + Vector3(0, -0.15, 0), Tukang.EMAS, 3.0, jauh, 0.8, 0.8)


static func _meja_baca(k: Tukang) -> void:
	k.permadani(Vector3.ZERO, Vector2(6.4, 3.2))


# --- Pintu --------------------------------------------------------------------------------------------

## Satu daun pintu. Engselnya di titik nol, daunnya ke +x selebar w, tebalnya di z.
static func daun(id: String, w: float, h: float, muka_dalam: bool) -> ArrayMesh:
	var k: Tukang = Tukang.new()
	var batu: bool = id in ["bahan", "kripta", "lorong", "es", "gubuk"]
	var besi: bool = id == "gerbang"
	if besi:
		k.cat(Adonan.Sel.POLOS, Color(0.24, 0.24, 0.29, 0))
		for i: int in 8:
			var x: float = (float(i) + 0.5) * w / 8.0
			k.batang(Vector3(x, 0.08, 0), Vector3(x, h * (0.86 + 0.1 * float(i) / 8.0), 0), 0.03, 5)
			k.batang(Vector3(x, h * (0.86 + 0.1 * float(i) / 8.0), 0), Vector3(x, h * (0.93 + 0.1 * float(i) / 8.0), 0), 0.05, 4, 0.002)
		for y: float in [0.25, 1.5, h * 0.8]:
			k.blok(Vector3(w * 0.5, y, 0), Vector3(w, 0.09, 0.07))
	else:
		k.cat(Tukang.PETI if batu else (Tukang.PANEL_HIJAU if id in ["lab", "kakus", "kakus_atas", "depan"] else Adonan.Sel.PANEL), Color(1.25, 1.2, 1.1, 0), 1.0 / w if not batu else 0.9)
		k.x.uv_khusus = func(p: Vector3, n: Vector3) -> Vector3: return Vector3(p.x / w if absf(n.z) > 0.5 else 0.05, -p.y / h * (1.0 if not batu else 1.6), float(k.x.sel))
		k.blok(Vector3(w * 0.5, h * 0.5, 0), Vector3(w - 0.03, h - 0.04, 0.1))
		k.x.uv_khusus = Callable()
		k.cat(Adonan.Sel.POLOS, Color(0.24, 0.24, 0.28, 0))
		for y: float in [h * 0.2, h * 0.78]:
			k.blok(Vector3(w * 0.42, y, 0), Vector3(w * 0.8, 0.09, 0.13))
	# Cincin penarik.
	k.cat(Adonan.Sel.POLOS, Tukang.KUNINGAN)
	for s: float in [-1.0, 1.0]:
		for i: int in 6:
			var a: float = TAU * float(i) / 6.0
			var b: float = TAU * float(i + 1) / 6.0
			k.batang(Vector3(w - 0.17 + cos(a) * 0.07, 1.12 + sin(a) * 0.07, s * 0.08), Vector3(w - 0.17 + cos(b) * 0.07, 1.12 + sin(b) * 0.07, s * 0.08), 0.013, 4)
	k.dasar = Color(0.78, 0.8, 0.84)
	k.di_luar = true
	k.panggang()
	if muka_dalam:
		pass
	return k.benda.jadi()


## Gembok dengan pita warna kuncinya, digantung di tengah pintu.
static func gembok(warna: Color) -> ArrayMesh:
	var k: Tukang = Tukang.new()
	k.cat(Adonan.Sel.POLOS, Color(0.3, 0.3, 0.35, 0.05))
	for s: float in [-1.0, 1.0]:
		k.rantai(Vector3(-0.6, 0.12, 0.12 * s), Vector3(0.6, -0.1, 0.12 * s), 0.05)
		k.rantai(Vector3(-0.6, -0.14, 0.12 * s), Vector3(0.6, 0.12, 0.12 * s), 0.05)
		k.cat(Adonan.Sel.POLOS, Tukang.KUNINGAN)
		k.blok(Vector3(0, -0.1, 0.18 * s), Vector3(0.26, 0.28, 0.1))
		for i: int in 5:
			var a: float = PI * float(i) / 5.0
			var b: float = PI * float(i + 1) / 5.0
			k.batang(Vector3(cos(a) * 0.085, 0.04 + sin(a) * 0.12, 0.18 * s), Vector3(cos(b) * 0.085, 0.04 + sin(b) * 0.12, 0.18 * s), 0.02, 4)
		k.cat(Adonan.Sel.POLOS, Color(0.03, 0.03, 0.03, 0))
		k.blok(Vector3(0, -0.11, 0.232 * s), Vector3(0.04, 0.1, 0.01))
		# Pitanya menyala sedikit supaya warnanya terbaca.
		k.cat(Adonan.Sel.POLOS, Color(warna, 0.32))
		k.blok(Vector3(-0.05, -0.42, 0.2 * s), Vector3(0.09, 0.44, 0.02), Basis(Vector3.BACK, 0.12))
		k.blok(Vector3(0.07, -0.38, 0.2 * s), Vector3(0.09, 0.36, 0.02), Basis(Vector3.BACK, -0.16))
		k.blok(Vector3(0, -0.24, 0.24 * s), Vector3(0.2, 0.1, 0.04))
	return k.benda.jadi()


## Palang kayu dari sisi dalam pintu yang hanya bisa dibuka dari sana. Pintunya di z 0.
static func palang(lebar: float) -> ArrayMesh:
	var k: Tukang = Tukang.new()
	k.cat(Adonan.Sel.LANTAI, Color(1.1, 0.9, 0.74, 0))
	k.blok(Vector3(0, 0, 0.17), Vector3(lebar + 0.36, 0.22, 0.12), Basis(Vector3.BACK, 0.02))
	k.cat(Adonan.Sel.POLOS, Color(0.24, 0.24, 0.28, 0))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * lebar * 0.36, -0.02, 0.12), Vector3(0.1, 0.36, 0.1))
		k.blok(Vector3(s * lebar * 0.36, -0.06, 0.25), Vector3(0.1, 0.3, 0.04))
	k.dasar = Color(0.86, 0.86, 0.88)
	k.di_luar = true
	k.panggang()
	return k.benda.jadi()


# --- Dari luar ------------------------------------------------------------------------------------------

static func luar() -> Tukang:
	var k: Tukang = Tukang.new()
	k.di_luar = true
	k.dasar = Color(0.7, 0.72, 0.76)
	var bata: Color = Color(1.05, 1.0, 0.98, 0)
	var alas: float = Denah.TENGAH
	var h: float = Denah.TERITIS - alas
	for s: Array in [[Vector3(-18.3, alas, 11.3), Vector3.RIGHT, Vector3.BACK, 36.6, "x", 11.0, -18.3], [Vector3(-18.3, alas, -11.3), Vector3.RIGHT, Vector3.FORWARD, 36.6, "x", -11.0, -18.3], [Vector3(-18.3, alas, -11.3), Vector3.BACK, Vector3.LEFT, 22.6, "z", -18.0, -11.3], [Vector3(18.3, alas, -11.3), Vector3.BACK, Vector3.RIGHT, 22.6, "z", 18.0, -11.3]]:
		var o: Vector3 = s[0]
		var ke: Vector3 = s[1]
		var n: Vector3 = s[2]
		var lubang: Array = []
		var pintu: Vector2 = Vector2(-9.0, -9.0)
		if float(s[5]) == 11.0:
			pintu = Vector2(18.8, 21.8)
			lubang.append([18.8, 21.8, 0.0, 3.2])
		elif float(s[5]) == 18.0:
			pintu = Vector2(8.0, 9.8)
			lubang.append([8.0, 9.8, 0.0, 2.7])
		elif float(s[5]) == -11.0:
			var j: Rect2 = Denah.JENDELA_ARSIP
			lubang.append([j.position.x - o.x, j.end.x - o.x, j.position.y - alas, j.end.y - alas])
		var kaca: Array = []
		for j: Array in JENDELA:
			if j[0] == s[4] and float(j[1]) == float(s[5]):
				var c: float = float(j[2]) - float(s[6])
				lubang.append([c - float(j[3]), c + float(j[3]), float(j[4]) - alas, float(j[5]) - alas])
				kaca.append([c, float(j[3]), float(j[4]) - alas, float(j[5]) - alas])
		k.dinding(o, ke, n, float(s[3]), [0.0, 0.7, 1.2, 2.4, 3.9, 4.5, 6.4, h], lubang, func(y: float) -> Array: return [Tukang.PAHAT, Color(0.95, 0.98, 1.0, 0), 0.5] if y < 0.7 else [Tukang.BATA, bata, 0.36], 1.6)
		k.x = k.bangunan
		var b: Basis = Basis(ke, Vector3.UP, ke.cross(Vector3.UP))
		k.cat(Tukang.PAHAT, Color(1.15, 1.14, 1.12, 0), 0.8)
		for y: float in [4.15, h - 0.12]:
			k.blok(o + ke * float(s[3]) * 0.5 + Vector3(0, y, 0) + n * 0.08, Vector3(float(s[3]) + 0.3, 0.26, 0.24), b)
		# Penopang di antara jendela.
		var penopang: int = 8 if float(s[3]) > 30.0 else 5
		for i: int in penopang + 1:
			var u: float = float(s[3]) * float(i) / float(penopang)
			if u > pintu.x - 1.4 and u < pintu.y + 1.4:
				continue
			k.cat(Tukang.PAHAT, Color(1.05, 1.05, 1.04, 0), 0.7)
			k.blok(o + ke * u + Vector3(0, 2.3, 0) + n * 0.24, Vector3(0.7, 4.6, 0.6), b, 0.9)
			k.blok(o + ke * u + Vector3(0, 5.6, 0) + n * 0.14, Vector3(0.5, 2.6, 0.36), b, 0.8)
			k.cat(Adonan.Sel.POLOS, Tukang.SALJU)
			k.blok(o + ke * u + Vector3(0, 4.66, 0) + n * 0.24, Vector3(0.7, 0.16, 0.6), b, 0.7)
		for j: Array in kaca:
			_jendela_luar(k, o, ke, n, j, b)
		# Salju yang menumpuk di kaki dinding.
		var bersih: Array = [[pintu.x, pintu.y]]
		if float(s[5]) == -18.0:
			# Corong mayat tepat di kaki dinding ini.
			bersih.append([12.8, 17.8])
		k.timbunan(o, ke, n, float(s[3]), bersih, float(s[5]))
	_kusen(k, Vector3(18.3, alas, -11.3), Vector3.BACK, Vector3.RIGHT, [8.0, 9.8, 2.7, "batu"])
	_jendela_kosong_luar(k)
	_atap(k)
	_serambi(k)
	k.x = k.benda
	k.panggang()
	return k


static func _jendela_luar(k: Tukang, o: Vector3, ke: Vector3, n: Vector3, j: Array, b: Basis) -> void:
	var c: Vector3 = o + ke * float(j[0])
	var l: float = j[1]
	var bawah: float = j[2]
	var atas: float = j[3]
	var d: Vector3 = -n * 0.22
	# Dihitung dari bilangan bulat, supaya jendela yang menyala selalu yang sama.
	var urut: int = roundi(c.x * 10.0) * 7 + roundi(c.z * 10.0) * 3 + roundi(bawah * 10.0)
	var nyala: bool = posmod(urut, 5) < 3
	var a: Adonan = k.bangunan
	a.pakai(Tukang.KASA, Color.WHITE, 0.6)
	var w0: Color = Color(1.1, 0.66, 0.26, 0.9) if nyala else Color(0.3, 0.36, 0.44, 0.2)
	var w1: Color = Color(0.7, 0.36, 0.14, 0.8) if nyala else Color(0.18, 0.22, 0.3, 0.1)
	a.segiempat(c - ke * l + d + Vector3(0, bawah, 0), c + ke * l + d + Vector3(0, bawah, 0), c + ke * l + d + Vector3(0, atas, 0), c - ke * l + d + Vector3(0, atas, 0), n, w0, w0, w1, w1)
	if nyala:
		# Cahayanya menembus kabut, supaya gedungnya terlihat berpenghuni dari jauh.
		k.halo.append([c + Vector3(0, lerpf(bawah, atas, 0.45), 0) + n * 0.3, 1.9])
		k.halo.append([c + Vector3(0, lerpf(bawah, atas, 0.45), 0) + n * 0.32, 0.9])
		if posmod(urut, 5) == 1:
			# Ada yang berdiri di baliknya dan menghadap keluar.
			var p: Vector3 = c + ke * l * 0.16 + d * 0.92
			k.cat(Adonan.Sel.POLOS, Color(0.05, 0.03, 0.03, 0))
			k.blok(p + Vector3(0, bawah + 0.3, 0), Vector3(l * 0.95, 0.6, 0.03), b)
			k.blok(p + Vector3(0, bawah + 0.66, 0), Vector3(l * 0.62, 0.16, 0.03), b)
			k.blok(p + ke * 0.02 + Vector3(0, bawah + 0.86, 0), Vector3(0.21, 0.3, 0.03), b * Basis(Vector3.BACK, 0.12))
	a.pakai(Tukang.PAHAT, Color(0.9, 0.9, 0.9, 0), 0.8)
	for s: float in [-1.0, 1.0]:
		var q: Vector3 = c + ke * l * s
		a.segiempat(q + Vector3(0, bawah, 0), q + d + Vector3(0, bawah, 0), q + d + Vector3(0, atas, 0), q + Vector3(0, atas, 0), -ke * s)
		var naik: float = l * 1.05
		a.segitiga(q + Vector3(0, atas - naik, 0) + n * 0.004, q + Vector3(0, atas, 0) + n * 0.004, c + ke * l * 0.62 * s + Vector3(0, atas - naik * 0.34, 0) + n * 0.004, n)
		a.segitiga(q + Vector3(0, atas, 0) + n * 0.004, c + ke * l * 0.62 * s + Vector3(0, atas - naik * 0.34, 0) + n * 0.004, c + Vector3(0, atas, 0) + n * 0.004, n)
		k.cat(Tukang.PAHAT, Color(1.1, 1.08, 1.04, 0), 0.9)
		k.blok(q + ke * 0.09 * s + Vector3(0, (bawah + atas) * 0.5, 0) + n * 0.03, Vector3(0.18, atas - bawah + 0.3, 0.12), b)
	k.blok(c + Vector3(0, atas + 0.12, 0) + n * 0.05, Vector3(l * 2.0 + 0.5, 0.2, 0.18), b)
	k.blok(c + Vector3(0, bawah - 0.08, 0) + n * 0.08, Vector3(l * 2.0 + 0.4, 0.14, 0.26), b)
	k.cat(Adonan.Sel.POLOS, Tukang.SALJU)
	k.blok(c + Vector3(0, bawah + 0.03, 0) + n * 0.1, Vector3(l * 2.0 + 0.3, 0.09, 0.22), b, 0.8)
	k.cat(Adonan.Sel.POLOS, Color(0.12, 0.11, 0.13, 0))
	k.blok(c + d * 0.8 + Vector3(0, (bawah + atas) * 0.5, 0), Vector3(0.05, atas - bawah, 0.04), b)
	for i: int in 3:
		k.blok(c + d * 0.8 + Vector3(0, lerpf(bawah, atas, (float(i) + 1.0) / 4.0), 0), Vector3(l * 2.0, 0.04, 0.04), b)
	# Tetes es di bawah ambang.
	k.cat(Adonan.Sel.POLOS, Color(0.7, 0.84, 1.0, 0.1))
	for i: int in 4:
		var f: float = c.x + c.z + float(i) * 1.7
		k.batang(c + ke * (float(i) - 1.5) * l * 0.5 + Vector3(0, bawah - 0.14, 0) + n * 0.18, c + ke * (float(i) - 1.5) * l * 0.5 + Vector3(0, bawah - 0.24 - 0.3 * Tukang.acak(f), 0) + n * 0.18, 0.026, 4, 0.002)


static func _atap(k: Tukang) -> void:
	var y0: float = Denah.TERITIS
	var y1: float = Denah.BUBUNGAN
	var a: Adonan = k.bangunan
	for s: float in [-1.0, 1.0]:
		var lalu: Array = []
		for j: int in 11:
			var u: float = float(j) / 10.0
			var z: float = lerpf(12.0, 0.0, u)
			var y: float = lerpf(y0 - 0.35, y1, u)
			var kini: Array = []
			for i: int in 27:
				kini.append(Vector3(lerpf(-19.0, 19.0, float(i) / 26.0), y + 0.12 * Tukang.acak(float(i) * 3.0 + float(j) * 7.0 + s), z * s))
			if not lalu.is_empty():
				for i: int in 26:
					# Sirap gelap mengintip di tempat saljunya longsor.
					var longsor: bool = sin(float(i) * 0.9 + s) + 0.8 * sin(float(i) * 0.37 + float(j) * 0.8) + 1.1 * Tukang.acak(float(i) * 5.3 + float(j) * 2.9 + s * 3.0) > (0.9 if j < 4 else 1.7)
					a.pakai(Tukang.PETI if longsor else Adonan.Sel.POLOS, Color(0.62, 0.62, 0.68, 0) if longsor else Color(0.86, 0.89, 0.94, 0), 0.8)
					a.segiempat(lalu[i], lalu[i + 1], kini[i + 1], kini[i], Vector3(0, 1, s))
			lalu = kini
		# Teritis dan tetes esnya.
		k.x = k.bangunan
		k.cat(Adonan.Sel.LANTAI, Tukang.KAYU_TUA)
		k.blok(Vector3(0, y0 - 0.42, 11.9 * s), Vector3(38.0, 0.18, 0.2))
		k.cat(Adonan.Sel.POLOS, Color(0.72, 0.86, 1.0, 0.1))
		for i: int in 60:
			var x: float = -18.6 + 37.2 * float(i) / 59.0
			k.batang(Vector3(x, y0 - 0.5, 11.95 * s), Vector3(x, y0 - 0.6 - 0.6 * Tukang.acak(float(i) * 3.3 + s), 11.95 * s), 0.035, 3, 0.002)
	# Dinding segitiga di kedua ujung.
	for s: float in [-1.0, 1.0]:
		var x: float = 18.3 * s
		a.pakai(Tukang.BATA, Color(1.0, 0.98, 0.96, 0), 0.36)
		a.segitiga(Vector3(x, y0, -11.3), Vector3(x, y0, 0), Vector3(x, y1 - 0.3, 0), Vector3(s, 0, 0))
		a.segitiga(Vector3(x, y0, 11.3), Vector3(x, y0, 0), Vector3(x, y1 - 0.3, 0), Vector3(s, 0, 0))
		k.x = a
		k.cat(Adonan.Sel.POLOS, Color(1.0, 0.6, 0.24, 0.8))
		k.bubut(Vector3(0, 0, 0), [[0.0, 0.001], [0.001, 0.001]], 3)
		k.batang(Vector3(x, y0 + 2.6, 0), Vector3(x + s * 0.05, y0 + 2.6, 0), 0.9, 10)
		k.cat(Tukang.PAHAT, Color(1.1, 1.08, 1.04, 0), 1.0)
		for i: int in 10:
			var p: float = TAU * float(i) / 10.0
			var q: float = TAU * float(i + 1) / 10.0
			k.batang(Vector3(x + s * 0.06, y0 + 2.6 + sin(p) * 0.98, cos(p) * 0.98), Vector3(x + s * 0.06, y0 + 2.6 + sin(q) * 0.98, cos(q) * 0.98), 0.12, 4)
		k.cat(Adonan.Sel.POLOS, Color(0.12, 0.11, 0.13, 0))
		k.blok(Vector3(x + s * 0.08, y0 + 2.6, 0), Vector3(0.05, 1.8, 0.07))
		k.blok(Vector3(x + s * 0.08, y0 + 2.6, 0), Vector3(0.05, 0.07, 1.8))
	# Cerobong, dan menara lonceng kecil di atas pintu depan.
	for c: Array in [[Vector3(1.0, 17.2, -9.0), 5.4], [Vector3(9.0, 17.0, -8.6), 4.2], [Vector3(-13.0, 18.6, 3.0), 3.4]]:
		k.cat(Tukang.BATA, Color(0.95, 0.85, 0.82, 0), 0.6)
		k.blok(c[0], Vector3(1.1, float(c[1]), 1.1))
		k.blok((c[0] as Vector3) + Vector3(0, float(c[1]) * 0.5, 0), Vector3(1.34, 0.3, 1.34))
		k.cat(Adonan.Sel.POLOS, Tukang.SALJU)
		k.blok((c[0] as Vector3) + Vector3(0, float(c[1]) * 0.5 + 0.2, 0), Vector3(1.2, 0.14, 1.2), Basis.IDENTITY, 0.8)
	k.di(Vector3(2.0, 18.6, 1.6))
	k.cat(Tukang.PAPAN, Color(0.9, 0.86, 0.84, 0), 0.7)
	k.blok(Vector3(0, 0.6, 0), Vector3(2.6, 2.6, 2.6))
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		k.blok(Vector3(s.x * 1.1, 2.7, s.y * 1.1), Vector3(0.26, 1.8, 0.26))
	k.cat(Adonan.Sel.POLOS, Color(0.5, 0.38, 0.2, 0.05))
	k.bubut(Vector3(0, 2.2, 0), [[0.0, 0.6], [0.2, 0.44], [0.7, 0.34], [0.86, 0.1]], 8)
	k.cat(Tukang.PETI, Color(0.55, 0.56, 0.64, 0), 0.8)
	k.bubut(Vector3(0, 3.5, 0), [[0.0, 2.1], [0.5, 1.5], [2.8, 0.12]], 4)
	k.cat(Adonan.Sel.POLOS, Tukang.SALJU)
	k.bubut(Vector3(0, 3.62, 0), [[0.0, 2.02], [0.44, 1.48], [1.3, 0.9]], 4)
	k.cat(Adonan.Sel.POLOS, Tukang.BESI)
	k.batang(Vector3(0, 6.2, 0), Vector3(0, 7.8, 0), 0.05, 4)
	k.blok(Vector3(0, 7.2, 0), Vector3(0.7, 0.09, 0.09))
	k.t = Transform3D.IDENTITY


## Serambi pintu depan: undakan datar, dua tiang, papan nama, dan dua lentera.
static func _serambi(k: Tukang) -> void:
	k.x = k.bangunan
	var y: float = Denah.TENGAH
	k.cat(Tukang.LEMPENG, Color(1.15, 1.18, 1.2, 0), 0.6)
	k.blok(Vector3(2.0, y + 0.012, 12.6), Vector3(4.6, 0.024, 2.6))
	k.cat(Tukang.PAHAT, Color(1.15, 1.12, 1.08, 0), 0.8)
	for s: float in [-1.0, 1.0]:
		k.bubut(Vector3(2.0 + s * 2.05, y, 11.62), [[0.0, 0.34, 0.7], [0.3, 0.34], [0.4, 0.24], [3.1, 0.21], [3.2, 0.32], [3.5, 0.34]], 8)
	k.blok(Vector3(2.0, y + 3.7, 11.5), Vector3(5.2, 0.5, 0.9))
	for s: float in [-1.0, 1.0]:
		k.pelat([Vector3(2.0 + s * 2.8, y + 3.95, 11.6), Vector3(2.0, y + 5.1, 11.6), Vector3(2.0, y + 4.8, 11.6), Vector3(2.0 + s * 2.4, y + 3.9, 11.6)], Vector3(0, 0, 0.9))
	k.cat(Adonan.Sel.POLOS, Tukang.SALJU)
	for s: float in [-1.0, 1.0]:
		k.pelat([Vector3(2.0 + s * 2.85, y + 4.0, 11.6), Vector3(2.0, y + 5.16, 11.6), Vector3(2.0, y + 5.32, 11.6), Vector3(2.0 + s * 2.8, y + 4.14, 11.6)], Vector3(0, 0, 0.96))
	k.cat(Tukang.PAHAT, Color(0.9, 0.88, 0.84, 0), 0.8)
	k.pelat([Vector3(-0.3, y + 3.95, 11.4), Vector3(4.3, y + 3.95, 11.4), Vector3(2.0, y + 4.85, 11.4)], Vector3(0, 0, 0.3))
	Perabot.tengkorak(k, Vector3(2.0, y + 4.05, 11.62), 0.0, 2.0)
	k.gambar(Vector3(2.0, y + 3.7, 11.97), Vector3(0.9, 0, 0), Vector3(0, 0.22, 0), Tukang.PLAKAT, Rect2(0, 0, 0.5, 0.25), Color(1.2, 1.1, 0.9, 0.2))
	for s: float in [-1.0, 1.0]:
		k.di(Vector3(2.0 + s * 2.05, y + 2.2, 12.1))
		k.lentera(Vector3.ZERO, 0.7, 2.6, 8.0)
	k.t = Transform3D.IDENTITY
