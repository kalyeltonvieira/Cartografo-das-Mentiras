extends SceneTree

const GameStateScript = preload("res://scripts/game_state.gd")
const RouteRulesScript = preload("res://scripts/route_rules.gd")

func _initialize() -> void:
	var state = GameStateScript.new()
	var bridge_points := PackedVector2Array([Vector2(0.2,0.5),Vector2(0.8,0.5)])
	var forest_points := PackedVector2Array([Vector2(0.74,0.28),Vector2(0.82,0.34)])

	_assert(not RouteRulesScript.can_cross_river(state), "No drawing or testimony should keep the river closed.")
	_assert(not RouteRulesScript.can_enter_forest(state), "No drawing or testimony should keep the forest closed.")

	# Testa que ouvir um rumor não cria uma passagem sem o desenho correspondente.
	var belief_only = GameStateScript.new()
	belief_only.ask_npc("alzira")
	_assert(belief_only.get_belief("bridge")["exists"], "Alzira should believe in the bridge.")
	_assert(not RouteRulesScript.can_cross_river(belief_only), "Belief without a drawn bridge must not open the route.")

	state.add_element("bridge", bridge_points)
	state.add_element("forest", forest_points)
	_assert(not state.elements[0]["exists"], "Unsupported bridge drawing should remain absent.")
	_assert(not state.elements[1]["exists"], "Unsupported forest drawing should remain absent.")

	state.ask_npc("alzira")
	var first_bridge: Dictionary = state.get_belief("bridge")
	_assert(first_bridge["exists"], "One believer should materialize an unstable bridge.")
	_assert(first_bridge["stability"] == "unstable", "One believer should not make the bridge stable.")
	_assert(state.elements[0]["exists"], "The bridge drawing should materialize when believed.")
	_assert(state.elements[1]["exists"], "The forest drawing should materialize when believed.")
	_assert(RouteRulesScript.can_cross_river(state), "A drawn and believed bridge should open the river.")
	_assert(RouteRulesScript.can_enter_forest(state), "A drawn and believed forest should open its gate.")

	state.ask_npc("tome")
	var contradiction: Dictionary = state.get_belief("bridge")
	_assert(not contradiction["exists"], "An equal contradiction should erase the bridge.")
	_assert(not state.elements[0]["exists"], "The contradicted bridge should disappear from the world.")
	_assert(not RouteRulesScript.can_cross_river(state), "The river route must close when the bridge loses support.")
	_assert(RouteRulesScript.can_enter_forest(state), "The forest should remain open while its own rumor is supported.")

	state.ask_npc("bento")
	var renewed: Dictionary = state.get_belief("bridge")
	_assert(renewed["exists"], "A second believer should restore the bridge.")
	_assert(renewed["stability"] == "unstable", "Two believers and one denier leave it unstable.")
	_assert(RouteRulesScript.can_cross_river(state), "Restoring bridge belief should reopen the drawn bridge.")

	state.ask_npc("lia")
	var forest: Dictionary = state.get_belief("forest")
	_assert(forest["exists"], "Two believers should sustain the forest.")
	_assert(forest["stability"] == "stable", "Two believers without opposition stabilize the forest.")
	_assert(state.mark_memory_fragment_found(), "The memory fragment should be collectible once.")
	_assert(not state.mark_memory_fragment_found(), "The memory fragment should not be collected twice.")

	print("All belief, route and discovery tests passed.")
	quit(0)

func _assert(condition: bool, message: String) -> void:
	if not condition:
		push_error("TEST FAILED: " + message)
		quit(1)
