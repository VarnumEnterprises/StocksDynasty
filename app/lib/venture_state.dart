// Stocks Dynasty — venture state: the firm's venture book —
// its holdings on the Venture Desk, the stages they have
// reached, and the offers it has passed — held in the app
// layer under the save store's discipline, beside the house
// state and on the same terms.
//
// Decisions 49 and 98 hold the purses apart through all of
// it: a venture is carried on the capital of the firm alone,
// and client money is never used for a venture — the desk's
// money is the firm's cash, moved through the portfolio's
// standing mutation points, exactly as the household's pay
// and fixtures move it, and no client purse is ever read or
// touched here. Decision 77 rules the placement: the Venture
// Desk is the working surface and the Venture Ledger the
// book of record, one data model in two views — and this
// state is that one model: the desk reads it to show the
// offers and the holdings, its ledger table is drawn from
// the same holdings at their committed amounts, and the
// firm book's Venture Ledger (lib/venture_ledger.dart)
// reads it again for the book of record — each holding at
// its committed amount, the stage it has reached, what its
// landed stages settled into the firm's cash, and its
// standing value.
//
// Why the state stands in the app layer, beside the save and
// not inside it: the engine's GameSave is the Swift oracle's
// format, byte for byte, and nothing in this build reaches
// the engine — a venture's money moves the firm's cash
// through the portfolio's mutation points, and no engine
// behavior reads a syndicate book. The book therefore
// persists the way the household persists: one file per firm
// in a folder of its own inside the saves folder —
// saves/ventures/<firmID>.json — in the save's canonical
// form, written atomically inside the session's one
// serialized save chain, after the street.
//
// A holding's life (Decisions 75 and 76): the offer states
// the allotted participation and confers the role, and the
// player's decision is take it or pass. Taking it pledges
// the allotted sum from firm capital — the holding stands on
// the book at its committed amount, Not Yet Closed — and the
// money itself moves at the closing: the commitment is
// called on the closing morning, and the fees land with it.
// Each stage then lands on the record's real date as the
// turns cross it (lib/ventures.dart): a mark resets the
// holding's standing value, and the final outcome settles
// the holding and pays its last value into firm cash. A
// holding whose record carries no final outcome in the era
// stands open at the era's end at its last mark — Peru and
// the two German records by Ruling R-3, carried into Era 2's
// book exactly as they stand.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'venture_catalog.dart';

/// One venture the firm holds: its record, its committed
/// amount, what of the commitment stands paid, its standing
/// value, the stages that have landed, and whether its final
/// outcome has settled it.
class VentureHolding {
  VentureHolding({
    required this.recordID,
    required this.committedCents,
    required this.paidCents,
    required this.valueCents,
    required this.stagesLanded,
    required this.acceptedOn,
    this.settled = false,
    this.stagesStandingAtSeating = 0,
    Map<int, bool>? electionChoices,
  }) : electionChoices = electionChoices ?? <int, bool>{};

  /// The catalog record this holding stands under
  /// (lib/venture_catalog.dart).
  final String recordID;

  /// The allotted participation the firm pledged, in cents:
  /// the record's fixed ticket, taken whole or not at all.
  final int committedCents;

  /// What of the commitment stands paid into the venture, in
  /// cents: nothing before the closing, the whole commitment
  /// at a covered closing, and a part where the firm's cash
  /// could not cover the call in full — the remainder stands
  /// owing on the holding and is paid as the cash stands at
  /// later mornings, in the household owing's own discipline.
  int paidCents;

  /// The holding's standing value, in cents: its committed
  /// amount before any stage lands, and the last landed
  /// stage's mark thereafter.
  int valueCents;

  /// The stages of the record that have landed, counted from
  /// the record's head: the next stage is the record's stage
  /// at this count, and the standing reads from the last one
  /// counted.
  int stagesLanded;

  /// How many of the landed stages already stood landed
  /// when this holding came onto the book — the seeded
  /// standing's count, for a holding of the opening book
  /// (the playthrough fix build, Fix 4). Those stages are
  /// the drawing's history: they never land in play, and
  /// their fees never move in the firm's cash, so the
  /// Ledger carries their fees apart, as settled before
  /// the founding, and never inside Settled in Cash. A
  /// holding taken in play carries none: every stage it
  /// counts landed on the firm's own mornings, and its
  /// fees moved as they landed.
  final int stagesStandingAtSeating;

  /// The morning the firm took the participation. A standing
  /// holding of the opening book carries the founding
  /// morning.
  final GameDate acceptedOn;

  /// Whether the holding's final outcome has landed and
  /// settled it: a settled holding stands in the ledger as
  /// history, its last value paid, and no stage of it lands
  /// again.
  bool settled;

  /// The elections the player has decided on this holding,
  /// by stage index (Decision 113): true where the player
  /// took the offer, false where the player held out. An
  /// election stage stands unlanded until its choice stands
  /// here — the desk presents it, and the landing runs on
  /// the branch chosen. Empty on every holding whose record
  /// presents no election, and on every holding written
  /// before the election machinery stood.
  final Map<int, bool> electionChoices;

  /// The election stage this holding stands at, where one
  /// stands: the next stage, carrying an election the
  /// player has not yet decided. Null where no election
  /// waits — the ordinary standing of every holding.
  VentureStage? get pendingElection {
    final VentureStage? next = nextStage;
    if (next == null || next.election == null) {
      return null;
    }
    if (electionChoices.containsKey(stagesLanded)) {
      return null;
    }
    return next;
  }

  /// What of the commitment still stands owing, in cents.
  int get unpaidCents => committedCents - paidCents;

  /// What the holding's landed stages have paid into the
  /// firm's cash, in cents — the Venture Ledger's Settled in
  /// Cash column (Decision 77a): the fee of each fees stage
  /// that landed in play, and, where the final outcome has
  /// landed, the last value it credited whole, which stands
  /// as the holding's standing value from that landing on.
  /// A mark pays nothing: it resets the standing value and
  /// moves no cash. The figure reads what landed, in every
  /// mode: a fee is the record's own figure under any deal
  /// (Decision 51 never moves a fee), and a settled
  /// holding's standing value is the dealt value where the
  /// deal dealt one — so the Ledger states the run's own
  /// landings, as the desk does. The stages that stood
  /// landed at the seating are no part of it (the
  /// playthrough fix build, Fix 4): their fees settled
  /// before the founding, in the book the firm inherited,
  /// and never moved in the firm's cash — the Ledger
  /// carries them apart, under [settledBeforeFoundingCents].
  int get settledInCashCents {
    int total = 0;
    final VentureRecord? standing = record;
    if (standing != null) {
      final int landed = stagesLanded < standing.stages.length
          ? stagesLanded
          : standing.stages.length;
      for (int i = 0; i < landed; i++) {
        if (i < stagesStandingAtSeating) {
          continue;
        }
        final VentureStage stage = standing.stages[i];
        if (stage.kind == VentureStageKind.feesAtClosing) {
          total += stage.feeCents;
        }
      }
    }
    if (settled) {
      total += valueCents;
    }
    return total;
  }

  /// The fees of the stages that stood landed when this
  /// holding came onto the book, in cents (the playthrough
  /// fix build, Fix 4): settlements of the drawing's
  /// history, inherited with the opening book, which the
  /// Ledger states apart from Settled in Cash as settled
  /// before the founding — the cash they name moved in the
  /// house's past, never in the firm's play. Nothing for a
  /// holding taken in play, whose stages all landed on the
  /// firm's own mornings.
  int get settledBeforeFoundingCents {
    int total = 0;
    final VentureRecord? standing = record;
    if (standing != null) {
      final int seated = stagesStandingAtSeating < stagesLanded
          ? stagesStandingAtSeating
          : stagesLanded;
      final int bounded = seated < standing.stages.length
          ? seated
          : standing.stages.length;
      for (int i = 0; i < bounded; i++) {
        final VentureStage stage = standing.stages[i];
        if (stage.kind == VentureStageKind.feesAtClosing) {
          total += stage.feeCents;
        }
      }
    }
    return total;
  }

  /// The record this holding stands under, or null where the
  /// catalog no longer carries it — a holding whose record is
  /// gone states itself by its figures alone and lands no
  /// further stage.
  VentureRecord? get record => ventureRecordFor(recordID);

  /// The standing the ledger's Stage Reached column states:
  /// Not Yet Closed where no stage has landed, Fees Settled
  /// where the last landed stage was the fees, Interim Mark
  /// or Final Outcome after their own landings — the settled
  /// words of the approved drawing.
  String get stageReachedLabel {
    if (stagesLanded <= 0) {
      return 'Not Yet Closed';
    }
    final VentureRecord? standing = record;
    if (standing == null || stagesLanded > standing.stages.length) {
      return 'Not Yet Closed';
    }
    final VentureStage lastLanded = standing.stages[stagesLanded - 1];
    // A stage carrying its own word states it (the Young
    // Loan's reunification stage reads 'Interest Funded');
    // every other stage reads by its kind.
    if (lastLanded.stageWord != null) {
      return lastLanded.stageWord!;
    }
    switch (lastLanded.kind) {
      case VentureStageKind.feesAtClosing:
        // The house's own offering (Decision 126) states
        // its closing as its own: what landed there was
        // the offering's primary proceeds, not a
        // syndicate's fees.
        return recordID == kOwnOfferingRecordID
            ? 'Offering Closed'
            : 'Fees Settled';
      case VentureStageKind.interimMark:
        return 'Interim Mark';
      case VentureStageKind.finalOutcome:
        return 'Final Outcome';
    }
  }

  /// The next stage the holding awaits, or null where none
  /// stands in its record: a settled holding awaits nothing,
  /// and an open holding whose record's stages have all
  /// landed in the era is carried forward on the book.
  VentureStage? get nextStage {
    final VentureRecord? standing = record;
    if (standing == null || settled) {
      return null;
    }
    if (stagesLanded >= standing.stages.length) {
      return null;
    }
    return standing.stages[stagesLanded];
  }

  factory VentureHolding.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'VentureHolding');
    final Map<int, bool> choices = <int, bool>{};
    final Object? rawChoices = map['electionChoices'];
    if (rawChoices is List) {
      for (final Object? entry in rawChoices) {
        if (entry is List && entry.length == 2 && entry[0] is num) {
          choices[(entry[0] as num).toInt()] = entry[1] == true;
        }
      }
    }
    final String recordID = asString(map['recordID'], 'recordID');
    final int stagesLanded = asInt(map['stagesLanded'], 'stagesLanded');
    // The seating count (the playthrough fix build, Fix 4):
    // the written field governs where it stands. A holding
    // written before the field existed reads it from its
    // record's seeded standing — the drawing's stages are
    // the only ones that ever stood landed at a seating —
    // bounded by the stages the holding itself counts.
    final Object? writtenSeating = map['stagesStandingAtSeating'];
    final int stagesStandingAtSeating;
    if (writtenSeating is num) {
      stagesStandingAtSeating = writtenSeating.toInt();
    } else {
      final int seededStanding =
          ventureRecordFor(recordID)?.seededStagesLanded ?? 0;
      stagesStandingAtSeating =
          stagesLanded < seededStanding ? stagesLanded : seededStanding;
    }
    return VentureHolding(
      recordID: recordID,
      committedCents: asInt(map['committedCents'], 'committedCents'),
      paidCents: asInt(map['paidCents'], 'paidCents'),
      valueCents: asInt(map['valueCents'], 'valueCents'),
      stagesLanded: stagesLanded,
      acceptedOn: GameDate.fromJson(map['acceptedOn']),
      settled: map['settled'] == true,
      stagesStandingAtSeating: stagesStandingAtSeating,
      electionChoices: choices,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'acceptedOn': acceptedOn.toJson(),
        'committedCents': committedCents,
        if (electionChoices.isNotEmpty)
          'electionChoices': <Object?>[
            for (final int index in electionChoices.keys.toList()..sort())
              <Object?>[index, electionChoices[index]],
          ],
        'paidCents': paidCents,
        'recordID': recordID,
        if (settled) 'settled': true,
        'stagesLanded': stagesLanded,
        if (stagesStandingAtSeating != 0)
          'stagesStandingAtSeating': stagesStandingAtSeating,
        'valueCents': valueCents,
      };

  @override
  bool operator ==(Object other) =>
      other is VentureHolding &&
      other.recordID == recordID &&
      other.committedCents == committedCents &&
      other.paidCents == paidCents &&
      other.valueCents == valueCents &&
      other.stagesLanded == stagesLanded &&
      other.acceptedOn == acceptedOn &&
      other.settled == settled &&
      other.stagesStandingAtSeating == stagesStandingAtSeating &&
      _electionChoicesEqual(other.electionChoices, electionChoices);

  @override
  int get hashCode => Object.hash(
        recordID,
        committedCents,
        paidCents,
        valueCents,
        stagesLanded,
        acceptedOn,
        settled,
        stagesStandingAtSeating,
        Object.hashAll(
          electionChoices.entries.map(
            (MapEntry<int, bool> entry) =>
                Object.hash(entry.key, entry.value),
          ),
        ),
      );
}

bool _electionChoicesEqual(Map<int, bool> a, Map<int, bool> b) {
  if (a.length != b.length) {
    return false;
  }
  for (final MapEntry<int, bool> entry in a.entries) {
    if (b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}

/// One firm's whole venture book: the holdings it stands
/// behind, in the order they were taken, and the offers it
/// has passed — a passed offer is passed for good, as a
/// syndicate's books do not reopen for a house that declined.
class VentureBookState {
  VentureBookState({
    required this.openedOn,
    List<VentureHolding>? holdings,
    List<String>? passedOfferIDs,
  })  : holdings = holdings ?? <VentureHolding>[],
        passedOfferIDs = passedOfferIDs ?? <String>[];

  /// The morning the book opened: the founding morning, or
  /// the standing morning of a firm whose save predates the
  /// desk — seated late, it seats the standing book as the
  /// drawing carries it and invents no landings behind
  /// itself: stages dated before the seating stand landed in
  /// the seeded standing, and stages ahead of it land as
  /// their mornings come.
  final GameDate openedOn;

  /// The firm's venture holdings, in the order taken: the
  /// standing book first, at the seeding, and participations
  /// after, as the player takes them.
  final List<VentureHolding> holdings;

  /// The offers the player has passed, by record id.
  final List<String> passedOfferIDs;

  /// The holding standing against one record, or null.
  VentureHolding? holdingFor(String recordID) {
    for (final VentureHolding holding in holdings) {
      if (holding.recordID == recordID) {
        return holding;
      }
    }
    return null;
  }

  /// Whether the firm holds one record's venture.
  bool holdsRecord(String recordID) => holdingFor(recordID) != null;

  /// Whether the player has passed one record's offer.
  bool passedRecord(String recordID) => passedOfferIDs.contains(recordID);

  /// The book's committed total, in cents: every holding at
  /// its pledged amount, settled holdings included — the
  /// ledger's totals row reads the book as it stands.
  int get totalCommittedCents {
    int total = 0;
    for (final VentureHolding holding in holdings) {
      total += holding.committedCents;
    }
    return total;
  }

  /// The book's standing value total, in cents.
  int get totalValueCents {
    int total = 0;
    for (final VentureHolding holding in holdings) {
      total += holding.valueCents;
    }
    return total;
  }

  /// The book's settled-in-cash total, in cents: what every
  /// holding's landed stages have paid into the firm's cash
  /// — the Ledger's second totals figure, and the second
  /// line of its feed to the firm's totals.
  int get totalSettledInCashCents {
    int total = 0;
    for (final VentureHolding holding in holdings) {
      total += holding.settledInCashCents;
    }
    return total;
  }

  /// The book's settled-before-the-founding total, in
  /// cents (the playthrough fix build, Fix 4): the fees of
  /// the stages that stood landed when the book was seated
  /// — the opening book's inherited settlements, which the
  /// Ledger states apart from Settled in Cash, as the cash
  /// they name never moved in the firm's play.
  int get totalSettledBeforeFoundingCents {
    int total = 0;
    for (final VentureHolding holding in holdings) {
      total += holding.settledBeforeFoundingCents;
    }
    return total;
  }

  factory VentureBookState.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'VentureBookState');
    return VentureBookState(
      openedOn: GameDate.fromJson(map['openedOn']),
      holdings: <VentureHolding>[
        for (final Object? entry in asArray(map['holdings'], 'holdings'))
          VentureHolding.fromJson(entry),
      ],
      passedOfferIDs: <String>[
        for (final Object? entry in asArray(
            map['passedOfferIDs'] ?? const <Object?>[],
            'passedOfferIDs'))
          asString(entry, 'passedOfferIDs'),
      ],
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'holdings': <Object?>[
          for (final VentureHolding holding in holdings) holding.toJson(),
        ],
        'openedOn': openedOn.toJson(),
        if (passedOfferIDs.isNotEmpty)
          'passedOfferIDs': <Object?>[
            for (final String id in passedOfferIDs) id,
          ],
      };

  /// The canonical byte form of this book: the encoding the
  /// store writes, identical for identical books.
  String encodeCanonical() => canonicalJsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is VentureBookState &&
      other.openedOn == openedOn &&
      _holdingsEqual(other.holdings, holdings) &&
      _stringListsEqual(other.passedOfferIDs, passedOfferIDs);

  @override
  int get hashCode => Object.hash(
        openedOn,
        Object.hashAll(holdings),
        Object.hashAll(passedOfferIDs),
      );
}

bool _holdingsEqual(List<VentureHolding> a, List<VentureHolding> b) {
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

bool _stringListsEqual(List<String> a, List<String> b) {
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

/// Seats one firm's venture book at its opening: the four
/// standing holdings of the approved drawing stand on it at
/// their drawn standings — Radio Parts and the Continental
/// Trust with their fees settled, Midland Aviation at its
/// interim mark, the Caribbean Sugar Bonds not yet closed,
/// its commitment still to be called at its January 1927
/// closing — and no offer stands passed. The drawing's book
/// totals stand as drawn: $18,500 committed, $19,145 in
/// standing value.
VentureBookState seedVentureBook({required GameDate openedOn}) {
  final List<VentureHolding> seeded = <VentureHolding>[];
  for (final VentureRecord record in kEra1VentureCatalog) {
    if (!record.seeded) {
      continue;
    }
    seeded.add(
      VentureHolding(
        recordID: record.id,
        committedCents: record.allottedCents,
        paidCents: record.seededPaidCents,
        valueCents: record.seededValueCents,
        stagesLanded: record.seededStagesLanded,
        acceptedOn: openedOn,
        // The drawing's stages stand landed at the seating
        // (the playthrough fix build, Fix 4): their fees
        // are the book's inherited settlements, carried
        // apart from Settled in Cash.
        stagesStandingAtSeating: record.seededStagesLanded,
      ),
    );
  }
  return VentureBookState(openedOn: openedOn, holdings: seeded);
}
