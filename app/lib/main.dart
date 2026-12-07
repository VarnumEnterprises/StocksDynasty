// Stocks Dynasty — Title Screen.
//
// This screen implements approved Mockup 14 (v4 form): the Negative Line
// Crown medallion on the brand navy field, the name in title case, the era
// line, four equal actions, and the two-line legal footer whose three links
// follow Decision 79.
//
// Build notes for this pass:
//   * The medallion below is a CustomPainter approximation of the mark.
//     The adopted master vector (Marketing, master v14) swaps in as the
//     production art in a later step; the painter keeps the mark whole and
//     uncropped, as the brand rules require.
//   * The name is set in Source Serif 4 when that family is bundled with
//     the app. Until the font files land, the fallback chain below carries
//     the serif voice (Georgia on Apple platforms, Times New Roman, then
//     the platform serif).
//   * The footer link targets are wired to placeholder handlers that do
//     nothing yet. Real link opening arrives with the link destination
//     setting (Decision 57): Default Browser or In-Game Viewer. No browser
//     opens in this pass.
//   * New Firm opens the founding flow (lib/founding.dart): character
//     creation, firm naming, and the first office. Continue restores
//     the most recently saved firm and Your Firms opens the firm
//     book (lib/firms.dart); saving stands in lib/saves.dart.
//     Settings navigates to the settings page below, whose Saving
//     section is a working control (Decision 80) while its other
//     sections remain the approved placeholder notes.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'brand.dart';
import 'firms.dart';
import 'founding.dart';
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
    final SavedFirm? newest = result.firms.isEmpty
        ? null
        : result.firms.first;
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
      body: SafeArea(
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
/// underline). Their handlers are placeholders in this pass.
class _LegalFooter extends StatefulWidget {
  const _LegalFooter();

  @override
  State<_LegalFooter> createState() => _LegalFooterState();
}

class _LegalFooterState extends State<_LegalFooter> {
  late final TapGestureRecognizer _projectLinkRecognizer;
  late final TapGestureRecognizer _varnumLinkRecognizer;
  late final TapGestureRecognizer _varnumCopyrightLinkRecognizer;
  late final TapGestureRecognizer _licenseLinkRecognizer;

  // Placeholder link handlers (Decision 79). The destinations are the
  // game website, varnent.com, and the license text; opening behavior
  // follows the link destination setting (Decision 57) in a later build.
  void _openGameWebsite() {}
  void _openVarnumEnterprisesWebsite() {}
  void _openLicenseText() {}

  @override
  void initState() {
    super.initState();
    _projectLinkRecognizer = TapGestureRecognizer()..onTap = _openGameWebsite;
    _varnumLinkRecognizer = TapGestureRecognizer()
      ..onTap = _openVarnumEnterprisesWebsite;
    _varnumCopyrightLinkRecognizer = TapGestureRecognizer()
      ..onTap = _openVarnumEnterprisesWebsite;
    _licenseLinkRecognizer = TapGestureRecognizer()..onTap = _openLicenseText;
  }

  @override
  void dispose() {
    _projectLinkRecognizer.dispose();
    _varnumLinkRecognizer.dispose();
    _varnumCopyrightLinkRecognizer.dispose();
    _licenseLinkRecognizer.dispose();
    super.dispose();
  }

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
    return Semantics(
      label:
          'Stocks Dynasty is a project of Varnum Enterprises. '
          'Copyright 2026 Varnum Enterprises. '
          'Source Available under PolyForm Noncommercial 1.0.0.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text.rich(
            TextSpan(
              style: baseStyle,
              children: <TextSpan>[
                const TextSpan(text: 'Stocks Dynasty is a '),
                TextSpan(
                  text: 'project',
                  style: linkStyle,
                  recognizer: _projectLinkRecognizer,
                ),
                const TextSpan(text: ' of '),
                TextSpan(
                  text: 'Varnum Enterprises',
                  style: linkStyle,
                  recognizer: _varnumLinkRecognizer,
                ),
                const TextSpan(text: ' · © 2026 '),
                TextSpan(
                  text: 'Varnum Enterprises',
                  style: linkStyle,
                  recognizer: _varnumCopyrightLinkRecognizer,
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          Text.rich(
            TextSpan(
              style: baseStyle,
              children: <TextSpan>[
                const TextSpan(text: 'Source Available under '),
                TextSpan(
                  text: 'PolyForm Noncommercial 1.0.0',
                  style: linkStyle,
                  recognizer: _licenseLinkRecognizer,
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// The Negative Line Crown medallion, drawn as a CustomPainter
/// approximation for this pass: a brass-rimmed navy disc, the crown in
/// brass gold, the rising line cut through the crown body in navy
/// negative space and leaving the crown as a gold line that ends in an
/// arrowhead at the top right. The adopted master vector replaces this
/// painter as the production art in a later step.
class _CrownMedallion extends StatelessWidget {
  const _CrownMedallion({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'The Stocks Dynasty crown mark',
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size(size, size),
          painter: _CrownMedallionPainter(),
        ),
      ),
    );
  }
}

class _CrownMedallionPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2;

    // The disc: a deep navy field inside a brass rim.
    final Paint discPaint = Paint()..color = const Color(0xFF0D1040);
    canvas.drawCircle(center, radius, discPaint);
    final Paint rimPaint = Paint()
      ..color = kBrassGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.07;
    canvas.drawCircle(center, radius - radius * 0.035, rimPaint);
    final Paint innerRingPaint = Paint()
      ..color = kBrassGold.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius * 0.86, innerRingPaint);

    // Crown geometry, in units of the disc radius, relative to center.
    Offset point(double x, double y) {
      return Offset(center.dx + x * radius, center.dy + y * radius);
    }

    // The crown body: three points with two valleys over a straight base.
    final Path crown = Path()
      ..moveTo(point(-0.52, 0.30).dx, point(-0.52, 0.30).dy)
      ..lineTo(point(-0.52, -0.18).dx, point(-0.52, -0.18).dy)
      ..lineTo(point(-0.26, 0.02).dx, point(-0.26, 0.02).dy)
      ..lineTo(point(0.0, -0.34).dx, point(0.0, -0.34).dy)
      ..lineTo(point(0.26, 0.02).dx, point(0.26, 0.02).dy)
      ..lineTo(point(0.52, -0.18).dx, point(0.52, -0.18).dy)
      ..lineTo(point(0.52, 0.30).dx, point(0.52, 0.30).dy)
      ..close();
    final Paint crownPaint = Paint()..color = kBrassGold;
    canvas.drawPath(crown, crownPaint);

    // The rising line, cut through the crown body in navy negative space.
    final Path cut = Path()
      ..moveTo(point(-0.44, 0.16).dx, point(-0.44, 0.16).dy)
      ..lineTo(point(-0.18, 0.05).dx, point(-0.18, 0.05).dy)
      ..lineTo(point(0.02, 0.10).dx, point(0.02, 0.10).dy)
      ..lineTo(point(0.20, -0.02).dx, point(0.20, -0.02).dy)
      ..lineTo(point(0.38, -0.04).dx, point(0.38, -0.04).dy);
    final Paint cutPaint = Paint()
      ..color = const Color(0xFF0D1040)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(cut, cutPaint);

    // The line leaves the crown in gold and ends in an arrowhead.
    final Offset exitStart = point(0.38, -0.04);
    final Offset exitEnd = point(0.60, -0.30);
    final Paint linePaint = Paint()
      ..color = kBrassGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.055
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(exitStart, exitEnd, linePaint);

    final double angle = math.atan2(
      exitEnd.dy - exitStart.dy,
      exitEnd.dx - exitStart.dx,
    );
    final double headLength = radius * 0.16;
    final double headSpread = 0.42;
    Offset headPoint(double direction) {
      return Offset(
        exitEnd.dx + headLength * math.cos(direction),
        exitEnd.dy + headLength * math.sin(direction),
      );
    }

    final Path arrowhead = Path()
      ..moveTo(exitEnd.dx, exitEnd.dy)
      ..lineTo(
        headPoint(angle + math.pi - headSpread).dx,
        headPoint(angle + math.pi - headSpread).dy,
      )
      ..lineTo(
        headPoint(angle + math.pi + headSpread).dx,
        headPoint(angle + math.pi + headSpread).dy,
      )
      ..close();
    canvas.drawPath(arrowhead, crownPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

/// The Settings page, carrying the approved sections of Mockup 16
/// (v3 form) — Links, Sound, Reading and Motion, Play, and Saving.
/// Four sections still carry their placeholder notes; the controls
/// themselves arrive with their own build steps. Saving is real:
/// the Autosave cadence of Decision 80, in the player's own terms —
/// Each Turn (the standard the game ships with), Every 15 Minutes,
/// or Never — persisted in the app preferences (lib/saves.dart) and
/// honored by every open firm. The Saving section stands on its
/// own, separate from Play and its Game Speed, as the mockup
/// directs: the one never displaces or crowds the other.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  AutosaveMode _mode = AutosaveMode.eachTurn;

  @override
  void initState() {
    super.initState();
    unawaited(_loadMode());
  }

  Future<void> _loadMode() async {
    final AutosaveMode mode = await resolveSaveServices().preferences
        .autosaveMode();
    if (mounted) {
      setState(() {
        _mode = mode;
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
          const _SettingsSection(
            heading: 'Links',
            note: 'Open Links In: Default Browser or In-Game Viewer.',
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
