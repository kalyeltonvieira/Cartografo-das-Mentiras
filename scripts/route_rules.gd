class_name VillageRouteRules
extends RefCounted

## Regras de acesso do capítulo. A existência física depende do mesmo saldo
## de crenças usado pelo mapa; a exploração não mantém uma cópia paralela.
static func can_cross_river(game_state) -> bool:
	if game_state == null:
		return false
	return bool(game_state.get_belief("bridge").get("exists", false))

static func can_enter_forest(game_state) -> bool:
	if game_state == null:
		return false
	return bool(game_state.get_belief("forest").get("exists", false))
