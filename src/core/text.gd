class_name Text
extends RefCounted
## Small English helpers for messages built from data names.


## `noun` with "a" or "an" in front: "an Alchemist", "a Wild Boar", "an 8th Grade Doctor".
static func a(noun: String) -> String:
	if noun == "":
		return noun
	var first := noun.left(1).to_lower()
	var vowel_sound := "aeiou".contains(first) or noun.begins_with("8") or noun.begins_with("11 ") or noun.begins_with("11th") or noun.begins_with("18")
	return ("an " if vowel_sound else "a ") + noun


## "A", "A and B", "A, B and C".
static func join_and(items: PackedStringArray) -> String:
	if items.size() <= 1:
		return "".join(items)
	return "%s and %s" % [", ".join(items.slice(0, items.size() - 1)), items[items.size() - 1]]


## A qi amount for messages: whole numbers as is, a small fraction with one decimal ("0.4"), so a
## fixed-qi gain scaled down in Foundation and up (SIM-176 fixed_qi_scale) never reads "+0 qi" (REVIEW).
static func qi_amount(qi: float) -> String:
	if absf(qi) >= 10.0 or is_equal_approx(qi, roundf(qi)):
		return "%d" % int(qi)
	return "%.1f" % qi


## "1 day", "3 days": a count with its unit, singular only at exactly 1 (WU-727).
static func count_of(n: int, unit: String) -> String:
	return "%d %s" % [n, unit if n == 1 else unit + "s"]


## `noun` for `count` of them: "Spirit Herb" x1 stays, x3 is "Spirit Herbs". Only the last word is inflected,
## except in a "Kind: Title" name, where the kind is ("Manuals: Iron Fist", not "Manual: Iron Fists").
static func plural(noun: String, count: int) -> String:
	if count == 1 or noun == "":
		return noun
	var colon := noun.find(": ")
	if colon > 0:
		return plural(noun.left(colon), count) + noun.substr(colon)
	var lower := noun.to_lower()
	for ending in ["s", "x", "z", "ch", "sh"]:
		if lower.ends_with(ending):
			return noun + "es"
	if lower.ends_with("lf"):  # Wolf -> Wolves (REVIEW of WILD-013)
		return noun.left(noun.length() - 1) + "ves"
	if lower.ends_with("y") and noun.length() >= 2 and not "aeiou".contains(lower.substr(lower.length() - 2, 1)):
		return noun.left(noun.length() - 1) + "ies"
	return noun + "s"


## SIM-394: possessive pronoun for a named person: "her" (female), "his" (male), "their" (unknown or other).
static func their(gender: String) -> String:
	match gender:
		"female":
			return "her"
		"male":
			return "his"
	return "their"


## SIM-401: subject pronoun for a named person: "she" (female), "he" (male), "they" (unknown or other).
static func they(gender: String) -> String:
	match gender:
		"female":
			return "she"
		"male":
			return "he"
	return "they"


## SIM-401: object pronoun for a named person: "her", "him" or "them".
static func them(gender: String) -> String:
	match gender:
		"female":
			return "her"
		"male":
			return "him"
	return "them"


## SIM-401: a verb agreeing with `they(gender)`: `plural_form` for "they", `singular_form` for she/he
## (third("reach", "reaches", g), third("are", "is", g)).
static func third(plural_form: String, singular_form: String, gender: String) -> String:
	return plural_form if they(gender) == "they" else singular_form
