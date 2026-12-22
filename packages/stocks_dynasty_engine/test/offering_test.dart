import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

/// The offering record tests (the 0.15.x line, Decisions 231
/// to 240): the record kind decodes and encodes whole, a pack
/// written before it stood decodes with no offerings and
/// encodes exactly as it did, and the announcement morning
/// reads the lead the record itself carries.
void main() {
  group('OfferingRecordTests', () {
    OfferingRecord rosterOffering() {
      return OfferingRecord(
        id: 'offering-meridian-radio',
        companyID: 'meridian-radio',
        name: 'Meridian Radio Corporation',
        tradeLine: 'Radio Receivers and Cabinets',
        kind: OfferingKind.rosterArrival,
        offeringDate: const GameDate(year: 1928, month: 10, day: 10),
        firstTradingDate: const GameDate(year: 1928, month: 10, day: 15),
        offeringPriceCents: 2000,
        sizingForm: OfferingSizingForm.fixedTicket,
        allottedShares: 200,
        rangeMinShares: null,
        rangeMaxShares: null,
        role: 'Participant',
        announcementLeadDays: 12,
        dateStanding: OfferingDateStanding.exact,
        dateStandingWords: null,
        completes: true,
        withdrawalDate: null,
        withdrawalWord: null,
        sourceNote: 'Fixture source.',
        verification: VerificationStatus.placeholder,
      );
    }

    test('testRosterOfferingRoundTripsThroughJSON', () {
      final offering = rosterOffering();
      final text = canonicalJsonEncode(offering.toJson());
      final decoded = OfferingRecord.fromJson(parseJson(text));
      expect(decoded, offering);
      expect(decoded.ticketCents, 400000);
    });

    test('testOffRosterAndWithdrawnOfferingsRoundTrip', () {
      final offRoster = OfferingRecord(
        id: 'offering-klamath-timber',
        companyID: null,
        name: 'Klamath Timber and Land Company',
        tradeLine: 'Timber Lands',
        kind: OfferingKind.offRosterStaged,
        offeringDate: const GameDate(year: 1928, month: 10, day: 31),
        firstTradingDate: null,
        offeringPriceCents: 1000,
        sizingForm: OfferingSizingForm.offerRange,
        allottedShares: null,
        rangeMinShares: 50,
        rangeMaxShares: 500,
        role: null,
        announcementLeadDays: 9,
        dateStanding: OfferingDateStanding.boundedClaim,
        dateStandingWords: 'Trading evidenced by November 1928.',
        completes: true,
        withdrawalDate: null,
        withdrawalWord: null,
        stages: const [
          OfferingStage(
            kind: OfferingStageKind.feesAtClosing,
            date: GameDate(year: 1928, month: 11, day: 30),
            valueAfterCents: 25000,
            feeCents: 750,
            note: 'The closing lands.',
          ),
          OfferingStage(
            kind: OfferingStageKind.finalOutcome,
            date: GameDate(year: 1931, month: 6, day: 30),
            valueAfterCents: 31000,
            note: 'The outcome lands.',
          ),
        ],
        sourceNote: 'Fixture source.',
        verification: VerificationStatus.placeholder,
      );
      final withdrawn = OfferingRecord(
        id: 'offering-interstate-vending',
        companyID: null,
        name: 'Interstate Vending Machine Company',
        tradeLine: 'Vending Machines',
        kind: OfferingKind.offRosterStaged,
        offeringDate: const GameDate(year: 1928, month: 10, day: 2),
        firstTradingDate: null,
        offeringPriceCents: 2500,
        sizingForm: OfferingSizingForm.fixedTicket,
        allottedShares: 100,
        rangeMinShares: null,
        rangeMaxShares: null,
        role: null,
        announcementLeadDays: 14,
        dateStanding: OfferingDateStanding.exact,
        dateStandingWords: null,
        completes: false,
        withdrawalDate: const GameDate(year: 1928, month: 10, day: 5),
        withdrawalWord: 'Withdrawn',
        sourceNote: 'Fixture source.',
        verification: VerificationStatus.placeholder,
      );
      for (final offering in [offRoster, withdrawn]) {
        final text = canonicalJsonEncode(offering.toJson());
        expect(OfferingRecord.fromJson(parseJson(text)), offering);
      }
      expect(offRoster.stages.length, 2);
      expect(withdrawn.completes, isFalse);
      expect(withdrawn.withdrawalWord, 'Withdrawn');
    });

    test('testAnnouncementMorningReadsTheRecordsOwnLead', () {
      final offering = rosterOffering();
      // Twelve days ahead of Wednesday, October 10, 1928 is
      // Friday, September 28, 1928 — read from the record's
      // lead alone, no era table anywhere in the machinery.
      expect(
        offering.announcementDate,
        const GameDate(year: 1928, month: 9, day: 28),
      );
      expect(
        offering.standsAnnouncedOn(
            const GameDate(year: 1928, month: 9, day: 27)),
        isFalse,
      );
      expect(
        offering.standsAnnouncedOn(
            const GameDate(year: 1928, month: 9, day: 28)),
        isTrue,
      );
      expect(
        offering.standsAnnouncedOn(
            const GameDate(year: 1928, month: 10, day: 10)),
        isTrue,
      );
    });

    test('testPackCarriesOfferingsAndReadsThemBack', () {
      final offering = rosterOffering();
      final pack = MarketDataPack(
        packID: 'offering-fixture-pack',
        packVersion: 1,
        companies: [
          Company(
            id: 'meridian-radio',
            name: 'Meridian Radio Corporation',
            eraAbbreviation: null,
            eraAbbreviationVerification: VerificationStatus.placeholder,
            modernSymbol: null,
            modernSymbolVerification: VerificationStatus.placeholder,
            industry: 'Radio Receivers and Cabinets',
            listingDate: const GameDate(year: 1928, month: 10, day: 15),
            delisting: null,
            note: 'Test fixture.',
          ),
        ],
        series: const [],
        events: const [],
        offerings: [offering],
        dataStatus: VerificationStatus.placeholder,
      );
      final text = canonicalJsonEncode(pack.toJson());
      final decoded = MarketDataPack.fromJson(parseJson(text));
      expect(decoded, pack);
      expect(decoded.offering('offering-meridian-radio'), offering);
      expect(decoded.offering('no-such-offering'), isNull);
      expect(decoded.offeringsForCompany('meridian-radio'), [offering]);
      expect(decoded.offeringsForCompany('another-co'), isEmpty);
    });

    test('testPackWrittenBeforeOfferingsDecodesEmptyAndEncodesUnchanged',
        () {
      // A pack in the shape every pack carried before the
      // offering record stood: no offerings key anywhere.
      const text = '''
{
  "packID": "pre-offering-pack",
  "packVersion": 1,
  "dataStatus": "placeholder",
  "companies": [],
  "series": [],
  "events": [],
  "corporateActions": []
}
''';
      final pack = MarketDataPack.fromJson(parseJson(text));
      expect(pack.offerings, isEmpty);
      final encoded = canonicalJsonEncode(pack.toJson());
      expect(encoded.contains('offerings'), isFalse, reason: encoded);
      expect(MarketDataPack.fromJson(parseJson(encoded)), pack);
    });
  });
}
