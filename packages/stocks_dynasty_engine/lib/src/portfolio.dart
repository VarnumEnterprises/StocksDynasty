/// Cash and positions in integer cents.
///
/// All money in the engine is integer cents. Integer arithmetic keeps
/// results identical on every platform, which the determinism rule
/// requires. Quoted prices are eighths of a dollar per share
/// (PriceEighths); cash settles in cents under the settlement rounding
/// rule documented on PriceEighths. Share counts are whole shares,
/// which matches practice in 1926.
///
/// Port of `Portfolio.swift`; the Swift source is the specification.
library;

import 'company.dart';
import 'game_date.dart';
import 'json_codec.dart';
import 'sorting.dart';

/// One open holding.
class Position {
  final String companyID;
  int _shares;

  /// Total amount paid for the shares currently held, in cents,
  /// including commissions. Basis for realized gain at sale.
  int _totalCostCents;

  int get shares => _shares;
  int get totalCostCents => _totalCostCents;

  Position({required this.companyID, required int shares, required int totalCostCents})
      : _shares = shares,
        _totalCostCents = totalCostCents;

  factory Position.fromJson(Object? json) {
    final map = asObject(json, 'Position');
    return Position(
      companyID: asString(map['companyID'], 'companyID'),
      shares: asInt(map['shares'], 'shares'),
      totalCostCents: asInt(map['totalCostCents'], 'totalCostCents'),
    );
  }

  Map<String, Object?> toJson() => {
        'companyID': companyID,
        'shares': _shares,
        'totalCostCents': _totalCostCents,
      };

  int get averageCostCentsPerShare =>
      _shares > 0 ? _totalCostCents ~/ _shares : 0;

  void addPurchase({required int newShares, required int totalCostCents}) {
    _shares += newShares;
    _totalCostCents += totalCostCents;
  }

  /// Applies a share ratio (a split or a stock dividend): the share
  /// count scales by numerator over denominator, and the total cost
  /// basis is unchanged except for the basis carried out with a
  /// fractional remainder share, which the engine pays as cash in
  /// lieu. Returns the basis removed with that fraction, or zero
  /// when the ratio divides the holding exactly.
  ///
  /// Example: 10 shares at a total basis of 101000 cents, split
  /// 2-for-1, become 20 shares at the same 101000 cents total basis.
  /// A 3-for-2 split of 5 shares yields 7 whole shares plus a half
  /// share paid in cash; the basis removed is one fifteenth of the
  /// total (the half share out of 7.5 shares exactly).
  int applyRatio({required int numerator, required int denominator}) {
    if (_shares <= 0 || numerator <= 0 || denominator <= 0) return 0;
    final totalUnits = _shares * numerator;
    final wholeShares = totalUnits ~/ denominator;
    final remainderUnits = totalUnits.remainder(denominator);
    var basisRemoved = 0;
    if (remainderUnits > 0) {
      basisRemoved = _totalCostCents * remainderUnits ~/ totalUnits;
      _totalCostCents -= basisRemoved;
    }
    _shares = wholeShares;
    return basisRemoved;
  }

  /// Removes shares at average cost and returns the cost basis removed.
  int removeSale({required int soldShares}) {
    if (soldShares <= 0 || _shares <= 0) return 0;
    if (soldShares >= _shares) {
      final basis = _totalCostCents;
      _shares = 0;
      _totalCostCents = 0;
      return basis;
    }
    final basisRemoved = _totalCostCents * soldShares ~/ _shares;
    _shares -= soldShares;
    _totalCostCents -= basisRemoved;
    return basisRemoved;
  }

  @override
  bool operator ==(Object other) =>
      other is Position &&
      other.companyID == companyID &&
      other._shares == _shares &&
      other._totalCostCents == _totalCostCents;

  @override
  int get hashCode => Object.hash(companyID, _shares, _totalCostCents);
}

/// A cash account plus its holdings. The firm portfolio and each client
/// account use this same structure.
class Portfolio {
  int _cashCents;
  final Map<String, Position> _positions;

  /// Lifetime realized gain, in cents, from sales and resolutions.
  int _realizedGainCents;

  /// Lifetime cash dividend income, in cents. Dividends are income,
  /// not sale proceeds, so they are tracked apart from realized gain.
  int _dividendIncomeCents;

  int get cashCents => _cashCents;
  Map<String, Position> get positions => Map.unmodifiable(_positions);
  int get realizedGainCents => _realizedGainCents;
  int get dividendIncomeCents => _dividendIncomeCents;

  Portfolio({required int cashCents})
      : _cashCents = cashCents,
        _positions = {},
        _realizedGainCents = 0,
        _dividendIncomeCents = 0;

  Portfolio._restored(this._cashCents, this._positions,
      this._realizedGainCents, this._dividendIncomeCents);

  factory Portfolio.fromJson(Object? json) {
    final map = asObject(json, 'Portfolio');
    final positions = <String, Position>{};
    final positionsMap = asObject(map['positions'], 'positions');
    for (final entry in positionsMap.entries) {
      positions[entry.key] = Position.fromJson(entry.value);
    }
    return Portfolio._restored(
      asInt(map['cashCents'], 'cashCents'),
      positions,
      asInt(map['realizedGainCents'], 'realizedGainCents'),
      asInt(map['dividendIncomeCents'], 'dividendIncomeCents'),
    );
  }

  Map<String, Object?> toJson() => {
        'cashCents': _cashCents,
        'dividendIncomeCents': _dividendIncomeCents,
        'positions': {
          for (final entry in _positions.entries) entry.key: entry.value.toJson()
        },
        'realizedGainCents': _realizedGainCents,
      };

  Position? positionFor(String companyID) => _positions[companyID];

  int sharesOf(String companyID) => _positions[companyID]?.shares ?? 0;

  /// Market value of all holdings at the prices visible on a date.
  /// Each holding is valued at the settlement value of its shares
  /// under the pack's declared unit (PricePoint.settlementCents),
  /// so the figure is in cents even though quoted prices are
  /// counted in the pack's unit. A holding with no visible price
  /// contributes zero and is reported by the interface as unpriced,
  /// never priced by invention.
  int marketValueCents({required MarketDataPack pack, required GameDate asOf}) {
    var total = 0;
    for (final entry in _positions.entries) {
      final point = pack.priceOf(entry.key, asOf: asOf);
      if (point != null) {
        total += point.settlementCents(
            shares: entry.value.shares, unit: pack.declaredPriceUnit);
      }
    }
    return total;
  }

  int netWorthCents({required MarketDataPack pack, required GameDate asOf}) =>
      _cashCents + marketValueCents(pack: pack, asOf: asOf);

  // Mutation points used by the engine. In Swift these are internal:
  // all trading flows through order execution, so commissions and
  // validation are applied in exactly one place. Dart has no
  // module-internal visibility inside a package, so they are public
  // here and internal by convention — only GameEngine calls them.

  void debitCash(int amountCents) {
    _cashCents -= amountCents;
  }

  void creditCash(int amountCents) {
    _cashCents += amountCents;
  }

  void recordRealizedGain(int amountCents) {
    _realizedGainCents += amountCents;
  }

  /// Pays a cash dividend into the account and records it as
  /// dividend income. The cash and the income move together.
  void creditDividend(int amountCents) {
    _cashCents += amountCents;
    _dividendIncomeCents += amountCents;
  }

  /// Applies a share ratio to a held position and returns the basis
  /// removed with any fractional remainder share, or null when the
  /// company is not held. A position reduced to zero shares is
  /// removed, matching sale handling.
  int? applyRatioToPosition(
      {required String companyID,
      required int numerator,
      required int denominator}) {
    final existing = _positions[companyID];
    if (existing == null) return null;
    final basisRemoved =
        existing.applyRatio(numerator: numerator, denominator: denominator);
    if (existing.shares == 0) {
      _positions.remove(companyID);
    }
    return basisRemoved;
  }

  void applyPurchase(
      {required String companyID,
      required int shares,
      required int totalCostCents}) {
    final existing = _positions[companyID];
    if (existing != null) {
      existing.addPurchase(newShares: shares, totalCostCents: totalCostCents);
    } else {
      _positions[companyID] = Position(
          companyID: companyID, shares: shares, totalCostCents: totalCostCents);
    }
  }

  int applySale({required String companyID, required int shares}) {
    final existing = _positions[companyID];
    if (existing == null) return 0;
    final basis = existing.removeSale(soldShares: shares);
    if (existing.shares == 0) {
      _positions.remove(companyID);
    }
    return basis;
  }

  Position? removePosition(String companyID) => _positions.remove(companyID);

  @override
  bool operator ==(Object other) =>
      other is Portfolio &&
      other._cashCents == _cashCents &&
      mapEquals(other._positions, _positions) &&
      other._realizedGainCents == _realizedGainCents &&
      other._dividendIncomeCents == _dividendIncomeCents;

  @override
  int get hashCode => Object.hash(
      _cashCents, mapHash(_positions), _realizedGainCents, _dividendIncomeCents);
}
