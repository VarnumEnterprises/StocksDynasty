// Stocks Dynasty — bankruptcy state: one firm's record of
// its failures, and the dynasty's record of its closed books,
// held in the app layer under the save store's discipline.
//
// Decision 8 (Gregory, Dec 6, 2026, revised) rules the shape:
// a firm CAN fail, and at bankruptcy the PLAYER CHOOSES —
// (a) the dynasty survives with a big penalty, hit hard on
// reputation, client book, and the firm's own portfolio; or
// (b) the firm restarts from the era checkpoint. Mockup 18
// (approved) draws the moment and the two roads. The judgment
// itself is the payroll's pressure come due (the house
// economics build, Decisions 93 and 95): the cash gone, the
// payroll owing standing, and the obligations larger than
// everything the firm can raise.
//
// This file is the state of that record. One firm's own
// record — the watch the judgment keeps on an owing that
// stands unpaid, the judgment standing awaiting the player's
// choice, and the resolved failures the firm carries (the
// stain Decision 85 reads when the inner circle asks whether
// a house has ever fallen) — stands in one file per firm in
// a folder of its own inside the saves folder, as the book,
// the tray, and the household stand: saves/bankruptcies/
// <firmID>.json, canonical bytes, written atomically inside
// the session's one serialized save chain, after the house.
//
// The dynasty's record of its CLOSED books — the Legacy
// record the Legacy screen (Mockup 12) will one day read —
// stands apart from every firm: one file in a folder of its
// own, saves/legacy/record.json, written when a book closes
// and never deleted by any firm's removal. A book that
// carries on keeps its failure in its own record above; a
// book that begins again closes, and its closing stands
// here, under the name that carries over.
//
// The terms the roads run on are Mockup 18's draft terms,
// built under Gregory's Away Ruling (Dec 8, 2026): "Bankruptcy
// builds on the draft terms. The Carry On arithmetic (the
// small reserve, the standing lost, the office step-down)
// builds on Mockup 18's draft figures, plainly flagged as
// tuning in the build; the 0.4.x balance pass settles them
// against a playing game." Every draft figure stands in the
// TUNING block below, in one place, so the balance pass
// finds them together. The machinery — the judgment, the
// two roads, and the screen — stands in lib/bankruptcy.dart.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

// ---------------------------------------------------------------------------
// TUNING — the draft terms of Mockup 18 (Away Ruling, Dec 8,
// 2026; the 0.4.x balance pass settles every figure here).
// ---------------------------------------------------------------------------

/// The small reserve a firm that carries on keeps: one tenth
/// of the capital its difficulty founded it with (Decision
/// 18) — $2,500 for a Classroom house, $1,000 for a Standard
/// house, $500 for a Hardcore house. The reserve is a ceiling
/// on what is kept, never a grant: a firm that can raise less
/// than the reserve keeps what it raised.
const int kBankruptcyReserveNumerator = 1;
const int kBankruptcyReserveDenominator = 10;

/// The standing no client stands above after a firm carries
/// on: the mockup's "standing with clients and with the
/// street is lost," read as the Shaky band (Mockups 9 and 11:
/// Shaky stands below 35) with room inside it to fall further
/// and to be earned back. Every open key client's standing is
/// cut to this figure where it stood higher, and the pooled
/// book's with it.
const int kBankruptcyStandingCeiling = 20;

/// The reserve one difficulty's firm keeps on carrying on,
/// in cents: the draft share of its founding capital above.
int bankruptcyReserveCents(Difficulty difficulty) {
  return difficulty.startingCapitalCents * kBankruptcyReserveNumerator ~/
      kBankruptcyReserveDenominator;
}

/// The road a judged firm took, in the record's own words:
/// the dynasty carries on under its name, reduced — or the
/// old book closes and a new one opens at the era's start.
enum BankruptcyRoad {
  carryOn('carryOn'),
  beginAgain('beginAgain');

  const BankruptcyRoad(this.storageName);

  /// The value written in the state file and the Legacy
  /// record.
  final String storageName;

  static BankruptcyRoad fromStorageName(String name) {
    for (final BankruptcyRoad road in BankruptcyRoad.values) {
      if (road.storageName == name) {
        return road;
      }
    }
    throw FormatException('Unknown bankruptcy road: $name');
  }
}

/// One standing judgment of bankruptcy: the facts of the
/// house as the settlement left them on the morning of the
/// judgment — the cash gone, the payroll owing in its two
/// parts, and the value of everything else the firm could
/// raise. The screen (Mockup 18) states these figures; the
/// record keeps them so the statement survives the save.
class BankruptcyJudgment {
  const BankruptcyJudgment({
    required this.judgedOn,
    required this.cashCents,
    required this.holdingsValueCents,
    required this.salaryOwedCents,
    required this.shareOwedCents,
  });

  /// The morning the judgment landed: a step settlement's
  /// own morning, never a moment mid-action.
  final GameDate judgedOn;

  /// The firm's cash on that morning, in cents: the
  /// settlement paid what it covered before the judgment
  /// was read, so a standing judgment's cash is the
  /// settlement's remainder.
  final int cashCents;

  /// The firm's own holdings at that morning's prices, in
  /// cents: with the cash, everything the firm can raise.
  final int holdingsValueCents;

  /// The payroll salary standing owing, in cents.
  final int salaryOwedCents;

  /// The payroll commission share standing owing, in cents.
  final int shareOwedCents;

  /// All that stands owing to the brokers, in cents.
  int get totalOwedCents => salaryOwedCents + shareOwedCents;

  /// Everything the firm can raise, in cents: its cash and
  /// the value of its holdings together — the mockup's own
  /// measure of the moment.
  int get raisableCents => cashCents + holdingsValueCents;

  /// The obligations less everything the firm can raise:
  /// the shortfall the judgment stands on. A judgment is
  /// only recorded where this stands above zero.
  int get shortfallCents => totalOwedCents - raisableCents;

  factory BankruptcyJudgment.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'BankruptcyJudgment');
    return BankruptcyJudgment(
      judgedOn: GameDate.fromJson(map['judgedOn']),
      cashCents: asInt(map['cashCents'], 'cashCents'),
      holdingsValueCents:
          asInt(map['holdingsValueCents'], 'holdingsValueCents'),
      salaryOwedCents: asInt(map['salaryOwedCents'], 'salaryOwedCents'),
      shareOwedCents: asInt(map['shareOwedCents'], 'shareOwedCents'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'cashCents': cashCents,
        'holdingsValueCents': holdingsValueCents,
        'judgedOn': judgedOn.toJson(),
        'salaryOwedCents': salaryOwedCents,
        'shareOwedCents': shareOwedCents,
      };

  @override
  bool operator ==(Object other) =>
      other is BankruptcyJudgment &&
      other.judgedOn == judgedOn &&
      other.cashCents == cashCents &&
      other.holdingsValueCents == holdingsValueCents &&
      other.salaryOwedCents == salaryOwedCents &&
      other.shareOwedCents == shareOwedCents;

  @override
  int get hashCode => Object.hash(
        judgedOn,
        cashCents,
        holdingsValueCents,
        salaryOwedCents,
        shareOwedCents,
      );
}

/// One resolved judgment: the judgment the firm faced, the
/// morning it chose, and the road it took — the firm's own
/// record of its fall, kept for the length of the book. A
/// firm that carried on carries its events here; a firm that
/// began again leaves its event in the Legacy record
/// instead, its own book closing with it.
class BankruptcyEvent {
  const BankruptcyEvent({
    required this.judgment,
    required this.resolvedOn,
    required this.road,
  });

  /// The judgment as it stood when the choice was made.
  final BankruptcyJudgment judgment;

  /// The morning the player chose the road.
  final GameDate resolvedOn;

  /// The road taken.
  final BankruptcyRoad road;

  factory BankruptcyEvent.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'BankruptcyEvent');
    return BankruptcyEvent(
      judgment: BankruptcyJudgment.fromJson(map['judgment']),
      resolvedOn: GameDate.fromJson(map['resolvedOn']),
      road: BankruptcyRoad.fromStorageName(
        asString(map['road'], 'road'),
      ),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'judgment': judgment.toJson(),
        'resolvedOn': resolvedOn.toJson(),
        'road': road.storageName,
      };

  @override
  bool operator ==(Object other) =>
      other is BankruptcyEvent &&
      other.judgment == judgment &&
      other.resolvedOn == resolvedOn &&
      other.road == road;

  @override
  int get hashCode => Object.hash(judgment, resolvedOn, road);
}

/// One firm's whole bankruptcy record: the watch on an
/// owing that stands unpaid, the judgment awaiting the
/// player's choice where one stands, and the resolved
/// failures the firm carries.
class BankruptcyState {
  BankruptcyState({
    this.owingWatchSince,
    this.owingWatchSettledThrough,
    this.pendingJudgment,
    List<BankruptcyEvent>? events,
  }) : events = events ?? <BankruptcyEvent>[];

  /// The morning the watch began: the first settlement that
  /// left a payroll owing standing that the firm could not
  /// raise. TUNING, with the draft terms above: an owing
  /// becomes a judgment only when it has stood unpayable
  /// through one further payroll settlement — a short
  /// payroll is a stated, carried state of the house (the
  /// house economics build), and the judgment is for the
  /// owing that does not clear. Null while no watch stands.
  GameDate? owingWatchSince;

  /// The payroll anchor (the household's own lastSettledOn)
  /// as it stood when the watch began: the judgment reads a
  /// later settlement by this anchor having advanced.
  GameDate? owingWatchSettledThrough;

  /// The judgment standing awaiting the player's choice,
  /// where one stands. While it stands, the firm takes no
  /// further step: the choice is the only way forward.
  BankruptcyJudgment? pendingJudgment;

  /// The resolved failures, in the order they fell.
  final List<BankruptcyEvent> events;

  /// Whether the firm carries a bankruptcy in its record —
  /// the stain Decision 85 reads: a resolved failure, or a
  /// judgment standing now.
  bool get hasStain => events.isNotEmpty || pendingJudgment != null;

  /// The most recent resolved failure, where one stands.
  BankruptcyEvent? get lastEvent =>
      events.isEmpty ? null : events[events.length - 1];

  factory BankruptcyState.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'BankruptcyState');
    return BankruptcyState(
      owingWatchSince: map['owingWatchSince'] == null
          ? null
          : GameDate.fromJson(map['owingWatchSince']),
      owingWatchSettledThrough: map['owingWatchSettledThrough'] == null
          ? null
          : GameDate.fromJson(map['owingWatchSettledThrough']),
      pendingJudgment: map['pendingJudgment'] == null
          ? null
          : BankruptcyJudgment.fromJson(map['pendingJudgment']),
      events: <BankruptcyEvent>[
        for (final Object? entry in asArray(map['events'], 'events'))
          BankruptcyEvent.fromJson(entry),
      ],
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'events': <Object?>[
          for (final BankruptcyEvent event in events) event.toJson(),
        ],
        if (owingWatchSettledThrough != null)
          'owingWatchSettledThrough': owingWatchSettledThrough!.toJson(),
        if (owingWatchSince != null)
          'owingWatchSince': owingWatchSince!.toJson(),
        if (pendingJudgment != null)
          'pendingJudgment': pendingJudgment!.toJson(),
      };

  /// The canonical byte form of this record: the encoding
  /// the store writes, identical for identical records.
  String encodeCanonical() => canonicalJsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is BankruptcyState &&
      other.owingWatchSince == owingWatchSince &&
      other.owingWatchSettledThrough == owingWatchSettledThrough &&
      other.pendingJudgment == pendingJudgment &&
      _bankruptcyEventsEqual(other.events, events);

  @override
  int get hashCode => Object.hash(
        owingWatchSince,
        owingWatchSettledThrough,
        pendingJudgment,
        Object.hashAll(events),
      );
}

bool _bankruptcyEventsEqual(List<BankruptcyEvent> a, List<BankruptcyEvent> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

/// One closed book in the dynasty's Legacy record: the firm
/// as it stood when its book closed at a bankruptcy — the
/// name that carries over, the broker who headed it, the
/// difficulty it was founded under, the morning its book
/// opened, the morning it closed, the road its closing took,
/// and the morning the new book opened in its place.
class LegacyEntry {
  const LegacyEntry({
    required this.firmName,
    required this.headBrokerName,
    required this.difficulty,
    required this.openedOn,
    required this.closedOn,
    required this.road,
    required this.restartedOn,
  });

  /// The firm's name: the name over the door, which the new
  /// book carries over (Mockup 18).
  final String firmName;

  /// The head broker who headed the closed book.
  final String headBrokerName;

  /// The difficulty the closed book was founded under, by
  /// its engine name.
  final String difficulty;

  /// The morning the closed book opened.
  final GameDate openedOn;

  /// The morning the book closed: the judgment's own
  /// morning.
  final GameDate closedOn;

  /// The road the closing took: in this build, a book only
  /// closes by beginning again.
  final BankruptcyRoad road;

  /// The morning the new book opened in its place: the
  /// era's start, the checkpoint of Decision 8.
  final GameDate restartedOn;

  factory LegacyEntry.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'LegacyEntry');
    return LegacyEntry(
      firmName: asString(map['firmName'], 'firmName'),
      headBrokerName: asString(map['headBrokerName'], 'headBrokerName'),
      difficulty: asString(map['difficulty'], 'difficulty'),
      openedOn: GameDate.fromJson(map['openedOn']),
      closedOn: GameDate.fromJson(map['closedOn']),
      road: BankruptcyRoad.fromStorageName(
        asString(map['road'], 'road'),
      ),
      restartedOn: GameDate.fromJson(map['restartedOn']),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'closedOn': closedOn.toJson(),
        'difficulty': difficulty,
        'firmName': firmName,
        'headBrokerName': headBrokerName,
        'openedOn': openedOn.toJson(),
        'restartedOn': restartedOn.toJson(),
        'road': road.storageName,
      };

  @override
  bool operator ==(Object other) =>
      other is LegacyEntry &&
      other.firmName == firmName &&
      other.headBrokerName == headBrokerName &&
      other.difficulty == difficulty &&
      other.openedOn == openedOn &&
      other.closedOn == closedOn &&
      other.road == road &&
      other.restartedOn == restartedOn;

  @override
  int get hashCode => Object.hash(
        firmName,
        headBrokerName,
        difficulty,
        openedOn,
        closedOn,
        road,
        restartedOn,
      );
}

/// The dynasty's Legacy record: every book the dynasty has
/// closed, in the order they closed. The record the Legacy
/// screen (Mockup 12) will read when it builds; in this
/// build it is written at each closing and read by the
/// assistant, whose memory is the firm's (Decision 97).
class LegacyRecord {
  LegacyRecord({List<LegacyEntry>? entries})
      : entries = entries ?? <LegacyEntry>[];

  /// The closed books, in the order they closed.
  final List<LegacyEntry> entries;

  /// The most recent closing that stands under one firm's
  /// name, where one stands: the name is the link the record
  /// carries, the name over the door being the thing that
  /// carries over from a closed book to its successor.
  LegacyEntry? lastClosingForName(String firmName) {
    for (int i = entries.length - 1; i >= 0; i--) {
      if (entries[i].firmName == firmName) {
        return entries[i];
      }
    }
    return null;
  }

  factory LegacyRecord.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'LegacyRecord');
    return LegacyRecord(
      entries: <LegacyEntry>[
        for (final Object? entry in asArray(map['entries'], 'entries'))
          LegacyEntry.fromJson(entry),
      ],
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'entries': <Object?>[
          for (final LegacyEntry entry in entries) entry.toJson(),
        ],
      };

  /// The canonical byte form of this record.
  String encodeCanonical() => canonicalJsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is LegacyRecord && _legacyEntriesEqual(other.entries, entries);

  @override
  int get hashCode => Object.hashAll(entries);
}

bool _legacyEntriesEqual(List<LegacyEntry> a, List<LegacyEntry> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}
