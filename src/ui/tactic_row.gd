class_name TacticRow
extends RefCounted
## WU-865: the cycling 'Tactic: Press · 72 in 100 ◂▸' row shared by the encounter window and the trial card.
## Accept or left/right calls `on_cycle`, which should step GameState's tactic (see `cycle()`) and refresh the caller.

const ROW_NAME := "TacticRow"


## The row's text for a foe (empty foe: use `chance`). Pure.
static func label_for(chance: float, foe: Dictionary = {}) -> String:
	if not foe.is_empty():
		return Combat.tactic_row_label(GameState.player, GameState.data, foe) + " ◂▸"
	var t: Dictionary = GameState.data.combat_tactics.get(GameState.player.combat_tactic, {})
	return "Tactic: %s \u00b7 %d in 100 ◂▸" % [String(t.get("name", GameState.player.combat_tactic)), roundi(chance * 100.0)]


static func build(chance: float, foe: Dictionary, on_cycle: Callable) -> Button:
	var t: Dictionary = GameState.data.combat_tactics.get(GameState.player.combat_tactic, {})
	var b := UIStyle.button(label_for(chance, foe), on_cycle)
	b.name = ROW_NAME
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.tooltip_text = String(t.get("blurb", ""))
	b.gui_input.connect(func(ev: InputEvent) -> void:
		if ev.is_action_pressed("ui_left") or ev.is_action_pressed("ui_right"):
			b.accept_event()
			on_cycle.call())
	return b


## Steps the player's standing tactic to the next one.
static func cycle() -> void:
	GameState.set_combat_tactic(Combat.next_tactic(GameState.data, GameState.player.combat_tactic))
