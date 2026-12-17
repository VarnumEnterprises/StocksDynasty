// Stocks Dynasty — the index levels: the true index series
// the dataset line collected for the index desk and the
// exchange-traded funds (Decision 144 and Decision 145,
// Dec 16, 2026), on INDEX-LEVELS-COVERAGE-2026-12-16-v1.
//
// THE COLLECTION: the index close on the last trading day
// of each calendar week, dated at that day — published
// levels, price return, two decimals — every shipped step
// cross-verified by two independent free routes agreeing
// within one eighth of an index point (the Dow's tolerance
// scaling with its DJX reading). The standings:
//
//   sp-500 — 2,279 steps, January 7, 1983 to December 11,
//     2026, every year; 14 disagreement weeks ship nothing.
//   sp-100 — 2,260 steps, March 11, 1983 (the morning OEX
//     options opened; the route's first row) to December
//     11, 2026, every year; 24 disagreement weeks.
//   nasdaq-100 — 1,313 steps, January 3, 1997 to December
//     11, 2026; 1985 to 1996 a named gap whole, and 1997
//     to 2003 partial — only the agreeing weeks ship.
//   dow-jones-industrial-average — the ACTUAL Dow, on
//     Gregory's amendment of Dec 16, 2026 reversing the
//     project-owned average before it was ever built:
//     1,516 steps, October 3, 1997 to December 11, 2026;
//     1983 to September 1997 a named gap whole.
//   sp-midcap-400 and nyse-composite — named gaps, whole
//     series: a single free route stands for each, and the
//     cross-verification rule ships nothing on one route.
//
// THE 1997 HALVING, CARRIED AS DOCUMENTED: the S&P 100 was
// halved in a 2-for-1 split on November 24, 1997, and both
// routes carry the series continuously across the date at
// the post-split basis with the pre-split history restated
// — the dataset's levelAdjustments entry states it, and
// NO consumer of the series may halve it a second time.
// This file reads the steps exactly as shipped.
//
// THE READING RULE: a morning reads the step of its own
// week — the step dated on or before the morning and no
// earlier than six days before it, the close of the week's
// last trading day standing for the week. A week the
// series does not carry reads NOTHING: no level, no
// settlement, no fund price (Decisions 144 and 145). The
// weekly-step reading of the closing-price settlement
// basis is a game construction on the documented basis,
// TUNING in form.
//
// THE CENTURY RULE: the series is the Real World Data
// century's own (Decisions 136 and 137). In an Invented
// Century game no series stands in that century — the
// desk and the funds stand announced and unpriced there,
// and nothing of this file's readings is read.

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'data_set.dart';

/// The bundled dataset's asset path: the Data lane's file,
/// byte-identical (data-proof/index-levels/index-levels-v1
/// .json), its coverage report the record of its standings.
const String kIndexLevelsAsset = 'assets/index/index-levels-v1.json';

/// The S&P 500 series' id in the dataset.
const String kIndexSeriesSP500 = 'sp-500';

/// The S&P 100 series' id in the dataset: the OEX measure.
const String kIndexSeriesSP100 = 'sp-100';

/// The Nasdaq-100 series' id in the dataset.
const String kIndexSeriesNasdaq100 = 'nasdaq-100';

/// The Dow Jones Industrial Average series' id: the actual
/// Dow, on the Dec 16, 2026 amendment.
const String kIndexSeriesDow = 'dow-jones-industrial-average';

/// The S&P MidCap 400 series' id: a named gap, whole series.
const String kIndexSeriesMidCap400 = 'sp-midcap-400';

/// The NYSE Composite series' id: a named gap, whole series.
const String kIndexSeriesNyseComposite = 'nyse-composite';

/// One weekly step of one series: its date and its level,
/// the level carried in hundredths of an index point so the
/// readings stay exact.
class IndexStep {
  const IndexStep({required this.date, required this.levelHundredths});

  /// The step's date: the last trading day of its week.
  final GameDate date;

  /// The published level, in hundredths of an index point.
  final int levelHundredths;

  /// The level in index points.
  double get level => levelHundredths / 100.0;
}

/// One index series of the dataset: its identity, its steps
/// in date order, and its gap where the dataset names one.
class IndexSeries {
  const IndexSeries({
    required this.id,
    required this.name,
    required this.steps,
    this.gap,
  });

  /// The series' dataset id ('sp-500' and its kin).
  final String id;

  /// The series' name as the dataset carries it.
  final String name;

  /// The shipped steps, in date order. Empty on a named gap.
  final List<IndexStep> steps;

  /// The dataset's named gap for the series, where it
  /// stands: the reason no step ships. Null on a series
  /// that ships.
  final String? gap;

  /// The level standing for the week of [date], in
  /// hundredths of an index point: the step dated on or
  /// before the morning and no earlier than six days
  /// before it — the close of the week's last trading day.
  /// Null where the series carries no step for that week:
  /// the week settles nothing and prices nothing.
  int? levelHundredthsForWeek(GameDate date) {
    // The last step on or before the morning stands only
    // where it stands inside the morning's own week.
    for (int i = steps.length - 1; i >= 0; i--) {
      final IndexStep step = steps[i];
      if (step.date.compareTo(date) <= 0) {
        return date.serialDay - step.date.serialDay <= 6
            ? step.levelHundredths
            : null;
      }
    }
    return null;
  }

  /// The level standing for the week of [date], in index
  /// points, or null on the week's silence.
  double? levelForWeek(GameDate date) {
    final int? hundredths = levelHundredthsForWeek(date);
    return hundredths == null ? null : hundredths / 100.0;
  }

  /// The series' own steps on or before [date], in order:
  /// the history a volatility reading reads, and no further
  /// (Decision 144: the premium's volatility reads the
  /// measure's own history to the step priced).
  List<IndexStep> stepsThrough(GameDate date) {
    return <IndexStep>[
      for (final IndexStep step in steps)
        if (step.date.compareTo(date) <= 0) step,
    ];
  }
}

/// The whole dataset, parsed: the series by their ids.
class IndexLevels {
  const IndexLevels(this.seriesByID);

  /// Every series the dataset carries, gaps included.
  final Map<String, IndexSeries> seriesByID;

  /// One series by its dataset id, or null.
  IndexSeries? series(String id) => seriesByID[id];
}

/// Parses the dataset's text into its series: the shipped
/// steps at their shipped values, the named gaps at their
/// named standings. A series whose steps cannot be read
/// does not stand invented in their place: the parse
/// throws, and the load fails whole.
IndexLevels parseIndexLevels(String text) {
  final Object? decoded = jsonDecode(text);
  final Map<String, Object?> root = asObject(decoded, 'index levels');
  final List<Object?> seriesList = asArray(root['series'], 'series');
  final Map<String, IndexSeries> byID = <String, IndexSeries>{};
  for (final Object? entry in seriesList) {
    final Map<String, Object?> map = asObject(entry, 'series');
    final String id = asString(map['id'], 'series.id');
    final String name = asString(map['name'], 'series.name');
    final List<IndexStep> steps = <IndexStep>[];
    final Object? rawSteps = map['steps'];
    if (rawSteps is List) {
      for (final Object? rawStep in rawSteps) {
        final Map<String, Object?> stepMap = asObject(rawStep, 'step');
        final String dateText = asString(stepMap['date'], 'step.date');
        final List<String> parts = dateText.split('-');
        final num level = stepMap['level'] as num;
        steps.add(
          IndexStep(
            date: GameDate(
              year: int.parse(parts[0]),
              month: int.parse(parts[1]),
              day: int.parse(parts[2]),
            ),
            levelHundredths: (level * 100).round(),
          ),
        );
      }
    }
    steps.sort((IndexStep a, IndexStep b) => a.date.compareTo(b.date));
    final Object? rawGap = map['gap'];
    byID[id] = IndexSeries(
      id: id,
      name: name,
      steps: steps,
      gap: rawGap is String ? rawGap : null,
    );
  }
  return IndexLevels(byID);
}

IndexLevels? _indexLevels;
Future<IndexLevels>? _indexLevelsLoad;

/// The one load of the bundled index levels dataset,
/// shared by every reading, in the news deck loader's
/// manner: the parsed dataset is kept for the length of
/// the run. The dataset belongs to the Real World Data
/// century alone (Decision 136): the load stands ready
/// regardless, and every reading in lib/index_options.dart
/// and lib/exchange_traded_funds.dart refuses it for a
/// game standing on the Invented Century — no game ever
/// mixes sets. A failed load is never replaced by invented
/// levels: the future fails, and the caller says so.
Future<IndexLevels> loadIndexLevels() {
  final IndexLevels? ready = _indexLevels;
  if (ready != null) {
    return Future<IndexLevels>.value(ready);
  }
  final Future<IndexLevels>? inFlight = _indexLevelsLoad;
  if (inFlight != null) {
    return inFlight;
  }
  final Future<IndexLevels> load = () async {
    final String text = await rootBundle.loadString(kIndexLevelsAsset);
    final IndexLevels parsed = parseIndexLevels(text);
    _indexLevels = parsed;
    return parsed;
  }();
  _indexLevelsLoad = load;
  return load;
}

/// Whether the true series stands for the run's game: the
/// standing data set is the Real World Data century. On
/// the Invented Century no series stands in that century,
/// and the desk and the funds stand announced and unpriced
/// (Decisions 136, 144, and 145).
bool trueSeriesStands() => standingDataSet == GameDataSet.realWorld;
