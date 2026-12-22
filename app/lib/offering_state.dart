// Stocks Dynasty — offering state: the firm's New Issues
// book — the participations it has taken at the era's
// offerings, in the firm's name and in its clients' names,
// and the offers it has passed — held in the app layer under
// the save store's discipline, beside the venture book and
// on the same terms.
//
// Why the state stands in the app layer, beside the save and
// not inside it: the engine's GameSave is the Swift oracle's
// format, byte for byte, and the offering record itself
// stands in the pack (the engine's offering.dart) — what
// stands here is only the firm's own takings against those
// records. The book persists the way the venture book
// persists: one file per firm in a folder of its own inside
// the saves folder — saves/offerings/<firmID>.json — in the
// save's canonical form, written atomically inside the
// session's one serialized save chain, after the venture
// book.
//
// The purses stay apart through all of it (Decisions 98 and
// 236): a firm participation moves the firm's cash through
// the portfolio's standing mutation points; a client
// participation moves that client's own cash in that
// client's own account, and its shares land in that
// account's holdings — no firm settlement ever touches
// client money, and no client settlement ever touches the
// firm's, in either direction, at the taking, at the seating,
// at a stage, or at a refund.
//
// A participation's life (Decisions 231 to 238): the
// allotment is taken on the offering morning at the offering
// price, and the money moves at the taking. A roster
// participation then stands held between its two mornings
// and seats as a position on the first-trading morning — in
// the firm's portfolio, or in the client's account — and
// trades thereafter on the standing gate. An off-roster
// participation resolves in stages on its record's dates and
// is never a held position. A participation in an offering
// that never completes settles with its money returned
// entire on the withdrawal morning, and no loss stands
// booked on the subscription in either book.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

/// One taking at one offering, in one purse: the offering it
/// stands against, whose money took it, the shares taken and
/// the price they were taken at, and the standings of its
/// life between the two mornings and after.
class OfferingParticipation {
  OfferingParticipation({
    required this.offeringID,
    required this.clientID,
    required this.shares,
    required this.priceCents,
    required this.takenOn,
    this.valueCents = 0,
    this.stagesLanded = 0,
    this.seated = false,
    this.refunded = false,
    this.settled = false,
  });

  /// The offering record this taking stands against (the
  /// pack's offering.dart).
  final String offeringID;

  /// The client account the taking stands in, where it is a
  /// client's: the account's roster id. Null stands for the
  /// firm book — the taking is the firm's, in the firm name.
  final String? clientID;

  /// The shares taken: the fixed ticket's allotted
  /// participation whole, or the size the taking named
  /// inside the offer's range.
  final int shares;

  /// The offering price the shares were taken at, in cents
  /// per share: the record's price at the taking, kept on
  /// the participation so the taking states its own terms
  /// whatever the record later carries.
  final int priceCents;

  /// The offering morning the taking was made.
  final GameDate takenOn;

  /// The participation's standing value, in cents: its cost
  /// at the taking, and the last landed stage's mark
  /// thereafter, on an off-roster participation. A roster
  /// participation carries its cost here until it seats, and
  /// its value stands in the book it seated into thereafter.
  int valueCents;

  /// The stages of the offering's record that have landed
  /// against this participation, counted from the record's
  /// head (an off-roster standing; a roster participation
  /// lands no stages).
  int stagesLanded;

  /// Whether a roster participation has seated: its shares
  /// stand in the portfolio or the account as a position,
  /// from the first-trading morning.
  bool seated;

  /// Whether an offering that never completed has returned
  /// this taking's money entire (Decision 238).
  bool refunded;

  /// Whether an off-roster participation's final outcome has
  /// landed and settled it.
  bool settled;

  /// Whether the taking is the firm's own.
  bool get isFirm => clientID == null;

  /// The taking's whole sum, in cents: the shares at the
  /// price they were taken at — the sum that moved at the
  /// taking, and the sum a withdrawal returns entire.
  int get totalCents => shares * priceCents;

  factory OfferingParticipation.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'OfferingParticipation');
    return OfferingParticipation(
      offeringID: asString(map['offeringID'], 'offeringID'),
      clientID: map['clientID'] == null
          ? null
          : asString(map['clientID'], 'clientID'),
      shares: asInt(map['shares'], 'shares'),
      priceCents: asInt(map['priceCents'], 'priceCents'),
      takenOn: GameDate.fromJson(map['takenOn']),
      valueCents: map['valueCents'] == null
          ? 0
          : asInt(map['valueCents'], 'valueCents'),
      stagesLanded: map['stagesLanded'] == null
          ? 0
          : asInt(map['stagesLanded'], 'stagesLanded'),
      seated: map['seated'] == true,
      refunded: map['refunded'] == true,
      settled: map['settled'] == true,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        if (clientID != null) 'clientID': clientID,
        'offeringID': offeringID,
        'priceCents': priceCents,
        if (refunded) 'refunded': true,
        if (seated) 'seated': true,
        if (settled) 'settled': true,
        'shares': shares,
        'stagesLanded': stagesLanded,
        'takenOn': takenOn.toJson(),
        'valueCents': valueCents,
      };

  @override
  bool operator ==(Object other) =>
      other is OfferingParticipation &&
      other.offeringID == offeringID &&
      other.clientID == clientID &&
      other.shares == shares &&
      other.priceCents == priceCents &&
      other.takenOn == takenOn &&
      other.valueCents == valueCents &&
      other.stagesLanded == stagesLanded &&
      other.seated == seated &&
      other.refunded == refunded &&
      other.settled == settled;

  @override
  int get hashCode => Object.hash(
        offeringID,
        clientID,
        shares,
        priceCents,
        takenOn,
        valueCents,
        stagesLanded,
        seated,
        refunded,
        settled,
      );
}

/// One firm's whole New Issues book: the participations it
/// stands behind, in the order they were taken, and the
/// offers it has passed — a passed offer is passed for good,
/// in the purse that passed it, as a syndicate's books do not
/// reopen for a house that declined.
class OfferingBookState {
  OfferingBookState({
    required this.openedOn,
    List<OfferingParticipation>? participations,
    List<String>? passedKeys,
  })  : participations = participations ?? <OfferingParticipation>[],
        passedKeys = passedKeys ?? <String>[];

  /// The morning the book opened: the founding morning, or
  /// the standing morning of a firm whose save predates the
  /// desk — seated late, it seats an empty book, the desk's
  /// population standing in the pack and not in any standing
  /// the seating could invent.
  final GameDate openedOn;

  /// The firm's participations, the firm's and its clients'
  /// together in the order taken, each stating its own
  /// purse on its face.
  final List<OfferingParticipation> participations;

  /// The offers the player has passed, by standing key: the
  /// offering's own identifier for a pass in the firm name,
  /// and the identifier and the client's together for a pass
  /// in a client's name (see [passKey]).
  final List<String> passedKeys;

  /// The standing key of one purse's pass on one offering:
  /// the offering's identifier alone for the firm book, and
  /// the identifier and the client's identifier together
  /// for a client's pass.
  static String passKey(String offeringID, String? clientID) {
    return clientID == null ? offeringID : '$offeringID@$clientID';
  }

  /// The participation standing against one offering in one
  /// purse, or null: the firm's where [clientID] stands null,
  /// and one client's where it names the account.
  OfferingParticipation? participationFor(
    String offeringID, {
    String? clientID,
  }) {
    for (final OfferingParticipation participation in participations) {
      if (participation.offeringID == offeringID &&
          participation.clientID == clientID) {
        return participation;
      }
    }
    return null;
  }

  /// Every participation standing against one offering, in
  /// the order taken.
  List<OfferingParticipation> participationsFor(String offeringID) {
    return <OfferingParticipation>[
      for (final OfferingParticipation participation in participations)
        if (participation.offeringID == offeringID) participation,
    ];
  }

  /// Whether one purse has passed one offering.
  bool passedOffering(String offeringID, {String? clientID}) {
    return passedKeys.contains(passKey(offeringID, clientID));
  }

  factory OfferingBookState.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'OfferingBookState');
    return OfferingBookState(
      openedOn: GameDate.fromJson(map['openedOn']),
      participations: <OfferingParticipation>[
        for (final Object? entry
            in asArray(map['participations'], 'participations'))
          OfferingParticipation.fromJson(entry),
      ],
      passedKeys: <String>[
        for (final Object? entry
            in asArray(map['passedKeys'] ?? const <Object?>[], 'passedKeys'))
          asString(entry, 'passedKeys'),
      ],
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'openedOn': openedOn.toJson(),
        'participations': <Object?>[
          for (final OfferingParticipation participation in participations)
            participation.toJson(),
        ],
        if (passedKeys.isNotEmpty)
          'passedKeys': <Object?>[
            for (final String key in passedKeys) key,
          ],
      };

  /// The canonical byte form of this book: the encoding the
  /// store writes, identical for identical books.
  String encodeCanonical() => canonicalJsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is OfferingBookState &&
      other.openedOn == openedOn &&
      _participationsEqual(other.participations, participations) &&
      _stringListsEqual(other.passedKeys, passedKeys);

  @override
  int get hashCode => Object.hash(
        openedOn,
        Object.hashAll(participations),
        Object.hashAll(passedKeys),
      );
}

bool _participationsEqual(
  List<OfferingParticipation> a,
  List<OfferingParticipation> b,
) {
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

/// Seats one firm's New Issues book at its opening: an empty
/// book. The desk's population stands in the pack the firm
/// plays — the researched offerings land era by era in the
/// data (Decision 240) — and no standing of the drawing is
/// seated here, the drawing's names being illustrative and
/// its book the player's to make.
OfferingBookState seedOfferingBook({required GameDate openedOn}) {
  return OfferingBookState(openedOn: openedOn);
}
