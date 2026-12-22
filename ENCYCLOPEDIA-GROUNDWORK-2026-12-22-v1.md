# Encyclopedia Groundwork — What the Standing Record Carries for the 0.16.x Line (2026-12-22, v1)

Stocks Dynasty, Development lane. This study opens the 0.16.x line (the Game Encyclopedia, evolving into the GameWiki). It is a design study: no code, no builds. It reads the standing record entire — the design brief, the built machinery in the Flutter tree and the Swift reference, and the content side in the research deliverables and the citation carriers — and states what stands decided, what stands built, and what content exists. It closes with the open choices the design walk will face, each stated neutrally with the evidence bearing on it. This study makes no recommendation and invents no content; where a fact is not in the record, the study says so.

The sources of record: DESIGN-BRIEF-2026-12-21-v125.md (Decisions 1–240); the staging tree at flutter/repo-tree/ (the engine package at packages/stocks_dynasty_engine/, the data package at packages/stocks_dynasty_data/, the app at app-wiring/); the Swift reference at app/ (Sources/StockCenturyEngine/ and Tests/); the mockup log at mockups/MOCKUP-LOG-2026-12-21-v156.md; the era research deliverables at the workspace root (the ERA*-INSTRUMENTS-DESIGN, ERA*-NEWS-DECK, and ERA*-VENTURE-CATALOG files, and VENTURES-RESEARCH-2026-12-07-v1.md); the Invented Century trial packs under data-proof/trial/; and ROADMAP-2026-12-21-v22.md. Where this study states what the build does, it states the build as it stands on Dec 22, 2026.

---

## 1. What Stands Decided

Unlike the line before it, this line does not open on bare ground. The encyclopedia itself was ruled at the game founding, in a run of decisions that also fixed the help system the line must complete. The record states them in terms.

### 1.1 Decisions 64 to 69 — The Encyclopedia Itself (Gregory, Dec 7, 2026)

**Decision 64 — the Game Encyclopedia, evolving into the GameWiki.** The game carries its own reference work explaining stock concepts — dividends, shares outstanding, earnings per share, and their kin — in plain language for teen readers. (a) The FORM EVOLVES WITH THE ERA, like the office and its technology: through 2001 it is the GAME ENCYCLOPEDIA, presented as the era reference book; in the eras after 2001 it evolves into the GAMEWIKI, presented as a wiki. (b) CONCEPT TERMS ARE LINKS: wherever a covered concept word or data-point label appears in the app, it renders as a link to its encyclopedia entry. (c) Entries are educational content under the same discipline as the rest of the app: plain explanations, era-appropriate presentation, citations with links under Decisions 55, 56, and 63 for the claims an entry makes, and opening or reading an entry never costs game time under Decision 57.

**Decision 65 — linking is selective.** Not all words take encyclopedia links. A term is linked when it is a stock-market or finance concept a young reader may genuinely not know. Ordinary words whose meaning is already plain — Headquarters, Employees, Founded, and their kin, as the decision first named them — are never linked. The test is whether the reader plausibly needs the explanation; linking the obvious teaches the player to ignore the links. (Refined by Decision 66.)

**Decision 66 — the link test is "something worth teaching," meaning OR value.** (a) CONCEPTS the reader may not know (Dividend, Shares Outstanding, Earnings Per Share): the entry explains what the term means and why it matters. (b) KNOWN TERMS whose value as investor information deserves explanation (Employees is the standing example): the word needs no definition, but the entry explains why a broker watches this number and how to read its changes; known terms with teaching value are linked, and the entry leads with the value, not a dictionary definition. (c) PLAIN FACTS with no real investor significance (Headquarters is the standing example) take no link and no standing context. Where one specific company case genuinely carries significance, that story is told in the company own description or notes, never by linking the everyday word.

**Decision 67 — encyclopedia links are dotted, with a hover summary.** Encyclopedia links carry a DOTTED underline, visually distinct from citation links, which keep their solid underline (Decisions 55, 56, and 63) — the two kinds of link never blur. Hovering an encyclopedia link (and, on touch devices, the equivalent first touch or press-and-hold) shows a SUMMARY of the entry — a short card with the article gist — together with the context that clicking or tapping the link takes the player to the full article. The summary lets a player learn the point in place and choose whether the full article is worth the visit; per the accessibility policy the same summary is reachable by keyboard focus and announced to VoiceOver, and opening the article never costs game time (Decision 57).

**Decision 68 — the hover summary card anatomy** (Gregory, Dec 7, 2026, reviewing Mockup 3 v10): (a) the card appears CLOSE to the link it belongs to, anchored at that word — not floating away from it. (b) The card body is the entry summary in plain text. (c) The way onward is its OWN FINAL LINE: "Read the Full Article" (or its era equivalent), set as a LINK in smaller text, standing out clearly as the thing that happens when you click — never folded into the summary sentence, where v10 buried and garbled it.

**Decision 69 — link when the lesson generalizes** (Gregory, Dec 7, 2026, extending Decision 66): INDUSTRY and FOUNDED take encyclopedia links under the value branch of Decision 66. The entry for Industry teaches how the business a company sits in shapes how its stock behaves over time; the entry for Founded teaches company age and its risk shape. The governing line across Decisions 65 to 69: LINK WHEN THE LESSON GENERALIZES — a teaching that transfers to every company and era earns the link; significance particular to one company is told in that company prose, not by linking the everyday word. Headquarters remains the standing plain example under this line.

### 1.2 The Two-Layer Help Rule (Recorded With Decision 107, Gregory, Dec 11, 2026)

The technology pass sittings recorded four rulings that stand beyond the pass, and the first of them is the help system this line completes. **The two-layer help rule**, standing for all screens: a screen carries (a) basic in-the-moment help on the screen itself, or as hover and focus text of a sentence or two, AND (b) the encyclopedia depth behind it, by the dotted concept links of Decisions 64 to 69 — the link hover and focus card gives the gist as plain text, with "Read the Full Article" as the card own final line in smaller link text; the in-the-moment layer stays brief where the link carries the depth, and **no text is duplicated between the layers**. Decision 107 is the ruling the task of this line hangs on: the encyclopedia is not a feature beside the help system; it is the help system second layer, and the first layer is defined against it.

### 1.3 The Citation Decisions That Bind Every Entry

Four earlier decisions bind the entries as they bind every screen, and Decision 64(c) names three of them in terms:

- **Decision 55** (Gregory, Dec 7, 2026): screens carry citations with links — the data shown on a screen carries citations with links to where the data comes from, presented so a player (or a teacher) can follow them to the underlying record.
- **Decision 56** (Gregory, Dec 7, 2026, extending Decision 55): citations run THROUGHOUT the whole app. Every screen that presents data or a historical claim carries its sourcing with links. If the game states it, the game can show where it comes from. Citation presentation stays era-dressed and unobtrusive, and it never breaks the no-look-ahead rule.
- **Decision 57** (Gregory, Dec 7, 2026): players choose where links open — the default browser or a viewer within the game, an app-wide setting — and reading sources never costs time: the game is turn-based, no clock runs while the player reads, and the player returns to exactly the moment they left.
- **Decision 63** (Gregory, Dec 7, 2026, reviewing Mockup 3 v5): citation links follow one format everywhere — source name, then the date, in the same position and style for every source, the whole citation forming the link; the date precision follows the publication own period, but the structure never varies.

### 1.4 The Standings That Presume Encyclopedia Content Exists

A second family of rulings does not design the encyclopedia but spends it: instruments and subjects the game declines to make tradable are carried, in ruling after ruling, on the encyclopedia as one of their honest seats. The line inherits every one of these as promised content.

- **Decision 157 — the risk instruments are lessons only** (Gregory, Dec 17, 2026): no structured credit paper and no credit derivative stands tradable at the desk at any date in Era 7. The instruments are carried entire on the four seats that can carry them honestly: **the news deck, the rosters, the encyclopedia, and the venture book own paper** — the catalog fallen records among them (E7-18, the structured mortgage and collateralized debt obligation record; E7-24, the Bear Stearns funds; E7-26, the Lehman repo line).
- **Decision 186 — crypto: lessons and rival standings only** (Gregory, Dec 18, 2026): crypto dealing stands at neither desk in Era 9 — **lessons in the deck and the encyclopedia**, and standings in the rival register, and nothing dealt.
- **Decision 187 — the options desk at its dated forms** (Gregory, Dec 18, 2026): the desk expiries stand unmoved, and the era daily expirations (the Tuesday listings of April 18, 2022 and the Thursday listings of May 11, 2022; the same-day share standing at some 43 percent in August 2023 and 59 percent across 2025) stand carried as **deck, encyclopedia, and weather only** — record, not machinery.
- The same seat is named inside the era instrument rulings the decisions summarize: the gold trust and the leveraged and inverse suite stand "in the deck and the encyclopedia, not on the desk list" (Decisions 155 and 167, carried forward in the Era 8 and Era 9 rulings); the actively managed funds arrival stands "as era fact in the deck and the encyclopedia" (Decision 167's ground, restated in the Era 9 ruling); the crowd season of January 2021 stands carried as lessons "in the deck and the encyclopedia" (Decision 168's road, restated in the Era 9 ruling); the day trader own desk stands as rival color in "deck, rosters, encyclopedia" (the Era 6 wire ruling). The encyclopedia is, by the accumulated record, the game standing seat for teaching what it will not trade.
- **Decision 83** (the newspaper) names the encyclopedia among the game evolving surfaces: "an evolving surface, like the game art, its display type, its assistant, and its encyclopedia (Decision 64)" — its form follows the medium of the in-game date, under a discipline that never changes.
- **Decision 2** (Gregory, Dec 6, 2026) settles the content-asset standing the entries will live under: data and content packs are separate assets — licensed price data cannot be redistributed openly; **curated news/lesson packs are separate assets**.
- **Decision 12** (Gregory, Dec 6, 2026) stands adjacent rather than inside: the assistant serves as the tutorial throughout the whole game, explaining mechanics and new-era unlocks. The assistant is a third teaching voice beside the two layers, and no decision states how the three divide their work.

---

## 2. What Stands Built

The mechanism stands built in a first, deliberately seeded form — built early, under the founding decisions, and named in its own header as the seed of this line. The walk therefore starts from a working mechanism with almost no content in it, which is the reverse of the position the IPO line opened from.

### 2.1 The Mechanism Stands Built in the App Layer

The file app-wiring/lib/encyclopedia.dart (938 lines) implements Decisions 64 to 69 under their numbers:

- **The entry model.** An EncyclopediaEntry carries a term, a summary (which always stands — it is the text of the hover card, and of the article page for an entry whose full article is still in preparation), optional article paragraphs (runs of plain text and of linked terms, so an article carries dotted links inside its own prose), an optional inset illustration (a heading and a short scene that teaches by example, carrying no invented figures), a See Also list, and a sources list.
- **The seed entries.** A constant map, kEncyclopediaEntries, carries ten entries: Dividend, Shares Outstanding, Earnings Per Share, Employees, Industry, Founded (the company detail screen terms, the Decisions 65, 66, and 69 test applied term by term — Headquarters has no entry and takes no link, by the standing example), and Allotted Participation, Participant, Syndicate, Stage Reached (the venture desk and ledger terms). **One entry carries a full article: Employees**, the article approved with Mockup 19. The other nine carry summaries alone. **One entry carries sources: Employees.** The other nine carry empty source lists.
- **The link and the card.** The EncyclopediaLink widget renders the dotted underline, distinct from the citation link solid underline (links.dart carries the citation treatment). Hover, keyboard focus, a first touch, a press-and-hold, or activation raises the summary card, anchored at the word through a layer link; the card body is the summary in plain text, and its own final line — "Read the Full Article," a link in smaller text — opens the article page, exactly on Decision 68 anatomy. The link is a real button; its semantics label carries the term and the summary together, so VoiceOver announces the summary on focus, per Decision 67.
- **The article page.** EncyclopediaArticlePage stands in the book form approved with Mockup 19: a navy header band naming the book and the in-game month, a Volume I plaque, the article on a book page, the inset illustration where the article carries one, See Also links in the dotted treatment, sources in the solid citation treatment, and a standing footer line — reading never advances the clock. An entry whose full article is still in preparation shows its summary on the same page form and says so plainly ("The full article for this entry is in preparation"), never a dead end. The page footer carries a Credits plaque opening the Credits page (Section 2.3).
- **The header discipline.** The file header states the seed terms of the whole build: "no entry looks past the in-game date: an entry is teaching text, true in every era the book form covers." Entries as built are timeless texts, written once and true at every date the book covers.
- **The form chooser stands as a stub.** An EncyclopediaForm type exists with one value, book; the chooser function encyclopediaFormForDate returns the book form for every date, and the article page asserts the book form. The code comment names the chooser as the one place the choice is made, and states that the wiki form joins it when this line reaches it. The GameWiki form itself does not stand built in any part.

### 2.2 Where the Links Stand

Dotted encyclopedia links stand built on exactly two surfaces: the **company detail screen** (company.dart — the About card labels, with EncyclopediaLink widgets for the ruled terms) and the **venture desk and venture ledger** (ventures.dart, venture_ledger.dart — the four syndicate terms). No other screen carries a dotted link: not the trading floor, not the portfolio, not the news deck, not the New Issues Desk, not the Supply Catalog. Widget tests in app-wiring/test/widget_test.dart cover the encyclopedia as built.

### 2.3 The Credits Page Stands Built, Generated From the Carriers

The encyclopedia back matter stands built entire. app-wiring/lib/credits.dart carries the Credits page Gregory ruled on Dec 11, 2026, in the form approved with Mockup 22: a page listing and linking all citations and sources used for the encyclopedia entries, the company profiles, the news, and the stock prices, in standing groups (Encyclopedia Entries, Company Profiles, News, Stock Prices). **The page is generated, never hand-listed**: the aggregation reads the citation data the carriers themselves hold — the entries own source lists (encyclopedia.dart), the company descriptions citations (company.dart), the news deck per-item citations (news.dart), the pack price points and their routes (the engine pack model), and the commission schedule citation (the engine revision notes) — and composes the page from what it finds, each distinct citation standing once, in the one format of Decision 63, rendered as a link only where the project holds a real address for the source. A later pack or entry that adds a source adds it to this page with no change to any list, because there is no list.

### 2.4 The First Layer as Built

The two-layer rule first layer — basic in-the-moment help on the screen itself, or as hover and focus text of a sentence or two — stands built in places, not as a uniform system:

- **The options desk** carries the ruled form in terms: options.dart holds the desk help as "a sentence or two of in-the-moment help standing on the surface itself," with the fuller layer behind it, keyed by date (the Era 5 form stated separately).
- **The trading floor** carries the same standing in its comments and its surface: trading.dart states the two-layer help rule standing there as it stands everywhere — the help sentence on the surface itself, and the fuller reading one tap past it, in the commission reading.
- **The assistant conversation** carries a help topic in character: conversation.dart names asking the assistant how anything works as the help system in character, with a "How Things Work" topic returning plain explanations beside the guided tutorial of tutorial.dart (the assistant-as-tutorial build of Decision 12, the guided first trade on the real screens).
- **The office room** carries hover and focus labels throughout: the door nameplates and room labels of founding.dart appear on hover and on keyboard focus alike, under the News-Door Ruling.
- **The Settings screen** states standing facts in its notes (settings.dart — the sound section note among them, settled in the Dec 19 sweep fix), the in-screen statement form the sweep adopted where no control exists.

No decision and no build report known to this study audits the first layer screen by screen against the rule "standing for all screens." The layer stands where a build happened to carry it.

### 2.5 What Does Not Stand Built

Stated as a list, so the walk starts from the true position:

- **No GameWiki form.** The form type carries the book alone; no wiki presentation, furniture, or behavior stands anywhere in the tree, and no mockup of the wiki form stands in the mockup log (Mockup 19 is the book article page; Mockup 22 is the credits page; no contents or wiki drawing stands among Mockups 1 to 50).
- **No way in besides the links.** No contents page, index, browse, or search surface for the encyclopedia stands built; the article page is reached only from a summary card "Read the Full Article" line, and the credits page only from an article page footer. A player cannot open the book and look at what it holds.
- **No entry record kind in the pack format.** The data package and the engine carry nothing encyclopedia-shaped: the pack form carries companies, price series, corporate actions, events, and offering records, and no entry kind stands among them. The entries live as constants in the app layer, in Dart, beside the screens.
- **No full articles beyond Employees, and no sources beyond Employees.** Nine of the ten seed entries stand at summary length with empty source lists.
- **Nothing in the Swift reference.** The reference implementation carries no encyclopedia, no links, and no credits page; the mechanism is Flutter-only, and the Swift oracle cannot verify any of it.
- **No date gating of entries as content.** The built discipline is the header sentence — entries written true in every era — not a mechanism: no entry carries a date range, an era keying, or a first-standing date, and no machinery decides whether an entry may be read at a given in-game date.

---

## 3. What Content Exists

### 3.1 The Seed Content

The whole of the entry content in existence is the seed of Section 2.1: ten summaries, one full article (Employees, with its inset illustration, its See Also line, and its sources), written in the house voice for teen readers. The mockup record carries the article form the one article stands in (Mockup 19, approved Dec 7, 2026, with a heart reaction) and the company detail form the links stand in (Mockup 3, approved in v11 form, Dec 7, 2026, carrying Decisions 53 to 69 accumulated).

### 3.2 The Research Corpus That Could Seed Entries

Entry-shaped raw material exists in quantity, in research dress rather than entry dress:

- **The era instruments designs** (ERA5- through ERA9-INSTRUMENTS-DESIGN) read each era instruments entire — what each instrument is, how it worked, what the record carries — and five of them (Eras 5, 6, 7, 8, 9) carry a Drafted Game-Facing Text section: game-facing prose drafted inside the research, the nearest thing in the record to entry text for the instrument families, including the lessons-only subjects of Decisions 157, 186, and 187.
- **The era news decks** (ERA1- through ERA9-NEWS-DECK) carry the century dated story items with their citations — the deck seat the lesson rulings name beside the encyclopedia.
- **The ventures research and catalogs** (VENTURES-RESEARCH-2026-12-07-v1.md; ERA1- through ERA9-VENTURE-CATALOG) carry the underwriting and syndicate explanations the four built venture entries summarize.
- **The technology and tech-tree research** (TECHNOLOGY-PASS-DESIGN, the TECH-TREE-* files, the ERA*-FIXTURE-PRICES files) carries the machinery explanations behind the Supply Catalog terms.
- **The Invented Century trial packs** (data-proof/trial/) carry a full playable century — company descriptions and per-era news decks as data — exercising arrivals and trading across all nine eras. They carry no encyclopedia content of any kind.

None of this material stands in entry form: no summary-and-article pairs, no See Also structure, no per-entry source lists. It is research a writing pass would draw on, under the citation discipline, not entries awaiting a loader.

### 3.3 The Citation Data Behind the Credits Page

The credits generation of Section 2.3 defines what citation data exists and where: the entries source lists (one entry populated), the company descriptions citations, the news deck per-item citations, the pack price points and their verification routes, and the commission schedule citation. This is the citation corpus any entry-writing program inherits: an entry claim that rests on the era research stands behind deliverables that themselves carry sources, in the record form the credits page already aggregates.

### 3.4 What Stands Nowhere

Stated plainly, because the walk depends on it: **no entry text exists for any of the lessons the rulings promise.** No entry for the structured credit instruments or the credit default swaps of Decision 157; none for crypto under Decision 186; none for the daily expirations under Decision 187; none for the gold trust, the leveraged and inverse suite, the actively managed funds, or the crowd season that the era rulings seat in the encyclopedia. No term population beyond the ten seeds stands researched or listed anywhere — no catalog of the concepts the century screens will use, era by era or whole. And no text of any kind stands written for the GameWiki form: no entry carries a wiki-era variant, and no decision or drawing states what changes in an entry when the book becomes the wiki. The roadmap statement for this line (Section 4) speaks of "the full entry set for the whole century"; the full set stands today at ten summaries and one article.

---

## 4. The Roadmap Statement for the Line

ROADMAP-2026-12-21-v22.md states the 0.16.x line in three bullets, and carries nothing further for it — no groundwork commission named, no mockup named beyond the line own terms, no sub-items beyond these:

- The encyclopedia mechanism: dotted concept links with hover and focus summary cards on the company and data screens, under the link-when-the-lesson-generalizes test (Decisions 64 to 69).
- The full entry set for the whole century, written plain for teen readers and cited; reading never costs game time (Decision 57).
- Both forms ship in this line: the era reference book through 2001, and the GameWiki for in-game dates after 2001 (Decision 64).

The statement presumes two things the record does not yet carry, and this study flags both rather than smoothing them: a full entry set, where Section 3.4 states the present standing; and the GameWiki form, where no design, drawing, or built part of it stands (Sections 2.5 and 3.4). It also leaves the mechanism placement wider than the build: the statement puts the links "on the company and data screens," where the build carries them on the company detail and venture screens alone (Section 2.2).

---

## 5. The Open Choices, Numbered for the Walk

Each choice is stated neutrally. The evidence bearing on it stands beneath it. No choice in this list carries a recommendation from this study.

### Choice 1 — The Entry Population

How the full entry set is decided: the Decisions 65 to 69 test applied term by term as screens and subjects arise (the built course), or a researched population of terms settled in advance — per era, or for the whole century at once — from which entries are written.

*Evidence:* the built seed grew term by term from the two surfaces that carry links (Section 2.2). The roadmap statement presumes a full entry set for the whole century (Section 4). No researched term population stands anywhere in the record (Section 3.4). The link test itself is settled law (Decisions 65, 66, 69) and is not reopened by this choice; the choice is the population process, not the test.

### Choice 2 — Where the Entries Live

Whether entries remain constants in the app layer, as built, or become a record kind carried in the data packs — per era, per data set, or in a content pack of their own — loaded like the rest of the game content.

*Evidence:* the entries stand as Dart constants today, and the pack format carries no entry kind (Sections 2.1, 2.5). Decision 2 settles that curated news and lesson packs are separate assets. The game already runs two data sets chosen at founding (Decisions 136 and 137 — "Invented Century" and "Real World Data"), and no decision states whether the encyclopedia is one book for both sets or a book per set. The credits generation reads the entries where they stand; a move moves its first group with it.

### Choice 3 — The Full-Article Standard

Whether every linked entry is owed a full article in this line, or whether the summary stands as the complete form for some entries — and, in the second case, what becomes of the built "entry in preparation" state: a standing honest form, or a placeholder the line retires entry by entry until none remain.

*Evidence:* one of ten seed entries carries a full article (Section 2.1). The article form stands approved (Mockup 19) and the in-preparation state stands built in the same page form, saying so plainly. The roadmap statement speaks of the full entry set without distinguishing summaries from articles (Section 4).

### Choice 4 — The GameWiki Form

What the post-2001 form is: the book presentation redressed as a wiki in presentation alone, or a form with the wiki own furniture — contents, search, cross-linking between entries, a recent-changes or history face — and where the boundary keys: Decision 64 says the book runs "through 2001" and the wiki stands "in the eras after 2001"; the roadmap says "for in-game dates after 2001."

*Evidence:* Decision 64(a) rules the evolution and names no furniture. The form chooser stands built as the one place the choice is made, with the book as its only value (Section 2.1). No mockup, drawing, or design text for the wiki form stands in the record (Sections 2.5, 3.4). Era 8 opens in 2009 and Era 7 spans 2000 to 2008, so the 2001 boundary falls inside an era, not at an era edge — the record does not state whether the form turns mid-era on the date or with an era.

### Choice 5 — A Way In Besides the Links

Whether the encyclopedia gains a surface of its own — a contents or index page, browse by subject or era, search — by which a player opens the book directly, or whether the links remain the only way in, as built.

*Evidence:* the article page is reached only through a summary card, and the credits page only through an article page (Sections 2.1, 2.5). Decision 64(b) rules the links as the entry route and names no browse surface. The credits page ruling (Dec 11, 2026) presumes the book has navigation of its own — the credits stand in "the encyclopedia own navigation" in the article page footer. No mockup of a contents surface stands in the log.

### Choice 6 — Where the Links Stand

Which screens carry dotted concept links when the line completes: the company and venture screens as built, the company and data screens of the roadmap statement, or every screen whose labels carry concepts — the trading floor, the portfolio, the news deck, the New Issues Desk, the Supply Catalog, the options desk — each under the Decisions 65 to 69 test.

*Evidence:* the build carries links on two surfaces (Section 2.2); the roadmap statement names the company and data screens (Section 4); Decision 64(b) states the rule at its widest — wherever a covered concept word or data-point label appears in the app. The Supply Catalog (0.14.x) and the New Issues Desk (0.15.x) both shipped dense with concept terms after the seed was written, and neither carries a dotted link.

### Choice 7 — The Lesson Entries: Form, Seating, and Gating

In what form the lessons-only subjects enter the book — as entries among the concept entries, as a lesson shelf of their own, or as entries keyed to the instruments they teach — from which seats they are reached (the deck and rosters that carry them, their subjects company and rival pages, or the book alone), and how the no-look-ahead rule gates them: a lesson about the 2008 instruments read in 1930 would break the rule the whole game keeps.

*Evidence:* Decisions 157, 186, and 187 and their era companions seat the lessons in the encyclopedia in terms, beside the deck and the rosters (Section 1.4). No lesson text exists (Section 3.4). The built entry carries no date keying of any kind (Section 2.5), and the built header discipline — teaching text true in every era — cannot hold for a lesson whose subject has a date: the record states no rule for when a lesson entry first stands in the book.

### Choice 8 — Whether the Entries Themselves Are Dated

Whether an entry text is one timeless text, true at every date it can be read (the built discipline), or whether entries are keyed to the in-game date — an entry that grows, corrects, or extends as the century teaches more — and what the second form would do to entries about subjects whose own history is still running at the reading date.

*Evidence:* the built header states the timeless form as the seed discipline (Section 2.1). Decision 64(c) requires era-appropriate presentation, and Decision 56 binds citations never to break the no-look-ahead rule. An entry on options written whole would describe listed options to a reader of 1930, forty-three years before the CBOE; the record carries no ruling on entry dating, and the seed ten were chosen so the question does not arise for any of them.

### Choice 9 — Citations Inside the Entries

What sources standard an entry carries in this line: a source list on every entry, in the Decision 63 format, as Employees carries — or citations only where an entry makes a checkable historical claim — and how the standard is enforced as the set grows, given the credits page generates its first group from whatever the entries carry.

*Evidence:* Decision 64(c) binds entries to citations under Decisions 55, 56, and 63 for the claims an entry makes. One of ten seed entries carries sources (Section 2.1). The credits page first group stands ready to aggregate a full set the day the entries carry them (Section 2.3).

### Choice 10 — The First Layer Extent

How far the two-layer rule first layer is built out in this line: left as it stands (carried in places, unaudited), or audited screen by screen against the rule and completed — the sentence or two of in-the-moment help standing on every screen the rule names, brief where the link carries the depth, with no text duplicated between the layers.

*Evidence:* the rule stands "for all screens" (Section 1.2). The layer stands built in places — the options desk and trading floor in the ruled form, the assistant help topic, the room labels, the settings notes — with no audit of the whole surface set in the record (Section 2.4). The encyclopedia build of this line completes the second layer; whether it also carries the first layer audit is a scope question the record does not answer.

### Choice 11 — The Order of the Work

Whether the line builds its machinery and forms first (the wiki form, the entry record, the browse surface) against the seed content, with the entry-writing program following; or writes content first against the standing mechanism; or proceeds era by era in step with the packs, as the era lines before it were built — and in any case, what "the full entry set for the whole century" requires before the line can close.

*Evidence:* the roadmap statement puts the mechanism, the full entry set, and both forms in this one line (Section 4). The era lines 0.6.x through 0.13.x stand app-side complete and close era by era as packs land; the Tech Tree and IPO lines built machinery whole-century against the standing format, with researched content following (Decisions 188 to 240). The verified packs stand at Era 1 complete and Era 2 opening; the Invented Century packs exercise the whole century today and carry no encyclopedia content (Section 3.2).

---

## 6. The Study in One Paragraph

The encyclopedia is the oldest ruled surface in the game that still has a line of its own: Decisions 64 to 69 fixed its form, its link test, and its card anatomy at the founding, the two-layer help rule made it the depth layer of every screen, and the mechanism stands built to those rulings — dotted links, summary cards, an article page, a generated credits page — carrying a seed of ten summaries and one full article. Everything the line must add stands in three piles: a second form (the GameWiki, undesigned and unbuilt in every part), a way in and a wider seating (no contents surface, links on two screens of the many the rulings name), and the content itself (no lesson text for any of the subjects the era rulings seated in the book, no sources on nine of ten seeds, no researched term population). The walk therefore designs a completion, not a creation: the rules are settled, the seed mechanism works, and the open questions are the population, the forms, the gating, and the order in which a century of entries gets written. Eleven choices stand numbered above for that walk.
