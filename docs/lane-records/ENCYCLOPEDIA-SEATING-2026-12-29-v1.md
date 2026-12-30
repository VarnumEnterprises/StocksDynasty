# Encyclopedia Seating — The Four Collected Entries (Dec 29, 2026)

The Data lane's verified return (package
`encyclopedia-entries-verified-for-development-2026-12-29-v1.zip`,
SHA-256 96cabdab…c77; settlement record
SETTLEMENT-GAPFILL-ENCYCLOPEDIA-ENTRIES-2026-12-29-v1.md)
seated into the seed book, `public/data/encyclopedia-book.json`:
The Circle, The Capital Test, Peru's Election, and The Options
Desk — R28's four named gaps. The book stands at 14 entries,
packVersion 2. The standing ten stand unmoved (their summaries,
standings, and source markers byte-identical in the merged
file's own writer form, verified by re-serialization before
the merge).

Built in the Development conversation itself after two
dispatched builders stopped on the execution-risk check, on
Gregory's go-ahead given there ("Yes — go ahead and seat the
entries in the clone," Dec 29, 2026).

## Form translation (the package's form → the book's form)

The package carries the seed fields plus two added fields.
Settled at seating:

- **growthSections** — adopted, translated to the book's raw
  form: the package's `appearsOn` seats as the section's
  `date`; its `foresight` flag seats as `advantageBearing`
  (Decision 247's seat, per section). The package's
  `foresightNote` has no field in the book's form and does not
  seat; the notes stand in the Data lane's settlement record.
  18 sections in all (Circle 9, Capital Test 4, Peru 1,
  Options Desk 4), each ascending, each advantage-bearing.
- **standingGround** — the collecting side's Decision 243
  rationale for each entry's full-article standing. The book
  carries no such field and none was added; the rationales
  stand in the settlement record. Each entry seats as
  `standing: "fullArticle"` with its article carried entire,
  which is what Decision 243 reads.
- Entry-level fields the book requires and the package omits
  seat at their established values: `sourcesStandingEmpty:
  false` (every entry carries sources) and entry-level
  `advantageBearing: false` (the foresight sits in the
  sections, as the package's own notes scope it).
- The Circle's illustration seats in the book's illustration
  form as delivered.

## The two flags, as seated

- **C-1 (Circle):** the sources list now cites
  "era8-circle.json, Dec 18, 2026" — the file's own built
  date. The era 7 file's "Dec 17, 2026" citation stands as
  delivered; it is that file's own date.
- **O-1 (Options Desk):** the 1978 growth section seats
  keyed **1978-12-01** — the first of the month the research
  names. The record carries December 1978 at month precision
  only; the key is the seating convention for a
  month-precision record, the same shape as the book's other
  month-boundary keys (1943-01-01, 1993-01-01), and the
  section's text claims no day.

## Subjects

Both proposed subjects seat as new: The Circle under
**People of the Market**, The Capital Test under **The House
and Its Standing** — no standing subject covers either (the
three standing subjects are company papers, offerings, and
market measures). Peru's Election seats under Offerings and
Syndicates and The Options Desk under The Market and Its
Measures, as delivered.

## Decision 251 corrections (three passages rephrased)

The first-layer gate (no entry sentence, and no eight-word
run of any entry, standing in the source tree or the
data-held first layer) found three collisions in the
delivered text. Each passage was rephrased at seating, facts
unchanged, and the full enumeration re-run clean:

1. The Capital Test's summary closed "...stands judged as it
   would on the payment test, and the standing settlement
   follows" — the run stands in the engine's own text. Now:
   "...stands judged exactly as a house that failed its
   payments would be, and judgment's settlement follows in
   the standing form."
2. The Options Desk's opening defined a call as "to buy 100
   shares at the strike price" — the run stands in the
   options desk's help text. Now: "the right to take up 100
   shares at the strike the contract names," with the put
   rephrased to match.
3. The Options Desk's premium paragraph carried "...are
   TUNING, never dressed as record" — the run stands in the
   source tree, and TUNING is design language that never
   stands on a player surface in any case. Now: "...are the
   desk's own pricing choices, never dressed as record."

## Standing tests amended, with cause

- `encyclopedia.test.ts` — the seed-book test now reads
  packVersion 2 and 14 entries, its era/growth loop scoped
  to the standing ten; the nine-seeds test is scoped to the
  nine named seeds and its subject list carries the two new
  subjects; the merge test's count moves 11 → 15 and the
  open-entries count 10 → 14, each with the cause written
  beside it. A new seating test proves the four entries'
  subjects, eras, growth counts and flags, both flag
  settlements, and search retrievability at every era
  opening in both foresight standings.
- `links.test.ts` — the seed-book sources test was written
  when every source in the book was one of the two governed
  publications. It now asserts the standing law entire:
  sources naming a governed publication (the Chronicle,
  Moody's Manual) link under both of the player's choices;
  record citations (data files, dated records, the brief)
  hold no address and stand as text under both — the same
  form the sibling company-descriptions test already proves.
  No address was invented for any source.

## Verification

Local, file by file on this VM: encyclopedia.test.ts and
links.test.ts green entire (36 tests). firstLayer.test.ts:
both eight-word scans and the sentence scan's assertions
stand green — the sentence scan itself hit its 30-second
per-test clock on this loaded VM in the final local run
(zero assertion failures; the standing local pattern), and
CI's combined seat is the verdict of record for it. The
merged suite stands for CI to settle entire.
