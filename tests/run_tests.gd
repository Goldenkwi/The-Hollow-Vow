extends SceneTree
## Runner tes tanpa plugin.
##   godot --headless --path . --script res://tests/run_tests.gd
## Tambahkan "-- nama" untuk menjalankan tes yang namanya mengandung teks itu,
## atau "-- test_dunia.gd" untuk satu berkas, lalu nama tes untuk menyaring lagi
## (awali dengan "!" untuk mengecualikannya). Berdiri sendiri, jadi
## beberapa proses boleh berjalan bersamaan.
## Kode keluar: 0 lulus, 1 ada yang gagal atau gagal dikompilasi, 2 runner macet.

const SUITES: Array[String] = [
	"res://tests/test_dunia.gd",
	"res://tests/test_dunia_layar.gd",
	"res://tests/test_babak.gd",
	"res://tests/test_simpanan.gd",
]
const TIME_LIMIT_MS: int = 180000

var _started: int = 0
var _finished: bool = false
var _watch: RefCounted = null
var _sandbox: String = ""


func _initialize() -> void:
	_started = Time.get_ticks_msec()
	_run()


## Penjaga waktu: tes yang menggantung tidak boleh menahan terminal selamanya.
func _process(_delta: float) -> bool:
	if not _finished and Time.get_ticks_msec() - _started > TIME_LIMIT_MS:
		_finished = true
		printerr("BATAL: tes belum selesai setelah %d detik." % floori(TIME_LIMIT_MS / 1000.0))
		_wipe(_sandbox)
		quit(2)
	return false


func _run() -> void:
	await process_frame
	_sandbox = "user://tes_terisolasi_%d/" % Time.get_ticks_usec()
	_attach_watch()
	var wanted: String = ""
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if not args.is_empty():
		wanted = args[0]

	var broken: Array[String] = _broken_scripts()
	if not broken.is_empty():
		printerr("\nTes tidak dijalankan. Skrip ini gagal dikompilasi:")
		for path: String in broken:
			printerr("  - " + path)
		printerr("Satu skrip rusak ikut menggagalkan skrip yang memuatnya. Mulai dari galat pertama di atas.")
		_finished = true
		quit(1)
		return

	var total: int = 0
	var checks: int = 0
	var failures: Array[String] = []
	var one_file: String = wanted if wanted.ends_with(".gd") else ""
	var skip: String = ""
	if one_file != "":
		wanted = args[1] if args.size() > 1 else ""
		if wanted.begins_with("!"):
			skip = wanted.substr(1)
			wanted = ""
	for path: String in SUITES:
		if one_file != "" and path.get_file() != one_file:
			continue
		var script: GDScript = load(path) as GDScript
		if script == null or not script.can_instantiate():
			failures.append("%s: skrip tidak bisa dimuat" % path)
			continue
		var suite: RefCounted = script.new()
		suite.set("tree", self)
		suite.set("sandbox", _sandbox + path.get_file().get_basename() + "/")
		print("\n%s" % path.get_file())
		for test_name: String in suite.call("test_names"):
			if (wanted != "" and not test_name.contains(wanted)) or (skip != "" and test_name.contains(skip)):
				continue
			total += 1
			var clock: int = Time.get_ticks_msec()
			var before: int = (suite.get("failures") as Array).size()
			suite.call("begin_test", test_name)
			_take_errors()
			var outcome: Variant = await suite.call(test_name)
			if typeof(outcome) != TYPE_BOOL or outcome != true:
				suite.call("fail", "berhenti sebelum selesai, kemungkinan galat runtime")
			for message: String in _take_errors():
				suite.call("fail", "galat engine: " + message)
			var clean: bool = (suite.get("failures") as Array).size() == before
			clock = Time.get_ticks_msec() - clock
			print("  %s %s%s" % ["ok   " if clean else "GAGAL", test_name, "  (%.1f dtk)" % (clock / 1000.0) if clock > 1500 else ""])
		checks += int(suite.get("checks"))
		failures.append_array(suite.get("failures") as Array)

	print("\n%d tes, %d pemeriksaan, %d kegagalan" % [total, checks, failures.size()])
	for failure: String in failures:
		printerr("  - " + failure)
	if _watch == null:
		print("Catatan: Logger tidak tersedia, galat di dalam _draw() tidak ikut dihitung.")
	else:
		OS.call("remove_logger", _watch)
	_wipe(_sandbox)
	_finished = true
	if total == 0:
		printerr("Tidak ada tes yang cocok.")
	quit(0 if failures.is_empty() and total > 0 else 1)


## Mengompilasi semua skrip lebih dulu. Tanpa ini, satu skrip rusak hanya terlihat
## sebagai "semua kelompok tes gagal dimuat" tanpa nama pelakunya.
func _broken_scripts() -> Array[String]:
	var broken: Array[String] = []
	var folders: Array[String] = ["res://scripts/", "res://versi/", "res://tests/"]
	while not folders.is_empty():
		var folder: String = folders.pop_back()
		for child: String in DirAccess.get_directories_at(folder):
			folders.append(folder + child + "/")
		for file: String in DirAccess.get_files_at(folder):
			# error_watch.gd memang tidak bisa dimuat sebelum Godot 4.5.
			if not file.ends_with(".gd") or file == "error_watch.gd":
				continue
			var script: GDScript = load(folder + file) as GDScript
			if script == null or not script.can_instantiate():
				broken.append(folder + file)
	return broken


func _attach_watch() -> void:
	if not ClassDB.class_exists("Logger") or not OS.has_method("add_logger"):
		return
	var script: GDScript = load("res://tests/error_watch.gd") as GDScript
	if script == null or not script.can_instantiate():
		return
	_watch = script.new()
	OS.call("add_logger", _watch)


func _take_errors() -> Array[String]:
	var messages: Array[String] = []
	if _watch != null:
		messages.assign(_watch.call("take") as Array)
	return messages


## Menghapus hanya folder sandbox yang dibuat runner ini.
func _wipe(path: String) -> void:
	if not path.begins_with("user://tes_terisolasi_") or not DirAccess.dir_exists_absolute(path):
		return
	for file: String in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(file))
	for folder: String in DirAccess.get_directories_at(path):
		_wipe(path.path_join(folder) + "/")
	DirAccess.remove_absolute(path)
