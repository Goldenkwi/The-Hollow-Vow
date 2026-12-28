extends RefCounted
## Semua pose. Tiap fungsi mengembalikan pose untuk satu saat; Rangka yang menghaluskan.
## Letak tangan dihitung dari bahunya, letak kaki dari lantai, dan z positif ke depan.

const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")


## Deret kunci [waktu, pose]. Waktu di antaranya dicampur.
static func deret(kunci: Array, t: float) -> Array[Vector3]:
	for i: int in kunci.size() - 1:
		if t < float(kunci[i + 1][0]):
			var u: float = clampf((t - float(kunci[i][0])) / (float(kunci[i + 1][0]) - float(kunci[i][0])), 0.0, 1.0)
			return Rangka.campur(kunci[i][1], kunci[i + 1][1], u)
	return kunci[kunci.size() - 1][1]


static func siaga(t: float) -> Array[Vector3]:
	var n: float = sin(t * 2.6)
	return Rangka.tulis({
		"pinggul": Vector3(0.0, -0.06 + n * 0.008, 0.0), "pinggul_r": Vector3(4, -16, 0), "badan": Vector3(9 + n * 1.5, -6, 0), "kepala": Vector3(-6, 20, sin(t * 0.9) * 4.0),
		"ka": Vector3(0.1, -0.44, 0.24 + n * 0.01), "ki": Vector3(-0.1, -0.46, 0.18), "bilah": Vector3(-0.35, -0.5, 1.0),
		"kaki_ka": Vector3(0.17, 0.075, -0.13), "kaki_ki": Vector3(-0.13, 0.075, 0.17)})


## fase 0..1 satu putaran dua langkah. cepat 0..1 membedakan jalan dan lari.
static func lari(fase: float, cepat: float) -> Array[Vector3]:
	var kaki: Callable = func(o: float) -> Vector3:
		var u: float = fposmod(fase + o, 1.0)
		var jauh: float = lerpf(0.24, 0.52, cepat)
		if u < 0.42:
			var a: float = u / 0.42
			return Vector3(0.0, 0.075 + maxf(0.0, a - 0.7) * 0.25 * cepat, jauh * (0.8 - a * 1.9))
		var b: float = (u - 0.42) / 0.58
		return Vector3(0.0, 0.075 + sin(b * PI) * lerpf(0.14, 0.44, cepat) + (1.0 - b) * 0.08 * cepat, jauh * lerpf(-1.1, 0.8, smoothstep(0.0, 1.0, b)))
	var ka: Vector3 = kaki.call(0.0)
	var ki: Vector3 = kaki.call(0.5)
	var s: float = sin(fase * TAU)
	var naik: float = absf(cos(fase * TAU)) * 0.075 * cepat
	return Rangka.tulis({
		"pinggul": Vector3(0.0, -0.075 + naik, 0.02), "pinggul_r": Vector3(14.0 * cepat, s * 15.0, s * 4.0), "badan": Vector3(lerpf(7, 24, cepat), -s * 27.0, -s * 4.0), "kepala": Vector3(-28.0 * cepat, s * 12.0, 0),
		"ka": Vector3(0.14, -0.34 + absf(s) * 0.05, -0.08 - s * 0.22), "ki": Vector3(-0.1, -0.27 + absf(s) * 0.06, 0.1 + s * 0.36), "bilah": Vector3(0.45, -0.22 - s * 0.12, -1.0),
		"kaki_ka": Vector3(0.09, ka.y, ka.z), "kaki_ki": Vector3(-0.09, ki.y, ki.z),
		"telapak": Vector3(clampf(-ka.z * 70.0, -20, 55), clampf(-ki.z * 70.0, -20, 55), 0)})


static func lompat(naik: float) -> Array[Vector3]:
	# naik 1 = baru meninggalkan lantai, 0 = puncak, -1 = jatuh cepat.
	var atas: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, 0.02, 0), "pinggul_r": Vector3(6, -10, 0), "badan": Vector3(6, -8, 0), "kepala": Vector3(-14, 8, 0),
		"ka": Vector3(0.24, -0.2, -0.22), "ki": Vector3(-0.2, 0.22, 0.32), "bilah": Vector3(0.7, -0.3, -1.0),
		"kaki_ka": Vector3(0.1, 0.62, 0.32), "kaki_ki": Vector3(-0.09, 0.06, -0.2), "telapak": Vector3(10, 60, 0)})
	var puncak: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, 0.04, 0), "pinggul_r": Vector3(12, 0, 0), "badan": Vector3(12, 0, 0), "kepala": Vector3(-14, 0, 0),
		"ka": Vector3(0.36, 0.02, -0.02), "ki": Vector3(-0.38, 0.06, 0.06), "bilah": Vector3(0.8, 0.35, -0.6),
		"kaki_ka": Vector3(0.13, 0.5, 0.2), "kaki_ki": Vector3(-0.12, 0.38, -0.12), "telapak": Vector3(30, 45, 0)})
	var jatuh: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, 0.02, 0), "pinggul_r": Vector3(-4, 0, 0), "badan": Vector3(-3, 6, 0), "kepala": Vector3(16, 0, 0), "lain": Vector3(0, 0.3, 0),
		"ka": Vector3(0.36, 0.3, 0.02), "ki": Vector3(-0.38, 0.32, 0.04), "bilah": Vector3(0.6, 1.0, -0.4),
		"kaki_ka": Vector3(0.16, 0.24, 0.16), "kaki_ki": Vector3(-0.17, 0.12, -0.1), "telapak": Vector3(18, 35, 0)})
	return Rangka.campur(puncak, atas, naik) if naik > 0.0 else Rangka.campur(puncak, jatuh, minf(1.0, -naik))


static func salto() -> Array[Vector3]:
	return Rangka.tulis({
		"pinggul_r": Vector3(18, 0, 0), "badan": Vector3(42, 0, 0), "kepala": Vector3(28, 0, 0), "ka": Vector3(0.05, -0.34, 0.26), "ki": Vector3(-0.02, -0.36, 0.28), "bilah": Vector3(1.0, 0.1, 0.1),
		"kaki_ka": Vector3(0.11, 0.62, 0.22), "kaki_ki": Vector3(-0.11, 0.58, 0.2), "telapak": Vector3(40, 40, 0)})


static func mendarat() -> Array[Vector3]:
	return Rangka.tulis({
		"pinggul": Vector3(0, -0.36, -0.06), "pinggul_r": Vector3(22, -14, 0), "badan": Vector3(30, 0, 0), "kepala": Vector3(-34, 8, 0),
		"ka": Vector3(0.24, -0.22, -0.22), "ki": Vector3(0.02, -0.5, 0.18), "bilah": Vector3(0.8, 0.1, -1.0),
		"kaki_ka": Vector3(0.18, 0.075, -0.2), "kaki_ki": Vector3(-0.17, 0.075, 0.22), "telapak": Vector3(35, 0, 0)})


static func dash() -> Array[Vector3]:
	return Rangka.tulis({
		"pinggul": Vector3(0, -0.3, 0.1), "pinggul_r": Vector3(34, -28, 0), "badan": Vector3(26, -14, 0), "kepala": Vector3(-46, 34, 0),
		"ka": Vector3(0.2, -0.12, -0.44), "ki": Vector3(-0.06, -0.2, 0.44), "bilah": Vector3(0.25, 0.12, -1.0),
		"kaki_ka": Vector3(0.12, 0.16, -0.72), "kaki_ki": Vector3(-0.1, 0.12, 0.42), "telapak": Vector3(70, -8, 0)})


static func tangkis(t: float) -> Array[Vector3]:
	return Rangka.tulis({
		"pinggul": Vector3(0, -0.13, -0.05), "pinggul_r": Vector3(0, -30, 0), "badan": Vector3(4, 10, 0), "kepala": Vector3(0, 18, 0), "lain": Vector3(1.0, 0, 0),
		"ka": Vector3(-0.1, -0.06 + minf(t, 1.0) * 0.03, 0.4), "bilah": Vector3(-0.85, 0.75, 0.1),
		"kaki_ka": Vector3(0.2, 0.075, -0.28), "kaki_ki": Vector3(-0.13, 0.075, 0.22), "telapak": Vector3(20, 0, 0)})


static func luka() -> Array[Vector3]:
	return Rangka.tulis({
		"pinggul": Vector3(0, -0.08, -0.12), "pinggul_r": Vector3(-14, 10, 0), "badan": Vector3(-26, 18, 6), "kepala": Vector3(-22, -10, 14), "lain": Vector3(0, 0.45, 0),
		"ka": Vector3(0.4, -0.02, 0.12), "ki": Vector3(-0.38, 0.12, 0.16), "bilah": Vector3(0.8, 0.5, 0.3),
		"kaki_ka": Vector3(0.14, 0.2, 0.26), "kaki_ki": Vector3(-0.14, 0.075, -0.16), "telapak": Vector3(-20, 0, 0)})


static func panjat(u: float) -> Array[Vector3]:
	return Rangka.campur(Rangka.tulis({
		"pinggul": Vector3(0, -0.05, -0.05), "badan": Vector3(4, 0, 0), "kepala": Vector3(-24, 0, 0), "ka": Vector3(0.0, 0.42, 0.26), "ki": Vector3(0.0, 0.44, 0.28), "bilah": Vector3(0.3, 0.2, 1.0),
		"kaki_ka": Vector3(0.1, 0.42, 0.2), "kaki_ki": Vector3(-0.1, 0.1, 0.02), "telapak": Vector3(20, 40, 0)}), Rangka.tulis({
		"pinggul": Vector3(0, -0.3, 0.0), "pinggul_r": Vector3(24, 0, 0), "badan": Vector3(34, 0, 0), "kepala": Vector3(-30, 0, 0), "ka": Vector3(0.06, -0.46, 0.14), "ki": Vector3(-0.06, -0.46, 0.16), "bilah": Vector3(0.8, 0.0, 0.8),
		"kaki_ka": Vector3(0.14, 0.12, 0.26), "kaki_ki": Vector3(-0.12, 0.1, -0.26), "telapak": Vector3(0, 50, 0)}), u)


## Tebasan. u: 0..1 ancang-ancang, 1..2 bilah lewat, 2..3 pemulihan.
static func tebas(nomor: int, u: float) -> Array[Vector3]:
	match nomor:
		0:
			return deret([[0.0, siaga(0)], [0.75, Rangka.tulis({
				"pinggul": Vector3(0, -0.12, -0.06), "pinggul_r": Vector3(2, -38, 0), "badan": Vector3(6, -44, 0), "kepala": Vector3(0, 62, 0), "ka": Vector3(0.24, 0.34, -0.16), "ki": Vector3(-0.02, -0.12, 0.4), "bilah": Vector3(0.75, 1.0, -0.6),
				"kaki_ka": Vector3(0.18, 0.075, -0.28), "kaki_ki": Vector3(-0.12, 0.075, 0.18), "telapak": Vector3(10, 0, 0)})], [1.45, Rangka.tulis({
				"pinggul": Vector3(0, -0.17, 0.08), "pinggul_r": Vector3(6, 8, 0), "badan": Vector3(12, 14, 0), "kepala": Vector3(-6, -14, 0), "ka": Vector3(0.04, 0.04, 0.5), "ki": Vector3(-0.26, -0.24, -0.06), "bilah": Vector3(0.3, 0.35, 1.0),
				"kaki_ka": Vector3(0.16, 0.12, -0.42), "kaki_ki": Vector3(-0.12, 0.075, 0.38), "telapak": Vector3(45, 0, 0)})], [2.0, Rangka.tulis({
				"pinggul": Vector3(0, -0.18, 0.1), "pinggul_r": Vector3(6, 34, 0), "badan": Vector3(14, 46, 0), "kepala": Vector3(-6, -60, 0), "ka": Vector3(-0.3, -0.32, 0.3), "ki": Vector3(-0.3, -0.2, -0.24), "bilah": Vector3(-1.0, -0.62, 0.12),
				"kaki_ka": Vector3(0.14, 0.13, -0.42), "kaki_ki": Vector3(-0.12, 0.075, 0.38), "telapak": Vector3(50, 0, 0)})], [3.2, siaga(0)]], u)
		1:
			return deret([[0.0, Rangka.tulis({
				"pinggul": Vector3(0, -0.16, 0.06), "pinggul_r": Vector3(6, 36, 0), "badan": Vector3(12, 48, 0), "kepala": Vector3(-6, -62, 0), "ka": Vector3(-0.32, -0.32, 0.26), "ki": Vector3(-0.3, -0.2, -0.24), "bilah": Vector3(-1.0, -0.55, -0.2),
				"kaki_ka": Vector3(0.14, 0.075, -0.3), "kaki_ki": Vector3(-0.12, 0.075, 0.3)})], [1.4, Rangka.tulis({
				"pinggul": Vector3(0, -0.15, 0.1), "pinggul_r": Vector3(6, 0, 0), "badan": Vector3(10, 0, 0), "kepala": Vector3(-6, 0, 0), "ka": Vector3(0.0, -0.02, 0.52), "ki": Vector3(-0.32, -0.16, 0.0), "bilah": Vector3(-0.1, 0.05, 1.0),
				"kaki_ka": Vector3(0.16, 0.075, 0.34), "kaki_ki": Vector3(-0.14, 0.12, -0.32), "telapak": Vector3(0, 40, 0)})], [2.0, Rangka.tulis({
				"pinggul": Vector3(0, -0.15, 0.1), "pinggul_r": Vector3(2, -34, 0), "badan": Vector3(2, -46, 0), "kepala": Vector3(-4, 64, 0), "ka": Vector3(0.36, 0.36, 0.08), "ki": Vector3(-0.2, -0.24, 0.26), "bilah": Vector3(0.9, 0.95, -0.25),
				"kaki_ka": Vector3(0.18, 0.075, 0.34), "kaki_ki": Vector3(-0.12, 0.13, -0.34), "telapak": Vector3(0, 50, 0)})], [3.2, siaga(0)]], u)
	return deret([[0.0, siaga(0)], [0.8, Rangka.tulis({
		"pinggul": Vector3(0, 0.0, -0.08), "pinggul_r": Vector3(-10, -12, 0), "badan": Vector3(-24, -12, 0), "kepala": Vector3(10, 18, 0), "lain": Vector3(1.0, 0.25, 0), "ka": Vector3(-0.14, 0.44, -0.06), "bilah": Vector3(0.1, 0.5, -1.0),
		"kaki_ka": Vector3(0.16, 0.075, -0.24), "kaki_ki": Vector3(-0.12, 0.34, 0.24), "telapak": Vector3(25, 10, 0)})], [1.4, Rangka.tulis({
		"pinggul": Vector3(0, -0.2, 0.14), "pinggul_r": Vector3(14, 0, 0), "badan": Vector3(26, 0, 0), "kepala": Vector3(-28, 0, 0), "lain": Vector3(1.0, 0.3, 0), "ka": Vector3(-0.16, 0.0, 0.5), "bilah": Vector3(0, 0.25, 1.0),
		"kaki_ka": Vector3(0.18, 0.12, -0.42), "kaki_ki": Vector3(-0.14, 0.075, 0.48), "telapak": Vector3(45, 0, 0)})], [1.9, Rangka.tulis({
		"pinggul": Vector3(0, -0.33, 0.16), "pinggul_r": Vector3(24, 0, 0), "badan": Vector3(40, 0, 0), "kepala": Vector3(-48, 0, 0), "lain": Vector3(1.0, 0.2, 0), "ka": Vector3(-0.17, -0.3, 0.36), "bilah": Vector3(0, -0.05, 1.0),
		"kaki_ka": Vector3(0.18, 0.13, -0.46), "kaki_ki": Vector3(-0.15, 0.075, 0.5), "telapak": Vector3(50, 0, 0)})], [2.4, Rangka.tulis({
		"pinggul": Vector3(0, -0.32, 0.14), "pinggul_r": Vector3(22, 0, 0), "badan": Vector3(36, 0, 0), "kepala": Vector3(-44, 0, 0), "lain": Vector3(1.0, 0, 0), "ka": Vector3(-0.17, -0.3, 0.34), "bilah": Vector3(0, -0.05, 1.0),
		"kaki_ka": Vector3(0.18, 0.13, -0.46), "kaki_ki": Vector3(-0.15, 0.075, 0.5), "telapak": Vector3(50, 0, 0)})], [3.4, siaga(0)]], u)


## Hantaman dari udara. u 0..1 mengangkat, 1 meluncur, 2 menghantam.
static func hantam(u: float) -> Array[Vector3]:
	return deret([[0.0, lompat(0.0)], [0.9, Rangka.tulis({
		"pinggul_r": Vector3(-16, 0, 0), "badan": Vector3(-30, 0, 0), "kepala": Vector3(24, 0, 0), "lain": Vector3(1.0, 0.5, 0), "ka": Vector3(-0.16, 0.46, -0.04), "bilah": Vector3(0, 0.3, -1.0),
		"kaki_ka": Vector3(0.12, 0.5, -0.2), "kaki_ki": Vector3(-0.12, 0.42, -0.26), "telapak": Vector3(50, 50, 0)})], [1.2, Rangka.tulis({
		"pinggul_r": Vector3(20, 0, 0), "badan": Vector3(30, 0, 0), "kepala": Vector3(-16, 0, 0), "lain": Vector3(1.0, 0.5, 0), "ka": Vector3(-0.17, -0.02, 0.44), "bilah": Vector3(0, -1.0, 0.35),
		"kaki_ka": Vector3(0.12, 0.56, 0.1), "kaki_ki": Vector3(-0.12, 0.4, -0.3), "telapak": Vector3(40, 60, 0)})], [2.0, Rangka.tulis({
		"pinggul": Vector3(0, -0.42, 0.04), "pinggul_r": Vector3(26, 0, 0), "badan": Vector3(36, 0, 0), "kepala": Vector3(-40, 0, 0), "lain": Vector3(1.0, 0.1, 0), "ka": Vector3(-0.17, -0.2, 0.36), "bilah": Vector3(0, -0.8, 0.75),
		"kaki_ka": Vector3(0.24, 0.075, -0.1), "kaki_ki": Vector3(-0.2, 0.075, 0.3), "telapak": Vector3(20, 0, 0)})], [3.0, mendarat()]], u)


# --- Pasien jahitan -------------------------------------------------------------

static func pasien_jalan(fase: float, t: float) -> Array[Vector3]:
	# Pincang: kaki kanan diseret, badan terayun ke satu sisi.
	var s: float = sin(fase * TAU)
	var k: float = cos(fase * TAU)
	return Rangka.tulis({
		"pinggul": Vector3(-s * 0.04, -0.1 - absf(s) * 0.03, 0), "pinggul_r": Vector3(8, k * 10.0, s * 7.0), "badan": Vector3(28, -k * 12.0, -s * 9.0), "kepala": Vector3(-24, sin(t * 1.7) * 9.0, 14 + sin(t * 2.3) * 7.0), "lain": Vector3(0, 0.12 + absf(sin(t * 3.0)) * 0.12, 0),
		"ka": Vector3(0.1, -0.46, 0.14 + k * 0.08), "ki": Vector3(-0.06, -0.42, 0.24 - k * 0.12), "bilah": Vector3(0.12, -1.0, 0.45),
		"kaki_ka": Vector3(0.15, 0.075 + maxf(0.0, s) * 0.03, -0.08 - k * 0.17), "kaki_ki": Vector3(-0.14, 0.075 + maxf(0.0, -s) * 0.14, 0.04 + k * 0.24), "telapak": Vector3(24, clampf(-k * 24.0, -10, 24), 0)})


static func pasien_serang(u: float, t: float) -> Array[Vector3]:
	return deret([[0.0, pasien_jalan(0.0, t)], [0.85, Rangka.tulis({
		"pinggul": Vector3(0, -0.06, -0.1), "pinggul_r": Vector3(-8, -30, 0), "badan": Vector3(-16, -34, 0), "kepala": Vector3(8, 48, 18), "lain": Vector3(0, 0.75, 0), "ka": Vector3(0.22, 0.42, -0.2), "ki": Vector3(-0.08, -0.04, 0.44), "bilah": Vector3(0.35, 0.8, -0.7),
		"kaki_ka": Vector3(0.18, 0.075, -0.32), "kaki_ki": Vector3(-0.14, 0.12, 0.22), "telapak": Vector3(10, 0, 0)})], [1.0, Rangka.tulis({
		"pinggul": Vector3(0, -0.06, -0.12), "pinggul_r": Vector3(-10, -34, 0), "badan": Vector3(-20, -38, 0), "kepala": Vector3(8, 54, 22), "lain": Vector3(0, 0.9, 0), "ka": Vector3(0.22, 0.46, -0.24), "ki": Vector3(-0.08, -0.02, 0.46), "bilah": Vector3(0.35, 0.7, -0.9),
		"kaki_ka": Vector3(0.18, 0.075, -0.34), "kaki_ki": Vector3(-0.14, 0.16, 0.24), "telapak": Vector3(10, 0, 0)})], [1.5, Rangka.tulis({
		"pinggul": Vector3(0, -0.2, 0.16), "pinggul_r": Vector3(16, 14, 0), "badan": Vector3(34, 26, 0), "kepala": Vector3(-26, -30, 10), "lain": Vector3(0, 0.6, 0), "ka": Vector3(0.0, 0.0, 0.52), "ki": Vector3(-0.26, -0.24, -0.2), "bilah": Vector3(0.0, 0.1, 1.0),
		"kaki_ka": Vector3(0.16, 0.13, -0.42), "kaki_ki": Vector3(-0.14, 0.075, 0.44), "telapak": Vector3(45, 0, 0)})], [2.0, Rangka.tulis({
		"pinggul": Vector3(0, -0.26, 0.16), "pinggul_r": Vector3(22, 30, 0), "badan": Vector3(44, 40, 0), "kepala": Vector3(-30, -46, 10), "lain": Vector3(0, 0.35, 0), "ka": Vector3(-0.2, -0.34, 0.32), "ki": Vector3(-0.3, -0.24, -0.22), "bilah": Vector3(-0.7, -0.55, 0.6),
		"kaki_ka": Vector3(0.16, 0.13, -0.44), "kaki_ki": Vector3(-0.14, 0.075, 0.46), "telapak": Vector3(50, 0, 0)})], [3.0, pasien_jalan(0.0, t)]], u)


static func pasien_limbung(t: float) -> Array[Vector3]:
	return Rangka.tulis({
		"pinggul": Vector3(sin(t * 5.0) * 0.03, -0.16, -0.1), "pinggul_r": Vector3(-12, sin(t * 4.0) * 8.0, 0), "badan": Vector3(-20 + sin(t * 6.0) * 5.0, 14, sin(t * 5.0) * 8.0), "kepala": Vector3(-30, 0, sin(t * 7.0) * 16.0), "lain": Vector3(0, 0.6, 0),
		"ka": Vector3(0.36, -0.1, 0.02), "ki": Vector3(-0.38, -0.04, 0.06), "bilah": Vector3(0.9, -0.2, 0.1),
		"kaki_ka": Vector3(0.22, 0.075, -0.2), "kaki_ki": Vector3(-0.2, 0.075, 0.14)})


## Pukulan kedua: gergaji ditarik balik dari kiri bawah ke kanan atas.
static func pasien_balik(u: float, t: float) -> Array[Vector3]:
	return deret([[0.0, pasien_serang(2.0, t)], [0.8, Rangka.tulis({
		"pinggul": Vector3(0, -0.24, 0.02), "pinggul_r": Vector3(14, 38, 0), "badan": Vector3(30, 50, 0), "kepala": Vector3(-24, -70, 12), "lain": Vector3(0, 0.7, 0), "ka": Vector3(-0.3, -0.3, 0.16), "ki": Vector3(-0.32, -0.1, -0.2), "bilah": Vector3(-1.0, -0.3, -0.5),
		"kaki_ka": Vector3(0.16, 0.075, -0.3), "kaki_ki": Vector3(-0.14, 0.075, 0.36), "telapak": Vector3(20, 0, 0)})], [1.5, Rangka.tulis({
		"pinggul": Vector3(0, -0.14, 0.14), "pinggul_r": Vector3(10, 0, 0), "badan": Vector3(16, 0, 0), "kepala": Vector3(-14, 0, 10), "lain": Vector3(0, 0.8, 0), "ka": Vector3(0.02, 0.02, 0.56), "ki": Vector3(-0.34, -0.1, 0.0), "bilah": Vector3(0.0, 0.1, 1.0),
		"kaki_ka": Vector3(0.16, 0.075, 0.36), "kaki_ki": Vector3(-0.14, 0.13, -0.36), "telapak": Vector3(0, 45, 0)})], [2.0, Rangka.tulis({
		"pinggul": Vector3(0, -0.12, 0.14), "pinggul_r": Vector3(2, -34, 0), "badan": Vector3(0, -46, 0), "kepala": Vector3(-8, 62, 14), "lain": Vector3(0, 0.5, 0), "ka": Vector3(0.36, 0.36, 0.1), "ki": Vector3(-0.2, -0.2, 0.26), "bilah": Vector3(1.0, 0.8, -0.3),
		"kaki_ka": Vector3(0.18, 0.075, 0.36), "kaki_ki": Vector3(-0.14, 0.13, -0.36), "telapak": Vector3(0, 50, 0)})], [3.0, pasien_jalan(0.0, t)]], u)


## Balasan: meringkuk, lalu berputar penuh. Putarannya sendiri dikerjakan Peraga.
static func pasien_putar(u: float, t: float) -> Array[Vector3]:
	var ringkuk: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.34, -0.04), "pinggul_r": Vector3(20, 0, 0), "badan": Vector3(46, 26, 0), "kepala": Vector3(-20, -20, 0), "lain": Vector3(0, 0.2, 0), "ka": Vector3(-0.28, -0.1, 0.2), "ki": Vector3(0.1, -0.1, 0.28), "bilah": Vector3(-1.0, 0.1, 0.1),
		"kaki_ka": Vector3(0.24, 0.075, 0.1), "kaki_ki": Vector3(-0.24, 0.075, -0.1)})
	var rentang: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.2, 0), "pinggul_r": Vector3(6, 0, 0), "badan": Vector3(10, 0, 0), "kepala": Vector3(-26, 0, 0), "lain": Vector3(0, 1.0, 0), "ka": Vector3(0.52, -0.1, 0.12), "ki": Vector3(-0.5, 0.0, 0.0), "bilah": Vector3(1.0, 0.0, 0.1),
		"kaki_ka": Vector3(0.28, 0.075, 0.0), "kaki_ki": Vector3(-0.28, 0.075, 0.0)})
	return deret([[0.0, pasien_jalan(0.0, t)], [0.5, ringkuk], [1.0, ringkuk], [1.25, rentang], [2.0, rentang], [3.0, pasien_jalan(0.0, t)]], u)
