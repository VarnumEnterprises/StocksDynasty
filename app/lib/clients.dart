// Stocks Dynasty — the client book: the relationship desk, and
// each key client's own page.
//
// Decisions 43 and 44 (Gregory, Dec 6, 2026): the key clients
// are affectionate twists on famous people of the era, and
// tapping one opens their detail — who they are, what they like
// to invest in, their trust in the firm, and a mock biography
// retold from the real person's story, kindly, for learning as
// much as amusement. Decision 19 keeps the rest of the firm's
// clients as one POOLED book — an aggregate with one trust
// meter, never a crowd of invented persons — and Decision 98
// (Dec 8, 2026) makes this screen the relationship desk,
// integrated with Your Portfolio: a client's account stands in
// the portfolio's own presentation, with doors between a client
// and their positions, while the firm's money and the clients'
// money stay visibly distinct everywhere they appear together.
//
// The roster the desk is seeded from is the project research
// record (ERA1-PEOPLE-RESEARCH-2026-12-08-v1.md and its machine
// companion), carried here as a presentation file —
// assets/clients/era1-clients.json — derived from that record:
// names, spans, exits, control styles, and every fact in the
// biography segments stand in the record, and the segments are
// its notes cut at their dates, so a biography is always the
// biography AS OF the in-game date (the People Rulings' own
// rule, and the Fjord apology's standing example: the segment
// that carries it is dated July 1927 and does not exist on his
// page before that morning). The research file's apparatus —
// sources per claim, the excluded candidates, the unverified
// register — is not player-facing and is not carried past the
// derivation, the way the news deck's grounding notes are not
// carried past its parse.
//
// The book's growth follows the record. A firm opens with the
// starting position of its difficulty (Decision 18: five key
// clients in Classroom, three in Standard, two in Hardcore),
// seated in the roster's arrival order from the faces standing
// at the era open — for the settled six, their approved card
// order (Mockup 9). The rest of the era-open faces arrive one
// a month as the book grows, and a face whose span opens later
// (the Duke in December 1927, Mae Westbrook in April 1928,
// Amelia Airheart in June 1928) arrives on the morning its span
// opens. An account closes on the morning its span ends — a
// retirement, a death, a ruin, told plainly and kindly — and
// the book keeps the name and the record (Decision 90). The
// pooled book opens with its seeded aggregate, stated in the
// file as draft tuning in Decision 18's own standing.
//
// The state itself stands in lib/client_state.dart, persisted
// per firm under the save store's discipline (lib/saves.dart).
// What this build does NOT carry, stated plainly: no client
// order is placed and no commission is charged — client trading
// and the researched commission schedule are the builds that
// follow, and the drivers of the conduct law (Decision 94) land
// with them and with the message tray; the law itself, and each
// client's tempering of it, stand implemented in the state,
// exercised by the tests, waiting on their drivers. The inner
// circle of Decisions 84 to 90 has no accounts in this build —
// winning them is its own mechanic — and the desk's circle row
// stands ready in the design for the build that seats it.
// Staffing (Decision 34) likewise stands unbuilt: the mockup's
// brokers cell joins the summary strip when headcount exists.
//
// Accessibility, under the standing policy: every card and door
// carries its whole meaning in words — name, interest, trust in
// its word, and the meter behind a spoken figure — and trust is
// never carried by the meter's fill alone. Headers carry header
// semantics, and no surface here introduces animation.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'circle.dart';
import 'encyclopedia.dart';
import 'circle_state.dart';
import 'client_state.dart';
import 'company.dart';
import 'exchange_traded_funds.dart';
import 'index_fund.dart';
import 'index_levels.dart';
import 'online_channel.dart';
import 'founding.dart';
import 'technology.dart';
import 'house_state.dart';
import 'saves.dart';
import 'trading.dart' show formatFullDate;
import 'tray.dart';
import 'tray_state.dart';

/// The bundled client book file's asset path, as declared in
/// the app pubspec.
const String kClientBookAsset = 'assets/clients/era1-clients.json';

/// The Era 2 client file (the Era Transition build, Dec 13,
/// 2026): the book's second-era people — the nine carried
/// clients as full records under their Era 1 ids, and the
/// era's five new clients. Loaded with the Era 1 file and
/// merged into the one roster, the Era 2 record winning by
/// id: a carried client's span, exits, and life segments run
/// on into Era 2 exactly as the research carries them. The
/// opening counts, pooled seeds, and flavor stand Era 1's —
/// the book of Era 2 is the same book carried on.
const String kEra2ClientBookAsset = 'assets/clients/era2-clients.json';

/// The Era 3 client file (the Era 3 transition build, Dec
/// 14, 2026): the book's third-era people — the eleven
/// carried clients as full records under their standing ids,
/// and the era's five new clients. Loaded and merged on the
/// Era 2 terms, the Era 3 record winning by id.
const String kEra3ClientBookAsset = 'assets/clients/era3-clients.json';

/// The Era 4 client file (the Era 4 transition build, Dec
/// 14, 2026): the book's fourth-era people — the fourteen
/// carried clients as full records under their standing ids,
/// and the era's five new clients. Loaded and merged on the
/// Era 3 terms, the Era 4 record winning by id.
const String kEra4ClientBookAsset = 'assets/clients/era4-clients.json';

/// The Era 5 client file (the Era 5 transition build, Dec
/// 14, 2026): the book's fifth-era people — the fifteen
/// carried clients as full records under their standing ids,
/// and the era's five new clients. Loaded and merged on the
/// Era 4 terms, the Era 5 record winning by id.
const String kEra5ClientBookAsset = 'assets/clients/era5-clients.json';

/// The Era 6 client file (the Era 6 transition build, Dec
/// 16, 2026): the book's sixth-era people — the fourteen
/// carried clients as full records under their standing ids,
/// and the era's five new clients. Loaded and merged on the
/// Era 5 terms, the Era 6 record winning by id.
const String kEra6ClientBookAsset = 'assets/clients/era6-clients.json';

/// The Era 7 client file (the Era 7 transition build, Dec
/// 17, 2026): the book's seventh-era people — the nineteen
/// carried clients as full records under their standing ids,
/// and the era's five new clients. Loaded and merged on the
/// Era 6 terms, the Era 7 record winning by id.
const String kEra7ClientBookAsset = 'assets/clients/era7-clients.json';

/// The Era 8 client file (the Era 8 transition build, Dec
/// 18, 2026): the book's eighth-era people — the eighteen
/// carried clients as full records under their standing ids,
/// and the era's five new clients. Loaded and merged on the
/// Era 7 terms, the Era 8 record winning by id.
const String kEra8ClientBookAsset = 'assets/clients/era8-clients.json';

/// The Era 9 client file (the Era 9 transition build, Dec
/// 18, 2026): the book's ninth-era people — the nineteen
/// carried clients as full records under their standing
/// ids, none of them closing inside the era, and the
/// era's five new clients. Loaded and merged on the
/// Era 8 terms, the Era 9 record winning by id. The book
/// stands at twenty-four active names at the close, the
/// century's last roster.
const String kEra9ClientBookAsset = 'assets/clients/era9-clients.json';

/// The morning the client book's completed form stands:
/// January 1, 1988, Era 6's opening (Decision 147, Dec 16,
/// 2026) — two accounts per ordinary client, the
/// client-directed retirement account beside the advised
/// account, the retirement segment the pooled book's
/// largest from the era's opening.
const GameDate kRetirementSegmentFrom = GameDate(year: 1988, month: 1, day: 1);

/// The morning the self-directed share's rise begins to
/// stand in the segment's composition: 1992, as a trend and
/// never as a single morning (Decision 147).
const GameDate kRetirementSelfDirectedFrom = GameDate(
  year: 1992,
  month: 1,
  day: 1,
);

/// The morning the Roth account joins the segment: January
/// 1, 1998, and never before (Decision 147; the Taxpayer
/// Relief Act of 1997).
const GameDate kRothFrom = GameDate(year: 1998, month: 1, day: 1);

/// Whether the retirement segment's completed form stands
/// on [date]: from Era 6's opening.
bool retirementSegmentStanding(GameDate date) =>
    date.compareTo(kRetirementSegmentFrom) >= 0;

/// The retirement segment's statement for the pooled book's
/// summary (Decision 147): the segment the book's largest
/// from the era's opening, stated as furniture, every
/// proportion TUNING under the finding's own label; the
/// self-directed share rising from 1992 as a trend; the
/// Roth account joining on January 1, 1998 and never
/// before.
String retirementSegmentLine(GameDate date) {
  final StringBuffer line = StringBuffer(
    'The retirement money stands as the book\u2019s largest '
    'segment: for most clients the client-directed '
    'retirement account — at the employer\u2019s plan or its '
    'rollover home, in funds, increasingly index and '
    'balanced funds — is the larger account, and the one '
    'that arrived first, standing beside the advised '
    'account where the counsel lives.',
  );
  if (date.compareTo(kRetirementSelfDirectedFrom) >= 0) {
    line.write(
      ' The self-directed share of it has risen since '
      '1992, as a trend and never as a single morning.',
    );
  }
  if (date.compareTo(kRothFrom) >= 0) {
    line.write(
      ' The Roth account stands in the segment since '
      'January 1, 1998.',
    );
  }
  return line.toString();
}

/// The history line every account opens with, dated the morning
/// the client joined the book.
const String kClientJoinedLine = 'Became a client of the firm.';

/// The history line for an account that closes at the turn of
/// an era, where the record carries no plainer words of its own.
const String kClientEraCloseLine = 'The account closed at the turn of the era.';

/// How one key client does business with the firm (Decision
/// 20): the mix of all three styles, assigned per client — the
/// roster's researched assignment, in which a client's style is
/// part of the characterization (Alfred Sloane's written,
/// numbered instructions are a mandate in the man's own hand).
enum ClientControlStyle {
  mandate(
    'mandate',
    'Mandate',
    'The client sets the goals and the limits; the firm trades '
        'inside them.',
  ),
  discretionary(
    'discretionary',
    'Discretionary',
    'The firm trades on its own judgment; the client judges the '
        'results.',
  ),
  advisory(
    'advisory',
    'Advisory',
    'The client brings the trades; the firm advises and carries '
        'them out.',
  );

  const ClientControlStyle(this.storageName, this.label, this.explainer);

  /// The value written in the roster file.
  final String storageName;

  /// The style's name, as the detail page prints it.
  final String label;

  /// The style in one plain sentence (Decision 20's own terms).
  final String explainer;

  static ClientControlStyle fromStorageName(String name) {
    for (final ClientControlStyle value in ClientControlStyle.values) {
      if (value.storageName == name) {
        return value;
      }
    }
    throw FormatException('Unknown client control style: $name');
  }
}

/// One dated piece of a client's biography: the facts that stand
/// from its morning forward. The page prints every segment
/// dated on or before the in-game date and no other — the
/// biography as of the date, never a line early.
class ClientBioSegment {
  const ClientBioSegment({required this.from, required this.text});

  /// The first morning the segment may be shown.
  final GameDate from;

  /// The segment's text, in the house voice.
  final String text;
}

/// One key client of the era roster, as the client book file
/// carries them: the twist name, the span the record gives
/// them, and the presentation the screens read.
class ClientPerson {
  const ClientPerson({
    required this.id,
    required this.name,
    required this.pronoun,
    required this.investsIn,
    required this.controlStyle,
    required this.styleLine,
    required this.instructionLine,
    required this.temperament,
    required this.startingStanding,
    required this.spanStart,
    required this.spanEnd,
    required this.exitDate,
    required this.exitDateIsDay,
    required this.exitLine,
    required this.bioSegments,
  });

  /// The roster id, stable across eras of the file format.
  final String id;

  /// The twist name (Decision 43).
  final String name;

  /// The pronoun the record's biography speaks in: she or he.
  final String pronoun;

  /// What the client likes to invest in, in the card's own
  /// short form (Mockup 9).
  final String investsIn;

  /// The client's control style (Decision 20).
  final ClientControlStyle controlStyle;

  /// The style line of the detail page (Mockup 11's Her Style),
  /// compressed from the record.
  final String styleLine;

  /// The standing instruction the detail page prints, in the
  /// record's own facts.
  final String instructionLine;

  /// The temperament that tempers the conduct law (Decision 94).
  final ClientTemperament temperament;

  /// The standing the client opens with in a book they join at
  /// its opening, behind the word the card prints.
  final int startingStanding;

  /// The first month of the client's span in the era, as a date
  /// on its first day.
  final GameDate spanStart;

  /// The last month of the client's span, as a date on its
  /// first day.
  final GameDate spanEnd;

  /// The dated exit the record carries, where it carries one at
  /// day precision (a death) or month precision (a retirement):
  /// the account closes on that morning, or on the first
  /// morning after the exit month where the date is a month.
  final GameDate? exitDate;

  /// Whether the carried exit date stands at day precision.
  /// (A field rather than a derivation from the date, because a
  /// death on the first of a month would read as month
  /// precision from the date alone.)
  final bool exitDateIsDay;

  /// The closing words the detail page adds to the story when
  /// the account closes, where the record carries them.
  final String? exitLine;

  /// The biography, in dated segments.
  final List<ClientBioSegment> bioSegments;

  /// The morning the account closes: the exit date itself where
  /// the record gives a day, else the first morning after the
  /// exit month — or, where no exit stands in the record, the
  /// first morning after the span's last month.
  GameDate get closingDate {
    final GameDate? exit = exitDate;
    if (exit != null) {
      return exitDateIsDay ? exit : addMonths(exit, 1);
    }
    return addMonths(spanEnd, 1);
  }

  /// The biography as of [date]: every segment dated on or
  /// before it, in order.
  List<ClientBioSegment> bioAsOf(GameDate date) {
    return <ClientBioSegment>[
      for (final ClientBioSegment segment in bioSegments)
        if (segment.from <= date) segment,
    ];
  }

  /// The possessive the page's headings speak in: Her or His.
  String get possessiveHeading => pronoun == 'she' ? 'Her' : 'His';

  /// The possessive pronoun of the account note: hers or his.
  String get possessivePronoun => pronoun == 'she' ? 'hers' : 'his';

  /// The objective pronoun: her or him.
  String get objectivePronoun => pronoun == 'she' ? 'her' : 'him';
}

/// The pooled book's seeded opening, per difficulty: draft
/// tuning in Decision 18's standing, stated in the file.
class PooledSeed {
  const PooledSeed({
    required this.clientCount,
    required this.combinedFundsCents,
    required this.standing,
  });

  final int clientCount;
  final int combinedFundsCents;
  final int standing;
}

/// The whole era client book file: the roster in arrival order
/// (span opening, then the record's own order — for the settled
/// six, their approved card order), the opening counts of
/// Decision 18, and the pooled book's seeds and flavor.
class ClientRoster {
  const ClientRoster({
    required this.people,
    required this.openingCounts,
    required this.pooledSeeds,
    required this.pooledFlavor,
  });

  /// The key clients, in arrival order.
  final List<ClientPerson> people;

  /// Key clients seated at a founding, by difficulty name.
  final Map<String, int> openingCounts;

  /// The pooled book's opening, by difficulty name.
  final Map<String, PooledSeed> pooledSeeds;

  /// The pooled card's flavor line, from the research record:
  /// the kinds of households the book holds, naming no person.
  final String pooledFlavor;

  /// The roster record for [id], or null where the file carries
  /// none.
  ClientPerson? forClient(String id) {
    for (final ClientPerson person in people) {
      if (person.id == id) {
        return person;
      }
    }
    return null;
  }
}

/// A month-precision date from the file ("1926-01") as a
/// GameDate on its first day.
GameDate _monthDate(String text, String field) {
  final List<String> parts = text.split('-');
  if (parts.length != 2) {
    throw FormatException('Client book: $field is not a month: $text');
  }
  final int? year = int.tryParse(parts[0]);
  final int? month = int.tryParse(parts[1]);
  if (year == null || month == null || month < 1 || month > 12) {
    throw FormatException('Client book: $field is not a month: $text');
  }
  return GameDate(year: year, month: month, day: 1);
}

/// An exit date from the file: a month ("1935-06") or a full
/// date ("1935-08-15"), with the precision the record wrote.
({GameDate date, bool dayPrecision}) _exitDate(String text) {
  final List<String> parts = text.split('-');
  if (parts.length == 2) {
    return (date: _monthDate(text, 'exitDate'), dayPrecision: false);
  }
  if (parts.length == 3) {
    final int? year = int.tryParse(parts[0]);
    final int? month = int.tryParse(parts[1]);
    final int? day = int.tryParse(parts[2]);
    if (year == null ||
        month == null ||
        day == null ||
        month < 1 ||
        month > 12 ||
        day < 1 ||
        day > 31) {
      throw FormatException('Client book: exitDate is not a date: $text');
    }
    return (
      date: GameDate(year: year, month: month, day: day),
      dayPrecision: true,
    );
  }
  throw FormatException('Client book: exitDate is not a date: $text');
}

/// The date [months] months after [date], the day clamped to
/// the month it lands in. The book's growth reads it: the
/// era-open faces arrive one a month from the opening morning.
GameDate addMonths(GameDate date, int months) {
  final int total = date.year * 12 + (date.month - 1) + months;
  final int year = total ~/ 12;
  final int month = total % 12 + 1;
  const List<int> monthLengths = <int>[
    31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31,
  ];
  int length = monthLengths[month - 1];
  if (month == 2 && (year % 4 == 0 && (year % 100 != 0 || year % 400 == 0))) {
    length = 29;
  }
  final int day = date.day > length ? length : date.day;
  return GameDate(year: year, month: month, day: day);
}

/// The people of one client book file, parsed in the
/// roster parser's strict manner. The Era 1 file and the
/// Era 2 file share this one reading, so a carried client
/// stands in both files in exactly the same shape.
List<ClientPerson> _parseClientPeople(Map<String, Object?> decoded) {
  final Object? rawClients = decoded['clients'];
  if (rawClients is! List<Object?>) {
    throw const FormatException('Client book: the clients list is missing.');
  }
  final List<ClientPerson> people = <ClientPerson>[];
  for (final Object? entry in rawClients) {
    if (entry is! Map<String, Object?>) {
      throw const FormatException('Client book: a record is not a map.');
    }
    final Object? id = entry['id'];
    final Object? name = entry['name'];
    final Object? pronoun = entry['pronoun'];
    final Object? investsIn = entry['investsIn'];
    final Object? controlStyle = entry['controlStyle'];
    final Object? style = entry['style'];
    final Object? instruction = entry['instruction'];
    final Object? patience = entry['patience'];
    final Object? startingStanding = entry['startingStanding'];
    final Object? spanStart = entry['spanStart'];
    final Object? spanEnd = entry['spanEnd'];
    final Object? rawBio = entry['bio'];
    if (id is! String ||
        name is! String ||
        pronoun is! String ||
        investsIn is! String ||
        controlStyle is! String ||
        style is! String ||
        instruction is! String ||
        patience is! String ||
        startingStanding is! int ||
        spanStart is! String ||
        spanEnd is! String ||
        rawBio is! List<Object?>) {
      throw const FormatException(
        'Client book: a record is missing a field.',
      );
    }
    final List<ClientBioSegment> segments = <ClientBioSegment>[];
    for (final Object? rawSegment in rawBio) {
      if (rawSegment is! Map<String, Object?>) {
        throw const FormatException(
          'Client book: a biography segment is not a map.',
        );
      }
      final Object? from = rawSegment['from'];
      final Object? text = rawSegment['text'];
      if (from is! String || text is! String) {
        throw const FormatException(
          'Client book: a biography segment is missing a field.',
        );
      }
      segments.add(
        ClientBioSegment(from: _monthDate(from, 'bio.from'), text: text),
      );
    }
    final Object? rawExit = entry['exitDate'];
    final ({GameDate date, bool dayPrecision})? exit = rawExit == null
        ? null
        : _exitDate(rawExit as String);
    final Object? exitLine = entry['exitLine'];
    if (exitLine != null && exitLine is! String) {
      throw const FormatException('Client book: an exit line is not text.');
    }
    people.add(
      ClientPerson(
        id: id,
        name: name,
        pronoun: pronoun,
        investsIn: investsIn,
        controlStyle: ClientControlStyle.fromStorageName(controlStyle),
        styleLine: style,
        instructionLine: instruction,
        temperament: ClientTemperament.fromStorageName(patience),
        startingStanding: startingStanding,
        spanStart: _monthDate(spanStart, 'spanStart'),
        spanEnd: _monthDate(spanEnd, 'spanEnd'),
        exitDate: exit?.date,
        exitDateIsDay: exit?.dayPrecision ?? false,
        exitLine: exitLine as String?,
        bioSegments: segments,
      ),
    );
  }
  return people;
}

/// The people of the Era 2 client file: the file carries
/// people only — the opening counts, pooled seeds, and
/// flavor stand in the Era 1 file, whose book Era 2's book
/// is.
List<ClientPerson> parseClientPeople(String source) {
  final Object? decoded = jsonDecode(source);
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('Client book: the file is not a map.');
  }
  return _parseClientPeople(decoded);
}

/// Parses the bundled client book file. The parser is strict in
/// the descriptions parser's manner: a bundled asset that does
/// not parse is a build fault, and the founding gate says so
/// plainly rather than opening a firm on a broken file.
ClientRoster parseClientRoster(String source) {
  final Object? decoded = jsonDecode(source);
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('Client book: the file is not a map.');
  }
  final List<ClientPerson> people = _parseClientPeople(decoded);
  final Object? rawCounts = decoded['openingCounts'];
  if (rawCounts is! Map<String, Object?>) {
    throw const FormatException(
      'Client book: the opening counts are missing.',
    );
  }
  final Map<String, int> openingCounts = <String, int>{};
  for (final MapEntry<String, Object?> entry in rawCounts.entries) {
    final Object? value = entry.value;
    if (value is! int) {
      throw const FormatException(
        'Client book: an opening count is not a figure.',
      );
    }
    openingCounts[entry.key] = value;
  }
  final Object? rawSeeds = decoded['pooledSeeds'];
  if (rawSeeds is! Map<String, Object?>) {
    throw const FormatException('Client book: the pooled seeds are missing.');
  }
  final Map<String, PooledSeed> pooledSeeds = <String, PooledSeed>{};
  for (final MapEntry<String, Object?> entry in rawSeeds.entries) {
    final Object? seed = entry.value;
    if (seed is! Map<String, Object?>) {
      throw const FormatException('Client book: a pooled seed is not a map.');
    }
    final Object? count = seed['clientCount'];
    final Object? funds = seed['combinedFundsCents'];
    final Object? standing = seed['standing'];
    if (count is! int || funds is! int || standing is! int) {
      throw const FormatException(
        'Client book: a pooled seed is missing a figure.',
      );
    }
    pooledSeeds[entry.key] = PooledSeed(
      clientCount: count,
      combinedFundsCents: funds,
      standing: standing,
    );
  }
  final Object? flavor = decoded['pooledFlavor'];
  if (flavor is! String) {
    throw const FormatException(
      'Client book: the pooled flavor line is missing.',
    );
  }
  return ClientRoster(
    people: people,
    openingCounts: openingCounts,
    pooledSeeds: pooledSeeds,
    pooledFlavor: flavor,
  );
}

ClientRoster? _clientRoster;
Future<ClientRoster>? _clientRosterLoad;

/// The one load of the bundled client book file, shared by the
/// founding gate and every client page, in the descriptions
/// loader's manner: the parsed file is kept for the length of
/// the run. A failed load is not kept — the next founding tries
/// again, and the gate's dialog has already said the firm
/// cannot open.
Future<ClientRoster> loadClientRoster() {
  final ClientRoster? ready = _clientRoster;
  if (ready != null) {
    return Future<ClientRoster>.value(ready);
  }
  final Future<ClientRoster>? inFlight = _clientRosterLoad;
  if (inFlight != null) {
    return inFlight;
  }
  final Future<ClientRoster> load = () async {
    final String text = await rootBundle.loadString(kClientBookAsset);
    final ClientRoster parsed = parseClientRoster(text);
    final String era2Text = await rootBundle.loadString(
      kEra2ClientBookAsset,
    );
    final String era3Text = await rootBundle.loadString(
      kEra3ClientBookAsset,
    );
    final String era4Text = await rootBundle.loadString(
      kEra4ClientBookAsset,
    );
    final String era5Text = await rootBundle.loadString(
      kEra5ClientBookAsset,
    );
    final String era6Text = await rootBundle.loadString(
      kEra6ClientBookAsset,
    );
    final String era7Text = await rootBundle.loadString(
      kEra7ClientBookAsset,
    );
    final String era8Text = await rootBundle.loadString(
      kEra8ClientBookAsset,
    );
    final String era9Text = await rootBundle.loadString(
      kEra9ClientBookAsset,
    );
    final List<ClientPerson> people = List<ClientPerson>.of(parsed.people);
    for (final String eraText in <String>[
      era2Text,
      era3Text,
      era4Text,
      era5Text,
      era6Text,
      era7Text,
      era8Text,
      era9Text,
    ]) {
      for (final ClientPerson person in parseClientPeople(eraText)) {
        final int index = people.indexWhere(
          (ClientPerson standing) => standing.id == person.id,
        );
        if (index >= 0) {
          people[index] = person;
        } else {
          people.add(person);
        }
      }
    }
    final ClientRoster merged = ClientRoster(
      people: people,
      openingCounts: parsed.openingCounts,
      pooledSeeds: parsed.pooledSeeds,
      pooledFlavor: parsed.pooledFlavor,
    );
    _clientRoster = merged;
    return merged;
  }();
  _clientRosterLoad = load;
  unawaited(
    load.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        if (identical(_clientRosterLoad, load)) {
          _clientRosterLoad = null;
        }
      },
    ),
  );
  return load;
}

/// The morning a roster client arrives in a book opened on
/// [openedOn] under [difficulty]: the opening faces arrive on
/// the opening morning itself; a face whose span opens later
/// arrives on its span's first morning; the rest of the
/// era-open faces arrive one a month, in arrival order, as the
/// book grows. [openingIDs] and [remainderIndex] are the two
/// facts of the roster walk the caller computes once.
GameDate _arrivalDate(
  ClientPerson person, {
  required GameDate openedOn,
  required Set<String> openingIDs,
  required int remainderIndex,
}) {
  if (openingIDs.contains(person.id)) {
    return openedOn;
  }
  if (person.spanStart > openedOn) {
    return person.spanStart;
  }
  return addMonths(openedOn, remainderIndex);
}

/// The opening faces of a book: the first faces in arrival
/// order whose spans stand open on the opening morning, as many
/// as the difficulty seats (Decision 18).
Set<String> _openingIDs(
  ClientRoster roster,
  String difficulty,
  GameDate openedOn,
) {
  final int count = roster.openingCounts[difficulty] ?? 0;
  final Set<String> ids = <String>{};
  for (final ClientPerson person in roster.people) {
    if (ids.length >= count) {
      break;
    }
    if (person.spanStart <= openedOn) {
      ids.add(person.id);
    }
  }
  return ids;
}

/// The cash a key client's account is seated with, in cents
/// (the playthrough fix build): a key account opens with
/// money of its own, on the client book's own scale — the
/// pooled book's seeded fund for one pooled client, read
/// from the roster's own seed for the book's difficulty,
/// taken ten times over. TUNING: the multiple is a design
/// figure, set here — ten times the pooled client's fund
/// (the Era 1 seeds carry $300 to a pooled client at every
/// difficulty, so a key account opens with $3,000), a sum
/// that works an ordinary round lot of the era's names at
/// the desk without standing near the inner circle's seated
/// fortunes, which are the circle's own scale and not this
/// book's. Where a seed carries no pooled clients to read
/// the scale from, the figure stands at the fallback below.
/// The money is the client's, in the client's name, from
/// the account's first morning (Decision 98's wall stands
/// entire: it is never the firm's).
const int kKeyClientSeatCashMultiple = 10;

/// The seat cash where no pooled seed stands to read the
/// book's scale from, in cents: $3,000, the figure the
/// seeded books produce.
const int kKeyClientSeatCashFallbackCents = 300000;

/// The seat cash for one key account of a book, read from
/// the roster's pooled seed for the book's difficulty: the
/// book's own per-client fund, taken at the multiple above.
int keyClientSeatCashCents(ClientRoster roster, String difficulty) {
  final PooledSeed? seed = roster.pooledSeeds[difficulty];
  if (seed == null || seed.clientCount <= 0) {
    return kKeyClientSeatCashFallbackCents;
  }
  final int perClientCents = seed.combinedFundsCents ~/ seed.clientCount;
  if (perClientCents <= 0) {
    return kKeyClientSeatCashFallbackCents;
  }
  return perClientCents * kKeyClientSeatCashMultiple;
}

/// Seats a new firm's book (Decision 18): the opening faces
/// joined on the opening morning at their starting standing,
/// each with its own cash in its account (the playthrough
/// fix build), and the pooled book at its seeded aggregate.
ClientBookState seedClientBook({
  required ClientRoster roster,
  required Difficulty difficulty,
  required GameDate openedOn,
}) {
  final Set<String> opening = _openingIDs(
    roster,
    difficulty.rawValue,
    openedOn,
  );
  final int seatCashCents = keyClientSeatCashCents(
    roster,
    difficulty.rawValue,
  );
  final List<ClientAccountState> accounts = <ClientAccountState>[];
  for (final ClientPerson person in roster.people) {
    if (!opening.contains(person.id)) {
      continue;
    }
    accounts.add(
      ClientAccountState(
        clientID: person.id,
        joinedOn: openedOn,
        standing: person.startingStanding,
        cashCents: seatCashCents,
        history: <ClientHistoryEntry>[
          ClientHistoryEntry(date: openedOn, text: kClientJoinedLine),
        ],
      ),
    );
  }
  final PooledSeed seed =
      roster.pooledSeeds[difficulty.rawValue] ??
      const PooledSeed(clientCount: 0, combinedFundsCents: 0, standing: 60);
  return ClientBookState(
    openedOn: openedOn,
    difficulty: difficulty.rawValue,
    clients: accounts,
    pooled: PooledBookState(
      clientCount: seed.clientCount,
      combinedFundsCents: seed.combinedFundsCents,
      standing: seed.standing,
    ),
    // The accounts' settlements stand read from the opening
    // morning (the playthrough fix build): nothing behind
    // the founding is ever settled into an account.
    accountsSettledThrough: openedOn,
  );
}

/// Brings one firm's book forward to [today]: faces whose
/// arrival morning has come join the book, and accounts whose
/// closing morning has come close, each with its dated line in
/// the history. Idempotent — a book already standing at [today]
/// does not change — and returns whether anything moved, so a
/// caller can tell a growth from a rest. The reconciliation is
/// the book's whole clock discipline: nothing joins before its
/// morning and nothing closes before its own, so no screen can
/// show a face or a fact ahead of its date.
bool reconcileClientBook(
  ClientBookState book,
  ClientRoster roster,
  GameDate today,
) {
  bool changed = false;
  final Set<String> opening = _openingIDs(
    roster,
    book.difficulty,
    book.openedOn,
  );
  int remainder = 0;
  for (final ClientPerson person in roster.people) {
    final bool isOpening = opening.contains(person.id);
    if (!isOpening && person.spanStart <= book.openedOn) {
      remainder += 1;
    }
    final ClientAccountState? account = book.accountFor(person.id);
    if (account == null) {
      final GameDate arrival = _arrivalDate(
        person,
        openedOn: book.openedOn,
        openingIDs: opening,
        remainderIndex: remainder,
      );
      if (today >= arrival && today < person.closingDate) {
        book.clients.add(
          ClientAccountState(
            clientID: person.id,
            joinedOn: arrival,
            standing: person.startingStanding,
            cashCents: keyClientSeatCashCents(roster, book.difficulty),
            history: <ClientHistoryEntry>[
              ClientHistoryEntry(date: arrival, text: kClientJoinedLine),
            ],
          ),
        );
        changed = true;
      }
      continue;
    }
    if (!account.isClosed && today >= person.closingDate) {
      account.closedOn = person.closingDate;
      account.history.add(
        ClientHistoryEntry(
          date: person.closingDate,
          text: person.exitLine ?? kClientEraCloseLine,
        ),
      );
      changed = true;
    }
  }
  return changed;
}

/// The trust meter of the approved cards: a row of segments,
/// filled to the standing. The meter never stands alone — every
/// place it appears, the standing's word stands beside it, and
/// the semantics carry the whole statement.
class TrustMeter extends StatelessWidget {
  const TrustMeter({super.key, required this.standing, required this.segments});

  final int standing;
  final int segments;

  @override
  Widget build(BuildContext context) {
    final int filled = (standing * segments / 100).round().clamp(0, segments);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < segments; i++)
          Container(
            width: 18,
            height: 12,
            margin: EdgeInsets.only(right: i == segments - 1 ? 0 : 3),
            decoration: BoxDecoration(
              // The fill is the deep brass of Decision 106:
              // the bright brass reads under the floor
              // against the unfilled segments beside it.
              color: i < filled ? kBrassDeep : Colors.transparent,
              border: Border.all(
                color: kInkBrown.withValues(alpha: 0.65),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }
}

/// A client's medallion: the initials of the twist name in a
/// brass-ringed navy circle — an original mark, not a likeness
/// (Decision 43: the portraits are original characters; their
/// painted forms are the art pass's work, and the medallion
/// carries the card until then).
class ClientMedallion extends StatelessWidget {
  const ClientMedallion({super.key, required this.name, this.size = 54});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final List<String> words = name.split(' ');
    final String initials = words.length == 1
        ? words.first.substring(0, 1)
        : '${words.first.substring(0, 1)}${words.last.substring(0, 1)}';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: kBrandNavy,
        shape: BoxShape.circle,
        border: Border.all(color: kBrassGold, width: 2),
      ),
      child: Center(
        child: Text(
          initials,
          style: brandSerif(
            fontSize: size * 0.38,
            color: kPaperCream,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// A section heading of the client pages, in the portfolio's
/// form: navy serif with header semantics.
class _ClientSectionHeading extends StatelessWidget {
  const _ClientSectionHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: brandSerif(
          fontSize: 22,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// The relationship desk (Mockup 9 v2, Decision 98): the book
/// of one firm — its key clients as their cards, its pooled
/// book as the one summary card, and over both the money band
/// that keeps the two purses distinct.
class ClientBookPage extends StatefulWidget {
  const ClientBookPage({super.key, required this.session});

  /// The open firm's session: the engine the band reads, and
  /// the client book standing behind it (lib/saves.dart).
  final FirmSession session;

  @override
  State<ClientBookPage> createState() => _ClientBookPageState();
}

class _ClientBookPageState extends State<ClientBookPage> {
  FirmSession get _session => widget.session;
  GameEngine get _engine => widget.session.engine;
  GameDate get _today => _engine.clock.currentDate;

  ClientRoster? _roster;
  CircleRoster? _circleRoster;

  @override
  void initState() {
    super.initState();
    _session.onSaveError = (String message) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    };
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final ClientRoster roster = await loadClientRoster();
      final ClientBookState? book = _session.clientBook;
      if (book != null) {
        reconcileClientBook(book, roster, _today);
      }
      // The tray reconciles beside the book (the tray build):
      // the door below states its unread count, and the count
      // should stand at the morning the page opened on.
      try {
        await reconcileSessionTray(_session);
      } catch (_) {
        // The tray states its own standing on its own page.
      }
      // The circle reconciles beside the tray (the inner
      // circle build): the row below states who stands in it,
      // and the statement should stand at the morning the page
      // opened on.
      try {
        _circleRoster = await loadCircleRoster();
        await reconcileSessionCircle(_session);
      } catch (_) {
        // The circle states its own standing on its own page.
      }
      if (mounted) {
        setState(() {
          _roster = roster;
        });
      }
    } catch (_) {
      // The founding gate proved the file in this run, and a
      // restore warms it; a load that nevertheless fails leaves
      // the page at its reading line rather than inventing a
      // book.
    }
  }

  void _openTray() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return MessageTrayPage(session: _session);
        },
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void _openCircle() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return InnerCirclePage(session: _session);
        },
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void _openClient(String clientID) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return ClientDetailPage(session: _session, clientID: clientID);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'Your Clients',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: _body(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    final ClientRoster? roster = _roster;
    final ClientBookState? book = _session.clientBook;
    if (roster == null || book == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Text(
          'Reading the client book…',
          textAlign: TextAlign.center,
          style: brandSerif(fontSize: 17, color: kInkBrown),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'In-Game Date • ${formatMonthYear(_today)}',
          textAlign: TextAlign.center,
          style: brandSerif(
            fontSize: 14,
            color: kInkBrown.withValues(alpha: 0.8),
            letterSpacing: 2.5,
          ),
        ),
        const SizedBox(height: 16),
        _moneyBand(book),
        const SizedBox(height: 12),
        Text(
          'Client funds belong to the clients. The firm holds '
          'them and trades with them only as each client allows; '
          'they are never the money of the firm.',
          textAlign: TextAlign.center,
          style: brandSerif(
            fontSize: 14.5,
            color: kInkBrown.withValues(alpha: 0.85),
            height: 1.45,
          ),
        ),
        const SizedBox(height: 18),
        AdvanceControl(
          session: _session,
          paperBackLabel: 'Back to Your Clients',
          onChanged: () {
            // A step may have brought a face to the book or
            // closed an account: the book reconciles to the new
            // morning before the page reads it again. The
            // session's own turn observer reconciles ahead of
            // the save; this one keeps the page itself current.
            reconcileClientBook(book, roster, _today);
            if (mounted) {
              setState(() {});
            }
          },
        ),
        const SizedBox(height: 24),
        _summaryStrip(book),
        const SizedBox(height: 28),
        const _ClientSectionHeading('The Inner Circle'),
        const SizedBox(height: 12),
        _circleRow(),
        const SizedBox(height: 14),
        Center(
          child: DeskPlaque(
            label: 'The Inner Circle',
            width: 300,
            onPressed: _openCircle,
          ),
        ),
        const SizedBox(height: 28),
        const _ClientSectionHeading('Key Clients'),
        const SizedBox(height: 12),
        if (book.clients.isEmpty)
          Text(
            'No key clients stand in the book yet.',
            style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
          )
        else
          _cardGrid(book, roster),
        const SizedBox(height: 28),
        const _ClientSectionHeading('Pooled Clients'),
        const SizedBox(height: 12),
        _pooledCard(book, roster),
        const SizedBox(height: 28),
        Center(
          child: DeskPlaque(
            label: 'The Message Tray',
            width: 300,
            onPressed: _openTray,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          trayUnreadLine(_session.messageTray),
          textAlign: TextAlign.center,
          style: brandSerif(fontSize: 14, color: kInkBrown),
        ),
        const SizedBox(height: 20),
        Center(
          child: DeskPlaque(
            label: 'Back to Office',
            width: 300,
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
      ],
    );
  }

  /// The circle's row on the desk (Decision 98: the inner
  /// circle stands in its own row above the key clients): who
  /// stands in it and at what regard, in the circle's words —
  /// or the plain statement that no member stands with the
  /// firm yet, the circle being won in play.
  Widget _circleRow() {
    final InnerCircleState? circle = _session.circle;
    final CircleRoster? circleRoster = _circleRoster;
    if (circle == null || circleRoster == null) {
      return Text(
        'The circle is read on its own page.',
        style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
      );
    }
    final List<CircleMemberState> open = circle.openMembers;
    if (open.isEmpty) {
      return Text(
        'No member of the circle stands with the firm yet. The '
        'circle is won by standing and by introduction, on the '
        'terms each investor states.',
        style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
      );
    }
    final List<String> lines = <String>[
      for (final CircleMemberState member in open)
        '${circleRoster.forInvestor(member.investorID)?.name ?? member.investorID}'
            ' — ${circleRegardWord(member.account.standing)}',
    ];
    return Text(
      lines.join('\n'),
      style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
    );
  }

  /// The money band: the two purses side by side, each under
  /// its own name — the firm's own cash from the engine, and
  /// the client money the book holds — so the distinction
  /// Decision 98 rules stands at the head of the desk.
  Widget _moneyBand(ClientBookState book) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: kBrassGold, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _figureCell(
              'Firm Cash',
              formatCents(_engine.firmPortfolio.cashCents),
            ),
          ),
          Container(width: 1.5, height: 44, color: kBrassGold),
          Expanded(
            child: _figureCell(
              'Client Funds Held',
              formatCents(book.clientCashHeldCents),
            ),
          ),
        ],
      ),
    );
  }

  Widget _figureCell(String label, String value) {
    return Column(
      children: <Widget>[
        Text(
          label,
          textAlign: TextAlign.center,
          style: brandSerif(
            fontSize: 13,
            color: kInkBrown.withValues(alpha: 0.75),
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          textAlign: TextAlign.center,
          style: brandSerif(
            fontSize: 21,
            color: kInkBrown,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  /// The mockup's summary strip, carrying the counts the state
  /// supports: key clients standing in the book, the pooled
  /// book's count, and — since the house economics build seated
  /// the roster (Decision 93) — the brokers on staff beside
  /// them: the book is served by the brokers the firm pays,
  /// and the count stands where the desk can see it. The full
  /// staffing surfaces remain the staffing build's (Decision
  /// 34); the count is this page's.
  Widget _summaryStrip(ClientBookState book) {
    final int? brokersOnStaff = _session.house?.brokers.length;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: kInkBrown.withValues(alpha: 0.45),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _figureCell('Key Clients', '${book.clients.length}'),
          ),
          Container(
            width: 1,
            height: 40,
            color: kInkBrown.withValues(alpha: 0.45),
          ),
          Expanded(
            child: _figureCell(
              'Pooled Clients',
              '${book.pooled.clientCount}',
            ),
          ),
          if (brokersOnStaff != null) ...<Widget>[
            Container(
              width: 1,
              height: 40,
              color: kInkBrown.withValues(alpha: 0.45),
            ),
            Expanded(
              child: _figureCell('Brokers on Staff', '$brokersOnStaff'),
            ),
          ],
        ],
      ),
    );
  }

  /// The key clients' cards, two abreast where the window
  /// allows (Mockup 9's arrangement), one abreast where it does
  /// not. A card is one door: its whole face opens the client's
  /// page, and its semantics state the whole card.
  Widget _cardGrid(ClientBookState book, ClientRoster roster) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = constraints.maxWidth >= 700 ? 2 : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: columns == 2 ? 2.55 : 2.9,
          ),
          itemCount: book.clients.length,
          itemBuilder: (BuildContext context, int index) {
            final ClientAccountState account = book.clients[index];
            final ClientPerson? person = roster.forClient(account.clientID);
            if (person == null) {
              return const SizedBox.shrink();
            }
            return _clientCard(account, person);
          },
        );
      },
    );
  }

  Widget _clientCard(ClientAccountState account, ClientPerson person) {
    final String standingWord = clientStandingWord(account.standing);
    final String statement = account.isClosed
        ? '${person.name}. Invests in ${person.investsIn}. '
              'Account closed ${formatMonthYear(account.closedOn!)}. '
              'Open the client page.'
        : '${person.name}. Invests in ${person.investsIn}. '
              'Trust $standingWord. Open the client page.';
    return Semantics(
      button: true,
      label: statement,
      onTap: () {
        _openClient(person.id);
      },
      child: ExcludeSemantics(
        child: InkWell(
          onTap: () {
            _openClient(person.id);
          },
          borderRadius: BorderRadius.circular(6),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFBF5E3),
              border: Border.all(color: kBrassGold, width: 1.5),
              borderRadius: BorderRadius.circular(6),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: <Widget>[
                ClientMedallion(name: person.name),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        person.name,
                        maxLines: 1,
                        style: brandSerif(
                          fontSize: 20,
                          color: kInkBrown,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Invests in: ${person.investsIn}',
                        maxLines: 1,
                        style: brandSerif(fontSize: 15, color: kInkBrown),
                      ),
                      const SizedBox(height: 6),
                      if (account.isClosed)
                        Text(
                          'Account Closed • '
                          '${formatMonthYear(account.closedOn!)}',
                          style: brandSerif(
                            fontSize: 14.5,
                            color: kEraDeepRust,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      else
                        Row(
                          children: <Widget>[
                            Text(
                              'Trust:',
                              style: brandSerif(
                                fontSize: 14.5,
                                color: kInkBrown,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            TrustMeter(standing: account.standing, segments: 5),
                            const SizedBox(width: 8),
                            Text(
                              standingWord,
                              style: brandSerif(
                                fontSize: 14.5,
                                color: kInkBrown,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The pooled book's one summary card (Decision 44): the
  /// count investing together, the combined funds, the one
  /// trust meter, and the record's flavor line. The card is not
  /// a door — the pooled book is a book, not a person, and it
  /// has no page.
  Widget _pooledCard(ClientBookState book, ClientRoster roster) {
    final PooledBookState pooled = book.pooled;
    final String standingWord = clientStandingWord(pooled.standing);
    return Semantics(
      label:
          'Pooled clients. ${pooled.clientCount} clients investing '
          'together. Combined funds '
          '${formatCents(pooled.combinedFundsCents)}. Trust '
          '$standingWord.',
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFBF5E3),
          border: Border.all(color: kBrassGold, width: 1.5),
          borderRadius: BorderRadius.circular(6),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '${pooled.clientCount} clients investing together',
              style: brandSerif(
                fontSize: 19,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Combined Funds ${formatCents(pooled.combinedFundsCents)}',
              style: brandSerif(fontSize: 17, color: kInkBrown),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Text(
                  'Trust:',
                  style: brandSerif(
                    fontSize: 14.5,
                    color: kInkBrown,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                TrustMeter(standing: pooled.standing, segments: 5),
                const SizedBox(width: 8),
                Text(
                  standingWord,
                  style: brandSerif(
                    fontSize: 14.5,
                    color: kInkBrown,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              roster.pooledFlavor,
              style: brandSerif(
                fontSize: 14.5,
                color: kInkBrown.withValues(alpha: 0.85),
                height: 1.45,
              ),
            ),
            // The retirement segment (Decision 147): the
            // pooled book's largest segment from Era 6's
            // opening, stated as furniture.
            if (retirementSegmentStanding(_today)) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                retirementSegmentLine(_today),
                style: brandSerif(
                  fontSize: 14.5,
                  color: kInkBrown.withValues(alpha: 0.85),
                  height: 1.45,
                ),
              ),
            ],
            // The wire (Decision 146): the book's wire share
            // stated from 1996, client-book mechanics under
            // label — and only while a connection stands in
            // the office for the wire to run on (Decision
            // 189).
            if (wireStandingLine(_today) != null &&
                wireConnectionHeld(_session.house)) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                wireStandingLine(_today)!,
                style: brandSerif(
                  fontSize: 14.5,
                  color: kInkBrown.withValues(alpha: 0.85),
                  height: 1.45,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One key client's own page (Mockup 11, Decisions 44 and 98):
/// the story as of the in-game date, the style, the standing
/// and what has been moving it, the standing instructions, and
/// the account — its cash and holdings in the portfolio's own
/// presentation, under the plain statement that the money is
/// the client's.
class ClientDetailPage extends StatefulWidget {
  const ClientDetailPage({
    super.key,
    required this.session,
    required this.clientID,
  });

  final FirmSession session;
  final String clientID;

  @override
  State<ClientDetailPage> createState() => _ClientDetailPageState();
}

class _ClientDetailPageState extends State<ClientDetailPage> {
  FirmSession get _session => widget.session;
  GameEngine get _engine => widget.session.engine;
  GameDate get _today => _engine.clock.currentDate;

  ClientRoster? _roster;
  IndexLevels? _levels;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    unawaited(_loadLevels());
  }

  /// Loads the true index series for the fund panel's
  /// standings, apart from the page's own load: the panel
  /// states the funds named and unpriced until the series
  /// stands, and a failed load leaves them so.
  Future<void> _loadLevels() async {
    try {
      final IndexLevels levels = await loadIndexLevels();
      if (mounted) {
        setState(() {
          _levels = levels;
        });
      }
    } catch (_) {
      // The panel states the series' absence plainly.
    }
  }

  Future<void> _load() async {
    try {
      final ClientRoster roster = await loadClientRoster();
      final ClientBookState? book = _session.clientBook;
      if (book != null) {
        reconcileClientBook(book, roster, _today);
      }
      // The tray reconciles beside the book, so the
      // correspondence panel below reads the client's letters
      // as they stand this morning.
      try {
        await reconcileSessionTray(_session);
      } catch (_) {
        // The panel states the tray's standing plainly.
      }
      if (mounted) {
        setState(() {
          _roster = roster;
        });
      }
    } catch (_) {
      // As on the book page: a failed load leaves the reading
      // line standing rather than an invented client.
    }
  }

  @override
  Widget build(BuildContext context) {
    final ClientRoster? roster = _roster;
    final ClientPerson? person = roster?.forClient(widget.clientID);
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          person?.name ?? 'Client',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 28,
                ),
                child: _body(roster, person),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(ClientRoster? roster, ClientPerson? person) {
    final ClientBookState? book = _session.clientBook;
    final ClientAccountState? account = (book == null || person == null)
        ? null
        : book.accountFor(person.id);
    if (roster == null || person == null || account == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Text(
          'Reading the client page…',
          textAlign: TextAlign.center,
          style: brandSerif(fontSize: 17, color: kInkBrown),
        ),
      );
    }
    final String standingWord = clientStandingWord(account.standing);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            person.name,
            textAlign: TextAlign.center,
            style: brandSerif(
              fontSize: 30,
              color: kBrandNavy,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(child: ClientMedallion(name: person.name, size: 76)),
        const SizedBox(height: 12),
        // The first layer of the two-layer rule (Decision
        // 107), stood here by the 0.16.x audit (Decision 251).
        const InMomentHelpLine(
          'This page is the client\u2019s own account, held apart '
          'from the firm\u2019s money entire. What the client holds '
          'and how the client stands with the firm stand below.',
        ),
        const SizedBox(height: 20),
        _panel(
          children: <Widget>[
            Text(
              'Invests in:',
              style: brandSerif(
                fontSize: 14,
                color: kInkBrown.withValues(alpha: 0.75),
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              person.investsIn,
              style: brandSerif(
                fontSize: 22,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${person.controlStyle.label} Client',
              style: brandSerif(
                fontSize: 16,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              person.controlStyle.explainer,
              style: brandSerif(fontSize: 15, color: kInkBrown, height: 1.45),
            ),
            const SizedBox(height: 12),
            Semantics(
              label:
                  'Trust meter: $standingWord, ${account.standing} of '
                  '100.',
              child: Row(
                children: <Widget>[
                  Text(
                    'Trust Meter:',
                    style: brandSerif(
                      fontSize: 15.5,
                      color: kInkBrown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 10),
                  TrustMeter(standing: account.standing, segments: 10),
                  const SizedBox(width: 10),
                  Text(
                    standingWord,
                    style: brandSerif(
                      fontSize: 15.5,
                      color: kInkBrown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (account.isClosed) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                'Account Closed • ${formatMonthYear(account.closedOn!)}',
                style: brandSerif(
                  fontSize: 15.5,
                  color: kEraDeepRust,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        _panel(
          children: <Widget>[
            _panelHeading('${person.possessiveHeading} Story'),
            for (final ClientBioSegment segment in person.bioAsOf(_today))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  segment.text,
                  style: brandSerif(
                    fontSize: 16,
                    color: kInkBrown,
                    height: 1.55,
                  ),
                ),
              ),
            if (account.isClosed && person.exitLine != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  person.exitLine!,
                  style: brandSerif(
                    fontSize: 16,
                    color: kInkBrown,
                    height: 1.55,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _panel(
          children: <Widget>[
            _panelHeading('${person.possessiveHeading} Style'),
            const SizedBox(height: 8),
            Text(
              person.styleLine,
              style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.55),
            ),
            const SizedBox(height: 8),
            Text(
              'Temperament: ${person.temperament.label}',
              style: brandSerif(fontSize: 15, color: kInkBrown),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _panel(
          children: <Widget>[
            _panelHeading('Standing With the Firm'),
            const SizedBox(height: 4),
            Text(
              'Client since ${formatFullDate(account.joinedOn)}.',
              style: brandSerif(fontSize: 15, color: kInkBrown),
            ),
            // The book the account stands in (Decisions 93
            // and 34): the desk reads the serving broker where
            // the relationship's facts stand, the name read
            // from the household's roster.
            if (_session.house?.brokerFor(
                  brokerIDOfAccount(account),
                ) !=
                null)
              Text(
                'Served by ${_session.house!.brokerFor(brokerIDOfAccount(account))!.name}.',
                style: brandSerif(fontSize: 15, color: kInkBrown),
              ),
            for (final ClientHistoryEntry entry in account.history)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      formatFullDate(entry.date),
                      style: brandSerif(
                        fontSize: 12.5,
                        color: kInkBrown.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      entry.text,
                      style: brandSerif(
                        fontSize: 15.5,
                        color: kInkBrown,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _panel(
          children: <Widget>[
            _panelHeading('Standing Instructions'),
            const SizedBox(height: 8),
            Text(
              account.instructionOverride ?? person.instructionLine,
              style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.55),
            ),
            if (account.instructionOverride != null) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                'Changed by letter, and accepted by the firm. '
                'The record stands in the history above.',
                style: brandSerif(
                  fontSize: 14,
                  color: kInkBrown.withValues(alpha: 0.85),
                  height: 1.45,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        _panel(children: _correspondencePanel(person)),
        const SizedBox(height: 20),
        _panel(children: _accountPanel(person, account)),
        const SizedBox(height: 28),
        Center(
          child: DeskPlaque(
            label: 'Back to Clients',
            width: 300,
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
      ],
    );
  }

  /// The correspondence panel (Decision 98, the tray build):
  /// this client's letters and the house memoranda that concern
  /// the account, standing on the client's own page — the
  /// section Mockup 11 leaves for the tray. Each row is a door
  /// to the item's page, where a decision the letter carries is
  /// answered. Where no letter stands yet, the panel says so
  /// plainly.
  List<Widget> _correspondencePanel(ClientPerson person) {
    final List<Widget> children = <Widget>[
      _panelHeading('Correspondence'),
      const SizedBox(height: 8),
    ];
    final MessageTrayState? tray = _session.messageTray;
    final List<TrayItem> items = tray == null
        ? const <TrayItem>[]
        : tray.itemsForClient(person.id).reversed.toList();
    if (items.isEmpty) {
      children.add(
        Text(
          'No letters stand in the tray from ${person.name} yet. '
          'What arrives will stand here and in the tray.',
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
        ),
      );
      return children;
    }
    for (final TrayItem item in items) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Semantics(
            button: true,
            label:
                '${item.kind.label}. ${item.subject}. '
                '${formatFullDate(item.date)}. ${item.standingWord}.',
            onTap: () {
              _openTrayItem(item);
            },
            child: ExcludeSemantics(
              child: InkWell(
                onTap: () {
                  _openTrayItem(item);
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${formatFullDate(item.date)} • ${item.standingWord}',
                      style: brandSerif(
                        fontSize: 12.5,
                        color: kInkBrown.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      item.subject,
                      style: brandSerif(
                        fontSize: 16.5,
                        color: kBrandNavy,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ).copyWith(decoration: TextDecoration.underline),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return children;
  }

  void _openTrayItem(TrayItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return TrayItemPage(session: _session, itemID: item.id);
        },
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  /// The account panel: the plain statement of whose money it
  /// is, then the cash and the holdings in the portfolio's own
  /// presentation — the company name a door to the company's
  /// page, as Decision 98 rules the doors between a client and
  /// their positions.
  List<Widget> _accountPanel(
    ClientPerson person,
    ClientAccountState account,
  ) {
    final List<Widget> children = <Widget>[
      _panelHeading('${person.possessiveHeading} Account'),
      const SizedBox(height: 6),
      Text(
        'These funds are ${person.possessivePronoun}, held with '
        'the firm. They are not the money of the firm.',
        style: brandSerif(
          fontSize: 14.5,
          color: kInkBrown.withValues(alpha: 0.85),
          height: 1.45,
        ),
      ),
      const SizedBox(height: 10),
    ];
    if (account.cashCents == 0 &&
        account.holdings.isEmpty &&
        account.indexFund.isEmpty) {
      children.add(
        Text(
          'No funds placed yet. Shares bought for '
          '${person.objectivePronoun} account will stand here.',
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
        ),
      );
      children.addAll(_indexFundPanel(person, account));
      children.addAll(_retirementPanel(person, account));
      children.addAll(_wirePanel(person, account));
      children.addAll(_etfPanel(person, account));
      return children;
    }
    children.add(
      _accountFigure('Cash', formatCents(account.cashCents)),
    );
    final List<MapEntry<String, ClientHolding>> holdings =
        account.holdings.entries.toList()
          ..sort(
            (
              MapEntry<String, ClientHolding> a,
              MapEntry<String, ClientHolding> b,
            ) {
              return _companyName(a.key).compareTo(_companyName(b.key));
            },
          );
    for (final MapEntry<String, ClientHolding> entry in holdings) {
      children.add(const SizedBox(height: 12));
      children.add(_holdingRow(entry.key, entry.value));
    }
    children.add(const SizedBox(height: 12));
    children.add(
      _accountFigure(
        'Account Value',
        formatCents(
          account.accountValueCents(pack: _engine.pack, asOf: _today) +
              (indexFundHoldingValueCents(
                    pack: _engine.pack,
                    holding: account.indexFund,
                    on: _today,
                  ) ??
                  0),
        ),
      ),
    );
    children.addAll(_indexFundPanel(person, account));
    children.addAll(_retirementPanel(person, account));
    children.addAll(_wirePanel(person, account));
    children.addAll(_etfPanel(person, account));
    return children;
  }

  /// The two accounts (Decision 147): from Era 6's opening
  /// the client's page states the completed form — the
  /// advised account at the firm, whose page this is, beside
  /// the client-directed retirement account held elsewhere,
  /// where the firm's standing is counsel about assets held
  /// elsewhere, in a menu written elsewhere. The advised and
  /// the self-directed are two accounts of the same client,
  /// never two kinds of client.
  List<Widget> _retirementPanel(
    ClientPerson person,
    ClientAccountState account,
  ) {
    if (!retirementSegmentStanding(_today) || account.isClosed) {
      return const <Widget>[];
    }
    return <Widget>[
      const SizedBox(height: 16),
      Text(
        'Two Accounts',
        style: brandSerif(
          fontSize: 17,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'Beside this advised account, ${person.name} keeps '
        'a client-directed retirement account — at the '
        'employer\u2019s plan or its rollover home, in funds, '
        'increasingly index and balanced funds. For most '
        'clients it is the larger account, and the one that '
        'arrived first; the firm\u2019s standing toward it is '
        'counsel about assets held elsewhere, in a menu '
        'written elsewhere. The two accounts are two '
        'accounts of the one client, never two kinds of '
        'client.'
        '${_today.compareTo(kRothFrom) >= 0 ? ' A Roth account stands in the retirement money since January 1, 1998.' : ''}',
        style: brandSerif(fontSize: 15, color: kInkBrown, height: 1.5),
      ),
    ];
  }

  /// The wire account (Decision 146): from 1996 the client
  /// may open the firm's wire beside the advised account —
  /// his own orders, at the flat charge, no recommendation
  /// given inside it. The opening stands on the account;
  /// the advised account stands undisplaced.
  List<Widget> _wirePanel(ClientPerson person, ClientAccountState account) {
    if (!wireStanding(_today) || account.isClosed) {
      return const <Widget>[];
    }
    final List<Widget> children = <Widget>[
      const SizedBox(height: 16),
      Text(
        'The Wire Account',
        style: brandSerif(
          fontSize: 17,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 4),
    ];
    if (!wireConnectionHeld(_session.house)) {
      // The wire's gate (Decision 189): the panel stands,
      // the prerequisite stated in words, and no plaque —
      // for an account not yet opened and for one already
      // open alike, the connection let go closing the
      // wire's running until one stands again (Decision
      // 193).
      children.add(
        Text(
          account.wireOpenedOn != null
              ? 'The wire account stands open, and the wire '
                  'itself stands closed: no connection stands '
                  'in the office for it to run on. Take the '
                  'Internet Connection, the T1 Line, or the '
                  'Broadband Connection at the Supply Catalog, '
                  'and the wire runs again.'
              : 'The wire runs on the firm\u2019s connection, '
                  'and no connection stands in the office: '
                  '${person.name} may open a wire account once '
                  'the Internet Connection, the T1 Line, or the '
                  'Broadband Connection stands taken at the '
                  'Supply Catalog.',
          style: brandSerif(fontSize: 15, color: kInkBrown, height: 1.5),
        ),
      );
      return children;
    }
    if (account.wireOpenedOn != null) {
      children.add(
        Text(
          'The wire account stands open beside the advised '
          'account: ${person.name} enters his own orders '
          'there at the flat charge of ${wireChargeWords(_today)} '
          'the trade, and no recommendation is given inside '
          'it. Orders placed on the wire are the '
          'client\u2019s own, and stand in this '
          'account\u2019s holdings as they fill at the step.',
          style: brandSerif(fontSize: 15, color: kInkBrown, height: 1.5),
        ),
      );
      children.addAll(_wireOrderRows(person, account));
    } else {
      children.add(
        Text(
          'The firm\u2019s wire stands open: ${person.name} '
          'may open a wire account beside this advised '
          'account, entering his own orders at the flat '
          'charge of ${wireChargeWords(_today)} the trade, '
          'no recommendation given inside it.',
          style: brandSerif(fontSize: 15, color: kInkBrown, height: 1.5),
        ),
      );
      children.add(const SizedBox(height: 10));
      children.add(
        DeskPlaque(
          label: 'Open the Wire Account',
          width: 230,
          height: 44,
          onPressed: () {
            final String? refusal = openWireAccount(
              account: account,
              today: _today,
              connectionHeld: wireConnectionHeld(_session.house),
            );
            if (refusal == null) {
              _saveBook();
            }
            setState(() {});
          },
        ),
      );
    }
    return children;
  }

  /// The wire's order rows (Decisions 146 and 184): one
  /// row for each name the pack prices today — the name
  /// and its standing price, and the plaques the client
  /// deals by, on the client ETF panel's pattern: ten
  /// shares at a time whole, and half a share at a time
  /// in the fractional form from its January 29, 2020
  /// keying. The plaques call the standing wire order
  /// functions of lib/online_channel.dart — until this
  /// build those functions stood built with no caller in
  /// the app, and no order of any kind could be placed on
  /// a wire account (Bug Sweep S-2, Dec 19, 2026).
  List<Widget> _wireOrderRows(
    ClientPerson person,
    ClientAccountState account,
  ) {
    final List<Company> tradable =
        <Company>[
          for (final Company company in _engine.pack.companies)
            if (company.isTradable(on: _today) &&
                _engine.pack.priceOf(company.id, asOf: _today) != null)
              company,
        ]..sort(
          (Company a, Company b) => a.name.compareTo(b.name),
        );
    if (tradable.isEmpty) {
      return const <Widget>[];
    }
    final List<Widget> children = <Widget>[const SizedBox(height: 10)];
    // The fractional standings stand stated where they
    // stand: the fraction is the wire's own bookkeeping,
    // and this panel is its surface.
    final List<MapEntry<String, int>> fractional =
        account.wireFractionalMilliShares.entries.toList()..sort(
          (
            MapEntry<String, int> a,
            MapEntry<String, int> b,
          ) => _companyName(a.key).compareTo(_companyName(b.key)),
        );
    for (final MapEntry<String, int> entry in fractional) {
      children.add(
        Text(
          '${person.name} holds ${_wireFractionalWords(entry.value)} '
          'of ${_companyName(entry.key)} on the wire.',
          style: brandSerif(fontSize: 15, color: kInkBrown, height: 1.5),
        ),
      );
      children.add(const SizedBox(height: 6));
    }
    final int charge = wireTradeChargeCentsOn(_today);
    for (final Company company in tradable) {
      final PricePoint point = _engine.pack.priceOf(
        company.id,
        asOf: _today,
      )!;
      final int wholeValue = point.closeEighths.settlementCents(shares: 10);
      final ClientHolding? holding = account.holdings[company.id];
      final int fractionalHeld =
          account.wireFractionalMilliShares[company.id] ?? 0;
      children.add(
        Text(
          '${company.name} — ${point.closeEighths.displayString} '
          'the share.',
          style: brandSerif(fontSize: 15, color: kInkBrown, height: 1.5),
        ),
      );
      children.add(const SizedBox(height: 8));
      children.add(
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: <Widget>[
            if (account.cashCents >= wholeValue + charge)
              DeskPlaque(
                label: 'Buy 10 Shares',
                width: 190,
                height: 44,
                onPressed: () {
                  _placeWireOrder(
                    wireBuyShares(
                      engine: _engine,
                      account: account,
                      pack: _engine.pack,
                      companyID: company.id,
                      shares: 10,
                      today: _today,
                    ),
                  );
                },
              ),
            if (holding != null && holding.shares >= 10)
              DeskPlaque(
                label: 'Sell 10 Shares',
                width: 190,
                height: 44,
                onPressed: () {
                  _placeWireOrder(
                    wireSellShares(
                      engine: _engine,
                      account: account,
                      pack: _engine.pack,
                      companyID: company.id,
                      shares: 10,
                      today: _today,
                    ),
                  );
                },
              ),
            if (wireFractionalStanding(_today) &&
                account.cashCents >=
                    wireFractionalValueCents(point: point, milliShares: 500) +
                        charge)
              DeskPlaque(
                label: 'Buy Half a Share',
                width: 210,
                height: 44,
                onPressed: () {
                  _placeWireOrder(
                    wireBuyFractionalShares(
                      engine: _engine,
                      account: account,
                      pack: _engine.pack,
                      companyID: company.id,
                      milliShares: 500,
                      today: _today,
                    ),
                  );
                },
              ),
            if (wireFractionalStanding(_today) && fractionalHeld >= 500)
              DeskPlaque(
                label: 'Sell Half a Share',
                width: 210,
                height: 44,
                onPressed: () {
                  _placeWireOrder(
                    wireSellFractionalShares(
                      engine: _engine,
                      account: account,
                      pack: _engine.pack,
                      companyID: company.id,
                      milliShares: 500,
                      today: _today,
                    ),
                  );
                },
              ),
          ],
        ),
      );
      children.add(const SizedBox(height: 10));
    }
    return children;
  }

  /// A fractional standing in the panel's words: the
  /// thousandths read as a decimal of a share (1.500
  /// shares for fifteen hundred thousandths).
  String _wireFractionalWords(int milliShares) {
    final int whole = milliShares ~/ 1000;
    final String rest = (milliShares % 1000).toString().padLeft(3, '0');
    return '$whole.$rest ${whole == 1 && milliShares % 1000 == 0 ? 'share' : 'shares'}';
  }

  /// Places one wire order from its plaque, on the index
  /// fund panel's pattern: the book saves where the order
  /// filled, the panel rebuilds, and the order's own
  /// result stands in a slip at the foot of the page.
  void _placeWireOrder(WireTradeResult result) {
    if (result.done) {
      _saveBook();
    }
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.message)));
    }
  }

  /// The exchange-traded funds in the account (Decision
  /// 145): the funds the client holds stand here at their
  /// computed standings, under label; the desk's plaques
  /// buy and sell whole shares at the week's standing,
  /// where a measure stands.
  List<Widget> _etfPanel(ClientPerson person, ClientAccountState account) {
    final IndexLevels? levels = _levels;
    if (levels == null || account.isClosed) {
      return const <Widget>[];
    }
    final List<EtfRecord> standing = etfRecordsStanding(_today);
    if (standing.isEmpty) {
      return const <Widget>[];
    }
    final List<Widget> children = <Widget>[
      const SizedBox(height: 16),
      Text(
        'Exchange-Traded Funds',
        style: brandSerif(
          fontSize: 17,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 4),
    ];
    for (final EtfRecord record in standing) {
      final ClientEtfHolding? holding = account.etfHoldings[record.id];
      final int? price = etfPriceCents(
        record: record,
        levels: levels,
        date: _today,
      );
      children.add(
        Text(
          etfStandingLine(record: record, levels: levels, date: _today) +
              (holding != null && !holding.isEmpty
                  ? ' ${person.name} holds ${holding.shares} shares at '
                        '${formatCents(holding.costCents)} of cost.'
                  : ''),
          style: brandSerif(fontSize: 15, color: kInkBrown, height: 1.5),
        ),
      );
      if (price != null) {
        children.add(const SizedBox(height: 8));
        children.add(
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: <Widget>[
              if (account.cashCents >= price)
                DeskPlaque(
                  label: 'Buy 10 ${record.symbol}',
                  width: 190,
                  height: 44,
                  onPressed: () {
                    final int commission = etfCommissionCents(
                      schedule: _engine.commissions,
                      house: _session.house,
                      date: _today,
                      priceCents: price,
                      shares: 10,
                    );
                    buyEtfForClient(
                      engine: _engine,
                      account: account,
                      levels: levels,
                      record: record,
                      shares: 10,
                      commissionCents: commission,
                      today: _today,
                    );
                    _saveBook();
                    setState(() {});
                  },
                ),
              if (holding != null && holding.shares >= 10)
                DeskPlaque(
                  label: 'Sell 10 ${record.symbol}',
                  width: 190,
                  height: 44,
                  onPressed: () {
                    final int commission = etfCommissionCents(
                      schedule: _engine.commissions,
                      house: _session.house,
                      date: _today,
                      priceCents: price,
                      shares: 10,
                    );
                    sellEtfForClient(
                      engine: _engine,
                      account: account,
                      levels: levels,
                      record: record,
                      shares: 10,
                      commissionCents: commission,
                      today: _today,
                    );
                    _saveBook();
                    setState(() {});
                  },
                ),
            ],
          ),
        );
      }
      children.add(const SizedBox(height: 10));
    }
    return children;
  }

  /// Saves the book after a panel's dealing, on the index
  /// fund panel's own pattern.
  void _saveBook() {
    unawaited(_session.saveNow());
  }

  /// The index fund's place in the account (Era 5,
  /// Decision 135, choice 7): from August 31, 1976 the
  /// First Index Investment Trust stands in the client
  /// book. In its first season the desk may place the
  /// client in it at the window, at the window's load —
  /// the load figure the desk's tuning, no figure for
  /// this fund standing in any source read. From the
  /// no-load turn of early 1977 the desk places no more:
  /// a holding stands as a directly held, no-load holding
  /// the firm shows and services, paying the firm no
  /// commission, and the firm's own book holds no position
  /// in either season. The holding's value reads the
  /// fund's unit value, a construction from the game's own
  /// universe, labeled as such where it stands.
  List<Widget> _indexFundPanel(
    ClientPerson person,
    ClientAccountState account,
  ) {
    if (!indexFundStanding(_today) || _session.clientBook == null) {
      return const <Widget>[];
    }
    final List<Widget> children = <Widget>[
      const SizedBox(height: 16),
      Text(
        'The Index Fund',
        style: brandSerif(
          fontSize: 17,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 4),
    ];
    if (!account.indexFund.isEmpty) {
      final int? value = indexFundHoldingValueCents(
        pack: _engine.pack,
        holding: account.indexFund,
        on: _today,
      );
      children.add(
        Text(
          '${person.name} holds the First Index Investment '
          'Trust at ${formatCents(account.indexFund.costCents)} '
          'of cost, standing at '
          '${value == null ? 'a value no morning can yet read' : formatCents(value)} '
          'on the fund\u2019s constructed value — a value read '
          'from the market this house trades in, less the '
          'fund\u2019s documented expense charge. '
          '${indexFundWindowOpen(_today) ? 'The placement window stands open.' : 'Since the no-load turn the holding stands held directly, and pays this firm no commission.'}',
          style: brandSerif(fontSize: 15, color: kInkBrown, height: 1.5),
        ),
      );
    } else if (indexFundWindowOpen(_today) && !account.isClosed) {
      children.add(
        Text(
          'The First Index Investment Trust stands at the '
          'window: the first fund of its kind, offered to '
          'the public on August 31, 1976, carrying no '
          'management fee. The desk may place '
          '${person.objectivePronoun} in it here, at the '
          'window\u2019s load — the load the desk\u2019s '
          'tuning figure, no load for this fund standing '
          'in any source read.',
          style: brandSerif(fontSize: 15, color: kInkBrown, height: 1.5),
        ),
      );
      children.add(const SizedBox(height: 10));
      children.add(
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: <Widget>[
            for (final int amount in <int>[100000, 250000, 500000])
              if (account.cashCents >= amount)
                DeskPlaque(
                  label: 'Place ${formatCents(amount)}',
                  width: 190,
                  height: 44,
                  onPressed: () {
                    final IndexFundPlacementResult result =
                        placeClientInIndexFund(
                          engine: _engine,
                          book: _session.clientBook!,
                          account: account,
                          person: person,
                          amountCents: amount,
                          today: _today,
                        );
                    if (result.done) {
                      unawaited(_session.saveNow());
                    }
                    if (mounted) {
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(result.message)),
                      );
                    }
                  },
                ),
          ],
        ),
      );
    } else {
      children.add(
        Text(
          'The First Index Investment Trust stands held '
          'directly since the no-load turn of early 1977: '
          'this desk places no client in it now, and a '
          'holding stands in the book where a client holds '
          'it, paying this firm no commission.',
          style: brandSerif(fontSize: 15, color: kInkBrown, height: 1.5),
        ),
      );
    }
    return children;
  }

  String _companyName(String companyID) {
    return _engine.pack.company(companyID)?.name ?? companyID;
  }

  Widget _accountFigure(String label, String value) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: brandSerif(
              fontSize: 16,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          value,
          style: brandSerif(
            fontSize: 16,
            color: kInkBrown,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  /// One holding of the account, in the portfolio's figures:
  /// the company (a door), the shares, the price as known
  /// today, the value, and the gain against what the shares
  /// cost — the whole row spoken as one statement.
  Widget _holdingRow(String companyID, ClientHolding holding) {
    // The price reads the printed tape (tapePriceOf), as
    // the floor and the board read it: on a late-tape day
    // of October 1929 the row shows the last printed
    // price, never the day's own close (Bug Sweep M-5,
    // Dec 19, 2026).
    final PricePoint? point = tapePriceOf(
      engine: _engine,
      companyID: companyID,
      house: _session.house,
    );
    final int? valueCents = point?.closeEighths.settlementCents(
      shares: holding.shares,
    );
    final int? gainCents = valueCents == null
        ? null
        : valueCents - holding.totalCostCents;
    final String name = _companyName(companyID);
    final String statement = valueCents == null
        ? '$name. ${holding.shares} shares. No price recorded yet.'
        : '$name. ${holding.shares} shares at '
              '${point!.closeEighths.displayString}. Value '
              '${formatCents(valueCents)}. '
              '${gainCents! >= 0 ? 'Gain' : 'Loss'} '
              '${formatCents(gainCents.abs())} against cost.';
    return Semantics(
      label: statement,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            button: true,
            label: '$name — open the company page',
            onTap: () {
              _openCompany(companyID);
            },
            child: ExcludeSemantics(
              child: InkWell(
                onTap: () {
                  _openCompany(companyID);
                },
                child: Text(
                  name,
                  style: brandSerif(
                    fontSize: 16.5,
                    color: kBrandNavy,
                    fontWeight: FontWeight.w600,
                  ).copyWith(decoration: TextDecoration.underline),
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            valueCents == null
                ? '${holding.shares} shares • No price recorded yet'
                : '${holding.shares} shares • '
                      '${point!.closeEighths.displayString} • '
                      '${formatCents(valueCents)} • '
                      '${gainCents! >= 0 ? '▲ +${formatCents(gainCents)}' : '▼ ${formatCents(gainCents)}'}',
            style: brandSerif(fontSize: 15, color: kInkBrown),
          ),
        ],
      ),
    );
  }

  void _openCompany(String companyID) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return CompanyDetailPage(session: _session, companyID: companyID);
        },
      ),
    );
  }

  /// One panel of the detail page, in Mockup 11's dress: the
  /// slip paper, a brass frame, and the reading serif.
  Widget _panel({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF5E3),
        border: Border.all(color: kBrassGold, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _panelHeading(String text) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: brandSerif(
          fontSize: 20,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
