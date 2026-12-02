extends SceneTree

const SettingsScript = preload("res://scripts/game_settings.gd")
const TEST_PATH := "user://cartografo_phase5_settings_test.cfg"

func _initialize() -> void:
	var settings = SettingsScript.new()
	settings.text_scale = 1.3
	settings.high_contrast = true
	settings.haptics_enabled = false
	settings.battery_saver = true
	_assert(settings.save_to_file(TEST_PATH), "Settings should save to a local config file.")
	var restored = SettingsScript.new()
	_assert(restored.load_from_file(TEST_PATH), "Saved settings should load.")
	_assert(is_equal_approx(restored.text_scale, 1.3), "Text scale should persist.")
	_assert(restored.high_contrast, "High contrast preference should persist.")
	_assert(not restored.haptics_enabled, "Haptics preference should persist.")
	_assert(restored.battery_saver, "Battery saver preference should persist.")
	restored.text_scale = 9.0
	_assert(restored.save_to_file(TEST_PATH), "Settings should be saved after changing text scale.")
	var clamped = SettingsScript.new()
	_assert(clamped.load_from_file(TEST_PATH), "Clamped settings should load.")
	_assert(is_equal_approx(clamped.text_scale, 1.3), "Invalid text scale should be clamped to supported range.")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	print("All phase-five settings persistence and validation tests passed.")
	quit(0)

func _assert(condition: bool, message: String) -> void:
	if not condition:
		push_error("TEST FAILED: " + message)
		quit(1)
