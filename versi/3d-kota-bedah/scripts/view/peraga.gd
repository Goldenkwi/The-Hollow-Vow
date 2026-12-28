extends RefCounted
## Memilih pose dari keadaan simulasi, lalu memasangnya ke Rangka.

const Rangka := preload("res://versi/3d-kota-bedah/scripts/view/rangka.gd")
const Gerak := preload("res://versi/3d-kota-bedah/scripts/view/gerak.gd")
const Pemain := preload("res://versi/3d-kota-bedah/scripts/sim/pemain.gd")
const Musuh := preload("res://versi/3d-kota-bedah/scripts/sim/musuh.gd")
const Badan := preload("res://versi/3d-kota-bedah/scripts/sim/badan.gd")
const Kegiatan := preload("res://versi/3d-kota-bedah/scripts/view/dunia/kegiatan.gd")

const SALTO_TICK: float = 24.0
## Busur jejak tiap tebasan: sudut awal, sudut akhir (derajat, kanan positif), miring.
## Yang ketiga tegak: 90 lurus ke atas, 0 ke depan.
const BUSUR: Array = [[128.0, -112.0, 34.0], [-118.0, 124.0, 16.0], [150.0, -42.0, 0.0]]
const BUSUR_JARI: float = 1.62

var rangka: Rangka = null
var tokoh: GDScript = null
var panjang_langkah: float = 1.15
var waktu: float = 0.0
var fase: float = 0.0
var miring: float = 0.0
## Sudut hadap bos yang sudah berdiri di tempatnya sebelum pertarungan mulai. Ia menoleh lalu
## menjerit, bukan jatuh dari atas. INF: datang seperti biasa.
var semula: float = INF


static func letak(b: Badan, frak: float) -> Vector3:
	return b.letak_lalu.lerp(b.letak, frak)


func _tempat(b: Badan, frak: float) -> void:
	rangka.position = letak(b, frak)
	rangka.rotation.y = lerp_angle(b.hadap_lalu, b.hadap, frak)


## Mengembalikan benar selama bilah sedang lewat. sampel: titik bilah untuk jejak.
func kesatria(p: Pemain, frak: float, dt: float, sampel: Callable) -> bool:
	waktu += dt
	_tempat(p, frak)
	var laju: float = p.laju_datar().length()
	var belok: float = angle_difference(p.hadap_lalu, p.hadap) * 60.0
	miring = lerpf(miring, clampf(belok * 2.4, -16, 16) if p.state == Pemain.BEBAS and laju > 3.0 else 0.0, 1.0 - exp(-dt * 10.0))
	rangka.salto = 0.0
	var pose: Array[Vector3]
	var halus: float = 20.0
	match p.state:
		Pemain.BEBAS:
			if p.di_lantai:
				if p.mendarat < 7 and laju < 3.0:
					pose = Gerak.mendarat()
					halus = 30.0
				elif laju > 0.6:
					var cepat: float = clampf((laju - 1.0) / 5.0, 0.0, 1.0)
					fase = fposmod(fase + laju * dt / lerpf(1.08, 2.35, cepat), 1.0)
					pose = Gerak.lari(fase, cepat)
					pose[Rangka.PINGGUL_R].z += miring
					halus = 30.0
				else:
					pose = Gerak.siaga(waktu)
					halus = 13.0
			elif p.salto >= 0 and float(p.salto) < SALTO_TICK:
				var u: float = clampf((float(p.salto) + frak) / SALTO_TICK, 0.0, 1.0)
				pose = Gerak.salto()
				rangka.salto = smoothstep(0.0, 1.0, u) * TAU
				halus = 26.0
			else:
				pose = Gerak.lompat(clampf(p.laju.y / 11.0, -1.0, 1.0))
		Pemain.TEBAS:
			var aktif: bool = false
			# Beberapa titik di antara dua gambar, supaya jejaknya melengkung halus.
			var kini: float = p.alur_tebas(frak - 1.0)
			var lalu: float = p.alur_tebas(frak - 1.0 - dt * 60.0)
			if kini >= 0.95 and lalu <= 2.0 and lalu >= 0.0:
				aktif = true
				for k: int in 6:
					var u: float = lerpf(lalu, kini, float(k + 1) / 6.0) - 1.0
					if u >= 0.0 and u <= 1.0:
						_busur(p.tebasan, u, sampel)
			pose = _udara(Gerak.tebas(p.tebasan, maxf(0.0, kini)), p)
			halus = 200.0 if aktif else 42.0
			rangka.menuju(pose, 1.0 - exp(-dt * halus))
			return aktif
		Pemain.HANTAM:
			var u: float = (float(p.umur) + frak - 1.0) / float(Pemain.HANTAM_SIAP) * 0.95 if p.tahap == 0 else 1.2 if p.tahap == 1 else 2.0 + clampf((float(p.umur) - 8.0) / 8.0, 0.0, 1.0)
			pose = Gerak.hantam(u)
			rangka.menuju(pose, 1.0 - exp(-dt * 45.0))
			if p.tahap == 1:
				sampel.call(rangka.pangkal, rangka.ujung)
			return p.tahap == 1
		Pemain.DASH:
			pose = Gerak.dash()
			halus = 45.0
		Pemain.TANGKIS:
			pose = Gerak.tangkis(float(p.umur) / 6.0)
			halus = 60.0
		Pemain.PANJAT:
			pose = Gerak.panjat(clampf(float(p.umur) / float(Pemain.PANJAT_TICK), 0.0, 1.0))
			halus = 32.0
		_:
			pose = Gerak.luka()
			halus = 34.0
	rangka.menuju(pose, 1.0 - exp(-dt * halus))
	return false


## Jejaknya berupa sabit yang dibentuk sendiri, bukan mengikuti ujung bilah, supaya
## tetap terbaca dari belakang badan.
func _busur(nomor: int, u: float, sampel: Callable) -> void:
	var d: Array = BUSUR[nomor]
	var s: float = deg_to_rad(lerpf(float(d[0]), float(d[1]), 1.0 - pow(1.0 - u, 1.6)))
	var arah: Vector3 = Vector3(sin(s), 0, -cos(s)).rotated(Vector3.FORWARD, -deg_to_rad(float(d[2]))).rotated(Vector3.RIGHT, -0.42) if nomor < 2 else Vector3(0.12, sin(s), -cos(s))
	var pusat: Vector3 = rangka.global_transform * Vector3(0.05, 1.18 if nomor < 2 else 1.3, -0.12)
	arah = rangka.global_basis * arah
	var tebal: float = 0.1 + 0.5 * sin(PI * clampf(u * 1.05, 0.0, 1.0))
	sampel.call(pusat + arah * (BUSUR_JARI - tebal), pusat + arah * BUSUR_JARI)


## Di udara kakinya ditekuk, bukan berpijak.
static func _udara(pose: Array[Vector3], p: Pemain) -> Array[Vector3]:
	if not p.di_lantai:
		pose = pose.duplicate()
		pose[Rangka.KAKI_KA] = Vector3(0.13, 0.36, -0.32)
		pose[Rangka.KAKI_KI] = Vector3(-0.12, 0.44, 0.2)
		pose[Rangka.PINGGUL].y = 0.0
	return pose


## Menyiapkan sosok dari berkas tokohnya di view/tokoh/.
func siapkan_tokoh(naskah: GDScript, bentuk: Dictionary, induk: Node) -> void:
	tokoh = naskah
	rangka = Rangka.new()
	induk.add_child(rangka)
	rangka.siapkan(bentuk, naskah.UKURAN, naskah.gantung())
	rangka.panjang_senjata = naskah.PANJANG_SENJATA
	rangka.bahan.set_shader_parameter("nyala", naskah.NYALA)
	panjang_langkah = float(naskah.get_script_constant_map().get("LANGKAH", 0.68 * float(naskah.TINGGI)))
	var lengan: String = naskah.get_script_constant_map().get("LENGAN_AWAL", "")
	if lengan != "":
		naskah.pasang_lengan(rangka, lengan)


## Waktu tiap monster digeser menurut rumahnya, supaya yang sejenis tidak bergerak serempak.
func waktu_kerja(e: Musuh) -> float:
	return waktu + fposmod((e.kerja[0][1] as Vector2).x * 1.7, 9.0)


func _bekerja(e: Musuh, dt: float) -> void:
	if e.kerja_jalan:
		fase = fposmod(fase + e.laju_datar().length() * dt / panjang_langkah, 1.0)
	rangka.menuju(Kegiatan.gerak(tokoh, e.gerak_kerja(), fase, waktu_kerja(e)), 1.0 - exp(-dt * 7.0))
	rangka.goyang(dt)
	rangka.bahan.set_shader_parameter("putih", 0.0)


func musuh(e: Musuh, frak: float, dt: float) -> void:
	waktu += dt
	_tempat(e, frak)
	if "lengan" in e:
		tokoh.pasang_lengan(rangka, e.get("lengan"))
	if e.tidur and not e.kerja.is_empty():
		_bekerja(e, dt)
		return
	var pose: Array[Vector3]
	var halus: float = 14.0
	match e.state:
		Musuh.DATANG:
			var bangkit: bool = "bangkit" in e and int(e.get("bangkit")) > 0
			var lama: float = float(e.get("BANGKIT_TICK")) if bangkit else float(e.datang_tick)
			pose = tokoh.gerak("bangkit" if bangkit else "datang", clampf((float(e.umur) + frak - 1.0) / lama, 0.0, 1.0), waktu)
			halus = 60.0
			if not e.kerja.is_empty() and not bangkit:
				# Ia sedang bekerja, bukan terbaring: menoleh dan berdiri dari sikap kerjanya.
				pose = tokoh.gerak("datang", clampf(lerpf(0.5, 1.0, float(e.umur) / lama), 0.0, 1.0), waktu)
				halus = 9.0
			elif is_finite(semula) and not bangkit:
				var v: float = clampf((float(e.umur) + frak - 1.0) / lama, 0.0, 1.0)
				rangka.rotation.y = lerp_angle(semula, rangka.rotation.y, smoothstep(0.08, 0.42, v))
				pose = tokoh.gerak("diam", 0.0, waktu) if v < 0.36 else tokoh.gerak("jerit", inverse_lerp(0.36, 1.0, v) * 3.0, waktu)
				halus = 12.0
		Musuh.SIAP, Musuh.SERANG, Musuh.PULIH:
			var u: float = e.alur_serang(frak - 1.0)
			pose = tokoh.gerak(e.gerak_serang(), u, waktu)
			if e.gerak_serang() == "putar":
				rangka.rotation.y -= TAU * smoothstep(1.0, 2.15, u)
			halus = 40.0
		Musuh.GESER:
			pose = tokoh.gerak(e.geser_gerak, clampf((float(e.umur) + frak - 1.0) / float(e.geser_tick), 0.0, 1.0), waktu)
			halus = 34.0
		Musuh.LIMBUNG:
			if e.get("berlutut"):
				# Ia berhenti sendiri, bukan roboh karena dipukul: lututnya jatuh dulu, lalu tangannya
				# terulur. Makin terulur makin sedikit dihaluskan, supaya gemetarnya terlihat.
				var ulur: float = clampf((float(e.umur) + frak - 25.0) / 32.0, 0.0, 1.0)
				pose = tokoh.gerak("berlutut", ulur, waktu)
				halus = lerpf(9.0, 30.0, ulur)
			else:
				# Limbung karena sebuah surat punya sikapnya sendiri, lihat sikap di kepala_ahli.gd.
				var sikap: String = str(e.get("sikap")) if "sikap" in e else ""
				pose = tokoh.gerak("coba_berdiri" if e.get("mencoba") else (sikap if sikap != "" else "limbung"), clampf(float(e.umur) / float(maxi(1, e.lama_limbung)), 0.0, 1.0), waktu)
				if sikap == "gemetar":
					halus = 30.0
		_:
			fase = fposmod(fase + maxf(e.laju_datar().length(), 0.3) * dt / panjang_langkah, 1.0)
			pose = tokoh.gerak("jalan", fase, waktu)
	if e.kena < 9 and not e.menyerang() and not e.bos:
		pose = Rangka.campur(pose, tokoh.gerak("limbung", 0.0, waktu), 0.7)
		halus = 45.0
	rangka.menuju(pose, 1.0 - exp(-dt * halus))
	rangka.goyang(dt)
	rangka.bahan.set_shader_parameter("putih", (0.5 if e.bos else 0.85) if e.kena < 5 else 0.0)


## Tokoh yang tidak bertarung: diam, bicara, atau berjalan menurut naskah. toleh: putaran
## kepala tambahan dalam derajat, kiri positif.
func tokoh_diam(gerak: String, u: float, dt: float, halus: float = 8.0, toleh: float = 0.0) -> void:
	waktu += dt
	var pose: Array[Vector3] = tokoh.gerak(gerak, u, waktu)
	pose[Rangka.KEPALA_R].y += toleh
	rangka.menuju(pose, 1.0 - exp(-dt * halus))
	rangka.goyang(dt)
