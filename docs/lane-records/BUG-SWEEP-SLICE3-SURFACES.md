# Bug Sweep — Slice 3: Surfaces and Wiring (2026-12-28)

READ-ONLY audit of the Stocks Dynasty TypeScript build: `src/App.tsx`,
`src/components/` entire, `src/engine/saves.ts`, `src/engine/preferences.ts`,
`src/engine/links.ts`, read entire, with their tests read for what is
already proven. Nothing was fixed; the tree was not modified by this slice.

**Tree standing:** the working tree stood on branch `feat/first-layer-audit`
at `97c68da` (the audit branch whose head PR #20 merged into develop as
`c05313b`), not on develop itself — the content read is the merged build's
own branch head. Three untracked probe test files stood in the tree during
the audit (`src/engine/probe-slice2.test.ts`, `zzprobe.test.ts`,
`zzprobe2.test.ts`); none is this slice's work, and none was touched.

**Counts:** blocks play 0 · wrong outcome 4 · unwired 1 · cosmetic 5 ·
unverified suspicions 1.

---

## Finding 1 — The office's keyboard shortcuts stay live while the Settings surface stands open (wrong outcome)

- **Where:** `src/App.tsx` (the `hasActiveOverlay` computation, ~line 1180)
  and `src/components/OfficeScreen.tsx` (the single-key shortcut handler,
  ~lines 218–281).
- **What is wrong:** `hasActiveOverlay` folds the folio, the drawer, and the
  Morning Paper — but not `settingsOpen`. OfficeScreen's key handler gates
  on that prop and on the event target not being a form field, and nothing
  else. SettingsModal itself has no key handling. So with Settings standing
  over the office, the office's shortcuts all still fire: Space or W
  advances the calendar a week, M advances a month, and the digit/letter
  doors (1, 2, 3, 4, 5, 6, 8, 9, N, A) open their folios — which render
  after the Settings surface in App's office branch, so they open on top
  of it, leaving Settings mounted underneath.
- **Player-visible consequence:** a player reading the Settings page can
  step the firm's calendar, or open a desk over the page, with an ordinary
  keystroke — a state change made from a surface that presents itself as
  standing outside play.
- **Evidence:** exhaustive trace of the only two paths — App computes the
  prop without `settingsOpen`; the handler checks nothing else. No test
  renders App or OfficeScreen (the links/saves tests assert source text
  and engine behavior), so the composition is unproven ground.

## Finding 2 — No modal surface manages keyboard focus: no focus-in, no trap, no return (wrong outcome, keyboard seat)

- **Where:** the whole component layer — `src/components/` and
  `src/App.tsx`. Eight surfaces declare `aria-modal="true"` (the folio
  shell, Settings, the Morning Paper, the Link Destination view, the
  character folio, the firms removal dialog, and more).
- **What is wrong:** no component anywhere calls `.focus()`, uses
  `autoFocus`, traps Tab within an open dialog, or returns focus to the
  door that opened it (verified by search across the layer: the only
  `useRef`s are the firms file input and engine bookkeeping). An open
  folio's backdrop stops the mouse, but the office behind it stays in the
  tab order entire.
- **Player-visible consequence:** a keyboard player who opens a folio
  starts tabbing from wherever focus stood, can tab through the folio
  and out into the live office behind it, and can land on the Advance
  control and step the calendar with a modal standing open. Screen
  readers likewise get a dialog that never takes focus.
- **Evidence:** the search above; the Step 14 accessibility gate
  (`src/accessibility.test.ts`) covers contrast pairs, tap targets, the
  two live regions, and the device motion setting — focus management is
  outside its settlements and untested.

## Finding 3 — Payroll is displayed as a constant $10.00 on two surfaces, whatever the roster stands at (wrong outcome)

- **Where:** `src/components/OfficeScreen.tsx` (the foot rail: "Payroll ·
  $10.00 / wk") and `src/components/overlays/AssistantDrawer.tsx` (Today's
  Desk: "Weekly Office Payroll · $10.00 / Saturday").
- **What is wrong:** neither display reads the roster or the pay book.
  The pay law is $10.00 a week in salary **to each broker** plus a third
  of the commissions on the broker's own book (`brokerPayRuleOn` in
  `src/engine/staffing.ts`; the weekly settlement accrues the salary per
  broker, staffing.ts ~line 507) — and the Ledger's own Staffing tab
  states it correctly, per broker. From the first hire onward, both
  standing displays understate the firm's wage bill; neither ever counts
  a commission share.
- **Player-visible consequence:** the two surfaces a player glances at
  for the firm's weekly outgoings name a figure that stops being true
  the moment the firm grows past its head broker.
- **Evidence:** the constants stand as literals in both components; no
  roster or pay-rule value is imported by either for this line.

## Finding 4 — The save-failure line is not keyed to the firm on screen, and opening a firm never refreshes it (wrong outcome, minor)

- **Where:** `src/engine/saves.ts` (the standing carries `firmId`) and
  `src/App.tsx` (the office renders the notice whenever the standing is
  non-null; `openFirm` makes no `refreshBook` call).
- **What is wrong:** the standing record names the firm the failed write
  was for, but the app layer never compares it with the firm standing
  open. The standing is module state that only a successful write
  clears, and opening a firm from the book does not re-read it.
- **Player-visible consequence:** a write fails for Firm A; the player
  leaves, opens Firm B, and Firm B's office carries the line "Your firm
  could not be saved just now…" although no write for Firm B has failed
  — under Autosave: Never it can stand there until Firm B's first
  successful write, which may be its Save and Quit.
- **Evidence:** `grep` shows App reads `saveFailure` only as a boolean
  presence; `openFirm` (App.tsx) sets state and screen and toasts, with
  no book refresh. The saves tests prove the standing's set/clear at the
  store; the cross-firm display is untested.

## Finding 5 — The quiet-weeks People of the House folio: the assistant's creator is fully live, and its edits are silently discarded (unwired)

- **Where:** `src/components/overlays/CharacterLifeModal.tsx` — the
  opening with no changeover pending (reached from the assistant drawer's
  "The People Of The House").
- **What is wrong:** in that opening the assistant's section renders the
  full CharacterCreator — name field, portrait presets, every pill row,
  both Randomize buttons — all wired to draft state. The page offers no
  confirm control in this opening (the Seat button renders only when a
  changeover stands pending), and its Close discards the drafts entire.
  The head broker's panel beside it states the rule plainly ("The look
  changes at a founding and at an era turn, and nowhere else"); the
  assistant's panel carries no such word.
- **Player-visible consequence:** a player can spend real effort
  redesigning the assistant, close the page, and lose every change with
  no statement that the page was a look and not a desk.
- **Evidence:** the component's own `confirm` treats the quiet opening as
  a close; the creator's `onChange` writes only to the draft states.

## Finding 6 — The title screen states the wrong Saturday count (cosmetic)

- **Where:** `src/components/TitleScreen.tsx` line 101: "Nine Era Packs
  Chained (5,215 Saturdays, 1926–2026)".
- **What is wrong:** the chained century holds 5,270 Saturdays — asserted
  by `src/engine/eraProgression.test.ts` (`data.dates.length` is 5,270)
  and matched by the calendar itself (5,270 Saturdays from January 2,
  1926 through December 26, 2026). The Ledger's century copy reads the
  count from the data; the title's stands as a stale literal, short by 55.
- **Evidence:** the test assertion and an independent count of the span.

## Finding 7 — "1924–1937 Fixed Exchange Commissions" stands as copy on two surfaces, in every era (cosmetic)

- **Where:** `src/components/modals/TradeModal.tsx` (the folio subtitle:
  "Saturday Closing Quotations · 1924–1937 Fixed Exchange Commissions")
  and `src/components/overlays/AssistantDrawer.tsx` (the Trading topic:
  "settles under the 1924 to 1937 Fixed Exchange Commission schedule").
- **What is wrong:** the game's own law (Decision 92;
  `src/engine/commissions.ts`) is fixed Exchange commissions from the
  game's 1926 opening until May 1, 1975, negotiated from that morning —
  the founding page's own notice states it correctly. The two standing
  surfaces name a span that begins before the game opens and ends
  thirty-eight years early, and they name it unchanged in 1990 and in
  2020, when the slip's own rate label has long since turned negotiated.
- **Evidence:** the static strings against the commissions module's
  `NEGOTIATED_RATES_FROM` of 1975-05-01.

## Finding 8 — Escape never closes the topmost surface in two seats (cosmetic, keyboard)

- **Where:** `src/components/SettingsModal.tsx` (all screens) and
  `src/components/CitationLink.tsx` (the Link Destination view).
- **What is wrong:** App's layered Escape handler (App.tsx) tiers the
  drawer, the paper, and the folio, on the office screen only, and never
  names Settings; SettingsModal has no key handling and its backdrop has
  no click-to-close — the ✕ is its only exit. The Link Destination view
  likewise has only its ✕: Escape pressed over it closes the drawer or
  folio beneath it instead.
- **Player-visible consequence:** the game's own "(Esc)" promise, printed
  on its other doors, fails on these two; on the destination view Escape
  dismisses more than the player was looking at.
- **Evidence:** the handler's three tiers and the two components' props,
  read entire.

## Finding 9 — The Cash Journal counts every entry on its tab and silently shows only the newest 140 (cosmetic)

- **Where:** `src/components/modals/LedgerModal.tsx`, the history tab:
  the tab reads "Cash Journal ({state.history.length})" while the table
  renders `state.history.slice(0, 140)` with no note of the cut.
- **What is wrong:** the journal is newest-first (entries are prepended
  in the engine), so the newest 140 is the right end to keep — but over
  a century the journal runs to many hundreds of entries, and the
  surface pairs a full count with a silently truncated table. (The
  first-layer sentence the Dec 28 audit added at the tab's head speaks
  of the order, not the limit.)
- **Evidence:** the slice call against the tab label, in the same file.

## Finding 10 — Sound is the one Settings choice that does not persist (cosmetic)

- **Where:** `src/engine/preferences.ts` (the record carries the
  autosave cadence and the link destination, and nothing else),
  `src/App.tsx` (the `muted` state starts `false` on every load), and
  `src/audio/periodAudio.ts` (the engine starts unmuted).
- **What is wrong:** the Sound switch works — in the session. It stands
  on the Settings page in the same dress as the two persisted choices,
  with no note that it is a visit-only standing; a player who turns the
  sound off is greeted by it again at the next visit.
- **Evidence:** the preferences module's whole contents, read entire;
  no other localStorage write for the choice exists in the tree.

---

## Unverified suspicion (reported as such, not a finding)

- **ClientBookModal's pending-order slip can vanish without a word.**
  In `src/components/modals/ClientBookModal.tsx` the signed order slip
  renders only when the order's company has a price on the current date
  (`ordPrice === null` returns null for the whole slip). If the engine
  can leave a signed order standing on a company that has since
  delisted or is otherwise unpriced that morning, the client's page
  shows no slip and no explanation while the book's overview card still
  flags "Order Slip Waiting." Code-read only; whether that state is
  reachable was not settled by a probe in this slice.

## Categories hunted with nothing found

- **Preferences that govern nothing:** none. Every Settings choice has a
  live consumer — Autosave drives App's write paths under all three
  cadences; Links stands the citation surfaces' mode (encyclopedia
  source lists and company citations, through `CitationLink`); the
  Encyclopedia foresight standing drives the drawer's open set on its
  own persisted key; Sound reaches the audio engine in-session
  (persistence is Finding 10, not an unwired end).
- **Exit doors:** the office exit popover carries both ruled doors —
  Save And Quit To Menu and Quit To Menu Without Saving — and no other
  in-office exit exists. The founding and firms screens stand outside a
  firm and need neither. No screen can be entered and not left.
- **Displays fed by nothing / state computed and never shown:** none
  beyond the findings — the tray and hotspot counts, the capacity strain
  lines in the Ledger and the assistant's answer, the capital-test
  paragraph on the judgment record, and Peru's election panel all read
  live state and were traced to their engines.
- **Links that cannot be followed:** none. Both grounded citations open
  under both choices (browser hand-off, or the destination view with its
  follow control); ungrounded citations stand as text under the record's
  own rule (named design, excluded from this sweep).
- **Restore and changeover seams:** folios, drawers, and the paper are
  session state and are never restored — a reopened firm lands on the
  bare office. Advancing from inside a folio re-seats that folio on the
  new state, and the era/judgment surfaces take precedence in App's
  ordering as designed. No hole found beyond Finding 1's keyboard path.
