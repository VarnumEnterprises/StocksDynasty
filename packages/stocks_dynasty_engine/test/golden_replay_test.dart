import 'dart:io';

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

/// Golden-file replay, reconciled with the generator's actual schema
/// (GOLDEN-GENERATION-2026-12-07-v1.md; see
/// GOLDEN-REPLAY-2026-12-07-v1.md for the reconciliation record).
///
/// The schema this replay consumes is the one `dump-golden` writes:
/// `golden/manifest.json` indexes one file per module area; each file
/// is `{"cases": [...], "formatVersion": 1, "module": "..."}`, and
/// each case is `{"id", "kind", "input", "expected"}`. The runner
/// below mirrors the Swift `GoldenRunner` (app/Sources/GoldenSupport)
/// kind by kind — the same single implementation the generator and
/// the Swift suite both call — and compares the produced tree
/// against `expected` as canonical JSON. Saves and libraries compare
/// through their trees exactly as the Swift runner compares them;
/// the byte-canonical property is carried by the canonical encoding
/// of those trees (keys sorted recursively, integers exact, 64-bit
/// values under the format rule: a bare number inside the safe range
/// ±(2^53 − 1), the exact decimal digits as a string outside it).
///
/// Discipline: every file the manifest lists is consumed, every case
/// in it runs, and an unrecognized file, kind, or shape fails the
/// suite. Nothing is skipped and nothing passes silently.
///
/// The one standing exception is named, never silent: a file listed
/// in [_pendingRegenerationFiles] is reported as PENDING
/// REGENERATION by name — its test is skipped with the reason on the
/// record, and the pending-report test below pins the set, so the
/// exception cannot grow or linger unnoticed. A file enters the set
/// only when the Swift generator's scenarios have changed and the
/// fixtures on disk predate the change; it leaves the set the
/// moment the regenerated fixtures land and its cases run again.
void main() {
  final goldenDir = _findGoldenDir();
  if (goldenDir == null) {
    test('golden fixtures replay', () {
      fail('No golden/ directory found above ${Directory.current.path}; '
          'the golden fixtures are required for this suite.');
    });
    return;
  }

  final manifest = asObject(
      parseJson(File('${goldenDir.path}/manifest.json').readAsStringSync()),
      'manifest');
  final entries = [
    for (final entry in asArray(manifest['files'], 'manifest.files'))
      asObject(entry, 'manifest file entry')
  ];

  test('golden manifest: the file set is exactly the indexed set', () {
    expect(manifest['formatVersion'], 1);
    expect(entries, hasLength(10),
        reason: 'the manifest indexes 10 golden files');
    var total = 0;
    for (final entry in entries) {
      total += asInt(entry['caseCount'], 'caseCount');
    }
    expect(total, 88, reason: 'the manifest promises 88 cases in total');
    final onDisk = goldenDir
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((name) => name.endsWith('.json'))
        .toSet();
    final indexed = {
      'manifest.json',
      for (final entry in entries) asString(entry['file'], 'file'),
    };
    expect(onDisk, indexed,
        reason: 'every JSON file in golden/ is indexed by the manifest, '
            'and every indexed file is on disk');
  });

  test('golden replay: files pending regeneration are named', () {
    // The pending set is exactly the designed set: if a regeneration
    // lands, this test fails until the file leaves the set and its
    // cases run again; if a new file is ever held back, it is added
    // here by name, on the record.
    expect(
        _pendingRegenerationFiles,
        <String>{
          'trading.json',
          'corporate-actions.json',
          'delisting.json',
          'determinism.json',
          'save-state.json',
        },
        reason: 'five golden files stand pending regeneration: the '
            'commission schedule build (Dec 8, 2026) replaced the '
            'prototype commission with the researched NYSE fixed '
            'schedule, so every fixture carrying an order outcome '
            'predates the change, and trading.json gains thirteen '
            'commission cases (88 in the standing manifest, 101 '
            'when the regenerated fixtures land). If a future '
            'generator change ever holds a file back, add it to '
            '_pendingRegenerationFiles by name and update this '
            'expectation in the same change.');
    for (final fileName in _pendingRegenerationFiles) {
      expect(entries.any((entry) => entry['file'] == fileName), isTrue,
          reason: '$fileName is named pending but is not in the manifest');
    }
  });

  for (final entry in entries) {
    final fileName = asString(entry['file'], 'file');
    final module = asString(entry['module'], 'module');
    final caseCount = asInt(entry['caseCount'], 'caseCount');
    final pendingReason = _pendingRegenerationFiles.contains(fileName)
        ? 'PENDING REGENERATION: $fileName — the fixtures on disk '
            'predate the commission schedule build (Dec 8, 2026): '
            'the prototype commission was replaced by the '
            'researched NYSE fixed schedule, and trading.json '
            'gains thirteen commission cases; regenerate with '
            'dump-golden on the Mac.'
        : null;
    test('golden replay: $fileName ($module)', () {
      final tree = asObject(
          parseJson(File('${goldenDir.path}/$fileName').readAsStringSync()),
          fileName);
      expect(tree['formatVersion'], 1, reason: fileName);
      expect(tree['module'], module, reason: fileName);
      final cases = asArray(tree['cases'], '$fileName cases');
      expect(cases, hasLength(caseCount),
          reason: '$fileName case count against the manifest');
      for (final caseValue in cases) {
        final goldenCase = asObject(caseValue, '$fileName case');
        final id = asString(goldenCase['id'], 'case id');
        final kind = asString(goldenCase['kind'], 'case kind');
        final produced = runGoldenCase(kind, goldenCase['input']);
        expect(
          canonicalJsonEncode(_goldenNormalize(produced)),
          canonicalJsonEncode(goldenCase['expected']),
          reason: '$fileName case $id (kind $kind)',
        );
      }
    }, skip: pendingReason);
  }
}

/// Golden files whose fixtures on disk predate a generator change
/// and stand AWAITING REGENERATED FIXTURES. Each entry is reported
/// as pending regeneration by name (the skipped per-file test and
/// the pending-report test above); every other file still runs.
/// Remove a file from this set the moment its regenerated fixtures
/// land — the pending-report test pins the set so the removal
/// cannot be forgotten.
///
/// Post-Walk Ruling 7 (Dec 7, 2026) held three files here while
/// the dividend amount field rename (cashPerShareCents →
/// cashPerShareEighthsOfCent) and the three new fractional-dividend
/// cases awaited regenerated fixtures; the regenerated fixtures
/// landed the same day (manifest at 88 cases) and the set stood
/// empty until the commission schedule build.
///
/// The commission schedule build (Dec 8, 2026) holds five files
/// here: the prototype commission was replaced everywhere by the
/// researched NYSE fixed schedule (Design Brief Decision 92), so
/// every fixture carrying an order outcome — the trading
/// scenarios and every scenario that buys or sells — predates
/// the change, and trading.json gains thirteen commission cases
/// (88 cases in the standing manifest; 101 when the regenerated
/// fixtures land). The files are trading.json,
/// corporate-actions.json, delisting.json, determinism.json, and
/// save-state.json. The other five files carry no order and run.
const Set<String> _pendingRegenerationFiles = <String>{
  'trading.json',
  'corporate-actions.json',
  'delisting.json',
  'determinism.json',
  'save-state.json',
};

Directory? _findGoldenDir() {
  var dir = Directory.current;
  for (var i = 0; i < 10; i++) {
    final candidate = Directory('${dir.path}/golden');
    if (File('${candidate.path}/manifest.json').existsSync()) {
      return candidate;
    }
    dir = dir.parent;
  }
  return null;
}

// ---------------------------------------------------------------------------
// The golden value domain
// ---------------------------------------------------------------------------

/// The JSON safe-integer limit of the golden format: 2^53 − 1.
const int _safeIntegerLimit = 9007199254740991;

/// A 64-bit value in golden form: a bare integer inside the safe
/// range, the exact decimal digits as a string outside it — the form
/// `GoldenValue.uint64` writes on the Swift side.
Object? _uint64Tree(int bits) {
  final unsigned = BigInt.from(bits).toUnsigned(64);
  if (unsigned <= BigInt.from(_safeIntegerLimit)) return unsigned.toInt();
  return unsigned.toString();
}

/// Walks a produced tree and puts every 64-bit field in golden form.
/// The engine's `toJson` methods wrap UInt64 fields in [UnsignedInt64]
/// (which the canonical encoder renders as bare unsigned digits); the
/// golden format carries those same values as digit strings when
/// they leave the safe range, so they are converted here, at the
/// comparison boundary, and nowhere else.
Object? _goldenNormalize(Object? value) {
  if (value is UnsignedInt64) return _uint64Tree(value.bits);
  if (value is Map) {
    return <String, Object?>{
      for (final entry in value.entries)
        (entry.key as String): _goldenNormalize(entry.value),
    };
  }
  if (value is List) {
    return <Object?>[for (final element in value) _goldenNormalize(element)];
  }
  return value;
}

// ---------------------------------------------------------------------------
// Input reading, mirroring GoldenRunner's require* helpers
// ---------------------------------------------------------------------------

Map<String, Object?> _object(Object? value, String field) =>
    asObject(value, field);

List<Object?> _array(Object? value, String field) => asArray(value, field);

int _int(Object? value, String field) => asInt(value, field);

String _string(Object? value, String field) => asString(value, field);

/// A seed in golden form: always a decimal-digit string in case
/// inputs, but a safe-range integer is accepted, as the Swift
/// runner's `uint64Value` accepts both.
int _seedBits(Object? value) {
  if (value is String) return BigInt.parse(value).toSigned(64).toInt();
  if (value is int) return value;
  if (value is BigInt) return value.toSigned(64).toInt();
  throw const FormatException('Seed must be a digit string or an integer');
}

GameDate _date(Object? value) => GameDate.fromJson(value);

// ---------------------------------------------------------------------------
// Mapping trees, mirroring GoldenMapping field by field
// ---------------------------------------------------------------------------

Map<String, Object?> _clockTree(GameClock clock) => {
      ...clock.toJson(),
      'isInEventMode': clock.isInEventMode,
    };

Map<String, Object?> _portfolioTree(Portfolio portfolio) {
  final positions = portfolio.positions.values.toList()
    ..sort((a, b) => a.companyID.compareTo(b.companyID));
  return {
    'cashCents': portfolio.cashCents,
    'realizedGainCents': portfolio.realizedGainCents,
    'dividendIncomeCents': portfolio.dividendIncomeCents,
    'positions': [for (final position in positions) position.toJson()],
  };
}

Map<String, Object?> _outcomeTree(OrderOutcome outcome) => switch (outcome) {
      OrderFilled(fill: final fill) => {
          'status': 'filled',
          'fill': fill.toJson(),
        },
      OrderRejected(rejection: final rejection) => {
          'status': 'rejected',
          'reason': rejection.rawValue,
        },
    };

Map<String, Object?> _stepReportTree(StepReport report) => {
      'newDate': report.newDate.toJson(),
      'resolutions': [
        for (final resolution in report.resolutions) resolution.toJson()
      ],
      'corporateActions': [
        for (final action in report.corporateActions) action.toJson()
      ],
      'pausedEvent': report.pausedEvent?.toJson(),
      'enteredEventMode': report.enteredEventMode,
    };

// ---------------------------------------------------------------------------
// The runner: one branch per case kind, as GoldenRunner runs them
// ---------------------------------------------------------------------------

Object? runGoldenCase(String kind, Object? input) {
  switch (kind) {
    case 'rngStream':
      {
        final map = _object(input, 'input');
        final random = DeterministicRandom(seed: _seedBits(map['seed']));
        final count = _int(map['count'], 'count');
        return {
          'values': [for (var i = 0; i < count; i++) _uint64Tree(random.nextUInt64())],
          'finalState': _uint64Tree(random.state),
        };
      }
    case 'rngStreamLong':
      {
        final map = _object(input, 'input');
        final random = DeterministicRandom(seed: _seedBits(map['seed']));
        final count = _int(map['count'], 'count');
        var last = 0;
        for (var i = 0; i < count; i++) {
          last = random.nextUInt64();
        }
        return {
          'lastValue': _uint64Tree(last),
          'finalState': _uint64Tree(random.state),
        };
      }
    case 'rngBounded':
      {
        final map = _object(input, 'input');
        final random = DeterministicRandom(seed: _seedBits(map['seed']));
        final bound = _int(map['bound'], 'bound');
        final count = _int(map['count'], 'count');
        return {
          'values': [
            for (var i = 0; i < count; i++) random.nextInt(below: bound)
          ],
          'finalState': _uint64Tree(random.state),
        };
      }
    case 'rngPick':
      {
        final map = _object(input, 'input');
        final random = DeterministicRandom(seed: _seedBits(map['seed']));
        final names = [
          for (final element in _array(map['elements'], 'elements'))
            _string(element, 'element')
        ];
        final count = _int(map['count'], 'count');
        return {
          'picks': [for (var i = 0; i < count; i++) random.pick(names)],
          'finalState': _uint64Tree(random.state),
        };
      }
    case 'priceFacts':
      {
        final map = _object(input, 'input');
        final price = PriceEighths(_int(map['eighths'], 'eighths'));
        final fraction = price.reducedFraction;
        return {
          'wholeDollars': price.wholeDollars,
          'remainderEighths': price.remainderEighths,
          'reducedNumerator': fraction.numerator,
          'reducedDenominator': fraction.denominator,
          'fractionString': price.fractionString,
          'displayString': price.displayString,
          'centsTimesTwo': price.centsTimesTwo,
          'exactCents': price.exactCents,
        };
      }
    case 'priceFromCents':
      {
        final map = _object(input, 'input');
        final cents = _int(map['cents'], 'cents');
        return {'eighths': PriceEighths.exactFromCents(cents)?.eighths};
      }
    case 'settlement':
      {
        final map = _object(input, 'input');
        final price = PriceEighths(_int(map['eighths'], 'eighths'));
        final shares = _int(map['shares'], 'shares');
        return {'settlementCents': price.settlementCents(shares: shares)};
      }
    case 'priceArithmetic':
      {
        final map = _object(input, 'input');
        final a = PriceEighths(_int(map['a'], 'a'));
        final b = PriceEighths(_int(map['b'], 'b'));
        final shares = _int(map['shares'], 'shares');
        return {
          'sum': (a + b).eighths,
          'difference': (a - b).eighths,
          'aTimesShares': a.times(shares: shares),
          'comparison': a < b ? 'less' : (a > b ? 'greater' : 'equal'),
        };
      }
    case 'priceEncoding':
      {
        final map = _object(input, 'input');
        final price = PriceEighths(_int(map['eighths'], 'eighths'));
        final point = PricePoint.fromJson(map['point']);
        return {
          'priceJSON': canonicalJsonEncode(price.toJson()),
          'pointCanonical': point.toJson(),
        };
      }
    case 'serialDay':
      {
        final map = _object(input, 'input');
        final serialDays = <int>[];
        final roundTripped = <Object?>[];
        for (final tree in _array(map['dates'], 'dates')) {
          final date = _date(tree);
          serialDays.add(date.serialDay);
          roundTripped.add(GameDate.fromSerialDay(date.serialDay).toJson());
        }
        return {'serialDays': serialDays, 'roundTripped': roundTripped};
      }
    case 'dateArithmetic':
      {
        final map = _object(input, 'input');
        final results = <Object?>[];
        for (final probeValue in _array(map['probes'], 'probes')) {
          final probe = _object(probeValue, 'probe');
          final start = _date(probe['start']);
          if (probe['addDays'] != null) {
            results.add({
              'date': start.addingDays(_int(probe['addDays'], 'addDays')).toJson()
            });
          } else if (probe['addMonths'] != null) {
            results.add({
              'date':
                  start.addingMonths(_int(probe['addMonths'], 'addMonths')).toJson()
            });
          } else if (probe['monthInfo'] == true) {
            results.add({
              'lastDayOfMonth': start.lastDayOfMonth.toJson(),
              'isLastDayOfMonth': start.isLastDayOfMonth,
              'daysInMonth': GameDate.daysInMonth(start.year, start.month),
            });
          } else {
            throw const FormatException(
                'A date probe needs addDays, addMonths, or monthInfo.');
          }
        }
        return {'results': results};
      }
    case 'clockScript':
      {
        final map = _object(input, 'input');
        final clock = GameClock(
          startDate: _date(map['startDate']),
          granularity: StepGranularity.fromJson(map['granularity']),
        );
        final snapshots = <Object?>[];
        for (final operationValue in _array(map['operations'], 'operations')) {
          final operation = _object(operationValue, 'operation');
          switch (_string(operation['op'], 'op')) {
            case 'advance':
              clock.advance();
            case 'advanceToMonthEnd':
              clock.advanceToMonthEnd();
            case 'setGranularity':
              clock.setGranularity(
                  StepGranularity.fromJson(operation['granularity']));
            case 'enterEventMode':
              clock.enterEventMode();
            case 'exitEventMode':
              clock.exitEventMode();
            case 'moveTo':
              clock.moveTo(_date(operation['date']));
            default:
              throw FormatException(
                  'Unknown clock operation: ${operation['op']}');
          }
          snapshots.add(_clockTree(clock));
        }
        return {'snapshots': snapshots};
      }
    case 'speedConstants':
      return {
        'normalSpeed': StepGranularity.normalSpeed.rawValue,
        'fastSpeed': StepGranularity.fastSpeed.rawValue,
      };
    case 'scenario':
      {
        final built = _buildEngine(_object(input, 'input'));
        final actions = _array(
            _object(input, 'input')['actions'], 'actions');
        final performed = _performActions(actions, built);
        return {
          'results': performed.results,
          'finalSave': performed.engine
              .makeSave(firmID: built.firmID, firmName: built.firmName)
              .toJson(),
        };
      }
    case 'packRoundTrip':
      {
        final map = _object(input, 'input');
        final pack = MarketDataPack.fromJson(map['pack']);
        final decoded =
            MarketDataPack.fromJson(parseJson(canonicalJsonEncode(pack.toJson())));
        return {'canonical': pack.toJson(), 'roundTripEqual': decoded == pack};
      }
    case 'companyRoundTrip':
      {
        final map = _object(input, 'input');
        final company = Company.fromJson(map['company']);
        final decoded =
            Company.fromJson(parseJson(canonicalJsonEncode(company.toJson())));
        return {
          'canonical': company.toJson(),
          'roundTripEqual': decoded == company,
          'eraAbbreviation': company.eraAbbreviation,
          'modernSymbol': company.modernSymbol,
        };
      }
    case 'pointDecode':
      {
        final map = _object(input, 'input');
        final point = PricePoint.fromJson(map['point']);
        return {
          'date': point.date.toJson(),
          'closeEighths': point.closeEighths.eighths,
          'monthHighEighths': point.monthHighEighths?.eighths,
          'monthLowEighths': point.monthLowEighths?.eighths,
          'verification': point.verification.rawValue,
          'benchmarkCitation': point.benchmarkCitation?.toJson(),
        };
      }
    case 'statusEncoding':
      {
        final map = _object(input, 'input');
        final name = _string(map['status'], 'status');
        final status = switch (name) {
          'placeholder' => VerificationStatus.placeholder,
          'unverified' => VerificationStatus.unverified,
          'verified' => VerificationStatus.verified,
          'benchmarkDerived' => VerificationStatus.benchmarkDerived,
          _ => throw FormatException('Unknown verification status: $name'),
        };
        return {
          'rawValue': status.rawValue,
          'equalsVerified': status == VerificationStatus.verified,
        };
      }
    case 'packQueries':
      {
        final map = _object(input, 'input');
        final pack = MarketDataPack.fromJson(map['pack']);
        final results = <Object?>[];
        for (final queryValue in _array(map['queries'], 'queries')) {
          final query = _object(queryValue, 'query');
          final type = _string(query['type'], 'type');
          // The Swift runner reads companyID with an empty-string
          // default before the switch; nextEvent queries carry none.
          final companyID =
              query['companyID'] is String ? query['companyID'] as String : '';
          switch (type) {
            case 'price':
              final point = pack.priceOf(companyID, asOf: _date(query['asOf']));
              results.add(point == null
                  ? null
                  : {'closeEighths': point.closeEighths.eighths});
            case 'tradable':
              final company = pack.company(companyID);
              results.add(
                  company?.isTradable(on: _date(query['on'])) ?? false);
            case 'nextEvent':
              final event = pack.nextEventAfter(_date(query['after']));
              results.add(event?.toJson());
            default:
              throw FormatException('Unknown pack query type: $type');
          }
        }
        return {'results': results};
      }
    case 'commission':
      {
        final map = _object(input, 'input');
        final schedule = _string(map['schedule'], 'schedule');
        if (schedule != 'nyseFixed') {
          throw FormatException('Unsupported commission schedule: $schedule');
        }
        return {
          'commissionCents': CommissionSchedule.nyseFixed.commissionCentsOn(
            _date(map['date']),
            priceEighths: PriceEighths(_int(map['priceEighths'], 'priceEighths')),
            shares: _int(map['shares'], 'shares'),
          ),
        };
      }
    case 'saveLibrary':
      {
        final map = _object(input, 'input');
        final library = SaveLibrary();
        for (final firmValue in _array(map['firms'], 'firms')) {
          final firmInput = _object(firmValue, 'firm');
          final built = _buildEngine(firmInput);
          final performed = _performActions(
              _array(firmInput['actions'], 'actions'), built);
          library.upsert(performed.engine
              .makeSave(firmID: built.firmID, firmName: built.firmName));
        }
        final decoded = SaveLibrary.fromJson(
            parseJson(canonicalJsonEncode(library.toJson())));
        return {
          'library': library.toJson(),
          'firmCount': library.firms.length,
          'roundTripEqual': decoded == library,
        };
      }
    case 'saveRestore':
      {
        final map = _object(input, 'input');
        final built = _buildEngine(map);
        final performed =
            _performActions(_array(map['actions'], 'actions'), built);
        final originalSave = performed.engine
            .makeSave(firmID: built.firmID, firmName: built.firmName);
        final restored =
            GameEngine.restoring(save: originalSave, pack: built.pack);
        final restoredSave =
            restored.makeSave(firmID: built.firmID, firmName: built.firmName);
        final continued = _performActions(
          _array(map['continueActions'] ?? const [], 'continueActions'),
          (engine: restored, pack: built.pack, firmID: built.firmID, firmName: built.firmName),
        );
        return {
          'originalSave': originalSave.toJson(),
          'restoredSave': restoredSave.toJson(),
          'restoredEqualsOriginal': restoredSave == originalSave,
          'results': continued.results,
          'finalSave': continued.engine
              .makeSave(firmID: built.firmID, firmName: built.firmName)
              .toJson(),
        };
      }
    case 'roleTitles':
      {
        final map = _object(input, 'input');
        return {
          'titles': [
            for (final year in _array(map['years'], 'years'))
              assistantRoleTitle(forYear: _int(year, 'year'))
          ],
        };
      }
    default:
      throw FormatException('Unknown golden case kind: $kind');
  }
}

// ---------------------------------------------------------------------------
// Scenario machinery, mirroring GoldenRunner's buildEngine/performActions
// ---------------------------------------------------------------------------

typedef _Built = ({
  GameEngine engine,
  MarketDataPack pack,
  String firmID,
  String firmName,
});

_Built _buildEngine(Map<String, Object?> input) {
  final pack = MarketDataPack.fromJson(input['pack']);
  final configTree = _object(input['config'], 'config');
  final config = GameConfig(
    seed: _seedBits(configTree['seed']),
    difficulty: Difficulty.fromJson(configTree['difficulty']),
    rivalCount: _int(configTree['rivalCount'], 'rivalCount'),
    startDate: _date(configTree['startDate']),
  );
  final engine = GameEngine(
    config: config,
    pack: pack,
    headBroker: OfficeCharacter.fromJson(input['headBroker']),
    assistant: OfficeCharacter.fromJson(input['assistant']),
  );
  if (input['engineGranularity'] != null) {
    engine.setGranularity(StepGranularity.fromJson(input['engineGranularity']));
  }
  return (
    engine: engine,
    pack: pack,
    firmID: input['firmID'] is String ? input['firmID'] as String : 'firm-golden',
    firmName:
        input['firmName'] is String ? input['firmName'] as String : 'Golden Firm',
  );
}

({List<Object?> results, GameEngine engine}) _performActions(
    List<Object?> actions, _Built built) {
  var engine = built.engine;
  final slots = <String, GameSave>{};
  final results = <Object?>[];
  for (final actionValue in actions) {
    final action = _object(actionValue, 'action');
    switch (_string(action['type'], 'type')) {
      case 'order':
        final outcome = engine.execute(Order(
          side: OrderSide.fromJson(action['side']),
          companyID: _string(action['companyID'], 'companyID'),
          shares: _int(action['shares'], 'shares'),
        ));
        results.add({
          'outcome': _outcomeTree(outcome),
          'portfolio': _portfolioTree(engine.firmPortfolio),
        });
      case 'step':
        final report = engine.step();
        results.add({
          'report': _stepReportTree(report),
          'portfolio': _portfolioTree(engine.firmPortfolio),
          'clock': _clockTree(engine.clock),
        });
      case 'endEvent':
        engine.endEvent();
        results.add({'clock': _clockTree(engine.clock)});
      case 'setGranularity':
        engine.setGranularity(StepGranularity.fromJson(action['granularity']));
        results.add({'clock': _clockTree(engine.clock)});
      case 'save':
        final slot = _string(action['slot'], 'slot');
        final save =
            engine.makeSave(firmID: built.firmID, firmName: built.firmName);
        slots[slot] = save;
        results.add({'save': save.toJson()});
      case 'restore':
        final slot = _string(action['slot'], 'slot');
        final save = slots[slot];
        if (save == null) {
          throw FormatException('Restore names an unknown save slot: $slot');
        }
        engine = GameEngine.restoring(save: save, pack: built.pack);
        results.add({
          'save': engine
              .makeSave(firmID: built.firmID, firmName: built.firmName)
              .toJson()
        });
      default:
        throw FormatException(
            'Unknown scenario action type: ${action['type']}');
    }
  }
  return (results: results, engine: engine);
}
