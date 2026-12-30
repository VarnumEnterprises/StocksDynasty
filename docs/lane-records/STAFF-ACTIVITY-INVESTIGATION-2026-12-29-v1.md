# Staff Activity Investigation — Dec 29, 2026

Gregory's play report, on the Mac build (main a094add): "staff hired
do not actually seem to be making transactions or doing anything."

Read-only investigation of the TypeScript build, checked against
DESIGN-BRIEF-2026-12-26-v130.md and the Flutter reference
(flutter-reference, head 2469180). No code changed.

## The Short Answer

Gregory's observation is accurate as a description. A hired broker
never makes a transaction, brings an order, or takes any initiative
of his own — because no ruling ever gave him any. Every trade in the
game is the player's own act, by design (Decisions 20 and 97). What a
broker actually does in the build is passive and mostly invisible:
he holds the accounts the player seats with him, takes a third of
the commissions on the trades the player works on those accounts,
costs his salary every week, and sets the firm's capacity. Two
pieces the written design does promise are missing — Decision 34's
commission income from a growing pooled book, and any hiring at all
after Era 1 — and what little activity does run barely shows on any
surface a player watches.

## (a) What Staff Verifiably Do Today

1. **Cost salary, every week, per broker.** The weekly step settles
   payroll first (advanceOneWeek step 1, src/engine/marketEngine.ts)
   through settleWeeklyPayroll (src/engine/staffing.ts): each broker
   draws the era-keyed weekly salary (BROKER_PAY_RULES — $10 in
   1926 rising on the ruled line to $1,429.17 at 2025) plus one
   third of his own book's period commissions. What cash cannot
   cover stands owing on the broker's own line, in salary and share
   parts. Payroll owing alone is the bankruptcy trigger (Gregory's
   ruling, Dec 27, 2026), and at a judgment each broker's owing
   becomes his own Decision 105 wage-priority claim.
2. **Hold books by attribution.** A key account, the pooled book,
   and each Inner Circle account names its broker (brokerId;
   the head broker where none is written). When a trade settles on
   an account, its commission accrues to the serving broker's
   period tally — accrueCommissionToBroker, called at exactly
   three doors: executeKeyClientTrade (src/engine/clientBook.ts),
   executeCircleMemberTrade (src/engine/socialBooks.ts), and the
   instruments desk's client fund trades (src/engine/instruments.ts).
   That tally is the whole of a broker's "own book" earnings: it
   moves only when a trade is worked on an account seated with him.
3. **Set the firm's capacity.** Headcount × 5 key clients and
   × 30 pooled clients is judged monthly (reconcileStaffingCapacity,
   advanceOneWeek step 4b; figures Gregory settled Dec 28, 2026):
   a broker over his key capacity serves strained — each of his
   open key clients takes Decision 94's tempered neglect, with the
   strain line written into the account's own history; the pooled
   book over capacity drifts (two clients a month at $300 a client,
   with the "Clients Drift Away" memorandum among the week's
   notices, naming the rival house that takes them where one
   stands seated, Decision 88); under capacity it grows by two.
4. **Carry the circle's strain reading.** A circle member's broker's
   combined book (key plus circle accounts) past the settled figure
   cools that member's regard at the monthly circle judgment, and a
   kept book warms it (circleBookStrainForBroker and
   reconcileCircleStep, src/engine/socialBooks.ts).
5. **Stand on the record.** Hiring writes a ledger event entry and
   a week notice; the payroll settlement writes one ledger entry a
   week, itemized by broker where a share stood. Brokers are
   counted in the era close record (brokerCountAtClose) and in the
   report card's House dimension (Decision 101).

## (b) What Staff Verifiably Never Do

- **Never initiate a trade.** Every trade door in the game — firm
  trades (executeFirmTrade), client trades (placeKeyClientTrade,
  executeKeyClientPendingOrder), circle trades
  (placeCircleMemberTrade), and the instruments desk's client
  trades — is invoked only from player handlers in src/App.tsx.
  No caller exists anywhere in the weekly chain.
- **Never bring an order.** The only client orders in the game are
  the eight hardcoded Era 1 signed slips of KEY_CLIENT_ORDER_SCHEDULE
  (src/engine/clientBook.ts, 1926–1934), issued by the clients on
  their dates no matter who serves them — and even those wait for
  the player's hand to execute (executeKeyClientPendingOrder), or
  expire unanswered at four weeks. No order schedule exists for
  Eras 2–9 at all.
- **Never trade for discretionary clients.** "Discretionary" in the
  build is a label, an explainer, and the absence of the mandate
  gate in executeKeyClientTrade. No discretionary auto-trading
  exists anywhere — checked in this build and in the Flutter
  reference alike.
- **The pooled book never trades and never earns.** It is an
  aggregate — a count, a fund total, a standing — moved only by
  the capacity judgment. No pooled holdings, orders, or
  commissions exist in either build.
- **A hire starts empty and stays empty until the player acts.**
  Accounts reach a broker's book only by the player's seating
  acts (seatKeyClient, seatPooledBook, seatCircleMemberBroker);
  new client arrivals join the head broker's book by default.
  A player who hires and simply plays on has bought a larger
  salary bill and more capacity, and nothing else moves.
- **Never leave, and cannot be hired after Era 1.** No dismissal
  exists (Gregory ruled dismissal and poaching out, Dec 27, 2026).
  The candidate pool is Era 1's alone (staffPoolStandsOn,
  ERA1_STAFF_POOL_LAST_DATE): in Eras 2–9 the hiring board stands
  empty and no broker can be hired at all.

## Surfaces — Where Staff Activity Could Show, and What Shows

- **The Ledger's Staffing tab** (src/components/modals/
  LedgerModal.tsx): the fullest surface — the roster, each
  broker's book served, his period commissions tally, his owing,
  the strain stated in words, the hiring board, and the seating
  controls. This is the one place a broker's earnings ever appear,
  as a bare figure.
- **The week's notices** (carried in the Morning Paper): the hire
  notice, and the monthly drift memorandum. Payroll makes no
  notice; strain on key clients makes no notice (it writes only
  into each client's own history); no notice ever reports a
  broker's work or earnings.
- **The assistant**: the Assistant Drawer's state-of-the-house
  answer states strain in words where a book stands over
  capacity. getAssistantBriefing (the office briefing line)
  carries nothing about staff at all.
- **The office**: hired brokers' names stand on the staff
  directory by the door, and the salary rail reads the firm's
  whole weekly salary bill. Nothing in the room moves, works, or
  reports for a broker.

## (c) What the Design Says — and What Is Unbuilt or Unwired

The design's own terms, from the brief:

- **Decision 34** (Dec 6, 2026): headcount caps the client book;
  "running over capacity strains service — trust falls and
  clients drift away — while spare capacity lets the pooled book
  grow **and brings in more commission income**." Built: the
  cap, the strain, the drift, the growth. **Unbuilt: the
  commission income.** The pooled book has no trading or
  commission machinery in this build or in the reference, so the
  benefit Decision 34 names for spare capacity never pays
  anything. This is the one clear place ruled behavior is
  missing.
- **Decision 93**: "A broker costs a modest era salary PLUS a
  share of the commissions on the accounts he serves. A broker
  who builds a fine book earns finely, costs more, and becomes
  worth poaching — and his book's clients feel his leaving."
  Built: the pay shape entire. The poaching and leaving half is
  **not a gap**: Gregory ruled dismissal and poaching out on
  Dec 27, 2026 (Decisions Walk Item 7), reversing that promise
  before it was ever built.
- **Decision 20**: the three client postures — and for
  discretionary clients, "**player** trades freely, client
  reacts to results." The actor the design names is the player.
- **Decision 97**: even the assistant "prepares, never
  executes." The player's hand is the game's only trading hand,
  everywhere, by ruling.
- **Decision 37**: the office's background staff are the visual
  for the hired brokers, changing over time. Built in part (the
  directory names); the room figures themselves belong to the
  deferred office art pass the brief records.

Two further thinness findings, named as such rather than as
broken rulings: the client order flow is one era's fixed
furniture (eight slips, Era 1 only), so in Eras 2–9 a broker's
book can earn only from trades the player personally works; and
the candidate pool standing Era 1-only means the staffing game
itself ends in 1936 — a population gap of the same family as
Decision 240's offering population, standing in both builds.

## (d) The Verdict

**Ruled design, with a surface gap on top of it, and one genuine
unbuilt piece.** Gregory's report does not describe a defect in
the trading machinery: staff passivity is the design as written
and as Gregory ruled it (Decisions 20, 93, 97; poaching and
dismissal ruled out Dec 27, 2026), and the Flutter reference —
the verification oracle — behaves identically in every
particular checked. Layered on that: (1) a **surface gap** —
the activity that does run (a broker's share earnings, strain,
drift) surfaces almost nowhere a player watches, so even a
correctly played staffing game reads as nothing happening;
(2) one **unbuilt ruled benefit** — Decision 34's commission
income from a growing pooled book; and (3) a **population gap**
— no hiring pool and no client order flow past Era 1. Any fix
is a design conversation first: giving brokers visible work of
their own (bringing orders, working discretionary books) would
be a new ruling, not a repair.
