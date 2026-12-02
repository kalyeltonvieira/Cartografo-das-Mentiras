extends Node2D

signal status_changed(message: String)
signal discovery_completed

const RouteRules = preload("res://scripts/route_rules.gd")
const WORLD_SIZE := Vector2(1800, 1100)
const RIVER_LEFT := 760.0
const RIVER_RIGHT := 900.0
const RIVER_CENTER_Y := 520.0
const FOREST_GATE_X := 1210.0
const MEMORY_POSITION := Vector2(1515, 520)
const INTERACTION_DISTANCE := 104.0
const EVIDENCE_SITES: Array[Dictionary] = [
	{"id":"stone_anchor","position":Vector2(690, 520),"label":"Pedra antiga"},
	{"id":"ferry_ledger","position":Vector2(625, 700),"label":"Livro molhado"},
	{"id":"memory_fragment","position":MEMORY_POSITION,"label":"Fragmento"},
	{"id":"bell_clapper","position":Vector2(1650, 850),"label":"Badalo antigo"}
]

@onready var player: CharacterBody2D = $Player

var game_state
var bridge_blocker_shape: CollisionShape2D
var forest_gate_shape: CollisionShape2D
var bridge_exists := false
var forest_exists := false
var _has_synced_once := false
var _visual_clock := 0.0


func setup(state) -> void:
	game_state = state
	if game_state != null and not game_state.state_changed.is_connected(_on_game_state_changed):
		game_state.state_changed.connect(_on_game_state_changed)


func _ready() -> void:
	_build_world_collisions()
	if game_state != null:
		player.position = game_state.get_player_position()
	_sync_from_game_state()


func _process(delta: float) -> void:
	_visual_clock += delta
	if int(_visual_clock * 8.0) != int((_visual_clock - delta) * 8.0):
		queue_redraw()


func refresh_beliefs() -> void:
	_sync_from_game_state()


func set_touch_direction(direction: String, pressed: bool) -> void:
	player.set_touch_direction(direction, pressed)


func _build_world_collisions() -> void:
	_add_collision_box(Vector2(900, -24), Vector2(1840, 48))
	_add_collision_box(Vector2(900, 1124), Vector2(1840, 48))
	_add_collision_box(Vector2(-24, 550), Vector2(48, 1200))
	_add_collision_box(Vector2(1824, 550), Vector2(48, 1200))

	# O rio é uma barreira contínua. A ponte desativa apenas o bloco central.
	_add_collision_box(Vector2(830, 225), Vector2(140, 450))
	_add_collision_box(Vector2(830, 845), Vector2(140, 510))
	_add_collision_box(Vector2(830, 467), Vector2(140, 34))
	_add_collision_box(Vector2(830, 573), Vector2(140, 34))
	bridge_blocker_shape = _add_collision_box(Vector2(830, 520), Vector2(140, 72))

	# A mata tem uma segunda passagem, fechada até que uma voz a sustente.
	_add_collision_box(Vector2(FOREST_GATE_X, 225), Vector2(44, 450))
	_add_collision_box(Vector2(FOREST_GATE_X, 845), Vector2(44, 510))
	_add_collision_box(Vector2(FOREST_GATE_X, 467), Vector2(44, 34))
	_add_collision_box(Vector2(FOREST_GATE_X, 573), Vector2(44, 34))
	forest_gate_shape = _add_collision_box(Vector2(FOREST_GATE_X, 520), Vector2(44, 72))

	# Casas e ruínas que dão escala e obrigam o jogador a contornar obstáculos.
	_add_collision_box(Vector2(270, 360), Vector2(94, 82))
	_add_collision_box(Vector2(430, 770), Vector2(112, 88))
	_add_collision_box(Vector2(560, 300), Vector2(78, 68))


func _add_collision_box(center: Vector2, dimensions: Vector2) -> CollisionShape2D:
	var body := StaticBody2D.new()
	body.position = center
	body.collision_layer = 1
	body.collision_mask = 1
	add_child(body)
	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = dimensions
	collision.shape = rectangle
	body.add_child(collision)
	return collision


func _on_game_state_changed() -> void:
	_sync_from_game_state()


func _sync_from_game_state() -> void:
	if game_state == null:
		return
	var next_bridge := RouteRules.can_cross_river(game_state)
	var next_forest := RouteRules.can_enter_forest(game_state)
	if _has_synced_once and bridge_exists and not next_bridge:
		if player.global_position.x > RIVER_LEFT - 24.0:
			player.global_position = Vector2(RIVER_LEFT - 48.0, clampf(player.global_position.y, 120.0, 980.0))
			status_changed.emit("A ponte foi esquecida. A realidade o devolveu à margem segura.")
	if _has_synced_once and forest_exists and not next_forest:
		if player.global_position.x > FOREST_GATE_X:
			player.global_position = Vector2(FOREST_GATE_X - 56.0, clampf(player.global_position.y, 120.0, 980.0))
			status_changed.emit("A mata desapareceu. Você voltou até o limite conhecido.")
	bridge_exists = next_bridge
	forest_exists = next_forest
	if bridge_blocker_shape != null:
		bridge_blocker_shape.set_deferred("disabled", bridge_exists)
	if forest_gate_shape != null:
		forest_gate_shape.set_deferred("disabled", forest_exists)
	_has_synced_once = true
	queue_redraw()
	_emit_world_status()


func _emit_world_status() -> void:
	if game_state != null and game_state.get_current_chapter_id() == "complete":
		status_changed.emit("Os dois capítulos estão concluídos. Suas escolhas permanecem registradas.")
	elif game_state != null and game_state.is_chapter_unlocked("bell"):
		status_changed.emit("Capítulo 02: procure o badalo sem sino no fundo do bosque.")
	elif game_state != null and game_state.memory_fragment_found:
		status_changed.emit("Fragmento recuperado. A lembrança agora faz parte do seu caderno.")
	elif not bridge_exists:
		status_changed.emit("O rio está bloqueado. Ouça os moradores e desenhe uma ponte que eles sustentem.")
	elif not forest_exists:
		status_changed.emit("A ponte existe. Desenhe o bosque e procure os vestígios na margem.")
	else:
		status_changed.emit("Evidências encontradas: %d / %d. Investigue os brilhos e confronte as versões dos moradores." % [game_state.get_evidence_count(), EVIDENCE_SITES.size()])


func try_interact() -> void:
	if game_state == null:
		return
	var nearest_id := ""
	var nearest_distance := INTERACTION_DISTANCE
	for site in EVIDENCE_SITES:
		var evidence_id: String = site["id"]
		if game_state.has_evidence(evidence_id):
			continue
		if evidence_id == "memory_fragment" and not forest_exists:
			continue
		if evidence_id == "bell_clapper" and (not forest_exists or not game_state.is_chapter_unlocked("bell")):
			continue
		var distance: float = player.global_position.distance_to(site["position"])
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_id = evidence_id
	if nearest_id == "":
		if not forest_exists:
			status_changed.emit("Nada ao alcance. O fragmento só pode ser alcançado quando a mata existir.")
		else:
			status_changed.emit("Nada ao alcance. Aproxime-se de um vestígio e toque em Investigar.")
		return
	if game_state.reveal_evidence(nearest_id):
		match nearest_id:
			"stone_anchor":
				status_changed.emit("Você encontrou a pedra de amarração. O encaixe prova que uma ponte já cruzou o rio.")
			"ferry_ledger":
				status_changed.emit("O livro do embarcadouro registra a assinatura de Tomé nos reparos da ponte. Você agora tem prova de uma mentira deliberada.")
			"memory_fragment":
				discovery_completed.emit()
				status_changed.emit("Você recuperou um fragmento de memória: a avó de Lia aparece mostrando uma trilha escondida no bosque.")
			"bell_clapper":
				status_changed.emit("Você encontrou o badalo do sino antigo. Bento precisa ver esta inscrição.")
		queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E or event.keycode == KEY_SPACE:
			try_interact()
			get_viewport().set_input_as_handled()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#8da979"), true)
	_draw_ground_details()
	_draw_paths()
	_draw_village()
	_draw_river()
	_draw_bridge()
	_draw_forest()
	_draw_road()
	_draw_evidence_markers()
	_draw_labels()


func _draw_ground_details() -> void:
	# Grandes manchas de vegetação dão profundidade sem esconder os caminhos.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 0), Vector2(680, 0), Vector2(735, 165), Vector2(700, 400),
		Vector2(725, 760), Vector2(650, 1100), Vector2(0, 1100)
	]), Color("#a6b886"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(930, 0), Vector2(1800, 0), Vector2(1800, 1100),
		Vector2(930, 1100), Vector2(965, 760), Vector2(940, 320)
	]), Color("#829e70"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(60, 875), Vector2(260, 820), Vector2(500, 880),
		Vector2(610, 1100), Vector2(0, 1100)
	]), Color("#91a978", 0.72))

	for index in range(155):
		var x := fmod(float(index * 173 + 71), WORLD_SIZE.x)
		var y := fmod(float(index * 97 + 43), WORLD_SIZE.y)
		var width := 5.0 + float(index % 4) * 2.0
		var tint := Color("#c1c995", 0.46) if index % 2 == 0 else Color("#5f805d", 0.28)
		draw_line(Vector2(x, y), Vector2(x + width, y - 4.0 - float(index % 3)), tint, 2.0)

	for index in range(34):
		var x := 36.0 + fmod(float(index * 127), 690.0)
		var y := 70.0 + fmod(float(index * 211), 970.0)
		if absf(x - 520.0) < 100.0 and absf(y - 520.0) < 150.0:
			continue
		draw_circle(Vector2(x, y), 2.2, Color("#e4d7a7", 0.66))
		draw_circle(Vector2(x + 3, y - 2), 1.3, Color("#f0e4b9", 0.75))

	# Relevos suaves, pedras de margem e manchas de vegetação do vale.
	_draw_ellipse(Vector2(160, 180), 145, 48, Color("#c0c894", 0.22))
	_draw_ellipse(Vector2(430, 930), 190, 60, Color("#6e9165", 0.14))
	_draw_ellipse(Vector2(1050, 210), 115, 42, Color("#b4c38d", 0.14))
	for contour in range(4):
		var offset := float(contour) * 17.0
		draw_arc(Vector2(160, 180), 72.0 + offset, 0.25, PI * 1.65, 44, Color("#718960", 0.16), 1.5)
		draw_arc(Vector2(430, 930), 95.0 + offset, PI * 1.1, TAU - 0.3, 44, Color("#d3d0a0", 0.12), 1.4)
	for index in range(24):
		var x := 35.0 + fmod(float(index * 91), 680.0)
		var y := 170.0 + fmod(float(index * 157), 820.0)
		if absf(x - 520.0) < 75.0 and absf(y - 540.0) < 90.0:
			continue
		var rock_size := 3.0 + float(index % 4)
		_draw_ellipse(Vector2(x + 3, y + 3), rock_size * 1.5, rock_size * 0.8, Color("#596f54", 0.24))
		_draw_ellipse(Vector2(x, y), rock_size * 1.3, rock_size * 0.72, Color("#b1aa86", 0.72))
		_draw_ellipse(Vector2(x - 1, y - 1), rock_size * 0.7, rock_size * 0.34, Color("#e0d5af", 0.7))
	for index in range(18):
		var flower_pos := Vector2(70.0 + fmod(float(index * 113), 660.0), 120.0 + fmod(float(index * 197), 940.0))
		if flower_pos.distance_to(Vector2(520, 540)) < 110.0:
			continue
		var flower_color := Color("#e7d7a0") if index % 2 == 0 else Color("#d5c7a5")
		draw_line(flower_pos, flower_pos + Vector2(0, 8), Color("#557d55"), 1.5)
		draw_circle(flower_pos, 2.5, flower_color)


func _draw_paths() -> void:
	# Trilhas antigas atravessam o gramado e ligam a praça às casas.
	var path_a := PackedVector2Array([
		Vector2(70, 575), Vector2(190, 550), Vector2(325, 566),
		Vector2(440, 540), Vector2(585, 555), Vector2(705, 520)
	])
	_draw_painted_path(path_a, 44.0, Color("#b9a27c"), Color("#d7c39a"))
	var path_b := PackedVector2Array([
		Vector2(300, 385), Vector2(330, 465), Vector2(420, 510), Vector2(520, 520)
	])
	_draw_painted_path(path_b, 24.0, Color("#b6a17e"), Color("#d9c6a0"))
	var path_c := PackedVector2Array([
		Vector2(440, 750), Vector2(500, 695), Vector2(570, 650), Vector2(640, 590)
	])
	_draw_painted_path(path_c, 27.0, Color("#b09a76"), Color("#d7c39a"))


func _draw_painted_path(points: PackedVector2Array, outer_width: float, outer: Color, inner: Color) -> void:
	draw_polyline(points, outer, outer_width, true)
	draw_polyline(points, inner, outer_width * 0.72, true)
	draw_polyline(points, Color("#eadcb8", 0.46), 2.0, true)


func _draw_village() -> void:
	_draw_house(Vector2(220, 330), Color("#eee1c9"))
	_draw_house(Vector2(390, 735), Color("#e5d7bd"))
	_draw_house(Vector2(530, 265), Color("#e9ddc6"))

	# Poço da praça com aro de pedra, água e cobertura de madeira.
	_draw_ellipse(Vector2(520, 568), 48, 24, Color("#6d8060", 0.28))
	draw_circle(Vector2(520, 540), 43, Color("#9caa91"))
	draw_circle(Vector2(520, 540), 34, Color("#d5c8a8"))
	draw_circle(Vector2(520, 540), 24, Color("#6e9690"))
	draw_circle(Vector2(520, 540), 17, Color("#90b9b0"))
	draw_arc(Vector2(520, 540), 39, PI * 0.1, PI * 0.9, 24, Color("#eee3c9"), 3.0)

	# Cercas baixas e pequenos canteiros junto às casas.
	for index in range(7):
		var x := 115.0 + float(index) * 19.0
		draw_line(Vector2(x, 430), Vector2(x, 454), Color("#7d694c"), 3.0)
	draw_line(Vector2(112, 436), Vector2(242, 436), Color("#b69a6b"), 3.0)
	draw_line(Vector2(112, 450), Vector2(242, 450), Color("#b69a6b"), 3.0)
	for index in range(12):
		var x := 95.0 + float(index) * 12.0
		var y := 835.0 + sin(float(index) * 0.8) * 9.0
		draw_line(Vector2(x, y), Vector2(x + 2, y - 10), Color("#5d794f"), 2.0)
		draw_circle(Vector2(x + 2, y - 11), 3.0, Color("#e1bd7a"))


func _draw_house(position: Vector2, wall_color: Color) -> void:
	_draw_ellipse(position + Vector2(4, 49), 65, 25, Color("#3e5744", 0.30))
	# Parede e alpendre.
	draw_rect(Rect2(position + Vector2(-46, -8), Vector2(92, 67)), Color("#6e5a43"), true)
	draw_rect(Rect2(position + Vector2(-42, -17), Vector2(84, 66)), wall_color, true)
	draw_rect(Rect2(position + Vector2(-36, -11), Vector2(72, 6)), Color("#f7edda"), true)
	# Telhado em duas águas, com sombra, beiral e ripas.
	draw_colored_polygon(PackedVector2Array([
		position + Vector2(-58, -13), position + Vector2(0, -64),
		position + Vector2(58, -13), position + Vector2(50, -3),
		position + Vector2(-50, -3)
	]), Color("#634d43"))
	draw_colored_polygon(PackedVector2Array([
		position + Vector2(-54, -16), position + Vector2(0, -61),
		position + Vector2(54, -16), position + Vector2(0, -28)
	]), Color("#986653"))
	draw_line(position + Vector2(-45, -18), position + Vector2(0, -55), Color("#bb8667"), 3.0)
	draw_line(position + Vector2(0, -55), position + Vector2(45, -18), Color("#bb8667"), 3.0)
	for index in range(4):
		var y := -36.0 + float(index) * 7.0
		draw_line(position + Vector2(-35, y), position + Vector2(0, y - 19), Color("#805849", 0.8), 1.5)
		draw_line(position + Vector2(0, y - 19), position + Vector2(35, y), Color("#805849", 0.8), 1.5)
	# Porta, degrau e janela com reflexo.
	draw_rect(Rect2(position + Vector2(-10, 20), Vector2(20, 29)), Color("#74543f"), true)
	draw_circle(position + Vector2(5, 34), 1.8, Color("#d7b06f"))
	draw_rect(Rect2(position + Vector2(23, 1), Vector2(15, 17)), Color("#6f8980"), true)
	draw_rect(Rect2(position + Vector2(25, 3), Vector2(11, 13)), Color("#a9c8b8"), true)
	draw_line(position + Vector2(30, 3), position + Vector2(30, 16), Color("#eee6d1"), 1.5)
	draw_line(position + Vector2(25, 9), position + Vector2(36, 9), Color("#eee6d1"), 1.5)
	draw_rect(Rect2(position + Vector2(-15, 49), Vector2(30, 5)), Color("#b6a17e"), true)


func _draw_river() -> void:
	# Margens orgânicas, água azul-esverdeada e pequenas ondas.
	draw_rect(Rect2(Vector2(RIVER_LEFT - 18, 0), Vector2(RIVER_RIGHT - RIVER_LEFT + 36, WORLD_SIZE.y)), Color("#b5b38d"), true)
	draw_rect(Rect2(Vector2(RIVER_LEFT, 0), Vector2(RIVER_RIGHT - RIVER_LEFT, WORLD_SIZE.y)), Color("#4e8f91"), true)
	draw_rect(Rect2(Vector2(RIVER_LEFT + 11, 0), Vector2(RIVER_RIGHT - RIVER_LEFT - 22, WORLD_SIZE.y)), Color("#67a5a3", 0.78), true)
	for index in range(30):
		var y := float(index) * 39.0 + 16.0
		var x := RIVER_LEFT + 21.0 + fmod(float(index * 43), 74.0)
		var wave := PackedVector2Array([
			Vector2(x, y), Vector2(x + 14, y - 4), Vector2(x + 29, y + 1),
			Vector2(x + 43, y - 2)
		])
		draw_polyline(wave, Color("#d0e3cf", 0.56), 2.5, true)
		draw_line(Vector2(x + 8, y + 9), Vector2(x + 29, y + 8), Color("#397c83", 0.42), 1.5)
	for index in range(22):
		var y := 22.0 + float(index) * 49.0
		draw_circle(Vector2(RIVER_LEFT - 7, y), 3.4, Color("#d5c89d"))
		draw_circle(Vector2(RIVER_RIGHT + 7, y + 21), 3.0, Color("#d5c89d"))
	draw_line(Vector2(RIVER_LEFT + 3, 0), Vector2(RIVER_LEFT + 3, WORLD_SIZE.y), Color("#d6c99e"), 3.0)
	draw_line(Vector2(RIVER_RIGHT - 3, 0), Vector2(RIVER_RIGHT - 3, WORLD_SIZE.y), Color("#d6c99e"), 3.0)


func _draw_bridge() -> void:
	if not bridge_exists:
		draw_string(ThemeDB.fallback_font, Vector2(RIVER_LEFT - 74, 495), "PONTE ESQUECIDA", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#6b6550"))
		draw_circle(Vector2(RIVER_LEFT + 18, RIVER_CENTER_Y), 7, Color("#d8c7a0"))
		draw_circle(Vector2(RIVER_RIGHT - 19, RIVER_CENTER_Y), 6, Color("#d8c7a0"))
		return
	var left := Vector2(RIVER_LEFT, RIVER_CENTER_Y)
	var right := Vector2(RIVER_RIGHT, RIVER_CENTER_Y)
	_draw_ellipse(Vector2(830, 552), 104, 25, Color("#294f4b", 0.24))
	draw_rect(Rect2(Vector2(RIVER_LEFT - 6, RIVER_CENTER_Y - 38), Vector2(RIVER_RIGHT - RIVER_LEFT + 12, 76)), Color("#594633"), true)
	draw_rect(Rect2(Vector2(RIVER_LEFT, RIVER_CENTER_Y - 31), Vector2(RIVER_RIGHT - RIVER_LEFT, 62)), Color("#a27a4f"), true)
	for index in range(11):
		var x := RIVER_LEFT + float(index) * 14.0
		draw_line(Vector2(x, RIVER_CENTER_Y - 29), Vector2(x, RIVER_CENTER_Y + 29), Color("#75543d"), 2.0)
		draw_line(Vector2(x + 3, RIVER_CENTER_Y - 25), Vector2(x + 3, RIVER_CENTER_Y + 25), Color("#c29664", 0.65), 1.2)
	draw_rect(Rect2(Vector2(RIVER_LEFT - 2, RIVER_CENTER_Y - 37), Vector2(12, 74)), Color("#72513a"), true)
	draw_rect(Rect2(Vector2(RIVER_RIGHT - 10, RIVER_CENTER_Y - 37), Vector2(12, 74)), Color("#72513a"), true)
	draw_line(left + Vector2(0, -33), right + Vector2(0, -33), Color("#e0bd86"), 5.0)
	draw_line(left + Vector2(0, 33), right + Vector2(0, 33), Color("#e0bd86"), 5.0)
	for x in [RIVER_LEFT + 5, RIVER_RIGHT - 5]:
		draw_line(Vector2(x, RIVER_CENTER_Y - 33), Vector2(x, RIVER_CENTER_Y + 33), Color("#d4ac77"), 4.0)


func _draw_forest() -> void:
	if not forest_exists:
		_draw_ghost_forest()
		draw_string(ThemeDB.fallback_font, Vector2(FOREST_GATE_X + 55, 455), "A MATA AINDA NÃO FOI LEMBRADA", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#e0e9c9"))
		return
	draw_colored_polygon(PackedVector2Array([
		Vector2(1240, 35), Vector2(1740, 50), Vector2(1775, 320),
		Vector2(1735, 1070), Vector2(1250, 1060), Vector2(1285, 760),
		Vector2(1250, 350)
	]), Color("#68875f"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(1320, 120), Vector2(1695, 90), Vector2(1725, 420),
		Vector2(1680, 980), Vector2(1320, 1010), Vector2(1355, 680)
	]), Color("#789969", 0.72))
	# Copas em camadas, sombras suaves e manchas de luz no bosque.
	for index in range(58):
		var x := 1300.0 + fmod(float(index * 83), 410.0)
		var y := 95.0 + fmod(float(index * 137), 910.0)
		var radius := 20.0 + float(index % 5) * 3.0
		var shade := Color("#395f47") if index % 3 == 0 else Color("#4d7651")
		if index % 4 == 0:
			shade = Color("#62875d")
		_draw_ellipse(Vector2(x + 7, y + radius * 0.72), radius * 1.12, radius * 0.55, Color("#294c3d", 0.28))
		draw_line(Vector2(x, y + radius * 0.2), Vector2(x, y + radius * 1.05), Color("#6b543c"), 5.0)
		draw_circle(Vector2(x, y), radius, shade)
		draw_circle(Vector2(x - radius * 0.23, y - radius * 0.25), radius * 0.62, Color("#83a66d", 0.72))
		draw_circle(Vector2(x + radius * 0.34, y + radius * 0.12), radius * 0.46, Color("#416c4d", 0.82))
		if index % 5 == 0:
			draw_circle(Vector2(x - 5, y - 10), 2.8, Color("#d8d29a", 0.62))
	draw_rect(Rect2(Vector2(FOREST_GATE_X - 9, 480), Vector2(18, 80)), Color("#8d7350"), true)
	for y in [485.0, 555.0]:
		draw_circle(Vector2(FOREST_GATE_X, y), 7, Color("#c0a071"))


func _draw_ghost_forest() -> void:
	# A mata existe como lembrança fraca: silhuetas quase apagadas aguardam testemunhas.
	draw_colored_polygon(PackedVector2Array([
		Vector2(1240, 35), Vector2(1740, 50), Vector2(1775, 320),
		Vector2(1735, 1070), Vector2(1250, 1060), Vector2(1285, 760),
		Vector2(1250, 350)
	]), Color("#c1c89b", 0.20))
	for index in range(34):
		var x := 1300.0 + fmod(float(index * 83), 410.0)
		var y := 95.0 + fmod(float(index * 137), 910.0)
		var radius := 17.0 + float(index % 4) * 3.0
		var ghost := Color("#3e654a", 0.13)
		_draw_ellipse(Vector2(x + 5, y + radius * 0.7), radius * 1.1, radius * 0.52, Color("#334d3c", 0.08))
		draw_line(Vector2(x, y + radius * 0.35), Vector2(x, y + radius * 1.1), Color("#785e43", 0.15), 4.0)
		draw_circle(Vector2(x, y), radius, ghost)
		draw_arc(Vector2(x, y), radius, 0.0, TAU, 28, Color("#e0e7c2", 0.20), 1.2)
		if index % 3 == 0:
			draw_circle(Vector2(x - 3, y - 5), 3.0, Color("#e1d59e", 0.18))
	var forgotten_path := PackedVector2Array([
		Vector2(1260, 570), Vector2(1360, 610), Vector2(1460, 580),
		Vector2(1550, 660), Vector2(1660, 700)
	])
	draw_polyline(forgotten_path, Color("#d6d0a4", 0.13), 15.0, true)
	draw_polyline(forgotten_path, Color("#e7e1bd", 0.16), 3.0, true)


func _draw_road() -> void:
	if not RouteRules.has_materialized_element(game_state, "road"):
		return
	var points := PackedVector2Array([
		Vector2(70, 575), Vector2(190, 550), Vector2(325, 566),
		Vector2(440, 540), Vector2(585, 555), Vector2(705, 520), Vector2(760, 520)
	])
	_draw_painted_path(points, 28.0, Color("#927e62"), Color("#d5c09a"))


func _draw_evidence_markers() -> void:
	for site in EVIDENCE_SITES:
		var evidence_id: String = site["id"]
		if game_state != null and game_state.has_evidence(evidence_id):
			continue
		if evidence_id == "memory_fragment" and not forest_exists:
			continue
		if evidence_id == "bell_clapper" and (not forest_exists or not game_state.is_chapter_unlocked("bell")):
			continue
		var position: Vector2 = site["position"]
		var pulse := 1.0 + (sin(_visual_clock * 2.8 + float(position.x) * 0.01) + 1.0) * 0.09
		draw_circle(position, 24.0 * pulse, Color("#f6dc9c", 0.12))
		draw_circle(position, 15.0, Color("#e9c978", 0.20))
		draw_arc(position, 13.0, 0.0, TAU, 40, Color("#f1d18a", 0.96), 2.3)
		draw_circle(position, 5.0, Color("#fff4cf"))
		draw_circle(position + Vector2(-2, -2), 2.0, Color("#ffffff"))


func _draw_labels() -> void:
	draw_string(ThemeDB.fallback_font, Vector2(104, 142), "VILA", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#455f47"))
	draw_string(ThemeDB.fallback_font, Vector2(803, 77), "RIO DAS LEMBRANÇAS", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#e5efe0"))
	if forest_exists:
		draw_string(ThemeDB.fallback_font, Vector2(1410, 95), "BOSQUE", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("#e0e9c9"))
	else:
		draw_string(ThemeDB.fallback_font, Vector2(1395, 130), "BOSQUE ESQUECIDO", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#e0e9c9"))
	if game_state != null and game_state.is_chapter_unlocked("bell"):
		draw_string(ThemeDB.fallback_font, Vector2(1570, 790), "TORRE ANTIGA", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#f0dfb4"))


func _draw_ellipse(center: Vector2, radius_x: float, radius_y: float, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(28):
		var angle := TAU * float(index) / 28.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	draw_colored_polygon(points, color)


func _belief_exists(kind: String) -> bool:
	return game_state != null and bool(game_state.get_belief(kind).get("exists", false))


func persist_player_location() -> void:
	if game_state != null and is_instance_valid(player):
		game_state.set_player_position(player.global_position)
		game_state.save_to_file()
