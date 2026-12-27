class_name Ayar
extends RefCounted
static var _d := {}; const Y := "user://ayar.json"
static func yukle() -> void: if FileAccess.file_exists(Y): var j = JSON.parse_string(FileAccess.get_file_as_string(Y)); if j is Dictionary: _d = j
static func al(k: String, v = null): return _d.get(k, v)
static func koy(k: String, v) -> void: if _d.get(k) != v: _d[k] = v; var f := FileAccess.open(Y, FileAccess.WRITE); if f: f.store_string(JSON.stringify(_d))
