extends RefCounted
## Satu ruangan: pemain, musuh, lemparan, dan aturan kena. Dipakai dengan dua cara:
## latihan (musuh datang bergelombang terus di teater) dan cerita (pertarungan dipicu
## saat pemain masuk ke tempatnya, menurut berkas denah).

const Medan := preload("res://versi/3d-kota-bedah/scripts/sim/medan.gd")
const Teater := preload("res://versi/3d-kota-bedah/scripts/sim/teater.gd")
const Pemain := preload("res://versi/3d-kota-bedah/scripts/sim/pemain.gd")
const Musuh := preload("res://versi/3d-kota-bedah/scripts/sim/musuh.gd")
const Lemparan := preload("res://versi/3d-kota-bedah/scripts/sim/lemparan.gd")
const Pad := preload("res://versi/3d-kota-bedah/scripts/sim/pad.gd")
const JENIS: Dictionary = {
	"spesimen": preload("res://versi/3d-kota-bedah/scripts/sim/spesimen.gd"),
	"kuli": preload("res://versi/3d-kota-bedah/scripts/sim/kuli.gd"),
	"ahli": preload("res://versi/3d-kota-bedah/scripts/sim/ahli.gd"),
	"kepala_ahli": preload("res://versi/3d-kota-bedah/scripts/sim/kepala_ahli.gd"),
	"daging": preload("res://versi/3d-kota-bedah/scripts/sim/daging.gd"),
}

const JEDA_GELOMBANG: int = 110
const JEDA_SUSULAN: int = 55
## Isi tiap gelombang latihan. Sesudah habis, enam yang terakhir diulang terus.
const SUSUNAN: Array = [
	["spesimen"], ["spesimen", "spesimen"], ["spesimen", "kuli"], ["ahli"], ["spesimen", "spesimen", "kuli"], ["kepala_ahli"],
	["ahli", "kuli"], ["ahli", "ahli"], ["spesimen", "ahli", "kuli"], ["daging"], ["ahli", "spesimen", "spesimen", "kuli"], ["kepala_ahli", "kuli"],
]
const PULIH: int = 40
## Jarak antara dua ancang-ancang saat dua musuh boleh menyerang.
const SELA_SERANG: int = 26
const TEMPAT_DATANG: Array[Vector2] = [Vector2(0, -6.4), Vector2(-5.6, 1.5), Vector2(4.8, -4.6), Vector2(-3.0, 5.4)]
const TEMPAT_MULAI: Vector2 = Vector2(0, 11.0)
const GENANG_TICK: int = 260
const GENANG_DETAK: int = 26
const GENANG_LUKA: int = 5
const LAJU_KEJUT: float = 7.5

var medan: Medan = null
var pemain: Pemain = Pemain.new()
var musuh: Array[Musuh] = []
var lemparan: Array[Lemparan] = []
## Genangan Balsam di lantai: {letak, jari, sisa}.
var genangan: Array[Dictionary] = []
## Gelombang kejut di lantai: {letak, jari, maks, luka, sudah}.
var kejut: Array[Dictionary] = []
var gelombang: int = 0
var kalah: int = 0
var jeda: int = 90
## Tick berhenti sejenak saat kena, supaya pukulan terasa.
var henti: int = 0
var acak: RandomNumberGenerator = RandomNumberGenerator.new()
## Kejadian sejak terakhir dibaca oleh gambar.
var kejadian: Array[Dictionary] = []

# --- Cerita -----------------------------------------------------------------------
var cerita: bool = false
var pertemuan: Array = []
## Nomor pertarungan yang sedang berjalan, atau -1.
var bertarung: int = -1
var selesai: Array[bool] = []
## Pengali kecepatan dan giliran di tempat ini.
var galak_dasar: float = 1.0
var giliran_dasar: int = 1
## Pengali luka yang diterima pemain, dan pengali nyawa musuh. Di latihan keduanya 1.
var luka_dasar: float = 1.0
var nyawa_dasar: float = 1.0
## Yang belum tahu ada pemain tidak bekerja bila sejauh ini darinya, atau di lantai lain.
var kerja_jauh: float = INF
var _susulan: int = 0
var _pagar: Array[Medan.Balok] = []
var _sela: int = 0


## denah: berkas di sim/tempat/ (atau teater.gd) untuk cerita. Kosong berarti latihan.
func _init(denah: GDScript = null) -> void:
	if denah == null:
		medan = Teater.bangun()
		pemain.taruh(Vector3(TEMPAT_MULAI.x, 0, TEMPAT_MULAI.y), 0.0)
		return
	var isi: Dictionary = denah.get_script_constant_map()
	cerita = true
	medan = denah.bangun()
	pertemuan = isi.get("PERTEMUAN", [])
	for _p: Dictionary in pertemuan:
		selesai.append(false)
	pemain.taruh(isi["MULAI"], float(isi["MULAI_HADAP"]))


## Memasang kesulitan satu tempat cerita. isi: satu baris ISI di naskah.gd. Permainan dan
## tools/ukur_sulit.gd sama-sama lewat sini, jadi yang diukur selalu sama dengan yang
## dimainkan.
func setel(isi: Array) -> void:
	galak_dasar = float(isi[2])
	giliran_dasar = int(isi[3])
	luka_dasar = float(isi[4])
	nyawa_dasar = float(isi[5])


func catat(jenis: String, letak: Vector3, isi: Dictionary) -> void:
	if jenis == "siap_musuh":
		_sela = SELA_SERANG
	isi["jenis"] = jenis
	isi["letak"] = letak
	kejadian.append(isi)


func berhenti(lama: int) -> void:
	henti = maxi(henti, lama)


func tick(pad: Pad) -> void:
	if henti > 0:
		henti -= 1
		# Tekanan tombol selama berhenti tetap diingat.
		if pad.lompat: pemain._ingat_lompat = Pemain.INGAT
		if pad.tebas: pemain._ingat_tebas = Pemain.INGAT
		if pad.dash: pemain._ingat_dash = Pemain.INGAT
		if pad.tangkis: pemain._ingat_tangkis = Pemain.INGAT
		pemain.letak_lalu = pemain.letak
		pemain.hadap_lalu = pemain.hadap
		for e: Musuh in musuh:
			e.letak_lalu = e.letak
			e.hadap_lalu = e.hadap
		for l: Lemparan in lemparan:
			l.letak_lalu = l.letak
		return
	_sela = maxi(0, _sela - 1)
	pemain.tick(pad, self)
	_beri_giliran()
	for e: Musuh in musuh:
		e.tick(self)
	_tick_bahaya()
	_pisahkan()
	for i: int in range(musuh.size() - 1, -1, -1):
		if musuh[i].hancur():
			if pemain.kunci == musuh[i]:
				pemain.kunci = null
			musuh.remove_at(i)
			kalah += 1
	if pemain.mati():
		return
	if cerita:
		_tick_cerita()
	elif musuh.is_empty():
		jeda -= 1
		if jeda <= 0:
			_datangkan()


func _tick_bahaya() -> void:
	for l: Lemparan in lemparan:
		l.tick(self)
	for i: int in range(lemparan.size() - 1, -1, -1):
		if lemparan[i].habis:
			lemparan.remove_at(i)
	for i: int in range(genangan.size() - 1, -1, -1):
		var g: Dictionary = genangan[i]
		g["sisa"] = int(g["sisa"]) - 1
		var di: Vector3 = g["letak"]
		if int(g["sisa"]) <= 0:
			genangan.remove_at(i)
		elif int(g["sisa"]) % GENANG_DETAK == 0 and int(g["sisa"]) < GENANG_TICK - 20 and pemain.di_lantai and absf(pemain.letak.y - di.y) < 0.4 and Vector2(di.x, di.z).distance_to(pemain.datar()) < float(g["jari"]):
			pemain.racun(GENANG_LUKA, self)
	for i: int in range(kejut.size() - 1, -1, -1):
		var k: Dictionary = kejut[i]
		var lalu: float = float(k["jari"])
		k["jari"] = lalu + LAJU_KEJUT / 60.0
		var di: Vector3 = k["letak"]
		var d: float = Vector2(di.x, di.z).distance_to(pemain.datar())
		if not bool(k["sudah"]) and d > lalu - 0.35 and d <= float(k["jari"]) + 0.1 and pemain.letak.y < di.y + 0.45:
			var hasil: String = pemain.terima(int(k["luka"]), Vector2(di.x, di.z), 7.0, self)
			# Yang tertahan perisai selesai di situ. Tanpa ini ia mengenai lagi tiap tick, dan
			# permainannya tersendat selama gelombangnya lewat.
			k["sudah"] = hasil != "lolos" or pemain.menahan()
			if hasil == "luka" or hasil == "mati":
				berhenti(5)
		if float(k["jari"]) >= float(k["maks"]):
			kejut.remove_at(i)


# --- Mendatangkan musuh --------------------------------------------------------------

## Otak satu jenis musuh. Dunia terbuka menambah jenisnya sendiri.
func naskah(jenis: String) -> GDScript:
	return JENIS[jenis]


func panggil(jenis: String, di: Vector2, hadapkan: Variant = null) -> Musuh:
	var e: Musuh = naskah(jenis).new()
	e.taruh(Vector3(di.x, medan.lantai(di, 0.2, 3.0), di.y), Musuh.sudut(pemain.datar() - di) if hadapkan == null else float(hadapkan))
	e.galak = galak()
	e.nyawa = roundi(float(e.nyawa) * nyawa_dasar)
	e.hidup = e.nyawa
	e.sisi = 1.0 if musuh.size() % 2 == 0 else -1.0
	musuh.append(e)
	catat("datang", e.letak, {"siapa": e})
	return e


func _datangkan() -> void:
	gelombang += 1
	jeda = JEDA_GELOMBANG
	if gelombang > 1:
		pemain.hidup = mini(Pemain.NYAWA, pemain.hidup + PULIH)
	var urut: Array = TEMPAT_DATANG.duplicate()
	urut.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(pemain.datar()) > b.distance_to(pemain.datar()))
	var isi: Array = susunan(gelombang)
	for i: int in isi.size():
		panggil(isi[i], urut[i])


static func susunan(ke: int) -> Array:
	if ke <= SUSUNAN.size():
		return SUSUNAN[ke - 1]
	return SUSUNAN[SUSUNAN.size() - 6 + (ke - SUSUNAN.size() - 1) % 6]


func _tick_cerita() -> void:
	if bertarung < 0:
		for i: int in pertemuan.size():
			if not selesai[i] and (i == 0 or selesai[i - 1]) and (pertemuan[i]["pemicu"] as Rect2).has_point(pemain.datar()):
				_mulai_bertarung(i)
				return
		return
	if not musuh.is_empty():
		return
	_susulan -= 1
	if _susulan > 0:
		return
	var isi: Array = pertemuan[bertarung]["gelombang"]
	jeda += 1
	if jeda < isi.size():
		_susulan = JEDA_SUSULAN
		_panggil_susunan(isi[jeda])
		return
	selesai[bertarung] = true
	for b: Medan.Balok in _pagar:
		medan.buang(b)
	_pagar.clear()
	pemain.hidup = mini(Pemain.NYAWA, pemain.hidup + PULIH)
	catat("pagar_buka", pemain.letak, {"nomor": bertarung})
	bertarung = -1


func _mulai_bertarung(i: int) -> void:
	bertarung = i
	jeda = 0
	_susulan = JEDA_SUSULAN
	for g: Array in pertemuan[i].get("pagar", []):
		_pagar.append(medan.kotak(g[0], g[1], 0.0, 40.0))
	catat("pagar_tutup", pemain.letak, {"nomor": i, "pagar": pertemuan[i].get("pagar", [])})
	_panggil_susunan(pertemuan[i]["gelombang"][0])


func _panggil_susunan(isi: Array) -> void:
	gelombang += 1
	for m: Array in isi:
		panggil(str(m[0]), m[1])


func beres() -> bool:
	return bertarung < 0 and not selesai.has(false)


# --- Giliran ----------------------------------------------------------------------------

## Makin lama makin cepat, tapi ada batasnya supaya tetap bisa dibaca mata.
func galak() -> float:
	return galak_dasar if cerita else minf(1.3, 1.0 + 0.035 * float(gelombang - 1))


## Sampai gelombang keempat hanya satu yang menyerang. Sesudah itu dua, bergantian irama.
func batas_giliran() -> int:
	return giliran_dasar if cerita else (1 if gelombang < 5 else 2)


func boleh_mulai() -> bool:
	return _sela == 0


## Hanya satu pelempar yang mengancang dalam satu waktu.
func boleh_lempar(siapa: Musuh) -> bool:
	for e: Musuh in musuh:
		if e != siapa and e.melempar() and e.menyerang():
			return false
	return lemparan.size() < 2


## Giliran jatuh ke yang terdekat.
func _beri_giliran() -> void:
	var pilih: Musuh = null
	var dipakai: int = 0
	for e: Musuh in musuh:
		if e.jauh:
			continue
		if e.giliran:
			dipakai += 1
			if dipakai >= batas_giliran():
				return
			continue
		if e.state == Musuh.JALAN and e._jeda == 0 and (pilih == null or e.datar().distance_squared_to(pemain.datar()) < pilih.datar().distance_squared_to(pemain.datar())):
			pilih = e
	if pilih != null and not pemain.mati():
		pilih.giliran = true


## Badan tidak saling menembus, kecuali saat pemain dash.
func _pisahkan() -> void:
	if pemain.mati() or pemain.state == Pemain.DASH or pemain.state == Pemain.PANJAT:
		return
	for e: Musuh in musuh:
		var d: Vector2 = pemain.datar() - e.datar()
		var rapat: float = pemain.jari + e.jari + 0.12
		if e.hancur() or e.tersembunyi() or absf(pemain.letak.y - e.letak.y) > 1.6 or d.length() >= rapat:
			continue
		var n: Vector2 = d.normalized() if d.length() > 0.01 else Vector2.RIGHT
		# Yang masih tidur tidak bergeser sama sekali, supaya tidak bisa didorong dari tempatnya.
		var bagi: float = 1.0 if e.tidur else (0.9 if e.bos else 0.6)
		var p: Vector2 = pemain.datar() + n * (rapat - d.length()) * bagi
		if medan.halang(p, pemain.jari * 0.9, pemain.letak.y + Medan.LANGKAH, pemain.letak.y + pemain.tinggi) == null:
			pemain.letak.x = p.x
			pemain.letak.z = p.y
		var q: Vector2 = e.datar() - n * (rapat - d.length()) * (1.0 - bagi)
		if medan.halang(q, e.jari * 0.9, e.letak.y + Medan.LANGKAH, e.letak.y + e.tinggi) == null:
			e.letak.x = q.x
			e.letak.z = q.y


# --- Mencari dan mengenai ------------------------------------------------------------------

func terdekat(dari: Vector3, jauh: float) -> Musuh:
	var pilih: Musuh = null
	for e: Musuh in musuh:
		if not e.hancur() and not e.tersembunyi() and e.letak.distance_to(dari) < jauh:
			jauh = e.letak.distance_to(dari)
			pilih = e
	return pilih


## Yang pukulan atau lemparannya paling cepat sampai. Bila tidak ada, yang terdekat.
func pengancam(dari: Vector3, jauh: float) -> RefCounted:
	var pilih: RefCounted = null
	var cepat: int = 999
	for e: Musuh in musuh:
		if e.menyerang() and not e.melempar() and e.letak.distance_to(dari) < jauh and e.sisa_siap() < cepat:
			cepat = e.sisa_siap()
			pilih = e
	for l: Lemparan in lemparan:
		if l.sisa_kena(pemain) < cepat:
			cepat = l.sisa_kena(pemain)
			pilih = l
	return pilih if pilih != null else terdekat(dari, jauh)


func tebas(siapa: Pemain, jangkau: float, lebar: float, luka: int, goyah: int, lama: int, dorong: float, sudah: Array) -> void:
	for e: Musuh in musuh:
		var d: Vector2 = e.datar() - siapa.datar()
		if e.hancur() or e.tersembunyi() or sudah.has(e) or d.length() > jangkau + e.jari or absf(e.letak.y - siapa.letak.y) > 1.9:
			continue
		if d.length() > 0.9 and absf(siapa.depan().angle_to(d)) > deg_to_rad(lebar * 0.5):
			continue
		sudah.append(e)
		var ke: Vector2 = d.normalized() if d.length() > 0.01 else siapa.depan()
		e.terima(luka, goyah, ke * dorong, 0.0, self)
		berhenti(lama + (4 if e.hancur() else 0))
		catat("kena", e.letak + Vector3(-ke.x * 0.25, minf(1.15, e.tinggi * 0.62), -ke.y * 0.25), {"siapa": e, "arah": ke, "kuat": lama, "nomor": siapa.tebasan})


func hantam(siapa: Pemain, jari: float, luka: int) -> void:
	catat("hantam", siapa.letak, {"jari": jari})
	berhenti(5)
	for e: Musuh in musuh:
		var d: Vector2 = e.datar() - siapa.datar()
		if e.hancur() or d.length() > jari + e.jari or absf(e.letak.y - siapa.letak.y) > 1.2:
			continue
		var ke: Vector2 = d.normalized() if d.length() > 0.01 else siapa.depan()
		e.terima(luka, 70, ke * 5.0, 7.0, self)
		catat("kena", e.letak + Vector3(0, minf(1.0, e.tinggi * 0.6), 0), {"siapa": e, "arah": ke, "kuat": 6, "nomor": 2})


# --- Dipanggil musuh -------------------------------------------------------------------------

func lempar_botol(dari: Musuh, di: Vector3, tuju: Vector3, terbang: int, luka: int) -> void:
	var l: Lemparan = Lemparan.new()
	l.jenis = Lemparan.BOTOL
	l.dari = dari
	l.luka = luka
	l.letak = di
	l.letak_lalu = di
	tuju.y = medan.lantai(Vector2(tuju.x, tuju.z), 0.08, tuju.y + 0.5)
	l.arahkan(tuju, terbang)
	lemparan.append(l)
	catat("lempar", di, {"benda": l, "siapa": dari})


func lempar_jarum(dari: Musuh, di: Vector3, laju: Vector2, luka: int) -> void:
	var l: Lemparan = Lemparan.new()
	l.jenis = Lemparan.JARUM
	l.dari = dari
	l.luka = luka
	l.letak = di
	l.letak_lalu = di
	l.laju = Vector3(laju.x, 0, laju.y)
	lemparan.append(l)
	catat("lempar", di, {"benda": l, "siapa": dari})


## Kait berantai: lurus seperti jarum, tapi yang kena ditarik ke pelemparnya.
func lempar_kait(dari: Musuh, di: Vector3, laju: Vector2, luka: int) -> void:
	lempar_jarum(dari, di, laju, luka)
	lemparan[-1].jenis = Lemparan.KAIT


func genang(di: Vector3, jari: float) -> void:
	genangan.append({"letak": di, "jari": jari, "sisa": GENANG_TICK})


func gelombang_kejut(dari: Musuh, di: Vector3, maks: float, luka: int) -> void:
	kejut.append({"letak": di, "jari": 1.6, "maks": maks, "luka": luka, "sudah": false})
	catat("kejut", di, {"siapa": dari, "jari": maks, "lama": (maks - 1.6) / LAJU_KEJUT})
