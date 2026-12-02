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
	draw_rect(Rect2(Vector2.ZERO, size), Color("#dfe5d7"), true)
	draw_colored_polygon(PackedVector2Array([Vector2(0,h*0.56),Vector2(w*0.18,h*0.38),Vector2(w*0.42,h*0.58),Vector2(w*0.63,h*0.36),Vector2(w,h*0.53),Vector2(w,h),Vector2(0,h)]), Color("#c4d2b5"))
	draw_colored_polygon(PackedVector2Array([Vector2(0,h*0.76),Vector2(w*0.3,h*0.68),Vector2(w*0.55,h*0.78),Vector2(w,h*0.64),Vector2(w,h),Vector2(0,h)]), Color("#a9bf9f"))
	var river := PackedVector2Array([Vector2(w*0.58,0),Vector2(w*0.51,h*0.25),Vector2(w*0.62,h*0.48),Vector2(w*0.53,h*0.72),Vector2(w*0.59,h)])
	draw_polyline(river, Color("#83aeb0"), 18.0, true)
	draw_polyline(river, Color("#a9c9c8"), 2.0, true)
	_draw_houses(w, h)
	var bridge_exists := false
	var forest_exists := false
	var road_exists := false
	for element in elements:
		if not element["exists"]:
			continue
		match element["kind"]:
			"bridge": bridge_exists = true
			"forest": forest_exists = true
			"road": road_exists = true
	if bridge_exists:
		_draw_bridge(w, h)
	if forest_exists:
		_draw_trees(w, h)
	if road_exists:
		_draw_road(w, h)

func _draw_houses(w: float, h: float) -> void:
	for index in range(3):
		var x := w * (0.13 + float(index) * 0.12)
		var y := h * (0.61 + float(index % 2) * 0.055)
		draw_rect(Rect2(Vector2(x,y), Vector2(30,25)), Color("#e8ddc7"), true)
		draw_colored_polygon(PackedVector2Array([Vector2(x-4,y+1),Vector2(x+15,y-13),Vector2(x+34,y+1)]), Color("#8b6654"))
		draw_rect(Rect2(Vector2(x+12,y+10), Vector2(7,15)), Color("#987c61"))

func _draw_bridge(w: float, h: float) -> void:
	var left := Vector2(w*0.43, h*0.47)
	var right := Vector2(w*0.72, h*0.53)
	draw_line(left, right, Color("#745e49"), 10.0)
	draw_line(left + Vector2(0,-7), right + Vector2(0,-7), Color("#9a7a57"), 3.0)
	draw_line(left + Vector2(0,7), right + Vector2(0,7), Color("#9a7a57"), 3.0)
	for index in range(6):
		var point := left.lerp(right, float(index) / 5.0)
		draw_line(point + Vector2(0,-9), point + Vector2(0,9), Color("#6e5945"), 2.0)

func _draw_trees(w: float, h: float) -> void:
	for index in range(9):
		var x := w * (0.72 + float(index % 3) * 0.07)
		var y := h * (0.26 + float(index / 3) * 0.11)
		draw_line(Vector2(x,y+5), Vector2(x,y+16), Color("#765f4b"), 3.0)
		draw_circle(Vector2(x,y), 9.0, Color("#53775d"))
		draw_circle(Vector2(x-3,y-3), 3.0, Color("#769478"))

func _draw_road(w: float, h: float) -> void:
	var points := PackedVector2Array([Vector2(w*0.17,h*0.78),Vector2(w*0.3,h*0.72),Vector2(w*0.4,h*0.66),Vector2(w*0.49,h*0.57)])
	draw_polyline(points, Color("#b7a58a"), 7.0, true)
	draw_polyline(points, Color("#e8ddc7"), 1.4, true)
