// Stocks Dynasty — the founding flow behind the Title Screen's
// New Firm door, and the first office it opens onto.
//
// The flow follows Decision 45: the head broker is created BEFORE the
// firm is named, because the founding firm name suggestions derive
// from the first head broker's last name.
//
// Step 1 is character creation, per approved Mockup 4 (v8 form): the
// tabbed page (Head Broker / Assistant) with the portrait presets, the
// hairstyle, age, and outfit options, Randomize Look, the name field
// with Randomize Name, and the portrait panel whose single heading is
// the role (Decision 36). No option is gender specific and nothing is
// era-locked or gender-locked (Decision 35): every hairstyle and every
// outfit stands open to every character. Gender and ethnic background
// ride with the portrait presets, because the approved page carries
// no separate control for them; the engine model stores both on the
// customization, and the curated lists live here, in the interface
// layer, as the engine's character model prescribes.
//
// The portrait is drawn by a CustomPainter parameterized by the
// chosen look, in the mature character manner of Mockup 21
// (Gregory's character ruling, Dec 8, 2026): adult construction
// and features, the painted shading of the game's illustration,
// and age derived onto the same face as the years pass
// (Decision 38).
//
// Step 2 is firm naming, per approved Mockup 10 (v2 form): the head
// broker card, the firm name field with its suggestions and Randomize
// Name, the three difficulty cards under "Choose How You Start" with
// starting capital read from the engine's Difficulty, and the Open
// the Office action. At the head of the naming page stands the
// century choice (Decisions 136 and 137): the game carries two data
// sets — Real World Data and Invented Century, in Gregory's exact
// names — and the player chooses the set the firm will stand in
// before the firm is founded, nothing preselected. The choice rides
// the founding state into the gate, and the session records it
// beside the firm's save (lib/data_set.dart, lib/saves.dart).
//
// Step 3 opens the office: a GameEngine created through the engine's
// own API at January 1926 and stepped by the founding onto January 2,
// the first day the pack's companies are tradable, and the office
// page, which carries the
// doors to the Trading Floor and Your Portfolio (lib/trading.dart).
// Two engine
// facts shape this pass, stated plainly:
//   * GameEngine requires a MarketDataPack. The app now bundles the
//     assembled starter pack (assets/packs/starter-1926-h1.json: the
//     starter thirty with the transcribed prices for December 1925
//     to July 1926, built by data-proof/starter-slice/assemble_pack.py).
//     The load starts when the founding flow opens, runs through the
//     data package's PackLoader, and the founding call hands the
//     loaded pack to the engine — the swap the earlier placeholder
//     pack was shaped for. If the load ever fails, the firm does not
//     open and the failure is stated on the page; the engine never
//     stands on invented data.
//   * GameConfig carries a rival count. The founding mockups carry
//     no rival control; the rivals build (Decisions 23 and 88)
//     presents the choice on the naming page in the house dress —
//     none to ten houses — and the count the player picks rides
//     the config into the save and deals the street.
//
// State lives in memory for the length of the flow: going Back keeps
// every entry. Persistence stands in lib/saves.dart: the office
// opens under a FirmSession, whose founding write puts the firm in
// the book from its first morning, and whose cadence (Decision 80)
// keeps it there. Randomize
// presses draw from the engine's DeterministicRandom, seeded per
// press from platform entropy, as the build brief allows; the game
// seed is drawn the same way at founding.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart'
    show KeyDownEvent, KeyEvent, LogicalKeyboardKey, rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_data/stocks_dynasty_data.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'bankruptcy.dart';
import 'bankruptcy_state.dart';
import 'brand.dart';
import 'client_state.dart';
import 'client_trading.dart';
import 'circle.dart';
import 'circle_state.dart';
import 'clients.dart';
import 'company.dart';
import 'conversation.dart';
import 'data_set.dart';
import 'encyclopedia.dart';
import 'era.dart';
import 'era_state.dart';
import 'house.dart';
import 'house_state.dart';
import 'news.dart';
import 'offering_state.dart';
import 'offerings.dart';
import 'posture.dart';
import 'rivals.dart';
import 'rivals_state.dart';
import 'saves.dart';
import 'settings.dart';
import 'staffing.dart';
import 'technology.dart';
import 'trading.dart';
import 'tray.dart';
import 'tray_state.dart';
import 'tutorial.dart';
import 'variation.dart';
import 'venture_ledger.dart';
import 'venture_state.dart';
import 'ventures.dart';

/// Era accents for 1926–29, from the adopted per-era palettes
/// (Marketing brief v11): the deep green and the rust red that stand
/// beside the constant navy and brass.
const Color kEraGreen = Color(0xFF256D5A);
const Color kEraRust = Color(0xFFC4502F);

/// The deep rust of the same palette — the rust that carries
/// words and figures (Decision 106, the 0.4.x accessibility
/// build). The bright rust above measures 3.84:1 under cream
/// text and against the cream page, below the contrast floor
/// wherever it carries a word or a figure; this deep rust —
/// already the palette's own red hair color, below — measures
/// 5.60:1 under cream and 6.20:1 on slip paper. The bright rust
/// keeps the fills, borders, and painting that carry no words.
const Color kEraDeepRust = Color(0xFF9E3B25);

/// The deep brass of the room palette (below, among the wood
/// tones): the brass that fills a state mark — the trust meter's
/// filled segments (Decision 106), where the bright brass
/// measures under the floor against the unfilled segments
/// beside it. The bright brass keeps its frames and rules.
const Color kBrassDeep = Color(0xFFA87F22);

/// The portrait panel backdrop green of Mockup 4's drawing.
const Color kPortraitGreen = Color(0xFF33523F);

// ---------------------------------------------------------------------------
// The one house focus style (Decision 106, the 0.4.x accessibility
// build): a focused control trades its resting frame for the era
// green at 2.5px — the founding fields' own focused border,
// generalized to every plaque and button of the house family, so
// a keyboard player meets the same mark on every control. The
// office room's doors stand apart by their own equivalence: a
// 3px brass outline at near-full strength with the label plate
// appearing, on focus exactly as on hover — against the painted
// room the brass is the mark that reads, and the plate is the
// second carrier.
// ---------------------------------------------------------------------------

/// The frame a plaque carries in a given state: [resting] at
/// rest, the house focus frame while the control holds the
/// keyboard focus.
BorderSide houseFocusSide(Set<WidgetState> states, BorderSide resting) {
  if (states.contains(WidgetState.focused)) {
    return const BorderSide(color: kEraGreen, width: 2.5);
  }
  return resting;
}

/// An [ElevatedButton] style in the house plaque form — flat,
/// the rounded frame of the plaques — carrying the one house
/// focus style: [restingSide] at rest, the era green at 2.5px
/// under keyboard focus.
ButtonStyle housePlaqueStyle({
  required Color backgroundColor,
  required Color foregroundColor,
  required BorderSide restingSide,
  Color? disabledBackgroundColor,
  Color? disabledForegroundColor,
  EdgeInsetsGeometry? padding,
  TextStyle? textStyle,
  double borderRadius = 6,
  AlignmentGeometry? alignment,
  Size? minimumSize,
  MaterialTapTargetSize? tapTargetSize,
}) {
  return ElevatedButton.styleFrom(
    backgroundColor: backgroundColor,
    foregroundColor: foregroundColor,
    disabledBackgroundColor: disabledBackgroundColor,
    disabledForegroundColor: disabledForegroundColor,
    elevation: 0,
    padding: padding,
    textStyle: textStyle,
    alignment: alignment,
    minimumSize: minimumSize,
    tapTargetSize: tapTargetSize,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
    ),
  ).copyWith(
    side: WidgetStateProperty.resolveWith<BorderSide?>(
      (Set<WidgetState> states) => houseFocusSide(states, restingSide),
    ),
  );
}

// ---------------------------------------------------------------------------
// Curated option lists. The interface layer owns these lists; the
// engine stores the chosen strings on CharacterCustomization.
// ---------------------------------------------------------------------------

/// The portrait presets of Mockup 4's Portraits row, with the East
/// Asian face the drawing itself features as its hero portrait added
/// as a sixth. A preset is a whole starting look: it carries the
/// ethnic background and gender the engine model stores, the drawing
/// facts the portrait painter reads (skin tone, face shape, glasses,
/// mustache — the facts that ride the preset the way glasses always
/// have, never a player control of their own), and default hair and
/// outfit choices. Choosing one applies the bundle; every part of it
/// can then be changed on its own, and no part is locked to any
/// gender. The row's faces are kept distinct from one another, per
/// Mockup 21's production note: no two presets share the same bundle
/// of drawing facts.
class PortraitPreset {
  const PortraitPreset({
    required this.description,
    required this.ethnicBackground,
    required this.gender,
    required this.skinTone,
    required this.faceShape,
    required this.defaultHairColor,
    required this.defaultHairStyle,
    required this.defaultOutfit,
    required this.glasses,
    required this.mustache,
  });

  /// The screen reader description of the preset face.
  final String description;
  final String ethnicBackground;
  final GenderOption gender;
  final Color skinTone;

  /// The face construction the painter builds on: 'Oval', 'Square',
  /// or 'Long' — the jaw and chin terms of the restyled painter.
  final String faceShape;
  final String defaultHairColor;
  final String defaultHairStyle;
  final String defaultOutfit;
  final bool glasses;

  /// A mustache, carried as a drawing fact of the preset, exactly
  /// as glasses are: Mockup 21's approved sample carries the
  /// mustache on its head broker panel and on its senior picker
  /// portrait, and the production row keeps those faces.
  final bool mustache;
}

const List<PortraitPreset> kPortraitPresets = <PortraitPreset>[
  PortraitPreset(
    description: 'Portrait: African American woman with curly hair',
    ethnicBackground: 'African American',
    gender: GenderOption.woman,
    skinTone: Color(0xFF7A4A21),
    faceShape: 'Oval',
    defaultHairColor: 'Black',
    defaultHairStyle: 'Curly',
    defaultOutfit: 'Flapper Dress',
    glasses: false,
    mustache: false,
  ),
  PortraitPreset(
    description: 'Portrait: European American woman with a bob',
    ethnicBackground: 'European American',
    gender: GenderOption.woman,
    skinTone: Color(0xFFF0C8A0),
    faceShape: 'Long',
    defaultHairColor: 'Brown',
    defaultHairStyle: 'Bob / Cloche',
    defaultOutfit: 'Flapper Dress',
    glasses: false,
    mustache: false,
  ),
  PortraitPreset(
    description: 'Portrait: European American man with glasses',
    ethnicBackground: 'European American',
    gender: GenderOption.man,
    skinTone: Color(0xFFF5CFA8),
    faceShape: 'Square',
    defaultHairColor: 'Brown',
    defaultHairStyle: 'Slicked Back',
    defaultOutfit: 'Pinstripe Suit',
    glasses: true,
    mustache: true,
  ),
  PortraitPreset(
    description: 'Portrait: Latino American man with a side part',
    ethnicBackground: 'Latino American',
    gender: GenderOption.man,
    skinTone: Color(0xFFC68863),
    faceShape: 'Oval',
    defaultHairColor: 'Black',
    defaultHairStyle: 'Side Part',
    defaultOutfit: 'Three-Piece Vest',
    glasses: false,
    mustache: false,
  ),
  PortraitPreset(
    description: 'Portrait: African American man with glasses',
    ethnicBackground: 'African American',
    gender: GenderOption.man,
    skinTone: Color(0xFF8D5524),
    faceShape: 'Square',
    defaultHairColor: 'Black',
    defaultHairStyle: 'Slicked Back',
    defaultOutfit: 'Three-Piece Vest',
    glasses: true,
    mustache: true,
  ),
  PortraitPreset(
    description: 'Portrait: East Asian American man with a side part',
    ethnicBackground: 'East Asian American',
    gender: GenderOption.man,
    skinTone: Color(0xFFF2C79B),
    faceShape: 'Long',
    defaultHairColor: 'Black',
    defaultHairStyle: 'Side Part',
    defaultOutfit: 'Pinstripe Suit',
    glasses: false,
    mustache: false,
  ),
];

/// How far age has written itself on a face of [ageYears]: 0 at
/// twenty-eight and under, rising evenly to 1 at sixty-eight and
/// beyond. The portrait painter derives every mark of age from
/// this one factor — the graying of the hair, the lines at the
/// eyes and across the forehead, the hairline's recession — so a
/// character's face at any age is the same construction with the
/// same identity facts, aged by exactly this measure (Decision
/// 38: the portrait visibly ages as the years pass; the same
/// person, older). Nothing else in the game reads this factor:
/// age has no gameplay effect (Decision 40).
double portraitAgeFactor(int ageYears) {
  if (ageYears <= 28) {
    return 0;
  }
  if (ageYears >= 68) {
    return 1;
  }
  return (ageYears - 28) / 40;
}

/// The hair color the painter lays down for a stored hair color
/// at [ageYears]: the chosen color itself while the age factor
/// stands at 0, blended toward gray as the factor rises — a face
/// founded young grays into its older self rather than changing
/// heads. A color already gray lightens toward silver on the
/// same measure.
Color portraitHairColorFor(Color chosen, int ageYears) {
  final double t = portraitAgeFactor(ageYears);
  if (t == 0) {
    return chosen;
  }
  final Color gray = chosen == hairColorValue('Gray')
      ? const Color(0xFFC9C4BC)
      : hairColorValue('Gray');
  return Color.lerp(chosen, gray, t * 0.85)!;
}

/// The portrait preset a seated look stands on: the engine
/// stores the look itself (background, gender, hair, outfit)
/// but not the preset's drawing facts (skin tone, glasses),
/// which the creation flow took from the preset the look began
/// from. The pair of background and gender names exactly one
/// preset in the row above, so a seated character's portrait —
/// the assistant standing in the office's room (Mockup 20) is
/// the first reader — is drawn from the same bundle the player
/// chose at creation, with the look's own hair and outfit laid
/// over it. A look whose pair named no preset (a record from
/// another row) takes the first preset of its background, and
/// the row's first preset beyond that: the drawing always
/// stands on a bundle of the row, never on an invented tone.
PortraitPreset portraitPresetFor(CharacterCustomization look) {
  for (final PortraitPreset preset in kPortraitPresets) {
    if (preset.ethnicBackground == look.ethnicBackground &&
        preset.gender == look.gender) {
      return preset;
    }
  }
  for (final PortraitPreset preset in kPortraitPresets) {
    if (preset.ethnicBackground == look.ethnicBackground) {
      return preset;
    }
  }
  return kPortraitPresets.first;
}

/// The hairstyles of Mockup 4's Hairstyle row.
const List<String> kHairStyles = <String>[
  'Slicked Back',
  'Bob / Cloche',
  'Curly',
  'Side Part',
];

/// Hair colors. The approved page carries no hair color control of
/// its own: the color follows the portrait preset and Randomize Look.
const List<String> kHairColors = <String>[
  'Black',
  'Brown',
  'Blond',
  'Red',
  'Gray',
];

/// The age choices of Mockup 4's Age row: the drawn label and the
/// years it sets on the engine model.
const List<({String label, int years})> kAgeOptions =
    <({String label, int years})>[
      (label: 'Young 22', years: 22),
      (label: 'Adult 34', years: 34),
      (label: 'Middle 50', years: 50),
      (label: 'Senior 62', years: 62),
    ];

/// The outfits of Mockup 4's Outfit row, open to every character
/// (Decision 35).
const List<String> kOutfits = <String>[
  'Pinstripe Suit',
  'Three-Piece Vest',
  'Flapper Dress',
  'Fedora and Coat',
];

/// Name pools for Randomize Name: era-plausible American names, drawn
/// from one pool for every character.
const List<String> kFirstNames = <String>[
  'Arthur',
  'Elias',
  'Henry',
  'Walter',
  'George',
  'Charles',
  'James',
  'Thomas',
  'Samuel',
  'David',
  'Marco',
  'Kenji',
  'Anna',
  'Clara',
  'Margaret',
  'Josephine',
  'Rosa',
  'Helen',
  'Dorothy',
  'Ruth',
  'Lillian',
  'Frances',
  'Alice',
  'Grace',
  'Florence',
  'Beatrice',
  'Sadie',
  'Mei',
  'Yuki',
  'Priya',
];

const List<String> kLastNames = <String>[
  'Whitman',
  'Chen',
  'Novak',
  'Harlow',
  'Delacroix',
  'Okafor',
  'Rossi',
  'Goldstein',
  'Murphy',
  'Kowalski',
  'Nakamura',
  'Garcia',
  'Johnson',
  'Williams',
  'Kim',
  'Patel',
  'Alvarez',
  'Doyle',
  'Fischer',
  'Osei',
];

/// The drawing color for a stored hair color name.
Color hairColorValue(String name) {
  switch (name) {
    case 'Brown':
      return const Color(0xFF5A3A22);
    case 'Blond':
      return const Color(0xFFD9A441);
    case 'Red':
      return kEraDeepRust;
    case 'Gray':
      return const Color(0xFF9A938A);
    case 'Black':
    default:
      return const Color(0xFF1E1A17);
  }
}

// ---------------------------------------------------------------------------
// Founding state.
// ---------------------------------------------------------------------------

/// One character being created: the engine customization, the name
/// field's controller, and the chosen portrait preset.
class CharacterDraft {
  CharacterDraft({
    required int presetIndex,
    required String name,
    required int ageYears,
  }) : presetIndex = presetIndex {
    final PortraitPreset preset = kPortraitPresets[presetIndex];
    customization = CharacterCustomization(
      displayName: name,
      gender: preset.gender,
      ethnicBackground: preset.ethnicBackground,
      hairStyle: preset.defaultHairStyle,
      hairColor: preset.defaultHairColor,
      ageYears: ageYears,
      outfit: preset.defaultOutfit,
    );
    nameController = TextEditingController(text: name);
  }

  late final CharacterCustomization customization;
  late final TextEditingController nameController;
  int presetIndex;

  PortraitPreset get preset => kPortraitPresets[presetIndex];

  /// Applies a portrait preset as a bundle: background, gender, hair
  /// color, hairstyle, and outfit take the preset's defaults. Age and
  /// name are the player's own and stay where they stand.
  void applyPreset(int index) {
    presetIndex = index;
    final PortraitPreset chosen = preset;
    customization.gender = chosen.gender;
    customization.ethnicBackground = chosen.ethnicBackground;
    customization.hairStyle = chosen.defaultHairStyle;
    customization.hairColor = chosen.defaultHairColor;
    customization.outfit = chosen.defaultOutfit;
  }

  /// Takes the name field's current text as the character's name.
  void syncName() {
    final String typed = nameController.text.trim();
    if (typed.isNotEmpty) {
      customization.displayName = typed;
    }
  }

  void dispose() {
    nameController.dispose();
  }
}

/// The family descendant offered first to a retiring head
/// broker's player (Decision 48 and Mockup 4's successor mode):
/// generated on the character machinery as it stands — the
/// retiring broker's family, the family surname as the name's
/// second half, a younger face. Family resemblance is carried
/// in the stored look: the same ethnic background, the same
/// hairstyle, and the retiring broker's hair color where it is
/// not the gray of age (a young descendant's hair stands in the
/// family color, the matched portrait's default). The age
/// opens at the Young option. The descendant is a suggestion,
/// never an obligation: the design page's full machinery
/// stands behind it, and Randomize stands beside it.
({CharacterCustomization customization, int presetIndex}) descendantOfferFor(
  OfficeCharacter retiring, {
  required int seed,
}) {
  final DeterministicRandom rng = DeterministicRandom(seed: seed);
  final CharacterCustomization old = retiring.customization;
  int presetIndex = 0;
  for (int i = 0; i < kPortraitPresets.length; i++) {
    final PortraitPreset preset = kPortraitPresets[i];
    if (preset.ethnicBackground == old.ethnicBackground &&
        preset.gender == old.gender) {
      presetIndex = i;
      break;
    }
    if (preset.ethnicBackground == old.ethnicBackground) {
      presetIndex = i;
    }
  }
  final PortraitPreset preset = kPortraitPresets[presetIndex];
  String surname = surnameOf(old.displayName);
  if (surname.isEmpty) {
    surname = rng.pick(kLastNames);
  }
  final CharacterCustomization customization = CharacterCustomization(
    displayName: '${rng.pick(kFirstNames)} $surname',
    gender: preset.gender,
    ethnicBackground: old.ethnicBackground,
    hairStyle: old.hairStyle,
    hairColor: old.hairColor == 'Gray'
        ? preset.defaultHairColor
        : old.hairColor,
    ageYears: 22,
    outfit: rng.pick(kOutfits),
  );
  return (customization: customization, presetIndex: presetIndex);
}

/// The bundled starter pack's asset path, as declared in the app
/// pubspec. The pack is assembled from the verified transcription
/// fragments by data-proof/starter-slice/assemble_pack.py. It is
/// the historical set's founding pack (Decision 136): the same
/// path stands on the set itself (lib/data_set.dart), and this
/// constant keeps the name the starter slice's own record uses.
const String kStarterPackAsset = 'assets/packs/starter-1926-h1.json';

final Map<GameDataSet, MarketDataPack> _foundingPacks =
    <GameDataSet, MarketDataPack>{};
final Map<GameDataSet, Future<MarketDataPack>> _foundingPackLoads =
    <GameDataSet, Future<MarketDataPack>>{};

/// The one load of a data set's founding pack, shared by every
/// founding and every restore that stands on the set (Decision
/// 136). The load runs through the data package's PackLoader —
/// the same structural validation the harness line relies on —
/// and the parsed pack is kept per set for the length of the
/// run, so a game in progress reads only its own set's record
/// and no two sets ever mix. A failed load is never replaced by
/// invented data: the future fails, the caller says so, and the
/// firm does not open.
Future<MarketDataPack> loadFoundingPack(GameDataSet set) {
  final MarketDataPack? ready = _foundingPacks[set];
  if (ready != null) {
    return Future<MarketDataPack>.value(ready);
  }
  return _foundingPackLoads[set] ??= rootBundle
      .loadString(set.foundingPackAsset)
      .then((String text) async {
        final MarketDataPack pack = const PackLoader().loadFromJsonString(text);
        _foundingPacks[set] = pack;
        // The encyclopedia standings ride the founding load
        // (Decisions 242 and 247): the book's content pack
        // stands, the pack's own entries stand over it by term,
        // and the player's foresight choice stands read, so
        // every surface the office opens reads the one book.
        // They ride as passengers, never in series: the
        // founding never waits on the book, and the surfaces
        // that need the book await it at their own opening, as
        // the office's contents door does.
        unawaited(
          ensureEncyclopediaBookLoaded().then((_) {
            applyPackEntriesToStandingBook(pack.encyclopediaEntries);
          }),
        );
        unawaited(loadStandingEncyclopediaForesightMode());
        return pack;
      });
}

final Map<String, MarketDataPack> _eraPacks = <String, MarketDataPack>{};
final Map<String, Future<MarketDataPack>> _eraPackLoads =
    <String, Future<MarketDataPack>>{};

/// The one load of a data set's pack for one era, shared by
/// every changeover and every restore that stands on it (the
/// playthrough fix build). The load runs through the data
/// package's PackLoader, as the founding pack's load does,
/// and the parsed pack is kept per set and era for the
/// length of the run. The encyclopedia standings ride the
/// load as they ride the founding load: a pack's own entries
/// stand over the book by term. A failed load is never
/// replaced by invented data: the future fails, and the
/// caller — the changeover or the restore — answers by its
/// own discipline.
Future<MarketDataPack> loadEraPack(GameDataSet set, int eraIndex) {
  final String key = '${set.storageName}:$eraIndex';
  final MarketDataPack? ready = _eraPacks[key];
  if (ready != null) {
    return Future<MarketDataPack>.value(ready);
  }
  return _eraPackLoads[key] ??= rootBundle
      .loadString(eraPackAsset(set, eraIndex))
      .then((String text) async {
        final MarketDataPack pack = const PackLoader().loadFromJsonString(
          text,
        );
        _eraPacks[key] = pack;
        unawaited(
          ensureEncyclopediaBookLoaded().then((_) {
            applyPackEntriesToStandingBook(pack.encyclopediaEntries);
          }),
        );
        return pack;
      });
}

/// The historical set's founding pack, under the name the game
/// has always loaded it by: the bundled starter pack, shared by
/// the founding flow's warm-up, the credits composition, and the
/// firms book. It reads exactly as loadFoundingPack reads for
/// the historical set, and stands on the same cache.
Future<MarketDataPack> loadStarterPack() {
  return loadFoundingPack(GameDataSet.realWorld);
}

/// "28 companies, December 1925 – July 1926" for a loaded pack: the
/// count of companies carrying at least one price, and the span
/// their points cover, read from the pack itself. The office page
/// carries this line so the real data's presence is provable at a
/// glance, never asserted by hardcoded text.
String marketDataSummary(MarketDataPack pack) {
  int priced = 0;
  GameDate? first;
  GameDate? last;
  for (final PriceSeries series in pack.series) {
    if (series.points.isEmpty) {
      continue;
    }
    priced += 1;
    for (final PricePoint point in series.points) {
      if (first == null || point.date < first) {
        first = point.date;
      }
      if (last == null || point.date > last) {
        last = point.date;
      }
    }
  }
  if (priced == 0 || first == null || last == null) {
    return 'No priced companies in this pack';
  }
  return '$priced companies, ${formatMonthYear(first)} – '
      '${formatMonthYear(last)}';
}

/// Everything the founding flow holds, in memory, across its pages:
/// the two character drafts, the firm name field, the difficulty,
/// and the century choice. The defaults mirror Mockup 4's own drawn
/// selections — Elias Chen, Adult 34, the Flapper Dress check mark —
/// so the page opens as the approved drawing shows it.
class FoundingState {
  FoundingState()
    : brokerDraft = CharacterDraft(
        presetIndex: 5,
        name: 'Elias Chen',
        ageYears: 34,
      ),
      assistantDraft = CharacterDraft(
        presetIndex: 1,
        name: 'Clara Doyle',
        ageYears: 22,
      ) {
    // Mockup 4's drawing checks the Flapper Dress for its hero
    // portrait; the founding head broker opens in that selection.
    brokerDraft.customization.outfit = 'Flapper Dress';
    firmNameController = TextEditingController(
      text: firmSuggestionsFor(surnameOf(brokerDraft.customization.displayName))
          .first,
    );
  }

  final CharacterDraft brokerDraft;
  final CharacterDraft assistantDraft;
  late final TextEditingController firmNameController;
  Difficulty difficulty = Difficulty.standard;

  /// How many rival houses stand against the firm (Decision
  /// 23): the player's own choice on the naming page, none to
  /// ten, standing at none until the player says otherwise.
  /// The count rides the engine's GameConfig into the save,
  /// and the street is dealt from it at the founding.
  int rivalCount = 0;

  /// The data set the firm will stand in (Decisions 136 and
  /// 137): the player's own choice at the head of the naming
  /// page, standing at nothing until the player chooses —
  /// nothing is preselected silently, and the office does not
  /// open until a century stands chosen. The gate founds the
  /// firm on the chosen set's pack, and the session records
  /// the set beside the firm's save.
  GameDataSet? dataSet;

  void dispose() {
    brokerDraft.dispose();
    assistantDraft.dispose();
    firmNameController.dispose();
  }
}

/// The surname a firm name follows: the last word of the broker's
/// name, letters only. A name with no letters at all falls back to a
/// neutral era house name for the suggestions; the player can always
/// type a name of their own instead.
String surnameOf(String displayName) {
  final List<String> tokens = displayName
      .trim()
      .split(RegExp(r'\s+'))
      .where((String token) => token.isNotEmpty)
      .toList();
  if (tokens.isEmpty) {
    return 'Liberty';
  }
  final String cleaned = tokens.last.replaceAll(
    RegExp(r'^[^A-Za-z]+|[^A-Za-z]+$'),
    '',
  );
  return cleaned.isEmpty ? 'Liberty' : cleaned;
}

/// The three founding suggestions of Mockup 10, derived from the head
/// broker's last name (Decision 45).
List<String> firmSuggestionsFor(String surname) {
  return <String>[
    '$surname & Co.',
    '$surname & Partners',
    '$surname Securities',
  ];
}

/// The wider form pool Randomize Name draws from on the firm page.
List<String> firmNameFormsFor(String surname) {
  return <String>[
    '$surname & Co.',
    '$surname & Partners',
    '$surname Securities',
    '$surname Capital',
    '$surname & Associates',
    'The $surname Company',
  ];
}

/// A fresh entropy draw for a per-press seed or the game seed. The
/// deterministic machinery itself is the engine's; only the seed
/// comes from the platform, at the moment of the press.
int entropySeed() {
  return math.Random().nextInt(1 << 30) ^ DateTime.now().microsecondsSinceEpoch;
}

/// Formats integer cents as a dollar figure, with thousands
/// separators and cents shown only when they are not zero.
String formatCents(int cents) {
  final bool negative = cents < 0;
  final int absolute = cents.abs();
  final int dollars = absolute ~/ 100;
  final int remainder = absolute % 100;
  final String grouped = groupThousands(dollars);
  final String body = remainder == 0
      ? '\$$grouped'
      : '\$$grouped.${remainder.toString().padLeft(2, '0')}';
  return negative ? '-$body' : body;
}

String groupThousands(int value) {
  final String digits = value.toString();
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

const List<String> kMonthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// "January 1926" for an engine date, in the house style of the
/// mockup header lines.
String formatMonthYear(GameDate date) {
  return '${kMonthNames[date.month - 1]} ${date.year}';
}

// ---------------------------------------------------------------------------
// Shared founding widgets, in the Title Screen's established plaque
// style: cream paper, brass frame, dark serif text. The chosen option
// fills deep green with a brass check dot, the selector treatment of
// approved Mockup 16 — selection carried by fill, border, and the dot
// together, never by color alone.
// ---------------------------------------------------------------------------

/// The gold check dot that marks a chosen option.
class _CheckDot extends StatelessWidget {
  const _CheckDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: const BoxDecoration(
        color: kBrassGold,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '✓',
          style: brandSerif(
            fontSize: 12,
            color: const Color(0xFF1E4D3F),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// A plain action plaque in the title button's style.
class _PlaqueButton extends StatelessWidget {
  const _PlaqueButton({
    required this.label,
    required this.onPressed,
    this.width,
  });

  final String label;

  /// The press, or null where the plaque stands disabled — the
  /// house's one disabled form (Decision 106): the button reads
  /// disabled to sight and to semantics alike, and no press
  /// lands. The founding page's Open the Office stands so until
  /// a century stands chosen (Decision 136).
  final VoidCallback? onPressed;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          height: 48,
          child: ElevatedButton(
            onPressed: onPressed,
            style: housePlaqueStyle(
              backgroundColor: kPaperCream,
              foregroundColor: kInkBrown,
              restingSide: const BorderSide(color: kBrassGold, width: 2),
              textStyle: brandSerif(fontSize: 17, letterSpacing: 0.8),
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

/// One selectable option plaque: a hairstyle, an age, an outfit, a
/// firm name suggestion. The chosen option fills deep green and
/// carries the brass check dot.
class _OptionPlaque extends StatelessWidget {
  const _OptionPlaque({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: ElevatedButton(
          onPressed: onPressed,
          style: housePlaqueStyle(
            backgroundColor: selected ? kEraGreen : kPaperCream,
            foregroundColor: selected ? kPaperCream : kInkBrown,
            restingSide: BorderSide(
              color: kBrassGold,
              width: selected ? 2.5 : 1.5,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            textStyle: brandSerif(fontSize: 16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (selected) const _CheckDot(),
              if (selected) const SizedBox(width: 8),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

/// A section heading in the mockup's manner: a letterspaced serif
/// label over a thin rule.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              text,
              style: brandSerif(
                fontSize: 15,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
                letterSpacing: 3,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(height: 1, color: kBrassGold.withValues(alpha: 0.7)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The portrait: the painted character manner of Mockup 21, drawn by
// the portrait painter below and parameterized by the draft's look —
// the face modeled in light, the hair laid in strands and sheen, the
// clothing shaded at its folds.
// ---------------------------------------------------------------------------

/// The framed portrait panel of Mockup 4: the portrait itself and,
/// beneath it, the single heading that is the role and nothing else
/// (Decision 36).
class _PortraitPanel extends StatelessWidget {
  const _PortraitPanel({
    required this.draft,
    required this.roleName,
    this.ageYears,
  });

  final CharacterDraft draft;
  final String roleName;

  /// The age the panel draws, where the surface reads it off the
  /// calendar rather than the draft: the changeover's continuing
  /// broker is drawn at the age the new era opens on (Decision
  /// 38), though his stored age stands as founded. Null draws the
  /// draft's own age.
  final int? ageYears;

  @override
  Widget build(BuildContext context) {
    final CharacterCustomization look = draft.customization;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          image: true,
          label: 'Portrait of the $roleName',
          child: ExcludeSemantics(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: kBrassGold, width: 3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: CustomPaint(
                  size: const Size(320, 380),
                  painter: _PortraitPainter(
                    skinTone: draft.preset.skinTone,
                    hairColor: hairColorValue(look.hairColor),
                    hairStyle: look.hairStyle,
                    outfit: look.outfit,
                    glasses: draft.preset.glasses,
                    faceShape: draft.preset.faceShape,
                    mustache: draft.preset.mustache,
                    ageYears: ageYears ?? look.ageYears,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
          decoration: BoxDecoration(
            color: kPaperCream,
            border: Border.all(color: kBrassGold, width: 1.5),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Semantics(
            header: true,
            child: Text(
              roleName,
              style: brandSerif(
                fontSize: 17,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
                letterSpacing: 3,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One portrait preset swatch in the Portraits row: the preset's own
/// starting look, drawn small by the same painter.
class _PortraitSwatch extends StatelessWidget {
  const _PortraitSwatch({
    required this.preset,
    required this.selected,
    required this.onPressed,
    required this.ageYears,
  });

  final PortraitPreset preset;
  final bool selected;
  final VoidCallback onPressed;

  /// The age the swatch previews its face at: the age the page's
  /// draft stands on, so the row answers "this face, at the age
  /// you have chosen" — the preset carries no age of its own.
  final int ageYears;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: preset.description,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: ElevatedButton(
          onPressed: onPressed,
          style: housePlaqueStyle(
            backgroundColor: kPaperCream,
            foregroundColor: kInkBrown,
            padding: const EdgeInsets.all(4),
            restingSide: BorderSide(
              color: selected ? kEraGreen : kBrassGold,
              width: selected ? 3 : 1.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: CustomPaint(
              size: const Size(72, 86),
              painter: _PortraitPainter(
                skinTone: preset.skinTone,
                hairColor: hairColorValue(preset.defaultHairColor),
                hairStyle: preset.defaultHairStyle,
                outfit: preset.defaultOutfit,
                glasses: preset.glasses,
                faceShape: preset.faceShape,
                mustache: preset.mustache,
                ageYears: ageYears,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws one bust portrait in the painted character manner of
/// Mockup 21 (Gregory's character ruling, Dec 8, 2026, approved
/// as drawn Dec 11, 2026) — the manner the people of the Final
/// Office Pass rooms are painted in, carried into the drawing
/// code. The face is built on its construction and then modeled
/// in light: a shaped head with a jaw and chin in the preset's
/// face shape, never a circle; the face lit from its upper
/// left, with soft shadow standing along its sides, at its
/// temples, and under its cheekbones and jaw; eyes with lids,
/// creases, and two-tone irises under arched, strand-drawn
/// brows; a nose carried by its lit ridge, its shadow side,
/// and the shade beneath its base; closed lips with the light
/// standing on the lower lip; hair laid over its mass in
/// strands and sheen, in the style chosen; and clothing
/// shaded at its folds, all of it standing in the backdrop's
/// painted light. Age is drawn, not stored: every mark of age
/// derives from [ageYears] through portraitAgeFactor, so the
/// face at any age is this same face, older (Decision 38).
/// The preset's drawing facts (skin tone, face shape, glasses,
/// mustache) name whose face it is; the look's own hair and
/// outfit lay over them.
class _PortraitPainter extends CustomPainter {
  _PortraitPainter({
    required this.skinTone,
    required this.hairColor,
    required this.hairStyle,
    required this.outfit,
    required this.glasses,
    required this.faceShape,
    required this.mustache,
    required this.ageYears,
  });

  final Color skinTone;
  final Color hairColor;
  final String hairStyle;
  final String outfit;
  final bool glasses;
  final String faceShape;
  final bool mustache;
  final int ageYears;

  /// [color] shaded toward black by [amount] of its standing.
  Color _darken(Color color, double amount) =>
      Color.alphaBlend(Color.fromRGBO(0, 0, 0, amount), color);

  /// [color] lifted toward white by [amount] of its standing.
  Color _lighten(Color color, double amount) =>
      Color.alphaBlend(Color.fromRGBO(255, 255, 255, amount), color);

  /// A paint softened at its edges — the painted shading of
  /// the game's illustration, where a hard shape would stand
  /// flat. Every modeled shadow and light on the face, the
  /// hair, and the clothing is laid with a softened paint at
  /// the measure the surface calls for.
  Paint _softPaint(Color color, double sigma) => Paint()
    ..color = color
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double t = portraitAgeFactor(ageYears);
    final Color hair = portraitHairColorFor(hairColor, ageYears);
    final Color skinDeep = _darken(skinTone, 0.32);

    // The face's measure: an adult head, taller than it is wide,
    // its width set against the shoulders below.
    final double fw = w * 0.20;
    final double fh = fw * (faceShape == 'Long' ? 1.44 : 1.30);
    final double faceCy = h * 0.415;
    final double neckBase = faceCy + fh * 1.52;
    final double shoulderY = faceCy + fh * 1.34;
    final double soft = fw * 0.06;

    // The backdrop, in painted light: a warm glow standing
    // behind the head and the green deepening toward the frame,
    // where the flat field stood before — the fall of light the
    // game's painted portraits sit in. The brass rule of
    // Mockup 4's drawing stands across its head.
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = kPortraitGreen);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[const Color(0x30FFEFC4), const Color(0x00FFEFC4)],
        ).createShader(
          Rect.fromCircle(center: Offset(cx, faceCy - fh * 0.05), radius: h * 0.66),
        ),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[const Color(0x00000000), const Color(0x2A000000)],
          stops: const <double>[0.58, 1.0],
        ).createShader(
          Rect.fromCircle(center: Offset(cx, h * 0.44), radius: h * 0.80),
        ),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.06, w, h * 0.02),
      Paint()..color = kBrassGold.withValues(alpha: 0.35),
    );

    // The neck: its mass in skin, the jaw's shadow standing
    // across its head, and a lit column down its center where
    // the light takes it.
    final Path neck = Path()
      ..moveTo(cx - fw * 0.32, faceCy + fh * 0.70)
      ..lineTo(cx - fw * 0.44, neckBase)
      ..lineTo(cx + fw * 0.44, neckBase)
      ..lineTo(cx + fw * 0.32, faceCy + fh * 0.70)
      ..close();
    canvas.drawPath(neck, Paint()..color = skinTone);
    canvas.save();
    canvas.clipPath(neck);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, faceCy + fh * 0.88),
        width: fw * 0.95,
        height: fh * 0.48,
      ),
      _softPaint(skinDeep.withValues(alpha: 0.36), soft * 1.1),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, faceCy + fh * 1.32),
        width: fw * 0.50,
        height: fh * 0.42,
      ),
      _softPaint(_lighten(skinTone, 0.35).withValues(alpha: 0.15), soft),
    );
    canvas.restore();

    // The shoulders and outfit body.
    final Path shoulders = Path()
      ..moveTo(cx - w * 0.47, h)
      ..lineTo(cx - w * 0.47, shoulderY + fh * 0.55)
      ..quadraticBezierTo(
        cx - w * 0.33,
        shoulderY + fh * 0.10,
        cx - fw * 0.52,
        shoulderY,
      )
      ..lineTo(cx + fw * 0.52, shoulderY)
      ..quadraticBezierTo(
        cx + w * 0.33,
        shoulderY + fh * 0.10,
        cx + w * 0.47,
        shoulderY + fh * 0.55,
      )
      ..lineTo(cx + w * 0.47, h)
      ..close();
    canvas.drawPath(shoulders, Paint()..color = _outfitBaseColor());
    // The shadow the head casts across the head of the chest.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, shoulderY + fh * 0.05),
        width: fw * 1.70,
        height: fh * 0.34,
      ),
      _softPaint(const Color(0xFF000000).withValues(alpha: 0.15), soft),
    );
    _paintOutfitDetails(canvas, size, cx, shoulderY, fw, fh);
    // The clothing's own fall of light: lit down its center,
    // shaded at its sides, as cloth stands in the paintings.
    canvas.save();
    canvas.clipPath(shoulders);
    final Rect torsoRect = Rect.fromLTRB(0, shoulderY, w, h);
    canvas.drawRect(
      torsoRect,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            const Color(0x30000000),
            const Color(0x00000000),
            const Color(0x00000000),
            const Color(0x30000000),
          ],
          stops: const <double>[0.0, 0.22, 0.78, 1.0],
        ).createShader(torsoRect),
    );
    canvas.restore();

    // The ears, then the face over their inner halves.
    final Paint skinPaint = Paint()..color = skinTone;
    for (final double side in <double>[-1, 1]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + side * fw * 1.0, faceCy + fh * 0.04),
          width: fw * 0.22,
          height: fh * 0.30,
        ),
        skinPaint,
      );
    }
    final Path face = _facePath(cx, faceCy, fw, fh);
    canvas.drawPath(face, skinPaint);
    _paintFaceModeling(canvas, face, cx, faceCy, fw, fh, skinDeep, t, soft);
    // The painted edge the face stands against the backdrop
    // with, as the game's portraits are edged.
    canvas.drawPath(
      face,
      _softPaint(skinDeep.withValues(alpha: 0.20), soft * 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = fw * 0.035,
    );
    // The ears' inner shading, standing on their outer halves.
    for (final double side in <double>[-1, 1]) {
      final Offset earC = Offset(cx + side * fw * 1.0, faceCy + fh * 0.04);
      final Path innerEar = Path()
        ..moveTo(earC.dx - side * fw * 0.01, earC.dy - fh * 0.075)
        ..quadraticBezierTo(
          earC.dx + side * fw * 0.06,
          earC.dy,
          earC.dx - side * fw * 0.005,
          earC.dy + fh * 0.075,
        );
      canvas.drawPath(
        innerEar,
        Paint()
          ..color = skinDeep.withValues(alpha: 0.40)
          ..style = PaintingStyle.stroke
          ..strokeWidth = fw * 0.028
          ..strokeCap = StrokeCap.round,
      );
    }

    // The hair, and the hat when the outfit carries one.
    if (outfit == 'Fedora and Coat') {
      _paintFedora(canvas, cx, faceCy, fw, fh, skinDeep);
    } else {
      _paintHair(canvas, cx, faceCy, fw, fh, hair, t);
    }

    _paintFeatures(canvas, cx, faceCy, fw, fh, hair, skinDeep, t);

    // Glasses, where the preset carries them.
    if (glasses) {
      final Paint glassPaint = Paint()
        ..color = const Color(0xFF2A2320)
        ..style = PaintingStyle.stroke
        ..strokeWidth = fw * 0.045;
      for (final double side in <double>[-1, 1]) {
        canvas.drawCircle(
          Offset(cx + side * fw * 0.37, faceCy + fh * 0.02),
          fw * 0.335,
          glassPaint,
        );
        canvas.drawLine(
          Offset(cx + side * fw * 0.70, faceCy - fh * 0.02),
          Offset(cx + side * fw * 1.0, faceCy - fh * 0.06),
          glassPaint,
        );
        // The light standing on the lens.
        canvas.drawLine(
          Offset(cx + side * fw * 0.37 - fw * 0.15, faceCy + fh * 0.02 - fh * 0.055),
          Offset(cx + side * fw * 0.37 + fw * 0.03, faceCy + fh * 0.02 + fh * 0.05),
          Paint()
            ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.10)
            ..style = PaintingStyle.stroke
            ..strokeWidth = fw * 0.05
            ..strokeCap = StrokeCap.round,
        );
      }
      canvas.drawLine(
        Offset(cx - fw * 0.045, faceCy + fh * 0.02),
        Offset(cx + fw * 0.045, faceCy + fh * 0.02),
        glassPaint,
      );
    }
  }

  /// The face's painted modeling, clipped to the face itself:
  /// the light standing from the upper left, the shadowed
  /// sides and temples, the shade under the cheekbones, the
  /// cheeks' warmth, the jaw's shade deepening with age, the
  /// soft shadow under the lower lip, and the chin's small
  /// light — the modeling the flat fill stood without.
  void _paintFaceModeling(
    Canvas canvas,
    Path face,
    double cx,
    double faceCy,
    double fw,
    double fh,
    Color skinDeep,
    double t,
    double soft,
  ) {
    canvas.save();
    canvas.clipPath(face);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - fw * 0.30, faceCy - fh * 0.42),
        width: fw * 1.55,
        height: fh * 1.30,
      ),
      _softPaint(_lighten(skinTone, 0.55).withValues(alpha: 0.17), soft * 1.4),
    );
    for (final double side in <double>[-1, 1]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + side * fw * 0.88, faceCy + fh * 0.08),
          width: fw * 0.52,
          height: fh * 1.45,
        ),
        _softPaint(skinDeep.withValues(alpha: 0.19), soft * 1.2),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + side * fw * 0.74, faceCy - fh * 0.52),
          width: fw * 0.40,
          height: fh * 0.42,
        ),
        _softPaint(skinDeep.withValues(alpha: 0.12), soft),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + side * fw * 0.58, faceCy + fh * 0.40),
          width: fw * 0.74,
          height: fh * 0.24,
        ),
        _softPaint(skinDeep.withValues(alpha: 0.16), soft),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + side * fw * 0.50, faceCy + fh * 0.30),
          width: fw * 0.52,
          height: fh * 0.20,
        ),
        _softPaint(const Color(0xFFB4552D).withValues(alpha: 0.055), soft),
      );
    }
    final Paint jawPaint = _softPaint(
      skinDeep.withValues(alpha: 0.17 + 0.10 * t),
      soft * 0.8,
    )
      ..style = PaintingStyle.stroke
      ..strokeWidth = fw * 0.13
      ..strokeCap = StrokeCap.round;
    final double jaw = _jawFactor();
    canvas.drawLine(
      Offset(cx - fw * (jaw + 0.14), faceCy + fh * 0.58),
      Offset(cx - fw * jaw * 0.72, faceCy + fh * 0.86),
      jawPaint,
    );
    canvas.drawLine(
      Offset(cx + fw * (jaw + 0.14), faceCy + fh * 0.58),
      Offset(cx + fw * jaw * 0.72, faceCy + fh * 0.86),
      jawPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, faceCy + fh * 0.78),
        width: fw * 0.30,
        height: fh * 0.07,
      ),
      _softPaint(skinDeep.withValues(alpha: 0.10), soft * 0.6),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, faceCy + fh * 0.90),
        width: fw * 0.34,
        height: fh * 0.10,
      ),
      _softPaint(_lighten(skinTone, 0.50).withValues(alpha: 0.10), soft * 0.6),
    );
    canvas.restore();
  }

  /// The jaw's width as a fraction of the face's half width, by
  /// the preset's face shape: the Square jaw stands wide with its
  /// chin carried across, the Long face narrows to its chin, the
  /// Oval between them.
  double _jawFactor() {
    switch (faceShape) {
      case 'Square':
        return 0.80;
      case 'Long':
        return 0.56;
      case 'Oval':
      default:
        return 0.62;
    }
  }

  /// The face itself: a smooth closed curve through the adult
  /// construction points — crown, temples, cheeks, jaw, chin —
  /// rounded at every point by the midpoint construction, so the
  /// head reads shaped rather than drawn around a compass.
  Path _facePath(double cx, double faceCy, double fw, double fh) {
    final double jaw = _jawFactor();
    final List<Offset> points = <Offset>[
      Offset(cx, faceCy - fh * 1.0),
      Offset(cx + fw * 0.92, faceCy - fh * 0.62),
      Offset(cx + fw * 1.0, faceCy - fh * 0.26),
      Offset(cx + fw * 0.97, faceCy + fh * 0.22),
      Offset(cx + fw * (jaw + 0.18), faceCy + fh * 0.55),
      Offset(cx + fw * jaw, faceCy + fh * 0.80),
      Offset(cx + fw * jaw * 0.52, faceCy + fh * 0.96),
      Offset(cx, faceCy + fh * 1.0),
      Offset(cx - fw * jaw * 0.52, faceCy + fh * 0.96),
      Offset(cx - fw * jaw, faceCy + fh * 0.80),
      Offset(cx - fw * (jaw + 0.18), faceCy + fh * 0.55),
      Offset(cx - fw * 0.97, faceCy + fh * 0.22),
      Offset(cx - fw * 1.0, faceCy - fh * 0.26),
      Offset(cx - fw * 0.92, faceCy - fh * 0.62),
    ];
    final Path path = Path();
    Offset mid(Offset a, Offset b) =>
        Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    path.moveTo(
      mid(points.last, points.first).dx,
      mid(points.last, points.first).dy,
    );
    for (int i = 0; i < points.length; i++) {
      final Offset point = points[i];
      final Offset next = points[(i + 1) % points.length];
      path.quadraticBezierTo(
        point.dx,
        point.dy,
        mid(point, next).dx,
        mid(point, next).dy,
      );
    }
    path.close();
    return path;
  }

  /// The features of the adult face: arched brows with their
  /// strands drawn in, eyes standing in their sockets with
  /// lids, creases, and two-tone irises, the nose carried by
  /// its lit ridge, its shadow side, and the shade beneath its
  /// base, closed lips with the light on the lower lip, the
  /// preset's mustache where it carries one — a full sweep in
  /// the hair's color, as the approved faces wear it — and the
  /// lines age writes, every age mark laid at the age factor's
  /// measure, so at 0 nothing of age stands on the face at all.
  void _paintFeatures(
    Canvas canvas,
    double cx,
    double faceCy,
    double fw,
    double fh,
    Color hair,
    Color skinDeep,
    double t,
  ) {
    final Color ink = const Color(0xFF2A2320);
    final double soft = fw * 0.06;

    // Brows: filled arches in the hair color, full at the inner
    // third and tapering to the outer end, with their strands
    // drawn over them in a deeper shade of the hair.
    for (final double side in <double>[-1, 1]) {
      final double inner = cx + side * fw * 0.09;
      final double outer = cx + side * fw * 0.66;
      final double peak = cx + side * fw * 0.36;
      final double baseY = faceCy - fh * 0.195;
      final Path brow = Path()
        ..moveTo(inner, baseY)
        ..quadraticBezierTo(peak, baseY - fh * 0.030, outer, baseY - fh * 0.038)
        ..lineTo(outer, baseY - fh * 0.066)
        ..quadraticBezierTo(peak, baseY - fh * 0.105, inner, baseY - fh * 0.056)
        ..close();
      canvas.drawPath(brow, Paint()..color = hair);
      final Paint browStrand = Paint()
        ..color = _darken(hair, 0.30).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = fw * 0.016
        ..strokeCap = StrokeCap.round;
      for (final double u in <double>[0.22, 0.46, 0.70]) {
        final double sx = inner + (outer - inner) * u;
        final double lift = fh * (0.052 + 0.026 * (1 - (u - 0.4).abs() / 0.6));
        canvas.drawLine(
          Offset(sx - side * fw * 0.045, baseY - lift + fh * 0.020),
          Offset(sx + side * fw * 0.045, baseY - lift),
          browStrand,
        );
      }
    }

    // Eyes: standing in the socket's shade, an almond of white,
    // the two-tone iris and pupil within, the upper lid lined
    // and lashed at its outer reach, the crease above it and
    // the lower lid's fine line below — adult eyes, open and
    // level.
    for (final double side in <double>[-1, 1]) {
      final Offset eyeC = Offset(cx + side * fw * 0.37, faceCy + fh * 0.02);
      final double eyeW = fw * 0.42;
      final double eyeH = eyeW * 0.40;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(eyeC.dx, eyeC.dy - eyeH * 0.95),
          width: eyeW * 1.18,
          height: eyeH * 1.15,
        ),
        _softPaint(skinDeep.withValues(alpha: 0.15), soft * 0.7),
      );
      final Path almond = Path()
        ..moveTo(eyeC.dx - eyeW / 2, eyeC.dy)
        ..quadraticBezierTo(
          eyeC.dx,
          eyeC.dy - eyeH,
          eyeC.dx + eyeW / 2,
          eyeC.dy,
        )
        ..quadraticBezierTo(
          eyeC.dx,
          eyeC.dy + eyeH * 0.62,
          eyeC.dx - eyeW / 2,
          eyeC.dy,
        )
        ..close();
      canvas.drawPath(almond, Paint()..color = const Color(0xFFF9F3E4));
      canvas.save();
      canvas.clipPath(almond);
      canvas.drawRect(
        Rect.fromLTRB(
          eyeC.dx - eyeW / 2,
          eyeC.dy - eyeH,
          eyeC.dx + eyeW / 2,
          eyeC.dy - eyeH * 0.30,
        ),
        Paint()..color = skinDeep.withValues(alpha: 0.10),
      );
      canvas.drawCircle(
        eyeC,
        eyeH * 0.56,
        Paint()..color = const Color(0xFF4A3220),
      );
      canvas.drawCircle(
        Offset(eyeC.dx, eyeC.dy + eyeH * 0.17),
        eyeH * 0.44,
        Paint()..color = const Color(0xFF8A5A30).withValues(alpha: 0.85),
      );
      canvas.drawCircle(
        eyeC,
        eyeH * 0.28,
        Paint()..color = const Color(0xFF1B130C),
      );
      canvas.drawCircle(
        Offset(eyeC.dx - eyeH * 0.17, eyeC.dy - eyeH * 0.19),
        eyeH * 0.13,
        Paint()..color = const Color(0xFFFFFFFF),
      );
      canvas.drawCircle(
        Offset(eyeC.dx + eyeH * 0.21, eyeC.dy + eyeH * 0.23),
        eyeH * 0.06,
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.80),
      );
      canvas.restore();
      final Paint lidPaint = Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = fw * 0.044
        ..strokeCap = StrokeCap.round;
      final Path lid = Path()
        ..moveTo(eyeC.dx - eyeW / 2, eyeC.dy)
        ..quadraticBezierTo(
          eyeC.dx,
          eyeC.dy - eyeH,
          eyeC.dx + eyeW / 2,
          eyeC.dy,
        );
      canvas.drawPath(lid, lidPaint);
      // The lash's weight at the lid's outer reach.
      final Path lash = Path()
        ..moveTo(eyeC.dx + side * eyeW * 0.16, eyeC.dy - eyeH * 0.80)
        ..quadraticBezierTo(
          eyeC.dx + side * eyeW * 0.36,
          eyeC.dy - eyeH * 0.52,
          eyeC.dx + side * eyeW / 2,
          eyeC.dy,
        );
      canvas.drawPath(
        lash,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = fw * 0.058
          ..strokeCap = StrokeCap.round,
      );
      // The crease above the lid, and the lower lid's fine line.
      final Path crease = Path()
        ..moveTo(eyeC.dx - eyeW * 0.42, eyeC.dy - eyeH * 0.88)
        ..quadraticBezierTo(
          eyeC.dx,
          eyeC.dy - eyeH * 1.48,
          eyeC.dx + eyeW * 0.42,
          eyeC.dy - eyeH * 0.88,
        );
      canvas.drawPath(
        crease,
        Paint()
          ..color = skinDeep.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = fw * 0.024
          ..strokeCap = StrokeCap.round,
      );
      final Path lowerLid = Path()
        ..moveTo(eyeC.dx - eyeW * 0.40, eyeC.dy + eyeH * 0.30)
        ..quadraticBezierTo(
          eyeC.dx,
          eyeC.dy + eyeH * 0.72,
          eyeC.dx + eyeW * 0.40,
          eyeC.dy + eyeH * 0.30,
        );
      canvas.drawPath(
        lowerLid,
        Paint()
          ..color = skinDeep.withValues(alpha: 0.30)
          ..style = PaintingStyle.stroke
          ..strokeWidth = fw * 0.020
          ..strokeCap = StrokeCap.round,
      );
      // The lines age writes at the eyes' outer corners, and the
      // softening under the eyes.
      if (t > 0) {
        final Paint ageLine = Paint()
          ..color = skinDeep.withValues(alpha: 0.45 * t)
          ..style = PaintingStyle.stroke
          ..strokeWidth = fw * 0.034
          ..strokeCap = StrokeCap.round;
        for (final double fan in <double>[-0.05, 0.03]) {
          canvas.drawLine(
            Offset(eyeC.dx + side * eyeW * 0.52, eyeC.dy + fh * fan * 0.4),
            Offset(
              eyeC.dx + side * (eyeW * 0.52 + fw * 0.13),
              eyeC.dy + fh * fan,
            ),
            ageLine,
          );
        }
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(eyeC.dx, eyeC.dy + eyeH * 0.95),
            width: eyeW * 0.8,
            height: eyeH * 0.8,
          ),
          0.35,
          math.pi - 0.7,
          false,
          Paint()
            ..color = skinDeep.withValues(alpha: 0.28 * t)
            ..style = PaintingStyle.stroke
            ..strokeWidth = fw * 0.03,
        );
      }
    }

    // The nose: its bridge carried by a soft shadow down one
    // side and the light down the other, its tip lit, its base
    // by a curved line, the nostrils' wings and shade, and the
    // soft shadow the nose stands over.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, faceCy + fh * 0.452),
        width: fw * 0.30,
        height: fh * 0.055,
      ),
      _softPaint(skinDeep.withValues(alpha: 0.16), soft * 0.6),
    );
    final Path bridge = Path()
      ..moveTo(cx + fw * 0.015, faceCy + fh * 0.08)
      ..quadraticBezierTo(
        cx + fw * 0.075,
        faceCy + fh * 0.22,
        cx + fw * 0.095,
        faceCy + fh * 0.345,
      )
      ..lineTo(cx + fw * 0.035, faceCy + fh * 0.36)
      ..quadraticBezierTo(
        cx + fw * 0.03,
        faceCy + fh * 0.22,
        cx - fw * 0.03,
        faceCy + fh * 0.10,
      )
      ..close();
    canvas.drawPath(bridge, _softPaint(skinDeep.withValues(alpha: 0.18), soft * 0.5));
    final Path ridge = Path()
      ..moveTo(cx - fw * 0.020, faceCy + fh * 0.09)
      ..quadraticBezierTo(
        cx - fw * 0.045,
        faceCy + fh * 0.22,
        cx - fw * 0.038,
        faceCy + fh * 0.33,
      )
      ..lineTo(cx + fw * 0.012, faceCy + fh * 0.335)
      ..quadraticBezierTo(
        cx + fw * 0.008,
        faceCy + fh * 0.22,
        cx + fw * 0.028,
        faceCy + fh * 0.10,
      )
      ..close();
    canvas.drawPath(
      ridge,
      _softPaint(_lighten(skinTone, 0.50).withValues(alpha: 0.16), soft * 0.6),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, faceCy + fh * 0.352),
        width: fw * 0.13,
        height: fh * 0.05,
      ),
      _softPaint(_lighten(skinTone, 0.50).withValues(alpha: 0.20), soft * 0.6),
    );
    final Paint nosePaint = Paint()
      ..color = ink.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = fw * 0.038
      ..strokeCap = StrokeCap.round;
    final Path base = Path()
      ..moveTo(cx - fw * 0.135, faceCy + fh * 0.395)
      ..quadraticBezierTo(
        cx,
        faceCy + fh * 0.475,
        cx + fw * 0.135,
        faceCy + fh * 0.395,
      );
    canvas.drawPath(base, nosePaint);
    final Paint wingPaint = Paint()
      ..color = ink.withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = fw * 0.026
      ..strokeCap = StrokeCap.round;
    for (final double side in <double>[-1, 1]) {
      final Path wing = Path()
        ..moveTo(cx + side * fw * 0.128, faceCy + fh * 0.378)
        ..quadraticBezierTo(
          cx + side * fw * 0.168,
          faceCy + fh * 0.388,
          cx + side * fw * 0.155,
          faceCy + fh * 0.418,
        );
      canvas.drawPath(wing, wingPaint);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + side * fw * 0.072, faceCy + fh * 0.412),
          width: fw * 0.055,
          height: fh * 0.028,
        ),
        Paint()..color = skinDeep.withValues(alpha: 0.5),
      );
    }

    // The lines from the nose to the mouth's corners, at age's
    // measure.
    if (t > 0) {
      final Paint foldPaint = Paint()
        ..color = skinDeep.withValues(alpha: 0.42 * t)
        ..style = PaintingStyle.stroke
        ..strokeWidth = fw * 0.034
        ..strokeCap = StrokeCap.round;
      for (final double side in <double>[-1, 1]) {
        final Path fold = Path()
          ..moveTo(cx + side * fw * 0.155, faceCy + fh * 0.415)
          ..quadraticBezierTo(
            cx + side * fw * 0.235,
            faceCy + fh * 0.49,
            cx + side * fw * 0.295,
            faceCy + fh * 0.558,
          );
        canvas.drawPath(fold, foldPaint);
      }
    }

    // The mouth: closed lips, the upper lip's bow over the
    // fuller lower lip with the light standing on it, the
    // mouth's line between them, and the corners' soft shade.
    final double mouthY = faceCy + fh * 0.62;
    final double mouthHalf = fw * 0.30;
    final Color lipColor = Color.lerp(skinTone, const Color(0xFF9A5240), 0.60)!;
    final Path upperLip = Path()
      ..moveTo(cx - mouthHalf, mouthY)
      ..quadraticBezierTo(
        cx - fw * 0.11,
        mouthY - fh * 0.052,
        cx,
        mouthY - fh * 0.018,
      )
      ..quadraticBezierTo(
        cx + fw * 0.11,
        mouthY - fh * 0.052,
        cx + mouthHalf,
        mouthY,
      )
      ..quadraticBezierTo(cx, mouthY + fh * 0.016, cx - mouthHalf, mouthY)
      ..close();
    canvas.drawPath(upperLip, Paint()..color = lipColor);
    final Path lowerLip = Path()
      ..moveTo(cx - mouthHalf, mouthY)
      ..quadraticBezierTo(cx, mouthY + fh * 0.018, cx + mouthHalf, mouthY)
      ..quadraticBezierTo(cx, mouthY + fh * 0.098, cx - mouthHalf, mouthY)
      ..close();
    canvas.drawPath(
      lowerLip,
      Paint()..color = lipColor.withValues(alpha: 0.82),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - fw * 0.05, mouthY + fh * 0.052),
        width: fw * 0.20,
        height: fh * 0.035,
      ),
      _softPaint(const Color(0xFFFFFFFF).withValues(alpha: 0.16), soft * 0.5),
    );
    final Path mouthLine = Path()
      ..moveTo(cx - mouthHalf, mouthY)
      ..quadraticBezierTo(cx, mouthY + fh * 0.02, cx + mouthHalf, mouthY);
    canvas.drawPath(
      mouthLine,
      Paint()
        ..color = ink.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = fw * 0.036
        ..strokeCap = StrokeCap.round,
    );
    for (final double side in <double>[-1, 1]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + side * mouthHalf, mouthY + fh * 0.012),
          width: fw * 0.07,
          height: fh * 0.03,
        ),
        _softPaint(skinDeep.withValues(alpha: 0.22), soft * 0.5),
      );
    }

    // The mustache, where the preset carries one: two full
    // sweeps from the center above the upper lip, in the hair's
    // own color as age has written it, with their strands drawn
    // over them — the mustache the approved faces wear, standing
    // clear of the mouth rather than reading as its shadow.
    if (mustache) {
      final Paint mustachePaint = Paint()..color = hair;
      final Paint mustacheStrand = Paint()
        ..color = _lighten(hair, 0.30).withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = fw * 0.018
        ..strokeCap = StrokeCap.round;
      for (final double side in <double>[-1, 1]) {
        final Path sweep = Path()
          ..moveTo(cx, mouthY - fh * 0.105)
          ..quadraticBezierTo(
            cx + side * fw * 0.17,
            mouthY - fh * 0.138,
            cx + side * fw * 0.325,
            mouthY - fh * 0.078,
          )
          ..quadraticBezierTo(
            cx + side * fw * 0.19,
            mouthY - fh * 0.058,
            cx + side * fw * 0.045,
            mouthY - fh * 0.064,
          )
          ..quadraticBezierTo(cx, mouthY - fh * 0.068, cx, mouthY - fh * 0.105)
          ..close();
        canvas.drawPath(sweep, mustachePaint);
        final Path strand = Path()
          ..moveTo(cx + side * fw * 0.07, mouthY - fh * 0.100)
          ..quadraticBezierTo(
            cx + side * fw * 0.18,
            mouthY - fh * 0.118,
            cx + side * fw * 0.285,
            mouthY - fh * 0.082,
          );
        canvas.drawPath(strand, mustacheStrand);
      }
    }

    // The forehead's lines, at age's measure, standing on the
    // brow's open ground below the hairline.
    if (t > 0) {
      final Paint foreheadPaint = Paint()
        ..color = skinDeep.withValues(alpha: 0.32 * t)
        ..style = PaintingStyle.stroke
        ..strokeWidth = fw * 0.032
        ..strokeCap = StrokeCap.round;
      for (final double depth in <double>[0.52, 0.40]) {
        final double lineY = faceCy - fh * depth;
        final Path line = Path()
          ..moveTo(cx - fw * 0.48, lineY + fh * 0.028)
          ..quadraticBezierTo(
            cx,
            lineY - fh * 0.03,
            cx + fw * 0.48,
            lineY + fh * 0.028,
          );
        canvas.drawPath(line, foreheadPaint);
      }
    }
  }

  Color _outfitBaseColor() {
    switch (outfit) {
      case 'Three-Piece Vest':
        return const Color(0xFFF1E4C8);
      case 'Flapper Dress':
        return const Color(0xFF256D5A);
      case 'Fedora and Coat':
        return const Color(0xFF5A4632);
      case 'Pinstripe Suit':
      default:
        return const Color(0xFF4A4038);
    }
  }

  /// The clothing's own detail, modeled as the paintings model
  /// it: lapels with their fold's shade and lit edge, a knotted
  /// tie with the light down it, a vest's shaded shirt front and
  /// highlighted buttons and doubled watch chain, a dress's
  /// shaded neckline and folded skirt of a bodice with the beads
  /// standing in their own shadow, a coat's folded lapels over
  /// its shaded shirt.
  void _paintOutfitDetails(
    Canvas canvas,
    Size size,
    double cx,
    double shoulderY,
    double fw,
    double fh,
  ) {
    final double w = size.width;
    final double h = size.height;
    final double soft = fw * 0.06;
    switch (outfit) {
      case 'Pinstripe Suit':
        // The lapels, the shirt front between them, and the tie.
        final Paint lapelPaint = Paint()..color = const Color(0xFF3A332C);
        for (final double side in <double>[-1, 1]) {
          final Path lapel = Path()
            ..moveTo(cx + side * fw * 0.10, shoulderY + fh * 0.02)
            ..lineTo(cx + side * fw * 0.56, shoulderY + fh * 0.30)
            ..lineTo(cx + side * fw * 0.20, shoulderY + fh * 1.06)
            ..lineTo(cx + side * fw * 0.05, shoulderY + fh * 0.42)
            ..close();
          canvas.drawPath(lapel, lapelPaint);
          // The fold's shade along the lapel's inner edge, and
          // the light standing on its outer edge.
          final Path fold = Path()
            ..moveTo(cx + side * fw * 0.065, shoulderY + fh * 0.44)
            ..lineTo(cx + side * fw * 0.185, shoulderY + fh * 1.02);
          canvas.drawPath(
            fold,
            _softPaint(const Color(0xFF000000).withValues(alpha: 0.22), soft * 0.6)
              ..style = PaintingStyle.stroke
              ..strokeWidth = fw * 0.05
              ..strokeCap = StrokeCap.round,
          );
          final Path edge = Path()
            ..moveTo(cx + side * fw * 0.545, shoulderY + fh * 0.315)
            ..lineTo(cx + side * fw * 0.205, shoulderY + fh * 1.045);
          canvas.drawPath(
            edge,
            Paint()
              ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.14)
              ..style = PaintingStyle.stroke
              ..strokeWidth = fw * 0.028
              ..strokeCap = StrokeCap.round,
          );
        }
        final Path shirt = Path()
          ..moveTo(cx - fw * 0.30, shoulderY + fh * 0.03)
          ..lineTo(cx + fw * 0.30, shoulderY + fh * 0.03)
          ..lineTo(cx, shoulderY + fh * 1.02)
          ..close();
        canvas.drawPath(shirt, Paint()..color = const Color(0xFFF6EFDC));
        final Path tie = Path()
          ..moveTo(cx - fw * 0.075, shoulderY + fh * 0.10)
          ..lineTo(cx + fw * 0.075, shoulderY + fh * 0.10)
          ..lineTo(cx + fw * 0.045, shoulderY + fh * 0.62)
          ..lineTo(cx, shoulderY + fh * 0.74)
          ..lineTo(cx - fw * 0.045, shoulderY + fh * 0.62)
          ..close();
        canvas.drawPath(tie, Paint()..color = kEraRust);
        // The tie's knot, and the light down its length.
        final Path knot = Path()
          ..moveTo(cx - fw * 0.082, shoulderY + fh * 0.055)
          ..lineTo(cx + fw * 0.082, shoulderY + fh * 0.055)
          ..lineTo(cx + fw * 0.062, shoulderY + fh * 0.145)
          ..lineTo(cx - fw * 0.062, shoulderY + fh * 0.145)
          ..close();
        canvas.drawPath(knot, Paint()..color = _darken(kEraRust, 0.18));
        canvas.drawLine(
          Offset(cx - fw * 0.012, shoulderY + fh * 0.16),
          Offset(cx - fw * 0.006, shoulderY + fh * 0.60),
          Paint()
            ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.16)
            ..style = PaintingStyle.stroke
            ..strokeWidth = fw * 0.022
            ..strokeCap = StrokeCap.round,
        );
        // Pinstripes.
        final Paint stripePaint = Paint()
          ..color = const Color(0xFFF3E9D2).withValues(alpha: 0.35)
          ..strokeWidth = 1.2;
        for (double x = cx - w * 0.40; x <= cx + w * 0.40; x += w * 0.075) {
          if ((x - cx).abs() < w * 0.10) {
            continue;
          }
          canvas.drawLine(
            Offset(x, shoulderY + fh * 0.62),
            Offset(x, h),
            stripePaint,
          );
        }
        break;
      case 'Three-Piece Vest':
        // The vest panels over the shirt, with a watch chain and
        // the vest's buttons.
        final Paint vestPaint = Paint()..color = const Color(0xFF6B5136);
        for (final double side in <double>[-1, 1]) {
          final Path panel = Path()
            ..moveTo(cx + side * w * 0.47, h)
            ..lineTo(cx + side * w * 0.47, shoulderY + fh * 0.55)
            ..quadraticBezierTo(
              cx + side * w * 0.33,
              shoulderY + fh * 0.10,
              cx + side * fw * 0.52,
              shoulderY,
            )
            ..lineTo(cx + side * fw * 0.07, shoulderY + fh * 0.88)
            ..lineTo(cx + side * fw * 0.07, h)
            ..close();
          canvas.drawPath(panel, vestPaint);
        }
        // The shirt front's shade, standing in the vest's
        // opening beside its buttons.
        for (final double side in <double>[-1, 1]) {
          canvas.drawLine(
            Offset(cx + side * fw * 0.155, shoulderY + fh * 0.30),
            Offset(cx + side * fw * 0.115, shoulderY + fh * 1.05),
            _softPaint(const Color(0xFF000000).withValues(alpha: 0.13), soft * 0.7)
              ..style = PaintingStyle.stroke
              ..strokeWidth = fw * 0.07
              ..strokeCap = StrokeCap.round,
          );
        }
        // The watch chain, doubled against its shadow, with the
        // fob standing at its reach.
        final Rect chainRect = Rect.fromLTRB(
          cx - fw * 0.55,
          shoulderY + fh * 0.58,
          cx + fw * 0.55,
          shoulderY + fh * 1.30,
        );
        canvas.drawArc(
          chainRect,
          0.35,
          2.45,
          false,
          Paint()
            ..color = const Color(0xFF000000).withValues(alpha: 0.22)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        canvas.drawArc(
          chainRect.shift(const Offset(0, -1.5)),
          0.35,
          2.45,
          false,
          Paint()
            ..color = kBrassGold
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        canvas.drawCircle(
          Offset(cx + fw * 0.475, shoulderY + fh * 0.905),
          fw * 0.055,
          Paint()..color = kBrassGold,
        );
        canvas.drawCircle(
          Offset(cx + fw * 0.475, shoulderY + fh * 0.905),
          fw * 0.055,
          Paint()
            ..color = _darken(kBrassGold, 0.30)
            ..style = PaintingStyle.stroke
            ..strokeWidth = fw * 0.018,
        );
        final Paint buttonPaint = Paint()..color = const Color(0xFF3E2F23);
        for (final double depth in <double>[0.52, 0.78, 1.04]) {
          canvas.drawCircle(
            Offset(cx - fw * 0.115, shoulderY + fh * depth),
            fw * 0.035,
            buttonPaint,
          );
          canvas.drawCircle(
            Offset(cx - fw * 0.128, shoulderY + fh * depth - fw * 0.013),
            fw * 0.011,
            Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.35),
          );
        }
        break;
      case 'Flapper Dress':
        // The scoop neckline and two strands of beads.
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx, shoulderY + fh * 0.02),
            width: fw * 1.18,
            height: fh * 0.52,
          ),
          Paint()..color = skinTone,
        );
        // The neckline's shade standing on the skin at its
        // edge, and the light on the chest below it.
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx, shoulderY + fh * 0.02),
            width: fw * 1.18,
            height: fh * 0.52,
          ),
          0.25,
          math.pi - 0.5,
          false,
          _softPaint(_darken(skinTone, 0.32).withValues(alpha: 0.22), soft * 0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = fw * 0.05,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx, shoulderY + fh * 0.30),
            width: fw * 0.80,
            height: fh * 0.30,
          ),
          _softPaint(_lighten(skinTone, 0.45).withValues(alpha: 0.10), soft),
        );
        // The bodice's soft folds.
        for (final double fx in <double>[-0.95, -0.55, 0.55, 0.95]) {
          final Path fold = Path()
            ..moveTo(cx + fx * fw * 0.9, shoulderY + fh * 0.72)
            ..quadraticBezierTo(
              cx + fx * fw * 1.02,
              shoulderY + fh * 1.25,
              cx + fx * fw * 0.94,
              h,
            );
          canvas.drawPath(
            fold,
            _softPaint(const Color(0xFF000000).withValues(alpha: 0.13), soft)
              ..style = PaintingStyle.stroke
              ..strokeWidth = fw * 0.09
              ..strokeCap = StrokeCap.round,
          );
        }
        final Paint beadPaint = Paint()..color = const Color(0xFFF6EFDC);
        final Paint beadShadow = Paint()
          ..color = const Color(0xFF000000).withValues(alpha: 0.20);
        for (final double radius in <double>[0.50, 0.68]) {
          final int beads = 14;
          for (int i = 0; i <= beads; i++) {
            final double tt = i / beads;
            final double angle = math.pi * (0.15 + 0.7 * tt);
            final Offset bead = Offset(
              cx + fw * radius * math.cos(angle) * 1.05,
              shoulderY + fh * 0.06 + fw * radius * math.sin(angle) * 0.95,
            );
            canvas.drawCircle(bead + const Offset(0.8, 1.3), 2.2, beadShadow);
            canvas.drawCircle(bead, 2.2, beadPaint);
          }
        }
        break;
      case 'Fedora and Coat':
        // The coat lapels over a cream shirt.
        final Path shirtV = Path()
          ..moveTo(cx - fw * 0.26, shoulderY + fh * 0.03)
          ..lineTo(cx + fw * 0.26, shoulderY + fh * 0.03)
          ..lineTo(cx, shoulderY + fh * 0.80)
          ..close();
        canvas.drawPath(shirtV, Paint()..color = const Color(0xFFF6EFDC));
        for (final double side in <double>[-1, 1]) {
          canvas.drawLine(
            Offset(cx + side * fw * 0.185, shoulderY + fh * 0.10),
            Offset(cx + side * fw * 0.045, shoulderY + fh * 0.72),
            _softPaint(const Color(0xFF000000).withValues(alpha: 0.12), soft * 0.7)
              ..style = PaintingStyle.stroke
              ..strokeWidth = fw * 0.06
              ..strokeCap = StrokeCap.round,
          );
        }
        final Paint lapelPaint = Paint()..color = const Color(0xFF3E2F23);
        for (final double side in <double>[-1, 1]) {
          final Path lapel = Path()
            ..moveTo(cx + side * fw * 0.52, shoulderY)
            ..lineTo(cx + side * fw * 0.06, shoulderY + fh * 0.03)
            ..lineTo(cx + side * fw * 0.16, shoulderY + fh * 0.94)
            ..lineTo(cx + side * fw * 0.62, shoulderY + fh * 0.62)
            ..close();
          canvas.drawPath(lapel, lapelPaint);
          final Path edge = Path()
            ..moveTo(cx + side * fw * 0.175, shoulderY + fh * 0.90)
            ..lineTo(cx + side * fw * 0.075, shoulderY + fh * 0.06);
          canvas.drawPath(
            edge,
            Paint()
              ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.12)
              ..style = PaintingStyle.stroke
              ..strokeWidth = fw * 0.026
              ..strokeCap = StrokeCap.round,
          );
        }
        break;
    }
  }

  /// The hairline curve's control height above the face's
  /// center, in face-height units: with the temples at 0.30, the
  /// curve's own center stands near 0.69 — the adult forehead's
  /// full third of the face, open from the hairline to the
  /// brows. The line recedes as age writes: the control and the
  /// temples both rise, and the temples draw in, by the age
  /// factor's measure.
  double _hairlineControl(double t) => 1.04 + 0.10 * t;

  double _templeDrop(double t) => 0.30 + 0.06 * t;

  /// The cap of hair over the crown: a closed shape hugging the
  /// head's top, its lower edge the hairline curve through the
  /// temples. Hair lives above that curve; the face below the
  /// hairline is never painted over.
  Path _hairCap(double cx, double faceCy, double fw, double fh, double t) {
    final double templeX = fw * (1.02 - 0.10 * t);
    final double templeY = faceCy - fh * _templeDrop(t);
    return Path()
      ..moveTo(cx + templeX, templeY)
      ..quadraticBezierTo(
        cx + fw * 1.22,
        faceCy - fh * 0.78,
        cx,
        faceCy - fh * 1.14,
      )
      ..quadraticBezierTo(
        cx - fw * 1.22,
        faceCy - fh * 0.78,
        cx - templeX,
        templeY,
      )
      ..quadraticBezierTo(
        cx,
        faceCy - fh * _hairlineControl(t),
        cx + templeX,
        templeY,
      )
      ..close();
  }

  /// A point on the hairline curve at parameter [u] (0 at the
  /// right temple, 1 at the left), the curve the cap closes
  /// along.
  Offset _hairlinePoint(
    double cx,
    double faceCy,
    double fw,
    double fh,
    double t,
    double u,
  ) {
    final double templeX = fw * (1.02 - 0.10 * t);
    final double templeY = faceCy - fh * _templeDrop(t);
    final double s = 1 - u;
    return Offset(
      s * s * (cx + templeX) + 2 * s * u * cx + u * u * (cx - templeX),
      s * s * templeY +
          2 * s * u * (faceCy - fh * _hairlineControl(t)) +
          u * u * templeY,
    );
  }

  /// One strand of hair: a single curved stroke from [from]
  /// through [via] to [to], in [color] at [width].
  void _hairStrand(
    Canvas canvas,
    Offset from,
    Offset via,
    Offset to,
    Color color,
    double width,
  ) {
    final Path strand = Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(via.dx, via.dy, to.dx, to.dy);
    canvas.drawPath(
      strand,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  /// The hair's painted modeling, laid over any cap style's
  /// mass: the sheen where the light takes the crown, and the
  /// shade standing along the hairline — the modeling the
  /// smooth helmet stood without.
  void _paintHairLight(
    Canvas canvas,
    Path mass,
    double cx,
    double faceCy,
    double fw,
    double fh,
    Color hair,
    double t,
  ) {
    canvas.save();
    canvas.clipPath(mass);
    final Paint sheen = _softPaint(
      _lighten(hair, 0.38).withValues(alpha: 0.30),
      fw * 0.05,
    )
      ..style = PaintingStyle.stroke
      ..strokeWidth = fw * 0.17
      ..strokeCap = StrokeCap.round;
    final Path sheenPath = Path()
      ..moveTo(cx - fw * 0.62, faceCy - fh * 0.84)
      ..quadraticBezierTo(
        cx - fw * 0.28,
        faceCy - fh * 1.09,
        cx + fw * 0.30,
        faceCy - fh * 1.05,
      );
    canvas.drawPath(sheenPath, sheen);
    final Paint lineShade = _softPaint(
      _darken(hair, 0.30).withValues(alpha: 0.50),
      fw * 0.03,
    )
      ..style = PaintingStyle.stroke
      ..strokeWidth = fw * 0.075
      ..strokeCap = StrokeCap.round;
    final Path line = Path();
    for (int i = 0; i <= 12; i++) {
      final Offset point = _hairlinePoint(cx, faceCy, fw, fh, t, i / 12);
      if (i == 0) {
        line.moveTo(point.dx, point.dy);
      } else {
        line.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(line, lineShade);
    canvas.restore();
  }

  void _paintHair(
    Canvas canvas,
    double cx,
    double faceCy,
    double fw,
    double fh,
    Color hair,
    double t,
  ) {
    final Paint hairPaint = Paint()..color = hair;
    if (hairStyle == 'Bob / Cloche') {
      _paintBob(canvas, cx, faceCy, fw, fh, hairPaint, hair, t);
      return;
    }
    // The cap over the crown for the remaining styles, modeled
    // in its light before the style's own work stands on it.
    final Path cap = _hairCap(cx, faceCy, fw, fh, t);
    canvas.drawPath(cap, hairPaint);
    _paintHairLight(canvas, cap, cx, faceCy, fw, fh, hair, t);
    canvas.save();
    canvas.clipPath(cap);
    switch (hairStyle) {
      case 'Curly':
        // Curls along the crown rim, riding the cap's outer edge,
        // and a fringe of smaller curls riding the hairline
        // itself. Every curl stops clear of the face's features:
        // the rim curls sit outside the features' span, and the
        // fringe ends above the brows.
        _paintCurls(canvas, cx, faceCy, fw, fh, hair, t);
        break;
      case 'Side Part':
        _paintSidePart(canvas, cx, faceCy, fw, fh, hair, t);
        break;
      case 'Slicked Back':
      default:
        // Strands swept back from the hairline over the crown,
        // alternating the hair's shade and its light, as combed
        // hair stands in the paintings.
        for (int i = 0; i < 6; i++) {
          final double u = 0.16 + 0.14 * i;
          final Offset start = _hairlinePoint(cx, faceCy, fw, fh, t, u);
          final Offset end = Offset(
            cx + (0.5 - u) * fw * 0.55,
            faceCy - fh * 1.13,
          );
          final Offset via = Offset(
            (start.dx + end.dx) / 2,
            faceCy - fh * 1.03,
          );
          _hairStrand(
            canvas,
            Offset(start.dx, start.dy - fh * 0.012),
            via,
            end,
            i.isEven
                ? _darken(hair, 0.28).withValues(alpha: 0.35)
                : _lighten(hair, 0.30).withValues(alpha: 0.18),
            fw * 0.026,
          );
        }
        break;
    }
    canvas.restore();
    _paintTempleGray(canvas, cx, faceCy, fw, fh, t);
  }

  /// The curls of the Curly style, modeled one by one: each
  /// curl carries the shade standing at its lower arc and, on
  /// every other curl, the light standing on its upper arc —
  /// a head of separate curls, as the approved faces wear
  /// them, in place of the one bumpy mass.
  void _paintCurls(
    Canvas canvas,
    double cx,
    double faceCy,
    double fw,
    double fh,
    Color hair,
    double t,
  ) {
    void curl(Offset center, double radius, bool lit) {
      canvas.drawCircle(center, radius, Paint()..color = hair);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.90),
        math.pi * 0.15,
        math.pi * 0.70,
        false,
        Paint()
          ..color = _darken(hair, 0.30).withValues(alpha: 0.32)
          ..style = PaintingStyle.stroke
          ..strokeWidth = fw * 0.045
          ..strokeCap = StrokeCap.round,
      );
      if (lit) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius * 0.88),
          math.pi * 1.18,
          math.pi * 0.55,
          false,
          Paint()
            ..color = _lighten(hair, 0.32).withValues(alpha: 0.30)
            ..style = PaintingStyle.stroke
            ..strokeWidth = fw * 0.040
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    for (int i = 0; i <= 10; i++) {
      final double angle = math.pi + (math.pi * i / 10);
      final Offset center = Offset(
        cx + fw * 1.04 * math.cos(angle),
        faceCy - fh * 0.06 + fh * 1.02 * math.sin(angle),
      );
      curl(center, fw * (0.165 + 0.045 * math.sin(i * 2.3).abs()), i.isEven);
    }
    for (int i = 0; i <= 8; i++) {
      final double angle = math.pi + (math.pi * (i + 0.5) / 9);
      final Offset center = Offset(
        cx + fw * 0.92 * math.cos(angle),
        faceCy - fh * 0.06 + fh * 0.90 * math.sin(angle),
      );
      curl(center, fw * 0.145, i.isOdd);
    }
    for (int i = 0; i <= 7; i++) {
      final double u = 0.13 + 0.105 * i;
      final Offset point = _hairlinePoint(cx, faceCy, fw, fh, t, u);
      curl(Offset(point.dx, point.dy - fh * 0.045), fw * 0.105, i.isEven);
    }
  }

  /// The Side Part's own work: the part itself, a narrow wedge
  /// of the hair's shade running from the crown to the
  /// hairline and ending at the hairline — never crossing onto
  /// the forehead, as the earlier line did — and the strands
  /// swept away from it to either side, the greater mass
  /// sweeping across, as the style is worn.
  void _paintSidePart(
    Canvas canvas,
    double cx,
    double faceCy,
    double fw,
    double fh,
    Color hair,
    double t,
  ) {
    final Offset crown = Offset(cx + fw * 0.33, faceCy - fh * 1.12);
    final Offset partBase = _hairlinePoint(cx, faceCy, fw, fh, t, 0.35);
    final Path wedge = Path()
      ..moveTo(crown.dx - fw * 0.018, crown.dy)
      ..lineTo(partBase.dx - fw * 0.016, partBase.dy + fh * 0.012)
      ..lineTo(partBase.dx + fw * 0.020, partBase.dy + fh * 0.012)
      ..lineTo(crown.dx + fw * 0.022, crown.dy)
      ..close();
    canvas.drawPath(wedge, Paint()..color = _darken(hair, 0.38));
    // The greater mass, sweeping from the part across to the
    // left hairline.
    for (int i = 0; i < 4; i++) {
      final double u = 0.45 + 0.13 * i;
      final Offset end = _hairlinePoint(cx, faceCy, fw, fh, t, u);
      _hairStrand(
        canvas,
        Offset(crown.dx + fw * 0.02, crown.dy + fh * 0.03),
        Offset((crown.dx + end.dx) / 2, faceCy - fh * 1.06),
        Offset(end.dx, end.dy - fh * 0.015),
        i.isEven
            ? _darken(hair, 0.28).withValues(alpha: 0.32)
            : _lighten(hair, 0.30).withValues(alpha: 0.17),
        fw * 0.026,
      );
    }
    // The lesser mass, swept down to the right hairline.
    for (int i = 0; i < 2; i++) {
      final double u = 0.10 + 0.12 * i;
      final Offset end = _hairlinePoint(cx, faceCy, fw, fh, t, u);
      _hairStrand(
        canvas,
        Offset(crown.dx - fw * 0.01, crown.dy + fh * 0.03),
        Offset((crown.dx + end.dx) / 2, faceCy - fh * 1.04),
        Offset(end.dx, end.dy - fh * 0.015),
        i.isEven
            ? _darken(hair, 0.28).withValues(alpha: 0.32)
            : _lighten(hair, 0.30).withValues(alpha: 0.17),
        fw * 0.026,
      );
    }
  }

  /// The graying at the temples: soft silver wedges standing over
  /// the hair where the temples recede, at the age factor's
  /// measure — the first gray a face takes, and the visible seam
  /// between the young face and its older self.
  void _paintTempleGray(
    Canvas canvas,
    double cx,
    double faceCy,
    double fw,
    double fh,
    double t,
  ) {
    if (t == 0) {
      return;
    }
    final Paint grayPaint = Paint()
      ..color = const Color(0xFFC9C4BC).withValues(alpha: 0.5 * t);
    for (final double side in <double>[-1, 1]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + side * fw * 0.82, faceCy - fh * 0.56),
          width: fw * 0.24,
          height: fh * 0.30,
        ),
        grayPaint,
      );
    }
  }

  /// The bob: a back mass behind the head falling to below the
  /// jaw, the face redrawn over it, straight side locks hugging
  /// the OUTSIDE of the face from the temples to the jaw, and the
  /// shared cap over the crown. The bob reads by framing the
  /// face, never by covering it. Its mass is modeled like the
  /// other styles: the shade standing at its lower fall, strands
  /// down its locks, and the shade where a lock meets the face.
  void _paintBob(
    Canvas canvas,
    double cx,
    double faceCy,
    double fw,
    double fh,
    Paint hairPaint,
    Color hair,
    double t,
  ) {
    // The back mass, falling behind the head to below the jaw.
    final RRect back = RRect.fromRectAndCorners(
      Rect.fromLTRB(
        cx - fw * 1.26,
        faceCy - fh * 1.20,
        cx + fw * 1.26,
        faceCy + fh * 1.14,
      ),
      topLeft: Radius.circular(fw * 0.88),
      topRight: Radius.circular(fw * 0.88),
      bottomLeft: Radius.circular(fw * 0.52),
      bottomRight: Radius.circular(fw * 0.52),
    );
    canvas.drawRRect(back, hairPaint);
    canvas.save();
    canvas.clipPath(Path()..addRRect(back));
    canvas.drawRect(
      Rect.fromLTRB(
        cx - fw * 1.26,
        faceCy + fh * 0.55,
        cx + fw * 1.26,
        faceCy + fh * 1.14,
      ),
      _softPaint(_darken(hair, 0.30).withValues(alpha: 0.30), fw * 0.06),
    );
    canvas.restore();
    // The head again, so the bob frames the face rather than
    // covering it.
    canvas.drawPath(_facePath(cx, faceCy, fw, fh), Paint()..color = skinTone);
    // The side locks: panels outside the face, bowed gently
    // outward, from just above the temples down past the jaw.
    for (final double side in <double>[-1, 1]) {
      final Path panel = Path()
        ..moveTo(cx + side * fw * 0.88, faceCy - fh * 0.34)
        ..quadraticBezierTo(
          cx + side * fw * 1.30,
          faceCy - fh * 0.30,
          cx + side * fw * 1.26,
          faceCy + fh * 0.45,
        )
        ..quadraticBezierTo(
          cx + side * fw * 1.24,
          faceCy + fh * 1.06,
          cx + side * fw * 1.02,
          faceCy + fh * 1.10,
        )
        ..quadraticBezierTo(
          cx + side * fw * 0.90,
          faceCy + fh * 1.12,
          cx + side * fw * 0.88,
          faceCy + fh * 0.95,
        )
        ..close();
      canvas.drawPath(panel, hairPaint);
      // The lock's strands, running down its fall.
      for (int i = 0; i < 3; i++) {
        final double xo = 0.99 + 0.09 * i;
        _hairStrand(
          canvas,
          Offset(cx + side * fw * xo, faceCy - fh * 0.26),
          Offset(cx + side * fw * (xo + 0.10), faceCy + fh * 0.42),
          Offset(cx + side * fw * (xo - 0.02), faceCy + fh * 1.04),
          _darken(hair, 0.28).withValues(alpha: 0.24),
          fw * 0.024,
        );
      }
      _hairStrand(
        canvas,
        Offset(cx + side * fw * 1.13, faceCy - fh * 0.22),
        Offset(cx + side * fw * 1.22, faceCy + fh * 0.42),
        Offset(cx + side * fw * 1.10, faceCy + fh * 1.02),
        _lighten(hair, 0.30).withValues(alpha: 0.16),
        fw * 0.024,
      );
      // The shade standing where the lock meets the face.
      final Path meeting = Path()
        ..moveTo(cx + side * fw * 0.885, faceCy - fh * 0.30)
        ..quadraticBezierTo(
          cx + side * fw * 0.865,
          faceCy + fh * 0.32,
          cx + side * fw * 0.885,
          faceCy + fh * 0.92,
        );
      canvas.drawPath(
        meeting,
        _softPaint(_darken(hair, 0.32).withValues(alpha: 0.35), fw * 0.025)
          ..style = PaintingStyle.stroke
          ..strokeWidth = fw * 0.05
          ..strokeCap = StrokeCap.round,
      );
    }
    // The cap over the crown, closing along the hairline like
    // every other style, with the shared modeling over it.
    final Path cap = _hairCap(cx, faceCy, fw, fh, t);
    canvas.drawPath(cap, hairPaint);
    _paintHairLight(canvas, cap, cx, faceCy, fw, fh, hair, t);
    _paintTempleGray(canvas, cx, faceCy, fw, fh, t);
  }

  /// The fedora of the Fedora and Coat outfit: the hair
  /// standing at the temples below its brim, the brim's soft
  /// shadow across the hairline, the crown shaded at its side
  /// and pinched at its front, its brass band with the knot at
  /// its side, and the brim's own lit edge — the hat the
  /// approved rooms wear, in place of the plain block that
  /// stood before.
  void _paintFedora(
    Canvas canvas,
    double cx,
    double faceCy,
    double fw,
    double fh,
    Color skinDeep,
  ) {
    final Color hair = portraitHairColorFor(hairColor, ageYears);
    final double soft = fw * 0.06;
    // The hair standing at the temples below the brim.
    for (final double side in <double>[-1, 1]) {
      final Path wedge = Path()
        ..moveTo(cx + side * fw * 0.84, faceCy - fh * 0.52)
        ..lineTo(cx + side * fw * 1.05, faceCy - fh * 0.50)
        ..lineTo(cx + side * fw * 1.02, faceCy + fh * 0.18)
        ..lineTo(cx + side * fw * 0.88, faceCy + fh * 0.10)
        ..close();
      canvas.drawPath(wedge, Paint()..color = hair);
    }
    // The brim's soft shadow across the hairline.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, faceCy - fh * 0.50),
        width: fw * 2.30,
        height: fh * 0.20,
      ),
      _softPaint(skinDeep.withValues(alpha: 0.13), soft),
    );
    final Paint hatPaint = Paint()..color = const Color(0xFF4A3826);
    // The crown, sitting on top of the head.
    final RRect crown = RRect.fromRectAndCorners(
      Rect.fromLTRB(
        cx - fw * 0.68,
        faceCy - fh * 1.34,
        cx + fw * 0.68,
        faceCy - fh * 0.58,
      ),
      topLeft: Radius.circular(fw * 0.30),
      topRight: Radius.circular(fw * 0.30),
    );
    canvas.drawRRect(crown, hatPaint);
    canvas.save();
    canvas.clipPath(Path()..addRRect(crown));
    canvas.drawRect(
      Rect.fromLTRB(cx + fw * 0.18, faceCy - fh * 1.34, cx + fw * 0.68, faceCy - fh * 0.58),
      _softPaint(const Color(0xFF000000).withValues(alpha: 0.20), soft),
    );
    // The front pinch: two soft shades drawing in at the
    // crown's front.
    for (final double side in <double>[-1, 1]) {
      canvas.drawLine(
        Offset(cx + side * fw * 0.30, faceCy - fh * 1.30),
        Offset(cx + side * fw * 0.10, faceCy - fh * 0.98),
        _softPaint(const Color(0xFF000000).withValues(alpha: 0.22), soft * 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = fw * 0.06
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();
    // The band, with its knot standing at the side.
    canvas.drawRect(
      Rect.fromLTRB(
        cx - fw * 0.68,
        faceCy - fh * 0.78,
        cx + fw * 0.68,
        faceCy - fh * 0.60,
      ),
      Paint()..color = kBrassGold,
    );
    canvas.drawRect(
      Rect.fromLTRB(
        cx - fw * 0.68,
        faceCy - fh * 0.635,
        cx + fw * 0.68,
        faceCy - fh * 0.60,
      ),
      Paint()..color = _darken(kBrassGold, 0.25),
    );
    canvas.drawRect(
      Rect.fromLTRB(
        cx + fw * 0.52,
        faceCy - fh * 0.80,
        cx + fw * 0.66,
        faceCy - fh * 0.58,
      ),
      Paint()..color = _darken(kBrassGold, 0.18),
    );
    // The brim, riding on top of the head: its lowest edge, over
    // the center of the forehead, stays above the brow line, and
    // the eyes are never under it. The light stands along its
    // upper edge.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, faceCy - fh * 0.56),
        width: fw * 2.90,
        height: fh * 0.30,
      ),
      hatPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, faceCy - fh * 0.56),
        width: fw * 2.82,
        height: fh * 0.27,
      ),
      math.pi * 1.12,
      math.pi * 0.55,
      false,
      Paint()
        ..color = _lighten(const Color(0xFF4A3826), 0.30).withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = fw * 0.045
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _PortraitPainter oldDelegate) {
    return oldDelegate.skinTone != skinTone ||
        oldDelegate.hairColor != hairColor ||
        oldDelegate.hairStyle != hairStyle ||
        oldDelegate.outfit != outfit ||
        oldDelegate.glasses != glasses ||
        oldDelegate.faceShape != faceShape ||
        oldDelegate.mustache != mustache ||
        oldDelegate.ageYears != ageYears;
  }
}

// ---------------------------------------------------------------------------
// Step 1 — Character creation (Mockup 4, v8 form).
// ---------------------------------------------------------------------------

/// The founding flow's first page: create the head broker and the
/// assistant, one tab each, before the firm is named (Decision 45).
/// Both drafts live in the flow state, so leaving for the firm page
/// and coming Back loses nothing.
///
/// The forward path walks the two creators in order under the
/// one forward button: on the head broker the button reads Next
/// and steps forward to the assistant creator; on the assistant
/// it reads Done and leaves for firm naming (Gregory's ruling,
/// Dec 24, 2026). The tabs stand for free movement between the
/// creators at any point. Firm naming is reachable only through
/// the assistant step's Done, so coming Back from firm naming
/// lands on the assistant creator — the last step of the forward
/// path — with both people as the player left them.
class FoundingFlowPage extends StatefulWidget {
  const FoundingFlowPage({super.key});

  @override
  State<FoundingFlowPage> createState() => _FoundingFlowPageState();
}

class _FoundingFlowPageState extends State<FoundingFlowPage> {
  final FoundingState _founding = FoundingState();
  int _activeTab = 0;

  @override
  void initState() {
    super.initState();
    // The starter pack starts loading as the founding flow opens, so
    // the parse is done long before the player reaches the office.
    // The founding call awaits the same load; a failure surfaces
    // there, not here. The news deck warms beside it, for the
    // founding morning's paper (Decision 83, lib/news.dart), and
    // the rival roster beside them (the rivals build): the
    // founding gate awaits the same load, so the street's proof
    // costs the opening nothing it has not already paid.
    loadStarterPack().ignore();
    loadNewsDeck().ignore();
    loadRivalRoster().ignore();
  }

  CharacterDraft get _draft =>
      _activeTab == 0 ? _founding.brokerDraft : _founding.assistantDraft;

  String get _roleName => _activeTab == 0 ? 'Head Broker' : 'Assistant';

  @override
  void dispose() {
    _founding.dispose();
    super.dispose();
  }

  void _randomizeLook() {
    final DeterministicRandom rng = DeterministicRandom(seed: entropySeed());
    final CharacterDraft draft = _draft;
    draft.applyPreset(rng.nextInt(below: kPortraitPresets.length));
    draft.customization.hairStyle = rng.pick(kHairStyles);
    draft.customization.hairColor = rng.pick(kHairColors);
    draft.customization.outfit = rng.pick(kOutfits);
    draft.customization.ageYears = rng.pick(kAgeOptions).years;
    setState(() {});
  }

  void _randomizeName() {
    final DeterministicRandom rng = DeterministicRandom(seed: entropySeed());
    _draft.nameController.text =
        '${rng.pick(kFirstNames)} ${rng.pick(kLastNames)}';
    setState(() {});
  }

  /// Takes both drafts' name fields as their characters' names.
  /// Called on every move within the creation step — a tab switch
  /// in either direction, and Done — so a name typed on either
  /// creator is never left standing in a field the walk has moved
  /// past, whichever way the player turns.
  void _syncNames() {
    _founding.brokerDraft.syncName();
    _founding.assistantDraft.syncName();
  }

  void _selectTab(int tab) {
    if (tab == _activeTab) {
      return;
    }
    _syncNames();
    setState(() {
      _activeTab = tab;
    });
  }

  /// The forward button walks the creation step in its order
  /// (Gregory's direction, Dec 7, 2026; the button's readings are
  /// his ruling of Dec 24, 2026): on the head broker, where the
  /// button reads Next, it steps forward to the assistant
  /// creator, so no firm is ever seated with an assistant the
  /// player never created; on the assistant, where the button
  /// reads Done, it leaves for firm naming, as before. The tabs
  /// remain for free movement between the creators — a player
  /// who steps back to the head broker and presses Next again
  /// walks forward through the assistant step again, so the
  /// forward path always passes both creators in order.
  void _done() {
    _syncNames();
    if (_activeTab == 0) {
      setState(() {
        _activeTab = 1;
      });
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return FirmNamingPage(state: _founding);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CharacterDraft draft = _draft;
    final CharacterCustomization look = draft.customization;
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          _activeTab == 0 ? 'Create Your Head Broker' : 'Create Your Assistant',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _tabRow(),
                    const SizedBox(height: 8),
                    LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints box) {
                        final Widget controls = _controlsColumn(draft, look);
                        final Widget portrait = _portraitColumn(draft);
                        if (box.maxWidth >= 900) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(flex: 6, child: controls),
                              const SizedBox(width: 36),
                              Expanded(flex: 4, child: portrait),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            portrait,
                            const SizedBox(height: 12),
                            controls,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 26),
                    _nameRow(draft),
                    const SizedBox(height: 22),
                    Align(
                      alignment: Alignment.centerRight,
                      child: _PlaqueButton(
                        label: _activeTab == 0 ? 'Next' : 'Done',
                        width: 220,
                        onPressed: _done,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabRow() {
    return Row(
      children: <Widget>[
        _OptionPlaque(
          label: 'Head Broker',
          selected: _activeTab == 0,
          onPressed: () => _selectTab(0),
        ),
        const SizedBox(width: 12),
        _OptionPlaque(
          label: 'Assistant',
          selected: _activeTab == 1,
          onPressed: () => _selectTab(1),
        ),
      ],
    );
  }

  Widget _portraitColumn(CharacterDraft draft) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        _PlaqueButton(label: 'Randomize Look', onPressed: _randomizeLook),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.center,
          child: _PortraitPanel(draft: draft, roleName: _roleName),
        ),
      ],
    );
  }

  Widget _controlsColumn(CharacterDraft draft, CharacterCustomization look) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionHeading('Portraits'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (int i = 0; i < kPortraitPresets.length; i++)
              _PortraitSwatch(
                preset: kPortraitPresets[i],
                selected: draft.presetIndex == i,
                ageYears: draft.customization.ageYears,
                onPressed: () {
                  setState(() {
                    draft.applyPreset(i);
                  });
                },
              ),
          ],
        ),
        const _SectionHeading('Hairstyle'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final String style in kHairStyles)
              _OptionPlaque(
                label: style,
                selected: look.hairStyle == style,
                onPressed: () {
                  setState(() {
                    look.hairStyle = style;
                  });
                },
              ),
          ],
        ),
        const _SectionHeading('Age'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final option in kAgeOptions)
              _OptionPlaque(
                label: option.label,
                selected: look.ageYears == option.years,
                onPressed: () {
                  setState(() {
                    look.ageYears = option.years;
                  });
                },
              ),
          ],
        ),
        const _SectionHeading('Outfit'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final String outfit in kOutfits)
              _OptionPlaque(
                label: outfit,
                selected: look.outfit == outfit,
                onPressed: () {
                  setState(() {
                    look.outfit = outfit;
                  });
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _nameRow(CharacterDraft draft) {
    final String fieldLabel = _activeTab == 0
        ? 'Broker Name'
        : 'Assistant Name';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                fieldLabel,
                style: brandSerif(
                  fontSize: 14,
                  color: kInkBrown,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 6),
              Semantics(
                label: fieldLabel,
                child: TextField(
                  controller: draft.nameController,
                  textCapitalization: TextCapitalization.words,
                  style: brandSerif(fontSize: 18, color: kInkBrown),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFFBF6E9),
                    hintText: 'Type a name',
                    hintStyle: brandSerif(
                      fontSize: 16,
                      color: kInkBrown.withValues(alpha: 0.75),
                    ),
                    border: const OutlineInputBorder(
                      borderSide: BorderSide(color: kBrassGold, width: 1.5),
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: kBrassGold, width: 1.5),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: kEraGreen, width: 2.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        _PlaqueButton(label: 'Randomize Name', onPressed: _randomizeName),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// The era changeover's design page (Mockup 4 in its successor
// mode, Mockup 6's second half; Decisions 47 and 48).
// ---------------------------------------------------------------------------

/// What the changeover design page hands back to the changeover
/// (lib/era.dart): the successor where the head broker retired,
/// the continuing broker's chosen look where they carry on
/// (only its hair and outfit are read — Decision 40, enforced
/// again at the completion), and the new assistant, always.
class ChangeoverDesignResult {
  const ChangeoverDesignResult({
    this.successor,
    this.continuingLook,
    required this.assistant,
  });

  /// The successor's customization, in successor mode.
  final CharacterCustomization? successor;

  /// The continuing broker's edited look, in continuing mode:
  /// only the hair and the outfit are ever taken from it.
  final CharacterCustomization? continuingLook;

  /// The new era's assistant (Decision 39).
  final CharacterCustomization assistant;
}

/// The character design page as the era changeover opens it
/// (Decision 47: the changeover's single forward button leads
/// here; Decision 48 and Mockup 4's successor mode: where the
/// head broker retires, the broker tab opens on the family
/// descendant, labeled as such, with the page's full machinery
/// standing behind the suggestion). Where the broker carries
/// on, the broker tab offers the per-era change only — hair
/// and outfit (Decisions 38 and 40): the name, the age, and
/// the face stand as the same person, older, and no control on
/// the tab can move them. The assistant tab is a full creation
/// in both modes (Decision 39: a new assistant each era).
/// The forward button walks the tabs in the founding's order
/// and under the founding's readings (Gregory's ruling,
/// Dec 24, 2026) — Next on the broker tab, Done on the
/// assistant — and the page returns its result to the
/// changeover, which seats the new era.
class ChangeoverDesignPage extends StatefulWidget {
  const ChangeoverDesignPage({
    super.key,
    required this.broker,
    required this.brokerRetires,
    required this.descendant,
    required this.descendantPresetIndex,
    required this.newEraFirstYear,
  });

  /// The head broker standing at the turn: the retiring broker
  /// in successor mode, the continuing broker otherwise.
  final OfficeCharacter broker;

  /// Whether the broker retires at this turn (Decision 38).
  final bool brokerRetires;

  /// The family descendant offered first, in successor mode
  /// (Decision 48); null where the broker carries on.
  final CharacterCustomization? descendant;
  final int descendantPresetIndex;

  /// The first year of the era opening: the year the
  /// continuing broker's age is read in.
  final int newEraFirstYear;

  @override
  State<ChangeoverDesignPage> createState() => _ChangeoverDesignPageState();
}

class _ChangeoverDesignPageState extends State<ChangeoverDesignPage> {
  int _activeTab = 0;
  late final CharacterDraft _brokerDraft;
  late final CharacterDraft _assistantDraft;

  @override
  void initState() {
    super.initState();
    final CharacterCustomization standing = widget.broker.customization;
    if (widget.brokerRetires) {
      final CharacterCustomization offered = widget.descendant!;
      _brokerDraft = CharacterDraft(
        presetIndex: widget.descendantPresetIndex,
        name: offered.displayName,
        ageYears: offered.ageYears,
      );
      _brokerDraft.customization.gender = offered.gender;
      _brokerDraft.customization.ethnicBackground = offered.ethnicBackground;
      _brokerDraft.customization.hairStyle = offered.hairStyle;
      _brokerDraft.customization.hairColor = offered.hairColor;
      _brokerDraft.customization.outfit = offered.outfit;
    } else {
      int presetIndex = 0;
      for (int i = 0; i < kPortraitPresets.length; i++) {
        final PortraitPreset preset = kPortraitPresets[i];
        if (preset.ethnicBackground == standing.ethnicBackground &&
            preset.gender == standing.gender) {
          presetIndex = i;
          break;
        }
        if (preset.ethnicBackground == standing.ethnicBackground) {
          presetIndex = i;
        }
      }
      _brokerDraft = CharacterDraft(
        presetIndex: presetIndex,
        name: standing.displayName,
        ageYears: standing.ageYears,
      );
      _brokerDraft.customization.hairStyle = standing.hairStyle;
      _brokerDraft.customization.hairColor = standing.hairColor;
      _brokerDraft.customization.outfit = standing.outfit;
    }
    // The new assistant's first offer is drawn fresh, the
    // founding's way: a preset and a name from the pools, the
    // Young age — every part of it the player's to change.
    final DeterministicRandom rng = DeterministicRandom(seed: entropySeed());
    _assistantDraft = CharacterDraft(
      presetIndex: rng.nextInt(below: kPortraitPresets.length),
      name: '${rng.pick(kFirstNames)} ${rng.pick(kLastNames)}',
      ageYears: 22,
    );
  }

  @override
  void dispose() {
    _brokerDraft.dispose();
    _assistantDraft.dispose();
    super.dispose();
  }

  CharacterDraft get _draft => _activeTab == 0 ? _brokerDraft : _assistantDraft;

  /// The age the portrait draws on this page: a continuing head
  /// broker is drawn at the age the new era opens on — the same
  /// person, older (Decision 38) — though his draft's stored age
  /// stands as founded; every other draft draws at its own age.
  int get _panelAgeYears => (_activeTab == 0 && !widget.brokerRetires)
      ? brokerAgeInYear(widget.broker, widget.newEraFirstYear)
      : _draft.customization.ageYears;

  String get _roleName => _activeTab == 0 ? 'Head Broker' : 'Assistant';

  bool get _fullCreation => _activeTab == 1 || widget.brokerRetires;

  void _randomizeLook() {
    final DeterministicRandom rng = DeterministicRandom(seed: entropySeed());
    final CharacterDraft draft = _draft;
    draft.applyPreset(rng.nextInt(below: kPortraitPresets.length));
    draft.customization.hairStyle = rng.pick(kHairStyles);
    draft.customization.hairColor = rng.pick(kHairColors);
    draft.customization.outfit = rng.pick(kOutfits);
    draft.customization.ageYears = rng.pick(kAgeOptions).years;
    setState(() {});
  }

  void _randomizeName() {
    final DeterministicRandom rng = DeterministicRandom(seed: entropySeed());
    _draft.nameController.text =
        '${rng.pick(kFirstNames)} ${rng.pick(kLastNames)}';
    setState(() {});
  }

  void _syncNames() {
    _brokerDraft.syncName();
    _assistantDraft.syncName();
  }

  void _selectTab(int tab) {
    if (tab == _activeTab) {
      return;
    }
    _syncNames();
    setState(() {
      _activeTab = tab;
    });
  }

  /// The forward button walks the page in the founding's order
  /// and under the founding's readings (Gregory's ruling,
  /// Dec 24, 2026): on the head broker, where the button reads
  /// Next, it steps forward to the assistant creator; on the
  /// assistant, where the button reads Done, it hands the
  /// result back to the changeover.
  void _done() {
    _syncNames();
    if (_activeTab == 0) {
      setState(() {
        _activeTab = 1;
      });
      return;
    }
    Navigator.of(context).pop(
      ChangeoverDesignResult(
        successor: widget.brokerRetires ? _brokerDraft.customization : null,
        continuingLook: widget.brokerRetires
            ? null
            : _brokerDraft.customization,
        assistant: _assistantDraft.customization,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CharacterDraft draft = _draft;
    final CharacterCustomization look = draft.customization;
    final String title;
    if (_activeTab == 1) {
      title = 'Create Your Assistant';
    } else if (widget.brokerRetires) {
      title = 'Create the Successor';
    } else {
      title = 'Your Head Broker, a New Era';
    }
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          title,
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _tabRow(),
                    const SizedBox(height: 8),
                    if (_activeTab == 0 && widget.brokerRetires)
                      _descendantNote(),
                    if (_activeTab == 0 && !widget.brokerRetires)
                      _continuingNote(),
                    LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints box) {
                        final Widget controls = _fullCreation
                            ? _controlsColumn(draft, look)
                            : _continuingControls(look);
                        final Widget portrait = _portraitColumn(draft);
                        if (box.maxWidth >= 900) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(flex: 6, child: controls),
                              const SizedBox(width: 36),
                              Expanded(flex: 4, child: portrait),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            portrait,
                            const SizedBox(height: 12),
                            controls,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 26),
                    if (_fullCreation) _nameRow(draft),
                    if (_fullCreation) const SizedBox(height: 22),
                    Align(
                      alignment: Alignment.centerRight,
                      child: _PlaqueButton(
                        label: _activeTab == 0 ? 'Next' : 'Done',
                        width: 220,
                        onPressed: _done,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabRow() {
    return Row(
      children: <Widget>[
        _OptionPlaque(
          label: 'Head Broker',
          selected: _activeTab == 0,
          onPressed: () => _selectTab(0),
        ),
        const SizedBox(width: 12),
        _OptionPlaque(
          label: 'Assistant',
          selected: _activeTab == 1,
          onPressed: () => _selectTab(1),
        ),
      ],
    );
  }

  /// The descendant's label (Decision 48: the suggestion is
  /// labeled as the family descendant, and it is never an
  /// obligation).
  Widget _descendantNote() {
    final String retiree = widget.broker.customization.displayName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionHeading('The Family Descendant'),
        Text(
          'The first option offered is a family descendant of '
          '$retiree: the same family, the family name, a younger '
          'face. Keep them, adjust them, or randomize and move '
          'on — the choice is yours, and no obligation stands.',
          style: brandSerif(fontSize: 16, color: kInkBrown),
        ),
      ],
    );
  }

  /// The continuing broker's standing facts: the same person,
  /// older, with the per-era change the only movement the tab
  /// allows (Decisions 38 and 40).
  Widget _continuingNote() {
    final CharacterCustomization standing = widget.broker.customization;
    final int age = brokerAgeInYear(widget.broker, widget.newEraFirstYear);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionHeading('The Same Broker, Older'),
        Text(
          '${standing.displayName} carries the firm into the new '
          'era, aged $age in ${widget.newEraFirstYear}. At an era '
          'turn only the hair and the outfit may change: the '
          'name, the age, and the face are the same person, '
          'older.',
          style: brandSerif(fontSize: 16, color: kInkBrown),
        ),
      ],
    );
  }

  Widget _portraitColumn(CharacterDraft draft) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        if (_fullCreation)
          _PlaqueButton(label: 'Randomize Look', onPressed: _randomizeLook),
        if (_fullCreation) const SizedBox(height: 12),
        Align(
          alignment: Alignment.center,
          child: _PortraitPanel(
            draft: draft,
            roleName: _roleName,
            ageYears: _panelAgeYears,
          ),
        ),
      ],
    );
  }

  Widget _controlsColumn(CharacterDraft draft, CharacterCustomization look) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionHeading('Portraits'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (int i = 0; i < kPortraitPresets.length; i++)
              _PortraitSwatch(
                preset: kPortraitPresets[i],
                selected: draft.presetIndex == i,
                ageYears: _panelAgeYears,
                onPressed: () {
                  setState(() {
                    draft.applyPreset(i);
                  });
                },
              ),
          ],
        ),
        const _SectionHeading('Hairstyle'),
        _hairRow(look),
        const _SectionHeading('Age'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final option in kAgeOptions)
              _OptionPlaque(
                label: option.label,
                selected: look.ageYears == option.years,
                onPressed: () {
                  setState(() {
                    look.ageYears = option.years;
                  });
                },
              ),
          ],
        ),
        const _SectionHeading('Outfit'),
        _outfitRow(look),
      ],
    );
  }

  /// The continuing broker's whole control set: the hairstyle
  /// and the outfit, and nothing else (Decision 40).
  Widget _continuingControls(CharacterCustomization look) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionHeading('Hairstyle'),
        _hairRow(look),
        const _SectionHeading('Outfit'),
        _outfitRow(look),
      ],
    );
  }

  Widget _hairRow(CharacterCustomization look) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        for (final String style in kHairStyles)
          _OptionPlaque(
            label: style,
            selected: look.hairStyle == style,
            onPressed: () {
              setState(() {
                look.hairStyle = style;
              });
            },
          ),
      ],
    );
  }

  Widget _outfitRow(CharacterCustomization look) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        for (final String outfit in kOutfits)
          _OptionPlaque(
            label: outfit,
            selected: look.outfit == outfit,
            onPressed: () {
              setState(() {
                look.outfit = outfit;
              });
            },
          ),
      ],
    );
  }

  Widget _nameRow(CharacterDraft draft) {
    final String fieldLabel = _activeTab == 0
        ? 'Broker Name'
        : 'Assistant Name';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                fieldLabel,
                style: brandSerif(
                  fontSize: 14,
                  color: kInkBrown,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 6),
              Semantics(
                label: fieldLabel,
                child: TextField(
                  controller: draft.nameController,
                  textCapitalization: TextCapitalization.words,
                  style: brandSerif(fontSize: 18, color: kInkBrown),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFFBF6E9),
                    hintText: 'Type a name',
                    hintStyle: brandSerif(
                      fontSize: 16,
                      color: kInkBrown.withValues(alpha: 0.75),
                    ),
                    border: const OutlineInputBorder(
                      borderSide: BorderSide(color: kBrassGold, width: 1.5),
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: kBrassGold, width: 1.5),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: kEraGreen, width: 2.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        _PlaqueButton(label: 'Randomize Name', onPressed: _randomizeName),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Step 2 — Firm naming (Mockup 10, v2 form).
// ---------------------------------------------------------------------------

/// The founding flow's second page: name the firm and choose how the
/// firm starts. The suggestions derive from the head broker's last
/// name (Decision 45); the field always accepts a typed name instead.
class FirmNamingPage extends StatefulWidget {
  const FirmNamingPage({super.key, required this.state});

  final FoundingState state;

  @override
  State<FirmNamingPage> createState() => _FirmNamingPageState();
}

class _FirmNamingPageState extends State<FirmNamingPage> {
  FoundingState get _founding => widget.state;

  String get _surname =>
      surnameOf(_founding.brokerDraft.customization.displayName);

  /// Whether each data set's founding pack stands landed,
  /// read from the asset manifest as the page opens (Decision
  /// 136): a set whose pack has not landed still stands to be
  /// chosen, and its card states the standing plainly. A set
  /// stands absent from the map until its reading lands.
  final Map<GameDataSet, bool> _packLanded = <GameDataSet, bool>{};

  @override
  void initState() {
    super.initState();
    _founding.firmNameController.addListener(_onFirmNameChanged);
    for (final GameDataSet set in GameDataSet.values) {
      unawaited(_readPackLanding(set));
    }
  }

  Future<void> _readPackLanding(GameDataSet set) async {
    final bool landed = await dataSetFoundingPackStandsLanded(set);
    if (mounted) {
      setState(() {
        _packLanded[set] = landed;
      });
    }
  }

  @override
  void dispose() {
    _founding.firmNameController.removeListener(_onFirmNameChanged);
    super.dispose();
  }

  void _onFirmNameChanged() {
    setState(() {});
  }

  void _randomizeFirmName() {
    final DeterministicRandom rng = DeterministicRandom(seed: entropySeed());
    final List<String> forms = firmNameFormsFor(_surname);
    String chosen = rng.pick(forms);
    if (chosen == _founding.firmNameController.text && forms.length > 1) {
      chosen = forms[(forms.indexOf(chosen) + 1) % forms.length];
    }
    _founding.firmNameController.text = chosen;
  }

  Future<void> _openOffice() async {
    _founding.brokerDraft.syncName();
    _founding.assistantDraft.syncName();
    // The century the player chose at the head of this page
    // (Decisions 136 and 137): the plaque stands disabled until
    // a set stands chosen, so a set always stands here. The run
    // stands on it from this moment — every load the gate and
    // the game make from here is a reading of the one set.
    final GameDataSet? chosen = _founding.dataSet;
    if (chosen == null) {
      return;
    }
    final GameDataSet dataSet = chosen;
    standOnDataSet(dataSet);
    // A set whose founding pack has not landed yet still stands
    // chosen (Decision 136): the selection is never refused for
    // the pack's sake, and the standing is stated plainly at the
    // door, in the set's own name — no firm opens on data that
    // has not arrived.
    if (!await dataSetFoundingPackStandsLanded(dataSet)) {
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: Text(dataSet.presentationName),
            content: Text(
              'The first pack of the ${dataSet.presentationName} has '
              'not landed yet, so the firm cannot open. The choice '
              'stands, and the century will open when the pack lands.',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Back'),
              ),
            ],
          );
        },
      );
      return;
    }
    final MarketDataPack pack;
    try {
      pack = await loadFoundingPack(dataSet);
    } catch (_) {
      // The engine never stands on invented data: if the bundled
      // pack cannot be read, the firm does not open and the failure
      // is stated plainly.
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('Market Data'),
            content: const Text(
              'The bundled market data could not be loaded, so the '
              'firm cannot open yet.',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Back'),
              ),
            ],
          );
        },
      );
      return;
    }
    // The founding morning opens with its paper (Decision 83), so
    // the news deck is proven here beside the pack, under the same
    // rule: a deck that cannot be read opens no firm, and the
    // failure is stated plainly, in the pack dialog's own form.
    final NewsDeck deck;
    try {
      deck = await loadNewsDeck();
    } catch (_) {
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('The Morning Paper'),
            content: const Text(
              'The bundled news deck could not be loaded, so the '
              'firm cannot open yet.',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Back'),
              ),
            ],
          );
        },
      );
      return;
    }
    // The company descriptions are proven here beside the deck,
    // under the same rule (the company detail build): the file is
    // the dataset line's own deliverable, a file that cannot be
    // read opens no firm, and the failure is stated plainly, in
    // the deck dialog's own form. The pages read the loaded file
    // through its own loader; the gate only proves it.
    try {
      await loadCompanyDescriptions();
    } catch (_) {
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('Company Descriptions'),
            content: const Text(
              'The bundled company descriptions could not be loaded, so the '
              'firm cannot open yet.',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Back'),
              ),
            ],
          );
        },
      );
      return;
    }
    // The client book is proven here beside the descriptions,
    // under the same rule (the clients build): the roster is the
    // research record's own deliverable, the firm's book is
    // seated from it at the founding, and a file that cannot be
    // read opens no firm. The roster itself is kept by its
    // loader for the session the founding builds below.
    final ClientRoster roster;
    try {
      roster = await loadClientRoster();
    } catch (_) {
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('Client Book'),
            content: const Text(
              'The bundled client book could not be loaded, so the '
              'firm cannot open yet.',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Back'),
              ),
            ],
          );
        },
      );
      return;
    }
    // The line banks are proven here beside the roster, under
    // the same rule (the tray build): every word the tray and
    // the assistant speak is drawn from them (Decision 89), the
    // tray is seated from them at the founding, and a file that
    // cannot be read opens no firm. The banks themselves are
    // kept by their loader for the session the founding builds
    // below.
    final LineBanks banks;
    try {
      banks = await loadLineBanks();
    } catch (_) {
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('The Message Tray'),
            content: const Text(
              'The bundled letter banks could not be loaded, so the '
              'firm cannot open yet.',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Back'),
              ),
            ],
          );
        },
      );
      return;
    }
    // The circle roster is proven here beside the banks, under
    // the same rule (the inner circle build, Decisions 84 to
    // 90): the six of the era stand in it as the research
    // record gives them, the circle is seated from it at the
    // founding, and a file that cannot be read opens no firm.
    final CircleRoster circleRoster;
    try {
      circleRoster = await loadCircleRoster();
    } catch (_) {
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('The Inner Circle'),
            content: const Text(
              'The bundled inner circle could not be loaded, so the '
              'firm cannot open yet.',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Back'),
              ),
            ],
          );
        },
      );
      return;
    }
    // The rival roster is proven here under the same rule
    // (the rivals build, Decisions 23 and 88): the pool stands
    // in it as authored, the street is dealt from it at the
    // founding by the player's own count, and a file that
    // cannot be read opens no firm.
    final RivalRoster rivalRoster;
    try {
      rivalRoster = await loadRivalRoster();
    } catch (_) {
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('The Other Houses'),
            content: const Text(
              'The bundled rival houses could not be loaded, so the '
              'firm cannot open yet.',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Back'),
              ),
            ],
          );
        },
      );
      return;
    }
    if (!mounted) {
      return;
    }
    final CharacterDraft broker = _founding.brokerDraft;
    final CharacterDraft assistant = _founding.assistantDraft;
    final GameEngine engine = GameEngine(
      config: GameConfig(
        seed: entropySeed(),
        difficulty: _founding.difficulty,
        rivalCount: _founding.rivalCount,
      ),
      pack: pack,
      headBroker: OfficeCharacter(
        role: CharacterRole.headBroker,
        customization: broker.customization,
        tenureStartYear: 1926,
      ),
      assistant: OfficeCharacter(
        role: CharacterRole.assistant,
        customization: assistant.customization,
        tenureStartYear: 1926,
      ),
    );
    // Gregory's ruling (Dec 7, 2026): the game starts on a day the
    // player can actually trade. The engine's clock opens on
    // January 1, but every company in the pack carries the era-start
    // listing date of January 2, 1926, so a firm founded on the
    // first would face a board that shows prices and refuses every
    // order for a day. The founding therefore takes the game's first
    // step before the office opens: one step at the daily pace —
    // the engine's own step, the same facility event mode advances
    // by — lands the clock on January 2, and the weekly pace, the
    // game's normal speed, is restored before play begins. The step
    // is free of side effects by construction: the firm has just
    // been founded and holds nothing, so the step crosses no
    // corporate action and no delisting (crossings reach held
    // companies only), pays no dividend, draws no random number,
    // and the starter pack carries no event for the clock to pause
    // on. The board then stands live on the opening morning at the
    // baseline prices of December 30, 1925, the latest a broker
    // could have known.
    engine.setGranularity(StepGranularity.daily);
    engine.step();
    engine.setGranularity(StepGranularity.weekly);
    // The founding morning's paper (Decision 83): the items dated
    // on or before the opening day — the deck's first issue, dated
    // the founding day itself — stand ready for the office's first
    // arrival, where they are presented before the office's
    // business, the tour's offer among it.
    final List<NewsItem> openingItems = deck.itemsOnOrBefore(
      engine.clock.currentDate,
    );
    final String typed = _founding.firmNameController.text.trim();
    final String firmName = typed.isNotEmpty
        ? typed
        : firmSuggestionsFor(_surname).first;
    // The office opens under a firm session (lib/saves.dart): the
    // session's founding write puts the firm in the book from its
    // first morning, and the player's autosave cadence keeps it
    // there for the length of the visit. A failed save is stated
    // on this page's messenger, never silent.
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: firmName,
      firmID: newFirmID(),
      services: resolveSaveServices(),
    );
    session.onSaveError = (String message) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    };
    // The firm's century stands with the session (Decisions 136
    // and 137): the set the player chose at the head of this
    // page, written beside the firm's save inside the session's
    // one save chain, named plainly in its own record — so the
    // firm the book restores stands in the century it was
    // founded in, and no restored game ever mixes sets.
    session.dataSet = dataSet;
    // The firm's pack sequence opens on the founding pack
    // (the playthrough fix build): the record the restore
    // will check the firm's saves against, written beside
    // the data set record in the same chain — the founding
    // pack first, and each era's pack appended at its
    // changeover as the engine re-seats on it.
    session.packSequence = <String>[pack.packID];
    // The firm's client book is seated at the founding (the
    // clients build, Decisions 18 and 98): the opening book for
    // the firm's difficulty, seated as of the opening morning,
    // with the turn observer bringing it forward as the engine's
    // mornings come (lib/clients.dart). The founding write that
    // follows carries the book with the firm, inside the one
    // save chain.
    session.clientBook = seedClientBook(
      roster: roster,
      difficulty: _founding.difficulty,
      openedOn: engine.clock.currentDate,
    );
    // The firm's message tray is seated beside the book (the
    // tray build, Decisions 96 and 97): empty at the founding,
    // its schedule seating as the mornings come. The turn
    // observer brings the book forward first and the tray after
    // it — the tray's making reads the book as it stands at the
    // turn's date — ahead of the turn's write, so the state the
    // chain writes already stands at the new morning.
    session.messageTray = seedMessageTray(openedOn: engine.clock.currentDate);
    // The firm's venture book is seated beside the tray (the
    // venture desk build, Decisions 49 to 77): it opens
    // empty at the founding (Gregory's ruling, Dec 24, 2026
    // — the venture opening fix), and the turn observer
    // brings it forward with the circle — its closings
    // called and its stages landed out of firm cash alone —
    // ahead of the era record and the turn's write.
    session.ventures = seedVentureBook(openedOn: engine.clock.currentDate);
    // The firm's New Issues book is seated beside the venture
    // book (the 0.15.x line, Decisions 231 to 240): an empty
    // book at the founding — the desk's population stands in
    // the pack, not in any standing a seating could invent —
    // and the turn observer brings it forward with the
    // venture book, ahead of the era record.
    session.offerings = seedOfferingBook(openedOn: engine.clock.currentDate);
    session.turnObserver = () {
      final ClientBookState? book = session.clientBook;
      if (book != null) {
        reconcileClientBook(book, roster, engine.clock.currentDate);
      }
      // The staffing judgment stands between the book and the
      // tray (the staffing build, Decision 34): the book as it
      // stands at the turn's date — arrivals seated — is
      // judged against the staff's capacity, monthly, before
      // the tray makes its memoranda of the turn, so a
      // standing the strain moved is the standing the tray
      // notes. The household is read as it stands at the call,
      // the founding seating it below before any turn is
      // taken.
      final HouseState? house = session.house;
      if (book != null && house != null) {
        reconcileStaffing(
          house: house,
          book: book,
          roster: roster,
          today: engine.clock.currentDate,
          tray: session.messageTray,
          banks: banks,
          firmSeed: engine.config.seed,
          rivals: session.rivals,
        );
      }
      final MessageTrayState? tray = session.messageTray;
      if (book != null && tray != null) {
        reconcileTray(
          tray: tray,
          book: book,
          roster: roster,
          banks: banks,
          world: TrayWorld(
            firmSeed: engine.config.seed,
            firmName: firmName,
            firmCashCents: engine.firmPortfolio.cashCents,
            pack: pack,
          ),
          today: engine.clock.currentDate,
        );
      }
      // The circle is brought forward after the tray (the
      // inner circle build, Decisions 84 to 90): its
      // reconciliation reads the book as the staffing judgment
      // left it and lays its memoranda in the tray the tray's
      // own reconciliation has just settled — exits, the
      // bankruptcy fall, counsel lapses, the month's judgment,
      // and the introductions' stamps — ahead of the turn's
      // write, in the same discipline as the rest.
      final InnerCircleState? circle = session.circle;
      if (book != null && tray != null && circle != null) {
        reconcileInnerCircle(
          circle: circle,
          circleRoster: circleRoster,
          book: book,
          clientRoster: roster,
          tray: tray,
          banks: banks,
          engine: engine,
          house: session.house,
          bankruptcy: session.bankruptcy,
          today: engine.clock.currentDate,
          rivals: session.rivals,
        );
      }
      // The venture book is brought forward after the circle
      // and ahead of the era record (the venture desk build,
      // Decisions 76 and 77): the closings the turn crossed
      // call their commitments out of firm cash, the stages
      // land on their dates, and their memoranda lay in the
      // tray the tray's own reconciliation has settled — so
      // the era record's baselines read the firm's cash as
      // the ventures left it.
      final VentureBookState? ventureBook = session.ventures;
      if (ventureBook != null) {
        reconcileVentures(
          book: ventureBook,
          engine: engine,
          today: engine.clock.currentDate,
          tray: session.messageTray,
          banks: banks,
          firmSeed: engine.config.seed,
        );
      }
      // The New Issues book is brought forward with the
      // venture book and ahead of the era record (the 0.15.x
      // line): the withdrawals the turn crossed return their
      // takings entire, the roster takings seat on their
      // first-trading mornings, and the off-roster stages
      // land — each movement in the purse that took it, the
      // firm's or the client's own, and no movement crossing
      // the wall between them.
      final OfferingBookState? offeringBook = session.offerings;
      if (offeringBook != null) {
        reconcileOfferings(
          book: offeringBook,
          engine: engine,
          clientBook: session.clientBook,
          today: engine.clock.currentDate,
          tray: session.messageTray,
          banks: banks,
          firmSeed: engine.config.seed,
        );
      }
      // The era record is brought forward last of all (the
      // era report card build): its baselines extend to the
      // accounts and members the morning settled, and a clock
      // standing in a later era sets the changeover standing,
      // ahead of the turn's write, in the same discipline as
      // the rest.
      final EraState? era = session.era;
      if (era != null) {
        reconcileEraState(era: era, engine: engine, book: book, circle: circle);
      }
    };
    // The firm's house is seated beside the tray (the house
    // economics build, Decisions 93 and 95): the roster holds
    // the head broker alone, named for the founding character,
    // the payroll anchor stands on the founding morning, and
    // no fixture stands in the office yet. The turn settler
    // stands ahead of the turn observer (lib/saves.dart), so
    // the settlement's money has moved out of firm cash before
    // the book and the tray state a figure for the turn, and
    // the founding write that follows carries the household
    // with the firm, inside the one save chain.
    session.house = seedHouseState(
      openedOn: engine.clock.currentDate,
      headBrokerName: engine.headBroker.customization.displayName,
    );
    session.turnSettler = () {
      final HouseState? house = session.house;
      if (house != null) {
        settleHousePayroll(
          engine: engine,
          house: house,
          today: engine.clock.currentDate,
          tray: session.messageTray,
          banks: banks,
          firmSeed: engine.config.seed,
        );
        // The fixture leases settle after the payroll in the
        // same chain (the era's order: wages before rent), on
        // their monthly cadence (lib/house.dart).
        settleFixtureLeases(
          engine: engine,
          house: house,
          today: engine.clock.currentDate,
          tray: session.messageTray,
          banks: banks,
          firmSeed: engine.config.seed,
        );
      }
      // The client accounts settle in the same chain (the
      // playthrough fix build): the dividends and delisting
      // resolutions of the accounts' own holdings over the
      // mornings since the book's anchor credit the accounts
      // — client money, in the clients' names — and the
      // circle's accounts settle over the same interval.
      final ClientBookState? standingBook = session.clientBook;
      if (standingBook != null) {
        final ({GameDate from, GameDate through})? settled =
            settleClientBookAccounts(
              engine: engine,
              book: standingBook,
              roster: roster,
              today: engine.clock.currentDate,
            );
        final InnerCircleState? standingCircle = session.circle;
        if (settled != null && standingCircle != null) {
          settleCircleAccounts(
            engine: engine,
            circle: standingCircle,
            circleRoster: circleRoster,
            from: settled.from,
            through: settled.through,
          );
        }
      }
    };
    // The firm's bankruptcy record is seated beside the
    // household (the bankruptcy build, Decision 8 and Mockup
    // 18): a new firm has never fallen, and its judge reads
    // each settlement the settler makes — after the settler
    // and ahead of the observer and the write, in the turn's
    // own chain (lib/saves.dart) — so a judgment it records
    // stands in the state the turn writes.
    session.bankruptcy = BankruptcyState(
      businessBeganOn: engine.clock.currentDate,
    );
    wireBankruptcyJudge(session, banks);
    // The firm's inner circle is seated beside the bankruptcy
    // record (the inner circle build, Decisions 84 to 90): no
    // member met and no introduction pending at the founding —
    // the circle is won in play, by standing and by
    // introduction — and the turn observer above brings it
    // forward with the book and the tray as the mornings come.
    // The founding write that follows carries the circle with
    // the firm, inside the one save chain.
    session.circle = seedInnerCircle(openedOn: engine.clock.currentDate);
    // The firm's era record is seated beside the circle (the
    // era report card build): Era 1 opens on the founding
    // morning with the firm's figures as they stand, the book
    // and the circle snapshotted as the baselines the card
    // reads then-and-now against, and the founding write that
    // follows carries the record with the firm, inside the one
    // save chain.
    session.era = seedEraState(
      engine: engine,
      openedOn: engine.clock.currentDate,
      book: session.clientBook,
      circle: session.circle,
    );
    // The firm's street is seated beside the era record (the
    // rivals build, Decisions 23 and 88): the houses the
    // player's own count calls for, dealt from the roster by
    // the run's seed, so the same seed seats the same street
    // on every device. The founding write that follows carries
    // the street with the firm, inside the one save chain, and
    // the turn observer above names its houses where neglect
    // sends business to them.
    session.rivals = seatRivals(
      roster: rivalRoster,
      firmSeed: engine.config.seed,
      count: engine.config.rivalCount,
      seatedOn: engine.clock.currentDate,
    );
    // The founding is where the assistant tour begins
    // (lib/tutorial.dart): a newly founded firm is offered the
    // guided first trade at its first office arrival. The tour is
    // created here, beside the session, and rides the visit; the
    // restore route builds its own tour against the restored
    // engine, and the records decide what stands in its office —
    // a settled firm is never approached, an unfinished walk is
    // offered its quiet resume, and a firm never toured is
    // offered the walk itself. Its records read runs alongside
    // the opening, the way the session's founding write does —
    // no player waits on a disk for the office.
    final AssistantTour tour = AssistantTour(
      engine: engine,
      firmID: session.firmID,
      services: session.services,
    );
    unawaited(tour.load());
    // The office opens at once; the session opens alongside it.
    // Its founding write lands as the store answers — a breath on
    // a real device — and no player waits on a disk to see the
    // office. Until the session's cadence read lands, the cadence
    // stands at Each Turn, the shipped standard.
    unawaited(session.open());
    // A plain push, so the office's back step returns here, to the
    // firm naming step, with every entry as the player left it; the
    // chain steps back one page at a time to the title screen. The
    // push is awaited: when the office closes, the session closes
    // with it, and its closing write lands where the cadence
    // calls for one.
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return OfficePage(
            session: session,
            tour: tour,
            openingItems: openingItems,
          );
        },
      ),
    );
    await session.close();
  }

  @override
  Widget build(BuildContext context) {
    final CharacterDraft broker = _founding.brokerDraft;
    final List<String> suggestions = firmSuggestionsFor(_surname);
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'Found Your Firm',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(
                        'Choose Your Century',
                        style: brandSerif(
                          fontSize: 24,
                          color: kBrandNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final GameDataSet set in GameDataSet.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _DataSetCard(
                          dataSet: set,
                          selected: _founding.dataSet == set,
                          packLanded: _packLanded[set],
                          // A set that does not stand to be
                          // chosen (Gregory's ruling, Dec 24,
                          // 2026) carries no press at all: its
                          // card stands disabled, and the
                          // choice can never stand on it.
                          onPressed: set.standsToBeChosen
                              ? () {
                                  setState(() {
                                    _founding.dataSet = set;
                                  });
                                }
                              : null,
                        ),
                      ),
                    const SizedBox(height: 14),
                    _brokerCard(broker),
                    const SizedBox(height: 26),
                    Semantics(
                      header: true,
                      child: Text(
                        'Name Your Firm',
                        style: brandSerif(
                          fontSize: 24,
                          color: kBrandNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Semantics(
                      label: 'Firm Name',
                      child: TextField(
                        controller: _founding.firmNameController,
                        textCapitalization: TextCapitalization.words,
                        style: brandSerif(fontSize: 19, color: kInkBrown),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFFBF6E9),
                          hintText: 'Type a firm name',
                          hintStyle: brandSerif(
                            fontSize: 16,
                            color: kInkBrown.withValues(alpha: 0.75),
                          ),
                          border: const OutlineInputBorder(
                            borderSide: BorderSide(
                              color: kBrassGold,
                              width: 1.5,
                            ),
                          ),
                          enabledBorder: const OutlineInputBorder(
                            borderSide: BorderSide(
                              color: kBrassGold,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderSide: BorderSide(
                              color: kEraGreen,
                              width: 2.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: <Widget>[
                        for (final String suggestion in suggestions)
                          _OptionPlaque(
                            label: suggestion,
                            selected:
                                _founding.firmNameController.text.trim() ==
                                suggestion,
                            onPressed: () {
                              _founding.firmNameController.text = suggestion;
                            },
                          ),
                        _PlaqueButton(
                          label: 'Randomize Name',
                          onPressed: _randomizeFirmName,
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    Semantics(
                      header: true,
                      child: Text(
                        'Choose How You Start',
                        style: brandSerif(
                          fontSize: 24,
                          color: kBrandNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final Difficulty difficulty in Difficulty.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _DifficultyCard(
                          difficulty: difficulty,
                          selected: _founding.difficulty == difficulty,
                          onPressed: () {
                            setState(() {
                              _founding.difficulty = difficulty;
                            });
                          },
                        ),
                      ),
                    const SizedBox(height: 10),
                    Text(
                      'Your firm is the character — it can outlive every '
                      'broker who runs it, from 1926 to 2026, and you can '
                      'rename it as the generations change.',
                      textAlign: TextAlign.center,
                      style: brandSerif(
                        fontSize: 15,
                        color: kInkBrown.withValues(alpha: 0.85),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Semantics(
                      header: true,
                      child: Text(
                        'The Other Houses',
                        style: brandSerif(
                          fontSize: 24,
                          color: kBrandNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Other houses stand on the street, and business '
                      'the firm neglects may go to them. Choose how '
                      'many stand against you — none at all, or up to '
                      'ten. The choice stands for the run.',
                      textAlign: TextAlign.center,
                      style: brandSerif(
                        fontSize: 15,
                        color: kInkBrown.withValues(alpha: 0.85),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: <Widget>[
                        for (int count = 0; count <= kMaxRivalHouses; count++)
                          _OptionPlaque(
                            label: count == 0 ? 'None' : '$count',
                            selected: _founding.rivalCount == count,
                            onPressed: () {
                              setState(() {
                                _founding.rivalCount = count;
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    if (_founding.dataSet == null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          'The office opens once a century stands chosen.',
                          textAlign: TextAlign.center,
                          style: brandSerif(
                            fontSize: 15,
                            color: kInkBrown.withValues(alpha: 0.85),
                            height: 1.5,
                          ),
                        ),
                      ),
                    _PlaqueButton(
                      label: 'Open the Office',
                      onPressed: _founding.dataSet == null ? null : _openOffice,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _brokerCard(CharacterDraft broker) {
    final CharacterCustomization look = broker.customization;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: kBrassGold, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: <Widget>[
          Semantics(
            image: true,
            label: 'Portrait of the Head Broker',
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: CustomPaint(
                  size: const Size(64, 76),
                  painter: _PortraitPainter(
                    skinTone: broker.preset.skinTone,
                    hairColor: hairColorValue(look.hairColor),
                    hairStyle: look.hairStyle,
                    outfit: look.outfit,
                    glasses: broker.preset.glasses,
                    faceShape: broker.preset.faceShape,
                    mustache: broker.preset.mustache,
                    ageYears: look.ageYears,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Your Head Broker —',
                  style: brandSerif(
                    fontSize: 16,
                    color: kInkBrown.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  look.displayName,
                  style: brandSerif(
                    fontSize: 22,
                    color: kBrandNavy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One difficulty card of Mockup 10: the tier name, the starting
/// capital read from the engine's Difficulty, and the tier's own
/// lines from the approved drawing.
class _DifficultyCard extends StatelessWidget {
  const _DifficultyCard({
    required this.difficulty,
    required this.selected,
    required this.onPressed,
  });

  final Difficulty difficulty;
  final bool selected;
  final VoidCallback onPressed;

  String get _title {
    switch (difficulty) {
      case Difficulty.classroom:
        return 'Classroom';
      case Difficulty.standard:
        return 'Standard';
      case Difficulty.hardcore:
        return 'Hardcore';
    }
  }

  List<String> get _lines {
    switch (difficulty) {
      case Difficulty.classroom:
        return const <String>[
          'Extra guidance from your assistant',
          'Made for learning',
        ];
      case Difficulty.standard:
        return const <String>['The full brokerage experience'];
      case Difficulty.hardcore:
        return const <String>['No safety net', 'For seasoned players'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final String startLine =
        'Start with ${formatCents(difficulty.startingCapitalCents)}';
    final String semanticsLabel = '$_title. $startLine. ${_lines.join('. ')}.';
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: ElevatedButton(
          onPressed: onPressed,
          style: housePlaqueStyle(
            backgroundColor: kPaperCream,
            foregroundColor: kInkBrown,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            restingSide: BorderSide(
              color: kBrassGold,
              width: selected ? 3 : 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _title,
                      style: brandSerif(
                        fontSize: 21,
                        color: kBrandNavy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      startLine,
                      style: brandSerif(fontSize: 16, color: kInkBrown),
                    ),
                    for (final String line in _lines)
                      Text(
                        line,
                        style: brandSerif(
                          fontSize: 15,
                          color: kInkBrown.withValues(alpha: 0.75),
                          height: 1.4,
                        ),
                      ),
                  ],
                ),
              ),
              if (selected) const _CheckDot(),
            ],
          ),
        ),
      ),
    );
  }
}

/// One data set card of the founding page's head (Decisions 136
/// and 137): the set's own name, in Gregory's exact words, and
/// the one plain sentence that says what the set is, in the
/// difficulty card's dress. A set whose founding pack has not
/// landed yet states the standing plainly on its card, and
/// stands to be chosen all the same — the choice is never
/// refused for the pack's sake; the gate states the standing
/// again at the door, and no firm opens until the pack lands.
///
/// A set that does not stand to be chosen (Gregory's ruling,
/// Dec 24, 2026) stands in the same dress with its standing
/// stated on its card — coming soon, plainly, as a fact of
/// the game — and its plaque carries no press: named and
/// visible, and not selectable, while the set itself and
/// every firm standing on it stand exactly as built.
class _DataSetCard extends StatelessWidget {
  const _DataSetCard({
    required this.dataSet,
    required this.selected,
    required this.packLanded,
    required this.onPressed,
  });

  final GameDataSet dataSet;
  final bool selected;

  /// Whether the set's founding pack stands landed, or null
  /// while the manifest reading is still in flight: the card
  /// states nothing about the pack until the reading lands.
  /// A set that does not stand to be chosen states its coming
  /// soon standing instead — the pack's standing is not the
  /// card's news where the set itself has not arrived.
  final bool? packLanded;

  /// The card's press, or null where the set does not stand
  /// to be chosen: the plaque stands disabled, and no taking
  /// of it can stand.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool comingSoon = !dataSet.standsToBeChosen;
    final bool notLanded = !comingSoon && packLanded == false;
    final String semanticsLabel =
        '${dataSet.presentationName}. ${dataSet.foundingSentence}'
        '${comingSoon ? ' Coming soon.' : ''}'
        '${notLanded ? ' Its first pack has not landed yet.' : ''}';
    return Semantics(
      button: true,
      enabled: !comingSoon,
      selected: selected,
      label: semanticsLabel,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: ElevatedButton(
          onPressed: onPressed,
          style: housePlaqueStyle(
            backgroundColor: kPaperCream,
            foregroundColor: kInkBrown,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            restingSide: BorderSide(
              color: kBrassGold,
              width: selected ? 3 : 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      dataSet.presentationName,
                      style: brandSerif(
                        fontSize: 21,
                        color: kBrandNavy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dataSet.foundingSentence,
                      style: brandSerif(
                        fontSize: 15,
                        color: kInkBrown.withValues(alpha: 0.75),
                        height: 1.4,
                      ),
                    ),
                    if (comingSoon)
                      Text(
                        'Coming soon.',
                        style: brandSerif(
                          fontSize: 15,
                          color: kInkBrown.withValues(alpha: 0.75),
                          height: 1.4,
                        ),
                      ),
                    if (notLanded)
                      Text(
                        'Its first pack has not landed yet.',
                        style: brandSerif(
                          fontSize: 15,
                          color: kInkBrown.withValues(alpha: 0.75),
                          height: 1.4,
                        ),
                      ),
                  ],
                ),
              ),
              if (selected) const _CheckDot(),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 3 — The office.
// ---------------------------------------------------------------------------

/// The office: one open firm, standing at its in-game date with
/// its capital in hand — a firm the founding flow created, or one
/// restored from the book by Continue or Your Firms. Its figures
/// are read from the engine itself — firm, broker, date, and cash —
/// and it carries the two working doors, the Trading Floor and Your
/// Portfolio. Both doors hand the page they open the same firm
/// session; when the player steps back, the office reads the engine
/// again, so its figures never stand behind the state of play.
///
/// Beneath the Market Data line stands the shared Advance control
/// (lib/advance.dart, Decision 82): the turning of the week lives
/// here as it lives on the floor, and a step taken here refreshes
/// the office's own figures — its month line and its cash — and
/// fires the session's turn hook like any step. The assistant's
/// plaque keeps its place above the doors, clear of the control;
/// the walk's advance lesson still waits on the Trading Floor, as
/// it was built.
///
/// A firm the founding flow created also carries its assistant
/// tour (lib/tutorial.dart): the assistant's plaque stands above
/// the doors — the offer at the first arrival, and the walk's
/// office lines as it proceeds — and both doors hand the tour to
/// the pages they open, as they hand the session. A restored firm
/// carries a tour of its own, built by the restore route: a
/// settled firm's office stands exactly as it did before the tour
/// was built, an unfinished walk's office carries the quiet
/// resume offer above the doors, and a firm never toured is
/// offered the walk itself there.
class OfficePage extends StatefulWidget {
  const OfficePage({
    super.key,
    required this.session,
    this.tour,
    this.openingItems = const <NewsItem>[],
  });

  /// The open firm's session: the engine, the name, and the saving
  /// that stands behind both (lib/saves.dart).
  final FirmSession session;

  /// The firm's assistant tour, where one stands — a founding
  /// carries one, and a restore carries its own, built by the
  /// restore route from the tour's records.
  final AssistantTour? tour;

  /// The founding morning's paper (Decision 83): the news items
  /// dated on or before the firm's opening day, presented once at
  /// the office's first arrival, before the office's business —
  /// the tour's offer stands beneath the paper and is met when it
  /// is dismissed. A founding carries the deck's opening items; a
  /// restore carries none, and its office opens directly, as it
  /// always has: the paper is a step event, not a state, and no
  /// paper is rebuilt for dates already passed.
  final List<NewsItem> openingItems;

  GameEngine get engine => session.engine;
  String get firmName => session.firmName;

  @override
  State<OfficePage> createState() => _OfficePageState();
}

class _OfficePageState extends State<OfficePage> {
  FirmSession get _session => widget.session;

  /// The founding morning's paper stands presented: it is shown
  /// once, at the first arrival, and never again for this visit.
  bool _openingPaperPresented = false;

  /// The handle by which the room's clock and calendar take
  /// the standing Advance control's own step (Mockup 20,
  /// Decision 82): the control below the room registers its
  /// advance here, and the clock door fires it — one step
  /// machinery, two doors to it.
  final AdvanceHandle _advanceHandle = AdvanceHandle();

  @override
  void initState() {
    super.initState();
    // While the office is the firm's front door, its save failures
    // are stated here.
    _session.onSaveError = (String message) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    };
    // A judgment that stands as the office opens — the firm
    // was restored with its bankruptcy unchosen — is
    // presented as the office's first frame lands (the
    // bankruptcy build, Mockup 18): time has stopped, and the
    // choice is the only way forward. The standing check
    // presents nothing where no judgment stands.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(() async {
          await presentBankruptcy(context, _session);
          // A changeover that stands as the office opens —
          // the firm was restored across an era boundary, or
          // the bankruptcy above was the first of two stops —
          // is presented after it (the era report card build):
          // the era has turned, and the changeover is the only
          // way forward. The standing check presents nothing
          // where no changeover stands.
          if (mounted) {
            await presentChangeover(context, _session);
          }
          // Either stop may have moved the firm's standing —
          // a judgment resolved, an era turned, a new head
          // broker and assistant seated: the office's lines
          // read the engine again, the Advance control's own
          // refresh on its hosts' behalf.
          if (mounted) {
            setState(() {});
          }
        }());
      }
    });
    // The founding morning opens with its paper (Decision 83):
    // where the founding brought opening items, they are
    // presented over the office as its first frame lands, before
    // the office's business — the tour's offer among it, standing
    // beneath the paper to be met on its dismissal.
    if (widget.openingItems.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _openingPaperPresented) {
          return;
        }
        _openingPaperPresented = true;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) {
              return NewspaperPage(
                items: widget.openingItems,
                date: widget.engine.clock.currentDate,
                pack: widget.engine.pack,
                dismissalLabel: 'Back to Office',
                session: widget.session,
              );
            },
          ),
        );
      });
    }
  }

  Future<void> _openTradingFloor() async {
    // The walk's first step is this door: stepping through it is
    // the action the tour is waiting on, where a tour stands.
    widget.tour?.noteFloorOpened();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return TradingFloorPage(session: _session, tour: widget.tour);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openPortfolio() async {
    // Opening the portfolio is the walk's step after the first
    // fill, and stepping back from it is the step after that;
    // both are noted where a tour stands.
    widget.tour?.notePortfolioOpened();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return PortfolioPage(session: _session, tour: widget.tour);
        },
      ),
    );
    widget.tour?.notePortfolioReturned();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openClients() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return ClientBookPage(session: _session);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openEraReportCard() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return EraReportCardPage(session: _session);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openCircle() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return InnerCirclePage(session: _session);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openRivals() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return RivalsPage(session: _session);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openFixtures() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return FixturesPage(session: _session);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openVentureDesk() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return VentureDeskPage(session: _session);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openVentureLedger() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return VentureLedgerPage(session: _session);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openNewIssuesDesk() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return NewIssuesDeskPage(session: _session);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openEncyclopediaContents() async {
    await ensureEncyclopediaBookLoaded();
    if (!mounted) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return EncyclopediaContentsPage(
            date: _session.engine.clock.currentDate,
          );
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openStaffing() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return StaffingPage(session: _session);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openTray() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return MessageTrayPage(session: _session);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openConversation() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return AssistantConversationPage(session: _session);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  /// The morning paper, opened at the desk (Mockup 20): the
  /// issue standing on the desk is the latest the house has
  /// printed — the edition the last step that crossed news
  /// laid down, or the founding morning's edition before any
  /// step. The step machinery prints an issue as it lands;
  /// this door reads the same deck by the same crossing rule,
  /// walking back landing by landing at the clock's standing
  /// pace from the standing date to the latest landing whose
  /// crossing was not empty. A pace changed since the steps
  /// were taken makes the walk an approximation of the printed
  /// run — the door is a reading of the house's paper, never a
  /// mechanic — and the founding edition is its floor: in
  /// Era 1 an issue always stands, because the founding
  /// morning printed one.
  Future<void> _openNewspaper() async {
    final GameEngine engine = widget.engine;
    final GameDate today = engine.clock.currentDate;
    List<NewsItem> items = const <NewsItem>[];
    GameDate issueDate = today;
    try {
      final NewsDeck deck = await loadNewsDeck();
      if (engine.clock.stepIndex == 0) {
        items = deck.itemsOnOrBefore(today);
      } else {
        GameDate landing = today;
        for (int i = 0; i < engine.clock.stepIndex; i++) {
          final GameDate previous = _previousLanding(
            landing,
            engine.clock.granularity,
          );
          final List<NewsItem> crossed = deck.itemsCrossed(previous, landing);
          if (crossed.isNotEmpty) {
            items = crossed;
            issueDate = landing;
            break;
          }
          landing = previous;
        }
        if (items.isEmpty) {
          items = deck.itemsOnOrBefore(today);
          issueDate = today;
        }
      }
    } catch (_) {
      items = const <NewsItem>[];
    }
    if (!mounted) {
      return;
    }
    if (items.isEmpty) {
      // No issue stands to open — stated plainly rather than
      // printing an empty paper, which the house never does.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No paper stands on the desk this morning.'),
        ),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return NewspaperPage(
            items: items,
            date: issueDate,
            pack: engine.pack,
            dismissalLabel: 'Back to Office',
            session: _session,
          );
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  /// The desk's drawer bank (Mockup 20, the door ruling):
  /// Settings lives inside the desk, reached from the office
  /// as from the title screen — the one page, in its own file
  /// since this build (lib/settings.dart).
  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return const SettingsPage();
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  /// The office door (Mockup 20, the Exit Door Ruling): the
  /// door offers BOTH exits at its use — Save and Quit to Menu,
  /// and Quit to Menu without saving — and the player chooses
  /// at the door each time. Staying stands as the third plaque,
  /// the way back into the room.
  /// The Trans-Lux screen's two lines of print: the tape's
  /// stream as the screen shows it — the names the tape has
  /// printed, with their printed prices, in the pack's order,
  /// read at the printed tape's date (lib/technology.dart), so
  /// the screen never shows a price the tape has not reached.
  /// Between prints the screen stands at the last one; the
  /// room reads the standing morning's tape whole.
  List<String> _screenLines(GameEngine engine) {
    final List<String> prints = <String>[];
    for (final Company company in engine.pack.companies) {
      final PricePoint? point = tapePriceOf(
        engine: engine,
        companyID: company.id,
        house: _session.house,
      );
      if (point != null) {
        prints.add(
          '${company.eraAbbreviation ?? company.name} '
          '${point.closeEighths.displayString}',
        );
      }
    }
    if (prints.isEmpty) {
      return const <String>['', ''];
    }
    final int split = (prints.length + 1) ~/ 2;
    return <String>[
      prints.sublist(0, split).join('   '),
      prints.sublist(split).join('   '),
    ];
  }

  /// Opens one desk drawer's egg (ruled Dec 12, 2026): the
  /// drawer's own small hidden surprise, stated in a card in
  /// the exit card's dress, and closed by its own plaque. The
  /// eggs move nothing and charge nothing; the drawer can be
  /// opened again as often as the player likes.
  Future<void> _openDrawerEgg(int index) async {
    final DrawerEgg egg = kDrawerEggs[index];
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          key: const ValueKey<String>('drawer-egg-dialog'),
          backgroundColor: kPaperCream,
          title: Text(
            egg.title,
            style: brandSerif(
              fontSize: 22,
              color: kBrandNavy,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                egg.body,
                style: brandSerif(
                  fontSize: 15.5,
                  color: kInkBrown,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              _PlaqueButton(
                label: 'Close the Drawer',
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _presentExit() async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: kPaperCream,
          title: Text(
            'Leave the Office',
            style: brandSerif(
              fontSize: 22,
              color: kBrandNavy,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Save and Quit to Menu writes the firm exactly '
                'as it stands. Quit to Menu leaves without '
                'writing: play since the last save is discarded.',
                style: brandSerif(
                  fontSize: 15.5,
                  color: kInkBrown,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              _PlaqueButton(
                label: 'Save and Quit to Menu',
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  unawaited(_exitSaveAndQuit());
                },
              ),
              const SizedBox(height: 12),
              _PlaqueButton(
                label: 'Quit to Menu',
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _exitQuitWithoutSaving();
                },
              ),
              const SizedBox(height: 12),
              _PlaqueButton(
                label: 'Stay in the Office',
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Save and Quit to Menu: the firm's standing is written
  /// through the session's own chain, whatever the cadence —
  /// the explicit save the door promises — and the route
  /// returns to the title screen, the game's menu. The closing
  /// that follows in the caller's hands writes nothing the
  /// save has not already written.
  Future<void> _exitSaveAndQuit() async {
    await _session.saveNow();
    if (!mounted) {
      return;
    }
    Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
  }

  /// Quit to Menu without saving: the session is discarded
  /// first, so neither the closing that follows in the
  /// caller's hands nor any write still standing in its chain
  /// lands after the choice — the book keeps the last save
  /// the player could see, as the ruling states.
  void _exitQuitWithoutSaving() {
    _session.discard();
    Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final GameEngine engine = widget.engine;
    final String firmName = widget.firmName;
    final GameDate date = engine.clock.currentDate;
    final int unread = widget.session.messageTray?.unreadCount ?? 0;
    // The painted frame (Decision 260): where the founding
    // room stands in its painted form, the frame carries a
    // foot rail with the firm's four standing facts, and the
    // record column below the room leaves those facts to the
    // rail — each fact stands once on the page. The rail
    // stands only where the house stands, as every founded
    // session carries one from its founding.
    final bool paintedFrame =
        _session.house != null &&
        paintedFoundingRoomStanding(date: date, house: _session.house);
    final _RailFacts? railFacts = paintedFrame
        ? (
            headBroker: engine.headBroker.customization.displayName,
            assistant:
                '${engine.assistant.customization.displayName}, '
                '${assistantRoleTitle(forYear: date.year)}',
            difficulty: postureWord(engine.config.difficulty),
            brokerPay:
                '${formatCents(brokerPayRuleOn(date).weeklySalaryCents)} '
                'a Week',
          )
        : null;
    return Scaffold(
      backgroundColor: kPaperCream,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // The room itself (Mockup 20): the office drawn
              // as a room, its furniture the doors, under the
              // standing window frame of the mockups. It takes
              // the wide measure; the office's record below
              // keeps the narrower one it has always kept.
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1060),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                    child: _OfficeRoom(
                      firmName: firmName,
                      date: date,
                      paintedStanding: paintedFrame,
                      railFacts: railFacts,
                      cashCents: engine.firmPortfolio.cashCents,
                      assistantLook: engine.assistant.customization,
                      assistantAgeYears: brokerAgeInYear(
                        engine.assistant,
                        date.year,
                      ),
                      unreadCount: unread,
                      // The room's technology standing
                      // (the technology pass): the board's
                      // chalk under the board law, the
                      // screen's print, and which machines
                      // stand in the room.
                      boardEntries: quotationsBoardEntries(
                        engine: engine,
                        house: _session.house,
                      ),
                      screenLines: _screenLines(engine),
                      transLuxStanding: transLuxStanding(_session.house),
                      blackBoxStanding: blackBoxStanding(_session.house),
                      radioStanding: radioStanding(_session.house),
                      televisionStanding: televisionStanding(_session.house),
                      workstationCount: workstationCount(_session.house),
                      readingMachineStanding: readingMachineStanding(
                        _session.house,
                      ),
                      onDrawerEgg: (int index) {
                        unawaited(_openDrawerEgg(index));
                      },
                      onExit: () {
                        unawaited(_presentExit());
                      },
                      onTradingFloor: () {
                        unawaited(_openTradingFloor());
                      },
                      onNewspaper: () {
                        unawaited(_openNewspaper());
                      },
                      onMessages: () {
                        unawaited(_openTray());
                      },
                      onPortfolio: () {
                        unawaited(_openPortfolio());
                      },
                      onClientBook: () {
                        unawaited(_openClients());
                      },
                      onAssistant: () {
                        unawaited(_openConversation());
                      },
                      onStaffing: () {
                        unawaited(_openStaffing());
                      },
                      onAdvance: () {
                        _advanceHandle.advance();
                      },
                      onSettings: () {
                        unawaited(_openSettings());
                      },
                    ),
                  ),
                ),
              ),
              // The office's record, in the measure and dress it
              // has always kept: the month line, the standing
              // lines, the posture's terms, the Advance control,
              // the tour's plaque where one stands, and the
              // doors that are not furniture of the room — the
              // Inner Circle, the Other Houses, the Era Report
              // Card, the Fixture Catalog, the Venture Desk,
              // and the Venture Ledger.
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          formatMonthYear(date),
                          textAlign: TextAlign.center,
                          style: brandSerif(
                            fontSize: 17,
                            color: kInkBrown,
                            letterSpacing: 3,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          height: 2,
                          color: kBrassGold.withValues(alpha: 0.8),
                        ),
                        const SizedBox(height: 24),
                        // Where the painted frame stands, the
                        // head broker, the assistant, and the
                        // difficulty stand in the frame's foot
                        // rail (Decision 260), and the column
                        // leaves them to it — each fact once.
                        if (!paintedFrame) ...<Widget>[
                          _OfficeLine(
                            label: 'Head Broker',
                            value: engine.headBroker.customization.displayName,
                          ),
                          _OfficeLine(
                            label: 'Assistant',
                            value:
                                '${engine.assistant.customization.displayName}, '
                                '${assistantRoleTitle(forYear: date.year)}',
                          ),
                          // The posture the firm was founded under
                          // (Decisions 11 and 18) stands with the
                          // firm's standing facts, and its terms are
                          // stated under the lines below, where a
                          // player looking for them — or for a way to
                          // change them — would look.
                          _OfficeLine(
                            label: 'Difficulty',
                            value: postureWord(engine.config.difficulty),
                          ),
                        ],
                        _OfficeLine(
                          label: 'Firm Cash',
                          value: formatCents(engine.firmPortfolio.cashCents),
                        ),
                        // The house's standing stands with the firm's
                        // money (Decisions 93 and 95): what the
                        // brokers cost and draw, and what the office
                        // holds — the two facts a client calling at
                        // the office sees standing behind the firm.
                        if (_session.house != null) ...<Widget>[
                          // The broker pay's short form stands in
                          // the painted frame's rail; its full
                          // statement stands here in the column as
                          // a statement of the house's terms, its
                          // label left to the rail (Decision 260).
                          if (paintedFrame)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Text(
                                brokerPayOfficeLine(_session.house!, date),
                                style: brandSerif(
                                  fontSize: 15,
                                  color: kInkBrown.withValues(alpha: 0.85),
                                  height: 1.5,
                                ),
                              ),
                            )
                          else
                            _OfficeLine(
                              label: 'Broker Pay',
                              value: brokerPayOfficeLine(_session.house!, date),
                            ),
                          _OfficeLine(
                            label: 'Ticker Service',
                            value: tickerServiceOfficeLine(_session.house!),
                          ),
                          _OfficeLine(
                            label: 'Office Fixtures',
                            value: officeFixturesOfficeLine(_session.house!),
                          ),
                        ],
                        if (_session.era != null)
                          _OfficeLine(
                            label: 'Era',
                            value:
                                'Era ${_session.era!.eraIndex} — '
                                '${_session.era!.span.yearsLabel}',
                          ),
                        _OfficeLine(
                          label: 'Market Data',
                          value: marketDataSummary(engine.pack),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          postureOfficeStatement(engine.config.difficulty),
                          style: brandSerif(
                            fontSize: 15,
                            color: kInkBrown.withValues(alpha: 0.85),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),
                        AdvanceControl(
                          session: _session,
                          handle: _advanceHandle,
                          onChanged: () {
                            // A step taken here moved the firm's
                            // standing: the month line and the cash
                            // read the engine again.
                            if (mounted) {
                              setState(() {});
                            }
                          },
                        ),
                        const SizedBox(height: 24),
                        if (widget.tour != null)
                          AssistantPlaque(
                            tour: widget.tour!,
                            placement: TourPlacement.office,
                          ),
                        Center(
                          child: _PlaqueButton(
                            label: 'The Inner Circle',
                            width: 300,
                            onPressed: _openCircle,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: _PlaqueButton(
                            label: 'The Other Houses',
                            width: 300,
                            onPressed: _openRivals,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: _PlaqueButton(
                            label: 'The Era Report Card',
                            width: 300,
                            onPressed: _openEraReportCard,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: _PlaqueButton(
                            label: 'The Supply Catalog',
                            width: 300,
                            onPressed: _openFixtures,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: _PlaqueButton(
                            label: 'The Venture Desk',
                            width: 300,
                            onPressed: _openVentureDesk,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: _PlaqueButton(
                            label: 'The Venture Ledger',
                            width: 300,
                            onPressed: _openVentureLedger,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: _PlaqueButton(
                            label: 'The New Issues Desk',
                            width: 300,
                            onPressed: _openNewIssuesDesk,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: _PlaqueButton(
                            label: 'The Game Encyclopedia',
                            width: 300,
                            onPressed: _openEncyclopediaContents,
                          ),
                        ),
                        if (trayUnreadLine(widget.session.messageTray)
                            .isNotEmpty) ...<Widget>[
                          const SizedBox(height: 14),
                          Text(
                            trayUnreadLine(widget.session.messageTray),
                            textAlign: TextAlign.center,
                            style: brandSerif(fontSize: 14, color: kInkBrown),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One labeled line on the office page: the label small and
/// letterspaced, the value in the reading serif.
class _OfficeLine extends StatelessWidget {
  const _OfficeLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: <Widget>[
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: brandSerif(
                fontSize: 13,
                color: kInkBrown.withValues(alpha: 0.75),
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: brandSerif(fontSize: 19, color: kInkBrown),
            ),
          ),
        ],
      ),
    );
  }
}

/// The four facts the painted frame's foot rail carries
/// (Decision 260; Mockup 53's composition): the head broker,
/// the assistant with her standing title, the difficulty the
/// firm was founded under, and the broker pay rule's weekly
/// wage in its short form. The office page reads them off the
/// session once, and the room's rail and the record column
/// below the room are never both carrying them.
typedef _RailFacts = ({
  String headBroker,
  String assistant,
  String difficulty,
  String brokerPay,
});

/// Whether the founding room stands in its painted form
/// (Decision 260, Dec 26, 2026): the game stays on Flutter,
/// and its scenes are painted art assets with the living
/// elements composited by code. The painting carries the
/// room's fixed fabric; the code carries everything that
/// changes — the quotations board's names and prices, the
/// calendar's date leaf, the clock's hands, the brass firm
/// plate's line, the foot rail's facts, the Morning Paper,
/// and the figures, who are drawn by the standing portrait
/// painter because the character creator's combinations
/// cannot be painted.
///
/// The painted standing is the Era 1 founding office at its
/// founding technology standing (State 0): the old building,
/// an Era 1 morning, and none of the era's standing fixtures
/// held — no Trans-Lux screen, no black box conversion, no
/// radio, no television. The standing keys on the room's
/// furniture, not on the calendar's state number: a late-tape
/// morning (State 3) changes no furniture, so the founding
/// painting stands through it, and the morning the first
/// fixture is taken the room returns to its drawn form,
/// where the fixtures stand as coded dressing. Later states
/// of the era take their own paintings in their own builds,
/// each produced as a single edit of the era's one base
/// painting — this build ships the base painting alone.
bool paintedFoundingRoomStanding({
  required GameDate date,
  required HouseState? house,
}) {
  return !newBuildingStanding(date) &&
      date.year <= 1936 &&
      !transLuxStanding(house) &&
      !blackBoxStanding(house) &&
      !radioStanding(house) &&
      !televisionStanding(house);
}

// ---------------------------------------------------------------------------
// The office as a room (Mockup 20 v2, approved Dec 8, 2026; the
// first build of the 0.4.x line). The office page above is the
// room: a composed scene in the brand and Era 1 palette, drawn
// in the flat illustration manner of the founding portraits,
// in which each named fixture is the door to its standing
// surface. The composition and the door geometry follow the
// approved drawing's own record (mockup-20-office-room-v2.html):
// the office door at the far left is the exit, the staff board
// stands at the left of the back wall, the quotation board and
// the ticker are the Trading Floor, the clock and calendar
// advance time, the desk carries the morning paper, the letter
// tray, the open ledger, and the green book, the assistant
// stands at the desk's right end, and Settings lives in the
// desk's right-hand drawer bank. The firm nameplate stands on
// the back wall as information — the standing firm's own name,
// date, and cash, read from the engine as the office builds.
//
// Labels are hovers, per the hover ruling: a door's nameplate
// appears on hover and on keyboard focus alike (hover/focus
// parity), and every door carries its name to assistive
// technology as its label regardless, so the room is never
// navigated by position, picture, or color alone. The one
// status the room states — the tray's unread count — is a
// numeral on the tray's brass badge and a count in the door's
// name, never a color. The painted fidelity of the approved
// drawing and the character art's restyle are the art pass's
// own commissions; this build is the room's form and its
// doors, and the assistant stands in her standing portrait
// presentation (see _AssistantFigure).
//
// The Era 2 room (0.6.x; Mockup 33, approved Dec 13, 2026)
// carries this same room into the next era: no door moves,
// no machine is added and none is taken away — State 6
// deepens in paper and practice, which the game's standing
// date-keyed machinery carries — and the room's dress turns
// with the decade on January 1, 1940 (the palette turn;
// _RoomDress below). A firm still in Era 1, or standing in
// Era 2's first three years, keeps the room exactly as the
// Era 1 builds left it.
//
// The layout conforming build (0.7.x; Decision 119, Dec 14,
// 2026; Mockups 29 v9, 33 v2, and 35 v3) then sets the room
// on the standard layout for every era: the glazed door at
// the far left; beside it the staff board standing as a
// tall narrow vertical board, risen whole above the radio
// while the set stands; the firm nameplate at the top
// center; the Trans-Lux cabinet and the chalk quotations
// board standing wide beneath it with their edges aligned —
// the cabinet short, its print doubled and filling its
// face, the board tall beneath it at the pair's one place,
// screen or no screen; the clock and the calendar at the
// picture's far right edge; the kneehole desk spanning
// center to right with its chair before the kneehole, the
// ticker machine standing on the desk at its left with the
// telephone before it, and the assistant at the desk's
// right end. The layout is one office across the eras; the
// look and feel stays each era's own (Decision 119's
// scoping), carried by _RoomDress below.
///
// The Era 4 room (0.8.x; Decisions 120 and 121, Dec 14,
// 2026; Mockup 37 v4, approved as drawn) is the first
// exception to that one layout: from January 1, 1963 the
// firm stands in a new, larger building, and the room
// builds the new building's layout for dates from that
// morning (lib/technology.dart, kNewBuildingFrom and
// newBuildingStanding — a date-keyed room switch on the
// pattern of the dress turns). Eras 1 to 3 keep the old
// building's layout exactly as built above, and Eras 5
// and 6 keep the new building on the same walls. The new
// room holds, in Mockup 37 v4's composition: the glazed
// door far left into the bullpen; the tall narrow
// vertical staff board beside it (risen form while the
// radio stands, the placement rule unchanged); the firm
// nameplate at the top center; the wide Trans-Lux screen
// (its print doubled, its maker's plate on its rail) and
// the tall hand-kept chalk board beneath it, their edges
// aligned; the great wall standing clear and empty from
// the board's right edge to the clock and calendar at
// the far right edge — no door and no hotspot stands on
// the great wall, its span left honestly available; two
// brokers' desks in the middle ground; the head desk in
// the foreground spanning wide, with its swivel chair,
// the black box, the telephone, the banker's lamp, the
// open ledger, the green book, the morning paper, the
// letter tray with its badge, the fund folder and the
// plan booklet, and the Selectric at its right end; and
// two plain empty quotation stands keeping the desk
// screens' places, bare — no desk screen stands anywhere
// in the room (Decision 125), and the stands are
// dressing, not doors. The assistant stands at the head
// desk's right end addressing the player at the desk,
// as the room has always carried her (Decision 97;
// Mockup 37 v4's one revision). Every standing room rule
// binds the new room whole: hover and focus labels on
// every door, the staff-board placement rule, and the
// calendar in its ruled form.
//
// The television fixture (Decision 138, Dec 16, 2026)
// then stands the broadcast set in both buildings from
// its purchase: in the old building on the floor against
// the right wall, between the quotations board and the
// clock, its base at the desk surface's line; in the new
// building against the great wall, the span the Era 4
// build left standing clear. Its face follows the era
// as dressing under the one purchase — the black-and-
// white console, color from the fall of 1965, the
// cable-era set from 1980 — and its screen carries the
// era's ordinary fare until November 14, 1966, and the
// market in its hours from that morning. The radio
// stands undisplaced; Era 6's room takes the same
// standing at its own build.
//
// The radio and desk amendment (Dec 18, 2026; Mockup 35
// v6, Mockup 37 v9, Mockup 39 v5, Mockup 41 v5, Mockup 43
// v6, and Mockup 45 v6, each approved) then carries the
// approved drawings' radio forms into the built rooms,
// on the television's own pattern — one purchase, its
// form following the era as dressing. The wooden console
// stands in the rooms of Eras 1 and 2 entire, its working
// life running through the 1940s. From January 1, 1950
// the room's set is the fifties tabletop set on its low
// wooden stand, in the console's seat beneath the staff
// board. In the new building's first three eras the head
// desk stands LARGER — its left end carried left, its
// left pedestal under the new left end, its kneehole
// widened — and the era's set stands on the desk's new
// left section as its only object, the floor seat beneath
// the staff board standing empty: the sixties tabletop
// set in Era 4, the seventies desktop set in Era 5, the
// eighties desktop unit in Era 6. In Era 7's building the
// two-thousands desktop set stands on its low stand in
// the console's seat, the desk at the standard layout's
// measure again; in Era 8 the modern set stands on its
// side table, as the Era 8 build left it. The radio
// remains a face of the Newspaper door in every form, on
// the News-Door Ruling's terms entire, and the staff
// board keeps its risen place while the set stands,
// wherever the set stands.
// ---------------------------------------------------------------------------

/// The landing a step at [pace] stepped FROM, standing at
/// [date]: the inverse of the clock's own advance (game_date) —
/// a day in event mode, seven days at the weekly pace, one
/// month at the monthly pace. The newspaper door walks it back
/// to find the latest printed issue.
GameDate _previousLanding(GameDate date, StepGranularity pace) {
  switch (pace) {
    case StepGranularity.daily:
      return date.addingDays(-1);
    case StepGranularity.weekly:
      return date.addingDays(-7);
    case StepGranularity.monthly:
      return date.addingMonths(-1);
  }
}

/// The wood tones of the room: the desk and the door, in the
/// era palette's browns against the constant navy and brass.
const Color _kWoodDark = Color(0xFF3A2614);
const Color _kWoodMid = Color(0xFF6B4A2C);
const Color _kWoodLight = Color(0xFF8A6136);
const Color _kPlaster = Color(0xFFF5ECD6);
const Color _kChalkBoard = Color(0xFF22302A);
const Color _kLeather = Color(0xFF7A3B26);

/// The room's dress: the palette the room wears on a
/// morning, resolved from the date at the one place the room
/// builds (its key: lib/technology.dart, fortiesDressStanding).
/// The fields are the room's own tones — the wall and its
/// green field, the paper the room writes and chalks on, the
/// brighter sheet of the morning paper and the ledger, the
/// sheet beneath the tray's stack, the ink of the room's own
/// lines, the red that carries the calendar's words, and the
/// door nameplates' paper — each standing in its Era 1 value
/// until the turn and in its forties value from it. The wood,
/// the brass, and the navy do not turn, and neither do the
/// chalkboard's green-black, the banker lamp's emerald shade,
/// or the client book's plain green: the drawing keeps them
/// (Mockup 33's brief names the lamp's emerald shade and the
/// green book as they stand), and the palette table holds
/// navy and brass constant in every era.
class _RoomDress {
  const _RoomDress({
    required this.wall,
    required this.wainscot,
    required this.paper,
    required this.paperBright,
    required this.paperShade,
    required this.ink,
    required this.wordRed,
    required this.plateLight,
    required this.plateDeep,
  });

  /// The wall's plaster tone.
  final Color wall;

  /// The wainscot's green field: the era green of the
  /// founding room, the olive of the forties.
  final Color wainscot;

  /// The room's paper tone: the staff cards, the board's
  /// chalk, the clock's face, the calendar card, the tray's
  /// letters, the telephone's dial, the ticker's tape.
  final Color paper;

  /// The brighter sheet: the morning paper, the ledger's
  /// pages, the black box plate's letters.
  final Color paperBright;

  /// The sheet beneath the tray's standing stack.
  final Color paperShade;

  /// The ink of the room's own texture lines and words.
  final Color ink;

  /// The red that carries the calendar's words: Decision
  /// 106's deep rust in the standing dress; the forties set's
  /// own deep red past the turn, as Mockup 33 draws it.
  final Color wordRed;

  /// The door nameplates' paper, its light tone.
  final Color plateLight;

  /// The door nameplates' paper, its deep tone.
  final Color plateDeep;
}

/// The room's standing dress: the Era 1 palette as built
/// (the adopted table's 1926–29 set), worn from the founding
/// morning until the turn.
const _RoomDress _kRoomDressStanding = _RoomDress(
  wall: _kPlaster,
  wainscot: kEraGreen,
  paper: kPaperCream,
  paperBright: Color(0xFFFBF5E3),
  paperShade: Color(0xFFE9DCBE),
  ink: kInkBrown,
  wordRed: kEraDeepRust,
  plateLight: Color(0xFFF6ECD4),
  plateDeep: Color(0xFFEFDFBC),
);

/// The room's forties dress (the adopted palette table's
/// 1940s set; Mockup 33): the lighter warm ivory, the
/// brown-black ink, and the war decade's olive and deep red
/// where accent color stands in the room.
const _RoomDress _kRoomDressForties = _RoomDress(
  wall: Color(0xFFEFE9DC),
  wainscot: Color(0xFF5B6236),
  paper: Color(0xFFEFE9DC),
  paperBright: Color(0xFFF8F4EA),
  paperShade: Color(0xFFE2D8BF),
  ink: Color(0xFF2E2A26),
  wordRed: Color(0xFF9E2B25),
  plateLight: Color(0xFFF8F4EA),
  plateDeep: Color(0xFFEFE9DC),
);

/// The room's fifties dress (the Era 3 groundwork's 1950s
/// set; Mockup 35 v3): the warm paper and near-black ink,
/// the teal standing where the forties set stood its olive,
/// and the coral's deepened rust carrying the words
/// (Decision 106's substance in the set's own family — the
/// set's coral itself stands in the drawing's larger
/// strokes, as the forties set's deep red stands for its
/// words). The brighter and shaded sheets step from the
/// set's paper in the standing pattern.
const _RoomDress _kRoomDressFifties = _RoomDress(
  wall: Color(0xFFF6EFE3),
  wainscot: Color(0xFF1E7A78),
  paper: Color(0xFFF6EFE3),
  paperBright: Color(0xFFFCF8F0),
  paperShade: Color(0xFFE7DCC4),
  ink: Color(0xFF2B2B2B),
  wordRed: Color(0xFFA83E24),
  plateLight: Color(0xFFFCF8F0),
  plateDeep: Color(0xFFF6EFE3),
);

/// The room's sixties dress (the Era 3 groundwork's 1960s
/// set, from January 1, 1960): the cooler paper and the
/// warm black ink, the set's olive green standing in the
/// field, and the set's orange deepened for the words in
/// the same pattern.
const _RoomDress _kRoomDressSixties = _RoomDress(
  wall: Color(0xFFF4EFE6),
  wainscot: Color(0xFF6B7F3E),
  paper: Color(0xFFF4EFE6),
  paperBright: Color(0xFFFAF6EC),
  paperShade: Color(0xFFE4D9C2),
  ink: Color(0xFF26221F),
  wordRed: Color(0xFFA34D14),
  plateLight: Color(0xFFFAF6EC),
  plateDeep: Color(0xFFF4EFE6),
);

/// The room's seventies dress (the Era 4 groundwork's
/// 1970s set, from January 1, 1970): the warm cream paper
/// deepened, the dark warm ink, the set's ochre standing
/// in the field where the sixties set stood its olive,
/// and the set's burnt orange deepened for the words —
/// #8A3E12, Mockup 38's drawing judgment for word-carrying
/// accents in this set — in the standing pattern. The
/// set's brighter burnt orange #B4551F carries dress and
/// fills, never words alone. The brighter and shaded
/// sheets step from the set's paper in the standing
/// pattern.
const _RoomDress _kRoomDressSeventies = _RoomDress(
  wall: Color(0xFFEFE6D0),
  wainscot: Color(0xFF7A5A30),
  paper: Color(0xFFEFE6D0),
  paperBright: Color(0xFFFAF3E3),
  paperShade: Color(0xFFDFD2B4),
  ink: Color(0xFF33291F),
  wordRed: Color(0xFF8A3E12),
  plateLight: Color(0xFFFAF3E3),
  plateDeep: Color(0xFFEFE6D0),
);

/// The room's eighties dress (the adopted palette table's
/// 1980s set, from January 1, 1980; Mockup 40): the cool
/// near-white paper and the near-black ink, the set's
/// royal blue standing in the field where the seventies
/// set stood its ochre, and the royal blue deepened for
/// the words — #1E3A96, Mockup 40's drawing judgment for
/// word-carrying accents in this set — in the standing
/// pattern. The set's brighter royal blue #2B50C8 and its
/// magenta #C23B7E carry dress and fills, never words
/// alone. The brighter and shaded sheets step from the
/// set's paper in the standing pattern.
const _RoomDress _kRoomDressEighties = _RoomDress(
  wall: Color(0xFFF2F0EB),
  wainscot: Color(0xFF2B50C8),
  paper: Color(0xFFF2F0EB),
  paperBright: Color(0xFFFBFAF7),
  paperShade: Color(0xFFE0DDD2),
  ink: Color(0xFF1E1E24),
  wordRed: Color(0xFF1E3A96),
  plateLight: Color(0xFFFBFAF7),
  plateDeep: Color(0xFFF2F0EB),
);

/// The room's nineties dress (the Era 6 groundwork's
/// 1990s set, from January 1, 1990; Mockup 42): the cool
/// paper a step brighter than the eighties set's, the
/// soft black ink, the set's teal standing in the field
/// where the eighties set stood its royal blue, and the
/// teal deepened for the words — #0A5A5A, Mockup 42's
/// drawing judgment for word-carrying accents in this
/// set — in the standing pattern. The set's brighter
/// teal #0E6E6E and its purple #7A4FA3 carry dress and
/// fills, never words alone. The brighter and shaded
/// sheets step from the set's paper in the standing
/// pattern.
const _RoomDress _kRoomDressNineties = _RoomDress(
  wall: Color(0xFFF5F5F2),
  wainscot: Color(0xFF0E6E6E),
  paper: Color(0xFFF5F5F2),
  paperBright: Color(0xFFFCFCFA),
  paperShade: Color(0xFFE3E1DA),
  ink: Color(0xFF232323),
  wordRed: Color(0xFF0A5A5A),
  plateLight: Color(0xFFFCFCFA),
  plateDeep: Color(0xFFF5F5F2),
);

/// The room's two-thousands dress (the Era 7 groundwork's
/// 2000s set, from January 1, 2000; Mockup 43): the near-
/// white paper and the blue-black ink, the set's blue
/// standing in the field where the nineties set stood its
/// teal, and the blue itself carrying the words — the set
/// carries no deepened word-blue, its blue standing at
/// 5.7 to 1 on its paper by computation (Mockup 44's
/// record) — in the standing pattern. The set's green
/// #3E9B4F carries dress only, in the drawing's accents,
/// and stands in no field of this dress, as the nineties
/// set's purple stood in none of its own. The brighter
/// and shaded sheets step from the set's paper in the
/// standing pattern; the wall takes the new building's
/// pale stone.
const _RoomDress _kRoomDressTwoThousands = _RoomDress(
  wall: Color(0xFFE9EBEE),
  wainscot: Color(0xFF2F5FB3),
  paper: Color(0xFFFAFAF8),
  paperBright: Color(0xFFFFFFFF),
  paperShade: Color(0xFFE4E6E3),
  ink: Color(0xFF1F2430),
  wordRed: Color(0xFF2F5FB3),
  plateLight: Color(0xFFFFFFFF),
  plateDeep: Color(0xFFFAFAF8),
);

/// The room's twenty-tens dress (the Era 8 groundwork's
/// 2010-26 set, from January 1, 2010; Mockup 45): the
/// pure white paper and the near-black ink, the set's
/// blue standing in the field where the two-thousands
/// set stood its own blue, and the blue deepened for
/// the words — #2456E6, this build's drawing judgment
/// for word-carrying accents in this set, the set's own
/// blue standing at 4.50 to 1 on its paper by
/// computation, at the floor and a hair under it
/// unrounded — in the standing pattern. The set's
/// brighter blue #2F6BFF and its slate #64748B carry
/// dress and fills, never words alone. The brighter and
/// shaded sheets step from the set's paper in the
/// standing pattern; the wall keeps the new building's
/// pale stone, the building standing unmoved.
const _RoomDress _kRoomDressTwentyTens = _RoomDress(
  wall: Color(0xFFE9EBEE),
  wainscot: Color(0xFF2F6BFF),
  paper: Color(0xFFFFFFFF),
  paperBright: Color(0xFFFFFFFF),
  paperShade: Color(0xFFE8EAED),
  ink: Color(0xFF16181D),
  wordRed: Color(0xFF2456E6),
  plateLight: Color(0xFFFFFFFF),
  plateDeep: Color(0xFFF4F6F8),
);

/// The dress the room wears on [date]: the standing dress
/// until the palette turn of January 1, 1940, the forties
/// dress through the forties, the fifties dress from
/// January 1, 1950, the sixties dress from January 1,
/// 1960, and the seventies dress from January 1, 1970
/// (lib/technology.dart, kFortiesDressFrom and its
/// successors) — the turns running on through the
/// eighties, nineties, and two-thousands dresses to the
/// twenty-tens dress from January 1, 2010, the game's
/// last palette turn. The assistant's dress does not
/// turn, and neither does the screen's glass (the Era 3
/// groundwork, Section 4).
_RoomDress _roomDressFor(GameDate date) {
  if (twentyTensDressStanding(date)) {
    return _kRoomDressTwentyTens;
  }
  if (twoThousandsDressStanding(date)) {
    return _kRoomDressTwoThousands;
  }
  if (ninetiesDressStanding(date)) {
    return _kRoomDressNineties;
  }
  if (eightiesDressStanding(date)) {
    return _kRoomDressEighties;
  }
  if (seventiesDressStanding(date)) {
    return _kRoomDressSeventies;
  }
  if (sixtiesDressStanding(date)) {
    return _kRoomDressSixties;
  }
  if (fiftiesDressStanding(date)) {
    return _kRoomDressFifties;
  }
  return fortiesDressStanding(date) ? _kRoomDressForties : _kRoomDressStanding;
}

/// The television's face in its years (Decision 138): one
/// purchase, its face following the era as dressing — the
/// black-and-white console of the fifties, color from the
/// mid-1960s, and the cable-era set of the eighties. The
/// set itself, and what its screen carries, stand in
/// _TelevisionConsole below.
enum _TelevisionFace {
  /// The black-and-white console, 1950 to the color turn.
  blackAndWhite,

  /// The color console, from the fall of 1965.
  color,

  /// The cable-era set, from the eighties dress's turn.
  cable,

  /// The flat panel on the wall, the ordinary form from
  /// 2005 (lib/technology.dart, kTelevisionFlatFrom).
  flat,
}

/// The television's face on [date]: the black-and-white
/// console until the color turn of September 1, 1965
/// (lib/technology.dart, kTelevisionColorFrom), the color
/// console from that morning, and the cable-era set from
/// the eighties turn of January 1, 1980, the room's own
/// dress key carrying the last step.
_TelevisionFace _televisionFaceFor(GameDate date) {
  if (televisionFlatStanding(date)) {
    return _TelevisionFace.flat;
  }
  if (eightiesDressStanding(date) || ninetiesDressStanding(date)) {
    return _TelevisionFace.cable;
  }
  if (date.compareTo(kTelevisionColorFrom) >= 0) {
    return _TelevisionFace.color;
  }
  return _TelevisionFace.blackAndWhite;
}

/// The radio's form in its years (the radio and desk
/// amendment, Dec 18, 2026): one purchase (State 5), its
/// form following the era as dressing, on the
/// television's pattern entire. The console's working
/// life runs through the 1940s; from the fifties the set
/// is each era's own tabletop or desktop form; and in the
/// new building's first three eras the set stands on the
/// larger head desk, its seat moving with the desk. The
/// sets themselves stand below, beside _RadioConsole.
enum _RadioForm {
  /// The floor-standing wooden console of 1931, in the
  /// rooms of Eras 1 and 2 entire.
  console,

  /// The fifties tabletop set on its low wooden stand
  /// (Mockup 35 v6), in the console's seat beneath the
  /// staff board, Era 3's room.
  tabletopOnStand,

  /// The sixties tabletop set (Mockup 37 v9), on the
  /// larger head desk's left section, Era 4's room.
  tabletopOnDesk,

  /// The seventies desktop set (Mockup 39 v5), on the
  /// desk's left section, Era 5's room.
  desktopSeventiesOnDesk,

  /// The eighties desktop unit (Mockup 41 v5), on the
  /// desk's left section, Era 6's room.
  desktopEightiesOnDesk,

  /// The two-thousands desktop set (Mockup 43 v4, the
  /// form Mockup 43 v6 stands on), on its low stand in
  /// the console's seat, Era 7's room.
  desktopOnStand,

  /// The modern desktop set on its side table (Decision
  /// 160; Mockup 45 v6), Era 8's room, as the Era 8
  /// build left it.
  modernOnTable,
}

/// The radio's form on [date]: the console until the
/// tabletop turn of January 1, 1950 (lib/technology.dart,
/// kRadioTabletopFrom); the fifties tabletop set on its
/// stand through Era 3; on the larger head desk through
/// the new building's first three eras — the sixties
/// tabletop set, the seventies desktop set from January
/// 1, 1975 (kRadioSeventiesFrom), the eighties desktop
/// unit from Era 6's opening; the two-thousands desktop
/// set on its stand in Era 7's building; and the modern
/// set on its table from Era 8's opening.
_RadioForm _radioFormFor(GameDate date) {
  if (era8RoomFormStanding(date)) {
    return _RadioForm.modernOnTable;
  }
  if (era7BuildingStanding(date)) {
    return _RadioForm.desktopOnStand;
  }
  if (era6RoomFormStanding(date)) {
    return _RadioForm.desktopEightiesOnDesk;
  }
  if (date.compareTo(kRadioSeventiesFrom) >= 0) {
    return _RadioForm.desktopSeventiesOnDesk;
  }
  if (newBuildingStanding(date)) {
    return _RadioForm.tabletopOnDesk;
  }
  if (radioTabletopStanding(date)) {
    return _RadioForm.tabletopOnStand;
  }
  return _RadioForm.console;
}

/// Whether the radio stands on the head desk in its
/// form: the new building's first three eras, where the
/// desk stands larger and the set stands on its left
/// section (lib/technology.dart, largerDeskStanding).
bool _radioOnDesk(_RadioForm form) =>
    form == _RadioForm.tabletopOnDesk ||
    form == _RadioForm.desktopSeventiesOnDesk ||
    form == _RadioForm.desktopEightiesOnDesk;

/// The radio set drawn in its form: every form carries
/// the standing key, so the room's tests and the
/// Newspaper door's press find the set by the one name
/// in every era.
Widget _radioWidgetFor(_RadioForm form) {
  switch (form) {
    case _RadioForm.console:
      return const _RadioConsole();
    case _RadioForm.tabletopOnStand:
      return const _RadioTabletopOnStand();
    case _RadioForm.tabletopOnDesk:
      return const _RadioTabletop();
    case _RadioForm.desktopSeventiesOnDesk:
      return const _RadioDesktopSeventies();
    case _RadioForm.desktopEightiesOnDesk:
      return const _RadioDesktopEighties();
    case _RadioForm.desktopOnStand:
      return const _RadioDesktopOnStand();
    case _RadioForm.modernOnTable:
      return const _RadioModernOnTable();
  }
}

/// The room itself: the composed scene and its doors. A pure
/// presentation of the standing firm's state — every figure it
/// states (the nameplate's cash, the calendar's date, the
/// tray's count) is read from the values handed to it as the
/// office builds, and every door fires the office's own opener.
/// The wall's upper field: the dress's plaster, laid as a
/// painted field in the settled room's finish — a gentle fall
/// of light from the room's top, the plaster's mottling in
/// soft patches, and a deepening toward the chair rail where
/// the wall meets the wainscot. The mottling is fixed by the
/// field's own measures, the same on every morning: a wall,
/// not a weather.
class _PlasterField extends StatelessWidget {
  const _PlasterField({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PlasterPainter(color),
      child: const SizedBox.expand(),
    );
  }
}

class _PlasterPainter extends CustomPainter {
  _PlasterPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect field = Offset.zero & size;
    canvas.drawRect(
      field,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color.lerp(color, const Color(0xFFFFFFFF), 0.10)!,
            color,
            Color.lerp(color, const Color(0xFF8A6136), 0.13)!,
          ],
          stops: const <double>[0, 0.72, 1],
        ).createShader(field),
    );
    // The mottling: soft patches of lighter and darker
    // plaster at fixed measures of the field.
    const List<List<double>> patches = <List<double>>[
      <double>[0.08, 0.18, 0.16, 0.30, 1],
      <double>[0.30, 0.62, 0.20, 0.26, -1],
      <double>[0.52, 0.10, 0.14, 0.34, -1],
      <double>[0.66, 0.48, 0.22, 0.30, 1],
      <double>[0.86, 0.22, 0.15, 0.28, -1],
      <double>[0.94, 0.70, 0.12, 0.24, 1],
      <double>[0.16, 0.80, 0.18, 0.22, -1],
      <double>[0.44, 0.86, 0.16, 0.20, 1],
    ];
    for (final List<double> patch in patches) {
      final Rect oval = Rect.fromCenter(
        center: Offset(patch[0] * size.width, patch[1] * size.height),
        width: patch[2] * size.width,
        height: patch[3] * size.height,
      );
      canvas.drawOval(
        oval,
        Paint()
          ..color = patch[4] > 0
              ? const Color(0x0DFFFFFF)
              : const Color(0x0A6B4A2C)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
    }
  }

  @override
  bool shouldRepaint(_PlasterPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// The wall's lower field: the dress's wainscot green, paneled
/// in the settled room's finish — raised panels at a steady
/// rhythm across the wall, each with its molding line, the
/// field lit from above and deepening toward the floor.
class _WainscotField extends StatelessWidget {
  const _WainscotField({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    // The field stands on a ColoredBox of the dress's own
    // color — the standing tests read the wainscot's dress
    // off it, and a ColoredBox with a child paints in this
    // toolchain — with the paneled finish painted over it.
    return ColoredBox(
      color: color,
      child: CustomPaint(
        painter: _WainscotPainter(color),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _WainscotPainter extends CustomPainter {
  _WainscotPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect field = Offset.zero & size;
    canvas.drawRect(
      field,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color.lerp(color, const Color(0xFFFFFFFF), 0.07)!,
            color,
            Color.lerp(color, const Color(0xFF000000), 0.22)!,
          ],
          stops: const <double>[0, 0.35, 1],
        ).createShader(field),
    );
    // The panels: a stile-to-stile rhythm of about a hundred
    // measures, each panel inset from its stiles with a
    // molding groove and a lit inner edge.
    final Color groove = Color.lerp(color, const Color(0xFF000000), 0.30)!;
    final Color lit = Color.lerp(color, const Color(0xFFFFFFFF), 0.16)!;
    const double rhythm = 104;
    final double top = size.height * 0.10;
    final double bottom = size.height * 0.94;
    for (double x = 6; x + 40 < size.width; x += rhythm) {
      final Rect panel = Rect.fromLTRB(x + 10, top, x + rhythm - 10, bottom);
      canvas.drawRect(panel, Paint()..color = groove);
      final Rect face = panel.deflate(3);
      canvas.drawRect(
        face,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color.lerp(color, const Color(0xFFFFFFFF), 0.04)!,
              Color.lerp(color, const Color(0xFF000000), 0.10)!,
            ],
          ).createShader(face),
      );
      canvas.drawRect(
        Rect.fromLTRB(face.left, face.top, face.right, face.top + 2),
        Paint()..color = lit,
      );
    }
  }

  @override
  bool shouldRepaint(_WainscotPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _OfficeRoom extends StatelessWidget {
  const _OfficeRoom({
    required this.firmName,
    required this.date,
    required this.paintedStanding,
    required this.railFacts,
    required this.cashCents,
    required this.assistantLook,
    required this.assistantAgeYears,
    required this.unreadCount,
    required this.boardEntries,
    required this.screenLines,
    required this.transLuxStanding,
    required this.blackBoxStanding,
    required this.radioStanding,
    required this.televisionStanding,
    required this.workstationCount,
    required this.readingMachineStanding,
    required this.onDrawerEgg,
    required this.onExit,
    required this.onTradingFloor,
    required this.onNewspaper,
    required this.onMessages,
    required this.onPortfolio,
    required this.onClientBook,
    required this.onAssistant,
    required this.onStaffing,
    required this.onAdvance,
    required this.onSettings,
  });

  final String firmName;
  final GameDate date;

  /// Whether the room stands in its painted form (Decision
  /// 260; paintedFoundingRoomStanding): the production
  /// painting carries the room, the code's living elements
  /// stand over it, and the frame carries the foot rail.
  final bool paintedStanding;

  /// The foot rail's four facts, read by the office page off
  /// the session. Stands only where the painted frame stands.
  final _RailFacts? railFacts;

  final int cashCents;
  final CharacterCustomization assistantLook;

  /// The assistant's age on the room's morning, read off the
  /// calendar from her seated character (Decision 38).
  final int assistantAgeYears;
  final int unreadCount;

  /// The quotations board's chalk: the firm's own names under
  /// the board law (lib/technology.dart), holdings first,
  /// then watched names, to the board's measure.
  final List<BoardEntry> boardEntries;

  /// The Trans-Lux screen's two lines of print: the tape's
  /// stream, as the screen shows it while it stands.
  final List<String> screenLines;

  /// Whether the Trans-Lux screen stands in the room
  /// (technology State 1): the cabinet stands in its place
  /// over the board, and the screen joins the Trading Floor
  /// door's faces.
  final bool transLuxStanding;

  /// Whether the black box stands on the ticker service
  /// (State 4): the machine beneath the staff board is the
  /// box, not the dome.
  final bool blackBoxStanding;

  /// Whether the radio stands in the room (State 5):
  /// the staff board rises above it, per the staff-board
  /// placement rule, and keeps its risen place while the
  /// set stands, wherever the set stands. The set's form
  /// follows the era (the radio and desk amendment):
  /// the console on the floor beneath the board in the
  /// early rooms, the tabletop and desktop sets of the
  /// later eras in their seats — on the larger head desk
  /// through the new building's first three eras.
  final bool radioStanding;

  /// Whether the television console stands in the room
  /// (Decision 138): the set stands on the floor against
  /// the room's wall, screen to the room on the clients'
  /// side, from its purchase onward — in the old building
  /// on the right wall between the board and the clock,
  /// in the new building against the great wall the Era 4
  /// build left standing clear. The radio stands
  /// undisplaced beside it; a room may carry both.
  final bool televisionStanding;

  /// How many desk workstations stand in the room
  /// (Decision 141): the first screen on the brokers'
  /// desks' row as Mockup 41 v2 draws it, each further
  /// screen stepping in beside it, to the documented
  /// four-screen ceiling. Zero until the firm takes the
  /// first workstation, which no morning before 1988 can.
  final int workstationCount;

  /// Whether the reading machine stands on the head desk
  /// (Decision 176): the firm holds its service, and its
  /// panel stands beside the desk's own machines from the
  /// morning the service is taken.
  final bool readingMachineStanding;

  /// Opens one desk drawer's egg, by the drawers' order in
  /// kDrawerEggs.
  final void Function(int drawerIndex) onDrawerEgg;

  final VoidCallback onExit;
  final VoidCallback onTradingFloor;
  final VoidCallback onNewspaper;
  final VoidCallback onMessages;
  final VoidCallback onPortfolio;
  final VoidCallback onClientBook;
  final VoidCallback onAssistant;
  final VoidCallback onStaffing;
  final VoidCallback onAdvance;
  final VoidCallback onSettings;

  // The door geometry of the standard layout (Decision 119;
  // Mockup 33 v2's measured painting, carried in Mockup 29
  // v9 and Mockup 35 v3), as fractions of the scene: left,
  // top, width, height.
  static const Rect _exitRect = Rect.fromLTWH(0.006, 0.025, 0.184, 0.90);

  /// The staff board: the standard layout's tall narrow
  /// vertical board beside the glazed door, its cards in
  /// two columns and many rows, running from high on the
  /// wall down to about desk height — its foot at the
  /// final painting's standing place (Mockup 29 v13,
  /// the Final Office Pass: the foot at 0.595).
  static const Rect _staffRect = Rect.fromLTWH(0.207, 0.06, 0.106, 0.535);

  /// The staff board risen for the radio (the staff-board
  /// placement rule): the same board, hung higher, so the
  /// set standing beneath it on the floor leaves every
  /// pinned card whole, with clean wall between the board's
  /// foot and the set's crown — the risen foot at 0.563
  /// (Mockup 33 v5), the console's crown at 0.643, and
  /// 0.080 of clean wall between them, as the Radio Seat
  /// Plan stands it.
  static const Rect _staffRectRisen = Rect.fromLTWH(0.207, 0.035, 0.106, 0.528);

  /// The chalk quotations board's one place in the standard
  /// layout: wide on the center wall, tall, its edges
  /// aligned with the screen cabinet's above it. The board
  /// stands here whether the screen stands or not — in 1926
  /// the cabinet's place above it stands empty wall, and
  /// the screen arrives into its place in 1927 without the
  /// board moving. The Final Office Pass (Mockup 29 v13)
  /// stands the board high, just beneath the cabinet: its
  /// top at 0.313, the cabinet's foot at 0.310.
  static const Rect _boardRect = Rect.fromLTWH(0.352, 0.313, 0.453, 0.30);

  /// The Trans-Lux screen's place: the short cabinet over
  /// the board, one slim border even on all four sides, its
  /// print doubled and filling its face — a shallow band
  /// in the final painting's measure (Mockup 29 v13: the
  /// cabinet 0.190 of the scene's height), its two lines
  /// of print standing entire inside the glass, never
  /// running into the border.
  static const Rect _screenRect = Rect.fromLTWH(0.354, 0.12, 0.451, 0.19);

  /// The ticker machine's place: standing on the desk at
  /// its left, the telephone before it — the place the
  /// standard layout's drawings give it (Mockups 29 v9,
  /// 33 v2, 35 v3), the glass dome and, after the
  /// conversion, the black box alike.
  static const Rect _tickerRect = Rect.fromLTWH(0.375, 0.595, 0.09, 0.195);

  /// The radio's place in the old building: the Radio
  /// Seat Plan's one seat, on the floor beneath the staff
  /// board, between the glazed door and the desk — its
  /// left edge right of the door frame's outer right
  /// edge (the frame's edge at 0.190, the set's at
  /// 0.198), its crown at 0.643 beneath the risen board's
  /// foot with the plan's clean wall between, and its
  /// feet at 0.97 on the floorboards. The console's seat
  /// in Eras 1 and 2 (Mockup 33 v5).
  static const Rect _radioRect = Rect.fromLTWH(0.198, 0.643, 0.098, 0.327);

  /// The fifties tabletop set's place (Mockup 35 v12):
  /// the seat plan's same footprint — the console's own
  /// left edge, width, and floor line — with the set on
  /// its low wooden stand standing lower in it, its
  /// crown at 0.765 where the console's stood at 0.643,
  /// as the plan stands it: the stand's legs take the
  /// footprint, and the crown stands lower than the
  /// console's did.
  static const Rect _radioTabletopRect = Rect.fromLTWH(
    0.198,
    0.765,
    0.098,
    0.205,
  );

  /// The television console's place in the old building:
  /// against the right wall at the quotations board's
  /// right edge, as the final painting stands it (Mockup
  /// 35 v12) — a full console at the board's edge, its
  /// base at the desk surface's line, standing behind
  /// the desk's right end as the assistant herself stands
  /// there, its screen clear of the board, the book, and
  /// the clock, facing the room whole.
  static const Rect _televisionRect = Rect.fromLTWH(0.79, 0.46, 0.085, 0.27);

  /// The clock and the calendar at the picture's far right
  /// edge.
  static const Rect _clockRect = Rect.fromLTWH(0.872, 0.045, 0.108, 0.365);
  static const Rect _paperRect = Rect.fromLTWH(0.828, 0.58, 0.137, 0.12);
  static const Rect _trayRect = Rect.fromLTWH(0.63, 0.51, 0.125, 0.175);
  static const Rect _ledgerRect = Rect.fromLTWH(0.555, 0.565, 0.185, 0.13);
  static const Rect _bookRect = Rect.fromLTWH(0.775, 0.525, 0.065, 0.165);
  static const Rect _assistantRect = Rect.fromLTWH(0.852, 0.305, 0.143, 0.39);
  static const Rect _settingsRect = Rect.fromLTWH(0.745, 0.76, 0.185, 0.205);

  // The desk drawers that carry eggs: the left bank's three
  // and the shallow drawer over the kneehole, in the order
  // of kDrawerEggs. The drawn fronts stand at these same
  // rects in the desk front below, so the door and the
  // drawing are one measure.
  static const List<Rect> _drawerRects = <Rect>[
    Rect.fromLTWH(0.315, 0.705, 0.16, 0.077),
    Rect.fromLTWH(0.315, 0.790, 0.16, 0.077),
    Rect.fromLTWH(0.315, 0.875, 0.16, 0.075),
    Rect.fromLTWH(0.475, 0.705, 0.27, 0.07),
  ];
  static const List<String> _drawerLabels = <String>[
    'The Top Drawer',
    'The Middle Drawer',
    'The Bottom Drawer',
    'The Shallow Drawer',
  ];

  // The painted founding room's measures (Decision 260),
  // taken from the production painting itself
  // (assets/images/office-1926-founding.webp, 1920 by 1280,
  // the scene's own 3:2 measure): where the painted standing
  // holds, the doors' faces and the code's living elements
  // stand at the painting's seats, so a press on the painted
  // fixture is the door's press, as a press on the drawn
  // fixture is in the coded room. The painting was composed
  // to Mockup 29 v13's composition, and its furniture stands
  // within a few hundredths of the coded room's measures
  // throughout; the faces below are the painting's own.
  //
  // The slate's writing surface, where the board's chalk is
  // laid; the board door's face is the slate with its frame.
  static const Rect _paintedSlateRect = Rect.fromLTWH(
    0.412,
    0.279,
    0.404,
    0.290,
  );
  static const Rect _paintedBoardRect = Rect.fromLTWH(
    0.398,
    0.262,
    0.432,
    0.323,
  );
  // The glass dome and its brass base on the desk: the
  // Trading Floor door's ticker face in the painted room,
  // and the seat the coded tape spills from.
  static const Rect _paintedTickerRect = Rect.fromLTWH(
    0.255,
    0.615,
    0.120,
    0.170,
  );
  // The glazed door at the painting's full width, knob
  // included, and the staff board at its painted place —
  // taller and a step right of its coded seat, hard against
  // the door frame.
  static const Rect _paintedExitRect = Rect.fromLTWH(
    0.002,
    0.008,
    0.240,
    0.925,
  );
  static const Rect _paintedStaffRect = Rect.fromLTWH(
    0.248,
    0.002,
    0.108,
    0.583,
  );
  // The open ledger and the upright green book on the
  // painting's desk: the Portfolio and Client Book doors'
  // faces, at the painted objects' seats.
  static const Rect _paintedLedgerRect = Rect.fromLTWH(
    0.495,
    0.655,
    0.150,
    0.125,
  );
  static const Rect _paintedBookRect = Rect.fromLTWH(
    0.640,
    0.630,
    0.055,
    0.140,
  );
  // The letter tray's painted seat: the desk's bare right
  // reach, right of the painted book, its base on the
  // surface's back edge — the coded tray and its badge stand
  // here in the painted room, carrying the unread count as
  // they do in the coded room.
  static const Rect _paintedTrayRect = Rect.fromLTWH(
    0.700,
    0.545,
    0.125,
    0.175,
  );
  // The painting's drawer banks: two drawers in the left
  // bank, two in the right, carrying the four eggs in the
  // standing order — top, middle, bottom, shallow.
  static const List<Rect> _paintedDrawerRects = <Rect>[
    Rect.fromLTWH(0.242, 0.852, 0.155, 0.058),
    Rect.fromLTWH(0.242, 0.920, 0.155, 0.062),
    Rect.fromLTWH(0.748, 0.852, 0.155, 0.058),
    Rect.fromLTWH(0.748, 0.920, 0.155, 0.062),
  ];
  // The brass plate's blank field, where the code lays the
  // firm's name and its standing line; the clock face's
  // center and measure, where the code lays the hands; and
  // the calendar page and its red band, where the code lays
  // the date leaf.
  static const Rect _paintedPlateFieldRect = Rect.fromLTWH(
    0.524,
    0.026,
    0.176,
    0.046,
  );
  static const Offset _paintedClockCenter = Offset(0.930, 0.112);
  static const double _paintedClockSide = 0.128;
  static const Rect _paintedCalendarPageRect = Rect.fromLTWH(
    0.888,
    0.210,
    0.095,
    0.203,
  );

  // The door geometry of the new building's layout
  // (Decisions 120 and 121; Mockup 37 v4, approved as
  // drawn), as fractions of the scene, standing for dates
  // from January 1, 1963 (lib/technology.dart,
  // newBuildingStanding). The measures are the build's
  // own, taken in the drawing's proportions: the glazed
  // door far left and narrower in the wider room; the
  // staff board beside it at the drawing's place; the
  // screen and the board wide on the center wall with
  // their edges aligned (left 0.312, width 0.386, so the
  // pair spans 0.312 to 0.698); the great wall standing
  // clear from 0.698 to the clock at 0.91; the head desk
  // spanning the foreground from 0.19 to 0.97.
  static const Rect _nbExitRect = Rect.fromLTWH(0.006, 0.025, 0.16, 0.90);
  static const Rect _nbStaffRect = Rect.fromLTWH(0.18, 0.06, 0.102, 0.56);
  static const Rect _nbStaffRectRisen = Rect.fromLTWH(0.18, 0.012, 0.102, 0.55);
  static const Rect _nbScreenRect = Rect.fromLTWH(0.312, 0.102, 0.386, 0.195);

  /// The display board's seat in its Era 9 form (Mockup
  /// 47): the same seat, one size past Era 8's measure —
  /// the era's ordinary desk panel standing in the
  /// board's place, the wall's other furniture unmoved.
  static const Rect _nbScreenRectEra9 = Rect.fromLTWH(
    0.302,
    0.092,
    0.406,
    0.205,
  );
  static const Rect _nbBoardRect = Rect.fromLTWH(0.312, 0.315, 0.386, 0.27);
  static const Rect _nbTickerRect = Rect.fromLTWH(0.215, 0.52, 0.085, 0.19);

  /// The radio's place in the new building, in the years
  /// the set stands beneath the staff board: Era 7's
  /// building, where the two-thousands desktop set stands
  /// on its low stand in the console's seat, and Era 8's,
  /// where the modern set stands on its side table in the
  /// same seat. In the building's first three eras the
  /// set stands on the desk (see _nbRadioOnDeskRect) and
  /// this seat stands empty.
  static const Rect _nbRadioRect = Rect.fromLTWH(0.185, 0.66, 0.115, 0.31);

  /// The radio's place on the larger head desk (the
  /// radio and desk amendment; Mockup 37 v9): on the
  /// desk's new left section, the only object on that
  /// section, standing on the surface at the desk's left
  /// end, clear of the ticker machine at its standing
  /// place beside it. The set's base stands on the desk
  /// surface's line, as the telephone's and the ticker's
  /// do. One seat serves the desk's three era forms —
  /// the sixties tabletop set, the seventies desktop set,
  /// and the eighties desktop unit.
  static const Rect _nbRadioOnDeskRect = Rect.fromLTWH(
    0.152,
    0.612,
    0.06,
    0.093,
  );

  /// The television console's place in the new building:
  /// on the floor against the great wall, right of the
  /// brokers' desks and clear of the assistant, its base
  /// at the head desk's surface line — the span the Era 4
  /// build left standing clear and empty, and the wall
  /// the Era 6 room's set stands on in its drawing
  /// (Mockup 41 v2).
  static const Rect _nbTelevisionRect = Rect.fromLTWH(
    0.715,
    0.545,
    0.115,
    0.20,
  );

  /// The television's place in the room's Era 6 form
  /// (Mockup 41 v2, approved): high on the great wall's
  /// left span, on its wall bracket — a bulky set in a
  /// dark cabinet, its screen carrying the financial news
  /// broadcast in the period's plain manner. The form
  /// stands from January 1, 1988 (lib/technology.dart,
  /// era6RoomFormStanding); before it the set stands on
  /// the floor at _nbTelevisionRect, as the television
  /// build left it.
  static const Rect _nbTelevisionBracketRect = Rect.fromLTWH(
    0.715,
    0.085,
    0.115,
    0.185,
  );

  /// The black box's memorial shelf in the room's Era 6
  /// form (Mockup 41 v2): a plain wooden shelf on the
  /// great wall beneath the television's bracket, the box
  /// at rest upon it — slot empty, no tape anywhere in the
  /// room. The box's working place at _nbTickerRect stands
  /// empty in the form; the machine is a keepsake of the
  /// first years, as the changeover's card states it.
  static const Rect _nbMemorialShelfRect = Rect.fromLTWH(
    0.70,
    0.295,
    0.145,
    0.095,
  );

  /// The desk workstations' places in the new building
  /// (Decision 141; Mockup 41 v2): the first screen on the
  /// second broker's desk, just right of the banker's
  /// lamp, as the drawing stands it; the second on the
  /// first broker's desk; the third and fourth stepping in
  /// beside them, smaller in the row's depth. Dressing in
  /// the desks' own manner — the screens carry the day's
  /// quotations as texture, and no door stands on any of
  /// them.
  static const List<Rect> _nbWorkstationRects = <Rect>[
    Rect.fromLTWH(0.545, 0.475, 0.105, 0.14),
    Rect.fromLTWH(0.365, 0.475, 0.105, 0.14),
    Rect.fromLTWH(0.652, 0.49, 0.072, 0.125),
    Rect.fromLTWH(0.468, 0.49, 0.072, 0.125),
  ];

  /// The desk workstations' places in the room's Era 6
  /// form (Mockup 41 v6, the Final Office Pass): the
  /// first screen on the second broker's desk; the second
  /// and third side by side on the first broker's desk;
  /// and the fourth on the head desk, at the retired
  /// black box's ground — the four seats the final
  /// painting draws, to the documented four-screen
  /// ceiling. The brokers' screens stand on their desks'
  /// tops (their feet at 0.615, the desks' own line);
  /// the head desk's screen stands on its surface at
  /// 0.70. Era 7's building takes the standing list
  /// above again, its room standing as built.
  static const List<Rect> _nbWorkstationRectsEra6 = <Rect>[
    Rect.fromLTWH(0.555, 0.475, 0.105, 0.14),
    Rect.fromLTWH(0.352, 0.49, 0.072, 0.125),
    Rect.fromLTWH(0.43, 0.49, 0.072, 0.125),
    Rect.fromLTWH(0.222, 0.56, 0.105, 0.14),
  ];
  static const Rect _nbClockRect = Rect.fromLTWH(0.91, 0.04, 0.084, 0.37);
  static const Rect _nbPaperRect = Rect.fromLTWH(0.845, 0.60, 0.125, 0.11);
  static const Rect _nbTrayRect = Rect.fromLTWH(0.72, 0.505, 0.105, 0.165);
  static const Rect _nbLedgerRect = Rect.fromLTWH(0.515, 0.57, 0.16, 0.125);
  static const Rect _nbBookRect = Rect.fromLTWH(0.83, 0.545, 0.045, 0.145);
  static const Rect _nbAssistantRect = Rect.fromLTWH(0.86, 0.32, 0.125, 0.38);
  static const Rect _nbSettingsRect = Rect.fromLTWH(0.79, 0.755, 0.15, 0.21);
  static const Rect _nbDeskSurfaceRect = Rect.fromLTWH(0.19, 0.70, 0.78, 0.045);
  static const Rect _nbDeskFrontRect = Rect.fromLTWH(0.20, 0.745, 0.76, 0.255);
  static const Rect _nbChairRect = Rect.fromLTWH(0.395, 0.81, 0.17, 0.19);

  /// The head desk in its larger form (the radio and
  /// desk amendment; Mockup 37 v9, carried at Mockup 39
  /// v5 and Mockup 41 v5): the desk of the new building's
  /// first three eras — its left end carried left from
  /// the standing measure, its growth taken from the
  /// floor around it, its right end and its surface line
  /// unmoved, so the desk's whole dressing stands where
  /// it stood on the unchanged right portion. The new
  /// left section the growth makes carries the radio
  /// alone (see _nbRadioOnDeskRect). Era 7's building
  /// takes the standing measures again, on Decision
  /// 150's seating of the standard layout.
  static const Rect _nbDeskSurfaceRectLarger = Rect.fromLTWH(
    0.14,
    0.70,
    0.83,
    0.045,
  );
  static const Rect _nbDeskFrontRectLarger = Rect.fromLTWH(
    0.15,
    0.745,
    0.81,
    0.255,
  );

  /// The swivel chair at the larger desk: centered on
  /// the widened kneehole below, as it stands centered
  /// on the standing kneehole in the desk's other years.
  static const Rect _nbChairRectLarger = Rect.fromLTWH(
    0.373,
    0.81,
    0.17,
    0.19,
  );
  static const Rect _nbTelephoneRect = Rect.fromLTWH(0.308, 0.625, 0.05, 0.085);
  static const Rect _nbLampRect = Rect.fromLTWH(0.465, 0.575, 0.04, 0.125);
  static const Rect _nbFolderRect = Rect.fromLTWH(0.682, 0.575, 0.03, 0.12);
  static const Rect _nbBookletRect = Rect.fromLTWH(0.53, 0.655, 0.05, 0.04);
  static const Rect _nbSelectricRect = Rect.fromLTWH(
    0.885,
    0.485,
    0.085,
    0.075,
  );
  static const Rect _nbKneeholeRect = Rect.fromLTWH(0.37, 0.82, 0.22, 0.13);
  static const Rect _nbDeskPanelRect = Rect.fromLTWH(0.615, 0.76, 0.16, 0.20);

  /// The larger desk's kneehole: widened between the
  /// pedestals, its left side carried left with the left
  /// bank, its right side standing where it stood.
  static const Rect _nbKneeholeRectLarger = Rect.fromLTWH(
    0.325,
    0.82,
    0.265,
    0.13,
  );

  /// The new building's desk drawers, in the order of
  /// kDrawerEggs, at the wider head desk's measures.
  static const List<Rect> _nbDrawerRects = <Rect>[
    Rect.fromLTWH(0.215, 0.755, 0.13, 0.06),
    Rect.fromLTWH(0.215, 0.822, 0.13, 0.06),
    Rect.fromLTWH(0.215, 0.889, 0.13, 0.06),
    Rect.fromLTWH(0.36, 0.755, 0.24, 0.055),
  ];

  /// The larger desk's drawers, in the order of
  /// kDrawerEggs: the left bank carried left under the
  /// desk's new left end, and the shallow drawer over
  /// the kneehole widened with it, its right side
  /// standing where it stood.
  static const List<Rect> _nbDrawerRectsLarger = <Rect>[
    Rect.fromLTWH(0.17, 0.755, 0.13, 0.06),
    Rect.fromLTWH(0.17, 0.822, 0.13, 0.06),
    Rect.fromLTWH(0.17, 0.889, 0.13, 0.06),
    Rect.fromLTWH(0.315, 0.755, 0.285, 0.055),
  ];

  /// The two brokers' desks of the new building's middle
  /// ground: dressing only, standing well forward of the
  /// wall and low, so no board lettering stands over
  /// them (Mockup 37 v4's second note, carried in the
  /// composition: the board's foot at 0.585, the desks'
  /// tops at 0.615, plain wall between).
  static const List<Rect> _nbBrokerDeskRects = <Rect>[
    Rect.fromLTWH(0.345, 0.615, 0.16, 0.105),
    Rect.fromLTWH(0.525, 0.615, 0.16, 0.105),
  ];

  /// The two plain empty quotation stands of the new
  /// building (Decision 125): one in the left foreground
  /// beside the head desk's left end, one beside the
  /// first broker's desk. Dressing only — no door stands
  /// on a stand, and no hotspot stands on the great wall.
  static const List<Rect> _nbQuotationStandRects = <Rect>[
    Rect.fromLTWH(0.135, 0.74, 0.052, 0.17),
    Rect.fromLTWH(0.295, 0.60, 0.045, 0.14),
  ];

  @override
  Widget build(BuildContext context) {
    // The room's dress on this morning: the standing dress,
    // or the forties dress past the palette turn of
    // January 1, 1940 (Mockup 33). Every tone the room turns
    // reads from this one resolution.
    final _RoomDress dress = _roomDressFor(date);
    // The room switch (Decisions 120 and 121): the new
    // building's geometry for dates from January 1, 1963,
    // the old building's exactly as built before it. Every
    // measure below reads through these names, so the two
    // layouts never mix in one room.
    final bool newBuilding = newBuildingStanding(date);
    // The Era 7 building (Decisions 120 and 150; Mockup
    // 43): from January 1, 2000 the room stands in the
    // second new building — the standard layout's own
    // measures, carried whole, in the new shell: the
    // two-thousands dress on its walls, the tall window
    // band along the right wall, and the flat panels on
    // the desks.
    final bool era7Building = era7BuildingStanding(date);
    // The room's Era 9 form (Mockup 47): from January 1,
    // 2020 the panels stand one size past Era 8's — the
    // display board's measure grows on the same seat, in
    // the building Era 7 took, the layout unmoved.
    final bool era9Form = era9RoomFormStanding(date);
    final Rect exitRect = newBuilding ? _nbExitRect : _exitRect;
    final Rect staffRect = newBuilding ? _nbStaffRect : _staffRect;
    final Rect staffRisenRect = newBuilding
        ? _nbStaffRectRisen
        : _staffRectRisen;
    final Rect screenRect = newBuilding
        ? (era9Form ? _nbScreenRectEra9 : _nbScreenRect)
        : _screenRect;
    final Rect boardRect = newBuilding ? _nbBoardRect : _boardRect;
    final Rect tickerRect = newBuilding ? _nbTickerRect : _tickerRect;
    // The radio's form on this morning (the radio and
    // desk amendment): the era's own set, resolved at the
    // one place the room builds, and its seat with it —
    // on the larger head desk through the new building's
    // first three eras, beneath the staff board in every
    // other room where the set stands.
    final _RadioForm radioForm = _radioFormFor(date);
    final bool radioOnDesk = _radioOnDesk(radioForm);
    // The old building's seat follows the form (the
    // Radio Seat Plan): the console's seat entire, and
    // the fifties tabletop set's lower standing on the
    // same footprint in Era 3.
    final Rect radioRect = radioOnDesk
        ? _nbRadioOnDeskRect
        : (newBuilding
              ? _nbRadioRect
              : (radioForm == _RadioForm.tabletopOnStand
                    ? _radioTabletopRect
                    : _radioRect));
    // The room's Era 6 form (Mockup 41 v2): from January
    // 1, 1988 the television stands on its wall bracket
    // and the black box at rest on its memorial shelf —
    // a date-keyed form on the dress turns' pattern, in
    // the new building the era inherits.
    final bool era6Form = newBuilding && era6RoomFormStanding(date);
    // The workstations' seats in the room's Era 6 form
    // (Mockup 41 v6): the final painting's four seats
    // while the form stands, in the inherited building
    // before Era 7's move; the standing list in every
    // other year the screens stand.
    final List<Rect> workstationRects = (era6Form && !era7Building)
        ? _nbWorkstationRectsEra6
        : _nbWorkstationRects;
    // The room's Era 8 form (Decision 160; Mockup 45
    // v6): from January 1, 2009 the wide screen stands
    // as a flat display panel carrying a modern display
    // board's face, and the radio stands in its modern
    // desktop form on its table — a date-keyed
    // redressing on the same pattern, in the building
    // Era 7 took, the layout unmoved.
    final bool era8Form = era8RoomFormStanding(date);
    final Rect televisionRect = newBuilding
        ? (era6Form ? _nbTelevisionBracketRect : _nbTelevisionRect)
        : _televisionRect;
    final Rect clockRect = newBuilding ? _nbClockRect : _clockRect;
    final Rect paperRect = newBuilding ? _nbPaperRect : _paperRect;
    final Rect trayRect = newBuilding ? _nbTrayRect : _trayRect;
    final Rect ledgerRect = newBuilding ? _nbLedgerRect : _ledgerRect;
    final Rect bookRect = newBuilding ? _nbBookRect : _bookRect;
    final Rect assistantRect = newBuilding ? _nbAssistantRect : _assistantRect;
    final Rect settingsRect = newBuilding ? _nbSettingsRect : _settingsRect;
    // The head desk's larger form (the radio and desk
    // amendment): the new building's first three eras,
    // its left end carried left and its kneehole widened
    // (lib/technology.dart, largerDeskStanding). The
    // desk's measures read through this one resolution,
    // so the two forms never mix in one room.
    final bool largerDesk = largerDeskStanding(date);
    final List<Rect> drawerRects = newBuilding
        ? (largerDesk ? _nbDrawerRectsLarger : _nbDrawerRects)
        : _drawerRects;
    final Rect deskSurfaceRect = newBuilding
        ? (largerDesk ? _nbDeskSurfaceRectLarger : _nbDeskSurfaceRect)
        : const Rect.fromLTWH(0.30, 0.625, 0.665, 0.045);
    final Rect deskFrontRect = newBuilding
        ? (largerDesk ? _nbDeskFrontRectLarger : _nbDeskFrontRect)
        : const Rect.fromLTWH(0.31, 0.67, 0.645, 0.33);
    final Rect chairRect = newBuilding
        ? (largerDesk ? _nbChairRectLarger : _nbChairRect)
        : const Rect.fromLTWH(0.545, 0.79, 0.17, 0.205);
    final Rect telephoneRect = newBuilding
        ? _nbTelephoneRect
        : const Rect.fromLTWH(0.318, 0.645, 0.052, 0.09);
    final Rect lampRect = newBuilding
        ? _nbLampRect
        : const Rect.fromLTWH(0.527, 0.545, 0.042, 0.125);
    final Rect folderRect = newBuilding
        ? _nbFolderRect
        : const Rect.fromLTWH(0.743, 0.56, 0.034, 0.135);
    final Rect bookletRect = newBuilding
        ? _nbBookletRect
        : const Rect.fromLTWH(0.478, 0.652, 0.052, 0.043);
    // The kneehole and the desk panel, as scene measures:
    // the old building's stand where the built desk front
    // has always carried them.
    final Rect kneeholeRect = newBuilding
        ? (largerDesk ? _nbKneeholeRectLarger : _nbKneeholeRect)
        : const Rect.fromLTWH(0.49, 0.785, 0.26, 0.165);
    final Rect deskPanelRect = newBuilding
        ? _nbDeskPanelRect
        : const Rect.fromLTWH(0.715, 0.705, 0.24, 0.245);
    // The nameplate: top center in both buildings, its
    // foot clearing the screen cabinet's top rail — in
    // the new building the cabinet stands higher, so the
    // plate stands a little higher and shorter.
    final Rect nameplateRect = newBuilding
        ? const Rect.fromLTWH(0.365, 0.015, 0.27, 0.08)
        : const Rect.fromLTWH(0.36, 0.02, 0.28, 0.09);
    // The doors' faces at the standing surface's own
    // measures: in the coded room, the drawn fixtures'
    // rects above; in the painted room, the painting's
    // seats (the _painted measures beside the rect tables).
    // One resolution, read by every door and by the
    // nameplates' press rule, so the two never mix in one
    // room.
    final Rect doorBoardRect = paintedStanding ? _paintedBoardRect : boardRect;
    final Rect doorTickerRect = paintedStanding
        ? _paintedTickerRect
        : tickerRect;
    final Rect doorTrayRect = paintedStanding ? _paintedTrayRect : trayRect;
    final Rect doorLedgerRect = paintedStanding
        ? _paintedLedgerRect
        : ledgerRect;
    final Rect doorBookRect = paintedStanding ? _paintedBookRect : bookRect;
    final Rect doorStaffRect = paintedStanding
        ? _paintedStaffRect
        : (radioStanding ? staffRisenRect : staffRect);
    final Rect doorExitRect = paintedStanding ? _paintedExitRect : exitRect;
    final List<Rect> doorDrawerRects = paintedStanding
        ? _paintedDrawerRects
        : drawerRects;
    return Container(
      // The standing window frame of the mockups: dark wood
      // around the scene, with the brass rule inside it.
      decoration: BoxDecoration(
        color: _kWoodDark,
        border: Border.all(color: const Color(0xFF2A1A0D), width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AspectRatio(
              aspectRatio: 3 / 2,
              child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final Size size = constraints.biggest;
              Positioned at(Rect f, Widget child) {
                return Positioned(
                  left: f.left * size.width,
                  top: f.top * size.height,
                  width: f.width * size.width,
                  height: f.height * size.height,
                  child: child,
                );
              }

              // Every door's regions, gathered for the
              // nameplates' press rule (see _RoomDoor): a
              // press standing over a door's own region is
              // that door's press, taken by its region; a
              // plate's press counts only where no door's
              // region stands beneath the plate.
              final List<Rect> doorRects = <Rect>[
                if (transLuxStanding) screenRect,
                doorBoardRect,
                doorTickerRect,
                doorTrayRect,
                doorLedgerRect,
                doorBookRect,
                assistantRect,
                paperRect,
                // The radio's and the television's
                // regions stand among the doors' regions
                // (the News-Door Ruling, Dec 18, 2026):
                // both fixtures are faces of the
                // Newspaper door below, and the
                // nameplates' press rule reads them here.
                if (radioStanding) radioRect,
                if (televisionStanding) televisionRect,
                doorStaffRect,
                clockRect,
                settingsRect,
                doorExitRect,
                ...doorDrawerRects,
              ];

              return Stack(
                children: <Widget>[
                  // The drawn room: wall, lamps, furniture, and
                  // desk, all set dressing to the semantics
                  // tree — the doors below carry every name.
                  ExcludeSemantics(
                    child: Stack(
                      children: paintedStanding
                          ? <Widget>[
                              // The painted founding room
                              // (Decision 260): the production
                              // painting carries the room's
                              // fixed fabric entire, and two
                              // pieces of coded life stand over
                              // it here — the banker's lamp's
                              // glow on the desk, and the
                              // ticker's tape spilling from the
                              // painted dome. Both stand still:
                              // this build adds no motion of its
                              // own, and the standing Reduce
                              // Motion rules govern the room's
                              // life as they always have. The
                              // room's changing fixtures — the
                              // board's chalk, the clock's
                              // hands, the calendar's leaf, the
                              // plate's line, the figures, the
                              // paper, and the tray — stand
                              // after this stack, over the
                              // painting, in the room's order.
                              Positioned.fill(
                                child: Image.asset(
                                  'assets/images/office-1926-founding.webp',
                                  fit: BoxFit.fill,
                                ),
                              ),
                              Positioned(
                                left: size.width * 0.36,
                                top: size.height * 0.575,
                                width: size.width * 0.20,
                                height: size.height * 0.21,
                                child: CustomPaint(
                                  painter: _LampGlowPainter(),
                                ),
                              ),
                              Positioned(
                                left: size.width * 0.248,
                                top: size.height * 0.728,
                                width: size.width * 0.082,
                                height: size.height * 0.135,
                                child: CustomPaint(
                                  painter: _TapeSpillPainter(
                                    paper: dress.paper,
                                  ),
                                ),
                              ),
                            ]
                          : <Widget>[
                        // The wall: cream plaster over the deep
                        // green wainscot, a wood chair rail
                        // between them, and the picture rail's
                        // thin brass line above. Both fields
                        // take the room's dress: the plaster
                        // turns to the forties ivory and the
                        // wainscot to the war decade's olive
                        // past the palette turn. The fields are
                        // painted fields, not bare color boxes:
                        // a childless ColoredBox paints nothing
                        // under the standing toolchain (probe-
                        // verified in the Office Fidelity
                        // Build), which is why the room stood
                        // in the frame's dark wood where the
                        // mockup has plaster and paneling.
                        Positioned.fill(
                          child: Column(
                            children: <Widget>[
                              Expanded(
                                flex: 52,
                                child: _PlasterField(color: dress.wall),
                              ),
                              Container(height: 5, color: _kWoodMid),
                              Expanded(
                                flex: 48,
                                child: _WainscotField(color: dress.wainscot),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          top: size.height * 0.165,
                          child: Container(
                            height: 2,
                            color: kBrassGold.withValues(alpha: 0.5),
                          ),
                        ),
                        // The pendant lamps, rehung for the
                        // standard layout: the left lamp hangs
                        // in the clear wall between the staff
                        // board and the screen cabinet, the
                        // right lamp between the cabinet and
                        // the clock — each lantern clearing the
                        // fixture beside it.
                        // The new building's one lamp hangs in
                        // the clear wall between the staff board
                        // and the screen cabinet; no lamp hangs
                        // over the great wall, which stands
                        // clear and empty. The old building
                        // keeps its two lamps as built.
                        if (newBuilding)
                          at(
                            const Rect.fromLTWH(0.284, 0, 0.026, 0.10),
                            const _PendantLamp(),
                          ),
                        if (!newBuilding) ...<Widget>[
                          at(
                            const Rect.fromLTWH(0.318, 0, 0.05, 0.12),
                            const _PendantLamp(),
                          ),
                          at(
                            const Rect.fromLTWH(0.815, 0, 0.05, 0.115),
                            const _PendantLamp(),
                          ),
                        ],
                        // The wall furniture.
                        at(exitRect, const _WallDoor()),
                        at(
                          radioStanding ? staffRisenRect : staffRect,
                          _StaffBoard(dress: dress),
                        ),
                        if (transLuxStanding)
                          at(
                            screenRect,
                            era8Form
                                ? _DisplayBoard(
                                    entries: boardEntries,
                                    dress: dress,
                                  )
                                : _TransLuxScreen(lines: screenLines),
                          ),
                        at(
                          boardRect,
                          _QuotationBoard(entries: boardEntries, dress: dress),
                        ),
                        at(clockRect, _ClockCalendar(date: date, dress: dress)),
                        // The television console on the floor
                        // against the wall (Decision 138),
                        // while the firm holds the set: drawn
                        // before the assistant, who stands
                        // nearer the desk than the set, so
                        // her figure stands in front of its
                        // edge where the two meet.
                        if (televisionStanding)
                          at(
                            televisionRect,
                            _TelevisionConsole(
                              face: _televisionFaceFor(date),
                              marketProgramming:
                                  televisionMarketProgrammingStanding(date),
                              wallMounted: era6Form,
                            ),
                          ),
                        // The black box at rest on its
                        // memorial shelf beneath the bracket,
                        // in the room's Era 6 form (Mockup 41
                        // v2): the machine retired, its slot
                        // empty, while the service itself runs
                        // on in forms the room no longer shows.
                        if (era6Form && blackBoxStanding)
                          at(
                            _nbMemorialShelfRect,
                            _MemorialShelf(dress: dress),
                          ),
                        // The assistant stands at the desk's
                        // right end, behind the desk front.
                        at(
                          assistantRect,
                          _AssistantFigure(
                            look: assistantLook,
                            ageYears: assistantAgeYears,
                          ),
                        ),
                        // The radio beneath the staff
                        // board, while the firm holds the
                        // set and the set stands in this
                        // seat: the floor console of 1931 in
                        // its years (Eras 1 and 2), the
                        // fifties tabletop set on its stand
                        // in Era 3, the two-thousands
                        // desktop set on its stand in Era
                        // 7's building, and from Era 8's
                        // opening the modern desktop set on
                        // its side table (Decision 160;
                        // Mockup 45 v6). In the new
                        // building's first three eras the
                        // set stands on the head desk
                        // instead, and is drawn with the
                        // desk's dressing below; this seat
                        // stands empty in those years.
                        if (radioStanding && !radioOnDesk)
                          at(radioRect, _radioWidgetFor(radioForm)),
                        // The new building's fuller house and
                        // its kept places (Mockup 37 v4):
                        // the woven rug under the head desk,
                        // the two brokers' desks in the
                        // middle ground, and the two plain
                        // empty quotation stands — dressing
                        // only, no doors on any of them, and
                        // nothing standing against the great
                        // wall.
                        if (newBuilding) ...<Widget>[
                          at(
                            const Rect.fromLTWH(0.16, 0.905, 0.84, 0.09),
                            Container(
                              decoration: BoxDecoration(
                                color: kBrandNavy,
                                border: Border.all(
                                  color: const Color(0xFF8A3E12),
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          // The brokers' desks, and the
                          // emptied office's redressing
                          // (Decision 177): from the
                          // floor's closing of March 23,
                          // 2020 both desks stand bare;
                          // from the partial reopening of
                          // May 26, 2020 the first stands
                          // occupied and the second bare,
                          // and the second stands bare to
                          // the century's close — the
                          // room is never restored whole
                          // inside the span, as the
                          // research states it (Bug
                          // Sweep M-7, Dec 19, 2026).
                          for (
                            int desk = 0;
                            desk < _nbBrokerDeskRects.length;
                            desk++
                          )
                            at(
                              _nbBrokerDeskRects[desk],
                              _BrokerDesk(
                                emptied:
                                    officeEmptiedStanding(date) ||
                                    (desk == 1 &&
                                        officeReducedStanding(date)),
                              ),
                            ),
                          // The desk workstations (Decision
                          // 141), standing on the brokers'
                          // desks while the firm holds them:
                          // the room's computer screens, one
                          // per workstation taken, to the
                          // documented four.
                          for (
                            int screen = 0;
                            screen < workstationCount &&
                                screen < workstationRects.length;
                            screen++
                          )
                            at(
                              workstationRects[screen],
                              _DeskWorkstation(
                                key: ValueKey<String>(
                                  'room-workstation-${screen + 1}',
                                ),
                                dress: dress,
                                flatPanel: era7Building,
                              ),
                            ),
                          // The second quotation stand,
                          // beside the first broker's desk
                          // in the middle ground: it stands
                          // behind the head desk's back edge,
                          // as it has since the Era 4 build.
                          // The first stand stands in the
                          // left foreground and is drawn with
                          // the desk below.
                          at(
                            _nbQuotationStandRects[1],
                            const _QuotationStand(),
                          ),
                          // The personal glass as dressing
                          // (Decision 161): the smartphone
                          // on the head desk from Era 8's
                          // opening, and the tablet beside
                          // it from its sale morning of
                          // April 3, 2010 — the property of
                          // the person at the desk, no
                          // fixture, no price, no door on
                          // either.
                          if (era8Form)
                            at(
                              const Rect.fromLTWH(0.615, 0.688, 0.026, 0.052),
                              const _SmartphoneDressing(),
                            ),
                          if (tabletDressingStanding(date))
                            at(
                              const Rect.fromLTWH(0.775, 0.66, 0.048, 0.08),
                              const _TabletDressing(),
                            ),
                          // The reading machine's panel
                          // (Decision 176), standing on the
                          // head desk while the firm holds
                          // its service: a slim panel with
                          // the morning's reading on it,
                          // beside the desk's own machines —
                          // dressing of the fixture kind,
                          // no door on it.
                          if (readingMachineStanding)
                            at(
                              const Rect.fromLTWH(0.70, 0.665, 0.05, 0.07),
                              const _ReadingMachineDressing(),
                            ),
                        ],
                        // The desk: the standard layout's
                        // kneehole desk, spanning from the
                        // center to the right — its surface
                        // slab, then the front with its
                        // panels, and the drawer bank standing
                        // in the front's right section.
                        at(
                          deskSurfaceRect,
                          Container(
                            decoration: const BoxDecoration(
                              // The slab in the settled finish:
                              // its polished top catching the
                              // room's light (Office Fidelity
                              // Build).
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: <Color>[
                                  Color(0xFFB98D54),
                                  _kWoodLight,
                                  Color(0xFF75512F),
                                ],
                              ),
                            ),
                          ),
                        ),
                        at(
                          deskFrontRect,
                          Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: <Color>[
                                  Color(0xFF75512F),
                                  _kWoodMid,
                                  Color(0xFF54381E),
                                ],
                              ),
                            ),
                            child: Stack(
                              children: <Widget>[
                                // The left bank: three honest
                                // drawers with brass cup pulls —
                                // the drawers that carry the
                                // eggs (their doors stand at
                                // _drawerRects, the same
                                // measures).
                                for (int i = 0; i < 3; i++)
                                  Positioned(
                                    left:
                                        size.width *
                                        (drawerRects[i].left -
                                            deskFrontRect.left),
                                    top:
                                        size.height *
                                        (drawerRects[i].top -
                                            deskFrontRect.top),
                                    width: size.width * drawerRects[i].width,
                                    height: size.height * drawerRects[i].height,
                                    child: const _DeskDrawerFront(),
                                  ),
                                // The shallow drawer over the
                                // kneehole, the fourth egg's
                                // drawer.
                                Positioned(
                                  left:
                                      size.width *
                                      (drawerRects[3].left -
                                          deskFrontRect.left),
                                  top:
                                      size.height *
                                      (drawerRects[3].top - deskFrontRect.top),
                                  width: size.width * drawerRects[3].width,
                                  height: size.height * drawerRects[3].height,
                                  child: const _DeskDrawerFront(),
                                ),
                                // The kneehole: the dark recess
                                // the desk is sat at, beneath
                                // the shallow drawer, centered
                                // on the desk.
                                Positioned(
                                  left:
                                      size.width *
                                      (kneeholeRect.left - deskFrontRect.left),
                                  top:
                                      size.height *
                                      (kneeholeRect.top - deskFrontRect.top),
                                  width: size.width * kneeholeRect.width,
                                  height: size.height * kneeholeRect.height,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2A1A0D),
                                      border: Border.all(
                                        color: const Color(0xFF4A2F18),
                                        width: 2,
                                      ),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left:
                                      size.width *
                                      (deskPanelRect.left - deskFrontRect.left),
                                  top:
                                      size.height *
                                      (deskPanelRect.top - deskFrontRect.top),
                                  width: size.width * deskPanelRect.width,
                                  height: size.height * deskPanelRect.height,
                                  child: const _DeskPanel(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // The first quotation stand, in
                        // the left foreground beside the
                        // head desk's left end (Mockup 37
                        // v4): drawn standing in front of
                        // the desk's left corner, as the
                        // drawings seat it — in the desk's
                        // standing years nothing it stands
                        // over reaches it, and in the larger
                        // desk's years (the radio and desk
                        // amendment) the grown front would
                        // otherwise swallow its pedestal,
                        // the stand's place beside the
                        // desk's left end standing unchanged.
                        if (newBuilding)
                          at(
                            _nbQuotationStandRects[0],
                            const _QuotationStand(),
                          ),
                        // The swivel chair at the kneehole,
                        // centered on the desk: the desk is
                        // sittable, and the chair stands where
                        // the sitter sits.
                        at(chairRect, const _SwivelChair()),
                        at(settingsRect, const _DrawerBank()),
                        // The desk's dressing and its doors'
                        // objects: the ticker machine standing
                        // on the desk at its left — the glass
                        // dome of the founding service, or the
                        // black box after the conversion — its
                        // tape spilling over the desk's edge,
                        // and the telephone before it.
                        // In the room's Era 6 form the black
                        // box stands retired on its shelf
                        // (above), and its working place
                        // stands empty; every other morning
                        // the machine stands here as it has
                        // since the founding.
                        if (!(era6Form && blackBoxStanding))
                          at(
                            tickerRect,
                            _TickerMachine(
                              blackBox: blackBoxStanding,
                              dress: dress,
                            ),
                          ),
                        // The radio on the head desk, in
                        // the new building's first three
                        // eras (the radio and desk
                        // amendment): the era's set on the
                        // larger desk's new left section,
                        // the only object on that section,
                        // drawn standing on the desk among
                        // its dressing — the sixties
                        // tabletop set, the seventies
                        // desktop set, and the eighties
                        // desktop unit in their years.
                        if (radioStanding && radioOnDesk)
                          at(radioRect, _radioWidgetFor(radioForm)),
                        at(telephoneRect, _Telephone(dress: dress)),
                        at(paperRect, _MorningPaper(date: date, dress: dress)),
                        at(
                          trayRect,
                          _LetterTray(unreadCount: unreadCount, dress: dress),
                        ),
                        at(lampRect, const _BankerLamp()),
                        at(ledgerRect, _OpenLedger(dress: dress)),
                        // Era 3's deepening of State 6 in paper
                        // (the Era 3 groundwork, Section 4;
                        // Mockup 35 v3): the mutual fund
                        // statement folder and the monthly
                        // investment plan booklet standing
                        // beside the ledger on the desk, from
                        // the era's first morning.
                        if (date.compareTo(kFiftiesDressFrom) >= 0) ...<Widget>[
                          // Era 5's desk (Mockup 39): from the
                          // era's first morning the folder lies
                          // flat — one plain statement folder on
                          // the desk, the loose paper standing
                          // thinner in the book-entry age. The
                          // booklet stands as it stood.
                          if (date.compareTo(
                                const GameDate(year: 1975, month: 1, day: 1),
                              ) >=
                              0)
                            at(folderRect, _FlatStatementFolder(dress: dress))
                          else
                            at(folderRect, _FundFolder(dress: dress)),
                          at(bookletRect, _PlanBooklet(dress: dress)),
                        ],
                        at(bookRect, _GreenBook(dress: dress)),
                        // The Selectric at the head desk's
                        // right end in the new building
                        // (Mockup 37 v4): the typewriter
                        // priced from July 31, 1961 stands
                        // in the room from the move, on its
                        // place at the desk's right end.
                        // Dressing only, as it stands in the
                        // old room's catalog years — no door
                        // stands on it.
                        if (newBuilding)
                          at(_nbSelectricRect, const _SelectricTypewriter()),
                      ],
                    ),
                  ),
                  // The painted room's living fixtures
                  // (Decision 260), standing over the painting
                  // in the room's order: the board's chalk on
                  // the painted slate, the clock's hands and
                  // the calendar's leaf on the painted clock
                  // and page, the firm's line on the painted
                  // brass plate, the assistant at her standing
                  // seat, the Morning Paper on the desk, and
                  // the letter tray at its painted seat. The
                  // figures are the standing portrait painter's
                  // work, as in the coded room — the character
                  // creator's combinations cannot be painted,
                  // and no figure stands in the painting.
                  if (paintedStanding) ...<Widget>[
                    at(
                      _paintedSlateRect,
                      _PaintedBoardChalk(
                        entries: boardEntries,
                        dress: dress,
                      ),
                    ),
                    Positioned.fill(
                      child: _PaintedClockCalendar(
                        key: const ValueKey<String>('room-calendar'),
                        date: date,
                        dress: dress,
                        size: size,
                      ),
                    ),
                    at(
                      _paintedPlateFieldRect,
                      _PaintedPlateText(
                        firmName: firmName,
                        line:
                            '${formatPaperDate(date)} · '
                            'Cash ${formatCents(cashCents)}',
                      ),
                    ),
                    at(
                      assistantRect,
                      _AssistantFigure(
                        look: assistantLook,
                        ageYears: assistantAgeYears,
                      ),
                    ),
                    at(paperRect, _MorningPaper(date: date, dress: dress)),
                    at(
                      doorTrayRect,
                      _LetterTray(unreadCount: unreadCount, dress: dress),
                    ),
                  ],
                  // The firm nameplate stands on the back wall:
                  // information, not a door — the standing
                  // firm's own name, the date in full, and its
                  // cash, in the drawing's own form. In the
                  // painted room the plate is the painting's
                  // own, and the code's line stands on it
                  // above, in the plate's blank field.
                  if (!paintedStanding)
                    at(
                      nameplateRect,
                      _RoomNameplate(
                        firmName: firmName,
                        line:
                            '${formatPaperDate(date)} · '
                            'Cash ${formatCents(cashCents)}',
                      ),
                    ),
                  // The doors: one traversal group over the
                  // scene, in the room's reading order — the
                  // house's business first, the way out last.
                  Positioned.fill(
                    child: FocusTraversalGroup(
                      policy: OrderedTraversalPolicy(),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          _RoomDoor(
                            label: 'Trading Floor',
                            semanticsLabel: 'Trading Floor',
                            onPressed: onTradingFloor,
                            size: size,
                            dress: dress,
                            sceneRects: doorRects,
                            // The door's faces: the screen
                            // while it stands, the board at
                            // its one place in the standard
                            // layout, and the ticker on the
                            // desk — one door between them, as
                            // the mapping has always carried it.
                            rects: <Rect>[
                              if (transLuxStanding) screenRect,
                              doorBoardRect,
                              doorTickerRect,
                            ],
                            order: 1,
                            anchorKey: const ValueKey<String>(
                              'room-door-trading-floor',
                            ),
                          ),
                          _RoomDoor(
                            label: 'Messages',
                            semanticsLabel: unreadCount > 0
                                ? 'Messages, $unreadCount unread'
                                : 'Messages',
                            onPressed: onMessages,
                            size: size,
                            dress: dress,
                            sceneRects: doorRects,
                            rects: <Rect>[doorTrayRect],
                            order: 3,
                            anchorKey: const ValueKey<String>(
                              'room-door-messages',
                            ),
                          ),
                          _RoomDoor(
                            label: 'Your Portfolio',
                            semanticsLabel: 'Your Portfolio',
                            onPressed: onPortfolio,
                            size: size,
                            dress: dress,
                            sceneRects: doorRects,
                            rects: <Rect>[doorLedgerRect],
                            order: 4,
                            anchorKey: const ValueKey<String>(
                              'room-door-portfolio',
                            ),
                          ),
                          _RoomDoor(
                            label: 'Client Book',
                            semanticsLabel: 'Client Book',
                            onPressed: onClientBook,
                            size: size,
                            dress: dress,
                            sceneRects: doorRects,
                            rects: <Rect>[doorBookRect],
                            order: 5,
                            anchorKey: const ValueKey<String>(
                              'room-door-client-book',
                            ),
                          ),
                          _RoomDoor(
                            label: 'Talk to the Assistant',
                            semanticsLabel: 'Talk to the Assistant',
                            onPressed: onAssistant,
                            size: size,
                            dress: dress,
                            sceneRects: doorRects,
                            rects: <Rect>[assistantRect],
                            order: 6,
                            labelAlign: _RoomLabelAlign.end,
                            anchorKey: const ValueKey<String>(
                              'room-door-assistant',
                            ),
                          ),
                          // The morning paper's door stands
                          // here in the stack — after the
                          // assistant's — because in the
                          // standard layout the paper stands
                          // on the desk before her, and where
                          // their regions overlap the paper's
                          // door is the one a press reaches.
                          // Its traversal order is unchanged:
                          // the room's second door, as the
                          // mapping has always carried it.
                          // The door's faces (the News-Door
                          // Ruling, Dec 18, 2026): the paper,
                          // and the radio and the television
                          // wherever those fixtures stand —
                          // the room's three carriers of the
                          // day's news under one door, on the
                          // Trading Floor door's multi-face
                          // pattern, in every built room.
                          _RoomDoor(
                            label: 'The Newspaper',
                            semanticsLabel: 'The Newspaper',
                            onPressed: onNewspaper,
                            size: size,
                            dress: dress,
                            sceneRects: doorRects,
                            rects: <Rect>[
                              paperRect,
                              if (radioStanding) radioRect,
                              if (televisionStanding) televisionRect,
                            ],
                            order: 2,
                            // The paper stands at the room's
                            // right edge, so its plate hugs
                            // the band's right edge, standing
                            // over the paper itself.
                            labelAlign: _RoomLabelAlign.end,
                            anchorKey: const ValueKey<String>(
                              'room-door-newspaper',
                            ),
                          ),
                          _RoomDoor(
                            label: 'Staffing',
                            semanticsLabel: 'Staffing',
                            onPressed: onStaffing,
                            size: size,
                            dress: dress,
                            sceneRects: doorRects,
                            // The door follows its board: at
                            // the standing place, and at the
                            // risen place while the radio
                            // stands (the placement rule) — and
                            // at the painting's place while the
                            // painted room stands.
                            rects: <Rect>[doorStaffRect],
                            order: 7,
                            anchorKey: const ValueKey<String>(
                              'room-door-staffing',
                            ),
                          ),
                          _RoomDoor(
                            label: 'Advance to Next Week',
                            semanticsLabel: 'Advance to Next Week',
                            onPressed: onAdvance,
                            size: size,
                            dress: dress,
                            sceneRects: doorRects,
                            rects: <Rect>[clockRect],
                            order: 8,
                            anchorKey: const ValueKey<String>(
                              'room-door-advance',
                            ),
                          ),
                          _RoomDoor(
                            label: 'Settings',
                            semanticsLabel: 'Settings',
                            onPressed: onSettings,
                            size: size,
                            dress: dress,
                            sceneRects: doorRects,
                            rects: <Rect>[settingsRect],
                            order: 9,
                            anchorKey: const ValueKey<String>(
                              'room-door-settings',
                            ),
                          ),
                          _RoomDoor(
                            label: 'Leave the Office',
                            semanticsLabel: 'Leave the Office',
                            onPressed: onExit,
                            size: size,
                            dress: dress,
                            sceneRects: doorRects,
                            rects: <Rect>[doorExitRect],
                            order: 10,
                            labelAlign: _RoomLabelAlign.start,
                            anchorKey: const ValueKey<String>('room-door-exit'),
                          ),
                          // The desk drawers' eggs (ruled
                          // Dec 12, 2026): each drawer works,
                          // and each conceals its own small
                          // surprise. They stand last in the
                          // room's order — play, after the
                          // house's business and the way out.
                          for (int i = 0; i < doorDrawerRects.length; i++)
                            _RoomDoor(
                              label: _drawerLabels[i],
                              semanticsLabel:
                                  '${_drawerLabels[i]} — a desk drawer',
                              onPressed: () {
                                onDrawerEgg(i);
                              },
                              size: size,
                              dress: dress,
                              sceneRects: doorRects,
                              rects: <Rect>[doorDrawerRects[i]],
                              order: 11.0 + i,
                              anchorKey: ValueKey<String>('room-drawer-$i'),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
              ),
            ),
            // The painted frame's foot rail (Decision 260;
            // Mockup 53's composition): inside the frame,
            // below the room, a slim navy rail carrying the
            // firm's four standing facts — head broker,
            // assistant, difficulty, broker pay — so the
            // desktop surface is one screen, room and record
            // together, with nothing below the frame. It
            // stands only where the painted room stands.
            if (paintedStanding && railFacts != null)
              _PaintedFootRail(facts: railFacts!),
          ],
        ),
      ),
    );
  }
}

/// The quotations board's chalk in the painted room
/// (Decision 260): the painting carries the slate and its
/// frame, and the code lays the chalk on the slate's writing
/// surface — the header, the rule, and the firm's own names
/// and prices under the board law, in the coded board's own
/// arrangement, with the chalk stick standing at the slate's
/// lower right, as the painting sets it. On the founding
/// morning the board stands empty under the board law, and
/// the chalk is the ruled lines alone.
class _PaintedBoardChalk extends StatelessWidget {
  const _PaintedBoardChalk({required this.entries, required this.dress});

  /// The board's chalk, under the board law.
  final List<BoardEntry> entries;

  /// The room's dress: the chalk takes the room's paper tone.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    const double nameSize = 13;
    final int split = (entries.length + 1) ~/ 2;
    List<Widget> column(int from, int to) {
      return <Widget>[
        for (int i = from; i < to; i++) ...<Widget>[
          if (i > from) const SizedBox(height: 3),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  entries[i].chalkName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: brandSerif(
                    fontSize: nameSize,
                    color: dress.paper,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                entries[i].priceText,
                style: brandSerif(
                  fontSize: nameSize,
                  color: dress.paper,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Container(height: 1, color: dress.paper.withValues(alpha: 0.28)),
        ],
      ];
    }

    return Container(
      key: const ValueKey<String>('room-quotations-board'),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 428,
          height: 205,
          child: Stack(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
                child: Column(
                  children: <Widget>[
                    Text(
                      'QUOTATIONS',
                      style: brandSerif(
                        fontSize: 14,
                        color: dress.paper,
                        letterSpacing: 5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      width: 118,
                      height: 2,
                      color: dress.paper.withValues(alpha: 0.45),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: entries.isEmpty
                          ? Row(
                              children: <Widget>[
                                for (int col = 0; col < 2; col++) ...<Widget>[
                                  if (col > 0) const SizedBox(width: 18),
                                  Expanded(
                                    child: Column(
                                      children: <Widget>[
                                        for (
                                          int row = 0;
                                          row < 6;
                                          row++
                                        ) ...<Widget>[
                                          if (row > 0) const Spacer(),
                                          Container(
                                            height: 2,
                                            color: dress.paper.withValues(
                                              alpha: 0.5,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: column(0, split),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: column(split, entries.length),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
              // The chalk stick on the slate's lower ledge, at
              // its right hand, as the painting sets it.
              Positioned(
                right: 14,
                bottom: 1,
                child: Transform.rotate(
                  angle: -0.03,
                  child: Container(
                    width: 26,
                    height: 4,
                    decoration: BoxDecoration(
                      color: dress.paper,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x400F0803),
                          blurRadius: 1,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The clock's hands and the calendar's leaf in the painted
/// room (Decision 260): the painting carries the clock's case
/// and face and the calendar page with its red band, and the
/// code lays what changes — the hands at five past nine, the
/// room's standing hour, in the coded face's own form, and
/// the date leaf on the page. The leaf follows the coded
/// form (the month on the band, the day large in the deep
/// rust, the weekday plain beneath it) at the painting's
/// measure: the year rides the band under the month, and the
/// form completes above the assistant's panel, as the coded
/// form completes above it. The pad's printed month grid
/// stands in neither room's reading — in the coded room it
/// is dressing below the form, largely behind her panel; on
/// the painted page it would stand wholly behind it, and it
/// is left unlaid.
class _PaintedClockCalendar extends StatelessWidget {
  const _PaintedClockCalendar({
    super.key,
    required this.date,
    required this.dress,
    required this.size,
  });

  final GameDate date;

  /// The room's dress: the leaf takes the room's paper, ink,
  /// and word red, as the coded leaf does.
  final _RoomDress dress;

  /// The scene's size, against which the painted clock and
  /// page are laid at their measured fractions.
  final Size size;

  @override
  Widget build(BuildContext context) {
    final String weekday =
        kWeekdayNames[DateTime(date.year, date.month, date.day).weekday - 1];
    final double side = _OfficeRoom._paintedClockSide * size.height;
    final Offset center = Offset(
      _OfficeRoom._paintedClockCenter.dx * size.width,
      _OfficeRoom._paintedClockCenter.dy * size.height,
    );
    return Stack(
      children: <Widget>[
        Positioned(
          left: center.dx - side / 2,
          top: center.dy - side / 2,
          width: side,
          height: side,
          child: _PaintedClockHands(dress: dress),
        ),
        Positioned(
          // The leaf stands on the painting's calendar page
          // (its measure stands with the rect tables): the
          // form is laid from the page's red band, at the
          // band's own top.
          left: size.width * _OfficeRoom._paintedCalendarPageRect.left,
          top: size.height * 0.216,
          width: size.width * _OfficeRoom._paintedCalendarPageRect.width,
          height: size.height * 0.197,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 101,
              height: 140,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // The month on the painting's red band, the
                  // year beneath it in the band's own field.
                  SizedBox(
                    height: 33,
                    child: Stack(
                      children: <Widget>[
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 3,
                          child: Text(
                            kMonthNames[date.month - 1].toUpperCase(),
                            textAlign: TextAlign.center,
                            style: brandSerif(
                              fontSize: 11,
                              color: dress.paper,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                              height: 1.15,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 2,
                          child: Text(
                            '${date.year}',
                            textAlign: TextAlign.center,
                            style: brandSerif(
                              fontSize: 8,
                              color: dress.paper.withValues(alpha: 0.92),
                              height: 1.15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${date.day}',
                    style: brandSerif(
                      fontSize: 17,
                      color: dress.wordRed,
                      fontWeight: FontWeight.w700,
                      height: 1.05,
                    ),
                  ),
                  Container(
                    width: 54,
                    height: 1,
                    margin: const EdgeInsets.symmetric(vertical: 1),
                    color: dress.ink.withValues(alpha: 0.35),
                  ),
                  Text(
                    weekday,
                    style: brandSerif(
                      fontSize: 9.5,
                      color: dress.ink,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The clock's hands alone, in the coded face's form (five
/// past nine, the room's standing hour; _ClockFace): the
/// painting carries the face and its numerals, and the hands
/// and the brass center are laid over it.
class _PaintedClockHands extends StatelessWidget {
  const _PaintedClockHands({required this.dress});

  /// The room's dress: the hands take the room's ink.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double side = constraints.biggest.shortestSide;
        final Offset center = Offset(side / 2, side / 2);
        Widget hand(double degrees, double length, double width) {
          return Positioned(
            left: center.dx - width / 2,
            top: center.dy - length,
            width: width,
            height: length,
            child: Transform.rotate(
              angle: degrees * math.pi / 180,
              alignment: Alignment.bottomCenter,
              child: Container(
                decoration: BoxDecoration(
                  color: dress.ink,
                  borderRadius: BorderRadius.circular(width / 2),
                ),
              ),
            ),
          );
        }

        return Stack(
          children: <Widget>[
            hand(272.5, side * 0.24, side * 0.045),
            hand(30, side * 0.40, side * 0.033),
            Center(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: kBrassDeep,
                  shape: BoxShape.circle,
                ),
                child: SizedBox(width: side * 0.09, height: side * 0.09),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The firm's line on the painted brass plate (Decision
/// 260): the painting carries the plaque with its field left
/// blank, and the code lays the firm's name and its standing
/// line in the field, in the plate's own dark lettering at
/// the painting's measure.
class _PaintedPlateText extends StatelessWidget {
  const _PaintedPlateText({required this.firmName, required this.line});

  final String firmName;

  /// The standing line: the date in full and the firm's cash,
  /// in the nameplate's own form.
  final String line;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: 187,
        height: 33,
        child: Stack(
          children: <Widget>[
            Positioned(
              left: 0,
              right: 0,
              top: 2,
              child: Text(
                firmName,
                textAlign: TextAlign.center,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: brandSerif(
                  fontSize: 13.5,
                  color: const Color(0xFF3A2410),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  height: 1.15,
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 2,
              child: Text(
                line,
                textAlign: TextAlign.center,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: brandSerif(
                  fontSize: 8.5,
                  color: const Color(0xFF4A2E14),
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The painted frame's foot rail (Decision 260; Mockup 53's
/// composition): a slim navy rail inside the frame, below
/// the room, carrying the firm's four standing facts — the
/// head broker, the assistant with her standing title, the
/// difficulty, and the broker pay in its short form — labels
/// in brass over values in cream, in the frame harness's
/// measures. The facts stand here and nowhere else on the
/// page: the record column below the frame leaves them to
/// the rail.
class _PaintedFootRail extends StatelessWidget {
  const _PaintedFootRail({required this.facts});

  final _RailFacts facts;

  @override
  Widget build(BuildContext context) {
    Widget cell(int flex, String label, String value) {
      return Expanded(
        flex: flex,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: brandSerif(
                fontSize: 10.5,
                color: kBrassGold,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.8,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                softWrap: false,
                style: brandSerif(
                  fontSize: 15.5,
                  color: kPaperCream,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget divider() {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Container(
          width: 1,
          height: 34,
          color: kBrassDeep.withValues(alpha: 0.65),
        ),
      );
    }

    return Container(
      height: 54,
      decoration: const BoxDecoration(
        color: kBrandNavy,
        border: Border(top: BorderSide(color: kBrassGold, width: 2.5)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: <Widget>[
          cell(1, 'Head Broker', facts.headBroker),
          divider(),
          cell(2, 'Assistant', facts.assistant),
          divider(),
          cell(1, 'Difficulty', facts.difficulty),
          divider(),
          cell(1, 'Broker Pay', facts.brokerPay),
        ],
      ),
    );
  }
}

/// The banker's lamp's glow in the painted room: a warm
/// light standing over the painting where the painted shade
/// hangs, and its lit pool on the desk beneath. Still life,
/// laid once — the painting's own light, warmed by the code.
class _LampGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Rect glow = Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.40),
      width: size.width * 0.92,
      height: size.height * 0.62,
    );
    canvas.drawOval(
      glow,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[Color(0x59FFDF9E), Color(0x00FFDF9E)],
        ).createShader(glow),
    );
    final Rect pool = Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.80),
      width: size.width * 0.70,
      height: size.height * 0.30,
    );
    canvas.drawOval(
      pool,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[Color(0x33FFD98A), Color(0x00FFD98A)],
        ).createShader(pool),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The ticker's tape in the painted room: a strip of the
/// room's paper spilling from the painted dome's slot, over
/// the desk, and curling at the desk's edge — the coded life
/// the layer rule names, standing still over the painting.
class _TapeSpillPainter extends CustomPainter {
  const _TapeSpillPainter({required this.paper});

  /// The tape's paper tone, from the room's dress.
  final Color paper;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path strip = Path()
      ..moveTo(w * 0.80, h * 0.10)
      ..cubicTo(w * 0.62, h * 0.30, w * 0.38, h * 0.52, w * 0.24, h * 0.74)
      ..quadraticBezierTo(w * 0.18, h * 0.86, w * 0.27, h * 0.93);
    canvas.drawPath(
      strip,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.125
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x590F0803),
    );
    canvas.drawPath(
      strip,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.105
        ..strokeCap = StrokeCap.round
        ..color = paper.withValues(alpha: 0.92),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Where a door's nameplate hangs against its fixture: centered
/// over it for the room's inner doors, set to the fixture's own
/// edge for the two doors at the room's edges, so the plate
/// never runs past the scene.
enum _RoomLabelAlign { start, center, end }

/// One door of the room: a fixture's region (or two, for the
/// quotation board and its ticker, which are one door between
/// them) carrying the door's name three ways — as its semantics
/// label at all times, and as a drawn nameplate on hover and on
/// keyboard focus alike, with the brass outline of the approved
/// drawing's hover treatment standing in both states. The
/// nameplate stands in the tree in every state, at rest
/// transparent, so the door is found and pressed by its name
/// the same way in every state; its center stands over the
/// fixture's heart, so a press aimed at the name lands on the
/// door.
class _RoomDoor extends StatefulWidget {
  const _RoomDoor({
    required this.label,
    required this.semanticsLabel,
    required this.onPressed,
    required this.size,
    required this.dress,
    required this.rects,
    required this.order,
    required this.sceneRects,
    this.labelAlign = _RoomLabelAlign.center,
    this.anchorKey,
  });

  /// The nameplate's words, in the drawing's own form.
  final String label;

  /// The door's name to assistive technology, carrying state
  /// where the door has any (the tray's unread count).
  final String semanticsLabel;

  final VoidCallback onPressed;

  /// The scene's size, against which the door's fractional
  /// regions are laid.
  final Size size;

  /// The room's dress on the standing morning: the
  /// nameplate's paper and ink take the room's tones, so the
  /// plate turns with the room at the palette turn.
  final _RoomDress dress;

  /// The door's regions, as fractions of the scene. The first
  /// is the anchor: the nameplate hangs on it, and the key the
  /// tests press stands on it.
  final List<Rect> rects;

  /// The door's place in the room's traversal order.
  final double order;

  /// Every door's regions in the room, this door's included:
  /// the nameplate's press rule reads them (see the plate in
  /// the state below).
  final List<Rect> sceneRects;

  final _RoomLabelAlign labelAlign;

  final ValueKey<String>? anchorKey;

  @override
  State<_RoomDoor> createState() => _RoomDoorState();
}

class _RoomDoorState extends State<_RoomDoor> {
  final FocusNode _focusNode = FocusNode();
  bool _hovered = false;
  bool _focused = false;
  bool _plateArmed = false;

  /// The nameplate's press rule: a press on the plate counts
  /// as this door's press only where no door's region stands
  /// beneath the plate. Where a region does stand there —
  /// this door's own, or a neighbour's whose plate the
  /// drawing sets beside it — the press is that region's,
  /// and the plate lets it through untouched.
  bool _platePressStands(Offset globalPosition) {
    final RenderObject? render = context.findRenderObject();
    if (render is! RenderBox) {
      return true;
    }
    final Offset scenePoint = render.globalToLocal(globalPosition);
    final Offset fraction = Offset(
      scenePoint.dx / widget.size.width,
      scenePoint.dy / widget.size.height,
    );
    return !widget.sceneRects.any((Rect rect) => rect.contains(fraction));
  }

  void _plateDown(PointerDownEvent event) {
    _plateArmed = _platePressStands(event.position);
  }

  void _plateUp(PointerUpEvent event) {
    if (_plateArmed && _platePressStands(event.position)) {
      widget.onPressed();
    }
    _plateArmed = false;
  }

  bool get _active => _hovered || _focused;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter ||
            event.logicalKey == LogicalKeyboardKey.space)) {
      widget.onPressed();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final Size size = widget.size;
    final Rect anchor = widget.rects.first;
    // The nameplate's band: a fixed measure laid against the
    // anchor — centered on it, or set to its edge at the room's
    // edges — and kept inside the scene, so the plate's own
    // center stands over the fixture's heart.
    const double bandWidth = 340;
    final double maxLeft = math.max(0, size.width - bandWidth);
    double bandLeft;
    switch (widget.labelAlign) {
      case _RoomLabelAlign.start:
        bandLeft = anchor.left * size.width;
      case _RoomLabelAlign.end:
        bandLeft = (anchor.left + anchor.width) * size.width - bandWidth;
      case _RoomLabelAlign.center:
        bandLeft =
            (anchor.left + anchor.width / 2) * size.width - bandWidth / 2;
    }
    final double unclampedBandLeft = bandLeft;
    bandLeft = bandLeft.clamp(0, maxLeft).toDouble();
    // When the clamp moves a centered band — a fixture standing
    // near the room's edge, as the clock and calendar stand at
    // the far right in the standard layout — the plate is laid
    // inside the band so its own center still stands over the
    // fixture's heart, as the band's comment above states: a
    // press on the plate's heart reaches the door beneath it.
    final Alignment? centeredPlateAlignment =
        widget.labelAlign == _RoomLabelAlign.center &&
            bandLeft != unclampedBandLeft
        ? Alignment(
            (((anchor.left + anchor.width / 2) * size.width - bandLeft) /
                        bandWidth *
                        2 -
                    1)
                .clamp(-1, 1)
                .toDouble(),
            0,
          )
        : null;
    return Positioned.fill(
      child: FocusTraversalOrder(
        order: NumericFocusOrder(widget.order),
        child: Semantics(
          button: true,
          label: widget.semanticsLabel,
          onTap: widget.onPressed,
          child: ExcludeSemantics(
            child: Focus(
              focusNode: _focusNode,
              onFocusChange: (bool focused) {
                setState(() {
                  _focused = focused;
                });
              },
              onKeyEvent: _onKey,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  for (int i = 0; i < widget.rects.length; i++)
                    Positioned(
                      left: widget.rects[i].left * size.width,
                      top: widget.rects[i].top * size.height,
                      width: widget.rects[i].width * size.width,
                      height: widget.rects[i].height * size.height,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (event) {
                          setState(() {
                            _hovered = true;
                          });
                        },
                        onExit: (event) {
                          setState(() {
                            _hovered = false;
                          });
                        },
                        child: GestureDetector(
                          key: i == 0 ? widget.anchorKey : null,
                          behavior: HitTestBehavior.opaque,
                          onTap: widget.onPressed,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _active
                                  ? kBrassGold.withValues(alpha: 0.10)
                                  : const Color(0x00000000),
                              border: Border.all(
                                color: _active
                                    ? kBrassGold.withValues(alpha: 0.95)
                                    : const Color(0x00000000),
                                width: 3,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    left: bandLeft,
                    // The plate stands at the fixture's own
                    // top edge: set lower, its heart would
                    // stand over the next fixture down the
                    // desk — the tray's plate over the open
                    // ledger beside it, in the standard
                    // layout's close desk work.
                    top: anchor.top * size.height,
                    width: bandWidth,
                    // The plate is the door's name, and a press
                    // aimed at the name lands on the door (the
                    // class comment's own terms): where a
                    // fixture stands at the room's edge, the
                    // clamped band can set the plate's heart
                    // past the fixture's own region — the
                    // clock and calendar at the far right in
                    // the standard layout. The press stands on
                    // the painted plate alone, not on the band
                    // at large, and it counts only where no
                    // door's region stands beneath the plate
                    // (the state's press rule): a neighbour's
                    // region keeps its own press, and this
                    // door's own region takes the press itself
                    // where the plate stands over it.
                    child: Opacity(
                      opacity: _active ? 1 : 0,
                      child: Align(
                        // The plate hugs the band's edge the
                        // band itself was laid against, so the
                        // plate stands over the fixture at the
                        // room's edges as it does at its heart.
                        alignment:
                            centeredPlateAlignment ??
                            switch (widget.labelAlign) {
                              _RoomLabelAlign.start => Alignment.centerLeft,
                              _RoomLabelAlign.end => Alignment.centerRight,
                              _RoomLabelAlign.center => Alignment.center,
                            },
                        child: Listener(
                          behavior: HitTestBehavior.translucent,
                          onPointerDown: _plateDown,
                          onPointerUp: _plateUp,
                          // The plate's painting takes no
                          // presses of its own: the press falls
                          // through to the regions beneath, and
                          // the listener hears it on its way.
                          child: IgnorePointer(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: <Color>[
                                    widget.dress.plateLight,
                                    widget.dress.plateDeep,
                                  ],
                                ),
                                border: Border.all(
                                  color: kBrassDeep,
                                  width: 2.5,
                                ),
                                borderRadius: BorderRadius.circular(7),
                                boxShadow: const <BoxShadow>[
                                  BoxShadow(
                                    color: Color(0x730F0803),
                                    blurRadius: 8,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Text(
                                widget.label,
                                maxLines: 1,
                                softWrap: false,
                                style: brandSerif(
                                  fontSize: 16.5,
                                  color: widget.dress.ink,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The firm nameplate: a brass plaque on the back wall carrying
/// the firm's name and its standing line — the date in full
/// and the firm's cash — as a header to the room. It is
/// information, not a door, and it is never a hover: it stands.
class _RoomNameplate extends StatelessWidget {
  const _RoomNameplate({required this.firmName, required this.line});

  final String firmName;
  final String line;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFE7C96B),
            Color(0xFFD2A636),
            Color(0xFFB98A24),
          ],
        ),
        border: Border.all(color: const Color(0xFF8A6414), width: 2),
        borderRadius: BorderRadius.circular(6),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x4D0F0803),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Semantics(
        header: true,
        // The plate's measure is the drawing's (the standard
        // layout's nameplate band); at small scene sizes the
        // two lines scale down to the band together, as the
        // name alone already did, rather than spilling past
        // the brass.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                firmName,
                maxLines: 1,
                style: brandSerif(
                  fontSize: 21,
                  color: kBrandNavy,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                line,
                maxLines: 1,
                style: brandSerif(fontSize: 13, color: kBrandNavy),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A pendant lamp of the room: a cord and a brass lantern with
/// its warm glow, hanging at a lantern's own measure in its
/// ground — the settled room's painting hangs small lamps,
/// where the first drawing filled the whole ground with the
/// lantern and read as a glowing panel (Office Fidelity
/// Build). Dressing only.
class _PendantLamp extends StatelessWidget {
  const _PendantLamp();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Expanded(flex: 3, child: Container(width: 2, color: _kWoodDark)),
        Expanded(
          flex: 4,
          child: Center(
            child: FractionallySizedBox(
              widthFactor: 0.58,
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const RadialGradient(
                      colors: <Color>[Color(0xFFFFE9A8), Color(0xFFD2A636)],
                    ),
                    border: Border.all(color: kBrassDeep, width: 2),
                    borderRadius: BorderRadius.circular(7),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x59D2A636),
                        blurRadius: 16,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The office door, drawn: wood, GLAZED — four clear glass
/// panes in its upper half looking into the firm's bullpen
/// beyond, in the standard layout's form (Mockups 29 v9,
/// 33 v2, 35 v3) — panels below, and a brass knob. The
/// exit's furniture (the Exit Door Ruling).
class _WallDoor extends StatelessWidget {
  const _WallDoor();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double w = constraints.maxWidth;
        final double h = constraints.maxHeight;
        // One pane of the glazing: glass over the bullpen
        // standing beyond — in the settled room's finish
        // (Mockup 29 v13; Office Fidelity Build) the panes
        // look into the clerks' room itself: its warm light,
        // its desk rows with their green banker's lamps,
        // its hanging lamps, and a clerk's soft figure,
        // unfocused through the glass and carrying no
        // information. Three standings of the scene serve
        // the four panes.
        Widget pane(int glowSpot) {
          return Container(
            decoration: BoxDecoration(
              border: Border.all(color: _kWoodDark, width: 2),
              borderRadius: BorderRadius.circular(2),
            ),
            clipBehavior: Clip.antiAlias,
            child: CustomPaint(
              painter: _BullpenPanePainter(glowSpot),
              child: const SizedBox.expand(),
            ),
          );
        }

        // One raised panel of the door's lower half: a
        // molding groove around a lit wooden face.
        Widget panel() {
          return Container(
            decoration: BoxDecoration(
              color: _kWoodDark,
              borderRadius: BorderRadius.circular(2),
            ),
            padding: const EdgeInsets.all(2.5),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0xFF7A5133), Color(0xFF5F3D20)],
                ),
                border: Border.all(color: const Color(0xFF8A6136), width: 1),
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: <Color>[Color(0xFF75512F), _kWoodMid, Color(0xFF5F3D20)],
            ),
            border: Border.all(color: _kWoodDark, width: 3),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Stack(
            children: <Widget>[
              Positioned(
                left: w * 0.09,
                right: w * 0.09,
                top: h * 0.04,
                height: h * 0.30,
                child: Row(
                  children: <Widget>[
                    Expanded(child: pane(0)),
                    const SizedBox(width: 4),
                    Expanded(child: pane(1)),
                  ],
                ),
              ),
              Positioned(
                left: w * 0.09,
                right: w * 0.09,
                top: h * 0.355,
                height: h * 0.115,
                child: Row(
                  children: <Widget>[
                    Expanded(child: pane(2)),
                    const SizedBox(width: 4),
                    Expanded(child: pane(0)),
                  ],
                ),
              ),
              Positioned(
                left: w * 0.09,
                right: w * 0.09,
                top: h * 0.50,
                height: h * 0.24,
                child: panel(),
              ),
              Positioned(
                left: w * 0.09,
                right: w * 0.09,
                bottom: h * 0.04,
                height: h * 0.16,
                child: panel(),
              ),
              // The knob on its backplate.
              Positioned(
                right: w * 0.045,
                top: h * 0.462,
                child: Container(
                  width: 13,
                  height: 34,
                  decoration: BoxDecoration(
                    color: kBrassDeep,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              Positioned(
                right: w * 0.06,
                top: h * 0.485,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: <Color>[Color(0xFFE5C266), kBrassGold],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(width: 11, height: 11),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The bullpen seen through one of the door's panes: the
/// clerks' room in soft focus — its warm light, a bright back
/// window, desk rows with green banker's lamps, a hanging
/// lamp, and a clerk's figure — drawn at three standings for
/// the four panes. Dressing only; nothing in it is read.
class _BullpenPanePainter extends CustomPainter {
  _BullpenPanePainter(this.variant);

  /// Which standing of the scene this pane carries (0–2).
  final int variant;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect field = Offset.zero & size;
    canvas.drawRect(
      field,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFD5CCAB), Color(0xFFB3A37E), Color(0xFF8F7E57)],
        ).createShader(field),
    );
    final double w = size.width;
    final double h = size.height;
    // The bright back window.
    canvas.drawRect(
      Rect.fromLTWH(w * (0.10 + variant * 0.14), h * 0.06, w * 0.52, h * 0.34),
      Paint()
        ..color = const Color(0x38FFF6DA)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    // The hanging lamp: a cord and its warm glow.
    final double lampX = w * (0.62 - variant * 0.18);
    canvas.drawRect(
      Rect.fromLTWH(lampX - 0.75, 0, 1.5, h * 0.16),
      Paint()..color = const Color(0xFF4A3A20),
    );
    canvas.drawCircle(
      Offset(lampX, h * 0.21),
      w * 0.10,
      Paint()
        ..color = const Color(0x8CFFD98A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    // A clerk's figure, soft in the glass.
    final double figX = w * (0.30 + variant * 0.22);
    final double figBase = h * 0.86;
    final Paint figure = Paint()
      ..color = const Color(0x734A3A22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6);
    canvas.drawCircle(Offset(figX, figBase - h * 0.30), w * 0.085, figure);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(figX - w * 0.15, figBase - h * 0.235, w * 0.30, h * 0.24),
        topLeft: Radius.circular(w * 0.13),
        topRight: Radius.circular(w * 0.13),
      ),
      figure,
    );
    // The desk rows: two warm masses across the lower pane.
    final Paint desk = Paint()..color = const Color(0xA65F4630);
    canvas.drawRect(Rect.fromLTWH(-w * 0.05, h * 0.66, w * 1.1, h * 0.075), desk);
    canvas.drawRect(Rect.fromLTWH(-w * 0.05, h * 0.84, w * 1.1, h * 0.09), desk);
    // The banker's lamps' green glows on the desks.
    for (final double spot in <double>[0.24 + variant * 0.1, 0.72 - variant * 0.08]) {
      canvas.drawCircle(
        Offset(w * spot, h * 0.625),
        w * 0.075,
        Paint()
          ..color = const Color(0x99558A6C)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }
    // The glass's own sheen, one diagonal breath.
    final Path sheen = Path()
      ..moveTo(w * 0.52, 0)
      ..lineTo(w * 0.86, 0)
      ..lineTo(w * 0.40, h)
      ..lineTo(w * 0.10, h)
      ..close();
    canvas.drawPath(sheen, Paint()..color = const Color(0x12FFFFFF));
  }

  @override
  bool shouldRepaint(_BullpenPanePainter oldDelegate) =>
      oldDelegate.variant != variant;
}

/// The staff board: the standard layout's tall narrow
/// vertical board — a framed board standing as the dense
/// card index the settled room's painting draws (Mockup 29
/// v13): many small cards in a close grid, three across and
/// eight down, each card whole. The cards carry pins and a
/// hand's strokes only, no invented names (the drawing's own
/// discipline).
class _StaffBoard extends StatelessWidget {
  const _StaffBoard({required this.dress});

  /// The room's dress: the pinned cards take the room's
  /// paper and ink.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF97753F), Color(0xFF8A6136), Color(0xFF6E4C26)],
        ),
        border: Border.all(color: _kWoodDark, width: 3),
        borderRadius: BorderRadius.circular(3),
      ),
      padding: const EdgeInsets.all(6),
      child: Column(
        children: <Widget>[
          for (int row = 0; row < 8; row++) ...<Widget>[
            if (row > 0) const SizedBox(height: 4),
            Expanded(
              child: Row(
                children: <Widget>[
                  for (int col = 0; col < 3; col++) ...<Widget>[
                    if (col > 0) const SizedBox(width: 4),
                    Expanded(
                      child: _StaffCard(dress: dress, seed: row * 3 + col),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One pinned card of the staff board: cream paper, a pin,
/// and the strokes of a hand at varied lengths where a name
/// and a book would be written — texture, not information.
/// A few cards take the pale tints index cards came in, and
/// one card in the board stands turned a breath off square,
/// as pinned cards do.
class _StaffCard extends StatelessWidget {
  const _StaffCard({required this.dress, required this.seed});

  /// The room's dress: the card's paper and its strokes' ink.
  final _RoomDress dress;

  /// The card's place in the index: its strokes' lengths and
  /// its tint are settled by it, the same on every morning.
  final int seed;

  @override
  Widget build(BuildContext context) {
    final List<double> strokes = <double>[
      0.92,
      0.78 - (seed % 3) * 0.09,
      0.84 - (seed % 2) * 0.13,
      0.66 + (seed % 3) * 0.07,
      0.88 - (seed % 4) * 0.06,
      0.55 + (seed % 4) * 0.08,
    ];
    final Color cardColor = switch (seed) {
      7 => const Color(0xFFE9E4C8),
      13 => const Color(0xFFE8DCD2),
      18 => const Color(0xFFDCE2D8),
      _ => dress.paper,
    };
    Widget card = Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(1.5),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x330F0803),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(3, 2, 3, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: seed % 6 == 5 ? dress.wordRed : kBrassDeep,
                shape: BoxShape.circle,
              ),
              child: const SizedBox(width: 3, height: 3),
            ),
          ),
          const SizedBox(height: 2),
          for (int i = 0; i < strokes.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 2),
            FractionallySizedBox(
              widthFactor: strokes[i],
              alignment: Alignment.centerLeft,
              child: Container(
                height: 1.4,
                color: dress.ink.withValues(alpha: i == 0 ? 0.6 : 0.42),
              ),
            ),
          ],
        ],
      ),
    );
    if (seed == 10) {
      card = Transform.rotate(angle: -0.018, child: card);
    }
    return card;
  }
}

/// The quotation board: the framed chalk board headed
/// QUOTATIONS, chalking the firm's own names under the board
/// law (ruled Dec 12, 2026; lib/technology.dart) — holdings
/// first, then watched names, to the board's measure, each
/// with the standing price the tape has printed. The board
/// is the Trading Floor door's face, and its chalk is the
/// room's own information, drawn inside the room's excluded
/// semantics: the door carries the name, and the floor
/// carries the figures in full. A firm holding and watching
/// nothing yet chalks the ruled lines alone, as the board
/// stood in Mockup 1 — the board boy has nothing to write.
class _QuotationBoard extends StatelessWidget {
  const _QuotationBoard({required this.entries, required this.dress});

  /// The board's chalk, under the board law.
  final List<BoardEntry> entries;

  /// The room's dress: the chalk takes the room's paper
  /// tone. The board itself — the green-black slate — does
  /// not turn.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    const double nameSize = 13;
    final int split = (entries.length + 1) ~/ 2;
    List<Widget> column(int from, int to) {
      return <Widget>[
        for (int i = from; i < to; i++) ...<Widget>[
          if (i > from) const SizedBox(height: 3),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  entries[i].chalkName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: brandSerif(
                    fontSize: nameSize,
                    color: dress.paper,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                entries[i].priceText,
                style: brandSerif(
                  fontSize: nameSize,
                  color: dress.paper,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Container(height: 1, color: dress.paper.withValues(alpha: 0.28)),
        ],
      ];
    }

    // The board in the settled room's finish (Office
    // Fidelity Build): a wooden frame with depth at its
    // rails, the slate a chalk-worked surface — smudged
    // where old chalkings were wiped, one patch still
    // ghosting through — and a chalk stick standing on the
    // frame's lower ledge, as the painting sets it.
    return Container(
      key: const ValueKey<String>('room-quotations-board'),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF6E4C26), Color(0xFF503418), Color(0xFF3A2614)],
        ),
        border: Border.all(color: _kWoodDark, width: 2),
        borderRadius: BorderRadius.circular(3),
      ),
      padding: const EdgeInsets.all(6),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFF2A3833), _kChalkBoard, Color(0xFF1B2721)],
                ),
              ),
              child: CustomPaint(
                painter: _ChalkSlatePainter(),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
            child: Column(
              children: <Widget>[
                Text(
                  'QUOTATIONS',
                  style: brandSerif(
                    fontSize: 14,
                    color: dress.paper,
                    letterSpacing: 5,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  width: 118,
                  height: 2,
                  color: dress.paper.withValues(alpha: 0.45),
                ),
                const SizedBox(height: 6),
          Expanded(
            child: entries.isEmpty
                ? Row(
                    children: <Widget>[
                      for (int col = 0; col < 2; col++) ...<Widget>[
                        if (col > 0) const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            children: <Widget>[
                              for (int row = 0; row < 6; row++) ...<Widget>[
                                if (row > 0) const Spacer(),
                                Container(
                                  height: 2,
                                  color: dress.paper.withValues(alpha: 0.5),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: column(0, split),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: column(split, entries.length),
                        ),
                      ),
                    ],
                  ),
          ),
              ],
            ),
          ),
          // The chalk stick on the lower ledge, at the
          // board's right hand, as the painting sets it.
          Positioned(
            right: 14,
            bottom: 1,
            child: Transform.rotate(
              angle: -0.03,
              child: Container(
                width: 26,
                height: 4,
                decoration: BoxDecoration(
                  color: dress.paper,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x400F0803),
                      blurRadius: 1,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The chalk-worked slate's surface: soft wipes where old
/// chalkings were rubbed away, and one ghost patch at the
/// board's left where a much-wiped name still shadows
/// through. Fixed measures — the same slate every morning.
class _ChalkSlatePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const List<List<double>> wipes = <List<double>>[
      <double>[0.24, 0.30, 0.30, 0.16],
      <double>[0.70, 0.22, 0.26, 0.13],
      <double>[0.55, 0.62, 0.34, 0.15],
      <double>[0.16, 0.78, 0.24, 0.12],
      <double>[0.84, 0.80, 0.22, 0.12],
    ];
    for (final List<double> wipe in wipes) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(wipe[0] * size.width, wipe[1] * size.height),
          width: wipe[2] * size.width,
          height: wipe[3] * size.height,
        ),
        Paint()
          ..color = const Color(0x09FFFFFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }
    // The ghost patch: a denser rubbed field at the left.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.13, size.height * 0.52),
        width: size.width * 0.17,
        height: size.height * 0.34,
      ),
      Paint()
        ..color = const Color(0x10FFFFFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
  }

  @override
  bool shouldRepaint(_ChalkSlatePainter oldDelegate) => false;
}

/// The Trans-Lux screen (technology State 1): the short
/// cabinet hung on the center wall, one slim border even on
/// all four sides, the brass maker's plate centered on its
/// lower rail, and the ground glass carrying the tape's
/// print in two lines — the print DOUBLED under the
/// standard layout (Decision 119), big and dark, filling
/// the cabinet's face rail to rail, crawling as the tape
/// prints. The screen streams the trades; the board below
/// it keeps the standings — the room's two faces of the
/// one tape.
class _TransLuxScreen extends StatelessWidget {
  const _TransLuxScreen({required this.lines});

  /// The print as it stands on the glass: the step's prints,
  /// in two lines, standing at the last one between prints.
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('room-trans-lux-screen'),
      decoration: BoxDecoration(
        // The cabinet in the settled room's finish: dark
        // wood with its grain's fall of light, a lit top
        // rail, and depth at its edges (Office Fidelity
        // Build).
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF503418), _kWoodDark, Color(0xFF2A1A0D)],
        ),
        border: Border.all(color: const Color(0xFF2A1A0D), width: 2),
        borderRadius: BorderRadius.circular(3),
      ),
      padding: const EdgeInsets.all(5),
      child: Column(
        children: <Widget>[
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    Color(0xFFF7F1D8),
                    Color(0xFFF3EDCF),
                    Color(0xFFE0D5A4),
                  ],
                ),
                border: Border.all(color: kBrassDeep, width: 1),
                borderRadius: BorderRadius.circular(2),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          for (final String line in lines)
                            Text(
                              line,
                              maxLines: 1,
                              style: brandSerif(
                                fontSize: 27,
                                color: const Color(0xFF33301F),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  // The ground glass's glare: a soft breath of
                  // light across its top, as the painting's
                  // glass carries.
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: 14,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[Color(0x2EFFFFFF), Color(0x00FFFFFF)],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // The maker's plate on the cabinet's lower rail.
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: kBrassDeep,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                'TRANS-LUX',
                style: brandSerif(
                  fontSize: 9,
                  color: const Color(0xFFF8F4EA),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The wide screen's Era 8 face (Decision 160; Mockup 45
/// v6): a flat electronic display panel in the screen's
/// seat — a thin, even dark charcoal bezel on all four
/// sides, no maker's plate, no cabinet — carrying a
/// modern display board's face: a SYMBOL / LAST header
/// over the board's own names and their standing prices,
/// in columns at a display board's density, the face lit
/// evenly with a gentle banding on alternate rows. The
/// names are the quotations board's own entries, under
/// the board law entire: the screen and the board are
/// two faces of the one Trading Floor door, and neither
/// shows a name the other does not carry.
class _DisplayBoard extends StatelessWidget {
  const _DisplayBoard({required this.entries, required this.dress});

  /// The board's own entries, chalked under the board law.
  final List<BoardEntry> entries;

  /// The room's dress: the face takes the room's paper
  /// and ink, turning with the room at the palette turns.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    final int perColumn = entries.isEmpty
        ? 0
        : (entries.length + 2) ~/ 3;
    final List<List<BoardEntry>> columns = <List<BoardEntry>>[
      for (int start = 0; start < entries.length; start += perColumn)
        entries.sublist(
          start,
          start + perColumn > entries.length
              ? entries.length
              : start + perColumn,
        ),
    ];
    Widget entryRow(BoardEntry entry, bool banded) {
      return Container(
        color: banded
            ? dress.paperShade.withValues(alpha: 0.55)
            : const Color(0x00000000),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        child: Text(
          '${entry.chalkName}  ${entry.priceText}',
          maxLines: 1,
          style: brandSerif(
            fontSize: 13,
            color: dress.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return Container(
      key: const ValueKey<String>('room-display-board'),
      decoration: BoxDecoration(
        color: const Color(0xFF23262B),
        border: Border.all(color: const Color(0xFF14161A), width: 2),
        borderRadius: BorderRadius.circular(3),
      ),
      padding: const EdgeInsets.all(5),
      child: Container(
        decoration: BoxDecoration(
          color: dress.paperBright,
          borderRadius: BorderRadius.circular(2),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'SYMBOL / LAST',
              maxLines: 1,
              style: brandSerif(
                fontSize: 10,
                color: dress.ink.withValues(alpha: 0.6),
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 2),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final List<BoardEntry> column in columns)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          for (int i = 0; i < column.length; i++)
                            entryRow(column[i], i.isOdd),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The radio in its Era 8 form (Decision 160; Mockup 45
/// v6): a compact modern desktop set — matte black, wider
/// than tall, a fine speaker grille across most of its
/// face, one small display window glowing softly in dim
/// teal with no readable letter, figure, or symbol, and a
/// pair of small round controls beneath it — standing
/// centered on a slim modern side table in the console's
/// seat beneath the staff board: a plain flat top slab
/// slightly wider than the set, straight slim square
/// legs, and a plain lower shelf. No wood, no brass, no
/// retro styling: the 1931 console's working life ran
/// through the 1940s, and this is the room's set of the
/// recovery years.
class _RadioModernOnTable extends StatelessWidget {
  const _RadioModernOnTable();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey<String>('room-radio-console'),
      children: <Widget>[
        // The set, on the table's top.
        Expanded(
          flex: 5,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1C1E22),
              border: Border.all(
                color: const Color(0xFF0E0F11),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(5),
            ),
            padding: const EdgeInsets.fromLTRB(6, 5, 6, 4),
            child: Column(
              children: <Widget>[
                // The grille across most of the face.
                Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      for (int line = 0; line < 4; line++)
                        Container(
                          height: 1.5,
                          color: const Color(0xFF3A3E45),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                // The display window and its controls:
                // a soft teal glow carrying no letter,
                // figure, or symbol.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    Container(
                      width: 26,
                      height: 9,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3E7C74),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3A3E45),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3A3E45),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        // The table: its top slab, its legs, and its
        // lower shelf.
        Container(height: 4, color: const Color(0xFF26282C)),
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(width: 3, color: const Color(0xFF26282C)),
                      Container(width: 3, color: const Color(0xFF26282C)),
                    ],
                  ),
                ),
                Container(height: 3, color: const Color(0xFF26282C)),
                const SizedBox(height: 5),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The smartphone as desk dressing (Decision 161): a slim
/// dark slab of personal glass lying on the head desk —
/// the property of the person at the desk, no fixture,
/// no price, and no door standing on it. Its face carries
/// no readable letter or figure.
class _SmartphoneDressing extends StatelessWidget {
  const _SmartphoneDressing();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('room-smartphone'),
      decoration: BoxDecoration(
        color: const Color(0xFF14161A),
        borderRadius: BorderRadius.circular(3),
      ),
      padding: const EdgeInsets.all(2),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2A2E35),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// The tablet as desk dressing (Decision 161): a larger
/// slim slab of personal glass standing on the head desk
/// from its sale morning — dressing on the smartphone's
/// terms entire, its face carrying no readable letter or
/// figure.
class _TabletDressing extends StatelessWidget {
  const _TabletDressing();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('room-tablet'),
      decoration: BoxDecoration(
        color: const Color(0xFF14161A),
        borderRadius: BorderRadius.circular(3),
      ),
      padding: const EdgeInsets.all(2.5),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2A2E35),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// The reading machine's panel as desk dressing
/// (Decision 176): a slim panel standing on the head
/// desk while the firm holds the service, its face a
/// document's page in soft bars — the machine's first
/// reading of the morning's filings, drawn as shapes
/// with no lettering, on the television's discipline:
/// no word or figure is invented for it. Dressing of
/// the fixture kind — the fixture's standing is the
/// catalog's; no door stands on the panel.
class _ReadingMachineDressing extends StatelessWidget {
  const _ReadingMachineDressing();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('room-reading-machine'),
      decoration: BoxDecoration(
        color: const Color(0xFF191B1F),
        border: Border.all(color: const Color(0xFF141416), width: 2),
        borderRadius: BorderRadius.circular(2),
      ),
      padding: const EdgeInsets.all(2),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF4F6F8),
          borderRadius: BorderRadius.circular(2),
        ),
        padding: const EdgeInsets.all(3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(height: 3, color: const Color(0xFF2456E6)),
            const SizedBox(height: 3),
            for (int row = 0; row < 4; row++) ...<Widget>[
              Container(height: 2.5, color: const Color(0xFF3A3F47)),
              const SizedBox(height: 2.5),
            ],
          ],
        ),
      ),
    );
  }
}

/// The radio in its fifties form (the radio and desk
/// amendment; Mockup 35 v6): a tabletop set of the
/// fifties — a rounded plastic cabinet in cream with teal
/// trim, a cloth speaker grille across its front, two
/// round knobs, and a plain dial window with no readable
/// lettering or figures on it anywhere — standing on a
/// low wooden side stand of the period, in the console's
/// seat beneath the staff board. The console's working
/// life ran through the 1940s; this is Era 3's set.
class _RadioTabletopOnStand extends StatelessWidget {
  const _RadioTabletopOnStand();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey<String>('room-radio-console'),
      children: <Widget>[
        // The set, on the stand's top.
        Expanded(
          flex: 5,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF0E6C8),
              border: Border.all(color: const Color(0xFF1E7A78), width: 2),
              borderRadius: BorderRadius.circular(9),
            ),
            padding: const EdgeInsets.fromLTRB(5, 5, 5, 4),
            child: Row(
              children: <Widget>[
                // The cloth grille across the front.
                Expanded(
                  flex: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFC9B18A),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        for (int bar = 0; bar < 4; bar++)
                          Container(width: 2, color: const Color(0xFF8A6F42)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                // The dial window, blank, and its two
                // knobs beneath.
                Expanded(
                  flex: 2,
                  child: Column(
                    children: <Widget>[
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7EFCE),
                            border: Border.all(
                              color: const Color(0xFF1E7A78),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFF2A2A2A),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFF2A2A2A),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // The stand: its top slab, its legs, and its
        // lower shelf, in the period's wood.
        Container(height: 4, color: _kWoodMid),
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(width: 3, color: _kWoodMid),
                      Container(width: 3, color: _kWoodMid),
                    ],
                  ),
                ),
                Container(height: 3, color: _kWoodMid),
                const SizedBox(height: 5),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The radio in its sixties form (the radio and desk
/// amendment; Mockup 37 v9): a compact tabletop set of
/// the transistor age — a light molded cabinet with clean
/// lines, a perforated grille across its front, two small
/// knobs, and a plain dial window with no readable
/// lettering or figures on it anywhere — standing on the
/// larger head desk's left section, the only object on
/// that section.
class _RadioTabletop extends StatelessWidget {
  const _RadioTabletop();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('room-radio-console'),
      decoration: BoxDecoration(
        color: const Color(0xFFEAE3D0),
        border: Border.all(color: const Color(0xFFB9AE94), width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 3),
      child: Column(
        children: <Widget>[
          // The perforated grille: rows of small holes
          // across the cabinet's front.
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFD8CFB2),
                borderRadius: BorderRadius.circular(2),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  for (int row = 0; row < 3; row++)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        for (int hole = 0; hole < 7; hole++)
                          Container(
                            width: 2,
                            height: 2,
                            decoration: const BoxDecoration(
                              color: Color(0xFF9A8C66),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 3),
          // The dial window, blank, and its two knobs.
          Expanded(
            flex: 2,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5EEDC),
                      border: Border.all(
                        color: const Color(0xFFB9AE94),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4A4234),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 3),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4A4234),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The radio in its seventies form (the radio and desk
/// amendment; Mockup 39 v5): a desktop set of the
/// seventies — woodgrain side panels with a silver-and-
/// black front face, a horizontal tuning window with no
/// readable lettering or figures on it anywhere, and a
/// row of small round knobs — standing on the larger head
/// desk's left section.
class _RadioDesktopSeventies extends StatelessWidget {
  const _RadioDesktopSeventies();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('room-radio-console'),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF2A1A0D), width: 1.5),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Row(
        children: <Widget>[
          // The woodgrain side panels.
          Container(width: 7, color: _kWoodMid),
          Expanded(
            child: Column(
              children: <Widget>[
                // The silver band and its tuning window,
                // blank.
                Expanded(
                  flex: 2,
                  child: Container(
                    color: const Color(0xFFC0C4C8),
                    padding: const EdgeInsets.fromLTRB(4, 3, 4, 3),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8E4D2),
                        border: Border.all(
                          color: const Color(0xFF8A8E92),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
                // The black face and its row of knobs.
                Expanded(
                  flex: 2,
                  child: Container(
                    color: const Color(0xFF1E1E22),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        for (int knob = 0; knob < 4; knob++)
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFFC0C4C8),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(width: 7, color: _kWoodMid),
        ],
      ),
    );
  }
}

/// The radio in its eighties form (the radio and desk
/// amendment; Mockup 41 v5): a desktop unit of the late
/// eighties — a matte black plastic cabinet, a speaker
/// grille across its front, a small digital display
/// window glowing softly in amber and completely blank,
/// and a few small buttons, with no readable lettering
/// or figures on it anywhere — standing on the larger
/// head desk's left section.
class _RadioDesktopEighties extends StatelessWidget {
  const _RadioDesktopEighties();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('room-radio-console'),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1E22),
        border: Border.all(color: const Color(0xFF0E0F11), width: 1.5),
        borderRadius: BorderRadius.circular(3),
      ),
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 3),
      child: Column(
        children: <Widget>[
          // The grille across the front.
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                for (int line = 0; line < 4; line++)
                  Container(height: 1.5, color: const Color(0xFF3A3E45)),
              ],
            ),
          ),
          const SizedBox(height: 3),
          // The display window, glowing blank in amber,
          // and its buttons.
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                Container(
                  width: 22,
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC98A2D),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                for (int button = 0; button < 3; button++)
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: Color(0xFF3A3E45),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The radio in its two-thousands form (the radio and
/// desk amendment; Mockup 43 v4, the form Mockup 43 v6
/// stands on): a compact desktop set of the century's
/// turn — black and silver in the period's manner, a
/// speaker grille across its front, a small digital
/// display window glowing softly and completely blank, a
/// few small buttons, and a slim telescopic antenna at
/// rest — standing on a low wooden stand of the period,
/// in the console's seat beneath the staff board.
class _RadioDesktopOnStand extends StatelessWidget {
  const _RadioDesktopOnStand();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey<String>('room-radio-console'),
      children: <Widget>[
        // The set, on the stand's top: its antenna at
        // rest above it, angled back along the top.
        Expanded(
          flex: 5,
          child: Column(
            children: <Widget>[
              Container(
                height: 16,
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.only(right: 12),
                child: Transform.rotate(
                  angle: 0.45,
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: 2,
                    height: 16,
                    color: const Color(0xFF6E747A),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFB9BEC4),
                    border: Border.all(
                      color: const Color(0xFF4A4E54),
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF14161A),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    padding: const EdgeInsets.fromLTRB(5, 4, 5, 3),
                    child: Column(
                      children: <Widget>[
                        // The grille across the face.
                        Expanded(
                          flex: 3,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: <Widget>[
                              for (int line = 0; line < 4; line++)
                                Container(
                                  height: 1.5,
                                  color: const Color(0xFF3A3E45),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 3),
                        // The display window, glowing
                        // blank, and its buttons.
                        Expanded(
                          flex: 2,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: <Widget>[
                              Container(
                                width: 22,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF9FB6C4),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              for (int button = 0; button < 3; button++)
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF3A3E45),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // The stand: its top slab, its legs, and its
        // lower shelf, in the period's wood.
        Container(height: 4, color: _kWoodMid),
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(width: 3, color: _kWoodMid),
                      Container(width: 3, color: _kWoodMid),
                    ],
                  ),
                ),
                Container(height: 3, color: _kWoodMid),
                const SizedBox(height: 5),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The radio console (technology State 5): a floor-standing
/// walnut cabinet of the Philco console class — the speaker
/// grille's vertical bars over their cloth, the round
/// tuning dial and its knobs beneath, on small feet. It
/// stands beneath the staff board, which the placement rule
/// has risen to leave it whole.
class _RadioConsole extends StatelessWidget {
  const _RadioConsole();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('room-radio-console'),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF7A4E26), Color(0xFF5A3A1E)],
        ),
        border: Border.all(color: const Color(0xFF3A2410), width: 2),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
          bottomLeft: Radius.circular(3),
          bottomRight: Radius.circular(3),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(5, 6, 5, 3),
      child: Column(
        children: <Widget>[
          // The grille: vertical bars over the speaker cloth,
          // the cloth woven in the settled finish (Office
          // Fidelity Build) — a fine crosshatch over its
          // warm field.
          Expanded(
            flex: 5,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFC9A86A),
                borderRadius: BorderRadius.circular(4),
              ),
              clipBehavior: Clip.antiAlias,
              child: CustomPaint(
                painter: _GrilleClothPainter(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      for (int bar = 0; bar < 5; bar++)
                        Container(
                          width: 3,
                          decoration: BoxDecoration(
                            color: const Color(0xFF5A3A1E),
                            borderRadius: BorderRadius.circular(1.5),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          // The dial and its knobs: the dial glass lit from
          // within, the knobs shaded.
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(-0.3, -0.3),
                      colors: <Color>[Color(0xFF5A4632), Color(0xFF2A1A0D)],
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    gradient: const RadialGradient(
                      colors: <Color>[Color(0xFFFFF3C4), Color(0xFFF3E3B0), Color(0xFFD9BC72)],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: kBrassDeep, width: 2),
                  ),
                ),
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(-0.3, -0.3),
                      colors: <Color>[Color(0xFF5A4632), Color(0xFF2A1A0D)],
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          // The feet.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Container(width: 5, height: 4, color: const Color(0xFF3A2410)),
              Container(width: 5, height: 4, color: const Color(0xFF3A2410)),
            ],
          ),
        ],
      ),
    );
  }
}

/// The radio grille's speaker cloth: a fine woven crosshatch
/// in two warm tones, drawn at a cloth's own rhythm.
class _GrilleClothPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint thread = Paint()
      ..color = const Color(0x2E5A3A1E)
      ..strokeWidth = 1;
    for (double x = 2; x < size.width; x += 4) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), thread);
    }
    for (double y = 2; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), thread);
    }
  }

  @override
  bool shouldRepaint(_GrilleClothPainter oldDelegate) => false;
}

/// The television console (Decision 138): a floor-standing
/// console set of the RCA Victor Highland's class — a wood
/// cabinet on small feet, its screen in the cabinet's upper
/// face and its knobs and speaker cloth beneath. Its face
/// follows the era under the one purchase: the
/// black-and-white console of the fifties, the color
/// console from the fall of 1965, and the cable-era set —
/// a darker cabinet and a wider screen — from 1980. What
/// the screen carries follows the record with it: the
/// era's ordinary fare until November 14, 1966, and from
/// that morning the market in its hours, drawn as rows of
/// figures over a crawling band — dressing only, carrying
/// no figure the game states anywhere (Decision 10's
/// bound: the set brings no price sooner than the wire).
class _TelevisionConsole extends StatelessWidget {
  const _TelevisionConsole({
    required this.face,
    required this.marketProgramming,
    this.wallMounted = false,
  });

  /// The set's face on the room's morning.
  final _TelevisionFace face;

  /// Whether the screen carries the market in its hours:
  /// from November 14, 1966 (lib/technology.dart).
  final bool marketProgramming;

  /// Whether the set stands on its wall bracket, in the
  /// room's Era 6 form (Mockup 41 v2): the bracket bar
  /// stands beneath the cabinet in place of the console's
  /// feet, and the set hangs high on the great wall.
  final bool wallMounted;

  @override
  Widget build(BuildContext context) {
    final bool cable = face == _TelevisionFace.cable;
    final Color screenLight;
    final Color screenDeep;
    switch (face) {
      case _TelevisionFace.blackAndWhite:
        screenLight = const Color(0xFFE3E1D8);
        screenDeep = const Color(0xFF9AA094);
      case _TelevisionFace.color:
        screenLight = const Color(0xFFDCE8DC);
        screenDeep = const Color(0xFF7E97A3);
      case _TelevisionFace.cable:
        screenLight = const Color(0xFFC9D4D8);
        screenDeep = const Color(0xFF5E7078);
      case _TelevisionFace.flat:
        screenLight = const Color(0xFFD8E2E8);
        screenDeep = const Color(0xFF6E8291);
    }
    if (face == _TelevisionFace.flat) {
      // The flat panel (Decision 151): the console body
      // retired — a slim dark panel in the bracket's
      // place, its screen standing nearly to its edges,
      // the bracket bar beneath it where the set hangs.
      return Container(
        key: const ValueKey<String>('room-television-console'),
        decoration: BoxDecoration(
          color: const Color(0xFF14161A),
          border: Border.all(color: const Color(0xFF000000), width: 2),
          borderRadius: BorderRadius.circular(2),
        ),
        padding: const EdgeInsets.all(3),
        child: Column(
          children: <Widget>[
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[screenLight, screenDeep],
                  ),
                  border: Border.all(
                    color: const Color(0xFF000000),
                    width: 1,
                  ),
                ),
                child: marketProgramming
                    ? _TelevisionMarketPicture(screenDeep: screenDeep)
                    : _TelevisionOrdinaryPicture(screenDeep: screenDeep),
              ),
            ),
            if (wallMounted)
              Container(
                key: const ValueKey<String>('room-television-bracket'),
                height: 4,
                margin: const EdgeInsets.only(top: 2),
                color: const Color(0xFF000000),
              ),
          ],
        ),
      );
    }
    return Container(
      key: const ValueKey<String>('room-television-console'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: cable
              ? const <Color>[Color(0xFF4A3A30), Color(0xFF33261D)]
              : const <Color>[Color(0xFF7A4E26), Color(0xFF5A3A1E)],
        ),
        border: Border.all(
          color: cable ? const Color(0xFF241A12) : const Color(0xFF3A2410),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.fromLTRB(4, 5, 4, 3),
      child: Column(
        children: <Widget>[
          // The screen: the picture the room watches.
          Expanded(
            flex: 6,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[screenLight, screenDeep],
                ),
                border: Border.all(color: const Color(0xFF241A12), width: 1.5),
                borderRadius: BorderRadius.circular(3),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: marketProgramming
                    ? _TelevisionMarketPicture(screenDeep: screenDeep)
                    : _TelevisionOrdinaryPicture(screenDeep: screenDeep),
              ),
            ),
          ),
          const SizedBox(height: 3),
          // The knobs and the speaker cloth beneath the
          // screen, the console class's own furniture.
          Expanded(
            flex: 2,
            child: Row(
              children: <Widget>[
                Expanded(
                  flex: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFC9A86A),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        for (int bar = 0; bar < 3; bar++)
                          Container(width: 2, color: const Color(0xFF5A3A1E)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E3B0),
                    shape: BoxShape.circle,
                    border: Border.all(color: kBrassDeep, width: 1.5),
                  ),
                ),
                const SizedBox(width: 3),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2A1A0D),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          // The feet — or, on the wall bracket of the Era 6
          // form, the bracket bar the cabinet hangs from.
          if (wallMounted)
            Container(
              key: const ValueKey<String>('room-television-bracket'),
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFF241A12),
                borderRadius: BorderRadius.circular(2),
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Container(width: 5, height: 4, color: const Color(0xFF241A12)),
                Container(width: 5, height: 4, color: const Color(0xFF241A12)),
              ],
            ),
        ],
      ),
    );
  }
}

/// The black box at rest on its memorial shelf, in the
/// room's Era 6 form (Mockup 41 v2): a plain wooden shelf
/// board on the great wall, and the box upon it — the
/// black japanned case and its brass plate, its slot
/// empty, no tape running anywhere in the room. A
/// keepsake of the first years, drawn at rest: the head
/// alone, without the tape the working machine spills.
class _MemorialShelf extends StatelessWidget {
  const _MemorialShelf({required this.dress});

  /// The room's dress: the box's plate letters take the
  /// room's paper tones, as they do on the working head.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey<String>('room-memorial-shelf'),
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        // The box at rest: its case and plate, its slot a
        // plain dark line with nothing in it.
        Container(
          width: 52,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFF1B1B1E),
            border: Border.all(color: const Color(0xFF000000), width: 2),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(width: 26, height: 3, color: const Color(0xFF000000)),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: kBrassDeep,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  'W.U.',
                  style: brandSerif(
                    fontSize: 8,
                    color: dress.paperBright,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        // The shelf board the box rests on.
        Container(height: 6, color: _kWoodMid),
      ],
    );
  }
}

/// One desk workstation's screen (Decision 141): the
/// bulky monitor of the era in its dark cabinet, its
/// screen carrying the day's quotations as texture — a
/// column of names and a column of figures in soft bars,
/// a chart line standing at its head — carrying no figure
/// the game states anywhere (Decision 10's bound, the
/// television's own discipline: the screen brings no price
/// the pack did not bring). The keyboard stands before it
/// as a plain slab.
class _DeskWorkstation extends StatelessWidget {
  const _DeskWorkstation({super.key, required this.dress, this.flatPanel = false});

  /// The room's dress: the screen's field takes the era's
  /// paper tone, its bars the era's ink.
  final _RoomDress dress;

  /// Whether the screen stands in its flat-panel form:
  /// the Era 7 room's face (Decision 151) — the deep
  /// cabinet retired for a slim panel on the same desk,
  /// the flat face being the workstation's own redressing
  /// across the era, not a fixture of its own.
  final bool flatPanel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        // The monitor: a deep cabinet, the screen set in
        // its face — or, in the flat-panel form, the slim
        // panel of the Era 7 room on the same desk.
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: flatPanel
                  ? const Color(0xFF191B1F)
                  : const Color(0xFF2E2E33),
              border: Border.all(color: const Color(0xFF141416), width: 2),
              borderRadius: BorderRadius.circular(flatPanel ? 2 : 4),
            ),
            padding: EdgeInsets.all(flatPanel ? 2 : 4),
            child: Container(
              decoration: BoxDecoration(
                color: dress.paper,
                borderRadius: BorderRadius.circular(2),
              ),
              padding: const EdgeInsets.all(4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // The chart line at the screen's head.
                  Container(height: 3, color: dress.wordRed),
                  const SizedBox(height: 4),
                  // The quotation rows: names and figures
                  // as soft bars of texture.
                  for (int row = 0; row < 4; row++) ...<Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          flex: 3,
                          child: Container(height: 3, color: dress.ink),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          flex: 2,
                          child: Container(height: 3, color: dress.ink),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        // The keyboard slab before the screen.
        Container(
          height: 5,
          decoration: BoxDecoration(
            color: const Color(0xFF3A3A40),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}

/// The television's ordinary picture, before the market
/// stood on it: the era's fare in soft shapes — a lit
/// studio field, a darker desk line across its lower
/// third, and the standing figure of the evening's
/// presenter, carrying no words and no figures.
class _TelevisionOrdinaryPicture extends StatelessWidget {
  const _TelevisionOrdinaryPicture({required this.screenDeep});

  /// The picture's deeper tone, the face's own.
  final Color screenDeep;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double w = constraints.maxWidth;
        final double h = constraints.maxHeight;
        return Stack(
          children: <Widget>[
            // The presenter's standing figure.
            Positioned(
              left: w * 0.40,
              top: h * 0.18,
              width: w * 0.20,
              height: h * 0.52,
              child: Container(
                decoration: BoxDecoration(
                  color: screenDeep.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            // The desk line the evening's fare sits behind.
            Positioned(
              left: w * 0.08,
              right: w * 0.08,
              top: h * 0.70,
              height: h * 0.16,
              child: Container(
                decoration: BoxDecoration(
                  color: screenDeep,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The television's market picture, from November 14,
/// 1966: rows of small lit ticks standing for the day's
/// figures, over the crawling band the era's market
/// programs ran across the screen's foot — shapes only,
/// no figure stated and none readable.
class _TelevisionMarketPicture extends StatelessWidget {
  const _TelevisionMarketPicture({required this.screenDeep});

  /// The picture's deeper tone, the face's own.
  final Color screenDeep;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double w = constraints.maxWidth;
        final double h = constraints.maxHeight;
        return Stack(
          children: <Widget>[
            // The rows of figures: lit ticks in uneven
            // lengths, the board of the air.
            for (int row = 0; row < 3; row++)
              Positioned(
                left: w * 0.08,
                top: h * (0.10 + row * 0.20),
                child: Row(
                  children: <Widget>[
                    for (int tick = 0; tick < 4; tick++)
                      Container(
                        width: w * (0.10 + ((row + tick) % 3) * 0.04),
                        height: 2.5,
                        margin: const EdgeInsets.only(right: 3),
                        color: screenDeep.withValues(alpha: 0.75),
                      ),
                  ],
                ),
              ),
            // The crawling band at the screen's foot.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: h * 0.20,
              child: Container(
                color: screenDeep.withValues(alpha: 0.9),
                child: Row(
                  children: <Widget>[
                    for (int tick = 0; tick < 6; tick++)
                      Container(
                        width: w * 0.08,
                        height: 2.5,
                        margin: const EdgeInsets.only(left: 4),
                        color: const Color(0xFFF3E3B0),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// One drawer front of the office desk: an inset wooden
/// panel with a brass cup pull, an honest drawer in the
/// desk's own manner — the fronts of the drawers that carry
/// the eggs. In the settled finish (Office Fidelity Build)
/// the front carries its molding: a lit wooden face inside
/// its groove, and the cup pull shaded as a cup stands.
class _DeskDrawerFront extends StatelessWidget {
  const _DeskDrawerFront();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF4A2F18),
        borderRadius: BorderRadius.circular(3),
      ),
      padding: const EdgeInsets.all(2.5),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFF9A7040), _kWoodLight, Color(0xFF75512F)],
          ),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Center(
          child: Container(
            width: 26,
            height: 9,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0xFFE5C266), kBrassDeep],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(9),
                bottomRight: Radius.circular(9),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One broker's desk of the new building's middle ground
/// (Mockup 37 v4): a wooden desk with its green banker's
/// lamp, its papers, and its black telephone, standing low
/// and well forward of the wall. Dressing only — the
/// brokers at these desks are the house's staff, reached
/// through the staff board's door, and no door stands on
/// a broker's desk.
///
/// In its emptied form (Decision 177) the desk stands
/// bare: the lamp, the papers, and the telephone gone
/// from its top, the slab standing empty — the emptied
/// office's redressing, keyed to the floor's closing of
/// March 23, 2020, its partial reopening of May 26, 2020,
/// and the return season of June 2021.
class _BrokerDesk extends StatelessWidget {
  const _BrokerDesk({this.emptied = false});

  /// Whether the desk stands emptied: its top bare, its
  /// broker working from home.
  final bool emptied;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        // The lamp and the papers on the desk's top — or,
        // in the emptied form, the bare top standing.
        Expanded(
          flex: 3,
          child: emptied
              ? const SizedBox.expand()
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    const SizedBox(width: 10),
                    Container(
                      width: 16,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1E6B4F),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 4,
                        color: const Color(0xFFF8F4EA),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 12,
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFF262320),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                ),
        ),
        // The top slab and the front.
        Container(height: 5, color: _kWoodLight),
        Expanded(
          flex: 5,
          child: Container(
            decoration: BoxDecoration(
              color: _kWoodMid,
              border: Border.all(color: _kWoodDark, width: 2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    );
  }
}

/// One plain empty quotation stand of the new building
/// (Decision 125; Mockup 37 v4): a wooden stand with a
/// bare flat top, keeping the place a desk quotation
/// screen would stand in, with nothing on it — the screen
/// waits in the register, and the stand is dressing only:
/// no door, no label, and no figure stands on it.
class _QuotationStand extends StatelessWidget {
  const _QuotationStand();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        // The bare flat top.
        Container(
          height: 7,
          decoration: BoxDecoration(
            color: _kWoodDark,
            border: Border.all(color: const Color(0xFF2A1A0D), width: 1.5),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        // The pedestal and the foot.
        Expanded(
          child: Center(child: Container(width: 9, color: _kWoodMid)),
        ),
        Container(height: 6, color: _kWoodDark),
      ],
    );
  }
}

/// The IBM Selectric typewriter at the new building's
/// head desk (Mockup 37 v4): a rounded light-gray electric
/// typewriter with its small spherical typeball at its
/// center and a sheet standing in it. Dressing only.
class _SelectricTypewriter extends StatelessWidget {
  const _SelectricTypewriter();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        // The sheet standing in the machine.
        Expanded(
          flex: 2,
          child: Center(
            child: Container(
              width: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFFAF6EC),
                border: Border.all(color: const Color(0xFF8A8578), width: 1),
              ),
            ),
          ),
        ),
        // The rounded body and its typeball.
        Expanded(
          flex: 3,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFC9C9C4),
              border: Border.all(color: const Color(0xFF6E6E68), width: 2),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Center(
              child: Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  color: const Color(0xFF8A8A84),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF55554F),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The swivel chair at the desk's kneehole: its back — a
/// curved top rail on slats over the seat — standing where
/// the sitter sits, in front of the desk front.
class _SwivelChair extends StatelessWidget {
  const _SwivelChair();

  @override
  Widget build(BuildContext context) {
    // The wooden swivel chair of the settled room's
    // painting (Office Fidelity Build): a curved top rail,
    // turned spindles beneath it, and the leather seat —
    // where the first drawing stood a dark slatted block.
    return Column(
      children: <Widget>[
        // The back: the curved rail and its spindles.
        Expanded(
          flex: 6,
          child: Column(
            children: <Widget>[
              Container(
                height: 13,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[Color(0xFF8A6136), Color(0xFF5F3D20)],
                  ),
                  border: Border.all(color: const Color(0xFF2A1A0D), width: 1.5),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                    bottomLeft: Radius.circular(3),
                    bottomRight: Radius.circular(3),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      for (int spindle = 0; spindle < 4; spindle++)
                        Container(
                          width: 4,
                          decoration: BoxDecoration(
                            color: _kWoodMid,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 3),
        // The seat, in shaded leather.
        Container(
          height: 11,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF8A4630), _kLeather, Color(0xFF5F2C1C)],
            ),
            border: Border.all(color: const Color(0xFF2A1A0D), width: 1.5),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        // The post.
        Container(width: 7, height: 12, color: _kWoodDark),
      ],
    );
  }
}

/// The ticker machine standing on the desk at its left, in
/// the standard layout's place (Decision 119; Mockups 29
/// v9, 33 v2, 35 v3): brass works under a glass dome, its
/// tape spilling over the desk's edge. The Trading Floor's
/// second fixture. After the conversion (technology State
/// 4) the machine in the same place is the black box:
/// Western Union's high-speed printer in its black japanned
/// case, the brass maker's plate on its face, its tape
/// feeding from the top slot — the machine Mockup 30 draws
/// on the desk, standing here on the desk as drawn.
class _TickerMachine extends StatelessWidget {
  const _TickerMachine({this.blackBox = false, required this.dress});

  /// Whether the machine is the black box rather than the
  /// glass dome.
  final bool blackBox;

  /// The room's dress: the tape is paper, and the black
  /// box's slot strip and plate letters take the room's
  /// paper tones.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    // The machine is drawn at its natural measure and scaled
    // to its place on the wall, so the fixture stands at any
    // size the room is shown.
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 60,
        height: 130,
        child: Column(
          children: <Widget>[
            if (blackBox) _BlackBoxHead(dress: dress) else const _TickerHead(),
            _TickerTape(dress: dress),
          ],
        ),
      ),
    );
  }
}

/// The black box's case and plate, at the machine's natural
/// measure (see _TickerMachine): the black japanned box, its
/// brass Western Union plate, and the tape at its slot.
class _BlackBoxHead extends StatelessWidget {
  const _BlackBoxHead({required this.dress});

  /// The room's dress: the slot strip and the plate's
  /// letters take the room's paper tones.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          key: const ValueKey<String>('room-black-box'),
          width: 48,
          height: 36,
          decoration: BoxDecoration(
            // The japanned case in the settled finish: a
            // beveled black with its light caught at the top
            // (Office Fidelity Build).
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF333338), Color(0xFF1B1B1E), Color(0xFF101012)],
            ),
            border: Border.all(color: const Color(0xFF000000), width: 2),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(width: 26, height: 3, color: dress.paper),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
                decoration: BoxDecoration(
                  color: kBrassDeep,
                  borderRadius: BorderRadius.circular(2),
                ),
                // The plate letters the maker clean, as
                // Mockup 30 draws them.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'WESTERN UNION',
                    maxLines: 1,
                    style: brandSerif(
                      fontSize: 8,
                      color: dress.paperBright,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(height: 6, width: 52, color: _kWoodDark),
      ],
    );
  }
}

/// The ticker's dome and works, at the machine's natural
/// measure (see _TickerMachine): a glass dome over the brass
/// works — the tape's two spools and the strip running
/// between them, the glass lit at its left — standing on the
/// brass base plate, as the settled room's painting draws it
/// (Office Fidelity Build).
class _TickerHead extends StatelessWidget {
  const _TickerHead();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          width: 44,
          height: 34,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color(0xFFF2E7C4),
                Color(0xFFD8C58F),
                Color(0xFFB89B58),
              ],
            ),
            border: Border.all(color: kBrassDeep, width: 2),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(22),
              topRight: Radius.circular(22),
            ),
          ),
          child: Stack(
            children: <Widget>[
              // The tape running between the spools.
              Positioned(
                left: 8,
                right: 8,
                top: 15,
                child: Container(height: 3, color: const Color(0xFFF8F4EA)),
              ),
              // The two spools of the works.
              for (final double left in <double>[6, 27])
                Positioned(
                  left: left,
                  top: 10,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: kBrassDeep,
                      shape: BoxShape.circle,
                      border: Border.all(color: _kWoodDark, width: 1),
                    ),
                    child: const SizedBox(width: 11, height: 11),
                  ),
                ),
              // The glass's highlight down its left.
              Positioned(
                left: 5,
                top: 4,
                child: Transform.rotate(
                  angle: 0.18,
                  child: Container(
                    width: 5,
                    height: 22,
                    decoration: BoxDecoration(
                      color: const Color(0x59FFFFFF),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // The brass base plate on its wooden foot.
        Container(
          height: 3,
          width: 48,
          decoration: BoxDecoration(
            color: kBrassGold,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        Container(height: 6, width: 52, color: _kWoodDark),
      ],
    );
  }
}

/// The ticker's tape and stand, at the machine's natural
/// measure (see _TickerMachine): the printed strip running
/// down from the head — its print standing as ticks along
/// the strip, as tape print reads at the room's distance —
/// and a length of it spilled at the stand's foot, as the
/// settled room's painting spills it across the desk.
class _TickerTape extends StatelessWidget {
  const _TickerTape({required this.dress});

  /// The room's dress: the tape takes the room's paper tone.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(width: 12),
                Container(
                  width: 9,
                  color: dress.paper,
                  child: CustomPaint(painter: _TapePrintPainter(dress.ink)),
                ),
                const Spacer(),
              ],
            ),
          ),
          // The spilled length at the stand's foot.
          Container(
            width: 58,
            alignment: Alignment.centerLeft,
            child: Transform.rotate(
              angle: -0.05,
              child: Container(
                width: 34,
                height: 5,
                color: dress.paper,
                child: CustomPaint(painter: _TapePrintPainter(dress.ink)),
              ),
            ),
          ),
          Container(height: 10, width: 58, color: _kWoodDark),
        ],
      ),
    );
  }
}

/// The tape's print at the room's distance: a settled rhythm
/// of short ticks down the strip — texture standing for the
/// print, carrying no reading.
class _TapePrintPainter extends CustomPainter {
  _TapePrintPainter(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint tick = Paint()..color = ink.withValues(alpha: 0.55);
    final double step = size.height > size.width ? 5 : 4;
    final int count = ((size.height > size.width ? size.height : size.width) / step).floor();
    for (int i = 0; i < count; i++) {
      final double along = 2 + i * step;
      final double length = (i % 3 == 2) ? 0.45 : 0.7;
      if (size.height > size.width) {
        canvas.drawRect(
          Rect.fromLTWH(1.5, along, size.width * length, 1.1),
          tick,
        );
      } else {
        canvas.drawRect(
          Rect.fromLTWH(along, 1.2, 1.1, size.height * length),
          tick,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_TapePrintPainter oldDelegate) => oldDelegate.ink != ink;
}

/// The clock and the calendar, one furniture piece: the
/// brass-rimmed wall clock at five past nine (the morning of
/// the drawing) and beneath it the calendar card, which states
/// the standing date in the ruled form (Dec 12, 2026): the
/// month in its band, the day large as a plain number, the
/// weekday plainly with no "the" after it, and the year on
/// the smallest line. The calendar is an object of the room,
/// and its text stands as the nameplate's does; the date also
/// stands in the nameplate's line and the office record
/// below, where assistive technology reads it.
class _ClockCalendar extends StatelessWidget {
  const _ClockCalendar({required this.date, required this.dress});

  final GameDate date;

  /// The room's dress: the card and the clock's face take
  /// the room's paper, its lines the room's ink, and the
  /// calendar's words the dress's red — Decision 106's deep
  /// rust in the standing dress, the forties set's deep red
  /// past the turn, as Mockup 33 draws it.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    final String weekday =
        kWeekdayNames[DateTime(date.year, date.month, date.day).weekday - 1];
    // The corner's measure (Office Fidelity Build): the
    // clock and the calendar stand compact at the top of
    // their ground, as the settled room's painting sets
    // them — the clock at a narrower measure than the card,
    // the ruled form whole beneath it, and the pad's printed
    // month grid as dressing below. The form the card used
    // to take stretched to fill the whole ground, which set
    // the day's number down where the assistant's panel
    // stands and hid its lower half behind her; laid
    // compact, the month, the day, the weekday, and the
    // year all complete above the panel's top edge, and the
    // calendar reads whole, as the mockup reads. The whole
    // corner is laid at its natural measure and fitted down
    // to whatever ground the room gives it, so the form
    // stands whole at every size the room is shown.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: 112,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            FractionallySizedBox(
              widthFactor: 0.78,
              child: AspectRatio(aspectRatio: 1, child: _ClockFace(dress: dress)),
            ),
        const SizedBox(height: 4),
        Container(
          key: const ValueKey<String>('room-calendar'),
          width: double.infinity,
          decoration: BoxDecoration(
            color: dress.paper,
            border: Border.all(color: _kWoodDark, width: 1.5),
            borderRadius: BorderRadius.circular(3),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x330F0803),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: double.infinity,
                // The month band carries a word, so it takes
                // the dress's word-carrying red — the deep
                // rust of Decision 106, not the bright rust
                // of the painting — which past the palette
                // turn is the forties set's own deep red.
                color: dress.wordRed,
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    kMonthNames[date.month - 1].toUpperCase(),
                    style: brandSerif(
                      fontSize: 12,
                      color: dress.paper,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
              // The ruled calendar form (Dec 12, 2026): the
              // day stands large as a plain number in the
              // deep rust, the weekday reads plainly beneath
              // it with no "the" after it, and the year
              // takes the smallest line — the three lines at
              // their natural measures with the form's
              // hairlines between them, top-laid in the card
              // so the form stands whole at the corner's
              // standing measure.
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 3, 6, 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '${date.day}',
                      style: brandSerif(
                        fontSize: 27,
                        color: dress.wordRed,
                        fontWeight: FontWeight.w700,
                        height: 1.05,
                      ),
                    ),
                    Container(
                      height: 1,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 1,
                      ),
                      color: dress.ink.withValues(alpha: 0.35),
                    ),
                    Text(
                      weekday,
                      style: brandSerif(
                        fontSize: 12.5,
                        color: dress.ink,
                        fontWeight: FontWeight.w600,
                        height: 1.1,
                      ),
                    ),
                    Container(
                      height: 1,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 1,
                      ),
                      color: dress.ink.withValues(alpha: 0.35),
                    ),
                    Text(
                      '${date.year}',
                      style: brandSerif(
                        fontSize: 11,
                        color: dress.ink,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
            // The pad's printed month below the form, as the
            // painting carries it: a small grid of day dots for
            // the month standing, the room's own day ringed in
            // the rust. Dressing only — the form above carries
            // the date's reading.
            _CalendarMonthGrid(date: date, dress: dress),
          ],
        ),
      ),
    );
  }
}

/// The calendar pad's printed month: seven columns of day
/// dots under a hairline, the standing day ringed in the
/// dress's rust. Pure dressing, drawn from the date's own
/// calendar facts.
class _CalendarMonthGrid extends StatelessWidget {
  const _CalendarMonthGrid({required this.date, required this.dress});

  final GameDate date;
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CalendarMonthGridPainter(date, dress),
      child: const SizedBox(width: 64, height: 40),
    );
  }
}

class _CalendarMonthGridPainter extends CustomPainter {
  _CalendarMonthGridPainter(this.date, this.dress);

  final GameDate date;
  final _RoomDress dress;

  @override
  void paint(Canvas canvas, Size size) {
    final DateTime first = DateTime(date.year, date.month, 1);
    final int daysInMonth = DateTime(date.year, date.month + 1, 0).day;
    // Weeks open on Sunday on the pad's printing.
    final int leadBlanks = first.weekday % 7;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, 1),
      Paint()..color = dress.ink.withValues(alpha: 0.30),
    );
    final double cellW = size.width / 7;
    const double cellH = 6.4;
    final Paint dot = Paint()..color = dress.ink.withValues(alpha: 0.45);
    for (int day = 1; day <= daysInMonth; day++) {
      final int slot = leadBlanks + day - 1;
      final Offset center = Offset(
        (slot % 7) * cellW + cellW / 2,
        4 + (slot ~/ 7) * cellH + cellH / 2,
      );
      if (day == date.day) {
        canvas.drawCircle(center, 2.6, Paint()..color = dress.wordRed);
        canvas.drawCircle(
          center,
          1.1,
          Paint()..color = dress.paper,
        );
      } else {
        canvas.drawCircle(center, 1.1, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_CalendarMonthGridPainter oldDelegate) =>
      oldDelegate.date != date || oldDelegate.dress != dress;
}

/// The wall clock's face: cream, brass-rimmed, its hands at
/// five past nine — the morning the firm opens, as the drawing
/// sets them.
class _ClockFace extends StatelessWidget {
  const _ClockFace({required this.dress});

  /// The room's dress: the face takes the room's paper, the
  /// hands and ticks its ink.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double side = constraints.biggest.shortestSide;
        final Offset center = Offset(side / 2, side / 2);
        Widget hand(double degrees, double length, double width) {
          return Positioned(
            left: center.dx - width / 2,
            top: center.dy - length,
            width: width,
            height: length,
            child: Transform.rotate(
              angle: degrees * math.pi / 180,
              alignment: Alignment.bottomCenter,
              child: Container(
                decoration: BoxDecoration(
                  color: dress.ink,
                  borderRadius: BorderRadius.circular(width / 2),
                ),
              ),
            ),
          );
        }

        return Center(
          child: Container(
            width: side,
            height: side,
            decoration: BoxDecoration(
              color: dress.paper,
              shape: BoxShape.circle,
              border: Border.all(color: kBrassDeep, width: 3),
            ),
            child: Stack(
              children: <Widget>[
                // The hours in Roman numerals, as the
                // settled room's painting letters its clock
                // — the clockmaker's IIII for the four, as
                // faces of the era were struck.
                for (int i = 0; i < 12; i++)
                  Positioned(
                    left:
                        center.dx +
                        (side * 0.355) *
                            math.cos((i * 30 - 90) * math.pi / 180) -
                        side * 0.09,
                    top:
                        center.dy +
                        (side * 0.355) *
                            math.sin((i * 30 - 90) * math.pi / 180) -
                        side * 0.055,
                    width: side * 0.18,
                    height: side * 0.11,
                    child: Center(
                      child: Text(
                        const <String>[
                          'XII',
                          'I',
                          'II',
                          'III',
                          'IIII',
                          'V',
                          'VI',
                          'VII',
                          'VIII',
                          'IX',
                          'X',
                          'XI',
                        ][i],
                        style: brandSerif(
                          fontSize: side * 0.095,
                          color: dress.ink,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                hand(272.5, side * 0.24, 4),
                hand(30, side * 0.40, 3),
                Center(
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: kBrassDeep,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(width: side * 0.09, height: side * 0.09),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The assistant standing in the room, in her standing
/// presentation: the portrait painter of the founding flow
/// (lib/founding.dart, _PortraitPainter), drawn from her
/// seated look — her own hair and outfit over the portrait
/// preset her look stands on (portraitPresetFor), at the age
/// she stands at on the room's morning, read off the calendar
/// the way every age in the game is read (Decision 38). The
/// character restyle of Mockup 21 lands here and in the
/// founding flow alike, through the one painter.
class _AssistantFigure extends StatelessWidget {
  const _AssistantFigure({required this.look, required this.ageYears});

  final CharacterCustomization look;

  /// Her age on the standing morning: her seated age plus the
  /// years her tenure has run to the room's date.
  final int ageYears;

  @override
  Widget build(BuildContext context) {
    final PortraitPreset preset = portraitPresetFor(look);
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: CustomPaint(
        painter: _PortraitPainter(
          skinTone: preset.skinTone,
          hairColor: hairColorValue(look.hairColor),
          hairStyle: look.hairStyle,
          outfit: look.outfit,
          glasses: preset.glasses,
          faceShape: preset.faceShape,
          mustache: preset.mustache,
          ageYears: ageYears,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// One inset panel of the desk's front.
class _DeskPanel extends StatelessWidget {
  const _DeskPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _kWoodMid,
        border: Border.all(color: _kWoodDark, width: 2),
        borderRadius: BorderRadius.circular(3),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x260F0803),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
    );
  }
}

/// The desk's right-hand drawer bank: three drawer fronts with
/// brass pulls, standing in the desk front's right section.
/// Settings lives inside the desk (Mockup 20, the door ruling).
class _DrawerBank extends StatelessWidget {
  const _DrawerBank();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < 3; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 5),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF7A5133),
                border: Border.all(color: _kWoodDark, width: 2),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Center(
                child: Container(
                  width: 34,
                  height: 7,
                  decoration: BoxDecoration(
                    color: kBrassGold,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: kBrassDeep, width: 1),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The black rotary telephone on the desk: dressing only, in
/// the drawing's place at the desk's left end.
class _Telephone extends StatelessWidget {
  const _Telephone({required this.dress});

  /// The room's dress: the dial takes the room's paper tone.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    // The candlestick-era desk telephone in the settled
    // finish (Office Fidelity Build): the receiver shaded
    // across its bar, the body a beveled black, and the
    // dial a true rotary — a ring of finger holes around
    // its center card.
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        Container(
          height: 10,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF3A362F), Color(0xFF1C1A18)],
            ),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        const SizedBox(height: 3),
        Container(
          height: 30,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Color(0xFF38342E), Color(0xFF262320), Color(0xFF17150F)],
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Container(
              width: 19,
              height: 19,
              decoration: BoxDecoration(
                color: dress.paper,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF1C1A18), width: 2),
              ),
              child: Stack(
                children: <Widget>[
                  for (int i = 0; i < 8; i++)
                    Positioned(
                      left: 6.2 + 5.6 * math.cos(i * math.pi / 4),
                      top: 6.2 + 5.6 * math.sin(i * math.pi / 4),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: Color(0xFF262320),
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(width: 2.6, height: 2.6),
                      ),
                    ),
                  const Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: kBrassDeep,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox(width: 4, height: 4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The morning paper on the desk: its masthead and the standing
/// morning's dateline standing as an object's own text (the
/// drawing keeps both), its columns drawn as ruled texture —
/// the items themselves stand in the paper the door opens.
class _MorningPaper extends StatelessWidget {
  const _MorningPaper({required this.date, required this.dress});

  final GameDate date;

  /// The room's dress: the sheet takes the dress's brighter
  /// paper, its print the dress's ink.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: dress.paperBright,
        border: Border.all(color: dress.ink.withValues(alpha: 0.5), width: 1),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x330F0803),
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'The Morning Paper',
              style: brandSerif(
                fontSize: 16,
                color: dress.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatPaperDate(date).toUpperCase(),
              style: brandSerif(
                fontSize: 9.5,
                color: dress.ink.withValues(alpha: 0.8),
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(height: 1.5, color: dress.ink.withValues(alpha: 0.6)),
          const SizedBox(height: 4),
          // The front page's photograph, as the painting
          // carries one: a gray printed block with the soft
          // masses of its subject — texture only; the items
          // themselves stand in the paper the door opens.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                flex: 2,
                child: Container(
                  height: 14,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[Color(0xFFC0BBB0), Color(0xFF8E897C)],
                    ),
                  ),
                  child: Stack(
                    children: <Widget>[
                      Positioned(
                        left: 3,
                        bottom: 0,
                        child: Container(
                          width: 9,
                          height: 8,
                          color: const Color(0xFF6E6A5E),
                        ),
                      ),
                      Positioned(
                        left: 14,
                        bottom: 0,
                        child: Container(
                          width: 7,
                          height: 11,
                          color: const Color(0xFF7C776A),
                        ),
                      ),
                      Positioned(
                        right: 4,
                        top: 3,
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            color: Color(0x99E8E4DA),
                            shape: BoxShape.circle,
                          ),
                          child: const SizedBox(width: 5, height: 5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Column(
                  children: <Widget>[
                    for (int i = 0; i < 3; i++) ...<Widget>[
                      if (i > 0) const SizedBox(height: 4),
                      Container(
                        height: 2,
                        color: dress.ink.withValues(alpha: 0.35),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (int i = 0; i < 2; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 4),
            Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    height: 2,
                    color: dress.ink.withValues(alpha: 0.35),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    height: 2,
                    color: dress.ink.withValues(alpha: 0.35),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The two-tier brass letter tray of Decision 96, in its Era 1
/// form: letters standing in the upper tier, a stack lying in
/// the lower, and at its corner the round brass badge carrying
/// the unread count as a numeral — a count, never a color
/// (the drawing's rule). At a tray standing read, the badge
/// stands plain: no count stands to state.
class _LetterTray extends StatelessWidget {
  const _LetterTray({required this.unreadCount, required this.dress});

  final int unreadCount;

  /// The room's dress: the letters take the room's paper,
  /// their edges its ink, and the sheet beneath the stack
  /// its shaded paper.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Column(
          children: <Widget>[
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (int i = 0; i < 3; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: 5),
                    Expanded(
                      child: FractionallySizedBox(
                        heightFactor: 1 - i * 0.16,
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          decoration: BoxDecoration(
                            color: dress.paper,
                            border: Border.all(
                              color: dress.ink.withValues(alpha: 0.35),
                              width: 1,
                            ),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(2),
                              topRight: Radius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(height: 3, color: kBrassDeep),
            const SizedBox(height: 7),
            Expanded(
              child: Stack(
                children: <Widget>[
                  Positioned(
                    left: 4,
                    right: 4,
                    top: 5,
                    bottom: 0,
                    child: Container(color: dress.paperShade),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    bottom: 5,
                    child: Container(
                      decoration: BoxDecoration(
                        color: dress.paper,
                        border: Border.all(
                          color: dress.ink.withValues(alpha: 0.35),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(height: 3, color: kBrassDeep),
          ],
        ),
        // The tray's side rails. These stood as childless
        // ColoredBoxes, which paint nothing under the
        // standing toolchain (see the wall's note in
        // _OfficeRoom) — the rails have been missing from
        // the tray as built; they stand now as painted
        // containers (Office Fidelity Build).
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: SizedBox(width: 3, child: Container(color: kBrassDeep)),
        ),
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          child: SizedBox(width: 3, child: Container(color: kBrassDeep)),
        ),
        Positioned(
          key: const ValueKey<String>('room-tray-badge'),
          top: -7,
          right: -4,
          child: Container(
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0xFFE7C96B), Color(0xFFD2A636)],
              ),
              shape: BoxShape.circle,
              border: Border.all(color: kBrassDeep, width: 1.5),
            ),
            child: unreadCount > 0
                ? Center(
                    child: Text(
                      '$unreadCount',
                      style: brandSerif(
                        fontSize: 13.5,
                        color: kBrandNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// The green banker lamp between the tray and the ledger:
/// dressing only — its glass shade shaded across its curve,
/// its warm light pooling beneath it, on a brass stem and
/// base (Office Fidelity Build).
class _BankerLamp extends StatelessWidget {
  const _BankerLamp();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          height: 16,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Color(0xFF3E8A6E), kEraGreen, Color(0xFF17453A)],
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
        ),
        // The light pooled under the shade.
        Container(
          height: 4,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0x66FFD98A), Color(0x00FFD98A)],
            ),
          ),
        ),
        Expanded(
          child: Container(
            width: 3,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[Color(0xFFC49A3F), kBrassDeep],
              ),
            ),
          ),
        ),
        Container(
          height: 5,
          width: 24,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFFE5C266), kBrassDeep],
            ),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ],
    );
  }
}

/// The great open ledger: ruled pages under a leather cover,
/// its lines carrying no figures (the drawing's discipline) —
/// the firm's book, in the room's form.
class _OpenLedger extends StatelessWidget {
  const _OpenLedger({required this.dress});

  /// The room's dress: the pages take the dress's brighter
  /// paper, their ruled lines its ink.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    // Each page in the settled finish (Office Fidelity
    // Build): the paper shaded toward the gutter, and the
    // figures page carrying its red margin line down the
    // figures column, as a ruled ledger page stands.
    Widget page(bool figures) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: figures ? Alignment.centerRight : Alignment.centerLeft,
            end: figures ? Alignment.centerLeft : Alignment.centerRight,
            colors: <Color>[
              dress.paperBright,
              Color.lerp(dress.paperBright, dress.paperShade, 0.55)!,
            ],
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Stack(
          children: <Widget>[
            Column(
              children: <Widget>[
                for (int i = 0; i < 5; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: 5),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Container(
                          height: 2,
                          color: dress.ink.withValues(alpha: 0.35),
                        ),
                      ),
                      if (figures) ...<Widget>[
                        const SizedBox(width: 8),
                        Container(
                          width: 18,
                          height: 2,
                          color: dress.ink.withValues(alpha: 0.45),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
            if (figures)
              Positioned(
                right: 27,
                top: 2,
                bottom: 2,
                child: Container(
                  width: 1,
                  color: dress.wordRed.withValues(alpha: 0.45),
                ),
              ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF8A4630), _kLeather, Color(0xFF542A1B)],
        ),
        borderRadius: BorderRadius.circular(3),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x330F0803),
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: page(false)),
          // The gutter: the spine's shadow between the pages.
          Container(
            width: 3,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[Color(0xFF542A1B), Color(0xFF2E170D), Color(0xFF542A1B)],
              ),
            ),
          ),
          Expanded(child: page(true)),
        ],
      ),
    );
  }
}

/// The mutual fund statement folder standing upright beside
/// the ledger in Era 3 (the Era 3 groundwork, Section 4;
/// Mockup 35 v3): a tabbed folder in the room's paper, its
/// face ruled with the statement's lines. Dressing of State
/// 6's continuation — it is no door, and it carries no
/// figures of its own.
class _FundFolder extends StatelessWidget {
  const _FundFolder({required this.dress});

  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: Container(width: 14, height: 5, color: dress.paperShade),
        ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: dress.paper,
              border: Border.all(color: dress.ink, width: 1),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x330F0803),
                  blurRadius: 3,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(height: 2, color: dress.wordRed),
                  const SizedBox(height: 5),
                  for (int i = 0; i < 4; i++) ...<Widget>[
                    Container(
                      height: 1.5,
                      color: dress.ink.withValues(alpha: 0.45),
                    ),
                    const SizedBox(height: 4),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The statement folder lying flat on the desk in Era 5
/// (Mockup 39): one plain folder in the room's paper, its
/// tab at the back edge and two ruled lines on its face —
/// the desk's loose paper standing thinner than in the
/// standing-folder years. Dressing, like the folder it
/// succeeds — no door, no figures.
class _FlatStatementFolder extends StatelessWidget {
  const _FlatStatementFolder({required this.dress});

  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: dress.paper,
        border: Border.all(color: dress.ink, width: 1),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x330F0803),
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(height: 2, color: dress.wordRed),
            const SizedBox(height: 4),
            Container(height: 1.5, color: dress.ink.withValues(alpha: 0.45)),
          ],
        ),
      ),
    );
  }
}

/// The monthly investment plan booklet lying flat at the
/// ledger's left foot in Era 3 (the Era 3 groundwork,
/// Section 4; Mockup 35 v3): a slim booklet in the room's
/// brighter sheet with its title rule in brass. Dressing,
/// like the folder — no door, no figures.
class _PlanBooklet extends StatelessWidget {
  const _PlanBooklet({required this.dress});

  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: dress.paperBright,
        border: Border.all(color: dress.ink, width: 1),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x330F0803),
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(height: 2, color: kBrassDeep),
            const SizedBox(height: 4),
            Container(height: 1.5, color: dress.ink.withValues(alpha: 0.45)),
          ],
        ),
      ),
    );
  }
}

/// The bound green book standing upright beside the ledger —
/// the Client Book (Decision 98: on the desk, with the
/// portfolio). Its cover is plain green, as the revised
/// drawing rules; the door's name is its hover.
class _GreenBook extends StatelessWidget {
  const _GreenBook({required this.dress});

  /// The room's dress: the book's cover stays its plain
  /// green, as the drawing rules it; only the page edge at
  /// its head takes the room's paper.
  final _RoomDress dress;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E4D3F),
        border: Border.all(color: const Color(0xFF143327), width: 1.5),
        borderRadius: BorderRadius.circular(2),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x330F0803),
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Container(height: 4, color: dress.paper),
          const SizedBox(height: 8),
          Container(height: 2, color: kBrassGold.withValues(alpha: 0.8)),
          const Spacer(),
          Container(height: 2, color: kBrassGold.withValues(alpha: 0.8)),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
