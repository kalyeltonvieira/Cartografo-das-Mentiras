class_name VillageGameState
extends RefCounted

signal state_changed

const NPCS: Array[Dictionary] = [
	{"id":"alzira","name":"Dona Alzira","role":"A guardiã da hospedaria","portrait":"A","quote":"Quando eu era menina, atravessava uma ponte de pedra a leste. O bosque começava logo depois do poço.","facts":{"bridge":"believe","forest":"believe","road":"unknown"}},
	{"id":"tome","name":"Tomé","role":"O barqueiro","portrait":"T","quote":"Ponte? Nunca houve ponte alguma por aqui. Só água e neblina. Do bosque eu não sei nada.","facts":{"bridge":"deny","forest":"unknown","road":"unknown"}},
	{"id":"lia","name":"Lia","role":"A aprendiz de boticária","portrait":"L","quote":"As árvores escondem um caminho antigo. Minha avó dizia que ele terminava perto das casas.","facts":{"bridge":"unknown","forest":"believe","road":"believe"}},
	{"id":"bento","name":"Bento","role":"O sineiro","portrait":"B","quote":"A ponte existia, sim. Eu a vi em sonhos antes de nascer. Mas estrada? Estrada nenhuma chega até aqui.","facts":{"bridge":"believe","forest":"unknown","road":"deny"}}
]

const ELEMENT_NAMES := {"road":"Estrada","bridge":"Ponte","forest":"Bosque"}

var questioned_npcs: Dictionary = {}
var elements: Array[Dictionary] = []
var next_element_id: int = 1
var memory_fragment_found: bool = false
var journal: Array[String] = ["O mapa está em branco. Converse com alguém e descubra o que merece existir."]

func mark_memory_fragment_found() -> bool:
	if memory_fragment_found:
		return false
	memory_fragment_found = true
	_add_journal("Você encontrou um fragmento de memória sob as árvores antigas.")
	state_changed.emit()
	return true

func ask_npc(npc_id: String) -> Dictionary:
	var npc := get_npc(npc_id)
	if npc.is_empty():
		return {}
	if not questioned_npcs.has(npc_id):
		questioned_npcs[npc_id] = true
		_add_journal("Você ouviu %s." % npc["name"])
		_refresh_elements()
		state_changed.emit()
	return npc

func get_npc(npc_id: String) -> Dictionary:
	for npc in NPCS:
		if npc["id"] == npc_id:
			return npc
	return {}

func has_questioned(npc_id: String) -> bool:
	return questioned_npcs.has(npc_id)

func get_belief(kind: String) -> Dictionary:
	var believers: Array[String] = []
	var deniers: Array[String] = []
	for npc in NPCS:
		if not questioned_npcs.has(npc["id"]):
			continue
		var opinion: String = npc["facts"].get(kind, "unknown")
		if opinion == "believe":
			believers.append(npc["name"])
		elif opinion == "deny":
			deniers.append(npc["name"])
	var support := believers.size()
	var opposition := deniers.size()
	var balance := support - opposition
	var exists := support > 0 and balance > 0
	var stability := "absent"
	if exists:
		stability = "stable" if balance >= 2 else "unstable"
	return {"kind":kind,"supporters":believers,"deniers":deniers,"support_count":support,"deny_count":opposition,"balance":balance,"exists":exists,"stability":stability}

func add_element(kind: String, points: PackedVector2Array) -> Dictionary:
	if not ELEMENT_NAMES.has(kind) or points.is_empty():
		return {}
	var element := {"id":next_element_id,"kind":kind,"points":points,"exists":false,"stability":"absent","support_count":0,"deny_count":0}
	next_element_id += 1
	elements.append(element)
	_evaluate_element(element)
	var label: String = ELEMENT_NAMES[kind]
	_add_journal("Você desenhou %s. %s" % [label.to_lower(), "O vilarejo começou a reconhecê-la." if element["exists"] else "Ninguém se lembra dela."])
	state_changed.emit()
	return element

func erase_nearest(normalized_position: Vector2) -> bool:
	if elements.is_empty():
		return false
	var best_index := -1
	var best_distance := 0.09
	for index in range(elements.size()):
		var element: Dictionary = elements[index]
		var points: PackedVector2Array = element["points"]
		for point in points:
			var distance := point.distance_to(normalized_position)
			if distance < best_distance:
				best_distance = distance
				best_index = index
	if best_index == -1:
		return false
	var removed: Dictionary = elements[best_index]
	elements.remove_at(best_index)
	_add_journal("Você apagou %s do mapa." % ELEMENT_NAMES[removed["kind"]].to_lower())
	state_changed.emit()
	return true

func undo_last_element() -> bool:
	if elements.is_empty():
		return false
	var removed: Dictionary = elements.pop_back()
	_add_journal("Você desfez o último traço: %s." % ELEMENT_NAMES[removed["kind"]].to_lower())
	state_changed.emit()
	return true

func _refresh_elements() -> void:
	for element in elements:
		_evaluate_element(element)

func _evaluate_element(element: Dictionary) -> void:
	var belief := get_belief(element["kind"])
	element["exists"] = belief["exists"]
	element["stability"] = belief["stability"]
	element["support_count"] = belief["support_count"]
	element["deny_count"] = belief["deny_count"]

func get_materialized_count() -> int:
	var count := 0
	for element in elements:
		if element["exists"]:
			count += 1
	return count

func get_latest_journal() -> Array[String]:
	return journal.duplicate()

func _add_journal(entry: String) -> void:
	journal.push_front(entry)
	while journal.size() > 4:
		journal.pop_back()
