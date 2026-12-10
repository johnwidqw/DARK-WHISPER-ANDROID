extends RefCounted
class_name DarkWhisperDeviceProfile

static func apply(root: Node) -> String:
    var mobile := OS.has_feature("mobile") or OS.has_feature("android")
    var profile := "BALANCED" if mobile else "HIGH"
    var quality := "auto"
    var cfg := ConfigFile.new()
    if cfg.load("user://settings.cfg") == OK:
        quality = str(cfg.get_value("graphics", "quality", "auto"))
    if quality == "auto":
        profile = "BALANCED" if mobile else "HIGH"
    else:
        profile = quality.to_upper()
    _apply_lights(root, profile != "LOW")
    if mobile:
        Engine.max_fps = 60 if profile == "HIGH" else 30
    else:
        Engine.max_fps = 120 if profile == "HIGH" else 60
    return profile

static func _apply_lights(node: Node, shadows: bool) -> void:
    for child in node.get_children():
        if child is Light3D:
            child.shadow_enabled = shadows
        _apply_lights(child, shadows)
