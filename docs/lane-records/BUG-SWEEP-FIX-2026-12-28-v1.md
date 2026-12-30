# Bug Sweep — Fix Build (Dec 28, 2026, v1)

The consolidated fix build for the Dec 28, 2026 sweep
(BUG-SWEEP-2026-12-28-v1 §A and §C). Branch
`fix/bug-sweep-2026-12-28`, four commits over develop `c05313b`,
standing as PR #21 into develop, unmerged. The §B rulings are not
in this build; they land in the rulings build sequenced behind
this merge, and this build touches none of their ground (the pay
rule's table, the capital election, fund redemption, and the save
format all stand exactly as they stood).

## The recovery audit

The first builder died mid-build; its final report was lost to a
truncation error. The recovery opened with an audit, not a
restart: the branch stood checked out with uncommitted work across
27 files (~1,780 insertions) and no commits. Read against the
findings list, item by item, the standing work proved to be the
build in substance — every one of the 25 findings carried its fix,
and three of the four suspicions their settlements, each in the
build's standing idiom and each with its regression proof named
for the defect it stands against. What the recovery itself did:

1. **Repaired one half-done spot.** The widened traversal's Carry
   On test compared ISO date strings with a numeric matcher; the
   typecheck failed on that line alone in the whole tree. The
   comparison now stands as a string comparison, as dates in this
   build are compared.
2. **Probed the one suspicion the standing work had not reached**
   (the pending-order slip; verdict below) and kept the probe as a
   permanent guard test.
3. **Re-pointed two standing source-assertion tests** that the
   fixes themselves had falsified: Step 12's save-failure test read
   App.tsx for the unkeyed standing line (finding 11 keys it to the
   firm on screen), and Decision 251's first-layer inventory read
   FirmsScreen for the removal copy in its old inline form
   (finding 9's extraction of the dialog moved the copy, word for
   word, into the dialog component). Both assertions now read the
   new shapes; no behavior was bent to fit a test.
4. **Verified the whole**, committed the standing work in the
   four-part series it had grown in, and landed the PR.

Nothing standing was discarded. The audit's one surprise was how
little was missing: the build had effectively completed and died
in the telling, not the doing.

## The fixes, item by item

Engine core. **(1)** One reading of the venture book's raisable
worth (`getVentureRaisableCents`) is now shared by the closing
test, the judgment's stated figure, the Ledger's judgment panel,
and the Carry On settlement itself, so the figure the road is
chosen on is the figure the road settles by; the judgment's text
drops "at sacrifice prices" for the venture leg, which stands at
its marks. **(2)** The Era 1 candidate pool stands for Era 1's
mornings alone (`ERA1_STAFF_POOL_LAST_DATE`): the board is empty
outside it, hiring from it is refused at the engine door, and the
Ledger's board panel says plainly that the pool belongs to the
first era. **(3)** The payroll summary's form is chosen on what
the settlement carried, not on what remains owing after it: a
share that fell due and was paid in full is named share.

The books. **(4)** Step 3b of the client book's reconcile settles
corporate actions for open accounts only, as every sibling step
reads them; a closed account's record stands frozen entire.
**(5)** The new-issues settlement moves neither shares nor refund
into an account closed since its take; the decision stands
unsettled on its own record. **(6)** Scheduled wires land only
inside their own era's window: the seating reads the era's opening
morning as the window's floor, so a Begin Again checkpoint book
gathers no 1926 wires (proof: Henry Fjord's 1937 account opens at
$0 where it opened at $10,000; the founding morning's own wires
still land). **(7)** The "Open This Morning" notice is dated the
step's own morning — the meeting Saturday — not the record's
Friday.

Surfaces. **(8)** Settings stands among the overlays in
`hasActiveOverlay`: while it stands open the office keyboard does
not fire beneath it. **(9)** One focus discipline for every true
modal (`useDialogFocus`): focus moves in at the opening, Tab
travels within, focus returns to the opening door at the close —
kept by the folio shell, the Morning Paper, Settings, the
character folio, the Link Destination view, and the Your Firms
removal dialog (extracted into its own component so it mounts with
its opening). The two `aria-modal="false"` drawer surfaces are
not modals and keep their own standing. **(10)** The office rail
and the assistant's desk both read the firm's standing weekly
salary bill from the roster and the pay rule in force, with the
book shares named beside it. **(11)** The save-failure line stands
only in the office of the firm it names, and opening a firm
re-reads the standing from the book. **(12)** The quiet-weeks
People folio shows the assistant's standing portrait and the
look-only rule, as the head broker's panel beside it always did;
the creator stands only at a pending changeover, where its work
is kept. **(13)** The title reads its Saturday count from the
loaded packs (`data.dates.length` — 5,270), retiring the stale
5,215 literal. **(14)** The Trading Floor subtitle and the
assistant's trading counsel key the commission copy to the morning
in force: fixed until May 1, 1975, negotiated from that morning.
**(15)** Escape closes Settings in the app's layering (topmost),
and the Link Destination view hears its own Escape in the capture
phase and closes alone. **(16)** The Cash Journal states its whole
count on its face where it exceeds the page's 140. **(17)** The
sound standing persists in the preferences record
(`loadSoundMuted`/`saveSoundMuted`), seats the audio engine at the
visit's opening, and is recorded at the toggle.

The long game. **(18)** An index writing books nothing of its
premium at the writing — the opening commission alone books there,
as purchases book theirs — and the position's whole result books
once at its ending; the same-price round trip now realizes the two
commissions alone. **(19)** The house limit binds writings as
purchases, on both desks, counting every record of the one
position with the new writing counted in. **(20)** The index desk
takes only the expiries it carries on the morning (the next three
monthlies; January LEAPS one to five years out from their 1993
standing). **(21)** The equity desk's gate reads the desk's own
standing series — cycle, three at a time, no series past its last
trading day and none beyond the nine-month maximum life.
**(22)** A strike gate at the engine door: a dealing stands only
at a strike on the ladder the desk itself draws for the morning.
**(23)** Held and written contracts book their whole result at
expiry in every branch — lapse, exception lapse, assignment
(premium taken; delivered shares carry their own result to their
sale), the unpriced week, and a held index contract ending
worthless at exercise. **(24)** The firm's fund book stands in
net worth and in the capital test's net capital at the week's
computed price (`getFirmEtfHoldingsValueCents`); unpriced
standings carry no value, so the dormant-by-design standing is
unchanged until a series loads. **(25)** Encyclopedia search
folds in only the growth sections standing on the morning under
the foresight standing (`visibleGrowthSections`), closing the
1930-finds-1950 leak.

## The traversal, widened

The standing century traversal keeps its road; beside it the
suite now walks: a bankruptcy road driven to judgment on weekly
steps and carried on through Carry On, the firm walking again the
next week; succession firing and asserted at the first era turn,
confirmed as the player confirms it; a mid-century save restored
whole on the same walk; and desk activity carried through weekly
steps to expiry on both desks (a written equity contract, and a
written index contract on a series-loaded road), the kept premium
booking inside the step.

## The four suspicions — verdicts

1. **The save door's stale index — CONFIRMED and fixed.** No
   writer of this build produces a save whose morning stands in
   no chain, but met at the door such a save kept its stale index
   and the next step settled from that seat. The door now seats
   the index at the last chain morning on or before the save's
   own, so the calendar resumes forward from where the save
   stands.
2. **The pending-order slip — CLEARED by probe.** The folio's
   slip renders only where the order's company carries a price on
   the morning; whether the engine can leave an order standing on
   an unpriced company was walked in the real engine over
   1926–1935: 28 standing-order sightings, every company priced on
   every morning of its order's life — the schedule's companies
   delist decades after their orders or never, and an order lives
   four weeks at the longest. The state is unreachable on the
   standing data; the walk stands as a permanent guard
   (`clientBookOrders.test.ts`) so a future revision of the
   schedule or the packs that creates it fails in the open.
3. **Peru's election stranding — CONFIRMED as a data-shape hazard
   and guarded.** Stage ids are generated by position at the
   register's normalization, so a later revision of the register
   could reorder the stages under a standing election and strand
   it unanswerable. The guard is a shape, not a check: a venture
   standing that carries no terms of its own seats a copy of its
   record at the first reconcile that serves it, so it answers on
   the terms it was pledged under whatever the register comes to
   say. Standings written by the current build already carry their
   terms; only pre-terms saves take the seat, at play, never at
   the door.
4. **The unnamed first trading morning — CONFIRMED and fixed.** A
   roster offering with `firstTradingDate` unnamed stood "open" on
   its morning, took the subscription, and read "lapsed" for the
   century with the money out. The desk now takes no subscription
   it cannot seat; a pass stands as it always has. Both standing
   records carry their dates, so no shipped offering changes
   behavior.

## Judgment calls

1. Finding 1's judgment text changed beyond a figure: with
   ventures counted at their marks, "at sacrifice prices" no
   longer describes the whole sum, in the notice and the Ledger
   alike. The words follow the figure, as the sweep's discipline
   allows.
2. Finding 12 was repaired on the look-only side — the folio
   states the rule and offers no creator in quiet weeks — rather
   than by giving the creator a confirm in a place the game's own
   law (looks change at a founding and at an era turn) gives it
   nothing lawful to keep.
3. Finding 19's limit counts the position as the desks state it —
   every record of the same company, strike, expiry, and side
   together, writings standing as separate records — the reading
   the purchase side already enforced.
4. Suspicion 3's guard writes into the save at play (a standing
   gains the terms it lacked). Saves through the door stand
   byte-identical; the seat happens at the first reconcile, and
   only for standings written before terms were seated at the
   pledge.
5. The two re-pointed standing tests (recovery item 3) are
   recorded here rather than hidden in the commits: both asserted
   source shapes the fixes were commissioned to change.

## Verification

Typecheck clean. Production build clean. The full suite file by
file on this VM: **293/293 across 20 files** (the standing 259,
grown by 34 proofs), the saves suite among them — pre-existing
saves stand byte-identical through the door, no save shape having
moved. The Mac Mini was not used (Gregory's hold). The PR's CI is
the combined seat.

## Blocked

Nothing blocked.
