# Bug Sweep — Slice 4 of 4: Data, Traversal, and the Long Game (2026-12-28)

READ-ONLY audit of the Stocks Dynasty TypeScript build. Nothing was
fixed. The tree stood on branch `feat/first-layer-audit` at `97c68da`
(the first-layer audit commit; its tree is the content merged to
develop as `c05313b`), clean before and after — the two scratch probe
files used below were deleted, and `git status` over this slice's
files is clean. Suite standing at audit time: 259/259 green; every
finding below lives in a road the suite does not walk.

Scope read entire: `src/engine/instruments.ts` (3,570 lines),
`src/engine/techTree.ts` + `src/data/techTree.ts`,
`src/engine/encyclopedia.ts`, `src/engine/eraClose.ts`,
`src/engine/characters.ts`, and the era-progression machinery of
`src/engine/marketEngine.ts` (the century loader `indexCenturyData`,
the price reads, `applyActionsToBook`, the changeover seating inside
`advanceOneWeek`, era close and baselines). Verification probes ran
as temporary vitest files against synthetic fixtures in the standing
test idiom, plus a census over the nine real trial packs.

Severity counts: **blocks play 0 · wrong outcome 6 · cosmetic 1 ·
unwired 3**, plus one coverage finding (the traversal) and two
honest empties where the hunt was expected to bite.

---

## Finding 1 — The options position limit is enforced on purchases and never on writings

- **Where:** `src/engine/instruments.ts` — the limit stands at
  line 273 (`OPTIONS_POSITION_LIMIT_CONTRACTS = 100`, "the house
  limit on contracts standing in one position"); `buyOptionCall`
  (line 844) checks it on both the fresh and the merging road;
  `writeOptionCall` (line 951) contains no limit check at all, on
  any road.
- **What is wrong:** a writing of any size stands. Probe-verified:
  on a $50 fixture name in May 1973, `writeOptionCall` with
  **500 contracts** returned ok — "The firm writes 500 contracts,
  500 of them uncovered" — against the desk's own stated limit of
  100. Writings also never merge into a standing position (each
  pushes a new record), so even the per-position reading of the
  limit is evaded by repeated writings.
- **Player-visible consequence:** the house limit the desk states
  is a dead letter on the short side; a player can write five
  times the house limit in one act, margin permitting.
- **Severity: wrong outcome.**

## Finding 2 — The index desk has no expiry gate at all: past expiries and 1999 LEAPS bought in 1983

- **Where:** `src/engine/instruments.ts` — `buyIndexOption`
  (line 1638) and `writeIndexOption` (line 1733) validate the
  contract count and the desk gate, and nothing about the expiry.
  The desk's own standing expiries stand computed at
  `indexExpiriesOn` (line 1538) — the next three monthlies, and
  January LEAPS one to five years out only from May 6, 1993 — and
  no working reads them.
- **What is wrong:** probe-verified twice on a series-loaded
  fixture at March 12, 1983: a January **1999** OEX expiry bought
  outright (sixteen years out, a decade before LEAPS stand, and
  beyond even the LEAPS five-year reach), and a **February 1983**
  expiry — already past — bought outright, priced at intrinsic
  (zero at the strike) and left to settle at the next weekly
  settlement.
- **Player-visible consequence:** in any century where the index
  desk prices (Real World Data), the desk sells series that do
  not stand: pre-1993 LEAPS, expiries beyond five years, and
  dead series. Dormant in the Invented Century only because the
  desk stands unpriced there by design.
- **Severity: wrong outcome.**

## Finding 3 — The equity desk's expiry gate omits the nine-month maximum life

- **Where:** `src/engine/instruments.ts` — `expiryGate`
  (line 797) checks the name's cycle and that the last trading
  day has not passed; `optionsExpiriesOn` (line 450) caps the
  desk's standing series at a 274-day life ("no series standing
  beyond the nine-month maximum life"), and the gate never reads
  that cap.
- **What is wrong:** probe-verified: on May 5, 1973 a July
  **1974** call — a series some fourteen months out — bought
  outright. The desk's face offers three series; the engine door
  behind it takes any cycle month however distant.
- **Player-visible consequence:** contracts longer than any the
  era's desk listed can be bought and written, at modeled
  premiums for lives the record caps at nine months.
- **Severity: wrong outcome.**

## Finding 4 — Off-ladder strikes are accepted at the equity desk

- **Where:** `src/engine/instruments.ts` — `buyOptionCall` /
  `writeOptionCall` take `strikeCents` unexamined; the strike
  ladder of `optionsStrikeLadderCents` (Commissioner Sommer's
  bands) is computed for the desk's face and enforced nowhere.
- **What is wrong:** probe-verified: a strike of **$51.37**
  bought on a $50.00 name whose ladder interval is $5 — a strike
  that cannot stand on the ladder the desk itself draws.
- **Player-visible consequence:** the engine door admits strikes
  the desk never lists; any surface or caller that does not
  constrain itself to the ladder deals in unlisted strikes.
- **Severity: wrong outcome (minor — the standing surface deals
  from the ladder; the defect is the unenforced engine gate).**

## Finding 5 — Realized-gains bookkeeping is inconsistent across the desks, and the index desk double-counts a writing's premium

The lifetime counter `cumulativeRealizedGainsCents` — the figure
the era cards difference against their baselines and the Legacy
Report sums (eraClose.ts) — is kept under three different
disciplines:

- **(a) The index writing double count.** `writeIndexOption`
  (line 1733) books `premium − commission` into realized gains
  **at the writing**. `closeIndexOption` (line 1895) then books
  the short's whole closing result (`premiumCents − premium −
  commission`) again, and the expiry settlement
  (`settleExpiredInstruments`, line 2102) likewise books
  `premium − settlement` for a written index contract. Probe-
  verified: one OEX call written at a premium of 46,400 and
  bought back the same morning at the same premium left realized
  gains at **+42,956**; single-count accounting for the round
  trip is −3,444 (two commissions). The overstatement is exactly
  the premium, 46,400. (The index long side is consistent —
  the purchase books only its commission, the close books the
  whole result; the equity desk books nothing at a writing and
  the whole result at its close. Only the index short side
  books twice.)
- **(b) The equity expiry books nothing for its commonest
  endings.** In `settleExpiredInstruments`, a written equity
  contract expiring out of the money adds **0** to the realized
  delta — the premium taken and kept is never booked
  (probe-verified: premium 12,345, delta 0). A held contract
  lapsing adds **0** — the premium lost is never booked,
  including the pre-1977 in-the-money lapse (probe-verified:
  premium 23,456, delta 0). The delivery branches at expiry (a
  covered call's shares delivered, a written put's shares taken
  in) also add 0, while the cash-settled branch beside them
  books `premium − intrinsic`. The same desk's
  `closeOptionPosition` books the whole result on every close —
  so an option's realized figure depends on whether it was
  closed on a Tuesday or lived to its Saturday.
- **Player-visible consequence:** every era card's realized-gains
  line and the Legacy Report's century figure are wrong by these
  amounts wherever options or index contracts stood — understated
  on the equity desk's expiries, overstated by a full premium on
  every index writing closed or settled.
- **Severity: wrong outcome.** (Cash is right everywhere probed;
  only the realized-gains accounting is wrong.)

## Finding 6 — Firm ETF holdings are invisible to net worth, and to everything that reads it

- **Where:** `src/engine/marketEngine.ts` — `getNetWorthCents`
  (line 1571) sums cash, company holdings at market, open firm
  offerings, and open ventures. `state.instruments.etfHoldings`
  is read by no engine figure anywhere: the only readers of the
  firm's fund book are two display lines (TradeModal). The
  capital test's net capital (computeCapitalTest) reads company
  holdings through the same door.
- **What is wrong:** buying a fund for the firm's book
  (`buyEtfForFirm`) takes the cost out of cash and seats the
  shares in the instruments book; measured net worth falls by
  the full cost that morning and the holding contributes nothing
  until the morning it is sold, when the whole proceeds land at
  once. Era baselines and closes, the Decision 225 size measure,
  the standing-alone thresholds, and Decision 109's net capital
  all read the blind figure.
- **Player-visible consequence:** dormant in the Invented Century
  (funds stand unpriced there by design, so no firm fund book can
  stand); the moment a true series stands loaded — the Real
  World Data game this machinery was built for — a firm holding
  funds reads poorer than it is on every card and computation,
  and can be judged on a capital test its true standing passes.
- **Severity: wrong outcome (dormant on standing data).**

## Finding 7 — Encyclopedia search reads growth sections that do not yet stand

- **Where:** `src/engine/encyclopedia.ts` —
  `encyclopediaEntryPlainText` (line 478) folds **every** growth
  section's heading and text into the searchable text, with no
  date or foresight reading; `searchEncyclopediaEntries`
  (line 499) gates only at the entry level (standing open).
- **What is wrong:** probe-verified: an entry whose 1950 growth
  section alone contains the word "zebraquake" is returned by a
  search for that word dated **1930**, under the Timed standing.
  The section itself is correctly withheld by
  `visibleGrowthSections` — only the search reads ahead.
- **Player-visible consequence:** the book's search answers from
  text the player cannot yet read — a foresight leak of exactly
  the kind Decision 247's standing exists to prevent, and worst
  for advantage-bearing sections, whose text is searchable while
  the section stands gated.
- **Severity: wrong outcome (minor).**

## Finding 8 — Index fund placements have no road out

- **Where:** `src/engine/instruments.ts` —
  `placeClientInIndexFund` (line 2467) is the fund's only
  working. No redemption, withdrawal, or sale of fund units
  exists anywhere in the build, in the window or after it.
- **What is wrong:** client money placed in the First Index
  Investment Trust during the window (August 31, 1976 – February
  1, 1977) stands in the client's account for the remaining fifty
  years of the game. The no-load turn's own words say holdings
  then stand "directly held" — but a directly held holding has
  no desk working either: the units can be looked at
  (ClientBookModal states their standing value) and never moved.
- **Player-visible consequence:** a client's cash placed in the
  fund is locked for the century; the account's displayed wealth
  includes money no road can return to the client's cash.
- **Severity: unwired.** (Stated as it stands in this build; if
  the reference line likewise carries no redemption, the gap is
  inherited, not introduced — the audit takes no position on the
  reference, which stands outside this slice's evidence.)

## Finding 9 — Decision 253's pack-sequence carry-and-check stands unimplemented in its letter

- **Where:** `src/engine/saves.ts` — `isSaveStateShape`
  (line 105) admits any save carrying schema version, firm name,
  morning, and cash; `src/engine/types.ts` — the GameState
  carries `dataSetId` and no pack sequence of any kind.
- **What is wrong:** Decision 253 rules that "the save carries
  the pack sequence with the restore checking against that
  sequence." No sequence is carried, and no restore path compares
  a save's data identity against the loaded chain. The substance
  the ruling guarded is covered another way — the save door
  repairs `dateIndex` to the save's own `currentDate` against the
  loaded chain (marketEngine.ts, in `ensureFullGameBooks`) — so
  on the one chain this build can load, nothing misaligns. But a
  save of the other data set, or of a revised pack chain, is
  admitted on its face and read against whatever chain stands
  loaded, with no refusal.
- **Player-visible consequence:** none on standing data; the
  exposure opens when a second data set or a revised chain
  exists — the two futures already on the roadmap (0.20.x).
- **Severity: unwired (letter of the ruling; substance presently
  covered by the dateIndex repair).**

## Finding 10 — `etfStandingValueCents` is dead code, and misnamed

- **Where:** `src/engine/instruments.ts`, line 2851.
- **What is wrong:** the function has no caller anywhere in the
  build, and what it returns is the fund's per-share price, while
  its name and doc line promise "the firm's book value of one
  fund standing." A future caller trusting the name would book a
  price as a value.
- **Severity: cosmetic** (unwired; a trap for the next builder
  rather than a player-facing defect).

## Finding 11 — Coverage: the standing century traversal plays one road, and several long-game defects could hide behind the roads it never takes

Not a defect — the audit's map of where no witness stands. The
century traversal (`eraProgression.test.ts`, "traverses the full
century on the trial packs") runs: one Classroom founding, one
passive eight-name basket bought on the founding morning and held
untouched, weekly steps only, the two carried loans taken, and an
assertion every step that no judgment ever pends. It never varies:

- **Difficulty:** no Standard or Hardcore founding is carried
  across a seam (their foundings are proven at Era 1 and at Begin
  Again checkpoints, never across eight changeovers).
- **Ruin:** the firm never meets the Bankruptcy Road mid-century,
  so Carry On and Begin Again are never exercised *across* a
  changeover — the era tiling of cards, baselines, and dynasty
  records after a mid-century fall has no century-length witness.
- **The desks:** no option is bought, no tech node taken, no
  client order placed, no fund or wire touched during the run —
  the whole instruments and catalog machinery rides the century
  unexercised (its own suites prove it at fixture scale, in
  fixture centuries, never across a real seam; Findings 1–6 all
  live in this blind spot).
- **The people:** the founding's legacy broker (34 at the
  founding) retires at the Era 3 close inside the run, and the
  succession machinery fires at all eight turns — unasserted; the
  traversal would pass with the people frozen entire.
- **Step modes and saves:** the monthly fast step
  (`advanceByStepMode`) is covered in shorter runs only, never
  across a changeover inside the traversal; no save is written
  and restored mid-century in the run.
- **The data set:** the Invented Century alone — by design
  (Decision 257), but it means every series-gated desk's
  century behavior stands unwitnessed until 0.20.x.

## Honest empties — hunted, and not found

- **The tech register's data.** Probe census over
  `src/data/techTree.ts`: 55 nodes in 13 families, every family
  assignment exact, every `requiresId`/`alsoRequiresId` resolves
  to a standing node, no self-prerequisites, every purchase
  priced above zero, every lease carrying a positive monthly
  figure, no closing date at or before its opening date. The one
  size gate in the register is `co-location` at $500,000 —
  Decision 225's settled figure. No node is priced at another
  node's cost in any way the register's own figures contradict,
  and the engine's qualification order (holding, date, close,
  event, prerequisite, desk form, size, seats, cash) refuses
  every unmet condition the audit could construct by reading.
- **Cross-pack company records at the seams.** Probe census over
  the nine real trial packs: 31 company ids stand in more than
  one pack, and **zero** diverge on listing date or delisting
  (date, cause, or value). The loader's earliest-pack-wins rule
  for company records therefore loses no delisting on standing
  data, and delistings crossed in a changeover week resolve
  inside `applyActionsToBook`'s window on the merged record's
  terms — the carrying pack's own. No holding was found lost,
  doubled, or paid on a wrong pack's terms at any seam, and
  prices read per point in the unit of the segment the point
  stands in, including the two unit seams (Eras 6→7, 7→8).
- **Era close and character life**, read entire, produced no
  further finding: the bands cut on Decision 101's settled
  thresholds, the Legacy Report sums the frozen records, aging
  reads off the calendar, retirement is judged at closes only,
  and no succession state strands the firm — an unconfirmed
  changeover re-deals cleanly at the next turn, and the tour's
  state machine has no step from which it cannot settle.

## Unverified suspicion (reported as such, not a finding)

- `techNodeStanding` returns "takable" for a held per-seat node
  below its seat cap without re-reading the node's
  `availableUntil`, so a further seat could in principle be taken
  after the node's purchase window closed. Probe A establishes
  that **no per-seat node in the standing register carries an
  `availableUntil`** — the road is unreachable on standing data,
  and the suspicion is recorded only against a future register
  that pairs the two.
- Client-side instrument standings (fund units, ETF shares, wire
  fractions) have display readers but no engine valuation or
  exit settlement when a key client's account closes; accounts in
  this build close standing rather than liquidating, so no book
  the engine keeps loses the money — the standings simply remain
  on the closed account's record. Not verified as a defect.
