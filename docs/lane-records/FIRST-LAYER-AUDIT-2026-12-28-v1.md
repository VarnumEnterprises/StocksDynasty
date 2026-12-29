# First-Layer Audit (2026-12-28, v1)

The last build of the Dec 28, 2026 queue. Base: `develop` at `4920faf`
(PR #19 merged). Branch: `feat/first-layer-audit`. Landing form: pull
request into `develop`, unmerged by the builder; nothing pushed to
`main` or `develop`.

## The ruling

Decision 107's two-layer help rule stands for all screens: a sentence
or two of in-the-moment help on the screen itself, or as hover and
focus text, with the encyclopedia's depth behind it by the dotted
links, and **no text duplicated between the layers**. Decision 251
(Gregory, Dec 22, 2026) rules the first layer audited and completed
screen by screen as part of the encyclopedia line — the audit being
also where the rule's other half is enforced, since repeated text
between the layers is found by reading the two layers against each
other and by nothing else. Step 11 built the book and left the audit
standing as earlier builds happened to leave the surfaces; Steps
12–14 and this night's queue have added surfaces since. Gregory
commissioned the audit on Dec 28, 2026.

## The method

Every player-facing surface in the build was inventoried and read:
the screens, the office and its furniture, every folio, drawer,
modal, and view the queue has added. For each, the audit recorded
the first layer it carries today and in what form. The duplication
reading then read the two layers against each other two ways:

- **Mechanically**, over the whole source tree, in the suite's
  standing source-and-data idiom: the seed book's entry texts
  (summaries and article runs, ten entries) normalized to word
  streams and read against every source file — no entry sentence,
  and no eight-word run of any entry, stands anywhere in the
  source; and the data-held first layer (the room layout's help
  lines, the options desk's help in its three era forms, the save
  failure's notice) shares no eight-word run with the book.
- **By reading**, surface by surface: the assistant's guidance
  copies, the tray's section notes, the purse-law lines, the
  Settings notes, the folio subtitles and standing lines — each
  read against the entries its own dotted links name. (A sentence
  interrupted by a dotted link is not contiguous in the source,
  so the mechanical pass cannot see it; the reading is the check
  there, as Decision 251 itself provides.)

Both passes stand as tests in `src/firstLayer.test.ts`, beside the
coverage registry described below.

## The table — every surface

Forms: **on-screen** (a sentence standing on the surface),
**hover/focus** (the office's form), **standing** (the layer found
in place), **completed** (this audit added or corrected it).

| Surface | First layer before | This build | Duplication |
|---|---|---|---|
| Title Screen | On-screen: the subcopy paragraph — the founding morning, the century, one Saturday at a time | Standing | None found |
| Your Firms (and the Remove dialog) | On-screen: the tagline ("Every firm in the book, most recently saved first."), the footer note, the empty and unreadable lines; the dialog's own copy | Standing | None found |
| Founding — the charter's choices | On-screen: every choice card carries its own explanatory line; the client-book notice box stands in the assistant's column | Standing | None found |
| Founding — Design Your Assistant panel | On-screen: its intro sentence, from the founding build | Standing | None found |
| Founding — Design Your Head Broker panel | **None**: the panel opened on the creator's controls alone, where its sibling panel carries its sentence | **Completed**: the intro sentence, in the assistant panel's own form and seat — "Create the head broker who will stand at the board in the firm's name — a full character, designed as fully as the assistant, and the first of the line whose portraits the dynasty wall will keep." | None found |
| The Office — the room itself | Hover/focus: every hotspot carries its help line in the room layout's data, spoken in the desk apron placard on hover and focus and in the mirror buttons' labels; the clock controls carry their titles | Standing, in the ruled form | None found |
| The Office — exit door popover | On-screen: its copy states the choice and what each road records | Standing | None found |
| The Office — the save failure's standing line | On-screen: the plain-words alert (Step 12's pair), standing until a write lands | Standing | None found |
| The Morning Paper | On-screen: the masthead and the subtitle ("Verified Dispatches Of The Day"); the dispatches stand self-headed, and the way in carries the office's hotspot line | Standing in its own form (a reading surface) | None found — the paper carries no dotted links; see the gaps |
| The Stock Ticker | On-screen: the opening notice — the wire standing, the market mood, the quotation unit by dotted link | Standing | None found |
| The Supply Catalog | On-screen: the opening notice states the desk entire — requisition from house cash, the leases and their settlement, the road to the live tape | Standing | None found |
| The Trading Floor | On-screen: the subtitle, the "Quoted in" tip by dotted link, the company description with its citations, the offering standing line where one stands. Named in Decision 251 as standing in the ruled form | Standing | None found |
| The Options Desk (in the Trading Floor) | On-screen: `optionsDeskHelp`, the era's own paragraph in its three forms (pre-1975, the Clearing Corporation, puts and Exercise by Exception). Named in Decision 251 as standing in the ruled form | Standing | None found — no options entry stands in the seed book for it to repeat; its text is its own |
| The Index Desk and the Funds (in the Trading Floor) | On-screen: the desk's standing line on the morning, and the measure-and-premium line at the ticket | Standing | None found |
| The Client Book | On-screen: the purse-law line at the folio's head; the detail view's control-style explainers | Standing | None found |
| The Firm Ledger — House Holdings tab | On-screen in the state that needs it: the empty folio's notice names the road to a first position, behind the folio's subtitle and summary cards | Standing | None found |
| The Firm Ledger — Cash Journal tab | **None**: a bare table in every state | **Completed**: one sentence at the journal's head, in the ledger's own paragraph form — "Every movement of the house's cash stands written here as it landed — trades, dividends, payroll, and the settlements — the newest first." (The journal stands newest-first in the engine; the sentence states the table's own order.) | None found |
| The Firm Ledger — Staffing tab | On-screen: the pay notice (the era's salary and share, the settlement order), the Client Capacity paragraph with its strain sentences | Standing | None found |
| The Firm Ledger — Social Standing tab | On-screen: the band cards with their figure lines, the circle and street notices | Standing | None found |
| The Firm Ledger — Era Standing tab, with the judgment of bankruptcy | On-screen: the era-complete notice; the judgment callout entire — the facts of the fall, the capital-test paragraph where the judgment stands on it (Decision 109's build), and the roads paragraph speaking Carry On and Begin Again before their buttons | Standing | None found |
| The Message Tray | On-screen: a note at the head of each of its three sections, two of them carrying dotted links | Standing | None found — the notes' sentences are the tray's own, read against the entries their links name |
| The New Issues Desk | On-screen: the four-standing legend bar, the empty-desk notice, the desk-footer law of the two purses | Standing | None found |
| The Venture Desk | On-screen: each circular's summary and terms on its card; **Peru's standing election** carries its offer copy entire and its own note — the position stands unsettled until the firm answers | Standing | None found |
| The Venture Ledger | On-screen: its opening line distinguishing the desk from the ledger, and the empty book's notice | Standing | None found |
| The Inner Circle — the roster | **Short of the rule**: the view opened on its summary cards and the card grid; the only prose stood at the foot, and it speaks of members' money, not of what the circle is or what the player does there | **Completed**: the moment's sentences at the folio's head, in the folio's own purse-law line form — "These are the era's standing investors, the firm's circle: each is met on his own roads, stated on his page, and served in his own name once he stands a member. Regard well kept opens his counsel at A Confidant." | None found — no circle entry stands in the seed book |
| The Inner Circle — a member's page | On-screen: the story, his terms, the roads-to-a-meeting table, the counsel seat's explainers (including the A Confidant notice) | Standing | None found |
| The Other Houses | On-screen: the purse-law lines under both tables — what repute is, and what the inheritance ledger records | Standing | None found |
| The Era Report Cards and the Legacy Report | On-screen: the card intro on every card, the era notes section by section, the Legacy view's opening notice | Standing | None found |
| The Assistant | On-screen: her briefing at the drawer's head and the help topics' guidance copies, with dotted links. Named in Decision 251 ("the help topic of the assistant") | Standing | None found — the guidance sentences are hers, read against the entries their links name |
| Settings | On-screen: a note standing under every section, stating the standing facts of its choice. Named in Decision 251 ("the notes of the Settings screen") | Standing | None found |
| The Encyclopedia — both forms | The book is the second layer; its own furniture carries its standing lines — what stands back under the Timed standing and why, and "Reading never advances the clock" at the foot of both forms | Standing | Not applicable within itself |
| The People of the House, and the Changeover | On-screen: every section speaks in the moment — the head broker's card, the dynasty wall (standing and empty states), the assistant line; the changeover's celebration explains each passage and names the design page ahead | Standing | None found |
| The Character Creator (founding and design page) | Its labeled groups, and its standing notes where they apply (the descendant offer, the mid-tenure fence of Decision 38) | Standing in its form — it stands inside panels and pages that carry the context | None found |
| The Guided Tour | The tour is first-layer guidance by its own design: the plaque speaks the current step's line on the page | Standing in its own mechanism | None found |
| The Link Destination view (Step 12's pair) | On-screen: its note — the destination in full, the player's Links standing, the choice to follow it theirs, the clock unmoved | Standing | None found |
| Every folio's Encyclopedia door | Hover: the door's title read "Open Era 1 Financial Encyclopedia beside this folio" — in every era, though the book is the century's one book (Decision 242) | **Corrected**: "Open the Financial Encyclopedia beside this folio" | None — a wording correction, recorded as judgment call 3 |

## The duplication finding, and its resolution

One duplication stood between the layers, and it was runtime-built,
so neither pass over literal text could see it whole: **`ConceptLink`'s
hover title carried the entry's own summary verbatim** —
`"${term}: ${summary} (Opens Encyclopedia)"`. The summary is the
second layer's lead (it stands as the article's lead paragraph in
the wiki form); repeating it as first-layer hover text is exactly
the duplication the rule forbids, found by reading the layers
against each other as Decision 251 provides. **Resolved on the
first-layer side**: the hover now names the door and nothing more —
"Look up {term} in the Encyclopedia" — and the component no longer
reads the summary at all. What any entry teaches is untouched; the
aria-label stood already in that form and is unchanged. The proof
asserts the seat: the component's source carries no reading of the
entry's summary.

No other duplication was found, by either pass. In particular, the
surfaces whose first layer Decision 251 names as standing in the
ruled form — the trading floor, the options desk, the assistant's
help topic, the Settings notes — were read closest, and their
sentences are their own throughout.

## Proofs (`src/firstLayer.test.ts`, 8 new tests)

- **(a) Coverage.** The audit's registry stands in the test as
  data: every inventoried surface, its carrying file, and the
  marker of its first layer, asserted standing in that file —
  the form honestly binding in a suite whose idiom is
  source-and-data proof (the build carries no single help
  mechanism and no component renderer in its tests; the office,
  the one surface whose layer is data entire, is asserted as
  data — every hotspot's help line present, a sentence, ending
  in its period — and at its two rendering seats, the apron
  placard and the mirror label).
- **(b) The duplication check.** The mechanical reading above,
  standing as three tests over the seed book and the source
  tree, plus the ConceptLink seat assertion.
- **(c) The suite entire.** Typecheck clean; the production
  build clean; the full suite file by file on this VM: **259/259
  across 17 files** (the standing 251 of PR #19, plus this
  build's 8), the century traversal included (eraProgression
  9/9). The saves suite stands 17/17 — this build is text and
  wiring and touches no save shape, no engine, and no data.

## Verification per seat

- This VM: typecheck, production build, and the suite file by
  file (combined runs time out under load with zero assertion
  failures — the known seat limit).
- The Mac Mini was not used (Gregory's hold, until about
  5:47 AM EST Dec 28, 2026).
- The PR's CI is the combined seat.

## Judgment calls

1. **The holdings tab stands.** Its empty state carries the
   moment's help and the folio's head orients the view; the
   audit completed only where a surface or view stood without
   an opening sentence in *every* state (the Cash Journal) or
   without any sentence speaking to what the surface is (the
   Inner Circle roster). Completing further would have added
   prose for symmetry, not for the rule.
2. **The Morning Paper stands in its own form.** It is a
   reading surface whose content stands self-headed under its
   masthead and subtitle; the audit read it as standing and
   added nothing.
3. **The folio door's title is corrected, not merely noted.**
   The hover misstated its surface in nine eras of ten; the
   correction changes no teaching and no entry — it is a
   wording fix of the class this audit exists to make, made
   here and recorded rather than left as a known wrong line.
4. **The new sentences carry no dotted links.** The terms they
   might name (the Inner Circle; the cash journal) have no
   entries in the seed book to link to, and a link is not
   invented where the book does not stand — see the gaps.
5. **The registry's markers are fragments, deliberately.** Each
   marker is the distinctive span of its surface's first layer
   that stands on one source line; a marker proves the layer
   stands, and the audit's reading — not the marker — is what
   judged it sufficient.

## Gaps named

- **The seed book is ten entries, all of Era 1** (the Data
  lane's collecting program, Decision 252 / register row R28 —
  WAITS FOR DATA, untouched by this build). Dotted links whose
  terms the book does not yet carry — Segregated Client
  Account, Fixed Exchange Commission, Fractional Eighths,
  Trans-Lux Daylight Ticker — render as plain words: the first
  layer's sentences stand entire, and the depth behind those
  words waits on the collecting, as it has since Step 11. The
  audit invents no entry and no link.
- **No entries stand for the surfaces this queue added** — the
  Inner Circle, the capital test, Peru's election, the options
  desk's own terms. Their first layers stand complete under
  the rule; their second layer is the same collecting program's
  to write.
- **The Morning Paper's dispatches carry no dotted links.**
  Layering links into pack-carried text is the book's widening
  program (Decision 246) as entries land, not this audit's to
  invent against pack data.
- **The audit binds text, not rendering.** No component
  renderer stands in this build's tests, so the coverage proof
  binds at the source and data, in the suite's standing idiom;
  a rendered-surface pass remains a human walk, as it has
  stood for every step of this line.
