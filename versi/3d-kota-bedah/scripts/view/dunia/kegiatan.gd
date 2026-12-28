extends RefCounted
## Yang dikerjakan monster sebelum tahu ada pemain: menjahit lengannya, membedah, menyeret
## mayat ke liang. Pekerjaannya dan tempatnya ada di denah.gd (KERJA); di sini hanya
## geraknya dan benda yang ia pakai.
##
## Letak tangan ditulis dari titik di antara kedua kaki: x ke kanan, y ke atas, z ke depan.

const Adonan := preload("res://versi/3d-kota-bedah/scripts/view/adonan.gd")
const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Tukang := preload("res://versi/3d-kota-bedah/scripts/view/dunia/tukang.gd")
const Daging := preload("res://versi/3d-kota-bedah/scripts/view/tokoh/daging.gd")

## Benda tiap gerak: [bentuk, menempel pada, letak, putaran (derajat)]. "akar" di lantai di
## bawah badannya, "dua_tangan" di antara kedua tangan. Yang di akar tertinggal di tempatnya
## saat ia berhenti bekerja. Jasad yang diseret dan peti yang didorong punya letak sendiri.
const BARANG: Dictionary = {
	"jahit": [["jarum", "tangan_ki", Vector3(0, -0.1, -0.02), Vector3.ZERO], ["benang", "benang", Vector3.ZERO, Vector3.ZERO]],
	"gantung": [["tali_gantung", "akar", Vector3.ZERO, Vector3.ZERO]],
	"gerogot": [["lengan_sisa", "akar", Vector3(0, 0, -0.98), Vector3.ZERO]],
	"angkut": [["jasad", "akar", Vector3(-0.1, 0, -0.55), Vector3(0, 180, 0)]],
	"seret": [["jasad", "akar", Vector3(-0.2, 0, 0.62), Vector3.ZERO]],
	"buang": [["jasad", "akar", Vector3(-0.2, 0, 0.62), Vector3.ZERO]],
	"minum": [["tong_kecil", "dua_tangan", Vector3.ZERO, Vector3.ZERO]],
	"cabut": [["pisau", "tangan_ki", Vector3(0, -0.1, -0.02), Vector3.ZERO]],
	"dorong_peti": [["peti", "akar", Vector3(0, 0, -1.92), Vector3.ZERO]],
	"jaga": [["peti", "akar", Vector3(0, 0, -1.92), Vector3.ZERO]],
	"susun": [["tulang_pilihan", "tangan_ki", Vector3(0, -0.12, -0.02), Vector3.ZERO]],
}
const PANJANG_JASAD: float = 1.72
## Gerak yang jasadnya diatur jasad().
const JASAD: Array[String] = ["angkut", "seret", "buang"]
static var _bentuk: Dictionary = {}


## Pose dengan tangan yang ditulis menurut letaknya dari lantai.
static func _tangan(p: Array[Vector3], u: Dictionary, ka: Variant, ki: Variant, bilah: Variant = null) -> Array[Vector3]:
	if ka != null:
		p[Rangka.TANGAN_KA] = Daging.raih(p, u, 1.0, ka)
	if ki != null:
		p[Rangka.TANGAN_KI] = Daging.raih(p, u, -1.0, ki)
	if bilah != null:
		p[Rangka.BILAH] = Rangka._balik((Rangka._putar(p[Rangka.PINGGUL_R]) * Rangka._putar(p[Rangka.BADAN_R])).inverse() * Rangka._balik(bilah))
	return p


## Naik cepat, turun pelan: satu tarikan benang, satu irisan, satu teguk.
static func _tarik(t: float, lama: float, puncak: float = 0.35) -> float:
	var u: float = fposmod(t / lama, 1.0)
	return smoothstep(0.0, 1.0, u / puncak) if u < puncak else 1.0 - smoothstep(0.0, 1.0, (u - puncak) / (1.0 - puncak))


## u: fase langkah bila sedang berjalan. t: detik.
static func gerak(tokoh: GDScript, nama: String, u: float, t: float) -> Array[Vector3]:
	var k: Dictionary = tokoh.UKURAN
	match nama:
		"jahit":
			return _jahit(k, t)
		"baca":
			return _baca(k, t)
		"cari":
			return _cari(k, t)
		"gantung":
			return _gantung(k, t)
		"bedah":
			return _bedah(k, t)
		"ajar":
			return _ajar(k, t)
		"periksa":
			return _periksa(k, t)
		"rawat":
			return _rawat(k, t)
		"doa":
			var doa: Array[Vector3] = (tokoh.gerak("datang", 0.0, t) as Array[Vector3]).duplicate()
			doa[Rangka.BADAN_R].x += 5.0 * sin(t * 1.1)
			return doa
		"gerogot", "endus":
			return _gerogot(tokoh, nama == "endus", t)
		"seret":
			return _seret(tokoh, u, t)
		"angkut":
			return _angkut(k, t)
		"buang":
			return _buang(k, t)
		"cabut":
			return _cabut(k, t)
		"minum":
			return _minum(k, t)
		"dorong_peti":
			return _dorong(tokoh, u, t)
		"jaga":
			var jaga: Array[Vector3] = (tokoh.gerak("datang", 0.0, t) as Array[Vector3]).duplicate()
			jaga[Rangka.BADAN_R].x += 7.0 + 2.0 * sin(t * 1.4)
			jaga[Rangka.KEPALA_R].y += 16.0 * sin(t * 0.5)
			return jaga
		"susun":
			return tokoh.gerak(nama, u, t)
		"dengar":
			return _dengar(tokoh, t)
	return tokoh.gerak("jalan", u, t)


## Sesudah lonceng kapel berbunyi: berhenti di tempat, kepalanya terangkat ke arah suaranya.
static func _dengar(tokoh: GDScript, t: float) -> Array[Vector3]:
	var p: Array[Vector3] = (tokoh.gerak("jalan", 0.04, t) as Array[Vector3]).duplicate()
	p[Rangka.BADAN_R].x *= 0.6
	p[Rangka.KEPALA_R] += Vector3(-16, 0, 11.0 + 2.0 * sin(t * 0.7))
	return p


# --- Spesimen -------------------------------------------------------------------------------

## Duduk di lantai, lengan gergajinya melintang di pangkuan, dan tangan besarnya menarik
## benang keluar dari jahitan di lengan itu.
static func _jahit(k: Dictionary, t: float) -> Array[Vector3]:
	var s: float = _tarik(t, 2.7)
	var lihat: float = smoothstep(0.86, 0.94, fposmod(t / 13.0, 1.0)) * (1.0 - smoothstep(0.97, 1.0, fposmod(t / 13.0, 1.0)))
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0.0, -0.74, -0.14), "pinggul_r": Vector3(-4, 0, 0), "badan": Vector3(33.0 - 8.0 * s - 10.0 * lihat, 5.0 - 7.0 * s, 4.0), "kepala": Vector3(16.0 - 12.0 * s - 36.0 * lihat, -10.0 + 8.0 * s, 10), "lain": Vector3(0, 0.12 + 0.1 * s, 0),
		"kaki_ka": Vector3(0.3, 0.09, 0.5), "kaki_ki": Vector3(-0.1, 0.09, 0.4), "telapak": Vector3(-24, 20, 0)})
	return _tangan(p, k, Vector3(0.2, 0.46 + 0.1 * lihat, 0.34), Vector3(lerpf(0.06, -0.42, s), lerpf(0.52, 0.86, s), lerpf(0.42, 0.4, s)), Vector3(-0.9, 0.14, 0.42))


## Membungkuk di atas buku, membalik halamannya satu per satu.
static func _baca(k: Dictionary, t: float) -> Array[Vector3]:
	var s: float = _tarik(t, 3.6, 0.5)
	var n: float = sin(t * 1.3)
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0.0, -0.08, -0.06), "pinggul_r": Vector3(10, 0, 3), "badan": Vector3(31.0 + n, 6.0 - 6.0 * s, 4), "kepala": Vector3(6.0 + 2.0 * n, lerpf(12.0, -12.0, s), 9), "lain": Vector3(0, 0.14 + 0.05 * n, 0),
		"kaki_ka": Vector3(0.15, 0.075, -0.18), "kaki_ki": Vector3(-0.13, 0.075, 0.08), "telapak": Vector3(8, 0, 0)})
	return _tangan(p, k, Vector3(0.34, 1.0, 0.34), Vector3(lerpf(-0.24, 0.16, s), 1.07 + 0.12 * sin(s * PI), 0.44), Vector3(0.05, -0.1, 1.0))


## Merogoh ke dalam sesuatu setinggi ranjang, mencari potongan yang masih bisa dipakai.
static func _cari(k: Dictionary, t: float) -> Array[Vector3]:
	var s: float = sin(t * 2.1)
	var c: float = sin(t * 1.3 + 0.7)
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0.0, -0.16, -0.06), "pinggul_r": Vector3(16, 0, 4), "badan": Vector3(40.0 + 3.0 * s, 10.0 * c, 8), "kepala": Vector3(-6.0 + 6.0 * s, 16.0 * c, 14), "lain": Vector3(0, 0.2 + 0.12 * absf(s), 0),
		"kaki_ka": Vector3(0.16, 0.09, -0.3), "kaki_ki": Vector3(-0.14, 0.075, 0.12), "telapak": Vector3(16, 0, 0)})
	return _tangan(p, k, Vector3(0.36, 0.92, 0.1), Vector3(-0.08 + 0.16 * c, 0.84 + 0.08 * s, 0.56), Vector3(0.5, -0.8, 0.1))


# --- Kulit Kosong --------------------------------------------------------------------------------

## Tergantung di kedua pergelangan seperti kulit lain yang dijemur.
static func _gantung(k: Dictionary, t: float) -> Array[Vector3]:
	var n: float = sin(t * 0.9)
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0.03 * n, 0.09, 0.02), "pinggul_r": Vector3(3.0, 5.0 * n, 2.0 * n), "badan": Vector3(8, 3.0 * n, -2.0 * n), "kepala": Vector3(46, 8, 16.0 + 3.0 * n), "lain": Vector3(0, 0.6, 0),
		"kaki_ka": Vector3(0.07 + 0.03 * n, 0.15, 0.0), "kaki_ki": Vector3(-0.06 + 0.03 * n, 0.12, 0.04), "telapak": Vector3(60, 54, 0)})
	return _tangan(p, k, Vector3(0.44, 1.93, 0.02), Vector3(-0.44, 1.93, 0.02), Vector3(0.1, -1.0, 0.05))


# --- Ahli Bedah ------------------------------------------------------------------------------------

## Mengiris di atas meja. Sesekali ia tegak dan melihat apa yang baru diangkatnya.
static func _bedah(k: Dictionary, t: float) -> Array[Vector3]:
	var u: float = fposmod(t / 9.0, 1.0)
	var angkat: float = smoothstep(0.7, 0.8, u) * (1.0 - smoothstep(0.92, 1.0, u))
	var s: float = sin(t * 3.1) * (1.0 - angkat)
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.12 + 0.07 * angkat, -0.08), "pinggul_r": Vector3(6, 0, 0), "badan": Vector3(lerpf(31.0, 4.0, angkat) + s, -4.0 * s, 3), "kepala": Vector3(lerpf(22.0, 12.0, angkat), lerpf(4.0, 22.0, angkat), lerpf(6.0, 14.0, angkat)), "lain": Vector3(0, 0.03, 0),
		"kaki_ka": Vector3(0.13, 0.085, -0.2), "kaki_ki": Vector3(-0.1, 0.085, 0.12), "telapak": Vector3(6, 0, 0)})
	return _tangan(p, k, Vector3(0.2 - 0.1 * s, lerpf(1.16, 1.2, angkat), 0.5 + 0.07 * s), Vector3(lerpf(-0.14, -0.2, angkat), lerpf(1.1, 1.62, angkat), lerpf(0.52, 0.5, angkat)), Vector3(-0.2, -0.45, 0.9))


## Menjelaskan kepada bangku yang kosong.
static func _ajar(k: Dictionary, t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.1)
	var m: float = sin(t * 2.3 + 0.6)
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.04, 0), "pinggul_r": Vector3(0, 6.0 * n, 0), "badan": Vector3(-3, 10.0 * n, 3), "kepala": Vector3(3, 20.0 * n, 7.0 + 2.0 * m), "lain": Vector3(0, 0.04 + 0.12 * maxf(0.0, m), 0),
		"kaki_ka": Vector3(0.1, 0.085, -0.1), "kaki_ki": Vector3(-0.1, 0.085, 0.12)})
	return _tangan(p, k, Vector3(0.24, 0.98, 0.26), Vector3(-0.34 + 0.06 * n, 1.62 + 0.09 * m, 0.42), Vector3(0.1, -0.7, 0.6))


# --- Kuli Lentera ------------------------------------------------------------------------------------

## Mengangkat lenteranya di atas jasad dan memeriksanya dari kepala sampai kaki.
static func _periksa(k: Dictionary, t: float) -> Array[Vector3]:
	var n: float = sin(t * 0.8)
	var m: float = sin(t * 2.6)
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0.03 * n, -0.06, -0.02), "pinggul_r": Vector3(12, 6.0 * n, 0), "badan": Vector3(33, 9.0 * n, -4), "kepala": Vector3(-24, 9.0 * n, 6), "lain": Vector3.ZERO,
		"kaki_ka": Vector3(0.19, 0.1, -0.16), "kaki_ki": Vector3(-0.18, 0.1, 0.12), "telapak": Vector3(8, 0, 0)})
	return _tangan(p, k, Vector3(0.2 + 0.1 * n, 0.98 + 0.05 * m, 0.56), Vector3(-0.3 + 0.16 * n, 1.24, 0.42), Vector3(-0.1, -0.6, 0.8))


# --- Suster Lonceng ----------------------------------------------------------------------------------

## Membungkuk di kaki ranjang, menyelimuti yang sudah tidak butuh selimut.
static func _rawat(k: Dictionary, t: float) -> Array[Vector3]:
	var s: float = _tarik(t, 3.4, 0.5)
	var n: float = sin(t * 1.2)
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.1, -0.05), "pinggul_r": Vector3(12, 0, 0), "badan": Vector3(30.0 + 2.0 * n, 6.0 - 10.0 * s, 0), "kepala": Vector3(10.0 + 3.0 * n, 8.0 - 14.0 * s, 12), "lain": Vector3(0, 0.12, 0),
		"kaki_ka": Vector3(0.09, 0.075, -0.12), "kaki_ki": Vector3(-0.09, 0.075, 0.1)})
	return _tangan(p, k, Vector3(0.3, 0.98, 0.3), Vector3(lerpf(-0.22, 0.12, s), 0.94 + 0.12 * sin(s * PI), 0.5), Vector3(0.04 + 0.1 * n, -1.0, 0.05))


# --- Penggerogot ----------------------------------------------------------------------------------------

## Menahan potongannya di lantai dengan dua tangan, menggigit, lalu menyentak lepas. Yang
## mengendus hanya menyapu lantai dengan mukanya.
static func _gerogot(tokoh: GDScript, endus: bool, t: float) -> Array[Vector3]:
	var p: Array[Vector3] = (tokoh.gerak("jalan", 0.18, t) as Array[Vector3]).duplicate()
	var u: float = fposmod(t / 2.3, 1.0)
	var sentak: float = 0.0 if endus else smoothstep(0.55, 0.64, u) * (1.0 - smoothstep(0.78, 1.0, u))
	var kunyah: float = sin(t * 13.0) * (1.0 - sentak)
	p[Rangka.PINGGUL] = Vector3(0, -0.2, -0.2)
	p[Rangka.PINGGUL_R] = Vector3(58, 0, 3.0 * sin(t * 1.4))
	p[Rangka.BADAN_R] = Vector3(lerpf(50.0, 26.0, sentak), 0, 0)
	p[Rangka.KEPALA_R] = Vector3(-72.0 + 4.0 * sin(t * 4.0), 34.0 * sin(t * 1.9), 8) if endus else Vector3(lerpf(-46.0, -84.0, sentak) + 3.0 * kunyah, 14.0 * sin(t * 1.7) * (1.0 - sentak) + 20.0 * sentak, 12.0 * sentak + 5.0 * kunyah)
	p[Rangka.LAIN] = Vector3(0, 0.1 if endus else 0.24 + 0.16 * kunyah, 0)
	return _tangan(p, tokoh.UKURAN, Vector3(0.2, 0.07, 0.68), Vector3(-0.2, 0.07, 0.62))


# --- Penarik -----------------------------------------------------------------------------------------------

## Berjalan condong ke depan, tangan kirinya di belakang memegang kaki jasad.
static func _seret(tokoh: GDScript, u: float, t: float) -> Array[Vector3]:
	var p: Array[Vector3] = (tokoh.gerak("jalan", u, t) as Array[Vector3]).duplicate()
	var s: float = sin(u * TAU * 2.0)
	p[Rangka.PINGGUL_R] = Vector3(16.0 + 3.0 * s, p[Rangka.PINGGUL_R].y - 6.0, p[Rangka.PINGGUL_R].z)
	p[Rangka.BADAN_R] = Vector3(22.0 + 4.0 * s, 26.0, -4)
	p[Rangka.KEPALA_R] = Vector3(-14, -18, -4)
	return _tangan(p, tokoh.UKURAN, null, Vector3(-0.24, 0.5, -0.44))


static func _angkut(k: Dictionary, t: float) -> Array[Vector3]:
	var s: float = 0.5 + 0.5 * sin(t * 2.4)
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.34 + 0.06 * s, -0.16), "pinggul_r": Vector3(30, 0, 0), "badan": Vector3(40.0 - 10.0 * s, 4, 0), "kepala": Vector3(-12, 6, -5), "lain": Vector3(0, 0.12, 0),
		"kaki_ka": Vector3(0.2, 0.075, -0.1), "kaki_ki": Vector3(-0.18, 0.075, 0.22)})
	return _tangan(p, k, Vector3(0.24, 0.56, 0.42), Vector3(-0.18, 0.28 + 0.12 * s, 0.56), Vector3(0.6, -0.3, 0.6))


## Membuang lewat tepi, lalu berdiri melihat ke bawah.
static func _buang(k: Dictionary, t: float) -> Array[Vector3]:
	var n: float = sin(t * 1.6)
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.1, 0.02), "pinggul_r": Vector3(10, 0, 0), "badan": Vector3(26.0 + 2.0 * n, 0, -3), "kepala": Vector3(20, 10.0 * n, -5), "lain": Vector3(0, 0.12, 0),
		"kaki_ka": Vector3(0.17, 0.075, -0.16), "kaki_ki": Vector3(-0.16, 0.075, 0.16)})
	return _tangan(p, k, Vector3(0.3, 0.74, 0.2), Vector3(-0.3, 0.7, 0.3 + 0.03 * n), Vector3(0.3, -0.8, 0.4))


# --- Manusia Luka --------------------------------------------------------------------------------------------

## Mencabut satu bilah dari dadanya, melihatnya, lalu mencari yang berikutnya.
static func _cabut(k: Dictionary, t: float) -> Array[Vector3]:
	var u: float = fposmod(t / 5.2, 1.0)
	var getar: float = sin(t * 31.0) * 0.008 * smoothstep(0.1, 0.2, u) * (1.0 - smoothstep(0.42, 0.46, u))
	var tarik: float = smoothstep(0.18, 0.46, u) * (1.0 - smoothstep(0.8, 0.98, u))
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.12 + 0.05 * tarik, -0.03), "pinggul_r": Vector3(4, 0, 0), "badan": Vector3(lerpf(25.0, 2.0, tarik), lerpf(-6.0, 10.0, tarik), 5), "kepala": Vector3(lerpf(30.0, -4.0, tarik), lerpf(0.0, 26.0, tarik), 9), "lain": Vector3(0, lerpf(0.1, 0.4, tarik), 0),
		"kaki_ka": Vector3(0.16, 0.075, -0.14), "kaki_ki": Vector3(-0.14, 0.075, 0.12)})
	return _tangan(p, k, Vector3(0.36, 0.86, 0.12), Vector3(lerpf(0.02, -0.46, tarik) + getar, lerpf(1.12, 1.34, tarik), lerpf(0.36, 0.46, tarik)), Vector3(0.2, -0.9, 0.3))


# --- Si Bengkak ---------------------------------------------------------------------------------------------

## Duduk mengangkang dan meneguk Balsam dari tong kecil.
static func _minum(k: Dictionary, t: float) -> Array[Vector3]:
	var u: float = fposmod(t / 6.4, 1.0)
	var teguk: float = smoothstep(0.1, 0.24, u) * (1.0 - smoothstep(0.62, 0.76, u))
	var n: float = sin(t * 5.0) * teguk
	var p: Array[Vector3] = Rangka.tulis({
		"pinggul": Vector3(0, -0.6, -0.1), "pinggul_r": Vector3(-14, 0, 0), "badan": Vector3(lerpf(12.0, -6.0, teguk), 0, 3), "kepala": Vector3(lerpf(34.0, -22.0, teguk) + 2.0 * n, 0, lerpf(12.0, 0.0, teguk)), "lain": Vector3(0, lerpf(0.05, 0.42, teguk) + 0.06 * n, 0),
		"kaki_ka": Vector3(0.32, 0.09, 0.5), "kaki_ki": Vector3(-0.3, 0.09, 0.46), "telapak": Vector3(-50, -50, 0)})
	return _tangan(p, k, Vector3(0.2, lerpf(0.62, 1.12, teguk), lerpf(0.46, 0.44, teguk)), Vector3(-0.2, lerpf(0.62, 1.12, teguk), lerpf(0.46, 0.44, teguk)))


# --- Penjaga Peti --------------------------------------------------------------------------------------------

static func _dorong(tokoh: GDScript, u: float, t: float) -> Array[Vector3]:
	var p: Array[Vector3] = (tokoh.gerak("jalan", u, t) as Array[Vector3]).duplicate()
	p[Rangka.PINGGUL].y -= 0.1
	p[Rangka.PINGGUL_R].x = 16.0
	p[Rangka.BADAN_R].x = 24.0 + 3.0 * sin(u * TAU * 2.0)
	p[Rangka.KEPALA_R].x = -14.0
	return p


# --- Benda -------------------------------------------------------------------------------------------------------

## Tong diputar ke mulut selama diteguk.
static func tuang(t: float) -> float:
	var u: float = fposmod(t / 6.4, 1.0)
	return smoothstep(0.12, 0.28, u) * (1.0 - smoothstep(0.6, 0.74, u))


## Bilah yang dicabut terlihat dari saat ditarik sampai dijatuhkan.
static func terpegang(gerak_ini: String, t: float) -> bool:
	if gerak_ini != "cabut":
		return true
	var u: float = fposmod(t / 5.2, 1.0)
	return u > 0.16 and u < 0.86


static func bentuk(nama: String) -> ArrayMesh:
	if not _bentuk.has(nama):
		var k: Tukang = Tukang.new()
		k.dasar = Color.WHITE
		_buat(k, nama)
		_bentuk[nama] = k.benda.jadi()
	return _bentuk[nama]


static func _buat(k: Tukang, nama: String) -> void:
	match nama:
		"jarum":
			k.cat(Adonan.Sel.POLOS, Color(0.86, 0.88, 0.94, 0.12))
			k.batang(Vector3(0, 0.02, -0.02), Vector3(0.02, -0.12, -0.05), 0.007, 4, 0.002)
		"benang":
			# Sepanjang satu meter ke bawah, diregangkan menurut jarak kedua tangannya.
			k.cat(Adonan.Sel.POLOS, Color(0.72, 0.2, 0.16, 0.1))
			k.batang(Vector3.ZERO, Vector3(0, -1, 0), 0.006, 3)
		"tali_gantung":
			for s: float in [-1.0, 1.0]:
				k.tali(Vector3(0.44 * s, 1.95, -0.02), Vector3(0.5 * s, 3.55, -0.02), 0.0, 0.02)
				k.cat(Adonan.Sel.POLOS, Tukang.TALI)
				k.batang(Vector3(0.44 * s, 1.84, -0.02), Vector3(0.44 * s, 1.98, -0.02), 0.052, 6)
		"lengan_sisa":
			k.tempel("terbungkus", Tukang.letak(Vector3(0.1, 0.0, -0.35), 1.25, 0.0, 0.0, 0.92), Color(0.9, 0.84, 0.76))
			for i: int in 5:
				var f: float = float(i) * 3.7
				k.cat(Adonan.Sel.POLOS, Tukang.DARAH)
				k.bubut(Vector3(0.5 * (Tukang.acak(f) - 0.5), 0.012, 0.36 * (Tukang.acak(f * 1.9) - 0.5) + 0.12), [[0.0, 0.1 + 0.12 * Tukang.acak(f * 2.7)], [0.006, 0.02]], 7, f)
		"jasad":
			# Kakinya ke arah yang menyeret, kepalanya jauh di belakang.
			k.tempel("mayat", Tukang.letak(Vector3(0, 0.1, 0.0), 0.0, PI * 0.5), Color(0.94, 0.95, 0.9))
		"tong_kecil":
			k.cat(Adonan.Sel.PANEL, Tukang.KAYU)
			k.bubut(Vector3(0, -0.2, 0), [[0.0, 0.1, 0.7], [0.0, 0.12, 0.8], [0.2, 0.155, 1.0], [0.4, 0.12, 0.9], [0.4, 0.09, 0.5]], 9)
			k.cat(Adonan.Sel.POLOS, Tukang.BESI)
			for y: float in [-0.12, 0.12]:
				k.bubut(Vector3(0, y - 0.02, 0), [[0.0, 0.15], [0.04, 0.15]], 9)
			k.cat(Adonan.Sel.POLOS, Color(0.42, 0.9, 0.46, 0.7))
			k.bubut(Vector3(0, 0.19, 0), [[0.0, 0.095], [0.012, 0.08]], 8)
		"tulang_pilihan":
			k.cat(Adonan.Sel.TULANG, Color(1.0, 0.94, 0.8, 0), 3.0)
			k.x.tulang(k.t * Vector3(-0.22, -0.02, -0.02), k.t * Vector3(0.24, 0.02, -0.05), 0.03)
		"pisau":
			k.cat(Adonan.Sel.POLOS, Color(0.8, 0.82, 0.88, 0.1))
			k.blok(Vector3(0, 0.0, -0.17), Vector3(0.012, 0.045, 0.26))
			k.cat(Adonan.Sel.POLOS, Color(0.4, 0.03, 0.03, 0.05))
			k.blok(Vector3(0, 0.0, -0.24), Vector3(0.014, 0.047, 0.13))
			k.cat(Adonan.Sel.PANEL, Tukang.KAYU_TUA)
			k.blok(Vector3(0, 0.0, 0.02), Vector3(0.03, 0.04, 0.13))
		"peti":
			k.tempel("peti_badan", Tukang.letak(Vector3(0, 0, 0)), Color(0.9, 0.86, 0.8))
			k.tempel("peti_tutup", Tukang.letak(Vector3(0, 0, 0)), Color(0.9, 0.86, 0.8))


## Letak jasad yang ditarik keluar, diseret, lalu diayun lewat tepi. kepala: letak kepalanya
## sebelum ini, supaya badannya terseret mengikuti kakinya. umur dalam detik.
## Mengembalikan [letak, letak kepala, terlihat].
static func jasad(akar: Transform3D, nama: String, umur: float, kepala: Vector3) -> Array:
	var kaki: Vector3
	var arah: Vector3
	var lepas: float = 0.0
	match nama:
		"angkut":
			kaki = akar * Vector3(-0.1, 0.02, -lerpf(1.7, 0.55, smoothstep(0.0, 1.0, umur / 1.1)))
			arah = akar.basis * Vector3.FORWARD
		"seret":
			kaki = akar * Vector3(-0.2, 0.02, 0.5)
			arah = Vector3(kepala.x - kaki.x, 0, kepala.z - kaki.z).normalized() if kepala.is_finite() else akar.basis * Vector3.BACK
			if arah.length() < 0.5:
				arah = akar.basis * Vector3.BACK
		_:
			arah = akar.basis * Vector3.BACK.rotated(Vector3.UP, -PI * smoothstep(0.0, 0.9, umur))
			lepas = maxf(0.0, umur - 0.85)
			kaki = akar.origin + arah * 0.5 + Vector3(0, 0.02 - 4.6 * lepas * lepas, 0) + akar.basis * Vector3(0, 0, -2.2 * lepas)
	return [Transform3D(Basis(Vector3.UP.cross(arah), Vector3.UP, arah), kaki), kaki + arah * PANJANG_JASAD, lepas < 0.75]


## Satu simpul berisi semua benda sebuah gerak, belum diletakkan.
static func pasangan(gerak_ini: String, bahan: Material) -> Array:
	var isi: Array = []
	for b: Array in BARANG.get(gerak_ini, []):
		var m: MeshInstance3D = MeshInstance3D.new()
		m.mesh = bentuk(b[0])
		m.material_override = bahan
		m.layers = Rangka.LAPIS
		isi.append([m, b])
	return isi


## Meletakkan bendanya menurut badan yang memakainya. akar: letak badannya di dunia.
static func letakkan(isi: Array, r: Rangka, gerak_ini: String, t: float) -> void:
	for x: Array in isi:
		var m: MeshInstance3D = x[0]
		var b: Array = x[1]
		m.visible = terpegang(gerak_ini, t)
		var sendiri: Transform3D = Transform3D(Basis.from_euler((b[3] as Vector3) * (PI / 180.0)), b[2])
		var akar: Transform3D = r.global_transform
		match str(b[1]):
			"akar":
				m.global_transform = akar * sendiri
			"dua_tangan":
				var ka: Vector3 = (r.bagian["tangan_ka"] as Node3D).position
				var ki: Vector3 = (r.bagian["tangan_ki"] as Node3D).position
				m.global_transform = akar * Transform3D(Basis(Vector3.RIGHT, lerpf(0.1, 1.9, tuang(t))), (ka + ki) * 0.5 + Vector3(0, 0.02, -0.06))
			"benang":
				var dari: Vector3 = (r.bagian["tangan_ki"] as Node3D).position
				var hasta: Transform3D = (r.bagian["hasta_ka"] as Node3D).transform
				var ke: Vector3 = hasta * Vector3(0, -0.1, -0.03)
				var d: Vector3 = ke - dari
				m.global_transform = akar * Transform3D(Rangka.arah(dari, ke, Vector3.FORWARD) * Basis.from_scale(Vector3(1, maxf(0.02, d.length()), 1)), dari)
			_:
				m.global_transform = akar * (r.bagian[b[1]] as Node3D).transform * sendiri
