# Tech Remedy Family 10 — The Back Office, Built (Dec 29, 2026)

Gregory's rulings of Dec 29, 2026 (TECH-REMEDY-WALK-2026-12-29-v1.md,
Family 10), on the audit's census (TECH-BENEFIT-AUDIT-2026-12-29-v1.md:
the Firm's Own Computer, the Back Office Processing Service, WORM
Storage and the Email Archive, and the Cloud — four nodes, all COST
ONLY). Built on branch feat/tech-remedy-family10 off develop 5133687.
New machinery in src/engine/backOffice.ts, wired at steps 3b and 6c of
the weekly step in marketEngine.ts, with the book seated in types.ts,
at the founding, and at the save door. Fourteen new proofs in
src/engine/backOffice.test.ts.

## Ruling 1 — Processing capacity: one shape, three forms

Settlements are work with a volume, and the strained weeks now stand
in play.

- **The strained set, settled from the game's own record** (no
  invented calendar): the paperwork crisis of 1968–70 entire
  (1968-01-01 to 1970-12-31 — the crisis the computer's own register
  description invokes, and the "paperwork years" the Era 4 rivals'
  record names), plus the panic windows the market mood already
  reads from the packs' own record: October 26 to November 30, 1929;
  October 17–31, 1987; October 4–25, 2008; March 7–28, 2020.
- **The backlog's vehicle, settled:** the weekly step's own firm-book
  settlements (step 3 — corporate actions and delistings struck
  through the standing settlement door, applyActionsToBook). In a
  strained week with no capacity held, the week's struck cash —
  dividends, cash in lieu, delisting settlements — stands over in
  the Back Office book (pendingSettlementCents, with its dividends
  and realized-gains parts carried beside it, so the lifetime
  counters read the money only when it lands). The week's notices
  state the fail plainly; the dividend and delisting notices do not
  run as landed money; a ledger entry carries the held sum so the
  ledger balances to the cent. The backlog lands whole the first
  week the office can clear it — an unstrained week, or any week
  with capacity held — with the landing on the record. Share-side
  settlements (splits and their kin) land on the book on time even
  in a backlogged week: the shares moved; the money stands over.
  No parallel settlement economy stands anywhere in the build.
- **The three forms** read as holdings in the tree book as it
  stands, each on its register terms — the Firm's Own Computer
  ($10,000 once, from 1930), the Back Office Processing Service
  ($250 a month, from 1988), the Cloud ($200 a month, from 2012) —
  capital against rent against subscription over the same
  capability. A lease the fixture settlements have cut off reads
  held no longer. Settled consequence, named: the register's own
  availability means the paperwork crisis itself can be met only
  by the firm's own computer; the service and the cloud cover the
  strained weeks of their own eras (1987's break stands before the
  service's 1988 morning, and is the computer's to meet as well).
- **Client money is never the backlog's** (Decision 98): the Client
  Book's settlements at step 4 run on their own road, untouched and
  undelayed, in strained weeks as in quiet ones.

## Ruling 2 — WORM Storage and the Email Archive: the examinations

- **The calendar, settled:** examinations stand on a seeded
  calendar (Decision 89's variation hash of the firm's seed): the
  first examination falls in 1999, 2000, or 2001 by the firm's own
  deal, and the examiners return every four years. The calendar
  opens in the archive's own era — the WORM node stands in the
  register from April 14, 1997, and an examination cannot read an
  archive that cannot yet be held; the regulated eras before it
  are the paper road's, and no examination is invented for them.
- **The reading:** where a weekly step crosses the first morning
  of an examination year the firm has not stood, the examiners
  read the books. With the archive held, the firm's records stand
  as kept and the examination closes clean, on the record. Without
  it, the findings land stated plainly, and a fine is assessed.
- **The fine, TUNING named:** $2,500.00. No fine figure stands in
  the game's record for a records examination; the sum is this
  build's judgment (set as one month's rent on a substantial back
  office — a finding that costs, not a judgment that closes), and
  it is named TUNING here and in the code, never on a player
  surface. The fine is paid from the house cash as it stands; what
  the cash cannot cover stands owing on the Back Office book and
  is paid down at the later weekly settlements. Firm money only,
  throughout (Decision 98). The node's standing gate in the tree
  (Electronic Mail and the Social Media Presence behind it) stands
  as the tree has it, untouched.

## The save door

Saves written before this build carry no Back Office book. The door
(ensureFullGameBooks) seats the empty book entire, its examination
clock seated at the last examination year behind the save's own
morning — no firm is examined for a year behind itself, and no
settlement behind a save stands over. The founding seats the empty
book. A save already carrying the book passes untouched. Proven in
the test file's save-door section.

## Interactions with the neighbouring families, named

- **Family 4 (the bookkeeping machines)** works the Ledger's
  closing figures — a mis-posted entry at the monthly settlement.
  The backlog works settlement *timing* at the weekly step. The two
  never read the same figure; no code is shared.
- **Family 8 (the routing line)** strains execution *price* in the
  record's crowded weeks; the backlog delays settlement *cash* in
  the record's strained weeks. Complementary, both read from the
  record; Family 8's build is not in develop, and no code interacts.
- **Families 3 and 6** (the fax, the Selectric, TWX) work the
  arrival timing of documents and correspondence, not settlement
  cash. No overlap.

## Standing figures that move, named with cause

- A firm holding dividend-paying shares through a strained week
  without capacity now sees that week's dividend cash land in a
  later week instead of its own (first in play: the crash weeks of
  October–November 1929). Lifetime totals are unchanged; the week's
  cash path moves, and era cards read the cash as it stood at
  their closes.
- A firm that never takes the WORM archive pays the examination
  fine at each examination it stands from 1999 onward — seven
  examinations stand on a firm's calendar across 1999–2026, so up
  to $17,500 of fines across the late century, where before this
  build the examinations did not exist. This is the rulings' own
  consequence, not a defect: the archive's rent is $100 a month,
  and the findings are what it answers.

## Verification

Typecheck clean. The fourteen new proofs pass (strained calendar;
each capacity form read from the tree; the bureau and the cloud
clearing their eras' strained weeks at the reconcile; the crisis
week's Apex Lakes Railway dividend — 100 shares at 60 cents, the
trial pack's own action of March 8, 1969 — standing over without
capacity, landing the week the computer is held, settling entire
with it held from the first, and holding through a second strained
week; the seeded examination calendar; clean with the archive,
findings and fine without; a fine carried owing and paid down; an
examination standing in the weekly step; the save door). The
standing suite's long traversal files fail on this VM on per-test
timeouts alone — zero assertion failures — and the identical
timeouts reproduce on the untouched develop baseline (5133687)
under the same load, the VM pattern the lane has on record; the
combined suite's verdict stands with CI on the pull request.
