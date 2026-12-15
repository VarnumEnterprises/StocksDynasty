// Stocks Dynasty — the index fund: the First Index
// Investment Trust as client-book furniture (Decision
// 135, choice 7, Dec 14, 2026), on
// ERA5-INSTRUMENTS-DESIGN-2026-12-14-v1, Section 6.
//
// THE RECORD: the trust enters the client book on August
// 31, 1976 — the first index fund offered to the public,
// its offering raising $11,320,000, carrying no
// management fee and an expense charge documented at 0.20
// percent in the prospectus as quoted in 1976 (0.3
// percent in the founder's retrospective). In its FIRST
// SEASON the fund stands broker-sold: the desk may place
// clients in it at the window, at the window's load
// standing. From the NO-LOAD TURN of early 1977 the fund
// stands in client books as a directly held, no-load
// holding the firm can show, service, and be measured
// against, paying the firm no commission. In NEITHER
// season does the firm's own book take a fund position.
//
// THE TUNING, LABELED: no load figure and no minimum
// purchase stands in any source read (the study's U-6),
// so the window's load below is TUNING; the turn's exact
// morning stands in no source either — the record's own
// words are "about the first six months" and "early
// 1977" — and keys at February 1, 1977 as TUNING on that
// reading. A fund value computed from the game's own
// universe is a construction, TUNING in its whole
// construction (the study's T-4): the unit value below
// reads the movement of the names the pack carries at
// both the fund's first morning and the morning read,
// equal-weighted, less the documented expense charge of
// 0.20 percent a year. Every client-book measure such a
// standing might drive beyond the holding itself —
// patience, fee pressure, attrition — stands unbuilt:
// no effect is invented here.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'client_state.dart';
import 'clients.dart';

/// The morning the First Index Investment Trust enters
/// the client book: August 31, 1976.
const GameDate kIndexFundFrom = GameDate(year: 1976, month: 8, day: 31);

/// TUNING: the morning of the no-load turn — February 1,
/// 1977, on the record's "early 1977" (see the header).
/// Placements stand open from the fund's first morning
/// until this one; from it the desk places no more, and
/// holdings stand as directly held.
const GameDate kIndexFundNoLoadTurn = GameDate(year: 1977, month: 2, day: 1);

/// TUNING (the study's T-4): the window's load, as a
/// percent of the amount placed — five percent, standing
/// inside the era's documented load range for broker-sold
/// funds of the kind, no figure for this fund standing in
/// any source read (U-6). The load is the firm's revenue
/// in the window's era form: the selling charge is what
/// the window paid the seller.
const int kIndexFundLoadPercent = 5;

/// The fund's documented expense charge, in basis points
/// a year: 0.20 percent, the prospectus figure as quoted
/// in 1976 — the one figure of the fund's own arithmetic
/// the record carries, read in the unit value below.
const int kIndexFundExpenseBasisPoints = 20;

/// Whether the fund stands in the client book on [date]:
/// on or after August 31, 1976.
bool indexFundStanding(GameDate date) =>
    date.compareTo(kIndexFundFrom) >= 0;

/// Whether the placement window stands open on [date]:
/// the fund stands, and the no-load turn has not come.
bool indexFundWindowOpen(GameDate date) =>
    indexFundStanding(date) && date.compareTo(kIndexFundNoLoadTurn) < 0;

/// The fund's unit value on a morning, in cents, on the
/// construction stated in the header (TUNING in its whole
/// construction): 100 cents at the fund's first morning,
/// moved by the equal-weighted movement of every name the
/// pack carries priced at both mornings, less the
/// documented expense charge pro-rated by the days run.
/// Null where no name stands priced at both mornings.
int? indexFundUnitValueCents({
  required MarketDataPack pack,
  required GameDate on,
}) {
  if (!indexFundStanding(on)) {
    return null;
  }
  double ratioSum = 0;
  int counted = 0;
  for (final Company company in pack.companies) {
    final PricePoint? first = pack.priceOf(company.id, asOf: kIndexFundFrom);
    final PricePoint? now = pack.priceOf(company.id, asOf: on);
    if (first == null || now == null) {
      continue;
    }
    final int firstCents = first.closeEighths.settlementCents(shares: 1);
    final int nowCents = now.closeEighths.settlementCents(shares: 1);
    if (firstCents <= 0 || nowCents <= 0) {
      continue;
    }
    ratioSum += nowCents / firstCents;
    counted++;
  }
  if (counted == 0) {
    return null;
  }
  final double movement = ratioSum / counted;
  final int days = on.serialDay - kIndexFundFrom.serialDay;
  final double expense =
      1 - (kIndexFundExpenseBasisPoints / 10000) * (days / 365);
  final double value = 100 * movement * (expense > 0 ? expense : 0);
  return value.round();
}

/// The standing value of one account's fund holding on a
/// morning, in cents, or null where the unit value cannot
/// be read.
int? indexFundHoldingValueCents({
  required MarketDataPack pack,
  required IndexFundHolding holding,
  required GameDate on,
}) {
  if (holding.isEmpty) {
    return 0;
  }
  final int? unit = indexFundUnitValueCents(pack: pack, on: on);
  if (unit == null) {
    return null;
  }
  return (holding.unitsMilli * unit + 500) ~/ 1000;
}

/// How a placement at the window ended, in plain words
/// for the surface that called it.
class IndexFundPlacementResult {
  const IndexFundPlacementResult({required this.done, required this.message});

  final bool done;
  final String message;
}

/// Places one client in the fund at the window (Decision
/// 135, choice 7, first season): the amount leaves the
/// client's cash — client money, moved inside the
/// client's own account (Decision 98) — the load stands
/// taken as the firm's revenue, and the net amount buys
/// units at the morning's unit value. The placement
/// stands in the account's history in the book's own
/// words. No standing movement is read from it: the study
/// carries the fund's client-book measures as tuning
/// entire, and none is invented here.
IndexFundPlacementResult placeClientInIndexFund({
  required GameEngine engine,
  required ClientBookState book,
  required ClientAccountState account,
  required ClientPerson? person,
  required int amountCents,
  required GameDate today,
}) {
  if (!indexFundStanding(today)) {
    return const IndexFundPlacementResult(
      done: false,
      message: 'The index fund does not stand yet: the '
          'First Index Investment Trust enters the book on '
          'August 31, 1976.',
    );
  }
  if (!indexFundWindowOpen(today)) {
    return const IndexFundPlacementResult(
      done: false,
      message: 'The window stands closed: since the '
          'no-load turn of early 1977 the fund is held '
          'directly, and the desk places no client in it. '
          'A holding already standing stands as it stands.',
    );
  }
  if (account.isClosed) {
    return const IndexFundPlacementResult(
      done: false,
      message: 'The account stands closed.',
    );
  }
  if (amountCents <= 0) {
    return const IndexFundPlacementResult(
      done: false,
      message: 'A placement is made in whole dollars or not at all.',
    );
  }
  if (account.cashCents < amountCents) {
    return const IndexFundPlacementResult(
      done: false,
      message: 'The client\u2019s cash does not cover the placement.',
    );
  }
  final int? unit = indexFundUnitValueCents(pack: engine.pack, on: today);
  if (unit == null || unit <= 0) {
    return const IndexFundPlacementResult(
      done: false,
      message: 'No fund value can be read on this morning.',
    );
  }
  final int load = (amountCents * kIndexFundLoadPercent + 50) ~/ 100;
  final int net = amountCents - load;
  final int unitsMilli = (net * 1000) ~/ unit;
  if (unitsMilli <= 0) {
    return const IndexFundPlacementResult(
      done: false,
      message: 'The placement buys no whole thousandth of a unit.',
    );
  }
  account.cashCents -= amountCents;
  account.indexFund = IndexFundHolding(
    unitsMilli: account.indexFund.unitsMilli + unitsMilli,
    costCents: account.indexFund.costCents + amountCents,
  );
  if (load > 0) {
    engine.firmPortfolio.creditCash(load);
  }
  final String name = person?.name ?? 'The client';
  account.history.add(
    ClientHistoryEntry(
      date: today,
      text: '$name was placed in the First Index Investment '
          'Trust at the window, the load standing at the '
          'desk\u2019s tuning figure.',
    ),
  );
  return IndexFundPlacementResult(
    done: true,
    message: 'Placed in the First Index Investment Trust: '
        'the load of the window is taken, and the holding '
        'stands in the client\u2019s account.',
  );
}
