# GUIDE-357: Every buy and remedy line names the keeper (spec)

Role: systems. Reference: Stardew Valley's "Pierre's" shop naming (mechanics only). GUIDE-356 Follow-up.

## Problem
GUIDE-356 made the best-buy line ("Buy X from Hawker Qiu (Herb & Ore Stall, Region, 2d)") and the clinic heal line name the
keeper via `Guidance.place_with_keeper` / `keeper_at`. Two lines still name the place only:
- the qi pill buy line (SIM-076, `qi_pill_offer_near` and its card line), and
- LIFE-005's `lifespan_remedy` line when the remedy is a longevity pill or a manual bought from a stall.
Also, merchants that *are* the person (data/regions.json `"type": "merchant"` with `display_name` "Merchant Sun", Pedlar Feng,
Pedlar Kong ...) have no `keeper` field, so they show "Merchant Sun" alone, which is already a person: that is fine. Only
stalls/shops/clinics with a `keeper` get the "Keeper (Place)" form.

## Do
1. Route both lines through `place_with_keeper` (same shortening rule as GUIDE-356: drop the place name first when the line
   would pass 84 chars; never cut the keeper's name).
2. Keep the name-dup check the best-buy/pill lines use (`get_slice(" from ")`) working with the new form.
3. No content edits, no balance change (wording only: skip `tools/balance.sh --check`).

## Tests (tests/unit/test_guidance*.gd, whichever holds SIM-076 / LIFE-005 tests)
- Pill line at a keeper stall reads "... from <Keeper> (<Place>, ...)"; at a keeper-less merchant it names the merchant.
- Remedy line with a longevity pill at a keeper stall names the keeper.
- Length: both lines <= 84 chars over all six regions x two realms x three purses (reuse the reviewer's best-buy length loop).
- PERF-040 memo: `Guidance.clear_memos()` in tests that edit data in place.

## Acceptance
`tools/test.sh` prints ALL CHECKS PASSED; one example of each line before/after in the commit message.
