class_name Epilogue
extends RefCounted
## END-001: the life summary handed to EventBus.game_ended when the player ascends.
## Pure: everything comes in as arguments.


## {name, age_years, realm_name, alignment_value, alignment_label, path, sect_name,
## sect_rank_name, deeds_count, top_deeds (<= 5 names, most recent first), clan_name,
## descendants_count, children_count, spouse_name, professions [{name, rank_name}],
## years_cultivated (years of seclusion), deaths (artifact lives spent)}.
## `people`: id -> CharacterData; `clan`: the player's ClanData or null.
static func summary(c: CharacterData, data: GameData, people: Dictionary = {}, clan: ClanData = null) -> Dictionary:
	var sect_name := ""
	var rank_name := ""
	if not c.is_rogue() and data.sects.has(String(c.sect["id"])):
		var sect: SectDef = data.sects[c.sect["id"]]
		sect_name = sect.name
		rank_name = sect.rank_name(int(c.sect["rank"]))
	var path := "rogue" if sect_name == "" else "sect"
	if c.alignment >= 30:
		path = "righteous"
	elif c.alignment <= -30:
		path = "demonic"
	var deed_ids: Array = []
	for id: String in c.deed_days:
		if data.deeds.has(id):
			deed_ids.append(id)
	deed_ids.sort_custom(func(a: String, b: String) -> bool: return int(c.deed_days[a]) > int(c.deed_days[b]))
	var top: Array[String] = []
	for id: String in deed_ids.slice(0, 5):
		top.append(String(data.deeds[id].get("name", id)))
	var spouse_name := ""
	for id in c.spouses:
		var spouse: CharacterData = people.get(id)
		if spouse != null:
			spouse_name = spouse.name
			break
	var profs: Array[Dictionary] = []
	for prof_id: String in c.professions:
		if data.professions.has(prof_id):
			profs.append({"name": (data.professions[prof_id] as ProfessionDef).name, "rank_name": String(data.profession_rank_names[Professions.rank_of(c, prof_id)])})
	return {
		"name": c.name,
		"age_years": c.age_years(),
		"realm_name": Cultivation.realm_label(c, data),
		"alignment_value": c.alignment,
		"alignment_label": Alignment.tier_name(c.alignment, data),
		"path": path,
		"sect_name": sect_name,
		"sect_rank_name": rank_name,
		"deeds_count": deed_ids.size(),
		"top_deeds": top,
		"clan_name": Clans.clan_name(c, data) if clan != null else "",
		"descendants_count": Children.descendants(c, people).size(),
		"children_count": c.children.size(),
		"spouse_name": spouse_name,
		"professions": profs,
		"years_cultivated": LifeStats.get_stat(c, "days_in_seclusion") / Calendar.DAYS_PER_YEAR,
		"deaths": LifeStats.get_stat(c, "respawns"),
	}
