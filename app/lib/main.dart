// Stocks Dynasty — Title Screen.
//
// This screen implements approved Mockup 14 (v4 form): the Negative Line
// Crown medallion on the brand navy field, the name in title case, the era
// line, four equal actions, and the two-line legal footer whose three links
// follow Decision 79.
//
// Build notes:
//   * The medallion is the adopted master vector itself (Marketing,
//     master v14), rendered from the bundled SVG by flutter_svg —
//     the gold mark whole and uncropped on its navy disc, inside
//     the brass rim the approved screen draws around it.
//   * The name is set in Source Serif 4, bundled with the app from
//     Adobe's open-source release under the SIL Open Font License
//     1.1; the fallback chain in lib/brand.dart stands behind it.
//   * The background is the approved Mockup 1 office scene (v2) as
//     the living backdrop, under the navy treatment: a navy wash
//     overall, deepening toward the edges, so the lockup reads
//     first, as Mockup 14 draws it.
//   * The footer links are live (Decision 79), opening through
//     lib/links.dart under the player's link destination choice
//     (Decision 57): the license name opens the Legal page in the
//     game; the two web links open in the default browser or the
//     in-game viewer, as the Settings Links control stands.
//   * New Firm opens the founding flow (lib/founding.dart): character
//     creation, firm naming, and the first office. Continue restores
//     the most recently saved firm and Your Firms opens the firm
//     book (lib/firms.dart); saving stands in lib/saves.dart.
//     Settings navigates to the settings page below, whose Links
//     and Saving sections are working controls (Decisions 57 and
//     80) while its other sections remain the approved placeholder
//     notes.

import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'brand.dart';
import 'firms.dart';
import 'founding.dart';
import 'links.dart';
import 'saves.dart';

export 'brand.dart';

void main() {
  runApp(const StocksDynastyApp());
}

class StocksDynastyApp extends StatelessWidget {
  const StocksDynastyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stocks Dynasty',
      // The approved title screen carries no debug banner.
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kBrandNavy),
      ),
      home: const TitleScreen(),
    );
  }
}

class TitleScreen extends StatelessWidget {
  const TitleScreen({super.key});

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return const SettingsPage();
        },
      ),
    );
  }

  void _openFoundingFlow(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return const FoundingFlowPage();
        },
      ),
    );
  }

  /// Continue: restore the most recently saved firm and open its
  /// office (the restore route itself stands in lib/firms.dart).
  /// The door never does nothing silently: with no firm saved it
  /// says so, and when the newest file in the book cannot be read
  /// it says that instead — the file is left untouched either way.
  Future<void> _openContinue(BuildContext context) async {
    final SaveServices services = resolveSaveServices();
    final FirmListResult result;
    try {
      result = await services.store.listFirms();
    } catch (_) {
      if (context.mounted) {
        await showPlainMessage(
          context,
          title: 'Continue',
          message:
              'The saved firms could not be read just now. Nothing '
              'has been changed.',
        );
      }
      return;
    }
    if (!context.mounted) {
      return;
    }
    if (result.isEmpty) {
      await showPlainMessage(
        context,
        title: 'Continue',
        message:
            'No firm has been saved yet. Found a firm first, and '
            'it will stand here waiting for you.',
      );
      return;
    }
    final SavedFirm? newest = result.firms.isEmpty ? null : result.firms.first;
    final bool newestIsUnreadable = result.unreadable.any(
      (UnreadableSave entry) =>
          newest == null || entry.savedAt.isAfter(newest.savedAt),
    );
    if (newestIsUnreadable || newest == null) {
      await showPlainMessage(
        context,
        title: 'Continue',
        message:
            'The most recently saved firm could not be read. Its '
            'file has been left untouched.',
      );
      return;
    }
    await openSavedFirm(context, services: services, save: newest.save);
  }

  void _openYourFirms(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return const YourFirmsPage();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBrandNavy,
      body: Stack(
        children: <Widget>[
          const _OfficeBackdrop(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 40,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        const _CrownMedallion(size: 176),
                        const SizedBox(height: 28),
                        Semantics(
                          header: true,
                          child: Text(
                            'Stocks Dynasty',
                            textAlign: TextAlign.center,
                            style: brandSerif(
                              fontSize: 46,
                              color: kBrassGold,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const _EraLine(),
                        const SizedBox(height: 44),
                        _TitleButton(
                          label: 'New Firm',
                          onPressed: () {
                            _openFoundingFlow(context);
                          },
                        ),
                        const SizedBox(height: 14),
                        _TitleButton(
                          label: 'Continue',
                          onPressed: () {
                            unawaited(_openContinue(context));
                          },
                        ),
                        const SizedBox(height: 14),
                        _TitleButton(
                          label: 'Your Firms',
                          onPressed: () {
                            _openYourFirms(context);
                          },
                        ),
                        const SizedBox(height: 14),
                        _TitleButton(
                          label: 'Settings',
                          onPressed: () {
                            _openSettings(context);
                          },
                        ),
                        const SizedBox(height: 48),
                        const _LegalFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The living backdrop of approved Mockup 14: the 1926 office
/// scene of approved Mockup 1 (v2), laid full-bleed behind the
/// lockup under the navy treatment — a navy wash over the whole
/// scene, deepening toward the edges, so the warm office glows
/// through at the center and the foreground reads first. The
/// scene carries no information; it is set dressing, and the
/// semantics tree passes it by.
///
/// The render stands at 1920 by 1280, which carries a desktop
/// window at its own size without softening; on a larger display
/// it upscales gently, as a backdrop may. Production art at a
/// higher resolution can replace the asset without a code change.
class _OfficeBackdrop extends StatelessWidget {
  const _OfficeBackdrop();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ExcludeSemantics(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.asset(
              'assets/images/office-1926.webp',
              fit: BoxFit.cover,
              // While the scene loads, and if it ever cannot, the
              // field stands on the plain brand navy, as the first
              // title build shipped it.
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? stack) {
                    return const ColoredBox(color: kBrandNavy);
                  },
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.15),
                  radius: 1.15,
                  colors: <Color>[
                    Color(0x8C121758),
                    Color(0xC4121758),
                    Color(0xF2121758),
                  ],
                  stops: <double>[0, 0.55, 1],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The era line: "1926 — 2026", letterspaced, flanked by rules, exactly
/// as the approved lockup carries it.
class _EraLine extends StatelessWidget {
  const _EraLine();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 44,
          height: 1,
          color: kBrassGold.withValues(alpha: 0.6),
        ),
        const SizedBox(width: 16),
        Text(
          '1926 — 2026',
          style: brandSerif(fontSize: 15, color: kPaperCream, letterSpacing: 6),
        ),
        const SizedBox(width: 16),
        Container(
          width: 44,
          height: 1,
          color: kBrassGold.withValues(alpha: 0.6),
        ),
      ],
    );
  }
}

/// One of the four equal title actions: a cream paper plaque with a brass
/// frame and dark serif text, as drawn in approved Mockup 14.
///
/// The wrapper carries the semantics label and the button trait, so the
/// action reads plainly to assistive technology; the plaque itself stays
/// keyboard focusable and activates with Enter or Space, as a button
/// should.
class _TitleButton extends StatelessWidget {
  const _TitleButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: SizedBox(
          width: 300,
          height: 54,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: kPaperCream,
              foregroundColor: kInkBrown,
              elevation: 0,
              side: const BorderSide(color: kBrassGold, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              textStyle: brandSerif(fontSize: 19, letterSpacing: 1.2),
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

/// The two-line legal footer of Decision 79, in its two set lines with
/// the break before the licensing statement:
///
///   Line 1: Stocks Dynasty is a project of Varnum Enterprises
///           · © 2026 Varnum Enterprises
///   Line 2: Source Available under PolyForm Noncommercial 1.0.0
///
/// Three spans are links: the word "project" to the game website, the
/// words "Varnum Enterprises" (both occurrences, as approved) to the
/// Varnum Enterprises website, and the license name to the license text.
/// The links carry their own quiet treatment — a soft brass-gold lift
/// with the faintest hint of an underline — a third link kind, distinct
/// from citation links (solid underline) and encyclopedia links (dotted
/// underline).
///
/// The links are live, opening through lib/links.dart under the
/// player's link destination choice (Decision 57). Each link stands
/// as its own segment with its own semantics — the link trait, a
/// label naming where it leads, and its own tap action — so a
/// screen reader reaches and activates each one on its own. The
/// footer as a whole keeps its full plain-language label, standing
/// as its own node above the segments.
class _LegalFooter extends StatelessWidget {
  const _LegalFooter();

  @override
  Widget build(BuildContext context) {
    final TextStyle baseStyle = brandSerif(
      fontSize: 12.5,
      color: kPaperCream.withValues(alpha: 0.72),
      height: 1.5,
    );
    final TextStyle linkStyle = baseStyle.copyWith(
      color: kBrassGold,
      decoration: TextDecoration.underline,
      decorationColor: kBrassGold.withValues(alpha: 0.45),
    );

    // The plain segments carry no semantics of their own: left
    // bare, their text would gather into the footer's own node
    // and repeat the sentence the full label already speaks.
    Widget plain(String text) {
      return ExcludeSemantics(child: Text(text, style: baseStyle));
    }

    Widget link({
      required String text,
      required String semanticsLabel,
      required LinkDestination destination,
    }) {
      void open() {
        unawaited(openLink(context, destination));
      }

      return Semantics(
        link: true,
        label: semanticsLabel,
        onTap: open,
        child: ExcludeSemantics(
          child: GestureDetector(
            onTap: open,
            child: Text(text, style: linkStyle),
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      label:
          'Stocks Dynasty is a project of Varnum Enterprises. '
          'Copyright 2026 Varnum Enterprises. '
          'Source Available under PolyForm Noncommercial 1.0.0.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              plain('Stocks Dynasty is a '),
              link(
                text: 'project',
                semanticsLabel: 'project, link to the Stocks Dynasty website',
                destination: LinkDestination.gameWebsite,
              ),
              plain(' of '),
              link(
                text: 'Varnum Enterprises',
                semanticsLabel:
                    'Varnum Enterprises, link to the Varnum '
                    'Enterprises website',
                destination: LinkDestination.varnumEnterprises,
              ),
              plain(' · © 2026 '),
              link(
                text: 'Varnum Enterprises',
                semanticsLabel:
                    'Varnum Enterprises, link to the Varnum '
                    'Enterprises website',
                destination: LinkDestination.varnumEnterprises,
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              plain('Source Available under '),
              link(
                text: 'PolyForm Noncommercial 1.0.0',
                semanticsLabel:
                    'PolyForm Noncommercial 1.0.0, link to the '
                    'license text',
                destination: LinkDestination.licenseText,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The Negative Line Crown medallion: the adopted master vector
/// itself (Marketing, master v14), rendered from the bundled SVG —
/// the brass gold mark whole and uncropped on its navy disc, as
/// the brand rules require — inside the brass rim the approved
/// screen draws around the disc. No part of the mark is redrawn.
class _CrownMedallion extends StatelessWidget {
  const _CrownMedallion({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'The Stocks Dynasty crown mark',
      child: ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: kBrandNavy,
            border: Border.all(color: kBrassGold, width: size * 0.035),
          ),
          child: ClipOval(
            child: SvgPicture.asset(
              'assets/images/crown-mark.svg',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}

/// The Settings page, carrying the approved sections of Mockup 16
/// (v3 form) — Links, Sound, Reading and Motion, Play, and Saving.
/// Three sections still carry their placeholder notes; the controls
/// themselves arrive with their own build steps. Links is real:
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

  @override
  void initState() {
    super.initState();
    unawaited(_loadMode());
  }

  Future<void> _loadMode() async {
    final AppPreferences preferences = resolveSaveServices().preferences;
    final AutosaveMode mode = await preferences.autosaveMode();
    final LinkOpenMode linkMode = await preferences.linkOpenMode();
    if (mounted) {
      setState(() {
        _mode = mode;
        _linkMode = linkMode;
      });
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
            note:
                'Music and Sound Effects carry separate volume and '
                'mute controls.',
          ),
          const _SettingsSection(
            heading: 'Reading and Motion',
            note: 'Text Size and Reduce Motion live in this section.',
          ),
          const _SettingsSection(
            heading: 'Play',
            note:
                'Game Speed: Weekly is the normal pace. Monthly is '
                'the fast pace.',
          ),
          _SavingSection(
            mode: _mode,
            onChoose: (AutosaveMode mode) {
              unawaited(_chooseMode(mode));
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
          style: ElevatedButton.styleFrom(
            backgroundColor: selected ? kEraGreen : kPaperCream,
            foregroundColor: selected ? kPaperCream : kInkBrown,
            elevation: 0,
            side: BorderSide(color: kBrassGold, width: selected ? 2.5 : 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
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
