import 'dart:io';

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

/// Transcribed from the Swift suite's DeterminismTests.swift, plus a
/// replay of the WASM proof's ground truth (WASM-PROOF-2026-12-07
/// -v1.md) against the ported classes.
///
/// Determinism is a design requirement: one seed, one data pack, and
/// one sequence of actions produce one identical result.
void main() {
  group('DeterminismTests', () {
    test('testSameSeedProducesSameRandomSequence', () {
      final first = DeterministicRandom(seed: 1926);
      final second = DeterministicRandom(seed: 1926);
      for (var i = 0; i < 100; i++) {
        expect(first.nextUInt64(), second.nextUInt64());
      }
    });

    test('testDifferentSeedsProduceDifferentSequences', () {
      final first = DeterministicRandom(seed: 1);
      final second = DeterministicRandom(seed: 2);
      final firstRun = [for (var i = 0; i < 10; i++) first.nextUInt64()];
      final secondRun = [for (var i = 0; i < 10; i++) second.nextUInt64()];
      expect(firstRun, isNot(secondRun));
    });

    test('testIdenticalRunsProduceIdenticalSaves', () {
      final first = Fixtures.engine(seed: 7);
      final second = Fixtures.engine(seed: 7);
      for (final engine in [first, second]) {
        engine.execute(const Order(
            side: OrderSide.buy, companyID: 'steady-rail', shares: 10));
        engine.execute(const Order(
            side: OrderSide.buy, companyID: 'takeover-target', shares: 5));
        engine.step();
        engine.execute(const Order(
            side: OrderSide.sell, companyID: 'steady-rail', shares: 4));
        engine.step();
        engine.step();
      }
      final firstSave = first.makeSave(firmID: 'firm-a', firmName: 'Alpha');
      final secondSave = second.makeSave(firmID: 'firm-a', firmName: 'Alpha');
      expect(firstSave, secondSave);
    });

    test('testIdenticalRunsProduceIdenticalEncodedBytes', () {
      final first = Fixtures.engine(seed: 99);
      final second = Fixtures.engine(seed: 99);
      for (final engine in [first, second]) {
        engine.execute(const Order(
            side: OrderSide.buy, companyID: 'doomed-bank', shares: 20));
        engine.step();
        engine.step();
        engine.step();
      }
      // The Swift test encodes with a sorted-keys JSONEncoder; the
      // canonical encoder here is the Dart counterpart.
      final firstText =
          first.makeSave(firmID: 'f', firmName: 'Firm').encodeCanonical();
      final secondText =
          second.makeSave(firmID: 'f', firmName: 'Firm').encodeCanonical();
      expect(firstText, secondText);
    });
  });

  group('WasmProofReplay', () {
    // The proof's ground truth: 40,000 SplitMix64 stream outputs,
    // 5,600 unsigned nextInt draws, and the settlement edge lines,
    // generated from the Swift sources by an arbitrary-precision
    // Python reference (seed 0's first output is the published
    // SplitMix64 vector e220a8397b1dcdaf). Replaying it here proves
    // the ported DeterministicRandom and PriceEighths against the
    // same evidence the WASM ruling rests on — including the
    // unsigned-modulo rule, which a naive transcription fails on
    // about 48.5% of draws.
    test('proof ground truth: streams, nextInt, settlement edges', () {
      final home = Platform.environment['HOME'];
      final file =
          File('$home/workspace/flutter-wasm-proof/expected.txt');
      if (!file.existsSync()) {
        markTestSkipped('WASM proof ground truth not present at '
            '${file.path}; the proof scratch lives outside the game tree.');
        return;
      }
      final lines = file.readAsLinesSync();

      int bitsFromHex(String hex) =>
          BigInt.parse(hex, radix: 16).toSigned(64).toInt();

      var streamChecked = 0;
      var nextIntChecked = 0;
      var edgesChecked = 0;
      DeterministicRandom? streamRng;
      var inEdges = false;

      for (final line in lines) {
        if (line.startsWith('STREAM seed=')) {
          streamRng =
              DeterministicRandom(seed: bitsFromHex(line.substring(12)));
          inEdges = false;
        } else if (line.startsWith('NEXTINT')) {
          // Draws are replayed in the dedicated pass below, which
          // tracks each section's bound from its header.
          streamRng = null;
          inEdges = false;
        } else if (line == 'EDGES') {
          inEdges = true;
          streamRng = null;
        } else if (inEdges) {
          edgesChecked += _checkEdgeLine(line);
        } else if (streamRng != null && line.contains(' ')) {
          final parts = line.split(' ');
          expect(hex64(streamRng.nextUInt64()), parts[1], reason: line);
          streamChecked++;
        }
      }
      expect(streamChecked, 40000);

      // nextInt sections, replayed in a second pass that tracks the
      // bound from each header.
      var currentBound = 0;
      DeterministicRandom? rng;
      for (final line in lines) {
        if (line.startsWith('NEXTINTNAIVE')) {
          rng = null;
        } else if (line.startsWith('NEXTINT seed=')) {
          final match =
              RegExp(r'^NEXTINT seed=([0-9a-f]{16}) bound=(\d+)$')
                  .firstMatch(line);
          rng = DeterministicRandom(seed: bitsFromHex(match!.group(1)!));
          currentBound = int.parse(match.group(2)!);
        } else if (line == 'EDGES' || line.startsWith('STREAM')) {
          rng = null;
        } else if (rng != null && line.contains(' ')) {
          final parts = line.split(' ');
          expect(rng.nextInt(below: currentBound), int.parse(parts[1]),
              reason: line);
          nextIntChecked++;
        }
      }
      expect(nextIntChecked, 5600);
      expect(edgesChecked, greaterThan(0));
    });
  });
}

/// Checks one EDGES line from the proof's ground truth against the
/// ported PriceEighths. Returns 1 when the line was a checkable edge,
/// 0 for lines that test the language rather than this class
/// (multiply-wrap and unsigned-shift probes, whose behavior the
/// stream replay already covers end to end).
int _checkEdgeLine(String line) {
  var match = RegExp(r'^settle eighths=(\d+) shares=(\d+) = (\d+)$')
      .firstMatch(line);
  if (match != null) {
    final price = PriceEighths(int.parse(match.group(1)!));
    expect(price.settlementCents(shares: int.parse(match.group(2)!)),
        int.parse(match.group(3)!),
        reason: line);
    return 1;
  }
  match = RegExp(r'^centsTimesTwo eighths=(\d+) = (\d+)$').firstMatch(line);
  if (match != null) {
    expect(PriceEighths(int.parse(match.group(1)!)).centsTimesTwo,
        int.parse(match.group(2)!),
        reason: line);
    return 1;
  }
  match = RegExp(r'^exactCents eighths=(\d+) = (\d+|null)$').firstMatch(line);
  if (match != null) {
    final actual = PriceEighths(int.parse(match.group(1)!)).exactCents;
    expect(actual?.toString() ?? 'null', match.group(2), reason: line);
    return 1;
  }
  match = RegExp(r'^exactFromCents cents=(\d+) = (\d+|null)$')
      .firstMatch(line);
  if (match != null) {
    final actual = PriceEighths.exactFromCents(int.parse(match.group(1)!));
    expect(actual?.eighths.toString() ?? 'null', match.group(2), reason: line);
    return 1;
  }
  match =
      RegExp(r'^times eighths=(\d+) shares=(\d+) = (\d+)$').firstMatch(line);
  if (match != null) {
    expect(
        PriceEighths(int.parse(match.group(1)!))
            .times(shares: int.parse(match.group(2)!)),
        int.parse(match.group(3)!),
        reason: line);
    return 1;
  }
  match = RegExp(r'^wholeDollars eighths=(\d+) = (\d+) rem (\d+)$')
      .firstMatch(line);
  if (match != null) {
    final price = PriceEighths(int.parse(match.group(1)!));
    expect(price.wholeDollars, int.parse(match.group(2)!), reason: line);
    expect(price.remainderEighths, int.parse(match.group(3)!), reason: line);
    return 1;
  }
  return 0;
}
