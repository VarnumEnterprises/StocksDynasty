# Peru's Election — The Announcement (Dec 29, 2026)

Gregory's ruling (Dec 29, 2026, on the decisions sweep): the
election PR #17 built stands unannounced in two places its
report named as gaps — the Desk Tray and the office's counts
do not announce it, and the assistant does not speak it.
Build both: "Announce it both ways — the tray counts it and
the assistant speaks it."

## What was built

- **The tray counts it.** A standing election is waiting
  work on the Venture Desk, and it joins the counts the tray
  and the office already keep, through one reader —
  `getStandingVentureElections` in
  `src/engine/offeringsAndVentures.ts`, which reads every
  holding whose election awaits the firm's answer on the
  record it was taken under. The office's tray badge and
  label (OfficeScreen) add the standing elections to the
  open syndicate items; the Message Tray's third section
  (DeskTrayModal) shows the election in the circulars'
  standing form — "Venture Election Standing · January 19,
  1953", the holding named, its standing stated as the desk
  states it — and the "Decide On The Desks" count carries
  it; the assistant's own restated tray count in her drawer
  carries it too, so her count and the tray's agree.
- **The assistant speaks it.** Her line —
  `ventureElectionAnnouncementLine` — stands among the
  week's notices in the week the election is raised, beside
  the desk's own arising notice: she has laid the election
  before the house, and the answering is the firm's alone.
  The road is the one her other announcements in the weekly
  flow travel (the bookkeeping catch stands in the week's
  notices the week it lands). She announces; she never
  decides (Decision 97) — the answer still comes only
  through `decideVentureElection`, and taking or holding out
  clears the tray count the morning it is given.
- **Once, and only once.** The holding carries a new field,
  `electionAnnouncementDue`. The reconcile records it false
  in the week it raises the election, her line spoken; a
  later week finds it recorded and does not speak again. An
  answered election clears the field with the pending stage
  id.
- **The door.** A save written before the announcement
  stood may carry an election already standing — raised in
  that save's own past, in weeks when her line did not exist
  to speak it. `ensureFullGameBooks` seats the announcement
  due on such a holding (the field absent, an election
  standing, the holding unsettled), and the next weekly
  reconcile speaks it once. A holding whose announcement
  stands recorded either way keeps it as recorded — a save
  and a load do not announce twice — and a holding with no
  election standing passes the door untouched: PR #17's
  byte-for-byte door proof stands unamended, and a Peru
  claim that already landed on its holdout branch under the
  old build keeps its decided past.

## Proofs (peruElectionAnnouncement.test.ts, 4 tests)

On the PR #17 suite's own road — a firm that took Peru's
circular in September 1927, standing at the offer's eve,
Saturday, January 17, 1953:

- **(a)** The tray count reads 0 at the eve and on a founded
  book, 1 from the raising Saturday (January 24, 1953), and
  0 again the morning the firm takes the offer; her line
  stands in the raising week's notices beside the desk's
  arising notice.
- **(b)** Across the raising week and four further waiting
  weeks her line stands exactly once, the tray count holds
  at 1, and the desk's standing notice still names the
  election in the last waiting week; holding out clears the
  count as taking does.
- **(c)** A pre-build save with a waiting election (the
  announcement field stripped, as a save written before the
  announcement stood carries it) gains `electionAnnouncementDue`
  at the door, and the next weekly step speaks her line
  once and records it spoken; the week after is silent.
- **(d)** An election already announced keeps its spoken
  record through a save, the door, and a load, and is not
  announced again — while the tray count still carries it.

## Verification

Typecheck clean; production build clean. Locally, file by
file under this VM's standing load (the per-test clock is
machinery here, as the family reports record — the heavy
files were run with the clock widened, assertions
unmodified): the new suite 4/4; peruElection 7/7 (PR #17's
door proof byte for byte among them); saves 20/20;
populationProvenance 11/11; marketEngine 30/30; firstLayer,
bugSweepSurfaces, and accessibility green but for the
Decision 251 whole-tree sentence scan, which timed out at
its own 30-second house clock — its verdict replicated
outside the test clock on this tree entire: 0 hits. The
PR's CI is the combined seat. No standing figure moved:
the only counts that change are the tray's and the office's
while an election stands, which is the ruling itself.
