extends RefCounted
class_name DarkWhisperSave

const SAVE_PATH := "user://dark_whisper_save.cfg"

static func write(data: Dictionary) -> bool:
    var cfg := ConfigFile.new()
    for key in data:
        cfg.set_value("progress", key, data[key])
    return cfg.save(SAVE_PATH) == OK

static func read() -> Dictionary:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_PATH) != OK:
        return {}
    var result: Dictionary = {}
    for key in cfg.get_section_keys("progress"):
        result[key] = cfg.get_value("progress", key)
    return result

static func exists() -> bool:
    return FileAccess.file_exists(SAVE_PATH)

static func erase() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
