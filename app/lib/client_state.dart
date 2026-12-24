// Stocks Dynasty — client state: the per-firm book of clients,
// held in the app layer under the save store's discipline.
//
// Decisions 19 and 44 (Gregory, Dec 6, 2026) give the firm a
// hybrid book: a few named KEY clients — characters with goals,
// patience, and story — plus a POOLED book for the rest, kept as
// one aggregate with one trust meter and no invented persons.
// Decision 94 rules how a key client's standing moves: one
// conduct law — attention, execution, and results on positions
// the firm urged — tempered per client by the temperament their
// biography carries. Decision 98 makes the book the relationship
// desk, and holds the house's first accounting law over all of
// it: the firm's money and the clients' money are distinct, and
// stay visibly distinct everywhere.
//
// This file is the state of that book for one firm: which key
// clients stand in it and since when, each one's standing, the
// cash and holdings of the account the firm manages for them,
// the dated history of the relationship as it accrues, and the
// pooled book's aggregate standing. It carries no interface and
// no market data; the roster the state is seeded from and the
// screens that read it stand in lib/clients.dart.
//
// Why the state stands in the app layer, beside the save and
// not inside it: the engine's GameSave is the Swift oracle's
// format, byte for byte, and nothing in this build reaches the
// engine — no client order is placed, no step settles a client
// account, and no engine behavior reads a client's standing.
// The state therefore persists the way the tour's records
// persist, under the same discipline the save stands under: one
// file per firm, written atomically, inside the session's one
// serialized save chain, so a client book and its firm are
// never written by two hands at once (lib/saves.dart). When
// client trading lands and accounts become engine business, the
// state moves into the engine with Swift parity and the goldens
// regenerate by the established route; the file format here is
// written to be read once and carried over, not to be a second
// permanent home.
//
// The state's own JSON stands in the save's canonical form —
// sorted keys, exact integers — through the engine package's
// canonical encoder, so identical books write identical bytes.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

/// Element-wise list equality, in the engine's own helper's
/// shape; the engine keeps its copy for its saves, and the app
/// layer keeps this one for the book.
bool _etfHoldingsEqual(
  Map<String, ClientEtfHolding> a,
  Map<String, ClientEtfHolding> b,
) {
  if (a.length != b.length) {
    return false;
  }
  for (final MapEntry<String, ClientEtfHolding> entry in a.entries) {
    if (b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}

bool _listEquals<T>(List<T> a, List<T> b) {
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

/// Key-wise map equality, the same shape.
bool _mapEquals<K, V>(Map<K, V> a, Map<K, V> b) {
  if (a.length != b.length) {
    return false;
  }
  for (final MapEntry<K, V> entry in a.entries) {
    if (!b.containsKey(entry.key) || b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}

/// How fast one client's standing moves under the conduct law
/// (Decision 94): the temperament drawn from the client's
/// biography, kept as data. A slow temperament halves every
/// movement the law calls for; a quick one adds half again.
enum ClientTemperament {
  slow('slow', 'Slow to Move'),
  measured('measured', 'Even Tempered'),
  quick('quick', 'Quick to Move');

  const ClientTemperament(this.storageName, this.label);

  /// The value written in the roster file and the state file.
  final String storageName;

  /// The words the client page prints for the temperament.
  final String label;

  /// The share of a conduct movement that lands, in halves: a
  /// slow client takes one half, a measured client the whole,
  /// a quick client three halves.
  int get movementHalves {
    switch (this) {
      case ClientTemperament.slow:
        return 1;
      case ClientTemperament.measured:
        return 2;
      case ClientTemperament.quick:
        return 3;
    }
  }

  static ClientTemperament fromStorageName(String name) {
    for (final ClientTemperament value in ClientTemperament.values) {
      if (value.storageName == name) {
        return value;
      }
    }
    throw FormatException('Unknown client temperament: $name');
  }
}

/// The standing a client holds with the firm, read in the words
/// the approved cards print (Mockups 9 and 11): Shaky, Steady,
/// High. The figure stands behind the words in the state; the
/// screens print the words and the meter, never the raw count.
String clientStandingWord(int standing) {
  if (standing >= 70) {
    return 'High';
  }
  if (standing >= 35) {
    return 'Steady';
  }
  return 'Shaky';
}

/// One movement of the conduct law (Decision 94), named for the
/// driver the balance research calibrated: regard rises on
/// attention and on execution, rises and falls on the results
/// of positions the firm urged — a loss there costing more than
/// the same gain earns, the documented patience-killer — and
/// drains on neglect.
enum ClientConduct {
  attention(4),
  execution(6),
  urgedGain(5),
  urgedLoss(-9),
  neglect(-3);

  const ClientConduct(this.baseMovement);

  /// The movement before the client's temperament tempers it.
  final int baseMovement;
}

/// One dated line in a client's history with the firm: the
/// record of the relationship as it accrues — the joining, the
/// closings, and, as the drivers of the conduct law arrive in
/// play, the movements of standing they cause.
class ClientHistoryEntry {
  const ClientHistoryEntry({required this.date, required this.text});

  final GameDate date;
  final String text;

  factory ClientHistoryEntry.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'ClientHistoryEntry');
    return ClientHistoryEntry(
      date: GameDate.fromJson(map['date']),
      text: asString(map['text'], 'text'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'date': date.toJson(),
        'text': text,
      };

  @override
  bool operator ==(Object other) =>
      other is ClientHistoryEntry && other.date == date && other.text == text;

  @override
  int get hashCode => Object.hash(date, text);
}

/// One holding in a client's account: shares of one company and
/// what they cost, in the engine Portfolio's own fields, so the
/// account reads in the portfolio's presentation (Decision 98).
class ClientHolding {
  const ClientHolding({
    required this.shares,
    required this.totalCostCents,
    this.urgedShares = 0,
    this.urgedCostCents = 0,
  });

  final int shares;
  final int totalCostCents;

  /// The shares of this holding the firm urged on the client
  /// (Decision 94: results on positions the firm urged move
  /// standing by their own terms), and the cost those shares
  /// carry of the holding's whole cost. Zero where no urging
  /// stands — every lot the client's own letters bought stands
  /// at zero, and a book written before these fields existed
  /// reads them as zero. The urging itself is recorded by the
  /// counsel that does it (lib/client_trading.dart); the
  /// circle's counsel is the urging's live-play source (the
  /// inner circle build, lib/circle_state.dart), and a book
  /// client's lots stand at zero until a surface marks them.
  final int urgedShares;
  final int urgedCostCents;

  factory ClientHolding.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'ClientHolding');
    return ClientHolding(
      shares: asInt(map['shares'], 'shares'),
      totalCostCents: asInt(map['totalCostCents'], 'totalCostCents'),
      urgedShares:
          map['urgedShares'] is int ? map['urgedShares'] as int : 0,
      urgedCostCents:
          map['urgedCostCents'] is int ? map['urgedCostCents'] as int : 0,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'shares': shares,
        'totalCostCents': totalCostCents,
        if (urgedShares != 0) 'urgedCostCents': urgedCostCents,
        if (urgedShares != 0) 'urgedShares': urgedShares,
      };

  @override
  bool operator ==(Object other) =>
      other is ClientHolding &&
      other.shares == shares &&
      other.totalCostCents == totalCostCents &&
      other.urgedShares == urgedShares &&
      other.urgedCostCents == urgedCostCents;

  @override
  int get hashCode =>
      Object.hash(shares, totalCostCents, urgedShares, urgedCostCents);
}

/// A client's standing in the First Index Investment
/// Trust (Era 5, Decision 135, choice 7): the units the
/// account holds and what they cost, the fund's own
/// arithmetic standing in lib/index_fund.dart. Units stand
/// in thousandths, so the record stays in exact integers
/// in the book's canonical form. The firm holds no
/// position of its own in the fund, in either of the
/// fund's seasons — this record stands only in a client's
/// account.
class IndexFundHolding {
  const IndexFundHolding({this.unitsMilli = 0, this.costCents = 0});

  /// The fund units held, in thousandths of a unit.
  final int unitsMilli;

  /// What the holding cost the client, in cents, the load
  /// included where a load stood.
  final int costCents;

  bool get isEmpty => unitsMilli <= 0;

  factory IndexFundHolding.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'IndexFundHolding');
    return IndexFundHolding(
      unitsMilli: asInt(map['unitsMilli'], 'unitsMilli'),
      costCents: asInt(map['costCents'], 'costCents'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'costCents': costCents,
        'unitsMilli': unitsMilli,
      };

  @override
  bool operator ==(Object other) =>
      other is IndexFundHolding &&
      other.unitsMilli == unitsMilli &&
      other.costCents == costCents;

  @override
  int get hashCode => Object.hash(unitsMilli, costCents);
}

/// One client's standing in one exchange-traded fund
/// (Decision 145, Dec 16, 2026): whole shares and what they
/// cost, the fund held in the client's own account as the
/// index fund's holding stands — client money, never the
/// money of the firm (Decision 98). The funds' record and
/// pricing stand in lib/exchange_traded_funds.dart.
class ClientEtfHolding {
  const ClientEtfHolding({this.shares = 0, this.costCents = 0});

  /// The whole shares held.
  final int shares;

  /// What the holding cost the client, in cents, the
  /// commission included where a commission stood.
  final int costCents;

  bool get isEmpty => shares <= 0;

  factory ClientEtfHolding.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'ClientEtfHolding');
    return ClientEtfHolding(
      shares: asInt(map['shares'], 'shares'),
      costCents: asInt(map['costCents'], 'costCents'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'costCents': costCents,
    'shares': shares,
  };

  @override
  bool operator ==(Object other) =>
      other is ClientEtfHolding &&
      other.shares == shares &&
      other.costCents == costCents;

  @override
  int get hashCode => Object.hash(shares, costCents);
}

/// One key client's standing in one firm's book: the account the
/// firm manages, and the relationship's own record.
class ClientAccountState {
  ClientAccountState({
    required this.clientID,
    required this.joinedOn,
    required this.standing,
    this.cashCents = 0,
    Map<String, ClientHolding>? holdings,
    this.closedOn,
    List<ClientHistoryEntry>? history,
    this.instructionOverride,
    this.brokerID,
    this.indexFund = const IndexFundHolding(),
    Map<String, ClientEtfHolding>? etfHoldings,
    this.wireOpenedOn,
    Map<String, int>? wireFractionalMilliShares,
  })  : holdings = holdings ?? <String, ClientHolding>{},
        etfHoldings = etfHoldings ?? <String, ClientEtfHolding>{},
        wireFractionalMilliShares =
            wireFractionalMilliShares ?? <String, int>{},
        history = history ?? <ClientHistoryEntry>[];

  /// The roster id of the client (lib/clients.dart).
  final String clientID;

  /// The morning the client joined this firm's book.
  final GameDate joinedOn;

  /// The standing figure, 0 to 100, behind the printed word.
  int standing;

  /// Cash in the client's account, in cents. Client money: held
  /// with the firm, never the money of the firm (Decision 98).
  int cashCents;

  /// Shares held in the client's account, by company id.
  final Map<String, ClientHolding> holdings;

  /// The morning the account closed, where it has: the client's
  /// span ended — a retirement, a death, a ruin — and the book
  /// keeps the name and the record (Decision 90).
  GameDate? closedOn;

  /// The standing instruction as the client last changed it by
  /// letter, where they have (the tray build, Decision 96): the
  /// correspondence carried a decision, the firm accepted it,
  /// and the new instruction stands here in place of the
  /// roster's opening one, which the detail page prints where
  /// this stands null. A book written before this field existed
  /// reads it as null — the opening instruction stands.
  String? instructionOverride;

  /// The broker whose book this account stands in (Decision
  /// 93): the commissions the account produces are that
  /// broker's book's commissions, and his pay share is drawn
  /// on them (lib/house_state.dart). Null stands for the head
  /// broker's book — the only book there was until staffing
  /// (Decision 34) hires brokers of its own — and a book
  /// written before accounts named their brokers reads null
  /// here, the head broker's book by the same standing. The
  /// naming is the player's to move (lib/staffing.dart): an
  /// account joins the head broker's book as it arrives, and
  /// stands where the player seats it thereafter — no arrival
  /// and no restore ever moves it in silence.
  String? brokerID;

  /// The account's standing in the index fund (Era 5,
  /// Decision 135, choice 7), where the desk has placed the
  /// client in it or the client holds it directly. Empty
  /// on every account written before the fund was built,
  /// and on every account the fund never touched.
  IndexFundHolding indexFund;

  /// The account's exchange-traded fund holdings, by fund
  /// id (Decision 145): whole shares in the client's own
  /// account, the exact inverse of the index fund's
  /// standing — born on an exchange, held by either book.
  /// Empty on every account written before the funds were
  /// built, and on every account the funds never touched.
  final Map<String, ClientEtfHolding> etfHoldings;

  /// The morning the client's wire account opened beside
  /// the advised account (Decision 146, Dec 16, 2026): the
  /// firm's own wire, web form, from 1996 — the client
  /// enters his own orders there, no recommendation is
  /// given inside it, and the advised account stands
  /// undisplaced beside it. Null where the wire stands
  /// unopened for this client, and on every account written
  /// before the wire was built.
  GameDate? wireOpenedOn;

  /// The account's fractional share standings on the wire,
  /// by company id, in thousandths of a share (Decision
  /// 184): the wire's own bookkeeping, at the Fidelity
  /// form's precision of a thousandth of a share, keyed
  /// January 29, 2020 — fractions are the house's
  /// bookkeeping and do not travel: a transfer liquidates
  /// them, in the houses' own terms, and no transfer
  /// stands in the game. Empty on every account written
  /// before the fractional form was built, and on every
  /// account that never dealt in fractions.
  final Map<String, int> wireFractionalMilliShares;

  /// The relationship's record, in the order it accrued.
  final List<ClientHistoryEntry> history;

  bool get isClosed => closedOn != null;

  /// The account's holdings value at the prices visible on
  /// [asOf], in the portfolio's own arithmetic: an unpriced
  /// holding carries no value, as on the firm's own page.
  int holdingsValueCents({
    required MarketDataPack pack,
    required GameDate asOf,
  }) {
    int total = 0;
    for (final MapEntry<String, ClientHolding> entry in holdings.entries) {
      final PricePoint? point = pack.priceOf(entry.key, asOf: asOf);
      if (point != null) {
        total += point.closeEighths.settlementCents(shares: entry.value.shares);
      }
    }
    // The wire's fractional standings (Decision 184):
    // a fraction's value is its share of the whole
    // share's price at the morning, settled half-up once
    // per name, on the dividend settlement's discipline.
    for (final MapEntry<String, int> entry
        in wireFractionalMilliShares.entries) {
      final PricePoint? point = pack.priceOf(entry.key, asOf: asOf);
      if (point != null) {
        final int perShareCents = point.closeEighths.settlementCents(
          shares: 1,
        );
        total += (perShareCents * entry.value + 500) ~/ 1000;
      }
    }
    return total;
  }

  /// The account's whole value: its cash and its holdings.
  int accountValueCents({
    required MarketDataPack pack,
    required GameDate asOf,
  }) {
    return cashCents + holdingsValueCents(pack: pack, asOf: asOf);
  }

  /// Applies one movement of the conduct law (Decision 94),
  /// tempered by this client's temperament, and returns the
  /// standing word standing before the movement, so the caller
  /// can record a crossing in the history where one happened.
  /// The movement is rounded in halves: a slow client's +4
  /// lands as +2, a quick client's as +6, and a movement that
  /// tempers to less than one point still lands as one point in
  /// its own direction — the law never reads as nothing.
  String applyConduct(ClientConduct conduct, ClientTemperament temperament) {
    final String before = clientStandingWord(standing);
    final int halves = conduct.baseMovement * temperament.movementHalves;
    int movement = halves ~/ 2;
    if (movement == 0 && halves != 0) {
      movement = halves > 0 ? 1 : -1;
    }
    standing = (standing + movement).clamp(0, 100);
    return before;
  }

  factory ClientAccountState.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'ClientAccountState');
    final Map<String, ClientHolding> holdings = <String, ClientHolding>{};
    final Object? rawHoldings = map['holdings'];
    if (rawHoldings is Map<String, Object?>) {
      for (final MapEntry<String, Object?> entry in rawHoldings.entries) {
        holdings[entry.key] = ClientHolding.fromJson(entry.value);
      }
    }
    return ClientAccountState(
      clientID: asString(map['clientID'], 'clientID'),
      joinedOn: GameDate.fromJson(map['joinedOn']),
      standing: asInt(map['standing'], 'standing'),
      cashCents: asInt(map['cashCents'], 'cashCents'),
      holdings: holdings,
      closedOn: map['closedOn'] == null
          ? null
          : GameDate.fromJson(map['closedOn']),
      instructionOverride: map['instructionOverride'] is String
          ? map['instructionOverride'] as String
          : null,
      brokerID: map['brokerID'] is String ? map['brokerID'] as String : null,
      indexFund: map['indexFund'] == null
          ? const IndexFundHolding()
          : IndexFundHolding.fromJson(map['indexFund']),
      etfHoldings: <String, ClientEtfHolding>{
        for (final MapEntry<String, Object?> entry
            in (map['etfHoldings'] as Map<String, Object?>? ??
                    const <String, Object?>{})
                .entries)
          entry.key: ClientEtfHolding.fromJson(entry.value),
      },
      wireOpenedOn: map['wireOpenedOn'] == null
          ? null
          : GameDate.fromJson(map['wireOpenedOn']),
      wireFractionalMilliShares: <String, int>{
        for (final MapEntry<String, Object?> entry
            in (map['wireFractionalMilliShares'] as Map<String, Object?>? ??
                    const <String, Object?>{})
                .entries)
          entry.key: (entry.value as num).toInt(),
      },
      history: <ClientHistoryEntry>[
        for (final Object? entry in asArray(map['history'], 'history'))
          ClientHistoryEntry.fromJson(entry),
      ],
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        if (brokerID != null) 'brokerID': brokerID,
        'cashCents': cashCents,
        'clientID': clientID,
        if (closedOn != null) 'closedOn': closedOn!.toJson(),
        'history': <Object?>[
          for (final ClientHistoryEntry entry in history) entry.toJson(),
        ],
        'holdings': <String, Object?>{
          for (final MapEntry<String, ClientHolding> entry
              in holdings.entries)
            entry.key: entry.value.toJson(),
        },
        if (!indexFund.isEmpty) 'indexFund': indexFund.toJson(),
        if (etfHoldings.isNotEmpty)
          'etfHoldings': <String, Object?>{
            for (final MapEntry<String, ClientEtfHolding> entry
                in etfHoldings.entries)
              entry.key: entry.value.toJson(),
          },
        if (wireOpenedOn != null) 'wireOpenedOn': wireOpenedOn!.toJson(),
        if (wireFractionalMilliShares.isNotEmpty)
          'wireFractionalMilliShares': wireFractionalMilliShares,
        if (instructionOverride != null)
          'instructionOverride': instructionOverride,
        'joinedOn': joinedOn.toJson(),
        'standing': standing,
      };

  @override
  bool operator ==(Object other) =>
      other is ClientAccountState &&
      other.clientID == clientID &&
      other.joinedOn == joinedOn &&
      other.standing == standing &&
      other.cashCents == cashCents &&
      other.closedOn == closedOn &&
      other.instructionOverride == instructionOverride &&
      other.brokerID == brokerID &&
      other.indexFund == indexFund &&
      _etfHoldingsEqual(other.etfHoldings, etfHoldings) &&
      other.wireOpenedOn == wireOpenedOn &&
      _mapEquals(other.wireFractionalMilliShares, wireFractionalMilliShares) &&
      _mapEquals(other.holdings, holdings) &&
      _listEquals(other.history, history);

  @override
  int get hashCode => Object.hash(
        clientID,
        joinedOn,
        standing,
        cashCents,
        closedOn,
        instructionOverride,
        brokerID,
        indexFund,
        Object.hashAll(
          etfHoldings.entries.map(
            (MapEntry<String, ClientEtfHolding> e) =>
                Object.hash(e.key, e.value),
          ),
        ),
        wireOpenedOn,
        Object.hashAll(
          wireFractionalMilliShares.entries.map(
            (MapEntry<String, int> e) => Object.hash(e.key, e.value),
          ),
        ),
        Object.hashAll(
          holdings.entries.map(
            (MapEntry<String, ClientHolding> e) =>
                Object.hash(e.key, e.value),
          ),
        ),
        Object.hashAll(history),
      );
}

/// The pooled book's aggregate standing (Decisions 19 and 44):
/// a count of clients, their combined funds, and the one trust
/// meter the summary card carries. No person stands in it, and
/// no name is ever drawn from it.
class PooledBookState {
  PooledBookState({
    required this.clientCount,
    required this.combinedFundsCents,
    required this.standing,
    this.brokerID,
  });

  /// The number of pooled clients in the book.
  int clientCount;

  /// Their combined funds, in cents. Client money, held with
  /// the firm (Decision 98).
  int combinedFundsCents;

  /// The book's standing figure, behind the printed word.
  int standing;

  /// The broker whose book the pooled book stands in
  /// (Decisions 93 and 34), under the key accounts' own
  /// discipline: null stands for the head broker's book, a
  /// book written before the pooled book named its broker
  /// reads null here, and the naming is the player's to move
  /// on the staffing page (lib/staffing.dart).
  String? brokerID;

  factory PooledBookState.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'PooledBookState');
    return PooledBookState(
      clientCount: asInt(map['clientCount'], 'clientCount'),
      combinedFundsCents: asInt(map['combinedFundsCents'], 'combinedFundsCents'),
      standing: asInt(map['standing'], 'standing'),
      brokerID: map['brokerID'] is String ? map['brokerID'] as String : null,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        if (brokerID != null) 'brokerID': brokerID,
        'clientCount': clientCount,
        'combinedFundsCents': combinedFundsCents,
        'standing': standing,
      };

  @override
  bool operator ==(Object other) =>
      other is PooledBookState &&
      other.clientCount == clientCount &&
      other.combinedFundsCents == combinedFundsCents &&
      other.standing == standing &&
      other.brokerID == brokerID;

  @override
  int get hashCode =>
      Object.hash(clientCount, combinedFundsCents, standing, brokerID);
}

/// One firm's whole client book: the key clients standing in
/// it, the pooled book, and the facts the book's own growth
/// reads — the morning it opened and the difficulty whose
/// starting position seated it (Decision 18).
class ClientBookState {
  ClientBookState({
    required this.openedOn,
    required this.difficulty,
    required List<ClientAccountState> clients,
    required this.pooled,
    this.accountsSettledThrough,
  }) : clients = List<ClientAccountState>.of(clients);

  /// The morning the book opened: the founding morning for a
  /// founded firm; for a firm restored from a save that predates
  /// the book, the morning of the restore that seated it.
  final GameDate openedOn;

  /// The difficulty the firm was founded under, by its engine
  /// name — the starting position of Decision 18 reads it.
  final String difficulty;

  /// The key clients who have joined the book, in joining order.
  final List<ClientAccountState> clients;

  /// The pooled book's aggregate standing.
  final PooledBookState pooled;

  /// The morning the key accounts' own settlements stand
  /// read through (the playthrough fix build): the dividends
  /// and delisting resolutions of the accounts' holdings are
  /// settled over the mornings since this anchor by the
  /// turn's client settlement (lib/client_trading.dart), and
  /// the anchor advances with each settlement, the
  /// household's own anchor discipline. A book seated by a
  /// founding carries the founding morning here. A book
  /// written before the anchor existed reads null: its first
  /// settlement under this build sets the anchor at its own
  /// morning and settles nothing behind it — no history is
  /// invented for the mornings the book stood unwatched.
  GameDate? accountsSettledThrough;

  /// The account standing against one roster id, or null where
  /// the client has not joined this firm's book.
  ClientAccountState? accountFor(String clientID) {
    for (final ClientAccountState account in clients) {
      if (account.clientID == clientID) {
        return account;
      }
    }
    return null;
  }

  /// The key clients whose accounts stand open.
  List<ClientAccountState> get openAccounts {
    return <ClientAccountState>[
      for (final ClientAccountState account in clients)
        if (!account.isClosed) account,
    ];
  }

  /// All client money held with the firm, in cents: every key
  /// account's cash and the pooled book's combined funds. The
  /// figure the book's money band prints against the firm's own
  /// cash, so the two purses never blur (Decision 98).
  int get clientCashHeldCents {
    int total = pooled.combinedFundsCents;
    for (final ClientAccountState account in clients) {
      total += account.cashCents;
    }
    return total;
  }

  factory ClientBookState.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'ClientBookState');
    return ClientBookState(
      openedOn: GameDate.fromJson(map['openedOn']),
      difficulty: asString(map['difficulty'], 'difficulty'),
      clients: <ClientAccountState>[
        for (final Object? entry in asArray(map['clients'], 'clients'))
          ClientAccountState.fromJson(entry),
      ],
      pooled: PooledBookState.fromJson(map['pooled']),
      accountsSettledThrough: map['accountsSettledThrough'] == null
          ? null
          : GameDate.fromJson(map['accountsSettledThrough']),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        if (accountsSettledThrough != null)
          'accountsSettledThrough': accountsSettledThrough!.toJson(),
        'clients': <Object?>[
          for (final ClientAccountState account in clients) account.toJson(),
        ],
        'difficulty': difficulty,
        'openedOn': openedOn.toJson(),
        'pooled': pooled.toJson(),
      };

  /// The canonical byte form of this book: the encoding the
  /// store writes, identical for identical books.
  String encodeCanonical() => canonicalJsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is ClientBookState &&
      other.openedOn == openedOn &&
      other.difficulty == difficulty &&
      _listEquals(other.clients, clients) &&
      other.pooled == pooled &&
      other.accountsSettledThrough == accountsSettledThrough;

  @override
  int get hashCode => Object.hash(
        openedOn,
        difficulty,
        Object.hashAll(clients),
        pooled,
        accountsSettledThrough,
      );
}
