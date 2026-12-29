# Decision 34 — The Monthly Capacity Judgment, Built (2026-12-28, v1)

The second item of the build queue Gregory's Dec 27–28, 2026 walks left standing (record: FUTURE-DECISIONS-SWEEP-2026-12-28-v1; tuning walk: TUNING-WALK-2026-12-28-v1, Item 1). Decision 34's monthly capacity judgment stood as Step 7's named remainder in this build — its figures undecided tuning in the decision, carried provisionally in the reference build's one tuning block. Gregory settled the figures on Dec 28, 2026, and this build lands the judgment entire, a port of the Flutter reference build's `reconcileStaffing` (STAFFING-BUILD-2026-12-08-v1, §"Capacity (Decision 34)") on the settled figures.

Base: `develop` at `f83138e` — PR #14's merge, confirmed at the head before branching, as the sequencing required. Branch: `feat/decision-34-capacity`. Landing form: the branch pushed, a pull request opened into `develop`, **not merged**; nothing pushed to `main` or `develop`.

**Commit** (one, on `feat/decision-34-capacity`):
- `7299343` — the capacity judgment entire: the figures and the judgment in the staffing engine, the step's seat and the drift's naming, the founding and save-door seating of the month key, the two surfaces' strain statements, and the proof suite. Final head `7299343b6f09b2fe502e40096e00fafef9e4e285`.

**Pull request:** https://github.com/VarnumEnterprises/StocksDynasty/pull/15 — opened into `develop`, standing unmerged at this report.

**Remote heads, re-read after the push:** `main` == `152b4475b7a6fa3a77bec01b21c803850a327574` (untouched) · `develop` == `f83138e4c68d90507df999cc961b7fb333bbb057` (untouched) · `flutter-reference` == `246918066a1d3fd76783357b978a9d99c4e8770b` (untouched) · `feat/decision-34-capacity` == `7299343b6f09b2fe502e40096e00fafef9e4e285`.

---

## The Settled Figures, As Built

Gregory's ruling (tuning walk, Item 1, Dec 28, 2026) adopted the reference build's provisional block as settled law, and the figures stand in one place in `src/engine/staffing.ts`, where that block stood, for any future balance pass to re-rule in one place:

- **One broker serves 5 key clients well** (`KEY_CLIENTS_PER_BROKER`). Set against Decision 18's founding postures — Classroom seats five key clients on the opening morning — so a founded firm opens within its one broker's capacity in every difficulty, and the strain arrives only as the book grows: the hiring decision the judgment exists to pose.
- **The firm serves 30 pooled clients per broker on staff** (`POOLED_CLIENTS_PER_BROKER`). The largest founding book (Classroom's thirty) stands exactly at one broker's capacity, and growth past it is the second hiring pressure.
- **The pooled book grows or drifts by 2 clients in a judged month** (`POOLED_MONTHLY_MOVEMENT_CLIENTS`) — fewer where the room or the excess is fewer, on the reference build's own treatment: a slow leak and a slow filling, each capped at the capacity line itself, never past it.
- **$300 a pooled client** (`POOLED_FUNDS_PER_CLIENT_CENTS`) — not tuning but the roster's own rate: the seeds carry thirty clients and $9,000, twenty and $6,000, twelve and $3,600 in every difficulty, at which growth adds funds and drift removes them.

## The Judgment, As Built

**The seat.** `reconcileStaffingCapacity` (in `src/engine/staffing.ts`) runs inside `advanceOneWeek`'s chain as step 4b — between the Client Book's own reconciliation (step 4) and the desks that read the judged book (the New Issues desk, the Venture desk, the instruments settlement, and the Social Books all read the book as judged), in the reference build's own order: its judgment likewise stands between the book's reconciliation and the tray's wiring, and this build's notices are its tray.

**The clock.** The judgment is idempotent by its month key, `lastCapacityMonthKey` on the state — one additive field, written only when set. The founding seats its month in `createNewGame`; a state carrying no key is seated silently at the judgment's own reading and at the save door (below), so no firm is ever judged for a month behind itself. A month already seated returns the book untouched — the same object — which the proofs read directly.

**Key strain.** A broker whose open key book stands over 5 serves it strained: each of his open key clients takes the conduct law's neglect movement (Decision 94, `applyConduct` handed in by the step, in this build's standing injection pattern for a reconciliation that reads across the books), tempered by the client's own temperament — measured −3, slow −2, quick −5 — and recorded in the account's own history with the reference's line: "The book stood larger than its broker could serve well, and the service showed it." Strain moves standing only; it closes no account — closings stay Decision 90's dated business. A closed account is not load and is not judged; an account whose roster record cannot be found is passed over, as the reference passes over a client with no person.

**Pooled drift.** The pooled book over the firm's pooled capacity (30 × brokers on staff) loses 2 clients in the month at $300 a client, funds floored at nothing, and its standing takes the neglect whole — Decision 94's base movement, −3, untempered, the pooled book carrying no one temperament to temper by. The warning stands among the week's notices as a house memorandum, "Clients Drift Away," in the reference's form and words, one to a judged month.

**The drift's naming (Decision 88).** Where a rival house stands seated, the drift goes somewhere the morning can name: the step's wiring picks the inheriting house on the reference's own key (`drift-<monthKey>`, under the firm's seed), records the inheritance in the street's ledger — kind `pooledDrift`, subject "The pooled book," the count the drift carried — and the memorandum names the house. The street's book as named is handed to the Social Books step, so the week's later readings carry it forward entire. With no rival seated, nothing is named or recorded anywhere, and the drift stands in the old words. The `pooledDrift` kind has stood in this build's inheritance record since Step 8, waiting for exactly this writer.

**Pooled growth.** The pooled book under its capacity gains 2 clients in the month at the same rate. Growth lays no memorandum: it is the quiet benefit, stated in the counts the surfaces already carry.

**The save door.** `ensureFullGameBooks` seats the month for a save written before the judgment stood: its standing month, silently, and nothing else — no cent moves, no standing moves, the rest of the state standing exactly as written (proven byte-for-byte below, the seated field apart). A save already carrying its month passes untouched, the identical object returned.

## The Surfaces

No new screen was built. The two surfaces that already speak of the roster gained the judgment's facts, in the reference's spirit:

- **The Ledger's Staffing tab** — the roster table states the strain in the Book Served cell where a broker stands over his capacity ("The book stands over the 5 key clients one broker serves well, and the service is strained."), and a Client Capacity section stands beneath it in the tab's own furniture: the per-broker figures stated, the staff's whole capacity against the open key count and the pooled book's count, and the drift warning in words where the pooled book stands over.
- **The assistant's state-of-the-house answer** (the Conversation tab's "house" topic) — gains the roster from real state, in the reference build's own form ("The staff stands at N: <name> serves <n> key clients [and the pooled book]; ..."), the strain stated in her own words where a book stands over, and the pooled book's strain where it stands over the staff's capacity.

## Proofs (src/engine/capacity.test.ts, 7 tests)

- **(a) The founding posture.** A founded Classroom firm's month key stands seated at "1926-01"; the February judgment on the founding book (5 key clients at exactly one broker's capacity, 30 pooled at exactly the pooled capacity) runs and moves nothing — the identical book returned — and a January stepped to its last morning runs no judgment at all.
- **(b) Strain.** A head broker at six open key clients (a seventh face seated with a hire, an eighth account closed): the six each take the tempered neglect to the figure — 55→52, 78→75, 52→50, 30→25, 62→57, 72→69 — each with the strain line standing first in his history, dated and keyed to the month; the hire's one client stands untouched at 48 with an empty history; the closed account stands untouched at 80, no strain line in its record, and no account closed by the strain.
- **(c) Drift and idempotency.** A pooled book at 62 against a capacity of 30, stepped across February's turning: exactly 2 clients drift (62 → 60), $60,000 of funds leaves with them at $300 a client, the standing takes the whole neglect (60 → 57), and the memorandum stands in the crossing week's notices in the reference's words with no house named. The rest of February judges nothing — the count stands at 60, no second memorandum stands — and a second direct reading inside the seated month returns the book untouched.
- **(c′) The naming.** The same book in a firm founded with three rival houses: the memorandum names the house ("drifted away this month, to <name>."), and the street's ledger carries exactly one `pooledDrift` inheritance — "The pooled book," count 2 — against that house.
- **(d) Growth.** A Standard firm (20 pooled against a capacity of 30) stepped across February: the book grows by exactly 2 (20 → 22), funds 600,000 → 660,000, standing unmoved, no memorandum laid. At the function's door: a book one under capacity gains the one, and a book at capacity stands — the identical book returned.
- **(e) First sight.** A state carrying no seated month, its pooled book at 62: the first reading seats the month ("1926-03") and judges nothing — the identical book returned, no drift — and the turning of the next month judges as it always has (drift of 2). At the save door: a pre-judgment save (the field struck from its written form) seats "1926-01" with the rest of the state byte-identical to the save as written and its cash unmoved; a save carrying its month passes the door as the identical object.
- **The figures stand in one place.** The settled constants read 5, 30, and 30,000 cents, asserted by name.

## Verification

- **Typecheck:** clean (`pnpm run typecheck`).
- **Production build:** clean (`pnpm run build`, tsc + vite).
- **Full suite, file by file on this VM** (the combined run's seat limit is this machine's, as every recent build has recorded; the PR's CI is the combined seat): **224 of 224 tests across 14 files, all passing** — accessibility 5 · capacity 7 (new) · capitalTest 10 · characterLife 17 · encyclopedia 15 · eraClose 5 · eraProgression 9 · instruments 28 · marketEngine 27 · populationProvenance 11 · saves 14 · socialBooks 35 · staffing 17 · techTree 24. Both century traversals (eraProgression's and characterLife's) complete with all era changeovers, the judgment running at every month's turning of the hundred years.
- **No standing test was updated.** The judgment's consequences land where no standing proof reads across a month turning against the old silence — the arrival cadence's own growth of the key book being the one road by which a standing firm's book changes under it, and every standing proof that crosses a turning reads figures the judgment does not move. The suite stands as it stood, plus the seven new proofs.
- **The Mini was not used** — Gregory's hold runs to about 5:47 AM EST Dec 28, 2026, and nothing in this build touched it.

## Judgment Calls

1. **The month key's seat.** The reference carries the clock on its household (`HouseState.lastCapacityMonthKey`); this build carries it on the `GameState` under the same name and discipline — written only when set, read defensively, seated at the founding and at the save door — rather than on the roster or the Client Book, whose shapes it does not concern.
2. **The conduct law is handed in, not imported.** `reconcileStaffingCapacity` takes `applyConduct` as a parameter from the step, in this build's standing pattern for a reconciliation that reads across the books (the Client Book's own reconciliation takes the firm book's action applier the same way). The staffing engine stays below the Client Book in the module order, and Decision 94's table keeps its one home.
3. **The neglect's whole movement stands named in two places.** The pooled book's untempered −3 is Decision 94's base figure, carried in `staffing.ts` as `NEGLECT_BASE_MOVEMENT` with its twin named in the comment, because the conduct table itself is the Client Book's and the module order (call 2) keeps it there. The two stand or fall together under the one decision, and the comment says so at the figure.
4. **The drift's naming stands in the step's wiring, not in the judgment.** The judgment returns the drift's facts (the count, the pooled count after); the naming — the inheriting house, the ledger entry, the memorandum's text — is composed in `advanceOneWeek` beside the Social Books step that does the same for its own departures, which holds both books in its hands. The judgment itself stays the staffing engine's, owing nothing to the street.
5. **The memorandum's form.** This build's notices carry no subject field; the memorandum therefore runs in the circle notices' own form — the subject standing first, an em dash, then the reference's fact in its words entire ("Clients Drift Away — The pooled book stood larger than the staff could serve well, and 2 of its clients drifted away this month. ..."). The notice kind is "client," the kind the book's own news travels under.
6. **The surfaces' strain statements are this build's own words.** The reference's Your Firm page states the mockup's warning sentence verbatim; Mockup 5's sentence stands in the Flutter record, not in this build's, and no sentence was carried across and called the mockup's. The Staffing tab and the assistant state the strain plainly in this build's voice, and the assistant's roster sentence follows the reference's form, as the build report of the reference itself prints it.

## Gaps Named

- **Mockup 5's Your Firm page has no equivalent surface in this build.** The reference build carries a dedicated page — the roster panels, the board, the capacity bars, the seating — where this build carries the same furniture inside the Ledger's Staffing tab (the board, the hiring, the seating, and now the capacity and the strain). No page was invented for this build; the tab is where the roster already speaks, and a page of its own stands for a surface ruling, not for a capacity build.
- **Later eras' capacity figures stand on Era 1's.** The settled figures are the century's until an era's own balance pass re-rules them: the candidate pools and pay forms of the later eras join on Era 1's pattern as their eras' population lands (the Data lane's standing work), and the judgment reads the roster it is given, in any era, on the one settled block.
- **Poaching and dismissal stand where the walks left them.** Gregory ruled both out on Dec 27, 2026 (decisions walk, Item 7): no broker is let go at any control in this build, and no rival poaches — the judgment changes neither, and the Staffing tab's standing sentence on the point stands unamended.
