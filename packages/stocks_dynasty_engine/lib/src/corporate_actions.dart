/// The corporate-action log: dated split, stock dividend, cash
/// dividend, rights, external rights, external distribution,
/// merger, and name-change records.
///
/// Port of `CorporateActions.swift`; the Swift source is the
/// specification.
library;

import 'company.dart' show VerificationStatus;
import 'game_date.dart';
import 'json_codec.dart';
import 'sorting.dart';

/// One dated corporate action kind for one company.
///
/// Dataset ruling, Question 5 (Dec 6, 2026): the pack stores raw,
/// unadjusted prices exactly as era sources printed them, plus a dated
/// corporate-action log. The engine applies actions to share counts
/// and cost basis as the clock crosses each action date, the way a
/// real holder experienced them. Prices themselves are never rewritten.
enum CorporateActionKind {
  /// Shares are exchanged at a ratio: a 2-for-1 split carries ratio
  /// numerator 2 and denominator 1.
  split('split'),

  /// New shares issued as a dividend, expressed as a ratio: a 10
  /// percent stock dividend carries numerator 11 and denominator 10.
  stockDividend('stockDividend'),

  /// Cash paid per share held, in eighths of a cent.
  cashDividend('cashDividend'),

  /// Rights issued to holders. Recorded and reported by the engine;
  /// exercising rights is player action in a later line, so the
  /// engine applies no mechanical change for rights yet.
  rights('rights'),

  /// Subscription rights distributed to the company's holders for
  /// the shares of a DIFFERENT company (DATA-DECISIONS-2026-12-12
  /// -v49: the Pennroad case — Pennsylvania Railroad holders,
  /// record May 10, 1929, received rights to Pennroad Corporation
  /// shares). Recorded and reported by the engine, exactly as
  /// rights are: the rights are for another company's shares, so
  /// the entry carries no share-count, cash, or cost-basis effect
  /// on the issuer's own line. The ratio fields, when present,
  /// record the subscription ratio as information only.
  externalRights('externalRights'),

  /// Shares of a DIFFERENT company distributed outright to the
  /// company's holders, with no consideration and no
  /// subscription (DATA-DECISIONS-2026-12-13-v55: the General
  /// Electric case — holders of record December 16, 1932
  /// received shares of Radio Corporation of America). Recorded
  /// and reported by the engine, exactly as external rights
  /// are: the distribution is of another company's shares, so
  /// the entry carries no share-count, cash, or cost-basis
  /// effect on the issuer's own line. The ratio fields record
  /// the shares of the distributed company received per share
  /// of the issuer held, as information only, and
  /// successorCompanyID names the distributed company.
  externalDistribution('externalDistribution'),

  /// The company merged into another. Recorded and reported; cash
  /// resolution of the holding is governed by the company's
  /// delisting record, never by this entry, so a merger is never
  /// paid twice.
  merger('merger'),

  /// The company changed its name. Recorded and reported; the
  /// company keeps its one stable identifier.
  nameChange('nameChange');

  final String rawValue;
  const CorporateActionKind(this.rawValue);

  static CorporateActionKind fromJson(Object? json) {
    final raw = asString(json, 'CorporateActionKind');
    for (final value in CorporateActionKind.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown CorporateActionKind: $raw');
  }

  String toJson() => rawValue;
}

class CorporateAction {
  /// The date the action takes effect for holders.
  final GameDate date;
  final CorporateActionKind kind;

  /// For split and stockDividend: new shares equal old shares times
  /// ratioNumerator divided by ratioDenominator. For
  /// externalRights: the subscription ratio — shares of the other
  /// company offered per share of the issuer held — recorded as
  /// information only, with no mechanical effect. For
  /// externalDistribution: the shares of the distributed company
  /// received per share of the issuer held, likewise recorded as
  /// information only. Null otherwise.
  final int? ratioNumerator;
  final int? ratioDenominator;

  /// For cashDividend: cash paid per share, in eighths of a cent
  /// (Post-Walk Ruling 7: era dividends were routinely declared in
  /// fractions of a cent — 37 1/2 cents is 300 — which integer
  /// cents cannot represent exactly). For merger: a recorded cash
  /// consideration per share in the same unit, informational only
  /// (see the merger note on CorporateActionKind). Null otherwise.
  final int? cashPerShareEighthsOfCent;

  /// For merger: the stable identifier of the successor company.
  /// For externalDistribution: the stable identifier of the
  /// distributed company. For nameChange: not used. Null
  /// otherwise.
  final String? successorCompanyID;

  /// For nameChange: the name the company takes. Null otherwise.
  final String? newName;
  final VerificationStatus verification;
  final String note;

  const CorporateAction({
    required this.date,
    required this.kind,
    this.ratioNumerator,
    this.ratioDenominator,
    this.cashPerShareEighthsOfCent,
    this.successorCompanyID,
    this.newName,
    required this.verification,
    required this.note,
  });

  factory CorporateAction.fromJson(Object? json) {
    final map = asObject(json, 'CorporateAction');
    return CorporateAction(
      date: GameDate.fromJson(map['date']),
      kind: CorporateActionKind.fromJson(map['kind']),
      ratioNumerator: asIntOrNull(map['ratioNumerator'], 'ratioNumerator'),
      ratioDenominator:
          asIntOrNull(map['ratioDenominator'], 'ratioDenominator'),
      cashPerShareEighthsOfCent: asIntOrNull(
          map['cashPerShareEighthsOfCent'], 'cashPerShareEighthsOfCent'),
      successorCompanyID:
          asStringOrNull(map['successorCompanyID'], 'successorCompanyID'),
      newName: asStringOrNull(map['newName'], 'newName'),
      verification: VerificationStatus.fromJson(map['verification']),
      note: asString(map['note'], 'note'),
    );
  }

  Map<String, Object?> toJson() => {
        if (cashPerShareEighthsOfCent != null)
          'cashPerShareEighthsOfCent': cashPerShareEighthsOfCent,
        'date': date.toJson(),
        'kind': kind.toJson(),
        if (newName != null) 'newName': newName,
        'note': note,
        if (ratioDenominator != null) 'ratioDenominator': ratioDenominator,
        if (ratioNumerator != null) 'ratioNumerator': ratioNumerator,
        if (successorCompanyID != null)
          'successorCompanyID': successorCompanyID,
        'verification': verification.toJson(),
      };

  /// True when the engine changes share counts or cash for this
  /// action: splits, stock dividends, and cash dividends. Rights,
  /// external rights, external distributions, mergers, and name
  /// changes are recorded and reported only.
  bool get isMechanicallyApplied {
    switch (kind) {
      case CorporateActionKind.split:
      case CorporateActionKind.stockDividend:
      case CorporateActionKind.cashDividend:
        return true;
      case CorporateActionKind.rights:
      case CorporateActionKind.externalRights:
      case CorporateActionKind.externalDistribution:
      case CorporateActionKind.merger:
      case CorporateActionKind.nameChange:
        return false;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is CorporateAction &&
      other.date == date &&
      other.kind == kind &&
      other.ratioNumerator == ratioNumerator &&
      other.ratioDenominator == ratioDenominator &&
      other.cashPerShareEighthsOfCent == cashPerShareEighthsOfCent &&
      other.successorCompanyID == successorCompanyID &&
      other.newName == newName &&
      other.verification == verification &&
      other.note == note;

  @override
  int get hashCode => Object.hash(date, kind, ratioNumerator, ratioDenominator,
      cashPerShareEighthsOfCent, successorCompanyID, newName, verification, note);
}

/// The dated corporate-action log of one company, sorted by date.
class CorporateActionLog {
  final String companyID;
  final List<CorporateAction> actions;

  CorporateActionLog({required this.companyID, required List<CorporateAction> actions})
      : actions = List.unmodifiable(
            stableSorted(actions, (a, b) => a.date.compareTo(b.date)));

  factory CorporateActionLog.fromJson(Object? json) {
    final map = asObject(json, 'CorporateActionLog');
    return CorporateActionLog(
      companyID: asString(map['companyID'], 'companyID'),
      actions: [
        for (final action in asArray(map['actions'], 'actions'))
          CorporateAction.fromJson(action)
      ],
    );
  }

  Map<String, Object?> toJson() => {
        'actions': [for (final action in actions) action.toJson()],
        'companyID': companyID,
      };

  /// Actions taking effect in the half-open interval (from, through],
  /// in date order: the same crossing rule the engine uses for
  /// delistings, so an action dated on a step boundary applies once.
  List<CorporateAction> actionsIn({required GameDate from, required GameDate through}) =>
      [for (final action in actions) if (action.date > from && action.date <= through) action];

  @override
  bool operator ==(Object other) =>
      other is CorporateActionLog &&
      other.companyID == companyID &&
      listEquals(other.actions, actions);

  @override
  int get hashCode => Object.hash(companyID, Object.hashAll(actions));
}

/// The record of one corporate action the engine crossed during a
/// step, applied or recorded. Saved with the game as the audit
/// record of what was applied. The protection against applying an
/// action twice is not this record — no decision reads it — but
/// the crossing rule in the engine: each step applies the actions
/// in the half-open interval (from, through] of the dates it
/// crosses, and the clock never runs backward, so a crossed
/// action cannot be crossed again (Bug Sweep M-9, Dec 19, 2026).
class AppliedCorporateAction {
  final String companyID;
  final CorporateAction action;

  /// Shares held immediately before the action.
  final int sharesBefore;

  /// Shares held immediately after the action. Equal to sharesBefore
  /// for cash dividends and for recorded-only actions.
  final int sharesAfter;

  /// Cash paid to the account by the action, in cents: a cash
  /// dividend payment, or cash in lieu of a fractional share after a
  /// ratio action. Zero for recorded-only actions.
  final int cashPaidCents;

  /// Gain recorded against cost basis by the action, in cents. Only
  /// cash in lieu of a fractional share records a gain, against the
  /// basis removed with that fraction. Zero otherwise.
  final int realizedGainCents;

  const AppliedCorporateAction({
    required this.companyID,
    required this.action,
    required this.sharesBefore,
    required this.sharesAfter,
    required this.cashPaidCents,
    required this.realizedGainCents,
  });

  factory AppliedCorporateAction.fromJson(Object? json) {
    final map = asObject(json, 'AppliedCorporateAction');
    return AppliedCorporateAction(
      companyID: asString(map['companyID'], 'companyID'),
      action: CorporateAction.fromJson(map['action']),
      sharesBefore: asInt(map['sharesBefore'], 'sharesBefore'),
      sharesAfter: asInt(map['sharesAfter'], 'sharesAfter'),
      cashPaidCents: asInt(map['cashPaidCents'], 'cashPaidCents'),
      realizedGainCents: asInt(map['realizedGainCents'], 'realizedGainCents'),
    );
  }

  Map<String, Object?> toJson() => {
        'action': action.toJson(),
        'cashPaidCents': cashPaidCents,
        'companyID': companyID,
        'realizedGainCents': realizedGainCents,
        'sharesAfter': sharesAfter,
        'sharesBefore': sharesBefore,
      };

  /// The date the action took effect.
  GameDate get date => action.date;

  @override
  bool operator ==(Object other) =>
      other is AppliedCorporateAction &&
      other.companyID == companyID &&
      other.action == action &&
      other.sharesBefore == sharesBefore &&
      other.sharesAfter == sharesAfter &&
      other.cashPaidCents == cashPaidCents &&
      other.realizedGainCents == realizedGainCents;

  @override
  int get hashCode => Object.hash(companyID, action, sharesBefore, sharesAfter,
      cashPaidCents, realizedGainCents);
}
