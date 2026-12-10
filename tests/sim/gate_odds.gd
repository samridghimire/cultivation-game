class_name GateOdds
extends RefCounted
## SECT-069: the promotion-trial odds on the day both rank gates (contribution and realm) are first met, and after 1, 2 and 3 lost tries.
## Used by sect_year.gd --ladder-report from the clock's day signal, so a seed promoted before the month end is still logged.

## {} when the gates are not both met or the rank has no trial. Else {"rank", "odds", "after": [1, 2, 3 losses], "realm", "losses"} (odds in percent).
## `c.sect["trial_losses"]` is restored before returning.
static func probe(c: CharacterData, data: GameData) -> Dictionary:
	if c == null or not Sects.rank_gates_met(c, data):
		return {}
	var foe := Sects.trial_foe(c, data)
	if foe.is_empty():
		return {}
	var real_losses := int(c.sect.get("trial_losses", 0))
	var after: Array[int] = []
	for n in range(1, 4):
		c.sect["trial_losses"] = n
		after.append(roundi(Combat.win_chance(c, data, Sects.trial_foe(c, data)) * 100.0))
	c.sect["trial_losses"] = real_losses
	return {"rank": Sects.next_rank(c, data), "odds": roundi(Combat.win_chance(c, data, foe) * 100.0), "after": after,
		"realm": "%s s%d" % [data.realms[c.realm_index].name, c.stage], "losses": real_losses}
