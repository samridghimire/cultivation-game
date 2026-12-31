class_name Dialogue
extends RefCounted
## Branching conversations from data/dialogue/*.json. Pure rules: GameState
## keeps the current node, applies time and emits events.
##
## A dialogue file: {"id", "entries": [{"node", "if"}], "nodes": {node_id: node}}.
## The first entry whose "if" passes is where a conversation starts.
## node: {"text", "speaker" (optional), "scene" (optional, WU-833: an encounter scene id from SCENES drawn as a strip
##        above the text), "night" (optional bool, the strip under a night sky), "sky" (optional, WU-863: day/dusk/night/moonlit/starless/storm, wins over night), "choices": [choice]}
## choice: {"label", "next" (node id; "" or "end" ends), "if", "effects",
##          "favor" (int, change in this NPC's favor), "days",
##          "show_locked" (bool: show disabled with a reason instead of hiding),
##          "hide_if" (a condition block like "if": the choice is not listed at all while it passes)}
## Text may use {player}, {npc}, {npc_realm}, {player_realm}, {rival} and {rival_realm}
## (the player's rival, RIVAL-003; empty when there is none).
##
## Conditions ("if") are all optional and all must pass:
##   min_realm / max_realm: realm id      min_alignment / max_alignment: int
##   flag / not_flag: world flag          min_favor / max_favor: int
##   has_items: {item_id: count}          knows_technique / not_knows_technique: id
##   npc_alive: bool                      above_npc: bool (player realm > NPC realm)
##   max_technique_level: {id: n}         knows the technique, at a level below n
##   practice_pending: bool               a known combat technique still needs practice
##                                        (Techniques.practice_target is not empty)
##
## `ctx` everywhere is {player: CharacterData, npc: CharacterData, data: GameData,
## flags: Dictionary, favor: int}. `npc` is null for a story event (a dialogue
## not bound to an NPC, ART-006b): nodes name their own "speaker" and choice
## "favor" is ignored.

const END := "end"


static func entry_node(dialogue: Dictionary, ctx: Dictionary) -> String:
	for entry: Dictionary in dialogue.get("entries", []):
		if unmet_reason(entry.get("if", {}), ctx) == "":
			return entry["node"]
	return ""


## What to show for `node_id`: {id, speaker, text, choices: [{index, label,
## disabled, reason}]}. `index` is what choose() expects.
## WU-833: the scene ids a node may name; kept equal to EncounterScene.LOOK_BACKDROPS' keys (a unit test checks).
const SCENES: Array = ["cave", "woods", "glade", "ruins", "reeds", "ridge", "trail", "village", "river", "cliff"]


static func view(dialogue: Dictionary, node_id: String, ctx: Dictionary) -> Dictionary:
	var node: Dictionary = dialogue.get("nodes", {}).get(node_id, {})
	var npc: CharacterData = ctx["npc"]
	var choices: Array[Dictionary] = []
	var raw: Array = node.get("choices", [])
	for i in raw.size():
		var choice: Dictionary = raw[i]
		if choice.has("hide_if") and unmet_reason(choice["hide_if"], ctx) == "":
			continue
		var reason := _choice_blocker(choice, ctx)
		if reason != "" and not choice.get("show_locked", false):
			continue
		choices.append({"index": i, "label": format(choice.get("label", "..."), ctx), "disabled": reason != "", "reason": reason})
	if choices.is_empty():
		choices.append({"index": -1, "label": "Farewell.", "disabled": false, "reason": ""})
	return {
		"id": "%s:%s" % [dialogue.get("id", ""), node_id],
		"speaker": format(String(node.get("speaker", npc.name if npc else "")), ctx),
		"text": format(node.get("text", ""), ctx),
		"scene": String(node.get("scene", "")),
		"night": bool(node.get("night", false)),
		"sky": String(node.get("sky", "")),
		"choices": choices,
	}


## Takes choice `index` of `node_id`. index -1 is the implicit farewell.
## Returns {ok, reason, notes, next ("" = conversation over), days, favor}.
static func choose(dialogue: Dictionary, node_id: String, index: int, ctx: Dictionary) -> Dictionary:
	var fail := {"ok": false, "reason": "", "notes": PackedStringArray(), "next": node_id, "days": 0, "favor": 0}
	if index == -1:
		return {"ok": true, "reason": "", "notes": PackedStringArray(), "next": "", "days": 0, "favor": 0}
	var raw: Array = dialogue.get("nodes", {}).get(node_id, {}).get("choices", [])
	if index < 0 or index >= raw.size():
		fail["reason"] = "That is not an option."
		return fail
	var choice: Dictionary = raw[index]
	var reason := _choice_blocker(choice, ctx)
	if reason != "":
		fail["reason"] = reason
		return fail
	var notes: PackedStringArray = []
	var effects: Dictionary = choice.get("effects", {})
	if not effects.is_empty():
		notes = Effects.apply(ctx["player"], ctx["data"], effects, ctx["flags"], "", int(ctx.get("today", -1)))
	var favor := int(choice.get("favor", 0)) if ctx["npc"] != null else 0
	if favor != 0:
		notes.append("%s's favor %+d" % [(ctx["npc"] as CharacterData).name, favor])
	var next: String = choice.get("next", "")
	if next == END:
		next = ""
	return {"ok": true, "reason": "", "notes": notes, "next": next, "days": int(choice.get("days", 0)), "favor": favor}


## "" if every condition passes, otherwise why not (for locked choices).
static func unmet_reason(cond: Dictionary, ctx: Dictionary) -> String:
	var c: CharacterData = ctx["player"]
	var npc: CharacterData = ctx["npc"]
	var data: GameData = ctx["data"]
	var flags: Dictionary = ctx["flags"]
	var favor := int(ctx.get("favor", 0))
	if cond.has("min_realm") and c.realm_index < data.realm_index_of(cond["min_realm"]):
		return "Requires %s." % data.realms[data.realm_index_of(cond["min_realm"])].name
	if cond.has("max_realm") and c.realm_index > data.realm_index_of(cond["max_realm"]):
		return "Only below %s." % data.realms[data.realm_index_of(cond["max_realm"])].name
	if cond.has("min_alignment") and c.alignment < int(cond["min_alignment"]):
		return "Your reputation is too dark."
	if cond.has("max_alignment") and c.alignment > int(cond["max_alignment"]):
		return "You are too righteous."
	var today := int(ctx.get("today", -1))
	if cond.has("flag") and not _flag_on(flags, String(cond["flag"]), today):
		return "Not yet."
	if cond.has("not_flag") and _flag_on(flags, String(cond["not_flag"]), today):
		return "No longer possible."
	if cond.has("min_favor") and favor < int(cond["min_favor"]):
		return "Needs more favor (%d/%d)." % [favor, int(cond["min_favor"])]
	if cond.has("max_favor") and favor > int(cond["max_favor"]):
		return "Too friendly for that."
	for item_id in cond.get("has_items", {}):
		var need := int(cond["has_items"][item_id])
		if c.item_count(item_id) < need:
			return "Requires %d %s." % [need, data.items.get(item_id, {}).get("name", item_id)]
	if cond.has("knows_technique") and not c.techniques.has(cond["knows_technique"]):
		return "Requires a technique you do not know."
	if cond.has("not_knows_technique") and c.techniques.has(cond["not_knows_technique"]):
		return "You already know it."
	for tech_id in cond.get("max_technique_level", {}):
		if not c.techniques.has(tech_id) or Techniques.level(c, tech_id) >= int(cond["max_technique_level"][tech_id]):
			return "Your technique is already well practised."
	if cond.has("practice_pending") and (Techniques.practice_target(c, data) != "") != bool(cond["practice_pending"]):
		return "Your technique is already well practised."
	if cond.has("npc_alive") and npc != null and npc.alive != bool(cond["npc_alive"]):
		return "Not possible."
	if cond.has("above_npc") and npc != null and (c.realm_index > npc.realm_index) != bool(cond["above_npc"]):
		return "Your cultivation does not match."
	return ""


## A timed flag ({"until": day}) only counts while `today` (ctx "today", -1 = unknown) is before it.
static func _flag_on(flags: Dictionary, key: String, today: int) -> bool:
	var v: Variant = flags.get(key, false)
	if v is Dictionary:  # [REVIEW] bool() of a Dictionary is a runtime error; an unknown day counts it as set
		return today < 0 or Effects.flag_active(flags, key, today)
	return bool(v)


static func format(text: String, ctx: Dictionary) -> String:
	var c: CharacterData = ctx["player"]
	var npc: CharacterData = ctx["npc"]
	var data: GameData = ctx["data"]
	var rival: CharacterData = ctx.get("rival")
	return text.format({
		"player": c.name,
		"player_realm": Cultivation.realm_label(c, data),
		"npc": npc.name if npc else "",
		"npc_realm": Cultivation.realm_label(npc, data) if npc else "",
		"rival": rival.name if rival else "",
		"rival_realm": Cultivation.realm_label(rival, data) if rival else "",
	})


## GUIDE-270: the nearest friendship gate of `npc_id`'s dialogue: the lowest `min_favor` among its choices that
## the player cannot pick only because of favor (every other condition of the choice passes). {"favor": need,
## "have": favor, "label": choice label}; {} when there is none. `ctx` as everywhere (its "favor" is the NPC's).
static func next_unlock(dialogue: Dictionary, ctx: Dictionary) -> Dictionary:
	var best := {}
	var favor := int(ctx.get("favor", 0))
	for node_id: String in dialogue.get("nodes", {}):
		for choice: Dictionary in dialogue["nodes"][node_id].get("choices", []):
			var cond: Dictionary = choice.get("if", {})
			var need := int(cond.get("min_favor", 0))
			if not cond.has("min_favor") or favor >= need:
				continue
			var rest := cond.duplicate()
			rest.erase("min_favor")
			if unmet_reason(rest, ctx) != "" or Effects.check(ctx["player"], ctx["data"], choice.get("effects", {})) != "":
				continue
			if best.is_empty() or need < int(best["favor"]):
				best = {"favor": need, "have": favor, "label": String(choice.get("label", ""))}
	return best


static func _choice_blocker(choice: Dictionary, ctx: Dictionary) -> String:
	var reason := unmet_reason(choice.get("if", {}), ctx)
	if reason == "":
		reason = Effects.check(ctx["player"], ctx["data"], choice.get("effects", {}))
	return reason


## Problems with a dialogue file, for GameData validation.
static func validate(dialogue: Dictionary, data: GameData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var id: String = dialogue.get("id", "?")
	var nodes: Dictionary = dialogue.get("nodes", {})
	if dialogue.get("entries", []).is_empty():
		errors.append("Dialogue '%s' has no entries" % id)
	var conds: Array = []
	for entry: Dictionary in dialogue.get("entries", []):
		if not nodes.has(entry.get("node", "")):
			errors.append("Dialogue '%s' entry points to unknown node '%s'" % [id, entry.get("node", "")])
		conds.append(entry.get("if", {}))
	for node_id in nodes:
		var scene_id := String(nodes[node_id].get("scene", ""))
		if scene_id != "" and not scene_id in SCENES:
			errors.append("Dialogue '%s' node '%s' names unknown scene '%s'" % [id, node_id, scene_id])
		for choice: Dictionary in nodes[node_id].get("choices", []):
			var next: String = choice.get("next", "")
			if next != "" and next != END and not nodes.has(next):
				errors.append("Dialogue '%s' node '%s' links to unknown node '%s'" % [id, node_id, next])
			for item_id in choice.get("effects", {}).get("items", {}):
				if not data.items.has(item_id):
					errors.append("Dialogue '%s' node '%s' references unknown item '%s'" % [id, node_id, item_id])
			for attr_id in choice.get("effects", {}).get("attributes", {}):
				if not data.attribute_ids().has(attr_id):
					errors.append("Dialogue '%s' node '%s' changes unknown attribute '%s'" % [id, node_id, attr_id])
			var tech: String = choice.get("effects", {}).get("learn_technique", "")
			if tech != "" and not data.techniques.has(tech):
				errors.append("Dialogue '%s' node '%s' teaches unknown technique '%s'" % [id, node_id, tech])
			conds.append(choice.get("if", {}))
			conds.append(choice.get("hide_if", {}))
	for cond: Dictionary in conds:
		for key in ["min_realm", "max_realm"]:
			if cond.has(key) and data.realm_index_of(cond[key]) < 0:
				errors.append("Dialogue '%s' has unknown realm '%s'" % [id, cond[key]])
		for item_id in cond.get("has_items", {}):
			if not data.items.has(item_id):
				errors.append("Dialogue '%s' condition references unknown item '%s'" % [id, item_id])
	return errors
