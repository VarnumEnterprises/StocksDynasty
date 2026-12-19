// Stocks Dynasty — the technology pass (0.4.x; Decision 107).
//
// The office's machinery changes with the era, and the
// changes are dated, priced where the record prices them,
// and honest where it does not (the study:
// TECHNOLOGY-PASS-DESIGN-2026-12-11-v1.md; the prices:
// TECHNOLOGY-FIXTURE-PRICES-2026-12-11-v1.md). Six states
// stand on Decisions 10, 26, and 95:
//
//   State 0 — the founding room, as built: the glass-dome
//     ticker at about 285 characters a minute, the hand-kept
//     quotations board, one telephone line.
//   State 1 — the Trans-Lux projection screen, from 1927: a
//     lease at the documented rate, presentation only. The
//     screen streams the tape's prints; the board keeps the
//     standings. Real houses kept both, and so does the game.
//   State 2 — the Teleregister automatic board, from 1929:
//     HELD OUT. No rental figure was found in any source
//     searched, so the board waits in the fixture register
//     until a documented rental surfaces (the Teleregister
//     wait, ruled Dec 11, 2026). The hand-kept board carries
//     the whole era.
//   State 3 — the tape runs late, October 1929: an event
//     state, no new machine. On the documented days the tape
//     fell hours behind, and the only prices a house could
//     act on were the ones the tape had printed. The lag
//     BINDS (ruled Dec 11, 2026, the most historically
//     accurate of the options): the floor, the client desk,
//     and the room's board all read the printed tape on
//     those days, and orders fill at its prices.
//   State 4 — the black box, from 1930: Western Union's
//     high-speed machine at 500 characters a minute, taken
//     as a conversion of the ticker service; its lease steps
//     up 5 dollars. The lag retires with it: the box keeps
//     pace, and no later day in the era outruns the tape.
//   State 5 — the radio in the room, from 1931: a console
//     set, bought once at its documented list price. The
//     staff board rises to stand fully visible above it (the
//     staff-board placement rule, ruled Dec 12, 2026).
//   State 6 — the regulated room, 1934 to 1936: no new
//     machine. What changes is paper and practice — the
//     Securities Exchange Act's news and flashes, margin
//     terms under the standing schedule, the tray's
//     memoranda turning toward the telephone form — carried
//     by the game's standing date-keyed machinery, not by a
//     fixture.
//
// The television fixture (Decision 138, Dec 16, 2026)
// stands outside the six states, on the radio's pattern
// carried one era on: a console set bought once from
// January 1, 1950 at its documented price, standing in
// the room from its purchase onward, its face following
// the era as dressing and its screen taking the market
// in its hours from November 14, 1966. The research of
// record is TELEVISION-FIXTURE-RESEARCH-2026-12-16-v1.
//
// The radio and desk amendment (Dec 18, 2026) stands
// outside the six states on the television's pattern: the
// one radio purchase of State 5 stands in the room from
// 1931 onward, and its FORM follows the era as dressing —
// the wooden console through the 1940s, its working life;
// the tabletop set of the fifties on its stand in Era 3's
// room; and in the new building's first three eras the set
// on the head desk, the desk itself standing larger, in
// each era's own form — the sixties tabletop set, the
// seventies desktop set, the eighties desktop unit — the
// two-thousands desktop set on its stand in Era 7's room,
// and the modern set on its table in Era 8's. The verdicts
// stand at Mockup 35 v6, Mockup 37 v9, Mockup 39 v5,
// Mockup 41 v5, Mockup 43 v6, and Mockup 45 v6, each
// approved; the form keys stand below with the room's
// other date keys, and the room reads them in
// lib/founding.dart.
//
// This file holds the pass's working rules: which machines
// stand for a household, the tape-lag table and the printed
// tape's date, the quotations board's law, and the desk
// drawers' eggs. The fixtures themselves, their prices, and
// their settlement stand in lib/house_state.dart and
// lib/house.dart.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'house_state.dart';

/// Whether the Trans-Lux screen stands in the firm's room:
/// the firm holds its lease (State 1).
bool transLuxStanding(HouseState? house) =>
    house?.ownsFixture('trans-lux') ?? false;

/// Whether the black box stands on the firm's ticker
/// service: the service's standing form (State 4).
bool blackBoxStanding(HouseState? house) =>
    house?.tickerForm == TickerForm.blackBox;

/// Whether the radio console stands in the firm's room:
/// the firm holds the set (State 5).
bool radioStanding(HouseState? house) =>
    house?.ownsFixture('radio-console') ?? false;

/// Whether the television console stands in the firm's
/// room: the firm holds the set (Decision 138). The set
/// takes the radio's seat one medium on — a one-time
/// purchase from January 1, 1950, standing in the room
/// from its purchase onward in every later era, its face
/// following the era as dressing. The radio stands
/// undisplaced beside it; a room may carry both.
bool televisionStanding(HouseState? house) =>
    house?.ownsFixture('television-console') ?? false;

/// The first morning of the television's color face: the
/// fall of 1965, when the networks' prime time turned
/// majority-color and color sets sold in large numbers
/// (the television research, Section 3.1). The turn is
/// dressing under the one purchase — no second fixture is
/// priced for it, because none happened.
const GameDate kTelevisionColorFrom = GameDate(year: 1965, month: 9, day: 1);

/// The first morning the television carries the market in
/// its hours: November 14, 1966, when KWHY-TV in Los
/// Angeles opened its eight-hour stock market program,
/// the New York open to the Pacific close, its ticker
/// fifteen minutes delayed (the television research,
/// Section 3.3; Decision 138). Before this morning the set
/// carries the era's ordinary fare; from it, its screen
/// may carry market programming in market hours, as
/// dressing — the fixture's character changes at no
/// second purchase.
const GameDate kTelevisionMarketProgrammingFrom = GameDate(
  year: 1966,
  month: 11,
  day: 14,
);

/// Whether the market stands on the television's screen
/// on [date]: from the morning of November 14, 1966.
bool televisionMarketProgrammingStanding(GameDate date) =>
    date.compareTo(kTelevisionMarketProgrammingFrom) >= 0;

/// The first morning of the television's flat face as the
/// ordinary wall form: January 1, 2005, inside the road
/// the Era 7 fixture research documents — a flat set on a
/// wall stands as an early adopter's wall from 2003 and
/// as the ordinary form from 2005 into 2006 (Decision
/// 151). The keying morning inside that window is a build
/// choice, named here; the turn is dressing under the one
/// purchase, exactly as the color turn stands — no second
/// fixture is priced for it, because none happened.
const GameDate kTelevisionFlatFrom = GameDate(year: 2005, month: 1, day: 1);

/// Whether the television stands in its flat face on
/// [date]: from January 1, 2005.
bool televisionFlatStanding(GameDate date) =>
    date.compareTo(kTelevisionFlatFrom) >= 0;

/// The first morning of the regulated room (State 6): the
/// Securities Exchange Act's year. The room gains no machine
/// in this state; the date names it for the record and for
/// the surfaces that state the room's standing.
const GameDate kRegulatedRoomFrom = GameDate(year: 1934, month: 6, day: 6);

/// The first morning of the room's forties dress: the
/// palette turn of January 1, 1940. The adopted palette
/// table keys its sets to the year, not to the era line —
/// the thirties set runs through 1939 and the forties set
/// from 1940 — so Era 2 opens in the room as it stands, and
/// the room's colors turn three years in, on the same date
/// key everything else in the game uses (the Era 2 design
/// groundwork, Section 4; Mockup 33 draws the room past the
/// turn). There is no separate era-palette switch to carry:
/// the date is the switch.
const GameDate kFortiesDressFrom = GameDate(year: 1940, month: 1, day: 1);

/// Whether the room stands in its forties dress on [date]:
/// the lighter warm ivory, the brown-black ink, and the war
/// decade's olive and deep red where accent color stands in
/// the room — navy and brass constant, as they stand in
/// every era. The room's dress itself stands in
/// lib/founding.dart (the room's own tones); this is its key.
bool fortiesDressStanding(GameDate date) =>
    date.compareTo(kFortiesDressFrom) >= 0;

/// The first morning of the room's fifties dress: the
/// palette turn of January 1, 1950, the Era 3 groundwork's
/// first turn — Era 3 opens in the new set on its first
/// morning (the groundwork, Section 4). The set: paper
/// #F6EFE3, ink #2B2B2B, teal #1E7A78, and coral #E07856,
/// navy and brass constant.
const GameDate kFiftiesDressFrom = GameDate(year: 1950, month: 1, day: 1);

/// The first morning of the room's sixties dress: the
/// palette turn of January 1, 1960, the Era 3 groundwork's
/// second turn, mid-era — the set changes under the same
/// era, as the forties turn changed under Era 2. The set:
/// paper #F4EFE6, ink #26221F, orange #D96C27, and olive
/// green #6B7F3E, navy and brass constant.
const GameDate kSixtiesDressFrom = GameDate(year: 1960, month: 1, day: 1);

/// Whether the room stands in its fifties dress on [date]:
/// from the turn of 1950 until the turn of 1960.
bool fiftiesDressStanding(GameDate date) =>
    date.compareTo(kFiftiesDressFrom) >= 0 &&
    date.compareTo(kSixtiesDressFrom) < 0;

/// The first morning of the room's seventies dress: the
/// palette turn of January 1, 1970, the Era 4 groundwork's
/// turn, mid-era — the palettes follow the decade and the
/// era does not, so Era 4 opens in the sixties set it
/// shares with Era 3's close and turns seven years in.
/// The set: paper #EFE6D0, ink #33291F, burnt orange
/// #B4551F, and ochre #7A5A30, navy and brass constant;
/// the word red is the set's burnt orange deepened,
/// #8A3E12 (Mockup 38's drawing judgment, carried in
/// lib/founding.dart's dress).
const GameDate kSeventiesDressFrom = GameDate(year: 1970, month: 1, day: 1);

/// Whether the room stands in its sixties dress on [date]:
/// from the turn of 1960 until the turn of 1970.
bool sixtiesDressStanding(GameDate date) =>
    date.compareTo(kSixtiesDressFrom) >= 0 &&
    date.compareTo(kSeventiesDressFrom) < 0;

/// Whether the room stands in its seventies dress on
/// [date]: from the turn of 1970 until the turn of 1980.
bool seventiesDressStanding(GameDate date) =>
    date.compareTo(kSeventiesDressFrom) >= 0 &&
    date.compareTo(kEightiesDressFrom) < 0;

/// The first morning of the room's eighties dress: the
/// palette turn of January 1, 1980, mid-era in Era 5 on
/// the standing pattern — the palettes follow the decade
/// and the era does not, so Era 5 opens in the seventies
/// set it shares with Era 4's close and turns five years
/// in. The set: paper #F2F0EB, ink #1E1E24, royal blue
/// #2B50C8, and magenta #C23B7E, navy and brass constant;
/// the word-carrying royal blue deepens to #1E3A96
/// (Mockup 40's drawing judgment, carried in
/// lib/founding.dart's dress).
const GameDate kEightiesDressFrom = GameDate(year: 1980, month: 1, day: 1);

/// Whether the room stands in its eighties dress on
/// [date]: from the turn of 1980 until the turn of 1990.
bool eightiesDressStanding(GameDate date) =>
    date.compareTo(kEightiesDressFrom) >= 0 &&
    date.compareTo(kNinetiesDressFrom) < 0;

/// The first morning of the room's nineties dress: the
/// palette turn of January 1, 1990, Era 6's single turn,
/// mid-era on the standing pattern — Era 6 opens in the
/// eighties set it shares with Era 5's close and turns
/// two years in. The set: paper #F5F5F2, ink #232323,
/// teal #0E6E6E, and purple #7A4FA3, navy and brass
/// constant; the word-carrying teal deepens to #0A5A5A
/// (Mockup 42's drawing judgment, carried in
/// lib/founding.dart's dress).
const GameDate kNinetiesDressFrom = GameDate(year: 1990, month: 1, day: 1);

/// Whether the room stands in its nineties dress on
/// [date]: from the turn of 1990 until the turn of 2000.
bool ninetiesDressStanding(GameDate date) =>
    date.compareTo(kNinetiesDressFrom) >= 0 &&
    date.compareTo(kTwoThousandsDressFrom) < 0;

/// The first morning of the room's two-thousands dress:
/// January 1, 2000, Era 7's opening — the era opens in
/// its own dress on its first morning, the groundwork's
/// single palette set for the era entire (Decision 150).
/// The set: paper #FAFAF8, ink #1F2430, blue #2F5FB3,
/// and green #3E9B4F, navy and brass constant. The set's
/// blue carries words on its paper at 5.7 to 1 by
/// computation, so no deepened word-blue stands in this
/// set's family (Mockup 44's record); the green carries
/// dress only.
const GameDate kTwoThousandsDressFrom = GameDate(year: 2000, month: 1, day: 1);

/// Whether the room stands in its two-thousands dress on
/// [date]: from the turn of 2000 until the turn of 2010.
bool twoThousandsDressStanding(GameDate date) =>
    date.compareTo(kTwoThousandsDressFrom) >= 0 &&
    date.compareTo(kTwentyTensDressFrom) < 0;

/// The first morning of the room's twenty-tens dress:
/// the palette turn of January 1, 2010, Era 8's single
/// turn, mid-era on the standing pattern — Era 8 opens
/// in the two-thousands set it shares with Era 7's close
/// and turns a year in (Decision 160; Mockup 45). The
/// set: paper #FFFFFF, ink #16181D, blue #2F6BFF, and
/// slate #64748B, navy and brass constant — the 2010-26
/// set, the game's last palette turn, standing through
/// Era 9's close at 2026. The set's blue stands at 4.50
/// to 1 on its paper by computation — at the floor
/// itself and a hair under it unrounded — so the
/// word-carrying blue deepens in this set's family, on
/// the eighties and nineties pattern: #2456E6, at 5.9
/// to 1, carried in lib/founding.dart's dress as a
/// build judgment of this build, the set's brighter
/// blue carrying the field and the fills. The slate
/// carries dress only.
const GameDate kTwentyTensDressFrom = GameDate(year: 2010, month: 1, day: 1);

/// Whether the room stands in its twenty-tens dress on
/// [date]: from the turn of 2010 on.
bool twentyTensDressStanding(GameDate date) =>
    date.compareTo(kTwentyTensDressFrom) >= 0;

/// The first morning of the room's Era 6 form: January 1,
/// 1988, Era 6's opening (Mockup 41 v2, approved). The
/// inherited building and Era 4's geometry stand as they
/// stood; what the form changes is the great wall's
/// furniture — the television rises to its wall bracket
/// high on the wall's left span, and the black box, its
/// working life long past, stands at rest on the memorial
/// shelf beneath it, its slot empty and no tape in the
/// room. The radio stands undisplaced. The form is
/// date-keyed on the dress turns' pattern: the date is
/// the switch.
const GameDate kEra6RoomFormFrom = GameDate(year: 1988, month: 1, day: 1);

/// Whether the room stands in its Era 6 form on [date]:
/// from Era 6's opening morning on.
bool era6RoomFormStanding(GameDate date) =>
    date.compareTo(kEra6RoomFormFrom) >= 0;

/// The desk workstation fixtures' ids, in their stepping
/// order (Decision 141): the first screen, and the second,
/// third, and fourth standing behind it, to the documented
/// four-screen ceiling of the era's desk practice.
const List<String> kWorkstationFixtureIDs = <String>[
  'desk-workstation',
  'desk-workstation-second',
  'desk-workstation-third',
  'desk-workstation-fourth',
];

/// How many desk workstations stand in the firm's room:
/// the count of the workstation fixtures the firm holds.
/// The first stands on the head desk's row as Mockup 41 v2
/// draws it; each further screen steps in beside it.
int workstationCount(HouseState? house) {
  if (house == null) {
    return 0;
  }
  int count = 0;
  for (final String id in kWorkstationFixtureIDs) {
    if (house.ownsFixture(id)) {
      count++;
    }
  }
  return count;
}

/// Whether a desk workstation stands in the firm's room:
/// the firm holds the first screen (Decision 141).
bool workstationStanding(HouseState? house) => workstationCount(house) > 0;

/// The first morning in the new building: January 1,
/// 1963, Era 4's opening (Decisions 120 and 121). The
/// firm moves twice in the century — at Era 4 and at
/// Era 7 — and this is the first move: the larger layout
/// of Mockup 37 v4 stands for dates from this morning,
/// and Eras 5 and 6 keep the building on the same walls.
/// Eras 1 to 3 keep the old building's layout exactly as
/// built. The room switch is date-keyed, on the pattern
/// of the dress turns above: the date is the switch, and
/// the layout the room builds reads it in
/// lib/founding.dart.
const GameDate kNewBuildingFrom = GameDate(year: 1963, month: 1, day: 1);

/// Whether the room stands in the new building on [date]:
/// from the move of January 1, 1963 on.
bool newBuildingStanding(GameDate date) =>
    date.compareTo(kNewBuildingFrom) >= 0;

/// The first morning in the Era 7 building: January 1,
/// 2000, Era 7's opening (Decisions 120 and 150). The
/// firm's second move: the larger building of Mockup 43,
/// the standard layout translated into the new shell —
/// the bright high-rise floor, the taller ceiling, the
/// tall window band along the right wall. Eras 8 and 9
/// keep this building on the same walls. The room switch
/// is date-keyed on the standing pattern: the date is the
/// switch, and the layout the room builds reads it in
/// lib/founding.dart.
const GameDate kEra7BuildingFrom = GameDate(year: 2000, month: 1, day: 1);

/// Whether the room stands in the Era 7 building on
/// [date]: from the move of January 1, 2000 on.
bool era7BuildingStanding(GameDate date) =>
    date.compareTo(kEra7BuildingFrom) >= 0;

/// The first morning of the room's Era 8 form: January 1,
/// 2009, Era 8's opening (Decision 160; Mockup 45 v6).
/// The building and the layout stand unmoved; what the
/// form changes is the room's faces, redressed for the
/// era: the wide screen stands as a flat electronic
/// display panel carrying a modern display board's face
/// — many lines of names in decimals at a display
/// board's density, in place of the projection
/// cabinet's two streaming lines — and the radio stands
/// in its modern desktop form on a side table beneath
/// the staff board, in place of the 1931 console, whose
/// working life ran through the 1940s. The personal
/// glass stands on the desks as dressing from the same
/// morning (Decision 161). The form is date-keyed on
/// the dress turns' pattern: the date is the switch.
/// The drawing stands at October 2012, after every
/// turn; the build keys the era's faces at the era's
/// opening entire, a build choice named here.
const GameDate kEra8RoomFormFrom = GameDate(year: 2009, month: 1, day: 1);

/// Whether the room stands in its Era 8 form on [date]:
/// from Era 8's opening morning on.
bool era8RoomFormStanding(GameDate date) =>
    date.compareTo(kEra8RoomFormFrom) >= 0;

/// The first morning of the room's Era 9 form: January 1,
/// 2020, Era 9's opening (Mockup 47, approved). The
/// building and the layout stand as Era 8 left them; what
/// the form changes is the panels' measure — the desk
/// screens one size past Era 8's, the 27-inch panel at
/// 2560 by 1440 standing as the era's ordinary desk
/// screen (ERA9-FIXTURE-PRICES-2026-12-18-v1, Section
/// 1.1) — a date-keyed redressing on the same pattern.
const GameDate kEra9RoomFormFrom = GameDate(year: 2020, month: 1, day: 1);

/// Whether the room stands in its Era 9 form on [date]:
/// from Era 9's opening morning on.
bool era9RoomFormStanding(GameDate date) =>
    date.compareTo(kEra9RoomFormFrom) >= 0;

/// The reading machine's fixture id in the catalog
/// (Decision 176): the Microsoft 365 Copilot form, at 30
/// dollars per user per month from November 1, 2023.
const String kReadingMachineFixtureID = 'reading-machine';

/// Whether the reading machine stands in the firm's
/// room: the firm holds its service (Decision 176). Its
/// presence stands on the head desk from the morning the
/// service is taken, on the fixture pattern.
bool readingMachineStanding(HouseState? house) =>
    house?.ownsFixture(kReadingMachineFixtureID) ?? false;

/// The emptied office's first morning: March 23, 2020,
/// the morning the Exchange's floor closed (announced
/// March 18, 2020) and the trade's desks emptied with it
/// (Decision 177; ERA9-FIXTURE-PRICES-2026-12-18-v1,
/// Section 6). The redressing stands on the stage
/// convention of the room's drawings: the head desk and
/// the assistant stand entire, and the brokers' desks
/// carry the emptying.
const GameDate kOfficeEmptiedFrom = GameDate(year: 2020, month: 3, day: 23);

/// The emptied office's partial reopening: May 26, 2020,
/// the floor's limited reopening (its second phase
/// following on June 17, 2020), from which one broker's
/// desk stands occupied again and the other stands
/// empty, on the record of reduced headcount standing
/// from that morning to the century's close.
const GameDate kOfficeReopeningFrom = GameDate(year: 2020, month: 5, day: 26);

/// No full-return morning stands in the keying (Decision
/// 177, as Bug Sweep M-7 settled it, Dec 19, 2026): the
/// great houses' return season of June 2021 stands in the
/// record — Goldman Sachs's five-day standing from June
/// 2021 at their head — but the room is never restored
/// whole inside the span, the finance-and-insurance
/// work-from-home share standing near two-fifths of paid
/// days through the era's close on the SWAA record, and
/// the hybrid standings of the later years (three days at
/// Schwab's form, five at JPMorgan's by early 2025)
/// nowhere restore the second desk entire. The reduced
/// standing therefore runs from the partial reopening to
/// the century's close: one desk occupied, the other
/// bare, and the room stands thinner at the close, as
/// the ruling states it.

/// Whether the room stands emptied on [date]: both
/// brokers' desks bare, from the floor's closing to the
/// partial reopening.
bool officeEmptiedStanding(GameDate date) =>
    date.compareTo(kOfficeEmptiedFrom) >= 0 &&
    date.compareTo(kOfficeReopeningFrom) < 0;

/// Whether the room stands at its reduced standing on
/// [date]: one broker's desk occupied, the other bare,
/// from the partial reopening to the century's close —
/// the room is never restored whole inside the span
/// (Decision 177).
bool officeReducedStanding(GameDate date) =>
    date.compareTo(kOfficeReopeningFrom) >= 0;

/// The first morning the tablet stands on the desk as
/// dressing: April 3, 2010, the morning the first
/// tablet of the era's form went on sale at $499
/// (announced January 27, 2010; ERA8-FIXTURE-PRICES-
/// 2026-12-17-v1, Section 3; Decision 161). Dressing
/// only: no catalog entry, no price — the glass is the
/// property of the person at the desk.
const GameDate kTabletDressingFrom = GameDate(year: 2010, month: 4, day: 3);

/// Whether the tablet stands on the desk on [date]:
/// from April 3, 2010.
bool tabletDressingStanding(GameDate date) =>
    date.compareTo(kTabletDressingFrom) >= 0;

/// The first morning of the radio's tabletop form:
/// January 1, 1950, Era 3's opening (the radio and desk
/// amendment, Dec 18, 2026; Mockup 35 v6, approved). The
/// 1931 console's working life runs through the 1940s —
/// the rooms of Eras 1 and 2 keep it entire — and from
/// this morning the room's set is the era's tabletop form:
/// a rounded plastic tabletop set of the fifties on its
/// low wooden stand, in the console's seat beneath the
/// staff board. The turn is dressing under the one
/// purchase of State 5, exactly as the television's face
/// turns stand — no second fixture is priced for it,
/// because none happened.
const GameDate kRadioTabletopFrom = GameDate(year: 1950, month: 1, day: 1);

/// Whether the radio stands in a tabletop form on
/// [date]: from January 1, 1950 — the console stands
/// before it, in the rooms of the thirties and forties.
bool radioTabletopStanding(GameDate date) =>
    date.compareTo(kRadioTabletopFrom) >= 0;

/// The first morning of the radio's seventies desktop
/// form: January 1, 1975, Era 5's opening (Mockup 39 v5,
/// approved). In the new building the set stands on the
/// larger head desk from the move of 1963 — the sixties
/// tabletop set until this morning, the seventies desktop
/// set from it, and the eighties desktop unit from Era
/// 6's opening (kEra6RoomFormFrom) — each era's form on
/// the desk's left section, the floor seat beneath the
/// staff board standing empty in those years.
const GameDate kRadioSeventiesFrom = GameDate(year: 1975, month: 1, day: 1);

/// Whether the head desk stands in its larger form on
/// [date]: the new building's first three eras, 1963 to
/// 1999 (Mockup 37 v9, Mockup 39 v5, and Mockup 41 v5,
/// each approved Dec 18, 2026). The desk grows at the
/// move — its left end carried left, its left pedestal
/// under the new left end, its kneehole widened — and the
/// radio stands on the new left section as its only
/// object. Era 7's building takes the standard layout's
/// desk again, as Decision 150 seats it, and the old
/// building's desk never grows.
bool largerDeskStanding(GameDate date) =>
    newBuildingStanding(date) && !era7BuildingStanding(date);

// ------------------------------------------------------------------
// Regulation T: the margin schedule's in-era series
// ------------------------------------------------------------------

/// One reset of the Federal Reserve's initial margin
/// requirement under Regulation T: the morning it took
/// effect, and the percent of a purchase's price a buyer had
/// to put up in cash. The series stands as corrected in the
/// Era 2 design groundwork (v3): the Board's resets of the
/// regulated era, each announced to the trade in the news
/// deck on its own morning (Decision 42's announcements).
class RegulationTReset {
  const RegulationTReset({required this.from, required this.percent});

  /// The morning the reset took effect.
  final GameDate from;

  /// The initial margin requirement, in percent.
  final int percent;
}

/// The Regulation T series the record carries: the reset of
/// November 1, 1937 (40 percent, short sales 50) and the
/// wartime and postwar turns — 50 in February 1945, 75 that
/// July, 100 in January 1946, 75 in February 1947, and 50 at
/// the end of March 1949. No margin trading stands in the
/// game yet — margin arrives with its own later build — so
/// the series stands here as the era's date-keyed record,
/// the table the deck's announcements state and the margin
/// build will read; no mechanic is invented for it.
const List<RegulationTReset> kRegulationTSeries = <RegulationTReset>[
  RegulationTReset(from: GameDate(year: 1937, month: 11, day: 1), percent: 40),
  RegulationTReset(from: GameDate(year: 1945, month: 2, day: 5), percent: 50),
  RegulationTReset(from: GameDate(year: 1945, month: 7, day: 5), percent: 75),
  RegulationTReset(from: GameDate(year: 1946, month: 1, day: 21), percent: 100),
  RegulationTReset(from: GameDate(year: 1947, month: 2, day: 1), percent: 75),
  RegulationTReset(from: GameDate(year: 1949, month: 3, day: 31), percent: 50),
  // Era 3's nine resets (the Era 3 transition build, Dec
  // 14, 2026): the Board of Governors' margin table as the
  // Era 3 research carries it, verbatim — 75 in January
  // 1951 (the Board's table gives January 17; a secondary
  // digest's January 16 is the announcement day), 50 in
  // February 1953, 60 and 70 in 1955, 50, 70, and 90 in
  // 1958, 70 in July 1960, and 50 in July 1962. Each reset
  // applies to purchases and short sales alike, and each
  // stands announced in Era 3's deck on its own morning.
  RegulationTReset(from: GameDate(year: 1951, month: 1, day: 17), percent: 75),
  RegulationTReset(from: GameDate(year: 1953, month: 2, day: 20), percent: 50),
  RegulationTReset(from: GameDate(year: 1955, month: 1, day: 4), percent: 60),
  RegulationTReset(from: GameDate(year: 1955, month: 4, day: 23), percent: 70),
  RegulationTReset(from: GameDate(year: 1958, month: 1, day: 16), percent: 50),
  RegulationTReset(from: GameDate(year: 1958, month: 8, day: 5), percent: 70),
  RegulationTReset(from: GameDate(year: 1958, month: 10, day: 16), percent: 90),
  RegulationTReset(from: GameDate(year: 1960, month: 7, day: 28), percent: 70),
  RegulationTReset(from: GameDate(year: 1962, month: 7, day: 10), percent: 50),
];

/// The initial margin requirement standing on a morning, in
/// percent — or null before the first reset the record
/// carries (November 1, 1937), the earlier schedule standing
/// in the sources this pass read at no single figure the
/// build will state as one.
int? regulationTInitialMarginPercent(GameDate date) {
  int? standing;
  for (final RegulationTReset reset in kRegulationTSeries) {
    if (date.compareTo(reset.from) >= 0) {
      standing = reset.percent;
    }
  }
  return standing;
}

// ------------------------------------------------------------------
// State 3: the tape runs late
// ------------------------------------------------------------------

/// One documented late-tape day of October 1929: the day,
/// and the tape's standing in the era's own figures, as the
/// study carries it (the Times and the Journal, cross-read).
/// The lag figures are the day's record; the binding below
/// is the game's working of it.
class TapeLagDay {
  const TapeLagDay({required this.date, required this.lagStatement});

  /// The day the tape ran late.
  final GameDate date;

  /// The day's lag, in the era's figures, as the floor's
  /// notice states it.
  final String lagStatement;
}

/// The documented late-tape days. October 21 the tape
/// finished at 4:40 in the afternoon, an hour and forty
/// minutes after the close, on 4.2 million shares; October
/// 24 it finished after 7 in the evening, about four hours
/// late on 12.4 million; October 28 it stood 167 minutes
/// behind at the close on 13 million; October 29, 152
/// minutes behind on the era's heaviest day, 16.4 million.
/// The quieter lag days between them are not carried: the
/// record names these four, and the game binds where the
/// record speaks.
const List<TapeLagDay> kTapeLagDays = <TapeLagDay>[
  TapeLagDay(
    date: GameDate(year: 1929, month: 10, day: 21),
    lagStatement:
        'The tape finished at twenty minutes to five, an hour '
        'and forty minutes after the close, on four million '
        'shares.',
  ),
  TapeLagDay(
    date: GameDate(year: 1929, month: 10, day: 24),
    lagStatement:
        'The tape finished after seven in the evening, about '
        'four hours behind the trading, on twelve million '
        'shares.',
  ),
  TapeLagDay(
    date: GameDate(year: 1929, month: 10, day: 28),
    lagStatement:
        'The tape stood one hundred sixty-seven minutes '
        'behind the trading at the close, on thirteen million '
        'shares.',
  ),
  TapeLagDay(
    date: GameDate(year: 1929, month: 10, day: 29),
    lagStatement:
        'The tape stood one hundred fifty-two minutes behind '
        'the trading on the heaviest day the Exchange had '
        'known, sixteen million shares.',
  ),
];

/// The late-tape day standing on the engine's morning, or
/// null where the tape keeps pace. The lag binds where ALL
/// of these stand: the morning is one of the documented
/// days; play stands at the daily pace — the event mode the
/// crash week itself raises, or the daily granularity a
/// player has chosen — since at the week's pace the lag is
/// inside the step, exactly as the study's State 0 reasoning
/// carries it; and the black box does not stand, for the
/// box keeps pace and no day after its coming outruns the
/// tape (its coming is 1930, after these days, so the third
/// condition stands as the law's own statement rather than a
/// case that can arise in Era 1).
TapeLagDay? tapeLagOn({
  required GameEngine engine,
  required HouseState? house,
}) {
  if (blackBoxStanding(house)) {
    return null;
  }
  if (engine.clock.granularity != StepGranularity.daily) {
    return null;
  }
  final GameDate today = engine.clock.currentDate;
  for (final TapeLagDay day in kTapeLagDays) {
    if (day.date == today) {
      return day;
    }
  }
  return null;
}

/// The date of the last tape the room could have read: on a
/// late-tape day, the morning before it — the last completed
/// tape, the only prices printed and actable. Null where the
/// tape keeps pace, and every standing reader reads the
/// morning's own prices.
GameDate? tapeAsOf({required GameEngine engine, required HouseState? house}) {
  final TapeLagDay? lag = tapeLagOn(engine: engine, house: house);
  if (lag == null) {
    return null;
  }
  return lag.date.addingDays(-1);
}

/// The price a broker could have known for one company: at
/// the printed tape's date where the lag binds, and at the
/// morning's own date everywhere else. The one reading the
/// floor, the client desk, and the room's board all share,
/// so no surface ever shows a price the tape has not
/// printed on a day it runs late.
PricePoint? tapePriceOf({
  required GameEngine engine,
  required String companyID,
  required HouseState? house,
}) {
  final GameDate asOf =
      tapeAsOf(engine: engine, house: house) ?? engine.clock.currentDate;
  return engine.pack.priceOf(companyID, asOf: asOf);
}

// ------------------------------------------------------------------
// The board law
// ------------------------------------------------------------------

/// One name chalked on the quotations board: the company,
/// its chalk short name, its standing price as the tape has
/// printed it, and whether the firm holds it.
class BoardEntry {
  const BoardEntry({
    required this.companyID,
    required this.chalkName,
    required this.priceText,
    required this.held,
  });

  /// The company chalked.
  final String companyID;

  /// The name as the board boy chalks it: the company's era
  /// abbreviation where the record carries one, its name
  /// where it does not.
  final String chalkName;

  /// The standing price, in the board's own figures — the
  /// eighths the era chalked — or an empty line where no
  /// price stands printed for the name.
  final String priceText;

  /// Whether the firm holds the name: holdings chalk first.
  final bool held;
}

/// The quotations board's entries, under the board law
/// (ruled Dec 12, 2026): the board shows ONLY the firm's own
/// names — its holdings first, in the portfolio's order,
/// then the names it watches, in the order they were marked
/// — to the board's measure (boardMeasure), and no more.
/// The full tradable list stands through the Trading Floor
/// door, where it has always stood; the board is the room's
/// own book, chalked for the room. Prices read the printed
/// tape (tapePriceOf), so the board never chalks a price the
/// tape has not printed.
List<BoardEntry> quotationsBoardEntries({
  required GameEngine engine,
  required HouseState? house,
}) {
  final List<BoardEntry> entries = <BoardEntry>[];
  final Set<String> chalked = <String>{};
  final int measure = house == null
      ? kBoardMeasureStanding
      : boardMeasure(house);

  void chalk(String companyID, {required bool held}) {
    if (entries.length >= measure || chalked.contains(companyID)) {
      return;
    }
    final Company? company = engine.pack.company(companyID);
    if (company == null) {
      return;
    }
    chalked.add(companyID);
    final PricePoint? point = tapePriceOf(
      engine: engine,
      companyID: companyID,
      house: house,
    );
    entries.add(
      BoardEntry(
        companyID: companyID,
        chalkName: company.eraAbbreviation ?? company.name,
        priceText: point?.closeEighths.displayString ?? '',
        held: held,
      ),
    );
  }

  for (final Position position in engine.firmPortfolio.positions.values) {
    if (position.shares > 0) {
      chalk(position.companyID, held: true);
    }
  }
  if (house != null) {
    for (final String companyID in house.watchedCompanyIDs) {
      chalk(companyID, held: false);
    }
  }
  return entries;
}

// ------------------------------------------------------------------
// The desk drawers' eggs
// ------------------------------------------------------------------

/// One desk drawer's egg (ruled Dec 12, 2026): each drawer
/// of the office desk works, and each conceals its own small
/// hidden surprise — a found note, a period trifle, a line
/// of room humor in the era's voice — era-true and modest,
/// listed in the build report for the ruling eye. The eggs
/// are dressing: they move nothing, charge nothing, and are
/// found again as often as the drawer is opened.
class DrawerEgg {
  const DrawerEgg({required this.title, required this.body});

  /// The egg's heading, as the opened drawer states it.
  final String title;

  /// The egg itself: a sentence or two, in era voice.
  final String body;
}

/// The desk's eggs, in the drawers' order: the left bank
/// from the top, then the shallow drawer over the kneehole.
/// The right bank's drawers are the Settings door, as the
/// room's mapping has always carried them, and hold no egg.
const List<DrawerEgg> kDrawerEggs = <DrawerEgg>[
  DrawerEgg(
    title: 'A Ticket Stub',
    body:
        'A stub from the Winter Garden, one seat in the '
        'balcony, kept from the night before the firm opened. '
        'Somebody meant to remember the last evening the '
        'money was all still ahead of them.',
  ),
  DrawerEgg(
    title: 'A Key on a Brass Tag',
    body:
        'A key that fits no lock in the office, on a tag '
        'stamped ROOM 4. There is no Room 4. The key stays '
        'anyway; a firm throws away nothing that might one '
        'day open something.',
  ),
  DrawerEgg(
    title: 'The First Day\'s Tape',
    body:
        'A spool of ticker tape, the firm\'s first day, '
        'kept whole and gone brown at the edges. The prices '
        'on it are nobody\'s fortune now. They were once '
        'everybody\'s.',
  ),
  DrawerEgg(
    title: 'A Note in the Assistant\'s Hand',
    body:
        'Count the tape twice. Sharpen the pencils before '
        'the open, never during. And when the board boy '
        'chalks a price wrong, correct the chalk before you '
        'correct the boy.',
  ),
];
