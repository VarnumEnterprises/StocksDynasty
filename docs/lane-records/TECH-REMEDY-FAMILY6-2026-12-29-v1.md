# Tech Remedy — Family 6: The Messages, Built (2026-12-29, v1)

The build of the sixth family of the tech-remedy walk (record: TECH-REMEDY-WALK-2026-12-29-v1.md, Family 6 section), on Gregory's rulings of Dec 29, 2026. Both nodes were COST ONLY in the audit; both now carry a ruled benefit. One branch, one PR into develop; main untouched.

## 1. TWX Teletypewriter Exchange — The Confirmation Travels by Wire

**The settlement.** The venture and syndicate paper's arrival was examined class by class, and the postal delay does not live where a first reading would put it:

- **The circulars themselves carry no postal delay in current play, and none was invented.** A circular is offered at its meeting Saturday and decided at the desk that morning (Decisions 113, 181, 182 and the Step 9 register). Their offer-morning standings are settled law proven in standing tests; a blanket arrival delay would have broken the Peru election, era progression, and era close takes. Stated plainly: the out-of-town paper's *arrival at the desk* is meeting business, not post.
- **New Issues offerings carry no postal delay either** — their announcement-lead machinery (Decision 238's calendar) is the ruled road, and it stands untouched.
- **Client order slips carry no postal delay** — a client's order is placed at the desk in conversation (the client book's order machinery), and no postal leg exists in play to retire.
- **The delay honestly lives on the return leg: the syndicate's written confirmation of a pledge.** Decision 213's own words name the class — "out-of-town orders and confirmations … arrive written and standing." A pledge is the desk's order sent out of town; its confirmation is the paper that comes back. That is where the post's road now governs.

**What was built** (`offeringsAndVentures.ts`, `types.ts`): the venture book gains `pendingPledges` — each carries the venture's id, the pledge morning, the confirmation morning (the pledge Saturday + 7), and the venture record itself, so the Step 9 terms-in-the-save rule holds for a pledge exactly as for a holding. Accepting a circular without the teletypewriter stands the pledge in the post for one week: the desk's ledger carries the pledge entry, the decision speaks of the pledge standing in the post, and the Venture Desk shows a "Pledges in the Post" notice naming each pledge and its confirmation morning. At the confirmation Saturday's reconcile, the syndicate's written confirmation reaches the desk — a dated notice names it — and the holding seats with its full terms, closing, calling, and settling exactly as before (a closing crossed during the post week lands in the same pass). With the teletypewriter held, the pledge seats the morning it is made, exactly as the game has always played. Passing a circular needs no confirmation and is unchanged. A second decision on a circular whose pledge stands in the post is refused, as a decided circular always was. Carry On clears standing pledges with the old book, as it clears holdings.

**The Family 3 overlap, named as the brief directed:** the fax ruling (Family 3, landed on develop before this build rebased onto it) gives the circular's *arrival line* the wire's form where a fax machine stands — the morning itself never moves, by that build's own words. The two rulings meet on the same paper without touching: the fax speaks for the circular's arrival at the desk; the teletypewriter governs the confirmation's road back. This build was made to develop's timing as it stood, and the rebase carried both whole.

## 2. Electronic Mail and Messaging — The Answer Inside the Week

**The settlement.** The correspondence machinery was read for where an answer actually waits:

- **The asked counsel needs no remedy and was not moved.** Asking a circle confidant for counsel is a desk conversation, dealt the moment it is asked in every era (the standing Era 1 tests assert the instant dealing; the node cannot exist before 1993 in any case). Email cannot speed a conversation.
- **The correspondence that travels is the volunteered counsel** — the letter a standing confidant sends unasked, which today rides the monthly road: one pass a month, on the first advance landing in a new month. That is the exchange the ruling names ("counsel and memoranda trade in weeks today").

**What was built** (`socialBooks.ts`): when the firm holds Electronic Mail and Messaging, the circle reconcile runs a **weekly volunteer pass** beside the monthly one — the same guards (an open account, standing at the confidant line of 70, no counsel already standing), the same dealing machinery, the same counsel lines and notice, the standing one-in-two rate re-keyed to the week (`{seed}|volunteer-week|{member}|{week}`). A volunteered counsel can therefore land on any week's Saturday, and a second exchange can follow inside the same month — the correspondence has become a conversation. Without the node, the monthly road governs entire, untouched. The node's chain position stands exactly as the tree has it (behind the WORM archive); nothing was re-gated.

## Save Format

One addition, seated at the door with its established default, proven both ways: `ventureBook.pendingPledges` defaults to an empty book on any save that predates it (`marketEngine.ts`, beside the standing Step 5 door), and a standing pledge round-trips whole through the save door — both proven in the new suite.

## Standing Figures That Moved

None. Every settled figure the suites pin — the Peru election standings, the era cards, the century traversal, the venture desk's settled cash — stands exactly where it stood. Three standing tests asserted the *old seating morning* itself (the Step 9 meeting-Saturday test, the Step 9 terms-in-the-save test, the Venture Desk test in the Era 1 engine suite); each was re-shaped to the ruled form with the cause written beside it, and each test's substance — the acceptance mornings, the terms riding in the save from the take morning, the pledge-then-call discipline — is asserted entire in the new shape.

## Tests

New suite `src/engine/messageFamily.test.ts` (5 tests): the TWX road both ways on the standing Radio Parts circular (without the wire: pledge stands in the post, confirmation dated a week on, holding seats that Saturday and closes on its closing terms; with the wire held: the pledge seats the morning it is made); the save door both ways (a pre-Family-6 save seats the empty default and nothing else moves; a standing pledge round-trips); the email road both ways on a constructed confidant circle (without mail, volunteered counsel lands only on the month's gate weeks; with mail, counsel lands on non-gate weeks too, and the run is deterministic).

Whole suite, run file by file on this machine: **317 tests, all passing** (312 standing + 5 new). The century-traversal tests exceed their in-file time caps under this machine's parallel-build load; each was verified to the last assertion with only its cap raised (a throwaway copy, deleted after), and the combined seat is CI, as the lane's standing practice has it. Typecheck clean.
