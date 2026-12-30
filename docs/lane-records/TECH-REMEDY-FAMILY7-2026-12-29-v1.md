# Tech Remedy Family 7 — The Reading Machine, Built (Dec 29, 2026)

Gregory's ruling (Tech Remedy Walk, Family 7): build what the
node's face already promises — the assistant's briefing gains
the machine's readings, a summary standing beside the morning's
paper items, each with the documents it read named beside it,
per seat as registered.

## What was built

- **The first pass itself** (src/engine/readingMachine.ts):
  `getReadingMachineReadings(data, state)` deals the morning's
  readings to the desks whose seats stand. A reading carries
  the document named at its head, the machine's summary, the
  morning it stands on, and where the document stands — the
  Morning Paper, the exchange's bulletin, or the company's
  filing on the register — so the checking the face promises
  can actually be done.
- **The briefing surface**: the Assistant Drawer's Today's
  Desk gains "The Reading Machine's First Pass" beneath the
  briefing, grouped by desk ("At Your Desk" / "At <Name>'s
  Desk"), each reading with its document named beside it and
  its standing place stated under it. The assistant presents
  the readings as the machine made them and executes nothing
  (Decision 97 stands untouched).
- **The load**: the news deck's per-dispatch `companies` now
  survive the load onto `NewsItem` — the loaded type dropped
  them, as it once dropped the descriptions' citations, and a
  company dispatch can only be read at the right desk when
  the name survives.

## Settlements (each named, per the commission)

1. **The morning's documents** are the documents the packs'
   record dates to the morning — the week that closed with
   the standing Saturday: the paper's new dispatches, the
   exchange's bulletins, and the companies' filings on the
   register. The company descriptions stand one to a company
   for an era, dated to no morning, so they are not a
   morning's documents and the machine does not read them.
2. **A summary is the record's own words.** A dispatch or a
   bulletin is read at its first sentence; a filing is read
   at the register's own note for it. No sentence is composed
   in the engine; where a morning carries nothing for the
   machine to read, it is honestly silent.
3. **A desk's pile** is the morning's documents touching the
   book that stands at that desk: the firm's own holdings at
   the head broker's desk, and at every desk the holdings of
   the open accounts standing in that broker's book — key
   clients and circle members alike, under the one seating
   discipline. A document touching two books is read at the
   first desk in roster order whose book it touches; a market
   dispatch or bulletin, naming no company, stands in the
   head broker's pile; a document touching no book the house
   carries is not read — the machine reads the house's paper,
   not the whole street's. The pooled book carries no
   per-company holdings, so it seats no documents.
4. **Seats stand at desks in roster order**, the head desk
   first (Decisions 190, 222). A desk beyond the seats reads
   nothing: its pile stands in the paper and on the register,
   unread by the machine.
5. **No save field was added.** The readings derive from the
   standing record at the morning asked — the week's window
   (the previous Saturday, the standing Saturday], the
   standing books, the standing seats — so a save written
   before this build gains the readings entire at the door,
   with nothing to seat and nothing to prove field-for-field.
6. **The Morning Paper modal stands untouched** (Family 2's
   surface); the readings stand beside the morning's paper
   items in the briefing, where the assistant's checking
   belongs.

## Proofs

Seven new proofs in src/engine/readingMachine.test.ts, all
standing on the packs' own record: the Harbor Payments
dispatch of Jul 13, 2024 read at the head desk with its
document named and its summary the body's own first sentence;
nothing prepared where no seat stands; the Harbor Payments
cash dividend filing of Dec 9, 2023 read at the register's own
note, named by company and kind; a seatless second desk's pile
(the MCK Records dispatch of Sep 14, 2024, over a client
account seated there) unread at one seat and read at that desk
when the second seat stands; honest silence where the
morning's documents touch no book; a played morning — the seat
taken at the catalog on Jul 6, 2024, the week advanced, the
pass prepared on Jul 13; and the readings standing in the
Assistant Drawer's source.

Suite: the seven new proofs green, and green file by file in
the isolated worktree — accessibility 5, bugSweepSurfaces 10,
brokerAutonomy 9, capacity 7, capitalTest 11,
clientBookOrders 1, encyclopedia 16, firstLayer 8 (the
sentence scan timed out once at 38 seconds against its
30-second limit under load and passed on retry at 25.8
seconds: the Dec 28 flake's signature, no assertion failing).
Typecheck clean; the production build clean. The
traversal-heavy files could not all be brought home on this
machine that evening — eleven sibling worktrees were building
at once, one diagnostic rerun was killed for memory, and
eraClose's one completed local run reported 3 failed and 2
passed with its failures in the long traversal tests during
the same load window — so the full suite's verdict stands
with CI, the lane's combined seat, and the merge waited on
it: all three checks green on the rebased head (typecheck,
unit-tests at 2 minutes 44 seconds, build — the full suite
passing unloaded, eraClose among it, which settles its local
failures as the load artifacts they stood among). Standing figures moved: none in any locally
completed file.

## The build

Branch feat/tech-remedy-family7 into develop, PR #29,
merged into develop on green CI (merge commit 72097b1). Built and verified in an
isolated worktree: the lane's shared working tree carried
sibling families' uncommitted work while this build ran, and
none of it was touched — this family's change set stands
alone in its diff (the engine module and its tests, the news
load, the drawer section, and its styles). The first worktree
stood in /tmp and was lost when /tmp was wiped mid-run; the
change set was re-proven entire in a second worktree under
the workspace before it was committed, and the diff there
matched the first proof's exactly.
