extends RefCounted
## Semua perabot dunia terbuka. Nama fungsinya sama dengan nama di denah.gd. Tiap fungsi
## membuat bendanya di titik nol lantai, muka depannya ke +z, dengan ukuran tabrakan u.

const Tukang := preload("res://versi/3d-kota-bedah/scripts/view/dunia/tukang.gd")
const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")

const P: int = Adonan.Sel.POLOS
const KAYU: int = Adonan.Sel.LANTAI
const PANEL: int = Adonan.Sel.PANEL
const KAIN: int = Adonan.Sel.KAIN
const DAGING: int = Adonan.Sel.DAGING
const TULANG: int = Adonan.Sel.TULANG
const LINEN: Color = Color(0.9, 0.88, 0.8, 0)
const CAIRAN: Array[Color] = [Color(0.72, 1.0, 0.6, 0.42), Color(1.0, 0.72, 0.3, 0.42), Color(0.5, 0.9, 0.78, 0.38), Color(0.95, 0.46, 0.3, 0.36)]


## Berkas ini sendiri, untuk memanggil fungsi menurut namanya. Diisi sebelum ruangan dibuat
## bersamaan, karena memuat berkas di tengah kerja bersama bisa saling menunggu.
static var _diri: GDScript = null
## Perabot pengisi ruangan ada di perabot_isi.gd dan perabot_babak.gd: nama -> berkasnya.
static var _nama_isi: Dictionary = {}


static func siapkan() -> void:
	_diri = load("res://versi/3d-kota-bedah/scripts/view/dunia/perabot.gd")
	for berkas: String in ["perabot_isi", "perabot_babak"]:
		var isi: GDScript = load("res://versi/3d-kota-bedah/scripts/view/dunia/%s.gd" % berkas)
		for m: Dictionary in isi.get_script_method_list():
			_nama_isi[m["name"]] = isi


static func buat(k: Tukang, isi: Array, y: float) -> void:
	var p: Vector2 = isi[1]
	k.di(Vector3(p.x, y, p.y), float(isi[2]))
	(_nama_isi.get(str(isi[0]), _diri) as GDScript).call(str(isi[0]), k, isi[3], p.x * 1.37 + p.y * 3.11 + y)


# --- Barang kecil ---------------------------------------------------------------------------

## Toples berisi potongan badan. Gambarnya menempel di sisi depan.
static func toples(k: Tukang, p: Vector3, r: float, h: float, benih: float) -> void:
	var w: Color = CAIRAN[int(Tukang.acak(benih) * 4.0) % 4]
	k.cat(Adonan.Sel.KACA, w, 3.0)
	k.bubut(p, [[0.0, r * 0.92, 0.6], [h * 0.08, r, 0.85], [h * 0.78, r, 1.0], [h * 0.92, r * 0.7, 1.1]], 6)
	k.cat(P, Color(0.36, 0.25, 0.18, 0) if Tukang.acak(benih * 1.7) < 0.5 else Color(0.62, 0.56, 0.42, 0))
	k.bubut(p, [[h * 0.9, r * 0.82], [h * 1.04, r * 0.76]], 6)
	if r > 0.055:
		var q: int = int(Tukang.acak(benih * 3.3) * 4.0) % 4
		k.gambar(p + Vector3(0, h * 0.44, r * 0.9), Vector3(r * 0.62, 0, 0), Vector3(0, h * 0.27, 0), Tukang.ORGAN, Rect2(0.5 * float(q % 2) + 0.02, 0.5 * float(q / 2) + 0.02, 0.46, 0.46), Color(1.05, 1.1, 1.0, 0.45))


static func botol(k: Tukang, p: Vector3, r: float, h: float, benih: float) -> void:
	k.cat(Adonan.Sel.KACA, [Color(0.3, 0.5, 0.3, 0.25), Color(0.5, 0.32, 0.14, 0.2), Color(0.35, 0.45, 0.6, 0.2)][int(Tukang.acak(benih) * 3.0) % 3], 4.0)
	k.bubut(p, [[0.0, r], [h * 0.55, r], [h * 0.72, r * 0.36], [h, r * 0.34]], 5)


static func buku(k: Tukang, p: Vector3, panjang: float, tinggi: float, benih: float) -> void:
	var s: float = -panjang * 0.5
	var i: int = 0
	while s < panjang * 0.5 - 0.03:
		var f: float = benih + float(i) * 1.9
		var tebal: float = 0.035 + 0.05 * Tukang.acak(f)
		var h: float = tinggi * (0.68 + 0.3 * Tukang.acak(f * 2.1))
		i += 1
		if Tukang.acak(f * 5.1) < 0.1:
			s += tebal + 0.05
			continue
		k.cat(P, [Color(0.34, 0.1, 0.09, 0), Color(0.24, 0.16, 0.1, 0), Color(0.12, 0.2, 0.18, 0), Color(0.4, 0.32, 0.2, 0), Color(0.13, 0.13, 0.2, 0)][int(Tukang.acak(f * 3.3) * 5.0) % 5])
		k.blok(p + Vector3(s + tebal * 0.5, h * 0.5, 0), Vector3(tebal * 0.92, h, 0.2), Basis(Vector3.BACK, (Tukang.acak(f * 7.7) - 0.5) * 0.12))
		k.cat(P, Color(0.75, 0.56, 0.25, 0.05))
		if i % 2:
			k.blok(p + Vector3(s + tebal * 0.5, h * 0.72, 0.1), Vector3(tebal * 0.94, 0.016, 0.012))
		s += tebal


static func tengkorak(k: Tukang, p: Vector3, yaw: float, besar: float = 1.0, miring: float = 0.0) -> void:
	k.tempel("tengkorak", Tukang.letak(p, yaw, 0.0, miring, besar))


## Buku terbuka atau lembar bergambar, rebah. terang: di bawah 1 untuk kertas lusuh.
static func lembar(k: Tukang, p: Vector3, putar: float, u: Vector2, sel: int, petak: Rect2, terang: float = 1.0) -> void:
	var b: Basis = Basis(Vector3.UP, putar)
	k.gambar(p, b * Vector3(u.x * 0.5, 0, 0), b * Vector3(0, 0, -u.y * 0.5), sel, petak, Color(1.05 * terang, 1.02 * terang, 0.95 * terang, 0.04 * terang))


static func pisau(k: Tukang, p: Vector3, putar: float, panjang: float) -> void:
	var b: Basis = Basis(Vector3.UP, putar)
	k.cat(P, Tukang.BAJA)
	k.pelat([p, p + b * Vector3(panjang * 0.8, 0, 0), p + b * Vector3(panjang, 0, 0.02), p + b * Vector3(0, 0, 0.035)], Vector3(0, 0.008, 0))
	k.cat(P, Color(0.2, 0.12, 0.08, 0))
	k.blok(p + b * Vector3(-0.07, 0, 0.017), Vector3(0.14, 0.024, 0.034), b)


static func gergaji(k: Tukang, p: Vector3, putar: float) -> void:
	var b: Basis = Basis(Vector3.UP, putar)
	k.cat(P, Tukang.BAJA)
	k.pelat([p + b * Vector3(-0.32, 0, -0.03), p + b * Vector3(0.2, 0, -0.06), p + b * Vector3(0.2, 0, 0.05), p + b * Vector3(-0.32, 0, 0.02)], Vector3(0, 0.008, 0))
	k.cat(P, Color(0.3, 0.17, 0.1, 0))
	k.blok(p + b * Vector3(0.28, 0.01, 0), Vector3(0.16, 0.03, 0.04), b)
	k.blok(p + b * Vector3(0.35, 0.01, 0), Vector3(0.04, 0.03, 0.15), b)


static func _kaki_empat(k: Tukang, u: Vector3, tebal: float) -> void:
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		k.blok(Vector3(s.x * (u.x * 0.5 - tebal * 0.8), u.y * 0.5, s.y * (u.z * 0.5 - tebal * 0.8)), Vector3(tebal, u.y, tebal), Basis.IDENTITY, 1.12)


static func _meja(k: Tukang, u: Vector3, w: Color = Tukang.KAYU) -> void:
	k.cat(KAYU, w)
	k.blok(Vector3(0, u.y - 0.035, 0), Vector3(u.x, 0.07, u.z))
	k.cat(KAYU, Tukang.kali(w, 0.8))
	k.blok(Vector3(0, u.y - 0.13, 0), Vector3(u.x * 0.92, 0.12, u.z * 0.88))
	_kaki_empat(k, Vector3(u.x * 0.96, u.y - 0.07, u.z * 0.94), 0.1)
	k.blok(Vector3(0, 0.16, 0), Vector3(u.x * 0.86, 0.06, 0.07))


# --- Bawah tanah ------------------------------------------------------------------------------

static func pilar(k: Tukang, u: Vector3, _f: float) -> void:
	k.x = k.bangunan
	k.cat(Tukang.PAHAT, Color(1.15, 1.12, 1.05, 0), 0.9)
	var r: float = u.x * 0.54
	k.bubut(Vector3.ZERO, [[0.0, r * 1.28, 0.6], [0.3, r * 1.28, 0.9], [0.36, r * 1.08], [0.44, r], [1.2, r * 0.97], [2.2, r * 0.95], [2.75, r * 0.95], [2.82, r * 1.14, 1.1], [2.98, r * 1.14, 0.9], [3.16, r * 1.36, 0.8], [u.y, r * 1.36, 0.6]], 8, PI / 8.0)
	k.x = k.benda


## Meja batu dengan saluran darah dan mayat di atasnya.
static func meja_mayat(k: Tukang, u: Vector3, f: float) -> void:
	_batu_mayat(k, u, f)
	var dikafani: bool = Tukang.acak(f * 2.9) < 0.4
	if dikafani:
		k.tempel("terbungkus", Tukang.letak(Vector3(0, u.y, 0.02), PI if Tukang.acak(f) < 0.5 else 0.0))
	else:
		k.tempel("mayat", Tukang.letak(Vector3(0, u.y + 0.1, 0.86), PI, PI * 0.5), Color(0.92, 0.98, 0.94))
		k.cat(Tukang.KASA, LINEN)
		k.pelat([Vector3(-0.4, u.y + 0.03, 0.14), Vector3(0.42, u.y + 0.03, 0.2), Vector3(0.45, u.y - 0.32, 0.5), Vector3(-0.42, u.y - 0.12, 0.44)], Vector3(0, 0.02, 0.01))
		k.pelat([Vector3(-0.3, u.y + 0.25, 0.16), Vector3(0.3, u.y + 0.25, 0.2), Vector3(0.4, u.y + 0.03, 0.62), Vector3(-0.4, u.y + 0.03, 0.6)], Vector3(0, 0.03, 0.01))


static func _batu_mayat(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(Tukang.LEMPENG, Color(1.1, 1.12, 1.08, 0), 0.8)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(0, (u.y - 0.14) * 0.5, s * u.z * 0.33), Vector3(u.x * 0.7, u.y - 0.14, 0.3), Basis.IDENTITY, 0.86)
	k.blok(Vector3(0, u.y - 0.1, 0), Vector3(u.x, 0.17, u.z), Basis.IDENTITY, 0.96)
	k.cat(P, Color(0.2, 0.02, 0.025, 0.05))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * u.x * 0.39, u.y - 0.008, 0), Vector3(0.05, 0.02, u.z * 0.88))
	k.pelat([Vector3(-0.05, u.y - 0.01, u.z * 0.5 + 0.004), Vector3(0.05, u.y - 0.01, u.z * 0.5 + 0.004), Vector3(0.02, 0.32, u.z * 0.5 + 0.01), Vector3(-0.01, 0.3, u.z * 0.5 + 0.01)], Vector3(0, 0, 0.01))
	k.cat(KAYU, Tukang.KAYU_TUA)
	k.bubut(Vector3(0, 0, u.z * 0.5 + 0.2), [[0.0, 0.13], [0.24, 0.17], [0.25, 0.14, 0.4]], 7)


## Tempat pemain terbangun: kafannya sudah tersingkap.
static func meja_kosong(k: Tukang, u: Vector3, f: float) -> void:
	_batu_mayat(k, u, f)
	k.cat(Tukang.KASA, LINEN)
	k.pelat([Vector3(-0.42, u.y + 0.01, -0.7), Vector3(0.3, u.y + 0.02, -0.8), Vector3(0.4, u.y + 0.02, 0.7), Vector3(-0.4, u.y + 0.01, 0.82)], Vector3(0, 0.03, 0))
	k.pelat([Vector3(0.3, u.y + 0.03, -0.6), Vector3(0.5, u.y - 0.02, -0.4), Vector3(0.62, 0.1, 0.3), Vector3(0.52, 0.02, 0.9), Vector3(0.36, u.y + 0.02, 0.8)], Vector3(0.03, 0.01, 0))
	k.cat(P, Tukang.TALI)
	for z: float in [-0.5, 0.35]:
		k.blok(Vector3(0.1, u.y + 0.04, z), Vector3(0.9, 0.02, 0.05), Basis(Vector3.UP, 0.3 * z))


## Mayat ditumpuk seperti kayu bakar.
static func tumpuk(k: Tukang, u: Vector3, f: float) -> void:
	var baris: int = maxi(1, roundi(u.y / 0.32))
	for j: int in baris:
		var n: int = maxi(2, int(u.x / 0.5) - j)
		for i: int in n:
			var g: float = f + float(i) * 3.1 + float(j) * 7.7
			var p: Vector3 = Vector3((float(i) - float(n - 1) * 0.5) * 0.52 + (Tukang.acak(g) - 0.5) * 0.12, float(j) * 0.26, (Tukang.acak(g * 1.3) - 0.5) * maxf(0.1, u.z - 1.7))
			var yaw: float = (0.0 if Tukang.acak(g * 1.9) < 0.6 else PI) + (Tukang.acak(g * 2.3) - 0.5) * 0.5
			if Tukang.acak(g * 4.1) < 0.26:
				k.tempel("mayat", Tukang.letak(p + Basis(Vector3.UP, yaw) * Vector3(0, 0.12, 0.88), yaw + PI, PI * 0.5, 0.0), Color(0.8, 0.9, 0.88))
			else:
				k.tempel("terbungkus", Tukang.letak(p, yaw, 0.0, (Tukang.acak(g * 3.7) - 0.5) * 0.2), Tukang.kali(LINEN, 0.95 + 0.25 * Tukang.acak(g * 5.3)))


static func peti_mati(k: Tukang, u: Vector3, f: float) -> void:
	k.tempel("peti_badan", Tukang.letak(Vector3.ZERO, 0.0, 0.0, 0.0, u.z / 2.0))
	if Tukang.acak(f * 1.7) < 0.5:
		k.tempel("peti_tutup", Tukang.letak(Vector3(0.2, 0.39, 0.1), 0.22, 0.0, -0.08, u.z / 2.0))
	else:
		k.tempel("kerangka_tidur", Tukang.letak(Vector3(0, 0.14, 0.86), PI, PI * 0.5, 0.0, 0.98), Color(0.8, 0.78, 0.7))
		k.tempel("peti_tutup", Tukang.letak(Vector3(0.52, 0.02, 0.0), 0.05, 0.0, 1.2, u.z / 2.0))


static func tong(k: Tukang, u: Vector3, f: float) -> void:
	var r: float = u.x * 0.5
	k.cat(Tukang.PETI, Tukang.KAYU, 1.6)
	k.bubut(Vector3.ZERO, [[0.0, r * 0.82, 0.6], [u.y * 0.25, r * 0.97], [u.y * 0.5, r, 1.05], [u.y * 0.75, r * 0.97], [u.y, r * 0.84, 1.1], [u.y - 0.04, r * 0.74, 0.5]], 9)
	k.cat(P, Tukang.BESI)
	for h: float in [0.14, 0.34, 0.68, 0.88]:
		var q: float = r * (0.86 + 0.16 * sin(h * PI))
		k.bubut(Vector3(0, u.y * h - 0.03, 0), [[0.0, q], [0.06, q]], 9)
	if Tukang.acak(f * 2.1) < 0.6:
		k.cat(Adonan.Sel.KACA, Color(0.4, 0.62, 0.3, 0.3), 2.0)
		k.bubut(Vector3(0, u.y - 0.05, 0), [[0.0, r * 0.7], [0.012, r * 0.7]], 9)
		k.cat(Adonan.Sel.KULIT, Color(0.86, 0.9, 0.84, 0), 4.0)
		for i: int in 2:
			var s: float = Tukang.acak(f + float(i)) * TAU
			var p: Vector3 = Vector3(cos(s) * r * 0.35, u.y - 0.1, sin(s) * r * 0.35)
			k.batang(p, p + Vector3(cos(s) * 0.12, 0.3, sin(s) * 0.12), 0.042, 5, 0.03)
			k.blok(p + Vector3(cos(s) * 0.14, 0.36, sin(s) * 0.14), Vector3(0.09, 0.13, 0.04), Basis(Vector3.UP, -s), 0.7)
	else:
		k.cat(KAYU, Tukang.KAYU_TUA)
		k.bubut(Vector3(0, u.y - 0.02, 0), [[0.0, r * 0.8], [0.05, r * 0.8]], 9)


static func rak_bahan(k: Tukang, u: Vector3, f: float) -> void:
	_rak(k, u, 4)
	for j: int in 4:
		var y0: float = 0.12 + float(j) * (u.y - 0.2) / 4.0
		var s: float = -u.x * 0.5 + 0.2
		var i: int = 0
		while s < u.x * 0.5 - 0.16:
			var g: float = f + float(j) * 13.0 + float(i) * 1.7
			i += 1
			match int(Tukang.acak(g) * 7.0):
				0:
					tengkorak(k, Vector3(s, y0, 0.03), (Tukang.acak(g * 3.0) - 0.5) * 0.9, 1.05)
					s += 0.24
				1:
					botol(k, Vector3(s - 0.04, y0, 0.06), 0.045, 0.24, g)
					botol(k, Vector3(s + 0.06, y0, -0.02), 0.05, 0.3, g * 2.0)
					s += 0.22
				2:
					k.cat(TULANG, Color.WHITE, 4.0)
					for m: int in 4:
						k.x.tulang(k.t * Vector3(s - 0.06 + 0.02 * float(m % 2), y0 + 0.03 + 0.045 * float(m), -0.14), k.t * Vector3(s + 0.05, y0 + 0.03 + 0.045 * float(m), 0.18), 0.016)
					s += 0.24
				3:
					k.cat(Tukang.KASA, LINEN, 2.0)
					for m: int in 3:
						k.x.batang(k.t * Vector3(s, y0 + 0.05 + 0.09 * float(m), -0.16), k.t * Vector3(s, y0 + 0.05 + 0.09 * float(m), 0.17), [[0.0, 0.05], [1.0, 0.05]], 6)
					s += 0.22
				_:
					var r: float = 0.07 + 0.045 * Tukang.acak(g * 7.0)
					toples(k, Vector3(s, y0, 0.05), r, 0.2 + 0.18 * Tukang.acak(g * 9.0), g)
					s += r * 2.0 + 0.06


static func _rak(k: Tukang, u: Vector3, papan: int, w: Color = Tukang.KAYU) -> void:
	k.cat(KAYU, w)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * (u.x * 0.5 - 0.04), u.y * 0.5, 0), Vector3(0.08, u.y, u.z))
	k.blok(Vector3(0, u.y - 0.03, 0.0), Vector3(u.x + 0.08, 0.09, u.z + 0.06))
	k.cat(PANEL, Tukang.kali(w, 0.55))
	k.blok(Vector3(0, u.y * 0.5, -u.z * 0.5 + 0.03), Vector3(u.x - 0.1, u.y, 0.04))
	k.cat(KAYU, Tukang.kali(w, 1.1))
	for j: int in papan:
		k.blok(Vector3(0, 0.09 + float(j) * (u.y - 0.2) / float(papan), 0), Vector3(u.x - 0.12, 0.05, u.z - 0.04))


static func peti_kayu(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(Tukang.PETI, Tukang.KAYU, 1.3)
	k.blok(Vector3(0, u.y * 0.5, 0), u)
	k.cat(KAYU, Tukang.KAYU_TUA)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * u.x * 0.42, u.y * 0.5, 0), Vector3(0.1, u.y + 0.03, u.z + 0.05))
		k.blok(Vector3(0, u.y * 0.5 + s * u.y * 0.4, u.z * 0.5), Vector3(u.x, 0.09, 0.05))
	k.gambar(Vector3(0, u.y * 0.5, u.z * 0.5 + 0.03), Vector3(0.2, 0, 0), Vector3(0, 0.12, 0), Adonan.Sel.LABEL)
	if Tukang.acak(f) < 0.7:
		tengkorak(k, Vector3(0.16, u.y, 0.05), 0.4, 1.1)
		k.lilin(Vector3(-0.2, u.y, 0.1), 0.14)


static func karung(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(Adonan.Sel.KAIN, Color(0.7, 0.6, 0.44, 0), 1.6)
	for i: int in 3:
		var p: Vector3 = [Vector3(-0.28, 0, 0.1), Vector3(0.3, 0, -0.05), Vector3(0.02, 0.34, 0.0)][i]
		k.bubut(p, [[0.0, 0.24, 0.6], [0.12, 0.31], [0.3, 0.28], [0.42, 0.1, 0.8], [0.5, 0.14]], 7, Tukang.acak(f + float(i)) * 3.0)


static func _roda(k: Tukang, p: Vector3, besar: float) -> void:
	k.tempel("roda", Tukang.letak(p, 0.0, 0.0, 0.0, besar))


static func gerobak_kosong(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(KAYU, Tukang.KAYU)
	k.blok(Vector3(0, 0.62, 0), Vector3(u.x * 0.74, 0.08, u.z * 0.86))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * u.x * 0.36, 0.76, 0), Vector3(0.05, 0.2, u.z * 0.86))
		k.batang(Vector3(s * u.x * 0.3, 0.6, u.z * 0.42), Vector3(s * u.x * 0.26, 0.5, u.z * 0.42 + 0.7), 0.035, 5)
		_roda(k, Vector3(s * u.x * 0.44, 0.55, -0.1), 1.0)
		k.batang(Vector3(s * u.x * 0.3, 0.6, u.z * 0.36), Vector3(s * u.x * 0.3, 0.0, u.z * 0.4), 0.035, 4)


static func gerobak(k: Tukang, u: Vector3, f: float) -> void:
	gerobak_kosong(k, u, f)
	k.tempel("terbungkus", Tukang.letak(Vector3(-0.2, 0.66, 0.05), 0.05))
	if Tukang.acak(f) < 0.5:
		k.tempel("mayat", Tukang.letak(Vector3(0.18, 0.86, 0.86), PI + 0.12, PI * 0.5), Color(0.85, 0.92, 0.9))
	else:
		k.tempel("terbungkus", Tukang.letak(Vector3(0.2, 0.67, 0.0), PI + 0.1, 0.0, 0.1), Color(0.86, 0.84, 0.8))
		k.tempel("terbungkus", Tukang.letak(Vector3(0.02, 0.88, 0.1), 0.24, 0.0, -0.12), Color(0.96, 0.94, 0.9))


static func gerobak_mayat(k: Tukang, u: Vector3, f: float) -> void:
	gerobak(k, u, f)
	# Lentera penariknya masih menyala di tiang gerobak.
	k.cat(KAYU, Tukang.KAYU_TUA)
	k.batang(Vector3(u.x * 0.36, 0.6, -u.z * 0.4), Vector3(u.x * 0.4, 2.1, -u.z * 0.44), 0.03, 5)
	k.batang(Vector3(u.x * 0.4, 2.06, -u.z * 0.44), Vector3(u.x * 0.4 - 0.34, 2.12, -u.z * 0.44), 0.02, 4)
	k.lentera(Vector3(u.x * 0.4 - 0.32, 1.62, -u.z * 0.44), 0.18, 3.0, 9.0)
	k.cat(P, Tukang.SALJU)
	k.blok(Vector3(0, 0.88, -u.z * 0.38), Vector3(u.x * 0.6, 0.06, 0.34), Basis.IDENTITY, 0.7)


## Alas pajangan Juru Bendera.
static func alas_bendera(k: Tukang, _u: Vector3, _f: float) -> void:
	k.cat(P, Tukang.BESI)
	k.batang(Vector3(0, 0, 0.22), Vector3(0, 0.02, 0.22), 0.5, 8)


# --- Lobi ---------------------------------------------------------------------------------------

static func meja_jaga(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(Tukang.PANEL_HIJAU, Color(1.1, 1.1, 1.05, 0), 0.9)
	k.blok(Vector3(0, u.y * 0.47, 0), Vector3(u.x, u.y * 0.94, u.z))
	k.cat(KAYU, Tukang.KAYU)
	k.blok(Vector3(0, u.y, 0.03), Vector3(u.x + 0.16, 0.08, u.z + 0.16))
	k.blok(Vector3(0, 0.06, 0.02), Vector3(u.x + 0.08, 0.12, u.z + 0.08))
	lembar(k, Vector3(-0.2, u.y + 0.05, 0.02), 0.15, Vector2(0.62, 0.44), Tukang.PLAKAT, Rect2(0, 0.5, 0.5, 0.5))
	k.cat(P, Tukang.KUNINGAN)
	k.bubut(Vector3(0.5, u.y + 0.04, 0.12), [[0.0, 0.1], [0.03, 0.09], [0.09, 0.05], [0.12, 0.015]], 7)
	k.gerombol(Vector3(0.86, u.y + 0.04, -0.12), 3, 1.9, 6.0)
	tengkorak(k, Vector3(-0.82, u.y + 0.04, 0.0), 0.3)
	botol(k, Vector3(0.2, u.y + 0.04, -0.2), 0.04, 0.14, f)


static func bangku(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(KAYU, Tukang.KAYU)
	k.blok(Vector3(0, u.y - 0.035, 0), Vector3(u.x, 0.07, u.z))
	k.cat(KAYU, Tukang.KAYU_TUA)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * u.x * 0.4, u.y * 0.46, 0), Vector3(0.09, u.y * 0.92, u.z * 0.8), Basis.IDENTITY, 0.8)
	k.blok(Vector3(0, u.y * 0.45, 0), Vector3(u.x * 0.8, 0.06, 0.06))


## Patung pendiri sekolah: ahli bedah bertudung memegang tengkorak.
static func patung(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(Tukang.PAHAT, Color(1.2, 1.16, 1.05, 0), 1.1)
	k.blok(Vector3(0, 0.36, 0), Vector3(u.x, 0.72, u.z), Basis.IDENTITY, 0.88)
	k.blok(Vector3(0, 0.78, 0), Vector3(u.x * 1.02, 0.12, u.z * 1.02))
	k.gambar(Vector3(0, 0.42, u.z * 0.48), Vector3(0.24, 0, 0), Vector3(0, 0.12, 0), Tukang.PLAKAT, Rect2(0, 0, 0.5, 0.25), Color(1, 1, 1, 0.1))
	k.cat(Tukang.PAHAT, Color(1.3, 1.28, 1.2, 0), 1.6)
	k.bubut(Vector3(0, 0.84, 0), [[0.0, 0.34, 0.6], [0.5, 0.25, 0.9], [0.95, 0.2], [1.25, 0.27, 1.1], [1.4, 0.2], [1.46, 0.08]], 7)
	k.bubut(Vector3(0, 2.26, 0.03), [[-0.08, 0.09, 0.8], [0.06, 0.13], [0.22, 0.12, 1.1], [0.36, 0.03]], 6)
	k.cat(P, Color(0.05, 0.05, 0.06, 0))
	k.pelat([Vector3(-0.07, 2.24, 0.145), Vector3(0.07, 2.24, 0.145), Vector3(0.06, 2.42, 0.125), Vector3(-0.06, 2.42, 0.125)], Vector3(0, 0, 0.01))
	k.cat(Tukang.PAHAT, Color(1.3, 1.28, 1.2, 0), 1.6)
	for s: float in [-1.0, 1.0]:
		k.batang(Vector3(s * 0.26, 2.05, 0), Vector3(s * 0.3, 1.72, 0.16), 0.075, 5)
		k.batang(Vector3(s * 0.3, 1.72, 0.16), Vector3(s * 0.08, 1.74, 0.36), 0.065, 5, 0.045)
	tengkorak(k, Vector3(0, 1.74, 0.36), 0.0, 1.05)


# --- Ruang belajar dan ruang kuliah --------------------------------------------------------------

static func rak_buku(k: Tukang, u: Vector3, f: float) -> void:
	_rak(k, u, 5, Color(0.95, 0.8, 0.7, 0))
	for j: int in 5:
		var y0: float = 0.115 + float(j) * (u.y - 0.2) / 5.0
		if Tukang.acak(f + float(j) * 2.3) < 0.24:
			tengkorak(k, Vector3(-0.8, y0, 0.05), 0.2, 1.0)
			toples(k, Vector3(-0.45, y0, 0.04), 0.1, 0.32, f + float(j))
			buku(k, Vector3(0.45, y0, 0.03), 1.4, 0.38, f + float(j) * 5.0)
		else:
			buku(k, Vector3(0, y0, 0.03), u.x - 0.24, 0.38, f + float(j) * 7.0)


static func meja_tulis(k: Tukang, u: Vector3, f: float) -> void:
	_meja(k, Vector3(u.x, 0.8, u.z), Color(0.95, 0.8, 0.7, 0))
	# Papan miring tempat buku dibaca.
	k.cat(KAYU, Tukang.KAYU)
	var b: Basis = Basis(Vector3.RIGHT, -0.5)
	k.blok(Vector3(0, 0.98, 0.06), Vector3(u.x * 0.7, 0.05, 0.62), b)
	k.blok(Vector3(0, 0.86, -0.24), Vector3(u.x * 0.7, 0.05, 0.05))
	k.gambar(Vector3(0, 1.015, 0.05), Vector3(-0.32, 0, 0), b * Vector3(0, 0, 0.23), [Tukang.KERTAS, Tukang.LEMBAR, Tukang.JIMAT][int(Tukang.acak(f) * 3.0)], Rect2(0, 0, 0.5, 0.5), Color(1.1, 1.05, 0.95, 0.05))
	k.gerombol(Vector3(u.x * 0.42, 0.8, 0.1), 2, 1.3, 4.4)
	# Bangku tanpa sandaran di depannya.
	k.cat(KAYU, Tukang.KAYU_TUA)
	k.bubut(Vector3(-0.2, 0, -0.85), [[0.44, 0.2], [0.5, 0.2]], 7)
	for i: int in 3:
		var s: float = TAU * float(i) / 3.0
		k.batang(Vector3(-0.2 + cos(s) * 0.12, 0.45, -0.85 + sin(s) * 0.12), Vector3(-0.2 + cos(s) * 0.2, 0, -0.85 + sin(s) * 0.2), 0.024, 4)


static func mimbar(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(PANEL, Tukang.KAYU, 1.0)
	k.blok(Vector3(0, 0.55, 0), Vector3(u.x * 0.8, 1.1, u.z * 0.7), Basis.IDENTITY, 1.1)
	k.cat(KAYU, Tukang.KAYU)
	k.blok(Vector3(0, 0.05, 0), Vector3(u.x, 0.1, u.z))
	k.blok(Vector3(0, u.y - 0.13, 0), Vector3(u.x, 0.07, u.z), Basis(Vector3.RIGHT, -0.24))
	k.gambar(Vector3(0, u.y - 0.08, 0), Vector3(-0.36, 0, 0), Basis(Vector3.RIGHT, -0.24) * Vector3(0, 0, 0.26), Tukang.JIMAT, Rect2(0, 0, 0.5, 0.5), Color(1.1, 1.05, 0.95, 0.06))
	tengkorak(k, Vector3(0.44, u.y - 0.08, -0.2), 0.0)
	k.lilin(Vector3(-0.46, u.y - 0.1, -0.2), 0.2)


static func meja_guru(k: Tukang, u: Vector3, f: float) -> void:
	_meja(k, u, Color(0.9, 0.72, 0.6, 0))
	lembar(k, Vector3(-0.1, u.y + 0.012, 0.05), PI + 0.2, Vector2(0.6, 0.42), Tukang.KERTAS, Rect2(0, 0, 0.5, 0.5))
	lembar(k, Vector3(0.5, u.y + 0.008, 0.1), PI - 0.4, Vector2(0.34, 0.44), Tukang.LEMBAR, Rect2(0.5, 0, 0.5, 0.5))
	toples(k, Vector3(-0.72, u.y, -0.12), 0.12, 0.36, f)
	pisau(k, Vector3(-0.5, u.y + 0.01, 0.3), 0.3, 0.26)
	gergaji(k, Vector3(0.2, u.y + 0.01, -0.28), 0.1)
	k.gerombol(Vector3(0.82, u.y, -0.2), 3, 1.8, 6.0)


static func bangku_kuliah(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(KAYU, Tukang.KAYU)
	k.blok(Vector3(0, u.y - 0.03, -u.z * 0.3), Vector3(u.x, 0.06, 0.36), Basis(Vector3.RIGHT, 0.12))
	k.cat(PANEL, Tukang.KAYU, 1.0)
	k.blok(Vector3(0, u.y * 0.46, -u.z * 0.44), Vector3(u.x, u.y * 0.86, 0.05))
	k.cat(KAYU, Tukang.KAYU_TUA)
	k.blok(Vector3(0, 0.44, u.z * 0.26), Vector3(u.x, 0.06, 0.34))
	for s: float in [-1.0, 0.0, 1.0]:
		k.blok(Vector3(s * u.x * 0.47, u.y * 0.44, 0), Vector3(0.07, u.y * 0.88, u.z * 0.9))
	for i: int in 3:
		var g: float = f + float(i) * 3.3
		if Tukang.acak(g) < 0.6:
			lembar(k, Vector3((float(i) - 1.0) * u.x * 0.3, u.y + 0.04, -u.z * 0.3), PI + (Tukang.acak(g * 2.0) - 0.5), Vector2(0.4, 0.28), Tukang.KERTAS, Rect2(0.5 * float(i % 2), 0.0, 0.5, 0.5))


static func kerangka(k: Tukang, _u: Vector3, _f: float) -> void:
	k.cat(KAYU, Tukang.KAYU_TUA)
	k.bubut(Vector3.ZERO, [[0.0, 0.34], [0.1, 0.32], [0.12, 0.1]], 8)
	k.cat(P, Tukang.BESI)
	k.batang(Vector3(0, 0.1, -0.13), Vector3(0, 1.7, -0.13), 0.018, 5)
	k.tempel("kerangka", Tukang.letak(Vector3(0, 0.12, 0), PI), Color(0.96, 0.9, 0.78))


# --- Laboratorium ------------------------------------------------------------------------------------

static func meja_lab(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(Tukang.UBIN, Color(1.5, 1.6, 1.5, 0), 1.4)
	k.blok(Vector3(0, u.y - 0.05, 0), Vector3(u.x, 0.1, u.z))
	k.cat(KAYU, Tukang.KAYU_TUA)
	_kaki_empat(k, Vector3(u.x * 0.96, u.y - 0.1, u.z * 0.94), 0.11)
	k.blok(Vector3(0, 0.34, 0), Vector3(u.x * 0.9, 0.05, u.z * 0.8))
	for i: int in 5:
		var g: float = f + float(i) * 2.7
		toples(k, Vector3(-u.x * 0.42 + float(i) * 0.24, u.y, -0.28), 0.08 + 0.03 * Tukang.acak(g), 0.22 + 0.16 * Tukang.acak(g * 3.0), g)
	# Alat suling: labu di atas api kecil dan pipa ke botol penampung.
	k.cat(P, Tukang.BESI)
	k.bubut(Vector3(0.5, u.y, -0.1), [[0.0, 0.12], [0.04, 0.11], [0.05, 0.03]], 6)
	k.batang(Vector3(0.62, u.y, -0.18), Vector3(0.62, u.y + 0.62, -0.18), 0.012, 4)
	k.nyala(Vector3(0.5, u.y + 0.05, -0.1), 0.13)
	k.cat(Adonan.Sel.KACA, Color(1.0, 0.5, 0.36, 0.55), 3.0)
	k.bubut(Vector3(0.5, u.y + 0.2, -0.1), [[0.0, 0.05], [0.05, 0.12], [0.14, 0.12], [0.22, 0.04], [0.34, 0.035]], 7)
	k.batang(Vector3(0.5, u.y + 0.53, -0.1), Vector3(0.95, u.y + 0.3, 0.02), 0.02, 4)
	k.cat(Adonan.Sel.KACA, Color(0.7, 1.0, 0.5, 0.5), 3.0)
	k.bubut(Vector3(0.96, u.y, 0.03), [[0.0, 0.1], [0.16, 0.09], [0.24, 0.035], [0.32, 0.035]], 6)
	# Lengan yang sedang dipelajari.
	k.cat(Adonan.Sel.KULIT, Color(0.95, 0.98, 0.92, 0), 3.0)
	k.batang(Vector3(-0.8, u.y + 0.05, 0.24), Vector3(-0.42, u.y + 0.05, 0.18), 0.05, 6)
	k.batang(Vector3(-0.42, u.y + 0.05, 0.18), Vector3(-0.08, u.y + 0.045, 0.25), 0.045, 6, 0.03)
	k.blok(Vector3(0.02, u.y + 0.035, 0.27), Vector3(0.14, 0.035, 0.09), Basis(Vector3.UP, -0.2))
	k.cat(DAGING, Color.WHITE, 6.0)
	k.batang(Vector3(-0.86, u.y + 0.05, 0.25), Vector3(-0.8, u.y + 0.05, 0.24), 0.052, 6)
	pisau(k, Vector3(0.2, u.y + 0.01, 0.3), -0.2, 0.22)
	gergaji(k, Vector3(-0.2, u.y + 0.01, 0.02), 0.2)
	k.terangi(Vector3(0.2, u.y + 0.5, 0.0), Color(1.0, 0.8, 0.5), 1.4, 4.6, 0.8, 0.6)


## Bejana kaca setinggi orang. Yang di dalamnya masih punya muka.
static func bejana(k: Tukang, u: Vector3, f: float) -> void:
	var r: float = u.x * 0.46
	k.cat(P, Tukang.KUNINGAN)
	k.bubut(Vector3.ZERO, [[0.0, r * 1.16, 0.5], [0.16, r * 1.16], [0.24, r * 1.02], [0.34, r * 1.02]], 10)
	k.bubut(Vector3(0, u.y - 0.42, 0), [[0.0, r * 1.02], [0.12, r * 1.06], [0.3, r * 0.62], [0.42, r * 0.2]], 10)
	k.cat(Adonan.Sel.KACA, Color(0.5, 0.95, 0.5, 0.5), 1.4)
	k.bubut(Vector3(0, 0.34, 0), [[0.0, r * 0.98, 0.7], [0.5, r * 0.98, 1.0], [1.2, r * 0.98, 1.0], [u.y - 0.76, r * 0.98, 0.8]], 10)
	k.gambar(Vector3(0, 1.4, r * 0.96), Vector3(0.27, 0, 0), Vector3(0, 0.27, 0), Adonan.Sel.WAJAH if Tukang.acak(f) < 0.5 else 40, Rect2(0, 0, 1, 1), Color(0.6, 1.05, 0.62, 0.55))
	k.gambar(Vector3(0, 0.82, r * 0.97), Vector3(0.24, 0, 0), Vector3(0, 0.3, 0), 44, Rect2(0.1, 0, 0.8, 1), Color(0.55, 0.95, 0.55, 0.42))
	k.cat(P, Tukang.BESI)
	for s: float in [-1.0, 1.0]:
		k.batang(Vector3(s * r * 0.98, 0.3, 0.12), Vector3(s * r * 0.98, u.y - 0.4, 0.12), 0.022, 4)
	k.terangi(Vector3(0, 1.3, 0.9), Color(0.45, 1.0, 0.5), 1.5, 5.5, 0.15, 0.8)
	k.halo.append([k.t * Vector3(0, 1.2, r), -1.2])


static func tungku(k: Tukang, u: Vector3, _f: float) -> void:
	var r: float = u.x * 0.5
	k.cat(Tukang.BATA, Color(1.25, 0.95, 0.8, 0), 1.0)
	k.bubut(Vector3.ZERO, [[0.0, r, 0.6], [u.y * 0.7, r * 0.96], [u.y, r * 0.5], [u.y + 0.5, r * 0.3], [3.98, r * 0.28, 0.6]], 8, PI / 8.0)
	k.cat(P, Tukang.BESI)
	k.blok(Vector3(0, 0.62, r * 0.9), Vector3(0.62, 0.56, 0.08))
	k.cat(P, Color(1.0, 0.44, 0.1, 1.0))
	k.blok(Vector3(0, 0.6, r * 0.93), Vector3(0.42, 0.36, 0.06))
	k.cat(P, Tukang.BESI)
	for i: int in 4:
		k.batang(Vector3(-0.15 + 0.1 * float(i), 0.4, r * 0.98), Vector3(-0.15 + 0.1 * float(i), 0.8, r * 0.98), 0.016, 4)
	k.halo.append([k.t * Vector3(0, 0.6, r + 0.1), 0.9])
	k.terangi(Vector3(0, 0.8, r + 0.5), Color(1.0, 0.5, 0.18), 2.4, 6.0, 1.4, 0.9)


# --- Kakus ---------------------------------------------------------------------------------------------

static func bangku_kakus(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(PANEL, Tukang.KAYU_TUA, 1.0)
	k.blok(Vector3(0, u.y * 0.46, u.z * 0.42), Vector3(u.x, u.y * 0.92, 0.08))
	k.cat(KAYU, Tukang.KAYU)
	k.blok(Vector3(0, u.y - 0.03, 0), Vector3(u.x, 0.07, u.z))
	for i: int in 4:
		var s: float = (float(i) - 1.5) * u.x * 0.24
		k.cat(P, Color(0.05, 0.05, 0.05, 0))
		k.bubut(Vector3(s, u.y + 0.006, 0.02), [[0.0, 0.2], [0.006, 0.2]], 9)
		k.cat(KAYU, Tukang.KAYU_TUA)
		if i > 0:
			k.blok(Vector3(s - u.x * 0.12, 1.05, -0.05), Vector3(0.06, 1.1, u.z * 0.8))
		if Tukang.acak(f + float(i)) < 0.5:
			k.bubut(Vector3(s + 0.3, u.y, 0.2), [[0.0, 0.2], [0.04, 0.19]], 8)
	k.cat(Tukang.KASA, LINEN, 3.0)
	k.pelat([Vector3(1.9, u.y + 0.01, 0.2), Vector3(2.2, u.y + 0.01, 0.1), Vector3(2.3, 0.1, 0.52), Vector3(2.0, 0.2, 0.5)], Vector3(0, 0.02, 0.01))


static func ember(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(Tukang.PETI, Tukang.KAYU, 2.0)
	k.bubut(Vector3.ZERO, [[0.0, u.x * 0.36, 0.6], [u.y * 0.8, u.x * 0.48], [u.y * 0.76, u.x * 0.4, 0.4]], 8)
	k.cat(P, Color(0.26, 0.03, 0.03, 0.1))
	k.bubut(Vector3(0, u.y * 0.68, 0), [[0.0, u.x * 0.42], [0.012, u.x * 0.42]], 8)
	k.cat(P, Tukang.BESI)
	k.bubut(Vector3(0, u.y * 0.56, 0), [[0.0, u.x * 0.47], [0.05, u.x * 0.48]], 8)
	k.batang(Vector3(-u.x * 0.46, u.y * 0.78, 0), Vector3(0, u.y * 1.1, 0.12), 0.012, 3)
	k.batang(Vector3(u.x * 0.46, u.y * 0.78, 0), Vector3(0, u.y * 1.1, 0.12), 0.012, 3)


# --- Aula dan ruang dosen --------------------------------------------------------------------------------

static func panggung_kecil(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(KAYU, Tukang.KAYU)
	k.blok(Vector3(0, u.y * 0.5, 0), u)
	k.cat(P, Color(0.42, 0.05, 0.06, 0))
	k.blok(Vector3(0.2, u.y + 0.006, 0), Vector3(u.x * 0.92, 0.012, 1.7))
	k.cat(P, Tukang.KUNINGAN)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(0.2, u.y + 0.014, s * 0.78), Vector3(u.x * 0.92, 0.01, 0.07))


## Kursi Kepala Ahli Bedah. Sandarannya dari tulang rusuk.
static func kursi_besar(k: Tukang, u: Vector3, f: float) -> void:
	k.t = k.t * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.3, 0))
	k.cat(PANEL, Tukang.KAYU, 1.2)
	k.blok(Vector3(0, 0.24, 0), Vector3(u.x * 0.9, 0.48, u.z * 0.86))
	k.cat(Adonan.Sel.TIRAI, Color(1.1, 1.0, 1.0, 0), 1.4)
	k.blok(Vector3(0, 0.52, 0.04), Vector3(u.x * 0.76, 0.1, u.z * 0.76))
	k.blok(Vector3(0, 1.2, -u.z * 0.36), Vector3(u.x * 0.7, 1.3, 0.1))
	k.cat(KAYU, Tukang.KAYU)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * u.x * 0.42, 1.15, -u.z * 0.38), Vector3(0.12, 2.0, 0.14))
		k.blok(Vector3(s * u.x * 0.42, 0.82, 0.02), Vector3(0.12, 0.08, u.z * 0.8))
		k.blok(Vector3(s * u.x * 0.42, 0.64, u.z * 0.34), Vector3(0.1, 0.36, 0.1))
		tengkorak(k, Vector3(s * u.x * 0.42, 0.86, u.z * 0.36), 0.0, 0.9)
		tengkorak(k, Vector3(s * u.x * 0.42, 2.14, -u.z * 0.38), 0.0, 1.0)
	k.cat(TULANG, Color.WHITE, 3.0)
	for i: int in 7:
		var s: float = (float(i) - 3.0) / 3.0
		k.x.tulang(k.t * Vector3(s * 0.3, 1.8, -u.z * 0.38), k.t * Vector3(s * 0.82, 2.62 - absf(s) * 0.36, -u.z * 0.4), 0.026)
	tengkorak(k, Vector3(0, 1.94, -u.z * 0.28), 0.0, 1.5)
	k.x.batang(k.t * Vector3(0, 0, 0), k.t * Vector3(0, 0.01, 0), [[0.0, 0.01], [1.0, 0.01]], 3)
	if f > 1e9:
		return


static func lilin_tinggi(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(P, Tukang.BESI)
	for i: int in 3:
		var s: float = TAU * float(i) / 3.0
		k.batang(Vector3(0, 0.3, 0), Vector3(cos(s) * 0.26, 0.0, sin(s) * 0.26), 0.022, 4)
	k.batang(Vector3(0, 0.2, 0), Vector3(0, u.y - 0.3, 0), 0.026, 5)
	k.bubut(Vector3(0, u.y - 0.34, 0), [[0.0, 0.04], [0.05, 0.2], [0.08, 0.2]], 7)
	for i: int in 5:
		var s: float = TAU * float(i) / 5.0
		k.lilin(Vector3(cos(s) * 0.13, u.y - 0.26, sin(s) * 0.13), 0.14 + 0.1 * Tukang.acak(float(i) + u.x), 0.024)
	k.lilin(Vector3(0, u.y - 0.26, 0), 0.32, 0.03)
	k.terangi(Vector3(0, u.y + 0.2, 0), Tukang.EMAS, 2.4, 8.0)


static func perapian(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(Tukang.PAHAT, Color(1.15, 1.08, 1.0, 0), 1.0)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * u.x * 0.4, 0.62, 0), Vector3(u.x * 0.18, 1.24, u.z), Basis.IDENTITY, 0.94)
	k.blok(Vector3(0, 1.38, 0.02), Vector3(u.x * 1.04, 0.3, u.z + 0.08))
	k.blok(Vector3(0, 1.56, 0.06), Vector3(u.x * 1.12, 0.08, u.z + 0.2))
	k.cat(Tukang.PLESTER, Color(1.1, 1.02, 0.95, 0), 0.8)
	k.blok(Vector3(0, 2.6, -0.1), Vector3(u.x * 0.9, 2.0, u.z * 0.7), Basis.IDENTITY, 0.6)
	k.cat(P, Color(0.05, 0.035, 0.03, 0))
	k.blok(Vector3(0, 0.62, -u.z * 0.36), Vector3(u.x * 0.64, 1.24, 0.06))
	k.cat(KAYU, Color(0.4, 0.26, 0.2, 0))
	for i: int in 4:
		k.batang(Vector3(-0.4 + 0.1 * float(i % 2), 0.1 + 0.09 * float(i / 2), -0.1 + 0.16 * float(i % 2)), Vector3(0.42, 0.1 + 0.1 * float(i / 2), 0.06 - 0.12 * float(i % 2)), 0.06, 5)
	for i: int in 5:
		k.nyala(Vector3(-0.32 + 0.16 * float(i), 0.2, -0.04 + 0.08 * float(i % 2)), 0.36 + 0.3 * Tukang.acak(float(i) * 3.0))
	k.halo.append([k.t * Vector3(0, 0.5, 0.2), 1.5])
	k.terangi(Vector3(0, 0.7, 0.9), Color(1.0, 0.56, 0.22), 3.2, 8.5, 1.4, 1.0)
	tengkorak(k, Vector3(-0.9, 1.6, 0.1), 0.2, 1.1)
	toples(k, Vector3(0.85, 1.6, 0.05), 0.12, 0.36, 4.0)
	k.gerombol(Vector3(0.3, 1.6, 0.1), 3, 0.0)


static func ranjang(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(KAYU, Tukang.KAYU)
	_kaki_empat(k, Vector3(u.x, 0.5, u.z), 0.1)
	k.blok(Vector3(0, 0.36, 0), Vector3(u.x, 0.12, u.z))
	k.cat(PANEL, Tukang.KAYU, 1.0)
	k.blok(Vector3(0, 0.8, -u.z * 0.48), Vector3(u.x, 0.9, 0.08))
	k.cat(43, Color(1.1, 1.08, 1.0, 0), 0.9)
	k.blok(Vector3(0, 0.54, 0.04), Vector3(u.x * 0.94, 0.26, u.z * 0.92), Basis.IDENTITY, 0.95)
	k.cat(Tukang.KASA, LINEN)
	k.blok(Vector3(0, 0.74, -u.z * 0.34), Vector3(u.x * 0.7, 0.16, 0.36), Basis(Vector3.RIGHT, 0.2), 0.8)
	k.cat(Adonan.Sel.TIRAI, Color(0.9, 0.9, 0.9, 0), 1.0)
	k.pelat([Vector3(-u.x * 0.5, 0.69, 0.0), Vector3(u.x * 0.52, 0.69, 0.3), Vector3(u.x * 0.56, 0.2, 0.7), Vector3(u.x * 0.3, 0.05, 1.2), Vector3(-u.x * 0.4, 0.68, 1.0)], Vector3(0.02, 0.03, 0))


## Kursi kulit yang sandarannya tinggi, dengan selimut yang tertinggal.
static func kursi_baca(k: Tukang, u: Vector3, f: float) -> void:
	var w: Color = Color(0.95, 1.25, 0.85, 0)
	k.cat(29, w, 1.6)
	k.blok(Vector3(0, 0.3, 0.02), Vector3(u.x * 0.94, 0.3, u.z * 0.9))
	k.cat(29, Tukang.kali(w, 1.25), 1.6)
	k.blok(Vector3(0, 0.5, 0.08), Vector3(u.x * 0.64, 0.14, u.z * 0.74), Basis.IDENTITY, 0.94)
	k.blok(Vector3(0, 0.88, -u.z * 0.36), Vector3(u.x * 0.72, 0.86, 0.16), Basis(Vector3.RIGHT, -0.12), 0.9)
	k.cat(29, w, 1.6)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * u.x * 0.41, 0.56, 0.04), Vector3(0.17, 0.3, u.z * 0.84), Basis.IDENTITY, 0.92)
		k.blok(Vector3(s * u.x * 0.4, 0.98, -u.z * 0.28), Vector3(0.1, 0.62, 0.26), Basis(Vector3.RIGHT, -0.12), 0.8)
		k.cat(KAYU, Tukang.KAYU_TUA)
		for z: float in [-1.0, 1.0]:
			k.blok(Vector3(s * u.x * 0.38, 0.08, z * u.z * 0.36), Vector3(0.08, 0.16, 0.08))
		k.cat(29, w, 1.6)
	if Tukang.acak(f) < 0.6:
		k.cat(Tukang.KASA, Color(0.8, 0.76, 0.66, 0), 2.0)
		k.pelat([Vector3(0.24, 0.735, -0.3), Vector3(0.52, 0.735, -0.26), Vector3(0.56, 0.735, 0.3), Vector3(0.26, 0.735, 0.34)], Vector3(0, 0.03, 0))
		k.pelat([Vector3(0.51, 0.74, -0.26), Vector3(0.53, 0.74, 0.3), Vector3(0.62, 0.2, 0.36), Vector3(0.6, 0.12, -0.2)], Vector3(0.03, 0, 0))


## Meja bundar di antara kursi baca: buku terbuka, botol, tengkorak, dan lilin.
static func meja_teh(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(KAYU, Color(0.86, 0.66, 0.54, 0))
	k.bubut(Vector3.ZERO, [[0.0, 0.26, 0.6], [0.05, 0.24], [0.08, 0.06], [u.y - 0.1, 0.05], [u.y - 0.05, 0.2]], 8)
	k.bubut(Vector3(0, u.y - 0.05, 0), [[0.0, u.x * 0.5, 0.8], [0.05, u.x * 0.5, 1.1]], 10)
	lembar(k, Vector3(-0.12, u.y + 0.012, 0.12), 0.4, Vector2(0.34, 0.26), Tukang.KERTAS, Rect2(0, 0, 0.5, 0.5))
	botol(k, Vector3(0.2, u.y, 0.14), 0.05, 0.26, 2.0)
	tengkorak(k, Vector3(0.18, u.y, -0.16), 0.5, 1.0)
	k.gerombol(Vector3(-0.16, u.y, -0.18), 3, 1.5, 5.0)


static func meja_kecil(k: Tukang, u: Vector3, _f: float) -> void:
	_meja(k, u, Color(0.8, 0.62, 0.52, 0))
	k.cat(Adonan.Sel.TIRAI, Color(1.0, 0.95, 0.95, 0), 1.4)
	k.blok(Vector3(0, u.y + 0.006, 0), Vector3(u.x * 0.7, 0.015, u.z * 1.02))


# --- Halaman -----------------------------------------------------------------------------------------------

static func sumur(k: Tukang, u: Vector3, _f: float) -> void:
	var r: float = u.x * 0.5
	k.cat(Tukang.BATA, Color(1.1, 1.1, 1.1, 0), 0.8)
	k.bubut(Vector3.ZERO, [[0.0, r * 1.05, 0.6], [u.y, r, 1.1], [u.y, r * 0.72, 0.9], [0.2, r * 0.7, 0.1]], 10)
	k.cat(P, Color(0.03, 0.04, 0.05, 0))
	k.bubut(Vector3(0, 0.3, 0), [[0.0, r * 0.7], [0.01, r * 0.7]], 10)
	k.cat(P, Tukang.SALJU)
	k.bubut(Vector3.ZERO, [[u.y, r * 1.02], [u.y + 0.09, r * 0.94], [u.y + 0.08, r * 0.8], [u.y - 0.01, r * 0.74]], 10)
	k.cat(KAYU, Tukang.KAYU_TUA)
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * r * 0.92, 1.3, 0), Vector3(0.14, 2.6, 0.14))
		k.pelat([Vector3(-r * 1.2, 2.5, s * 0.8), Vector3(r * 1.2, 2.5, s * 0.8), Vector3(r * 1.2, 3.1, 0), Vector3(-r * 1.2, 3.1, 0)], Vector3(0, 0.07, 0))
	k.batang(Vector3(-r, 2.2, 0), Vector3(r, 2.2, 0), 0.07, 6)
	k.cat(P, Tukang.SALJU)
	for s: float in [-1.0, 1.0]:
		k.pelat([Vector3(-r * 1.18, 2.6, s * 0.74), Vector3(r * 1.18, 2.6, s * 0.74), Vector3(r * 1.18, 3.17, 0), Vector3(-r * 1.18, 3.17, 0)], Vector3(0, 0.08, 0))
	k.tali(Vector3(0, 2.2, 0.07), Vector3(0.05, 1.3, 0.07))
	k.cat(Tukang.PETI, Tukang.KAYU, 2.0)
	k.bubut(Vector3(0.05, 0.98, 0.07), [[0.0, 0.15], [0.3, 0.2], [0.29, 0.17, 0.3]], 7)


## Panggung gantungan dengan tiga jerat. Satu masih terisi.
static func tiang_gantung(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(KAYU, Tukang.KAYU_TUA)
	k.blok(Vector3(0, u.y - 0.06, 0), Vector3(u.x, 0.12, u.z))
	for i: int in 5:
		for s: float in [-1.0, 1.0]:
			k.blok(Vector3((float(i) - 2.0) * u.x * 0.24, u.y * 0.45, s * u.z * 0.44), Vector3(0.18, u.y * 0.9, 0.18))
	for i: int in 4:
		for s: float in [-1.0, 1.0]:
			k.batang(Vector3((float(i) - 2.0) * u.x * 0.24, 0.1, s * u.z * 0.46), Vector3((float(i) - 1.0) * u.x * 0.24, u.y - 0.15, s * u.z * 0.46), 0.04, 4)
	for i: int in 5:
		k.blok(Vector3(-u.x * 0.5 - 0.17 - 0.34 * float(i), u.y - 0.25 * float(i + 1) - 0.04, 0), Vector3(0.34, 0.08, 1.6))
	k.cat(KAYU, Color(0.8, 0.7, 0.62, 0))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * 2.5, u.y + 1.9, -0.6), Vector3(0.24, 3.8, 0.24))
		k.batang(Vector3(s * 2.5, u.y + 2.8, -0.6), Vector3(s * 1.7, u.y + 3.7, -0.6), 0.08, 4)
	k.blok(Vector3(0, u.y + 3.8, -0.6), Vector3(6.0, 0.26, 0.26))
	k.cat(P, Tukang.SALJU)
	k.blok(Vector3(0, u.y + 3.97, -0.6), Vector3(5.9, 0.1, 0.24), Basis.IDENTITY, 0.8)
	k.blok(Vector3(0.6, u.y + 0.04, 0.5), Vector3(4.4, 0.1, 1.9), Basis.IDENTITY, 0.86)
	for i: int in 3:
		var p: Vector3 = Vector3((float(i) - 1.0) * 1.5, u.y + 3.7, -0.6)
		var isi: bool = i != 1
		k.tali(p, p + Vector3(0, (-1.2 - 0.16 * float(i)) if isi else -1.4, 0), 0.0, 0.034)
		if isi:
			k.tempel("tergantung", Tukang.letak(p + Vector3(0, -2.66 - 0.16 * float(i), 0.0), 0.5 - 0.5 * float(i)), Color(1.0, 1.04, 1.1))
			k.bubut(p + Vector3(0, -1.3 - 0.16 * float(i), 0), [[0.0, 0.085], [0.05, 0.095], [0.1, 0.05]], 7)
		else:
			for j: int in 8:
				var a: float = TAU * float(j) / 8.0
				var b: float = TAU * float(j + 1) / 8.0
				k.batang(p + Vector3(sin(a) * 0.15, -1.6 + cos(a) * 0.2, 0), p + Vector3(sin(b) * 0.15, -1.6 + cos(b) * 0.2, 0), 0.02, 3)


## Tiang hukuman dengan roda di puncaknya, tempat gagak dulu bertengger.
static func roda_hukum(k: Tukang, u: Vector3, f: float) -> void:
	k.cat(KAYU, Color(0.7, 0.6, 0.52, 0))
	k.x.batang(k.t * Vector3.ZERO, k.t * Vector3(0.1, u.y, 0), [[0.0, 0.2], [0.5, 0.14], [1.0, 0.11]], 6)
	var o: Vector3 = Vector3(0.1, u.y, 0)
	for i: int in 12:
		var a: float = TAU * float(i) / 12.0
		var b: float = TAU * float(i + 1) / 12.0
		var tepi: Vector3 = o + Vector3(cos(a) * 1.05, sin(a) * 0.14, sin(a) * 1.05)
		k.cat(KAYU, Color(0.7, 0.6, 0.52, 0))
		k.batang(tepi, o + Vector3(cos(b) * 1.05, sin(b) * 0.14, sin(b) * 1.05), 0.075, 4)
		if i % 2 == 0:
			k.batang(o, tepi, 0.04, 4)
	k.tempel("kafan" if Tukang.acak(f) < 0.5 else "mayat", Tukang.letak(o + Vector3(0, 0.14, 0.0 if Tukang.acak(f) < 0.5 else 0.8), 0.6, 0.0 if Tukang.acak(f) < 0.5 else PI * 0.5), Color(0.75, 0.8, 0.85))
	k.cat(P, Tukang.SALJU)
	k.blok(o + Vector3(0.1, 0.28, -0.2), Vector3(0.7, 0.07, 0.6), Basis.IDENTITY, 0.6)
	k.tali(o + Vector3(0.9, 0, 0.3), o + Vector3(0.95, -1.2, 0.3))


static func unggun(k: Tukang, u: Vector3, _f: float) -> void:
	var r: float = u.x * 0.42
	k.cat(Tukang.PAHAT, Color(0.9, 0.9, 0.92, 0), 1.4)
	for i: int in 9:
		var s: float = TAU * float(i) / 9.0
		k.blok(Vector3(cos(s) * r, 0.12, sin(s) * r), Vector3(0.36, 0.3, 0.3), Basis.from_euler(Vector3(Tukang.acak(float(i)), s, 0.2)), 0.7)
	k.cat(P, Color(0.07, 0.05, 0.05, 0))
	k.bubut(Vector3.ZERO, [[0.0, r * 0.95], [0.07, r * 0.8]], 9)
	k.cat(KAYU, Color(0.35, 0.24, 0.2, 0))
	for i: int in 6:
		var s: float = TAU * float(i) / 6.0 + 0.3
		k.batang(Vector3(cos(s) * 0.62, 0.06, sin(s) * 0.62), Vector3(-cos(s) * 0.1, 0.66, -sin(s) * 0.1), 0.065, 5, 0.04)
	for i: int in 7:
		var s: float = TAU * float(i) / 7.0
		k.nyala(Vector3(cos(s) * 0.24, 0.16, sin(s) * 0.24) * (0.0 if i == 0 else 1.0) + Vector3(0, 0.14, 0), 0.95 if i == 0 else 0.45 + 0.3 * Tukang.acak(float(i)))
	k.halo.append([k.t * Vector3(0, 0.6, 0), 2.2])
	k.terangi(Vector3(0, 1.0, 0), Color(1.0, 0.56, 0.22), 4.2, 11.0, 1.6, 1.1)


## Sisa dinding biara dengan tiga jendela lancip yang tinggi.
static func dinding_biara(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(Tukang.BATA, Color(1.15, 1.02, 0.9, 0), 0.55)
	var l: float = u.x * 0.5
	var z: float = u.z
	# Tiang-tiang di antara jendela, makin ke tengah makin tinggi.
	for s: Array in [[-l + 0.55, 1.1, 7.4], [-2.6, 0.9, 9.6], [-0.95, 0.42, 9.8], [0.95, 0.42, 9.8], [2.6, 0.9, 9.0], [l - 0.55, 1.1, 5.6]]:
		k.blok(Vector3(s[0], float(s[2]) * 0.5, 0), Vector3(s[1], s[2], z))
		k.blok(Vector3(s[0], float(s[2]) * 0.3, z * 0.6), Vector3(float(s[1]) * 0.6, float(s[2]) * 0.6, z * 0.5), Basis.IDENTITY, 0.7)
	k.blok(Vector3(-4.1, 2.6, 0), Vector3(2.2, 5.2, z * 0.8))
	k.blok(Vector3(4.2, 1.9, 0), Vector3(2.4, 3.8, z * 0.8))
	for s: float in [-1.0, 1.0]:
		k.blok(Vector3(s * 1.75, 0.9, 0), Vector3(1.2, 1.8, z * 0.8))
	# Kepala jendela: lengkung lancip dari dua batu miring.
	for c: Array in [[0.0, 0.74, 8.6], [-1.75, 0.5, 7.4], [1.75, 0.5, 7.2]]:
		for s: float in [-1.0, 1.0]:
			for j: int in 3:
				var a: Vector2 = Vector2(float(c[1]) * cos(float(j) * 0.42), 1.5 * sin(float(j) * 0.52))
				var b: Vector2 = Vector2(float(c[1]) * cos(float(j + 1) * 0.42) if j < 2 else 0.0, 1.5 * sin(float(j + 1) * 0.52))
				k.pelat([Vector3(float(c[0]) + s * a.x, float(c[2]) + a.y, 0), Vector3(float(c[0]) + s * b.x, float(c[2]) + b.y, 0), Vector3(float(c[0]) + s * (b.x + 0.36), float(c[2]) + b.y + 0.3, 0), Vector3(float(c[0]) + s * (a.x + 0.36), float(c[2]) + a.y, 0)], Vector3(0, 0, z * 0.8))
	k.blok(Vector3(0, 10.5, 0), Vector3(3.6, 0.9, z * 0.9), Basis(Vector3.BACK, 0.04), 0.7)
	k.blok(Vector3(-0.4, 11.2, 0), Vector3(1.6, 0.8, z * 0.8), Basis(Vector3.BACK, -0.06), 0.6)
	k.cat(P, Tukang.SALJU)
	for s: Array in [[-l + 0.55, 1.1, 7.4], [-2.9, 0.7, 9.6], [2.9, 0.6, 9.0], [l - 0.55, 1.1, 5.6], [-4.1, 1.5, 5.2], [4.2, 1.6, 3.8], [-1.75, 1.1, 1.8], [1.75, 1.1, 1.8], [-0.4, 1.3, 11.6]]:
		k.blok(Vector3(s[0], float(s[2]) + 0.06, 0), Vector3(s[1], 0.18, z * 0.86), Basis.IDENTITY, 0.72)
	for g: Array in [[-0.45, 0.32, 0.55, 7], [0.42, 0.32, 0.6, 8], [-1.75, 1.8, 0.2, 5], [1.75, 1.8, 0.2, 5], [0.0, 0.0, 1.25, 9]]:
		k.gerombol(Vector3(g[0], g[1], g[2]), int(g[3]), 0.0, 9.0)
	k.halo.append([k.t * Vector3(0, 0.9, 0.7), 3.4])
	k.halo.append([k.t * Vector3(0, 2.6, 0.3), 4.6])
	k.terangi(Vector3(0, 1.6, 2.2), Tukang.EMAS, 5.0, 14.0, 1.2, 0.6)
	k.lentera(Vector3(0.0, 5.6, 0.0), 2.6, 3.0, 9.0)
	k.cat(Tukang.BATA, Color(1.15, 1.02, 0.9, 0), 0.55)
	k.blok(Vector3(0, 0.16, 0.2), Vector3(1.5, 0.32, 1.4))
	# Runtuhan di kakinya.
	for i: int in 14:
		var f: float = float(i) * 2.3
		var p: Vector3 = Vector3((Tukang.acak(f) - 0.5) * u.x * 1.1, 0.1, 0.9 + Tukang.acak(f * 1.3) * 2.0)
		k.cat(Tukang.BATA, Color(1.05, 0.95, 0.88, 0), 0.8)
		k.blok(p, Vector3(0.3 + 0.5 * Tukang.acak(f * 3.0), 0.3, 0.4), Basis.from_euler(Vector3(0.3 * Tukang.acak(f), f, 0.2)), 0.8)
		k.cat(P, Tukang.SALJU)
		k.blok(p + Vector3(0, 0.17, 0), Vector3(0.36, 0.07, 0.3), Basis(Vector3.UP, f), 0.6)


static func tiang_lentera(k: Tukang, u: Vector3, _f: float) -> void:
	k.cat(KAYU, Tukang.KAYU_TUA)
	k.blok(Vector3(0, u.y * 0.5, 0), Vector3(0.16, u.y, 0.16), Basis.IDENTITY, 0.8)
	k.blok(Vector3(0.32, u.y - 0.1, 0), Vector3(0.8, 0.09, 0.09))
	k.batang(Vector3(0, u.y - 0.6, 0), Vector3(0.42, u.y - 0.12, 0), 0.03, 4)
	k.cat(P, Tukang.SALJU)
	k.blok(Vector3(0.24, u.y - 0.02, 0), Vector3(0.9, 0.08, 0.15), Basis.IDENTITY, 0.7)
	# Tiangnya selalu di tepi jalan, jadi saljunya sudah tipis.
	k.cat_salju(k.t.origin, 0.7)
	k.bubut(Vector3.ZERO, [[0.0, 0.42], [0.1, 0.3, 1.06], [0.2, 0.08, 1.12]], 7)
	k.lentera(Vector3(0.64, u.y - 0.84, 0), 0.2, 3.0, 9.0)


static func kayu_bakar(k: Tukang, u: Vector3, f: float) -> void:
	for j: int in 4:
		for i: int in 9 - j:
			k.cat(KAYU, Tukang.kali(Color(0.8, 0.68, 0.56, 0), 0.7 + 0.5 * Tukang.acak(f + float(i * 5 + j))))
			var s: float = (float(i) - float(8 - j) * 0.5) * 0.32
			k.batang(Vector3(s, 0.16 + float(j) * 0.27, -u.z * 0.45), Vector3(s + 0.03, 0.16 + float(j) * 0.27, u.z * 0.45), 0.15, 6)
	k.cat(P, Tukang.SALJU)
	k.blok(Vector3(0, 1.2, 0), Vector3(1.9, 0.12, u.z * 0.85), Basis.IDENTITY, 0.8)


## Kolam yang membeku. Tidak bisa ditabrak, hanya lapisan es di tanah.
static func kolam(k: Tukang, _u: Vector3, _f: float) -> void:
	k.x = k.bangunan
	# Esnya polos dan makin gelap ke tengah, tempat airnya paling dalam.
	k.cat(P, Color(0.3, 0.47, 0.56, 0.04))
	k.bubut(Vector3.ZERO, [[0.02, 5.2, 1.9], [0.055, 5.0, 1.8], [0.0552, 4.5, 1.25], [0.0554, 3.4, 0.86], [0.0556, 1.9, 0.62], [0.0558, 0.1, 0.5]], 18)
	# Retakan yang menyebar dari beberapa titik, seperti dipukul dari bawah.
	k.cat(P, Color(0.74, 0.88, 0.96, 0.1))
	for c: Array in [[Vector2(1.5, -1.2), 1.5, 7], [Vector2(-1.7, 1.9), 1.2, 6], [Vector2(0.4, 2.9), 0.9, 5], [Vector2(-2.6, -1.6), 0.8, 5]]:
		var o: Vector2 = c[0]
		for i: int in int(c[2]):
			var g: float = o.x * 3.1 + float(i) * 1.9
			var s: float = TAU * (float(i) + 0.6 * Tukang.acak(g)) / float(c[2])
			var a: Vector2 = o
			var tebal: float = 0.055
			for j: int in 4:
				var b: Vector2 = a + Vector2.from_angle(s) * float(c[1]) * (0.16 + 0.26 * Tukang.acak(g * 2.0))
				var n: Vector2 = (b - a).orthogonal().normalized()
				k.pelat([Vector3(a.x - n.x * tebal, 0.063, a.y - n.y * tebal), Vector3(b.x - n.x * tebal * 0.6, 0.063, b.y - n.y * tebal * 0.6), Vector3(b.x + n.x * tebal * 0.6, 0.063, b.y + n.y * tebal * 0.6), Vector3(a.x + n.x * tebal, 0.063, a.y + n.y * tebal)], Vector3(0, 0.004, 0))
				if j == 1:
					# Cabang pendek ke samping.
					var d: Vector2 = b + Vector2.from_angle(s + (0.9 if i % 2 else -0.9)) * float(c[1]) * 0.28
					var o2: Vector2 = (d - b).orthogonal().normalized() * tebal * 0.5
					k.pelat([Vector3(b.x - o2.x, 0.063, b.y - o2.y), Vector3(d.x, 0.063, d.y), Vector3(b.x + o2.x, 0.063, b.y + o2.y)], Vector3(0, 0.004, 0))
				a = b
				tebal *= 0.55
				g += 0.7
				s += 2.2 * (Tukang.acak(g * 3.0) - 0.5)
	# Salju tipis yang tertiup ke satu sisi.
	k.cat(P, Color(0.74, 0.8, 0.88, 0))
	for i: int in 7:
		var g: float = float(i) * 2.7
		var s: float = 0.5 + 0.42 * float(i)
		var o: Vector3 = Vector3(cos(s) * 4.3, 0.06, sin(s) * 4.3)
		var titik: Array = []
		for j: int in 8:
			var t: float = TAU * float(j) / 8.0
			titik.append(o + Basis(Vector3.UP, -s + PI * 0.5) * Vector3(cos(t) * (0.7 + 0.5 * Tukang.acak(g + float(j))), 0, sin(t) * (0.2 + 0.2 * Tukang.acak(g * 2.0 + float(j)))))
		k.pelat(titik, Vector3(0, 0.005, 0))
	k.x = k.benda
