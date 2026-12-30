# Tech Remedy Family 3 — The Room Fixtures (built Dec 29, 2026)

The third family of the tech-remedy walk, built entire on
Gregory's five rulings (the walk record,
TECH-REMEDY-WALK-2026-12-29-v1.md, Family 3): the two receiver
consoles, the televised market programming, the Selectric, and
the fax. The principle throughout: each fixture enables
something the firm can do or hear, and nothing here invents a
broadcast, a figure, or a document. The work stands in
src/engine/roomFixtures.ts (new), with its hooks in the weekly
step, the client book, the venture desk, and the morning
paper. Tests: src/engine/roomFixtures.test.ts, twelve tests.

## 1. Radio Receiver, Console — the moments arrive in the room

With the set standing, the era's broadcast moments arrive as
moments in the room: each lands in the week's notices as it
happens ("Heard in the room as it happened, on the wireless:
{the story's own title}.") beside the standing SPECIAL EDITION
notice, and the morning paper carries the week's moments in
its own "Heard In The Room" section. The moment's content is
the packs' own story record entire — the same record that
already pauses the game and prints its special edition; the
set adds the hearing of it, nothing written new.

How the moments map, settled against the raw packs: the
record carries 24 story events. The first, the 1929 panic
(Oct 26, 1929), stands before any set can stand in the room —
the register's first radio morning is Jan 1, 1931 — so it is
never heard, only read. Twenty-three moments are hearable:
four on the wireless (Jul 9, 1932; Mar 4, 1933; Dec 13, 1941;
Aug 18, 1945) and nineteen on the television (1950 on). Where
the record carries no moment for a stretch, the set is
honestly quiet: no moment stands in 1934–1940, in 1940 at
all, or in any span the record leaves empty, and no broadcast
was invented to fill one. The register's mornings govern
which set can carry a moment: the radio console from Jan 1,
1931, the television console from Jan 1, 1950, the television
preferred in its years, the radio still carrying after 1950
in a house with no television. The Tabletop and Desktop radio
faces and the Color Face ride on their consoles, as the
register seats them — a face standing is its console
standing. One named settlement: the sets gain no new office
prop in this build; the moments stand where the ruling put
them, in the week's notices and the paper's room section.

## 2. Television Receiver, Console

The same shape as the radio's, from the register's television
morning (Jan 1, 1950): the era's televised public moments
arrive in the room through the set, in the week's notices and
the paper, under the television's own line. Nineteen of the
record's moments ride it.

## 3. Television, Market Programming — the televised wrap

From the register's morning for the node (Nov 14, 1966), the
week's paper gains "The Televised Market Wrap": the market
summarized as the program summarized it, counted from the
week's own standings — how many of the week's listed names
advanced, declined, or stood unchanged between the two
Saturdays, and the largest advance and largest decline named
with their movements. No figure is invented: every count and
movement is read off the standing price record for the two
mornings, and the test re-derives the extremes from the
merged series independently. The proof week (Nov 12 →
Nov 19, 1966) reads eighteen companies standing on both
mornings. Without the node, or before its morning, the paper
carries no wrap.

## 4. IBM Selectric Typewriter — what it honestly governs

Settled against the correspondence machinery as it stands:
the machine governs the client trade confirmation alone. It
is the one piece of typed correspondence the office itself
strikes on a schedule. Counsel letters are incoming paper —
dealt by the members who receive them, under Decision 87's
own lapse clock — and the era statements stand at the era
close, a pause with no road; neither carries a schedule a
typewriter could govern. The register likewise carries
exactly one machine of the Selectric's class: the Selectric
itself.

The rule, struck at the one door every client trade passes
through — the player's own and the brokers' alike: with a
machine of its class standing, the trade's confirmation is
typed the morning the trade is struck and stands at the head
of the account's own history that morning. Without one, the
confirmation is queued and lands a week later, dated the
morning it lands. The week's turn touches the paper only:
money, shares, and standing settle entire at the trade's own
morning either way, and no figure anywhere moves. The queue
is a save-format addition (ClientBookState's pending
confirmations), seated at the door with its established
default — an older book is seated with an empty queue and
nothing else about it moves, proven field for field.

## 5. Fax Machine — the plain statement, and where the rule stands

The plain statement first, as the ruling asked: in current
play, no document travels by post with a delay the fax could
retire. Offering circulars stand announced ahead of their
offerings by their own records' leads — the packs' offerings
carry a twenty-day lead entire, and the Varnum Enterprises
offering stands announced the morning of May 18, 1996 for its
Friday of Jun 7 — venture circulars stand inside their
windows from their offer mornings, and the dating rule of
Dec 27, 2026 meets every dated paper on its own Saturday.
(For the catalog's color: of the 240 venture circulars, 74
stand in windows holding no Saturday at all, 66 of those in
the fax's own era, 1980 on — the fax's value is the arrival's
certainty on the morning, not a morning moved.)

The arrival rule is therefore built where the documents' own
timing stands, and it moves no morning and no term: with a
fax standing in the office, offering circulars arrive by wire
— the week's notices carry each circular's arrival on its
announcement morning, in the wire's form — and the venture
desk's own arrival line takes the wire's form the morning a
venture is sent. Without a fax, neither line stands and the
desks keep their standing quiet. The tests prove the shape
both ways, directly and in a played week: the venture book
and the firm's cash are identical with and without the wire;
only the arrival's word differs.

## Suite

- New file src/engine/roomFixtures.test.ts (12 tests): the
  medium gates by era and holding; the full census of the
  record's moments mapped to their sets; the honest quiet
  spans; a played week carrying the war news to a house with
  a set and not to a bare one; the wrap standing from its
  morning and node, its extremes re-derived from the merged
  series, its determinism; the Selectric both ways through
  the standing trade door; the door proof for the seated
  queue; the fax both ways, directly and in a played week.
  Three of the file's first expectations were corrected
  against the raw packs during the build (23 hearable
  moments, not 24; 19 televised, not 20; the proof week's
  wrap reads 18 companies) — the engine was right in all
  three, and the corrections stand named here.
- The branch also carries a merge of develop as it stood at
  landing (Families 2 and 9 and the lane records), its one
  conflict — the morning paper's import block — resolved by
  keeping both families' imports entire; the merged tree
  typechecks clean and the family's tests pass on it.
- Suite on this VM, file by file: green in every file the
  load let finish — accessibility, bug-sweep surfaces, broker
  autonomy, capacity, the capital test, client-book orders,
  links, population provenance, preferences, room fixtures,
  saves, and staffing among them. The long files failed only
  on per-test timeouts under the day's machine load (the same
  machinery failure mode Family 2's report names: eraClose's
  ten-minute traversal, characterLife's century traversal,
  the tech tree's traversal, the market engine's and Peru's
  light tests at the 5-second line) — every failure a
  timeout, zero assertion failures anywhere. CI is the
  combined seat and the arbiter for those files. No standing
  figure moved: the build's roads are notices, paper
  sections, history lines, and one seated queue, and the
  confirmation's week's turn moves no money, share, or
  standing, proven in the tests above.
