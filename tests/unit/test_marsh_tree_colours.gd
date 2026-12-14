## GFX-413: the marsh's dead-tree sprite keys are recoloured away from the pack's rust red.
extends TestCase


func test_marsh_dead_trees_are_recoloured() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/sprites.json"))
	assert_true(raw is Dictionary, "sprites.json parses")
	var all: Dictionary = raw as Dictionary
	var table: Dictionary = all.get("sprites", all)
	for key: String in ["decor_tree_dead_withered_bone_marsh", "decor_tree_willow_withered_bone_marsh",
			"landmark_pine_withered_bone_marsh", "landmark_pine_alt1_withered_bone_marsh"]:
		assert_true(table.has(key), "%s exists" % key)
		var rc: Variant = (table[key] as Dictionary).get("recolor")
		assert_true(rc is Dictionary and (rc as Dictionary)["from"].has("7b473c") or (rc as Dictionary)["from"].has("74a334"), "%s is recoloured" % key)
	assert_true(table["decor_tree_dead_withered_bone_marsh"]["region"] != table["decor_tree_willow_withered_bone_marsh"]["region"], "willow differs from dead tree")


## GFX-415: the marsh fight stage's dead trees and reeds are recoloured too (no rust-red coral, no lime reeds).
func test_marsh_stage_props_are_recoloured() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/sprites.json"))
	var all: Dictionary = raw as Dictionary
	var table: Dictionary = all.get("sprites", all)
	for key: String in ["backdrop_prop_deadtree", "backdrop_reeds_tuft"]:
		assert_true(table.has(key) and (table[key] as Dictionary).has("recolor"), "%s is recoloured" % key)
