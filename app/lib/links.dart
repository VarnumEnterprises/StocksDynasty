// Stocks Dynasty — link opening: the destinations of Decision 79
// and the player's choice of Decision 57, in one place.
//
// The title screen footer's three links are the first links in
// the game: the word "project" to the game website, the words
// "Varnum Enterprises" (both occurrences) to varnent.com, and the
// license name to the license text. Every link in the game opens
// through this file, so the player's standing choice — Default
// Browser or In-Game Viewer, held in the app preferences
// (lib/saves.dart) — governs all of them the same way, and the
// citations that arrive in later builds follow the same route.
//
// How a web destination opens, per the choice:
//
//   * Default Browser — the destination is handed to the
//     platform through url_launcher in its external application
//     mode: the player's own browser, outside the game.
//   * In-Game Viewer — on the platforms whose in-app browser
//     view the platform itself provides (iOS, where it is
//     SFSafariViewController; Android, where it is a Custom Tab),
//     the destination opens in that view inside the game's own
//     task. On the desktop platforms (macOS, Windows, Linux) and
//     on the web, which provide no such view, the game opens its
//     own Link Destination page instead: the page names the
//     destination and its address in full, and carries one
//     plaque, Open in Default Browser, for the moment the player
//     chooses to follow it. The difference is the platform's,
//     stated here and on the page itself, never silent.
//
// The license name is the one link that never leaves the game:
// it opens the Legal page, which carries the full text of the
// PolyForm Noncommercial 1.0.0 license from the bundled asset —
// the repository's own LICENSE, verbatim — under either choice.
//
// Privacy, per the standing directive: url_launcher delegates to
// the platform and carries no analytics; nothing in this file
// records, reports, or follows a link anywhere. The game learns
// only that the player pressed it.

import 'dart:async';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, visibleForTesting;
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'brand.dart';
import 'saves.dart';

/// The bundled asset carrying the license text: the repository's
/// LICENSE file, verbatim.
const String kLicenseAsset = 'assets/legal/polyform-noncommercial-1.0.0.txt';

/// One destination a link in the game can lead to. The web
/// destinations carry their address; the license text carries
/// none, because it opens inside the game.
enum LinkDestination {
  gameWebsite(
    heading: 'The Stocks Dynasty Website',
    address: 'https://stocksdynasty.com',
  ),
  varnumEnterprises(
    heading: 'The Varnum Enterprises Website',
    address: 'https://varnent.com',
  ),
  licenseText(heading: 'PolyForm Noncommercial 1.0.0', address: null);

  const LinkDestination({required this.heading, required this.address});

  /// The destination's name, as the Link Destination page and
  /// the screen reader speak it.
  final String heading;

  /// The full address of a web destination; null for the license
  /// text, which opens on the Legal page instead.
  final String? address;

  Uri? get uri {
    final String? value = address;
    return value == null ? null : Uri.parse(value);
  }
}

/// The platform hand-off itself: given an address and the mode
/// to open it in, open it. Production stands on url_launcher;
/// the tests stand on [debugLinkLauncher].
typedef LinkLauncher = Future<bool> Function(Uri uri, LaunchMode mode);

/// Test seam: when set, every platform hand-off goes through
/// this function instead of url_launcher, so the widget tests
/// can watch the routed destination and mode without a browser
/// ever opening. Production code never sets it.
@visibleForTesting
LinkLauncher? debugLinkLauncher;

Future<bool> _launch(Uri uri, LaunchMode mode) {
  final LinkLauncher? debug = debugLinkLauncher;
  if (debug != null) {
    return debug(uri, mode);
  }
  return launchUrl(uri, mode: mode);
}

/// Whether this platform provides an in-app browser view of its
/// own for the In-Game Viewer choice: iOS and Android do;
/// the desktop platforms and the web do not, and take the Link
/// Destination page instead.
bool get _platformHasInAppBrowserView {
  return defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;
}

/// Opens [destination] from [context], following the player's
/// standing link choice. This is the one route every link in
/// the game takes.
Future<void> openLink(BuildContext context, LinkDestination destination) async {
  if (destination == LinkDestination.licenseText) {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return const LegalPage();
        },
      ),
    );
    return;
  }
  final Uri uri = destination.uri!;
  final LinkOpenMode mode = await resolveSaveServices().preferences
      .linkOpenMode();
  if (!context.mounted) {
    return;
  }
  if (mode == LinkOpenMode.defaultBrowser) {
    await _launch(uri, LaunchMode.externalApplication);
    return;
  }
  if (_platformHasInAppBrowserView) {
    await _launch(uri, LaunchMode.inAppBrowserView);
    return;
  }
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) {
        return LinkDestinationPage(destination: destination);
      },
    ),
  );
}

/// Hands [destination]'s address to the default browser, from
/// any page: the Link Destination page's one plaque, and the
/// route a player on a platform without an in-app browser view
/// takes when they choose to follow a link onward.
Future<void> openInDefaultBrowser(LinkDestination destination) async {
  final Uri? uri = destination.uri;
  if (uri == null) {
    return;
  }
  await _launch(uri, LaunchMode.externalApplication);
}

/// The Legal page: the full text of the PolyForm Noncommercial
/// 1.0.0 license, read from the bundled asset — the repository's
/// own LICENSE, verbatim — in a scrollable page the player can
/// read at their own pace. Reading never advances the clock,
/// here as everywhere in the game.
class LegalPage extends StatelessWidget {
  const LegalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'License',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<String>(
        future: rootBundle.loadString(kLicenseAsset),
        builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'The license text could not be read just now. '
                  'The game stands under the PolyForm '
                  'Noncommercial 1.0.0 license all the same.',
                  style: brandSerif(fontSize: 16, color: kInkBrown),
                ),
              ),
            );
          }
          final String? text = snapshot.data;
          if (text == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: SelectableText(
                text,
                style: brandSerif(
                  fontSize: 14.5,
                  color: kInkBrown,
                  height: 1.55,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The Link Destination page: where the In-Game Viewer choice
/// leads on a platform that provides no in-app browser view of
/// its own. The page states plainly where the link leads — the
/// destination's name and its full address — says why the link
/// opened here, and carries one plaque, Open in Default
/// Browser, for following it onward.
class LinkDestinationPage extends StatelessWidget {
  const LinkDestinationPage({super.key, required this.destination});

  final LinkDestination destination;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'Link Destination',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      destination.heading,
                      textAlign: TextAlign.center,
                      style: brandSerif(
                        fontSize: 26,
                        color: kBrandNavy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SelectableText(
                    destination.address!,
                    textAlign: TextAlign.center,
                    style: brandSerif(fontSize: 17, color: kInkBrown),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Your Links setting opens links inside the '
                    'game. On this platform the game shows the '
                    'destination here, in full, and the choice to '
                    'follow it stays yours.',
                    textAlign: TextAlign.center,
                    style: brandSerif(
                      fontSize: 15.5,
                      color: kInkBrown.withValues(alpha: 0.85),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: 300,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        unawaited(openInDefaultBrowser(destination));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPaperCream,
                        foregroundColor: kInkBrown,
                        elevation: 0,
                        side: const BorderSide(color: kBrassGold, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        textStyle: brandSerif(fontSize: 18, letterSpacing: 1),
                      ),
                      child: const Text('Open in Default Browser'),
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
