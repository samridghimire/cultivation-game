#!/usr/bin/env bash
# Balance baseline (QA-024). Runs the first-hour, combat and economy sims with fixed
# seeds and writes docs/balance_baseline.txt. Not part of test.sh.
#   tools/balance.sh          rewrite the baseline (commit it with your tuning change)
#   tools/balance.sh --check  diff a fresh run against the baseline; exit 1 on a change
#   tools/balance.sh --section "<name prefix>" [--check]
#       run only the sections whose "## " title starts with the prefix (case-insensitive); with
#       no --check the matching sections of the baseline are replaced and the others are kept
#       byte for byte. Example: tools/balance.sh --section "economy"
# Each section's wall time is printed to stderr. (QA-049: economy was ~8 min until its
# gather loop stopped rescanning every recipe per sale; sections should stay under ~3 min.)
set -euo pipefail
cd "$(dirname "$0")/.."
BASELINE=docs/balance_baseline.txt
PREFIX=""
run() {
	local title="$1"
	shift
	local lower_title lower_prefix
	lower_title=$(echo "$title" | tr 'A-Z' 'a-z')
	lower_prefix=$(echo "$PREFIX" | tr 'A-Z' 'a-z')
	if [[ -n "$PREFIX" && "$lower_title" != "$lower_prefix"* ]]; then
		return
	fi
	local started=$SECONDS
	echo "## $title"
	tools/godot.sh --headless --path . -s "$@" 2>&1 | tr -d '\r' | grep -v -E "^(Godot Engine|WARNING|   at:|ERROR: .*ObjectDB)" || true
	echo
	echo "balance.sh: '$title' took $((SECONDS - started)) s" >&2
}
fresh() {
	run "first hour (seeds 1-10)" res://tests/sim/simulate_first_hour.gd -- 10
	run "first hour, curious player (seeds 1-10)" res://tests/sim/simulate_first_hour.gd -- 10 --curious
	run "log noise (seeds 1-5, 12 months)" res://tests/sim/log_noise.gd -- 5 12
	run "three curious years (seeds 1-10, 36 months)" res://tests/sim/simulate_curious_years.gd -- 10 36
	run "pill wait (curious, seeds 1-10, 36 months, wait up to 120 days)" res://tests/sim/simulate_curious_years.gd -- 10 36 --wait-for-pill=120
	run "early inheritances (curious, seeds 1-10, 36 months)" res://tests/sim/early_inheritances.gd -- 10 36
	run "fair fights (curious, seeds 1-10, 12 months)" res://tests/sim/fair_fights.gd -- 10 12
	run "first fights, rated vs real (starter character, Qi Refining layers 1-7)" res://tests/sim/first_fights_truth.gd -- 200
	run "rival story (seeds 1-10, 36 months)" res://tests/sim/rival_story.gd -- 10 36
	run "combat (200 fights per cell)" res://tests/sim/simulate_combat.gd -- 200
	run "late gates (200 fights per row)" res://tests/sim/late_gates.gd -- 200
	run "peak curve (100 fights per foe)" res://tests/sim/peak_curve.gd -- 100
	run "economy (seed defaults)" res://tests/sim/simulate_economy.gd
	run "economy, bounty hunter (seeds 1-10, 12 months)" res://tests/sim/simulate_bounty.gd -- 10 12
	run "fishing (Novice/Angler/Old Hand, 100 trips per cell)" res://tests/sim/simulate_fishing.gd -- 100
	run "profession income (Qi Refining, seeds 1-5, 24 months)" res://tests/sim/profession_income.gd -- 5 24
	run "crafter start (new Alchemist, seeds 1-10, 180 days)" res://tests/sim/crafter_start.gd -- 10 180
	run "crafter crafts: blacksmith (seeds 1-5, 365 days)" res://tests/sim/crafter_start.gd -- 5 365 --prof=blacksmith
	run "crafter crafts: talisman_master (seeds 1-5, 365 days)" res://tests/sim/crafter_start.gd -- 5 365 --prof=talisman_master
	run "crafter crafts: array_master (seeds 1-5, 365 days)" res://tests/sim/crafter_start.gd -- 5 365 --prof=array_master
	run "crafter crafts: beast_tamer (seeds 1-5, 365 days)" res://tests/sim/crafter_start.gd -- 5 365 --prof=beast_tamer
	run "quiet stretches (seeds 1-10, 365 days)" res://tests/sim/quiet_stretches.gd -- 10 365
	run "time breakdown (hints player, seeds 1-10, 1095 days)" res://tests/sim/quiet_stretches.gd -- 10 1095 --hints-only --breakdown
	run "sect year (hints player, seeds 1-3, 730 days)" res://tests/sim/sect_year.gd -- 3 730
	run "family years (hint-following player, seeds 1-10, 730 days)" res://tests/sim/family_years.gd -- 10 730
	run "family years (matches at once, seeds 1-10, 730 days)" res://tests/sim/family_years.gd -- 10 730 --direct
	run "first Foundation Establishment year (seeds 1-10)" res://tests/sim/simulate_foundation_year.gd -- 10 2
	run "first Foundation Establishment year, fighting sensed threats (seeds 1-10)" res://tests/sim/simulate_foundation_year.gd -- 10 2 --threats=fight
	run "first Core Formation year (seeds 1-10)" res://tests/sim/simulate_foundation_year.gd -- 10 3
	run "first hour, curious practiser (seeds 1-10, 12 months)" res://tests/sim/simulate_practise.gd -- 10 12
	run "first_hour_presses (hints player, seeds 1-10, 12 months)" res://tests/sim/first_hour_presses.gd -- 10 12
	run "rush the mountain (hints player, seeds 1-10, 365 days)" res://tests/sim/rush_mountain.gd -- 10 365
	run "first hour in every start (hints player, seeds 1-10, 24 months)" res://tests/sim/first_hour_presses.gd -- 10 24 --starts=qingshi_village,withered_bone_marsh,myriad_peaks_ridge,azure_peak,fallen_star_market,misty_forest
	run "rogue first season (hints player, seeds 1-10, 180 days)" res://tests/sim/rogue_season.gd -- 10 180
	run "rogue who never joins (hints player, seeds 1-10, 120 days)" res://tests/sim/rogue_season.gd -- 10 120 --stay-rogue
	run "rogue who never joins, quiet stretches (hints player, seeds 1-10, 90 days)" res://tests/sim/quiet_stretches.gd -- 10 90 --hints-only --stay-rogue
}
CHECK=0
while [[ $# -gt 0 ]]; do
	case "$1" in
		--check) CHECK=1 ;;
		--section) shift; PREFIX="${1:?--section needs a name prefix}" ;;
		*) echo "usage: tools/balance.sh [--section \"<name prefix>\"] [--check]" >&2; exit 2 ;;
	esac
	shift
done
tmp=$(mktemp)
fresh > "$tmp"
if [[ -n "$PREFIX" && ! -s "$tmp" ]]; then
	echo "No section starts with '$PREFIX'" >&2
	rm -f "$tmp"
	exit 2
fi
# Baseline with the matching sections swapped for the fresh ones (everything else untouched).
merged=$(mktemp)
if [[ -z "$PREFIX" ]]; then
	cp "$tmp" "$merged"
else
	# Fresh sections (first file) keyed by their "## " title line; lines before the first title are dropped.
	awk '
		FNR == NR {
			if ($0 ~ /^## /) { t = $0; order[++n] = t }
			if (t != "") fresh[t] = fresh[t] $0 "\n"
			next
		}
		{
			if ($0 ~ /^## /) {
				cur = $0
				if (cur in fresh) { printf "%s", fresh[cur]; done[cur] = 1 }
			}
			if (cur == "" || (cur in fresh)) next
			print
		}
		END { for (i = 1; i <= n; i++) if (!(order[i] in done)) printf "%s", fresh[order[i]] }
	' "$tmp" "$BASELINE" > "$merged"
fi
if [[ $CHECK -eq 1 ]]; then
	if diff -u "$BASELINE" "$merged"; then
		echo "Balance matches $BASELINE"
		rc=0
	else
		echo "Balance changed: if intended, run tools/balance.sh and commit $BASELINE" >&2
		rc=1
	fi
else
	cp "$merged" "$BASELINE"
	echo "Wrote $BASELINE"
	rc=0
fi
rm -f "$tmp" "$merged"
exit $rc
