import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

/// Loading and validation of Market Data Packs.
///
/// Packs load in the existing format, unchanged
/// (FLUTTER-RESCOPE-PLAN-2026-12-07-v1.md, Section 2): the loader
/// parses Specification v3/v4 JSON exactly as the Swift
/// `MarketDataPack` decoder does, including the benchmark-derived
/// status and its citation block. Decoding goes through the engine's
/// exact JSON parser, so a pack's integers are read exactly.
///
/// A pack that has not passed the Swift harness's `verify-pack` gate
/// does not get bundled with the app; verification stays with the
/// harness (it is the oracle), and this loader's own validation is
/// structural only: the pack must decode, and its cross-references
/// must resolve.
class PackLoader {
  const PackLoader();

  /// Parses a pack from JSON text. Throws [FormatException] on
  /// malformed JSON or any field the Swift decoder would reject.
  MarketDataPack loadFromJsonString(String text) {
    final pack = MarketDataPack.fromJson(parseJson(text));
    validate(pack);
    return pack;
  }

  /// Structural validation beyond decoding: every price series and
  /// every corporate-action log must name a company in the pack,
  /// company identifiers must be unique, and no company may carry
  /// two price series or two corporate-action logs — the model's
  /// readers return the first match, so a second series or log
  /// would load cleanly and stand unreachable forever (Bug Sweep
  /// M-10, Dec 19, 2026). (Content verification — anchors,
  /// citations, the two-pass standard — is the harness's job, not
  /// the loader's.)
  void validate(MarketDataPack pack) {
    final ids = <String>{};
    for (final company in pack.companies) {
      if (!ids.add(company.id)) {
        throw FormatException(
            'Duplicate company identifier in pack: ${company.id}');
      }
    }
    final seriesIDs = <String>{};
    for (final series in pack.series) {
      if (!ids.contains(series.companyID)) {
        throw FormatException(
            'Price series names a company not in the pack: ${series.companyID}');
      }
      if (!seriesIDs.add(series.companyID)) {
        throw FormatException(
            'Duplicate price series for company in pack: ${series.companyID}');
      }
    }
    final logIDs = <String>{};
    for (final log in pack.corporateActions) {
      if (!ids.contains(log.companyID)) {
        throw FormatException(
            'Corporate-action log names a company not in the pack: ${log.companyID}');
      }
      if (!logIDs.add(log.companyID)) {
        throw FormatException(
            'Duplicate corporate-action log for company in pack: ${log.companyID}');
      }
    }
  }
}
