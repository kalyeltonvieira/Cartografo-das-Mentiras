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

func setup(state) -> void:
	game_state = state
	if game_state != null and not game_state.state_changed.is_connected(_on_game_state_changed):
		game_state.state_changed.connect(_on_game_state_changed)

func _ready() -> void:
	_build_world_collisions()
	if game_state != null:
		player.position = game_state.get_player_position()
	_sync_from_game_state()

func refresh_beliefs() -> void:
	_sync_from_game_state()

func set_touch_direction(direction: String, pressed: bool) -> void:
	player.set_touch_direction(direction, pressed)

func _build_world_collisions() -> void:
	_add_collision_box(Vector2(900, -24), Vector2(1840, 48))
	_add_collision_box(Vector2(900, 1124), Vector2(1840, 48))
	_add_collision_box(Vector2(-24, 550), Vector2(48, 1200))
	_add_collision_box(Vector2(1824, 550), Vector2(48, 1200))

	# O rio é uma barreira contínua. A ponte desativa apenas o bloco central,
	# abrindo uma passagem estreita e física no ponto correto.
	_add_collision_box(Vector2(830, 225), Vector2(140, 450))
	_add_collision_box(Vector2(830, 845), Vector2(140, 510))
	_add_collision_box(Vector2(830, 467), Vector2(140, 34))
	_add_collision_box(Vector2(830, 573), Vector2(140, 34))
	bridge_blocker_shape = _add_collision_box(Vector2(830, 520), Vector2(140, 72))

	# A mata tem uma segunda passagem, fechada até que ao menos uma voz a sustente.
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
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#d7dfc9"), true)
	_draw_ground_details()
	_draw_village()
	_draw_river()
	_draw_bridge()
	_draw_forest()
	_draw_road()
	_draw_evidence_markers()
	_draw_labels()

func _draw_ground_details() -> void:
	for index in range(105):
		var x := fmod(float(index * 173 + 71), WORLD_SIZE.x)
		var y := fmod(float(index * 97 + 43), WORLD_SIZE.y)
		var size := 2.0 + float(index % 3)
		draw_circle(Vector2(x, y), size, Color("#b7c6a9", 0.32))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 0), Vector2(650, 0), Vector2(730, 180),
		Vector2(710, 900), Vector2(630, 1100), Vector2(0, 1100)
	]), Color("#cbd7b9", 0.56))
	draw_colored_polygon(PackedVector2Array([
		Vector2(930, 0), Vector2(1800, 0), Vector2(1800, 1100),
		Vector2(930, 1100), Vector2(960, 780), Vector2(940, 300)
	]), Color("#c3d2b5", 0.44))

func _draw_village() -> void:
	_draw_house(Vector2(220, 330), Color("#eee0c8"))
	_draw_house(Vector2(390, 735), Color("#e8ddc7"))
	_draw_house(Vector2(530, 265), Color("#e7d5b9"))
	draw_circle(Vector2(520, 520), 44, Color("#91b2aa"))
	draw_circle(Vector2(520, 520), 35, Color("#a9c9be"))
	draw_circle(Vector2(520, 520), 8, Color("#647f79"))
	draw_circle(Vector2(650, 630), 24, Color("#a6b8a0"))
	draw_circle(Vector2(650, 630), 15, Color("#d7dfc9"))

func _draw_house(position: Vector2, wall_color: Color) -> void:
	draw_rect(Rect2(position + Vector2(-42, -8), Vector2(84, 64)), wall_color, true)
	draw_colored_polygon(PackedVector2Array([
		position + Vector2(-52, -8), position + Vector2(0, -52),
		position + Vector2(52, -8)
	]), Color("#8d6854"))
	draw_rect(Rect2(position + Vector2(-9, 19), Vector2(18, 37)), Color("#92765c"), true)
	draw_rect(Rect2(position + Vector2(20, 5), Vector2(12, 13)), Color("#8eaaa1"), true)

func _draw_river() -> void:
	draw_rect(Rect2(Vector2(RIVER_LEFT, 0), Vector2(RIVER_RIGHT - RIVER_LEFT, WORLD_SIZE.y)), Color("#78a9ad"), true)
	for index in range(28):
		var y := float(index) * 42.0 + 14.0
		draw_line(Vector2(RIVER_LEFT + 18, y), Vector2(RIVER_RIGHT - 18, y + 8.0), Color("#b4d0c9", 0.48), 2.0)
	draw_line(Vector2(RIVER_LEFT + 8, 0), Vector2(RIVER_LEFT + 8, WORLD_SIZE.y), Color("#a9c4af"), 5.0)
	draw_line(Vector2(RIVER_RIGHT - 8, 0), Vector2(RIVER_RIGHT - 8, WORLD_SIZE.y), Color("#a9c4af"), 5.0)

func _draw_bridge() -> void:
	if not bridge_exists:
		draw_string(ThemeDB.fallback_font, Vector2(RIVER_LEFT - 62, 505), "Ponte esquecida", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#7c6c5a"))
		return
	var left := Vector2(RIVER_LEFT, RIVER_CENTER_Y)
	var right := Vector2(RIVER_RIGHT, RIVER_CENTER_Y)
	draw_rect(Rect2(Vector2(RIVER_LEFT, RIVER_CENTER_Y - 34), Vector2(RIVER_RIGHT - RIVER_LEFT, 68)), Color("#80694f"), true)
	for index in range(9):
		var x := RIVER_LEFT + float(index) * 18.0
		draw_line(Vector2(x, RIVER_CENTER_Y - 34), Vector2(x, RIVER_CENTER_Y + 34), Color("#b29268"), 3.0)
	draw_line(left + Vector2(0, -31), right + Vector2(0, -31), Color("#d0ad7c"), 5.0)
	draw_line(left + Vector2(0, 31), right + Vector2(0, 31), Color("#d0ad7c"), 5.0)

func _draw_forest() -> void:
	if not forest_exists:
		draw_string(ThemeDB.fallback_font, Vector2(FOREST_GATE_X + 55, 455), "A mata ainda não foi lembrada", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#64775f"))
		return
	draw_colored_polygon(PackedVector2Array([
		Vector2(1250, 60), Vector2(1740, 70), Vector2(1740, 1030),
		Vector2(1250, 1040), Vector2(1290, 760), Vector2(1260, 340)
	]), Color("#9ab28f", 0.62))
	for index in range(52):
		var x := 1320.0 + fmod(float(index * 83), 370.0)
		var y := 100.0 + fmod(float(index * 137), 900.0)
		var radius := 17.0 + float(index % 4) * 3.0
		draw_line(Vector2(x, y + radius * 0.3), Vector2(x, y + radius), Color("#78634b"), 5.0)
		draw_circle(Vector2(x, y), radius, Color("#46684e"))
		draw_circle(Vector2(x - 5, y - 6), radius * 0.48, Color("#6f8e69"))
	draw_rect(Rect2(Vector2(FOREST_GATE_X - 8, 480), Vector2(16, 80)), Color("#8b7456"), true)
	
func persist_player_location() -> void:
	if game_state != null and is_instance_valid(player):
		game_state.set_player_position(player.global_position)
		game_state.save_to_file()

func _draw_road() -> void:
	if not RouteRules.has_materialized_element(game_state, "road"):
		return
	var points := PackedVector2Array([
		Vector2(90, 560), Vector2(230, 540), Vector2(390, 570),
		Vector2(540, 520), Vector2(680, 520), Vector2(760, 520)
	])
	draw_polyline(points, Color("#a99578"), 24.0, true)
	draw_polyline(points, Color("#e6d8bd"), 17.0, true)
	draw_polyline(points, Color("#b49e7e"), 1.5, true)

func _draw_evidence_markers() -> void:
	for site in EVIDENCE_SITES:
		var evidence_id: String = site["id"]
		if game_state != null and game_state.has_evidence(evidence_id):
			continue
		if evidence_id == "memory_fragment" and not forest_exists:
			continue
		var position: Vector2 = site["position"]
		draw_circle(position, 17.0, Color("#f2d58c", 0.17))
		draw_arc(position, 13.0, 0.0, TAU, 32, Color("#d0a65e", 0.88), 2.0)
		draw_circle(position, 4.0, Color("#fff0bd"))
		draw_string(ThemeDB.fallback_font, position + Vector2(-35, 34), site["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#665a48"))

func _draw_labels() -> void:
	draw_string(ThemeDB.fallback_font, Vector2(100, 120), "VILA", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#697b62"))
	draw_string(ThemeDB.fallback_font, Vector2(810, 78), "RIO", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#e8f0e8"))
	draw_string(ThemeDB.fallback_font, Vector2(1400, 80), "BOSQUE", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#4b694f"))
	if game_state != null and game_state.is_chapter_unlocked("bell"):
		draw_string(ThemeDB.fallback_font, Vector2(1570, 790), "TORRE ANTIGA", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#4b5948"))
	draw_string(ThemeDB.fallback_font, Vector2(90, 1040), "WASD / SETAS  ·  E INVESTIGA", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#71806a"))

func _belief_exists(kind: String) -> bool:
	return game_state != null and bool(game_state.get_belief(kind).get("exists", false))
