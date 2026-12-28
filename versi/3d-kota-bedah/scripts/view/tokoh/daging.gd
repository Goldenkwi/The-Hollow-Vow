extends RefCounted
## Daging Lo, bentuk merangkak: otot tanpa kulit dan tanpa tulang yang ingat cara
## bergerak. Badannya disusun dari otot satu per satu di atas inti yang gelap.
## Alat pembuat ototnya (otot, melingkar, pipa, leleh) juga dipakai daging_berdiri.gd.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")

const UKURAN: Dictionary = {
	"tinggi_panggul": 0.98, "paha_x": 0.105, "paha_y": -0.03, "paha": 0.45, "betis": 0.45, "mata_kaki": 0.07,
	"pinggang": 0.09, "bahu_x": 0.2, "bahu_y": 0.4, "leher": Vector3(0.0, 0.625, -0.05), "lengan": 0.42, "hasta": 0.61, "genggam": 0.08, "lentur": Vector3(0, -70, -84),
}
const TINGGI: float = 1.85
const NYALA: float = 0.0
const PANJANG_SENJATA: float = 0.4
const PAPAN: Array = [["jalan", 0.25, 180.0], ["jalan", 0.75, 90.0], ["datang", 0.68, 204.0], ["terkam", 1.0, 215.0], ["terkam", 1.3, 240.0], ["cakar", 1.0, 180.0], ["diam", 0.5, 180.0], ["limbung", 0.0, 150.0]]

enum { OTOT = 34, SIRIP, WAJAH, DALAM, LEMAK, KULIT }
## Tiga merah yang beda terang. Otot yang bersebelahan tidak boleh memakai nada yang sama.
const TERANG: Color = Color(1.0, 0.94, 0.9)
const SEDANG: Color = Color(0.66, 0.44, 0.46)
const GELAP: Color = Color(0.36, 0.2, 0.27)
## Ujung otot biasa hanya memucat. Putih penuh disimpan untuk urat dan tendon besar.
const UJUNG: Color = Color(0.8, 0.6, 0.52)
const URAT: Color = Color(0.86, 0.7, 0.62)
const PUCAT: Color = Color(0.96, 0.93, 0.88)
const INTI: Color = Color(0.72, 0.62, 0.68)
const PENUH: Rect2 = Rect2(0, 0, 1, 1)
## Separuh atas sel 38 berisi lemak, separuh bawahnya selaput tendon.
const LEMAK_UV: Rect2 = Rect2(0, 0, 1, 0.49)
const TENDON_UV: Rect2 = Rect2(0, 0.51, 0.5, 0.49)
## Penampang otot: [geser ke samping, tinggi]. Tepinya terbenam ke badan.
const IRIS: Array = [
	[Vector2(-1, -0.4), Vector2(0.1, 1), Vector2(1, -0.4)],
	[Vector2(-1, -0.4), Vector2(-0.42, 1), Vector2(0.5, 0.82), Vector2(1, -0.4)],
	[Vector2(-1, -0.4), Vector2(-0.62, 0.62), Vector2(-0.08, 1), Vector2(0.58, 0.7), Vector2(1, -0.4)]]


# --- Alat pembuat otot ------------------------------------------------------------

static func tiga(a: Adonan, p: Array[Vector3], luar: Vector3, w: Array[Color], uv: Array[Vector2], sel: int) -> void:
	var n: Vector3 = (p[1] - p[0]).cross(p[2] - p[0])
	if n.length_squared() < 1e-13:
		return
	n = n.normalized()
	var urut: Array[int] = [0, 2, 1]
	if n.dot(luar) < 0.0:
		n = -n
		urut = [0, 1, 2]
	for i: int in urut:
		a._v.append(p[i])
		a._n.append(n)
		a._c.append(Color(w[i].r, w[i].g, w[i].b, 0.0))
		a._uv.append(uv[i].clamp(Vector2(0.005, 0.005), Vector2(0.995, 0.995)))
		a._s.append(Vector2(float(sel), 0.0))


static func empat(a: Adonan, p: Array[Vector3], luar: Vector3, w: Array[Color], uv: Array[Vector2], sel: int) -> void:
	tiga(a, [p[0], p[1], p[2]], luar, [w[0], w[1], w[2]], [uv[0], uv[1], uv[2]], sel)
	tiga(a, [p[0], p[2], p[3]], luar, [w[0], w[2], w[3]], [uv[0], uv[2], uv[3]], sel)


static func kali(w: Color, k: float) -> Color:
	return Color(w.r * k, w.g * k, w.b * k, 0.0)


## Satu otot dari pangkal ke ujung. jalur berisi [letak, setengah lebar, tebal, arah luar].
## Tanpa arah luar, ia menghadap menjauhi sumbu Y. Ujungnya memucat menjadi tendon.
static func otot(a: Adonan, jalur: Array, nada: Color, sel: int = OTOT, iris: int = 1, uv: Rect2 = PENUH, tendon: float = 1.0) -> void:
	var n: int = jalur.size()
	var jauh: Array[float] = [0.0]
	for i: int in range(1, n):
		jauh.append(jauh[i - 1] + (jalur[i][0] as Vector3).distance_to(jalur[i - 1][0]))
	var potong: Array = IRIS[iris]
	var m: int = potong.size()
	var titik: Array = []
	var arah: Array[Vector3] = []
	for i: int in n:
		var p: Vector3 = jalur[i][0]
		var maju: Vector3 = ((jalur[mini(i + 1, n - 1)][0] as Vector3) - (jalur[maxi(i - 1, 0)][0] as Vector3)).normalized()
		var o: Vector3 = jalur[i][3] if (jalur[i] as Array).size() > 3 else Vector3(p.x, 0, p.z)
		o = (o - maju * o.dot(maju)).normalized()
		var kanan: Vector3 = maju.cross(o)
		var baris: Array[Vector3] = []
		for v: Vector2 in potong:
			baris.append(p + kanan * v.x * float(jalur[i][1]) + o * v.y * float(jalur[i][2]))
		titik.append(baris)
		arah.append(o)
	for i: int in n - 1:
		var v0: float = uv.position.y + uv.size.y * jauh[i] / jauh[n - 1]
		var v1: float = uv.position.y + uv.size.y * jauh[i + 1] / jauh[n - 1]
		var akhir: Color = PUCAT if nada == PUCAT else UJUNG
		var w0: Color = nada.lerp(akhir, tendon * (0.8 if i == 0 else 0.0))
		var w1: Color = nada.lerp(akhir, tendon * (0.8 if i == n - 2 else 0.0))
		for j: int in m - 1:
			var u0: float = uv.position.x + uv.size.x * float(j) / float(m - 1)
			var u1: float = uv.position.x + uv.size.x * float(j + 1) / float(m - 1)
			var t0: float = 0.55 if j == 0 else 1.0
			var t1: float = 0.55 if j == m - 2 else 1.0
			empat(a, [titik[i][j], titik[i][j + 1], titik[i + 1][j + 1], titik[i + 1][j]], arah[i] + arah[i + 1],
				[kali(w0, t0), kali(w0, t1), kali(w1, t1), kali(w1, t0)], [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)], sel)


## Otot pada anggota badan. isi: [derajat keliling, letak 0..1, jarak dari sumbu, setengah
## lebar, tebal]. 0 derajat depan, 90 sisi luar, 180 belakang, -90 sisi dalam.
static func melingkar(a: Adonan, s: float, panjang: float, isi: Array, nada: Color, sel: int = OTOT, iris: int = 1, uv: Rect2 = PENUH, tebal: float = 1.0) -> void:
	var jalur: Array = []
	for d: Array in isi:
		var k: float = deg_to_rad(float(d[0]))
		var o: Vector3 = Vector3(sin(k) * s, 0, -cos(k))
		jalur.append([o * float(d[2]) * tebal + Vector3(0, -float(d[1]) * panjang, 0), float(d[3]) * tebal, float(d[4]) * tebal, o])
	otot(a, jalur, nada, sel, iris, uv)


## Selongsong lewat beberapa titik, untuk inti, jari, dan urat. jari: Vector2 tiap titik.
static func pipa(a: Adonan, titik: Array, jari: Array, sisi: int, nada: Array, sel: int = DALAM, uv: Rect2 = PENUH, acuan: Vector3 = Vector3.FORWARD, putar: float = 0.0) -> void:
	var c: Array[PackedVector3Array] = []
	var n: int = titik.size()
	for i: int in n:
		var maju: Vector3 = (titik[mini(i + 1, n - 1)] as Vector3) - (titik[maxi(i - 1, 0)] as Vector3)
		var r: Vector2 = jari[i] if jari[i] is Vector2 else Vector2(jari[i], jari[i])
		c.append(Adonan.cincin(titik[i], maju, r.x, r.y, sisi, acuan, putar))
	for i: int in n - 1:
		var tengah: Vector3 = ((titik[i] as Vector3) + (titik[i + 1] as Vector3)) * 0.5
		var v0: float = uv.position.y + uv.size.y * float(i) / float(n - 1)
		var v1: float = uv.position.y + uv.size.y * float(i + 1) / float(n - 1)
		var w0: Color = nada[mini(i, nada.size() - 1)]
		var w1: Color = nada[mini(i + 1, nada.size() - 1)]
		for k: int in sisi:
			var l: int = (k + 1) % sisi
			var u0: float = uv.position.x + uv.size.x * float(k) / float(sisi)
			var u1: float = uv.position.x + uv.size.x * float(k + 1) / float(sisi)
			var p: Array[Vector3] = [c[i][k], c[i][l], c[i + 1][l], c[i + 1][k]]
			empat(a, p, (p[0] + p[1] + p[2] + p[3]) * 0.25 - tengah, [w0, w0, w1, w1], [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)], sel)


## Lembaran dari baris-baris titik. Luarnya kulit, dalamnya lemak dan daging basah.
static func lembaran(a: Adonan, baris: Array, luar: Vector3, sel: int, nada: Color, sel_dalam: int = -1, nada_dalam: Color = SEDANG, uv: Rect2 = PENUH, bolong: Array = []) -> void:
	var n: int = baris.size()
	for i: int in n - 1:
		var m: int = (baris[i] as Array).size()
		for j: int in m - 1:
			var p: Array[Vector3] = [baris[i][j], baris[i][j + 1], baris[i + 1][j + 1], baris[i + 1][j]]
			var t: Array[Vector2] = []
			for q: Vector2 in [Vector2(j, i), Vector2(j + 1, i), Vector2(j + 1, i + 1), Vector2(j, i + 1)]:
				t.append(uv.position + uv.size * Vector2(q.x / float(m - 1), q.y / float(n - 1)))
			var o: Vector3 = (p[1] - p[0]).cross(p[3] - p[0])
			if o.dot(luar) < 0.0:
				o = -o
			if bolong.has(Vector2i(j, i)):
				# Sobekan: petaknya tinggal bingkai yang tidak rata.
				var pusat: Vector3 = (p[0] + p[1] + p[2] + p[3]) * 0.25
				var tengah: Vector2 = (t[0] + t[1] + t[2] + t[3]) * 0.25
				var q: Array[Vector3] = []
				var tq: Array[Vector2] = []
				for k: int in 4:
					q.append(p[k].lerp(pusat, [0.34, 0.6, 0.28, 0.5][k]))
					tq.append(t[k].lerp(tengah, 0.4))
				for k: int in 4:
					var l: int = (k + 1) % 4
					empat(a, [p[k], p[l], q[l], q[k]], o, [nada, nada, kali(nada, 0.6), kali(nada, 0.6)], [t[k], t[l], tq[l], tq[k]], sel)
				continue
			empat(a, p, o, [nada, nada, nada, nada], t, sel)
			if sel_dalam >= 0:
				empat(a, p, -o, [nada_dalam, nada_dalam, nada_dalam, nada_dalam], t, sel_dalam)


## Menggeser semua titik lalu menghitung ulang arah bidangnya. Untuk bentuk yang melorot.
static func leleh(a: Adonan, geser: Callable) -> void:
	for i: int in a._v.size():
		a._v[i] = geser.call(a._v[i])
	for i: int in a._v.size() / 3:
		var n: Vector3 = (a._v[i * 3 + 2] - a._v[i * 3]).cross(a._v[i * 3 + 1] - a._v[i * 3])
		if n.length_squared() > 1e-14:
			for k: int in 3:
				a._n[i * 3 + k] = n.normalized()


## Model yang sama dengan warna dikalikan, untuk bagian yang harus mundur dari pandangan.
static func nada(mesh: ArrayMesh, w: Color) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.tempel(mesh, Transform3D.IDENTITY, w)
	return a.jadi()


## Kulit dengan tebal: luarnya kulit, dalamnya daging merah, tepinya lemak kuning.
static func kulit_tebal(a: Adonan, baris: Array, luar: Vector3, warna_kulit: Color, uv: Rect2 = PENUH, tebal: float = 0.009, basah: bool = true, bolong: Array = []) -> void:
	var n: int = baris.size()
	var dalam: Array = []
	for i: int in n:
		var m: int = (baris[i] as Array).size()
		var r: Array = []
		for j: int in m:
			var x: Vector3 = (baris[i][mini(j + 1, m - 1)] as Vector3) - (baris[i][maxi(j - 1, 0)] as Vector3)
			var y: Vector3 = (baris[mini(i + 1, n - 1)][j] as Vector3) - (baris[maxi(i - 1, 0)][j] as Vector3)
			var o: Vector3 = x.cross(y).normalized()
			r.append((baris[i][j] as Vector3) - (o if o.dot(luar) > 0.0 else -o) * tebal)
		dalam.append(r)
	lembaran(a, baris, luar, KULIT, warna_kulit, -1, SEDANG, uv, bolong)
	# Sisi dalamnya merah basah, atau lapisan lemak pucat bila lembarnya lebar: merah polos
	# selebar itu terbaca sebagai tirai.
	if basah:
		lembaran(a, dalam, -luar, DALAM, Color(0.95, 0.72, 0.66), -1, SEDANG, PENUH, bolong)
	else:
		lembaran(a, dalam, -luar, KULIT, Color(0.92, 0.56, 0.52), -1, SEDANG, uv, bolong)
	var tepi: Array = []
	var bawah: Array = []
	for j: int in (baris[0] as Array).size():
		tepi.append(baris[0][j]); bawah.append(dalam[0][j])
	for i: int in range(1, n):
		tepi.append((baris[i] as Array).back()); bawah.append((dalam[i] as Array).back())
	for j: int in range((baris[n - 1] as Array).size() - 2, -1, -1):
		tepi.append(baris[n - 1][j]); bawah.append(dalam[n - 1][j])
	for i: int in range(n - 2, 0, -1):
		tepi.append(baris[i][0]); bawah.append(dalam[i][0])
	var pusat: Vector3 = Vector3.ZERO
	for p: Vector3 in tepi:
		pusat += p / float(tepi.size())
	for i: int in tepi.size():
		var k: int = (i + 1) % tepi.size()
		var p: Array[Vector3] = [tepi[i], tepi[k], bawah[k], bawah[i]]
		empat(a, p, (p[0] + p[1]) * 0.5 - pusat, [PUCAT, PUCAT, SEDANG, SEDANG], [Vector2(0.2, 0.1), Vector2(0.6, 0.1), Vector2(0.6, 0.3), Vector2(0.2, 0.3)], LEMAK)


# --- Potongan ---------------------------------------------------------------------

## Kaki belakangnya satu tingkat lebih redup saja: lebih gelap dari ini, ia hilang.
const BELAKANG: Color = Color(0.8, 0.64, 0.68)
const JAUH: Color = Color(0.72, 0.56, 0.6)
const KAKI: Vector3 = Vector3(1.18, 1.0, 1.18)
const TAPAK: Vector3 = Vector3(0, -0.07, 0)

static func buat() -> Dictionary:
	return {
		"panggul": nada(_panggul(), BELAKANG), "dada": _dada(), "kepala": Rangka.besarkan(kepala(), Vector3.ONE * 1.1, Vector3.ZERO, 0.1), "rahang": Rangka.besarkan(rahang(), Vector3.ONE * 1.1, -ENGSEL, 0.1),
		"lengan_ka": lengan(1.0, 0.42, 1.2), "lengan_ki": lengan(-1.0, 0.42, 1.2), "hasta_ka": hasta(1.0, 0.61, 1.15), "hasta_ki": _hasta_berkulit(),
		"tangan_ka": Rangka.besarkan(tangan(1.0, Vector3(0.9, -0.12, 0.35), Vector3.UP), Vector3.ONE * 1.14), "tangan_ki": Rangka.besarkan(tangan(-1.0, Vector3(-0.9, -0.12, 0.35), Vector3.UP, 1.0, true), Vector3.ONE * 1.14),
		"paha_ka": nada(paha(1.0, 0.45, 1.08), BELAKANG), "paha_ki": nada(paha(-1.0, 0.45, 1.08), BELAKANG), "betis_ka": nada(betis(1.0, 0.45), JAUH), "betis_ki": nada(betis(-1.0, 0.45), JAUH),
		"telapak_ka": nada(Rangka.besarkan(telapak(1.0), KAKI, TAPAK), BELAKANG), "telapak_ki": nada(Rangka.besarkan(telapak(-1.0), KAKI, TAPAK), BELAKANG),
		"kulit_pinggul": _kulit_pinggul(), "kulit_seret": _kulit_seret(), "kulit_bahu": _kulit_bahu(), "kulit_lengan": _kulit_lengan(),
	}


static func gantung() -> Dictionary:
	return {
		"kulit_pinggul": {"pada": "panggul", "di": Vector3(-0.06, 0.08, 0.075), "ikut": 0.0, "ayun": 0.6, "reaksi": [Vector3(-34, 0, 0), Vector3.ZERO]},
		"kulit_seret": {"pada": "kulit_pinggul", "di": Vector3(-0.09, -0.655, 0.35), "ikut": 0.0, "ayun": 0.25, "lantai": true, "reaksi": [Vector3(22, 0, 12), Vector3.ZERO]},
		"kulit_bahu": {"pada": "dada", "di": Vector3(0.12, 0.3, 0.08), "ikut": 0.0, "ayun": 1.0},
		"kulit_lengan": {"pada": "lengan_ki", "di": Vector3(0.0, -0.22, 0.0), "ikut": 0.0, "ayun": 1.3}}


## Satu sobekan kulit. jalur berisi [letak, setengah lebar, arah samping, arah luar].
## Tengahnya terangkat bergantian supaya kusut, dan tepinya bergerigi.
static func sobekan(a: Adonan, jalur: Array, nada: Color, dua_sisi: bool = true, uv: Rect2 = PENUH) -> void:
	var baris: Array = []
	for i: int in jalur.size():
		var p: Vector3 = jalur[i][0]
		var x: Vector3 = (jalur[i][2] as Vector3).normalized() * float(jalur[i][1])
		var o: Vector3 = (jalur[i][3] as Vector3).normalized()
		var k: float = 0.022 if i % 2 else 0.004
		var g: float = float((i * 7) % 5) / 5.0 - 0.4
		baris.append([p - x * (1.0 + g * 0.5), p + x * (g * 0.4) + o * k, p + x * (1.0 - g * 0.6)])
	lembaran(a, baris, jalur[0][3], KULIT, nada, DALAM if dua_sisi else -1, SEDANG, uv)


const KULIT_NADA: Color = Color(0.7, 0.62, 0.58)


## Kulit yang masih menempel di satu sisi pinggul, jatuh ke lantai di belakang.
static func _kulit_pinggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	kulit_tebal(a, [
		[Vector3(0.05, 0.03, -0.17), Vector3(0.012, 0.062, -0.13), Vector3(-0.03, 0.07, -0.2), Vector3(-0.07, 0.034, -0.13), Vector3(-0.11, 0.01, -0.17)],
		[Vector3(0.06, 0.04, -0.03), Vector3(0.0, 0.084, -0.04), Vector3(-0.05, 0.062, -0.03), Vector3(-0.1, 0.036, -0.03), Vector3(-0.17, -0.03, -0.05)],
		[Vector3(0.02, -0.02, 0.09), Vector3(-0.02, 0.016, 0.14), Vector3(-0.065, -0.03, 0.105), Vector3(-0.115, -0.05, 0.13), Vector3(-0.17, -0.13, 0.05)],
		[Vector3(0.0, -0.17, 0.15), Vector3(-0.03, -0.18, 0.22), Vector3(-0.07, -0.2, 0.17), Vector3(-0.11, -0.21, 0.23), Vector3(-0.16, -0.31, 0.15)],
		[Vector3(0.03, -0.46, 0.2), Vector3(-0.03, -0.4, 0.29), Vector3(-0.08, -0.42, 0.22), Vector3(-0.13, -0.42, 0.3), Vector3(-0.16, -0.42, 0.21)],
		[Vector3(0.05, -0.65, 0.3), Vector3(-0.03, -0.62, 0.42), Vector3(-0.09, -0.64, 0.34), Vector3(-0.15, -0.62, 0.43), Vector3(-0.23, -0.65, 0.3)]], Vector3(0, 1, 1), KULIT_NADA, Rect2(0, 0, 1, 0.72), 0.009, false, [Vector2i(1, 2), Vector2i(2, 4), Vector2i(3, 3)])
	return a.jadi()


## Ujungnya terbelah. Salah satu sobekannya masih berbentuk lengan dan telapak kosong.
static func _kulit_seret() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	var y: Vector3 = Vector3.UP
	# Badan kosong yang terseret telentang: perut, dada, lalu bahu.
	kulit_tebal(a, [
		[Vector3(0.14, 0.012, -0.05), Vector3(0.06, 0.07, 0.06), Vector3(0.0, 0.02, -0.01), Vector3(-0.06, 0.065, 0.07), Vector3(-0.14, 0.012, -0.05)],
		[Vector3(0.12, 0.012, 0.13), Vector3(0.05, 0.055, 0.14), Vector3(-0.02, 0.02, 0.15), Vector3(-0.09, 0.07, 0.14), Vector3(-0.15, 0.012, 0.15)],
		[Vector3(0.15, 0.012, 0.29), Vector3(0.07, 0.03, 0.3), Vector3(-0.01, 0.075, 0.31), Vector3(-0.09, 0.03, 0.31), Vector3(-0.17, 0.012, 0.3)],
		[Vector3(0.23, 0.012, 0.43), Vector3(0.09, 0.075, 0.45), Vector3(0.0, 0.03, 0.47), Vector3(-0.09, 0.07, 0.46), Vector3(-0.23, 0.012, 0.42)],
		[Vector3(0.13, 0.012, 0.51), Vector3(0.05, 0.022, 0.535), Vector3(0.0, 0.016, 0.54), Vector3(-0.05, 0.022, 0.535), Vector3(-0.12, 0.012, 0.51)]], y, KULIT_NADA, Rect2(0.04, 0.0, 0.92, 0.6))
	_tutul(a, Vector3(-0.012, 0.045, 0.21), 0.013, 0.02, 6)
	# Dua lengan kosong dengan telapaknya, terseret ke arah yang berlainan.
	_lengan_kempis(a, [Vector3(0.18, 0.012, 0.45), Vector3(0.33, 0.055, 0.4), Vector3(0.43, 0.02, 0.54), Vector3(0.5, 0.012, 0.72)])
	_lengan_kempis(a, [Vector3(-0.18, 0.012, 0.44), Vector3(-0.33, 0.012, 0.52), Vector3(-0.35, 0.055, 0.68), Vector3(-0.46, 0.012, 0.8)])
	# Mukanya masih ikut, menghadap ke atas.
	kulit_tebal(a, [
		[Vector3(0.05, 0.014, 0.53), Vector3(0.0, 0.024, 0.53), Vector3(-0.05, 0.014, 0.53)],
		[Vector3(0.085, 0.012, 0.62), Vector3(0.012, 0.055, 0.61), Vector3(-0.07, 0.012, 0.62)],
		[Vector3(0.11, 0.012, 0.73), Vector3(0.015, 0.075, 0.72), Vector3(-0.085, 0.012, 0.73)],
		[Vector3(0.1, 0.012, 0.83), Vector3(0.02, 0.066, 0.84), Vector3(-0.07, 0.012, 0.84)],
		[Vector3(0.055, 0.012, 0.89), Vector3(0.02, 0.018, 0.92), Vector3(-0.02, 0.012, 0.9)]], y, kali(KULIT_NADA, 1.08), Rect2(0.2, 0.05, 0.6, 0.5))
	_tutul(a, Vector3(0.056, 0.072, 0.785), 0.021, 0.016, 7)
	_tutul(a, Vector3(-0.03, 0.072, 0.79), 0.019, 0.015, 7)
	_tutul(a, Vector3(0.012, 0.068, 0.655), 0.03, 0.036, 8)
	return a.jadi()


## Lubang di kulit yang tergeletak: bibir merah, lalu gelap.
static func _tutul(a: Adonan, p: Vector3, rx: float, rz: float, n: int) -> void:
	for c: Array in [[1.35, 0.0, Color(0.5, 0.2, 0.17)], [1.0, 0.0015, HITAM]]:
		for k: int in n:
			var s: float = TAU * float(k) / float(n)
			var t: float = TAU * float(k + 1) / float(n)
			var di: Vector3 = p + Vector3(0, float(c[1]), 0)
			tiga(a, [di, di + Vector3(sin(s) * rx, 0, cos(s) * rz) * float(c[0]), di + Vector3(sin(t) * rx, 0, cos(t) * rz) * float(c[0])], Vector3.UP, [c[2], c[2], c[2]], [Vector2(0.4, 0.4), Vector2(0.5, 0.4), Vector2(0.45, 0.5)], Adonan.Sel.POLOS)


## Kulit satu lengan yang kempis, dari bahu sampai jarinya, tergeletak di lantai.
static func _lengan_kempis(a: Adonan, jalur: Array) -> void:
	var baris: Array = []
	var lebar: Array[float] = [0.062, 0.05, 0.044, 0.03]
	var arah: Vector3 = Vector3.FORWARD
	var x: Vector3 = Vector3.RIGHT
	for i: int in jalur.size():
		arah = ((jalur[mini(i + 1, 3)] as Vector3) - (jalur[maxi(i - 1, 0)] as Vector3)).normalized()
		x = arah.cross(Vector3.UP).normalized()
		var p: Vector3 = jalur[i]
		baris.append([p + x * lebar[i], p + Vector3(0, 0.016, 0) - x * lebar[i] * 0.2, p - x * lebar[i]])
	kulit_tebal(a, baris, Vector3.UP, KULIT_NADA, Rect2(0.1, 0.0, 0.8, 0.8))
	var u: Vector3 = jalur[3]
	lembaran(a, [[u + x * 0.03, u - x * 0.03], [u + arah * 0.05 + x * 0.042 + Vector3(0, 0.008, 0), u + arah * 0.05 - x * 0.042 + Vector3(0, 0.008, 0)], [u + arah * 0.09 + x * 0.036, u + arah * 0.09 - x * 0.036]], Vector3.UP, KULIT, KULIT_NADA, -1, SEDANG, Rect2(0.3, 0.1, 0.3, 0.5))
	for i: int in 5:
		var k: float = float(i) - 2.0
		var di: Vector3 = u + arah * 0.085 + x * k * 0.017 if i > 0 else u + arah * 0.03 - x * 0.036
		var ke: Vector3 = (arah + x * k * 0.16).normalized() if i > 0 else (arah * 0.5 - x).normalized()
		var w: Vector3 = ke.cross(Vector3.UP) * 0.0085
		var j: float = 0.085 - absf(k - 0.4) * 0.009
		lembaran(a, [[di + w, di - w], [di + ke * j * 0.6 + w + Vector3(0, 0.024, 0), di + ke * j * 0.6 - w + Vector3(0, 0.024, 0)], [di + ke * j + w * 0.4, di + ke * j - w * 0.4]], Vector3.UP, KULIT, kali(KULIT_NADA, 1.05), -1, SEDANG, Rect2(0.3, 0.1, 0.3, 0.6))


static func _kulit_bahu() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	kulit_tebal(a, [
		[Vector3(-0.07, 0.03, -0.09), Vector3(-0.09, 0.05, -0.01), Vector3(-0.05, 0.04, 0.08)],
		[Vector3(0.0, 0.04, -0.11), Vector3(-0.01, 0.07, 0.0), Vector3(0.0, 0.045, 0.09)],
		[Vector3(0.09, -0.02, -0.09), Vector3(0.09, 0.012, 0.01), Vector3(0.08, -0.03, 0.1)],
		[Vector3(0.11, -0.14, -0.05), Vector3(0.13, -0.15, 0.02), Vector3(0.1, -0.13, 0.09)],
		[Vector3(0.1, -0.25, -0.02), Vector3(0.12, -0.3, 0.03), Vector3(0.1, -0.22, 0.06)],
		[Vector3(0.1, -0.34, 0.0), Vector3(0.112, -0.42, 0.03), Vector3(0.1, -0.3, 0.05)]], Vector3(1, 0.7, 0), KULIT_NADA, Rect2(0, 0, 1, 0.95))
	return a.jadi()


static func _kulit_lengan() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	sobekan(a, [[Vector3(0, 0.03, -0.02), 0.05, Vector3(1, 0, 0.1), Vector3(0, 0.3, -1)], [Vector3(0.0, -0.08, -0.03), 0.05, Vector3(1, 0, 0.3), Vector3(0, 0, -1)], [Vector3(0.015, -0.2, -0.015), 0.028, Vector3(1, 0, 0.5), Vector3(0, 0, -1)], [Vector3(0.0, -0.31, 0.0), 0.005, Vector3(1, 0, 0.5), Vector3(0, 0, -1)]], kali(KULIT_NADA, 0.9))
	return a.jadi()


## Lengan atas. -Z sisi lekuk siku, +Z sisi siku.
static func lengan(s: float, l: float, g: float = 1.0) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	pipa(a, [Vector3(0, 0.05, 0), Vector3(0, 0.02, 0), Vector3(0, -0.3 * l, 0), Vector3(0, -0.7 * l, 0), Vector3(0, -l - 0.01, 0.004), Vector3(0, -l - 0.035, 0.006)],
		[0.02 * g, 0.046 * g, 0.043 * g, 0.036 * g, 0.036 * g, 0.018 * g], 6, [kali(INTI, 0.8), INTI, INTI, INTI, INTI, kali(INTI, 0.7)])
	# Bisep: perutnya melorot ke dekat siku.
	melingkar(a, s, l, [[-8, 0.12, 0.03, 0.014, 0.008], [-4, 0.34, 0.036, 0.03, 0.022], [0, 0.6, 0.034, 0.038, 0.046], [0, 0.8, 0.032, 0.03, 0.036], [0, 1.02, 0.024, 0.01, 0.01]], TERANG, OTOT, 2, PENUH, g)
	melingkar(a, s, l, [[58, 0.42, 0.034, 0.012, 0.01], [58, 0.62, 0.036, 0.024, 0.02], [50, 0.85, 0.034, 0.022, 0.016], [35, 1.05, 0.026, 0.01, 0.008]], GELAP, OTOT, 1, PENUH, g)
	# Trisep: dua kepala dan tendon putih yang lebar di atas siku.
	melingkar(a, s, l, [[140, 0.1, 0.034, 0.016, 0.012], [132, 0.3, 0.04, 0.032, 0.026], [140, 0.52, 0.036, 0.03, 0.026], [162, 0.76, 0.034, 0.018, 0.012], [178, 1.0, 0.034, 0.012, 0.01]], SEDANG, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[-150, 0.02, 0.03, 0.016, 0.012], [-148, 0.26, 0.038, 0.03, 0.026], [-152, 0.5, 0.038, 0.03, 0.03], [-166, 0.74, 0.034, 0.018, 0.014], [-178, 1.0, 0.034, 0.012, 0.01]], TERANG, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[180, 0.56, 0.046, 0.006, 0.006], [180, 0.78, 0.042, 0.015, 0.01], [180, 1.0, 0.04, 0.02, 0.014], [180, 1.1, 0.03, 0.016, 0.012]], URAT, LEMAK, 1, TENDON_UV, g)
	# Sisi dalam: urat saraf putih di atas otot gelap.
	melingkar(a, s, l, [[-82, 0.08, 0.036, 0.018, 0.012], [-86, 0.4, 0.036, 0.024, 0.014], [-84, 0.95, 0.03, 0.014, 0.01]], GELAP, OTOT, 0, PENUH, g)
	# Deltoid: tiga berkas yang bertemu di satu titik di sisi luar.
	melingkar(a, s, l, [[165, -0.12, 0.02, 0.018, 0.012], [150, 0.02, 0.05, 0.034, 0.02], [130, 0.2, 0.052, 0.028, 0.022], [100, 0.46, 0.044, 0.01, 0.008]], SEDANG, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[10, -0.12, 0.02, 0.018, 0.012], [28, 0.02, 0.05, 0.036, 0.022], [48, 0.2, 0.052, 0.03, 0.024], [78, 0.48, 0.044, 0.01, 0.008]], TERANG, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[88, -0.17, 0.012, 0.02, 0.014], [88, -0.04, 0.05, 0.036, 0.024], [88, 0.16, 0.056, 0.036, 0.03], [88, 0.36, 0.05, 0.024, 0.02], [88, 0.56, 0.04, 0.009, 0.008]], TERANG, SIRIP, 1, PENUH, g)
	# Lemak di alur antara deltoid dan bisep.
	melingkar(a, s, l, [[28, 0.24, 0.05, 0.006, 0.006], [36, 0.36, 0.052, 0.013, 0.012], [52, 0.5, 0.046, 0.007, 0.006]], PUCAT, LEMAK, 0, LEMAK_UV, g)
	# Siku menonjol: tendon membungkus gumpal kosong yang runcing.
	pipa(a, [Vector3(0, -l + 0.05, 0.02) , Vector3(0, -l + 0.012, 0.046) , Vector3(0, -l - 0.012, 0.05), Vector3(0, -l - 0.03, 0.02)], [Vector2(0.02, 0.012) * g, Vector2(0.026, 0.02) * g, Vector2(0.022, 0.018) * g, Vector2(0.014, 0.01) * g], 5, [PUCAT, PUCAT, PUCAT, kali(PUCAT, 0.7)], LEMAK, TENDON_UV)
	return a.jadi()


## Hasta. Otot berkumpul di dekat siku, lalu menjadi tendon tipis ke pergelangan.
static func hasta(s: float, l: float, g: float = 1.0) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	pipa(a, [Vector3(0, 0.025, 0), Vector3(0, -0.02, 0), Vector3(0, -0.25 * l, 0), Vector3(0, -0.6 * l, 0), Vector3(0, -0.9 * l, 0), Vector3(0, -l - 0.012, 0)],
		[0.022 * g, 0.034 * g, 0.034 * g, 0.021 * g, 0.017 * g, 0.018 * g], 6, [kali(INTI, 0.7), INTI, INTI, INTI, kali(PUCAT, 0.7), kali(PUCAT, 0.7)])
	melingkar(a, s, l, [[70, -0.1, 0.03, 0.014, 0.01], [66, 0.06, 0.034, 0.03, 0.03], [55, 0.24, 0.032, 0.03, 0.032], [42, 0.48, 0.022, 0.014, 0.012], [30, 0.96, 0.016, 0.006, 0.005]], TERANG, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[118, -0.02, 0.03, 0.012, 0.01], [126, 0.12, 0.032, 0.026, 0.028], [138, 0.32, 0.03, 0.024, 0.026], [150, 0.56, 0.02, 0.012, 0.01], [160, 0.98, 0.016, 0.007, 0.005]], SEDANG, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[178, 0.02, 0.03, 0.012, 0.01], [182, 0.18, 0.032, 0.024, 0.026], [190, 0.42, 0.026, 0.018, 0.016], [200, 0.95, 0.016, 0.006, 0.005]], TERANG, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[-48, -0.03, 0.028, 0.014, 0.01], [-38, 0.12, 0.034, 0.03, 0.034], [-26, 0.3, 0.03, 0.026, 0.03], [-14, 0.54, 0.02, 0.012, 0.01], [-4, 0.98, 0.016, 0.006, 0.005]], SEDANG, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[-96, -0.02, 0.028, 0.014, 0.01], [-98, 0.16, 0.034, 0.026, 0.02], [-94, 0.42, 0.028, 0.02, 0.016], [-84, 0.97, 0.018, 0.006, 0.005]], GELAP, OTOT, 1, PENUH, g)
	# Urat putih yang naik di atas otot, dan gelang selaput di pergelangan.
	melingkar(a, s, l, [[96, 0.1, 0.056, 0.004, 0.005], [88, 0.3, 0.052, 0.005, 0.006], [108, 0.55, 0.03, 0.004, 0.005], [96, 0.92, 0.019, 0.004, 0.004]], URAT, LEMAK, 0, TENDON_UV, g)
	pipa(a, [Vector3(0, -0.9 * l, 0), Vector3(0, -0.925 * l, 0), Vector3(0, -0.965 * l, 0), Vector3(0, -0.99 * l, 0)], [Vector2(0.018, 0.016) * g, Vector2(0.0225, 0.02) * g, Vector2(0.0225, 0.02) * g, Vector2(0.02, 0.017) * g], 6, [kali(PUCAT, 0.6), kali(PUCAT, 0.8), kali(PUCAT, 0.8), kali(PUCAT, 0.6)], LEMAK, TENDON_UV)
	# Ujung siku: gumpal runcing yang menonjol melewati sendinya, di sisi belakang.
	pipa(a, [Vector3(0, -0.075, 0.026), Vector3(0, -0.02, 0.04), Vector3(0, 0.026, 0.04), Vector3(0, 0.06, 0.026), Vector3(0, 0.078, 0.012)], [Vector2(0.01, 0.01) * g, Vector2(0.022, 0.017) * g, Vector2(0.024, 0.019) * g, Vector2(0.014, 0.012) * g, Vector2(0.002, 0.002)], 5, [URAT, PUCAT, PUCAT, PUCAT, kali(PUCAT, 0.8)], LEMAK, TENDON_UV)
	return a.jadi()


## Tangan yang pergelangannya menekuk. m arah jari, n arah punggung tangan.
## berkulit: tangannya masih memakai kulitnya sendiri, sedikit longgar seperti sarung tangan.
static func tangan(s: float, m: Vector3, n: Vector3, panjang: float = 1.0, berkulit: bool = false) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	m = m.normalized()
	n = (n - m * n.dot(m)).normalized()
	var x: Vector3 = m.cross(n)
	var k0: float = 1.12 if berkulit else 1.0
	var daging: Array = [kali(SEDANG, 0.9), SEDANG, SEDANG, SEDANG]
	var jari: Array = [SEDANG, PUCAT, Color(0.86, 0.54, 0.5), URAT, Color(0.86, 0.6, 0.56), Color(0.45, 0.16, 0.18)]
	var uv_kulit: Rect2 = Rect2(0.25, 0.05, 0.4, 0.5)
	if berkulit:
		daging = [KULIT_NADA, KULIT_NADA, kali(KULIT_NADA, 1.1), KULIT_NADA]
		jari = [KULIT_NADA, kali(KULIT_NADA, 1.2), kali(KULIT_NADA, 0.85), kali(KULIT_NADA, 1.2), kali(KULIT_NADA, 0.8), Color(0.2, 0.13, 0.12)]
	pipa(a, [n * 0.014 - m * 0.012, m * 0.012, m * 0.05 - n * 0.006, m * 0.084 - n * 0.012], [Vector2(0.018, 0.016) * k0, Vector2(0.026, 0.02) * k0, Vector2(0.035, 0.017) * k0, Vector2(0.034, 0.011) * k0], 6,
		daging, KULIT if berkulit else OTOT, uv_kulit if berkulit else PENUH, n)
	for i: int in 4:
		var k: float = float(i) - 1.5
		var buku: Vector3 = m * (0.086 - absf(k) * 0.005) + x * k * 0.0185 - n * 0.004
		# Tendon putih memancar dari pergelangan ke tiap buku jari.
		if not berkulit:
			otot(a, [[m * 0.006 + x * k * 0.006 + n * 0.018, 0.004, 0.004, n], [m * 0.045 + x * k * 0.0125 + n * 0.011, 0.0045, 0.005, n], [buku + n * 0.006, 0.006, 0.006, n]], PUCAT, LEMAK, 0, TENDON_UV)
		var ke: Vector3 = (m + x * k * 0.3).normalized()
		var p: float = (1.0 - absf(k - 0.3) * 0.12) * panjang
		var t1: Vector3 = buku + ke * 0.047 * p + n * 0.016
		var t2: Vector3 = t1 + ke * 0.036 * p - n * 0.022
		var t3: Vector3 = t2 + ke * 0.026 * p - n * 0.028
		pipa(a, [buku - ke * 0.012, buku, buku.lerp(t1, 0.6), t1, t2, t3], [0.008, 0.0108, 0.0078, 0.0096, 0.0072, 0.002], 4,
			jari, KULIT if berkulit else LEMAK, uv_kulit if berkulit else TENDON_UV, n)
	# Ibu jari dengan pangkal yang berotot.
	var ib: Vector3 = m * 0.018 - x * s * 0.026 - n * 0.006
	var arah_ib: Vector3 = (m * 0.62 - x * s * 0.85).normalized()
	pipa(a, [m * 0.0 - x * s * 0.008, ib, ib + arah_ib * 0.034 + n * 0.006, ib + arah_ib * 0.06 - n * 0.004, ib + arah_ib * 0.082 * panjang - n * 0.024], [0.012, 0.0165, 0.0105, 0.0085, 0.002], 4,
		[jari[0], jari[1], jari[2], jari[4], jari[5]] if berkulit else [SEDANG, TERANG, PUCAT, Color(0.9, 0.6, 0.56), Color(0.5, 0.2, 0.2)], KULIT if berkulit else OTOT, uv_kulit if berkulit else PENUH, n)
	return a.jadi()


## Hasta kiri masih setengah berkulit: tepinya tergulung ke bawah seperti kaus kaki.
static func _hasta_berkulit() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	a.tempel(hasta(-1.0, 0.61, 1.15), Transform3D.IDENTITY)
	var l: float = 0.61
	var sisi: int = 9
	var gerigi: Array[float] = [0.0, 0.07, 0.02, 0.09, 0.03, 0.11, 0.01, 0.05, 0.08]
	var baris: Array = []
	for b: Array in [[0.5, 0.047, 1.0], [0.6, 0.041, 0.6], [0.72, 0.034, 0.0], [0.86, 0.0295, 0.0], [1.0, 0.028, 0.0]]:
		var r: Array = []
		for k: int in sisi + 1:
			var s: float = TAU * float(k) / float(sisi)
			var kerut: float = 1.0 + (0.08 if k % 2 else -0.06)
			r.append(Vector3(sin(s) * float(b[1]) * kerut, -(float(b[0]) - gerigi[k % sisi] * float(b[2])) * l, -cos(s) * float(b[1]) * kerut))
		baris.append(r)
	for i: int in 4:
		for k: int in sisi:
			var p: Array[Vector3] = [baris[i][k], baris[i][k + 1], baris[i + 1][k + 1], baris[i + 1][k]]
			var o: Vector3 = (p[0] + p[1] + p[2] + p[3]) * 0.25
			o.y = 0.0
			var w: Array[Color] = [KULIT_NADA, KULIT_NADA, KULIT_NADA, KULIT_NADA]
			var t: Array[Vector2] = [Vector2(0.2 + 0.06 * k, 0.1 + 0.15 * i), Vector2(0.26 + 0.06 * k, 0.1 + 0.15 * i), Vector2(0.26 + 0.06 * k, 0.25 + 0.15 * i), Vector2(0.2 + 0.06 * k, 0.25 + 0.15 * i)]
			empat(a, p, o, w, t, KULIT)
			if i == 0:
				# Gulungan tepinya: lemak kuning lalu daging merah di dalam.
				var q: Array[Vector3] = []
				for v: Vector3 in [p[0], p[1]]:
					q.append(Vector3(v.x * 0.72, v.y - 0.012, v.z * 0.72))
				empat(a, [p[0], p[1], q[1], q[0]], Vector3.UP * 0.1 - o, [PUCAT, PUCAT, SEDANG, SEDANG], [Vector2(0.1, 0.1), Vector2(0.4, 0.1), Vector2(0.4, 0.3), Vector2(0.1, 0.3)], LEMAK)
	return a.jadi()


## Paha. -Z arah lutut menekuk.
static func paha(s: float, l: float, g: float = 1.0) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	pipa(a, [Vector3(0, 0.06, 0), Vector3(0, 0.02, 0), Vector3(0, -0.35 * l, 0), Vector3(0, -0.75 * l, 0), Vector3(0, -l, 0), Vector3(0, -l - 0.035, 0.006)],
		[0.03 * g, 0.062 * g, 0.06 * g, 0.045 * g, 0.04 * g, 0.024 * g], 6, [kali(INTI, 0.7), INTI, INTI, INTI, INTI, kali(INTI, 0.7)])
	melingkar(a, s, l, [[62, -0.04, 0.05, 0.02, 0.014], [62, 0.2, 0.058, 0.044, 0.03], [58, 0.46, 0.056, 0.046, 0.036], [48, 0.72, 0.044, 0.034, 0.028], [24, 0.97, 0.034, 0.012, 0.01]], SEDANG, OTOT, 2, PENUH, g)
	melingkar(a, s, l, [[-42, 0.34, 0.05, 0.016, 0.012], [-50, 0.56, 0.05, 0.034, 0.026], [-46, 0.78, 0.042, 0.036, 0.034], [-24, 0.98, 0.034, 0.013, 0.012]], TERANG, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[4, -0.05, 0.05, 0.018, 0.012], [4, 0.18, 0.06, 0.036, 0.026], [3, 0.44, 0.058, 0.038, 0.034], [2, 0.7, 0.046, 0.026, 0.024], [0, 1.0, 0.036, 0.013, 0.012]], TERANG, SIRIP, 2, PENUH, g)
	melingkar(a, s, l, [[-86, -0.02, 0.05, 0.03, 0.016], [-88, 0.22, 0.056, 0.044, 0.024], [-92, 0.46, 0.05, 0.03, 0.02], [-96, 0.74, 0.04, 0.014, 0.012]], GELAP, OTOT, 1, PENUH, g)
	# Paha belakang: dua berkas yang berpisah di atas lutut.
	melingkar(a, s, l, [[158, 0.0, 0.05, 0.02, 0.014], [152, 0.26, 0.056, 0.036, 0.028], [146, 0.54, 0.05, 0.032, 0.03], [128, 0.8, 0.042, 0.016, 0.016], [112, 1.05, 0.038, 0.009, 0.01]], TERANG, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[-160, 0.0, 0.05, 0.02, 0.014], [-160, 0.28, 0.056, 0.036, 0.028], [-154, 0.58, 0.05, 0.03, 0.028], [-134, 0.84, 0.042, 0.014, 0.014], [-116, 1.06, 0.038, 0.009, 0.01]], SEDANG, OTOT, 1, PENUH, g)
	# Otot penjahit: pita yang menyeberang dari pinggul luar ke lutut dalam.
	melingkar(a, s, l, [[52, -0.08, 0.068, 0.011, 0.01], [14, 0.14, 0.084, 0.013, 0.012], [-34, 0.38, 0.076, 0.013, 0.012], [-72, 0.66, 0.064, 0.012, 0.012], [-84, 1.02, 0.042, 0.009, 0.01]], Color(0.92, 0.8, 0.78), OTOT, 0, PENUH, g)
	# Pita putih di sisi luar.
	melingkar(a, s, l, [[100, -0.04, 0.06, 0.012, 0.008], [100, 0.3, 0.072, 0.012, 0.009], [96, 0.66, 0.056, 0.01, 0.008], [70, 1.02, 0.04, 0.01, 0.008]], URAT, LEMAK, 0, TENDON_UV, g)
	melingkar(a, s, l, [[-68, -0.02, 0.066, 0.014, 0.01], [-64, 0.12, 0.07, 0.019, 0.014], [-62, 0.28, 0.064, 0.008, 0.008]], PUCAT, LEMAK, 0, LEMAK_UV, g)
	return a.jadi()


static func betis(s: float, l: float, g: float = 1.0, tulang: bool = false) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	pipa(a, [Vector3(0, 0.03, 0), Vector3(0, -0.01, 0), Vector3(0, -0.28 * l, 0.004), Vector3(0, -0.6 * l, 0.004), Vector3(0, -0.88 * l, 0), Vector3(0, -l - 0.02, 0)],
		[0.024 * g, 0.038 * g, 0.036 * g, 0.027 * g, 0.022 * g, 0.022 * g], 6, [kali(INTI, 0.7), INTI, INTI, INTI, INTI, kali(INTI, 0.8)])
	melingkar(a, s, l, [[30, 0.05, 0.032, 0.012, 0.01], [30, 0.22, 0.038, 0.022, 0.02], [24, 0.46, 0.032, 0.018, 0.018], [10, 0.74, 0.024, 0.009, 0.009], [-14, 1.0, 0.024, 0.007, 0.006]], TERANG, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[80, 0.03, 0.034, 0.012, 0.01], [80, 0.24, 0.038, 0.02, 0.016], [88, 0.54, 0.03, 0.015, 0.014], [104, 0.84, 0.024, 0.007, 0.008], [112, 1.02, 0.026, 0.006, 0.006]], GELAP, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[116, 0.3, 0.036, 0.014, 0.012], [118, 0.5, 0.034, 0.02, 0.018], [136, 0.72, 0.026, 0.013, 0.012], [165, 0.88, 0.024, 0.007, 0.006]], SEDANG, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[-96, 0.28, 0.034, 0.014, 0.012], [-100, 0.52, 0.034, 0.02, 0.018], [-130, 0.74, 0.026, 0.013, 0.012], [-165, 0.88, 0.024, 0.007, 0.006]], GELAP, OTOT, 1, PENUH, g)
	# Betis: dua kepala, yang dalam lebih besar dan lebih rendah.
	melingkar(a, s, l, [[158, -0.06, 0.028, 0.012, 0.01], [148, 0.12, 0.038, 0.03, 0.028], [148, 0.3, 0.038, 0.032, 0.036], [156, 0.48, 0.034, 0.024, 0.024], [172, 0.66, 0.028, 0.009, 0.01]], TERANG, SIRIP, 1, PENUH, g)
	melingkar(a, s, l, [[-158, -0.06, 0.028, 0.012, 0.01], [-144, 0.13, 0.038, 0.032, 0.03], [-140, 0.34, 0.038, 0.036, 0.04], [-152, 0.54, 0.034, 0.026, 0.026], [-172, 0.72, 0.028, 0.009, 0.01]], SEDANG, OTOT, 1, PENUH, g)
	melingkar(a, s, l, [[180, 0.5, 0.036, 0.016, 0.01], [180, 0.7, 0.03, 0.013, 0.012], [180, 0.88, 0.028, 0.009, 0.01], [180, 1.06, 0.036, 0.014, 0.012]], PUCAT, LEMAK, 1, TENDON_UV, g)
	# Tulang kering kosong: hanya selaput putihnya yang tersisa.
	if not tulang:
		melingkar(a, s, l, [[-24, 0.1, 0.036, 0.013, 0.008], [-20, 0.34, 0.034, 0.011, 0.01], [-18, 0.66, 0.026, 0.009, 0.008], [-24, 0.98, 0.024, 0.008, 0.008]], URAT, LEMAK, 0, TENDON_UV, g)
	pipa(a, [Vector3(0, -l * 0.86, 0.004), Vector3(0, -l + 0.01, 0.002), Vector3(0, -l - 0.026, 0.004), Vector3(0, -l - 0.048, 0.006)], [Vector2(0.024, 0.026) * g, Vector2(0.031, 0.034) * g, Vector2(0.032, 0.036) * g, Vector2(0.018, 0.02) * g], 6, [SEDANG], OTOT, Rect2(0, 0.3, 1, 0.4))
	# Tempurung lutut dan tendonnya.
	melingkar(a, s, l, [[0, -0.13, 0.03, 0.012, 0.01], [0, -0.03, 0.036, 0.024, 0.02], [0, 0.05, 0.036, 0.019, 0.018], [0, 0.17, 0.034, 0.009, 0.01]], PUCAT, LEMAK, 1, TENDON_UV, g)
	return a.jadi()


## Kaki. Titik nol di mata kaki, lantai 7 cm di bawahnya.
static func telapak(s: float) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	pipa(a, [Vector3(0, -0.038, 0.07), Vector3(0, -0.036, 0.046), Vector3(0, -0.026, 0.0), Vector3(0.004 * s, -0.036, -0.05), Vector3(0.006 * s, -0.05, -0.1), Vector3(0.006 * s, -0.056, -0.122)],
		[Vector2(0.022, 0.024), Vector2(0.033, 0.034), Vector2(0.034, 0.044), Vector2(0.037, 0.032), Vector2(0.042, 0.018), Vector2(0.038, 0.012)], 6, [kali(PUCAT, 0.8), kali(PUCAT, 0.85), SEDANG, SEDANG, SEDANG, SEDANG], OTOT, Rect2(0, 0.1, 1, 0.7), Vector3.UP)
	# Mata kaki kiri kanan dan bantalan tumit.
	for k: float in [-1.0, 1.0]:
		pipa(a, [Vector3(0.018 * k, 0.012, 0.004), Vector3(0.03 * k, -0.002, 0.004), Vector3(0.024 * k, -0.022, 0.006)], [0.01, 0.013, 0.006], 4, [PUCAT], LEMAK, TENDON_UV)
	otot(a, [[Vector3(-0.03 * s, -0.045, 0.045), 0.012, 0.01, Vector3(-s, 0.3, 0)], [Vector3(-0.034 * s, -0.045, -0.01), 0.018, 0.014, Vector3(-s, 0.4, 0)], [Vector3(-0.036 * s, -0.052, -0.09), 0.008, 0.008, Vector3(-s, 0.5, 0)]], GELAP)
	for i: int in 5:
		var k: float = float(i) - 2.0
		var besar: float = 0.0135 if (i == 0 and s > 0.0) or (i == 4 and s < 0.0) else 0.0088
		var pangkal: Vector3 = Vector3(k * 0.0175 + 0.006 * s, -0.05, -0.108 + absf(k) * 0.006)
		var maju: Vector3 = Vector3(k * 0.004, 0, -0.03 - besar * 1.6)
		otot(a, [[Vector3(k * 0.005, 0.0, -0.03), 0.004, 0.004, Vector3.UP], [Vector3(k * 0.012 + 0.004 * s, -0.018, -0.07), 0.0045, 0.005, Vector3.UP], [pangkal + Vector3(0, 0.008, 0), 0.006, 0.006, Vector3.UP]], PUCAT, LEMAK, 0, TENDON_UV)
		pipa(a, [pangkal, pangkal + maju * 0.5 + Vector3(0, 0.007, 0), pangkal + maju + Vector3(0, -0.004, 0), pangkal + maju * 1.35 + Vector3(0, -0.012, 0)], [besar, besar * 1.02, besar * 0.86, besar * 0.35], 4,
			[SEDANG, PUCAT, Color(0.9, 0.62, 0.58), Color(0.5, 0.2, 0.2)], LEMAK, TENDON_UV, Vector3.UP)
	return a.jadi()


## Badan merangkak memakai irisan ini: [y, setengah lebar, ke perut, ke punggung, pusat z].
const BADAN: Array = [
	[-0.1, 0.1, 0.09, 0.075, 0.0], [0.0, 0.112, 0.1, 0.085, -0.005], [0.1, 0.13, 0.115, 0.1, -0.005], [0.2, 0.156, 0.125, 0.128, -0.012],
	[0.3, 0.17, 0.12, 0.132, -0.02], [0.38, 0.152, 0.1, 0.112, -0.026], [0.45, 0.09, 0.07, 0.075, -0.034], [0.5, 0.06, 0.055, 0.06, -0.04]]


## Titik di permukaan badan pada sudut dan tinggi tertentu, beserta arah luarnya.
static func di_badan(irisan: Array, derajat: float, y: float, naik: float, s: float) -> Array:
	var i: int = 0
	while i < irisan.size() - 2 and y > float(irisan[i + 1][0]):
		i += 1
	var u: float = clampf((y - float(irisan[i][0])) / (float(irisan[i + 1][0]) - float(irisan[i][0])), -0.5, 1.5)
	var r: Array[float] = []
	for k: int in 5:
		r.append(lerpf(float(irisan[i][k]), float(irisan[i + 1][k]), u))
	var d: float = deg_to_rad(derajat)
	var rz: float = r[2] if cos(d) > 0.0 else r[3]
	var o: Vector3 = Vector3(sin(d) / r[1] * s, 0, -cos(d) / rz).normalized()
	return [Vector3(sin(d) * r[1] * s, y, r[4] - cos(d) * rz) + o * naik, o]


## Otot di badan. isi: [derajat, y, naik dari permukaan, setengah lebar, tebal].
static func di_dada(a: Adonan, irisan: Array, s: float, isi: Array, nada: Color, sel: int = OTOT, iris: int = 1, uv: Rect2 = PENUH) -> void:
	var jalur: Array = []
	for d: Array in isi:
		var p: Array = di_badan(irisan, float(d[0]), float(d[1]), float(d[2]), s)
		jalur.append([p[0], float(d[3]), float(d[4]), p[1]])
	otot(a, jalur, nada, sel, iris, uv)


static func inti_badan(a: Adonan, irisan: Array, sisi: int = 10) -> void:
	var c: Array = []
	for i: int in irisan.size():
		var baris: Array = []
		for k: int in sisi + 1:
			baris.append(di_badan(irisan, 360.0 * float(k) / float(sisi), float(irisan[i][0]), -0.004, 1.0)[0])
		c.append(baris)
	for i: int in irisan.size() - 1:
		for k: int in sisi:
			var p: Array[Vector3] = [c[i][k], c[i][k + 1], c[i + 1][k + 1], c[i + 1][k]]
			var o: Vector3 = (p[0] + p[1] + p[2] + p[3]) * 0.25 - Vector3(0, (p[0].y + p[2].y) * 0.5, float(irisan[i][4]))
			var u0: float = float(k) / float(sisi)
			var u1: float = float(k + 1) / float(sisi)
			empat(a, p, o, [INTI, INTI, INTI, INTI], [Vector2(u0, float(i) / 7.0), Vector2(u1, float(i) / 7.0), Vector2(u1, float(i + 1) / 7.0), Vector2(u0, float(i + 1) / 7.0)], DALAM)


## Semua otot badan, dari pinggang sampai pangkal leher. Dipakai kedua bentuk.
static func otot_badan(a: Adonan, b: Array, s: float) -> void:
	# Punggung.
	di_dada(a, b, s, [[166, -0.1, 0.0, 0.022, 0.014], [164, 0.04, 0.002, 0.028, 0.022], [163, 0.18, 0.002, 0.028, 0.024], [166, 0.32, 0.0, 0.02, 0.016], [170, 0.46, 0.0, 0.014, 0.01]], SEDANG)
	di_dada(a, b, s, [[156, -0.02, 0.0, 0.014, 0.01], [140, 0.08, 0.004, 0.05, 0.02], [122, 0.18, 0.006, 0.062, 0.026], [106, 0.28, 0.008, 0.044, 0.026], [92, 0.37, 0.012, 0.018, 0.014]], TERANG, OTOT, 2)
	di_dada(a, b, s, [[158, 0.27, 0.004, 0.026, 0.014], [142, 0.31, 0.01, 0.038, 0.024], [120, 0.35, 0.016, 0.03, 0.022], [96, 0.395, 0.022, 0.014, 0.012]], GELAP)
	di_dada(a, b, s, [[154, 0.21, 0.008, 0.016, 0.012], [134, 0.265, 0.014, 0.024, 0.02], [110, 0.325, 0.018, 0.014, 0.014]], SEDANG)
	di_dada(a, b, s, [[176, 0.14, 0.004, 0.012, 0.012], [166, 0.25, 0.01, 0.026, 0.02], [152, 0.345, 0.018, 0.03, 0.022], [128, 0.4, 0.03, 0.02, 0.016]], TERANG)
	di_dada(a, b, s, [[174, 0.5, 0.004, 0.018, 0.012], [164, 0.45, 0.014, 0.032, 0.024], [142, 0.42, 0.03, 0.03, 0.026], [112, 0.41, 0.044, 0.018, 0.016]], SEDANG, OTOT, 2)
	# Sisi badan: serong luar dan jari-jari gergaji di atas rusuk yang sudah tidak ada.
	di_dada(a, b, s, [[74, 0.17, 0.0, 0.02, 0.012], [70, 0.08, 0.004, 0.052, 0.022], [60, -0.01, 0.006, 0.052, 0.024], [44, -0.1, 0.004, 0.026, 0.014]], SEDANG, OTOT, 2)
	for i: int in 3:
		var y: float = 0.15 + float(i) * 0.052
		di_dada(a, b, s, [[104, y + 0.05, 0.002, 0.014, 0.01], [84, y + 0.016, 0.006, 0.02, 0.02], [64, y - 0.01, 0.002, 0.008, 0.01]], GELAP if i % 2 else SEDANG, OTOT, 0)
	# Perut: empat ruas tiap sisi, dipisah garis tendon putih.
	for i: int in 4:
		var y: float = 0.215 - float(i) * 0.076
		di_dada(a, b, s, [[14, y, 0.004, 0.024, 0.012], [15, y - 0.036, 0.008, 0.032, 0.024], [14, y - 0.074, 0.004, 0.024, 0.012]], TERANG if i != 1 else Color(0.86, 0.76, 0.76))
	# Dada: berkas atas dan berkas bawah yang memutar ke ketiak.
	di_dada(a, b, s, [[6, 0.24, 0.002, 0.034, 0.012], [28, 0.26, 0.01, 0.046, 0.034], [54, 0.31, 0.016, 0.036, 0.034], [80, 0.365, 0.024, 0.016, 0.016]], TERANG, OTOT, 2)
	di_dada(a, b, s, [[7, 0.33, 0.004, 0.032, 0.012], [30, 0.345, 0.012, 0.034, 0.028], [58, 0.375, 0.022, 0.024, 0.024], [84, 0.4, 0.032, 0.013, 0.014]], SEDANG)
	# Lemak di bawah dada dan di pinggang.
	di_dada(a, b, s, [[16, 0.196, 0.012, 0.01, 0.01], [36, 0.21, 0.012, 0.014, 0.016], [58, 0.255, 0.012, 0.008, 0.01]], PUCAT, LEMAK, 0, LEMAK_UV)
	di_dada(a, b, s, [[112, -0.09, 0.004, 0.018, 0.014], [108, 0.0, 0.006, 0.022, 0.018], [100, 0.09, 0.004, 0.012, 0.01]], PUCAT, LEMAK, 0, LEMAK_UV)


static func _dada() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	batang_badan(a)
	for i: int in a._v.size():
		var g: float = lerpf(1.0, 0.4, smoothstep(0.27, 0.17, a._v[i].y) * smoothstep(0.02, -0.05, a._v[i].z))
		a._c[i] = Color(a._c[i].r * g, a._c[i].g * g, a._c[i].b * g, a._c[i].a)
	var perut: Adonan = Adonan.new()
	_perut(perut)
	a.tempel(perut.jadi(), Transform3D.IDENTITY, Color(0.62, 0.46, 0.52))
	# Lehernya lebih panjang daripada seharusnya: tidak ada tulang yang membatasinya.
	pipa(a, [Vector3(0, 0.5, -0.045), Vector3(0, 0.6, -0.045), Vector3(0, 0.69, -0.03)], [Vector2(0.054, 0.052), Vector2(0.046, 0.046), Vector2(0.042, 0.042)], 7, [INTI])
	for s: float in [-1.0, 1.0]:
		otot(a, [[Vector3(0.03 * s, 0.42, -0.112), 0.014, 0.012, Vector3(0.4 * s, 0, -1)], [Vector3(0.05 * s, 0.52, -0.088), 0.02, 0.02, Vector3(0.8 * s, 0, -1)], [Vector3(0.056 * s, 0.61, -0.055), 0.018, 0.016, Vector3(s, 0, -0.4)], [Vector3(0.05 * s, 0.69, -0.02), 0.011, 0.01, Vector3(s, 0, 0)]], TERANG)
		otot(a, [[Vector3(0.036 * s, 0.48, 0.03), 0.02, 0.014, Vector3(0.5 * s, 0, 1)], [Vector3(0.036 * s, 0.58, 0.012), 0.024, 0.02, Vector3(0.6 * s, 0, 1)], [Vector3(0.032 * s, 0.69, 0.016), 0.016, 0.012, Vector3(0.6 * s, 0, 1)]], SEDANG)
	return a.jadi()


## Badan dari pinggang sampai leher, tanpa kantong perutnya. Dipakai kedua bentuk.
static func batang_badan(a: Adonan) -> void:
	inti_badan(a, BADAN)
	for s: float in [-1.0, 1.0]:
		otot_badan(a, BADAN, s)
		# Bahu bertumpu di atas badan: tulang selangka diganti tali tendon.
		pipa(a, [Vector3(0.09 * s, 0.4, 0.02), Vector3(0.16 * s, 0.415, 0.01), Vector3(0.225 * s, 0.4, 0.0)], [0.05, 0.05, 0.034], 6, [INTI])
		otot(a, [[Vector3(0.015 * s, 0.39, -0.115), 0.012, 0.01, Vector3(0, 0.4, -1)], [Vector3(0.1 * s, 0.42, -0.07), 0.01, 0.01, Vector3(0, 0.5, -1)], [Vector3(0.21 * s, 0.43, -0.02), 0.012, 0.012, Vector3(0, 1, -0.6)]], URAT, LEMAK, 0, TENDON_UV)
		# Leher: otot miring dari belakang telinga ke dada, dan otot tengkuk.
		otot(a, [[Vector3(0.018 * s, 0.4, -0.112), 0.012, 0.01, Vector3(0.3 * s, 0, -1)], [Vector3(0.04 * s, 0.47, -0.1), 0.018, 0.016, Vector3(0.7 * s, 0, -1)], [Vector3(0.056 * s, 0.56, -0.06), 0.016, 0.014, Vector3(s, 0, -0.5)], [Vector3(0.05 * s, 0.61, -0.02), 0.01, 0.01, Vector3(s, 0, 0)]], TERANG)
		otot(a, [[Vector3(0.04 * s, 0.4, 0.06), 0.02, 0.012, Vector3(0.4 * s, 0, 1)], [Vector3(0.04 * s, 0.48, 0.03), 0.026, 0.02, Vector3(0.6 * s, 0, 1)], [Vector3(0.034 * s, 0.6, 0.02), 0.018, 0.014, Vector3(0.6 * s, 0, 1)]], TERANG)
	pipa(a, [Vector3(0, 0.44, -0.035), Vector3(0, 0.52, -0.045), Vector3(0, 0.62, -0.03)], [Vector2(0.062, 0.058), Vector2(0.05, 0.05), Vector2(0.044, 0.044)], 7, [INTI])
	# Punggung bawah: belah ketupat putih, lalu garis putih sampai tengkuk.
	di_dada(a, BADAN, 1.0, [[180, -0.1, 0.012, 0.02, 0.012], [180, 0.0, 0.014, 0.046, 0.016], [180, 0.09, 0.014, 0.028, 0.016], [180, 0.2, 0.01, 0.009, 0.014], [180, 0.34, 0.006, 0.008, 0.012], [180, 0.47, 0.004, 0.014, 0.012]], PUCAT, LEMAK, 1, TENDON_UV)


## Kantong perut: tanpa tulang penahan, isinya jatuh ke arah lantai (-Z).
static func _perut(a: Adonan) -> void:
	pipa(a, [Vector3(0, 0.17, -0.09), Vector3(0, 0.08, -0.115), Vector3(0, -0.02, -0.125), Vector3(0, -0.12, -0.1), Vector3(0, -0.18, -0.06)], [Vector2(0.05, 0.03), Vector2(0.092, 0.052), Vector2(0.1, 0.07), Vector2(0.085, 0.06), Vector2(0.05, 0.04)], 8, [INTI, SEDANG, SEDANG, INTI, INTI])
	for s: float in [-1.0, 1.0]:
		otot(a, [[Vector3(0.022 * s, 0.13, -0.125), 0.016, 0.01, Vector3(0.2 * s, 0, -1)], [Vector3(0.034 * s, 0.06, -0.164), 0.03, 0.018, Vector3(0.3 * s, 0, -1)], [Vector3(0.034 * s, -0.03, -0.19), 0.032, 0.02, Vector3(0.3 * s, 0, -1)], [Vector3(0.024 * s, -0.13, -0.155), 0.018, 0.012, Vector3(0.2 * s, -0.3, -1)]], TERANG)
		otot(a, [[Vector3(0.075 * s, 0.13, -0.1), 0.016, 0.01, Vector3(s, 0, -0.6)], [Vector3(0.092 * s, 0.04, -0.135), 0.03, 0.016, Vector3(s, 0, -0.7)], [Vector3(0.086 * s, -0.07, -0.13), 0.026, 0.014, Vector3(s, 0, -0.7)], [Vector3(0.05 * s, -0.16, -0.09), 0.012, 0.01, Vector3(s, -0.4, -0.7)]], SEDANG)


const PANGGUL: Array = [
	[-0.13, 0.05, 0.045, 0.05, 0.0], [-0.07, 0.115, 0.08, 0.085, 0.0], [0.0, 0.128, 0.095, 0.092, 0.0], [0.07, 0.118, 0.095, 0.085, 0.0], [0.12, 0.106, 0.09, 0.08, 0.0]]


static func _panggul() -> ArrayMesh:
	var a: Adonan = Adonan.new()
	inti_badan(a, PANGGUL)
	for s: float in [-1.0, 1.0]:
		otot_panggul(a, PANGGUL, s)
	return a.jadi()


static func otot_panggul(a: Adonan, b: Array, s: float) -> void:
	di_dada(a, b, s, [[168, 0.075, 0.0, 0.03, 0.014], [152, 0.02, 0.006, 0.056, 0.036], [136, -0.045, 0.012, 0.056, 0.044], [116, -0.11, 0.028, 0.026, 0.022]], TERANG, OTOT, 2)
	di_dada(a, b, s, [[126, 0.1, 0.0, 0.03, 0.012], [112, 0.045, 0.006, 0.044, 0.026], [98, -0.02, 0.014, 0.034, 0.024], [92, -0.08, 0.02, 0.014, 0.012]], SEDANG)
	di_dada(a, b, s, [[74, 0.09, 0.0, 0.02, 0.012], [68, 0.02, 0.006, 0.03, 0.02], [58, -0.06, 0.016, 0.018, 0.014]], GELAP)
	di_dada(a, b, s, [[16, 0.13, 0.002, 0.03, 0.012], [15, 0.05, 0.008, 0.036, 0.022], [12, -0.04, 0.006, 0.02, 0.016], [8, -0.1, 0.004, 0.012, 0.01]], TERANG)
	di_dada(a, b, s, [[44, 0.12, 0.0, 0.03, 0.012], [38, 0.04, 0.004, 0.032, 0.018], [22, -0.06, 0.004, 0.014, 0.012]], SEDANG)
	# Lemak di sepanjang pinggir pinggul, dan tali lipat paha.
	di_dada(a, b, s, [[158, 0.088, 0.008, 0.01, 0.01], [130, 0.105, 0.01, 0.015, 0.018], [100, 0.09, 0.01, 0.015, 0.018], [70, 0.06, 0.01, 0.008, 0.01]], PUCAT, LEMAK, 0, LEMAK_UV)
	di_dada(a, b, s, [[72, 0.05, 0.012, 0.006, 0.006], [46, -0.02, 0.014, 0.008, 0.008], [16, -0.095, 0.012, 0.006, 0.006]], PUCAT, LEMAK, 0, TENDON_UV)


# --- Kepala -----------------------------------------------------------------------

const ENGSEL: Vector3 = Vector3(0, -0.012, 0)
const HITAM: Color = Color(0.05, 0.02, 0.03)
## Titik muka sebelah kanan. Kiri memakai cermin, lalu seluruh muka dilelehkan miring.
## a alis, e mata, n hidung, c pipi, m mulut, r dagu; d t b k q dari dahi ke tengkuk.
const MUKA: Dictionary = {
	"d0": Vector3(0, 0.1, -0.078), "d1": Vector3(0.036, 0.098, -0.076), "d2": Vector3(0.068, 0.078, -0.05),
	"t0": Vector3(0, 0.127, -0.02), "t1": Vector3(0.042, 0.12, -0.018), "t2": Vector3(0.076, 0.088, -0.006),
	"b0": Vector3(0, 0.112, 0.055), "b1": Vector3(0.042, 0.104, 0.052), "b2": Vector3(0.074, 0.068, 0.044),
	"k0": Vector3(0, 0.05, 0.096), "k1": Vector3(0.04, 0.044, 0.088), "k2": Vector3(0.07, 0.014, 0.064),
	"q0": Vector3(0, -0.04, 0.08), "q1": Vector3(0.034, -0.044, 0.074), "q2": Vector3(0.058, -0.056, 0.046),
	"a0": Vector3(0, 0.052, -0.108), "a1": Vector3(0.033, 0.058, -0.121), "a2": Vector3(0.064, 0.042, -0.1), "a3": Vector3(0.085, 0.034, -0.046),
	"e0": Vector3(0.015, 0.028, -0.092), "e1": Vector3(0.034, 0.039, -0.097), "e2": Vector3(0.058, 0.024, -0.082), "e3": Vector3(0.064, -0.024, -0.074), "e4": Vector3(0.047, -0.064, -0.08), "e5": Vector3(0.021, -0.034, -0.088),
	"n0": Vector3(0, 0.028, -0.108), "n1": Vector3(0, -0.034, -0.142), "n2": Vector3(0, -0.064, -0.106),
	"c0": Vector3(0.09, -0.004, -0.042), "c1": Vector3(0.086, -0.07, -0.046), "c2": Vector3(0.073, -0.135, -0.05), "c3": Vector3(0.057, -0.195, -0.046),
	"m0": Vector3(0, -0.085, -0.1), "m1": Vector3(0.028, -0.092, -0.094), "m2": Vector3(0.046, -0.125, -0.084), "m3": Vector3(0.043, -0.19, -0.078), "m4": Vector3(0.022, -0.228, -0.084), "m5": Vector3(0, -0.234, -0.086),
	"r1": Vector3(0.053, -0.22, -0.056), "r2": Vector3(0.032, -0.272, -0.086), "r3": Vector3(0, -0.285, -0.094),
	"s0": Vector3(0.084, 0.034, 0.0), "s1": Vector3(0.086, -0.004, 0.004), "s2": Vector3(0.076, -0.07, 0.006), "s3": Vector3(0.062, -0.135, 0.0), "s4": Vector3(0.047, -0.195, -0.012), "s5": Vector3(0.03, -0.232, -0.026)}


static func uv_muka(p: Vector3) -> Vector2:
	return Vector2(0.5 + p.x / 0.21, (0.14 - p.y) / 0.42)


static func bidang(a: Adonan, titik: Array, terang: float = 1.0) -> void:
	var c: Vector3 = Vector3.ZERO
	for p: Vector3 in titik:
		c += p / float(titik.size())
	var w: Color = kali(Color.WHITE, terang)
	for i: int in range(1, titik.size() - 1):
		tiga(a, [titik[0], titik[i], titik[i + 1]], c - Vector3(0, c.y * 0.7, 0.03), [w, w, w], [uv_muka(titik[0]), uv_muka(titik[i]), uv_muka(titik[i + 1])], WAJAH)


static func cermin(v: Vector3, s: float) -> Vector3:
	return Vector3(v.x * s, v.y, v.z)


static func ambil(daftar: String, s: float, titik: Dictionary = MUKA) -> Array:
	var r: Array = []
	for k: String in daftar.split(" "):
		r.append(cermin(titik[k], s))
	return r


## Lubang berbentuk kerucut ke dalam, makin gelap.
static func lubang(a: Adonan, tepi: Array, dasar: Vector3, luar: Vector3, bibir: Color) -> void:
	var c: Vector3 = Vector3.ZERO
	for p: Vector3 in tepi:
		c += p / float(tepi.size())
	for i: int in tepi.size():
		var p: Vector3 = tepi[i]
		var q: Vector3 = tepi[(i + 1) % tepi.size()]
		var pd: Vector3 = p.lerp(dasar, 0.45)
		var qd: Vector3 = q.lerp(dasar, 0.45)
		var ke: Vector3 = c + luar - (p + q) * 0.5
		empat(a, [p, q, qd, pd], ke, [bibir, bibir, HITAM, HITAM], [Vector2(0.1, 0.1), Vector2(0.4, 0.1), Vector2(0.4, 0.6), Vector2(0.1, 0.6)], DALAM)
		tiga(a, [pd, qd, dasar], ke, [HITAM, HITAM, HITAM], [Vector2(0.1, 0.1), Vector2(0.4, 0.1), Vector2(0.2, 0.6)], DALAM)


## Separuh kiri muka lebih melorot daripada kanan, dan ubun-ubunnya penyok.
static func lorot(p: Vector3) -> Vector3:
	var k: float = smoothstep(0.03, -0.05, p.x) * smoothstep(0.08, -0.12, p.y)
	var penyok: float = smoothstep(0.075, 0.0, Vector2(p.x + 0.035, p.z - 0.02).length()) * smoothstep(0.05, 0.12, p.y)
	return (p + Vector3(-0.004 * k + 0.014 * smoothstep(0.0, -0.25, p.y), -0.032 * k - 0.026 * penyok, 0.0)) * 1.06


static func muka(a: Adonan, s: float, titik: Dictionary = MUKA) -> void:
	for d: Array in [["d0 d1 a1 a0", 1.0], ["d1 d2 a2 a1", 0.96], ["d2 a3 a2", 0.85], ["a0 a1 e1 e0", 0.8], ["a0 e0 n0", 0.7], ["a1 a2 e2 e1", 0.8], ["a2 a3 e2", 0.85], ["a3 c0 e3 e2", 0.88], ["c0 c1 e3", 0.88], ["e3 c1 e4", 1.0],
		["n0 e0 e5 n1", 0.95], ["n1 e5 n2", 0.6], ["e5 e4 m1 n2", 1.0], ["n2 m1 m0", 0.8], ["e4 m2 m1", 1.0], ["e4 c1 c2 m2", 0.98], ["m2 c2 c3 m3", 0.85]]:
		bidang(a, ambil(d[0], s, titik), float(d[1]))
	lubang(a, ambil("e0 e1 e2 e3 e4 e5", s, titik), Vector3(0.034 * s, -0.01, -0.035), Vector3(0, 0, -0.1), kali(SEDANG, 0.8))


static func kepala(titik: Dictionary = MUKA) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	for s: float in [-1.0, 1.0]:
		muka(a, s, titik)
		# Batok kosong: serat memanjang dari dahi ke tengkuk.
		var baris: Array = [ambil("d0 d1 d2", s), ambil("t0 t1 t2", s), ambil("b0 b1 b2", s), ambil("k0 k1 k2", s), ambil("q0 q1 q2", s)]
		var tingkat: Array = [Color(0.8, 0.6, 0.58), Color(0.92, 0.74, 0.7), TERANG, SEDANG, GELAP]
		for i: int in 4:
			for j: int in 2:
				var p: Array[Vector3] = [baris[i][j], baris[i][j + 1], baris[i + 1][j + 1], baris[i + 1][j]]
				empat(a, p, (p[0] + p[2]) * 0.5 - Vector3(0, 0.02, 0.01), [tingkat[i], tingkat[i], tingkat[i + 1], tingkat[i + 1]],
					[Vector2(0.5 + 0.22 * j, 0.14 + 0.17 * i), Vector2(0.72 + 0.22 * j, 0.14 + 0.17 * i), Vector2(0.72 + 0.22 * j, 0.31 + 0.17 * i), Vector2(0.5 + 0.22 * j, 0.31 + 0.17 * i)], OTOT)
		# Sisi muka: daging yang jatuh lurus dari pelipis sampai dagu, lalu menyambung ke tengkuk.
		var tepi: Array = ambil("a3 c0 c1 c2 c3 r1", s)
		var dalam: Array = ambil("s0 s1 s2 s3 s4 s5", s)
		for i: int in 5:
			empat(a, [tepi[i], dalam[i], dalam[i + 1], tepi[i + 1]], Vector3(s, 0, 0.1), [Color(0.92, 0.66, 0.62), SEDANG, SEDANG, Color(0.92, 0.66, 0.62)], [Vector2(0.1, float(i) / 5.0), Vector2(0.6, float(i) / 5.0), Vector2(0.6, float(i + 1) / 5.0), Vector2(0.1, float(i + 1) / 5.0)], OTOT)
		for d: String in ["d2 t2 s0 a3", "t2 b2 k2 s0", "s0 k2 q2 s1", "s1 q2 s2"]:
			var p: Array = ambil(d, s)
			empat(a, [p[0], p[1], p[2], p[mini(3, p.size() - 1)]], Vector3(s, 0.1, 0), [GELAP, GELAP, GELAP, GELAP], [Vector2(0.1, 0.1), Vector2(0.5, 0.1), Vector2(0.5, 0.6), Vector2(0.1, 0.6)], DALAM)
		# Otot pelipis dan otot kunyah.
		otot(a, [[Vector3(0.066 * s, 0.092, 0.018), 0.034, 0.01, Vector3(s, 0.6, 0)], [Vector3(0.083 * s, 0.046, 0.0), 0.034, 0.013, Vector3(s, 0.1, 0)], [Vector3(0.086 * s, -0.012, -0.026), 0.013, 0.009, Vector3(s, 0, 0)]], SEDANG)
		otot(a, [[Vector3(0.086 * s, -0.006, -0.024), 0.02, 0.009, Vector3(s, 0, 0)], [Vector3(0.08 * s, -0.075, -0.018), 0.028, 0.016, Vector3(s, 0, 0)], [Vector3(0.056 * s, -0.18, -0.024), 0.018, 0.01, Vector3(s, 0, 0.1)]], TERANG)
	# Mulut: rongga dalam, dan helai daging yang masih menahan sudutnya.
	var tepi_mulut: Array = ambil("m0 m1 m2 m3 m4 m5", 1.0, titik)
	tepi_mulut.append_array(ambil("m4 m3 m2 m1", -1.0, titik))
	lubang(a, tepi_mulut, Vector3(0, -0.15, -0.02), Vector3(0, 0, -0.1), kali(GELAP, 0.8))
	for h: Array in [[-0.034, -0.028, -0.1, -0.215, 0.0042], [0.036, 0.031, -0.108, -0.2, 0.0036], [-0.018, -0.026, -0.092, -0.222, 0.0024]]:
		pipa(a, [Vector3(h[0], h[2], -0.088), Vector3(h[1], lerpf(h[2], h[3], 0.5), -0.077), Vector3(h[0], h[3], -0.076)], [Vector2(h[4], h[4]) * 1.5, h[4] * 0.55, Vector2(h[4], h[4]) * 1.4], 3, [TERANG, UJUNG, TERANG], OTOT, Rect2(0.3, 0.2, 0.3, 0.5))
	bibir(a, true, titik)
	# Tenggorok di belakang mulut.
	pipa(a, [Vector3(0, -0.03, 0.04), Vector3(0, -0.1, 0.03), Vector3(0, -0.17, 0.002), Vector3(0, -0.235, -0.03)], [Vector2(0.056, 0.036), Vector2(0.066, 0.024), Vector2(0.052, 0.018), Vector2(0.026, 0.01)], 7, [INTI])
	leleh(a, lorot)
	return a.jadi()


## Bibir pucat yang tegang mengelilingi mulut. Separuh bawahnya ikut rahang.
static func bibir(a: Adonan, atas: bool, muka_ini: Dictionary = MUKA) -> void:
	var titik: Array = ambil("m3 m2 m1 m0" if atas else "m3 m4 m5", 1.0, muka_ini)
	var kiri: Array = ambil("m1 m2 m3" if atas else "m4 m3", -1.0, muka_ini)
	titik.append_array(kiri)
	var jari: Array = []
	for i: int in titik.size():
		titik[i] = (titik[i] as Vector3) + Vector3(0, 0, -0.003)
		jari.append(0.0062 if i > 0 and i < titik.size() - 1 else 0.004)
	pipa(a, titik, jari, 4, [Color(0.95, 0.66, 0.56)], LEMAK, TENDON_UV, Vector3.FORWARD, 0.4)


## Cabang rahang: dari engsel di depan telinga, turun ke sudutnya, lalu maju ke dagu.
## Tanpa ini dagunya terlihat lepas dari kepala saat mulutnya terbuka.
const CABANG: Array[Vector3] = [Vector3(0.079, -0.006, -0.016), Vector3(0.075, -0.09, -0.016), Vector3(0.062, -0.185, -0.024), Vector3(0.036, -0.25, -0.056), Vector3(0.0, -0.268, -0.068)]

static func rahang(titik: Dictionary = MUKA) -> ArrayMesh:
	var a: Adonan = Adonan.new()
	for s: float in [-1.0, 1.0]:
		var c: Array = []
		for p: Vector3 in CABANG:
			c.append(cermin(p, s))
		pipa(a, c, [Vector2(0.007, 0.015), Vector2(0.009, 0.021), Vector2(0.012, 0.021), Vector2(0.013, 0.014), Vector2(0.012, 0.012)], 5, [SEDANG, TERANG, SEDANG, SEDANG], OTOT, PENUH, Vector3.RIGHT)
	for s: float in [-1.0, 1.0]:
		for d: Array in [["m3 c3 r1", 0.85], ["m3 r1 r2 m4", 0.95], ["m4 r2 r3 m5", 1.0]]:
			bidang(a, ambil(d[0], s, titik), float(d[1]))
		var depan: Array = ambil("c2 c3 r1 r2 r3", s, titik)
		var belakang: Array = [cermin(CABANG[1], s), cermin(CABANG[2], s), cermin(CABANG[3], s) + Vector3(0, 0, 0.012), cermin(CABANG[3], s) + Vector3(-0.014 * s, -0.004, 0.02), Vector3(0, -0.25, -0.03)]
		for i: int in 4:
			var w0: Color = Color(0.92, 0.66, 0.62)
			empat(a, [depan[i], belakang[i], belakang[i + 1], depan[i + 1]], Vector3(s, -0.3 if i < 2 else -1.4, 0), [w0, SEDANG, SEDANG, w0], [Vector2(0.1, float(i) / 4.0), Vector2(0.6, float(i) / 4.0), Vector2(0.6, float(i + 1) / 4.0), Vector2(0.1, float(i + 1) / 4.0)], OTOT)
	bibir(a, false, titik)
	leleh(a, lorot)
	leleh(a, func(p: Vector3) -> Vector3: return p - ENGSEL)
	return a.jadi()


# --- Gerak ------------------------------------------------------------------------

## Letak tangan untuk pose bila pergelangannya harus berada di titik lantai tertentu.
## dunia memakai arah pose: z positif ke depan.
static func raih(p: Array[Vector3], u: Dictionary, s: float, dunia: Vector3) -> Vector3:
	var panggul: Transform3D = Transform3D(Rangka._putar(p[Rangka.PINGGUL_R]), Vector3(0, float(u["tinggi_panggul"]), 0) + Rangka._balik(p[Rangka.PINGGUL]))
	var dada: Transform3D = panggul * Transform3D(Rangka._putar(p[Rangka.BADAN_R]), Vector3(0, float(u["pinggang"]), 0))
	return Rangka._balik(dada.basis.inverse() * (Rangka._balik(dunia) - dada * Vector3(float(u["bahu_x"]) * s, float(u["bahu_y"]), 0)))


## Pose merangkak: kedua tangan diberikan sebagai titik di dunia.
static func rangkak(isi: Dictionary, ka: Vector3, ki: Vector3) -> Array[Vector3]:
	var p: Array[Vector3] = Rangka.tulis(isi)
	p[Rangka.TANGAN_KA] = raih(p, UKURAN, 1.0, ka)
	p[Rangka.TANGAN_KI] = raih(p, UKURAN, -1.0, ki)
	return p


static func rayap(u: float, t: float) -> Array[Vector3]:
	var langkah: Callable = func(o: float, jauh: float, angkat: float) -> Vector2:
		var f: float = fposmod(u + o, 1.0)
		if f < 0.6:
			return Vector2(jauh * (0.5 - f / 0.6), 0.0)
		var b: float = (f - 0.6) / 0.4
		return Vector2(jauh * lerpf(-0.5, 0.5, smoothstep(0.0, 1.0, b)), sin(b * PI) * angkat)
	var ka: Vector2 = langkah.call(0.0, 0.42, 0.22)
	var ki: Vector2 = langkah.call(0.5, 0.42, 0.22)
	var kk: Vector2 = langkah.call(0.45, 0.42, 0.05)
	var kl: Vector2 = langkah.call(0.95, 0.42, 0.1)
	var s: float = sin(u * TAU)
	var c: float = cos(u * TAU)
	return rangkak({
		"pinggul": Vector3(s * 0.03, -0.42 + absf(s) * 0.02, 0.0), "pinggul_r": Vector3(48, -c * 9.0, s * 6.0), "badan": Vector3(47, c * 14.0, -s * 8.0),
		"kepala": Vector3(-84, c * 10.0 + sin(t * 1.3) * 6.0, 10.0 + sin(t * 2.1) * 6.0), "lain": Vector3(0, 0.08 + absf(sin(t * 2.4)) * 0.1, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.33, 0.11 + kk.y, -0.42 + kk.x), "kaki_ki": Vector3(-0.35, 0.07 + kl.y, -0.12 + kl.x), "telapak": Vector3(44, clampf(-kl.x * 60.0, -8, 26), 0)},
		Vector3(0.5, 0.075 + ka.y, 0.6 + ka.x), Vector3(-0.5, 0.075 + ki.y, 0.6 + ki.x))


## Menetes turun dari atas dengan tangan lebih dulu, jatuh rata seperti kain basah. Mukanya
## terangkat lebih dulu dan menatap terus, baru sikunya berdiri satu per satu.
static func datang(u: float, t: float) -> Array[Vector3]:
	return Gerak.deret([[0.0, rangkak({
		"pinggul": Vector3(0, 1.3, 0), "pinggul_r": Vector3(158, 0, 0), "badan": Vector3(20, 0, 0), "kepala": Vector3(-14, 0, 8), "lain": Vector3(0, 0.5, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.1, 3.05, -0.05), "kaki_ki": Vector3(-0.12, 2.9, -0.15), "telapak": Vector3(80, 80, 0)}, Vector3(0.12, 0.86, 0.16), Vector3(-0.1, 0.72, 0.1))], [0.26, rangkak({
		"pinggul": Vector3(0, 0.28, 0), "pinggul_r": Vector3(150, 0, 0), "badan": Vector3(16, 10, 0), "kepala": Vector3(-30, 0, 14), "lain": Vector3(0, 0.5, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.14, 2.05, -0.2), "kaki_ki": Vector3(-0.16, 1.85, -0.35), "telapak": Vector3(80, 80, 0)}, Vector3(0.3, 0.07, 0.4), Vector3(-0.26, 0.07, 0.3))], [0.4, rangkak({
		"pinggul": Vector3(0, -0.84, -0.1), "pinggul_r": Vector3(92, 0, 0), "badan": Vector3(-8, 0, 8), "kepala": Vector3(-74, 10, 24), "lain": Vector3(0, 0.6, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.42, 0.08, -0.72), "kaki_ki": Vector3(-0.46, 0.08, -0.62), "telapak": Vector3(80, 80, 0)}, Vector3(0.86, 0.06, 0.86), Vector3(-0.92, 0.06, 0.62))], [0.5, rangkak({
		"pinggul": Vector3(0, -0.85, -0.1), "pinggul_r": Vector3(92, 0, 0), "badan": Vector3(-6, 0, 4), "kepala": Vector3(-78, 6, 34), "lain": Vector3(0, 0.6, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.42, 0.08, -0.72), "kaki_ki": Vector3(-0.46, 0.08, -0.62), "telapak": Vector3(80, 80, 0)}, Vector3(0.84, 0.06, 0.8), Vector3(-0.9, 0.06, 0.6))], [0.66, rangkak({
		"pinggul": Vector3(0, -0.72, -0.12), "pinggul_r": Vector3(72, 10, 6), "badan": Vector3(4, 10, 16), "kepala": Vector3(-88, 4, 20), "lain": Vector3(0, 0.3, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.36, 0.09, -0.66), "kaki_ki": Vector3(-0.4, 0.08, -0.4), "telapak": Vector3(70, 40, 0)}, Vector3(0.44, 0.07, 0.44), Vector3(-0.8, 0.06, 0.66))], [0.82, rangkak({
		"pinggul": Vector3(0, -0.56, -0.06), "pinggul_r": Vector3(66, -6, -4), "badan": Vector3(38, -8, -6), "kepala": Vector3(-92, 0, -14), "lain": Vector3(0, 0.2, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.28, 0.09, -0.52), "kaki_ki": Vector3(-0.3, 0.07, -0.2), "telapak": Vector3(50, 16, 0)}, Vector3(0.46, 0.07, 0.6), Vector3(-0.44, 0.07, 0.46))], [1.0, rayap(0.0, t)]], u)


## Merendah sampai kedua siku lebih tinggi dari punggung, lalu melompat menerkam.
static func terkam(u: float, t: float) -> Array[Vector3]:
	var rendah: Array[Vector3] = rangkak({
		"pinggul": Vector3(0, -0.31, -0.34), "pinggul_r": Vector3(70, 0, 0), "badan": Vector3(48, 0, 0), "kepala": Vector3(-124, 0, 0), "lain": Vector3(0, 0.55, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.26, 0.12, -0.52), "kaki_ki": Vector3(-0.28, 0.12, -0.46), "telapak": Vector3(42, 42, 0)}, Vector3(0.46, 0.075, 0.34), Vector3(-0.46, 0.075, 0.34))
	return Gerak.deret([[0.0, rayap(0.0, t)], [0.7, rendah], [1.0, rangkak({
		"pinggul": Vector3(0, -0.32, -0.4), "pinggul_r": Vector3(71, 0, 0), "badan": Vector3(48, 0, 0), "kepala": Vector3(-128, 0, 0), "lain": Vector3(0, 0.7, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.26, 0.13, -0.56), "kaki_ki": Vector3(-0.28, 0.13, -0.5), "telapak": Vector3(48, 48, 0)}, Vector3(0.46, 0.075, 0.28), Vector3(-0.46, 0.075, 0.28))], [1.3, rangkak({
		"pinggul": Vector3(0, -0.06, 0.3), "pinggul_r": Vector3(64, 0, 0), "badan": Vector3(16, 0, 0), "kepala": Vector3(-70, 0, 0), "lain": Vector3(0, 0.8, 1), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.16, 0.84, -0.55), "kaki_ki": Vector3(-0.2, 0.62, -0.53), "telapak": Vector3(84, 84, 1)}, Vector3(0.36, 1.1, 1.62), Vector3(-0.42, 0.9, 1.66))], [1.7, rangkak({
		"pinggul": Vector3(0, -0.4, 0.34), "pinggul_r": Vector3(62, 0, 0), "badan": Vector3(44, 0, 0), "kepala": Vector3(-88, 0, 0), "lain": Vector3(0, 0.3, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.22, 0.14, -0.3), "kaki_ki": Vector3(-0.24, 0.12, -0.2), "telapak": Vector3(60, 50, 0)}, Vector3(0.24, 0.07, 1.22), Vector3(-0.26, 0.07, 1.24))], [2.1, rangkak({
		"pinggul": Vector3(0, -0.46, 0.2), "pinggul_r": Vector3(60, 0, 0), "badan": Vector3(54, 0, 0), "kepala": Vector3(-84, 0, 10), "lain": Vector3(0, 0.15, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.24, 0.12, -0.32), "kaki_ki": Vector3(-0.26, 0.08, -0.12), "telapak": Vector3(50, 20, 0)}, Vector3(0.3, 0.07, 1.0), Vector3(-0.32, 0.07, 1.02))], [3.0, rayap(0.0, t)]], u)


## Tangan kanan diangkat tinggi ke belakang, lalu menyapu mendatar di depan muka.
static func cakar(u: float, t: float) -> Array[Vector3]:
	return Gerak.deret([[0.0, rayap(0.0, t)], [0.75, rangkak({
		"pinggul": Vector3(-0.08, -0.34, -0.12), "pinggul_r": Vector3(42, -20, 8), "badan": Vector3(44, -26, 14), "kepala": Vector3(-78, 34, -22), "lain": Vector3(0, 0.5, 0.8), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.26, 0.09, -0.4), "kaki_ki": Vector3(-0.28, 0.07, 0.06), "telapak": Vector3(34, 0, 0)}, Vector3(0.8, 1.06, 0.4), Vector3(-0.46, 0.075, 0.6))], [1.0, rangkak({
		"pinggul": Vector3(-0.1, -0.32, -0.16), "pinggul_r": Vector3(40, -24, 10), "badan": Vector3(40, -32, 16), "kepala": Vector3(-74, 42, -30), "lain": Vector3(0, 0.65, 1), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.26, 0.09, -0.44), "kaki_ki": Vector3(-0.28, 0.07, 0.06), "telapak": Vector3(36, 0, 0)}, Vector3(0.92, 1.24, 0.3), Vector3(-0.44, 0.075, 0.62))], [1.3, rangkak({
		"pinggul": Vector3(0, -0.4, 0.06), "pinggul_r": Vector3(54, 4, -2), "badan": Vector3(48, 10, -4), "kepala": Vector3(-90, -8, 6), "lain": Vector3(0, 0.7, 0.9), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.24, 0.12, -0.46), "kaki_ki": Vector3(-0.28, 0.07, 0.04), "telapak": Vector3(50, 0, 0)}, Vector3(0.24, 0.34, 1.36), Vector3(-0.48, 0.075, 0.46))], [1.7, rangkak({
		"pinggul": Vector3(0.04, -0.44, 0.08), "pinggul_r": Vector3(56, 26, -8), "badan": Vector3(52, 30, -12), "kepala": Vector3(-92, -44, 16), "lain": Vector3(0, 0.4, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.22, 0.12, -0.46), "kaki_ki": Vector3(-0.3, 0.07, 0.0), "telapak": Vector3(52, 8, 0)}, Vector3(-0.62, 0.22, 0.9), Vector3(-0.62, 0.075, 0.24))], [2.2, rangkak({
		"pinggul": Vector3(0.03, -0.44, 0.06), "pinggul_r": Vector3(56, 20, -6), "badan": Vector3(54, 24, -8), "kepala": Vector3(-96, -36, 14), "lain": Vector3(0, 0.2, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.22, 0.12, -0.46), "kaki_ki": Vector3(-0.3, 0.07, 0.0), "telapak": Vector3(52, 8, 0)}, Vector3(-0.36, 0.09, 0.98), Vector3(-0.6, 0.075, 0.26))], [3.0, rayap(0.0, t)]], u)


## Pose yang sama dengan kiri dan kanan ditukar.
static func tukar_sisi(p: Array[Vector3]) -> Array[Vector3]:
	var q: Array[Vector3] = p.duplicate()
	for i: int in [Rangka.PINGGUL_R, Rangka.BADAN_R, Rangka.KEPALA_R]:
		q[i] = Vector3(p[i].x, -p[i].y, -p[i].z)
	for i: Vector2i in [Vector2i(Rangka.PINGGUL, Rangka.PINGGUL), Vector2i(Rangka.BILAH, Rangka.BILAH), Vector2i(Rangka.TANGAN_KA, Rangka.TANGAN_KI), Vector2i(Rangka.TANGAN_KI, Rangka.TANGAN_KA), Vector2i(Rangka.KAKI_KA, Rangka.KAKI_KI), Vector2i(Rangka.KAKI_KI, Rangka.KAKI_KA)]:
		q[i.x] = Vector3(-p[i.y].x, p[i.y].y, p[i.y].z)
	q[Rangka.TELAPAK] = Vector3(p[Rangka.TELAPAK].y, p[Rangka.TELAPAK].x, p[Rangka.LAIN].z)
	q[Rangka.LAIN].z = p[Rangka.TELAPAK].z
	return q


## Cakaran kedua memakai tangan kiri. Awal dan akhirnya dibaurkan ke langkah biasa, karena
## langkah itu sendiri tidak setangkup.
static func cakar_balik(u: float, t: float) -> Array[Vector3]:
	var balik: float = smoothstep(0.0, 0.5, u) * (1.0 - smoothstep(2.4, 3.0, u))
	return Rangka.campur(rayap(0.0, t), tukar_sisi(cakar(u, t)), balik)


## Mengintip: badan menahan napas, hanya kepalanya yang miring terlalu jauh.
static func diam(t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.4)
	var intip: float = smoothstep(-0.3, 0.9, sin(t * 0.7))
	return rangkak({
		"pinggul": Vector3(-0.03, -0.47 + n * 0.008, -0.1), "pinggul_r": Vector3(52, 12, 4), "badan": Vector3(48 + n * 1.5, -10, 6), "kepala": Vector3(-88, -6, lerpf(34, 64, intip)), "lain": Vector3(0, 0.12 + intip * 0.22, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.34, 0.12, -0.5), "kaki_ki": Vector3(-0.38, 0.07, -0.06), "telapak": Vector3(46, 0, 0)}, Vector3(0.42, 0.075, 0.42), Vector3(-0.4, 0.075 + maxf(0.0, n) * 0.03, 0.82))


static func limbung(t: float) -> Array[Vector3]:
	var a: float = sin(t * 5.0)
	var b: float = sin(t * 7.0 + 1.0)
	return rangkak({
		"pinggul": Vector3(0.05 + a * 0.03, -0.5, -0.14), "pinggul_r": Vector3(44, 14 + b * 5.0, 14), "badan": Vector3(50 + a * 6.0, -18, 26 + b * 6.0), "kepala": Vector3(-64, 10, 36 + a * 18.0), "lain": Vector3(0, 0.6 + b * 0.15, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.34, 0.1, -0.3), "kaki_ki": Vector3(-0.24, 0.08, -0.42), "telapak": Vector3(30, 40, 0)}, Vector3(0.52, 0.62 + b * 0.06, 0.62), Vector3(-0.66, 0.07, 0.34))


## Merangkak sambil memegang pedang. bilah: arah pedangnya menurut dunia.
static func _berpedang(isi: Dictionary, ka: Vector3, ki: Vector3, bilah: Vector3) -> Array[Vector3]:
	var p: Array[Vector3] = rangkak(isi, ka, ki)
	p[Rangka.BILAH] = Rangka._balik((Rangka._putar(p[Rangka.PINGGUL_R]) * Rangka._putar(p[Rangka.BADAN_R])).inverse() * Rangka._balik(bilah))
	return p


## Sapuan pedang setinggi betis, dari kanan belakang ke kiri. Badannya tetap rapat ke lantai
## karena ia tidak punya kaki untuk berdiri.
static func sapu(u: float, t: float) -> Array[Vector3]:
	return Gerak.deret([[0.0, rayap(0.0, t)], [0.7, _berpedang({
		"pinggul": Vector3(-0.06, -0.42, -0.1), "pinggul_r": Vector3(48, -22, 6), "badan": Vector3(46, -24, 10), "kepala": Vector3(-84, 38, -14), "lain": Vector3(0, 0.4, 0),
		"kaki_ka": Vector3(0.28, 0.1, -0.44), "kaki_ki": Vector3(-0.32, 0.07, 0.02), "telapak": Vector3(40, 0, 0)}, Vector3(0.92, 0.4, -0.02), Vector3(-0.44, 0.075, 0.62), Vector3(0.72, 0.0, -0.7))], [1.0, _berpedang({
		"pinggul": Vector3(-0.08, -0.41, -0.14), "pinggul_r": Vector3(46, -28, 8), "badan": Vector3(44, -32, 12), "kepala": Vector3(-82, 48, -20), "lain": Vector3(0, 0.6, 0),
		"kaki_ka": Vector3(0.28, 0.1, -0.46), "kaki_ki": Vector3(-0.32, 0.07, 0.02), "telapak": Vector3(42, 0, 0)}, Vector3(0.92, 0.42, -0.12), Vector3(-0.42, 0.075, 0.64), Vector3(0.56, 0.02, -0.83))], [1.4, _berpedang({
		"pinggul": Vector3(0, -0.45, 0.04), "pinggul_r": Vector3(52, 2, -2), "badan": Vector3(50, 6, -4), "kepala": Vector3(-92, -6, 4), "lain": Vector3(0, 0.75, 0),
		"kaki_ka": Vector3(0.26, 0.12, -0.46), "kaki_ki": Vector3(-0.32, 0.07, 0.0), "telapak": Vector3(48, 0, 0)}, Vector3(0.36, 0.3, 1.0), Vector3(-0.5, 0.075, 0.5), Vector3(0.12, -0.12, 0.98))], [1.9, _berpedang({
		"pinggul": Vector3(0.05, -0.46, 0.06), "pinggul_r": Vector3(52, 26, -8), "badan": Vector3(50, 30, -12), "kepala": Vector3(-88, -48, 14), "lain": Vector3(0, 0.45, 0),
		"kaki_ka": Vector3(0.24, 0.12, -0.46), "kaki_ki": Vector3(-0.34, 0.07, -0.02), "telapak": Vector3(50, 6, 0)}, Vector3(-0.4, 0.32, 0.8), Vector3(-0.62, 0.075, 0.2), Vector3(-0.98, -0.1, 0.1))], [2.4, _berpedang({
		"pinggul": Vector3(0.05, -0.46, 0.05), "pinggul_r": Vector3(52, 22, -6), "badan": Vector3(52, 26, -10), "kepala": Vector3(-90, -40, 12), "lain": Vector3(0, 0.25, 0),
		"kaki_ka": Vector3(0.24, 0.12, -0.46), "kaki_ki": Vector3(-0.34, 0.07, -0.02), "telapak": Vector3(50, 6, 0)}, Vector3(-0.42, 0.26, 0.76), Vector3(-0.62, 0.075, 0.22), Vector3(-0.96, -0.12, -0.2))], [3.0, rayap(0.0, t)]], u)


## Mengumpulkan napas rapat ke lantai, lalu dadanya terangkat dan mulutnya menganga.
static func jerit(u: float, t: float) -> Array[Vector3]:
	var getar: float = sin(t * 47.0) * 2.4
	var tegak: Callable = func(g: float) -> Array[Vector3]:
		return rangkak({
			"pinggul": Vector3(0, -0.52, -0.16), "pinggul_r": Vector3(24, 0, 0), "badan": Vector3(6, 0, g), "kepala": Vector3(-46 + g, g, g), "lain": Vector3(0, 1.15, 0), "bilah": Vector3(0, -1, 0),
			"kaki_ka": Vector3(0.36, 0.1, -0.5), "kaki_ki": Vector3(-0.4, 0.08, -0.34), "telapak": Vector3(40, 30, 0)}, Vector3(0.56, 0.075, 0.42), Vector3(-0.58, 0.075, 0.4))
	return Gerak.deret([[0.0, rayap(0.0, t)], [0.62, rangkak({
		"pinggul": Vector3(0, -0.5, -0.12), "pinggul_r": Vector3(58, 0, 0), "badan": Vector3(56, 0, 0), "kepala": Vector3(-60, 0, 20), "lain": Vector3(0, 0.1, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.32, 0.12, -0.5), "kaki_ki": Vector3(-0.36, 0.07, -0.3), "telapak": Vector3(46, 20, 0)}, Vector3(0.5, 0.075, 0.5), Vector3(-0.5, 0.075, 0.52))], [1.0, tegak.call(getar)], [2.3, tegak.call(-getar)], [3.0, rayap(0.0, t)]], u)


## Mengangkat sesuatu dari lantai dan mendekapnya.
static func pungut(u: float, t: float) -> Array[Vector3]:
	var raup: Array[Vector3] = rangkak({
		"pinggul": Vector3(0, -0.44, -0.02), "pinggul_r": Vector3(52, 4, 0), "badan": Vector3(54, 8, -4), "kepala": Vector3(-74, -10, 10), "lain": Vector3(0, 0.5, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.32, 0.11, -0.44), "kaki_ki": Vector3(-0.34, 0.07, -0.2), "telapak": Vector3(44, 0, 0)}, Vector3(0.14, 0.1, 1.12), Vector3(-0.3, 0.075, 0.9))
	var dekap: Array[Vector3] = rangkak({
		"pinggul": Vector3(0, -0.46, -0.1), "pinggul_r": Vector3(40, -4, 0), "badan": Vector3(30, -8, 6), "kepala": Vector3(-30, 14, 24), "lain": Vector3(0, 0.2, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.34, 0.11, -0.46), "kaki_ki": Vector3(-0.36, 0.07, -0.24), "telapak": Vector3(44, 0, 0)}, Vector3(-0.02, 0.62, 0.62), Vector3(-0.44, 0.075, 0.5))
	return Gerak.deret([[0.0, rayap(0.0, t)], [0.45, raup], [1.0, dekap]], u)


## Satu tarikan panjang, lalu lepas. Dipakai kedua bentuknya untuk menarik jeruji gerbang.
static func tarikan(t: float) -> float:
	var u: float = fposmod(t / 4.6, 1.0)
	return smoothstep(0.12, 0.34, u) * (1.0 - smoothstep(0.52, 0.62, u))


## Tanpa tulang ia cuma bisa bergantung di jeruji gerbang dan menariknya dari bawah.
static func coba(t: float) -> Array[Vector3]:
	var s: float = tarikan(t)
	var g: float = sin(t * 31.0) * 0.014 * s
	return rangkak({
		"pinggul": Vector3(0, -0.56 - 0.05 * s, -0.12 - 0.16 * s), "pinggul_r": Vector3(26, 0, 3), "badan": Vector3(12.0 - 20.0 * s, 0, -3), "kepala": Vector3(-30.0 - 14.0 * s, 0, 14.0 * sin(t * 0.6)), "lain": Vector3(0, 0.14 + 0.6 * s, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.32, 0.1, -0.5), "kaki_ki": Vector3(-0.36, 0.08, -0.36), "telapak": Vector3(50, 40, 0)}, Vector3(0.28 + g, 1.12, 0.82), Vector3(-0.24 + g, 0.9, 0.84))


## Mendorong badannya tegak di atas kaki yang kosong. Lututnya melipat ke arah yang salah,
## lalu semuanya jatuh sekaligus.
static func coba_berdiri(u: float, t: float) -> Array[Vector3]:
	var getar: float = sin(t * 37.0) * 2.2
	var tegak: Callable = func(g: float) -> Array[Vector3]:
		return rangkak({
			"pinggul": Vector3(0.03, -0.14, 0.0), "pinggul_r": Vector3(8.0 + g, 0, -5), "badan": Vector3(10.0 - g, 0, -7.0 + g), "kepala": Vector3(-24, 0, 18.0 + g), "lain": Vector3(0, 0.75, 0), "bilah": Vector3(0, -1, 0),
			"kaki_ka": Vector3(0.16, 0.08, 0.04), "kaki_ki": Vector3(-0.18, 0.08, -0.02)}, Vector3(0.62, 1.16, 0.3), Vector3(-0.6, 1.02, 0.36))
	var rata: Array[Vector3] = rangkak({
		"pinggul": Vector3(0.06, -0.84, -0.12), "pinggul_r": Vector3(90, 6, 0), "badan": Vector3(-4, 0, 10), "kepala": Vector3(-60, 10, 34), "lain": Vector3(0, 0.7, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.44, 0.08, -0.66), "kaki_ki": Vector3(-0.44, 0.08, -0.6), "telapak": Vector3(80, 80, 0)}, Vector3(0.84, 0.06, 0.84), Vector3(-0.86, 0.06, 0.66))
	return Gerak.deret([[0.0, rayap(0.0, t)], [0.2, rangkak({
		"pinggul": Vector3(0, -0.34, -0.06), "pinggul_r": Vector3(46, 0, 5), "badan": Vector3(38, 0, 4), "kepala": Vector3(-70, 0, 12), "lain": Vector3(0, 0.3, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.22, 0.08, -0.08), "kaki_ki": Vector3(-0.24, 0.08, 0.08), "telapak": Vector3(20, 10, 0)}, Vector3(0.36, 0.08, 0.42), Vector3(-0.36, 0.08, 0.44))], [0.38, tegak.call(getar)], [0.5, tegak.call(-getar)], [0.6, rata], [0.86, rata], [1.0, rayap(0.0, t)]], u)


## Gemetar tangan yang terulur, dalam meter. Dipakai kedua bentuknya.
static func gemetar(t: float) -> Vector3:
	return Vector3(sin(t * 23.0), sin(t * 31.0 + 1.0), sin(t * 27.0 + 2.0)) * 0.02


## Berhenti bertarung: jatuh duduk di atas kakinya sendiri dengan kedua tangan di lantai, lalu
## satu tangannya terulur dan gemetar. u: 0 baru turun, 1 tangannya sudah sampai.
static func berlutut(u: float, t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.5)
	var turun: Array[Vector3] = rangkak({
		"pinggul": Vector3(0, -0.66, -0.12), "pinggul_r": Vector3(30, 0, 0), "badan": Vector3(42.0 + n, -4, 4), "kepala": Vector3(-18.0 + n, 4, 14), "lain": Vector3(0, 0.3, 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.36, 0.1, -0.34), "kaki_ki": Vector3(-0.38, 0.08, -0.3), "telapak": Vector3(50, 40, 0)}, Vector3(0.46, 0.075, 0.42), Vector3(-0.42, 0.075, 0.48))
	var ulur: Array[Vector3] = rangkak({
		"pinggul": Vector3(0, -0.66, -0.12), "pinggul_r": Vector3(24, 0, 0), "badan": Vector3(20.0 + n, -8, 0), "kepala": Vector3(-46.0 + n, 6, 8), "lain": Vector3(0, 0.1 + 0.05 * maxf(0.0, n), 0), "bilah": Vector3(0, -1, 0),
		"kaki_ka": Vector3(0.36, 0.1, -0.34), "kaki_ki": Vector3(-0.38, 0.08, -0.3), "telapak": Vector3(50, 40, 0.85)}, Vector3(0.44, 0.075, 0.36), Vector3(-0.28, 0.66 + 0.015 * n, 1.12) + gemetar(t))
	return Rangka.campur(turun, ulur, smoothstep(0.0, 1.0, u))


static func gerak(keadaan: String, u: float, t: float) -> Array[Vector3]:
	match keadaan:
		"coba":
			return coba(t)
		"coba_berdiri":
			return coba_berdiri(u, t)
		"berlutut":
			return berlutut(u, t)
		"datang":
			return datang(u, t)
		"terkam":
			return terkam(u, t)
		"cakar":
			return cakar(u, t)
		"cakar_balik":
			return cakar_balik(u, t)
		"diam":
			return diam(t)
		"sapu":
			return sapu(u, t)
		"jerit":
			return jerit(u, t)
		"ambil":
			return pungut(u, t)
		"limbung":
			return limbung(t)
	return rayap(u, t)
