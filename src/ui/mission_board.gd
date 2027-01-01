class_name MissionBoard
extends PanelContainer
## Modal sect mission board, opened from the sect hall: the missions the
## player's sect offers on the left; kind, duration, hand-in items (have/need),
## enemy danger, rewards and cooldown on the right, with a Take button. Missions
## with a fight show its danger (Sects.mission_danger), colored, in the list and
## details, since a mission's foe is always fought. A second
## "Treasury" tab is the sect's contribution shop (G-008e): items with cost and
## minimum rank, bought with GameState.buy_with_contribution. A third "Rank" tab
## (G-011b) lists the sect's ranks with their requirements (contribution, realm,
## trial foe and its danger), stipend and monthly duty, your duty progress this
## month, and "Attempt promotion trial" (GameState.attempt_promotion_trial).
## All rules live in Sects / GameState.

signal closed

## A lost fight is remembered on the board for this many days (WU-107).
const LOSS_MEMORY_DAYS := 60
const KIND_NAMES := {"gather": "Gathering", "hunt": "Hunt", "deliver": "Delivery", "guard": "Escort"}

var _title: Label
var _missions_tab: Button
var _shop_tab: Button
var _rank_tab: Button
var _list: VBoxContainer
const REQ_MET_COLOR := Color("8fd18f")

var _name: Label
var _info: Label
var _description: Label
var _requirements: RichTextLabel
var _danger: Label
var _rewards: Label
var _status: Label
var _take_button: Button
var _close_button: Button
var _selected := ""
## WU-368: the treasury item just claimed (its manual offers "Learn it now"), and whether its method beat the main one.
var _offer_item := ""
var _offer_faster := false
var _offer_button: Button
## "missions", "shop" (the contribution treasury) or "rank".
var _tab := "missions"
## WU-752: the list column's fixed width; list + details (440) + margins fit 1280 with a gutter.
const LIST_WIDTH := 480
const LIST_ROWS_HEIGHT := 376  ## WU-822: ten 34 px rows plus nine 4 px gaps, so the list edge never cuts a row


func _init() -> void:
	add_theme_stylebox_override("panel", UIStyle.card_style())
	custom_minimum_size = Vector2(800, 0)
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	_title = UIStyle.label("", 24, UIStyle.ACCENT)
	box.add_child(_title)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	box.add_child(tabs)
	_missions_tab = UIStyle.button("Missions", _set_tab.bind("missions"))
	_shop_tab = UIStyle.button("Treasury", _set_tab.bind("shop"))
	_rank_tab = UIStyle.button("Rank", _set_tab.bind("rank"))
	for b: Button in [_missions_tab, _shop_tab, _rank_tab]:
		b.toggle_mode = true
		tabs.add_child(b)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 16)
	box.add_child(columns)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(LIST_WIDTH, LIST_ROWS_HEIGHT)  # WU-822: whole rows
	scroll.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true  # WU-869: focusing the fold row scrolls it fully into view
	scroll.name = "ListScroll"
	columns.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)

	var details := VBoxContainer.new()
	details.custom_minimum_size = Vector2(440, 0)
	details.add_theme_constant_override("separation", 8)
	columns.add_child(details)
	var head := HBoxContainer.new()  # WU-870: the shop's header, 64 px icon beside the name (treasury wares)
	head.add_theme_constant_override("separation", 10)
	details.add_child(head)
	_icon = TextureRect.new()
	_icon.name = "ItemIcon"
	_icon.custom_minimum_size = Vector2(64, 64)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.visible = false
	head.add_child(_icon)
	_name = _wrapped(UIStyle.label("", 20, UIStyle.ACCENT))
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_name)
	_info = _wrapped(UIStyle.label("", 15, Color(0.75, 0.75, 0.75)))
	details.add_child(_info)
	_description = _wrapped(UIStyle.label("", 16))
	details.add_child(_description)
	_requirements = RichTextLabel.new()
	_requirements.bbcode_enabled = true
	_requirements.fit_content = true
	_requirements.scroll_active = false
	_requirements.add_theme_font_size_override("normal_font_size", 16)
	_requirements.add_theme_font_size_override("bold_font_size", 16)
	details.add_child(_requirements)
	_danger = _wrapped(UIStyle.label("", 16))
	details.add_child(_danger)
	_rewards = _wrapped(UIStyle.label("", 16, UIStyle.CATEGORY_COLORS["progress"]))
	details.add_child(_rewards)
	_reward_icons = HBoxContainer.new()
	_reward_icons.name = "RewardIcons"
	_reward_icons.add_theme_constant_override("separation", 10)
	details.add_child(_reward_icons)
	_status = _wrapped(UIStyle.label("", 15, UIStyle.CATEGORY_COLORS["warning"]))
	details.add_child(_status)
	_take_button = UIStyle.button("Take mission", _act)
	_take_button.name = "Take"
	details.add_child(_take_button)
	_offer_button = UIStyle.button("", _offer_pressed)
	_offer_button.name = "Offer"
	_offer_button.visible = false
	details.add_child(_offer_button)

	_close_button = UIStyle.button("Close", close)
	box.add_child(_close_button)
	EventBus.player_changed.connect(_on_player_changed_rebuild)


func _wrapped(l: Label) -> Label:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func open(tab: String = "missions") -> void:
	_selected = ""
	_fold_open = false
	_offer_item = ""
	_tab = tab
	var pill := breakthrough_pill_id(GameState.player, GameState.data)
	if pill != "":  # WU-328: the claim goal leads here, so open on the treasury with the pill selected
		_tab = "shop"
		_selected = pill
	_rebuild()
	visible = true
	_focus_selected.call_deferred()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## WU-884: an item-less deliver mission is a chore, not a delivery, so it reads "Duty".
static func kind_label(mission: Dictionary) -> String:
	var kind := String(mission.get("kind", ""))
	if kind == "deliver" and (mission.get("requires", {}) as Dictionary).get("items", {}).is_empty():
		return "Duty"
	return String(KIND_NAMES.get(kind, kind.capitalize()))


## "Hunt  |  takes 5 days  |  +80 contribution" summary line for a mission
## (plus the minimum rank in `c`'s sect, if any).
static func info_text(c: CharacterData, data: GameData, mission: Dictionary) -> String:
	var parts: PackedStringArray = [
		kind_label(mission),
		"takes %s" % Calendar.format_duration(int(mission.get("days", 1))),
		"+%d contribution" % int(mission.get("contribution", 0)),
	]
	var min_rank := int(mission.get("min_rank", 0))
	if min_rank > 0 and not c.is_rogue():
		parts.append("%s or above" % (data.sects[c.sect["id"]] as SectDef).rank_name(min_rank))
	return "  |  ".join(parts)


## Hand-in items as "2 / 5 Spirit Herb" lines and the enemy with its danger
## for `c`; empty when the mission needs neither.
static func requirement_lines(c: CharacterData, data: GameData, mission: Dictionary, region_id: String = "", today: int = -1) -> PackedStringArray:
	var lines: PackedStringArray = []
	var needed: Dictionary = mission.get("requires", {}).get("items", {})
	for item_id in needed:
		var line := "%d / %d %s" % [c.item_count(item_id), int(needed[item_id]), data.items.get(item_id, {}).get("name", item_id)]
		if c.item_count(item_id) < int(needed[item_id]):
			var place := Guidance.gather_place_for(c, data, region_id, item_id, today)
			if place != "":
				var verb := "grows at" if (data.items.get(item_id, {}).get("tags", []) as Array).has("herb") else "found at"
				line += " (%s %s here)" % [verb, place]
		lines.append(line)
	var enemy_id := String(mission.get("enemy", ""))
	if data.enemies.has(enemy_id):
		var enemy: Dictionary = data.enemies[enemy_id]
		lines.append("Defeat: %s (%s)" % [enemy["name"], UIStyle.odds_text(c, data, enemy, bool(enemy.get("lethal", false)))])
	return lines


## WU-310: `lines` (from requirement_lines) as BBCode: a hand-in item you hold enough of is green, one you
## lack is red; other lines (the foe) are left alone.
static func coloured_requirement_lines(c: CharacterData, data: GameData, mission: Dictionary, lines: PackedStringArray) -> PackedStringArray:
	var needed: Dictionary = mission.get("requires", {}).get("items", {})
	var out: PackedStringArray = []
	var i := 0
	for item_id: String in needed:
		if i >= lines.size():
			break
		var met := c.item_count(item_id) >= int(needed[item_id])
		var color := REQ_MET_COLOR if met else UIStyle.danger_color("Deadly")
		out.append("[color=#%s]%s[/color]" % [color.to_html(false), lines[i]])
		i += 1
	for j in range(i, lines.size()):
		out.append(lines[j])
	return out


## "Costs 40 contribution  |  Inner Disciple or above" for a shop entry.
## "Danger: Deadly. A mission's foe is always fought; there is no slipping away."
## for missions with a fight, "" otherwise.
static func danger_text(danger: String) -> String:
	if danger == "":
		return ""
	var text := "Danger: %s." % danger
	if danger == "Deadly" or danger == "Dangerous":
		text += " A mission's foe is always fought; there is no slipping away."
	elif danger == "Risky":
		text += " You will probably win, but a loss is likely enough to prepare for."
	return text


## What reaching `rank` of `c`'s sect takes: contribution (have/need), realm
## and the trial foe with its danger for `c`.
static func rank_requirement_lines(c: CharacterData, data: GameData, rank: int) -> PackedStringArray:
	var lines: PackedStringArray = []
	var def: Dictionary = (data.sects[c.sect["id"]] as SectDef).ranks[rank]
	var need := int(def.get("contribution", 0))
	if bool(def.get("by_contest", false)):  # SECT-050: no contribution gate, no trial
		lines.append(Sects.contest_need(c, data))
	elif need > 0:
		lines.append("%d / %d lifetime contribution" % [mini(int(c.sect["contribution"]), need), need])
	if def.has("min_realm"):
		lines.append("Realm: %s or above" % data.realms[data.realm_index_of(String(def["min_realm"]))].name)
	var trial := String(def.get("trial", ""))
	if trial != "" and data.enemies.has(trial):
		lines.append("Trial: defeat %s in a sparring match (%s)" % [data.enemies[trial]["name"], UIStyle.odds_text(c, data, data.enemies[trial], false)])
	return lines


## A rank's monthly stipend and duty, e.g. ["Stipend: 50 spirit stones, 1 Qi
## Gathering Pill a month", "Monthly duty: 80 contribution"].
static func rank_benefit_lines(data: GameData, sect_id: String, rank: int) -> PackedStringArray:
	var lines: PackedStringArray = []
	var def: Dictionary = (data.sects[sect_id] as SectDef).ranks[rank]
	var stipend: Dictionary = def.get("stipend", {})
	var parts: PackedStringArray = []
	if int(stipend.get("spirit_stones", 0)) > 0:
		parts.append("%d spirit stones" % int(stipend["spirit_stones"]))
	var items: Dictionary = stipend.get("items", {})
	for item_id in items:
		parts.append("%d %s" % [int(items[item_id]), Items.item_plural(data, item_id, int(items[item_id]))])
	lines.append("Stipend: %s" % (", ".join(parts) + " a month" if not parts.is_empty() else "none"))
	var duty := int(def.get("monthly_duty", 0))
	lines.append("Monthly duty: %s" % ("%d contribution (or the stipend is withheld)" % duty if duty > 0 else "none"))
	return lines


## "Duty this month: 20 / 30 contribution" for `c`'s current rank.
static func duty_text(c: CharacterData, data: GameData) -> String:
	var duty := Sects.monthly_duty(c, data)
	if duty <= 0:
		return "Your rank owes no monthly duty."
	var text := "Duty this month: %d / %d contribution" % [mini(Sects.duty_progress(c), duty), duty]
	if bool(c.sect.get("duty_grace", false)):
		text += " (waived: promoted this month)"
	return text


static func shop_info_text(c: CharacterData, data: GameData, entry: Dictionary) -> String:
	var parts: PackedStringArray = ["Costs %d contribution" % int(entry.get("contribution", 0))]
	var min_rank := int(entry.get("min_rank", 0))
	if min_rank > 0 and not c.is_rogue():
		parts.append("%s or above" % (data.sects[c.sect["id"]] as SectDef).rank_name(min_rank))
	var owned := c.item_count(String(entry.get("item_id", "")))
	if owned > 0:
		parts.append("you carry %d" % owned)
	return "  |  ".join(parts)


## WU-870: the Buy button's text: "Buy", or what a ware that is too dear still needs ("Buy (need 85 more contribution)").
static func buy_text(c: CharacterData, data: GameData, item_id: String) -> String:
	var entry := Sects.shop_entry(c, data, item_id)
	if entry.is_empty() or c.is_rogue():
		return "Buy"
	var short := int(entry.get("contribution", 0)) - Sects.contribution_balance(c)
	if short > 0 and int(c.sect["rank"]) >= int(entry.get("min_rank", 0)):
		return "Buy (need %d more contribution)" % short
	return "Buy"


## What a shop item does: its effects, or its equipment slot and stats.
static func shop_item_lines(c: CharacterData, data: GameData, item_id: String) -> PackedStringArray:
	if Equipment.is_equipment(data, item_id):
		return InventoryScreen.describe_equipment(c, data, item_id)
	var lines := Items.describe_effects(data.items.get(item_id, {}).get("effects", {}), data, c)
	var note := method_note(c, data, item_id)
	if note != "":
		lines.append(note)
	return lines


## WU-348: what a method manual does for `c`'s qi next to their current main method; "" for anything else or a method they know.
static func method_note(c: CharacterData, data: GameData, item_id: String) -> String:
	var tech_id := Items.manual_technique(data, item_id)
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null or not def.is_method() or Techniques.knows(c, tech_id):
		return ""
	var main_id := Techniques.main_method(c, data)
	var main_def: TechniqueDef = data.techniques.get(main_id)
	var main_name := "no method" if main_def == null else main_def.name
	var through := ""
	if def.max_realm != "":
		through = ", good through %s" % data.realms[data.realm_index_of(def.max_realm)].name
	return "Cultivation method: qi x%s%s. Yours: %s, x%s." % [
		Techniques.method_rate_of(c, data, tech_id), through, main_name, Techniques.method_rate_of(c, data, main_id)]


## WU-327: details lines for a shop item: its effects/equipment plus, for qi items, what the qi is worth in meditation.
static func shop_detail_lines(c: CharacterData, data: GameData, item_id: String, region_id: String, flags: Dictionary) -> PackedStringArray:
	var lines := shop_item_lines(c, data, item_id)
	var worth := InventoryScreen.qi_worth_line(c, data, item_id, region_id, flags)
	if worth != "":
		lines.append(worth)
	return lines


## Mission ids ordered for the list (WU-841): takeable non-Deadly fights by rating (Weak first), then takeable
## non-fight missions, then takeable Deadly fights, then the ones you can't take now. Data order is kept inside each group.
static func ordered(c: CharacterData, data: GameData, flags: Dictionary, ids: Array[String]) -> Array[String]:
	var ratings := ["Weak", "Even", "Risky", "Dangerous"]
	var groups: Array = []
	for i in ratings.size() + 3:
		groups.append([] as Array[String])
	for mission_id in ids:
		var group := ratings.size() + 2
		if Sects.check_mission(c, data, mission_id, flags) == "":
			var danger := Sects.mission_danger(c, data, mission_id)
			var rating := ratings.find(danger)
			if rating >= 0:
				group = rating
			else:
				group = ratings.size() + 1 if danger == "Deadly" else ratings.size()
		groups[group].append(mission_id)
	var result: Array[String] = []
	for g in groups:
		result.append_array(g)
	return result


func _set_tab(tab: String) -> void:
	_missions_tab.set_pressed_no_signal(tab == "missions")
	_shop_tab.set_pressed_no_signal(tab == "shop")
	_rank_tab.set_pressed_no_signal(tab == "rank")
	if tab == _tab:
		return
	_tab = tab
	_selected = ""
	_offer_item = ""
	_rebuild()
	_focus_selected.call_deferred()


func _clear_list() -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()


## WU-720: rows that cure one of `p`'s injuries first (stable order otherwise). Pure.
static func cure_first(p: CharacterData, data: GameData, ids: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for id in ids:
		if Items.cure_tag(p, data, id) != "":
			out.append(id)
	for id in ids:
		if not out.has(id):
			out.append(id)
	return out


func _add_entry(id: String, label: String, available: bool, cure: String = "") -> void:
	var b := UIStyle.button(label, _select.bind(id))
	b.name = id
	UIStyle.style_list_row(b)  # GFX-372
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true  # WU-752: a long row never widens the board
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.toggle_mode = true
	b.button_pressed = id == _selected
	b.focus_entered.connect(_select.bind(id))
	if not available:
		UIStyle.tint_button_text(b, UIStyle.ROW_DIM)  # GFX-378: dim text, not a faded row
	if cure == "":
		_list.add_child(b)
		return
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.add_child(b)
	var tag := UIStyle.label(cure, 14, Color(0.45, 0.9, 0.5))
	tag.name = "CureTag_" + id
	box.add_child(tag)
	_list.add_child(box)


func _add_hint(text: String) -> void:
	var hint := _wrapped(UIStyle.label(text, 16, Color(0.7, 0.7, 0.7)))
	hint.custom_minimum_size = Vector2(300, 0)
	_list.add_child(hint)


func _rebuild() -> void:
	var p := GameState.player
	var data := GameState.data
	_clear_list()
	_missions_tab.set_pressed_no_signal(_tab == "missions")
	_shop_tab.set_pressed_no_signal(_tab == "shop")
	_rank_tab.set_pressed_no_signal(_tab == "rank")
	_title.text = "Mission Board"
	if not p.is_rogue():
		_title.text = "%s Mission Board   (contribution %d, %d to spend)" % [(data.sects[p.sect["id"]] as SectDef).name, int(p.sect["contribution"]), Sects.contribution_balance(p)]
	if _tab == "shop":
		_rebuild_shop()
	elif _tab == "rank":
		_rebuild_ranks()
	else:
		_rebuild_missions()


## WU-328: the treasury item the HUD's claim goal names (Guidance.sect_pill_claim), "" when the goal is not up.
static func breakthrough_pill_id(p: CharacterData, data: GameData) -> String:
	if Guidance.sect_pill_claim(p, data) == "":
		return ""
	return String(Guidance.sect_pill_entry(p, data).get("item_id", ""))


## "Foundation Establishment Pill (250)", plus " (your breakthrough)" on the pill the claim goal names.
static func shop_label(p: CharacterData, data: GameData, item_id: String) -> String:
	var entry := Sects.shop_entry(p, data, item_id)
	var label := "%s (%d)" % [data.items.get(item_id, {}).get("name", item_id), int(entry["contribution"])]
	if item_id == breakthrough_pill_id(p, data):
		label += " (your breakthrough)"
	var tech_id := Items.manual_technique(data, item_id)
	var min_rank := int(entry.get("min_rank", 0))
	var locked := not p.is_rogue() and min_rank > int(p.sect["rank"])
	if locked:
		# WU-747: "Rank N" only; the detail pane names the rank and the qi rates.
		var rank_tag := " - Rank %d" % min_rank
		label += rank_tag
	elif Techniques.is_faster_method(p, data, tech_id):
		label += " (faster qi)"
	return label


## WU-742: the treasury rows shown: rows up to one rank above `p`'s, claimable ones first, then the next rank's
## (faster method first among them). Rows two or more ranks up stay hidden. Pure.
static func shop_ids(p: CharacterData, data: GameData) -> Array[String]:
	var now: Array[String] = []
	var ahead: Array[String] = []
	var ahead_fast: Array[String] = []
	if p.is_rogue():
		return now
	var rank := int(p.sect["rank"])
	for entry in Sects.shop_items(p, data):
		var item_id := String(entry["item_id"])
		var min_rank := int(entry.get("min_rank", 0))
		if min_rank <= rank:
			now.append(item_id)
		elif min_rank == rank + 1:
			if Techniques.is_faster_method(p, data, Items.manual_technique(data, item_id)):
				ahead_fast.append(item_id)
			else:
				ahead.append(item_id)
	now = cure_first(p, data, now)
	now.append_array(ahead_fast)
	now.append_array(ahead)
	return now


func _rebuild_shop() -> void:
	var p := GameState.player
	var data := GameState.data
	var ids := shop_ids(p, data)
	if not ids.has(_selected):
		_selected = ""
		for item_id in ids:
			if Sects.check_purchase(p, data, item_id) == "":
				_selected = item_id
				break
		if _selected == "" and not ids.is_empty():
			_selected = ids[0]
	if ids.is_empty():
		_add_hint("The sect treasury has nothing to offer you.")
	for item_id in ids:
		var label := shop_label(p, data, item_id)
		var ok := Sects.check_purchase(p, data, item_id) == ""
		_add_entry(item_id, label, ok, Items.cure_tag(p, data, item_id))
		var row := _list.find_child(item_id, true, false) as Button
		if row != null:
			_columnise_shop_row(row, p, data, item_id, label, ok)
	_show_details()


## WU-870: the row's text as columns: 32 px item icon, name (with its tags), and the contribution cost at the right edge.
## The full label (with the cost) stays in the tooltip and meta "label".
func _columnise_shop_row(row: Button, p: CharacterData, data: GameData, item_id: String, label: String, available: bool) -> void:
	var cost := int(Sects.shop_entry(p, data, item_id).get("contribution", 0))
	var cost_text := "(%d)" % cost
	var name_text := label.replace(" " + cost_text, "")
	row.set_meta("label", label)
	row.tooltip_text = label
	row.text = ""
	row.custom_minimum_size.y = 42
	var box := HBoxContainer.new()
	box.name = "ShopCols"
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 8
	box.offset_right = -8
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	var icon := TextureRect.new()
	icon.name = "RowIcon"
	icon.texture = ItemRow.framed(ItemIcon.for_id(data, item_id))
	icon.custom_minimum_size = Vector2(32, 32)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(icon)
	var name_color: Color = row.get_theme_color("font_color") if row.has_theme_color_override("font_color") else Color.WHITE
	var name_label := UIStyle.label(name_text, 17, name_color if not available else Color.WHITE)
	name_label.name = "NameCol"
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.custom_minimum_size.x = 60.0
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(name_label)
	var cost_label := UIStyle.label("%d contrib." % cost, 16, UIStyle.ACCENT if available else UIStyle.ROW_DIM)
	cost_label.name = "CostCol"
	cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(cost_label)
	row.add_child(box)


## WU-854: the first unmet requirement of a mission as a short phrase for its row ("need 3 Spirit Herb",
## "again in 12 days"); "" when it can be taken or the reason is not an item or a wait (the details say it).
static func unmet_reason(p: CharacterData, data: GameData, mission_id: String, flags: Dictionary = {}) -> String:
	if not data.sect_missions.has(mission_id) or Sects.check_mission(p, data, mission_id, flags) == "":
		return ""
	var wait := Sects.mission_cooldown_left(p, mission_id)
	if wait > 0:
		return "again in %s" % Calendar.format_duration(wait)
	var needed: Dictionary = data.sect_missions[mission_id].get("requires", {}).get("items", {})
	for item_id: String in needed:
		if p.item_count(item_id) < int(needed[item_id]):
			return "need %d %s" % [int(needed[item_id]), Items.item_plural(data, item_id, int(needed[item_id]))]
	return ""


## WU-854: the Deadly fight missions (they fold into one row at the bottom of the board), in list order.
static func deadly_ids(p: CharacterData, data: GameData, ids: Array[String], keep_id: String = "") -> Array[String]:
	var out: Array[String] = []
	for mission_id in ids:
		if mission_id != keep_id and Sects.mission_danger(p, data, mission_id) == "Deadly":
			out.append(mission_id)
	return out


const FOLD_ID := "beyond_strength"
var _fold_open := false
var _icon: TextureRect
var _reward_icons: HBoxContainer  # WU-873: one 24 px icon + count per item reward


## WU-770: a mission row's name part: name, the sect's call, cooldown, (have/need). Odds and pay are their own columns.
static func name_part(p: CharacterData, data: GameData, mission_id: String, call_id: String, call_left: int, flags: Dictionary = {}) -> String:
	var mission: Dictionary = data.sect_missions[mission_id]
	var label := String(mission["name"])
	if mission_id == call_id:
		label += " (the sect's call: %s left)" % Text.count_of(call_left, "day")
	if unmet_reason(p, data, mission_id, flags) != "":  # WU-856: a greyed row's reason is its caption line, not part of the name
		return label
	var wait := Sects.mission_cooldown_left(p, mission_id)
	if wait > 0:
		label += " (in %s)" % Calendar.format_duration(wait)
	if String(mission.get("kind", "")) == "deliver" and Sects.check_mission(p, data, mission_id, flags).begins_with("You need "):
		var needed: Dictionary = mission.get("requires", {}).get("items", {})
		for item_id in needed:
			if p.item_count(item_id) < int(needed[item_id]):
				label += " (%d/%d)" % [p.item_count(item_id), int(needed[item_id])]
				break
	return label


## WU-856: the small dim second line of a row: the unmet need with what you hold ("need 2 Cold Iron (have 0)"), or "".
static func caption_for(p: CharacterData, data: GameData, mission_id: String, flags: Dictionary = {}) -> String:
	var why := unmet_reason(p, data, mission_id, flags)
	if why == "" or not why.begins_with("need "):
		return why
	var needed: Dictionary = data.sect_missions[mission_id].get("requires", {}).get("items", {})
	for item_id: String in needed:
		if p.item_count(item_id) < int(needed[item_id]):
			return "%s (have %d)" % [why, p.item_count(item_id)]
	return why


## WU-873: a delivery row's need line as parts: the item, "need 5 Spirit Herbs", "(have 2)" and whether enough is carried.
## {} when the mission is not a delivery or its wait is the reason it is greyed.
static func need_parts(p: CharacterData, data: GameData, mission_id: String, flags: Dictionary = {}) -> Dictionary:
	var mission: Dictionary = data.sect_missions.get(mission_id, {})
	if not ["deliver", "gather"].has(String(mission.get("kind", ""))):
		return {}
	var why := unmet_reason(p, data, mission_id, flags)
	if why != "" and not why.begins_with("need "):
		return {}
	var needed: Dictionary = mission.get("requires", {}).get("items", {})
	if needed.is_empty():
		return {}
	var pick := ""
	for item_id: String in needed:
		if pick == "":
			pick = item_id
		if p.item_count(item_id) < int(needed[item_id]):
			pick = item_id
			break
	var count := int(needed[pick])
	return {"item": pick, "text": "need %d %s" % [count, Items.item_plural(data, pick, count)],
		"have": "(have %d)" % p.item_count(pick), "enough": p.item_count(pick) >= count}


## WU-770: the row as columns: name part, short odds tag ("Easy 100", " !" when the Artifact is low), pay ("+210"), best-pay flag.
static func row_parts(p: CharacterData, data: GameData, mission_id: String, call_id: String, call_left: int, best_id: String, flags: Dictionary = {}) -> Dictionary:
	var mission: Dictionary = data.sect_missions[mission_id]
	var danger := Sects.mission_danger(p, data, mission_id)
	var odds := ""
	var color := Color.WHITE
	if danger != "":
		var chance := Combat.win_chance(p, data, data.enemies[String(mission["enemy"])])
		var pct := roundi(chance * 100.0)
		var word := Combat.odds_label(p, data, data.enemies[String(mission["enemy"])])  # WU-841: same word as the card
		odds = word if pct == 0 else "%s %d" % [word, pct]
		if low_artifact_warning(p, data, mission_id) != "":
			odds += " !"
		color = UIStyle.row_danger_color(danger)
	var pay := int(mission.get("contribution", 0))
	var need := need_parts(p, data, mission_id, flags)
	return {"caption": caption_for(p, data, mission_id, flags) if need.is_empty() else String(need["text"]), "need": need, "name": name_part(p, data, mission_id, call_id, call_left, flags), "odds": odds, "odds_color": color,
		"pay": "+%d" % pay if pay > 0 else "", "best": mission_id == best_id}


## The list label of a mission: name, the sect's call, the pay mark the hint names, cooldown and odds.
## `best_id` is Guidance.best_mission, computed once per rebuild (it rates every mission's fight).
static func label_for(p: CharacterData, data: GameData, mission_id: String, call_id: String, call_left: int, best_id: String, flags: Dictionary = {}) -> String:
	var mission: Dictionary = data.sect_missions[mission_id]
	var label := String(mission["name"])
	if mission_id == call_id:
		label += " (the sect's call: %s left)" % Text.count_of(call_left, "day")
	if mission_id == best_id:
		label += " (best pay)"
	var wait := Sects.mission_cooldown_left(p, mission_id)
	if wait > 0:
		label += " (in %s)" % Calendar.format_duration(wait)
	if String(mission.get("kind", "")) == "deliver" and Sects.check_mission(p, data, mission_id, flags).begins_with("You need "):
		var needed: Dictionary = mission.get("requires", {}).get("items", {})
		for item_id in needed:
			if p.item_count(item_id) < int(needed[item_id]):
				label += " (%d/%d)" % [p.item_count(item_id), int(needed[item_id])]
				break
	var danger := Sects.mission_danger(p, data, mission_id)
	var pay := int(mission.get("contribution", 0))
	var tail := "  +%d" % pay if pay > 0 else ""
	var head := label
	var best_row := ""
	for compact: bool in [false, true]:  # WU-752: too long -> drop "to the death" and the "fair at" suffix (the details keep both)
		label = head
		if danger != "":
			var foe: Dictionary = data.enemies[String(mission["enemy"])]
			var lethal := bool(foe.get("lethal", false)) and not compact
			label += "  [%s]" % UIStyle.odds_text(p, data, foe, lethal)
			if danger == "Deadly" and not compact:
				label += Guidance.fair_from_suffix(p, data, foe)  # SIM-197
			if low_artifact_warning(p, data, mission_id) != "":
				label += " !"
		if tail != "":  # WU-751: the row says what it pays, up front when the tail would not fit the list
			if ShopScreen.row_fits(label + tail, ShopScreen.LIST_WIDTH - LIST_WIDTH):
				label += tail
			else:
				label = String(mission["name"]) + tail + label.substr(String(mission["name"]).length())
		best_row = label
		if ShopScreen.row_fits(label, ShopScreen.LIST_WIDTH - LIST_WIDTH):
			break
	return best_row


## WU-751: the detail's reward lines, the contribution pay first, then the item/stone/alignment rewards.
static func reward_lines(p: CharacterData, data: GameData, mission: Dictionary, skip_items: bool = false) -> PackedStringArray:
	var lines: PackedStringArray = []
	var pay := int(mission.get("contribution", 0))
	if pay > 0:
		lines.append("+%d contribution" % pay)
	var rewards: Dictionary = mission.get("rewards", {})
	if skip_items:  # WU-877: the icon row names the items
		rewards = rewards.duplicate()
		rewards.erase("items")
	lines.append_array(Items.describe_effects(rewards, data, p))
	return lines


func _rebuild_missions() -> void:
	var p := GameState.player
	var data := GameState.data
	var ids := ordered(p, data, GameState.world_flags, Sects.available_missions(p, data, GameState.world_flags))
	var sect_id := String(p.sect.get("id", ""))
	var call_left := SectFactions.call_days_left(GameState.world_flags, sect_id, GameClock.total_days)
	var call_id := SectFactions.call_mission_id(data, sect_id, p)
	if call_left >= 0 and ids.has(call_id):
		ids.erase(call_id)
		ids.insert(0, call_id)
	else:
		call_id = ""
	var best := Guidance.best_mission(p, data, GameState.world_flags)
	if not ids.has(_selected) and _selected != FOLD_ID:
		_selected = best if ids.has(best) and Sects.mission_danger(p, data, best) != "Deadly" else ""
	if ids.is_empty():
		_add_hint("No missions are posted for you. Only sect disciples receive sect missions.")
	var deadly := deadly_ids(p, data, ids, call_id)  # WU-854
	var shown: Array[String] = []
	for mission_id in ids:
		if not deadly.has(mission_id):
			shown.append(mission_id)
	if _fold_open:
		shown.append_array(deadly)
	if _selected != FOLD_ID and not shown.has(_selected):
		_selected = ""
		for mission_id in shown:
			if Sects.check_mission(p, data, mission_id, GameState.world_flags) == "":
				_selected = mission_id
				break
		if _selected == "" and not shown.is_empty():
			_selected = shown[0]
	for mission_id in shown:
		var label := label_for(p, data, mission_id, call_id, call_left, best, GameState.world_flags)
		var danger := Sects.mission_danger(p, data, mission_id)
		var ok := Sects.check_mission(p, data, mission_id, GameState.world_flags) == ""
		_add_entry(mission_id, label, ok)
		var row := _list.get_child(-1) as Button
		if danger != "":
			UIStyle.tint_button_text(row, UIStyle.row_danger_color(danger))
		_columnise(row, row_parts(p, data, mission_id, call_id, call_left, best, GameState.world_flags), ok)
	if not deadly.is_empty():
		var fold := UIStyle.button("%s Beyond your strength (%d)" % ["v" if _fold_open else ">", deadly.size()], _toggle_fold)
		fold.name = FOLD_ID
		UIStyle.style_list_row(fold)
		fold.alignment = HORIZONTAL_ALIGNMENT_LEFT
		fold.focus_entered.connect(_select.bind(FOLD_ID))
		UIStyle.tint_button_text(fold, UIStyle.danger_color("Deadly"))
		_list.add_child(fold)
		_reveal_cut_fold.call_deferred()
	_show_details()


## WU-875: rows differ in height, so the list edge can cut the fold row in half at first open; scroll just far
## enough that a partly visible fold row shows whole (a row wholly below the edge stays where it is).
func _reveal_cut_fold() -> void:
	var fold := _list.get_node_or_null(FOLD_ID) as Button
	var scroll := _list.get_parent() as ScrollContainer
	if fold == null or scroll == null or not fold.is_inside_tree():
		return
	var focused := get_viewport().gui_get_focus_owner() as Control if is_inside_tree() else null
	var top_limit := scroll.scroll_vertical
	if focused != null and _list.is_ancestor_of(focused):  # WU-877: never push the focused row out of the top
		top_limit = int(focused.position.y)
	var bottom := fold.position.y + fold.size.y - scroll.scroll_vertical
	if fold.position.y - scroll.scroll_vertical < scroll.size.y and bottom > scroll.size.y:
		scroll.scroll_vertical = mini(scroll.scroll_vertical + int(ceil(bottom - scroll.size.y)), top_limit)


## WU-854: press the fold row to show or hide the Deadly missions; focus stays on it.
func _toggle_fold() -> void:
	_fold_open = not _fold_open
	_selected = FOLD_ID
	_rebuild()
	var fold := _list.get_node_or_null(FOLD_ID) as Button
	if fold != null and fold.is_inside_tree():
		fold.grab_focus()


## WU-772: width of the name column of a mission row (the list minus margins, the odds and pay columns and gaps).
const NAME_COL_WIDTH := float(LIST_WIDTH) - 16.0 - 112.0 - 52.0 - 12.0 - 8.0


## WU-772: how many lines `name` needs in the mission row's name column (18 px).
static func name_lines_needed(name: String, font: Font) -> int:
	return maxi(1, ceili(font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x / NAME_COL_WIDTH))


## WU-770: swaps a mission row's one-string text for columns (name, odds tag, pay). The full label stays in meta "label".
func _columnise(row: Button, parts: Dictionary, available: bool) -> void:
	row.set_meta("label", row.text)
	row.tooltip_text = row.text
	row.text = ""
	row.custom_minimum_size.y = 34
	var caption_text := String(parts.get("caption", ""))
	var outer := VBoxContainer.new()  # WU-856: line 1 = name + odds + pay, line 2 = a small dim caption
	outer.set_anchors_preset(Control.PRESET_FULL_RECT)  # WU-860: fill the row so ALIGNMENT_CENTER centres a one-line row
	outer.offset_left = 8
	outer.offset_right = -8
	outer.offset_top = 0
	outer.offset_bottom = 0
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.alignment = BoxContainer.ALIGNMENT_CENTER
	outer.add_theme_constant_override("separation", 0)
	var box := HBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 6)
	outer.add_child(box)
	var name_color: Color = row.get_theme_color("font_color") if row.has_theme_color_override("font_color") else Color.WHITE
	var name_label := UIStyle.label(String(parts["name"]), 18, name_color if not available else Color.WHITE)
	name_label.name = "NameCol"
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF  # WU-856: one line, ellipsis when too wide (the details keep the full name)
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.tooltip_text = String(parts["name"])
	name_label.custom_minimum_size.x = 60.0
	if caption_text != "":
		row.custom_minimum_size.y = 50
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(name_label)
	var odds := UIStyle.label(String(parts["odds"]), 16, parts["odds_color"] if available else UIStyle.ROW_DIM)
	odds.name = "OddsCol"
	odds.custom_minimum_size.x = 112
	odds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	odds.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(odds)
	var pay := UIStyle.label(String(parts["pay"]), 18, UIStyle.ACCENT if available else UIStyle.ROW_DIM)
	pay.name = "PayCol"
	pay.custom_minimum_size.x = 52
	pay.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pay.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if bool(parts["best"]):
		pay.text += " *"
		pay.tooltip_text = "Best pay"
	box.add_child(pay)
	if caption_text != "":
		var cap := UIStyle.label(caption_text, 13, UIStyle.ROW_DIM)
		cap.name = "CaptionCol"
		cap.autowrap_mode = TextServer.AUTOWRAP_OFF
		cap.clip_text = true
		cap.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL  # WU-877: a clipped label has no minimum width
		cap.tooltip_text = caption_text
		var need: Dictionary = parts.get("need", {})
		if need.is_empty():
			outer.add_child(cap)
		else:  # WU-873: icon, "need 5 Spirit Herbs", "(have 0)" (green once enough is carried)
			var cap_box := HBoxContainer.new()
			cap_box.name = "NeedLine"
			cap_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cap_box.add_theme_constant_override("separation", 4)
			cap_box.add_child(_small_icon(String(need["item"]), 24))
			cap_box.add_child(cap)
			var have := UIStyle.label(String(need["have"]), 13, Color(0.45, 0.85, 0.45) if bool(need["enough"]) else UIStyle.ROW_DIM)
			have.name = "HaveCol"
			have.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cap_box.add_child(have)
			outer.add_child(cap_box)
	row.add_child(outer)


## WU-873: a small item icon (`px` square), an empty spacer-less rect when the item has no sprite.
func _small_icon(item_id: String, px: int) -> TextureRect:
	var icon := TextureRect.new()
	icon.name = "NeedIcon"
	icon.texture = ItemRow.framed(ItemIcon.for_id(GameState.data, item_id))
	icon.custom_minimum_size = Vector2(px, px)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.tooltip_text = String(GameState.data.items.get(item_id, {}).get("name", ""))
	return icon


func _rebuild_ranks() -> void:
	var p := GameState.player
	if p.is_rogue():
		_selected = ""
		_add_hint("Rogue cultivators hold no rank.")
		_show_details()
		return
	var sect: SectDef = GameState.data.sects[p.sect["id"]]
	var current := int(p.sect["rank"])
	if not _selected.begins_with("rank_"):
		_selected = "rank_%d" % (current + 1 if current + 1 < sect.ranks.size() else current)
	for i in sect.ranks.size():
		var label := sect.rank_name(i)
		if i == current:
			label += "  (your rank)"
		elif i == current + 1:
			label += "  (next)"
		_add_entry("rank_%d" % i, label, i <= current + 1)
	_show_details()


func _show_rank_details() -> void:
	var p := GameState.player
	var data := GameState.data
	var rank := int(_selected.trim_prefix("rank_")) if _selected.begins_with("rank_") else -1
	for c in [_name, _info, _description, _requirements, _rewards, _status, _take_button]:
		c.visible = rank >= 0
	_danger.visible = false
	if rank < 0:
		return
	var sect: SectDef = data.sects[p.sect["id"]]
	var current := int(p.sect["rank"])
	_name.text = sect.rank_name(rank)
	_info.text = "Your rank: %s  |  %d lifetime contribution, %d to spend" % [sect.rank_name(current), int(p.sect["contribution"]), Sects.contribution_balance(p)]
	_description.text = duty_text(p, data)
	var reqs := rank_requirement_lines(p, data, rank)
	_requirements.visible = not reqs.is_empty() and rank > current
	_requirements.text = "Requires:\n  " + "\n  ".join(reqs)
	_rewards.text = "\n".join(rank_benefit_lines(data, sect.id, rank))
	_take_button.text = "Attempt promotion trial"
	var is_next := rank == current + 1
	_take_button.visible = is_next and String(sect.ranks[rank].get("trial", "")) != ""
	var reason := ""
	if rank <= current:
		reason = "You hold this rank." if rank == current else "You have risen past this rank."
	elif not is_next:
		reason = "Reach %s first." % sect.rank_name(current + 1)
	else:
		reason = Sects.check_promotion(p, data)
	_status.text = reason
	_status.visible = reason != ""
	_take_button.disabled = reason != ""


func _select(mission_id: String) -> void:
	if mission_id == _selected:
		return
	_selected = mission_id
	_offer_item = ""
	for b in _list.get_children():
		if b is Button:
			b.set_pressed_no_signal(b.name == mission_id)
	_show_details()


## WU-189: a lethal Risky/Dangerous/Deadly fight while the Creation Artifact is nearly
## empty warns that losing could end the run; "" otherwise.
static func low_artifact_warning(c: CharacterData, data: GameData, mission_id: String) -> String:
	if c.artifact_lives < 0 or c.artifact_lives > Guidance.LOW_ARTIFACT_LIVES:
		return ""
	if not ["Risky", "Dangerous", "Deadly"].has(Sects.mission_danger(c, data, mission_id)):
		return ""
	var enemy: Dictionary = data.enemies.get(String(data.sect_missions.get(mission_id, {}).get("enemy", "")), {})
	if not bool(enemy.get("lethal", false)):
		return ""
	var holds := "holds no lives" if c.artifact_lives == 0 else "holds %d life" % c.artifact_lives
	return "Your Creation Artifact %s. Losing this fight could be the end." % holds


## "You lost this fight 12 days ago." once a lost mission fight is offered again
## (Sects.last_loss_days_ago), "" when it was never lost or more than LOSS_MEMORY_DAYS ago.
static func loss_text(c: CharacterData, mission_id: String) -> String:
	var days := Sects.last_loss_days_ago(c, mission_id)
	if days < 0 or days > LOSS_MEMORY_DAYS:
		return ""
	if days == 0:
		return "You lost this fight today."
	return "You lost this fight %s ago." % Calendar.format_duration(days)


func _show_details() -> void:
	_icon.visible = false
	_fill_reward_icons({})
	if _tab == "shop":
		_show_shop_details()
		return
	if _tab == "rank":
		_show_rank_details()
		return
	_take_button.text = "Take mission"
	var p := GameState.player
	var data := GameState.data
	var mission: Dictionary = data.sect_missions.get(_selected, {})
	for c in [_name, _info, _description, _requirements, _rewards, _status, _take_button]:
		c.visible = not mission.is_empty()
	if _selected == FOLD_ID:  # WU-854
		_name.visible = true
		_name.text = "Beyond your strength"
		_description.visible = true
		_description.text = "Deadly means you would almost surely lose: the foe is far beyond you. A mission's foe is always fought and a loss can cost your life, so these stay folded. Press to show or hide them."
		_danger.visible = false
		return
	var danger := Sects.mission_danger(p, data, _selected) if not mission.is_empty() else ""
	_danger.visible = danger != ""
	_danger.text = Warnings.append_to(p, danger_text(danger)) if danger != "" else ""
	if danger != "":  # WU-752: what the trimmed list row leaves out
		var foe: Dictionary = data.enemies.get(String(mission.get("enemy", "")), {})
		if not foe.is_empty():
			if bool(foe.get("lethal", false)):
				_danger.text += "\nThe fight is to the death."
			var fair := Guidance.fair_from_suffix(p, data, foe)
			if danger == "Deadly" and fair != "":
				_danger.text += "\nFair at %s." % fair.trim_prefix(" · fair at ")
	var lost := loss_text(p, _selected) if danger != "" else ""
	if lost != "" and Sects.check_mission(p, data, _selected, GameState.world_flags) == "":
		_danger.text += "\n" + lost
	var low := low_artifact_warning(p, data, _selected) if danger != "" else ""
	if low != "":
		_danger.text += "\n" + low
	_danger.add_theme_color_override("font_color", UIStyle.danger_color(danger))
	if mission.is_empty():
		return
	_name.text = mission["name"]
	_info.text = info_text(p, data, mission)
	_description.text = String(mission.get("description", ""))
	var reqs := requirement_lines(p, data, mission, GameState.current_region, GameClock.total_days)
	_requirements.visible = not reqs.is_empty()
	_requirements.text = "Requires:\n  " + "\n  ".join(coloured_requirement_lines(p, data, mission, reqs))
	var rewards := reward_lines(p, data, mission, true)
	_rewards.visible = not rewards.is_empty()
	_rewards.text = "Rewards:\n  " + "\n  ".join(rewards)
	_fill_reward_icons(mission.get("rewards", {}).get("items", {}))
	var reason := Sects.check_mission(p, data, _selected, GameState.world_flags)
	var cooldown := int(mission.get("cooldown_days", 0))
	_status.text = reason
	if reason == "" and cooldown > 0:
		_status.text = "Offered again %s after you take it." % Calendar.format_duration(cooldown)
	_take_button.disabled = reason != ""


## WU-873: icon + "x2" per item reward under the Rewards text (empty = hidden).
func _fill_reward_icons(items: Dictionary) -> void:
	for c in _reward_icons.get_children():
		_reward_icons.remove_child(c)
		c.queue_free()
	_reward_icons.visible = not items.is_empty()
	for item_id: String in items:
		_reward_icons.add_child(_small_icon(item_id, 24))
		var count := UIStyle.label("%d %s" % [int(items[item_id]), Items.item_plural(GameState.data, item_id, int(items[item_id]))], 15, UIStyle.CATEGORY_COLORS["progress"])
		count.name = "RewardCount"
		_reward_icons.add_child(count)


func _show_shop_details() -> void:
	var p := GameState.player
	var data := GameState.data
	var entry := Sects.shop_entry(p, data, _selected)
	for c in [_name, _info, _description, _requirements, _rewards, _status, _take_button]:
		c.visible = not entry.is_empty()
	_danger.visible = false
	if entry.is_empty():
		return
	var item: Dictionary = data.items.get(_selected, {})
	_name.text = String(item.get("name", _selected))
	_icon.texture = ItemRow.framed(ItemIcon.for_id(data, _selected))
	_icon.visible = _icon.texture != null
	_info.text = shop_info_text(p, data, entry)
	_description.text = String(item.get("description", ""))
	_requirements.visible = false
	var lines := shop_detail_lines(p, data, _selected, GameState.current_region, GameState.world_flags)
	_rewards.visible = not lines.is_empty()
	_rewards.text = "\n".join(lines)
	var reason := Sects.check_purchase(p, data, _selected)
	_status.text = reason
	_status.visible = reason != ""
	_take_button.text = buy_text(p, data, _selected)
	_take_button.disabled = reason != ""
	_update_offer()


func _act() -> void:
	if _tab == "shop":
		_buy()
	elif _tab == "rank":
		GameState.offer_promotion_trial()  # WU-609: the HUD stages the trial card
		if visible:
			_focus_selected.call_deferred()
	else:
		_take()


func _buy() -> void:
	if _selected == "":
		return
	var before := GameState.player.item_count(_selected)
	GameState.buy_with_contribution(_selected)
	_offer_item = ""
	var tech_id := Items.manual_technique(GameState.data, _selected)
	if tech_id != "" and GameState.player.item_count(_selected) > before \
			and Techniques.can_learn(GameState.player, GameState.data, tech_id) == "":
		_offer_item = _selected
		_offer_faster = Techniques.is_faster_method(GameState.player, GameState.data, tech_id)
		_update_offer()
		if visible:
			_offer_button.grab_focus.call_deferred()
		return
	if visible:
		_focus_selected.call_deferred()


## WU-368: after a claim, a button to learn the manual's technique, then (a faster method) to make it the main one.
func _update_offer() -> void:
	_offer_button.visible = false
	if _tab != "shop" or _offer_item == "" or _offer_item != _selected:
		return
	var p := GameState.player
	var data := GameState.data
	var tech_id := Items.manual_technique(data, _offer_item)
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null:
		return
	if not Techniques.knows(p, tech_id):
		if p.item_count(_offer_item) > 0 and Techniques.can_learn(p, data, tech_id) == "":
			_offer_button.text = "Learn %s now" % def.name
			_offer_button.visible = true
	elif _offer_faster and Techniques.main_method(p, data) != tech_id:
		_offer_button.text = "Set %s as your main method" % def.name
		_offer_button.visible = true


func _offer_pressed() -> void:
	var tech_id := Items.manual_technique(GameState.data, _offer_item)
	if tech_id == "":
		return
	if Techniques.knows(GameState.player, tech_id):
		GameState.set_main_method(tech_id)
	else:
		GameState.use_item(_offer_item)
	_update_offer()
	if visible:
		(_offer_button if _offer_button.visible else _close_button).grab_focus.call_deferred()


func _take() -> void:
	var mission_id := _selected
	if mission_id == "":
		return
	# A fight closes every screen for the combat report; otherwise stay open.
	GameState.take_mission(mission_id)
	if visible:
		_focus_selected.call_deferred()


func _focus_selected() -> void:
	if not visible:
		return
	var b := _list.get_node_or_null(NodePath(_selected)) as Button
	if b != null:
		b.grab_focus()
	else:
		_close_button.grab_focus()


func _on_player_changed_rebuild() -> void:
	if visible:
		_rebuild()
