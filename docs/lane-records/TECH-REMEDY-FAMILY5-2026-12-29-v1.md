# Tech Remedy Family 5 — The Telephones (Dec 29, 2026)

Gregory's rulings of Dec 29, 2026 (TECH-REMEDY-WALK-2026-12-29-v1,
Family 5; audit TECH-BENEFIT-AUDIT-2026-12-29-v1): the three
telephone items of the tech tree gain the benefits their
descriptions promise. Branch feat/tech-remedy-family5 off
develop (5133687); PR #34 into develop; main untouched.
Families 2, 3, 4, 7 and 9 landed on develop while this build
stood in flight, so develop was merged into the branch before
the landing: the one real meeting point — the client step's
signature, where Family 9's options and this family's tree now
ride side by side in ClientBookStepOptions — was resolved by
hand, and the merged tree re-verified (typecheck green;
telephones 14/14, marketEngine 30/30, brokerAutonomy 9/9,
clientBookOrders 1/1, and the landed families' own suites
green: wireWebsite 12/12, bookkeeping 18/18, roomFixtures
12/12, readingMachine 7/7, techRemedyFamily2 8/8).

## Item 1 — A Second Telephone Line + PBX Additional Trunk: the flow

**Settlement.** The week's signed order slips
(KEY_CLIENT_ORDER_SCHEDULE in clientBook.ts) are the telephone
flow — they are the book's only order generation, and no orders
were invented. Each slip-date week's capacity is the room's
lines × one slip per line per week (a design figure, seated in
code, never named on a player surface): the standing line every
room holds from the founding morning, plus one for the second
line held, plus one for the PBX trunk held. Slips group by
their own date inside a reconcile window, so a long window (the
save door's catch-up) judges each week by its own lines, exactly
as played weeks are judged. Taken slips seat exactly as before.
A turned-away slip seats nothing: the account takes the conduct
law's neglect, the refusal is written into the account's own
history, and the slip's morning stands as the last order the
client issued.

**Where a turned-away order lands.** The pooled-drift /
rival-inheritance road (Decision 88) is the standing road, and
the build uses it: the client step returns the turned-away
records, and the weekly chain names the inheriting house on
that road under a new inheritance kind, "telephoneTurnedAway"
(occasion line "A Telephone Order Turned Away" on the rivals
page), with a notice naming the house — or "another house",
unnamed, when no rival stands seated.

**Visibility.** A week with telephone arrivals states its calls
in the week's notices: how many came, and any turned away,
named with their clients.

**The honest limit.** In the shipped schedule no week sends two
slips, so in the data as it stands the standing line carries the
flow entire and the cap binds only in denser weeks. The cap, the
raise, and the turned-away consequences are proven at the flow
decision and at the step's own application
(applyTurnedAwaySlip, exported for the proofs), on real slips
and a real book.

## Item 2 — Trading Turrets and the Squawk Box: the heard word

**Settlement of "reach every book."** The word travels, never
the order. A slipped order still seats on its own account, and
counsel still stands on its member's page for the player's
hand; what a turret seat carries room-wide is the *word* of the
call — the names it names. The week's heard names are the
circle's standing counsel (unfollowed, unexpired; an inverted
counsel heard as its warning) and the names and sides of the
week's taken slips, gathered in telephones.ts
(heardCallNames). Turret seats stand on desks in roster order,
the head broker's desk first (Decisions 190/222): a broker
whose desk holds a seat hears; a broker past the seats does
not. In the brokers' own weekly work (Decision 262), a hearing
broker deals heard buy-names as his own tier — behind the
account's own names and the firm book's, ahead of the open
board — and never buys a name the room heard shunned that week
(a warned name, or a name under a taken sell slip). A broker
without a seat deals exactly as before. A buy settled from the
heard tier adds a squawk-box sentence to the broker's week
notice, naming the name the room heard.

## Item 3 — Recorded Telephone Lines: disputed orders

**The record.** Every client trade settles through one door
(executeKeyClientTrade); that door now also seats the account's
last settled trade — company, side, shares, principal,
commission, and basis, at the trade's own figures — as an
optional field (lastSettledTrade) that reads as nothing
disputable where it stands absent, so a pre-build save passes
the save door field for field and gains the record only when a
trade settles. Only the last trade per account stands
disputable; the older book is settled history.

**The event.** Disputes enter play only on or after the
recorded-lines node's own register morning (1998-08-17, read
from the register, never hard-coded), as a new weekly step 4d
after broker autonomy. The roll is seeded —
variationHash(seed | order-dispute | trade | week), one week
in six (a design figure), inside 28 days of the trade, open
accounts only, one settlement per trade ever. The client swears
the order was for half the shares (rounded down; on one share,
that it was never his).

**With the lines recorded,** the tape settles it: the trade
stands, no money moves, the client's regard holds, and the
settlement is written into the account's history and the week's
notices. **Without,** the firm makes the client whole on the
excess at the trade's own figures, pro rata in the book's
half-up rounding: on a buy, the disputed shares (capped at the
shares still standing) move onto the firm book at their
principal and the client is repaid their principal and
commission, including the commission share on any excess beyond
the shares still standing; on a sell, the firm buys the excess
back at the week's standing price, restores them at the order's
basis, and the client repays the excess net proceeds, capped at
the account's cash. The standing takes the conduct law's
neglect without the tape. Money moves only between the client's
account and the firm (Decision 98); the original trade's
commission tallies and payroll shares stand as settled history
and are never clawed back.

## The fax overlap

Family 3's fax ruling works the same postal and document-timing
machinery from the other side (paper arriving the morning it is
sent). Family 5 was built to the documents' timing as it stands
today; the telephone flow turns on the slip schedule and the
room's lines, not on document delivery, so no machinery is
shared and no branch coordination was needed. Named here as
the commission asked.

## Proofs

src/engine/telephones.test.ts, 14 tests: the line count and
the capacity, capped at the standing line and raised by the
second line and the trunk; a played week taking its call on the
standing line and saying so; a slip turned away whole (no
seating, neglect, the refusal on the account's record); turret
seats by desk; the room's word gathered (counsel, slips,
warnings apart, a followed counsel leaving the word); a hearing
broker dealing the heard name and an unseated broker dealing as
before; the era gate (no disputes before 1998-08-17); the tape
settling a dispute with no money moved and regard held; a
disputed buy and a disputed sell made whole without the tape,
at the trade's own figures; the window closing; an account
with no settled-trade record disputing nothing; and the save
door adding nothing to a pre-build save while a door-settled
trade seats the record with the trade's own figures.

## Standing figures

No standing figure moved. The suite stands at 326 tests
(312 standing + this family's 14). Run file by file on this
machine, every functional test passed; the only failures were
six timeouts on the long century traversals and the
first-layer tree scan under this machine's load — zero
assertion failures — and the combined seat is CI on the pull
request. marketEngine's long traversals passed entire at the
raised timeout (30/30), including every standing cash and
payroll figure the client step feeds.

## Flags

- The shared main checkout (ts/repo) carries interleaved
  uncommitted work from the parallel family builds, including
  this family's earliest hunks in clientBook.ts, marketEngine.ts
  and types.ts, which were re-applied clean in this family's own
  worktree (ts/repo-f5) off develop. The main checkout's
  uncommitted state wants coordination before anything is
  committed there; this branch touches none of it.
- An earlier worktree of this branch stood in /tmp and was lost
  when the service restarted and cleared /tmp; every edit was
  re-applied from scratch in ts/repo-f5. Nothing was lost but
  time.
- The first WIP commit carried the worktree's node_modules
  symlink into the branch; CI's install refused it (ENOTDIR)
  and the symlink was removed from the branch before the
  landing. The local symlink stands; only the branch is clean.
