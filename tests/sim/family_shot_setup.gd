extends RefCounted
## GFX-404: builds the family the `--family` screenshot flag shows (a spouse, two children of different ages and a parent)
## through the same Family/Npcs calls a save would hold. Static so a unit test can run it headless.


## Returns the ids by role: {"spouse", "parent", "son", "elder", "daughter"}. `gs` is the GameState node (session started).
static func setup(gs: Node) -> Dictionary:
	var c: CharacterData = gs.player
	var wife := Npcs.spawn(gs.npcs, gs.data, _rng(11), {"gender": "female", "age_years": 28, "region": gs.current_region})
	Family.marry(c, wife, "wife")
	var son := Npcs.spawn(gs.npcs, gs.data, _rng(12), {"gender": "male", "age_years": 7, "region": gs.current_region})
	var elder := Npcs.spawn(gs.npcs, gs.data, _rng(15), {"gender": "male", "age_years": 9, "region": gs.current_region})  # WU-805: old enough to be taught
	var daughter := Npcs.spawn(gs.npcs, gs.data, _rng(13), {"gender": "female", "age_years": 2, "region": gs.current_region})
	var father := Npcs.spawn(gs.npcs, gs.data, _rng(14), {"gender": "male", "age_years": 55, "region": gs.current_region})
	for kid in [son, daughter, elder]:
		kid.parents = [c.id, wife.id] as Array[String]
	c.children.append_array([son.id, daughter.id, elder.id])
	c.parents = [father.id] as Array[String]
	# WU-812: an 18-year-old unmarried child and two match candidates in the same region
	var grown := Npcs.spawn(gs.npcs, gs.data, _rng(16), {"gender": "male", "age_years": 18, "region": gs.current_region})
	grown.parents = [c.id, wife.id] as Array[String]
	c.children.append(grown.id)
	gs.npc_favor[grown.id] = 30
	var match_a := Npcs.spawn(gs.npcs, gs.data, _rng(17), {"gender": "female", "age_years": 19, "region": gs.current_region})
	var match_b := Npcs.spawn(gs.npcs, gs.data, _rng(18), {"gender": "female", "age_years": 21, "region": gs.current_region})
	Children.note_milestone(gs.world_flags, "%s turns 6: old enough to start cultivating (Family screen [F])." % son.name, 4 * Calendar.DAYS_PER_YEAR + 40)  # WU-807
	Children.note_milestone(gs.world_flags, "%s turns 9: old enough to be taught a technique." % elder.name, 5 * Calendar.DAYS_PER_YEAR + 100)
	return {"spouse": wife.id, "parent": father.id, "son": son.id, "elder": elder.id, "daughter": daughter.id, "grown": grown.id, "match_a": match_a.id, "match_b": match_b.id}


static func _rng(seed_value: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	return r
