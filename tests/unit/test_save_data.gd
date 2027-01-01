extends TestCase


func test_character_round_trips_through_json() -> void:
	var c := new_character()
	c.realm_index = 2
	c.stage = 3
	c.qi = 1234.5
	c.alignment = -321
	c.sect = {"id": "blood_lotus_sect", "rank": 1, "contribution": 450}
	Professions.add_xp(c, data(), "alchemist", 250.0)
	c.add_item("qi_gathering_pill", 3)

	var json := JSON.stringify(c.to_dict())
	var restored := CharacterData.from_dict(JSON.parse_string(json))
	assert_eq(restored.to_dict(), c.to_dict())
	assert_eq(typeof(restored.realm_index), TYPE_INT)
	assert_eq(typeof(restored.inventory["qi_gathering_pill"]), TYPE_INT)


func test_calendar() -> void:
	assert_eq(Calendar.format_date(0), "Year 1, Month 1, Day 1")
	assert_eq(Calendar.format_date(Calendar.DAYS_PER_YEAR + Calendar.DAYS_PER_MONTH + 4), "Year 2, Month 2, Day 5")
	assert_eq(Calendar.format_duration(Calendar.DAYS_PER_YEAR + Calendar.DAYS_PER_MONTH), "1 year and 1 month")
	assert_eq(Calendar.format_duration(51), "1 month and 21 days")
	assert_eq(Calendar.format_duration(Calendar.DAYS_PER_MONTH), "1 month")
	assert_eq(Calendar.format_duration(Calendar.DAYS_PER_YEAR + 2 * Calendar.DAYS_PER_MONTH + 3), "1 year, 2 months and 3 days")
	assert_eq(Calendar.format_duration(0), "0 days")


## QA-20261003-4: guard for CLAUDE.md rule 5. Every CharacterData field must be
## saved by to_dict and restored by from_dict, so a new field that is left out
## fails here instead of silently resetting when a save is loaded.
func _script_vars(c: CharacterData) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for prop in c.get_property_list():
		if int(prop["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			out.append(prop)
	return out


func test_every_character_field_is_saved() -> void:
	var c := new_character()
	var saved := c.to_dict()
	for prop in _script_vars(c):
		assert_true(saved.has(prop["name"]), "CharacterData.%s is missing from to_dict()" % prop["name"])


func test_every_character_field_survives_a_save() -> void:
	var c := new_character()
	# Simple fields get a generic non-default value; dictionaries need their real shape.
	for prop in _script_vars(c):
		var field: String = prop["name"]
		match int(prop["type"]):
			TYPE_BOOL:
				c.set(field, not bool(c.get(field)))
			TYPE_INT:
				c.set(field, int(c.get(field)) + 7)
			TYPE_FLOAT:
				c.set(field, float(c.get(field)) + 0.5)
			TYPE_STRING:
				c.set(field, "x_" + field)
			TYPE_ARRAY:
				if (c.get(field) as Array).get_typed_builtin() == TYPE_DICTIONARY:
					(c.get(field) as Array).append({"x": field})
				else:
					(c.get(field) as Array).append("x_" + field)
	c.qi_pace_marks = [[40, 5.5]]  # SIM-206: [day, total] pairs, not strings
	c.spouse_ranks = {"x_spouses": "wife"}
	c.pregnancy = {"partner": "x_spouses", "days_left": 30}
	c.attributes["charisma"] = 13
	c.spiritual_roots = {"fire": 77}
	Professions.add_xp(c, data(), "alchemist", 250.0)
	c.sect = {"id": "blood_lotus_sect", "rank": 1, "contribution": 450}
	c.add_item("qi_gathering_pill", 3)
	c.equipment = {"weapon": "iron_sword"}
	c.techniques = {"x_tech": {"level": 2, "xp": 12.5}}
	c.injuries = {"x_injury": 9}
	Buffs.add(c, "x_buff", "X Buff", 5, {"attack": 1.5})
	c.mission_cooldowns = {"x_mission": 400}
	c.mission_losses = {"x_mission": 390}
	c.deed_days = {"help_villager": 12}
	c.craft_clients = {"headman": 3}
	c.life_stats = {"fights_won": 3}
	c.wins_by_foe = {"wild_boar": 4}
	c.losses_by_foe = {"wild_boar": 1}
	c.fought_foes = {"wild_boar": true}
	c.year_start_stats = {"fights_won": 1}
	c.season_start_stats = {"fights_won": 1}
	c.trial_progress = {"fist_saint_grave": 2}
	c.training = {"assignment": "profession", "profession": "alchemist"}
	c.npc_action_days = {"pointers:elder": 12}
	c.artifact_storage = {"spirit_stone": 12}
	c.artifact_won = {"wild_boar": true}
	c.artifact_marks = {"realm": 1, "stage": 2, "discoveries": 3, "floors": 4}
	c.artifact_spoke = {"first_breakthrough": true}
	c.artifact_gains = [{"day": 3, "source": "stage", "amount": 15}]
	c.reputation = {"azure_cloud_sect": 150}
	c.abode_storage = {"iron_ore": 4}
	c.secret_realms = {"verdant_remnant": {"opening": 2, "floor": 1}}
	c.grudges = {"npc_test_victim": 40}
	c.gratitude = {"npc_test_friend": 25}
	c.folk_gift_day = {"npc_test_friend": 77}
	c.folk_tier_seen = {"npc_test_friend": 1}
	c.folk_news = {"npc_test_friend": "promotion"}
	c.friend_news = {"npc_test_friend": {"kind": "qi_start", "realm": "Qi Refining", "day": 5, "told": false}}
	c.friend_news_realm = {"npc_test_friend": 1}
	c.friend_aid = {"npc_test_friend": {"realm": 2, "item": "foundation_establishment_pill", "day": 7}}
	c.friend_thanks = {"npc_test_friend": {"gift": "spirit_herb", "aid_item": "foundation_establishment_pill", "day": 9}}
	c.aid_bonus = 0.15
	c.aid_wait = 30
	c.contest_record = {"outer": {"best_round": 2, "last_year": 3, "sect": "azure_cloud_sect"}}
	c.contest_years = {"outer": 3, "inner": 4}
	c.lessons_taught = {"hunter_ma:0": 12}
	c.folk_tiers_seeded = true
	c.catch_log = {"silver_carp": 3}
	c.herb_log = {"dew_grass": 2}
	c.hunt_log = {"wild_boar": 2}
	c.season_tasks = {"season_key": "1-spring", "progress": {"spring_bream": 1}, "done": false}
	c.hunt_spoils = {"wild_boar": {"boar_tusk": 3}}
	c.great_beasts = {"old_tusker_boar": 12}
	c.marked_days = {40: "Market: Qingshi Village"}
	c.great_beast_realms = {"old_tusker_boar": 2}
	c.market_regular = {"travelling_market_stall": 2}
	c.cooked_meals = {"fish_stew": 2}
	c.folk_visit_day = {"npc_test_friend": 88}
	c.folk_companion = {"npc": "npc_test_friend", "day": 90}
	c.folk_companion_day = {"npc_test_friend": 90}
	c.dao = {"sword_dao": {"level": 2, "progress": 30.5}}
	c.garden = [{"item": "flame_lotus", "days_left": 40}]
	c.field_plots = {"qingshi_village:Farmer Tian's Spare Field": {"paid_until": 90, "crops": [{"item": "spirit_herb", "days_left": 12, "bonus_acc": 0.25}]}}
	c.commissions = [{"profession": "alchemist", "recipe": "qi_gathering_pill", "item": "qi_gathering_pill", "count": 2, "reward": 9, "xp": 10.0, "due_day": 77}]
	c.companion_xp = {"x_companions": 30}
	c.encounter_counts = {"forest_lost": 3}
	c.encounter_last_day = {"forest_lost": 410}
	c.explore_days = {"misty_forest": 7}
	c.renown = {"misty_forest": 30}
	c.shop_deals = {"misty_forest": {"mult": 0.9, "until": 120}}
	c.bounty = {"id": "iron_back_boar_bounty", "until_day": 90}
	c.bounty_cooldowns = {"blood_eyed_wolf_bounty": 400}
	var restored := CharacterData.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())))
	var before := c.to_dict()
	var after := restored.to_dict()
	for prop in _script_vars(c):
		var field: String = prop["name"]
		assert_eq(after.get(field), before.get(field), "CharacterData.%s does not survive a save" % field)
	for field in before:
		if before[field] is Dictionary:
			assert_false((before[field] as Dictionary).is_empty(), "test fixture: give dictionary field '%s' a value" % field)
