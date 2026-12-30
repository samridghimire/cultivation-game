class_name ClanScreen
extends PanelContainer
## Modal clan screen (FAM-005b). Without a clan it shows the founding
## requirements and a "Found the <Surname> Clan" button (Clans.check_found
## reason when unavailable). With a clan: treasury and deposits, members by
## rank on the left with rank changes, and people in the current region who
## could be recruited as retainers. The heir (Clans.heir, FAM-008b) is named in
## the summary and marked in the list; descendant members can be named heir.
## The Estate section (FAM-006b) lists buildings with their level, effects and
## a build/upgrade action (ClanEstate), and the NPC clans of the realm are
## summarized (FAM-009d). Rules live in Clans / ClanEstate / GameState.

signal closed

const DEPOSITS: Array[int] = [10, 100]

var _title: Label
var _summary: Label
var _found_box: VBoxContainer
var _found_info: Label
var _found_status: Label
var _found_button: Button
var _clan_box: HBoxContainer
var _deposit_box: HBoxContainer
var _list: VBoxContainer
var _name: Label
var _info: Label
var _favor_slot: VBoxContainer  # WU-847
var _status: Label
var _actions: VBoxContainer
var _close_button: Button
var _check_box: VBoxContainer
var _cards: VBoxContainer
var _card_detail: Label
var _ally_note: Label  # WU-815
var _found_card := ""
var _clan_grid: GridContainer
## "m:<id>" for a member, "r:<id>" for a recruit candidate, "b:<id>" for an
## estate building, or "".
var _selected := ""


func _init() -> void:
	add_theme_stylebox_override("panel", UIStyle.card_style())
	custom_minimum_size = Vector2(800, 0)
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	_title = UIStyle.label("", 24, UIStyle.ACCENT)
	box.add_child(_title)
	_summary = _wrapped(UIStyle.label("", 16))
	box.add_child(_summary)
	_ally_note = _wrapped(UIStyle.label("", 14, Color(0.7, 0.7, 0.7)))
	_ally_note.name = "AllyNote"
	box.add_child(_ally_note)

	_found_box = VBoxContainer.new()
	_found_box.add_theme_constant_override("separation", 8)
	box.add_child(_found_box)
	_found_info = _wrapped(UIStyle.label("", 16))
	_found_box.add_child(_found_info)
	_found_status = _wrapped(UIStyle.label("", 15, UIStyle.CATEGORY_COLORS["warning"]))
	_found_box.add_child(_found_status)
	_check_box = VBoxContainer.new()
	_check_box.name = "Checklist"
	_found_box.add_child(_check_box)
	_found_button = UIStyle.button("", _found)
	_found_button.name = "Found"
	_found_box.add_child(_found_button)
	_found_box.add_child(UIStyle.label("Clans of the realm", 16, Color(0.75, 0.75, 0.75)))
	var cards_row := HBoxContainer.new()
	cards_row.add_theme_constant_override("separation", 16)
	_found_box.add_child(cards_row)
	_cards = VBoxContainer.new()
	_cards.name = "Cards"
	_cards.add_theme_constant_override("separation", 4)
	_cards.custom_minimum_size = Vector2(540, 0)
	cards_row.add_child(_cards)
	_card_detail = _wrapped(UIStyle.label("", 15, Color(0.8, 0.8, 0.8)))
	_card_detail.custom_minimum_size = Vector2(200, 0)
	_card_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_row.add_child(_card_detail)

	_deposit_box = HBoxContainer.new()
	_deposit_box.add_theme_constant_override("separation", 8)
	box.add_child(_deposit_box)
	for amount in DEPOSITS:
		var b := UIStyle.button("Deposit %d" % amount, _deposit.bind(amount))
		b.name = "Deposit%d" % amount
		_deposit_box.add_child(b)

	_clan_box = HBoxContainer.new()
	_clan_box.add_theme_constant_override("separation", 16)
	box.add_child(_clan_box)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(320, 340)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_clan_box.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	var details := VBoxContainer.new()
	details.custom_minimum_size = Vector2(440, 0)
	details.add_theme_constant_override("separation", 8)
	_clan_box.add_child(details)
	_name = UIStyle.label("", 20, UIStyle.ACCENT)
	details.add_child(_name)
	_info = _wrapped(UIStyle.label("", 15, Color(0.75, 0.75, 0.75)))
	details.add_child(_info)
	_favor_slot = VBoxContainer.new()
	details.add_child(_favor_slot)
	_status = _wrapped(UIStyle.label("", 15, UIStyle.CATEGORY_COLORS["warning"]))
	details.add_child(_status)
	_actions = VBoxContainer.new()
	_actions.add_theme_constant_override("separation", 6)
	details.add_child(_actions)
	_clan_grid = _make_grid()
	details.add_child(_clan_grid)

	_close_button = UIStyle.button("Close", close)
	box.add_child(_close_button)
	EventBus.player_changed.connect(_on_player_changed_rebuild)


func _make_grid() -> GridContainer:
	var g := GridContainer.new()
	g.name = "RelationGrid"
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 2)
	return g


## Fills `grid` with the clan relation grid (NpcClans.relation_grid): a header
## row of short names, then one row per clan with a coloured standing word.
func _fill_grid(grid: GridContainer, clan: ClanData) -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	var g := NpcClans.relation_grid(GameState.npc_clans, GameState.data, clan)
	var labels: Array = g["labels"]
	grid.columns = labels.size() + 1
	grid.add_child(UIStyle.label("", 13))
	for i in labels.size():
		grid.add_child(_grid_cell(labels[i], Color(0.75, 0.75, 0.75), i == 0 and clan != null))
	for r in labels.size():
		grid.add_child(_grid_cell(labels[r], Color(0.75, 0.75, 0.75), r == 0 and clan != null))
		for cell: Dictionary in g["cells"][r]:
			if cell.is_empty():
				grid.add_child(UIStyle.label("", 13))
			else:
				grid.add_child(_grid_cell(String(cell["text"]), standing_color(int(cell["value"]), String(cell["text"]) == "Allied"), false))


func _grid_cell(text: String, color: Color, highlight: bool) -> Label:
	var l := UIStyle.label(text, 13, UIStyle.ACCENT if highlight else color)
	l.custom_minimum_size = Vector2(58, 0)
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return l


## Colour of a standing word: allied/honored teal, friendly gold, neutral
## grey-white, wary orange, hostile red.
static func standing_color(value: int, allied: bool) -> Color:
	if allied or value >= 50:
		return UIStyle.CATEGORY_COLORS["almanac"]
	if value >= 15:
		return UIStyle.CATEGORY_COLORS["progress"]
	if value >= -9:
		return UIStyle.CATEGORY_COLORS["info"]
	if value >= -59:
		return UIStyle.CATEGORY_COLORS["warning"]
	return UIStyle.CATEGORY_COLORS["danger"]


func _wrapped(l: Label) -> Label:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func open() -> void:
	_selected = ""
	_rebuild()
	visible = true
	_focus_default.call_deferred()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## "Requires Foundation Establishment and 500 spirit stones; takes 1 month."
static func founding_text(data: GameData) -> String:
	var r := Clans.rules(data)
	var realm: RealmDef = data.realms[maxi(data.realm_index_of(String(r.get("min_realm", "mortal"))), 0)]
	return "Raise a clan under your surname and become its head. Your living spouses and descendants join it.\nRequires the %s realm and %d spirit stones; takes %s." % [
		realm.name, int(r.get("found_cost", 0)), Calendar.format_duration(int(r.get("found_days", 0)))]


func _fill_checklist(rows: Array[Dictionary]) -> void:
	for child in _check_box.get_children():
		_check_box.remove_child(child)
		child.queue_free()
	for row in rows:
		var ok := bool(row["ok"])
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 10)
		var mark := UIStyle.check_mark(ok)
		mark.name = "Mark"
		line.add_child(mark)
		line.add_child(UIStyle.label(String(row["text"]), 16))
		_check_box.add_child(line)


## One focusable card per NPC clan: name, region, leader, members, attitude badge.
func _fill_cards() -> void:
	for child in _cards.get_children():
		_cards.remove_child(child)
		child.queue_free()
	var data := GameState.data
	var ids: Array = GameState.npc_clans.keys()
	ids.sort()
	var first := ""
	var descendants := Children.descendants(GameState.player, GameState.npcs)
	for id: String in ids:
		var clan: ClanData = GameState.npc_clans[id]
		var region := Exploration.region_name(data, String(data.npc_clans.get(id, {}).get("region", "")))
		var head: CharacterData = GameState.npcs.get(clan.head)
		var extinct := NpcClans.is_extinct(clan)
		var value := NpcClans.relation(GameState.npc_clans, data, id, NpcClans.PLAYER)
		var standing := "Allied" if clan.allies.has(NpcClans.PLAYER) else NpcClans.standing_name(data, value)
		var text := "%s  (%s)  -  line ended" % [clan.name, region]
		if not extinct:
			text = "%s (%s) - %s, %d" % [clan.name, region, head.name if head != null else "?", clan.members.size()]
		var b := UIStyle.button(text, _pick_card.bind(id))
		b.name = "card_" + id
		UIStyle.style_list_row(b)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_entered.connect(_pick_card.bind(id))
		if not extinct:
			var badge := UIStyle.label(standing, 14, standing_color(value, standing == "Allied"))
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			badge.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
			badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			badge.offset_right = -8
			b.add_child(badge)
		_cards.add_child(b)
		var note := ally_note_line(GameState.npc_clans, GameState.npcs, GameState.world_flags, id, descendants, GameState.player)
		if note != "":
			var nl := _wrapped(UIStyle.label(note, 14, Color(0.7, 0.7, 0.7)))
			nl.name = "note_" + id
			_cards.add_child(nl)
		if first == "":
			first = id
	if not ids.has(_found_card):
		_found_card = first
	_show_card()


func _pick_card(id: String) -> void:
	_found_card = id
	_show_card()


func _show_card() -> void:
	var clan: ClanData = GameState.npc_clans.get(_found_card)
	if clan == null:
		_card_detail.text = ""
		return
	var data := GameState.data
	var text := NpcClans.standing_text(GameState.npc_clans, data, _found_card) + "."
	var rel := NpcClans.relations_text(GameState.npc_clans, data, _found_card)
	if rel != "":
		text += "\n\n%s: %s." % [NpcClans.short_name(clan.name), rel]
	_card_detail.text = text


## Member ids of `clan`, the head first, then by rank (highest first) and name.
static func sorted_members(clan: ClanData, people: Dictionary, data: GameData) -> Array[String]:
	var order := Clans.ranks(data)
	var out: Array[String] = []
	for member_id in clan.members:
		out.append(String(member_id))
	out.sort_custom(func(a: String, b: String) -> bool:
		var ra := order.find(String(clan.members[a]))
		var rb := order.find(String(clan.members[b]))
		if ra != rb:
			return ra < rb
		return _person_name(a, people).naturalnocasecmp_to(_person_name(b, people)) < 0)
	return out


## Living people in `region_id` who are not yet members of `clan`.
static func recruit_candidates(clan: ClanData, people: Dictionary, data: GameData, region_id: String) -> Array[CharacterData]:
	var out: Array[CharacterData] = []
	for c in Npcs.in_region(people, data, region_id):
		if not clan.members.has(c.id):
			out.append(c)
	out.sort_custom(func(a: CharacterData, b: CharacterData) -> bool: return a.name.naturalnocasecmp_to(b.name) < 0)
	return out


## "Spirit Field  2/3" (or "not built").
static func building_label(clan: ClanData, data: GameData, building_id: String) -> String:
	var lvl := ClanEstate.level(clan, building_id)
	var text := ClanEstate.building_name(data, building_id)
	text += "  %d/%d" % [lvl, ClanEstate.max_level(data, building_id)] if lvl > 0 else "  (not built)"
	if String(clan.construction.get("building", "")) == building_id:
		text += "  [building]"
	return text


## "Builders: Spirit Field level 2, 40 days left" or "No construction under way."
static func construction_text(clan: ClanData, data: GameData) -> String:
	if clan.construction.is_empty():
		return "No construction under way."
	return "Builders: %s level %d, %s left" % [ClanEstate.building_name(data, String(clan.construction.get("building", ""))), int(clan.construction.get("level", 1)), Calendar.format_duration(maxi(0, int(clan.construction.get("days_left", 0))))]


## Detail lines for a building: description, current effects and the next level.
static func building_lines(clan: ClanData, data: GameData, building_id: String) -> PackedStringArray:
	var lines: PackedStringArray = [String(data.clan_buildings.get(building_id, {}).get("description", ""))]
	var lvl := ClanEstate.level(clan, building_id)
	if lvl > 0:
		lines.append("Level %d: %s" % [lvl, ", ".join(ClanEstate.describe_effects(data, building_id, lvl))])
	var next := ClanEstate.level_def(data, building_id, lvl + 1)
	if next.is_empty():
		lines.append("Fully built.")
	else:
		lines.append("Level %d: %s" % [lvl + 1, ", ".join(ClanEstate.describe_effects(data, building_id, lvl + 1))])
		var cost := "%d spirit stones, %s" % [int(next.get("cost", 0)), Calendar.format_duration(int(next.get("build_days", 0)))]
		if next.has("min_realm"):
			cost += ", head of %s" % data.realms[data.realm_index_of(String(next["min_realm"]))].name
		lines.append("Costs %s." % cost)
	return lines


static func _person_name(id: String, people: Dictionary) -> String:
	var c: CharacterData = people.get(id)
	return c.name if c != null else id


func _person(id: String) -> CharacterData:
	return GameState.player if id == GameState.player.id else GameState.npcs.get(id)


## WU-817: the dim line for one allied clan ("" when `id` is not an allied, living clan or has nothing to say).
static func ally_note_line(clans: Dictionary, npcs: Dictionary, flags: Dictionary, id: String, descendants: Array[String], player: CharacterData = null) -> String:
	var c: ClanData = clans.get(id)
	if c == null or not c.allies.has(NpcClans.PLAYER) or NpcClans.is_extinct(c):
		return ""
	var parts: PackedStringArray = []
	var bond := NpcClans.marriage_bond_line(clans, npcs, id, descendants, player)
	if bond != "":
		parts.append(bond)
	var gift := NpcClans.gift_line(flags, id)
	if gift != "":
		parts.append(gift)
	if parts.is_empty():
		return ""
	return "%s: %s." % [c.name, ". ".join(parts)]


## WU-815: one dim block of lines for the NPC clans allied with the player: the marriage that binds them and the last gift.
static func ally_note_lines(clans: Dictionary, npcs: Dictionary, flags: Dictionary, descendants: Array[String], player: CharacterData = null) -> PackedStringArray:
	var out: PackedStringArray = []
	var ids: Array = clans.keys()
	ids.sort()
	for id: String in ids:
		var c: ClanData = clans[id]
		if not c.allies.has(NpcClans.PLAYER) or NpcClans.is_extinct(c):
			continue
		var line := ally_note_line(clans, npcs, flags, id, descendants, player)
		if line != "":
			out.append(line)
	return out


func _rebuild() -> void:
	var p := GameState.player
	var data := GameState.data
	var clan: ClanData = GameState.clan
	# WU-817: with no clan the lines sit under each clan's card; only the "no clan" note stays on top.
	var notes: PackedStringArray = []
	if clan == null:
		if not ally_note_lines(GameState.npc_clans, GameState.npcs, GameState.world_flags, Children.descendants(p, GameState.npcs), p).is_empty():
			notes.append("You have founded no clan.")
	else:
		notes = ally_note_lines(GameState.npc_clans, GameState.npcs, GameState.world_flags, Children.descendants(p, GameState.npcs), p)
	_ally_note.text = "\n".join(notes)
	_ally_note.visible = not notes.is_empty()
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_found_box.visible = clan == null
	_clan_box.visible = clan != null
	_deposit_box.visible = clan != null
	if clan == null:
		_title.text = "Found a Clan"
		_summary.text = ""
		_summary.visible = false
		_found_info.text = founding_text(data)
		_fill_checklist(Clans.found_requirement_rows(p, data))
		_fill_cards()
		var reason := Clans.check_found(p, clan, data)
		_found_status.text = reason
		_found_status.visible = false  # the checklist carries it
		_found_button.text = "Found the %s" % Clans.clan_name(p, data)
		_found_button.disabled = reason != ""
		_found_button.tooltip_text = reason  # WU-788
		return
	_title.text = clan.name
	_summary.visible = true
	_summary.text = "Founded %s   |   %d members   |   Treasury: %d spirit stones   (you carry %d)" % [
		Calendar.format_date(clan.founded_day), clan.members.size(), clan.treasury, p.item_count("spirit_stone")]
	var seat := Clans.seat_name(clan, data)
	_summary.text += "\nSeat: %s" % (seat if seat != "" else "none (claim an abode to give the clan a seat)")
	var people_all := GameState.npcs.duplicate()
	people_all[p.id] = p
	var heir_id := Clans.heir(clan, p, people_all, data)
	_summary.text += "   |   %s: %s" % [Clans.heir_title(data), _person_name(heir_id, people_all) if heir_id != "" else "none yet"]
	_summary.text += "\n" + construction_text(clan, data)
	for b: Button in _deposit_box.get_children():
		b.disabled = p.item_count("spirit_stone") < int(String(b.name).trim_prefix("Deposit"))

	var keys: Array[String] = []
	_list.add_child(UIStyle.label("Members", 16, Color(0.75, 0.75, 0.75)))
	var people := GameState.npcs.duplicate()
	people[p.id] = p
	for member_id in sorted_members(clan, people, data):
		var member := _person(member_id)
		var label := "%s  -  %s" % [_person_name(member_id, people), Clans.rank_name(data, String(clan.members[member_id]), member.gender if member != null else "")]
		if member_id == heir_id:
			label += "  (%s)" % Clans.heir_title(data, member.gender if member != null else "")
		keys.append("m:" + member_id)
		_list.add_child(_entry(label, "m:" + member_id, false))
	var candidates := recruit_candidates(clan, GameState.npcs, data, GameState.current_region)
	_list.add_child(UIStyle.label("Recruit in %s" % Exploration.region_name(data, GameState.current_region), 16, Color(0.75, 0.75, 0.75)))
	if candidates.is_empty():
		_list.add_child(UIStyle.label("No one here to recruit.", 15, Color(0.6, 0.6, 0.6)))
	for c in candidates:
		var reason := Clans.check_recruit(p, clan, c, int(GameState.npc_favor.get(c.id, 0)), data)
		keys.append("r:" + c.id)
		_list.add_child(_entry(c.name, "r:" + c.id, reason != ""))
	_list.add_child(UIStyle.label("Clans of the realm", 16, Color(0.75, 0.75, 0.75)))
	var realm_lines := NpcClans.summary_lines(GameState.npc_clans, GameState.npcs, data)
	_fill_grid(_clan_grid, clan)
	for line in realm_lines:
		var l := _wrapped(UIStyle.label(line, 14, Color(0.7, 0.7, 0.7)))
		l.custom_minimum_size = Vector2(300, 0)
		_list.add_child(l)
	_list.add_child(UIStyle.label("Estate", 16, Color(0.75, 0.75, 0.75)))
	for building_id in ClanEstate.building_ids(data):
		keys.append("b:" + building_id)
		_list.add_child(_entry(building_label(clan, data, building_id), "b:" + building_id, ClanEstate.check_build(p, clan, building_id, data) != ""))
	if not keys.has(_selected):
		_selected = keys[0] if not keys.is_empty() else ""
	for b in _list.get_children():
		if b is Button:
			b.set_pressed_no_signal(b.name == _key_name(_selected))
	_show_details()


## Node names cannot contain ':', so list buttons use "m_<id>" / "r_<id>".
static func _key_name(key: String) -> String:
	return key.replace(":", "_")


func _entry(label: String, key: String, dim: bool) -> Button:
	var b := UIStyle.button(label, _select.bind(key))
	b.name = _key_name(key)
	UIStyle.style_list_row(b)  # GFX-372
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.toggle_mode = true
	b.focus_entered.connect(_select.bind(key))
	if dim:
		b.modulate = Color(1, 1, 1, 0.6)
	return b


func _select(key: String) -> void:
	if key == _selected:
		return
	_selected = key
	for b in _list.get_children():
		if b is Button:
			b.set_pressed_no_signal(b.name == _key_name(key))
	_show_details()


func _show_details() -> void:
	var p := GameState.player
	var data := GameState.data
	var clan: ClanData = GameState.clan
	for child in _actions.get_children():
		_actions.remove_child(child)
		child.queue_free()
	for child in _favor_slot.get_children():
		_favor_slot.remove_child(child)
		child.queue_free()
	var id := _selected.substr(2)
	if _selected.begins_with("b:") and clan != null:
		_show_building(id)
		return
	var person := _person(id) if _selected != "" else null
	for c in [_name, _info, _status]:
		c.visible = person != null
	if person == null or clan == null:
		return
	_name.text = person.name
	var lines: PackedStringArray = []
	if person == p:
		lines.append("You, %s" % Cultivation.realm_label(p, data))
	else:
		lines.append(Npcs.describe(person, data))
		_favor_slot.add_child(HudIcons.favor_row(int(GameState.npc_favor.get(id, 0)), GameState.friendship_hearts(id), GameState.friendship_tier_count()))
	_status.text = ""
	if _selected.begins_with("m:"):
		lines.insert(0, "Rank: %s" % Clans.rank_name(data, String(clan.members[id]), person.gender))
		_info.text = "\n".join(lines)
		if id == clan.head:
			_status.text = "The head of the clan."
			return
		var reasons: PackedStringArray = []
		var people := GameState.npcs.duplicate()
		people[p.id] = p
		if Clans.descendants(p, people).has(id):
			var heir_reason := Clans.check_designate(p, clan, person, people)
			var heir_button := UIStyle.button("Name as %s" % Clans.heir_title(data, person.gender), _designate.bind(id))
			heir_button.name = "NameHeir"
			heir_button.disabled = heir_reason != ""
			_actions.add_child(heir_button)
			if heir_reason != "":
				reasons.append(heir_reason)
		for rank_id in Clans.ranks(data):
			if rank_id == Clans.head_rank(data) or rank_id == String(clan.members[id]):
				continue
			var reason := Clans.check_promote(clan, person, rank_id, data)
			var b := UIStyle.button("Make %s" % Clans.rank_name(data, rank_id, person.gender), _set_rank.bind(id, rank_id))
			b.disabled = reason != ""
			_actions.add_child(b)
			if reason != "":
				reasons.append(reason)
		_status.text = "\n".join(reasons)
	else:
		_info.text = "\n".join(lines)
		var reason := Clans.check_recruit(p, clan, person, int(GameState.npc_favor.get(id, 0)), data)
		_status.text = reason
		var b := UIStyle.button("Recruit as retainer (%d stones)" % int(Clans.rules(data).get("recruit_cost", 0)), _recruit.bind(id))
		b.name = "Recruit"
		b.disabled = reason != ""
		_actions.add_child(b)
	_status.visible = _status.text != ""


func _show_building(building_id: String) -> void:
	var p := GameState.player
	var data := GameState.data
	var clan: ClanData = GameState.clan
	for c in [_name, _info, _status]:
		c.visible = true
	_name.text = ClanEstate.building_name(data, building_id)
	_info.text = "\n".join(building_lines(clan, data, building_id))
	var reason := ClanEstate.check_build(p, clan, building_id, data)
	_status.text = reason
	_status.visible = reason != ""
	if ClanEstate.level(clan, building_id) < ClanEstate.max_level(data, building_id):
		var b := UIStyle.button("Build" if ClanEstate.level(clan, building_id) == 0 else "Upgrade", _build.bind(building_id))
		b.name = "Build"
		b.disabled = reason != ""
		_actions.add_child(b)


func _build(building_id: String) -> void:
	GameState.build_clan_building(building_id)
	_focus_default.call_deferred()


func _designate(person_id: String) -> void:
	GameState.designate_heir(person_id)
	_focus_default.call_deferred()


func _found() -> void:
	GameState.found_clan()
	_focus_default.call_deferred()


func _deposit(amount: int) -> void:
	GameState.deposit_to_clan(amount)
	_focus_default.call_deferred()


func _set_rank(member_id: String, rank_id: String) -> void:
	GameState.set_clan_rank(member_id, rank_id)
	_focus_default.call_deferred()


func _recruit(npc_id: String) -> void:
	GameState.recruit_to_clan(npc_id)
	_focus_default.call_deferred()


func _focus_default() -> void:
	if not visible:
		return
	if GameState.clan == null:
		if not _found_button.disabled:
			_found_button.grab_focus()
		else:
			var card := _cards.get_node_or_null(NodePath("card_" + _found_card)) as Button
			if card != null:
				card.grab_focus()
			else:
				_close_button.grab_focus()
		return
	var b := _list.get_node_or_null(NodePath(_key_name(_selected))) as Button
	if b != null:
		b.grab_focus()
	else:
		_close_button.grab_focus()


func _on_player_changed_rebuild() -> void:
	if visible:
		_rebuild()
