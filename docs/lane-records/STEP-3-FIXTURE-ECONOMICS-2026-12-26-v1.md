# Step 3 — Fixture Economics: Build Report

**Date:** December 26, 2026
**Tree:** ~/workspace/stock-century-game/ts/repo (the adopted TypeScript build)
**Base:** 20bb92d (Step 2 — Legacy Deduplication)
**Commit:** 63edc76 — "Build the fixture economics (Step 3): the lease machinery and the settled Era 1 fixture figures"
**Register rows:** R6 (the technology catalog and the Supply Catalog — the lease machinery and the settled Era 1 fixture figures only; the full Technology Tree of 55 nodes is Step 6) and R7 (the Technology Tree machinery — the fixture-charge settlement this step builds is the settlement the tree's own charges will ride).
**Record:** DESIGN-BRIEF-2026-12-26-v130.md — Decision 107 and its technology settlements, Decisions 192–194, Decision 95 (rent at Carry On), Decision 100's settlement-cadence law, and the Era 1 room states; the Flutter build's house.dart settlement read as the reference implementation of the same record.

## What Was Built

A general monthly fixture-charge settlement in the engine, and the settled Era 1 fixture figures standing on it. The Trans-Lux converts from a $1,200 purchase to a $50.00-a-month lease; the ticker's standing charge becomes real at $25.00 a month, repricing to $30.00 at the black-box conversion; the Philco radio stands as a $150.00 purchase. The Supply Catalog surface states the true terms, the Ledger carries the fixture standing, and a purchase-era save migrates to the lease standing.

### The mechanism (settleFixtureLeases, marketEngine.ts)

- **Cadence.** The settlement runs inside the weekly step, immediately after the payroll (step 1b of advanceOneWeek), so wages settle before rent, as the record orders (Decision 107's settlements; the payroll itself is Decision 95's). It runs before the bankruptcy evaluation, so the owing it leaves stands in the same step's road reading. Because it runs inside the weekly step, the weekly and Monthly step modes settle identically.
- **Whole months from a standing anchor.** A FixtureState book stands on the save: leaseSettledThrough (the anchor — the founding Saturday at a new game), leaseOwedCents, leaseUnpaidRun, cumulativeLeasePaidCents. Each settlement charges the whole months between the anchor and the step's date, and advances the anchor by exactly the months settled; no month is charged twice or skipped. The mechanism is the reference settlement's form (the Flutter build's settleFixtureLeases), re-derived in this tree's idiom.
- **The ticker charge, split at the conversion.** The ticker months of a settlement period split at the conversion morning of January 1, 1930: whole months begun before it at $25.00, the rest at $30.00. The conversion is a conversion of the standing service on its date, whether or not any other technology event fires; the crossing week carries a notice naming the step up.
- **The Trans-Lux charge.** The lease's months count from the later of the anchor and the day the lease was taken, so a lease taken mid-period is first charged for its first whole month. Nothing is charged on the day a lease is taken (Decision 192 — the taking moves no cash at all).
- **Payment and owing.** The settlement pays what the cash standing after the payroll covers; the shortfall accrues as leaseOwedCents and is charged first, after the payroll, at the next settlement. A settlement that closes with rent owing lengthens the unpaid run; a settlement that closes clear resets it.
- **The cut-off (Decision 194).** At a run of three consecutive settlements closing with rent owing — FIXTURE_LEASE_CUT_OFF_RUN, standing under its TUNING label, the figure the reference build settled — the Trans-Lux lease ends (the service is cut off and the room's screen and beam go with it), the owing stands entire and is never forgiven, and the run resets. The ticker service is a standing service, never a lease the firm took, and is never cut.
- **The return road (Decision 193).** returnTransLuxLease ends the lease: the service and the room's dressing end with it, the rent stops from the next month (months already settled under the anchor never included a part-month, so no month paid stands repaid), and any rent owing stands entire — a return is not a discharge. The black-box conversion cannot be returned: it is not a lease the firm took.

### The figures, as implemented against the record

| Fixture | The record | As built |
|---|---|---|
| The ticker service, glass dome | $25.00 a month (Decision 107) | TICKER_LEASE_GLASS_DOME_CENTS = 2500, charged from the founding standing |
| The ticker service, black box | $30.00 a month from the conversion, January 1, 1930 (Decision 107) | TICKER_LEASE_BLACK_BOX_CENTS = 3000; TICKER_BLACK_BOX_CONVERSION_DATE = "1930-01-01"; tickerLeaseRateCentsOn reads the rate of a date |
| The Trans-Lux projection service | A lease at $50.00 a month, documented January 1935, availability standing at 1927 (Decision 107 and the room states; the build's unlock date 1927-01-08 kept) | TRANS_LUX_LEASE_CENTS = 5000; leaseTransLux takes the lease from 1927-01-08; TRANS_LUX_PRICE_CENTS and the purchase road are removed entire |
| The Philco radio console | $150.00 once, a purchase (Decision 107; the Model 15X list price; the reference catalog's availability January 1, 1931) | RADIO_PRICE_CENTS = 15000; RADIO_AVAILABLE_DATE = "1931-01-01"; purchaseRadio buys once, permanently |
| The cut-off run | "After a stated run of unpaid settlements" (Decision 194), the length an open tuning point; the reference build set 3 | FIXTURE_LEASE_CUT_OFF_RUN = 3 under its TUNING label |
| Rent at Carry On | Fixtures cleared at Carry On (Decision 95's settlement; Step 1 judgment call 9 read the clearing as the Trans-Lux flag alone) | applyCarryOn clears the fixtures whole: the lease ends, the radio goes with the rooms, the lease owing is discharged with the old book (named in the summary sentence), the unpaid run resets, and the anchor stands where it stood |

The bankruptcy integration: the settlement trigger's owing is now the payroll owing plus the lease owing (evaluateBankruptcy), so an unpaid fixture charge feeds the grace watch and the judgment exactly as an unpaid payroll does; the BankruptcyJudgment record carries leaseOwedCents beside salaryOwedCents, and the judgment text states the rent clause when rent owing stands ("The payroll owing stands at $X and the rent owing on the fixture leases at $Y."). The Ledger's judgment panel states the rent owing in the same form.

### The surfaces

- **The Supply Catalog (TickerCatalogModal)** is rewritten whole in three cards. The Ticker Service card states the standing service and both rates with the conversion explained, and a Rent Standing Owing row when owing stands. The Trans-Lux card states the lease at $50.00 a month, "Charged On The Day The Lease Is Taken: Nothing," and carries Take The Lease / Return The Projector And End The Lease. The Radio Console card states the single $150.00 payment from January 1, 1931. The two former horizon cards are removed — one of them carried a plain error (the black box "opens in Era 2"; the conversion stands January 1, 1930, inside Era 1) — and the standing heads-up card goes with them; the conversion is announced in its own week by the engine notice instead. Title Case headers and full forms throughout.
- **The Ledger (LedgerModal)** carries the fixture standing: the Trans-Lux row reads as a lease standing, and Radio Console Standing, Fixture Rent Settled, and Rent Standing Owing rows stand beside the salary rows.
- **The Assistant briefing** reads the lease standing (transLuxLeasedSince) where it read the purchase.

### The save migration (the tasking's item 5)

A pre-Step-3 save — one carrying transLuxPurchasedDate, or lacking the fixture book — converts inside ensureFullGameBooks, beside the Step 2 retirement, and the treatment is:

- The fixture book opens with its anchor at **the save's own current morning**: the rent runs forward from the next monthly settlement, and **no back-charge** is made for the months the purchase form covered. The purchase price bought the service for those months under the form the save was written in; charging them again as rent would charge the service twice, which the tasking forbids.
- The Trans-Lux stands **leased from its installation date** (the old purchased date becomes transLuxLeasedSince), and the room's standing is unchanged.
- **No refund** of the $1,200 is made: the record directs no refund, and the conversion moves no cent in either direction — the migrated save's cash stands exactly where the save carried it.
- The old purchase field is struck from the state; the radio fields open unowned. A save already in the current shape passes through untouched — the same reference out as in, as Step 2's test established.

## Tests (27/27 — the standing 19 green beside 8 new)

The Step 3 block ("Stocks Dynasty Step 3 — Fixture Economics") proves, deterministically:

1. **A year at the settled figures.** No rent falls due inside the founding month; the first month settles at the first February Saturday with its ledger entry in the settled words; twelve months settle at $25.00 each across the year, the anchor advancing month for month, the cash reconciling to the cent against salaries and rent.
2. **The lease conversion.** The lease cannot be taken before 1927; the taking moves no cash and stands the service leased from 1927-01-08; February settles the ticker alone (the lease's first whole month completes in March), and March charges $50.00 beside the ticker's $25.00, the ledger entry in the settled words.
3. **The 1930 repricing on its date.** The rate function reads $25.00 before January 1, 1930 and $30.00 from it; a settlement period straddling the conversion splits at the conversion morning (one month at each rate, $55.00); in play, the months closing across the conversion settle at the black-box rate and the crossing week carries the notice.
4. **Owing the road reads.** A February settlement short on cash leaves $5.00 of rent owing with the run at one; the grace watch opens on the rent owing alone (the payroll owing stood at nothing at that settlement), and the next unpayable settlement lands the judgment carrying leaseOwedCents of 500 beside salaryOwedCents of 1000.
5. **The cut-off on its own track.** A firm kept solvent by its holdings but never able to cover the whole rent runs three consecutive settlements closing with rent owing: the Trans-Lux lease ends, the owing stands entire, the run resets, and at later settlements the standing owing is paid first and the ticker months after the cut stand in the paid total — the ticker service never cut.
6. **The return road and the radio.** A returned lease charges no further rent and repays nothing; the radio is unavailable before 1931, buys at exactly $150.00 once, cannot be bought twice, and no rent ever falls due on it (the months after settle the ticker alone, at the black-box rate).
7. **Carry On clears the lease whole.** A judgment standing with rent owing: Carry On ends the lease, discharges the lease owing with the old book (the summary names the rent discharged), resets the run, holds the anchor where it stood, moves no client purse, and the reduced firm steps forward.
8. **The migration.** A purchase-era save converts with the service leased from its installation, the purchase field struck, the cash unmoved to the cent, the book anchored at the save's own morning, and the first settlement forward charging one month of each service — never the months the purchase form covered; a save that never took the service migrates unleased on the same no-movement standing.

The standing traversal test's Trans-Lux step was amended to the lease form (the taking moves no cash; transLuxLeasedSince stands at 1927-01-08), and the Step 1 cap test's constructed judgment carries the new leaseOwedCents field at zero. The Step 1 passive full-era traversal still clears: the Standard firm's era rent (about $3,720 across eleven years) never brings the road into sight.

## Proof

- Tests: 27 passed, 0 failed (pnpm run test) — 19 standing, 8 new.
- Typecheck: 0 errors (pnpm run typecheck).
- Production build: clean (pnpm run build).
- Contraction scan over the new public text: clean (possessives only, all pre-existing).
- The $1,200 purchase stands nowhere in the engine or the surfaces: TRANS_LUX_PRICE_CENTS and purchaseTransLux are removed, and the only remaining purchase-price references are the migration's own reading of the old field and the tests that prove the treatment.

## Judgment Calls

1. **The settlement trigger reads the lease owing with the payroll owing — against the reference build.** The Flutter settlement's bankruptcy judgment reads the payroll owing alone; lease owing enters only the capital test's aggregate indebtedness. The Step 3 tasking directs the trigger to see unpaid fixture charges exactly as unpaid payroll, and the code follows the tasking: the watch, the judgment, and the terminus all read the combined owing, and the judgment record and text carry the rent part by name. The divergence is named here so the Development chat can rule on it with both readings in view.
2. **The settlement's place in the week.** The record orders wages before rent and is silent on rent against the week's other settlements; the fixture settlement stands immediately after the payroll and before dividends and the client and venture reconciliations, so the owing it leaves is read by the same step's road evaluation. No standing test's figures moved under this placement.
3. **The return takes effect at once.** Decision 193 returns a lease "at a settlement"; the build's return road ends the lease on the day it is exercised, and because charges are whole months from the anchor, the open month is simply never charged — the same outcome the settlement form reaches, with no part-month charged or repaid in either reading.
4. **The migration treatment** (no back-charge, no refund, the anchor at the save's own morning) is as set out above: the reading the tasking's own bounds — never charge the purchase twice, refund nothing the record does not direct — leave standing.
5. **The radio stands without its room dressing.** The radio is takable at its settled figure from its settled date, and its standing shows in the catalog and the Ledger; the office painting carries no radio layer in this build — the era rooms and their standings are register row R14, later in the sequence. The purchase is real in the books from this step; its picture waits for the rooms.
6. **Carry On clears the radio with the rooms.** Decision 193's permanence governs the return road — a purchase cannot be handed back. At Carry On the whole fixture standing clears under Decision 95's settlement, as the reference build clears it, and the radio goes with the rooms it stood in; the new firm may buy again in its own time. The Trans-Lux half of this call completes Step 1's judgment call 9 in the form that call named.
7. **The cut-off run stands at 3.** Decision 194 leaves the run's length open as a tuning point; the build keeps the reference build's settled figure under the TUNING label on the constant, so a later tuning ruling moves one named number.

## Standing After This Step

The lease machinery and the settled Era 1 fixture figures stand built and proven; register rows R6 and R7 carry their remaining weight in Step 6 (the full Technology Tree of 55 nodes as the Supply Catalog, riding this settlement) and R14 (the era rooms the fixtures dress). Step 4 — Era Progression — does not start on this report; it starts from the Development chat.
