class_name HudIcons
extends RefCounted
## Code-drawn pixel icons for the HUD status card (GFX-031): soul lamps, season and weather glyphs.
## Textures are drawn once from small row maps and cached; unknown names return null.

const LAMP_SIZE := Vector2i(10, 12)
const GLYPH_SIZE := 12
const OUTLINE := Color("1c1612")

## Row maps: 'o' outline, 'a' main colour, 'b' highlight, 'c' second colour, '.' empty.
const LAMP_LIT := ["....b.....", "...bcb....", "..bbcbb...", "..bbcbb...", "...bbb....", "....o.....", ".oooooooo.", "oaaaaaaaao", "oaaaaaaao.", ".oaaaaao..", "..oooooo..", ".........."]
const LAMP_OUT := ["..........", "..........", "..........", "..........", "..........", "....o.....", ".oooooooo.", "oaaaaaaaao", "oaaaaaaao.", ".oaaaaao..", "..oooooo..", ".........."]

const SEASONS := {
	"Spring": {"colors": {"a": Color("f2a7c3"), "b": Color("fde1ec"), "c": Color("e8c76a")}, "rows": ["............", "....oo.oo...", "...oaaoaao..", "...oabcbao..", "....oacao...", "..oo.ooo.oo.", ".oaaoaaaoaao", ".oabcbacbao.", "..oaaoooaao.", "...oo.oo.oo.", "............", "............"]},
	"Summer": {"colors": {"a": Color("f0c33c"), "b": Color("fff1a8"), "c": Color("f0c33c")}, "rows": ["............", ".....c......", "..c..c..c...", "...oooo.....", "..oabbao....", "cc.oabaoc.cc", "..oaaaao....", "...oooo.....", "..c..c..c...", ".....c......", "............", "............"]},
	"Autumn": {"colors": {"a": Color("d9702f"), "b": Color("f0a050"), "c": Color("8a4a22")}, "rows": ["............", ".....oo.....", "....oaao....", "...oabbao...", "..oabaaaao..", ".oaabaaaaao.", ".oaaabaaaao.", "..oaaabaao..", "...ooaboo...", ".....oco....", ".....c......", "............"]},
	"Winter": {"colors": {"a": Color("cfe8f5"), "b": Color("ffffff"), "c": Color("8fb8d6")}, "rows": ["............", ".....cc.....", "..c..cc..c..", "...c.cc.c...", "....cbbc....", "cccccbbccccc", "cccccbbccccc", "....cbbc....", "...c.cc.c...", "..c..cc..c..", ".....cc.....", "............"]},
}

const WEATHER := {
	"clear": {"colors": {"a": Color("f0c33c"), "b": Color("fff1a8"), "c": Color("f0c33c")}, "rows": ["............", ".....c......", "..c..c..c...", "...oooo.....", "..oabbao....", "cc.oabaoc.cc", "..oaaaao....", "...oooo.....", "..c..c..c...", ".....c......", "............", "............"]},
	"cloudy": {"colors": {"a": Color("c4cbd6"), "b": Color("eef1f6"), "c": Color("8a93a3")}, "rows": ["............", "............", "....ooo.....", "...obbbo.oo.", "..oabaaooaao", ".oabaaaaaabo", ".oaaaaaaaaao", ".oaaaaaaaaco", "..ooooooooo.", "............", "............", "............"]},
	"rain": {"colors": {"a": Color("a4acb9"), "b": Color("d8dde6"), "c": Color("4f9de0")}, "rows": ["............", "....ooo.....", "...obbbo.oo.", "..oabaaooaao", ".oabaaaaaabo", ".oaaaaaaaaao", "..ooooooooo.", "..c..c..c...", "...c..c..c..", "..c..c..c...", "............", "............"]},
	"snow": {"colors": {"a": Color("a4acb9"), "b": Color("d8dde6"), "c": Color("ffffff")}, "rows": ["............", "....ooo.....", "...obbbo.oo.", "..oabaaooaao", ".oabaaaaaabo", ".oaaaaaaaaao", "..ooooooooo.", "..c..c..c...", "....c..c....", "..c..c..c...", "............", "............"]},
	"fog": {"colors": {"a": Color("b9c0cb"), "b": Color("b9c0cb"), "c": Color("b9c0cb")}, "rows": ["............", "............", ".aaaaaaaa...", "............", "...aaaaaaaa.", "............", ".aaaaaaaaa..", "............", "..aaaaaaa...", "............", "............", "............"]},
	"storm": {"colors": {"a": Color("6c7486"), "b": Color("98a0b2"), "c": Color("f4d03f")}, "rows": ["............", "....ooo.....", "...obbbo.oo.", "..oabaaooaao", ".oabaaaaaabo", ".oaaaaaaaaao", "..ooooooooo.", ".....cc.....", "....cc......", "...cccc.....", ".....c......", "....c......."]},
}

## Farming tool glyphs for field menu entries (WU-413).
const TOOLS := {
	"watering_can": {"colors": {"a": Color("6fa8d6"), "b": Color("b9dcf2")}, "rows": ["............", "....oooo....", "...o....o...", "oo.oaaaao...", "oboaabaaao..", "oaaaabaaao..", ".oaaaaaaao..", "..oaaaaao...", "...ooooo....", "............", "............", "............"]},
	"hoe": {"colors": {"a": Color("b8c0cc"), "c": Color("a9743c")}, "rows": ["............", "...oooooo...", "..oaaaaaao..", "..oaaaaaao..", "..ooocooo...", "....occo....", "....occo....", "....occo....", "....occo....", "....occo....", "....oooo....", "............"]},
}

## Price trend arrows for the shop (WU-415): "up" is dear (warm red), "down" is cheap (green).
const TRENDS := {
	"up": {"colors": {"a": Color("e0553c")}, "rows": ["............", ".....oo.....", "....oaao....", "...oaaaao...", "..oaaaaaao..", ".oaaaaaaaao.", ".ooooaaoooo.", "....oaao....", "....oaao....", "....oaao....", ".....oo.....", "............"]},
	"down": {"colors": {"a": Color("4fae5c")}, "rows": ["............", ".....oo.....", "....oaao....", "....oaao....", "....oaao....", ".ooooaaoooo.", ".oaaaaaaaao.", "..oaaaaaao..", "...oaaaao...", "....oaao....", ".....oo.....", "............"]},
}

## Calendar kind glyphs (WU-419): market stall, birthday cake, festival lantern, snowflake and leaf for season starts.
const CALENDAR := {
	"market": {"colors": {"a": Color("d9534f"), "b": Color("f4e9d0"), "c": Color("a9743c")}, "rows": ["............", "............", ".oooooooooo.", "oabababababo", "oabababababo", ".oooooooooo.", "..oc....co..", "..oc....co..", "..occcccco..", "..oc....co..", "............", "............"]},
	"birthday": {"colors": {"a": Color("f2a7c3"), "b": Color("fff1a8"), "c": Color("f6c44a")}, "rows": ["............", ".....c......", ".....c......", "....obo.....", "..oooooooo..", ".oabababaao.", ".oaaaaaaaao.", ".oooooooooo.", ".obbbbbbbbo.", ".oooooooooo.", "............", "............"]},
	"festival": {"colors": {"a": Color("d9302f"), "b": Color("f6c44a"), "c": Color("8a4a22")}, "rows": ["............", ".....cc.....", ".....cc.....", "....oooo....", "...oaabao...", "..oaabbaao..", "..oaabbaao..", "..oaabbaao..", "...oaabao...", "....oooo....", ".....bb.....", "............"]},
}

## WU-422 kinds: crop sprout, rent coin, request letter, secret realm gate, world event star.
const CALENDAR_MORE := {
	"field": {"colors": {"a": Color("5fbf5a"), "b": Color("a8e08a"), "c": Color("8a5a2c")}, "rows": ["............", "............", "..oo....oo..", ".oabo..obao.", ".oaabooabao.", "..oaabbaao..", "...ooabo....", ".....ac.....", ".....ac.....", "..occcccco..", "............", "............"]},
	"rent": {"colors": {"a": Color("e8c76a"), "b": Color("fff1a8"), "c": Color("b8943a")}, "rows": ["............", "....oooo....", "..ooabbaoo..", ".oabaaaacao.", ".oaaooooaao.", ".oaaoccoaao.", ".oaaooooaao.", ".oacaaaaaao.", "..ooaaaaoo..", "....oooo....", "............", "............"]},
	"request": {"colors": {"a": Color("f4e9d0"), "b": Color("d9534f"), "c": Color("b8a98a")}, "rows": ["............", "............", ".oooooooooo.", ".oaaaaaaaao.", ".ocaaaaaaco.", ".oacaaaacao.", ".oaaccccaao.", ".oaaabbaaao.", ".oaaabbaaao.", ".oooooooooo.", "............", "............"]},
	"secret_realm": {"colors": {"a": Color("7a5cd6"), "b": Color("c9b8ff"), "c": Color("3a2a7a")}, "rows": ["............", "....oooo....", "..ooabbaoo..", ".oabaccabao.", ".oabaccabao.", ".oabaccabao.", ".oabaccabao.", ".oabaccabao.", ".oabaccabao.", ".oooooooooo.", "............", "............"]},
	"forage": {"colors": {"a": Color("5fbf5a"), "b": Color("a8e08a"), "c": Color("8a5a2c")}, "rows": ["............", "......oo....", "....ooabo...", "...oabbao...", "..oabaaao...", "..oaaaao.o..", "...oaaoooao.", "....ooabao..", "....oc.oo...", "...oc.......", "..oc........", "............"]},
	"great_beast": {"colors": {"a": Color("f2c94c"), "b": Color("fff1a8"), "c": Color("b8943a")}, "rows": ["............", "o..oo..oo..o", "oo.oaooao.oo", ".oooabbaooo.", "..oaabbaao..", ".oabaaaabao.", ".oaoacccaoao", ".oao.oaao.oa", "..o..oaao..o", "....oaoao...", "....ooooo...", "............"]},
	"hunt": {"colors": {"a": Color("c9873a"), "b": Color("e8b070"), "c": Color("d9d9e0")}, "rows": ["............", ".occ....cco.", "..oab..bao..", "...oabbao...", "....oaao....", ".....oo.....", "....oaao....", "...oabbao...", "..oab..bao..", ".occ....cco.", "............", "............"]},
	"lecture": {"colors": {"a": Color("f4e9d0"), "b": Color("e8c76a"), "c": Color("8a6a3a")}, "rows": ["............", "..oooooooo..", ".oabbbbbbao.", ".oaaaaaaaao.", "..oacccaao..", "..oaaaaaao..", "..oacccaao..", "..oaaaaaao..", ".oaaaaaaaao.", ".oabbbbbbao.", "..oooooooo..", "............"]},
	"duty": {"colors": {"a": Color("8a9a5c"), "b": Color("c4d48a"), "c": Color("8a5a2c")}, "rows": ["............", ".......oo...", "......oabo..", ".....oabo...", "....oabo....", "...oabo.....", "..oabo......", ".occo.......", "occco.......", "occo........", ".oo.........", "............"]},
	"sect_contest": {"colors": {"a": Color("d9534f"), "b": Color("f08a84"), "c": Color("e8c76a")}, "rows": ["............", ".oooooooooo.", ".oabbbbbbao.", ".oabbbbbbao.", ".oaaaccaaao.", ".oaaaccaaao.", ".oaaabbaaao.", "..oaabbaao..", "...oaaaao...", "....oaao....", ".....oo.....", "............"]},
	"event": {"colors": {"a": Color("f0a050"), "b": Color("fff1a8"), "c": Color("d9702f")}, "rows": ["............", ".....oo.....", ".....oo.....", "....oabo....", ".ooooabboooo", ".oaabbbbbaao", "..oaabbbaao.", "...oabbbao..", "..oabaaabao.", "..oao..oaao.", "...o....o...", "............"]},
}

## World map node marks (GFX-051): an open stall's coin, a roaming beast's paw, a forage leaf.
const MARKS := {
	"gift": {"colors": {"a": Color("d9534f"), "b": Color("f08a84"), "c": Color("e8c76a")}, "rows": ["............", "...oo..oo...", "..occo.occo.", "...ocooco...", ".oooooooooo.", ".obbbcabbbo.", ".oaaaccaaao.", ".oaaaccaaao.", ".oaaaccaaao.", ".oaaaccaaao.", ".oooooooooo.", "............"]},
	"coin": {"colors": {"a": Color("e8c76a"), "b": Color("fff1a8"), "c": Color("b8943a")}, "rows": ["............", "....oooo....", "...oabbao...", "..oabccaao..", "..oabcaaao..", "..oabccaao..", "..oaaaaaco..", "...oaaaco...", "....oooo....", "............", "............", "............"]},
	"paw_gold": {"colors": {"a": Color("f2c94c"), "b": Color("fff1a8"), "c": Color("b8943a")}, "rows": ["............", "..oo....oo..", ".oabo..obao.", ".oaao..oaao.", "..oo.oo.oo..", "oo.oabbao.oo", "oa.oaaaao.ao", ".oo.oaaao.oo", "....oacao...", ".....ooo....", "............", "............"]},
	"paw": {"colors": {"a": Color("c9873a"), "b": Color("e8b070"), "c": Color("8a4a22")}, "rows": ["............", "..oo....oo..", ".oabo..obao.", ".oaao..oaao.", "..oo.oo.oo..", "oo.oabbao.oo", "oa.oaaaao.ao", ".oo.oaaao.oo", "....oacao...", ".....ooo....", "............", "............"]},
	"leaf": {"colors": {"a": Color("5fbf5a"), "b": Color("a8e08a"), "c": Color("3a7a3a")}, "rows": ["............", "......ooo...", "....ooabbo..", "...oabaabao.", "..oabaaaaao.", "..oaaaaacao.", "..oaaaacao..", "...oaacco...", "..occoo.....", ".oc.........", "............", "............"]},
	"kind_sect": {"colors": {"a": Color("6fa8e8"), "b": Color("b8d6f8"), "c": Color("3a68a8")}, "rows": ["..o.........", "..ooooooooo.", "..oabbaaaaao", "..oabaaaaao.", "..oaaaccaao.", "..oaaaaaao..", "..oaaoooo...", "..oaao......", "..oo........", "..o.........", "..o.........", "..o........."]},
	"kind_abode": {"colors": {"a": Color("e8c76a"), "b": Color("fff1a8"), "c": Color("a8742a")}, "rows": ["............", ".....oo.....", "....oabo....", "...oabaao...", "..oabaaaaao.", ".oabaaaaaaao", "oooaaaaaaooo", "..oaaooaao..", "..oaaocaao..", "..oaaocaao..", "..oooooooo..", "............"]},
	"kind_family": {"colors": {"a": Color("e6a3c4"), "b": Color("fcd6e6"), "c": Color("b0587f")}, "rows": ["............", "............", ".ooo....ooo.", "oabao..oabao", "oabaaooaaaco", "oaaaaaaaaaco", ".oaaaaaaaco.", "..oaaaaaco..", "...oaaaco...", "....oaco....", ".....oo.....", "............"]},
	"kind_anchor": {"colors": {"a": Color("7fe0d0"), "b": Color("d0fff6"), "c": Color("3a9a8a")}, "rows": ["............", ".....oo.....", "....oabo....", "...oabaao...", "..oabaaaco..", "..oaaaaaco..", "...oaaaco...", "....oaco....", ".....oo.....", "............", "............", "............"]},
	"kind_secret_realm": {"colors": {"a": Color("b58ae8"), "b": Color("e0ccfa"), "c": Color("6a3aa8")}, "rows": ["............", "....oooo....", "...oaabbo...", "..oaaaaaao..", "..oaaoooaao.", "..oaoccoaao.", "..oaoccoaao.", "..oaoccoaao.", "..oaoccoaao.", "..oooooooooo", "............", "............"]},
	"kind_event": {"colors": {"a": Color("e85a4a"), "b": Color("f8c46a"), "c": Color("a02a22")}, "rows": ["............", "......o.....", ".....oao....", "....oabao...", "...oabbao...", "..oabbaaao..", "..oabbaaao..", "..oaabaaco..", "..oaaaaaco..", "...oaaaco...", "....oooo....", "............"]},
	"kind_discovery": {"colors": {"a": Color("f2f0a0"), "b": Color("ffffe0"), "c": Color("c0a83a")}, "rows": ["............", ".....oo.....", ".....oao....", "....oabao...", "ooooobbaoooo", "oaabbbaaaaao", ".ooabaaaaoo.", "...oaaaaco..", "..oaacocaco.", "..oaco.oaco.", "...oo...oo..", "............"]},
	"kind_letter": {"colors": {"a": Color("f0b27a"), "b": Color("fcdcb8"), "c": Color("a8683a")}, "rows": ["............", "............", "..oooooooo..", ".obbbbbbbbo.", ".oabbaabbao.", ".oaaaaaaaao.", ".oaoaaaaoao.", ".oaaoaaoaao.", ".oaaaooaaco.", ".oooooooooo.", "............", "............"]},
	"kind_rival": {"colors": {"a": Color("d9694f"), "b": Color("f8b8a8"), "c": Color("8a2a1a")}, "rows": ["............", "oo........oo", "oao......oao", ".oao....oao.", "..oao..oao..", "...oaooao...", "....oaao....", "....oaao....", "...oaooao...", "..oao..oao..", ".oao....oao.", "oo........oo"]},
	"kind_craft": {"colors": {"a": Color("5fc9b0"), "b": Color("e8f7f2"), "c": Color("2f6f60")}, "rows": ["............", "....oooo....", "....oaao....", ".....oo.....", "....oaao....", "...oabbao...", "..oabbbbao..", "..oabbbbao..", "..oaabbaao..", "...oaaaao...", "....oooo....", "............"]},
	"kind_bounty": {"colors": {"a": Color("e8e0d0"), "b": Color("ffffff"), "c": Color("8a8a88")}, "rows": ["............", "...oooooo...", "..oabbbbao..", "..oabaabao..", "..oaoaaoao..", "..oaaaaaao..", "...oaooao...", "....oaao....", "..oooaaooo..", ".oc.oooo.co.", "..oo....oo..", "............"]},
}

## Friendship heart, 5x5: 'a' fill, 'o' outline, 'b' highlight (WU-418).
const HEART := ["oo.oo", "oaooa", "oaaao", ".oao.", "..o.."]
const HEART_FILL := Color("e0553c")
const HEART_EMPTY := Color("3a2f33")

## WU-458: a small calendar page for reminders on the Today page.
const TODAY_EXTRA := {
	"calendar": {"colors": {"a": Color("f4e9d0"), "b": Color("d9534f"), "c": Color("b8a98a")}, "rows": ["............", ".oooooooooo.", ".obbbbbbbbo.", ".oooooooooo.", ".oaaaaaaaao.", ".oacacacaao.", ".oaaaaaaaao.", ".oacacacaao.", ".oaaaaaaaao.", ".oooooooooo.", "............", "............"]},
	"check": {"colors": {"a": Color("5fbf5a"), "b": Color("a8e08a")}, "rows": ["............", "............", "..........o.", ".........oao", "........oabo", "..o....oabo.", ".oao..oabo..", "..oaooabo...", "...oaabo....", "....oao.....", ".....o......", "............"]},
	"dot": {"colors": {"a": Color("e8c76a"), "b": Color("fff1a8")}, "rows": ["............", "............", "............", "....oooo....", "...oabba....", "...oabaao...", "...oaaaao...", "....oooo....", "............", "............", "............", "............"]},
	"fish": {"colors": {"a": Color("6fa8d6"), "b": Color("b9dcf2"), "c": Color("3a6a9a")}, "rows": ["............", "............", "............", "....oooo..o.", "..ooabbaooco", ".oabaaaaaaco", ".oaoaaaaaaco", "..ooaaaaooco", "...ooooo..o.", "............", "............", "............"]},
}

## WU-471: Next-steps line kinds: goal scroll, fight swords, plain dot (sun and leaf reuse the weather and mark glyphs).
const HINTS := {
	"scroll": {"colors": {"a": Color("f4e9d0"), "b": Color("e8c76a"), "c": Color("8a6a3a")}, "rows": ["............", "..oooooooo..", ".oabbbbbbao.", ".oaaaaaaaao.", "..oacccaao..", "..oaaaaaao..", "..oacccaao..", "..oaaaaaao..", ".oaaaaaaaao.", ".oabbbbbbao.", "..oooooooo..", "............"]},
	"swords": {"colors": {"a": Color("d9d9e0"), "b": Color("f4f4fa"), "c": Color("c9873a")}, "rows": ["............", "oo........oo", "obo......obo", ".obo....obo.", "..obo..obo..", "...obbbbo...", "....obbo....", "...ocooco...", "..occo.occo.", "..oo....oo..", "............", "............"]},
	"plain": {"colors": {"a": Color("9fd3c7"), "b": Color("d8f2ec")}, "rows": ["............", "............", "............", "....oooo....", "...oabbao...", "...oabaao...", "...oaaaao...", "....oooo....", "............", "............", "............", "............"]},
}

static var _cache: Dictionary = {}


## A soul lamp, 10x12: lit has a flame over the bowl, unlit is just the dark bowl.
static func lamp(lit: bool) -> Texture2D:
	var key := "lamp_lit" if lit else "lamp_out"
	if not _cache.has(key):
		var palette := {"o": OUTLINE, "a": Color("3a3a46"), "b": Color("f6c44a"), "c": Color("c9873a")}
		_cache[key] = _draw(LAMP_LIT if lit else LAMP_OUT, palette, LAMP_SIZE)
	return _cache[key]


## A 12x12 season glyph ("Spring", "Summer", "Autumn", "Winter"); null for anything else.
static func season(season_name: String) -> Texture2D:
	return _glyph("season_" + season_name, SEASONS, season_name)


## A 12x12 weather glyph for a Weather.KINDS id; null for anything else.
static func weather(kind: String) -> Texture2D:
	return _glyph("weather_" + kind, WEATHER, kind)


## WU-458: which icon a Today line gets, by keyword: "lantern", "paw", "coin", "fish", "leaf", "calendar",
## "snow" or "dot" (default). Pure.
static func today_icon(line: String) -> String:
	var t := line.to_lower()
	if t.contains("festival") or t.contains("contest"):
		return "lantern"
	if t.contains("great beast") or t.contains("tracks") or t.contains("bait") or t.contains("walks") or t.contains("hunt"):
		return "paw"
	if t.contains("market") or t.contains("wanted") or t.contains("wants"):
		return "coin"
	if t.contains("fish"):
		return "fish"
	if t.contains("herb") or t.contains("forage"):
		return "leaf"
	if t.contains("reminder") or t.contains("marked") or t.contains("today:") or t.contains("tomorrow:"):
		return "calendar"
	if t.contains("winter") or t.contains("snow"):
		return "snow"
	if t.contains("season") or t.contains("spring") or t.contains("summer") or t.contains("autumn"):
		return "leaf"
	return "dot"


## WU-458: the 12x12 texture for a `today_icon` name; null for none.
static func today_glyph(name: String) -> Texture2D:
	match name:
		"lantern":
			return _glyph("cal_festival", CALENDAR, "festival")
		"paw":
			return _glyph("mark_paw", MARKS, "paw")
		"coin":
			return _glyph("mark_coin", MARKS, "coin")
		"leaf":
			return _glyph("mark_leaf", MARKS, "leaf")
		"snow":
			return season("Winter")
		"calendar", "dot", "fish", "check":
			return _glyph("today_" + name, TODAY_EXTRA, name)
	return null


## WU-471: the 12x12 icon for a `Hud.hint_kind` ("goal", "fight", "today", "season", "other").
static func hint_glyph(kind: String) -> Texture2D:
	match kind:
		"goal":
			return _glyph("hint_scroll", HINTS, "scroll")
		"fight":
			return _glyph("hint_swords", HINTS, "swords")
		"today":
			return weather("clear")
		"season":
			return _glyph("mark_leaf", MARKS, "leaf")
	return _glyph("hint_plain", HINTS, "plain")


## CAL-010/WU-513: the glyph for each almanac boost key (data-driven: a new omen's boost key needs a row here).
const OMEN_GLYPHS := {
	"fishing_mult": "fish", "gather_bonus": "leaf", "gift_favor": "gift", "sell_mult": "coin", "practice_mult": "swords",
}


## The 12x12 glyph for an almanac omen; null for a plain day (or an unmapped boost key).
static func omen_glyph(omen: Dictionary) -> Texture2D:
	var kind: String = String(OMEN_GLYPHS.get(Almanac.boost_key(omen), ""))
	match kind:
		"fish":
			return today_glyph("fish")
		"leaf", "coin", "gift":
			return map_mark(kind)
		"swords":
			return hint_glyph("fight")
	return null


## A 12x12 world-map mark glyph ("coin", "paw", "leaf"); null for anything else.
static func map_mark(name: String) -> Texture2D:
	return _glyph("mark_" + name, MARKS, name)


## GFX-461: the 12x12 icon of a WorldMapScreen mark kind (sect, abode, family, ...); null for an unknown kind.
static func mark_kind(kind: String) -> Texture2D:
	var packed := _pack_mark("mark_kind_" + kind)
	if packed != null:
		return packed
	return _glyph("mark_kind_" + kind, MARKS, "kind_" + kind)


## GFX-465: the Ninja Adventure tile for a data/sprites.json key, centred at 1x on a MARK_CANVAS square; null when unmapped.
const MARK_CANVAS := 14


static func _pack_mark(key: String) -> Texture2D:
	var ck := "pack_" + key
	if _cache.has(ck):
		return _cache[ck]
	var tex: Texture2D = Sprites.texture(key)
	var out: Texture2D = null
	if tex != null:
		var src := tex.get_image()
		if src != null and src.get_width() <= MARK_CANVAS and src.get_height() <= MARK_CANVAS:
			src.convert(Image.FORMAT_RGBA8)
			var img := Image.create(MARK_CANVAS, MARK_CANVAS, false, Image.FORMAT_RGBA8)
			img.blit_rect(src, Rect2i(0, 0, src.get_width(), src.get_height()), Vector2i((MARK_CANVAS - src.get_width()) / 2, (MARK_CANVAS - src.get_height()) / 2))
			out = ImageTexture.create_from_image(img)
	if out != null:  # a miss is not cached, so a later sprite-map change still finds the tile
		_cache[ck] = out
	return out


## A 12x12 farming tool glyph ("watering_can", "hoe"); null for anything else.
static func tool_glyph(name: String) -> Texture2D:
	return _glyph("tool_" + name, TOOLS, name)


## A 12x12 price trend arrow: +1 up (dear), -1 down (cheap); null for 0.
static func trend(direction: int) -> Texture2D:
	if direction == 0:
		return null
	return _glyph("trend_" + ("up" if direction > 0 else "down"), TRENDS, "up" if direction > 0 else "down")


## A 12x12 calendar glyph for a VillageCalendar kind; season starts use the season's own glyph (leaf for Autumn,
## snowflake for Winter, flower and sun otherwise, `season_name`). Null when unknown.
static func calendar_kind(kind: String, season_name: String = "") -> Texture2D:
	match kind:
		"market":
			return _glyph("cal_market", CALENDAR, "market")
		"birthday":
			return _glyph("cal_birthday", CALENDAR, "birthday")
		"festival_active", "festival_day", "festival_month":
			return _glyph("cal_festival", CALENDAR, "festival")
		"season":
			return season(season_name)
		"almanac":  # CAL-011: shares the event glyph
			return _glyph("cal_event", CALENDAR_MORE, "event")
		"field", "rent", "request", "secret_realm", "event", "forage", "lecture", "duty", "sect_contest":
			return _glyph("cal_" + kind, CALENDAR_MORE, kind)
		"year_end", "outing":  # WU-671: the sect's yearly days share the contest seal
			return _glyph("cal_" + kind, CALENDAR_MORE, "sect_contest")
		"great_beast", "hunt":  # GFX-078: the hunt has its own crossed-spears glyph
			return _glyph("cal_" + kind, CALENDAR_MORE, kind)
	return null


## WU-422: draws the glyph for a calendar entry kind into `rect` on canvas item `ci` (nearest filter, centred).
static func draw_calendar_kind(ci: CanvasItem, kind: String, rect: Rect2, season_name: String = "") -> void:
	var tex := calendar_kind(kind, season_name)
	if tex == null:
		return
	ci.draw_texture_rect(tex, rect, false)


## WU-847: the heart row plus "Favor: N" text, the same hearts the friend menu shows (`filled` of `count`).
static func favor_row(favor: int, filled: int, count: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "FavorRow"
	row.add_theme_constant_override("separation", 8)
	var tex := TextureRect.new()
	tex.name = "Hearts"
	tex.texture = hearts(count, filled, 3)
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tex.stretch_mode = TextureRect.STRETCH_KEEP
	row.add_child(tex)
	row.add_child(UIStyle.label("Favor: %d" % favor, 15, Color(0.85, 0.75, 0.6)))
	return row


## A row of `count` pixel hearts, the first `filled` red and the rest dark (WU-418); each heart is 5 px wide
## with 1 px between, scaled by `px`.
static func hearts(count: int, filled: int, px: int = 2) -> Texture2D:
	count = maxi(count, 1)
	filled = clampi(filled, 0, count)
	px = maxi(px, 1)
	var key := "hearts_%d_%d_%d" % [count, filled, px]
	if not _cache.has(key):
		var img := Image.create((count * 6 - 1) * px, 5 * px, false, Image.FORMAT_RGBA8)
		for i in count:
			var fill := HEART_FILL if i < filled else HEART_EMPTY
			for y in 5:
				var row: String = HEART[y]
				for x in 5:
					var ch := row.substr(x, 1)
					if ch == ".":
						continue
					var col: Color = OUTLINE if ch == "o" else fill
					if ch == "o" and i >= filled:
						col = Color("6b5a60")
					img.fill_rect(Rect2i((i * 6 + x) * px, y * px, px, px), col)
		_cache[key] = ImageTexture.create_from_image(img)
	return _cache[key]


## GFX-238: the Sworn friend's mark. cord(): a red cord tied in a knot with two tails, 10x6 art px, scaled by `px`.
const CORD: Array[String] = [
	"..........",
	"rr..rr..rr",
	".rrrRRrrr.",
	"rr.rRRr.rr",
	"....rr....",
	"...r..r...",
]
const CORD_RED := Color("c4302b")
const CORD_KNOT := Color("e8574f")


static func cord(px: int = 2) -> Texture2D:
	px = maxi(px, 1)
	var key := "cord_%d" % px
	if not _cache.has(key):
		var img := Image.create(10 * px, 6 * px, false, Image.FORMAT_RGBA8)
		for y in 6:
			var row: String = CORD[y]
			for x in 10:
				var ch := row.substr(x, 1)
				if ch != ".":
					img.fill_rect(Rect2i(x * px, y * px, px, px), CORD_KNOT if ch == "R" else CORD_RED)
		_cache[key] = ImageTexture.create_from_image(img)
	return _cache[key]


## The knot glyph before a name on a world plate: 5x5 art px.
static func knot(px: int = 2) -> Texture2D:
	px = maxi(px, 1)
	var key := "knot_%d" % px
	if not _cache.has(key):
		var rows: Array[String] = [".r.r.", "rrRrr", ".rRr.", "rr.rr", "r...r"]
		var img := Image.create(5 * px, 5 * px, false, Image.FORMAT_RGBA8)
		for y in 5:
			for x in 5:
				var ch := rows[y].substr(x, 1)
				if ch != ".":
					img.fill_rect(Rect2i(x * px, y * px, px, px), CORD_KNOT if ch == "R" else CORD_RED)
		_cache[key] = ImageTexture.create_from_image(img)
	return _cache[key]


static func _glyph(key: String, defs: Dictionary, name: String) -> Texture2D:
	if not defs.has(name):
		return null
	if not _cache.has(key):
		var def: Dictionary = defs[name]
		var palette: Dictionary = (def["colors"] as Dictionary).duplicate()
		palette["o"] = OUTLINE
		_cache[key] = _draw(def["rows"], palette, Vector2i(GLYPH_SIZE, GLYPH_SIZE))
	return _cache[key]


static func _draw(rows: Array, palette: Dictionary, size: Vector2i) -> Texture2D:
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		var row: String = rows[y]
		for x in size.x:
			var ch := row.substr(x, 1)
			if palette.has(ch):
				img.set_pixel(x, y, palette[ch])
	return ImageTexture.create_from_image(img)
