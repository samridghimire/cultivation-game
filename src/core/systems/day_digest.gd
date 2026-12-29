class_name DayDigest
extends RefCounted
## "While you were away" (DAY-001): folds the many log lines a multi-day action posts into a few short lines.

const MIN_DAYS := 5
const MAX_LINES := 5
## Kinds in priority order; the first whose keyword occurs in the text (or whose category matches) wins.
const KINDS: Array[String] = ["sect", "realm", "crop", "visit", "quarrel", "event", "weather", "tomorrow"]


static func kind_of(text: String, category: String) -> String:
	var t := text.to_lower()
	if text.begins_with("Tomorrow:"):
		return "tomorrow"
	if text.begins_with("Your sect pays your monthly stipend") or text.begins_with("You fell short of your sect duty"):
		return "sect"  # WU-608
	if t.contains("breakthrough") or t.contains("reach the") or t.contains("stage") or t.contains("realm"):
		return "realm"
	if t.contains("ready to harvest") or t.contains("ripen"):
		return "crop"
	if t.contains("visit") or t.contains("drops by") or t.contains("celebrat") or t.contains("wedding") or t.contains("birth"):
		return "visit"
	if t.contains("quarrel") or t.contains("argu") or t.contains("feud"):
		return "quarrel"
	if t.contains("festival") or t.contains("begins") or t.contains("event"):
		return "event"
	if t.contains("storm") or t.contains("rain") or t.contains("snow") or t.contains("weather"):
		return "weather"
	return ""


## entries: [{text, category}] posted during the action. Returns at most MAX_LINES lines, most important first.
static func summarize(entries: Array[Dictionary], days: int) -> PackedStringArray:
	var out := PackedStringArray()
	if days < MIN_DAYS or entries.is_empty():
		return out
	var groups: Dictionary = {}
	var plain: Array[String] = []  # uncategorized entries, posting order, no duplicates
	var rest := 0
	for e in entries:
		var text := String(e.get("text", ""))
		var cat := String(e.get("category", "info"))
		var k := kind_of(text, cat)
		if k == "":
			if cat != "debug" and not plain.has(text):
				plain.append(text)
			else:
				rest += 1
		else:
			if not groups.has(k):
				groups[k] = []
			(groups[k] as Array).append(text)
	var kinds_present: Array[String] = []
	for k in KINDS:
		if groups.has(k):
			kinds_present.append(k)
	var budget := MAX_LINES - (1 if (not plain.is_empty() or kinds_present.size() > MAX_LINES) else 0)
	for k in kinds_present:
		var texts: Array = groups[k]
		if out.size() >= budget:
			rest += texts.size()
			continue
		if texts.size() == 1:
			out.append(String(texts[0]))
		else:
			out.append("%s ...and %d more like it" % [String(texts[0]), texts.size() - 1])
	# SIM-383: free slots show the first uncategorized entries; only the remainder is counted.
	var free := MAX_LINES - out.size()
	var show := plain.size() if plain.size() < free else maxi(free - 1, 0)
	if show == 0 and out.is_empty() and not plain.is_empty():
		show = 1
	for i in show:
		out.append(_fit(plain[i]))
	rest += plain.size() - show
	if rest > 0:
		out.append("...and %d more in the log" % rest)
	return out


## Cuts a line to 90 characters at a word boundary.
static func _fit(text: String) -> String:
	if text.length() <= 90:
		return text
	var cut := text.substr(0, 89)
	var sp := cut.rfind(" ")
	if sp > 40:
		cut = cut.substr(0, sp)
	return cut + "…"
