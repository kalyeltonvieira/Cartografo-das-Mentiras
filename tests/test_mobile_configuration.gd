extends SceneTree

func _initialize() -> void:
	_assert(int(ProjectSettings.get_setting("display/window/handheld/orientation", -1)) == 0, "Android must launch in landscape orientation.")
	_assert(int(ProjectSettings.get_setting("display/window/size/viewport_width", 0)) == 1280, "Landscape viewport width must be 1280.")
	_assert(int(ProjectSettings.get_setting("display/window/size/viewport_height", 0)) == 720, "Landscape viewport height must be 720.")
	_assert(str(ProjectSettings.get_setting("display/window/stretch/mode", "")) == "canvas_items", "UI must scale through canvas_items.")
	_assert(str(ProjectSettings.get_setting("display/window/stretch/aspect", "")) == "expand", "Landscape layout must expand to fill wider screens without distortion.")
	_assert(str(ProjectSettings.get_setting("application/config/icon", "")) == "res://assets/icon.svg", "The Android app must use the custom Cartógrafo icon.")
	_assert(ResourceLoader.exists("res://assets/icon.svg"), "The custom app icon must exist.")

	var export_config := ConfigFile.new()
	var load_error := export_config.load("res://export_presets.cfg")
	_assert(load_error == OK, "Android export preset must be readable.")
	_assert(int(export_config.get_value("preset.0.options", "version/code", 0)) >= 3, "Android version code must be incremented for upgrades.")
	_assert(str(export_config.get_value("preset.0.options", "version/name", "")) == "0.6.0", "Android export version must match project version.")

	print("All landscape 16:9, responsive stretch and Android upgrade configuration tests passed.")
	quit(0)

func _assert(condition: bool, message: String) -> void:
	if not condition:
		push_error("TEST FAILED: " + message)
		quit(1)
