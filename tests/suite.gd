extends RefCounted
## Dasar satu kelompok tes. Fungsi berawalan test_ ditemukan otomatis.
## Setiap tes wajib berakhir dengan "return true". Bila galat runtime memotong
## fungsinya, nilai itu tidak pernah kembali dan tes dicatat gagal.

var tree: SceneTree = null
## Folder save khusus tes. Tidak pernah menunjuk ke save pemain.
var sandbox: String = ""
var checks: int = 0
var failures: Array[String] = []
var _current: String = ""


func test_names() -> Array[String]:
	var names: Array[String] = []
	for method: Dictionary in get_method_list():
		var method_name: String = str(method["name"])
		if method_name.begins_with("test_") and method_name != "test_names" and not names.has(method_name):
			names.append(method_name)
	return names


func begin_test(test_name: String) -> void:
	_current = test_name


func fail(message: String) -> void:
	failures.append("%s: %s" % [_current, message])


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		fail(message)


func equal(actual: Variant, expected: Variant, message: String) -> void:
	checks += 1
	if typeof(actual) != typeof(expected) or actual != expected:
		fail("%s (dapat %s, harusnya %s)" % [message, str(actual), str(expected)])


func near(actual: float, expected: float, margin: float, message: String) -> void:
	checks += 1
	if absf(actual - expected) > margin:
		fail("%s (dapat %.3f, harusnya %.3f +/- %.3f)" % [message, actual, expected, margin])
