# Bug Sweep Rulings Build (2026-12-28, v1)

The four rulings of Dec 28, 2026 on the bug sweep's §B items,
built as one rulings build. Base: `develop` at `6eb1433`
(PR #21 merged). Branch: `feat/bug-sweep-rulings`. Landing
form: pull request into `develop`, unmerged by the builder;
nothing pushed to `main` or `develop`.

## Ruling 1 — The base wage keys by era

`BROKER_PAY_RULES` (src/engine/staffing.ts) carried one form
for the whole century: $10.00 a week in 1926 and in 2026
alike, beside a wage-priority cap table keying fourteen
times. The table now carries seventeen dated forms on the
research's own line, and every reader of the pay rule — the
weekly settlement, the wage priority's window wage, the
Ledger's house-pay note, the office rail, the assistant's
desk — reads the keyed wage from the one choice point,
`brokerPayRuleOn`, as it always did. Decision 93's
one-third share stands untouched in every form.

The line, stated entire:

- **Two documented anchors.** $10.00 from 1926-01-01 — the
  record's Era 1 instance (a customer's man at $10 per week,
  Irving M. Weiss's memoir, early 1929; an anecdote, labeled
  as such), standing from the line's first morning as the
  rule has always read it. $50.00 from 1952-01-01 — the
  record's 1952 instance (a customer's man at $50 per week,
  a documented court finding covering his employment from
  1952 forward; New York Supreme Court, Special Term, New
  York County, 1959). Era 1's $10 stands as the line's first
  anchor because the research carries it there — checked
  against BALANCE-RESEARCH-2026-12-08 and the balance
  figures record, not assumed. The research carries exactly
  these two salary instances; no third was found or invented.
- **Between the anchors (TUNING):** the line steps at each
  era opening on the straight line between them — at an era
  opening in year Y, $10 + $40 × (Y − 1926) / 26, settled
  round-half-up to the cent.
- **Past the second anchor (TUNING):** the wage follows the
  wage priority's own cap table (`wagePriorityCapCentsOn`)
  — at each morning that table re-keys, the wage takes the
  1952 anchor scaled by the cap's movement from the $600
  the cap stood at through the whole anchor span: $50 ×
  cap / $600, round-half-up to the cent. Pay and cap move
  together at every keying, as the ruling directs.

### The wage schedule, for Gregory's eye

| In force from | Weekly wage | Basis |
|---|---:|---|
| 1926-01-01 | $10.00 | Documented anchor (Weiss memoir, early 1929) |
| 1937-01-01 | $26.92 | TUNING — straight line, Era 2's opening (11/26 along) |
| 1950-01-01 | $46.92 | TUNING — straight line, Era 3's opening (24/26 along) |
| 1952-01-01 | $50.00 | Documented anchor (court finding, from 1952) |
| 1979-10-01 | $166.67 | TUNING — cap line $2,000 |
| 1994-10-22 | $333.33 | TUNING — cap line $4,000 |
| 1998-04-01 | $358.33 | TUNING — cap line $4,300 |
| 2001-04-01 | $387.50 | TUNING — cap line $4,650 |
| 2004-04-01 | $410.42 | TUNING — cap line $4,925 |
| 2005-04-20 | $833.33 | TUNING — cap line $10,000 |
| 2007-04-01 | $912.50 | TUNING — cap line $10,950 |
| 2010-04-01 | $977.08 | TUNING — cap line $11,725 |
| 2013-04-01 | $1,039.58 | TUNING — cap line $12,475 |
| 2016-04-01 | $1,070.83 | TUNING — cap line $12,850 |
| 2019-04-01 | $1,137.50 | TUNING — cap line $13,650 |
| 2022-04-01 | $1,262.50 | TUNING — cap line $15,150 |
| 2025-04-01 | $1,429.17 | TUNING — cap line $17,150 |

**Proofs** (staffing.test.ts, a new ruling describe): the
schedule read at its anchor and keying mornings, both sides
of the 1952 and 1979 seams; the one-third share and its
half-up rounding asserted identical under five forms across
the century; a payroll settled at 1952-01-05 paying the
anchored $50.00; and the seam proof — at a judgment morning
in 1980 the wage priority reads the keyed pair together
(cap $2,000, wage $166.67): ten weeks owing reads under the
cap at the keyed wage, a long owing is cut to the keyed cap.

**Consequences in standing tests, each with its reason at
the site:** the century traversal's salary bill is the keyed
line's own sum over its 5,269 stepped mornings —
$1,648,167.60, computed independently from the table over
the chain's dates and asserted to the cent (it stood at
5,269 × $10.00 before the ruling); and the widened-roads
walk now seats its firm's purse deep enough to reach 1950,
the Classroom purse alone running past the Era 2 payroll in
the autumn of 1949 under the keyed wage — the walk's
subjects (succession, the save) unchanged, the seating
stated in the test. No other standing figure moved: the
wage is $10.00 through every Era 1 morning, so the Era 1
suites stand as they stood.

## Ruling 2 — The election seats in the Ledger

`capitalStandardElection` stood read by the computation and
written nowhere in play. It now has its seat:

- **Engine:** `electCapitalStandard(state, election)` in
  marketEngine.ts, beside the computation. From
  September 1, 1975 it writes the field on the bankruptcy
  record; before that morning it returns the state untouched
  — the rule that offers the election is not yet the law.
  Electing the standing already standing likewise changes
  nothing.
- **Surface:** the Ledger's Summary tab carries a
  capital-rule seat (a notice box in the tab's own idiom)
  from the test's first morning, January 1, 1943. Under the
  1943 rule it names the test in force and states that the
  rule offers no election. From September 1, 1975 it names
  both standards in the era's own terms — the basic
  standard's 1,500 percent ceiling, 800 percent first-year
  line, and $25,000 floor; the alternative's greater of
  $100,000 or the era's percentage (4 percent, 2 from
  May 1, 1982, keyed on the morning) of aggregate debit
  items — states the election then standing, and carries
  the two election buttons, the standing one disabled. No
  TUNING language stands on the screen; the copy is the
  rule's own figures.
- **Wiring:** App's `handleElectCapitalStandard` writes the
  state through the engine function and speaks the election
  in a toast; the autosave cadence carries it as it carries
  every state change.

**Proof** (capitalTest.test.ts): the loop entire — a house
at net capital $60,000 passes its 1976 computation on the
basic standard; the election cannot be taken on a morning
before the uniform rule; electing alternative lands the
field on the record, the next computation reads the
alternative standard and fails the house on its $100,000
floor, and `evaluateBankruptcy` lands the capital-test
judgment on that reading; electing back returns the basic
standard and the house passes again.

## Ruling 3 — Index fund redemption at the desk

`placeClientInIndexFund` was the fund's only working;
placements stood locked for the century. The road out now
stands beside the road in:

- **Engine:** `redeemClientFromIndexFund(data, state,
  clientId, amountCents)` in instruments.ts, on the
  placement's own form — an amount in whole dollars, in part
  or in whole. It stands open on every morning the fund
  stands, the placement window's closing notwithstanding:
  the window governed placings-in, never holdings-out. The
  holding that can hold the fund is the client's key account
  — the placement machinery's own standing ("the firm's own
  book never takes a position in the fund: it is client-book
  furniture only"), so the redemption's book is the client's,
  and the proceeds land in the client's own cash. No firm
  money moves at any point, and no redemption charge is
  taken: none stands in the record, so none was invented.
  Units retire at the morning's unit value on the holding
  value's own rounding; the cost retires in the units'
  proportion, round-half-up once; a redemption of the whole
  standing value retires every unit and every cent of cost.
- **The unpriced morning:** where no unit value can be read
  on the standing data, the redemption fails in the
  placement's own standing words — "No fund value can be
  read on this morning." — and nothing moves. The road is
  proven against the instruments suite's priced fixture
  (its pack-priced unit construction), as the ruling
  directs.
- **Surface:** the Client Book's fund panel carries the
  redemption form (amount and desk button, the placement
  form's own shape) whenever the account holds units, in the
  window and after it; the window-closed copy now says a
  standing holding may be redeemed at the desk, the
  placement refusal itself unchanged.

**Proofs** (instruments.test.ts): place $100.00 at the
window (95.000 units at the 100-cent mark, cost $100.00);
redeem $47.50 after the window closed — the client's cash
rises by exactly $47.50, 47.500 units and $50.00 of cost
remain, the firm's cash and book untouched to the cent;
redeem the rest ten years on at the fixture's 98-cent mark
— the whole standing value ($46.55) retires every unit and
every remaining cent of cost into the client's cash. A
redemption past the holding's standing value is refused
with the state returned identical; on an unpriced pack (no
name priced at the fund's first morning) a hand-seated
holding redeems nothing, in the standing words, with the
state identical.

## Ruling 4 — Decision 253's letter

The save now carries the pack sequence, and the restore
checks it.

- **The field:** `GameState.packSequence?: string[]` — the
  ordered identities (era segments' `packID`s, in era
  order) of the packs the game has loaded along the chain.
  `packSequenceForDate(data, date)` computes the sequence a
  morning implies: every segment whose first morning has
  come, in era order.
- **Seated and kept standing:** `createNewGame` seats the
  founding morning's sequence (Begin Again's deeper openings
  seat their own morning's run, through the same door); the
  weekly step's assembled state refreshes it to the new
  morning's sequence, so a crossing grows the run in the
  save the step writes; the save door
  (`ensureFullGameBooks`) seats it for a save written before
  the field stood.
- **The check's exact semantics** (`checkPackSequence`, read
  in App's `openFirm` before the door seats anything):
  - A save carrying **no** sequence passes. The door then
    seats exactly the sequence its own date implies against
    the standing chain — a pre-build save read and re-saved
    gains the field, and nothing else moves (proven field
    for field below).
  - A save carrying a sequence passes only if it stands
    **equal, identity for identity and in order,** to the
    sequence its own `currentDate` implies against the chain
    standing loaded. The grain is the pack identity per era
    segment, the whole run to the save's morning — no
    prefix, no subset, no set-wise comparison.
  - Any disagreement — another data set's chain, a revised
    chain's identities, a run longer or shorter than the
    save's morning implies, or a carried value that is not a
    sequence of identities at all — is **refused in the
    open**: the firm does not open, nothing is read against
    the wrong packs, and the refusal speaks in plain words
    ("That save was written against a different run of the
    century's packs than the one standing loaded, and the
    game will not read it against the wrong packs."), the
    import door's refusal idiom.
  - The door never repairs a carried sequence: a door that
    rewrote a disagreeing sequence would unmake the check.
    The Firms screen's display reading still passes through
    the door (it seats only what is absent); the refusal
    stands at the opening, between the book and the office.

**Proofs** (saves.test.ts, a new ruling describe): the
founding seats `["pack-trial-era1"]`; a step across the
Era 1→2 seam grows the run to two; `packSequenceForDate`
read at 1950 carries three; a pre-build save (the field
stripped from a founded state) gains exactly its date's
sequence at the door with every other field deep-equal to
the save handed in, and a pre-build save standing at
1950-06-03 gains exactly the three-pack run; the check
passes agreement and absence, and refuses another set's
identity, a run ahead of its morning, and a run short of
its morning — with the App's reading of the check asserted
at its seat.

## Judgment calls

1. **The 1952 anchor's morning.** The finding covers
   employment "from 1952 forward"; the form stands in force
   from 1952-01-01, the anchor year's first morning, rather
   than an invented day inside it.
2. **Interpolation by whole years at era openings** (Ruling
   1): the straight line is read at the era openings between
   the anchors, in the pay table's own dated-form shape —
   not as a continuously rising wage, which no dated form in
   this build's idiom could carry.
3. **The cap-ratio extension** (Ruling 1) reads the cap
   table's keyings as they stand, including the 2005
   morning where the cap keys six months ahead of its
   citation (the record's own split keying, carried as it
   stands).
4. **The election control stands in the Summary tab** of
   the Ledger (Ruling 2), the tab that already carries the
   judgment callout naming the capital test — the Ledger's
   capital-test surface as the build stands. Before 1943 the
   seat does not stand at all: no capital rule stands to
   name.
5. **No redemption charge** (Ruling 3): the record carries
   the window's load and the fund's expense charge, and no
   redemption fee; none was invented to fill the space.
6. **A closed account redeems nothing** (Ruling 3), on the
   placement's own refusal — the desk's panel stands only
   over open accounts in any case. What a departing client's
   fund holding does at the client's exit road is that
   road's standing business, untouched here.
7. **The check compares against the save's own morning**
   (Ruling 4), not against the chain's whole run: a save
   written mid-century honestly carries the run to its
   morning, and the step keeps it standing — so agreement
   is provable for every save this build writes, at every
   morning it can stand on.

## Gaps named

- The wage line past 1952 is an extension drawn on the cap
  line, labeled TUNING in the table and at every form: the
  research carries no salary instance after 1952, and none
  was fabricated. If a later research pass lands a
  documented instance, it replaces its leg of the line in
  one place, as the pay rule's shape has always allowed.
- The alternative standard's percentage leg still reads
  aggregate debit items of zero (the ledger carries no
  client margin debit balances — the capital test build's
  named gap, unchanged): an elected house is governed in
  practice by the $100,000 floor, exactly as the
  computation's record states.
- The pack-sequence check guards the restore at the
  opening. The export/import door admits a document on the
  standing shape check and seats it at its opening, where
  this check reads it — an imported save whose sequence
  disagrees stands in the book and is refused when opened,
  not when imported. Named, not silently widened.

## Verification

Typecheck clean; production build clean. Full suite file
by file on this VM (the Mini not used — Gregory's hold):
**303/303 across 20 files**, every file green on its own
seat, the century traversals included (eraProgression
12/12, its two wage-figure consequences updated with their
reasons at the sites, as recorded under Ruling 1). New
proofs in this build: staffing +4, capitalTest +1,
instruments +2, saves +3. The PR's CI is the combined seat.
