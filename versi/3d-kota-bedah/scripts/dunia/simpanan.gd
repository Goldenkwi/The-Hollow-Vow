extends RefCounted
## Perjalanan di dunia terbuka, disimpan ke satu berkas JSON.
##
## Urutan tulis: berkas sementara, dibaca ulang, yang lama jadi cadangan, lalu berkas sementara
## menggantikannya. Listrik yang mati di titik mana pun menyisakan satu salinan utuh. Permainan
## lama memakai folder yang sama, tetapi berkasnya sendiri dan tidak disentuh dari sini.

const VERSI: int = 1
const NAMA: String = "kota_bedah"

## Tes menggantinya dengan folder sendiri.
static var folder: String = "user://"


static func jalur(akhiran: String = "") -> String:
	return folder.path_join(NAMA + akhiran + ".json")


static func ada() -> bool:
	return not baca().is_empty()


## Isi yang bisa diteruskan, atau kosong. Bila berkas utamanya rusak, cadangannya yang dipakai.
static func baca() -> Dictionary:
	var isi: Dictionary = _isi(jalur())
	return isi if not isi.is_empty() else _isi(jalur(".lama"))


static func tulis(isi: Dictionary) -> bool:
	isi["versi"] = VERSI
	if not DirAccess.dir_exists_absolute(folder) and DirAccess.make_dir_recursive_absolute(folder) != OK:
		return false
	var sementara: String = jalur(".baru")
	var f: FileAccess = FileAccess.open(sementara, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(isi, "\t"))
	f.close()
	if _isi(sementara).is_empty():
		return false
	if FileAccess.file_exists(jalur()):
		# Yang rusak disisihkan, supaya tidak menimpa cadangan yang masih sehat.
		var ke: String = jalur(".rusak" if _isi(jalur()).is_empty() else ".lama")
		if DirAccess.rename_absolute(jalur(), ke) != OK:
			return false
	return DirAccess.rename_absolute(sementara, jalur()) == OK


## Perjalanan baru menimpa yang lama di pintu pertamanya. Yang lama disalin dulu, jadi masih ada
## kalau pemain menyesal.
static func sisihkan() -> void:
	for akhiran: String in ["", ".lama"]:
		if not _isi(jalur(akhiran)).is_empty():
			DirAccess.copy_absolute(jalur(akhiran), jalur(".sebelumnya"))
			return


## Kosong berarti berkasnya tidak ada, rusak, atau dari versi lain.
static func _isi(dari: String) -> Dictionary:
	if not FileAccess.file_exists(dari):
		return {}
	var j: JSON = JSON.new()
	if j.parse(FileAccess.get_file_as_string(dari)) != OK or not (j.data is Dictionary):
		return {}
	var data: Dictionary = j.data
	var versi: Variant = data.get("versi", null)
	if not (versi is int or versi is float) or int(versi) != VERSI or not (data.get("arena", null) is Dictionary):
		return {}
	return data
