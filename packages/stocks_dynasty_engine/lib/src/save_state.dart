/// Saved game state: one firm's complete state, the library of
/// firms, and the storage interface.
///
/// Port of `SaveState.swift`; the Swift source is the specification,
/// with the one redesign the re-scope plan directs (Section 1.1):
/// the model and library port directly, the storage protocol ports
/// as an abstract interface, and the JSON file store implementation
/// moves to the app layer's platform storage, because file locations
/// differ per platform while the format must not. (This package
/// imports no dart:io at all.) The in-memory store ports as-is.
///
/// Save format stays version 2 JSON, unchanged. Encoding uses the
/// canonical encoder (json_codec.dart): keys sorted recursively,
/// integers exact, UInt64 fields as unsigned decimals — identical
/// bytes for identical states on every platform, the property the
/// Swift suite asserts with its sorted-keys encoder.
///
/// Standing note (Bug Sweep M-11, Dec 19, 2026): the save-library
/// stack in this file — SaveLibrary, SaveStoring, AutosaveSession,
/// and InMemorySaveStore — is Swift-parity surface. The app layer
/// supersedes it with its own store (the app's lib/saves.dart,
/// FirmSaveStore and FirmSession), and no production code in the
/// Dart tree calls these types; they stand for parity with the
/// reference implementation and for the engine tests, not as a
/// second road for new work.
library;

import 'characters.dart';
import 'corporate_actions.dart';
import 'deterministic_random.dart';
import 'game_date.dart';
import 'game_engine.dart' show GameConfig, DelistingResolution, GameEngine;
import 'json_codec.dart';
import 'portfolio.dart';
import 'sorting.dart';

/// The complete saved state of one firm.
///
/// A save carries everything the engine needs to resume with identical
/// results: the clock, the portfolio, the random generator state, the
/// characters, and the resolution history. The data pack itself is not
/// copied into the save; the save records the pack identity, and the
/// loader must supply the same pack.
class GameSave {
  final String firmID;
  String firmName;
  final String packID;
  final int packVersion;
  final GameConfig config;
  final GameClock clock;
  final Portfolio firmPortfolio;
  final DeterministicRandom random;
  final OfficeCharacter headBroker;
  final OfficeCharacter assistant;
  final List<DelistingResolution> resolutionHistory;

  /// Corporate actions already crossed, kept as the audit record
  /// of what the engine applied. No decision reads this record:
  /// the protection against applying an action twice is the
  /// crossing rule itself — each step applies the actions in the
  /// half-open interval (from, through] of the dates it crosses,
  /// and the clock never runs backward, so a crossed action
  /// cannot be crossed again, in a running game or a restored
  /// one (Bug Sweep M-9, Dec 19, 2026).
  final List<AppliedCorporateAction> corporateActionHistory;

  GameSave({
    required this.firmID,
    required this.firmName,
    required this.packID,
    required this.packVersion,
    required this.config,
    required this.clock,
    required this.firmPortfolio,
    required this.random,
    required this.headBroker,
    required this.assistant,
    required List<DelistingResolution> resolutionHistory,
    required List<AppliedCorporateAction> corporateActionHistory,
  })  : resolutionHistory = List.unmodifiable(resolutionHistory),
        corporateActionHistory = List.unmodifiable(corporateActionHistory);

  factory GameSave.fromJson(Object? json) {
    final map = asObject(json, 'GameSave');
    return GameSave(
      firmID: asString(map['firmID'], 'firmID'),
      firmName: asString(map['firmName'], 'firmName'),
      packID: asString(map['packID'], 'packID'),
      packVersion: asInt(map['packVersion'], 'packVersion'),
      config: GameConfig.fromJson(map['config']),
      clock: GameClock.fromJson(map['clock']),
      firmPortfolio: Portfolio.fromJson(map['firmPortfolio']),
      random: DeterministicRandom.fromJson(map['random']),
      headBroker: OfficeCharacter.fromJson(map['headBroker']),
      assistant: OfficeCharacter.fromJson(map['assistant']),
      resolutionHistory: [
        for (final resolution
            in asArray(map['resolutionHistory'], 'resolutionHistory'))
          DelistingResolution.fromJson(resolution)
      ],
      corporateActionHistory: [
        for (final action
            in asArray(map['corporateActionHistory'], 'corporateActionHistory'))
          AppliedCorporateAction.fromJson(action)
      ],
    );
  }

  Map<String, Object?> toJson() => {
        'assistant': assistant.toJson(),
        'clock': clock.toJson(),
        'config': config.toJson(),
        'corporateActionHistory': [
          for (final action in corporateActionHistory) action.toJson()
        ],
        'firmID': firmID,
        'firmName': firmName,
        'firmPortfolio': firmPortfolio.toJson(),
        'headBroker': headBroker.toJson(),
        'packID': packID,
        'packVersion': packVersion,
        'random': random.toJson(),
        'resolutionHistory': [
          for (final resolution in resolutionHistory) resolution.toJson()
        ],
      };

  /// The canonical byte form of this save: the encoding the
  /// determinism checks compare.
  String encodeCanonical() => canonicalJsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is GameSave &&
      other.firmID == firmID &&
      other.firmName == firmName &&
      other.packID == packID &&
      other.packVersion == packVersion &&
      other.config == config &&
      other.clock == clock &&
      other.firmPortfolio == firmPortfolio &&
      other.random == random &&
      other.headBroker == headBroker &&
      other.assistant == assistant &&
      listEquals(other.resolutionHistory, resolutionHistory) &&
      listEquals(other.corporateActionHistory, corporateActionHistory);

  @override
  int get hashCode => Object.hash(
      firmID,
      firmName,
      packID,
      packVersion,
      config,
      clock,
      firmPortfolio,
      random,
      headBroker,
      assistant,
      Object.hashAll(resolutionHistory),
      Object.hashAll(corporateActionHistory));
}

/// Every saved firm for one player. Multiple firms per player is a
/// standing rule of the design, so the library is the storage unit.
class SaveLibrary {
  int formatVersion;
  List<GameSave> firms;

  /// Format version 2 adds the corporate action history and
  /// dividend income tracking of the 0.2.x line.
  SaveLibrary({this.formatVersion = 2, List<GameSave>? firms})
      : firms = List.of(firms ?? const []);

  factory SaveLibrary.fromJson(Object? json) {
    final map = asObject(json, 'SaveLibrary');
    return SaveLibrary(
      formatVersion: map['formatVersion'] == null
          ? 2
          : asInt(map['formatVersion'], 'formatVersion'),
      firms: [
        for (final firm in asArray(map['firms'] ?? const [], 'firms'))
          GameSave.fromJson(firm)
      ],
    );
  }

  Map<String, Object?> toJson() => {
        'firms': [for (final firm in firms) firm.toJson()],
        'formatVersion': formatVersion,
      };

  /// The canonical byte form of this library: the bytes a store
  /// writes, identical for identical states on every platform.
  String encodeCanonical() => canonicalJsonEncode(toJson());

  /// Decodes a library from its canonical byte form. Standing
  /// note (Bug Sweep N-5, Dec 19, 2026): in the Dart tree this is
  /// exercised by the engine tests only; the app layer reads its
  /// own store's records, not this form.
  static SaveLibrary decodeCanonical(String text) =>
      SaveLibrary.fromJson(parseJson(text));

  GameSave? saveFor(String firmID) {
    for (final firm in firms) {
      if (firm.firmID == firmID) return firm;
    }
    return null;
  }

  /// Inserts a save, or replaces the save with the same firm
  /// identifier. Autosave after every step uses this path.
  void upsert(GameSave save) {
    final index = firms.indexWhere((firm) => firm.firmID == save.firmID);
    if (index >= 0) {
      firms[index] = save;
    } else {
      firms.add(save);
    }
  }

  void remove({required String firmID}) {
    firms.removeWhere((firm) => firm.firmID == firmID);
  }

  @override
  bool operator ==(Object other) =>
      other is SaveLibrary &&
      other.formatVersion == formatVersion &&
      listEquals(other.firms, firms);

  @override
  int get hashCode => Object.hash(formatVersion, Object.hashAll(firms));
}

/// Storage for a save library. The game layer supplies a store backed
/// by local files and platform storage; tests use the in-memory store.
abstract interface class SaveStoring {
  void store(SaveLibrary library);
  SaveLibrary? load();
}

enum SaveStoreError {
  encodingFailed,
  decodingFailed,
  writeFailed,
  readFailed,
}

/// The thrown form of a [SaveStoreError] (Swift's enum conforms to
/// Error; Dart enums cannot be thrown idiomatically, so the error
/// value rides in this exception type).
class SaveStoreException implements Exception {
  final SaveStoreError error;
  const SaveStoreException(this.error);

  @override
  String toString() => 'SaveStoreException(${error.name})';
}

/// An in-memory store for tests and previews.
class InMemorySaveStore implements SaveStoring {
  SaveLibrary? _library;
  int _storeCount = 0;

  SaveLibrary? get library => _library;
  int get storeCount => _storeCount;

  @override
  void store(SaveLibrary library) {
    _library = library;
    _storeCount += 1;
  }

  @override
  SaveLibrary? load() => _library;
}

/// Coordinates autosave for one running game.
///
/// The rule from the design brief: autosave every step. The session
/// calls `autosave(engine:)` after each engine step, and the store
/// receives one write per step.
class AutosaveSession {
  final String firmID;
  String firmName;
  final SaveStoring store;
  final SaveLibrary _library;

  SaveLibrary get library => _library;

  AutosaveSession({
    required this.firmID,
    required this.firmName,
    required this.store,
    SaveLibrary? library,
  }) : _library = library ?? SaveLibrary();

  void autosave({required GameEngine engine}) {
    _library.upsert(engine.makeSave(firmID: firmID, firmName: firmName));
    store.store(_library);
  }
}
