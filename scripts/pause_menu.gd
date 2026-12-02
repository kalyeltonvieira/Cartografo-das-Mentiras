class_name CartographerPauseMenu
extends CanvasLayer

signal preferences_changed
signal save_requested

var settings
var overlay_root: Control
var scale_buttons: Dictionary = {}
var contrast_toggle: CheckButton
var haptics_toggle: CheckButton
var battery_toggle: CheckButton
var feedback_label: Label

func setup(settings_model) -> void:
	settings = settings_model
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100

func _ready() -> void:
	_build_interface()

func toggle_menu() -> void:
	if overlay_root == null:
		return
	if overlay_root.visible:
		close_menu()
	else:
		open_menu()

func open_menu() -> void:
	if overlay_root == null:
		return
	overlay_root.visible = true
	get_tree().paused = true

func close_menu() -> void:
	if overlay_root == null:
		return
	overlay_root.visible = false
	get_tree().paused = false

func _build_interface() -> void:
	overlay_root = Control.new()
	overlay_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_root.visible = false
	overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_root.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(overlay_root)

	var dim := ColorRect.new()
	dim.color = Color(0.035, 0.045, 0.04, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_root.add_child(center)

	var panel := PanelContainer.new()
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var panel_width := maxf(260.0, minf(360.0, viewport_size.x - 24.0))
	panel.custom_minimum_size = Vector2(panel_width, 0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#f8f4eb")
	panel_style.border_color = Color("#d9d0bf")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(18)
	panel_style.content_margin_left = 18
	panel_style.content_margin_right = 18
	panel_style.content_margin_top = 16
	panel_style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(panel_width - 36.0, maxf(260.0, minf(420.0, viewport_size.y - 32.0)))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)

	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 9)
	scroll.add_child(stack)

	var title := Label.new()
	title.text = "JORNADA PAUSADA"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#2f3b34"))
	stack.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "As preferências ficam salvas neste dispositivo."
	subtitle.add_theme_font_size_override("font_size", 11)
	subtitle.add_theme_color_override("font_color", Color("#70786e"))
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(subtitle)

	var divider := ColorRect.new()
	divider.color = Color("#d9d0bf")
	divider.custom_minimum_size = Vector2(0, 1)
	stack.add_child(divider)

	var section := Label.new()
	section.text = "ACESSIBILIDADE · TAMANHO DO TEXTO"
	section.add_theme_font_size_override("font_size", 10)
	section.add_theme_color_override("font_color", Color("#3e5e49"))
	stack.add_child(section)

	var size_row := HBoxContainer.new()
	size_row.add_theme_constant_override("separation", 6)
	for option in [{"label":"100%","value":1.0},{"label":"115%","value":1.15},{"label":"130%","value":1.3}]:
		var button := _make_button(option["label"])
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_on_text_scale_selected.bind(float(option["value"])))
		scale_buttons[float(option["value"])] = button
		size_row.add_child(button)
	stack.add_child(size_row)

	contrast_toggle = CheckButton.new()
	contrast_toggle.text = "Contraste reforçado"
	contrast_toggle.custom_minimum_size = Vector2(0, 42)
	contrast_toggle.toggled.connect(_on_contrast_toggled)
	stack.add_child(contrast_toggle)

	haptics_toggle = CheckButton.new()
	haptics_toggle.text = "Vibração tátil"
	haptics_toggle.custom_minimum_size = Vector2(0, 42)
	haptics_toggle.toggled.connect(_on_haptics_toggled)
	stack.add_child(haptics_toggle)

	battery_toggle = CheckButton.new()
	battery_toggle.text = "Economia de bateria · 30 FPS"
	battery_toggle.custom_minimum_size = Vector2(0, 42)
	battery_toggle.toggled.connect(_on_battery_toggled)
	stack.add_child(battery_toggle)

	feedback_label = Label.new()
	feedback_label.text = "As alterações são aplicadas imediatamente."
	feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback_label.add_theme_font_size_override("font_size", 10)
	feedback_label.add_theme_color_override("font_color", Color("#70786e"))
	stack.add_child(feedback_label)

	var save_button := _make_button("Salvar progresso agora")
	save_button.custom_minimum_size = Vector2(0, 46)
	save_button.pressed.connect(func(): save_requested.emit())
	stack.add_child(save_button)

	var continue_button := _make_button("Continuar jornada")
	continue_button.custom_minimum_size = Vector2(0, 48)
	continue_button.pressed.connect(close_menu)
	stack.add_child(continue_button)
	_update_controls()

func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 42)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#f2ede3")
	normal.border_color = Color("#d9d0bf")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(10)
	normal.content_margin_left = 10
	normal.content_margin_right = 10
	normal.content_margin_top = 7
	normal.content_margin_bottom = 7
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("pressed", normal)
	button.add_theme_color_override("font_color", Color("#2f3b34"))
	button.add_theme_font_size_override("font_size", 11)
	return button

func _on_text_scale_selected(value: float) -> void:
	settings.text_scale = value
	_save_preferences()
	_trigger_haptic()
	preferences_changed.emit()
	_update_controls()

func _on_contrast_toggled(enabled: bool) -> void:
	settings.high_contrast = enabled
	_save_preferences()
	_trigger_haptic()
	preferences_changed.emit()
	_update_controls()

func _on_haptics_toggled(enabled: bool) -> void:
	settings.haptics_enabled = enabled
	_save_preferences()
	_trigger_haptic()
	_update_controls()

func _on_battery_toggled(enabled: bool) -> void:
	settings.battery_saver = enabled
	_save_preferences()
	preferences_changed.emit()
	_update_controls()

func _save_preferences() -> void:
	if settings.save_to_file():
		feedback_label.text = "Preferências salvas neste dispositivo."
	else:
		feedback_label.text = "Não foi possível salvar as preferências."

func _update_controls() -> void:
	for value in scale_buttons:
		var button: Button = scale_buttons[value]
		button.button_pressed = is_equal_approx(float(value), settings.text_scale)
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color("#ffe36e") if button.button_pressed else Color("#f2ede3")
		normal.border_color = Color("#111111") if settings.high_contrast else Color("#d9d0bf")
		normal.set_border_width_all(2 if settings.high_contrast else 1)
		normal.set_corner_radius_all(10)
		button.add_theme_stylebox_override("normal", normal)
		button.add_theme_stylebox_override("hover", normal)
		button.add_theme_stylebox_override("pressed", normal)
	if contrast_toggle != null:
		contrast_toggle.button_pressed = settings.high_contrast
	if haptics_toggle != null:
		haptics_toggle.button_pressed = settings.haptics_enabled
	if battery_toggle != null:
		battery_toggle.button_pressed = settings.battery_saver

func _trigger_haptic() -> void:
	if settings.haptics_enabled and OS.has_feature("android"):
		Input.vibrate_handheld(18)
