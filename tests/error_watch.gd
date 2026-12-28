extends Logger
## Menangkap galat engine dan skrip selama tes, termasuk galat di dalam _draw()
## yang tanpa ini hanya lewat sebagai teks. Butuh Godot 4.5 ke atas. Runner
## memuatnya secara dinamis dan tetap berjalan bila kelas Logger tidak ada.

var messages: Array[String] = []
var _lock: Mutex = Mutex.new()


func _log_error(function: String, file: String, line: int, code: String, rationale: String,
		_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
	if error_type == Logger.ERROR_TYPE_WARNING:
		return
	var detail: String = rationale if rationale != "" else code
	_lock.lock()
	messages.append("%s (%s:%d di %s)" % [detail, file, line, function])
	_lock.unlock()


func take() -> Array[String]:
	_lock.lock()
	var taken: Array[String] = messages.duplicate()
	messages.clear()
	_lock.unlock()
	return taken
