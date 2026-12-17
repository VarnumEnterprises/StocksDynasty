// Stocks Dynasty — the online channel: the firm's own
// wire (Decision 146, Dec 16, 2026), on
// ERA6-INSTRUMENTS-DESIGN-2026-12-16-v1, Sections 3 and 7.
//
// THE FORM: from 1996 the firm keeps its own wire, in web
// form — a self-directed client account standing BESIDE
// the advised desk, never in its place. The client enters
// his own orders between steps, at any hour; the orders
// execute at the step on the standing trading rules, at
// the prices the packs carry — the era speed of the wire
// read onto the weekly step is a game construction,
// TUNING in form (the study's T-6), and Decision 41's step
// form does not move: the wire changes who enters the
// order and what the order costs, inside the standing step
// form. Inside the wire account the firm provides
// quotations, research, portfolio tools, and account
// access; NO RECOGNITION OF A RECOMMENDATION IS GIVEN —
// no recommendation is given at all inside it, and
// Decision 20's mandate, discretionary, and advisory
// standings do not apply inside it (the suitability
// boundary of the Commission's November 1999 report,
// On-Line Brokerage: Keeping Apace of Cyberspace).
//
// THE CHARGE: a flat charge per online equity trade,
// standing at $14.95 — a TUNING point inside the
// documented published range the fixture research carries
// (E*Trade $14.95 per trade for listed market orders to
// 5,000 shares, February 1996; e.Schwab $29.95, August
// 1996; Datek Online $9.99, November 1996; Ameritrade
// $8.00 for all market orders, autumn 1997; the top ten
// online firms' average commission fell from $52.89 at the
// beginning of 1996 to $15.75 in 1999). The wire's keying
// morning stands at February 1, 1996 — the documented web
// season's opening month, a build choice named here. The
// pre-web season (PC Financial Network from 1988 at $40 to
// $45 flat; E*Trade on the services from 1992) stands as
// the channel's prehistory at the rivals, not as the
// firm's own wire. The advised desk's Decision 133
// standing stands UNDISPLACED: the wire's flat charge
// prices wire trades alone, and the desk's negotiated
// schedule prices the desk's.
//
// THE BOOK'S OWN MOTION: pooled-book and key-client
// migration onto the wire — its pace, share, trust and
// attrition standings — is client-book mechanics, every
// figure TUNING under this label (T-6), on the documented
// direction: the book does move (9.7 million online
// accounts by the second quarter of 1999 against 3.7
// million in 1997; by 1999 a quarter to a third of retail
// trades stood online). The pooled book's wire share
// stands stated in the Client Book's summary from 1996 on
// the standing in pooledWireSharePercent below. The day
// trader's own desk stands as rival color only — the deck,
// the rosters, the encyclopedia — not a form of play in
// this line.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'client_state.dart';

/// The morning the firm's wire opens: February 1, 1996,
/// the documented web season's opening month (a build
/// choice, named in the header).
const GameDate kWireOpens = GameDate(year: 1996, month: 2, day: 1);

/// The wire's flat charge per online equity trade, in
/// cents: $14.95, a TUNING point inside the documented
/// published range (Decision 146).
const int kWireTradeChargeCents = 1495;

/// Whether the firm's wire stands open on [date]: on or
/// after February 1, 1996.
bool wireStanding(GameDate date) => date.compareTo(kWireOpens) >= 0;

/// Whether one client's wire account stands open: the wire
/// stands, and the account carries its opening morning.
bool wireAccountOpen(ClientAccountState account, GameDate date) =>
    wireStanding(date) && account.wireOpenedOn != null;

/// Opens the wire account for one client, beside the
/// advised account: the opening morning stands on the
/// account, and the advised account stands undisplaced.
/// A wire opened before its morning does not stand.
String? openWireAccount({
  required ClientAccountState account,
  required GameDate today,
}) {
  if (!wireStanding(today)) {
    return 'The firm\u2019s wire does not stand yet: the '
        'web form opens in 1996.';
  }
  if (account.wireOpenedOn != null) {
    return null;
  }
  account.wireOpenedOn = today;
  return null;
}

/// How a wire trade ended, in plain words for the surface
/// that called it.
class WireTradeResult {
  const WireTradeResult({required this.done, required this.message});

  final bool done;
  final String message;
}

/// The pooled book's wire share, in percent, standing on
/// [date]: client-book mechanics, TUNING under label (T-6),
/// on the documented direction — nothing before the wire
/// opens, a first season's foothold, and a quarter to a
/// third of the book's trading standing on the wire by
/// the era's close. The Client Book's summary states the
/// share where it stands above nothing.
int pooledWireSharePercent(GameDate date) {
  if (!wireStanding(date)) {
    return 0;
  }
  if (date.year < 1997) {
    return 5;
  }
  if (date.year < 1998) {
    return 12;
  }
  if (date.year < 1999) {
    return 20;
  }
  return 28;
}

/// The wire's standing statement for the Client Book, in
/// the book's own words, or null before the wire stands.
String? wireStandingLine(GameDate date) {
  if (!wireStanding(date)) {
    return null;
  }
  final int share = pooledWireSharePercent(date);
  return 'The firm\u2019s wire stands open since 1996: '
      'clients enter their own orders there at a flat '
      'charge of \$14.95 the trade, no recommendation given '
      'inside it, and the advised desk stands undisplaced '
      'beside it. About $share percent of the book\u2019s '
      'trading stands on the wire.';
}

/// Buys shares for one client's WIRE account at the price
/// standing at the step: the client's own order, entered by
/// the client, executed on the standing trading rules at
/// the pack's standing price (Decision 146) — the flat
/// charge the trade's whole commission, credited to the
/// firm as its wire earnings, the client's money moving
/// inside the client's own account (Decision 98). No
/// recommendation stands behind a wire order, and no
/// conduct of the advised desk's law moves on one: the
/// order is the client's own.
WireTradeResult wireBuyShares({
  required GameEngine engine,
  required ClientAccountState account,
  required MarketDataPack pack,
  required String companyID,
  required int shares,
  required GameDate today,
}) {
  if (!wireAccountOpen(account, today)) {
    return const WireTradeResult(
      done: false,
      message: 'No wire account stands open for this '
          'client: the wire account opens beside the '
          'advised account, and the order is the '
          'client\u2019s own to place there.',
    );
  }
  if (shares <= 0) {
    return const WireTradeResult(
      done: false,
      message: 'A share count stands at one or more.',
    );
  }
  final PricePoint? point = pack.priceOf(companyID, asOf: today);
  if (point == null) {
    return const WireTradeResult(
      done: false,
      message: 'No price stands for the name at this '
          'step: the wire executes at the prices the '
          'packs carry, and on silence nothing executes.',
    );
  }
  final int value = point.closeEighths.settlementCents(shares: shares);
  final int cost = value + kWireTradeChargeCents;
  if (account.cashCents < cost) {
    return const WireTradeResult(
      done: false,
      message: 'The client\u2019s cash does not carry the '
          'shares and the wire\u2019s flat charge.',
    );
  }
  account.cashCents -= cost;
  engine.firmPortfolio.creditCash(kWireTradeChargeCents);
  engine.firmPortfolio.recordRealizedGain(kWireTradeChargeCents);
  final ClientHolding standing =
      account.holdings[companyID] ??
      const ClientHolding(shares: 0, totalCostCents: 0);
  account.holdings[companyID] = ClientHolding(
    shares: standing.shares + shares,
    totalCostCents: standing.totalCostCents + cost,
    urgedShares: standing.urgedShares,
    urgedCostCents: standing.urgedCostCents,
  );
  return const WireTradeResult(
    done: true,
    message: 'The wire order stands filled at the '
        'step\u2019s price, at the flat charge.',
  );
}

/// Sells shares from one client's WIRE account at the
/// price standing at the step, on the same terms entire
/// (Decision 146).
WireTradeResult wireSellShares({
  required GameEngine engine,
  required ClientAccountState account,
  required MarketDataPack pack,
  required String companyID,
  required int shares,
  required GameDate today,
}) {
  if (!wireAccountOpen(account, today)) {
    return const WireTradeResult(
      done: false,
      message: 'No wire account stands open for this '
          'client: the wire account opens beside the '
          'advised account, and the order is the '
          'client\u2019s own to place there.',
    );
  }
  final ClientHolding? standing = account.holdings[companyID];
  if (standing == null || standing.shares < shares || shares <= 0) {
    return const WireTradeResult(
      done: false,
      message: 'The account does not hold that many '
          'shares of the name.',
    );
  }
  final PricePoint? point = pack.priceOf(companyID, asOf: today);
  if (point == null) {
    return const WireTradeResult(
      done: false,
      message: 'No price stands for the name at this '
          'step: the wire executes at the prices the '
          'packs carry, and on silence nothing executes.',
    );
  }
  final int value = point.closeEighths.settlementCents(shares: shares);
  final int proceeds = value - kWireTradeChargeCents;
  final int costShare = standing.totalCostCents * shares ~/ standing.shares;
  final int urgedShare = standing.urgedShares >= shares
      ? shares
      : standing.urgedShares;
  final int urgedCostShare = standing.urgedShares <= 0
      ? 0
      : standing.urgedCostCents * urgedShare ~/ standing.urgedShares;
  final int left = standing.shares - shares;
  if (left <= 0) {
    account.holdings.remove(companyID);
  } else {
    account.holdings[companyID] = ClientHolding(
      shares: left,
      totalCostCents: standing.totalCostCents - costShare,
      urgedShares: standing.urgedShares - urgedShare,
      urgedCostCents: standing.urgedCostCents - urgedCostShare,
    );
  }
  account.cashCents += proceeds;
  engine.firmPortfolio.creditCash(kWireTradeChargeCents);
  engine.firmPortfolio.recordRealizedGain(kWireTradeChargeCents);
  return const WireTradeResult(
    done: true,
    message: 'The wire order stands filled at the '
        'step\u2019s price, at the flat charge.',
  );
}
