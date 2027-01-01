class_name RealmDef
extends RefCounted
## One major cultivation realm (e.g. Qi Refining) and its minor stages.

var id := ""
var name := ""
## WU-875: optional short form for one-line captions ("Foundation"); defaults to the first word of a long name.
var short_name := ""
## One or two sentences about what the realm means to a cultivator (realm card).
var description := ""
var stage_names: PackedStringArray = [""]
var qi_base := 0.0
var qi_growth := 1.0
var base_qi_per_day := 0.0
## Multiplier on fixed qi gains (items, deeds, Devouring) in this realm (SIM-176).
var fixed_qi_scale := 1.0
var lifespan_years := 0
## Chance to break INTO this realm from the previous realm's final stage.
var breakthrough_chance := 1.0
## Fraction of qi lost when a breakthrough into this realm fails.
var failure_qi_loss := 0.0
## Chance of a breakthrough_failure injury when the attempt into this realm fails
## (FOUND-008); -1 = use the injuries.json source chance.
var failure_injury_chance := -1.0
## Heavenly Tribulation summoned when breaking INTO this realm ({} = none):
## {waves, strength, growth, variance} (see Tribulation).
var tribulation: Dictionary = {}
## Optional inner vision before breaking INTO this realm ({} = none, see HeartVision).
var heart_vision: Dictionary = {}


static func from_dict(d: Dictionary) -> RealmDef:
	var r := RealmDef.new()
	r.id = d.get("id", "")
	r.name = d.get("name", r.id)
	r.short_name = String(d.get("short_name", ""))
	r.description = d.get("description", "")
	r.stage_names = PackedStringArray(d.get("stage_names", [""]))
	r.qi_base = float(d.get("qi_base", 0))
	r.qi_growth = float(d.get("qi_growth", 1))
	r.base_qi_per_day = float(d.get("base_qi_per_day", 0))
	r.fixed_qi_scale = float(d.get("fixed_qi_scale", 1.0))
	r.lifespan_years = int(d.get("lifespan_years", 0))
	r.breakthrough_chance = float(d.get("breakthrough_chance", 1))
	r.failure_qi_loss = float(d.get("failure_qi_loss", 0))
	r.failure_injury_chance = float(d.get("failure_injury_chance", -1.0))
	r.tribulation = d.get("tribulation", {})
	r.heart_vision = d.get("heart_vision", {})
	return r


func stage_count() -> int:
	return stage_names.size()


func qi_required(stage: int) -> float:
	return qi_base * pow(qi_growth, stage)


func stage_label(stage: int) -> String:
	if stage < 0 or stage >= stage_count() or stage_names[stage] == "":
		return name
	return "%s, %s" % [name, stage_names[stage]]


## WU-875: the realm's short name: its `short_name` field, else the name itself (<= 12 chars) or its first word.
func short_label() -> String:
	if short_name != "":
		return short_name
	return name if name.length() <= 12 else name.split(" ")[0]


## GFX-549: compact form for the HUD pill: first word of a long realm name, a stage without "Layer"
## ("Foundation · Peak", "Qi Refining · 3rd"). The full label stays in stage_label().
func stage_short(stage: int) -> String:
	var short_name := short_label()
	if stage < 0 or stage >= stage_count() or stage_names[stage] == "":
		return short_name
	return "%s · %s" % [short_name, stage_names[stage].replace(" Layer", "")]
