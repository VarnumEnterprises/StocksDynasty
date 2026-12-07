import 'dart:io';

import 'package:test/test.dart';

/// The engine package boundary (FLUTTER-RESCOPE-PLAN-2026-12-07-v1
/// .md, Section 2): stocks_dynasty_engine imports nothing from
/// Flutter, no dart:io, and no platform APIs — the same discipline
/// the Swift package boundary enforced by structure. `dart analyze`
/// cannot express the rule, so this test scans every source file.
void main() {
  test('engine package lib/ imports no Flutter and no dart:io', () {
    final libDir = Directory('lib');
    expect(libDir.existsSync(), isTrue);
    final offenders = <String>[];
    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final source = entity.readAsStringSync();
      for (final forbidden in [
        'package:flutter',
        "import 'dart:io'",
        'import "dart:io"',
        "import 'dart:ffi'",
        'import "dart:ffi"',
      ]) {
        if (source.contains(forbidden)) {
          offenders.add('${entity.path} contains "$forbidden"');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
