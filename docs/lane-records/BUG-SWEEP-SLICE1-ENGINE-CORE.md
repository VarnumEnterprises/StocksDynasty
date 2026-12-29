# Bug Sweep — Slice 1 of 4: The Engine Core (2026-12-28)

READ-ONLY audit of `src/engine/marketEngine.ts` (5,036 lines) and
`src/engine/staffing.ts` (867 lines), read entire, against their standing
tests (marketEngine, staffing, capacity, capitalTest). Nothing was fixed.
Two suspicions were settled by a temporary probe test run inside the repo
and deleted afterward; this slice left the tree as it found it.

**Tree standing:** the working tree stands at `97c68da`, not the briefed
`c05313b` — a later merge (the first-layer audit's successors) had landed
before this slice read. The audit covers the tree as it stands.

Suite standing at the read: 259/259 green. Every finding below is ground
the green suite does not cover.

## Findings

### 1. The judgment's stated "everything the firm can raise" excludes the venture marks Carry On actually raises — the player chooses his road on an understated figure
- **Where:** `marketEngine.ts:3124` (the judgment notice's `raisableCents = judgment.cashCents + judgment.holdingsValueCents`), fed by `readPaymentTest`'s raisable at `marketEngine.ts:3777` (cash + holdings at sacrifice only). Against it: `applyCarryOn` at `marketEngine.ts:3906–3907` realizes every closed, unsettled venture holding at its full standing mark into cash, and `bankruptcyFirmStandsEmpty` at `marketEngine.ts:328` counts those same marks when deciding the firm does *not* close.
- **What is wrong:** the three readings of "what the firm can raise" disagree. The payment test and the judgment's own text count cash and share holdings only; the closing test and the Carry On settlement both count venture marks. A firm whose only asset is a venture mark is told, in the judgment that demands his choice, that everything it can raise "comes to $0.00" — and then Carry On raises the mark in full.
- **Player-visible consequence:** the Carry On / Begin Again choice is presented with a raisable figure that can understate what Carry On will actually leave in the firm's hand by the whole of its venture book.
- **Evidence (probe, verified):** a founded firm with $0 cash, no share holdings, $520 of payroll owing, and one closed unsettled venture holding marked at $1,000: the watch opened Jan 9, 1926; the judgment landed the next week with `closesFirm: false` (the venture mark is what kept it open) and the text "everything the firm can raise at sacrifice prices comes to $0.00." `applyCarryOn` on that state left the firm standing with **$870.00** in cash ($1,000 realized, less the $130 wage priority). Probe output recorded in the sweep session; the probe file was deleted after the run.
- **Severity: wrong outcome** (the amounts settled are right; the figure the decision is made from is wrong).

### 2. The capital test's elective alternative standard can never be elected — the field is read, and nothing in the game ever writes it
- **Where:** read at `marketEngine.ts:3595` (`record.capitalStandardElection ?? "basic"`), declared at `types.ts:1063`. A tree-wide search finds the field assigned in exactly one place: the capital test's own test helper (`capitalTest.test.ts:104`). No engine road, no surface, and no save door ever sets it to `"alternative"`.
- **What is wrong:** Decision 109's elective standard — built entire in `computeCapitalTest`, with its 1982 percentage keying proven in the suite — is unreachable in play. Every house that ever stands under the capital test stands under the basic standard, whatever the player might wish.
- **Player-visible consequence:** a ruled choice does not exist in the game as played; the alternative standard's $100,000 floor never governs any real house.
- **Evidence:** the grep trace above; the computation's alternative branch fires only in tests that hand-write the field into the bankruptcy record.
- **Severity: unwired.** (The build that landed it named "no new surface" as a judgment call; the consequence stands regardless — the election has no door at all, not merely no screen.)

### 3. Broker pay never re-keys across the century: $10.00 a week in 1926 and in 2026 alike, beside a wage-priority cap table that keys fourteen times
- **Where:** `staffing.ts:82–91` — `BROKER_PAY_RULES` holds exactly one form, in force from 1926-01-01: $10.00 a week and a one-third share. `brokerPayRuleOn` (`staffing.ts:93`) therefore returns it on every morning of the century. Contrast `wagePriorityCapCentsOn` (`marketEngine.ts:208`), which keys the priority cap at fourteen era mornings from the same statutes.
- **What is wrong:** the pay table's own header comment defers later forms until "its era builds," and names the research's 1952 anchor (a customer's man at $50 per week) as Era 3's — Eras 2 through 9 have since built, and no form ever joined the table. The deferral's stated condition has passed. The wage priority's window wage reads the same $10 (`marketEngine.ts:3938`), so a 2026 judgment's priority is computed at a 1926 wage beside a 2025 cap of $17,150.
- **Player-visible consequence:** payroll stays a trivial $10 per broker per week for a hundred years; the hiring pressure the capacity judgment exists to pose never grows with the century, and every Ledger payroll line in the modern eras states a 1926 wage.
- **Evidence:** the one-entry table and the fourteen-entry cap table, read side by side; a tree-wide search finds no other pay form anywhere.
- **Severity: wrong outcome** (figures), of long standing and small weekly size.

### 4. The hiring board deals Era 1's twelve candidates in every month of the century, with no era gate anywhere
- **Where:** `staffingBoard` (`staffing.ts:277`) draws from `ERA1_STAFF_CANDIDATES` unconditionally; `hireBroker` (`staffing.ts:308`) checks only that the candidate exists and is not already on staff — no date, era, or span check. The candidates themselves (`src/data/staffing.ts`) carry no date fields to gate on.
- **What is wrong:** the data file's header promises later eras "pools of their own authoring when their eras build"; the eras built and no pool joined. The board in, say, 2015 offers the same twelve people as in 1926 — including one whose line reads "Sold Liberty bonds across Texas in 1918" — and the firm may hire her.
- **Player-visible consequence:** a century-old candidate pool stands on the board in the modern eras; hiring one is an anachronism the game nowhere acknowledges.
- **Evidence:** the unconditional draw in `staffingBoard`, the absence of any date field on `BrokerCandidate`, and a tree-wide search finding exactly one candidate pool.
- **Severity: unwired** (the later-era pools were never wired; the mechanical harm is nil, the era-truth harm is plain).

### 5. A sole broker's payroll entry calls his commission share "salary" whenever the share happens to be fully paid
- **Where:** `staffing.ts:530` — the founding-form summary branch is chosen on the *after-settlement* totals (`totals.shareOwedCents === 0`), so a week in which a share fell due and was paid in full takes the one-broker form, whose text names the whole payment as salary.
- **What is wrong:** the branch tests what remains owing, not what was paid. Where a share was due and cleared, the itemized form is the truthful one and is not used.
- **Player-visible consequence:** the Ledger entry misstates the payment's composition — amounts are right, the label is wrong.
- **Evidence (probe, verified):** one broker, $300 of period commissions (a $100 share), ample cash: the settlement paid $110.00 and the entry read "Weekly office salary settled: $110.00, clearing the payroll owing in full." — $10.00 of it was salary; $100.00 was the share. Probe deleted after the run.
- **Severity: cosmetic.**

## Checked and cleared (hunted, not findings)

- **Double-fire / never-fire on both judgment roads:** a standing `pendingJudgment` or `closed` record short-circuits both readings (`readPaymentTest` and `evaluateBankruptcy`), steps are blocked while either stands, and `judgmentsTaken` increments once per landing. The payment watch's `owingWatchSettledThrough` is never advanced after the watch opens — by the ruled shape (the second unpayable settlement judges), and the standing test at marketEngine.test.ts:749 proves exactly that cadence.
- **Capital computation mornings:** `isCapitalComputationMorning` (first January Saturday, day ≤ 7) can match exactly one morning per year on the Saturday chain, and the weekly step lands on every Saturday, so no year is skipped and none is read twice in ordinary play.
- **The fixture ticker's conversion split:** `wholeMonthsBetweenIso` never returns negative, so a post-conversion anchor charges all its months at the black-box rate and none at the glass-dome rate; the straddling month is charged by whole-month anniversaries, as the standing Step 3 test asserts.
- **Split / stock-dividend cash-in-lieu and cost-basis removal arithmetic** in `applyActionsToBook`, and the sell-side basis removal in `executeFirmTrade`: each formula was re-derived against the round-half-up-once rule and agrees.
- **Ledger entry id collisions:** the dated ids (`salary-`, `fixture-leases-`, `event-`, per-action forms) are unique on the standing data — a check over all nine packs found no two market events sharing a date (24 events), and no road writes the same dated id twice in one step.
- **Capacity idempotency:** the month key seats at founding and at the save door, a seated month judges nothing, and the strain history id is per account per month; the standing capacity tests prove the once-a-month shape, and no second writer of `lastCapacityMonthKey` exists.
- **Carry On's cash delta** on its history entry equals the firm's actual cash movement (sale + venture realization − priority), the pre-judgment cash being common to both sides.

## Unverified suspicion (reported as such)

- **`ensureFullGameBooks`' date-index repair** (`marketEngine.ts`, the Step 4 block): if a save's `currentDate` is not a morning in the standing chain at all, the repair finds no index and leaves the stale one, and the next step would settle to whatever Saturday the stale index names — possibly behind the save's own morning. No save the standing build writes can carry such a date (every writer takes its dates from the chain), so no probe could produce one honestly; the hole is reachable only by a save from a chain this build has never shipped. Low concern, named for completeness.

## Counts

- Blocks play: **0**
- Wrong outcome: **2** (Findings 1 and 3)
- Cosmetic: **1** (Finding 5)
- Unwired: **2** (Findings 2 and 4)
- Unverified suspicions: **1**
