extends RefCounted
## Gambar Daging Lo di luar pertarungan: lewat dari jauh, memungut tulang, dan menunggu di
## gerbang. Aturannya di dunia/daging_lewat.gd. utama: dunia_utama.gd, pemilik kolam tokoh.

const DagingLewat := preload("res://versi/3d-kota-bedah/scripts/dunia/daging_lewat.gd")
const DenahDunia := preload("res://versi/3d-kota-bedah/scripts/dunia/denah.gd")
const Peraga := preload("res://versi/3d-kota-bedah/scripts/view/peraga.gd")
const Efek := preload("res://versi/3d-kota-bedah/scripts/view/efek.gd")
const TulangCurian := preload("res://versi/3d-kota-bedah/scripts/view/dunia/tulang_curian.gd")

## Tempat ia menarik jeruji gerbang, menghadap ke luar. Sama dengan letaknya di WILAYAH.
const GERBANG: Vector3 = Vector3(2.0, DenahDunia.TENGAH, 47.0)
const GERBANG_HADAP: float = PI
const JAUH: float = 52.0

var utama: Node = null
var sosok: Peraga = null
var _jenis: String = ""
var _tulang: Array = []
var _gerak: String = ""


func lepas() -> void:
	if sosok != null:
		utama.call("_simpan", _jenis, sosok)
		sosok = null


func _siapkan(tulang: Array) -> void:
	var jenis: String = "daging_berdiri" if tulang.has("kaki") else "daging"
	if sosok != null and jenis == _jenis and tulang == _tulang:
		return
	lepas()
	_jenis = jenis
	_tulang = tulang.duplicate()
	sosok = utama.call("_ambil", jenis)
	TulangCurian.pasang(sosok.rangka, jenis, tulang)
	_gerak = ""


func gambar(arena: Object, tulang: Array, dt: float, frak: float) -> void:
	var d: DagingLewat = arena.daging
	var jaga: bool = not d.ada() and arena.menunggu_di_gerbang()
	if not d.ada() and not jaga:
		lepas()
		return
	_siapkan(tulang)
	var di: Vector3 = GERBANG if jaga else d.letak_lalu.lerp(d.letak, frak)
	var tampak: bool = di.distance_to(arena.pemain.letak) < JAUH and utama.panggung.tampak(DenahDunia.ruang(di + Vector3(0, 0.3, 0)))
	sosok.rangka.visible = tampak
	if not tampak:
		return
	sosok.rangka.position = di
	sosok.rangka.rotation.y = GERBANG_HADAP if jaga else lerp_angle(d.hadap_lalu, d.hadap, frak)
	var gerak: String = "coba" if jaga else d.gerak
	var u: float = 0.0 if jaga else d.u
	if gerak == "jalan":
		var laju: float = Vector2(d.letak.x - d.letak_lalu.x, d.letak.z - d.letak_lalu.z).length() * 60.0
		sosok.fase = fposmod(sosok.fase + dt * laju / sosok.panjang_langkah, 1.0)
		u = sosok.fase
	if gerak != _gerak and (_gerak == "" or gerak == "datang"):
		sosok.rangka.pasang(sosok.tokoh.gerak(gerak, u, 0.0))
	if gerak == "datang" and d.u >= 0.36 and d.u - dt * 60.0 / float(DagingLewat.JATUH) < 0.36:
		utama.efek.hambur(di + Vector3(0, 0.15, 0), 26, Efek.MERAH, 3.0, Vector3(0, 0.5, 0), 0.07, 0.7, 1.6)
	_gerak = gerak
	sosok.tokoh_diam(gerak, u, dt, 60.0 if gerak == "datang" else 26.0 if gerak == "jalan" else 12.0)
