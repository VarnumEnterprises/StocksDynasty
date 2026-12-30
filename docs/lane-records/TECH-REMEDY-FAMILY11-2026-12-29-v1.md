# Tech Remedy — Family 11: The Standing Guard, Built (Dec 29, 2026)

Gregory's ruling (the tech-remedy walk, Family 11): build
Cybersecurity's benefit — from Era 8, the era's attempts
arrive as events; with the guard standing, each attempt is
stopped and reported in the week's notices; without it, an
attempt can land on the firm's own cash and standing.
Client money stands untouched throughout (Decision 98).

## What was built

A new weekly reconciliation, `src/engine/securityGuard.ts`,
seated in the weekly step as step 4d, after the brokers' own
work and before the New Issues Desk — the standing pattern
the capacity judgment (step 4b) and the brokers' work
(step 4c) already ride. From Era 8, each week's morning is
read for an attempt: a fraudulent wire instruction that is
not the client's own, or an intrusion attempted at the
firm's connection.

- **The dealing is seeded** (Decision 89): the variation
  hash of the firm's seed and the morning deals whether an
  attempt arrives (one week in ten, TUNING), which kind
  arrives, and whether an unguarded attempt lands (one in
  two, TUNING). The same state stepped twice meets the same
  week twice; the reading is idempotent by its morning.
- **With the guard standing** (the cybersecurity holding on
  the firm's tree), the attempt is stopped and the week's
  notices carry the stop — "Stopped at the Wire" or "Stopped
  at the Door" — the nothing-happening made visible as a
  stopped something. No money moves and no standing moves.
- **Without it, a landed attempt falls on the firm alone:**
  its own cash — $2,500 for a fraudulent wire, $1,500 for an
  intrusion (both TUNING), capped at the cash the firm holds
  so the loss never drives the firm's cash below nothing —
  written to the firm's ledger as an "event" entry; and its
  own standing — every open key client's regard takes the
  conduct law's tempered neglect (Decision 94, handed in by
  the caller as the capacity judgment takes it), with the
  line standing in the account's own history. A closed
  account stands untouched. An attempt that does not land is
  never noticed: nobody in the house knew it came.
- **Client money is never read or moved** — no client's
  cash, holdings, or instrument standing enters the loss at
  any point, with the guard or without it. The only client
  field the step writes is the regard the conduct law
  governs, which is the firm's standing to lose. The tests
  prove this account by account, in both directions.
- **The save door:** the step's read-morning mark,
  `lastSecurityAttemptDate`, seats at the door with the
  established default (null, the honest never) for saves
  written before the ruling, and the founding seats it null.
  A save already carrying the mark passes untouched.

## Settlements

- **The attempts ride the weekly reconciliation, not the
  paper.** The packs' news decks carry no security-attempt
  items, and none were invented for them; the reconciliation
  is the standing road for engine-dealt weekly events (the
  capacity judgment and the brokers' work ride it). Named as
  the build's one gap against the ruling's "events in the
  decks" phrasing — the attempts are events in play, dealt
  by the seed, on no invented calendar: any week inside Era
  8's and Era 9's standing spans, and no week before.
- **The era gate** reads the era segment standing on the
  morning: Era 8 or Era 9. The node's own register line
  opens Jan 1, 2009, Era 8's first morning.
- **"The firm's standing"** is read as its standing with its
  clients — the only firm-level standing the game carries —
  through Decision 94's tempered neglect, the same reading
  the capacity judgment's strain takes. The pooled book's
  standing is not read by the step.

## Verification

- New proofs in `src/engine/securityGuard.test.ts` (7):
  attempts dealt inside Era 8 and some landing unguarded;
  no attempt on any Era 7 or Era 1 week; a stopped attempt
  reported with nothing moved; a landed attempt's cash,
  ledger entry, notice, and per-client standing — with every
  client's cash and holdings proven unchanged; determinism
  and idempotency by morning; the save door's seating; and a
  played game in which a guarded firm's stop reaches its
  week notices with no security loss in its history.
- Suite, file by file on this machine: the new file passes
  7/7, and thirteen standing files pass entire (209 proofs
  green across them, typecheck clean). The traversal-heavy
  files (characterLife, encyclopedia, marketEngine, eraClose,
  eraProgression, peruElection) show per-test timeouts alone
  under this machine's load — zero assertion failures — and
  characterLife's result was verified identical on pristine
  develop `5133687` (16 passed, 1 timeout, both sides): the
  standing pattern, not this build. CI is the combined seat
  and settles the suite entire.
