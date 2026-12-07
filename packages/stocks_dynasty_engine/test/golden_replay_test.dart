import 'dart:io';

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

/// Golden-file replay: the Dart suite consumes the same language-
/// blind JSON fixtures the Swift oracle generates into `golden/` at
/// the project root (FLUTTER-RESCOPE-PLAN-2026-12-07-v1.md,
/// Section 1.3). Each golden file pairs an input — a pack, a game
/// configuration, and a scripted action sequence — with the expected
/// output: order outcomes, step reports, and the final encoded save.
///
/// Golden schema (the shape this replay consumes):
/// ```
/// {
///   "name": "...",
///   "pack": { ...MarketDataPack... },
///   "config": { ...GameConfig... },
///   "headBroker": { ...OfficeCharacter... },   // optional
///   "assistant": { ...OfficeCharacter... },     // optional
///   "initialGranularity": "monthly",            // optional
///   "actions": [
///     {"order": {...Order...}},
///     {"step": true},
///     {"endEvent": true},
///     {"setGranularity": "weekly"}
///   ],
///   "expected": {
///     "outcomes": [ ...OrderOutcome... ],       // per order action
///     "stepReports": [ ...StepReport... ],      // per step action
///     "saveAs": {"firmID": "...", "firmName": "..."},
///     "save": { ...GameSave... }
///   }
/// }
/// ```
/// Comparison is on canonical JSON (keys sorted recursively,
/// integers exact), except the save, which is compared as canonical
/// bytes — the byte-identical-saves property, preserved.
///
/// STATUS: the golden generator is a separate workstream. Until
/// files land in golden/, this suite reports the replay as pending
/// (see DART-PORT-2026-12-07-v1.md) and the transcribed unit tests
/// carry the coverage. A golden file that does not match the schema
/// above is reported by name and skipped, never silently passed.
void main() {
  test('golden fixtures replay', () {
    final goldenDir = _findGoldenDir();
    if (goldenDir == null) {
      print('PENDING: no golden/ directory found; golden replay has '
          'not landed yet.');
      return;
    }
    final files = goldenDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    if (files.isEmpty) {
      print('PENDING: golden/ exists but holds no fixtures yet.');
      return;
    }
    var replayed = 0;
    for (final file in files) {
      final parsed = parseJson(file.readAsStringSync());
      if (parsed is! Map<String, Object?> ||
          parsed['pack'] == null ||
          parsed['config'] == null ||
          parsed['actions'] == null ||
          parsed['expected'] == null) {
        print('SKIPPED (schema not recognized): ${file.path}');
        continue;
      }
      _replayGolden(parsed, file.path);
      replayed++;
    }
    print('Golden fixtures replayed: $replayed of ${files.length}.');
  });
}

Directory? _findGoldenDir() {
  var dir = Directory.current;
  for (var i = 0; i < 8; i++) {
    final candidate = Directory('${dir.path}/golden');
    if (candidate.existsSync()) return candidate;
    dir = dir.parent;
  }
  return null;
}

void _replayGolden(Map<String, Object?> golden, String source) {
  final pack = MarketDataPack.fromJson(golden['pack']);
  final config = GameConfig.fromJson(golden['config']);
  final headBroker = golden['headBroker'] == null
      ? Fixtures.broker(name: 'Ada')
      : OfficeCharacter.fromJson(golden['headBroker']);
  final assistant = golden['assistant'] == null
      ? Fixtures.assistant(name: 'Sam')
      : OfficeCharacter.fromJson(golden['assistant']);
  final engine = GameEngine(
    config: config,
    pack: pack,
    headBroker: headBroker,
    assistant: assistant,
  );
  if (golden['initialGranularity'] != null) {
    engine.setGranularity(
        StepGranularity.fromJson(golden['initialGranularity']));
  }

  final expected = asObject(golden['expected'], 'expected');
  final expectedOutcomes =
      asArray(expected['outcomes'] ?? const [], 'expected.outcomes');
  final expectedReports =
      asArray(expected['stepReports'] ?? const [], 'expected.stepReports');
  var outcomeIndex = 0;
  var reportIndex = 0;

  for (final actionValue in asArray(golden['actions'], 'actions')) {
    final action = asObject(actionValue, 'action');
    if (action.containsKey('order')) {
      final outcome = engine.execute(Order.fromJson(action['order']));
      expect(
        canonicalJsonEncode(outcome.toJson()),
        canonicalJsonEncode(expectedOutcomes[outcomeIndex]),
        reason: '$source outcome $outcomeIndex',
      );
      outcomeIndex++;
    } else if (action['step'] == true) {
      final report = engine.step();
      expect(
        canonicalJsonEncode(report.toJson()),
        canonicalJsonEncode(expectedReports[reportIndex]),
        reason: '$source step report $reportIndex',
      );
      reportIndex++;
    } else if (action['endEvent'] == true) {
      engine.endEvent();
    } else if (action.containsKey('setGranularity')) {
      engine.setGranularity(
          StepGranularity.fromJson(action['setGranularity']));
    } else {
      fail('$source: unrecognized action $action');
    }
  }
  expect(outcomeIndex, expectedOutcomes.length, reason: source);
  expect(reportIndex, expectedReports.length, reason: source);

  if (expected['save'] != null) {
    final saveAs = asObject(expected['saveAs'], 'expected.saveAs');
    final save = engine.makeSave(
      firmID: asString(saveAs['firmID'], 'firmID'),
      firmName: asString(saveAs['firmName'], 'firmName'),
    );
    // Byte-canonical save comparison.
    expect(save.encodeCanonical(), canonicalJsonEncode(expected['save']),
        reason: '$source final save');
  }
}
