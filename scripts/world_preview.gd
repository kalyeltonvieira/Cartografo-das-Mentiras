class_name MaterializedVillagePreview
extends Control

var elements: Array[Dictionary] = []


func _ready() -> void:
	custom_minimum_size = Vector2(280, 164)
	queue_redraw()


func set_elements(value: Array[Dictionary]) -> void:
	elements = value
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color("#91a97c"), true)

	# Morros distantes e campos em camadas.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, h * 0.36), Vector2(w * 0.18, h * 0.12), Vector2(w * 0.39, h * 0.34),
		Vector2(w * 0.62, h * 0.13), Vector2(w, h * 0.34), Vector2(w, h), Vector2(0, h)
	]), Color("#b4c38f"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, h * 0.63), Vector2(w * 0.23, h * 0.48), Vector2(w * 0.43, h * 0.61),
		Vector2(w * 0.74, h * 0.43), Vector2(w, h * 0.59), Vector2(w, h), Vector2(0, h)
	]), Color("#819e70"))

	# Pequenas manchas de luz no gramado.
	for index in range(28):
		var x := fmod(float(index * 47 + 13), w)
		var y := fmod(float(index * 31 + 19), h)
		draw_circle(Vector2(x, y), 1.8, Color("#d7d39b", 0.55))

	# Rio serpenteando pelo vale.
	var river := PackedVector2Array([
		Vector2(w * 0.59, 0), Vector2(w * 0.53, h * 0.2), Vector2(w * 0.58, h * 0.38),
		Vector2(w * 0.48, h * 0.57), Vector2(w * 0.56, h * 0.76), Vector2(w * 0.51, h)
	])
	draw_polyline(river, Color("#c2b78e"), 24.0, true)
	draw_polyline(river, Color("#4d8e91"), 18.0, true)
	draw_polyline(river, Color("#a8cfbf", 0.82), 2.0, true)

	# Estradinhas e casas.
	var path := PackedVector2Array([
		Vector2(w * 0.10, h * 0.79), Vector2(w * 0.24, h * 0.71),
		Vector2(w * 0.38, h * 0.75), Vector2(w * 0.48, h * 0.62)
	])
	draw_polyline(path, Color("#7c694e"), 9.0, true)
	draw_polyline(path, Color("#d6c39e"), 6.0, true)
	for index in range(3):
		var x := w * (0.12 + float(index) * 0.13)
		var y := h * (0.48 + float(index % 2) * 0.08)
		_draw_house(Vector2(x, y), 11.0)

	var bridge_exists := false
	var forest_exists := false
	var road_exists := false
	for element in elements:
		if not element.get("exists", false):
			continue
		match element.get("kind", ""):
			"bridge": bridge_exists = true
			"forest": forest_exists = true
			"road": road_exists = true

	if bridge_exists:
		var left := Vector2(w * 0.50, h * 0.42)
		var right := Vector2(w * 0.61, h * 0.42)
		draw_line(left, right, Color("#6b4c37"), 13.0)
		draw_line(left, right, Color("#c29966"), 8.0)
		for index in range(5):
			var x := lerpf(left.x, right.x, float(index) / 4.0)
			draw_line(Vector2(x, left.y - 5), Vector2(x, left.y + 5), Color("#6d523b"), 1.5)

	if forest_exists:
		_draw_forest(w, h)
	if road_exists:
		draw_polyline(path, Color("#c69f6b"), 10.0, true)
		draw_polyline(path, Color("#ead7ac"), 6.0, true)

	# Moldura elegante para a miniatura.
	draw_rect(Rect2(Vector2(1, 1), size - Vector2(2, 2)), Color("#e8ddc3", 0.8), false, 2.0)


func _draw_house(center: Vector2, scale: float) -> void:
	draw_rect(Rect2(center + Vector2(-scale, -scale * 0.1), Vector2(scale * 2.0, scale * 1.3)), Color("#e9dec6"))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-scale * 1.2, -scale * 0.1),
		center + Vector2(0, -scale * 1.1),
		center + Vector2(scale * 1.2, -scale * 0.1)
	]), Color("#855e4c"))
	draw_rect(Rect2(center + Vector2(-scale * 0.18, scale * 0.45), Vector2(scale * 0.36, scale * 0.75)), Color("#76543e"))
	draw_rect(Rect2(center + Vector2(scale * 0.4, scale * 0.1), Vector2(scale * 0.35, scale * 0.32)), Color("#9abbb0"))


func _draw_forest(w: float, h: float) -> void:
	for index in range(18):
		var x := w * (0.70 + float(index % 4) * 0.065)
		var y := h * (0.16 + float(index / 4) * 0.16)
		var radius := 6.0 + float(index % 3)
		draw_circle(Vector2(x + 2, y + 4), radius + 1.5, Color("#304d3c", 0.24))
		draw_circle(Vector2(x, y), radius, Color("#466f4d"))
		draw_circle(Vector2(x - 2, y - 2), radius * 0.5, Color("#81a36c"))
