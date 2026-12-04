extends TestCase
## C-462: {villager} and {elder} are filled with any villager, man or woman, so no string
## holding one may use a gendered pronoun for them. [REVIEW]: the choice labels and outcomes of an encounter that names
## {villager}/{elder} speak of the same person, so every string of such an encounter is checked, not only the token's own.

# Strings where the pronoun clearly names someone else (a rogue, thief, child), keyed by encounter id.
const OTHER_PERSON: Array[String] = [
	"village_rogue_begs_pointers",  # the rogue
	"city_pickpocket_caught",  # the pickpocket
	"village_drowning_child",  # the child
	"village_thief_caught",  # the thief
	"village_spring_kite_day",  # the boy
	"village_sect_farmer_dispute",  # the headman
]


func _strings(o: Variant, out: Array[String]) -> void:
	if o is String:
		out.append(o)
	elif o is Dictionary:
		for v: Variant in (o as Dictionary).values():
			_strings(v, out)
	elif o is Array:
		for v: Variant in o:
			_strings(v, out)


func test_no_guessed_pronouns_for_villager_or_elder() -> void:
	var rx := RegEx.new()
	rx.compile("(?i)\\b(he|him|his|she|her|hers)\\b")
	for id: String in data().encounters:
		if OTHER_PERSON.has(id):
			continue
		var strs: Array[String] = []
		_strings(data().encounters[id], strs)
		var named := false
		for s: String in strs:
			named = named or s.contains("{villager}") or s.contains("{elder}")
		if not named:
			continue
		for s: String in strs:
			if rx.search(s) != null:
				assert_true(false, "%s: gendered pronoun beside a villager/elder token: %s" % [id, s])
