# Tech Benefit Audit — Every Purchasable Technology Against the Principle (Dec 29, 2026)

**The principle (Gregory, Dec 29, 2026, Development lane):** "buying new tech should enable new features or benefits in the game and not just be a cost" — Data-lane form: "adding new tech should enable new features in the game realistically tied to that tech."

**Method (read-only):** the full register (src/data/techTree.ts, 55 nodes, 13 families) plus the pre-tree Era 1 fixtures. For each item, the code was searched for every place a holding is *consumed* — not taken, settled, or listed, but read to change play. The consumption map is small enough to state entire:

- `src/engine/techTree.ts` — qualification, taking, returning, rent. Reads holdings to charge and to gate *other nodes* (prerequisites, desk-form exclusivity, seat caps). Delivers no play effect itself.
- `src/engine/marketEngine.ts` — reads `trans-lux` and the legacy fixture fields for rent settlement and availability notices; the office/folio standing of the Trans-Lux.
- `src/components/PixiOfficeScene.tsx` — reads `transLuxOwned` to show the projected tape on the office wall.
- `src/components/modals/StockTickerModal.tsx` — reads `transLuxOwned` for the folio's standing line.
- `src/components/modals/LedgerModal.tsx` — reads `radioOwned` for one ledger line.
- `src/engine/instruments.ts` — `wireConnectionHeld`: the wire (the clients' online channel, from Feb 1, 1996) refuses unless one of the three connection nodes stands (Decision 189). **This is the only place in the game where owning technology opens a capability.**
- A literal sweep of all 55 node ids across `src/` (outside the register, the taking/settlement engine, and tests) returns **no other consumer**. No node changes a price, a lag, a capacity, an order flow, a client behavior, an era outcome, or a surface's contents, except as listed above.

**Verdict counts (55 nodes): ENABLES 4 · PARTIAL 0 · COST ONLY 51.** Of the pre-tree fixtures: the founding ticker service ENABLES (foundational), the black-box conversion is PARTIAL, and the Trans-Lux and the radio are nodes #1 and #5 below, judged there.

---

## The Census — All 55 Nodes

Costs are the register's own: purchases once, leases per month (per seat where the register seats it so). "Benefit found" names the delivered effect and its code seat, or the absence plainly.

### The Ticker Chain

| Item | Cost | Benefit found | Verdict |
|---|---|---|---|
| Trans-Lux Projection Service | $50/mo lease | The tape projected on the office wall, scrolling, the whole room reading at once (PixiOfficeScene's Trans-Lux layer, standing only while leased; the ticker folio's standing line names the daylight wire). Exactly what its description promises. The *information* is the board's own — what is bought is the room-wide projected display. | **ENABLES** |
| Dow Jones Broad Tape | $35/mo lease | None. The Morning Paper and the news deck stand complete without it; no news item, column, or headline is gated on it or added by it. Its description promises "the market's news printed in the office as it happened" — that news stands in the game ungated and unlinked to the tape. | **COST ONLY** |

### The Board Family

| Item | Cost | Benefit found | Verdict |
|---|---|---|---|
| Teleregister Automatic Quotation Board | $75/mo lease | None. The quotations board already stands current every week without it (OfficeScreen's board rows read the standing prices directly), and the fields its description promises — previous close, open, high, low, last — do not exist in the game's data model: the packs carry one price per company per week, so open/high/low stand nowhere for any surface to show. | **COST ONLY** |
| A Larger Quotations Board | $100 once | None. Its description promises fourteen names in place of twelve. The board in play renders *every* listed company, uncapped: the room layout carries a `maxRows: 12 | 14` field (src/config/roomLayouts.ts) that no code reads, and no code reads this holding. The free board already shows more than the enlargement promises. | **COST ONLY** |

### The Room Fixtures

| Item | Cost | Benefit found | Verdict |
|---|---|---|---|
| Radio Receiver, Console (the Philco fixture) | $150 once | None in play. The holding is read only to print a line in the Ledger ("Bought … For $150.00"). No broadcast, market report, or public moment ever arrives through it; it does not appear in the office scene. Its own description disclaims any price value ("its gift is the voice") — and the voice never sounds. | **COST ONLY** |
| Radio — Tabletop Face | $50 once | None. A face turn of the console above; the console delivers nothing, and the face does not render anywhere. | **COST ONLY** |
| Radio — Desktop Face | $75 once | None, as above. | **COST ONLY** |
| Television Receiver, Console | $375 once | None. No newscast, public moment, or picture arrives through it; it does not appear in the office. Its description likewise disclaims price value in favor of "the picture" — the picture never plays. | **COST ONLY** |
| Television — Color Face | $499.95 once | None. A face turn of a set that delivers nothing. | **COST ONLY** |
| Television — Market Programming | $100 once | None — and a named shortfall: its description states that from November 14, 1966 "the set in the room stands as a working market instrument rather than furniture." No market program, wrap, or quotation reaches the room through it. | **COST ONLY** |
| IBM Selectric Typewriter | $395 once | None. The office's correspondence (counsel, memoranda, the assistant's letters) is written in full without it; no document waits on it or quickens with it. | **COST ONLY** |
| Fax Machine | $495 once | None. No document in the game travels by post with a delay a fax could retire; circulars, confirmations, and forms arrive on their own schedules regardless. | **COST ONLY** |

### The Bookkeeping Machines

| Item | Cost | Benefit found | Verdict |
|---|---|---|---|
| Burroughs Class 8 Portable Adding Machine | $100 once | None. The Ledger's totals, client ledgers, and cash are figured exactly, instantly, and free from the founding morning. | **COST ONLY** |
| Burroughs Class 9 Adding and Subtracting Machine | $200 once | None, as above. | **COST ONLY** |
| Burroughs Class 7 Moon-Hopkins Bookkeeping and Billing Machine | $650 once | None. House statements and client bills are struck complete without it. | **COST ONLY** |
| Burroughs Classes 20 to 30 Bookkeeping Machines | $1,557 once | None. The regulated office's ledgers and annual reports stand without it; no examination ever reads the firm's paper. | **COST ONLY** |
| Burroughs Class 10 Adding Machine | $500 once | None, as above. | **COST ONLY** |

### The Telephone Family

| Item | Cost | Benefit found | Verdict |
|---|---|---|---|
| A Second Telephone Line | $6/mo lease + $5 activation | None. Client orders arrive through the books on their own terms; no order waits for a free line, and no week ever turns one away. | **COST ONLY** |
| Private Branch Exchange, Additional Trunk | $2.50/mo lease | None, as above — no call is ever refused for want of a trunk. | **COST ONLY** |
| Trading Turrets and the Squawk Box | $50/mo lease, per seat | None. No call is heard room-wide in play; a seat multiplies rent and gives the desk it stands on nothing. | **COST ONLY** |
| Recorded Telephone Lines | $500 once | None. No client ever disputes an order, so no tape is ever played back in the firm's defense. | **COST ONLY** |

### The Message Family

| Item | Cost | Benefit found | Verdict |
|---|---|---|---|
| TWX Teletypewriter Exchange | $15/mo lease | None. No written order or confirmation travels by it; out-of-town paper arrives as it always did. | **COST ONLY** |
| Electronic Mail and Messaging | $25/mo lease (behind the WORM archive) | None. The firm's written word — counsel answers, memoranda, client letters — moves at its standing pace from 1926 on paper; taking email changes no message's speed, reach, or record. It stands behind the records gate as a *prerequisite chain*, but the capability its description names is never delivered. | **COST ONLY** |

### The Desk Screens

| Item | Cost | Benefit found | Verdict |
|---|---|---|---|
| Trans-Lux Trans-Video Closed-Circuit System | $60/mo lease | None. No desk monitor appears or carries the tickers; the office renders one room (the Era 1 layout) across the century, and no screen stands in it. | **COST ONLY** |
| Quotron Desk Quotation System | $100/mo lease | None. The desk's quotations come from the board and the trade folio, complete, from 1926 — sixty years of desk screens change nothing the broker can see. | **COST ONLY** |
| Desk Quotation Workstation | $225/mo lease | None, as above. Its description promises "the last sale, the book of the day, and the client's standing, on a screen at the broker's elbow" — all three stand on other surfaces without it. | **COST ONLY** |
| Desk Quotation Workstation, Second Screen | $225/mo lease | None. A second helping of the first screen's nothing. | **COST ONLY** |
| Desk Quotation Workstation, Third Screen | $225/mo lease | None. | **COST ONLY** |
| Desk Quotation Workstation, Fourth Screen | $225/mo lease | None. | **COST ONLY** |
| Bloomberg Terminal | $1,600/mo lease, keying to $2,665/mo by 2025 | None — the most expensive standing charge in the game, and the audit's largest single finding. Its description promises "its data, news, and messaging on one machine": no data, news, or messaging in the game reads this holding. The two-year minimum term and the keyed road govern only what it costs. | **COST ONLY** |
| Bloomberg Terminal, Second Terminal | $1,600/mo keyed, as above | None. | **COST ONLY** |
| Bloomberg Terminal, Third Terminal | $1,600/mo keyed, as above | None. | **COST ONLY** |
| Bloomberg Terminal, Fourth Terminal | $1,600/mo keyed, as above | None. | **COST ONLY** |

### The Reading Machine

| Item | Cost | Benefit found | Verdict |
|---|---|---|---|
| Reading Machine Service | $30/mo lease, per seat | None — a named shortfall against its own face: "the machine's first pass over the morning's filings, transcripts, and statements, each summary standing with the documents it read named beside it, for the assistant to check." No summary is ever prepared, for any seat, at any price. | **COST ONLY** |

### The Routing Line

| Item | Cost | Benefit found | Verdict |
|---|---|---|---|
| The Private Wire | $100/mo lease | None. The firm's orders travel to the floor exactly as they did in 1926; there is no second office for the wire to link and no routing quality for it to raise. | **COST ONLY** |
| Instinet | $100/mo lease | None. No order can cross off the floor; every trade executes on the standing terms regardless. | **COST ONLY** |
| DOT and SuperDOT | $75/mo lease | None. No order is routed electronically end to end in any mechanical sense; small orders stand under no execution rule this node could satisfy. | **COST ONLY** |
| FIX Connectivity | $2,500 once | None of its own. It is the prerequisite for the Order Management System — a gate that opens onto a node which itself delivers nothing (below). | **COST ONLY** |
| Order Management System | $200/mo lease (behind FIX) | None. Its description promises orders "created once, routed electronically…, allocated across accounts, and checked before they go" — no order can be allocated across accounts in one act, and no pre-trade check exists for it to perform. | **COST ONLY** |
| Algorithmic Trading | $5,000 once | None. No order is ever worked by a machine's rules; the firm's trading is the player's hand, trade by trade, at any date. | **COST ONLY** |
| Co-Location at the Exchange | $1,200/mo lease (net worth past $500,000) | None. There is no speed in the game's execution for proximity to buy: every order in the century executes at the week's standing price on the same terms. | **COST ONLY** |

### The Connections

| Item | Cost | Benefit found | Verdict |
|---|---|---|---|
| Internet Connection | $19.95/mo lease, keying to $21.95 from Jun 2001, + $25 activation | **The wire.** From Feb 1, 1996, a client's wire account opens and runs only while a connection stands (Decision 189; `wireConnectionHeld` in instruments.ts, enforced at the opening and in the Client Book's face). The game's one standing example of the principle, exactly as Gregory stated it. | **ENABLES** |
| The T1 Line | $750/mo lease | **The wire**, on the same gate — the three connections stand parallel (Decisions 196, 228), and a T1 held from 1989 satisfies the gate the morning the wire opens in 1996. | **ENABLES** |
| Broadband Connection | $39.95/mo lease + $60 activation | **The wire**, on the same gate, from 2001. | **ENABLES** |

### The Wire and the Website

| Item | Cost | Benefit found | Verdict |
|---|---|---|---|
| The Firm's Own Website | $7,500 once | None. No client finds the firm through it; the pooled book's growth reads the capacity law alone. It is the prerequisite for the Client Portal — a gate opening onto the node below. See also the reverse door: the capability this branch's descriptions claim is delivered by the wire, behind a *connection*, with no website anywhere in its road. | **COST ONLY** |
| The Client Portal | $150/mo lease (behind the website) | None — a named shortfall: "the client's own account standing open to the client at any hour." The client who reads an account at any hour does so at the *wire*, which never asks for this node. | **COST ONLY** |
| The Social Media Presence | $50/mo lease (behind the WORM archive) | None. The firm has no public square in play to stand in; no client, rival, or reader ever meets it there. | **COST ONLY** |
| Research Distribution | $100/mo lease | None. No estimate from any analyst stands anywhere in the game for this service to gather, and the firm's own research travels nowhere it did not already reach. The encyclopedia and the counsel stand complete without it. | **COST ONLY** |
| Client Relationship System | $65/mo lease, per seat | None. Its description promises the client book "deepening… without touching client money" — the book's depth (standing, history, household) is identical with or without it, at every seat. | **COST ONLY** |
| The BlackBerry | $40/mo lease, per seat | None. No broker is ever reached away from the desk, because no message ever needs one to be. | **COST ONLY** |

### The Back Office

| Item | Cost | Benefit found | Verdict |
|---|---|---|---|
| The Firm's Own Computer | $10,000 once | None. Every settlement, statement, and tabulation in the game computes exactly and instantly from 1926, by hand, free. The paperwork crisis its description invokes ("the mainframe back office the paperwork crisis forced in the sixties") never arrives in play. | **COST ONLY** |
| Back Office Processing Service | $250/mo lease | None. No trade waits to clear and no statement waits to be struck; the bureau's machines would duplicate an office that never falls behind. | **COST ONLY** |
| WORM Storage and the Email Archive | $100/mo lease | None of its own. It is the tree's records gate — the prerequisite for Electronic Mail and the Social Media Presence — but both of those deliver nothing, so the gate opens onto empty rooms; and no examination ever arrives for the archive to answer. | **COST ONLY** |
| The Cloud | $200/mo lease | None. The back office's machines stand wherever they stand; capacity is never scarce, so renting it by subscription buys nothing. | **COST ONLY** |

### The Standing Guard

| Item | Cost | Benefit found | Verdict |
|---|---|---|---|
| Cybersecurity | $150/mo lease (behind the Internet Connection) | None that play can show. Its description is honest — "the work whose entire product is that nothing happens" — but the game holds no event for it to prevent: no breach, fraudulent instruction, or attack stands in any deck or engine road, so the guard's nothing-happening is indistinguishable from the nothing that happens without it. | **COST ONLY** |

---

## The Pre-Tree Fixtures (Era 1)

| Fixture | Terms | Finding | Verdict |
|---|---|---|---|
| The glass-dome ticker service | $25/mo from the founding morning; not purchasable, stands outside the lease cut-off, cannot be returned | The quotations themselves: the board, the folio, and the tape all read the standing prices this service carries. It is the price feed the whole game runs on — the principle's founding example, standing in the room before any catalog opens. | **ENABLES** |
| The Western Union black-box conversion | Automatic Jan 1, 1930 — not bought; the ticker lease steps $25 → $30/mo | The conversion's stated benefit is that "the lag retires with the box." No mechanical lag exists to retire: prices always stand at the week's standing, and the game's only lag is a line of text in the crash weeks ("paper tape running forty-eight minutes behind"), which belongs to 1929 and never recurs after the box arrives. The $5 step is mechanically real; the benefit is narrative only. | **PARTIAL** |
| The Trans-Lux lease | $50/mo (Step 3 fixture; now node #1) | Judged in the census above: the projected wall display, delivered as promised. | **ENABLES** |
| The Philco radio purchase | $150 once (Step 3 fixture; now the radio-console node) | Judged in the census above: a ledger line and nothing else. | **COST ONLY** |

---

## The Gap List — Every Cost-Only and Partial Item, With a Proposed Benefit

Each proposal names the *shape* of a feature or benefit realistically tied to what the technology historically did — for Gregory to rule on. No build is proposed here, and no figures are invented beyond the shape. Items are grouped by family; every gap item appears.

### Ticker Chain
- **Dow Jones Broad Tape** — the news wire was the era's market news feed. Proposal: the Morning Paper's market news reads the tape — with it, the paper carries the full wire (the week's news items in depth, as the packs carry them); without it, the paper carries headlines and the firm's own reporting only. The information gain its description already promises, made real.
- **Black-box conversion (PARTIAL)** — give the lag a mechanical existence in the crash weeks it belongs to: while the tape runs late (Oct–Nov 1929), the folio's quotations stand at the last printed standing rather than the floor's, and the black box's arrival is what retires that staleness for the tape's remaining crowded days. The conversion then buys the thing its notice says it buys.

### Board Family
- **Teleregister Automatic Quotation Board** — historically the board kept current *by wire*, with the day's full line per name. Proposal: the board gains the week's open, high, and low columns beside the last price — which asks the Data lane's packs to carry those fields (they carry one price per week today); until they do, the honest interim shape is the board standing current *during* the week (the folio and board read the standing the morning it prints) where the hand-chalked board reads at the Saturday close.
- **A Larger Quotations Board** — the family note already states the law ("twelve at a time as it stands, fourteen enlarged") and the room layout already carries `maxRows: 12 | 14`. Proposal: enforce the standing law — the board shows twelve names (holdings first, then watched, as the note seats them) and this purchase raises the board to fourteen. The smallest fix in this report: the promise, the config field, and the note all stand; only the reading of them is missing.

### Room Fixtures
- **Radio Receiver, Console** — radio's gift was the era's public moments in the room, and market reports at the close. Proposal: with the set standing, the era's broadcast moments arrive as moments in the office (the fireside voice, the war news, the market report at the era's close) — items in the week's paper and the room that only a house with a set hears as they happen. The two **face turns** (tabletop, desktop) ride on the console's benefit: they keep the set standing in its era's form, and stand or fall with it.
- **Television Receiver, Console** — the same shape in pictures: the era's televised public moments arrive in the room from 1950. The **Color Face** rides on it as the console's face turns do.
- **Television — Market Programming** — from Nov 14, 1966, market-hours television was a working instrument: a market wrap in the room during market hours. Proposal: with this node, the week's paper gains the televised market wrap — the day's market summarized as the program summarized it — an information surface no other node provides.
- **IBM Selectric Typewriter** — the correspondence machine. Proposal: the assistant's typed work — client confirmations, counsel letters, the era's statements — is struck the week it is asked for; without a machine of its class, typed correspondence carries the hand machines' pace (a week's turn on the office's paper work). The benefit is the office's paper moving at the speed the era's desks expected.
- **Fax Machine** — documents at the speed of a call. Proposal: time-sensitive paper — offering circulars, venture documents, signed forms — arrives the morning it is sent instead of by the post's schedule; where a circular's window is short, the fax is what lets the firm act inside it.

### Bookkeeping Machines (all five)
- The five Burroughs machines historically did one thing: the books figured fast and struck clean, by machine instead of by hand. Proposal (one shape for the family, the machines standing as its eras' forms): the Ledger's closing is figured work — without a bookkeeping machine of the era's class, the monthly settlement carries a hand-figuring exposure (a mis-posted entry the assistant must catch, stated plainly when it lands); with one, the books close clean and the era's figured annual statement stands at the era close. The family's five parallel forms then differ as the record says they differ — by the kind of work each figures — rather than by nothing.

### Telephone Family
- **A Second Telephone Line / PBX Additional Trunk** — the telephone became the room's second ticker: orders came by phone. Proposal (one shape for both): phone orders are a flow with a capacity — the week's client order slips that arrive by telephone are taken up to the lines the room holds; a turned-away call is a client whose order went to another house. The second line and the trunk raise the flow, as their descriptions seat them.
- **Trading Turrets and the Squawk Box** — a call heard by every desk at once. Proposal: with turrets, a circle member's or client's call is heard room-wide — the counsel and the order it carries reach every broker's book, not only the desk that picked up; per seat, as the register seats it, because a desk without the instrument does not hear.
- **Recorded Telephone Lines** — the tape that settles disputes. Proposal: disputed orders enter the game as events (a client swears the order was otherwise); with the dealing lines recorded, the tape settles the dispute in the firm's favor and the client's regard holds; without it, the firm makes the client whole and eats the difference.

### Message Family
- **TWX Teletypewriter Exchange** — written orders at the speed of a call, the paper already made. Proposal: out-of-town orders and confirmations — the venture and syndicate paper of other cities — arrive written and standing the week they are sent, where the post's road governs without it.
- **Electronic Mail and Messaging** — the written word at telephone speed, with a record attached. Proposal: correspondence with clients, circle, and rivals answers inside the week it is sent (counsel and memoranda already trade in weeks; email is what makes an exchange a conversation instead of a correspondence), and it is the realistic standing the client-facing branch's later nodes presume.

### Desk Screens (all ten)
- One shape for the family, historically exact: a desk screen is *quotations at the broker's elbow* — the last sale, the book of the day, and the client's standing without rising to read the board. Proposal: the trade desk's own quote standing rides on a held screen — with one, the trade folio carries the desk's fuller line (the book of the day beside the quote, the client's standing on the same face); without one, trading reads from the board and the folio as they stand. The chains then differ as the record seats them: Trans-Video and Quotron are the early forms; the workstation chain and the Bloomberg branch are the mature forms, and **Bloomberg's** own promise — data, news, *and messaging* on one machine — is the family's fullest shape: the news wire and the Street's messaging at the desk, which no other node in the tree offers at any price. At $1,600–$2,665 a month, this family is where the principle bites hardest, and Bloomberg is the first node any remedy should reach.

### Reading Machine
- **Reading Machine Service** — its own description is the proposal, already written and ruled into the register: the machine's first pass over the morning's filings, transcripts, and statements, each summary standing with the documents it read named beside it, for the assistant to check against the documents themselves. Proposal: build what the face promises — the assistant's briefing gains the machine's readings (a summary standing beside the morning's paper items, named to its documents), per seat as registered.

### Routing Line
- One shape underlies the whole line: historically these are *execution* technologies — they changed what an order cost and how surely it landed. The game today has no execution quality for them to move (every order executes at the week's standing price on identical terms), so the family's proposals share one foundation: a standing for execution quality that crowded weeks can strain.
- **The Private Wire** — the house's own wires between its offices: orders and out-of-town clients on the firm's own circuit. Proposal: the first routing standing — the firm's orders travel its own wire (execution holds its terms in the crowded weeks where the public road strains), and out-of-town order flow (the venture and circle paper of other cities) rides on it.
- **Instinet** — the first standing alternative to the floor for a block. Proposal: block orders (the large end of the firm's and clients' trades) may cross off the floor — executed whole at the standing, where a block on the floor moves the standing against the house that works it.
- **DOT and SuperDOT** — small orders under a three-minute execution rule, routed end to end. Proposal: small orders settle inside their week as a rule, guaranteed by the machine — in the strained weeks (the paperwork crunch, the crash's volume), the small order is the one that still lands on time.
- **FIX Connectivity** — one language between the firm's machinery and every counterparty's. Proposal: FIX is the trunk the modern branch stands on — it already gates the OMS as a prerequisite; its own benefit is the firm's orders speaking to the electronic venues (the Instinet crossing and the wire-era routing read it as their road).
- **Order Management System** — orders created once, allocated across accounts, checked before they go — its description again. Proposal: one order, many accounts — the player may work a single order across several client accounts in one act, allocated as the blotter allocates it; and the pre-trade check stands: an order that would breach a client's cash or a rule is refused *before* it goes, with the reason on its face.
- **Algorithmic Trading** — orders worked by the machine's rules. Proposal: standing instructions on the firm book — the player sets a rule (accumulate a name toward a standing, distribute one down) and the machine works it week by week at the standing prices, reported in the week's notices. (Note for Gregory: this shape now stands beside the broker-autonomy build in flight — brokers working their books by their own judgment, ruled Dec 29 — and the two should be settled as one design when this proposal is ruled on, not built as rivals.)
- **Co-Location at the Exchange** — speed, at the matching engine's own address. Proposal: in the fast weeks of its era (the flash events the decks already carry), the co-located firm's orders execute at the week's opening standing rather than the close the rest of the Street reads — the last step of the routing line, priced like it, and the only node whose size measure ($500,000 of net worth) already treats it as an institution's instrument.

### Connections
- No gap. The three connections are the principle's standing proof: each enables the wire, and letting the last one go closes it (Decision 193's road, enforced).

### Wire and Website
- **The Firm's Own Website** — the firm's public door on the web. Proposal: from 1996, the pooled book's discovery reads the web — clients who find the firm find it here (the pooled growth the capacity law judges reads a house with a website as a house that can be found), and the website is the realistic root under the client-facing branch: the wire's client channel stands behind the firm's own presence, not only behind a connection.
- **The Client Portal** — the client's account open to the client at any hour, as its face promises. Proposal: with the portal, clients read their own books — the mailed statement stops being the book's only road, and client patience reads a client who can see his standing as a client who calls less and waits longer.
- **The Social Media Presence** — the firm's word in the public square of the new century. Proposal: in its era, the pooled book's discovery gains the social road (the square is where Era 9's young clients stand), under the supervision and recordkeeping its description already names — which is what seats it behind the records gate.
- **Research Distribution** — the whole Street's estimates read in one place. Proposal: the trade folio gains the estimates line — beside a company's record, the Street's collected earnings estimates as the services carried them (I/B/E/S from about 1976, First Call from 1984), an information surface the encyclopedia does not duplicate: the book tells what a company is; the estimates tell what the Street expects of it.
- **Client Relationship System** — the client book as a system: standing, history, and household in one place the whole desk reads. Proposal: the household view — clients grouped by household with their combined standing on one face — and the assistant's client answers read the system (a client's whole history at hand when he is asked about, where the green book's memory governs without it).
- **The BlackBerry** — the broker reachable away from the desk. Proposal: in the event weeks of its era — the weeks the decks make crowded — a broker carrying the device answers his clients inside the week; counsel and orders that would wait for his return to the desk do not wait.

### Back Office
- **The Firm's Own Computer / Back Office Processing Service / The Cloud** — one shape across the family's three forms (own the machine, buy the service, rent the capacity): the book's *processing capacity*. Proposal: settlements are work, and the work has a volume — the paperwork crisis of 1968–70, which the computer's own description invokes, arrives in play as it arrived in fact: fails and backlogs in the strained weeks, which a house meets with the back office it holds (its own machine, the bureau's service, or the cloud's capacity in their eras) and suffers without. The three forms then differ as the record seats them — capital against rent against subscription — over the same capability.
- **WORM Storage and the Email Archive** — the books and records kept under the write-once condition. Proposal: examinations enter the game — the Commission's and the Exchange's records examinations of the regulated eras read the archive: with it, the firm's records stand as kept and the examination closes clean; without it, the examination finds the paper road's gaps. The gate it already forms for email and social then guards something real.

### Standing Guard
- **Cybersecurity** — the guard whose product is that nothing happens. Proposal: give the era its attempts — from Era 8, fraudulent instructions and attempted breaches arrive as events in the decks (a wire instruction that is not the client's, an intrusion at the connection); with the guard standing, each attempt is stopped and reported in the week's notices (the nothing-happening, made visible as a stopped something); without it, an attempt can land on the firm's own cash and standing — client money stands untouched throughout, under Decision 98, as it must.

---

## The Reverse Door — Features Standing Ungated

Features in play today that a technology historically enables, standing open with no technology held:

1. **The clients' online channel vs. the Firm's Own Website and the Client Portal (the clear case).** The wire gives clients account access at any hour from Feb 1, 1996, gated on a *connection* alone (Decision 189, as ruled). The two nodes whose descriptions claim exactly this capability — the website ("the root of the client-facing branch") and the portal ("the client's own account standing open to the client at any hour") — gate nothing, and the wire never asks for either. Historically, a client reached an account online through the firm's own web presence standing on its connection; the game delivers the capability behind the wire's cable and leaves its named owners as furniture. Whether the ruled gate should stay the connection alone is Gregory's to settle — the audit names the shape, not a defect in the ruling.
2. **The Morning Paper's full news vs. the Dow Jones Broad Tape.** The market's news stands complete in the paper from 1926 with no news service held; the tape that historically *was* that news sells for $35 a month and changes nothing (cross-reference: the gap list).
3. **Desk quotations vs. the whole Desk Screens family.** The trade folio puts the last sale, the book, and the client's standing before the player from the founding morning, with no screen of any era held — the capability ten nodes across six decades exist to provide, standing open from a chalkboard. (The board and the folio are the era's honest surfaces; the finding is that the screens were never given anything of their own to be.)
4. **The encyclopedia's GameWiki form (Jan 1, 2002) vs. any connection.** The seed book's form turns to a web wiki on its date alone (encyclopedia.ts), with no connection of any kind held — a web-form surface standing in a house that may never have taken the wire. Named with its caveat: the encyclopedia is the *player's* reference, arguably out-of-world furniture rather than a firm system, and Decision 247 seats its form by date. It is a question for Gregory, not a defect.

---

## Closing Notes

- **The pattern is structural, not an oversight of one node.** Step 6 built the tree as a faithful register — qualification, taking, rent, the road back — and the register's population was ported from the reference build's catalog, where the same standing held. The effects layer was never built for any build: one gate (the wire's) exists because Step 10's instruments work needed it, and one display (the Trans-Lux) because the office scene was painted around it. The principle Gregory stated today is, in effect, the commission for that missing layer.
- **Two honest limits on any remedy.** The packs carry one price per company per week, so benefits that need open/high/low (the Teleregister's face) wait on the Data lane's fields. And the office renders one room across the century in this build, so later-era fixtures (screens, sets, turrets) have no room presence to stand in until the room itself turns with the eras.
- **What already satisfies the principle, to build on:** the Trans-Lux (a display the room lacks without it) and the three connections (a capability that closes when the last one goes). Both shapes — *a surface that exists only while the tech stands* and *a capability gated on the tech standing* — are the two forms every proposal above takes.
