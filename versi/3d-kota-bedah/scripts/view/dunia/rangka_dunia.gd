extends "res://versi/3d-kota-bedah/scripts/view/rangka_pemain.gd"
## Rangka kesatria yang potongannya bisa diganti cangkokan.

const Cangkokan := preload("res://versi/3d-kota-bedah/scripts/view/dunia/cangkokan.gd")
## Lengan bawah dan tangan bentuknya diganti RangkaPemain tiap gambar, jadi dipasang ulang.
const TIAP_GAMBAR: Array[String] = ["hasta_ka", "tangan_ka"]

var _asli: Dictionary = {}
var _ganti: Dictionary = {}
var _peti: bool = false
## Lengan kanannya cangkokan, jadi tidak bisa memegang apa-apa.
var senjata: bool = false
## Dagingnya sudah kembali.
var _utuh: bool = false


func siapkan(potongan: Dictionary, ukuran_badan: Dictionary, gantungan: Dictionary = {}) -> void:
	super.siapkan(potongan, ukuran_badan, gantungan)
	_asli = potongan


## cangkok: slot -> nama cangkokan. Pedang disimpan selama lengannya berganti.
func atur(cangkok: Dictionary, berpedang: bool, utuh: bool = false) -> void:
	for nama: String in _ganti:
		(bagian[nama] as MeshInstance3D).mesh = _asli[nama]
	_ganti.clear()
	_utuh = utuh
	senjata = cangkok.has("lengan")
	_peti = cangkok.get("lengan", "") == "lengan_peti"
	if utuh:
		_ganti.merge(Cangkokan.badan_utuh())
	for id: String in cangkok.values():
		_ganti.merge(Cangkokan.bentuk(id), true)
	for nama: String in _ganti:
		(bagian[nama] as MeshInstance3D).mesh = _ganti[nama]
	(bagian["pedang"] as Node3D).visible = berpedang and not senjata


func utuh() -> bool:
	return _utuh


## Lengan bawah dan tangan berdaging, dibuka atau dikepalkan menurut yang dipegangnya.
func _tangan_utuh(p: Array[Vector3]) -> void:
	var memegang: bool = (bagian["pedang"] as Node3D).visible
	for i: int in 2:
		var sisi: String = _sisi(i)
		var kepal: bool = memegang and (i == 0 or p[LAIN].x > MULAI_KEPAL)
		(bagian["hasta" + sisi] as MeshInstance3D).mesh = Cangkokan.badan_utuh()["hasta" + sisi]
		(bagian["tangan" + sisi] as MeshInstance3D).mesh = Cangkokan.tangan_utuh(_tanda(i), kepal)


## Jari tangan yang terulur ikut menutup. i: 0 kanan, 1 kiri.
func tutup_jari(i: int) -> void:
	if not _utuh:
		(bagian["tangan" + _sisi(i)] as MeshInstance3D).mesh = Tangan.lepas(_tanda(i), 2)


func pasang(p: Array[Vector3]) -> void:
	super.pasang(p)
	if _utuh:
		_tangan_utuh(p)
	if not senjata:
		return
	for nama: String in TIAP_GAMBAR:
		(bagian[nama] as MeshInstance3D).mesh = _ganti[nama]
	if _peti:
		# Tutup petinya dipegang seperti pedang, jadi letak dan arahnya mengikuti gagang.
		(bagian["tangan_ka"] as Node3D).transform = (bagian["pedang"] as Node3D).transform
		return
	# Senjatanya sekarang ujung lengannya sendiri.
	var h: Transform3D = (global_transform if is_inside_tree() else transform) * (bagian["hasta_ka"] as Node3D).transform
	pangkal = h * Vector3(0, -0.3, 0)
	ujung = h * Vector3(0, -0.9, 0)
