/// The offering record: one era offering of new shares, as the
/// pack carries it — its two mornings, its price, its allotment
/// terms, its population kind, its announcement lead, and its
/// date standing (the 0.15.x line, Decisions 231 to 240).
///
/// The offering is a record kind of the pack, beside the
/// companies, the series, and the corporate-action logs: a pack
/// written before the offering record existed carries no
/// offerings field and decodes with an empty list, exactly as
/// the corporate-action log and the price unit decoded before
/// them (see MarketDataPack in company.dart).
///
/// The record states what the research settled and nothing
/// more. An offering whose dates stand at the bounded tier of
/// Decision 234 says so on its face, in its own words; an
/// offering that never completed says so in its data — the
/// surface states that standing only when its morning has
/// come, never ahead of it, as the game has no look-ahead.
library;

import 'company.dart' show VerificationStatus;
import 'game_date.dart';
import 'json_codec.dart';
import 'sorting.dart';

/// Which population of the era's offerings one record belongs
/// to (Decision 232): both kinds stand in the line, each in
/// the form its evidence supports.
enum OfferingKind {
  /// A name entering the verified tradable universe: a taken
  /// allotment is shares, held from the first-trading morning
  /// and traded thereafter on the standing gate.
  rosterArrival('rosterArrival', 'Roster Arrival'),

  /// A name the packs never carry — listed on another
  /// exchange, traded briefly, or failed before a series
  /// could stand. It joins no board, carries no first-trading
  /// date, and a taken participation resolves in stages on
  /// its record dates, never as a held position.
  offRosterStaged('offRosterStaged', 'Off the Roster');

  final String rawValue;

  /// The kind's name, as the desk states it.
  final String label;
  const OfferingKind(this.rawValue, this.label);

  static OfferingKind fromJson(Object? json) {
    final raw = asString(json, 'OfferingKind');
    for (final value in OfferingKind.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown OfferingKind: $raw');
  }

  String toJson() => rawValue;
}

/// The tier a record's dates stand at (Decision 234): exact
/// where the research settled a first-trading date, and the
/// bounded claim — evidenced trading by a stated date, stated
/// honestly in words — where it did not.
enum OfferingDateStanding {
  exact('exact'),
  boundedClaim('boundedClaim');

  final String rawValue;
  const OfferingDateStanding(this.rawValue);

  static OfferingDateStanding fromJson(Object? json) {
    final raw = asString(json, 'OfferingDateStanding');
    for (final value in OfferingDateStanding.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown OfferingDateStanding: $raw');
  }

  String toJson() => rawValue;
}

/// The sizing form an offering's allotment takes (Decision
/// 235, applying Decision 75's evolution to offerings): the
/// fixed ticket, under which the offer states the allotted
/// participation and the decision is take it or pass, or the
/// offer-range form of the negotiated era, under which the
/// offer states a range and the taking names its size inside
/// it. The form an offering takes is stated by its own
/// record — the research record's dating, carried as data —
/// never by a global switch in the machinery.
enum OfferingSizingForm {
  fixedTicket('fixedTicket'),
  offerRange('offerRange');

  final String rawValue;
  const OfferingSizingForm(this.rawValue);

  static OfferingSizingForm fromJson(Object? json) {
    final raw = asString(json, 'OfferingSizingForm');
    for (final value in OfferingSizingForm.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown OfferingSizingForm: $raw');
  }

  String toJson() => rawValue;
}

/// One stage of an off-roster offering's resolution (Decision
/// 232, on the venture desk's staged discipline of Decision
/// 76): its kind, its real date, the participation's standing
/// value after it lands, and the fee it pays where it is a
/// fees stage.
enum OfferingStageKind {
  /// The participation's fees, paid when the deal closes.
  feesAtClosing('feesAtClosing', 'Fees at Closing'),

  /// A revaluation or an event on its real date, between the
  /// closing and the end.
  interimMark('interimMark', 'Interim Mark'),

  /// The participation resolves and pays its last value.
  finalOutcome('finalOutcome', 'Final Outcome');

  final String rawValue;

  /// The stage's name, as the desk states it.
  final String label;
  const OfferingStageKind(this.rawValue, this.label);

  static OfferingStageKind fromJson(Object? json) {
    final raw = asString(json, 'OfferingStageKind');
    for (final value in OfferingStageKind.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown OfferingStageKind: $raw');
  }

  String toJson() => rawValue;
}

/// One stage of one off-roster offering: its kind, its real
/// date, the participation's standing value after it lands,
/// the fee it pays where it is a fees stage, and its
/// statement — the dated news of the landing, in the era's
/// voice, with no hindsight the date had not earned.
class OfferingStage {
  final OfferingStageKind kind;

  /// The stage's real date: the stage lands on the first
  /// morning the clock stands on or past it.
  final GameDate date;

  /// The participation's standing value after this stage, in
  /// cents. A fees stage states the value the participation
  /// stands at as the fees land; a final outcome pays this
  /// value whole.
  final int valueAfterCents;

  /// The fee this stage pays into the taking purse, in cents:
  /// the fees stage's own figure, zero on marks and
  /// outcomes — an outcome pays through its value, which the
  /// landing credits whole.
  final int feeCents;

  /// The stage's statement, carried by its memorandum.
  final String note;

  /// The stage's own word for its standing, where the record
  /// carries one of its own. Null on every stage that reads
  /// by its kind.
  final String? stageWord;

  const OfferingStage({
    required this.kind,
    required this.date,
    required this.valueAfterCents,
    this.feeCents = 0,
    this.note = '',
    this.stageWord,
  });

  factory OfferingStage.fromJson(Object? json) {
    final map = asObject(json, 'OfferingStage');
    return OfferingStage(
      kind: OfferingStageKind.fromJson(map['kind']),
      date: GameDate.fromJson(map['date']),
      valueAfterCents: asInt(map['valueAfterCents'], 'valueAfterCents'),
      feeCents: map['feeCents'] == null
          ? 0
          : asInt(map['feeCents'], 'feeCents'),
      note: map['note'] == null ? '' : asString(map['note'], 'note'),
      stageWord: asStringOrNull(map['stageWord'], 'stageWord'),
    );
  }

  Map<String, Object?> toJson() => {
        'date': date.toJson(),
        'feeCents': feeCents,
        'kind': kind.toJson(),
        'note': note,
        if (stageWord != null) 'stageWord': stageWord,
        'valueAfterCents': valueAfterCents,
      };

  @override
  bool operator ==(Object other) =>
      other is OfferingStage &&
      other.kind == kind &&
      other.date == date &&
      other.valueAfterCents == valueAfterCents &&
      other.feeCents == feeCents &&
      other.note == note &&
      other.stageWord == stageWord;

  @override
  int get hashCode =>
      Object.hash(kind, date, valueAfterCents, feeCents, note, stageWord);
}

/// One era offering of new shares, as the pack carries it.
///
/// The offering morning and the first-trading morning stand
/// as two dates (Decision 233): the allotment is taken on the
/// first, at the offering price, and the name joins the board
/// on the second, through the standing listing gate — the
/// first-trading date is the company record's listingDate's
/// partner, researched as a pair, and replaces nothing. The
/// offering stands announced ahead of its morning by the lead
/// its own record carries (Decision 237): the era's calendar
/// is data, and the machinery reads the lead the record
/// states and no other.
class OfferingRecord {
  /// Stable identifier, unique across the whole century.
  final String id;

  /// The company this offering brings to market, where the
  /// name enters the pack's tradable universe: the roster
  /// record's own identifier. Null on an off-roster offering,
  /// whose name stands in no roster the pack carries.
  final String? companyID;

  /// The offered name, as the record states it. On a roster
  /// offering this is the company record's name; the record
  /// carries it on its own face so the desk can state the
  /// offering whole, and an off-roster name has no other
  /// standing anywhere.
  final String name;

  /// The name's line of business, as the era's circulars
  /// stated it — "Radio Receivers and Cabinets" in the
  /// drawing's form.
  final String tradeLine;

  /// The population the offering belongs to (Decision 232).
  final OfferingKind kind;

  /// The offering morning: the morning the allotment is
  /// taken at the offering price.
  final GameDate offeringDate;

  /// The first-trading morning: the morning the name joins
  /// the board. Present on every roster offering; null on an
  /// off-roster offering, for which no first trading stands.
  final GameDate? firstTradingDate;

  /// The offering price, in cents per share: the price the
  /// allotment is taken at, from the record.
  final int offeringPriceCents;

  /// The sizing form this offering's allotment takes
  /// (Decision 235), as its own record states it.
  final OfferingSizingForm sizingForm;

  /// The allotted participation under the fixed ticket, in
  /// shares: the offer states it, and the decision is take
  /// it or pass. Present on a fixed-ticket record; null on
  /// an offer-range record.
  final int? allottedShares;

  /// The smallest taking the offer-range form admits, in
  /// shares. Present on an offer-range record; null on a
  /// fixed-ticket record.
  final int? rangeMinShares;

  /// The largest taking the offer-range form admits, in
  /// shares. Present on an offer-range record; null on a
  /// fixed-ticket record.
  final int? rangeMaxShares;

  /// The role the record confers on a taking house —
  /// participant, co-manager, or lead — where the record
  /// carries one (Decision 75). Null where it carries none.
  final String? role;

  /// The lead, in days, by which the offering stands
  /// announced ahead of its offering morning (Decision 237):
  /// the era's own calendar, carried as data on the record
  /// the research settled. Zero stands the announcement on
  /// the morning itself.
  final int announcementLeadDays;

  /// The tier this record's dates stand at (Decision 234).
  final OfferingDateStanding dateStanding;

  /// The bounded claim stated in words, where the record's
  /// dates stand at the bounded tier: the claim the evidence
  /// supports, on the record's face, in the honest-gap
  /// discipline. Null on an exact record.
  final String? dateStandingWords;

  /// Whether the offering completed. False stands for an
  /// offering that never came (Decision 238): announced, and
  /// then postponed past standing, repriced out of its terms,
  /// or withdrawn — the population the research carries
  /// beside the completed one.
  final bool completes;

  /// The morning the offering's failure stood final, where
  /// it never completed: the morning a taken participation
  /// settles with its money returned entire. Null on a
  /// completed offering.
  final GameDate? withdrawalDate;

  /// The failure's form as the record states it —
  /// "Withdrawn" in the drawing's form — where the offering
  /// never completed. Null on a completed offering.
  final String? withdrawalWord;

  /// The resolution stages of an off-roster offering
  /// (Decision 232), in the record's order. Empty on a
  /// roster offering, whose taken allotment resolves as
  /// shares, not stages.
  final List<OfferingStage> stages;

  /// The record's sourcing (Decision 56): the citation the
  /// desk states under the offering.
  final String sourceNote;
  final VerificationStatus verification;

  OfferingRecord({
    required this.id,
    required this.companyID,
    required this.name,
    required this.tradeLine,
    required this.kind,
    required this.offeringDate,
    required this.firstTradingDate,
    required this.offeringPriceCents,
    required this.sizingForm,
    required this.allottedShares,
    required this.rangeMinShares,
    required this.rangeMaxShares,
    required this.role,
    required this.announcementLeadDays,
    required this.dateStanding,
    required this.dateStandingWords,
    required this.completes,
    required this.withdrawalDate,
    required this.withdrawalWord,
    List<OfferingStage> stages = const [],
    required this.sourceNote,
    required this.verification,
  }) : stages = List.unmodifiable(stages);

  factory OfferingRecord.fromJson(Object? json) {
    final map = asObject(json, 'OfferingRecord');
    return OfferingRecord(
      id: asString(map['id'], 'id'),
      companyID: asStringOrNull(map['companyID'], 'companyID'),
      name: asString(map['name'], 'name'),
      tradeLine: asString(map['tradeLine'], 'tradeLine'),
      kind: OfferingKind.fromJson(map['kind']),
      offeringDate: GameDate.fromJson(map['offeringDate']),
      firstTradingDate: map['firstTradingDate'] == null
          ? null
          : GameDate.fromJson(map['firstTradingDate']),
      offeringPriceCents:
          asInt(map['offeringPriceCents'], 'offeringPriceCents'),
      sizingForm: OfferingSizingForm.fromJson(map['sizingForm']),
      allottedShares: map['allottedShares'] == null
          ? null
          : asInt(map['allottedShares'], 'allottedShares'),
      rangeMinShares: map['rangeMinShares'] == null
          ? null
          : asInt(map['rangeMinShares'], 'rangeMinShares'),
      rangeMaxShares: map['rangeMaxShares'] == null
          ? null
          : asInt(map['rangeMaxShares'], 'rangeMaxShares'),
      role: asStringOrNull(map['role'], 'role'),
      announcementLeadDays:
          asInt(map['announcementLeadDays'], 'announcementLeadDays'),
      dateStanding: OfferingDateStanding.fromJson(map['dateStanding']),
      dateStandingWords:
          asStringOrNull(map['dateStandingWords'], 'dateStandingWords'),
      completes: map['completes'] is bool
          ? map['completes'] as bool
          : throw const FormatException(
              'OfferingRecord.completes must be a boolean'),
      withdrawalDate: map['withdrawalDate'] == null
          ? null
          : GameDate.fromJson(map['withdrawalDate']),
      withdrawalWord:
          asStringOrNull(map['withdrawalWord'], 'withdrawalWord'),
      stages: map['stages'] == null
          ? const []
          : [
              for (final stage in asArray(map['stages'], 'stages'))
                OfferingStage.fromJson(stage)
            ],
      sourceNote: asString(map['sourceNote'], 'sourceNote'),
      verification: VerificationStatus.fromJson(map['verification']),
    );
  }

  Map<String, Object?> toJson() => {
        if (allottedShares != null) 'allottedShares': allottedShares,
        'announcementLeadDays': announcementLeadDays,
        if (companyID != null) 'companyID': companyID,
        'completes': completes,
        'dateStanding': dateStanding.toJson(),
        if (dateStandingWords != null)
          'dateStandingWords': dateStandingWords,
        if (firstTradingDate != null)
          'firstTradingDate': firstTradingDate!.toJson(),
        'id': id,
        'kind': kind.toJson(),
        'name': name,
        'offeringDate': offeringDate.toJson(),
        'offeringPriceCents': offeringPriceCents,
        if (rangeMaxShares != null) 'rangeMaxShares': rangeMaxShares,
        if (rangeMinShares != null) 'rangeMinShares': rangeMinShares,
        if (role != null) 'role': role,
        'sizingForm': sizingForm.toJson(),
        'sourceNote': sourceNote,
        if (stages.isNotEmpty)
          'stages': [for (final stage in stages) stage.toJson()],
        'tradeLine': tradeLine,
        'verification': verification.toJson(),
        if (withdrawalDate != null)
          'withdrawalDate': withdrawalDate!.toJson(),
        if (withdrawalWord != null) 'withdrawalWord': withdrawalWord,
      };

  /// The morning the offering stands announced: its offering
  /// morning less the lead its record carries (Decision
  /// 237). The machinery reads this date and no other — no
  /// era's lead stands hardcoded anywhere.
  GameDate get announcementDate =>
      offeringDate.addingDays(-announcementLeadDays);

  /// True where the offering stands announced on the given
  /// date: a broker of that morning could have known it was
  /// coming.
  bool standsAnnouncedOn(GameDate date) => date >= announcementDate;

  /// The fixed ticket's whole sum, in cents: the allotted
  /// shares at the offering price. Zero on an offer-range
  /// record, whose taking names its own size.
  int get ticketCents =>
      (allottedShares ?? 0) * offeringPriceCents;

  @override
  bool operator ==(Object other) =>
      other is OfferingRecord &&
      other.id == id &&
      other.companyID == companyID &&
      other.name == name &&
      other.tradeLine == tradeLine &&
      other.kind == kind &&
      other.offeringDate == offeringDate &&
      other.firstTradingDate == firstTradingDate &&
      other.offeringPriceCents == offeringPriceCents &&
      other.sizingForm == sizingForm &&
      other.allottedShares == allottedShares &&
      other.rangeMinShares == rangeMinShares &&
      other.rangeMaxShares == rangeMaxShares &&
      other.role == role &&
      other.announcementLeadDays == announcementLeadDays &&
      other.dateStanding == dateStanding &&
      other.dateStandingWords == dateStandingWords &&
      other.completes == completes &&
      other.withdrawalDate == withdrawalDate &&
      other.withdrawalWord == withdrawalWord &&
      listEquals(other.stages, stages) &&
      other.sourceNote == sourceNote &&
      other.verification == verification;

  @override
  int get hashCode => Object.hashAll([
        id,
        companyID,
        name,
        tradeLine,
        kind,
        offeringDate,
        firstTradingDate,
        offeringPriceCents,
        sizingForm,
        allottedShares,
        rangeMinShares,
        rangeMaxShares,
        role,
        announcementLeadDays,
        dateStanding,
        dateStandingWords,
        completes,
        withdrawalDate,
        withdrawalWord,
        Object.hashAll(stages),
        sourceNote,
        verification,
      ]);
}
