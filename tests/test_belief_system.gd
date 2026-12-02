extends SceneTree

const GameStateScript = preload("res://scripts/game_state.gd")
const RouteRulesScript = preload("res://scripts/route_rules.gd")
const TEST_SAVE_PATH := "user://cartografo_phase3_test_save.json"

func _initialize() -> void:
	var state = GameStateScript.new()
	var bridge_points := PackedVector2Array([Vector2(0.2,0.5),Vector2(0.8,0.5)])
	var forest_points := PackedVector2Array([Vector2(0.74,0.28),Vector2(0.82,0.34)])
	_assert(not RouteRulesScript.can_cross_river(state), "No drawing or testimony should keep the river closed.")
	_assert(not RouteRulesScript.can_enter_forest(state), "No drawing or testimony should keep the forest closed.")

	var belief_only = GameStateScript.new()
	belief_only.ask_npc("alzira")
	_assert(belief_only.get_belief("bridge")["exists"], "Alzira should believe in the bridge.")
	_assert(not RouteRulesScript.can_cross_river(belief_only), "Belief without a drawn bridge must not open the route.")

	state.add_element("bridge", bridge_points)
	state.add_element("forest", forest_points)
	_assert(not state.elements[0]["exists"], "Unsupported bridge drawing should remain absent.")
	_assert(not state.elements[1]["exists"], "Unsupported forest drawing should remain absent.")
	state.ask_npc("alzira")
	_assert(state.elements[0]["exists"], "Alzira's testimony should materialize the bridge.")
	_assert(RouteRulesScript.can_cross_river(state), "A drawn and believed bridge should open the river.")
	state.ask_npc("tome")
	_assert(not state.get_belief("bridge")["exists"], "Tomé's higher credibility denial should outweigh Alzira.")
	_assert(not RouteRulesScript.can_cross_river(state), "A contradicted bridge must close the river route.")

	var initial_tome_credibility := state.get_credibility("tome")
	_assert(state.reveal_evidence("stone_anchor"), "The stone anchor should be discoverable once.")
	_assert(not state.reveal_evidence("stone_anchor"), "The same evidence must not be counted twice.")
	_assert(state.get_credibility("tome") < initial_tome_credibility, "Physical proof should reduce credibility for a disproven claim.")
	_assert(state.get_belief("bridge")["exists"], "Proof should remove Tomé's false denial from the belief balance.")
	_assert(RouteRulesScript.can_cross_river(state), "A drawn bridge should return when evidence exposes the denial.")
	_assert(state.reveal_evidence("ferry_ledger"), "The ferry ledger should be discoverable.")
	_assert(state.has_intentional_lie("tome", "bridge"), "The ledger should mark the denial as an intentional lie.")
	var confession: String = state.confront_npc("tome")
	_assert(confession.contains("Eu assinei os reparos"), "Tomé should confess when confronted with the ledger.")
	_assert(state.was_confronted("tome"), "The confrontation should be recorded.")

	state.ask_npc("lia")
	_assert(state.get_belief("forest")["exists"], "Lia's testimony should sustain the drawn forest.")
	var initial_lia_credibility := state.get_credibility("lia")
	_assert(state.reveal_evidence("memory_fragment"), "The memory fragment should be collectible.")
	_assert(state.get_credibility("lia") > initial_lia_credibility, "Corroboration should improve Lia's credibility.")
	_assert(not state.mark_memory_fragment_found(), "The memory fragment should not be collected twice.")

	_assert(state.save_to_file(TEST_SAVE_PATH), "Player state should save to local JSON.")
	var loaded = GameStateScript.new()
	_assert(loaded.load_from_file(TEST_SAVE_PATH), "Save file should load.")
	_assert(loaded.has_questioned("alzira") and loaded.has_questioned("tome") and loaded.has_questioned("lia"), "Questioned NPCs should persist.")
	_assert(loaded.has_evidence("stone_anchor") and loaded.has_evidence("ferry_ledger") and loaded.has_evidence("memory_fragment"), "Evidence should persist.")
	_assert(loaded.has_intentional_lie("tome", "bridge"), "Discovered lies should persist.")
	_assert(loaded.was_confronted("tome"), "Confrontations should persist.")
	_assert(loaded.elements.size() == 2, "Drawn map elements should persist.")
	_assert(loaded.elements[0]["exists"], "Materialized bridge should be recalculated after loading.")
	_assert(loaded.memory_fragment_found, "Memory-fragment state should persist.")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))
	print("All belief, credibility, evidence, lie, confrontation and save tests passed.")
	quit(0)

func _assert(condition: bool, message: String) -> void:
	if not condition:
		push_error("TEST FAILED: " + message)
		quit(1)
