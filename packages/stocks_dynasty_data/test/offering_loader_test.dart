import 'package:stocks_dynasty_data/stocks_dynasty_data.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

/// Offering loading tests (the 0.15.x line): a pack carrying
/// offerings in the Swift encoder's shape loads whole, and the
/// loader's structural validation rejects the incoherent
/// forms — a duplicated identifier, a company that does not
/// stand in the pack, two mornings at war with the record's
/// kind, and a completion standing that contradicts itself.
void main() {
  const loader = PackLoader();

  String packText(String offerings) {
    return '''
{
  "packID": "offering-loader-fixture",
  "packVersion": 1,
  "dataStatus": "placeholder",
  "companies": [
    {
      "id": "fixture-radio",
      "name": "Fixture Radio Corporation",
      "eraAbbreviationVerification": "placeholder",
      "modernSymbolVerification": "placeholder",
      "industry": "Radio Receivers and Cabinets",
      "listingDate": {"year": 1928, "month": 10, "day": 15},
      "note": "Loader test fixture."
    }
  ],
  "series": [],
  "events": [],
  "corporateActions": [],
  "offerings": [$offerings]
}
''';
  }

  const rosterOffering = '''
    {
      "id": "offering-fixture-radio",
      "companyID": "fixture-radio",
      "name": "Fixture Radio Corporation",
      "tradeLine": "Radio Receivers and Cabinets",
      "kind": "rosterArrival",
      "offeringDate": {"year": 1928, "month": 10, "day": 10},
      "firstTradingDate": {"year": 1928, "month": 10, "day": 15},
      "offeringPriceCents": 2000,
      "sizingForm": "fixedTicket",
      "allottedShares": 200,
      "role": "Participant",
      "announcementLeadDays": 12,
      "dateStanding": "exact",
      "completes": true,
      "sourceNote": "Fixture source.",
      "verification": "placeholder"
    }
''';

  const offRosterOffering = '''
    {
      "id": "offering-fixture-timber",
      "name": "Fixture Timber and Land Company",
      "tradeLine": "Timber Lands",
      "kind": "offRosterStaged",
      "offeringDate": {"year": 1928, "month": 10, "day": 31},
      "offeringPriceCents": 1000,
      "sizingForm": "fixedTicket",
      "allottedShares": 100,
      "announcementLeadDays": 9,
      "dateStanding": "exact",
      "completes": true,
      "stages": [
        {"kind": "feesAtClosing", "date": {"year": 1928, "month": 11, "day": 30},
         "valueAfterCents": 25000, "feeCents": 750, "note": "The closing lands."}
      ],
      "sourceNote": "Fixture source.",
      "verification": "placeholder"
    }
''';

  test('loads a pack carrying offerings of both kinds', () {
    final pack = loader
        .loadFromJsonString(packText('$rosterOffering, $offRosterOffering'));
    expect(pack.offerings.length, 2);
    expect(pack.offering('offering-fixture-radio')?.kind,
        OfferingKind.rosterArrival);
    expect(pack.offering('offering-fixture-radio')?.ticketCents, 400000);
    expect(pack.offering('offering-fixture-timber')?.stages.length, 1);
    expect(pack.offeringsForCompany('fixture-radio').length, 1);
  });

  test('a pack with no offerings key loads with an empty list', () {
    final pack = loader.loadFromJsonString(packText(''));
    // The empty array stands for the field present and empty;
    // the absent key is covered by the engine's own tests.
    expect(pack.offerings, isEmpty);
  });

  test('a duplicate offering identifier is rejected', () {
    expect(
      () => loader.loadFromJsonString(
          packText('$rosterOffering, $rosterOffering')),
      throwsFormatException,
    );
  });

  test('an offering naming an unknown company is rejected', () {
    final text = packText(rosterOffering.replaceAll(
        '"companyID": "fixture-radio"', '"companyID": "unknown-co"'));
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  test('a roster offering with no first-trading date is rejected', () {
    final text = packText(rosterOffering.replaceAll(
        '"firstTradingDate": {"year": 1928, "month": 10, "day": 15},', ''));
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  test('an off-roster offering carrying a first-trading date is rejected',
      () {
    final text = packText(offRosterOffering.replaceAll(
        '"offeringDate": {"year": 1928, "month": 10, "day": 31},',
        '"offeringDate": {"year": 1928, "month": 10, "day": 31},\n'
        '      "firstTradingDate": {"year": 1928, "month": 11, "day": 5},'));
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  test('a completed offering carrying a withdrawal is rejected', () {
    final text = packText(rosterOffering.replaceAll(
        '"completes": true,',
        '"completes": true,\n'
        '      "withdrawalDate": {"year": 1928, "month": 10, "day": 5},\n'
        '      "withdrawalWord": "Withdrawn",'));
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  // The sizing, stage, and listing-pair checks (Bug Sweep
  // M-1, Dec 23, 2026): the loader is the one gate the
  // verified offering population must pass, and the desk
  // machinery trusts all three standings entire.

  test('a fixed-ticket offering with no allotted shares is rejected', () {
    final text = packText(
        rosterOffering.replaceAll('"allottedShares": 200,', ''));
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  test('a fixed-ticket offering carrying range figures is rejected', () {
    final text = packText(rosterOffering.replaceAll(
        '"allottedShares": 200,',
        '"allottedShares": 200,\n'
        '      "rangeMinShares": 50,\n'
        '      "rangeMaxShares": 400,'));
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  test('an offer-range offering with no range figures is rejected', () {
    final text = packText(rosterOffering
        .replaceAll('"sizingForm": "fixedTicket"', '"sizingForm": "offerRange"')
        .replaceAll('"allottedShares": 200,', ''));
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  test('an offer-range offering with its minimum above its maximum is '
      'rejected', () {
    final text = packText(rosterOffering
        .replaceAll('"sizingForm": "fixedTicket"', '"sizingForm": "offerRange"')
        .replaceAll('"allottedShares": 200,',
            '"rangeMinShares": 400,\n      "rangeMaxShares": 50,'));
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  test('an offer-range offering carrying a ticket is rejected', () {
    final text = packText(rosterOffering
        .replaceAll('"sizingForm": "fixedTicket"', '"sizingForm": "offerRange"')
        .replaceAll('"allottedShares": 200,',
            '"allottedShares": 200,\n'
            '      "rangeMinShares": 50,\n'
            '      "rangeMaxShares": 400,'));
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  test('a coherent offer-range offering loads whole', () {
    final text = packText(rosterOffering
        .replaceAll('"sizingForm": "fixedTicket"', '"sizingForm": "offerRange"')
        .replaceAll('"allottedShares": 200,',
            '"rangeMinShares": 50,\n      "rangeMaxShares": 400,'));
    final pack = loader.loadFromJsonString(text);
    final offering = pack.offering('offering-fixture-radio')!;
    expect(offering.rangeMinShares, 50);
    expect(offering.rangeMaxShares, 400);
    expect(offering.allottedShares, isNull);
  });

  test('an off-roster offering with no stages is rejected', () {
    final text = packText(offRosterOffering.replaceAll(
        RegExp(r'\n      "stages": \[[\s\S]*?\],'), ''));
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  test('offering stages standing out of date order are rejected', () {
    final text = packText(offRosterOffering.replaceAll(
        '"note": "The closing lands."}',
        '"note": "The closing lands."},\n'
        '        {"kind": "interimMark", "date": {"year": 1928, "month": 11, '
        '"day": 15}, "valueAfterCents": 26000, "note": "An earlier mark."}'));
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  test('a final outcome standing before the last stage is rejected', () {
    final text = packText(offRosterOffering.replaceAll(
        '"note": "The closing lands."}',
        '"note": "The closing lands."},\n'
        '        {"kind": "finalOutcome", "date": {"year": 1929, "month": 3, '
        '"day": 1}, "valueAfterCents": 30000, "note": "The outcome lands."},\n'
        '        {"kind": "interimMark", "date": {"year": 1929, "month": 6, '
        '"day": 1}, "valueAfterCents": 31000, "note": "A mark after it."}'));
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  test('a roster offering trading on a morning other than its company '
      'listing morning is rejected', () {
    final text = packText(rosterOffering.replaceAll(
        '"firstTradingDate": {"year": 1928, "month": 10, "day": 15}',
        '"firstTradingDate": {"year": 1928, "month": 10, "day": 16}'));
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  test('an offering that never completes carries its withdrawal', () {
    final withdrawn = rosterOffering
        .replaceAll('"completes": true,',
            '"completes": false,\n'
            '      "withdrawalDate": {"year": 1928, "month": 10, "day": 12},\n'
            '      "withdrawalWord": "Withdrawn",')
        .replaceAll('"id": "offering-fixture-radio"',
            '"id": "offering-fixture-withdrawn"');
    final pack = loader.loadFromJsonString(packText(withdrawn));
    final offering = pack.offering('offering-fixture-withdrawn')!;
    expect(offering.completes, isFalse);
    expect(offering.withdrawalDate,
        const GameDate(year: 1928, month: 10, day: 12));
  });
}
