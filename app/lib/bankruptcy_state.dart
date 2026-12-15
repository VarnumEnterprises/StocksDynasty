// Stocks Dynasty — bankruptcy state: one firm's record of
// its failures, and the dynasty's record of its closed books,
// held in the app layer under the save store's discipline.
//
// Decision 8 (Gregory, Dec 6, 2026, revised) rules the shape:
// a firm CAN fail, and at bankruptcy the PLAYER CHOOSES —
// (a) the dynasty survives with a big penalty, hit hard on
// reputation, client book, and the firm's own portfolio; or
// (b) the firm restarts from the era checkpoint. Mockup 18
// (approved) draws the moment and the two roads. The judgment
// itself is the payroll's pressure come due (the house
// economics build, Decisions 93 and 95): the cash gone, the
// payroll owing standing, and the obligations larger than
// everything the firm can raise.
//
// This file is the state of that record. One firm's own
// record — the watch the judgment keeps on an owing that
// stands unpaid, the judgment standing awaiting the player's
// choice, and the resolved failures the firm carries (the
// stain Decision 85 reads when the inner circle asks whether
// a house has ever fallen) — stands in one file per firm in
// a folder of its own inside the saves folder, as the book,
// the tray, and the household stand: saves/bankruptcies/
// <firmID>.json, canonical bytes, written atomically inside
// the session's one serialized save chain, after the house.
//
// The dynasty's record of its CLOSED books — the Legacy
// record the Legacy screen (Mockup 12) will one day read —
// stands apart from every firm: one file in a folder of its
// own, saves/legacy/record.json, written when a book closes
// and never deleted by any firm's removal. A book that
// carries on keeps its failure in its own record above; a
// book that begins again closes, and its closing stands
// here, under the name that carries over.
//
// The terms the roads run on began as Mockup 18's draft
// terms, built under Gregory's Away Ruling (Dec 8, 2026);
// the 0.4.x balance pass has since settled them, one by
// one, on the evidence of BANKRUPTCY-TERMS-RESEARCH-
// 2026-12-11-v1.md. Decision 102 (Dec 11, 2026) removed
// the draft reserve outright: no reserve stands anywhere
// in the determination — the insolvency test alone
// judges, and a firm that carries on keeps what it
// raised, less what the wage priority pays. Decision 104
// (Dec 11, 2026) set the liquidation at sacrifice prices:
// the firm's own holdings realize nine tenths of the
// judgment morning's standing prices, in the judgment
// itself and in the sale alike. Decision 105 (Dec 11,
// 2026) set the era's order for the payroll owing: the
// brokers are paid first from what the sale raises, under
// the wage priority below, and the rest of the owing is
// discharged. The one figure that still stands as draft
// tuning stands in the TUNING block below. The machinery
// — the judgment, the two roads, and the screen — stands
// in lib/bankruptcy.dart.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

// ---------------------------------------------------------------------------
// TUNING — the draft terms of Mockup 18 that still stand as
// draft (Away Ruling, Dec 8, 2026; the 0.4.x balance pass
// settles every figure here).
// ---------------------------------------------------------------------------

/// The standing no client stands above after a firm carries
/// on: the mockup's "standing with clients and with the
/// street is lost," read as the Shaky band (Mockups 9 and 11:
/// Shaky stands below 35) with room inside it to fall further
/// and to be earned back. Every open key client's standing is
/// cut to this figure where it stood higher, and the pooled
/// book's with it.
const int kBankruptcyStandingCeiling = 20;

// ---------------------------------------------------------------------------
// THE RULED TERMS — settled by Gregory's rulings of Dec 11,
// 2026 (Decisions 102, 104, and 105), on the evidence of
// BANKRUPTCY-TERMS-RESEARCH-2026-12-11-v1.md. No reserve
// stands among them: Decision 102 removed the draft
// reserve outright, and no figure in this file grants a
// failing firm anything.
// ---------------------------------------------------------------------------

/// The share of a holding's standing price that its sale at
/// a bankruptcy realizes (Decision 104): nine tenths — the
/// era's sacrifice prices, the forced sale's own discount,
/// which the terms research found the failed houses'
/// attorneys pleading by that name. The judgment reads the
/// firm's holdings at this realization and the sale takes
/// it, position by position through the one computation
/// below, so the two agree to the cent.
const int kBankruptcySacrificeNumerator = 9;
const int kBankruptcySacrificeDenominator = 10;

/// What one figure raises at a bankruptcy sale, in cents:
/// nine tenths of its standing value, settled round-half-up
/// to the cent — the house's own settlement habit, the same
/// rounding the engine's settlementCents settles by.
int bankruptcySacrificeCents(int standingCents) {
  return (standingCents * kBankruptcySacrificeNumerator +
          kBankruptcySacrificeDenominator ~/ 2) ~/
      kBankruptcySacrificeDenominator;
}

/// The wage priority's window, in weekly paydays (Decision
/// 105): the era's statute counts the wages of the three
/// months before the failure, and the game's payroll runs
/// on weekly paydays — thirteen of them make the window.
/// How the standing owing is read against it stands in
/// lib/bankruptcy.dart, at the claim's computation.
const int kBankruptcyPriorityWindowWeeks = 13;

/// The wage priority's cap for one broker, in cents, keyed
/// by the judgment's date at this one choice point
/// (Decision 105): Era 1's figure is the era statute's own
/// — six hundred dollars for wages earned within three
/// months, the priority the terms research records under
/// the Bankruptcy Act for this era. The statute changes in
/// the eras ahead (the research maps the changes of 1938
/// and 1970), and each later figure keys in here, at this
/// one point, when its era lands; every date takes Era 1's
/// figure until then.
///
/// ERA 4 VERIFICATION (Decision 122, Dec 14, 2026, read
/// from the era's statute by ERA4-BANKRUPTCY-TERMS-
/// RESEARCH-2026-12-14-v1.md, Section 3): the figure is
/// confirmed for 1963–1974 entire — $600 per broker, wages
/// and commissions earned within three months, second in
/// the order under Section 64(a)(2) — verified inside the
/// era at both ends, by the Supreme Court in Joint Industry
/// Board v. United States, 391 U.S. 224 (May 20, 1968),
/// quoting the clause entire, and in Otte v. United States,
/// 419 U.S. 43 (November 19, 1974), applying it to claims
/// at the cap. NO KEYING POINT STANDS INSIDE 1963–1974:
/// the amendments of 1966 and the re-enactment of 1967 left
/// the clause unchanged, and its next move — to $2,000
/// under Section 507(a)(3) — stands at October 1, 1979, in
/// Era 5. This one function therefore returns the one
/// figure for every Era 4 date, exactly as it does for
/// Era 3, and the capital test beside it stands confirmed
/// the same way (Decision 109's 2,000 percent, read in the
/// Exchange's own Rule 325 on the era's positions through
/// 1974, its reform standing in 1975): neither figure keys
/// inside the era, and neither was changed by this build.
int bankruptcyWagePriorityCapCents(GameDate date) {
  return 60000;
}

/// The morning the Chandler Act took effect: September 22,
/// 1938. Two of the era's forms key on it at this one point
/// (the Era Transition build, Dec 13, 2026): the wage
/// priority's citation and order (Decision 110), and the
/// customers' fund form of Section 60(e) (the section 60(e)
/// ruling of the same date).
const GameDate kChandlerActEffective = GameDate(
  year: 1938,
  month: 9,
  day: 22,
);

/// Whether a judgment morning stands under the Chandler
/// Act's forms: on or after September 22, 1938.
bool chandlerActApplies(GameDate date) {
  return date.compareTo(kChandlerActEffective) >= 0;
}

/// The wage priority's citation as a judgment's morning
/// reads it (Decision 110): before the Chandler Act, the
/// priority stands in the Act's older numbering as the
/// research's headings carry it; from September 22, 1938,
/// the Chandler Act renumbered it Section 64(a)(2), second
/// in the order of payment, its scope widened to commission
/// salesmen. The figure and the three-month window do not
/// move at the line — only the citation and the order do.
String bankruptcyWagePriorityCitation(GameDate date) {
  return chandlerActApplies(date)
      ? 'Section 64(a)(2)'
      : 'Section 64(b)';
}

/// The morning the wage priority's clause took its amended
/// text: July 30, 1956, the Act of that date (70 Stat. 725)
/// re-enacting Section 64(a)(2) as "wages and commissions"
/// and widening the covered class once more at its salesman
/// edge, adding the independent-contractor sentence for
/// traveling and city salesmen (Decision 117, Dec 14,
/// 2026). The amendment applies to proceedings commenced on
/// or after that date; it moved neither the amount, nor the
/// period, nor the rank — for the house's own brokers the
/// widening changes nothing, exactly as the 1938 widening
/// changed nothing — so at this one choice point only the
/// clause's words key on the date, and the figure above
/// does not move.
const GameDate kWagePriorityAmendedFrom = GameDate(
  year: 1956,
  month: 7,
  day: 30,
);

/// Whether a judgment morning stands under the amended
/// clause: on or after July 30, 1956.
bool wagePriorityAmendedApplies(GameDate date) {
  return date.compareTo(kWagePriorityAmendedFrom) >= 0;
}

/// The wage priority's clause as a judgment's morning reads
/// it (Decision 117): 'wages' before the amendment, 'wages
/// and commissions' from July 30, 1956 — the words the
/// judgment's terms state, keyed at this one point beside
/// the Chandler Act's.
String bankruptcyWagePriorityClause(GameDate date) {
  return wagePriorityAmendedApplies(date)
      ? 'wages and commissions'
      : 'wages';
}

/// Whether a judgment's customers stand under Section
/// 60(e)'s form (the section 60(e) ruling, Dec 13, 2026):
/// from September 22, 1938, the customers of a failed stock
/// broker stand as one class upon a single and separate
/// fund, sharing ratably on their net equities as of the
/// bankruptcy date, their identified property reclaimable
/// outright. Decision 98's wall stands as built — no client
/// holding enters the firm's liquidation and no client
/// takes a ratable loss in this game — so the form changes
/// the terms' language and legal shape only, and no figure
/// moves at the line.
bool customerFundFormApplies(GameDate date) {
  return chandlerActApplies(date);
}

// ---------------------------------------------------------------------------
// THE CAPITAL TEST (Decision 109, Dec 13, 2026): from
// January 1, 1943, a broker or dealer shall not permit his
// aggregate indebtedness to exceed 2,000 percent of his net
// capital — Rule X-15C3-1, adopted October 27, 1942, its
// operation delayed by its own paragraph (c) to not earlier
// than January 1, 1943. The breach surfaces at a computation
// point — the annual report computation of Rule X-17A-5 —
// not at a missed settlement, and the era's rule carries no
// cure window: a computation that fails is a judgment.
// ---------------------------------------------------------------------------

/// The first morning the capital test is judged: January 1,
/// 1943 (Decision 109).
const GameDate kCapitalTestFrom = GameDate(year: 1943, month: 1, day: 1);

// ---------------------------------------------------------------------------
// THE CORPORATE FORM (Decision 116, Dec 14, 2026): from
// 1953 the Exchange admits corporations as member firms,
// and the house may take the form — a private corporation
// only, no public stock (public ownership stands in 1970,
// in Era 4). The election is announced in the deck on its
// own morning under Decision 42 and stands open from that
// morning until the house takes it or declines it; a
// decline stands for the rest of the era. If the house
// incorporates, later settlements on either test run
// against the corporation's own capital and assets and stop
// there — the dynasty's outside wealth is no longer the
// backstop — and the build settles the shortfall's
// consequence in that direction: a judged corporation does
// not carry on, because there is nothing behind the
// corporation to carry the reduced firm forward; the
// corporation is wound up at the settlement and the book
// closes on the Begin Again road, the dynasty's record
// taking the closing and no more. No figure is tuned for
// the form's sake — the consequence stands in the roads
// themselves; the direction is the ruling's, documented
// here.
// ---------------------------------------------------------------------------

/// The morning the corporate form first stands offered: the
/// deck's announcement morning, June 27, 1953 — the month
/// of the first admission (Woodcock, Hess & Co., Inc.,
/// June 1953).
const GameDate kIncorporationOfferFrom = GameDate(
  year: 1953,
  month: 6,
  day: 27,
);

/// Whether the incorporation election stands open to the
/// firm on [date]: the offer morning has come, and the
/// house has neither taken the form nor declined it.
bool incorporationOfferStanding(BankruptcyState state, GameDate date) {
  return date.compareTo(kIncorporationOfferFrom) >= 0 &&
      state.incorporatedOn == null &&
      !state.incorporationDeclined;
}

/// Whether the Carry On road stands for a judged firm
/// (Decision 116): a partnership carries on as built — the
/// dynasty's continuity stands behind the settlement, as it
/// has since the founding. An incorporated firm does not
/// carry on: a judgment stands only where the firm's owing
/// outruns everything it can raise, and a corporation's
/// settlement stops at the corporation's own capital and
/// assets — there is no backstop behind it to carry the
/// reduced firm forward, so the corporation is wound up at
/// the settlement (its assets realized on the standing
/// terms, the wage priority paid first from what they
/// raise, the rest discharged against the corporation
/// alone) and the book closes on the Begin Again road, the
/// dynasty's exposure ended at the corporation's door. The
/// direction is the ruling's; the figures are the
/// judgment's own, and none is tuned for the form's sake.
bool corporateCarryOnStands(
  BankruptcyState state,
  BankruptcyJudgment judgment,
) {
  return !state.incorporatedOnDate(judgment.judgedOn);
}

// ---------------------------------------------------------------------------
// SIPC (Decision 127, Dec 14, 2026): the Securities
// Investor Protection Act of 1970, Public Law 91-598,
// enacted December 30, 1970, created the Securities
// Investor Protection Corporation, standing behind customer
// property at a failed firm with advances of its own funds
// to $50,000 per customer, of which not more than $20,000
// for cash — the enacted figures, unamended through 1974.
// Gregory rules: SIPC stands as LANGUAGE AND ANNOUNCEMENT
// ONLY. The Act is announced in the news deck at its date
// (another build's file), and from December 30, 1970 the
// settlement terms name the Corporation and its enacted
// figures at full strength, in the terms' own voice below.
// NO SETTLEMENT FIGURE MOVES: the statute advances only
// the excess of a customer's net equity over the ratable
// share of customer property, and Decision 98's wall keeps
// that property whole at every settlement in every era, so
// the excess stands at zero for every customer at every
// failure — the game granted its customers in 1926, by
// decision, a wholeness the era's customers only received
// an insurer behind in 1970. No shortfall is commissioned
// against Decision 98, no per-customer net-equity ledger is
// built, and Decision 98's wall stands untouched.
// ---------------------------------------------------------------------------

/// The morning the Securities Investor Protection Act
/// stands enacted: December 30, 1970 (Public Law 91-598,
/// 84 Stat. 1636).
const GameDate kSipcActFrom = GameDate(year: 1970, month: 12, day: 30);

/// The Act's enacted limit of advances, per customer, in
/// cents: $50,000 (Public Law 91-598, Section 6(f)(1)(A)).
/// A terms figure, named at full enacted strength; no
/// settlement pays it, for the reason stated above.
const int kSipcLimitPerCustomerCents = 5000000;

/// Of that limit, the most that may answer for cash, in
/// cents: $20,000, as enacted, unamended through 1974 (its
/// next move, to $40,000, stands in 1978, in Era 5).
const int kSipcCashLimitPerCustomerCents = 2000000;

/// Whether a judgment morning stands under the Act: on or
/// after December 30, 1970.
bool sipcApplies(GameDate date) {
  return date.compareTo(kSipcActFrom) >= 0;
}

/// The Act's place in a settlement's terms, in the terms'
/// own voice (Decision 127): stated where the judgment's
/// morning stands under the Act, and empty before it — a
/// pre-1971 settlement is given no insurer the era did not
/// have. The sentence names the Corporation, the Act, and
/// the enacted figures at full strength, and carries the
/// documented reason no figure moves with it.
String bankruptcySipcSentence(GameDate date) {
  if (!sipcApplies(date)) {
    return '';
  }
  return 'From December 30, 1970 the failure of a member '
      'house stands as a liquidation under the Securities '
      'Investor Protection Act of 1970 (Public Law 91-598): '
      'the customer fund stands first, as it has since '
      '1938, and the Securities Investor Protection '
      'Corporation stands behind the fund with advances of '
      'its own to \$50,000 for each customer, of which not '
      'more than \$20,000 may answer for cash, from a fund '
      'the assessments of the member houses build to '
      '\$150,000,000 with a line of \$1,000,000,000 through '
      'the Commission from the Treasury behind it. The '
      'Corporation advances only what a customer\u2019s net '
      'equity stands beyond that customer\u2019s ratable '
      'share of the customer property — and the wall of '
      'this house keeps that property whole, as it has '
      'always stood, so the share stands whole and the '
      'advance the Act answers stands at nothing: the '
      'Act\u2019s protection is named here at its full '
      'enacted strength, and no figure of this settlement '
      'moves for it. ';
}

// ---------------------------------------------------------------------------
// THE PUBLIC FORM (Decision 126, Dec 14, 2026): in 1970
// the Exchange admitted publicly held corporations as
// member firms — it acted in March and June of that year,
// on the demonstrated need of additional capital; no
// single operative day stands in the record, and the
// honest keying is the year 1970 — and Decision 116's
// election widens: a house that has incorporated may elect
// the public form, its own stock sold to the public, or
// hold the private form, and a house still in partnership
// takes the widened election as it stands when it
// incorporates, the public form offered beside the private
// at the same seat. The public offering runs on the
// venture desk's forms turned inward (Decisions 49, 75,
// and 76: a dated offer, a stated ticket taken whole or
// passed, staged outcomes on the record's dates, firm
// capital only) — the house's own offering carried the way
// the desk carries an offering, the firm standing where an
// issuer stands, its election taken at the Fixture Catalog
// page where the private election stands. The era's own
// picture of the form stands in the research: Donaldson,
// Lufkin & Jenrette first in 1970, about $11 million raised
// at $15 a share; Merrill Lynch at full scale on June 23,
// 1971, four million shares at $28, half sold by the
// company and half by stockholders; Reynolds Securities
// and Bache & Co. in 1971 — a small first wave, its
// proceeds split by kind, primary shares putting new money
// into the house's capital permanently and secondary shares
// paying the selling owners and never touching the house.
// EVERY FIGURE OF THE GAME'S OWN OFFERING IS TUNING, in the
// TUNING block below: the record carries how the era's
// houses used the admission, and no offering figure of the
// game's own house stands in any source. A public
// corporation's later settlements run against the
// corporation alone, exactly as the private form's do
// (corporateCarryOnStands reads the incorporation, not the
// form's publicity): the outside stockholders are owners,
// not creditors, and at a failure their loss stands in
// their stock.
// ---------------------------------------------------------------------------

/// The year the public form first stands offered: 1970.
/// The Exchange acted in March and June of that year and no
/// source consulted carries a single operative day, so the
/// offer keys on the year's first morning, stated here so
/// the build does not have to guess it.
const GameDate kPublicFormOfferFrom = GameDate(year: 1970, month: 1, day: 1);

// ---------------------------------------------------------------------------
// TUNING — the public offering's figures (Decision 126:
// every figure of the offering is TUNING, labeled as such).
// ---------------------------------------------------------------------------

/// TUNING: the share of the house the offering sells, in
/// percent of the whole. The era's pattern is a minority
/// sold and the founders left the largest single holders
/// (the DLJ record); no figure for the game's own house
/// stands in any source.
const int kPublicOfferingPercentSold = 25;

/// TUNING: of the shares sold, the share that are PRIMARY
/// — new shares whose proceeds enter the firm's capital —
/// in percent. Merrill's offering of June 23, 1971 split
/// evenly, half sold by the company and half by
/// stockholders; the even split is the era's complete
/// picture, carried here as the desk's tuning form. The
/// secondary proceeds go to the selling owners and never
/// touch the house.
const int kPublicOfferingPrimaryPercent = 50;

/// TUNING: the offering's price, as a share of the house's
/// standing value on the offering morning — the mark the
/// market sets on the house, read at nine tenths of its
/// standing value in the settlement's own sacrifice
/// proportion (Decision 104's figure, borrowed for the
/// offering and labeled tuning here): the public mark cuts
/// both ways, as DLJ's fall from $15 to $1.75 records, and
/// no offering price for the game's own house stands in
/// any source.
const int kPublicOfferingPriceNumerator = 9;
const int kPublicOfferingPriceDenominator = 10;

/// The offering's whole proceeds, in cents, on a standing
/// value for the house: the TUNING share sold, at the
/// TUNING offering price. The one computation both the
/// panel's statement and the offering itself read.
int publicOfferingProceedsCents(int houseValueCents) {
  final int marked = (houseValueCents * kPublicOfferingPriceNumerator +
          kPublicOfferingPriceDenominator ~/ 2) ~/
      kPublicOfferingPriceDenominator;
  return marked * kPublicOfferingPercentSold ~/ 100;
}

/// Of the offering's proceeds, the primary part, in cents:
/// the new capital that enters the firm. The rest is the
/// secondary part, paid to the selling owners.
int publicOfferingPrimaryCents(int proceedsCents) {
  return proceedsCents * kPublicOfferingPrimaryPercent ~/ 100;
}

/// Whether the public form's election stands open to the
/// firm on [date] (Decision 126): the admission's year has
/// come, the house stands incorporated (the public form
/// presupposes the corporate form — only a corporation has
/// stock to sell), and the house has neither taken the
/// public form nor declined it. A house still in
/// partnership meets this election as it stands when it
/// incorporates: the panel offers the public form beside
/// the private at that taking (lib/house.dart).
bool publicFormOfferStanding(BankruptcyState state, GameDate date) {
  return date.compareTo(kPublicFormOfferFrom) >= 0 &&
      state.incorporatedOn != null &&
      state.publicFormOn == null &&
      !state.publicFormDeclined;
}

/// Whether the house stands in the public form on [date]:
/// it took the form, and the morning stands on or after
/// the taking.
bool publicFormOnDate(BankruptcyState state, GameDate date) {
  return state.publicFormOn != null &&
      date.compareTo(state.publicFormOn!) >= 0;
}

/// The test's ceiling, in percent: aggregate indebtedness
/// shall not exceed 2,000 percent of net capital (Rule
/// X-15C3-1).
const int kCapitalTestMaxIndebtednessPercent = 2000;

/// The road a judged firm took, in the record's own words:
/// the dynasty carries on under its name, reduced — or the
/// old book closes and a new one opens at the era's start.
enum BankruptcyRoad {
  carryOn('carryOn'),
  beginAgain('beginAgain');

  const BankruptcyRoad(this.storageName);

  /// The value written in the state file and the Legacy
  /// record.
  final String storageName;

  static BankruptcyRoad fromStorageName(String name) {
    for (final BankruptcyRoad road in BankruptcyRoad.values) {
      if (road.storageName == name) {
        return road;
      }
    }
    throw FormatException('Unknown bankruptcy road: $name');
  }
}

/// One standing judgment of bankruptcy: the facts of the
/// house as the settlement left them on the morning of the
/// judgment — the cash gone, the payroll owing in its two
/// parts, and the value of everything else the firm could
/// raise. The screen (Mockup 18) states these figures; the
/// record keeps them so the statement survives the save.
class BankruptcyJudgment {
  const BankruptcyJudgment({
    required this.judgedOn,
    required this.cashCents,
    required this.holdingsValueCents,
    required this.salaryOwedCents,
    required this.shareOwedCents,
    this.capitalTest = false,
    this.indebtednessCents = 0,
    this.netCapitalCents = 0,
  });

  /// The morning the judgment landed: a step settlement's
  /// own morning, never a moment mid-action.
  final GameDate judgedOn;

  /// The firm's cash on that morning, in cents: the
  /// settlement paid what it covered before the judgment
  /// was read, so a standing judgment's cash is the
  /// settlement's remainder.
  final int cashCents;

  /// The firm's own holdings at that morning's prices,
  /// read at their sacrifice realization (Decision 104),
  /// in cents: with the cash, everything the firm can
  /// raise.
  final int holdingsValueCents;

  /// The payroll salary standing owing, in cents.
  final int salaryOwedCents;

  /// The payroll commission share standing owing, in cents.
  final int shareOwedCents;

  /// Whether this judgment stands on the capital test
  /// (Decision 109) rather than the payroll's payment test:
  /// the computation of an annual report morning found the
  /// firm's aggregate indebtedness beyond 2,000 percent of
  /// its net capital. A judgment of the standing form reads
  /// false, and every record written before the test was
  /// armed reads false with it.
  final bool capitalTest;

  /// The aggregate indebtedness the failing computation
  /// read, in cents (the capital test's TUNING mapping,
  /// stated at its computation in lib/bankruptcy.dart).
  /// Zero on a judgment of the standing form.
  final int indebtednessCents;

  /// The net capital the failing computation read, in cents:
  /// the firm's cash and its own holdings at the morning's
  /// prices, less its aggregate indebtedness, the rule's
  /// exclusions observed (no fixture, no seat, stands in
  /// it). Zero on a judgment of the standing form.
  final int netCapitalCents;

  /// All that stands owing to the brokers, in cents.
  int get totalOwedCents => salaryOwedCents + shareOwedCents;

  /// Everything the firm can raise, in cents: its cash and
  /// the value of its holdings together — the mockup's own
  /// measure of the moment.
  int get raisableCents => cashCents + holdingsValueCents;

  /// The obligations less everything the firm can raise:
  /// the shortfall the judgment stands on. A judgment is
  /// only recorded where this stands above zero.
  int get shortfallCents => totalOwedCents - raisableCents;

  factory BankruptcyJudgment.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'BankruptcyJudgment');
    return BankruptcyJudgment(
      judgedOn: GameDate.fromJson(map['judgedOn']),
      cashCents: asInt(map['cashCents'], 'cashCents'),
      holdingsValueCents:
          asInt(map['holdingsValueCents'], 'holdingsValueCents'),
      salaryOwedCents: asInt(map['salaryOwedCents'], 'salaryOwedCents'),
      shareOwedCents: asInt(map['shareOwedCents'], 'shareOwedCents'),
      capitalTest: map['capitalTest'] == true,
      indebtednessCents: map['indebtednessCents'] is int
          ? map['indebtednessCents'] as int
          : 0,
      netCapitalCents: map['netCapitalCents'] is int
          ? map['netCapitalCents'] as int
          : 0,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'cashCents': cashCents,
        if (capitalTest) 'capitalTest': true,
        'holdingsValueCents': holdingsValueCents,
        if (indebtednessCents != 0)
          'indebtednessCents': indebtednessCents,
        'judgedOn': judgedOn.toJson(),
        if (netCapitalCents != 0) 'netCapitalCents': netCapitalCents,
        'salaryOwedCents': salaryOwedCents,
        'shareOwedCents': shareOwedCents,
      };

  @override
  bool operator ==(Object other) =>
      other is BankruptcyJudgment &&
      other.judgedOn == judgedOn &&
      other.cashCents == cashCents &&
      other.holdingsValueCents == holdingsValueCents &&
      other.salaryOwedCents == salaryOwedCents &&
      other.shareOwedCents == shareOwedCents &&
      other.capitalTest == capitalTest &&
      other.indebtednessCents == indebtednessCents &&
      other.netCapitalCents == netCapitalCents;

  @override
  int get hashCode => Object.hash(
        judgedOn,
        cashCents,
        holdingsValueCents,
        salaryOwedCents,
        shareOwedCents,
        capitalTest,
        indebtednessCents,
        netCapitalCents,
      );
}

/// One resolved judgment: the judgment the firm faced, the
/// morning it chose, and the road it took — the firm's own
/// record of its fall, kept for the length of the book. A
/// firm that carried on carries its events here; a firm that
/// began again leaves its event in the Legacy record
/// instead, its own book closing with it.
class BankruptcyEvent {
  const BankruptcyEvent({
    required this.judgment,
    required this.resolvedOn,
    required this.road,
  });

  /// The judgment as it stood when the choice was made.
  final BankruptcyJudgment judgment;

  /// The morning the player chose the road.
  final GameDate resolvedOn;

  /// The road taken.
  final BankruptcyRoad road;

  factory BankruptcyEvent.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'BankruptcyEvent');
    return BankruptcyEvent(
      judgment: BankruptcyJudgment.fromJson(map['judgment']),
      resolvedOn: GameDate.fromJson(map['resolvedOn']),
      road: BankruptcyRoad.fromStorageName(
        asString(map['road'], 'road'),
      ),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'judgment': judgment.toJson(),
        'resolvedOn': resolvedOn.toJson(),
        'road': road.storageName,
      };

  @override
  bool operator ==(Object other) =>
      other is BankruptcyEvent &&
      other.judgment == judgment &&
      other.resolvedOn == resolvedOn &&
      other.road == road;

  @override
  int get hashCode => Object.hash(judgment, resolvedOn, road);
}

/// One firm's whole bankruptcy record: the watch on an
/// owing that stands unpaid, the judgment awaiting the
/// player's choice where one stands, and the resolved
/// failures the firm carries.
class BankruptcyState {
  BankruptcyState({
    this.owingWatchSince,
    this.owingWatchSettledThrough,
    this.pendingJudgment,
    this.capitalTestLastComputedYear = 0,
    this.incorporatedOn,
    this.incorporationDeclined = false,
    this.publicFormOn,
    this.publicFormDeclined = false,
    this.offeringProceedsCents = 0,
    this.offeringPrimaryCents = 0,
    List<BankruptcyEvent>? events,
  }) : events = events ?? <BankruptcyEvent>[];

  /// The morning the watch began: the first settlement that
  /// left a payroll owing standing that the firm could not
  /// raise. TUNING, with the draft terms above: an owing
  /// becomes a judgment only when it has stood unpayable
  /// through one further payroll settlement — a short
  /// payroll is a stated, carried state of the house (the
  /// house economics build), and the judgment is for the
  /// owing that does not clear. Null while no watch stands.
  GameDate? owingWatchSince;

  /// The payroll anchor (the household's own lastSettledOn)
  /// as it stood when the watch began: the judgment reads a
  /// later settlement by this anchor having advanced.
  GameDate? owingWatchSettledThrough;

  /// The judgment standing awaiting the player's choice,
  /// where one stands. While it stands, the firm takes no
  /// further step: the choice is the only way forward.
  BankruptcyJudgment? pendingJudgment;

  /// The last year whose annual report computation has run
  /// the capital test (Decision 109): the computation stands
  /// once a year, on the first morning the clock stands in
  /// the new year, from 1943. Zero where no computation has
  /// run — every record written before the test was armed
  /// reads zero, and computes at its next January.
  int capitalTestLastComputedYear;

  /// The morning the house took the corporate form
  /// (Decision 116), where it has: from June 1953 the
  /// Exchange admits member corporations, and the house may
  /// elect the form — a private corporation, no public
  /// stock. Null on every firm that stands in the
  /// partnership form, which is every record written before
  /// the election was built and every firm that has not
  /// taken it.
  GameDate? incorporatedOn;

  /// Whether the house has declined the corporate form
  /// (Decision 116): a decline stands for the rest of the
  /// era, the partnership form and its unlimited liability
  /// standing as built. False where the election has not
  /// been made — and on every record written before it.
  bool incorporationDeclined;

  /// Whether the house stands incorporated on [date]: it
  /// took the form, and the morning stands on or after the
  /// taking.
  bool incorporatedOnDate(GameDate date) {
    return incorporatedOn != null && date.compareTo(incorporatedOn!) >= 0;
  }

  /// The morning the house took the PUBLIC form (Decision
  /// 126), where it has: from 1970 an incorporated house may
  /// sell its own stock to the public, and this is the
  /// morning its offering stood. Null on every house that
  /// stands private or in partnership, which is every
  /// record written before the widening was built.
  GameDate? publicFormOn;

  /// Whether the house has declined the public form
  /// (Decision 126): a decline stands, the private form
  /// standing as elected, exactly as a decline of the
  /// corporate form stands under Decision 116. False where
  /// the widened election has not been made.
  bool publicFormDeclined;

  /// The whole proceeds of the house's public offering, in
  /// cents, where one stood (Decision 126, TUNING figures
  /// all): the offering's own record, stated on the catalog
  /// page after the taking. Zero where no offering stood.
  int offeringProceedsCents;

  /// Of those proceeds, the primary part that entered the
  /// firm's capital, in cents; the rest went to the selling
  /// owners and never touched the house. Zero where no
  /// offering stood.
  int offeringPrimaryCents;

  /// The resolved failures, in the order they fell.
  final List<BankruptcyEvent> events;

  /// Whether the firm carries a bankruptcy in its record —
  /// the stain Decision 85 reads: a resolved failure, or a
  /// judgment standing now.
  bool get hasStain => events.isNotEmpty || pendingJudgment != null;

  /// The most recent resolved failure, where one stands.
  BankruptcyEvent? get lastEvent =>
      events.isEmpty ? null : events[events.length - 1];

  factory BankruptcyState.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'BankruptcyState');
    return BankruptcyState(
      owingWatchSince: map['owingWatchSince'] == null
          ? null
          : GameDate.fromJson(map['owingWatchSince']),
      owingWatchSettledThrough: map['owingWatchSettledThrough'] == null
          ? null
          : GameDate.fromJson(map['owingWatchSettledThrough']),
      pendingJudgment: map['pendingJudgment'] == null
          ? null
          : BankruptcyJudgment.fromJson(map['pendingJudgment']),
      capitalTestLastComputedYear:
          map['capitalTestLastComputedYear'] is int
          ? map['capitalTestLastComputedYear'] as int
          : 0,
      incorporatedOn: map['incorporatedOn'] == null
          ? null
          : GameDate.fromJson(map['incorporatedOn']),
      incorporationDeclined: map['incorporationDeclined'] == true,
      publicFormOn: map['publicFormOn'] == null
          ? null
          : GameDate.fromJson(map['publicFormOn']),
      publicFormDeclined: map['publicFormDeclined'] == true,
      offeringProceedsCents: map['offeringProceedsCents'] is int
          ? map['offeringProceedsCents'] as int
          : 0,
      offeringPrimaryCents: map['offeringPrimaryCents'] is int
          ? map['offeringPrimaryCents'] as int
          : 0,
      events: <BankruptcyEvent>[
        for (final Object? entry in asArray(map['events'], 'events'))
          BankruptcyEvent.fromJson(entry),
      ],
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        if (capitalTestLastComputedYear != 0)
          'capitalTestLastComputedYear': capitalTestLastComputedYear,
        'events': <Object?>[
          for (final BankruptcyEvent event in events) event.toJson(),
        ],
        if (owingWatchSettledThrough != null)
          'owingWatchSettledThrough': owingWatchSettledThrough!.toJson(),
        if (owingWatchSince != null)
          'owingWatchSince': owingWatchSince!.toJson(),
        if (pendingJudgment != null)
          'pendingJudgment': pendingJudgment!.toJson(),
        if (incorporatedOn != null)
          'incorporatedOn': incorporatedOn!.toJson(),
        if (incorporationDeclined) 'incorporationDeclined': true,
        if (publicFormOn != null) 'publicFormOn': publicFormOn!.toJson(),
        if (publicFormDeclined) 'publicFormDeclined': true,
        if (offeringProceedsCents != 0)
          'offeringProceedsCents': offeringProceedsCents,
        if (offeringPrimaryCents != 0)
          'offeringPrimaryCents': offeringPrimaryCents,
      };

  /// The canonical byte form of this record: the encoding
  /// the store writes, identical for identical records.
  String encodeCanonical() => canonicalJsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is BankruptcyState &&
      other.owingWatchSince == owingWatchSince &&
      other.owingWatchSettledThrough == owingWatchSettledThrough &&
      other.pendingJudgment == pendingJudgment &&
      other.capitalTestLastComputedYear == capitalTestLastComputedYear &&
      other.incorporatedOn == incorporatedOn &&
      other.incorporationDeclined == incorporationDeclined &&
      other.publicFormOn == publicFormOn &&
      other.publicFormDeclined == publicFormDeclined &&
      other.offeringProceedsCents == offeringProceedsCents &&
      other.offeringPrimaryCents == offeringPrimaryCents &&
      _bankruptcyEventsEqual(other.events, events);

  @override
  int get hashCode => Object.hash(
        owingWatchSince,
        owingWatchSettledThrough,
        pendingJudgment,
        capitalTestLastComputedYear,
        incorporatedOn,
        incorporationDeclined,
        publicFormOn,
        publicFormDeclined,
        offeringProceedsCents,
        offeringPrimaryCents,
        Object.hashAll(events),
      );
}

bool _bankruptcyEventsEqual(List<BankruptcyEvent> a, List<BankruptcyEvent> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

/// One closed book in the dynasty's Legacy record: the firm
/// as it stood when its book closed at a bankruptcy — the
/// name that carries over, the broker who headed it, the
/// difficulty it was founded under, the morning its book
/// opened, the morning it closed, the road its closing took,
/// and the morning the new book opened in its place.
class LegacyEntry {
  const LegacyEntry({
    required this.firmName,
    required this.headBrokerName,
    required this.difficulty,
    required this.openedOn,
    required this.closedOn,
    required this.road,
    required this.restartedOn,
  });

  /// The firm's name: the name over the door, which the new
  /// book carries over (Mockup 18).
  final String firmName;

  /// The head broker who headed the closed book.
  final String headBrokerName;

  /// The difficulty the closed book was founded under, by
  /// its engine name.
  final String difficulty;

  /// The morning the closed book opened.
  final GameDate openedOn;

  /// The morning the book closed: the judgment's own
  /// morning.
  final GameDate closedOn;

  /// The road the closing took: in this build, a book only
  /// closes by beginning again.
  final BankruptcyRoad road;

  /// The morning the new book opened in its place: the
  /// era's start, the checkpoint of Decision 8.
  final GameDate restartedOn;

  factory LegacyEntry.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'LegacyEntry');
    return LegacyEntry(
      firmName: asString(map['firmName'], 'firmName'),
      headBrokerName: asString(map['headBrokerName'], 'headBrokerName'),
      difficulty: asString(map['difficulty'], 'difficulty'),
      openedOn: GameDate.fromJson(map['openedOn']),
      closedOn: GameDate.fromJson(map['closedOn']),
      road: BankruptcyRoad.fromStorageName(
        asString(map['road'], 'road'),
      ),
      restartedOn: GameDate.fromJson(map['restartedOn']),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'closedOn': closedOn.toJson(),
        'difficulty': difficulty,
        'firmName': firmName,
        'headBrokerName': headBrokerName,
        'openedOn': openedOn.toJson(),
        'restartedOn': restartedOn.toJson(),
        'road': road.storageName,
      };

  @override
  bool operator ==(Object other) =>
      other is LegacyEntry &&
      other.firmName == firmName &&
      other.headBrokerName == headBrokerName &&
      other.difficulty == difficulty &&
      other.openedOn == openedOn &&
      other.closedOn == closedOn &&
      other.road == road &&
      other.restartedOn == restartedOn;

  @override
  int get hashCode => Object.hash(
        firmName,
        headBrokerName,
        difficulty,
        openedOn,
        closedOn,
        road,
        restartedOn,
      );
}

/// The dynasty's Legacy record: every book the dynasty has
/// closed, in the order they closed. The record the Legacy
/// screen (Mockup 12) will read when it builds; in this
/// build it is written at each closing and read by the
/// assistant, whose memory is the firm's (Decision 97).
class LegacyRecord {
  LegacyRecord({List<LegacyEntry>? entries})
      : entries = entries ?? <LegacyEntry>[];

  /// The closed books, in the order they closed.
  final List<LegacyEntry> entries;

  /// The most recent closing that stands under one firm's
  /// name, where one stands: the name is the link the record
  /// carries, the name over the door being the thing that
  /// carries over from a closed book to its successor.
  LegacyEntry? lastClosingForName(String firmName) {
    for (int i = entries.length - 1; i >= 0; i--) {
      if (entries[i].firmName == firmName) {
        return entries[i];
      }
    }
    return null;
  }

  factory LegacyRecord.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'LegacyRecord');
    return LegacyRecord(
      entries: <LegacyEntry>[
        for (final Object? entry in asArray(map['entries'], 'entries'))
          LegacyEntry.fromJson(entry),
      ],
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'entries': <Object?>[
          for (final LegacyEntry entry in entries) entry.toJson(),
        ],
      };

  /// The canonical byte form of this record.
  String encodeCanonical() => canonicalJsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is LegacyRecord && _legacyEntriesEqual(other.entries, entries);

  @override
  int get hashCode => Object.hashAll(entries);
}

bool _legacyEntriesEqual(List<LegacyEntry> a, List<LegacyEntry> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}
