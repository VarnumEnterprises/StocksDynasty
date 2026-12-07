/// Orders, fills, outcomes, and the era commission schedule.
///
/// Port of `Orders.swift`; the Swift source is the specification.
library;

import 'company.dart' show VerificationStatus;
import 'game_date.dart';
import 'json_codec.dart';
import 'price_eighths.dart';
import 'sorting.dart';

/// One commission rule in force from a given year.
///
/// Commission history is real history: fixed minimum commissions in the
/// early century, negotiated rates after 1975, and zero commissions at
/// major online brokers from 2019. The numeric values in the prototype
/// schedule are tuning placeholders. Each rule carries a verification
/// status so placeholder values are never presented as researched fact.
class CommissionRule {
  final int effectiveFromYear;

  /// Commission as a share of the trade value, in basis points.
  final int basisPoints;

  /// Minimum commission per order, in cents.
  final int minimumCents;

  /// Additional commission per share, in cents.
  final int perShareCents;
  final VerificationStatus verification;
  final String note;

  const CommissionRule({
    required this.effectiveFromYear,
    required this.basisPoints,
    required this.minimumCents,
    required this.perShareCents,
    required this.verification,
    required this.note,
  });

  factory CommissionRule.fromJson(Object? json) {
    final map = asObject(json, 'CommissionRule');
    return CommissionRule(
      effectiveFromYear: asInt(map['effectiveFromYear'], 'effectiveFromYear'),
      basisPoints: asInt(map['basisPoints'], 'basisPoints'),
      minimumCents: asInt(map['minimumCents'], 'minimumCents'),
      perShareCents: asInt(map['perShareCents'], 'perShareCents'),
      verification: VerificationStatus.fromJson(map['verification']),
      note: asString(map['note'], 'note'),
    );
  }

  Map<String, Object?> toJson() => {
        'basisPoints': basisPoints,
        'effectiveFromYear': effectiveFromYear,
        'minimumCents': minimumCents,
        'note': note,
        'perShareCents': perShareCents,
        'verification': verification.toJson(),
      };

  int commissionCents({required int tradeValueCents, required int shares}) {
    final byValue = tradeValueCents * basisPoints ~/ 10000;
    final byShares = perShareCents * shares;
    final combined = byValue + byShares;
    return minimumCents > combined ? minimumCents : combined;
  }

  @override
  bool operator ==(Object other) =>
      other is CommissionRule &&
      other.effectiveFromYear == effectiveFromYear &&
      other.basisPoints == basisPoints &&
      other.minimumCents == minimumCents &&
      other.perShareCents == perShareCents &&
      other.verification == verification &&
      other.note == note;

  @override
  int get hashCode => Object.hash(effectiveFromYear, basisPoints, minimumCents,
      perShareCents, verification, note);
}

/// The commission schedule across the century.
class CommissionSchedule {
  final List<CommissionRule> rules;

  CommissionSchedule({required List<CommissionRule> rules})
      : rules = List.unmodifiable(stableSorted(
            rules, (a, b) => a.effectiveFromYear.compareTo(b.effectiveFromYear)));

  factory CommissionSchedule.fromJson(Object? json) {
    final map = asObject(json, 'CommissionSchedule');
    return CommissionSchedule(
      rules: [
        for (final rule in asArray(map['rules'], 'rules'))
          CommissionRule.fromJson(rule)
      ],
    );
  }

  Map<String, Object?> toJson() => {
        'rules': [for (final rule in rules) rule.toJson()],
      };

  /// The rule in force on a date: the latest rule whose start year is
  /// not after the date year. Dates before the first rule use the
  /// first rule.
  CommissionRule? ruleOn(GameDate date) {
    CommissionRule? result;
    for (final rule in rules) {
      if (rule.effectiveFromYear <= date.year) {
        result = rule;
      }
    }
    return result ?? (rules.isEmpty ? null : rules.first);
  }

  int commissionCentsOn(GameDate date,
      {required int tradeValueCents, required int shares}) {
    final rule = ruleOn(date);
    if (rule == null) return 0;
    return rule.commissionCents(
        tradeValueCents: tradeValueCents, shares: shares);
  }

  /// The prototype schedule. Values are placeholders for balance
  /// tuning and carry placeholder status in the data.
  static CommissionSchedule get prototype => CommissionSchedule(rules: [
        CommissionRule(
          effectiveFromYear: 1926,
          basisPoints: 100,
          minimumCents: 500,
          perShareCents: 0,
          verification: VerificationStatus.placeholder,
          note:
              'Placeholder for the fixed minimum commission era. Real schedule research is a later line.',
        ),
        CommissionRule(
          effectiveFromYear: 1975,
          basisPoints: 50,
          minimumCents: 250,
          perShareCents: 0,
          verification: VerificationStatus.placeholder,
          note:
              'Placeholder for the negotiated commission era that began in 1975.',
        ),
        CommissionRule(
          effectiveFromYear: 2019,
          basisPoints: 0,
          minimumCents: 0,
          perShareCents: 0,
          verification: VerificationStatus.unverified,
          note:
              'Zero commissions at major online brokers from 2019. Direction is documented; firm-level detail is a later research item.',
        ),
      ]);

  @override
  bool operator ==(Object other) =>
      other is CommissionSchedule && listEquals(other.rules, rules);

  @override
  int get hashCode => Object.hashAll(rules);
}

enum OrderSide {
  buy('buy'),
  sell('sell');

  final String rawValue;
  const OrderSide(this.rawValue);

  static OrderSide fromJson(Object? json) {
    final raw = asString(json, 'OrderSide');
    for (final value in OrderSide.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown OrderSide: $raw');
  }

  String toJson() => rawValue;
}

/// A market order. Limit orders, margin, and short selling arrive in
/// later lines under the historical unlock rules of the design brief.
class Order {
  final OrderSide side;
  final String companyID;
  final int shares;

  const Order({required this.side, required this.companyID, required this.shares});

  factory Order.fromJson(Object? json) {
    final map = asObject(json, 'Order');
    return Order(
      side: OrderSide.fromJson(map['side']),
      companyID: asString(map['companyID'], 'companyID'),
      shares: asInt(map['shares'], 'shares'),
    );
  }

  Map<String, Object?> toJson() => {
        'companyID': companyID,
        'shares': shares,
        'side': side.toJson(),
      };

  @override
  bool operator ==(Object other) =>
      other is Order &&
      other.side == side &&
      other.companyID == companyID &&
      other.shares == shares;

  @override
  int get hashCode => Object.hash(side, companyID, shares);
}

/// Why an order did not execute.
enum OrderRejection {
  unknownCompany('unknownCompany'),
  notTradableOnDate('notTradableOnDate'),
  noVisiblePrice('noVisiblePrice'),
  nonPositiveShares('nonPositiveShares'),
  insufficientCash('insufficientCash'),
  insufficientShares('insufficientShares');

  final String rawValue;
  const OrderRejection(this.rawValue);

  static OrderRejection fromJson(Object? json) {
    final raw = asString(json, 'OrderRejection');
    for (final value in OrderRejection.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown OrderRejection: $raw');
  }

  String toJson() => rawValue;
}

/// The outcome of one executed order.
class OrderFill {
  final Order order;

  /// The quoted price the order filled at, in eighths of a dollar
  /// per share — the price a broker of the era would have quoted.
  final PriceEighths pricePerShare;

  /// Cash value of the shares traded, in cents, settled under the
  /// round-half-up rule on PriceEighths.settlementCents.
  final int tradeValueCents;
  final int commissionCents;

  /// Cash change for the account, in cents. Negative for a buy.
  final int cashDeltaCents;

  /// Realized gain for a sale, in cents. Zero for a buy.
  final int realizedGainCents;

  const OrderFill({
    required this.order,
    required this.pricePerShare,
    required this.tradeValueCents,
    required this.commissionCents,
    required this.cashDeltaCents,
    required this.realizedGainCents,
  });

  factory OrderFill.fromJson(Object? json) {
    final map = asObject(json, 'OrderFill');
    return OrderFill(
      order: Order.fromJson(map['order']),
      pricePerShare: PriceEighths.fromJson(map['pricePerShare']),
      tradeValueCents: asInt(map['tradeValueCents'], 'tradeValueCents'),
      commissionCents: asInt(map['commissionCents'], 'commissionCents'),
      cashDeltaCents: asInt(map['cashDeltaCents'], 'cashDeltaCents'),
      realizedGainCents: asInt(map['realizedGainCents'], 'realizedGainCents'),
    );
  }

  Map<String, Object?> toJson() => {
        'cashDeltaCents': cashDeltaCents,
        'commissionCents': commissionCents,
        'order': order.toJson(),
        'pricePerShare': pricePerShare.toJson(),
        'realizedGainCents': realizedGainCents,
        'tradeValueCents': tradeValueCents,
      };

  @override
  bool operator ==(Object other) =>
      other is OrderFill &&
      other.order == order &&
      other.pricePerShare == pricePerShare &&
      other.tradeValueCents == tradeValueCents &&
      other.commissionCents == commissionCents &&
      other.cashDeltaCents == cashDeltaCents &&
      other.realizedGainCents == realizedGainCents;

  @override
  int get hashCode => Object.hash(order, pricePerShare, tradeValueCents,
      commissionCents, cashDeltaCents, realizedGainCents);
}

/// The outcome of executing one order: filled, or rejected with a
/// reason. (Swift's `OrderOutcome` is an enum with associated values;
/// it is a sealed class here so pattern matching reads the same way.)
sealed class OrderOutcome {
  const OrderOutcome();

  /// The JSON form used by the golden files. Swift's OrderOutcome is
  /// not Codable, so this shape is the port's own, defined here for
  /// the golden replay: `{"filled": {...}}` or
  /// `{"rejected": "insufficientCash"}`.
  Map<String, Object?> toJson();

  static OrderOutcome fromJson(Object? json) {
    final map = asObject(json, 'OrderOutcome');
    if (map.containsKey('filled')) {
      return OrderFilled(OrderFill.fromJson(map['filled']));
    }
    if (map.containsKey('rejected')) {
      return OrderRejected(OrderRejection.fromJson(map['rejected']));
    }
    throw const FormatException('OrderOutcome carries neither fill nor rejection');
  }
}

final class OrderFilled extends OrderOutcome {
  final OrderFill fill;
  const OrderFilled(this.fill);

  @override
  Map<String, Object?> toJson() => {'filled': fill.toJson()};

  @override
  bool operator ==(Object other) => other is OrderFilled && other.fill == fill;

  @override
  int get hashCode => fill.hashCode;
}

final class OrderRejected extends OrderOutcome {
  final OrderRejection rejection;
  const OrderRejected(this.rejection);

  @override
  Map<String, Object?> toJson() => {'rejected': rejection.toJson()};

  @override
  bool operator ==(Object other) =>
      other is OrderRejected && other.rejection == rejection;

  @override
  int get hashCode => rejection.hashCode;
}
