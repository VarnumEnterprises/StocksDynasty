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
// Gregory's ruling (Dec 24, 2026): for now the game runs on
// the fictional set alone. At the founding's selection the
// Invented Century stands as the selectable set, and Real
// World Data stands presented as a coming soon feature —
// named, visible, and not selectable. The gate stands at the
// selection alone: both sets' packs, the era chains, and the
// save and restore standings stand exactly as built, and a
// firm founded on either set plays and restores as it did.
// The addition of the real world data stands as a future
// roadmap item, ahead of the first public release.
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
    false,
  ),

  /// The mock set: the invented century the dataset line built
  /// for testing, standing in the game permanently as a playable
  /// set. Its packs land from the dataset line under its shipped
  /// file names, the way the historical packs land.
  inventedCentury(
    'Invented Century',
    'invented-century',
    'assets/packs/pack-trial-era1.json',
    true,
  );

  const GameDataSet(
    this.presentationName,
    this.storageName,
    this.foundingPackAsset,
    this.standsToBeChosen,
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

  /// Whether the set stands to be chosen at a founding
  /// (Gregory's ruling, Dec 24, 2026): for now the game runs
  /// on the Invented Century alone, so that set stands to be
  /// chosen and the Real World set does not — its card on the
  /// founding page presents it as a coming soon feature,
  /// named and visible, and refuses its taking. The standing
  /// gates the selection alone: the set's packs, its era
  /// chain, and every save founded on it stand exactly as
  /// built, and a firm standing on the set plays and restores
  /// untouched.
  final bool standsToBeChosen;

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

// ---------------------------------------------------------------------------
// The era chain (the playthrough fix build, under the 0.17.x
// line): a game stands on its set's founding pack at the
// founding, and at each era changeover the game re-seats on
// the incoming era's pack of the same set, so every era is
// played on its own era's record — the prices that move,
// the names that enter, the actions and delistings that
// land. The chain is era-keyed: the pack for an era is the
// set's pack of that era, under the dataset line's shipped
// file names and pack identities, stated here the way the
// founding pack's name is stated on the set itself. A pack
// that has not landed does not break the chain: the firm
// carries on on the pack it stands on (the founding's own
// not-landed discipline), and the chain takes the era's
// pack up when it lands.
// ---------------------------------------------------------------------------

/// The asset of [set]'s pack for the era of [eraIndex] (1 to
/// 9): the record the game stands on for that era once it has
/// landed. For the Invented Century, the trial pack of the
/// era. For the Real World, the assembled era pack — its Era
/// 1 pack is the dataset line's assembled whole-era pack,
/// which stands beside the founding slice (the founding
/// pack, December 1925 to July 1926) the game founds on.
String eraPackAsset(GameDataSet set, int eraIndex) {
  switch (set) {
    case GameDataSet.inventedCentury:
      return 'assets/packs/pack-trial-era$eraIndex.json';
    case GameDataSet.realWorld:
      return 'assets/packs/starter-era$eraIndex.json';
  }
}

/// The pack identity [set]'s era pack for [eraIndex]
/// carries, as the dataset line ships it: the name a save's
/// pack sequence records for the era, and the name the
/// restore checks a loaded era pack against.
String eraPackID(GameDataSet set, int eraIndex) {
  switch (set) {
    case GameDataSet.inventedCentury:
      return 'pack-trial-era$eraIndex';
    case GameDataSet.realWorld:
      return 'starter-era$eraIndex';
  }
}

/// The pack identity of [set]'s founding pack, as shipped:
/// the name every save of the set opens its pack sequence
/// with (a restarted book opens its sequence on the pack it
/// stands on, which the bankruptcy build states at its own
/// seating).
String foundingPackID(GameDataSet set) {
  switch (set) {
    case GameDataSet.inventedCentury:
      return 'pack-trial-era1';
    case GameDataSet.realWorld:
      return 'starter-1926-h1';
  }
}

/// The era index (1 to 9) whose pack of [set] carries
/// [packID], or null where the identity is not one of the
/// set's era packs. The founding pack of the Invented
/// Century is its Era 1 pack and reads 1; the Real World
/// founding slice is no era's pack and reads null.
int? eraIndexOfPackID(GameDataSet set, String packID) {
  for (int eraIndex = 1; eraIndex <= 9; eraIndex++) {
    if (eraPackID(set, eraIndex) == packID) {
      return eraIndex;
    }
  }
  return null;
}

/// Whether [packID] names a pack of [set]'s chain: its
/// founding pack, or one of its nine era packs. The restore
/// reads a saved firm's pack sequence against this — a
/// sequence naming another set's pack, or no pack the game
/// carries, does not stand.
bool packBelongsToSet(GameDataSet set, String packID) {
  return packID == foundingPackID(set) ||
      eraIndexOfPackID(set, packID) != null;
}

/// [packID]'s place in [set]'s chain, or null where the
/// pack is not the set's: an era pack stands at its era
/// index, and the founding pack stands at its own era, 1 —
/// for the Invented Century the founding pack is its Era 1
/// pack outright, and for the Real World the founding slice
/// IS Era 1's pack for a firm founded on it. The assembled
/// Real World Era 1 pack does not succeed the slice inside
/// the era: the two disagree on the founding window's own
/// board — the slice lists the founding companies from
/// January 2, 1926, where the assembled pack lists them on
/// their real dates (United States Steel on January 3,
/// 1928) — so re-seating a founded firm onto it mid-era
/// would strike names off the board the firm was founded
/// trading. The succession waits on the data reconciling,
/// or on the Era 2 pack landing, whose changeover carries
/// the firm up the chain from either Era 1 pack alike.
/// The chain only ever moves forward: a reseat — at a
/// changeover or at a restore — takes the pack of the era
/// the firm stands in only where that pack stands further
/// along the chain than the pack the firm stands on, so a
/// firm is never carried backward onto an earlier era's
/// record.
int? packChainPosition(GameDataSet set, String packID) {
  final int? eraIndex = eraIndexOfPackID(set, packID);
  if (eraIndex != null) {
    return eraIndex;
  }
  if (packID == foundingPackID(set)) {
    return 1;
  }
  return null;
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

final Map<String, bool> _eraPackLanded = <String, bool>{};

/// Whether [set]'s pack for the era of [eraIndex] stands
/// bundled with the game — landed, in the founding page's
/// word. Read from the app's own asset manifest, as the
/// founding pack's standing is read, and kept per set and
/// era for the length of the run. Where the era's pack has
/// not landed, the changeover carries the firm on on the
/// pack it stands on, and the restore states the same
/// standing by leaving the firm on its recorded pack.
Future<bool> eraPackStandsLanded(GameDataSet set, int eraIndex) async {
  final String key = '${set.storageName}:$eraIndex';
  final bool? known = _eraPackLanded[key];
  if (known != null) {
    return known;
  }
  final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
    rootBundle,
  );
  final bool landed = manifest
      .listAssets()
      .contains(eraPackAsset(set, eraIndex));
  _eraPackLanded[key] = landed;
  return landed;
}
