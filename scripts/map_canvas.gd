class_name RumorMapCanvas
extends Control

signal stroke_created(kind: String, points: PackedVector2Array)
signal erase_requested(position: Vector2)

const PAPER := Color("#eee6d4")
const INK := Color("#3f4b43")
const GREEN := Color("#567b62")
const GOLD := Color("#c28b4e")

var active_tool: String = "road"
var elements: Array[Dictionary] = []
var current_points := PackedVector2Array()
var is_drawing := false
var high_contrast := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(360, 420)
	focus_mode = Control.FOCUS_ALL
	queue_redraw()

func set_elements(value: Array[Dictionary]) -> void:
	elements = value
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin_stroke(event.position)
		else:
			_finish_stroke()
		accept_event()
	elif event is InputEventMouseMotion and is_drawing:
		_extend_stroke(event.position)
		accept_event()
	elif event is InputEventScreenTouch:
		if event.pressed:
			_begin_stroke(event.position)
		else:
			_finish_stroke()
		accept_event()
	elif event is InputEventScreenDrag and is_drawing:
		_extend_stroke(event.position)
		accept_event()

func _begin_stroke(position: Vector2) -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	is_drawing = true
	current_points.clear()
	current_points.append(_to_normalized(position))
	queue_redraw()

func _extend_stroke(position: Vector2) -> void:
	if not is_drawing:
		return
	var point := _to_normalized(position)
	if current_points.is_empty() or current_points[current_points.size() - 1].distance_to(point) > 0.006:
		current_points.append(point)
	queue_redraw()

func _finish_stroke() -> void:
	if not is_drawing:
		return
	is_drawing = false
	if not current_points.is_empty():
		if active_tool == "erase":
			erase_requested.emit(current_points[0])
		elif active_tool == "forest" or current_points.size() >= 2:
			stroke_created.emit(active_tool, current_points.duplicate())
	current_points.clear()
	queue_redraw()

func _to_normalized(position: Vector2) -> Vector2:
	return Vector2(clampf(position.x / size.x, 0.0, 1.0), clampf(position.y / size.y, 0.0, 1.0))

func _point_to_canvas(point: Vector2) -> Vector2:
	return Vector2(point.x * size.x, point.y * size.y)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), PAPER, true)
	_draw_map_grid()
	_draw_compass()
	_draw_elements()
	if is_drawing and not current_points.is_empty():
		var preview := PackedVector2Array()
		for point in current_points:
			preview.append(_point_to_canvas(point))
		_draw_kind(active_tool, preview, GOLD, true)

func _draw_map_grid() -> void:
	var line_color := Color("#6d6b5e", 0.22) if not high_contrast else Color("#56564d", 0.58)
	for x in range(0, int(size.x) + 1, 48):
		draw_line(Vector2(x, 0), Vector2(x, size.y), line_color, 1.0)
	for y in range(0, int(size.y) + 1, 48):
		draw_line(Vector2(0, y), Vector2(size.x, y), line_color, 1.0)

	# Curvas de nível discretas: o mapa parece papel cartográfico, não uma planilha.
	for ring in range(5):
		var center := Vector2(size.x * (0.23 + float(ring % 2) * 0.57), size.y * (0.28 + float(ring % 3) * 0.24))
		var radius := 34.0 + float(ring) * 15.0
		draw_arc(center, radius, 0.25, TAU - 0.2, 56, Color("#b8aa8c", 0.26), 1.0)
		draw_arc(center + Vector2(5, 2), radius + 10.0, 0.35, TAU - 0.3, 56, Color("#b8aa8c", 0.18), 1.0)
	draw_rect(Rect2(Vector2(9, 9), size - Vector2(18, 18)), Color("#b7a98d"), false, 1.4)
	draw_rect(Rect2(Vector2(14, 14), size - Vector2(28, 28)), Color("#d6c7a9", 0.55), false, 1.0)

func _draw_compass() -> void:
	var center := Vector2(size.x - 43, 48)
	draw_line(center + Vector2(0, 20), center - Vector2(0, 17), INK, 1.5)
	draw_line(center + Vector2(-12, 4), center + Vector2(12, 4), INK, 1.2)
	draw_colored_polygon(PackedVector2Array([center + Vector2(0, -23), center + Vector2(-5, -9), center + Vector2(5, -9)]), INK)
	draw_string(ThemeDB.fallback_font, center + Vector2(-4, -29), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, INK)

func _draw_elements() -> void:
	for element in elements:
		var mapped := PackedVector2Array()
		for point in element["points"]:
			mapped.append(_point_to_canvas(point))
		var color := Color("#075c2a") if high_contrast else GREEN
		if not element["exists"]:
			color = Color("#6b2020") if high_contrast else Color("#9f8278")
		elif element["stability"] == "unstable":
			color = Color("#805000") if high_contrast else Color("#c28b4e")
		_draw_kind(element["kind"], mapped, color, not element["exists"])

func _draw_kind(kind: String, points: PackedVector2Array, color: Color, ghost: bool) -> void:
	if points.is_empty():
		return
	if kind == "forest":
		_draw_forest(points, color, ghost)
		return
	if points.size() == 1:
		return
	var width := 5.0 if kind == "road" else 8.0
	if ghost:
		for index in range(points.size() - 1):
			draw_dashed_line(points[index], points[index + 1], color, width, 7.0, true)
	else:
		draw_polyline(points, color, width, true)
	if kind == "bridge":
		var start := points[0]
		var finish := points[points.size() - 1]
		var normal := Vector2(-(finish - start).normalized().y, (finish - start).normalized().x) * 7.0
		draw_line(start + normal, finish + normal, color, 2.0)
		draw_line(start - normal, finish - normal, color, 2.0)
	for point in points:
		draw_circle(point, 3.0, color)

func _draw_forest(points: PackedVector2Array, color: Color, ghost: bool) -> void:
	for index in range(maxi(3, points.size() * 3)):
		var base: Vector2 = points[index % points.size()]
		var location := base + Vector2(sin(float(index) * 2.4), cos(float(index) * 1.8)) * (7.0 + float(index % 4) * 4.0)
		var crown := color
		if ghost:
			crown.a = 0.35
		draw_line(location + Vector2(0, 5), location + Vector2(0, 12), Color("#806d55"), 2.0)
		draw_circle(location, 7.0 + float(index % 3), crown)
