class_name VillageGameState
extends RefCounted

signal state_changed

const SAVE_VERSION := 4
const DEFAULT_SAVE_PATH := "user://cartografo_save.json"

const NPCS: Array[Dictionary] = [
	{"id":"alzira","name":"Dona Alzira","role":"A guardiã da hospedaria","portrait":"A","base_credibility":72,"quote":"Quando eu era menina, atravessava uma ponte de pedra a leste. O bosque começava logo depois do poço.","motive":"Quer preservar as lembranças da antiga vila.","facts":{"bridge":"believe","forest":"believe","road":"unknown"}},
	{"id":"tome","name":"Tomé","role":"O barqueiro","portrait":"T","base_credibility":82,"quote":"Ponte? Nunca houve ponte alguma por aqui. Só água e neblina. Do bosque eu não sei nada.","motive":"Tem medo de que a antiga travessia revele o que aconteceu naquela noite.","facts":{"bridge":"deny","forest":"unknown","road":"unknown"}},
	{"id":"lia","name":"Lia","role":"A aprendiz de boticária","portrait":"L","base_credibility":88,"quote":"As árvores escondem um caminho antigo. Minha avó dizia que ele terminava perto das casas.","motive":"Procura reconstruir o caminho usado por sua avó.","facts":{"bridge":"unknown","forest":"believe","road":"believe"}},
	{"id":"bento","name":"Bento","role":"O sineiro","portrait":"B","base_credibility":56,"quote":"A ponte existia, sim. Eu a vi em sonhos antes de nascer. Mas estrada? Estrada nenhuma chega até aqui.","motive":"Confunde sonhos, lembranças e histórias que ouviu na infância.","facts":{"bridge":"believe","forest":"unknown","road":"deny","bell":"believe"}}
]
const ELEMENT_NAMES := {"road":"Estrada","bridge":"Ponte","forest":"Bosque"}
const EVIDENCE_CATALOG: Dictionary = {
	"stone_anchor":{"name":"A pedra de amarração","description":"Uma peça de pedra lavrada, enterrada na margem. O encaixe e as marcas de desgaste indicam que sustentava uma antiga ponte.","kind":"bridge"},
	"ferry_ledger":{"name":"O livro do embarcadouro","description":"Um registro antigo, assinado por Tomé, lista reparos e cobranças na ponte que ele jurou nunca ter existido.","kind":"bridge"},
	"memory_fragment":{"name":"Fragmento de memória","description":"Um pedaço de lembrança preservado entre as árvores. Nele, a avó de Lia aparece mostrando a trilha que contorna o poço.","kind":"forest"},
	"bell_clapper":{"name":"O badalo sem sino","description":"Um badalo de bronze coberto de musgo. A inscrição combina com o sino antigo da torre, mas a peça parece ter sido removida de propósito.","kind":"bell"}
}

var questioned_npcs: Dictionary = {}
var credibility: Dictionary = {}
var known_evidence: Dictionary = {}
var disproven_claims: Dictionary = {}
var known_intentional_lies: Dictionary = {}
var confronted_npcs: Dictionary = {}
var chapter_choices: Dictionary = {}
var tutorial_seen: Dictionary = {}
var player_position: Vector2 = Vector2(420, 520)
var elements: Array[Dictionary] = []
var next_element_id: int = 1
var memory_fragment_found: bool = false
var journal: Array[String] = ["O mapa está em branco. Converse com alguém e descubra o que merece existir."]

func _init() -> void:
	for npc in NPCS:
		credibility[npc["id"]] = int(npc["base_credibility"])

func get_npc(npc_id: String) -> Dictionary:
	for npc in NPCS:
		if npc["id"] == npc_id:
			return npc
	return {}

func has_questioned(npc_id: String) -> bool:
	return questioned_npcs.has(npc_id)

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

func get_credibility(npc_id: String) -> int:
	return int(credibility.get(npc_id, 0))

func get_credibility_label(npc_id: String) -> String:
	var score := get_credibility(npc_id)
	if score >= 80:
		return "muito confiável"
	if score >= 65:
		return "confiável"
	if score >= 45:
		return "incerto"
	return "pouco confiável"

func get_belief(kind: String) -> Dictionary:
	var believers: Array[String] = []
	var deniers: Array[String] = []
	var support_score := 0.0
	var opposition_score := 0.0
	for npc in NPCS:
		var npc_id: String = npc["id"]
		if not questioned_npcs.has(npc_id):
			continue
		if disproven_claims.has("%s:%s" % [npc_id, kind]):
			continue
		var opinion: String = npc["facts"].get(kind, "unknown")
		var weight := float(get_credibility(npc_id)) / 100.0
		if opinion == "believe":
			believers.append(npc["name"])
			support_score += weight
		elif opinion == "deny":
			deniers.append(npc["name"])
			opposition_score += weight
	var corroboration := 0.0
	var corroborating_evidence: Array[String] = []
	for evidence_id in known_evidence.keys():
		var evidence: Dictionary = EVIDENCE_CATALOG.get(evidence_id, {})
		if evidence.get("kind", "") == kind:
			corroboration += 0.42
			corroborating_evidence.append(evidence["name"])
	var balance := support_score + corroboration - opposition_score
	var exists := support_score > 0.0 and balance > 0.0
	var stability := "absent"
	if exists:
		stability = "stable" if balance >= 1.25 else "unstable"
	return {"kind":kind,"supporters":believers,"deniers":deniers,"support_count":believers.size(),"deny_count":deniers.size(),"support_score":support_score,"opposition_score":opposition_score,"corroboration":corroboration,"corroborating_evidence":corroborating_evidence,"balance":balance,"exists":exists,"stability":stability}

func add_element(kind: String, points: PackedVector2Array) -> Dictionary:
	if not ELEMENT_NAMES.has(kind) or points.is_empty():
		return {}
	var element := {"id":next_element_id,"kind":kind,"points":points,"exists":false,"stability":"absent","support_count":0,"deny_count":0}
	next_element_id += 1
	elements.append(element)
	_evaluate_element(element)
	var label: String = ELEMENT_NAMES[kind]
	_add_journal("Você desenhou %s. %s" % [label.to_lower(),"O vilarejo começou a reconhecê-la." if element["exists"] else "Ninguém se lembra dela."])
	state_changed.emit()
	return element

func has_drawn_element(kind: String) -> bool:
	for element in elements:
		if element.get("kind", "") == kind:
			return true
	return false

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

func reveal_evidence(evidence_id: String) -> bool:
	if not EVIDENCE_CATALOG.has(evidence_id) or known_evidence.has(evidence_id):
		return false
	if evidence_id == "bell_clapper" and not is_chapter_unlocked("bell"):
		return false
	known_evidence[evidence_id] = true
	match evidence_id:
		"stone_anchor":
			disproven_claims["tome:bridge"] = true
			credibility["tome"] = maxi(0, get_credibility("tome") - 18)
			credibility["alzira"] = mini(100, get_credibility("alzira") + 8)
			_add_journal("A pedra prova que uma ponte existiu. A negativa de Tomé perdeu força.")
		"ferry_ledger":
			disproven_claims["tome:bridge"] = true
			known_intentional_lies["tome:bridge"] = true
			credibility["tome"] = maxi(0, get_credibility("tome") - 30)
			_add_journal("O livro liga Tomé aos reparos da ponte. A mentira foi deliberada.")
		"memory_fragment":
			memory_fragment_found = true
			credibility["lia"] = mini(100, get_credibility("lia") + 10)
			_add_journal("O fragmento confirma parte da lembrança da avó de Lia.")
		"bell_clapper":
			credibility["bento"] = mini(100, get_credibility("bento") + 12)
			_add_journal("O badalo prova que o sino foi silenciado. Bento parece reconhecer a inscrição.")
	_refresh_elements()
	state_changed.emit()
	return true

func has_evidence(evidence_id: String) -> bool:
	return known_evidence.has(evidence_id)

func get_evidence_count() -> int:
	return known_evidence.size()

func get_evidence_summary() -> Array[String]:
	var summary: Array[String] = []
	for evidence_id in EVIDENCE_CATALOG.keys():
		if known_evidence.has(evidence_id):
			summary.append(EVIDENCE_CATALOG[evidence_id]["name"])
	return summary

func has_intentional_lie(npc_id: String, kind: String) -> bool:
	return known_intentional_lies.has("%s:%s" % [npc_id, kind])

func confront_npc(npc_id: String) -> String:
	if npc_id != "tome" or not has_intentional_lie("tome", "bridge"):
		return "Você ainda não tem provas suficientes para confrontá-lo."
	if confronted_npcs.has(npc_id):
		return "Tomé baixa os olhos. “Já contei o que sei. Não vou mudar o passado.”"
	confronted_npcs[npc_id] = true
	_add_journal("Você confrontou Tomé com o livro do embarcadouro.")
	state_changed.emit()
	return "Tomé aperta o boné entre as mãos. “Eu assinei os reparos. A ponte existia. Mas, naquela noite, alguém atravessou e voltou diferente. Neguei a ponte porque achei que, sem ela, ninguém mais encontraria o caminho.”"

func was_confronted(npc_id: String) -> bool:
	return confronted_npcs.has(npc_id)

func choose_story_option(choice_id: String) -> Dictionary:
	match choice_id:
		"tome_forgive":
			if not was_confronted("tome"):
				return {"success":false,"message":"Você ainda não ouviu a confissão de Tomé."}
			if chapter_choices.has("tome_response"):
				return {"success":false,"message":"Você já decidiu como responder a Tomé."}
			chapter_choices["tome_response"] = "forgive"
			credibility["tome"] = mini(100, get_credibility("tome") + 8)
			_add_journal("Você decidiu ouvir Tomé antes de julgá-lo.")
			state_changed.emit()
			return {"success":true,"message":"Você guarda a acusação por enquanto. Tomé promete contar o que viu na outra margem."}
		"tome_expose":
			if not was_confronted("tome"):
				return {"success":false,"message":"Você ainda não ouviu a confissão de Tomé."}
			if chapter_choices.has("tome_response"):
				return {"success":false,"message":"Você já decidiu como responder a Tomé."}
			chapter_choices["tome_response"] = "expose"
			credibility["tome"] = maxi(0, get_credibility("tome") - 8)
			credibility["alzira"] = mini(100, get_credibility("alzira") + 4)
			_add_journal("Você decidiu revelar a mentira de Tomé aos moradores.")
			state_changed.emit()
			return {"success":true,"message":"A mentira deixa de ser segredo. A aldeia passa a questionar tudo o que Tomé diz."}
		"bell_ring":
			if not is_chapter_unlocked("bell") or not has_evidence("bell_clapper") or not has_questioned("bento"):
				return {"success":false,"message":"Investigue o badalo e escute Bento antes de decidir."}
			if chapter_choices.has("bell_fate"):
				return {"success":false,"message":"O destino do sino já foi escolhido."}
			chapter_choices["bell_fate"] = "ring"
			credibility["bento"] = mini(100, get_credibility("bento") + 6)
			_add_journal("Você escolheu devolver o som ao sino antigo.")
			state_changed.emit()
			return {"success":true,"message":"O sino volta a tocar. O som atravessa o bosque e desperta uma lembrança que não pertence a nenhum morador vivo."}
		"bell_silence":
			if not is_chapter_unlocked("bell") or not has_evidence("bell_clapper") or not has_questioned("bento"):
				return {"success":false,"message":"Investigue o badalo e escute Bento antes de decidir."}
			if chapter_choices.has("bell_fate"):
				return {"success":false,"message":"O destino do sino já foi escolhido."}
			chapter_choices["bell_fate"] = "silence"
			credibility["bento"] = maxi(0, get_credibility("bento") - 6)
			_add_journal("Você decidiu manter o sino em silêncio.")
			state_changed.emit()
			return {"success":true,"message":"O sino permanece mudo. Talvez algumas lembranças sejam perigosas demais para despertar."}
	return {"success":false,"message":"Escolha desconhecida."}

func was_confronted(npc_id: String) -> bool:
	return confronted_npcs.has(npc_id)

func mark_memory_fragment_found() -> bool:
	return reveal_evidence("memory_fragment")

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

func _has_chapter_one_complete() -> bool:
	return has_questioned("alzira") and has_drawn_element("bridge") and has_evidence("stone_anchor") and has_evidence("ferry_ledger") and has_evidence("memory_fragment") and was_confronted("tome") and chapter_choices.has("tome_response")

func is_chapter_unlocked(chapter_id: String) -> bool:
	if chapter_id == "bridge":
		return true
	if chapter_id == "bell":
		return _has_chapter_one_complete()
	return false

func get_current_chapter_id() -> String:
	if not _has_chapter_one_complete():
		return "bridge"
	if not chapter_choices.has("bell_fate"):
		return "bell"
	return "complete"

func get_current_chapter_title() -> String:
	match get_current_chapter_id():
		"bridge": return "Capítulo 01 · A ponte esquecida"
		"bell": return "Capítulo 02 · O sino sem sombra"
		_: return "Capítulo 02 concluído"

func get_chapter_objectives() -> Array[Dictionary]:
	var objectives: Array[Dictionary] = []
	if get_current_chapter_id() == "bridge":
		objectives = [
			{"id":"talk_alzira","title":"Ouvir a lembrança de Dona Alzira","done":has_questioned("alzira")},
			{"id":"draw_bridge","title":"Desenhar a ponte a leste","done":has_drawn_element("bridge")},
			{"id":"find_anchor","title":"Encontrar a pedra de amarração","done":has_evidence("stone_anchor")},
			{"id":"find_ledger","title":"Encontrar o livro do embarcadouro","done":has_evidence("ferry_ledger")},
			{"id":"find_memory","title":"Recuperar o fragmento no bosque","done":has_evidence("memory_fragment")},
			{"id":"confront_tome","title":"Confrontar Tomé com as provas","done":was_confronted("tome")},
			{"id":"choose_tome_response","title":"Decidir o que fazer com a confissão","done":chapter_choices.has("tome_response")}
		]
	elif get_current_chapter_id() == "bell":
		objectives = [
			{"id":"talk_bento","title":"Ouvir Bento sobre o sino antigo","done":has_questioned("bento")},
			{"id":"find_bell_clapper","title":"Encontrar o badalo desaparecido","done":has_evidence("bell_clapper")},
			{"id":"choose_bell_fate","title":"Decidir se o sino deve voltar a tocar","done":chapter_choices.has("bell_fate")}
		]
	return objectives

func get_chapter_progress() -> Dictionary:
	var objectives := get_chapter_objectives()
	var completed := 0
	for objective in objectives:
		if objective["done"]:
			completed += 1
	return {"completed":completed,"total":objectives.size(),"objectives":objectives,"chapter_id":get_current_chapter_id(),"title":get_current_chapter_title()}

func get_tutorial_step_id() -> String:
	for objective in get_chapter_objectives():
		if not objective["done"]:
			return str(objective["id"])
	return "all_complete"

func get_tutorial_hint() -> String:
	var step := get_tutorial_step_id()
	if tutorial_seen.has(step):
		return ""
	var hints := {
		"talk_alzira":"Dica · Comece conversando com Dona Alzira. Uma lembrança pode ser o primeiro traço do mapa.",
		"draw_bridge":"Dica · Escolha Ponte e trace uma linha atravessando o lado leste do mapa.",
		"find_anchor":"Dica · Entre em EXPLORAR e procure o brilho perto da margem do rio.",
		"find_ledger":"Dica · O livro molhado está próximo das casas, ao sul do poço.",
		"find_memory":"Dica · Desenhe o bosque, sustente-o com testemunhos e procure o fragmento entre as árvores.",
		"confront_tome":"Dica · Volte às vozes da aldeia, selecione Tomé e confronte-o com o livro.",
		"choose_tome_response":"Dica · Sua resposta muda a reputação de Tomé e fica registrada no progresso.",
		"talk_bento":"Dica · O próximo capítulo começa ouvindo Bento sobre o sino que deixou de tocar.",
		"find_bell_clapper":"Dica · A nova pista está no fundo do bosque. Procure outro brilho entre as árvores.",
		"choose_bell_fate":"Dica · Você pode devolver o som ao sino ou preservar o silêncio. A escolha não pode ser desfeita.",
		"all_complete":"Dica · Este capítulo terminou. Suas escolhas foram salvas."
	}
	return hints.get(step, "")

func dismiss_tutorial_hint() -> void:
	var step := get_tutorial_step_id()
	if tutorial_seen.has(step):
		return
	tutorial_seen[step] = true
	state_changed.emit()

func set_player_position(position: Vector2) -> void:
	player_position = Vector2(clampf(position.x, 0.0, 1800.0), clampf(position.y, 0.0, 1100.0))

func get_player_position() -> Vector2:
	return player_position

func get_latest_journal() -> Array[String]:
	return journal.duplicate()

func _add_journal(entry: String) -> void:
	journal.push_front(entry)
	while journal.size() > 6:
		journal.pop_back()

func save_to_file(path: String = DEFAULT_SAVE_PATH) -> bool:
	var serialized_elements: Array[Dictionary] = []
	for element in elements:
		var point_values: Array = []
		var points: PackedVector2Array = element["points"]
		for point in points:
			point_values.append([point.x, point.y])
		serialized_elements.append({"id":element["id"],"kind":element["kind"],"points":point_values})
	var payload := {
		"save_version":SAVE_VERSION,
		"questioned_npcs":questioned_npcs.keys(),
		"credibility":credibility,
		"known_evidence":known_evidence.keys(),
		"disproven_claims":disproven_claims,
		"known_intentional_lies":known_intentional_lies,
		"confronted_npcs":confronted_npcs.keys(),
		"chapter_choices":chapter_choices,
		"tutorial_seen":tutorial_seen.keys(),
		"player_position":[player_position.x,player_position.y],
		"elements":serialized_elements,
		"next_element_id":next_element_id,
		"memory_fragment_found":memory_fragment_found,
		"journal":journal
	}
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_warning("Não foi possível salvar o progresso: %s" % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	return true

func load_from_file(path: String = DEFAULT_SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Dictionary):
		push_warning("Arquivo de progresso inválido. Um novo jogo será iniciado.")
		return false
	var payload: Dictionary = parsed
	var version := int(payload.get("save_version", 0))
	if version < 1 or version > SAVE_VERSION:
		push_warning("Versão de progresso incompatível: %d." % version)
		return false
	questioned_npcs.clear()
	for npc_id in payload.get("questioned_npcs", []):
		if not get_npc(str(npc_id)).is_empty():
			questioned_npcs[str(npc_id)] = true
	var saved_credibility: Dictionary = payload.get("credibility", {})
	for npc in NPCS:
		var npc_id: String = npc["id"]
		credibility[npc_id] = clampi(int(saved_credibility.get(npc_id, npc["base_credibility"])), 0, 100)
	known_evidence.clear()
	for evidence_id in payload.get("known_evidence", []):
		if EVIDENCE_CATALOG.has(str(evidence_id)):
			known_evidence[str(evidence_id)] = true
	disproven_claims = payload.get("disproven_claims", {}).duplicate(true)
	known_intentional_lies = payload.get("known_intentional_lies", {}).duplicate(true)
	confronted_npcs.clear()
	for npc_id in payload.get("confronted_npcs", []):
		if not get_npc(str(npc_id)).is_empty():
			confronted_npcs[str(npc_id)] = true
	chapter_choices = payload.get("chapter_choices", {}).duplicate(true)
	tutorial_seen.clear()
	for step_id in payload.get("tutorial_seen", []):
		tutorial_seen[str(step_id)] = true
	var saved_position: Array = payload.get("player_position", [420.0,520.0])
	if saved_position.size() >= 2:
		player_position = Vector2(clampf(float(saved_position[0]),0.0,1800.0),clampf(float(saved_position[1]),0.0,1100.0))
	elements.clear()
	var max_id := 0
	for saved_element in payload.get("elements", []):
		if not (saved_element is Dictionary):
			continue
		var kind := str(saved_element.get("kind", ""))
		if not ELEMENT_NAMES.has(kind):
			continue
		var points := PackedVector2Array()
		for saved_point in saved_element.get("points", []):
			if saved_point is Array and saved_point.size() >= 2:
				points.append(Vector2(float(saved_point[0]), float(saved_point[1])))
		if points.is_empty():
			continue
		var element_id := int(saved_element.get("id", max_id + 1))
		max_id = maxi(max_id, element_id)
		elements.append({"id":element_id,"kind":kind,"points":points,"exists":false,"stability":"absent","support_count":0,"deny_count":0})
	next_element_id = maxi(int(payload.get("next_element_id", max_id + 1)), max_id + 1)
	memory_fragment_found = bool(payload.get("memory_fragment_found", known_evidence.has("memory_fragment")))
	journal.clear()
	for entry in payload.get("journal", []):
		if typeof(entry) == TYPE_STRING:
			journal.append(str(entry))
	if journal.is_empty():
		journal.append("O mapa está em branco. Converse com alguém e descubra o que merece existir.")
	_refresh_elements()
	state_changed.emit()
	return true
