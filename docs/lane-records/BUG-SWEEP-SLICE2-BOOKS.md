# Bug Sweep — Slice 2 of 4: The Books (2026-12-28)

READ-ONLY audit of `src/engine/clientBook.ts`, `src/engine/socialBooks.ts`,
and `src/engine/offeringsAndVentures.ts` in the TypeScript build. Nothing
was fixed. The tree read stood on branch `feat/first-layer-audit` at
`97c68da` (the PR #20 head; develop's `c05313b` is its merge — content
identical). Suite standing 259/259 green; every finding below is in
territory the suite does not cover. Suspicions were settled with
temporary probe tests run against the real century data and deleted
afterward; `git status` stands clean at the close.

## Findings

### 1. Closed key-client accounts keep settling corporate actions forever — WRONG OUTCOME

- **Where:** `src/engine/clientBook.ts`, `reconcileClientBookStep`,
  step 3b (lines 660–676).
- **What is wrong:** Step 3b runs `applyActions` over every account's
  holdings with no `closedDate` guard. The neighbouring steps all guard:
  wires (3a) require the account open, order aging (3d) and new slips
  (3e) skip closed accounts, and the circle's own reconcile
  (`socialBooks.ts` step 1) skips closed members outright. The exit
  itself (3c) only stamps `closedDate` — it never liquidates the
  account's holdings — so a closed account's positions go on collecting
  cash dividends and delisting payouts indefinitely, each landing as a
  fresh entry in the closed account's history. `getTotalClientFundsCents`
  counts the stranded money as client funds.
- **Player-visible consequence:** an account the game has told the
  player is closed quietly keeps earning; its cash grows for the rest
  of the century with no surface explaining why, and any "client funds"
  total that reads the book is overstated by money no one can use.
- **Evidence:** probe against the real data — a Standard founding's
  first key client, account stamped closed 1926-01-02, holding 100
  Apex Lakes Railway: after advancing to 1926-03-20 the closed account
  held $37.25 of new cash and one dividend history entry (the Mar 13,
  1926 dividend, 298 eighths-of-cent per share × 100). Probe deleted
  after the run.

### 2. Roster allotments seat shares — and refunds land — into closed client accounts — WRONG OUTCOME

- **Where:** `src/engine/offeringsAndVentures.ts`,
  `reconcileNewIssuesStep` — the refund branch (lines ~729–756) and
  the roster seating branch (lines 758–815). Both find the client
  account by `bookKey` (`cIdx >= 0`) and move money or shares with no
  `closedDate` check. The take door itself
  (`decideOfferingAllotment`) refuses closed accounts; the settlement
  a week later does not.
- **What is wrong:** a client who takes an allotment on the offering
  morning and whose exit lands in the following week's client
  reconcile — which runs earlier in the same weekly step than the
  new-issues reconcile — has the shares seated into the now-closed
  account and the decision marked settled. The same hole refunds a
  withdrawn offering's money into a closed account.
- **Player-visible consequence:** shares (or refund cash) strand
  inside an account the player has been told is closed, compounding
  Finding 1: the seated shares then collect dividends there forever.
- **Evidence:** direct probe of `reconcileNewIssuesStep` with a taken
  client decision (1,000 shares at $13.00) and the account's
  `closedDate` set a week before first trading: result
  `settled=true`, holdings `{probe-co: 1000 shares}` in the closed
  account. Probe deleted after the run.

### 3. Begin Again checkpoint books are funded by the Era 1 wire schedule, 1926 history and all — WRONG OUTCOME (minor)

- **Where:** `src/engine/clientBook.ts`, `createKeyClientAccount`
  (line ~420): at any seating, every `SCHEDULED_CLIENT_WIRES` entry
  dated on or before `joinedDate` is applied as opening cash with its
  dated history entry. `seedClientBook`'s checkpoint form
  (`seatAllStanding`, used by every Begin Again re-founding) seats
  accounts with `joinedDate` at the checkpoint morning, so the whole
  1926–1928 wire schedule lands at once.
- **What is wrong:** the wire schedule is Era 1's founding furniture
  (dated, narrated opening wires). The later-era rosters reuse the
  same client ids (nine Era 1 ids stand in Era 2's roster, six in
  Eras 3–4, three in Era 5), so a re-founded book in any of those
  eras opens those accounts with the sum of their 1926 wires and a
  history whose funding entries predate the book itself.
- **Player-visible consequence:** probe — a firm re-founded
  Jan 2, 1937 seats Henry Fjord with $10,000 whose only funding
  history entry is dated **1926-03-06**, eleven years before the
  book opened, reading "Segregated wire received from Henry Fjord
  for utility purchases." Amounts are Era 1 amounts whatever the era.
- **Evidence:** probe via `createNewGame` with
  `openingDate: "1937-01-02"` against the real century data; output
  quoted above. Probe deleted after the run.

### 4. The "Open This Morning" offering notice is dated the Friday, not the meeting Saturday — COSMETIC

- **Where:** `src/engine/offeringsAndVentures.ts`,
  `reconcileNewIssuesStep`, lines 692–702.
- **What is wrong:** the arrival notice is dated
  `offering.offeringDate` and reads "New Issue Open This Morning on
  The New Issues Desk," but under the Dec 27, 2026 dating rule the
  desk opens on the meeting Saturday — both pack records are Friday
  offerings (Jun 7, 1996 and Jun 18, 2010), so the notice that
  arrives in Saturday's paper carries Friday's date while saying
  "this morning." The venture arrival notices beside it use the
  record's own date the same way, but theirs do not claim "this
  morning."
- **Player-visible consequence:** a one-day date mismatch on one
  notice per offering; nothing else reads the date.

## Unverified suspicions (reported as such; not reachable on today's data)

- **S1 — Election stranding after a data revision.** In
  `offeringsAndVentures.ts`, `reconcileVentureBookStep` blocks every
  later stage behind a standing `pendingElectionStageId`, and
  `decideVentureCatalogElection` can only answer an election whose
  stage the holding's record still carries. Stage ids are
  index-generated at normalization (`${id}-s${idx + 1}`), so if a
  future data revision reorders Peru's stages, an in-flight save's
  pending id could name a different, election-less stage: the
  election would be unanswerable and the holding unsettleable
  forever. Not reachable today — a holding carries its own record
  copy from the morning it was pledged, and Peru's election stands
  last in its record.
- **S2 — A roster offering with no first trading date can be taken
  and never settles.** `convertPackOffering` admits
  `firstTradingDate: null`; the standing reads "open" on the
  meeting Saturday without it, the take door accepts, and the
  reconcile's seating branch requires the date — so the decision
  would stand unsettled for the century with the subscription money
  out, while the standing line reads "lapsed." Both records in the
  standing population carry a first trading date; the hole is in
  the conversion's shape, not in today's data.

## Checked and cleared (no finding)

- **Urged lots survive the weekly crossing.** `applyActionsToBook`
  copies positions by spread, so `urgedShares`/`urgedCostCents`
  ride through; the rescale in `socialBooks.ts` step 1 reads the
  preserved values, and the delisting urged settlement reads the
  pre-crossing record as written.
- **Inheritances are applied, not just recorded.** The street's
  inheritance ledger is read by the Rivals modal and the Ledger
  modal; the pooled-drift naming in the capacity judgment writes
  through the same `recordRivalInheritance` door.
- **The decline door's missing meetable guard is not
  player-reachable.** `declineCircleMeeting` itself checks only
  membership, but the Inner Circle modal renders Decline only when
  the standing is meetable and not withdrawn.
- **Meenan's inversion lands exactly once.** His bank text is the
  warning; the offer carries `inverted`, and following heeds it
  (attention, no purchase) — the text is never also traded on. The
  composed-form inverted branch is unreachable today (the one ruled
  inversion has banks) and is written as such.
- **Counsel expiry cannot be outrun.** `followCircleCounsel` checks
  no expiry, but time moves only through the weekly step, whose
  reconcile lapses a counsel at its expiry morning and marks it
  ignored — no morning exists on which a stale counsel still stands
  unfollowed and unignored.
- **Era changeover carries the books soundly.** The client book
  persists across eras (only its `era` field turns in the step's
  assembly), so no re-seeding and no second helping of the wire
  schedule in normal play; the circle book turns by
  `turnCircleBookToEra` with members standing and introduction
  dealings closed, as its comment states. The circle step also
  reads the same step's settled client book (step 6b of
  `advanceOneWeek`), so the monthly strain reading is not a week
  stale.
- **Single-day venture windows are the ruled form.** Most catalog
  records stand `offerDate == closingDate`; the desk opens them on
  the meeting Saturday alone and the closing call lands the
  following week — Gregory's Dec 27, 2026 ruling working as
  designed, uniformly.
- **The Era 9 "never-closed" records create no money.** Their
  final outcome (equal to the ticket) lands Dec 15 and the closing
  call collects the ticket on Dec 31 — the order is odd, the net
  is zero.
- **Out-of-order register stages change no figure.** Two Era 3
  records list their fees stage before an earlier interim mark;
  landing follows register order, but the stages involved are
  marks and fees at standing values, and the reached-stage label
  is the only thing the order touches.
- **The order-slip overwrite cannot be reached.** Step 3e replaces
  a pending slip without aging it out, but the standing schedule's
  same-client slips stand at least ten months apart and a pending
  slip expires at four weeks.
- **Categories with nothing in them:** blocks play — none found;
  unwired ends — none found (every inheritance, threshold, and
  election state written by these books is read by an engine path
  or a surface).

## Counts

- Blocks play: 0
- Wrong outcome: 3 (Findings 1, 2, 3)
- Cosmetic: 1 (Finding 4)
- Unwired: 0
- Unverified suspicions, listed separately: 2
