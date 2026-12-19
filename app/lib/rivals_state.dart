// Stocks Dynasty — the rival houses: the other firms on the
// street, seated at the founding by the player's own choice,
// and the inheritances neglect sends them (Decision 23 and
// Decision 88).
//
// The foundations carry the choice (Decision 23, in its draft
// form as the record stands): at a new game the player chooses
// whether rival firms stand against the house at all, and how
// many — none, or up to ten. The count rides the engine's
// GameConfig from the founding, as it has since the engine was
// built; this build seats the houses themselves, as data, in
// the roster pattern of the client book and the circle: an
// authored Era 1 roster of houses in the era's own naming form
// (assets/clients/era1-rivals.json), dealt deterministically
// from the run's seed, so the same seed seats the same street
// on every device, forever.
//
// What a rival DOES in this build is exactly what Decision 88
// rules and nothing more: RIVALS INHERIT ONLY NEGLECT. No
// rival steals a contented investor, no rival takes a served
// client; business moves to a rival only where the firm's own
// conduct let it go — a circle meeting declined, an
// introduction left untaken past its grace, a member's regard
// emptied by the month's judgment, the pooled book's clients
// drifting from an over-strained staff. Each such departure
// now NAMES its house: the inheriting rival is chosen
// deterministically among the seated houses, recorded in the
// departing account's own history, stated in the tray
// memorandum the departure already writes, and kept in this
// state's ledger, so the street's gains at the firm's expense
// stand readable from real state. With no rivals seated, a
// departure stands exactly as it stood before this build — to
// another house, unnamed — and the state says so plainly.
//
// The deepening is NOT this build (Roadmap 1.3.x, Rival Firms
// Deepened): rivals hold no books here, work no orders, keep
// no standings that move, and poach no brokers. Their repute
// stands as the roster's authored word, read in the client
// book's standing words, and does not move in play. A rival in
// this build exists, is named, is visible where the morning
// could know it, and inherits — the foundation the deepening
// builds on, and the whole of it.
//
// The rivals' state is its own companion file in the one save
// chain (saves/rivals/<firmID>.json), written by the same
// chain as the book, the tray, the household, the bankruptcy
// record, the circle, and the era record, and read back
// defensively in their manner: a rivals file written before a
// field existed reads that field at its standing default, and
// a firm with no rivals file at all — every firm founded
// before this build — seats its street from the rival count
// its standing save already carries (none, for every such
// firm), and plays on.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'variation.dart';

/// The bundled Era 1 rival roster's asset path, as declared
/// in the app pubspec.
const String kRivalRosterAsset = 'assets/clients/era1-rivals.json';

/// The Era 2 rival file (the Era Transition build, Dec 13,
/// 2026): the era's new houses, loaded with the first era's
/// and merged into the one roster the founding deals from.
const String kEra2RivalRosterAsset = 'assets/clients/era2-rivals.json';

/// The Era 3 rival file (the Era 3 transition build, Dec
/// 14, 2026): the era's ten houses — the seven carried under
/// their standing ids, their Era 3 records winning at load,
/// and the era's three joining houses.
const String kEra3RivalRosterAsset = 'assets/clients/era3-rivals.json';

/// The Era 4 rival file (the Era 4 transition build, Dec
/// 14, 2026): the era's thirteen registers — the nine carried
/// houses under their standing ids, their Era 4 records
/// winning at load, and the era's four joining houses.
const String kEra4RivalRosterAsset = 'assets/clients/era4-rivals.json';

/// The Era 5 rival file (the Era 5 transition build, Dec
/// 14, 2026): the era's seventeen registers — the thirteen
/// carried houses under their standing ids, their Era 5
/// records winning at load, and the era's four joining
/// houses, the discount houses of the May Day years.
const String kEra5RivalRosterAsset = 'assets/clients/era5-rivals.json';

/// The Era 6 rival file (the Era 6 transition build, Dec
/// 16, 2026): the era's registers — the carried houses under
/// their standing ids, their Era 6 records winning at load,
/// and the era's joining houses, the online brokers of the
/// wire years, with Franklin Templeton standing from 1992
/// as its predecessor's successor.
const String kEra6RivalRosterAsset = 'assets/clients/era6-rivals.json';

/// The Era 7 rival file (the Era 7 transition build, Dec
/// 17, 2026): the era's registers — the carried houses under
/// their standing ids, their Era 7 records winning at load,
/// and the era's standing as the research states it, the
/// wire's houses consolidated and the day-trading shops
/// diminished among them.
const String kEra7RivalRosterAsset = 'assets/clients/era7-rivals.json';

/// The Era 8 rival file (the Era 8 transition build, Dec
/// 18, 2026): the era's registers — the thirteen carried
/// houses under their standing ids, their Era 8 records
/// winning at load, the era's four joining houses, the
/// application era's own, and no separate online section,
/// every house in the register standing as one.
const String kEra8RivalRosterAsset = 'assets/clients/era8-rivals.json';

/// The Era 9 rival file (the Era 9 transition build, Dec
/// 18, 2026): the era's registers — the changed houses
/// under their standing ids, their Era 9 records winning
/// at load, the era's two dated exits (E*TRADE by
/// acquisition on October 2, 2020; TD Ameritrade by
/// combination on October 6, 2020) standing in their
/// records, and the era's one arrival, the crypto house
/// of April 14, 2021. The final standing stands stated
/// exactly: fifteen houses standing, two closed inside
/// the era.
const String kEra9RivalRosterAsset = 'assets/clients/era9-rivals.json';

/// The most rival houses a founding may seat (Decision 23's
/// draft range, 0 to 10).
const int kMaxRivalHouses = 10;

/// One rival house of the roster: an authored Era 1 firm in
/// the era's naming form, what the street knows of it, and the
/// repute it stands at — the roster's own figure, read on the
/// surfaces in the client book's standing words. The names are
/// authored for the game in the period's house forms; they are
/// not portraits of real houses, exactly as the client book's
/// faces are twists and not likenesses (Decision 43's
/// discipline, carried to firms).
class RivalHouse {
  const RivalHouse({
    required this.id,
    required this.name,
    required this.knownFor,
    required this.standing,
  });

  final String id;
  final String name;

  /// What the street knows of the house, in one line: its
  /// lines of business and its manner, as the morning paper
  /// could print it.
  final String knownFor;

  /// The house's repute, 0 to 100, as the roster seats it. It
  /// does not move in this build — a rival's standing that
  /// moves with play is the deepening's machinery (Roadmap
  /// 1.3.x), and nothing here invents it.
  final int standing;

  factory RivalHouse.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'RivalHouse');
    return RivalHouse(
      id: asString(map['id'], 'id'),
      name: asString(map['name'], 'name'),
      knownFor: asString(map['knownFor'], 'knownFor'),
      standing: asInt(map['standing'], 'standing'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'name': name,
        'knownFor': knownFor,
        'standing': standing,
      };

  @override
  bool operator ==(Object other) =>
      other is RivalHouse &&
      other.id == id &&
      other.name == name &&
      other.knownFor == knownFor &&
      other.standing == standing;

  @override
  int get hashCode => Object.hash(id, name, knownFor, standing);
}

/// The Era 1 rival roster as the research record's form gives
/// it: the pool a founding deals its street from. Fourteen
/// houses stand in the pool, so a seating of any size up to
/// the ten of Decision 23's range is a real dealing and not
/// the pool read in order.
class RivalRoster {
  const RivalRoster({required this.houses});

  final List<RivalHouse> houses;

  RivalHouse? forHouse(String id) {
    for (final RivalHouse house in houses) {
      if (house.id == id) {
        return house;
      }
    }
    return null;
  }
}

/// Parses the bundled rival file. The parser is strict in the
/// client book's manner: a bundled asset that does not parse
/// is a build fault, and the founding gate says so plainly.
RivalRoster parseRivalRoster(String source) {
  final List<RivalHouse> houses = parseRivalHouseList(source);
  if (houses.length < kMaxRivalHouses) {
    throw const FormatException(
      'Rival houses: the pool cannot seat the full range of the choice.',
    );
  }
  return RivalRoster(houses: houses);
}

/// The houses of one rival file, parsed in the roster
/// parser's strict manner — the reading the Era 2 file takes,
/// whose four houses join the first era's pool at load
/// rather than seating a pool of their own.
List<RivalHouse> parseRivalHouseList(String source) {
  final Object? decoded = jsonDecode(source);
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('Rival houses: the file is not a map.');
  }
  final Object? rawHouses = decoded['houses'];
  if (rawHouses is! List<Object?>) {
    throw const FormatException('Rival houses: the houses are not a list.');
  }
  final List<RivalHouse> houses = <RivalHouse>[];
  final Set<String> seen = <String>{};
  for (final Object? entry in rawHouses) {
    final RivalHouse house = RivalHouse.fromJson(entry);
    if (house.id.isEmpty || house.name.isEmpty) {
      throw const FormatException('Rival houses: a house stands unnamed.');
    }
    if (!seen.add(house.id)) {
      throw FormatException('Rival houses: the id ${house.id} stands twice.');
    }
    if (house.standing < 0 || house.standing > 100) {
      throw FormatException(
        'Rival houses: the standing of ${house.id} stands off the scale.',
      );
    }
    houses.add(house);
  }
  return houses;
}

RivalRoster? _rivalRoster;
Future<RivalRoster>? _rivalRosterLoad;

/// The one load of the bundled rival roster, shared by every
/// reader — the founding gate, the restore, the bankruptcy
/// restart — in the starter pack's manner (lib/founding.dart):
/// the load starts as the founding flow opens, the parsed
/// roster is kept for the length of the run, and the gate
/// awaits the same load. A failed load is never replaced by
/// invented houses: the future fails, the caller says so, and
/// no street is dealt from air.
Future<RivalRoster> loadRivalRoster() {
  final RivalRoster? ready = _rivalRoster;
  if (ready != null) {
    return Future<RivalRoster>.value(ready);
  }
  return _rivalRosterLoad ??= Future.wait<String>(<Future<String>>[
    rootBundle.loadString(kRivalRosterAsset),
    rootBundle.loadString(kEra2RivalRosterAsset),
    rootBundle.loadString(kEra3RivalRosterAsset),
    rootBundle.loadString(kEra4RivalRosterAsset),
    rootBundle.loadString(kEra5RivalRosterAsset),
    rootBundle.loadString(kEra6RivalRosterAsset),
    rootBundle.loadString(kEra7RivalRosterAsset),
    rootBundle.loadString(kEra8RivalRosterAsset),
    rootBundle.loadString(kEra9RivalRosterAsset),
  ]).then((List<String> texts) {
    final RivalRoster era1 = parseRivalRoster(texts[0]);
    final List<RivalHouse> era2Houses = parseRivalHouseList(texts[1]);
    final List<RivalHouse> houses = <RivalHouse>[
      ...era1.houses,
      ...era2Houses,
    ];
    for (final RivalHouse house in <RivalHouse>[
      ...parseRivalHouseList(texts[2]),
      ...parseRivalHouseList(texts[3]),
      ...parseRivalHouseList(texts[4]),
      ...parseRivalHouseList(texts[5]),
      ...parseRivalHouseList(texts[6]),
      ...parseRivalHouseList(texts[7]),
      ...parseRivalHouseList(texts[8]),
    ]) {
      final int index = houses.indexWhere(
        (RivalHouse standing) => standing.id == house.id,
      );
      if (index >= 0) {
        houses[index] = house;
      } else {
        houses.add(house);
      }
    }
    final RivalRoster roster = RivalRoster(houses: houses);
    _rivalRoster = roster;
    return roster;
  });
}

/// The kinds of departure that carry business to a rival
/// (Decision 88): the circle's three — a meeting declined, an
/// introduction missed, a regard emptied — and the pooled
/// book's drift, the client book's one neglect departure, whose
/// clients are the anonymous many of Decision 44 and whose
/// record is the memorandum itself. Nothing else in the game
/// moves business to a rival, in this build or under the
/// ruling.
enum RivalInheritanceKind {
  circleDeclined('circleDeclined'),
  circleMissed('circleMissed'),
  circleEmptied('circleEmptied'),
  pooledDrift('pooledDrift');

  const RivalInheritanceKind(this.storageName);

  final String storageName;

  static RivalInheritanceKind fromStorageName(String name) {
    for (final RivalInheritanceKind kind in RivalInheritanceKind.values) {
      if (kind.storageName == name) {
        return kind;
      }
    }
    throw FormatException('Unknown rival inheritance kind: $name');
  }
}

/// One inheritance in the ledger: business the firm's neglect
/// sent to a named house, kept with its morning, so the
/// street's gains stand readable from real state — on the
/// Other Houses page, and in the assistant's memory.
class RivalInheritance {
  const RivalInheritance({
    required this.date,
    required this.kind,
    required this.subjectName,
    required this.rivalID,
    this.count = 1,
  });

  /// The morning the business moved.
  final GameDate date;

  final RivalInheritanceKind kind;

  /// Who went: the investor's name for the circle's
  /// departures, the pooled book for its drift.
  final String subjectName;

  /// The house that took the business, by roster id.
  final String rivalID;

  /// How many went: one for a circle departure, the month's
  /// drift count for the pooled book.
  final int count;

  factory RivalInheritance.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'RivalInheritance');
    return RivalInheritance(
      date: GameDate.fromJson(map['date']),
      kind: RivalInheritanceKind.fromStorageName(
        asString(map['kind'], 'kind'),
      ),
      subjectName: asString(map['subjectName'], 'subjectName'),
      rivalID: asString(map['rivalID'], 'rivalID'),
      count: map['count'] is int ? map['count'] as int : 1,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'date': date.toJson(),
        'kind': kind.storageName,
        'subjectName': subjectName,
        'rivalID': rivalID,
        if (count != 1) 'count': count,
      };

  @override
  bool operator ==(Object other) =>
      other is RivalInheritance &&
      other.date == date &&
      other.kind == kind &&
      other.subjectName == subjectName &&
      other.rivalID == rivalID &&
      other.count == count;

  @override
  int get hashCode => Object.hash(date, kind, subjectName, rivalID, count);
}

/// One firm's street: the rival houses seated against it, and
/// the ledger of what neglect has sent them.
class RivalsState {
  RivalsState({
    required this.seatedOn,
    required this.chosenCount,
    this.seatedFromStandingConfig = false,
    List<RivalHouse>? houses,
    List<RivalInheritance>? inheritances,
  })  : houses = houses ?? <RivalHouse>[],
        inheritances = inheritances ?? <RivalInheritance>[];

  /// The morning the street was seated: the founding morning
  /// for a firm founded under this build, the standing morning
  /// for a firm seated at its restore.
  final GameDate seatedOn;

  /// The number of rival houses the founding chose (Decision
  /// 23): the count the engine's GameConfig carries, and the
  /// count the seating dealt.
  final int chosenCount;

  /// Whether this street was seated at a restore from the
  /// rival count the firm's standing save already carried,
  /// rather than at a founding where the player made the
  /// choice: true for every firm founded before this build,
  /// whose saves carry no rivals file. The Other Houses page
  /// states the difference plainly where the street stands
  /// empty.
  final bool seatedFromStandingConfig;

  /// The seated houses, in the order the dealing seated them:
  /// the roster's own records, carried in the state so the
  /// naming of a departure never waits on the asset.
  final List<RivalHouse> houses;

  /// The inheritances neglect has sent the street, in the
  /// order they fell.
  final List<RivalInheritance> inheritances;

  /// Whether any rival stands against the firm.
  bool get hasRivals => houses.isNotEmpty;

  /// The seated house of the given id, where it stands.
  RivalHouse? houseFor(String id) {
    for (final RivalHouse house in houses) {
      if (house.id == id) {
        return house;
      }
    }
    return null;
  }

  /// The inheritances one house has taken from this firm.
  List<RivalInheritance> inheritancesFor(String rivalID) {
    return <RivalInheritance>[
      for (final RivalInheritance entry in inheritances)
        if (entry.rivalID == rivalID) entry,
    ];
  }

  factory RivalsState.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'RivalsState');
    return RivalsState(
      seatedOn: GameDate.fromJson(map['seatedOn']),
      chosenCount: map['chosenCount'] is int ? map['chosenCount'] as int : 0,
      seatedFromStandingConfig: map['seatedFromStandingConfig'] == true,
      houses: map['houses'] is List<Object?>
          ? <RivalHouse>[
              for (final Object? entry in map['houses'] as List<Object?>)
                RivalHouse.fromJson(entry),
            ]
          : <RivalHouse>[],
      inheritances: map['inheritances'] is List<Object?>
          ? <RivalInheritance>[
              for (final Object? entry
                  in map['inheritances'] as List<Object?>)
                RivalInheritance.fromJson(entry),
            ]
          : <RivalInheritance>[],
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'seatedOn': seatedOn.toJson(),
        'chosenCount': chosenCount,
        if (seatedFromStandingConfig) 'seatedFromStandingConfig': true,
        'houses': <Object?>[
          for (final RivalHouse house in houses) house.toJson(),
        ],
        if (inheritances.isNotEmpty)
          'inheritances': <Object?>[
            for (final RivalInheritance entry in inheritances) entry.toJson(),
          ],
      };

  String encodeCanonical() => canonicalJsonEncode(toJson());
}

/// Deals one firm's street (Decision 23): [count] houses from
/// the roster's pool, chosen by the run's own seed — the pool
/// ordered by the variation engine's hash of seed and house,
/// and the first [count] of that order seated, so the same
/// seed seats the same street on every device, and a larger
/// count seats a larger street from the same dealing. The
/// count is clamped to the choice's range and the pool's size:
/// a count the record cannot seat seats what stands.
RivalsState seatRivals({
  required RivalRoster roster,
  required int firmSeed,
  required int count,
  required GameDate seatedOn,
  bool fromStandingConfig = false,
}) {
  final int wanted = count < 0
      ? 0
      : count > kMaxRivalHouses
          ? kMaxRivalHouses
          : count;
  final List<RivalHouse> dealt = <RivalHouse>[...roster.houses]..sort(
      (RivalHouse a, RivalHouse b) => variationHash(
        '$firmSeed|rival-seat|${a.id}',
      ).compareTo(variationHash('$firmSeed|rival-seat|${b.id}')),
    );
  final int seated = wanted > dealt.length ? dealt.length : wanted;
  return RivalsState(
    seatedOn: seatedOn,
    chosenCount: wanted,
    seatedFromStandingConfig: fromStandingConfig,
    houses: dealt.take(seated).toList(),
  );
}

/// The house a departure goes to (Decision 88): chosen among
/// the seated houses by the run's seed and the departure's own
/// key, so the same departure in the same run names the same
/// house on every device, and no house is favored by anything
/// but the dealing. Null where no rival stands — the
/// departure then stands as it stood before this build, to
/// another house, unnamed.
RivalHouse? inheritingHouse({
  required RivalsState? rivals,
  required int firmSeed,
  required String key,
}) {
  if (rivals == null || rivals.houses.isEmpty) {
    return null;
  }
  return variationPick<RivalHouse>(
    rivals.houses,
    seed: firmSeed,
    key: 'rival-inherit|$key',
  );
}

/// Records one inheritance in the ledger: the departure's own
/// morning, kind, and subject, under the house that took the
/// business. The departing account's history and the tray's
/// memorandum carry the same naming in their own words, at
/// the same moment, by the same hand.
void recordInheritance({
  required RivalsState rivals,
  required RivalHouse house,
  required GameDate date,
  required RivalInheritanceKind kind,
  required String subjectName,
  int count = 1,
}) {
  rivals.inheritances.add(
    RivalInheritance(
      date: date,
      kind: kind,
      subjectName: subjectName,
      rivalID: house.id,
      count: count,
    ),
  );
}
