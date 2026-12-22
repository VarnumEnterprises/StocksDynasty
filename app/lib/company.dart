// The Company Detail screen: Mockup 3, approved in its v11
// form, carrying Decisions 33 and 53 to 69.
//
// Decision 33: a company's own page — its profile, its price
// history, and its big connected news, everything stopping at
// the in-game date. Nothing on this page looks ahead: the price
// history ends at the last point the calendar has reached, the
// news ends at the morning the player stands on, and every
// figure is read from the record as of that date.
//
// What the page is built from — and only that (the data honesty
// rule of the build): the pack's prices and monthly ranges, the
// pack's corporate-action log, and the bundled company
// descriptions file. The mockup's fuller fact card (shares
// outstanding, earnings per share, employees, headquarters,
// founded) waits on structured data the dataset does not yet
// carry; those points are not drawn here at all — no invented
// value and no invented none — and the fact rows below are
// built so each point joins the card the day its data lands.
// The build report names every such gap for the Data line.
//
// The anatomy, decision by decision:
//   * The description (Decision 60) stands with NO header of
//     its own (Decision 61); its citations stand in the Sources
//     section at the foot, in the one citation format.
//   * The facts are structured one-line data points (Decisions
//     53 and 58): label, value, and — where the record carries
//     an earlier known value — the direction against it in
//     words, with the earlier period named (Decision 54).
//   * A "none" value is never bare (Decision 62): the dividend
//     line states the year it covers and what the record holds
//     since its first page, in the decision's own form.
//   * Fact labels that pass the teaching test carry
//     encyclopedia links (Decisions 65, 66 and 69) — the dotted
//     underline, the summary card, and the article page of
//     lib/encyclopedia.dart. Headquarters is the standing plain
//     example and takes no link; it is not drawn yet in any case.
//   * Citations throughout follow Decision 63 — source name,
//     comma, date, the whole citation the link, with a solid
//     underline — and open through the player's Links setting
//     (Decision 57) by way of lib/links.dart.
//   * The screen scrolls (Decision 59, applied responsively),
//     every element carries its meaning in words for the screen
//     reader, and direction is never carried by color alone.
//
// The descriptions file is the dataset line's own deliverable,
// bundled byte-identical from data-proof/starter-slice. It is
// loaded at the founding gate beside the news deck, with its
// own plain failure dialog (lib/founding.dart); a company with
// no description record simply shows none — never a fabricated
// line.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'data_set.dart';
import 'encyclopedia.dart';
import 'founding.dart';
import 'house_state.dart';
import 'links.dart';
import 'news.dart';
import 'options.dart';
import 'saves.dart';
import 'technology.dart';

/// The bundled asset carrying the company descriptions: the
/// dataset line's descriptions file, verbatim. It is the
/// historical set's descriptions file (Decision 136).
const String kCompanyDescriptionsAsset =
    'assets/descriptions/company-descriptions-1926.json';

/// The Invented Century's descriptions file (Decisions 136
/// and 137): the dataset line's descriptions for its thirty
/// invented companies, under its shipped name. The file landed
/// from the dataset line as shipped (data-proof/trial,
/// TRIAL-DATA-COVERAGE-2026-12-16-v1) and stands bundled under
/// this name, carried into the game's descriptions shape at
/// intake — each record under the game's field names, its
/// company's name joined from the set's own packs; the text,
/// the as-of dates, and the citations are the shipped file's
/// own. The set's load fails whole on a file that cannot be
/// read, and the founding gate states the standing plainly
/// rather than read the other set's companies — a game in
/// progress never mixes sets.
const String kInventedCenturyDescriptionsAsset =
    'assets/descriptions/company-descriptions-trial.json';

/// The descriptions file of one data set: the companies a game
/// standing on the set reads about.
String companyDescriptionsAssetFor(GameDataSet set) {
  switch (set) {
    case GameDataSet.realWorld:
      return kCompanyDescriptionsAsset;
    case GameDataSet.inventedCentury:
      return kInventedCenturyDescriptionsAsset;
  }
}

/// One company's description record, as the descriptions file
/// carries it: the Decision 60 text, written for a teen reader,
/// accurate as of its stated date, with its citations.
class CompanyDescription {
  const CompanyDescription({
    required this.id,
    required this.name,
    required this.asOf,
    required this.text,
    required this.citations,
  });

  /// The pack id of the company described.
  final String id;

  /// The company's name as the file carries it.
  final String name;

  /// The date the description is accurate as of.
  final GameDate asOf;

  /// The description itself, plain prose with no header.
  final String text;

  /// The record's citations, each in the standard format
  /// (source name, comma, date).
  final List<String> citations;
}

/// The whole descriptions file, by company id.
class CompanyDescriptions {
  const CompanyDescriptions(this._byID);

  final Map<String, CompanyDescription> _byID;

  /// The description record for [id], or null where the file
  /// carries none — the screen then shows no description, and
  /// never a fabricated line.
  CompanyDescription? forCompany(String id) {
    return _byID[id];
  }

  /// Every record the file carries, in the file's own order.
  /// The encyclopedia's Credits page reads the whole file's
  /// citations from here, so the page is composed of the file
  /// itself and never of a list kept beside it.
  Iterable<CompanyDescription> get records => _byID.values;
}

/// Parses the bundled company descriptions file. The parser is
/// strict in the news deck parser's manner: a bundled asset
/// that does not parse is a build fault, and the founding gate
/// says so plainly rather than opening a firm on a broken file.
/// Fields the screen does not read (the file's word counts, its
/// own bookkeeping) are passed over, never trusted.
CompanyDescriptions parseCompanyDescriptions(String source) {
  final Object? decoded = jsonDecode(source);
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('Company descriptions: the file is not a map.');
  }
  final Object? list = decoded['descriptions'];
  if (list is! List<Object?>) {
    throw const FormatException(
      'Company descriptions: the descriptions list is missing.',
    );
  }
  final Map<String, CompanyDescription> byID = <String, CompanyDescription>{};
  for (final Object? entry in list) {
    if (entry is! Map<String, Object?>) {
      throw const FormatException(
        'Company descriptions: a record is not a map.',
      );
    }
    final Object? id = entry['id'];
    final Object? name = entry['name'];
    final Object? asOfText = entry['asOf'];
    final Object? text = entry['description'];
    final Object? citations = entry['citations'];
    if (id is! String ||
        name is! String ||
        asOfText is! String ||
        text is! String ||
        citations is! List<Object?>) {
      throw const FormatException(
        'Company descriptions: a record is missing a field.',
      );
    }
    final List<String> parsedCitations = <String>[];
    for (final Object? citation in citations) {
      if (citation is! String) {
        throw const FormatException(
          'Company descriptions: a citation is not text.',
        );
      }
      parsedCitations.add(citation);
    }
    final List<String> dateParts = asOfText.split('-');
    if (dateParts.length != 3) {
      throw const FormatException(
        'Company descriptions: a record date is not a calendar date.',
      );
    }
    final int? year = int.tryParse(dateParts[0]);
    final int? month = int.tryParse(dateParts[1]);
    final int? day = int.tryParse(dateParts[2]);
    if (year == null || month == null || day == null) {
      throw const FormatException(
        'Company descriptions: a record date is not a calendar date.',
      );
    }
    final GameDate asOf = GameDate(year: year, month: month, day: day);
    byID[id] = CompanyDescription(
      id: id,
      name: name,
      asOf: asOf,
      text: text,
      citations: parsedCitations,
    );
  }
  return CompanyDescriptions(byID);
}

final Map<GameDataSet, CompanyDescriptions> _companyDescriptionsBySet =
    <GameDataSet, CompanyDescriptions>{};
final Map<GameDataSet, Future<CompanyDescriptions>>
_companyDescriptionsLoads = <GameDataSet, Future<CompanyDescriptions>>{};

/// The one load of the standing data set's bundled descriptions
/// file, shared by the founding gate and every company page, in
/// the news deck loader's manner: the parsed file is kept per
/// set for the length of the run (Decision 136), so the
/// companies a game reads about are always its own century's
/// companies. The standing set is the run's (lib/data_set.dart):
/// the founding sets it as the player chooses, and the restore
/// sets it from the saved firm's record before anything loads.
/// A failed load is not kept — the next founding tries again,
/// and the gate's dialog has already said the firm cannot open.
Future<CompanyDescriptions> loadCompanyDescriptions() {
  final GameDataSet set = standingDataSet;
  final CompanyDescriptions? ready = _companyDescriptionsBySet[set];
  if (ready != null) {
    return Future<CompanyDescriptions>.value(ready);
  }
  final Future<CompanyDescriptions>? inFlight = _companyDescriptionsLoads[set];
  if (inFlight != null) {
    return inFlight;
  }
  final Future<CompanyDescriptions> load = () async {
    final String text = await rootBundle.loadString(
      companyDescriptionsAssetFor(set),
    );
    final CompanyDescriptions parsed = parseCompanyDescriptions(text);
    _companyDescriptionsBySet[set] = parsed;
    return parsed;
  }();
  _companyDescriptionsLoads[set] = load;
  unawaited(
    load.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        if (identical(_companyDescriptionsLoads[set], load)) {
          _companyDescriptionsLoads.remove(set);
        }
      },
    ),
  );
  return load;
}

/// The starter companies the era record prices on the New York
/// Curb Exchange rather than the Stock Exchange — the three the
/// price-source ruling (DATA-PRICE-SOURCE-RULING-2026-12-07-v1)
/// and the Curb intakes establish: their weekly closes come from
/// the New York Times Curb table, and no Chronicle range check
/// exists for them. Every other company in the pack takes the
/// Annalist route with the Chronicle cross-check.
const Set<String> kCurbCompanyIDs = <String>{
  'standard-oil-new-york',
  'standard-oil-indiana',
  'gulf-oil',
};

/// "January 15, 1926" for an engine date, from the shared month
/// names, in the manner of the other screens' own copies.
String _fullDate(GameDate date) {
  return '${kMonthNames[date.month - 1]} ${date.day}, ${date.year}';
}

/// The change of a close against the close before it, in the
/// trading floor's own forms: the signed era fraction with its
/// arrow for the eye, and the direction in words for the ear —
/// direction is never carried by the arrow or the color alone.
String _changeText(PricePoint current, PricePoint previous) {
  final int diff =
      current.closeEighths.eighths - previous.closeEighths.eighths;
  if (diff == 0) {
    return '0';
  }
  if (diff > 0) {
    return '▲ +${PriceEighths(diff).fractionString}';
  }
  return '▼ -${PriceEighths(-diff).fractionString}';
}

String _changeWords(PricePoint? previous, PricePoint current) {
  if (previous == null) {
    return 'no earlier price recorded';
  }
  final int diff =
      current.closeEighths.eighths - previous.closeEighths.eighths;
  if (diff == 0) {
    return 'unchanged';
  }
  if (diff > 0) {
    return 'up ${PriceEighths(diff).fractionString}';
  }
  return 'down ${PriceEighths(-diff).fractionString}';
}

Color _changeColor(PricePoint current, PricePoint previous) {
  // As on the board (Decision 106): a fall prints in the deep
  // rust, and the unchanged figure's muted ink stands at the
  // passing shade.
  final int diff =
      current.closeEighths.eighths - previous.closeEighths.eighths;
  if (diff > 0) {
    return kEraGreen;
  }
  if (diff < 0) {
    return kEraDeepRust;
  }
  return kInkBrown.withValues(alpha: 0.75);
}

/// A citation for a span of the price record, in the Decision
/// 63 format: the source name, then the year or the run of years
/// the visible points cover — the precision the record itself
/// supports, no finer.
String _priceCitation(String source, List<PricePoint> visiblePoints) {
  if (visiblePoints.isEmpty) {
    return source;
  }
  final int first = visiblePoints.first.date.year;
  final int last = visiblePoints.last.date.year;
  if (first == last) {
    return '$source, $first';
  }
  return '$source, $first–$last';
}

/// One company's page. Reached from the order ticket's Company
/// Detail plaque, from a holdings row's company name in Your
/// Portfolio, and from the company's name plaque in the morning
/// paper; the back route returns to whichever surface the
/// player came from, by the ordinary push and pop of the doors.
class CompanyDetailPage extends StatelessWidget {
  const CompanyDetailPage({
    super.key,
    required this.session,
    required this.companyID,
  });

  final FirmSession session;
  final String companyID;

  @override
  Widget build(BuildContext context) {
    final GameEngine engine = session.engine;
    final MarketDataPack pack = engine.pack;
    final GameDate today = engine.clock.currentDate;
    final Company? company = pack.company(companyID);
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          company?.name ?? 'Company',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: company == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'That company is not in the records of this pack.',
                  style: TextStyle(fontSize: 16, color: kInkBrown),
                ),
              ),
            )
          : _body(context, engine, pack, company, today),
    );
  }

  Widget _body(
    BuildContext context,
    GameEngine engine,
    MarketDataPack pack,
    Company company,
    GameDate today,
  ) {
    final PriceSeries? series = pack.seriesFor(companyID);
    final List<PricePoint> points = <PricePoint>[
      if (series != null) ...series.points,
    ]..sort((PricePoint a, PricePoint b) => a.date.compareTo(b.date));
    // The page stops at the day the floor stands on — and on
    // a late-tape day (the technology pass, State 3) it stops
    // at the printed tape: no price stands on this page that
    // the tape has not reached, any more than on the floor.
    final GameDate priceDate =
        tapeAsOf(engine: engine, house: session.house) ?? today;
    final List<PricePoint> visible = <PricePoint>[
      for (final PricePoint point in points)
        if (point.date <= priceDate) point,
    ];
    final PricePoint? current = visible.isEmpty ? null : visible.last;
    final PricePoint? previous = visible.length < 2
        ? null
        : visible[visible.length - 2];
    final List<CorporateAction> dividends = <CorporateAction>[
      for (final CorporateAction action
          in pack.corporateActionLogFor(companyID)?.actions ??
              const <CorporateAction>[])
        if (action.kind == CorporateActionKind.cashDividend &&
            action.date <= today &&
            action.cashPerShareEighthsOfCent != null)
          action,
    ]..sort((CorporateAction a, CorporateAction b) {
      return a.date.compareTo(b.date);
    });
    final bool curb = kCurbCompanyIDs.contains(companyID);
    final String dividendValue = _dividendValue(dividends, visible, today);

    return ListView(
      padding: const EdgeInsets.fromLTRB(28, 22, 28, 34),
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            company.name,
            style: brandSerif(
              fontSize: 30,
              color: kBrandNavy,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
        ),
        if (company.eraAbbreviation != null) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            'Traded as ${company.eraAbbreviation}',
            style: TextStyle(
              fontSize: 13.5,
              color: kInkBrown.withValues(alpha: 0.6),
              letterSpacing: 1.2,
            ),
          ),
        ],
        const SizedBox(height: 14),
        // The first layer of the two-layer rule (Decision
        // 107), stood here by the 0.16.x audit (Decision 251):
        // the page carried the second layer entire — its
        // dotted links — and no sentence of its own.
        const InMomentHelpLine(
          'This page states the company as the record carries '
          'it. A word in dotted type is an encyclopedia link: '
          'its card gives the gist in place, and its article '
          'gives the whole lesson.',
        ),
        const SizedBox(height: 12),
        _priceBlock(current, previous),
        if (session.house != null) ...<Widget>[
          const SizedBox(height: 14),
          _WatchPlaque(session: session, companyID: companyID),
        ],
        // The listed calls on this name (Decision 128): the
        // section stands only where the desk stands — from
        // April 26, 1973, on a name the record lists, where
        // the universe carries the name on this morning —
        // and it states the era series form with the desk's
        // modeled premiums, labeled as modeled.
        if (optionsCarriedOn(company, today) && current != null) ...<Widget>[
          const SizedBox(height: 18),
          _sectionHeader('Listed Calls'),
          const SizedBox(height: 8),
          _optionsBlock(pack, company, today, current),
        ],
        // Listed puts (Era 5, Decision 135): the record
        // stages the put list from a pilot whose names no
        // source read carries, so on a name carrying calls
        // the page states the put standing from June 3,
        // 1977 and names no company — the same standing the
        // desk states.
        if (optionsCarriedOn(company, today) &&
            current != null &&
            optionsPutsStanding(today)) ...<Widget>[
          const SizedBox(height: 18),
          _sectionHeader('Listed Puts'),
          const SizedBox(height: 8),
          Text(
            'Listed puts stand in the record from June 3, '
            '1977, on a pilot of twenty-five corporations, '
            'five allotted to each of five exchanges, drawn '
            'from the names already carrying calls. No '
            'source the desk can read names any of the '
            'twenty-five, so this page names no company '
            'for the put side, on this name or any other, '
            'until a source names the pilot names.',
            style: TextStyle(
              fontSize: 14.5,
              color: kInkBrown.withValues(alpha: 0.85),
              height: 1.5,
            ),
          ),
        ],
        const SizedBox(height: 18),
        Container(height: 1.5, color: const Color(0xFFD8CBA6)),
        const SizedBox(height: 18),
        _descriptionBlock(),
        _factRow(
          label: EncyclopediaLink(term: 'Industry', date: today),
          value: company.industry,
          statement: 'Industry: ${company.industry}',
        ),
        _factRow(
          label: EncyclopediaLink(term: 'Dividend', date: today),
          value: dividendValue,
          statement: 'Dividend: $dividendValue',
        ),
        const SizedBox(height: 24),
        _sectionHeader('Price History'),
        const SizedBox(height: 4),
        Text(
          curb
              ? 'Weekly closes — New York Times, Curb Table'
              : 'Weekly closes — The Annalist',
          style: TextStyle(
            fontSize: 13.5,
            color: kInkBrown.withValues(alpha: 0.6),
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 8),
        _historyBlock(visible),
        const SizedBox(height: 24),
        _sectionHeader('Company News'),
        const SizedBox(height: 8),
        _newsBlock(today),
        const SizedBox(height: 24),
        _sectionHeader('Sources'),
        const SizedBox(height: 8),
        _sourcesBlock(company, visible, curb),
      ],
    );
  }

  /// The price at the head of the page: the visible point's
  /// close, its change against the point before it in glyph and
  /// words, and the dates both points stand on — the period of
  /// the comparison named on the page, per Decision 54.
  Widget _priceBlock(PricePoint? current, PricePoint? previous) {
    if (current == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'No Price Recorded',
            style: brandSerif(
              fontSize: 24,
              color: kBrandNavy,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'No price stands recorded for this company yet.',
            style: TextStyle(
              fontSize: 14.5,
              color: kInkBrown.withValues(alpha: 0.7),
            ),
          ),
        ],
      );
    }
    return Semantics(
      label:
          'Price ${current.closeEighths.displayString}, '
          '${_changeWords(previous, current)}, close of '
          '${_fullDate(current.date)}.',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text(
                  current.closeEighths.displayString,
                  style: brandSerif(
                    fontSize: 34,
                    color: kBrandNavy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (previous != null) ...<Widget>[
                  const SizedBox(width: 14),
                  Text(
                    _changeText(current, previous),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _changeColor(current, previous),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Text(
              previous == null
                  ? 'Close of ${_fullDate(current.date)} · No earlier close '
                        'recorded'
                  : 'Close of ${_fullDate(current.date)} · Previous close '
                        '${_fullDate(previous.date)}',
              style: TextStyle(
                fontSize: 13.5,
                color: kInkBrown.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The description of Decision 60, standing with no header of
  /// its own (Decision 61), read from the bundled descriptions
  /// file. A company the file carries no record for shows
  /// nothing here — never a fabricated line.
  Widget _descriptionBlock() {
    return FutureBuilder<CompanyDescriptions>(
      future: loadCompanyDescriptions(),
      builder:
          (BuildContext context, AsyncSnapshot<CompanyDescriptions> snapshot) {
            final CompanyDescription? record = snapshot.data?.forCompany(
              companyID,
            );
            if (record == null) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Text(
                record.text,
                style: TextStyle(fontSize: 16.5, color: kInkBrown, height: 1.55),
              ),
            );
          },
    );
  }

  /// One structured fact, in the one-line form of Decisions 53
  /// and 58: the label (an encyclopedia link where the term
  /// passes the teaching test) and the value on one line. The
  /// whole statement stands as the row's semantics, so the
  /// screen reader speaks the fact whole; the label link keeps
  /// its own semantics and its own activation.
  Widget _factRow({
    required Widget label,
    required String value,
    required String statement,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFD8CBA6))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(width: 190, child: label),
          Expanded(
            child: Semantics(
              label: statement,
              child: ExcludeSemantics(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 15.5,
                    color: kInkBrown,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The dividend fact, from the corporate-action log alone.
  /// With a payment in the record on or before today: its
  /// amount per share in the standing form, its date named, and
  /// — where an earlier payment stands — the direction against
  /// it in words with its date named (Decision 54). With none:
  /// the Decision 62 form, never bare — the year the statement
  /// covers, and what the record holds since its first visible
  /// page. The dates are the record's own action dates, named
  /// without claiming more than the record claims.
  String _dividendValue(
    List<CorporateAction> dividends,
    List<PricePoint> visible,
    GameDate today,
  ) {
    if (dividends.isEmpty) {
      if (visible.isEmpty) {
        return 'None Paid in ${today.year} — None Stands Recorded Yet';
      }
      return 'None Paid in ${today.year} — None in the Record Since '
          '${formatMonthYear(visible.first.date)}';
    }
    final CorporateAction latest = dividends.last;
    final String amount = formatDividendPerShare(
      latest.cashPerShareEighthsOfCent!,
    );
    final StringBuffer line = StringBuffer(
      '$amount per share, ${_fullDate(latest.date)}',
    );
    if (dividends.length > 1) {
      final CorporateAction prior = dividends[dividends.length - 2];
      final int now = latest.cashPerShareEighthsOfCent!;
      final int before = prior.cashPerShareEighthsOfCent!;
      final String priorAmount = formatDividendPerShare(before);
      if (now > before) {
        line.write(', up from $priorAmount on ${_fullDate(prior.date)}');
      } else if (now < before) {
        line.write(', down from $priorAmount on ${_fullDate(prior.date)}');
      } else {
        line.write(', unchanged from ${_fullDate(prior.date)}');
      }
    }
    return line.toString();
  }

  /// The listed calls standing on this company on this
  /// morning (Decision 128): the in-the-moment help in a
  /// sentence or two, then the standing series of the
  /// January cycle — each expiry with its last trading day
  /// and its bracketing strikes, each strike with the
  /// desk's modeled premium for one contract. The premium
  /// is modeled (no premium series stands in any source)
  /// and the block says so; the dealing itself stands at
  /// the Options Desk on the Trading Floor.
  Widget _optionsBlock(
    MarketDataPack pack,
    Company company,
    GameDate today,
    PricePoint current,
  ) {
    final double spotDollars = current.closeEighths.eighths / 8.0;
    final double volatility = optionsVolatilityFor(
      pack.seriesFor(companyID),
      today,
    );
    final List<GameDate> expiries = optionsExpiriesOn(
      today,
      companyKey: company.id,
    );
    final List<int> ladder = optionsStrikeLadderCents(
      spotDollars: spotDollars,
      on: today,
    );
    final bool exceptionStands =
        today.compareTo(kOptionsExerciseByExceptionFrom) >= 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Since April 26, 1973 the Chicago Board Options '
          'Exchange lists call contracts on this stock: one '
          'contract calls for 100 shares at the strike '
          'price, the premium is paid in full at the '
          'purchase, and '
          '${exceptionStands ? 'since 1977 a contract in the money by more than the exception\u2019s threshold at its expiry stands exercised by exception unless the contrary instruction stands on it; a contract at or below the threshold, or out of the money, lapses unexercised' : 'a contract that stands unexercised at its expiry lapses — no one exercises it for the firm'}'
          '. The premiums below are the desk\u2019s '
          'modeled premiums for one contract, priced at '
          'this morning\u2019s step; the dealing stands at '
          'the Options Desk on the Trading Floor.',
          style: TextStyle(
            fontSize: 14.5,
            color: kInkBrown.withValues(alpha: 0.85),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        for (final GameDate expiry in expiries) ...<Widget>[
          Text(
            'Expiring ${kMonthNames[expiry.month - 1]} '
            '${expiry.year} — last trading day '
            '${_fullDate(optionsLastTradingDay(expiry.year, expiry.month))}',
            style: brandSerif(
              fontSize: 15,
              color: kBrandNavy,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          for (final int strike in ladder)
            Text(
              'Strike ${formatCents(strike)} — premium '
              '${formatCents(optionsCallPremiumCentsPerContract(spotDollars: spotDollars, strikeCents: strike, on: today, expiryMonth: expiry, volatility: volatility))} '
              'a contract',
              style: TextStyle(fontSize: 14.5, color: kInkBrown),
            ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _sectionHeader(String text) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: brandSerif(
          fontSize: 22,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// The price history: every point of the pack series on or
  /// before the in-game date, oldest first, each with its change
  /// against the point before it, and the month range under the
  /// points that carry one. Nothing past the date stands here —
  /// no look-ahead, anywhere (Decision 33).
  Widget _historyBlock(List<PricePoint> visible) {
    if (visible.isEmpty) {
      return Text(
        'No price stands recorded for this company yet.',
        style: TextStyle(fontSize: 15, color: kInkBrown.withValues(alpha: 0.7)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Date',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kInkBrown.withValues(alpha: 0.6),
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              SizedBox(
                width: 110,
                child: Text(
                  'Close',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kInkBrown.withValues(alpha: 0.6),
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              SizedBox(
                width: 170,
                child: Text(
                  'Change',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kInkBrown.withValues(alpha: 0.6),
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
        ),
        for (int i = 0; i < visible.length; i++)
          _historyRow(
            visible[i],
            i == 0 ? null : visible[i - 1],
          ),
      ],
    );
  }

  Widget _historyRow(PricePoint point, PricePoint? previous) {
    return Semantics(
      label:
          '${_fullDate(point.date)}: close '
          '${point.closeEighths.displayString}, '
          '${_changeWords(previous, point)}.',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFD8CBA6))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _fullDate(point.date),
                      style: TextStyle(fontSize: 15, color: kInkBrown),
                    ),
                  ),
                  SizedBox(
                    width: 110,
                    child: Text(
                      point.closeEighths.displayString,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: kInkBrown,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 170,
                    child: Text(
                      previous == null ? '—' : _changeText(point, previous),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 15,
                        color: previous == null
                            ? kInkBrown.withValues(alpha: 0.75)
                            : _changeColor(point, previous),
                      ),
                    ),
                  ),
                ],
              ),
              if (point.monthLowEighths != null &&
                  point.monthHighEighths != null)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    'Range of ${formatMonthYear(point.date)} — Low '
                    '${point.monthLowEighths!.displayString} · High '
                    '${point.monthHighEighths!.displayString}',
                    style: TextStyle(
                      fontSize: 13,
                      color: kInkBrown.withValues(alpha: 0.6),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The company's connected news (Decision 33): the bundled
  /// deck's items naming this company, dated on or before the
  /// in-game date, in the paper's own dress, each with its
  /// citations. Where no story has touched the company yet, the
  /// section says so plainly.
  Widget _newsBlock(GameDate today) {
    return FutureBuilder<NewsDeck>(
      future: loadNewsDeck(),
      builder: (BuildContext context, AsyncSnapshot<NewsDeck> snapshot) {
        final NewsDeck? deck = snapshot.data;
        if (deck == null) {
          return const SizedBox.shrink();
        }
        final List<NewsItem> items = <NewsItem>[
          for (final NewsItem item in deck.items)
            if (item.companyIDs.contains(companyID) && item.date <= today)
              item,
        ];
        if (items.isEmpty) {
          return Text(
            'No story in the paper has touched this company yet.',
            style: TextStyle(
              fontSize: 15,
              color: kInkBrown.withValues(alpha: 0.7),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final NewsItem item in items) _newsItem(item),
          ],
        );
      },
    );
  }

  Widget _newsItem(NewsItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEE),
        border: Border.all(color: const Color(0xFFD8CBA6)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '${_fullDate(item.date)} — ${item.kindLabel}',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: kInkBrown.withValues(alpha: 0.75),
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            item.headline,
            style: brandSerif(
              fontSize: 19,
              color: kBrandNavy,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.body,
            style: TextStyle(fontSize: 15, color: kInkBrown, height: 1.5),
          ),
          if (item.citations.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            _citationRow(item.citations),
          ],
        ],
      ),
    );
  }

  /// Citations on one wrapping line, joined by the standing
  /// separator, each in the Decision 63 format through
  /// [CitationLink].
  Widget _citationRow(List<String> citations) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        for (int i = 0; i < citations.length; i++) ...<Widget>[
          if (i > 0)
            Text(
              ' · ',
              style: TextStyle(
                fontSize: 13.5,
                color: kInkBrown.withValues(alpha: 0.6),
              ),
            ),
          CitationLink(citation: citations[i]),
        ],
      ],
    );
  }

  /// The Sources section: the description's own citations, the
  /// price record's citations by its route, and one plain
  /// provenance line stating how the closes were checked — the
  /// standing disclosure of the dataset discipline, in place of
  /// a marker on every point.
  Widget _sourcesBlock(Company company, List<PricePoint> visible, bool curb) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FutureBuilder<CompanyDescriptions>(
          future: loadCompanyDescriptions(),
          builder:
              (
                BuildContext context,
                AsyncSnapshot<CompanyDescriptions> snapshot,
              ) {
                final CompanyDescription? record = snapshot.data?.forCompany(
                  companyID,
                );
                if (record == null || record.citations.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _citationRow(record.citations),
                );
              },
        ),
        if (curb)
          _citationRow(<String>[_priceCitation('New York Times', visible)])
        else
          _citationRow(<String>[
            _priceCitation('The Annalist', visible),
            _priceCitation('Commercial and Financial Chronicle', visible),
          ]),
        const SizedBox(height: 10),
        Text(
          curb
              ? 'Every close on this page was read from the era tables '
                    'and checked against the range printed in the same '
                    'table; a close the records disagree on stands as '
                    'printed, with the disagreement kept in the research '
                    'files.'
              : 'Every close on this page was read from the era tables '
                    'and checked against the range printed for its own '
                    'day; a close the records disagree on stands as '
                    'printed, with the disagreement kept in the research '
                    'files.',
          style: TextStyle(
            fontSize: 13,
            color: kInkBrown.withValues(alpha: 0.6),
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

/// The board's watch control (the board law, ruled Dec 12,
/// 2026): a name the firm watches chalks on the office's
/// quotations board after the holdings, to the board's
/// measure. The marking stands in the house state and is
/// written with the page's act, in the session's chain; the
/// plaque states the standing both ways, so the control is
/// read, not guessed.
class _WatchPlaque extends StatefulWidget {
  const _WatchPlaque({required this.session, required this.companyID});

  final FirmSession session;
  final String companyID;

  @override
  State<_WatchPlaque> createState() => _WatchPlaqueState();
}

class _WatchPlaqueState extends State<_WatchPlaque> {
  bool get _watching =>
      widget.session.house?.watchedCompanyIDs.contains(widget.companyID) ??
      false;

  void _toggle() {
    final HouseState? house = widget.session.house;
    if (house == null) {
      return;
    }
    setState(() {
      if (_watching) {
        house.watchedCompanyIDs.remove(widget.companyID);
      } else {
        house.watchedCompanyIDs.add(widget.companyID);
      }
    });
    unawaited(widget.session.saveNow());
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: DeskPlaque(
        label: _watching ? 'On the Board — Stop Watching' : 'Watch This Name',
        semanticsLabel: _watching
            ? 'Stop watching this name; it leaves the quotations board'
            : 'Watch this name; it chalks on the quotations board '
                'after the holdings',
        onPressed: _toggle,
      ),
    );
  }
}
