extends TestCase
## GFX-387: Withered Bone Marsh keeps no lime tree crown and no sunflower; the grove tree and flower keys are recoloured dim.

const LIME: Array[String] = ["74a334", "4a7f4b"]
const SUNFLOWER: Array[String] = ["ffe166", "f1ae41"]


func _recolor_from(key: String) -> Array:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/sprites.json"))
	var entry: Dictionary = (raw as Dictionary)["sprites"][key]
	return (entry.get("recolor", {}) as Dictionary).get("from", [])


func test_marsh_green_tree_is_recoloured() -> void:
	var from := _recolor_from("landmark_pine_alt2_withered_bone_marsh")
	for c: String in LIME:
		assert_true(from.has(c), "lime %s is recoloured away" % c)
	assert_true(Sprites.for_place("landmark_pine_alt2", "withered_bone_marsh", "Spring") != null, "the marsh tree resolves")


func test_marsh_flower_is_not_a_sunflower() -> void:
	var from := _recolor_from("decor_flower_withered_bone_marsh")
	for c: String in SUNFLOWER:
		assert_true(from.has(c), "sunflower %s is recoloured away" % c)
	assert_true(Sprites.for_place("decor_flower", "withered_bone_marsh", "Spring") != null, "the marsh flower resolves")
