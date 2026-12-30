# Item 5 — Dated Records Met at the Next Standing Saturday (2026-12-27, v1)

Decisions walk Item 5, ruled by Gregory on Dec 27, 2026: **every dated record is met at the next standing Saturday.** Base: `develop` at `f5af000f8a73eeefc9152d9c6c512f7a75bc24ce` (PR #11 merged, PR #12 merged), fetched and verified before branching. Branch: `fix/dated-records-meet-saturday`. Landing form: the branch pushed, a pull request opened into `develop`, **not merged**; nothing pushed to `main` or `develop`.

**Commit** (one, on `fix/dated-records-meet-saturday`):
- `5c211d5` — the meeting rule: the helper, the offering seam, the venture predicate, and the proofs. Final head `5c211d582863a61d403e010609f50ee09c90028b`.

**Pull request:** https://github.com/VarnumEnterprises/StocksDynasty/pull/13 — opened into `develop`, standing unmerged at this report; its CI is the combined seat and gates the merge under the branch protections.

**Remote heads, re-read after the push:** `main` == `152b4475b7a6fa3a77bec01b21c803850a327574` (untouched) · `develop` == `f5af000f8a73eeefc9152d9c6c512f7a75bc24ce` (untouched) · `fix/dated-records-meet-saturday` == `5c211d582863a61d403e010609f50ee09c90028b`.

---

## The Rule

The game clock stands only on Saturdays — the Step 4 traversal proved 5,270 Saturdays tiling January 2, 1926 to December 26, 2026. A record whose dated morning is not a Saturday is met at the first Saturday on or after its date. A record's stated date never changes, and every surface keeps printing the record's own date; only the morning the clock meets it moves.

**The helper** — `nextStandingSaturday(iso)` in `src/engine/offeringsAndVentures.ts`, beside `shiftIsoDays` and in its idiom (UTC date math): advance `(6 − weekday + 7) mod 7` days, Saturday being weekday 6. A Saturday input returns itself.

## Seam 1 — The Offerings

`getOfferingStandingOnDate` held exactly one "open" morning: `currentDate === offering.offeringDate`. Both of the packs' real offerings are dated Fridays — Varnum Enterprises, Friday June 7, 1996, and MCK Records, Friday June 18, 2010 — so each announced, stood ahead, and lapsed untakeable. The open morning is now the record's meeting Saturday, `nextStandingSaturday(offering.offeringDate)` — which is, in both cases, the morning the record's own `firstTradingDate` already names (June 8, 1996 and June 19, 2010). No morning falls between: a Saturday clock date before the meeting Saturday is before the offering date itself, so the `standingAhead` branch above is untouched and exact. `decideOfferingAllotment` already routes through the standing function, so the take follows the standing with no change of its own. The announcement notice, which fires when the offering date falls inside the weekly step window, already fired for Friday dates and is untouched, as is every printed date.

## Seam 2 — The Ventures

`getOpenVentureCirculars` and `decideVentureCatalogCircular` each gated on the window `[offerDate, closingDate)` in their own words. Seventy-four records' windows hold no Saturday; the extreme case is `google-offering-2004`, offered and closed on one Thursday, August 19, 2004 — a window that is empty outright. Both places now read one shared predicate, `ventureCircularOpenOn(record, currentDate)`: open inside the window, or on the record's meeting Saturday. Where a window does hold a Saturday, the meeting Saturday already stands inside it, so the second clause fills the gap alone and changes nothing else. The desk list and the acceptance gate cannot drift, because there is only one predicate.

## Verified Unchanged, by Reading

The downstream machinery needed no change, confirmed by reading before any edit: a taken roster offering seats its shares when `firstTradingDate <= toDate` in `reconcileNewIssuesStep`; off-roster stage landings read `stage.date <= toDate`; venture closings read `record.closingDate <= toDate` and venture stage landings `stage.date <= toDate` in `reconcileVentureBookStep`. All are window checks that any weekday satisfies as the step crosses it. The settlement proof below exercises the first of these end to end.

## Proofs

All in `src/engine/populationProvenance.test.ts` (11 tests, all passing):

1. **The google flip.** The century-catalog test's assertion is reversed: `google-offering-2004` now stands open at its meeting Saturday, 2004-08-21, and its comment is rewritten — the dating gap Step 9 named stands closed by Gregory's ruling of Dec 27, 2026. Bounds proven with it: not open at 2004-08-14 (before its date) and not open at 2004-08-28 (the meeting passed). A new companion test accepts the circular through `decideVentureCatalogCircular` at 2004-08-21 (`ok`, holding recorded) and is refused at 2004-08-28.
2. **Both real offerings.** For each of Varnum Enterprises and MCK Records: `nextStandingSaturday(offeringDate)` equals the record's own `firstTradingDate`; the standing at the Saturday before is `standingAhead`; at the meeting Saturday it is `open`; a firm take on that morning succeeds at the record's fixed allotment and price (1,000 shares; $13,000 and $24,000 respectively, cash proven to the cent); and `reconcileNewIssuesStep` across the first-trading morning settles the decision and seats the 1,000 shares in firm holdings at the record's cost basis.
3. **Saturday regression.** `nextStandingSaturday("1926-01-02")` returns itself, and the standing Saturday-dated proofs — the fixture vending offering's take and refund entire, the Equipment Trust inside its window — pass unchanged, as does every other file in the suite.

No other test encoded the old lapse behavior: a search of the suite for the two offerings, the google record, and offering lapse assertions found none outside the flipped test (the instruments tests' "lapsed" is the options desk's own word, unrelated).

## Verification

- **Typecheck:** clean (`tsc --noEmit`).
- **Production build:** clean.
- **This machine, file by file** (the standing seat discipline — combined runs time out under this machine's load): accessibility 5/5 · characterLife 17/17 · encyclopedia 15/15 · eraClose 5/5 · eraProgression 9/9 · instruments 28/28 · marketEngine 27/27 · **populationProvenance 11/11** · saves 14/14 · socialBooks 35/35 · staffing 17/17 · techTree 24/24 — **207 of 207**, the Step 14 suite's 205 plus this build's two new tests.
- **The PR's CI** stands as the combined seat; the PR is left standing on its result, unmerged, per the walk's landing form.
- **The Mac Mini was not used for anything** — Gregory's hold (until about 5:47 AM EST, Dec 27, 2026) stands respected entire.

## Judgment Calls

1. **One predicate, exported.** `ventureCircularOpenOn` and `nextStandingSaturday` are exported from the engine module, matching the file's standing practice for desk queries (`getOfferingStandingOnDate`, `getOpenVentureCirculars`), so the proofs read the same functions the surfaces read.
2. **The meeting is one morning, for ventures as for offerings.** A gap-window venture stands open at its meeting Saturday alone — not from that Saturday until its closing — because its closing date already stands in the past by then; extending the window would rewrite the record's terms, where meeting it rewrites nothing.
3. **The take proof seats state by hand.** The two offering proofs seat a founded firm's `currentDate` and cash directly at each meeting morning (the suite's standing fixture idiom) rather than traversing seventy years of weeks to reach 1996 and 2010; the settlement leg then runs the real `reconcileNewIssuesStep`. The traversal itself is already proven by eraProgression's suite.

## Gaps Named

- None in scope. The 74-record count is Step 9's census; this build's proofs exercise the extreme case (an empty window) and the ordinary gap shape is the same code path — a record whose window holds a Saturday is untouched by construction, and a record whose window holds none meets the one predicate.
