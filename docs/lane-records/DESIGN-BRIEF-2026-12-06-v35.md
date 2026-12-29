# Stock Century Game — Design Brief v35
Date: 2026-12-06 (Gregory, in this side chat)

## Concept (Gregory's words, condensed)
- Educational and fun for teens, fun animations and animation-style design.
- Player becomes a stockbroker 100 years in the past (start 1926), walks into their office, sits at the stock terminal of that era, and trades actual stocks of that time through to today (2026).
- Office and available technology evolve as the years pass.
- Real historical stock data, real-world news introducing key moments for the market / invested companies, as real a stock simulation as feasible.
- Universe: largest 1,000 companies from 100 years ago, expanded each year to that year's largest 1,000 companies.

## Ownership
- A project of VARNUM ENTERPRISES (Gregory, Dec 6, 2026) — same family as Rewind Supplies Company and Mission Assembled. The "Varnum Enterprises projects" coordinating chat (1f1cf1b9-ba75-404e-9f22-0d7d604ef7ca) was notified the same day. Standing Varnum Enterprises rules apply (no contractions in public text, title casing for headers, entity separation from MCK176 Enterprises / MCK Outreach).
- Work split: DEVELOPMENT in the "Stock game" chat; MARKETING (including the game's name) in the "Stock Century Game — Marketing" chat (27a6f690-8b03-4227-b9b9-d5b1ca203019).

## Decisions made
1. Platforms: BOTH iPhone and Mac — one shared Swift/SwiftUI game, iPhone via TestFlight, Mac via signed DMG.
2. Open source: YES. License: Apache 2.0 (Gregory picked, Dec 6, 2026).
   - Code open under Apache 2.0.
   - Name/logo remain Gregory's trademark — only official builds use the name.
   - Data/content packs separate: licensed price data cannot be redistributed openly; curated news/lesson packs are separate assets.
3. Schools: official build free forever for schools — no ads, no in-app purchases, no student accounts/tracking; free teacher guides.
4. Commercial: may sell official builds on app/game stores later if quality warrants. Copyright stays with Gregory, preserving that right.

## Feasibility findings (checked Dec 6, 2026)
- Unique companies over 100 years at top-1,000-at-a-time: est. 6,000-11,000 (planning number ~9,000; worst case ~16,000). All US firms ever listed 1926-2025: 29,081 (Bessembinder 100-year CRSP study).
- Engine headroom target: 1,000 active / 20,000 unique — performance is not a constraint at monthly steps (1.2M price points, ~50-100 MB pack).
- Daily full-century = 25.2M points / 25,200 turns — breaks gameplay, not hardware. Not the v1 basis.
- Early years: no true top-1,000 in 1926 (early CRSP samples 500-1,000 NYSE names; AMEX from 1962, Nasdaq from 1972). Universe = largest that actually existed, growing to a true 1,000.
- Data is the real risk: CRSP (1925/26 onward, delisted-included) is institutional-licensed; cheap commercial feeds reach back only to ~1950 (Norgate Diamond) / ~1998 (Sharadar). Data sourcing strategy is an open item.

5. Game pace (Gregory, Dec 6, 2026): player can SWITCH between weekly and monthly steps at any time. Big events still pause the clock and break into daily play (from the earlier hybrid pick).

6. Whose money (Gregory, Dec 6, 2026): BOTH — broker for clients first (commissions, client trust/reputation), and the player invests their own pay into their own portfolio too.

7. Lifespan solution (Gregory, Dec 6, 2026): YOU ARE THE FIRM — build a brokerage dynasty over 100 years; individual brokers/staff come and go, the firm, its office, reputation, client book, and own portfolio persist.

8. Failure (Gregory, Dec 6, 2026 — REVISED, supersedes the checkpoint-only tap minutes earlier): firm CAN fail, but at bankruptcy the PLAYER CHOOSES:
   - (a) Dynasty survives with a big penalty — the firm name/dynasty continues, hit hard on reputation, client book, and the firm's own portfolio; or
   - (b) Restart from the era checkpoint (start of the current decade/era) instead.

9. Instruments (Gregory, Dec 6, 2026): HISTORICALLY UNLOCKED — tools appear in the era they were invented/popularized. Sketch: 1926 stocks + extreme margin (pre-1934) and short selling; 1934 margin regulated (Reg T); mutual funds grow mid-century; 1973 listed options (CBOE); 1976 index mutual fund; 1993 ETFs; 1990s online/day trading; 2019 zero-commission era. Each unlock is an in-game news event + tutorial moment.

10. Information (Gregory, Dec 6, 2026): ERA-REALISTIC — early game information is slow and thin (ticker tape running late, yesterday's newspaper, statements by mail, no live charts); speed, depth, and presentation improve as the firm's office technology evolves (telegraph/telephone → Quotron-style terminal → PC/Bloomberg-style → web → mobile push). No look-ahead: the player only ever sees what a broker could have known on that in-game date.

11. Difficulty (Gregory, Dec 6, 2026): picked at new game — Classroom (more starting capital, forgiving clients, tutor/hints on, built for schools), Standard (balanced), Hardcore (realistic fees/commissions, impatient clients, brutal margin calls, no hints).

12. Assistant / tutorial (Gregory, Dec 6, 2026): the player's character (the firm's current head broker) HAS an assistant who serves as the tutorial throughout the whole game — explains mechanics and new-era unlocks, flags risks, translates news into plain language, and teaches the lesson inside each event. The assistant role evolves with the era (1926 office clerk → mid-century secretary/analyst → modern analyst → AI-era assistant). Most proactive in Classroom mode; quietest in Hardcore.

13. Scoring (Gregory, Dec 6, 2026): LEGACY REPORT CARD at 2026 — graded across firm net worth, client outcomes vs the index benchmark, survival through the century's crises, and lessons learned. Not a single number; a report card a teacher (or player) can actually read.

14. Art style (Gregory, Dec 6, 2026): ART EVOLVES BY DECADE — the cartoon style time-travels with the office (1920s rubber-hose → mid-century illustration → Saturday-morning cartoon → modern flat animation). HARD RULE from Gregory: NEVER BLACK AND WHITE — even the 1920s era is in color (vintage early-color / hand-tinted palette, warm and muted, but color).

15. Character customization (Gregory, Dec 6, 2026): the player PICKS the look of the main character (head broker) and of the assistant — gender and race/ethnicity options are diverse, plus hair, age, and outfit touches. Applies at game start and whenever a new head broker / assistant generation takes over the office. Design stance (Milo's, recorded with the feature): customization is NOT era-locked — any look is available in any era including 1926; the game does not simulate period discrimination against the player's own characters.

16. Data strategy (Gregory, Dec 6, 2026): BUILD THE DATASET OURSELVES FROM PUBLIC ARCHIVES — no licensed CRSP/commercial feed as the foundation. Consequences recorded: the dataset itself becomes an open, Apache-compatible project asset (a real advantage for open source and schools — no license wall). Build in layers: (1) market/index layer from public sources that cover the full century (Shiller S&P composite, Dow history, Ken French data library, FRED macro); (2) individual-company monthly prices reconstructed era by era from public archives (digitized newspaper stock tables via Chronicling America/Library of Congress, published constituent lists, SEC EDGAR from the 1990s, public price histories for later decades), cross-checked against published index returns and known lifetime-return studies; (3) honesty rule — coverage grows as reconstruction is verified, the game never fakes a price it does not have. Delisted/bankrupt names are the hardest layer and the most important (no survivorship bias).

17. First playable slice (Gregory, Dec 6, 2026): FIRST ERA ONLY — 1926 to 1936, the full game loop through the Crash and the Depression. Later eras are built after this slice proves the loop. (The game's NAME moved to the Marketing chat, which is running its own name walk modeled on the Mission Assembled process.)

18. Starting position (Gregory, Dec 6, 2026): DIFFICULTY DEFINES IT. Draft tuning (Milo's numbers, to be play-tested): Classroom — $25,000 firm capital (1926 dollars), 5 patient clients, full assistant guidance. Standard — $10,000 (roughly $180,000 today), 3 clients, thin cushion. Hardcore — $5,000, 2 demanding clients, full fees, strict margin calls.

19. Clients (Gregory, Dec 6, 2026): HYBRID — a few named KEY clients per era (characters with goals, risk tolerance, patience, and story moments) plus a POOLED book for the rest of the firm's clients (aggregate assets and one trust meter). Key clients carry the narrative and the lessons; the pool keeps the firm scale without managing hundreds of characters.

20. Client control (Gregory, Dec 6, 2026): MIX OF ALL THREE, assigned per key client (random which style each key client is): (a) mandate clients — set goals/risk limits, player trades inside them; (b) discretionary clients — player trades freely, client reacts to results; (c) advisory clients — bring trades they want, player advises/executes (and can talk them out of bad ideas). The non-key POOLED book is always free trading (discretionary).

21. Players (Gregory, Dec 6, 2026): ALL THREE eventually, phased — initial development is SINGLE-PLAYER only; classroom features (teacher assignments, class comparison) come later; competitive multiplayer (rival firms vs other players) last. Architecture note (Milo's): the market simulation must be deterministic from the shared historical data + seed from day one, so classroom comparison and multiplayer fairness are additions later, not a rewrite.

22. Roadmap instruction (Gregory, Dec 6, 2026): ONCE the brief/question walk is done, design a ROADMAP for the game, with the 1.0.x line being the FIRST PUBLIC RELEASE. Roadmap follows Gregory's version convention: lines written A.B.x, specific builds A.B.C (D). Pre-1.0 development lines are 0.x.x (prototype / first-era slice / data build-out) leading to 1.0.x.

23. AI competitors (Gregory, Dec 6, 2026): PLAYER-SELECTED — at new game the player chooses whether there are AI rival firms at all, and how many (draft range 0-10, with distinct rival personalities/strategies; standings reported in the in-game newspaper).

24. Start year CONFIRMED: 1926 (Gregory asked whether a better year exists, Dec 6, 2026; analysis: CRSP-grade data starts 1925/26, three bull years precede the Crash, "100 years, 1926 to 2026" is the clean hook — no better year; 1926 stands).
25. Foreknowledge (Gregory, Dec 6, 2026): BOTH — (a) the standard game EMBRACES foreknowledge but constrains it: client mandates and panic, monthly steps (knowing a crash year is not knowing the month), margin and liquidity risk, and benchmark-relative scoring mean memorized history helps but does not trivialize; (b) an ALTERNATE-TIMELINE mode for veterans: same century, real companies, but event timing and paths are shifted/remixed by a seed so memorized dates fail — clearly labeled as alternate history, never mixed into the educational standard mode or school use.

26. Upgrades (Gregory, Dec 6, 2026): BOUGHT WITH FIRM PROFITS — office and technology upgrades are core progression, not automatic and not cosmetic. Spending commissions/profits on the next terminal, research service, or bigger office is what buys faster, deeper information (ties directly to the era-realistic information rule) — profit allocation between upgrades, the firm's own investing, and reserves is a core strategic decision. Bankruptcy penalty's "office downgrade" (decision 8) fits this system.

27. Saves (Gregory, Dec 6, 2026): AUTOSAVE EVERY STEP, multiple saved firms per player, iPhone and Mac in sync (iCloud). A century-long dynasty must survive interruptions — school periods end, phones close — so no progress is ever lost to a closed app.

28. Delisted companies (Gregory, Dec 6, 2026): companies remain FULLY TRADABLE until the day they are actually delisted — a future bankruptcy or takeover never removes a company early, and the player can buy a company in its final years like any real broker could. Dataset requirement that follows: every company record must carry its delisting date, its cause, and its delisting value. Holding resolution at delisting (Milo's draft, to be confirmed in tuning): merger/acquisition delistings pay out at the deal terms; bankruptcy delistings resolve at the real delisting value (often near or at zero — that loss is one of the game's core lessons); exchange moves are not delistings and trading continues.

29. Development gate (Gregory, Dec 6, 2026): SHOW MOCKUPS AS DEVELOPMENT PROCEEDS — Gregory gives input on mockups before builds go too far. No visual/UI build-out runs ahead of his mockup input; mockups are presented as images of what he will actually see, one at a time.
30. Roadmap APPROVED and 0.1.x prototype work ORDERED (Gregory, Dec 6, 2026, "Approve, and start 0.1.x prototype work"). Tracked as "Stock Century Game development."

31. Accessibility (Gregory, Dec 6, 2026): WHERE POSSIBLE, FOLLOW THE MISSION ASSEMBLED ACCESSIBILITY POLICY v1.0 — adopted as this game's binding standard, adapted to a game: WCAG 2.2 Level AA target; semantics-first development (native controls and labels before custom widgets); accessible authentication (no cognitive-function test without an alternative) wherever accounts exist; three-layer testing with a RELEASE GATE on the game's core flows (placing a trade, reading the portfolio, client decisions, advancing time — a known A/AA failure there blocks release); remediation priority by effect on play; written exceptions with expiry dates only; NO accessibility overlays anywhere. Game-specific applications: color is never the sole information carrier (market up/down always paired with arrows, signs, or words); all animations respect the system Reduce Motion setting; full VoiceOver labeling on iPhone; full keyboard operation on Mac; scalable type throughout. The Mission Assembled brand-specific contrast pairings (its navy/azure) do not transfer — the game's own palette must meet the same measured contrast standard era by era.

32. Chat structure (Gregory, Dec 6, 2026): DEVELOPMENT moved to its own chat, "Stock Century Game — Development" (7abb07d6-5d63-433d-a504-aed17135ebcc) — all building, engine, data, and mockup work happens there. THIS chat (formerly "Stock game") is renamed "Stock Century Game — Coordination" and is the COORDINATING chat for the game effort overall: roadmap, cross-lane matters, project-level decisions. Marketing and naming remain in "Stock Century Game — Marketing" (27a6f690-8b03-4227-b9b9-d5b1ca203019). Coordination carries knowledge, never permission — builds and public moves still need Gregory's word in the owning chat.

33. Company detail (Gregory, Dec 6, 2026): tapping or clicking a company on the stock board opens a company detail view where the player can learn more about the company, see the big news stories connected to it, and see its stock price history. Bound by decision 10 (no look-ahead): the price history runs only up to the in-game date, and only news published on or before the in-game date appears. Shown as Mockup 3 (company detail), Dec 6, 2026.

34. Firm staffing — brokers (Gregory, Dec 6, 2026): the player runs their own firm and SETS HOW MANY BROKERS work for the firm. There is a real BENEFIT to having more brokers on staff, and a direct CONNECTION between broker headcount and how large a client pool the firm can support: the client book the firm can serve is capped by its staffing. Draft mechanics (Milo's sketch, to be tuned with Gregory): each broker supports a set number of pooled clients plus the attention key clients need; brokers cost salary paid from firm funds, so headcount is a standing profit decision alongside upgrades (decision 26); running over capacity strains service — trust falls and clients drift away — while spare capacity lets the pooled book grow and brings in more commission income; key clients (decision 19) count heavier against capacity than pooled clients. Exact numbers are tuning, not yet decided. Direction APPROVED by Gregory Dec 6, 2026: the sketch above stands as the design direction, and the numbers will be tuned in playtesting.

35. Character customization rules (Gregory, Dec 6, 2026, on Mockup 4): (a) a RANDOMIZE LOOK button — one tap randomizes the character appearance; (b) a RANDOMIZE NAME button — one tap randomizes the character name; (c) NO customization option is gender specific — looks, hairstyles, outfits, and every other option are available to every character regardless of gender; if a player wants a male character to wear a dress, that is allowed. This extends decision 15 (customization is not era-locked) with the same principle: customization is not gender-locked either.

36. Selected panel labels (Gregory, Dec 6, 2026, on Mockup 4 v2; REVISED the same evening on v3): the summary panel under the character portrait carries NO subtitle at all. Its single heading is the role being customized — "Head Broker" or "Assistant", matching the active tab — and nothing else: no name (the name lives in the name field), no gender, no race/ethnicity, no age. The earlier v3 form ("Selected" heading over a "Head Broker • Elias Chen" line) is superseded. Gender and race/ethnicity remain player choices in the customization options themselves (decisions 15 and 35); they are simply never printed as labels in the panel.

37. Office staff diversity and rotation (Gregory, Dec 6, 2026, on Mockup 1): the brokers and staff shown in the background of the office scene are a DIVERSE MIX — varied looks, genders, races, and ethnicities — and the background staff CHANGE FROM TIME TO TIME within a given decade, so the office visibly shows a rotating, diverse staff rather than one fixed cast. Design connection (Milo's note): the background roster is the natural visual for the firm's hired brokers under decision 34 — headcount and rotation can reflect the staff the player has hired, with individual brokers coming and going over the years while the firm persists (decision 7).

38. Head broker tenure, retirement, and aging (Gregory, Dec 6, 2026): (a) RETIREMENT AT AGE 65 — a head broker serves until age 65, then retires and a generational handover follows (decision 7): the player customizes a new head broker in full. This sets the handover trigger that decision 7 and the 1.1.x roadmap line left open. Worked example from the starting ages: a broker who starts at 34 in 1926 retires in 1957. (b) WITHIN A TENURE, at each new era the player may change the ASSISTANT fully — full recustomization — but may change only the head broker's HAIR and OUTFIT. The head broker's age, race, gender, and basic look are fixed for the whole tenure after creation. (c) AGING — the head broker ages appropriately between eras, look-wise: the portrait visibly ages as the years pass (a broker who starts at 34 in 1926 looks 45 in Era 2, 58 in Era 3, and so on, retiring at 65). Age itself advances with the calendar; it is never a player edit after creation, which is why age sits in the fixed list in (b).

DESIGN WALK COMPLETE (Dec 6, 2026). Next step per Gregory's instruction (decision 22): the ROADMAP, with 1.0.x as the first public release — see ROADMAP-2026-12-06-v2.md.
- Then: starting cash / in-game year salary & commissions; first playable slice scope.
