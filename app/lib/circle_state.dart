// Stocks Dynasty — the inner circle: the famous investors
// who stand above the client book, their regard, and their
// counsel (Decisions 84 to 90).
//
// The circle stands ABOVE the key clients (Decision 84): a
// second, smaller book of the era's famous money, won not by
// arrival but by standing and by introduction on the
// investor's own terms (Decision 85), and held by a confidence
// the game calls REGARD (Decision 86) — a slower trust than a
// client's standing, tempered twice on the same conduct law
// (Decision 94): the temperament's tempering, and then halved
// again for the circle. Counsel opens only at the top band
// (Decision 86): fallible, in-date judgment in the investor's
// own voice (Decision 87), spoken over the seeded variation
// engine from written line banks (Decision 89) — no runtime
// AI, no look-ahead; a line is dated and speaks only to its
// morning. Following counsel is the player's act, as at the
// assistant's desk (Decision 97): the conversation prepares,
// the player's hand works the order against the member's own
// account, and the worked lot stands marked as the firm urged
// it, on his counsel — the live-play source the urged
// machinery of the trading build waited for. Rivals inherit
// only neglect (Decision 88): warnings are honest and early,
// repair by conduct is always possible while regard remains,
// and an investor the firm will not meet may take his account
// to another house for a season. The circle is era-bound with
// historical exits (Decision 90): the six of Era 1 leave on
// the record's own dates, and the firm's warmed name — the
// highest regard an exited member carried away — stands in
// this state as the reputation the next era's circle reads.
//
// Mickey Meenan stands in the circle under the People Rulings
// of December 8, 2026 with his counsel INVERTED: his word is
// the contrary indicator, stated plainly on his page in the
// biography's terms, and following his counsel is heeding the
// warning — no ticket is prepared and no lot is marked,
// because the course his counsel teaches is standing away.
//
// The circle's state is its own companion file in the one save
// chain (saves/circles/<firmID>.json), written by the same
// chain as the book, the tray, the household, and the
// bankruptcy record, and read back defensively in the tray's
// manner: a circle file written before a field existed reads
// that field at its standing default, and a firm with no
// circle file at all — every firm founded before this build —
// seats a fresh circle at its standing date and plays on.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'bankruptcy_state.dart';
import 'client_state.dart';
import 'client_trading.dart';
import 'clients.dart';
import 'founding.dart' show formatCents, formatMonthYear;
import 'house.dart' show attributeCommission;
import 'house_state.dart';
import 'rivals_state.dart';
import 'staffing.dart' show keyLoadForBroker;
import 'staffing_state.dart' show kKeyClientsPerBroker;
import 'technology.dart';
import 'tray_state.dart';
import 'variation.dart';

/// The bundled circle file: the six of Era 1 as the research
/// record gives them (era1-people-roster-2026-12-08-v1.json),
/// cut to the game's as-of discipline.
const String kCircleAsset = 'assets/clients/era1-circle.json';

/// The Era 2 circle file (the Era Transition build, Dec 13,
/// 2026): the circle's second-era roster, loaded with the
/// first and merged into the one roster — its two returning
/// members under era-suffixed ids beside their closed Era 1
/// records, its four new members in their own spans.
const String kEra2CircleAsset = 'assets/clients/era2-circle.json';

/// The Era 3 circle file (the Era 3 transition build, Dec
/// 14, 2026): the circle's third-era roster, loaded and
/// merged on the Era 2 terms — its five returning members
/// under era-suffixed ids beside their closed earlier
/// records, its two new members in their own spans.
const String kEra3CircleAsset = 'assets/clients/era3-circle.json';

/// The Era 4 circle file (the Era 4 transition build, Dec
/// 14, 2026): the circle's fourth-era roster, loaded and
/// merged on the Era 3 terms — its five returning members
/// under era-suffixed ids beside their closed earlier
/// records, its two new members in their own spans.
const String kEra4CircleAsset = 'assets/clients/era4-circle.json';

/// The Era 5 circle file (the Era 5 transition build, Dec
/// 14, 2026): the circle's fifth-era roster, loaded and
/// merged on the Era 4 terms — its six seats, the five
/// returning members under era-suffixed ids beside their
/// closed earlier records, and the era's one new member.
const String kEra5CircleAsset = 'assets/clients/era5-circle.json';

/// The Era 6 circle file (the Era 6 transition build, Dec
/// 16, 2026): the circle's sixth-era roster, loaded and
/// merged on the Era 5 terms — its seven records, the five
/// returning members under era-suffixed ids beside their
/// closed earlier records, and the era's two new members.
const String kEra6CircleAsset = 'assets/clients/era6-circle.json';

/// The Era 7 circle file (the Era 7 transition build, Dec
/// 17, 2026): the circle's seventh-era roster, loaded and
/// merged on the Era 6 terms — its six records, the
/// returning members under era-suffixed ids beside their
/// closed earlier records, and the era's closing of the
/// circle at its full six seats.
const String kEra7CircleAsset = 'assets/clients/era7-circle.json';

/// The Era 8 circle file (the Era 8 transition build, Dec
/// 18, 2026): the circle's eighth-era roster, loaded and
/// merged on the Era 7 terms — its six records, the six
/// returning members under era-suffixed ids beside their
/// closed earlier records, no new member seated inside the
/// era, and the era's closing of both seats in its last
/// year, weeks apart, the table standing empty at the
/// close for Era 9.
const String kEra8CircleAsset = 'assets/clients/era8-circle.json';

/// The Era 9 circle file (the Era 9 transition build, Dec
/// 18, 2026): the circle's ninth-era roster, loaded and
/// merged on the Era 8 terms — its six records, the four
/// returning members under era-suffixed ids beside their
/// closed earlier records, and the era's two seatings at
/// its opening standing in Era 8's named order, Tepperr
/// first and Simonns late and honestly, Simonns's seat
/// closing by his death on May 10, 2024 and standing
/// empty from that date to the close. The final standing
/// stands stated exactly: five seats standing, one empty
/// from May 10, 2024.
const String kEra9CircleAsset = 'assets/clients/era9-circle.json';

// ---------------------------------------------------------------------------
// TUNING — every figure in this build that is judgment rather
// than record stands in this one block, named as tuning, to be
// settled at the 0.4.x balance pass. The record's own figures
// (the spans, the exits, the bridges, the bands in words) are
// not tuning and do not stand here.
// ---------------------------------------------------------------------------

/// The regard a member's account seats at on the meeting
/// (Decision 86's bands begin at A New Account and climb): the
/// middle of the trusted band's floor country — an investor
/// who has taken the meeting has given the firm real credit,
/// and 45 states it. TUNING.
const int kCircleRegardSeated = 45;

/// The regard bands in words (Decision 86), at the same cuts
/// the client book prints its standing words (Decision 94's
/// 35 and 70): at and above [kCircleRegardConfidant] the
/// member is A Confidant, and counsel opens; at and above
/// [kCircleRegardTrusted] he is A Trusted House; below, A New
/// Account.
const int kCircleRegardConfidant = 70;
const int kCircleRegardTrusted = 35;

/// The cash a member's account seats with, in cents, by the
/// research record's own scale bands: an era-defining fortune
/// seats at $25,000 and a firm-shaping one at $10,000 — the
/// record's words for the bands, figured as opening purses.
/// TUNING: the bands are the record's; the purses are this
/// build's reading of them, beside the pooled seeds' standing
/// as draft tuning in the client book.
const int kCircleSeatCashEraDefiningCents = 2500000;
const int kCircleSeatCashFirmShapingCents = 1000000;

/// The key-client standing a bridge introduction asks: the
/// bridging client must stand in the book at High standing
/// (Decision 94's word at 70 is the client's; the circle asks
/// a little less of a friend — 60, solidly into the trusted
/// country). TUNING.
const int kCircleBridgeStanding = 60;

/// The standing-alone route (Decision 85), per investor: the
/// firm's net worth in cents and the whole seasons survived
/// since the book opened that the record's terms ask. Barook
/// asks the most, as the record states (his threshold is the
/// highest); Kenneday, who came up by dealing, asks no seasons
/// at all. TUNING: the ordering is the record's; the figures
/// are this build's.
const Map<String, ({int netWorthCents, int seasons})>
    kCircleStandingThresholds = <String, ({int netWorthCents, int seasons})>{
  'jesse-livermoor': (netWorthCents: 4000000, seasons: 2),
  'bernard-barook': (netWorthCents: 5000000, seasons: 3),
  'mickey-meenan': (netWorthCents: 1500000, seasons: 1),
  'billy-durand': (netWorthCents: 2000000, seasons: 1),
  'joe-kenneday': (netWorthCents: 1500000, seasons: 0),
  'art-cotton': (netWorthCents: 3000000, seasons: 2),
};

/// The mornings a counsel offer stands before it lapses
/// unfollowed and the regard feels the neglect (Decision 88).
/// TUNING.
const int kCounselStandDays = 14;

/// The mornings an unmet investor who has become meetable
/// waits before he takes his account to another house
/// (Decision 88: a meeting declined or delayed may lose him).
/// TUNING.
const int kCircleDelayGraceDays = 90;

/// The mornings a withdrawal lasts — after a decline, or
/// after the delay's grace runs out — before the door opens
/// again. TUNING.
const int kCircleWithdrawalDays = 90;

/// The dealt chance, one in two, that a confidant with no
/// counsel standing volunteers counsel in a month (Decision
/// 87: he volunteers at moments that matter). TUNING.
const int kCounselVolunteerIn = 2;

/// The counsel lots the era deals from (Decision 87's orders
/// are round lots at the morning price).
const List<int> kCounselLots = <int>[10, 20, 25, 50];

/// The regard word standing at [regard] (Decision 86): the
/// circle's own words over the client book's cuts.
String circleRegardWord(int regard) {
  if (regard >= kCircleRegardConfidant) {
    return 'A Confidant';
  }
  if (regard >= kCircleRegardTrusted) {
    return 'A Trusted House';
  }
  return 'A New Account';
}

/// The scale band of a circle account, as the research record
/// bands the six: the fortunes that define an era, and the
/// fortunes that shape a firm.
enum CircleAccountScale {
  eraDefining,
  firmShaping;

  static CircleAccountScale fromStorageName(String name) {
    switch (name) {
      case 'era_defining':
        return CircleAccountScale.eraDefining;
      case 'firm_shaping':
        return CircleAccountScale.firmShaping;
    }
    throw FormatException('Inner circle: unknown account scale: $name');
  }

  int get seatCashCents => switch (this) {
        CircleAccountScale.eraDefining => kCircleSeatCashEraDefiningCents,
        CircleAccountScale.firmShaping => kCircleSeatCashFirmShapingCents,
      };
}

/// How a circle member's account ends, as the record ends it.
enum CircleExitKind {
  ruinBankruptcy,
  death,
  publicOffice,
  regulatoryRuin,
  retirement,
  departure,
  eraTransition;

  static CircleExitKind fromStorageName(String name) {
    switch (name) {
      case 'ruin_bankruptcy':
        return CircleExitKind.ruinBankruptcy;
      case 'death':
        return CircleExitKind.death;
      case 'public_office':
        return CircleExitKind.publicOffice;
      case 'regulatory_ruin':
        return CircleExitKind.regulatoryRuin;
      case 'retirement':
        return CircleExitKind.retirement;
      case 'departure':
        return CircleExitKind.departure;
      case 'era_transition':
        return CircleExitKind.eraTransition;
    }
    throw FormatException('Inner circle: unknown exit kind: $name');
  }

  /// The memorandum subject the tray carries the exit under:
  /// plain words for a plain fact, as the record tells it.
  String get memorandumSubject => switch (this) {
        CircleExitKind.ruinBankruptcy => 'A Fall in the Circle',
        CircleExitKind.death => 'A Death in the Circle',
        CircleExitKind.publicOffice => 'A Chair in Washington',
        CircleExitKind.regulatoryRuin => 'A Ruin in the Circle',
        CircleExitKind.retirement => 'A Retirement in the Circle',
        CircleExitKind.departure => 'A Departure in the Circle',
        CircleExitKind.eraTransition => 'The Era Turns',
      };
}

/// One famous investor of the era's circle, as the research
/// record gives him: the terms he states, the bridges that
/// reach him, the market he is known for, and the dates the
/// record binds him by. The roster is record, not state: a
/// firm's own standing with each man stands in the circle
/// state below.
class CircleInvestor {
  const CircleInvestor({
    required this.id,
    required this.name,
    required this.pronoun,
    required this.knownFor,
    required this.connection,
    required this.terms,
    required this.counselCharacter,
    required this.contraryNote,
    required this.temperament,
    required this.accountScale,
    required this.spanStart,
    required this.spanEnd,
    required this.exitDate,
    required this.exitDateIsDay,
    required this.exitKind,
    required this.exitLine,
    required this.bioSegments,
    required this.counselTopics,
    required this.affinityCompanies,
    required this.bridgesClients,
    required this.bridgesCircle,
    required this.marketRouteCompanies,
    required this.marketRouteLabel,
  });

  final String id;
  final String name;
  final String pronoun;

  /// What the record says he is known for, in one line.
  final String knownFor;

  /// What brings him within a firm's reach, in the record's
  /// own terms.
  final String connection;

  /// The terms he states at the meeting (Decision 85): what
  /// he expects of the house, in words.
  final String terms;

  /// The character of his counsel (Decision 87), including
  /// where the record says it fails.
  final String counselCharacter;

  /// The standing note on inverted counsel, where the record
  /// rules one (Mickey Meenan, by the People Rulings): printed
  /// on his page where the player can read it, so the player
  /// who reads knows what he is. Null for the five whose word
  /// runs straight.
  final String? contraryNote;

  /// Whether his counsel runs contrary (the People Rulings):
  /// following it is heeding the warning, and no lot is ever
  /// marked on his word.
  bool get counselInverted => contraryNote != null;

  /// His temperament, tempering his regard on the conduct law
  /// exactly as a client's tempers standing (Decision 94).
  final ClientTemperament temperament;

  /// The research record's band for the size of his account.
  final CircleAccountScale accountScale;

  /// The first and last months of his active span, as months.
  final GameDate spanStart;
  final GameDate spanEnd;

  /// The record's exit date, where one stands inside the era:
  /// day-precise where the record gives the day, a month
  /// otherwise, null where the era itself ends him.
  final GameDate? exitDate;
  final bool exitDateIsDay;
  final CircleExitKind exitKind;

  /// The exit told plainly, in the record's compressed words:
  /// what the tray carries and his page keeps after the close.
  final String exitLine;

  /// The biography, cut into dated segments exactly as the
  /// client book cuts its lives (Decision 60's discipline): a
  /// page shows only the segments its morning has reached.
  final List<ClientBioSegment> bioSegments;

  /// The subjects his counsel speaks to, as the record lists
  /// them.
  final List<String> counselTopics;

  /// The companies he knows, by id: counsel about a company
  /// names one of these where the record gives him a known
  /// field, and the whole board where it gives him the tape
  /// itself (an empty list).
  final List<String> affinityCompanies;

  /// The key clients through whom an introduction reaches him
  /// (the research record's introduction graph).
  final List<String> bridgesClients;

  /// The circle members through whom an introduction reaches
  /// him, where the record gives one.
  final List<String> bridgesCircle;

  /// The companies of the market he is known for (Decision
  /// 85's market route: a firm distinguishing itself there has
  /// a second road to the meeting), empty where the record
  /// gives no market a pack can name.
  final List<String> marketRouteCompanies;

  /// The market route's name in words, where one stands.
  final String? marketRouteLabel;

  /// Whether his span stands open on [date]: the circle knows
  /// nothing of him before his rise or after his span's end.
  bool spanOpenOn(GameDate date) {
    return spanStart.compareTo(date) <= 0 && date.compareTo(spanEnd) <= 0;
  }

  /// The morning his account closes: the exit date itself
  /// where the record gives the day; where it gives a month,
  /// the first morning after that month — the client book's
  /// own closing rule, mirrored.
  GameDate? get closingDate {
    final GameDate? exit = exitDate;
    if (exit == null) {
      return null;
    }
    return exitDateIsDay ? exit : addMonths(exit, 1);
  }

  /// The biography as it may be told on the morning of
  /// [asOf]: the segments whose dates the morning has
  /// reached, and no later one.
  String biographyAsOf(GameDate asOf) {
    final StringBuffer out = StringBuffer();
    for (final ClientBioSegment segment in bioSegments) {
      if (segment.from.compareTo(asOf) <= 0) {
        if (out.isNotEmpty) {
          out.write('\n\n');
        }
        out.write(segment.text);
      }
    }
    return out.toString();
  }
}

/// The era's circle roster: the six, in the record's order.
class CircleRoster {
  const CircleRoster({required this.investors});

  final List<CircleInvestor> investors;

  CircleInvestor? forInvestor(String id) {
    for (final CircleInvestor investor in investors) {
      if (investor.id == id) {
        return investor;
      }
    }
    return null;
  }
}

/// A month written as the roster writes it: yyyy-mm, read at
/// the month's first morning.
GameDate _circleMonthDate(String text, String field) {
  final List<String> parts = text.split('-');
  final int? year = parts.length == 2 ? int.tryParse(parts[0]) : null;
  final int? month = parts.length == 2 ? int.tryParse(parts[1]) : null;
  if (year == null || month == null || month < 1 || month > 12) {
    throw FormatException('Inner circle: $field is not a month: $text');
  }
  return GameDate(year: year, month: month, day: 1);
}

/// An exit date as the roster writes it: a month, or a day.
({GameDate date, bool dayPrecision}) _circleExitDate(String text) {
  final List<String> parts = text.split('-');
  if (parts.length == 2) {
    return (date: _circleMonthDate(text, 'exitDate'), dayPrecision: false);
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
      throw FormatException('Inner circle: exitDate is not a date: $text');
    }
    return (
      date: GameDate(year: year, month: month, day: day),
      dayPrecision: true,
    );
  }
  throw FormatException('Inner circle: exitDate is not a date: $text');
}

List<String> _circleStringList(Object? raw, String field) {
  if (raw == null) {
    return const <String>[];
  }
  if (raw is! List<Object?>) {
    throw FormatException('Inner circle: $field is not a list.');
  }
  final List<String> out = <String>[];
  for (final Object? entry in raw) {
    if (entry is! String) {
      throw FormatException('Inner circle: $field holds a non-name.');
    }
    out.add(entry);
  }
  return out;
}

/// Parses the bundled circle file. The parser is strict in the
/// client book's manner: a bundled asset that does not parse
/// is a build fault, and the founding gate says so plainly.
CircleRoster parseCircleRoster(String source) {
  final Object? decoded = jsonDecode(source);
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('Inner circle: the file is not a map.');
  }
  final Object? rawInvestors = decoded['investors'];
  if (rawInvestors is! List<Object?>) {
    throw const FormatException('Inner circle: the investors list is missing.');
  }
  final List<CircleInvestor> investors = <CircleInvestor>[];
  for (final Object? entry in rawInvestors) {
    if (entry is! Map<String, Object?>) {
      throw const FormatException('Inner circle: a record is not a map.');
    }
    final Object? id = entry['id'];
    final Object? name = entry['name'];
    final Object? pronoun = entry['pronoun'];
    final Object? knownFor = entry['knownFor'];
    final Object? connection = entry['connection'];
    final Object? terms = entry['terms'];
    final Object? counselCharacter = entry['counselCharacter'];
    final Object? contraryNote = entry['contraryNote'];
    final Object? temperament = entry['temperament'];
    final Object? accountScaleBand = entry['accountScaleBand'];
    final Object? spanStart = entry['spanStart'];
    final Object? spanEnd = entry['spanEnd'];
    final Object? rawBio = entry['bio'];
    if (id is! String ||
        name is! String ||
        pronoun is! String ||
        knownFor is! String ||
        connection is! String ||
        terms is! String ||
        counselCharacter is! String ||
        (contraryNote != null && contraryNote is! String) ||
        temperament is! String ||
        accountScaleBand is! String ||
        spanStart is! String ||
        spanEnd is! String ||
        rawBio is! List<Object?>) {
      throw const FormatException(
        'Inner circle: a record is missing a field.',
      );
    }
    final List<ClientBioSegment> segments = <ClientBioSegment>[];
    for (final Object? rawSegment in rawBio) {
      if (rawSegment is! Map<String, Object?>) {
        throw const FormatException(
          'Inner circle: a biography segment is not a map.',
        );
      }
      final Object? from = rawSegment['from'];
      final Object? text = rawSegment['text'];
      if (from is! String || text is! String) {
        throw const FormatException(
          'Inner circle: a biography segment is missing a field.',
        );
      }
      segments.add(
        ClientBioSegment(from: _circleMonthDate(from, 'bio.from'), text: text),
      );
    }
    final Object? rawExit = entry['exitDate'];
    final ({GameDate date, bool dayPrecision})? exit =
        rawExit == null ? null : _circleExitDate(rawExit as String);
    final Object? exitKind = entry['exitKind'];
    final Object? exitLine = entry['exitLine'];
    final Object? marketRouteLabel = entry['marketRouteLabel'];
    if (exitKind is! String ||
        exitLine is! String ||
        (marketRouteLabel != null && marketRouteLabel is! String)) {
      throw const FormatException(
        'Inner circle: a record is missing a field.',
      );
    }
    investors.add(
      CircleInvestor(
        id: id,
        name: name,
        pronoun: pronoun,
        knownFor: knownFor,
        connection: connection,
        terms: terms,
        counselCharacter: counselCharacter,
        contraryNote: contraryNote as String?,
        temperament: ClientTemperament.fromStorageName(temperament),
        accountScale: CircleAccountScale.fromStorageName(accountScaleBand),
        spanStart: _circleMonthDate(spanStart, 'spanStart'),
        spanEnd: _circleMonthDate(spanEnd, 'spanEnd'),
        exitDate: exit?.date,
        exitDateIsDay: exit?.dayPrecision ?? false,
        exitKind: CircleExitKind.fromStorageName(exitKind),
        exitLine: exitLine,
        bioSegments: segments,
        counselTopics: _circleStringList(
          entry['counselTopics'],
          'counselTopics',
        ),
        affinityCompanies: _circleStringList(
          entry['affinityCompanies'],
          'affinityCompanies',
        ),
        bridgesClients: _circleStringList(
          entry['bridgesClients'],
          'bridgesClients',
        ),
        bridgesCircle: _circleStringList(
          entry['bridgesCircle'],
          'bridgesCircle',
        ),
        marketRouteCompanies: _circleStringList(
          entry['marketRouteCompanies'],
          'marketRouteCompanies',
        ),
        marketRouteLabel: marketRouteLabel as String?,
      ),
    );
  }
  return CircleRoster(investors: investors);
}

CircleRoster? _circleRoster;
Future<CircleRoster>? _circleRosterLoad;

/// The one load of the bundled circle file, shared by the
/// founding gate and every circle page, in the client roster
/// loader's manner: the parsed file is kept for the length of
/// the run, and a failed load is not kept.
Future<CircleRoster> loadCircleRoster() {
  final CircleRoster? ready = _circleRoster;
  if (ready != null) {
    return Future<CircleRoster>.value(ready);
  }
  final Future<CircleRoster>? inFlight = _circleRosterLoad;
  if (inFlight != null) {
    return inFlight;
  }
  final Future<CircleRoster> load = () async {
    final String text = await rootBundle.loadString(kCircleAsset);
    final CircleRoster parsed = parseCircleRoster(text);
    final String era2Text = await rootBundle.loadString(kEra2CircleAsset);
    final CircleRoster era2 = parseCircleRoster(era2Text);
    final String era3Text = await rootBundle.loadString(kEra3CircleAsset);
    final CircleRoster era3 = parseCircleRoster(era3Text);
    final String era4Text = await rootBundle.loadString(kEra4CircleAsset);
    final CircleRoster era4 = parseCircleRoster(era4Text);
    final String era5Text = await rootBundle.loadString(kEra5CircleAsset);
    final CircleRoster era5 = parseCircleRoster(era5Text);
    final String era6Text = await rootBundle.loadString(kEra6CircleAsset);
    final CircleRoster era6 = parseCircleRoster(era6Text);
    final String era7Text = await rootBundle.loadString(kEra7CircleAsset);
    final CircleRoster era7 = parseCircleRoster(era7Text);
    final String era8Text = await rootBundle.loadString(kEra8CircleAsset);
    final CircleRoster era8 = parseCircleRoster(era8Text);
    final String era9Text = await rootBundle.loadString(kEra9CircleAsset);
    final CircleRoster era9 = parseCircleRoster(era9Text);
    final CircleRoster merged = CircleRoster(
      investors: <CircleInvestor>[
        ...parsed.investors,
        ...era2.investors,
        ...era3.investors,
        ...era4.investors,
        ...era5.investors,
        ...era6.investors,
        ...era7.investors,
        ...era8.investors,
        ...era9.investors,
      ],
    );
    _circleRoster = merged;
    return merged;
  }();
  _circleRosterLoad = load;
  unawaited(
    load.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        if (identical(_circleRosterLoad, load)) {
          _circleRosterLoad = null;
        }
      },
    ),
  );
  return load;
}

/// The three asks counsel answers (Decision 87): the market,
/// a company he knows, and the firm's own book.
enum CounselAsk {
  market,
  company,
  book;

  static CounselAsk fromStorageName(String name) {
    switch (name) {
      case 'market':
        return CounselAsk.market;
      case 'company':
        return CounselAsk.company;
      case 'book':
        return CounselAsk.book;
    }
    throw FormatException('Inner circle: unknown counsel ask: $name');
  }

  String get storageName => name;
}

/// One counsel given by a member: the words as spoken, the
/// company named at its morning price, the lot dealt, and the
/// mornings it stands between. A counsel is followed (the
/// player's act worked it, or heeded it, where the word runs
/// contrary) or it lapses ignored at its expiry — the two
/// endings the regard law reads. The record is kept whole:
/// a member's counsels stand in his state's list in the order
/// they were given, and the standing one is the one with
/// neither ending written.
class CounselOffer {
  CounselOffer({
    required this.id,
    required this.investorID,
    required this.dealtOn,
    required this.expiresOn,
    required this.ask,
    required this.companyID,
    required this.companyName,
    required this.shares,
    required this.text,
    required this.volunteered,
    this.followedOn,
    this.ignoredOn,
  });

  final String id;
  final String investorID;

  /// The morning the counsel was given, and the morning it
  /// lapses unfollowed.
  final GameDate dealtOn;
  final GameDate expiresOn;

  final CounselAsk ask;

  /// The company the counsel names, at the price its morning
  /// showed — real state, never an invented name.
  final String companyID;
  final String companyName;

  /// The round lot the counsel commends.
  final int shares;

  /// The counsel's words, composed from his line bank at the
  /// dealing and stored as spoken (Decision 89).
  final String text;

  /// Whether he volunteered this counsel (Decision 87) rather
  /// than answering an ask.
  final bool volunteered;

  /// The morning the player followed the counsel, where he
  /// did.
  GameDate? followedOn;

  /// The morning the counsel lapsed ignored, where it did.
  GameDate? ignoredOn;

  /// Whether the counsel still stands open.
  bool get isStanding => followedOn == null && ignoredOn == null;

  factory CounselOffer.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'CounselOffer');
    return CounselOffer(
      id: asString(map['id'], 'id'),
      investorID: asString(map['investorID'], 'investorID'),
      dealtOn: GameDate.fromJson(map['dealtOn']),
      expiresOn: GameDate.fromJson(map['expiresOn']),
      ask: CounselAsk.fromStorageName(asString(map['ask'], 'ask')),
      companyID: asString(map['companyID'], 'companyID'),
      companyName: asString(map['companyName'], 'companyName'),
      shares: asInt(map['shares'], 'shares'),
      text: asString(map['text'], 'text'),
      volunteered: map['volunteered'] == true,
      followedOn: map['followedOn'] == null
          ? null
          : GameDate.fromJson(map['followedOn']),
      ignoredOn: map['ignoredOn'] == null
          ? null
          : GameDate.fromJson(map['ignoredOn']),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'investorID': investorID,
        'dealtOn': dealtOn.toJson(),
        'expiresOn': expiresOn.toJson(),
        'ask': ask.storageName,
        'companyID': companyID,
        'companyName': companyName,
        'shares': shares,
        'text': text,
        if (volunteered) 'volunteered': true,
        if (followedOn != null) 'followedOn': followedOn!.toJson(),
        if (ignoredOn != null) 'ignoredOn': ignoredOn!.toJson(),
      };
}

/// One member's standing in one firm's circle: his account
/// with the firm (the client book's own account shape, purses
/// held apart exactly as Decision 98 holds them — his cash is
/// his, his holdings are his, and only a commission crosses),
/// the counsels he has given, and the record the relationship
/// accrues in the account's own history.
class CircleMemberState {
  CircleMemberState({
    required this.investorID,
    required this.metOn,
    required this.account,
    List<CounselOffer>? counsels,
    this.bankruptcyAppliedOn,
  }) : counsels = counsels ?? <CounselOffer>[];

  final String investorID;

  /// The morning the meeting was taken and the account opened.
  final GameDate metOn;

  /// His account with the firm. Its standing field carries
  /// his REGARD (Decision 86) — the same figure, read in the
  /// circle's words by [circleRegardWord].
  final ClientAccountState account;

  /// Every counsel he has given this firm, in order.
  final List<CounselOffer> counsels;

  /// The latest bankruptcy event (a Carry On judgment) whose
  /// fall of regard stands applied to this member, so a second
  /// reading of the same event never falls twice (Decision
  /// 86: bankruptcy is the hardest fall, and it falls once per
  /// fall).
  GameDate? bankruptcyAppliedOn;

  /// The counsel standing open, where one stands: one counsel
  /// stands per member at a time, and a new morning's ask
  /// waits on its ending.
  CounselOffer? get standingOffer {
    for (final CounselOffer offer in counsels) {
      if (offer.isStanding) {
        return offer;
      }
    }
    return null;
  }

  bool get isOpen => !account.isClosed;

  factory CircleMemberState.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'CircleMemberState');
    return CircleMemberState(
      investorID: asString(map['investorID'], 'investorID'),
      metOn: GameDate.fromJson(map['metOn']),
      account: ClientAccountState.fromJson(map['account']),
      counsels: map['counsels'] is List<Object?>
          ? <CounselOffer>[
              for (final Object? entry
                  in map['counsels'] as List<Object?>)
                CounselOffer.fromJson(entry),
            ]
          : <CounselOffer>[],
      bankruptcyAppliedOn: map['bankruptcyAppliedOn'] == null
          ? null
          : GameDate.fromJson(map['bankruptcyAppliedOn']),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'investorID': investorID,
        'metOn': metOn.toJson(),
        'account': account.toJson(),
        'counsels': <Object?>[
          for (final CounselOffer offer in counsels) offer.toJson(),
        ],
        if (bankruptcyAppliedOn != null)
          'bankruptcyAppliedOn': bankruptcyAppliedOn!.toJson(),
      };
}

/// One firm's inner circle: who has been met and stands in it,
/// who has become meetable and when (the delay the regard law
/// reads), and who has withdrawn to another house and until
/// when. The members' accounts carry the rest.
class InnerCircleState {
  InnerCircleState({
    required this.openedOn,
    List<CircleMemberState>? members,
    Map<String, GameDate>? meetableSince,
    Map<String, GameDate>? withdrawnUntil,
    Map<String, String>? withdrawnTo,
    this.lastMonthlyKey,
  })  : members = members ?? <CircleMemberState>[],
        meetableSince = meetableSince ?? <String, GameDate>{},
        withdrawnUntil = withdrawnUntil ?? <String, GameDate>{},
        withdrawnTo = withdrawnTo ?? <String, String>{};

  /// The morning the firm's book opened: the circle's own
  /// anchor, and the count the seasons-survived route reads.
  final GameDate openedOn;

  final List<CircleMemberState> members;

  /// The morning each unmet investor first stood meetable, by
  /// investor id: the stamp the delay's grace runs from
  /// (Decision 88).
  final Map<String, GameDate> meetableSince;

  /// The morning each withdrawn investor's door opens again,
  /// by investor id.
  final Map<String, GameDate> withdrawnUntil;

  /// The house each withdrawn investor's business went to
  /// (Decision 88, the rivals build), by investor id: the
  /// seated rival the departure named, where one stood to
  /// name. A withdrawal from before the rivals build — or
  /// from a street with no rivals seated — carries no entry,
  /// and every surface states it as it always has: another
  /// house, unnamed. The entry falls with the withdrawal
  /// itself, at the meeting taken or the season run out.
  final Map<String, String> withdrawnTo;

  /// The month key of the last monthly circle judgment, in
  /// the staffing judgment's manner: the first sight of the
  /// field seats it silently, so no month is ever judged
  /// twice and none is judged for time before the circle
  /// stood.
  String? lastMonthlyKey;

  /// The member standing for [investorID]: the open account
  /// where one stands (a member whose regard emptied may be
  /// met again, and the new account is the standing one), else
  /// the latest record, else null where he was never met.
  CircleMemberState? memberFor(String investorID) {
    CircleMemberState? found;
    for (final CircleMemberState member in members) {
      if (member.investorID == investorID) {
        if (member.isOpen) {
          return member;
        }
        found = member;
      }
    }
    return found;
  }

  /// The members whose accounts stand open.
  List<CircleMemberState> get openMembers => <CircleMemberState>[
        for (final CircleMemberState member in members)
          if (member.isOpen) member,
      ];

  /// The reputation that carries forward (Decision 90): the
  /// highest final regard any exited member carried away, or
  /// null where no member has left. The next era's circle
  /// reads this figure; no surface in this era invents more
  /// of it than the figure itself.
  int? get warmthCarried {
    int? best;
    for (final CircleMemberState member in members) {
      if (member.account.isClosed) {
        if (best == null || member.account.standing > best) {
          best = member.account.standing;
        }
      }
    }
    return best;
  }

  /// Whether [investorID] stands withdrawn on [today].
  bool isWithdrawn(String investorID, GameDate today) {
    final GameDate? until = withdrawnUntil[investorID];
    return until != null && today.compareTo(until) < 0;
  }

  factory InnerCircleState.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'InnerCircleState');
    final Map<String, GameDate> meetable = <String, GameDate>{};
    final Object? rawMeetable = map['meetableSince'];
    if (rawMeetable is Map<String, Object?>) {
      for (final MapEntry<String, Object?> entry in rawMeetable.entries) {
        meetable[entry.key] = GameDate.fromJson(entry.value);
      }
    }
    final Map<String, GameDate> withdrawn = <String, GameDate>{};
    final Object? rawWithdrawn = map['withdrawnUntil'];
    if (rawWithdrawn is Map<String, Object?>) {
      for (final MapEntry<String, Object?> entry in rawWithdrawn.entries) {
        withdrawn[entry.key] = GameDate.fromJson(entry.value);
      }
    }
    final Map<String, String> withdrawnHouses = <String, String>{};
    final Object? rawWithdrawnTo = map['withdrawnTo'];
    if (rawWithdrawnTo is Map<String, Object?>) {
      for (final MapEntry<String, Object?> entry in rawWithdrawnTo.entries) {
        if (entry.value is String) {
          withdrawnHouses[entry.key] = entry.value as String;
        }
      }
    }
    return InnerCircleState(
      openedOn: GameDate.fromJson(map['openedOn']),
      members: map['members'] is List<Object?>
          ? <CircleMemberState>[
              for (final Object? entry in map['members'] as List<Object?>)
                CircleMemberState.fromJson(entry),
            ]
          : <CircleMemberState>[],
      meetableSince: meetable,
      withdrawnUntil: withdrawn,
      withdrawnTo: withdrawnHouses,
      lastMonthlyKey:
          map['lastMonthlyKey'] is String ? map['lastMonthlyKey'] as String : null,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'openedOn': openedOn.toJson(),
        'members': <Object?>[
          for (final CircleMemberState member in members) member.toJson(),
        ],
        if (meetableSince.isNotEmpty)
          'meetableSince': <String, Object?>{
            for (final MapEntry<String, GameDate> entry
                in meetableSince.entries)
              entry.key: entry.value.toJson(),
          },
        if (withdrawnUntil.isNotEmpty)
          'withdrawnUntil': <String, Object?>{
            for (final MapEntry<String, GameDate> entry
                in withdrawnUntil.entries)
              entry.key: entry.value.toJson(),
          },
        if (withdrawnTo.isNotEmpty)
          'withdrawnTo': <String, Object?>{
            for (final MapEntry<String, String> entry in withdrawnTo.entries)
              entry.key: entry.value,
          },
        if (lastMonthlyKey != null) 'lastMonthlyKey': lastMonthlyKey,
      };

  String encodeCanonical() => canonicalJsonEncode(toJson());
}

/// Seats a fresh circle for a firm opening on [openedOn]: no
/// member met, no introduction pending — the circle a founding
/// starts with, and the circle an older save seats at its
/// standing date so the firm plays on untouched.
InnerCircleState seedInnerCircle({required GameDate openedOn}) {
  return InnerCircleState(openedOn: openedOn);
}

/// Applies one movement of the regard law (Decisions 86 and
/// 94): the conduct law's driver, tempered by the investor's
/// temperament exactly as a client's standing is tempered, and
/// then halved again — the circle's trust moves at half the
/// speed of the book's, because the circle is won slowly and
/// lost slowly, bankruptcy alone excepted (it caps outright,
/// in the reconcile). A sub-point movement still lands as one
/// point in its direction, the book's own rule. The movement
/// stands in the member's history under [line], dated [date],
/// and a crossing of a band's edge is noted in the circle's
/// words where it happened.
void applyCircleRegard({
  required CircleMemberState member,
  required CircleInvestor investor,
  required ClientConduct driver,
  required GameDate date,
  required String line,
}) {
  final ClientAccountState account = member.account;
  final int before = account.standing;
  final int halves = driver.baseMovement *
      switch (investor.temperament) {
        ClientTemperament.slow => 1,
        ClientTemperament.measured => 2,
        ClientTemperament.quick => 3,
      };
  int movement = halves ~/ 4;
  if (movement == 0 && halves != 0) {
    movement = halves > 0 ? 1 : -1;
  }
  int after = before + movement;
  if (after < 0) {
    after = 0;
  }
  if (after > 100) {
    after = 100;
  }
  account.standing = after;
  account.history.add(ClientHistoryEntry(date: date, text: line));
  final String beforeWord = circleRegardWord(before);
  final String afterWord = circleRegardWord(after);
  if (beforeWord != afterWord) {
    final String possessive = investor.pronoun == 'she' ? 'Her' : 'His';
    account.history.add(
      ClientHistoryEntry(
        date: date,
        text: after > before
            ? '$possessive regard for the firm rose to $afterWord.'
            : '$possessive regard for the firm fell to $afterWord.',
      ),
    );
  }
}

/// The facts of the firm the introduction routes read: real
/// state, computed by the caller from the morning's engine and
/// book, never invented at the surface.
class CircleFacts {
  const CircleFacts({
    required this.netWorthCents,
    required this.seasonsSurvived,
    required this.hasStain,
    required this.firmCompanyIDs,
  });

  /// The firm's net worth this morning: its cash and its
  /// holdings at the morning's prices.
  final int netWorthCents;

  /// The whole years the firm's book has stood open.
  final int seasonsSurvived;

  /// Whether a bankruptcy stain stands in the firm's record
  /// (the bankruptcy build's own word for it): the stain bars
  /// the standing-alone route, and no bridge washes it.
  final bool hasStain;

  /// The companies the firm's own portfolio holds this
  /// morning: the market route's evidence.
  final Set<String> firmCompanyIDs;
}

/// Computes the facts from the morning's own state: the firm
/// portfolio's cash and holdings at the morning's prices, the
/// seasons since the circle's book opened, and the bankruptcy
/// record's stain.
CircleFacts circleFacts({
  required GameEngine engine,
  required InnerCircleState circle,
  required GameDate today,
  BankruptcyState? bankruptcy,
}) {
  int netWorth = engine.firmPortfolio.cashCents;
  for (final Position position in engine.firmPortfolio.positions.values) {
    final PricePoint? point = engine.pack.priceOf(
      position.companyID,
      asOf: today,
    );
    if (point != null) {
      netWorth += point.closeEighths.settlementCents(shares: position.shares);
    }
  }
  int seasons = today.year - circle.openedOn.year;
  if (today.month < circle.openedOn.month ||
      (today.month == circle.openedOn.month && today.day < circle.openedOn.day)) {
    seasons -= 1;
  }
  if (seasons < 0) {
    seasons = 0;
  }
  return CircleFacts(
    netWorthCents: netWorth,
    seasonsSurvived: seasons,
    hasStain: bankruptcy?.hasStain ?? false,
    firmCompanyIDs: engine.firmPortfolio.positions.keys.toSet(),
  );
}

/// Where one investor's introduction stands this morning: each
/// route the record gives him, and whether it stands ready.
/// The meeting surface prints this in words; the reconcile
/// reads the same standing for the delay's stamp, so the words
/// and the law never disagree.
class IntroductionStatus {
  const IntroductionStatus({
    required this.bridgeClient,
    required this.bridgeMember,
    required this.standingReady,
    required this.marketReady,
  });

  /// The bridging key client whose standing carries the
  /// introduction, where one stands ready.
  final ClientPerson? bridgeClient;

  /// The bridging circle member, where one stands ready.
  final CircleInvestor? bridgeMember;

  /// Whether the standing-alone route stands ready: the net
  /// worth and the seasons at the investor's threshold, and no
  /// bankruptcy stain in the firm's record.
  final bool standingReady;

  /// Whether the market route stands ready: the firm holds a
  /// share of the market he is known for.
  final bool marketReady;

  bool get meetable => bridgeClient != null || bridgeMember != null || standingReady || marketReady;
}

/// Reads one investor's introduction routes against the
/// morning's real state (Decision 85): a bridge through a key
/// client standing high in the book, a bridge through a seated
/// member of the circle, the firm's standing alone, or the
/// market he is known for.
IntroductionStatus introductionStatus({
  required CircleInvestor investor,
  required InnerCircleState circle,
  required ClientBookState book,
  required ClientRoster clientRoster,
  required CircleRoster circleRoster,
  required CircleFacts facts,
}) {
  ClientPerson? bridgeClient;
  for (final String clientID in investor.bridgesClients) {
    final ClientAccountState? account = book.accountFor(clientID);
    if (account != null &&
        !account.isClosed &&
        account.standing >= kCircleBridgeStanding) {
      bridgeClient = clientRoster.forClient(clientID);
      if (bridgeClient != null) {
        break;
      }
    }
  }
  CircleInvestor? bridgeMember;
  for (final String memberID in investor.bridgesCircle) {
    final CircleMemberState? member = circle.memberFor(memberID);
    if (member != null && member.isOpen) {
      bridgeMember = circleRoster.forInvestor(memberID);
      if (bridgeMember != null) {
        break;
      }
    }
  }
  final ({int netWorthCents, int seasons})? threshold =
      kCircleStandingThresholds[investor.id];
  final bool standingReady = threshold != null &&
      !facts.hasStain &&
      facts.netWorthCents >= threshold.netWorthCents &&
      facts.seasonsSurvived >= threshold.seasons;
  final bool marketReady = investor.marketRouteCompanies.any(
    facts.firmCompanyIDs.contains,
  );
  return IntroductionStatus(
    bridgeClient: bridgeClient,
    bridgeMember: bridgeMember,
    standingReady: standingReady,
    marketReady: marketReady,
  );
}

/// Takes the meeting (Decision 85): the investor's terms
/// stand accepted, his account opens with the firm at the
/// seated regard and the band's purse, the meeting stands in
/// his history, and the tray carries the arrival. The regard
/// law's attention driver lands for a meeting taken on his
/// terms.
void acceptCircleMeeting({
  required InnerCircleState circle,
  required CircleInvestor investor,
  required GameDate today,
  required MessageTrayState tray,
  required LineBanks banks,
  required int firmSeed,
  required String firmName,
}) {
  final ClientAccountState account = ClientAccountState(
    clientID: investor.id,
    joinedOn: today,
    standing: kCircleRegardSeated,
    cashCents: investor.accountScale.seatCashCents,
    history: <ClientHistoryEntry>[
      ClientHistoryEntry(
        date: today,
        text: 'The account opened with the firm, on the terms '
            'he stated at the meeting.',
      ),
    ],
  );
  final CircleMemberState member = CircleMemberState(
    investorID: investor.id,
    metOn: today,
    account: account,
  );
  circle.members.add(member);
  circle.meetableSince.remove(investor.id);
  circle.withdrawnUntil.remove(investor.id);
  circle.withdrawnTo.remove(investor.id);
  applyCircleRegard(
    member: member,
    investor: investor,
    driver: ClientConduct.attention,
    date: today,
    line: 'The meeting was taken on his terms, and the house '
        'gave him its full attention.',
  );
  addHouseMemorandum(
    tray: tray,
    banks: banks,
    firmSeed: firmSeed,
    id: 'memo-circle-met-${investor.id}',
    date: today,
    subject: 'A Name Joins the Circle',
    fact: '${investor.name} has taken the meeting and opened '
        'his account with $firmName. ${investor.knownFor}',
  );
}

/// Names the house one withdrawal goes to (Decision 88, the
/// rivals build): the seated rival the dealing chooses for
/// this departure, recorded against the withdrawal in the
/// circle and in the street's ledger in the same motion, and
/// returned so the departure's own words — the history line,
/// the memorandum — can name it. Null where no rival stands
/// seated: the departure then stands as it stood before the
/// rivals build, to another house, unnamed, and nothing is
/// recorded anywhere.
RivalHouse? _withdrawToRival({
  required InnerCircleState circle,
  required RivalsState? rivals,
  required int firmSeed,
  required CircleInvestor investor,
  required GameDate today,
  required RivalInheritanceKind kind,
  required String key,
}) {
  if (rivals == null) {
    return null;
  }
  final RivalHouse? house = inheritingHouse(
    rivals: rivals,
    firmSeed: firmSeed,
    key: key,
  );
  if (house == null) {
    return null;
  }
  circle.withdrawnTo[investor.id] = house.id;
  recordInheritance(
    rivals: rivals,
    house: house,
    date: today,
    kind: kind,
    subjectName: investor.name,
  );
  return house;
}

/// Declines the meeting (Decision 88): the investor takes his
/// account to another house for a season, and the tray says so
/// plainly — naming the house where a rival stands seated to
/// take it (the rivals build). The door opens again when the
/// withdrawal runs out; repair by conduct is the circle's
/// standing law, and a declined man may be met when he returns.
/// Returns the house the account went to, where one was named.
RivalHouse? declineCircleMeeting({
  required InnerCircleState circle,
  required CircleInvestor investor,
  required GameDate today,
  required MessageTrayState tray,
  required LineBanks banks,
  required int firmSeed,
  RivalsState? rivals,
}) {
  circle.meetableSince.remove(investor.id);
  circle.withdrawnUntil[investor.id] =
      today.addingDays(kCircleWithdrawalDays);
  final RivalHouse? house = _withdrawToRival(
    circle: circle,
    rivals: rivals,
    firmSeed: firmSeed,
    investor: investor,
    today: today,
    kind: RivalInheritanceKind.circleDeclined,
    key: 'declined-${investor.id}-'
        '${today.year}-${today.month}-${today.day}',
  );
  addHouseMemorandum(
    tray: tray,
    banks: banks,
    firmSeed: firmSeed,
    id: 'memo-circle-declined-${investor.id}',
    date: today,
    subject: 'A Meeting Declined',
    fact: house == null
        ? '${investor.name} was not met, and has taken his '
            'account to another house for now. The door may open '
            'again in ${formatMonthYear(today.addingDays(kCircleWithdrawalDays))}.'
        : '${investor.name} was not met, and has taken his '
            'account to ${house.name} for now. The door may open '
            'again in ${formatMonthYear(today.addingDays(kCircleWithdrawalDays))}.',
  );
  return house;
}

/// The line bank a member's counsel speaks from: his own
/// banks in the tray build's pattern, one per ask.
String counselBankName(CircleInvestor investor, CounselAsk ask) {
  final String surname = investor.id.split('-').last;
  final String titled = surname[0].toUpperCase() + surname.substring(1);
  final String askName = switch (ask) {
    CounselAsk.market => 'Market',
    CounselAsk.company => 'Company',
    CounselAsk.book => 'Book',
  };
  return 'counsel$titled$askName';
}

/// Deals one counsel from a member (Decision 87): a company
/// named from real state at its morning price — for the
/// company ask, one of the companies he knows (or the one the
/// player named); for the book ask, the firm's largest holding
/// by value, the position his counsel reads; for the market
/// ask, a name from his field dealt by the variation engine —
/// a round lot dealt from the era's lots, and his words
/// composed from his bank and stored as spoken. Returns null
/// where no company can honestly be named this morning: no
/// priced name in his field, or a book ask against an empty
/// book with nothing priced in his field either.
CounselOffer? makeCounsel({
  required CircleInvestor investor,
  required CircleMemberState member,
  required CounselAsk ask,
  required LineBanks banks,
  required int firmSeed,
  required MarketDataPack pack,
  required GameDate today,
  required Portfolio firmPortfolio,
  String? companyID,
  bool volunteered = false,
}) {
  final List<String> field = investor.affinityCompanies.isEmpty
      ? <String>[for (final Company company in pack.companies) company.id]
      : investor.affinityCompanies;
  String? named;
  if (ask == CounselAsk.company && companyID != null) {
    if (pack.priceOf(companyID, asOf: today) != null) {
      named = companyID;
    }
  } else if (ask == CounselAsk.book) {
    int bestValue = -1;
    for (final Position position in firmPortfolio.positions.values) {
      final PricePoint? point = pack.priceOf(position.companyID, asOf: today);
      if (point == null) {
        continue;
      }
      final int value =
          point.closeEighths.settlementCents(shares: position.shares);
      if (value > bestValue) {
        bestValue = value;
        named = position.companyID;
      }
    }
  }
  if (named == null) {
    final List<String> priced = <String>[
      for (final String id in field)
        if (pack.priceOf(id, asOf: today) != null) id,
    ];
    if (priced.isEmpty) {
      return null;
    }
    final String dealKey = 'counsel-company-${investor.id}-'
        '${member.counsels.length}-${today.serialDay}';
    named = variationPick(priced, seed: firmSeed, key: dealKey);
  }
  // The branches above either name a company or return: the
  // priced fallback deals one, and an empty field has already
  // returned null, so the name stands.
  final String namedID = named!;
  final Company? company = pack.company(namedID);
  if (company == null) {
    return null;
  }
  final String offerID =
      'counsel-${investor.id}-${member.counsels.length + 1}';
  final int shares = variationPick(
    kCounselLots,
    seed: firmSeed,
    key: 'counsel-shares-$offerID',
  );
  final String text = banks.compose(
    counselBankName(investor, ask),
    seed: firmSeed,
    key: 'counsel-text-$offerID',
    slots: <String, String>{
      'company': company.name,
      'shares': shares.toString(),
    },
  );
  return CounselOffer(
    id: offerID,
    investorID: investor.id,
    dealtOn: today,
    expiresOn: today.addingDays(kCounselStandDays),
    ask: ask,
    companyID: namedID,
    companyName: company.name,
    shares: shares,
    text: text,
    volunteered: volunteered,
  );
}

/// How the following of a counsel ended.
enum CounselFollowOutcome {
  /// The order filled against the member's account; the lot
  /// stands marked as the firm urged it, on his counsel.
  worked,

  /// The warning was heeded (inverted counsel): the house
  /// stood away, and no ticket was prepared.
  heeded,

  /// His cash could not cover the order. Nothing moved.
  insufficientFunds,

  /// No price stands visible for the company today.
  noVisiblePrice,

  /// The counsel no longer stands open.
  notStanding,

  /// His account does not stand open.
  accountClosed,
}

/// The result of following one counsel: the outcome, and the
/// fill where an order filled.
class CounselFollowResult {
  const CounselFollowResult({required this.outcome, this.fill});

  final CounselFollowOutcome outcome;
  final OrderFill? fill;

  bool get worked => outcome == CounselFollowOutcome.worked;
}

/// Follows a member's counsel — the player's act, and the only
/// road from counsel to an order (Decisions 87 and 97).
///
/// For the five whose word runs straight: the ticket the
/// counsel prepared is worked against the MEMBER's account
/// through the engine at the morning's price, exactly as the
/// assistant's desk works a client's ticket — the commission
/// lands in firm cash and is attributed to the book the
/// account stands in, the regard law's execution driver lands,
/// and the bought lot is marked as the firm urged it, on his
/// counsel, so the standing settlement machinery judges it at
/// its sale. The urging's source stands named in the account's
/// history, where the holding's own record lives.
///
/// For inverted counsel (Mickey Meenan, by ruling): following
/// is heeding the warning. No ticket is prepared, no lot is
/// marked, no money moves — the regard law's attention driver
/// lands for a warning heeded, and the counsel closes as
/// followed.
CounselFollowResult followCounsel({
  required GameEngine engine,
  required CircleMemberState member,
  required CircleInvestor investor,
  required CounselOffer offer,
  required GameDate today,
  HouseState? house,
}) {
  final ClientAccountState account = member.account;
  if (account.isClosed) {
    return const CounselFollowResult(
      outcome: CounselFollowOutcome.accountClosed,
    );
  }
  if (!offer.isStanding) {
    return const CounselFollowResult(
      outcome: CounselFollowOutcome.notStanding,
    );
  }
  if (investor.counselInverted) {
    offer.followedOn = today;
    applyCircleRegard(
      member: member,
      investor: investor,
      driver: ClientConduct.attention,
      date: today,
      line: 'His warning over ${offer.companyName} was heeded, '
          'and the house stood away from the name, as his '
          'counsel teaches.',
    );
    return const CounselFollowResult(outcome: CounselFollowOutcome.heeded);
  }
  final PreparedTicket ticket = PreparedTicket(
    id: offer.id,
    clientID: investor.id,
    companyID: offer.companyID,
    shares: offer.shares,
    createdOn: offer.dealtOn,
    sourceItemID: offer.id,
    origin: TicketOrigin.instruction,
  );
  if (quoteClientTicket(engine: engine, ticket: ticket, house: house) ==
      null) {
    return const CounselFollowResult(
      outcome: CounselFollowOutcome.noVisiblePrice,
    );
  }
  final Portfolio portfolio = clientPortfolioOf(account);
  final OrderOutcome outcome = engine.executeOn(
    Order(
      side: OrderSide.buy,
      companyID: offer.companyID,
      shares: offer.shares,
    ),
    portfolio,
    // A counsel order worked on a late-tape day fills at
    // the printed tape, as every order does (State 3).
    asOf: tapeAsOf(engine: engine, house: house),
  );
  if (outcome is OrderRejected) {
    return CounselFollowResult(
      outcome: outcome.rejection == OrderRejection.insufficientCash
          ? CounselFollowOutcome.insufficientFunds
          : CounselFollowOutcome.noVisiblePrice,
    );
  }
  final OrderFill fill = (outcome as OrderFilled).fill;
  writeClientPortfolioBack(account, portfolio);
  engine.firmPortfolio.creditCash(fill.commissionCents);
  if (house != null) {
    attributeCommission(
      house: house,
      account: account,
      commissionCents: fill.commissionCents,
    );
  }
  markClientHoldingUrged(
    account: account,
    companyID: offer.companyID,
    shares: offer.shares,
    costCents: fill.tradeValueCents,
  );
  offer.followedOn = today;
  applyCircleRegard(
    member: member,
    investor: investor,
    driver: ClientConduct.execution,
    date: today,
    line: 'The firm worked his counsel: bought ${offer.shares} '
        'shares of ${offer.companyName} at '
        '${formatPriceEighths(fill.pricePerShare)} a share — '
        '${formatCents(fill.tradeValueCents)} in shares and '
        '${formatCents(fill.commissionCents)} in commission. '
        'The position stands as the firm urged it, on the '
        'counsel of ${investor.name}.',
  );
  return CounselFollowResult(
    outcome: CounselFollowOutcome.worked,
    fill: fill,
  );
}

/// Settles the urged slice of a sale from a member's account:
/// the trading build's urged settlement (Decision 94) with the
/// circle's measure — the same pro-rata arithmetic over the
/// holding's urged record, the same gain and loss drivers, and
/// the regard law's tempering in place of the book's. The
/// sale's own cash and holdings movement is the caller's; this
/// settles the relationship's side of it. Returns null where
/// no urged shares stand in the sale. No client sell control
/// stands in play yet, so — exactly as the book's settlement
/// stood in its build — this stands tested and ready for the
/// surface that sells a member's shares.
UrgedSettlement? settleCircleUrgedSale({
  required CircleMemberState member,
  required CircleInvestor investor,
  required String companyID,
  required String companyName,
  required int soldShares,
  required int proceedsCents,
  required GameDate today,
}) {
  final ClientAccountState account = member.account;
  final ClientHolding? holding = account.holdings[companyID];
  if (holding == null || holding.urgedShares <= 0 || soldShares <= 0) {
    return null;
  }
  final int urgedSold =
      soldShares < holding.urgedShares ? soldShares : holding.urgedShares;
  final int urgedBasis =
      holding.urgedCostCents * urgedSold ~/ holding.urgedShares;
  final int urgedProceeds = proceedsCents * urgedSold ~/ soldShares;
  final int gain = urgedProceeds - urgedBasis;
  account.holdings[companyID] = ClientHolding(
    shares: holding.shares,
    totalCostCents: holding.totalCostCents,
    urgedShares: holding.urgedShares - urgedSold,
    urgedCostCents: holding.urgedCostCents - urgedBasis,
  );
  if (gain == 0) {
    return UrgedSettlement(driver: null, gainCents: 0, urgedShares: urgedSold);
  }
  final ClientConduct driver =
      gain > 0 ? ClientConduct.urgedGain : ClientConduct.urgedLoss;
  applyCircleRegard(
    member: member,
    investor: investor,
    driver: driver,
    date: today,
    line: gain > 0
        ? 'The shares of $companyName the firm urged on his '
            'counsel closed at a gain of ${formatCents(gain)}, '
            'and his regard felt it.'
        : 'The shares of $companyName the firm urged on his '
            'counsel closed at a loss of ${formatCents(-gain)}, '
            'and his regard felt it.',
  );
  return UrgedSettlement(
    driver: driver,
    gainCents: gain,
    urgedShares: urgedSold,
  );
}

/// Whether the book serving [member] stands strained this
/// month (the capacity law of Decisions 34 and 86, read for
/// the circle): the key clients in his broker's book, and the
/// circle's own accounts standing in it, together past the
/// per-broker figure. The head broker's book is every member's
/// book until the player seats an account elsewhere, exactly
/// as the client book reads its nulls.
bool _circleBookStrained({
  required InnerCircleState circle,
  required ClientBookState book,
  required HouseState? house,
  required CircleMemberState member,
}) {
  if (house == null) {
    return false;
  }
  final String brokerID = brokerIDOfAccount(member.account);
  int load = keyLoadForBroker(book, brokerID);
  for (final CircleMemberState other in circle.openMembers) {
    if (brokerIDOfAccount(other.account) == brokerID) {
      load += 1;
    }
  }
  return load > kKeyClientsPerBroker;
}

/// Brings one firm's circle forward to [today]: the exits land
/// on the record's dates, a bankruptcy's fall lands once per
/// fall, counsel lapses ignored at its expiry, the month takes
/// its judgment (capacity kept, or strained; an emptied regard
/// closes its account; a confidant may volunteer counsel), and
/// the introductions take their stamps and their withdrawals.
/// Idempotent — a circle already standing at [today] does not
/// change — and returns whether anything moved. Nothing is
/// made before its morning, and nothing is made twice: the
/// stamps, the monthly key, and the made memorandum ids stand
/// in the state, in the tray reconcile's own discipline.
bool reconcileInnerCircle({
  required InnerCircleState circle,
  required CircleRoster circleRoster,
  required ClientBookState book,
  required ClientRoster clientRoster,
  required MessageTrayState tray,
  required LineBanks banks,
  required GameEngine engine,
  required HouseState? house,
  required BankruptcyState? bankruptcy,
  required GameDate today,
  RivalsState? rivals,
}) {
  bool changed = false;
  final int firmSeed = engine.config.seed;
  final MarketDataPack pack = engine.pack;

  // The exits land on their dates (Decision 90): the account
  // closes at the record's closing morning, the exit stands in
  // his history in the record's own words, and the tray
  // carries it under the exit kind's plain subject.
  for (final CircleMemberState member in circle.members) {
    if (!member.isOpen) {
      continue;
    }
    final CircleInvestor? investor = circleRoster.forInvestor(
      member.investorID,
    );
    if (investor == null) {
      continue;
    }
    final GameDate? closing = investor.closingDate;
    if (closing != null && closing.compareTo(today) <= 0) {
      member.account.closedOn = closing;
      member.account.history.add(
        ClientHistoryEntry(date: closing, text: investor.exitLine),
      );
      addHouseMemorandum(
        tray: tray,
        banks: banks,
        firmSeed: firmSeed,
        id: 'memo-circle-exit-${investor.id}',
        date: closing,
        subject: investor.exitKind.memorandumSubject,
        fact: investor.exitLine,
      );
      changed = true;
    }
  }

  // The bankruptcy fall (Decision 86): the hardest fall, and
  // the one the tempering does not touch — a Carry On event
  // caps every standing member's regard at the bankruptcy
  // build's own ceiling, once per event.
  if (bankruptcy != null) {
    for (final BankruptcyEvent event in bankruptcy.events) {
      if (event.road != BankruptcyRoad.carryOn) {
        continue;
      }
      for (final CircleMemberState member in circle.members) {
        if (!member.isOpen) {
          continue;
        }
        if (member.metOn.compareTo(event.resolvedOn) > 0) {
          continue;
        }
        final GameDate? applied = member.bankruptcyAppliedOn;
        if (applied != null && applied.compareTo(event.resolvedOn) >= 0) {
          continue;
        }
        member.bankruptcyAppliedOn = event.resolvedOn;
        if (member.account.standing > kBankruptcyStandingCeiling) {
          member.account.standing = kBankruptcyStandingCeiling;
          member.account.history.add(
            ClientHistoryEntry(
              date: event.resolvedOn,
              text: 'The firm fell, and his regard fell with '
                  'the house: bankruptcy is the one fall the '
                  'circle does not temper.',
            ),
          );
        }
        changed = true;
      }
    }
  }

  // Counsel ignored (Decision 88): a counsel standing
  // unfollowed past its expiry lapses, and the neglect lands
  // tempered at the expiry morning.
  for (final CircleMemberState member in circle.members) {
    if (!member.isOpen) {
      continue;
    }
    final CircleInvestor? investor = circleRoster.forInvestor(
      member.investorID,
    );
    if (investor == null) {
      continue;
    }
    final CounselOffer? offer = member.standingOffer;
    if (offer != null && offer.expiresOn.compareTo(today) <= 0) {
      offer.ignoredOn = offer.expiresOn;
      applyCircleRegard(
        member: member,
        investor: investor,
        driver: ClientConduct.neglect,
        date: offer.expiresOn,
        line: 'His counsel over ${offer.companyName}, given in '
            '${formatMonthYear(offer.dealtOn)}, stood unfollowed '
            'past its mornings, and his regard felt the neglect.',
      );
      changed = true;
    }
  }

  // The month's judgment (Decisions 86 and 88): the first
  // sight of the field seats the key silently, as the staffing
  // judgment seats its own, so no month is judged for time
  // before the circle stood.
  final String monthKey = '${today.year}-${today.month}';
  if (circle.lastMonthlyKey == null) {
    circle.lastMonthlyKey = monthKey;
    changed = true;
  } else if (circle.lastMonthlyKey != monthKey) {
    for (final CircleMemberState member in circle.members) {
      if (!member.isOpen) {
        continue;
      }
      final CircleInvestor? investor = circleRoster.forInvestor(
        member.investorID,
      );
      if (investor == null) {
        continue;
      }
      // An emptied regard closes its account (Decision 86's
      // own words): he takes his business to another house,
      // and the door stands shut for the withdrawal's season.
      if (member.account.standing <= 0) {
        member.account.closedOn = today;
        final RivalHouse? house = _withdrawToRival(
          circle: circle,
          rivals: rivals,
          firmSeed: firmSeed,
          investor: investor,
          today: today,
          kind: RivalInheritanceKind.circleEmptied,
          key: 'emptied-${investor.id}-$monthKey',
        );
        member.account.history.add(
          ClientHistoryEntry(
            date: today,
            text: house == null
                ? 'His regard emptied, and he took his account '
                    'to another house.'
                : 'His regard emptied, and he took his account '
                    'to ${house.name}.',
          ),
        );
        circle.withdrawnUntil[investor.id] =
            today.addingDays(kCircleWithdrawalDays);
        addHouseMemorandum(
          tray: tray,
          banks: banks,
          firmSeed: firmSeed,
          id: 'memo-circle-emptied-${investor.id}-$monthKey',
          date: today,
          subject: 'A Regard Emptied',
          fact: house == null
              ? '${investor.name} has closed his account and '
                  'taken his business to another house. Repair by '
                  'conduct stands open to a future meeting, as the '
                  'circle law runs.'
              : '${investor.name} has closed his account and '
                  'taken his business to ${house.name}. Repair by '
                  'conduct stands open to a future meeting, as the '
                  'circle law runs.',
        );
        changed = true;
        continue;
      }
      final bool strained = _circleBookStrained(
        circle: circle,
        book: book,
        house: house,
        member: member,
      );
      if (strained) {
        applyCircleRegard(
          member: member,
          investor: investor,
          driver: ClientConduct.neglect,
          date: today,
          line: 'The month turned with the book that serves '
              'him strained past the house capacity, and his '
              'regard felt the neglect.',
        );
      } else {
        applyCircleRegard(
          member: member,
          investor: investor,
          driver: ClientConduct.attention,
          date: today,
          line: 'The month turned with capacity kept for him '
              'and his business handled, and his regard felt '
              'the service.',
        );
      }
      changed = true;
      // Volunteered counsel (Decision 87): a confidant with
      // no counsel standing may send word unasked, dealt one
      // month in two, the ask turning with his counsels.
      if (member.account.standing >= kCircleRegardConfidant &&
          member.standingOffer == null) {
        final int deal = variationPick(
          List<int>.generate(kCounselVolunteerIn, (int i) => i),
          seed: firmSeed,
          key: 'circle-volunteer-${investor.id}-$monthKey',
        );
        if (deal == 0) {
          final CounselAsk ask = switch (member.counsels.length % 3) {
            0 => CounselAsk.market,
            1 => CounselAsk.company,
            _ => CounselAsk.book,
          };
          final CounselOffer? offer = makeCounsel(
            investor: investor,
            member: member,
            ask: ask,
            banks: banks,
            firmSeed: firmSeed,
            pack: pack,
            today: today,
            firmPortfolio: engine.firmPortfolio,
            volunteered: true,
          );
          if (offer != null) {
            member.counsels.add(offer);
            addHouseMemorandum(
              tray: tray,
              banks: banks,
              firmSeed: firmSeed,
              id: 'memo-circle-counsel-${offer.id}',
              date: today,
              subject: 'Counsel From ${investor.name}',
              fact: '${investor.name} sends word unasked: '
                  '${offer.text}',
            );
          }
        }
      }
    }
    circle.lastMonthlyKey = monthKey;
  }

  // The introductions (Decisions 85 and 88): a man who stands
  // meetable takes his stamp; a stamp older than the grace,
  // with the meeting still untaken, takes his account to
  // another house for the withdrawal's season.
  final CircleFacts facts = circleFacts(
    engine: engine,
    circle: circle,
    today: today,
    bankruptcy: bankruptcy,
  );
  for (final CircleInvestor investor in circleRoster.investors) {
    final CircleMemberState? member = circle.memberFor(investor.id);
    if (member != null && member.isOpen) {
      continue;
    }
    if (member != null &&
        !member.isOpen &&
        investor.closingDate != null &&
        member.account.closedOn == investor.closingDate) {
      // His record stands closed by the record itself; there
      // is no second meeting to seek.
      continue;
    }
    if (!investor.spanOpenOn(today)) {
      continue;
    }
    final GameDate? closing = investor.closingDate;
    if (closing != null && closing.compareTo(today) <= 0) {
      continue;
    }
    if (circle.isWithdrawn(investor.id, today)) {
      continue;
    }
    final IntroductionStatus status = introductionStatus(
      investor: investor,
      circle: circle,
      book: book,
      clientRoster: clientRoster,
      circleRoster: circleRoster,
      facts: facts,
    );
    if (!status.meetable) {
      continue;
    }
    final GameDate? since = circle.meetableSince[investor.id];
    if (since == null) {
      circle.meetableSince[investor.id] = today;
      changed = true;
    } else if (today.compareTo(since.addingDays(kCircleDelayGraceDays)) >= 0) {
      circle.meetableSince.remove(investor.id);
      final RivalHouse? house = _withdrawToRival(
        circle: circle,
        rivals: rivals,
        firmSeed: firmSeed,
        investor: investor,
        today: today,
        kind: RivalInheritanceKind.circleMissed,
        key: 'missed-${investor.id}-'
            '${today.year}${today.month.toString().padLeft(2, '0')}',
      );
      circle.withdrawnUntil[investor.id] =
          today.addingDays(kCircleWithdrawalDays);
      addHouseMemorandum(
        tray: tray,
        banks: banks,
        firmSeed: firmSeed,
        id: 'memo-circle-missed-${investor.id}-'
            '${today.year}${today.month.toString().padLeft(2, '0')}',
        date: today,
        subject: 'An Introduction Missed',
        fact: house == null
            ? '${investor.name} waited on an introduction the '
                'firm did not take, and has taken his account to '
                'another house for now. The door may open again.'
            : '${investor.name} waited on an introduction the '
                'firm did not take, and has taken his account to '
                '${house.name} for now. The door may open again.',
      );
      changed = true;
    }
  }

  return changed;
}

/// Settles the circle's accounts over the mornings of (from,
/// through] (the playthrough fix build): the members'
/// accounts are client accounts of the same standing as the
/// key book's — seated with their own cash at their meetings,
/// and living on it since — so their holdings' crossings
/// settle by the same road the key book's settle by
/// (lib/client_trading.dart): dividends credit the account,
/// and a delisting resolves at its recorded terms, its
/// urged slice settled by the circle's own measure where
/// the investor's record stands in the roster. Called by
/// the session's turn settler over the same interval the
/// key book settled, under the book's anchor; the money is
/// the member's throughout (Decision 98).
void settleCircleAccounts({
  required GameEngine engine,
  required InnerCircleState circle,
  required GameDate from,
  required GameDate through,
  CircleRoster? circleRoster,
}) {
  for (final CircleMemberState member in circle.members) {
    settleClientAccountCrossings(
      engine: engine,
      account: member.account,
      from: from,
      through: through,
      onDelisting: (ClientDelistingSettlement settlement) {
        final CircleInvestor? investor = circleRoster?.forInvestor(
          member.investorID,
        );
        if (investor != null) {
          settleCircleUrgedSale(
            member: member,
            investor: investor,
            companyID: settlement.companyID,
            companyName: settlement.companyName,
            soldShares: settlement.shares,
            proceedsCents: settlement.payoutCents,
            today: settlement.date,
          );
        }
      },
    );
  }
}
