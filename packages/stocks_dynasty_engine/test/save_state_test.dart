import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

/// Transcribed from the Swift suite's SaveStateTests
/// (ClockAndSaveTests.swift).
///
/// One substitution, directed by the re-scope plan (Section 1.1):
/// the Swift JSONFileSaveStore test is not transcribed here, because
/// the file-store implementation moves to the app layer's platform
/// storage in the Dart layout — this package imports no dart:io.
/// In its place, testCanonicalBytesRoundTrip proves the property the
/// file store exists to serve: a library encodes to canonical bytes
/// and decodes back to an equal library. The file store itself is
/// app-layer work, listed as remaining in DART-PORT-2026-12-07-v1.md.
void main() {
  group('SaveStateTests', () {
    test('testLibraryRoundTripsThroughJSON', () {
      final engine = Fixtures.engine(seed: 5);
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'steady-rail', shares: 3));
      final library = SaveLibrary();
      library.upsert(engine.makeSave(firmID: 'firm-1', firmName: 'First Firm'));
      final other = Fixtures.engine(seed: 6);
      library.upsert(other.makeSave(firmID: 'firm-2', firmName: 'Second Firm'));
      expect(library.firms.length, 2);
      final text = library.encodeCanonical();
      final decoded = SaveLibrary.decodeCanonical(text);
      expect(decoded, library);
    });

    test('testRestoredEngineMatchesOriginal', () {
      final engine = Fixtures.engine(seed: 11);
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'steady-rail', shares: 8));
      engine.step();
      final save = engine.makeSave(firmID: 'firm-1', firmName: 'Firm');
      final restored = GameEngine.restoring(save: save, pack: Fixtures.pack());
      expect(restored.makeSave(firmID: 'firm-1', firmName: 'Firm'), save);
    });

    test('testAutosaveWritesAfterEveryStep', () {
      final store = InMemorySaveStore();
      final engine = Fixtures.engine(seed: 3);
      final session =
          AutosaveSession(firmID: 'firm-1', firmName: 'Firm', store: store);
      engine.step();
      session.autosave(engine: engine);
      engine.step();
      session.autosave(engine: engine);
      expect(store.storeCount, 2);
      expect(store.library?.saveFor('firm-1')?.clock.stepIndex, 2);
    });

    test('testCanonicalBytesRoundTrip', () {
      final library = SaveLibrary();
      library.upsert(
          Fixtures.engine(seed: 8).makeSave(firmID: 'firm-9', firmName: 'Ninth Firm'));
      final text = library.encodeCanonical();
      final loaded = SaveLibrary.decodeCanonical(text);
      expect(loaded, library);
      // Byte-canonical: encoding the decoded library reproduces the
      // identical byte string.
      expect(loaded.encodeCanonical(), text);
    });
  });
}
