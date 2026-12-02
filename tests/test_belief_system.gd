extends SceneTree

const GameStateScript = preload("res://scripts/game_state.gd")

func _initialize() -> void:
	var state = GameStateScript.new()
	_assert(state.get_belief("bridge")["exists"] == false, "No testimony should mean no bridge.")
	var bridge_points := PackedVector2Array([Vector2(0.2,0.5),Vector2(0.8,0.5)])
	state.add_element("bridge",bridge_points)
	_assert(state.elements[0]["exists"] == false, "Unsupported drawing should remain absent.")
	state.ask_npc("alzira")
	var one_voice: Dictionary = state.get_belief("bridge")
	_assert(one_voice["exists"], "One believer should materialize an unstable bridge.")
	_assert(one_voice["stability"] == "unstable", "One believer should not make it stable.")
	_assert(state.elements[0]["exists"], "The map should materialize when believed.")
	state.ask_npc("tome")
	var contradiction: Dictionary = state.get_belief("bridge")
	_assert(not contradiction["exists"], "An equal contradiction should erase the bridge.")
	_assert(not state.elements[0]["exists"], "Contradiction should remove it from the world.")
	state.ask_npc("bento")
	var renewed: Dictionary = state.get_belief("bridge")
	_assert(renewed["exists"], "A second believer should restore the bridge.")
	_assert(renewed["stability"] == "unstable", "Two believers and one denier leave it unstable.")
	state.ask_npc("lia")
	var forest: Dictionary = state.get_belief("forest")
	_assert(forest["exists"], "Two believers should materialize the forest.")
	_assert(forest["stability"] == "stable", "Two believers without opposition stabilize the forest.")
	print("All belief-system tests passed.")
	quit(0)

func _assert(condition: bool, message: String) -> void:
	if not condition:
		push_error("TEST FAILED: " + message)
		quit(1)
