# Tech Remedy Family 1 — The Quotation Screens (Dec 29, 2026)

**Build:** branch `feat/tech-remedy-family1` off develop c2c7d77 ·
PR #37 · merged into develop at a6dbe0f (Dec 29, 2026, 8:57 PM ET) ·
suite 331 tests (312 standing + 19 new) · CI green entire —
typecheck, unit-tests, and build all passing on the merged tree
(run 52658346527). No standing figure moved in this build.

Gregory's four Family 1 rulings (TECH-REMEDY-WALK-2026-12-29-v1),
built entire. All four readings live in one new engine module,
`src/engine/deskScreens.ts`, and every one of them derives from
the standing books — the tree's holdings, the roster, the client
book, the circle, the rivals, the firm history. **This build
seats no save field of its own**: a save written before the
rulings stood reads every derivation entire at the door, proven
in the new test file across `ensureFullGameBooks`.

## The settlements

1. **A Larger Quotations Board — the measure and the slate.**
   The board chalks the firm's own names only: firm holdings
   first, then watched names, each tier in the listed order,
   cut at **eight** standing and **fourteen** enlarged
   (Gregory's figures; the board family's note and the node's
   own description now carry eight in place of the superseded
   twelve). *Watched* seats as the names standing in the firm's
   open key client accounts — no watch list stands in the game,
   and the client book's holdings are the names the house keeps
   on its board for its clients' sake. Where the firm's own
   names run short of the measure, the board stands short; the
   full tradable list stands through the Trading Floor door, as
   the board law has always seated it. And the slate itself
   grows: the room layout now carries two board bounds (the
   enlarged slate wider and taller on the wall, clear of the
   calendar and the dome, its foot above the desk horizon), the
   office reads them through `boardBoundsFor` keyed to the
   holding. The seating itself reads the engine's own
   constants — `BOARD_NAMES_STANDING` and
   `BOARD_NAMES_ENLARGED` in `deskScreens.ts`; the layout's
   bounds carry the same figures on their `maxRows` fields,
   and a test pins the layout's figures to the engine's
   constants so the two records cannot drift apart.

2. **Teleregister — interim currency.** One reading governs
   both ruled surfaces: `quotationDateFor` — with the board
   held, the week's standing the morning it prints (the current
   morning, read at once when the week turns); without it, the
   Saturday close (the morning the state came from; on the
   founding morning, the founding morning itself). The office
   board and the trade folio's quoted-issues list read prices,
   changes, and units at that morning; the folio's subtitle
   names the reading ("Quotations Kept Current By Wire" /
   "Saturday Closing Quotations"). **Orders settle on the floor
   at the week's standing, as every settlement in the game
   does** — the currency governs what the quotation surfaces
   read, never what an order fills at; the desk line's last
   sale (below) reads that same floor standing, so no face
   shows a price it will not honor. A name that lists in the
   current week stands unquoted ("—") on the hand-chalked
   reading until its first close chalks. The full
   open/high/low line is NOT in this build: it waits on the
   pack fields the Data lane has logged as a future need
   (FUTURE-NEED-WEEKLY-OHL-2026-12-29-v1). The ticker tape
   stands outside the ruling's two surfaces and keeps its
   Saturday-closing reading, as its own subtitle states.

3. **Desk screens — the shared shape with seats.** Desks stand
   in roster order (head desk first, then each hire's — the
   room's own seat order, Decisions 190/222). Held screens seat
   desks in the register's standing order — Trans-Video,
   Quotron, then the standing desk-form chain in its own order
   (workstation or Bloomberg; the desk-form law lets only one
   form stand) — one screen to a desk, **a screen past the
   room's last desk seating nothing** (proven: a third
   workstation with two brokers seats no third desk). The
   fuller desk line (`deskLineFor`) carries the book of the
   day — the week's settled business on that desk's own book:
   the firm's history for the head desk; a hire's accounts'
   histories plus his own hand's week from the Decision 262
   activity record — and the client's standing: the desk's open
   key clients with the client book's standing word and figure,
   and the pooled book where it stands in the desk's book.
   **Whose desk the player's folio is:** the head desk's — the
   trade folio carries the head desk's line with two elements
   of its own (the last sale of the selected name at the
   floor's standing, and the head desk's clients in that name).
   **A hire's desk face** stands in the Ledger's Staffing tab,
   under his name beside his own work — the roster's standing
   record, the surface that already carries his book, his pay,
   and his assignment.

4. **Bloomberg — the wire at the desk.** A Bloomberg-seated
   desk's line carries the wire besides: the week's news as it
   lands (the deck's items dated in the week ending this
   morning, newest first, capped at five) and the Street's
   messages — the circle's counsel standing unfollowed on the
   book, in the counsel's own words, and the rival houses'
   occasions named in the week, read off the inheritance
   ledger in its own phrasing (the occasion lines now stand in
   `socialBooks.ts` as `rivalInheritanceOccasionLine`, and the
   rivals folio reads the same export, so the street speaks
   with one voice). At a plain screen's desk the wire fields
   stand empty and no wire block renders. No new content stream
   stands anywhere: every wire line is a reading of a record
   another book already keeps.

## Judgment calls named

- **Watched names** seat as client-book holdings (no watch
  list exists in the game to read).
- **The Teleregister's currency is a reading, not a
  settlement**: execution prices never move; only the two
  ruled surfaces' quotation morning moves.
- **Seat order across chains** follows the register's standing
  order (the early screens before the desk-form chains), so a
  Quotron standing beside a first Bloomberg seats the head
  desk plain and the next desk wired — proven as ruled, named
  here because the register seats the chains side by side.
- The board family's note and the enlargement's description
  were amended to Gregory's eight; the workstation and
  Bloomberg descriptions' "on the head desk" phrasing stands
  as the register's era flavor — the seat law Gregory ruled
  governs the seating, and the descriptions were left as
  written rather than rewritten wholesale.

## The landing (merges with the sibling families)

Develop moved under this build twice — Families 2–10 landed
while it ran, then Family 11 while it waited — and the branch
took develop in twice. The compositions, both families standing
entire:

- **The folio's list reads Family 2's tape print at Family 1's
  quotation date.** Family 2 (the Ticker Chain) gave the folio
  the tape's printed price, with the tape's own lateness; this
  family's currency settles which morning's print the folio
  reads — the morning it prints with the board held, the
  Saturday close without. The desk line's own quote keeps the
  true standing at the morning itself, as built (a screen's
  feed is fresher than the tape by the game's own law).
- **The street speaks with one voice for five occasions.**
  Family 7's telephone inheritance (`telephoneTurnedAway`)
  joined the shared occasion phrasing in `socialBooks.ts`; the
  rivals folio reads all five kinds from the one export.
- One staging slip of this build's own making: the first merge
  commit was staged before a two-line import restoration was
  re-added, and CI's typecheck caught it in the open — the fix
  stands as its own commit (af3b843), named there. Local suite
  on this VM ran file by file under the sibling builds'
  concurrent load: every local failure was a per-test timeout
  in a whole-tree or whole-century scan, the identical timeout
  proven on the pristine base tree, and each such file ran
  green on the merged tree when the load eased. CI is the
  combined seat and passed entire.

## Tree note (for the lane's coordination)

This build was executed in `ts/repo-f1`, a fresh clone, after
the shared tree `ts/repo` was found mid-build standing on
another family's branch (`feat/tech-remedy-family7`) with that
build's uncommitted work in it: a branch switch there had
restored the tracked files this build had first edited. The
shared tree was put back exactly as found (the one edit of
this build that had landed after the switch was reverted; this
build's two new files were moved out), and no file of the
other build was touched. The lane's parallel family builds
want one tree each, as the standing repo-f2…f9 copies already
suggest.
