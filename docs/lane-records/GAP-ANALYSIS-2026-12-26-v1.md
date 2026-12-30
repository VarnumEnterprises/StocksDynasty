# Gap Analysis — The Adopted TypeScript Build Against Everything Built or Planned

**Date:** December 26, 2026 · **Authority:** Gregory's words of December 26, 2026 — "look for anything we had built or planned which is missing from this build — show me next steps to finish things up while we wait for Data lane to finish its work."
**The build under examination:** the adopted TypeScript line (strict TypeScript + PixiJS 8 + React 19 + Vite + Tauri), standing tree `~/workspace/stock-century-game/ts/repo/`, intake-verified December 26, 2026 (9/9 tests, typecheck clean, production build clean).
**The expectation side:** design brief v130 (Decisions 1–261), roadmap v25, the Flutter app at head 2469180 (`flutter/repo-tree/`, 49 app files and 38 package files), and its 79 build reports under `flutter/`.

## Method

- The intake report (`ts/ADAPTATION-INTAKE-2026-12-26-v1.md`) is taken as settled: its four deviations (bankruptcy law, fixture economics, population provenance, legacy duplication) enter this register as known entries, cited, not rediscovered.
- The handoff's "Worker 01" feature CSV was checked for and **does not exist** in the handoff folder — the only CSV-named artifact is a built web-worker bundle. Nothing in this register rests on it.
- Per the lane's Glimmer use plan, a first-pass extraction of roadmap v25 was run on the Glimmer Mac seat (one ask, roadmap text only). Its output was verified line by line against the roadmap as read directly; it agreed throughout the range it covered and truncated at the 0.20.x lines (its output limit), which the direct read covers. No register entry rests on Glimmer output alone — every state below was verified in the TypeScript tree or the Flutter tree by direct reading and search.
- **Dependency classes:** BUILDABLE NOW = runs on the trial packs and assets already in hand (all nine trial packs, all nine era client rosters, circle and rivals datasets for all nine eras, news decks for all nine eras, company descriptions, the encyclopedia seed book, and the index-levels asset — all inventoried in the Flutter app assets). WAITS FOR DATA = needs the Data lane's verified packs or its research and collecting programs.

## Counts

44 register rows: **7 PRESENT · 12 PARTIAL · 5 DEVIATES · 19 MISSING · 1 WAITS FOR DATA as its whole substance.** Of the 44, **41 carry work that is BUILDABLE NOW** (two of them — R29 and R32 — are split: machinery buildable now, population or set waiting on Data), **1 waits wholly on Data** (R27), and **1 is held by Gregory's ruling, not by Data** (R43, the music and sound line).

## The Register

### A. Engine Law and Economics

| # | Item | Source | State in the TS build | Evidence | Dependency |
| --- | --- | --- | --- | --- | --- |
| R1 | Core settlement engine: weekly/monthly stepping, integer eighths-of-a-cent math, dividends, stock dividends, corporate actions, delisting from the record, average cost basis | Decisions 10, 92; DATA-FORMAT v12 | **PRESENT** | `src/engine/marketEngine.ts` whole; 574-Saturday traversal test | — |
| R2 | Era truth: no look-ahead in prices, listings, news, bios, offerings | Decisions 10, 136–137 | **PRESENT** | Intake §3.1 row a, file and line | — |
| R3 | The bankruptcy road: unpayable settlement as trigger, one-further-settlement grace (judgment at the second), sacrifice liquidation at 90%, payroll owing paid first capped per statute, Carry On / Begin Again, empty-firm terminus | Decisions 8, 98–106, 253–255 | **DEVIATES** — the apparatus is absent; a tier-flag insolvency test stands in its place | Intake §3.1 row c (`marketEngine.ts:1617–1620`) | BUILDABLE NOW |
| R4 | Fixed NYSE commissions, Era 1 schedule | Decision 92 | **PRESENT** for Era 1 | Intake §3.1 row d | — |
| R5 | Commission evolution across the century: schedule changes, negotiated rates from May 1, 1975, discount era, zero from October 7, 2019 | Decisions 92, 146, 168 | **MISSING** — one hard-coded table | `marketEngine.ts:332–372` is the only schedule | BUILDABLE NOW |
| R6 | Fixture economics: monthly leases (ticker $25/mo, $30 from the 1930 black-box conversion; Trans-Lux $50/mo) | Decision 95; Technology Pass settlements | **DEVIATES** — no lease machinery exists; the Trans-Lux stands at a $1,200 purchase | Intake §3.1 row h (`marketEngine.ts:58`) | BUILDABLE NOW |
| R7 | The Technology Tree: 55 nodes in 13 families, the qualification law (date + prerequisite + cash + era-event gate + size measure), every node priced, the Supply Catalog page | Decisions 188–230; line 0.14.x (closed in Flutter, TECH-TREE-BUILD-2026-12-20) | **MISSING** beyond one node — the Trans-Lux is the only purchasable item; two further fixtures stand as non-purchasable "horizon" cards | `TickerCatalogModal.tsx` carries the Trans-Lux card plus black-box and radio/television horizon cards; no tree, no qualification law | BUILDABLE NOW (the settled catalog stands in Flutter `technology.dart` and the brief) |
| R8 | Broker pay on the books (salary plus commission share per broker served, paid from firm cash on the era's payday) and the staffing system: hiring from a candidate board, book capacity capped by staffing, capacity drift | Decisions 93, 105; STAFFING-BUILD-2026-12-08; HOUSE-ECONOMICS-BUILD-2026-12-08 | **MISSING** — a flat $10 weekly salary for an unnamed establishment is the whole of it | `marketEngine.ts:56, 1354–1362`; no staffing or hiring code anywhere in `src/`; Flutter `staffing.dart` (1,027 lines) and `house.dart` (2,653 lines) carry the built systems | BUILDABLE NOW |
| R9 | Starting capitals $25,000 / $14,000 / $14,000 | Capital Retune, Dec 24, 2026 | **PRESENT** | Intake §3.1 row f | — |
| R10 | Seeded variation (no runtime AI) and Hardcore venture randomization from the run's seed | Decisions 89, 51; HARDCORE-VENTURE-RANDOMIZATION-BUILD-2026-12-12 | **MISSING** — no run seed; the venture catalog is fixed for every run and posture | No seed or randomization in `src/engine/marketEngine.ts` or `offeringsAndVentures.ts` | BUILDABLE NOW |

### B. Eras, Rooms, and the Visual Direction

| # | Item | Source | State in the TS build | Evidence | Dependency |
| --- | --- | --- | --- | --- | --- |
| R11 | Era progression: the packs chain at the changeovers; the full century playable era by era | Decision 253; era lines 0.6.x–0.13.x (closed on the fictional basis in Flutter) | **MISSING** — Era 1 only; one pack loaded; no loader, no changeover | No `eraManifest` or chaining code in `src/`; `public/data/` holds Era 1 files only | BUILDABLE NOW (all nine trial packs stand in the Flutter assets) |
| R12 | Era close and the Era Report Card: the era's standing computed and shown at each changeover | ERA-REPORT-CARD-BUILD-2026-12-08; REPORT-CARD-BANDS-BUILD-2026-12-11 | **MISSING** — no era-close surface of any kind | No report, review, or transition component in `src/components/` | BUILDABLE NOW |
| R13 | The Legacy Report at the century's close | Decision 172; line 0.13.x as closed | **MISSING** | No legacy surface or computation in `src/` | BUILDABLE NOW (its form rides on R11/R12) |
| R14 | The nine era rooms in their final forms, the technology states inside each room (Era 1 alone has six standings), one layout law with new buildings at Eras 4 and 7 | Decisions 119, 120; Final Office Pass (Mockups 29 v13, 33 v5, 35 v12, 37 v9, 39 v6, 41 v6, 43 v6, 45 v6, 47 v1); ERA2–ERA9 room and transition builds | **MISSING** beyond Era 1 — one room, one standing, plus the Trans-Lux overlay | `src/config/roomLayouts.ts` holds a single Era 1 manifest; `public/art/` holds one office painting | BUILDABLE NOW (manifest machinery and art production are this lane's work, not Data's) |
| R15 | The painted-scene direction: painted scenes with the living elements composited by code | Decision 260, carried by Decision 261 | **PARTIAL / DEVIATES in composition** — the medium conforms (one painting, PixiJS atmosphere, coded overlays and figures); the composition is the handoff's straight-on room, not Mockup 29 v13's settled composition, and no per-state paintings exist | `public/art/office-era1.png`; `PixiOfficeScene.tsx`; the Flutter line's per-state paintings (Painted-First Build) stand as the reference | BUILDABLE NOW |
| R16 | Index levels and the market benchmark (the actual Dow; cross-verified weekly index series) | Dow reversal, Dec 16, 2026; `index-levels-v1.json` (7,368 steps) in the Flutter assets | **MISSING** — no index or benchmark anywhere in the build | No index reference in `src/` outside the encyclopedia text | BUILDABLE NOW (the asset is in hand) |

### C. People and the Social Books

| # | Item | Source | State in the TS build | Evidence | Dependency |
| --- | --- | --- | --- | --- | --- |
| R17 | The Client Book: key clients seated with their own cash, the pooled book, the segregated wall, the conduct law, arrivals and exits, closed records preserved, date-gated bios | Decisions 94, 98, 100, 62, 90, 254 | **PRESENT** for Era 1 | Intake §3.1 rows e1, g; `src/engine/clientBook.ts` | — (eras 2–9 rosters ride R11) |
| R18 | The demo's legacy client and syndicate, duplicated beside the real books | Structure; intake §3.1 row j | **DEVIATES** — Arthur Pendelton ($8,000, hard-coded) runs in parallel with the twelve-client book; the Hudson River Bridge Syndicate exists in both venture systems | `marketEngine.ts:191–227`; `offeringsAndVentures.ts:301`; `DeskTrayModal.tsx:42` | BUILDABLE NOW |
| R19 | The Inner Circle: the handed-on circle, warmth bands, counsel and career events | Decisions 84–88, 101; INNER-CIRCLE-BUILD-2026-12-08 | **MISSING** — no circle engine or surface; the datasets for all nine eras stand unused in the Flutter assets | No circle code in `src/`; `flutter/repo-tree/app-wiring/assets/clients/era*-circle.json` (9 files) | BUILDABLE NOW |
| R20 | Rival firms: player-selected houses at the founding, standings carried in the paper | Decisions 25, 101; RIVALS-BUILD-2026-12-08; roadmap 1.3.x deepening | **MISSING** — no rivals engine, no founding selection, no standings; the datasets for all nine eras stand unused | No rivals code in `src/`; `assets/clients/era*-rivals.json` (9 files) | BUILDABLE NOW |
| R21 | Standing bands in era voice: the firm's band over Decision 101's thresholds, the house bands, dynasty falls | Decisions 99, 101; BAND-THRESHOLDS-SETTLED-2026-12-11 | **PARTIAL** — the client conduct words (High / Steady / Shaky) stand; the firm's own standing band does not | `clientBook.ts:313–317` is the only band in the build | BUILDABLE NOW |
| R22 | Character creation for both figures: presets, hairstyles, ages, outfits, diverse options throughout | Mockup 21 (approved); CHARACTER-RESTYLE-BUILD-2026-12-11; Playtest Fix Build | **PARTIAL** — the head broker has a real modular creator (skin, hair style and color, suit, eyewear); the assistant is a choice among three fixed portraits, with no creator, age, or outfit | `FoundingScreen.tsx:25–58`; `BrokerPortrait.tsx`; `public/art/assistant-*.png` | BUILDABLE NOW |
| R23 | Characters aging across the century; assistant succession era by era | Era rulings (assistant successors per era); engine `characters.dart` | **MISSING** — appearance is fixed at founding; no aging, no succession | No aging or succession code in `src/` | BUILDABLE NOW (its full exercise rides R11) |
| R24 | The assistant as tutorial: the first-trade walkthrough, the tour, the assistant's conversation across the game | Decision 97; TUTORIAL-BUILD-2026-12-07 and successors; Flutter `tutorial.dart`, `conversation.dart` | **PARTIAL** — the Assistant Drawer gives contextual guidance lines; there is no walkthrough, no tour, no conversation system | `src/components/overlays/AssistantDrawer.tsx`; no tutorial code in `src/` | BUILDABLE NOW |

### D. Content Systems

| # | Item | Source | State in the TS build | Evidence | Dependency |
| --- | --- | --- | --- | --- | --- |
| R25 | The Morning Paper opening every step | Decision 83; NEWSPAPER-BUILD-2026-12-07 | **PRESENT** for Era 1, including the 1929 Special Edition | `MorningPaperModal.tsx`; `App.tsx` opens the paper on advance | — (era decks ride R11) |
| R26 | The paper's and tray's full law: one era-evolving message tray of three kinds; the paper carrying market state, standings, and rival standings | Decisions 96, 99 | **PARTIAL** — the tray carries two kinds (client orders, circulars); the paper carries the deck and a market-phase label, no standings | `DeskTrayModal.tsx` (two sections); `MorningPaperModal.tsx` | BUILDABLE NOW |
| R27 | Encyclopedia machinery: the content pack of its own, dotted concept links at the widest seating, the contents surface with search in every era, the GameWiki form after 2001, source lists on entries, entries growing with the century, the Timed / All at Once knowledge setting | Decisions 241–252; ENCYCLOPEDIA-BUILD-2026-12-22 | **PARTIAL** — a drawer, concept links, and 14 Era 1 entries written in the build's own hand; no source lists, no GameWiki form, no knowledge setting, no growth | `src/data/encyclopediaEra1.ts` (14 entries, no sources field); `EncyclopediaDrawer.tsx`; `ConceptLink.tsx`; the Flutter seed book (`encyclopedia-book.json`, 10 audited entries with sources) stands unported | BUILDABLE NOW (machinery and the seed port) |
| R28 | The encyclopedia's full entry set for the whole century | Decision 252 (the collecting is the Data lane's program) | **WAITS FOR DATA** — the first layer stands (R27); the full set fills era by era from the Data lane's collecting | ENCYCLOPEDIA-GROUNDWORK-2026-12-22; the nine named source gaps stand open there | WAITS FOR DATA |
| R29 | New Issues machinery: both participation forms, both offering kinds, two mornings, tiered debut, client allotments, the second seat over one data model | Decisions 231–240; IPO-BUILD-2026-12-21 | **PRESENT** as machinery | Intake §3.1 rows e2–e4; `offeringsAndVentures.ts` | — |
| R30 | The offering population's provenance: offerings live in packs, compiled by the Data lane; game code fabricates none | Decisions 240, 252; the data contract | **DEVIATES / split** — the build invents its Era 1 population in engine code as a fallback; the trial packs themselves carry only two offering records (Eras 6 and 8, one each) | `offeringsAndVentures.ts:48` onward; pack inspection (eras 1–9: offerings present only in eras 6 and 8) | Machinery fix BUILDABLE NOW; the verified population WAITS FOR DATA |
| R31 | The Venture Desk and Ledger over the settled Era 1 catalog (dated offers, staged outcomes, the sizing regime, rulings R-1–R-3) | Decisions 49–77a; ERA1-VENTURE-CATALOG v2; VENTURE-DESK-BUILD and VENTURE-LEDGER-BUILD, Dec 12, 2026 | **DEVIATES in provenance** — the mechanics conform (intake), but the catalog is invented inside engine code where the settled catalog stands as data in the Flutter tree | `offeringsAndVentures.ts:227` onward (`ERA1_VENTURE_CATALOG`); Flutter `venture_catalog.dart` carries the settled catalog | BUILDABLE NOW (the catalog data is in hand) |
| R32 | Company descriptions: plain, teen-readable, as of the in-game date, cited | Decision 60; DESCRIPTIONS-INTAKE-BUILD-2026-12-24 | **PARTIAL** — the trial descriptions file is consumed as one flat set; the dated, growing description machinery of the Flutter line is absent | `public/data/company-descriptions-trial.json` (single `asOf` set); Flutter `company.dart` and the 1926 descriptions set | BUILDABLE NOW |
| R33 | The founding data-set selection: Invented Century selectable, Real World Data named and visible, "Coming soon." | Decisions 136, 137, 257; DATA-SET-SELECTION-BUILD-2026-12-16; FICTIONAL-FIRST-BUILD-2026-12-24 | **MISSING** — no selection surface; the trial pack is hard-coded as the only world | No data-set code in `src/`; `FoundingScreen.tsx` offers tiers and people only | Surface BUILDABLE NOW; the Real World set itself WAITS FOR DATA (line 0.20.x) |
| R34 | The credits page, generated from citation data, never hand-listed | CREDITS-PAGE-BUILD-2026-12-11; Flutter `credits.dart` | **MISSING** | No credits surface in `src/` | BUILDABLE NOW |

### E. Instruments Beyond Common Stock

| # | Item | Source | State in the TS build | Evidence | Dependency |
| --- | --- | --- | --- | --- | --- |
| R35 | Listed options and puts on their era dates (CBOE 1973; puts from June 3, 1977), with the put machinery naming no company | Decisions 121–135 era rulings; Flutter `options.dart` (2,331 lines) | **MISSING** | No options code in `src/` | BUILDABLE NOW (machinery, era-gated) |
| R36 | Index options (OEX from March 11, 1983; SPX European throughout) | Decision 144; Flutter `index_options.dart` | **MISSING** | No index-options code in `src/` | BUILDABLE NOW |
| R37 | Index funds (plain index only; the MidCap 400 a named gap) and ETFs tradable in both books | Decisions 145, 155; Flutter `index_fund.dart`, `exchange_traded_funds.dart` | **MISSING** | No fund or ETF code in `src/` | BUILDABLE NOW (machinery; the fund list stands in the Flutter catalog records) |
| R38 | The wire and online channel forms, era by era; fractional shares at the wire only from January 29, 2020 | Decisions 146, 168, 184; Flutter `online_channel.dart` | **MISSING** | No channel code in `src/` | BUILDABLE NOW |

### F. Platform, Saves, and Polish

| # | Item | Source | State in the TS build | Evidence | Dependency |
| --- | --- | --- | --- | --- | --- |
| R39 | Saved firms: multiple firms, autosave, save portability, backward compatibility across builds | SAVE-BUILD-2026-12-07; Flutter `saves.dart` (2,442 lines, multiple `SavedFirm` records) | **PARTIAL** — one localStorage slot with a legacy migration; no multiple firms, no export or import | `marketEngine.ts:1983–2013` (single `SAVE_STORAGE_KEY`) | BUILDABLE NOW |
| R40 | The settings surface, including the encyclopedia knowledge choice | Decision 247; Flutter `settings.dart` | **PARTIAL** — sound and reduced-motion toggles stand in the office chrome; there is no settings surface and no knowledge setting | `App.tsx`; `OfficeScreen.tsx` toggles; no settings component | BUILDABLE NOW |
| R41 | The accessibility settlements: the ruled colors and fills, the one house focus style, live regions, Reduce Motion wired, automated contrast and tap-target gates; the policy release gate on core flows | Decision 106; ACCESSIBILITY-AUDIT and ACCESSIBILITY-BUILD, Dec 11, 2026; roadmap standing rules | **PARTIAL** — keyboard navigation, ARIA roles, live regions, and reduced-motion support stand; the specific settlements and the automated gates do not | `theme.css` focus rules; `aria-live` in `OfficeScreen.tsx` and `EncyclopediaDrawer.tsx`; no contrast or tap-target test in the suite | BUILDABLE NOW |
| R42 | The Tauri desktop build, proven | Decision 261; handoff Phase D | **PARTIAL** — configuration stands in `src-tauri/`; it has never been built or run | Intake §2 (web build only was verified) | BUILDABLE NOW (the proof build; signing is release-time) |
| R43 | Repository discipline for the adopted tree; the Manus hosting artifacts removed | Intake §1 and §2 | **MISSING** — the tree has no repository; one inert Manus bridge ships in the production page | Intake §1, §2 | BUILDABLE NOW |
| R44 | Music and sound: an original score and sound design evolving with the century | Line 0.18.x | **PARTIAL, and the line is HELD** — synthesized period sound effects stand as the seed; no score exists. The line opens only when 0.17.x closes, on Gregory's word of December 24, 2026 — it is parked by ruling, not by Data | `src/audio/periodAudio.ts` | HELD (Gregory's ruling) |

### Planned on Both Lines, Never Built on Either — Not Gaps Against This Build

Margin accounts and call-money borrowing, a bond desk, daily-step Big Event Days (line 1.5.x), the Classroom debrief line (2.0.x), Alternate Timeline (2.1.x), and Competitive Multiplayer (3.0.x) were planned in the roadmap but built on neither line. They belong to their own lines when those lines open; nothing in the sequence below smuggles them in.

## The Plan — Next Steps While the Data Lane Finishes

Each step is one build-sized unit, approvable on its own. The order runs by what unblocks or de-risks the most; the intake's Bankruptcy Road recommendation stands first among the builds, with its reasoning carried, not re-argued.

**Step 0 — Tree Hygiene.** *Closes:* R43. *Needs:* nothing but Gregory's word. *Proof:* a fresh repository with the verified state as its first commit; the Manus bridge and preview plugin gone from the production build; the suite still 9/9 and the build still clean. Small, and it gives every step after it the commit discipline the Flutter line had.

**Step 1 — The Bankruptcy Road Build.** *Closes:* R3. *Needs:* Decisions 8, 98–106, 253–255 as written; nothing from Data. *Proof:* the deterministic traversal suite extended to prove each term — the trigger, the grace with judgment at the second unpayable settlement, sacrifice at 90%, payroll first under the cap, Carry On and Begin Again, the empty-firm terminus. First because it is the one place the build contradicts settled law inside the core loop, and Era 1's own years run through the Depression, where failure is not an edge case.

**Step 2 — Legacy Deduplication.** *Closes:* R18. *Needs:* Step 1's tree. *Proof:* Arthur Pendelton and the demo syndicate removed; the Desk Tray reads only the real books; the suite green with the duplicated settlements deleted. Small and early because every later system (staffing pay, standings, provenance) would otherwise wire itself to two client systems at once.

**Step 3 — Fixture Economics Build.** *Closes:* R6. *Needs:* the Technology Pass settlements (ticker $25/mo, $30 from January 1, 1930; Trans-Lux $50/mo). *Proof:* lease charges settling in the traversal suite; the $1,200 purchase gone. The lease machinery is also the rail the Technology Tree's priced nodes will run on.

**Step 4 — Era Progression Build.** *Closes:* R11, and the machinery halves of R30 and R33. *Needs:* the nine trial packs, decks, and rosters already in hand; the price-unit transitions (sixteenths from June 24, 1997; cents from January 29, 2001) exercised by the packs themselves. *Proof:* a full-century traversal on the Invented Century set — all eight changeovers crossed, holdings and cash carried, the founding selection surface standing with Real World Data named and not selectable. This is the spine: circle, rivals, succession, instruments, and the Legacy Report all hang from it.

**Step 5 — Era Close Build.** *Closes:* R12 and R16; R13 as its second half. *Needs:* Step 4; the index-levels asset in hand. *Proof:* an Era Report Card computed at a changeover against the benchmark, and the Legacy Report computed at the century's close in a test run.

**Step 6 — Technology Tree Build.** *Closes:* R7, and the manifest machinery of R14. *Needs:* Step 3's leases; the settled 55-node catalog from the Flutter tree and the brief. *Proof:* the qualification law proven node by node in tests; the Supply Catalog standing as the tree; room manifests arrayed per era so R14's art lands room by room afterward.

**Step 7 — Staffing and Broker Pay Build.** *Closes:* R8. *Needs:* Decisions 93 and 105; Step 1's payroll order. *Proof:* hiring, capacity, and pay-on-the-books proven in the suite, including a book over capacity shedding clients as the decision rules.

**Step 8 — The Social Books Build.** *Closes:* R19, R20, and R21. *Needs:* Step 4's progression; the circle and rivals datasets in hand. *Proof:* a run in which the circle warms and cools on the ruled thresholds, rival standings print in the paper, and the firm's own band stands in era voice.

**Step 9 — Population Provenance Build.** *Closes:* R31 and the machinery half of R30 for good. *Needs:* the settled Era 1 venture catalog as data (in hand in the Flutter tree); the pack-offerings channel proven by the two records the trial packs already carry. *Proof:* no invented population remains in engine code — delete the fallback and the catalog constant; the suite green on pack-carried population alone.

**Step 10 — Instruments Build.** *Closes:* R35–R38. *Needs:* Step 4's eras to gate against; the Flutter machinery as the specification. *Proof:* each instrument proven locked before its date and live after it, in both books where the decisions allow.

**Step 11 — Encyclopedia and Descriptions Build.** *Closes:* R27's machinery and R32. *Needs:* the seed book in hand; Decisions 241–252. *Proof:* source lists on entries, the knowledge setting honored, the GameWiki form standing after 2001, descriptions dated as the Flutter line carried them. The full entry set itself stays with Data (R28).

**Step 12 — Saves and Settings Build.** *Closes:* R39 and R40. *Needs:* nothing outstanding. *Proof:* multiple firms saved, exported, imported, and read back; a save from the current build still loading after the change (backward compatibility, per the standing rules).

**Step 13 — Character Life Build.** *Closes:* R22, R23, R24. *Needs:* Step 4's progression for succession to exercise against. *Proof:* the assistant created as fully as the broker; a broker aging across a test century; a successor assistant seated at an era turn; the first-trade walkthrough standing whole.

**Step 14 — Hardening Pair.** *Closes:* R41 and R42. *Needs:* the accessibility settlements of Decision 106 and the Tauri configuration already in the tree. *Proof:* automated contrast and tap-target gates in the suite; a Tauri build produced and launched. This pair readies the line for any release conversation; it does not start one.

### Parked Until the Data Lane Lands — Named Plainly

- **Line 0.20.x — Real World Data** (Decision 259): the verified era packs landing on the chains Step 4 builds, the founding-window reconciliation, and the founding selection ungated. This is the Data lane's line to finish; nothing above substitutes for it.
- **R28 — the encyclopedia's full entry set**, filling era by era from the Data lane's collecting program (Decision 252), including its nine named source gaps.
- **R30's verified offering population** — the paired offering and first-trading dates, offering prices, announcement leads, and the withdrawn population, era by era as the Data research lands (line 0.15.x's standing work).
- **R44 — Music and Sound (line 0.18.x)** is parked by a different authority: Gregory's word holds it until 0.17.x closes. The sound-effects seed already in the build is not the line opening.

---

*Gap analysis performed December 26, 2026. Every state in the register was verified by direct reading or search in the standing trees on that date; the Glimmer first-pass extraction of the roadmap was used as a cross-check only, per the lane's Glimmer use plan. The Flutter tree and the handoff original were not modified.*
