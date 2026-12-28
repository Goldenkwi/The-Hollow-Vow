extends RefCounted
## Tombol untuk satu tick. gerak sudah dalam arah dunia (x, z), panjang paling banyak 1.

var gerak: Vector2 = Vector2.ZERO
var lompat: bool = false
var lompat_tahan: bool = false
var tebas: bool = false
var tangkis: bool = false
var dash: bool = false


## Tekanan hanya berlaku satu tick, yang ditahan tetap.
func lepas_tekanan() -> void:
	lompat = false
	tebas = false
	tangkis = false
	dash = false
