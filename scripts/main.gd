extends Control

const GameStateScript = preload("res://scripts/game_state.gd")
const MapCanvasScript = preload("res://scripts/map_canvas.gd")
const WorldPreviewScript = preload("res://scripts/world_preview.gd")
const SettingsScript = preload("res://scripts/game_settings.gd")
const PauseMenuScript = preload("res://scripts/pause_menu.gd")
const ExplorationScene: PackedScene = preload("res://scenes/exploration_world.tscn")

const COLORS := {
	"background": Color("#172723"), "paper": Color("#eee4cf"), "panel": Color("#f5eddd"),
	"ink": Color("#263a32"), "muted": Color("#788375"), "green": Color("#58795f"),
	"green_dark": Color("#304b3d"), "gold": Color("#c79a5b"), "line": Color("#d6c8af"),
	"cream": Color("#f4ecd9"), "deep": Color("#1e332e"), "teal": Color("#7fa9a0")
}

var game_state
var map_canvas
var world_preview
var exploration_world
var world_status_label: Label
var body_layout: BoxContainer
var map_panel: PanelContainer
var side_panel: VBoxContainer
var side_tabs: TabContainer
var map_tabs: TabContainer
var header_chapter_label: Label
var world_stage: Control
var npc_buttons: Dictionary = {}
var tool_buttons: Dictionary = {}
var selected_npc_id := ""
var selected_tool := "road"
var quote_label: Label
var testimony_meta_label: Label
var reality_label: Label
var journal_label: Label
var status_label: Label
var materialized_label: Label
var support_summary_label: Label
var credibility_label: Label
var evidence_label: Label
var confront_button: Button
var dialogue_choices_container: VBoxContainer
var chapter_title_label: Label
var chapter_progress_label: Label
var chapter_objectives_label: Label
var tutorial_hint_label: Label
var tutorial_dismiss_button: Button
var undo_button: Button
var settings
var page_margin: MarginContainer
var menu_button: Button
var pause_menu
var save_status_label: Label
var _autosave_elapsed := 0.0
var _last_autosaved_position := Vector2.ZERO

func _ready() -> void:
	settings = SettingsScript.new()
	settings.load_from_file()
	Engine.max_fps = 30 if settings.battery_saver else 60
	game_state = GameStateScript.new()
	game_state.load_from_file()
	game_state.state_changed.connect(_refresh_ui)
	game_state.state_changed.connect(_save_game_state)
	_build_interface()
	pause_menu = PauseMenuScript.new()
	pause_menu.setup(settings)
	add_child(pause_menu)
	pause_menu.preferences_changed.connect(_apply_accessibility_settings)
	pause_menu.save_requested.connect(_save_progress_now)
	get_viewport().size_changed.connect(_adapt_layout)
	_adapt_layout()
	_refresh_ui()
	_apply_accessibility_settings()
	_last_autosaved_position = game_state.get_player_position()

func _process(delta: float) -> void:
	if exploration_world == null or not is_instance_valid(exploration_world.player):
		return
	_autosave_elapsed += delta
	if _autosave_elapsed < 12.0:
		return
	_autosave_elapsed = 0.0
	var current_position: Vector2 = exploration_world.player.global_position
	if current_position.distance_to(_last_autosaved_position) >= 18.0:
		game_state.set_player_position(current_position)
		_save_game_state()

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = COLORS["background"]
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	page_margin = MarginContainer.new()
	page_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page_margin.add_theme_constant_override("margin_left", 18)
	page_margin.add_theme_constant_override("margin_right", 18)
	page_margin.add_theme_constant_override("margin_top", 12)
	page_margin.add_theme_constant_override("margin_bottom", 12)
	add_child(page_margin)

	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 10)
	page_margin.add_child(page)
	page.add_child(_build_header())

	var separator := ColorRect.new()
	separator.color = Color("#40564b")
	separator.custom_minimum_size = Vector2(0, 1)
	page.add_child(separator)

	body_layout = BoxContainer.new()
	body_layout.add_theme_constant_override("separation", 12)
	body_layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(body_layout)

	map_panel = _make_panel(COLORS["paper"], COLORS["line"], 18)
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_layout.add_child(map_panel)
	map_panel.add_child(_build_map_section())
	map_tabs.current_tab = 1

	side_panel = VBoxContainer.new()
	side_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_panel.custom_minimum_size = Vector2(318, 0)
	body_layout.add_child(side_panel)

	side_tabs = TabContainer.new()
	side_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_tabs.add_theme_font_size_override("font_size", 13)
	side_tabs.add_theme_color_override("font_selected_color", COLORS["cream"])
	side_tabs.add_theme_color_override("font_unselected_color", Color("#a8b5a7"))
	var side_selected_tab := StyleBoxFlat.new()
	side_selected_tab.bg_color = Color("#395448")
	side_selected_tab.border_color = Color("#637d67")
	side_selected_tab.set_border_width_all(1)
	side_selected_tab.set_corner_radius_all(8)
	side_selected_tab.content_margin_left = 12
	side_selected_tab.content_margin_right = 12
	side_selected_tab.content_margin_top = 6
	side_selected_tab.content_margin_bottom = 6
	side_tabs.add_theme_stylebox_override("tab_selected", side_selected_tab)
	var side_unselected_tab := StyleBoxFlat.new()
	side_unselected_tab.bg_color = Color("#263c34")
	side_unselected_tab.set_corner_radius_all(8)
	side_unselected_tab.content_margin_left = 12
	side_unselected_tab.content_margin_right = 12
	side_unselected_tab.content_margin_top = 6
	side_unselected_tab.content_margin_bottom = 6
	side_tabs.add_theme_stylebox_override("tab_unselected", side_unselected_tab)
	var side_page_style := StyleBoxFlat.new()
	side_page_style.bg_color = Color("#1f342e")
	side_page_style.set_corner_radius_all(12)
	side_page_style.content_margin_left = 7
	side_page_style.content_margin_right = 7
	side_page_style.content_margin_top = 7
	side_page_style.content_margin_bottom = 7
	side_tabs.add_theme_stylebox_override("panel", side_page_style)
	side_panel.add_child(side_tabs)

	var voices_scroll := _make_scroll_page(_build_testimony_section())
	side_tabs.add_child(voices_scroll)
	side_tabs.set_tab_title(0, "VOZES")

	var journal_page := VBoxContainer.new()
	journal_page.add_theme_constant_override("separation", 10)
	journal_page.add_child(_build_chapter_section())
	journal_page.add_child(_build_journal_section())
	side_tabs.add_child(_make_scroll_page(journal_page))
	side_tabs.set_tab_title(1, "JORNADA")

	side_tabs.add_child(_make_scroll_page(_build_world_section()))
	side_tabs.set_tab_title(2, "MUNDO")


func _make_scroll_page(content: Control) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	return scroll


func _build_header() -> Control:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 62)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)

	var emblem := PanelContainer.new()
	var emblem_style := StyleBoxFlat.new()
	emblem_style.bg_color = Color("#c69a5c")
	emblem_style.set_corner_radius_all(13)
	emblem_style.content_margin_left = 12
	emblem_style.content_margin_right = 12
	emblem_style.content_margin_top = 7
	emblem_style.content_margin_bottom = 7
	emblem.add_theme_stylebox_override("panel", emblem_style)
	var emblem_mark := Label.new()
	emblem_mark.text = "✦"
	emblem_mark.add_theme_color_override("font_color", Color("#1e332e"))
	emblem_mark.add_theme_font_size_override("font_size", 24)
	emblem.add_child(emblem_mark)
	row.add_child(emblem)

	var title_stack := VBoxContainer.new()
	title_stack.add_theme_constant_override("separation", 0)
	row.add_child(title_stack)
	var eyebrow := _label("ATLAS DE RUMORES   /   HISTÓRIA INTERATIVA", 10, Color("#b7c6b6"), true)
	title_stack.add_child(eyebrow)
	var title := _label("Cartógrafo das Mentiras", 23, COLORS["cream"], true)
	title_stack.add_child(title)
	var subtitle := _label("O que é lembrado ganha forma.", 11, Color("#a9b8a8"), false)
	title_stack.add_child(subtitle)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	var chapter_chip := PanelContainer.new()
	var chip_style := StyleBoxFlat.new()
	chip_style.bg_color = Color("#2b4038")
	chip_style.border_color = Color("#496452")
	chip_style.set_border_width_all(1)
	chip_style.set_corner_radius_all(10)
	chip_style.content_margin_left = 14
	chip_style.content_margin_right = 14
	chip_style.content_margin_top = 8
	chip_style.content_margin_bottom = 8
	chapter_chip.add_theme_stylebox_override("panel", chip_style)
	header_chapter_label = _label("CAPÍTULO 01", 12, Color("#e7d3a9"), true)
	chapter_chip.add_child(header_chapter_label)
	row.add_child(chapter_chip)

	save_status_label = _label("●  SALVO", 10, Color("#a9c8a8"), true)
	row.add_child(save_status_label)

	menu_button = _make_button("PAUSAR")
	menu_button.custom_minimum_size = Vector2(92, 42)
	menu_button.pressed.connect(_on_pause_pressed)
	row.add_child(menu_button)
	return row


func _build_map_section() -> Control:
	map_tabs = TabContainer.new()
	map_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_tabs.add_theme_font_size_override("font_size", 13)
	map_tabs.add_theme_color_override("font_selected_color", COLORS["ink"])
	map_tabs.add_theme_color_override("font_unselected_color", COLORS["muted"])

	var map_page_style := StyleBoxFlat.new()
	map_page_style.bg_color = COLORS["paper"]
	map_page_style.set_corner_radius_all(12)
	map_page_style.content_margin_left = 12
	map_page_style.content_margin_right = 12
	map_page_style.content_margin_top = 10
	map_page_style.content_margin_bottom = 10
	map_tabs.add_theme_stylebox_override("panel", map_page_style)

	var selected_tab_style := StyleBoxFlat.new()
	selected_tab_style.bg_color = Color("#d8e1d0")
	selected_tab_style.set_corner_radius_all(8)
	selected_tab_style.content_margin_left = 12
	selected_tab_style.content_margin_right = 12
	selected_tab_style.content_margin_top = 6
	selected_tab_style.content_margin_bottom = 6
	map_tabs.add_theme_stylebox_override("tab_selected", selected_tab_style)

	var unselected_tab_style := StyleBoxFlat.new()
	unselected_tab_style.bg_color = Color("#e3dac6")
	unselected_tab_style.set_corner_radius_all(8)
	unselected_tab_style.content_margin_left = 12
	unselected_tab_style.content_margin_right = 12
	unselected_tab_style.content_margin_top = 6
	unselected_tab_style.content_margin_bottom = 6
	map_tabs.add_theme_stylebox_override("tab_unselected", unselected_tab_style)

	map_tabs.add_child(_build_map_editor_page())
	map_tabs.set_tab_title(0, "  CARTA  ")
	map_tabs.add_child(_build_exploration_page())
	map_tabs.set_tab_title(1, "  EXPLORAÇÃO  ")
	map_tabs.current_tab = 1
	return map_tabs


func _build_map_editor_page() -> Control:
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 10)
	var heading := HBoxContainer.new()
	var title := _label("O MAPA INACABADO", 15, COLORS["ink"], true)
	heading.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(spacer)
	heading.add_child(_label("N   ·   LESTE", 11, COLORS["green_dark"], true))
	stack.add_child(heading)

	var instruction := _label("Desenhe o que ouviu. Uma linha só se torna real quando alguém acredita nela.", 13, Color("#596653"), false)
	instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(instruction)

	map_canvas = MapCanvasScript.new()
	map_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_canvas.custom_minimum_size = Vector2(320, 300)
	map_canvas.stroke_created.connect(_on_stroke_created)
	map_canvas.erase_requested.connect(_on_erase_requested)
	stack.add_child(map_canvas)

	var toolbar := HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 8)
	toolbar.add_child(_make_tool_button("Estrada", "road"))
	toolbar.add_child(_make_tool_button("Ponte", "bridge"))
	toolbar.add_child(_make_tool_button("Bosque", "forest"))
	toolbar.add_child(_make_tool_button("Apagar", "erase"))
	stack.add_child(toolbar)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	status_label = _label("Ferramenta selecionada: estrada", 12, COLORS["green_dark"], true)
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(status_label)
	undo_button = _make_button("Desfazer")
	undo_button.custom_minimum_size = Vector2(108, 40)
	undo_button.pressed.connect(_on_undo_pressed)
	footer.add_child(undo_button)
	stack.add_child(footer)
	return stack


func _build_exploration_page() -> Control:
	world_stage = Control.new()
	world_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	world_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	world_stage.custom_minimum_size = Vector2(480, 340)
	world_stage.clip_contents = true

	var stage_back := ColorRect.new()
	stage_back.color = Color("#243c35")
	stage_back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_stage.add_child(stage_back)

	var viewport_container := SubViewportContainer.new()
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	viewport_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_stage.add_child(viewport_container)

	var world_viewport := SubViewport.new()
	world_viewport.size = Vector2i(1280, 720)
	world_viewport.handle_input_locally = true
	world_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	exploration_world = ExplorationScene.instantiate()
	exploration_world.setup(game_state)
	exploration_world.status_changed.connect(_on_exploration_status_changed)
	world_viewport.add_child(exploration_world)
	viewport_container.add_child(world_viewport)

	var top_status := PanelContainer.new()
	top_status.set_anchors_preset(Control.PRESET_TOP_LEFT)
	top_status.offset_left = 14
	top_status.offset_top = 14
	top_status.offset_right = 520
	top_status.offset_bottom = 62
	var status_style := StyleBoxFlat.new()
	status_style.bg_color = Color("#1c302b", 0.90)
	status_style.border_color = Color("#8ea18a", 0.42)
	status_style.set_border_width_all(1)
	status_style.set_corner_radius_all(12)
	status_style.content_margin_left = 14
	status_style.content_margin_right = 14
	status_style.content_margin_top = 8
	status_style.content_margin_bottom = 8
	top_status.add_theme_stylebox_override("panel", status_style)
	world_status_label = _label("A vila espera pela próxima lembrança.", 12, Color("#f3ead6"), true)
	world_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top_status.add_child(world_status_label)
	world_stage.add_child(top_status)

	var controls_panel := PanelContainer.new()
	controls_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	controls_panel.offset_left = 14
	controls_panel.offset_top = -132
	controls_panel.offset_right = 178
	controls_panel.offset_bottom = -14
	var controls_style := StyleBoxFlat.new()
	controls_style.bg_color = Color("#1b2d29", 0.88)
	controls_style.border_color = Color("#a9b59c", 0.45)
	controls_style.set_border_width_all(1)
	controls_style.set_corner_radius_all(16)
	controls_style.content_margin_left = 8
	controls_style.content_margin_right = 8
	controls_style.content_margin_top = 7
	controls_style.content_margin_bottom = 7
	controls_panel.add_theme_stylebox_override("panel", controls_style)
	var dpad := GridContainer.new()
	dpad.columns = 3
	dpad.add_theme_constant_override("h_separation", 4)
	dpad.add_theme_constant_override("v_separation", 4)
	for direction in ["", "up", "", "left", "down", "right"]:
		if direction == "":
			var spacer := Control.new()
			spacer.custom_minimum_size = Vector2(44, 38)
			dpad.add_child(spacer)
		else:
			var symbol: String = {"up":"▲", "down":"▼", "left":"◀", "right":"▶"}[direction]
			dpad.add_child(_make_move_button(symbol, direction))
	controls_panel.add_child(dpad)
	world_stage.add_child(controls_panel)

	var interact := _make_overlay_button("INVESTIGAR", true)
	interact.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	interact.offset_left = -166
	interact.offset_top = -82
	interact.offset_right = -14
	interact.offset_bottom = -14
	interact.pressed.connect(exploration_world.try_interact)
	world_stage.add_child(interact)

	return world_stage


func _make_overlay_button(caption: String, emphasized: bool = false) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(46, 38)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 12)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#d8b77a") if emphasized else Color("#2b463d", 0.96)
	style.border_color = Color("#f4e8cb") if emphasized else Color("#9aaf9a", 0.62)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)
	button.add_theme_color_override("font_color", Color("#26352d") if emphasized else Color("#f3ead6"))
	return button


func _make_move_button(symbol: String, direction: String) -> Button:
	var button := _make_overlay_button(symbol)
	button.button_down.connect(exploration_world.set_touch_direction.bind(direction, true))
	button.button_up.connect(exploration_world.set_touch_direction.bind(direction, false))
	return button


func _on_exploration_status_changed(message: String) -> void:
	if world_status_label != null:
		world_status_label.text = message


func _make_tool_button(title: String, tool: String) -> Button:
	var button := _make_button(title)
	button.toggle_mode = true
	button.custom_minimum_size = Vector2(0, 46)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(_on_tool_pressed.bind(tool))
	tool_buttons[tool] = button
	_style_button(button, tool == selected_tool)
	return button


func _build_testimony_section() -> Control:
	var panel := _make_panel(COLORS["panel"], COLORS["line"], 16)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 9)
	panel.add_child(stack)

	stack.add_child(_label("AS VOZES DA ALDEIA", 15, COLORS["ink"], true))
	var intro := _label("Cada morador guarda uma versão diferente do passado.", 12, COLORS["muted"], false)
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(intro)

	for npc in GameStateScript.NPCS:
		var button := Button.new()
		button.text = "%s     ·     conversar" % npc["name"]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, 44)
		button.add_theme_font_size_override("font_size", 13)
		button.pressed.connect(_on_npc_pressed.bind(npc["id"]))
		_style_button(button, false)
		npc_buttons[npc["id"]] = button
		stack.add_child(button)

	var divider := ColorRect.new()
	divider.color = COLORS["line"]
	divider.custom_minimum_size = Vector2(0, 1)
	stack.add_child(divider)

	quote_label = _label("Escolha uma voz para ouvir novamente. Cada morador guarda uma versão diferente do passado.", 14, COLORS["ink"], false)
	quote_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quote_label.custom_minimum_size = Vector2(0, 72)
	stack.add_child(quote_label)
	testimony_meta_label = _label("TESTEMUNHO AINDA NÃO INVESTIGADO", 10, COLORS["muted"], true)
	stack.add_child(testimony_meta_label)
	credibility_label = _label("Escolha uma testemunha para consultar.", 12, COLORS["green_dark"], true)
	stack.add_child(credibility_label)
	evidence_label = _label("VESTÍGIOS  ·  nenhum descoberto", 11, COLORS["muted"], false)
	evidence_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(evidence_label)

	confront_button = _make_button("Confrontar Tomé")
	confront_button.visible = false
	confront_button.custom_minimum_size = Vector2(0, 44)
	confront_button.pressed.connect(_on_confront_tome_pressed)
	stack.add_child(confront_button)

	dialogue_choices_container = VBoxContainer.new()
	dialogue_choices_container.add_theme_constant_override("separation", 6)
	stack.add_child(dialogue_choices_container)
	return panel


func _build_world_section() -> Control:
	var panel := _make_panel(COLORS["panel"], COLORS["line"], 16)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 10)
	panel.add_child(stack)

	var heading := HBoxContainer.new()
	heading.add_child(_label("O MUNDO RESPONDE", 15, COLORS["ink"], true))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(spacer)
	materialized_label = _label("0 / 0", 14, COLORS["green_dark"], true)
	heading.add_child(materialized_label)
	stack.add_child(heading)

	world_preview = WorldPreviewScript.new()
	world_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	world_preview.custom_minimum_size = Vector2(240, 170)
	stack.add_child(world_preview)

	reality_label = _label("O cenário ainda aguarda suas primeiras linhas.", 13, COLORS["muted"], false)
	reality_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(reality_label)
	support_summary_label = _label("Converse com os moradores para dar força aos desenhos.", 12, COLORS["green_dark"], false)
	support_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(support_summary_label)
	return panel


func _build_chapter_section() -> Control:
	var panel := _make_panel(COLORS["panel"], COLORS["line"], 16)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 9)
	panel.add_child(stack)

	stack.add_child(_label("DIÁRIO DE JORNADA", 12, COLORS["green_dark"], true))
	chapter_title_label = _label("Capítulo 01 · A ponte esquecida", 17, COLORS["ink"], true)
	chapter_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(chapter_title_label)
	chapter_progress_label = _label("0 / 7 objetivos", 12, COLORS["muted"], true)
	stack.add_child(chapter_progress_label)

	var progress_track := ProgressBar.new()
	progress_track.name = "ChapterProgress"
	progress_track.show_percentage = false
	progress_track.custom_minimum_size = Vector2(0, 8)
	progress_track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var track_style := StyleBoxFlat.new()
	track_style.bg_color = Color("#dfd5c1")
	track_style.set_corner_radius_all(4)
	progress_track.add_theme_stylebox_override("background", track_style)
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color("#6f8f6e")
	fill_style.set_corner_radius_all(4)
	progress_track.add_theme_stylebox_override("fill", fill_style)
	stack.add_child(progress_track)

	chapter_objectives_label = _label("", 12, COLORS["ink"], false)
	chapter_objectives_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(chapter_objectives_label)

	var divider := ColorRect.new()
	divider.color = COLORS["line"]
	divider.custom_minimum_size = Vector2(0, 1)
	stack.add_child(divider)
	tutorial_hint_label = _label("", 12, COLORS["green_dark"], false)
	tutorial_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(tutorial_hint_label)
	tutorial_dismiss_button = _make_button("Entendi")
	tutorial_dismiss_button.custom_minimum_size = Vector2(0, 40)
	tutorial_dismiss_button.pressed.connect(_on_dismiss_tutorial_pressed)
	stack.add_child(tutorial_dismiss_button)
	return panel


func _build_journal_section() -> Control:
	var panel := _make_panel(COLORS["panel"], COLORS["line"], 16)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 7)
	panel.add_child(stack)
	stack.add_child(_label("ÚLTIMOS REGISTROS", 12, COLORS["green_dark"], true))
	journal_label = _label("O caderno está vazio. Suas descobertas aparecerão aqui.", 12, COLORS["muted"], false)
	journal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(journal_label)
	return panel


func _adapt_layout() -> void:
	if body_layout == null or map_panel == null or side_panel == null:
		return
	var viewport_size := get_viewport_rect().size
	var compact := viewport_size.x < 980.0
	page_margin.add_theme_constant_override("margin_left", 10 if compact else 18)
	page_margin.add_theme_constant_override("margin_right", 10 if compact else 18)
	page_margin.add_theme_constant_override("margin_top", 8 if compact else 12)
	page_margin.add_theme_constant_override("margin_bottom", 8 if compact else 12)
	body_layout.vertical = compact
	if compact:
		map_panel.custom_minimum_size = Vector2(0, 390)
		side_panel.custom_minimum_size = Vector2(0, 300)
		world_stage.custom_minimum_size = Vector2(340, 320)
	else:
		map_panel.custom_minimum_size = Vector2(0, 0)
		side_panel.custom_minimum_size = Vector2(300, 0)
		world_stage.custom_minimum_size = Vector2(480, 340)
	map_canvas.custom_minimum_size = Vector2(320, 280)


func _on_pause_pressed() -> void:
	if pause_menu != null:
		pause_menu.toggle_menu()

func _save_progress_now() -> void:
	if exploration_world != null:
		exploration_world.persist_player_location()
	_save_game_state()
	_trigger_haptic()

func _trigger_haptic() -> void:
	if settings != null and settings.haptics_enabled and OS.has_feature("android"):
		Input.vibrate_handheld(18)

func _apply_accessibility_settings() -> void:
	Engine.max_fps = 30 if settings.battery_saver else 60
	if map_canvas != null:
		map_canvas.high_contrast = settings.high_contrast
		map_canvas.queue_redraw()
	_apply_accessibility_to_node(self)

func _apply_accessibility_to_node(node: Node) -> void:
	if node is Label or node is Button:
		var control := node as Control
		if not control.has_meta("a11y_base_font_size"):
			control.set_meta("a11y_base_font_size", control.get_theme_font_size("font_size"))
		var base_size := int(control.get_meta("a11y_base_font_size"))
		control.add_theme_font_size_override("font_size", maxi(9, roundi(float(base_size) * settings.text_scale)))
		if node is Label:
			if not control.has_meta("a11y_base_font_color"):
				control.set_meta("a11y_base_font_color", control.get_theme_color("font_color"))
			var base_color: Color = control.get_meta("a11y_base_font_color")
			control.add_theme_color_override("font_color", Color("#111111") if settings.high_contrast else base_color)
		elif node is Button:
			var button := node as Button
			_style_button(button, button.button_pressed)
			if settings.high_contrast:
				button.add_theme_color_override("font_color", Color("#000000"))
	for child in node.get_children():
		_apply_accessibility_to_node(child)

func _make_panel(fill: Color, border: Color, radius: int = 16) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 13
	style.content_margin_top = 12
	style.content_margin_right = 13
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _label(value: String, font_size: int, color: Color, bold: bool) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if bold:
		label.add_theme_color_override("font_shadow_color", Color("#000000", 0.08))
	return label


func _make_button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(0, 42)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 13)
	_style_button(button, false)
	return button


func _style_button(button: Button, selected: bool) -> void:
	var fill := Color("#dce7d7") if selected else Color("#fbf6ea")
	var stroke := Color("#8da68b") if selected else Color("#d3c7b2")
	if settings != null and settings.high_contrast:
		fill = Color("#fffdf5") if not selected else Color("#ffe36e")
		stroke = Color("#111111")
	var normal := StyleBoxFlat.new()
	normal.bg_color = fill
	normal.border_color = stroke
	normal.set_border_width_all(2 if settings != null and settings.high_contrast else 1)
	normal.set_corner_radius_all(11)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	normal.content_margin_top = 7
	normal.content_margin_bottom = 7
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#e8e4d7") if not selected else Color("#d2dfce")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#cad8c5")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var button_ink := Color("#101010") if settings != null and settings.high_contrast else COLORS["ink"]
	var button_accent := Color("#000000") if settings != null and settings.high_contrast else COLORS["green_dark"]
	button.add_theme_color_override("font_color", button_ink)
	button.add_theme_color_override("font_hover_color", button_accent)
	button.add_theme_color_override("font_pressed_color", button_accent)
	button.add_theme_color_override("font_disabled_color", Color("#8e9687"))

func _on_tool_pressed(tool: String) -> void:
	selected_tool = tool
	map_canvas.active_tool = tool
	for key in tool_buttons:
		var button: Button = tool_buttons[key]
		button.button_pressed = key == tool
		_style_button(button,key == tool)
	var names := {"road":"estrada","bridge":"ponte","forest":"bosque","erase":"borracha"}
	status_label.text = "Ferramenta: %s" % names[tool]

func _on_npc_pressed(npc_id: String) -> void:
	selected_npc_id = npc_id
	var npc: Dictionary = game_state.ask_npc(npc_id)
	if npc.is_empty():
		return
	quote_label.text = "“%s”" % npc["quote"]
	var facts: Dictionary = npc["facts"]
	var labels: Array[String] = []
	for kind in ["bridge","forest","road"]:
		var opinion: String = facts.get(kind,"unknown")
		if opinion == "believe":
			labels.append("confirma %s" % _kind_name(kind).to_lower())
		elif opinion == "deny":
			labels.append("nega %s" % _kind_name(kind).to_lower())
	testimony_meta_label.text = "   ·   ".join(PackedStringArray(labels)).to_upper() if not labels.is_empty() else "SEM TESTEMUNHO SOBRE ESTES LUGARES"
	credibility_label.text = "Credibilidade: %d/100 · %s" % [game_state.get_credibility(npc_id), game_state.get_credibility_label(npc_id)]
	_rebuild_dialogue_choices()
	_refresh_ui()

func _on_confront_tome_pressed() -> void:
	var confession: String = game_state.confront_npc("tome")
	quote_label.text = "“%s”" % confession
	testimony_meta_label.text = "MENTIRA DELIBERADA CONFIRMADA POR EVIDÊNCIAS"
	_rebuild_dialogue_choices()
	credibility_label.text = "Credibilidade: %d/100 · %s" % [game_state.get_credibility("tome"), game_state.get_credibility_label("tome")]
	_refresh_ui()

func _rebuild_dialogue_choices() -> void:
	if dialogue_choices_container == null:
		return
	for child in dialogue_choices_container.get_children():
		child.queue_free()
	if selected_npc_id == "tome" and game_state.was_confronted("tome") and not game_state.chapter_choices.has("tome_response"):
		var heading := _label("O QUE VOCÊ RESPONDE?",9,COLORS["muted"],true)
		dialogue_choices_container.add_child(heading)
		var forgive := _make_button("Ouvir antes de julgar")
		forgive.pressed.connect(_on_story_choice_pressed.bind("tome_forgive"))
		dialogue_choices_container.add_child(forgive)
		var expose := _make_button("Revelar a mentira à aldeia")
		expose.pressed.connect(_on_story_choice_pressed.bind("tome_expose"))
		dialogue_choices_container.add_child(expose)
	elif selected_npc_id == "bento" and game_state.is_chapter_unlocked("bell") and game_state.has_questioned("bento") and game_state.has_evidence("bell_clapper") and not game_state.chapter_choices.has("bell_fate"):
		var heading := _label("O DESTINO DO SINO",9,COLORS["muted"],true)
		dialogue_choices_container.add_child(heading)
		var ring := _make_button("Devolver o som ao sino")
		ring.pressed.connect(_on_story_choice_pressed.bind("bell_ring"))
		dialogue_choices_container.add_child(ring)
		var silence := _make_button("Preservar o silêncio")
		silence.pressed.connect(_on_story_choice_pressed.bind("bell_silence"))
		dialogue_choices_container.add_child(silence)

func _on_story_choice_pressed(choice_id: String) -> void:
	var result: Dictionary = game_state.choose_story_option(choice_id)
	quote_label.text = "“%s”" % result["message"]
	if result["success"]:
		testimony_meta_label.text = "ESCOLHA REGISTRADA NO CADERNO"
	_rebuild_dialogue_choices()
	_refresh_ui()

func _on_dismiss_tutorial_pressed() -> void:
	game_state.dismiss_tutorial_hint()
	_refresh_ui()

func _save_game_state() -> void:
	if game_state != null and game_state.save_to_file():
		_last_autosaved_position = game_state.get_player_position()
		_autosave_elapsed = 0.0
		if save_status_label != null:
			save_status_label.text = "SALVO"

func _on_stroke_created(kind: String, points: PackedVector2Array) -> void:
	game_state.add_element(kind,points)
	_refresh_ui()

func _on_erase_requested(position: Vector2) -> void:
	if not game_state.erase_nearest(position):
		status_label.text = "Nenhum traço próximo para apagar."
	_refresh_ui()

func _on_undo_pressed() -> void:
	if not game_state.undo_last_element():
		status_label.text = "O mapa ainda está em branco."
	_refresh_ui()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if exploration_world != null:
			exploration_world.persist_player_location()
		_save_game_state()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if pause_menu != null:
			pause_menu.toggle_menu()

func _refresh_ui() -> void:
	if map_canvas == null:
		return
	map_canvas.set_elements(game_state.elements)
	if exploration_world != null:
		exploration_world.refresh_beliefs()
	world_preview.set_elements(game_state.elements)
	materialized_label.text = "%d / %d" % [game_state.get_materialized_count(),game_state.elements.size()]
	var living: Array[String] = []
	for kind in ["bridge","forest","road"]:
		var belief: Dictionary = game_state.get_belief(kind)
		var state_name := "sem testemunhas"
		if belief["exists"]:
			state_name = "instável" if belief["stability"] == "unstable" else "estável"
		living.append("%s: %s" % [_kind_name(kind),state_name])
	support_summary_label.text = "   ·   ".join(living)
	var evidence_names: Array[String] = game_state.get_evidence_summary()
	evidence_label.text = "EVIDÊNCIAS  ·  " + (" · ".join(evidence_names) if not evidence_names.is_empty() else "nenhuma descoberta")
	confront_button.visible = selected_npc_id == "tome" and game_state.has_intentional_lie("tome", "bridge") and not game_state.was_confronted("tome")
	_update_chapter_panel()
	_rebuild_dialogue_choices()
	if selected_npc_id != "":
		credibility_label.text = "Credibilidade: %d/100 · %s" % [game_state.get_credibility(selected_npc_id), game_state.get_credibility_label(selected_npc_id)]
	var present_count: int = game_state.get_materialized_count()
	if present_count == 0:
		reality_label.text = "Nenhuma estrutura ganhou forma ainda. Um desenho precisa de ao menos uma testemunha sem oposição suficiente."
	elif present_count == 1:
		reality_label.text = "Uma parte do vilarejo reconheceu seu desenho. A realidade ainda pode vacilar."
	else:
		reality_label.text = "O vilarejo está mudando. Algumas lembranças começaram a ganhar peso sobre o mundo."
	journal_label.text = "\n".join(game_state.get_latest_journal())
	_apply_accessibility_to_node(self)
	for npc in GameStateScript.NPCS:
		var button: Button = npc_buttons[npc["id"]]
		var heard: bool = game_state.has_questioned(npc["id"])
		button.text = ("✓   %s   ·   ouvido" if heard else "＋   %s   ·   conversar") % npc["name"]
		_style_button(button,npc["id"] == selected_npc_id)
	undo_button.disabled = game_state.elements.is_empty()
	if selected_npc_id == "":
		quote_label.text = "Escolha uma voz para ouvir novamente. Cada morador guarda uma versão diferente do passado."
		testimony_meta_label.text = "SELECIONE UM MORADOR PARA CONSULTAR"
		credibility_label.text = "Escolha uma testemunha para consultar."

func _update_chapter_panel() -> void:
	var progress: Dictionary = game_state.get_chapter_progress()
	chapter_title_label.text = progress["title"]
	chapter_progress_label.text = "%d / %d objetivos concluídos" % [progress["completed"], progress["total"]]
	if header_chapter_label != null:
		header_chapter_label.text = progress["title"].to_upper()
	var progress_bar := chapter_progress_label.get_parent().get_node_or_null("ChapterProgress") as ProgressBar
	if progress_bar != null:
		progress_bar.value = 100.0 * float(progress["completed"]) / maxf(1.0, float(progress["total"]))
	var lines: Array[String] = []
	for objective in progress["objectives"]:
		var marker := "✓" if objective["done"] else "○"
		lines.append("%s  %s" % [marker, objective["title"]])
	if progress["chapter_id"] == "complete":
		lines.append("✓  Jornada inicial concluída")
	chapter_objectives_label.text = "\n".join(lines)
	var hint: String = game_state.get_tutorial_hint()
	tutorial_hint_label.text = hint
	tutorial_hint_label.visible = not hint.is_empty()
	tutorial_dismiss_button.visible = not hint.is_empty()

func _kind_name(kind: String) -> String:
	return {"bridge":"Ponte","forest":"Bosque","road":"Estrada"}.get(kind,kind.capitalize())
