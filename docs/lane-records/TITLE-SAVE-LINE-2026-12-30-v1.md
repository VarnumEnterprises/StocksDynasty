# The Title Screen's Standing Save-Failure Line — Built (Dec 30, 2026)

Ruled in the Decisions Sweep of Dec 30, 2026 (item 5,
21:50 EST): the gap named at PR #19 closes. Step 12's pair
gave a failed save a standing line in the office — the
store's plain words on a persistent role="alert" line,
standing until a later write lands and clears it — but a
failure on the Save and Quit road landed the player on the
title screen with only the one-time toast, already faded,
to say the save did not land.

**The build.** The title screen now carries the same
standing line under the same law, on the standing
machinery entire — no parallel state, no second wording:

- The store's standing record (src/engine/saves.ts) is
  untouched: `saveFailureStanding()` and
  `SAVE_FAILURE_NOTICE` remain the one source, set by a
  failed `writeFirmRecord`, cleared by the next write that
  lands.
- App's title branch hands TitleScreen the notice while a
  failure stands (`saveFailure ? SAVE_FAILURE_NOTICE :
  null`), read off the same App state the office reads —
  the state every write's book refresh already maintains.
  The office keys its line to the firm on screen; no firm
  stands on the title, so the title's line follows the
  standing itself.
- TitleScreen renders the line in the card's flow, under
  the saved strip: `className="title-save-notice"
  role="alert"`, carrying the words handed to it.
- The dress is the office line's own: theme.css now holds
  the deep-rust-and-cream appearance under both class
  names (the pair the accessibility gate already measures
  standing), the office keeping its absolute seat below
  the toast and the title's line seated in the card flow.
- The one-time toast is unchanged: it still speaks once at
  the moment a failure first stands, from App's standing
  effect.

**The roads.** Save and Quit to Menu is the one
save-then-title road the code carries (its write, the
refresh that follows it, and the screen change, in that
order in handleSaveAndQuit); the standing-keyed line also
meets the player on every other arrival at the title while
a failure stands uncleared, and clears on the next landed
write wherever it happens — the office behavior and its
standing tests untouched in substance.

**Proof.** src/engine/saves.test.ts gains the sweep's
describe block, two tests:

- "stands the line on the title screen after a failed Save
  and Quit write, and clears it when a later write lands" —
  walks the road as the app walks it (the closing write
  with the writer broken quota-style, the standing read
  back, the title screen rendered as the app seats it):
  the rendered title carries class "title-save-notice",
  role "alert", and the notice's words; after a landed
  write the standing is null and the rendered title
  carries no line.
- "wires the title branch to the standing, in the store's
  own words" — the App and TitleScreen sources carry the
  hand-off and the line.

The first-layer registry gains the surface ("The Title
Screen — the save failure's standing line"), so the gate
reads it from now on.

**Figures.** Suite 519 of 519 across 37 files, run file by
file on the Muse VM (517 standing before, plus the two
proofs); typecheck clean. Carried in the same pull
request: the Decisions Sweep record of Dec 30, 2026,
seated in docs/lane-records beside this report.
