// Stocks Dynasty — the two data sets the game carries, and the
// standing of the one a game in progress stands on.
//
// Decision 136 (Gregory, Dec 16, 2026): the game carries two
// data sets — the historical set, reconstructed year by year by
// the dataset line, and the mock set the dataset line built for
// testing, which stands in the game permanently as a playable
// set beside it. The player chooses the set at the start of a
// new game, in the founding flow, before the firm is founded,
// and nothing is preselected silently. The chosen set governs
// the whole game that follows — the packs the game loads, the
// companies standing in its universe, and the story matter that
// follows them — and a game in progress never mixes sets.
//
// Decision 137 (Gregory, Dec 16, 2026): the sets stand under
// his exact names — the historical set is presented as
// "Real World Data"; the mock set is presented as
// "Invented Century" — and no other name stands for either set
// on the game's surfaces.
//
// The standing of a run: one game stands in the office at a
// time, and the loaders (the founding pack in lib/founding.dart,
// the news decks in lib/news.dart, the company descriptions in
// lib/company.dart) read the set the standing game stands on,
// each keeping its own cache per set, so a reading is always a
// reading of the one set. The founding sets the standing as the
// player chooses; the restore sets it from the saved firm's own
// record (lib/saves.dart) before it loads anything. Before any
// game stands — at the title screen, in the firms book — the
// standing reads as the historical set, the only set a firm
// could stand on before this build and the set the game's own
// front matter is composed from.

import 'package:flutter/services.dart' show AssetManifest, rootBundle;

/// One of the two data sets the game carries (Decision 136),
/// under the name it stands under (Decision 137).
enum GameDataSet {
  /// The historical set: the reconstructed record of the real
  /// century, landed year by year as verified packs.
  realWorld(
    'Real World Data',
    'real-world-data',
    'assets/packs/starter-1926-h1.json',
  ),

  /// The mock set: the invented century the dataset line built
  /// for testing, standing in the game permanently as a playable
  /// set. Its packs land from the dataset line under its shipped
  /// file names, the way the historical packs land.
  inventedCentury(
    'Invented Century',
    'invented-century',
    'assets/packs/pack-trial-era1.json',
  );

  const GameDataSet(
    this.presentationName,
    this.storageName,
    this.foundingPackAsset,
  );

  /// The name the set stands under on every surface of the
  /// game (Decision 137, Gregory's exact words).
  final String presentationName;

  /// The name the set is recorded under in the saved state
  /// (lib/saves.dart): the stable key the record is read back
  /// by, standing beside the presentation name in the record
  /// itself, so the standing is named plainly to any reader and
  /// still reads if a presentation name ever changes.
  final String storageName;

  /// The asset the founding loads for this set: the pack the
  /// engine stands on from the founding morning. For the
  /// historical set, the bundled starter pack of 1926. For the
  /// invented set, its era-one pack under the dataset line's
  /// shipped name — the file the app bundles when the pack
  /// lands, as the historical packs were bundled when they
  /// landed.
  final String foundingPackAsset;

  /// The one plain sentence the founding page carries for this
  /// set, saying what the set is (Decision 136): the choice is
  /// presented in the game's voice, each set in its own words.
  String get foundingSentence {
    switch (this) {
      case GameDataSet.realWorld:
        return 'The historical record, reconstructed — the real '
            'companies of the century, at the prices the record '
            'carries, in the years the record gives them.';
      case GameDataSet.inventedCentury:
        return 'A century invented for the game — companies that '
            'never stood on any exchange, with prices, fortunes, '
            'and stories of their own, in the manner of the record.';
    }
  }

  /// The set a storage name names, or null where the name names
  /// no set the game carries.
  static GameDataSet? fromStorageName(String? name) {
    for (final GameDataSet set in GameDataSet.values) {
      if (set.storageName == name) {
        return set;
      }
    }
    return null;
  }
}

/// The set a pack identity belongs to, read from the identity
/// itself: the invented set's packs carry the dataset line's
/// trial identity (pack-trial-era1 and its fellows), and every
/// other pack the game has ever stood on is the historical
/// set's. The restore reads a saved firm's set from its own
/// record first (lib/saves.dart); this reading is the fallback
/// for a firm whose save predates the record — every such firm
/// was founded on the historical set, the only set a firm could
/// stand on before this build — and for a record that cannot be
/// read, so the firm is never refused for its record's sake.
GameDataSet dataSetForPackID(String packID) {
  return packID.startsWith('pack-trial-')
      ? GameDataSet.inventedCentury
      : GameDataSet.realWorld;
}

/// The set the standing game stands on, for the length of the
/// run: set by the founding as the player chooses, and by the
/// restore from the saved firm's record before anything loads.
/// Before any game stands it reads as the historical set.
GameDataSet _standingDataSet = GameDataSet.realWorld;

/// The data set the standing game stands on (Decision 136).
GameDataSet get standingDataSet => _standingDataSet;

/// Stands the run on [set]: called by the founding flow as the
/// player chooses, and by the restore before it loads the saved
/// firm's pack, so every reading that follows is a reading of
/// the one set and no game ever mixes sets.
void standOnDataSet(GameDataSet set) {
  _standingDataSet = set;
}

final Map<GameDataSet, bool> _foundingPackLanded = <GameDataSet, bool>{};

/// Whether this set's founding pack stands bundled with the
/// game — landed, in the word the founding page states it by.
/// Read from the app's own asset manifest, the one true list of
/// what the bundle carries, and kept per set for the length of
/// the run: a pack lands between builds, never inside one. A
/// set whose pack has not landed still stands to be chosen
/// (Decision 136); the founding states the standing plainly and
/// no firm opens on data that has not arrived.
Future<bool> dataSetFoundingPackStandsLanded(GameDataSet set) async {
  final bool? known = _foundingPackLanded[set];
  if (known != null) {
    return known;
  }
  final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
    rootBundle,
  );
  final bool landed = manifest.listAssets().contains(set.foundingPackAsset);
  _foundingPackLanded[set] = landed;
  return landed;
}
