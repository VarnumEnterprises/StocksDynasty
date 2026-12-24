// Stocks Dynasty — client trading: the working of a prepared
// ticket against a client's own account, at the ticket itself.
//
// Decision 97 (Gregory, Dec 8, 2026): the assistant prepares,
// the player completes — she executes nothing, and a ticket
// made out from a client's letter stands unfilled until the
// player's own hand works it at the real control, which is the
// ticket card on her desk (lib/conversation.dart). This file is
// the working: the order executes against the CLIENT's account
// through the engine (GameEngine.executeOn), at the price a
// broker could have known on the in-game morning, no look-
// ahead, charged by the researched commission schedule
// (Decision 92).
//
// Decision 20 governs whose word a ticket may be worked on: a
// ticket prepared from the client's own order letter carries
// the client's word for every style — a mandate account trades
// on the client's instruction, and the letter is that
// instruction; an advisory account prepares and waits for the
// client's answer through correspondence, and the letter is
// that answer. A ticket the house prepared on its own
// judgment may be worked only for a discretionary account,
// whose client has given the firm its judgment to trade on.
//
// Decision 98 holds the purses apart and names the one honest
// crossing: the commission on a client trade is charged to the
// client account by the schedule, inside the order's own cash
// movement, and lands in FIRM cash as revenue — the moment
// client money legitimately becomes firm money. Both sides
// stand in the record: the client's history carries the
// working with its commission named, and the firm's cash
// carries the money.
//
// Decision 94's urged terms stand here too: where shares of a
// holding were the firm's urging, their outcome at a sale
// moves standing by the urged gain or loss, tempered per
// client — and a position the client came to by their own
// letter draws no urged terms, because none were urged. The
// urging itself belongs to the counsel surfaces (Decisions 86
// and 97): the inner circle build landed them (lib/
// circle_state.dart), and its workings mark the lots they buy
// — the settlement below is the law those lots are judged by.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'client_state.dart';
import 'clients.dart';
import 'commission.dart';
import 'founding.dart' show formatCents;
import 'house.dart';
import 'house_state.dart';
import 'technology.dart';
import 'tray_state.dart';

/// A share price in the era's own form: whole dollars as the
/// money figure, a fractional price with its eighths glyph —
/// $134⅝ — the form the era's tables printed.
String formatPriceEighths(PriceEighths price) {
  const List<String> glyphs = <String>['', '⅛', '¼', '⅜', '½', '⅝', '¾', '⅞'];
  final int dollars = price.eighths ~/ 8;
  final int remainder = price.eighths % 8;
  if (remainder == 0) {
    return formatCents(dollars * 100);
  }
  return '\$$dollars${glyphs[remainder]}';
}

/// The figures a prepared ticket would work at this morning:
/// the visible price, the shares' value at it, and the
/// commission the schedule charges — the same figures the
/// engine will charge, read before the player's hand moves.
class ClientTicketQuote {
  const ClientTicketQuote({
    required this.pricePerShare,
    required this.tradeValueCents,
    required this.commissionCents,
  });

  /// The price a broker could have known this morning.
  final PriceEighths pricePerShare;

  /// The shares' value at that price, settled in cents.
  final int tradeValueCents;

  /// The commission the schedule charges on the order.
  final int commissionCents;

  /// The whole charge against the client's account.
  int get totalCostCents => tradeValueCents + commissionCents;
}

/// Reads a ticket's figures at the engine's morning, or null
/// where no price stands visible for its company today — the
/// ticket cannot be worked at a price nobody could have known.
/// On a late-tape day (the technology pass, State 3) the
/// quote reads the printed tape, as the floor does: the
/// figures the desk quotes are the figures the order will
/// fill at.
ClientTicketQuote? quoteClientTicket({
  required GameEngine engine,
  required PreparedTicket ticket,
  HouseState? house,
}) {
  final GameDate today = engine.clock.currentDate;
  final PricePoint? point = tapePriceOf(
    engine: engine,
    companyID: ticket.companyID,
    house: house,
  );
  if (point == null) {
    return null;
  }
  return ClientTicketQuote(
    pricePerShare: point.closeEighths,
    tradeValueCents: point.closeEighths.settlementCents(shares: ticket.shares),
    commissionCents: houseCommissionCentsOn(
      schedule: engine.commissions,
      house: house,
      date: today,
      priceEighths: point.closeEighths,
      shares: ticket.shares,
    ),
  );
}

/// Whether a ticket may be completed for the client who stands
/// behind it, under the control styles of Decision 20: a ticket
/// on the client's own word — their order letter, answered
/// through correspondence — may be worked for any style; a
/// ticket the house prepared may be worked only where the
/// client has given the firm discretion.
bool ticketMayComplete({
  required PreparedTicket ticket,
  required ClientPerson person,
}) {
  if (ticket.origin == TicketOrigin.instruction) {
    return true;
  }
  return person.controlStyle == ClientControlStyle.discretionary;
}

/// How the working of a ticket ended.
enum ClientTicketOutcome {
  /// The order filled; the account and the firm stand moved.
  completed,

  /// The client's cash could not cover the order. Nothing
  /// moved, and the ticket stands.
  insufficientFunds,

  /// The client's style gives the firm no word to work this
  /// ticket on. Nothing moved, and the ticket stands.
  barredByStyle,

  /// No price stands visible for the company today.
  noVisiblePrice,

  /// The company does not trade today, or does not stand in
  /// the pack at all.
  notTradable,

  /// The account does not stand open in the book.
  accountNotOpen,
}

/// The result of working one ticket: the outcome, and the fill
/// where the order filled.
class ClientTicketResult {
  const ClientTicketResult({required this.outcome, this.fill});

  final ClientTicketOutcome outcome;
  final OrderFill? fill;

  bool get completed => outcome == ClientTicketOutcome.completed;
}

/// The engine Portfolio standing behind one client's account:
/// its cash and its holdings in the portfolio's own shape, so
/// the order executes through the engine exactly as the firm's
/// own orders do.
Portfolio clientPortfolioOf(ClientAccountState account) {
  return Portfolio.fromJson(<String, Object?>{
    'cashCents': account.cashCents,
    'dividendIncomeCents': 0,
    'positions': <String, Object?>{
      for (final MapEntry<String, ClientHolding> entry
          in account.holdings.entries)
        entry.key: <String, Object?>{
          'companyID': entry.key,
          'shares': entry.value.shares,
          'totalCostCents': entry.value.totalCostCents,
        },
    },
    'realizedGainCents': 0,
  });
}

/// Writes an executed portfolio back into the account it came
/// from: the cash and the holdings are the portfolio's; the
/// urged record of each holding is the account's own, carried
/// over untouched — a purchase the client's letter asked for
/// urges nothing, so the urged shares stand as they stood.
void writeClientPortfolioBack(ClientAccountState account, Portfolio portfolio) {
  account.cashCents = portfolio.cashCents;
  final Map<String, ClientHolding> next = <String, ClientHolding>{};
  for (final MapEntry<String, Position> entry in portfolio.positions.entries) {
    final ClientHolding? prior = account.holdings[entry.key];
    next[entry.key] = ClientHolding(
      shares: entry.value.shares,
      totalCostCents: entry.value.totalCostCents,
      urgedShares: prior?.urgedShares ?? 0,
      urgedCostCents: prior?.urgedCostCents ?? 0,
    );
  }
  account.holdings
    ..clear()
    ..addAll(next);
}

/// Works one prepared ticket at its control: the player's own
/// act, and the only road from a preparation to an order.
///
/// The order executes against the client's account through the
/// engine at this morning's visible price. On a fill: the
/// account's cash and holdings take the fill, the commission
/// lands in firm cash, the conduct law's execution driver
/// lands tempered in the client's standing, the working stands
/// in the account's history with its commission named, and the
/// ticket leaves the tray's preparations. Where the firm's
/// house state stands, the commission is also attributed to
/// the book it came from (Decision 93, lib/house.dart): the
/// tally the broker's pay share is drawn on at the settlement.
/// On any refusal — the style's bar, the shortfall, the
/// missing price — nothing moves anywhere and the ticket
/// stands.
ClientTicketResult completePreparedTicket({
  required GameEngine engine,
  required ClientBookState book,
  required MessageTrayState tray,
  required ClientRoster roster,
  required PreparedTicket ticket,
  required GameDate today,
  HouseState? house,
}) {
  final ClientPerson? person = roster.forClient(ticket.clientID);
  final ClientAccountState? account = book.accountFor(ticket.clientID);
  if (person == null || account == null || account.isClosed) {
    return const ClientTicketResult(
      outcome: ClientTicketOutcome.accountNotOpen,
    );
  }
  if (!ticketMayComplete(ticket: ticket, person: person)) {
    return const ClientTicketResult(
      outcome: ClientTicketOutcome.barredByStyle,
    );
  }
  final Portfolio portfolio = clientPortfolioOf(account);
  final OrderOutcome outcome = engine.executeOn(
    Order(
      side: OrderSide.buy,
      companyID: ticket.companyID,
      shares: ticket.shares,
    ),
    portfolio,
    // A client order worked on a late-tape day fills at the
    // printed tape, as the firm's own orders do (State 3).
    asOf: tapeAsOf(engine: engine, house: house),
  );
  if (outcome is OrderRejected) {
    switch (outcome.rejection) {
      case OrderRejection.insufficientCash:
        return const ClientTicketResult(
          outcome: ClientTicketOutcome.insufficientFunds,
        );
      case OrderRejection.noVisiblePrice:
        return const ClientTicketResult(
          outcome: ClientTicketOutcome.noVisiblePrice,
        );
      default:
        return const ClientTicketResult(
          outcome: ClientTicketOutcome.notTradable,
        );
    }
  }
  final OrderFill fill = (outcome as OrderFilled).fill;
  writeClientPortfolioBack(account, portfolio);
  // The commission lands in firm cash as revenue: the one
  // honest crossing of the purses (Decision 98).
  engine.firmPortfolio.creditCash(fill.commissionCents);
  // And it is attributed to the book it came from (Decision
  // 93): the broker who serves this account has produced it,
  // and his share at the settlement is drawn on the tally.
  if (house != null) {
    attributeCommission(
      house: house,
      account: account,
      commissionCents: fill.commissionCents,
    );
  }
  tray.preparations.remove(ticket);
  final String companyName =
      engine.pack.company(ticket.companyID)?.name ?? ticket.companyID;
  applyBookConduct(
    account: account,
    person: person,
    driver: ClientConduct.execution,
    date: today,
    line: 'The firm worked the order: bought ${ticket.shares} '
        'shares of $companyName at '
        '${formatPriceEighths(fill.pricePerShare)} a share — '
        '${formatCents(fill.tradeValueCents)} in shares and '
        '${formatCents(fill.commissionCents)} in commission, '
        '${formatCents(fill.tradeValueCents + fill.commissionCents)} '
        'in all. The commission stands to the firm.',
  );
  return ClientTicketResult(
    outcome: ClientTicketOutcome.completed,
    fill: fill,
  );
}

/// Marks shares of a holding as the firm's urging (Decision
/// 94): the record the urged settlement reads when the
/// position's outcome becomes known. The urging itself is an
/// act of counsel — the firm commending a position to the
/// client — and belongs to the counsel surfaces; the inner
/// circle build landed them (lib/circle_state.dart), and its
/// workings write this record at the working itself. The
/// shares and the cost are capped at the
/// holding's own, so the record can never claim more than the
/// account holds.
void markClientHoldingUrged({
  required ClientAccountState account,
  required String companyID,
  required int shares,
  required int costCents,
}) {
  final ClientHolding? holding = account.holdings[companyID];
  if (holding == null || shares <= 0) {
    return;
  }
  account.holdings[companyID] = ClientHolding(
    shares: holding.shares,
    totalCostCents: holding.totalCostCents,
    urgedShares: shares > holding.shares ? holding.shares : shares,
    urgedCostCents: costCents > holding.totalCostCents
        ? holding.totalCostCents
        : costCents,
  );
}

/// What the settling of an urged position did: the driver it
/// drew, the urged slice's gain in cents (negative for a loss),
/// and the urged shares settled.
class UrgedSettlement {
  const UrgedSettlement({
    required this.driver,
    required this.gainCents,
    required this.urgedShares,
  });

  /// The conduct driver the outcome drew, or null where the
  /// urged slice closed exactly even and the law does not move.
  final ClientConduct? driver;

  /// The urged slice's gain against its cost, in cents.
  final int gainCents;

  /// The urged shares this settlement closed.
  final int urgedShares;
}

/// Settles the urged slice of a sale (Decision 94): when
/// shares of a holding the firm urged are sold, the slice's
/// outcome — its proceeds against its cost — moves the
/// client's standing by the urged gain or the urged loss,
/// tempered per client, and the urged record closes by the
/// shares settled. The sale's own cash and holdings movement
/// is the caller's; this settles the relationship's side of
/// it. Returns null where no urged shares stand in the sale —
/// an unurged trade, however it was initiated, draws no urged
/// terms.
UrgedSettlement? settleUrgedSale({
  required ClientAccountState account,
  required ClientPerson person,
  required String companyID,
  required String companyName,
  required int soldShares,
  required int proceedsCents,
  required GameDate today,
}) {
  final ClientHolding? holding = account.holdings[companyID];
  if (holding == null || holding.urgedShares <= 0 || soldShares <= 0) {
    return null;
  }
  final int urgedSold =
      soldShares < holding.urgedShares ? soldShares : holding.urgedShares;
  final int urgedBasis =
      holding.urgedCostCents * urgedSold ~/ holding.urgedShares;
  final int urgedProceeds = proceedsCents * urgedSold ~/ soldShares;
  final int gain = urgedProceeds - urgedBasis;
  account.holdings[companyID] = ClientHolding(
    shares: holding.shares,
    totalCostCents: holding.totalCostCents,
    urgedShares: holding.urgedShares - urgedSold,
    urgedCostCents: holding.urgedCostCents - urgedBasis,
  );
  if (gain == 0) {
    return UrgedSettlement(driver: null, gainCents: 0, urgedShares: urgedSold);
  }
  final ClientConduct driver =
      gain > 0 ? ClientConduct.urgedGain : ClientConduct.urgedLoss;
  applyBookConduct(
    account: account,
    person: person,
    driver: driver,
    date: today,
    line: gain > 0
        ? 'The shares of $companyName the firm urged closed at '
            'a gain of ${formatCents(gain)}, and the standing '
            'felt it.'
        : 'The shares of $companyName the firm urged closed at '
            'a loss of ${formatCents(-gain)}, and the standing '
            'felt it.',
  );
  return UrgedSettlement(
    driver: driver,
    gainCents: gain,
    urgedShares: urgedSold,
  );
}

// ---------------------------------------------------------------------------
// The accounts' own settlements (the playthrough fix build):
// a key account seated with cash must also LIVE — the
// dividends its holdings earn and the resolutions its
// delisted names come to are the account's proceeds, and
// they credit the account, in the client's name, exactly as
// a sale's proceeds do. The crossings are the standing
// pack's own record — the same corporate actions and
// delisting records the engine settles the firm's own book
// by, read over the mornings since the book's anchor, at
// the engine's own arithmetic, position by position. The
// money is client money throughout (Decision 98): no figure
// of it touches the firm's cash, and no commission stands
// on a settlement — nothing was traded.
// ---------------------------------------------------------------------------

/// One delisting resolved inside a client's account: the
/// name, the shares it closed, the money it paid into the
/// account, and the morning it resolved on. The book's
/// settlements report these to their callers so the urged
/// record of the position can be settled by the book's own
/// law (Decision 94) at the same morning.
class ClientDelistingSettlement {
  const ClientDelistingSettlement({
    required this.companyID,
    required this.companyName,
    required this.shares,
    required this.payoutCents,
    required this.date,
    required this.cause,
  });

  /// The company whose name left the board.
  final String companyID;

  /// The company's name, as the pack carries it.
  final String companyName;

  /// The shares the account held at the resolution.
  final int shares;

  /// The money the resolution paid into the account, in
  /// cents: the recorded value per share over the shares.
  final int payoutCents;

  /// The morning the name delisted.
  final GameDate date;

  /// The recorded cause of the delisting.
  final DelistingCause cause;
}

/// Settles one account's crossings over the mornings of
/// (from, through] on the engine's standing pack: every
/// corporate action of every name the account holds, in
/// date order, and the delisting resolution of any name
/// whose delisting morning falls inside the interval — the
/// engine's own crossing order, action before delisting on
/// a shared date, applied to the account's own holdings at
/// the engine's own arithmetic. Cash dividends credit the
/// account's cash; splits and stock dividends restate the
/// holding's shares and cost (and its urged record with
/// them) with the engine's cash-in-lieu for a fractional
/// remainder; a delisting pays its recorded value into the
/// account and closes the holding. [onDelisting] is called
/// with the resolution's figures BEFORE the holding closes,
/// so the caller's urged settlement reads the record as it
/// stood. Returns the resolutions made. A closed account
/// settles nothing: its record is history.
List<ClientDelistingSettlement> settleClientAccountCrossings({
  required GameEngine engine,
  required ClientAccountState account,
  required GameDate from,
  required GameDate through,
  void Function(ClientDelistingSettlement settlement)? onDelisting,
}) {
  final List<ClientDelistingSettlement> settlements =
      <ClientDelistingSettlement>[];
  if (account.isClosed) {
    return settlements;
  }
  final MarketDataPack pack = engine.pack;
  final List<String> heldIDs = account.holdings.keys.toList()..sort();
  for (final String companyID in heldIDs) {
    final Company? company = pack.company(companyID);
    if (company == null) {
      continue;
    }
    final List<CorporateAction> actions =
        pack
            .corporateActionLogFor(companyID)
            ?.actionsIn(from: from, through: through) ??
        const <CorporateAction>[];
    final DelistingRecord? record = company.delisting;
    final DelistingRecord? delisting =
        (record != null &&
            record.date.compareTo(from) > 0 &&
            record.date.compareTo(through) <= 0 &&
            !record.tradingContinues)
        ? record
        : null;
    // One timeline for the company, the engine's own order:
    // actions in date order, the delisting after any action
    // on the same date.
    final List<({GameDate date, int order, CorporateAction? action})>
    timeline = <({GameDate date, int order, CorporateAction? action})>[
      for (int i = 0; i < actions.length; i++)
        (date: actions[i].date, order: i, action: actions[i]),
      if (delisting != null)
        (date: delisting.date, order: actions.length, action: null),
    ];
    timeline.sort((
      ({GameDate date, int order, CorporateAction? action}) a,
      ({GameDate date, int order, CorporateAction? action}) b,
    ) {
      final int byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.order.compareTo(b.order);
    });
    for (final entry in timeline) {
      final CorporateAction? action = entry.action;
      if (action != null) {
        _applyClientCorporateAction(
          account: account,
          pack: pack,
          companyID: companyID,
          action: action,
        );
      } else if (delisting != null) {
        final ClientHolding? holding = account.holdings[companyID];
        if (holding == null) {
          continue;
        }
        final int payout = delisting.valuePerShareCents * holding.shares;
        final ClientDelistingSettlement settlement =
            ClientDelistingSettlement(
              companyID: companyID,
              companyName: company.name,
              shares: holding.shares,
              payoutCents: payout,
              date: delisting.date,
              cause: delisting.cause,
            );
        onDelisting?.call(settlement);
        account.cashCents += payout;
        account.holdings.remove(companyID);
        account.history.add(
          ClientHistoryEntry(
            date: delisting.date,
            text:
                'The shares of ${company.name} were closed out '
                'at the name\u2019s delisting, at '
                '${formatCents(delisting.valuePerShareCents)} a '
                'share — ${formatCents(payout)} stands in the '
                'account.',
          ),
        );
        settlements.add(settlement);
      }
    }
  }
  return settlements;
}

/// Applies one corporate action to one account's holding of
/// a name, at the engine's own arithmetic (its crossing
/// code, read for a client's holding): a cash dividend pays
/// the per-share amount over the whole holding, converted
/// once, round-half-up; a split or stock dividend restates
/// the shares and the cost by the ratio, the fractional
/// remainder paid in cash at the action morning's price;
/// the recorded-only kinds move nothing.
void _applyClientCorporateAction({
  required ClientAccountState account,
  required MarketDataPack pack,
  required String companyID,
  required CorporateAction action,
}) {
  final ClientHolding? holding = account.holdings[companyID];
  if (holding == null || holding.shares <= 0) {
    return;
  }
  switch (action.kind) {
    case CorporateActionKind.split:
    case CorporateActionKind.stockDividend:
      final int? numerator = action.ratioNumerator;
      final int? denominator = action.ratioDenominator;
      if (numerator == null ||
          denominator == null ||
          numerator <= 0 ||
          denominator <= 0) {
        // A ratio action without a usable ratio is recorded
        // only, as the engine records it: nothing is
        // invented for it here either.
        return;
      }
      final int totalUnits = holding.shares * numerator;
      final int wholeShares = totalUnits ~/ denominator;
      final int remainderUnits = totalUnits.remainder(denominator);
      int basisRemoved = 0;
      int cashInLieu = 0;
      if (remainderUnits > 0) {
        basisRemoved =
            holding.totalCostCents * remainderUnits ~/ totalUnits;
        final PricePoint? point = pack.priceOf(
          companyID,
          asOf: action.date,
        );
        if (point != null) {
          final int numeratorCents =
              point.closeEighths.eighths * remainderUnits * 25;
          cashInLieu = PriceEighths.roundHalfUpDivide(
            numeratorCents,
            2 * denominator,
          );
        }
      }
      // The urged record restates by the same ratio, on its
      // own figures, so the slice the firm urged keeps its
      // share of the holding through the restatement.
      int urgedShares = holding.urgedShares;
      int urgedCostCents = holding.urgedCostCents;
      if (urgedShares > 0) {
        final int urgedTotalUnits = urgedShares * numerator;
        final int urgedWhole = urgedTotalUnits ~/ denominator;
        final int urgedRemainder = urgedTotalUnits.remainder(denominator);
        int urgedBasisRemoved = 0;
        if (urgedRemainder > 0 && urgedTotalUnits > 0) {
          urgedBasisRemoved =
              urgedCostCents * urgedRemainder ~/ urgedTotalUnits;
        }
        urgedShares = urgedWhole;
        urgedCostCents -= urgedBasisRemoved;
      }
      if (cashInLieu > 0) {
        account.cashCents += cashInLieu;
      }
      if (wholeShares <= 0) {
        account.holdings.remove(companyID);
      } else {
        account.holdings[companyID] = ClientHolding(
          shares: wholeShares,
          totalCostCents: holding.totalCostCents - basisRemoved,
          urgedShares: urgedShares,
          urgedCostCents: urgedCostCents,
        );
      }
    case CorporateActionKind.cashDividend:
      // The per-share amount is carried in eighths of a
      // cent; the payment converts once, for the whole
      // holding, round-half-up — the engine's own rule.
      final int payout = PriceEighths.roundHalfUpDivide(
        (action.cashPerShareEighthsOfCent ?? 0) * holding.shares,
        8,
      );
      if (payout > 0) {
        account.cashCents += payout;
      }
    case CorporateActionKind.rights:
    case CorporateActionKind.externalRights:
    case CorporateActionKind.externalDistribution:
    case CorporateActionKind.merger:
    case CorporateActionKind.nameChange:
      // Recorded only, as the engine records them: no money
      // moves and no share count changes.
      return;
  }
}

/// Settles the key book's accounts for the turn: the
/// crossings of (the book's anchor, today] read into every
/// open account, and the anchor advanced to [today]. Called
/// by the session's turn settler beside the payroll and the
/// leases (lib/saves.dart), so the money the settlement
/// moves has moved before the turn's write and before any
/// figure is stated for the turn. A delisting's urged slice
/// is settled by the book's own law where the client's
/// record stands in the roster; where it does not, the money
/// still settles and the urged record closes with the
/// holding. Returns the interval settled, or null where
/// nothing was settled — a book whose anchor has never been
/// set (written before the anchor existed) anchors at
/// [today] and settles nothing behind it, and a turn that
/// does not advance the morning settles nothing.
({GameDate from, GameDate through})? settleClientBookAccounts({
  required GameEngine engine,
  required ClientBookState book,
  required GameDate today,
  ClientRoster? roster,
}) {
  final GameDate? anchor = book.accountsSettledThrough;
  if (anchor == null) {
    book.accountsSettledThrough = today;
    return null;
  }
  if (today.compareTo(anchor) <= 0) {
    return null;
  }
  settleClientBookInterval(
    engine: engine,
    book: book,
    from: anchor,
    through: today,
    roster: roster,
  );
  book.accountsSettledThrough = today;
  return (from: anchor, through: today);
}

/// Settles the key book's accounts over one stated interval
/// on the engine's standing pack, without touching the
/// book's anchor: every open account's crossings of (from,
/// through], read and applied by settleClientAccountCrossings,
/// a delisting's urged slice settled by the book's own law
/// where the client's record stands in the roster, as in
/// the turn settlement above. The turn settlement reads its
/// interval off the anchor; the era changeover's seam
/// settlement (lib/era.dart) hands this road the seam
/// window on the incoming pack as an interval of its own —
/// the anchor already stands at the seam step's landing,
/// settled there on the outgoing pack, and stands unmoved
/// by the seam: the next turn's settlement opens on the
/// landing, so no seam morning is settled twice and none
/// is settled late.
void settleClientBookInterval({
  required GameEngine engine,
  required ClientBookState book,
  required GameDate from,
  required GameDate through,
  ClientRoster? roster,
}) {
  for (final ClientAccountState account in book.clients) {
    settleClientAccountCrossings(
      engine: engine,
      account: account,
      from: from,
      through: through,
      onDelisting: (ClientDelistingSettlement settlement) {
        final ClientPerson? person = roster?.forClient(account.clientID);
        if (person != null) {
          settleUrgedSale(
            account: account,
            person: person,
            companyID: settlement.companyID,
            companyName: settlement.companyName,
            soldShares: settlement.shares,
            proceedsCents: settlement.payoutCents,
            today: settlement.date,
          );
        }
      },
    );
  }
}
