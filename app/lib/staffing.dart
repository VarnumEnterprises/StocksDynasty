// Stocks Dynasty — staffing: the hiring of brokers, the
// seating of the books, the monthly capacity judgment, and
// the Your Firm page — the working machinery of
// lib/staffing_state.dart.
//
// Decision 34 (Gregory, Dec 6, 2026): the player sets how
// many brokers work for the firm, and the client book the
// firm can serve is capped by its staffing. This build makes
// the headcount a roster of named brokers (Decision 37's
// people, hired from the candidate board), gives each broker
// a book the player seats account by account, and judges the
// books against their capacity once a month, inside the
// turn's own chain:
//
// - A broker whose key book stands over his capacity serves
//   it strained: each of his open key clients takes the
//   conduct law's neglect movement (Decision 94), tempered
//   and recorded in the account's own history, the way an
//   unanswered letter's neglect lands — trust falls, in the
//   brief's own words, one dated line at a time.
// - The pooled book standing over the firm's pooled
//   capacity drifts: clients leave it, two in a month, at
//   the roster seeds' own rate of funds, and the book's
//   standing takes the same neglect — clients drift away.
// - The pooled book standing under its capacity grows: two
//   clients in a month at the same rate of funds — spare
//   capacity letting the book grow, as the decision rules.
//   Growth lays no memorandum: it is the quiet benefit, and
//   it stands in the counts on the staffing page and the
//   client desk, where the drift's warning is the tray's.
//
// Decision 93's pay needs no change here and gets none: the
// settlement already pays each broker on the book his
// accounts name, so a hired broker draws on his own book
// from the first payday after his hiring, and an account the
// player moves carries its commissions with it from the next
// working. Decision 98 holds throughout: hiring costs the
// firm nothing at the act — a broker is paid as the payroll
// settles, out of firm cash, never client money.
//
// What this build does not do stands named in its report:
// no broker is let go (the record rules no departure terms
// for a hired broker, and Decision 39's spirit — departures
// are warm, never firings — is the assistants'), and no
// rival poaches a broker yet (Decision 93 names the worth
// and the teeth; the event stands unruled in the record, and
// the documented band's heights wait in the pay rule's own
// note for the build that rules it).

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'client_state.dart';
import 'clients.dart';
import 'founding.dart' show formatCents;
import 'house.dart' show brokerPayOfficeLine;
import 'house_state.dart';
import 'rivals_state.dart';
import 'saves.dart';
import 'staffing_state.dart';
import 'tray_state.dart';
import 'variation.dart';

/// The open key accounts standing in one broker's book, in
/// the book's own order: the load his capacity is judged
/// against, and the accounts his pay share is drawn on.
List<ClientAccountState> accountsInBook(
  ClientBookState book,
  String brokerID,
) {
  return <ClientAccountState>[
    for (final ClientAccountState account in book.openAccounts)
      if (brokerIDOfAccount(account) == brokerID) account,
  ];
}

/// How many open key clients stand in one broker's book.
int keyLoadForBroker(ClientBookState book, String brokerID) {
  return accountsInBook(book, brokerID).length;
}

/// The key clients the whole staff can serve well: the per
/// broker figure of the tuning block, times the headcount.
int keyCapacityOf(HouseState house) {
  return kKeyClientsPerBroker * house.brokers.length;
}

/// The pooled clients the whole staff can serve: the per
/// broker figure of the tuning block, times the headcount.
int pooledCapacityOf(HouseState house) {
  return kPooledClientsPerBroker * house.brokers.length;
}

/// Whether one broker's key book stands over his capacity.
bool brokerOverCapacity(ClientBookState book, String brokerID) {
  return keyLoadForBroker(book, brokerID) > kKeyClientsPerBroker;
}

/// Whether the book as a whole stands over the staff's
/// capacity, in either measure: the warning the staffing
/// page prints in the mockup's own words.
bool bookOverCapacity({
  required HouseState house,
  required ClientBookState book,
}) {
  if (book.openAccounts.length > keyCapacityOf(house)) {
    return true;
  }
  if (book.pooled.clientCount > pooledCapacityOf(house)) {
    return true;
  }
  for (final StaffBroker broker in house.brokers) {
    if (brokerOverCapacity(book, broker.brokerID)) {
      return true;
    }
  }
  return false;
}

/// The board of candidates standing in one month for one
/// firm (Decision 37): three of the pool, dealt by the
/// variation hash of the firm's seed, the month, and the
/// candidate — the same board on every morning of the month
/// and on every device, turning over as the months turn, and
/// never offering a broker the firm already holds. A
/// candidate the month passes over is placed elsewhere for
/// now; the deal of a later month may bring the name back —
/// the era's people come and go, and the firm persists.
List<BrokerCandidate> staffingBoard({
  required int firmSeed,
  required GameDate date,
  required HouseState house,
}) {
  final String month = trayMonthKey(date);
  final List<BrokerCandidate> standing = <BrokerCandidate>[
    for (final BrokerCandidate candidate in kEra1StaffCandidates)
      if (house.brokerFor(candidate.id) == null) candidate,
  ];
  standing.sort((BrokerCandidate a, BrokerCandidate b) {
    final int hashA = variationHash(
      '$firmSeed|staffing-board|$month|${a.id}',
    );
    final int hashB = variationHash(
      '$firmSeed|staffing-board|$month|${b.id}',
    );
    if (hashA != hashB) {
      return hashA.compareTo(hashB);
    }
    return a.id.compareTo(b.id);
  });
  return standing.take(kStaffingBoardSize).toList();
}

/// How the hiring of one candidate ended.
enum BrokerHireOutcome {
  /// The candidate joined the roster, and draws the house
  /// pay from the next payday.
  hired,

  /// The firm already holds this broker; a person is hired
  /// once.
  alreadyOnStaff,
}

/// Hires one candidate at the staffing page's control
/// (Decision 34): the player's own act, and the only road
/// from the board to the roster. The broker joins with an
/// empty book and a clean tally — the accounts he serves are
/// seated by the player's hand, never by the hiring — and
/// the hiring takes its house memorandum where the tray and
/// its banks stand (Decision 96). Nothing is charged at the
/// act: a broker is paid as the payroll settles (Decision
/// 93), out of firm cash.
BrokerHireOutcome hireBroker({
  required HouseState house,
  required BrokerCandidate candidate,
  required GameDate today,
  MessageTrayState? tray,
  LineBanks? banks,
  int firmSeed = 0,
}) {
  if (house.brokerFor(candidate.id) != null) {
    return BrokerHireOutcome.alreadyOnStaff;
  }
  house.brokers.add(
    StaffBroker(
      brokerID: candidate.id,
      name: candidate.name,
      isHeadBroker: false,
    ),
  );
  if (tray != null && banks != null) {
    final BrokerPayRule rule = brokerPayRuleOn(today);
    addHouseMemorandum(
      tray: tray,
      banks: banks,
      firmSeed: firmSeed,
      id: 'memo-hire-${candidate.id}',
      date: today,
      subject: 'A Broker Joins the Firm',
      fact: '${candidate.name} joined the firm as a broker. '
          'The pay is the house pay: a salary of '
          '${formatCents(rule.weeklySalaryCents)} a week, and '
          '${payShareWords(rule)} of the commissions on the '
          'book served.',
    );
  }
  return BrokerHireOutcome.hired;
}

/// Seats one key account in one broker's book (Decision 34):
/// the player's act on the staffing page. The account names
/// its broker from the seating — the head broker by the
/// standing null, as a book written before brokers were
/// named reads — and its commissions follow it from the next
/// working (Decision 93). Nothing else about the account
/// moves: the seating is a naming, not a settlement.
void assignAccountToBroker(ClientAccountState account, String brokerID) {
  account.brokerID = brokerID == kHeadBrokerID ? null : brokerID;
}

/// Seats the pooled book in one broker's book, under the key
/// accounts' own discipline.
void assignPooledBookToBroker(ClientBookState book, String brokerID) {
  book.pooled.brokerID = brokerID == kHeadBrokerID ? null : brokerID;
}

/// The history line a strained month writes in a key
/// client's own record: the capacity judgment's one line,
/// standing beside the unanswered letter's line as the
/// record of why the standing moved.
const String kCapacityStrainLine =
    'The book stood larger than its broker could serve '
    'well, and the service showed it.';

/// Brings one firm's staffing forward to [today]: the
/// monthly capacity judgment of Decision 34, evaluated
/// inside the turn's chain between the book's own
/// reconciliation and the tray's, so the tray's memoranda of
/// the turn already read the book as judged. Idempotent
/// within a month — the household's seated month key is the
/// judgment's whole clock — and returns whether anything
/// moved.
///
/// The first sight of a household seats its month silently,
/// as a late-seated tray invents no letters behind itself: a
/// firm founded this month, or restored from a save that
/// predates the judgment, is judged first at the turning of
/// the next month, on the book as it then stands.
bool reconcileStaffing({
  required HouseState house,
  required ClientBookState book,
  required ClientRoster roster,
  required GameDate today,
  MessageTrayState? tray,
  LineBanks? banks,
  int firmSeed = 0,
  RivalsState? rivals,
}) {
  final String monthKey = trayMonthKey(today);
  final String? seated = house.lastCapacityMonthKey;
  if (seated == null) {
    house.lastCapacityMonthKey = monthKey;
    return true;
  }
  if (seated == monthKey) {
    return false;
  }
  house.lastCapacityMonthKey = monthKey;

  // The key strain: a broker over his capacity serves his
  // whole book strained, and each open client in it takes
  // the conduct law's neglect, tempered by the client's own
  // temperament and recorded in the account's history with
  // its crossing noted — the tray's machinery, by its public
  // door (lib/tray_state.dart).
  for (final StaffBroker broker in house.brokers) {
    if (!brokerOverCapacity(book, broker.brokerID)) {
      continue;
    }
    for (final ClientAccountState account
        in accountsInBook(book, broker.brokerID)) {
      final ClientPerson? person = roster.forClient(account.clientID);
      if (person == null) {
        continue;
      }
      applyBookConduct(
        account: account,
        person: person,
        driver: ClientConduct.neglect,
        date: today,
        line: kCapacityStrainLine,
      );
    }
  }

  // The pooled book, against the whole staff's capacity:
  // over it, clients drift away and the book's trust falls;
  // under it, the book grows into the room the staff makes.
  final int capacity = pooledCapacityOf(house);
  final PooledBookState pooled = book.pooled;
  if (pooled.clientCount > capacity) {
    final int excess = pooled.clientCount - capacity;
    final int drift =
        excess < kPooledMonthlyDriftClients
            ? excess
            : kPooledMonthlyDriftClients;
    pooled.clientCount -= drift;
    final int fundsOut = drift * kPooledFundsPerClientCents;
    pooled.combinedFundsCents =
        pooled.combinedFundsCents > fundsOut
            ? pooled.combinedFundsCents - fundsOut
            : 0;
    pooled.standing =
        (pooled.standing + ClientConduct.neglect.baseMovement)
            .clamp(0, 100);
    // Where a rival stands seated, the drift goes somewhere
    // the morning can name (Decision 88, the rivals build):
    // the house the dealing chooses takes the drifted
    // clients, the memorandum names it, and the street's
    // ledger keeps the count. With no rival seated, the
    // drift stands as it always has — away, to no named
    // house.
    final RivalHouse? driftHouse = inheritingHouse(
      rivals: rivals,
      firmSeed: firmSeed,
      key: 'drift-$monthKey',
    );
    if (driftHouse != null && rivals != null) {
      recordInheritance(
        rivals: rivals,
        house: driftHouse,
        date: today,
        kind: RivalInheritanceKind.pooledDrift,
        subjectName: 'The pooled book',
        count: drift,
      );
    }
    if (tray != null && banks != null) {
      addHouseMemorandum(
        tray: tray,
        banks: banks,
        firmSeed: firmSeed,
        id: 'memo-pooled-drift-$monthKey',
        date: today,
        subject: 'Clients Drift Away',
        fact: driftHouse == null
            ? 'The pooled book stood larger than the staff '
                'could serve well, and $drift of its clients '
                'drifted away this month. The book now counts '
                '${pooled.clientCount} clients, and its standing '
                'felt the strain.'
            : 'The pooled book stood larger than the staff '
                'could serve well, and $drift of its clients '
                'drifted away this month, to ${driftHouse.name}. '
                'The book now counts ${pooled.clientCount} '
                'clients, and its standing felt the strain.',
      );
    }
  } else if (pooled.clientCount < capacity) {
    final int room = capacity - pooled.clientCount;
    final int growth =
        room < kPooledMonthlyGrowthClients
            ? room
            : kPooledMonthlyGrowthClients;
    pooled.clientCount += growth;
    pooled.combinedFundsCents += growth * kPooledFundsPerClientCents;
  }
  return true;
}

// ---------------------------------------------------------------------------
// The Your Firm page (Mockup 5, approved): the brokers on
// staff and what each one costs and serves, the candidates
// looking for a place, the book's capacity read against the
// staff, and the seating of the books — with the shared
// Advance control standing in its furniture, as on every
// firm-management screen (Decision 82). The mockup's drawn
// stepper is the headcount in its drawn form; the built
// control is the hiring itself, broker by named broker,
// because the roster is people and not a number — the count
// the stepper drew is the count of the roster the page
// prints.
// ---------------------------------------------------------------------------

/// The Your Firm page (Mockup 5), opened from the office's
/// plaque: the firm's staff, its books, and its capacity.
class StaffingPage extends StatefulWidget {
  const StaffingPage({super.key, required this.session});

  final FirmSession session;

  @override
  State<StaffingPage> createState() => _StaffingPageState();
}

class _StaffingPageState extends State<StaffingPage> {
  FirmSession get _session => widget.session;
  GameEngine get _engine => _session.engine;
  GameDate get _today => _engine.clock.currentDate;

  /// The line banks, for the memoranda the hiring makes: a
  /// load that fails leaves the hiring memorandum unmade and
  /// the hiring itself untouched — the founding gate is where
  /// a banks failure is stated.
  LineBanks? _banks;

  /// The client roster, for the names the books are printed
  /// under: a load that fails leaves the books stated by
  /// their ids rather than invented names.
  ClientRoster? _roster;

  /// The last act's outcome, stated on the page in plain
  /// words until the next one.
  String? _notice;

  @override
  void initState() {
    super.initState();
    loadLineBanks().then(
      (LineBanks banks) {
        if (mounted) {
          setState(() {
            _banks = banks;
          });
        }
      },
      onError: (Object _) {},
    );
    loadClientRoster().then(
      (ClientRoster roster) {
        if (mounted) {
          setState(() {
            _roster = roster;
          });
        }
      },
      onError: (Object _) {},
    );
  }

  Future<void> _hire(BrokerCandidate candidate) async {
    final HouseState? house = _session.house;
    if (house == null) {
      return;
    }
    final BrokerHireOutcome outcome = hireBroker(
      house: house,
      candidate: candidate,
      today: _today,
      tray: _session.messageTray,
      banks: _banks,
      firmSeed: _engine.config.seed,
    );
    switch (outcome) {
      case BrokerHireOutcome.hired:
        _notice = '${candidate.name} joined the firm.';
        unawaited(_session.saveNow());
      case BrokerHireOutcome.alreadyOnStaff:
        _notice = '${candidate.name} already stands on the '
            'staff of the firm.';
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _moveAccount(ClientAccountState account, StaffBroker broker) {
    assignAccountToBroker(account, broker.brokerID);
    final ClientPerson? person = _roster?.forClient(account.clientID);
    _notice = '${person?.name ?? account.clientID} now stands '
        'in the book of ${broker.name}.';
    unawaited(_session.saveNow());
    if (mounted) {
      setState(() {});
    }
  }

  void _movePooledBook(ClientBookState book, StaffBroker broker) {
    assignPooledBookToBroker(book, broker.brokerID);
    _notice = 'The pooled book now stands in the book of '
        '${broker.name}.';
    unawaited(_session.saveNow());
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final HouseState? house = _session.house;
    final ClientBookState? book = _session.clientBook;
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'Your Firm',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 32,
                ),
                child:
                    house == null
                        ? Text(
                          'The house book is not standing for '
                          'this firm.',
                          style: brandSerif(
                            fontSize: 17,
                            color: kInkBrown,
                          ),
                        )
                        : _body(house, book),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(HouseState house, ClientBookState? book) {
    final BrokerPayRule rule = brokerPayRuleOn(_today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'The brokers of the firm, the books each one '
          'serves, and the room the staff makes for the '
          'clients. A broker is hired at the house pay, and a '
          'client stands in the book of the broker the firm '
          'seats the account with.',
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
        ),
        const SizedBox(height: 20),
        AdvanceControl(
          session: _session,
          paperBackLabel: 'Back to Your Firm',
          onChanged: () {
            if (mounted) {
              setState(() {});
            }
          },
        ),
        if (_notice != null) ...<Widget>[
          const SizedBox(height: 20),
          Text(
            _notice!,
            style: brandSerif(
              fontSize: 16,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
        ],
        const SizedBox(height: 26),
        _sectionHeading('Firm Funds'),
        const SizedBox(height: 10),
        Text(
          'Cash Balance: ${formatCents(_engine.firmPortfolio.cashCents)}',
          style: brandSerif(
            fontSize: 17,
            color: kInkBrown,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          brokerPayOfficeLine(house, _today),
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
        ),
        const SizedBox(height: 26),
        _sectionHeading('Brokers on Staff'),
        const SizedBox(height: 12),
        for (final StaffBroker broker in house.brokers) ...<Widget>[
          _brokerPanel(house, book, broker, rule),
          const SizedBox(height: 16),
        ],
        const SizedBox(height: 10),
        _sectionHeading('Brokers Looking for a Place'),
        const SizedBox(height: 12),
        ..._boardPanels(house, rule),
        const SizedBox(height: 10),
        if (book != null) ...<Widget>[
          _sectionHeading('Client Capacity'),
          const SizedBox(height: 12),
          _capacityPanel(house, book),
          const SizedBox(height: 26),
          _sectionHeading('The Books'),
          const SizedBox(height: 12),
          ..._bookRows(house, book),
        ] else
          Text(
            'No client book stands with the firm yet, so no '
            'book stands to be seated.',
            style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
          ),
        const SizedBox(height: 26),
        Center(
          child: DeskPlaque(
            label: 'Back to Office',
            width: 300,
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
      ],
    );
  }

  Widget _sectionHeading(String text) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: brandSerif(
          fontSize: 20,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// One broker of the roster: the name and the standing,
  /// the book served, the strain where it stands, and the
  /// pay the book has produced and what stands owing.
  Widget _brokerPanel(
    HouseState house,
    ClientBookState? book,
    StaffBroker broker,
    BrokerPayRule rule,
  ) {
    final int load = book == null ? 0 : keyLoadForBroker(book, broker.brokerID);
    final bool pooledHere =
        book != null && brokerIDOfPooled(book.pooled) == broker.brokerID;
    final bool over =
        book != null && brokerOverCapacity(book, broker.brokerID);
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF5E3),
        border: Border.all(color: kBrassGold, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            broker.isHeadBroker
                ? '${broker.name} — Head Broker'
                : broker.name,
            style: brandSerif(
              fontSize: 18,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            book == null
                ? 'No client book stands with the firm yet.'
                : 'Book: $load ${load == 1 ? 'key client' : 'key clients'}'
                    '${pooledHere ? ', and the pooled book of ${book.pooled.clientCount} clients' : ''}.',
            style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
          ),
          if (over) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              'The book stands over what one broker can serve '
              'well, and the service will show it.',
              style: brandSerif(
                fontSize: 15.5,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            'This period the book has produced '
            '${formatCents(broker.periodCommissionCents)} in '
            'commissions. The pay is a salary of '
            '${formatCents(rule.weeklySalaryCents)} a week and '
            '${payShareWords(rule)} of the book\'s commissions.',
            style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
          ),
          if (broker.totalOwedCents > 0) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              '${formatCents(broker.totalOwedCents)} stands '
              'owing to this broker from settlements the cash '
              'could not cover.',
              style: brandSerif(
                fontSize: 15.5,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The board of the month: each candidate with the line of
  /// history they bring, the house pay stated, and the hiring
  /// at its own plaque — or the plain line where the whole
  /// pool already stands on the staff.
  List<Widget> _boardPanels(HouseState house, BrokerPayRule rule) {
    final List<BrokerCandidate> board = staffingBoard(
      firmSeed: _engine.config.seed,
      date: _today,
      house: house,
    );
    if (board.isEmpty) {
      return <Widget>[
        Text(
          'No broker is looking for a place this month.',
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
        ),
        const SizedBox(height: 16),
      ];
    }
    return <Widget>[
      for (final BrokerCandidate candidate in board) ...<Widget>[
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFBF5E3),
            border: Border.all(color: kBrassGold, width: 1.5),
            borderRadius: BorderRadius.circular(6),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                candidate.name,
                style: brandSerif(
                  fontSize: 18,
                  color: kInkBrown,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                candidate.note,
                style: brandSerif(
                  fontSize: 15.5,
                  color: kInkBrown,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'The house pay: a salary of '
                '${formatCents(rule.weeklySalaryCents)} a week, '
                'and ${payShareWords(rule)} of the commissions '
                'on the book served.',
                style: brandSerif(
                  fontSize: 15.5,
                  color: kInkBrown,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              DeskPlaque(
                label: 'Hire',
                semanticsLabel:
                    'Hire ${candidate.name} as a broker of '
                    'the firm',
                onPressed: () {
                  unawaited(_hire(candidate));
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    ];
  }

  /// The capacity read of Mockup 5: the two bars with their
  /// figures in words beside them, the per broker figures
  /// stated, and the mockup's own warning where the book
  /// stands over what the staff can serve.
  Widget _capacityPanel(HouseState house, ClientBookState book) {
    final int keyServed = book.openAccounts.length;
    final int keyCapacity = keyCapacityOf(house);
    final int pooledServed = book.pooled.clientCount;
    final int pooledCapacity = pooledCapacityOf(house);
    final bool over = bookOverCapacity(house: house, book: book);
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF5E3),
        border: Border.all(color: kBrassGold, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _capacityRow(
            label: 'Key Clients',
            served: keyServed,
            capacity: keyCapacity,
          ),
          const SizedBox(height: 14),
          _capacityRow(
            label: 'Pooled Clients',
            served: pooledServed,
            capacity: pooledCapacity,
          ),
          const SizedBox(height: 12),
          Text(
            'Each broker can serve $kKeyClientsPerBroker key '
            'clients well, and the firm can serve '
            '$kPooledClientsPerBroker pooled clients for every '
            'broker on staff.',
            style: brandSerif(fontSize: 15, color: kInkBrown, height: 1.5),
          ),
          if (over) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              'More clients than your brokers can serve will '
              'strain trust — clients may drift away.',
              style: brandSerif(
                fontSize: 15.5,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// One capacity bar: the label, the figure in words, and
  /// the bar itself — the figure stands in words beside the
  /// bar and in the bar's own semantics, so the bar never
  /// carries its meaning by fill alone.
  Widget _capacityRow({
    required String label,
    required int served,
    required int capacity,
  }) {
    final double fraction =
        capacity <= 0 ? 0 : (served / capacity).clamp(0.0, 1.0);
    final String statement = '$label: $served of $capacity served';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          statement,
          style: brandSerif(
            fontSize: 16,
            color: kInkBrown,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: statement,
          child: ExcludeSemantics(
            child: Container(
              height: 18,
              decoration: BoxDecoration(
                border: Border.all(color: kBrassGold, width: 1.5),
                borderRadius: BorderRadius.circular(4),
                color: kPaperCream,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: fraction,
                  heightFactor: 1,
                  child: Container(color: kBrandNavy),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The seating of the books: every open key account with
  /// the broker who serves it and a plaque for every other
  /// broker it could stand with, and the pooled book under
  /// the same discipline.
  List<Widget> _bookRows(HouseState house, ClientBookState book) {
    final List<Widget> rows = <Widget>[];
    if (book.openAccounts.isEmpty) {
      rows.add(
        Text(
          'No key client stands open in the book.',
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
        ),
      );
    }
    for (final ClientAccountState account in book.openAccounts) {
      final ClientPerson? person = _roster?.forClient(account.clientID);
      final String clientName = person?.name ?? account.clientID;
      final String servingID = brokerIDOfAccount(account);
      final StaffBroker? serving = house.brokerFor(servingID);
      rows.add(
        _bookRow(
          title: clientName,
          statement:
              'Served by ${serving?.name ?? servingID}.',
          moves: <Widget>[
            for (final StaffBroker broker in house.brokers)
              if (broker.brokerID != servingID)
                Padding(
                  padding: const EdgeInsets.only(right: 10, top: 10),
                  child: DeskPlaque(
                    label: 'Move to ${broker.name}',
                    semanticsLabel:
                        'Move $clientName to the book of '
                        '${broker.name}',
                    onPressed: () {
                      _moveAccount(account, broker);
                    },
                  ),
                ),
          ],
        ),
      );
      rows.add(const SizedBox(height: 16));
    }
    final String pooledServingID = brokerIDOfPooled(book.pooled);
    final StaffBroker? pooledServing = house.brokerFor(pooledServingID);
    rows.add(
      _bookRow(
        title: 'The Pooled Book',
        statement:
            '${book.pooled.clientCount} clients investing '
            'together, served by '
            '${pooledServing?.name ?? pooledServingID}.',
        moves: <Widget>[
          for (final StaffBroker broker in house.brokers)
            if (broker.brokerID != pooledServingID)
              Padding(
                padding: const EdgeInsets.only(right: 10, top: 10),
                child: DeskPlaque(
                  label: 'Move to ${broker.name}',
                  semanticsLabel:
                      'Move the pooled book to the book of '
                      '${broker.name}',
                  onPressed: () {
                    _movePooledBook(book, broker);
                  },
                ),
              ),
        ],
      ),
    );
    return rows;
  }

  /// One book's row: the name, who serves it, and the moves
  /// the player can make with it.
  Widget _bookRow({
    required String title,
    required String statement,
    required List<Widget> moves,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF5E3),
        border: Border.all(color: kBrassGold, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: brandSerif(
              fontSize: 17,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            statement,
            style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
          ),
          if (moves.isNotEmpty) Wrap(children: moves),
        ],
      ),
    );
  }
}
