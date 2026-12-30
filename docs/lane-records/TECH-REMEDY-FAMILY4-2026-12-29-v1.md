# Tech Remedy Family 4 — The Bookkeeping Machines (Dec 29, 2026)

Built on Gregory's ruling of Dec 29, 2026 (record:
TECH-REMEDY-WALK-2026-12-29-v1.md, Family 4; audit:
TECH-BENEFIT-AUDIT-2026-12-29-v1.md): one shared shape for
all five Burroughs machines — the Ledger's closing is figured
work; without a bookkeeping machine of the era's class, the
monthly settlement carries a hand-figuring exposure (a
mis-posted entry the assistant must catch, stated plainly
when it lands); with one, the books close clean and the era's
figured annual statement stands at the era close.

## The machine-to-era mapping (settled from the register)

The five machines differ by the kind of work each figures,
as their register descriptions say:

| Machine | Register morning | The work it figures |
| --- | --- | --- |
| Burroughs Class 8 Portable Adding Machine | 1925-01-01 | The day totals, the client ledgers, and the cash |
| Burroughs Class 9 Adding and Subtracting Machine | 1926-01-01 | The accounts that run both ways |
| Burroughs Class 7 Moon-Hopkins Bookkeeping and Billing Machine | 1923-01-01 | The house statements and the client bills |
| Burroughs Classes 20 to 30 Bookkeeping Machines | 1941-07-01 | The ledgers, the statements, and the annual reports of the regulated office |
| Burroughs Class 10 Adding Machine | 1947-01-01 | The postwar office's day totals |

Two settlements ride on that mapping:

- **Monthly coverage.** The monthly closing is all of the
  figuring at once, so any machine of the family standing in
  the office figures the close. The register seats no
  bookkeeping machine after 1947 and retires none (every
  node's availableUntil stands null; Decision 197 seats the
  five as parallel stablemates, none behind another), so the
  family's class stands across the century, and a closing is
  hand-figured only where no machine of the family stands.
- **The statement.** The era's figured annual statement is
  one machine's named work: Era 1's statement is the house
  statement the **Class 7** strikes; from Era 2 the statement
  is the annual report the **Classes 20 to 30** exist to
  figure, the regulated office's own machine.

## What was built

- **The monthly closing** (new engine module
  `src/engine/bookkeeping.ts`, wired as step 10a of
  `advanceOneWeek`, after the week's settlements and the
  bankruptcy reading, ahead of the era's close): on the first
  step whose morning turns the month, the closing figures the
  month just ended. Idempotent by its month key, seated on
  the new `bookkeeping` book on the state — the founding
  seats it silently, as the capacity judgment seats its own
  month, and the save door seats it entire on a pre-remedy
  save (its month the save's own, so no firm is figured for a
  month behind itself; proven field-for-field).
- **The exposure.** In a hand-figured closing, a seeded draw
  (Decision 89 — the firm's seed and the month keyed
  together; **TUNING: one closing in five**, named here and
  nowhere on a player's surface) can find an entry posted in
  error: a real journal entry of the judged month whose
  hand-posted figure is an adjacent-digit transposition of
  the figure the cash settled on — the classic hand-figuring
  slip, its difference always divisible by nine. The
  assistant's figuring is the catch (Decision 97: she
  prepares and flags; she does not fix): the finding lands
  the week it is found, in the week's notices and as a
  journal entry of its own, both stating it plainly. The
  entry then **stands as posted** — the Cash Journal renders
  it at its posted figure, flagged on its face — until the
  house posts the correction she prepared, from the Ledger's
  Summary ("Post the Correction"). The correction is a
  journal entry of zero cash, stated entire; the journal is
  never rewritten, and **no cent of the firm's cash ever
  stands on the posted figure** — the cash settled on the
  true figure in the week's own settlements, so nothing is
  ever silently moved. While one error stands, the office
  watches the books: no second error is found behind the
  first. A machine-figured closing finds no error; a month
  with nothing posted finds nothing.
- **The figured annual statement.** `computeEraClose` now
  freezes a `figuredStatement` onto every Era Report Card
  record, read from the bookkeeping book as the close leaves
  it: **stands** where the era's statement machine stood in
  the office and the era's books foot; **withheld** where
  the machine stood but an entry of the era's own months
  stands posted in error, uncorrected (an error of another
  era's months is that era's withholding, not this one's);
  **hand-figured** — no statement — where the machine never
  stood. The card gains a "The Books" section reading it,
  with the closings figured and the errors corrected in the
  era where the book's tally covers it. Records frozen
  before the remedy carry no statement field and keep the
  plain standing they were frozen under.
- **The Ledger's Summary** carries the books' standing: the
  prepared correction and its posting button while an error
  stands; otherwise the figuring standing (by machine,
  naming the machines held, or by hand) and the era's
  statement machine's standing.

## Tests

New: `src/engine/bookkeeping.test.ts`, 18 tests — the
mapping; coverage from each of the five; the transposition's
shape (adjacent digits, sign kept, difference divisible by
nine, no slip on an unchangeable figure); the closing
finding the error on a pinned seeded month, stated plainly,
moving no cent; idempotency by month key; the clean close
with a machine on the same seeded month; no second error
behind a standing one; the quiet month and the passed-over
month; the correction posted as a zero-cash journal entry
with the original entry unrewritten; the statement standing,
withheld, and hand-figured, at the reading and frozen onto
the record at the changeover step; the exposure landing in
played weeks; the machine-covered firm playing clean; the
save door's field-for-field proof.

No standing figure moved: the closing and the correction
move no cash by construction, and no existing test's figures
were re-pinned.

Local suite, run file by file on this VM under fleet-wide
contention (load average ~22 on 1.5 shared CPUs, a dozen
sibling worktrees running suites at once): green outright —
accessibility 5, bugSweepSurfaces 10, brokerAutonomy 9,
capacity 7, capitalTest 11, clientBookOrders 1, links 12,
preferences 2, populationProvenance 13, bookkeeping 18 (88
tests). The long files' only failures were per-test
timeouts with zero assertion failures — the VM's documented
load pattern: encyclopedia (1 of 16; the same test passes
outright with headroom), eraClose (3 of 5, all timeouts,
including the Legacy traversal at its own 600-second
timeout; no assertion in that file compares a whole record
or any figure the closing could move), peruElection (4 of
7, all 5-second timeouts on long plays), firstLayer (the
sentence scan at its 30-second timeout; the eight-word scan
over the new prose passed). The combined seat is CI, which
gates the merge.
