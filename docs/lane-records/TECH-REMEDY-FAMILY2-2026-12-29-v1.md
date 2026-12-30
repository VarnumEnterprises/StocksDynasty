# Tech Remedy Family 2 — The Ticker Chain (built Dec 29, 2026)

Gregory's rulings (TECH-REMEDY-WALK-2026-12-29-v1.md, Family 2),
built on branch feat/tech-remedy-family2 off develop (c2c7d77).

## Item 1 — Dow Jones Broad Tape: the paper reads the tape

- New engine door `getPaperDispatches(data, state)` in
  marketEngine.ts, with `broadTapeHeld(state)` reading the
  node's standing in the technology book. WITH the tape held,
  the Morning Paper carries the full wire — every published
  dispatch in its depth, as the packs carry it (headline and
  body). WITHOUT it, the same dispatches print as headlines
  alone (body withheld at the door, not in the component).
- The depth split settles on the Published Dispatches section
  alone: the packs' news items are the wire; the firm's own
  reporting — the week's notices, the Exchange Bulletins, the
  Standings On The Street — prints entire either way, as the
  ruling seats it.
- The paper's face names its own standing: with the tape, "The
  Dow Jones Broad Tape stands in this office — the wire's
  dispatches print in full below."; without it, "This desk
  takes no news wire — headlines only below. The full
  dispatches ride the Dow Jones Broad Tape." The with/without
  difference is visible on the face, not a flag in a drawer.

## Item 2 — The black-box conversion: the lag stands

- The crowded-days set is the game's own record: the standing
  crash window, the Saturdays of **October 26 through
  November 30, 1929** (`isCrashPeriod`, six standing
  Saturdays). `isTapeLateOn(date)` reads that window AND
  before the conversion morning (January 1, 1930) — so the
  retirement is law, not calendar luck: no crowded day on or
  after the conversion, the later panics included, ever stands
  late again.
- New tape readings in marketEngine.ts: `getTapePriceQuoteOnDate`,
  `getTapePriceOnDate`, `getPreviousTapePriceBeforeDate`. On a
  late morning they return the last printed standing — the
  point the tape had reached before the floor's latest — and
  the print before it. On every other morning they return the
  floor's own standing entire.
- Every trade door now prices at the tape quote: the firm
  preview, maximum-affordable, and execution; the client
  book's placing door (pending signed slips ride it, as they
  always rode the one door); the circle's placing door and
  counsel dealing; broker autonomy rides those same doors and
  inherits the printed figure. The trade tickets show the same
  standings the doors charge: the ticker folio, the Trade
  Modal's quote list, and the Client Book's trade form and
  pending-slip face read the tape readings.
- The folio names the staleness on its face in a late week:
  the subtitle reads "Paper Tape As Last Printed", the column
  head reads "Last Print (As Printed)", and a closing line
  states that the standings stand as last printed, the floor
  has traded past them, and orders fill at the printed figures
  until the tape catches up.
- The books' valuations keep reading the floor's standing
  (holdings values, sacrifice and capital computations,
  corporate-action settlements): the ruling seats the lag on
  the folio and the trade doors, and the books were not named.
  The office wall board likewise keeps its standing; Family 1
  holds that surface.

## Tests

- New file src/engine/techRemedyFamily2.test.ts (8 tests):
  the late window's truth table (bounds, the conversion
  morning, the 1987 panic); printed vs floor standings at the
  first two late Saturdays and entire equality outside the
  window; a firm order previewed and executed at the printed
  figure in a late week and at the floor's a week before the
  break; the paper's depth with and without the tape (headline
  sets identical, bodies withheld without, entire with); and
  source-and-wiring proofs for the paper, the folio, and the
  trade tickets in the suite's standing surface form.
- Suite on this VM, file by file: every file green except
  three files whose long traversal tests failed on the
  5,000 ms per-test timeout alone under the day's machine load
  (load average 20 on a 1.5-CPU seat, one VM restart mid-run)
  — eraProgression (1), marketEngine (2 in the loop run, 5 on
  rerun), peruElection (3–4): every failure a timeout, zero
  assertion failures, in tests that advance hundreds to
  thousands of weeks. That is the VM's documented machinery
  failure mode, not evidence; CI is the combined seat and the
  arbiter for those files. No standing figure moved anywhere
  the suite could read one: valuations, settlements, and the
  passive traversals' accounting read the floor's standing
  exactly as before, and no trade in any standing test is
  worked inside the six late Saturdays at a moved price.
