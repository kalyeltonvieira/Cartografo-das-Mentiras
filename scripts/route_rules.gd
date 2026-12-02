class_name VillageRouteRules
extends RefCounted

## A passagem exige duas coisas: o rumor precisa ser sustentado e o jogador
## precisa ter desenhado o elemento. Ouvir alguém, sozinho, não cria uma ponte.

static func has_materialized_element(game_state, kind: String) -> bool:
	if game_state == null:
		return false
	for element in game_state.elements:
		if element.get("kind", "") == kind and bool(element.get("exists", false)):
			return true
	return false

static func can_cross_river(game_state) -> bool:
	return has_materialized_element(game_state, "bridge")

static func can_enter_forest(game_state) -> bool:
	return has_materialized_element(game_state, "forest")
