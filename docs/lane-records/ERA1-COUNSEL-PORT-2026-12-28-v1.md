# Era 1 Counsel Line Banks — The Port (2026-12-28, v1)

The fifth build of the Dec 28, 2026 queue. Base: `develop` at `a373880`
(PR #17 merged). Branch: `feat/era1-counsel-lines`. Landing form: pull
request into `develop`, unmerged by the builder; nothing pushed to
`main` or `develop`.

## The gap and the commission

Step 8 built the counsel machinery entire — at A Confidant standing a
circle member gives counsel, and Meenan's inversion is honored — but
Era 1's authored counsel lines were never ported: the dealing composed
each Era 1 confidant's words from his register's counsel character and
topics, so Era 1 counsel spoke without its authored text. Gregory
commissioned the port Dec 28, 2026.

## Where the reference banks live, and their shape

The reference build's `assets/text/era1-line-banks.json` carries, under
its `banks` record, eighteen counsel banks: one per Era 1 member per
ask — `counsel<Member><Ask>` for the six members (Livermoor, Barook,
Meenan, Durand, Kenneday, Cotton) and the three asks (Market, Company,
Book) — three lines to a bank, **54 lines in all**. The file's own
provenance states the discipline: hand-written under Decision 89, the
seeded variation engine deals from the banks and composes nothing at
runtime beyond the marked slots; the counsel banks were added for the
six of Era 1 under Decisions 84 to 90; the lines are written in each
investor voice from the research record, are dated by the morning that
deals them, and carry no market fact beyond the company and the lot the
dealing fills. The only slots any line carries are `{company}` and
`{shares}`. Meenan's banks are written as the warnings his inverted
counsel gives, under the People Rulings of December 8, 2026. Written
without apostrophes throughout, as the file stands.

The reference's dealing (`makeCounsel` in its circle state) names the
bank from the member and the ask, deals one line by the variation
engine, fills the two slots from the dealt facts, and stores the words
as spoken on the counsel offer.

## Where the lines seat in this build

- **`src/data/counselBanks.ts`** (new): the banks as a lines record,
  `ERA1_COUNSEL_BANKS`, keyed by investor id, then by this build's own
  ask names (`market` / `company` / `book` — the reference's
  Market/Company/Book, the same three asks), three lines to a bank in
  the reference file's order. The module's header carries the
  provenance and the discipline, in the pattern of the build's other
  data registers (the staffing pool, the technology tree): the data
  stands in the register, and the engine carries the law that reads
  it. The text was seated by generation from the reference file, not
  by hand transcription, and verified literal for literal (below).
- **`src/engine/socialBooks.ts`**: `dealCircleCounsel` now deals a
  banked member's words from his bank for the ask — the line picked by
  the variation hash under the key `counsel-text` (the reference's own
  key name, in this build's hash discipline), its `{company}` and
  `{shares}` slots filled from the dealt facts. A member with no bank
  speaks in the standing composed form, from his register character
  and topics, exactly as before. The volunteer dealing rides the same
  function, so a volunteered counsel from a banked member speaks his
  authored words too. No other machinery moved: the offer record, the
  fortnight, the following, and the urged settlement are untouched.
- **Meenan's inversion** stands where it always stood — in the
  following, not the text. His dealt words are now his bank lines
  entire: the warnings themselves, naming the company his counsel
  ranges over. `circleCounselInverted` is unchanged, his contrary
  note still prints on his page and still rules the inversion, and
  heeding still moves no money. The old contrary-note composed frame
  stands only for an inverted member with no bank of his own; none
  stands in the population today.

## The census

**54 lines found in the reference's Era 1 counsel banks; 54 seated;
0 unseated.** Every bank found its seat: the reference's keying
(member × ask) and this build's selection form (member × the same
three asks) are the same shape, so no line was forced and none was
dropped. Verbatim standing: the seated record was generated from the
reference file and then read back and compared literal for literal
against it — all 54 lines match, in order, character for character.

## Proofs (socialBooks.test.ts, 4 new tests; the file stands 41/41)

- **(a) Member by member, ask by ask:** each of Era 1's six, seated
  as a confidant and asked through the standing machinery
  (`askCircleCounsel`), is dealt a text that is exactly one of his
  own bank's lines for that ask, its slots filled from the dealt
  offer's own company and lot — for the market and company asks, and
  for the book ask against a firm holding. No dealt text carries a
  slot residue, and none carries the composed form's frame.
- **Meenan:** his market counsel stands `inverted` and its text is
  one of his warning bank's lines, filled — the inversion honored in
  the following, as the standing heeding test continues to prove.
- **(b) The census, in the suite:** the record's keys are exactly
  Era 1's six register ids; every bank holds three asks of three
  lines; the total is 54; every line is non-empty and carries no slot
  beyond `{company}` and `{shares}`.
- **(c) No other era changes:** a later era's confidant (Era 2's
  Barook) holds no bank in the record and is still dealt the composed
  form — his text opens with his register's counsel character and
  carries the composed frame. No later-era register or dealing code
  was touched.
- **(d) The suite and the saves:** the full suite stands green
  (below), the century traversal included, and the saves suite stands
  14/14 — the port is data and dealing only, no save shape moved, and
  a counsel already standing in a save keeps the words it was dealt.

## Verification

- Typecheck clean; production build clean.
- Full suite file by file on this VM: **236/236 across 15 files** —
  accessibility 5 · capacity 7 · capitalTest 10 · characterLife 17 ·
  encyclopedia 15 · eraClose 5 · eraProgression 9 (the century
  traversal) · instruments 28 · marketEngine 27 · peruElection 6 ·
  populationProvenance 11 · saves 14 · socialBooks 41 ·
  staffing 17 · techTree 24. Zero standing tests needed updating:
  the standing counsel tests assert the dealing's facts (name, lot,
  fortnight, determinism, the following, the lapse), not the composed
  wording.
- The Mac Mini was not used (Gregory's hold). The PR's CI is the
  combined seat.

## Judgment calls

1. **The seat.** The banks stand as a lines record in `src/data/`
   rather than as a new file in `public/data/`: the public data chain
   carries the era packs the loader seats per era, while these banks
   key by investor id across the register — the build's standing form
   for such a register is a data module the engine reads (the
   staffing pool and the standing-alone thresholds are the
   precedents).
2. **The dealing key.** The line is picked under the key
   `counsel-text` — the reference's own key name — inside this
   build's variation-hash discipline (`seed|kind|investor|date|ask`),
   so the same morning deals the same line in every run, as both
   builds' laws require. Which of the three lines a given morning
   deals can therefore differ from the reference's pick for the same
   morning; the bank, the slots, and the determinism are the port's
   substance, and they stand entire.
3. **Meenan's register character and topics** no longer drive his
   dealt text (his banks speak instead), and the same holds for the
   other five banked members: their `counselCharacter` and
   `counselTopics` stand in the register as written, unused by the
   dealing while a bank stands. Nothing was removed from any
   register.
4. **Proof mornings.** Each member is proven on a morning his own
   field stands priced: 1928-06-02 for five (the morning Liberty
   Radio lists), 1929-06-01 for Durand, whose motor name
   (Hartwell Motor Car, by his market route) first prices in the
   spring of 1929. A dealing against an unpriced field honestly
   refuses, in both builds; the mornings are the men's own, not a
   machinery difference.

## Gaps named

- **No counsel banks exist for any later era — in the reference
  itself.** The reference's line-banks file is Era 1's alone; its
  provenance names the banks as written for the six of Era 1. Later
  eras' members therefore keep this build's composed form, as they
  have since Step 8. That is a population gap in the source, not a
  porting loss: there was nothing further to port.
- **The reference file's other banks stand outside this
  commission.** The same file carries the tray build's
  correspondence, memorandum, and assistant banks; this port took
  the counsel banks only, as commissioned. This build's own text on
  those surfaces stands as it was.
- **The price stands on the offer, not in the line.** The reference
  lines carry no price slot, so a banked counsel's words no longer
  speak the morning's price inline as the composed form did; the
  price stands on the counsel offer's own record and card, as it
  does in the reference. Nothing was added to any line to carry it.
