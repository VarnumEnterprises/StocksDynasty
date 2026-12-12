// Stocks Dynasty — the variation engine: seeded text over
// written line banks (Decision 89).
//
// Decision 89 (Gregory, Dec 8, 2026): the speech of the game's
// people — clerks, clients, the assistant, counsel — is made
// diverse and unique from play to play by a SEEDED VARIATION
// ENGINE over written line banks, not by a runtime AI. Every
// line the game speaks was written by a human hand, era-checked,
// and cut into a bank; the engine only CHOOSES, by a seed drawn
// from the run itself, so each playthrough speaks differently
// while the run stays reproducible: one firm seed and one item
// key always choose the same line, on every device, forever.
// The game contains no AI, sends nothing off the device, and
// needs no account or connection — the standing privacy
// directive and the school rule, carried in the design's own
// machinery.
//
// This file is the engine and the banks' loader. The banks
// themselves stand in assets/text/era1-line-banks.json, authored
// for Era 1 in the period voice of 1926 business correspondence
// (see the file's own provenance note): formal address, plain
// sentences, no contraction in any line, and no fact about the
// market, any company, or any price anywhere in them. The
// parser is strict in the roster parser's manner: a bank that
// is missing, empty, or carries a line with a broken or unknown
// slot fails the whole load, and the founding gate states the
// failure plainly — the firm does not open on half-read banks.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// The bundled Era 1 line banks' asset path, as declared in the
/// app pubspec.
const String kLineBanksAsset = 'assets/text/era1-line-banks.json';

/// The slots a bank line may carry, filled from real state at
/// the moment a letter is made: the firm's name, a banked
/// instruction proposal, an order's shares and company, and a
/// formal address (Mr. Ruff, Miss Bowtie).
const Set<String> kLineBankSlots = <String>{
  'firm',
  'proposal',
  'shares',
  'company',
  'address',
};

/// A stable 64-bit hash of a string, FNV-1a with a SplitMix
/// final mix: the variation engine's one source of choice. Pure
/// arithmetic on the string's code units — the same key hashes
/// the same on every platform and every run, which is the whole
/// of the engine's determinism.
int variationHash(String text) {
  int hash = 0xcbf29ce484222325;
  for (final int unit in text.codeUnits) {
    hash ^= unit;
    hash *= 0x100000001b3;
  }
  hash ^= hash >> 29;
  hash *= 0xbf58476d1ce4e5b9;
  hash ^= hash >> 32;
  return hash;
}

/// Chooses one entry of [entries] for [key] under [seed]: the
/// firm's seed and the item's key together. The same pair always
/// chooses the same entry; a different firm seed re-deals every
/// choice in the game.
T variationPick<T>(List<T> entries, {required int seed, required String key}) {
  if (entries.isEmpty) {
    throw StateError('A variation choice was asked of an empty bank.');
  }
  final int hash = variationHash('$seed|$key');
  return entries[(hash & 0x7fffffffffffffff) % entries.length];
}

/// Fills a bank line's slots from real state. A line whose slot
/// the caller did not fill is a bank error, stated as such — a
/// letter is never sent out with a brace standing in it.
String variationFill(String template, Map<String, String> slots) {
  String filled = template;
  for (final MapEntry<String, String> slot in slots.entries) {
    filled = filled.replaceAll('{${slot.key}}', slot.value);
  }
  if (filled.contains('{') || filled.contains('}')) {
    throw FormatException('A line bank template kept a slot unfilled: $template');
  }
  return filled;
}

/// The Era 1 line banks, parsed whole: every named bank the
/// tray and the conversation draw from.
class LineBanks {
  const LineBanks(this.banks);

  /// The banks by name, each a list of written lines.
  final Map<String, List<String>> banks;

  /// The lines of one bank. A bank the file does not carry is a
  /// programming error against the shipped asset, stated plainly.
  List<String> bank(String name) {
    final List<String>? lines = banks[name];
    if (lines == null) {
      throw StateError('The line banks carry no bank named $name.');
    }
    return lines;
  }

  /// Chooses one line of the named bank for [key] under the
  /// firm's [seed].
  String pick(String bankName, {required int seed, required String key}) {
    return variationPick(bank(bankName), seed: seed, key: key);
  }

  /// Chooses one line and fills its slots in the same motion:
  /// the form the letter makers use.
  String compose(
    String bankName, {
    required int seed,
    required String key,
    Map<String, String> slots = const <String, String>{},
  }) {
    return variationFill(pick(bankName, seed: seed, key: key), slots);
  }
}

/// Parses the line banks' JSON strictly: a top-level banks
/// object; every bank a non-empty list of non-empty strings;
/// every slot a line carries a known one, with its brace closed.
/// Anything else throws, and the load fails with it — no partial
/// bank is ever spoken from.
LineBanks parseLineBanks(String text) {
  final Object? decoded = jsonDecode(text);
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('The line banks are not a JSON object.');
  }
  final Object? rawBanks = decoded['banks'];
  if (rawBanks is! Map<String, Object?>) {
    throw const FormatException('The line banks carry no banks object.');
  }
  if (rawBanks.isEmpty) {
    throw const FormatException('The line banks carry no banks at all.');
  }
  final Map<String, List<String>> banks = <String, List<String>>{};
  for (final MapEntry<String, Object?> entry in rawBanks.entries) {
    final Object? rawLines = entry.value;
    if (rawLines is! List || rawLines.isEmpty) {
      throw FormatException('The bank ${entry.key} is not a list of lines.');
    }
    final List<String> lines = <String>[];
    for (final Object? rawLine in rawLines) {
      if (rawLine is! String || rawLine.isEmpty) {
        throw FormatException('The bank ${entry.key} carries an empty line.');
      }
      _checkSlots(entry.key, rawLine);
      lines.add(rawLine);
    }
    banks[entry.key] = lines;
  }
  return LineBanks(banks);
}

/// Every brace in a bank line must open a known slot and close
/// again: a line the engine could not fill whole is a bank that
/// cannot ship.
void _checkSlots(String bankName, String line) {
  int from = 0;
  while (true) {
    final int open = line.indexOf('{', from);
    if (open < 0) {
      if (line.indexOf('}', from) >= 0) {
        throw FormatException('The bank $bankName carries a stray brace.');
      }
      return;
    }
    final int close = line.indexOf('}', open);
    if (close < 0) {
      throw FormatException('The bank $bankName carries an unclosed slot.');
    }
    final String slot = line.substring(open + 1, close);
    if (!kLineBankSlots.contains(slot)) {
      throw FormatException('The bank $bankName carries an unknown slot: $slot');
    }
    from = close + 1;
  }
}

LineBanks? _lineBanks;
Future<LineBanks>? _lineBanksLoad;

/// The one load of the bundled line banks, shared by the
/// founding gate, the tray, and the conversation, in the roster
/// loader's manner: the parsed file is kept for the length of
/// the run. A failed load is not kept — the next founding tries
/// again, and the gate's dialog has already said the firm
/// cannot open.
Future<LineBanks> loadLineBanks() {
  final LineBanks? ready = _lineBanks;
  if (ready != null) {
    return Future<LineBanks>.value(ready);
  }
  final Future<LineBanks>? inFlight = _lineBanksLoad;
  if (inFlight != null) {
    return inFlight;
  }
  final Future<LineBanks> load = () async {
    final String text = await rootBundle.loadString(kLineBanksAsset);
    final LineBanks parsed = parseLineBanks(text);
    _lineBanks = parsed;
    return parsed;
  }();
  _lineBanksLoad = load;
  unawaited(
    load.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        if (identical(_lineBanksLoad, load)) {
          _lineBanksLoad = null;
        }
      },
    ),
  );
  return load;
}

/// The banks already loaded in this run, or null where the load
/// has not landed: the session's turn observer reads this,
/// because a turn cannot wait on a disk — the founding gate and
/// the restore both land the load before the first turn can be
/// taken, so a standing session always finds them here.
LineBanks? get loadedLineBanks => _lineBanks;
