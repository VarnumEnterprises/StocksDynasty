import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

/// Loading and validation of Market Data Packs.
///
/// Packs load in the existing format, unchanged
/// (FLUTTER-RESCOPE-PLAN-2026-12-07-v1.md, Section 2): the loader
/// parses Specification v3/v4 JSON exactly as the Swift
/// `MarketDataPack` decoder does, including the benchmark-derived
/// status and its citation block. Decoding goes through the engine's
/// exact JSON parser, so a pack's integers are read exactly.
///
/// A pack that has not passed the Swift harness's `verify-pack` gate
/// does not get bundled with the app; verification stays with the
/// harness (it is the oracle), and this loader's own validation is
/// structural only: the pack must decode, and its cross-references
/// must resolve.
class PackLoader {
  const PackLoader();

  /// Parses a pack from JSON text. Throws [FormatException] on
  /// malformed JSON or any field the Swift decoder would reject.
  MarketDataPack loadFromJsonString(String text) {
    final pack = MarketDataPack.fromJson(parseJson(text));
    validate(pack);
    return pack;
  }

  /// Parses the encyclopedia content pack (Decision 242) from
  /// JSON text: the book as its own pack, one book for both
  /// data sets. The entry population is validated whole, as a
  /// book: its cross-references (the See Also names and the
  /// article's own cross-links) must resolve inside the set
  /// being loaded, because a book that names an entry it does
  /// not carry would strand a link on a dead end.
  EncyclopediaBookPack loadEncyclopediaBookFromJsonString(String text) {
    final pack = EncyclopediaBookPack.fromJson(parseJson(text));
    validateEncyclopediaEntries(pack.entries);
    return pack;
  }

  /// Structural validation of one entry population (the 0.16.x
  /// line): terms unique and stated; the ruled standing
  /// coherent with the text carried — a full-article entry
  /// carries its article, a summary-complete entry carries
  /// none (Decision 243); the source discipline of Decision
  /// 250 carried as data — a list stands on the entry, or the
  /// entry carries the standing-empty marker, and the two
  /// never mix; era and subject keys stated for the browse of
  /// Decision 245; growth sections in ascending date order
  /// with text standing in each (Decision 249).
  void validateEncyclopediaEntries(List<EncyclopediaEntryRecord> entries) {
    final terms = <String>{};
    for (final entry in entries) {
      if (entry.term.isEmpty) {
        throw const FormatException('Encyclopedia entry carries no term');
      }
      if (!terms.add(entry.term)) {
        throw FormatException(
            'Duplicate encyclopedia entry term: ${entry.term}');
      }
      if (entry.summary.isEmpty) {
        throw FormatException(
            'Encyclopedia entry carries no summary: ${entry.term}');
      }
      switch (entry.standing) {
        case EncyclopediaStanding.fullArticle:
          if (entry.articleParagraphs == null ||
              entry.articleParagraphs!.isEmpty) {
            throw FormatException(
                'Full-article entry carries no article: ${entry.term}');
          }
        case EncyclopediaStanding.summaryComplete:
          if (entry.articleParagraphs != null) {
            throw FormatException(
                'Summary-complete entry carries an article: ${entry.term}');
          }
      }
      if (entry.sourcesStandingEmpty) {
        if (entry.sources.isNotEmpty) {
          throw FormatException(
              'Entry marked with a standing-empty source list carries '
              'sources: ${entry.term}');
        }
      } else if (entry.sources.isEmpty) {
        throw FormatException(
            'Entry carries no source list and no standing-empty marker: '
            '${entry.term}');
      }
      if (entry.era < 1 || entry.era > 9) {
        throw FormatException(
            'Entry era key stands outside the century: ${entry.term}');
      }
      if (entry.subject.isEmpty) {
        throw FormatException(
            'Entry carries no subject key: ${entry.term}');
      }
      GameDate? lastGrowth;
      for (final section in entry.growthSections) {
        if (section.heading.isEmpty || section.paragraphs.isEmpty) {
          throw FormatException(
              'Growth section stands empty: ${entry.term}');
        }
        if (lastGrowth != null && section.date <= lastGrowth) {
          throw FormatException(
              'Growth sections stand out of date order: ${entry.term}');
        }
        lastGrowth = section.date;
      }
    }
    // The cross-references resolve inside the set: every See
    // Also name and every linked run in an article, an
    // illustration, or a growth section names an entry the
    // set itself carries.
    void checkSpan(EncyclopediaTextSpan span, String term) {
      final linked = span.term;
      if (linked != null && !terms.contains(linked)) {
        throw FormatException(
            'Entry $term links to an entry the set does not carry: '
            '$linked');
      }
    }

    for (final entry in entries) {
      for (final seeAlso in entry.seeAlso) {
        if (!terms.contains(seeAlso)) {
          throw FormatException(
              'Entry ${entry.term} names a See Also entry the set does '
              'not carry: $seeAlso');
        }
      }
      final runs = <EncyclopediaTextSpan>[
        if (entry.articleParagraphs != null)
          for (final paragraph in entry.articleParagraphs!) ...paragraph,
        if (entry.illustration != null) ...entry.illustration!.spans,
        for (final section in entry.growthSections)
          for (final paragraph in section.paragraphs) ...paragraph,
      ];
      for (final span in runs) {
        checkSpan(span, entry.term);
      }
    }
  }

  /// Structural validation beyond decoding: every price series and
  /// every corporate-action log must name a company in the pack,
  /// company identifiers must be unique, and no company may carry
  /// two price series or two corporate-action logs — the model's
  /// readers return the first match, so a second series or log
  /// would load cleanly and stand unreachable forever (Bug Sweep
  /// M-10, Dec 19, 2026). (Content verification — anchors,
  /// citations, the two-pass standard — is the harness's job, not
  /// the loader's.)
  void validate(MarketDataPack pack) {
    final ids = <String>{};
    for (final company in pack.companies) {
      if (!ids.add(company.id)) {
        throw FormatException(
            'Duplicate company identifier in pack: ${company.id}');
      }
    }
    final seriesIDs = <String>{};
    for (final series in pack.series) {
      if (!ids.contains(series.companyID)) {
        throw FormatException(
            'Price series names a company not in the pack: ${series.companyID}');
      }
      if (!seriesIDs.add(series.companyID)) {
        throw FormatException(
            'Duplicate price series for company in pack: ${series.companyID}');
      }
    }
    final logIDs = <String>{};
    for (final log in pack.corporateActions) {
      if (!ids.contains(log.companyID)) {
        throw FormatException(
            'Corporate-action log names a company not in the pack: ${log.companyID}');
      }
      if (!logIDs.add(log.companyID)) {
        throw FormatException(
            'Duplicate corporate-action log for company in pack: ${log.companyID}');
      }
    }
    // The offering records (the 0.15.x line): identifiers
    // unique; a named company must stand in the pack; the two
    // mornings coherent with the record's kind — a roster
    // offering carries its company and its first-trading
    // morning, an off-roster offering carries neither; and
    // the completion standing coherent — an offering that
    // never completes carries its withdrawal morning and its
    // word, a completed offering carries neither. The sizing,
    // the stages, and the listing pair stand checked with
    // them (Bug Sweep M-1, Dec 23, 2026): a fixed ticket
    // carries its allotted shares and no range figures, an
    // offer-range record carries both range figures in
    // order and no ticket; an off-roster record carries at
    // least one stage, its stages stand in ascending date
    // order, and a final outcome stands last where one
    // stands; and a roster offering's first-trading morning
    // is its company's own listing morning — the pair
    // Decision 233's research carries together, which the
    // desk's seating and the board's gate each read from
    // their own side.
    final companiesByID = <String, Company>{
      for (final company in pack.companies) company.id: company,
    };
    final offeringIDs = <String>{};
    for (final offering in pack.offerings) {
      if (!offeringIDs.add(offering.id)) {
        throw FormatException(
            'Duplicate offering identifier in pack: ${offering.id}');
      }
      final companyID = offering.companyID;
      if (companyID != null && !ids.contains(companyID)) {
        throw FormatException(
            'Offering names a company not in the pack: ${offering.id}');
      }
      switch (offering.kind) {
        case OfferingKind.rosterArrival:
          if (companyID == null || offering.firstTradingDate == null) {
            throw FormatException(
                'Roster offering carries no company or no first-trading '
                'date: ${offering.id}');
          }
          if (offering.firstTradingDate! < offering.offeringDate) {
            throw FormatException(
                'Roster offering trades before it is offered: '
                '${offering.id}');
          }
        case OfferingKind.offRosterStaged:
          if (companyID != null || offering.firstTradingDate != null) {
            throw FormatException(
                'Off-roster offering carries a company or a first-trading '
                'date: ${offering.id}');
          }
      }
      if (offering.completes) {
        if (offering.withdrawalDate != null || offering.withdrawalWord != null) {
          throw FormatException(
              'Completed offering carries a withdrawal: ${offering.id}');
        }
      } else {
        if (offering.withdrawalDate == null || offering.withdrawalWord == null) {
          throw FormatException(
              'Offering that never completes carries no withdrawal: '
              '${offering.id}');
        }
      }
      // The sizing stands coherent with its form (Decision
      // 235): the desk card prints the ticket and steps the
      // range, and trusts both to stand as the form states.
      switch (offering.sizingForm) {
        case OfferingSizingForm.fixedTicket:
          if (offering.allottedShares == null ||
              offering.allottedShares! <= 0) {
            throw FormatException(
                'Fixed-ticket offering carries no allotted shares: '
                '${offering.id}');
          }
          if (offering.rangeMinShares != null ||
              offering.rangeMaxShares != null) {
            throw FormatException(
                'Fixed-ticket offering carries range figures: '
                '${offering.id}');
          }
        case OfferingSizingForm.offerRange:
          if (offering.rangeMinShares == null ||
              offering.rangeMaxShares == null) {
            throw FormatException(
                'Offer-range offering carries no range figures: '
                '${offering.id}');
          }
          if (offering.rangeMinShares! > offering.rangeMaxShares!) {
            throw FormatException(
                'Offer-range offering names a minimum above its '
                'maximum: ${offering.id}');
          }
          if (offering.allottedShares != null) {
            throw FormatException(
                'Offer-range offering carries a ticket: ${offering.id}');
          }
      }
      // The stages stand in ascending date order, a final
      // outcome last where one stands: the reconcile lands
      // them in the record's order, and a stage standing
      // behind the outcome would never land at all.
      GameDate? lastStage;
      for (int i = 0; i < offering.stages.length; i++) {
        final stage = offering.stages[i];
        if (lastStage != null && stage.date <= lastStage) {
          throw FormatException(
              'Offering stages stand out of date order: ${offering.id}');
        }
        lastStage = stage.date;
        if (stage.kind == OfferingStageKind.finalOutcome &&
            i != offering.stages.length - 1) {
          throw FormatException(
              'Offering final outcome stands before its last stage: '
              '${offering.id}');
        }
      }
      if (offering.kind == OfferingKind.offRosterStaged &&
          offering.stages.isEmpty) {
        throw FormatException(
            'Off-roster offering carries no stages: ${offering.id}');
      }
      // The listing pair: a roster offering's first-trading
      // morning is its company's listing morning, the two
      // researched as a pair (Decision 233).
      if (offering.kind == OfferingKind.rosterArrival) {
        final company = companiesByID[offering.companyID];
        if (company != null &&
            offering.firstTradingDate != company.listingDate) {
          throw FormatException(
              'Roster offering trades on a morning other than its '
              'company listing morning: ${offering.id}');
        }
      }
    }
    // The encyclopedia entries the pack carries (the 0.16.x
    // line) stand under the same population validation as the
    // book's own pack.
    validateEncyclopediaEntries(pack.encyclopediaEntries);
  }
}
