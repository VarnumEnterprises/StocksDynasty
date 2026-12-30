# Staff Competition and Skills — Capstone Build 2, Built (Dec 29, 2026)

Gregory's directive of Dec 29, 2026 (record:
STAFF-COMPETITION-DIRECTIVE-2026-12-29-v1.md): the hiring
pool becomes a market — rival houses hire from the same
pool the player shops, and the firm's own brokers stand in
the same market from the other side. A broker may present
a demand; met, he stays on the agreed terms; refused or
left unanswered, he may take the other firm's offer, and
his clients land by Decision 88's inheritance road.
Seasoning grows by service or by paid training, and shows
where the game already reads a broker. The directive
reverses the poaching half of the Dec 27, 2026 ruling;
dismissal stands ruled out, and nothing in this build lets
a broker go by any road but the broker's own act.

## What was built

A new weekly reconciliation, `src/engine/staffMarket.ts`,
seated in the weekly step as step 4g, after the security
guard (4f) and before the new issues — the standing
reconciliation pattern, idempotent by its morning
(`lastStaffMarketDate`, seated at the save door). The
Ledger's Roster and Board carries the surfaces: a standing
demand stands in its own section with Meet the Demand and
Refuse It; a hired broker's line carries his seasoning
word, his weeks at the desk, his agreed wage where one
stands, and a Send for Training price; the board's empty
months now read as the pool placed. The Assistant's strain
sentence and salary bill read the same figures.

### The market, both directions

- **Takings.** At a month turn, with the pool standing,
  the street's dealing (one month in eight, seeded on the
  month's key, Decision 89) takes one candidate from the
  board the player saw the month before — the board
  derived at the prior month's own date, so the name taken
  is always one the player could have hired and passed on.
  The taking stands on the staffing record
  (`StaffingState.marketTaken`), the board never offers
  the name again, hiring that name is refused as placed
  elsewhere, and the week's notices carry "A Place Taken."
- **Demands.** A hired broker with thirteen weeks of
  service may be dealt a demand (seeded weekly; the
  dealing's divisor falls with his grade — 104 at grade 0
  to 39 at grade 5 — the street values a seasoned hand
  more). The demand is pay first and pay only: the pay
  rule's wage on that morning raised by a quarter, the
  commission share standing at the rule's third through
  every demand. It names the offering house (Decision 88's
  dealing among the seated rivals, or "another house"
  where no rival stands), and carries a deadline four
  weeks out. The week's notices carry "A Demand at the
  Desk."
- **Met.** Meeting a demand writes the agreed wage onto
  the broker's line (`agreedWeeklySalaryCents`), and the
  standing settlement pays exactly that figure — no side
  channel. A met wage the firm cannot cover stands owing
  on the broker's own line, feeding the bankruptcy trigger
  exactly as any wage's owing does. The bankruptcy
  reading's wage-priority window still prices the pay
  rule's wage (the statutory window is keyed to the
  standing wage law); the owing itself is the actual
  owing, claimed at the agreed figure.
- **Refused or unanswered.** The departure settles at the
  door that same morning (a refusal) or at the step on or
  after the deadline (an unanswered demand): the broker's
  standing salary and share owing are paid out of the
  firm's cash in payroll's own order, salary first, capped
  at the cash held, and any remainder is struck with the
  line and stated in the ledger entry; the period's
  unsettled commissions fall with the line, the share
  never having fallen due. The week's notices carry the
  going — "Gone to [the house]" — never silent.
- **The book.** Each open key account the departed broker
  carried is dealt by the seed (one in two): following,
  the account closes in Decision 90's own form — the money
  standing untouched on its own record (Decision 98) —
  and the street's ledger gains an inheritance record of
  the new kind `brokerBookFollowed` naming the account,
  the offering house, and the broker's name, with the
  occasion line "A Book Followed Its Broker"; staying,
  the account returns to the head broker's book with the
  line written in its own history. A pooled book seated
  with the departed broker returns to the head broker
  entire.

### Seasoning

- **The measure** is a grade, 0 to 5, on the broker's own
  line (`skillLevel`), the higher of two roads.
- **By service:** one grade for every twenty-six weeks on
  the roster, counted weekly by the step.
- **By training:** the player buys the next grade outright
  at the era's own price — ten weeks of the pay rule's
  wage times the grade's count (grade 1 at Era 1's $10.00
  wage: $100.00; at the 1952 anchor's $50.00 wage: $500.00;
  grade 5 at 1952: $2,500.00). Training is a purchase,
  refused when the cash cannot cover it, at the cap, or
  for the head broker; it never stands owing.
- **The readings.** Capacity: a broker carries five key
  clients well (Decision 34) plus one per grade, and the
  firm's key capacity sums the per-broker figures; the
  pooled capacity (thirty a broker) stands unchanged.
  Autonomy: a broker's own cadence is two orders a week
  plus one for every two grades (Decision 262's base
  stands for the green hand). Strain reads through the
  capacity figure, as it always has.
- **The words** on the roster run from "New to the Desk"
  to "A Name on the Street."

## Settlements

- **The head broker stands outside the market entire.**
  He is the house: no demand is dealt to him, no offer
  reaches him, he never departs, he takes no training, and
  his grade never moves. The founding line seats him
  grade 0 and the step never touches his line.
- **Demands are salary only.** The pay rule's share (one
  third) is the era's form of the split and stands through
  every demand; the directive's "pay first" is read as the
  salary leg carrying the whole demand.
- **The pool is Era 1's.** The twelve candidates of
  `ERA1_STAFF_CANDIDATES` are the whole market the game
  carries; the board stands through the end of 1936 and
  empty after, and the street's takings sleep with it.
  Demands, training, and seasoning still work in later
  eras for Era 1 hires serving on. Later-era pool depth is
  the Data lane's population work — the limit binds here
  and is named, per the directive.
- **A rival's books gain only what the street's ledger
  already carries.** A followed book stands as an
  inheritance record, not as accounts on the rival's book;
  no rival-side client book was invented.
- **The roster rebuilds carry the record entire.** The
  payroll settlement, the commission accrual, the brokers'
  own work record, the firm-book assignment, and the
  bankruptcy liquidation each rebuilt the staffing record
  as the roster alone, which stood harmless while the
  roster was the record's only field; with the takings
  record standing beside it, each now carries the record
  entire. The era progression save round-trip caught the
  loss; a dedicated test stands on it.
- **Standing figures.** No standing figure moved. The
  century traversal never hires, so no demand can be dealt
  on it and its salary bill stands as it stood (the era
  progression file, green whole); demands require thirteen
  weeks of a hired broker's service, and the market's
  takings move no money. The save door seats the new
  fields (grade 0, no service, no training, no agreed
  wage, no standing demand, no takings, the mark null)
  and passes a save already carrying them untouched,
  proven field for field.

## Proof

Twelve new tests in `src/engine/staffMarket.test.ts`:
a demand presented (terms, house, deadline, seeded
re-dealing, idempotency), met (the settlement paying the
agreed figure; the short settlement standing it owing),
refused (the door settlement, the book's split between
followed and returned, the inheritance records, the pooled
return, the notice), and left unanswered (the departure at
the deadline through the whole weekly step); a pool taking
(the name off the prior month's board, never offered
again, hiring refused) and the takings record's survival
through a full weekly step; seasoning by service (the
twenty-six-week road, the cap) and by training at two
eras' prices (Era 1 and the 1952 anchor, exact cash
deltas, the refusals); the grade's readings (capacity 5/8/
10, cadence 2/3/4, the over-capacity judgment flipping on
the same book); the dealing's divisor keyed to the grade;
head-broker immunity across 120 market readings; and the
save door's seating. The whole suite ran file by file
locally: 461 tests in 33 files, all green but one
routingLine timeout that fails identically on pristine
develop under this machine's load; CI's combined run is
the standing verdict. Typecheck clean.

Branch `feat/staff-competition`, PR #45 into develop.
Main untouched.
