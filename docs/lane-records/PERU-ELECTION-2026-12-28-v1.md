# Peru's Election — Decision 113 (2026-12-28, v1)

The fourth build of the Dec 28, 2026 queue. Base: `develop` at
`fa9f7dc` (PR #16 merged, confirmed in the head before branching).
Branch: `feat/peru-election`. Landing form: pull request into
`develop`, unmerged by the builder; nothing pushed to `main` or
`develop`.

## What the record carries

The settled register record (public/data/era1-ventures.json,
`republic-of-peru`, catalog E1-05) carries the election entire,
on its final stage, dated **January 19, 1953** — an interim mark
at **$340** (`valueAfterCents` 34000) carrying an `election`:

> "The adjustment offer is effective this day. For the old
> dollar bonds, Peru offers new bonds bearing three percent
> from January 1, 1953, in exchange on a par-for-par basis; of
> the arrears of two decades, some ten percent is to be paid in
> non-interest-bearing scrip certificates, redeemed in annual
> installments over fifteen years from 1953, and the balance of
> the arrears is cancelled. The firm may surrender its bonds
> and take the new ones, or hold out and keep the old claim as
> it stands."

- **Taken branch:** `takenValueCents` **$4,500** — the desk's
  mark for the exchange — under the taken statement: the old
  bonds surrendered, the new three percent bonds standing in
  their place par for par, the arrears settled at a tenth in
  scrip, the holding standing "as a performing foreign credit
  on the new bonds' terms." The record books the exchange as
  this one mark and no cash line: no separate scrip installment
  schedule stands in the record, and none was invented.
- **Holdout branch — the road, stated exactly:** the stage's
  own statement: *"The firm holds out. The old bonds are kept,
  unexchanged; no service resumes on them under the plan, and
  the claim stands in the Ledger at its mark, in default, the
  election's window passed."* The stage lands at its own value,
  $340. **That is the whole of the holdout road the record
  carries**: the claim stands open at its $340 mark, in default,
  with no later stage, no resumption of service, and no
  recovery beyond it. Nothing was fabricated past it — no
  settlement, no figure, no closing. (The record's two earlier
  stages prepare the moment in the same voice: November 14,
  1951's agreement "signed and announced this day," and
  December 15, 1952's "the desk will present it as what it is:
  an election.")

Before this build, the stage landed automatically on its
holdout branch when its date crossed — the machinery stood
unbuilt, as the type comments recorded. The German records
settle automatically by stage, as they should; Peru's was the
one carried record whose settlement is a choice.

## The seat

- **Engine** (`offeringsAndVentures.ts`): the weekly venture
  reconcile no longer lands a stage carrying an election. When
  the stage's morning is crossed, the reconcile raises the
  election on the holding (`pendingElectionStageId`, a new
  optional field on `VentureHoldingRecord`) and the position
  waits; every later stage of the holding waits behind it.
  While the election stands, each week's notices name it
  standing; the week it arises, a notice presents it.
  `decideVentureCatalogElection` (wrapped as
  `decideVentureElection` in `marketEngine.ts`, the build's
  standing public seat) answers it: taking stands the holding
  at the record's $4,500 taken mark under the record's taken
  statement; holding out lands the stage as written at $340
  under its own statement. Either answer enters the stage in
  `landedStageIds`, clears the pending field, and writes the
  branch's statement to the Ledger at zero cash — the exchange
  is a mark, not a payment, on both branches.
- **The desk** (`NewIssuesVentureModal.tsx`, wired through
  `App.tsx`): a standing election stands at the head of the
  Venture Desk tab — the offer copy entire, the offer's
  effective date, the two branches at their marks, and Take
  the Adjustment / Hold Out buttons. Both holdings tables (the
  desk's and the Venture Ledger's) tag a holding whose
  election stands open, and its Next Stage column reads
  "Election Standing — Awaiting the Firm's Answer."
- **The dating:** the offer is dated Monday, January 19, 1953;
  the game clock stands only on Saturdays, and the stage is met
  on the first Saturday the clock stands on after it —
  **Saturday, January 24, 1953**, its meeting Saturday under
  Gregory's Dec 27, 2026 dating rule — by the reconcile's
  standing crossed-stage rule, the same road every dated stage
  travels. The record's stated date never changes.

## Proofs (peruElection.test.ts, 6 tests)

- **The record entire:** the stage's $340 holdout mark, the
  $4,500 taken mark, and the offer's terms (three percent from
  January 1, 1953, par-for-par; some ten percent of the arrears
  in non-interest-bearing scrip; the balance cancelled) asserted
  against the loaded register.
- **(a) Pending:** a firm that took the circular in September
  1927 and paid its closing that October reaches Saturday,
  January 24, 1953 with the election standing — the stage
  unlanded, the claim at $340, unsettled — and four further
  weekly steps settle nothing, the last week's notices naming
  the election standing.
- **(b) Taking:** the holding stands at $4,500 under the
  record's taken statement on the Ledger, no cash booked, the
  holding open on the new bonds' terms, carried forward under
  Ruling R-3's rule; the answer cannot be given twice.
- **(c) Holding out:** the stage lands as written — $340 under
  the record's own holdout statement, no cash booked — and a
  further month of weeks moves nothing on the claim and books
  no recovery.
- **(d) No holding, no election:** a firm that never took the
  obligation steps through February 1953 with no election
  notice, no holding, and the answer refused.
- **(e) The door:** a save in the pre-machinery shape — a Peru
  holding with no pending-election field anywhere on it —
  passes `ensureFullGameBooks` byte for byte, as does a founded
  save of the standing shape.
- **(f) The suite entire:** below.

## Verification

Typecheck clean; production build clean. Full suite file by
file on this VM (the Mini stands under Gregory's hold and was
not used): **232/232 across 15 files** — peruElection 6/6,
marketEngine 27/27, eraProgression 9/9 (the century traversal),
populationProvenance 11/11, capitalTest 10/10, capacity 7/7,
saves 14/14, socialBooks 37/37, staffing 17/17, characterLife
17/17, instruments 28/28, techTree 24/24, encyclopedia 15/15,
eraClose 5/5, accessibility 5/5. No standing test needed
updating — zero fallout. The PR's CI is the combined seat.

## Judgment calls

1. **The pending state rides the holding** as an optional
   `pendingElectionStageId`, beside `landedStageIds` — the
   election belongs to the holding, and the desk reads it off
   the holding's own seated record.
2. **The save door seats nothing for it.** There is nothing to
   reconstruct: in a save written before this build, a crossed
   election stage already landed on its holdout branch and
   stands as it landed (the door does not resurrect a decided
   past), and an uncrossed one raises its election when the
   reconcile reaches it. The field is therefore absent on old
   holdings and read as "no election standing," on the standing
   precedent of the capital test's book election; proof (e)
   covers the door byte for byte.
3. **The answer applies Ruling R-3's carry rule at the answer
   itself** (all stages landed, holding open, record carries →
   `carriedForward`), rather than leaving the flag to the next
   weekly reconcile, so the book reads consistently from the
   morning of the answer. The rule applied is the reconcile's
   own, unaltered.
4. **The taken branch books no scrip cash.** The record carries
   the scrip inside its taken statement and its one taken mark;
   staging fifteen years of installment cash would fabricate
   figures the record does not carry.
5. **A settled holding never raises the election** (the stage
   would land as an ordinary mark, the pre-build behavior). No
   record in the standing population can reach its election
   settled — Peru's election stage is its last, and the holding
   stands open from 1927 — so the guard is a formality, named
   here rather than left silent.
6. **Stages behind a standing election wait.** For Peru the
   election stage is the record's last, so the wait binds
   nothing in the standing population; it is the conservative
   reading of "the position unsettled until answered."

## Gaps named

- **The Desk Tray and the office's counts do not announce the
  election**; the presentation stands on the Venture Desk (the
  surface the brief named) and in the week's notices. A tray
  badge for a standing election is a surface decision for
  Gregory, not taken here.
- **The assistant does not speak the election.** The state-of-
  the-house answer carries no venture-election line; adding one
  is a voice decision, left named.
- **Saves that crossed January 1953 under the old build keep
  their landed holdout** (judgment call 2): their Peru claim
  stands at $340 as it landed, and no election is re-presented.
  That is the honest treatment of a decided past.
