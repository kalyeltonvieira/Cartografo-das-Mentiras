class_name CartographerSettings
extends RefCounted

const DEFAULT_PATH := "user://cartografo_settings.cfg"

var text_scale: float = 1.0
var high_contrast: bool = false
var haptics_enabled: bool = true
var battery_saver: bool = false

func load_from_file(path: String = DEFAULT_PATH) -> bool:
	var config := ConfigFile.new()
	var error := config.load(path)
	if error != OK:
		return false
	text_scale = clampf(float(config.get_value("accessibility", "text_scale", 1.0)), 1.0, 1.3)
	high_contrast = bool(config.get_value("accessibility", "high_contrast", false))
	haptics_enabled = bool(config.get_value("device", "haptics_enabled", true))
	battery_saver = bool(config.get_value("performance", "battery_saver", false))
	return true

func save_to_file(path: String = DEFAULT_PATH) -> bool:
	var config := ConfigFile.new()
	config.set_value("accessibility", "text_scale", clampf(text_scale, 1.0, 1.3))
	config.set_value("accessibility", "high_contrast", high_contrast)
	config.set_value("device", "haptics_enabled", haptics_enabled)
	config.set_value("performance", "battery_saver", battery_saver)
	return config.save(path) == OK
