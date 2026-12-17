class_name Calendar
extends RefCounted
## Fixed in-game calendar: 30-day months, 12-month years. Time is stored as a
## single integer count of days since the game began.

const DAYS_PER_MONTH := 30
const MONTHS_PER_YEAR := 12
const DAYS_PER_YEAR := DAYS_PER_MONTH * MONTHS_PER_YEAR
const DAYS_PER_WEEK := 7
## CAL-005: the seven luminaries; index = total_days % 7 (the same index Wildlife.great_day uses).
const WEEKDAY_NAMES: Array[String] = ["Sunday", "Moonday", "Fireday", "Waterday", "Woodday", "Metalday", "Earthday"]


@warning_ignore("integer_division")
static func year_of(total_days: int) -> int:
	return total_days / DAYS_PER_YEAR + 1


@warning_ignore("integer_division")
static func month_of(total_days: int) -> int:
	return (total_days % DAYS_PER_YEAR) / DAYS_PER_MONTH + 1


static func day_of(total_days: int) -> int:
	return total_days % DAYS_PER_MONTH + 1


static func weekday_of(total_days: int) -> int:
	return posmod(total_days, DAYS_PER_WEEK)


static func weekday_name(total_days: int) -> String:
	return WEEKDAY_NAMES[weekday_of(total_days)]


static func weekday_label(index: int) -> String:
	return WEEKDAY_NAMES[posmod(index, DAYS_PER_WEEK)]


## Days from `from_day` until the next `weekday` (0 when today is that weekday).
static func days_until_weekday(from_day: int, weekday: int) -> int:
	return posmod(weekday - weekday_of(from_day), DAYS_PER_WEEK)


static func season_of(total_days: int) -> String:
	var month := month_of(total_days)
	if month <= 3:
		return "Spring"
	if month <= 6:
		return "Summer"
	if month <= 9:
		return "Autumn"
	return "Winter"


## Days remaining after today before the season changes (0 on its last day).
static func days_left_in_season(total_days: int) -> int:
	var month_in_season := (month_of(total_days) - 1) % 3
	return (2 - month_in_season) * DAYS_PER_MONTH + (DAYS_PER_MONTH - day_of(total_days))


## Subtle world tint multiplier for a season (close to white).
static func season_tint(season: String) -> Color:
	match season:
		"Spring":
			return Color(1.0, 1.0, 0.98)
		"Summer":
			return Color(1.0, 0.98, 0.92)
		"Autumn":
			return Color(1.0, 0.93, 0.85)
		"Winter":
			return Color(0.99, 0.995, 1.0)
	return Color.WHITE


static func format_date(total_days: int) -> String:
	return "Year %d, Month %d, Day %d" % [year_of(total_days), month_of(total_days), day_of(total_days)]


## "Year 1, Month 1, Day 2, Moonday" (WU-440: the HUD date line).
static func format_date_weekday(total_days: int) -> String:
	return "%s, %s" % [format_date(total_days), weekday_name(total_days)]


## Three-letter weekday ("Sun", "Moo", "Fir"...), used on calendar cells.
static func weekday_short(total_days: int) -> String:
	return weekday_name(total_days).substr(0, 3)


## Human-readable duration, e.g. "1 year and 2 months" or "5 days".
@warning_ignore("integer_division")
static func format_duration(days: int) -> String:
	var years := days / DAYS_PER_YEAR
	var months := (days % DAYS_PER_YEAR) / DAYS_PER_MONTH
	var rem_days := days % DAYS_PER_MONTH
	var parts: PackedStringArray = []
	if years > 0:
		parts.append("%d year%s" % [years, "" if years == 1 else "s"])
	if months > 0:
		parts.append("%d month%s" % [months, "" if months == 1 else "s"])
	if rem_days > 0 or parts.is_empty():
		parts.append("%d day%s" % [rem_days, "" if rem_days == 1 else "s"])
	if parts.size() < 2:
		return parts[0]
	return "%s and %s" % [", ".join(parts.slice(0, parts.size() - 1)), parts[parts.size() - 1]]


## Rough duration for long waits: exact under 60 days, "N months" under 2 years, else "N years" (SIM-184).
static func format_duration_rough(days: int) -> String:
	if days < 60:
		return Text.count_of(days, "day")
	if days < 2 * DAYS_PER_YEAR:
		return Text.count_of(roundi(days / float(DAYS_PER_MONTH)), "month")
	return Text.count_of(roundi(days / float(DAYS_PER_YEAR)), "year")


## Older name of format_duration_rough, kept for its many callers.
static func format_rough(days: int) -> String:
	return format_duration_rough(days)
