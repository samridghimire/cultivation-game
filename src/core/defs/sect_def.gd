class_name SectDef
extends RefCounted
## A sect the player may join. Alignment bounds are inclusive.

var id := ""
var name := ""
var description := ""
## WU-724: optional short name (<= 14 chars) for tight HUD lines; "" = use `name`.
var short_name := ""
var alignment_tag := "neutral"
var min_alignment := -1000
var max_alignment := 1000
var min_realm := "mortal"
var cultivation_bonus := 1.0
## SECT-064: qi density of the sect's quiet chamber at its home hall (0 = none); members see max(region, this).
var hall_qi_density := 0.0
var favored_professions: PackedStringArray = []
var ranks: Array[Dictionary] = []  # [{name, contribution, min_realm?, trial?, stipend?, monthly_duty?}], ascending
var robe_color := ""  # hex; "" = the default rogue robe
## Reputation (Reputation system) needed to join.
var reputation_min_join := -1000000
## Witnessed alignment changes move this sect's reputation by delta * deed_scale.
var reputation_deed_scale := 0.0
## Contribution shop (G-008c): [{item_id, contribution, min_rank}].
var shop: Array[Dictionary] = []
## The elder's monthly lecture (SECT-005): {name, days, qi_days, insight_chance, insights}; {} = none.
var lecture: Dictionary = {}
## SECT-038: the yearly outer-sect contest {month, rounds, foes, prizes}; {} = none.
var contest: Dictionary = {}
## SECT-045: the yearly inner-sect contest for ranks 2+, same shape as `contest`; {} = none.
var inner_contest: Dictionary = {}
## SECT-055: the yearly autumn outing {day_min, day_max, days, contribution, favor, region_pool}; {} = none.
var outing: Dictionary = {}
## SECT-058: the year-end gathering {day_min, day_max, days, contribution, favor, text}; {} = none.
var year_end: Dictionary = {}
## Region the sect calls home (TRAV-004); "" = none (any hall serves).
var home_region := ""
## GFX-241: {count, form} of disciples drilling on the hall court; {} = none.
var court_drill: Dictionary = {}
## SECT-032: what the steward gives a new disciple at the home hall: {line, items}; {} = none.
var welcome: Dictionary = {}
## WU-719: the sect's named elders by card role {hall, examiner} -> npc id (npcs.json); {} = none.
var elders: Dictionary = {}
## SECT-065: true lets the hall elder and the examiner be the same npc (a sect with one elder).
var one_elder: bool = false
## C-480: the elders' card lines {join, report, trial_win, trial_lose, contest_open} -> text; {} = none.
var elder_lines: Dictionary = {}
var sect_mate_asks: Array = []  ## C-439: this sect's own favor asks (family.json asks shape)


static func from_dict(d: Dictionary) -> SectDef:
	var s := SectDef.new()
	s.id = d.get("id", "")
	s.name = d.get("name", s.id)
	s.description = d.get("description", "")
	s.short_name = String(d.get("short_name", ""))
	s.alignment_tag = d.get("alignment", "neutral")
	s.min_alignment = int(d.get("min_alignment", -1000))
	s.max_alignment = int(d.get("max_alignment", 1000))
	s.min_realm = d.get("min_realm", "mortal")
	s.cultivation_bonus = float(d.get("cultivation_bonus", 1))
	s.favored_professions = PackedStringArray(d.get("favored_professions", []))
	s.ranks.assign(d.get("ranks", []))
	s.robe_color = String(d.get("robe_color", ""))
	s.court_drill = d.get("court_drill", {})
	var rep: Dictionary = d.get("reputation", {})
	s.reputation_min_join = int(rep.get("min_join", s.reputation_min_join))
	s.reputation_deed_scale = float(rep.get("deed_scale", 0))
	s.shop.assign(d.get("shop", []))
	s.lecture = d.get("lecture", {})
	s.contest = d.get("contest", {})
	s.inner_contest = d.get("inner_contest", {})
	s.outing = d.get("outing", {})
	s.year_end = d.get("year_end", {})
	s.home_region = String(d.get("home_region", ""))
	s.hall_qi_density = float(d.get("hall_qi_density", 0.0))
	s.welcome = d.get("welcome", {})
	s.elders = d.get("elders", {})
	s.one_elder = bool(d.get("one_elder", false))
	s.elder_lines = d.get("elder_lines", {})
	s.sect_mate_asks = d.get("sect_mate_asks", [])
	return s


## WU-719: the npc id of this sect's elder for card `role` ("hall", "examiner"); "" when none.
## SECT-065: a missing examiner falls back to the hall elder.
func elder_npc(role: String) -> String:
	if role == "examiner" and not elders.has("examiner"):
		return String(elders.get("hall", ""))
	return String(elders.get(role, ""))


func rank_name(rank: int) -> String:
	if rank < 0 or rank >= ranks.size():
		return "Member"
	return ranks[rank].get("name", "Member")
