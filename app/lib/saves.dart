// Stocks Dynasty — saving: the app layer's save store, preferences,
// and firm session.
//
// The Dart port of the engine deliberately left the file store to
// the app layer (DART-PORT-2026-12-07-v1, Section 5.4): file
// locations differ per platform, while the format must not. This
// file is that layer. It mirrors the Swift reference store
// (app/Sources/StockCenturyEngine/SaveState.swift, JSONFileSaveStore)
// in behavior — the store writes the save's canonical bytes, writes
// atomically so a interrupted write never leaves a torn file, and
// classifies its failures in the same four SaveStoreError cases the
// engine package carries for exactly this purpose.
//
// Where the Swift store keeps one library file for every firm, the
// app store keeps one file per firm in a dedicated saves directory
// inside the app's documents folder: <documents>/saves/<firmID>.json,
// each file holding exactly one GameSave in its canonical byte form
// (GameSave.encodeCanonical — sorted keys, exact integers, identical
// bytes for identical states on every platform). One file per firm
// means one firm's write can never tear another firm's record, and
// removing a firm is removing its file.
//
// The engine package stays pure: nothing in this file is imported by
// it, and no file code enters it.
//
// The clients build (Dec 8, 2026) adds one companion record to the
// store: a firm's CLIENT BOOK (lib/client_state.dart), one file per
// firm standing in a folder of its own inside the saves folder —
// <documents>/saves/clients/<firmID>.json — written in the same
// canonical form, atomically, inside the session's one save chain.
// The book is app-layer state, not engine state: nothing in this
// build reaches the engine, and the engine's save format — the
// Swift oracle's, byte for byte — is untouched by it.

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'bankruptcy_state.dart';
import 'circle_state.dart';
import 'client_state.dart';
import 'data_set.dart';
import 'era_state.dart';
import 'house_state.dart';
import 'rivals_state.dart';
import 'tray_state.dart';
import 'offering_state.dart';
import 'venture_state.dart';

/// The autosave cadence of Decision 80, in the player's own terms,
/// as approved in Mockup 16 (v3): Each Turn is the standard the game
/// ships with; Every 15 Minutes and Never are the alternatives.
enum AutosaveMode {
  eachTurn('Each Turn', 'eachTurn'),
  every15Minutes('Every 15 Minutes', 'every15Minutes'),
  never('Never', 'never');

  const AutosaveMode(this.label, this.storageName);

  /// The words on the Settings plaque.
  final String label;

  /// The value written in the preferences file.
  final String storageName;

  static AutosaveMode fromStorageName(String? name) {
    for (final AutosaveMode mode in AutosaveMode.values) {
      if (mode.storageName == name) {
        return mode;
      }
    }
    return AutosaveMode.eachTurn;
  }
}

/// Where links open, the player's choice under Decision 57:
/// the platform's default browser, or a viewer inside the game.
/// The title screen footer links are the first links the choice
/// governs; the citations throughout the game follow it as they
/// arrive.
enum LinkOpenMode {
  defaultBrowser('Default Browser', 'defaultBrowser'),
  inGameViewer('In-Game Viewer', 'inGameViewer');

  const LinkOpenMode(this.label, this.storageName);

  /// The words on the Settings plaque.
  final String label;

  /// The value written in the preferences file.
  final String storageName;

  static LinkOpenMode fromStorageName(String? name) {
    for (final LinkOpenMode mode in LinkOpenMode.values) {
      if (mode.storageName == name) {
        return mode;
      }
    }
    return LinkOpenMode.defaultBrowser;
  }
}

/// How the encyclopedia's advantage-bearing entries stand, the
/// player's own choice under Decision 247: no knowledge in the
/// book is gated by era, and the one exception — content that
/// would give a player an unfair advantage read early — stands
/// under this choice. Timed is the standard the game ships
/// with: such an entry appears at its era. Under All at Once,
/// it stands open from the start.
enum EncyclopediaForesightMode {
  timed('Timed', 'timed'),
  allAtOnce('All at Once', 'allAtOnce');

  const EncyclopediaForesightMode(this.label, this.storageName);

  /// The words on the Settings plaque.
  final String label;

  /// The value written in the preferences file.
  final String storageName;

  static EncyclopediaForesightMode fromStorageName(String? name) {
    for (final EncyclopediaForesightMode mode
        in EncyclopediaForesightMode.values) {
      if (mode.storageName == name) {
        return mode;
      }
    }
    return EncyclopediaForesightMode.timed;
  }
}

/// A fresh firm identifier: filesystem-safe, unique to the founding,
/// and never reused, so two firms can never share a file. The
/// identifier is the file's name, so it is kept to letters, digits,
/// and dashes.
String newFirmID() {
  final math.Random rng = math.Random();
  final int micros = DateTime.now().microsecondsSinceEpoch;
  String hex(int value) =>
      (value & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
  final int hi = rng.nextInt(1 << 30) ^ micros;
  final int lo = rng.nextInt(1 << 30) ^ (micros >> 8) ^ rng.nextInt(1 << 30);
  return 'firm-${hex(hi)}${hex(lo)}';
}

/// One firm read back from the store: its save, and when the file
/// was last written — the standing the Your Firms list orders by.
class SavedFirm {
  const SavedFirm({required this.save, required this.savedAt});

  final GameSave save;
  final DateTime savedAt;
}

/// A save file that stands in the saves directory but could not be
/// read or decoded. The file itself is never touched: the entry
/// exists so the failure can be stated plainly instead of the firm
/// silently vanishing from the book.
class UnreadableSave {
  const UnreadableSave({required this.fileName, required this.savedAt});

  final String fileName;
  final DateTime savedAt;
}

/// The whole book, as the store reads it: every firm that decoded,
/// most recently saved first, and every file that did not.
class FirmListResult {
  const FirmListResult({required this.firms, required this.unreadable});

  final List<SavedFirm> firms;
  final List<UnreadableSave> unreadable;

  bool get isEmpty => firms.isEmpty && unreadable.isEmpty;
}

/// The file store for saved firms: one canonical GameSave per file
/// in the documents folder's saves directory. All failures are thrown as
/// SaveStoreException carrying the Swift store's error cases —
/// encodingFailed, writeFailed, readFailed, decodingFailed — so the
/// session and the pages can state them plainly.
class FirmSaveStore {
  FirmSaveStore({required this.documentsDirectory});

  /// A store whose documents folder is the platform's application
  /// documents directory, resolved through path_provider.
  factory FirmSaveStore.production() {
    return FirmSaveStore(documentsDirectory: getApplicationDocumentsDirectory);
  }

  /// A store rooted at a known documents folder — the tests' route,
  /// and any caller that already holds the folder.
  factory FirmSaveStore.inDirectory(Directory documents) {
    return FirmSaveStore(documentsDirectory: () async => documents);
  }

  /// Resolves the app's documents folder. Injected so the store can
  /// stand on a test folder without the platform channel.
  final Future<Directory> Function() documentsDirectory;

  static const String savesFolderName = 'saves';

  /// The folder inside the saves folder where the client books
  /// stand (the clients build, lib/client_state.dart): one file
  /// per firm, named for the firm as the saves are. A folder of
  /// its own, so the firm list's read of the saves folder —
  /// which takes every file standing in it for a firm save —
  /// never meets a client book and calls it unreadable.
  static const String clientBooksFolderName = 'clients';

  /// The folder inside the saves folder where the message
  /// trays stand (the tray build, lib/tray_state.dart): one file
  /// per firm, named for the firm as the saves are. A folder of
  /// its own for the same reason as the client books': the firm
  /// list's read of the saves folder never meets a tray.
  static const String messageTraysFolderName = 'trays';

  /// The folder inside the saves folder where the house
  /// states stand (the house economics build, lib/
  /// house_state.dart): one file per firm, named for the firm
  /// as the saves are. A folder of its own for the same
  /// reason as the trays': the firm list's read of the saves
  /// folder never meets a household.
  static const String houseStatesFolderName = 'houses';

  /// The folder inside the saves folder where the
  /// bankruptcy records stand (the bankruptcy build, lib/
  /// bankruptcy_state.dart): one file per firm, named for
  /// the firm as the saves are. A folder of its own for the
  /// same reason as the households': the firm list's read of
  /// the saves folder never meets a bankruptcy record.
  static const String bankruptcyStatesFolderName = 'bankruptcies';

  /// The folder inside the saves folder where the inner
  /// circle states stand (the inner circle build, lib/
  /// circle_state.dart): one file per firm, named for the
  /// firm as the saves are. A folder of its own for the same
  /// reason as the bankruptcy records': the firm list's read
  /// of the saves folder never meets a circle.
  static const String circleStatesFolderName = 'circles';

  /// The folder inside the saves folder where the era
  /// records stand (the era report card build, lib/
  /// era_state.dart): one file per firm, named for the firm
  /// as the saves are. A folder of its own for the same
  /// reason as the circles': the firm list's read of the
  /// saves folder never meets an era record.
  static const String eraStatesFolderName = 'eras';

  /// The folder inside the saves folder where the rival
  /// houses' states stand (the rivals build, lib/
  /// rivals_state.dart): one file per firm, named for the
  /// firm as the saves are. A folder of its own for the same
  /// reason as the era records': the firm list's read of the
  /// saves folder never meets a street.
  static const String rivalStatesFolderName = 'rivals';

  /// The folder inside the saves folder where the venture
  /// books stand (the venture desk build, lib/
  /// venture_state.dart): one file per firm, named for the
  /// firm as the saves are. A folder of its own for the same
  /// reason as the streets': the firm list's read of the
  /// saves folder never meets a venture book.
  static const String ventureBooksFolderName = 'ventures';

  /// The folder inside the saves folder where the New Issues
  /// books stand (the 0.15.x line, lib/offering_state.dart):
  /// one file per firm, named for the firm as the saves are.
  /// A folder of its own for the same reason as the venture
  /// books': the firm list's read of the saves folder never
  /// meets an offering book.
  static const String offeringBooksFolderName = 'offerings';

  /// The folder inside the saves folder where the dynasty's
  /// Legacy record stands (lib/bankruptcy_state.dart): one
  /// record for the whole dynasty, in a folder of its own so
  /// the firm list's read of the saves folder never meets it
  /// and calls it a firm.
  static const String legacyFolderName = 'legacy';

  /// The Legacy record's file name inside its folder.
  static const String legacyRecordFileName = 'record.json';

  /// The folder inside the saves folder where the firms' data
  /// set records stand (Decisions 136 and 137, lib/
  /// data_set.dart): one file per firm, named for the firm as
  /// the saves are, each naming the century its firm stands in,
  /// plainly, in the set's own presentation name. A folder of
  /// its own for the same reason as the venture books': the
  /// firm list's read of the saves folder never meets a record
  /// and calls it a firm. The record stands in the app layer's
  /// own store, beside the save, because the engine's save
  /// format is the Swift oracle's, byte for byte, and gains no
  /// field: the pack identity the save already carries stands
  /// as the check the record is read against (lib/firms.dart).
  static const String dataSetRecordsFolderName = 'data-sets';

  /// The folder inside the saves folder where the firms' pack
  /// sequence records stand (the playthrough fix build): one
  /// file per firm, named for the firm as the saves are, each
  /// carrying the sequence of packs the firm has stood on, in
  /// the order it stood on them — the record the restore
  /// checks the save's own pack identity against, so a firm
  /// that has crossed its era changeovers restores on the
  /// pack it stands on, not the pack it was founded on. A
  /// folder of its own, for the data set records' own reason.
  /// The record stands in the app layer's store for the data
  /// set record's own reason: the engine's save format is the
  /// Swift oracle's, byte for byte, and gains no field.
  static const String packSequenceRecordsFolderName = 'pack-sequences';

  Future<Directory> _savesDirectory() async {
    final Directory documents = await documentsDirectory();
    final Directory saves = Directory(
      path.join(documents.path, savesFolderName),
    );
    if (!await saves.exists()) {
      await saves.create(recursive: true);
    }
    return saves;
  }

  File _fileFor(Directory saves, String firmID) {
    return File(path.join(saves.path, '$firmID.json'));
  }

  /// Writes one firm's save as its own file, atomically: the bytes
  /// go to a temporary file in the same folder first, and the rename
  /// onto the firm's file is the commit, as with the Swift store's
  /// atomic write. A firm only ever overwrites its own file.
  Future<void> saveFirm(GameSave save) async {
    final String bytes;
    try {
      bytes = save.encodeCanonical();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.encodingFailed);
    }
    final Directory saves;
    try {
      saves = await _savesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File target = _fileFor(saves, save.firmID);
    final File temp = File('${target.path}.tmp');
    try {
      await temp.writeAsString(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        // A rename cannot replace an existing file on every
        // platform; the old save gives way and the new one lands.
        if (await target.exists()) {
          await target.delete();
        }
        await temp.rename(target.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// Reads one firm's save back. A missing file is readFailed; a
  /// file that does not decode is decodingFailed, and the file is
  /// left exactly as it stands.
  Future<GameSave> loadFirm(String firmID) async {
    final Directory saves;
    try {
      saves = await _savesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final File file = _fileFor(saves, firmID);
    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    try {
      return GameSave.fromJson(parseJson(text));
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.decodingFailed);
    }
  }

  /// Reads the whole book. Firms that decode stand in the list,
  /// most recently saved first; files that do not decode are
  /// reported as unreadable, never silently dropped and never
  /// deleted.
  Future<FirmListResult> listFirms() async {
    final Directory saves;
    try {
      saves = await _savesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final List<SavedFirm> firms = <SavedFirm>[];
    final List<UnreadableSave> unreadable = <UnreadableSave>[];
    await for (final FileSystemEntity entity in saves.list()) {
      if (entity is! File) {
        continue;
      }
      final String name = path.basename(entity.path);
      if (!name.endsWith('.json')) {
        continue;
      }
      final DateTime savedAt = await entity.stat().then(
        (FileStat stat) => stat.modified,
        onError: (_) => DateTime.fromMillisecondsSinceEpoch(0),
      );
      try {
        final String text = await entity.readAsString();
        firms.add(
          SavedFirm(save: GameSave.fromJson(parseJson(text)), savedAt: savedAt),
        );
      } catch (_) {
        unreadable.add(UnreadableSave(fileName: name, savedAt: savedAt));
      }
    }
    firms.sort((SavedFirm a, SavedFirm b) {
      final int byTime = b.savedAt.compareTo(a.savedAt);
      return byTime != 0 ? byTime : a.save.firmID.compareTo(b.save.firmID);
    });
    unreadable.sort(
      (UnreadableSave a, UnreadableSave b) => b.savedAt.compareTo(a.savedAt),
    );
    return FirmListResult(firms: firms, unreadable: unreadable);
  }

  /// The most recently saved firm that can be read, or null when
  /// the book holds none.
  Future<SavedFirm?> mostRecent() async {
    final FirmListResult result = await listFirms();
    return result.firms.isEmpty ? null : result.firms.first;
  }

  /// Removes one firm's file — the Your Firms Remove, after the
  /// player's confirmation. A file already gone is not an error.
  Future<void> deleteFirm(String firmID) async {
    final Directory saves;
    try {
      saves = await _savesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File file = _fileFor(saves, firmID);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  Future<Directory> _clientBooksDirectory() async {
    final Directory saves = await _savesDirectory();
    final Directory books = Directory(
      path.join(saves.path, clientBooksFolderName),
    );
    if (!await books.exists()) {
      await books.create(recursive: true);
    }
    return books;
  }

  File _clientBookFileFor(Directory books, String firmID) {
    return File(path.join(books.path, '$firmID.json'));
  }

  /// Writes one firm's client book beside its save, atomically,
  /// the save's own way: the canonical bytes to a temporary file
  /// in the same folder, and the rename as the commit. The
  /// session calls this inside its one save chain, immediately
  /// after the firm's own write, so a book and its firm are
  /// never written by two hands at once.
  Future<void> saveClientBook(String firmID, ClientBookState book) async {
    final String bytes;
    try {
      bytes = book.encodeCanonical();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.encodingFailed);
    }
    final Directory books;
    try {
      books = await _clientBooksDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File target = _clientBookFileFor(books, firmID);
    final File temp = File('${target.path}.tmp');
    try {
      await temp.writeAsString(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        if (await target.exists()) {
          await target.delete();
        }
        await temp.rename(target.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// Reads one firm's client book back. A missing file is
  /// readFailed, as with a missing save; a file that does not
  /// decode is decodingFailed, and the file is left exactly as
  /// it stands. The restore route decides what either means for
  /// the firm (lib/firms.dart): a firm whose book cannot be
  /// read opens with a book seated at its standing date, and
  /// the firm itself is never refused for its book's sake.
  Future<ClientBookState> loadClientBook(String firmID) async {
    final Directory books;
    try {
      books = await _clientBooksDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final File file = _clientBookFileFor(books, firmID);
    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    try {
      return ClientBookState.fromJson(parseJson(text));
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.decodingFailed);
    }
  }

  /// Removes one firm's client book — the companion of
  /// [deleteFirm] on the Your Firms Remove. A file already gone
  /// is not an error.
  Future<void> deleteClientBook(String firmID) async {
    final Directory books;
    try {
      books = await _clientBooksDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File file = _clientBookFileFor(books, firmID);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  Future<Directory> _messageTraysDirectory() async {
    final Directory saves = await _savesDirectory();
    final Directory trays = Directory(
      path.join(saves.path, messageTraysFolderName),
    );
    if (!await trays.exists()) {
      await trays.create(recursive: true);
    }
    return trays;
  }

  File _messageTrayFileFor(Directory trays, String firmID) {
    return File(path.join(trays.path, '$firmID.json'));
  }

  /// Writes one firm's message tray beside its save, atomically,
  /// the save's own way, inside the session's one save chain
  /// immediately after the client book: firm, book, and tray are
  /// never written by two hands at once.
  Future<void> saveMessageTray(String firmID, MessageTrayState tray) async {
    final String bytes;
    try {
      bytes = tray.encodeCanonical();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.encodingFailed);
    }
    final Directory trays;
    try {
      trays = await _messageTraysDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File target = _messageTrayFileFor(trays, firmID);
    final File temp = File('${target.path}.tmp');
    try {
      await temp.writeAsString(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        if (await target.exists()) {
          await target.delete();
        }
        await temp.rename(target.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// Reads one firm's message tray back. A missing file is
  /// readFailed, as with a missing save; a file that does not
  /// decode is decodingFailed, and the file is left exactly as
  /// it stands. The restore route decides what either means for
  /// the firm (lib/firms.dart): a firm whose tray cannot be read
  /// opens with a tray seated at its standing date, and the firm
  /// itself is never refused for its tray's sake.
  Future<MessageTrayState> loadMessageTray(String firmID) async {
    final Directory trays;
    try {
      trays = await _messageTraysDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final File file = _messageTrayFileFor(trays, firmID);
    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    try {
      return MessageTrayState.fromJson(parseJson(text));
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.decodingFailed);
    }
  }

  /// Removes one firm's message tray — the companion of
  /// [deleteFirm] on the Your Firms Remove. A file already gone
  /// is not an error.
  Future<void> deleteMessageTray(String firmID) async {
    final Directory trays;
    try {
      trays = await _messageTraysDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File file = _messageTrayFileFor(trays, firmID);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  Future<Directory> _houseStatesDirectory() async {
    final Directory saves = await _savesDirectory();
    final Directory houses = Directory(
      path.join(saves.path, houseStatesFolderName),
    );
    if (!await houses.exists()) {
      await houses.create(recursive: true);
    }
    return houses;
  }

  File _houseStateFileFor(Directory houses, String firmID) {
    return File(path.join(houses.path, '$firmID.json'));
  }

  /// Writes one firm's house state beside its save, atomically,
  /// the save's own way, inside the session's one save chain
  /// immediately after the message tray: firm, book, tray, and
  /// household are never written by two hands at once.
  Future<void> saveHouseState(String firmID, HouseState house) async {
    final String bytes;
    try {
      bytes = house.encodeCanonical();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.encodingFailed);
    }
    final Directory houses;
    try {
      houses = await _houseStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File target = _houseStateFileFor(houses, firmID);
    final File temp = File('${target.path}.tmp');
    try {
      await temp.writeAsString(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        if (await target.exists()) {
          await target.delete();
        }
        await temp.rename(target.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// Reads one firm's house state back. A missing file is
  /// readFailed, as with a missing save; a file that does not
  /// decode is decodingFailed, and the file is left exactly as
  /// it stands. The restore route decides what either means
  /// for the firm (lib/firms.dart): a firm whose household
  /// cannot be read opens with a household seated at its
  /// standing date, and the firm itself is never refused for
  /// its household's sake.
  Future<HouseState> loadHouseState(String firmID) async {
    final Directory houses;
    try {
      houses = await _houseStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final File file = _houseStateFileFor(houses, firmID);
    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    try {
      return HouseState.fromJson(parseJson(text));
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.decodingFailed);
    }
  }

  /// Removes one firm's house state — the companion of
  /// [deleteFirm] on the Your Firms Remove. A file already gone
  /// is not an error.
  Future<void> deleteHouseState(String firmID) async {
    final Directory houses;
    try {
      houses = await _houseStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File file = _houseStateFileFor(houses, firmID);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  Future<Directory> _bankruptcyStatesDirectory() async {
    final Directory saves = await _savesDirectory();
    final Directory records = Directory(
      path.join(saves.path, bankruptcyStatesFolderName),
    );
    if (!await records.exists()) {
      await records.create(recursive: true);
    }
    return records;
  }

  File _bankruptcyStateFileFor(Directory records, String firmID) {
    return File(path.join(records.path, '$firmID.json'));
  }

  /// Writes one firm's bankruptcy record beside its save,
  /// atomically, the save's own way, inside the session's one
  /// save chain immediately after the house state: firm,
  /// book, tray, household, and bankruptcy record are never
  /// written by two hands at once.
  Future<void> saveBankruptcyState(
    String firmID,
    BankruptcyState record,
  ) async {
    final String bytes;
    try {
      bytes = record.encodeCanonical();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.encodingFailed);
    }
    final Directory records;
    try {
      records = await _bankruptcyStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File target = _bankruptcyStateFileFor(records, firmID);
    final File temp = File('${target.path}.tmp');
    try {
      await temp.writeAsString(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        if (await target.exists()) {
          await target.delete();
        }
        await temp.rename(target.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// Reads one firm's bankruptcy record back. A missing file
  /// is readFailed, as with a missing save; a file that does
  /// not decode is decodingFailed, and the file is left
  /// exactly as it stands. The restore route decides what
  /// either means for the firm (lib/firms.dart): a firm whose
  /// record cannot be read opens with a fresh record, and the
  /// firm itself is never refused for its record's sake.
  Future<BankruptcyState> loadBankruptcyState(String firmID) async {
    final Directory records;
    try {
      records = await _bankruptcyStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final File file = _bankruptcyStateFileFor(records, firmID);
    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    try {
      return BankruptcyState.fromJson(parseJson(text));
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.decodingFailed);
    }
  }

  /// Removes one firm's bankruptcy record — the companion of
  /// [deleteFirm] on the Your Firms Remove. A file already
  /// gone is not an error.
  Future<void> deleteBankruptcyState(String firmID) async {
    final Directory records;
    try {
      records = await _bankruptcyStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File file = _bankruptcyStateFileFor(records, firmID);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  Future<Directory> _circleStatesDirectory() async {
    final Directory saves = await _savesDirectory();
    final Directory circles = Directory(
      path.join(saves.path, circleStatesFolderName),
    );
    if (!await circles.exists()) {
      await circles.create(recursive: true);
    }
    return circles;
  }

  File _circleStateFileFor(Directory circles, String firmID) {
    return File(path.join(circles.path, '$firmID.json'));
  }

  /// Writes one firm's inner circle state beside its save,
  /// atomically, the save's own way, inside the session's one
  /// save chain immediately after the bankruptcy record: firm,
  /// book, tray, household, bankruptcy record, and circle are
  /// never written by two hands at once.
  Future<void> saveCircleState(
    String firmID,
    InnerCircleState circle,
  ) async {
    final String bytes;
    try {
      bytes = circle.encodeCanonical();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.encodingFailed);
    }
    final Directory circles;
    try {
      circles = await _circleStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File target = _circleStateFileFor(circles, firmID);
    final File temp = File('${target.path}.tmp');
    try {
      await temp.writeAsString(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        if (await target.exists()) {
          await target.delete();
        }
        await temp.rename(target.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// Reads one firm's inner circle state back. A missing file
  /// is readFailed, as with a missing save; a file that does
  /// not decode is decodingFailed, and the file is left exactly
  /// as it stands. The restore route decides what either means
  /// for the firm (lib/firms.dart): a firm whose circle cannot
  /// be read opens with a fresh circle seated at its standing
  /// date, and the firm itself is never refused for its
  /// circle's sake.
  Future<InnerCircleState> loadCircleState(String firmID) async {
    final Directory circles;
    try {
      circles = await _circleStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final File file = _circleStateFileFor(circles, firmID);
    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    try {
      return InnerCircleState.fromJson(parseJson(text));
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.decodingFailed);
    }
  }

  /// Removes one firm's inner circle state — the companion of
  /// [deleteFirm] on the Your Firms Remove. A file already gone
  /// is not an error.
  Future<void> deleteCircleState(String firmID) async {
    final Directory circles;
    try {
      circles = await _circleStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File file = _circleStateFileFor(circles, firmID);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  Future<Directory> _eraStatesDirectory() async {
    final Directory saves = await _savesDirectory();
    final Directory eras = Directory(path.join(saves.path, eraStatesFolderName));
    if (!await eras.exists()) {
      await eras.create(recursive: true);
    }
    return eras;
  }

  File _eraStateFileFor(Directory eras, String firmID) {
    return File(path.join(eras.path, '$firmID.json'));
  }

  /// Writes one firm's era record beside its save, atomically,
  /// the save's own way, inside the session's one save chain
  /// immediately after the circle: firm, book, tray, household,
  /// bankruptcy record, circle, and era record are never
  /// written by two hands at once.
  Future<void> saveEraState(String firmID, EraState era) async {
    final String bytes;
    try {
      bytes = era.encodeCanonical();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.encodingFailed);
    }
    final Directory eras;
    try {
      eras = await _eraStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File target = _eraStateFileFor(eras, firmID);
    final File temp = File('${target.path}.tmp');
    try {
      await temp.writeAsString(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        if (await target.exists()) {
          await target.delete();
        }
        await temp.rename(target.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// Reads one firm's era record back. A missing file is
  /// readFailed, as with a missing save; a file that does not
  /// decode is decodingFailed, and the file is left exactly as
  /// it stands. The restore route decides what either means
  /// for the firm (lib/firms.dart): a firm whose era record
  /// cannot be read opens with a fresh record seated at its
  /// standing date, and the firm itself is never refused for
  /// its record's sake.
  Future<EraState> loadEraState(String firmID) async {
    final Directory eras;
    try {
      eras = await _eraStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final File file = _eraStateFileFor(eras, firmID);
    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    try {
      return EraState.fromJson(parseJson(text));
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.decodingFailed);
    }
  }

  /// Removes one firm's era record — the companion of
  /// [deleteFirm] on the Your Firms Remove. A file already
  /// gone is not an error.
  Future<void> deleteEraState(String firmID) async {
    final Directory eras;
    try {
      eras = await _eraStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File file = _eraStateFileFor(eras, firmID);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  Future<Directory> _rivalStatesDirectory() async {
    final Directory saves = await _savesDirectory();
    final Directory rivals = Directory(
      path.join(saves.path, rivalStatesFolderName),
    );
    if (!await rivals.exists()) {
      await rivals.create(recursive: true);
    }
    return rivals;
  }

  File _rivalStateFileFor(Directory rivals, String firmID) {
    return File(path.join(rivals.path, '$firmID.json'));
  }

  /// Writes one firm's rival houses beside its save,
  /// atomically, the save's own way, inside the session's one
  /// save chain immediately after the era record: firm, book,
  /// tray, household, bankruptcy record, circle, era record,
  /// and street are never written by two hands at once.
  Future<void> saveRivalsState(String firmID, RivalsState rivals) async {
    final String bytes;
    try {
      bytes = rivals.encodeCanonical();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.encodingFailed);
    }
    final Directory rivalsDir;
    try {
      rivalsDir = await _rivalStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File target = _rivalStateFileFor(rivalsDir, firmID);
    final File temp = File('${target.path}.tmp');
    try {
      await temp.writeAsString(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        if (await target.exists()) {
          await target.delete();
        }
        await temp.rename(target.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// Reads one firm's rival houses back. A missing file is
  /// readFailed, as with a missing save; a file that does not
  /// decode is decodingFailed, and the file is left exactly as
  /// it stands. The restore route decides what either means
  /// for the firm (lib/firms.dart): a firm whose street cannot
  /// be read — every firm founded before the rivals build —
  /// seats its street from the rival count its standing save
  /// already carries, and the firm itself is never refused for
  /// its street's sake.
  Future<RivalsState> loadRivalsState(String firmID) async {
    final Directory rivalsDir;
    try {
      rivalsDir = await _rivalStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final File file = _rivalStateFileFor(rivalsDir, firmID);
    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    try {
      return RivalsState.fromJson(parseJson(text));
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.decodingFailed);
    }
  }

  /// Removes one firm's rival houses — the companion of
  /// [deleteFirm] on the Your Firms Remove. A file already
  /// gone is not an error.
  Future<void> deleteRivalsState(String firmID) async {
    final Directory rivalsDir;
    try {
      rivalsDir = await _rivalStatesDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File file = _rivalStateFileFor(rivalsDir, firmID);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  Future<Directory> _ventureBooksDirectory() async {
    final Directory saves = await _savesDirectory();
    final Directory ventures = Directory(
      path.join(saves.path, ventureBooksFolderName),
    );
    if (!await ventures.exists()) {
      await ventures.create(recursive: true);
    }
    return ventures;
  }

  File _ventureBookFileFor(Directory ventures, String firmID) {
    return File(path.join(ventures.path, '$firmID.json'));
  }

  /// Writes one firm's venture book beside its save,
  /// atomically, the save's own way, inside the session's one
  /// save chain immediately after the street: firm, book,
  /// tray, household, bankruptcy record, circle, era record,
  /// street, and venture book are never written by two hands
  /// at once.
  Future<void> saveVentureBook(String firmID, VentureBookState book) async {
    final String bytes;
    try {
      bytes = book.encodeCanonical();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.encodingFailed);
    }
    final Directory venturesDir;
    try {
      venturesDir = await _ventureBooksDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File target = _ventureBookFileFor(venturesDir, firmID);
    final File temp = File('${target.path}.tmp');
    try {
      await temp.writeAsString(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        if (await target.exists()) {
          await target.delete();
        }
        await temp.rename(target.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// Reads one firm's venture book back. A missing file is
  /// readFailed, as with a missing save; a file that does not
  /// decode is decodingFailed, and the file is left exactly as
  /// it stands. The restore route decides what either means
  /// for the firm (lib/firms.dart): a firm whose book cannot
  /// be read — every firm founded before the venture desk
  /// build — opens with the standing book seated at its
  /// standing date, and the firm itself is never refused for
  /// its venture book's sake.
  Future<VentureBookState> loadVentureBook(String firmID) async {
    final Directory venturesDir;
    try {
      venturesDir = await _ventureBooksDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final File file = _ventureBookFileFor(venturesDir, firmID);
    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    try {
      return VentureBookState.fromJson(parseJson(text));
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.decodingFailed);
    }
  }

  /// Removes one firm's venture book — the companion of
  /// [deleteFirm] on the Your Firms Remove. A file already
  /// gone is not an error.
  Future<void> deleteVentureBook(String firmID) async {
    final Directory venturesDir;
    try {
      venturesDir = await _ventureBooksDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File file = _ventureBookFileFor(venturesDir, firmID);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  Future<Directory> _offeringBooksDirectory() async {
    final Directory saves = await _savesDirectory();
    final Directory offerings = Directory(
      path.join(saves.path, offeringBooksFolderName),
    );
    if (!await offerings.exists()) {
      await offerings.create(recursive: true);
    }
    return offerings;
  }

  File _offeringBookFileFor(Directory offerings, String firmID) {
    return File(path.join(offerings.path, '$firmID.json'));
  }

  /// Writes one firm's New Issues book beside its save,
  /// atomically, the save's own way, inside the session's one
  /// save chain immediately after the venture book: firm,
  /// book, tray, household, bankruptcy record, circle, era
  /// record, street, venture book, and offering book are
  /// never written by two hands at once.
  Future<void> saveOfferingBook(String firmID, OfferingBookState book) async {
    final String bytes;
    try {
      bytes = book.encodeCanonical();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.encodingFailed);
    }
    final Directory offeringsDir;
    try {
      offeringsDir = await _offeringBooksDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File target = _offeringBookFileFor(offeringsDir, firmID);
    final File temp = File('${target.path}.tmp');
    try {
      await temp.writeAsString(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        if (await target.exists()) {
          await target.delete();
        }
        await temp.rename(target.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// Reads one firm's New Issues book back. A missing file is
  /// readFailed, as with a missing save; a file that does not
  /// decode is decodingFailed, and the file is left exactly as
  /// it stands. The restore route decides what either means
  /// for the firm (lib/firms.dart): a firm whose book cannot
  /// be read — every firm founded before the 0.15.x line —
  /// opens with an empty book seated at its standing date,
  /// and the firm itself is never refused for its offering
  /// book's sake.
  Future<OfferingBookState> loadOfferingBook(String firmID) async {
    final Directory offeringsDir;
    try {
      offeringsDir = await _offeringBooksDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final File file = _offeringBookFileFor(offeringsDir, firmID);
    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    try {
      return OfferingBookState.fromJson(parseJson(text));
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.decodingFailed);
    }
  }

  /// Removes one firm's New Issues book — the companion of
  /// [deleteFirm] on the Your Firms Remove. A file already
  /// gone is not an error.
  Future<void> deleteOfferingBook(String firmID) async {
    final Directory offeringsDir;
    try {
      offeringsDir = await _offeringBooksDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File file = _offeringBookFileFor(offeringsDir, firmID);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  Future<File> _legacyRecordFile() async {
    final Directory saves = await _savesDirectory();
    final Directory legacy = Directory(
      path.join(saves.path, legacyFolderName),
    );
    if (!await legacy.exists()) {
      await legacy.create(recursive: true);
    }
    return File(path.join(legacy.path, legacyRecordFileName));
  }

  /// Writes the dynasty's Legacy record, atomically, the
  /// save's own way. The record belongs to no firm: it is
  /// written when a book closes (lib/bankruptcy.dart), and no
  /// firm's removal ever removes it.
  Future<void> saveLegacyRecord(LegacyRecord record) async {
    final String bytes;
    try {
      bytes = record.encodeCanonical();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.encodingFailed);
    }
    final File target;
    try {
      target = await _legacyRecordFile();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File temp = File('${target.path}.tmp');
    try {
      await temp.writeAsString(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        if (await target.exists()) {
          await target.delete();
        }
        await temp.rename(target.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// Reads the dynasty's Legacy record back. A record that
  /// does not stand yet is readFailed — no book has closed —
  /// and the callers that read it (the restart that appends
  /// to it, the assistant who recounts from it) seat an
  /// empty record in its place; a file that does not decode
  /// is decodingFailed, and the file is left exactly as it
  /// stands.
  Future<LegacyRecord> loadLegacyRecord() async {
    final File file;
    try {
      file = await _legacyRecordFile();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    try {
      return LegacyRecord.fromJson(parseJson(text));
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.decodingFailed);
    }
  }

  Future<Directory> _dataSetRecordsDirectory() async {
    final Directory saves = await _savesDirectory();
    final Directory records = Directory(
      path.join(saves.path, dataSetRecordsFolderName),
    );
    if (!await records.exists()) {
      await records.create(recursive: true);
    }
    return records;
  }

  File _dataSetRecordFileFor(Directory records, String firmID) {
    return File(path.join(records.path, '$firmID.json'));
  }

  /// Writes one firm's data set record beside its save,
  /// atomically, the save's own way: the canonical bytes to a
  /// temporary file in the same folder, and the rename as the
  /// commit. The record names the firm's century plainly
  /// (Decisions 136 and 137): the set's stable storage name
  /// under dataSet, the key the record is read back by, and
  /// the set's presentation name under dataSetName, so the
  /// standing reads true to any reader of the file. The session
  /// calls this inside its one save chain, immediately after
  /// the firm's own write, so a record and its firm are never
  /// written by two hands at once.
  Future<void> saveDataSetRecord(String firmID, GameDataSet set) async {
    final String bytes;
    try {
      bytes = canonicalJsonEncode(<String, Object?>{
        'dataSet': set.storageName,
        'dataSetName': set.presentationName,
      });
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.encodingFailed);
    }
    final Directory records;
    try {
      records = await _dataSetRecordsDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File target = _dataSetRecordFileFor(records, firmID);
    final File temp = File('${target.path}.tmp');
    try {
      await temp.writeAsString(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        if (await target.exists()) {
          await target.delete();
        }
        await temp.rename(target.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// Reads one firm's data set record back: the century the
  /// firm stands in, or null where no record stands — a firm
  /// founded before the record existed, whose save the restore
  /// reads by its pack identity instead (lib/firms.dart). A
  /// record that stands but does not decode, or names no set
  /// the game carries, is decodingFailed, and the file is left
  /// exactly as it stands; a record that cannot be read at all
  /// is readFailed. The restore route decides what either
  /// means for the firm: the firm itself is never refused for
  /// its record's sake.
  Future<GameDataSet?> loadDataSetRecord(String firmID) async {
    final Directory records;
    try {
      records = await _dataSetRecordsDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final File file = _dataSetRecordFileFor(records, firmID);
    if (!await file.exists()) {
      return null;
    }
    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    try {
      final Object? decoded = parseJson(text);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('The record is not a JSON object.');
      }
      final Object? rawName = decoded['dataSet'];
      final GameDataSet? set = GameDataSet.fromStorageName(
        rawName is String ? rawName : null,
      );
      if (set == null) {
        throw const FormatException('The record names no data set.');
      }
      return set;
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.decodingFailed);
    }
  }

  /// Removes one firm's data set record — the companion of
  /// [deleteFirm] on the Your Firms Remove. A file already gone
  /// is not an error.
  Future<void> deleteDataSetRecord(String firmID) async {
    final Directory records;
    try {
      records = await _dataSetRecordsDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File file = _dataSetRecordFileFor(records, firmID);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  Future<Directory> _packSequenceRecordsDirectory() async {
    final Directory saves = await _savesDirectory();
    final Directory records = Directory(
      path.join(saves.path, packSequenceRecordsFolderName),
    );
    if (!await records.exists()) {
      await records.create(recursive: true);
    }
    return records;
  }

  File _packSequenceRecordFileFor(Directory records, String firmID) {
    return File(path.join(records.path, '$firmID.json'));
  }

  /// Writes one firm's pack sequence record beside its save,
  /// atomically, the save's own way, as the data set record is
  /// written. The record names the packs the firm has stood
  /// on, in the order it stood on them, under packSequence —
  /// the founding pack first, and the pack the firm stands on
  /// last, which is the pack its save names. The session calls
  /// this inside its one save chain, immediately after the
  /// data set record, so the sequence and its firm are never
  /// written by two hands at once.
  Future<void> savePackSequenceRecord(
    String firmID,
    List<String> packSequence,
  ) async {
    final String bytes;
    try {
      bytes = canonicalJsonEncode(<String, Object?>{
        'packSequence': <Object?>[for (final String id in packSequence) id],
      });
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.encodingFailed);
    }
    final Directory records;
    try {
      records = await _packSequenceRecordsDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File target = _packSequenceRecordFileFor(records, firmID);
    final File temp = File('${target.path}.tmp');
    try {
      await temp.writeAsString(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        if (await target.exists()) {
          await target.delete();
        }
        await temp.rename(target.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// Reads one firm's pack sequence record back: the packs
  /// the firm has stood on, in order, or null where no record
  /// stands — a firm founded before the record existed, whose
  /// sequence the restore reads as the one pack its save
  /// names (lib/firms.dart). A record that stands but does
  /// not decode, or carries no sequence, is decodingFailed,
  /// and the file is left exactly as it stands; a record that
  /// cannot be read at all is readFailed. The restore route
  /// decides what either means for the firm.
  Future<List<String>?> loadPackSequenceRecord(String firmID) async {
    final Directory records;
    try {
      records = await _packSequenceRecordsDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    final File file = _packSequenceRecordFileFor(records, firmID);
    if (!await file.exists()) {
      return null;
    }
    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.readFailed);
    }
    try {
      final Object? decoded = parseJson(text);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('The record is not a JSON object.');
      }
      final Object? rawSequence = decoded['packSequence'];
      if (rawSequence is! List<Object?> || rawSequence.isEmpty) {
        throw const FormatException('The record carries no pack sequence.');
      }
      final List<String> sequence = <String>[];
      for (final Object? entry in rawSequence) {
        if (entry is! String) {
          throw const FormatException(
            'The pack sequence carries a name that is not a name.',
          );
        }
        sequence.add(entry);
      }
      return sequence;
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.decodingFailed);
    }
  }

  /// Removes one firm's pack sequence record — the companion
  /// of [deleteFirm] on the Your Firms Remove, as the data
  /// set record's removal is. A file already gone is not an
  /// error.
  Future<void> deletePackSequenceRecord(String firmID) async {
    final Directory records;
    try {
      records = await _packSequenceRecordsDirectory();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File file = _packSequenceRecordFileFor(records, firmID);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }
}

/// The app's own small preferences, kept apart from the firm saves:
/// one JSON file in the documents folder, written atomically the
/// same way. It carries the autosave cadence (Decision 80), the
/// link destination choice (Decision 57), the
/// record of firms whose assistant tour stands settled, and the
/// record of where an unfinished tour stands (the tutorial build
/// and the tour resume build, lib/tutorial.dart) — player-facing
/// records about how the app treats the player, none of them game
/// data, so none of them rides in a GameSave. The whole file is
/// read and written as one map of values, so a write for one
/// record never erases another.
///
/// A preferences file that cannot be read is not game data: the
/// readers fall back to the shipped standards — Each Turn, and no
/// tour settled — and the next choice the player makes writes a
/// clean file.
class AppPreferences {
  AppPreferences({required this.documentsDirectory});

  factory AppPreferences.production() {
    return AppPreferences(documentsDirectory: getApplicationDocumentsDirectory);
  }

  factory AppPreferences.inDirectory(Directory documents) {
    return AppPreferences(documentsDirectory: () async => documents);
  }

  final Future<Directory> Function() documentsDirectory;

  static const String preferencesFileName = 'preferences.json';

  /// The key the settled-tour record stands under: a list of
  /// firmIDs whose assistant tour is done — completed, declined,
  /// or ended — and is never offered again.
  static const String tourSettledFirmIDsKey = 'tourSettledFirmIDs';

  /// The key the tour-progress record stands under: a map from
  /// firmID to the record of where that firm's assistant tour
  /// stands — the step the walk had reached when the firm was
  /// left, with the facts its later lines speak (the tour resume
  /// build, lib/tutorial.dart, which owns the record's reading;
  /// this layer only keeps it). A firm standing in this record
  /// and not in the settled record is resumable; settling a firm
  /// clears its entry here in the same write, so a settled firm
  /// carries no progress.
  static const String tourProgressByFirmIDKey = 'tourProgressByFirmID';

  Map<String, Object?>? _cachedValues;

  Future<File> _file() async {
    final Directory documents = await documentsDirectory();
    return File(path.join(documents.path, preferencesFileName));
  }

  /// The whole preferences map, read once and held: every record
  /// the file carries, so a write for one of them keeps the rest.
  /// A file that cannot be read stands as an empty map.
  Future<Map<String, Object?>> _values() async {
    final Map<String, Object?>? cached = _cachedValues;
    if (cached != null) {
      return cached;
    }
    Map<String, Object?> values = <String, Object?>{};
    try {
      final File file = await _file();
      if (await file.exists()) {
        final Object? json = parseJson(await file.readAsString());
        if (json is Map<String, Object?>) {
          values = Map<String, Object?>.from(json);
        }
      }
    } catch (_) {
      values = <String, Object?>{};
    }
    _cachedValues = values;
    return values;
  }

  /// Writes the whole map, atomically, the store's way: a
  /// temporary file in the same folder, and the rename onto the
  /// preferences file as the commit. A failure is thrown as
  /// writeFailed so the caller can say so.
  /// The tail of the preferences writes. Every write of the
  /// whole file waits for the one before it: two writes standing
  /// on the file at once write through one shared temporary, and
  /// the rename fallback below — delete the standing file and
  /// rename again — can carry a good file away when a sibling
  /// write has consumed the temporary first. The tour's progress
  /// record (the tour resume build) is what first brought two
  /// writes within reach of each other, fired unawaited as the
  /// walk advances; serializing here keeps every writer of this
  /// file — settings, settled, progress — under the one rule.
  Future<void> _writeTail = Future<void>.value();

  /// Writes the whole preferences map, in turn: each call waits
  /// for the write before it to finish before its own begins. A
  /// failed write still reports its failure to its own caller;
  /// the tail behind it carries only the completion, so one
  /// failure never jams the writes that follow.
  Future<void> _writeValues(Map<String, Object?> values) {
    final Future<void> write = _writeTail.then(
      (_) => _writeValuesWhole(values),
    );
    _writeTail = write.catchError((Object _) {});
    return write;
  }

  Future<void> _writeValuesWhole(Map<String, Object?> values) async {
    final File file;
    try {
      file = await _file();
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
    final File temp = File('${file.path}.tmp');
    try {
      await temp.writeAsString(canonicalJsonEncode(values), flush: true);
      try {
        await temp.rename(file.path);
      } on FileSystemException {
        if (await file.exists()) {
          await file.delete();
        }
        await temp.rename(file.path);
      }
    } catch (_) {
      throw const SaveStoreException(SaveStoreError.writeFailed);
    }
  }

  /// The player's autosave cadence, Each Turn until they choose
  /// otherwise on the Settings page.
  Future<AutosaveMode> autosaveMode() async {
    final Map<String, Object?> values = await _values();
    final Object? value = values['autosaveMode'];
    if (value is String) {
      return AutosaveMode.fromStorageName(value);
    }
    return AutosaveMode.eachTurn;
  }

  /// Records the player's cadence choice, in memory and on disk.
  /// A failed write is thrown as writeFailed so the Settings page
  /// can say so; the in-memory choice still stands for the run.
  Future<void> setAutosaveMode(AutosaveMode mode) async {
    final Map<String, Object?> values = await _values();
    values['autosaveMode'] = mode.storageName;
    await _writeValues(values);
  }

  /// The player's link destination choice (Decision 57), the
  /// Default Browser until they choose otherwise on the Settings
  /// page. It stands in the same preferences file as the autosave
  /// cadence, beside it, under its own key.
  Future<LinkOpenMode> linkOpenMode() async {
    final Map<String, Object?> values = await _values();
    final Object? value = values['linkOpenMode'];
    if (value is String) {
      return LinkOpenMode.fromStorageName(value);
    }
    return LinkOpenMode.defaultBrowser;
  }

  /// Records the player's link destination choice, in memory and
  /// on disk. A failed write is thrown as writeFailed so the
  /// Settings page can say so; the in-memory choice still stands
  /// for the run.
  Future<void> setLinkOpenMode(LinkOpenMode mode) async {
    final Map<String, Object?> values = await _values();
    values['linkOpenMode'] = mode.storageName;
    await _writeValues(values);
  }

  /// The player's encyclopedia standing (Decision 247), Timed
  /// until they choose otherwise on the Settings page. It
  /// stands in the same preferences file, under its own key.
  Future<EncyclopediaForesightMode> encyclopediaForesightMode() async {
    final Map<String, Object?> values = await _values();
    final Object? value = values['encyclopediaForesightMode'];
    if (value is String) {
      return EncyclopediaForesightMode.fromStorageName(value);
    }
    return EncyclopediaForesightMode.timed;
  }

  /// Records the player's encyclopedia standing, in memory and
  /// on disk. A failed write is thrown as writeFailed so the
  /// Settings page can say so; the in-memory choice still
  /// stands for the run.
  Future<void> setEncyclopediaForesightMode(
    EncyclopediaForesightMode mode,
  ) async {
    final Map<String, Object?> values = await _values();
    values['encyclopediaForesightMode'] = mode.storageName;
    await _writeValues(values);
  }

  /// The firms whose assistant tour stands settled — completed,
  /// declined, or ended — and is never offered again. An absent or
  /// unreadable record reads as no firm settled.
  Future<Set<String>> tourSettledFirmIDs() async {
    final Map<String, Object?> values = await _values();
    final Object? raw = values[tourSettledFirmIDsKey];
    if (raw is List) {
      return raw.whereType<String>().toSet();
    }
    return <String>{};
  }

  /// Marks one firm's tour settled, keeping every other record in
  /// the file, and clears the firm's tour-progress entry in the
  /// same write — a settled firm carries no progress, and is
  /// never approached again. A firm already standing settled with
  /// no progress against it is not written again. A failed write
  /// is thrown as writeFailed; the tour keeps its own in-memory
  /// standing for the visit either way.
  Future<void> markTourSettled(String firmID) async {
    final Map<String, Object?> values = await _values();
    final Set<String> settled = await tourSettledFirmIDs();
    final bool settledChanged = settled.add(firmID);
    bool progressChanged = false;
    final Object? rawProgress = values[tourProgressByFirmIDKey];
    if (rawProgress is Map<String, Object?> &&
        rawProgress.containsKey(firmID)) {
      rawProgress.remove(firmID);
      progressChanged = true;
    }
    if (!settledChanged && !progressChanged) {
      return;
    }
    if (settledChanged) {
      values[tourSettledFirmIDsKey] = settled.toList()..sort();
    }
    await _writeValues(values);
  }

  /// The tour-progress record standing against one firm, or null
  /// when the firm carries none — its walk never began, or its
  /// tour already settled and the record went with it. An absent
  /// or unreadable record reads as no progress.
  Future<Map<String, Object?>?> tourProgressRecord(String firmID) async {
    final Map<String, Object?> values = await _values();
    final Object? raw = values[tourProgressByFirmIDKey];
    if (raw is Map<String, Object?>) {
      final Object? record = raw[firmID];
      if (record is Map<String, Object?>) {
        return Map<String, Object?>.from(record);
      }
    }
    return null;
  }

  /// Records where one firm's tour stands, keeping every other
  /// record in the file. A failed write is thrown as writeFailed;
  /// the tour keeps its own in-memory standing for the visit
  /// either way, as with the settled record.
  Future<void> recordTourProgress(
    String firmID,
    Map<String, Object?> record,
  ) async {
    final Map<String, Object?> values = await _values();
    final Object? raw = values[tourProgressByFirmIDKey];
    final Map<String, Object?> progress = raw is Map<String, Object?>
        ? raw
        : <String, Object?>{};
    progress[firmID] = Map<String, Object?>.from(record);
    values[tourProgressByFirmIDKey] = progress;
    await _writeValues(values);
  }
}

/// The save services the app runs on, bundled so the pages take one
/// dependency: the firm store and the preferences, standing on the
/// same documents folder.
class SaveServices {
  SaveServices({required this.store, required this.preferences});

  factory SaveServices.production() {
    Future<Directory> documents() => getApplicationDocumentsDirectory();
    return SaveServices(
      store: FirmSaveStore(documentsDirectory: documents),
      preferences: AppPreferences(documentsDirectory: documents),
    );
  }

  /// Services standing on one known folder — the tests' route.
  factory SaveServices.inDirectory(Directory documents) {
    return SaveServices(
      store: FirmSaveStore.inDirectory(documents),
      preferences: AppPreferences.inDirectory(documents),
    );
  }

  final FirmSaveStore store;
  final AppPreferences preferences;
}

SaveServices? _productionServices;

/// Test seam: when set, every page resolves these services instead
/// of the production ones, so the widget tests can stand the store
/// on a temporary folder. Production code never sets it.
@visibleForTesting
SaveServices? debugSaveServices;

/// The services the app resolves at run time: the test seam when a
/// test has set it, otherwise the one production bundle.
SaveServices resolveSaveServices() {
  final SaveServices? debug = debugSaveServices;
  if (debug != null) {
    return debug;
  }
  return _productionServices ??= SaveServices.production();
}

/// One open firm and its saving: the session the Office and the
/// Trading Floor run under, from the moment the office opens until
/// the player backs out of it.
///
/// The cadence (Decision 80) governs when the store is written:
///
///   * Each Turn — after every filled trade and every step, the
///     standing rule of the design. The session also writes once
///     when the office opens, so a founded firm stands in the book
///     from its first morning.
///   * Every 15 Minutes — a timer writes on that cadence while the
///     firm is open; the opening write still stands, and the
///     closing write (below) still lands.
///   * Never — no writes during play at all. The firm is written
///     when the player leaves the office by the app's own back
///     path — the office closing is the first step of that path
///     to the title screen — and that closing write is the only
///     one after the founding write.
///
/// Every 15 Minutes takes the same closing write as Never, so
/// leaving a firm cleanly never strands it at an older standing
/// than the player last saw. A failed write is reported through
/// [onSaveError] as a plain message; it never throws into the
/// pages and never passes silently.
class FirmSession {
  FirmSession({
    required this.engine,
    required this.firmName,
    required this.firmID,
    required this.services,
    this.cadenceInterval = const Duration(minutes: 15),
  });

  final GameEngine engine;
  final String firmName;
  final String firmID;
  final SaveServices services;

  /// The interval of the Every 15 Minutes cadence. A constructor
  /// parameter so the cadence can be proven in tests at a shorter
  /// beat; production takes the fifteen minutes of Decision 80.
  final Duration cadenceInterval;

  /// Where a failed save is stated, in plain words. The page in
  /// front of the player sets this to its own messenger; a save
  /// that fails with no page listening is still swallowed here
  /// rather than thrown — the next turn tries again.
  void Function(String message)? onSaveError;

  /// The firm's client book (lib/client_state.dart), where one
  /// stands: set by the founding and the restore before the
  /// session opens, and written inside this session's save chain
  /// on every write, immediately after the firm's own save, so
  /// the book and the firm land together or fail together. A
  /// session with no book writes its firm exactly as sessions
  /// always have.
  ClientBookState? clientBook;

  /// The firm's message tray (lib/tray_state.dart), where one
  /// stands: set beside the client book by the founding and the
  /// restore, and written inside the same save chain immediately
  /// after the book — firm, book, and tray land together or fail
  /// together. The turn observer brings the tray forward with
  /// the book, ahead of the write.
  MessageTrayState? messageTray;

  /// The firm's house state (lib/house_state.dart), where one
  /// stands: set beside the message tray by the founding and
  /// the restore, and written inside the same save chain
  /// immediately after the tray — firm, book, tray, and
  /// household land together or fail together. The turn
  /// settler brings the household's payroll forward ahead of
  /// the turn's observers and its write.
  HouseState? house;

  /// The firm's bankruptcy record (lib/bankruptcy_state.dart),
  /// where one stands: set beside the house state by the
  /// founding and the restore, and written inside the same
  /// save chain immediately after the household — firm, book,
  /// tray, household, and bankruptcy record land together or
  /// fail together. The turn judge reads the settlement's
  /// owing into it as the turns complete.
  BankruptcyState? bankruptcy;

  /// The firm's inner circle (lib/circle_state.dart), where
  /// one stands: set beside the bankruptcy record by the
  /// founding and the restore, and written inside the same
  /// save chain immediately after it — firm, book, tray,
  /// household, bankruptcy record, and circle land together or
  /// fail together. The turn observer brings the circle
  /// forward with the book and the tray as the turns complete.
  InnerCircleState? circle;

  /// The firm's era record (lib/era_state.dart), where one
  /// stands: set beside the circle by the founding and the
  /// restore, and written inside the same save chain
  /// immediately after it — firm, book, tray, household,
  /// bankruptcy record, circle, and era record land together
  /// or fail together. The turn observer brings the era
  /// record forward last of all, after the book, the tray,
  /// and the circle have settled the morning.
  EraState? era;

  /// The firm's rival houses (lib/rivals_state.dart), where
  /// they stand: set beside the era record by the founding and
  /// the restore, and written inside the same save chain
  /// immediately after it — firm, book, tray, household,
  /// bankruptcy record, circle, era record, and street land
  /// together or fail together. The departures the circle and
  /// the staffing judgments record name their houses from it
  /// as the turns complete.
  RivalsState? rivals;

  /// The firm's venture book (lib/venture_state.dart), where
  /// one stands: set beside the street by the founding and
  /// the restore, and written inside the same save chain
  /// immediately after it — firm, book, tray, household,
  /// bankruptcy record, circle, era record, street, and
  /// venture book land together or fail together. The turn
  /// observer brings the venture book forward with the
  /// circle, ahead of the era record, as the turns complete:
  /// a stage that lands moves firm cash alone, and no client
  /// purse is ever read or touched by it (Decisions 49, 76,
  /// and 98).
  VentureBookState? ventures;

  /// The firm's New Issues book (lib/offering_state.dart),
  /// where one stands: set beside the venture book by the
  /// founding and the restore, and written inside the same
  /// save chain immediately after it — firm, book, tray,
  /// household, bankruptcy record, circle, era record,
  /// street, venture book, and offering book land together
  /// or fail together. The turn observer brings the offering
  /// book forward with the venture book, ahead of the era
  /// record, as the turns complete: a seating moves shares
  /// into a book, a stage moves a purse, and a withdrawal
  /// returns a taking's money entire — each purse moved only
  /// in its own name (Decisions 98 and 236).
  OfferingBookState? offerings;

  /// The century this firm stands in (Decisions 136 and 137):
  /// the data set the player chose at the founding, set beside
  /// the venture book by the founding and the restore, and
  /// written inside the same save chain immediately after the
  /// firm's own save, in the store's own record (lib/
  /// data_set.dart, [FirmSaveStore.saveDataSetRecord]) — so
  /// the standing set is part of the game's saved state, named
  /// in it plainly, and a restored firm stands in the century
  /// it was founded in. A session with no set recorded writes
  /// its firm exactly as sessions always have; every firm
  /// founded before the record existed stands on the
  /// historical set, read from its save's pack identity at the
  /// restore.
  GameDataSet? dataSet;

  /// The packs this firm has stood on, in the order it stood
  /// on them (the playthrough fix build): the founding pack
  /// first, the pack the engine stands on last. The founding,
  /// the restore, and the restart each set it beside the data
  /// set; the era changeover appends the incoming era's pack
  /// as the engine re-seats on it. Written inside the same
  /// save chain immediately after the data set record, in the
  /// store's own record ([FirmSaveStore.savePackSequenceRecord]),
  /// so the restore can check the save's pack identity
  /// against the sequence and stand the firm on the pack it
  /// stands on. A session with no sequence recorded writes
  /// its firm exactly as sessions always have.
  List<String>? packSequence;

  /// Called as each turn completes, before the turn's write:
  /// the founding and the restore set it to bring the client
  /// book forward to the engine's new morning (arrivals and
  /// closings, lib/clients.dart), so the state the chain is
  /// about to write already stands at the turn's date. An
  /// observer that fails never breaks the turn — the write
  /// proceeds, and the book reconciles again at its next
  /// reading.
  void Function()? turnObserver;

  /// Called as each turn completes, ahead of the turn
  /// observer and the turn's write: the founding and the
  /// restore set it to settle the house payroll for the
  /// paydays the turn's step crossed (lib/house.dart), so the
  /// money the settlement moves out of firm cash has moved
  /// before any observer states a figure for the turn, and
  /// before the chain writes. A settler that fails never
  /// breaks the turn — the write proceeds, and the settlement
  /// is evaluated again at the next turn, its anchor unmoved.
  void Function()? turnSettler;

  /// Called as each turn completes, after the turn settler
  /// and before the turn observer and the turn's write: the
  /// founding and the restore set it to read the settlement
  /// the step just made into the firm's bankruptcy record
  /// (lib/bankruptcy.dart) — the judgment is a settlement's
  /// own reading, so it stands in the state the chain is
  /// about to write, and the screen that presents it is met
  /// before any further step. A judge that fails never breaks
  /// the turn — the write proceeds, and the judgment is read
  /// again at the next turn.
  void Function()? turnJudge;

  /// Whether the session stands retired: a firm that began
  /// again at its bankruptcy closed its book, and its session
  /// is retired by the restart (lib/bankruptcy.dart) so the
  /// closing of the old office writes nothing more — the old
  /// book's files are the restart's to remove, and a closing
  /// write landing after them would raise the closed firm
  /// back into the book.
  bool _retired = false;

  /// Whether the player has discarded the session at the
  /// office door: Quit to Menu without saving (the Exit Door
  /// Ruling, Design Brief v100) sets it through [discard], and
  /// from that moment the session writes nothing more — not at
  /// its closing, whenever the office's route completes, and
  /// not from a write still standing in its chain. Play since
  /// the last save the player could see is discarded, as the
  /// option's plain meaning states.
  bool _discarded = false;

  AutosaveMode _mode = AutosaveMode.eachTurn;
  Timer? _timer;
  bool _closed = false;

  AutosaveMode get mode => _mode;

  /// Opens the session: reads the cadence, writes the firm once
  /// when [saveFirst] stands (the founding write), and arms the
  /// cadence timer. A restored firm opens with saveFirst down —
  /// its file already carries its standing.
  Future<void> open({bool saveFirst = true}) async {
    _mode = await services.preferences.autosaveMode();
    if (saveFirst) {
      await saveNow();
    }
    _armTimer();
  }

  void _armTimer() {
    _timer?.cancel();
    _timer = null;
    if (_closed || _mode != AutosaveMode.every15Minutes) {
      return;
    }
    _timer = Timer.periodic(cadenceInterval, (_) {
      unawaited(saveNow());
    });
  }

  /// The tail of this session's save chain. Every write waits
  /// for the one before it: two turns taken in quick succession —
  /// two steps at the Advance control, a trade hard on a step —
  /// never have two writes in flight over the firm's one file.
  /// The store's write shares one temporary path per firm and
  /// commits by rename, a protocol that assumes one writer at a
  /// time; unserialized, two writes could rename each other's
  /// bytes, land out of turn order, or strike the file from
  /// under a later read. Chained, the writes land in the order
  /// the turns were taken, each snapshot taken as its turn comes.
  Future<void> _saveChain = Future<void>.value();

  /// Writes the firm's present standing, now — following any
  /// write still in flight, per the save chain above. Failures
  /// are reported through [onSaveError], never thrown, and the
  /// chain carries on past them, so one failed write never
  /// strands the turns that follow it.
  Future<void> saveNow() {
    // A retired session writes nothing, ever (the bankruptcy
    // build): its book is closed, and a late save called on
    // it — by a closing office, by a chain settling behind
    // the restart — must not land its firm back in the book.
    // A discarded session stands the same (the office-as-room
    // build): the player chose to leave without saving, and
    // no write of its stands to land after the choice. A
    // merely closed session is NOT barred here: close()
    // itself makes the closing write through this door.
    if (_retired || _discarded) {
      return Future<void>.value();
    }
    final Future<void> write = _saveChain.then((_) => _writeNow());
    _saveChain = write.catchError((Object _) {});
    return write;
  }

  Future<void> _writeNow() async {
    // A write chained before the player discarded the session
    // at the door, and not yet begun when the choice landed,
    // writes nothing: the discard stands from the moment of
    // the choice, and the chain reads it as each turn comes.
    if (_discarded) {
      return;
    }
    try {
      final GameSave save = engine.makeSave(firmID: firmID, firmName: firmName);
      await services.store.saveFirm(save);
      final GameDataSet? standingSet = dataSet;
      if (standingSet != null) {
        await services.store.saveDataSetRecord(firmID, standingSet);
      }
      final List<String>? standingSequence = packSequence;
      if (standingSequence != null) {
        await services.store.savePackSequenceRecord(
          firmID,
          standingSequence,
        );
      }
      final ClientBookState? book = clientBook;
      if (book != null) {
        await services.store.saveClientBook(firmID, book);
      }
      final MessageTrayState? tray = messageTray;
      if (tray != null) {
        await services.store.saveMessageTray(firmID, tray);
      }
      final HouseState? standingHouse = house;
      if (standingHouse != null) {
        await services.store.saveHouseState(firmID, standingHouse);
      }
      final BankruptcyState? standingRecord = bankruptcy;
      if (standingRecord != null) {
        await services.store.saveBankruptcyState(firmID, standingRecord);
      }
      final InnerCircleState? standingCircle = circle;
      if (standingCircle != null) {
        await services.store.saveCircleState(firmID, standingCircle);
      }
      final EraState? standingEra = era;
      if (standingEra != null) {
        await services.store.saveEraState(firmID, standingEra);
      }
      final RivalsState? standingRivals = rivals;
      if (standingRivals != null) {
        await services.store.saveRivalsState(firmID, standingRivals);
      }
      final VentureBookState? standingVentures = ventures;
      if (standingVentures != null) {
        await services.store.saveVentureBook(firmID, standingVentures);
      }
      final OfferingBookState? standingOfferings = offerings;
      if (standingOfferings != null) {
        await services.store.saveOfferingBook(firmID, standingOfferings);
      }
    } catch (_) {
      onSaveError?.call(
        'The firm could not be saved just now. Play goes on, and '
        'the save will be tried again.',
      );
    }
  }

  /// The turn-completed hook, called after a filled trade and
  /// after every step — a step taken on any screen that carries
  /// the Advance control (Decision 82) completes a turn exactly
  /// as one taken on the Trading Floor does: under Each Turn it
  /// writes at once; under the other cadences the turn alone
  /// writes nothing. The turn settler runs first of all, so the
  /// payroll the step made due has settled out of firm cash
  /// before the turn judge reads the settlement for a
  /// bankruptcy and the turn observer brings the book and the
  /// tray forward — every figure they state for the turn already
  /// carries the settlement — and the write that follows
  /// carries them all.
  Future<void> noteTurnCompleted() async {
    final void Function()? settler = turnSettler;
    if (settler != null) {
      try {
        settler();
      } catch (_) {
        // The settlement is evaluated again at the next turn,
        // its anchor unmoved; a failed settlement never breaks
        // a turn.
      }
    }
    final void Function()? judge = turnJudge;
    if (judge != null) {
      try {
        judge();
      } catch (_) {
        // The judgment is read again at the next turn; a
        // failed reading never breaks a turn.
      }
    }
    final void Function()? observer = turnObserver;
    if (observer != null) {
      try {
        observer();
      } catch (_) {
        // The book reconciles again at its next reading; a
        // failed reconciliation never breaks a turn.
      }
    }
    if (_mode == AutosaveMode.eachTurn) {
      await saveNow();
    }
  }

  /// Retires the session: the firm it served has closed its
  /// book (a restart at a bankruptcy, lib/bankruptcy.dart),
  /// and the session writes nothing more — not at its turns,
  /// which have ended, and not at its closing, whenever the
  /// old office's route completes. The restart removes the
  /// closed firm's files itself, after the chain has drained.
  void retire() {
    _retired = true;
    _closed = true;
    _timer?.cancel();
    _timer = null;
  }

  /// Discards the session at the player's own choice: Quit to
  /// Menu without saving, at the office door (the Exit Door
  /// Ruling). The timer stops, and the session writes nothing
  /// more — the closing that follows the office's route, in
  /// whichever caller's hands it lands, writes nothing either.
  /// What stands in the book is the last save the player could
  /// see, exactly as the choice stated.
  void discard() {
    _discarded = true;
    _closed = true;
    _timer?.cancel();
    _timer = null;
  }

  /// Closes the session as the office closes: the timer stops,
  /// and under Every 15 Minutes and Never the closing write lands,
  /// so the book holds the standing the player left. Under Each
  /// Turn the last turn already wrote it. A retired session
  /// closes in silence: its book is closed, and no write of
  /// its stands to land. A discarded session closes in the
  /// same silence, by the player's own choice at the door.
  Future<void> close() async {
    _closed = true;
    _timer?.cancel();
    _timer = null;
    if (_retired || _discarded) {
      return;
    }
    if (_mode != AutosaveMode.eachTurn) {
      await saveNow();
    }
  }
}
