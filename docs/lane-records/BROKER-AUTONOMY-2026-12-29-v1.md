# Broker Autonomy — Decision 262 Built (Dec 29, 2026)

Gregory's ruling of Dec 29, 2026, taken after the staff-activity
investigation (STAFF-ACTIVITY-INVESTIGATION-2026-12-29-v1):
brokers are autonomous — they work their own books. Client
books always; the firm book only for a broker the player
assigns to it ("and firm book if assigned"). The draft terms
Gregory approved entire are built as approved. The ruling
stands written as **Decision 262** in
DESIGN-BRIEF-2026-12-29-v131.md — v130's text carried byte for
byte as a verified prefix (SHA-256 of the prefix equals v130's
own hash; the file grows by exactly the decision's bytes).

Branch feat/broker-autonomy off develop (c1baf88); PR into
develop; main untouched.

## What was built

**The weekly step** (src/engine/brokerAutonomy.ts, seated in
advanceOneWeek as step 4c, after the capacity judgment, on the
week's settled books): every hired broker works the books
seated with the broker, and — under assignment — the firm
book. Every order settles through the same doors the player's
hand uses (placeKeyClientTrade / executeFirmTrade, handed in
by the chain in the books' standing pattern): era gating, the
price display law, the commission computation, the conduct
law, and the Decision 98 wall all read exactly as they read
for the player. There is no parallel economy. Client
commissions land in the week's cash and accrue to the serving
broker through the door's own accrual, falling due as share
at the next payroll under Decision 93. The step is
idempotent by its morning (GameState.lastBrokerWorkDate, the
capacity judgment's month-key discipline at weekly grain),
and every choice is dealt by the variation hash of the firm's
seed, the morning, and the names in question — Decision 89's
seeded variation, no runtime intelligence — so the same
state stepped twice works the same week, proven by a
determinism test that also restores a save at the door
mid-run and replays the run field for field.

**The judgment**, per broker, in roster order: sells first —
every holding in the broker's workable accounts whose
standing value has fallen past the ruled fall is sold whole —
then one buy to an account, candidates preferred in tiers
(the names the account already holds, then the names the
firm holds, then every name standing quoted on the board),
each tier dealt by the hash. The firm book, under assignment
alone: one order — a soured firm holding sold whole where one
stands, else one buy preferring the firm's own names.

**Visibility**: one notice in the week's notices per broker
who worked (orders settled, commissions earned); the Ledger's
Staffing tab carries the running activity record (a new
section, "The Brokers' Own Work": lifetime orders by book,
commissions earned by the broker's own hand, last morning at
work) beside the assignment control; a firm-book trade's
ledger entry is reworded at its head to name the broker
("…, working the firm book under the house assignment, …"),
its figures standing exactly as the door settled them.

**Player control**: setBrokerFirmBookAssignment in
staffing.ts, wired through App into the Staffing tab
("Assign to the Firm Book" / "Stand Down from the Firm
Book"). The head broker takes no assignment — the refusal is
stated in plain words.

**The record on the roster** (types.ts, staffing.ts):
StaffBroker gains firmBookAssigned and activity (a
BrokerActivityRecord: lifetime tallies by book, lifetime
commissions earned by the broker's own hand, last worked
morning, and the recent weeks' lines, kept to a standing 26
weeks). Trades the player works on a broker's accounts stand
outside the activity record entire — they accrue to the pay
tally, never to the record of the broker's own hand.

**The save door** (ensureFullGameBooks): a pre-ruling save
gains exactly the established defaults — every broker
unassigned with an empty activity record, the worked mark at
the honest never (null) — and nothing else, proven field for
field in the packSequence proof's own form. A save carrying
the fields passes untouched.

## The TUNING figures (named as such; none on any screen)

- BROKER_CLIENT_ORDERS_PER_WEEK = 2 — the client-book budget
  per broker per week, sells and the one buy sharing it.
- BROKER_FIRM_ORDERS_PER_WEEK = 1 — the firm-book budget per
  assigned broker per week.
- The sour fall: 1/5 — a position stands soured at a standing
  value of four fifths of its cost or below, read on whole
  positions at the week's standing prices.
- BROKER_BUY_CASH_FRACTION: 1/4 of an account's cash per buy
  order.
- BROKER_FIRM_BUY_CASH_FRACTION: 1/10 of the firm's cash per
  firm-book buy order.
- BROKER_ACTIVITY_WEEKS_KEPT = 26 — the record's shelf, not
  the work: a record-keeping figure.

## Judgment calls (each named, none silent)

1. **The head broker never works autonomously.** The head
   broker's hand is the player's — the founding shape of the
   game and the plain reading of a complaint about *hired*
   staff. His book is worked exactly as it always has been.
2. **Mandate accounts are never worked**, and an account with
   a signed slip standing unanswered is left to the player's
   hand while the slip stands (proven by test: Babe Ruff's
   account stands idle in the week of February 6, 1926, while
   his slip waits, and works again when it expires). A
   broker's judgment is not a client's written instruction,
   and the slip-answering game — Decision 94's neglect
   included — is the player's.
3. **One buy per account per week.** The week's budget is the
   broker's; the buy walks the book's accounts in order and
   settles for the first the dealing can carry, so one rich
   account cannot drink the whole week's work.
4. **The pooled book is not worked, and Decision 34's pooled
   commission income is NOT built** — the pooled book carries
   no holdings for a hand to work, and Gregory chose autonomy
   in that benefit's place. It stands named unbuilt, in the
   brief and here.
5. **The Inner Circle's accounts are not worked.** The circle
   keeps its own counsel machinery (Step 8); the ruling
   speaks of the client book and the firm book.
6. **Firm-book buys prefer the firm's own names, then the
   board** — the client rule's shape ("prefers names the
   account already holds") carried to the firm book; an
   assignee adds to the house's positions before opening new
   ones, and the board tier keeps an empty firm book workable
   under assignment.
7. **Broker trades move client standing under the conduct
   law**, as the player's do — the same door applies it (a
   buy reads as execution; a sale not from a slip reads as
   urged gain or urged loss by its result). The law the
   accounts already live under; no second law was written.
8. **The activity record counts the broker's own hand only.**
   The pay tally (periodCommissionCents) still takes every
   commission on the broker's accounts, the player's trades
   included, exactly as Decision 93 has always read it.

## Traversal and standing figures

The century traversal never hires, and autonomy is inert
without a hire: characterLife.test.ts passes unchanged, and
no traversal figure moved. One standing figure in the wider
suite moved, for a named cause, recomputed independently
rather than re-pinned in silence: staffing.test.ts's
multi-broker payroll scenario now steps a week in which the
hire (Lillian Cho) works the account seated in her book
(Henry Fjord's, hand-funded at $1,000 for the scenario) —
one buy, 2 shares of Apex & Lakes Railway at 87⅝, whose
commission the account's own trade entry states at $0.40.
The payroll's own figures stand untouched (salaries paid
$21.66, the entry's words, the owing at zero); the week's
cash stands at 1000500 − 2166 + 40 = 998374, and the hire's
period tally carries the 40 into the next settlement. The
test now asserts the moved figures with the cause written
beside them.

## Verification

- New suite src/engine/brokerAutonomy.test.ts: 9 tests —
  activity in a played game (orders, accrual, the named
  notice); determinism entire and across a save restored at
  the door mid-run; idempotency by morning; closed accounts
  never worked and mandate accounts never worked; the
  pending-slip deference; the firm book untouched until
  assigned, worked and named under assignment, and still
  after standing down; a soured holding's sale at the
  player's own commission to the cent (two controlled sales,
  the player's door replayed by hand on the same morning
  leaving the same book and the same commissions); the save
  door's field-for-field seating; and the head broker's book
  never worked.
- Full suite, file by file on this VM: **312 passed, 0
  failed** (303 standing + 9 new), including staffing at
  23/23 with the amended payroll scenario.
- Typecheck clean; production build (tsc + vite build)
  clean.
