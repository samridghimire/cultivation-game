class_name TimeSkip
extends RefCounted
## Summaries for long actions that skip time (meditation, work, travel,
## missions). GameState snapshots the player before the action and builds the
## summary after the days pass; the HUD's TimeSkipOverlay only displays it.

## Skips shorter than this many days show no overlay (just the message log).
const MIN_DAYS := 3


## The numbers a summary compares: qi, realm/stage and spirit stones.
static func snapshot(c: CharacterData) -> Dictionary:
	return {
		"qi": c.qi,
		"realm_index": c.realm_index,
		"stage": c.stage,
		"stones": c.item_count("spirit_stone"),
	}


## Whether a skip of `days` gets the overlay. `fast` = the "Fast time skips" setting.
## `always` (a summary flagged "always", like a lend-a-hand day) shows even for a 1-day skip.
static func should_show(days: int, fast: bool, always: bool = false) -> bool:
	return (days >= MIN_DAYS or always) and not fast


## GFX-221: turns a summary into the "Helping {name}" card: the verb heads the lines and the
## overlay is told which villager to stand beside.
static func lend_summary(summary: Dictionary, name: String, verb: String, npc_id: String) -> Dictionary:
	var out := summary.duplicate(true)
	out["title"] = "Helping %s" % name
	var lines: Array = []
	lines.append(verb.substr(0, 1).to_upper() + verb.substr(1) + ".")
	for l in summary.get("lines", []):
		if String(l) != "Nothing of note happened.":
			lines.append(l)
	out["lines"] = lines
	out["always"] = true
	out["lend_npc"] = npc_id
	return out


## WU-827: turns a summary into a deed's result card: the deed's name as title, its result line first,
## then the qi/stones lines and the notes the lines do not already say (favour). At most 4 lines; always shown.
## WU-837: with `data`, "icons" lists an item id per line ("" for none): a "+N Item Name" note or the stones line.
static func deed_summary(summary: Dictionary, deed_name: String, result_text: String, notes: PackedStringArray, data: GameData = null) -> Dictionary:
	var out := summary.duplicate(true)
	out["title"] = cut_title(deed_name, 40)
	var lines: Array = []
	if result_text != "":
		lines.append(result_text)
	for l in summary.get("lines", []):
		var t := String(l)
		if t == "Nothing of note happened." or t.ends_with("in the log"):
			continue
		lines.append(t)
	for n in notes:
		var raw := n.strip_edges()
		var low := raw.to_lower()
		# stones and qi are said above; alignment and reputation numbers stay in the log
		if raw.is_empty() or low.contains("spirit stone") or low.ends_with(" qi") or low.begins_with("alignment") or low.contains(" reputation "):
			continue
		lines.append(raw)
	out["lines"] = lines.slice(0, 4)
	out["always"] = true
	out["deed"] = true
	var icons: Array = []
	for l in out["lines"]:
		icons.append(reward_icon(String(l), data))
	out["icons"] = icons
	return out


## WU-837: a title of at most `max_len` characters, cut at a word and ended with "..."; one long word is cut hard.
static func cut_title(t: String, max_len: int) -> String:
	if t.length() <= max_len:
		return t
	var head := t.substr(0, max_len - 3)
	var sp := head.rfind(" ")
	if sp > max_len / 2:
		head = head.substr(0, sp)
	return head.strip_edges() + "..."


## WU-837: the item id whose icon heads a reward line: "+9 spirit stones" -> spirit_stone, "+2 Qi Gathering Pill" -> that item. "" if none.
## WU-843: a favour row ("... (+5 favor)", "thinks better of you") gets the heart ("ui_heart"; "ui_heart_lost" for a loss, drawn dimmed).
static func reward_icon(line: String, data: GameData) -> String:
	var low := line.to_lower()
	if low.contains("favor") or low.contains("favour") or low.contains("thinks better of you") or low.contains("thinks less of you"):
		# Whole-word "lose"/"lost" only: "grows closer" or "a close friend" is a gain.
		return "ui_heart_lost" if (low.contains("(-") or low.contains("less of you") or RegEx.create_from_string("\\blos[et]\\b").search(low) != null) else "ui_heart"
	if line.ends_with("spirit stones") or line.ends_with("spirit stone"):
		return "spirit_stone"
	if data == null or not line.begins_with("+"):
		return ""
	var rest := line.substr(1)
	var sp := rest.find(" ")
	if sp < 0:
		return ""
	var nm := rest.substr(sp + 1).to_lower()
	for id in data.items:
		var it: Dictionary = data.items[id]
		var n := String(it.get("name", "")).to_lower()
		if n == nm or Items.item_plural(data, String(id), 2).to_lower() == nm:
			return String(id)
	return ""


## GFX-226: turns a summary into the "Tea with {name}" card (always shown; the overlay seats both figures).
static func tea_summary(summary: Dictionary, name: String, npc_id: String) -> Dictionary:
	var out := summary.duplicate(true)
	out["title"] = "Tea with %s" % name
	var lines: Array = []
	for l in summary.get("lines", []):
		if String(l) != "Nothing of note happened.":
			lines.append(l)
	if lines.is_empty():
		lines.append("You sit a while over tea.")
	out["lines"] = lines
	out["always"] = true
	out["tea_npc"] = npc_id
	return out


## Overlay content: {title, days, lines}. `realm_label` is the realm after the
## skip (Cultivation.realm_label); `news` counts log lines posted while time passed.
static func summarize(title: String, days: int, before: Dictionary, after: Dictionary, realm_label: String, news: int, progress_line: String = "") -> Dictionary:
	var lines: PackedStringArray = []
	var rose := int(after["realm_index"]) != int(before["realm_index"]) or int(after["stage"]) != int(before["stage"])
	if rose:
		lines.append("Cultivation rose to %s" % realm_label)
	else:
		var qi := float(after["qi"]) - float(before["qi"])
		if qi > 0.04:
			lines.append("+%s qi" % Text.qi_amount(qi))
	if progress_line != "":
		lines.append(progress_line)
	var stones := int(after["stones"]) - int(before["stones"])
	if stones != 0:
		lines.append("%+d spirit stones" % stones)
	if news > 0:
		lines.append("%d %s in the log" % [news, "piece of news" if news == 1 else "pieces of news"])
	if lines.is_empty():
		lines.append("Nothing of note happened.")
	return {"title": title, "days": days, "lines": lines}


## SIM-375: how far the next stage is after a meditation skip, at the density just used.
## "Ready for a breakthrough" at the bottleneck; "" in the final realm or beyond 3650 days.
static func progress_line(c: CharacterData, data: GameData, density: float) -> String:
	if Cultivation.is_final_realm(c, data):
		return ""
	if Cultivation.is_at_bottleneck(c, data):
		return "Ready for a breakthrough"
	var d := Cultivation.days_to_next_stage(c, data, density)
	if d < 0 or d > 3650:
		return ""
	return "%s: about %d more %s at this spot" % [Cultivation.realm_label(c, data), d, "day" if d == 1 else "days"]
