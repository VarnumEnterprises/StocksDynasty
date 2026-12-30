# Decision 109 — The Capital Test, Built Entire (2026-12-27, v1)

The last item of the decisions walk Gregory opened on Dec 26, 2026 (Item 9, ruled Dec 27, 2026: "Build Decision 109 entire, on its ruled terms"). Decision 109 (Gregory, Dec 13, 2026) adopted the capital test as Era 2's second road to judgment; the judgment record has carried its `capitalTest` flag, always false, since the bankruptcy road was built. This build lands the test entire: the 1943 road, the 1975 re-keying on the Era 5 ruling's terms, the annual computation, the announcement, and the settlement flowing through the standing roads unchanged.

Base: `develop` at `22b2adb` — PR #13's merge, with `5c211d5` verified an ancestor of the head before branching, as the sequencing required. Branch: `feat/decision-109-capital-test`. Landing form: the branch pushed, a pull request opened into `develop`, **not merged**; nothing pushed to `main` or `develop`.

**Commit** (one, on `feat/decision-109-capital-test`):
- `259e5c5` — the capital test entire: the computation and cadence, the announcement, the judgment text, the election field, the Ledger's sentence, and the proof suite. Final head `259e5c5`.

**Pull request:** https://github.com/VarnumEnterprises/StocksDynasty/pull/14 — opened into `develop`, standing unmerged at this report.

**Remote heads, re-read after the push:** `main` == `152b4475b7a6fa3a77bec01b21c803850a327574` (untouched) · `develop` == `22b2adb2eda7ab6d7aaabfa8ae70ea108452fe09` (untouched) · `flutter-reference` == `246918066a1d3fd76783357b978a9d99c4e8770b` (untouched) · `feat/decision-109-capital-test` == `259e5c5`.

---

## The Ruled Terms, As Built

**The road (from January 1, 1943).** At each annual computation, a house whose aggregate indebtedness exceeds 2,000 percent of its net capital stands judged on the capital test as it would on the payment test: the judgment record lands with `capitalTest: true`, and the standing settlement follows entire — the liquidation at sacrifice prices (Decision 104), the era wage order (Decisions 105 and 110, read from the judgment's frozen claims exactly as a payment judgment's are), the standing ceiling, the Carry On road, the Begin Again road, and the closing terminus where a judgment finds the firm empty (Decision 255, read by the same standing test). The payment test is untouched: it reads first, on its own terms, and the capital reading runs only where the payment reading landed no judgment and none stands.

**No watch, no cure.** The payment test's grace watch has no counterpart here, as the decision rules: a failing computation judges on the computation morning itself. Proven directly — a book that fails the ratio at the 1943 computation stands judged out of a single reading, its watch never opened.

**The cadence.** The judgment falls at each annual report computation. This build reads the computation at the first standing Saturday of each calendar year from 1943 — the standing dates tile every Saturday of the century, so exactly one computation morning stands in each year, and the morning is derivable from the date alone: a January Saturday in the month's first seven days, in a year from 1943. Nothing reads on any other morning, and nothing at all reads before 1943.

**The announcement (autumn 1942).** The rule's adoption reaches the player on September 5, 1942, the first standing Saturday of that autumn, in the week's notices and in the ledger, in the era's voice and the rule's own figures — judgment call 2 below names the seat.

**The re-keying (September 1, 1975).** On the Era 5 ruling's terms, keyed to Rule 15c3-1 at the law's own effective date: the ceiling falls to **1,500 percent**; a house in its **first twelve months of business** reads at **800 percent**; a **floor of $25,000** stands for a house in the general securities business, and a house under the floor stands judged on the floor alone, whatever its ratio; and the **elective alternative standard** stands as the rule offers it — net capital not less than the greater of **$100,000 or 4 percent of aggregate debit items**, the percentage lowered to **2 percent effective May 1, 1982**, the dollar floor unmoved. Computations before the effective date read the 1943 terms entire, the first computation under the new terms being January 1976's.

**The election's seat.** The alternative standard is a house's election, and no election surface exists in the build's UI idiom. The election therefore stands as a standing house choice in the bankruptcy book — `capitalStandardElection` on the bankruptcy record — with the basic standard as its default reading, exactly as a house that never elected stands. No new screen was invented; judgment call 3 names the surface question for a later ruling.

## The Mapping (TUNING, Under the Decision's Own Label)

Decision 109 settles the figures and the dates and labels the mapping of its two quantities onto the game's ledger TUNING. The mapping as built, stated entire, and kept out of the player's text (it stands in the computation's own comment in `src/engine/marketEngine.ts`):

- **Aggregate indebtedness** is the firm's own standing obligations: the payroll owing — salary and commission share alike — standing on the bankruptcy record; the fixture rent standing owing in the fixture book; and the unpaid closing calls standing owing on the venture book's closed, unsettled holdings. The ledger carries no other firm borrowing. The options desk's writer margin is held out of the firm's cash as it is written, so it already stands out of the capital and is no second leg.
- **Net capital** is the firm's own assets at their standing values, less aggregate indebtedness: the cash; the firm's own holdings at the morning's standing prices — their full market value, not the payment test's sacrifice realization, the capital test reading the book as it stands rather than as a sale would leave it; the taken, unsettled firm offerings at their standing values; and the closed, unsettled venture holdings at theirs. The asset populations are the same ones the house's own net-worth reading counts, so the two readings never disagree about what stands on the book.
- **Fixed assets stand excluded entire**, in the rule's own exclusions: no fixture's value is counted — the rooms' machines are leased in this build, and the one owned set, the radio, stands in no figure — and the value of the Exchange membership stands in no figure either, the game carrying none.
- **Client money stands outside the reading entire** (Decision 98): no client purse, no client account, and no circle member's money is read as the firm's debt or as the firm's asset at any point of the computation. Client-book offering decisions are excluded by their book key; only the firm book's own standings read.

## Proofs (src/engine/capitalTest.test.ts, 10 tests)

- **(a) The 1943 judgment, at once.** Cash of $1,000 against a payroll owing of $30,000 at the computation of January 2, 1943: indebtedness $30,000, net capital −$29,000, judgment landed out of the single reading with `capitalTest: true`, the watch never opened. A house under the line at the same computation — indebtedness of $5,000 against net capital of $175,000 — stands untouched.
- **(b) Nothing before its year.** The same failing book at January 3, 1942 meets no computation and no judgment — the payment test's watch opens, the standing road exactly as it stood — and no computation stands mid-year either.
- **(c) The re-keying.** Indebtedness of $170,000 against net capital of $10,000 (1,700 percent) stands at the 1975 computation under 2,000 and falls at the 1976 computation under 1,500. A book opened in June 1975 reads the 800 percent ceiling at the 1976 computation and falls at 1,000 percent where an older book at the same figures stands under 1,500. Net capital of $20,000 against indebtedness of $1,000 falls on the $25,000 floor alone in 1976 and stands in 1975, the era before the uniform rule carrying no floor. An elected house with net capital of $50,000 falls under the alternative standard's $100,000 requirement; at figures the basic standard judges on its ceiling (indebtedness of $2,000,000 against net capital of $120,000), the elected house stands — the election replaces the ratio entire. The alternative percentage reads 4 at 1976 and 2 at 1983, its requirement unmoved on a zero debit leg.
- **(d) The standing settlement.** A capital judgment over a house holding its own shares: Carry On takes, the book is raised entire, the wage priority is paid first out of the proceeds in the era's own figures (the frozen claim read through the cap and window of January 1943), the event stands recorded on the capital test, and every client purse and holding stands byte-identical across the road.
- **(e) The century stands.** The era progression suite's full traversal completes with all era changeovers (9/9, below).
- **The step itself.** Stepping onto September 5, 1942 carries the announcement in the week's notices and the ledger, and the step before it does not; a cashless house crossing into January 2, 1943 is judged in the step on the capital test, its history speaking the computation; the same crossing into 1942 lands nothing.

## Judgment Calls

1. **The cadence's shape.** The decision gives the judgment at "each annual report computation, on the era's reporting cadence" and labels the mapping TUNING. The build reads one computation a year, at the first standing Saturday of January — the earliest annual reading the Saturday clock can carry, and the one that makes the 1943 start exact.
2. **The announcement's seat.** The news deck is the packs' own data and carries no seat for a code-side announcement. The announcement therefore runs as a week notice and a ledger entry through the channel this build's dated announcements already use — the black-box conversion's notice is its standing kin — rather than by editing pack data that is the Data lane's. Named here, as the choice was the build's to make.
3. **The election's surface.** No surface sets the election in this build; the book carries the standing choice with the basic standard as its default. Offering the election to the player wants a surface ruling of its own.
4. **The first twelve months' witness.** The build keeps no founding field for the standing book, so its opening morning is derived (TUNING): the dynasty's first era record opens the account, a Begin Again book opens at its own first record after the judgment-closed record that ended the book before it, and where no record of the standing book stands frozen yet, the standing era baseline's opening morning is the book's own. A Carry On opens no new book and moves nothing here — the house that carries on is the same house.
5. **The alternative standard replaces, entire.** An elected house reads under the alternative standard alone: no ceiling and no $25,000 floor read on it, its own requirement standing in their place — the rule's own shape for an election, and the reading the proofs carry.
6. **An early election reads its day's law.** An election standing on the book before September 1, 1975 has no alternative to read — the rule that offers it is not yet the law — and the house reads on the basic standard of its day until the uniform rule's morning. No surface in this build can set an election, so the case stands only in the book's terms.
7. **The figures live in the notice, not the record.** The judgment record's shape is unchanged — the flag alone marks the road — so the computation's figures speak in the step's judgment notice, and the Ledger's panel names the test and its manner without figures, rather than growing the record every surface reads.

## Gaps Named

- **Aggregate debit items read zero.** The ledger carries no client margin debit balances — clients do not borrow from the house anywhere in this build — so the alternative standard's percentage leg requires nothing beyond its $100,000 floor, which stands entire. The percentage and its May 1, 1982 keying stand built and proven in the computation's terms; the leg fills the day a client margin book lands, and no debit figure was fabricated for it.
- **No election surface.** As judgment call 3: the election is carried, not offered. A player cannot elect the alternative standard in this build.

## Saves

No save field is required and none is written: the election is an optional field on the bankruptcy record, read with its standing default, and nothing at the save door seats or rewrites it — a save written before this build passes the door exactly as it stood, its bankruptcy record untouched. The saves suite's door proofs stand green (14/14, below).

## Verification

- **Typecheck:** clean (`tsc --noEmit`).
- **Production build:** clean (Vite, built in 10.19 s on this machine).
- **The suite, file by file on this machine** (the combined run's seat limit on this machine is known; the PR's CI is the combined seat): **217 of 217 tests across 13 files** — accessibility 5/5 · capitalTest 10/10 · characterLife 17/17 · encyclopedia 15/15 · eraClose 5/5 · eraProgression 9/9 · instruments 28/28 · marketEngine 27/27 · populationProvenance 11/11 · saves 14/14 · socialBooks 35/35 · staffing 17/17 · techTree 24/24. The eraProgression run was interrupted once by a service restart and re-run entire; its 9/9 is the re-run's.
- **The Mac Mini was not used** — it stands under Gregory's hold until about 5:47 AM EST, Dec 27, 2026. The PR's CI stands as the combined seat for this build.
- **The pre-1943 guarantee** stands on the computation's own gate (no computation morning exists before 1943) and on proof (b): the 1942 reading is the standing road's, figure for figure.
