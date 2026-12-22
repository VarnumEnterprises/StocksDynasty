/// Stocks Dynasty — the pure Dart simulation engine.
///
/// A faithful port of the Swift `StockCenturyEngine` package, which
/// remains the reference implementation and verification oracle
/// (FLUTTER-RESCOPE-PLAN-2026-12-07-v1.md). This package imports
/// nothing from Flutter and nothing from dart:io; the boundary is
/// enforced by test/boundary_test.dart.
///
/// One seed, one data pack, and one sequence of player actions
/// produce one identical game, on every platform.
library;

export 'src/characters.dart';
export 'src/company.dart';
export 'src/corporate_actions.dart';
export 'src/deterministic_random.dart';
export 'src/encyclopedia_entry.dart';
export 'src/game_date.dart';
export 'src/game_engine.dart';
export 'src/json_codec.dart';
export 'src/offering.dart';
export 'src/orders.dart';
export 'src/portfolio.dart';
export 'src/price_eighths.dart';
export 'src/price_unit.dart';
export 'src/save_state.dart';
export 'src/sorting.dart' show stableSorted;
export 'src/uint64_bits.dart' show hex64, mask64, unsignedDecimal;
