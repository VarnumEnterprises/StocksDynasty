# Capstone Build 1 — The Assistant's Report (Dec 29, 2026)

Gregory's directive (ASSISTANT-REPORT-DIRECTIVE-2026-12-29-v1.md):
"Each round (week/month) should start with a summary report
and recommendations summarized by players assistant. Their
reports should improve and become more useful/detailed as
tech advances." Gregory set the timing the same day: the
report builds as the capstone, after the eleven remedy
families land. Built on develop as it stood with all eleven
in. PR #42 into develop; merged on green CI. Main untouched.
One merge resolution en route: develop carried PR #40 (the
standing-alone strikes) and PR #41 (the Decision 263 brief)
in while this build stood in flight — the only conflict was
the lane-records INDEX, resolved keeping both sides entire,
with the count reconciled at 229 and Family 1's report row,
which stood in the directory without one, seated in its
place.

## What stands

A new engine module, `src/engine/assistantReport.ts`,
exports `getAssistantReport(data, state)`: her report for
the morning the house stands on, derived entire from the
standing record — the same on every reading of the same
morning, and unchanged across a save's serialization and
restore (both proven). No save field was added: like the
reading machine's readings, the report derives at the
morning asked, so a save written before this build gains
it entire at the door.

The report carries four parts:

- **The summary** — the house's standing from the paper and
  the books alone: cash, holdings at the week's standings,
  net worth; the Morning Paper's dispatches for the week
  and the market's mood as the paper reads it; the work
  standing waiting in the message tray. This floor stands
  on every morning, in every era, from 1926.
- **The month's ledger** — on the monthly form only (below).
- **The depth lines** — each read off a finished remedy
  surface, present only while its technology stands.
- **Her recommendations** — stated rules over the records,
  spoken only while their conditions stand.

## Settlements

- **The seat, against Decision 83.** Every step still opens
  with the newspaper; the paper remains the round's first
  surface and nothing moves it. The report stands where her
  briefing has always stood — in the Assistant Drawer, at
  the head of Today's Desk, the first thing her desk shows
  after the paper. The drawer's standing quote and slip
  figures stand untouched below it.
- **The two forms.** The weekly report stands on every
  morning. The monthly form is the fuller one: on a morning
  whose step crossed a month's boundary — the monthly
  settlement struck in that step — the report also carries
  the closed month's ledger, read off the history's own
  entries dated inside it (dividends taken in, client
  commissions, salaries paid, trades settled on the firm's
  own book), with the bookkeeping book's closings count
  beside it. The form is read off the two mornings the
  state itself carries (previousDate against currentDate);
  the report keeps no clock of its own.
- **The depth, technology by technology.** The head desk's
  screen line and, where a Bloomberg terminal serves it,
  the wire's news and message counts (Family 1's
  deskScreens). The reading machine's readings, counted,
  with up to four documents named and the rest counted
  (Family 7). The Street's collected estimates beside the
  firm's own holdings, in the folio's own line, up to three
  names (Research Distribution, Family 9). The relationship
  system's coverage — how many clients' whole records stand
  at hand — and each household's combined standing, up to
  three households (Family 9). The client portal's standing
  line, entire (Family 9). The clients' wire accounts
  standing open on the connection (Decision 189, behind the
  firm's own website since Family 9). Electronic mail's
  within-week word (Family 6). A technology not held leaves
  its line simply absent — never a placeholder, never an
  advertisement for the node. Both directions are proven
  for the reading machine and for Research Distribution.
- **Her recommendations — the six rules.** In the order the
  report lays them down: (1) an election standing unworked
  on a venture holding (Decision 113's pending stage) —
  answer it; (2) wages standing owing — payroll owing is
  the figure the bankruptcy judgment reads, settle it first;
  (3) an entry standing posted in error with its correction
  prepared — post it; (4) a firm holding standing soured at
  the brokers' own ruled fall (at or below four fifths of
  its cost, Decision 262's arithmetic read at the week's
  quote) — look hard at the name, at most two named; (5) a
  broker's book over capacity, or the pooled book over the
  staff's (Decision 34) — hire or move accounts before the
  month's judgment; (6) cash standing idle — a month and
  more into the game (dateIndex of 4 or beyond) with cash
  on hand more than twice the holdings' standing value.
  She prepares and recommends; she never executes, and
  every recommendation is the player's to refuse
  (Decision 97). No counsel is invented: each line is a
  reading of a record another book already keeps.
- **No standing figure moved.** The module only reads; no
  engine behavior, price, or settlement changed anywhere.

## Proofs

Eight new proofs in `src/engine/assistantReport.test.ts`:
the weekly report at a week's opening from the paper and
the books alone (no depth, no recommendations at the
founding); determinism across repeated readings and across
a save's serialization and restore; the monthly form
carrying January 1926's ledger in its own figures, and the
weekly form standing inside one month; the reading
machine's line present with a seat and absent without
(Harbor Payments' filing of Dec 9, 2023, named); the
estimates line present with Research Distribution and
absent without (a dividend-paying name of March 1985, First
Call named); the election recommendation standing while
Peru's election waits and silent once none stands; the
soured-holding recommendation at twice the standing value
and silent at it; idle cash silent at the founding and
spoken a month in; wages owing spoken at their figure.

Locally, file by file: the new file 8/8, readingMachine
7/7, wireWebsite 12/12, deskScreens 19/19, accessibility
5/5, bugSweepSurfaces 10/10 green; typecheck clean and the
production build stands. The peruElection file's four long
tests and the first-layer whole-tree scan timed out locally
on the 5,000 ms / 30,000 ms per-test limits under the day's
load — zero assertion failures, the standing pattern on
this machine; the combined suite is CI's seat, and the
merge waited on it.
