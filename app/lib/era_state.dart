/// The era record: the state of the Era Report Card and the Era
/// Changeover (the era report card build, the eighth build of
/// the 0.3.x line) — the firm's own account of each era of the
/// century, kept beside the firm save the way the client book,
/// the house record, and the circle record stand beside it.
///
/// The record holds, for the era the firm stands in: the era's
/// opening figures (the firm's cash and holdings value, the
/// book's standings, the circle's regards, the pooled book's
/// snapshot, and the warmth the last era's circle carried in),
/// a pending changeover where the clock has crossed an era
/// boundary unjudged, the closed eras frozen at their turns,
/// and the generations of head brokers who have served the
/// house (Decision 46's wall, kept as data from this build on;
/// the Legacy surface that shows it is later work).
///
/// Every figure on the card is read from real state (the firm
/// record, the client book, the circle, the house record, the
/// bankruptcy record, and the dynasty's Legacy record). The
/// card's scale is Decision 99's: the figures stay primary,
/// and each of the card's five dimensions also carries a
/// descriptive standing word in the firm's era voice — never
/// a letter grade, never color alone. The words are settled
/// per era in the vocabulary below; the thresholds that earn
/// them stand in lib/era.dart, settled there as built
/// (Decision 101, Dec 11, 2026).
///
/// The era spans are the roadmap's (Era 1 runs 1926–1936, and
/// the century runs nine eras to 2026 in this record — the
/// roadmap's table; the brief's "ten eras" counts the founding
/// decade's split the roadmap folded into Era 1, and the
/// roadmap's table governs the machinery).
///
/// Nothing in this file is tuned — the retirement age is
/// Decision 38's rule (65, at an era transition), the era
/// spans are the roadmap's, and the report card vocabulary
/// below is authored copy (Decision 99), settled per era. The
/// thresholds that read the vocabulary stand in lib/era.dart,
/// settled as built by the user's ruling (Decision 101,
/// Dec 11, 2026). The assistant departure reasons below are
/// authored copy in the brief's own examples (Decision 39),
/// one for each era left.
library;

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'client_state.dart';
import 'circle_state.dart';

/// The age at which a head broker retires, at an era
/// transition only (Decision 38).
const int kRetirementAgeYears = 65;

/// One era of the century: its index (one-based), its first
/// and last calendar years, and its name, from the roadmap's
/// table.
class EraSpan {
  const EraSpan({
    required this.index,
    required this.firstYear,
    required this.lastYear,
    required this.name,
  });

  final int index;
  final int firstYear;
  final int lastYear;
  final String name;

  /// The era's years as the card states them: "1926 to 1936".
  String get yearsLabel => '$firstYear to $lastYear';
}

/// The century's eras (the roadmap's table, v16): Era 1 runs
/// 1926–1936 and Era 9 closes the game at 2026.
const List<EraSpan> kEraSpans = <EraSpan>[
  EraSpan(
    index: 1,
    firstYear: 1926,
    lastYear: 1936,
    name: 'The Roaring Twenties, the Crash, and the Depression',
  ),
  EraSpan(
    index: 2,
    firstYear: 1937,
    lastYear: 1949,
    name: 'Recovery, the War Economy, and the Postwar Boom',
  ),
  EraSpan(index: 3, firstYear: 1950, lastYear: 1962, name: 'The Postwar Boom'),
  EraSpan(
    index: 4,
    firstYear: 1963,
    lastYear: 1974,
    name: 'The Go-Go Years and the Oil Shock',
  ),
  EraSpan(
    index: 5,
    firstYear: 1975,
    lastYear: 1987,
    name: 'Discount Brokers and the 1987 Crash',
  ),
  EraSpan(
    index: 6,
    firstYear: 1988,
    lastYear: 1999,
    name: 'The Internet and the Dot-Com Boom',
  ),
  EraSpan(
    index: 7,
    firstYear: 2000,
    lastYear: 2008,
    name: 'The Dot-Com Bust and the Financial Crisis',
  ),
  EraSpan(
    index: 8,
    firstYear: 2009,
    lastYear: 2019,
    name: 'The Long Recovery and the Smartphone Age',
  ),
  EraSpan(
    index: 9,
    firstYear: 2020,
    lastYear: 2026,
    name: 'The Pandemic and the AI Era',
  ),
];

/// The span of the given index, or Era 1 for an index the table
/// does not carry (a record from a later shape of the game
/// reads as the first era rather than failing).
EraSpan eraSpan(int index) {
  for (final EraSpan span in kEraSpans) {
    if (span.index == index) {
      return span;
    }
  }
  return kEraSpans.first;
}

/// The era a calendar year stands in: years before 1926 read
/// as Era 1 and years after 2026 as Era 9, the century's last —
/// the clock never stands outside the table.
EraSpan eraForYear(int year) {
  for (final EraSpan span in kEraSpans) {
    if (year >= span.firstYear && year <= span.lastYear) {
      return span;
    }
  }
  return year < kEraSpans.first.firstYear ? kEraSpans.first : kEraSpans.last;
}

/// Which of a dimension's three standing words a report earns
/// (Decision 99): the strongest, the middling, or the weakest
/// word of the era's set.
enum StandingBand { strong, middle, weak }

/// One dimension's three standing words for the report card
/// (Decision 99), strongest first: the word the card prints
/// beside the dimension's figures.
class StandingWords {
  const StandingWords({
    required this.strong,
    required this.middle,
    required this.weak,
  });

  final String strong;
  final String middle;
  final String weak;

  /// The word standing at [band].
  String operator [](StandingBand band) {
    return switch (band) {
      StandingBand.strong => strong,
      StandingBand.middle => middle,
      StandingBand.weak => weak,
    };
  }
}

/// The report card's standing vocabulary for one era
/// (Decision 99): one [StandingWords] for each of the card's
/// five dimensions, in the firm's voice of that era. The
/// vocabulary is settled per era, the way the newspaper's
/// form is keyed to its date (Decision 91's pattern): each
/// era's card speaks its own decade's words.
class ReportCardVocabulary {
  const ReportCardVocabulary({
    required this.firm,
    required this.clientBook,
    required this.innerCircle,
    required this.house,
    required this.dynasty,
  });

  final StandingWords firm;
  final StandingWords clientBook;
  final StandingWords innerCircle;
  final StandingWords house;
  final StandingWords dynasty;
}

/// Era 1's standing vocabulary (Decision 99), in the period
/// brokerage voice of 1926 to 1936: the firm dimension in the
/// walk's own words, and the other four settled in the same
/// register — plain words a young reader takes at first sight.
const ReportCardVocabulary kEra1ReportCardVocabulary =
    ReportCardVocabulary(
      firm: StandingWords(
        strong: 'Sound',
        middle: 'Strained',
        weak: 'Failing',
      ),
      clientBook: StandingWords(
        strong: 'Strong',
        middle: 'Fair',
        weak: 'Weak',
      ),
      innerCircle: StandingWords(
        strong: 'Close',
        middle: 'Cordial',
        weak: 'Distant',
      ),
      house: StandingWords(
        strong: 'Full Strength',
        middle: 'Short Handed',
        weak: 'Single Handed',
      ),
      dynasty: StandingWords(
        strong: 'Unbroken',
        middle: 'Once Fallen',
        weak: 'Oft Fallen',
      ),
    );

/// Era 2's standing vocabulary (Decision 108), standing
/// whole over Decision 101's thresholds unchanged: the
/// recovery-and-war decade's own words for the same five
/// bands — the firm dimension in the shipping register of
/// the age, the book in the loyalty words of the war years,
/// and the dynasty in the prize-ring words of a decade that
/// learned to get up off the canvas.
const ReportCardVocabulary kEra2ReportCardVocabulary =
    ReportCardVocabulary(
      firm: StandingWords(
        strong: 'Shipshape',
        middle: 'Stretched Thin',
        weak: 'In Trouble',
      ),
      clientBook: StandingWords(
        strong: 'True Blue',
        middle: 'Holding On',
        weak: 'Fading Fast',
      ),
      innerCircle: StandingWords(
        strong: 'Fast Friends',
        middle: 'On Good Terms',
        weak: 'Strangers',
      ),
      house: StandingWords(
        strong: 'Full Crew',
        middle: 'Short Crew',
        weak: 'One Man Band',
      ),
      dynasty: StandingWords(
        strong: 'Still Standing',
        middle: 'Knocked Down Once',
        weak: 'Knocked Down Often',
      ),
    );

/// Era 3's standing vocabulary (Decision 115), standing
/// whole over Decision 101's thresholds unchanged: the
/// fifties' own words for the same five bands — the firm in
/// the launching pad's words, the book in the decade's
/// plainest promise, the circle in the new street's words,
/// the house in the full room's words, and the dynasty in
/// the runner's words. The alternatives the research
/// offered (Flying High, On Friendly Terms, Still Standing)
/// were not taken.
const ReportCardVocabulary kEra3ReportCardVocabulary =
    ReportCardVocabulary(
      firm: StandingWords(
        strong: 'In Orbit',
        middle: 'Holding Altitude',
        weak: 'Grounded',
      ),
      clientBook: StandingWords(
        strong: 'Rock Solid',
        middle: 'Steady',
        weak: 'Shaky',
      ),
      innerCircle: StandingWords(
        strong: 'Close as Kin',
        middle: 'Neighborly',
        weak: 'Cool',
      ),
      house: StandingWords(
        strong: 'Full House',
        middle: 'Short a Hand',
        weak: 'Solo Act',
      ),
      dynasty: StandingWords(
        strong: 'Still Running',
        middle: 'Tripped Once',
        weak: 'Out of the Race',
      ),
    );

/// Era 4's standing vocabulary (Decision 124), standing
/// whole over Decision 101's thresholds unchanged: the
/// go-go years' own words for the same five bands — the
/// firm in the Moon shot's words, the book in the full
/// room's words, the circle in the fast crowd's words,
/// the house in the floor's words, and the dynasty in
/// the prize ring's title words. The alternatives the
/// research offered (Full Throttle, Full Bullpen,
/// Undefeated) were not taken.
const ReportCardVocabulary kEra4ReportCardVocabulary =
    ReportCardVocabulary(
      firm: StandingWords(
        strong: 'Shooting the Moon',
        middle: 'Holding Its Own',
        weak: 'Down to Earth',
      ),
      clientBook: StandingWords(
        strong: 'Standing Room Only',
        middle: 'Steady Crowd',
        weak: 'Thinning Out',
      ),
      innerCircle: StandingWords(
        strong: 'Fast Company',
        middle: 'Good Company',
        weak: 'On the Outside',
      ),
      house: StandingWords(
        strong: 'Full Floor',
        middle: 'Short a Desk',
        weak: 'One Desk Alone',
      ),
      dynasty: StandingWords(
        strong: 'Title Intact',
        middle: 'Beaten Once',
        weak: 'Beaten Often',
      ),
    );

/// Era 5's standing vocabulary (Decision 131), standing
/// whole over Decision 101's thresholds unchanged: the
/// discount years' own words for the same five bands —
/// the firm in the bull's words, the book in the queue's
/// words, the circle in the kept-in-touch words, the
/// house in the full desk's words, and the dynasty in
/// the open door's words. The alternatives the research
/// offered (In the Money, On Speed Dial, The Name
/// Endures) were not taken.
const ReportCardVocabulary kEra5ReportCardVocabulary =
    ReportCardVocabulary(
      firm: StandingWords(
        strong: 'Riding the Bull',
        middle: 'Holding the Line',
        weak: 'Caught by the Bear',
      ),
      clientBook: StandingWords(
        strong: 'Line Around the Block',
        middle: 'A Steady Line',
        weak: 'A Short Line',
      ),
      innerCircle: StandingWords(
        strong: 'Close Counsel',
        middle: 'Kept in Touch',
        weak: 'Lost the Number',
      ),
      house: StandingWords(
        strong: 'Every Desk Full',
        middle: 'One Desk Empty',
        weak: 'One Desk Only',
      ),
      dynasty: StandingWords(
        strong: 'Open for Business',
        middle: 'Closed Once',
        weak: 'Closed More Than Once',
      ),
    );

/// Era 6's standing vocabulary (Decision 140), standing
/// whole over Decision 101's thresholds unchanged: the
/// internet age's own words for the same five bands —
/// the firm in the long rise's words, the book in the
/// hit counter's words, the circle in the address book's
/// words, the house in the lit screen's words, and the
/// dynasty in the door that never closes. The
/// alternatives the research offered (Dot-Com Darling;
/// Bookmarked by Everyone; First in the Rolodex) were
/// not taken.
const ReportCardVocabulary kEra6ReportCardVocabulary =
    ReportCardVocabulary(
      firm: StandingWords(
        strong: 'Surfing the Boom',
        middle: 'Riding the Rise',
        weak: 'Wiped Out',
      ),
      clientBook: StandingWords(
        strong: 'Hits by the Million',
        middle: 'A Steady Stream',
        weak: 'No Hits at All',
      ),
      innerCircle: StandingWords(
        strong: 'On the Buddy List',
        middle: 'In the Address Book',
        weak: 'Off the List',
      ),
      house: StandingWords(
        strong: 'Every Screen Lit',
        middle: 'One Screen Dark',
        weak: 'One Screen Only',
      ),
      dynasty: StandingWords(
        strong: 'Open Around the Clock',
        middle: 'Closed Once',
        weak: 'Closed More Than Once',
      ),
    );

/// Era 7's standing vocabulary (Decision 149), standing
/// whole over Decision 101's thresholds unchanged: the
/// connected age's own words for the same five bands —
/// the firm in the market watcher's words, the book in
/// the sign-in's words, the circle in the contact list's
/// words, the house in the lit desk's words, and the
/// dynasty in the words of a house still standing after
/// the fall. The alternatives the research offered
/// (Wiped Out in the Bust; Bookmarked and Back Daily;
/// Still Open After the Bell) were not taken.
const ReportCardVocabulary kEra7ReportCardVocabulary =
    ReportCardVocabulary(
      firm: StandingWords(
        strong: 'On Top of the Market',
        middle: 'Holding On',
        weak: 'Underwater',
      ),
      clientBook: StandingWords(
        strong: 'Logged In Every Morning',
        middle: 'Checking In',
        weak: 'Logged Out for Good',
      ),
      innerCircle: StandingWords(
        strong: 'In the Contacts',
        middle: 'On the Call List',
        weak: 'Number No Longer in Service',
      ),
      house: StandingWords(
        strong: 'Every Desk Online',
        middle: 'One Desk Offline',
        weak: 'One Desk in a Dark Building',
      ),
      dynasty: StandingWords(
        strong: 'Standing After the Crash',
        middle: 'Fallen Once',
        weak: 'Fallen for Good',
      ),
    );

/// Era 8's standing vocabulary (Decision 159), standing
/// whole over Decision 101's thresholds unchanged: the
/// recovery's own words for the same five bands — the
/// water the book opened under, the telephone in every
/// client's hand, and the long calm.
const ReportCardVocabulary kEra8ReportCardVocabulary =
    ReportCardVocabulary(
      firm: StandingWords(
        strong: 'Back Above Water',
        middle: 'Treading Water',
        weak: 'Still Underwater',
      ),
      clientBook: StandingWords(
        strong: 'In Every Pocket',
        middle: 'Within Reach',
        weak: 'Out of Reach',
      ),
      innerCircle: StandingWords(
        strong: 'The First Call',
        middle: 'On the Call List',
        weak: 'Calls Unreturned',
      ),
      house: StandingWords(
        strong: 'Every Desk Connected',
        middle: 'One Desk Disconnected',
        weak: 'One Desk and a Telephone',
      ),
      dynasty: StandingWords(
        strong: 'Standing Through the Long Calm',
        middle: 'Fallen Once',
        weak: 'Fallen for Good',
      ),
    );

/// Era 9's standing vocabulary (Decision 173), standing
/// whole over Decision 101's thresholds unchanged: the
/// fall survived at home, the book that stayed, and the
/// century's close. One set serves both standings the
/// era's words are read at — the Era Report Card and the
/// Legacy Report across the full century (Decision 172);
/// the drafted century variants stand recorded in the
/// research as not taken.
const ReportCardVocabulary kEra9ReportCardVocabulary =
    ReportCardVocabulary(
      firm: StandingWords(
        strong: 'Out the Other Side, and Larger',
        middle: 'Holding From Home',
        weak: 'Caught in the Fall',
      ),
      clientBook: StandingWords(
        strong: 'Stayed Through the Fall',
        middle: 'Watching From Home',
        weak: 'Sold in the Panic',
      ),
      innerCircle: StandingWords(
        strong: 'Heard at Once',
        middle: 'Heard in Time',
        weak: 'No Answer',
      ),
      house: StandingWords(
        strong: 'Every Desk Staffed',
        middle: 'Two Desks Staffed',
        weak: 'One Desk at the Kitchen Table',
      ),
      dynasty: StandingWords(
        strong: 'Standing at the Century\u2019s Close',
        middle: 'Fallen Once, and Standing Again',
        weak: 'Fallen Again and Again',
      ),
    );

/// The standing vocabulary of the era of the given index
/// (Decision 99). Every era's set stands authored, Era 9's
/// the last (Decision 173); the Legacy Report at 2026
/// reads its bands from the same point, in Era 9's words
/// entire (Decision 172).
ReportCardVocabulary reportCardVocabularyForEra(int eraIndex) {
  return switch (eraIndex) {
    1 => kEra1ReportCardVocabulary,
    2 => kEra2ReportCardVocabulary,
    3 => kEra3ReportCardVocabulary,
    4 => kEra4ReportCardVocabulary,
    5 => kEra5ReportCardVocabulary,
    6 => kEra6ReportCardVocabulary,
    7 => kEra7ReportCardVocabulary,
    8 => kEra8ReportCardVocabulary,
    9 => kEra9ReportCardVocabulary,
    _ => kEra1ReportCardVocabulary,
  };
}

/// A character's age in a calendar year: the age they carried
/// into their tenure plus the years the tenure has run
/// (Decision 38 — the broker ages with the calendar; the stored
/// customization never changes, the age is read off the year).
int brokerAgeInYear(OfficeCharacter character, int year) {
  return character.customization.ageYears + (year - character.tenureStartYear);
}

/// Whether the head broker retires at the changeover closing
/// the given era: they stand at or past the retirement age in
/// the era's last year (Decision 38 — retirement is judged at
/// era transitions only, so a broker who turns 65 mid-era
/// serves the era out).
bool brokerRetiresAt(OfficeCharacter broker, EraSpan closedEra) {
  return brokerAgeInYear(broker, closedEra.lastYear) >= kRetirementAgeYears;
}

/// The fun departure of the assistant who leaves at an era's
/// turn (Decision 39: a new assistant each era, the departure
/// always a happy one — no deaths, no firings, no hard
/// feelings). The reasons are the brief's own examples, one
/// for the era being left; an era past the list reads the last.
String assistantDepartureReason(int closedEraIndex) {
  const List<String> reasons = <String>[
    'won a radio contest and is going on tour as a singer',
    'is leaving to open the diner long talked about at this desk',
    'has been hired by a television studio',
    'is leaving to start a rock band',
    'has been accepted as an astronaut trainee',
    'is leaving to found a computer company in a garage',
    'retired early on one very lucky tip the firm once passed along',
    'is leaving to write the great novel of the recovery',
    'is leaving to teach the next generation everything the firm taught her',
  ];
  if (closedEraIndex < 1) {
    return reasons.first;
  }
  if (closedEraIndex > reasons.length) {
    return reasons.last;
  }
  return reasons[closedEraIndex - 1];
}

/// The Era 1 assistant's departure passage, entire, as the
/// changeover card 'A Voice on the Air' carries it
/// (Decision 111: the successor is Candidate One, The Radio
/// Contest; the passage stands verbatim from
/// ERA2-PEOPLE-RESEARCH-2026-12-13-v1, section 7.1).
const List<String> kEra2DeparturePassage = <String>[
  'The clerk has news, and the clerk has been practicing how '
      'to say it plainly. In the spring a radio program in the '
      'city held a contest for new singers, and the clerk '
      'entered under a stage name, and the clerk won. The prize '
      'is a contract, and the contract is a tour, and the tour '
      'begins before the summer. There is a photograph from the '
      'studio, and the whole office has signed the back of it.',
  'Nothing in this room is being left in disorder. The ledgers '
      'are balanced. The tray is labeled. The new hand who takes '
      'this desk will find every client file in its place, and a '
      'note on the first page of each one saying what that '
      'client cares about most.',
  'The clerk asks one favor. When the program comes on in the '
      'evening, the office radio is to be tuned to it once, all '
      'the way through, at full attention. A song will be '
      'dedicated to the firm. The clerk has already chosen it.',
];

/// The Era 2 assistant's arrival passage, entire, as the
/// changeover card 'The New Hand at the Desk' carries it
/// (Decision 111; the passage stands verbatim from
/// ERA2-PEOPLE-RESEARCH-2026-12-13-v1, section 7.3 — the
/// drawing carried its first two paragraphs and the build
/// carries the third in the closing lines, as the drawing's
/// own register directs).
const List<String> kEra2ArrivalPassage = <String>[
  'The new assistant arrives on the first morning of the new '
      'era with the morning paper under one arm and a pencil '
      'already behind one ear. The new assistant has read the '
      'client files, has learned the tray, and has one question '
      'ready before any answer: what does this house do for its '
      'clients that no other house does?',
  'The new assistant keeps the same promise the old clerk '
      'kept. Nothing is traded, signed, or sent on the word of '
      'the assistant alone. The assistant prepares, presents, '
      'and explains, and the hand that confirms is the hand of '
      'the broker. That rule does not change with the face at '
      'the desk.',
  'The era will change the title on the door as the years '
      'turn, and the work will grow with the title. The welcome '
      'does not change. This house treats its people well, and '
      'its people look after its clients, and the new assistant '
      'is glad to be counted among them.',
];

/// The Era 2 assistant's departure passage, entire, as the
/// changeover card 'The New Lights Across Town' carries it
/// (Decision 114: the successor is Candidate Two, The
/// Television Studio; the passage stands verbatim from
/// ERA3-PEOPLE-RESEARCH-2026-12-14-v1, section 7.2).
const List<String> kEra3DeparturePassage = <String>[
  'The assistant has news, and it arrived by telephone from '
      'a building with no windows and a tower on the roof. '
      'The new television station across town begins '
      'broadcasting this year, and the station needs a hand '
      'who can keep a schedule, read a script at a glance, '
      'and stay calm while a camera is watching. The '
      'assistant has watched the test pattern every evening '
      'for a month, and the answer is yes.',
  'Nothing in this room is being left in disorder. The '
      'ledgers are balanced. The tray is labeled. The new '
      'hand who takes this desk will find every client file '
      'in its place, and a note on the first page of each one '
      'saying what that client cares about most.',
  'The assistant asks one favor. When the station has its '
      'first evening of programs, the office is to hear about '
      'it the next morning in full \u2014 what the picture '
      'looked like, what the announcer said, and whether the '
      'future is as bright up close as it looks from this '
      'side of the glass.',
];

/// The Era 3 assistant's arrival passage, entire, as the
/// changeover card 'The New Hand at the Desk' carries it
/// (Decision 114; the passage stands verbatim from
/// ERA3-PEOPLE-RESEARCH-2026-12-14-v1, section 7.3).
const List<String> kEra3ArrivalPassage = <String>[
  'The new assistant arrives on the first morning of the new '
      'era with the morning paper under one arm and a notebook '
      'already open to a clean page. The new assistant has '
      'read the client files, has learned the tray, and has '
      'one question ready before any answer: what does this '
      'house do for its clients that no other house does?',
  'The new assistant keeps the same promise the old '
      'assistant kept. Nothing is traded, signed, or sent on '
      'the word of the assistant alone. The assistant '
      'prepares, presents, and explains, and the hand that '
      'confirms is the hand of the broker. That rule does not '
      'change with the face at the desk.',
  'The era will change the title on the door as the years '
      'turn, and the work will grow with the title. The '
      'welcome does not change. This house treats its people '
      'well, and its people look after its clients, and the '
      'new assistant is glad to be counted among them.',
];

/// The Era 3 assistant's departure passage, entire, as the
/// changeover card 'The New Machine Down the Hall' carries
/// it (Decision 123: the successor is Candidate Two, The
/// Computer Room; the passage stands verbatim from
/// ERA4-PEOPLE-RESEARCH-2026-12-14-v1, section 7.2).
const List<String> kEra4DeparturePassage = <String>[
  'The assistant has news, and it arrived in the form of a '
      'demonstration. The big insurance company across the '
      'street has installed an electronic computer, a '
      'machine the size of a room that reads cards by the '
      'thousand and remembers every figure it is given, and '
      'the company needs hands who can be trusted to feed '
      'it true numbers and to catch it when it is wrong. '
      'The assistant watched the machine sort a month of '
      'ledgers in an afternoon, and then checked the totals '
      'by hand, twice, and found them right, and the answer '
      'is yes.',
  'Nothing in this room is being left in disorder. The '
      'ledgers are balanced. The tray is labeled. The new '
      'hand who takes this desk will find every client file '
      'in its place, and a note on the first page of each one '
      'saying what that client cares about most.',
  'The assistant asks one favor. When the firm is ready '
      'to wonder what such a machine could do for a house '
      'like this one, the office is to send for the '
      'assistant first, before any salesman is let through '
      'the door, and the assistant will bring the honest '
      'answer, the figures, and a pencil, in case the '
      'machine and the pencil disagree.',
];

/// The Era 4 assistant's arrival passage, entire, as the
/// changeover card 'The New Hand at the Desk' carries it
/// (Decision 123; the passage stands verbatim from
/// ERA4-PEOPLE-RESEARCH-2026-12-14-v1, section 7.3 — the
/// arrival passage common to both candidates).
const List<String> kEra4ArrivalPassage = <String>[
  'The new assistant arrives on the first morning of the new '
      'era with the morning paper under one arm and a notebook '
      'already open to a clean page. The new assistant has '
      'read the client files, has learned the tray, and has '
      'one question ready before any answer: what does this '
      'house do for its clients that no other house does?',
  'The new assistant keeps the same promise the old '
      'assistant kept. Nothing is traded, signed, or sent on '
      'the word of the assistant alone. The assistant '
      'prepares, presents, and explains, and the hand that '
      'confirms is the hand of the broker. That rule does not '
      'change with the face at the desk.',
  'The era will change the title on the door as the years '
      'turn, and the work will grow with the title. The '
      'welcome does not change. This house treats its people '
      'well, and its people look after its clients, and the '
      'new assistant is glad to be counted among them.',
];

/// The Era 4 assistant's departure passage, entire, as the
/// changeover card 'The Band Needs a Keyboard Player'
/// carries it (Decision 130: the successor is Candidate
/// One, The Rock Band; the passage stands verbatim from
/// ERA5-PEOPLE-RESEARCH-2026-12-14-v1, section 7.2).
const List<String> kEra5DeparturePassage = <String>[
  'The assistant has news, and the whole office has heard '
      'the rehearsals through the wall for a month, so the '
      'news will surprise no one. The band that practices '
      'above the record store has lost its keyboard player '
      'to a wedding in Ohio, and the band has a summer of '
      'dance halls and county fairs booked, and a van, and '
      'a manager who is somebody\u2019s cousin and who has, '
      'the assistant admits, no qualifications at all '
      'beyond owning the van. The assistant has sat in '
      'twice. The assistant has been asked to sit in for '
      'good. The answer is yes.',
  'Nothing in this room is being left in disorder. The '
      'ledgers are balanced. The tray is labeled. The new '
      'hand who takes this desk will find every client file '
      'in its place, and a note on the first page of each one '
      'saying what that client cares about most.',
  'The assistant asks one favor. When the band plays '
      'within a day\u2019s drive of this office, the firm is '
      'to come and hear it, all of it, brokers and clerks '
      'together, and the assistant is to be told honestly '
      'afterward whether the keyboards were too loud. The '
      'first tickets are on the assistant. Every ticket '
      'after that is to be earned the hard way, one dance '
      'hall at a time.',
];

/// The Era 5 assistant's arrival passage, entire, as the
/// changeover card 'The New Hand at the Desk' carries it
/// (Decision 130; the passage stands verbatim from
/// ERA5-PEOPLE-RESEARCH-2026-12-14-v1, section 7.3 — the
/// arrival passage common to both candidates).
const List<String> kEra5ArrivalPassage = <String>[
  'The new assistant arrives on the first morning of the new '
      'era with the morning paper under one arm and a notebook '
      'already open to a clean page. The new assistant has '
      'read the client files, has learned the tray, and has '
      'one question ready before any answer: what does this '
      'house do for its clients that no other house does?',
  'The new assistant keeps the same promise the old '
      'assistant kept. Nothing is traded, signed, or sent on '
      'the word of the assistant alone. The assistant '
      'prepares, presents, and explains, and the hand that '
      'confirms is the hand of the broker. That rule does not '
      'change with the face at the desk.',
  'The era will change the title on the door as the years '
      'turn, and the work will grow with the title. The '
      'welcome does not change. This house treats its people '
      'well, and its people look after its clients, and the '
      'new assistant is glad to be counted among them.',
];

/// The Era 6 assistant's departure passage, entire, as the
/// changeover card 'A Letter from Houston' carries it
/// (Decision 139: the successor is Candidate One, The
/// Astronaut Trainee; the passage stands verbatim from
/// ERA6-PEOPLE-RESEARCH-2026-12-16-v1, section 8.1).
const List<String> kEra6DeparturePassage = <String>[
  'The assistant has news, and it arrived in an envelope '
      'with a government frank, and the assistant has read '
      'it eleven times. In June the space agency chose '
      'fifteen new astronaut candidates from nearly two '
      'thousand applications, pilots and mission '
      'specialists together, to train in Houston for a '
      'year and to be judged at the end of it. The '
      'assistant applied in the spring, in secret, with '
      'the application weighed and reweighed like a trade '
      'the assistant had no authority to place. The letter '
      'says the assistant is to report for training. The '
      'letter does not promise a flight. The assistant '
      'wants the firm to hear that part plainly, because '
      'the assistant has no intention of promising one '
      'either.',
  'Nothing in this room is being left in disorder. The '
      'ledgers are balanced. The screen is logged off and '
      'the password is sealed in the envelope in the top '
      'drawer, where the new hand will find it on the '
      'first morning. Every client file stands in its '
      'place, and a note on the first page of each one '
      'says what that client cares about most.',
  'The assistant asks one favor. In the autumn, when the '
      'shuttle flies again, the firm is to watch it '
      'together, on the television in the back room, at '
      'whatever hour the launch demands, and the brokers '
      'are to think of the assistant kindly and honestly, '
      'in that order \u2014 a trainee in a classroom in '
      'Houston, one of fifteen, learning the machine from '
      'the beginning, exactly as the assistant once '
      'learned this desk. The first postcard is on the '
      'assistant. Every postcard after that is to be '
      'earned the hard way, one examination at a time.',
];

/// The Era 6 assistant's arrival passage, entire, as the
/// changeover card 'The New Hand at the Screen' carries
/// it (Decision 139; the passage stands verbatim from
/// ERA6-PEOPLE-RESEARCH-2026-12-16-v1, section 8.3 — the
/// arrival passage common to both candidates).
const List<String> kEra6ArrivalPassage = <String>[
  'The new assistant arrives on the first morning of the '
      'new era with the morning paper under one arm and a '
      'notebook already open to a clean page, and asks, '
      'before the first quotation of the day, to be shown '
      'two things: the client files, and the machine. The '
      'new assistant has read the files in the week before '
      'the start, has learned the tray and the screen '
      'together, and has one question ready before any '
      'answer: what does this house do for its clients '
      'that no other house does, now that a client can '
      'reach the market from a kitchen table?',
  'The new assistant keeps the same promise the old '
      'assistant kept. Nothing is traded, signed, or sent '
      'on the word of the assistant alone. The assistant '
      'prepares, presents, and explains, and the hand that '
      'confirms is the hand of the broker. That rule does '
      'not change with the face at the desk, and it does '
      'not change with the wire. An order a client enters '
      'alone, at midnight, is the client\u2019s own; an '
      'order this house places is placed by the broker, '
      'on the record, in the light.',
  'The era will change the title on the door as the years '
      'turn, and the work will grow with the title, from '
      'the paper file to the file on the screen to the '
      'file on the wire. The welcome does not change. This '
      'house treats its people well, and its people look '
      'after its clients, and the new assistant is glad '
      'to be counted among them.',
];

/// The Era 7 assistant's arrival passage, entire, as the
/// changeover card 'The New Hand at the Always-On Desk'
/// carries it (Decision 148: the successor is Candidate
/// One, The Reference Hand; the passage stands verbatim
/// from ERA7-PEOPLE-RESEARCH-2026-12-17-v1, section 8.3 —
/// the arrival passage common to both candidates).
const List<String> kEra7ArrivalPassage = <String>[
  'The new assistant arrives on the first morning of the '
      'new era before the opening bell, with the morning '
      'paper read and marked, the screen already lit, and '
      'a notebook open to a clean page, and asks to be '
      'shown three things before the first quotation of '
      'the day: the client files, the machine, and the '
      'list of what this house promised its clients in '
      'the years when every promise was easy to keep.',
  'The new assistant has read the files in the week '
      'before the start, and has learned the screen and '
      'the wire together, and has one question ready '
      'before any answer: what does this house do for its '
      'clients that no other house does, now that a '
      'client can reach the market from a kitchen table '
      'at midnight, and the market, some mornings, '
      'reaches back?',
  'The new assistant keeps the same promise the old '
      'assistant kept. Nothing is traded, signed, or sent '
      'on the word of the assistant alone. The assistant '
      'prepares, presents, and explains, and the hand '
      'that confirms is the hand of the broker. That rule '
      'does not change with the face at the desk, and it '
      'does not change with the wire, and it does not '
      'change in a falling market, when it matters most. '
      'An order a client enters alone is the client '
      'order entire. An order this house places is '
      'placed by the broker, on the record, in the light.',
  'The era will change the title on the door as the '
      'years turn, and the work will grow with the title, '
      'from the file on the screen to the file on the '
      'wire to the answer found before the question has '
      'finished being asked. The welcome does not '
      'change. This house treats its people well, and its '
      'people look after its clients, and the new '
      'assistant is glad to be counted among them.',
];

/// The Era 7 assistant's departure passage, entire, as
/// the changeover card 'The Reference Hand Takes Her
/// Leave' carries it (Decision 158: the passage stands
/// adopted, replacing the short built form the Era 7
/// transition build carried at this turn — the named
/// amendment the ruling directs; the passage stands
/// verbatim from ERA8-PEOPLE-RESEARCH-2026-12-17-v1,
/// section 8.1). The tip was one the firm passed along;
/// what the assistant did with it was done at home, on
/// her own account, with her own savings — no trade at
/// the desk, Decision 97 intact in every particular.
const List<String> kEra8DeparturePassage = <String>[
  'The assistant has news, and it is filed, '
      'cross-referenced, and checked against two sources, '
      'in the manner the firm would expect. Years ago, in '
      'the ordinary traffic of this desk, the firm passed '
      'along a tip \u2014 a name spoken in the room, the '
      'way a hundred names are spoken in a year \u2014 and '
      'the assistant, at home, with savings of her own, '
      'bought a small holding in that name and put the '
      'certificate of the purchase in a drawer. The '
      'assistant did not sell it in the boom, because the '
      'assistant had checked what the company was and the '
      'checking said hold. The assistant did not sell it '
      'in the bust, for the same reason, stated in the '
      'same words. The assistant did not sell it this '
      'autumn either, although the assistant is aware '
      'that this autumn has tested every holder in the '
      'country, because the checking, done a third time, '
      'said the same thing it said the first time. The '
      'holding is not a fortune of the kind this firm '
      'makes for its clients. It is a smaller and more '
      'personal thing: it is enough. The assistant is '
      'retiring early, while retiring is still a pleasure '
      'and not a necessity, on the proceeds of having '
      'once believed this room, at home, in writing, with '
      'her own money.',
  'Nothing in this room is being left in disorder. The '
      'files are in their places, on the screen and on '
      'the wire both, and a note at the head of each one '
      'says what that client cares about most and where '
      'the evidence for it stands. The passwords are '
      'sealed in the envelope in the top drawer, where '
      'the new hand will find them on the first morning. '
      'The reference shelf is catalogued. The corrections '
      'file \u2014 the one in which this desk keeps every '
      'figure it ever got wrong, with the right figure '
      'beside it and the date the right one was found '
      '\u2014 is up to date through the last trading day '
      'of the year, and the assistant asks the firm to '
      'notice that it is the thickest file in the room '
      'and the one the assistant is proudest of, because '
      'a desk that keeps its corrections is a desk that '
      'can be trusted with its certainties.',
  'The assistant is not going far, and is not going '
      'idle. There is a public library across the river '
      'whose reference room has needed a keeper for a '
      'year, and the assistant has taken the post '
      '\u2014 part-time, at the hours the assistant '
      'chooses, at the desk where the whole town comes '
      'to find things out. It is the same work. It has '
      'always been the same work. The assistant asks one '
      'favor. When the firm cannot find a thing \u2014 a '
      'filing, a figure, an earlier statement, a '
      'correction to an earlier statement \u2014 the firm '
      'is to telephone the library before it telephones '
      'anyone else, and ask for the reference desk, and '
      'the assistant is to find the thing, and the '
      'finding is to be free of charge and full of '
      'opinion, as it has been for nine years. The first '
      'question is on the assistant. Every question '
      'after that is to be earned the hard way, one '
      'checked source at a time.',
];

/// The Era 8 assistant's arrival passage, entire, as the
/// changeover card 'The New Hand at the Pocket Desk'
/// carries it (Decision 158: the successor is Candidate
/// One, The Application Hand; the passage stands
/// verbatim from ERA8-PEOPLE-RESEARCH-2026-12-17-v1,
/// section 8.3 — the arrival passage common to both
/// candidates).
const List<String> kEra8ArrivalPassage = <String>[
  'The new assistant arrives on the first morning of '
      'the new era before the opening bell, with the '
      'morning paper read and marked, the screens '
      'already lit, and a telephone in the pocket that '
      'has already brought the day\u2019s first prices, '
      'the day\u2019s first messages, and one question '
      'from a client who woke before the firm did, and '
      'asks to be shown three things before the first '
      'quotation of the day: the client files, the '
      'machines, and the list of what this house '
      'promised its clients in the years when every '
      'promise was easy to keep, and what it said to '
      'them in the autumn when the promises came due.',
  'The new assistant has read the files in the week '
      'before the start, and has learned the desk and '
      'the pocket together, and has one question ready '
      'before any answer: what does this house do for '
      'its clients that no other house does, now that a '
      'client can reach the market from a kitchen table, '
      'from a train, from a pavement outside this '
      'building, at any hour the worry arrives, and the '
      'market, some mornings, reaches back before the '
      'coffee has cooled?',
  'The new assistant keeps the same promise the old '
      'assistant kept. Nothing is traded, signed, or '
      'sent on the word of the assistant alone. The '
      'assistant prepares, presents, and explains, and '
      'the hand that confirms is the hand of the '
      'broker. That rule does not change with the face '
      'at the desk, and it does not change with the '
      'telephone, and it does not change in a falling '
      'market or in a rising one, when it matters in '
      'opposite ways and matters just as much. An order '
      'a client enters alone is the client\u2019s order '
      'entire. An order this house places is placed by '
      'the broker, on the record, in the light.',
  'The era will change the title on the door as the '
      'years turn, and the work will grow with the '
      'title, from the file on the screen to the file '
      'in the pocket to the answer carried to the '
      'client before the client has finished asking '
      'for it. The welcome does not change. This house '
      'treats its people well, and its people look '
      'after its clients, and the new assistant is '
      'glad to be counted among them.',
];

/// The Era 8 assistant's departure passage, entire, as
/// the changeover card 'The Application Hand Takes Her
/// Leave to Write' carries it (Decision 170: the passage
/// stands adopted, replacing the short built form the
/// Era 8 transition build carried at this turn — the
/// named amendment the ruling directs, Mockup 46
/// standing as drawn; the passage stands verbatim from
/// ERA9-PEOPLE-RESEARCH-2026-12-18-v1, section 8.1).
/// The novel was written at home, on her own hours,
/// across the era's own years — no trade of any kind,
/// Decision 97 intact in every particular.
const List<String> kEra9DeparturePassage = <String>[
  'The assistant has news, and it has been drafted, revised, '
      'and saved in three places, in the manner the firm would '
      'expect. For ten years, in the hours the desk did not own, '
      'the assistant has been writing a book. It began in the '
      'winter of the low, on the evenings of the recovery\u2019s '
      'first year, when the statements were still showing the fall '
      'and the clients were still deciding whether to believe the '
      'rise, and it has been written in every year since: in the '
      'calm\u2019s long afternoons, in the weeks of the sudden '
      'breaks, in the season the price of the wire fell to nothing '
      'and the whole Street held its breath to see what the morning '
      'would bring. The book is the recovery\u2019s own story, told '
      'at the length the recovery deserved, by the one person in '
      'this room who read every statement of it twice. The book is '
      'finished in its draft, and a publisher in the city has read '
      'the draft and has asked for the finished work by name, and '
      'the assistant has signed the publisher\u2019s paper with a '
      'hand that only shook a little.',
  'Nothing in this room is being left in disorder. The pocket '
      'desk is documented entire: every program the firm watches, '
      'what each one does, what each one leaves out, and the dates '
      'on which each one changed its terms, in a file the new hand '
      'will find on the first morning, written in the plain words '
      'this desk has always insisted on. The feeds are listed with '
      'their sources. The alerts are set to the settings the broker '
      'chose and not the settings the machines preferred. The '
      'corrections file \u2014 the one this desk has kept since '
      'before the assistant\u2019s time, in which every figure the '
      'firm ever got wrong stands with the right figure beside it '
      'and the date the right one was found \u2014 is up to date '
      'through the last trading day of the year, and it is thicker '
      'than it was when the assistant inherited it, and the '
      'assistant is prouder of it than of the book, and asks the '
      'firm to understand that the book could not have been written '
      'by a hand that did not keep it.',
  'The assistant is not going far, and is not going idle, and '
      'is not going to stop reading statements. The book wants a '
      'winter of finishing, at a desk in a house with a garden the '
      'assistant has been meaning to learn the names of the plants '
      'in, and after the winter the book will want its author to '
      'stand in rooms and answer for it, which is work the '
      'assistant expects to enjoy in the manner of a person who has '
      'spent ten years answering for other people\u2019s figures '
      'and is curious to answer for her own sentences. The '
      'assistant asks one favor. When the book stands in a shop '
      'window in this town, the firm is to buy one copy for the '
      'office, at the full price, on the first day, and the '
      'assistant is to sign it at the desk where the drafts were '
      'kept, and no one in this room is to say, in the '
      'assistant\u2019s hearing, that they always knew. Everyone in '
      'this room knew. That was the point of telling them. The '
      'first chapter is on the house. Every chapter after that is '
      'to be earned the hard way, one true sentence at a time.',
];

/// The Era 9 assistant's arrival passage, entire, as the
/// changeover card 'The New Hand at the Reading Desk'
/// carries it (Decision 171: the successor is Candidate
/// One, The Machine Hand; the passage stands verbatim
/// from ERA9-PEOPLE-RESEARCH-2026-12-18-v1, section 8.3
/// — the arrival passage common to both candidates).
const List<String> kEra9ArrivalPassage = <String>[
  'The new assistant arrives on the first morning of the new '
      'era before the opening bell, with the morning paper read and '
      'marked in its online form, the screens already lit, the '
      'pocket desk awake in the assistant\u2019s own hand, and the '
      'machines\u2019 first summaries of the overnight filings '
      'standing in their row, each one flagged with the documents '
      'it read and the documents it did not, and asks to be shown '
      'three things before the first quotation of the day: the '
      'client files, the corrections file, and the list of what '
      'this house promised its clients in the calm\u2019s long '
      'years, and what it said to them in the seasons when the '
      'promises were the only steady thing in the statements.',
  'The new assistant has read the files in the week before the '
      'start, and has learned the desk and the pocket and the '
      'machine together, and has one question ready before any '
      'answer: what does this house do for its clients that no '
      'other house does, now that a client can reach the market '
      'from a sickroom, from a closed office, from a pavement '
      'outside this building, at any hour the worry arrives, and a '
      'machine can read the morning\u2019s filings before the '
      'coffee has cooled, and the crowd, some mornings, arrives '
      'before the bell?',
  'The new assistant keeps the same promise the old assistant '
      'kept, and states it in the era\u2019s own terms because the '
      'era will test it in the era\u2019s own way. Nothing is '
      'traded, signed, or sent on the word of the assistant alone, '
      'and nothing is traded, signed, or sent on the word of the '
      'machine alone. The assistant prepares, presents, and '
      'explains, and checks the machine\u2019s reading against the '
      'document the reading claims to rest on, and the hand that '
      'confirms is the hand of the broker. That rule does not '
      'change with the face at the desk, and it does not change '
      'with the telephone, and it does not change when the machine '
      'learns to write in complete sentences, in a falling market '
      'or in a rising one, when it matters in opposite ways and '
      'matters just as much. A summary the broker has not seen '
      'checked is a rumor with good posture, and this house does '
      'not act on rumors.',
  'The era will change the title on the door as the years turn, '
      'and the work will grow with the title, from the file on the '
      'screen to the file in the pocket to the reading the machine '
      'makes and the assistant answers for. The welcome does not '
      'change. This house treats its people well, and its people '
      'look after its clients, and the new assistant is glad to be '
      'counted among them \u2014 and glad, the assistant asks the '
      'firm to note, to be the hand the firm chose for the years in '
      'which the reading got faster than the readers, because those '
      'are the years in which a checked reading is worth the most.',
];

/// The Machine Hand's closing word, entire, as the
/// century's close carries it under the heading 'The
/// Assistant, at the Close' (Decision 172: no departure
/// stands at December 2026 and no successor follows; the
/// passage stands verbatim from
/// ERA9-PEOPLE-RESEARCH-2026-12-18-v1, section 8.5,
/// Form A). It is not a changeover passage: no
/// changeover stands at the close, and the word is
/// consumed by the close composition in era.dart alone.
const List<String> kCenturyCloseClosingWord = <String>[
  'The assistant is not leaving, and asks the firm to take that '
      'sentence in the spirit in which this desk has always filed '
      'its certainties: checked twice, and meant entire. There is '
      'no new hand arriving on the first morning of a year this '
      'desk will not see, and so there is no desk to leave in '
      'order, no envelope of passwords to seal for a stranger, no '
      'corrections file to bring up to date against a reader who '
      'has not yet learned to read it. The corrections file stands '
      'up to date through the last trading day of the century '
      'because that is what the file is for, and the assistant '
      'brought it up to date in the ordinary way, on the ordinary '
      'afternoon, and intends to go on keeping it for exactly as '
      'long as the firm goes on standing, which the assistant is '
      'given to understand is the whole of the arrangement.',
  'A hundred years of mornings stand in the files behind this '
      'desk, and the assistant has read the later ones and '
      'inherited the earlier ones and can report, as the last hand '
      'to hold the whole of it, that the promise held. Nothing was '
      'traded, signed, or sent on the word of an assistant alone, '
      'in any year, in any weather, by any of the nine. The '
      'machines learned to read, and the readings were checked. The '
      'crowds arrived, and the statements were explained. The falls '
      'came from inside the market and from outside it, and the '
      'hand that confirmed was the hand of the broker, every time, '
      'in the light. That was the work. It has always been the same '
      'work.',
  'The assistant will be at the desk on the last morning at the '
      'usual hour, with the paper read and the summaries checked '
      'and one question ready, the same question, asked for the '
      'last time in the form the century taught: what does this '
      'house do for its clients that no other house does? The firm '
      'knows the answer. The firm has been the answer, one checked '
      'reading at a time, for a hundred years. The assistant is '
      'glad to be counted among the people who kept it.',
];

/// The departure passage the changeover closing the given
/// era carries, or null where the era's turn stands on the
/// short built form (the one-line reason of
/// [assistantDepartureReason]). Era 1's turn (Decision 111),
/// Era 2's turn (Decision 114), Era 3's turn
/// (Decision 123), Era 4's turn (Decision 130), and
/// Era 5's turn (Decision 139) stand authored. Era 6's
/// turn stands on the short built form by ruling: the
/// Astronaut Trainee's passage stands at the 1988 turn
/// only. Era 7's turn carries the Reference Hand's
/// adopted passage (Decision 158), Era 8's research
/// having discharged the debt the Era 7 build left
/// standing. Era 8's turn carries the Application
/// Hand's adopted passage (Decision 170), Era 9's
/// research having discharged the debt the Era 8 build
/// left standing, on the same pattern. No turn stands
/// at Era 9's close: the century ends in standing hands
/// (Decision 172), and no departure passage is read at
/// it.
List<String>? changeoverDeparturePassage(int closedEraIndex) {
  return switch (closedEraIndex) {
    1 => kEra2DeparturePassage,
    2 => kEra3DeparturePassage,
    3 => kEra4DeparturePassage,
    4 => kEra5DeparturePassage,
    5 => kEra6DeparturePassage,
    7 => kEra8DeparturePassage,
    8 => kEra9DeparturePassage,
    _ => null,
  };
}

/// The heading of the arrival card the changeover opening
/// the era after the given closed era carries: the desk's
/// hand in every authored turn but Era 6's, where the new
/// hand takes the screen (Decision 139; ERA6-PEOPLE-
/// RESEARCH-2026-12-16-v1, section 8.3), Era 7's,
/// where the new hand takes the always-on desk
/// (Decision 148; ERA7-PEOPLE-RESEARCH-2026-12-17-v1,
/// section 8.3), and Era 8's, where the new hand takes
/// the pocket desk (Decision 158; ERA8-PEOPLE-
/// RESEARCH-2026-12-17-v1, section 8.3), and Era 9's,
/// where the new hand takes the reading desk
/// (Decision 171; ERA9-PEOPLE-RESEARCH-2026-12-18-v1,
/// section 8.3).
String changeoverArrivalHeading(int closedEraIndex) {
  return switch (closedEraIndex) {
    5 => 'The New Hand at the Screen',
    6 => 'The New Hand at the Always-On Desk',
    7 => 'The New Hand at the Pocket Desk',
    8 => 'The New Hand at the Reading Desk',
    _ => 'The New Hand at the Desk',
  };
}

/// The arrival passage the changeover opening the era after
/// the given closed era carries, or null where the turn
/// stands on the short built form.
List<String>? changeoverArrivalPassage(int closedEraIndex) {
  return switch (closedEraIndex) {
    1 => kEra2ArrivalPassage,
    2 => kEra3ArrivalPassage,
    3 => kEra4ArrivalPassage,
    4 => kEra5ArrivalPassage,
    5 => kEra6ArrivalPassage,
    6 => kEra7ArrivalPassage,
    7 => kEra8ArrivalPassage,
    8 => kEra9ArrivalPassage,
    _ => null,
  };
}

/// The heading of the departure card the changeover closing
/// the given era carries, where the era's turn stands on the
/// authored passage form: Era 1's turn sings ('A Voice on
/// the Air', Decision 111), Era 2's turn lights the new
/// station ('The New Lights Across Town', Decision 114),
/// and Era 3's turn goes down the hall to the new machine
/// ('The New Machine Down the Hall', Decision 123), and
/// Era 4's turn joins the band ('The Band Needs a Keyboard
/// Player', Decision 130), and Era 5's turn writes home
/// from Houston ('A Letter from Houston', Decision 139),
/// and Era 7's turn takes the Reference Hand's leave
/// ('The Reference Hand Takes Her Leave', Decision 158),
/// and Era 8's turn takes the Application Hand's leave
/// to write ('The Application Hand Takes Her Leave to
/// Write', Decision 170).
String changeoverDepartureHeading(int closedEraIndex) {
  return switch (closedEraIndex) {
    8 => 'The Application Hand Takes Her Leave to Write',
    7 => 'The Reference Hand Takes Her Leave',
    5 => 'A Letter from Houston',
    4 => 'The Band Needs a Keyboard Player',
    3 => 'The New Machine Down the Hall',
    2 => 'The New Lights Across Town',
    _ => 'A Voice on the Air',
  };
}

/// The firm's holdings valued at a morning's prices, in cents:
/// every position at the pack's close for that morning, a
/// position the pack carries no price for left out (the same
/// reading the client accounts take of their own holdings).
int firmHoldingsValueCents(GameEngine engine, GameDate asOf) {
  int total = 0;
  for (final Position position in engine.firmPortfolio.positions.values) {
    final PricePoint? point = engine.pack.priceOf(
      position.companyID,
      asOf: asOf,
    );
    if (point != null) {
      total += point.closeEighths.settlementCents(shares: position.shares);
    }
  }
  return total;
}

/// The pooled book's snapshot at an era's opening: its account
/// count, the funds it holds, and its standing, frozen so the
/// card can state then and now.
class EraPooledSnapshot {
  const EraPooledSnapshot({
    required this.accountCount,
    required this.fundsCents,
    required this.standing,
  });

  final int accountCount;
  final int fundsCents;
  final int standing;

  factory EraPooledSnapshot.fromJson(Object? json) {
    final Map<String, dynamic> map = _asMap(json);
    return EraPooledSnapshot(
      accountCount: _intOr(map['accountCount'], 0),
      fundsCents: _intOr(map['fundsCents'], 0),
      standing: _intOr(map['standing'], 0),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'accountCount': accountCount,
    'fundsCents': fundsCents,
    'standing': standing,
  };
}

/// One row of the venture feed the era report card carries
/// (the Ledger feed, ruled Dec 13, 2026): a venture holding
/// standing open at the era's close, in the Venture Ledger's
/// own columns — what the firm committed, the stage the
/// holding had reached, what it had settled in cash, and
/// what it stood worth at its mark. The feed is computed
/// live while the era stands open and frozen into the
/// closed era's record at the changeover, the way every
/// figure on the card is frozen: the record of the era as
/// it ended.
class VentureFeedRow {
  const VentureFeedRow({
    required this.name,
    required this.committedCents,
    required this.stageReached,
    required this.settledInCashCents,
    required this.valueCents,
  });

  final String name;
  final int committedCents;

  /// The Ledger's own stage words for the holding at the
  /// era's close ('Interim Mark', 'Fees Settled',
  /// 'Not Yet Closed').
  final String stageReached;
  final int settledInCashCents;
  final int valueCents;

  factory VentureFeedRow.fromJson(Object? json) {
    final Map<String, dynamic> map = _asMap(json);
    return VentureFeedRow(
      name: _stringOr(map['name'], ''),
      committedCents: _intOr(map['committedCents'], 0),
      stageReached: _stringOr(map['stageReached'], ''),
      settledInCashCents: _intOr(map['settledInCashCents'], 0),
      valueCents: _intOr(map['valueCents'], 0),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'committedCents': committedCents,
    'stageReached': stageReached,
    'settledInCashCents': settledInCashCents,
    'valueCents': valueCents,
  };
}

/// A changeover standing unjudged: the clock has crossed into
/// a later era, and no step passes until the changeover is
/// completed (the bankruptcy judgment's pattern — the game
/// stops at the moment and the moment is presented).
class EraPending {
  const EraPending({required this.closedEraIndex, required this.boundaryOn});

  /// The era the changeover closes.
  final int closedEraIndex;

  /// The boundary morning: the morning the clock crossed
  /// into the new era — the first morning of the new era for
  /// this firm, and the morning the changeover completes on.
  /// An era's window for the card's counts is the morning it
  /// opened to the morning the next one opens, so the
  /// boundary morning belongs to the new era entire.
  final GameDate boundaryOn;

  factory EraPending.fromJson(Object? json) {
    final Map<String, dynamic> map = _asMap(json);
    return EraPending(
      closedEraIndex: _intOr(map['closedEraIndex'], 1),
      boundaryOn: _dateOr(map['boundaryOn'], const GameDate(year: 1937, month: 1, day: 1)),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'closedEraIndex': closedEraIndex,
    'boundaryOn': boundaryOn.toJson(),
  };
}

/// One head broker's completed tenure, kept for the dynasty's
/// wall (Decision 46: the Legacy shows the player's own
/// brokers, aged): the customization as it stood at the
/// retirement, with the age read at the tenure's end, and the
/// tenure's years.
class BrokerGeneration {
  const BrokerGeneration({
    required this.customization,
    required this.tenureStartYear,
    required this.tenureEndYear,
  });

  final CharacterCustomization customization;
  final int tenureStartYear;
  final int tenureEndYear;

  String get name => customization.displayName;

  factory BrokerGeneration.fromJson(Object? json) {
    final Map<String, dynamic> map = _asMap(json);
    return BrokerGeneration(
      customization: CharacterCustomization.fromJson(map['customization']),
      tenureStartYear: _intOr(map['tenureStartYear'], 1926),
      tenureEndYear: _intOr(map['tenureEndYear'], 1936),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'customization': customization.toJson(),
    'tenureStartYear': tenureStartYear,
    'tenureEndYear': tenureEndYear,
  };
}

/// A circle member's standing at an era's close: the regard
/// they held when the era turned, and whether their account
/// had already closed inside the era.
class ClosedCircleEntry {
  const ClosedCircleEntry({
    required this.investorID,
    required this.regard,
    required this.closedInEra,
  });

  final String investorID;
  final int regard;
  final bool closedInEra;

  factory ClosedCircleEntry.fromJson(Object? json) {
    final Map<String, dynamic> map = _asMap(json);
    return ClosedCircleEntry(
      investorID: _stringOr(map['investorID'], ''),
      regard: _intOr(map['regard'], 0),
      closedInEra: map['closedInEra'] == true,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'investorID': investorID,
    'regard': regard,
    'closedInEra': closedInEra,
  };
}

/// An era frozen at its turn: the figures the card states for
/// a closed era, read from the living state on the changeover
/// morning and never recomputed — the record of the era as it
/// ended.
class ClosedEraRecord {
  const ClosedEraRecord({
    required this.eraIndex,
    required this.startedOn,
    required this.endedOn,
    required this.firmCashAtStartCents,
    required this.firmCashAtEndCents,
    required this.holdingsAtStartCents,
    required this.holdingsAtEndCents,
    required this.bookStandingAtStart,
    required this.bookStandingAtEnd,
    required this.accountsOpenedIDs,
    required this.accountsClosedIDs,
    required this.pooledAtStart,
    required this.pooledAtEnd,
    required this.circleAtEnd,
    required this.warmthCarriedIn,
    required this.warmthCarriedOut,
    required this.brokersOnStaffAtEnd,
    required this.fixturesHeldAtEnd,
    required this.bankruptciesInEra,
    required this.departedBrokerName,
    required this.departedAssistantName,
    required this.assistantDepartureReason,
    required this.newBrokerName,
    required this.newAssistantName,
    this.ventureFeed = const <VentureFeedRow>[],
  });

  final int eraIndex;
  final GameDate startedOn;

  /// The boundary morning the era closed on.
  final GameDate endedOn;
  final int firmCashAtStartCents;
  final int firmCashAtEndCents;
  final int holdingsAtStartCents;
  final int holdingsAtEndCents;

  /// Per-account standings (client book ids) at the era's
  /// opening — an account that joined inside the era stands at
  /// its joining standing — and at its close.
  final Map<String, int> bookStandingAtStart;
  final Map<String, int> bookStandingAtEnd;

  /// The accounts that opened and that closed inside the era.
  final List<String> accountsOpenedIDs;
  final List<String> accountsClosedIDs;
  final EraPooledSnapshot pooledAtStart;
  final EraPooledSnapshot pooledAtEnd;

  /// Every member the era's circle held at its close, met or
  /// standing.
  final List<ClosedCircleEntry> circleAtEnd;

  /// The warmth the era opened with and the warmth it handed
  /// on (Decision 90: reputation carries forward).
  final int? warmthCarriedIn;
  final int? warmthCarriedOut;

  /// The house at the era's close: the brokers on staff and
  /// the fixtures held, by name.
  final List<String> brokersOnStaffAtEnd;
  final List<String> fixturesHeldAtEnd;

  /// The bankruptcy judgments the era carried.
  final int bankruptciesInEra;

  /// The changeover's own record: the retiring head broker
  /// (null where the broker carried on), the departing
  /// assistant and the reason (Decision 39), and the names
  /// that opened the new era.
  final String? departedBrokerName;
  final String departedAssistantName;
  final String assistantDepartureReason;
  final String newBrokerName;
  final String newAssistantName;

  /// The venture feed frozen at the changeover: the holdings
  /// that stood open at the era's close, at their marks, in
  /// the Ledger's columns (the Ledger feed, ruled Dec 13,
  /// 2026). Empty where the era closed with no venture
  /// standing open — and on every record written before the
  /// feed was wired, which reads as the empty feed it is.
  final List<VentureFeedRow> ventureFeed;

  factory ClosedEraRecord.fromJson(Object? json) {
    final Map<String, dynamic> map = _asMap(json);
    return ClosedEraRecord(
      eraIndex: _intOr(map['eraIndex'], 1),
      startedOn: _dateOr(map['startedOn'], const GameDate(year: 1926, month: 1, day: 2)),
      endedOn: _dateOr(map['endedOn'], const GameDate(year: 1937, month: 1, day: 1)),
      firmCashAtStartCents: _intOr(map['firmCashAtStartCents'], 0),
      firmCashAtEndCents: _intOr(map['firmCashAtEndCents'], 0),
      holdingsAtStartCents: _intOr(map['holdingsAtStartCents'], 0),
      holdingsAtEndCents: _intOr(map['holdingsAtEndCents'], 0),
      bookStandingAtStart: _intMap(map['bookStandingAtStart']),
      bookStandingAtEnd: _intMap(map['bookStandingAtEnd']),
      accountsOpenedIDs: _stringList(map['accountsOpenedIDs']),
      accountsClosedIDs: _stringList(map['accountsClosedIDs']),
      pooledAtStart: EraPooledSnapshot.fromJson(map['pooledAtStart']),
      pooledAtEnd: EraPooledSnapshot.fromJson(map['pooledAtEnd']),
      circleAtEnd: <ClosedCircleEntry>[
        for (final Object? entry in _listOr(map['circleAtEnd']))
          ClosedCircleEntry.fromJson(entry),
      ],
      warmthCarriedIn: _nullableInt(map['warmthCarriedIn']),
      warmthCarriedOut: _nullableInt(map['warmthCarriedOut']),
      brokersOnStaffAtEnd: _stringList(map['brokersOnStaffAtEnd']),
      fixturesHeldAtEnd: _stringList(map['fixturesHeldAtEnd']),
      bankruptciesInEra: _intOr(map['bankruptciesInEra'], 0),
      departedBrokerName: _nullableString(map['departedBrokerName']),
      departedAssistantName: _stringOr(map['departedAssistantName'], ''),
      assistantDepartureReason: _stringOr(map['assistantDepartureReason'], ''),
      newBrokerName: _stringOr(map['newBrokerName'], ''),
      newAssistantName: _stringOr(map['newAssistantName'], ''),
      ventureFeed: <VentureFeedRow>[
        for (final Object? entry in _listOr(map['ventureFeed']))
          VentureFeedRow.fromJson(entry),
      ],
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'eraIndex': eraIndex,
    'startedOn': startedOn.toJson(),
    'endedOn': endedOn.toJson(),
    'firmCashAtStartCents': firmCashAtStartCents,
    'firmCashAtEndCents': firmCashAtEndCents,
    'holdingsAtStartCents': holdingsAtStartCents,
    'holdingsAtEndCents': holdingsAtEndCents,
    'bookStandingAtStart': bookStandingAtStart,
    'bookStandingAtEnd': bookStandingAtEnd,
    'accountsOpenedIDs': accountsOpenedIDs,
    'accountsClosedIDs': accountsClosedIDs,
    'pooledAtStart': pooledAtStart.toJson(),
    'pooledAtEnd': pooledAtEnd.toJson(),
    'circleAtEnd': <Object?>[
      for (final ClosedCircleEntry entry in circleAtEnd) entry.toJson(),
    ],
    'warmthCarriedIn': warmthCarriedIn,
    'warmthCarriedOut': warmthCarriedOut,
    'brokersOnStaffAtEnd': brokersOnStaffAtEnd,
    'fixturesHeldAtEnd': fixturesHeldAtEnd,
    'bankruptciesInEra': bankruptciesInEra,
    'departedBrokerName': departedBrokerName,
    'departedAssistantName': departedAssistantName,
    'assistantDepartureReason': assistantDepartureReason,
    'newBrokerName': newBrokerName,
    'newAssistantName': newAssistantName,
    'ventureFeed': <Object?>[
      for (final VentureFeedRow row in ventureFeed) row.toJson(),
    ],
  };
}

/// The firm's era record, kept per firm beside the firm save:
/// the era the firm stands in and its opening figures, the
/// changeover standing unjudged where one stands, the closed
/// eras, and the generations who have served.
class EraState {
  EraState({
    required this.eraIndex,
    required this.eraStartedOn,
    required this.firmCashAtStartCents,
    required this.holdingsValueAtStartCents,
    Map<String, int>? bookBaseline,
    List<String>? bookSeatedIDs,
    EraPooledSnapshot? pooledAtStart,
    Map<String, int>? circleBaseline,
    List<String>? circleSeatedIDs,
    this.warmthCarriedIn,
    this.pendingChangeover,
    List<ClosedEraRecord>? closedEras,
    List<BrokerGeneration>? generations,
    this.centuryCloseSeen = false,
  }) : bookBaseline = bookBaseline ?? <String, int>{},
       bookSeatedIDs = bookSeatedIDs ?? <String>[],
       pooledAtStart =
           pooledAtStart ??
           const EraPooledSnapshot(accountCount: 0, fundsCents: 0, standing: 0),
       circleBaseline = circleBaseline ?? <String, int>{},
       circleSeatedIDs = circleSeatedIDs ?? <String>[],
       closedEras = closedEras ?? <ClosedEraRecord>[],
       generations = generations ?? <BrokerGeneration>[];

  /// The era the firm stands in (the era of [eraStartedOn]).
  int eraIndex;

  /// The morning the current era opened for this firm: the
  /// founding morning for Era 1, the boundary morning for every
  /// era after. The boundary morning belongs to the new era —
  /// an account that opens or closes on it is the new era's.
  GameDate eraStartedOn;

  /// The firm's cash and holdings value on the era's opening
  /// morning, read from the living state at the era's seating.
  int firmCashAtStartCents;
  int holdingsValueAtStartCents;

  /// Per-account standings at first sight in this era: the
  /// seating snapshot for the accounts standing when the era
  /// opened, extended by the reconciliation with each account
  /// the era meets later, at the standing it arrived with.
  final Map<String, int> bookBaseline;

  /// The accounts standing when the era opened: an account in
  /// the book today that is not among them opened in this era.
  final List<String> bookSeatedIDs;

  /// The pooled book's snapshot at the era's opening.
  EraPooledSnapshot pooledAtStart;

  /// Per-member regards at first sight in this era, the
  /// circle's counterpart of [bookBaseline].
  final Map<String, int> circleBaseline;

  /// The members standing when the era opened.
  final List<String> circleSeatedIDs;

  /// The warmth the last era's circle handed this one
  /// (Decision 90), or null where no member of any earlier
  /// circle has yet left a regard to carry.
  int? warmthCarriedIn;

  /// The changeover standing unjudged, where the clock has
  /// crossed an era boundary.
  EraPending? pendingChangeover;

  /// Whether the century's close has been presented and
  /// taken (Decision 172): the close stands at December
  /// 2026's end, in Era 9's book, and no changeover follows
  /// it — the firm stands in its standing hands and the
  /// Legacy Report stands as the closing account. Written
  /// before the Era 9 build only as absent, which reads
  /// false.
  bool centuryCloseSeen;

  /// The eras this firm has closed, in order.
  final List<ClosedEraRecord> closedEras;

  /// The head brokers who have completed a tenure at this
  /// house, in order (Decision 46's record).
  final List<BrokerGeneration> generations;

  /// The span of the era the firm stands in.
  EraSpan get span => eraSpan(eraIndex);

  factory EraState.fromJson(Object? json) {
    final Map<String, dynamic> map = _asMap(json);
    return EraState(
      eraIndex: _intOr(map['eraIndex'], 1),
      eraStartedOn: _dateOr(map['eraStartedOn'], const GameDate(year: 1926, month: 1, day: 2)),
      firmCashAtStartCents: _intOr(map['firmCashAtStartCents'], 0),
      holdingsValueAtStartCents: _intOr(map['holdingsValueAtStartCents'], 0),
      bookBaseline: _intMap(map['bookBaseline']),
      bookSeatedIDs: _stringList(map['bookSeatedIDs']),
      pooledAtStart: EraPooledSnapshot.fromJson(map['pooledAtStart']),
      circleBaseline: _intMap(map['circleBaseline']),
      circleSeatedIDs: _stringList(map['circleSeatedIDs']),
      warmthCarriedIn: _nullableInt(map['warmthCarriedIn']),
      pendingChangeover: map['pendingChangeover'] == null
          ? null
          : EraPending.fromJson(map['pendingChangeover']),
      closedEras: <ClosedEraRecord>[
        for (final Object? entry in _listOr(map['closedEras']))
          ClosedEraRecord.fromJson(entry),
      ],
      generations: <BrokerGeneration>[
        for (final Object? entry in _listOr(map['generations']))
          BrokerGeneration.fromJson(entry),
      ],
      centuryCloseSeen: map['centuryCloseSeen'] == true,
    );
  }

  /// The record as it stands on disk: canonical JSON, the
  /// companions' own encoding.
  String encodeCanonical() => canonicalJsonEncode(toJson());

  Map<String, Object?> toJson() => <String, Object?>{
    'eraIndex': eraIndex,
    'eraStartedOn': eraStartedOn.toJson(),
    'firmCashAtStartCents': firmCashAtStartCents,
    'holdingsValueAtStartCents': holdingsValueAtStartCents,
    'bookBaseline': bookBaseline,
    'bookSeatedIDs': bookSeatedIDs,
    'pooledAtStart': pooledAtStart.toJson(),
    'circleBaseline': circleBaseline,
    'circleSeatedIDs': circleSeatedIDs,
    'warmthCarriedIn': warmthCarriedIn,
    'pendingChangeover': pendingChangeover?.toJson(),
    'closedEras': <Object?>[
      for (final ClosedEraRecord record in closedEras) record.toJson(),
    ],
    'generations': <Object?>[
      for (final BrokerGeneration generation in generations)
        generation.toJson(),
    ],
    'centuryCloseSeen': centuryCloseSeen,
  };
}

/// The last morning of the century: December 31, 2026,
/// Era 9's span's own end (Decision 172). The close stands
/// on the first morning after it.
const GameDate kCenturyCloseMorning = GameDate(
  year: 2026,
  month: 12,
  day: 31,
);

/// Whether the century's close stands reached for the
/// firm: it stands in Era 9 and the clock has passed the
/// century's last morning. No changeover is raised at the
/// close — Era 9 has no successor span — so the close
/// carries its own standing, presented once and recorded
/// on the era record (EraState.centuryCloseSeen).
bool centuryCloseReached(EraState era, GameDate today) {
  return era.eraIndex == 9 &&
      today.compareTo(kCenturyCloseMorning) > 0;
}

/// Seats a firm's era record on its opening morning: the era
/// of the morning, the firm's figures as they stand, the book
/// and the circle snapshotted as the baselines the card reads
/// then-and-now against.
EraState seedEraState({
  required GameEngine engine,
  required GameDate openedOn,
  ClientBookState? book,
  InnerCircleState? circle,
}) {
  final EraState era = EraState(
    eraIndex: eraForYear(openedOn.year).index,
    eraStartedOn: openedOn,
    firmCashAtStartCents: engine.firmPortfolio.cashCents,
    holdingsValueAtStartCents: firmHoldingsValueCents(engine, openedOn),
  );
  if (book != null) {
    for (final ClientAccountState account in book.clients) {
      if (account.closedOn == null) {
        era.bookBaseline[account.clientID] = account.standing;
        era.bookSeatedIDs.add(account.clientID);
      }
    }
    era.pooledAtStart = EraPooledSnapshot(
      accountCount: book.pooled.clientCount,
      fundsCents: book.pooled.combinedFundsCents,
      standing: book.pooled.standing,
    );
  }
  if (circle != null) {
    for (final CircleMemberState member in circle.members) {
      if (member.account.closedOn == null) {
        era.circleBaseline[member.investorID] = member.account.standing;
        era.circleSeatedIDs.add(member.investorID);
      }
    }
    era.warmthCarriedIn = circle.warmthCarried;
  }
  return era;
}

/// The era record's reconciliation, run last in the turn
/// chain (after the book, the tray, and the circle have
/// settled the morning): baselines are extended to any account
/// or member the era meets for the first time, at the standing
/// it arrived with, and a clock standing in a later era than
/// the record's sets the changeover standing — no step passes
/// the boundary unjudged, because the Advance control presents
/// a standing changeover instead of stepping.
void reconcileEraState({
  required EraState era,
  required GameEngine engine,
  ClientBookState? book,
  InnerCircleState? circle,
}) {
  if (book != null) {
    for (final ClientAccountState account in book.clients) {
      era.bookBaseline.putIfAbsent(account.clientID, () => account.standing);
    }
  }
  if (circle != null) {
    for (final CircleMemberState member in circle.members) {
      era.circleBaseline.putIfAbsent(
        member.investorID,
        () => member.account.standing,
      );
    }
  }
  if (era.pendingChangeover == null) {
    final GameDate today = engine.clock.currentDate;
    final EraSpan span = eraForYear(today.year);
    if (span.index > era.eraIndex) {
      era.pendingChangeover = EraPending(
        closedEraIndex: era.eraIndex,
        boundaryOn: today,
      );
    }
  }
}

Map<String, dynamic> _asMap(Object? json) {
  if (json is Map<String, dynamic>) {
    return json;
  }
  if (json is Map) {
    return json.map((Object? k, Object? v) => MapEntry('$k', v));
  }
  return <String, dynamic>{};
}

int _intOr(Object? value, int fallback) => value is num ? value.toInt() : fallback;

String _stringOr(Object? value, String fallback) =>
    value is String ? value : fallback;

int? _nullableInt(Object? value) => value is num ? value.toInt() : null;

String? _nullableString(Object? value) => value is String ? value : null;

GameDate _dateOr(Object? value, GameDate fallback) {
  if (value is Map) {
    try {
      return GameDate.fromJson(value);
    } catch (_) {
      return fallback;
    }
  }
  return fallback;
}

Map<String, int> _intMap(Object? value) {
  final Map<String, dynamic> map = _asMap(value);
  return <String, int>{
    for (final MapEntry<String, dynamic> entry in map.entries)
      entry.key: _intOr(entry.value, 0),
  };
}

List<String> _stringList(Object? value) {
  if (value is List) {
    return <String>[for (final Object? entry in value) '$entry'];
  }
  return <String>[];
}

List<Object?> _listOr(Object? value) {
  if (value is List) {
    return value;
  }
  return const <Object?>[];
}
