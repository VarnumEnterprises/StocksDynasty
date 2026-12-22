// Stocks Dynasty — the Settings page.
//
// The page stood in lib/main.dart from the Title Screen build
// until the office-as-room build (Mockup 20): the room's desk
// drawer bank is a door to this page from inside a firm's office,
// and the office stands in lib/founding.dart, so the page moves
// to its own file where both the title screen and the office can
// reach it. The page itself is unchanged by the move.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'brand.dart';
import 'encyclopedia.dart';
import 'founding.dart';
import 'saves.dart';

/// The Settings page, carrying the approved sections of Mockup 16
/// (v3 form) — Links, Sound, Reading and Motion, Play, and Saving.
/// The Encyclopedia section stands with them since the 0.16.x
/// line: the player's foresight standing of Decision 247, a real
/// control in the same form as the Links and Saving controls.
/// Sound carries no control and promises none: no music or sound
/// effects play yet, and their volume and mute controls arrive
/// with the Music and Sound line that brings the sounds
/// themselves (Bug Sweep M-1, Dec 19, 2026). Play carries no
/// control either: its note states the Game Speed fact and names
/// the control's seat, the Game Speed pair on the office's
/// Advance control (Bug Sweep N-1, Dec 19, 2026). Reading and
/// Motion carries no control and promises
/// none: its note states the standing facts — text size and
/// Reduce Motion are the device's own settings, honored by the
/// game (Decision 106). Links is real:
/// the link destination choice of Decision 57 — Default Browser
/// or In-Game Viewer — persisted in the app preferences
/// (lib/saves.dart) and honored by every link in the game, the
/// title screen footer's first among them. Saving is real: the
/// Autosave cadence of Decision 80, in the player's own terms —
/// Each Turn (the standard the game ships with), Every 15 Minutes,
/// or Never — persisted in the same preferences and honored by
/// every open firm. The Saving section stands on its own,
/// separate from Play and its Game Speed, as the mockup directs:
/// the one never displaces or crowds the other.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  AutosaveMode _mode = AutosaveMode.eachTurn;
  LinkOpenMode _linkMode = LinkOpenMode.defaultBrowser;
  EncyclopediaForesightMode _foresightMode = EncyclopediaForesightMode.timed;

  @override
  void initState() {
    super.initState();
    unawaited(_loadMode());
  }

  Future<void> _loadMode() async {
    final AppPreferences preferences = resolveSaveServices().preferences;
    final AutosaveMode mode = await preferences.autosaveMode();
    final LinkOpenMode linkMode = await preferences.linkOpenMode();
    final EncyclopediaForesightMode foresightMode =
        await preferences.encyclopediaForesightMode();
    standingEncyclopediaForesightMode = foresightMode;
    if (mounted) {
      setState(() {
        _mode = mode;
        _linkMode = linkMode;
        _foresightMode = foresightMode;
      });
    }
  }

  Future<void> _chooseForesightMode(EncyclopediaForesightMode mode) async {
    setState(() {
      _foresightMode = mode;
    });
    standingEncyclopediaForesightMode = mode;
    try {
      await resolveSaveServices().preferences.setEncyclopediaForesightMode(
        mode,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'The encyclopedia choice could not be written just now. '
              'It stands for this visit and will be offered again.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _chooseMode(AutosaveMode mode) async {
    setState(() {
      _mode = mode;
    });
    try {
      await resolveSaveServices().preferences.setAutosaveMode(mode);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'The autosave choice could not be written just now. '
              'It stands for this visit and will be offered again.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _chooseLinkMode(LinkOpenMode mode) async {
    setState(() {
      _linkMode = mode;
    });
    try {
      await resolveSaveServices().preferences.setLinkOpenMode(mode);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'The link choice could not be written just now. '
              'It stands for this visit and will be offered again.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'Settings',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
        children: <Widget>[
          _LinksSection(
            mode: _linkMode,
            onChoose: (LinkOpenMode mode) {
              unawaited(_chooseLinkMode(mode));
            },
          ),
          const _SettingsSection(
            heading: 'Sound',
            // The section promises nothing it does not hold
            // (Bug Sweep M-1): no music or sound effects play
            // yet — the Music and Sound line of the roadmap
            // brings them, and the separate volume and mute
            // controls this section once promised arrive with
            // the sounds themselves, to govern something real.
            note:
                'No music or sound effects play yet. Their '
                'separate volume and mute controls arrive with '
                'the music and sound themselves.',
          ),
          const _SettingsSection(
            heading: 'Reading and Motion',
            // The section promises nothing it does not hold
            // (Decision 106): both settings are the device's
            // own, and the game honors them — the text size
            // everywhere, and Reduce Motion in the instant
            // page changes of lib/main.dart.
            note:
                'Text Size follows your device setting, and the '
                'game honors it on every page. Reduce Motion '
                'follows your device setting too: with it on, '
                'page changes are instant — nothing slides or '
                'fades.',
          ),
          const _SettingsSection(
            heading: 'Play',
            // The note names the control's seat (Bug Sweep
            // N-1): the working Game Speed pair stands on the
            // office's Advance control, beside the clock and
            // the calendar.
            note:
                'Game Speed: Weekly is the normal pace. Monthly is '
                'the fast pace. The speed is set in the office, on '
                'the Advance control, where the Game Speed pair '
                'stands beside the clock and the calendar.',
          ),
          _SavingSection(
            mode: _mode,
            onChoose: (AutosaveMode mode) {
              unawaited(_chooseMode(mode));
            },
          ),
          _EncyclopediaSection(
            mode: _foresightMode,
            onChoose: (EncyclopediaForesightMode mode) {
              unawaited(_chooseForesightMode(mode));
            },
          ),
        ],
      ),
    );
  }
}

/// The Links section with its working link destination control:
/// the label and the two plaques of Decision 57 — Default Browser
/// and In-Game Viewer — in the same house style as the Saving
/// section below, the chosen one filled deep green with the brass
/// check dot. The choice governs every link in the game, the
/// title screen footer's three first among them, and how each
/// destination opens stands in lib/links.dart.
class _LinksSection extends StatelessWidget {
  const _LinksSection({required this.mode, required this.onChoose});

  final LinkOpenMode mode;
  final ValueChanged<LinkOpenMode> onChoose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              'Links',
              style: brandSerif(
                fontSize: 24,
                color: kBrandNavy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(width: 56, height: 2, color: kBrassGold),
          const SizedBox(height: 12),
          Text(
            'Open Links In',
            style: brandSerif(
              fontSize: 16,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (final LinkOpenMode option in LinkOpenMode.values)
                _SettingsOptionPlaque(
                  label: option.label,
                  selected: option == mode,
                  onPressed: () {
                    onChoose(option);
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Default Browser is the standard the game ships with. '
            'The license link always opens inside the game, under '
            'either choice.',
            style: brandSerif(
              fontSize: 15,
              color: kInkBrown.withValues(alpha: 0.85),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

/// The Encyclopedia section with its working foresight
/// control (Decision 247): the label and the two plaques —
/// Timed and All at Once — in the same house style as the
/// sections above, and the note stating the standing fact
/// plainly: no knowledge in the book is gated by era, and the
/// one exception stands under this choice alone.
class _EncyclopediaSection extends StatelessWidget {
  const _EncyclopediaSection({required this.mode, required this.onChoose});

  final EncyclopediaForesightMode mode;
  final ValueChanged<EncyclopediaForesightMode> onChoose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              'The Encyclopedia',
              style: brandSerif(
                fontSize: 24,
                color: kBrandNavy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(width: 56, height: 2, color: kBrassGold),
          const SizedBox(height: 12),
          Text(
            'Advantage-Bearing Entries',
            style: brandSerif(
              fontSize: 16,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (final EncyclopediaForesightMode option
                  in EncyclopediaForesightMode.values)
                _SettingsOptionPlaque(
                  label: option.label,
                  selected: option == mode,
                  onPressed: () {
                    onChoose(option);
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'No knowledge in the encyclopedia is gated by era: '
            'every entry stands open in every era. The one '
            'exception is an entry carrying knowledge that would '
            'give a player an unfair advantage read early. Timed '
            'is the standard the game ships with: those entries '
            'appear at their era. Under All at Once, they stand '
            'open from the start.',
            style: brandSerif(
              fontSize: 15,
              color: kInkBrown.withValues(alpha: 0.85),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

/// The Saving section with its working Autosave control: the label
/// and the three cadence plaques of Mockup 16 (v3), the chosen one
/// filled deep green with the brass check dot — selection carried
/// by fill, border, and the dot together, never by color alone.
class _SavingSection extends StatelessWidget {
  const _SavingSection({required this.mode, required this.onChoose});

  final AutosaveMode mode;
  final ValueChanged<AutosaveMode> onChoose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              'Saving',
              style: brandSerif(
                fontSize: 24,
                color: kBrandNavy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(width: 56, height: 2, color: kBrassGold),
          const SizedBox(height: 12),
          Text(
            'Autosave',
            style: brandSerif(
              fontSize: 16,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (final AutosaveMode option in AutosaveMode.values)
                _SettingsOptionPlaque(
                  label: option.label,
                  selected: option == mode,
                  onPressed: () {
                    onChoose(option);
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Each Turn is the standard the game ships with. Under '
            'Never, a firm is saved when you leave its office for '
            'the title screen.',
            style: brandSerif(
              fontSize: 15,
              color: kInkBrown.withValues(alpha: 0.85),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

/// One selectable option plaque, in the founding pages' established
/// style: cream paper and a brass frame unchosen; deep green fill,
/// a heavier frame, and the brass check dot when chosen. Mirrors
/// the founding file's option plaque; Dart privacy is per library,
/// and the styling is the one house style.
class _SettingsOptionPlaque extends StatelessWidget {
  const _SettingsOptionPlaque({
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
              if (selected) const _SettingsCheckDot(),
              if (selected) const SizedBox(width: 8),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

/// The gold check dot that marks a chosen option.
class _SettingsCheckDot extends StatelessWidget {
  const _SettingsCheckDot();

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
            color: kEraGreen,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.heading, required this.note});

  final String heading;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              heading,
              style: brandSerif(
                fontSize: 24,
                color: kBrandNavy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(width: 56, height: 2, color: kBrassGold),
          const SizedBox(height: 10),
          Text(
            note,
            style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.45),
          ),
        ],
      ),
    );
  }
}
