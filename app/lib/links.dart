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
// Citations (Decision 63: source name, comma, date, the whole
// citation forming the link) open through this file too, by the
// same standing choice. A citation can only open where the
// project holds a real address for its source: the table in
// citationDestinationFor carries the two the research files
// ground — the Chronicle on FRASER and the Moody's Manual in
// the HathiTrust catalog. A citation whose source has no single
// address in the record (The Annalist and the New York Times
// live issue by issue in the archives) renders as plain text in
// the same format — a citation is never dressed as a link to an
// address the project does not hold.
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
  await _openAddress(
    context,
    address: destination.address!,
    page: LinkDestinationPage(destination: destination),
  );
}

/// Opens a web address that is not one of the fixed
/// [LinkDestination]s — a citation's source, above all — from
/// [context], following the same standing choice as [openLink]:
/// the default browser, the platform's in-app browser view, or
/// the game's own destination page on a platform without one.
Future<void> openExternalLink(
  BuildContext context, {
  required String heading,
  required String address,
}) async {
  await _openAddress(
    context,
    address: address,
    page: ExternalDestinationPage(heading: heading, address: address),
  );
}

/// The shared route of [openLink] and [openExternalLink]: the
/// standing choice decides between the default browser, the
/// platform's in-app browser view, and the game's own
/// destination page — [page], which the caller builds for its
/// destination, so each link kind keeps its own page.
Future<void> _openAddress(
  BuildContext context, {
  required String address,
  required Widget page,
}) async {
  final Uri uri = Uri.parse(address);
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
        return page;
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

/// Hands a plain [address] to the default browser: the
/// External Destination page's one plaque.
Future<void> openAddressInDefaultBrowser(String address) async {
  await _launch(Uri.parse(address), LaunchMode.externalApplication);
}

/// Where a citation's source can be read: the destination a
/// citation link opens. Only sources with a real address in the
/// project's own research record stand here.
class CitationDestination {
  const CitationDestination({required this.heading, required this.address});

  /// The destination's name, as the destination page and the
  /// screen reader speak it.
  final String heading;

  /// The full address of the source's home in its archive.
  final String address;
}

/// The destination for the source a citation names — the text
/// before the citation's first comma — or null where the record
/// holds no single address for that source, in which case the
/// citation renders as plain text and opens nothing. The two
/// addresses stand in the project's research files: the
/// FRASER inventory for the Chronicle, the data research file
/// for the Moody's Manual catalog record.
CitationDestination? citationDestinationFor(String citation) {
  final int comma = citation.indexOf(',');
  final String source = (comma < 0 ? citation : citation.substring(0, comma))
      .trim();
  switch (source) {
    case 'Commercial and Financial Chronicle':
      return const CitationDestination(
        heading: 'The Commercial and Financial Chronicle on FRASER',
        address:
            'https://fraser.stlouisfed.org/title/commercial-financial-chronicle-1339',
      );
    case "Moody's Manual":
      return const CitationDestination(
        heading: "The Moody's Manual of Investments in the HathiTrust Catalog",
        address: 'https://catalog.hathitrust.org/Record/102781858',
      );
  }
  return null;
}

/// A citation in the game's one format (Decision 63): source
/// name, comma, date, the whole citation forming the link.
///
/// Where the citation's source has a destination in
/// [citationDestinationFor], the citation is a link with a SOLID
/// underline — the citation treatment, distinct from the dotted
/// underline of an encyclopedia link (Decision 67) — opening
/// through the player's standing link choice. Where it has
/// none, the citation stands as plain italic text in the same
/// format: the format never changes, and no address is invented
/// to fill it.
class CitationLink extends StatelessWidget {
  const CitationLink({super.key, required this.citation, this.fontSize = 13.5});

  final String citation;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final CitationDestination? destination = citationDestinationFor(citation);
    if (destination == null) {
      return Text(
        citation,
        style: TextStyle(
          fontSize: fontSize,
          color: kInkBrown.withValues(alpha: 0.75),
          fontStyle: FontStyle.italic,
          height: 1.4,
        ),
      );
    }
    return Semantics(
      button: true,
      label: 'Citation: $citation',
      onTap: () {
        unawaited(
          openExternalLink(
            context,
            heading: destination.heading,
            address: destination.address,
          ),
        );
      },
      child: ExcludeSemantics(
        child: TextButton(
          onPressed: () {
            unawaited(
              openExternalLink(
                context,
                heading: destination.heading,
                address: destination.address,
              ),
            );
          },
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: kBrandNavy,
            textStyle: TextStyle(
              fontSize: fontSize,
              fontStyle: FontStyle.italic,
            ),
          ),
          child: Text(
            citation,
            style: const TextStyle(
              decoration: TextDecoration.underline,
              decorationColor: kBrandNavy,
            ),
          ),
        ),
      ),
    );
  }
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
    return _DestinationScaffold(
      heading: destination.heading,
      address: destination.address!,
      onFollow: () {
        unawaited(openInDefaultBrowser(destination));
      },
    );
  }
}

/// The destination page for an address that is not one of the
/// fixed [LinkDestination]s — a citation's source, opened
/// through [openExternalLink]. The same page in every respect
/// that matters: the destination named, its address in full,
/// and one plaque for following it onward.
class ExternalDestinationPage extends StatelessWidget {
  const ExternalDestinationPage({
    super.key,
    required this.heading,
    required this.address,
  });

  final String heading;
  final String address;

  @override
  Widget build(BuildContext context) {
    return _DestinationScaffold(
      heading: heading,
      address: address,
      onFollow: () {
        unawaited(openAddressInDefaultBrowser(address));
      },
    );
  }
}

/// The one body both destination pages share.
class _DestinationScaffold extends StatelessWidget {
  const _DestinationScaffold({
    required this.heading,
    required this.address,
    required this.onFollow,
  });

  final String heading;
  final String address;
  final VoidCallback onFollow;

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
                      heading,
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
                    address,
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
                      onPressed: onFollow,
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
