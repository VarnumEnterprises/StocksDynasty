/// Stocks Dynasty — pack loading and validation.
///
/// Parses Market Data Packs in the existing Specification v3/v4 JSON
/// format (see app/Data/DATA-FORMAT.md), exactly as the Swift
/// `MarketDataPack` decoder does. Depends on the engine package
/// only; pack verification itself stays with the Swift harness.
library;

export 'src/pack_loader.dart';
