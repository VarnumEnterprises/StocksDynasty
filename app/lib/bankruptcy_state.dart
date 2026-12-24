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

/// The wage priority's standing window, in weekly paydays
/// (Decision 105): the era's statute counts the wages of
/// the three months before the failure, and the game's
/// payroll runs on weekly paydays — thirteen of them make
/// the window. Decision 129's ninety-day period holds the
/// same thirteen paydays. Decision 152's one hundred
/// eighty days, from April 20, 2005, hold twenty-six, and
/// the count keys at [bankruptcyPriorityWindowWeeks] on
/// that morning. How the standing owing is read against
/// the window stands in lib/bankruptcy.dart, at the
/// claim's computation.
const int kBankruptcyPriorityWindowWeeks = 13;

/// The wage priority's window in weekly paydays on a
/// judgment morning (Decisions 105, 129, and 152): the
/// three-month and ninety-day windows hold thirteen
/// weekly paydays; the one-hundred-eighty-day window
/// from April 20, 2005 holds twenty-six. The count keys
/// here, at this one choice point, beside the window's
/// words below.
int bankruptcyPriorityWindowWeeks(GameDate date) {
  return date.compareTo(kWagePriority2005From) >= 0
      ? 26
      : kBankruptcyPriorityWindowWeeks;
}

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
/// The morning the wage priority took its Era 5 form:
/// October 1, 1979, the effective date of the Bankruptcy
/// Reform Act of 1978 (Decision 129, Dec 14, 2026).
/// Section 507(a)(3) carries the priority at $2,000, the
/// period reads ninety days before the filing or the
/// cessation of business, whichever first, and the rank
/// steps down from the second place to the third. The
/// cap, the citation, the window, and the rank all key on
/// this one morning, at the choice points beside this one.
const GameDate kWagePriorityReformFrom = GameDate(
  year: 1979,
  month: 10,
  day: 1,
);

/// Whether a judgment morning stands under the reformed
/// priority: on or after October 1, 1979.
bool wagePriorityReformApplies(GameDate date) {
  return date.compareTo(kWagePriorityReformFrom) >= 0;
}

/// The morning the wage priority's cap took its Era 6
/// first keying: October 22, 1994, the Bankruptcy Reform
/// Act of 1994 (Public Law 103-394, Section 207) rewriting
/// Section 507(a)(3) generally and raising the cap to
/// $4,000 for cases commenced on or after that day
/// (Decision 142, Dec 16, 2026). The period stands at
/// ninety days and the rank at third; the Act's widening
/// of the class to independent-contractor sales
/// commissions under paragraph (a)(3)(B) is recorded in
/// the brief — the game's brokers stand inside the
/// priority before and after, and no such claimant is
/// designed, so no figure keys on the widening.
const GameDate kWagePriority1994From = GameDate(
  year: 1994,
  month: 10,
  day: 22,
);

/// The morning the wage priority's cap took its Era 6
/// second keying: April 1, 1998, the first triennial
/// adjustment under Section 104(b), raising the cap to
/// $4,300 — read directly from the Judicial Conference
/// notice (63 Federal Register 7179, February 12, 1998),
/// not computed (Decision 142).
const GameDate kWagePriority1998From = GameDate(
  year: 1998,
  month: 4,
  day: 1,
);

/// The morning the wage priority's cap took its Era 7
/// first keying: April 1, 2001, the Section 104(b)
/// triennial adjustment raising the cap to $4,650 (66
/// Federal Register 10910, February 22, 2001), read from
/// the notice and not computed (Decision 152).
const GameDate kWagePriority2001From = GameDate(
  year: 2001,
  month: 4,
  day: 1,
);

/// The morning the wage priority's cap took its Era 7
/// second keying: April 1, 2004, the Section 104(b)
/// triennial adjustment raising the cap to $4,925 (69
/// Federal Register 8482, February 23, 2004), read from
/// the notice and not computed (Decision 152).
const GameDate kWagePriority2004From = GameDate(
  year: 2004,
  month: 4,
  day: 1,
);

/// The morning the wage priority's cap and period took
/// their Era 7 third keying: April 20, 2005, the
/// Bankruptcy Abuse Prevention and Consumer Protection
/// Act of 2005 (Public Law 109-8), Section 1401 raising
/// the cap to $10,000 and lengthening the period to one
/// hundred eighty days, each keyed by Section 1406 to
/// cases commenced on or after the date of enactment
/// (Decision 152). The priority's rank does NOT move on
/// this morning: it steps from third to fourth only on
/// October 17, 2005, at [kWagePriorityRank2005From]
/// below, so the window between the two mornings stands
/// at $10,000 and one hundred eighty days in the third
/// rank — the split keying the research states and the
/// ruling confirms.
const GameDate kWagePriority2005From = GameDate(
  year: 2005,
  month: 4,
  day: 20,
);

/// The morning the wage priority's rank took its Era 7
/// keying: October 17, 2005, the general effective date
/// of the 2005 Act under its Section 1501, on which
/// Section 212's renumbering of the wage priority from
/// Section 507(a)(3) to Section 507(a)(4) — third in the
/// order to fourth — took effect (Decision 152). The
/// cap and the period keyed six months earlier, on
/// April 20, 2005, and do not move here.
const GameDate kWagePriorityRank2005From = GameDate(
  year: 2005,
  month: 10,
  day: 17,
);

/// The morning the wage priority's cap took its Era 7
/// fourth keying: April 1, 2007, the Section 104(b)
/// triennial adjustment raising the cap to $10,950 (72
/// Federal Register 7082, February 14, 2007), read from
/// the notice and not computed (Decision 152).
const GameDate kWagePriority2007From = GameDate(
  year: 2007,
  month: 4,
  day: 1,
);

/// The morning the wage priority's cap took its Era 8
/// first keying: April 1, 2010, the triennial adjustment
/// raising the cap to $11,725 (75 Federal Register 8747,
/// February 19, 2010), read from the Judicial
/// Conference's notice and not computed (Decision 163).
/// The era's notices cite the adjustment mechanism as
/// Section 104(a), where the pre-era notices cited
/// Section 104(b) — noted on the record in the Era 8
/// research; the mechanism is the same, and the period
/// stands at one hundred eighty days and the rank at
/// fourth at every date in the era.
const GameDate kWagePriority2010From = GameDate(
  year: 2010,
  month: 4,
  day: 1,
);

/// The morning the wage priority's cap took its Era 8
/// second keying: April 1, 2013, the triennial
/// adjustment raising the cap to $12,475 (78 Federal
/// Register 12089, February 12, 2013), read from the
/// notice and not computed (Decision 163).
const GameDate kWagePriority2013From = GameDate(
  year: 2013,
  month: 4,
  day: 1,
);

/// The morning the wage priority's cap took its Era 8
/// third keying: April 1, 2016, the triennial adjustment
/// raising the cap to $12,850 (81 Federal Register 8748,
/// February 16, 2016), read from the notice and not
/// computed (Decision 163).
const GameDate kWagePriority2016From = GameDate(
  year: 2016,
  month: 4,
  day: 1,
);

/// The morning the wage priority's cap took its Era 8
/// fourth keying: April 1, 2019, the triennial
/// adjustment raising the cap to $13,650 (84 Federal
/// Register 3488, February 5, 2019), read from the
/// notice and not computed (Decision 163).
const GameDate kWagePriority2019From = GameDate(
  year: 2019,
  month: 4,
  day: 1,
);

/// The morning the wage priority's cap took its Era 9
/// first keying: April 1, 2022, the triennial adjustment
/// raising the cap to $15,150 (87 Federal Register 6625,
/// February 4, 2022), read from the notice and not
/// computed (Decision 178).
const GameDate kWagePriority2022From = GameDate(
  year: 2022,
  month: 4,
  day: 1,
);

/// The morning the wage priority's cap took its Era 9
/// second keying: April 1, 2025, the triennial adjustment
/// raising the cap to $17,150 (90 Federal Register 8941,
/// February 19, 2025; the correction at 90 Federal
/// Register 10643 touches no Section 507(a) figure),
/// read from the notice and not computed (Decision 178).
/// $17,150 is the last wage figure the game will ever
/// carry: the mechanism's next interval ends April 1,
/// 2028, outside the span entire.
const GameDate kWagePriority2025From = GameDate(
  year: 2025,
  month: 4,
  day: 1,
);

int bankruptcyWagePriorityCapCents(GameDate date) {
  // Decision 129 (Dec 14, 2026): $600 through September
  // 30, 1979, $2,000 under Section 507(a)(3) from
  // October 1, 1979. Decision 142 (Dec 16, 2026):
  // $4,000 from October 22, 1994, and $4,300 from
  // April 1, 1998. Decision 152 (Dec 17, 2026): $4,650
  // from April 1, 2001, $4,925 from April 1, 2004,
  // $10,000 from April 20, 2005, and $10,950 from
  // April 1, 2007. Decision 163 (Dec 18, 2026):
  // $11,725 from April 1, 2010, $12,475 from April 1,
  // 2013, $12,850 from April 1, 2016, and $13,650 from
  // April 1, 2019. Decision 178 (Dec 18, 2026):
  // $15,150 from April 1, 2022, and $17,150 from
  // April 1, 2025 — every figure keyed at this same
  // one point.
  if (date.compareTo(kWagePriority2025From) >= 0) {
    return 1715000;
  }
  if (date.compareTo(kWagePriority2022From) >= 0) {
    return 1515000;
  }
  if (date.compareTo(kWagePriority2019From) >= 0) {
    return 1365000;
  }
  if (date.compareTo(kWagePriority2016From) >= 0) {
    return 1285000;
  }
  if (date.compareTo(kWagePriority2013From) >= 0) {
    return 1247500;
  }
  if (date.compareTo(kWagePriority2010From) >= 0) {
    return 1172500;
  }
  if (date.compareTo(kWagePriority2007From) >= 0) {
    return 1095000;
  }
  if (date.compareTo(kWagePriority2005From) >= 0) {
    return 1000000;
  }
  if (date.compareTo(kWagePriority2004From) >= 0) {
    return 492500;
  }
  if (date.compareTo(kWagePriority2001From) >= 0) {
    return 465000;
  }
  if (date.compareTo(kWagePriority1998From) >= 0) {
    return 430000;
  }
  if (date.compareTo(kWagePriority1994From) >= 0) {
    return 400000;
  }
  return wagePriorityReformApplies(date) ? 200000 : 60000;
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
  if (date.compareTo(kWagePriorityRank2005From) >= 0) {
    // Decision 152: from October 17, 2005 the priority
    // stands renumbered at Section 507(a)(4) — six
    // months after its cap and period keyed, on the
    // split keying the ruling confirms.
    return 'Section 507(a)(4)';
  }
  if (wagePriorityReformApplies(date)) {
    // Decision 129: from October 1, 1979 the priority
    // stands in the new Code's numbering.
    return 'Section 507(a)(3)';
  }
  return chandlerActApplies(date)
      ? 'Section 64(a)(2)'
      : 'Section 64(b)';
}

/// The wage priority's rank in the order of payment, as a
/// judgment's morning reads it (Decisions 110, 129, and
/// 152): second under the Act, third under the Code from
/// October 1, 1979, and fourth from October 17, 2005
/// only — the April-to-October 2005 window stands in the
/// third rank at the new cap and the new period.
String bankruptcyWagePriorityRank(GameDate date) {
  if (date.compareTo(kWagePriorityRank2005From) >= 0) {
    return 'fourth';
  }
  return wagePriorityReformApplies(date) ? 'third' : 'second';
}

/// The wage priority's window in the terms' own words
/// (Decisions 105, 129, and 152): the last three months
/// under the Act; the last ninety days under the Code
/// from October 1, 1979; the last one hundred eighty
/// days from April 20, 2005. The claim's computation
/// reads the windows onto the weekly cadence at
/// [bankruptcyPriorityWindowWeeks] — thirteen paydays
/// under the first two windows, twenty-six under the
/// third — so the window's words and its count key
/// together, each at its own choice point.
String bankruptcyWagePriorityWindowWords(GameDate date) {
  if (date.compareTo(kWagePriority2005From) >= 0) {
    return 'last one hundred eighty days';
  }
  return wagePriorityReformApplies(date)
      ? 'last ninety days'
      : 'last three months';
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
/// cents, as enacted in 1970: $50,000 (Public Law 91-598,
/// Section 6(f)(1)(A)). A terms figure, named at full
/// enacted strength; no settlement pays it, for the reason
/// stated above. The limits key by date at
/// [sipcLimitPerCustomerCents] below (Decision 134).
const int kSipcLimitPerCustomerCents = 5000000;

/// Of that limit, the most that may answer for cash, in
/// cents, as enacted: $20,000.
const int kSipcCashLimitPerCustomerCents = 2000000;

/// The morning the Act's limits first amended: May 21,
/// 1978 (Public Law 95-283): $100,000 per customer, of
/// which not more than $40,000 may answer for cash
/// (Decision 134's recording).
const GameDate kSipcAmended1978From = GameDate(
  year: 1978,
  month: 5,
  day: 21,
);

/// The morning the Act's limits amended again: October
/// 10, 1980 (Public Law 96-433): $500,000 per customer,
/// of which not more than $100,000 may answer for cash.
const GameDate kSipcAmended1980From = GameDate(
  year: 1980,
  month: 10,
  day: 10,
);

/// The morning the Act's cash figure amended in Era 8:
/// July 22, 2010, the day after the enactment of the
/// Dodd-Frank Act (Public Law 111-203, Section 929H,
/// enacted July 21, 2010, 124 Stat. 1856), which struck
/// the $100,000 cash figure in 15 U.S.C. Section
/// 78fff-3(a)(1) and substituted the standard maximum
/// cash advance amount, $250,000 (Decision 165). The
/// overall $500,000 figure stands unamended entire; the
/// new five-yearly determination machinery produced no
/// further figure inside the era, its 2016
/// determination (Release No. SIPA-174) holding the cash
/// amount at $250,000 from January 1, 2017. The
/// machinery ran twice more in Era 9 and moved no
/// figure (Decision 180): the 2021 determination
/// (Release Nos. SIPA-183 and SIPA-184) held the cash
/// amount at $250,000 from January 1, 2022, where its
/// formula indicated $290,000, and the 2026
/// determination (Release Nos. SIPA-185 and SIPA-186;
/// Board September 18, 2025, filed January 6, 2026)
/// held it at $250,000 from January 1, 2027, where its
/// formula indicated $350,000 — past the century's
/// close, and the last SIPC standing the game will ever
/// name. No keying point stands inside Era 9: $500,000
/// and $250,000 cash at every date of the era.
const GameDate kSipcAmended2010From = GameDate(
  year: 2010,
  month: 7,
  day: 22,
);

/// The Act's limit of advances per customer on a judgment
/// morning, in cents, keyed at this one point: $50,000
/// from December 30, 1970; $100,000 from May 21, 1978;
/// $500,000 from October 10, 1980. The 1980 figure stands
/// unamended through Era 8 entire (Decision 165): the
/// 2010 amendment moved the cash figure only, and no
/// Era 8 keying stands on the overall limit.
int sipcLimitPerCustomerCents(GameDate date) {
  if (date.compareTo(kSipcAmended1980From) >= 0) {
    return 50000000;
  }
  if (date.compareTo(kSipcAmended1978From) >= 0) {
    return 10000000;
  }
  return kSipcLimitPerCustomerCents;
}

/// Of that limit, the most that may answer for cash on a
/// judgment morning, in cents: $20,000; $40,000 from
/// May 21, 1978; $100,000 from October 10, 1980; and
/// $250,000 from July 22, 2010 (Decision 165).
int sipcCashLimitPerCustomerCents(GameDate date) {
  if (date.compareTo(kSipcAmended2010From) >= 0) {
    return 25000000;
  }
  if (date.compareTo(kSipcAmended1980From) >= 0) {
    return 10000000;
  }
  if (date.compareTo(kSipcAmended1978From) >= 0) {
    return 4000000;
  }
  return kSipcCashLimitPerCustomerCents;
}

/// Whether a judgment morning stands under the Act: on or
/// after December 30, 1970.
bool sipcApplies(GameDate date) {
  return date.compareTo(kSipcActFrom) >= 0;
}

/// A whole-dollar figure in the terms' own form, with its
/// thousands commas: the enacted figures the sentence
/// names are all whole dollars, and this file carries no
/// formatter of its own from the room's pages.
String _formatWholeDollars(int cents) {
  final String digits = '${cents ~/ 100}';
  final StringBuffer out = StringBuffer('\$');
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      out.write(',');
    }
    out.write(digits[i]);
  }
  return out.toString();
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
  // The enacted figures key by the judgment's morning
  // (Decision 134's recording): the limits amended on
  // May 21, 1978 (Public Law 95-283) and again on
  // October 10, 1980 (Public Law 96-433), each pair named
  // at full enacted strength between its dates — and
  // the cash figure amended once more on July 22, 2010
  // (Public Law 111-203, Section 929H; Decision 165),
  // the overall limit standing unamended.
  final String limit = _formatWholeDollars(sipcLimitPerCustomerCents(date));
  final String cashLimit =
      _formatWholeDollars(sipcCashLimitPerCustomerCents(date));
  return 'From December 30, 1970 the failure of a member '
      'house stands as a liquidation under the Securities '
      'Investor Protection Act of 1970 (Public Law 91-598): '
      'the customer fund stands first, as it has since '
      '1938, and the Securities Investor Protection '
      'Corporation stands behind the fund with advances of '
      'its own to $limit for each customer, of which not '
      'more than $cashLimit may answer for cash, from a fund '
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
//
// THE STAGED BUILD (Dec 16, 2026): the offering now runs
// as a staged record on the venture book, as the passage
// above scopes — a catalog entry in the firm's own name
// (lib/venture_catalog.dart, synthesized at the taking,
// its record seated for the session and reseated at a
// restoring), the holding carried in the book and shown
// in the Venture Ledger and its feed until it closes, and
// the primary proceeds landing at the offering's closing
// through the venture roads (lib/ventures.dart) rather
// than all at once at the taking. The figures above stand
// as set, TUNING under their labels; nothing of the
// election's seats or of the private and partnership roads
// moved.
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
/// X-15C3-1). The ceiling keys by date at
/// [capitalTestMaxIndebtednessPercent] below (Decision
/// 134): Rule 15c3-1 cut it to 1,500 percent at
/// September 1, 1975.
const int kCapitalTestMaxIndebtednessPercent = 2000;

// ---------------------------------------------------------------------------
// THE CAPITAL TEST REKEYED (Decision 134, Dec 14, 2026):
// the uniform net capital rule, Rule 15c3-1, adopted
// June 26, 1975 (Release No. 34-11497), its computation
// required by January 1, 1976 — the test keys to it at
// September 1, 1975, the rule's own operative morning for
// the game's book. From that morning the ceiling stands
// at 1,500 percent; a house in its first twelve months
// of business stands under 800 percent; and a net
// capital floor of $25,000 stands as a breach of itself.
// The elective alternative standard stands beside the
// basic method: the greater of $100,000 or 4 percent of
// aggregate debit items, the percentage lowered to
// 2 percent effective May 1, 1982, the dollar floor
// unmoved through Era 5. ERA 6 KEYING (Decision 143,
// Dec 16, 2026): the 1992 amendments (Release No.
// 34-31511, effective January 1, 1993) raise both floors
// on Appendix E's phase-in — the alternative floor to
// $250,000 and the carrying house's basic floor to
// $250,000, each in three steps across July 1, 1993,
// January 1, 1994, and July 1, 1994 — keyed at the two
// floors' own choice points below; the percentages stand
// unmoved at every date. The mapping of aggregate debit items onto the
// game's book reads the game's aggregate indebtedness —
// TUNING under this label, the game's book carrying no
// customer debit ledger of the rule's own kind.
// ---------------------------------------------------------------------------

/// The morning the capital test keys to Rule 15c3-1:
/// September 1, 1975 (Decision 134).
const GameDate kCapitalTestRekeyedFrom = GameDate(
  year: 1975,
  month: 9,
  day: 1,
);

/// Whether a computation morning stands under Rule
/// 15c3-1's form: on or after September 1, 1975.
bool capitalTestRekeyedApplies(GameDate date) {
  return date.compareTo(kCapitalTestRekeyedFrom) >= 0;
}

/// The rule a computation morning reads, in the terms'
/// own citation: Rule X-15C3-1 before the rekeying, Rule
/// 15c3-1 from it.
String capitalTestRuleName(GameDate date) {
  return capitalTestRekeyedApplies(date)
      ? 'Rule 15c3-1'
      : 'Rule X-15C3-1';
}

/// The test's ceiling in percent on a computation
/// morning, keyed at this one point: 2,000 percent before
/// September 1, 1975; 1,500 percent from it; and
/// 800 percent where the house stands in its first
/// twelve months of business under the rekeyed rule.
int capitalTestMaxIndebtednessPercent(
  GameDate date, {
  required bool firstYearOfBusiness,
}) {
  if (!capitalTestRekeyedApplies(date)) {
    return kCapitalTestMaxIndebtednessPercent;
  }
  return firstYearOfBusiness ? 800 : 1500;
}

/// The mornings the capital floors take their Era 6
/// keyings (Decision 143, Dec 16, 2026): the Appendix E
/// phase-in of the 1992 amendments to Rule 15c3-1
/// (Release No. 34-31511, adopted November 24, 1992,
/// effective January 1, 1993). Both floors step on the
/// same three mornings — July 1, 1993, January 1, 1994,
/// and July 1, 1994 — to the same full figure of
/// $250,000, by different roads stated at each floor's
/// own choice point below.
const GameDate kCapitalFloorPhaseIn1993From = GameDate(
  year: 1993,
  month: 7,
  day: 1,
);

/// The phase-in's second morning: January 1, 1994.
const GameDate kCapitalFloorPhaseIn1994From = GameDate(
  year: 1994,
  month: 1,
  day: 1,
);

/// The phase-in's full morning: July 1, 1994.
const GameDate kCapitalFloorPhaseInFullFrom = GameDate(
  year: 1994,
  month: 7,
  day: 1,
);

/// The net capital floor under the rekeyed rule for the
/// game's house, in cents: no floor stands before
/// September 1, 1975; $25,000 from that morning through
/// June 30, 1993; and from July 1, 1993 the carrying
/// house's own phase-in under Appendix E (a) — the game
/// house stands at class (a)(2)(i), carrying customer
/// accounts and holding funds and securities — $100,000
/// from July 1, 1993, $175,000 from January 1, 1994, and
/// $250,000 in full from July 1, 1994 (Decision 143).
/// The single $25,000 general-business floor of Decision
/// 134's form therefore ends as this house's figure;
/// $25,000 survives only as the redeemable-shares class
/// figure, which this house is not.
int capitalTestNetCapitalFloorCents(GameDate date) {
  if (!capitalTestRekeyedApplies(date)) {
    return 0;
  }
  if (date.compareTo(kCapitalFloorPhaseInFullFrom) >= 0) {
    return 25000000;
  }
  if (date.compareTo(kCapitalFloorPhaseIn1994From) >= 0) {
    return 17500000;
  }
  if (date.compareTo(kCapitalFloorPhaseIn1993From) >= 0) {
    return 10000000;
  }
  return 2500000;
}

/// The morning the alternative standard's percentage
/// lowered: May 1, 1982 (Decision 134).
const GameDate kAlternativeStandardLoweredFrom = GameDate(
  year: 1982,
  month: 5,
  day: 1,
);

/// The alternative standard's dollar floor before the
/// Era 6 phase-in, in cents: $100,000, standing from the
/// rekeying through June 30, 1993.
const int kAlternativeStandardFloorCents = 10000000;

/// The alternative standard's dollar floor on a
/// computation morning, in cents, keyed at this one
/// point (Decision 143): $100,000 through June 30, 1993;
/// $150,000 from July 1, 1993; $200,000 from January 1,
/// 1994; and $250,000 from July 1, 1994 — Appendix E's
/// phase-in for houses electing the alternative standard
/// under Rule 15c3-1(a)(1)(ii).
int alternativeStandardFloorCents(GameDate date) {
  if (date.compareTo(kCapitalFloorPhaseInFullFrom) >= 0) {
    return 25000000;
  }
  if (date.compareTo(kCapitalFloorPhaseIn1994From) >= 0) {
    return 20000000;
  }
  if (date.compareTo(kCapitalFloorPhaseIn1993From) >= 0) {
    return 15000000;
  }
  return kAlternativeStandardFloorCents;
}

/// The alternative standard's required net capital on a
/// computation morning, in cents: the greater of the
/// morning's dollar floor (keyed at
/// [alternativeStandardFloorCents]) or the standing
/// percentage of aggregate debit items — 4 percent
/// before May 1, 1982, 2 percent from it. Aggregate
/// debit items read as the game's aggregate
/// indebtedness (TUNING, stated above).
int alternativeStandardRequiredCents(
  GameDate date, {
  required int aggregateIndebtednessCents,
}) {
  final int percent =
      date.compareTo(kAlternativeStandardLoweredFrom) >= 0 ? 2 : 4;
  final int byPercent = (aggregateIndebtednessCents * percent + 50) ~/ 100;
  final int floor = alternativeStandardFloorCents(date);
  return byPercent > floor ? byPercent : floor;
}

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
    this.closesFirm = false,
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

  /// Whether this judgment CLOSES the firm (the playthrough
  /// fix build, under the 0.17.x line): the judgment found
  /// the firm with nothing left to settle with — no cash,
  /// and no holding that raises anything at its sacrifice
  /// realization, and no venture standing at a mark — against
  /// what it owed, so a Carry On settlement would raise
  /// nothing, pay nothing, and open the same empty firm to
  /// be judged again. A closing judgment offers no Carry On
  /// road: the firm is closed, its closing account is read
  /// on the judgment screen, and the new book is the road
  /// there is. False on every judgment the firm can settle
  /// its way out of, and on every record written before the
  /// terminus was built.
  final bool closesFirm;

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
      closesFirm: map['closesFirm'] == true,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'cashCents': cashCents,
        if (capitalTest) 'capitalTest': true,
        if (closesFirm) 'closesFirm': true,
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
      other.netCapitalCents == netCapitalCents &&
      other.closesFirm == closesFirm;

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
        closesFirm,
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
    this.alternativeStandardElected = false,
    this.businessBeganOn,
    this.offeringProceedsCents = 0,
    this.offeringPrimaryCents = 0,
    this.offeringStaged = false,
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

  /// Whether the house has elected Rule 15c3-1's
  /// alternative net capital standard (Decision 134): from
  /// September 1, 1975 the house may stand under the
  /// alternative standard in place of the basic method's
  /// ratio — the greater of $100,000 or the standing
  /// percentage of aggregate debit items. The election
  /// stands at the Fixture Catalog page beside the
  /// corporate elections, and may be taken back the same
  /// way. False on every record written before the
  /// rekeying was built.
  bool alternativeStandardElected;

  /// The morning this house began business: the founding
  /// morning for a house founded at the campaign's opening,
  /// the era checkpoint's morning for a house begun again
  /// (Decision 134: Rule 15c3-1's 800 percent ceiling reads
  /// a house in its first twelve months of business). Set
  /// where the record is created — at the founding and on
  /// the Begin Again road. Null on every record written
  /// before the rekeying was built; a null reads as a house
  /// past its first year, which every such record's house
  /// is by the morning the rekeying binds.
  GameDate? businessBeganOn;

  /// Whether [date] stands within this house's first
  /// twelve months of business.
  bool inFirstYearOfBusiness(GameDate date) {
    final GameDate? began = businessBeganOn;
    if (began == null || date.compareTo(began) < 0) {
      return false;
    }
    final GameDate anniversary = GameDate(
      year: began.year + 1,
      month: began.month,
      day: began.day,
    );
    return date.compareTo(anniversary) < 0;
  }

  /// The whole proceeds of the house's public offering, in
  /// cents, where one stood (Decision 126, TUNING figures
  /// all): the offering's own record, stated on the catalog
  /// page after the taking. Zero where no offering stood.
  int offeringProceedsCents;

  /// Of those proceeds, the primary part, in cents: the new
  /// capital the offering raises for the firm, entering its
  /// cash at the offering's closing on the venture book;
  /// the rest went to the selling owners and never touched
  /// the house. Zero where no offering stood.
  int offeringPrimaryCents;

  /// Whether the house's offering stands staged on the
  /// venture book (the staged build, Dec 16, 2026): true
  /// where the offering was taken under the staged form —
  /// its holding seated at the taking, its primary proceeds
  /// landing at its closing through the venture roads.
  /// False on every record written before the staged build,
  /// whose offering settled whole at its taking: a restoring
  /// firm reads the false as its own history, and seats its
  /// holding with every stage counted landed, so no figure
  /// of its offering moves a second time.
  bool offeringStaged;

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
      alternativeStandardElected:
          map['alternativeStandardElected'] == true,
      businessBeganOn: map['businessBeganOn'] == null
          ? null
          : GameDate.fromJson(map['businessBeganOn']),
      offeringProceedsCents: map['offeringProceedsCents'] is int
          ? map['offeringProceedsCents'] as int
          : 0,
      offeringPrimaryCents: map['offeringPrimaryCents'] is int
          ? map['offeringPrimaryCents'] as int
          : 0,
      offeringStaged: map['offeringStaged'] == true,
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
        if (alternativeStandardElected)
          'alternativeStandardElected': true,
        if (businessBeganOn != null)
          'businessBeganOn': businessBeganOn!.toJson(),
        if (offeringProceedsCents != 0)
          'offeringProceedsCents': offeringProceedsCents,
        if (offeringPrimaryCents != 0)
          'offeringPrimaryCents': offeringPrimaryCents,
        if (offeringStaged) 'offeringStaged': true,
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
      other.alternativeStandardElected == alternativeStandardElected &&
      other.businessBeganOn == businessBeganOn &&
      other.offeringProceedsCents == offeringProceedsCents &&
      other.offeringPrimaryCents == offeringPrimaryCents &&
      other.offeringStaged == offeringStaged &&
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
        alternativeStandardElected,
        businessBeganOn,
        offeringProceedsCents,
        offeringPrimaryCents,
        offeringStaged,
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
