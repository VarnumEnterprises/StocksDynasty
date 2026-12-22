/// The market data pack model: companies, delisting records, price
/// points and series, market events, and the pack itself.
///
/// Port of `Company.swift`; the Swift source is the specification.
/// Field names and optional-field behavior in JSON match Swift's
/// Codable synthesis exactly: a null optional field is absent from
/// the encoded object, never present with a null value.
library;

import 'corporate_actions.dart';
import 'encyclopedia_entry.dart';
import 'game_date.dart';
import 'json_codec.dart';
import 'offering.dart';
import 'price_eighths.dart';
import 'price_unit.dart';
import 'sorting.dart';

/// How sure the project is about a data field.
///
/// The honesty rule of the project: the game never presents a value it
/// does not have. Placeholder and unverified values are labeled as such
/// in the data itself, never silently treated as fact.
enum VerificationStatus {
  placeholder('placeholder'),
  unverified('unverified'),
  verified('verified'),

  /// The value was taken from a pinned published benchmark file (the
  /// Ken French library or the Shiller file) to fill a gap where no
  /// era source has been found. Post-walk ruling, Dec 6, 2026
  /// (DATA-DECISIONS-2026-12-06-v11.md): benchmark data may enter a
  /// pack where era sources are missing, under this status and never
  /// under verified — verified stays reserved for two-pass era-source
  /// transcription. A benchmark-derived price point carries a
  /// BenchmarkCitation, and the status is used for price points only.
  /// French and Shiller carry market-level series, not individual
  /// company prices, so in practice this status appears on the pack
  /// series that carry market-level data.
  benchmarkDerived('benchmark-derived'),

  /// The value was cross-checked in download form under the
  /// two-routes standard (Century Ruling 4;
  /// DATA-DECISIONS-2026-12-08-v20.md): two genuinely independent
  /// free routes agree within one eighth of a dollar, the
  /// company's corporate actions are corroborated in SEC EDGAR or
  /// the era manuals, and both source files are hash-pinned to
  /// dated vintages. A disagreement demotes the value to
  /// unverified. The status is the project's founding two-readings
  /// standard in download form; it never stands in for verified,
  /// which stays reserved for two-pass era-source transcription.
  /// A cross-verified price point carries a CrossVerifiedCitation,
  /// and the status is used for price points only.
  crossVerified('cross-verified');

  final String rawValue;
  const VerificationStatus(this.rawValue);

  static VerificationStatus fromJson(Object? json) {
    final raw = asString(json, 'VerificationStatus');
    for (final value in VerificationStatus.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown VerificationStatus: $raw');
  }

  String toJson() => rawValue;
}

/// The citation a benchmark-derived value carries.
///
/// A benchmark-derived value is not a transcription, so it carries no
/// page citation. What it carries instead is the pin: which benchmark,
/// which manifest entry, which pinned file, and the SHA-256 hash
/// recorded for that file in the verification harness manifest, plus
/// the series inside the file and the period the value belongs to.
/// The harness checks the hash against its manifest; a value whose
/// hash does not match the pin is an error, not a value.
class BenchmarkCitation {
  /// The benchmark's name, for example "Ken French Data Library —
  /// Fama/French Research Data Factors, monthly" or "Robert Shiller —
  /// U.S. Stock Markets 1871–Present (ie_data.xls)".
  final String benchmarkName;

  /// The identifier of the entry in the harness Benchmarks manifest,
  /// for example "french-factors-monthly" or "shiller-composite".
  final String manifestEntryID;

  /// The pinned file, as named in the manifest, relative to the
  /// Benchmarks folder, for example
  /// "french/F-F_Research_Data_Factors.csv".
  final String pinnedFile;

  /// The SHA-256 hash of the pinned file, exactly as recorded in the
  /// harness manifest.
  final String sha256;

  /// The series inside the file the value comes from, for example
  /// "Mkt-RF + RF (monthly market return)" or "S&P Composite price".
  final String series;

  /// The period the value belongs to, for example "1929-10".
  final String period;

  const BenchmarkCitation({
    required this.benchmarkName,
    required this.manifestEntryID,
    required this.pinnedFile,
    required this.sha256,
    required this.series,
    required this.period,
  });

  factory BenchmarkCitation.fromJson(Object? json) {
    final map = asObject(json, 'BenchmarkCitation');
    return BenchmarkCitation(
      benchmarkName: asString(map['benchmarkName'], 'benchmarkName'),
      manifestEntryID: asString(map['manifestEntryID'], 'manifestEntryID'),
      pinnedFile: asString(map['pinnedFile'], 'pinnedFile'),
      sha256: asString(map['sha256'], 'sha256'),
      series: asString(map['series'], 'series'),
      period: asString(map['period'], 'period'),
    );
  }

  Map<String, Object?> toJson() => {
        'benchmarkName': benchmarkName,
        'manifestEntryID': manifestEntryID,
        'pinnedFile': pinnedFile,
        'series': series,
        'sha256': sha256,
        'period': period,
      };

  @override
  bool operator ==(Object other) =>
      other is BenchmarkCitation &&
      other.benchmarkName == benchmarkName &&
      other.manifestEntryID == manifestEntryID &&
      other.pinnedFile == pinnedFile &&
      other.sha256 == sha256 &&
      other.series == series &&
      other.period == period;

  @override
  int get hashCode => Object.hash(
      benchmarkName, manifestEntryID, pinnedFile, sha256, series, period);
}

/// One route of a cross-verified value: the download the value came
/// from, pinned the way a benchmark pin is pinned.
class CrossVerifiedRoute {
  /// The route's name, for example the source the download came
  /// from.
  final String routeName;

  /// The identifier of the route file's entry in the harness
  /// manifest.
  final String manifestEntryID;

  /// The pinned file, as named in the manifest.
  final String pinnedFile;

  /// The SHA-256 hash of the pinned file, exactly as recorded in
  /// the harness manifest.
  final String sha256;

  /// The date of the pinned vintage (the manifest entry's download
  /// date), in ISO form, for example "2026-12-08".
  final String vintageDate;

  /// The series inside the file the value comes from, for example
  /// the file's per-company price column.
  final String series;

  const CrossVerifiedRoute({
    required this.routeName,
    required this.manifestEntryID,
    required this.pinnedFile,
    required this.sha256,
    required this.vintageDate,
    required this.series,
  });

  factory CrossVerifiedRoute.fromJson(Object? json) {
    final map = asObject(json, 'CrossVerifiedRoute');
    return CrossVerifiedRoute(
      routeName: asString(map['routeName'], 'routeName'),
      manifestEntryID: asString(map['manifestEntryID'], 'manifestEntryID'),
      pinnedFile: asString(map['pinnedFile'], 'pinnedFile'),
      sha256: asString(map['sha256'], 'sha256'),
      vintageDate: asString(map['vintageDate'], 'vintageDate'),
      series: asString(map['series'], 'series'),
    );
  }

  Map<String, Object?> toJson() => {
        'routeName': routeName,
        'manifestEntryID': manifestEntryID,
        'pinnedFile': pinnedFile,
        'sha256': sha256,
        'vintageDate': vintageDate,
        'series': series,
      };

  @override
  bool operator ==(Object other) =>
      other is CrossVerifiedRoute &&
      other.routeName == routeName &&
      other.manifestEntryID == manifestEntryID &&
      other.pinnedFile == pinnedFile &&
      other.sha256 == sha256 &&
      other.vintageDate == vintageDate &&
      other.series == series;

  @override
  int get hashCode => Object.hash(
      routeName, manifestEntryID, pinnedFile, sha256, vintageDate, series);
}

/// The citation a cross-verified value carries: the two routes that
/// agreed on it and the figure they agreed within.
class CrossVerifiedCitation {
  /// The primary route. Its close is the pack value.
  final CrossVerifiedRoute routeA;

  /// The witness route.
  final CrossVerifiedRoute routeB;

  /// The absolute difference between the two routes' closes for
  /// this point, in eighths of a dollar. At most 1 under the
  /// tolerance.
  final int agreementEighths;

  /// The period the value belongs to, for example "2015-06".
  final String period;

  const CrossVerifiedCitation({
    required this.routeA,
    required this.routeB,
    required this.agreementEighths,
    required this.period,
  });

  factory CrossVerifiedCitation.fromJson(Object? json) {
    final map = asObject(json, 'CrossVerifiedCitation');
    return CrossVerifiedCitation(
      routeA: CrossVerifiedRoute.fromJson(map['routeA']),
      routeB: CrossVerifiedRoute.fromJson(map['routeB']),
      agreementEighths: asInt(map['agreementEighths'], 'agreementEighths'),
      period: asString(map['period'], 'period'),
    );
  }

  Map<String, Object?> toJson() => {
        'routeA': routeA.toJson(),
        'routeB': routeB.toJson(),
        'agreementEighths': agreementEighths,
        'period': period,
      };

  @override
  bool operator ==(Object other) =>
      other is CrossVerifiedCitation &&
      other.routeA == routeA &&
      other.routeB == routeB &&
      other.agreementEighths == agreementEighths &&
      other.period == period;

  @override
  int get hashCode => Object.hash(routeA, routeB, agreementEighths, period);
}

/// Why a company left the market.
enum DelistingCause {
  /// The company was bought or merged into another company. Holdings
  /// resolve at the deal terms recorded in the delisting value.
  mergerOrAcquisition('mergerOrAcquisition'),

  /// The company failed. Holdings resolve at the recorded delisting
  /// value, which is often at or near zero.
  bankruptcy('bankruptcy'),

  /// The company wound up and distributed remaining value to holders.
  liquidation('liquidation'),

  /// The company moved to another exchange. This is not a true exit:
  /// trading continues and holdings stay open.
  exchangeMove('exchangeMove'),

  /// Any other recorded cause.
  other('other');

  final String rawValue;
  const DelistingCause(this.rawValue);

  static DelistingCause fromJson(Object? json) {
    final raw = asString(json, 'DelistingCause');
    for (final value in DelistingCause.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown DelistingCause: $raw');
  }

  String toJson() => rawValue;
}

/// The recorded end of trading for one company.
///
/// Every company record carries a delisting date, a cause, and a value,
/// because holdings must resolve the way real holdings did.
class DelistingRecord {
  /// The first date on which the company no longer trades.
  final GameDate date;
  final DelistingCause cause;

  /// Cash paid per share at resolution, in cents. For a takeover this
  /// is the deal value per share. For a bankruptcy this is the real
  /// delisting value per share, often zero.
  final int valuePerShareCents;
  final VerificationStatus verification;
  final String note;

  const DelistingRecord({
    required this.date,
    required this.cause,
    required this.valuePerShareCents,
    required this.verification,
    required this.note,
  });

  factory DelistingRecord.fromJson(Object? json) {
    final map = asObject(json, 'DelistingRecord');
    return DelistingRecord(
      date: GameDate.fromJson(map['date']),
      cause: DelistingCause.fromJson(map['cause']),
      valuePerShareCents:
          asInt(map['valuePerShareCents'], 'valuePerShareCents'),
      verification: VerificationStatus.fromJson(map['verification']),
      note: asString(map['note'], 'note'),
    );
  }

  Map<String, Object?> toJson() => {
        'cause': cause.toJson(),
        'date': date.toJson(),
        'note': note,
        'valuePerShareCents': valuePerShareCents,
        'verification': verification.toJson(),
      };

  /// True when trading continues after the recorded date.
  bool get tradingContinues => cause == DelistingCause.exchangeMove;

  @override
  bool operator ==(Object other) =>
      other is DelistingRecord &&
      other.date == date &&
      other.cause == cause &&
      other.valuePerShareCents == valuePerShareCents &&
      other.verification == verification &&
      other.note == note;

  @override
  int get hashCode =>
      Object.hash(date, cause, valuePerShareCents, verification, note);
}

/// One company in the game universe.
class Company {
  /// Stable identifier, unique across the whole century. A company
  /// keeps one identifier even if its name or ticker changes.
  final String id;
  final String name;

  /// The abbreviation era tables printed for this company at the era
  /// start, exactly as printed, where researched. Dataset ruling,
  /// Question 8 (Dec 6, 2026): the era abbreviation is the verified
  /// historical field. Era tables did not print modern-style ticker
  /// symbols, so this field is a research item, never a guess
  /// presented as fact.
  final String? eraAbbreviation;
  final VerificationStatus eraAbbreviationVerification;

  /// The modern ticker symbol, carried only as a labeled display aid
  /// for recognition (Question 8). The stock board may show it; the
  /// company detail screen shows the era form, labeled as the era
  /// form. A modern symbol is never presented as an era fact.
  final String? modernSymbol;
  final VerificationStatus modernSymbolVerification;
  final String industry;

  /// The first date on which the company trades in the game.
  final GameDate listingDate;

  /// The recorded end of trading, where one exists in the data.
  final DelistingRecord? delisting;
  final String note;

  const Company({
    required this.id,
    required this.name,
    required this.eraAbbreviation,
    required this.eraAbbreviationVerification,
    required this.modernSymbol,
    required this.modernSymbolVerification,
    required this.industry,
    required this.listingDate,
    required this.delisting,
    required this.note,
  });

  factory Company.fromJson(Object? json) {
    final map = asObject(json, 'Company');
    return Company(
      id: asString(map['id'], 'id'),
      name: asString(map['name'], 'name'),
      eraAbbreviation: asStringOrNull(map['eraAbbreviation'], 'eraAbbreviation'),
      eraAbbreviationVerification:
          VerificationStatus.fromJson(map['eraAbbreviationVerification']),
      modernSymbol: asStringOrNull(map['modernSymbol'], 'modernSymbol'),
      modernSymbolVerification:
          VerificationStatus.fromJson(map['modernSymbolVerification']),
      industry: asString(map['industry'], 'industry'),
      listingDate: GameDate.fromJson(map['listingDate']),
      delisting: map['delisting'] == null
          ? null
          : DelistingRecord.fromJson(map['delisting']),
      note: asString(map['note'], 'note'),
    );
  }

  Map<String, Object?> toJson() => {
        if (delisting != null) 'delisting': delisting!.toJson(),
        if (eraAbbreviation != null) 'eraAbbreviation': eraAbbreviation,
        'eraAbbreviationVerification': eraAbbreviationVerification.toJson(),
        'id': id,
        'industry': industry,
        'listingDate': listingDate.toJson(),
        if (modernSymbol != null) 'modernSymbol': modernSymbol,
        'modernSymbolVerification': modernSymbolVerification.toJson(),
        'name': name,
        'note': note,
      };

  /// True when the company can be traded on the given date. A company
  /// stays fully tradable until the day it is actually delisted.
  bool isTradable({required GameDate on}) {
    if (on < listingDate) return false;
    final record = delisting;
    if (record != null && !record.tradingContinues) {
      return on < record.date;
    }
    return true;
  }

  @override
  bool operator ==(Object other) =>
      other is Company &&
      other.id == id &&
      other.name == name &&
      other.eraAbbreviation == eraAbbreviation &&
      other.eraAbbreviationVerification == eraAbbreviationVerification &&
      other.modernSymbol == modernSymbol &&
      other.modernSymbolVerification == modernSymbolVerification &&
      other.industry == industry &&
      other.listingDate == listingDate &&
      other.delisting == delisting &&
      other.note == note;

  @override
  int get hashCode => Object.hash(
      id,
      name,
      eraAbbreviation,
      eraAbbreviationVerification,
      modernSymbol,
      modernSymbolVerification,
      industry,
      listingDate,
      delisting,
      note);
}

/// One recorded closing price.
///
/// The close is a quoted price and is stored in eighths of a dollar
/// (PriceEighths), never in cents: era prices move in eighths, and one
/// eighth is 12.5 cents, which integer cents cannot hold exactly
/// (Dataset ruling, Question 3). The optional month range carries the
/// printed high and low of the month the point ends, as data for event
/// and lesson use (Question 4).
class PricePoint {
  final GameDate date;

  /// Closing price per share, in eighths of a dollar. In pack JSON
  /// this field is the bare integer count of eighths.
  final PriceEighths closeEighths;

  /// Highest sale price of the point's month, in eighths, where the
  /// pack carries the monthly range. Null where it does not.
  final PriceEighths? monthHighEighths;

  /// Lowest sale price of the point's month, in eighths.
  final PriceEighths? monthLowEighths;
  final VerificationStatus verification;

  /// The benchmark pin for a benchmark-derived point. Present only
  /// when verification is benchmarkDerived; null for every other
  /// status. Optional and additive, so packs written before
  /// Specification v3 decode unchanged.
  final BenchmarkCitation? benchmarkCitation;

  /// The two-route citation for a cross-verified point. Present
  /// only when verification is crossVerified; null for every other
  /// status. Optional and additive, so packs written before
  /// Specification v8 decode unchanged.
  final CrossVerifiedCitation? crossVerifiedCitation;

  const PricePoint({
    required this.date,
    required this.closeEighths,
    this.monthHighEighths,
    this.monthLowEighths,
    required this.verification,
    this.benchmarkCitation,
    this.crossVerifiedCitation,
  });

  factory PricePoint.fromJson(Object? json) {
    final map = asObject(json, 'PricePoint');
    return PricePoint(
      date: GameDate.fromJson(map['date']),
      closeEighths: PriceEighths.fromJson(map['closeEighths']),
      monthHighEighths: map['monthHighEighths'] == null
          ? null
          : PriceEighths.fromJson(map['monthHighEighths']),
      monthLowEighths: map['monthLowEighths'] == null
          ? null
          : PriceEighths.fromJson(map['monthLowEighths']),
      verification: VerificationStatus.fromJson(map['verification']),
      benchmarkCitation: map['benchmarkCitation'] == null
          ? null
          : BenchmarkCitation.fromJson(map['benchmarkCitation']),
      crossVerifiedCitation: map['crossVerifiedCitation'] == null
          ? null
          : CrossVerifiedCitation.fromJson(map['crossVerifiedCitation']),
    );
  }

  Map<String, Object?> toJson() => {
        if (benchmarkCitation != null)
          'benchmarkCitation': benchmarkCitation!.toJson(),
        'closeEighths': closeEighths.toJson(),
        if (crossVerifiedCitation != null)
          'crossVerifiedCitation': crossVerifiedCitation!.toJson(),
        'date': date.toJson(),
        if (monthHighEighths != null)
          'monthHighEighths': monthHighEighths!.toJson(),
        if (monthLowEighths != null)
          'monthLowEighths': monthLowEighths!.toJson(),
        'verification': verification.toJson(),
      };

  /// The cash settlement, in cents, for a trade of the given
  /// number of shares at this point's close, where the close count
  /// is denominated in the given unit — the pack's declared unit
  /// (Century Ruling 5; Specification v9). The close fields hold
  /// counts of the pack unit; this is the cash boundary where the
  /// count becomes money, converting exactly through eighths of a
  /// cent and rounding once, round-half-up, on the whole
  /// transaction. With unit eighths the result is exactly
  /// PriceEighths.settlementCents.
  int settlementCents({required int shares, required PriceUnit unit}) =>
      unit.settlementCentsFor(count: closeEighths.eighths, shares: shares);

  @override
  bool operator ==(Object other) =>
      other is PricePoint &&
      other.date == date &&
      other.closeEighths == closeEighths &&
      other.monthHighEighths == monthHighEighths &&
      other.monthLowEighths == monthLowEighths &&
      other.verification == verification &&
      other.benchmarkCitation == benchmarkCitation &&
      other.crossVerifiedCitation == crossVerifiedCitation;

  @override
  int get hashCode => Object.hash(date, closeEighths, monthHighEighths,
      monthLowEighths, verification, benchmarkCitation, crossVerifiedCitation);
}

/// The price history of one company, sorted by date.
class PriceSeries {
  final String companyID;
  final List<PricePoint> points;

  PriceSeries({required this.companyID, required List<PricePoint> points})
      : points = List.unmodifiable(
            stableSorted(points, (a, b) => a.date.compareTo(b.date)));

  factory PriceSeries.fromJson(Object? json) {
    final map = asObject(json, 'PriceSeries');
    return PriceSeries(
      companyID: asString(map['companyID'], 'companyID'),
      points: [
        for (final point in asArray(map['points'], 'points'))
          PricePoint.fromJson(point)
      ],
    );
  }

  Map<String, Object?> toJson() => {
        'companyID': companyID,
        'points': [for (final point in points) point.toJson()],
      };

  /// The latest price a broker could have known on the given date.
  /// Points after the date are never visible: the game has no
  /// look-ahead, by design.
  PricePoint? price({required GameDate asOf}) {
    PricePoint? result;
    for (final point in points) {
      if (point.date <= asOf) {
        result = point;
      } else {
        break;
      }
    }
    return result;
  }

  @override
  bool operator ==(Object other) =>
      other is PriceSeries &&
      other.companyID == companyID &&
      listEquals(other.points, points);

  @override
  int get hashCode => Object.hash(companyID, Object.hashAll(points));
}

/// A dated market event that pauses the clock into daily play.
class MarketEvent {
  final GameDate date;
  final String title;
  final String summary;
  final String sourceNote;
  final VerificationStatus verification;

  const MarketEvent({
    required this.date,
    required this.title,
    required this.summary,
    required this.sourceNote,
    required this.verification,
  });

  factory MarketEvent.fromJson(Object? json) {
    final map = asObject(json, 'MarketEvent');
    return MarketEvent(
      date: GameDate.fromJson(map['date']),
      title: asString(map['title'], 'title'),
      summary: asString(map['summary'], 'summary'),
      sourceNote: asString(map['sourceNote'], 'sourceNote'),
      verification: VerificationStatus.fromJson(map['verification']),
    );
  }

  Map<String, Object?> toJson() => {
        'date': date.toJson(),
        'sourceNote': sourceNote,
        'summary': summary,
        'title': title,
        'verification': verification.toJson(),
      };

  @override
  bool operator ==(Object other) =>
      other is MarketEvent &&
      other.date == date &&
      other.title == title &&
      other.summary == summary &&
      other.sourceNote == sourceNote &&
      other.verification == verification;

  @override
  int get hashCode =>
      Object.hash(date, title, summary, sourceNote, verification);
}

/// One complete, self-contained set of market data.
///
/// A data pack is the unit of determinism: one pack, one seed, and one
/// sequence of player actions always produce one identical game.
class MarketDataPack {
  final String packID;
  final int packVersion;
  final List<Company> companies;
  final List<PriceSeries> series;
  final List<MarketEvent> events;

  /// Dated corporate-action logs, one per company that has any.
  /// Prices stay raw; the engine applies these as dates are crossed
  /// (Dataset ruling, Question 5).
  final List<CorporateActionLog> corporateActions;

  /// The era offerings the pack carries (the 0.15.x line,
  /// Decisions 231 to 240): one record per offering, its two
  /// mornings, its price, and its allotment terms as data.
  /// Optional and additive: a pack written before the offering
  /// record existed carries no offerings field and decodes
  /// with an empty list, on the corporateActions pattern.
  final List<OfferingRecord> offerings;

  /// The encyclopedia entries the pack carries (the 0.16.x
  /// line, Decision 242): the entry record kind rides a market
  /// pack beside the book's own content pack, so an era pack
  /// can carry entries of its own. Optional and additive: a
  /// pack written before the entry record existed carries no
  /// encyclopediaEntries field and decodes with an empty list,
  /// on the offerings pattern.
  final List<EncyclopediaEntryRecord> encyclopediaEntries;

  /// Overall honesty label for the pack as shipped.
  final VerificationStatus dataStatus;

  /// The quotation unit the pack's price counts are denominated
  /// in (Century Ruling 5; Specification v9). Optional and
  /// additive: a pack written before Specification v9 carries no
  /// priceUnit field and decodes with null here, which the format
  /// reads as eighths — see declaredPriceUnit.
  final PriceUnit? priceUnit;

  MarketDataPack({
    required this.packID,
    required this.packVersion,
    required List<Company> companies,
    required List<PriceSeries> series,
    required List<MarketEvent> events,
    List<CorporateActionLog> corporateActions = const [],
    List<OfferingRecord> offerings = const [],
    List<EncyclopediaEntryRecord> encyclopediaEntries = const [],
    required this.dataStatus,
    this.priceUnit,
  })  : companies = List.unmodifiable(companies),
        series = List.unmodifiable(series),
        events = List.unmodifiable(events),
        corporateActions = List.unmodifiable(corporateActions),
        offerings = List.unmodifiable(offerings),
        encyclopediaEntries = List.unmodifiable(encyclopediaEntries);

  factory MarketDataPack.fromJson(Object? json) {
    final map = asObject(json, 'MarketDataPack');
    return MarketDataPack(
      packID: asString(map['packID'], 'packID'),
      packVersion: asInt(map['packVersion'], 'packVersion'),
      companies: [
        for (final company in asArray(map['companies'], 'companies'))
          Company.fromJson(company)
      ],
      series: [
        for (final entry in asArray(map['series'], 'series'))
          PriceSeries.fromJson(entry)
      ],
      events: [
        for (final event in asArray(map['events'], 'events'))
          MarketEvent.fromJson(event)
      ],
      // The Swift initializer defaults this to an empty list, and
      // Swift's Codable synthesis falls back to that default when the
      // key is absent; packs written before the corporate-action log
      // existed decode unchanged.
      corporateActions: map['corporateActions'] == null
          ? const []
          : [
              for (final log
                  in asArray(map['corporateActions'], 'corporateActions'))
                CorporateActionLog.fromJson(log)
            ],
      // Optional and additive, on the corporateActions pattern:
      // a pack written before the offering record existed
      // carries no offerings field and decodes with an empty
      // list.
      offerings: map['offerings'] == null
          ? const []
          : [
              for (final offering in asArray(map['offerings'], 'offerings'))
                OfferingRecord.fromJson(offering)
            ],
      // Optional and additive, on the offerings pattern: a
      // pack written before the entry record existed carries
      // no encyclopediaEntries field and decodes with an empty
      // list.
      encyclopediaEntries: map['encyclopediaEntries'] == null
          ? const []
          : [
              for (final entry
                  in asArray(map['encyclopediaEntries'], 'encyclopediaEntries'))
                EncyclopediaEntryRecord.fromJson(entry)
            ],
      dataStatus: VerificationStatus.fromJson(map['dataStatus']),
      // Optional and additive (Specification v9), on the
      // corporateActions pattern above: a pack written before the
      // priceUnit field existed decodes with null here, which the
      // format reads as eighths — see declaredPriceUnit.
      priceUnit: map['priceUnit'] == null
          ? null
          : PriceUnit.fromJson(map['priceUnit']),
    );
  }

  Map<String, Object?> toJson() => {
        'companies': [for (final company in companies) company.toJson()],
        'corporateActions': [
          for (final log in corporateActions) log.toJson()
        ],
        'dataStatus': dataStatus.toJson(),
        'events': [for (final event in events) event.toJson()],
        // Written only where the pack carries offerings, on
        // the priceUnit pattern: a pack with no offerings
        // encodes exactly as it did before the record kind
        // stood.
        if (offerings.isNotEmpty)
          'offerings': [for (final offering in offerings) offering.toJson()],
        // Written only where the pack carries entries, on the
        // offerings pattern: a pack with no entries encodes
        // exactly as it did before the record kind stood.
        if (encyclopediaEntries.isNotEmpty)
          'encyclopediaEntries': [
            for (final entry in encyclopediaEntries) entry.toJson()
          ],
        'packID': packID,
        'packVersion': packVersion,
        if (priceUnit != null) 'priceUnit': priceUnit!.toJson(),
        'series': [for (final entry in series) entry.toJson()],
      };

  /// The unit this pack's price counts are denominated in: the
  /// declared priceUnit, or eighths when the pack carries no
  /// priceUnit field (every pack written before Specification v9).
  PriceUnit get declaredPriceUnit => priceUnit ?? PriceUnit.eighths;

  Company? company(String id) {
    for (final company in companies) {
      if (company.id == id) return company;
    }
    return null;
  }

  CorporateActionLog? corporateActionLogFor(String companyID) {
    for (final log in corporateActions) {
      if (log.companyID == companyID) return log;
    }
    return null;
  }

  /// The offering standing against one identifier, or null.
  OfferingRecord? offering(String id) {
    for (final offering in offerings) {
      if (offering.id == id) return offering;
    }
    return null;
  }

  /// The offerings that bring one company to market, in the
  /// pack's own order. An off-roster offering names no company
  /// and stands under no company's seat.
  List<OfferingRecord> offeringsForCompany(String companyID) {
    return [
      for (final offering in offerings)
        if (offering.companyID == companyID) offering
    ];
  }

  /// The encyclopedia entry standing under one term in this
  /// pack, or null where the pack carries none.
  EncyclopediaEntryRecord? encyclopediaEntryFor(String term) {
    for (final entry in encyclopediaEntries) {
      if (entry.term == term) return entry;
    }
    return null;
  }

  PriceSeries? seriesFor(String companyID) {
    for (final entry in series) {
      if (entry.companyID == companyID) return entry;
    }
    return null;
  }

  /// The price a broker could have known for a company on a date.
  PricePoint? priceOf(String companyID, {required GameDate asOf}) =>
      seriesFor(companyID)?.price(asOf: asOf);

  /// The first event strictly after the given date, if one exists.
  MarketEvent? nextEventAfter(GameDate date) {
    final upcoming = [
      for (final event in events)
        if (event.date > date) event
    ];
    if (upcoming.isEmpty) return null;
    return stableSorted(upcoming, (a, b) => a.date.compareTo(b.date)).first;
  }

  @override
  bool operator ==(Object other) =>
      other is MarketDataPack &&
      other.packID == packID &&
      other.packVersion == packVersion &&
      listEquals(other.companies, companies) &&
      listEquals(other.series, series) &&
      listEquals(other.events, events) &&
      listEquals(other.corporateActions, corporateActions) &&
      listEquals(other.offerings, offerings) &&
      listEquals(other.encyclopediaEntries, encyclopediaEntries) &&
      other.dataStatus == dataStatus &&
      other.priceUnit == priceUnit;

  @override
  int get hashCode => Object.hash(
      packID,
      packVersion,
      Object.hashAll(companies),
      Object.hashAll(series),
      Object.hashAll(events),
      Object.hashAll(corporateActions),
      Object.hashAll(offerings),
      Object.hashAll(encyclopediaEntries),
      dataStatus,
      priceUnit);
}
